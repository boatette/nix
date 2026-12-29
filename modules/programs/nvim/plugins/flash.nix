{
  flake.modules.nvf.nvim.vim.utility.motion.flash-nvim = {
    enable = true;

    mappings = {
      jump = "s";
      remote = "r";
      treesitter = "S";
    };

    # f and t stay nvim's own, which multicursors can replay
    setupOpts.modes.char.enabled = false;
  };
}
