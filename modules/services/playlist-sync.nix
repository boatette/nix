{
  flake.modules.homeManager.boatette =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      home.packages = [ pkgs.local.playlist-sync ];

      systemd.user.services.playlist-sync = {
        Unit.Description = "Keep the .m3u playlists in step with their folders";
        Service = {
          ExecStart = "${lib.getExe pkgs.local.playlist-sync} --watch ${config.services.mpd.playlistDirectory}";
          # the folder is missing until ssd-restore has run on a fresh install
          Restart = "always";
          RestartSec = 30;
        };
        Install.WantedBy = [ "default.target" ];
      };
    };
}
