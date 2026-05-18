# dotfiles

## Setup

### 1. Install Nix

[Determinate Nix installer](https://github.com/DeterminateSystems/nix-installer):

```sh
curl -fsSL https://install.determinate.systems/nix | sh -s -- install
```

Pinned version:

```sh
VERSION="v3.12.2"
curl -fsSL https://install.determinate.systems/nix/tag/${VERSION} | sh -s -- install
```

### 2. Apply the configuration

```sh
nix run .#switch
```

### 3. Install git hooks

Via [git-hooks.nix](https://github.com/cachix/git-hooks.nix). Entering the
dev shell installs the hooks into `.git/hooks`:

```sh
nix develop
```

## Garbage collection

```sh
sudo nix-collect-garbage --delete-older-than 14d
nix-collect-garbage --delete-older-than 14d
```
