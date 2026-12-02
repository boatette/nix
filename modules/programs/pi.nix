{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      inherit (inputs.self.lib.llm) models port;
      baseUrl = "http://127.0.0.1:${toString port}";
    in
    {
      programs.pi-coding-agent = {
        enable = true;

        extraPackages = [
          (pkgs.local.web-search.override {
            searxngOrigin = inputs.self.lib.searxngOrigin osConfig.services.searx.settings.server;
          })
        ];

        # pi caches the router's list, so a model added since stays hidden until it is declared here
        models.providers."llama.cpp" = {
          baseUrl = "${baseUrl}/v1";
          api = "openai-completions";
          models = lib.mapAttrsToList (
            id: model:
            let
              qwen = lib.hasPrefix "qwen" id;
            in
            {
              inherit id;
              contextWindow = model.c;
              input = [ "text" ] ++ lib.optional (model ? mmproj-url) "image";
              maxTokens = model.c;
              # gemma's template has no thinking switch
              reasoning = id != "gemma4-26b";

              compat = {
                maxTokensField = "max_tokens";
                supportsStore = false;
                supportsStrictMode = false;
                supportsUsageInStreaming = true;
                # inkling's template takes reasoning_effort, qwen's takes enable_thinking
                supportsReasoningEffort = !qwen;
              }
              // lib.optionalAttrs qwen { thinkingFormat = "qwen-chat-template"; };
            }
          ) models;
        };

        settings = {
          defaultModel = "qwen3.6-35b";
          defaultProvider = "llama.cpp";
          skills = [ ./pi/skills ];
        };
      };

      # pi's llama.cpp provider stays hidden until this or /login names the router
      home.sessionVariables.LLAMA_BASE_URL = baseUrl;

      home.file."${config.programs.pi-coding-agent.configDir}/mcp.json".text = builtins.toJSON {
        mcpServers.nixos = {
          command = lib.getExe pkgs.mcp-nixos;
          description = "Look up nixpkgs packages, NixOS and home-manager options, and package versions";
          # two tools, small enough to declare outright, and the local models don't search for tools
          exposure = "direct";
        };
      };
    };
}
