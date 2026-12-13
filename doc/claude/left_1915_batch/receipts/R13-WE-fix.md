# R13-WE: a click or a drag on the end of a wire leaves THAT wire selected (issue 2237)

Builder's receipt, item WE of the twelfth round. Copy `/home/analog/g13we` (base `1b18b27f0`),
the code before in `/home/analog/g13web` (read only). Nothing is committed.

**How to read it.** The item was built in three passes on 12 December 2026: the first cut
(folder `/home/analog/gbs15/R13/WE/`), the repair pass (`/home/analog/gbs15/R13/WEp/`) and the
last pass (`/home/analog/gbs15/R13/WEp2/`). Everything from here to `## The repair pass`
says what the item IS now, after all three. A table of runs carries the day's hour in its
heading: its figures are of the suite and the binary of that hour, and the figures of the
item as it lands are in `## The last pass`. The two sections at the end are the passes' own
records (what each measured and ran).

The first cut's clock (`date`, MST): begun 12:44:49;
the hold file stood from 13:03 to 13:59:39 (the guard's own line: `ok_to_run: waited 2160 s`,
counted from 13:23:39, when my one chain went to sleep at it), about 56 minutes in which I
started nothing and wrote code, rows and these papers; the last run ended 14:17:03. Of the 120
minutes, about 18 were used before the hold and about 18 after it.

**C functions changed** (for the merge of the two files):

| name | file | what changed |
|---|---|---|
| `wire_after_end_edit()` | `src/callback.c` | NEW, static, above `end_shape_point_edit()`: the wire whose end was grabbed, found again after the END, or -1 |
| `shape_point_end_or_give_up()` | `src/callback.c` | NEW, static, above `end_shape_point_edit()`: the release of a grabbed point of a line, a rectangle, a polygon or an arc: with nothing moved and the grab not turned or flipped it gives the move up (`move_objects(ABORT)` while `STARTMOVE` is set) and answers 1; else `move_objects(END)` and 0 |
| `end_shape_point_edit()` | `src/callback.c` | the WIRE arm: with nothing moved and the grab not turned or flipped it gives the move up and runs no END; else it reads the wire's id, the released point and the end that stays BEFORE `move_objects(END)` and finds the wire after it with `wire_after_end_edit()`; then every other wire's end mark is taken off, the wire found is marked with `select_wire(n, SELECTED, 3, 1)`, `rebuild_selected_array()`, and `draw()` (a mark was taken off) or `draw_selection()`. The RECTANGLE and the LINE arm read the object's id before the END and find it after with `gfx_index_from_id()`, and mark nothing when it is gone. The POLYGON, RECTANGLE, LINE and ARC arms end through `shape_point_end_or_give_up()`; their marks are as before. `set_modify(save)` is not called when no END ran |
| `pop_undo_keep_selection()` | `src/select.c` | reads the four id counters before `xctx->pop_undo()`; the fall-back by place takes an object only when its id is above the counter of its kind (minted by this restore) |

No Tcl proc of the product changed. No Tcl variable is newly read by C. A neighbour's
change of the undo must keep the four id counters read before the pop.

**Other files**: `tests/headless/test_wire_end_click_selects_its_wire_2237.tcl` (new),
`tests/run_regression.tcl` (the suite in both lists, before `headless/test_no_untitled_litter`),
`doc/claude/issues/2237-a-click-or-a-drag-on-the-end-of-a-wire-leaves-that-wire-selected.md`
(new), `doc/claude/WIRING.md` (section 7's entry 20; a parenthesis in section 3),
`doc/claude/TEST_LESSONS.md` (entries at the end of section 1),
`doc/claude/specs/action_logging.md` (one sentence), this receipt.

## What is built

### The cause, as proved

`end_shape_point_edit()` (the release of a grabbed end or point; its one caller is
`handle_button_release()`) read `n = xctx->sel_array[0].n`, called `move_objects(END,0,0,0)`
and then wrote `xctx->wire[n].sel = SELECTED`.

The END does not keep the wire's number. `place_moved_wire()` (move.c) lays a wire whose one
end moved by the manhattan rule: an end that stays on the wire's own line, a click with no
motion included, turns the OLD record `wire[n]` into a leg of no length and stores the wire
itself as a NEW record at the end of the list (a fresh id, the old record's `prop_ptr`).
`check_collapsing_objects()` then removes the old record, and every wire behind it moves one
number down. So `wire[n]` after the END is the NEXT wire of the list. The last wire was right
by accident (the new record takes the number the old one left).

Measured on the code as received, with and without a display
(`/home/analog/gbs15/R13/WE/probe/p1.tcl`, logs `logs/p1_gui.txt`, `logs/p1_nogui.txt`): after
a click on either end of the first or of a middle wire the clicked wire stands LAST in the
list, `xschem selection` names the old number, and the Delete key after that readout deletes
the wire that now has that number.

**A second fault on the same road, found by the suite's own rows** (G2, G3 of the first cut,
on the display with the log): `check_collapsing_objects()` makes the list of selected objects
anew when it removed anything. At that moment the old record is gone and the new one carries
no mark, so `rebuild_selected_array()` finds nothing and takes `SELECTION` down in
`ui_state`. The mark written after that set only `need_reb_sel_arr`. So right after the
gesture nothing was drawn selected and the Delete key, whose handler asks `ui_state &
SELECTION` and makes no list, did NOTHING and wrote no line in the session log; the mark came
alive at the next command that calls `rebuild_selected_array()` (`xschem selection` is one),
and the Delete key after THAT deleted the other wire. The reader's cases and my first probes
read `xschem selection` between the gesture and the key, which is why they saw the key act.

### The cure

The object is found by what it IS after the END, not by its old number.

**A wire** (`wire_after_end_edit()`). Before the END the arm reads the wire's id, the point
the grabbed end is released on (the end's place plus `xctx->deltax`, `xctx->deltay`) and the
end that stays. After the END, in this order:

1. the record with that id, if it is still there and holds the released point (a drag off the
   wire's line: the old record is the piece at the released end, as before the cure);
2. a wire that holds the released point and still carries the mark of a grabbed end
   (`SELECTED1` or `SELECTED2`): where a trim broke the piece, `trim_wires()` hands the mark
   to the half that keeps the end;
3. the wire that runs exactly from the released point to the end that stayed (the wire stored
   anew: the click, the longer and the shorter wire, the drag onto a pin, onto a wire across);
4. a wire that holds the released point and has an end on the line from it toward the end that
   stayed, on that side (the wire it was merged into);
5. nothing (the wire dragged to no length).

When the grab was turned or flipped before the release, the released point is not the end
plus the delta and only step 1 without the point is used (rows D15 to D18: nothing or a
piece of the touched wire is selected, never another wire).

After the finder every OTHER wire's end mark (`SELECTED1`, `SELECTED2`) is taken off: where
the END split the new piece at a pin, both halves had been handed the mark of the grabbed
end (rows D13, D14, P3).

The wire found is marked with `select_wire(n, SELECTED, 3, 1)` (whole; no status line, no
drawing of its own), the list is made anew at once with `rebuild_selected_array()`, which
brings `SELECTION` back up in `ui_state`, and the selection is drawn with
`draw_selection(xctx->gc[SELLAYER], 0)` when there is a display: the same three steps as
`drag_sel_restore_now()` (select.c) after a move.

**A line, a rectangle.** The arm reads the object's id before the END and finds it after with
`gfx_index_from_id()`; when `check_collapsing_objects()` removed it (no length, no width or
height) nothing is marked. Where the object is still there this is the same object and the
same mark as before the cure; after an END no list is made and nothing more is drawn there
(the object keeps its mark through the END, so `SELECTION` never went down).

**A polygon, an arc**: marked as before. Nothing in the END renumbers them.

**A click that moves nothing is no edit** (the wire's end; the end of a line, also with the
line selected first; a corner or a side of a rectangle; a point of a polygon; the end of an
arc). With `xctx->deltax` and `xctx->deltay` zero and the grab not turned or flipped the
release gives the move up as Escape does (`move_objects(ABORT)` while `STARTMOVE` is set)
and runs no END: no undo step (the step was never the press's: the END pushed it), the
object keeps its record, its place in its list and its id, and nothing declares the sheet
changed. The object is marked by the number read at the press; for the wire the list of
selected objects is made anew and the selection drawn, a shape needs neither (it was marked
and drawn at the press). What is selected and shown after such a click is what it was (for
a shape: measured on the code before, the same pixel counts against the picture before the
click and against a fresh redraw).
After an Escape with the button held the move is given up already and the release only
marks. A grab that was turned or flipped goes through the END whatever it moved, and a move
begun with `m` and put down where it was taken still makes its empty step (the issue file's
Limits).

**After `u`** the selection is restored by ids; the fall-back by place in
`pop_undo_keep_selection()` takes only an object whose id the restore itself minted (above
the id counter read before the pop). So after `u` of a drag along the wire nothing is
selected (the record the drag stored is gone), where before the wire standing at its place
was, and the Delete key took it. One case names another wire and is a limit: after `u` of a
drag that JOINED two wires the other wire is selected, by its id, and the Delete key right
after deletes it (row D19; the issue file's Limits).

### What each case selects, before and after

The bench of the suite: eight wires in this order of the list, `A0 -900 600 -700 600`,
`A1 -900 620 -700 620`, `A2 -900 640 -700 640`, `Q -600 640 -500 640`, `V -400 500 -400 800`
(upright), `A3 -900 660 -700 660`, `A4 -900 680 -700 680`, `A5 -900 700 -700 700`; three lines,
rectangles, polygons and arcs; a resistor. "Before" is the binary of `/home/analog/g13web`
on the same rows (display with the log, `logs/s7_before_gui.txt`; without a display,
`logs/s7_before_nogui.txt`), "now" the cure (`logs/s7_after_gui.txt`, `logs/s7_after_nogui.txt`).
Before, the Delete key right after the gesture did nothing in every case where the wire was
stored anew; the third column is what the mark named once a readout of `xschem selection`
had made the list anew, and what the key deleted after that.

| the gesture (rows) | before: the Delete key right after | before: named by `xschem selection`, deleted by the key after it | now: selected, and deleted by the key right after |
|---|---|---|---|
| click on either end of A0 (C1, C2; stock S1; R1 or two wires selected before, T4, T5; the pointer moved after, M1, M2) | nothing | A1 | A0 |
| click on either end of A2 (C3, C4; crosshair X1; the two-step T1; the two-step with fluid editing off T2) | nothing | Q | A2 |
| click on either end of A5, the last (C5, C6) | nothing | A5 (right) | A5 |
| click on either end of V, upright (C7, C8) | nothing | A3 | V |
| left end of A0 dragged 40 longer (D1; crosshair X2) | nothing | A1 | `-940 600 -700 600` |
| right end of A2 dragged 40 longer (D2; two-step T3; stock S2) | nothing | Q | `-900 640 -660 640` |
| left end of A5 dragged 40 longer (D3) | nothing | `-940 700 -700 700` (right) | the same |
| lower end of V dragged 40 longer (D11) | nothing | A3 | `-400 500 -400 840` |
| right end of A1 dragged 60 shorter (D4) | nothing | A2 | `-900 620 -760 620` |
| right end of A3 dragged off its line to `-680 680` (D5) | the piece `-680 660 -680 680` deleted | that piece (right) | **the same, not moved** |
| right end of A1 dragged 40 out and back (D6) | nothing | A2 | A1 |
| right end of A2 dragged onto Q's end, wires trimmed (D7) | nothing | V | the one wire `-900 640 -500 640` |
| the same with the stock settings, the two stay two (S3) | nothing | Q | `-900 640 -600 640` |
| A2 selected by a click on its middle, its right end dragged 20 longer under a wire added over that end, stock settings (S4, display) | nothing | Q | `-900 640 -680 640`, not the wire lying over it |
| right end of Q dragged onto the middle of V, which is broken there (D8) | nothing | `-400 640 -400 800`, a piece of V | `-600 640 -400 640`, the dragged wire |
| right end of A4 dragged onto the pin of R1 (D9) | nothing | A5 | `-900 680 -600 680` |
| right end of A1 dragged onto its own left end, the wire goes (D10) | nothing more | A2, and it is deleted | nothing selected, nothing more deleted |
| right end of A2 dragged off its line to `-600 600`, the new upright piece broken by the end of a wire added for the row (D12) | (staged with the readout only) | TWO: the piece `-600 600 -600 620` by its end, the other half `-600 620 -600 640` whole; the key deletes the other half | the piece `-600 600 -600 620` alone, the one that holds the released end |
| one level down, the first of three wires drawn there (H1) | nothing | the wire after the next | the clicked wire |
| a second tab (W1, display) | nothing | the wire after | the clicked wire |
| as typed: three wires drawn with `w`, the click, the key; the drag, the key (K1) | nothing | (not staged) | the first of the three |
| a read-only sheet (R1, R2) | nothing moves, the clicked wire is selected, the key is refused | | the same |
| fluid editing off, nothing selected (N1) | a wire is begun, nothing selected | | the same |

**The window** (row P1, display): before, the window after the click and a fresh redraw of
it differed in 150 pixels, and that redraw differed in 300 pixels from the picture of A0
selected (it showed another wire); now both are 0. Row P2 (the drag off the line) is 0 before
and now.

**`u`** after a drag gives the sheet as saved, before and now; after a click there is nothing
of the click to take back, and `u` takes back the edit before it (before: the click cost one
`u` that showed nothing). Each wire row stages `u` twice: once with the Delete key right
after it and nothing between (what is left tells what the key took), once with the readout
of what is selected. Rows U1 (an edit, the click, `u`: the edit is taken back), U2 (an edit,
the drag, `u`, `u`), U3 and U4 (the click and the press given up with Escape change neither
the list, the ids nor the undo position), U5 (the redo), Y1 to Y24 (what is selected after
`u` and after the redo, three settings, both undo kinds).

### The family

Three objects of each shape on layer 4, the worked one FIRST in its list:

| shape | click on its point | its point dragged | dragged until the object goes |
|---|---|---|---|
| LINE, an end | the selection right before (L1); the click made an empty undo step, none now (L11, the two-step L12; V6, V7) | right before (L2) | **wrong before (L3)**: the line of no length is removed, `l1` was named and the key after the readout deleted it; now nothing is selected. The same cause, cured |
| RECTANGLE, a corner or a side | the selection right before (L4); an empty step before, none now (corner L13, V8; side L14, V9) | right before (L5) | **wrong before (L6)**: no width left, `b1` was named and deleted; now nothing. The same cause, cured |
| POLYGON, a point | the selection right before (L7); an empty step before, none now (L15, V10) | right before (L8) | no pass removes a polygon |
| ARC, an end | the selection right before (L9); an empty step before, none now (L16, V11) | right before (L10) | no pass removes an arc |

For these four the Delete key right after the gesture worked before too: the object keeps
its mark through the END, so `SELECTION` never went down. Row P4 (a display) holds that each
is drawn selected after the click, which runs no END now.

### Every caller of `move_objects(END`

Read in the copy (`/usr/bin/grep -n 'move_objects *([^)]*END' src/*.c`), each by its function:

| caller | an index read before the END and used after? | verdict |
|---|---|---|
| `end_shape_point_edit()`, WIRE arm | yes, `sel_array[0].n` | **wrong (measured)**, cured; with nothing moved the arm runs no END now |
| `end_shape_point_edit()`, LINE arm (through `shape_point_end_or_give_up()`) | yes | right while the line stays; **wrong (measured)** when the line is dragged to no length, cured; no END with nothing moved |
| `end_shape_point_edit()`, RECTANGLE arm (the same) | yes | right while the rectangle stays; **wrong (measured)** when dragged to no width, cured; no END with nothing moved |
| `end_shape_point_edit()`, POLYGON arm (the same) | yes | right (measured): no pass of the END removes or renumbers a polygon; no END with nothing moved |
| `end_shape_point_edit()`, ARC arm (the same) | yes | right (measured): the same for an arc |
| `end_move_copy_logged()` (callback.c), the release of a move or a copy | no: `drag_sel_restore_now()` restores the selection by ids | right (read; the suites of the move are its measure) |
| `run_core()` (scheduler.c), the six rotate and flip arms | no: START, the turn, END, return | right (read) |
| the `move_objects` branch of `scheduler()`: `xschem move_objects end [dx dy]` and `xschem move_objects dx dy ...` | no | right (read) |
| the `paste` branch of `scheduler()` | no | right (read) |

`copy_objects(END)` has two callers (`end_move_copy_logged()`, the `copy_objects` branch of
`scheduler()`); neither uses an index after it.

### Session and replay

Rows G of the suite (they need the session log: `--logdir`, the display lane of the full
regression). `session_replay`, as in `test_log_ends_as_session_2241.tcl`: the steps in the
user's form, the state at their end, then the lines the log gained given to the bench as
saved through `replay_action_log`, and the state at its end.

| row | steps | before | now |
|---|---|---|---|
| G1 | click on the left end of A0 | one line `xschem select_at ...`; the session's selection A1, the replay's A0: not alike | alike, A0 |
| G2 | click on the right end of A2, the Delete key | ONE line: the key did nothing and wrote none; nothing deleted | two lines, `xschem select_at ...` and `xschem delete`; both delete A2 |
| G3 | click on A2's middle, click on its left end, the Delete key | the session deleted nothing, the replay A2 | both delete A2 |
| G4 | the left end of A0 dragged | (the session's selection was A1) | PINNED: the drag's line is the comment `# edit shape control point (drag; not replayable: needs object referent, issue 0005)`, so the replay moves no end; the session's selection is the dragged wire |

The click's line holds the pointer's own place where no crosshair stands for it (for example
`xschem select_at -900.5435312 599.813364`); the rows match `xschem select_at *`. That is the
log item's ground, not this one's.

Rows V are the same in TWO processes: the session here, the lines its log gained given again
in a fresh xschem on the bench as saved, the two ends compared as one value, the order of
the wire list included. V1 to V5: an edit, the click on a wire's end, `u`; the click alone;
the click and a property written in the form of `q`; the click and the Delete key; the press
given up with Escape, the release, `u`. V6 to V11: an edit, a click with nothing moved on a
point of a line (also the two-step), a rectangle (corner, side), a polygon, an arc, `u`. All
end alike now. A drag's line is still a comment (G4), and a property written by a wire's
number after a DRAG lands on another wire in the replay (the issue file's Limits).

## Runs of the first cut, 13 to 14 o'clock (each start behind the guard, one process tree at a time)

The suite and the binary as they stood at the end of the first cut; the figures of the item
as it lands are in `## The last pass`. (`logs/f2_*`, `logs/s7_*`, the regression's
own start line through `/home/analog/gbs15/R13/own/x2gate/t1like.sh`):

| arm | verdict | skip lines |
|---|---|---|
| `run_suites.sh --nogui` | `PASS ... RESULT: ALL PASS (54 checks)` | 4: P1 and P2 (pixels), S4 (see F6), W1 (a second tab has no view), G1 to G4 (log off) |
| `run_suites.sh` (the display, log off) | `PASS ... RESULT: ALL PASS (58 checks)` | 1: G1 to G4 |
| `run_suites.sh --logdir` | `PASS ... RESULT: ALL PASS (62 checks)` | none |
| `t1like.sh d` | `exit=0 banner_complete=1 banner_died=0 case_failed=0 skiplines=0`, `OVERALL: ok (62 checks)`, `RESULT: ALL PASS (62 checks)` | none |
| `t1like.sh h` | `exit=0 banner_complete=1 banner_died=0 case_failed=0 skiplines=4`, `OVERALL: ok (54 checks)`, `RESULT: ALL PASS (54 checks)` | the four above |
| the code before, without a display | `RESULT: 35 FAILED (19 passed)` | the four above |
| the code before, display with the log | `RESULT: 42 FAILED (20 passed)` | none |

No `*~.sch` and no `untitled*` in the copy after them (`git status --porcelain | /usr/bin/grep
-c '~'` is 0; `find . -name '*~.sch'` finds none in the copy and none in `/home/analog/g13web`,
as at the start).

**Each step of the finder is needed by one row and by no other** (`/home/analog/gbs15/R13/WE/mut.sh`,
`logs/mut_run.txt`): with one step switched off in the copy's `callback.c`, built, and the
suite run on the display with the log:

| step switched off | red rows | verdict |
|---|---|---|
| 2, the piece that carries the grabbed end's mark | D12 | `RESULT: 1 FAILED (61 passed)` |
| 3, the wire from the released point to the end that stayed | S4 | `RESULT: 1 FAILED (61 passed)` |
| 4, a wire through the released point toward that end | D7 | `RESULT: 1 FAILED (61 passed)` |

After it the cure's file was put back and built: `cmp` finds `src/callback.c` the same file,
and `src/callback.o` has the md5 it had before the three runs (`4db05f8b...`), which is the
object the neighbours below ran on. The suite was run again after it, and once more after
its last edit, a line of its header comment (the table above is that last run).

**The neighbours and the fences**, each suite and each arm one start behind the guard
(`/home/analog/gbs15/R13/WE/run3.sh`, `logs/run3_n1.txt`, one log per run `logs/n1_<arm>_<suite>.txt`).
They ran on the cure's binary before the three switched-off builds; the source and the
object of `callback.c` are the same after them (above), and I did not run the 21 again.

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_wire_vertex_grab` | SKIP: needs a display, ran nothing | PASS: ALL PASS (10 checks) | PASS: ALL PASS (10 checks) |
| `test_cadence_drag` | SKIP: needs a display, ran nothing | PASS: ALL PASS (19 checks) | PASS: ALL PASS (19 checks) |
| `test_select_at` | SKIP: needs a display, ran nothing | PASS: ALL PASS (15 checks) | PASS: ALL PASS (15 checks) |
| `test_gesture_end_log` | SKIP: needs a display, ran nothing | PASS: ALL PASS (32 checks) | PASS: ALL PASS (32 checks) |
| `test_shape_draw_gate` | PASS: ALL PASS (422 checks); 1 skip line | PASS: ALL PASS (423 checks) | PASS: ALL PASS (423 checks) |
| `test_log_ends_as_session_2241` | PASS: ALL PASS (10 checks); 1 skip line | PASS: ALL PASS (10 checks); 1 skip line | PASS: ALL PASS (73 checks) |
| `test_log_pickup_and_clicks_2225` | PASS: ALL PASS (5 checks); 1 skip line | PASS: ALL PASS (5 checks); 1 skip line | PASS: ALL PASS (48 checks) |
| `test_select_log_1620` | PASS: ALL PASS (31 checks) | PASS: ALL PASS (34 checks) | PASS: ALL PASS (34 checks) |
| `test_selflog_grep_guard` | PASS: ALL PASS (392 checks) | PASS: ALL PASS (392 checks) | PASS: ALL PASS (396 checks) |
| `test_fluid_editing` | SKIP: needs a display, ran nothing | PASS: ALL PASS (28 checks) | PASS: ALL PASS (28 checks) |
| `test_action_pos_2162` | PASS: ALL PASS (86 checks); 8 skip lines | PASS: ALL PASS (97 checks); 3 skip lines | PASS: ALL PASS (99 checks); 1 skip line |
| `test_wire_drag_junction_1740` | PASS: ALL PASS (50 checks); 1 skip line | PASS: ALL PASS (59 checks) | PASS: ALL PASS (59 checks) |
| `test_dblclick_connected_grow` | PASS: ALL PASS (144 checks); 2 skip lines | PASS: ALL PASS (189 checks); 1 skip line | PASS: ALL PASS (193 checks) |
| `test_move_floating_pin_1819` | PASS: ALL PASS; 1 skip line | PASS: ALL PASS | PASS: ALL PASS |
| `test_move_rail_tail_1825` | PASS: ALL PASS; 1 skip line | PASS: ALL PASS | PASS: ALL PASS |
| `test_fluid_rotate_second_drag_0132` | PASS: ALL PASS (11 ok, 0 fail) | PASS: ALL PASS (11 ok, 0 fail) | PASS: ALL PASS (11 ok, 0 fail) |
| `test_no_untitled_litter` | PASS: ALL PASS (28 checks); 2 skip lines | PASS: ALL PASS (29 checks); 1 skip line | PASS: ALL PASS (29 checks); 1 skip line |
| `test_startup_quiz` | FAIL: 1 FAILED (734 passed) | FAIL: 1 FAILED (819 passed) | FAIL: 1 FAILED (819 passed) |
| `test_issue_stamp` | PASS: ALL PASS (102 checks) | PASS: ALL PASS (102 checks) | PASS: ALL PASS (102 checks) |
| `test_home_isolation` | PASS: ALL PASS (123 checks) | PASS: ALL PASS (123 checks) | PASS: ALL PASS (123 checks) |
| `test_registered_banner_1626` | PASS: ALL PASS (10 checks) | PASS: ALL PASS (10 checks) | PASS: ALL PASS (10 checks) |

- Named by the brief: the first ten, `test_no_untitled_litter`, `test_startup_quiz`. Found by
  `/usr/bin/grep -l 'end_shape_point_edit\|grab_free_wire_vertex\|shape_point_selected'` over
  `tests/`: `test_fluid_editing`, `test_gesture_end_log` (and the new suite). The fluid suites
  that grab a wire's end, by grep for the free end and the vertex grab: `test_action_pos_2162`,
  `test_wire_drag_junction_1740`, `test_dblclick_connected_grow`, `test_move_floating_pin_1819`,
  `test_move_rail_tail_1825`, `test_fluid_rotate_second_drag_0132`. The fences:
  `test_issue_stamp`, `test_home_isolation`, `test_registered_banner_1626`.
  `test_fluid_capture_1817` was not run: no Tcl variable is newly read by C.
- **The one red is `test_startup_quiz`, row A8, on all three arms, and it is as received**:
  `FAIL: A8 no one topic has more than 6 questions (most: 7)`. The row counts the bank's
  topics and nothing else; `src/startup_quiz_bank.tcl` and the suite are byte for byte those of
  `/home/analog/g13web` (`cmp`), and the same run with `XSCHEM=/home/analog/g13web/src/xschem`
  gives the same row and the same figure (`logs/n1_before_nogui_test_startup_quiz.txt`:
  `1 FAILED (734 passed)`). Finding F5.
- The skip lines of the neighbours are theirs (rows that need a display or the log); I read
  none as a pass. Four suites ran nothing without a display (`SKIP` in the table).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13we`: `terminators: 2 (want 2)`,
  `hcases: 523 entries ... dups=0`, `dcases: 503 entries ... dups=0`, `quiz: complete=1`,
  `stray entries outside the lists: 0`.
- Not run, by the rules: `test_t1_display_arm`, the whole regression.
- The build: `make -C src`, serial, rc 0, no warning line (`logs/make_s4.txt` and the later ones).

## How each red of the first cut's rows was seen

Every red is a run of the suite with `XSCHEM=/home/analog/g13web/src/xschem` (the launcher
`tests/headless/gated_xschem.sh` takes the binary from it; the suite and its helpers are the
copy's), each start behind the guard (`/home/analog/gbs15/R13/WE/run1.sh`).

- Without a display, log off (`logs/s7_before_nogui.txt`): `RESULT: 35 FAILED (19 passed)`.
  Red: C1 to C8, D1 to D4, D6 to D12, M1, M2, K1, T1 to T5, S1 to S3, X1, X2, H1, L3, L6.
  Green there: F1, F2, D5, U1, U2, R1, R2, L1, L2, L4, L5, L7 to L10, N1, N2, E1, E2.
- Display with the log (`logs/s7_before_gui.txt`): `RESULT: 42 FAILED (20 passed)`. Red: the
  same and P1, S4, W1, G1 to G4. Green there besides: P2.
- Which element of a row is red, row by row: `tclsh /home/analog/gbs15/R13/WE/probe/diffrows.tcl
  <log>` prints the differing elements with the wires by their names.

Rows green before by design: the controls (F1, F2, N2), the cases the older code had right and
the cure must not move (D5, L1, L2, L4, L5, L7 to L10, R1, R2, N1, P2, U2), row U1 as it was
then (it pinned the `u` a click cost; the repair pass turned it), and the fixture's two
closing rows (E1, E2). The red-before figures of the rows the two later passes added are in
their sections.

The first sight of the fault, before any suite: `probe/p1.tcl` on the copy as received
(`logs/p1_gui.txt`, `logs/p1_nogui.txt`) and `probe/p2.tcl` on the code before
(`logs/p2_before.txt`; that run stood at the box of the Delete key on a read-only sheet and
was stopped, see "About my own runs").

## The look card (the user's form, as typed)

Suites green, please look. Rehearsed without a screen by row K1 (the same keys and clicks, in
the user's form, on the display arm and without a display), and typed from its first line
in the user's start line with a copy of the user's settings, at 1366x768 and 1920x1080 (the
rehearsals are named in the passes' sections; the last one in `## The last pass`).

1. Start xschem as you do. Click once on an empty place of the sheet (as the session begins
   the Library Manager holds the keyboard, and a `w` typed then starts no wire). There draw
   three wires one under the other, left to right, each with both ends free: `w`, click
   where it begins, click where it ends, Escape until no wire follows the pointer; three
   times.
2. Click once on the free LEFT end of the FIRST of the three (press and release, no motion).
   Look: the first wire shows selected. (Before: nothing showed selected.)
3. Press Delete. Look: the first wire is gone, the other two are there. (Before: nothing
   happened.)
4. Press `u`: the wire is back. Press on its free RIGHT end, drag two grid steps to the right,
   release. Look: the wire is longer and shows selected.
5. Press Delete. Look: that wire is gone, the other two are there.
6. Press `u`: the longer wire is back. Press `u` again: it has its first length. Look: after
   each `u` nothing shows selected.
7. Drag the free RIGHT end of the first wire two grid steps to the right again and release;
   press `u`, then Delete, with nothing between. Look: the wire has its first length again
   and nothing is deleted: the three wires stand. (Before: a wire that was never touched
   was deleted.)
8. Click once on the free LEFT end of the SECOND wire, then press `u`. Look: the THIRD wire,
   the last thing drawn that still stood, is gone (the click itself is no edit, so `u` takes
   back the edit before it), and the second wire still shows selected. (Before: nothing
   changed on the sheet at this `u`.)
9. Press Delete. Look: the second wire, the one clicked, is gone and no other.
10. Press Shift-L (Tools > `Insert line`), click where a line begins on an empty place,
    click where it ends, Escape until no line follows the pointer. Click once on one end of
    that line. Look: the line shows selected.
11. Press `u`. Look: the line is gone (the click is no edit, so `u` takes back the drawing
    of the line). (Before: nothing changed on the sheet at this `u`.)

## About my own runs (the first cut)

- Every start stood behind `sh /home/analog/gbs15/R13/ok_to_run.sh && nice -n 15 ionice -c 3`,
  one process tree at a time, with `env -u DISPLAY AUDIT_DISPLAY=private` and
  `TMPDIR=/home/analog/t13/we`, through `tests/headless/run_suites.sh`,
  `tests/headless/gated_xschem.sh` (with `timeout 400` on the start itself) or `t1like.sh`.
  Nothing ran on the user's screen. I ran no `kill`, `pkill` or `killall`, started no
  sub-agent, committed nothing, and wrote nothing outside the copy, my folder
  `/home/analog/gbs15/R13/WE/`, `/home/analog/t13/we` and the log folder `t1like.sh` writes to.
- **Waits**: the guard held my chain 2160 seconds (the hold). While the hold stood I also
  called the guard alone, under `timeout 170` and once under `timeout 590`, only to wait:
  each call started nothing; they came back with rc 124 while the hold stood, and the last
  returned by itself when it went (`ok_to_run: waited 120 s`). For a few minutes two such
  sleeping guards stood side by side: no start.
- **Two background shells stopped with TaskStop, before the hold**: the run of `probe/p2.tcl`
  on the code before stood at the box `Read-only view` that the Delete key raises on a
  read-only sheet (its log ends `FATAL: signal 15`, with xschem's line `No emergency save:
  this window has no undo directory`); and a start of `probe/p3.tcl` that had only reached
  the guard when the hold appeared (nothing had started). The suite answers that box with
  `test_dialog_answer`. The stopped run left `/home/analog/t13/we/xvfb-run.kV2lyh/Xauthority`,
  which I removed at the end by its full path, and the folder with `rmdir`.
- **No start of mine timed out**: every rc is 0 or 1, none 124, and no log of mine holds
  `WATCHDOG` (only the stopped one holds `FATAL`).
- **`/tmp/xschem_emergencysave_*`: none is mine, and I removed none.** `find /tmp -maxdepth 1
  -name 'xschem_emergencysave_*' -newermt '2026-12-12 12:44:00'` counts 194 at the end; all
  194 were made between 13:20 and 13:59:39 (the same `find` with `! -newermt`), the window of
  the hold in which nothing of mine ran; none from 12:44 to 13:20 and none since 13:59:39.
- **`/tmp/Xschem.log*`**: the newest is stamped `12 04:53:52` at the start and at the end; I
  wrote none.
- **Autosave files**: `find . -name '*~.sch'` counts 0 in the copy and 0 in
  `/home/analog/g13web`, at the start and at the end.
- `/home/analog/t13/we` is empty at the end; `ps -eo pid,etimes,comm,args | /usr/bin/grep -E
  'g13we/|t13/we' | /usr/bin/grep -v grep` shows nothing.
- A slip of mine, caught before it ran: the switch for step 3 was first written `0 && (a) ||
  (b)`, which leaves `(b)` alive; it would have shown that no row needs the step. The run in
  the table is of the repaired switch (`probe/mutate.py`).

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/WIRING.md
 M doc/claude/specs/action_logging.md
 M src/callback.c
 M src/select.c
 M tests/run_regression.tcl
?? doc/claude/issues/2237-a-click-or-a-drag-on-the-end-of-a-wire-leaves-that-wire-selected.md
?? doc/claude/left_1915_batch/receipts/R13-WE-fix.md
?? tests/headless/test_wire_end_click_selects_its_wire_2237.tcl
```

`doc/claude/issues/NUMBERING.md` is not touched (the number was held for this item there).
No tip of the day: a repair, and no question of the bank speaks of this gesture's selection
(the one that names the grab, `fluid-grab`, stays true).

## Join

Names a neighbour must not move:

- `wire_after_end_edit()`, `shape_point_end_or_give_up()` and their place above
  `end_shape_point_edit()` in `src/callback.c`. The WIRE arm's order:
  read; with nothing moved and the grab not turned or flipped `move_objects(ABORT)` (while
  `STARTMOVE` is set), else `move_objects(END)` and the finder; every other wire's end mark
  off; `select_wire`; `rebuild_selected_array()`; `draw()` when a mark was taken off, else
  `draw_selection()`. The other four arms: `shape_point_end_or_give_up()`, then the mark as
  before. `set_modify(save)` only when an END ran.
- `pop_undo_keep_selection()` (select.c, issue 0095's function): the four id counters are
  read BEFORE `xctx->pop_undo()` and the fall-back by place asks `id > counter`. A
  neighbour's change of the undo must keep the counters monotonic across a pop and read
  before it.
- `wire_index_from_id()`, `gfx_index_from_id()` (store.c), `touch()` (clip.c),
  `select_wire()`, `drag_sel_restore_now()` (select.c), `rebuild_selected_array()`,
  `check_collapsing_objects()`, `place_moved_wire()` (move.c): used or leaned on as they are.
- The suite sources `scratch.tcl`, `way_down_fixture_1956.tcl` (`check`, `group`, `beside`,
  `down`, `at`, `wfile`, `finish`) and `in_hand_keys_2005.tcl` (`user_settings`, `scr`, `key`,
  `press`, `release`, `hover`, `clickat`, `ukey`, `esc`), and uses `test_dialog_answer`,
  `replay_action_log`, `xschem window_snapshot take|diff|free`, `xschem get actionlog_filename`.
- `tests/run_regression.tcl`: the line `"headless/test_wire_end_click_selects_its_wire_2237" \`
  stands in both lists right before `"headless/test_no_untitled_litter"]`. An item that adds
  its suite at the same place joins by keeping both lines.
- `doc/claude/WIRING.md` section 7 gains entry 20 (the entries of that section are not in
  the order of their numbers; 18 and 19 were taken); `doc/claude/TEST_LESSONS.md` gains
  entries at the end of section 1; `doc/claude/specs/action_logging.md` one sentence. An
  item that appends at the same places keeps both.
- The suite's new helpers: `undo_at`, `ids`, `undo_kind`, `wtags`, `state2`, `fresh_replay`,
  `two_processes`, `qform`, `untagged`, `gid`, `shapetext`, `pcase`.

## Cards

The cards of the item after its three passes. No card of the round's plan is closed or
opened by it beyond issue 2237 itself. The issue file's Open list has six entries.

`delegated` cards (each a ruling of the driver's that changed what a designer sees or what a
replay does; the rulings are `/home/analog/gbs15/R13/rulings13_WE1.md` and `rulings13_WE2.md`):

- **D1 a click that moves nothing is no edit.** Asked: the first cut's choice "a click on a
  free end costs one `u`: leave it, or drop the step", and the two readings' findings that a
  session and its log given again end on different sheets after an edit, such a click and
  `u` (the wire's end; then the end of a line, a corner or a side of a rectangle, a point of
  a polygon, the end of an arc). Chosen: no undo step and no END; the object keeps its
  record and its id; what is selected and shown after the click is as it was. Other options:
  leave the step (the replay differs); give the step back after the END (the wire is stored
  anew all the same). Undo: for the wire the branch `!moved && !xctx->move_rot &&
  !xctx->move_flip` out of the WIRE arm of `end_shape_point_edit()`; for the four shapes
  `shape_point_end_or_give_up()` back to a plain `move_objects(END,0,0,0)`. Rows U1, U3, U4,
  V1 to V11 and L11 to L16 turn back.
- **D2 after `u` the touched wire or nothing.** Asked: the second reading's finding that
  after `u` of a drag of an end ANOTHER wire was selected and the Delete key deleted it.
  Chosen: the fall-back by place in `pop_undo_keep_selection()` takes only an object whose
  id the restore itself minted. Other options: no fall-back at all (issue 0095's case
  loses its selection); the wire as it was before the drag selected again (needs the root,
  open card O1). Undo: the four `id > counter` tests out of `pop_undo_keep_selection()`.
  The drag rows of Y1 to Y24, U5 and the `u` stagings of the D rows turn back.
- **D3 no piece partly marked.** Asked: the second reading's finding that an end dragged off
  its line over a pin left two pieces marked. Chosen: after the finder every other wire's
  end mark is taken off and the window drawn. Other option: leave it (the Delete key took
  the right piece; the other was drawn selected). Undo: the loop over the wires and the
  `draw()` out of the WIRE arm. Rows D13, D14 and P3 turn back.
- **D4 a grab turned or flipped stays an edit and leaves nothing selected.** Asked: the two
  readings' findings on Shift-R, Shift-F, Alt-F and Alt-R with the button held. Chosen: no
  code; with nothing moved it is still an edit (an empty step, a new record), and the
  issue file's Limits say so. Other option: read whether the wire's two ends are where they
  were, and take that as nothing moved. Undo: nothing to undo; rows D15 to D18 pin it.

Open cards (not built; each is in the issue file's Open list or Limits):

- **O1 the root** (Open 1): a wire whose end stays on its line keeps its record through the
  END (`place_moved_wire()`). Look into it first: what else reads a wire's place in the list
  after the END.
- **O2 after `u` of a drag that JOINED two wires the other wire is selected, and the Delete
  key right after deletes it** (Limits; row D19 pins it; before the item that wire and one
  more). It waits for O1. The driver writes this card.
- **O3 the `m` move put down where it was taken** costs one `u` that shows nothing (Open 5).
- **O4 a row for the case the fall-back by place is kept for** (Open 6; tests only, another
  item's).
- The drag of an end in the session log (issue 0005, Open 3) and fluid editing off (Open 4)
  are under "What the driver must decide".

The look card: `## The look card`, steps 1 to 11.

## Decisions that are the user's

(As the item now is.) The `delegated` cards D1 to D4 above are rulings of the driver's: the
user confirms or undoes each. One choice is the user's own:

1. **What a click on a free end selects** (issue file Open 2). Built: the wire, shown selected,
   and the Delete key right after deletes it; that is what the code marked and what the other
   shapes do. Before this item a designer saw nothing selected after such a click and the key
   did nothing, so this is a change a designer sees. The other reading (a click with no motion
   on an end selects nothing) is not built.

## Gaps I know of

- **Row S4 (two wires over the released point) runs with a display only.** Without one the
  press does not grab the end (F6), so the step of the finder that the row needs is not
  exercised on that arm. D12 and D7 run on every arm.
- **A grab turned or flipped before the release** (the keys of a move with the button held):
  only the id is used there, so a wire stored anew is not found and nothing is selected
  (Alt-R: the piece at the released end); never another wire (rows D15 to D18). With nothing
  moved it is still an edit (the issue file's Limits).
- **No row reaches the case the fall-back by place is kept for** (issue file Open 6).
- **The look steps 10 and 11** (a line) and the rows of the other shapes run on the suite's
  bench; a rectangle, a polygon and an arc are not on the look card.
- **A mark left on another wire**: if the id's record survives, carries an end's mark and holds
  no released point while steps 2 to 4 find another wire, its mark stays. I found no way to
  reach it (after `place_moved_wire()` the id's record always holds the released point; a
  trim hands the mark with the end).
- **The second tab** (W1) and **the pixels** (P1, P2) run on the display arm only; without a
  display a second tab has no view. Rows G need the session log.
- **Windows**: nothing here is platform code; not run there.
- The wire's **id changes** at every end edit that stays on its line (the record is new). I
  did not look for readers of a wire's id across such an edit beyond this function.

## Findings

### F1 (MEDIUM, on the item's road, cured): the Delete key right after the gesture did nothing

`check_collapsing_objects()` takes `SELECTION` down when it removes the worked wire's old
record; the mark written after it was not drawn and the key, which asks the bit, was dead
until a command made the list anew. Cured with the item (the list is made anew and drawn).
The reader's cases read `xschem selection` before the key and so did not see it.

### F2 (LOW, older, cured by the repair pass): a click on a free end cost one `u`

The click makes no step now (card D1); row U1 is turned and holds that the `u` takes the
edit back.

### F3 (LOW, older, not cured): the same dead-key state can exist wherever a `.sel` is written after an END that removed something

Only `end_shape_point_edit()` does it among the callers of `move_objects(END` (list above).
The LINE and RECTANGLE arms mark nothing when the object is gone, so no dead mark is left
there either.

### F4 (LOW, a row's lesson): a readout between the gesture and the key repairs the state the key meets

In `doc/claude/TEST_LESSONS.md`, section 1. The suite presses the key with nothing between
the gesture and the key, and with nothing between a `u` and the key (a staging of its own
for each; the last pass moved the readouts that stood between a `u` and the key).

### F5 (as received, not this item's): `test_startup_quiz` row A8 is red at `1b18b27f0`

`A8 no one topic has more than 6 questions (most: 7)`, on all three arms, with the binary of
the code before too. The bank is not touched by this item. It will show in the whole
regression of the batch's head.

### F6 (LOW, about the arm without a display): a press on a selected wire's end that lies under another wire moves that other wire there

Measured on the cure and on the code before alike (`logs/s6_after_nogui.txt`,
`logs/s6_before_nogui.txt`, the first cut of row S4): the wire added over the end is moved
whole by the drag and the selected wire keeps its length. With a display the same press grabs
the end. I did not look for the reason (the view has another size there, so the press falls
on another pixel). Row S4 prints a `skip:` without a display.

## What the driver must decide

1. **Fluid editing off is cured too** for the two-step (the wire selected first, its end
   pressed after): the release is the same function. Row T2. The brief says fluid editing off
   is not mine; what a click DOES there is unchanged (row N1), but the wrong mark after the
   two-step is gone and the wire now shows selected. If that setting must stay as it was to
   the letter, the cure needs a gate on it; none is built.
2. **Issue 0005** (the drag of an end in the session log is a comment): row G4 pins it. It is
   the log item's ground.
3. The decision above and the `delegated` cards go to the user's page, or not: the driver's.
4. **`test_startup_quiz` row A8 is red as received** (F5): it is not this item's and nothing
   here repairs it; the whole regression of the batch's head will show it.
5. (Of the first cut, closed since: its 21 neighbours were not run again after its three
   switched-off builds. The repair pass and the last pass each ran the family on their last
   build: their sections.)

## The repair pass

(The record of that pass: what it measured, built and ran at its hour. Where the last pass
changed something it built or left, `## The last pass` says so; the account above is the
item as it is.)

Builder of the repair pass, in the same copy. Clock (`date`, MST, 12 December 2026): begun
17:36:33, ended 18:40:32. The guard held seven starts for the load, 600 seconds in all; a hold began at 18:32:36, was still on at the end, and the one start that met it was stopped before it began ("About my own runs (the pass)" below); the papers were finished during it. The rulings: `/home/analog/gbs15/R13/rulings13_WE1.md`; the second
reader's report: `/home/analog/gbs15/driver/verify13_WE1.md`. Probes, logs:
`/home/analog/gbs15/R13/WEp/` (`r1_measure.tcl` where the undo step is pushed; `suite.sh`,
`chain1.sh`, `chain2.sh` the runs; `redrows.tcl` the red rows by element; copies of the
reader's `p1t.tcl`, `p5.tcl`, `p3_rec.tcl`/`p3_rep.tcl`, `p4.tcl` and `uf/` with my folder's
paths). Nothing is committed.

**C functions changed in this pass** (for the merge):

| name | file | what changed |
|---|---|---|
| `end_shape_point_edit()` | `src/callback.c` | the WIRE arm: with nothing moved and the grab not turned or flipped it calls `move_objects(ABORT,0,0,0)` (only while `STARTMOVE` is up) in place of `move_objects(END,0,0,0)` and keeps the number read at the press; after the finder it takes every other wire's `SELECTED1`/`SELECTED2` off and, when it took one off, redraws with `draw()`; the tail does not call `set_modify(save)` after such a given-up click (the flag `no_end`), and calls it as before on every other road |
| `pop_undo_keep_selection()` | `src/select.c` | reads the four id counters before `xctx->pop_undo()`; the fall-back by place takes an object only when its id is above the counter of its kind (minted by this restore) |

`wire_after_end_edit()` is as the first cut left it. No Tcl proc of the product changed; no Tcl
variable is newly read by C; no new call across C files (`move_objects`, `draw`,
`set_modify` were called from `callback.c` before).

**Other files of the pass**: the suite (rows added and turned, below), the issue file, this
receipt, `doc/claude/WIRING.md` (the landmine that is numbered 20 now, a paragraph), `doc/claude/TEST_LESSONS.md` (four
entries at the end of section 1), `doc/claude/specs/action_logging.md` (one sentence: the
by-number line after a drag, the limit the rulings ask the session log's document to name).

### What each ruling became

**R1, built: a click that moves nothing makes no undo step and runs no END.**
Measured first (`r1_measure.tcl`, `logs/r1_before_pass.txt`, the undo position read with
`xschem get edit_marks`, on the disk and in memory alike):

| moment | undo position | wire list |
|---|---|---|
| after an edit | 1 | `T#1 D1#2` |
| after the PRESS on the free end of `T` | 1 | the same |
| after the RELEASE | 2 | `D1#2 T#4`: `T` last, a new id |
| press, Escape with the button held | 1 | `T#7 D1#8` (the move is given up) |
| the release after that Escape | 2 | `D1#8 T#10`: stored anew all the same |

So the step is **not pushed at the press**: `move_objects(START)` pushes nothing for a grab,
the push is inside `move_objects(END)`. There is nothing to give back; the END must not run.
What Escape of the same gesture does is `move_objects(ABORT)`, which leaves the list, the ids
and the undo list as they were: that road is taken at the release when `xctx->deltax` and
`xctx->deltay` are zero and `move_rot`, `move_flip` are zero. The wire is then marked by the
number read at the press (nothing renumbered), the list of selected objects is made anew and
the selection drawn, as on the END road. `set_modify()` is not called: nothing declared the
sheet changed (before, the END raised the window's count of edits twice at every click).
After my build (`logs/p4_after.txt`, the reader's netlist probe): one click on a free end,
`netlist THE SAME ; wire order the same ; flag 0 -> 0`.

**R2, built: after `u` the selection is the touched wire or nothing.**
`pop_undo_keep_selection()`: the test is the id of the object that stands at the noted place
AFTER the restore. Above the id counter of its kind as read before `xctx->pop_undo()`, the
restore itself minted it: the disk side channel (`restore_undo_ids()`) bailed and left fresh
ids, which is the one case issue 0095 names for the fall-back, and the place is taken as
before. At or below it, the id was given back and is not the noted one: another object, not
taken. The memory undo gives every id back, so there the fall-back takes nothing now. The id
counters are never lowered by a pop (read: the only writes are in `move.c`, inside one END).
Issue 0095's suites are green on three arms (table below).

**R3, built: each piece whole or not at all.** In the WIRE arm, after the finder: every
other wire that carries `SELECTED1` or `SELECTED2` loses it (only this wire's end was selected
when the grab began: the arm is entered with one object selected), then `draw()` once when a
mark was taken off, because the END had drawn that piece selected. Rows D13, D14, P3.

**R4, no code: a grabbed end turned or flipped leaves nothing selected** (Shift-R, Shift-F,
Alt-F; with Alt-R the piece at the released end). Rows D15 to D18 hold "nothing or the touched
wire, never another". They are green on the first cut (by the ruling: that end stays) and
D15, D16, D17 are red on the code before the item (`logs/itembefore_logdir_*.txt`:
`{1 1 1 0 1}` against `{0 0 1 0 0}`: another wire selected, and the Delete key deleted it);
D18 is green on all three. The issue file's sentence "no door of the window turns a grabbed
end" is gone.

**R5, built**: the Limit "Nothing a designer sees depends on it" is replaced by what the
reader measured, for the DRAG (the click no longer stores the wire anew); the `u` staging of
`wcase` reads WHAT is selected after `u` and presses the Delete key after it; the proc `xhair`
sets the four settings of the user's start (`draw_crosshair`, `crosshair_size`, `snap_cursor`,
`use_cursor_for_selection`, with `snap_cursor_size`), and `us` puts them back; the lesson about
`xschem getprop wire <n> lab` is in `doc/claude/TEST_LESSONS.md`.

**Not built, as ruled**: the root in `place_moved_wire()` (issue file, Open 1); the Delete key
after a drag that joined two wires (Limits).

### What I measured that the rulings did not foresee

1. **The undo step is the END's, not the press's** (above). The ruling's "the step pushed at
   the press" and the first cut's Open 1 ("the grab pushes its undo step at the press") both
   say otherwise. The cure is the smaller one: no END.
2. **Escape with the button held, then the release, still stored the wire anew and made a
   step** (the table above): the grab that was given up was ended all the same, because the
   release asks `shape_point_selected`, which Escape leaves up. The same branch cures it (the
   deltas are zero after an ABORT; `STARTMOVE` is down, so no second ABORT). Rows U4, V5.
3. **Siblings that still make a step that changes nothing** (measured in
   `logs/r1_before_pass.txt`, both undo kinds): a click with no motion on the end of a LINE
   (undo position 1, then 2 at the release); a move with the key `m` put down where it was
   taken (1, then 2). The rectangle, polygon and arc arms are the same code by reading, not
   measured. NOT built: the rulings name the wire's end, and I built the narrow reading (issue
   file, Limits and Open 5).
4. **Where the old fall-back was right by accident, nothing is selected now**: after a drag
   of the end of the LAST wire of the list and `u`, the wire as saved was selected before (its
   place was the new record's); now nothing is (row D3). The same for any selected wire that
   an END stored anew at the same place.
5. **`test_undo_move_keep_selection`, issue 0095's own suite, is in neither list of
   `tests/run_regression.tcl`** (`/usr/bin/grep -c` gives 0). It is green here on three arms; no
   whole run would say so. Not registered by me (it is not this item's suite).
6. **After `u` of a drag that JOINED the wire with another, that other wire is the one
   selected, by its ID, not by its place** (the reader's cases `K11*` with wires trimmed, the
   same on the first cut; row D19 pins it): where the new piece is in line with the other
   wire, the joined wire is that wire's record grown, the finder selects it (the ruling on the
   Delete key after a join), and `u` keeps a selected record selected. So "the touched wire or
   nothing, never another object" does not hold there to the letter, and the Delete key right
   after that `u` deletes the other wire, which is drawn selected. The narrowing of the
   fall-back cannot reach it (nothing falls back); a cure would be in what a join selects.
   Not built; in the issue file's Limits.
7. **The same fault on the road of a move, with two wires lying over each other** (older; in
   "The states beside it", last paragraph): not this pass's code, not cured.

### The rows

Added: U3, U4 (the click and the Escape are no edit: the order, the ids, the undo position);
U5 (the redo after a drag was taken back and the wire selected again: nothing, not the wire at
its place); D19 (PINNED as measured: what `u` leaves selected after a drag that joined two
wires; point 6 below);
Y1 to Y24 (the reader's 24: what is selected after `u` and after `u` and the redo, and the
Delete key right after); D13, D14, P3 (a pin on the new piece); D15 to D18 (the turned grab);
V1 to V5 (two processes: the session, then its lines in a fresh xschem started by the suite,
the ORDER of the wire list part of what is compared). Turned: U1 (it pinned "the click costs
one `u`"; now the `u` takes the edit back); the third staging of every `wcase` row (C, D, M,
T, S, X) reads what is selected after `u` and presses the Delete key.

**Red on the code before this pass** (the binary as received, the suite as it is now, the
display with the log: `logs/red1_logdir_*.txt`, `RESULT: 58 FAILED (42 passed)`; by element
in `logs/red1_rows.txt`, where `#6` is "selected after `u`" and `#7` "the wires after the
Delete key" of a `wcase` row):

```
C1: #6 got {{wire A5}} exp {{wire A0}} ; #7 got {V Q A0 A1 A2 A3 A4} exp {V Q A1 A2 A3 A4 A5}
D1: #6 got {{wire A5}} exp {} ; #7 got {V Q A0 A1 A2 A3 A4} exp {V Q A0 A1 A2 A3 A4 A5}
D13: #0 got {{wire {-600 560 -600 580}} {wire {-600 580 -600 600}}} exp {{wire {-600 560 -600 580}}}
U1: #1 got {V Q A0 A1 A2 A3 A4} exp {V Q A0 A1 A2 A3 A4 A5}
U3: #0 got {A1 A2 Q V A3 A4 A0} exp {A0 A1 A2 Q V A3 A4} ; #1 got {0} exp {1} ; #2 got {0} exp {1} ; #4 got {{wire A4}} exp {{wire A0}}
U4: #0 got {A1 A2 Q V A3 A4 A0} exp {A0 A1 A2 Q V A3 A4} ; #1 got {0} exp {1} ; #2 got {0} exp {1}
Y1: #1 got {{wire A5}} exp {{wire A2}} ; #2 got {V Q A0 A1 A2 A3 A4} exp {V Q A0 A1 A3 A4 A5}
Y3: #1 got {{wire A5}} exp {} ; #2 got {V Q A0 A1 A2 A3 A4} exp {V Q A0 A1 A2 A3 A4 A5}
V1: the session's wires lack A5 (the delete was kept) ; alike got {0} exp {1}
V2: #0 got {A0 A1 Q V A3 A4 A5 A2} exp {A0 A1 A2 Q V A3 A4 A5} ; alike got {0} exp {1}
V3: #0 got {... {A5 {}} {A2 XQ}} exp {{A0 {}} {A1 {}} {A2 XQ} ...} ; alike got {0} exp {1}
V5: the session's wires lack A5 ; alike got {0} exp {1}
```

Red there: C1 to C4, C7, C8, D1 to D4, D6, D9, D11, D13, D14, M1, M2, U1, U3, U4, Y1 to Y24,
T1 to T5, S1 to S3, X1, X2, V1, V2, V3, V5; and U5, added after that run, in the run of the
table below on the code before the pass built again. New rows green there, each for a reason
said: D15 to D18 (above); D19 (a pin of a limit); V4 (the click and the Delete key: the first cut made it right; it is row
G2 in two processes); P3 (both halves were marked and drawn selected there; it is red with the pass's redraw switched off, table below). Older rows green there whose `u` staging reads more now: C5,
C6 (the last wire), D5, D7, D8, D10.

### Runs of the pass

Every start stood behind the guard, one process tree at a time (`chain1.sh` to `chain5.sh`,
`mut.sh` in my folder). The table is of the pass's LAST build (`logs/make_last.txt`: rc=0 warnings=0;
`chain5.sh`, `logs/chain5_summary.txt`, one log per run `logs/L_<arm>_<suite>.txt`). The same
runs on the build before the last line of `callback.c` (the flag `no_end`, which keeps the
restore of the "changed" flag on every road but the wire's click) were all as here
(`logs/chain1_summary.txt`, `logs/f1_*`).

The suite as it lands:

| run | verdict | skip lines |
|---|---|---|
| `run_suites.sh --nogui` | `PASS ... RESULT: ALL PASS (88 checks)` | 4: P1 to P3 (pixels), S4, W1, G1 to G4 with V1 to V5 (the log is off) |
| `run_suites.sh` (the display, the log off) | `PASS ... RESULT: ALL PASS (93 checks)` | 1: G1 to G4 with V1 to V5 |
| `run_suites.sh --logdir` | `PASS ... RESULT: ALL PASS (102 checks)` | 0 |
| as the whole regression starts it, the display lane (`t1like.sh d`, my copy) | `exit=0 banner_complete=1 banner_died=0 case_failed=0 skiplines=0 startupfiles=0`, `OVERALL: ok (102 checks)`, `RESULT: ALL PASS (102 checks)` | none; its startup folder is empty after |
| the same, the lane without a display (`t1like.sh h`) | `exit=0 banner_complete=1 banner_died=0 case_failed=0 skiplines=4 startupfiles=0`, `OVERALL: ok (88 checks)`, `RESULT: ALL PASS (88 checks)` | the four of `--nogui`; its startup folder is empty after |
| the code before this pass (the first cut's `callback.c`, the base's `select.c`, built in the copy and put back: `mut.sh`), `--logdir` | `RESULT: 59 FAILED (42 passed)` | the rows of the list above and U5 (`logs/mutbefore_rows.txt`: `U5: #1 got {{wire Q}} exp {}`: after the redo the wire at that place was selected, and the Delete key deleted it) |
| the pass with the redraw of a piece that lost its mark switched off, the display | `RESULT: 1 FAILED (91 passed)` | red: P3 (`#0 got {66} exp {0}`: 66 pixels differ from a fresh redraw) |
| the code before the item (`XSCHEM=/home/analog/g13web/src/xschem`), `--logdir`, the suite before rows U5 and D19 were added | `RESULT: 79 FAILED (21 passed)` | for rows D15 to D17 |

After `mut.sh` the pass's two files were put back (`cmp` against the copies kept in
`keep/`) and built; `callback.o`, `select.o` and the binary had the md5 of before it
(`logs/mut_summary.txt`).

**The family**, each suite and each arm one start. The list: (1) the first cut's table; (2)
issue 0095's suites, by `/usr/bin/grep -l 'pop_undo_keep_selection\|0095' tests/headless/*.tcl`:
`test_undo_move_keep_selection`, `test_perform_action_undo`, `test_perform_action_redo`,
`test_placement_preview_doors`, `test_selflog_grep_guard`; (3) by
`/usr/bin/grep -l 'pop_undo_keep_selection\|end_shape_point_edit\|wire_after_end_edit\|grab_free_wire_vertex\|shape_point_selected\|edit_wire_point'`:
those and `test_fluid_editing`, `test_gesture_end_log`; (4) every registered suite whose name
holds `wire_end`, `stretch`, `fluid`, `undo_keep`, `undo_move` or `select` and whose text holds
an undo (`xschem undo`, `ukey`, `key 117`, `xschem redo`) or a button release sent to the
drawing area: `test_all_selected_says_2226`, `test_export_view_and_selection_2004`,
`test_fluid_capture_1817`, `test_fluid_editing`, `test_netlist_keeps_selection_1923`,
`test_select_at`, `test_select_log_1620`, `test_select_same_net_by_label`,
`test_selection_dim_1769`, `test_undo_selection`; (5) three that hold a selection across a
drag or a give-up and are in no list of the grep: `test_drag_keeps_selection`,
`test_connected_drag_keeps_selection_0113` (neither is registered), `test_drag_abort_backup_1716`.

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_undo_move_keep_selection` | PASS: ALL PASS | PASS: ALL PASS | PASS: ALL PASS |
| `test_perform_action_undo` | SKIP: needs a display or Tk, ran nothing (no Tk) | PASS: ALL PASS | PASS: ALL PASS |
| `test_perform_action_redo` | SKIP: needs a display or Tk, ran nothing (no Tk) | PASS: ALL PASS | PASS: ALL PASS |
| `test_placement_preview_doors` | PASS: ALL PASS (210 checks); 2 skip lines | PASS: ALL PASS (212 checks) | PASS: ALL PASS (212 checks) |
| `test_undo_selection` | PASS: ALL PASS | PASS: ALL PASS | PASS: ALL PASS |
| `test_netlist_keeps_selection_1923` | PASS: ALL PASS (146 checks); 6 skip lines | PASS: ALL PASS (159 checks) | PASS: ALL PASS (159 checks) |
| `test_drag_keeps_selection` | SKIP: needs a display or Tk, ran nothing (no X) | PASS: ALL PASS (14 checks) | PASS: ALL PASS (14 checks) |
| `test_connected_drag_keeps_selection_0113` | SKIP: needs a display or Tk, ran nothing (no X) | PASS: ALL PASS (7 checks) | PASS: ALL PASS (7 checks) |
| `test_drag_abort_backup_1716` | PASS: ALL PASS (75 checks) | PASS: ALL PASS (113 checks) | PASS: ALL PASS (114 checks) |
| `test_wire_vertex_grab` | SKIP: needs a display or Tk, ran nothing (no X: test_wire_vertex_grab needs a display); 1 skip line | PASS: ALL PASS (10 checks) | PASS: ALL PASS (10 checks) |
| `test_cadence_drag` | SKIP: needs a display or Tk, ran nothing (no X: test_cadence_drag needs a display); 1 skip line | PASS: ALL PASS (19 checks) | PASS: ALL PASS (19 checks) |
| `test_select_at` | SKIP: needs a display or Tk, ran nothing (no X: test_select_at needs a display); 1 skip line | PASS: ALL PASS (15 checks) | PASS: ALL PASS (15 checks) |
| `test_gesture_end_log` | SKIP: needs a display or Tk, ran nothing (no X: test_gesture_end_log needs a display); 1 skip line | PASS: ALL PASS (32 checks) | PASS: ALL PASS (32 checks) |
| `test_fluid_editing` | SKIP: needs a display or Tk, ran nothing (no X) | PASS: ALL PASS (28 checks) | PASS: ALL PASS (28 checks) |
| `test_log_ends_as_session_2241` | PASS: ALL PASS (10 checks); 1 skip line | PASS: ALL PASS (10 checks); 1 skip line | PASS: ALL PASS (73 checks) |
| `test_log_pickup_and_clicks_2225` | PASS: ALL PASS (5 checks); 1 skip line | PASS: ALL PASS (5 checks); 1 skip line | PASS: ALL PASS (48 checks) |
| `test_select_log_1620` | PASS: ALL PASS (31 checks) | PASS: ALL PASS (34 checks) | PASS: ALL PASS (34 checks) |
| `test_action_pos_2162` | PASS: ALL PASS (86 checks); 8 skip lines | PASS: ALL PASS (97 checks); 3 skip lines | PASS: ALL PASS (99 checks); 1 skip line |
| `test_wire_drag_junction_1740` | PASS: ALL PASS (50 checks); 1 skip line | PASS: ALL PASS (59 checks) | PASS: ALL PASS (59 checks) |
| `test_dblclick_connected_grow` | PASS: ALL PASS (144 checks); 2 skip lines | PASS: ALL PASS (189 checks); 1 skip line | PASS: ALL PASS (193 checks) |
| `test_move_floating_pin_1819` | PASS: ALL PASS; 1 skip line | PASS: ALL PASS | PASS: ALL PASS |
| `test_move_rail_tail_1825` | PASS: ALL PASS; 1 skip line | PASS: ALL PASS | PASS: ALL PASS |
| `test_fluid_rotate_second_drag_0132` | PASS: ALL PASS (11 ok, 0 fail) | PASS: ALL PASS (11 ok, 0 fail) | PASS: ALL PASS (11 ok, 0 fail) |
| `test_selection_dim_1769` | PASS: ALL PASS (34 checks); 3 skip lines | PASS: ALL PASS (92 checks); 2 skip lines | PASS: ALL PASS (94 checks) |
| `test_all_selected_says_2226` | PASS: ALL PASS (1 checks); 1 skip line | PASS: ALL PASS (10 checks); 4 skip lines | PASS: ALL PASS (21 checks) |
| `test_export_view_and_selection_2004` | PASS: ALL PASS (30 checks); 7 skip lines | PASS: ALL PASS (73 checks) | PASS: ALL PASS (73 checks) |
| `test_fluid_capture_1817` | PASS: ALL PASS; 1 skip line | PASS: ALL PASS | PASS: ALL PASS |
| `test_select_same_net_by_label` | SKIP: needs a display or Tk, ran nothing (no X) | PASS: ALL PASS (22 checks); 1 skip line | PASS: ALL PASS (28 checks) |
| `test_shape_draw_gate` | PASS: ALL PASS (422 checks); 1 skip line | PASS: ALL PASS (423 checks) | PASS: ALL PASS (423 checks) |
| `test_selflog_grep_guard` | PASS: ALL PASS (392 checks) | PASS: ALL PASS (392 checks) | PASS: ALL PASS (396 checks) |
| `test_no_untitled_litter` | PASS: ALL PASS (28 checks); 2 skip lines | PASS: ALL PASS (29 checks); 1 skip line | PASS: ALL PASS (29 checks); 1 skip line |
| `test_registered_banner_1626` | PASS: ALL PASS (10 checks) | PASS: ALL PASS (10 checks) | PASS: ALL PASS (10 checks) |
| `test_home_isolation` | PASS: ALL PASS (123 checks) | PASS: ALL PASS (123 checks) | PASS: ALL PASS (123 checks) |

- Not-PASS lines of the family: none. Where a cell says `SKIP`, the suite needs a display or Tk
  and ran nothing on that arm (its own word); the `skip:` lines are the suites' own rows that
  need a display or the log, read and not counted as a pass.
- The fences without a display: `test_issue_stamp` `PASS ... RESULT: ALL PASS (102 checks)`; `test_no_untitled_litter`,
  `test_selflog_grep_guard`, `test_registered_banner_1626`, `test_home_isolation`: in the table;
  `test_startup_quiz` `FAIL ... RESULT: 1 FAILED (734 passed)`: `FAIL: A8 no one topic has more than 6 questions (most: 7) -> {0} (exp {1}) : FAIL`, the row that is red as received
  (the bank and the quiz suite are byte for byte the base's, `cmp`).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13we`: `terminators: 2 (want 2)`,
  `dups=0` in both lists, `stray entries outside the lists: 0` (the lists are not touched by the pass).
- Not run, by the rules: `test_t1_display_arm`, the whole regression.
- **No row reaches the case the fall-back is kept for** (a disk restore whose id side channel
  bails): I found no door that makes it, and no suite of issue 0095 has one. That the
  fall-back still takes an object there is read, not measured.

### The states beside it that I tried

**The reader's own probes, run again on the pass** (copies in my folder with my paths; the
first cut's results are the reader's logs in `/home/analog/gbs15/R13/WEv/logs/`):

- The finder, case by case (`p1t.tcl`, `logs/p1t_pass.txt` against the reader's
  `p1t_after.txt`, the same cases): 56 lines are the same letter for letter; 33 differ, and
  only in what is selected after `u` and after the redo (64 fields) and in the two cases of a
  pin on the new piece (`K12b`, `K12c`: one wire named where there were two). No case differs
  in what the gesture made, what it selected, or what the Delete key right after it deleted.
  After `u` and after the redo every case names nothing, the touched wire, or what the case
  had selected before by its own steps; none names a wire that the old fall-back picked.
- The undo, 24 rows (`p5.tcl`, `logs/p5_pass.txt`): the 12 click rows: after `u` the clicked
  wire `W2` is selected and drawn selected, the Delete key deletes `W2`, `m` moves `W2`; the 12
  drag rows: nothing is selected, the key deletes nothing, `m` moves nothing. On the first cut
  all 24 named `W7`.
- The session and its replay in two processes (`p3_rec.tcl`, `p3_rep.tcl`, both with
  `--logdir`; `logs/p3_rep_pass.txt`), the user's settings, those with the crosshair, the stock
  ones: `del-click-u`, `click-q-label`, `click`, `click-del`, `drag-del`, `dev-click-del`,
  `click-m-move`: sheet and selection ALIKE and the order of the wire list alike, in all three
  (on the first cut `del-click-u` and `click-q-label` differed, and the order differed after
  every click). `del-drag-u`, `drag-q-label`, `drag-longer`, `drag-on-pin` DIFFER as before:
  the drag is not replayed (issue 0005; the issue file's Limits).
- The netlist around a click (`p4.tcl`, `logs/p4_after.txt`): `netlist THE SAME ; wire order
  the same ; flag 0 -> 0`.

**States beside the two cures** (`p_states.tcl`, `logs/p_states.txt`; each read as the order
and the ids of the wire list, the undo position, the window's count of edits, the flag, the
selection and the files beside the bench, with the autosave on):

| state | result |
|---|---|
| a click on the free end of a wire whose other end carries a net label | nothing changed, that wire selected |
| a click on the free end of a bus wire | the same |
| the two-step on an end that sits on a pin (not free) | the same |
| the end pressed, dragged 40, the key `u` with the button held, released | the wire as it was, the list and the ids the same, no step, that wire selected |
| the same with Escape in place of `u` | the same |
| undo switched off (`xschem set no_undo 1`), a click | nothing changed, that wire selected |
| a click, the key `m`, the pointer 60 pixels down, a click | the clicked wire moved and no other |
| the end dragged 40 longer, `u`, `u`, the Delete key | the sheet as saved, nothing selected, nothing deleted |
| the same with the undo in memory, one `u` | the sheet as saved, nothing selected |
| one level down, a second tab, a read-only sheet, fluid editing off | rows H1, W1, R1, R2, T2, N1 of the suite |

No `~` file is written by a click (before the pass the END declared the sheet changed and
took the declaration back at every click).

**The user's start line** (`uf/ufstart.sh p1 1366x768 after`, the reader's `uf1.tcl`: the look
card typed with events on `.drw`, a copy of the user's settings, a scratch copy of the
workarea in my folder; `uf/logs/p1.txt`): three wires drawn with `w`; a click on the free left
end of the first: something is selected; Delete: the clicked wire is gone, the other two are
there; `u`: it is back at its place in the list; the right end dragged two grid steps: the
wire is `1900 -780 2120 -780` and selected; Delete: it is gone; `u`: it is back; `u`: its old
length; `u`: **the third wire drawn is taken back** (on the first cut this third `u` took the
click's own step back and showed nothing). The log's lines are the nine of the reader's run.
After the exit the bench file's md5 is the tree's and no file with `~` stands in the scratch
workarea. No picture could be taken there (`xschem window_snapshot` holds no capture at
1366x768, as the reader found): the pixels are rows P1 to P3 at 1920x1080.

**Not tried by me**: Windows; a wire of no length; two wires with equal ends; the look on the
user's own screen; a second ASE-L window (nothing of the pass reads one).

**A defect beside the item, older, not cured** (seen in the reader's cases `K7twin-*` and
`K13b`, the same on the code before the item, on the first cut and on the pass): two wires
that lie over each other on one line (nothing joined them), one selected by a script, then a
press on its end: the press moves the wire that lies over it, the two are joined by the END,
and after the release the NEXT wire of the list carries the mark with the "something is
selected" bit down; a readout brings it alive and the Delete key then deletes that wire.
That is this issue's first fault on the road of a move (`end_move_copy_logged()` and what it
restores), not of a grabbed end. To see it: `p1t.tcl`, case `K7twin-first`
(`logs/p1t_pass.txt`: `SEL names: {D1:...}`, `DEL-after-readout went: {D1:...}`). I did not
look for the line that writes the mark.

### Choices left to the driver

1. **The other gestures that move nothing** (point 3 above; issue file Open 5): the same
   branch in the line, rectangle, polygon and arc arms would cure their click; the `m` move
   put down where it was taken is in `move_objects(END)` (its early return asks
   `drag_elements`). Not built.
2. **After `u` of a drag nothing is selected** (the ruling's "or nothing"). The touched wire
   as it was before the drag could be selected only with the root (Open 1) or with a note of
   the old record's id taken before the END; not built.
   **After `u` of a drag that joined two wires the other wire is selected** (point 6 above):
   leave it with the ruling on the join, or select nothing after a join; not built.
3. **`test_undo_move_keep_selection` is not registered** (point 5 above).
4. **`test_startup_quiz` row A8** is red as received (the first cut's finding F5): the same row and the same figure in my run; the bank is not touched.

### About my own runs (the pass)

- Every start of xschem, of a suite and of `make` stood behind
  `sh /home/analog/gbs15/R13/ok_to_run.sh && nice -n 15 ionice -c 3`, one process tree at a
  time (five chains and `mut.sh`, each begun when the one before had ended; my own waits for
  them were counted loops under `timeout`), with `env -u DISPLAY AUDIT_DISPLAY=private` and
  `TMPDIR=/home/analog/t13/wep`, through `tests/headless/run_suites.sh`,
  `tests/headless/gated_xschem.sh` (`timeout 400` on the start), my copy of `t1like.sh`
  (`timeout --kill-after=20 400` on the start) and `uf/ufstart.sh` (`timeout 200`). Nothing ran
  on the user's screen. No `kill`, `pkill` or `killall`; no sub-agent; nothing committed;
  nothing written outside the copy, my folder and `/home/analog/t13/wep`, but for one slip: a
  one-line clock file `now.txt` written into the session's scratchpad folder at 18:40:00 by a
  mistyped line of mine, removed at once by its full path.
- **Builds**: `make -C src`, serial, five, each rc 0 with no warning line: the pass; the code
  before the pass and the pass with one redraw off (`mut.sh`); the pass again (the objects'
  md5 as at its first build); the last (the flag `no_end`).
- **Waits**: the guard held seven starts for the load, 600 seconds in all (its own lines:
  180, 120 and five times 60). At 18:32:36 a hold began; the one start that met it (the look
  steps of the pass typed in the user's start, `uf/uf2.tcl`) had not started xschem and I
  stopped that waiting task with TaskStop (its task id, nothing else): those steps are NOT typed
  in the user's start (the first cut's look card is, on the pass: `uf/logs/p1.txt`). To type
  them when the hold is over: `cd /home/analog/gbs15/R13/WEp/uf && sh ufstart.sh p2 1366x768
  after /home/analog/gbs15/R13/WEp/uf/uf2.tcl`, then read `logs/p2.txt` (steps 6 to 11: what is
  selected after each `u`, `u` and Delete with nothing between after a drag, a click and `u`).
  What those steps ask is measured on the suite's bench with the user's settings (rows Y1 to
  Y24, U3, U4) and by `p5.tcl`, not in that start.
- **No start of mine timed out or died**: every probe's exit is 0, every suite's rc 0, or 1
  for a red run that is said; no log of mine holds `WATCHDOG`, `FATAL` or `TIMEOUT`.
- **Rows V1 to V5 start a fresh xschem each** (`exec timeout 150 <the binary under test>
  --nolog --rcfile ... --script ... <the bench>`), inside the suite's own display and
  throwaway home, as `fresh_replay` of `test_given_up_doors_leave_comment_2192` does; they
  write the four files of that start into the suite's scratch folder and remove them.
- **`/tmp/Xschem.log*`**: the newest is stamped `12 14:56:35` at my start and `12 14:56:35 (the same two files, `.7` and `.9`)` at my end; no
  start of mine wrote there (the user-form start wrote `Xschem.log` into
  `/home/analog/t13/wep`; removed by its full path).
- **`/tmp/xschem_emergencysave_*`**: I removed none.
- **Autosave files**: `find` counts 0 `*~.sch` or `*~.sym` in the copy and in
  `/home/analog/g13web` (outside `tests/headless/.scratch`), at my start 0.
- `/home/analog/t13/wep` is empty at the end.
- Scratch in my folder: `uf/wa.after` (the tree's `sky130A`, 18 MB, with two links to the
  tree's `src` and `xschem_libs_newsym`) was made by each user-form start and removed after it,
  the links first, by full paths; `uf/home.p1` (a copy of `/home/analog/gbs15/R10/A/home0`)
  stays for the log's reader, and the `uf/home.p2` and `uf/wa.after` the stopped start had made
  are removed; `keep/` holds the two C files `mut.sh` put back.

## The last pass

Builder of the item's last pass, in the same copy. Clock (`date`, MST, 12 December 2026): begun
20:55:13, ended 23:20:41. The guard held six starts, 5881 seconds in all, of which 5161 from 21:10:30 to 22:36:31 (the load, then the hold of 21:12:16); net of them the pass took about 47 minutes ("About my own runs (the last pass)" below). The rulings: `/home/analog/gbs15/R13/rulings13_WE2.md`; the
closing reader's report: `/home/analog/gbs15/driver/verify13_WE2.md`. Probes, logs:
`/home/analog/gbs15/R13/WEp2/` (`m6.tcl` what a click on a shape's point leaves, before and
after; `mut2.sh` the code before this pass built and put back; `chain8.sh`, `chain9.sh` the
runs on the build that lands, `chain6.sh`, `chain7.sh` those on the build before it;
`uf/uf3.tcl` the user's start). Nothing is committed.

**C functions changed in this pass** (for the merge):

| name | file | what changed |
|---|---|---|
| `shape_point_end_or_give_up()` | `src/callback.c` | NEW, static, above `end_shape_point_edit()`: with nothing moved and the grab not turned or flipped `move_objects(ABORT,0,0,0)` (only while `STARTMOVE` is set), answers 1; else `move_objects(END,0,0,0)`, answers 0 |
| `end_shape_point_edit()` | `src/callback.c` | the POLYGON, RECTANGLE, LINE and ARC arms call `shape_point_end_or_give_up(moved)` where they called `move_objects(END,0,0,0)` and set `no_end` and `edited` from its answer; nothing else in them moved. The WIRE arm is as the repair pass left it. Two comments say "a point" where they said "a wire's end" |

`src/select.c` is not touched by this pass. No Tcl proc of the product changed; no Tcl
variable is newly read by C; no new call across C files.

**Other files of this pass**: the suite (rows added and restaged, below), the issue file
(the stamp says `open=6`), this receipt (the account above `## The repair pass` brought to
the present state, `## Cards`, the look card; this section), `doc/claude/WIRING.md` (the
item's landmine is numbered 20, there were two numbered 18; its text and the parenthesis in
section 3 say what the four arms do now), `doc/claude/TEST_LESSONS.md` (one entry corrected,
two added at the end of section 1). `doc/claude/specs/action_logging.md` and
`tests/run_regression.tcl` are not touched by this pass.

### What each ruling became

**R6, built for all five gestures: a click that moves nothing on a point of a line, a
rectangle, a polygon or an arc is no edit.** Measured first on the code before this pass
(`m6.tcl`, `logs/m6_before.txt`; the display, the user's settings and the stock ones alike;
the last wire deleted before the click, so that there is an edit for `u` to take back):

| the click on | undo position | count of edits | selected, `lastsel`, `ui_state` | pixels the click changed / pixels off a fresh redraw | then `u` |
|---|---|---|---|---|---|
| the end of a line; the same with the line selected first | 1 to 2 | +2 | the line, 1, 8 | 150 / 0 | the click is taken back, the delete stays |
| a corner of a rectangle; a side of it | 1 to 2 | +2 | the rectangle, 1, 8 | 222 / 0 | the same |
| a point of a polygon | 1 to 2 | +2 | the polygon, 1, 8 | 188 / 0 | the same |
| the end of an arc | 1 to 2 | +2 | the arc, 1, 8 | 46 / 0 | the same |

The shape's id is the same before and after in every case (the END stored nothing anew for
these shapes; the empty step was the whole fault).

After the build (`logs/m6_final.txt`, the build that lands), each of the six lines: the
undo position stays 1, the count of edits does not move, the id is the same; the same
object selected, `lastsel` 1, `ui_state` 8; **the same pixel figures** (150, 222, 188, 46
changed by the click, 0 off a fresh redraw); `u` takes the DELETE back. The Delete key
right after the click deletes the shape, as before. The designer's next action, a drag of
the same point: the undo position goes 1 to 2 (before: 2 to 3), the shape is changed
(`L 4 -340 500 ...`, `B 4 -320 580 ...`, `B 4 -300 580 ...` for the side, `P 4 3 -20 490
...`, `A 4 250 550 40 37 90`), and `u` after it gives the shape as saved and keeps the
delete.

**What giving the move up leaves behind: nothing that the wire's arm did not.** After the
click `ui_state` is 8 (the selection bit; no move bit), the constraint is 0 in C and in
Tcl, the move's delta is 0, and no pixel differs from a fresh redraw (no rubber shape, no
point mark). On a sheet with no edit the "changed" mark stays 0 and the count of edits does
not move (`S5` lines). A press, Escape with the button held, the release (`S6` lines, a
line's end and a polygon's point): the Escape gives the move up, the release marks the
shape and makes no step, `u` takes the delete back, no pixel off a fresh redraw. A point
dragged out and back to where it was pressed (`S7` lines): the same, the shape as saved.
Fluid editing off, the shape selected first and its point clicked (`S8` lines): no step.
A read-only sheet (`S9`): nothing asked, the line selected, nothing changed. So nothing
stopped the build for any shape.

**A drawing call that I built first and took out.** The first build of this pass also made
the list of selected objects anew and drew the selection after a give-up (a function
`show_selected_after_give_up()`, called by the four arms), on the thought that the END had
drawn the shape and the give-up would not. Row P4, written to fence it, stayed GREEN with
the call switched off (`chain7.sh`: the display, `ALL PASS (100 checks)`), and the probe on
a build without it gives every one of its lines as with it (`logs/m6_cand.txt` against
`logs/m6_last.txt`, ids aside: no line differs; with the picture after an Escape with the
button held read too, `logs/m6_cand2.txt`): the shape is marked and drawn at the press and
the give-up leaves that. A line no row can turn red is not built: the call is out, and
every run below is of the build without it (`chain8.sh`). The lesson is in
`doc/claude/TEST_LESSONS.md`.

A grab of a shape's point that was turned or flipped goes through the END as before (the
same test as the wire's arm). A move begun with `m` and put down where it was taken is left
as ruled.

**R7, no code.** The issue file's Limits gained the entry "A grabbed end turned or flipped
with NOTHING moved is still an edit" in the ruling's words. I did not measure it again: the
figures are the closing reader's (`q1.tcl`, `q1b.tcl`, the scenario `del-turned-u`). No row
is turned for it.

**R8, left and said.** The issue file's Limits have an entry of their own for it and the
paragraph about `u` names it, the Delete key in both. Row D19's name begins "A LIMIT, NOT A
WISH, PINNED AS MEASURED", and the row now also presses the Delete key right after the `u`
with nothing between: the other wire is the one deleted, the grabbed wire stays (as the
closing reader measured). The open card is the driver's to write (`## Cards`, O2).

**R9, not mine.** `test_undo_move_keep_selection` is not touched (it ran, as one of the
family's 33). The issue file's Open 6 names the road to the kept case in one sentence.

**R10, papers and rows.**

- **The Delete key right after the `u` is pressed before any readout** in every row that
  says so. Each got a staging of its own for the key (`... ; ukey ; del`, then what is left
  is read) and one for the readout of what is selected: the third staging of `wcase` (every
  C, D, M, T, S and X wire row) is two stagings now; rows Y1 to Y24 have four stagings
  where they had two (`u` and the key; `u` and the readout; `u`, the redo and the key; `u`,
  the redo and the readout); U3 and U5; D13 and D14 and D15 to D18 (the key right after the
  gesture, staged apart from the readout). The expected values are the ones of before: no
  row changed its verdict, on the code before this pass either (table below).
- **The receipt above `## The repair pass`** is one account of the item as it is now: the
  head, the table of functions, the cure (the click that is no edit, what `u` leaves
  selected), the paragraph on `u`, the family's table, the callers' table, the rows V, the
  look card, the files, the join, the cards, the decisions, the gaps, finding F2. Tables of
  runs of an earlier hour say so in their heading. The repair pass's section has one
  sentence at its head and one renumbered reference; the rest of it is that pass's record.
- **`## Cards`** holds the `delegated` cards D1 to D4 (asked, chosen, the other options,
  how to undo, the rows that turn back) and the open cards O1 to O4. **The look card's
  first step has its click**, and steps 6 to 11 are the two later passes' looks.
- **`doc/claude/WIRING.md` has one landmine 18** (issue 1740's); this item's is 20, and the
  one reference to it in section 3 and the two in this receipt say 20.
- **The tip of the day**: the item has none of its own. The one question that names the
  grab (`fluid-grab`: "You have to select a wire before you can drag its end", false) is
  still true to the product; no question speaks of the click's undo step. The bank is not
  touched.

### The rows

Added: **L11 to L16** (proc `pcase`: an edit, the click on the shape's point: the undo
position, the id, what is selected; `u`: the wires, what is selected; the next action, the
same point dragged: steps gained, the shape as saved text; that drag and `u`), one each for
the line's end, the two-step, the rectangle's corner, the rectangle's side with fluid
editing on, the polygon's point, the arc's end. **V6 to V11**: the same six in two
processes (an edit, the click, `u`; the session against its log's lines in a fresh xschem,
the order of the wires, the shapes, the devices and the selection as one value). **P4** (a
display): after each of the five clicks the picture is the one a fresh redraw gives and is
not the picture of before the click.

**Red on the code before this pass** (the driver's snapshot of `callback.c` built in the
copy and put back, `mut2.sh`, `logs/mut2_summary.txt`; the rows: `logs/red_before_rows.txt`):

| run | verdict | red |
|---|---|---|
| `--logdir` (the suite before row P4 was added) | `RESULT: 12 FAILED (102 passed)` | L11 to L16, V6 to V11 |
| `--nogui` | `RESULT: 6 FAILED (88 passed)` | L11 to L16 (the V rows need the log) |

L11 to L16 there: the click gained 1 step (0 wanted), `u` after it left the last wire
deleted, and the click with the drag gained 2 steps (1 wanted). V6 to V11 there: the
session's `u` kept the delete and the fresh xschem took it back (alike 0). The restaged
rows (R10) are green there, as they were before the restaging: 102 passed is the repair
pass's whole count. After `mut2.sh` the pass's `callback.c` (the first build's, with the
drawing call that is out now) was put back (`cmp`) and built; `callback.o`, `select.o` and
the binary had the md5 of before it. The six L rows and the six V rows do not read the
window, and the code before this pass is the same file for both builds.

**P4 is not red on any code that exists**, and fences no line of this pass (above): it pins
the ruling's sentence that what is SHOWN after the click stays what it was (five clicks,
the picture against a fresh redraw and against the picture before the click). The rows that
read `xschem selection` cannot see a picture.

### Runs of the last pass

Every start stood behind the guard, one process tree at a time. All the figures here are of
the build that lands (`logs/make_cand.txt`: `make -C src`, serial, rc 0, warning lines
0; md5 `d2c7d45e8d30  src/callback.o 1b4cfb6cfed7  src/select.o f9415728e712  src/xschem`; `chain8.sh`, `logs/chain8_summary.txt`), and the
suite and the fences were run once more after the last edit of the suite's text (two
comments) and of the papers (`chain9.sh`, `logs/chain9_summary.txt`; the binary's md5 there
the same). One log per run: `logs/<tag>_<arm>_<suite>.txt`.
The same runs on the pass's first build (with the drawing call; `chain6.sh`, `chain7.sh`,
tags `L`, `L3`, `X`, `Y`) had the same verdicts.

The suite as it lands (tag `G`):

| run | verdict | skip lines |
|---|---|---|
| `run_suites.sh --nogui` | `PASS ... RESULT: ALL PASS (94 checks)` | 4: P1 to P4 (pixels), S4, W1, G1 to G4 with V1 to V11 (the log is off) |
| `run_suites.sh` (the display, the log off) | `PASS ... RESULT: ALL PASS (100 checks)` | 1: G1 to G4 with V1 to V11 |
| `run_suites.sh --logdir` | `PASS ... RESULT: ALL PASS (115 checks)` | 0 |
| as the whole regression starts it, the display lane (`t1like.sh d`, my copy) | `exit=0 banner_complete=1 banner_died=0 case_failed=0 skiplines=0 startupfiles=0`, `OVERALL: ok (115 checks)`, `RESULT: ALL PASS (115 checks)` | none; its startup folder is empty after |
| the same, the lane without a display (`t1like.sh h`) | `exit=0 banner_complete=1 banner_died=0 case_failed=0 skiplines=4 startupfiles=0`, `OVERALL: ok (94 checks)`, `RESULT: ALL PASS (94 checks)` | the four of `--nogui`; its startup folder is empty after |

**The family's 33 suites**, each suite and each arm one start (the list of the repair pass; tag `F`):

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_undo_move_keep_selection` | PASS: ALL PASS | PASS: ALL PASS | PASS: ALL PASS |
| `test_perform_action_undo` | SKIP: needs a display or Tk, ran nothing (no Tk) | PASS: ALL PASS | PASS: ALL PASS |
| `test_perform_action_redo` | SKIP: needs a display or Tk, ran nothing (no Tk) | PASS: ALL PASS | PASS: ALL PASS |
| `test_placement_preview_doors` | PASS: ALL PASS (210 checks); 2 skip lines | PASS: ALL PASS (212 checks) | PASS: ALL PASS (212 checks) |
| `test_undo_selection` | PASS: ALL PASS | PASS: ALL PASS | PASS: ALL PASS |
| `test_netlist_keeps_selection_1923` | PASS: ALL PASS (146 checks); 6 skip lines | PASS: ALL PASS (159 checks) | PASS: ALL PASS (159 checks) |
| `test_drag_keeps_selection` | SKIP: needs a display or Tk, ran nothing (no X) | PASS: ALL PASS (14 checks) | PASS: ALL PASS (14 checks) |
| `test_connected_drag_keeps_selection_0113` | SKIP: needs a display or Tk, ran nothing (no X) | PASS: ALL PASS (7 checks) | PASS: ALL PASS (7 checks) |
| `test_drag_abort_backup_1716` | PASS: ALL PASS (75 checks) | PASS: ALL PASS (113 checks) | PASS: ALL PASS (114 checks) |
| `test_wire_vertex_grab` | SKIP: needs a display or Tk, ran nothing (no X: test_wire_vertex_grab needs a display); 1 skip line | PASS: ALL PASS (10 checks) | PASS: ALL PASS (10 checks) |
| `test_cadence_drag` | SKIP: needs a display or Tk, ran nothing (no X: test_cadence_drag needs a display); 1 skip line | PASS: ALL PASS (19 checks) | PASS: ALL PASS (19 checks) |
| `test_select_at` | SKIP: needs a display or Tk, ran nothing (no X: test_select_at needs a display); 1 skip line | PASS: ALL PASS (15 checks) | PASS: ALL PASS (15 checks) |
| `test_gesture_end_log` | SKIP: needs a display or Tk, ran nothing (no X: test_gesture_end_log needs a display); 1 skip line | PASS: ALL PASS (32 checks) | PASS: ALL PASS (32 checks) |
| `test_fluid_editing` | SKIP: needs a display or Tk, ran nothing (no X) | PASS: ALL PASS (28 checks) | PASS: ALL PASS (28 checks) |
| `test_log_ends_as_session_2241` | PASS: ALL PASS (10 checks); 1 skip line | PASS: ALL PASS (10 checks); 1 skip line | PASS: ALL PASS (73 checks) |
| `test_log_pickup_and_clicks_2225` | PASS: ALL PASS (5 checks); 1 skip line | PASS: ALL PASS (5 checks); 1 skip line | PASS: ALL PASS (48 checks) |
| `test_select_log_1620` | PASS: ALL PASS (31 checks) | PASS: ALL PASS (34 checks) | PASS: ALL PASS (34 checks) |
| `test_action_pos_2162` | PASS: ALL PASS (86 checks); 8 skip lines | PASS: ALL PASS (97 checks); 3 skip lines | PASS: ALL PASS (99 checks); 1 skip line |
| `test_wire_drag_junction_1740` | PASS: ALL PASS (50 checks); 1 skip line | PASS: ALL PASS (59 checks) | PASS: ALL PASS (59 checks) |
| `test_dblclick_connected_grow` | PASS: ALL PASS (144 checks); 2 skip lines | PASS: ALL PASS (189 checks); 1 skip line | PASS: ALL PASS (193 checks) |
| `test_move_floating_pin_1819` | PASS: ALL PASS; 1 skip line | PASS: ALL PASS | PASS: ALL PASS |
| `test_move_rail_tail_1825` | PASS: ALL PASS; 1 skip line | PASS: ALL PASS | PASS: ALL PASS |
| `test_fluid_rotate_second_drag_0132` | PASS: ALL PASS (11 ok, 0 fail) | PASS: ALL PASS (11 ok, 0 fail) | PASS: ALL PASS (11 ok, 0 fail) |
| `test_selection_dim_1769` | PASS: ALL PASS (34 checks); 3 skip lines | PASS: ALL PASS (92 checks); 2 skip lines | PASS: ALL PASS (94 checks) |
| `test_all_selected_says_2226` | PASS: ALL PASS (1 checks); 1 skip line | PASS: ALL PASS (10 checks); 4 skip lines | PASS: ALL PASS (21 checks) |
| `test_export_view_and_selection_2004` | PASS: ALL PASS (30 checks); 7 skip lines | PASS: ALL PASS (73 checks) | PASS: ALL PASS (73 checks) |
| `test_fluid_capture_1817` | PASS: ALL PASS; 1 skip line | PASS: ALL PASS | PASS: ALL PASS |
| `test_select_same_net_by_label` | SKIP: needs a display or Tk, ran nothing (no X) | PASS: ALL PASS (22 checks); 1 skip line | PASS: ALL PASS (28 checks) |
| `test_shape_draw_gate` | PASS: ALL PASS (422 checks); 1 skip line | PASS: ALL PASS (423 checks) | PASS: ALL PASS (423 checks) |
| `test_selflog_grep_guard` | PASS: ALL PASS (392 checks) | PASS: ALL PASS (392 checks) | PASS: ALL PASS (396 checks) |
| `test_no_untitled_litter` | PASS: ALL PASS (28 checks); 2 skip lines | PASS: ALL PASS (29 checks); 1 skip line | PASS: ALL PASS (29 checks); 1 skip line |
| `test_registered_banner_1626` | PASS: ALL PASS (10 checks) | PASS: ALL PASS (10 checks) | PASS: ALL PASS (10 checks) |
| `test_home_isolation` | PASS: ALL PASS (123 checks) | PASS: ALL PASS (123 checks) | PASS: ALL PASS (123 checks) |

- Not-PASS lines of the family: none. Where a cell says `SKIP`, the suite needs a display or Tk
  and ran nothing on that arm (its own word).
- **Twenty more suites on `--logdir`** (tag `FX`), because this pass changed what the release
  of a grab does for a line, a rectangle, a polygon and an arc: the closing reader's 16
  (they read the changed C files as text or give a move up) and four that grab or undo a
  shape (`test_pin_at_1724`, `test_way_up_short_form_2042`, `test_scripted_shape_undo`,
  `test_cadence_stretch_move`): all `PASS`.
- **Nine more on `--logdir`** (tag `FY`) that hold a shape, a click and an undo and are in
  none of the lists above (`test_sod_rect_toggle_1907`, `test_sod_rect_1902`,
  `test_paste_modify_flag_0244`, `test_undo_snapshot_checked_1973`,
  `test_pin_names_stay_on_a_symbol_sheet_2046`, `test_placement_wire_gate`,
  `test_statusmsg_hold_0248`, `test_wave_subwindows`, `test_wave_axis_zoom`): `PASS`, but `test_placement_wire_gate`, which says `SKIP` on that arm (it needs `--nogui`) and ran nothing; on `--nogui` it is `PASS ... RESULT: ALL PASS (189 checks)`.
- The fences without a display (tag `G`), run after the last edit of the papers and of the suite:
  `test_issue_stamp` `PASS ... RESULT: ALL PASS (102 checks)`; `test_no_untitled_litter` `PASS ... RESULT: ALL PASS (28 checks)`;
  `test_selflog_grep_guard` `PASS ... RESULT: ALL PASS (392 checks)`; `test_registered_banner_1626` `PASS ... RESULT: ALL PASS (10 checks)`;
  `test_home_isolation` `PASS ... RESULT: ALL PASS (123 checks)`;
  `test_startup_quiz` `FAIL ... RESULT: 1 FAILED (734 passed)`: `FAIL: A8 no one topic has more than 6 questions (most: 7) -> {0} (exp {1}) : FAIL`, the row
  that is red in the copy's base (the bank and the quiz suite are not touched: `git diff
  --quiet HEAD -- src/startup_quiz_bank.tcl tests/headless/test_startup_quiz.tcl` answers 0).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13we`: terminators: 2 (want 2);hcases: 523 entries, last=headless/test_no_untitled_litter, dups=0;dcases: 503 entries, last=headless/test_no_untitled_litter, dups=0;quiz: complete=1 questions=538 dups=;stray entries outside the lists: 0; (the lists are not touched by the pass).
- Not run, by the rules: `test_t1_display_arm`, the whole regression.

### The user's start line

The look card typed from its first line in the user's start line (`uf/ufstart.sh`, the
closing reader's, with my folder's paths: a scratch copy of the workarea, a copy of the
user's settings, real pointer places, keys sent to the window that holds the keyboard;
`uf/uf3.tcl` with three steps of mine for the line), on the build that lands, at 1920x1080
and 1366x768 (`uf/logs/f1920.txt`, `uf/logs/f1366.txt`; the same on the pass's first build,
`c1920.txt`, `c1366.txt`: no line differs but the clock and the log's name):

- at the start the Library Manager holds the keyboard and a `w` typed then starts no wire;
  after one click on an empty place of the sheet the keyboard is in the drawing area (the
  card's step 1 has that click);
- steps 2 to 5 as the card says (the click selects the first wire, Delete deletes it, `u`
  brings it back, the drag makes it longer and selected, Delete deletes it);
- step 6: after each `u` nothing is selected; step 7 (the drag again, `u`, Delete with
  nothing between): `ui_state` after the `u` is 0, nothing is deleted, the three wires stand;
- step 8 (a click on the free left end of the second wire, `u`): the third wire, the last
  edit that stood, is taken back and the clicked wire is the one selected; step 9: Delete
  deletes the clicked wire and no other;
- step 10 (Shift-L, two clicks, Escape twice): one line more, the undo position goes 3 to 4;
  a click on its left end: something is selected, the undo position stays 4; step 11 (`u`):
  the line is taken back, the undo position is 3;
- at 1920x1080 the pictures: the click on the wire's end changes 262 pixels and none differs
  from a fresh redraw; the drag 288 and none; the click on the line's end 262 and none. At
  1366x768 `xschem window_snapshot` holds no capture (the user's window is taller than
  that screen), as both readers found;
- no key went to another window after the first click on the sheet; the bench file's md5 is
  the tree's after the exit; no `~` file in the scratch workarea.

**The closing reader's two-process probes on the build that lands** (`q5_rec.tcl`,
`q5_rep.tcl`, `q5b_rec.tcl`, `q5b_rep.tcl`, copies with my paths; `logs/q5_rep_final.txt`,
`logs/q5b_rep_final.txt`): all fifteen scenarios `sheet-and-selection: ALIKE`, the order of
the wire list alike: the line's end, the two-step, the rectangle's corner (two places
inside its zone, and with the rectangle selected first), the rectangle's side, the
polygon's point, the arc's end, and those that were alike before (the wire's end, a press
on the rectangle's very corner point, the `m` move put down, a select alone, the shared
end). In the reader's run on the repair pass the line's end, the two-step, the polygon's
point, the arc's end and the four of the rectangle in `q5b` differed.

### What I did not do or measure

- **R7's figures** (a turn with nothing moved) and **the Limits' sentences on a DRAG** (the
  names of unnamed nets, the selection lost when a selected wire follows a drag) are not
  measured again by me in this pass.
- **A rectangle, a polygon and an arc are not on the look card** and were not typed in the
  user's start; a line is (steps 10 and 11). Their rows run on the suite's bench with the
  user's settings.
- **A grab of a shape's point turned or flipped with nothing moved** still makes its empty
  step, as the wire's (the same test). Not measured for the shapes; no row.
- **The click with nothing moved on a shape's point after an Escape with the button held**
  is measured by the probe (`S6` lines) for a line and a polygon and has no row.
- Windows; the look on the user's own screen; a second window.
- `test_t1_display_arm` and the whole regression were not run, by the rules.
- No time was measured (the four arms do less than before at a release that moved nothing).

### Choices left to the driver

1. **The open card O2** (after `u` of a drag that joined two wires the other wire is
   selected and the Delete key deletes it) is the driver's to write, as ruled.
2. **`test_startup_quiz` row A8** is red as received (the copy's base): named, not chased.
3. **Look steps 10 and 11** (a line drawn with Shift-L, a click on its end, `u`) are new on
   the card: keep them, or leave the shapes to the suite's rows.

### About my own runs (the last pass)

- Every start of xschem, of a suite and of `make` stood behind
  `sh /home/analog/gbs15/R13/ok_to_run.sh && nice -n 15 ionice -c 3`, one process tree at a
  time (the probe and the build by hand, then `mut2.sh`, `chain6.sh`, `chain7.sh` begun by
  `after6.sh` when `chain6.sh` had ended (`after6.sh` starts nothing itself and its wait is
  bounded), the candidate build and its probe by hand, `chain8.sh`, `chain9.sh`; my own
  waits were counted loops under `timeout`), with `env -u DISPLAY
  AUDIT_DISPLAY=private` and `TMPDIR=/home/analog/t13/wep`, through
  `tests/headless/run_suites.sh`, `tests/headless/gated_xschem.sh` (`timeout 400` on the
  start), my copy of `t1like.sh` (`timeout --kill-after=20 400`) and `uf/ufstart.sh`
  (`timeout 200`). Nothing ran on the user's screen. No `kill`, `pkill` or `killall`; no
  sub-agent; nothing committed; nothing written outside the copy, my folder and
  `/home/analog/t13/wep`. I took no snapshot of the copy; to build the code before this pass
  I read the driver's `/home/analog/gbs15/R13/snap_WE2/src/callback.c`.
- **Builds**: `make -C src`, serial, six, each rc 0 with no warning line: the pass's first
  build (with the drawing call); the code before this pass and that build again
  (`mut2.sh`); the drawing call switched off and that build again (`chain7.sh`; after each
  "again" `cmp` finds the kept file and the objects have the md5 of the first build); the
  build that lands, without the call (`logs/make_cand.txt`). `chain8.sh` and `chain9.sh`
  ran on that last one; its `callback.c` is `keep/callback.c`, the one with the call
  `keep/callback_with_drawing_call.c`.
- **Waits**: the guard held six starts, 5881 seconds in all (its own lines: 60 and 60 for
  the load in `chain6.sh`; 5161 from 21:10:30 to 22:36:31, the load and then the hold that
  stood from 21:12:16 to about 22:35:30; 180 in `chain7.sh`, 60 and 360 in `chain8.sh`, the
  load). While they lasted I wrote rows, papers and the probe's additions and started
  nothing round the guard.
- **No start of mine timed out or died**: every probe's exit is 0 (21 starts, the slip below
  among them), every suite's rc is 0, or 1 for the four red runs that are said (the two on
  the code before this pass, `test_startup_quiz` twice); no log of mine holds `WATCHDOG`,
  `FATAL` or `TIMEOUT`.
- **A slip of mine, with no effect on a tree**: the first start of `m6.tcl` named the probe
  by a relative path; xschem started, found no such file and ended (`couldn't read file
  "m6.tcl"`, exit 0, nothing run). Started again by its full path.
- **The reader's probes and the user's start**: copies of the closing reader's `p3lib.tcl`,
  `q5lib.tcl`, `q5blib.tcl`, `q5_rec.tcl`, `q5_rep.tcl`, `q5b_rec.tcl`, `q5b_rep.tcl`,
  `uf/uf3.tcl`, `uf/ufstart.sh`, `uf/runsh.sh` with my folder's paths; nothing was written
  in the reader's folder.
- **`/tmp/Xschem.log*`**: the newest is stamped `12 14:56:35` at my start and `12 14:56:35` at my end; no
  start of mine wrote there (the four user-form starts wrote their session logs into
  `/home/analog/t13/wep`; removed by their full paths). I read the stamp first at 21:27, not
  at my start; it is the one both readers and the repair pass give.
- **`/tmp/xschem_emergencysave_*`**: I removed none.
- **Autosave files**: `find` counts 0 `*~.sch` or `*~.sym` in the copy and in
  `/home/analog/g13web` (outside `tests/headless/.scratch`) at my end.
- `/home/analog/t13/wep` is empty at the end; `tests/headless/.scratch` of the copy is empty.
- Scratch in my folder: `uf/wa.after` (the tree's `sky130A` with two links to the tree's
  `src` and `xschem_libs_newsym`) was made by the first user-form start and removed after
  the fourth, the links first, by full paths; `uf/home.c1920`, `uf/home.c1366`, `uf/home.f1920` and
  `uf/home.f1366` (copies of `/home/analog/gbs15/R10/A/home0`) stay for the logs' reader; `keep/` holds the pass's
  two `callback.c` (above) and the receipt as it was before this pass; `cand/` the file of
  the build that lands as it was first cut out.
