# R9-G: things in hand: a paste and the autosave file, `t` places the text alone, `u` with a wire begun

Item G of the ninth round. Issues **2005**, **2006**, **2007** (all three numbers used). Built
on 8 December 2026 in `/home/analog/g9g` (a clone at `bf872871b`), not committed. Probes, logs
and the rehearsal: `/home/analog/gbs15/R9/G/`.

## Procs and C functions changed or added (full names)

Changed:
- `merge_file()` (src/paste.c): takes the creator's note before the load; declares nothing
  while a copy is in hand, when nothing came, when the file cannot be opened.
- `abort_pending_merge()` (src/callback.c): holds the declaration of its delete while nobody
  else declared an edit; no longer restores the flag or removes an autosave file.
- `in_hand_begin()` (src/save.c): `STARTMERGE` is an arm bit; a paste is left out of a write
  that leaves the sheet.
- `new_wire()` (src/actions.c): notes the points of the run and the undo list at every click.
- `run_core()` (src/scheduler.c): the `undo` and `redo` arms call `wire_run_step()`; the `undo`
  arm calls `undo_gives_up_wire_or_waiting()`.
- `escape_terminal()` (src/callback.c): its body is now `escape_do(1)` (the same statements).
- `handle_key_press()` (src/callback.c): the `t` arm calls `placed_alone()`.
- `context_menu_action()` (src/callback.c): the `Insert text` pick calls `placed_alone()`.
- `grabscreen()` (src/draw.c): calls `placed_alone()` after its gates.
- `callback()` (src/callback.c): one call of `declare_paste_left_in_place()` at its entry.
- `set_modify()` (src/actions.c): where it clears the flag (a save, a load) it takes the note
  `merge_undeclared` off, unless the copy is still in hand (one line).
- `move_objects()` (src/move.c): the END tail takes the note `merge_undeclared` off (one line).
- `save_selection()` (src/save.c): counts the writes of the clipboard (one line).
- the `cut` and `delete` arms of the `xschem` command (`xschem_cmds_c()`, `xschem_cmds_d()`,
  src/scheduler.c), the Ctrl-x and Delete arms of `handle_key_press()` and the `cut` pick of
  `context_menu_action()` (src/callback.c): the cut notes the clipboard; with a paste in hand
  they give the paste up.
- `Xschem_ctx` (src/xschem.h): new fields `wire_run_n`, `wire_run_top`, `wire_run_cur`,
  `wire_run_head`, `wire_run_x[]`, `wire_run_y[]`, `merge_undeclared`, `merge_is_cut`,
  `cut_noted`, `cut_serial`, `cut_stamp[]`, `cut_sheet[]`; new define `WIRE_RUN_MAX`.

Added:
- `wire_run_step()` (src/actions.c), `undo_gives_up_wire_or_waiting()` (static,
  src/scheduler.c), `escape_do()` (static) and `escape_gesture()` (src/callback.c),
  `placed_alone()` (src/callback.c), `declare_paste_left_in_place()` (static, src/callback.c),
  `escape_gesture_keeping_selection()` and `paste_in_hand_given_up()` (src/callback.c),
  `clipboard_cut_note()` and `clipboard_holds_this_cut()` (src/save.c).

No Tcl proc of `src/` was changed. `src/startup_quiz_bank.tcl`: three questions corrected, four
added (below).

## What is built

### Issue 2005 (two cards, both `repair`)

What the user saw, and why: at Ctrl-v `merge_file()` ended with a flat `set_modify(1)`, so a
copy that only hung on the pointer already had the `*` and was written into the autosave file.
If xschem ended there the next start offered it back, put down. After `Cancel` at `Recover
unsaved changes?` that write replaced the earlier session's file, also when the paste was then
given up; `abort_pending_merge()` afterwards put the flag back and removed the file (issues
0244, 1977), which could not give the earlier file back.

Now: a copy in hand declares nothing (the declaration is held, `xctx->modify_hold`); the click
that puts it down declares the edit (the accept arm of `move_objects(END)`, unchanged); a paste
given up leaves the flag, the title and the files beside the cell as they were; a write that
leaves the sheet leaves the copy out (`placement_creates()` in `merge_file()`, `STARTMERGE` in
`in_hand_begin()`); a paste that brings nothing declares nothing and takes its undo step back.

**A defect my first cut made, found on my own read and cured in the same pass:** a paste in
hand is always selected, and every `unselect_all()` with something selected zeroes the gesture
bits. A deselect by a command while the copy hangs (`xschem unselect_all` typed, or any command
that unselects) therefore leaves the
copy on the sheet, deselected: that is old (issues 0265, 0262: the bare deselect is ungated on
purpose), and the copy was an edit only because Ctrl-v had declared it. With nothing declared at
Ctrl-v it stood on the sheet under a clean title, and on an edited sheet it was in no autosave
file. Cure: `merge_file()` notes `xctx->merge_undeclared`; the put-down and the teardown take
the note off; `callback()` declares the copy at the entry of the next event when the bit is
gone and the stamp still names it (`declare_paste_left_in_place()`). Not inside
`unselect_all()`: the brackets that zero `ui_state` and put it back must not be taken for a
deselect. Rows L0 to L6; red on the build without the cure (kept as `src/xschem.mid` for the
run, log `G/L_xschem.mid_nogui.log`: L1, L2, L4), green on the unrepaired binary (the old
behaviour) and on the last build. And one more step of the same cure: File > Save unselects
before it writes, so on a sheet with unsaved edits a copy in hand is left on the sheet and
saved (older, issue 0358); the event entry then declared that copy again and the title got a
`*` right after a save. `set_modify()` takes the note off when it clears the flag with no
paste in hand. Row V3, red on a build without that line (`G/V_xschem.nosave_nogui.log`).

**File > Save with a copy in hand, measured** (`G/probes/p_save.tcl`, rows V): on a sheet with
no unsaved edit Save writes nothing and the copy stays in hand (before: the copy was written
into the saved file and left on the sheet: rows V0, V1 red on the unrepaired binary); on a
sheet with unsaved edits it is as before (saved with the copy, a clean title).

"Today" measured first, in the user's form (`G/reh/logs/before_k1.txt`, `before_k2.txt`, on
`/home/analog/gopw`): at Ctrl-v `title={xschem [3] - tb_bandgap.sch*}`, `modified=1`, the
autosave file with 27 devices; the next start shows the box. After
(`after_k1.txt`, `after_k2.txt`): no `*`, `modified=0`, `no autosave file`; the next start
shows the Tip of the day and no box. The card of `Cancel`: see "The user's form" below.

### Issue 2006 (`alone`)

The `t` arm of `handle_key_press()`, the `Insert text` pick of `context_menu_action()` and
`grabscreen()` took the new thing in hand without unselecting, so `move_objects(START)` grabbed
the selection with it and the click that put the text down moved the devices. All three now
call `placed_alone()` (an `unselect_all(1)`) after their gates, where the `place_text` verb
(Tools > `Insert text`) always unselected. "Today" in the user's form
(`before_t_1920.txt`): V4 went from 375,-202.5 to 1855,97.5 when the text was put down; after:
it stands at 375,-202.5.

Escape after `t` (issue 1977's second half): the text goes, the devices stand where they stood,
and **nothing is selected** (it was: "still selected"). Rows T0, T2 of
`test_given_up_leaves_no_step_1977` and the quiz question `escape-after-text-keeps-devices`
are corrected.

### Issue 2007 (`step`)

The `undo` arm had no gate for a wire or for a command that waits for its click. Now
`new_wire()` notes the run's points and the undo list as the run leaves it;
`wire_run_step()` steps the run one point back (`u`) or forward (`U`) while the step on top of
the list is the run's own; otherwise `undo_gives_up_wire_or_waiting()` gives up the wire, a
wire command that waits for its first click, and `m` or `c` that waits for its click, through
`escape_gesture()` (Escape's teardown without `tclstop`, so no simulation is stopped by `u`).

The walk against a hand list (rows W-*-10, W-*-11, for both undo kinds, fluid editing on and
off, the wire at right angles and free): an edit, `w`, three clicks (pieces a, b);
`u` x5 = b goes, a goes, the wire is given up, the edit is taken back, nothing;
`U` x4 = the edit, a, b, nothing.

### Rows of older suites that moved (the brief asked for the list)

| suite, row | old claim | new claim | why the new one is right |
|---|---|---|---|
| `test_paste_modify_flag_0244` A2 (both doors) | "arming dirties": `modified` 1 at the arm on a clean sheet | "arming declares nothing": the paste is armed and `modified` is 0 | the card: the paste marks the sheet when the copy is put down (row A4 of that suite still holds the `*` at the put-down, and A2's last rows still hold 0 after the cancel) |
| `test_given_up_leaves_no_step_1977` B0 | a paste in hand: the autosave file is written, with the copy | no file is written and the title is clean | card 2 |
| same, T0 | `t` with R1, RD selected: the two ride along (3 selected) | the text is in hand alone | issue 2006 |
| same, T2 | after Escape R1 and RD are still selected | nothing is selected | `t` dropped the selection when it started |
| `test_in_hand_not_written_at_the_way_down_1956` RD1, RD3 | `t` with the block selected, `xschem descend` typed / the key `e`: down into the block | nothing is selected to go down into: the sheet is not left, the file is as it was | issue 2006; the form's road (RD2, RD6), which selects the block itself, still goes down and still leaves the text out |
| same, M1 to M3 | a COPY in hand is written at the way down and at `xschem backup write`, and is on the sheet after the way back | it is not written and not on the sheet after the way back | card 2 ("as a text in hand is"); issue 1956's third rule reversed for a copy (D1) |
| same, M4 to M7 | a block CUT from this sheet and in hand is written and on the sheet after the way back | the same (these rows read again as before this item) | the ruling on the reader's F1: a cut block lives nowhere else |
| same, M8 (new) | | the block cut and in hand, a look into it, a device copied below, back up: the block is on the sheet and in the autosave file | the reader's `B1-copy` |

The 0244 rows that hold the flag of a sheet WITH edits across a cancelled paste (A1, B, C, D)
did not move.

### Suites (all registered in BOTH lists, before `test_no_untitled_litter`)

- `tests/headless/test_paste_in_hand_writes_nothing_2005.tcl`
- `tests/headless/test_text_placed_alone_2006.tcl` (group G, the screen grab, on a display)
- `tests/headless/test_u_steps_a_wire_run_2007.tcl`
- `tests/headless/in_hand_keys_2005.tcl`: the keys and the mouse of the user's form, shared by
  the three (not a suite).

How each row was seen red: every suite was run on the unrepaired binary (a copy of the clone's
build kept as `src/xschem.before`, given to `run_suites.sh` as `XSCHEM=`), logs
`G/red_nogui_<suite>.log` and `G/red_gui_test_text_placed_alone_2006.log`:
- 2005: red A1, R0 (and the rest of group R, aborted on the file the old code had removed), E0,
  E1, W0, W2, W4, S1, N0, N1, N2 (the last run on the unrepaired binary:
  `G/L_xschem.before_nogui.log`, 12 red). Rows A0, A2 to A9, E2, E3, W1, W3, W5, S0, S2, M0, M1
  and L0 to L6 are green on the unrepaired binary (they hold what must not change); L1, L2, L4
  were red on the build without the cure of the copy left by a deselect
  (`G/L_xschem.mid_nogui.log`). The next-start rows A1b, R2b, R2c were added after the cure;
  their "before" is the rehearsal (`before2_k2.txt`: the box comes up; `before2_c2.txt`,
  `before2_c3.txt`).
- 2006: red T0, T1, T4, T5, T7 and C0, C1, C4, C5, C7 without a display; G0, G1 on a display.
  V0, V1 (Tools > `Insert text`) are green on both: that door always unselected.
- 2007: red on the unrepaired binary for every configuration: rows 1, 2, 6, 7, 8, 9, 10, 13, 14
  of W, and A1, M-m-1/3/4, M-c-1/3/4, X0, X1, X2. Row W-*-14 was first written wrong (two pieces
  in one line are merged by `autotrim_wires`; a sorted list read by its last entry): corrected
  to turn a corner and to compare the whole list; lesson added to `doc/claude/TEST_LESSONS.md`.

### Quiz (topic counts read from the bank after the change)

Corrected: `in-hand-not-written-at-way-down` (its explanation said a paste in hand is written),
`autosave-none-after-paste-given-up` (explanation and proof: the file is no longer written and
removed), `escape-after-text-keeps-devices` (the right answer is now "no longer selected").
Added: `paste-in-hand-declares-nothing` (topic `Clipboard`, 3 of 6),
`text-placed-alone` (new topic `Texts`, 1), `undo-steps-a-wire-run` and
`undo-gives-up-a-wire-begun` (topic `Wires`, 4 of 6).

### Papers

Issue files 2005, 2006, 2007 (stamps valid: `tclsh tests/headless/issue_stamp.tcl` says
`ISSUE-STAMP: ok (0 problems)`). One dated note each in the files of issues 1956 (rule 3), 1976
(Open 5) and 1977 (Open 4, the two sentences that changed). `doc/claude/WIRING.md`: the wire
run and landmine 19. `doc/claude/TEST_LESSONS.md`: two lessons.

## The user's form (their start line, a copy of their settings, real keys and mouse)

`G/reh/` (the eighth round's rehearsal scripts, pointed at this copy; `chain.sh`, `sc/g.tcl`).
Logs `G/reh/logs/before_*.txt` (on `/home/analog/gopw`) and `after_*.txt`.

All at 1920x1080 with the Tip of the day on; the `t` and `w` steps also at 1366x768 (the item
adds no window and no sentence; the text dialog `Enter text` is 737x324 with `OK` in view on
both). Each line below is copied from the logs.

**Issue 2005, a copy in hand and the next start** (`before_k1`, `after_k1`, `after_k2`):
- before, at Ctrl-v: `title={xschem [3] - tb_bandgap.sch*} ... modified=1 inst=27 ... {tb_bandgap~.sch} ; autosave file 3448 bytes ...: 27 devices`; the next start: `{.__tk__messagebox 'Recover unsaved changes?'}`.
- after, at Ctrl-v: `title={xschem [3] - tb_bandgap.sch} ... modified=0 inst=27 sel=1 ; ui_state=296 ... no autosave file`; xschem ended by `kill -9`; the next start: `k2: NO box \`Recover unsaved changes?\` within 10 s`, 26 devices, a clean title.

**Issue 2005, `Cancel` at the recovery question** (`after_c1`, `after_c2`, `after_c3`): V4
deleted and xschem ended by `kill -9` (`autosave file 3314 bytes, mtime 1796755516: 25 devices,
V4 in it=0`). The next start: the box, `Cancel clicked`; `modified=0 inst=26`. Click V1, Ctrl-c,
Ctrl-v: `modified=0 inst=27 ... autosave file 3314 bytes, mtime 1796755516: 25 devices, V4 in
it=0` (the file is as the earlier session left it); Escape and `u`: the same line with
`inst=26`. File > `Quit Xschem` asks nothing. The third start: the box again; `Yes clicked`:
`title={xschem [3] - tb_bandgap.sch*} modified=1 inst=25 ... V4 GONE`.
(The `before_k2`, `before_c2`, `before_c3` logs of the first chain end early with a `PROBE-ERR`
line: a fault of the probe, a `return` inside its script, repaired before the `after` chain.
The steps were run again on both trees, `before2_*` and `after2_*`, the second on the build
with the cure of the copy left by a deselect:)
- before (`before2_c2`, `before2_c3`): after `Cancel`, at Ctrl-v: `title={xschem [3] - tb_bandgap.sch*} modified=1 inst=27 ... autosave file 3448 bytes ...: 27 devices` (the earlier session's file written over, V4 in it again); after Escape: `no autosave file`; the third start: `NO box \`Recover unsaved changes?\` within 10 s`, `V4 on the sheet`: the earlier session's edit is lost.
- after (`after2_c2`, `after2_c3`): at Ctrl-v, after Escape and after `u`: `autosave file 3314 bytes, mtime 1796756986: 25 devices, V4 in it=0` each time (the same file, not written again); the third start: the box, `Yes clicked`, `modified=1 inst=25 ... V4 GONE`.
- `after2_k1`, `after2_k2`: as `after_k1`, `after_k2` above.

**Issue 2006** (`before_t_1920`, `after_t_1920`, `after_t_1366`): V4 and V5 selected, `t`,
`look` typed in the real dialog, `OK`, the text put down 150,120 px away.
- before: `the text in hand: ... sel=3 ... selected={{V4} {V5}}`; put down: `V4 at 1855,97.5 ; V5 at 2115,97.5`.
- after: `the text in hand: ... modified=0 inst=26 sel=1 ... selected={}`; put down: `V4 at 375,-202.5 ; V5 at 635,-202.5 ; texts=6`; `u`: `texts=5`, the devices where they were; `U`: `texts=6`. `t` again with V4 selected, Escape: `V4 at 375,-202.5 ; texts=6 ... sel=0`.

**Issue 2007** (`before_w_1920`, `after_w_1920`, `after_w_1366`): V4 deleted (the edit), `w`, a
click, `u`.
- before: `u with the wire begun and nothing put down: ui_state=1 last_command=1 ; V4 on the sheet` (the edit taken back, the wire still in hand).
- after: `ui_state=0 last_command=0 ; V4 GONE`; the next `u`: `V4 on the sheet`; `U`: `V4 GONE`.
  A run of three points: `new={{280 -840 370 -840} {370 -840 370 -780}}`; `u`: `ui_state=1 ; wires=12 new={{280 -840 370 -840}}`; the next click 60 px to the right: `new={{280 -840 430 -840}}` (the piece starts at the end of the first one; the two lie in one line and are one wire); `u`, `u`: `ui_state=1 ; wires=11 new={}`; `u`: `ui_state=0 last_command=0`; `u`: `V4 on the sheet`; `U` four times: V4 gone, the first piece, the second, nothing.
  `m` with nothing selected: `ui_state=65536 ui_state2=8448`; `u`: `ui_state=0`, the wires and V4 as they were; a click on V1 and a move of the pointer: `V1 at 225,-322.5` twice (nothing is moved).

**A deselect while the copy hangs** (`after3_d_1920`, the last build): Ctrl-v:
`modified=0 inst=27 ... no autosave file`; `xschem unselect_all` typed; right after it:
`title={xschem [3] - tb_bandgap.sch} modified=0 inst=27 sel=0 ; ui_state=0` (the copy lies on
the sheet, the title still clean); the pointer moved 15,10 px: `title={xschem [3] -
tb_bandgap.sch*} modified=1 inst=27 ... autosave file 3448 bytes ...: 27 devices`; `u`:
`inst=26`. Then V4 deleted, a copy of V1 in hand and given up: `autosave file 3314 bytes, mtime
1796757636: 25 devices, V4 in it=0` before and after Escape (the edit, never the copy).

**The cure each paper names, followed by hand:** no sentence of the product was added or
changed by this item, and after the repair pass the papers name no cure of their own either
(a block that was cut comes back put down; a copy's original stands).

## States beside the item that were tried

On the test bench, both binaries, with and without a display
(`G/probes/p_states.tcl`, logs `G/probes/p_states_xschem*.log`):
- **The copy put down where it came up** (the pointer not moved, a click): put down, the `*`,
  the file with the copy. Escape after it changes nothing.
- **The autosave off:** the copy in hand: no `*`, no file; put down: the `*`, no file (as every
  edit with the autosave off).
- **A block one level down:** a copy in hand in the block: no `*`, no `blk~.sch` (before: both);
  Escape: nothing left. An edit and a wire begun in the block, `u`: the wire is given up, the
  edit stays; `u`: the edit is taken back.
- **A second tab** (display): the copy in hand in the first tab, a new tab made, back: the copy
  is still in hand, no `*`, no file; a click puts it down. A run with one piece down, a new tab
  and back: `u` takes the piece back with the wire in hand, `u` gives the wire up, `u` takes
  back the edit before: the run's record is the window's own (`xctx`).
- **A read-only sheet** (no display; on a display the refusal is the box `Read-only view`):
  Ctrl-v, `w` and `u` are refused as before; nothing is in hand, nothing is written.
- **An edit declared while the copy is in hand** (rows M0, M1 of the 2005 suite): written with
  the copy; after the paste is given up, written again without it.
- **A deselect by a command while the copy hangs** (rows L): the copy is left on the sheet as
  before and is an edit from the next event on; after a paste given up or put down the same
  deselect declares nothing and writes nothing (L5, L6).
- **Things selected:** three devices copied with others selected (rows S); a device, a wire
  and a label selected before `t` (rows T7, C7); two devices selected before a run that is
  walked back (row X2).
- **The undo in memory, fluid editing off, the wire free:** rows W of the 2007 suite, each of
  the eight combinations.
- **Something else moved the undo list in mid-run** (row X0): `u` gives the wire up and steps
  nothing.
- **Another xschem on the same bench** (rows A1b, R2b, R2c of the 2005 suite, display): a
  second xschem started while the copy hangs in the first is asked nothing; after `Cancel` and
  a paste given up it IS asked again, and its `Cancel` leaves the earlier file as it was.
- Not met by this item: an ASE-L session window (no line of ASE-L is put up or taken down), a
  campaign, `Re-run Point`, a run directory. The mark of issue 1962 over operating-point
  values is no longer set by a copy in hand (nothing is declared); its suite is green; not
  driven in the user's form.

## What ran, with the verdict lines

(The table and the lists below are the LAST pass of the first hand-back. The runs after the
repair pass are under "The repair pass", at its end.)

Everything through `tests/headless/run_suites.sh` under `nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private`, one suite at a time. The LAST pass (after the last change of the C
code; `G/final.sh`, verdict lines in `G/final_pass3.verdict`, logs `G/fam_fin_*`; two earlier
whole passes, `G/final_pass1.verdict` before the cure of the copy left by a deselect and
`G/final_pass2.verdict` before the line of `set_modify()`, were all green too):

| suite | no display | display | display, action log on |
|---|---|---|---|
| `test_paste_in_hand_writes_nothing_2005` | ALL PASS (47 checks) | ALL PASS (50 checks) | ALL PASS (50 checks) |
| `test_text_placed_alone_2006` | ALL PASS (22 checks), `skip: G` | ALL PASS (25 checks) | ALL PASS (25 checks) |
| `test_u_steps_a_wire_run_2007` | ALL PASS (141 checks) | ALL PASS (141 checks) | ALL PASS (141 checks) |
| `test_paste_modify_flag_0244` | ALL PASS (445 checks) | ALL PASS (445 checks) | |
| `test_in_hand_not_written_at_the_way_down_1956` | ALL PASS (53 checks) | ALL PASS (57 checks) | |
| `test_given_up_leaves_no_step_1977` | ALL PASS (152 checks) | ALL PASS (181 checks) | |

- **The family, no display** (`G/fam_run2.txt`, 38 suites: the suites that drive a paste, a
  text placement, the undo keys, a wire command, the autosave file; among them
  `test_click_leaves_nothing_1976`, `test_fluid_capture_1817`,
  `test_discard_removes_autosave_1980`, `test_placement_wire_gate`, `test_shape_draw_gate`,
  `test_placement_preview_doors`, `test_drag_abort_backup_1716`, `test_add_wire_label`,
  `test_op_values_marked_after_edit_1962`): 35 PASS, 3 skip themselves without a display
  (`test_key_graph_context`, `test_perform_action_redo`, `test_perform_action_undo`).
- **The family, display** (the same list without `test_shape_draw_gate`, which times out there
  on the unrepaired binary too, and `test_placement_wire_gate`, which skips itself there):
  36 PASS.
- **The wire-edit suites** (`tests/headless/wireedit/run_wireedit.sh`, no display):
  `WIREEDIT: ALL PASS`, 58 suites.
- **The fences, no display, last:** `test_issue_stamp` (102 checks), `test_home_isolation`
  (123), `test_startup_quiz` (459), `test_ase_saved_results_1705` (79),
  `test_registered_banner_1626` (10), `test_ase_simchoice_1395`, `test_fluid_capture_1817`:
  7 PASS.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `tclsh /home/analog/gbs15/R9/check_lists.tcl /home/analog/g9g`: both lists end at
  `test_no_untitled_litter`, no entry twice, the quiz bank complete.
- The full regression was NOT run (the driver's).
- The rehearsal: `G/reh/logs/chain_before.done`, `chain_after.done`, `chain2.done`,
  `chain3.done`
  : every start ended as its step says (`exit=137` where the step ends xschem by a signal,
  `exit=0` otherwise); no autosave file was left in the tree.

## What changed that nobody asked for

- **A copy in hand is not on the sheet after a way down and up** (D1; a block cut from this
  sheet comes back put down, as before: the repair pass).
- **The `*` no longer shows while a copy hangs on the pointer**; it comes with the click.
- **`t` then `Cancel` in the text dialog leaves nothing selected** (D3).
- **After Escape following `t` nothing is selected** (issue 1977 left the devices selected).
- **A screen grab drops the selection** when the picture is taken (the card names it as a door
  that carried the selection; the chosen option speaks of `t`).
- **`U` inside a run makes the stepped-back piece again and moves the wire in hand to its
  end** (needed for the walk of `u` and `U`; the card speaks of `u`).
- **`u` with a wire command that waits for its first click, and with `c` waiting,** gives it
  up (the card names the wire begun and `m`; these two are the same state by another key).
- **A paste that brings nothing leaves no `*`, no file and no undo step** (it set the `*`,
  wrote the file and left a step whose `u` showed nothing).
- **Ctrl-s with a copy in hand on a sheet with no unsaved edit saves nothing and leaves the
  copy in hand** (it saved the copy into the file and left it on the sheet). On a sheet with
  unsaved edits Save is as it was (D6).
- **Escape's own road is not changed** (`escape_terminal()` runs the same statements).

## The repair pass (the second reader's findings, rulings `/home/analog/gbs15/R9/rulings9_G.md`)

Each finding was seen again before anything was changed: the rows below were run on the build
of the first hand-back (kept as `src/xschem.p1` for the run; logs `G/p2_xschem.p1_nogui_*.log`)
and on the repaired build (`G/p2_xschem_nogui_*.log`); and the reader's own probes
(`/home/analog/gbs15/R9/Gv/pB.tcl`, `pA.tcl`, `pE.tcl`, `pG.tcl`, read where they stand, never
written) were run on the repaired build, logs `G/probes/reader_p*_p2_*.log`.

**F1 (HIGH): a paste whose source was a CUT of this sheet keeps issue 1956's third rule.**
The cut notes the clipboard file as it left it (device, inode, size, time), how often this
process has written the clipboard, and the sheet (`clipboard_cut_note()`, src/save.c, called at
the three doors of a cut: Ctrl-x in `handle_key_press()`, the `cut` pick of
`context_menu_action()`, the `cut` arm of the `xschem` command); `save_selection()` counts the
writes. `merge_file()` asks `clipboard_holds_this_cut()`: such a paste takes no creator's note
(so `in_hand_begin()` leaves nothing of it out), is declared at Ctrl-v as every paste was
(`xctx->merge_is_cut`), and `abort_pending_merge()` does for it what it did before this item
(the declared delete; the flag of before the paste put back and the file removed on a sheet
that was clean, through `xctx->pre_merge_modified`, which is read again). The note ends when
the clipboard is written again (by this xschem: the count; by another: the file's time), when
the window shows another sheet, and when the block is put down (`move_objects()`, END tail).
A COPY is as built in the first pass: rows M1 to M3 read as they did.
Rows, red before: `test_in_hand_not_written_at_the_way_down_1956` M4, M5, M6 (the old claims
again) and M8 (the reader's `B1-copy`: `{1 11 0 0 1}` before, `{1 12 1 1 1}` after);
`test_paste_in_hand_writes_nothing_2005` W4, W4b (a device cut and in hand is in the autosave
file and in the write that leaves the sheet) and W8, W9 (three devices cut and in hand: the
file held 9 devices, now 12). Held on both: W4c, W4d, W5, W5b (a second Ctrl-v after the
put-down is a copy), W6 (cut, then Ctrl-c of another device: a copy), W7 (the clipboard file
written again from outside: a copy), W10.
The reader's probe after: `B1-copy back: ... inst=12 ... autosave: C=12 ... x1=1`; `B3 three cut
and in hand: ... autosave: C=12`; `B3 backup write r=1: ... C=12`.

**What row M8 expects of `u` after the way back (for the join with item H):** the row reads the
sheet and the autosave file right after the way back and presses NO `u`. In this copy `u`
there changes nothing (the undo list is empty after a look into a block; the reader's probe:
`B1-copy u: inst=12 ... x1=1`). With item H's list kept across the look, the steps on top are
the paste's own (taken at Ctrl-v) and under it the cut: I expect the first `u` to take the
block off the sheet (the sheet of before Ctrl-v), the second to bring it back at its old place
(the cut undone), and `U` to put it back where it hung. In every one of those states the
block is on the sheet or one key away, so nothing is lost; but a row that says "the block is
on the sheet after `u`" would be wrong there. The join should drive: cut, Ctrl-v, the look,
Ctrl-c below, back up, then `u`, `u`, `U`, `U`, and read the block after each.

**F2 (MEDIUM): Delete and Ctrl-x with a paste in hand are the give-up.**
`paste_in_hand_given_up()` (src/callback.c: `escape_gesture()`, what Escape does, when
`STARTMERGE` is set; it honours `gate_bypass`) is asked first by the Delete and Ctrl-x arms of
`handle_key_press()`, the `cut` pick of `context_menu_action()`, and the `delete` and `cut`
arms of the `xschem` command (the menu's entries; the `delete` verb asks before the boundary
that would log a delete). Rows R5, R6 of the 2005 suite, for Delete, Ctrl-x, `xschem delete`
and `xschem cut`: red before (`{tb~.sch 0 {12 3 0 1} 1 1}`: the earlier file written over, the
`*`, the bits left set; then `u`: 13 devices), green after (the earlier session's file byte
for byte, nothing declared, nothing in hand; `u` brings nothing). The reader's probe after:
`A-del after: ... mod=0 ... ui=0 ... file-unchanged=1`, the same for `A-ctrlx`.

**F3 (MEDIUM, made by the first pass): a move or a drag under way is given up before the
selection is dropped.** `placed_alone()` calls `abort_operation(0)` while `STARTMOVE|STARTCOPY`
is set (the move's own give-up: `move_objects(ABORT)`, `copy_objects(ABORT)`), then
unselects. Rows E0 to E6 (`t`), F0 to F6 (the context menu's `Insert text`), D0 to D2 (a drag
with the button held) of the 2006 suite: red before (E1: `{{420 80} 8 1 tb~.sch 0 0}`: the
device left where the pointer was with its rubber wires, the `*`, the autosave file), green
after (`{{350 0} 3 0 {} 0 0}`). The reader's probe after: `E2 move begun, t, Cancel: ...
wires=3 ... mod=0 ... RD=350 0 autosave=nofile`; `G1`, `G4` the same. `doc/claude/WIRING.md`,
section 3, has the line. The screen grab in mid-move: read, not driven.

**F4 (LOW): `u`'s give-up keeps the selection.** `escape_do()` takes the deselect as an
argument; `undo_gives_up_wire_or_waiting()` calls `escape_gesture_keeping_selection()`. Row K1
of the 2007 suite (a device clicked, `escape_deselects` on, `w`, `u`): red before (`{0 {} 4}`),
green after; K2 holds that Escape still follows the setting. (The row first selected with
`xschem select instance` and was green on the old build: the selection list is not rebuilt
by that command; lesson in `doc/claude/TEST_LESSONS.md`.) The rest of F4 stays as built
(confirm cards).

**F5 (LOW): NOT repaired, a Limits line instead.** Declaring the copy at the deselect itself
(the `unselect_all` verb) is a few lines, but the form `Descend into ...` is that very
sequence (`xschem unselect_all`, a select, the way down, in one step): the copy would be
declared and written at the form's way down and come back put down, against rows M1 to M3,
which the ruling keeps. Issue 2005's Limits now name the three doors (Quit from the menu, a
typed `xschem save`, a typed way down).

**F6 (papers):** issue 1956's table and its dated note; issue 2005 (what it does now, the
cause, the limits of the cut's note, Open 1); issue 2006 (a move under way); issue 2007 (the
selection at the give-up); `doc/claude/WIRING.md` (section 3 and landmine 19);
`doc/claude/TEST_LESSONS.md`; the quiz explanation of `in-hand-not-written-at-way-down` (a
cut block is written) and the proof of `undo-gives-up-a-wire-begun`. File > Save with a copy
in hand is said once in this receipt now (measured, rows V). `xctx->pre_merge_modified` is
read again (F1).

**Not changed (stays, CARD or CONFIRM CARD):** D2, D3, D4, D5, D6 and the rest of F4.

**What changed that nobody asked for, in this pass:** `xschem delete` and `xschem cut` typed
(or picked from the menu) with a paste in hand give the paste up and delete or cut nothing
else; before, they deleted the copy with a step. After a Ctrl-x of a device, a Ctrl-v of it
and its put-down, a second Ctrl-v is a copy (not written while it hangs); before this item
every paste was written.

**Simulator (COMMON.md, point 53):** none of my own probes or rehearsals of either pass starts
a simulation (no Run, no Netlist and Run, no campaign, no Simulate); 0 runs used the linked
binary. The reader's probes were run with `PATH=/home/analog/gbs15/R9/simbin:$PATH` in front.

**What ran after the repairs** (the same commands as before; `G/final.sh`, verdict lines in
`G/final_pass4.verdict`; then, after the last change, `G/final2.sh`, `G/final2.verdict`):

| suite | no display | display | display, action log on |
|---|---|---|---|
| `test_paste_in_hand_writes_nothing_2005` | ALL PASS (64 checks) | ALL PASS (67 checks) | ALL PASS (67 checks) |
| `test_text_placed_alone_2006` | ALL PASS (39 checks), `skip: G` | ALL PASS (42 checks) | ALL PASS (42 checks) |
| `test_u_steps_a_wire_run_2007` | ALL PASS (144 checks) | ALL PASS (144 checks) | ALL PASS (144 checks) |
| `test_paste_modify_flag_0244` | ALL PASS (445 checks) | ALL PASS (445 checks) | |
| `test_in_hand_not_written_at_the_way_down_1956` | ALL PASS (53 checks) | ALL PASS (57 checks) | |
| `test_given_up_leaves_no_step_1977` | ALL PASS (152 checks) | ALL PASS (181 checks) | |

- The family of the first pass (`G/fam_run2.txt`): no display 35 PASS and the same 3 that skip
  themselves; display 36 PASS (the list without `test_shape_draw_gate` and
  `test_placement_wire_gate`, as before). Both arms were run although most of these suites are
  registered for one.
- The wire-edit suites: `WIREEDIT: ALL PASS`, 58 suites (the `untitled~.sch` that runner
  leaves in the root of the copy removed again).
- The fences, no display: `test_startup_quiz` was RED in that pass, on two things this pass
  made: the corrected explanation of `in-hand-not-written-at-way-down` was longer than the
  bank's budget for an explanation (row A9), and the proof of
  `autosave-none-after-paste-given-up` named a line of `abort_pending_merge()` that the repair
  of F1 changed (row A15). Both corrected (the explanation shortened, the proof names the line
  as it stands); `test_startup_quiz` then: ALL PASS (459 checks). The other six fences passed.
- After that last change (the bank, and one comment in `src/save.c`, a rebuild): the six suites of the table on both arms with the same counts, and the seven fences
  (`test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz` 459,
  `test_ase_saved_results_1705` 79, `test_registered_banner_1626` 10, `test_ase_simchoice_1395`
  31, `test_fluid_capture_1817`): 19 of 19 PASS.
- In the user's form (the start line, a copy of the settings, real keys and mouse, 1920x1080;
  `G/reh/chain4.sh`, logs `G/reh/logs/p2_r1.txt`, `p2_r2.txt`): 
  - F3: V1 clicked, `m`, the pointer moved 80,60 px (`ui_state=40`, two rubber wires), `t`,
    `Cancel` clicked in the real dialog `Enter text`: `V1 at 225,-322.5 ; ui_state=0 ; wires=11
    new={} ; ... modified=0 inst=26 sel=0 ... no autosave file`; the pointer moved on: V1 stays;
    `u`: nothing changes.
  - F2: V1 clicked, Ctrl-c, Ctrl-v (`modified=0 inst=27 ... ui_state=296`), Delete:
    `modified=0 inst=26 sel=0 ; ui_state=0 ... no autosave file`; `u`: the same line.
  - F1: the block `x1` clicked, Edit > `Cut`: `x1 GONE ... modified=1 inst=25 ... autosave file
    3345 bytes ...: 25 devices`; Ctrl-v: `modified=1 inst=26 sel=1 ; ui_state=296 ... autosave
    file 3397 bytes ...: 26 devices` (the block is written while it hangs); xschem ended by
    `kill -9`; the next start: the box `Recover unsaved changes?`, `Yes clicked`: `modified=1
    inst=26 ... block instances on the sheet: 1`.
  - Seen on the way: in the user's form the key Ctrl-x is the way down into the block under
    the pointer, not a cut (`p2_r1.txt`: `Ctrl-x of the block: ... sheet=bandgap.sch level=1
    readonly=1`), while Edit > `Cut` shows `Ctrl+X` beside its label. Older, not this item's;
    so in the user's form the reader's "Ctrl-x with a copy in hand" is the way down (rows M1
    to M3), and the cut door there is the menu's entry (row R5, "the Cut entry").


## The last small pass (the closing read's N1, N2 and the confirm-card sentence)

- **N2, built (the road of `u`):** while the undo list stands below the cut's own step, a
  paste is a copy. `clipboard_cut_note()` notes where the list stood after the cut
  (`xctx->cut_undo_cur`); `clipboard_holds_this_cut()` answers 0 while `cur_undo_ptr` is below
  it; `clear_undo()` and `mem_clear_undo()` set the note to "not known" when a load empties the
  list (the block is then still cut: the mark stays); `merge_file()` asks before the paste
  takes its own step. `U` makes the cut again and the mark holds again. Row W7c of
  `test_paste_in_hand_writes_nothing_2005`, red before (`{13 1 3}`: the copy written while it
  hangs; log `G/p3_xschem.p2_nogui_*.log`), green after (`{13 1 2}`); W7b and W7d hold on both.
  The other two roads the reader lists (a look and back, a deselect) are left as they are, as
  asked, and are in issue 2005's Limits with the reason; one narrow case more is named there
  (a cut, `u`, then another edit: the list stands where it stood after the cut, the mark holds
  again; the paste is then written while it hangs, nothing is lost).
- **N1:** issue 2005's Limits say that the note is the window's own (one level down, another
  tab or window: a copy there; the block is in the clipboard and in the first tab's undo list).
- **The confirm-card sentence:** issue 2005, Open 4 (the stamp's `open=` raised to 4).
- Lines changed in the C code: `clipboard_cut_note()` +1, `clipboard_holds_this_cut()` +3
  (one test, two lines of comment), `clear_undo()` +1 (src/save.c), `mem_clear_undo()` +1
  (src/in_memory_undo.c, a file not touched before), `merge_file()` one line moved up and one
  line of comment (src/paste.c), `Xschem_ctx` +3 (one field with its comment, src/xschem.h).
- Ran after it: `test_paste_in_hand_writes_nothing_2005` and
  `test_in_hand_not_written_at_the_way_down_1956` on both arms, `test_issue_stamp`,
  `test_startup_quiz` (the bank was not touched; its proofs read the changed sources) and
  `tclsh tests/headless/issue_stamp.tcl`: the 2005 suite ALL PASS (67 checks without a display, 70 with), the 1956 suite ALL PASS (53,
  57), `test_issue_stamp` ALL PASS (102), `test_startup_quiz` ALL PASS (459), `ISSUE-STAMP: ok
  (0 problems)`. `git status --short` has one line more than in the list below:
  ` M src/in_memory_undo.c`.

## Gaps I know of

- **The context menu's `Insert text` and the screen grab were driven on the test bench only**
  (the menu answered by a stand-in that picks the entry; the grab with a real pointer on a
  private display), not from the user's start line.
- **A line and a shape begun, then `u`:** not built (issue 2007, Limits and Open 2; F2).
- **A copy left on the sheet by a deselect is declared at the next event of its window**, not
  at the deselect: a Quit picked from the menu with the pointer never crossing the sheet in
  between would ask nothing (issue 2005, Limits). Not driven.
- **`U` with a wire begun and nothing of the run to make again:** left as it was (D2).
- **The wire that snaps to a pin (`W`) and a wire drawn by a press on a pin and a drag:** the
  same `new_wire()`; not driven.
- **Four suites the brief names do not exist in this tree** (`test_placing_1811`,
  `test_placing_1801_1803`, `test_placing_1797_1799`, `test_gesture_1793_1794`: no file of
  those names under `tests/`, no issue file of those numbers): not run.
- `test_shape_draw_gate` times out on the display arm (200 s) on the unrepaired binary too
  (`G/before_gui_test_shape_draw_gate.log`); it is registered for the arm without a display,
  where it passes.
- The rehearsal was run three times as the build moved: `after_*` before the cure of the copy
  left by a deselect, `after2_*` with it, and `after3_*`, every step once more, on the LAST
  build (`chain3.sh`): the `t` and `w` logs of `after3` are the same as those of `after`, line
  for line but for the times.

## Findings

None made by this pass that I know of. Met beside the item, not cured:

### F1 (LOW, older): a paste or a wire asked for on a read-only sheet, on a display
The refusal is the modal box `Read-only view`, once per key; a probe that presses Ctrl-v and
`w` on a read-only sheet waits on it. Not a defect of the product as far as I can tell; named
because a probe of mine hung on it (`G/probes/p_states.tcl`, state s5, now without a display).

### F3 (LOW, older): the wire-edit runner leaves `untitled~.sch` in the folder it is started from
`tests/headless/wireedit/run_wireedit.sh` run from the root of the clone leaves `untitled~.sch`
there (its suites edit an untitled sheet with the autosave on; the file is ignored by git, so
`git status` does not show it). Seen after each of my three runs of it; removed. The full
regression does not run that runner.

### F2 (LOW, older): `u` with a shape begun
An edit, `r`, a click (a rectangle begun), `u`: the rectangle is given up AND the edit before
is taken back by that one press (`G/probes/p_line.tcl`, log `p_line_after.log`: `r and a
click: wires=4 ... ui=2`, then `u: wires=3 ... ui=0`). The road is the shape gate of issue
0269, not touched here. A line begun (Shift-L in the user's form), then `u`: the edit before is taken back and the
line still hangs (`Shift-L and a click: wires=4 ... ui=4`, then `u: wires=3 ... ui=4`); in a
run of three line points `u` takes the last piece back and the line in hand stays where it
was: as a wire did before issue 2007.

## What the driver must decide

- **D1 (after the repair pass): issue 1956's third rule is reversed for a COPY only.** A copy
  that hangs on the pointer is no longer written at the way down and is not on the sheet after
  the way back (the original stands); a block that was cut from this sheet is written and
  comes back put down, as before. The other way: keep every paste in the write that leaves
  the sheet.
- **D2 (LOW): `U` with a wire begun and nothing of its run to make again** is as it was (it
  redoes what could be redone before; the wire stays). The other way: it only gives the wire
  up, the rule issue 1976 gave `U` with a move under way.
- **D3 (LOW): `t`, then `Cancel` in the text dialog, leaves nothing selected** (the selection
  is dropped when `t` is pressed, as Tools > `Insert text` does). The other way: drop it only
  at `OK`.
- **D4 (LOW): a line or a shape begun, then `u`** is not on the new road: a card, or leave.
- **D5 (LOW): the screen grab, `c` waiting for its click and a wire command waiting for its
  first click** were built with their twins (`t`, `m`, a wire begun); the cards name only the
  twins for the last two. Keep, or take back.
- **D6 (LOW): File > Save with a copy in hand** now differs between a sheet with no unsaved edit
  (nothing saved, the copy stays in hand) and one with edits (the copy is saved and left on the
  sheet, as before; issue 0358). Leave, or a card for one rule on both.

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/WIRING.md
 M doc/claude/issues/1956-the-way-down-does-not-write-what-is-in-hand-and-the-refusal-is-said-once.md
 M doc/claude/issues/1976-a-click-that-moves-nothing-leaves-nothing-behind.md
 M doc/claude/issues/1977-a-thing-in-hand-that-is-given-up-leaves-no-undo-step.md
 M src/actions.c
 M src/callback.c
 M src/draw.c
 M src/move.c
 M src/paste.c
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M tests/headless/test_given_up_leaves_no_step_1977.tcl
 M tests/headless/test_in_hand_not_written_at_the_way_down_1956.tcl
 M tests/headless/test_paste_modify_flag_0244.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2005-a-copy-in-hand-is-in-no-autosave-file-until-it-is-put-down.md
?? doc/claude/issues/2006-t-places-the-text-alone.md
?? doc/claude/issues/2007-u-with-a-wire-begun-gives-it-up-or-steps-the-run-back.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R9-G-fix.md
?? tests/headless/in_hand_keys_2005.tcl
?? tests/headless/test_paste_in_hand_writes_nothing_2005.tcl
?? tests/headless/test_text_placed_alone_2006.tcl
?? tests/headless/test_u_steps_a_wire_run_2007.tcl
```

`doc/claude/left_1915_batch/CREW_BRIEF.md` was in the copy when it was handed to me; it is not mine.
Nothing else is left in the copy: the binaries kept for the red runs (`src/xschem.before`,
`src/xschem.mid`) and an `untitled~.sch` that the wire-edit runner leaves in the folder it is
started from (F3) are removed.

## The join with item H

Item H (issue 2008) keeps the undo list of a sheet across a look into a block. The two items
were driven together in a copy with both merged (`/home/analog/g9jgh`), on the bench of issue
1956's fixture (V1, RD, R1, the block x1), with keys and clicks generated, both undo kinds, the
form `Descend into ...` (`hi_descend_current`) and the key of the way down, with and without a
display, and beside it on the code before the round and on each item's own build. After every
step the devices with their places, the `*`, the autosave file, the clipboard and the walk of
`u` and `U` to their ends were read. Probes and logs: `/home/analog/gbs15/R9/J_GH/` (`lib.tcl`,
`p1.tcl` to `p4.tcl`; `p<n>_<build>_<arm>.log`, where `gopw` is the code before the round, `g9g`
and `g9h` one item alone, `after` the two merged before the change below, `after2` with it).

**What the product does.**

- **A cut block in hand at the form's way down** (x1 clicked, Edit > `Cut`, Ctrl-v, the form,
  Ctrl-e; the same for three devices, and with an edit before): the block is on the bench, put
  down at the place it was cut from (a paste left by the form's deselect stands where Ctrl-v
  put it; the pointer's move is in the sheet only after a click), nothing in hand, the `*`, the
  autosave file with it. Then `u` takes the block off (the paste's step; the file follows),
  `u` brings it back (the cut undone), a third `u` changes nothing; `U` takes it off (the cut
  made again), `U` puts it back, a third `U` changes nothing. So the builder's line holds for
  the two `u`, the reader's for the two `U`, and "where it hung" is its old place. The sheet as
  it was before the cut and the sheet after the way back hold the same devices at the same
  places, and from every point of the walk each is at most two keys away; the block is in
  the file whenever it is on the sheet. With an edit before the cut a third `u` takes the
  edit back and `U` walks all three forward.
- **The same with a device clicked and Ctrl-c below** (the clipboard holds that device): the
  block is on the bench after the way back and the walk is the same.
- **The key of the way down or `xschem descend` typed with the cut block in hand** (no deselect
  before the way down; in the user's profile that is Ctrl-x, `e` shows the form): the block is
  on the bench after the way back, at its old place, and the list is empty (`u` changes
  nothing): something was in hand at the way down (issue 2008, Open 1).
- **A COPY in hand at the way down** (V1 deleted, a wire drawn, x1 clicked, Ctrl-c, Ctrl-v, the
  form or the key, Ctrl-e): the copy is given up, in no file; V1 is still deleted and the wire
  is there; `u` and `U` change nothing. That is item H's rule, and the same as before the round
  and as item G alone; item H alone put the copy down and kept the list (`u` walked the copy,
  the wire, V1). What a designer misses: the two edits made before the copy can no longer be
  taken back with `u`. Issue 2008 named the paste only for the typed verb; its Open 1 and issue
  2005's Limits now say it for the copy by every way down.
- **Something else in hand at the form's way down, an edit (V1 deleted) on the list:** a move
  begun with `m`: the device is back at its place after the way back, the list empty (the same
  on item H's own build; issue 2008's Limits sentence about the form's road is about a move
  begun by command). A wire begun (`w`, a click): given up, and the list IS kept (`u` brings V1
  back). A symbol or a text in hand: not on the sheet after the way back, the list empty.
- **An edit, a cut, Ctrl-v, a click that puts the block down at another place, a look, back:**
  `u` walks the paste, the cut, the edit; `U` walks them forward to the block at its new place.
- **An edit below taken back with `u` there:** the bench's list is empty after the way up
  (item H's rule). **`xschem backup write` with the cut block in hand:** the file holds it;
  Escape then takes it off and `u` brings it back.
- **ASE-L's trip** (`ase::with_design_current`, as the suite of issue 1957 drives it; no
  session window, no run): from inside the block after the form's way down with the cut block:
  the netlist holds the block, the window is home again, and after Ctrl-e the bench's list
  walks the paste, the cut and the edit. With a device cut and in hand BELOW: the device is on
  the sheet below after the trip, put down, with the `*`; both lists are empty after the way up.
- **Two tabs:** RD cut in the first tab, a look and back there, Ctrl-v in a second tab on
  another sheet: a copy there (nothing declared; `xschem backup write` leaves it out); `u` in
  the first tab brings RD back, a second `u` the edit before it.
- **A kill by PID one level down** (V1 deleted, x1 cut, Ctrl-v, the form or the key; `kill -9`
  of the probe's own xschem; a fresh start on the bench with the saved file older than the
  session; `Yes` at `Recover unsaved changes?`): the bench comes up with the block at its
  place, without V1, with the `*`. Both undo kinds, both doors.

Disk and memory read the same line for line; so do the two arms, where a step exists on both.
The sheets after every step of cases 4 to 6 are the same as before the round: only the walks
differ.

**Found and changed (one seam, LOW).** Issue 2005's last pass made a paste a copy while `u` has
taken the cut back (row W7c), with the place of the cut's step noted in `xctx->cut_undo_cur`
and set to "not known" by a load, because a load emptied the list. With issue 2008 the list
comes back after a look, so `u` could take the cut back there, and the Ctrl-v after it was
still "the cut": declared and written while it hung (`{13 1 3}`: three resistors in the
autosave file with one of them on the pointer; the first card's sentence not met in that
place). Nothing was lost by it. Now the place rides with the list: `undo_park_level()` notes
it and `undo_park_back()` gives it back (src/save.c, one line and five with the comment;
`Undo_park` one field, src/xschem.h). Nothing else of either item was changed;
`in_hand_begin()` is as item G left it.

**Rows:** group J of `tests/headless/test_paste_in_hand_writes_nothing_2005.tcl`, J1 to J15,
once per undo kind (30 checks; the suite reads 97 without a display and 100 with). Seen red:
J13 of both kinds on the merged build before the change, on both arms (`{13 1 3}`; binary kept
as `/home/analog/gbs15/R9/J_GH/xschem.unrepaired`, logs `unrepaired_*.log`). The rows that
hold the meeting place were never red on the merged build; on item G's own build J4, J7, J8,
J12, J13 are red (no list after a look), on item H's own build J9, J10, J11, J13 (the copy
written and put down) (`g9g_*.log`, `g9h_*.log`).

**Not driven:** `Netlist and Run` from a session window with a stand-in simulator (only the
trip it makes); the user's start line with a copy of their settings (the bench of the
fixture only); the key `e` without a display (it needs one). No simulation was started; the
linked simulator was not run.

**New, beside the join (not cured):** ASE-L's trip made ON the bench while a cut block hangs
there gives the paste up first: the block is off the sheet, the netlist is made without it,
and `u` brings it back (`p2.tcl`, case 6c). The same before the round and on both items alone.

**For the user:** a copy on the pointer at the way down costs the undo list of the sheet
(issue 2008, Open 1; the other way: take the paste's own step back and keep the rest).

**What ran in the merged copy after the change** (both arms, serial; one line per suite and
arm in `/home/analog/gbs15/R9/J_GH/merged.txt`): `test_paste_in_hand_writes_nothing_2005`,
`test_text_placed_alone_2006`, `test_u_steps_a_wire_run_2007`,
`test_undo_kept_across_a_look_2008`, `test_in_hand_not_written_at_the_way_down_1956`,
`test_given_up_leaves_no_step_1977`, `test_paste_modify_flag_0244`,
`test_level_file_of_another_session_1999`, `test_quit_asks_again_1998`,
`test_last_tab_close_empties_undo_2002`, `test_walk_keeps_unsaved_edit_1936`,
`test_issue_stamp`, `test_startup_quiz`, `test_home_isolation`, `test_no_untitled_litter`:
every line PASS on both arms, none red, none timed out. Beside them, without a display:
`test_registered_banner_1626` and `test_ase_saved_results_1705`, PASS. The four probes were
run again on the changed build: the same line for line as on the build before the change but
for the seam (`p4.tcl`, case A: three resistors in the file, now two). The build after the
change gives no warning on a line of this round (the six it prints are on lines older than
the round). The quiz bank was not touched (topic `Undo` is full).
