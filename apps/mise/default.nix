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
  # each repo's flake devShell via direnv (see CLAUDE.md) — mise is not a
  # replacement for that.
  #
  # Migration is incremental: move a tool out of nixpkgs (home.packages or
  # apps/<tool>) into globalConfig.tools below only once its nixpkgs build
  # goes stale. Nothing is migrated yet.
  programs.mise = {
    enable = true;

    enableZshIntegration = true;
    enableFishIntegration = true;

    globalConfig = {
      tools = {
        # e.g. ripgrep = "latest";
        claude-code = "latest";
      };
    };
  };
}
