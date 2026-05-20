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
      # flake.nix (`nix develop`), not here. Exceptions: nil/nixd (Nix
      # LSP for editing this repo), oxfmt (used by `nix run .#fmt`),
      # gitleaks (also wired via git-hooks.nix; kept for ad-hoc use).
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
      nil
      nixd
      opencode
      oxfmt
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
