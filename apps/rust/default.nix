{ config, pkgs, ... }:
let
  tomlFormat = pkgs.formats.toml { };
in
{
  # The toolchain itself is installed by mise (rust via rustup; see
  # apps/mise). rustup's proxies (cargo, rustc, ...) live in CARGO_HOME/bin.
  home = {
    sessionVariables = {
      CARGO_HOME = "${config.xdg.dataHome}/cargo";
      RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
    };

    sessionPath = [
      "${config.xdg.dataHome}/cargo/bin"
    ];
  };

  # https://doc.rust-lang.org/cargo/reference/config.html
  xdg.dataFile."cargo/config.toml".source = tomlFormat.generate "cargo-config.toml" {
    registry.global-min-publish-age = "7 days"; # the string carries its unit
  };
}
