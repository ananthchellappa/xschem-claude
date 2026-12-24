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
t=${XSCHEM_COMMIT-}
if [ -z "$t" ]; then
  t=unknown
  if git ls-files --error-unmatch xschem.h >/dev/null 2>&1; then
    h=$(git rev-parse --short HEAD 2>/dev/null) || h=
    if [ -n "$h" ]; then
      if git diff --quiet HEAD -- . >/dev/null 2>&1; then t=$h; else t=$h+; fi
    fi
  fi
fi
t=$(printf '%s' "$t" | LC_ALL=C tr -c 'A-Za-z0-9._+-' '_' 2>/dev/null | cut -c1-40 2>/dev/null)
[ -n "$t" ] || t=unknown
printf '%s\n' "$t"
exit 0
