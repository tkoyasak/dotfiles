# dotfiles

1. Install nix via https://github.com/DeterminateSystems/nix-installer

```sh
curl -fsSL https://install.determinate.systems/nix | sh -s -- install
```

```sh
VERSION="v3.12.2"
curl -fsSL https://install.determinate.systems/nix/tag/${VERSION} | sh -s -- install
```

2. Apply the configuration

```sh
nix run .#switch
```

3. Install git hooks via [prek](https://prek.j178.dev)

```sh
prek install
```
