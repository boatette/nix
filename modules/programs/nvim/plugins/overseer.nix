{ inputs, ... }:
{
  flake.modules.nvf.nvim =
    { lib, pkgs, ... }:
    let
      inherit (lib.generators) mkLuaInline;
      inherit (inputs.self.lib.nvim) lua mod;
    in
    {
      vim.lazy.plugins."overseer.nvim" = {
        package = pkgs.vimPlugins.overseer-nvim;
        setupModule = "overseer";

        # overseer's own defaults, then the errors into the quickfix list without opening it
        setupOpts.component_aliases.default = mkLuaInline ''
          {
              "on_exit_set_status",
              "on_complete_notify",
              { "on_complete_dispose", require_view = { "SUCCESS", "FAILURE" } },
              { "on_output_quickfix", items_only = true, tail = false },
          }
        '';

        keys = [
          (mod "n" "<leader>or" "overseer" "run_task()" "Run task")
          (lua "n" "<leader>ol" /* lua */ ''
            function()
                local overseer = require("overseer")
                local last = overseer.list_tasks()[1]
                if last then
                    last:restart(true)
                else
                    overseer.run_task()
                end
            end
          '' "Repeat last task")
          (mod "n" "<leader>oo" "overseer" "toggle()" "Toggle task list")
        ];
      };
    };
}
