{ inputs, ... }:
{
  flake.modules.homeManager.boatette =
    let
      inherit (inputs.self.constants.fonts) mono;
    in
    {
      programs.foot = {
        enable = true;

        settings = {
          main = {
            font = "${mono.name}:size=${toString mono.size}";

            pad = "14x14";
          };

          # the rose-pine include sets [colors-dark], so the alpha and blur go there too
          colors-dark = {
            alpha = inputs.self.constants.glass.opacity;
            # without it foot sends umbriel an empty ext-background-effect region, which beats the blur rule
            blur = true;
          };

          csd.preferred = "none";
        };
      };
    };
}
