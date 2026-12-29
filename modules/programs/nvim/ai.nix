{ inputs, ... }:
{
  flake.modules.nvf.nvim =
    let
      inherit (inputs.self.lib.nvim) lua mod;

      ai =
        mode: key: expr:
        mod mode key "config.ai" expr;
    in
    {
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
        (ai "n" "<leader>iy" "accept()" "Keep edit")
        (ai "n" "<leader>in" "reject()" "Reject edit")

        (ai [ "n" "x" ] "<leader>ia" "ask()" "Ask about this code")
        (ai "n" "<leader>io" "answer()" "Open last answer")

        (ai "n" "<leader>is" "search()" "Search by description")
        (ai "n" "<leader>ir" "review()" "Review uncommitted changes")

        (ai "n" "<leader>iq" "cancel()" "Cancel requests")
      ];
    };
}
