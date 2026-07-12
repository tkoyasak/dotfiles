# ADR Format

An ADR records one decision — why the code took this shape and not another.
ADRs live in `docs/adr/` with sequential numbering: `0001-slug.md`,
`0002-slug.md`, etc. Scan for the highest existing number and increment.
Create the directory lazily — only when the first ADR is needed.

## Template

```md
# {Short title of the decision}

Decided {YYYY-MM-DD}.

## Context

{What forces are in play — the problem, the constraints, and why the
obvious answer isn't free.}

## Decision

{What was decided, stated as the rule the code now follows.}

## Consequences

{What the choice costs and what was rejected — the explicit no-s are as
valuable as the yes-s.}
```

The only metadata is the decision date, one line under the title. There is no
status field and no supersession link — the directory is immutable by
convention, and current truth lives in `docs/agents/`, not here (see below).
Always the three sections — Context / Decision / Consequences. Keep each
short; an ADR is still a one-screen document.

## Immutable, and not the current-state surface

An ADR is a historical record, not a living document. Write it when the
decision is made and **never edit it afterward** — not its Decision, not a
status, not a supersession note.

When a later decision overturns this one, do **not** touch this ADR. Write a
_new_ ADR and update the `docs/agents/` doc it affects. This ADR stays as the
honest account of what was decided when it was written; the new one records
what was decided later. Current truth is never read from `docs/adr/` — it is
read from `docs/agents/`, the single editable current-state surface. That is
why an immutable decision log never desyncs and never needs maintenance:
nobody reads it to learn the present, so a stale-looking old ADR is simply
history, not a lie about now.

## When to write an ADR

All three of these must be true:

1. **Hard to reverse** — the cost of changing your mind later is meaningful
2. **Surprising without context** — a future reader will look at the code and wonder "why on earth did they do it this way?"
3. **The result of a real trade-off** — there were genuine alternatives and you picked one for specific reasons

If a decision is easy to reverse, skip it — you'll just reverse it. If it's not surprising, nobody will wonder why. If there was no real alternative, there's nothing to record beyond "we did the obvious thing."

### What qualifies

- **Architectural shape.** "We're using a monorepo." "The write model is event-sourced, the read model is projected into Postgres."
- **Integration patterns between contexts.** "Ordering and Billing communicate via domain events, not synchronous HTTP."
- **Technology choices that carry lock-in.** Database, message bus, auth provider, deployment target. Not every library — just the ones that would take a quarter to swap out.
- **Boundary and scope decisions.** "Customer data is owned by the Customer context; other contexts reference it by ID only." The explicit no-s are as valuable as the yes-s.
- **Deliberate deviations from the obvious path.** "We're using manual SQL instead of an ORM because X." Anything where a reasonable reader would assume the opposite. These stop the next engineer from "fixing" something that was deliberate.
- **Constraints not visible in the code.** "We can't use AWS because of compliance requirements." "Response times must be under 200ms because of the partner API contract."
- **Rejected alternatives when the rejection is non-obvious.** If you considered GraphQL and picked REST for subtle reasons, record it — otherwise someone will suggest GraphQL again in six months.
