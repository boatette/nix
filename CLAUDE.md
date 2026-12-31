# Agent guide (full)

How this flake works and how changes to it are expected to look. The README covers installing, Secure Boot and impermanence from a person's side; this file is for editing the config. `AGENTS.md` is a short version of it for local models with small context windows: a rule that changes here and matters to them changes there too.

## What this is

A NixOS + home-manager flake for one user (`boatette`) on one machine, `aspire`: a laptop with Intel + NVIDIA under PRIME offload, LUKS + TPM, lanzaboote Secure Boot, and a root that is wiped on every boot. It is installed offline from its own ISO (`nix build .#iso`), which carries the system prebuilt, or from the official NixOS ISO with `nix run github:boatette/nix#install`.

The desktop is [niri](https://github.com/niri-wm/niri), a scrolling Wayland compositor, with the [Dux](https://github.com/duxlabs-dev) suite: Dux Shell (`dms`) as its shell, bar, lockscreen and launcher, dux-greeter, and Dux Files, Music, Calendar and Search. Everything is themed **Rosé Pine main**.

## How the flake is assembled

Every file is a flake-parts module, imported automatically by `import-tree`, and every file adds straight to one of three modules:

| Module                               | Holds                                                     |
| ------------------------------------ | --------------------------------------------------------- |
| `flake.modules.nixos.aspire`         | the system; `nixosConfigurations.aspire` is built from it |
| `flake.modules.homeManager.boatette` | the user's home-manager config                            |
| `flake.modules.nvf.nvim`             | the neovim build (see [Neovim](#neovim))                  |

- There are no import lists and no feature names: a file that exists is on. To switch one off, rename it with a leading `_` (`import-tree` skips any path containing `/_`).
- Any number of files contribute to the same module and their definitions merge. A program that needs both system and user config defines both in its file (`dux-files.nix`, `btop.nix`, `zsh.nix`).
- Nix only sees files git tracks, so a new file needs `git add` (or `git add -N`) before it exists to the flake.
- **`flake.nix` is generated** by flake-file. Never edit it. An input is declared next to the module that uses it, with `flake-file.inputs.<name> = { ... };`, and `nix run .#write-flake` regenerates `flake.nix` from them all.
- The host is built in `modules/hosts/aspire/configuration.nix`. `modules/users/boatette.nix` declares the account and hands `homeManager.boatette` to home-manager through `home-manager.sharedModules`, so nixd's home-manager completion sees every option.
- The system and home-manager (`useGlobalPkgs`) share one `pkgs` from `modules/nix/nixpkgs.nix`, with unfree allowed and the local overlay applied.
- **Local packages** live in `packages/<name>/package.nix`, picked up by `lib.filesystem.packagesFromDirectoryRecursive` in `modules/nix/packages.nix`: no registration needed, and `callPackage` can also take `inputs`. Each is a flake output (`nix build .#<name>`) and is used in modules as `pkgs.local.<name>`. Shell tools are `writeShellApplication` with the script in `packages/<name>/<name>.sh`, read in with `builtins.readFile`, so shellcheck runs at build time.

## Layout

```
modules/
├── nix/                 how the flake is assembled: inputs, pkgs, packages, home-manager, rebuild commands
│   └── flake-parts/     flake.lib core helpers, checks, formatter, devshell, systems
├── hosts/
│   ├── aspire/          the machine: configuration, hardware, graphics, disko, monitors, storage
│   └── iso/             the offline installer, with aspire's toplevel and disko script baked in
├── system/
│   ├── constants.nix    shared values (see below)
│   ├── settings/        boot, locale, nix settings, install plan, packages, ...
│   ├── session/         the graphical session: greeter, fonts, audio, console, ...
│   ├── appearance/      GTK, Qt/Kvantum and the colour helpers
│   └── mime/            the mimeHandlers helper
├── services/            systemd services
├── programs/            one file per program, plus a directory for its facets
└── users/               the user account
packages/                local packages, as pkgs.local.<name>
assets/                  the wallpaper
```

## Constants

`modules/system/constants.nix` defines `flake.constants`, the values more than one module needs. Never hardcode any of these. Every module reads them as **`inputs.self.constants.<key>`**, usually through `inherit (inputs.self.constants) <key>;`.

| Key                                             | Holds                                                                                                            |
| ----------------------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `username`, `description`, `email`              | the user account and git identity                                                                                |
| `flakeDir`, `repo`                              | where the flake is checked out (`~/nix`), and its GitHub repo                                                    |
| `release`                                       | the NixOS release tracked: `"unstable"`, or `"26.11"` once that is out                                           |
| `nixpkgsBranch`, `homeManagerBranch`            | the branches `release` means, used by the inputs and qutebrowser's nix searches                                  |
| `locale`, `locales`, `timeZone`, `stateVersion` | system basics; `locales` are the ones glibc builds, for the system and every FHS env                             |
| `keyboard.{layout,options}`                     | XKB, shared by the session and the greeter                                                                       |
| `fonts.{mono,sans}.{name,size}`                 | JetBrainsMono Nerd Font and Inter                                                                                |
| `cursor.{name,size}`                            | the Rosé Pine cursor                                                                                             |
| `glass.{radius,opacity}`                        | the corner radius and translucency of everything (0, square, and 0.8)                                            |
| `monitors`                                      | the two outputs, their modes and the arm's layouts (see [Monitors](#monitors))                                   |
| `palette.<name>`                                | Rosé Pine main as `rrggbb` without `#`, the twelve colours plus `highlightLow`, `highlightMed`, `highlightHigh`  |
| `roles.<role>`                                  | the palette name each role uses: `primary` rose, `secondary` foam, `tertiary` pine, `warning` gold, `error` love |

Rules:

- `glass` is the only place to change roundness or translucency. niri's windows, dms (its `fixedRadius`) and selector read `radius` in pixels; Dux Files and Calendar take it as a percentage through `duxAppStyle`, and Dux Music and the greeter follow dms. foot, toothless' speech bubbles, niri's unfocused windows, dms' surfaces and the Dux apps read `opacity`.
- Terminal programs draw their own box borders and are square through their own settings: nvim's `winborder` (which-key follows it), markview's tables, lazygit's `border`, btop's `rounded_corners` and zellij's frames, the last by default. yazi's popups are rounded in code.
- `roles` are also what dms' theme is generated from (`modules/programs/dux-shell/theme.nix`), so hand-coloured programs agree with the shell. Colour by role where there is one, and by palette name otherwise.
- Moving to a new NixOS release is `release = "26.11";`, then `nfu`.
- A new value that several modules need, and that isn't already an option they can read, belongs in constants.

## Monitors

There are only ever two outputs: `eDP-1`, always there, and `HDMI-A-1`, on a swivel arm and plugged in about half the time. They are plain data in `constants.monitors` (`modules/hosts/aspire/monitors.nix`):

- `primary` (`eDP-1`) gets games, the greeter, the lockscreen login box and clock; `arm` is `HDMI-A-1`.
- `modes.<connector>` is each output's mode string, exact to the millihertz: niri falls back to another mode without an error when the rate doesn't match. `niri msg outputs` lists them.
- `layouts.{landscape,portrait}` are the arm's two positions, with nothing at negative coordinates, where XWayland misplaces clients. niri starts in `landscape` (`modules/programs/niri/outputs.nix`), and monitor-autorotate switches between them with `niri msg output`, through its `monitor-profile` command.

Read by `modules/programs/niri/outputs.nix`, `modules/programs/niri/workspaces.nix`, `modules/programs/dux-shell/lockscreen.nix`, `modules/system/session/greeter.nix`, `modules/programs/gaming/steam.nix` (gamescope's resolution and refresh) and `modules/services/monitor-autorotate.nix`.

## Other helpers

`flake.lib` holds shared functions, used as `inputs.self.lib.<name>`. Put a new helper in the file for its domain rather than repeating code across modules.

| Helper                                                                  | Defined in                                              | Does                                                                                              |
| ----------------------------------------------------------------------- | ------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| `colours.hex name`                                                      | `modules/system/appearance/colours.nix`                 | `"#rrggbb"` of a palette or role name                                                             |
| `colours.alpha name opacity`                                            | same                                                    | `"#rrggbbaa"`                                                                                     |
| `colours.rgb name`                                                      | same                                                    | `"r, g, b"`                                                                                       |
| `niriWindowRule match props`                                            | `modules/programs/niri/lib.nix`                         | a window rule, as an entry of niri's `settings._children`                                         |
| `duxAppStyle`                                                           | `modules/programs/dux-shell/lib.nix`                    | the corners, glass and title bars that Dux Files and Calendar don't take from dms                 |
| `rebuild.{os,osDev,dryBuild,update,upgrade,clean,cleanArgs,writeFlake}` | `modules/nix/rebuild.nix`                               | the rebuild, update and clean commands that aliases, dms and nvim run                             |
| `mimeHandlers { "<app>.desktop" = [ types ]; }`                         | `modules/system/mime/handlers.nix`                      | default and added mime associations                                                               |
| `searxngOrigin server`                                                  | `modules/services/searxng.nix`                          | the url SearXNG's clients use (qutebrowser, pi, llama.cpp), from `services.searx.settings.server` |
| `llm.{port,embedPort,models}`                                           | `modules/services/llama-cpp.nix`, `llama-cpp/embed.nix` | the chat router's port and model presets (read by pi and `ask`), and the embedding server's port  |
| `qtFont font`                                                           | `modules/nix/flake-parts/lib.nix`                       | a Qt font string from a `constants.fonts` entry                                                   |
| `nvidiaOffloadEnv`                                                      | same                                                    | the PRIME offload environment variables                                                           |
| `nvidiaOffloadWrap pkgs pkg bin`                                        | same                                                    | wraps `bin` to run on the dGPU                                                                    |
| `nvim.{cmd,lua,mod}`                                                    | `modules/programs/nvim/lib.nix`                         | nvf keymap constructors                                                                           |

## Conventions

### Files

- **One concern per file, named after what it configures.** A program is `modules/programs/<name>.nix`. Its facets go in `modules/programs/<name>/`:
  - `theme.nix`: its Rosé Pine port
  - `mime.nix`: its file associations, through `mimeHandlers`
  - `niri.nix`: its window and layer rules

  So an app's window rules live with the app, not in `modules/programs/niri/`. That directory only holds the compositor's own settings and the general rules.

- **niri is one file per config section** in `modules/programs/niri/`, and **dms one file per area** in `modules/programs/dux-shell/` (`bar.nix`, `dock.nix`, `idle.nix`, ...). `modules/programs/dux-shell.nix` declares the small `programs.dux-shell.{settings,session,pluginSettings}` options they set, one for each of dms' files.
- **A program that writes its own JSON settings** gets nix's values merged in, through `home.mergedJson."<path>"` (`modules/system/settings/merged-json.nix`), since a link into the store would stop it saving. dms, Dux Files and Dux Calendar work this way.
- **Set only what differs from the default.** A value equal to upstream's, or one another module already sets, gets removed.

### Theming

- Rosé Pine **main** only. Not moon, not dawn, and no stylix.
- Native ports come first: a theme nixpkgs already ships (foot's), the official `rose-pine/*` repos, or ports listed on rosepinetheme.com. A port is a non-flake input named `rose-pine-<app>`, declared in that app's `theme.nix` (or its main file).
- A port that only restates the palette's hexes is replaced by the palette (starship, fzf).
- Colour by hand only when no port exists, through `inputs.self.lib.colours` and the roles: niri, dms, selector, searxng, the console. Never write a hex value by hand.
- dms is drawn in lines rather than fills. The bar is a full-width strip with only a 2px bottom border, the dock a tile with the same border, and cards are outlines. Rose (`primary`) marks what is focused or open, as on windows.
- dms' theme is generated from the palette and roles, because the port in its registry has iris as its primary colour. dms can theme other programs too, which is off (`runDmsMatugenTemplates`), or it would write over their ports.
- The other Dux apps take their colours from dms, through `~/.cache/dms/dms-colors.json`, so leave them uncoloured.

### Flake inputs

- Prefer nixpkgs. An input stays only when nixpkgs lacks it or lags in a way that matters (claude-code and grok want the newest release).
- Every flake input sets `inputs.nixpkgs.follows = "nixpkgs"`. Compositor, shell and greeter inputs that brought their own nixpkgs once had a different glibc from the system Mesa, and the greeter boot-looped (2026-10-06).
- Dev-only inputs of inputs are emptied with `follows = ""`, and duplicates follow ours (flake-parts).
- A repo that isn't a flake (themes) gets `flake = false`.
- The user's own projects are `github:boatette/<name>` (monitor-autorotate, selector, toothless). `nrsd`/`nrbd` build them from their working trees in `~/Projects`.
- After adding, removing or changing an input, run `nix run .#write-flake`. The `check-flake-file` check fails while `flake.nix` differs from what it would generate.

### Nix style

- Formatted by nixfmt (`nix fmt`).
- A module function destructures only the arguments it uses, in alphabetical order: `{ config, lib, pkgs, ... }`. deadnix fails the check on unused ones. A module that needs no arguments is a plain attrset.
- Prefer `inherit (inputs.self.constants) fonts;` or `inherit (x) a b;` over repeated paths, and a `let` block for values used more than once.
- Use `lib.getExe pkgs.foo` / `lib.getExe' pkgs.foo "bin"` rather than store paths written out by hand.
- Package lists use `with pkgs; [ ... ]`, plus `++ [ ... ]` for anything not from `pkgs`.
- **Sorting:** lists whose order means nothing (packages, mime types, grammars, extraPackages, kernel modules) are alphabetical. Lists whose order matters keep it: window and layer rules, bar widgets, dock pins, idle steps, session actions. In an attrset, `enable` and `package` come first, then groups separated by blank lines, alphabetical inside a group unless there is a natural order (hjkl, 1 to 9, left to right).
- Generate repetition (`lib.genAttrs`, `lib.concatMapAttrs`) rather than writing out near-identical entries.
- Separate logical groups with a blank line.
- Put a `/* lua */` annotation before a multi-line Lua string so editors highlight it.
- Use `lib.mkBefore`/`lib.mkAfter` when list order matters. niri applies window rules in order, and the general ones in `modules/programs/niri/window-rules.nix` are `mkBefore`.

### Comments

- Few of them, one line each, lowercase, no trailing full stop.
- Explain **why**: an upstream quirk, where a number came from, what breaks without the line. Never restate what the code says; restructure code that needs explaining instead.
- The only markers are `# TODO:` and `# FIX:`. Commented-out config is allowed only on the lines directly under one, for what the marker brings back (see `modules/programs/gaming/steam.nix`).

### Spelling

Australian/British English in file names, names and prose (`colourscheme.nix`, "visualiser"). Upstream option and key names keep their own spelling (`blurBorderColor` in dms' `theme.nix`).

### Other languages

- Lua (nvim runtime): stylua, 4 spaces, 120 columns, double quotes, parentheses on every call (`.stylua.toml`).
- Everything else follows `.editorconfig`: 2 spaces, LF, a final newline.
- treefmt also formats Markdown, JSON and YAML (prettier), shell (shfmt), Python (ruff) and TOML (taplo).

### Neovim

neovim is one nvf build, `packages.nvim`, from `flake.modules.nvf.nvim` in `modules/programs/nvim/`. It is installed system-wide with `EDITOR=nvim`, and provides `vi` and `vim` too.

- `modules/programs/nvim/runtime/` (Lua under `lua/config/`, snippets under `snippets/`) is on the runtime path.
- Each keymap lives in the file of the plugin it needs and is built with `inputs.self.lib.nvim.{cmd,lua,mod}`.
- Pickers, LSP navigation, diagnostics lists and undo history are all snacks.
- AI is `runtime/lua/config/ai.lua`, on `<leader>i`: it runs the `claude` CLI with read-only tools, applies edits itself and shows them as a diff to keep or reject, and puts searches and reviews in the quickfix list. `<leader>if` fixes the diagnostic on the line through the same diff, and `<leader>ic` drafts the message in a commit buffer. No chat window or agent terminal.
- Completion as you type is `runtime/lua/config/complete.lua`: an in-process language server for nvim's own inline completion, answered by one `claude` process kept running. Ghost text is always Claude's, so blink's stays off and its menu is only the language servers', paths, snippets and buffer words.
- Only the tools for editing this config are bundled: nixd, lua-language-server, bash and JSON servers, nixfmt, stylua, shfmt, prettierd, taplo, statix, deadnix and markdownlint. Toolchain servers, formatters, linters and debug adapters (clangd, gopls, pyright, ruff, rust-analyzer, zls, lldb-dap, debugpy, ...) come from each project's devshell through direnv: nvim starts them by name and skips any that isn't on `PATH`. A new project's flake puts them in its `devShells.default`.
- `runtime/lua/config/direnv.lua` follows direnv from inside nvim: entering another project, or saving its `.envrc`, `flake.nix` or `flake.lock`, loads its environment in the background and starts the language servers that brings. It only loads projects already allowed with `direnv allow`, and leaves running servers alone.
- Tasks on `<leader>o` are overseer's, and their errors go to the quickfix list. A template for a tool it doesn't know goes in `runtime/lua/overseer/template/`, as zig's and nix's do.
- `jk` and `kj` leave insert mode, through better-escape.nvim.

## Git

The git settings below come from `modules/programs/git.nix` and `modules/programs/git/signing.nix`.

### Commit messages

- [Conventional Commits](https://www.conventionalcommits.org), as a single subject line: `type(scope): summary`. No body.
- The summary is lowercase, has no trailing full stop and stays under about 70 characters. It says what changed in plain words and doesn't have to be imperative:
  - `fix(ssd): refuse to back up over a backup that was never restored`
  - `refactor(nvim): put each keymap with what it needs`
  - `feat(apps): bambu-studio from the official AppImage`
- Types:

  | Type       | For                                                                                         |
  | ---------- | ------------------------------------------------------------------------------------------- |
  | `feat`     | something new: a program, service, widget, keybind or setting                               |
  | `fix`      | something broken that works again                                                           |
  | `refactor` | changing or removing existing config: tweaks, cleanups, dropping a program or stale setting |
  | `perf`     | faster builds or startup, smaller closures                                                  |
  | `style`    | formatting only, with no change to the output                                               |
  | `docs`     | the README, this file and `AGENTS.md`                                                       |
  | `revert`   | bringing back something that was removed (`revert: re-add claude-code`)                     |

- The scope is the program or module, lowercase and spelled as its file or directory is named: `dux-shell`, `niri`, `nvim`, `qutebrowser`, `monitor-autorotate`. Several scopes are separated by `, ` (`refactor(apps, cli-tools): ...`). Leave the scope out for a change across the whole repo (`refactor: consistency pass`).

### What goes in a commit

- One logical change per commit. A cleanup that touches many programs is a series of scoped commits, not one big one.
- Updating existing inputs is a commit of its own, made by `nix flake update --commit-lock-file` (`nfu`, or `nix flake update <input> --commit-lock-file` for one input). Its message is nix's `flake.lock: Update` with the generated body. Never write one by hand.
- Adding, removing or repointing an input is different. The module that declares it, `flake.nix` regenerated by `write-flake`, and the `flake.lock` change nix writes on the next evaluation all go in one commit.
- `/result` and `.direnv/` are ignored. Never commit build output.
- Commits and tags are SSH-signed automatically (`commit.gpgsign`, `tag.gpgsign`). Don't pass `--no-gpg-sign`. The `allowedSigners` key in `signing.nix` isn't the local `~/.ssh/id_ed25519` that signs, which is why `git log --show-signature` reports unknown validity. Leave that alone unless asked, and never reuse that key for SSH access.

### Branches and history

- `master` is the only long-lived branch. It is pushed to `origin` (`git@github.com:boatette/nix.git`, public).
- Small changes are committed straight to `master`.
- A larger effort gets its own branch, named after the topic in plain lowercase with no prefix: `sweep`, `stable`, `monitor-autorotate`. It is merged back with `git merge --no-ff <branch>`, keeping git's default `Merge branch '<branch>'` message, and then deleted.
- Otherwise history stays linear. `pull.rebase` is on, with `rebase.autoStash` and `rebase.updateRefs`, so `git pull` rebases local commits. `rerere` is on, and conflicts are shown in `zdiff3` style.
- `push.autoSetupRemote` and `push.followTags` are on, so a new branch's first push sets its upstream, and tags travel with the commits.

### What an agent may do

- Commit, branch, merge or push only when asked.
- When a change is finished and you weren't asked to commit, end your reply with the command that would commit it, in a code block, for the user to run or approve. Name the exact files (no `git add -A`) and follow [Commit messages](#commit-messages):

  ```sh
  git add modules/programs/zsh/aliases.nix CLAUDE.md
  git commit -m "feat(zsh): make nwf run nix write flake"
  ```

  Several logical changes get one command each.

- Never amend, rebase or force-push commits that are already on `origin`.
- Nix only sees files git tracks, so `git add` (or `git add -N`) a new file before building, even if it won't be committed yet.

## Making a change, step by step

For any edit, however small:

1. **Find what already exists.** `grep -rn '<name or command>' modules packages` before writing anything. A value or command may already be defined in a `let` block, just not exported.
2. **Put it where its kind lives.** Shared values go in `constants`, shared functions and command strings in `flake.lib` (see the helper table), and the module that uses them only references them. Never copy a string or function into a second file to get around an error.
3. **Make the smallest edit**, matching the file's existing style.
4. **`git add -N` any new file.**
5. **Verify the exact thing you changed** by evaluating it (below), then run the fast checks. Only then, if asked, the full `nix flake check`.
6. **If it fails, fix the cause in the right place.** Read the error, find which name is missing and why. Don't revert to a worse design that happens to evaluate.

### How `flake.lib` and `flake.constants` work

Each is an ordinary attrset that several files add to. A name is only reachable as `inputs.self.lib.<group>.<name>` if it is in the attrset the file returns: a name bound in that file's `let` block is private. To expose one, add it to the returned set (for `rebuild.nix`, the `inherit ( ... ) ;` list).

### Worked example: an alias for a rebuild command

Task: make `nwf` run `nix run .#write-flake`.

1. `grep -rn write-flake modules` shows `writeFlake` already defined in `modules/nix/rebuild.nix`, but only in its `let` block.
2. Add `writeFlake` to that file's `inherit` list, so it becomes `inputs.self.lib.rebuild.writeFlake`.
3. In `modules/programs/zsh/aliases.nix`, which already has `inherit (inputs.self.lib) rebuild;`, add `nwf = rebuild.writeFlake;` beside `nfu`.
4. Evaluate it: `nix eval --raw .#nixosConfigurations.aspire.config.home-manager.users.boatette.home.shellAliases.nwf` prints the command.
5. Add it to the alias table below.

Wrong: defining `writeFlake = "(cd ${flakeDir} && nix run .#write-flake)";` again in `aliases.nix`. It evaluates, but now the command lives in two places and `nfu` and `nwf` can drift apart.

### Reading errors

| Error says                                             | Usually means                                                                                          |
| ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------ |
| `attribute '<x>' missing`                              | `<x>` isn't exported (only in a `let`), is misspelt, or is reached by the wrong path                   |
| `undefined variable '<x>'`                             | `<x>` isn't in scope: add it to the module's arguments or `inherit` it in the `let`                    |
| `path '...' does not exist` / a new file seems ignored | the file isn't tracked by git: `git add -N <file>`                                                     |
| `The option '<x>' does not exist`                      | a wrong option name, or it is set in the wrong module (`nixos` vs `homeManager`); look it up with nixd |
| `check-formatting` fails                               | run `nix fmt` (trailing whitespace counts)                                                             |
| `check-deadnix` fails                                  | a function argument or `let` binding is unused: remove it                                              |
| `check-flake-file` fails                               | an input changed: `nix run .#write-flake`                                                              |

`nix eval` and `nix build` print the file and line of the failing expression further up; `--show-trace` gives more.

### Evaluating what you changed

Evaluate the option you touched rather than building everything:

| Changed                   | Evaluate                                                                                             |
| ------------------------- | ---------------------------------------------------------------------------------------------------- |
| a system option           | `nix eval .#nixosConfigurations.aspire.config.<option>`                                              |
| a home-manager option     | `nix eval .#nixosConfigurations.aspire.config.home-manager.users.boatette.<option>`                  |
| `flake.lib` or a constant | `nix eval .#lib.<name>` / `nix eval .#constants.<name>` (add `--raw` for a string)                   |
| a local package           | `nix build .#<name>`                                                                                 |
| anything, as a final pass | `nix build .#checks.x86_64-linux.{formatting,deadnix,statix} --no-link`, then the system's `drvPath` |

## Checking a change

| Command                                                                      | What it does                                                                                      |
| ---------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| `nix fmt`                                                                    | formats the tree with treefmt                                                                     |
| `nix flake check`                                                            | builds every package and the system, and runs deadnix, statix and the formatting check            |
| `nix build .#checks.x86_64-linux.<name>`                                     | one check: `statix`, `deadnix`, `formatting`, `check-flake-file`, `package-<name>`, `host-aspire` |
| `nix eval .#nixosConfigurations.aspire.config.system.build.toplevel.drvPath` | evaluates aspire without building it                                                              |
| `nix build .#nixosConfigurations.aspire.config.system.build.toplevel`        | builds aspire without activating it                                                               |
| `nix run .#install -- --dry-run`                                             | the install plan and disko's script, changing nothing                                             |

- `nix flake check` builds the full system, so it is slow after an input update. Evaluate first. It leaves out `packages.iso`, which compresses that whole system again; build it with `nix build .#iso` when asked.
- `nix fmt -- --ci` is not read-only: it rewrites unformatted files, then fails.
- The devshell (direnv `use flake`) provides treefmt, deadnix and statix.
- **To prove a cleanup changes nothing**, compare the `drvPath` of the system and every package before and after, and run `nix-diff` on any pair that differs. `install` always changes, because it embeds the flake source. A change that only reorders a list changes the derivation too; compare the sorted package and file sets instead.
- To check a derivation evaluates without building it, use `builtins.unsafeDiscardOutputDependency drv.drvPath`. Writing a plain `drvPath` to a file builds the derivation.

### Rebuilding

The shell aliases come from `inputs.self.lib.rebuild` (`modules/nix/rebuild.nix`):

| Alias                 | Runs                                                                                                                                                                            |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `nrs` / `nrb` / `nrt` | `nh os switch` / `boot` / `test` on the flake                                                                                                                                   |
| `nrsd` / `nrbd`       | the same, with `--override-input` pointing each of the user's own inputs at its working tree in `~/Projects`, so uncommitted changes there are built (new files need `git add`) |
| `nrd`                 | `nixos-rebuild dry-build`                                                                                                                                                       |
| `nwf`                 | `nix run .#write-flake`, regenerating `flake.nix`                                                                                                                               |
| `nfu`                 | `write-flake`, then `nix flake update --commit-lock-file`                                                                                                                       |
| `nup`                 | `nfu`, then switch                                                                                                                                                              |
| `ncl`                 | `nh clean all --keep 5 --keep-since 7d`                                                                                                                                         |

Don't switch, test, boot into or update the lock unless asked. Build or evaluate to verify instead. Activating changes the running session, which is the one you are in.

## Runtime traps

Things that pass the checks but go wrong on the running system.

### Dux

- **The settings GUIs write to the files nix does.** dms keeps `~/.config/dms/settings.json`, `~/.config/dms/plugin_settings.json` and `~/.local/state/dms/session.json` itself, Dux Files `~/.config/dfiles/ui-settings.json` and Dux Calendar `~/.config/dankcal/ui-settings.json`. home-manager merges nix's values into them on every activation, which is each switch and each boot:
  - a key nix sets goes back to nix's value then, so a change made in the GUI to one of those doesn't last
  - a list is replaced whole, not merged
  - a key that nix stops setting keeps its last value in the file, until it is reset in the GUI or deleted from the file
- dms also reads `~/.config/dms/config.d/*.json` over its settings. Don't use it: Dux Music, which follows dms' look, only reads `settings.json`, and with a read-only file there dms says that no setting will be saved.
- dms ignores a setting it doesn't know without a word. The names and defaults are in its source, in `SettingsSpec.js` and `SessionSpec.js` (`quickshell/Common/settings/`) and the `Shared*Spec.js` files they import from `dux-qml-common`.
- A bar needs its `screenPreferences`, or it shows on no output.
- Plugins come from `dux-plugin-registry`. One is installed and enabled by having an entry in `programs.dux-shell.pluginSettings` (`modules/programs/dux-shell/plugins.nix`), and its bar widget goes by the same id in `bar.nix`. Our own (`on-battery/`) also sets its `src`, in `battery.nix`. A launcher plugin answers every search, not only those with its trigger, unless `launcherPluginVisibility` says otherwise.
- `dms ipc call <target> <function>` does everything a keybind can; `dms ipc list` lists it all. An empty last argument has to be passed as one, which is why some binds in `modules/programs/niri/binds.nix` end in a space.
- Dux Files stays on its own purple theme if it starts before dms has first written `dms-colors.json`, in a new home for instance. `dfiles restart` fixes it.
- The greeter copies the shell's settings, theme and wallpaper from the store each time it starts, so it matches after a switch without any syncing. It runs as its own user, so what it shows (the cursor theme, say) has to be in `environment.systemPackages`.

### niri

- home-manager generates `config.kdl` and runs `niri validate` on it at build time. A rule or anything else that repeats goes in `settings._children`, in order.
- dms can write niri config of its own to `~/.config/niri/dms/`. Nothing includes it, so its settings for niri's look, outputs and binds have no effect.
- In a workspace action a number is the position on the focused output, and a string is a name. The five workspaces on `eDP-1` are named `"1"` to `"5"` only so that they stay while empty.
- A program that draws its own translucency (foot, the Dux apps) needs `opacity = 1.0`, or it is faded twice when unfocused.
- **Blur is "xray" by default**, showing the wallpaper and none of the windows in between. Whatever sits over windows (floating windows, dms' popups, selector) has `background-effect.xray = false`.
- Apps can shape their own blur through `ext-background-effect`, and the request beats a rule. foot asks for no blur unless its own `blur` is on (`modules/programs/foot.nix`), and GTK 4 apps ask for none.
- The wallpaper is dms' `quickshell` layer, placed in niri's backdrop so that the overview has it too. That needs the transparent `layout.background-color`.
- A change made with `niri msg output` lasts until niri restarts.
- Nested in another compositor, for testing, niri's `Mod` is Alt, so `Mod+Q` and `Mod+Alt+Q` become the same key. Set `input.mod-key-nested`.

### System

- **Firmware** is only what aspire's drivers load (`modules/hosts/aspire/firmware.nix`): i915/xe, the MediaTek MT7961 wifi and bluetooth, Realtek ethernet and SOF audio. New hardware that needs firmware (a USB wifi adapter, a dock) gets its files added there.
- **Impermanence:** `/` is a fresh subvolume on every boot. System state that must survive goes in the preserve lists in `modules/system/impermanence.nix`, and previous roots stay in `old_roots` for 30 days. `/home`, `/nix`, `/var/log` and `/persist` are kept. Users are immutable (`passwd` does nothing); passwords are files in `/persist/passwords/<user>`.
- Changes to `home.sessionVariables` don't reach a session that is already running.
- home-manager moves a conflicting file it doesn't manage to `<file>.bak`. If that `.bak` already exists, activation fails.
- Programs that need the NVIDIA GPU (prismlauncher, the Bedrock launcher, games) get `nvidiaOffloadWrap` or `nvidiaOffloadEnv`. Everything else stays on the Intel GPU.
- `/mnt/storage` is an external SSD, automounted with `nofail`. Backups (`ssd`) and ComfyUI live there.
- The generated NixOS and home-manager option manuals are off for faster rebuilds; look options up with nixd or the `nixopt` and `hm` search engines.

### Shell

The user's shell is zsh with aliases: `cat` is bat, `ls` is eza and `cd` is zoxide. In commands and scripts use `command cat`, or call the tool you mean directly. Run anything that loops, waits or backgrounds as a bash script with a `timeout`.
