#!/bin/bash
# run_suites.sh — GATED driver for ad-hoc suite runs and soaks.
#
# WHY THIS EXISTS: the GUI-test control gate (gui_gate.sh, and the wish panel
# in gui_gate_widget.tcl) is a SHELL library — it only governs a run that
# sources it. full_audit.sh was its only caller, so the very common
#     for i in 1 2 3; do ./src/xschem --pipe -q --nolog --script <t>.tcl; done
# soak loop floods the display with ungated windows and the panel's Pause
# button does nothing. Run suites through THIS instead and Pause works.
#
#   tests/headless/run_suites.sh test_wave_markers
#   tests/headless/run_suites.sh -n 12 test_wave_markers          # a soak
#   tests/headless/run_suites.sh -n 3 test_wave_viewer test_wave_modes
#   tests/headless/run_suites.sh --nogui test_wave_markers        # engine arm
#   tests/headless/run_suites.sh --logdir test_actionlog_suppress_gate
#
# The two default arms pass --nolog. A suite that skips itself for want of an
# action log (`RESULT: SKIP (no log)`, `RESULT: SKIP (needs --logdir ...)`) is
# run a second time on the same arm with a private --logdir, and its verdict
# line is followed by a note saying so (issue 1919).
#
# Names may be given bare (`test_wave_markers`), with `.tcl`, or as a path.
# Repeats are the OUTER loop, so `-n 3 a b` runs a b a b a b — a soak
# interleaves rather than running each suite three times back to back.
#
# DISPLAY: like full_audit.sh, a run gets a PRIVATE Xvfb by default instead of
# borrowing the screen it was launched from (tests/headless/xvfb_arm.sh).
#   AUDIT_DISPLAY=:0    the real screen -- for an eyeball, a WM-dependent test,
#                       or a WSLg-only repro. The gate matters again there.
#   AUDIT_DISPLAY=none  no DISPLAY; GUI legs self-skip
#   AUDIT_SCREEN=WxHxD  pin the virtual screen; default 1920x1080x24
#
# HOME: every run gets a THROWAWAY home, deleted at exit, so the suites cannot
# overwrite your xschem clipboard, ~/.xschem/simulations or window geometry
# (tests/headless/test_home.sh). XSCHEM_TEST_HOME=real opts out (loudly);
# XSCHEM_TEST_HOME=<dir> uses that dir and keeps it; XSCHEM_TEST_KEEP_HOME=1
# keeps the throwaway and prints its path.
#
# CWD: it runs from the REPOSITORY ROOT, whatever directory you start it from,
# after first making any suite path you gave absolute -- as full_audit.sh does.
# xschem autosaves unsaved work as ./untitled~.sch, so a suite run from your home
# directory used to overwrite or delete a ~/untitled~.sch of your own (D13.3).
# That autosave now goes to a PRIVATE directory per run, deleted at the end, so
# it does not land in the checkout either (issue 1486; tests/headless/suite_cwd.sh).
# 51 of the 405 suites write or delete one; nothing else is left behind.
#
# SKIPS: a suite's own `skip:` lines (a row it could not run, and why) are
# printed under its verdict line, indented, whatever the verdict (D13.11), and
# so is a `note: corpus-source -- ...` line, which says a suite listed its
# corpus from the filesystem because the checkout has no `.git` (issue 1485).
#
# Same fail-open contract as full_audit.sh: no DISPLAY, GUI_GATE=0 or no panel
# and it just runs. Disable entirely with `export GUI_GATE=0`. A Stop press
# abandons the remaining runs and exits 3.
#
# A run is PASS on "RESULT: ALL PASS" or on the older run_regression sentinel
# "OVERALL: ok" (issue 0228 — the same banner rule full_audit.sh uses), SKIP if
# it self-skipped for want of an X connection, FAIL otherwise.
#
# Exits 0 only if every run passed or skipped. Spec: doc/claude/specs/gui_test_gate.md
set -u

HERE=$(cd "$(dirname "$0")" && pwd)

# Display arm (may re-exec this script under xvfb-run — keep it above anything
# with side effects). Skipped for --help: spawning an X server to print a
# header block would be absurd, and would also swallow the exit.
_want_help=0
for _a in "$@"; do case "$_a" in -h|--help) _want_help=1 ;; esac; done
if [ "$_want_help" = 0 ]; then
  # A THROWAWAY HOME FIRST, before the display arm, so openbox on the private
  # Xvfb and the xvfb-run re-exec both inherit it (tests/headless/test_home.sh;
  # DECISIONS D4). Refused means refused: never run against the real HOME.
  # shellcheck source=/dev/null
  . "$HERE/test_home.sh"
  test_home_arm || exit $?
  # shellcheck source=/dev/null
  . "$HERE/xvfb_arm.sh"
  xvfb_arm "$0" "$@"
fi
unset _want_help _a

REPO=$(cd "$HERE/../.." && pwd)
XSCHEM="${XSCHEM:-$REPO/src/xschem}"
TIMEOUT="${SUITE_TIMEOUT:-200}"

REPEAT=1
MODE=nolog            # nolog (DISPLAY arm) | nogui | logdir
suites=()

while [ $# -gt 0 ]; do
  case "$1" in
    -n|--repeat) REPEAT="${2:-1}"; shift 2 ;;
    --nogui)     MODE=nogui;  shift ;;
    --logdir)    MODE=logdir; shift ;;
    -h|--help)   sed -n '2,/^set -u$/{/^set -u$/!p}' "$0"; exit 0 ;;   # the header block, up to `set -u`
    -*)          echo "run_suites: unknown option $1" >&2; exit 2 ;;
    *)           suites+=("$1"); shift ;;
  esac
done

if [ "${#suites[@]}" -eq 0 ]; then
  echo "usage: $0 [-n REPEAT] [--nogui|--logdir] <suite> [suite...]" >&2; exit 2
fi
# A relative $XSCHEM means the caller's cwd, which is about to change.
case "$XSCHEM" in
  /*) ;;
  */*) [ -e "$XSCHEM" ] && XSCHEM="$(cd "$(dirname "$XSCHEM")" && pwd)/$(basename "$XSCHEM")" ;;
esac
if [ ! -x "$XSCHEM" ]; then
  echo "FATAL: xschem binary not found/executable at: $XSCHEM" \
       "(build with: cd src && make, or set \$XSCHEM)" >&2
  exit 1
fi

# bare name | name.tcl | path -> path
resolve() {
  case "$1" in
    */*) printf '%s' "$1" ;;
    *.tcl) printf '%s' "$HERE/$1" ;;
    *) printf '%s' "$HERE/$1.tcl" ;;
  esac
}

for _i in "${!suites[@]}"; do
  f=$(resolve "${suites[$_i]}")
  [ -f "$f" ] || { echo "FATAL: no such test file: $f" >&2; exit 1; }
  # a path relative to the caller's cwd, made absolute BEFORE the cd below
  case "$f" in /*) ;; *) suites[$_i]="$(cd "$(dirname "$f")" && pwd)/$(basename "$f")" ;; esac
done
unset _i

# RUN FROM THE REPOSITORY ROOT (DECISIONS D13.3), as full_audit.sh does. xschem
# autosaves unsaved work to ./untitled~.sch; from a tester's home directory that
# OVERWROTE (test_signal_short_nohier_0230) or DELETED (test_crossview_paste) the
# tester's own ~/untitled~.sch.
cd "$REPO" || { echo "FATAL: cannot cd to the repository root $REPO" >&2; exit 1; }

# ... and the autosave itself goes to a PRIVATE directory per run, not into the
# checkout (issue 1486, which is what was left of D12 here). The cwd stays the
# repository root because suites resolve fixtures against [pwd]; only $PWD --
# which is what xschem composes the untitled buffer's path from -- is redirected.
# tests/headless/suite_cwd.sh has the mechanism and the measurements.
# shellcheck source=/dev/null
. "$HERE/suite_cwd.sh"
suite_cwd_arm "$REPO" || true

# shellcheck source=/dev/null
. "$HERE/gui_gate.sh" 2>/dev/null || true

_nruns=$(( REPEAT * ${#suites[@]} ))
if type gate_start >/dev/null 2>&1; then
  gate_start "run_suites: $_nruns run(s) [$MODE] ($(basename "${suites[0]}") ...)" || {
    echo "gui_gate: stopped before start"; suite_cwd_disarm; exit 3; }
fi

PASS=0; FAIL=0; SKIP=0; STOPPED=0; i=0

for _r in $(seq 1 "$REPEAT"); do
  for s in "${suites[@]}"; do
    i=$((i + 1))
    name=$(basename "$(resolve "$s")" .tcl)
    f=$(resolve "$s")

    # pause point BETWEEN atomic runs: the current run always finishes, the
    # loop holds here while Paused and breaks cleanly on Stop.
    if type gate_pause_point >/dev/null 2>&1; then
      if ! gate_pause_point "run_suites | ${name} (${i} of ${_nruns})"; then
        STOPPED=1; echo "gui_gate: STOP -> skipping the remaining runs"; break 2
      fi
    fi

    # A private $PWD for THIS run, so the untitled autosave lands there and is
    # deleted with it (issue 1486). Unarmed, suite_cwd_for echoes $PWD and the
    # `env` is a no-op.
    _scwd=$(suite_cwd_for "${i}_${name}") || true
    # A SUITE THAT SKIPS ITSELF FOR WANT OF AN ACTION LOG IS RUN AGAIN WITH ONE
    # (issue 1919). The two default arms pass --nolog; a suite whose witness is
    # the log then prints `RESULT: SKIP (no log)` -- or `(needs --logdir ...)` --
    # and this driver reported it as skipped "no X" on both arms, so the one
    # documented command never ran it. `_mode` is the arm of THIS attempt; the
    # loop body runs once, or twice for such a suite: the second attempt keeps
    # the arm (a display, or --nogui) and swaps --nolog for a private --logdir.
    # The body of the loop is not indented, to keep its history readable.
    _mode=$MODE; _relog=0
    while :; do
    case "$_mode" in
      nogui)  out=$(timeout "$TIMEOUT" env "PWD=$_scwd" "$XSCHEM" --pipe -q --nolog --nogui --script "$f" 2>&1); ec=$? ;;
      nogui_logdir) tmpd=$(mktemp -d)
              out=$(timeout "$TIMEOUT" env "PWD=$_scwd" "$XSCHEM" --pipe -q --logdir "$tmpd" --nogui --script "$f" 2>&1); ec=$?
              rm -rf "$tmpd" ;;
      logdir) tmpd=$(mktemp -d)
              out=$(timeout "$TIMEOUT" env "PWD=$_scwd" "$XSCHEM" --pipe -q --logdir "$tmpd" --script "$f" 2>&1); ec=$?
              rm -rf "$tmpd" ;;
      *)      out=$(timeout "$TIMEOUT" env "PWD=$_scwd" "$XSCHEM" --pipe -q --nolog --script "$f" 2>&1); ec=$? ;;
    esac

    result=$(printf '%s\n' "$out" | grep -E '^RESULT' | tail -1)

    # ONE banner rule, shared with the other two readers -- issue 0228. This was
    # the only one of the three that could not read the older run_regression
    # sentinel, so a suite printing "OVERALL: ok" and no RESULT: line scored
    # NORESULT here forever while passing every one of its own checks (the
    # inverse of issue 0147). The Tcl reader now shares ONE rule file:
    # tests/banner_rule.tcl defines banner_complete (this same shape), banner_died
    # and regression_case_failed, and tests/run_regression.tcl calls them instead of
    # keeping the private both-ends-anchored copy that false-redded every counted
    # suite for four filings (0420, 0492, 0629, 0689). tests/headless/full_audit.sh
    # accepts both banners in is_pass and classifies a self-skip FIRST.
    # NAMED BY PROC, NEVER BY LINE NUMBER -- the refs here used to say
    # "run_regression.tcl:115/:116" and were already pointing two lines off, which
    # is the same drift that let the defect survive.
    #
    #   * WHOLE LINE, never a substring, so the string inside a check's own
    #     message cannot forge a pass. A trailing "(N checks)" is tolerated
    #     because test_ihp_sg13g2_libmgr.tcl:195 and test_pdk_launcher.tcl:119
    #     print "OVERALL: ok (N checks)" -- a bare -x refuses those two.
    #   * EVERY failure spelling maps to FAIL, or a real failure stays exactly as
    #     unreadable as the NORESULT it replaces: "notok" (test_wire_split,
    #     test_crossview_paste, test_pin_type_edit), "OVERALL: FAIL"
    #     (test_add_pin_lib_symbol_view) and "OVERALL: N FAILED" (the two above).
    #   * EXIT 0 is required on the pass arm, as regression_case_failed does: a
    #     suite that prints the banner and then dies is not a pass -- it is a FAIL
    #     naming the exit code, not a "binary never reported" NORESULT.
    #
    # Custom-banner suites (test_nogui, test_readonly_guard, test_hi_descend,
    # test_cadence_descend_newwin_ro) print no OVERALL line at all, are NOT
    # reached by this, and still need full_audit.sh's bespoke cases.
    if [ -z "$result" ]; then
      if printf '%s\n' "$out" \
           | grep -qE '^OVERALL: ok([[:space:]]+\([^)]*\))?[[:space:]]*$'; then
        if [ "$ec" -eq 0 ]; then
          result="RESULT: ALL PASS (via OVERALL: ok sentinel)"
        else
          result="RESULT: FAILED (OVERALL: ok but exit $ec)"
        fi
      elif printf '%s\n' "$out" | grep -qE '^OVERALL: (notok|FAIL|[0-9]+ FAILED)'; then
        result="RESULT: FAILED (via OVERALL failure sentinel)"
      fi
    fi

    # A SELF-SKIP IS NOT A PASS. full_audit.sh's is_skip runs before its is_pass
    # for exactly this reason, and without it the sentinel arm above forges a
    # green: test_grid_toggle_sel_gc.tcl:34-36 prints "SKIP: no X connection" and
    # a bare "OVERALL: ok" with zero checks run, and the legacy banner
    # "RESULT: ALL PASS (0 checks, skipped: no X)" already scored a hollow PASS
    # here through the ^RESULT path. SKIP is neither pass nor fail; a nonzero exit
    # is never a skip.
    #
    # THE REGEXP IS LINE-ANCHORED, and must stay byte-identical to full_audit.sh's
    # is_skip (issue 0354 H1; asserted by test_audit_classifier.tcl so the two
    # copies cannot drift). Unanchored, "skipped: no X" matches inside a CHECK
    # NAME: test_save_reload_copy_selflog.tcl:139,205,280 name three checks
    # "keyboard ... (skipped: no X)", so the suite ran every check, passed and
    # exited 0 while this driver reported SKIP and full_audit reported PASS --
    # and since run_suites.sh exits 0 on skips, that read as a green run in which
    # four suites appeared never to have executed (merge 5,
    # doc/claude/suggestions/plan_merge5_fluid_into_open_pdk.md section 5.5).
    skipped=0
    if [ "$ec" -eq 0 ] && printf '%s\n' "$out" \
         | grep -qE '^(RESULT: SKIP|SKIP: no X connection|RESULT: ALL PASS \(0 checks, skipped: no X\))'; then
      skipped=1
    fi

    # the second attempt, once, for a suite that said it has no action log
    if [ "$skipped" = "1" ] && [ "$_relog" = "0" ] && [ "$_mode" != "logdir" ] \
       && printf '%s\n' "$out" | grep -E '^RESULT: SKIP \((no log|needs --logdir)' >/dev/null; then
      _relog=1
      case "$_mode" in nogui) _mode=nogui_logdir ;; *) _mode=logdir ;; esac
      continue
    fi
    break
    done

    if [ "$ec" -eq 124 ]; then
      printf 'TIMEOUT  | %-28s run %d/%d (after %ss)\n' "$name" "$i" "$_nruns" "$TIMEOUT"
      FAIL=$((FAIL + 1))
    elif [ "$skipped" = "1" ]; then
      # THE SUITE'S OWN REASON, not a fixed "no X" (issue 1919): a suite skips
      # itself for a missing display, a missing action log, a missing fixture
      # or a missing program, and the fixed wording sent readers looking for a
      # display fault in a suite that only wanted --logdir.
      _why=$(printf '%s\n' "$out" \
             | grep -E '^(RESULT: SKIP|SKIP: no X connection|RESULT: ALL PASS \(0 checks, skipped: no X\))' | head -1)
      printf 'SKIP     | %-28s run %d/%d (self-skipped — nothing ran: %s)\n' \
             "$name" "$i" "$_nruns" "$_why"
      SKIP=$((SKIP + 1))
    elif [ -z "$result" ]; then
      printf 'NORESULT | %-28s run %d/%d (exit %d — binary never reported)\n' \
             "$name" "$i" "$_nruns" "$ec"
      FAIL=$((FAIL + 1))
    elif printf '%s' "$result" | grep -q 'ALL PASS'; then
      printf 'PASS     | %-28s run %d/%d  %s\n' "$name" "$i" "$_nruns" "$result"
      PASS=$((PASS + 1))
    else
      printf 'FAIL     | %-28s run %d/%d  %s\n' "$name" "$i" "$_nruns" "$result"
      # ^FATAL too: a suite that dies through `bail` prints its verdict there and
      # never prints a FAIL: line, so the FAIL: grep alone would show nothing.
      printf '%s\n' "$out" | grep -E '^(FAIL|FATAL)' | sed 's/^/         | /'
      FAIL=$((FAIL + 1))
    fi
    # the verdict above is the SECOND attempt's when there was one: say so
    if [ "$_relog" = "1" ]; then
      echo "         | note: the suite skips itself without an action log; this is its run with --logdir"
    fi
    # EVERY `skip:` line the suite printed, under its verdict (DECISIONS D13.11).
    # A row that could not run says so with `skip: <row> -- <why>` (D10), and
    # without this the documented single-suite command swallowed it: a PASS with
    # 31 rows skipped read exactly like a PASS with none (test_vcd_read's A/RP).
    printf '%s\n' "$out" | grep -E '^skip:' | sed 's/^/         | /'
    # AND the corpus-provenance line, for the same reason (issue 1485). A suite
    # that lists its corpus through git falls back to the filesystem in a
    # checkout with no `.git` -- a ZIP download, a release tarball, a `git
    # archive` export -- and says so with `note: corpus-source -- ...`. Without
    # this line that statement never reached the one command this project
    # documents: MEASURED 2026-09-20, an export's `test_ase_core.log` was
    # byte-identical in shape to a clone's, the note nowhere in it, so a green
    # export run was indistinguishable from a green clone run.
    # It is NOT a bare `^note:`: `note:` is this repo's general diagnostic
    # prefix (test_ase_core alone prints 17 of them) and echoing all of it
    # would bury the verdict.
    printf '%s\n' "$out" | grep -E '^note: corpus-source' | sed 's/^/         | /'
  done
done

type gate_finish >/dev/null 2>&1 && gate_finish
suite_cwd_disarm      # the private $PWD directories, and every autosave in them

if [ "$STOPPED" = "1" ]; then
  echo "RESULT: STOPPED by the GUI-test control panel" \
       "(partial: $PASS pass $FAIL fail $SKIP skip)"
  exit 3
fi
# Skips are reported but do not fail the run, as in full_audit.sh:7. The
# "RESULT: n/m runs passed" prefix is unchanged so anything grepping it still
# reads; the skip count is appended only when there is one, and 0/0 with a skip
# count is a run in which nothing actually ran.
if [ "$SKIP" -eq 0 ]; then
  echo "RESULT: $PASS/$((PASS + FAIL)) runs passed"
else
  echo "RESULT: $PASS/$((PASS + FAIL)) runs passed ($SKIP skipped)"
fi
[ "$FAIL" -eq 0 ]
