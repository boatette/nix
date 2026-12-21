{
  flake.modules.homeManager.boatette =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # gemini cli no longer takes google ai plus; agy is its replacement for consumer plans
      programs.antigravity-cli = {
        enable = true;

        context.GEMINI = ./antigravity-cli/context.md;

        mcpServers.local-models.command = lib.getExe (
          pkgs.local.local-delegate.override {
            model = config.programs.pi-coding-agent.settings.defaultModel;
            pi-coding-agent = config.programs.pi-coding-agent.package;
          }
        );
      };
    };
}
