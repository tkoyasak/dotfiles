{ ... }:
{
  programs.television = {
    enable = true;
    package = null; # installed via mise

    # The module's integrations source completions from the package's store
    # path, so with package = null they are wired by hand below instead.
    enableBashIntegration = false;
    enableZshIntegration = false;
    enableFishIntegration = false;
  };

  programs.zsh.initContent = ''
    eval "$(tv init zsh)"
  '';
  programs.fish.interactiveShellInit = ''
    tv init fish | source
  '';
}
