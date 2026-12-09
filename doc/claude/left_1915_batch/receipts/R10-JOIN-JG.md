# R10-JOIN-JG: undo, where items G, H and A meet (and B's clear), issues 2045, 2047, 2048, 2049, 2007, 2028, 2005, 2031

Tenth round, join J_GHA (+B), 9 December 2026, 12:35 to 12:59 by `date`. Copy
`/home/analog/g10z3`, a linked worktree at the merge copy's head `7dc694c5f`. Probes and logs:
`/home/analog/gbs15/R10/JG/` (`p1.tcl`, `p2.tcl`, `p3.tcl` the probes; `logs/` what they and
the suites printed; `runs.sh`, `two.sh`, `before.sh`, `after.sh` the load-guarded runners).
No new issue number: the join belongs to the issues it joins.

## What met

1. **The `undo` arm of `run_core()` (`src/scheduler.c`), G and H.** Read whole against the
   form of `/home/analog/gbs15/driver/verify10_H.md` and of H's receipt (`## Join with G and
   A`): the merged text IS that form, line for line. G's `if/else` block with its returns
   (`leave_shape_draw_for()`, `wire_run_step()`, `undo_gives_up_wire_or_waiting()`,
   `undo_gives_up_gesture()`, `leave_placement_for()`), then
   `if((redo == 0 || redo == 1) && undo_park_other_level(...)) return TCL_OK;`, then
   `if(redo == 0) undo_park_say();`, then the pop. The `redo` arm ends `wire_run_step(1)`,
   `undo_gives_up_gesture("Redo")`, `undo_park_other_level("Redo")`, the pop. No difference
   in order or in a guard: nothing to move. A changes nothing in either arm.
2. **`clear_schematic()` (`src/actions.c`), B and H.** B's `last_sheet_given_up()` stands at
   the end of the arm of a clear that happened, after the clear; it is the undo's own delete
   (`delete_undo()` / `mem_delete_undo()`), whose first call `undo_park_drop_all()`
   (`src/save.c`) takes H's note of issue 2048 off and gives up every list put aside. The two
   close arms of `xschem exit` keep their own call after `clear_schematic(0, 0)`.
3. **`undo_park_back()` (`src/save.c`, H) and `wire_run_step()` (`src/actions.c`, issue 2007,
   which G widened to a run of line pieces).** THE ONE FAULT OF THE JOIN, cured here: below.
4. **`tests/headless/test_paste_in_hand_writes_nothing_2005.tcl`, H and A.** Rows J11 and J15
   (H) and V2 (A) stand and pass on both arms (read by name in the raw output).

## What was wrong together, and the change

**A run's note taken for the list of the sheet above.** A wire or a line begun in a block
stays in hand across the way up (older: after `xschem go_back` the bit `STARTWIRE` /
`STARTLINE` is still set when nothing is selected). The run of pieces it put down below noted
the undo list by two numbers (`wire_run_cur`, `wire_run_head`). Issue 2047 (H, this round)
gives the list of the sheet above back after an edit below that was answered `No`. When that
list reads the same two numbers (as many steps on the bench as the run had noted below),
`wire_run_step()` took it for the run's own list:

- the steps: two Deletes on the bench; down into the block; Shift-L and three clicks (two
  pieces, the line still on the pointer); the way up, `No`; `u`.
- before the join's change: `u` brought the last deleted device back and the line stayed in
  hand; the next `u` brought the other one back, the line still in hand; the third `u` gave
  the line up. The same with a wire (`w`). With Shift-u after a run stepped back below, a
  step of the bench was made again by the run's note. Both undo kinds, both arms.
- before this round it could not happen: pieces below were an edit below, and the list above
  was emptied at every such way up.
- nothing was lost: the steps were the bench's own, on the bench's own sheet, and Shift-u
  made them again. Not the HIGH of the brief (no sheet of another level, no list emptied).

**The change** (one place, fail safe): `undo_park_back()` starts the run's note anew where it
gives a list back to the window (`wire_run_n = wire_run_top = 0`, the start at `nl_x1/nl_y1`,
`wire_run_cur/head` = the list that came back), the same three lines `wire_run_step()` uses
for a run it cannot step. `u` then finds no run to step and
`undo_gives_up_wire_or_waiting()` gives the wire or the line up; the next `u` takes the last
edit of the sheet above back. A list that does not come back is empty, and a note with a
piece in it never reads an empty list: nothing to do there. No other function is changed.

## Rows, and how each was seen red

All in the items' existing suites; both undo kinds each.

| row | suite | what it holds | seen red |
|---|---|---|---|
| J-1, J-2, J-3 (disk, memory) | `test_u_gives_up_a_line_or_a_shape_2045` | THE ORDER ROW: a Delete, a look with a change saved below, then Shift-L and a click (G's helper `begin`), the menu's form `xschem line gui` waiting for its first click, a rectangle begun; `u`: G's word in the status line, the Command window is told nothing of issue 2048, the log's line is G's comment; `u` again: the sentence of issue 2048 (status line, and once in the Command window), the log's line is `xschem undo`; the Delete stays | on a build with H's two calls moved in front of G's first return (`logs/mutant_raw_*`): red with a display and with `--logdir` (the Command window was told the sentence by the press that gave the line up: 1 where 0), both kinds. NOT red there without a display (nothing is told to the Command window and G's word is written last): the suite's comment and a point in `TEST_LESSONS.md` say so |
| J-4 (disk, memory) | the same | a look that changed nothing: `u` gives the line up, the next `u` takes the Delete back and says nothing of 2048 | a guard (green on the merged code and on that build) |
| J-5, J-6 (disk, memory) | the same | the run's note, with a line and with a wire: two Deletes, a run of two pieces below with the thing still in hand, up, `No`; `u` gives it up and takes no Delete back; `u` again takes the last Delete back | on the merged code as it stood (`logs/merged_raw_*`): `{1 0 1} {1 1 1}` where `{0 0 0} {0 0 1}`, on all three arms, both kinds; green after the change |
| H-2048 J1 (disk, memory) | `test_u_says_why_after_a_way_up_2048` | an untitled sheet with a block and one edit, down, an edit saved below, up: `u` says the sentence; File > New (the clear): `u` on the new untitled sheet says nothing | on a build with `last_sheet_given_up()` taken out of `clear_schematic()` (`logs/mutant_raw_*2048*`): the sentence on the new sheet, all three arms, both kinds |
| H-2048 J2 (disk, memory) | the same | nothing named `untitled` is left in the startup folder by J1 (it edits an untitled sheet with the autosave on) | a guard |

No row of an item was turned; none was deleted.

## The roads driven (probes, facts only)

`p1.tcl` (25 roads), `p2.tcl` (7), `p3.tcl` (9, a display), each with the undo on disk and in
memory; `p1` and `p2` on both arms. The two kinds gave the same rows everywhere (the count of
undo folders and the pointer's place apart); the two arms differ only where a question is
asked with a display. Keys by `xschem callback` with the user's settings (`u`, Shift-u,
Shift-L, `w`, `r`, Ctrl-c, Ctrl-v, `m`), doors by command (`xschem descend`, `xschem
go_back`), by the form's proc (`hi_descend_current`) and by the File menu's own entry.

- **`u` with a line or a shape begun right after a look.** List kept: the line is given up,
  the Delete stays; `u` takes it back; Shift-u makes it again. List given up: the line (or
  the rectangle) is given up with its word and nothing of 2048 is said; the next `u` says the
  sentence, true. A run of two pieces after a kept look: `u`, `u` step it, the third gives
  the line up, the fourth takes the Delete back. A run on the bench, then down and up with
  the line begun: the list is kept, the pieces and the Delete walk back in order. One piece
  after a given-up look: `u` takes it back, `u` gives the line up, the next `u` says nothing
  (a step was put on the list since: H's rule, row S5 of the 2048 suite).
- **`u` with a thing in hand right after the way up.** A copy (Ctrl-c, Ctrl-v) or a symbol in
  hand after a kept look: `u` gives it up (`pending paste abandoned` / `pending placement
  abandoned`), the next `u` takes the Delete back; after a given-up look the next `u` says
  the sentence. The copy in hand is in no autosave file (two resistors in `tb~.sch`, three on
  the sheet). A copy in hand AT the way down: it is gone after the way up, `u` takes the
  Delete back (one step, issue 2049); with an edit saved below `u` says the sentence. A copy
  in hand IN the block, the way up: nothing asked (it is no edit), the bench's list is kept.
  A move under way in the block, up, `No`: kept. A copy in hand in an EDITED block, up, `Yes`
  (A's save): the block's file has the edit and not the copy, the bench's list is given up
  and the sentence is true.
- **`Clear Schematic` while a list is put aside for the level above.** `xschem clear force`,
  `xschem clear schematic`, the menu's entry File > `Clear Schematic` (answers `No`, `Yes`,
  `Cancel`; with the block edited too: two questions) and two levels down: after a clear that
  happened the window is an empty `untitled.sch` at the top level (every clear resets the
  level: there is no way up left), `u`, `u`, Shift-u change nothing and say nothing, no undo
  folder is left, an edit made on the new sheet is taken back by one `u` and no further `u`
  reaches the cleared sheets. `Cancel`: nothing is cleared, the window stays in the block,
  and after the way up `u` takes the bench's Delete back (the list was NOT emptied). With a
  run of line pieces in hand at the clear: `u` on the new sheet does nothing.
- **A typed `xschem clear schematic` inside a block** (the typed mark, a display): asked
  about the bench; `No`, `Yes` as the menu's; `Cancel` keeps the window in the block and the
  bench's list. Without a display nothing is asked (as B has it) and the clear happens.
- **A script's quiet way down with a run in hand** (`xschem descend -inst x1 0`): the bit of
  the wire or line is gone below; `u` and Shift-u there are refused with issue 2047's
  sentence (`... the undo list in this window is of a sheet above`), three times over, no
  autosave file of the block is written; back up the run's pieces walk as the bench's own.
  So `wire_run_step()`, which stands BEFORE `undo_park_other_level()` in both arms, did not
  pop a list of another level on any road driven.

Is an edit lost: no. Is a step undone that the user did not make: only the fault above
(cured). Is a sentence said that is not true: no.

## What ran

Before any change (the merged code): every suite of G, H, A and B on the arms it is
registered for, 19 without a display, 18 with one, 4 with `--logdir`: 41 runs, all `PASS`
(`logs/sum_before.txt`).
After: the same, with `test_u_steps_a_wire_run_2007` (the run's own suite),
`test_no_untitled_litter`, `test_startup_quiz` on both arms, `test_issue_stamp`,
`test_home_isolation`, and five with `--logdir`: 24 without a display, 21 with one, 5 with `--logdir`: 50 runs, all `PASS`
(`logs/sum_after.txt`).
`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10z3`: `quiz: complete=1`, no duplicate in either list, both lists end with `test_no_untitled_litter`.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
Builds: one of the merged code, one of the two wrong orders (to see rows red; the two sources
were put back with `git checkout`), one of the change. Each a serial `make` at `nice -n 15
ionice -c 3`.
The quiz: no question added (the join ships no feature); every proof line of the undo
questions matches the joined source (`test_startup_quiz`, both arms).

About my own runs: one process tree at a time, every build, suite and probe at `nice -n 15
ionice -c 3` after a read of the load; six waits of 60 s on the load
(`/home/analog/gbs15/R10/JG/logs/waited.txt`); the probes under a memory ceiling of 4 GB.
No schematic of the tree was saved; the fixtures are scratch folders the suites remove.

## What I did not reach

- The user's own form (their start line, their key set, real keys at 1366x768): the keys
  here are `xschem callback` events with the user's settings on a test bench. Confirm card
  JG-C1 has the steps.
- A separate schematic window and two tabs; a replay through Tools > `Replay action log...`.
- The full regression (the driver's).
- The three shapes of a script's quiet ways that H's Limits name (rows E2, E3, E4 of the
  second reader): not the join's, not changed.

## Confirm cards

- **JG-C1: after the way up, `u` with a wire or a line begun in the block gives it up and
  takes nothing back.** Built (the fail-safe cure above). Steps: a bench with a block; delete
  two devices; go down into the block; Shift-L (or `w`) and three clicks, the line still on
  the pointer; the way up, `No`; `u`. Now: the line is given up (`Undo: in-progress line
  abandoned`), both devices stay deleted; `u` again brings the last one back. Before: the
  first `u` brought a device back and the line stayed on the pointer.

## Open cards

- **JG-O1: a wire or a line begun in a block stays in hand across the way up** (older, not
  changed; measured: `ui_state` 1 or 4 after `xschem go_back`, nothing selected). Options:
  as it is (the next `u` or Escape gives it up); or the way up gives it up with one sentence,
  as a save and a netlist give up a move (issue 2028). Recommendation: give it up at the way
  up; it is a start point of another sheet.
- **JG-O2: Shift-u on the sheet above with such a line in hand makes a step again and keeps
  the line in hand** (measured, probe row Q6). This is Open 1 of issue 2045 (`U` with a line
  begun is not changed), met on one more road; no new decision.
