# 2279 — Waveform Viewer: a strip a delete emptied is fitted in Y by the plot that fills it

**STAMP:** `v1 claim=partial tree=fb0fa086e stamped=2026-12-13 fix=partial open=3`

Item H, part 2, of the third batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. It builds the user's answer on a question they had kept
(issue 1945, Open 5; the card `rule-1945-emptied-strip-given-a-waveform-again`, answered
on the page of decisions on 12 December 2026). The user's words, the option they took:

> Every such strip is fitted in Y to the new waveform. The old window belonged to curves
> that are gone, and a new curve outside it would not be seen. While the strip is empty it
> goes on showing what it showed, as today.

Receipt: `doc/claude/left_1915_batch/receipts/R14-H-fix.md`, section `## Part 2`. Suite:
`tests/headless/test_wave_emptied_fit_y_2279.tcl`.

## What a designer did and saw

You delete the one waveform of a strip. The strip stays, empty, and goes on showing the
X and Y window it showed. Then a plot puts a waveform on it: the next run of ASE-L, the
plot button, Graph > `Add Trace...`, the Calculator's plot, a Direct Plot of a net.

- A waveform in `dB` or `deg` was fitted: you saw all of it.
- A waveform without a unit was drawn in the Y window of the curve that had left. Where
  it lay outside that window you saw a part of it, or nothing.

Measured on the code before this issue, as the user starts xschem
(`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`,
Tools > `Launch ASE-L`, Session > `Load State`, `ngspice_state1`, Simulation > `Netlist
and Run`; a copy of the user's settings, 1366x768): a right-button box drawn in the second strip (`Icc`), a click on its waveform,
the Delete key, Simulation > `Netlist and Run` again: the strip reads Y 3.528e-05 to
0.0001034, the box, where the code after this issue reads 1.7e-05 to 0.00014 (the
window fitted over the X shown; it is a reading of the axis, not of the waveform's ends).
Then the waveform deleted again and `TEMPERAT` (27 to 28) put on that strip with Graph >
`Add Trace...`: the strip still reads Y 3.528e-05 to 0.0001034 and shows no curve at all.

## What it does now

- **The plot that gives the strip a waveform again fits its Y**, with a unit or without:
  the strip shows the new waveform over the X window the strips show. On the road
  above the axis reads 1.7e-05 to 0.00014 after the run, 27 to 28 after `Add Trace...`.
  Under a zoomed X the window is the engine's fit of the samples that X holds, as on
  every automatic strip: the piece of the curve between an edge of the X window and the
  nearest sample inside can lie just outside it (older; a Limit below).
- **Nothing is stored by the fit**: the Y of the strip is automatic again, so the next
  run, higher or lower, is fitted too.
- **While the strip is empty nothing changes**: it shows the X and the Y it showed when
  you emptied it, a zoom included. A box you draw in the strip while it is empty is
  shown, and the plot gives it up with the rest (before this issue the plot dropped
  such a box too, for the Y of the delete).
- **ONE rule, whatever stood on the strip** (the repair pass, 2026-12-13; the driver's
  ruling Y1 on the second reading, from the user's words "Every such strip is fitted"):
  a Y range you typed in Graph > `Axes...` before the delete, one you typed on the empty
  strip, and a box you drew in the empty strip are given up by the plot like the window
  the delete held, with a unit or without. While the strip is empty it shows the range
  you typed. A strip that neither a delete nor a move emptied keeps a range you typed
  under a plot without a unit, as before (the rule of issues 1971 and 2084). Under a
  plot in `dB` or `deg` a strip that never held a waveform (made by Graph > `Add Graph`,
  a range typed on it) is fitted all the same and the typed range is gone, by the older
  rule for a strip that takes a unit; before this issue and now alike (measured by the
  closing reader: Y -3 to -1 typed, -13 to 14 after the plot). Until the repair pass a
  typed range on an emptied strip stayed under a plot without a unit and went under one
  in `dB` or `deg`.
- **Under Shared X the emptied strip reads the X the other strips of its sub-window
  read, at every door** (the repair pass; the driver's ruling Y2, a choice made under
  the user's delegation: Open 1). It takes the X of the first strip of its sub-window
  that holds a waveform: after `f`, after a longer run read with Ctrl-R, after another
  result is shown, after a saved state is loaded and when Shared X is ticked. It never
  comes up on 0 to 10u, the window of a strip that never held a waveform. With Shared X
  off nothing changed: the strip goes on showing what it showed. When Shared X is
  UNTICKED the strip keeps the X it read with the others the moment before: the untick
  stores that X in it (`wviewer::emptied_untick_x`; the last pass, the driver's ruling
  L1). The table of doors is under Open 1.
- **Every door that plots** asks the one rule, because every one of them hands its
  waveform to the same command (`wviewer::add_trace`): ASE-L's plot of a finished run
  and its plot button, in single-plot and in multi-plot mode (`ase::ui::auto_plot`); a
  Direct Plot from the schematic (`ase::ui::dp_finish`); Graph > `Add Trace...`; the
  Calculator's plot (`calc::plot_rpn`, which a Plot Difference, `ase::ui::pd_finish`,
  goes through too, and `calc::wave_show`); the
  signal browser (`wviewer::browser_plot_ids`, `wviewer::browser_sea_plot_idx`); and a
  line typed by hand or given again from a session log (`wviewer::add_trace`,
  `wviewer::plot_signals`). The command `wviewer::display_raw`, which no menu calls,
  asks it for its first strip.
- **`u` and `U`**: `u` of a run's plot takes the plot back and the strip is empty again,
  still a strip a delete emptied; `U` gives the plot back, fitted. `u` of the delete
  gives the deleted waveform back and the strip is a plain strip again.
- **A saved state**: a strip emptied before Session > `Save State` is fitted by the
  first plot after `Load State` too.
- **A session log**: the delete's line is as it was. Given again in a fresh xschem, the
  delete marks the strip again and a plot typed after it fits the strip, as in the
  session. A plot itself is not a line of the log (as before).

How: the delete marks the strip it empties (`wviewer::emptied_mark_y`, called by
`wviewer::delete_items`; the key `yemptied` in the strip). The plot that gives a marked
strip its first waveform blanks the Y window the strip holds, a typed one too
(`wviewer::emptied_fit_y`). The mark is not a window: nothing is drawn from it. It goes
when a waveform is in the strip, by any road. Under Shared X a marked strip with no
waveform is given, on screen only, the X of the first strip of its sub-window that holds
one, wherever the strips have just been given their X: the rebuild
(`wviewer::regenerate`) and Fit (`wviewer::fit`), both through
`wviewer::emptied_shared_x`. Nothing is stored for it; `f` also frees an X the emptied
strip stored.

## Limits

- **A waveform MOVED, dragged, split or pasted onto the emptied strip is not a plot** and
  is not asked the rule: it lands as it landed before this issue (the user's answer of
  13 December 2026 names the plot; what a moved waveform shows is not on the card and is
  not changed). Measured, the same before this issue and now, on a strip a delete emptied
  and on one a move emptied: the strip takes the X of its sub-window and its Y is fitted
  to the part of the waveform over that X, with nothing stored (rows `H2279-E4` and
  `H2279-M12`).
- **A strip a delete OR A MOVE emptied.** The delete: the Delete key, Graph >
  `Delete...`, a waveform's menu entry `Delete Trace` (`wviewer::delete_items`). The
  move (the repair pass, by the user's answer of 13 December 2026: Open 4): a waveform
  dragged onto another strip, one (`wviewer::move_trace`) or several at once
  (`wviewer::move_traces`), by the mouse or as a typed or replayed line; both pass
  `wviewer::move_trace_in_graphs`, which writes the mark. The other doors of a move do
  not take a strip's last waveform: `Move to Separate Strip` refuses a strip that holds
  one waveform, and `Split Strip` leaves the strip it splits its first. A strip a move
  emptied into ANOTHER sub-window is removed, as before (unless it is the last strip of
  its sub-window, which stays and is marked): read in the code, not driven. A move still
  stores the window every strip shows (issue 2221, Open 1): that is not changed, and it
  is why the strip a move emptied holds the Y it showed until the plot.
- **The fit under a zoomed X** is the engine's, as on every automatic strip: it frames
  the samples the X shown holds. Measured on the suite's fixture (41 samples in 10 ns):
  a box in X, a ramp plotted that runs from 1.255 to 2.652 over the box: the strip reads
  Y 1.3 to 2.7, and the lowest 0.045 at the left edge is under the window (row
  `H2279-T9` holds the window to within 0.2 of the waveform's ends). Older; not cured.
- **A state saved before this issue** holds an emptied strip with its Y window and no
  mark: loaded now, a plot without a unit onto that strip keeps the old window, as before
  (row `H2279-E7`). `f` fits it. A state saved now and read by an older build: that build
  carries the mark as a key it does not know, draws nothing from it and keeps the old
  window at the plot, as it did (measured on the code before this issue). A state that
  the older build saves again can carry the mark on a strip that HOLDS a waveform; this
  code drops such a mark at the load, and nothing is fitted by it.
- **A session log written before this issue**, given again now, ends with the strip
  fitted where the session had shown the old window.
- **After `u` of a run's plot** the empty strip shows Y 0 to 2, not the window the delete
  held (as before this issue: a step gives back only a Y range that was typed, issue
  1971). Its X is the one the strip had at the DELETE (issue 2270's rule): a box drawn
  in the empty strip before the plot is not given back by `u` (the second reader's road
  in the user's form, on the code before and after).
- **Under Shared X, with every strip of a sub-window empty**, nothing changed (no strip
  holds a waveform to read an X from): a box holds the four on the box, `f` moves none.
  **A strip Graph > `Add Graph` made and never filled** is not a strip a delete emptied
  and still reads X 0 to 10u under Shared X while the first strip is automatic.
- **Under Shared X the results bar and a saved state loaded still hold every strip of
  the sub-window on the X the emptied strip had at the delete** where the emptied strip
  stores no X (issue 2221's Limit, "The doors that carry nothing", as written): the
  emptied strip reads what the others read there, and a later, longer run is cut for
  all of them until `f`.
- **Unticking Shared X** leaves the emptied strip on the X it read with the others, and
  that X is then STORED in the strip: it stays there at `f`, at the results bar and
  through `Save State` and `Load State`, a pan goes on from it, and the plot that fills
  the strip is in view. Until the last pass (2026-12-13) this sentence was untrue after
  a pan and `f` under Shared X: `f` leaves no X stored in the emptied strip, and at the
  untick the strip fell to X 0 to 10u; a pan then stored that and a plot onto the strip
  showed no curve until `f` (the closing reader's finding; made by the repair pass,
  cured in the last pass; rows `H2279-U1` to `U7`). A strip that never held a waveform
  is not asked: at the untick it gets back the window it stores, as before.
- **Ticking Shared X while the emptied strip is the FIRST strip of its sub-window and
  stands on another X than the others** (older than this issue, not changed). Shared X
  on, the first strip's one waveform deleted, a box drawn in another strip (all strips
  on the box), Shared X unticked, `f` (the strips that hold a waveform read the whole
  run; the emptied first strip stays on the box), Shared X ticked: the strips that hold
  a waveform go to the first strip's old box. `f` brings the whole run back. The first
  strip of a sub-window is the one whose X the others read under Shared X
  (`wviewer::shared_graphs`), whether it holds a waveform or not. An emptied strip that
  is NOT first joins the others at the tick and they stay where they were.
- **The first strip on a Log X you ticked yourself** (issue 2082's rule; measured by the
  closing reader, the same before this issue): Shared X on, a linear strip emptied, a
  box, `f`, then Ctrl-R on a longer run: the linear strips that hold a waveform read
  the whole run and then the longer run; the emptied strip is skipped at `f` and at
  Ctrl-R and stays on its box. Not built: a first strip whose X kind you set hands its
  window to no strip whose kind you did not set.
- Under Shared X a strip with Log X beside linear ones in one sub-window was read in
  the code, not driven.
- A digital strip and a strip with Log Y were not driven.
- The rows drive synthetic events on a private display under openbox. The user's form
  was driven at 1366x768, before and after.

## Open

1. **Under Shared X: what a strip a delete emptied shows. BUILT in the repair pass
   (2026-12-13) as the driver's choice under the user's delegation** (ruling Y2 of
   `rulings14_H6.md`; a card on the page of decisions): it reads the X the other strips
   of its sub-window read, at every door. Until then a zoom and a pan took it with the
   others, `f` and a longer run read with Ctrl-R left it behind, and where it alone
   stored an X the results bar, a saved state loaded and the tick of Shared X drew it
   on X 0 to 10u (issue 2271, Open 1). The other answers were: as `f` did (it stays on
   the window it showed), and the X it had at the delete. The doors, measured on the
   suite's fixture (four strips, the third emptied, Shared X on, a run of 10 ns; the
   second reader's table; rows `H2279-S1` to `S15`):

   | door, on another strip of the sub-window or on the window | the strips that hold a waveform | the emptied strip, before the repair pass | now |
   |---|---|---|---|
   | a right-button box in the first strip | the box | the box | the same |
   | the key Right in the first strip (a pan) | the first strip's new X | with them | the same |
   | `f` after the box or the pan | the whole run | stayed on the box, or on the pan's X (it alone stored it) | the whole run, with them; it stores no X |
   | a longer run (20 ns) read with Ctrl-R | the longer run | stayed on 0 to 10 ns | the longer run, with them |
   | a box, then Ctrl-R on the longer run | the box | the box | the same |
   | the results dialog: the AC analysis and back, after a box | the box | the box | the same |
   | the results bar, the emptied strip storing no X | held on the X of the delete (the door writes it into the first strip and the emptied one) | the X of the delete | the same (issue 2221's Limit) |
   | the results bar, or a saved state loaded, the emptied strip ALONE storing an X | the whole run | **0 to 10u** | the whole run, with them |
   | Shared X ticked while the emptied strip stands apart and is NOT the first strip | as they were | stayed apart (0 to 10u where it alone stored an X) | with them |
   | Shared X ticked while the emptied strip stands apart and is the FIRST strip | go to the first strip's old box (older; the Limits) | the box | the same: not changed |
   | Shared X UNTICKED (after a pan and `f`) | as they were | stayed on the window it stored | the X it read with them, stored in it (until the last pass: 0 to 10u) |
   | a plot onto the emptied strip | as they were | joined them, Y fitted | the same |
   | `u` after the `f` | the box again | the box | the same; `U`: the whole run for all |
   | the emptied strip the FIRST of its sub-window: `f` after a box in another strip | the whole run | stayed on the box; a pan then stored the box in it and the results bar took the others onto it | the whole run, with them; no door shows 0 to 10u |
   | every strip of the sub-window emptied | - | a box holds the four, `f` moves none | the same |
   | Shared X OFF: `f`, Ctrl-R | the whole run, the longer run | goes on showing what it showed | the same |
2. **A Y range typed in Graph > `Axes...` on a strip that is emptied and then filled by a
   plot. BUILT in the repair pass as ONE rule** (the driver's ruling Y1): the typed range
   is given up at every such plot, with a unit or without ("Every such strip is fitted",
   read to the letter). The other answers were: kept by a plot without a unit and given
   up by one in `dB` or `deg` (as before this issue, and as the first hand-back had it);
   or kept at every such plot.
3. **A choice of this issue, built: the mark is kept in a saved state**, so the first
   plot after `Load State` fits the strip ("every such strip"). The other answer: the
   mark belongs to the session, as the note of the X does (issue 2271), and a strip
   emptied before `Save State` keeps the old window at the first plot after `Load
   State`, as before this issue.
4. **A strip emptied by moving or dragging its last waveform away, then filled by a
   plot. ANSWERED by the user on 13 December 2026** (the page of decisions, card
   `strip-emptied-by-moving-its-waveform-away`) **and BUILT in the repair pass.** The
   card's question, word for word: "A strip that lost its last waveform because you MOVED
   the waveform to another strip, and then gets a waveform by a plot: it keeps its old Y
   window, before the batch and now. Your answer of 12 December names a delete." The text
   the `ok` accepts, word for word: "Not built: moving and splitting waveforms onto or off
   an emptied strip is a question you kept. My recommendation: the same as for a delete,
   the plot that fills it fits Y." Until then such a strip was drawn in the window the
   move stored (a waveform five times as high read 0 to 1). Now the move marks the strip
   it empties, as the delete does, so everything this issue says of a strip a delete
   emptied holds for it: the plot that fills it fits Y whatever stood on the strip, `u`
   after the move gives the strip back as it stood and takes the mark with it, and under
   Shared X the strip reads the X of its sub-window at every door (rows `H2279-M1` to
   `H2279-M13`, `H2279-A8`, `H2279-A9`). Not on the card and not changed: what a waveform
   moved ONTO an emptied strip shows (the Limits).

## How it is checked

`tests/headless/test_wave_emptied_fit_y_2279.tcl`, registered in both lists of
`tests/run_regression.tcl`. Without a display: the mark and the rule as pure procs, and
where the viewer's code asks them. On a display: each door that plots onto the emptied
strip (the command, the form, `wviewer::plot_signals`, the Calculator, a Direct Plot,
ASE-L's plot of a run in both plot modes, `wviewer::display_raw`); the strip while
empty; the controls (a waveform moved, a strip in `dB`, a state of before
this issue); a saved state; `u`, `U`, `f`, Ctrl-R, the next run and a second delete; the
one rule (rows `H2279-T1` to `T13`: a range typed before the delete, one typed on the
empty strip, a box drawn in the empty strip, each at two doors, with and without a
unit; a strip no delete emptied keeps its typed range); the doors of Open 1 under
Shared X (rows `H2279-S1` to `S15`); a strip a move emptied (rows `H2279-M1` to `M13`);
the untick of Shared X (rows `H2279-U1` to `U7`: a delete and a move, the emptied strip
first, in the middle and last; a pan and a plot after it; `f`, the results bar and a
saved state; the roads beside it and a strip that never held a waveform as controls). With the session log on (`--logdir`): the delete's
lines and a typed plot given again.
