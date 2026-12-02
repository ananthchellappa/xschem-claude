#!/bin/sh
# Launch xschem in the ihp-sg13g2 Cadence-style workarea.
#   ./ihp-sg13g2/run.sh [cell.sch ...] [xschem options]
# Resolves paths relative to this script, so it works from anywhere in the repo.
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)

# The sheets to open are the arguments before the first option. They are kept off xschem's
# own command line: xschem reads a sheet named there BEFORE it runs --script, that is before
# cadence_style_rc has registered this workarea's libraries, and every symbol of the sheet
# comes up missing. The rc opens them once the libraries are there
# (cadence::open_launch_sheet in src/cadence_style_rc), one per line of this variable.
XSCHEM_WORKAREA_SHEET=
while [ $# -gt 0 ]; do
  case $1 in
    -*) break ;;
    *) XSCHEM_WORKAREA_SHEET="$XSCHEM_WORKAREA_SHEET$1
" ; shift ;;
  esac
done
export XSCHEM_WORKAREA_SHEET
exec "$repo/src/xschem" --script "$here/cadence_style_rc" "$@"
