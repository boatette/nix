{ inputs, ... }:
{
  flake.modules.nvf.nvim =
    { pkgs, ... }:
    {
      vim.lazy.plugins."inc-rename.nvim" = {
        package = pkgs.vimPlugins.inc-rename-nvim;
        setupModule = "inc_rename";
        cmd = [ "IncRename" ];

        keys = [
          (
            inputs.self.lib.nvim.lua "n" "<leader>cr" /* lua */ ''
              function()
                  return ":IncRename " .. vim.fn.expand("<cword>")
              end
            '' "Rename symbol"
            // {
              expr = true;
            }
          )
        ];
      };
    };
}
