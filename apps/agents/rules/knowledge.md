# Knowledge Placement

Durable knowledge goes where it either cannot desync from the code or fails
loudly when it does. Decide in this order:

- **Executable invariant** → a test, not a comment. A stale comment lies
  silently; a test fails. Put the _why_ in the test name so a failing test
  explains itself instead of getting "fixed" by weakening the assertion.
- **Decision between alternatives** (why this shape and not another) →
  `docs/adr/`. A test can only assert what holds, never why the alternative
  was rejected. Write an ADR as explicit Status / Context / Decision /
  Consequences sections, Status carrying the decision date
  (`Accepted (2026-07-06).`); the consequences name what was rejected and
  what the choice costs. ADRs are living documents — renamed and rewritten
  when the decision changes, git as the history; no supersession chains.
- **Empirical finding** that would need re-measuring to rediscover
  (benchmarks, browser quirks) → `docs/issues/` write-up.
- **Any other prose an agent needs before touching the code** →
  `docs/agents/`, one topic per file. This is audience-scoped, not
  kind-scoped: the map of the current state (domain glossary at
  `docs/agents/glossary.md`, content model, architecture) and the working
  instructions both live here. adr and issues hold knowledge that earned its
  keep (a decision, a measurement); agents/ holds what exists purely to make
  the next session effective — and is the only home where prose can desync
  silently, so refuse why-knowledge and measurements at the door.
- **Runtime constraint** neither derivable from the code nor worth a test
  (e.g. which library owns a DOM property) → one line of comment where it
  bites, pointing at the doc if one exists.

CLAUDE.md is an index over these homes (one line + pointer each) plus,
inline, only the rules an agent could violate without ever thinking to look
them up (tool choice, generated files, identity conventions). Pointers, not
`@`-imports — importing puts every line back in every context window and
undoes the split.

Comments carry only what none of the above can: no narration, no rationale on
self-evident changes.

Two boundaries:

- This layout is for repos I own. In a repo that doesn't follow it, don't
  impose it uninvited: no decision log → rationale goes in the commit
  message; no write-up home → the PR description.
- Project truths belong in the repo (CLAUDE.md as a short index, details in
  the docs it points to), not in per-project memory. Memory holds the user's
  preferences and workflow, not facts the repo already records.
