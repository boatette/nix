{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { osConfig, pkgs, ... }:
    {
      programs.pi-coding-agent = {
        enable = true;

        extraPackages = [
          (pkgs.local.web-search.override {
            searxngOrigin = inputs.self.lib.searxngOrigin osConfig.services.searx.settings.server;
          })
        ];

        settings = {
          defaultModel = "inkling2-mini";
          defaultProvider = "llama.cpp";
          skills = [ ./pi/skills ];
        };
      };

      # pi's llama.cpp provider stays hidden until this or /login names the router
      home.sessionVariables.LLAMA_BASE_URL = "http://127.0.0.1:9931";
    };
}
