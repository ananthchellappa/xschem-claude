# R8-U — gestures that are given up leave nothing behind (issues 1976, 1977)

**C functions changed, both passes** (no Tcl proc was changed):
`connect_by_kissing()`, `place_symbol()`, `place_text()` (src/actions.c); `merge_file()`
(src/paste.c); `move_objects()`, `copy_objects()` (src/move.c); `abort_placement_preview()`,
`abort_pending_merge()` (src/callback.c); `select_placement_preview()`,
`stamp_placement_preview()`, `clear_placement_preview()` (src/select.c); `run_core()`, its
`undo` and `redo` arms, and `xschem()`, its arms `add_symbol_pin`, `add_sch_pin`,
`add_wire_label`, `add_graph`, `add_image` (src/scheduler.c); `grabscreen()` (src/draw.c).
**C functions added:** `undo_gesture_note()`, `undo_gesture_holds()`, `undo_gesture_drop()`
(src/save.c); `kiss_take_back()` (static, src/move.c); `stamp_is_rider()`,
`select_placement_stamp()` (static), `select_placement_created()`, `select_placement_riders()`
(src/select.c); `undo_gives_up_gesture()` (static, src/scheduler.c; second pass).
**Struct fields added:** `gest_undo_kind`, `gest_undo_cur`, `gest_undo_head`, `gest_undo_tail`,
`gest_undo_gave` (second pass) in `Xschem_ctx` (src/xschem.h), with the constants
`GEST_UNDO_KISS`, `GEST_UNDO_PASTE`, `GEST_UNDO_PLACE`.
**Called, not changed** (items A and S change them): `remove_backup_if_owned()`,
`write_backup()`, `push_undo()`, `pop_undo()`.

**Three passes.** `What is built` and `What I ran in pass 1` are the first pass as it was
handed back; `## Pass 2` is the repair pass after the second reader; `## Pass 3` the small one
after his closing read; `Gaps I know of`, `Findings`, `What changed that nobody asked for` and
`What the driver must decide` are the LAST state.

Item U of the eighth round, three cards, all `repair`:
`click-on-a-device-leaves-a-redo-step-with-a-wire` (issue 1976),
`u-after-a-paste-given-up-puts-the-copy-on-the-sheet` and
`escape-after-t-deletes-the-selected-devices` (issue 1977). Both numbers are used. Built in
`/home/analog/g8u`, not committed. Probes, logs and the unrepaired copy of `src/` are in
`/home/analog/gbs15/R8/U/` (`before/src` is the build of `7d7b1da00` as it stood before the
first change; `run.sh` and `suite.sh` run a probe or a suite on either).

## What is built

### "Today", measured first on the unrepaired code

On the fixture of issue 1956 (`tests/headless/way_down_fixture_1956.tcl`: a bench with a
resistor RD that has a label on each pin, a block x1 with a label on each pin, V1 with wire
ends on its pins) with the user's settings (`cadence_compat`, `fluid_editing`,
`orthogonal_wiring`, `autotrim_wires`, `fluid_enforce_invariants`, `autosave_backup`,
`intuitive_interface`), keys and mouse given through `xschem callback`, private display
(`today.tcl`, `more.tcl`; logs `today_before_gui.log`, `more_before_gui.log`):

- Card 1 holds as written, and it needs the Cadence-style form: with `cadence_compat` off a
  plain press starts no connected drag and nothing of the card happens (first run of
  `today.tcl`, before the settings were added). Click RD, `U`: 3 wires become 5 (two of length
  zero), `*`, an autosave file. Delete, delete, `u`, `u`, click, `U` `U` `U`: both redo steps
  gone. Wider than the card: Escape in mid-drag leaves the same stray step; **a drag out and
  back leaves the two zero-length wires ON THE SHEET** under a clean title, with a step; with
  the undo in memory a click leaves a step whose `u` shows nothing and cuts the redo list.
- Card 2 holds: paste given up, `u`: 13 devices and the `*`. Wider: after `u` a paste given up
  cuts the redo list; after an edit the first `u` puts the copy down.
- Card 3 holds: two devices selected, `t`, Escape: both deleted; `u` gives them back AND puts
  the text on the sheet.
- The same cause beside the cards: a text given up with nothing selected, and a symbol given
  up, come back at `u`; Escape after a text, a symbol or a pin writes an autosave file beside
  a sheet nobody edited; `u` with a symbol in hand leaves the symbol on the sheet, put down.

### The cure

One rule: **a gesture that takes an undo step when it starts notes the undo list just before
that push (`undo_gesture_note(kind)`), and its teardown puts the list back
(`undo_gesture_drop(kind)`) while that one push is the only thing that happened to it
(`undo_gesture_holds(kind)`); otherwise the teardown does what it did before.** The three
counters are the whole state of the list for both undo engines, so it holds for the undo on
disk and in memory. WHICH steps exist changes; how a step is written does not (item S).

- **1976, the click.** `connect_by_kissing()` notes before its push. `kiss_take_back()` sweeps
  the short wires (`check_collapsing_objects()`, as before) and drops the push; it replaces
  `pop_undo(0, 0)` in `move_objects(ABORT)` and `copy_objects(ABORT)`, and is new in the
  zero-delta early return of END of both (the drag out and back). No reload of the sheet. A
  move that is made uses the note up at END, so its step stays.
- **1977, the paste.** `merge_file()` notes before its push; `abort_pending_merge()` deletes
  with no step and drops the push. The delete still declares itself there: the autosave file
  was written with the copy in hand and that write takes the copy out again.
- **1977, a text or a symbol.** `place_text()` and `place_symbol()` note before their push;
  `abort_placement_preview()` deletes with no step under `xctx->modify_hold` (issue 1716's
  hold: nothing is declared, the title and the autosave file are left alone) and drops the
  push. The note is tied to the stamp: `stamp_placement_preview()` keeps it only together
  with issue 1956's creator's note, `clear_placement_preview()` ends it (a thing put down
  keeps its step).
- **1977, Escape after `t`.** `abort_placement_preview()` deletes only what the placement
  created (`select_placement_created()`: stamped objects with an id above issue 1956's note)
  and selects what rode along again (`select_placement_riders()`). A stamp with no creator's
  note (paste, graph, image, screen grab) is deleted whole, as before. Issue 1956's rule and
  its `placement_creates()` are not changed.
- **`u` with a symbol or a text in hand** (the `undo` arm of `run_core()`): the teardown is
  the undo; no pop follows. Without this the pop would also take back the edit made before the
  placement.

### Rows, and how each was seen red

(Pass 1 as handed back: 42 and 42 checks. Group N of the 1977 suite, "the pin form, not
changed", is gone since pass 2, and both suites hold more rows: see `## Pass 2`.)

`/home/analog/gbs15/R8/U/suite.sh before <suite>` runs the suite of the repaired tree on the
unrepaired binary (display arm):

- `tests/headless/test_click_leaves_nothing_1976.tcl`, 42 checks. Red before
  (`test_click_leaves_nothing_1976_before_gui.log`, 19 FAIL): C2 C3 C4 C5, R2 R3 R4, E2 E3
  E4, B1 B2 B3, S2, M1 M2, F1 F2 F3 (a full undo list; added last, after `full.tcl`). Green
  before, kept as guards: C0 C1, R0 R1 R5, A1 to A4, D1 to D6 (the real connected drag: one
  `u`, one `U`), E0 E1, S1 S3 S4, F0, and the fixture's E1 E2.
- `tests/headless/test_given_up_leaves_no_step_1977.tcl`, 42 checks. Red before
  (`test_given_up_leaves_no_step_1977_before_gui.log`, 19 FAIL): P2 to P6, T1 to T8, Y1 Y2,
  H1 H3 H4 H5. Green before, guards: P0 P1, P7 to P10 (a paste put down), T0, T9 to T11,
  Y0, Y3 to Y6, N0 to N3 (the pin form, not changed), H2, H6 (a paste in hand and `u`).

Both are registered in `hcases` and in `dcases` of `tests/run_regression.tcl`, before the last
entry. No row reads what the Command window was told, so no `--logdir` run.

### Papers

Issue files `doc/claude/issues/1976-*.md` and `1977-*.md` (`tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`). Three questions in `src/startup_quiz_bank.tcl` under a new
topic `Undo` (`Editing` is full): `undo-click-leaves-nothing` (asked in the Cadence profile),
`undo-paste-given-up`, `escape-after-text-keeps-devices`. `doc/claude/WIRING.md`: section 2.1
and landmine 19. `doc/claude/TEST_LESSONS.md`, section 6: a copy of `src/` kept as "the code
before" needs the tree's other folders beside it.

Files changed, both passes (`git status --short`; `doc/claude/left_1915_batch/CREW_BRIEF.md`
was untracked in the copy before this item and is not mine; the issue file of 1977 has a new
name since pass 2):

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/WIRING.md
 M doc/claude/issues/1716-an-escape-aborted-fluid-drag-leaves-the-sheet-modified-and-writes-its-mid-drag-geometry-to-cell-backup.md
 M doc/claude/specs/add_wire_label.md
 M doc/claude/specs/cadence_pin_name_text.md
 M src/actions.c
 M src/callback.c
 M src/draw.c
 M src/move.c
 M src/paste.c
 M src/save.c
 M src/scheduler.c
 M src/select.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M tests/headless/test_drag_abort_backup_1716.tcl
 M tests/headless/test_placement_wire_gate.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1976-a-click-that-moves-nothing-leaves-nothing-behind.md
?? doc/claude/issues/1977-a-thing-in-hand-that-is-given-up-leaves-no-undo-step.md
?? doc/claude/left_1915_batch/receipts/R8-U-fix.md
?? tests/headless/test_click_leaves_nothing_1976.tcl
?? tests/headless/test_given_up_leaves_no_step_1977.tcl
```

## What I ran in pass 1

Everything through `nice -n 15 ionice -c 3`, one process at a time, on a private display
(`env -u DISPLAY AUDIT_DISPLAY=private`); the load average of the machine was between 13 and 47.
Four builds (`make -C src`, serial; logs `make1.log` to `make4.log`); the verdicts below name
the build they ran on. Logs are in `/home/analog/gbs15/R8/U/`.

- **The two new suites, last build, through `tests/headless/run_suites.sh`:** display arm
  `test_click_leaves_nothing_1976` ALL PASS (38 checks, before the four rows F were added;
  with them: see the last line of this section), `test_given_up_leaves_no_step_1977` ALL PASS
  (42 checks) (`final_gui.log`).
- **The family with no display, last build** (`family_nogui2.log`; `run_suites.sh --nogui`,
  48 suites: the 27 registered suites whose name holds fluid, kiss, wire, move, drag, paste or
  undo; 14 more registered suites on the changed roads (placement, preview, in hand, autosave,
  redo, `test_op_values_marked_after_edit_1962`, `test_in_hand_not_written_at_the_way_down_1956`);
  the five fences; the two new suites): `RESULT: 43/44 runs passed (4 skipped)`. The one FAIL
  was `test_startup_quiz`, row A15: MY new question's proof still named `kiss_take_back(void)`
  after the function got an argument; proof corrected, the suite run again alone: ALL PASS
  (419 checks). The four skips are suites that need a display (`test_fluid_editing`,
  `test_perform_action_undo`, `test_perform_action_redo`, `test_cadence_q_scope`); all four
  PASS on the display arm below.
- **The family on the display arm** (`family_gui.log`, third build, 45 suites):
  `RESULT: 42/44 runs passed (1 skipped)`. TIMEOUT `test_wave_empty_strip_and_undo_1945` after
  200 s with the load average near 29: run again once on the last build, ALL PASS (70 checks).
  FAIL `test_cadence_drag`, 2 rows (`Ctrl+drag leaves wires behind (detached)`, `non-cadence
  plain drag leaves wires behind (enable_stretch=0 stock)`): the suite is not registered, and
  the same two rows are red on the unrepaired copy (`test_cadence_drag_before_gui.log`, after
  the copy was given the tree's library folders). SKIP `test_placement_wire_gate` (it needs
  `--nogui`, by its own words).
- **The display arm again on the last build** (`final_gui.log`, 16 suites: the two new ones,
  `test_drag_abort_backup_1716`, `test_wire_drag_junction_1740`, `test_fluid_editing`,
  `test_fluid_capture_1817`, `test_drag_keeps_selection` (not registered),
  `test_perform_action_undo`, `test_perform_action_redo`, `test_cadence_q_scope`,
  `test_placement_preview_doors`, `test_in_hand_not_written_at_the_way_down_1956`,
  `test_op_values_marked_after_edit_1962`, `test_paste_modify_flag_0244`,
  `test_undo_selection`, `test_wave_empty_strip_and_undo_1945`): `RESULT: 16/16 runs passed`.
  The other suites of the family were not run again on the display arm after the last build
  (it changed only `kiss_take_back()`'s fallback for a note that does not hold, and comments).
- **`tests/headless/wireedit/run_wireedit.sh`**, last build: exit 0, every test `ALL PASS`
  (`wireedit.log`).
- **The first run with no display** (`family_nogui.log`, second build) is what made the forms
  narrower: FAIL `test_placement_wire_gate` E6, FAIL `test_placement_preview_doors` B5. Both
  ALL PASS since the third build (187 and 210 checks with no display; 212 on a display).
- **The user's form** (`uf/ufgo.sh`, after `/home/analog/gbs15/R7/L1/go.sh`: the user's start
  line on a scratch copy of the bandgap bench, a copy of a copy of the user's settings, real
  mouse and key events, openbox, 1920x1080; `uf/cards.tcl`; `uf/logs/cards.before.log`,
  `cards.after.log`). Before: click `x1`, `U`: 11 wires become 12, `*`, an autosave file;
  after two deletes, `u`, `u`, a click, `U` `U` `U`: 12 wires, both devices stay; paste given
  up, `u`: 27 devices; `V4` and `V5` selected, `t`, Escape: both gone, `u`: both back with the
  text. After: 11 wires, a clean title and no autosave file after click, `U`, `u`; the two
  deletes are redone by `U`, `U`; paste given up, `u`: 26 devices, and `U` then redoes what
  could be redone before the paste; Escape after `t`: both devices on the sheet and selected,
  5 texts, `u` changes nothing. The text dialog of `t` was answered by a stand-in.
- **Last step, on the final files** (after the rows F and the last words of the papers):
  display arm `run_suites.sh test_click_leaves_nothing_1976 test_given_up_leaves_no_step_1977`:
  ALL PASS (42 checks) and ALL PASS (42 checks), `RESULT: 2/2 runs passed` (`last_gui.log`);
  `run_suites.sh --nogui` with the same two and the five fences (`fences_last2.log`):
  `test_click_leaves_nothing_1976` ALL PASS (42 checks), `test_given_up_leaves_no_step_1977`
  ALL PASS (42 checks), `test_issue_stamp` ALL PASS (102 checks), `test_home_isolation` ALL
  PASS (123 checks), `test_startup_quiz` ALL PASS (419 checks), `test_ase_saved_results_1705`
  ALL PASS (79 checks), `test_registered_banner_1626` ALL PASS (10 checks):
  `RESULT: 7/7 runs passed`.
- **A full undo list** (`full.tcl`, both builds, no display): see Gaps and rows F1 to F3.
- The full regression was not run (the driver's).

## Pass 2

After the second reader (`/home/analog/gbs15/driver/verify8_U.md`: no HIGH, four MEDIUM all
older, three LOW) and the driver's rulings (`/home/analog/gbs15/R8/rulings8_U.md`; F4 changed
from NOT BUILT to REPAIR by the driver's message of 01:18). Per ruling: what was done, the rows
that hold it, how each was seen red. "Red on pass 1" is the build as handed back after the
first pass (`/home/analog/gbs15/R8/U/pass1/src`, a copy taken before the first change of this
pass; `suite.sh pass1 <suite>`).

### F2, REPAIR: `u` with a move, a copy or a drag under way gives it up as Escape does

`undo_gives_up_gesture()` (new, static, src/scheduler.c), called by the `undo` and `redo` arms
of `run_core()` before the undo list moves: a move, a copy or a drag under way is given up
through `abort_operation()`, Escape's own teardown for it. That is then all the key does, for
`u` and for `U` alike (no pop follows: nothing else is taken back, nothing is made again); the
next `U` makes again what could be redone before the gesture. The two script-only forms `xschem undo 4` and `xschem undo 2` keep
the gate they had. Nothing was changed in src/move.c in this pass.
Rows, `test_click_leaves_nothing_1976.tcl`, group U (the reader's m1 to m5 are U0 to U4b, his
d1 to d6 are U5 to U8; U9 to U11 the copy; U12, U13 `U` in mid-move). Red on pass 1: U1 U2 U3
U4 U4b U5 U6 U7 U8 U10 U12 U13 (`test_click_leaves_nothing_1976_pass1_gui.log`); guards
green there: U0 U1b U9 U11. The reader's probe on the bandgap bench from the user's start
line, against this pass: `/home/analog/gbs15/R8/Uv/uf/logs/pHr2.after.log`, rows m2 to m5 and
d2 to d6 all `same0=1`, no new wire, flag 0, no autosave file.

**Two rows of another suite said the opposite and are rewritten** (old claim, new claim):
`tests/headless/test_drag_abort_backup_1716.tcl`, rows O2 and O3 and, on the display arm, E4.
OLD (issue 1716, stage D2): `xschem undo`, `xschem redo` and the real `u` key in mid-drag
ORPHAN the gesture; the moved shapes stay on screen and are declared (modified,
hierarchy_modified, the `~` holds the sheet on screen): `{1 1 1 1 1}`. NEW: they give the drag
up as Escape does; nothing is declared, no `~`, the dragged pin back where it was:
`{0 0 0 1 1}`. `unselect_all` (O1) and `netlist` (O4) in mid-drag are not changed and still
orphan. The suite's header and issue 1716's passage on the orphaned gesture say so.

### F3, REPAIR: a paste given up with `u`, and `U` with a paste in hand

Same function: a paste in hand is given up first through `leave_merge_for()`
(`abort_pending_merge()`, whose teardown takes the paste's step back), while the note of that
step holds; the key then does nothing more. If the note does not hold (undo off, the list
moved by something else) the paste is left to the pop, as before.
**`U` gives up only.** The reader's cure let `U` go on to redo after the giving up, and I built
that first; his own probe `pB` then read `BAD@2` for the way `U` at the bottom of the list (it
expects a giving-up to leave the sheet as it was and the NEXT `U` to redo), for a graph, a pin,
a paste and a move alike (`/home/analog/gbs15/R8/Uv/uf/logs/pBr3.after.log`). Before these
issues a thing in hand had cut the redo list when it started, so `U` with a thing in hand never
made anything again; a `U` that goes on would be a new change of the sheet under a key that
only ever dropped the thing. So `U` is built as `u` and Escape: it gives the thing up, and
that is all (`pBr4.after.log`: see the runs). It stays a card (What the driver must decide).
Rows, `test_given_up_leaves_no_step_1977.tcl`, group Q (the reader's `pD` a13 to a20 are Q0 to
Q5, his `pH` h1 to h4 are Q6 to Q9; Q10, Q11 with something to redo). Red on pass 1: Q3 Q4 Q6
Q7 Q8 Q9 Q10 Q11. Row H6 (the copy goes at `u`) is kept. The reader's probes against this pass:
`pDr2.after.log` a14 to a20b (after `u` the copy never comes back by `U`; the delete made
before Ctrl-v is redone), `pHr2.after.log` h2 to h7 (`U` with the paste in hand: 26 devices,
no two devices on one place, flag 0). Issue 1977 says its sentences hold for Escape, `u`, `U`.

### F1, REPAIR: no autosave file after a paste given up on a sheet with no unsaved edit

`abort_pending_merge()`: where it puts the clean flag back (the sheet was clean before Ctrl-v
and nobody else declared an edit since), it now calls `remove_backup_if_owned()`. Called, not
changed. A sheet with unsaved edits never takes that branch: its file stays, written without
the copy. A move and a copy are not the same place: given up, they never wrote a file (rows
E1, B2, U1 of the 1976 suite).
Rows, 1977 suite, group B: B1 (Escape), B2, B3 (`u`), B4 (`U`): the folder holds no `~`; B5: a
SECOND xschem started on the bench as a hand starts one sees no `Recover unsaved changes?`
(display arm; proc `second_start`); B6: an edited sheet keeps the file, with the edit, without
the copy; B7: the control, the second xschem IS asked there (so B5 can see a box), B7b its
Cancel leaves the file; B8 a paste put down. Red on pass 1: B1 B2 B3 B4 B5 (B5 read
`box 1`). The reader's probes against this pass: `rc2r2.after.log` (paste given up, session
killed, next start) and `rc4r2.after.log` (File > Quit, next start): `box seen=0`, no file
beside the cell; `pE1qr2.after.log` E3, E4: `autosave=none`.

### F4, REPAIR (ruled so at 01:18): the forms, the graph, the image, the screen grab

One rule with the symbol and the text of pass 1: the gesture's start notes the undo list before
its push; `abort_placement_preview()` deletes what the placement created under
`xctx->modify_hold` (nothing declared: no `*`, no autosave file) and takes the push back.
- **A pin of the Add-Pin form of a symbol, of a schematic, and a label of the Add Wire Label
  form** (`xschem add_symbol_pin|add_sch_pin|add_wire_label -place`): the note before the one
  step they take at the first arm; the per-keystroke re-arm deletes the old preview under the
  same hold (it wrote an autosave file at every keystroke on a clean sheet).
- **A graph and an image** (`xschem add_graph`, `xschem add_image`) took NO step when they
  started: one given up got its only step from the teardown (and `u` put it on the sheet), and
  one PUT DOWN had no step at all (`u` did not take it away: `f4_pass1.txt`, rows `graph 8b`,
  `image 8b`). They now take their step at the start, noted, as a symbol does, and call
  `placement_creates()`.
- **A screen grab** (`grabscreen()`, src/draw.c) already took its step at the start: noted now,
  and `placement_creates()` before the image is made, so the selection that rides along with a
  grab is no longer deleted when the grab is given up. Driven on the display arm with the
  pointer warped (the grab reads the real pointer); it has no row without a display.
- `undo_gives_up_gesture()` makes `u` and `U` give them up as Escape does.
Rows, 1977 suite, groups `G-sympin`, `G-schpin`, `G-label`, `G-graph`, `G-image`, and
`G-grab` (display only), 14 rows each: 0 in hand; 1 Escape (nothing new, clean title, no
autosave file); 2 the next `u`; 3 the next `U`; 4 with something to redo before; 5 given up by
`u` (the edit before stays); 6, 7 the next `u` and `U`; 8 given up by `U`, 8b the next `U`;
9 to 12 put down (one `u`, one `U`). Red on pass 1 (`test_given_up_leaves_no_step_1977_pass1_gui.log`): rows 1,
2, 3, 4, 8 of the three forms; rows 1 to 5, 7, 8, 10, 11 of the graph and the image; the
grab's are in that log. The old group N of the suite ("the forms keep their one step") is
gone with the claim.
**The old claim and the new one:**
- `tests/headless/test_placement_wire_gate.tcl`, row E6. OLD: "The arm pushed ONE baseline and
  the F2 teardown removes the preview undo-free, so a single undo must land on the pre-gesture
  drawing" (`wires==1 && instances==0` after one undo). NEW: the teardown takes the baseline
  back too: the drawing after the teardown is the pre-gesture one, the first undo takes back
  the edit made BEFORE the gesture (`{0 0}`), a redo makes it again (`{1 0}`); no undo and no
  redo brings the preview back. Three rows; "E6 the gesture left no step" is red on pass 1.
- `doc/claude/specs/add_wire_label.md`. OLD: "The preview is torn down undo-free, so the
  gesture still owns exactly one baseline." NEW: a preview that is given up, by Escape, `u`,
  `U` or another gesture's arm, leaves no undo step; a label put down keeps the baseline as
  its one step.
- `doc/claude/specs/cadence_pin_name_text.md`. OLD: "DEFERRED (user call): F3 the redundant
  no-op undo baseline after closing the form (extra Ctrl-Z; only safe fix is pop_undo which
  risks redo-resurrect)". NEW: done, with no pop: the list's three counters are put back.
Row B5 of `test_placement_preview_doors` (`u` with a form's preview in hand: "the real edit
survived") holds unchanged: it is now the rule for every thing in hand.

### F5, REPAIR as a row: the read-only sheet

1976 suite, group O (both arms; the box answered by a timer through `test_dialog_answer`, so
nothing waits): O1 a click, O2 a drag: nothing asked, nothing changed; O3 `U`, O4 `u`:
refused with the box `Read-only view` on a display, a printed line without one, nothing
changed; O5 made editable again, `U` still makes again what could be redone. All green on
pass 1 too (guards: the product was right, my first pass's probe waited on the box).

### F6, REPAIR: the rows read the whole selection

`selnames` of both suites reads `xschem objects -selected` (a device by its name, anything
else by its kind and name) in place of four names; S1, S3, C1, E2, B2, U1b, U12, T0, T2, Q6
read through it.

### F7, REPAIR: the papers

Issue 1977 rewritten to the last state under the name
`1977-a-thing-in-hand-that-is-given-up-leaves-no-undo-step.md` (the old file name spoke of a
paste, a text and a symbol only): its sentences hold for Escape, `u` and `U`; the label placed
with Ctrl-p is named as changed, for the better (the reader's `pD` c6 to c8; no row of mine).
Issue 1976: the `u` and `U` keys, the read-only sheet as measured. Issue 1716: its passage on
the orphaned gesture. Three quiz questions more or changed (`undo-paste-given-up` widened,
`undo-key-gives-up-a-move`, `autosave-none-after-paste-given-up`). `doc/claude/WIRING.md`
section 2.1 and landmine 19; `doc/claude/TEST_LESSONS.md` section 6, three lessons.

### What was left, and why

- `u` pressed with a WIRE begun still takes back the edit before it and leaves the wire in
  hand (the reader's list of older defects): no ruling asked for it, and it is not a move.
- A netlist in mid-move, and a netlist that throws away what could be redone (the reader's
  older defects): not ruled, not touched.
- A screen grab started while another thing is in hand: read from the code only, and read
  WRONG: see `## Pass 3`, C1.

### What I ran in pass 2

Everything through `nice -n 15 ionice -c 3`, one process at a time, on a private display; the
load average of the machine was between 24 and 48. Six more builds (`make5.log` to
`make10.log`); "the final build" is the last. Logs in `/home/analog/gbs15/R8/U/` unless a
folder is named.

- **The family and the fences with no display, final build** (`p3_family_nogui.log`;
  `run_suites.sh --nogui`, 52 suites: the two new ones; the 27 registered suites whose name
  holds fluid, kiss, wire, move, drag, paste or undo, which hold the reader's 22; the 14 on the
  placement, in-hand and autosave roads; four more that use the five placements or the
  recovery offer: `test_file_doors_ask_1959`, `test_shape_draw_gate`, `test_callback_argc`,
  `test_op_annot`; the five fences): `RESULT: 48/48 runs passed (4 skipped)`; the four skips
  need a display and pass there. In it: `test_click_leaves_nothing_1976` ALL PASS (63 checks),
  `test_given_up_leaves_no_step_1977` ALL PASS (128 checks), `test_drag_abort_backup_1716` ALL
  PASS (74 checks), `test_placement_wire_gate` ALL PASS (189 checks),
  `test_placement_preview_doors` ALL PASS (210 checks), `test_file_doors_ask_1959` ALL PASS
  (16 checks), `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz`
  (421), `test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10).
- **The family on the display arm, final build** (`p3_family_gui.log`, 47 suites: the list
  above without the fences and without `test_shape_draw_gate`, with `test_drag_keeps_selection`):
  `RESULT: 46/46 runs passed (1 skipped)`; the skip is `test_placement_wire_gate`, which needs
  `--nogui` by its own words. In it: `test_click_leaves_nothing_1976` ALL PASS (63 checks),
  `test_given_up_leaves_no_step_1977` ALL PASS (145 checks: 17 more than with no display, the
  grab's 14 rows and the three of the second start), `test_drag_abort_backup_1716` ALL PASS
  (112 checks, row E4 in it), `test_placement_preview_doors` ALL PASS (212 checks),
  `test_file_doors_ask_1959` ALL PASS (63 checks), `test_perform_action_undo`,
  `test_perform_action_redo`, `test_cadence_q_scope` (29), `test_fluid_editing`,
  `test_in_hand_not_written_at_the_way_down_1956`, `test_op_values_marked_after_edit_1962`.
- **`tests/headless/wireedit/run_wireedit.sh`, final build:** exit 0, every test `ALL PASS` (`p3_wireedit.log`).
- **The same lists on the build before the last change** (`U` giving up only; logs
  `p2_family_nogui.log`, `p2_family_gui.log`, `p2_wireedit.log`): no display 47/48, the one
  FAIL `test_drag_abort_backup_1716` rows O2 and O3, which is how the rewritten rows of F2 were
  found (ALL PASS since); display 46/47 with one TIMEOUT, `test_shape_draw_gate` after 200 s:
  that suite is registered for the arm without a display only (`hcases`), its row
  `place_text` opens the text dialog on a display and waits; the build as handed back after pass 1 stops at the same place on a display (after the row
  `B rect + add_graph`, at `xschem place_text`) and is ended by the bound
  (`shape_gate_pass1_gui.log`, rc 124): not this pass's. It is left out of the display list
  of the final build; wireedit exit 0.
- **The second reader's probes against the final build, in his folder under new names**
  (`/home/analog/gbs15/R8/Uv/uf/logs/*r4.*`; the user's start line on the bandgap bench, real
  keys and mouse): `pHr4.after.log`: all 16 rows `same0=1` (h2 to h7 the paste and `U`, m2 to
  m5 `u` in mid-move, d2 to d6 `u` in mid-drag); `pDr4.after.log`: a14 to a20b and c1 to c8
  (the pin form and the label by Ctrl-p: Escape, `u`, `U` leave the first sheet, flag 0, no
  autosave file); `rc2r4.after.log` and `rc4r4.after.log` (a paste given up, then the session
  killed or File > Quit, then the next start): `box seen=0`, no file beside the cell;
  `pBr4.after.log`, his by-kind probe (each combination at the tip of the list, at its bottom
  with two steps to redo, and in its middle followed by the next real edit): a graph, the pin
  form, a paste, a move of `V1`, a move of `x1`, a copy, a text with two devices selected, a
  symbol, a text, each by Escape, `u` and `U`, and a drag of `x1` by Escape and `u`: all 29
  `ok`. (The runs `*r2.*` and `*r3.*` there are the same probes on earlier builds of this
  pass; `pBr3.after.log` is the one that read `BAD@2` for the way `U`.)
- **Red first.** `suite.sh pass1 <suite>` (the suites of the final tree on the build as handed
  back after pass 1, display arm): `test_click_leaves_nothing_1976`: 12 FAIL, U1 U2 U3 U4 U4b U5 U6 U7 U8 U10 U12 U13;
  `test_given_up_leaves_no_step_1977`: 54 FAIL, Q3 Q4 Q6 to Q11, B1 to B5, rows 1 2 3 4 8b of
  `G-sympin`, `G-schpin`, `G-label`, rows 1 2 3 4 5 7 8b 10 11 of `G-graph` and `G-image`, rows
  1 to 7 and 8b of `G-grab`; `test_placement_wire_gate` (no display): 1 FAIL, "E6 the gesture
  left no step"; `test_drag_abort_backup_1716` (no display): 2 FAIL, O2 and O3. On the
  unrepaired copy of `7d7b1da00` (`suite.sh before`): 31 and 73 FAIL, the pass 1 reds with
  these.
- **Probes of mine:** `pass2.tcl` (F2, F3, F1 on the fixture, both builds), `f4.tcl` (the five
  placements and the grab, both builds, both arms), `inhand.tcl`, `grab.tcl`, `grab2.tcl` (the
  trace that showed the grab's own step), `ro.tcl` (the read-only click).
- **Last step, on the final files:** display arm, `run_suites.sh` with the two new suites:
  `test_click_leaves_nothing_1976` ALL PASS (63 checks), `test_given_up_leaves_no_step_1977`
  ALL PASS (145 checks), `RESULT: 2/2 runs passed` (`p4_last_gui.log`); `run_suites.sh --nogui`
  with the two new suites, the two rewritten ones, the recovery offer's and the five fences
  (`p4_last_nogui.log`): `test_click_leaves_nothing_1976` (63), `test_given_up_leaves_no_step_1977`
  (128), `test_placement_wire_gate` (189), `test_drag_abort_backup_1716` (74),
  `test_file_doors_ask_1959` (16), `test_issue_stamp` (102), `test_home_isolation` (123),
  `test_startup_quiz` (421), `test_ase_saved_results_1705` (79), `test_registered_banner_1626`
  (10): all ALL PASS, `RESULT: 10/10 runs passed`.
- The full regression was not run (the driver's).

## Pass 3

After the reader's closing read (`/home/analog/gbs15/driver/verify8_U.md`, section `Closing
read of pass 2`: every repair holds in the user's form; C1 made by pass 2, C2 and C3 older, C4
rows and papers) and the driver's message. Kept to its points. "Red on pass 2" is the build as
handed back after pass 2 (`/home/analog/gbs15/R8/U/pass2/src`, a copy taken before this pass's
one change; `suite.sh pass2 <suite>`).

### C1, REPAIR (made by pass 2): a screen grab asked for with a thing in hand

`grabscreen()` (src/draw.c), the reader's cure: the four gates (`leave_wire_draw_for()`,
`leave_shape_draw_for()`, `leave_placement_for()`, `leave_merge_for()`) now run BEFORE the
grab's note, its undo step and its store, where they stood after the store. The note and the
step moved with them from the top of the block (before the surface is made) to just before the
store, so a grab that fails takes no step any more; the gates still come after every way the
grab can fail. Nothing else was changed in this pass.
What it was: the gate's teardown of the thing in hand dropped the whole selection, the freshly
stored picture's included, so `move_objects(START)` took nothing and the picture lay ON the
sheet, not in hand (older); and since pass 2 that teardown found the grab's own note and
declared nothing, so the picture was in no file and a Quit that asks nothing lost it (pass 2's).
My pass 2 gap said such a grab "behaves as before this issue": read from the code, not
driven, and wrong.
Rows, `test_given_up_leaves_no_step_1977.tcl`, group GS (display arm; each read after the
user's next action): GS0 a symbol in hand; GS1 the grab asked for: the symbol is given up, the
grab is in hand and selected, a clean title; GS2 Escape: the count of objects is the sheet's,
no `*`, no autosave file; GS3 `u` changes nothing; GS4, GS4b the grab put down: one object
more, the `*`, the picture in the autosave file; GS5 one `u` takes it away; GS6 `U` puts it
back; GS7, GS8 the same door with a paste in hand over an edit (Escape, then `u` takes the
EDIT back); GS9, GS10 with a pin of a form in hand. Red on pass 2
(`test_given_up_leaves_no_step_1977_pass2_gui.log`, 7 FAIL): GS1 GS2 GS3 GS4 GS4b GS8 GS10
(GS2 read 16 objects for 15: the picture left on the sheet; GS4b read `nofile`). The reader
had driven the symbol; the paste and the pin of a form were "read from the code" in his report
and are rows GS7 to GS10 now.

### C4, rows and papers

Group GR of the same suite, for `sympin`, `schpin` and `label` (both arms): the form's command
given three times with the name typed on, as the form gives it at every key (proc `take3`),
then as the G rows: GR-k-0 one preview in hand, a clean title, no autosave file; GR-k-1
Escape; GR-k-2 the next `u`; GR-k-3 with something to redo before; GR-k-4, GR-k-5 given up by
`u`, the next `u`; GR-k-6, GR-k-7 the third preview put down, one `u`. Green on pass 2 (the
re-arm's hold is that pass's code: guards); red on pass 1: rows 0 to 3 of each form
(`test_given_up_leaves_no_step_1977_pass1_gui.log`). The receipt's sentence on the grab gap is
corrected (Gaps, and the line under "What was left" of pass 2).

### C2 and C3, not built: cards

- C2 (older, both trees): `Cancel` at the recovery question, then a paste: the earlier
  session's edits are gone at Ctrl-v. Issue 1977, Open 4, with the reader's steps, and the
  plain sentence that this round's removal of the file after the giving up comes AFTER that
  loss and does not make it.
- C3 (older): `u` with a wire begun, and `u` with `m` waiting for a click. Issue 1976, Open 5.

### Kept as the reader weighed them

Rows O2, O3, E4 of issue 1716; a graph, an image and a grab in hand left out of the write that
leaves the sheet; the undo step taken when a graph or an image is taken in hand; `U` giving
up only. Nothing changed there.

### What I ran in pass 3

One build (`make -C src`, serial, at `nice -n 15 ionice -c 3`; `make11.log`), then, one process
at a time, on a private display; logs in `/home/analog/gbs15/R8/U/`:

- **Display arm** (`p5_gui.log`, `run_suites.sh`): `test_click_leaves_nothing_1976` ALL PASS
  (63 checks), `test_given_up_leaves_no_step_1977` ALL PASS (181 checks),
  `test_drag_abort_backup_1716` ALL PASS (112 checks): `RESULT: 3/3 runs passed`.
- **No display** (`p5_nogui.log`, `run_suites.sh --nogui`): `test_click_leaves_nothing_1976`
  ALL PASS (63 checks), `test_given_up_leaves_no_step_1977` ALL PASS (152 checks; the rows GS
  and the grab's G rows skip themselves there), `test_drag_abort_backup_1716` ALL PASS (74
  checks), `test_placement_wire_gate` ALL PASS (189 checks): `RESULT: 4/4 runs passed`.
- **`tests/headless/wireedit/run_wireedit.sh`:** exit 0, every test `ALL PASS`
  (`p5_wireedit.log`).
- **Red first:** `suite.sh pass2 test_given_up_leaves_no_step_1977` (display arm): 7 FAIL, the
  GS rows named above, 174 passed; `suite.sh pass1` of the same: the GR rows 0 to 3 of the
  three forms and the GS rows among its reds.
- **The reader's probe for C1 against the repair, in his folder under a new name**
  (`/home/analog/gbs15/R8/Uv/uf/logs/pOr5.after.log`; the user's start line on the bandgap
  bench, Tools > `Grab screen area`, a band drawn with a symbol in hand): the symbol goes (26
  devices), the picture is in hand (`sel={rect:}`, the placement under way), flag 0; Escape:
  no picture, flag 0, no autosave file.
- **Last step, the five fences with no display on the final files** (`p5_fences.log`):
  `test_issue_stamp` (102 checks), `test_home_isolation` (123), `test_startup_quiz` (421),
  `test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10): all ALL PASS,
  `RESULT: 5/5 runs passed`.
- Not run again in this pass: the rest of the family (the change is the order of statements
  in `grabscreen()`, and rows); the full regression (the driver's).

## Gaps I know of

- **Issue 1956's "in hand" now covers a graph, an image and a screen grab.** They carry the
  creator's note (`placement_creates()`), which is what lets the teardown tell what the
  placement made from what rode along; the same note makes the write that leaves the sheet
  (the way down, `xschem backup write`) leave them out while they are in hand, as it does a
  symbol. Measured (`inhand.tcl`: an edit, the thing taken in
  hand, `xschem backup write`): on the pass 1 build the autosave file holds the graph, or the
  image, in hand; now it does not, and it holds the edit in both. A symbol in hand was already
  left out. A paste in hand is written as before. Rows of issue 1956's suite: all green.
- **A graph and an image take an undo step when they are taken in hand** (they took none).
- **An autosave file that stood beside a clean sheet BEFORE Ctrl-v** (one the user did not
  take at the start: `Cancel` there says "the first edit made here replaces it") was replaced
  in place by the paste's write, as by any first edit, and is this window's from then on; when
  that paste is given up it is now removed, where before it stayed, holding the clean sheet.
  Its old content was gone at Ctrl-v in both cases. Read from `write_backup()` and
  `remove_backup_if_owned()`, not driven.
- A screen grab asked for with a thing in hand: cured in pass 3 (rows GS: a symbol, a paste, a
  pin of a form in hand; display arm). With a graph, an image, a text or another grab in hand
  it goes the same road (`leave_placement_for()`); not driven.
- Not driven: the copy that keeps pins connected (`copy_objects()` with a kissed start: no
  door of the user's form arms it); the context menu's `Insert text`; the label by Ctrl-p (the
  reader drove it); a second window or tab (the note is a field of the window's own context);
  the forms, the graph, the image and the grab in the user's form (fixture only, both arms;
  the grab on a display only).
- With the undo off, or when something else moved the undo list while a thing was in hand,
  every teardown is what it was before these issues (by design: `undo_gesture_holds()`).
- Rows that lean on the machine: B5 and B7 of the 1977 suite start a second xschem on the
  display and wait for its start's offer (bounded: the child ends itself when the offer says
  it is done, or after 200 polls, under `timeout 150`); the offer itself gives up if the main
  window is not on screen within its own ten seconds, and B7 (the control) would then read
  `box 0`. Both passed on every run here, with the load average up to 48. The `G-grab` rows
  warp the pointer of the display they run on and hold the product's own global pointer grab
  between their press and release.
- The line of issue 1962 after a paste given up (`verify7_O.md` M3) was not measured again.
- 1366x768: no dialog is involved; not run.

## Findings

### F1 (older, not cured): `u` with a wire begun takes back the edit before it, the wire stays in hand
The second reader's; not ruled. Issue 1976, Limits.

### F2 (older, noise): every press given through `xschem callback` with no display prints
`tclvareval(): error executing .drw configure -cursor {}: invalid command name ".drw"` on
stderr (`today_before_nogui.log`, `today_after_nogui.log`: the same count in both); no row
reads it.

### F3 (older, not cured): after `U` of a pin of the symbol form that was put down and undone, the pin is back without its name text
`f4.tcl` rows `sympin 8`, `8b`, `8c`: put down 17 objects, `u` 15, `U` 16; the same on the
pass 1 build (`f4_pass1.txt`). Driven on a schematic sheet, where that form is out of place;
not followed.

## What changed that nobody asked for

- After Escape (and now `u`) in mid-drag of a device with a pin on a pin, the device stays
  selected (before: nothing selected, because the reload dropped it).
- Outside the Cadence-style form with `enable_stretch` on: a click on one of several selected
  devices that has a pin on a pin keeps the whole selection (read from the code, not driven).
- After Escape following `t`, and after a screen grab given up, what rode along is still
  selected (before: deleted).
- A thing in hand that is given up no longer declares an edit: no autosave file beside a
  clean sheet, the autosave file of an edited sheet not rewritten, and (read from the code)
  the Netlist and Simulate buttons keep their colour.
- `u` or `U` with a thing in hand or a move under way gives up only that (before: a symbol or
  a text stayed on the sheet; a move was "made again" by the next `U`; `U` with a paste left
  the copy on the sheet).
- `xschem undo` and `xschem redo` in mid-drag no longer orphan the drag (issue 1716's rows O2,
  O3, E4, rewritten).
- A graph and an image take an undo step when taken in hand; put down, `u` takes them away.
- A graph, an image and a screen grab in hand are left out of the write that leaves the sheet.
- A click on a device with a pin on a pin no longer reloads the sheet from the undo folder.

## What the driver must decide

1. Two cards for the user, not built: C2 (issue 1977, Open 4: `Cancel` at the recovery
   question, then a paste) and C3 (issue 1976, Open 5: `u` with a wire begun or with `m`
   waiting).
2. Kept after the reader's closing read, as built in pass 2: the rewritten rows O2, O3, E4 of
   `test_drag_abort_backup_1716` with issue 1716's passage; a graph, an image and a grab in
   hand left out of issue 1956's write; the undo step a graph and an image take when taken in
   hand; `U` giving up only. The cards the driver keeps for the user stand: only the thing in
   hand goes at `u` and `U`; the selection kept after Escape.
3. Join: `run_core()`, `abort_placement_preview()`, `abort_pending_merge()`,
   `stamp_placement_preview()`, `clear_placement_preview()`, `move_objects()` and
   `grabscreen()` are changed here; `remove_backup_if_owned()`, `write_backup()`, `push_undo()`
   and `pop_undo()` are only called. `tests/run_regression.tcl` is as after pass 1.
