{ inputs, ... }:
let
  packages =
    pkgs:
    let
      pollen = inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system};

      # the launcher's calculator is only dlopened, so fixup drops its directory from the run path
      pollen-desktop = pollen.pollen-desktop.overrideAttrs {
        postFixup = ''
          patchelf --add-rpath "$out/lib/pollen-desktop" "$out/bin/.pollen-desktop-wrapped"
        '';
      };
    in
    pollen
    // {
      inherit pollen-desktop;
      pollen-session = pollen.pollen-session.override { inherit pollen-desktop; };
    };
in
{
  flake-file.inputs.pollen = {
    url = "github:noctalia-dev/pollen";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.aspire =
    { pkgs, ... }:
    let
      pollen = packages pkgs;
    in
    {
      environment.systemPackages = with pollen; [
        pollen-calc
        pollen-desktop
        # the lock screen
        pollen-greeter
        pollen-session
        pollen-settings
      ];

      services.displayManager.sessionPackages = [ pollen.pollen-session ];
      systemd.packages = [ pollen.pollen-session ];

      xdg.portal = {
        configPackages = [ pollen.pollen-session ];
        extraPortals = [ pollen.pollen-desktop ];
      };
    };

  flake.modules.homeManager.boatette =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      toml = pkgs.formats.toml { };
      settings = toml.generate "pollen-config.toml" config.programs.pollen.settings;
      inherit (packages pkgs) pollen-desktop;
    in
    {
      options.programs.pollen.settings = lib.mkOption {
        inherit (toml) type;
        default = { };
        description = "pollen's config.toml";
      };

      # an unknown key is only a warning, so fail the build on those too
      config.xdg.configFile."pollen/config.toml".source = pkgs.runCommand "pollen-config.toml" { } ''
        ${lib.getExe pollen-desktop} config validate ${settings} 2>&1 | tee log
        grep -qx 'Configuration is valid.' log
        cp ${settings} $out
      '';
    };
}
