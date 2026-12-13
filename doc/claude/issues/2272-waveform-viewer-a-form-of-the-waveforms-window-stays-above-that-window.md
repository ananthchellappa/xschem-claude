# 2272 — Waveform Viewer: Graph > `Axes...`, `Add Trace...` and `Delete...` stay above the Waveforms window

**STAMP:** `v1 claim=fixed tree=c81bc62c2 stamped=2026-12-13 fix=taken open=2`

Item H of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
one open card of the second batch, built with its recommendation under the user's words of
10 December 2026 ("just go with your recommendation for all"):
`a-form-of-the-waveforms-window-can-go-under-its-own-window`, option `build` ("Such a form
stays above the window it belongs to"). Found at the rehearsal of the second batch's look
cards (rehearser a, F3); older than that batch. Receipt:
`doc/claude/left_1915_batch/receipts/R14-H-fix.md`. Suite:
`tests/headless/test_form_stays_above_2272.tcl`.

## What a designer did and saw

Graph > `Axes...` in the Waveforms window. The form came up as a plain window with no tie
to the Waveforms window. A click in the plot (to look at a waveform before typing a range)
brought the Waveforms window to the front, over the form: `OK` and `Cancel` were covered,
and the way back was the form's title bar or the window list. `Add Trace...` and
`Delete...` of the same menu did the same.

Measured on the code before this issue, on a private display with openbox, at 1920x1080
and at 1366x768, with a real click (one that passes the window manager), on the suites'
viewer and in the user's form (the bandgap bench of the test library started with its
`run.sh`, a copy of the user's settings): the form is tied to nothing. openbox puts it
on a free place beside the Waveforms window, and there a click in the plot covers
nothing. Dragged over the plot, one click in the plot puts the Waveforms window over it:
`OK` and `Cancel` are no longer what the screen shows at their own centres. With the
Waveforms window minimized the form stays on the screen alone.

## What it does now

The three forms of the Waveforms window, Graph > `Axes...`, `Add Trace...` and
`Delete...`, are tied to that window (`wm transient`, `wviewer::form_tie`, called by
`wviewer::axes_dialog`, `wviewer::add_trace_dialog` and `wviewer::delete_dialog` right
after the form is made). A window manager keeps a window that is tied to another above
that one, and takes it off the screen and back with it.

Measured on this code, same display, same sizes, same click: the form comes up above the
Waveforms window and stays above it after a click in the plot, where it came up and
dragged over the plot's lower right; `OK` and `Cancel` are what the screen shows at
their own centres each time. A right-button box drawn in the plot with the form up zooms
the plot, and the form is still above. The Waveforms window minimized: the form leaves
the screen with it, and is back, above, when the window is back. The window closed: the
form goes with it, as before. A form made while its window is minimized is not tied (a
window tied to one that is not on the screen is never shown): it comes up as before.

The form is not modal: it holds no grab, and the plot takes clicks, boxes and keys while
the form is up, as before.

**Where the form comes up.** One rule for the three forms (`wviewer::form_place_xy`,
asked by `wviewer::form_place` once the form's rows are made and before it is first
shown): the form's top edge level with the Waveforms window's top edge; its left edge at
the window's right edge when the whole form is then on the screen; else its right edge
at the window's left edge when the whole form is then on the screen; else flush with the
screen's edge on the side where the window leaves more room, over a part of the window.
Always whole on the screen (a form taller than the room under the window's top edge is
moved up). Measured under openbox at 1366x768 and 1920x1080 with the Waveforms window
where it opens, at the left edge, in the middle and at the right edge of the screen, on
the suites' viewer and in the user's form: each form stood where the rule puts it (the
window manager did not move it), whole on the screen, `OK` and `Cancel` in view. In the
user's form at 1366x768 (the Waveforms window 685x706 with its frame, opened at 60,60):
`Axes...` (494 wide) and `Delete...` (324 wide) at the window's right edge with no part
of the plot under them; `Add Trace...` (954 wide) has room at neither side and lies flush
with the screen's right edge, over 30 per cent of the plot (60 per cent in the first cut
of this issue, which left the place to the window manager: openbox centres a tied window
over the window it is tied to).

**A plot made while a form is up.** Found by the second reader with real clicks and real
keys at 1366x768: Graph > `Add Trace...` (or `Axes...`) up with the keyboard in a field,
a run ends and plots, and the keyboard was in the SCHEMATIC window: the Delete key typed
next deleted the selected device there, and the sheet's title got its `*`. Every plot
opens the Waveforms window again (`wviewer::open`), which took the window off the screen
and put it back (`raise_activate_toplevel`, the one raise that works on every X server);
the tied form went off the screen with it, and the window manager then gave the keyboard
to the window that had it before. Now a Waveforms window that has a tied form on the
screen is raised where it stands, and above it every window tied to it, in the order
they stand in (`wviewer::forms_raise`, asked first by `wviewer::open`); nothing leaves
the screen and the keyboard is not moved. Measured again on that road at 1366x768 in the
user's form: after the run's plot the window manager's active window is still the form,
the keys `2`, Delete and BackSpace land in the field, the sheet reads unmodified with its
device still selected, and the session log holds no `xschem delete`; the same for
`Axes...`. `Delete...` (a list, no field) lost the keyboard the same way and keeps it
now (rows `H2272-K3`).

**The window's notice box alone.** The box a Waveforms window puts up for a sentence
(Overlay Latest's, `wviewer::notice`) was tied to its window before this issue, and went
off the screen with it at a plot the same way: measured on the code before this issue
and on its first cut, with the keyboard in the box and no form up, a run's plot left the
keyboard in the schematic window, and a real Delete typed to close the box deleted the
selected wire there. `wviewer::forms_raise` counts the box as it counts a form: with the
box on the screen the window is raised where it stands, the box stays on the screen with
the keyboard, and the key closes the box (rows `H2272-K4`).

**The title follows the session** (the last pass; the builder's older finding PF6). The
Waveforms window of a session made by Tools > `Launch ASE-L` was titled
`Waveforms <cell> ((unsaved))`, with two pairs of brackets (the session's view is named
`(unsaved)` and the title put brackets round the view), and it went on saying so after
Session > `Save State` under a name, while the ASE-L window dropped the word. Now
`wviewer::title_for` reads what the ASE-L window reads: while the session has no state
name (its `untitled` mark, the one `ase::ui::refresh_title` reads) the title is
`Waveforms <cell> (unsaved)`; once the state is saved under a name it is
`Waveforms <cell> (<view>)` with the view the ASE-L window's status bar shows as
`State: <view>`, and the open Waveforms window is retitled at the save
(`ase::ui::do_save_state_as`), not at its next FocusIn. A session opened on a saved
state reads as before. The line of the Command window that names the active window
(issue 2123) asks the same proc and follows. Rows `H2272-T1` to `H2272-T3`.

## Limits

- **What "tied" does is the window manager's.** The rows and the measurements above were
  made under openbox on a private X server. The designer's own X server (a Windows X
  server here) follows its own rule for a tied window: Open 1 is the look that is owed.
- **A form made while the Waveforms window is minimized or not on the screen is not
  tied**, and comes up as before this issue. Tied to a window that is not on the screen
  the form is not shown until that window is back (Tk's rule), and a form must come up
  where the designer can answer it. Such a form can go under the window once that is
  back, as before.
- **The forms of the ASE-L session window are as they were**: not tied. They are made by
  the same scaffold (`ase::ui::dialog_frame`), which ties nothing. By the proc that makes
  each: `ase::ui::add_variable_dialog`, `ase::ui::variable_editor`,
  `ase::ui::output_editor`, `ase::ui::rsave_dialog`, `ase::ui::choose_analyses`,
  `ase::ui::measurements_dialog`, `ase::ui::design_dialog`, `ase::ui::rundir_dialog`,
  `ase::ui::incdlg_add`, `ase::ui::simdlg_editor`, `ase::ui::listdlg_editor`,
  `ase::ui::save_all_dialog`, `ase::ui::save_state_dialog`, `ase::ui::repair_confirm`,
  `ase::ui::conv_dialog`, `ase::ui::remedy_dialog`, `ase::ui::campaign_dialog`,
  `ase::ui::camp_axis_editor`, `ase::ui::campaign_results`. Each can still go under the
  session window after a click in it. Open 2.
- **The place is asked for once, before the form is first shown**, and a window manager
  that puts the form elsewhere is not argued with. openbox takes the place (measured at
  both sizes); the designer's own X server is not measured (Open 1). The frame a window
  manager draws round a window is read off the Waveforms window and counted for the form
  too. "The screen" is what the X server reports as one screen. Before this issue openbox
  put the untied form on a free place beside the windows that were up. The form is tied
  before it is first shown, so that an X server that reads the tie only when a window is
  made takes it. A form dragged away stays where it is put; opened again it comes up by
  the rule.
- **A form wider than the room at either side of the Waveforms window lies over a part
  of it** (`Add Trace...` at 1366x768 in the user's form: 30 per cent of the plot, the
  window where it opens; 55 per cent with the window in the middle of the screen).
- **Two Waveforms windows with a form each**: each form is placed by its own window, so
  two windows that stand over each other give two forms that stand over each other.
  Measured at 1366x768 on the suites' viewer, the windows at 60,60 and 287,0: the forms at
  745,60 and 953,0 (the second flush with the screen's edge), the SECOND form's `OK` under
  the first form (opened in this order: both windows, the first form, the second form;
  the closing read's figures, which also give its `OK` and its `Cancel` both under the
  first form on a screen of 1024x600); each form above its own window. A click in a
  window brings its own form to the front.
- **Two forms of ONE Waveforms window come up at the same corner.** Each is placed by
  the same rule against the same window. With `Axes...` up, Graph > `Delete...` comes
  up at the same place, over 68 per cent of `Axes` and over its `OK`; with
  `Add Trace...` up as well, `Axes` is under both (the closing read, 1366x768, the
  suites' viewer). Before this issue the window manager gave each form a place of its
  own and they met all the same at that size (40 per cent of `Axes` under `Delete...`,
  its `Cancel` not in view): not worse in kind, but now the same corner every time.
  Not built; a line of the driver's list for a later batch.
- **Every door that opens the open Waveforms window again while a tied form of it (or
  its notice box) is on the screen raises it where it stands and does not move the
  keyboard.** They all pass
  the same arm of `wviewer::open`. Driven with real keys at 1366x768 and at 1920x1080,
  `Add Trace...` up with the keyboard in `Expression:` (the builder's roads, and the
  closing read for all six): a run's plot, the plot button (`ase::ui::plot_outputs`),
  the window's own entry of the ASE-L window (`ase::ui::open_viewer`, which the `~`
  button and Tools > `Waveform Viewer` call), the end of a Direct Plot
  (`ase::ui::dp_finish`), the end of a Plot Difference (`ase::ui::pd_finish`) and a
  state loaded (`wviewer::restore`). A campaign's point was read in the code, not
  driven (it reaches the same arm through `ase::ui::auto_plot`). At the window's own entry the keyboard therefore stays in the window where
  the hand pressed (row `H2272-R2`); with no form up that entry gives the Waveforms window
  the keyboard as before. The viewer cannot tell these doors apart; the receipt lists the
  choice.
- **Another session's run** that ends and plots while a form of this window holds the
  keyboard leaves the form on the screen and the keyboard in its field (measured with two
  sessions, the other window with a form of its own up and with none).
- **The pointer over the plot.** A plot under the pointer takes the keyboard when the
  pointer comes into it, as it always did: a Waveforms window brought forward under a
  pointer that rests over its plot's place takes the keyboard that way (measured: at the
  window's own entry with the pointer there, Tk's keyboard widget was the plot; a run's
  plot hands it back, issue 2121).
- **On an X server where a plain raise of a window on the screen does nothing** (WSLg,
  issue 0054) a plot made while a form or the notice box is up does not bring the
  Waveforms window forward:
  taking it off the screen and back is the only raise that works there, and that is what
  loses the keyboard. Read in the code and in issue 0054's record, not driven.
- **With the Waveforms window minimized, or with neither a tied form nor its notice box
  on the screen**, the window is opened again as it always was (off the screen and back).
- **A form asked for in the moment between a run's end and its plot gets no keyboard**
  (older: the same before this issue, on its first cut and now; the closing read's F1).
  A finished run's plot is made at the next idle moment (`ase::ui::run_finished` asks
  for `ase::ui::auto_plot_idle` with `after idle`). A pick of Graph > `Add Trace...`,
  `Axes...` or `Delete...` that is served before that moment meets the plot while the
  form is being made: the form comes up tied, above its window, `OK` and `Cancel` in
  view, its field empty, and the keyboard is in the plot. The keys typed for the form
  act on the plot (a real `u` took the run's plot back; `U` gives it back), never on
  the sheet. Measured by the closing read at 1366x768 and at 1920x1080 by the order of
  the two calls; by hand the pick has to fall into the time `ase::ui::run_finished`
  takes, 5 ms in the user's form when it was measured (the plot itself 348 ms). Not
  built; a line of the driver's list for a later batch.
- **The title with no ASE-L window.** The saved view's name is read off the ASE-L
  window's record of the session. A session that has no ASE-L window (a script's) and
  is saved by a script keeps the third part of its key in the Waveforms title, as
  before the last pass.

## Open

1. **The look on the designer's own screen** (not filed in the ledger by the builder; the
   driver files it). The steps are the look card `H_look.md` of the batch's cards, as
   they were rehearsed off screen at 1366x768: the start line of the bench
   (`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`),
   the `Tip of the day` closed with its `Close`, Tools > `Launch ASE-L`, Session >
   `Load State`, `ngspice_state1`, Simulation > `Netlist and Run`; in the Waveforms window
   Graph > `Axes...` (it comes up beside the window, level with its top edge); a click in
   the plot (the form stays above, `OK` and `Cancel` in view); the window minimized and
   back (the form with it); `Cancel`. Then Graph > `Add Trace...`, a click in
   `Expression:` and a key typed; a device clicked on the sheet; the plot clicked;
   Simulation > `Netlist and Run`; a click in `Expression:` and a key typed while the run
   goes; and when the run has ended and plotted more keys, Delete and BackSpace: every
   key lands in the field and nothing on the sheet is deleted.
2. **The forms of the ASE-L session window** (the list under Limits). Options: leave them
   as they are (built: the card names the Waveforms window's forms, and two of the
   session window's are long-lived windows that a designer, and the rows of issues 2087,
   2088 and 2133, minimize on their own: the Campaign form and Campaign Results; a tied
   window cannot be minimized by itself: Tk answers `can't iconify ...: it is a transient`); or tie the short forms with
   `OK` and `Cancel` and leave those two.

## How it is checked

`tests/headless/test_form_stays_above_2272.tcl`, registered for both arms. Without a
display: the three forms tie, once, right after the form is made; the tie grabs and waits
for nothing and answers 0 where no window is; the scaffold ties nothing, and the forms it
makes are listed by the proc that makes each. On a display: `Axes...` is tied to the
Waveforms window and holds no grab; under a window manager (the row says which one
answered) the form put over its window stays above it after the window is raised, `OK`
and `Cancel` are what the screen shows at their own centres; a right-button box drawn in
the plot with the form up zooms the plot; the form goes off the screen and back with its
window; `Add Trace...` and `Delete...` are tied too; the form goes with its window when
that is closed; a form made while the window is minimized comes up, untied. The rows that
read the stacking print a `skip:` where no window manager runs (`AUDIT_WM=none`).

Where a form comes up: the rule's own numbers on both arms (row `H2272-A4`); on a display
under a window manager, the three forms with the Waveforms window at the left edge, in
the middle and at the right edge of the screen: whole on the screen, `OK` and `Cancel` in
view, level with the window's top edge, no part of the plot's canvas under the form where
the screen has room beside the window, and standing where the rule put it (row
`H2272-P1`; geometry, not pixels).

A plot made while a form is up: the window and its form under the sheet's window, a run
plots: both come forward, the form never leaves the screen, the keyboard stays in the
sheet (row `H2272-R1`); the same at the window's own entry (`R2`); a notice box stays
above the form (`R3`); a minimized window comes back with its form (`R4`). With REAL
keys (`tests/headless/real_keys.py`; a `skip:` where the X server has no XTEST): the
keyboard in the sheet's window, then in the Waveforms window, the form opened from the
Graph menu, the keyboard in its field, one key typed, a run ends and plots; then the form
has not left the screen, the keyboard's window is the form, BackSpace and Delete land in
it, the sheet's wire is there, selected, the sheet unmodified, and with the session log
on no `xschem delete` was written: `Add Trace...` (rows `H2272-K1a` to `K1e`), `Axes...`
(`K2`), `Delete...` (`K3`); and the window's notice box alone with the keyboard in it
(`K4`: the box stays on the screen with the keyboard, a real Delete closes it and the
sheet is as it was). Every wait in these rows is for something that happens (the
plot's own opening of the window, the end of the timers a plot leaves behind, a key's
arrival at a widget), with a bound. The rows `b` to `e` were red on the first cut of this
issue at 1366x768 (the keys landed on the sheet's canvas and Delete deleted the wire).

Where these rows are a fence (the closing read's F4). The display arm of the regression
runs at 1920x1080 (`tests/run_regression.tcl`; row `H2272-A6` reads it where it is
set), and the suite cannot choose its screen.
There the rows `c`, `d` and `e` of the four roads are green without the repair too: the
symptom they read (the keyboard in the sheet's window, a key that acts on the sheet)
shows on a screen of 1366x768, where they are red without it. At the regression's size
the repair is fenced by the `b` row of each road (the form or the box left the screen)
and by `H2272-R1` to `R3`. Each of the rows `c`, `d` and `e` says so in its own text; the
spelling that runs them where they bite is
`AUDIT_SCREEN=1366x768x24 tests/headless/run_suites.sh --logdir test_form_stays_above_2272`.

The title (rows `H2272-T`): on both arms, a session made as Tools > `Launch ASE-L` makes
it reads `Waveforms <cell> (unsaved)` (`T1`) and a session opened on a saved state reads
the cell and the state's view as before (`T3`); on a display, with the ASE-L window and
the Waveforms window up, the worker of Session > `Save State` is called and the
Waveforms window's title is read at once, with no event served: the saved view's name,
the word gone (`T2`). `T1` and `T2` were red on the code as found.
