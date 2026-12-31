{ inputs, ... }:
{
  flake.modules.homeManager.boatette.wayland.windowManager.niri.settings._children = [
    # the mini player shares the main window's app id and title, but its fixed size makes it float
    (inputs.self.lib.niriWindowRule
      {
        app-id = "^spotifast$";
        is-floating = true;
      }
      {
        border.off = { };
        shadow.off = { };
      }
    )
  ];
}
