{
  lib,
  pkgs,
  config,
  ...
}:
{
  # `programs.git` will generate the config file: ~/.config/git/config
  # to make git use this config file, `~/.gitconfig` should not exist!
  #
  #    https://git-scm.com/docs/git-config#Documentation/git-config.txt---global
  home.activation.removeExistingGitconfig = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    rm -f ~/.gitconfig
  '';

  programs.git = {
    enable = true;
    lfs.enable = true;

    signing = {
      format = "ssh";
      key = null;
      signByDefault = true;
    };

    settings = {
      user = {
        name = "tkoyasak";
        email = "72780548+tkoyasak@users.noreply.github.com";
      };

      gpg = {
        ssh.allowedSignersFile = "${config.home.homeDirectory}/.ssh/allowed_signers";
        ssh.defaultKeyCommand = "ssh-add -L";
      };

      init = {
        defaultBranch = "main";
      };

      pull = {
        ff = "only";
        rebase = false;
      };

      push = {
        autoSetupRemote = true;
        default = "current";
      };

      fetch = {
        prune = true;
        pruneTags = true;
      };

      commit = {
        verbose = true;
      };

      color = {
        ui = "auto";
      };

      aliases = {
        br = "branch";
        co = "checkout";
        st = "status";
        ls = "log --pretty=format:\"%C(yellow)%h%Cred%d\\\\ %Creset%s%Cblue\\\\ [%cn]\" --decorate";
        ll = "log --pretty=format:\"%C(yellow)%h%Cred%d\\\\ %Creset%s%Cblue\\\\ [%cn]\" --decorate --numstat";
        cm = "commit -m";
        ca = "commit -am";
        dc = "diff --cached";
        amend = "commit --amend -m";
      };

      url = {
        "git@github.com:" = {
          insteadOf = [
            "git://github.com/"
            "https://github.com/"
          ];
        };
      };

      ghq = {
        root = [
          "${config.home.homeDirectory}/ghq"
        ];
      };
    };

    ignores = [
      ".DS_Store"

      ".jj"

      # Editors
      ".vscode"
      ".idea"

      # Claude Code
      "**/.claude/settings.local.json"
    ];
  };

  home.packages = [ pkgs.lazygit ];
}
