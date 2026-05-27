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

      # format_on_save / formatter are left to each project's .zed/settings.json.
      prettier.allowed = false;

      # Disable language servers by default. Each project opts in via its own
      # .zed/settings.json (enable_language_server = true, optionally scoped
      # per-language) and declares the language_servers list it wants there.
      enable_language_server = false;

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
