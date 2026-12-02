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
      # idPrefix keeps discovered IDs (`local/<name>`) from colliding with
      # upstream sources at discovery time; skills.explicit re-exposes the
      # ones that shadow an upstream skill under the flat ID.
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
        "grill-with-docs"
        "prototype"
        "tdd"
      ];

      # Rename a skill's exposed ID (the attr key is the new ID; `path` names
      # the source's original dir). Drop the original from `enable` above,
      # otherwise both IDs get installed.
      # Fork of mattpocock's domain-modeling: the glossary lives at
      # docs/agents/glossary.md per rules/knowledge.md, not root CONTEXT.md.
      # Shadows the upstream skill, which is left out of `enable` above.
      explicit.domain-modeling = {
        from = "local";
        path = "domain-modeling";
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
