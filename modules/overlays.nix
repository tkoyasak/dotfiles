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
      inputs.helix.overlays.default

      # pkf wraps the Pkl CLI onto PATH, so no separate pkl install is needed.
      (final: prev: {
        pkfire = inputs.pkfire.packages.${prev.stdenv.hostPlatform.system}.default;
      })

      # Upstream's prebuilt macos-x64 binary: nixpkgs' mise is frozen at the
      # 26.05 pin, and Homebrew ships no Intel bottle (source build only).
      # Bump: update version, then `nix store prefetch-file` the tarball URL.
      # share/fish is left out: its vendor_conf.d would double the hm fish hook.
      (final: prev: {
        mise = final.stdenvNoCC.mkDerivation (finalAttrs: {
          pname = "mise";
          version = "2026.12.6";
          src = final.fetchurl {
            url = "https://github.com/jdx/mise/releases/download/v${finalAttrs.version}/mise-v${finalAttrs.version}-macos-x64.tar.gz";
            hash = "sha256-BItveFjGbvwdhikRBFot9R36ovKxP4+9t931r3UGqdk=";
          };
          installPhase = ''
            runHook preInstall
            install -Dm755 bin/mise $out/bin/mise
            install -Dm644 man/man1/mise.1 $out/share/man/man1/mise.1
            runHook postInstall
          '';
          meta = {
            mainProgram = "mise";
            platforms = [ "x86_64-darwin" ];
            sourceProvenance = [ final.lib.sourceTypes.binaryNativeCode ];
          };
        });
      })

      # llm-agents overlay removed: upstream dropped x86_64-darwin outputs, so
      # `inputs.llm-agents.packages.x86_64-darwin` no longer evaluates here.
      # claude-agent-acp now comes straight from nixpkgs; claude-code and
      # opencode from mise (see apps/mise). coderabbit-cli and cursor-agent
      # (not in nixpkgs) were dropped — cursor-agent isn't used;
      # coderabbit-cli was already unreferenced.
    ];
  };
}
