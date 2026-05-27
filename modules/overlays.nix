{ inputs, ... }:
{
  nixpkgs = {
    config.allowUnfree = true;

    overlays = [
      inputs.brew-nix.overlays.default
      inputs.rust-overlay.overlays.default
      inputs.helix.overlays.default
      inputs.nix-vite-plus.overlays.default

      (final: prev: {
        roots = prev.buildGoModule rec {
          pname = "roots";
          version = "0.4.1";
          src = prev.fetchFromGitHub {
            owner = "k1LoW";
            repo = "roots";
            rev = "v${version}";
            hash = "sha256-ACMRfWY/lhc3C/KVhuUyS1rgkSHGWPxZrmYt+pXupJI=";
          };
          vendorHash = "sha256-uxcT5VzlTCxxnx09p13mot0wVbbas/otoHdg7QSDt4E=";
          nativeBuildInputs = [ prev.installShellFiles ];
          postInstall = ''
            installShellCompletion --cmd roots \
              --bash <($out/bin/roots completion bash) \
              --fish <($out/bin/roots completion fish) \
              --zsh <($out/bin/roots completion zsh)
          '';
        };
      })

      # leaf: terminal Markdown previewer. Not in nixpkgs / crates.io, so we
      # pull the prebuilt x86_64-darwin release binary (a bare Mach-O exe).
      # https://github.com/RivoLink/leaf/releases
      (final: prev: {
        leaf = prev.stdenvNoCC.mkDerivation rec {
          pname = "leaf";
          version = "1.23.1";
          src = prev.fetchurl {
            url = "https://github.com/RivoLink/leaf/releases/download/${version}/leaf-macos-x86_64";
            hash = "sha256-O15eO8vqb3ovB25WqMJD+jTmgexbETQmFT1tIzy6mas=";
          };
          dontUnpack = true;
          installPhase = ''
            install -Dm755 $src $out/bin/leaf
          '';
          meta.mainProgram = "leaf";
        };
      })

      # pkf wraps the Pkl CLI onto PATH, so no separate pkl install is needed.
      (final: prev: {
        pkfire = inputs.pkfire.packages.${prev.stdenv.hostPlatform.system}.default;
      })

      # See available tools at https://github.com/numtide/llm-agents.nix
      (final: prev: {
        inherit (inputs.llm-agents.packages.${prev.stdenv.hostPlatform.system})
          amp
          claude-code
          claude-agent-acp
          coderabbit-cli
          # codex
          copilot-cli
          cursor-agent
          gemini-cli
          opencode
          ;
      })
    ];
  };
}
