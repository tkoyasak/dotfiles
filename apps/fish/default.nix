{ pkgs, ... }:
{
  programs.fish = {
    enable = true;

    shellAbbrs = {
      # git
      gst = "git status";
      ga = "git add";
      gc = "git commit";
      gco = "git checkout";
      gp = "git push";
      gl = "git log";
      gd = "git diff";

      # nix
      nrs = "nix run .#switch";
      nrb = "nix run .#build";
      nru = "nix run .#update";
      nrf = "nix run .#fmt";

      # tools
      ll = "eza -la";
      la = "eza -a";
    };

    shellInit = ''
      set -gx CDPATH . $HOME/ghq/github.com/tkoyasak $HOME/ghq/github.com
    '';

    interactiveShellInit = ''
      function ls_after_cd --on-variable PWD
        echo (string replace -r "^$HOME" '~' -- $PWD):
        eza -a
      end

      # nix-darwin's set-environment resets PATH, dropping the dir Rex prepends; restore it.
      if set -q REX_BIN_DIR
        fish_add_path --path --prepend --move $REX_BIN_DIR
      end
    '';

    plugins = [
      {
        name = "fzf-fish";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
      {
        name = "autopair";
        src = pkgs.fishPlugins.autopair.src;
      }
    ];
  };
}
