{
  iets,
  lib,
  nix,
  symlinkJoin,
}:
symlinkJoin {
  inherit (nix) pname version;

  paths = [
    nix
    nix.man
  ];

  # nix's other commands are relative links to `nix`, which would be iets here.
  # iets reads real-nix-bin to find the nix it hands everything it doesn't implement
  postBuild = ''
    ln -sf ${nix}/bin/* $out/bin/

    for name in nix nix-build nix-instantiate nix-shell; do
      ln -sf ${lib.getExe iets} $out/bin/$name
    done

    mkdir -p $out/share/iets
    printf %s ${nix}/bin > $out/share/iets/real-nix-bin
  '';

  meta = {
    description = "nix with iets as its evaluator";
    mainProgram = "nix";
  };
}
