{ inputs, ... }:
{
  flake.modules.homeManager.boatette = inputs.self.lib.mimeHandlers {
    "dev.duxlabs.files.desktop" = [ "inode/directory" ];
  };
}
