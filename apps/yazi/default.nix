{ ... }:
{
  programs.yazi = {
    enable = true;
    package = null; # installed via mise

    # Keep the legacy wrapper name; upstream default changed "yy" -> "y".
    shellWrapperName = "yy";

    enableZshIntegration = true;
    enableFishIntegration = true;
  };
}
