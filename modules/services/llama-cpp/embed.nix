{ inputs, ... }:
{
  # petal's memories and documents; a router of its own, since the chat router's one slot would unload the chat model
  flake.lib.llm.embedPort = 9932;

  flake.modules.nixos.aspire =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (inputs.self.constants) username;
      inherit (inputs.self.lib.llm) embedPort llamaCpp;
      inherit (config.users.users.${username}) home;
      # apart from the chat models, which this router would otherwise list and could load on the cpu
      cache = "${home}/ai-models/embed";

      preset = lib.generators.toINIWithGlobalSection { } {
        globalSection.version = 1;
        sections = {
          # 1024-dim vectors, normalised; the input must fit one batch
          embed = {
            hf-repo = "Qwen/Qwen3-Embedding-0.6B-GGUF:Q8_0";
            embedding = true;
            pooling = "last";
          };
          # a query and one document per pass
          rerank = {
            hf-repo = "ggml-org/Qwen3-Reranker-0.6B-Q8_0-GGUF:Q8_0";
            reranking = true;
          };

          "*" = {
            batch-size = 1024;
            c = 1024;
            parallel = 1;
            ubatch-size = 1024;
          };
        };
      };
    in
    {
      systemd.services.llama-cpp-embed = {
        description = "llama.cpp embedding and reranking";
        after = [ "network.target" ];
        wantedBy = [ "multi-user.target" ];

        environment.LLAMA_CACHE = cache;

        serviceConfig = {
          ExecStart = lib.escapeShellArgs [
            # the cpu build, so embedding never wakes the dgpu
            (lib.getExe' (llamaCpp pkgs) "llama-server")
            "--host"
            "127.0.0.1"
            "--port"
            (toString embedPort)
            "--models-preset"
            (pkgs.writeText "llama-cpp-embed.ini" preset)
            "--models-max"
            "2"
            # each takes 1.25 GB loaded, so they don't stay beside the chat model for long
            "--sleep-idle-seconds"
            "30"
          ];
          Group = "users";
          MemoryMax = "3G";
          MemorySwapMax = 0;
          Restart = "on-failure";
          User = username;
        };
      };

      systemd.tmpfiles.rules = [ "d ${cache} 0755 ${username} users -" ];
    };
}
