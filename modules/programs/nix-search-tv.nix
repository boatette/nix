{
  # the index behind noctalia's nix search launcher provider
  flake.modules.homeManager.boatette.programs.nix-search-tv = {
    enable = true;

    # nur, on by default, isn't used here
    settings.indexes = [
      "home-manager"
      "nixos"
      "nixpkgs"
    ];
  };
}
