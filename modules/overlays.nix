{ inputs, ... }:
{
  nixpkgs = {
    config.allowUnfree = true;

    overlays = [
      inputs.brew-nix.overlays.default
      inputs.rust-overlay.overlays.default

      # See available tools at https://github.com/numtide/llm-agents.nix
      (final: prev: {
        inherit (inputs.llm-agents.packages.${prev.stdenv.hostPlatform.system})
          amp
          claude-code
          claude-agent-acp
          coderabbit-cli
          codex
          copilot-cli
          cursor-agent
          gemini-cli
          opencode
          ;
      })
    ];
  };
}
