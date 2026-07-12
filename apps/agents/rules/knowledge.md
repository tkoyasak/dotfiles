# Knowledge Placement

Durable knowledge goes where it either cannot desync from the code or fails
loudly when it does.

```
CLAUDE.md      index over docs/agents/ + inline rules an agent can't look up
docs/
├── adr/       immutable decisions — Context/Decision/Consequences, dated
├── findings/  immutable empirical findings / durable root causes, dated
└── agents/    current-state working context — the only editable prose home
    └── glossary.md
```

Decide in this order:

- **Executable invariant** → a test, not a comment. A stale comment lies
  silently; a test fails. Put the _why_ in the test name so a failing test
  explains itself instead of getting "fixed" by weakening the assertion.
- **A decision between alternatives** (why this shape and not another) →
  `docs/adr/`, one file per decision — Context / Decision / Consequences,
  carrying the date it was decided. **Immutable**: written when the decision is
  made, never edited after. Not the classic living ADR — no status lifecycle,
  no supersession link. When a decision is overturned, write a _new_ ADR and
  update the `docs/agents/` doc it affects; the old ADR stays as the honest
  record of what was decided then.
- **An empirical finding** that would need re-measuring to rediscover (a
  benchmark, a browser quirk) or a **durable root cause** a bug taught you →
  `docs/findings/`, one file per finding — immutable, carrying its date, light
  freeform (what was observed → what it means). A routine bugfix whose diff
  explains itself needs no finding; git already holds it.
- **Current-state context an agent needs before touching the code** →
  `docs/agents/`, one topic per file — the AI agent's working context, and the
  _only_ editable prose home. It holds the current map and nothing else: the
  domain glossary (`docs/agents/glossary.md`), the content model, the
  architecture, the working rules. It is the single source of current truth:
  the present is read only from here, never from the frozen logs (`docs/adr/`,
  `docs/findings/`). It is also the only home where prose can desync from the
  code silently, so three constraints keep it minimal and checkable:
  - **Current state only.** No why, no history, no measurement — those are
    frozen in `docs/adr/` and `docs/findings/`.
  - **Regenerable, not a scratchpad.** Everything here is reconstructable from
    the code plus the frozen logs — not a session log, a TODO list, or a home
    for one-of-a-kind facts. If it couldn't be regenerated, it belongs in a
    frozen log.
  - **Minimal.** Only load-bearing prose an agent needs before touching the
    code.
- **Runtime constraint** neither derivable from the code nor worth a test
  (e.g. which library owns a DOM property) → one line of comment where it
  bites, pointing at the doc if one exists.

CLAUDE.md is an index over `docs/agents/` (one line + pointer each) plus,
inline, only the rules an agent could violate without ever thinking to look
them up (tool choice, generated files, identity conventions). Pointers, not
`@`-imports — importing puts every line back in every context window and
undoes the split.

Comments carry only what none of the above can: no narration, no rationale on
self-evident changes.

Two boundaries:

- This layout is for repos I own. In a repo that doesn't follow it, don't
  impose it uninvited: no decision log → rationale goes in the commit message;
  no write-up home → the PR description.
- Project truths belong in the repo (CLAUDE.md as a short index, details in the
  docs it points to), not in per-project memory. Memory holds the user's
  preferences and workflow, not facts the repo already records.
