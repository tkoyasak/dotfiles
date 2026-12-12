{ ... }:
{
  programs.codex = {
    enable = true;
    package = null; # installed via mise
    context = ../agents/AGENTS.md;
  };
}
