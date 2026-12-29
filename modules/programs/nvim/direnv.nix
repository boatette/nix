{
  flake.modules.nvf.nvim =
    { config, lib, ... }:
    {
      vim.luaConfigRC.direnv = lib.nvim.dag.entryAfter [ "pluginConfigs" ] ''
        require("config.direnv").setup("${lib.makeBinPath config.vim.extraPackages}")
      '';
    };
}
