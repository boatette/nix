{
  # for programs that write to their own json settings, where a link into the store would stop them saving
  flake.modules.homeManager.boatette =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      json = pkgs.formats.json { };

      merge = pkgs.writeShellApplication {
        name = "merge-json";

        runtimeInputs = with pkgs; [
          coreutils
          jq
        ];

        text = ''
          mkdir -p "$(dirname "$1")"
          [[ -s "$1" ]] || echo '{}' >"$1"

          # an unreadable file is left for its program to deal with
          if merged=$(jq -s '.[0] * .[1]' "$1" "$2"); then
            printf '%s\n' "$merged" >"$1.new"
            mv "$1.new" "$1"
          fi
        '';
      };
    in
    {
      options.home.mergedJson = lib.mkOption {
        type = lib.types.attrsOf json.type;
        default = { };
        description = "Values merged into the JSON files that programs write to themselves, by absolute path";
      };

      config.home.activation.mergeJson = lib.hm.dag.entryAfter [ "writeBoundary" ] (
        lib.concatStrings (
          lib.mapAttrsToList (path: value: ''
            run ${lib.getExe merge} ${lib.escapeShellArg path} ${json.generate (baseNameOf path) value}
          '') config.home.mergedJson
        )
      );
    };
}
