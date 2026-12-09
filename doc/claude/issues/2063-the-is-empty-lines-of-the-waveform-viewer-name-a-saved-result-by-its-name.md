# 2063 — The `is empty` lines of the Waveform Viewer name a saved result by its name, as the reload's own line does

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=0`

Item P of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`is-empty-lines-name-a-saved-result-by-its-file-which-is-named-as-the-last-runs`, option
`name`; finding F5 of the fourth agent of the ninth round's rehearsal). Receipt:
`doc/claude/left_1915_batch/receipts/R10-P-fix.md`; probes and logs in `/home/analog/gbs15/R10/P/`.

## What a user did and saw

An AC plot with an expression row (`db(vf(out))`). Results > `Select…`, the row of a saved
transient (`tranres`), `Select`, `Close`, and Ctrl-R on the waveforms. The Command window said
two things about one result under two names:

    wviewer: trace 'db(vf(out))' is empty: it was computed on the AC analysis and the viewer now shows the transient analysis of test_ac_ase.raw; it draws again when the viewer shows the AC analysis
    wviewer: reloaded tranres (tran) (2 traces kept on an earlier run show it again)

`test_ac_ase.raw` is the file inside the saved result, and it is the name of the last run's file
too: the first line read as if the last run were in view. Measured again on the code before this
change (suite `test_wave_is_empty_names_saved_2063`, rows P2063-1 and P2063-2, on the Tcl of
before): the same.

## What it does now

Every `is empty` line that names the result names it by the rule of the reload's line: a result
saved in ASE-L by the name it was saved under; any other results file by its file name.

    wviewer: trace 'db(vf(lp))' is empty: it was computed on the AC analysis and the viewer now shows the transient analysis of tranres; it draws again when the viewer shows the AC analysis
    wviewer: reloaded tranres (tran) (1 trace kept on an earlier run shows it again)

and with the last run's own transient selected instead:

    wviewer: trace 'db(vf(lp))' is empty: it was computed on the AC analysis and the viewer now shows the transient analysis of tbrw_ase.raw; it draws again when the viewer shows the AC analysis

(quoted from the suite's fixture, whose session file is `tbrw_ase.raw`.) The five sentences that
name the result are changed alike (`missing`, `analysis`, `unknown`, `ambiguous`, `failed`: "the
results the viewer now shows (the transient analysis of tranres)"); the sixth (`trace`) names no
result. The cure the line names was followed right after (Results > `Select…` of the last run's
AC row, Ctrl-R): the row draws again and no line is said.

The name is worked out by `wviewer::result_name` (the rule `wviewer::db_label` has for a saved
result, without the analysis in parentheses) and used by `wviewer::expr_lost_msg`.

**Where the lines are read.** In the Command window (`xschem CIW`). At 1366x768 it lies under the
main window and the ASE-L window: Alt+F5 with the pointer over the main window brings it to the
front.

## Limits

- Not measured, as on the card: what the Waveforms window's title and the Signal Browser call a
  saved result; a saved result of another bench; a campaign's point.
- A saved result whose folder has lost its record (`meta`) is named by its file, as a file that is
  not a saved result.
- A line is said once per waveform while its cause stays the same (as before): the second Ctrl-R
  on the same result says the reload's line alone.

## Open (the user's to decide)

Nothing.
