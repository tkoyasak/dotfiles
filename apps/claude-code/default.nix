{ config, ... }:
{
  programs.claude-code = {
    enable = true;
    package = null;

    # Consume the shared programs.mcp.servers registry (see apps/mcp).
    enableMcpIntegration = true;

    # configDir != upstream default (~/.claude) makes the module
    # auto-export CLAUDE_CONFIG_DIR.
    configDir = "${config.xdg.configHome}/claude";

    context = ./CLAUDE.md;

    settings = {
      cleanupPeriodDays = 999999;
      env = {
        DISABLE_ERROR_REPORTING = "1";
      };
      alwaysThinkingEnabled = true;
      autoMemoryEnabled = true;
      model = "opus";
      effortLevel = "high";
      language = "japanese";
      attribution = {
        commit = "";
        pr = "";
      };
      # settings.json is a read-only store symlink, so `/plugin install`
      # can't persist enabledPlugins; declare marketplaces/plugins here.
      extraKnownMarketplaces = {
        pstack-claude.source = {
          source = "github";
          repo = "michael-denyer/pstack-claude";
        };
        mattpocock.source = {
          source = "github";
          repo = "mattpocock/skills";
        };
      };
      enabledPlugins = {
        "pstack@pstack-claude" = true;
        "mattpocock-skills@mattpocock" = true;
      };

      statusLine = {
        type = "command";
        command = "sh ${config.xdg.configHome}/claude/statusline.sh";
      };
    };
  };

  home.file.".config/claude/statusline.sh".source = ./statusline.sh;
}
