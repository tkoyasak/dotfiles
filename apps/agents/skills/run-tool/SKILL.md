---
name: run-tool
description: Use when a CLI tool a task needs is not installed.
---

Tools missing from the global environment are left out on purpose. Never install them, globally or otherwise. Run them one-off instead: `mise exec <tool>@<version> -- <cmd>` (`npm:<pkg>` for an npm package), `uvx <pkg>`, or `nix run nixpkgs#<pkg>` (`nix shell nixpkgs#<pkg> -c <cmd>` when the binary name differs).
