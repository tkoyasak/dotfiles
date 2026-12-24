{
  inputs,
  lib,
  pkgs,
  config,
  ...
}:
let
  # A mise build would keep a store path of git that garbage collection can
  # remove. Built here, juke depends on that git and follows its updates.
  juke = pkgs.rustPlatform.buildRustPackage {
    pname = "juke";
    version = inputs.juke.shortRev;
    src = inputs.juke;
    cargoLock.lockFile = "${inputs.juke}/Cargo.lock";
    env.REAL_GIT = lib.getExe config.programs.git.package;
    meta.mainProgram = "juke";
  };
in
{
  programs.jujutsu = {
    enable = true;
    package = null; # installed via mise

    settings = {
      user = {
        name = "tkoyasak";
        email = "72780548+tkoyasak@users.noreply.github.com";
      };

      # Runs pre-push hooks, which jj skips with `git push --no-verify`.
      git.executable-path = lib.getExe juke;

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
