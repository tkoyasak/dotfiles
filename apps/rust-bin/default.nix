{ pkgs, config, ... }:
{
  home = {
    packages = [
      (pkgs.rust-bin.stable.latest.default.override {
        extensions = [
          "rust-src"
          "rust-analyzer"
          "clippy"
          "rustfmt"
          "llvm-tools-preview"
        ];
        targets = [
          "wasm32-unknown-unknown"
        ];
      })
    ];

    sessionVariables = {
      CARGO_HOME = "${config.xdg.dataHome}/cargo";
      RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
    };

    sessionPath = [
      "${config.xdg.dataHome}/cargo/bin"
    ];
  };
}
