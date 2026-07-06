# Knowledge Placement

Durable knowledge goes where it either cannot desync from the code or fails
loudly when it does. By kind:

- **Executable invariant** → a test, not a comment. A stale comment lies
  silently; a test fails. Put the _why_ in the test name so a failing test
  explains itself instead of getting "fixed" by weakening the assertion.
- **Decision between alternatives** (why this shape and not another) → the
  project's decision log (e.g. an ADR dir) if it has one; otherwise the
  commit message. A test can only assert what holds, never why the
  alternative was rejected. Write an ADR as explicit Status / Context / Decision /
  Consequences sections, Status carrying the decision date
  (`Accepted (2026-07-06).`); the consequences name what was rejected and
  what the choice costs.
- **Empirical finding** that would need re-measuring to rediscover
  (benchmarks, browser quirks) → the project's write-up home (e.g.
  `docs/issues/`) if it has one; otherwise the PR description.
- **Runtime constraint** neither derivable from the code nor worth a test
  (e.g. which library owns a DOM property) → one line of comment where it
  bites, pointing at the doc if one exists.

Comments carry only what none of the above can: no narration, no rationale on
self-evident changes.

Two boundaries:

- Don't invent doc conventions unprompted. If a repo has no ADR dir, rationale
  goes in the commit message — don't create `docs/` structures on your own.
- Project truths belong in the repo (CLAUDE.md as a short index, details in
  the docs it points to), not in per-project memory. Memory holds the user's
  preferences and workflow, not facts the repo already records.
