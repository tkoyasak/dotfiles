---
name: rename-repo
description: Use when renaming one of tkoyasak's repositories or projects, including its GitHub repo, ghq checkout and Claude Code history.
---

`rename-repo.sh`, next to this file, renames the GitHub repository and carries the ghq checkout, `origin`, `core.hooksPath`, Claude Code history and zoxide along. The names inside the code, and state only this project has, are yours to find.

1. **Rename inside the repository.** Search tracked files and file names for the old name in every casing. Before changing a match, decide whether something already stored or published depends on it, such as an object key, database name, keyring entry or published package. Keep those, with a comment saying why, or plan their migration. Done when every remaining match is deliberate and the project's checks pass.
2. **List the state outside it.** Check dotfiles, exported environment variables, data directories, secret stores, installed binaries, CI and deploy settings, and other repositories that link to this one. For each, agree with the user who changes it and whether it happens before or after step 4. Copy secrets to the new name without printing them, and leave the old entries until the new ones work.
3. **Dry run.** `bash <skill dir>/rename-repo.sh OWNER/OLD NEW` prints what it would change. Show the user the output.
4. **Hand over the apply.** The script refuses to run while any Claude Code session is open, this one included, because a running session writes the old paths back. Give the user the same command with `--apply`, to run from a plain terminal outside the repository, and tell them to resume with `claude --continue` from the new path. It is safe to rerun after a failure.
5. **Finish from the new path.** Do the remaining items from step 2, plus `mise trust` or `direnv allow` if the repository uses them, since both are tied to the path. Done when a new login shell sees the new name, the project runs, and a search of the places in step 2 finds no unintended old name. Then offer to remove the old binary, old secrets and the backup directory the script printed.
