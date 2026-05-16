{ config, pkgs, ... }:
{
  programs.npm = {
    enable = true;
    package = pkgs.nodejs_24;

    # https://docs.npmjs.com/cli/v11/using-npm/config
    settings = {
      allow-git = "root";
      audit = true;
      audit-level = "high";
      engine-strict = true;
      ignore-scripts = true;
      min-release-age = 7;
      save-exact = true;
      strict-peer-deps = true;

      registry = "https://npm.flatt.tech";
    };
  };

  home.packages = [ pkgs.pnpm ];

  # https://pnpm.io/settings
  xdg.configFile."pnpm/rc".text = ''
    store-dir=${config.xdg.dataHome}/pnpm/store
    global-dir=${config.xdg.dataHome}/pnpm/global
    global-bin-dir=${config.xdg.dataHome}/pnpm/bin
    cache-dir=${config.xdg.cacheHome}/pnpm
    state-dir=${config.xdg.stateHome}/pnpm
    engine-strict=true
    ignore-scripts=true
    save-exact=true
    strict-peer-dependencies=true
  '';

  programs.bun = {
    enable = true;

    # https://bun.com/docs/runtime/bunfig
    settings = {
      install = {
        exact = true;
        ignoreScripts = false;
        minimumReleaseAge = 604800; # 7 days

        registry = "https://npm.flatt.tech";

        globalDir = "${config.xdg.dataHome}/bun/global";
        globalBinDir = "${config.xdg.dataHome}/bun/bin";
        cache.dir = "${config.xdg.cacheHome}/bun/install";
      };
    };
  };
}
