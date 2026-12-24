---
name: add-tool
description: Use when adding a CLI tool or app to these dotfiles, including a request to use a tool named by name or repo URL.
---

Choose the source from the assets of the tool's latest upstream release. A macOS x86_64 binary makes it a `globalConfig.tools` entry in `apps/mise/default.nix`. Without one, follow the precedents commented there (a `cargo:`, `npm:` or `conda:` build, or a pinned last version), and fall back to nixpkgs in `home/packages.nix`. GUI apps go to the Homebrew casks in `modules/apps.nix`. Name a mise tool by its registry shorthand when `mise registry <name>` resolves, else `aqua:<owner>/<repo>`, else `github:<owner>/<repo>`. Put it in the matching group, following the order stated at the top of `tools`, with a one-line comment wherever the choice of source is not the obvious one. A tool that needs config or shell init also gets an `apps/<tool>/` module, as AGENTS.md describes.

Before editing, install it into a throwaway mise so the real install stays untouched, with `$d` an empty scratch directory holding an empty `empty.toml`:

    MISE_DATA_DIR=$d/data MISE_CACHE_DIR=$d/cache MISE_GLOBAL_CONFIG_FILE=$d/empty.toml mise exec -v <tool>@latest -- <bin> --version

The step is done when the log names the asset you expect and the binary prints the latest release. When a release ships variants and mise picks the wrong one, set `asset_pattern`. A release younger than the `minimum_release_age` in that file is skipped, so expect the previous version until it ages.

Finish with `nix run .#build` and confirm the entry appears in the generated mise config. Leave `nix run .#switch` and `mise install` to the user.
