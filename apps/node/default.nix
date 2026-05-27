{ config, pkgs, ... }:
{
  programs.npm = {
    enable = true;
    package = pkgs.nodejs_24;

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

  home.packages = [ pkgs.pnpm ];

  # globalBinDir only tells each tool where to place globally-installed
  # binaries; it does not touch PATH. Add the dirs so those bins are runnable.
  home.sessionPath = [
    "${config.xdg.dataHome}/pnpm/bin"
    "${config.xdg.dataHome}/bun/bin"
  ];

  # https://pnpm.io/settings
  # pnpm v10+ splits config: `rc` (.npmrc/INI) is read for auth & registry
  # ONLY; every other setting must live in config.yaml (global, YAML with
  # camelCase keys) or a project-level pnpm-workspace.yaml.
  xdg.configFile."pnpm/rc".text = ''
    registry=https://npm.flatt.tech
  '';

  xdg.configFile."pnpm/config.yaml".text = ''
    storeDir: ${config.xdg.dataHome}/pnpm/store
    globalDir: ${config.xdg.dataHome}/pnpm/global
    globalBinDir: ${config.xdg.dataHome}/pnpm/bin
    cacheDir: ${config.xdg.cacheHome}/pnpm
    stateDir: ${config.xdg.stateHome}/pnpm
    engineStrict: true
    ignoreScripts: true
    savePrefix: "" # empty prefix => save exact versions (no saveExact key)
    # strictPeerDependencies is rejected in the global config; it can only be
    # set per-project in pnpm-workspace.yaml.
    minimumReleaseAge: 10080 # minutes (= 7 days)
    trustPolicy: no-downgrade
    blockExoticSubdeps: true
  '';

  programs.bun = {
    enable = true;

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
}
