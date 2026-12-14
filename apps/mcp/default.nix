{ inputs, ... }:
{
  imports = [ inputs.mcp-servers-nix.homeManagerModules.default ];

  # Centralized MCP server registry. MCP-aware programs (e.g. claude-code)
  # consume these via their own `enableMcpIntegration` option.
  programs.mcp.enable = true;

  mcp-servers.programs = {
    context7.enable = true;
    playwright.enable = true;
    chrome-devtools = {
      enable = true;
      # The default pulls pkgs.google-chrome into the store, a second copy of
      # the Chrome already installed in /Applications.
      executable = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
    };
  };
}
