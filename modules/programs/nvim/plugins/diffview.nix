{ inputs, ... }:
{
  flake.modules.nvf.nvim =
    let
      inherit (inputs.self.lib.nvim) cmd lua;
    in
    {
      vim = {
        utility.diffview-nvim = {
          enable = true;

          setupOpts = {
            enhanced_diff_hl = true;

            # ours and theirs side by side on top, the result across the bottom
            view.merge_tool.layout = "diff3_mixed";
          };
        };

        keymaps = [
          (lua "n" "<leader>gd" /* lua */ ''
            function()
                if require("diffview.lib").get_current_view() then
                    vim.cmd("DiffviewClose")
                else
                    vim.cmd("DiffviewOpen")
                end
            end
          '' "Diffview (merge tool in a conflict)")
          (cmd "n" "<leader>gh" "<cmd>DiffviewFileHistory %<cr>" "File history")
          (cmd "x" "<leader>gh" ":DiffviewFileHistory<cr>" "History of these lines")
          (cmd "n" "<leader>gH" "<cmd>DiffviewFileHistory<cr>" "Repo history")
        ];
      };
    };
}
