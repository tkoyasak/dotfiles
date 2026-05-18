{ inputs, ... }:
{
  imports = [ inputs.agent-skills.homeManagerModules.default ];

  programs.agent-skills = {
    enable = true;

    sources = {
      local = {
        path = ./.;
        subdir = "skills";
      };
    };

    skills.enableAll = true;

    targets = {
      agents.enable = true;
      claude.enable = true;
    };
  };

  # claude-code resources (read-only via nix store).
  programs.claude-code = {
    agentsDir = ./agents;
    commandsDir = ./commands;
    rulesDir = ./rules;
    hooksDir = ./hooks;
  };
}
