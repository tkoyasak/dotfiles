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
      # Exception: gitleaks is also wired via git-hooks.nix but kept here
      # for ad-hoc CLI use outside `nix develop`.
      ast-grep
      bat
      cursor-agent
      entire
      fd
      ffmpeg
      gh
      ghq
      gitleaks
      jdk25_headless
      jq
      lazygit
      lazyjj
      opencode
      pkl
      prek
      procs
      python3
      ripgrep
      roots
      secretspec
      # vite-plus  # blocked by upstream pnpmDeps hash mismatch in nix-vite-plus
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
