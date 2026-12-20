# CLAUDE.md

Personal macOS dotfiles on nix-darwin and home-manager, wired with flake-parts, for one host: `MacBookPro` (`x86_64-darwin`).

## Commands

```bash
nix run .#build    # Build the system config without activating
nix run .#switch   # Activate it (sudo)
nix run .#check    # nix flake check, eval only
nix run .#update   # Update flake.lock
mise run fmt       # Format with treefmt
mise run check     # Check formatting and scan unpushed commits for secrets
```

Run `nix run .#build` to check a change, and leave `switch` to the user: it asks for the sudo password, which an agent cannot type. jj never runs git hooks, so run `mise run check` after committing and before pushing. `build` and `switch` pass `--impure` because `flake.nix` reads the username with `builtins.getEnv "USER"`.

## Layout

`flake.nix` holds the inputs and the `host` definition, and `flake-module.nix` builds the nix-darwin system, the `.#` apps and the devShell from it. `modules/` holds the nix-darwin modules; its `_*.nix` files are gitignored and machine-local, so don't rely on them. Determinate Nix manages Nix itself (`nix.enable = false`), so daemon settings go in `/etc/nix/nix.custom.conf`. `home/packages.nix` imports every directory under `apps/`, one home-manager module per tool, so a new `apps/<tool>/` needs no wiring. `.agents/` holds this repo's Claude Code skills and hooks, which activation links into the gitignored `.claude/`.

## Conventions

Add tools with the `add-tool` skill. Global CLIs come from mise (`apps/mise`) because nixpkgs stops building x86_64-darwin after 26.05; their `apps/<tool>` modules set `package = null`, and only tools with no upstream x86_64-darwin release stay in nixpkgs.

LSPs, formatters and linters belong in each project's devShell or `mise.toml`, not in global packages. This repo follows the same rule: its devShell provides `nil` and `nixd`, and `mise.toml` provides the formatters.

npm, pnpm, bun (`apps/npm`) and mise (`apps/mise`) skip releases younger than 7 days, so a compromised version is usually caught and yanked before it can be installed. Give any new package manager the same setting, with its unit in a comment, since each tool counts in a different one.

`apps/agents/rules/` and `apps/agents/skills/` are global: activation installs them for every project, so they never mention this repo, and each rule starts with an H1 naming its topic. Skills for this repo alone go in `.agents/skills/`. Skills from flake inputs are enabled one by one in `apps/agents/default.nix`, never a whole source at once. Write rules and skills for agents: terse paragraphs of punctuated sentences, headings and lists only where the user asks, and no detail an agent can discover itself. Show a draft and wait for approval before adding or redesigning one; apply small edits the user dictates directly.
