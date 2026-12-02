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

      # llm-agents overlay removed: upstream dropped x86_64-darwin outputs, so
      # `inputs.llm-agents.packages.x86_64-darwin` no longer evaluates here.
      # claude-agent-acp now comes straight from nixpkgs; claude-code and
      # opencode from mise (see apps/mise). coderabbit-cli and cursor-agent
      # (not in nixpkgs) were dropped — cursor-agent isn't used;
      # coderabbit-cli was already unreferenced.
    ];
  };
}
