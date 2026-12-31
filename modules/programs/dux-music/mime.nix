{ inputs, ... }:
{
  flake.modules.homeManager.boatette = inputs.self.lib.mimeHandlers {
    "dev.duxlabs.music.desktop" = [
      "audio/aac"
      "audio/flac"
      "audio/mp4"
      "audio/mpeg"
      "audio/ogg"
      "audio/opus"
      "audio/wav"
      "audio/x-aac"
      "audio/x-aiff"
      "audio/x-ape"
      "audio/x-flac"
      "audio/x-m4a"
      "audio/x-mpegurl"
      "audio/x-opus+ogg"
      "audio/x-vorbis+ogg"
      "audio/x-wav"
      "audio/x-wavpack"
    ];
  };
}
