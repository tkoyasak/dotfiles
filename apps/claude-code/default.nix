{ config, ... }:
let
  # Create symlinks for claude config files
  mkClaudeSymlinks =
    names:
    names
    |> map (
      name:
      let
        inherit (config.lib.file) mkOutOfStoreSymlink;

        configDir = ".config/claude";
        dotfilesDir = "${config.home.homeDirectory}/dotfiles/apps/claude-code";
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
