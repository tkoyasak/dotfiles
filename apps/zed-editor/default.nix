{ pkgs, lib, ... }:
let
  pklLsp = pkgs.writeShellScriptBin "pkl-lsp" ''
    export PATH="${pkgs.pkl}/bin:$PATH"
    exec ${pkgs.jdk25_headless}/bin/java -jar /tmp/pkl-lsp-patch/pkl-lsp-patched.jar "$@"
  '';
in
{
  programs.zed-editor = {
    enable = true;
    package = null;

    userSettings = {
      theme = "One Dark";

      languages = {
        CSS = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        GraphQL = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        Handlebars = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        HTML = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        JavaScript = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [
            { language_server.name = "oxfmt"; }
            { code_action = "source.fixAll.oxc"; }
          ];
        };
        JSON = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        JSON5 = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        JSONC = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        Less = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        Markdown = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        MDX = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        SCSS = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        TypeScript = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        TSX = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        "Vue.js" = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
        YAML = {
          format_on_save = "on";
          prettier.allowed = false;
          formatter = [ { language_server.name = "oxfmt"; } ];
        };
      };

      lsp = {
        oxlint = {
          initialization_options = {
            settings = {
              configPath = null;
              run = "onType";
              disableNestedConfig = false;
              fixKind = "safe_fix";
              unusedDisableDirectives = "deny";
            };
          };
        };
        oxfmt = {
          initialization_options = {
            settings = {
              "fmt.configPath" = null;
              run = "onSave";
            };
          };
        };
        pkl = {
          binary = {
            ignore_system_version = false;
            path = lib.getExe pklLsp;
          };
          settings = {
            pkl.cli.path = lib.getExe pkgs.pkl;
          };
        };
      };

      agent_servers = {
        claude-acp = {
          env = {
            CLAUDE_CODE_EXECUTABLE = lib.getExe pkgs.claude-agent-acp;
          };
        };
      };

      file_types = {
        Pkl = [ "PklProject" ];
      };
    };

    # extensions = [ ];
  };

  home.packages = [ pkgs.claude-agent-acp ];
}
