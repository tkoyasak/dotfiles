{ config, ... }:
{
  # rumdl defaults to `.rumdl_cache` relative to CWD, which litters every
  # project. Pin it under XDG_CACHE_HOME so caches live in one place.
  # RUMDL_CACHE_DIR overrides any cache-dir set in config files.
  # See: https://github.com/rvben/rumdl/blob/main/docs/global-settings.md#cache-dir
  home.sessionVariables = {
    RUMDL_CACHE_DIR = "${config.xdg.cacheHome}/rumdl";
  };
}
