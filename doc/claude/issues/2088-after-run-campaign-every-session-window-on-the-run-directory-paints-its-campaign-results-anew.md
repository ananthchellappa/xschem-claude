# 2088 — After `Run Campaign`, every session window on that run directory paints its Campaign Results anew

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=1`

Item W of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`campaign-results-of-another-session-window-is-not-painted-anew-after-run-campaign` ->
`paint`: "After `Run Campaign` every session window on that run directory paints its Campaign
Results anew, as after `Re-run Point`"; met at the second reading of item K of the ninth round).
The receipt is `doc/claude/left_1915_batch/receipts/R10-W-fix.md`; probes and logs are in
`/home/analog/gbs15/R10/W/`.

## What a user did and saw

Two ASE-L session windows stand on the same run directory (two saved states of one bench),
each with its Campaign Results open. `Run Campaign` is pressed in one of them. The Campaign
Results of the other window was not painted anew: it went on showing the rows and the count
of the campaign before (`... 2 of 2 points ran, 0 failed.`) over a file that by then held a
point that had not started. After a `Re-run Point` in the first window the other was painted
anew (issue 1985), so the two doors differed.

## What it does now

When the campaign has ended (done, stopped, or ended by a failure), the Campaign Results of
every other session window whose run directory is the same folder is painted from the table's
file, by the call `Re-run Point` uses (`ase::ui::campres_others_repaint`):

- its rows are the rows of `<run directory>/campaign/index.tsv` as the file is on disk, and
  its line above the table counts them (`... 1 of 2 points ran, 1 failed.`), while the pressing
  window's own line says why the point did not start (row W2088-P1; the suite reads the file
  itself, not through the product);
- a session window on **another** run directory keeps its own table and line, and its file is
  not touched (row W2088-P2);
- a Campaign Results window that is **minimized** is painted and stays minimized; no window of
  the other sessions is raised or restacked (row W2088-P3);
- a Campaign Results window that was **closed** before the campaign is not opened by it (row
  W2088-P4), and a session window closed while the campaign runs is not there afterwards (row
  W2088-P5).

- the row that was selected in the other window's table is still selected (row W2088-P6);
- **in place**: nothing is raised, nothing is given the keyboard, nothing is taken out of its
  minimized state or moved onto the pressing window's form. That holds also for a Campaign
  Results of another session that shows **no table yet** (`No campaign has run in this bench's
  run directory yet.`, opened before any campaign ran there): the table is built into the
  window that is there. It is the same window afterwards, stands where it stood and has grown
  there, keeps its place in the stacking order and leaves the keyboard where it was (row
  W2088-P8); minimized it stays minimized and shows the table when it is brought back (row
  W2088-P7). Its own doors work as in a window opened the usual way: a row clicked is the
  selected row, a second campaign paints it again, `Close` closes it (row W2088-P10). The
  same at `Re-run Point`, which uses the same call (row W2088-P9), and for the pressing
  window's own Campaign Results (row W2088-P11): until this issue such a window was made
  anew, came to the front and took the keyboard.

Nothing else of the other session window changes: not its status word, not the line over its
status bar, not its Campaign form.

## The cause

`ase::ui::camp_run` painted its own Campaign Results through every point
(`ase::ui::campres_follow`) and no other window's. The run directory is now noted before the
campaign (the session can be closed by its end) and `ase::ui::campres_others_repaint` is
called once when the campaign has ended. For a window that shows no table yet
`ase::ui::campres_refresh` asks `ase::ui::campaign_results` to build the table into the
window that is there (its new argument `inplace`: what the window holds is taken out, no new
toplevel is made); before, that proc always made the toplevel anew.

## Limits

- A Campaign Results that gets its table where it stands grows there; one that would then
  reach past the screen's edge is moved back in, no further than it must, by the rule of
  every Campaign Results that grows (issue 1932).

- **At the campaign's end, not through its points**: while the campaign runs, the other
  window's table is the one of before; the pressing window follows the run as since issue 1932.
- Session windows of **this** xschem only: another xschem on the same run directory is not
  told (its table is painted at its own next repaint).
- The other window's Campaign form keeps the line of its own last campaign.
- A campaign started by a script through `ase::campaign_run`, with no Campaign form, paints no
  window.

## Open (the user's to decide)

1. **A look is owed**: driven off screen in the user's form; the user's own eyes on their own
   screen have not seen it.

## Tests

`tests/headless/test_ase_campres_other_window_after_campaign_2088.tcl` (registered in
`dcases`: the windows need a display; without one it prints a `skip:` line, and so does row
W2088-P3 with no window manager live). The tip-of-the-day
question is `campaign-paints-other-windows`. Rows of the join with items K and R of the same
round: W2088-P12 (while a run of the session is under way, `Run Campaign` and `Re-run Point`
refuse in their first arms with issue 2068's raise of the Command window; no window is
repainted or raised behind them and the table's file is byte for byte what it was), and rows
D2 to D4 of `tests/headless/test_ase_campaign_meas_meaning_2056.tcl` (what the other window's
table reads under a measurement whose definition changed: `-`, as the file does).
An older row was turned by this issue, after the round's first full regression found it
still reading the rule of before: R8 of `tests/headless/test_ase_run_campaign_checks_1932.tcl`
(two sessions of one bench on one run directory; it read that the other session's window was
left as it was, and reads now that each session's campaign shows in both windows).
