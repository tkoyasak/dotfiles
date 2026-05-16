{ config, ... }:
let
  ghqRoot = builtins.head config.programs.git.settings.ghq.root;
in
{
  # TODO:
  home.sessionVariables = {
    FADING_HOME = "${ghqRoot}/github.com/tkoyasak/fading";
    # FADING_HOME = "${config.home.homeDirectory}/fading";
  };
}
