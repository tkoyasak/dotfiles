{ inputs, config, ... }:
{
  # agent-skills-nix: declarative Agent Skills management.
  # Discovers SKILL.md-bearing directories from `sources` and rsyncs the
  # selected bundle into each enabled `targets.<agent>` destination.
  # Upstream: https://github.com/Kyure-A/agent-skills-nix
  imports = [ inputs.agent-skills.homeManagerModules.default ];

  programs.agent-skills = {
    enable = true;

    sources = {
      ast-grep = {
        input = "ast-grep-skill";
        subdir = "ast-grep/skills";
      };
      hunk = {
        input = "hunk";
        subdir = "skills";
      };
      obsidian = {
        input = "obsidian-skill";
        subdir = "skills";
      };
      pkfire = {
        input = "pkfire";
        subdir = "skills";
      };
      # mattpocock/skills is laid out as skills/<category>/<name>/SKILL.md.
      # agent-skills-nix turns a skill's discovered ID into its on-disk path,
      # and Claude Code only finds skills at the skills-root top level. So we
      # point each source at a single category dir: discovery then yields flat
      # IDs (the skill names) that land at `<skills>/<name>/SKILL.md`.
      mattpocock-productivity = {
        input = "mattpocock-skills";
        subdir = "skills/productivity";
      };
      mattpocock-engineering = {
        input = "mattpocock-skills";
        subdir = "skills/engineering";
      };
      # Uncomment once apps/agents/skills/ has at least one SKILL.md.
      # local = {
      #   path = ./.;
      #   subdir = "skills";
      # };
    };

    skills = {
      # Existing sources stay opt-in-all. mattpocock skills are flat IDs (the
      # skill names) thanks to the per-category sources above, so we whitelist
      # the wanted ones directly.
      enableAll = [
        "ast-grep"
        "hunk"
        "obsidian"
        "pkfire"
      ];
      enable = [
        # mattpocock-productivity
        "grill-me"
        "grilling"
        "handoff"
        "teach"
        "writing-great-skills"
        # mattpocock-engineering
        "codebase-design"
        "diagnosing-bugs"
        "domain-modeling"
        "grill-with-docs"
        "prototype"
        "tdd"
      ];
    };

    targets = {
      agents.enable = true;
      claude = {
        enable = true;
        # The module's default dest is ${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills.
        # CLAUDE_CONFIG_DIR is exported via home.sessionVariables, but
        # home-manager activation runs without session vars, so the fallback
        # ~/.claude/skills wins. Pin dest to claude-code's actual configDir.
        dest = "${config.programs.claude-code.configDir}/skills";
      };
    };
  };

  # claude-code resources (read-only via nix store).
  # Uncomment each option once the corresponding apps/agents/<dir>/ has at
  # least one file. Empty directories are not included in the store snapshot.
  programs.claude-code = {
    # agentsDir = ./agents;
    # commandsDir = ./commands;
    # rulesDir = ./rules;
    # hooksDir = ./hooks;
  };
}
