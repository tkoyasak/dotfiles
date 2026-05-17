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
      # amp
      # ast-grep
      atlas
      bat
      # bitwarden-cli
      # bun
      # bws
      # cargo-component
      cargo-deny
      cargo-edit
      # cargo-generate
      cargo-llvm-cov
      # cargo-make
      # cargo-mutants
      cargo-outdated
      cargo-shear
      cursor-agent
      # devenv
      entire
      fd
      flatbuffers
      ffmpeg
      flatbuffers
      # gcc
      # gdal
      gh
      ghq
      gitleaks
      jdk25_headless
      jq
      # jre25_minimal
      lazygit
      lazyjj
      ni
      nil
      nixd
      # oha
      opencode
      oxfmt
      oxlint
      pinact
      pkl
      pkl-lsp
      prek
      procs
      protobuf
      python3
      # qgis
      ripgrep
      roots
      rumdl
      secretspec
      # sqlc
      # steel
      # t-rec
      # tree-sitter
      # ts_query_ls
      tsgolint
      typescript-language-server
      # typos
      # uv
      vite-plus
      # wasm-pack
      # wrkflw
      xdg-ninja
      zizmor
      zstd

      # macOS GUI app packages
      # aerospace
      # brave
      # chatgpt
      # code-cursor
      # discord
      # docker
      # google-chrome
      obsidian
      raycast
      # secretive
      spotify
      # vscode
      # zoom-us
    ]

    # brew-nix packages (Homebrew casks managed via Nix)
    # Browse casks on https://brew.sh
    ++ (with pkgs.brewCasks; [
      # macOS GUI app packages
      # arc
      # figma
      # flux-app
      # gyazo
      # notion
    ]);
}
