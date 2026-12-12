## Version control

Clone repositories with `ghq get` and find local checkouts with `ghq list -p`.

When a repo has a `.jj` directory, make every change through jj and use git only to inspect; the `jj` skill covers jj operations.

In tkoyasak's own repositories (origin under `github.com/tkoyasak`), commit directly to `main`. With jj, stack changes on `main` and move the bookmark forward with `jj bookmark set main -r <rev>`. Open a PR only when asked.

Keep each commit to one logical change. Write the message in Conventional Commits form with an imperative English subject, and use the body for the why: the background and reasons behind the change, based on facts you have checked. If you don't know the reason, check or measure until you do, then write it.
