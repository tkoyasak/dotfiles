# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
nix run .#switch   # Apply configuration (runs darwin-rebuild switch)
nix run .#build    # Build only (don't apply)
nix run .#update   # Update flake.lock
nix run .#fmt      # Format with nixfmt + oxfmt
```

## Adding Apps

Create `apps/<name>/default.nix` and it will be auto-imported by `packages.nix`.

```nix
# Template for apps/<name>/default.nix
{ pkgs, config, ... }:
{
  home.packages = [ pkgs.<package> ];

  # Place config files
  xdg.configFile."<name>/config".source = ./config;

  # Environment variables
  home.sessionVariables = {
    EXAMPLE_HOME = "${config.xdg.dataHome}/<name>";
  };
}
```

## Gotchas

### home.sessionPath doesn't work with nix-darwin

Paths added via `home.sessionPath` won't appear in PATH. nix-darwin manages PATH, so home-manager skips PATH generation.

Use `programs.zsh.envExtra` instead:

```nix
programs.zsh.envExtra = ''
  path=("${config.xdg.dataHome}/cargo/bin" $path)
'';
```

### Cross-module references

```nix
# Reference values defined in other modules (e.g., git/default.nix)
config.programs.git.settings.ghq.root  # returns a list
builtins.head config.programs.git.settings.ghq.root  # first element
```
