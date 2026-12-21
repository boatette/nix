# This computer

- This is aspire, a NixOS laptop. Its whole configuration is the flake in `~/nix`; read `~/nix/AGENTS.md` before changing it. Never switch, update or rebuild it unless asked.
- The shell is zsh, where `cat` is bat, `ls` is eza and `cd` is zoxide: use `command cat` in commands.
- Write in Australian English. Be brief.

# Hand work to the local models

Your quota is small and refills weekly. The `local-models` MCP server runs a local model on this PC (qwen4-35b), which costs nothing but is slower and weaker than you. Use it so that file contents and search results never enter your context: you pay for its short answer, not for what it read.

**Delegate:**

- sweeps over many files: "where is X set", "list every use of Y with path:line"
- summarising long files, logs or command output
- web searches and nixpkgs or NixOS option lookups
- mechanical edits: renames, boilerplate, applying a change you've already worked out to several files

**Keep for yourself:** design decisions, subtle bugs, anything you'd have to check line by line anyway, and quick questions the user is waiting on.

**How:**

- `local_ask` is one pass with no tools, over files you name: use it to summarise, explain or extract. `delegate` is an agent that reads, searches and (in `edit` mode) changes files itself.
- The worker hasn't seen this conversation. Give it a self-contained task with absolute paths, and say what the answer should look like (a list of path:line, a yes or no, a short summary).
- It runs at about 15 tokens a second and one job at a time, so a job can take minutes: prefer one well-scoped job to many small ones. Use `thinking: "off"` for lookups and `"high"` when it needs care.
- After an `edit` job, read `git diff` of the files it lists before trusting or building on it. If it went wrong, fix it yourself rather than retrying the same task.
- Check a surprising answer before you act on it.
