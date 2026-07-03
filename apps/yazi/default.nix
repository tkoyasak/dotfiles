{ ... }:
{
  programs.yazi = {
    enable = true;

    # Keep the legacy wrapper name; upstream default changed "yy" -> "y".
    shellWrapperName = "yy";

    enableZshIntegration = true;
    enableFishIntegration = true;
  };
}
