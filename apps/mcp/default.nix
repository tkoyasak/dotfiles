{ inputs, ... }:
{
  imports = [ inputs.mcp-servers-nix.homeManagerModules.default ];

  # Centralized MCP server registry. MCP-aware programs (e.g. claude-code)
  # consume these via their own `enableMcpIntegration` option.
  programs.mcp.enable = true;

  mcp-servers.programs = {
    context7.enable = true;
    playwright.enable = true;
  };
}
