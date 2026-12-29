{ inputs, ... }:
{
  flake.modules.nvf.nvim =
    let
      inherit (inputs.self.lib.nvim) mod;
    in
    {
      vim = {
        utility.grug-far-nvim.enable = true;

        keymaps = [
          (mod "n" "<leader>sr" "grug-far" "open()" "Search and replace")
          (mod "x" "<leader>sr" "grug-far" "with_visual_selection()" "Search and replace selection")
        ];
      };
    };
}
