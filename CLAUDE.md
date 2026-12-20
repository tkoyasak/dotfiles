# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

This is a personal macOS dotfiles repo built on **nix-darwin + home-manager**, wired
together with **flake-parts**. Target host: `MacBookPro` (`x86_64-darwin`).

## Commands

```bash
nix run .#switch   # Activate the system config (sudo nix-darwin switch, --impure)
nix run .#build    # Build the system config without activating
nix run .#update   # Update flake.lock (nix flake update)
nix run .#check    # nix flake check (eval only, --no-build)
nix run .#help     # List all available commands
mise run fmt       # Format with treefmt (nixfmt + oxfmt)
mise run check     # Check formatting and scan unpushed commits for secrets
```

jj never runs git hooks, so run `mise run check` after committing and before pushing.

Run `nix run .#build` to check a change. Leave `nix run .#switch` to the user: it asks
for the sudo password, which an agent cannot type.

`switch`/`build` pass `--impure` because the username is read at eval time via
`builtins.getEnv "USER"` (see `flake.nix` `host.username`). `switch` re-exports
`USER`/`HOME` through `sudo` so that lookup still resolves to the invoking user.

## Layout

- **`flake.nix`** — inputs + the `host` definition (username, `hostname = "MacBookPro"`,
  `system`, and the list of `modules`). Imports `flake-module.nix`.
- **`flake-module.nix`** — the flake-parts module. Defines the `host` option, builds
  `darwinConfigurations.<hostname>` via nix-darwin, declares the `.#switch`/`.#build`/…
  apps, and `devShells.default`.
- **`mise.toml`**, **`treefmt.toml`** — this repo's formatters and the `fmt` / `check`
  tasks.
- **`.agents/`** — this repo's Claude Code skills and `settings.json` (hooks).
  Activation links them into the gitignored `.claude/`.
- **`modules/`** — system-level nix-darwin modules listed in `flake.nix` `host.modules`:
  - `apps.nix` — Homebrew `brews` / `casks` / `masApps`.
  - `home-manager.nix` — wires home-manager into nix-darwin and imports `../home`.
  - `host-users.nix` — user account / `system.primaryUser`.
  - `overlays.nix` — nixpkgs overlays (brew-nix, helix) plus
    custom packages (`pkfire`).
  - `system.nix` — `nix.enable = false` (Nix is managed by Determinate Nix; edit
    `/etc/nix/nix.custom.conf` to configure the daemon).
  - `_*.nix` files are gitignored / machine-local; don't rely on them.
- **`home/`** — the home-manager user config. `default.nix` (home basics, XDG, aliases)
  imports `packages.nix`, which **auto-imports every `apps/*/` directory** and holds the
  global `home.packages` list.
- **`apps/`** — one directory per tool, each a home-manager module (see below).
- **`docs/`**, **`README.md`** — notes; not evaluated by Nix.

## Adding Apps

Installing a tool follows the `add-tool` skill (`.agents/skills/add-tool`). An
`apps/<name>/default.nix` holds only its config and shell wiring. It is auto-imported
by `home/packages.nix` (which reads every entry under `apps/`), so no manual wiring is
needed.

```nix
# Template for apps/<name>/default.nix
{ config, ... }:
{
  # Place config files (read-only symlink into the nix store)
  xdg.configFile."<name>/config".source = ./config;

  # Environment variables
  home.sessionVariables = {
    EXAMPLE_HOME = "${config.xdg.dataHome}/<name>";
  };

  # PATH additions work via home.sessionPath (see apps/go, apps/rust).
  home.sessionPath = [ "${config.xdg.dataHome}/<name>/bin" ];
}
```

## Conventions

### Global CLIs come from mise where upstream ships an Intel binary

nixpkgs stops building x86_64-darwin after 26.05, so global CLIs/runtimes are
installed by mise (`apps/mise` `globalConfig.tools`), and their `apps/<tool>`
modules set `package = null` (or wire shell init by hand when the module needs a
package). Only tools without an upstream x86_64-darwin release stay in nixpkgs.

### Dev toolchains live in devShells, not global packages

LSPs / formatters / linters belong in each project's own devShell or `mise.toml`,
auto-loaded via direnv or mise — **not** in this repo's global `home.packages`. The
dotfiles repo follows its own rule: `flake-module.nix`'s `devShells.default` (entered
via `.envrc`'s `use flake`) provides `nil` and `nixd`, and `mise.toml` provides the
formatters that `treefmt.toml` wires up.

### Package managers wait out new releases

npm, pnpm, bun (`apps/npm`) and mise (`apps/mise`) skip releases younger than 7 days,
so a compromised version is usually caught and yanked before it can be installed. Give
any new package manager the same setting, with its unit in a comment, since each tool
counts in a different one.

### Cross-module references

```nix
# Reference values defined in other modules (e.g., git/default.nix)
config.programs.git.settings.ghq.root        # returns a list
builtins.head config.programs.git.settings.ghq.root  # first element
```

### Agent rules and skills

`apps/agents/rules/` and `apps/agents/skills/` are global: activation installs them for
every project, so they never mention this repo, and each rule starts with an H1 naming
its topic. Skills for this repo alone go in `.agents/skills/`. Write all of them for
agents: terse paragraphs of punctuated sentences, headings and lists only where the user
asks, and no detail an agent can discover itself. Show a draft and wait for approval
before adding or redesigning one; apply small edits the user dictates directly.

`apps/agents/default.nix` manages Agent Skills declaratively via
[agent-skills-nix](https://github.com/Kyure-A/agent-skills-nix), rsyncing skill bundles
from flake inputs into the Claude / agents skill directories. claude-code resources
(`agentsDir`, `commandsDir`, etc.) are opt-in once `apps/agents/<dir>/` has real files —
empty dirs are dropped from the store snapshot.
