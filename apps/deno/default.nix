{ pkgs, config, ... }:
{
  home.packages = [ pkgs.deno ];

  home.sessionVariables = {
    DENO_DIR = "${config.xdg.cacheHome}/deno";
    DENO_INSTALL_ROOT = "${config.xdg.dataHome}/deno/bin";
    DENO_REPL_HISTORY = "${config.xdg.stateHome}/deno/repl_history";
    DENO_NO_UPDATE_CHECK = "1";
    NPM_CONFIG_REGISTRY = "https://npm.flatt.tech";
  };
}
