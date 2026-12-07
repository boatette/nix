{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    let
      inherit (inputs.self.constants.glass) radius opacity;
    in
    {
      programs.noctalia.settings.dock = {
        enabled = true;

        reserve_space = false;
        smart_auto_hide = true;

        background_opacity = opacity;
        border_width = 2.0;

        icon_size = 40;

        margin_edge = 8;

        inherit radius;

        show_dots = true;

        launcher_position = "start";
        pinned = [
          "foot"
          "org.qutebrowser.qutebrowser"
          "vesktop"
          "steam"
          "org.prismlauncher.PrismLauncher"
          "com.stremio.Stremio"
          "dev.noctalia.luciole"
        ];
      };
    };
}
