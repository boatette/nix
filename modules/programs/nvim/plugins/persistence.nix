{ inputs, ... }:
{
  flake.modules.nvf.nvim =
    { lib, pkgs, ... }:
    let
      inherit (lib.generators) mkLuaInline;
      inherit (inputs.self.lib.nvim) mod;
    in
    {
      vim = {
        lazy.plugins."persistence.nvim" = {
          package = pkgs.vimPlugins.persistence-nvim;
          setupModule = "persistence";
          event = [ "BufReadPre" ];

          keys = [
            (mod "n" "<leader>os" "persistence" "load()" "Restore session")
            (mod "n" "<leader>oS" "persistence" "select()" "Restore another session")
          ];
        };

        autocmds = [
          {
            event = [ "User" ];
            pattern = [ "PersistenceSavePre" ];
            desc = "Keep the project's session when only files outside it are open";
            callback = mkLuaInline ''
              function()
                  local cwd = vim.fn.getcwd()
                  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                      if vim.bo[buf].buflisted and vim.fs.relpath(cwd, vim.api.nvim_buf_get_name(buf)) then
                          return
                      end
                  end
                  require("persistence.config").options.need = math.huge
              end
            '';
          }
        ];
      };
    };
}
