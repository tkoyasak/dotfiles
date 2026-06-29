# Rust

## Locating Downloaded Crate Sources

`CARGO_HOME` is **not** `~/.cargo` here — it lives under `$XDG_DATA_HOME`
(`~/.local/share/cargo`). When reading a dependency's source, look there:

- Registry crates: `$CARGO_HOME/registry/src/<registry>/<crate>-<version>/`
- Git dependencies: `$CARGO_HOME/git/checkouts/<repo>-<hash>/<rev>/`

Resolve `$CARGO_HOME` from the environment; don't assume `~/.cargo`.
