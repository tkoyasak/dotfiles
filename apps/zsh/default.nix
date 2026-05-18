{ pkgs, config, ... }:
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
      "AUTO_NAME_DIRS"
      "CDABLE_VARS"
    ];

    cdpath = [
      "."
      "~/ghq/github.com/tkoyasak"
      "~/ghq/github.com"
    ];

    siteFunctions = {
      # TODO: print `pwd`
      ls_after_cd = ''
        eza -a
      '';
    };

    initContent = ''
      add-zsh-hook chpwd ls_after_cd
      eval "$(devenv hook zsh)"
    '';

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
