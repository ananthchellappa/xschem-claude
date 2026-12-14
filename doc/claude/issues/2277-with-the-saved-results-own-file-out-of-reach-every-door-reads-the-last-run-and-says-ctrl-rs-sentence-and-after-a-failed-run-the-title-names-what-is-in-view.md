# 2277 — With the saved result's own file out of reach every door reads the last run and says Ctrl-R's sentence, and after a run that fails the title names what is in view

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-14 fix=taken open=6`

Item K of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card
of the batch's decision page
(`older-where-the-saved-results-own-file-is-out-of-reach-four-doors-say-four-other-sentences-after-a-run-that-fails-the`,
option `build`: "Each door reads the last run and says Ctrl-R's sentence with the file's name; the
title goes on naming the saved result while its curves are what the viewer holds"), answered by its
recommendation under the user's words of 2026-12-10 ("just go with your recommendation for all").
First written down as Open 5 and Open 6 of issue 2188. Receipt:
`doc/claude/left_1915_batch/receipts/R14-K-fix.md`; probes and logs in `/home/analog/gbs15/R14/K/`.

## What a user did and saw

1. A result was saved as `tranres` (Results > `Save…`), selected in Results > `Select…` and drawn.
   In a terminal its results file was then deleted, replaced by a link that leads to no file, or
   left without read rights; its folder stayed. With the FOLDER gone every door has read the last
   run and said one sentence since issues 2139 and 2188. With the file alone out of reach four
   doors said four other sentences and read nothing:

       wviewer: nothing to reload: tbrw_ase.raw is no longer in /…/saved/rw/tbrw/tranres; the viewer shows what it showed
       ase: no results; run a simulation first
       ase: no simulation results yet — run first (queued traces are recorded and resolve after the run)
       wviewer: nothing to overlay: no result file is attached to this window

   (Ctrl-R, the plot button, a Direct Plot, Alt-Shift-P), two of them untrue while a last run
   exists. With the file without rights a Direct Plot said nothing at all, and Alt-Shift-P said
   that every waveform already showed the result in view.
2. A saved result was selected and drawn, and the next run failed. A launch takes the view back to
   the last run, so the title bar and the status bar stopped naming `tranres`; the failed run left
   nothing to read, so the saved result's curves stayed in the Waveforms window under two bars
   that named no saved result.

3. (The second reading of the first cut, 2026-12-14.) With the file gone the plot button read the
   last run and filled the Outputs pane's Value column from it; after the cure (the file back,
   Ctrl-R) the title named the saved result again over the last run's figures, and where the last
   run held nothing to plot (it failed, or was the operating point alone) the same happened at one
   press. Ctrl-R, Alt-Shift-P and a Direct Plot left the saved result's figures beside the last
   run's curves. Results > `Select…` then read `Using tbrw_ase.raw.` beside the marked result. A
   result selected AFTER its file went was answered by none of the doors. A Plot Difference and a
   run that Simulation > `Stop` ended were left as they were.

Measured on the code before this change with suite `test_sel_file_away_2277` (on 2026-12-13, 39 of
its 65 rows red on the display arm, 8 of 9 without a display). The repair pass (2026-12-14), on
the copy as it stood before that pass: 30 of the suite's 110 rows red on the display arm, 2 of 10
without a display. The last pass, on the copy as it stood before it: its four
new rows red of 114 (Ctrl-click on the plot button, for the file and for the folder).

## What it does now

1. **Each of the five doors reads the last run and says Ctrl-R's sentence with the file's name**
   (Ctrl-R, the plot button, a Direct Plot, a Plot Difference, Alt-Shift-P; the Plot Difference
   since the repair pass):

       wviewer: the selected result 'tranres' is gone: tbrw_ase.raw is no longer in /…/saved/rw/tbrw/tranres; the last run was read instead: tbrw_ase.raw (tran)

   For a link that leads to no file, and for a file without read rights, the words say that:

       wviewer: the selected result 'tranres' is gone: tbrw_ase.raw in /…/saved/rw/tbrw/tranres is a link to a file that is not there; the last run was read instead: tbrw_ase.raw (tran)
       wviewer: the file tbrw_ase.raw in /…/saved/rw/tbrw/tranres cannot be read, so the selected result 'tranres' was not read: check that file's rights, then press Ctrl-R again; the last run was read instead: tbrw_ase.raw (tran)

   The cure of the last one was followed: the rights given back, Ctrl-R reads the saved result
   under its name (row `K2277-5`).
2. **The rest is as with the folder gone** (issues 2188 and 2236): the title bar and the status bar
   stop naming the saved result, the short form `Selected result not read; see the Command window`
   stands over the session's status bar and on the Waveforms window's status row, and the selection
   stays. With the file back, the same door pressed again reads the saved result, says nothing of a
   result out of reach, and both bars name it again.
3. **The Value column and the Select form follow what the bars name** (band `K2277-V`). While both bars name a saved result the Outputs pane's Value column
   holds that result's figures; while they name none because a door read the last run in its place
   it holds the last run's. For the result's FILE out of reach and for its FOLDER (the older case
   of issues 2139 and 2188, repaired with it):
   - whichever door read the last run (Ctrl-R, the plot button, a Direct Plot, a Plot Difference,
     Alt-Shift-P), the column holds the last run's figures, and it goes on holding them while
     both bars name no result, whoever fills it, also once the file or the folder is back (the last pass): the name and the result's figures come back together, with the read;
   - with the file or the folder back, the door that reads the saved result again (Ctrl-R, the
     plot button) puts the name back on both bars and that result's figures back in the column;
   - a press of the plot button that reads nothing (the last run failed, or holds the operating
     point alone) fills nothing: the column is as it was under the name that stays, and one line
     says, after the last run's own sentence:

         ase: the selected result 'tranres' is gone: tbrw_ase.raw is no longer in /…/saved/rw/tbrw/tranres; nothing was read in its place, the Waveform Viewer shows what it showed

     (a Direct Plot says it too, after its own sentence: where the last run is the operating
     point alone, where it failed, and where there is none);
   - Results > `Select…` opened while a door has read the last run says so in its line, in the
     place of `Using tbrw_ase.raw.`:

         The selected result 'tranres' was not read (its file tbrw_ase.raw is no longer in its folder): the last run is in view.

     (`… is a link to a file that is not there`, `… cannot be read`: rows of `K2277-V`. For the
     folder the sentence has `tranres is no longer in /…/saved/rw/tbrw` and `the folder … cannot
     be read` in that place: by the code, not driven.)
4. **From the moment the result is selected** (band `K2277-S`). Which saved result had
   a results file is read in the saved folder's own record: `result.meta` lists the files that
   were saved with it (`files`). A result whose record names its results file while that file is
   out of reach is answered for by the five doors whether or not this window ever showed it with
   the file there: the file deleted first and the result selected later. A door that finds the
   last run already in the Waveforms window (the selection left it there) says the sentence and
   takes the name off the bars all the same.
5. **Said only where something was read in its place, or is in view in its place.** With no last
   run to read either, each door says its older sentence, which is then true (the plot button and
   a Direct Plot add the line of point 3), and nothing else changes (row `K2277-6`).
6. **Ctrl-click on the plot button, which evaluates only, is the sixth door** (rows of `K2277-V`). With the selected result's file out of reach it said `ase: no
   results; run a simulation first` while a last run stood. Now, once a door has read the last
   run, the click evaluates the last run (its figures, under bars that name no result); before
   any door it reads nothing into the viewer, so it fills nothing and the column keeps the
   figures of the result both bars name, for the file and for the folder.
7. **After a run that fails, or that Simulation > `Stop` ends, both bars name the saved
   result again while its curves are what the Waveforms window holds.** The launch takes the name
   off for the run, as every launch does; the end of such a run puts it back. It goes at the read
   that puts other curves in the viewer, when a result is selected (whatever is selected: the bars
   follow the selection again), and at the next launch; a second run that fails names it again.
   The selection is the last run, as after every launch. The plot button after the failed run
   plots nothing and leaves the name; Ctrl-R reads the saved result's file again and leaves it.

The code: `ase::ui::sel_file_away` (the question, asked by `ase::ui::reload_sel_gone`, which every
door already asks), `ase::ui::lbl_reload_sel_away` (the words), `ase::ui::sel_file_lift` (for the
press of a door the session's view is the last run, in `ase::result_view`; the lift ends when the
door's proc returns, by whatever way) and one line at the top of `wviewer::reload`,
`ase::ui::plot_outputs`, `ase::ui::dp_finish`, `ase::ui::pd_finish` (and `ase::ui::plot_difference`,
the mode's entry, which refused before the finish was reached) and `wviewer::overlay_latest`; for
the column `ase::ui::valhold_on`, `ase::ui::valfill_held`, `ase::ui::valfill_lift` (the refill's
own lift while the mark stands; `ase::ui::evaluate_outputs` lifts and holds as the plot button),
`ase::ui::valfill_soon` (asked by `ase::ui::viewaway_note` where the mark goes on and where it
comes off) and `ase::ui::results_refill`; for the lines `ase::ui::sel_away_unread_say`,
`ase::ui::sel_away_inview`, `ase::ui::rsel_away_words` (asked by `ase::ui::rsel_preview`); for the
failed and the stopped run `ase::ui::heldview_before`, `ase::ui::heldview_failed`,
`ase::ui::heldview_is`, `ase::ui::heldview_read`, `ase::ui::heldview_sel`, `ase::ui::heldview_drop`,
asked by `ase::ui::result_view_suffix`.

## Limits

- **At the selection itself nothing is new** (the selection's own code is
  `ase::ui::rsel_commit`, a neighbour item's proc, left as it is). A result selected after its
  file went is selected as before: the form says `Selected tranres: it has no results file, only
  its log.`, and from then until the first door both bars name it over the curves the Waveforms
  window showed: the last run's, or another saved result's if that was in view (as measured by
  the closing reader in the user's form and on the fixture,
  `/home/analog/gbs15/R14/Kv/c2/logs/ua.txt` step 10, `fp_a2.out` lines `P O2.1`); the Value
  column is read from the saved folder, which holds no figures: it is empty; Results > `Select…`
  opened again says `Using tbrw_ase.raw.`. The same state is reached FROM the mark: a door has
  read the last run, and `Select` pressed on the marked row puts the name back on both bars over
  the last run's curves with an empty column (`fp_a2.out`, `P K.1`, `P K.2`). The first door
  pressed then says the sentence and takes the name off. Open 1.
- **Only for a saved result whose own record names its results file, or that this window showed
  with its file there.** A saved result whose record names no results file (one saved from a run
  that failed has none) is not called gone: the doors say what they said (rows `K2277-A`,
  `K2277-S`). Neither is a folder whose record cannot be read. By the code, not driven: a file of
  another name selected inside the saved folder, and a results file that is there and is no plain
  file.
- **The plot button chooses its rows on the column as it stood.** While the selected result is out
  of reach and no door has read the last run yet, the press fills nothing before its read, so a
  row is taken or left for the plot by the Value it had; the column is filled once the press has
  read. A second press chooses on the last run's figures.
- **After a run that fails or is stopped the column is the run's**: the bars name the saved result
  whose curves stay, and the Value column says what the run left: `Run failed (exit 1); see the
  log` in every row after a run that failed, nothing after a stopped one (measured in the user's
  form, `/home/analog/gbs15/R14/K/reh/logs/u9a.txt` step 10, `u10a.txt` step 7). Not ruled; Open 2.
- **A run that ENDS WELL and draws nothing** (the operating point alone) takes the
  saved result's name off both bars while its curves stay in the Waveforms window with plain
  legends, as before (the second reader's F6). Ruling R7 asked for the result's label on those
  curves only if one call of the labelling that exists would do it; it does not: the labelling
  (`wviewer::plot_keep`) is bound to a read that follows, and with no read `wviewer::hold_settle`
  gives the names back. Not built. Open 3. On that ground a door can say words that are not
  true of its press (measured by the closing reader, `/home/analog/gbs15/R14/Kv/c2/logs/fp_a1.out`,
  lines `P C.0` to `P C.3`; not built): a transient run plotted and saved as `tranres`,
  a run of the operating point alone, the saved copy's file moved away, `tranres` selected, the
  plot button. Said, in this order: `ase: op results have no sweep — nothing to auto-plot`, then
  `wviewer: the selected result 'tranres' is gone: tbrw_ase.raw is no longer in …; the last run
  was read instead: tbrw_ase.raw (tran)`. Nothing was read at that press, and the last run holds
  no transient: the viewer holds the curves of the run before it under the run directory's file
  name. The mark goes on, the Value column says `Cannot evaluate: this result has no transient
  analysis` beside those curves, and Results > `Select…` says `… the last run is in view.` By the
  code the same words are said of a file loaded by hand that the viewer holds.
- **Ctrl-click on the plot button before any door has read the last run says nothing**: it fills
  nothing (the column keeps the figures of the result both bars name) and no line tells that the
  result is out of reach; the plot button says that line (point 3), the click does not (the last
  pass built the lift and the hold there and nothing wider).
- **`Re-run Point`, a finished run's plot, a tab that comes to the front, a change of the run
  directory (`ase::ui::set_rundir`) and the plot button's refill of the Values for a file picked
  by path** are not driven. By the code every one of them fills the column through
  `ase::ui::results_refill`, which reads the last run while the mark stands and the session's
  view otherwise.
- **The line is said at every press that reads**, as with the folder gone; nothing folds the repeats.
- **The line is in the Command window**; the short form is where issue 2236 put it. With the
  Command window closed, or with no display, the whole line reaches nobody (not this item's).
- **Without a display** there is no viewer to read: nothing is read in the selection's place and
  nothing is raised; the plot button says the line of point 3 (row `K2277-A`).
- **After a run that fails, only a saved result that was named at the launch (or selected while the
  run went) and whose own file was in reach then.** With its folder moved away or its file out of
  reach before the launch, neither bar names it after the failed run, as before (row `K2277-F`).
- **While the failed run's name stands the selection is the last run** (row `K2277-F`): the bars
  name what the Waveforms window holds, not what is selected. `Last run` picked in Results >
  `Select…` then selects nothing (the failed run left no results file) and the bars go on naming
  the result.
- **With no Waveforms window** nothing holds the curves: closed before the run fails, or after
  it, neither bar names the saved result (row `K2277-F`).
- **A second ASE-L session window** keeps its own bars and its own view: a door pressed in one
  window with its file gone, and a run that fails in one, change nothing in the other (measured
  with two sessions before the repair pass, `/home/analog/gbs15/R14/K/out/after_t4.txt`).
- **`u` and `U` in the Waveforms window** after a Direct Plot that read the last run in the
  file's place take the net out and give it again, as after any Direct Plot; the bars and the
  short form are not moved by them (measured, the same file).
- The line is not in the session log; a replay reads what the disk holds then.

## Open

1. **OPEN, not built: the selection of a result whose file is already gone.** The form says `it
   has no results file, only its log`, which is true of the folder and silent about the record
   that names the file, and both bars name the result over the last run's curves until the first
   door is pressed. The other way: the selection says the door's sentence and takes the name off
   at once (in `ase::ui::rsel_commit`, a neighbour item's proc).
2. **OPEN, not built: the Value column after a run that fails or is stopped** says what the run
   left under the saved result's name. The other way: the column holds the named result's figures
   while its name stands (read from its folder at the run's end), and the run's own sentence
   stays in the Command window and the status bar.
3. **OPEN, not built: a run that ends well and draws nothing** leaves the saved result's curves
   unlabelled under bars that name no result. The other way: those curves get the result's label
   (`@tranres`) at the run's end, by a labelling made for a run that reads nothing.
4. **CONFIRM: a link that leads to no file and a file without rights have words of their own.** The
   card asks for "Ctrl-R's sentence with the file's name"; `is no longer in` is untrue of a link
   that is there and of a file that is there. The other way: the one sentence for all three.
5. **CONFIRM: the name goes when anything is selected in Results > `Select…`**, the saved result
   itself included (the bars then follow the selection, which names it by the older rule). The
   other way: only a read takes it off.
6. **CONFIRM: a second run that fails names the saved result again**, though no saved result was
   selected at its launch: its curves are still what the viewer holds. The other way: only the
   first failed run after a named view.

Decided in the repair pass by the driver's rulings (`/home/analog/gbs15/R14/rulings14_K1.md`): a
Plot Difference is the fifth door (R6); a run that Simulation > `Stop` ended keeps the name (R7);
the saved folder's own record says which result had a file (R4).
