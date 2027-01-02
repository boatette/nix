{ inputs, ... }:
{
  flake.modules.nvf.nvim =
    { lib, ... }:
    let
      inherit (lib.generators) mkLuaInline;
      inherit (inputs.self.lib.nvim) cmd mod;

      nav =
        key: direction: desc:
        mod [ "n" "x" ] key "gitsigns" ''nav_hunk("${direction}", { wrap = false })'' desc;
    in
    {
      vim = {
        git.gitsigns = {
          enable = true;

          setupOpts = {
            # coloured line numbers leave the sign column to diagnostics
            numhl = true;
            signcolumn = false;

            on_attach = mkLuaInline ''function(buf) require("config.git").on_attach(buf) end'';
          };
        };

        # nvim's own statusline, with the branch and the file's changes before the gap in the middle
        options.statusline = mkLuaInline ''
          (vim.o.statusline:gsub(
              "%%=",
              '%%( \u{e0a0} %%{get(b:, "gitsigns_head", "")}%%)%%( %%{get(b:, "gitsigns_status", "")}%%)%%=',
              1
          ))
        '';

        autocmds = [
          {
            event = [ "User" ];
            pattern = [ "GitSignsUpdate" ];
            desc = "Show new hunk counts in the statusline";
            command = "redrawstatus";
          }
        ];

        keymaps = [
          (nav "]h" "next" "Next hunk")
          (nav "[h" "prev" "Prev hunk")
          (nav "]H" "last" "Last hunk")
          (nav "[H" "first" "First hunk")

          (mod "n" "gh" "gitsigns" "stage_hunk()" "Stage or unstage hunk")
          (cmd "x" "gh" ":Gitsigns stage_hunk<cr>" "Stage or unstage these lines")
          (mod "o" "gh" "gitsigns" "select_hunk()" "Hunk")
          (mod "n" "gH" "gitsigns" "reset_hunk()" "Reset hunk")
          (cmd "x" "gH" ":Gitsigns reset_hunk<cr>" "Reset these lines")

          (mod "n" "<leader>gi" "gitsigns" "preview_hunk_inline()" "Show hunk inline")
          (mod "n" "<leader>gm" "config.git" "toggle_base()" "Toggle changes since the default branch")

          (mod "n" "<leader>gb" "gitsigns" "blame_line({ full = true })" "Blame line")
          (mod "n" "<leader>gB" "gitsigns" "blame()" "Blame file")
          (mod "n" "<leader>ub" "gitsigns" "toggle_current_line_blame()" "Toggle inline blame")
        ];
      };
    };
}
