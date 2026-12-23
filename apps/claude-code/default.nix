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

    context = ../agents/AGENTS.md;

    settings = {
      cleanupPeriodDays = 999999;
      env = {
        DISABLE_ERROR_REPORTING = "1";
        DISABLE_TELEMETRY = "1";
        DISABLE_AUTOUPDATER = "1";
      };
      alwaysThinkingEnabled = true;
      autoMemoryEnabled = true;
      syncClaudeAiSkills = false;
      model = "opus";
      effortLevel = "high";
      language = "japanese";
      attribution = {
        commit = "";
        pr = "";
      };

      permissions = {
        defaultMode = "auto";

        # Block --dangerously-skip-permissions (yolo mode) entirely.
        disableBypassPermissionsMode = "disable";

        # Deny rules from every scope are evaluated before allow rules, so no
        # project or local allow can relax this list.
        deny = [
          # Secrets and credentials — never expose these to the agent.
          "Read(**/.env)"
          "Read(**/.env.*)"
          "Read(**/secrets/**)"
          "Read(**/*.pem)"
          "Read(**/*.key)"
          "Read(**/*.p12)"
          "Read(**/id_rsa)"
          "Read(**/id_ed25519)"
          "Read(~/.ssh/id_*)"
          "Read(~/.aws/**)"
          "Read(~/.config/gh/hosts.yml)"
          "Read(~/.netrc)"
          # Destructive filesystem commands. `*` in a rule matches any text,
          # not a shell glob, so these stay exact.
          "Bash(rm -rf /)"
          "Bash(rm -rf ~)"
          "Bash(sudo rm *)"
          # Pipelines are matched per subcommand, so block the bare shell
          # that `curl ... | sh` pipes into.
          "Bash(sh)"
          "Bash(bash)"
        ];
      };

      # OS-level (Seatbelt) isolation of Bash and its child processes.
      # Unlike deny rules, this is enforced on the running process, so it
      # holds even when a command does more than its name suggests.
      sandbox = {
        enabled = false;
        # gh fails TLS verification under macOS Seatbelt, so run it
        # unsandboxed. It keeps its own credential access this way.
        excludedCommands = [ "gh *" ];
        # Package caches outside the project. Keep this to caches only:
        # nothing on PATH (mise installs/shims, cargo/go bin), and no cache
        # whose contents run later outside the sandbox (pre-commit, prek).
        filesystem.allowWrite = [
          "~/.cache/bun"
          "~/.cache/deno"
          "~/.cache/go"
          "~/.cache/mise"
          "~/.cache/nix"
          "~/.cache/pnpm"
          "~/.cache/rumdl"
          "~/.cache/uv"
          "~/.npm"
          "~/.local/share/cargo/registry"
          "~/.local/share/cargo/git"
        ];
        # The sandbox already hides ~/.ssh (keeping known_hosts,
        # allowed_signers and *.pub readable) and ~/.aws; deny the credential
        # paths and secret env vars it leaves exposed. (The Read-tool deny
        # rules above don't cover reads that happen via Bash.)
        credentials = {
          files = [
            {
              path = "~/.config/gh";
              mode = "deny";
            }
            {
              path = "~/.netrc";
              mode = "deny";
            }
          ];
          envVars = [
            {
              name = "GITHUB_TOKEN";
              mode = "deny";
            }
            {
              name = "GH_TOKEN";
              mode = "deny";
            }
            {
              name = "ANTHROPIC_API_KEY";
              mode = "deny";
            }
            {
              name = "NPM_TOKEN";
              mode = "deny";
            }
          ];
        };
      };
      # settings.json is a read-only store symlink, so `/plugin install`
      # can't persist enabledPlugins; declare marketplaces/plugins here.
      # DISABLE_AUTOUPDATER also stops plugin auto-update, so update with
      # `claude plugin update <plugin>@<marketplace>`. Plugin hooks run as
      # shell commands, so read a plugin's hooks/ before enabling it.
      extraKnownMarketplaces = {
        pstack-claude.source = {
          source = "github";
          repo = "michael-denyer/pstack-claude";
        };
        mattpocock.source = {
          source = "github";
          repo = "mattpocock/skills";
        };
        googlechrome.source = {
          source = "github";
          repo = "GoogleChrome/modern-web-guidance";
        };
      };
      enabledPlugins = {
        "pstack@pstack-claude" = true;
        "mattpocock-skills@mattpocock" = true;
        "modern-web-guidance@googlechrome" = true;
      };

      # `rex skill setup` can't add this itself: settings.json is read-only.
      hooks.SessionStart = [
        {
          hooks = [
            {
              type = "command";
              command = "/bin/sh -c 'rex __internal session-start --agent claude --feature-session-naming=false 2>/dev/null || true'";
              timeout = 5;
            }
          ];
        }
      ];

      statusLine = {
        type = "command";
        command = "sh ${config.xdg.configHome}/claude/statusline.sh";
      };
    };
  };

  home.file.".config/claude/statusline.sh".source = ./statusline.sh;
}
