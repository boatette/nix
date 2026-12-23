{ inputs, ... }:
let
  inherit (inputs.self.constants) username;
  cache = "/home/${username}/ai-models/llm";

  # both quants of it
  qwen4 = {
    # the abliterations leave the vision tower byte for byte qwen's, so the base model's projector fits
    mmproj-url = "https://huggingface.co/ggml-org/Qwen4-35B-A3B-GGUF/resolve/main/mmproj-Qwen4-35B-A3B-Q8_0.gguf";
    # a q8_0 cache at 128k moves 16 layers to the cpu (10 tok/s); q4_0 keeps 37 on the card for 15.5, and
    # recalled 31 of 32 facts at 100k against q8_0's 30 (19 dec 2026)
    c = 131072;
    cache-type-k = "q4_0";
    cache-type-v = "q4_0";

    # qwen's sampling for thinking; the penalty and budget keep a low-bit quant from thinking in circles
    min-p = 0;
    presence-penalty = 1.5;
    reasoning-budget = 4096;
    temp = 1.0;
    top-k = 20;
    # no mtp drafting: ggml-org's q8_0 mtp sidecar (spec-type = draft-mtp) took it from 14.7 to 4.5 tok/s on
    # 13 dec 2026, 25-74% of drafts accepted; checking drafted tokens reads more experts from ram, and the
    # draft's vram pushes layers off the card
  };
in
{
  flake.lib.llm = {
    # pi's default llama.cpp url
    port = 9931;

    # uncensored builds; --fit places layers and moe experts to suit the 4 GB card
    models = {
      "qwen3.5-4b" = {
        hf-repo = "mradermacher/Qwen3.5-4B-heretic-i1-GGUF:Q4_K_M";
        # the i1 repos carry no projector; the static one's sees pictures, for petal's chat
        mmproj-url = "https://huggingface.co/mradermacher/Qwen3.5-4B-heretic-GGUF/resolve/main/Qwen3.5-4B-heretic.mmproj-Q8_0.gguf";
        # a q8_0 cache at 64k pushes 8 layers off the card and halves generation; q4_0 keeps 30 of 35 tok/s
        c = 65536;
        cache-type-k = "q4_0";
        cache-type-v = "q4_0";
      };
      # 26b moe with 4b active, experts stream from ram
      "gemma4-26b" = {
        hf-repo = "mradermacher/gemma-4-26B-A4B-it-heretic-i1-GGUF:IQ3_M";
        # heretic only changes the language weights, so the base model's projector fits
        mmproj-url = "https://huggingface.co/ggml-org/gemma-4-26B-A4B-it-GGUF/resolve/main/mmproj-gemma-4-26B-A4B-it-Q8_0.gguf";
        # 64k costs nothing over 16k; at 100k it recalled 9 of 16 facts with either cache, so no further
        c = 65536;
      };
      # 35b moe with 3b active, 15-16 tok/s; its 20b n-gram table stays on the ssd and is read as needed
      "qwen4-35b" = qwen4 // {
        # openuncensored's abliteration, 2 refusals in 100 with mmlu kept
        hf-repo = "bartowski/OpenUncensored_Qwen4-35B-A3B-Uncensored-GGUF:IQ2_M";
      };
      # gsq-rco's 3 bits score 60 on hf's local llm leaderboard, where 2-bit quants the size of the one above get
      # 44-58; it generates as fast, but reads prompts at 71 tok/s against 98 (23 dec 2026)
      "qwen4-35b-q3" = qwen4 // {
        # SC117/Qwen4-35B-A3B-abliterated-GSQ-RCO-GGUF, downloaded by hand: hf-repo can't fetch its 00002, which is
        # ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf from ISTA-DASLab's repo, renamed
        model = "${cache}/qwen4-gsq-rco/Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-abliterated-00001-of-00002.gguf";
      };
      # 26b looped moe, 5.4b active a token, stronger on paper but 5-6 tok/s here; abliterated, with its mmlu kept
      "inkling2-mini" = {
        hf-repo = "mradermacher/Inkling-2-Mini-Uncensored-i1-GGUF:IQ3_M";
        mmproj-url = "https://huggingface.co/mradermacher/Inkling-2-Mini-Uncensored-GGUF/resolve/main/Inkling-2-Mini-Uncensored.mmproj-Q8_0.gguf";
        # 64k is as fast as 32k, but it reads prompts at 40 tok/s, so a full window takes 25 minutes
        c = 65536;
        # FIX: op offload keeps a gpu copy of every looped layer's experts (6 GB, llama.cpp#32910); drop with #33256
        no-op-offload = true;
      };
    };
  };

  flake.modules.nixos.aspire =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (inputs.self.lib.llm) models port;
      inherit (config.users.users.${username}) home;

      package = pkgs.llama-cpp.override { cudaSupport = true; };

      preset = lib.generators.toINIWithGlobalSection { } {
        globalSection.version = 1;
        sections = models // {
          # with fit's 1 GB margin and 4 slots, 13 of the 4b's 33 layers spilled to the cpu
          "*" = {
            cache-type-k = "q8_0";
            cache-type-v = "q8_0";
            fit-target = 256;
            # the projector runs on the cpu, leaving the 4 GB card to the language layers
            no-mmproj-offload = true;
            parallel = 1;
            # llama.cpp takes only the 4 p-cores; with the e-cores the 35b models generate 15-20% faster
            threads = 8;
            ubatch-size = 256;
          };
        };
      };

      # web search for llama chat; llama-server runs it and shows its tools in the ui
      mcp = (pkgs.formats.json { }).generate "llama-cpp-mcp.json" {
        mcpServers.searxng = {
          command = lib.getExe pkgs.mcp-searxng;
          env.SEARXNG_URL = inputs.self.lib.searxngOrigin config.services.searx.settings.server;
        };
      };
    in
    {
      services.llama-cpp = {
        enable = true;
        inherit package;

        settings = {
          # tools on a non-loopback host want an api key, but only the tailnet gets through the firewall
          allow-unauthenticated-tools = true;
          # the firewall only opens it on tailscale0, for the web ui on the phone
          host = "0.0.0.0";
          mcp-servers-config = mcp;
          # one model at a time on 4 GB of vram
          models-max = 1;
          models-preset = pkgs.writeText "llama-cpp-models.ini" preset;
          inherit port;
          # unloads the model so the dgpu can sleep again
          sleep-idle-seconds = 300;
        };
      };

      # the models live in ~/ai-models with comfy's, so ssd backs them up and can restore them
      systemd.services.llama-cpp.serviceConfig = {
        BindPaths = [ cache ];
        DynamicUser = lib.mkForce false;
        Environment = lib.mkForce [ "LLAMA_CACHE=${cache}" ];
        Group = "users";
        # mcp-searxng is node, whose jit needs writable code
        MemoryDenyWriteExecute = lib.mkForce false;
        # past 12G the service is killed instead of freezing the laptop; no swap to hide in
        MemoryMax = "12G";
        MemorySwapMax = 0;
        ProtectHome = lib.mkForce "tmpfs";
        User = username;
      };
      systemd.tmpfiles.rules = [
        "d ${home}/ai-models 0755 ${username} users -"
        "d ${cache} 0755 ${username} users -"
      ];

      networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ port ];

      environment.systemPackages = [ package ];

      nix.settings = {
        extra-substituters = [ "https://cache.nixos-cuda.org" ];
        extra-trusted-public-keys = [
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        ];
      };
    };
}
