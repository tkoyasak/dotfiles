---
name: vcs
description: Use when running version control commands, git or jj: committing, rebasing, pushing, or reading history.
---

A repo with a `.jj` directory is a jj repo, colocated or not: write through jj and keep git to read-only inspection. Elsewhere use git.

## jj operations

- Check `jj help <cmd>` before a command or flag you are unsure of instead of trusting memory, since jj changes fast between releases.
- Pass every message and path on the command line, since a bare `jj describe`, `jj split` or `jj squash -i` opens an editor or diff UI the agent cannot drive.
- Bookmarks stay put when you commit: move one with `jj bookmark set <name> -r <rev>` before `jj git push -b <name>`, or push an unnamed change with `jj git push -c <rev>`.
- After a PR lands by squash or rebase merge, `jj git fetch` leaves the original changes behind as stale heads: `jj abandon` them.
- For stacked PRs, start each change on the one below with `jj new <rev>`, give each its own bookmark, and open each PR with `gh pr create --base <lower bookmark> --head <bookmark>`. Editing a lower change rebases the ones above and carries their bookmarks along, so one `jj git push -b <a> -b <b>` updates the whole stack. Once the bottom PR lands, `jj rebase -s <next> -o main` onto the fetched main.
