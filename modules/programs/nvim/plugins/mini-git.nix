{ inputs, ... }:
{
  flake.modules.nvf.nvim.vim = {
    mini.git.enable = true;

    keymaps = [
      (inputs.self.lib.nvim.cmd "n" "<leader>gC" "<cmd>Git commit<cr>" "Commit")
    ];
  };
}
