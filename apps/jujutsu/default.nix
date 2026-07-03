{ pkgs, ... }:
{
  programs.jujutsu = {
    enable = true;

    settings = {
      user = {
        name = "tkoyasak";
        email = "72780548+tkoyasak@users.noreply.github.com";
      };

      lazyjj = { };
    };
  };

  home.packages = [ pkgs.lazyjj ];
}
