{ ... }:
{
  programs.fzf = {
    enable = true;

    # Yield Ctrl-R to atuin (the history manager); keep fzf's Ctrl-T / Alt-C.
    historyWidget.command = "";

    enableZshIntegration = true;
    enableFishIntegration = true;
  };
}
