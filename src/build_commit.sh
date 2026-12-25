#!/bin/sh
# build_commit.sh: prints the one word the program records as the commit it was built from
# (src/Makefile hands it to build_commit.c; issue 2391). Run in src/. It never fails and
# always prints one line:
#   - the text given from outside in XSCHEM_COMMIT (the environment, or `make XSCHEM_COMMIT=...`):
#     for a packager, and for two builds that must come out the same byte for byte;
#   - else the abbreviated commit of the git checkout this folder is tracked in, with a `+`
#     after it where tracked files under this folder differ from that commit;
#   - else (no git, no checkout, this folder not tracked in it) the word `unknown`.
# Whatever the text, only letters, digits and . _ + - come out (anything else becomes _), and
# no more than 40 characters: the word goes into a C string and into a comment of the session log.
# git is only asked: it takes no lock in the repository and does not write its index
# (GIT_OPTIONAL_LOCKS=0), so a build never stands in the way of a git command of the person's.
# git is asked first with GIT_DIR, GIT_WORK_TREE and GIT_INDEX_FILE dropped, so that it finds
# the checkout from this folder. Two places set them for a build that a hook starts: the
# commit hooks of a linked worktree (GIT_DIR names the worktree's own folder, no
# GIT_WORK_TREE) and a git started with --git-dir=.git --work-tree=. (both names relative to
# the checkout's top, wrong in this folder). Only where that finds no checkout is git asked
# with the environment as it was given (a source folder whose repository is kept elsewhere).

# the word git gives for this folder, with the mark; nothing where this folder is not tracked
git_word() {
  git ls-files --error-unmatch xschem.h >/dev/null 2>&1 || return 0
  h=$(git rev-parse --short HEAD 2>/dev/null) || h=
  [ -n "$h" ] || return 0
  # `git status` only reads (it honours the setting above); `git diff` would write the
  # index where a file's time changed and its bytes did not
  s=$(git status --porcelain --untracked-files=no -- . 2>/dev/null) || s=failed
  if [ -z "$s" ]; then printf '%s' "$h"; else printf '%s+' "$h"; fi
}

t=${XSCHEM_COMMIT-}
if [ -z "$t" ]; then
  GIT_OPTIONAL_LOCKS=0
  export GIT_OPTIONAL_LOCKS
  t=$(unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE; git_word)
  [ -n "$t" ] || t=$(git_word)
  [ -n "$t" ] || t=unknown
fi
t=$(printf '%s' "$t" | LC_ALL=C tr -c 'A-Za-z0-9._+-' '_' 2>/dev/null | cut -c1-40 2>/dev/null)
[ -n "$t" ] || t=unknown
printf '%s\n' "$t"
exit 0
