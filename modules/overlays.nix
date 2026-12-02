{ inputs, ... }:
{
  nixpkgs = {
    config.allowUnfree = true;

    # pnpm 10.34.0 is only pulled as a build-time dep of an mcp-servers-nix
    # server (pnpmDeps fetcher), not a runtime tool. Its CVEs don't
    # meaningfully affect a sandboxed fixed-output build, so permit it.
    config.permittedInsecurePackages = [
      "pnpm-10.34.0"
    ];

    overlays = [
      inputs.brew-nix.overlays.default
      inputs.rust-overlay.overlays.default
      inputs.helix.overlays.default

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

      # pkf wraps the Pkl CLI onto PATH, so no separate pkl install is needed.
      (final: prev: {
        pkfire = inputs.pkfire.packages.${prev.stdenv.hostPlatform.system}.default;
      })

      # llm-agents overlay removed: upstream dropped x86_64-darwin outputs, so
      # `inputs.llm-agents.packages.x86_64-darwin` no longer evaluates here.
      # claude-code / claude-agent-acp / opencode now come straight from
      # nixpkgs. coderabbit-cli and cursor-agent (not in nixpkgs) were dropped
      # — cursor-agent isn't used; coderabbit-cli was already unreferenced.
    ];
  };
}
