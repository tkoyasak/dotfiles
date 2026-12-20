# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

This is a personal macOS dotfiles repo built on **nix-darwin + home-manager**, wired
together with **flake-parts**. Target host: `MacBookPro` (`x86_64-darwin`).

## Commands

```bash
nix run .#switch   # Activate the system config (sudo nix-darwin switch, --impure)
nix run .#build    # Build the system config without activating
nix run .#update   # Update flake.lock (nix flake update)
nix run .#fmt      # Format with treefmt (nixfmt + oxfmt)
nix run .#check    # nix flake check (eval only, --no-build)
nix run .#help     # List all available commands
```

`switch`/`build` pass `--impure` because the username is read at eval time via
`builtins.getEnv "USER"` (see `flake.nix` `host.username`). `switch` re-exports
`USER`/`HOME` through `sudo` so that lookup still resolves to the invoking user.

## Layout

- **`flake.nix`** — inputs + the `host` definition (username, `hostname = "MacBookPro"`,
  `system`, and the list of `modules`). Imports `flake-module.nix`, treefmt-nix, and
  git-hooks-nix.
- **`flake-module.nix`** — the flake-parts module. Defines the `host` option, builds
  `darwinConfigurations.<hostname>` via nix-darwin, declares the `.#switch`/`.#build`/…
  apps, the treefmt + pre-commit (gitleaks, treefmt) hooks, and `devShells.default`.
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
- **`docs/`**, **`README.md`**, **`TODO.md`** — notes; not evaluated by Nix.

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

LSPs / formatters / linters belong in each project's own `flake.nix` devShell,
auto-loaded via direnv — **not** in this repo's global `home.packages`. The dotfiles
repo follows its own rule: `flake-module.nix`'s `devShells.default` (entered via
`.envrc`'s `use flake`) provides this repo's editing toolchain (`nil`, `nixd`, and the
treefmt programs).

### treefmt is the single source of truth for formatters

Formatters/linters are declared once via `programs.<name>.enable = true` under
`perSystem.treefmt` in `flake.nix`. That same set is exposed to both `nix run .#fmt`
and the dev shell's editor CLI, so add a tool there rather than duplicating it.

### Cross-module references

```nix
# Reference values defined in other modules (e.g., git/default.nix)
config.programs.git.settings.ghq.root        # returns a list
builtins.head config.programs.git.settings.ghq.root  # first element
```

### Agent skills

`apps/agents/default.nix` manages Agent Skills declaratively via
[agent-skills-nix](https://github.com/Kyure-A/agent-skills-nix), rsyncing skill bundles
from flake inputs into the Claude / agents skill directories. claude-code resources
(`agentsDir`, `commandsDir`, etc.) are opt-in once `apps/agents/<dir>/` has real files —
empty dirs are dropped from the store snapshot.
