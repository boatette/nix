{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { config, pkgs, ... }:
    {
      home.packages = [
        (pkgs.local.ask.override {
          llamaOrigin = "http://127.0.0.1:${toString inputs.self.lib.llm.port}";
          model = config.programs.pi-coding-agent.settings.defaultModel;
        })
      ];
    };
}
