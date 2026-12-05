# Ledger — batch of 2026-12-04 (the rectangle takes back, Find in design, one-axis zoom)

One entry per receipt, in the order they came in. A receipt is in `receipts/`; what the driver
checked itself is said under it.

| stage | issues | crew | state |
|---|---|---|---|
| A | 1907, 1908, 1911, 1912 | fix, verify, close | receipts in; driver checkpoint 2026-12-04 20:07 |
| B | 1909, 1913, 1914 | fix, verify, close | receipts in; driver checkpoint 2026-12-04 23:06 |
| C | 1910 | fix, verify, close | receipts in; driver checkpoint 2026-12-05 00:36 |

## Entries

### A-fix — 2026-12-04 19:05 — `receipts/A-fix.md` (37 minutes)

State: done, uncommitted in the clone; no C changed.

- **1908, the cause:** `ase::ui::sod_end` handed `ase::ui::dp_finish` the queue even when it
  was empty, and `dp_finish` opens and raises the Waveform Viewer before it looks at the queue;
  a viewer that is opened starts with one blank strip. Reproduced on the base build, also with
  nothing ever clicked.
- **Built:** `ase::ui::sod_toggle` (one pick rule for a click and for each net of a rectangle),
  `ase::ui::sod_rect` toggles; `sod_end` does not ask the plot step with nothing picked;
  `dp_finish` takes out the strips it made and closes a viewer it opened when every net is
  refused or the picked file is not read (`wviewer::plot_undo_back`, `ase::ui::dp_opened_close`).
- **Suite:** `test_sod_rect_toggle_1907`, 17 checks without a display (6 skips), 23 on the
  display arm; every row but E2 red on the base build; nine guards taken out, each turned a row
  red. Rows of `test_sod_rect_1902` (R7, R8, R12, R12b, G4, G5, G10) and `test_sod_colours_1906`
  (P2) rewritten to the new rule.
- **Other suites:** the pick-mode and viewer families green on both arms; three display-arm
  reds that are the same on the base build (`test_ase_dialogs` G2sens, `test_ase_log_seam_0207`,
  `test_calc_selector_names` PK11; none registered for that arm).
- **Left by the fix agent:** the Outputs pane not read as a widget; the interleavings of the
  plan not driven; the viewer's bold-trace set after a refused plot; the read `dp_finish` makes
  before a refusal is not undone.
- **Handed to the driver (decisions that are the user's):** (1) Ctrl-4 then Esc with nothing
  picked no longer brings the viewer up; (2) a viewer Direct Plot opened for nets the result
  does not hold is closed again; (3) the guard sits in `sod_end`, a script calling `dp_finish`
  with an empty queue still raises the viewer; (4) the rectangle's sentence; (5) a look.
- **New defects it met:** (a) a partly refused Direct Plot under multi-plot leaves an empty
  strip for each refused net (`wviewer::plot_signals`, base too; probe `/home/analog/gbs/A/p1908c.tcl`);
  (b) `xschem unhilight_netname` leaves the row of a net label in the highlight table, so
  `xschem get hilight_nets` answers 1 with nothing coloured and the next pick mode can say
  highlights were set aside (probe `/home/analog/gbs/A/plabel.tcl`); (c) `test_ase_dialogs`
  G2sens on the display arm of the base build.

Driver: the five `~` files `git status --ignored` lists were in the clone before the crew (same
times in the base copy). (a) and (b) are in this stage's family (an empty strip; issue 1906's
sentence): the verifier measures them, the close agent cures them.

### A-verify — 2026-12-04 19:29 — `receipts/A-verify.md` (23 minutes)

State: done. No blocker.

- **Both complaints reproduced on the base build with real pointer events and a real ASE-L
  window, and gone in the clone** (1907 in Direct Plot and in To Be Saved; 1908 with a click and
  a take-back, and with nothing ever clicked).
- **Suite** green on both arms (17 and 23 checks). Thirteen guards taken out: eight turned rows
  red; five turned none red (the empty-queue condition on the picked-file branch of
  `dp_finish`; the bold-set call in `plot_undo_back`; two redundant empty-list guards; the
  pass-over of a picked bit in `sod_toggle`; `$refused >= [llength $queue]` made `> 0`).
- **Findings:** (1) should: Ctrl-4 pressed again while Direct Plot is up with picks queued puts
  the new mode on the Waveform Viewer's canvas (base too); (2) should: a fully refused plot
  under multi-plot drops the viewer's bold traces; (3) should: no row holds that a partly
  refused plot keeps what it drew and stays an undo step; (4) note: three more guards with no
  row; (5) note: with two tabs on one design a take-back leaves the net coloured in the other
  tab until the mode ends (the click does the same on the base build, issue 1903's); (6) note:
  the ASE-L window closed with traces queued ends in "cannot open the waveform viewer", and
  with an emptied queue the new sentence advises a click in a session that is gone; (7) note,
  the user's: in To Be Saved a take-back on a row with Plot and Save leaves the row with Plot;
  a row taken back in one mode and picked in the next comes back without its name.
- **Side defect (a)** real, should: under multi-plot each refused net of a partly refused plot
  leaves an empty strip, by the real gesture and through `wviewer::plot_signals` as the Signal
  Browser and the Calculator call it. Cure sketched, not tried.
- **Side defect (b)** real on the base build, note: the clear arm of `propagate_hilights()`
  leaves a label's row. The user does not meet it by pick, take back, Esc (the fix receipt's
  sentence on that is wrong); they meet it after the editor's own highlight and unhighlight of
  a labelled wire, when Ctrl-4 says highlights were set aside with none visible. A one-statement
  C cure was tried in the copy and eight suites of the highlight table pass with it.
- **Not measured:** pixels; the tabbed interface off; a read-only session; the second undo
  engine; (a) with a real simulator run.

Driver: numbers 1911 (side defect b) and 1912 (finding 1) checked free and given to the close
agent. Close cures findings 1, 2, 3, 6 and the row gaps of 4, and both side defects. Finding 5
and both halves of 7 are written down as limits and go to the user.

### A2-fix (close) — 2026-12-04 20:05 — `receipts/A2-fix.md` (35 minutes)

State: done; C1 to C7 cured, each with rows seen red.

- **C1, empty strips of a partly refused plot (1908's sibling):** `wviewer::plot_signals` takes
  out again the strips `wviewer::plot_sites` made that got no trace, for Direct Plot, the
  Signal Browser and the Calculator alike. Rows V6, V7, V9a.
- **C2, issue 1911:** `propagate_hilights()` deletes the row of a label or pin when its net is
  cleared, and the row of a `highlight=true` device one arm higher. Rows H1, H1b, H1c, H2. Two
  statements of C, no warning.
- **C3, issue 1912:** `ase::ui::select_on_design` makes the window that was current at the key
  current again after the old mode's end. Row R1 by the real key. The queued traces are
  plotted, then the new mode is up on the schematic.
- **C4:** the bold traces come back after a plot that plots nothing (`wviewer::plot_undo_open`,
  `wviewer::plot_undo_back`). Row V9.
- **C5:** rows V8 and V6 hold that a partly refused plot keeps what it drew and is one undo step.
- **C6:** the ASE-L window closed while the mode is up: one true sentence, the plot step not
  asked (`ase::ui::dp_gone_words`, `sod($key,live)`). Row E3.
- **C7:** rows V5b and T5b; one unreachable guard removed, one kept with its caller named.
- **Suite now:** `test_sod_rect_toggle_1907`, 23 checks without a display, 36 on the display arm.
- **Left:** an empty strip that was there BEFORE the plot stays when the net sent to it is
  refused (a tab's own blank strip); the strip a new tab, subwindow or Replace starts with
  stays when its signal is refused (Signal Browser and Calculator only, base the same); no row
  for the renumbering of the Replace settle's strip index; 1912 measured with the design in
  the first tab only.
- **Decisions that are the user's:** a second Ctrl-4 with picks queued plots them (the other
  reading: drop them and start over); the two sentences for a closed ASE-L window; whether an
  existing empty strip should be filled by the first net that draws.
- **New defects beside the stage:** `test_results_select` (SEL462, SEL468, SEL469),
  `test_wave_sigbrowser_keys` (BK22; BK29, BK31 on the display arm) and
  `test_wave_sigbrowser_0312` (BF21a, BF24a, display arm) are red on the base build under
  `run_suites.sh`; the first two are not registered. A `highlight=true` device the user
  highlighted by itself loses its colour at the first clear pass with none of its nets
  highlighted (before this change too).

Driver: ran `test_sod_rect_toggle_1907` (23 and 36), `test_sod_rect_1902` (52),
`test_sod_take_back_1903` (35), `test_sod_colours_1906` (47), `test_issue_stamp`,
`test_startup_quiz` myself after the close: all PASS. The receipt's "CLAUDE.md is over its
limit" counts bytes; in characters it is under (`wc -m`). Checkpoint commit made in the clone.

### B-fix — 2026-12-04 21:00 — `receipts/B-fix.md` (54 minutes)

State: done, uncommitted in the clone on top of the stage A checkpoint.

- **Engine:** `xschem hier_instances [<top file>]` (`hier_instances()` in `src/spice_netlist.c`,
  beside `hier_psprint()`, which is untouched): one element per schematic with its instances
  (name, symbol, type, the schematic it descends into, attributes, the symbol's template, the
  SPICE format as the netlister resolves it). It descends where a SPICE netlist writes the
  inside of a symbol (`hier_instances_expands()`, conditions cited from
  `global_spice_netlist()`, `spice_block_netlist()` and `hier_psprint()`). It keeps the
  selection (parked and put back), refuses while a placement, move or drawing is under way,
  and took 393 to 401 ms on `xschem_library/examples/0_examples_top.sch` (99 schematics, 3203
  instances; `xschem list_hierarchy` takes as long there). A second command,
  `xschem window_selection <win_path>`, reads another window's selection for the menu's state.
- **Promise rows** (band P, each on the disk and the memory undo engine): objects with an
  unsaved edit, modified flag, title, level and path, zoom and origin, highlights, pin markers,
  read-only flag, undo history (three rows), selection, nothing drawn, symbols in memory, the
  time the file was read at, undo switched off by a script, asked twice more; a control row
  shows what `xschem list_hierarchy` does to the same things.
- **Rule for a use:** on the instance (a whole word of an attribute's value, `name` and `lab`
  excepted, code blocks counted); else through the symbol's template when the netlister takes
  the token from it; else in the SPICE format itself. No letter case, as `ase::needs_eval`
  reads a name (`string equal -nocase`).
- **ASE-L:** `ase::ui::var_find` and the `var_find_*` procs; `ase::ui::pane_ctx_prepare`
  (a right-click selects the row, all four panes); the two entries in the pane's menu and in
  the Variables menu. Under a pick mode Find refuses and names Esc.
- **Suite:** `test_ase_find_var_1909`, 127 checks without a display (8 skips), 184 on the
  display arm. Red first: every band aborts on the base build; nine C guards and sixteen Tcl
  guards taken out, each with its row red. Rows of `test_ase_window` (W1c) and `test_ase_core`
  (BN10 widened to Find's one `xschem netlist`, BN10c new) brought along.
- **Left:** no row for the refusal on an ancestor window nor for the action log during the
  scratch netlist; not driven: the tabbed interface off, a simulation running, Find next after
  the design window was closed; the scratch netlist is a real `xschem netlist` (the Netlist
  button changes colour, `eval_netlist_postprocess` runs); an instance name with a dot cannot
  be walked to; `spice_ignore`d instances count as uses.
- **Its own slip, said by itself:** two probes let the autosave write
  `xschem_library/examples/poweramp~.sch` in the clone and in the base copy; removed.
- **Decisions that are the user's:** the driver's choices as built; Find refuses under a pick
  mode; no letter case although the pane allows `wn` and `WN` as two rows; whether an element
  the netlist leaves out should be found; a use whose sheet cannot be opened is passed over.
- **New defects beside the stage:** (1) every hierarchy walk (`xschem list_hierarchy`,
  `xschem netlist`) zeroes the time the file was read at, so the "file changed on disk" checks
  are off afterwards and `xschem check_symbols` calls every symbol newer (probe
  `/home/analog/gbs/B/p7.tcl`); (2) `xschem list_hierarchy` also drops the selection and leaves
  `current_dirname` on the last sheet's directory; (3) the memory undo engine loses 70 bytes
  per walk (`mem_pop_undo()` pushes for `redo == 4`; probe `/home/analog/gbs/B/p10.tcl`).

Driver: the base copy shows two more ignored autosave files than at its making
(`nand2~.sch`, `tb_test_evaluated_param~.sch` under `xschem_library/examples`): suites run with
its build wrote them; the tree's tracked files are unchanged there. Defect (1) is on Find's own
path (the scratch netlist is such a walk): the verifier measures it, the close agent cures it.

### B-verify — 2026-12-04 21:27 — `receipts/B-verify.md` (24 minutes)

State: done. Two blockers, three shoulds.

- **Engine under attack:** held for embedded symbols, generators, a missing schematic,
  `schematic=` on an instance, vector instances, self and mutual recursion (ends in
  milliseconds), a lower sheet with and without the top, odd tops, a second tab or window, the
  refusals during a wire or a move, a read-only window, a deleted file, an untitled sheet,
  Tcl failing inside the walk, pixels (0 differ), 220 calls in a row (flat, memory steady),
  valgrind (no invalid access, no leak of xschem's).
- **Findings:** (1) blocker by the brief's rule, memory undo engine only: the sheet's header
  text is emptied and the next save writes the file without it; the base loses it the same way
  after `list_hierarchy`, `netlist` and one plain undo; (2) should: the redo history is cut on
  both engines, as the base walks cut it; (3) blocker: when the netlist is asked the design
  window is not where it was: the netlister's marks appear, the Netlist button turns red, a
  selected wire is not selected again, the file-read time is zeroed, the user's
  `netlist_postprocess` hook runs on the scratch folder; (4) should: attributes that are no
  expression count (`spiceprefix=X` for a variable `x`; `model=`, `schematic=`, `footprint=`),
  and comment lines of a code block; (5) should: eight guards no row holds and one row that
  passes for another reason; (6) note: the action log line names no variable; (7) note: a top
  that is a symbol or a directory is listed, a top under another spelling is listed twice;
  (8) note: the netlist reader (a nested `.subckt`, `.control` lines, a continuation with
  blanks before `+`), and a net named like the variable becomes a stop with a sentence that is
  not true for a net; (9) note: Find next after the design window was closed gives the wrong
  reason; (10) note: a rubber-band selection under way is not refused (state unchanged).
- **Defect (1) of the fix receipt, measured:** after `xschem list_hierarchy` or
  `xschem netlist`, when the file changes on disk behind the window and the user saves, the
  question "Has been changed since opening. Save anyway?" no longer comes and the other
  writer's work is overwritten (base and clone, both engines). Find's scratch netlist leaves
  the window in that state. Cure tried in the copy (the time saved and put back in
  `hier_psprint()` and the five netlisters): holds for `list_hierarchy` and the SPICE netlist.
- **Not measured:** a simulator really running; the entry chosen with the pointer on the
  posted menu; the editor's real save dialog; Find with the memory undo engine on the user's
  path; the 70-byte leak of the fix receipt did not show.

Driver: the user's own setup runs the disk undo engine (`undo_type` is not set in their
`xschemrc`), so finding 1 is not on their path; it is still a file written without its header,
and is cured at its root. Numbers 1913 (the file-read time) and 1914 (the header text on the
memory undo engine) checked free and given to the close agent. Driver's choice for finding 4:
attributes that name a thing and give no value do not count (`name`, `lab`, `spiceprefix`,
`model`, `schematic`, `symname`, `footprint`, `device`, `type`), nor comment lines of a code
block.

### B2-fix (close) — 2026-12-04 23:01 — `receipts/B2-fix.md` (about 95 minutes, box 70)

State: done, uncommitted in the clone. C changed in `src/spice_netlist.c`, the four other
netlisters, `src/in_memory_undo.c`, `src/scheduler.c`, `src/xschem.h`.

Cured, each with rows seen red (on the base build or in the throwaway copy with the guard out):

- K1 (blocker): a Find that asks the netlist leaves the design window as it was.
  `ase::ui::var_find_hold` / `var_find_release`, `xschem selection_park` / `selection_unpark`,
  `xschem netlist -internal`, `sim_buttons_keep()`, `xschem get view` / `xschem set view`.
  Two things beyond the verifier's list: `xschem hier_instances` itself turned a green Netlist
  button grey, and from a lower sheet the round trip lost the view.
- K2 (issue 1913): the time the file was read is kept across `hier_psprint()` and the five
  `global_*_netlist()` drivers. New suite `test_walk_keeps_file_time_1913`.
- K3 (blocker, issue 1914): the memory undo engine keeps the header text (`Undo_slot.hptr`,
  `mem_serialize_slot()`, `mem_restore_slot()`). New suite `test_mem_undo_header_1914`.
- K4: attributes that only name things are no use (`ase::ui::var_find_naming`), nor is a
  comment line of a code block (`var_find_code_text`). The list is the driver's choice.
- K5: the netlist reader (continuation lines, nested `.subckt`, `.control`) and the sentence
  ("names", for a net or a subcircuit of that name too).
- K6: `hier_instances()` keeps the Redo history (the sheet read back with `pop_undo(2, 0)`, the
  three undo pointers put back). A Find that asks the netlist still ends it, as a netlist does.
- K7: a row for each guard the verifier found unheld.
- K8: one action-log line per Find, naming the variable and which entry; `hier_instances`
  refuses a top that is a symbol, a directory or no file; the sentence for a closed design
  window.

Also cured: row P3 of `test_vhdl_component_index_1611` was red in the clone since the fix
agent (a second `check_lib(1,` line spelled through a pointer); the line is respelled.

Driver:

- Read the C: `in_memory_undo.c` (every stack `Undo_slot` in `move.c` is zeroed before
  `mem_snapshot_alloc()`, so the new `my_free` of `hptr` is safe; the snapshot restores of the
  fluid passes now carry the header text too, no row), the five netlisters, `hier_instances()`
  with the undo pointers (followed by hand for "nothing undone", "edits undone" and "ring
  full" on both engines against `push_undo()`, `pop_undo()`, `mem_push_undo()`,
  `mem_pop_undo()`), the selection doors, the dispatcher branches. `make -C src`: nothing to
  build, no warning.
- Ran myself, final build: without a display `test_ase_find_var_1909` 170,
  `test_walk_keeps_file_time_1913` 38, `test_mem_undo_header_1914` 20,
  `test_sod_rect_toggle_1907` 23, `test_ase_core` 695, `test_issue_stamp` 102,
  `test_startup_quiz` 318, `test_vhdl_component_index_1611` 18, `test_undo_dir_fail_1725` 28;
  on the display arm `test_ase_find_var_1909` 281, the two new suites 38 and 20,
  `test_sod_rect_toggle_1907` 36, `test_sod_colours_1906` 47, `test_sod_rect_1902` 52,
  `test_sod_take_back_1903` 35, `test_ase_window` 392, `test_startup_quiz` 403. All PASS
  (`/home/analog/gbs/driver/B2_nogui.txt`, `B2_gui.txt`).
- The receipt's new defect 2 (pixels that differ from a redraw right after a Find) is NOT a
  defect of Find: `ase::ui::design_window` alone (Session > Design Window) gives the same
  pixels, and they sit at the pointer (`/home/analog/gbs/driver/c3d.tcl`: the pointer is in
  the middle of the box that differs). It is the editor's own pointer mark, drawn when the
  raised window gets the pointer, and a script's redraw takes it away. `xschem hier_instances`
  followed by an unselect and a select differs from a redraw in no pixel (`px.tcl`, `px2.tcl`).
- Small, left: `xschem netlist -internal` keeps the two button colours in `buttons[]` and
  frees them only when a netlist was written.

For the end of the batch (the driver files them):

- The user's decisions: the list of naming attributes and whether a `;` comment or a `*` line
  outside a code block counts; one log line per Find with the moves held; whether Find's
  netlist should keep the Redo history; the memory engine's header text now follows the undo
  history as the disk engine's does.
- Beside the stage: `ase::with_design_current` does not put the view back on the lower sheet
  it returns to (Find repairs it for itself; Netlist and Run from a lower sheet not measured);
  `xschem list_hierarchy` and every netlist end the Redo history (base too); a top that is the
  same file as a lower sheet under another spelling is listed twice; on the display arm
  `test_placement_preview_doors` and `test_paste_modify_flag_0244` did not finish in 900 s
  under load on the base build either; `test_ase_dialogs` G2sens red on the display arm of
  the base build.

### C-fix — 2026-12-04 23:31 — `receipts/C-fix.md` (24 minutes)

State: done, uncommitted in the clone; Tcl only.

- `wviewer::strip_bindings`: Ctrl-Shift and Alt-Shift on both wheel spellings, through
  `wviewer::wheel_bind` with the new words `ctrlshift` and `altshift`; Ctrl-Alt-Shift bound to
  nothing. `wviewer::wheel`: the two words call `wviewer::wheel_zoom` with `axis` `x` or `y`,
  the strip taken from the event's own pixel (`wviewer::strip_at_pixel`). The plain, Shift and
  Ctrl arms are untouched.
- Suite `test_wave_wheel_axis_1910` (18 checks without a display, 88 on the display arm), red
  first on the base build (10 of 18 and 39 of 88). Row G1s of `test_wave_viewer` lists the new
  sequences. Spec item 19 of `doc/claude/specs/waveform_viewer.md`, quiz question
  `wv-wheel-one-axis` (new topic `Waveform viewer zoom`), issue file 1910 (`open=4`).
- The engine answers `xschem get graph_axis_wheel_map` for a pixel inside the plot box and
  anchors there (X: the value under the pixel is the same before and after).
- Not cured, on the new chord's path: a Y zoom step that changes the height of the plot box
  moves the value under the pointer (the engine reserves a second row under the box on
  demand: `setup_graph_data`, `graph_sweep0_fits`). Ctrl-wheel over the Y numbers does the
  same on the base build (row CV2c of the unregistered `test_wave_axis_zoom`). A cure in the
  viewer was built and taken out (it oscillated).
- Reported only: on a graph embedded in a schematic Ctrl-Shift-wheel is the Shift-wheel X zoom
  and Alt-Shift-wheel goes to the canvas; under `src/cadence_style_rc` Alt-Shift-wheel on the
  canvas is the bus index step of the selection; the bind assumes Tk's `Alt` (the modifier
  that carries `Alt_L`), as the viewer's `<Alt-ButtonPress-1>` does already; left Alt+Shift
  and Ctrl+Shift are Windows' default hot keys for switching the input language and layout.

Driver: read the diff of `src/wave_viewer.tcl`; ran `test_wave_wheel_axis_1910` on both arms
(18 and 88, PASS), `test_wave_grid` on the display arm (762, PASS), `test_issue_stamp` (102).
The Y anchor defect goes to the close (the driver looks at the engine's row rule in a copy
of its own meanwhile). The user's decisions for the end: Ctrl-Alt-Shift-wheel does nothing;
the two chords take the strip under the event while Ctrl-wheel keeps the pointer mirror;
whether the embedded graph and the canvas get the chords; Alt-Shift on Windows.

### C-verify — 2026-12-04 23:53 — `receipts/C-verify.md` (20 minutes)

No blocker, one should, eleven notes. Probes in `/home/analog/gbs/C/verify/`.

Held: on the base build Ctrl-Shift-wheel was the Ctrl zoom of both axes and Alt-Shift-wheel
the Shift pan; in the clone Ctrl-Shift-wheel changes X alone on every strip of the subwindow
and Alt-Shift-wheel Y alone on the pointed strip, anchored; Ctrl-Alt-Shift changes nothing;
of 96 gestures run on both trees 64 lines are the same text and the 32 that differ are the
three chords; Lock and NumLock; the Signal Browser and the tab bar; two viewers; right after
a tab switch; two subwindows; logarithmic X and Y over 160 steps; a squeezed viewer; a chord
during a pan, a cursor drag and a strip reorder. Every guard has a row.

Findings:

1. should: a button-1 drag released while Shift or Alt is still down is not ended
   (`<Shift-ButtonRelease-1>` and `<Alt-ButtonRelease-1>` are `{break}` in
   `wviewer::strip_bindings`): a cursor stays grabbed, a strip reorder is lost. Base too; both
   new chords hold Shift.
2. note, a decision: over the legend the chords zoom the strip, as the three older wheel
   gestures do there.
3. to 12. notes: no divider between subwindows; the fallback of row WAP3 cannot be reached by
   an event; only the text row WAP6 holds the `break` of the new binds; a `<MouseWheel>`
   delta of 0 zooms out, as the older binds; an empty viewer's strip zooms; a wheel zoom is no
   step of the viewer's undo and logs nothing (both trees); Alt pauses a middle-button pan;
   one Alt-Shift step writes the drawn windows into the other strip of the subwindow, as
   Ctrl-wheel over the Y numbers does; no row with Lock, NumLock or a held button.

The defect the fix agent left, measured (`p3_defect1.tcl`, 240 steps a strip): transient
sweep, never; dc sweep, the plot box changes on 62 and 90 of 240 Alt-Shift steps and the
value under the pointer moves by up to 22.6 px, and 6 in then 6 out does not come back; ac
sweep, the box changes on 64 of 240 Ctrl-Shift steps and the Y under the pointer moves 13 to
14 px (the X never). Cause: `graph_sweep0_fits` tests the sweep's name against the first X
number and the bottom Y number.

Driver: built the cure in a copy of its own (`/home/analog/gopd`, patch
`/home/analog/gbs/driver/yrow.patch`): the row under the X numbers is a matter of the name
and the text size alone, never of a window (a name that could meet the widest X number has
the row for good, `time` never has it), and a Y number that meets a short name on the box's
bottom edge yields to it, as on a squeezed strip. The verifier's probes run on that copy:
box changed 0 of 240 in every case (transient, dc, ac; both chords), 6 in and 6 out comes
back at all 20 heights. The close agent puts it in with rows. This is a visible choice: the
user's to rule on.

### C2-fix (close) — 2026-12-05 00:32 — `receipts/C2-fix.md` (24 minutes)

State: done, uncommitted in the clone. C changed in `src/draw.c` (the driver's patch).

- K1, the plot box that changed height: `graph_sweep0_fits()` as the driver's patch writes
  it (the row under the X numbers reads neither window). Rows WK0, WK1, WK2, WK4 of
  `test_wave_wheel_axis_1910`, 11 of them red on the clone's build before the patch. Spec
  item 19, the issue file.
- K2, a drag let go with Shift or Alt down: new `wviewer::strip_release_modified`, the array
  `b1_down` (`wviewer::strip_drag_press`, `wviewer::strip_drag_release`, `wviewer::forget`),
  the two release binds of `wviewer::strip_bindings`. The press and the motion stay
  swallowed (issue 0149). Rows WR1 to WR5, red on the base build and under six mutations.
  Row CG-binds of `test_wave_viewer`; a sentence of `doc/claude/specs/graph_markers.md`.
- K3, rows: WL2 (no chord reaches a later bindtag), WL1 (Lock and NumLock), WA1 (the empty
  strip).
- The verifier's probes in the clone: box changed 0 of 240 in all twelve cases; in-then-out
  back at 20 of 20 heights; after a release with Shift or Alt the cursor is free.

Driver: read the diff of `src/wave_viewer.tcl`; `make -C src` had nothing to build; ran
`test_wave_wheel_axis_1910` (18 without a display, 137 on the display arm),
`test_wave_viewer` (59 and 536), `test_wave_axis_zoom` (370), `test_wave_grid` (762),
`test_issue_stamp` (102): all PASS.

For the end of the batch:

- The user's decisions: the row rule (a dc and an ac strip always spend the row under the X
  numbers; on a transient strip a wide Y number on the bottom edge is not drawn); a drag
  stands still while Shift or Alt is held and ends where the last plain motion left it; the
  chords over the legend; Ctrl-Alt-Shift-wheel does nothing.
- Beside the stage: a right-button box zoom let go with Shift down writes a reversed window
  (the engine's own gesture) and with Alt down is dropped, base too
  (`/home/analog/gbs/C/close/k2b3.tcl`); a press whose release never reaches the canvas
  leaves `b1_down` set until the next release; `test_wave_axis_zoom` is ALL PASS on both
  arms now and is in no list of `tests/run_regression.tcl`; rows BK22, BK29, BK31 of the
  unregistered `test_wave_sigbrowser_keys` are red on the base build.

### The driver's own pass — 2026-12-05 00:47 (before the gate)

No receipt: what the driver changed itself, on top of the three checkpoints.

- **Find in design, two repairs found by rehearsing the look steps** on `tb_bandgap` of
  `sky130_tests_ase`, started as the user starts it (`./sky130A/run.sh <sheet>`, off screen):
  - a variable the design does not name got "no instance and no line of its netlist uses
    it" and nothing more, while another variable's value held it: the sentence now says
    where the session names it (`ase::ui::var_find_session_uses`, `ase::ui::var_find_and`),
    or that nothing else does. Band Y of `test_ase_find_var_1909` and a row of band X.
  - the variable `VCC` had most of its "uses" on gates that carry the supply NET on an
    attribute: an attribute the format writes as a node of a subcircuit call is no use
    (`ase::ui::var_find_node_tokens`). Rows in band U. The driver's choice, the user's to
    rule on.
  Row NS2 of `test_ase_core` caught a second spelling of the analysis keys in the first
  repair; the list now comes from `ase::analysis_nonsetting_keys`.
  Measured: `test_ase_find_var_1909` 184 without a display and 296 on the display arm,
  `test_ase_core` 695, PASS. On scratch copies of four of the user's benches (trial build
  of the private tree and this clone's build) the number of uses of every variable is the
  same before and after the node rule.
- **The plot box that changed height** (stage C): the cure is the driver's, put in by the
  close agent (above).
- Issue 1915 holds what the crews and the driver found beside the stages and left;
  `NUMBERING.md` has the nine numbers.
- Row W7 of `test_ase_window` (the simulator's output before Stop) was red twice in the
  clone at load average 13 to 14 and red on the base build `/home/analog/gb07` in the same
  minutes: load, not the batch.

### The gate, first run — 2026-12-05 00:47 to 01:17

Full regression in the clone at `7180b0ac2`, from `tests/`, private display, two lanes:
`T1-RUN-END pid=1388075 cases=301 blocks=300 counted_failures=2 skips=151 elapsed=1797s`.
The two counted lines are one row and its harness line: row W7 of `test_ase_window` on the
display arm ("simulator produced output before Stop"). Nothing else is red on either arm.

W7 waits for the simulator's first byte. It was red on the base build `/home/analog/gb07`
in the same hour, with other sessions' simulations on the machine (load average 13 to 15).
The row's wait is 120 s now instead of 30 s (the reason is written at the row, and issue
1915 item 14 has it); `test_ase_window` alone on the display arm: 392, PASS. After the first
run the driver also added decisions to the open lists of the issue files 1907, 1909, 1910
and 1912 (text only). Both changes are in the tree the second run gates.

### The gate, second run — 2026-12-05 01:21 to 01:50: green

Full regression in the clone at `e5d55bd9a` (the tree the commits carry), from `tests/`,
private display, two lanes, no other run live in the tree (the run printed no line saying
one was):

`T1-RUN-END pid=1849455 cases=301 blocks=300 counted_failures=0 skips=151 elapsed=1742s end=2026-12-05 01:50:28`

Zero counted lines; `planned_cases=301`, ten more than at `7f86348f4`: the five new suites
in both lists. The skips are the same number as in the first run.

After the gate (below): the unregistered suites that name a proc the batch changed, on the
base build and on this one; the look steps rehearsed in the user's form in the user's tree.

### After the gate — 2026-12-05 01:51 to 01:55

- **The unregistered suites that name a proc the batch changed** (21, display arm, the base
  build beside this one; `test_wave_markers` left out, issue 1488): the two lists of verdicts
  differ in one line, `test_wave_axis_zoom`, 1 failed of 370 before and ALL PASS now. The
  reds of the base build stand in both: `test_ase_log_seam_0207` (19 rows) and
  `test_wave_sigbrowser_keys` (3 rows).
- **The commits**: the gated tree laid out as four on top of `7f86348f4` (pick modes; Find
  in design with issues 1913 and 1914; one-axis zoom; these records with issue 1915 and row
  W7's wait). The last one's tree is the gated tree but for this folder's crew brief, which
  stays out of the tree as in the earlier batches. Fast-forwarded into the user's tree and
  built there.
- **The look steps, in the user's form** (`./sky130A/run.sh <sheet>` of `tb_bandgap`, off
  screen, the user's tree's build): the rectangle takes one trace back and queues six, and
  the reverse when drawn again; Ctrl-4, a click, a second click and Esc say `nothing picked,
  nothing plotted`; Find in design goes to `V2` for `VCC` (1 of 3) and Find next is
  available; for `ABSVAR` it says the session names it in the variable `VCCGAUSS`.
- **The owed ledger** (backed up first): `rule` 1907, 1909, 1910 and 1915, and three `look`
  entries. The same decisions and looks are on a page for the user.
- **Find in design on the user's own benches**: scratch copies of the seventeen benches of
  the design workarea that have an `ngspice_state1`, with a build of the other tree with the
  batch merged in: every variable found, Find next round each, no sheet left modified.
- **The patch for the other tree** is cut from these commits and `7f86348f4` (issue 1906,
  whose own port was withdrawn) in a port folder outside this tree; its record is there.

