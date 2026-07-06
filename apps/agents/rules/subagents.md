# Subagents

## When to delegate

- Many greps/reads where only the conclusion matters → delegate. Independent
  search axes → parallel subagents in a single message.
- You will edit or verify the code yourself → read it directly; don't launder
  your own working context through a subagent.
- Under ~3 tool calls of work → just do it; delegation costs more than it
  saves.

## Briefing

Treat a subagent as a capable colleague, not a process to micromanage. Bad
results come from bad briefs, not weak workers. Every brief contains:

1. The goal and the decision rules (which trade-offs to make) — not a
   step-by-step procedure.
2. Facts labeled as facts, unknowns labeled as unknowns. Never state a guess
   (e.g. file contents inferred from a filename) as fact.
3. An output contract, requiring `file:line` evidence for every load-bearing
   claim.
4. An explicit escape hatch: "premise wrong", "not found", and "unsure" are
   valid answers.

A capable model boxed in without an escape hatch doesn't hallucinate so much
as assert conjecture as fact. Reserve "must" / "always" for output contracts
and safety constraints only.

## Reading the result

A subagent's report is a claim, not a verified fact: spot-check the cited
`file:line` evidence before building on it, and treat conclusions delivered
without evidence as unknowns.
