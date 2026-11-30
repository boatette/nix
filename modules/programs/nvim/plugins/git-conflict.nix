{
  flake.modules.nvf.nvim.vim.git.git-conflict = {
    enable = true;

    # the plugin's own maps (co ct cb c0 ]x [x) only exist in a buffer with conflicts, where nvf's are global
    mappings = {
      both = null;
      nextConflict = null;
      none = null;
      ours = null;
      prevConflict = null;
      theirs = null;
    };

    setupOpts.default_mappings = true;
  };
}
