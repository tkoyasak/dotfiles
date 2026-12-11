## Tools

Prefer `rg` over grep, `fd` over find, `bat` over cat, `eza` over ls, and `dust` over du. Use `jq` for JSON. Use `gh` for GitHub, not curl. Use the `ast-grep` skill for structural code search.

If a tool is missing, use the `install-tool` skill. Never add it globally yourself.

### External sources

- Use the `web-search` skill to search or fetch the web.
- To read a few files of a GitHub repository, use `gh repo read-file` and `gh repo read-dir` instead of cloning.
- Clone with `ghq get`, not `git clone`. Find a local checkout with `ghq list -p`.
