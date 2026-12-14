# 2188 — With the selected saved result out of reach, the plot button, Alt-Shift-P, a Direct Plot and a Plot Difference say what Ctrl-R says, and the title follows what is in view

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-12 fix=taken open=3`

Item K of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-10 with its recommendation
(`with-the-saved-result-out-of-reach-the-plot-button-and-a-direct-plot-read-the-last-run-without-a-word`,
option `say-there-too`: "The plot button, Alt-Shift-P and a Direct Plot say the same sentence";
first written down as Open 1 of issue 2139). Receipt:
`doc/claude/left_1915_batch/receipts/R12-K-fix.md`; probes and logs in `/home/analog/gbs15/R12/K/`.

## What a user did and saw

A result was saved as `tranres` (Results > `Save…`) and selected in Results > `Select…`; the
ASE-L window's title read `… — tranres …`. The saved result's folder was then moved away in a
terminal. Since issue 2139 Ctrl-R in the Waveforms window says that the selected result is gone
and what it read instead, and the title stops naming `tranres`. The other doors that make the
viewer read did not: the plot button (`~`) of the ASE-L window, a Direct Plot, a Plot Difference
and Alt-Shift-P in the Waveforms window read the last run, said nothing about the selected
result, and the title bar and the status bar went on naming `tranres` over the last run's curves
until the next Ctrl-R.

Measured on the code before this change with suite `test_plot_selected_gone_2188` (rows P2188-1
to P2188-4 red there, one per door: nothing said, both bars naming `tranres`, the last run read).

## What it does now

1. **Each of those doors says the line Ctrl-R says**, word for word, once the viewer has read
   something else than the selected result:

       wviewer: the selected result 'tranres' is gone: tranres is no longer in /…/saved/rw/tbrw; the last run was read instead: tbrw_ase.raw (tran)

   The folder is written whole. For a folder that is there and cannot be read the words are issue
   2139's too (`… cannot be read, so the selected result 'tranres' was not read: check that
   folder's rights, then press Ctrl-R again; the last run was read instead: …`); its cure was
   followed: the rights given back, Ctrl-R reads the saved result (row `P2188-8`).
2. **The title follows what is in view**: from that read on, the title bar and the status bar of
   the ASE-L window do not name `tranres`, as after Ctrl-R.
3. **The selection stays.** The folder put back, the same door pressed again: the saved result is
   read, nothing is said about a result that is gone, and both bars name it again, with no step
   by hand.
4. **Said at every press that read something else**, as at Ctrl-R; never where nothing was read.
   With no last run to read either, the plot button, a Direct Plot and Alt-Shift-P read nothing,
   say nothing of this, and leave the title and the selection as they were (row `P2188-6`).
5. **Alt-Shift-P reads only when the result in view is not on screen yet**: pressed with the last
   run already drawn (after a door that said the line), it reads nothing and says nothing more.
6. **After a run the title names what is in view** (the ruling R3 on the second reading; older,
   on this issue's road). A run that ended while the selected saved result's folder was out of
   reach left the ASE-L title bar naming the saved result over the new run's curves (the status
   bar was right), and Ctrl-R, the plot button and Results > `Select...` did not take the name
   off. Now the run's end takes it off the title bar and the status bar alike. The pick goes
   back to the last run as at every run, and nothing new is said: no line about a result that
   is gone at this door (the built choice of issue 2139), the line of every run that the last
   run is in view. With the folder standing: as before. Rows `P2188-9` (the folder above moved,
   the result's own folder moved, the folder without rights; red before, title `1`, status bar
   `0`). Cause: every launch door ends in `ase::result_view_reset` (`src/ase.tcl`), which
   repainted only when the DISK said a saved result was in view; with the folder gone the disk
   names nothing. It now asks also what the window last painted (the record
   `ase::ui::result_view_changed` keeps and `ase::ui::result_view_sync` reads).

The doors: `ase::ui::plot_outputs` (the plot button), `ase::ui::dp_finish` (a Direct Plot),
`ase::ui::pd_finish` (a Plot Difference) and `wviewer::overlay_latest` (Alt-Shift-P, File >
`Overlay Latest`). Each asks `ase::ui::reload_sel_gone` before its read, as `wviewer::reload`
does, and calls `ase::ui::sel_away_say` once the viewer has read: the line (the words of
`ase::ui::lbl_reload_sel_away`) and the mark that keeps the name out of the title
(`ase::ui::viewaway_note`). Where the lines are read: the Command window (`xschem CIW`).

Issue 2139's Open 1 is answered here.

## Limits

- **The plot button with a file picked by path that is gone** says its own line, as before (issue
  1780: `ase: other.raw, picked in Results > Select, is no longer there; the last run is plotted.
  Pick a result again in Results > Select.`), and not a second one of this issue beside it.
- **A finished run's plot and a tab that comes to the front** read the result in view without
  this line, as before (the choice of issue 2139 at those doors). The title is right after a
  run (point 6 above).
- **After a run that FAILS the title names no saved result while its curves are still in
  view** (older; the closing reader's `q7.tcl`: `ase::ui::run_finished` with exit code 1, the
  folder standing: the title loses `tranres`, the viewer still holds the saved result's file,
  and the plot button afterwards reads the last run). With the folder moved away the title
  used to go on naming it (true there, by accident); since point 6 it reads as with the folder
  standing. Open 6. (Since issue 2277 the bars name the saved result again after the failed
  run, the folder standing.)
- **With the saved result's own FILE gone, a link to nowhere, or unreadable (the folder
  standing)** the doors do not say this sentence: nothing is read, the curves and both bars stay
  the saved result's, and each door says another line of its own, two of them untrue while a
  last run and a selection exist (`ase: no results; run a simulation first`, `... run again
  ...`). Older, the same before and after (the second reader's `p6.tcl`, `p7.tcl`); the question
  `ase::ui::reload_sel_gone` answers for a FOLDER gone or unreadable only. Open 5. (Since
  issue 2277 it answers for the file too, and the four doors read the last run and say the
  sentence with the file's name.)
- **Ctrl-click on the plot button** fills the Values and plots nothing: nothing is read, nothing
  is said of this. (Since the last pass of issue 2277 the click fills nothing while both bars
  still name the result that is out of reach, and the last run's figures once a door has read the
  last run in its place.)
- **Without a display** there is no viewer to read, so nothing is read in the selection's place
  and nothing is said; the doors raise nothing (row `P2188-A`).
- **The line is in the Command window, as Ctrl-R's is**; the status bars carry no short form of
  it (Open 4). The title and the status bar lose the result's name at the same moment.
- **The sentence for a folder that cannot be read names Ctrl-R as its cure at every door** (the
  same sentence); the door pressed again reads the saved result as well.
- The Outputs pane is filled by the plot button as it always was, from the result the session
  has in view (the last run while the saved result is out of reach). Nothing of that is changed.
  (Since the repair pass of issue 2277 the Value column follows what the bars name at every
  door: a press that reads nothing fills nothing and says in one line that the selected result
  was not read, with or without a display; with the folder back, the door that reads the saved
  result again puts its figures back; and Results > `Select…` says in its line that the
  selected result was not read while the last run is in view in its place.)
- A second ASE-L session window on the same bench keeps its own title until its own read, as in
  issue 2139.
- **The line is said at every press that reads**, not once: a Direct Plot and a Plot Difference
  read at every press, so each press says it while the folder is away (seen in the rehearsal).
  Nothing folds the repeats.
- The line is not in the session log; a replay reads what the disk holds then.
- **The join of the twelfth round at the ASE-L window** (receipt `doc/claude/left_1915_batch/receipts/R12-JOIN-JA.md`, suite `tests/headless/test_ase_join_run_bars_forms_2188.tcl`,
  rows `JA-T`): by the window's own buttons, behind a stand-in simulator. `Run Campaign` takes
  the view back to the last run at its launch, as Simulation > `Netlist and Run` does: with the
  folder of the selected saved result moved away, both bars stop naming it and the Measurements
  rows read the last run (before point 6 the Measurements rows went on reading the saved
  result's figure under bars that named none: the control rows `JA-T5`). `Re-run Point` is not
  such a launch: the selection stays, and with the folder standing both bars go on naming the
  saved result. With the folder moved away the status bar loses the name at that press and the
  title bar keeps it until the next door that repaints it, and the Measurements rows keep the
  saved result's figures (older; `ase::ui::campres_rerun` does not call
  `ase::result_view_reset`): measured, NOT built, an open card of the join's receipt, because
  the rule of what the title follows is the user's (issue 2139); rows `JA-T4` pin it as it
  stands. After a run that fails both bars are without the name in both folder states (row
  `JA-T6`, as it stands; Open 6 is as written).
  The sentence of these doors and a sentence over the status bar are two things: the bars lose
  the name while a refusal's line and its `Status: Error` stay (row `JA-S3`).
  Since issue 2277 row `JA-T6` says why it still holds: its scene has no Waveforms window, and
  the bars name the saved result again after a failed run only while the viewer holds its curves.

## Open

1. **CONFIRM: a Plot Difference says it too.** The card names the plot button, Alt-Shift-P and a
   Direct Plot; a Plot Difference reads the result the same way (the same cause, one more door).
   The other way: the three doors alone.
2. **CONFIRM: a Direct Plot, a Plot Difference and Alt-Shift-P say the line for a FILE PICKED BY
   PATH that is gone too**, by the file's name, as Ctrl-R does since issue 2139 (one question,
   `ase::ui::reload_sel_gone`, answers every door). The plot button keeps its own line for that
   state. The other way: only a saved result is said at these doors.
3. **CONFIRM: the line begins `wviewer:` at every door**, the plot button and the two plots sent
   from the schematic included: it is Ctrl-R's sentence word for word, and it is the viewer that
   read. The other way: `ase:` at the ASE-L doors.
4. **OPEN, not built: a short form where the designer looks.** The plot button is pressed in the
   ASE-L window and the line is said in the Command window, which the other windows can cover; the
   title and the status bar lose the name, and nothing else in view says why. The card asks for
   the sentence Ctrl-R says, which is in the Command window alone, so that is what is built. The
   other way: a short form over the session's status bar and on the Waveforms window's status row
   as well (`… see the Command window`), the way a plot that is not made is said since issue
   2147, at these doors and at Ctrl-R alike. Recommendation `build`, second batch (the ruling R4).
   BUILT in issue 2236: `Selected result not read; see the Command window` in both places.
5. **OPEN, not built (recommendation `build`, second batch): the same sentence where the saved
   result's own FILE is out of reach** (gone, a link to nowhere, unreadable; the folder
   standing). Today four doors say four other sentences and read nothing (the table of the
   second reading's F6: Ctrl-R `nothing to reload: ... is no longer in ...`, the plot button
   `ase: no results; run a simulation first`, a Direct Plot `ase: no simulation results yet ...`,
   Alt-Shift-P `nothing to overlay: no result file is attached to this window`, a Plot
   Difference `... the session's results file is gone; run again ...`). Options: (a) as it is;
   (b) `ase::ui::reload_sel_gone` answers for the file too, and each door reads the last run and
   says Ctrl-R's sentence with the file's name. Recommended: (b).
   BUILT in issue 2277, at Ctrl-R, the plot button, a Direct Plot and Alt-Shift-P; a Plot
   Difference is as it was (Open 1 there).
6. **OPEN, not built (recommendation `build`, second batch): after a run that FAILS the title
   names what is in view.** Measured by the closing reader (`/home/analog/gbs15/R12/Kv/c1/q7.tcl`):
   a run that ends with exit code 1 while a saved result is selected and drawn takes the
   result's name off the title bar and the status bar, and the saved result's curves stay in
   the viewer (the failed run left nothing to read) until the next door reads the last run.
   Older, in both folder states. Options: (a) as it is; (b) the title and the status bar go on
   naming the saved result while its curves are what the viewer holds, and lose the name at
   the read that replaces them. Recommended: (b).
   BUILT in issue 2277 for a run that fails with the saved result's folder standing and its
   file in reach at the launch: the launch takes the name off as before, the failed run's end
   puts it back. With the folder moved away, as before.

