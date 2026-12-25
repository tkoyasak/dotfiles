{ config, ... }:
let
  ghqRoot = builtins.head config.programs.git.settings.ghq.root;
in
{
  home.sessionVariables = {
    HEADLOCK_HOME = "${ghqRoot}/local/headlock";
  };
}
