{ inputs, ... }:
{
  flake.modules.nvf.nvim =
    { pkgs, ... }:
    let
      inherit (inputs.self.lib.nvim) cmd lua mod;

      toFunction =
        key: fn: desc:
        lua
          [
            "n"
            "o"
            "x"
          ]
          key
          /* lua */ ''
            function()
                -- the plugin errors in a buffer without a parser
                if vim.treesitter.get_parser(0, nil, { error = false }) then
                    require("nvim-treesitter-textobjects.move").${fn}("@function.outer")
                end
            end
          ''
          desc;

      swapArgument =
        key: fn: desc:
        mod "n" key "nvim-treesitter-textobjects.swap" ''${fn}("@parameter.inner")'' desc;
    in
    {
      vim = {
        treesitter = {
          enable = true;
          fold = true;

          # allGrammars is ~250M; nvf adds c, lua, query, vim and vimdoc itself
          grammars = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
            bash
            cmake
            comment
            cpp
            css
            diff
            git_config
            git_rebase
            gitcommit
            gitignore
            glsl
            go
            gomod
            gosum
            html
            javascript
            jsdoc
            json
            kdl
            luadoc
            make
            markdown
            markdown_inline
            nix
            printf
            python
            regex
            rust
            toml
            tsx
            typescript
            yaml
            zig
          ];

          context = {
            enable = true;
            setupOpts = {
              max_lines = 3;
              separator = null;
            };
          };

          # its queries also define mini.ai's F, c and o
          textobjects.enable = true;

          queries = [
            {
              type = "injections";
              filetypes = [ "nix" ];
              loadtype = "extends";
              query = ''
                ; mkLuaInline ...
                ((apply_expression
                  function: (_) @_fn
                  argument: (indented_string_expression
                    (string_fragment) @injection.content))
                  (#lua-match? @_fn "mkLuaInline$")
                  (#set! injection.language "lua")
                  (#set! injection.combined))

                ; lua-valued attributes, directly or behind a call or lambda
                ((binding
                  attrpath: (attrpath
                    (identifier) @_path)
                  expression: [
                    (indented_string_expression
                      (string_fragment) @injection.content)
                    (apply_expression
                      argument: (indented_string_expression
                        (string_fragment) @injection.content))
                    (function_expression
                      body: (indented_string_expression
                        (string_fragment) @injection.content))
                  ])
                  (#any-of? @_path "luaConfigRC" "luaConfigPre" "luaConfigPost" "after" "action")
                  (#set! injection.language "lua")
                  (#set! injection.combined))
              '';
            }
          ];
        };

        keymaps = [
          (cmd "n" "<leader>ut" "<cmd>TSContext toggle<cr>" "Toggle code context")

          (toFunction "]f" "goto_next_start" "Next function")
          (toFunction "[f" "goto_previous_start" "Prev function")

          (swapArgument "<leader>cn" "swap_next" "Swap argument with next")
          (swapArgument "<leader>cp" "swap_previous" "Swap argument with previous")
        ];
      };
    };

}
