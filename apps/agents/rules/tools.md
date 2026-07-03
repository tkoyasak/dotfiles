# Preferred CLI Tools

Modern replacements for the classic Unix tools are installed here. When you drop
to a shell, reach for these first — they're on `PATH` and match how the
environment is configured.

## Search & Inspect

| Use               | Instead of        | Notes                                                                                                               |
| ----------------- | ----------------- | ------------------------------------------------------------------------------------------------------------------- |
| `rg` (ripgrep)    | `grep`            | Respects `.gitignore`, faster, better defaults.                                                                     |
| `fd`              | `find`            | Simpler syntax, `.gitignore`-aware.                                                                                 |
| `ast-grep` (`sg`) | `grep` (for code) | Structural / AST search when a regex would be brittle — matches code shapes, not text.                              |
| `bat`             | `cat`             | Human-facing reads (syntax highlighting); `bat -pp` for plain output. Prefer the Read tool for files you'll act on. |
| `eza`             | `ls`              | —                                                                                                                   |
| `procs`           | `ps`              | —                                                                                                                   |
| `dust`            | `du`              | Clearer, sorted disk-usage tree.                                                                                    |
| `jq`              | —                 | JSON querying / formatting.                                                                                         |

## Fetching

- **`gh`** for anything on GitHub (github.com / raw.githubusercontent.com /
  api.github.com) — not `curl`. It carries auth and handles the API.
- **`defuddle`** to extract clean markdown from a web page instead of fetching
  raw HTML (skip it for URLs already ending in `.md`).

## Package Managers

Use the project's declared package manager if one is committed (lockfile,
`packageManager` field, etc.). Otherwise default to these:

- **Node**: **`bun`** — for installs, running scripts, and as the runtime. Fall
  back to `pnpm` only when a project's lockfile requires it; avoid `npm`/`yarn`.
- **Python**: **`uv`** — for envs, installs, and running (`uv run`). Not
  `pip`/`poetry`/`pyenv` directly.
- **Rust**: **`cargo`**.

## Misc

- **`zstd`** for compression.
- **`just`** / **`pkf` (pkfire)** for task running when a project defines them.

## Notes

- Project dev toolchains (LSP / formatter / linter) come from each repo's own
  dev shell via direnv, not from the global set — don't assume a project's tools
  are globally installed.
