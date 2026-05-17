{ config, ... }:
let
  ghqRoot = builtins.head config.programs.git.settings.ghq.root;
  # Create symlinks for claude config files
  mkClaudeSymlinks =
    names:
    names
    |> map (
      name:
      let
        inherit (config.lib.file) mkOutOfStoreSymlink;

        configDir = ".config/claude";
        dotfilesDir = "${ghqRoot}/github.com/tkoyasak/dotfiles/apps/claude-code";
      in
      {
        name = "${configDir}/${name}";
        value.source = mkOutOfStoreSymlink "${dotfilesDir}/${name}";
      }
    )
    |> builtins.listToAttrs;
in
{
  programs.claude-code.enable = true;

  home = {
    sessionVariables = {
      CLAUDE_CONFIG_DIR = "${config.xdg.configHome}/claude";
    };

    file = mkClaudeSymlinks [
      "settings.json"
      "CLAUDE.md"
      "agents"
      "commands"
      "rules"
      "skills"
    ];
  };
}
