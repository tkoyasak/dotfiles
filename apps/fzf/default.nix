{ ... }:
{
  programs.fzf = {
    enable = true;

    # Yield Ctrl-R to atuin (the history manager); keep fzf's Ctrl-T / Alt-C.
    historyWidget.command = "";

    enableZshIntegration = true;
    enableFishIntegration = true;
    # nixpkgs fzf is 0.72.0; nushell integration needs 0.73.0 and we don't use nushell.
    enableNushellIntegration = false;
  };
}
