{
  pkgs,
  username,
  hostname,
  ...
}:
{
  # networking.hostName = hostname;
  # networking.computerName = hostname;
  # system.defaults.smb.NetBIOSName = hostname;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."${username}" = {
    home = "/Users/${username}";
    # shell = pkgs.zsh;
  };

  system.primaryUser = username;

  # nix.settings.trusted-users = [ username ];
}
