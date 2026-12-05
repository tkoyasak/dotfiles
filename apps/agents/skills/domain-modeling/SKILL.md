---
name: domain-modeling
description: Build and sharpen a project's domain model. Use when the user wants to pin down domain terminology or a ubiquitous language, or when another skill needs to maintain the domain model.
---

# Domain Modeling

Actively build and sharpen the project's domain model as you design. This is the _active_ discipline — challenging terms, inventing edge-case scenarios, and writing terms into the glossary the moment they crystallise. (Merely _reading_ the glossary for vocabulary is not this skill — that's a one-line habit any skill can do. This skill is for when you're changing the model, not just consuming it.)

## File structure

Docs follow the knowledge-placement rule (see the `knowledge.md` global rule): everything an agent needs before touching the code → `docs/agents/` (the only editable prose home); decisions → the commit message / PR description, not a file. This skill owns one home — the glossary in `docs/agents/`:

```
/
├── CLAUDE.md                          ← index over docs/agents/ + look-up-proof rules
├── docs/
│   └── agents/
│       ├── glossary.md                ← the domain glossary (this skill)
│       └── …                          ← other current-state prose (editable)
└── src/
```

Create files lazily — only when you have something to write. If no `docs/agents/glossary.md` exists, create one when the first term is resolved. When creating a glossary or the first agents-facing doc, add its one-line pointer to the CLAUDE.md docs index.

A repo may still have a legacy root `CONTEXT.md` — treat it as the glossary and offer to move it to `docs/agents/glossary.md`.

## During the session

### Challenge against the glossary

When the user uses a term that conflicts with the existing language in the glossary, call it out immediately. "Your glossary defines 'cancellation' as X, but you seem to mean Y — which is it?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical term. "You're saying 'account' — do you mean the Customer or the User? Those are different things."

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific scenarios. Invent scenarios that probe edge cases and force the user to be precise about the boundaries between concepts.

### Cross-reference with code

When the user states how something works, check whether the code agrees. If you find a contradiction, surface it: "Your code cancels entire Orders, but you just said partial cancellation is possible — which is right?"

### Update the glossary inline

When a term is resolved, update `docs/agents/glossary.md` right there. Don't batch these up — capture them as they happen. Use the format in [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md).

The glossary should be totally devoid of implementation details. Do not treat it as a spec, a scratch pad, or a repository for implementation decisions. It is a glossary and nothing else.

### Decisions go in the commit, not a file

When a model decision with real alternatives is made, don't write a decision record. Update the glossary and the `docs/agents/` doc it affects, and make sure the commit message (or PR description) names the rejected alternatives and why they lost.
