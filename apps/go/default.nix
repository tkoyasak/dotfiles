{ config, ... }:
{
  programs.go = {
    enable = true;

    env = {
      GOPATH = "${config.xdg.dataHome}/go";
      GOMODCACHE = "${config.xdg.cacheHome}/go/mod";
      GOCACHE = "${config.xdg.cacheHome}/go/build";
    };
  };

  home = {
    sessionPath = [
      "${config.xdg.dataHome}/go/bin"
    ];
  };
}
