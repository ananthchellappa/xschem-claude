# Ledger — the repairs of issue 1915 (batch of 2026-12-05)

The driver's record: what was handed off, what came back, what the driver did itself.
Times are read from `date`.

## Before the crews

- 2026-12-05, morning: the user answered the 27 cards of the page for issues 1907 to 1915
  and wrote "answers submitted". The answers are recorded in the issue files (commit
  `63d9e547f`). Issue 1915: "Repair all fourteen"; items 2 and 12 are left by the user's
  rulings on their own cards.
- 12:20: the command `ngspice` is the user's own build since 11:56 (`ngspice-46+`; the
  distribution's 45.2 is still `/usr/bin/ngspice`). The machine has 20 cores, a load
  average of 17 to 31 from other sessions and no idle CPU.
- 12:22: baseline, a full regression of the untouched tree (`63d9e547f`) in
  `/home/analog/gopw`, pid 2356596, set to low priority (nice 15, idle I/O class) at the
  user's word. Base build copy `/home/analog/gb15` made before it started.
- Issue numbers 1916 to 1919 minted for the four stages (both checks of CLAUDE.md run over
  the three clones on this machine).
- 12:53: the user rebuilt their `ngspice` while the baseline ran (they are correcting its
  version text; it now reports `ngspice-54`). The baseline's simulator rows before and
  after that minute ran on two different binaries: its simulator reds are provisional.
- 12:55: the crews' tree is `/home/analog/gopw`, a copy of the base build, because the
  baseline is still running in `/home/analog/gopa`. Checkpoints `f7b39f431` (plan, ledger)
  and `fb282632b` (numbers 1916 to 1919).
- 12:56: crew A, fix agent launched (stage A, issue 1916).
- 13:04: the baseline ended: `T1-RUN-END pid=2356596 cases=301 blocks=300
  counted_failures=13 skips=215 elapsed=2479s` (this morning's gate on the distribution's
  simulator: 0 and 151). Red cases: `test_ase_optier_0963` (R3, R4, R5, X5),
  `test_ase_run_seed` (RS5), `test_opa_window` and `test_preview_name_inject_1601` on the
  display arm. No other regression run was live in that tree.
- 13:06: a triage agent launched on the baseline (which reds and new skips the user's
  simulator causes, which the load; report `/home/analog/gbs15/driver/baseline_triage.md`).
- 13:5x: the triage of the baseline came back (`/home/analog/gbs15/driver/baseline_triage.md`).
  Caused by the user's simulator build, product right, rows tied to 45.2:
  `test_ase_optier_0963` R3, R4, R5, X5 (the user's build has a sound `show` printer, so
  `ase::op_save_tier` picks the one-dump shape `d` where the rows expect `c`) and
  `test_ase_run_seed` RS5 (a deck with no seed draws what seed 1 draws on every run).
  Caused by load, green alone on both simulators: `test_opa_window` L13, L14b and
  `test_preview_name_inject_1601` B14, B16. The 64 more skips are `test_opa_engine`'s
  second pass (66 new, intended) less two `PS12` rows that now run. Handed on: the sentence
  of `ase::campaign_notes` about an unseeded campaign is untrue on the user's build;
  `test_op_dump_altshow` is in no list; no registered row is known to run shape `d` on a
  real simulator; `opa::_solved` gives a solve 5 s and puts the inputs back.
  These become stage E (issue to be minted at the next checkpoint) and two more rows of
  stage D.
- 13:36: crew A, fix agent back after 40 minutes (`receipts/A-fix.md`). Items 1, 3, 5 and 6
  cured; item 7 as written not found (no loss of the two strings measured), but on the same
  road a failed netlist kept its tables and an undo step, and a hierarchical print
  cancelled at its dialog left the window unpainted: both cured. New suite
  `test_walks_leave_window_1916` (74 checks without a display, 110 on one; 33 and 47 red
  on the base build). Handed back: a current-level netlist leaves an undo step (first Undo
  does nothing, on the base build too); `xschem netlist -noalert` raises two modal boxes
  when the netlist directory cannot be made; `test_undo_link_symbols` leaves a `~` file
  in the tree. Four decisions for the user (the selection given back too; whether
  `xschem netlist` keeps the selection; the hierarchy listing no longer draws; the words
  of the new refusal).
- 13:36: crew A, verify agent launched (netlists byte for byte against the base build in
  every format, both undo engines after a failed and a good netlist, the print and list
  doors, the callers of `ase::with_design_current`).
- 13:56: crew A, verify agent back after 20 minutes (`receipts/A-verify.md`): no blocker,
  three shoulds, six notes. Netlists byte for byte the same on the base build and the
  clone (840 example and 735 bench netlists per build, five formats, hierarchical,
  current-level and internal). Undo and redo after a failed netlist as with no netlist,
  20 of 20. Shoulds: after a hierarchical print every line is drawn thicker (older cause,
  row P green with it); three guards no row holds (one of them loses a Redo); a
  current-level netlist leaves an undo step (met, not made). Notes: `-noalert` still
  raises boxes; a trip whose window is closed mid-trip hands its view to another window
  on the same sheet (made by the stage); instance boxes after the round trip; a symbolic
  link as last path component read only.
- 13:56: crew A, first close agent launched (the print's line width, the three guards, the
  undo step of a current-level netlist). A second close agent takes the notes.
- 14:17: crew A, first close agent back after 20 minutes (`receipts/A2-fix.md`). Cured,
  rows red first: the line width and its floor after a hierarchical print (0 pixels differ,
  was 12151); the three guards (each break turned only its own rows red); a current-level
  netlist no longer leaves an undo step, in the five netlisters (Shift-N by its key).
  Suite 93 checks without a display, 135 on one (44 and 61 red on the base build).
  Handed back: `xschem print ps_full|pdf_full` and the sized `xschem print` raise the
  line-width floor the same way (base too); `test_netlist_log` runs nothing under
  `run_suites.sh`; `test_undo_link_symbols` leaves a `~` file. Decision for the user:
  after a current-level netlist the Redo history is now kept, after a hierarchical one it
  still ends (the ruling on item 2).
- 14:17: crew A, second close agent launched (the print siblings, the window closed in the
  middle of a trip, `-noalert`, the instance boxes, a symbolic link; then the stage's
  final state).
- 14:57: crew A, second close agent back after 39 minutes (`receipts/A3-fix.md`). Cured:
  every print verb leaves the line width and its floor as they were (`linewidth_back`;
  the only-probes view too; no golden picture differs in the 24 suites that print); a
  trip knows the window it left; `-noalert` raises no box; a symbolic link as last path
  component has a row. Suite 109 checks without a display, 160 on one. Left: instance
  boxes after a trip from a sheet with an unsaved edit move by up to 1.6 units (a row with
  a bound). Decisions for the user: the view after `xschem print ps_full|pdf_full`;
  `xschem netlist` into a directory that cannot be made answers 1 also without
  `-noalert`; pages of a hierarchical print are always the whole sheet now (on the base
  build the first page followed the window's zoom). Handed to stage D:
  `test_key_graph_context`, `test_selflog_output` and `test_undo_link_symbols` leave
  `~` files; `test_selflog_output` and `test_netlist_log` give no result under
  `run_suites.sh`; `tests/wire_stub_netlabel.tcl` band B5 red on both builds.
- 14:57: checkpoint `5d704901b` (stage A, issue 1916). Four agents, 12:56 to 14:55.
- 14:57: checkpoint `90a238025` (ledger, stage E in the plan, number 1920). Crew B, fix agent launched (stage B, issue 1917).
- 15:30: crew B, fix agent back after 33 minutes (`receipts/B-fix.md`); Tcl only, no C.
  Item 9: a right-button box let go with Shift or Alt down zooms as drawn
  (`wviewer::btn3_filter`, `wviewer::btn3_motion`; the Alt half had a second cause, any
  motion with Alt down ended the box). Item 10: a Y wheel step writes one strip's Y.
  Item 11: the wheel zooms, Z, Ctrl-z and View > Zoom In/Out are undo steps
  (`wviewer::zoom_step`, `zoom_burst`, `zoom_clock`), a burst of steps under 500 ms
  apart is one step, one log line per notch. New suite `test_wave_zoom_steps_1917` (107
  checks on a display, 18 without; 73 and 17 red on the base build); question
  `wv-zoom-undo`. Handed back: an X zoom or pan of the wheel still writes every strip's
  shown Y into the model (same family as item 10); CLAUDE.md over its own
  limit (the driver's check: that figure counts bytes; in characters, `wc -m`, the file is
  under the limit, so nothing is owed). Four decisions for the user (the viewer loses the
  engine's reversed-axis Shift gesture; which zooms are undo steps; the burst rule; the
  log line).
- 15:30: crew B, verify agent launched.
- 15:55: crew B, verify agent back after 25 minutes (`receipts/B-verify.md`): no blocker;
  items 9, 10, 11 red on the base build and gone in the clone. Two shoulds: an X zoom or X
  pan of the wheel fixes every automatic Y (base and clone; two more doors of the family:
  View > Fit, box zoom + Y pan + next run); no row runs the real `wviewer::zoom_clock`.
  Notes: the right-button box writes no log line, so a replay of a session with a box ends
  on other windows; both buttons with Alt leave the box standing; `u` after an X pan
  answers nothing; the `$T == 5` test of `wviewer::btn3_filter` is held by no row. Embedded
  graph: base and clone logs identical. Left by the verifier: no real X events (no
  xdotool), a Direct Plot that replaces a strip, step time on a large result,
  `test_wave_markers` and `test_wave_sigbrowser_keys` not run.
- 15:57: crew B, close agent launched (the two shoulds, the `$T == 5` test, row ZY3 through
  the real load).
- 16:32: crew B, close agent back after 36 minutes (`receipts/B2-fix.md`). An X zoom step
  and an X pan of the wheel write X alone (`wviewer::view_x_step`, `wviewer::wheel_zoom`,
  `wviewer::pan_x`): a Y on automatic range stays automatic. A row on the real
  `wviewer::zoom_clock` (ZA2), band ZN, row ZY3 through `wviewer::attach_raw`; row GZ6 of
  `test_ase_plot_difference_1727` brought along (it asserted the defect). The `$T == 5`
  test of `wviewer::btn3_filter` kept, with a sentence. Suite 124 checks on a display, 19
  without. Left under Open: View > Fit writes fixed numbers for every strip (another
  mechanism, `wviewer::fit`); a box zoom on new data refits by the rule of issue 1733.
  Not run: `test_wave_markers`, `test_wave_sigbrowser_keys`, `test_ase_persist`,
  `test_ase_plot`, `test_results_select`. Decisions for the user: after a zoom in X the
  next run fits every Y nobody zoomed to the wave inside the kept X window; a saved
  session holds the X window and no Y after an X step; whether View > Fit leaves the axes
  automatic; and the four of the fix agent, the X pan as an undo step, the right-button
  box writing no log line.
- 16:33: checkpoint `1eb5bca32` (stage B, issue 1917). Three agents, 14:57 to 16:32.
- 16:34: crew C, fix agent launched (stage C, issue 1918).
- (crew C) fix agent back (`receipts/C-fix.md`). Item 4: a device the user highlighted
  by itself keeps its colour (`Hilight_hashentry.own`, `hilight_inst_own()`,
  `hilight_inst_own_value()`, `propagate_hilights()` and ten more functions of
  `src/hilight.c`; snapshot rows get a 7th word, 6 words still read). Item 8 settled by
  valgrind: on the base build the memory engine loses the six strings of every slot ever
  filled and nothing per walk; `mem_delete_undo()` frees them; `mem_pop_undo()` pushes for
  `redo == 0` only and sets colours from the highlight table after the restore. Cured on
  the way (defect 8 of issue 1918): the base build dies with signal 11 on the memory
  engine (more edits than the history holds, a hierarchical netlist or
  `xschem list_hierarchy`, undo to the oldest step); a device lit through its net lost its
  colour at every reload; a label found by a name search lost its highlight at the next
  net cleared; a pick mode's entry and exit lost a `highlight=true` device's own
  highlight. New suite `test_own_hilight_stays_1918` (70 checks without a display, 72 on
  one; 46 and 48 red on the base build), question `device-own-highlight-stays`. Seen once,
  not reproduced: `test_selection_dim_1769` red (13 rows) right after a stalled suite was
  stopped on the same display. Decisions for the user: the device keeps its own colour
  also while a net it sits on is highlighted in another; on the memory engine highlights
  no longer travel with undo and redo. For stage D: `test_fluid_*` /
  `test_drag_keeps_selection` leave `tests/from_user/before_3~.sch` and `before_5~.sch`.
- 17:22: crew C, verify agent launched.
- (crew C) verify agent back (`receipts/C-verify.md`): no blocker. Items 4 and 8
  reproduced on the base build and gone in the clone; memory against disk engine step by
  step, 14 random sequences: no line differs in the clone (before the change 17 to 123
  steps differed); valgrind clean; the disk engine with the option off identical; the
  eleven pick-mode suites green; `test_selection_dim_1769` three times green. Two shoulds:
  a `xschem hilight_snapshot` value written by the clone is refused by a build without the
  change; the issue file's "with the option off nothing changes" is false (a label found
  by a name search keeps the search's colour). Notes: `if(set)` in the own arm of
  `propagate_hilights()` held by no row; a pass costs 7 to 17 microseconds more, inside the
  spread; a renamed or deleted device leaves its own row. **A new defect that is not this
  stage's, on both engines and both builds**: with the history full, five undos, one new
  edit, then undo to the end walks into steps of the abandoned branch (probe
  `/home/analog/gbs15/C/v_ring.tcl`). The driver files it.
- crew C, close agent launched (the snapshot value, the sentence, `if(set)`, the rename).
- 18:03: crew C, close agent back (`receipts/C2-fix.md`). The own mark of a snapshot is a
  record key of its own after `markers`, the rows of `nets` have six words again: a value
  written by the clone is put back by the base build (probe `c_snap.tcl`). `if(set)` out
  of the own arm. Rows K12, P2, P3, W3; suite 72 checks without a display, 75 on one.
  Left in Limits: a renamed device leaves its row under the old name (a rename goes
  through `new_prop_string()` from five places and its undo needs a hook in the disk
  engine). Decisions for the user: the own highlight wins over the net's colour; the
  memory engine no longer carries highlights in undo steps; a label or pin found by a
  search keeps the search's colour after its net is cleared (default setting); whether a
  renamed device takes its highlight along. Observation, not followed: band W's
  `xschem new_schematic destroy` leaves the tabs of W1 and W2 open.
- 18:05: checkpoint `4763a239d` (stage C, issue 1918). Three agents, 16:34 to 18:03.
- 18:05: number 1921 minted for the verifier's undo history defect; stage F added to the
  plan. Stage D gets two more hand-overs (autosave files of `tests/from_user`).
