# 1983 — Run Campaign, Re-run Point and Export for Optimizer say the way-home sentence over the status bar

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-07 fix=taken open=3`

Item W of the eighth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user late on 2026-12-07
(`way-home-sentence-at-campaign-rerun-and-export`, option `bar`; issue 1957, Limits). The
receipt is `doc/claude/left_1915_batch/receipts/R8-W-fix.md`; probes and logs are in
`/home/analog/gbs15/R8/W/`. Read by a second reader (`/home/analog/gbs15/driver/verify8_W.md`),
who pressed the three entries in the user's form with a real campaign, and repaired in a second
pass the same night (the receipt's `## Pass 2`).

## What a user did and saw

The road of issue 1957: the bench edited and not saved, the window one level down in a block,
the bench's autosave file read-only. `Run Campaign`, `Re-run Point` or Export for Optimizer
pressed from there. Measured on the code before this change (the three entries had only been
read until now): each goes on. The netlist is written, of the edited bench; the campaign's
points, the point run again and the export are handed that netlist; the window is left on the
bench with the edit and its `*`. The sentence that says where the window is and what to do
was in the Command window alone; the session window showed nothing of it.

## What it does now

The same sentence stands over the session window's status bar too:

- `Run Campaign`: over the status bar while the points run, the status word left at
  `Running`, and in the Campaign form's note; the campaign's end writes its word and takes
  the line down.
- `Re-run Point`: over the status bar while the point runs, and its short form (the way out
  first) on the line above the table of Campaign Results, where the button is, in front of the
  line that says the point is run again: `File > Save first (autosave file not writable): the
  schematic window is left on 'bench.sch', not back in 'x1'. Point 1 of 2 is being run again;
  to stop it pick ...`. Both go when the point ends, is stopped or does not start. (Since
  issue 2018 a press that runs no point keeps the short form above the table, in front of
  the reason.)
- Export for Optimizer: over the status bar after the export, the status word as it was found.

The sentence, as the product says it: `ase: this window is left on 'bench.sch', above the sheet
you were on: it was not taken back down into 'x1'. 'bench.sch' has unsaved edits and its
autosave file cannot be written (<path>/bench~.sch): File > Save first, or make that file and
its folder writable, then go down again. The way back up would lose the edits. The sheet is as
it was. The netlist was written, of the sheet as it is on screen.`

With the autosave file writable the trip comes home into the block and nothing is said, as
before.

## The cause

The three entries take their netlist through `ase::netlist`, which leaves the sentence for its
caller (`::ase::left_above_note`); only `Netlist > Recreate` and `Netlist and Run` put it up
(`ase::ui::left_above_said`). `ase::ui::camp_run` and `ase::ui::campres_rerun` now call
`ase::ui::camp_left_above_said`, and `ase::ui::optexport` calls `ase::ui::left_above_said`:
the one way of issue 1957, nothing new. At `Re-run Point` the short form
(`ase::ui::left_above_short`) is put in front of issue 1965's line in that line's own record,
after `ase::ui::camp_rerun_mark` has written it, so it stands through a repaint and goes with it.

## Limits

- Pressed on the suite's bench (`tests/headless/test_ase_way_home_three_doors_1983.tcl`, at
  1920x1080 and 1366x768), with the simulator's work stood in for, and in the user's form
  (their start line, their bench, a real campaign of two points and a real table) at both
  sizes. At 1366x768 with the user's window places the session window lies under the Campaign
  form and Campaign Results while a point is run again: the line to read there is the one
  above the table.
- `Re-run Point` stopped by hand, and a point that does not start, were read in the code (both
  pass the same step that takes the line down) and not pressed.
- A second session window on the same bench, and a campaign under way in another session,
  were not tried.

## Open (the user's to decide)

1. **The line goes when the campaign or the point ends** (as at `Netlist and Run`); the
   Command window keeps the sentence. The other choice: it stands until the window is taken
   back down by hand.
2. **An export that fails after its netlist was written** says its failure over the status
   bar; the way-home sentence is then in the Command window only.
3. **The words of the short form above the table**: the editor's own short way out, then where
   the window is. The other choice: the whole sentence there (the window then grows).
