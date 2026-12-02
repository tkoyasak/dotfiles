{ config, ... }:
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
}
