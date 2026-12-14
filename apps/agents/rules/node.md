## Node

Manage dependencies with `vp` and run `package.json` scripts with `vpr`, never npm, pnpm, yarn or bun directly. `vp` picks the package manager from the `packageManager` field or the existing lockfile, so a project keeps the manager it already uses. Use `vpx` only for binaries the project's dependencies provide, since it downloads and runs any other package without asking.
