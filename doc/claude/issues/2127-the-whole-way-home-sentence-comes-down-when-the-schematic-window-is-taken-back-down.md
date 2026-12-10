# 2127 — The whole way-home sentence over the status bar comes down when the schematic window is no longer on the sheet it names

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item J of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`whole-way-home-sentence-over-the-status-bar-outlives-a-way-down`, option `down`; issue 2090,
Limits). Receipt: `doc/claude/left_1915_batch/receipts/R11-J-fix.md`; probes and logs in
`/home/analog/gbs15/R11/J/`. Suite:
`tests/headless/test_ase_way_home_sentence_comes_down_2127.tcl`.

## What a designer did and saw

Simulation > Netlist > `Recreate` pressed in the ASE-L window while the schematic window is
inside a block, the bench above edited and its autosave file read-only. The netlist is
written, the schematic window is left on the bench, and over the session window's status bar
stands, beside the status word of before:

`ase: this window is left on 'bench.sch', above the sheet you were on: it was not taken back down into 'x1'. 'bench.sch' has unsaved edits and its autosave file cannot be written (<the file>): File > Save first, or make that file and its folder writable, then go down again. The way back up would lose the edits. The sheet is as it was. The netlist was written, of the sheet as it is on screen.`

The designer makes the file writable and takes the window back down into the block by hand.
The sentence still stood over the status bar, although the window was in `x1` again, until
the next change of the status. Issue 2090 took the SHORT words (`the schematic window is left
on 'bench.sch', not back in 'x1'.`) down at that moment; this whole sentence, of issues 1957
and 1983, has a record of its own and was left (issue 2090, Limits). Measured on the code
before this change: row J2127-D1 reads the sentence after the way down.

## What it does now

The sentence comes down when the schematic window it names is no longer on the sheet it
names, by the rule of issue 2090.

- **At every door by which the window leaves that sheet**: the way down into the block (row
  J2127-D1), another sheet loaded into the window (row J2127-D9); the way into a symbol, the
  way up and the close of the window pass the same place in the editor (issue 2090's rows
  drive them for the short words).
- **The status word and its colour are as they were**, and the line that stood before is
  asked again: in the card's own road the notice that the netlist was written without its
  device OP save cards stands again where the sentence stood (it is true until the next
  netlist).
- **Said beside a run that goes on** (Netlist and Run, Run Campaign and Re-run Point say the
  same sentence over `Running`): it comes down the same way and the word stays `Running`
  (row J2127-D6). The end of the run takes the line down in any case, as before.
- **It stays while the window is on that sheet**: a way down that is refused (row J2127-D2), a
  way down in another schematic window, a switch to another window and back (row J2127-D3),
  a netlist made from the bench, whose walk through the block writes no title (row
  J2127-D10).
- **The status word after the lift is the present one** (repair pass 1). The run of an
  earlier `Netlist and Run` from inside the block had said the same sentence beside
  `Running`, and the record of that (issue 1940's `statwas`) outlived the run; when Recreate
  then said the sentence again and the window was taken back down, the lift read that record
  and wrote `Status: Running` with no run going. A record noted beside a run is now dropped
  at that run's end (`ase::ui::run_finished`), so the lift is the door's and gives
  `Status: Ready` (row J2127-D11). Which ends drop the record: the end of a single run
  (`Netlist and Run`, `Run`) drops it there. The ends of a campaign and of a point run
  again do NOT pass that proc; for those the record of this very sentence is dropped where
  the door says the sentence again (`ase::ui::left_above_said`), when it noted `Running`
  and no run, campaign or point of the session is under way (`ase::ui::status_resting`):
  rows J2127-D13 (`Run Campaign` from inside the block) and J2127-D14 (`Re-run Point`).
  While one goes nothing is dropped, so a refusal said meanwhile gets its word back. The older road to the same word, an entry of the session window that
  works after such a start, is cured by the same lines: the entry touches nothing that is
  not its own, the sentence stays and the word reads `Ready` (row J2127-D12).
- **Under another sentence**: when another entry's sentence stands over it at that moment,
  that sentence is left, and the way-home sentence does not come back when it is lifted (row
  J2127-D5).
- **A second session window**: the sentence comes down in the window that says it; a window
  that reads none is untouched (row J2127-D7). A session window that is minimized at that
  moment stays minimized and reads no such sentence when it is shown again (row J2127-D8).
- **Pressed again**, the sentence goes up again and comes down again (row J2127-D4).

## The cause, and what was added

Nothing marked the whole sentence. `ase::ui::left_above_said`, the one proc that puts it over
the status bar (Netlist > `Recreate`, Netlist and Run, Export for Optimizer, Run Campaign,
Re-run Point), now marks it as issue 2090 marks its words (`ase::ui::home_mark`, place
`whole`: the schematic window by its number and its sheet by the file's name).
`ase::ui::home_words_down`, which the editor calls where it writes a window's title, lifts a
marked sentence whose window is on another sheet or gone: by `ase::ui::status_back` when it
was said beside a run, else by `ase::ui::door_back`, the lifts those entries have. Where the
sentence stands noted under another one, the records that would give it back lose it.

## Limits

- **The same sentence in the Campaign form's note** (Run Campaign writes it there too) and
  the short form in front of the line above the table of Campaign Results while a point runs
  are not this line and are not taken down: they go when the campaign or the point ends, as
  before (issue 2090, Limits).
- **A way down while a point of a campaign runs** is refused by the editor (issue 2103), so
  the window stays on the bench and the sentence stands until the point has ended.
- A walk of a script that goes down with a title and comes back up takes the sentence down
  although the window is on the bench again at its end (the Command window keeps the
  sentence), as for the short words.
- The window's sheet saved under another name counts as another sheet.
- The sentence is asked for only while it still reads what was put there.

## Open (the user's to decide)

1. **The Campaign form's note** keeps the whole sentence after the window went back down
   (Limits, first point). The other way: it comes down there too.
2. **A look is owed**: driven off screen on a scratch bench; the user's own eyes on their own
   screen have not seen it.
