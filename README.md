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

### 3. Check before pushing

The repo has no git hooks, and jj would not run them anyway. Run the format
check and the secret scan of unpushed commits by hand:

```sh
mise run check
```

## Garbage collection

```sh
sudo nix-collect-garbage --delete-older-than 14d
nix-collect-garbage --delete-older-than 14d
```
