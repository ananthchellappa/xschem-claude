# 2236 — The line about a selected result out of reach has a short form where the designer looks: over the ASE-L status bar and on the Waveforms window's status row

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=10`

Item W of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card
of the batch's decision page, answered by the user on 2026-12-10 with its recommendation
(`a-short-form-where-you-look-the-line-about-a-result-out-of-reach-is-in-the-command-window-alone`,
option `build`: "A short form over the session's status bar and on the Waveforms window's status
row (`… see the Command window`). At these doors and at Ctrl-R alike."; first written down as
Open 4 of issue 2188). Receipt: `doc/claude/left_1915_batch/receipts/R12-W-fix.md`; probes, logs
and pictures in `/home/analog/gbs15/R13/W/`.

## What a user did and saw

A result was saved as `tranres` and selected in Results > `Select…`; its folder was then moved
away in a terminal. Ctrl-R in the Waveforms window (or the plot button, a Direct Plot, a Plot
Difference, Alt-Shift-P) read the last run and said so in the Command window: `wviewer: the
selected result 'tranres' is gone: saved is no longer in <the run directory>; the last run was
read instead: test_ac_ase.raw (tran)`. The Command window is the one the other windows cover:
the ASE-L title and its status bar lost the result's name, and nothing in view said why.

## What it does now

1. **A short form stands in two places**: `Selected result not read; see the Command window`, in
   the line over the ASE-L window's status bar and on the Waveforms window's status row (`Plot:
   single    Selected result not read; see the Command window`). It goes up with the mark that
   keeps the result's name out of the title (`ase::ui::viewaway_note`, through
   `ase::ui::viewaway_short`), so at every door that says the line: Ctrl-R, the plot button, a
   Direct Plot, a Plot Difference and Alt-Shift-P. The line in the Command window is unchanged.
   Nothing comes to the front.
2. **The same short form for a folder that cannot be read** (`wviewer: the folder … cannot be
   read, so the selected result 'tranres' was not read: check that folder's rights, then press
   Ctrl-R again; …`): the result was not read in either case.
3. **One rule for when a short form goes**, this one and those of a plot that is not made
   (issues 2147, 2211): at the next run's start, from both places (`ase::ui::set_status`); at
   the next plot (`ase::ui::auto_plot`); and this one when what it says is over: the selected
   result is read again (the folder put back, the same door pressed), or another result is
   picked in Results > `Select…` (`ase::ui::viewaway_is`, asked by `ase::ui::rsel_commit` and by
   every read).
   **Where the status becomes `Running` and the selected result is still not read, it goes up
   again in both places** (the repair pass; one statement in `ase::ui::set_status`, after the
   take-down): a `Re-run Point`'s start, and a sentence lifted while a run is under way, leave
   the selection where it is, so what the word says has not changed. A plain run and a campaign
   put the selection back on the last run first, each in its own proc: `ase::ui::run_started`
   calls `ase::result_view_reset` before its `ase::ui::set_status $key running`, and
   `ase::ui::camp_run` makes its own reset before its own: there it goes.
   **A notice owed for the run keeps the line** (the last pass): the statement stands below
   `ase::ui::nocards_show`, so a notice of issues 1938, 1949, 1950 or 1989 is over the status
   bar while the point runs and the Waveforms window's row says the short form.
   **After a `Re-run Point` has run the short form is over the status bar again** (the last
   pass; one call in `ase::ui::campres_rerun`, right after its status word, while
   `ase::ui::viewaway_is` answers): the two places say the same after the point as before it.
4. **One short form at a time, the newer one**: with `Nothing plotted: …` up from an earlier
   plot, a press that reads the last run in the selection's place puts its own in both places;
   a plot that then has nothing to draw puts `Nothing plotted: …` back.
5. **The Waveforms window's row says it after the door's own edit.** A Direct Plot, a Plot
   Difference and Alt-Shift-P change the viewer after their line, and an edit takes a word off
   that row; the word is put on the row once more when the press has ended
   (`ase::ui::viewaway_short_row`).
6. **When the pointer leaves the plot, the Waveforms window's row says the word again while it
   is owed** (the repair pass; `ase::ui::plot_why_left`, bound to the plot's `<Leave>` by
   `ase::ui::plot_why` where a word goes on that row): the readout of a pointer that is no
   longer on the plot gives way to it, and an edit of the viewer that took the word off the row
   (`f`, `u`, a trace added by hand) does not take it for good. The same for the other short
   forms that row carries (`Nothing plotted: …`), until the next plot or the next run's start.
   While the pointer is on the plot the readout wins, as before (issue 1971).
   The last pass: **only where the row's own note is empty or is that word.** A note said on
   the row since (`u: nothing to undo`, the note of Keep Selected Only) stays until what takes
   it down by its own rule (the next edit or press, issue 1971); the owed word is back at a
   later leave. **A Plot Difference that draws takes `Nothing plotted: …` down from both
   places**, as a Direct Plot that draws does (`ase::ui::pd_finish`; one that draws nothing
   takes nothing down), so the word does not come back under a difference just drawn. **A
   percent sign in a session's key** (a state named `50%duty`) is doubled in the binding's
   script, and in the viewer's own `<Motion>` binding (`wviewer::open`), whose readout was dead
   for such a key.
7. **A Direct Plot says it in the cell where the last run is a noise run too** (the repair
   pass, in issue 2210's question): with the selected result out of reach the Direct Plot reads
   first, as it did, and the line, the mark, the title and this short form come with the read.

## Rows

`tests/headless/test_sel_away_short_form_2236.tcl`, in both lists of `tests/run_regression.tcl`.
Groups: `W2236-A` (both arms: the short form on record comes with the line, goes with the mark
and at the next run's start; the mark's going leaves another short form alone; without a
display nothing is raised), `W2236-1` to `W2236-5` (the plot button, a Direct Plot, Alt-Shift-P,
a Plot Difference, Ctrl-R: the line and the short form in both places; the folder put back, the
door again: both gone), `W2236-6` (the status becomes `Running` while the result is still not
read: both stay; a run's start, which puts the selection back first: both go; a change of the
selection; the newer short form; another reason over the status bar is not written over),
`W2236-7` (a folder without rights, and its cure followed), `W2236-8` (the Waveforms window 683
pixels wide; a row too narrow for the word and the readout together: the readout with the
pointer on the plot, the word again when it has left, after `f` and after `u` too, and no word
once the result is read again). The cell of What it does now, 7 is rows `W2210-6` of
`tests/headless/test_dp_noted_noise_agrees_2210.tcl`.

Red on the code before (this copy's binary with the Tcl of the commit before, display arm):
the first four rows of `W2236-A`, the first row of each door (`W2236-1` to `W2236-5`), the four
rows of `W2236-6`, `W2236-7` and `W2236-8`. The rows `…THE FOLDER PUT BACK` were green there
(nothing was ever up); they are red with the take-down taken out of the repaired code, at every
door but the plot button, whose plot takes any short form down first. With the second put-up at
the press's end taken out, the first rows of a Direct Plot, Alt-Shift-P and a Plot Difference
are red.

In the user's form (the start line on a scratch copy of the workarea, the bench `test_ac`, real
runs, 1366x768 and 1920x1080): after Ctrl-R, the plot button and a Direct Plot both places say
it; the line over the ASE-L status bar is inside the screen (its lower edge at row 735 of 768
and at 1047 of 1080); at 1366x768 the Waveforms window lies over the left part of that line in
the windows' own places, and its own row says the word whole.

The repair pass (rows red on the code handed back first, and on the code before the item):
`W2236-6 THE STATUS BECOMES Running WHILE THE SELECTED RESULT IS STILL NOT READ`, `W2236-8 A ROW
TOO NARROW …` and `W2236-8 ...AFTER f AND AFTER u`. In the user's form at 1366x768 (the row 683
pixels wide): the word after Ctrl-R; `Plot: single    x: 44.83n    y: 910.2m` with the pointer
on the plot; the word again with the pointer on the status row, after a wheel notch, and after
the key `f`. At 1920x1080 the word and the readout stand together on the plot.

The last pass (rows red on the code of the repair pass, display arm): `W2236-6 ...A NOTICE OWED
FOR THE RUN HAS THE LINE` (a stand-in gives the notice's cause), `W2236-6 ...AND AFTER A Re-run
Point HAS RUN` (it reads the statement in the body of `ase::ui::campres_rerun`: no row here
drives a campaign), `W2236-8 ...AFTER f` (its second half turned: `u` says a note of its own,
which a leave leaves), `W2236-9` (a Plot Difference that draws nothing takes nothing down; one
that draws takes `Nothing plotted: …` from both places and it is not back at a leave),
`W2236-10` (the note of `u` and the note of Keep Selected Only stay at a leave; the key again
says its line once in all; the owed word is back after the next edit), `W2236-11` (three keys
with a percent sign: the readout at a motion, the word back at a leave).

## The look card (typed from a fresh start at 1366x768 and 1920x1080, bench `test_ac`)

1. Simulation > `Netlist and Run` (a transient). Results > `Save…`, name `tranres`, OK.
2. Results > `Select…`: click the row `tranres`, press `Select`, close the form. Click into the
   Waveforms window and press Ctrl-R. SEE: the ASE-L title names the result (`… — tranres …`).
3. In a terminal: move the folder `saved` out of the run directory (`mv <run directory>/saved
   <run directory>/saved_away`).
4. Click into the Waveforms window and press Ctrl-R. SEE: the status row of the Waveforms window
   reads `Plot: single    Selected result not read; see the Command window`, and the same words
   stand in a line over the status bar of the ASE-L window (in your window places the Waveforms
   window may lie over part of that line). The ASE-L title no longer names `tranres`.
5. On a 1366 pixel screen: move the mouse onto the plot: the row shows the pointer's place
   instead (`Plot: single    x: …    y: …`); move it off the plot, onto the status row: the
   words are back. On a 1920 pixel screen the words and the pointer's place stand side by side.
6. Simulation > `Netlist and Run`: both are gone as the run starts.
7. In the terminal: move the folder back.

## Limits

- **On a Waveforms window as narrow as it opens on a 1366 pixel screen (683 pixels) the word
  gives way to the pointer's readout while the pointer is on a plot** (the rule of every word on
  that row, issue 1971): the two do not fit together there in the user's fonts. It stands right
  after the press (the redraw takes the readout away) and again from the moment the pointer
  leaves the plot (What it does now, 6); the line over the ASE-L status bar stays. Where the
  row is wide enough both stand together.
- **The Waveforms window's row loses the word at that window's next word or edit** (`u`, `U`, a
  trace added by hand) **until the pointer next leaves the plot**; a pointer that stays on the
  plot, or that was never on it, brings nothing back. The ASE-L line stays until its own end.
- **A note of the row's own stands in the word's place** (`u: nothing to undo`, the note of
  Keep Selected Only): the owed word is not on the Waveforms row while that note is, and comes
  back at the first leave after the note has gone.
- **A window that comes in front of a resting pointer, a menu posted over the plot or a grab
  counts as the pointer's leaving**: the word shows then, and the first motion over the plot
  brings the readout back.
- **A Waveforms window closed and opened again while the word is owed shows no word on its
  row**; the line over the ASE-L status bar stands.
- **A trace added by hand in the Waveforms window leaves `Nothing plotted: …` owed**: the word
  comes back at a leave under a curve that was just drawn by hand (a Plot Difference and a
  Direct Plot that draw take it down).
- With the session window closed the statements of What it does now, 3 are not reached. At
  other status words than `Running` and a `Re-run Point`'s end (a sentence lifted when no run
  is under way, a refused door) the line over the ASE-L status bar goes as every line there
  does and the Waveforms window's row keeps the word.
- **Another reason that is up over the ASE-L status bar is not written over** (a refused door's
  sentence): the Waveforms window's row then says the word alone. And a refused door's sentence
  that goes up LATER takes the short form's place over the bar; the short form does not come
  back when that sentence is lifted (the rule of every short form since issue 2147).
- **Alt-Shift-P with the last run already on the screen reads nothing and says nothing** (issue
  2188): no line, so no short form from that press; one that is up stays.
- **A second ASE-L session window on the same bench shows nothing of it**: the record is the
  session's own, as the mark and the Waveforms window are. Not driven.
- The four other doors that say other sentences where the result's own FILE is out of reach,
  and the title after a run that fails, are not this issue's (issue 2188, Open 5 and 6).

## Open

1. **CONFIRM: the words.** The card gave the ending (`… see the Command window`); the words
   before it are `Selected result not read`, true of a folder that is gone and of one that
   cannot be read. The alternative: name the result (`'tranres' not read; …`), longer on a row
   that is 683 pixels wide.
2. **CONFIRM: a Plot Difference says it too**, as it says the line (issue 2188, Open 1): the
   short form goes up with the mark, which every door sets.
3. **CONFIRM: it goes when another result is picked in Results > `Select…`** (one line in
   `ase::ui::rsel_commit`): picking the last run while the saved result is out of reach changes
   no view, so nothing else would have taken it down before the next read.
4. **CONFIRM: one short form at a time, the newer one** (What it does now, 4). The alternative:
   the two side by side in one line.
5. **CONFIRM: the pointer's leaving brings back EVERY short form the row carries**, not issue
   2236's alone (`Nothing plotted: …` too, until the next plot or run). Chosen with a Plot
   Difference that draws taking that word down. The other options: the leave for issue 2236's
   word only (its truth is asked at every leave; the others have only their record); or as it
   is and a trace added by hand takes the word down too. To undo: the test of
   `ase::ui::viewaway_short_is` in `ase::ui::plot_why_left` made a condition of the whole proc.
6. **CONFIRM: a window in front of a resting pointer, a menu or a grab counts as leaving** (a
   Limit above; not built otherwise). The other option: only a pointer that moved off the plot
   (the binding would read the event's mode and detail). To undo: nothing was built.
7. **CONFIRM: after a `Re-run Point` has run the line over the ASE-L status bar is up again**
   while the result is still not read. The other option: the line goes with the status word as
   every line there does, and only the Waveforms window's row says it. To undo: the one call
   in `ase::ui::campres_rerun` taken out.
8. **CONFIRM: a notice owed for a run has the line, the short form the Waveforms row** while a
   `Re-run Point` runs. The other option: the short form over the notice. To undo: the
   statement in `ase::ui::set_status` moved above `ase::ui::nocards_show`.
9. **CONFIRM: a note of the row's own (`u: nothing to undo`, Keep Selected Only) stays at a
   leave**, and the owed word waits for it to go. The other option: the owed word first. To
   undo: the second `return` of `ase::ui::plot_why_left` taken out.
10. **CONFIRM: the row `T2148-G A DIRECT PLOT THAT ONLY QUEUES ITS TRACES` of issue 2148's suite
    is turned** to say both halves (the row drops the word at the viewer's edit; the word is
    back when the pointer has left). The other option: that row as it was, with the leave not
    bringing `Nothing plotted: …` back (option 5's first alternative).
