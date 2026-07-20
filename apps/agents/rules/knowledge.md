# Knowledge Placement

Durable knowledge goes where it either cannot desync from the code or fails
loudly when it does.

```
CLAUDE.md      index over docs/agents/ + inline rules an agent can't look up
docs/
├── adr/       frozen decisions — Context/Decision/Consequences, dated
├── findings/  frozen empirical findings / durable root causes, dated
└── agents/    current-state working context — the only editable prose home
    └── glossary.md
```

Files in `docs/adr/` and `docs/findings/` are named `NNNN-slug.md` — a
zero-padded sequence number — so they sort in creation order and grep by
topic.

**Frozen means the substance is frozen.** An ADR or finding is written once
and its body never rewritten — it stays the honest record of what was decided
or observed then. Two after-the-fact edits are allowed, because a stale frozen
file that looks current lies to whoever greps into it:

- a one-line status marker at the top — `Superseded by: <file>` on an
  overturned ADR, `Invalidated by: <file>` on a finding that no longer holds;
- editorial fixes (typos, broken paths) that change no meaning.

Decide placement by kind. Only the first rule below is a precedence rule; the
rest are disjoint homes, and knowledge that spans kinds is split across them
with cross-references (a benchmark that motivated a decision: a finding, plus
an ADR citing it).

- **Executable invariant** → a test, not a comment. A stale comment lies
  silently; a test fails. Put the _why_ in the test name, or in a comment
  inside the test when the name gets cramped, so a failing test explains
  itself instead of getting "fixed" by weakening the assertion.
- **A decision between alternatives** (why this shape and not another) →
  `docs/adr/`, one file per decision — Context / Decision / Consequences.
  Threshold: a decision earns an ADR when a future reader might plausibly
  re-litigate it; a choice whose diff explains itself goes in the commit
  message. When a decision is overturned, one change does all three: write
  the new ADR, mark the old one `Superseded by:`, and update the
  `docs/agents/` doc it governs.
- **An empirical finding** that would need re-measuring to rediscover (a
  benchmark, a browser quirk) or a **durable root cause** a bug taught you →
  `docs/findings/`, one file per finding — light freeform (what was observed
  → what it means). A routine bugfix whose diff explains itself needs no
  finding; git already holds it. When a re-measurement contradicts a finding,
  write the new finding and mark the old one `Invalidated by:`.
- **Current-state context an agent needs before touching the code** →
  `docs/agents/`, one topic per file — the AI agent's working context, and
  the _only_ editable prose home. It holds the current map: the domain
  glossary (`docs/agents/glossary.md`), the content model, the architecture,
  the working rules. It is the single source of current truth: the present is
  read from here, never from the frozen logs. It is also the only home that
  can desync from the code silently, so three constraints keep it checkable:
  - **Current state only, citing its sources.** No why, no history, no
    measurement content — those stay frozen in the logs. Instead, each doc
    cites the ADRs that govern it and the findings it currently relies on.
    The citations give current truth an address: a frozen file that is cited
    is load-bearing, an uncited one is history — and an overturn that forgot
    to propagate shows up as a doc citing a superseded ADR.
  - **Regenerable, not a scratchpad.** Everything here is reconstructable
    from the code plus the frozen logs — not a session log, a TODO list, or
    a home for one-of-a-kind facts. One exception: the glossary is a primary
    source, holding domain meaning that lives in people's heads rather than
    the code — definitions only, no narrative.
  - **Minimal.** Only load-bearing prose an agent needs before touching the
    code.
- **Runtime constraint** neither derivable from the code nor worth a test
  (e.g. which library owns a DOM property) → one line of comment where it
  bites, pointing at the doc if one exists.

The desync check rides on review: a change that adds an ADR or a finding also
updates the `docs/agents/` doc it affects — or says explicitly that none
does. That review moment is the only point where the editable home gets
reconciled with the frozen logs; don't let it pass silently.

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
