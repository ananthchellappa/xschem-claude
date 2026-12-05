# Receipt A-verify — the rectangle takes back; no empty strip (issues 1907 and 1908)

Crew A, verify agent, 2026-12-04. Clone under test: `/home/analog/gopa` (uncommitted, on
`7f86348f4`). Base build: `/home/analog/gb07` (run, never edited). My probes, logs and
patches: `/home/analog/gbs/A/verify/`. Throwaway copy: `/home/analog/gopax` (made by me with
`cp -a`, after `df -h /mnt/c` read 194G free; left in place, see "State of the throwaway
copy"). My only write in the clone is this file. Everything that started xschem went through
`env -u DISPLAY AUDIT_DISPLAY=private` and `tests/headless/gated_xschem.sh` or
`run_suites.sh`, each on its own private Xvfb with openbox. Nothing was committed; the full
regression was not run.

## How the probes work

`vfix.tcl` is the shared fixture: the new suite's sheet (nets A, B, an unnamed one, the bus
D[1:0], NV, NW, a block x1), a results file written by hand that holds v(a) and v(b) only,
and a REAL session opened through `ase::open_state` on a state view of the cell, so a real
ASE-L window is up and `ase::session_for_current` finds the session from the schematic. The
Cadence profile's binding (`bind .drw <Control-Key-4> {ase::direct_plot_for_current; break}`)
is made by hand, as the test home has no profile. The gestures are real events on the
canvas: `<Control-Key-4>`, `<ButtonPress-1>`, `<Motion>`, `<ButtonRelease-1>`, `<Key-Escape>`.
The Outputs flavours are entered through the ASE-L window's own menu entries. The CIW is
listened to by an execution trace on `::ase::echo` (the real one still runs). Colours are
read from the engine (`xschem hilight_snapshot`), the Outputs pane from its two tree
widgets (`<top>.body.outs.tv`, `<top>.body.saves.tv`). The tabbed interface was on (the
default here) in every probe.

## A. The two complaints, on the base build and on the clone

Probe `pA_repro.tcl`, logs `pA_repro.base.log` and `pA_repro.new.log`.

1908, base build: Ctrl-4, a click on net A (queue `v(a)`, A coloured), a click on it again
(queue empty, no colour), Escape: the Waveform Viewer comes up as `.x1` with one strip and
no trace, one toplevel more than before; the plot step was called with an empty queue and
the CIW said "0 trace(s) queued". The same with nothing ever clicked. Clone: the viewer
stays closed, no toplevel more, the plot step is not called, and the CIW says "nothing
picked, nothing plotted; the Waveform Viewer is left as it is (click a net and press ESC to
plot it)".

1907, base build: in Direct Plot a drag round A and B queues both; the same drag again
leaves both queued ("0 traces queued, 2 picked already"). In Outputs > To Be Saved > Select
On Design the same: both rows stay, the pane shows both. Clone: the second drag takes both
back in both modes (queue empty and no colour; rows gone, the pane's Saves table empty, no
colour), and the sentence is "0 traces queued, 2 taken back — draw it again to put them
back".

## B. The suite, and the guards taken out

`run_suites.sh --nogui test_sod_rect_toggle_1907`: PASS, 17 checks, six `skip:` lines.
`run_suites.sh test_sod_rect_toggle_1907` (private Xvfb, openbox): PASS, 23 checks, no
skip. Logs `suite.nogui.log`, `suite.gui.log`.

Guards taken out one at a time in `/home/analog/gopax` by `breaks2.py` (it reads the
clone's two files and writes the copy's), the suite run on the display arm by
`runbreaks.sh`; one line per break in `breaks.out`, logs `brk.<id>.gui.log`. With no break
the copy answers 23 checks.

- B1 (the `seen` test out of `sod_rect`): T4, T7 red. B2a (`sod_end` asks the plot step
  with nothing picked): E1, V1, V2. B9 (the take-back branch out of `sod_toggle`): 17 rows.
  These three repeat the fix agent's and agree with its receipt.
- V1, the `sod_hi_restore` call out of the new branch of `sod_end`: E1 red.
- V3, `dp_opened_close` closes a viewer that was open before the plot: V4 red.
- V4, `plot_undo_back` leaves the two stacks as the plot made them: V4 red.
- V8, `plot_undo_back` does not put the model back: V4 red.
- V10, the colour pass of the outputs flavours after a rectangle (`sod_hi_sync`) out: O1,
  O2, O3, O4 red.
- V2, the `[llength $queue]` condition on the picked-file branch of `dp_finish` out: NO
  ROW.
- V5, `wave_hilight_clear_set` out of `plot_undo_back`: NO ROW (see finding 2: the call is
  itself the defect).
- V6, the two "no signal left" guards out (`sod_rect`, `sod_toggle`): NO ROW; they are
  redundant, `sod_all_picked` answers 0 for an empty list and the loop then does nothing.
- V7, a rectangle sends a picked signal of a partly picked net through the queue step
  again (`$has && !$each`): NO ROW.
- V9, the test `$refused >= [llength $queue]` of `dp_finish` made `$refused > 0` (a partly
  refused plot is undone and answers 0): NO ROW in the new suite, and none in
  `test_ase_plot` (161), `test_sod_colours_1906` (47), `test_ase_hier_plot_0168` (31),
  `test_ase_plot_outputs` (295) on the display arm (`brk.V9.gui.*.log`).

## C. The attack

What held (each line is a step of a probe, read after the user's next action):

- The Outputs pane as a widget follows a rectangle's take-back and its return within the
  same gesture, in To Be Saved and in To Be Plotted (`pC_out.tcl` S1 to S3, P1 to P6;
  `pA_repro.tcl`).
- To Be Saved, rows saved BEFORE the mode (`vb` with Save, `v(a)` with Plot and Save), NW
  standing highlighted: at entry A and B carry the saved colour and NW is set aside; one
  rectangle takes both back (`vb`'s row goes, `v(a)`'s keeps Plot alone, no colour); Escape:
  the rows stay as the rectangle left them, NW is back, the session is dirty, the sentence
  is "0 output(s) queued, 2 taken back" (`pC_out.tcl` S0 to S3). The same ended by Ctrl-4
  instead of Escape: the outputs mode says its sentence, Direct Plot comes up on the
  schematic, and its Escape with nothing picked puts NW back and opens no viewer (S4, S5).
- To Be Plotted on its own: A (Plot and Save) coloured, B (Save alone) not; a rectangle
  takes A back and gives B its Plot; again: as at entry, names and order kept; a row with
  Plot alone gains Save and loses it again (P1 to P5). To Be Plotted entered over To Be
  Saved ends the first with its sentence (`pC_cue.tcl` K6 to K9).
- The clear-all key in an outputs flavour: the colours come back by themselves, so the
  next rectangle takes back what the sheet shows (`pC_cue.tcl` K2, K3).
- A descend and a way back up between rectangles, Direct Plot (`pC_plot.tcl` I3; the log
  ends there, see "not measured"): A and B picked above; below, the port wire shows A's
  colour; a rectangle round it and INT takes `v(a)` back and queues `v(x1.int)`; above
  again A carries no colour and B does; the first rectangle again queues A and takes B
  back; Escape pressed below plots what is left. Ended below with everything taken back:
  no viewer, the plot step not called, and above the two highlights that stood are back
  (`pC_tab2.tcl` 2a to 2e; on the base build the same steps plot both and lose them).
- The mode ended by another mode: Direct Plot with A and B queued, then Outputs > To Be
  Saved: the queue is plotted, the outputs mode comes up, its Escape leaves the plot's
  colours (issue 1906's rule). With the queue emptied by a rectangle first: nothing is
  plotted, no viewer, and after the second mode's Escape NW is back (`pC_plot.tcl` I1a,
  I1b). Ctrl-4 again with the queue emptied: clean (I2, first line).
- A viewer that already shows strips (two strips, one undone plot on the redo side, one
  bold trace): after a pick taken back and Escape, after the same rectangle twice and
  Escape, in multi- and single-plot, and with a second tab shown: strips, traces, tabs,
  undo and redo depth, the canvas' graph count and the bold set are the same
  (`pC_viewer.tcl` Vi, Vii, Viv, Vv, Vvi, Vvii). Every net refused in single-plot: the
  same.
- A rectangle while the bus dialog of an earlier one is open: the dialog holds the grab
  (`grab current` answers the dialog); a press, drag and release on the canvas meanwhile
  change nothing, and OK then queues the bus' bits (`pC_tab.tcl` B1).
- The ASE-L window closed after a take-back emptied the queue: the mode's records go, the
  canvas is given back, NW is back, no viewer (`pC_tab.tcl` C1).

Findings (graded as CREW_BRIEF.md defines):

1. **should** — Ctrl-4 pressed again while Direct Plot is up WITH picks queued puts the
   new mode on the Waveform Viewer's canvas. The end of the first mode plots, the plot
   leaves the viewer's window as the current one, and `ase::ui::select_on_design` (called
   with `do_raise` 0 by `ase::direct_plot_for_current`) then asks `ase::ui::sod_canvas`:
   the mode is seized on `.x1.drw`. On the schematic Escape does nothing, a click picks
   nothing, and the plot's colours are not set aside. With the viewer closed or open
   before; base build the same (`pC_reenter.base.log`), so it is not this change, but it
   is the plan's "the mode ended by another mode instead of Esc". Probe `pC_reenter.tcl`.
   Cure tried in the copy (`cure_reentry.patch`, four lines in `select_on_design`: note
   the current window before `sod_end`, switch back to it after): the mode comes up on
   `.drw`, nothing is coloured, a real Escape ends it (`pC_reenter.cure.log`).
2. **should** — after a Direct Plot of which every net is refused under multi-plot, the
   viewer's bold traces are gone. Strips, traces, tabs, undo and redo depth are as before;
   the bold set `{{0 0 1}}` reads `{}` (`pC_viewer.tcl` Viii, `pC_viewer.new.log`).
   `wviewer::plot_undo_back` calls `wave_hilight_clear_set`. Single-plot keeps the set.
   The base build has no such call (it left two empty strips there, by the fix agent's
   measurement; I did not read its bold set). Cure tried in the copy
   (`cure_bold.patch`: `plot_undo_open` notes the set, `plot_undo_back` puts it back
   before `state_apply`): Viii reads the same before and after, the suite still 23 checks
   (`pC_viewer.cure.log`). I read the set the viewer keeps, not the pixels.
3. **should** — no row holds that a PARTLY refused plot keeps what it drew (break V9
   above, five suites green). A row: one net the results hold and one they do not, in
   single-plot; the trace is there, the plot is one undo step, the answer is 1.
4. **note** — three more guards no row holds: V2 (a script's call with an empty queue and
   an unreadable picked file must not close the viewer), V7 (no `already queued` line per
   picked bit from a rectangle), V6 (redundant, could go).
5. **note** — two tabs on one design: the picks' colours are per window. A tab opened on
   the same design while A and B are picked shows neither; a rectangle there says "2
   picked already" and colours them there (the rule of a mark gone from the sheet); a
   take-back in the first tab then leaves them coloured in the second until the mode ends,
   where both tabs get the highlights that stood. The click does the same on the base
   build (`pC_tab2.base.log` 1a to 1d), so it is issue 1903's, not the rectangle's. Probes
   `pC_tab.tcl` T1 to T7, `pC_tab2.tcl`. Opening the second tab needs the user's OK on
   "already open" (the probe stands in for it).
6. **note** — the ASE-L window closed while traces are queued: the CIW says "2 trace(s)
   queued" and then the error "cannot open the waveform viewer for <session>"; the
   highlights that stood come back and the canvas is given back. The base build says the
   same (`pC_tab.base.log` C2). With the queue emptied first the new sentence is said,
   whose cure "(click a net and press ESC to plot it)" speaks of a session that is gone.
7. **note** — a decision that is the user's, not taken: in To Be Saved a rectangle (and a
   click, since issue 1903) over a net whose row carries Plot and Save takes Save off and
   leaves the row with Plot alone (`pC_out.tcl` S2, Q2); PLAN.md's "the rows are gone"
   holds for a row with Save alone. Drawn again, the row is whole again under its name.
   And a row taken back in one mode and picked again in the NEXT mode comes back without
   its name (`pC_cue.tcl` K5 to K7: `vb` becomes an unnamed row).

## D. The two defects beside the stage

(a) **Real; should.** Under multi-plot a partly refused plot leaves one empty strip per
refused net. By the real gesture: Ctrl-4, a rectangle round NV and NW (not in the results),
a click on A, Escape: strips `{v(a) {} {}}` (`pC_viewer.tcl` Vviii). Through the viewer's
landing code called as the Signal Browser and the Calculator call it,
`wviewer::plot_signals $K {v(nosuch) v(b)}`: `{v(b) {} v(a)}`; through `dp_finish` with
three nets of which two are refused, on a tab that already had one empty strip: one empty
strip more (`pD_a.tcl` a1, a2). Single-plot does not make it (a3). How a user meets it:
multi-plot, and a rectangle (issue 1902, now 1907) over several nets of which the run saved
only some — the rectangle makes it an everyday case, and the picture is the user's own
complaint of 1908, an empty strip. Smallest cure: in `wviewer::plot_signals`, after the
loop over the nets, when some but not all were refused, take out again the strips THIS call
made that hold no trace. `wviewer::plot_sites` has to answer where it put its new strips (a
reused empty strip must stay), then `wviewer::remove_graphs`, the target index, the bold
set (`wviewer::wavehl_after_strip_removal`) and one `wviewer::regenerate`: about fifteen
lines in code three doors share. Not tried: it is not a few lines.

(b) **Real as a fact of the table, on the base build, and the editor's own; note.**
`propagate_hilights()` in `src/hilight.c`, in its clear arm for a net label or a pin,
resets the instance's colour and leaves its row; `there_are_hilights()` then keeps
`hilight_nets` at 1. Measured (`plabel.new.log`, `pD_b.tcl`, `pD_b2.tcl`, base and clone
alike): after a take-back of A the table holds `{  l1} -4` and `{  l7} -4`, nothing is
coloured, `xschem get hilight_nets` answers 1. How a user meets it: NOT by pick, take back,
Escape — the mode's end puts the snapshot of its entry back, the table is empty again and
the next Ctrl-4 says nothing about highlights (`pD_b.tcl` b3, b4; the fix agent's receipt
says otherwise). It is met through the editor's own highlight and unhighlight of a labelled
wire (`xschem hilight`, `xschem unhilight` on the selected wire): two label rows stay, and
the next Ctrl-4 says "the highlights that were on the schematic are set aside" with nothing
coloured on the sheet (`pD_b2.tcl` e1, e2, base and clone). Inside a mode a stale row also
keeps its old value when its net is picked again in another colour (`pD_b.tcl` b7: net A
-5, its labels' rows -4); the label is drawn from the net's entry, I did not look at
pixels. Cure tried in the copy (`cure_b_hilight.patch`, one statement: the clear arm also
deletes the instance's row): rebuilt with no new warning; `plabel`, `pD_b`, `pD_b2` read
an empty table and `hilight_nets` 0, the sentence is not said, and b7's label rows carry
the net's colour. With it (and the re-entry cure) in the copy, display arm:
test_sod_take_back_1903 35, test_sod_colours_1906 47, test_sod_rect_toggle_1907 23 (17
without a display), test_sod_rect_1902 52, test_pin_marker_1724 151 (81),
test_wave_hilight 196, test_ase_hier_plot_0168 31, test_cmdmode_descend_0201 130, all
PASS (`cure.suites.out`). It is a change to the editor's own propagation, so every suite
that reads highlights after an unhighlight is in its reach; I ran only those nine.

## State of the throwaway copy

`/home/analog/gopax` differs from the clone by the three cures only (`src/hilight.c`,
rebuilt; `src/ase_window.tcl`; `src/wave_viewer.tcl`), each kept as a patch against the
clone in `/home/analog/gbs/A/verify/cure_*.patch`. `breaks2.py none` puts its two Tcl files
back to the clone's.

## Not measured

- The picture: no pixel was looked at (the rectangle over picked and unpicked nets, the
  bold trace after cure 2, a label's colour after (b)). The `:0` run is forbidden here.
- Whether the viewer is raised or keeps its stacking after a Direct Plot that plots
  nothing; only its model, its history and its toplevel count were read.
- The tabbed interface OFF (every probe ran with tabs), a read-only session, the second
  undo engine, the difference flavour (the fix agent's reading of it was not re-driven).
- The first run of `pC_plot.tcl` hung at its second-window step on the editor's "already
  open" box and was ended by its own `timeout 400`; its steps I1 to I3 stand in
  `pC_plot.new.log`, and the second window and the window close were then driven by
  `pC_tab.tcl`.
- Break V2 against the suites that call `dp_finish` with an empty queue; break V9 against
  more than the five suites named.
- Defect (a) with a real simulator run (the fix agent's `p1908c.tcl` was not re-run; the
  fixture's hand-written results show the same).
- Seven autosave files are in the clone as ignored files (`git status --short --ignored |
  /usr/bin/grep '~'`), dated 14:46 to 16:48, before my start at 19:06; none is mine and I
  left them.
