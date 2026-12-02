{ pkgs, lib, ... }:
{
  programs.uv = {
    enable = true;
    package = null; # installed via mise

    settings = {
      exclude-newer = "7 days";
      index-url = "https://pypi.flatt.tech/simple/";
      no-build = true;
      only-binary = [ ":all:" ];
      python = lib.getExe pkgs.python3;
      python-downloads = "never";
      python-preference = "only-system";
      require-hashes = true;
    };
  };
}
