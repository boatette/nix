{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    { pkgs, ... }:
    let
      inherit (inputs.self.constants) fonts glass;
      inherit (inputs.self.lib.colours) hex;

      # the registry's rosé pine has iris as its primary, against the roles
      theme = (pkgs.formats.json { }).generate "rose-pine.json" {
        dark = {
          name = "Rosé Pine";

          primary = hex "primary";
          primaryText = hex "base";
          primaryContainer = hex "highlightMed";

          secondary = hex "secondary";
          tertiary = hex "tertiary";

          background = hex "base";
          backgroundText = hex "text";

          surface = hex "base";
          surfaceText = hex "text";
          surfaceTint = hex "primary";
          surfaceVariant = hex "overlay";
          surfaceVariantText = hex "subtle";

          surfaceContainerLowest = hex "base";
          surfaceContainerLow = hex "base";
          surfaceContainer = hex "surface";
          surfaceContainerHigh = hex "overlay";
          surfaceContainerHighest = hex "highlightMed";

          outline = hex "muted";
          outlineVariant = hex "highlightMed";

          error = hex "error";
          errorText = hex "base";
          warning = hex "warning";
          info = hex "secondary";
          success = hex "tertiary";
        };
      };
    in
    {
      programs.dux-shell.settings = {
        currentThemeName = "custom";
        customThemeFile = "${theme}";

        # gtk, qt, foot and the rest have their own ports, which dms would write over
        runDmsMatugenTemplates = false;
        runUserMatugenTemplates = false;

        fontFamily = fonts.mono.name;
        monoFontFamily = fonts.mono.name;
        displayFontFamily = fonts.mono.name;

        radiusMode = "fixed";
        fixedRadius = glass.radius;

        # the bar, dock and windows follow the popups' opacity
        popupTransparency = glass.opacity;
        blurEnabled = true;

        # cards are drawn as outlines, not fills
        foregroundLayerTransparency = 0;
        blurLayerOutlineOpacity = 0.6;
        controlCenterTileColorMode = "primaryContainer";
        widgetBackgroundColor = "s";

        density = "compact";

        # flat, as the blur shows through a shadow
        m3ElevationEnabled = false;

        floatingWindowTitleBars = false;

        # what is open has the focused window's border, a pixel thinner as dms has no width for it
        blurBorderEnabled = true;
        blurBorderColor = "primary";
        blurBorderOpacity = 1.0;
      };
    };
}
