{
  coreutils,
  curl,
  ffmpeg-headless,
  whisper-cpp,
  writeShellApplication,
}:
writeShellApplication {
  name = "transcribe";
  meta.description = "Speech in an audio or video file to text, with whisper.cpp on the cpu";

  runtimeInputs = [
    coreutils
    curl
    ffmpeg-headless
    whisper-cpp
  ];

  text = builtins.readFile ./transcribe.sh;
}
