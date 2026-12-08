{
  pkgs,
  lib,
  config,
  ...
}:
{
  programs.zsh = {
    enable = true;

    dotDir = "${config.xdg.configHome}/zsh";
    history.path = "${config.xdg.dataHome}/zsh/history";

    autocd = true; # AUTO_CD
    enableCompletion = true; # default true
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    setOptions = [
      "AUTO_CD"
      "AUTO_LIST"
      "AUTO_MENU"
      "CDABLE_VARS"
    ];

    cdpath = [
      "."
      "~/ghq/github.com/tkoyasak"
      "~/ghq/github.com"
    ];

    siteFunctions = {
      ls_after_cd = ''
        print -P '%~:'
        eza -a
      '';
    };

    initContent = lib.mkMerge [
      ''
        add-zsh-hook chpwd ls_after_cd
      ''
      # nix-darwin's set-environment resets PATH, dropping the dir Rex prepends; restore it last.
      (lib.mkAfter ''
        if [ -n "$REX_BIN_DIR" ]; then
          export PATH="$REX_BIN_DIR:$PATH"
        fi
      '')
    ];

    plugins = [
      {
        name = "nix-zsh-completions";
        src = pkgs.nix-zsh-completions;
      }
      {
        name = "zsh-completions";
        src = pkgs.zsh-completions;
      }
      {
        name = "zsh-abbr";
        src = pkgs.zsh-abbr;
      }
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
      }
    ];
  };
}
