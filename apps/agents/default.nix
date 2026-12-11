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
      obsidian = {
        input = "obsidian-skill";
        # Upstream moved skills from `skills/` to `plugins/obsidian/skills/`.
        subdir = "plugins/obsidian/skills";
      };
      pkfire = {
        input = "pkfire";
        subdir = "skills";
      };
      shadcn-improve = {
        input = "shadcn-improve-skill";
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
      # idPrefix keeps local IDs (`local/<name>`) from colliding with upstream
      # sources; skills.explicit exposes them under a flat ID.
      local = {
        path = ./.;
        subdir = "skills";
        idPrefix = "local";
      };
    };

    skills = {
      # Every enabled skill is whitelisted by its flat ID, so the full set is
      # visible here rather than hidden behind a source-wide `enableAll`.
      enable = [
        # ast-grep
        "ast-grep"
        # obsidian (kepano/obsidian-skills)
        "defuddle"
        # pkfire
        "pkfire"
        # shadcn-improve
        "improve"
        # mattpocock-productivity
        "grill-me"
        "grilling"
        "handoff"
        "teach"
        # Upstream renamed writing-great-skills -> writing-for-agents.
        "writing-for-agents"
        # mattpocock-engineering
        "codebase-design"
        "diagnosing-bugs"
        "domain-modeling"
        "grill-with-docs"
        "prototype"
        "tdd"
      ];

      # Local skills under a flat ID (the attr key is the ID; `path` names the
      # dir under apps/agents/skills/).
      explicit.run-tool = {
        from = "local";
        path = "run-tool";
      };
    };

    # The claude target is synced with `rsync --delete`, but home-manager's
    # programs.claude-code links its MCP plugin into the same dir as
    # skills/claude-code-home-manager; exclude it so neither clobbers the other.
    excludePatterns = [
      "/.system"
      "/claude-code-home-manager"
    ];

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
    rulesDir = ./rules;
    # hooksDir = ./hooks;
  };
}
