# 2018 — Re-run Point from inside a block: a point that does not start says above the table that the window was left on the bench

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=5`

Item K of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`point-that-does-not-start-from-inside-a-block-says-nothing-of-the-bench` -> `show`: "The short
form of the way-home words stands in front of the reason above the table"; found where issues
1983 and 1985 meet). The receipt is `doc/claude/left_1915_batch/receipts/R9-K-fix.md`; probes and
logs are in `/home/analog/gbs15/R9/K/`.

## What a user did and saw

The road of issues 1957 and 1983: the bench edited and not saved, the schematic window one level
down in a block, the bench's autosave file not writable. `Re-run Point` pressed in Campaign
Results. The trip for the netlist ends on the bench, and while a point runs that is said over
the status bar and, in its short form, in front of the point's line above the table.

When the press runs no point there is no wait: the way-home words went up and came down within
the one press and were never drawn. Afterwards the line above the table and the line over the
status bar both said the reason alone, and the schematic window was on the bench with its edit
and its `*`: only the Command window said that the window had been left there. Measured on the
code before this change, on the suite's bench (the suite below, run on that code), for a point
whose folder cannot be written, for a re-run that raises before its simulator starts, and for
a re-run that the campaign's checks refuse after the netlist was written.

## What it does now

The short form of the way-home words stands **in front of the reason on the line above the
table**, where the button is:

`File > Save first (autosave file not writable): the schematic window is left on 'bench.sch', not back in 'x1'. ase: point shard-0001 of the campaign did not start: the run directory <run directory>/campaign/shard-0001 cannot be written: make it writable, or set another in Setup > Run Directory…`

The line over the status bar of the session window keeps the reason alone, under `Status: Error`
on red, and the Command window has the whole way-home sentence, as before.

- **At four ends of a press that ran no point**: a point that does not start (row B2: its
  folder read-only, with the point's files in it and empty), a re-run that raises before its
  simulator starts (row B1), a re-run the campaign's checks refuse after the netlist was
  written, such as no analysis enabled (row B3), and a netlist that cannot be written, the
  session's run directory being read-only (row B9: the trip was made before the write failed,
  so the window is on the bench; the line above the table reads `File > Save first (autosave
  file not writable): the schematic window is left on 'bench.sch', not back in 'x1'. ase: the
  run directory <run directory> cannot be written: make it writable, or set another in Setup >
  Run Directory…`).
- **It goes with the reason**: at a click on a point of the table, at the next repaint of the
  table, and, for a refusal of the campaign's checks, when its cause is cured (row B3b: the
  analysis enabled again, both lines are lifted). An entry that then works lifts the reason
  over the status bar to the word of before the press, not `Running` (row B1b).
- **The cure of the point followed right after** (its folder made writable, `Re-run Point`
  again from inside the block): the point runs; meanwhile the status reads `Running`, the
  way-home sentence stands over the status bar and its short form in front of the point's line;
  when the point has ended, `Ready` on green and none of these words (row B7).
- **The way out the words name first followed** (`File > Save` on the bench as the press left
  it, down into the block again, `Re-run Point`): the trip comes home into the block and the
  reason stands alone (row B8).
- **Nothing is added where the window was not left above**: pressed on the bench itself (row
  B4), or with the autosave file writable, when the trip comes home into the block (row B5).
- A second session window on the same run directory, its Campaign Results open, shows none of
  it: not above its table, not over its status bar; its status word is as it was (row B6).

**The line is in view when it is said.** The press brings the Campaign form above Campaign
Results where the two overlap, so that a live `Stop` is in reach while the point runs (issue
1965). A press that ran no point left the form there, over the line above the table (and at
the fourth end the form stood there from the point run before): in the
user's form (their start line, the bandgap bench, their window places, the Campaign form open)
the reason and these words were under the form at 1920x1080 and at 1366x768. At the three ends
above, Campaign Results is now put back above the form when the form is above it (row F1 reads
the stacking order and, by the windows' rectangles, that nothing lies over the line); the
keyboard stays where it is. **Its cost**: where the two windows overlap, the form's own line,
its `Stop` and its `Run Campaign` are then under Campaign Results, until the form is clicked. Driven in the user's form at both sizes after the change: the line
and the `Re-run Point` button are in view after the press. The label wraps.

## The cause

`ase::ui::campres_rerun` puts the way-home sentence up through `ase::ui::camp_left_above_said`,
whose short form lives in the record of the point's line and goes with that line when the
point's run is over. A press that ran no point reached that end within the same press, and the
reason was then written by `ase::ui::campres_refused` (and, for a point that did not start, by
`ase::ui::camp_nostart_show`). The press now keeps the short form it worked out
(`ase::ui::left_above_short`) and `ase::ui::campres_home_front` puts it in front of the reason
by the one way the line above the table is written and given back (`ase::ui::campres_say`,
`ase::ui::campres_unsay`). The line over the status bar, its record and the status word are not
touched. `ase::ui::campres_reason_front` puts Campaign Results back above the form. For the
fourth end `ase::netlist` keeps the sentence of a trip that ended above while the netlist was
not written (`::ase::left_above_failed`; the note the doors read stays what it was, the sentence
of a netlist that WAS written), and `ase::ui::campres_rerun` reads it where
`ase::ui::camp_netlist_text` raises; `ase::ui::camp_run` reads it the same way
(`ase::ui::left_above_failed_short`).

## Limits

- Above the table only, as the card says: the line over the status bar holds the reason alone.
- The way out named first is the editor's own short form of what ended the trip (`File > Save
  first (autosave file not writable)`); when the trip ended for another reason the words are
  `See the Command window`, as since issue 1983.
- The words say where the window is; they do not take it back down. The whole sentence, with
  the second way out (make the autosave file and its folder writable, then go down again), is
  in the Command window.
- **The same end at the other doors** (the netlist cannot be written, pressed from inside a
  block). `Run Campaign`: built, the short form stands in front of the reason in the Campaign
  form's note, where the button is, and the line over the status bar holds the reason alone
  (row B10). Netlist > `Recreate`: NOT built; the window is left on the bench, the line over
  the status bar says the reason alone and the Command window has the way-home sentence (Open
  5). Netlist and Run is refused before the trip (issue 1968), so the window stays in the
  block. Export for Optimizer says issue 1983's whole sentence over the status bar.
- **The words stand after the window was taken back down by hand.** Nothing tells the session
  window that the schematic window changed its sheet, so the line above the table keeps
  `the schematic window is left on 'bench.sch'` until a point is clicked or the table is
  painted anew, although it is no longer true then.
- **While a point runs, and after a point that ran, the Campaign form stays above Campaign
  Results** where the two overlap, as since issue 1965: with the user's window places the line
  above the table (the way-home words in front of the point's line, then the table's own line)
  is under the form then, until Campaign Results is clicked. Over the status bar of the session
  window the whole sentence stands meanwhile (partly under Campaign Results at 1920x1080, under
  both windows at 1366x768). Older; not changed here.
- The line over the status bar of the session window, with the reason, can lie under Campaign
  Results (the card `line-over-the-status-bar-behind-the-campaign-windows-at-1366x768` was left
  by the user).

## Open (the user's to decide)

1. **A re-run the campaign's checks refuse carries the words too** (no analysis enabled, no run
   directory): not named on the card, the same cause (the window changed its sheet under the
   press). The other way: only the two ends the card names.
2. **The words go at a click on a point or the next repaint**, with the reason; until then
   they stand, also after the window was taken back down by hand, when they are no longer
   true. The other way: they come down when the schematic window is no longer on the sheet
   they name (it needs the editor to tell the session window of a way down: not there today).
3. **Campaign Results comes back above the Campaign form after a press that ran no point**,
   also when the trip came home and the reason stands alone (the same covering), and also
   when the form had been brought in front by hand before the press. Its cost: the form's
   own line, `Stop` and `Run Campaign` lie under Campaign Results then, where the two overlap.
   Not on the card. The other way: leave the form in front, as after a point that ran.
4. **A look is owed.** Driven off screen in the user's form (their start line on a scratch copy
   of the workarea, a copy of their settings with the Tip of the day on, `Load State` >
   `ngspice_state1`, a real campaign of two points with ngspice) at 1920x1080 and 1366x768, and
   on the suite's bench. The user's own eyes on their own screen have not seen it.

5. **Netlist > `Recreate` at that end: where should the words stand?** That door has one line
   in view, the one over the status bar, and the card kept that line as the reason alone for
   `Re-run Point`. The choices: the short form in front of the reason there; or left as it is
   (the title of the schematic window shows the bench, the Command window has the sentence).

## Tests

`tests/headless/test_ase_rerun_point_bench_words_2018.tcl` (registered in `dcases`: the trip of the
netlist is made only with a display; without one it prints a `skip:` line). Rows R5 and R6 of
`tests/headless/test_ase_way_home_three_doors_1983.tcl` read the new line. The tip-of-the-day
question is `rerun-point-no-start-names-the-bench`.
