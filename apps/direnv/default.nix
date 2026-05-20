{ ... }:
{
  # direnv + nix-direnv: entering a project directory loads the matching
  # devShell into PATH (cached on first build). Projects opt in by
  # placing a `.envrc` containing `use flake`.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    # zsh/fish integrations auto-enable when those shells are on.
  };
}
