{ config, pkgs, ... }:
let
  ghqRoot = builtins.head config.programs.git.settings.ghq.root;
  inherit (config.home) homeDirectory sessionVariables;
  logFile = "${homeDirectory}/Library/Logs/headlock-backup.log";

  backup = pkgs.writeShellScript "headlock-backup" ''
    echo "=== $(date '+%Y-%m-%d %H:%M:%S')"
    if ! hl backup; then
      osascript -e 'display notification "See ~/Library/Logs/headlock-backup.log" with title "headlock backup failed"'
      exit 1
    fi
  '';
in
{
  home.sessionVariables = {
    HEADLOCK_HOME = "${ghqRoot}/local/headlock";
  };

  # Not cron: it skips runs that fall while the Mac sleeps, whereas launchd
  # starts them on wake.
  launchd.agents.headlock-backup = {
    enable = true;
    config = {
      ProgramArguments = [ "${backup}" ];
      StartCalendarInterval = [
        {
          Hour = 12;
          Minute = 0;
        }
      ];
      EnvironmentVariables = {
        inherit (sessionVariables) HEADLOCK_HOME;
        PATH = "${sessionVariables.CARGO_HOME}/bin:${config.xdg.dataHome}/mise/shims:/usr/bin:/bin:/usr/sbin:/sbin";
        SECRETSPEC_REASON = "Scheduled hl backup";
      };
      StandardOutPath = logFile;
      StandardErrorPath = logFile;
    };
  };
}
