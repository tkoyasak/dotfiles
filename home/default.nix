{ username, ... }:
{
  imports = [ ./packages.nix ];

  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home = {
    username = username;
    homeDirectory = "/Users/${username}";

    # This value determines the Home Manager release that your
    # configuration is compatible with. This helps avoid breakage
    # when a new Home Manager release introduces backwards
    # incompatible changes.
    #
    # You can update Home Manager without changing this value. See
    # the Home Manager release notes for a list of state version
    # changes in each release.
    stateVersion = "25.11";

    # home-manager tracks master on purpose: release-26.05's modules reject
    # `package = null` (jujutsu, claude-code MCP), which mise-installed tools
    # need. Nixpkgs stays on 26.05, so silence the version-mismatch warning.
    enableNixpkgsReleaseCheck = false;

    preferXdgDirectories = true;

    shell = {
      enableZshIntegration = true;
    };

    shellAliases = {
      # ".." = "cd ..";
      # "..." = "cd ../..";
      # "...." = "cd ../../..";

      g = "git";
      c = "cargo";
      rm = "rm -i";
    };
  };

  xdg.enable = true;

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
