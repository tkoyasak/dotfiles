## Version control

Clone with `ghq get`, not `git clone`. Find a local checkout with `ghq list -p`.

In a repo with a `.jj` directory, write through jj and keep git to read-only inspection; use the `jj` skill for jj operations.

In repositories owned by tkoyasak (origin under `github.com/tkoyasak`), commit straight onto `main` rather than a branch and PR: in jj, stack changes on `main` and advance it with `jj bookmark set main -r <rev>`. Open a PR only when asked.

Make each commit one logical change. Write Conventional Commits messages with an imperative English subject and a body giving the why: the background and reason for the change, stated from facts you have checked. When the reason is unknown, find it out by checking or measuring before you write it.
