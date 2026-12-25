#!/usr/bin/env bash
# Rename a GitHub repository and carry its local state along: the ghq checkout,
# origin, core.hooksPath, Claude Code history and zoxide.
#   rename-repo.sh OWNER/OLD NEW           show what is left to do
#   rename-repo.sh OWNER/OLD NEW --apply   do it (safe to rerun after a failure)
set -euo pipefail

usage() { echo "usage: $(basename "$0") OWNER/OLD NEW [--apply]" >&2; exit 2; }
[ $# = 2 ] || { [ $# = 3 ] && [ "$3" = --apply ]; } || usage
[[ $1 =~ ^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$ && $2 =~ ^[A-Za-z0-9._-]+$ ]] || usage
APPLY=$(($# - 2))
OLD_REPO=$1
NEW_REPO=${1%/*}/$2
[ "$OLD_REPO" != "$NEW_REPO" ] || usage

die() { echo "error: $*" >&2; exit 1; }
for t in gh ghq git jq perl lsof; do command -v "$t" >/dev/null || die "$t not found"; done

GHQ=$(ghq root)/github.com
export OLD=$GHQ/$OLD_REPO NEW=$GHQ/$NEW_REPO OLD_REPO NEW_REPO
CLAUDE=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
BACKUP=${XDG_STATE_HOME:-$HOME/.local/state}/rename-repo/${OLD_REPO//\//-}-to-$2

# step <description>: true when the caller should act.
step() { if [ "$APPLY" = 1 ]; then echo "==> $1"; else echo "todo: $1"; return 1; fi; }
# Keep the first copy: on a rerun the source may already be rewritten.
backup() { mkdir -p "$BACKUP"; [ -e "$BACKUP/$2" ] || { cp -p "$1" "$BACKUP/$2.part" && mv "$BACKUP/$2.part" "$BACKUP/$2"; }; }
slug() { printf '%s' "$1" | tr -c 'A-Za-z0-9' '-'; }

# --- preflight
[ -d "$OLD" ] || [ -d "$NEW" ] || die "neither $OLD nor $NEW exists"
[ ! -e "$OLD" ] || [ ! -e "$NEW" ] || die "both $OLD and $NEW exist"
case "$PWD/" in "$OLD"/*) [ "$APPLY" = 0 ] || die "run this from outside $OLD" ;; esac
for s in "$CLAUDE"/sessions/*.json; do
  [ -e "$s" ] || continue
  pid=$(jq -r .pid "$s")
  if kill -0 "$pid" 2>/dev/null; then
    msg="Claude Code is running (pid $pid, $(jq -r .cwd "$s")) and would overwrite the files edited here"
    [ "$APPLY" = 0 ] || die "$msg"
    echo "note: $msg"
  fi
done
busy=$(lsof -a -d cwd -Fpcn 2>/dev/null | awk '
  /^p/ { pid = substr($0, 2) } /^c/ { cmd = substr($0, 2) }
  /^n/ { if (index(substr($0, 2) "/", ENVIRON["OLD"] "/") == 1) print "  " pid " " cmd }' || true)
if [ -n "$busy" ]; then
  echo "note: these processes are running inside $OLD:"; echo "$busy"
  [ "$APPLY" = 0 ] || die "close them first"
fi

# --- GitHub
# GitHub redirects the old name, so asking for it tells a finished rename apart
# from an unrelated repository that already holds the new name.
current=$(gh repo view "$OLD_REPO" --json nameWithOwner -q .nameWithOwner) || die "cannot read $OLD_REPO on GitHub"
case $current in
  "$NEW_REPO") ;;
  "$OLD_REPO") if step "rename $OLD_REPO to $NEW_REPO on GitHub"; then gh repo rename "$2" -R "$OLD_REPO" --yes; fi ;;
  *) die "$OLD_REPO is $current on GitHub" ;;
esac

# --- checkout
if [ -d "$OLD" ]; then
  if [ "$(git -C "$OLD" worktree list --porcelain | grep -c '^worktree ')" -gt 1 ]; then
    echo "note: linked worktrees need 'git worktree repair' after the move"
  fi
  if step "move $OLD to $NEW"; then mv "$OLD" "$NEW"; fi
fi
DIR=$NEW; [ -d "$DIR" ] || DIR=$OLD
url=$(git -C "$DIR" remote get-url origin)
new_url=$(URL=$url perl -e '$_ = $ENV{URL}; s{\Q$ENV{OLD_REPO}\E(?=(\.git)?/?$)}{$ENV{NEW_REPO}}; print')
if [ "$url" != "$new_url" ]; then
  if step "point origin at $new_url"; then git -C "$DIR" remote set-url origin "$new_url"; fi
fi
hooks=$(git -C "$DIR" config --local core.hooksPath || true)
case $hooks in "$OLD"/*)
  if step "move core.hooksPath along"; then git -C "$DIR" config --local core.hooksPath "$NEW${hooks#"$OLD"}"; fi ;;
esac

# --- Claude Code history
# A folder name cannot tell repo/sub from repo-sub, so go by the recorded cwd.
owned() {
  local cwd found=1
  while IFS= read -r cwd; do
    [ "$(slug "$cwd")" = "$(basename "$1")" ] || continue
    case $cwd/ in "$OLD"/*) found=0 ;; *) return 1 ;; esac
  done < <(find "$1" -name '*.jsonl' -exec grep -ohE '"cwd":"[^"]*"' {} + | sort -u | sed 's/^"cwd":"//; s/"$//')
  return $found
}
# Only JSON strings that start with the path are rewritten, so text that merely
# quotes it stays as it was.
rewrite_log() {
  perl -pi -e '
    s{(?<!\\)"\Q$ENV{OLD}\E(?=["/])}{"$ENV{NEW}}g;
    s{(?<!\\)"remote":"\Q$ENV{OLD_REPO}\E"}{"remote":"$ENV{NEW_REPO}"}g' "$1"
}
base=$CLAUDE/projects/$(slug "$OLD")
for src in "$base" "$base"-*; do
  [ -d "$src" ] || continue
  if ! owned "$src"; then
    [ "$src" != "$base" ] || die "$src also holds sessions of another folder, or none; move it by hand"
    continue
  fi
  dst=$CLAUDE/projects/$(slug "$NEW")${src#"$base"}
  [ ! -e "$dst" ] || die "both $src and $dst exist"
  if step "move Claude Code history to $dst"; then
    mkdir -p "$BACKUP/projects"
    rm -rf "$dst.part"
    cp -Rp "$src" "$dst.part"
    # Claude Code orders and expires sessions by mtime.
    (cd "$src" && find . -name '*.jsonl' -print0) | while IFS= read -r -d '' f; do
      rewrite_log "$dst.part/$f"; touch -r "$src/$f" "$dst.part/$f"
    done
    mv "$dst.part" "$dst"
    mv "$src" "$BACKUP/projects/"
  fi
done
f=$CLAUDE/history.jsonl
if [ -f "$f" ] && grep -qF -e "\"project\":\"$OLD\"" -e "\"project\":\"$OLD/" "$f"; then
  if step "update $f"; then
    backup "$f" history.jsonl
    perl -pi -e 's{"project":"\Q$ENV{OLD}\E(?=["/])}{"project":"$ENV{NEW}}g' "$f"
  fi
fi
# shellcheck disable=SC2016
filter='
  def path: if . == env.OLD or startswith(env.OLD + "/") then env.NEW + .[(env.OLD | length):] else . end;
  def repo: if . == env.OLD_REPO then env.NEW_REPO else . end;
  if .projects then .projects |= with_entries(.key |= path) else . end
  | if .githubRepoPaths then .githubRepoPaths |= with_entries(.key |= repo | .value |= map(path)) else . end'
for f in "$CLAUDE/.claude.json" "$HOME/.claude.json"; do
  [ -f "$f" ] || continue
  if ! jq -e "($filter) == ." "$f" >/dev/null; then
    if step "update $f"; then
      backup "$f" "$(slug "$f")"
      (umask 077; jq "$filter" "$f" >"$f.new")
      mv "$f.new" "$f"
    fi
  fi
done

# --- zoxide
if command -v zoxide >/dev/null; then
  while IFS= read -r p; do
    case $p/ in "$OLD"/*)
      if step "replace $p in zoxide"; then zoxide add "$NEW${p#"$OLD"}"; zoxide remove "$p"; fi ;;
    esac
  done < <(zoxide query --list --all)
fi

if [ "$APPLY" = 0 ]; then echo; echo "Nothing was changed. Rerun with --apply."; exit; fi
echo "==> check that the renamed repository can be reached"
git -C "$NEW" ls-remote origin HEAD
echo "Done. Backups of the Claude Code files: $BACKUP"
