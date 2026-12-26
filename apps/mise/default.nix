{ config, ... }:
{
  # Shims make mise tools resolvable outside interactive shells (GUI apps,
  # non-interactive scripts), where `mise activate` never runs.
  home.sessionPath = [ "${config.xdg.dataHome}/mise/shims" ];

  # mise: user-level tool/runtime version manager, added as the escape hatch
  # for the x86_64-darwin nixpkgs EOL. nixpkgs 26.05 is the last release to
  # build Intel darwin, so after it goes out of support (end of 2026) the
  # Hydra cache for this host stops. mise's aqua/ubi backends pull prebuilt
  # binaries straight from upstream GitHub releases, so Intel CLI tools stay
  # updatable without the nixpkgs cache or Homebrew bottles.
  #
  # Scope: global user CLI tools only. Project dev toolchains still come from
  # each repo's flake devShell via direnv (see AGENTS.md) — mise is not a
  # replacement for that.
  #
  # Every global CLI with an upstream x86_64-darwin release lives here; tools
  # configured by an apps/<tool> module set `package = null` there (or, where
  # the module requires a package, drop it and init the shell by hand).
  # Still on nixpkgs, for lack of an Intel macOS binary upstream or because
  # the nix build is deliberate: git, direnv, atuin, delta, eza, lazyjj,
  # helix (flake overlay), and the rest of home/packages.nix. mise itself
  # comes from upstream's prebuilt binary via modules/overlays.nix.
  programs.mise = {
    enable = true;

    enableZshIntegration = true;
    enableFishIntegration = true;

    globalConfig = {
      settings = {
        experimental = true;
        minimum_release_age = "7d";
      };

      # Within each group: registry names first, then backend-prefixed names,
      # each in alphabetical order of the whole key.
      tools = {
        # Runtimes and package managers
        bun = "latest";
        deno = "latest";
        go = "latest";
        node = "26";
        # uv finds this through the shim on PATH (see apps/uv).
        python = "3.13";
        rust = {
          version = "stable";
          # Not llvm-tools-preview: rustup lists it as llvm-tools, so mise never
          # finds the -preview name and reinstalls rust on every exec.
          components = "rust-src,rust-analyzer,clippy,rustfmt,llvm-tools";
          targets = "wasm32-unknown-unknown";
        };
        uv = "latest";
        # aqua's registry entry lacks darwin/amd64, but upstream releases ship
        # a standalone pnpm-darwin-x64 binary.
        "github:pnpm/pnpm" = "latest";
        # The release tarball ships only vp; vpr and vpx are argv0 aliases
        # that the npm package and Homebrew formula provide as extra links.
        "github:voidzero-dev/vite-plus" = {
          version = "latest";
          postinstall = ''ln -sf vp "$MISE_TOOL_INSTALL_PATH/vpr" && ln -sf vp "$MISE_TOOL_INSTALL_PATH/vpx"'';
        };

        # Coding agents
        antigravity-cli = "latest"; # TODO: config
        claude-code = {
          version = "latest";
          minimum_release_age = "5h";
        };
        codex = "latest";
        opencode = "latest";

        # Git and GitHub; apps/gh links the gh-* extensions into gh's
        # extension dir.
        gh = "latest";
        ghq = "latest";
        jujutsu = "latest";
        lazygit = "latest";
        "aqua:github/gh-stack" = "latest";
        "aqua:k1LoW/git-wt" = "latest";
        # The github: extensions release bare binaries named darwin-amd64 etc.,
        # so name the bin.
        "github:fchimpan/gh-slimify" = {
          version = "latest";
          bin = "gh-slimify";
        };
        "github:github/gh-pr-artifact" = {
          version = "latest";
          bin = "gh-pr-artifact";
        };
        # Every release so far is a prerelease, which mise skips by default.
        # "github:GitHubSecurityLab/gh-secure" = {
        #   version = "latest";
        #   bin = "gh-secure";
        #   prerelease = true;
        # };
        "github:k1LoW/roots" = "latest";

        # Others
        ast-grep = "latest";
        bat = "latest";
        betterleaks = "latest";
        cloudflare-cf = "latest";
        cloudflared = "latest";
        dust = "latest";
        fd = "latest";
        fzf = "latest";
        jq = "latest";
        just = "latest";
        pinact = "latest";
        # Upstream dropped pkl-macos-amd64 after 0.32.2.
        pkl = "0.32.2";
        prek = "latest";
        restic = "latest";
        ripgrep = "latest";
        starship = "latest";
        television = "latest";
        tmux = "latest";
        yazi = "latest";
        zellij = "latest";
        zizmor = "latest";
        zoxide = "latest";
        # Upstream ships no x86_64-apple-darwin binary; build from crates.io.
        "cargo:hk" = "latest";
        # No upstream macOS binary; conda-forge ships an osx-64 build.
        "conda:ffmpeg" = "latest";
        "github:cachix/secretspec" = "latest";
        "github:dalance/procs" = "latest";
        "github:h4ckf0r0day/obscura" = "latest";
        "npm:defuddle" = "latest";
      };
    };
  };
}
