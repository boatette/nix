{ inputs, ... }:
{
  flake.modules.nvf.nvim =
    { lib, pkgs, ... }:
    let
      inherit (lib.generators) mkLuaInline;
    in
    {
      vim.lazy.plugins."quicker.nvim" = {
        package = pkgs.vimPlugins.quicker-nvim;
        setupModule = "quicker";
        ft = [ "qf" ];

        setupOpts.keys = mkLuaInline ''
          {
              {
                  ">",
                  function()
                      require("quicker").expand({ add_to_existing = true })
                  end,
                  desc = "More context",
              },
              {
                  "<",
                  function()
                      require("quicker").collapse()
                  end,
                  desc = "No context",
              },
          }
        '';

        keys = [
          (inputs.self.lib.nvim.mod "n" "<leader>xe" "quicker" "toggle({ focus = true })"
            "Edit quickfix list"
          )
        ];
      };
    };
}
