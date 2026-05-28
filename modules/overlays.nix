{ inputs, ... }:
{
  nixpkgs = {
    config.allowUnfree = true;

    overlays = [
      inputs.brew-nix.overlays.default
      inputs.rust-overlay.overlays.default
      inputs.helix.overlays.default
      inputs.nix-vite-plus.overlays.default

      # roots: use the prebuilt x86_64-darwin release zip (skip Go build +
      # vendorHash churn). https://github.com/k1LoW/roots/releases
      (final: prev: {
        roots = prev.stdenvNoCC.mkDerivation rec {
          pname = "roots";
          version = "0.4.1";
          src = prev.fetchurl {
            url = "https://github.com/k1LoW/roots/releases/download/v${version}/roots_v${version}_darwin_amd64.zip";
            hash = "sha256-4JcLER4octI36Llb9gCi+Ow5ZQR0mcDiKODRjUwyGF0=";
          };
          nativeBuildInputs = [
            prev.unzip
            prev.installShellFiles
          ];
          # The release zip stores files at the archive root (no top-level
          # dir), which trips the default unpackPhase. Skip it and unzip
          # manually in installPhase.
          dontUnpack = true;
          installPhase = ''
            unzip $src
            install -Dm755 roots $out/bin/roots
            installShellCompletion --cmd roots \
              --bash <($out/bin/roots completion bash) \
              --fish <($out/bin/roots completion fish) \
              --zsh <($out/bin/roots completion zsh)
          '';
          meta.mainProgram = "roots";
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
