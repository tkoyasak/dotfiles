{ lib, ... }:
{
  # zoxide is installed via mise. The home-manager module requires a package
  # (it evals `${getExe package} init`), so the init is wired by hand, at the
  # same order the module uses (after compinit).
  programs.zsh.initContent = lib.mkOrder 851 ''
    eval "$(zoxide init zsh --cmd cd)"
  '';
  programs.fish.interactiveShellInit = ''
    zoxide init fish --cmd cd | source
  '';
}
