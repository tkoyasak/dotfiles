{ pkgs, ... }:
{
  programs.ghostty = {
    enable = true;
    package = pkgs.ghostty-bin;

    enableZshIntegration = true;
    enableFishIntegration = true;
    installBatSyntax = true;

    settings = {
      font-family = "Moralerspace Neon";
      theme = "One Half Dark";

      background-opacity = 0.85;
      background-blur = 20;
      unfocused-split-opacity = 0.7;

      # Liquid glass style
      # background-blur = "macos-glass-clear";
      # background-opacity = 0.0;
      # macos-titlebar-style = "transparent";

      window-padding-x = 2;
      window-padding-y = 2;
      window-padding-balance = true;
      window-inherit-working-directory = true;
      window-save-state = "always";

      quick-terminal-position = "right";

      shell-integration = "detect";

      macos-option-as-alt = true;
      macos-titlebar-style = "tabs";

      keybind = [
        "global:super+backquote=toggle_quick_terminal"
      ];
    };
  };
}
