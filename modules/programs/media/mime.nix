{ inputs, ... }:
{
  flake.modules.homeManager.boatette = inputs.self.lib.mimeHandlers {
    "swayimg.desktop" = [
      "image/avif"
      "image/bmp"
      "image/gif"
      "image/heif"
      "image/jp2"
      "image/jpeg"
      "image/jxl"
      "image/png"
      "image/svg+xml"
      "image/tiff"
      "image/vnd.microsoft.icon"
      "image/webp"
      "image/x-icns"
      "image/x-icon"
      "image/x-portable-bitmap"
      "image/x-portable-graymap"
      "image/x-portable-pixmap"
      "image/x-tga"
    ];

    "mpv.desktop" = [
      "application/mxf"
      "application/vnd.apple.mpegurl"
      "application/x-matroska"
      "video/3gpp"
      "video/mp2t"
      "video/mp4"
      "video/mpeg"
      "video/ogg"
      "video/quicktime"
      "video/vnd.avi"
      "video/webm"
      "video/x-flv"
      "video/x-m4v"
      "video/x-matroska"
      "video/x-ms-wmv"
      "video/x-msvideo"
    ];
  };
}
