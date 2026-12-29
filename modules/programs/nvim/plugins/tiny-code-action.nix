{ inputs, ... }:
{
  flake.modules.nvf.nvim =
    { pkgs, ... }:
    {
      vim.lazy.plugins."tiny-code-action.nvim" = {
        package = pkgs.vimPlugins.tiny-code-action-nvim;
        setupModule = "tiny-code-action";
        setupOpts.picker = "snacks";

        keys = [
          (inputs.self.lib.nvim.mod [
            "n"
            "x"
          ] "<leader>ca" "tiny-code-action" "code_action()" "Code action")
        ];
      };
    };
}
