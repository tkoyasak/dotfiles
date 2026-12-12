{ pkgs, config, ... }:
{
  programs.jujutsu = {
    enable = true;
    package = null; # installed via mise

    settings = {
      user = {
        name = "tkoyasak";
        email = "72780548+tkoyasak@users.noreply.github.com";
      };

      lazyjj = { };

      signing = {
        behavior = "drop";
        backend = "ssh";
        key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAcT46tnajTdX6tNxsSljDioictQF4GzNppHMvN4MMEg";
        backends.ssh.allowed-signers = "${config.home.homeDirectory}/.ssh/allowed_signers";
      };

      # Sign on `jj git push` instead of on every rewrite.
      revsets.git-sign-on-push = "~signed() & mine()";
    };
  };

  home.packages = [ pkgs.lazyjj ];
}
