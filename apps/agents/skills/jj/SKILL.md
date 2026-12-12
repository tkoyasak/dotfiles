---
name: jj
description: Use when running jj commands: committing, rebasing, pushing, or opening PRs.
---

## jj operations

- jj changes quickly between releases, so check `jj help <cmd>` for any command or flag you are unsure of rather than relying on memory.
- Give every message and path on the command line: a bare `jj describe`, `jj split` or `jj squash -i` opens an editor or diff UI that the agent cannot drive.
- Bookmarks don't follow new commits. Move one with `jj bookmark set <name> -r <rev>` before `jj git push -b <name>`, or push an unnamed change with `jj git push -c <rev>`.
- For stacked PRs, start each change on top of the one below with `jj new <rev>`, give each its own bookmark, and open its PR with `gh pr create --base <lower bookmark> --head <bookmark>`. Editing a lower change rebases the ones above and carries their bookmarks along, so a single `jj git push -b <a> -b <b>` updates the whole stack. When the bottom PR lands, rebase the rest onto the fetched main with `jj rebase -s <next> -o main`.
- After a squash or rebase merge, `jj git fetch` leaves the original changes behind as stale heads; remove them with `jj abandon`.
