{
  writeShellApplication,
  coreutils,
  libnotify,
  slurp,
  systemd,
}:
writeShellApplication {
  name = "record-region";
  meta.description = "record an area of the screen, or stop the recording that is running";

  # gpu-screen-recorder comes from PATH, for the setcap wrapper beside it
  runtimeInputs = [
    coreutils
    libnotify
    slurp
    systemd
  ];

  text = builtins.readFile ./record-region.sh;
}
