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
      actionlint
      ast-grep
      bat
      cursor-agent
      devenv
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
      oxlint
      pinact
      pkl
      pkl-lsp
      prek
      procs
      python3
      ripgrep
      roots
      rumdl
      secretspec
      # vite-plus  # blocked by upstream pnpmDeps hash mismatch in nix-vite-plus
      xdg-ninja
      zizmor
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
