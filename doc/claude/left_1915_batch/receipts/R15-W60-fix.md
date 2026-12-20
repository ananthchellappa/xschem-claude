# R15-W60: issue 2360, a pin that left its net by the move with its wires is said

Brief: `/home/analog/gbs15/R15/prompts/W60.md`. Copy: `/home/analog/g15w60` (a linked
worktree at `5d12db5a0`, nothing committed). The landed code beside it:
`/home/analog/g15lk` (`d6c1d0154`; only started, nothing changed there). Records:
`/home/analog/gbs15/R15/W60/p1/` (`logs/`, `before/`, `pass.diff`).

## What is built

`src/move.c`, in the END's verdict only:

- `fluid_own_parted(char **who)`: how many pins the gesture's own change left on another
  net, and the first of them as `pin Z of b9 (it was on XZ)`. It reads the START picture,
  the START picture with the gesture's own change made (`fluid_g.own_id`, issue 2355's
  `fluid_own_partition()`), the END's partition and the END's node names. Called from
  `fluid_check_move_invariants()` beside `fluid_lost_free_ends()`, before the START
  snapshot is freed.
- `fluid_parted_said(int parted, const char *who)`: the Command window's line (`ciw_echo`)
  and the status line's short form (`xschem::short_say`), called from the arm of
  `move_objects()` END that KEEPS the move, beside the sentence of a drawn wire that a
  move took. With no display nothing is said.
- `fluid_last_move_pins_left`: written in `fluid_check_move_invariants()` at every END of
  a move where fluid editing is on, and written 0 in the arm that refuses (the sheet is
  back).

No pass of the END that lays or removes copper is touched; the verdict is not touched;
`fluid_move_said()` (the refusals' sentences) is not touched.

The two sentences as the screen had them after the first cut (rows S1, P1, P2: the block
`b9` whose pin Z has the label XZ on it); the ending after "adds none." was changed by
the second pass, see "Second pass" below:

    move made, and 1 pin left its net: pin Z of b9 (it was on XZ). This move takes the wires along and adds none. Undo, then try a plain drag, or another distance, or move it without its wires (Edit > Move objects: the wires stay where they are)

    Move made: a pin left its net; see the Command window

Beside the code: the suite `tests/headless/test_a_pin_that_left_its_net_is_said_2360.tcl`
(in both lists of `tests/run_regression.tcl`), issue 2360's file, issue 2355's file (its
table, Limit 3, Open 3), `doc/claude/WIRING.md` (two passages), one lesson in
`doc/claude/TEST_LESSONS.md`, the tip `drag-that-would-change-the-nets-is-refused`
corrected (its explanation and its proof name the new sentence).

## When it is said: the rule, and the shapes thought through

Looked at: the nets of the START that the gesture's own change parts (a moving pin that
stood on a pin of what stays, no wire on that place). Of them, the pins that are apart
now from a pin they were with across that parting. Counted:

- a net with a name of the designer's at the START: the pin whose net has another name
  now;
- a net with an automatic name: the pin that moved off.

So it is never said where no pin's net changed (a counted pin is apart from a pin it was
with), and never for a pin that kept its net by another road (its name is the same, or it
is not apart). A net label's own pin has the label's name before and after, so the first
rule never counts it: the device's pin is named. Each shape of the brief's stop clause,
and what the rows read:

| shape | row | read |
|---|---|---|
| the block moved off the label on its pin, by five doors and two distances | S1, S2, S3, P1, P2 | said, count 1 |
| the LABEL moved off the pin, its name nowhere else (issue 2355's N3, N4) | S4 | said, the device's pin named, the labels' ending |
| a move of several devices | S5 | one line, count 2, the first pin named |
| a pin that stands on two pins (the label's and a resistor's) | S6 | count 1: the resistor's pin keeps the name |
| a pin put down ON other copper by the designer's own move: another net's label | S7 | said: it left XZ (it is on XW now) |
| the same, put down on a wire of the net it was on | Q1 | not said, every pin on its net |
| a pin on a pin with no label (automatic name), either device moved | S8 | said, the moved device's pin, no net named |
| a turn in place; a flip in place (the block on its label) | S9 | the turn made and said; the flip refused, count 0 |
| a resistor on the block's pin flipped in place: its pins stay where they are | Q6 | made, count 0, not said |
| two labels of different names on one pin (measured: the pin has the first one's name, the second label is on a net of its own by the netlist) | S10 | the block moved off: said, count 1; the second label moved off: made, the pin keeps its name, count 0, not said; the first label moved off: REFUSED by the verdict as it stands ("would short/merge nets": the pin would come onto the other name), count 0 |
| a label whose name has the form of an automatic name (`lab=#net7`) | S11 | the label moved off: said, `pin p of l96`, the labels' ending; the block moved off: said, `pin Z of b9` |
| a label whose name stands elsewhere too: the label moved off (refused), the block moved off (made) | Q5 | refused: count 0, not said; made: said, the other pin of that name not counted |
| a label at the end of a wire that reaches the pin | Q1 | not said |
| the block and the label carried together; a second label of the same name goes along | Q1 | not said |
| the armed moves, the move without its wires | Q2 | count 0, not said |
| a refusal | Q3 | its own sentence, count 0 |
| a copy | Q4 | no END of a move: the count not written, nothing said |

Measured beside the rows (`probe_s10.tcl`, `logs/probe_s10.out`): a resistor on the
block's pin turned by 180 degrees in place (`xschem move_objects 0 0 2 0 local stretch`):
its pin P leaves the block's pin and its pin M comes down on it: made, count 1, `pin P of
r8`; a move of 0 0: nothing, count 0.

Nothing of the stop clause was met: the sentence is triggered by the END's own pictures,
no row of another suite turned, and no pass that lays or removes copper has a new line.

## The suite, red first

1. On my copy BEFORE the change (binary `0a995e03451b`, the suite's first form): no
   display 9 of 12 rows red, session log 12 of 15 red (every S row, Q1 to Q3, P1, P2;
   green: Q4 and the two fixture rows). The count read -1 (not written) and nothing was
   said; every scene was otherwise as the rows expect (`logs/old_nogui.out`, `logs/old_logdir.out`).
2. The final suite on the LANDED code (`/home/analog/g15lk`, started through
   `/home/analog/gbs15/R15/B/p6/xs_before.sh`): `[no display | display | session log]`
   15 | 18 | 18 rows red of 18 | 21 | 21 (green: Q4 and the two fixture rows)
   (`logs/h60landed_*.out`).
3. Row S11 on my own binary before its cure (`edba41a27a59`, the first cut, which left a
   net label's own pin out of the count): red on the two arms run (no display, session
   log): the label `#net7` moved off the pin was made with the count 0 and nothing said
   (`logs/g60old_*.out`). The cure takes one condition OUT of `fluid_own_parted()`.
4. Row S10's first form (written while the guard held, never run before) was red on my
   own binary for the ROW's premise, not for the code: it took the two labels for one
   net. The probe measured the scene (table above) and the row reads that now. Nothing
   in the code was changed for it.

Mutants (a scratch build of the final `move.c` with one change, session log arm;
`mutate.py`, `logs/hm*_new.out`; the scratch build and its binaries are removed):

| the change | rows that turn |
|---|---|
| the name rule out (every pin that is apart is counted) | 14 of 21: S1 to S11, Q5 and the two real-keys rows |
| the count's reset at a refusal out | S10, Q3, Q5 |
| the test "apart now" out | Q6 |

## The suites after the change (binary `0523270360b1`; `[no display | display | session log]`)

| suite | result |
|---|---|
| `test_a_pin_that_left_its_net_is_said_2360` | 18 | 21 | 21 ALL PASS |
| `test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355` | 29 | 32 | 34 ALL PASS |
| `test_a_drag_never_changes_the_nets_unsaid_2352` | 27 | 37 | 40 ALL PASS |
| `test_a_waiting_move_takes_the_wires_of_its_pick_2357` | 44 | 54 | 64 ALL PASS |
| `test_drag_abort_backup_1716` (V5, V6 keep their results) | 75 | 113 | 114 ALL PASS |
| `test_startup_quiz` | 839 | 924 | 924 ALL PASS |

No row of these suites counts the lines of the Command window at such a move, and none
was turned. The counts of the four neighbour suites are the ones they had before the
change.

The suites that move by this door (found by grep over `tests/headless/*.tcl` for
`stretch` beside `move_objects` and for the door's procs: `door_suites.txt`, 36 names, of
which the four above and this one are in the table). The other 32, each once on the final
binary, with the session log except the six that are registered without a display only
(`test_drag_tclvar_reads`, `test_label_ride`, `test_label_ride_net_1831`,
`test_label_strand_oracle`, `test_move_landing_guard`, `test_wire_split`):
**32 PASS, 0 other** (`logs/doors3.txt`; the same 32 passed on the first cut's binary, `logs/doors.txt`).

    test_ase_replay_starts_no_simulation_2257 test_ase_run_entries_write_run_line_2194
    test_drag_tclvar_reads test_draw_key_gives_up_a_move_2259 test_fluid_bodyshove_guards_0132
    test_fluid_capture_1817 test_fluid_ortho_ctrl1_shove_0132 test_fluid_ortho_second_drag_0132
    test_fluid_rotate_body_route_0130 test_fluid_rotate_second_drag_0132
    test_given_up_doors_leave_comment_2192 test_label_ride test_label_ride_net_1831
    test_label_strand_oracle test_log_ends_as_session_2241 test_log_pickup_and_clicks_2225
    test_move_floating_pin_1819 test_move_landing_1822_1824 test_move_landing_guard
    test_move_rail_tail_1825 test_new_tab_door_writes_its_line_2171
    test_paste_gives_up_a_move_2286 test_paste_modify_flag_0244 test_pins_size_keys_2284
    test_put_down_selects_2303 test_replay_door_asks_once_over_unsaved_work_2240
    test_replay_door_writes_its_file_2294 test_stretch_wait_given_up_2285
    test_text_after_stretch_key_twice_2262 test_undo_move_keep_selection
    test_wire_drag_junction_1740 test_wire_split

Closing checks: `test_issue_stamp` ALL PASS (102 checks); `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
`check_lists.tcl /home/analog/g15w60`: terminators 2 (want 2), no duplicate, no stray
entry, the quiz bank complete; `make -q -C src` 0, binary `0523270360b1`, `make` rc 0
with no warning (`logs/chain3.txt`, `build_g2.txt`). No label of a pass or a role in the
added lines of `src/move.c`, `doc/claude/WIRING.md`, the bank, or in the suite. The
scratch build of the mutants and its binaries are removed; `/home/analog/t15/w60` is
empty; no process of mine is left; no `untitled*` file in the copy.

## Choices I made that the brief does not spell out

1. The variable's name: `fluid_last_move_pins_left`.
2. The counting rule above: by the net's NAME now where the net had a name of the
   designer's, by the pin that moved off where the name was automatic.
3. With several pins ONE line with the number and the first pin (issue 2360's Open 2).
4. The status line's words: `Move made: a pin left its net` (the short form of a refusal
   is `Move refused: it would change the nets`).
5. The ending after "Undo, then" is the refusal's ending with its first word in lower
   case (`try a plain drag, ...`; `try to move it without its wires ...` where all that
   was picked is net labels).
6. A net label's own pin is named in one shape only, a label whose name has the form of an
   automatic name (row S11). The first cut left a label's pin out by a test of its own
   and said nothing in that shape; the cure removed the test.
7. No new tip: the topic `Wires on a dragged device` holds six. The tip
   `drag-that-would-change-the-nets-is-refused` said that Control-M is refused where a
   pin would leave its net; it is corrected and its proof reads the new sentence in
   `src/move.c`.
8. Issue 2355's Open 3 keeps its first choice in the text and says the change under it.

## Gaps I know of

- With two labels of different names on one pin, the label the pin has its name from
  cannot be moved off by this door: the verdict refuses it ("would short/merge nets").
  That is the verdict as it stands (issue 2355), measured here and held by row S10; not
  changed.
- The line names the first pin only; the others are in the number.
- `fluid_enforce_invariants` off: not driven. The count is written by the same call
  there; a pin that leaves its net another way is in `fluid_last_move_net_change`.

## What was not driven in the user's form, door by door

- The Edit menu's entry: by the entry's own command (row S2), not by a real pointer on
  the menu.
- The key `m` (the other key set, `enable_stretch` on): by the suite's key event (row
  S1), not by a real key. Control-Shift-M is an armed move: its typed line (`kissing
  stretch`) is in row Q2, its key was not pressed. Real keys and a real pointer: Control-M with nothing picked and with the
  block picked first (rows P1, P2).
- The Command palette's entry, a second window or tab, a vectored instance, a sheet of a
  real design: not driven.
- The whole regression was not run (the brief's bound).
- `doc/claude/WIRING.md` was read by its passages on the END's verdict and the gesture's
  own change in this task (whole in the tasks before it, issues 2355 and 2357).

## Findings

None of weight. For the record:

### F1 low: the first label of two on one pin cannot be moved off by Control-M

See "Gaps". A refusal with its own sentence; whether that shape should be made and said
is issue 2355's question, not this item's.

## What the driver must decide

- Nothing blocks. Issue 2360's Open 1 (made and said, not refused) is the driver's own
  choice and stays the user's question; Open 2 (the first pin and the number) is mine.

## Clock

First `date` 18:24:43, the last 20:36 (19 December 2026). The guard held me 5640 s:
5520 s from 18:34:03 (a HOLD for a whole regression) and 120 s at 20:21 (load). Own work
by the clock less the guard: 37 minutes of the 90, the closing chains' run time included;
while the guard held I read and wrote (the suite's later rows, the papers), as the brief
asks. No second HOLD stood while I worked.

## Cards

- Issue 2360: built. The move that takes its wires along and adds none is made as before
  and says one line in the Command window and a short one in the status line where it
  left a pin on another net; a script reads `fluid_last_move_pins_left`. Open for the
  user: said, or not said, or refused (issue 2360's Open 1, issue 2355's Open 3).
- The tip `drag-that-would-change-the-nets-is-refused` is corrected; no new tip.

## Second pass: the repair after the second reading (19 December 2026)

Brief: `/home/analog/gbs15/R15/prompts/W60r.md`; the reading:
`/home/analog/gbs15/driver/read15_W60.md`; the driver's choices:
`/home/analog/gbs15/R15/rulings15_W60.md`. Records: `/home/analog/gbs15/R15/W60/p2/`
(`before/`: the files as they stood; `pass.diff`: this pass alone; `logs/`). Nothing
committed. `/home/analog/g15lk` was not started in this pass.

### What is built

`src/move.c`, the item's two functions and one flag of `move_objects()`; no pass that lays
or removes copper, no verdict, nothing of `fluid_move_said()`:

- **The ending** (`fluid_parted_said()`). After "This move takes the wires along and adds
  none." one of three, letter for letter:
  - `Undo, then try a plain drag: it lays the wire that keeps the pin on its net`
  - where all that was picked is net labels: `Undo, then try a plain drag of the label: it
    lays the wire that keeps the pin on its net`
  - where a plain drag is not that move: `Undo brings it back`.
- **Where a plain drag lays no wire** (found in the code, each driven by a row):
  1. the move turned or flipped what was picked (`xctx->move_rot`, `xctx->move_flip`,
     noted at the END as `enf_turned`): rows S9 (a turn in place), the reader's S34;
  2. the keys that are not the Cadence ones (`cadence_compat` off): a drag of the button
     moves what is picked only with `intuitive_interface` on, and takes the wires along
     (and lays the wire, `connect_by_kissing()`) only with `enable_stretch` on (the
     button-press arm of `callback()`): row C3, four settings.
  Not such a place, by the code: a picked net label gets its wire from
  `connect_by_kissing()` where it stands on a device's pin
  (`label_on_bare_device_pin()`), which is where the sentence comes for a label; a label
  that stands on another label's pin alone gets none, and there no pin is counted (each
  label's pin keeps its own name). That last shape was reasoned, not driven.
- **A no-connect marker is no company** (`fluid_own_parted()`): the pins of instances
  whose symbol type is `noconn` are marked; a marker's own pin is never counted, and a
  pin is "apart" only from a pin that is not a marker's. Rows N1, N2.
- **One short form where the END also took a drawn wire**: `Move made: it took a wire,
  and a pin left its net`; with several pins the short form has the number: `Move made:
  2 pins left their nets` (and `Move made: it took a wire, and 2 pins left their nets`,
  which no row drives). The Command window's two sentences and their order are as
  before. Rows W1, S5.
- **The names**: a pin with no name is `a pin of q1`; a device with no name or an empty
  one is `?`. Rows T1, T2.

The whole sentence now (row C1): `move made, and 1 pin left its net: pin Z of b9 (it was
on XZ). This move takes the wires along and adds none. Undo, then try a plain drag: it
lays the wire that keeps the pin on its net`.

Papers: issue 2360's file (what is built, Limits 7, 8 and 9 new, the Opens as they
were), one sentence of issue 2355's Limit 3, the passage in `doc/claude/WIRING.md`,
the comments above the two functions. The tip
`drag-that-would-change-the-nets-is-refused`: no word of it changed; its proof read a
line of `src/move.c` that is built another way now and reads the new line.

### The stop clause

Not met. The cures change the two texts and, for the marker alone, the count. The sheet,
every pin's net, the verdict and Undo are read by the suite's own rows before and after
(`outcome57`, `nets`, `sheet57`: the same expectations as before this pass in every row
that had them); the session log's lines by the suites run with `--logdir` (below).

### The rows, red first (the files as they stood, binary `0523270360b1`; `logs/old5_*.out`)

`[no display | display | session log]`; nothing is said with no display, so a row that is
red for a text is green there before and after.

| row | what it drives | red first | after |
|---|---|---|---|
| C1 | the device scene: the sentence, Undo, the plain drag's own line (`xschem move_objects 20 0 kissing stretch`): every pin on the net it had, nothing said, the count 0 | display, session log: the ending's words; all else as expected | green on three arms |
| P3 | the same by a real pointer and real keys: Control-M with nothing picked, a click on the block, 20 right, a click; the real key `u`; a plain drag by the real button | display, session log: the ending's words | green (display, session log) |
| C2 | the label scene: the sentence with `a plain drag of the label`, Undo, the plain drag's line with the label picked | display, session log: the ending's words | green on three arms |
| S9 | the turn in place: the ending without advice | display, session log | green |
| C3 | four key settings: the ending with the plain drag (1 0 0; 0 1 1), without advice (0 1 0; 0 0 1) | display, session log: all four by the old ending | green |
| N1 | a resistor's pin on a no-connect marker, the resistor moved, and the marker moved | session log: the count 1 and the sentence, both; the netlist file's line the same | the count 0, nothing said, the line the same; three arms |
| N2 | the pin on a marker AND on a label that stays | the count 1 before and after; red for the ending's words | green |
| W1 | one END that took a drawn wire and parted a pin | session log (the arm with a Command window): the status line held the pin's short form alone | green: both sentences, the wire's first; the one short form |
| T1 | a pin with no name | the text (`pin  of q81`) | `a pin of q81` |
| T2 | a device with an empty name | the text (`pin M of  `) | `pin M of ?` |
| S5 | two pins: the short form with the number | the status line said `a pin` | `Move made: 2 pins left their nets` |

The suite as it is now on `move.c` as it stood before this pass (a scratch build of
`before/src/move.c`, the same binary `0523270360b1`, removed after the runs):
**1 | 21 | 22 rows red of 26 | 30 | 30** (no display: N1 alone, the count; display: the
texts; session log: W1 too). Before that: the first run on the binary itself
(`logs/old2_*.out`, 3 | 21 | 22) had N1, N2 and T2 red for my scenes' names (the case's
sheet already holds `l1` and a first instance); the scenes got names of their own
(`logs/old3_logdir.out`). One try of the scratch build copied `move.c` with its old time,
so `make` built nothing and its three runs (`logs/old4_*.out`) were on the new binary:
green, and no evidence of anything.

Not run in this pass: mutants of the new conditions. Each new condition has a row that
was red without it on the old binary (N1's two halves, W1, S9, C3, T1, T2, S5).

### The suites after the change (binary `d1030031305e`, `make` rc 0, no warning, `make -q` 0; `logs/chain.txt`, `logs/movers.txt`, `logs/chain2.txt`)

| suite | `[no display | display | session log]` |
|---|---|
| `test_a_pin_that_left_its_net_is_said_2360` | 26 | 30 | 30 ALL PASS |
| `test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355` | 29 | 32 | 34 ALL PASS |
| `test_a_waiting_move_takes_the_wires_of_its_pick_2357` | 44 | 54 | 64 ALL PASS |
| `test_a_drag_never_changes_the_nets_unsaid_2352` | 27 | 37 | 40 ALL PASS |
| `test_ase_tran_infotimes_2354` | 89 | 158 | 160 ALL PASS |
| `test_snprintf_fmt_1608`, no display | 48 ALL PASS |
| `test_startup_quiz`, no display | 839 ALL PASS |
| `test_issue_stamp`, no display (after the papers) | 102 ALL PASS |

The movers list `/home/analog/gbs15/R15/B/p5l/movers_reg_k3.txt` with `--logdir`, 118
names, each once: **117 PASS, 1 SKIP, 0 other**. The skip is the suite's own
(`test_placement_wire_gate`: "needs --nogui"). `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl /home/analog/g15w60`: terminators 2
(want 2), no duplicate, no stray entry, the quiz bank complete.

No row of another suite turned. The four neighbour suites have the counts they had
before this pass.

### Choices of mine in this pass

1. The key settings (point 2 of "Where a plain drag lays no wire") are read at the END
   from `cadence_compat`, `enable_stretch` and `xctx->intuitive_interface`, as the
   button-press arm reads them.
2. A turn or a flip DURING the move (the reader's A10) gets the ending without advice
   too: the brief's "turned or flipped what was picked".
3. With a wire taken and several pins the one short form is `Move made: it took a wire,
   and 2 pins left their nets` (no ruling names that text; no row drives it).
4. Row S1's fifth door (the other key set, `enable_stretch` on) expects the ending by
   `xschem get intuitive_interface`; row C3 sets all three and expects each ending
   outright.

### What was not driven in this pass

- The label scene by a real pointer (C2 is by the typed lines; the reader's A16 to A18
  were by a real pointer).
- A turn or flip during the move by a real key with this ending (S9 is the typed turn in
  place).
- The settings of row C3 by a real drag: the row reads the ending, not what a drag does
  there (that is the code of the button-press arm, read).
- Symbols other than `noconn` that have a pin and no netlist line: not measured (the
  issue's Limit 8).
- The whole regression.

### Found beside

- The second reading's O1: a move with its wires of very many picked devices ends the
  program, on the code before this item too. Not this item's; nothing built.

### Clock (second pass)

First `date` 23:35:38 on 19 December 2026, the last 00:12 on 20 December. The guard
did not hold me (every guard line of `p2/logs` says 0 s). About 37 minutes of the 60,
the chains' run time included.

## Cards (second pass)

- Issue 2360's sentence ends with the one thing that keeps the pin on its net (a plain
  drag), or with `Undo brings it back` where a plain drag is not that move; a no-connect
  marker is no company; one short form where the END also took a drawn wire; the two
  names. The user's open point (made and said, not refused) is as it was.

## A last small pass (20 December 2026, after the closing read): papers only

Brief: `/home/analog/gbs15/R15/prompts/W60r2.md`; the closing read:
`/home/analog/gbs15/driver/close15_W60.md` (the repair holds, two small things, both
LOW); the driver's choices: `/home/analog/gbs15/R15/rulings15_W60.md`, points 13 to 16.
Records: `/home/analog/gbs15/R15/W60/p3/` (`before/`, `pass.diff`). No change of `src/`
or of the suite; the binary is `d1030031305e` as before; nothing committed.

What changed, three papers:

- Issue 2360's Limit 9 gains one clause: the plain drag the sentence names can itself
  be refused where it would short or merge nets (2 of 31 advised shapes by the typed
  line); the sheet is unharmed and the refusal says its own sentence.
- Issue 2360's Limit 10 is new: zoomed far out, a press on a net label that is no longer
  picked can be taken by the pin beside it, and the drag then does nothing or draws a
  wire stub. Older, the same before this item; no code.
- Issue 2355's Limit 3: the sentence about which pin the line names has the exception
  of issue 2360's Limit 3 (a label named in the form of an automatic name).

What the closing read drove and my passes had not (its probes:
`/home/analog/gbs15/R15/W60v/c1/`; I did not run them):

- the eight key settings by a real drag of the block after the door's line and the real
  key `u`: the advice is given exactly where the drag keeps the pin on its net;
- the device scene and the label scene by a real pointer: Control-M, the sentence, the
  key `u`, a real plain drag: the wire laid, every pin on its net, nothing said;
- a turn during the move by a real key (Shift-R): `Undo brings it back`, and the next
  move with no turn has the advice again;
- the short form with a wire taken and two pins left: `Move made: it took a wire, and 2
  pins left their nets; see the Command window`.

Check: `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Cards (a last small pass)

- Issue 2360: two Limits say what the closing read measured (the advised drag can be
  refused; the zoomed-out press on a label, older). No code.

