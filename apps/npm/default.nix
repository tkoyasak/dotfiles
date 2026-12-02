{ config, pkgs, ... }:
let
  iniFormat = pkgs.formats.keyValue { };
  yamlFormat = pkgs.formats.yaml { };
in
{
  # node, bun, deno and pnpm are installed via mise (see apps/mise).

  # --- npm ---
  programs.npm = {
    enable = true;
    package = null;

    # https://docs.npmjs.com/cli/v11/using-npm/config
    settings = {
      allow-git = "none";
      audit = true;
      audit-level = "high";
      engine-strict = true;
      ignore-scripts = true;
      min-release-age = 7; # days
      save-exact = true;
      strict-peer-deps = true;
      yes = false;

      registry = "https://npm.flatt.tech";
    };
  };

  # --- bun ---
  programs.bun = {
    enable = true;
    package = null;
    # Needs a package for the lockb textconv; bun.lock is text anyway.
    enableGitIntegration = false;

    # https://bun.com/docs/runtime/bunfig
    settings = {
      install = {
        exact = true;
        ignoreScripts = false;
        minimumReleaseAge = 604800; # seconds (= 7 days)

        registry = "https://npm.flatt.tech";

        globalDir = "${config.xdg.dataHome}/bun/global";
        globalBinDir = "${config.xdg.dataHome}/bun/bin";
        cache.dir = "${config.xdg.cacheHome}/bun/install";
      };
    };
  };

  # --- pnpm ---
  # https://pnpm.io/settings
  # pnpm v10+ splits config: `rc` (.npmrc/INI) is read for auth & registry
  # ONLY; every other setting must live in config.yaml (global, YAML with
  # camelCase keys) or a project-level pnpm-workspace.yaml.
  xdg.configFile."pnpm/rc".source = iniFormat.generate "pnpm-rc" {
    registry = "https://npm.flatt.tech";
  };

  xdg.configFile."pnpm/config.yaml".source = yamlFormat.generate "pnpm-config.yaml" {
    storeDir = "${config.xdg.dataHome}/pnpm/store";
    globalDir = "${config.xdg.dataHome}/pnpm/global";
    globalBinDir = "${config.xdg.dataHome}/pnpm/bin";
    cacheDir = "${config.xdg.cacheHome}/pnpm";
    stateDir = "${config.xdg.stateHome}/pnpm";
    engineStrict = true;
    ignoreScripts = true;
    savePrefix = ""; # empty prefix => save exact versions (no saveExact key)
    # strictPeerDependencies is rejected in the global config; it can only be
    # set per-project in pnpm-workspace.yaml.
    minimumReleaseAge = 10080; # minutes (= 7 days)
    trustPolicy = "no-downgrade";
    blockExoticSubdeps = true;
  };

  # --- deno ---
  # Deno has no global config file; everything is driven by env vars.
  home.sessionVariables = {
    DENO_DIR = "${config.xdg.cacheHome}/deno";
    DENO_INSTALL_ROOT = "${config.xdg.dataHome}/deno/bin";
    DENO_REPL_HISTORY = "${config.xdg.stateHome}/deno/repl_history";
    DENO_NO_UPDATE_CHECK = "1";
    NPM_CONFIG_REGISTRY = "https://npm.flatt.tech";
  };
}
