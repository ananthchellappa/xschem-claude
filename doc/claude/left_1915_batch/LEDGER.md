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
- 18:06: checkpoint `2dabc8d4a` (ledger, stage F in the plan, number 1921).
- 18:07: crew D, first fix agent launched (parts 1, 2, 5, 6 of stage D: the reds, the
  suites no list runs, the suites that leave files).
- 19:00: at the user's word ("give me an interactive web-page artifact for needed decisions
  from me") the decisions of stages A to C are on a page: 22 cards (nine to decide, thirteen
  to confirm), https://claude.ai/artifact/AnFMqNShwHJzeLTudMYgbn, source
  `/home/analog/opx_spike/rulings_1915/`. A read-only checker goes over the card texts.
- 19:02: crew D, first fix agent back after 58 minutes (`receipts/D-fix.md`); no product
  code changed. The reds of item 13 were the rows, not the product (the repaired suites
  are green with the base binary): `test_results_select`, `test_wave_sigbrowser_keys`,
  `test_wave_sigbrowser_0312`, `test_ase_log_seam_0207`, `tests/wire_stub_netlabel.tcl`.
  61 suites registered (51 entries without a display, 61 on one: 112 planned cases more).
  31 suites set `autosave_backup` 0, so none leaves a file beside a sheet of the tree
  (`test_no_untitled_litter` rows F1 to F4); 30 suites that said ALL PASS with no row run
  (no action log) now say SKIP, and `run_suites.sh` runs such a suite again with a log
  directory of its own. Left red: G2sens of `test_ase_dialogs` (the Choose Analyses form
  for `sens` shows the four AC boxes whatever the mode: the user's decision). New, in no
  list: `test_rotate_stretch_short_0104` has one wiring row red on the display on both
  builds; `test_raw_read_dispatch` does not end on the display arm. Not measured: the 112
  new cases under two lanes.
- 19:04: checkpoint of the first pass; crew D, second fix agent launched (parts 3 and 4).
- 19:07: the user: "done. All questions on artifact answered". Read from the page (22 of
  22, no notes). Decided: the undo history defect, "File it and leave it" (stage F is not
  run; issue 1921 filed open); View > Fit, "Repair: after Fit the axes are automatic";
  which zooms `u` takes back, "Every zoom: also the box, a drag on the axis numbers, and
  Fit"; after a zoom in X, as built; the box let go with a modifier, as built; a netlist
  on the sheet shown, "A netlist keeps the selection everywhere"; a label found by a
  search, as built; a renamed device, "Leave it as a limit"; the entries of the last page,
  "Clear all seven". The thirteen Confirm cards: all as built ("Yes: twelve" among them).
  Recorded in issues 1915 to 1918 and 1921. Two stages added: G (issue 1922: Fit and the
  zooms of the undo) and H (issue 1923: a netlist keeps the selection).
- 19:08: the owed ledger backed up (`/home/analog/opx_spike/owed_backup_1205c`), then
  cleared on the user's word: `rule` 1907, 1909, 1910, 1915 and the looks
  `pick_rectangle_takes_back_1907`, `find_in_design_1909`, `wave_one_axis_zoom_1910`.
- 19:09: checkpoint `d61652f71` (the rulings recorded, issue 1921 filed, stages G and H,
  numbers 1922 and 1923).
- 19:12: the read-only checker of the page's cards back: nothing false, nine cards
  misleading or incomplete (the search that gives a label its own highlight is one on an
  attribute other than the net's name; with Enable highlight connected instances on, Undo
  on the disk engine shows a device on a highlighted net coloured where it went plain;
  the zoom keys join a burst too; the `f` key fits too; every zoom as an undo step needs
  log lines that replay it; a third choice left out on the print's view; "twelve repaired"
  was ten at the time). The page republished with each correction marked; the user told.
  Stage G of the plan corrected (commit after `d61652f71`).
- 19:42: crew D, second fix agent back after 38 minutes (`receipts/D1b-fix.md`); no
  product code changed. The three suites that "did not finish under load" sat in a modal
  dialog from their first second (`test_dialog_answer` in `scratch.tcl` answers one, with
  a bound); SWK17 parks the real pointer; `test_preview_name_inject_1601` waits for the
  file listed on screen; `test_opa_window` rows L13a, L14c. Four more planned cases. The
  product's, described and not cured: the OP Analyzer undoes the user's last choice when a
  solve is not answered, and the sentence that says so is gone one solve later; on a
  display `xschem netlist` aborts (`free(): invalid pointer`) inside
  `test_raw_read_dispatch` once the alert for a missing schematic is answered, on the base
  build too. Not known: why no answer came in the baseline's OP Analyzer run (the user's
  simulator was rebuilt at 12:53, during that run: the driver's guess).
- 19:44: checkpoint of the second pass; crew D, verify agent launched.
- crew D, verify agent back (`receipts/D-verify.md`). The 116 newly registered
  case-and-arm pairs all pass started the way the driver starts a case, one at a time; the
  repaired rows are red on the base build with its text and green in the clone, and
  breaks on purpose turn them red for their own reason; none of the 31 autosave suites is
  about autosave. One blocker for the gate: `test_scripted_shape_undo` leaves
  `tests/untitled~.sch` when started driver-shaped (older registered cases do the same on
  the base build). Three shoulds: the by-word detector of `test_results_select` misses a
  read through an alias; no row holds the second attempt of `run_suites.sh`;
  `test_dialog_answer` does not bound a dialog in another toplevel. **The abort located,
  not cured, on the base build too**: `global_spice_netlist()` frees
  `xctx->hier_attr[xctx->currsch - 1]` with `currsch` 0, in a context borrowed while the
  `update` of `load_schematic()` served another window's Expose and `new_schematic()`
  refused the way back; reached from scripts, the plain two-window case ends well
  (`/home/analog/gbs15/D/v_rrd_cut.tcl`). The rebuild of the user's simulator at 12:53 does
  not explain the baseline's OP Analyzer reds (the case started after 13:01).
- crew D, close agent launched (the blocker, the three shoulds, three notes).
- 21:43: crew D, close agent back after 81 minutes (`receipts/D2-fix.md`); no product
  code changed, nothing built. The blocker was a class and not one suite: started the way
  the driver starts a case, 27 cases without a display and 9 on one left an autosave file
  (most of them in `tests/`, two beside a sheet of the tree). Cured per suite
  (`autosave_backup` 0 in 25 more, a scratch `$PWD` for the children of 7, two that need
  the autosave remove their own file) and held for the next one: `test_no_untitled_litter`
  is the last entry of both lists and its row G1 reads the arm's startup directory. The
  three shoulds cured with rows seen red (SEL477, TL12, H4), HY3 in two suites. After the
  cures all 177 display cases pass driver-shaped; the 242 without a display were measured
  before the cures (238 pass, two reds are stage E's simulator rows, two were the agent's
  runner) and only the changed suites after. Issue 1919 now `open=9`. The user's, not
  taken: a private `$PWD` for the driver's arm without a display (row VL9 holds `tests/`
  today); row G1 makes a stray `tests/untitled~.sch` from a hand run a counted failure of
  the next regression.
- 21:47: checkpoint of the close pass; crew E, fix agent launched.
- 21:46: while crew E works, the driver drafted the next group of cards for the page from
  the open items of issue 1919 (`/home/analog/opx_spike/rulings_1915/new_cards_draft.py`:
  the netlist abort, the `sens` form, the OP Analyzer's unanswered solve and its 5 s
  limit, the loose wire end of `test_rotate_stretch_short_0104`, the regression's start
  folder). Not yet checked against the code by a second reader; not published.
- 22:20: crew E, fix agent back after 36 minutes (`receipts/E-fix.md`); Tcl only, no C,
  no rebuild. `ase::campaign_noseed_note` (said by `ase::campaign_notes`), the unseeded
  arm of `noise_seed_sentences` and the Seed label of the Campaign form now say what is
  true on both simulators; quiz `campaign-no-seed`; new suite `test_ase_real_sim_1920`
  (bands K, D, BG, NS: shape `d` of `ase::op_save_tier` on a real simulator) and helper
  `tests/headless/sim_kind.tcl`; `test_op_dump_altshow` registered; rows R3, R4, R5, X5 of
  `test_ase_optier_0963` and RS5 of `test_ase_run_seed` say what they mean on both
  simulators. Measured on the user's build and on 45.2. The user's: whether the product
  should know its simulator's kind; **on the user's build a campaign with no seed gives
  every point the same sample** (should ASE-L seed it itself?); the words of three
  sentences. New, described: `ase::stimuli_seeded` ignores the default seed of an ordinary
  run (the Tran form speaks of a deck with no seed while the deck carries one); section EE
  of `test_ase_campaign_1462` names simulators by fixed paths and counts a missing one as
  a pass.
- 22:22: checkpoint of crew E's fix pass; verify agent launched.
- crew E, verify agent back (`receipts/E-verify.md`): no blocker, four shoulds, six notes.
  Every changed or new case passes driver-shaped on 45.2 as well; breaks on purpose turn
  R7, K1, K2, NS3 and the dump rows red. **Reproduced through the Campaign form's Run: on
  the user's build a campaign with no seed draws one sample for every point, in every
  run** (on 45.2 every point and run differs; with a Seed both give each point its own
  draw and repeat it). Shoulds: the campaign note and the Tran footer are untrue when the
  bench's own options carry a seed row (`seed random`, `seed 5`); `ase::stimuli_seeded`
  ignores the default seed of an ordinary run; section EE of `test_ase_campaign_1462`
  runs two binaries by fixed path, never the one on PATH, and scores a missing one as a
  pass. The user's: whether ASE-L seeds a no-seed campaign itself on such a simulator;
  whether the product measures its simulator's kind; the words; the taller note.
- crew E, close agent launched (the four shoulds, notes 5, 7, 9).
- 23:11: crew E, close agent back after 32 minutes (`receipts/E2-fix.md`); Tcl only. New
  `ase::seed_source` (campaign, options, fresh, default, none) and `ase::campaign_seed_fresh`
  with the ngspice hook of that name; `ase::stimuli_seeded`, `ase::stimuli_seed_report`,
  `ase::campaign_noseed_note`, `ase::campaign_notes`, `noise_seed_sentences` and
  `ase::ui::nz_texts` say what the deck of the next run carries: a seed row of the bench's
  own options (a number, or `random`), the default seed ASE-L adds to an ordinary run, or
  none. Section EE of `test_ase_campaign_1462` runs the simulator on PATH too and prints
  `skip:` for a missing one. Quiz `run-default-seed`. Every changed sentence read in its
  widget on both simulators against runs (21 verdicts each). Issue 1920 `open=8`. The
  user's: six sentences to ratify; not built: ASE-L seeding a no-seed campaign itself, the
  product measuring its simulator's kind. New, described: with a campaign on and no Seed
  the Tran footer is silent about the seed a single run carries; a seed row the simulator
  refuses (`seed 0`) gets the no-seed sentence; row A11 of `test_startup_quiz` sat at its
  limit (the share of False questions), so the new question is a myth.
- 23:13: checkpoint of crew E's close pass; stage E done. Crew G, fix agent launched.
- 23:16: the driver: two small siblings the close agent of crew E described and did not
  cure go to the repairs after the review pass (the Tran footer silent about the default
  seed when a campaign is on with no Seed; a refused `seed 0` gets the no-seed sentence).
  Draft cards `campaign-seed` and `seed-words` added to the driver's draft.
- 23:40: **the user: "for next 8 hours, just go with your recommendations when you have a
  question, but save those decision points in a web-page artifact that you can present me
  when I ask".** In force until about 07:40 of 2026-12-06. Applied as: every decision that
  would have been a card is taken on the driver's recommendation and recorded as a card of
  a new front group ("Taken on my recommendation") of the batch's page, with what else
  there was and the commit it is in, so the user can overrule one without the rest. It
  does not reach what the standing rules reserve: no push, no write into the read-only
  trees, the `rule` and `look` entries of the owed ledger clear on the user's word only.
  Order chosen by the driver: stages G and H (already ruled), the review pass, the gate
  and the user's tree first; what is built on the driver's own recommendation follows as
  a second round with commits and a gate of its own.
- 00:02 (2026-12-06): the nine decision points taken so far are the front group of the
  batch's page (https://claude.ai/artifact/AnFMqNShwHJzeLTudMYgbn, version
  `1796540489-eece`), after a read-only check of every sentence
  (`/home/analog/gbs15/driver/night_cards_check.md`: seven of nine cards corrected). The
  check changed two choices: the OP Analyzer keeps its fixed 5 s limit (nothing measured
  says it ever cut off a working solve; the baseline's unanswered solves were not the
  limit), and the seed sentences stay as the crew wrote them (two shipped sentences on
  the same forms name the simulator the same way). Chosen and to build in a second round,
  after the first round's regression: the netlisters' guard after the alert, the `sens`
  form hides its AC boxes, the OP Analyzer's "inputs put back" sentence stays, ASE-L seeds
  a campaign with no seed itself, one hour of looking at `test_rotate_stretch_short_0104`
  (no wiring repair without the user). The baseline regression took 41 minutes at low
  priority: the driver's "three to four hours" for a gate was wrong.
- 00:13: crew G, fix agent back after 61 minutes (`receipts/G-fix.md`); `src/wave_viewer.tcl`
  only, no C. `wviewer::fit` blanks the ends of the axes it fits (so they stay automatic),
  is a step of the viewer's undo and writes `wviewer::fit <token>`; the right-button box
  and a drag on the axis numbers are steps too (`wviewer::zoom_moved`, `zoom_note`,
  hooks in `wviewer::btn3_filter` and `wviewer::strip_drag_release`) and write one line
  `wviewer::zoom_to <token> {<strip> {x1 v x2 v y1 v y2 v} ...}`, the new command that
  replays them. New suite `test_wave_fit_zoom_undo_1922` (91 checks on a display, 19
  without); quiz `wv-zoom-undo` corrected, new `wv-fit-auto`. Taken by the driver on the
  user's word of 23:40 and to go on the page: the words of the log line; the engine's own
  `xschem graph_axis_zoom` line is no longer written for a viewer axis drag; a Fit that
  changes nothing is no step, and `u` after Fit brings a set range back as a fixed range;
  `u` after a pan that follows a zoom takes back the zoom with the pan's window. New,
  described: a graph given an infinite X end stalls `xschem redraw` (reached by a script
  that writes it; other doors not searched).
- 00:15: checkpoint of crew G's fix pass; verify agent launched.
- crew G, verify agent back (`receipts/G-verify.md`): no blocker, four shoulds, five
  notes. Both promises hold as the user meets them (Fit from the menu and `f`, the next
  run twice as high and half as high on dc, tran and ac strips; `u` and `U` exact for the
  box, both axis drags and Fit; a gesture given up takes no step; pans take none; a mix
  on three strips in two subwindows; a replay of the logged lines; tabs, Shared X,
  cursors, a saved session; an embedded graph writes what it wrote). Shoulds:
  `wviewer::zoom_to` takes `1e400` and xschem stalls; five boxes inside each other end on
  equal X ends, logged, refused on replay (one step short); no row holds the fold of the
  live view state in `zoom_note` and `fit` (a bold trace would be lost at `u`); `zoom_to`
  refuses without a message. Notes: reversed ends taken as typed; text that is no number
  written before the refusal; **the Axes dialog with X max `inf` never returns, before
  the change too**; a tab not on screen when a run arrives keeps its old windows.
- 00:45: the driver, on the user's word of 23:40 (to go on the page): a typed `zoom_to`
  with reversed ends is ordered, not refused; the doors of the viewer (the new command,
  the Axes dialog, `apply_range`) refuse a value that is not a finite number, with a
  message, and the engine's redraw is not changed; an automatic axis of a tab that was
  not on screen when a run arrived is fitted when the tab is shown, if that is small.
  Crew G, close agent launched.
- 01:17: crew G, close agent back after 35 minutes (`receipts/G2-fix.md`); the viewer's
  Tcl only. `wviewer::finite_num` guards the new command, the Axes dialog and
  `apply_range` before anything is written (a value that is not a finite decimal number is
  refused with a sentence that says what to type; none of the three stalls any more);
  `wviewer::zoom_to` says why it refuses (`zoom_wins_why`) and puts reversed ends in order;
  a zoom that would end on equal ends is taken back and said (no step, no line); a tab
  that was not on screen when a run arrived has its unmoved automatic axes fitted when it
  is shown (`tab_view_moved`, `tab_freeze`), inside the 30-minute box. Rows FP8 to FP13,
  FD8e to FD8h, FD10, FU27 to FU31, FL10 to FL12, FX1 to FX3, FT0 to FT6; the suite is
  129 checks on a display, 35 without. Issue 1922 `open=4`. Left: the Axes dialog and
  `apply_range` still take equal and reversed ends (an empty plot, a reversed axis; no
  stall; before the stage too); the engine's redraw still stalls on an infinite end
  written by `xschem setprop` or read from a file; a typed `zoom_to` moves the strips it
  names, not the X of the whole subwindow.
- 01:19: checkpoint of crew G's close pass; stage G done. The driver, on the user's word
  of 23:40: equal ends in the Axes dialog and `apply_range` are refused with a message and
  reversed ends put in order, with the repairs after the review pass (the same check as
  the new command's). Crew H, fix agent launched.
- 01:34: the page republished (version `1796546026-d1fb`): 17 decision points in the
  front group, the eight of stage G after a read-only check
  (`/home/analog/gbs15/driver/night_cards_check_G.md`). The check changed how two choices
  stand: the netlist abort is settled first (can a hand reach it?) and the netlisters are
  guarded only if it can, as the user chose for the rare undo defect; the engine's redraw
  stays as it is for an infinite end (the viewer's doors are guarded), though by reading
  the properties dialog of an embedded graph and a typed `xschem graph_axis_zoom` reach
  the same stall. **The repairs after the review pass, so far** (first round): the Tran
  footer says the default seed when a campaign is on with no Seed; a refused seed row
  does not get the no-seed sentence; the Axes dialog and a typed `apply_range` refuse
  equal limits with a sentence and put reversed ones in order (the wheel's pan through
  `apply_range` unchanged); a whole number with a leading zero is read as the decimal
  number it means at the viewer's three doors (the Axes dialog took `05` before and
  refuses it now with the wrong reason).
- 02:02: crew H, fix agent back after 44 minutes (`receipts/H-fix.md`); C. New
  `netlist_sel_keep()` and `netlist_sel_back()` in `src/spice_netlist.c` park the
  selection around the netlist driver (nothing when nothing is selected or a gesture is
  under way; put back only into the same context, sheet and level; one `draw()` when a
  draw ran in between), called from the `netlist` branch of the dispatcher and the
  Shift-N key; `hier_sel_park()` and its kin carry the points of a partly selected
  polygon. New suite `test_netlist_keeps_selection_1923` (93 checks without a display,
  106 on one); quiz `netlist-keeps-selection`. **The netlists are the same bytes**: 840
  example and 720 bench netlists (five formats, three roads) against the base build, also
  with everything selected; the selection kept in 1560 of 1560. The abort of issue 1919
  Open 1 still ends in the driver's tail before the selection is put back; nothing is
  given to the other window. The user's: a hierarchical netlist asked while a move or a
  copy is under way still ends it and unselects; while a slow netlist runs the sheet
  shows nothing selected. New, described: `xschem netlist` drops the tEDAx driver's
  answer (a failed tEDAx netlist answers 0); a current-level Verilog or tEDAx netlist
  keeps a table of 253016 bytes every time, on the base build too; on the memory undo
  engine hidden selection flags come back with the next click when a gesture was under
  way; `xschem move_objects` with nothing selected sets the modified flag. A slip: two of
  the agent's logs landed in the base build's folder and were moved out (the base tree
  reads clean).
- 02:04: checkpoint of crew H's fix pass; verify agent launched. The driver, on the
  user's word of 23:40 (for the page): a netlist asked while a move, a copy or a
  placement is under way is refused with a sentence, as the hierarchy list is since
  issue 1916, instead of ending the gesture; the tEDAx answer and the table that is
  never freed are cured in the close pass (the same dispatcher branch and drivers).
- 02:10: the review pass started beside crew H's verifier: three read-only reviewers (no
  xschem, no suite, reading the committed text at `660f9cafb`), one each for the C of the
  batch, `src/wave_viewer.tcl`, and ASE-L's Tcl with the test harness; 35 minutes each;
  reports `/home/analog/gbs15/driver/review_c.md`, `review_viewer.md`,
  `review_ase_harness.md`. Their findings go to one repair agent after crew H's close,
  which confirms each by a probe before it cures it.
- reviewer of ASE-L and the harness back (`/home/analog/gbs15/driver/review_ase_harness.md`,
  by reading, each finding with a probe). For the repair agent: (1) a campaign switched on
  WITH a Seed plus `seed random` (or a refused value) in the options: the Tran footer says
  "repeats exactly under the seed" while a single Run draws afresh; (2) the campaign
  sentences never see a seed the netlist or the pre-commands set; (3)
  `ase::campaign_seed_honoured` takes `0x10`, `0b101`, `0o17` that ngspice's `atoi` reads
  as 0, and refuses `08`, `12.5`, `1e3`, `5abc` that ngspice takes; (4) a seed row with no
  value; (5) the quiz `run-default-seed` is untrue with a campaign on; (6)
  `ase::ui::var_find_release` lacks the window check `ase::design_trip_home` has. Listed,
  not for this pass: `pcall` of `test_raw_read_dispatch` (Open 8 of issue 1919), the
  re-arm of `__dlga_poll`, 22 newly registered suites that print `SKIP:` in capitals (the
  regression's `skips=` understates), two hollow rows. The lists of the regression are
  sound by script (246 and 181 entries, no name twice, every file there, the litter check
  last in both).
- reviewer of the viewer back (`/home/analog/gbs15/driver/review_viewer.md`, by reading,
  each finding with a probe). For the repair agent: (1) `wviewer::finite_num` checks each
  end alone, so ends near 1e308 pass and their span is infinite: the same stall as `inf`
  (needs a probe under `timeout`); (2) **`tab_view_moved` and `tab_freeze` with
  `select_tab` and `view_x_step`: after a wheel zoom in X, leaving the tab and coming
  back makes the automatic Y count as moved, so the next run is drawn in the old Y
  window (the defect of issue 1917 back through a tab switch); a tab hidden when the run
  arrives puts the old run's Y back on every strip zoomed in X**; (3) the strip index of
  a typed `zoom_to` is checked as Tcl reads it and written as `atoi` reads it (`0x1`,
  `01`, `+1`, `010`); (4) `zoomstep` survives a tab switch (a notch in another tab can
  join an older step); (5) `strip_drag_release` silences the engine's line before
  `zoom_note` is known to write its own. Nothing found in the undo sequences walked, the
  modifiers at release, the log's digits, `expr` on outside text, the embedded graph.
- reviewer of the C back (`/home/analog/gbs15/driver/review_c.md`, by reading): no high
  and no medium defect; the undo brackets of stage A on both engines, the own mark of
  stage C in every copy and in the snapshot, and stage H's pairing and polygon points
  read sound. Three low, for the repair agent: (1) `hier_psprint()` given up at the file
  dialog returns without a redraw although its collect pass drew every lower sheet into
  the pixmap, so an Expose paints pieces of the last lower sheet (reached by the command
  only); (2) the hierarchy list and the hierarchical print have none of
  `hier_instances()`'s guards against a placement or a move under way, and since issue
  1916 the parked selection hands the gesture's bits back on a sheet that was cleared
  (the list is on the menu: Simulation > Changelog from current hierarchy); (3)
  `propagate_hilights()` looks an instance up before the `type &&` test (no road found).
  Listed, not for this pass: a schematic with two names by a hard link is listed once.
- crew H, verify agent back (`receipts/H-verify.md`): **one blocker**. With "Save device
  OP parameters" on (the default), ASE-L's Recreate and Netlist and Run at the design's
  own level still unselect everything: `op_annot::save_cards` (through
  `ase::op_cards_capture` in `ase::netlist_in_place`) runs `xschem unselect_all` after the
  netlist. Holds: the keys, the menu, the button and the verb in five formats and three
  roads (70 of 70; the base build 0 of 70), failing netlists (150 of 150), a second
  window with tabs off and on, ASE-L from a lower sheet with the simulation, the bytes on
  a sample of 300 netlists, valgrind. Shoulds: rows for guards no row holds (the
  polygon-index bounds: signal 11 without them); a window idling in a persistent command
  is not parked; the tEDAx answer and the `subckt_table` confirmed.
- 02:27: the driver takes back its choice of 02:04: **a netlist asked while a gesture is
  under way is NOT refused.** The verifier listed what a refusal breaks
  (`ase::netlist_in_place` deletes the old netlist first and then says only "netlist not
  produced"; Find in design; `op_annot::_oracle_run`; the cell view's silent calls;
  scripts that ignore the answer; a user in the persistent wire command would have every
  netlist refused until Esc; issue 0263). It stays as on the base build (132 cases
  identical) and Open 1 of issue 1923 keeps it. For the same reason the hierarchy list
  and print get no refusal either: with a gesture under way they park nothing, as
  `netlist_sel_keep()` does. Crew H, close agent launched.
- 03:13: crew H, close agent back after 45 minutes (`receipts/H2-fix.md`). The blocker
  cured: `op_annot::sel_keep` and `op_annot::sel_back` bracket the oracle netlist and the
  walk of `op_annot::save_cards`, and `ase::netlist_in_place` brackets its whole body with
  the same pair (one selection, one holder). `netlist_sel_keep()` also parks beside a
  menu command that waits for its first click; the persistent wire command after a placed
  segment is left as on the base build (the engine cannot tell it from a wire under way).
  `xschem netlist` gives the tEDAx driver's answer; `subckt_table` is freed on the
  current-level road of Verilog and tEDAx (253899 and 1012947 bytes after one and four
  netlists on the base build, 883 and 883 in the clone). The suite is 142 checks without a
  display and 155 on one. **The netlists are the same bytes, the full set (840 and 720)
  with everything selected.** The gesture cases are identical to the base build. Issue
  1923 `open=3`. New, on the base build too, described: the OP capture's walk ends a menu
  command that waits for its click; on the memory undo engine with a move under way the
  walk meets hidden selection flags and saves no OP cards below that block.
- 03:15: checkpoint of crew H's close pass; stage H done. Stage R written into the plan
  (the repairs after the review pass); repair agent launched.
- 04:25: stage R's repair agent back (70 of 90 minutes). Cured: V1, V2 (the hidden-tab fit
  kept; a tab that comes back is rebuilt as the tab on screen is: `wviewer::tab_keep`,
  `wviewer::tab_view_carry`), V3 (strip number; the put-back after a failed write left), V4,
  V6, V7, S1, S2 (new answer `refused` of `ase::seed_source`), S3, S5 (adapter hook
  `campaign_seed_read`), S6, S7, C1, C2 (`hier_gesture_under_way()`, no refusal). Refuted: C3
  (thirty steps, none failed). Left: V5 (not probed), S4 (a seed card in the netlist itself
  makes every point of a seeded campaign draw the same; the campaign's note says otherwise;
  older than the batch), V3's put-back, a window so wide that a later zoom out overflows (not
  probed). Found red and corrected: row PV7 of `test_ase_plot_outputs` (display arm, red
  since `03685bfd0`: Fit stores no window). Fault recorded: two early probe runs made and
  removed a scratch folder under the base build's `tests/headless/.scratch`; the base reads
  clean. Receipt `receipts/R-fix.md`; probes `/home/analog/gbs15/R/`.
- 04:25: taken on my recommendation (the user's word of 23:40): V2 as built (the tab that
  comes back follows the new run, as the tab on screen does); the nine new sentences as the
  agent wrote them; S4 goes to the second round with the campaign seed item (same code),
  filed as a card first; V5, V3's put-back and the placement left on the sheet by a list or
  print asked during a placement (base build too) are listed, not built.
- 04:44: checkpoint `487f1958f` (the repairs after the review pass); issue 1915 marked item by
  item (twelve repaired, items 2 and 12 left by ruling; stamp `claim=partial open=2`),
  uncommitted until the next checkpoint. Two readers over the repair commit, with a built
  copy `/home/analog/gopwx` for probes. The ASE-L and C reader (15 minutes, report
  `/home/analog/gbs15/driver/review_R_ase_c.md`): no high, five medium, eight low. M1 to M3:
  `hier_gesture_under_way()` counts highlight mode, unhighlight mode and deselect mode as
  gestures, so the list and the print keep nothing there (a regression against `1df1941f1`),
  a print given up at its dialog leaves the stale picture there, and a netlist in deselect
  mode unselects (older). M4: the seed hook is not `atoi` from 2^32 up. M5: half of row NS13
  cannot fail on the build on PATH.
- 04:44: taken on my recommendation: the resting set of `hier_gesture_under_way()` becomes
  SELECTION, MENUSTART, NET_HILIGHT, NET_UNHILIGHT, DESEL_MODE, in the complement form (a bit
  nobody listed, GRABSCREEN included, stays as before the batch); M4, M5, L1 to L6 cured in
  the same pass where cheap; L7, L8 and the reader's "not confirmed" list are listed, not
  built. Repair agent R2 launched (40-minute box, receipt `receipts/R2-fix.md`).
- 04:46: the viewer reader (18 minutes, report `/home/analog/gbs15/driver/review_R_viewer.md`):
  one high, two medium, seven low. H1: V2's cure loses a box zoom made in a tab when the
  traces of that tab are kept or released while it is hidden (the hidden record's `seen`
  keeps the trace names of the freeze). M1: the body zoom-out and the X pan write a window
  nobody judged; from -8e307..8e307 one step never comes back (also after 3181 zoom-out
  steps from a fitted window). M2: `wviewer::apply_range` judges two ends only when both
  come in one call.
- 04:46: taken on my recommendation: H1, M1, M2 and L1 to L5 are cured before the regression
  (the viewer's doors judge every window they write; the engine stays untouched); L6, L7
  listed. Repair agent R3 launched in the built copy `/home/analog/gopwx` (Tcl only, files
  disjoint from R2's), beside R2: two agents with one xschem each on twenty cores at load 7,
  a deviation from one crew at a time, taken to keep the morning. Receipt
  `/home/analog/gbs15/R3/R3-fix.md`; I carry its files into the clone.
- 05:03: R2 back (18 of 40 minutes), all of its list cured: `hier_gesture_under_way()` in the
  decided complement form (the list, the print, a print given up at its dialog and a netlist
  keep the window in the highlight, unhighlight and deselect modes, and the modes still
  work after the walk); the seed hook folds as glibc's `atoi`; row NS13 has teeth on a build
  where every deck repeats; the first seed row in deck order decides; an empty seed row
  answers `none`; the campaign's own Seed is read in plain decimal (`010` is 10, `0x`/`0b`/
  `0o` refused; a search of the user's saved states found no such Seed). New rows red on
  the tree before, M5's excepted. Receipt `receipts/R2-fix.md`; probes `/home/analog/gbs15/R2/`.
- 05:18: checkpoint `81b22c487` (R2). R3 back (24 of 40 minutes, then 5 for two siblings):
  H1 cured (`wviewer::graphs_rewrite` makes a hidden record's `seen` follow; the keep and
  the release legs equal their controls; Ctrl-R driven end to end by a probe, the plot
  doors of ASE-L and the overlay key not driven), M1 cured (`wviewer::step_ends`,
  `wviewer::pan_about`: a body zoom-out or an X pan whose ends a number cannot hold is not
  taken, silently, no step and no line), M2 cured (`wviewer::apply_range` judges a single
  end with the end the model holds), L1 to L5 done. The two siblings of H1
  (`wviewer::ovl_tidy_model`, `wviewer::hist_pin_kind`) measured and refuted: nothing
  changed there. Its five files carried from the copy into the clone (the clone's copies
  were untouched since `487f1958f`), the 1922 suite and `test_ase_plot_outputs` pass in the
  clone on both arms (40 and 131 checks, 161 and 295). Receipt `receipts/R3-fix.md`;
  probes `/home/analog/gbs15/R3/`.
- 05:18: listed, not built: the overlay key pressed while another tab is on screen takes its
  undo point in that tab's history (seen by R3, not measured on the parent); rows FT10's
  release is made by hand and not through `wviewer::reload`; a step on a window of no width
  is no step since M1 and no row holds it; L6, L7 of the viewer reader; L7, L8 and the
  "not confirmed" list of the ASE-L and C reader.
- 05:25: the full regression of the clone started at 05:18 at `a75fd10db` (driver pid 1075021,
  431 cases planned, two lanes, nice 15, idle I/O class). A read-only checker went over
  thirteen cards of the decisions page and its header (10 minutes, report
  `/home/analog/gbs15/driver/night_cards_check_HR.md`): seven cards and the header corrected
  before the page is published again. Two searches behind sentences of the cards, made by
  the driver in the user's design tree, reading only: schematics that carry a seed card
  (`.option ... seed=` or `setseed`): none (04:29); saved bench states with a campaign Seed
  written with a leading zero or `0x`: none (05:02). A third reader started over the
  commits no outside reader had read (`81b22c487`, `a75fd10db`, the close pass
  `1df1941f1`), with probes in a built copy `/home/analog/gopwx`; what it finds goes into
  the second round unless it is high, in which case the first round waits.
- 05:25: the decisions page published again (version `1796559923-3fbb`, 50 cards, 28 of them taken on my recommendation).
- 05:42: the first full regression of the clone at `a75fd10db` ended 05:38: 431 cases, 430
  blocks, 2 counted failures in ONE case, 264 skips, 1184 s, no live peer. The case:
  `headless/test_wave_fit_zoom_undo_1922` on the display arm, row FF5 (the f key over a
  strip after one X step of the wheel: the X step's window still stood, no fit). Cause, by
  case: the row generated its key on the viewer's canvas without confirming that the
  canvas held the keyboard focus (TEST_LESSONS: Tk hands a generated key to the window
  that has the focus); it ran while a suite of mine ran beside the regression. Confirmed
  by a mutant: the same suite with the focus forced onto the main window before the key
  fails FF5 with the same numbers (`/home/analog/gbs15/RRR/ff5_mutant_disp.log`). A row of
  stage G, not a defect of the product. Cure: `key_focus` in the suite (the gate
  `send_key` of `test_wave_grid` uses) before its two generated keys.
- 05:42: the third reader (13 of 30 minutes, report `/home/analog/gbs15/driver/review_RRR.md`):
  no high, one medium, six low. M1: ASE-L's Netlist in deselect or highlight mode still
  unselected, because `op_annot::sel_keep` (the Tcl twin of `hier_gesture_under_way()`)
  still knew only SELECTION and MENUSTART. Cured by me (one mask, `~7405576`), with a row
  in band A of `test_netlist_keeps_selection_1923` through Netlist > Recreate, red before
  on both undo engines (`/home/analog/gbs15/RRR/m1_red_nogui.log`). Measured: the selection
  is kept; the capture's walk ends the mode, as it ends a menu command that waits (written
  in issue 1923, Limits). Issue 1923: its Limits name the resting modes, Open 4 added (the
  OP cards on the memory undo engine with a move left hanging), stamp `open=4`. Both suites
  pass in the clone on both arms (146 and 159 checks; 40 and 161). The six lows are listed:
  a seed row scoped to an analysis, a saved Seed `010` now 10 with no word, a seed value
  of one blank, NS4j's order held by no run (run by hand by the reader: holds),
  `wviewer::apply_range` with one end on an automatic axis, the status bar's prompt of the
  deselect mode blanked by the first event. The copy `/home/analog/gopwx` removed.
- 06:05: the second full regression of the clone, at `ba26812d6`, 05:42 to 06:01: 431 cases,
  430 blocks, 0 counted failures, 264 skips, 1165 s, no live peer; the skip list is the
  first run's line for line. The user's tree `/home/analog/dev/xschem-claude`
  fast-forwarded from `5aa7f5b0a` to `ba26812d6` (23 commits; the clone's branch is named
  `declutter`, so the fetch names HEAD) and built there at 06:03 (six compiler warnings,
  all `-Wdiscarded-qualifiers` in lines the batch did not write). Two suites run off
  screen from that tree's binary: 146 and 151 checks pass. Not pushed.
- 06:05: the owed ledger backed up (`/home/analog/opx_spike/owed_backup_1206a`), then filed
  from the user's tree: `rule` 1915 (the 28 decision points of the night, on the page) and
  six looks: `wave_fit_auto_and_zoom_undo_1922`, `tran_form_seed_line_1920`,
  `netlist_keeps_selection_1923`, `walks_leave_window_1916`, `wave_zoom_gestures_1917`,
  `own_highlight_stays_1918`. The decisions page published (version `1796562313-8093`).
  The netlist byte comparison against the base build is being run once more with the
  final build (`/home/analog/gbs15/driver/netcmp_final.log`).
