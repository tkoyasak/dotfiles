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
      # mattpocock/skills is laid out as skills/<category>/<name>/SKILL.md,
      # so we point subdir at the top `skills` dir and let discovery walk
      # two levels (category → skill). idPrefix namespaces the IDs as
      # `mattpocock/<category>/<name>` so the allowlist below is unambiguous.
      mattpocock = {
        input = "mattpocock-skills";
        subdir = "skills";
        idPrefix = "mattpocock";
        filter.maxDepth = 2;
      };
      # Uncomment once apps/agents/skills/ has at least one SKILL.md.
      # local = {
      #   path = ./.;
      #   subdir = "skills";
      # };
    };

    skills = {
      # Existing sources stay opt-in-all. mattpocock is curated via `enable`.
      enableAll = [
        "ast-grep"
        "hunk"
        "obsidian"
        "pkfire"
      ];
      enable = map (s: "mattpocock/${s}") [
        "productivity/grill-me"
        "productivity/caveman"
        "productivity/handoff"
        "productivity/write-a-skill"
        "engineering/zoom-out"
        "engineering/diagnose"
        "engineering/prototype"
        "engineering/tdd"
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
