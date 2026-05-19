{
  pkgs,
  lib,
  config,
  ...
}:
{
  programs.zed-editor = {
    enable = true;
    # Use system Zed (Homebrew); nix builds are too slow / often broken on darwin.
    package = null;

    # mutableUserSettings defaults to true: these values are merged into
    # ~/.config/zed/settings.json on switch, so GUI edits persist.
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

      # Auto-installed when Zed starts (global setting; not allowed in
      # project-level .zed/settings.json). Kept here in userSettings rather
      # than the module's `extensions` option so the drift check (which only
      # diffs userSettings) covers them.
      auto_install_extensions = {
        asciidoc = true;
        astro = true;
        comment = true;
        deno = true;
        flatbuffers = true;
        git-firefly = true;
        github-actions = true;
        haskell = true;
        html = true;
        java = true;
        just = true;
        kotlin = true;
        nix = true;
        oxc = true;
        pkl = true;
        scheme = true;
        sql = true;
        tombi = true;
        toml = true;
        xml = true;
      };
    };
  };

  # Pinned binary for claude-acp (referenced above).
  home.packages = [ pkgs.claude-agent-acp ];

  # Fail switch if ~/.config/zed/settings.json drifts from
  # programs.zed-editor.userSettings (e.g. GUI edits added a new key or
  # changed an existing value). Forces drift to be migrated into nix
  # before switch silently overwrites it via the merge activation.
  home.activation.zedSettingsDriftCheck =
    let
      expectedJson = pkgs.writeText "zed-expected.json" (
        builtins.toJSON config.programs.zed-editor.userSettings
      );
    in
    config.lib.dag.entryBefore [ "writeBoundary" ] ''
      actual="${config.xdg.configHome}/zed/settings.json"
      if [ ! -f "$actual" ]; then exit 0; fi
      drift=$(${pkgs.jq}/bin/jq -nr \
        --slurpfile a "$actual" \
        --slurpfile e ${expectedJson} \
        '
          def leaves: paths(type != "object");
          [ $a[0] | leaves ] as $paths |
          $paths[] as $p |
          ($a[0] | getpath($p)) as $av |
          ($e[0] | getpath($p)) as $ev |
          if $av != $ev then
            "\($p | join(".")): actual=\($av | tojson)  nix=\($ev | tojson)"
          else empty end
        ')
      if [ -n "$drift" ]; then
        echo "==> Zed settings drift detected:" >&2
        echo "$drift" | sed 's/^/  /' >&2
        echo "" >&2
        echo "Update apps/zed-editor/default.nix to match, or remove from settings.json." >&2
        exit 1
      fi
    '';
}
