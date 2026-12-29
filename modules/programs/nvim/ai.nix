{ inputs, ... }:
{
  flake.modules.nvf.nvim =
    { lib, ... }:
    let
      inherit (lib.generators) mkLuaInline;
      inherit (inputs.self.lib.nvim) lua mod;

      ai =
        mode: key: expr:
        mod mode key "config.ai" expr;

      accept =
        key: otherwise: desc:
        lua "i" key ''function() return require("config.complete").accept() and "" or "${otherwise}" end''
          desc
        // {
          expr = true;
        };
    in
    {
      vim.autocmds = [
        {
          # attached only on entering insert mode, nvim would ask for nothing until the first key; claude itself
          # starts with the first request
          event = [
            "FileType"
            "InsertEnter"
          ];
          desc = "Complete with Claude as you type";
          callback = mkLuaInline ''
            function(ev)
                require("config.complete").attach(ev.buf)
            end
          '';
        }

        {
          event = [ "FileType" ];
          pattern = [ "gitcommit" ];
          desc = "Write the commit message with Claude";
          callback = mkLuaInline ''
            function(ev)
                vim.keymap.set("n", "<leader>ic", function()
                    require("config.ai").commit()
                end, { buf = ev.buf, desc = "Write commit message" })
            end
          '';
        }
      ];

      vim.keymaps = [
        # an operator, so it takes any motion or text object
        (
          lua [
            "n"
            "x"
          ] "<leader>ie" ''function() return require("config.ai").edit() end'' "Edit with Claude"
          // {
            expr = true;
          }
        )
        (ai "n" "<leader>if" "fix()" "Fix this diagnostic")
        (ai "n" "<leader>iy" "accept()" "Keep edit")
        (ai "n" "<leader>in" "reject()" "Reject edit")

        (ai [ "n" "x" ] "<leader>ia" "ask()" "Ask about this code")
        (ai "n" "<leader>io" "answer()" "Open last answer")

        (ai "n" "<leader>is" "search()" "Search by description")
        (ai "n" "<leader>ir" "review()" "Review uncommitted changes")

        (ai "n" "<leader>iq" "cancel()" "Cancel requests")

        # blink's own <Tab> falls back to this one when its menu is closed
        (accept "<Tab>" "<Tab>" "Accept completion")
        (accept "<M-l>" "" "Accept completion over the menu")
        (mod "n" "<leader>ua" "config.complete" "toggle()" "Toggle AI completion")
      ];
    };
}
