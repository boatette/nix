{
  flake.modules.homeManager.boatette.xdg = {
    mimeApps.enable = true;

    # "open with" in an app replaces the link with a file, which would fail activation once a .bak exists
    configFile."mimeapps.list".force = true;
  };
}
