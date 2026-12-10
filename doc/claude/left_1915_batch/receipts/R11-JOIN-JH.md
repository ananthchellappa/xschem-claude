# Eleventh round, the join J_HAND: something in hand at a door (items E, A part 2, C, F; Y touches it)

Issues 2113 to 2116 (E), 2097 and 2098 (A, part 2), 2104 to 2108 (C), 2117 to 2120 (F); item Y's
change of `tab_ctx_cmd` (issues 2159, 2160) read only. Built on the merge copy's head
`4c758e3d6` in the linked worktree `/home/analog/g11zh`, 10 December 2026, from 15:08 MST.
Scratch (probes, logs, the runners): `/home/analog/gbs15/R11/JH/`. One commit, `fix(join): ...`.

**The short of it: the four items are right together as merged. No line of code that runs is
changed.** The join adds 20 rows in five of the items' own suites (each a fence of what
stands; 17 of them seen red on a build with one line of an item taken out or moved, the way
is said per row below), the paragraphs of the issue files that say what a user meets where the
items meet, and two comments that pointed at the old place of one line.

## What met

Read whole in the merged copy: `go_back()` (`src/actions.c`), the `end_live_drag`, `exit` and
`give_up_under_way` arms of the dispatcher (`src/scheduler.c`), `door_gives_up_in_hand()`,
`door_gives_up_move()`, `door_before_box()`, `door_before_box_say()`, `door_gave_up_say()`,
`give_up_in_hand()`, `end_live_fluid_drag()` (`src/callback.c`), `hierarchy_ask`,
`close_without_a_word`, `close_schematic_entry`, `close_schematic_window`,
`main_window_close`, `quit_ask_all`, `quit_carry`, `quit_second_press`, `quit_xschem`, the
whole of `tab_ctx_cmd` (`src/xschem.tcl`), the `undo` arms of `run_core()` and
`core_log_action()` (`src/scheduler.c`), `way_up_carried_say()` and `save_schematic()`'s
question of issue 2096 with `backup_after_declined_save()` (`src/save.c`).

- **`go_back()`** holds E's give-up before the question (`door_before_box("Go up", ...)`), A
  part 2's `door_stop_begin()` right before the box and `go_back_stop_log(what)` in the three
  branches that return with the level kept (the guard of issue 2116, the Cancel arm, `save_ok
  == 0`), each AFTER E's `door_before_box_say()` of that branch; E's teardown of a drawing
  begun when the level goes; F's `undo_park_leave()` / `undo_park_back()` around the load; A
  part 2's `way_up_carried_say()` BEFORE E's two sentences at the end. The order is the one
  both items' `## Join` ask for. Nothing evaluates Tcl between the box and the reads of its
  answer.
- **The ruling of `rulings11_E1c.md` (a way up stopped by Cancel from Edit > `Pop` leaves a
  live line in the session log)** is ALREADY CURED on the trunk: A part 2 (`8764b4bcf`, built
  after that ruling was written) put `go_back_stop_log()` exactly in the three branches E's
  `## Join` names, and its rows A2098-G1, G1k, G2, G2n, G3, G4 hold it. Nothing was left to
  build. What no row had was E's give-up and A's comment in ONE press: row A2098-G1m.
- **`hierarchy_ask`**: E's `catch {xschem give_up_under_way door}` is its first line, C's
  words (`hierarchy_tab_words`) are inside the `ask_save` statement. Right together: the move
  is given up, then the box names its tab.
- **The doors onto a tab's close** (`close_schematic_entry`, `close_schematic_window`, the
  `close` arm of `tab_ctx_cmd`, `main_window_close`) and a second press of Quit
  (`quit_xschem`): C's refusal under a Quit's form (`quit_second_press`) stands BEFORE E's
  give-up in every one of them, as both `## Join` sections ask. A refused press gives nothing
  up.
- **`quit_xschem` without a display**: C's refusal returns before `quit_ask_all`, where E's
  give-up is. A refused Quit gives nothing up.
- **`tab_ctx_cmd` after item Y**: Y changed the arms `term`, `simterm` and `netlist`; the
  `close` arm is C's line, the switch, E's give-up, `xschem exit`, as C's `## Join` wrote it.
- **`u` after a give-up (F)**: a door's give-up leaves nothing in hand and no gesture note, so
  the next `u` is an undo (the edit made before the thing in hand), written as a live
  `xschem undo`; where the door gave nothing up (a Cancel at the way up's box with a wire
  begun) `u` gives the wire up and its line is issue 2045's comment. Both replay to the
  session's sheet. F's parked undo list of the bench is not disturbed by a give-up at the way
  up (row J7 of suite 2114).

## What was changed, by proc and function

- **No statement.** Two comments: in the `close` arm of `tab_ctx_cmd` (`src/xschem.tcl`) and
  above `door_gives_up_move()` (`src/callback.c`) the give-up of File > `Close schematic` was
  said to stand in "the row file.close of actions.csv"; since issue 2105 it stands in
  `close_schematic_entry`, the command of that row. `src/callback.c` was compiled again for
  it (`make -C src`, rc 0, no warning).
- **Rows** in `tests/headless/test_move_given_up_at_quit_and_way_up_2113.tcl` (group J: J1 to
  J9), `test_wire_or_line_begun_given_up_at_way_up_2114.tcl` (groups J, JK, JU: J1 to J7),
  `test_no_at_a_save_writes_autosave_2098.tcl` (A2098-G1m),
  `test_tab_close_under_quit_form_2105.tcl` (F10, F11),
  `test_quit_without_display_2106.tcl` (W9). No new suite, no change of the two lists.
- **Papers**: `doc/claude/issues/2113-*.md` (a subsection of `What it does now` for the
  meeting places; one clause of `How`), `2114-*.md` (`What it does now`, one Limit),
  `2097-*.md`, `2098-*.md`, `2105-*.md`, `2106-*.md` (a paragraph each).
- No row of an item was turned or deleted: none is wrong because of another item.

## Rows, and how each was seen red

Every row is green on the merged code as it stands (it fences what stands). "Red" below is a
run of the suite on a build of my copy with ONE line of an item taken out or moved (a
mutation, put back afterwards: `git diff -- src` then showed only the two comments, and the
copy was built again). The mutations:

| name | what was changed for the red run |
|---|---|
| M-A | `go_back()`: the Cancel arm without `go_back_stop_log(what)` (A part 2's line) |
| M-B | `close_schematic_entry`: the give-up BEFORE `quit_second_press` (E's line before C's), and a line of its own in the log when it gave something up |
| M-C | `quit_xschem`: a give-up before the refusal without a display |
| M-D | `go_back()`: `way_up_carried_say()` AFTER E's two sentences |
| M-E | `hierarchy_ask` without `catch {xschem give_up_under_way door}` |
| M-F2 | the `close` arm of `tab_ctx_cmd`: the give-up writes a line of its own when it gave something up |
| M-G | `go_back()`: the teardown of a drawing begun switched off (`if(0 && had_draw)`) |
| M-H | the `close` arm of `tab_ctx_cmd`: the give-up BEFORE the switch to the tab it closes |

| suite, row | what it reads (the sentence of JOINS.md it answers) | red under | arms |
|---|---|---|---|
| 2113 J1 | THE ROAD: the bench in two tabs, a wire and then a move in hand in the first, File > `Quit Xschem`, Cancel: one box, it names this tab (C), the move was given up before it (E), the sentence once and in the status line | M-E: `{1 1 1 1 0 0 0 {mouse = ...} 2 0}` | d, l |
| 2113 J2 | `u` right after: the wire goes and nothing else (the step before the thing in hand) | M-E: `{0 0}` | d, l |
| 2113 J3 | the session's lines (`xschem wire ...`, `xschem select_at 200 0`, `xschem undo`; no line of a move), given again on the saved bench, end on the session's sheet | M-E: `{1 1 1}` (a `xschem move_objects` line) | l |
| 2113 J4 | the same Quit, Yes: the file holds R1 in its place and four wires | M-E: `{240 30}` and 8 wires in the file | d, l |
| 2113 J5 | File > `Close schematic` (now `close_schematic_entry`), an edit, Cancel at the engine's box, with a move in hand: the press writes into the log what it writes with none (`xschem exit`), no line of a move (C's `## Join`: "read the log's lines for that press") | M-B | l |
| 2113 J6 | the same at the tab menu's `Close tab` (no line, with a move and without) | M-F2 | l |
| 2113 J7 | the move in hand in the tab Quit is NOT pressed in: a Cancel at the first tab's box leaves it in hand; No, No: given up before that tab's box, each box names its own tab | M-E: `told` 0, the sheet in mid-move | d, l |
| 2113 J8 | THE ROAD with issues 2096 and 2098, pressed as a hand: the other tab saved; the move given up before the box that names the tab; Yes; issue 2096's question; No: the Quit stops and the autosave file of issue 2098 holds R1 IN ITS PLACE and four wires | M-E: the autosave file holds R1 at `240 30` and 8 wires | d, l |
| 2113 J9 | after Y's change of `tab_ctx_cmd`: `Close tab` on the OTHER tab gives up nothing in the tab in front (the block follows the pointer, Escape puts it back) | M-H: the move in the tab in front given up | d, l |
| 2114 J1 | THE ROAD: a tab that only carried the bench (A part 2), a line begun in the block, the way up: the bench as saved, no box, the line gone, the command off; BOTH sentences in the Command window, each once; the line's stands in the status line (the gap A's `## Part 2: Join` names) | M-D: the status line is `See the Command window: ...`; M-G: the line still in hand | d, l |
| 2114 J2 | `u` right after: the bench stays as shown, no mark, nothing in hand | not seen red (under M-G `u` gives the line up and the row reads the same) | d, l |
| 2114 J3 | the next two clicks on the bench store nothing | M-G: `{0 1 1}` | d, l |
| 2114 J4 | that tab's lines (`xschem descend -inst x1`, `xschem go_back`, a LIVE `xschem undo`), given again on the bench as saved, end on its level and sheet | M-G: `xschem undo` is not there (the press was a give-up: the comment) | l |
| 2114 J5 | a Cancel at the way up's box with a wire begun: the wire stays in hand, nothing is said; `u` then gives it up and takes nothing back | not seen red (it restates rows K with a `u`) | n, d, l |
| 2114 J6 | the session log of J5: `# declined: xschem go_back` (A part 2) and `# undo: what was begun is given up, no edit is taken back` (issue 2045), no live line of either; given again: in the block with the wire drawn before ("the session log holds a comment, not a live line") | M-A: the first comment is not there | l |
| 2114 J7 | `u`, `u`, `U` on the bench after a way up that gave a move or a line up do what they do with nothing in hand; No and Yes; disk and memory undo (F's parked list) | not seen red (an equality of three runs) | n, d, l |
| 2098 A2098-G1m | the ruling of `rulings11_E1c.md` with E's give-up in the same press: Edit > `Pop` in an edited block with a move in hand, Cancel: the move given up, the sentence in the Command window and the status line, `# declined: xschem go_back`, no live line of the way up or of a move; the log replayed in a FRESH xschem does not go up (`ended level 1 ...`) | M-A: no comment, a live `xschem go_back`, the replay `waiting` at the box | l |
| 2105 F10 | owed since 05:53: under the form `Save State` of a Quit, a move in hand, then File > `Close schematic`, the tab menu's `Close tab`, Ctrl-w, the close button and a second File > `Quit Xschem`: each answered with the form, none gives the move up, nothing said, no line in the log | M-B: `{0 0 0 0}` in hand, the sentence said, a line in the log | d, l |
| 2105 F11 | the same with the block left on the pointer at OK: the Quit's look again gives the move up, the sentence once, the Quit ends as answered | M-E: the sentence 0 times | d, l |
| 2106 W9 | owed since 05:53: without a display, two tabs each with an edit, a move in hand, Quit: the sentence is raised, nothing asked or closed, NOTHING GIVEN UP (still in hand, no sentence of a give-up); Escape then puts the device back | M-C: in hand 0, the sentence said | n |

The third row owed since 05:53 (the tab menu's `Close tab` and File > `Close schematic` with
a move in hand after Y's change) is E's rows T1 to T6, which stand and are green on the merged
code on the display arm and with `--logdir`; J5, J6 and J9 add the log and the other tab.

Two reds of my own rows while writing them, each a fault of the row and not of the product:
J5 compared the log with and without a move and counted the click's own `xschem select_at`
line (written when the next line is written) as the door's; J8 pressed Quit as a script,
which issue 2096's question is not asked of (it then wrote over the other tab's save, as a
script's save always did): the row now presses as a hand, as the suites of issues 2096 to
2098 do. F11 first expected a device's stored place to move in mid-move (it does not, for a
plain move), and J7 of suite 2114 the Command window's sentence without a display.

## What ran

All in `/home/analog/g11zh`, each start behind `ok_to_run.sh`, one at a time, `env -u DISPLAY
AUDIT_DISPLAY=private SUITE_TIMEOUT=400 tests/headless/run_suites.sh [--nogui|--logdir]`
(verdict lines in `/home/analog/gbs15/R11/JH/logs/fam_<run>.txt`, each suite's log beside).
The arms: `n` without a display (`--nogui`), `d` the display, `l` the display with the
session log (`--logdir`). The twenty suites are those of the picks of E (`860abc56f`), A part
2 (`8764b4bcf`), C (`8d770b5bc`) and F (`de78822f8`); each is in both lists of
`tests/run_regression.tcl`.

**Before anything was changed** (`fam_base.txt`, `fam_basel.txt`, 15:10 to 15:14): 59 PASS
and one self-skip of 60 runs; NO red: nothing at these meeting places is a fault of the
merge. The self-skip: `test_close_other_window_1720` on `n` (`RESULT: SKIP (no X)`, its own).

**After the last change** (`fam_final.txt`, 15:35 to 15:39; the binary of 15:34:28, built
after the comment in `src/callback.c`): the same twenty and `test_startup_quiz` on the three
arms: 62 PASS and the same self-skip of 63 runs. Checks, before -> after, where a suite
changed (`n` / `d` / `l`):

| suite | before | after |
|---|---|---|
| `test_move_given_up_at_quit_and_way_up_2113` | 202 / 224 / 228 | 202 / 230 / 237 |
| `test_wire_or_line_begun_given_up_at_way_up_2114` | 49 / 49 / 51 | 51 / 54 / 58 |
| `test_no_at_a_save_writes_autosave_2098` | 2 / 24 / 31 | 2 / 24 / 32 |
| `test_tab_close_under_quit_form_2105` | 0 / 13 / 14 | 0 / 15 / 16 |
| `test_quit_without_display_2106` | 12 / 7 / 7 | 13 / 7 / 7 |

The other fifteen have the counts they had: `test_drag_abort_backup_1716` 75 / 113 / 114,
`test_u_gives_up_a_line_or_a_shape_2045` 166 / 166 / 185,
`test_way_up_answered_after_another_tab_2116` 2 / 28 / 28,
`test_wire_and_line_give_each_other_up_2115` 41 / 41 / 43,
`test_yes_on_never_saved_sheet_opens_save_as_2032` 2 / 80 / 91,
`test_save_asks_after_another_tabs_save_2096` 4 / 73 / 82,
`test_way_down_of_a_tab_that_only_carried_2097` 2 / 15 / 15,
`test_close_entries_follow_ctrl_w_2107` 2 / 16 / 17, `test_close_other_window_1720` skip /
137 / 137, `test_close_window_restores_prev_tab` 0 / 4 / 4, `test_quit_names_the_tab_2104`
2 / 13 / 13, `test_own_schematic_taken_is_logged_2119` 7 / 7 / 13,
`test_results_select_is_logged_2120` 7 / 7 / 11, `test_thing_in_hand_given_up_by_u_2117`
2 / 2 / 35, `test_undo_kept_across_ase_trip_2118` 38 / 43 / 43. `test_startup_quiz`: 638 /
723 / 723. `test_issue_stamp` (102 checks) and `test_home_isolation` (123 checks) on `n`
(`fam_final2.txt`): PASS.

The `skip:` lines of the five changed suites on their last run: on `l` none in suites 2113,
2114, 2098 and 2105; suite 2106 on `d` and `l` skips W8, R1 to R4 and my W9 (they run on
`n`, where all three ran); on `n` suite 2113 skips its rows of a window (B, W5, T and my J)
and of the log (L), suite 2114 my J1 to J4 and J6 and its G rows, suite 2098 its rows of a
display and of the log (G, with my G1m), suite 2105 every row (F10 and F11 with them); on
`d` the rows of the session log (L, J3, J5, J6 of suite 2113; G, J4, J6 of suite 2114; G of
suite 2098; F6 of suite 2105). Every row of mine ran on at least one arm of the last run,
and every one of them on `l`, except W9, which ran on `n`.

**After the last edits of text** (`fam_final4.txt`, 15:51 to 15:53: a word in suite 2105, a
space of a header line in suite 2106, a paragraph of issue 2114 wrapped again):
`test_tab_close_under_quit_form_2105` 0 / 15 / 16 and `test_quit_without_display_2106`
13 / 7 / 7 on `n` / `d` / `l`, `test_issue_stamp` (102 checks) on `n`: PASS.

**The neighbours** (`fam_final3.txt`, 15:40 to 15:42, `n` / `d` / `l`, all PASS):
`test_selflog_grep_guard` 391 / 391 / 395, `test_descend_log_absorb` 23 / 23 / 23,
`test_ase_way_home_is_asked_1957` 24 / 29 / 29,
`test_undo_kept_when_block_is_as_it_was_2047` 58 / 58 / 58,
`test_undo_kept_across_a_look_2008` 137 / 144 / 144, `test_close_button_tab_asks_2050`
0 / 12 / 12, `test_quit_second_press_2051` 0 / 17 / 17.

**The two lists and the stamps** (15:53, after the last edit of a suite or an issue file):
`tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11zh` rc 0, `terminators: 2
(want 2)`, `dups=0` in both lists, `quiz: complete=1`;
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

No run of mine was red at the end; the reds on the way were my own rows' first drafts (said
under "About my own runs") and the mutated builds.

## What I did not reach

- **The way up's `Yes` answered `No` at issue 2096's question, with a move in hand** (the
  autosave file of issue 2098 written from `go_back()`'s road): by reading only
  (`door_before_box()` stands before the question in `go_back()`); the same order is driven
  at Quit (row J8).
- **The guard of issue 2116 with a move given up before the box** (the answer given after
  another tab came in front): by reading, that way out says `go_back_other_tab_say()` and
  writes the comment, and does NOT say the give-up's sentence (the block is back all the
  same). No hand gets there (the box holds the window); not driven, not changed.
- **A paste, a symbol, a text or a pin in hand** at these doors and `u` afterwards (issue
  2117's `hand_start_in_log()`): not driven; the join's roads are a move and a line.
- **File > `Open` and File > `Clear Schematic` in place** with a move in hand:
  `ask_new_file()` and `clear_schematic()` hold E's give-up and A's `door_stop_log()` too.
  They are not among the places of this join; driven by one probe and no row, and what the
  probe found is the open card JH-O2: measured, NOT built.
- **The user's form on the user's bench** (the sky130 workarea, the user's key set): no look
  was rehearsed. The rows of suites 2113 and 2114 drive key and mouse events with the
  settings of the user's form (`user_settings`); those of suites 2098, 2105 and 2106 with the
  stock settings (a plain move).
- **The full regression** and a run on `:0`: not run (the driver's).
- `doc/claude/WIRING.md` was not needed: no line that makes, ends or gives up a wire or a
  move is changed (one comment above `door_gives_up_move()`).

## The search of COMMON.md, point 76

Nothing was built that is a choice of words or behaviour. For the open card JH-O1:
`/usr/bin/grep -rl -i 'stands in the status line\|which sentence stands\|held line replaces'
doc/claude/issues` finds issues 2113, 2114 (the two items' own text), 2103 and 2154 (other
subjects: a way down while a point of a campaign runs; a count); `bash
tests/headless/owed.sh show` (read only) holds no entry that names issues 2097, 2098, 2105,
2106, 2113 or 2114 or the question.
For JH-O2 the search is WHY it is a card and not a build: `/usr/bin/grep -rl
'open_asks_above\|clear_asks_above' doc/claude/issues` finds issues 1994 and 2029, and
`owed.sh show` holds a ruling still owed on each of them (`1994 (a RULING)`, `2029 (a
RULING)`); issue 2109's `## Open (the user's to decide)`, point 1, is the same live line
at the same door on another road (the Load form given up). The question about the sheet
above is the user's until those are answered.

## About my own runs

Every start stood behind `ok_to_run.sh` at `nice -n 15 ionice -c 3`, one process tree at a
time; suites through `run_suites.sh` (the runner `JH/runfam.sh`) or `gated_xschem.sh` (the
runner `JH/raw.sh`, for a suite's whole output; nine probes `JH/probe/p1.tcl` to `p9.tcl`),
`env -u DISPLAY AUDIT_DISPLAY=private`. No `kill`. No probe pressed a size. Six builds
(`make -C src`, serial): four for the mutated copies and their way back, two for the comment
in `src/callback.c`; after the last way back `git diff -- src` holds the two comments only.
No schematic of the tree was saved: the suites and the probes write in their scratch folders.
The three suites that leave `Q1~.sch` were not run. Waited on the load: three times 60 s
(`ok_to_run: waited 60 s` in `fam_base.txt`, `fam_final3.txt`, `fam_final4.txt`), 180 s
in all.

Three things of my own that went wrong on the way, each mended before the last run:
- The first drafts of rows J5 and J8 of suite 2113, of F11 and of J7 of suite 2114 were
  wrong about the product (said after the table of rows); what they taught is three
  lessons in `doc/claude/TEST_LESSONS.md`.
- Probes p4 and p5 said "File > `Open` stops with a move in hand": false. The probe's loop
  variable `answers` at global scope was the stand-in's own `::answers`, so the runs with
  a move had no answers, which is a Cancel. Traced with p7 and p8; p9 passes the answers
  through a proc and is the measurement JH-O2 quotes. No fault of the product with a move
  in hand.
- A small `tclsh` parse check and `owed.sh show` were started once while a suite run of
  mine was live (both read only, a second or two): against "one process tree at a time".

## Confirm cards

none (nothing was built that waits for a yes: no statement is changed).

## Open cards

**JH-O1. Two sentences at one way up: which one stands in the status line.** A tab that only
carried the bench goes up (issue 2097 says `Going up: 'tb.sch' is shown as it is saved: ...`
in the Command window and `See the Command window: 'tb.sch' is shown as saved; this tab only
carried the sheet it showed before.` on the status line), and at the same way up a line, a
wire or a shape begun in the block, or a move under way, is given up (issues 2114, 2113:
`Line given up, as Escape does: it was begun on the sheet below`). Measured (row J1 of
`test_wire_or_line_begun_given_up_at_way_up_2114`): the Command window holds both, issue
2097's first; the status line shows the give-up's, and issue 2097's short form is replaced
within the same way up and is never seen. Both items wrote their `## Join` for this order
and neither had a row. The sheet and the files are the same whichever stands.
Options: `keep` (as it is: the give-up's sentence stands; it is about what the hand held a
moment ago); `carried-last` (issue 2097's short form stands: it points at the Command
window, where both are; one call moved in `go_back()`, row J1 turned); `both` (one line of
the status line that names both: new words).
My recommendation: `keep`.
No start line is given here: I typed none in this join. The road to a tab that only carried
the bench is item A's look card P2-L1 (issue 2097, `R11-A-fix.md`, `## Part 2: cards`): in
its second tab, down in the block, begin a line (the menu's line entry, then one click on the
sheet; do not end it) before Edit > `Pop`. That card says the status line reads `See the
Command window: ...` after its Edit > `Pop`; with a line begun it reads the give-up's.

**JH-O2. File > `Open` and File > `Clear Schematic` stopped by Cancel at the question about
the sheet above leave a live line in the session log.** Older than this round (the branch is
issue 1994's), the same family as the ruling of `rulings11_E1c.md` for Edit > `Pop`, found
while reading `give_up_in_hand()`'s callers; with or without a move in hand, so it is not a
fault of the join. Measured (probe `JH/probe/p9.tcl`, output `JH/logs/p9.out`, the display
with the session log, 15:46): down in a block whose bench above holds an edit that is not
saved, File > `Open`, the box asks about the bench, Cancel: the sheet and the level stay,
no Load form, and the session log holds the LIVE line `xschem load` (rows P9a, P9b; the
same with a move in hand, which is given up first). File > `Clear Schematic`, the same box,
Cancel: the log holds the LIVE line `xschem clear schematic` (P9e, P9f). One answer later
the same doors are right: No for the bench, then Cancel at `save file?` about the block,
writes `# declined: xschem load` / `# declined: xschem clear schematic` (P9c, P9g: issue
2096's `door_stop_log()`). I did not replay these logs; by the comment above
`door_stop_begin()` (`src/actions.c`) a replay of such a line clears the sheet the session
kept, or waits at the Load form.
Where: the two returns `above == -1` in `ask_new_file()` and `clear_schematic()`
(`src/actions.c`) write nothing (the second writes the Command window's comment for a typed
line only), so the menu's wrapper writes the entry's live line. NOT measured: the same answer
at the doors of the `load` arm of the dispatcher that are not typed (a reopen shortcut, a
load with `-gui` through a key or a menu), where `go_on = 0` writes nothing either.
Options: `repair` (the comment `# declined: <line>` at those returns, the form issue 2096
built for every other Cancel at these doors: two lines and the measurement of the third
place, rows beside A2096-L6 to L8 of `test_save_asks_after_another_tabs_save_2096`, with a
replay in a fresh xschem); `leave` (as it is).
My recommendation: `repair`, in one pass with issue 2109's Open 1 (the Load form given up,
the same live line), once the rulings owed on issues 1994 and 2029 are in.
Why not built here: it is not in the lines of this join, the third place is not measured,
and the question about the sheet above still waits for the user (point 76, above).
No start line is given here: I typed none.

## Look cards

none. The join changes nothing on the screen; the doors look as the items' own look cards
say (item E's of issues 2113 and 2114, item C's of issues 2104 to 2106, item A's of issues
2097 and 2098).

Receipt written at 15:54 MST, 10 December 2026.
