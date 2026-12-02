{ lib, ... }:
{
  # fzf is installed via mise. The home-manager module requires a package (it
  # sources scripts from the package's store path), so the integration is
  # wired by hand at the orders the module uses: early enough that atuin,
  # sourced later, reclaims Ctrl-R.

  # Yield Ctrl-R to atuin (the history manager); keep fzf's Ctrl-T / Alt-C.
  home.sessionVariables.FZF_CTRL_R_COMMAND = "";

  programs.zsh.initContent = lib.mkOrder 910 ''
    if [[ $options[zle] = on ]]; then
      source <(fzf --zsh)
    fi
  '';
  programs.fish.interactiveShellInit = lib.mkOrder 200 ''
    fzf --fish | source
  '';
}
