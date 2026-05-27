{ config, ... }:
let
  ghqRoot = builtins.head config.programs.git.settings.ghq.root;
in
{
  home.sessionVariables = {
    FADING_HOME = "${ghqRoot}/local/fading";
  };
}
