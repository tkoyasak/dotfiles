{
  pkgs,
  lib,
  ...
}:
{
  programs.zed-editor = {
    enable = true;
    # Use system Zed (Homebrew); nix builds are too slow / often broken on darwin.
    package = null;

    # Symlink ~/.config/zed/settings.json straight to the nix store
    # (read-only). GUI edits cannot persist — every setting must be
    # declared here, same as any other home-manager-managed dotfile.
    mutableUserSettings = false;

    userSettings = {
      # Appearance
      theme = "One Dark";
      base_keymap = "VSCode";
      buffer_font_size = 12;

      # Editing
      preferred_line_length = 100;
      show_wrap_guides = true;
      autosave.after_delay.milliseconds = 1000;

      # Disable formatters by default. Each project opts in via its own
      # .zed/settings.json (e.g. format_on_save = "on" + formatter list).
      format_on_save = "off";
      formatter = "auto";
      prettier.allowed = false;

      # Diff / CLI
      diff_view_style = "split";
      cli_default_open_behavior = "new_window";

      # Disable built-in AI; we use external agents via agent_servers.
      disable_ai = true;

      # Privacy / security
      telemetry = {
        diagnostics = false; # Sentry crash / diagnostic events
        metrics = false; # Snowflake / Amplitude usage metrics
      };
      auto_update = false; # Zed itself is managed by Homebrew; avoid in-app updates
      redact_private_values = true; # Hide values in files matching private_files
      session.restore_unsaved_buffers = false; # Don't persist unsaved scratch content across restarts
      # private_files is replaced (not merged) when set, so the Zed defaults
      # are restated here alongside the additions.
      private_files = [
        # Zed defaults
        "**/.env*"
        "**/*.pem"
        "**/*.key"
        "**/*.cert"
        "**/*.crt"
        "**/secrets.yml"
        # Additions
        "**/id_rsa*"
        "**/id_ed25519*"
        "**/.aws/**"
        "**/.ssh/**"
        "**/*.kdbx"
        "**/credentials"
      ];

      # Per-language overrides. Disable built-in language servers we don't
      # want: json-language-server for JSON, and ESLint across JS/TS variants.
      # "..." keeps every other default/extension server active; without it
      # only the listed servers would run. So "!name" + "..." disables one
      # server while leaving the rest (e.g. vtsls) untouched.
      languages = {
        # json-language-server stays on. Note: it lacks $dynamicRef support
        # (Draft 2020-12), so schemas using it warn "The schema uses
        # meta-schema features ($dynamicRef) that are not yet supported by
        # the validator." See microsoft/vscode-json-languageservice#323.
        JSON.language_servers = [
          "..."
        ];
        JavaScript.language_servers = [
          "!eslint"
          "..."
        ];
        TypeScript.language_servers = [
          "!eslint"
          "..."
        ];
        TSX.language_servers = [
          "!eslint"
          "..."
        ];
      };

      # Panel layout
      outline_panel.dock = "left";
      collaboration_panel.dock = "left";
      git_panel.dock = "left";
      project_panel.dock = "right";

      agent = {
        dock = "right";
        favorite_models = [ ];
        model_parameters = [ ];
        enable_feedback = false;
      };

      # External agents via ACP Registry (Zed v0.221+).
      # `type = "registry"` resolves the agent definition from
      # https://agentclientprotocol.com/registry; `env` overrides the
      # default executable / API key.
      agent_servers = {
        claude-acp = {
          type = "registry";
          env = {
            CLAUDE_CODE_EXECUTABLE = lib.getExe pkgs.claude-agent-acp;
          };
        };
        # codex-acp is auto-installed/managed by Zed; no overrides needed.
        codex-acp = {
          type = "registry";
        };
      };
    };

    # Auto-installed when Zed starts (global setting; not allowed in
    # project-level .zed/settings.json). The home-manager module writes
    # these as auto_install_extensions in the generated settings.json.
    extensions = [
      # First-party — github.com/zed-industries/zed/tree/main/extensions
      "html"

      # Official — github.com/orgs/zed-extensions/repositories
      "astro"
      "deno"
      "git-firefly"
      "haskell"
      "nix"
      "scheme"
      "sql"
      "toml"

      # Community / third-party
      "comment"
      "flatbuffers"
      "github-actions"
      "oxc"
      "pkl"
      "tombi"
      "xml"
    ];
  };

  # Pinned binary for claude-acp (referenced above).
  home.packages = [ pkgs.claude-agent-acp ];
}
