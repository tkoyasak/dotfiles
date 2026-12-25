{
  inputs,
  config,
  lib,
  ...
}:
let
  dotfiles = "${builtins.head config.programs.git.settings.ghq.root}/github.com/tkoyasak/dotfiles";
in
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
      # Claude Code loads only top-level skill dirs, so every ID here must be
      # flat: a slashed ID becomes a nested dir it never discovers.
      enable = [
        "ast-grep"
      ];

      # Local skills under a flat ID (the attr key is the ID; `path` names the
      # dir under apps/agents/skills/).
      explicit.run-tool = {
        from = "local";
        path = "run-tool";
      };
      explicit.jj = {
        from = "local";
        path = "jj";
      };
      # skills/rename-repo is left out: renames are too rare to keep its
      # description loaded in every session.
      # Not left to `rex skill setup`: Rex.app runs it without
      # CLAUDE_CONFIG_DIR, so it writes to ~/.claude instead.
      explicit.rex = {
        from = "local";
        path = "rex";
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

  # Claude Code reads project skills and hooks only from .claude, which this
  # repo gitignores, so link the tracked .agents counterparts into it.
  home.activation.linkDotfilesAgentConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p ${dotfiles}/.claude
    run ln -sfn ../.agents/settings.json ${dotfiles}/.claude/settings.json
    dst=${dotfiles}/.claude/skills
    if [ -d ${dotfiles}/.agents/skills ]; then
      run mkdir -p "$dst"
      for src in ${dotfiles}/.agents/skills/*/; do
        name=$(basename "$src")
        run ln -sfn "../../.agents/skills/$name" "$dst/$name"
      done
      for link in "$dst"/*; do
        if [ -L "$link" ] && [ ! -e "$link" ]; then
          run rm "$link"
        fi
      done
    fi
  '';
}
