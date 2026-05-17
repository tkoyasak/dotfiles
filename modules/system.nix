{ ... }:
{
  # Disable nix-darwin's Nix management (using Determinate Nix)
  # NOTE: To configure Nix, edit /etc/nix/nix.custom.conf instead
  nix.enable = false;

  # Manage /etc/nix/nix.custom.conf (read by Determinate Nix daemon)
  # environment.etc."nix/nix.custom.conf".text = ''
  #   download-buffer-size = 268435456
  #   extra-substituters = https://nix-community.cachix.org
  #   extra-trusted-public-keys = nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=
  # '';

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = 6;

  # GC / optimise config for when we switch off Determinate Nix
  # (requires `nix.enable = true`).
  # nix.gc = {
  #   automatic = true;
  #   interval = {
  #     Hour = 3;
  #     Minute = 0;
  #   };
  #   options = "--delete-older-than 7d";
  # };
  # nix.optimise = {
  #   automatic = true;
  #   interval = {
  #     Hour = 4;
  #     Minute = 00;
  #   };
  # };
}
