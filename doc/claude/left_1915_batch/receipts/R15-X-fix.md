# R15-X: a waveform selected in a strip of the Waveforms window is taken to the schematic with Shift-E (issue 2335)

Item X of the fourth batch of the twelfth round (card 608 of the live decisions page). The key is
the user's ruling of 15 December (`/home/analog/gbs15/R15/rulings15_X_user.md`); everything else is
the driver's recommendation on that card, built as written. Copy `/home/analog/g15x` at
`951c1c84a`, nothing committed. Probes, runs and the rehearsal: `/home/analog/gbs15/R15/X/`
(`probe/`, `runs/`, `reh/`). Issue file:
`doc/claude/issues/2335-a-waveform-selected-in-the-waveforms-window-is-taken-to-the-schematic-with-shift-e.md`.

Procs CHANGED in `src/wave_viewer.tcl` (both passes): `wviewer::browser_descend_at` (the key's
door: over the strips `wviewer::strips_to_schematic`), `wviewer::trace_menu_build` (the entry,
with and without its key), `wviewer::build_menubar` (the View entry's key, command and comment),
`wviewer::install_default_binds` (the tree's tag bound beside the strips'), `wviewer::browser_build`
(the tree's tag in place of its own binding), `wviewer::browser_descend_to` (hands the path on),
`wviewer::hier_walk` (step 0 and its header), `wviewer::status_note`, `wviewer::status_refresh`
and `wviewer::keep_selected_strips` (the hold).
Procs ADDED there: `wviewer::wave_sch_clip_len`, `wviewer::wave_sch_clip`, `wviewer::wave_sch_msg`,
`wviewer::wave_sch_kinds`, `wviewer::wave_sch_names`, `wviewer::wave_sch_target`,
`wviewer::wave_sch_net`, `wviewer::wave_sch_device`, `wviewer::wave_sch_reach`,
`wviewer::wave_sch_at`, `wviewer::wave_sch_tell`, `wviewer::wave_sch_before`,
`wviewer::wave_sch_restore`, `wviewer::wave_sch_selected`, `wviewer::wave_sch_go`,
`wviewer::waves_to_schematic`, `wviewer::strips_to_schematic`, `wviewer::trace_sch_is_key`,
`wviewer::trace_to_schematic`, `wviewer::browser_descend_path`, `wviewer::browser_tree_tag`,
`wviewer::status_hold_ms`.
No C file changed; nothing was built.

## What is built

### Today, measured first (the copy before any change; `probe/p1.tcl`, `probe/p1.out`, a private display)

The fixture of the probes is the one the suite now uses (`tests/headless/fixtures/wvsel2335`).

- **Shift-E over the strips with a waveform selected by a click** (`v(x1.x2.net5)`, the Signal
  Browser closed): the design window did not move, nothing was highlighted, nothing was said. The
  binding was `wviewer::browser_descend_at %W; break`, which read the Signal Browser's row.
- **Measure 1, the senders.** `xschem hilight_netname VB_N` on the design's sheet with the viewer
  open: the strips held `1 1` waveforms before and `1 1` after; the same after a highlight by hand
  (`xschem hilight` on the selected wire). A highlight by name plots nothing, so the command holds
  nothing back. Band X2335-S counts the waveforms before and after the key, and around the
  engine's own highlight by name.
- **Measure 2, the names.** `xschem nets` on the sheet of X1 answers `A VB_N #net1 {D[3:0]} Sig
  SIG 0`. The highlight by name takes only the sheet's spelling: `vb_n` 0, `VB_N` 1; `net1` 0,
  `#net1` 1; `d[3]` 0, `D[3]` 1 (that bit alone is lit), `D[3:0]` 1 (all four bits); `a` 0, `A` 1;
  `sig` 0, `Sig` 1 (`probe/p1.out`, `probe/p4.out`). What each name does now:

  | the waveform | the walk | the highlight |
  |---|---|---|
  | `v(x1.vb_n)` (the sheet's `VB_N`) | to X1 | `VB_N` |
  | `v(x1.net1)` (named by the netlister) | to X1 | `#net1` |
  | `v(x1.d[3])` (a bit of the bus `D[3:0]`) | to X1 | the bit `D[3]` |
  | `v(vin)` (the top level) | up to the top, or nothing | `Vin` |
  | `v(x1.a)` (a pin, seen from inside) | to X1 | `A` on X1's sheet |
  | a pin seen from outside (the simulator names it by the net above) | to that level | the net above |
  | `i(x1.x2.r1.p)` (a path that ends in a device) | stays on X1.X2, R1 selected | none: the row's sentence |
  | `@r.x1.r1[i]` (a device's value, listed at its level) | to X1 | none: a sentence says so |
  | `v(x1.sig)` where the sheet has `Sig` and `SIG` | to X1 and back | none: the sentence |
  | `v(x1.nosuch)` | to X1 and back | none: the sentence |
- **Measure 3.** Which window: `ase::ui::design_window` (the door of Session > `Design Window`)
  takes the first window in the order of `xschem windows` that SHOWS the design's top sheet, else
  the first that has descended from it; read in `ase::ui::raise_design_editor`, not driven with
  two windows (a gap). Unsaved edits two levels down, DRIVEN (`probe/p2.tcl`, `probe/p2.out`, a
  copy of the fixture in my folder, the editor's question answered by a stand-in): the walk's way
  up is the editor's `go_back`, which asks `Schematic "wsel_leaf" has unsaved changes. Save
  changes to this cell before returning to the upper level?`. Answered Cancel: the level and the
  edit stay, the command said `Show in Schematic: no way to the top level: could not ascend from
  X1.X2; the sheet stays at X1.X2` (that day's words; now `save or drop the sheet's edits first`,
  band X2335-A). Answered No: the edit is dropped as that question says, the walk goes on, and
  the net Vin is highlighted at the top level. No file changed in either case. The
  command asks nothing new.
- **Measure 4.** What is highlighted before stays: a choice (below).
- A design that is in no window is opened by that door read-only with no question, into the empty
  main window (`probe/p1.out`) or, where that window holds another sheet, into a new tab
  (`probe/p4.out`; the suite's start has tabs on).

### What changed

(Brought to the state after the repair pass of 16 December; what that pass changed is in its own
section at the end.)

`wviewer::browser_descend_at` is the proc both Shift-E bindings call (the `WaveViewer` tag's and
the Signal Browser tree's tag's). When its window is a viewer canvas it calls
`wviewer::strips_to_schematic`: the waveforms selected in the tab in view
(`wviewer::wave_sch_selected`: the loan of `wviewer::keep_selected_strips`) go to
`wviewer::waves_to_schematic`; with none selected it goes on to the Signal Browser's row; with
neither it says one sentence. From the tree it is the Signal Browser's row as before.

`wviewer::waves_to_schematic`:
1. reads what each waveform names off its expression and the names of its results file
   (`wviewer::wave_sch_target`, `wviewer::wave_sch_names`): a net (`v(...)`, a bare word the file
   holds as a voltage, a signal of a digital file), a current (its device), a level (a device's
   value), or nothing of the design (several signals, a Calculator result with an X of its own,
   the sweep, a computed vector). Refusals known here are said before any window is touched;
2. reads the screen (`wviewer::wave_sch_before`) and runs the rest inside `wviewer::unlogged`
   (`wviewer::wave_sch_go`): the design window made current (`wviewer::wave_sch_reach`:
   `ase::ui::design_window <key> stay`, the switch read back on the entry of `xschem windows` of
   the window that is current, `wviewer::hier_origin_ok`);
3. walks with `wviewer::hier_walk <path> 1 1`, the Signal Browser's walk with its device ending
   and its way back;
4. finds every net in the sheet's spelling (`wviewer::wave_sch_net`) and every current's device
   (`wviewer::wave_sch_device`) before any is marked; one that is not there walks back to the
   start, puts the view back and says its sentence;
5. highlights (`xschem hilight_netname`, read back with `xschem netname_hilighted`), selects a
   current's device, brings the window to the front (`raise_activate_toplevel`, as the row's
   descend) and says one sentence; what was done is one line of the session log
   (`wviewer::waves_to_schematic <session> <waveforms>`), a refusal writes none.

A refusal after step 2 puts the screen back as it was read (`wviewer::wave_sch_restore`).

The sentences are `wviewer::wave_sch_msg`'s, by kind; the issue file's table lists them. The
Command window's line begins `wviewer: Show in Schematic: ` and has the names whole and what the
walk said behind the sentence; the status line's begins `Schematic: ` and has long names
clipped.

Menus and papers: `Show in Schematic` on the waveform's right-click menu
(`wviewer::trace_menu_build`, between `Move to Separate Strip` and the separator before `Delete
Trace`), written with `Shift+E` where it takes what the key takes; View > `Descend to here`
writes `Shift+E` and calls the key's command; `src/cadence_style_rc` lists "Shift-E INSIDE the
waveform viewer" after the block of `e`, with the two pairs of commented lines for `WaveViewer`
and `WaveBrowserTree`; the guide (`doc/waveform_viewer_guide.html`) writes the key `Shift`+`E` in
its three places and describes the function in the key's row; the tip
`wave-selected-to-schematic` (multiple choice, topic `Walks in the hierarchy`, which held one
question).

### The rows, and how each was seen red

New suite `tests/headless/test_wave_selected_to_schematic_2335.tcl`, in both lists
(`check_lists.tcl`: no duplicate, `test_no_untitled_litter` last, the quiz bank complete).
The click and the key of the suite are events sent through the window's own bindings (`event
generate` on the viewer's plot with the keyboard there: a press, a release, the pointer moved
first); the key and the pointer of the X server itself are in the rehearsal below.

| band | what it reads | rows as built | on the base |
|---|---|---|---|
| X2335-P | pure: what a waveform names (net, level, refusal) | 11 | all red: `invalid command name "wviewer::wave_sch_target"` |
| X2335-N | the sheet's spelling of a net, on the fixture | 16 | 13 red: `invalid command name "wviewer::wave_sch_net"`; 3 green: the fixture loads, and the two rows of the ENGINE's own answers (why the spelling is looked for; a bit lit alone) |
| X2335-M | the menus', the guide's and the key file's text | 5 | read the tree's text files, so red was taken on copies of the files at `951c1c84a` (`base_text/m_rows.tcl`): M1 `0 1` (now `1 0`), M2 `0` (`1`), M3 `0 3 0` (`3 0 1`), M4 `0 0 0` (`1 1 1`); M5 (the plain key `e` listed as before) is a control, green on both |
| X2335-K | a click, then Shift-E, the design in no window | 9 | 3 fixture rows green; the key's row red (no window holds the design, level and highlight empty); the sentence's row red; the row "no wire selected" green because nothing happened; then the band stopped at the missing design window (`bad window path name "?"`), which is the red of its last three rows |
| X2335-S | a highlight by name plots nothing | 2 | the count around the key green (a control: nothing was done); the engine's highlight red because the design was never opened |
| X2335-C | each name's road (`VB_N`, `#net1`, `D[3]`, `A`, `Vin`; the top level from the top) | 6 | all red: the sheet did not move, nothing highlighted |
| X2335-U | the keyboard left in the schematic window, the pointer in the plot | 1 | red: the band stopped at the missing design window |
| X2335-V | two waveforms of one level; of two levels | 3 | the click and Ctrl+click row green (a fixture row); the other two red |
| X2335-D | a device's current; a device's value | 2 | both red |
| X2335-R | the refusals, one row each (six) | 6 | all red: no sentence |
| X2335-E | the right-click entry; plain `e`; no waveform selected; the Signal Browser's row; both | 7 | 6 red (no entry `Show in Schematic`; the rows after it stand on a sheet that was never opened); "no error in the background" green (a control) |
| X2335-L | the session log (`--logdir`) | 2 | both red |

Base run: the viewer's file at `951c1c84a` through a share folder of my own
(`XSCHEM_SHAREDIR=/home/analog/gbs15/R15/X/base_share`), every row printed:
`runs/full.base.out` (`RESULT: 53 FAILED (15 passed)`); as built `runs/full.now.out`
(`OVERALL: ok (70 checks)`).

### What ran, with the verdict lines

All through `tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`, one at a
time behind the guard (`runs/chain.sh`, `runs/summary.txt`). The last state:

```
15:51:37 nogui  test_wave_selected_to_schematic_2335  RESULT: ALL PASS (32 checks)
15:51:42 disp   test_wave_selected_to_schematic_2335  RESULT: ALL PASS (68 checks)
15:51:48 logdir test_wave_selected_to_schematic_2335  RESULT: ALL PASS (70 checks)
15:51:58 nogui  test_issue_stamp                      RESULT: ALL PASS (102 checks)
15:52:10 nogui  test_startup_quiz                     RESULT: ALL PASS (809 checks)
15:35:32 disp   test_wave_selected_to_schematic_2335 base  RESULT: 51 FAILED (15 passed)
```

The family and the fences, all `RESULT: ALL PASS` (checks, no-display arm / display arm):
`test_wave_grid` 525 / 782 · `test_wave_sigbrowser_i11` 50 / 74 · `test_wave_trace_menu` 71 / 408 ·
`test_wave_sigbrowser` 154 / 373 · `test_wave_subwindows` 302 / 610 · `test_wave_viewer` 59 / 538 ·
`test_wave_sigbrowser_keys` 25 / 49 · `test_wave_sigbrowser_i12` 40 / 126 · `test_wave_modes` 212 / - ·
`test_home_isolation` 123 / - · `test_registered_banner_1626` 10 / - · `test_ase_saved_results_1705`
85 / - · `test_no_untitled_litter` 30 / - · display arm only: `test_wave_keep_selected_2161` 84,
`test_wave_sigbrowser_2pane` 108, `test_wave_sigbrowser_panes` 115, `test_wave_sigbrowser_digital`
82, `test_wave_sigbrowser_sea` 79, `test_wave_sigbrowser_0312` 69, `test_wave_split_strip` 223,
`test_wave_overlay_latest_1780` 801, `test_wave_axis_undo_and_follow_1971` 68,
`test_wave_split_keeps_axis_kind_1942` 79, `test_selection_dim_1769` 92.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Reds on the way, each cured: `test_startup_quiz` A9 (my explanation was 435 characters, the
budget is 420: shortened to 400); my own suite's first runs (the bus written `D[3..0]` expands to
`D3..D0` in this xschem: the fixture writes `D[3:0]` and a bit is highlighted as a bit; with tabs
the design's window path is no widget: the row uses the canvas; two long refusals did not stand
beside the pointer's read-out: shortened, and the rows read the status line with the pointer off
the plot; the row "opened read-only" read the mode at the level reached, which is a descend's own
mode: it now reads the level reached against the `descend_readonly` setting and the top level,
walked back to, for the door's read-only).
Not run: the full regression (the driver's), `test_wave_markers` (the tree's known time-out,
issue 1488).

### In the user's form (rehearsal, the X server's own keys and pointer)

`reh/run.sh` (the round's rehearsal runner with my folder and tree): the card's terminal line as
typed in a throwaway HOME with a copy of the user's settings, the tree's `gated_xschem.sh` on a
private Xvfb with openbox, the steps typed by `reh/sc/x1.tcl` through the X test extension. Both
sizes, the whole card, `0 probe errors`: `reh/logs/x1_1366.txt` (1366x768), `reh/logs/x1_1920.txt`
(1920x1080); pictures `reh/shots/x1_{1366,1920}_{selected,shiftE,menu,entry}.png`.

- After Load State and the run the Waveforms window holds seven strips; the state's
  `v(x1.net3)` is in strip 6. The state's other waveform, `v(x1.x1.net6)`, has NO curve: the
  results of this design hold no such vector (two levels down the run writes `g1 g2 net1 net2
  net3 net4 sp start_n`). So the card draws a net two levels down with Graph > `Add Trace...`
  (finding F2).
- Add Trace: the form 954x445, whole on the screen at both sizes, the keyboard in `Expression:`;
  `v(x1.x1.g1)` typed, Enter: the form goes, the waveform is the second of strip 7.
- A click on its curve: selected `{6 1}`, the keyboard in the plot. Shift-E, the pointer still
  over the plot: the schematic window in front, title `xschem [3] - bandgap_opamp.sch
  (read-only)`, level `x1.x1.`, highlighted `x1.x1.G1`, nothing selected; the Waveforms window's
  status line `Plot: multi    Show in Schematic: highlighted net G1 at x1.x1` (in view; the text
  needs 512 of 683 pixels at the small size); Command window `wviewer: Show in Schematic:
  highlighted net G1 at x1.x1`. The strips hold what they held.
- One key further on (not a step of the card): Delete typed in the schematic window: wires 68
  before, 68 after, nothing selected, the sheet read-only.
- At 1366x768 the schematic window of this bench (saved 1307x1040) then lies over the WHOLE
  Waveforms window: no place of its title bar is free; Alt+Tab brought it forward. At 1920x1080
  its title bar was free and a click on it brought it forward.
- A right-click on the curve of `v(x1.net3)`: the menu `v(x1.net3)`, `Move to Separate Strip`,
  `Show in Schematic` (with `Shift+E` beside it), `Delete Trace`, whole on the screen. The entry
  picked: the schematic window in front, `bandgap.sch (read-only)`, level `x1.`, highlighted
  `x1.net3`, nothing selected; status line `Plot: multi    Show in Schematic: highlighted net
  #net3 at x1`.
- File > `Quit Xschem`: no question, exit 0. The tree's `git status` the same before and after;
  no autosave file under `sky130A`.

### States beside the item

Driven, by a row or a probe: the design in no window (K); the design open two levels down, one
level down, at the top (C, U, D, R); the keyboard in the schematic window and the pointer in the
plot (U); a net already highlighted on the sheet (V: it stays); two waveforms of one level and of
two (V); every refusal with the sheet two levels down (R); a Waveforms window of a session with
no design, beside another session's design window (R); a design window opened on an ancestor
(R); the entry on a selected and on an unselected waveform (E); the Signal Browser closed, and
open with a row selected, with and without a waveform selected (E); the plain key `e` (E); the
session log (L); unsaved edits below, Cancel and No (probe p2); the user's settings (Cadence key
file, `descend_readonly` on) and the user's bench at two screen sizes (rehearsal).
Not driven: see the gaps.

## LOOK CARD

Card 608, issue 2335. (The card as the closing read corrected it, `/home/analog/gbs15/driver/verify15_X2.md`,
with step 8 added by the last pass; the repair pass after the join read put a net of the top sheet FIRST and
a key right after a press, steps 3 to 5.) At the root of the tree, in a terminal:

```
./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent
```

1. `Close` the Tip of the day. In the schematic window: Tools > `Launch ASE-L`.
2. In the ASE-L window: Session > `Load State`, click `ngspice_state1`, `OK`. The Waveforms window comes up.
   Then Simulation > `Netlist and Run`; wait for `Status: Ready` (about 7 s).
3. The FIRST press, on a net of the top sheet: in the Waveforms window click the curve of the first strip's
   waveform with the left button (SEE: it is drawn bold) and, with the pointer still over the strips, press
   Shift-E. SEE: the schematic window comes to the front on `tb_bandgap.sch` with that net highlighted and no
   wire selected; the status line of the Waveforms window reads `Schematic: net <its name> highlighted at the
   top level`.
4. Bring the Waveforms window back to the front (its title bar; at 1366x768 the schematic window lies over all
   of it: Alt+Tab or the task bar). Click the curve of `v(x1.net3)` and press Shift-E. SEE: the schematic
   window comes to the front on `bandgap.sch` (inside the block X1) with the net `#net3` highlighted; the
   Command window holds `wviewer: Show in Schematic: net #net3 highlighted at x1`; the status line of the
   Waveforms window reads `Schematic: net #net3 highlighted at x1`.
5. A key right after the press, with NO click on the schematic: press Ctrl-e. SEE: the schematic goes back
   up to `tb_bandgap.sch`. (`f` is taken too, but the press has already fitted the sheet, so nothing moves.)
6. Bring the Waveforms window back: Graph > `Add Trace...`. In `Expression:` type `v(x1.x1.g1)` and press
   Enter. SEE: the form goes; the last strip holds a second waveform, `v(x1.x1.g1)`, a net two blocks down.
   Click that waveform's curve and press Shift-E. SEE: the schematic window in front on `bandgap_opamp.sch`
   (the block X1 inside the block X1) with the net `G1` highlighted; the status line of the Waveforms window
   reads `Schematic: net G1 highlighted at x1.x1`.
7. Bring the Waveforms window back. Right-click the curve of `v(x1.net3)`. SEE: a menu headed `v(x1.net3)`
   with `Move to Separate Strip`, `Show in Schematic` (no key beside it: this waveform is not the selected
   one) and `Delete Trace`. Pick `Show in Schematic`. SEE: the schematic window comes to the front one level
   up, on `bandgap.sch`, with the net `#net3` highlighted.
8. Also try, if you wish: bring the Waveforms window back; Graph > `Add Trace...`, type `i(x1.xq1:b)` (the base
   current of a transistor, as this bench's results write it) and press Enter; click that waveform's curve and
   press Shift-E. SEE: the schematic window on `bandgap.sch` with the transistor `Q1` selected; the status line
   of the Waveforms window reads `Schematic: device Q1 selected at x1`.
9. Also try, if you wish: bring the Waveforms window back, click a waveform, press the plain key `e`. SEE:
   nothing goes to the schematic (it is Graph > `Delete Empty Strips`).
10. File > `Quit Xschem` in the schematic window. No question is asked.

Steps 1 to 5 are as the repair pass after the join read pressed them at 1920x1080 with the X server's own
pointer and keys (`reh/sc/x3.tcl`, the records named in that pass's section below: the first press on the first
strip's waveform, the press on `v(x1.net3)`, then `f` and Ctrl-e with no click). Steps 6 and 7 are the earlier
card's steps 3 to 6 in another order (pressed by the closing read's rehearsals at 1366x768 and 1920x1080);
step 8 (the name `Q1` is read off that read's finding) and steps 9 and 10 are read, not rehearsed in this
order: the look-card pass rehearses the card. The pictures are off screen; the look on the user's own screen
is the user's.

## Decisions that are the user's

The card's two open options:
- **O1 a highlight, or the wires selected.** Built: the net is highlighted (the card's
  recommendation; the brief: "not its wires selected"). The other: the net's wires selected, as
  the user's word was; a Delete or a move typed next would then act on them.
- **O2 over the strips with no waveform selected.** Built: the Signal Browser's row, as before
  (the user's ruling, point 1 of `rulings15_X_user.md`, names it); with no row selected either,
  one sentence (card K10 of the repair pass). The other on the card: nothing done and one
  sentence whenever no waveform is selected.

Every choice I made that the card and the ruling do not spell out:
- **O3 View > `Descend to here`.** Built in the first pass: the Signal Browser's row, whatever
  is selected in the strips. Built now (ruling 7 a, card K8): what the key does over the strips,
  so that the key written beside the entry is the entry's own function.
- **O4 highlights that stand on the sheet stay**, and the new net takes the next colour, as a
  highlight by hand does. The others: the sheet cleared first, so that only the waveform's net
  is lit (the colours of a Direct Plot would go); the net lit in its waveform's own colour.
- **O5 the right-click entry takes all selected waveforms when the one under the pointer is
  among them, else that one alone** (the menu's heading names it); the key is written beside
  the entry only where it takes what the key takes (ruling 7 b, card K9). The other: always the
  selected ones (the brief's words "for the waveforms selected").
- **O6 a current through a source and a device's value listed at a level** (`i(v1)`,
  `@r.x1.r1[i]`). Built in the first pass: the sheet of that level, nothing marked. Built now
  (ruling 2 c, card K3): the source of a current is selected on its sheet; a device's value
  still goes to its level with nothing marked, one sentence.
- **O7 a waveform of another results file is walked in the session's design**, as a row of the
  Signal Browser's other-file pane is today; refused is only a Waveforms window with no design
  to go to, and a level or a net the design does not have; the Command window's sentence names
  the file (ruling 12, card K14). The other: every waveform that is not of the session's own
  results file refused.
- **O8 a bit of a bus is highlighted as that bit** (the engine's highlight by name takes one
  bit, measured), found through the engine's own expansion of the bus's label. The other: the
  whole bus.
- **O9 a design window on the screen is brought to the front only when something was shown**; a
  refusal leaves the screen as it was before the press (ruling 4, card K4: the tab, the window
  in front, the keyboard, a minimized window; the row's descend raises before it knows).
- **O10 the entry's name `Show in Schematic`** and the first words of the Command window's
  sentences; the status line's sentences begin `Schematic: ` (card K6). Other: `Descend to Net`,
  `Go to Schematic`.
- **O11 two nets of the sheet that differ only in case, and neither spelled as the results file
  spells it: none is highlighted, one sentence.** The other: both.
- **O12 the view is not moved to the net**: the sheet is shown whole, as a descend shows it. The
  other: the view taken to the highlighted net.
- **O13 the level reached keeps the mode any descend gives it** (the user's key file turns
  read-only descends on: the rehearsal's sheets were read-only); only the design this command
  opens is opened read-only, by the session's own door.
- CONFIRM, one line each: the sentences' wording (above; the issue file's table); the status
  line of the Waveforms window carries the sentence of a press that was done too; one line of
  the session log for a press that was done, none for a refusal; the walk's own clearing of the
  selection is kept; the example key of the key file's second line is Shift-G (free in the
  viewer).

## Gaps I know of

- The suite's click goes through the window's bindings (`event generate`), and so does its key
  in every band but X2335-X, which presses the X server's own key; the X server's own pointer
  was used in the first pass's rehearsal only (two starts, one bench).
- Not driven: the design in two windows or two tabs (which one is taken is read in
  `ase::ui::raise_design_editor`, see F1); a run under way; a viewer with several tabs or
  SubWins (the command reads the tab in view); the session log's line given again in a FRESH
  xschem (band X2335-L gives it again in the same start, with the Waveforms window current); a
  Calculator result and a signal of a digital results file as waveforms on the screen (pure
  rows, and the road of a level the design does not have).
- The status line holds a sentence of this command for six seconds over the pointer's read-out
  (`wviewer::status_hold_ms`), then the line's own rule is back (issue 1971: a sentence that
  does not fit beside the read-out gives way to it while the pointer is over a plot). The rows
  read the line right after the press, the pointer over the plot.
- A refusal after the design was opened by this command leaves it open at its top level, in a
  tab that is not in view (band X2335-W).
- A pin's current of a device and a net of the same sheet count as two levels.
- The device ending leaves the device selected with the keyboard in the design window, as from
  the Signal Browser's row: a Delete typed next acts on it where the sheet is editable.
- A bus the sheet writes in a form the label expansion does not take as bits of that name (the
  form `D[3..0]` gives `D3`..`D0`) is not matched to `d[3]`: the sentence for a net the sheet
  does not hold.
- The rows of the two bands that stopped on the base (K's last three, U) were not each seen red:
  the stop itself, at the missing design window, is their red.
- The comment over TG8e in `tests/headless/test_wave_trace_menu.tcl` now says in the present
  what the row reads and why (ruling 14 b).

## Findings

### F1 The Signal Browser's descend can refuse with the design in two windows (older, read, not driven)

`wviewer::browser_descend_to` reads the switch back against the FIRST entry of `xschem windows`
whose sheet or stack holds the design, while the door it calls (`ase::ui::raise_design_editor`)
prefers a window that SHOWS the design's top sheet. With the design in two windows, the first
listed one descended, the door makes the second current and the read-back names the first: `could
not reach the design window`. `wviewer::wave_sch_reach` reads the entry of the window that is
current instead, so the new command does not have it. Not touched (the card: the row's descend
unchanged).

### F2 The user's saved state names a waveform this design does not produce

`ngspice_state1` of `tb_bandgap` plots `v(x1.x1.net6)`; the run writes no such vector, so its
strip has a name and no curve (rehearsal, both sizes). The look card draws `v(x1.x1.g1)` instead.
Nothing of this item; the state is the user's.

### F3 At 1366x768 the design window of this bench covers the whole Waveforms window after the key

The window is saved 1307x1040; raised, it leaves no place of the Waveforms window's title bar
free. The same happens after the Signal Browser's descend. The card says how to get back.

### F4 Two starts of mine ran at once for a few seconds

At 15:27:28 my chain started a suite while a probe of mine (`probe/p3.tcl`, a start without a
display of about one second) started at about 15:27:33: two process trees of mine for those
seconds. After that every start went through one runner or was started alone.

## Join

- `wviewer::browser_descend_at` gains seven lines before its last line; the two binding lines
  (`bind WaveViewer <Key-E> {wviewer::browser_descend_at %W; break}` and the tree's) are unchanged.
- `wviewer::trace_menu_build` gains ONE entry at index 3; rows that read the menu by index were
  turned in the same change: TG7, TG8, TG8e of `tests/headless/test_wave_trace_menu.tcl`
  (`Delete Trace` is at index 5, the menu ends at 5) and `sk_twant` of
  `tests/headless/test_wave_subwindows.tcl`. An item that adds another entry to that menu moves
  them again.
- The View menu's line is `$mb.view add command -label {Descend to here} -accelerator Shift+E \`;
  rows that read it: GH3 of `test_wave_grid` (through the guide's `data-accel="Shift+E"`), BH09 of
  `test_wave_sigbrowser_i11`, BT09 of `test_wave_sigbrowser`, all turned.
- The quiz proof quotes `wviewer::waves_to_schematic $tok $pairs` (a line of
  `wviewer::browser_descend_at`), `-label {Show in Schematic} -accelerator Shift+E` and
  `# bind WaveViewer <Key-E> {break}` of the key file.
- The guide's row of `Key-E` is rewritten; a neighbour that edits 9.1 of the guide meets it.
- `tests/run_regression.tcl`: one line in each list, before `test_no_untitled_litter`.

## What I searched before building (COMMON point 76)

`/usr/bin/grep -rlE 'Descend to here|cross.?prob|Shift-E|waveform.*to the schematic'
doc/claude/issues/` (thirteen files: 0212, 0215, 0217, 0225, 0308, 0315, 0319, 0320, 0321, 0186,
1233, 1724, 1909), none with a mark that the user kept the question; `tests/headless/owed.sh
show` read for the same words: no entry on this subject.

## Files changed

`git -C /home/analog/g15x status --short` (nothing committed):

```
 M doc/waveform_viewer_guide.html
 M src/cadence_style_rc
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_grid.tcl
 M tests/headless/test_wave_keep_selected_2161.tcl
 M tests/headless/test_wave_sigbrowser.tcl
 M tests/headless/test_wave_sigbrowser_0312.tcl
 M tests/headless/test_wave_sigbrowser_i11.tcl
 M tests/headless/test_wave_subwindows.tcl
 M tests/headless/test_wave_trace_menu.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2335-a-waveform-selected-in-the-waveforms-window-is-taken-to-the-schematic-with-shift-e.md
?? doc/claude/left_1915_batch/receipts/R15-X-fix.md
?? tests/headless/fixtures/wvsel2335/
?? tests/headless/test_wave_selected_to_schematic_2335.tcl
```

The fixture folder: `wsel_top.sch`, `wsel_mid.sch`, `wsel_leaf.sch`, `wsel_mid.sym`,
`wsel_leaf.sym` (written by hand, no schematic of the tree saved; the repair pass added one line
to `wsel_top.sch` by hand, the block `x3` named in lower case; the last pass added three lines
to `wsel_mid.sch` by hand, a second resistor that netlists as `XR5` with its two wires).
`NUMBERING.md` not edited.

## About my own runs

- Time: started 14:09:38. The guard held my starts from 14:28:00 to 15:27:27 (the batch's HOLD,
  about 59 minutes); I wrote during it and started nothing.
- Every start was behind `sh /home/analog/gbs15/R15/ok_to_run.sh`, at `nice -n 15 ionice -c 3`,
  with `env -u DISPLAY AUDIT_DISPLAY=private` through `run_suites.sh` or `gated_xschem.sh`, and
  `TMPDIR=/home/analog/t15/x`; one at a time except F4. No `kill`, no build, no commit, no agent
  of mine. Two background tasks of mine that had started nothing were ended with the harness's
  own stop before a detached runner replaced them.
- The rehearsal's throwaway HOME is `/home/analog/gbs15/R15/X/reh/home` (a copy of the round's
  kept settings, its own `.spiceinit`); the user's `~/.xschem` and `~/.spiceinit` were not
  written. The rehearsal ran the simulator through the bench's own launcher, in that HOME.
- `/tmp/Xschem.log*` (read only): newest before my first start `/tmp/Xschem.log.5` of 14 December
  15:29:00; after my last start the newest is `/tmp/Xschem.log.8` of 16 December 15:13:30, a time
  inside the hold, when no start of mine ran. My own session logs were nine files in
  `/home/analog/t15/x`, removed at the end by their names; the folder is empty.
- Autosave files (`*~.sch`, `*~.sym`) in my copy, `tests/headless/.scratch` left out: 0 at the
  start, 0 at the end.
- `/tmp/xschem_emergencysave_*`: none removed. I took no count at the start, so I cannot say how
  many of the folders there are from my starts.
- Not driven in the user's form: the refusals (rows only), the Signal Browser's row after the
  change (rows only), the plain key `e` (a row).

## What the driver must decide

- F1 low: older, the row's descend with the design in two windows; fix or file.
- F2 low: the user's state plots a vector the design lacks; tell the user or leave.
- F3 low: the raised design window covers the Waveforms window at 1366x768; accept or rule.
- F4 low: two of my starts overlapped for seconds at 15:27; nothing to redo that I know of.
- The thirteen choices under "Decisions that are the user's" (O1 and O2 are the card's).

## Repair pass (16 December)

The second reader's report (`/home/analog/gbs15/driver/verify15_X.md`, findings F1 to F14) and
the driver's rulings 1 to 15 (`/home/analog/gbs15/R15/rulings15_X.md`). My files of this pass are
in `/home/analog/gbs15/R15/X/r1/`. No C file changed; the plain key `e`, Ctrl-Alt-V, what the
design window sends for a highlight by hand and the highlights that stand on a sheet are as they
were. The key is the user's ruling and is as it was.

### What is built, ruling by ruling

1. **A bare word is a net's waveform** (F1). `wviewer::wave_sch_target` reads the waveform's
   EXPRESSION, never the name it is shown under; a bare word is the net `v(<word>)` where the
   results file holds that and does not hold the word itself (the sweep and a computed vector
   are held by their own names and stay refused). The file's names and its way of comparing
   them come from `wviewer::wave_sch_names` (the list `wviewer::signal_list_all` has), the
   lookup is `wviewer::name_lookup`.
2. **One signal in an expression is that signal's** (F6, O6). The expression is cut with
   `wviewer::rpn_split` and each word asked of `wviewer::validate_rpn` (an operator, a function
   and a number are no signal): no second reader. One distinct signal: taken; several: `select
   a net's waveform: '<name>' has several`; a word with brackets that is no saved form
   (`ph(x1.vb_n)`): `... is not one`. A current is its device's: a source's (`i(v1)`) is
   selected on its sheet (`wviewer::wave_sch_device`, the rows of `wviewer::hier_device`; taken
   by `wviewer::hier_stay`, the walk's own device ending); a device the sheet does not hold is
   refused after the walk and everything is put back.
3. **One press, one line, and the line replays** (F2). (a) `wviewer::waves_to_schematic` runs
   its door and its walk (`wviewer::wave_sch_go`) inside `wviewer::unlogged`, the scope the
   session log already has for a command that writes its own line (`xschem log_action -suppress
   push|pop`); a done press then writes `wviewer::waves_to_schematic <session> <waveforms>`, a
   refused one no line (its sentence stays a remark). The means itself is not changed. (b) The
   Signal Browser's row: `wviewer::browser_descend_to` resolves the rows and hands the path to
   the new `wviewer::browser_descend_path`, which runs the same door and walk inside the same
   scope and writes `wviewer::browser_descend_path <session> <path>` for a descend that was
   done. (c) see "Measured for ruling 3 (c)" below. (e) Add Trace: not touched.
4. **A refused press leaves the screen as it was** (F3). `wviewer::wave_sch_before` reads the
   window that is current, the tab shown, the window in front, the widget with the keyboard and
   the windows that are minimized, before the press touches a window;
   `wviewer::wave_sch_restore` puts each back after a refusal. The walk's way back also puts the
   view (origin and zoom) back where the walk went away and came back. A tab the press opened
   stays open, out of view. What the model and the file's names know is refused before step
   two. The selection is not put back.
5. **A level in other capitals is the level shown** (F4). `wviewer::hier_walk` answers `already`
   when the target is the path shown by `wviewer::hier_same` (no step, no question, nothing
   touched); it compared letter for letter before. Its header says so, with the limit below.
   The walk's own way back, and this command's, ask for the start letter for letter (a fourth
   argument, `exact`): the first build of this pass had the way back in any case too, and row
   BH51 of `test_wave_sigbrowser_i11.tcl` went red on it (its fixture holds the blocks `X1` and
   `x1` side by side: the way back from `X1` to the start `x1` stayed in `X1`).
6. **The sentences** (F5). Every sentence is in `wviewer::wave_sch_msg` by its kind, the cure
   first; `wviewer::wave_sch_tell` writes it whole to the Command window (`wviewer: Show in
   Schematic: ...` with what the walk said behind it) and short to the status line (`Schematic:
   ...`, names clipped by `wviewer::wave_sch_clip`). `wviewer::status_note` takes a hold: for
   `wviewer::status_hold_ms` the sentence stands over the pointer's read-out, then
   `wviewer::status_refresh` goes back to the line's own rule. `wviewer::keep_selected_strips`
   passes the same hold (its sentence had the same wait for the pointer).
7. **The two menu entries** (F7). View > `Descend to here` calls
   `wviewer::strips_to_schematic`, the key's own command over the strips: the selected
   waveforms, else the Signal Browser's row, else one sentence. The right-click entry is
   written with `Shift+E` only where it takes what the key takes
   (`wviewer::trace_sch_is_key`).
8. **The key file moves the key in both places** (F8). The tree has a binding tag of its own
   (`wviewer::browser_tree_tag`) first in its tags, bound by `wviewer::install_default_binds`
   when nothing else bound it; the per-widget binding is gone. The key file's block gives the
   two pairs of lines side by side and says both are needed.
9. **Caps Lock**: nothing built; one line in the issue file's Limits; card K9 below.
10. **While the viewer cannot be read** (F11): `wviewer::strips_to_schematic` says `try again
    when the other command has ended` and takes nothing; it went on to the Signal Browser's row.
11. **Rows** (F10): band X2335-X presses the real key with `tests/headless/real_keys.py` on the
    private display (the click is a sent event) and skips where band D2306-R skips; no title
    of a row or a helper that sends an event says "real".
12. **A waveform of another results file** (O7): taken as built. The file's tail does not fit
    the status line beside the sentence (row X2335-F measures the sentences without it), so it
    is left out there and stands in the Command window's line, ` (from <file>)`. Band X2335-O
    drives both cases.
13. **The view**: nothing built; one line in the Limits.
14. **Papers and comments**: the issue file (rewritten from "What it does now" on; the stamp's
    `open=` follows its Open list), the guide's row of the key and of the tree's binding, the
    tip's proof (its text was true and is as it was), the key file's block;
    `wviewer::build_menubar`'s comment names rows only; the comment over TG8e says what is true.
15. **Not in this pass**, for the next batch: a walk refused at a block leaves that block
    selected; one press of four right after a run's end did nothing (not reproduced).

### Cards to confirm (each: asked, chosen, the other option, how to undo)

- **K1 a waveform named by a bare word (ruling 1).** Asked: is `vin` in a strip the net Vin.
  Chosen: yes, where the results file holds `v(vin)` and no vector `vin` of its own. The other:
  only a waveform written `v(...)`. Undo: the bare-word branch of `wviewer::wave_sch_target`.
- **K2 an expression of one signal (ruling 2 a).** Asked: is `v(x1.vb_n) 2 *` that net's
  waveform. Chosen: yes, whatever sign, scale or function stands round the one signal; a form
  the viewer cannot answer for (`ph(...)`) is refused as "not one". The other: only a waveform
  that is the signal itself. Undo: the count of signals in `wviewer::wave_sch_target`.
- **K3 a source's current (ruling 2 c, O6).** Asked: what `i(v1)` shows. Chosen: the source
  selected on its sheet, `device V1 selected at the top level`; selected with a net of the
  same level, the net is highlighted and the source selected. The other: the sheet of its
  level only, nothing marked. Undo: the `current` branch of `wviewer::waves_to_schematic`.
- **K4 what a refused press leaves (ruling 4).** Asked: what the screen is after a refusal the
  sheet had to be asked for. Chosen: as before the press (tab, window in front, keyboard, a
  minimized window minimized again, level, view); a design tab the press opened stays open,
  out of view; the selection the walk let go is not put back. The other: the tab the press
  opened closed again. Undo: `wviewer::wave_sch_restore`.
- **K5 the walk at the level shown, in other capitals (ruling 5).** Asked: is `x1` the sheet
  `X1` that is shown. Chosen: yes, for every door of the walk (this command, the Signal
  Browser's row, ASE-L's find): no step, no question. The other: letter for letter, as it
  was. Undo: step 0 of `wviewer::hier_walk`. Its limit is the driver's to rule (below): on a
  sheet that holds two blocks whose names differ only in capitals (`X1` and `x1`), a press for
  `x1` while `X1` is shown stays in `X1`; before, the walk went up and into `x1`.
- **K6 the status line's words (ruling 6).** Asked: what the line says. Chosen: the lead
  `Schematic: `, then the sentence with the cure first; a name longer than twelve characters
  is shown as its two ends round `…`; the Command window keeps `wviewer: Show in Schematic: `
  and the names whole. The others: the entry's whole name as the lead (it takes a third of
  the line at the user's font size); a second line for the sentence. Undo:
  `wviewer::wave_sch_tell`, `wviewer::wave_sch_clip_len`.
- **K7 how long the sentence stands (ruling 6 b).** Asked: when the read-out of the pointer
  comes back. Chosen: at the pointer's next move after six seconds (no timer: with the pointer
  at rest the sentence stays), or at the next sentence; also for `Keep Selected Only`, whose
  sentence waited for the pointer in the same way. The others: until the pointer
  leaves the plot; until the next key. Undo: `wviewer::status_hold_ms`.
- **K8 View > `Descend to here` (ruling 7 a, O3).** Asked: what the entry does. Chosen: what
  the key does over the strips (the selected waveforms, else the Signal Browser's row, else
  one sentence), under its old label. The other: the entry renamed `Show in Schematic`.
  Undo: the entry's `-command` in `wviewer::build_menubar`.
- **K9 the right-click entry (ruling 7 b, O5).** Asked: what it takes and whether it is
  written with the key. Chosen: on a waveform that is one of the selected, and when none is
  selected, what the key takes, written `Shift+E`; on a waveform that is not one of the
  selected, that waveform alone, written without a key. The other: always the selected ones.
  Undo: `wviewer::trace_sch_is_key`, `wviewer::trace_to_schematic`.
- **K10 neither a waveform nor a row selected.** Asked: what the key over the strips and the
  View entry do then. Chosen: one sentence, `select a waveform or a row of the Signal
  Browser` (the key did nothing and said nothing there). The other: silence, as it was.
  Undo: the `either` branch of `wviewer::strips_to_schematic`.
- **K11 the key file's lines (ruling 8).** Asked: how a user moves the key. Chosen: two
  pairs of lines, for `WaveViewer` and for `WaveBrowserTree`, with one sentence saying both
  are needed; the example key is Shift-G as before. The other: the strips' tag put on the
  tree too and one pair of lines (the tree would then take every other key of the strips).
  Undo: the tag in `wviewer::browser_build`.
- **K12 Caps Lock (ruling 9).** Asked: what the plain key does with Caps Lock on. Chosen:
  left as it is, the capital's function, as for every capital key of this window and of the
  editor; one Limits line. The other: the key read with the Shift key's own state. Undo:
  nothing was built.
- **K13 while the viewer cannot be read (ruling 10).** Asked: what the key does then. Chosen:
  `try again when the other command has ended`, nothing taken. The other: the Signal
  Browser's row, as it was. Undo: the `busy` branch of `wviewer::strips_to_schematic`.
- **K14 a waveform of another results file (ruling 12, O7).** Asked: is it taken. Chosen:
  yes, walked in the session's design; the Command window's sentence ends ` (from <file>)`,
  the status line has no room for the file's name. The other: refused with one sentence.
  Undo: the `from` tail of `wviewer::waves_to_schematic`.
- **K15 the view (ruling 13, O12).** Asked: is the view moved to the net. Chosen: no; at the
  level already shown the net may lie outside the part in view, and `f` shows the whole
  sheet. The other: the view taken to the net. Undo: nothing was built.
- **K16 the Signal Browser's row in the session log (ruling 3 b).** Asked: what a descend from
  a row writes. Chosen: one line, `wviewer::browser_descend_path <session> <path>`, in place of
  the door's and the walk's lines. The other: the walk's lines as they were (they do not
  replay from the Waveforms window). Undo: `wviewer::browser_descend_path`.

The first pass's O1, O4, O8, O11 and O13 stand as written. O2, O3, O5, O6, O7, O9, O10 and
O12 are answered by K10, K8, K9, K3, K14, K4, K6 and K15.

### Measured for ruling 3 (c)

The two calls of `wviewer::hier_walk` in `ase::ui::var_find_walk` are reached only from
`ase::ui::var_find` (through `ase::ui::var_find_run`, `ase::ui::var_find_try` and
`ase::ui::var_find_goto`), and that door already holds the session log's scope round the whole
find (`xschem log_action -suppress push` before, `pop` after) and writes one line of its own,
`ase::ui::var_find <session> <next> <name>`. So the walk's lines were never written there, and
the line names the variable, not the row. Read in the source, then measured with that door's
own rows on the `--logdir` arm (`test_ase_find_var_1909`: "F each writes ONE line of its own to
the action log", "F and that line is ALL the log gets: not the load of the design, not the
read-only line, not the descend", "F a replay of `Find in design` ...", "F a replay of `Find
next` goes on from there"): `RESULT: ALL PASS (303 checks)` on the `--logdir` arm; on the display arm 296 checks and seven
`skip:` lines, the rows that need the log. Nothing to cure; `src/ase_window.tcl` is not changed.
Not measured by me: that line given again in a FRESH start of xschem (the rows give it again in
the same start).

### Earlier sentences changed in place

Only where they were no longer true:
- the head's two lists of procs (changed, added);
- the measure about unsaved edits: the sentence of that day is marked as that day's;
- "What changed": rewritten to what is built now;
- "Decisions that are the user's": O2, O3, O5, O6, O7, O9 and O10 say what is built now and
  name the card of this pass;
- "Gaps I know of": the suite's key (band X2335-X presses the real one), what is not driven
  (a minimized design window is driven now), the status line's rule, the tab a refused press
  opened, the comment over TG8e;
- "Files changed": the list as it stands now (three more suites), and the fixture's new line.

Left as the first pass wrote them: the rows' table and the runs of that pass (they are that
pass's record) and the rehearsal. The LOOK CARD was left too in this pass, with two stale
sentences; the last pass replaced it by the card as the closing read corrected it.

### The rows of this pass, and each seen red

The suite `tests/headless/test_wave_selected_to_schematic_2335.tcl` was rewritten: bands P, N, M
(both arms), K, S, C, U, V, D, R, E, B, W, A, F, T, G, O, X (a display) and L (the session log).
Red was taken on the files as they stood before this pass (the first pass's
`src/wave_viewer.tcl` and `src/cadence_style_rc`, kept in `/home/analog/gbs15/R15/X/r1/pre/`): the
suite of this pass run through a share folder that holds those two files
(`XSCHEM_SHAREDIR=/home/analog/gbs15/R15/X/r1/pre_share`, `r1/pre1.out`, every row printed), and
for the rows of band M, which read the tree's own text, the same expressions on the copies
(`r1/m_pre.tcl`, `r1/m_pre.out`).

`r1/pre2.out`: `RESULT: 82 FAILED (44 passed)` (`r1/pre1.out`, one row weaker, 81 and 45); as built
at the end (`r1/now5.out`): `RESULT: ALL PASS (127 checks)`. One row was added after the red run
and has no red of its own: X2335-B "a net and a source's current of one level, selected
together" (it reads a sentence of the issue file that no row read). The rows by ruling, with the red line of each on the files before this pass:

| ruling | row (band, first words) | red on the files before this pass |
|---|---|---|
| 1 | X2335-P "a bare top-level name is the net the file holds as v(<name>)", "a bare name in capitals ...", "a bare hierarchical name", "the net is the EXPRESSION's ...", "the sweep is no net", "a bare word the file does not hold as a voltage is no net" | all red: the proc took no names of the file (`wrong # args`, the pure rows of band P are 29 red of 30) |
| 1 | X2335-B "A WAVEFORM NAMED BY A BARE NET NAME (vin ...)" | `{1 ok X1.X2. 0 {}}`: the sheet did not move, nothing highlighted |
| 2 | X2335-P "one net times a number ...", "one net in dB ...", "one net named twice ...", "one current with its sign turned ...", "a phase is not a net's own waveform ..." | red with the rows of ruling 1 |
| 2 | X2335-B "AN EXPRESSION OF ONE NET (v(x1.vb_n) 2 *)" | `{1 ok {} 0 {}}`: not taken |
| 2 | X2335-B "A SOURCE'S CURRENT (i(v1))" | `... {} {Show in Schematic: at the top level; 'i(v1)' is no net's voltage: nothing highlighted for it}`: nothing selected |
| 2 | X2335-B "a current whose device the sheet of its level does not hold is refused" | `{1 ok X1. 0 ...}`: the sheet left at X1, the view not put back |
| 3 | X2335-L "A PRESS THAT TOOK A WAVEFORM TO THE SCHEMATIC WRITES ONE LINE" | `{{xschem go_back} {xschem go_back} {xschem descend -inst X1} {wviewer::waves_to_schematic ...}}` |
| 3 | X2335-L "THE LINE GIVEN AGAIN with the Waveforms window current" | `{1 0 {} {} 0}`: the first of those lines stopped the replay |
| 3 | X2335-L "a press that was refused after its walk ... writes no line" | `{{xschem go_back} {xschem go_back} {xschem descend -inst X1} {xschem descend -inst X2}}` |
| 3 | X2335-L "THE SIGNAL BROWSER'S ROW ... writes one line too" | `{X1. {{xschem descend -inst X1}}}` |
| 3 | X2335-L "...and that line given again ..." | `{1 {xschem descend -inst: instance not found} {}}` |
| 4 | X2335-W "A REFUSED PRESS LEAVES THE SCREEN AS IT WAS" | before `{.drw .x1 .x1.drw}`, after `{.x2.drw .x1 .x1.drw}`: the design's tab left in view |
| 4 | X2335-W "...the walk went away and came back: ... with the view it had" | `{X1.X2. 0}`: the view not put back |
| 4 | X2335-W "a design window that was minimized is minimized again" | `{ok normal . . {}}`: left on the screen, in front, with the keyboard |
| 4 | X2335-W "a design the press opened in a new tab and was then refused on" | `{{} ok 1 0 .x2.drw {}}`: the screen not as before |
| 5 | X2335-N "THE LEVEL SHOWN, NAMED IN ANOTHER CASE, IS THE LEVEL SHOWN" | `{{ok X1} X1.}`: the walk went up and down again |
| 5 | X2335-A "ON THE NET'S OWN SHEET WITH AN UNSAVED EDIT" | the editor's question was asked: `{Schematic "wsel_mid" has unsaved changes.  Save changes to this cell before returning to the upper level?}` |
| 6 | X2335-F "EVERY SENTENCE OF THE COMMAND FITS THE STATUS LINE" | `{0 1 1 {}}` (`r1/pre2.out`): the sentences are not listed by kind there, so none can be measured; on the first build of this pass the row was red by its measure, `{1 1 {{nosheet 696} {twocase 705} {manydev 688}}}` (`r1/now1.out`), and three sentences were shortened |
| 6 | X2335-F "A REFUSAL IS ON THE STATUS LINE AT ONCE WITH THE POINTER OVER THE PLOT" | `{ok 0 1 1 1}`: the read-out alone, no sentence |
| 6 | X2335-F "the sentence of Keep Selected Only, said by the same road, holds the line" | `invalid command name "wviewer::status_hold_ms"` |
| 7 | X2335-E "View > Descend to here with a waveform selected does what the key does" | `{{Shift+E 0} X1.X2. 0}`: nothing done |
| 7 | X2335-E "...and View > Descend to here, which writes the same key, says the same there" | `{{Shift+E 0} X1.X2. {}}`: nothing said |
| 7 | X2335-E "Show in Schematic on the right-click menu of a waveform that is not the selected one ... writes no key" | `{{Shift+E 1} X1. {1 0}}`: the key written |
| 7 | X2335-M the View entry's command; the entry with and without its key | on the copies: `0 0` (now `1 0`); `1 0` (now `1 1`) |
| 8 | X2335-T "the Signal Browser's tree carries the key's tag first" | `{.x1.wvbrowser.pw.tvf.tv 0 {wviewer::browser_descend_at %W ; break}}`: the widget's own binding |
| 8 | X2335-T "...and in the Signal Browser's tree Shift-E does nothing and Shift-G descends" | `{1 X1. 1 X1.}`: Shift-E still descended in the tree |
| 8 | X2335-M the key file's two pairs of lines; the tree's tag | on the copies: `1 1 1 0 0 0` (now `1 1 1 1 1 1`); `invalid command name "wviewer::browser_tree_tag"` |
| 10 | X2335-G "WHILE THE VIEWER CANNOT BE READ ... takes nothing" | `{ok X1. {} 1 0}`: the Signal Browser's row was taken, no sentence |
| 12 | X2335-O "A WAVEFORM OF ANOTHER RESULTS FILE ..." (no red asked) | `... {Show in Schematic: highlighted net VB_N at X1} 0`: taken, the file not named |

Rows of other suites turned, each to the same strength:
- `test_wave_sigbrowser_i11.tcl`: BH08 reads the tree's tag in `wviewer::browser_build` and the
  tag's binding in `wviewer::install_default_binds` (it read the per-widget binding); BH09 reads
  the View entry's command and that `wviewer::strips_to_schematic` hands a press with no
  waveform selected to `wviewer::browser_descend_here`; BH42 reads the tag first in the tree's
  tags and its binding.
- `test_wave_sigbrowser.tcl`: BT34 and BM35 read the tree's tags with its own tag first.
- `test_wave_grid.tcl`: GH8 counts the guide's rows of per-widget bindings against
  `wviewer::browser_build` (one fewer on both sides: the tree's key is the tag's now), and a new
  row reads the guide's row of the tag against the tag's binding.
- `test_wave_sigbrowser_0312.tcl`: BG07d, the same count.
- `test_wave_keep_selected_2161.tcl`: the row of band N2161-P on a viewer narrower than the
  sentence said "the status line keeps the pointer's readout and holds no sentence"; by ruling
  6 (b) the sentence now has the line at once there too, so the row reads both halves: the
  sentence at once, and the read-out alone once the hold is over (the hold's end is set in the
  row, not waited for).
- `test_wave_trace_menu.tcl`: the comment over TG8e only.

### What ran in this pass, on the copy as it stands at the end

Every start through `r1/lock.sh` (one lock round every start, the round's guard, `nice -n 15
ionice -c 3`, `TMPDIR=/home/analog/t15/x`), `env -u DISPLAY AUDIT_DISPLAY=private`, through
`tests/headless/run_suites.sh [--nogui|--logdir]`; my suite with every row printed through
`tests/headless/gated_xschem.sh` (`r1/one.sh`). One runner of mine (`r1/q.sh`) took the list from
a file, one start after the other. The lines are in `r1/summary.txt`, the outputs in `r1/runs/`.
The numbers are checks of `RESULT: ALL PASS`; "skip lines" are the suite's own `skip:` lines
(a band that needs a display, or the session log).

| suite | no display | display | session log |
|---|---|---|---|
| `test_registered_banner_1626` | 10 | - | - |
| `test_own_deselect_line_2278` | - | 9 (skip lines 1) | 38 |
| `test_wave_selected_to_schematic_2335` | 55 (skip lines 1) | 122 (skip lines 1) | 127 |
| `test_wave_sigbrowser_i11` | 50 | 74 | 74 |
| `test_wave_sigbrowser` | 154 | 373 | 373 |
| `test_wave_grid` | 525 | 782 | 782 |
| `test_wave_trace_menu` | 71 | 408 | 408 |
| `test_wave_keep_selected_2161` | 7 (skip lines 2) | 84 (skip lines 1) | 90 |
| `test_startup_quiz` | 809 | 894 | 894 |
| `test_wave_sigbrowser_i1315` | 89 | 192 | 192 |
| `test_wave_subwindows` | - | 610 | 610 |
| `test_waves_gate` | 33 | 42 | - |
| `test_menu_tick_value_in_log_2327` | 6 (skip lines 4) | 40 (skip lines 1) | 43 |
| `test_selflog_grep_guard` | 392 | 392 | 396 |
| `test_issue_stamp` | 102 | - | - |
| `test_home_isolation` | 123 | - | - |
| `test_no_untitled_litter` | 30 (skip lines 2) | - | - |
| `test_wave_sigbrowser_0312` | - | 69 | 69 |
| `test_wave_sigbrowser_i12` | - | 126 | 126 |
| `test_wave_sigbrowser_panes` | - | 115 | 115 |
| `test_wave_sigbrowser_digital` | - | 82 | 82 |
| `test_wave_sigbrowser_keys` | - | 49 | 49 |
| `test_hier_walkup` | - | all pass (the suite prints no count) | all pass (the suite prints no count) |
| `test_walks_stay_on_the_sheet_2039` | - | 55 (skip lines 1) | 59 |
| `test_ase_find_var_1909` | - | 296 (skip lines 7) | 303 |
| `test_ase_dirty` | - | 41 | 41 |
| `test_wave_axis_undo_and_follow_1971` | - | 68 | 68 |
| `test_wave_close_tab_asks_2306` | - | 57 (skip lines 7) | - |
| `test_wave_modes` | - | 489 | - |
| `test_way_down_that_stays_stops_replay_2253` | - | - | 17 |
| `test_way_down_busy_other_reason_2172` | - | - | 32 |
| `test_three_door_lines_replay_as_the_session_2293` | - | - | 13 |
| `test_descend_log_absorb` | - | - | 23 |
| `test_descend_line_names_view_and_copy_2234` | - | - | 29 |
| `test_new_tab_door_writes_its_line_2171` | - | - | 44 |
| `test_own_schematic_taken_is_logged_2119` | - | - | 13 |
| `test_block_tab_closes_without_a_word_2077` | - | - | 23 |
| `test_ase_trip_home_takes_its_sheet_2177` | - | - | 64 |
| `test_escape_gives_up_a_started_line_2193` | - | - | 65 |
| `test_descend_goback_selflog` | - | - | all pass (the suite prints no count) |
| `test_raw_read_dispatch` | - | - | 139 |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `tclsh
/home/analog/gbs15/R15/check_lists.tcl /home/analog/g15x`: `hcases: 584 entries`, `dcases: 571
entries`, both ending in `headless/test_no_untitled_litter`, `dups=0`, `quiz: complete=1
questions=612`, `stray entries outside the lists: 0`.

The last rows of the table (from `test_way_down_that_stays_stops_replay_2253` on) are the suites
that read the engine's own `xschem descend` and `xschem go_back` lines in the session log with no
walk of the viewer in them; they ran on the log's arm only.

NOT RUN: nothing of the lists above. Not mine and not run: the whole regression; the LOOK CARD's
steps (the look-card pass rehearses them); a session log's line given again in a FRESH start of
xschem (band X2335-L and the Find's rows give it again in the same start); a refused pick of
the two menu entries on the session log's arm.

The first build of this pass, before its repairs (`r1/now1.out`, my suite with every row
printed): `RESULT: 19 FAILED (106 passed)`. Of the code: the words `the top level` were clipped
like a name (four rows); three sentences were wider than the status line (the measure's row).
Of the rows: `xschem selected_set` answers in braces and two rows compared it bare; one row
pressed the key with the design window still in front; the helper for a key in the tree read
the keyboard after the descend had moved it; the row that gives the shipped keys back did not
reset the flag that binds them once, which took the bands after it (G, O, X, L) with it. Then
the neighbours: BH51 (above, the code); GH11's floor of `test_wave_grid.tcl` (a count, the
row turned); and rows B2278-T2 and B2278-T2b of `test_own_deselect_line_2278.tcl`, which name
every proc of the tree that calls `xschem unselect_all` (issue 2278): my command called it, with
the word `own`, before it selected a source, and showed there as a caller the list does not
know (`{wave_viewer.tcl:wviewer::wave_sch_go xschem.tcl:build_widgets}`). The cure is in the
code, not in that suite: the first device is taken by `wviewer::hier_stay`, which is on that
list and does exactly this (the selection let go, one device taken, read back).

### About my own runs (this pass)

- Started 16:41:13; the last run ended 20:44. The guard held my starts three times: from about
  17:05 to 17:21 (961 s) and from 17:27 to 18:35 (4081 s) by the machine's load (between 15 and
  31, another session's work, no HOLD file), and from 18:58 to 20:24 by the batch's HOLD (gate
  2, 18:59:28 to 20:23:50) with the load at 14 or more before it. I wrote during the first hold
  and most of the second and only waited through the third. Between the holds and after the
  last the starts went through one at a time.
- No `kill`, no build, no commit, no agent of mine, no start outside the guard, never two
  starts at once (`r1/lock.sh` holds one lock round each). Pure procs were read twice in a
  plain `tclsh` with no xschem (`r1/pure.tcl`, `r1/m_pre.tcl`).
- Real keys (XTEST) were pressed only by band X2335-X, on the private display of its run.
- `/tmp/Xschem.log*` (read only): before my first start of this pass the newest was `/tmp/Xschem.log.8` of
  16:05:54; at the end the newest are `/tmp/Xschem.log.4` (20:32:45), `.1` (20:27:44), `.8`
  (20:25:35) and `.5` (20:05:21). Every start of mine had `TMPDIR=/home/analog/t15/x` (it is set
  in `r1/lock.sh`), and my own session logs were written there; other builders and the driver's
  gate ran at those times. I cannot name the writer of each from here.
- My session logs in `/home/analog/t15/x`: eight files (`Xschem.log`, `Xschem.log.1` to `.7`: the
  font probe and the seven runs of my suite with every row printed), removed at the end by their
  names; the folder is empty.
- Autosave files (`*~.sch`, `*~.sym`) in my copy, `tests/headless/.scratch` left out: 0 at the end.
- `/tmp/xschem_emergencysave_*`: neither listed nor removed.

### For the driver to rule

- The walk's limit of ruling 5 (card K5): two blocks on one sheet whose names differ only in
  capitals. Built as ruled; the way back is exact, so the tree's own row on that fixture
  (BH51) holds. The other: at the level shown in other capitals, take the level shown only
  when the sheet above has no block of the exact name (it needs a step up to know, which is
  the step ruling 5 takes away).
- The sentence while the viewer cannot be read (ruling 10): the words are Keep Selected
  Only's (`the viewer cannot be read while another command is under way, nothing shown`),
  with the cure put first as ruling 6 asks: `try again when the other command has ended`.
- Keep Selected Only's sentence now holds the line for six seconds too (ruling 6 b, card K7),
  and one row of its suite was turned for it.
- Ruling 15's two notes are for the next batch: a walk refused at a block leaves that block
  selected; one press of four right after a run's end did nothing (not reproduced).
- A refused pick of View > `Descend to here` or of the right-click entry was not driven on
  the session log's arm (band L presses the key). Both entries call the command itself, with
  no wrapper of the menu round it (`wviewer::build_menubar`, `wviewer::trace_menu_build`).

## Last pass (16 December, night)

The closing read is `/home/analog/gbs15/driver/verify15_X2.md` (findings F1 to F6); the rulings are 16 to 22 of
`/home/analog/gbs15/R15/rulings15_X.md`. No C file is touched; plain `e`, Ctrl-Alt-V and what the design window
sends for a highlight by hand are as they were (the key file is byte for byte the repair pass's). The files of
this pass (the sources as they stood at its start, the probes, the runner, the outputs) are in
`/home/analog/gbs15/R15/X/r2/`.

### What is built, ruling by ruling

| ruling | built | where |
|---|---|---|
| 16 | A design window that was minimized stays minimized after a refused press. The door's raise leaves a check behind that maps the window again when it finds it off the screen (`raise_toplevel`, `_remap_verify`, issue 0843); the restore now takes every pending check of that window back before it minimizes it again. A window that was NOT minimized keeps its check. | `wviewer::wave_sch_restore` |
| 17 | A current written `device:terminal` is its device's: the terminal is cut off the leaf before the device is looked for (`i(x1.xq1:b)` is the device `xq1` at `x1`). The done sentence names the device only (card L2). | `wviewer::wave_sch_target` |
| 18 | Nothing built: AS BUILT, a limit. One sentence in the issue's Limits. | issue file |
| 19 | The right-click entry `Show in Schematic`, while the viewer cannot be read, says the one sentence of the key and takes nothing. | `wviewer::trace_to_schematic` |
| 20 | The FIRST of the two: the device is selected at its level and the sentence says the node is inside it (below). | `wviewer::wave_sch_go`, `wviewer::wave_sch_msg`, `wviewer::wave_sch_more` |
| 21 | The look card (above, in place); the issue file's sentences; the comment over GH8 and the GH11 control's; TG8e's title; the Command window's line is the whole sentence (`wviewer::wave_sch_more`: the names whole, and behind the status line's sentence the words that line has no room for). | receipt, issue file, `test_wave_grid.tcl`, `test_wave_trace_menu.tcl`, `wviewer::wave_sch_tell` |
| 22 | Two probes, `r2/pa.tcl` (the log's two lines given again in a fresh xschem) and `r2/pb.tcl` (Keep Selected Only's sentence and its hold); their outputs are under "What ran" below. | `/home/analog/gbs15/R15/X/r2/` |

**Ruling 20, which of the two and why.** The first: the device is selected. The walk already ends on a device's
sheet with the device selected when the LAST segment of a path has no sheet (the Signal Browser's row, a
current's `i(x1.x2.r1.p)`); a node inside a device differs only in that the segment that has no sheet is not
the last one (`x1.xr5.x0`) or that the waveform is a net (`v(x1.xr5.t2)`, level `x1.xr5`). So after a way down
refused at a block, `wviewer::wave_sch_go` walks once more to the path as far as that block
(`::wviewer::hier_refused`, which the walk already keeps for the Variables form) and takes the walk's own
device ending; and a net whose level turned out to be a device is answered the same way. That is about a dozen
lines and no new way to select anything (the selection is `wviewer::hier_stay`'s, so no new caller of
`xschem unselect_all`). When the second walk does not end on one selected device (the block is a real block
whose sheet cannot be opened), the refusal `the sheet of '<block>' cannot be opened` stands as before. The
sentence: `Schematic: in device XR5, selected at X1`; the Command window's line adds `: 't1' is a node inside
that device`.

### Cards to confirm (each: asked, chosen, the other option, how to undo)

- **L1 (ruling 20).** Asked: what Shift-E does on a node inside a device. Chosen: the device is selected on its
  sheet, the design window comes to the front, `Schematic: in device <device>, selected at <level>`. Other
  option: refuse with a sentence that names the device as a device and shows nothing. Undo: drop the two
  `inside` answers in `wviewer::wave_sch_go` and turn the two band D rows.
- **L2 (ruling 17).** Asked: whether the done sentence of a terminal's current names the terminal. Chosen: no,
  `Schematic: device XR5 selected at X1`, the same sentence as for a device's own current (the terminal is in
  the waveform's name beside it; the status line's room is the reason). Other option: `device XR5 (terminal r1)
  selected at X1`. Undo: keep the terminal from `wviewer::wave_sch_target` and add it to the `device` sentence.
- **L3 (ruling 21).** Asked: what the Command window's line holds beside the status line's sentence. Chosen:
  the same sentence with its names whole, then the words that line leaves out (`wviewer::wave_sch_more`: for
  example `select a net's waveform: 'expr1' has several signals in its expression`, `try again when the other
  command has ended: the viewer cannot be read while another command is under way, nothing shown`), then what
  was there before (the sheet it stays at, the nets' names). The words for the viewer that cannot be read were
  there before and moved from the caller into that one proc; the others are new in the Command window: several
  signals, several levels, a computed result, no net and no device, not a net's or a device's own waveform, a
  level with nothing to highlight, no design, a design window not reached, an ancestor (`open the design at its
  own top: an ancestor is open in the design window, above this session's design`), a node inside a device.
  The status line's sentences are unchanged. Other option: the status line's sentence only. Undo:
  `wviewer::wave_sch_more` answers nothing.
- **L4 (ruling 21).** The look card's step 8 (a terminal's current, added by `Add Trace...` so that the step
  does not depend on what the saved state plots) is mine; it is read, not rehearsed.

### Earlier sentences changed in place

- LOOK CARD: replaced by the card as the closing read corrected it, with step 8 added (card L4).
- Repair pass, "Left as the first pass wrote them ...": the sentence about the look card is no longer true and
  is corrected there; card K7's sentence about a minimized design window now says that it stays minimized.
- The issue file: the current's bullet (the `device:terminal` spelling), a bullet for a node inside a device,
  the hold's wording (the pointer's next move after the hold, at rest the sentence stays), the busy row (the
  key, the View entry and the right-click entry), "a design window that was minimized is minimized again and
  stays so", the session log's sentence (the same start is a row, the fresh start is the probe), the Limits
  (two blocks whose names differ only in capitals), open item 13.

### The rows of this pass, and each seen red

All in `tests/headless/test_wave_selected_to_schematic_2335.tcl`; the fixture `wsel_mid.sch` gained a second
resistor that netlists as `XR5` (three lines by hand, nothing saved by xschem), and the results file three
names (`i(x1.xr5:r1)`, `v(x1.xr5.x0.t1)`, `v(x1.xr5.t2)`).

- X2335-P `A TERMINAL'S CURRENT WRITTEN device:terminal is its device's` (five rows: a transistor's `:b` and
  `:c`, a MOS `:s` and `:d`, a resistor's `:r1`); X2335-P `the Command window's sentence is the status line's
  with the words that line leaves out behind it`; X2335-N `the device of a terminal's current ... is found`.
- X2335-D `A TERMINAL'S CURRENT WRITTEN device:terminal, i(x1.xr5:r1)`; X2335-D `A NODE INSIDE A DEVICE,
  v(x1.xr5.x0.t1)`; X2335-D `A NODE INSIDE A DEVICE, ONE LEVEL IN, v(x1.xr5.t2)`.
- X2335-W `a design window that was minimized STAYS minimized after a refused press, a second later too` (the
  row now lets the event loop run for a second before it reads).
- X2335-G `...and the entry of the right-click menu, in that state, takes nothing either`. The real state
  cannot be made by a row (the closing read could not make it either: a placement cannot be started on the
  read-only sheet), so the row holds it by a stand-in of `wviewer::wave_sch_selected` that answers `busy`, and
  reads the proc's answer, the sentence and the sheet.

Red first: the suite as it stands, run on the sources as they stood at this pass's start (a share folder
whose `wave_viewer.tcl` and `cadence_style_rc` are those copies, `r2/pre_share`; `r2/pre1.out`): `RESULT: 13
FAILED (125 passed)`. The thirteen, with what each got:

| row | got on the sources before this pass |
|---|---|
| X2335-P a terminal's current, `i(x1.xq1:b)` | `current x1 xq1:b` (and the same for `xq1:c`, `xm3:s`, `xm4:d`, `xr5:r1`: five rows) |
| X2335-D `i(x1.xr5:r1)` | `Schematic: no device 'xr5:r1' at X1`, the sheet still at X1.X2, nothing selected |
| X2335-W minimized, a second later | `ok normal 1 . .`: the design window on the screen again, in front, with the keyboard |
| X2335-G the right-click entry while the viewer cannot be read | `1 X1. {Schematic: net VB_N highlighted at X1}`: the waveform was taken |
| X2335-D `v(x1.xr5.x0.t1)` | `Schematic: the sheet of 'XR5' cannot be opened`, nothing selected |
| X2335-D `v(x1.xr5.t2)` | `Schematic: no net 't2' on the sheet at X1`, nothing selected |
| X2335-P, X2335-V, X2335-R the Command window's whole sentence (three rows) | no `wviewer::wave_sch_more`; the line ended at `these are of several` and `has several` |

As built (`r2/now1.out`, every row printed): `RESULT: ALL PASS (138 checks)`.

### What ran in this pass, on the copy as it stands at the end

Every start went through `r2/q.sh` (one runner, one start at a time under `r2/lock.sh`: the round's guard,
`nice -n 15 ionice -c 3`, `TMPDIR=/home/analog/t15/x`, `env -u DISPLAY AUDIT_DISPLAY=private`, through
`tests/headless/run_suites.sh [--nogui|--logdir]`, and `tests/headless/gated_xschem.sh` for the two runs with
every row printed and the probes). The verdict lines are `r2/summary.txt`, the outputs `r2/runs/`. All of it
ran after the last edit of a source or a suite (the last edit 21:41, the first start 23:37). Checks passed, by
arm; no row failed anywhere:

| suite | no display | display | session log |
|---|---|---|---|
| `test_wave_selected_to_schematic_2335` | 62 (skip lines 1) | 133 (skip lines 1) | 138 |
| `test_wave_grid` | 525 | 782 | 782 |
| `test_wave_sigbrowser` | 154 | 373 | 373 |
| `test_wave_sigbrowser_i11` | 50 | 74 | 74 |
| `test_wave_sigbrowser_0312` | 20 | 69 | 69 |
| `test_wave_keep_selected_2161` | 7 (skip lines 2) | 84 (skip lines 1) | 90 |
| `test_wave_trace_menu` | 71 | 408 | 408 |
| `test_wave_subwindows` | 302 | 610 | 610 |
| `test_own_deselect_line_2278` | 9 (skip lines 1) | 9 (skip lines 1) | 38 |
| `test_startup_quiz` | 809 | 894 | 894 |
| `test_remap_verify` (issue 0843's own, not in the lists) | - | all pass (the suite prints no count) | - |
| `test_ase_core` | - | 698 | - |
| `test_calc_measure` | - | 507 | - |
| `test_form_stays_above_2272` | - | 47 (skip lines 4) | - |
| `test_rdw_keys_1245` | - | 107 | - |
| `test_rdw_window_1245` | - | 274 | - |

The last six are the suites that hold `_remap_verify` or `raise_toplevel` rows (found by
`/usr/bin/grep -l` over `tests/headless`). Every `skip:` line names rows of another arm (a display, the session
log), and each of those rows ran on that arm above.

**Probe A: the session log's lines given again in a FRESH xschem** (`r2/pa.tcl`, `r2/pa_record.out`,
`r2/pa_replay.out`). One xschem pressed Shift-E on the waveform of `v(x1.vb_n)` and then Shift-E in the tree
on the row `x1`, and the two lines its log gained were kept (`r2/pa_lines.txt`); a second xschem, started
anew, set up the same session, the same Waveforms window and the same selection (no design window open) and
was given the two lines:

```
PA record, the press on v(x1.vb_n): the lines the log gained: {wviewer::waves_to_schematic wvsel2335/wsel_top/schematic {{1 0}}}
PA record, Shift-E in the tree on the row x1 (the sheet at the top level before it): the lines the log gained: {wviewer::browser_descend_path wvsel2335/wsel_top/schematic x1}
PA replay: the window that is current when line 1 is given: .x1.drw (the Waveforms window's plot is .x1.drw)
PA replay, line 1 given again in a fresh xschem: error 0, answer '1'; windows that hold the design now: 1; level 'X1.', VB_N highlighted 1, the window in front . (the design's is .)
PA replay, line 2 given again (the sheet at the top level before it): error 0, answer '1'; level 'X1.'
PA replay: errors in the background:
```

Both lines do the whole press in a fresh start: the design is opened, the sheet goes to X1, the net is
highlighted, the design window is in front. (The first two starts of this probe died on a helper my copy of
the suite's preamble lacked, `x_sim`, before they measured anything; given the helper, they ran as above.)

**Probe B: Keep Selected Only's sentence and its hold** (`r2/pb.tcl`, `r2/pb.out`; Alt-Shift-D with nothing
selected, the pointer on a curve; the status line read at once, then after a pixel's move of the pointer at
about 1, 3 and 5.5 s, then at 6.6 s with the pointer at rest, then after one more move):

```
PB width 683: 51 ms after Alt-Shift-D with nothing selected: Plot: single    Keep Selected Only: click a waveform first    x: 4.407n    y: 44.07m
PB width 683: 5561 ms, the pointer moved a pixel on: Plot: single    Keep Selected Only: click a waveform first    x: 4.491n    y: 44.91m
PB width 683: 6661 ms, the pointer moved again: Plot: single    Keep Selected Only: click a waveform first    x: 4.542n    y: 45.42m
PB width 400: 27 ms after Alt-Shift-D with nothing selected: Plot: single    Keep Selected Only: click a waveform first    x: 3.873n    y: 38.73m
PB width 400: 5535 ms, the pointer moved a pixel on: Plot: single    Keep Selected Only: click a waveform first    x: 4.006n    y: 40.06m
PB width 400: 6611 ms, the pointer at rest: Plot: single    Keep Selected Only: click a waveform first    x: 4.006n    y: 40.06m
PB width 400: 6641 ms, the pointer moved again: Plot: single    x: 4.087n    y: 40.87m
PB the X server's own Alt, Shift and d (real_keys: chord Alt_L+Shift_L+d), keyboard in the plot 1: 125 ms after: Plot: single    Keep Selected Only: click a waveform first    x: 2.51n    y: 25.1m
```

The sentence is there at once and through the hold whatever the pointer does, at both widths. After the hold
the line's own rule is back: in a window 683 wide the sentence fits beside the read-out and stays; in a window
400 wide it does not fit, stays while the pointer rests and gives way at the pointer's next move. With the X
server's own keys on the private display the sentence is there 125 ms after the chord.

**NOT RUN: the two file checks.** `tclsh tests/headless/issue_stamp.tcl` and
`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15x` stood at the guard from 23:50:55 until 01:21
(the machine's load was between 14 and 24 at every look, no HOLD file); I then stopped my runner (TaskStop) and
did not start them outside the guard. The one command that runs both:

```
cd /home/analog/g15x && sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3 sh -c 'tclsh tests/headless/issue_stamp.tcl | tail -n 1; tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15x | tail -n 4'
```

What this pass changed that they read: the issue file's stamp line, in its count only (`open=13`; the checker
asks of that field a non-negative integer, read in `tests/headless/issue_stamp.tcl`), and no stamp-shaped text
elsewhere in the file; no registration list and no question of the quiz bank (`tests/run_regression.tcl` and
`src/startup_quiz_bank.tcl` are as the repair pass left them, when both checks were green).

### Turned in another suite

- `tests/headless/test_wave_grid.tcl`: the comment over GH8 and the comment of the GH11 control (the story of
  the count is gone; no row and no floor changed).
- `tests/headless/test_wave_trace_menu.tcl`: TG8e's title says what the last entry is now (`Show in
  Schematic`, which deletes nothing); the row's test is unchanged.

### About my own runs (this pass)

- Started 21:26:34. The edits and the papers were written first (the last edit of a source 21:40:37); the one
  runner was started at 21:35 and stood at the guard for 7321 s under the batch's HOLD (the file was made at
  21:14:24 and was gone at 23:37); its first start was 23:37:55 and the suites and probes ran one after the other
  until 23:50:55, with two more waits of the guard by the machine's load (60 s and 240 s). I only waited through
  the hold. The two file checks then stood at the guard by the load until 01:21, when I stopped my runner by
  TaskStop (they are named under "What ran" with the command that runs them); no process of mine is left.
- No `kill`, no build, no commit, no agent of mine, no start outside the guard, never two starts at once
  (`r2/lock.sh` holds one lock round each). Text was read in a plain `tclsh` with no xschem: the parse of the
  nine files I touched (`r2/chk.tcl`), the pure procs (`r2/pure.tcl`, `r2/say.tcl`) and the timer's match
  (`r2/t_after.tcl`).
- Real keys (XTEST) were pressed only by band X2335-X and by probe B's last line, each on the private display
  of its run.
- `/tmp/Xschem.log*` (read only; `r2/tmplogs_before.txt`, `r2/tmplogs_after.txt`): ten names before and after.
  Two changed while I ran nothing, under the hold: `/tmp/Xschem.log.6` (22:12:51) and `/tmp/Xschem.log.7`
  (22:30:27); none changed after my first start at 23:37:55. Every start of mine had
  `TMPDIR=/home/analog/t15/x` (set in `r2/lock.sh`) and my own session logs were written there.
- My session logs in `/home/analog/t15/x`: seven files (`Xschem.log`, `Xschem.log.1` to `.6`: the two runs of my
  suite with every row printed and the five starts of the probes), removed at the end by their names; the folder
  is empty.
- Autosave files (`*~.sch`, `*~.sym`) in my copy, `tests/headless/.scratch` left out: 0 at the end.
- `/tmp/xschem_emergencysave_*`: neither listed nor removed. HEAD is `951c1c84a`, `git status --short` has the
  sixteen lines of "Files changed" above; nothing is committed.

## Repair pass after the join read (17 December)

The join read is `/home/analog/gbs15/driver/verify15_J3.md` (F1 HIGH, F2 and F3 MEDIUM, all this item's own);
the rulings are 23 to 28 of `/home/analog/gbs15/R15/rulings15_X.md`. The copy stood clean at `99e3e13d3`; this
pass is uncommitted on top of it. Files of the pass (the sources as they stood, the probes, the runner, the
outputs): `/home/analog/gbs15/R15/X/r3/`, and the rehearsal's `/home/analog/gbs15/R15/X/reh/` (`sc/x3.tcl`, its
records under `logs/`).

## What is built

| ruling | built | where |
|---|---|---|
| 23 | The walk writes its note (`::wviewer::hier_refused`) on every way out, also where nothing is walked (`ok already`) and where it ends on a device; the one reader of it in this item asks through a `catch`. The first press of a start on a waveform of the level shown is taken. | `wviewer::hier_walk`, `wviewer::wave_sch_mark` |
| 24 | A Tcl error on the way is said as a fault: `Schematic: the program met a fault: nothing moved`, with the fault's own words behind it in the Command window. So that "nothing moved" is true, the level and the view are put back first: the walk and the marks run behind one `catch` that calls the way back. | `wviewer::wave_sch_go` (the door, the way back, the catch), `wviewer::wave_sch_mark` (the walk and the marks, the former body), `wviewer::wave_sch_msg` |
| 25 | The log's ONE line is `wviewer::signals_to_schematic <session> <level> <nets> <devices> <others>` (a sixth word, the results files' names, only where the sentence names them). Given again it reads no waveform: the door, the walk and the marks by those names. `wviewer::waves_to_schematic` reads the waveforms and calls it; no line by place is written any more. A line that cannot do what the session did is refused with the command's sentence, answers 0 and raises no error. | `wviewer::signals_to_schematic` (new), `wviewer::waves_to_schematic` |
| 26 | After a press that was done the keyboard is on the design window's sheet (the canvas of its toplevel; the tabs of the main window share one), not on its frame. The Signal Browser's row had the same line and has the same cure. | `wviewer::wave_sch_sheet` (new), `wviewer::signals_to_schematic`, `wviewer::browser_descend_path` |
| 27 | The issue file (the log's line, the first press, the keyboard, the fault sentence, the Limits), the look card (a net of the top sheet first, a key right after a press: steps 3 to 5), this section. The tip of the day and the guide name nothing that changed (read: the tip's sentences and its proof, the guide's sentence "A press that was done is one line of the session log"). | issue file, this receipt |
| 28 | The runs below. | `/home/analog/gbs15/R15/X/r3/` |

**Every bare read of a variable that only a walk writes, in the procs of this item** (looked for with
`/usr/bin/grep` over the item's block of `src/wave_viewer.tcl` for `$::` and `variable`): one,
`::wviewer::hier_refused` in the former `wviewer::wave_sch_go`. The other state those procs read is the
namespace's own table `windows`, set when the file is read. The older reader of the walk's note,
`ase::ui::var_find_try` in `src/ase_window.tcl`, reads it through a `catch` and is not touched.

**What the line looks like, and what a refused line says.** A net one level down:
`wviewer::signals_to_schematic wvsel2335/wsel_top/schematic x1 vb_n {} {}`; a device's current:
`... x1 {} xr5 {}`; a net of the top sheet: `... {} vin {} {}`. Refused, a session that is not there:
`wviewer: Show in Schematic: this window has no design window to go to: its session's design is not found, or
the window is no session's`; a level the design does not have: `wviewer: Show in Schematic: select a waveform
of this design: no 'x9': no instance 'x9'; the sheet stays at the top level`. Both answer 0 with no Tcl
error, so a replay goes on to its next line, as it does today for any line that answers without an error.

### Cards to confirm (each: asked, chosen, the other option, how to undo)

- **J1 (ruling 25).** Asked: the name and the words of the log's line. Chosen: a new command,
  `wviewer::signals_to_schematic <session> <level> <nets> <devices> <others> [<files>]`, positional, the names
  as the results file writes them. Other option: keep the name `wviewer::waves_to_schematic` with names in
  place of places (one name with two meanings of its second word). Undo: rename the proc and the line.
- **J2 (ruling 25).** Asked: what a line says whose session is not there. Chosen: the command's own sentence
  for a window with no design (`this window has no design window to go to`), answer 0, no error. Other option:
  a sentence of its own for a replay (`no ASE-L session for <design>`). Undo: a kind more in
  `wviewer::wave_sch_msg`.
- **J3 (ruling 24).** Asked: the fault's sentence. Chosen: `the program met a fault: nothing moved` on the
  status line, the fault's words behind it in the Command window, and the level and the view put back before
  it is said. Other option: the words only, the sheet left where the fault found it. Undo: the `catch` in
  `wviewer::wave_sch_go`.
- **J4 (ruling 26).** Asked: where the keyboard goes when the design window's canvas is not found. Chosen: to
  the window's frame, as before. Other option: left where it was.
- **J5 (ruling 23).** Asked: the walk writes, or the reader asks. Chosen: both (the walk writes on every way
  out; the reader's read is behind a `catch`), so that a stand-in for the walk in a suite cannot bring the
  fault back.

## The rows of this pass, and each seen red

All in `tests/headless/test_wave_selected_to_schematic_2335.tcl`. The helpers of the viewer's rows moved above
the plain bands N and M (their text unchanged), so that a band can press before any band has walked:

- X2335-Q (new, the first band that touches a sheet) `THE FIRST PRESS OF A START, on a waveform of the level
  shown` and `...and a second press on it is taken too`: a session of its own on the fixture's cell `wsel_mid`,
  the design in no window, nothing walked yet in this xschem.
- X2335-K `...and the keyboard is on that window's sheet, not on its frame`; X2335-T `...and the keyboard is on
  the design window's sheet after it` (the Signal Browser's row); X2335-X `THE NEXT REAL KEY, WITH NO CLICK, IS
  THE SCHEMATIC'S` (the X server's own Ctrl and e right after the real Shift-E).
- X2335-G `A FAULT OF THE PROGRAM ON THE WAY is not said as a thing to try again` (a stand-in for the proc that
  reads a net off the sheet throws after the walk has gone a level up).
- X2335-L `A PRESS ... WRITES ONE LINE, a command that names the level and the net`, `THE LINE GIVEN AGAIN ...
  another waveform selected there`, `a device's current writes the level and the device, a net of the top sheet
  the top level and the net`, `each given again with no waveform selected shows the same`, `a line whose
  session is not there is refused with one sentence and no error`.

Red first: the suite as it stands, run on the viewer as committed at `99e3e13d3` (a share folder whose
`wave_viewer.tcl` is that file, `r3/pre_share`; the record is `r3/pre1.out`): `RESULT: 9 FAILED (138 passed)`.

| row | got on the committed viewer |
|---|---|
| X2335-Q the first press of a start | `Schematic: try again: the design window could not be reached`, VB_N not highlighted |
| X2335-Q a second press | the same sentence |
| X2335-K the keyboard after a press that was done | `.` (the frame), not `.drw` |
| X2335-T the keyboard after the Signal Browser's row | `.` |
| X2335-X the next real key with no click | the keyboard in `.`, the sheet still at `X1.` after the real Ctrl-e |
| X2335-G a fault on the way | `Schematic: try again: the design window could not be reached`, and the sheet left at `X1.`, one level up from where it was |
| X2335-L the line of a press | `wviewer::waves_to_schematic wvsel2335/wsel_top/schematic {{1 0}}` |
| X2335-L a device's current, a net of the top sheet | `... {{18 0}}`, `... {{4 0}}` |
| X2335-L a line whose session is not there | `invalid command name "wviewer::signals_to_schematic"` |

As built (`r3/now1.out`, every row printed, the session log on): `RESULT: ALL PASS (147 checks)`.

## Ten in a row, and the Signal Browser's row measured Before

In the user's form (`reh/run.sh`, the rehearsal runner of the first pass): the card's start line typed in a
throwaway HOME that holds a copy of the user's settings (the user's key set; never the real `~/.xschem`), the
tree's `gated_xschem.sh` on a private Xvfb with openbox at 1920x1080, tabs on (`tabbed_interface=1`), every
click and key the X server's own (XTEST). The probe `reh/sc/x3.tcl`: Launch ASE-L, Load State, Netlist and
Run; the FIRST press of the session on the first strip's waveform (`TEMPERAT`, a net of the top sheet); then
presses in a row, each one: the Waveforms window forward by its title bar, a real click on the curve of
`v(x1.net3)` (the selection read back: `{5 0}`), the real Shift-E, and at once, with NO click, the real Ctrl-e;
a press counts when the sheet stood one level down after Shift-E and at the top after Ctrl-e. Then `f` and
Alt-Shift-D right after a press, and the Signal Browser's row three times (a real click on the row `x1`, the
real Shift-E in the tree, the real Ctrl-e). "Before" is the same run with the four procs this pass changed put
back as committed (`r3/before_procs.tcl`, cut out of the committed file). Records: `r3/reh2/x3b.txt` (Before),
`r3/reh2/x3a.txt` (After), `r3/reh2/x3w.txt` (After, with a second schematic window).

| | Before (as committed) | After | After, a second schematic window |
|---|---|---|---|
| the first press of the session, on `TEMPERAT` | `Schematic: try again: the design window could not be reached` | `Schematic: net TEMPERAT highlighted at the top level` | the same as After |
| presses in a row followed by Ctrl-e with no click | **0 of 10** (the keyboard in `.`, the frame; the sheet stays at `x1`) | **10 of 10** (the keyboard in `.drw`; the sheet goes up) | **3 of 3** |
| `f` right after a press | lost (the zoom unchanged) | taken (`xschem zoom_full`) | taken |
| Alt-Shift-D right after it | nothing | `ase: Plot Difference (transient) — click the first net, ...` | the same as After |
| the Signal Browser's row, then Ctrl-e with no click | **0 of 3** (the keyboard in `.`) | **3 of 3** | **3 of 3** |

So a key is lost after the Signal Browser's row too, for the same cause (the keyboard handed to the window's
frame): it has the same cure and its row (X2335-T). The second schematic window was made by the probe's
command on an existing sheet of the bench's library (`bandgap_opamp.sch`, `.x2.drw`; not a blank sheet): the
design's own window `.` took the press and the key each time.

The first batch of these three starts (`r3/reh1/`) measured the first press and the Signal Browser's row with
the same results as above, but not the ten: my probe's click fell on the first row of the curve
and selected nothing, so every press stayed on the top-level net and Ctrl-e had nothing to go up from. The
probe then clicked in the middle of the rows where the curve answers and read the selection back; the table
is the second batch. In that first batch the second window was a blank sheet whose path lay in the tree's
root: nothing was written there (`git status` and a listing of the root, before and after), and the second
batch opens an existing sheet instead.

## The three sessions and their replays in a fresh xschem

Probe `r3/pa.tcl` on the suite's fixture (`r3/pa_record.out`, `r3/pa_replay.out`). One xschem is the session:
twelve strips, a real waveform selected and Shift-E sent to the plot three times; the three lines its log
gained are kept (`r3/pa_lines.txt`). A second xschem, started anew, is the replay that started no simulation:
the same session, the design in no window, and a Waveforms window that holds ONE other waveform (`v(x1.a)`),
nothing selected; it is given the three lines.

| | the line | the session ends | the replay in a fresh xschem ends |
|---|---|---|---|
| a net one level down, `v(x1.vb_n)` | `wviewer::signals_to_schematic wvsel2335/wsel_top/schematic x1 vb_n {} {}` | sheet `wsel_mid.sch`, level `X1.`, highlighted `X1.VB_N`, nothing selected; `Schematic: net VB_N highlighted at X1` | the same sheet, level, highlight and sentence; answer 1, no error |
| a device's current, `i(x1.xr5:r1)` | `... x1 {} xr5 {}` | `wsel_mid.sch`, `X1.`, `XR5` selected; `Schematic: device XR5 selected at X1` | the same; answer 1, no error |
| a net of the top sheet, `v(vin)` | `... {} vin {} {}` | `wsel_top.sch`, the top level, `Vin` highlighted; `Schematic: net Vin highlighted at the top level` | the same; answer 1, no error |

Refused lines in the replay: a session that is not there answers 0 with `wviewer: Show in Schematic: this
window has no design window to go to: its session's design is not found, or the window is no session's`; a
level the design does not have answers 0 with `... select a waveform of this design: no 'x9': no instance
'x9'; the sheet stays at the top level`, the sheet at the top level, nothing marked. No Tcl error either time.
The same three lines are rows of band X2335-L (given again in the same start with another waveform selected
and with none).

**In the user's form, one pair** (`reh/sc/x4.tcl`; records `r3/reh2/x4s.txt`, `r3/reh2/x4r.txt`; the session's
log kept as `r3/x4_session.log`). The session: the card's start line, Launch ASE-L, Load State, Netlist and
Run, a real click on the curve of `v(x1.net3)` (strip 6 of seven, `{5 0}`) and the real Shift-E. Its log's
line: `wviewer::signals_to_schematic sky130_tests_ase/tb_bandgap/(unsaved) x1 net3 {} {}`. Then a FRESH xschem
from the same start line was given that log whole by the command the Tools entry calls
(`replay_action_log <file>`, called by the probe; the menu and its file chooser were not driven).

| | sheet and level | marked | the Waveforms window | its status line |
|---|---|---|---|---|
| the session ends | `bandgap.sch` at `x1.`, read-only | `x1.net3` highlighted, nothing selected | seven strips, `v(x1.net3)` in strip 6 | `Schematic: net #net3 highlighted at x1` |
| the replay ends | `bandgap.sch` at `x1.`, read-only | `x1.net3` highlighted, nothing selected | the state's two strips (`v(x1.net3)` in strip 1, `v(x1.x1.net6)`): `ase: ... a replay starts no simulation` | `Schematic: net #net3 highlighted at x1` |

The replay ends where the session ended, with the waveform at another place of a Waveforms window that holds
two strips in the place of seven. (In that session my click before it, on the first strip's waveform, selected
nothing: that press said `select a waveform or a row of the Signal Browser` and wrote no line. A device's
current and a net of the top sheet are not driven in the user's form; they are the fixture's pairs above.)

## What ran, on the copy as it stands at the end

Every start went through ONE runner, `r3/q.sh`, one at a time: each behind the guard at
`nice -n 15 ionice -c 3` with a `timeout`, `TMPDIR=/home/analog/t15/x`, `env -u DISPLAY AUDIT_DISPLAY=private`,
through `tests/headless/run_suites.sh [--nogui|--logdir]` (suites), `tests/headless/gated_xschem.sh` (the two
runs with every row printed, the fixture's probe) and `reh/run.sh` (the rehearsals); the text checkers (the
parse of the files, the stamp, the lists) went behind the guard too. Verdict lines `r3/summary.txt`, outputs
`r3/runs/`. The last edit of a source is of 10:22:19 (one comment's wording); the item's suite on its three
arms and the two runs of `test_wave_sigbrowser` that had run before it were run again after it, so every
figure below is of the copy as it stands. Checks passed, by arm; no row failed anywhere:

| suite | no display | display | session log |
|---|---|---|---|
| `test_wave_selected_to_schematic_2335` | 62 (skip lines 1) | 139 (skip lines 1) | 147 |
| `test_wave_sigbrowser` | 154 | 373 | 373 |
| `test_wave_sigbrowser_i11` | 50 | 74 | 74 |
| `test_wave_sigbrowser_0312` | 20 | 69 | 69 |
| `test_wave_sigbrowser_i1315` | 89 | 192 | 192 |
| `test_wave_sigbrowser_0315` | 16 | 28 | 28 |
| `test_wave_sigbrowser_0318` | 5 | 17 | 17 |
| `test_wave_sigbrowser_0319` | 24 | 35 | 35 |
| `test_wave_sigbrowser_2pane` | 108 | 108 | 108 |
| `test_wave_sigbrowser_digital` | 26 | 82 | 82 |
| `test_wave_sigbrowser_i12` | 40 | 126 | 126 |
| `test_wave_sigbrowser_i14` | 56 | 109 | 109 |
| `test_wave_sigbrowser_keys` | 25 | 49 | 49 |
| `test_wave_sigbrowser_panes` | 33 | 115 | 115 |
| `test_wave_sigbrowser_sea` | 6 | 79 | 79 |
| `test_walks_stay_on_the_sheet_2039` | 47 (skip lines 4) | 55 (skip lines 1) | 59 |
| `test_log_lines_replay_as_the_session_went_2232` | 9 (skip lines 8) | 8 (skip lines 9) | 62 (skip lines 1) |
| `test_put_down_selects_2303` | 27 (skip lines 7) | 127 (skip lines 11) | 431 |
| `test_startup_quiz` | 809 | 894 | 894 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_no_untitled_litter` | 30 (skip lines 2) | 31 (skip lines 1) | 31 (skip lines 1) |
| `test_own_deselect_line_2278` (beside the list: the rule on the procs that let a selection go) | - | - | 38 |

The suites of `tests/` that name `waves_to_schematic`, `browser_descend_path` or `hier_refused`
(`/usr/bin/grep -l`): the item's own suite alone. The `skip:` lines name rows of another arm (a display, the
session log, a Command window), the replay without a display (`R2232-U4`, run on the arm without one) and one
row of `test_no_untitled_litter` that asks for a start by `tests/run_regression.tcl` (`G1`).

- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15x`: `quiz: complete=1 questions=612`, no
  duplicate, `stray entries outside the lists: 0` (no list was touched).
- The parse of the files (`r3/chk.tcl`, `info complete`): all complete, before the first run and after the
  last edit.
- The simulator: a bare `ngspice` has sha256 `61cbb11735aecd26...` before my first run and after my last
  (`r3/ngspice_before.txt`, `r3/ngspice_after.txt`, the same file); only the rehearsals ran it, through ASE-L.

## Files touched

- `src/wave_viewer.tcl`
- `tests/headless/test_wave_selected_to_schematic_2335.tcl`
- `doc/claude/issues/2335-a-waveform-selected-in-the-waveforms-window-is-taken-to-the-schematic-with-shift-e.md`
- `doc/claude/left_1915_batch/receipts/R15-X-fix.md`

No other file of the tree; no C file; no list; the key file, the quiz bank and the guide are as committed.

## Gaps I know of

- Ten in a row is measured at 1920x1080 only, tabs on. With a second schematic window: three presses, not ten,
  and the window was made by the probe's command on an existing sheet, not by Ctrl-n (whose blank sheet would
  have its path in the tree's root). Tabs off: not measured.
- `f` and Alt-Shift-D right after a press: once in each run.
- The replay in the user's form is ONE pair (a net one level down), the log given by `replay_action_log <file>`
  called from the probe, not through Tools > `Replay action log...` and its file chooser. A device's current
  and a net of the top sheet are pairs on the suite's fixture, their lines given in a fresh xschem by the
  probe.
- X2335-Q (the first press) and the keyboard rows run on the display arms only; the row of the real next key
  needs real keys and a window manager, as the band it is in.
- The fault row makes its fault with a stand-in for one proc; no real fault of the program is known to me.
- A line given again writes its own line into the log of the replaying session, as the former line did.
- A line given where the session is up and its Waveforms window is not: the sentence is in the Command window
  only (there is no status line to hold it).
- The look card's steps 3 to 5 are pressed at 1920x1080 (the first press, the press on `v(x1.net3)`, `f`,
  Ctrl-e), not at 1366x768; steps 6 to 10 are not pressed in the new order.

## Findings

### F1 LOW  A click where the Waveforms window's hit test answers a waveform can select none (older, beside)

My rehearsal clicked the first row of the curve of `v(x1.net3)` where `wviewer::trace_at` answers that
waveform: the selection did not move to it (the press that followed took the waveform selected before, ten
times of ten, `r3/reh1/x3a_first.txt`; the selection itself was not read in that batch); and once a click in
the middle of the rows where the first strip's curve answers selected nothing (`r3/reh2/x4s.txt`, `S1`, the
selection read back empty). A click in the middle rows of `v(x1.net3)` selected it every time it was read
back (27 of 27, the records of `r3/reh2/`). The join read names the same thing
beside its roads. It is the viewer's click, older than this item; not repaired, not looked into further.

### F2 LOW  A blank second window of a start made at the tree's root has its path in the root (my own run)

The first of my three-start batches made the second schematic window blank, as Ctrl-n does: its sheet is
`/home/analog/g15x/untitled-1.sch` by name. Nothing was written (`git status --short`: my four files; no
`untitled*` in the root; `test_no_untitled_litter` green after it). Said here because the brief forbids the
start; the second batch does not do it.

## What the driver must decide

1. Card J1: the log's line is a new command, `wviewer::signals_to_schematic <session> <level> <nets> <devices>
   <others> [<files>]`; `wviewer::waves_to_schematic` stays the command of the key and writes no line.
2. Card J2: a line whose session is not there is refused with the sentence for a window with no design, not
   with a sentence of its own for a replay.
3. Card J3: the fault's sentence (`the program met a fault: nothing moved`) and the level put back before it.
4. Whether three presses with a second schematic window (made by a command, on an existing sheet) stand for
   "once with a second schematic window", or a run with Ctrl-n in a scratch workarea is wanted.
5. Whether the replay through the Tools menu's own chooser must be driven before the landing (one pair was
   given by the command that entry calls).

## About my own runs (the pass after the join read)

- Started 09:26:31. Written first: the cures, the rows, the probes, the papers (until 09:38); the one runner
  started at 09:37 and its first start was let through at 09:47:53. The guard held my starts 10 times, 1981 s
  in all, and 180 s more inside the rehearsals (the machine's load; no HOLD file); I wrote during the first
  wait and only waited through the others. The last run ended 10:42:14; the runner ended by its stop file.
- Starts: 2 runs of my suite with every row printed, 2 of the fixture's probe, 11 rehearsals (3 ended in 4 s
  on a doubled `source` line of my probe before they did anything; 3 measured all but the ten; 5 are the
  records of `r3/reh2/`), the suites of the table, 5 text checks. None stood until its `timeout`.
- No `kill`, no build, no commit, no agent of mine, no start outside the guard, never two starts at once.
  Real keys and clicks (XTEST) only on the private Xvfb of a run. Nothing on the user's screen; the user's
  `~/.xschem` and `~/.spiceinit` not written (the rehearsal's HOME is `reh/home`, a throwaway with a copy).
- `/tmp/Xschem.log*` (read only, `r3/tmplogs_end.txt`): the ten names and times of last night's listing
  (`r2/tmplogs_after.txt`), none newer: every start of mine had `TMPDIR=/home/analog/t15/x`.
- My session logs in `/home/analog/t15/x`: ten files (`Xschem.log`, `Xschem.log.1` to `.9`), removed at the
  end by their names; the folder is empty.
- Autosave files (`*~.sch`, `*~.sym`) in my copy, `tests/headless/.scratch` left out: 0; no `untitled*` in the
  root. `/tmp/xschem_emergencysave_*`: neither listed nor removed.
- HEAD is `99e3e13d3`; `git status --short` has the four files of "Files touched"; nothing is committed; no
  process that names my folder is left.


## A last guard after the short read of the repair (by the driver, 17 December)

The short read of the repair in the joined code (`51aa9263f`: the first press, the keyboard on the sheet in 6
of 6 runs, 4 of 4 replays ending as their sessions) left two small things, both closed here:

- **A line edited by hand whose last word is no list stopped a replay after the press was done**
  (`wviewer::signals_to_schematic`: the word was asked for its length outside every `catch`). The program
  writes that word with `list`, so only a log edited by hand reaches it. One guard at the proc's head: such a
  word names no results file. Row `X2335-L ...and a line whose sixth word is no list shows the same and is no
  error`, seen red first on the code before the guard (`{1 {unmatched open brace in list} {} 1}`), then the
  suite on three arms: ALL PASS (session log on, display, no display).
- **The look card's step 5** pressed `f`, which is taken but moves nothing because the press has already
  fitted the sheet: the step now presses Ctrl-e (above).
