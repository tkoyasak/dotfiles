{ lib, pkgs, ... }:
{
  imports =
    let
      importApps = dir: builtins.readDir dir |> lib.mapAttrsToList (name: _: dir + "/${name}");
    in
    importApps ../apps;

  home.packages =

    # nixpkgs
    # Browse packages on https://search.nixos.org/packages
    with pkgs;
    [
      # CLI packages
      # LSP/formatter/linter packages live in each project's
      # flake.nix devShell, auto-loaded via direnv. The dotfiles repo
      # itself follows the same rule — see flake-module.nix's
      # devShells.default + .envrc.
      # CLIs with an upstream x86_64-darwin release come from mise instead
      # (see apps/mise); only those without one stay here.
      defuddle
      fd
      ffmpeg
      pkfire
      python3
      xdg-ninja
      zstd

      # macOS GUI app packages
      obsidian
      raycast
      spotify
    ]

    # brew-nix packages (Homebrew casks managed via Nix)
    # Browse casks on https://brew.sh
    ++ (with pkgs.brewCasks; [
    ]);
}
