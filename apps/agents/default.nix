{ inputs, ... }:
{
  # agent-skills-nix: declarative Agent Skills management.
  # Discovers SKILL.md-bearing directories from `sources` and rsyncs the
  # selected bundle into each enabled `targets.<agent>` destination.
  # Upstream: https://github.com/Kyure-A/agent-skills-nix
  imports = [ inputs.agent-skills.homeManagerModules.default ];

  programs.agent-skills = {
    enable = true;

    sources = {
      hunk = {
        input = "hunk";
        subdir = "skills";
      };
      prek = {
        input = "prek-skill";
        subdir = "skills";
      };
      ast-grep = {
        input = "ast-grep-skill";
        subdir = "ast-grep/skills";
      };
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
