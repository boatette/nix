{ inputs, ... }:
{
  flake.modules.nixos.aspire =
    { lib, pkgs, ... }:
    let
      inherit (inputs.self.constants)
        cursor
        fonts
        glass
        keyboard
        monitors
        ;
      inherit (inputs.self.lib.colours) hex;
    in
    {
      services.displayManager.noctalia-greeter = {
        enable = true;

        cursorTheme = {
          inherit (cursor) name;
          package = pkgs.rose-pine-cursor;
        };

        settings = {
          session.default = "Pollen";

          appearance = {
            # a built-in scheme would ignore the radius
            scheme = "Synced";
            corner_radius_scale = glass.radiusScale;
            font_family = fonts.mono.name;
            hide_logo = true;
            password_style = "random";
            scheme_selector_position = "hidden";

            # the greeter's own rosé pine
            palette = lib.mapAttrs (_: hex) {
              primary = "primary";
              on_primary = "base";
              secondary = "secondary";
              on_secondary = "base";
              tertiary = "tertiary";
              on_tertiary = "text";
              error = "error";
              on_error = "base";
              surface = "base";
              on_surface = "text";
              surface_variant = "overlay";
              on_surface_variant = "subtle";
              outline = "highlightMed";
              shadow = "base";
              hover = "highlightHigh";
              on_hover = "text";
            };

            wallpaper.path = "${../../../assets/wallpaper.png}";
          };

          inherit keyboard;
          output.name = monitors.primary;
        };
      };
    };
}
