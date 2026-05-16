{ config, ... }:
let
  sshAuthSock = "${config.home.homeDirectory}/.bitwarden-ssh-agent.sock";
  # sshAuthSock = "${config.home.homeDirectory}/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh";
in
{
  programs.ssh = {
    enable = true;

    enableDefaultConfig = false;

    matchBlocks."*" = {
      identityAgent = "${sshAuthSock}";
      extraOptions.IPQoS = "0";
    };
  };

  home.sessionVariables = {
    SSH_AUTH_SOCK = "${sshAuthSock}";
  };
}
