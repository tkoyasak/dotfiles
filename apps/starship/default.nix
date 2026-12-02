{ ... }:
{
  # starship is installed via mise. The home-manager module requires a
  # package (it evals `${getExe package} init`), so the init is wired by hand.
  programs.zsh.initContent = ''
    if [[ "$TERM" != "dumb" && "$TERM" != "linux" ]]; then
      eval "$(starship init zsh)"
    fi
  '';
  programs.fish.interactiveShellInit = ''
    if test "$TERM" != "dumb" -a "$TERM" != "linux"
      starship init fish | source
    end
  '';
}
