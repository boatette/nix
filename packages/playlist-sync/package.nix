{
  writeShellApplication,
  coreutils,
  diffutils,
  findutils,
  inotify-tools,
}:
writeShellApplication {
  name = "playlist-sync";
  meta.description = "keep each playlist folder's .m3u in step with its tracks";

  runtimeInputs = [
    coreutils
    diffutils
    findutils
    inotify-tools
  ];

  text = builtins.readFile ./playlist-sync.sh;
}
