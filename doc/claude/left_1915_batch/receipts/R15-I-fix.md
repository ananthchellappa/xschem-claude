# R15-I: two small doors (issues 2348 and 2349; cards 795 and 612)

Item I of the fourth batch of the twelfth round. Copy `/home/analog/g15i`, a linked worktree cut
at `4a341bf48`; nothing committed. Probes, logs and pictures: `/home/analog/gbs15/R15/I/`
(`reh/` the runs in the user's form, `logs/` the suite runs, `base_utils/` the files before the
change). Every choice named here is the driver's or the builder's; none is the user's ruling.

**The item was built in two parts.** The sections down to "About my own runs" are the first
part as it was handed back at 04:15 on 18 December. The driver then chose on its findings
(`/home/analog/gbs15/R15/rulings15_I.md`) and the last section, "Second part (18 December)",
is what was built after. **Where the two differ, the second part is the state** (the button
is no longer silent; the key `t` is cured under `Edit Properties`; the other doors of issue
2348 are built), and the issue files describe that last state.

**Procs and functions changed or added in the first part** (full names; the second part's
list is at its head):

- `selsame::refuse` (new), `selsame::target_from_libmgr`, `selsame::target`
  (`utils/select_same_cell.tcl`)
- `cadence::return_one_level`, `cadence::return_to_top` (`utils/cadence_nav.tcl`)
- `textsize_apply` (`utils/text_resize.tcl`)
- the `place_text` branch of `xschem_cmds_p()` (`src/scheduler.c`)
- `src/startup_quiz_bank.tcl`: one question, `same-cell-key-refusal-in-the-status-line`, topic
  `Refusals in the status line` (the topic is full with it)
- `tests/run_regression.tcl`: two entries, in both lists, before `test_no_untitled_litter`

## Cards

- card 795 (issue 2348): built for the same-cell key and three more doors; the list of the
  other doors is in the issue's Limits and under "What the driver must decide".
- card 612 (issue 2349): built narrower than "what guards the key": F1.

## Join

No other item's proc is changed. `xschem::short_say` (issue 2321, `src/ciw.tcl`),
`slickprop::limits_line` (`src/property_form.tcl`), `form_line_down` and
`door_press_declined` (`src/xschem.tcl`) and `libmgr::status` (`src/library_manager.tcl`) are
called and not changed.

- **The lists** (`tests/run_regression.tcl`): the two entries go in as two lines of their
  own before `"headless/test_no_untitled_litter"]` in `hcases` and in `dcases`, the suite of
  issue 2348 first.
- **The quiz** (`src/startup_quiz_bank.tcl`): `same-cell-key-refusal-in-the-status-line`
  stands before `startup_quiz::add waveforms-row-short-form-not-whole-sentence`; its topic
  (`Refusals in the status line`) is full with it, so another item's question for that
  topic needs another topic. `insert-text-while-a-form-is-up` (topic `Property form doors`)
  stands before the comment `# Issue 2263.` that heads `startup_quiz::add
  other-form-door-says-line`.
- **`src/callback.c`**: `text_door_refused()` stands right after `readonly_block()`. In
  `callback()`'s `case 't'` its call is the first statement of the arm, BEFORE
  `if(xctx->semaphore >= 2) break;`. In `context_menu_action()` its call is the first
  statement of the `place text` case, BEFORE `leave_wire_draw_for("Insert text")`.
  `enter_deselect_mode()` has one line more after the line that tells the Command window.
- **`src/xschem.h`**: the declaration of `text_door_refused()` right after `place_text`'s.
- **`src/scheduler.c`**: the block stands in the `place_text` branch right after the
  `if(!xctx)` line and BEFORE `leave_wire_draw_for("Place text")`.
- **`src/xschem.tcl`**: `text_door_form_up_say` stands right after `form_up_say`.
- **The helpers of `utils/`**: one `catch {xschem::short_say ...}` right after each refusing
  sentence, and a `return` where that sentence had been the proc's last command. An item
  that edits one of those sentences keeps both lines after it.

## What is built

### Issue 2348

**Today, measured first** (the user's start line, a copy of their settings, tabs on, a private
Xvfb under openbox, real clicks and the real key Ctrl-Alt-h; `reh/logs/today2_768.txt`). The
Command window is the lowest window; the schematic window lies over it. With a wire selected,
with a wire and a resistor, with a note that names no cell, with nothing selected (the Library
Manager up with nothing picked) and with a wire in hand in a move, the key changed nothing and
its sentence was in the Command window alone. One key further on after the refusal with a wire
selected: `u` nothing, Delete took the wire, `u` put it back (the wire came back not selected:
as before, not mine).

**The card's "pin" is two things**, and my first reading of it was wrong. The user's key set
selects single pins of a device (`en_pin_select`): a click within reach of a pin's END selects
that pin alone, which the key refuses with its general sentence (the card's Today; row
`I2348-S8`, red on the helpers before the change; pressed in the user's form after the change:
the step T2 of the After logs, and `reh/logs/pin_768.txt`, `pin2_768.txt`). A click on the
BODY of a pin of the sheet selects that device, and the key does its own work
(`selected 1 instance(s) of devices/ipin/symbol`; `today2_768.txt`, step T2). Which of the two
a click 10 units from the pin's end gives moved with the zoom between two of my runs.

**The cause**: `selsame::target` and `selsame::target_from_libmgr` said each refusal with
`ciw_echo` alone.

**The change**: the six refusals go through `selsame::refuse`, which says the whole sentence
with `ciw_echo` as before and a short form with `xschem::short_say`.
`cadence::return_one_level`, `cadence::return_to_top` and `textsize_apply` call
`xschem::short_say` right after their `ciw_echo`. No sentence of the Command window was
respelled or moved (`/usr/bin/grep -rn` of `tests/` for each literal: rows of
`test_libmgr_raise_1738`, `test_same_cell_key_selects_2311` and
`test_alt2_new_tab_and_menu_keys_1981` quote them; none needed turning, all three green below).

**After, in the user's form** (`reh/logs/after_768.txt`, `after_1080.txt`, `after2_768.txt`;
real keys): each short form of the issue file's two tables but the three named below was read
off the status line, held, at 1366x768 and at 1920x1080 (the label 874 wide, the widest form
pressed needs 580; rows 685 to 706 of 768 and 997 to 1018 of 1080; no window of the program
over it). The move in hand kept its readout and went on. `u`, Delete, `u` after the refusal:
as Today. The cure each form names, followed right after the refusal: an instance clicked and
the key again selected both resistors; a note selected and the text-size key again did its
own work (`textsize_apply grow`, step D6). Not pressed (read in the source; the second is driven by rows `I2348-N1` and `I2348-S4`):
`no <view> view for <lib>/<cell>`, `nothing selected, and the Library Manager is not open`,
`cannot resolve the selected instance's symbol`.

**The list of the other doors** (the brief's "LIST first, measured"): `reh/logs/keys_1080.txt`
(528 real key presses in the user's form at 1920x1080: each key bare and with six modifier
sets, with nothing selected and with a wire selected; condensed in
`/home/analog/gbs15/R15/I/keys_said.txt`), and the menu bar's command entries invoked by label
in the same two states (`/home/analog/gbs15/R15/I/menus_raw.txt`, condensed in
`menus_said.txt`). The key survey ran after the same-cell key's helper was changed (its two
lines there show the new short form) and before the three other doors were built. The list is
in the issue file's Limits: more than twelve doors, so the same-cell key and three were built.

### Issue 2349

**Today, measured first** (`reh/logs/today2_768.txt`, `today3_768.txt`; real clicks on the
toolbar, a real key `t`). The table is in the issue file. The card's "Today" holds for the
Search form. Three things the card does not say: (a) under `Edit Properties` (the key `q`) the
window's count is 0 and the KEY lets the selection go and opens nothing too; (b) beside the
Merge chooser the button opened the text form; (c) the Descend form holds the pointer and the
keyboard, so no button can be clicked while it is up.

**Why they differ**: `case 't'` of `callback()` leaves at `semaphore >= 2` (one of the two is
the key's own mark); the `place_text` branch of `xschem_cmds_p()` had no test, ran
`unselect_all(1)` and then `place_text()`, whose form `Enter text` has the Tk name `.dialog`
of the Search form, of `Text input` and of `Edit Properties`.

**The change, as it stands**: at the head of the branch, on a display, `winfo exists .dialog`:
tell the wrapper of a menu's entry or a typed line that the door did nothing
(`door_press_declined`, the tree's own rule for a door that did nothing), and return. Nothing
is said, as the key says nothing.

**The first build was the key's own test** (`xctx->semaphore >= 1`) and was taken back (F1).

**After, in the user's form** (`after2_768.txt`, `after2_1080.txt`, the binary built at
03:56:32): Search, `Text input` and `Edit Properties` up: a real click on the button and
Tools > `Insert text` leave the selection, open nothing, say nothing in the status line; the
entry leaves `# declined: xschem place_text` in the Command window; the key `t` as before. The
Merge chooser up: the entry opens the text form beside it, as before; **the real click on the
button did not reach it in these runs** (the chooser, 922x373 at the screen's corner, lay over
the toolbar): the button beside the chooser is held by the tree's row `S2327-I7`, green. No
form up: the form `Enter text` opens (row `I2349-F3`).

## Rows, and how each was seen red

Suite 2348 before the cure: `S2348_UTILS=/home/analog/gbs15/R15/I/base_utils` (the three
helpers as `git show HEAD:` gives them); logs `logs/red_2348_*.out`, and `logs/red3_2348_disp.out`
for row S8, added last. Suite 2349 before the cure: `src/scheduler.c` as `git show HEAD:` gives
it, built (`rb.sh`: the base file in, `make`, the three arms, my file back and compared, `make`);
logs `logs/red2_test_insert_text_while_a_form_waits_2349_*.out`.

| row | arm | red before, as printed | green after |
|---|---|---|---|
| `I2349-F1` | display, `--logdir` | `{button {} ...} {entry {} ...}`: R1 no longer selected after the button and after the entry; with the log on, the entry's live line `xschem place_text` in the file | yes |
| `I2349-F4` | display, `--logdir` | `{0 {button {} 0 1} {entry {} 0 1}}`: R1 no longer selected under the property form | yes |
| `I2349-L1` | `--logdir` | `{1 2 1 {} 0 0}`: two lines in the file, nothing selected at the end, Delete took nothing | yes |
| `I2349-W1`, `F2`, `F3` | their arms | controls, green before and after: a run's wait alone does not stop the command; one key further on reads the state the key `t` left; no form up | yes |
| `I2348-S1`, `S3`, `S4`, `S5`, `S7` | display, `--logdir` | the status line held the pointer's readout or a blank, not held: `{{n=   2 x = 200  y = -100  w = 0 h = 70} 0 ...` | yes |
| `I2348-S8` | display | `{{ } 0 {select one instance, one lib/cell(/view) note, or nothing (use the Library Manager)} {1 other} {1 other}}`: a blank status line with one pin selected | yes |
| `I2348-D1` | display, `--logdir` | `{ctrl-e { } 0 {already at top level} 1 0} ...`: a blank status line at all four | yes |
| `I2348-S2`, `S6`, `D2`, `N1`, `N2`, `N3`, `N4`, `L1` | their arms | green before and after: they hold what must NOT change (the sentences word for word, the selection, `u` and Delete, a move that goes on, no line in the log, nothing with no display) | yes |

The controls are not proofs of the cure, and say so here. On `--nogui` no row of either suite
is a proof: both cures are of a display.

## What I ran

All through the guard, niced, off screen, `TMPDIR=/home/analog/t15/i`, one process tree at a
time. One row a suite, one column an arm, every run on the final binary (built at 03:56:32);
the figure is the suite's check count, "not run" means not run on that binary. The verdict
lines: `/home/analog/gbs15/R15/I/logs/verdicts_fam2.txt` and `verdicts_last.txt` (the last pass,
after row `I2348-S8` was added; its lines stand for the two suites).

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_insert_text_while_a_form_waits_2349` | PASS 3 (2 skip) | PASS 7 (1 skip) | PASS 8 |
| `test_same_cell_refusal_where_you_look_2348` | PASS 6 (2 skip) | PASS 15 (2 skip) | PASS 16 (1 skip) |
| `test_descend_command_says_why_when_busy_2111` | not run | PASS 9 (1 skip) | PASS 11 |
| `test_menu_tick_value_in_log_2327` | not run | PASS 40 (1 skip) | PASS 43 |
| `test_door_refuses_while_another_command_waits_2110` | not run | PASS 14 (1 skip) | PASS 22 |
| `test_refusal_before_already_open_2075` | not run | PASS 31 | PASS 31 |
| `test_log_ends_as_session_2241` | not run | PASS 10 (1 skip) | PASS 73 |
| `test_put_down_selects_2303` | PASS 27 (7 skip) | PASS 127 (11 skip) | PASS 431 |
| `test_run_key_log_line_2125` | not run | PASS 1 (1 skip) | PASS 16 |
| `test_thing_in_hand_given_up_by_u_2117` | not run | PASS 2 (1 skip) | PASS 36 |
| `test_text_placed_alone_2006` | not run | PASS 42 | PASS 42 |
| `test_shape_draw_gate` | not run | PASS 424 | PASS 424 |
| `test_placement_preview_doors` | not run | PASS 212 | PASS 212 |
| `test_escape_gives_up_a_started_line_2193` | not run | PASS 5 (1 skip) | PASS 65 |
| `test_gesture_end_log` | not run | not run | PASS 32 |
| `test_cadence_window_hop_log` | not run | not run | PASS |
| `test_key_graph_context` | not run | not run | PASS 75 |
| `test_placement_wire_gate` | PASS 189 | not run | not run |
| `test_issue_stamp` | PASS 102 | not run | not run |
| `test_startup_quiz` | PASS 829 | PASS 914 | PASS 914 |
| `test_selflog_grep_guard` | PASS 392 | not run | not run |
| `test_callback_argc` | PASS 50 | not run | not run |
| `test_short_line_where_you_look_2321` | PASS 7 (1 skip) | PASS 40 | PASS 38 (1 skip) |
| `test_dp_refused_short_2276` | PASS 4 (1 skip) | PASS 27 | PASS 27 |
| `test_notice_in_log_and_status_field_1970` | PASS 3 (3 skip) | PASS 11 | PASS 11 |
| `test_text_edge_line_2310` | PASS 3 (1 skip) | PASS 3 (1 skip) | PASS 20 |
| `test_same_cell_key_selects_2311` | PASS 3 (1 skip) | PASS 3 (1 skip) | PASS 15 |
| `test_own_deselect_line_2278` | PASS 9 (1 skip) | PASS 9 (1 skip) | PASS 38 |
| `test_alt2_new_tab_and_menu_keys_1981` | PASS 6 (3 skip) | PASS 41 | PASS 41 |
| `test_libmgr_raise_1738` | PASS 4 (5 skip) | PASS 24 | PASS 24 |
| `test_home_isolation` | PASS 123 | not run | not run |
| `test_ase_saved_results_1705` | PASS 85 | not run | not run |
| `test_registered_banner_1626` | PASS 10 | not run | not run |
| `test_no_untitled_litter` | PASS 30 (2 skip) | not run | not run |
| `test_audit_classifier` | PASS 75 | not run | not run |

The skips are rows of another arm, each named by its `skip:` line: in suite 2348 the bands S
and D with no display, row N2 with one, band L with the session log off; in suite 2349 band F
with no display and band L with the log off.

The tree holds no suite named `test_toolbar*`; the suites that press the toolbar's `Insert
Text` are mine, `test_menu_tick_value_in_log_2327` and `test_put_down_selects_2303`, all above.

The first family pass (`verdicts_fam.txt`, on the first build) is where the two reds of F1
were seen; it also ran, green, `test_delete_gives_up_a_placement_2260`,
`test_in_hand_costs_one_step_2049`, `test_in_hand_not_written_at_the_way_down_1956`,
`test_paste_modify_flag_0244` and `test_descend_newwin_return`, which were not run again on
the last binary.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
`git -C /home/analog/dev/xschem-claude merge-base --is-ancestor 4a341bf48 fluid-editing`: yes.
`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15i`: `terminators: 2 (want 2)`,
`hcases: 606 entries`, `dcases: 595 entries`, both ending at `test_no_untitled_litter`, `dups=0`,
`quiz: complete=1 questions=632 dups=`, `stray entries outside the lists: 0`.
`make -C src` after each change of `src/scheduler.c`: exit 0, no warning, no error.

## Files changed (`git status --short`)

```
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
 M utils/cadence_nav.tcl
 M utils/select_same_cell.tcl
 M utils/text_resize.tcl
?? doc/claude/issues/2348-a-refusal-of-the-same-cell-key-is-said-short-where-you-look-and-three-more-doors-with-it.md
?? doc/claude/issues/2349-the-toolbars-insert-text-while-a-form-of-the-window-waits-does-what-the-key-does-nothing.md
?? doc/claude/left_1915_batch/receipts/R15-I-fix.md
?? tests/headless/test_insert_text_while_a_form_waits_2349.tcl
?? tests/headless/test_same_cell_refusal_where_you_look_2348.tcl
```

## What changed that nobody asked for

1. Tools > `Insert text` pressed while a form of the text form's name is up leaves `# declined:
   xschem place_text` in the session log and the Command window; before it left the live line
   `xschem place_text`.
2. Under `Edit Properties` the button and the entry keep the selection now, where the key `t`
   still lets it go: there the button is no longer "what the key does" (F2).
3. The four doors of issue 2348 take the status line for the held line's reading time; the
   pointer's readout has it again when the pointer next moves after that.

## States beside the item that were tried

A move in hand (the short form is not written, the move goes on: `after_1080.txt` T7, row
`I2348-S6`); the Search form up (the keyboard and the form stay: row `I2348-S7`); a wire and a
device selected; one pin of a device selected; one level down (Ctrl-e goes up and says no
short form: row `I2348-D2`); no display (rows `I2348-N2`, `I2349-W1`); a run's wait with no
form (row `I2349-W1`, and row `T2111-F1` of the tree); the Merge chooser up (the tree's row
`S2327-I7`, and the menu's entry in the user's form); the session log on (rows `L1` of both
suites: no line from a refusal or from the button, the log given again in a fresh xschem ends
as the session). Not tried: a second window or a detached tab (a form of the text form's name
that belongs to another window); the Command window closed by its corner; a read-only sheet; a
second ASE-L session; a campaign under way.

## Gaps I know of

- **The menu survey** left out the File menu, every tick box, the greyed entries and the
  entries that quit, save, open, print, simulate or start another program (the patterns are in
  `reh/sc/i.tcl`, `stepM`). One entry of the View menu waited for an answer the probe could not
  give (that start ended at its own watchdog); started again behind it, View > `Change current
  layer color` did not come back either and is named in `menus_said.txt`. The toolbar's buttons
  were not pressed for the list of issue 2348.
- **Keys not reached on the private display**: the wheel with Alt (openbox takes it), the
  chord Alt-Shift-c. Their doors are in the issue's list from the source.
- **The stock key set** was not started as a start line of its own.
- **Not driven in the user's form, door by door**: the three sentences of the same-cell key
  named above; the three doors of 2348 under a form that waits; a typed `xschem place_text`
  while a form is up; a real click on the button beside the Merge chooser; the button while a
  simulation or a campaign's point is under way; a form of another window.
- **Before the change, one pin of a device selected was not pressed in the user's form** (the
  red of row `I2348-S8` is its Before).
- `tests/select_same_cell.tcl`, `tests/text_size.tcl` and
  `tests/headless/test_cadence_descend_newwin_ro.tcl` are in no registration list; the last
  one calls a proc I changed: see "About my own runs".
- `doc/claude/TEST_LESSONS.md` was not read whole (its headings, and the lessons of
  `COMMON.md`); the two suites follow the suite of issue 2311 and its helpers.
- The rows call the procs of the keys; the keys themselves were pressed in the user's form
  (the runs above), not in the suites.

## Findings

### F1 MEDIUM (mine, cured before the hand-back; the driver's choice is open): the card's test stops what worked before

The card's rule, built as written (`xctx->semaphore >= 1`), also stopped `xschem place_text`
inside a run's wait and beside the Merge chooser, where the text form opens. Two rows of the
tree went red: `T2111-F1` of `test_descend_command_says_why_when_busy_2111` (display and
`--logdir`: a run's wait with the form of Tools > `Insert text` inside it) and `S2327-I7` of
`test_menu_tick_value_in_log_2327` (display and `--logdir`: the Merge chooser up, then the
toolbar's `Insert Text`). Logs: `logs/fam_test_descend_command_says_why_when_busy_2111_l.out`,
`logs/fam_test_menu_tick_value_in_log_2327_l.out`. The test was narrowed to the cause (a form
of the text form's Tk name is up); both suites are green again. To have the card's rule as
written, both rows must be turned and the text form no longer opens in those two states.

### F2 MEDIUM (older, on the item's road): with `Edit Properties` up the key `t` lets the selection go and opens nothing

The form of the key `q` does not raise the window's count and has the Tk name of the text
form. Measured before and after (`today2_768.txt`, `after2_768.txt`, `after2_1080.txt`, the
lines `B-q-form | the key t`). Under that form the keys Delete, `m`, `w`, `c` act too (Delete
took the selected resistor off the sheet). Cure for the key `t`: the same test in `case 't'`
of `callback()`, before `placed_alone()`. Not built: the card names the button.

### F3 LOW (older): the toolbar acts while a form of the window waits

With the Search form up: `Cut` and `Delete` take the selected device off the sheet, `Paste`
brings a paste into hand, `Undo` and `Redo` are carried out, the drawing tools are armed. The
table is in issue 2349's Limits (`today3_768.txt`). Not built: each needs its own thought.

### F4 LOW (older): the key `m` starts a move while the Search form or `Text input` waits

`after2_768.txt`, the lines `B-Search | the key m` and `B-Text-input | the key m`: ui_state 40.
Delete, `w`, `c` and `t` do nothing there. Not built.

### F5 LOW: ten more doors answer in the Command window alone

In issue 2348's Limits: six doors pressed with a real key (in seven states), four more read in
the source; the
menu bar gave none that the keys had not given (`menus_said.txt`). The same one line at each
sentence would cure each.

### F6 LOW: the button says nothing where it does nothing

Built silent, as the key is and as the card chooses. I judge that a designer who clicks
`Insert Text` with the Search form up does not see why nothing happened; `Push schematic` says
a line in the status line in the same state.

## What the driver must decide

(Chosen by the driver after this hand-back: 1 the narrow test stands; 2 one sentence, the key
too; 3 built; 4 built; 5 stands; 6 not built. See the second part.)

1. **F1, the reach of 2349's test** (issue 2349, Open 3): keep the narrow test, or the card's
   count test with rows `T2111-F1` and `S2327-I7` turned.
2. **F6, silent or one sentence** (issue 2349, Open 1).
3. **F2**: the key `t` under `Edit Properties`, one test in `case 't'`.
4. **F5, the rest of the list** (issue 2348, Open 1): which of the ten doors get the line.
5. **Which three were built** (issue 2348, Open 2): Ctrl-e, Alt-e and the text-size keys were
   my pick; `d` and Ctrl-Shift-n were the other candidates.
6. **F3, F4**: card them or leave them.

## Decisions that are the user's

What a designer would notice and the cards do not settle: the wording of the short forms
(issue 2348's two tables); whether a click that does nothing should say why (F6). I filed
nothing in the owed ledger.

## Choices the card does not spell out (each can be overruled)

- With nothing selected and no Library Manager the short form names the simplest way out
  (select an instance), not the Library Manager.
- The menu's entry leaves `# declined: xschem place_text`; the other option was no line.
- The quiz question went into the topic of issue 2321's questions.
- The test of issue 2349 asks for the form's Tk name, whoever owns the form.

## About my own runs

- **Time**: begun at 03:08:09; this section written at 04:14:56, both read from `date`. The
  guard never held a start of mine (my two `waits.log` are empty): no minute waited.
- **Every start** went through `ok_to_run.sh`, at `nice -n 15 ionice -c 3`, with `DISPLAY` and
  `WAYLAND_DISPLAY` unset and `AUDIT_DISPLAY=private` (a private Xvfb under openbox), one
  process tree at a time, `TMPDIR=/home/analog/t15/i`. Nothing started on the user's screen.
  No `kill`, `pkill` or `killall`, no sub-agent, no commit, `NUMBERING.md` not edited. No
  permission check refused a step.
- **Runs of mine that ended at a bound**, each at its own, none from outside:
  1. `today_768`, my first run in the user's form: the probe's watchdog (exit 7). The Tip of
     the day and the Library Manager lay over the sheet, and the Search form made itself again
     after the probe destroyed it. The probe was repaired (a real click on the tip's Close, a
     form closed by its own button) and the measure made again: `today2_768`, `today3_768`.
  2. the menu survey: `menus_1080` ended at the watchdog after 400 s (exit 7: an entry waited
     for an answer); with a bound of 8 s an entry, `menus_1` ended itself at View > `Change
     current layer color` (exit 5, the entry named); `menus_2` went to the end (exit 0).
  3. the first cut of suite 2349 on the old binary: `TIMEOUT` after 200 s on the display arm
     (with the count raised and no form up the old command opened `Enter text` and the row
     waited); the row now answers the form with `test_dialog_answer` and is a control.
  4. the harness moved long foreground commands of mine to the background; I read their ends
     from their logs.
- **`NORESULT`** for `test_cadence_descend_newwin_ro` under `run_suites.sh` (first family pass,
  both arms): that older suite, in no list, prints a banner of its own that the launcher does
  not know. Run directly on the final binary (`gated_xschem.sh --nogui --pipe -q --nolog
  --script`): `cadence_descend_newwin_ro headless: all checks passed`. The same way from
  `tests/`: `select_same_cell: all checks PASS`, `text_size: all checks PASS` (the second
  prints `write_backup(): cannot make /home/analog/g15i/buried_hilight/...`, a folder that is
  not there: older, nothing was written).
- **The binary** was built four times: the first cut (the count test), the narrow test, the
  base `src/scheduler.c` for the red of suite 2349, and my file back (`cmp` with my kept copy:
  the same), last at 03:56:32. Every `make -C src` serial, exit 0.
- **`/tmp`**: the newest `/tmp/Xschem.log*` before my first start was `17 20:36:51
  /tmp/Xschem.log`; after my last start it is the same. No start of mine wrote there. My runs'
  session logs (`Xschem.log`, `Xschem.log.1` to `Xschem.log.9` in `/home/analog/t15/i`) were
  removed at the end by their full names; the folder is empty.
- **Autosave files** (`*~.sch`, `*~.sym`) in the copy: 0 at the start, 0 at the end.
- **The simulator's link** (the coordinator's two notes: the build behind `~/.local/bin/ngspice`
  was replaced between 04:12:56 and 04:12:57): the one run of mine that can have been alive in
  that second is the direct run of `tests/select_same_cell.tcl` (the run before it ended at
  04:12:50, it ended at 04:13:04); it starts no simulator. The suites of mine that name one
  (`test_short_line_where_you_look_2321`, `test_dp_refused_short_2276`,
  `test_notice_in_log_and_status_field_1970`, `test_menu_tick_value_in_log_2327`,
  `test_startup_quiz`) had ended by 04:10:04; `test_ase_saved_results_1705` uses a stand-in.
  No run is owed again. I had not read the file's sha256 before the first note: there is no
  reading of mine from before the install. Read at 04:13:31 and at 04:14:56 it begins
  `ef172526b47403e3`.
- **Left in my probe folder** `/home/analog/gbs15/R15/I/`: the throwaway home of the runs in
  the user's form (`reh/home`), the logs, the pictures, the scripts. Nothing of mine is left
  in the copy beside the files listed above.

## Second part (18 December)

Built after the driver's choices on the first hand-back (`/home/analog/gbs15/R15/rulings15_I.md`,
1 to 7; brief `/home/analog/gbs15/R15/prompts/I1b.md`), in the same copy on top of the first
part; nothing committed. Probes and logs of this part: `/home/analog/gbs15/R15/I/p2/` and
`/home/analog/gbs15/R15/I/reh/logs/p2*.txt`. **Where this section and the sections above
differ, this section is the state**: the button is no longer silent, the key `t` is cured
under `Edit Properties`, and the doors listed above as left are built.

**Procs and functions changed or added in this part** (full names):

- `text_door_form_up_say` (new, `src/xschem.tcl`)
- the `place_text` branch of `xschem_cmds_p()` (`src/scheduler.c`): it asks that proc
- `case 't'` of `callback()` and `enter_deselect_mode()` (`src/callback.c`)
- `cadence::open_inst_sch_readonly`, `cadence::descend_to_last`, `cadence::deeploc_note`
  (`utils/cadence_nav.tcl`)
- `place_libmgr_selection`, `locate_selected_in_libmgr` (`utils/lib_mgr_helpers.tcl`)
- `busresize_apply` (`utils/bus_resize.tcl`), `bustranspose_apply` (`utils/bus_transpose.tcl`)
- `cadence::capture_lcv` (`utils/cadence_clip.tcl`)
- `toggle_pins_netlabels` (`utils/toggle_pins_netlabels.tcl`)
- `src/startup_quiz_bank.tcl`: one more question, `insert-text-while-a-form-is-up`, topic
  `Property form doors` (three with it)

## Cards

- card 612 (issue 2349), the driver's choices 1, 2 and 3: the narrow test stands; one
  sentence for the button, the entry and the key `t`; the key cured under `Edit Properties`.
  Built.
- card 795 (issue 2348), the driver's choices 4 and 5: the rest of the family gets the line;
  the three built first stand. Built.
- The driver's choice 6 (the toolbar's and the keys' other actions while a form is up): not
  built, as chosen. Choice 7: nothing to do.

## What is built in the second part

### Issue 2349: one sentence, the key too

**Before, measured on the copy as it stood** (rows of suite 2349 written first and run on the
binary of the first part, `p2/logs/red_test_insert_text_while_a_form_waits_2349_d.out`): under
the Search form, `Text input` and `Edit Properties` the button and the entry kept R1 and said
nothing (a blank status line, not held, nothing in the Command window); the key `t` said
nothing under the two forms that wait and, under `Edit Properties`, let R1 go; with the text
form itself up the button said nothing. What `wm title .dialog` answers: `Search`, `Text
input`, `Edit Properties`, `Enter text`.

**The change**: `text_door_form_up_say` answers 1 while a form of the text form's Tk name is
up and says the sentence: whole in the Command window (`ciw_echo`), its short form in the
status line of the window the editor is on (`xschem::short_say`), and in the form's own line
where the form is the instance's (`slickprop::limits_line`, as the tree's `form_up_say` does
for the same reason: that form lies over the status line). The status line's copy is taken
down when the form is closed (`form_line_down`, the tree's own). The `place_text` branch asks
it in place of its own test and then tells the wrapper of a menu's entry that the door did
nothing, as built before. `case 't'` asks it before the window's count is looked at and
leaves: the selection, a tool in hand and the form are not touched. With no such form up the
key goes on to the count, as before: inside a run's wait and beside the Merge chooser it does
nothing and says nothing (measured before this part: `after2_768.txt`, the line `B-Merge | the
key t`), and the button and the entry open the text form there (rows `T2111-F1`, `S2327-I7`,
green).

**After, in the user's form** (real clicks on the button, a real key `t` with the pointer over
the sheet, the entry invoked; `reh/logs/p2b_768.txt`, `p2b_1080.txt`, and `p2c_768.txt`,
`p2c_1080.txt` for the keys after the form is closed; pictures `reh/shots/p2b_*`): the table
is in the issue file. Under the Search form the status line's words are whole in view at
both sizes. Under `Edit Properties` the form lies over them at both sizes and the form's own
line carries the sentence, in view. **Under `Text input` the form lies over most of them at
both sizes** (F7). One key further on, by real keys, after each of the three forms was
closed and its command had come back: R1 still selected, the status line no longer says to
close the form, `u` changes nothing, the Delete key takes R1, `u` puts it back.

### Issue 2348: the rest of the family

**Before** (rows `I2348-R1` to `R10` written first and run on the helpers and the binary as
they stood, `p2/logs/red_test_same_cell_refusal_where_you_look_2348_d.out`): each door's whole
sentence in the Command window, a blank status line, not held.

**The change**: one `catch {xschem::short_say "..."}` right after each refusing `ciw_echo` of
the ten doors; no helper between (the calls differ in their tag and in what follows them, and
three doors of the first part are written the same way). In `locate_selected_in_libmgr` the
arm's short form is set beside its `why` and said once at the end. The table of every
sentence and its short form is in the issue file. No sentence of the Command window was
respelled: `/usr/bin/grep -rlF` of `tests/` and of the quiz bank for each literal found rows
in `test_libmgr_raise_1738`, `test_wave_keep_selected_2161`, `tests/cadence_clip.tcl` and one
quiz proof; all green below.

**A correction of the first part**: Alt-Shift-c and Ctrl-Shift-t DO reach their doors by a
real key on the private display (`p2b_768.txt`, `p2b_1080.txt`); the first survey listed them
as not reached. Only the wheel with Alt is taken by the window manager.

**After, in the user's form**: the eight keys pressed with nothing selected and with a wire
selected at both sizes; every short form these states reach read off the status line, held;
the selection and the sheet as they were; the widest needs 697 of 874 pixels.
**Ctrl-Alt-s**: the Library Manager comes to the front and has the keyboard (its library
list) after the key; the Command window's line `window 2 activated: Library Manager` is the
same as in the first part's survey (`keys_1080.txt`), where the keyboard itself was not read:
**there is no reading of the keyboard from before the change**; the raise is `xschem
library_manager`, which is not touched. The short form is in the schematic window's status
line; at 1366x768 the Library Manager lies over its first 280 pixels (F8).

## Rows of the second part, and how each was seen red

All red runs are on the copy as it stood before the change the row is about: the rows were
written first.

| row | arm | red before, as printed | green after |
|---|---|---|---|
| `I2349-F1` (Search: button, entry, key) | display, `--logdir` | `{button R1 Search 1 1 0 { } {} {} nolog 1} ...`: not held, a blank line, no sentence, for all three | yes |
| `I2349-F4` (`Edit Properties`: button, entry, key; then Delete and `u`) | display, `--logdir` | `{key {} {Edit Properties} 1 1 0 ...`: the key let R1 go; no sentence from any; after the form `{} {0 0} 0`: nothing selected, Delete took nothing | yes |
| `I2349-F5` (`Text input`) | display, `--logdir` | `{button R1 {Text input} 1 1 0 { } {} ...`: no sentence from any | yes |
| `I2349-F6` (the text form itself, the button again) | display, `--logdir` | `{{R1 {Enter text} 1 1 0 { } {}} 1}` | yes |
| `I2349-F2` (the line comes down with the form; `u`, Delete, `u`) | display | `{{1 1} R1 1 1 {1 0} 0}` with the line that takes it down out of `src/xschem.tcl` (`p2/logs/red2_*`; my file put back and compared) | yes |
| `I2348-R1` to `I2348-R10` | display | each `{{ } 0 {<the whole sentence>} 1}`: a blank status line, not held | yes |
| `I2349-W1`, `F3`, `L1` | their arms | green before and after (controls: a run's wait, no form up, the session log) | yes |

Row `I2348-R6` (Ctrl-Alt-s) first held "the keyboard is where the key found it": that was
true in the suite (the window manager had not yet answered) and false by a real key; the claim
is out of the row.

## What I ran in the second part

One row a suite, one column an arm, every run on the final binary and the final suites
(`p2/logs/verdicts_last.txt`, `verdicts_end.txt`); the figure is the check count:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_same_cell_refusal_where_you_look_2348` | PASS 6 (2 skip) | PASS 25 (2 skip) | PASS 26 (1 skip) |
| `test_insert_text_while_a_form_waits_2349` | PASS 3 (2 skip) | PASS 9 (1 skip) | PASS 10 |
| `test_short_line_where_you_look_2321` | PASS 7 (1 skip) | PASS 40 | PASS 38 (1 skip) |
| `test_dp_refused_short_2276` | PASS 4 (1 skip) | PASS 27 | PASS 27 |
| `test_notice_in_log_and_status_field_1970` | PASS 3 (3 skip) | PASS 11 | PASS 11 |
| `test_put_down_selects_2303` | PASS 27 (7 skip) | PASS 127 (11 skip) | PASS 431 |
| `test_text_edge_line_2310` | PASS 3 (1 skip) | PASS 3 (1 skip) | PASS 20 |
| `test_same_cell_key_selects_2311` | PASS 3 (1 skip) | PASS 3 (1 skip) | PASS 15 |
| `test_own_deselect_line_2278` | PASS 9 (1 skip) | PASS 9 (1 skip) | PASS 38 |
| `test_startup_quiz` | PASS 830 | PASS 915 | PASS 915 |
| `test_alt2_new_tab_and_menu_keys_1981` | PASS 6 (3 skip) | PASS 41 | PASS 41 |
| `test_libmgr_raise_1738` | PASS 4 (5 skip) | PASS 24 | PASS 24 |
| `test_descend_command_says_why_when_busy_2111` | not run | PASS 9 (1 skip) | PASS 11 |
| `test_menu_tick_value_in_log_2327` | not run | PASS 40 (1 skip) | PASS 43 |
| `test_door_refuses_while_another_command_waits_2110` | not run | PASS 14 (1 skip) | PASS 22 |
| `test_refusal_before_already_open_2075` | not run | PASS 31 | PASS 31 |
| `test_log_ends_as_session_2241` | not run | PASS 10 (1 skip) | PASS 73 |
| `test_run_key_log_line_2125` | not run | PASS 1 (1 skip) | PASS 16 |
| `test_thing_in_hand_given_up_by_u_2117` | not run | PASS 2 (1 skip) | PASS 36 |
| `test_text_placed_alone_2006` | not run | PASS 42 | PASS 42 |
| `test_escape_gives_up_a_started_line_2193` | not run | PASS 5 (1 skip) | PASS 65 |
| `test_close_quit_say_form_up_2265` | not run | PASS 35 (1 skip) | PASS 37 |
| `test_given_up_doors_leave_comment_2192` | not run | PASS 5 (1 skip) | PASS 32 |
| `test_key_mark_own_window_2078` | not run | PASS 36 | PASS 36 |
| `test_other_form_door_says_2263` | not run | PASS 13 (1 skip) | PASS 14 |
| `test_second_door_form_up_2166` | not run | PASS 33 | PASS 33 |
| `test_typed_line_keeps_commands_after_a_door_2296` | not run | PASS 13 | PASS 13 |
| `test_wave_keep_selected_2161` | not run | PASS 84 (1 skip) | PASS 90 |
| `test_log_pickup_and_clicks_2225` | not run | PASS 5 (1 skip) | PASS 48 |
| `test_walks_leave_window_1916` | not run | PASS 212 | PASS 212 |
| `test_pin_reach_one_grid_step_2305` | not run | PASS 41 (1 skip) | PASS 43 |
| `test_action_pos_2162` | not run | PASS 97 (3 skip) | PASS 99 (1 skip) |
| `test_netlist_keeps_selection_1923` | not run | PASS 159 | PASS 159 |
| `test_shape_draw_gate` | not run | PASS 424 | PASS 424 |
| `test_placement_preview_doors` | not run | PASS 212 | PASS 212 |
| `test_lib_manager_locate` | NORESULT | PASS 3 | not run |
| `test_close_window_force` | ; | PASS | not run |
| `test_deselect_mode` | PASS 9 | PASS 18 | not run |
| `test_cmdmode_descend_0201` | ; | PASS 130 | not run |
| `test_gesture_end_log` | not run | not run | PASS 32 |
| `test_cadence_window_hop_log` | not run | not run | PASS |
| `test_key_graph_context` | not run | not run | PASS 75 |
| `test_placement_wire_gate` | PASS 189 | not run | not run |
| `test_issue_stamp` | PASS 102 | not run | not run |
| `test_home_isolation` | PASS 123 | not run | not run |
| `test_ase_saved_results_1705` | PASS 85 | not run | not run |
| `test_registered_banner_1626` | PASS 10 | not run | not run |
| `test_no_untitled_litter` | PASS 30 (2 skip) | not run | not run |
| `test_selflog_grep_guard` | PASS 392 | not run | not run |
| `test_audit_classifier` | PASS 75 | not run | not run |
| `test_callback_argc` | PASS 50 | not run | not run |

"not run" means not run in this part. Not green on the arm with no display, each by its own
word: `test_close_window_force` and `test_cmdmode_descend_0201` skip themselves (`needs
Tk/X`); `test_lib_manager_locate` (in no list; its header: `Needs X`) gives no result there
and passes on the display.

The older cases of the doors touched that are in no list and print a banner of their own, run
directly under xschem (`p2/direct.sh`, `p2/logs/direct_*.out`): `tests/select_same_cell.tcl`,
`tests/text_size.tcl`, `tests/cadence_note_nav.tcl`, `tests/bus_resize.tcl`,
`tests/bus_transpose.tcl`, `tests/cadence_clip.tcl`: `all checks PASS` each;
`tests/headless/test_cadence_descend_newwin_ro.tcl`: `all checks passed`;
`tests/pin_gestures.tcl` on the private display: `RESULT: ALL PASS` (with no display it skips
itself).

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15i`: `terminators: 2 (want 2)`,
`hcases: 606 entries`, `dcases: 595 entries`, both ending at `test_no_untitled_litter`,
`dups=0`, `quiz: complete=1 questions=633 dups=`, `stray entries outside the lists: 0`.
`make -C src`, serial, behind the guard, after each change of a C file: exit 0, no warning.

## Files changed in the second part (`git status --short` of the copy, whole)

```
 M src/callback.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/run_regression.tcl
 M utils/bus_resize.tcl
 M utils/bus_transpose.tcl
 M utils/cadence_clip.tcl
 M utils/cadence_nav.tcl
 M utils/lib_mgr_helpers.tcl
 M utils/select_same_cell.tcl
 M utils/text_resize.tcl
 M utils/toggle_pins_netlabels.tcl
?? doc/claude/issues/2348-a-refusal-of-the-same-cell-key-is-said-short-where-you-look-and-three-more-doors-with-it.md
?? doc/claude/issues/2349-the-toolbars-insert-text-while-a-form-of-the-window-waits-does-what-the-key-does-nothing.md
?? doc/claude/left_1915_batch/receipts/R15-I-fix.md
?? tests/headless/test_insert_text_while_a_form_waits_2349.tcl
?? tests/headless/test_same_cell_refusal_where_you_look_2348.tcl
```

## What changed that nobody asked for (second part)

1. Under `Edit Properties` the sentence also stands in the form's own line (the form grows by
   one line). Not asked; the tree's `form_up_say` does it where a door is refused under that
   form, and without it the sentence is under the form at both sizes.
2. The status line's copy of the sentence is taken down when the form is closed.
3. More than the seven sentences and the four doors: the refusing sentences of the same
   procs named here got their short form (Ctrl-Shift-n three more, Ctrl-Alt-d one more,
   Ctrl-Alt-s two more, Alt-Shift-c all four, the toggle all six). (As first written this
   said "every refusing sentence of the same ten procs": that was false. `no symbol view
   for ...` of `place_libmgr_selection`, the sentence of Alt-e stopped below the top, the
   three of `cadence::descend_instnames`, `already editable`, `already read-only` and
   `cannot step the highlight style cursor` had none; the repair pass below adds them.)
4. Ctrl-Alt-s used to get the window (nothing selected, a sheet of no library) says no short
   line: the helper's own comment calls it no mistake.
5. One tip-of-the-day question.

## Gaps I know of (second part)

- **No reading from before the change in the user's form** for this part: the Before of the
  rows is the suite on the copy as it stood. For Ctrl-Alt-s the keyboard was not read before.
- **Not pressed anywhere**: the rows of the issue's table named there (an instance with no
  schematic, a cell not found, a read-only sheet, a symbol view, a failed conversion); a typed
  `xschem place_text` with a form up; the doors with a form of ANOTHER window up; the wheel
  with Alt.
- **The suite's keys** are given to the canvas through the binding (`event generate`, after
  the canvas is given the keyboard), not by the X server; the real keys are in the runs in
  the user's form.
- **Two windows or a detached tab** were not tried in this part either.
- The quiz question's proof reads the two C lines and the proc's short form; it does not
  press a key.

## Findings (second part)

### F7 MEDIUM: under `Text input` the form lies over the sentence

`Text input` opens at the pointer and is 90 columns wide. In my runs at 1366x768 and at
1920x1080 it lay over the status line from its left edge on: the words in view were ``Close
the form `Tex`` (pictures `reh/shots/p2_768_Text-input.png`, `p2_1080_Text-input.png`). The
way out comes first, so those words still say what to do; the form's name and the rest are
under the form, and the Command window is under the schematic window. That form has no line
of its own. Cure: a line in the form, as the instance's form has. Not built.

### F8 LOW: Ctrl-Alt-s at 1366x768: the Library Manager lies over the start of the short form

The key raises the Library Manager; in the layout the start line gives at 1366x768 it lies
over the first 280 pixels of the status line (`p2b_768.txt`, the line `R | Ctrl-Alt-s | wire |
the status line's label ...`: `windows of ours over it: {.libmgr}`); at 1920x1080 it does not.
The Library Manager has a status row of its own, and the keyboard is there after the key.
Cure: say the short form in that row too. Not built.

### F9 LOW (mine, repaired): a row claimed the keyboard stays at Ctrl-Alt-s

See under the rows: true in the suite, false by a real key. The claim is out; the issue file
says where the keyboard is.

### F10 LOW (older): the older cases of `tests/`, run directly as their headers say, leave files beside a tracked fixture

`tests/bus_resize.tcl`, `tests/bus_transpose.tcl`, `tests/cadence_clip.tcl` and
`tests/cadence_note_nav.tcl` edit the tracked sheet `tests/buried_hilight/a.sch` and end
without saving. Run one after the other from `tests/`, they left an autosave file `a~.sch`
there, and the next one kept it as `a_unsaved_20261218_044239.sch` (the tree's rule for an
autosave another session left; the line is in `p2/logs/direct_cadence_clip.out`). None of the
four is in a registration list. I removed both files by their full names; the tracked sheet
was not changed.

## What the driver must decide (second part)

1. **F7**: a line in the form `Text input` for a sentence said while it is up.
2. **F8**: the short form in the Library Manager's own status row at Ctrl-Alt-s.
3. **The form's own line under `Edit Properties`** and **the take-down at the form's close**
   were not asked: keep or take out.
4. **The quiz question** went into `Property form doors` (the topic of the first part's
   question is full).
5. **F10**: the four older cases that leave files beside a tracked fixture: a card, or leave.

## About my own runs (second part)

- **Time**: this part begun at 04:17:27; this section written at 04:47:19, both read from
  `date`. The guard never held a start of mine (the three `waits.log` are empty): no minute
  waited.
- **Every start** went through `ok_to_run.sh`, at `nice -n 15 ionice -c 3`, with `DISPLAY` and
  `WAYLAND_DISPLAY` unset and `AUDIT_DISPLAY=private`, one process tree at a time,
  `TMPDIR=/home/analog/t15/i`. Nothing started on the user's screen. No `kill`, `pkill` or
  `killall`, no sub-agent, no commit, `NUMBERING.md` not edited. No permission check refused
  a step. No run of this part ended at a bound.
- **The binary** was built twice in this part, serial, exit 0, no warning: at 04:21:32 (the
  two C places of issue 2349) and at 04:25:34 (the key `d`). `src/xschem.tcl` changed once
  after that (the line that takes the status line's copy down), which the binary reads at
  its start. For the red of row `I2349-F2` that line was out of the file for one run; my
  file was put back and compared (`cmp`: the same).
- **What my runs left in the copy, and what I removed**: the two files of F10, by their full
  names. Autosave files (`*~.sch`, `*~.sym`) in the copy at the end: 0.
- **`/tmp`**: the newest `/tmp/Xschem.log*` is still `17 20:36:51 /tmp/Xschem.log`: no start of
  mine wrote there. My runs' six session logs in `/home/analog/t15/i` were removed by their
  full names; the folder is empty.
- **The simulator's link**: every run of this part began after 04:12:57. The file's sha256
  read at 04:43:07 and at 04:46:45 begins `ef172526b47403e3`. No suite of mine cares: the ones
  that name a simulator (`test_short_line_where_you_look_2321`, `test_dp_refused_short_2276`,
  `test_notice_in_log_and_status_field_1970`, `test_menu_tick_value_in_log_2327`,
  `test_startup_quiz`) are green on the new build.
- **The probe** (`reh/sc/i.tcl`) gained a step for the other doors' real keys, the status
  line's place under each form, the form's own line, and the keys after each form's command
  has come back; its first cut pressed those keys while the form's command had not yet
  returned (`p2b_*.txt`: they did nothing under the two forms that wait), so the runs
  `p2c_*.txt` were made.


## Repair pass after the second reading (18 December)

The second reading (`/home/analog/gbs15/driver/verify15_I.md`) found no serious fault, two
older siblings and six small things. This pass builds the driver's choices 12 to 18 (which
the user can overrule; choice 19 is a note only) in the copy `/home/analog/g15i` as the
second part left it. Nothing is committed. My folder: `/home/analog/gbs15/R15/I/r1/` (the
probe in the user's form is the reader's own, copied to `r1/v/` with my paths; its logs are
`r1/v/logs/`, its pictures `r1/v/shots/`).

## Cards

- card 612 (issue 2349): the right-click menu's `Insert text` asks the same question as the
  three other doors and says the same sentence (choice 12); one binding a form (choice 18);
  the Limit names every form that can lie over the sentence (choice 15). Built.
- card 795 (issue 2348): nine more sentences of the key set get a short form (choice 13);
  Ctrl-Alt-s says its short form in the Library Manager's own status row too (choice 14);
  five procs answer what they answered (choice 16); rows for the three changes no row saw
  (choice 17). Built.
- card 862 (the toolbar's and the keys' other actions while a form is up): not built, as
  chosen (choice 19); nothing of it was touched.

## What is built in the repair pass

### Choice 12: the fourth door of the text form

**Measured first** on the copy as it stood, a real right click on the empty sheet and a real
click on the menu's entry (`r1/v/logs/Pnow_768.txt`): with no form up the entry opens `Enter
text` and writes NO line into the session log (nor when the form is closed); with the
instance's `Edit Properties` up and nothing selected the entry opened nothing and said
nothing (the status line kept the pointer's readout, the Command window and the log gained
nothing); with `Text input` up the right click brought no menu at all, so the door is not
there (the Search form: the same, pressed after the build, `r1/v/logs/C_768.txt`, the lines `P3`).

**ONE helper, not the test a fourth time**: `text_door_refused()` (`src/callback.c`, declared
in `src/xschem.h`) asks `text_door_form_up_say` and answers 1 where the sentence was said.
`callback()`'s `case 't'`, `context_menu_action()`'s `place text` case and the `place_text`
branch of `xschem_cmds_p()` (`src/scheduler.c`) each call it before they change anything.
Why one function: the fault was a door that had been left out of a test written door by
door; with one name a fifth door (or a reader) finds the three callers by one search, and
the test itself (the Tk name, the display) is written once. The branch of `place_text`
keeps its own next line (`door_press_declined`, the comment a menu's wrapper leaves), which
the key and the right-click entry do not write: the entry wrote no line before and writes
none now.

**After**, the same steps (`r1/v/logs/B_768.txt`, `B_1080.txt`, the lines `P1`): under `Edit
Properties` the entry leaves the form and the keyboard where they were and says the
sentence in the status line (held), whole in the Command window and in the form's own line;
the session log gains nothing.

### Choice 13: the sentences that were still in the Command window alone

Each literal was looked for in `tests/` and in the quiz bank first; no Command-window word
was respelled. One `catch {xschem::short_say ...}` right after each sentence:

| the door | the Command window, as before | the status line |
|---|---|---|
| Ctrl-Alt-n, the picked cell has no symbol view (`place_libmgr_selection`) | `no symbol view for <lib>/<cell>` | `Place: no symbol view for <lib>/<cell>` |
| Alt-e stopped below the top (`cadence::return_to_top`) | `return-to-top stopped at <path> (unsaved edits)` | `Return to top: stopped at <path>, unsaved edits there` |
| the way down of Alt-x and Ctrl-Alt-d (`cadence::descend_instnames`) | `cannot return to top to begin descent` | `Descend: could not return to the top to begin` |
| | `instance '<name>' not found while descending to <names>` | `Descend: instance '<name>' is not found on the way down` |
| | `cannot descend into '<name>'` | `Descend: cannot descend into '<name>'` |
| Ctrl-2 on an editable sheet (`cadence::make_editable`) | `<sheet>: already editable` | `Already editable` |
| Ctrl-Shift-2 on a read-only sheet (`cadence::make_readonly`) | `<sheet>: already read-only` | `Already read-only` |
| Alt-minus where the style cannot be stepped (`cadence::prev_hilight_style`, `utils/hilight_style_nav.tcl`) | `cannot step the highlight style cursor: <why>` | `Highlight style: the cursor could not be stepped` |

`already editable` and `already read-only` are no refusals: they are the word of what is
(the sheet is so already and the key had nothing to do). The short form says that in two
words, where the designer looks. `cadence::descend_instnames` still answers 0 at each of its
three failures. The second
part's sentence "every refusing sentence of the same ten procs got its short form" was
false when it was written (the reader's F2); with these it holds for the procs the reader
listed, and Ctrl-minus with a wire selected stays a Limit of issue 2348 (it says nothing in
either place).

**By real keys in the user's form** (`B_768.txt`, `B_1080.txt`, the lines `N1` to `N7`):
Ctrl-Alt-n with `sky130_tests/test_jfet` picked (no symbol view), Ctrl-2 on the editable
sheet, Ctrl-Shift-2 twice and Ctrl-2 back, Alt-x with a remembered place the probe put
there (a name that is no device; R1, which has no schematic). Each short form was read off
the status line, held, whole in view at both sizes; the Command window gained the sentence
as before; the session log gained nothing from a refusal.

### Choice 14: Ctrl-Alt-s in the Library Manager's own status row

`locate_selected_in_libmgr` puts the line that the schematic window's status line shows
into the Library Manager's status row too (`libmgr::status`), after the raise. **What else
writes that row and how long a line stays**: every door of the Library Manager calls
`libmgr::status` with its own line (`library: ...`, `opened ...`, `no <view> view for ...`,
`select a library first`, the results of copy, rename, delete, check in and out); the proc
sets the label's text and nothing takes it down: a line stands until the next call. The
schematic window's status line keeps its short form (held, as before). The keyboard after
the key is where it was before the change: on the Library Manager's library list
(`.libmgr.pw.lib.lb`, lines `N8`, `N9`).

At 1366x768 the Library Manager lies over the first part of the schematic window's line
(46 of 87 characters in view, none of the first words) and its own row shows the line whole
(`r1/v/shots/B_768_N8.png`); at 1920x1080 both are whole.

**One thing more, found by my own probe after the build** (`r1/v/logs/A_768.txt`, line
`N10`): because that row has no reading time, the refusal's line still stood there when the
key was next used to get the window (nothing selected, a sheet of no library: no mistake,
no short form). The proc now takes down a line of its own that the row still shows before
it does anything else (`B_768.txt`, `B_1080.txt`, line `N10`: the row is empty).

### Choice 16: the procs answer what they answered

A `return` after the short form where the sentence had been the proc's last command:
`cadence::return_one_level`, `cadence::open_inst_sch_readonly`, `cadence::deeploc_note`
(`utils/cadence_nav.tcl`), `cadence::capture_lcv` (`utils/cadence_clip.tcl`), and
`locate_selected_in_libmgr` (`utils/lib_mgr_helpers.tcl`), which had the same fault by my
own last line. Each answers the empty string again (row `I2348-R16`).

### Choice 18: one binding a form, the figure, the Join

`text_door_form_up_say` adds its `<Destroy>` binding only where the form does not carry it
yet: after three refusals under one form the count is 1 (row `I2349-F1`; it was 3; by a
hand: line `P1 after the toolbar's Insert Text, the third refusal` of `B_768.txt` and
`B_1080.txt`). The figure of the OK button's edge is out of issue 2349's file. `## Join`
above (the first section of this receipt) is whole now.

### Choice 17: rows for the three changes no row saw, and the hook

- the device with no schematic under Ctrl-Shift-n: a third case in row `I2348-R3`;
- the note that names no cell under Ctrl-Alt-s: a second case in row `I2348-R6`;
- the short form told to the Command window too: one more element in what every door of
  rows `I2349-F1`, `F4`, `F5` and `F7` answers (the lines told there that begin as the short
  form does; it must be none).
- `S2348_UTILS` now swaps every helper the suite sources (`helper_file`), the three of the
  display band and `hilight_style_nav` included.

### Choice 15: measured first; nothing built

Only the instance's `Edit Properties` has a line of its own (`slickprop::limits_line` acts
where the form has the rows' pane). With that line up, by a real click on the device, the
real key `q`, a real click on the empty sheet and the real key `t`
(`B_768.txt`, `B_1080.txt`; the form's and the buttons' rows are in the lines named):

| the form | 1366x768 | 1920x1080 |
|---|---|---|
| R1, two properties (`P1`) | the line up: OK, Apply, Cancel whole (the form with no line was measured by the reader) | the same |
| I1, eight properties (`R4`) | grows by the line and is moved up; buttons whole | the same |
| R2, fourteen properties (`R5`) | as tall as the screen lets it be: keeps its size, the rows' pane (it scrolls) gives the line its height; buttons whole | grows by the line and is moved up; buttons whole |
| R1, twenty-two properties (`R1`) | as R2 at this size; buttons whole | as R2 at this size; buttons whole |
| the form of a text (`Enter text`, `R2`) | no line of its own; the form is as it was; buttons whole | the same |
| a symbol's own form (`Text input`, `devices/res.sym` in a second tab, `R3`) | no line of its own; the form is as it was; its buttons are at its top, whole | the same |

Pictures: `r1/v/shots/B_768_R1.png`, `B_768_R4.png`, `B_768_R5.png`, `B_768_R2.png`,
`B_768_R3.png` and the same names with `B_1080`. No form was found with no room for the
line, so "the line is not shown in a form that has no room for it" was not built. Issue
2349's Limit now names Search (whole in view), `Text input` and the text form itself (the
first words in view with the form opened mid-sheet; not in view with the form further left,
which is the reader's measurement).

## Rows of the repair pass, and how each was seen red

| row | what it holds | seen red |
|---|---|---|
| `I2349-F7` (new) | the right-click entry under `Edit Properties`: the sentence in three places, nothing made, no log line | on the copy as it stood: no held line, no sentence, no form line (`r1/logs/red_test_insert_text_while_a_form_waits_2349_d.out`) |
| `I2349-F1` (two elements more) | one binding after three refusals; the short form not told to the Command window | the count was 3 on the copy as it stood (the same file); the second element on a change that tells it there too: `F1`, `F4`, `F5`, `F7` red (`r1/logs/m6x_*_d.out`; `src/xschem.tcl` changed for that one run, put back and compared byte for byte) |
| `I2348-R3` (a case more) | Ctrl-Shift-n on a device with no schematic | on helpers with that short form taken out (`S2348_UTILS=r1/mut`, `r1/logs/mut_*_d.out`, `_l.out`) |
| `I2348-R6` (a case and two elements more) | the note that names no cell; the Library Manager's row; no stale line in it | the note's case on the same changed helpers; the row on the copy as it stood (it read `select a library`); the stale line before its cure (`r1/logs/red2_*_d.out`) |
| `I2348-R11` to `I2348-R15` (new) | choice 13's sentences, each by the key set's own binding given to the canvas | on the copy as it stood (`r1/logs/red_test_same_cell_refusal_where_you_look_2348_d.out`) |
| `I2348-R16` (new) | the five procs answer nothing | on the helpers as the second part left them (`S2348_UTILS=/home/analog/gbs15/R15/snap_I2/utils`): it got `{0 0 0 0 0}` (`r1/logs/snap_*_d.out`) |
| `I2348-R8` to `I2348-R10` | (rows of the second part) | on Before's helpers through the hook (`S2348_UTILS=/home/analog/g15l/utils`, `r1/logs/before_*_d.out`): 21 rows red, `R8`, `R9` and `R10` among them (`S1 S3 S4 S5 S7 S8 D1` and `R2` to `R15`; `R1` is the key `d`, which is in the binary) |

Rows `I2348-R13` (the remembered place is put there by the row), `R14` (the way up is made
to stay: a save question answered Cancel is stood in for) and `R15` (the editor's step is
made to fail) say so in their names. Row `R12` gives the canvas `Control-Key-at` for
Ctrl-Shift-2: a generated `Control-Shift-Key-2` arrives as the keysym `at` and reaches no
binding of that name (measured: the sheet did not turn read-only).

## What I ran in the repair pass

Every start behind the guard, niced, off screen on a private display, TMPDIR
`/home/analog/t15/i`, one process tree at a time. The binary: `src/xschem` linked 06:14:13
(serial `make`, 0 errors; the header changed, so the first build of the pass compiled every
file; why there is a third link is under "About my own runs"). The table is the last pass,
run whole on that binary and on the final text of both suites:

71 suites, 142 runs:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_same_cell_refusal_where_you_look_2348` | PASS 6 (2 skip) | PASS 31 (2 skip) | PASS 32 (1 skip) |
| `test_insert_text_while_a_form_waits_2349` | PASS 3 (2 skip) | PASS 10 (1 skip) | PASS 11 |
| `test_short_line_where_you_look_2321` | PASS 7 (1 skip) | PASS 40 | PASS 38 (1 skip) |
| `test_dp_refused_short_2276` | PASS 4 (1 skip) | PASS 27 | PASS 27 |
| `test_notice_in_log_and_status_field_1970` | PASS 3 (3 skip) | PASS 11 | PASS 11 |
| `test_put_down_selects_2303` | PASS 27 (7 skip) | PASS 127 (11 skip) | PASS 431 |
| `test_text_edge_line_2310` | PASS 3 (1 skip) | PASS 3 (1 skip) | PASS 20 |
| `test_same_cell_key_selects_2311` | PASS 3 (1 skip) | PASS 3 (1 skip) | PASS 15 |
| `test_own_deselect_line_2278` | PASS 9 (1 skip) | PASS 9 (1 skip) | PASS 38 |
| `test_startup_quiz` | PASS 830 | PASS 915 | PASS 915 |
| `test_alt2_new_tab_and_menu_keys_1981` | PASS 6 (3 skip) | PASS 41 | PASS 41 |
| `test_libmgr_raise_1738` | PASS 4 (5 skip) | PASS 24 | PASS 24 |
| `test_descend_command_says_why_when_busy_2111` | not run | PASS 9 (1 skip) | PASS 11 |
| `test_menu_tick_value_in_log_2327` | not run | PASS 40 (1 skip) | PASS 43 |
| `test_door_refuses_while_another_command_waits_2110` | not run | PASS 14 (1 skip) | PASS 22 |
| `test_refusal_before_already_open_2075` | not run | PASS 31 | PASS 31 |
| `test_log_ends_as_session_2241` | not run | PASS 10 (1 skip) | PASS 73 |
| `test_run_key_log_line_2125` | not run | PASS 1 (1 skip) | PASS 16 |
| `test_thing_in_hand_given_up_by_u_2117` | not run | PASS 2 (1 skip) | PASS 36 |
| `test_text_placed_alone_2006` | not run | PASS 42 | PASS 42 |
| `test_escape_gives_up_a_started_line_2193` | not run | PASS 5 (1 skip) | PASS 65 |
| `test_close_quit_say_form_up_2265` | not run | PASS 35 (1 skip) | PASS 37 |
| `test_given_up_doors_leave_comment_2192` | not run | PASS 5 (1 skip) | PASS 32 |
| `test_key_mark_own_window_2078` | not run | PASS 36 | PASS 36 |
| `test_other_form_door_says_2263` | not run | PASS 13 (1 skip) | PASS 14 |
| `test_second_door_form_up_2166` | not run | PASS 33 | PASS 33 |
| `test_typed_line_keeps_commands_after_a_door_2296` | not run | PASS 13 | PASS 13 |
| `test_wave_keep_selected_2161` | not run | PASS 84 (1 skip) | PASS 90 |
| `test_log_pickup_and_clicks_2225` | not run | PASS 5 (1 skip) | PASS 48 |
| `test_walks_leave_window_1916` | not run | PASS 212 | PASS 212 |
| `test_pin_reach_one_grid_step_2305` | not run | PASS 41 (1 skip) | PASS 43 |
| `test_action_pos_2162` | not run | PASS 97 (3 skip) | PASS 99 (1 skip) |
| `test_netlist_keeps_selection_1923` | not run | PASS 159 | PASS 159 |
| `test_shape_draw_gate` | not run | PASS 424 | PASS 424 |
| `test_placement_preview_doors` | not run | PASS 212 | PASS 212 |
| `test_context_menu_descend_edit` | not run | PASS 3 | PASS 3 |
| `test_context_menu_descend_refusal_0249` | not run | NORESULT | PASS |
| `test_context_menu_log` | not run | PASS 8 | PASS 8 |
| `test_arm_need_2239` | not run | PASS 25 | PASS 25 |
| `test_delete_gives_up_a_placement_2260` | not run | PASS 21 (1 skip) | PASS 24 |
| `test_draw_key_gives_up_a_move_2259` | not run | PASS 124 (1 skip) | PASS 129 |
| `test_paste_gives_up_a_move_2286` | not run | PASS 24 (1 skip) | PASS 27 |
| `test_paste_at_log` | not run | PASS | PASS |
| `test_selection_dim_1769` | not run | PASS 92 (2 skip) | PASS 94 |
| `test_tab_menu_save_names_its_tab_2344` | not run | PASS 28 | PASS 28 |
| `test_cadence_descend_newwin_ro` | not run | NORESULT | NORESULT |
| `test_descend_newwin_return` | not run | PASS | PASS |
| `test_copy_retarget` | not run | PASS 201 | FAIL (2 FAILED (199 passed)) |
| `test_lib_new_path_guards_0799` | not run | PASS 55 | PASS 55 |
| `test_rdw_keys_1245` | not run | PASS 107 | PASS 107 |
| `test_descend_goback_selflog` | not run | PASS | PASS |
| `test_rotmove_drop_log` | not run | PASS | PASS |
| `test_save_reload_copy_selflog` | not run | PASS | PASS |
| `test_shape_setprop_log` | not run | PASS | PASS |
| `test_sympin_drop_log` | not run | PASS | PASS |
| `test_lib_manager_locate` | NORESULT | PASS 3 | not run |
| `test_close_window_force` | ; | PASS | not run |
| `test_deselect_mode` | PASS 9 | PASS 18 | not run |
| `test_cmdmode_descend_0201` | ; | PASS 130 | not run |
| `test_gesture_end_log` | not run | not run | PASS 32 |
| `test_cadence_window_hop_log` | not run | not run | PASS |
| `test_key_graph_context` | not run | not run | PASS 75 |
| `test_placement_wire_gate` | PASS 189 | not run | not run |
| `test_issue_stamp` | PASS 102 | not run | not run |
| `test_home_isolation` | PASS 123 | not run | not run |
| `test_ase_saved_results_1705` | PASS 85 | not run | not run |
| `test_registered_banner_1626` | PASS 10 | not run | not run |
| `test_no_untitled_litter` | PASS 30 (2 skip) | not run | not run |
| `test_selflog_grep_guard` | PASS 392 | not run | not run |
| `test_audit_classifier` | PASS 75 | not run | not run |
| `test_callback_argc` | PASS 50 | not run | not run |

Not a PASS in that table, each named:

- **`test_copy_retarget` on `--logdir`: 2 rows red** (`L25`, `L26`; 199 passed). The suite is
  registered in `hcases` alone and passes there (`--nogui`: PASS 201,
  `r1/logs/re1_test_copy_retarget_n.out`) and on the display (PASS 201). The two rows read the
  Command window whole; under `--logdir` what `L26` got has one line more than it wants, the
  echo of the row's own command (`libmgr::do_rename_cell dlib buf dlib rbuf`). No line they
  got is a line of this item (no `Locate:`, no `see the Command window`). It was not in my
  earlier lists and was not run on Before (Before's tree is read-only for me): finding F14.
- **`test_context_menu_descend_refusal_0249`: NORESULT on the display and with no display**
  (every run on the display and the one with none: each the same), PASS on `--logdir`. Its header
  gives `--logdir` as its form; with no log directory it ends without a banner. It is in no
  list.
- **`test_cadence_descend_newwin_ro`: NORESULT under `run_suites.sh`** (its banner is its
  own); run directly with no display: `cadence_descend_newwin_ro headless: all checks
  passed`.
- `test_lib_manager_locate` with no display (NORESULT: it needs X; PASS 3 on the display),
  `test_close_window_force` and `test_cmdmode_descend_0201` with no display (they skip
  themselves): as in the second part.

Also run:

- the older cases `tests/cadence_note_nav.tcl` and `tests/cadence_clip.tcl`, directly with
  no display: `all checks PASS` each. One of them left
  `tests/buried_hilight/a_unsaved_20261218_061213.sch` and `tests/buried_hilight/a~.sch`
  (the second part's F10); both removed by their full names, the folder is as tracked.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15i`: `hcases: 606 entries`,
  `dcases: 595 entries`, `dups=0` each, `quiz: complete=1 questions=633`, `stray entries
  outside the lists: 0`.
- `test_startup_quiz` (a question's `why` and proof changed): PASS on three arms, in the
  table.
- the red runs, the changed helpers and Before's helpers of the table of rows above
  (`r1/logs/verdicts_red.txt`, `verdicts_red2.txt`, `verdicts_before.txt`,
  `verdicts_mut.txt`, `verdicts_m6x.txt`, `verdicts_snap.txt`).
- the probe in the user's form (the user's start line, a copy of the user's settings in a
  throwaway HOME of mine, tabs on, real keys and a real pointer, openbox on a private Xvfb):
  `Pnow_768` (the copy as it stood), `A_768`, `B_768`, `B_1080`, `C_768`; each ended with
  exit 0 and no probe error.

## Files changed in the repair pass

`src/callback.c` (the helper, the right-click case, the key's line), `src/scheduler.c` (the
branch calls the helper), `src/xschem.h` (one declaration), `src/xschem.tcl`
(`text_door_form_up_say`: one binding a form), `src/startup_quiz_bank.tcl` (the question
`insert-text-while-a-form-is-up`: its `why` names the fourth door, its proof reads the
helper and its callers), `utils/cadence_nav.tcl`, `utils/cadence_clip.tcl`,
`utils/hilight_style_nav.tcl` (new in the item's list), `utils/lib_mgr_helpers.tcl`, the
two suites, the two issue files, this receipt. `git status --short` of the copy, whole:

```
M src/callback.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
 M utils/bus_resize.tcl
 M utils/bus_transpose.tcl
 M utils/cadence_clip.tcl
 M utils/cadence_nav.tcl
 M utils/hilight_style_nav.tcl
 M utils/lib_mgr_helpers.tcl
 M utils/select_same_cell.tcl
 M utils/text_resize.tcl
 M utils/toggle_pins_netlabels.tcl
?? doc/claude/issues/2348-a-refusal-of-the-same-cell-key-is-said-short-where-you-look-and-three-more-doors-with-it.md
?? doc/claude/issues/2349-the-toolbars-insert-text-while-a-form-of-the-window-waits-does-what-the-key-does-nothing.md
?? doc/claude/left_1915_batch/receipts/R15-I-fix.md
?? tests/headless/test_insert_text_while_a_form_waits_2349.tcl
?? tests/headless/test_same_cell_refusal_where_you_look_2348.tcl
```

## What changed that nobody asked for (repair pass)

1. The Library Manager's row loses a line of this key at the key's next press (above, under
   choice 14): found by my own probe, cured with one line, held by row `I2348-R6`.
2. `locate_selected_in_libmgr` got the same `return` as the four procs of choice 16.
3. Row `I2348-R16`, for what choice 16 restores.
4. The quiz question's `why` names the right-click entry (its proof had to change with the
   C lines; the suite of the quiz was run on three arms).
5. One line of mine in `cadence::open_inst_sch_readonly` was indented one column too far;
   put right.

## Gaps I know of (repair pass)

- **Alt-e stopped below the top, and the way down whose way up does not move, were not
  reached by a hand**: the probe's sheet has no level below, and the first needs a save
  question answered Cancel. Row `I2348-R14` gives the real bindings to the canvas one level
  down with the way up made to stay.
- **Alt-minus's refusal** needs the editor's step to fail; no state was found that makes it
  fail by a hand. Row `I2348-R15` makes it fail.
- **The right-click entry under a form that waits** is not a door: under the Search form and under `Text input` a real right click on the sheet
  brings no menu (`C_768.txt`, the lines `P3`; `Pnow_768.txt`, `B_768.txt` and `B_1080.txt`,
  the lines `P2`). Under the Search form it was pressed at 1366x768 only.
- **Choice 15's measurement is of four devices, one text and one symbol** on the probe's
  sheet at two sizes, with the form where the session put it. A form dragged to the lower
  edge of the screen before the line comes up was not tried.
- **`test_wave_markers`** names a proc of the touched helper file and was not run: it times
  out under `run_suites.sh` before this item (issue 1488).
- The rows of choice 17 were shown red by my own changes of the kind the reader named; the
  reader's own 16 changes were not all run again.

## Findings (repair pass)

### F11 LOW (mine, cured): the Library Manager's row kept the refusal's line when the key was next used to get the window

Above, under choice 14. Cured in this pass; the row is empty after the key's next press.

### F12 LOW (older, not mine, not touched): a symbol's own form at 1366x768 ends one row below the screen

`Text input` opened by `q` with nothing selected in `devices/res.sym` (a second tab) is
`90x40+619+0` there; its lower edge is at row 769 of 768 (`B_768.txt`, line `R3 the
symbol's own form`). Its buttons are at its top and whole. At 1920x1080 it is whole.

### F13 LOW (older, a Limit of issue 2349 already): the key `t` with a text's form up goes to the form

With the form of a note up (`Enter text`, the keyboard in its text field) and the pointer
over the sheet, the real key `t` is typed into the form (`B_768.txt`, line `R2 after the key
t`: nothing said, nothing changed on the sheet). The toolbar's button says the sentence
there.

### F14 LOW (older by reading, not shown by a run on Before): `test_copy_retarget` has two red rows on `--logdir`

Rows `L25` and `L26` read the Command window whole and get the echo of their own command with
it when the session log is on. The suite is in `hcases` alone, where it passes; it passes on
the display too. It names `libmgr::last_status`, which is why it came into this pass's list.
Nothing of this item is in what the rows got.

### F15 LOW (older, the suites' own; my runs took part): four suites write a fixed work folder in `/tmp`

`test_context_menu_descend_refusal_0249`, `test_descend_newwin_return`,
`test_descend_goback_selflog` and `test_save_reload_copy_selflog` each copy their fixture
into a folder of a fixed name in `/tmp` (named under "About my own runs"), whatever `TMPDIR`
is. They came into this pass's list because they drive the right-click menu or a proc of a
touched helper. Two runs of one of them at the same time on this machine would share the
folder. Nothing was removed by me.

### A lesson for `doc/claude/TEST_LESSONS.md`, not written there (another item's join may edit that file)

A generated `event generate .drw <Control-Shift-Key-2>` arrives with the keysym `at` on this
display and reaches no binding named `<Control-Shift-Key-2>`; generate `<Control-Key-at>` (Tk
sets the Shift state the keysym needs). A real Ctrl-Shift-2 reaches the door.

## What the driver must decide (repair pass)

1. **F11**: the cure takes the line down at the key's next press only. The row has no timer
   in the tree; a reading time for that row would be a change to the Library Manager's own
   status row and was not built.
2. **Choice 15**: nothing was built because every form measured had room. If a form dragged
   to the screen's lower edge matters, it is one more measurement.
3. **The gaps of choice 13** (Alt-e stopped below the top; the way up that does not move;
   Alt-minus): held by rows with a stand-in each, not by a hand.
4. **F14**: whether `test_copy_retarget`'s two rows on `--logdir` are to be measured on
   Before; the suite is not registered on that arm.
5. **F15**: four suites of the tree write into `/tmp` by a fixed name; my runs of them did.
   Whether the folders are to be removed, and whether those suites get a card.

## About my own runs (repair pass)

- **Time**: own work from 05:40:17 to 06:26:23 by `date` (80 minutes were given). **No guard
  wait**: both wait logs (`r1/logs/waits.log`, `r1/v/logs/waits.log`) are empty; no hold
  stood.
- **Builds**, serial, behind the guard, niced: 05:46:20 to 05:49:51 (the header changed:
  every file; 0 errors), 05:50:59 (`callback.c` after two comments were corrected; 0
  warnings, 0 errors), 06:14:13 (a link, see the next point).
- **A slip of mine with the build, repaired**: to read the warnings of `scheduler.c` alone I
  compiled it with the tree's own command line and meant the object for my folder; the
  output name was not replaced, so the compile wrote `src/scheduler.o` again at 06:14:02
  (0 warnings). `scheduler.c` carries its compile date and time, so the object and, after
  `make` linked it at 06:14:13, `src/xschem` have other bytes than the binary the last pass
  had run on (sha256 `907fcda7edca427d` before, `f7e32439a5d69626` after; the same size;
  `make -q` answers 0). The whole last pass was run again on the relinked binary; the
  table above is that second pass. The first pass's verdicts are
  `r1/logs/verdicts_last1.txt`: the same verdict on each of the 142 runs and the same count
  of checks on 140; the suite of issue 2348 has one check more on the display and with the
  log, the row `I2348-R16`, which was written between the two passes.
- **Nothing started on the user's screen**: every start had `DISPLAY` unset and
  `AUDIT_DISPLAY=private`. No `kill`, no sub-agent, no commit, no full regression.
- **`src/xschem.tcl` was changed for one run and put back** (the change that tells the short
  form to the Command window too): the copy kept in `r1/xschem_tcl_mine.tcl` was put back
  and compared byte for byte before anything else ran.
- **`/tmp`**: the newest `/tmp/Xschem.log*` is `17 20:36:51 /tmp/Xschem.log`, as at every
  reading before; no start of mine wrote there. **Four suites of this pass's list write a work
  folder of a fixed name in `/tmp`** (their own text, not `TMPDIR`), so starts of mine
  wrote into `/tmp`: `/tmp/ctxmenu_descend_refusal_work`
  (`test_context_menu_descend_refusal_0249`), `/tmp/descend_newwin_return_work`
  (`test_descend_newwin_return`), `/tmp/atom3_descend_goback_work`
  (`test_descend_goback_selflog`), `/tmp/atom4_save_reload_copy_work`
  (`test_save_reload_copy_selflog`). The first held files of 03:07 of another run before
  mine. I left all four: they are not my folders, and their names are shared by every run
  of those suites on this machine (finding F15). The emergency-save folders were not looked
  at. Other entries of `/tmp` newer than the start of the pass (`we33_release.sch`,
  `we33_stepwise.sch` of 06:13:21, `xschem_web_*` of 06:25:13) were made while no start of
  mine was alive.
- **TMPDIR `/home/analog/t15/i`**: empty at the end (the suites' throwaway homes were removed by their owners; nothing was left for me to remove).
- **Autosave files in the copy** (`*~.sch`, `*~.sym` outside the suites' scratch): 0.
- **The simulator's build behind `~/.local/bin/ngspice`**: sha256 begins `ef172526b47403e3`
  at 06:13 and at the end. No suite of mine cared.
- **Files my runs left in the copy and I removed**:
  `tests/buried_hilight/a_unsaved_20261218_061213.sch`, `tests/buried_hilight/a~.sch`.
- **Read-only trees**: nothing was written to `/home/analog/g15l`, `~/.xschem`, the private
  tree, the design workarea, an ngspice tree or a port folder. The probe's HOME is
  `r1/v/home`, made from the kept copy of the user's settings.

## Last small pass (18 December)

The closing read of the repair pass (`/home/analog/gbs15/driver/verify15_Ic.md`, findings F1
to F4) and the driver's choices 20 to 24, which the user can overrule. Built in the copy
`/home/analog/g15i` as the repair pass left it (that state: `/home/analog/gbs15/R15/snap_I3/`).
No C file changed, so nothing was built. Nothing is committed. My folder:
`/home/analog/gbs15/R15/I/s1/`; the probe in the user's form is the one of the repair pass
(`/home/analog/gbs15/R15/I/r1/v/`, logs `G_768.txt`, `G_1080.txt`).

## Cards

- card 612 (issue 2349): the fifth door of the text form, Ctrl-Alt-d with nothing selected
  and a place remembered, asks first and says the one sentence (choice 20); the tip's proof
  proves the right-click door and the key each by itself (choice 22). Built.
- card 795 (issue 2348): the Library Manager's row gives the key's line the status line's
  reading time (choice 21); the Limit about what a hand reaches made true (choice 23). Built.
- card 862 (the toolbar's and the keys' other actions while a form is up): not built, as
  chosen before; nothing of it was touched.

## What is built in the last small pass

### Choice 20: the fifth door of the text form

`cadence::place_note_prefilled` (`utils/cadence_nav.tcl`) has one line at its head: it asks
`text_door_form_up_say` and answers 0, which its one caller (`cadence::deeploc_note`) hands
on as "nothing done", before it touches the value the forms share. Before, with a form of
the text form's Tk name up, the key raised `window name "dialog" already exists in parent`
(Tk's `Application Error` box by a hand; the reader's rows X9, P9) and, under `Edit
Properties` and `Text input`, had already overwritten that shared value with the place.

The key reaches the proc under all three forms where the keyboard is on the sheet, so there
is a row each (`I2349-F8` `Edit Properties`, `F9` Search, `F10` `Text input`): nothing
raised, the form stays, the sentence in the status line (held) and whole in the Command
window, the form's own line under `Edit Properties`, no text made, the shared value as it
was, nothing in the session log.

By a real key in the user's form at 1366x768 and 1920x1080 (`G_768.txt`, `G_1080.txt`): with
no form up the key opens `Enter text` with the place in it, and Cancel makes no text (`S0`);
under `Edit Properties` with nothing selected (`S1`) and under the Search form after a click
on the sheet (`S2`) the sentence is said and no box comes; under `Text input` (`S3`) the
keyboard stayed in the form with the pointer on the sheet, so the key went to the form and
did nothing: no hand of mine reached the proc there.

Issue 2349 now names the doors: the three of `place_text()` that ask
`text_door_refused()`, the text's own property form with its older guard, and this one. Its
sentence about the right-click entry and the selection is true now (the menu offers the
entry only where nothing is selected).

### Choice 21: a reading time for the key's line in the Library Manager's row

`locate_selected_in_libmgr` (`utils/lib_mgr_helpers.tcl`) starts one timer when it puts its
line into the row; `locate_row_down` (new) takes the line down when the time is over, only
if `.libmgr.status` is still there and its text is still that line. The time is
`::locate_row_ms`, the helper's own number; row `I2348-R17` holds it equal to
`STATUSMSG_HOLD_MS` of `src/scheduler.c` (the editor's constant is not readable from Tcl). A
second refusal cancels the first timer and starts the time anew.

By a hand (`G_768.txt`, `G_1080.txt`, the lines `S4`): Ctrl-Alt-s with a wire selected; the
row shows the line about 1 s and about 3.5 s after the key and is empty about 7 s after it.
The keyboard is on the Library Manager's list throughout; nothing is raised or moved.

### Choice 22: the tip's proof, and Alt-minus

The proof of `insert-text-while-a-form-is-up` read one literal that stands in
`src/callback.c` twice. It now asks for the order of the two: the test BEFORE
`leave_wire_draw_for("Insert text");` (the right-click case) and one more AFTER it (the
key). Shown once in scratch share folders of mine, never in the tree
(`tclsh /home/analog/gbs15/R15/I/s1/proof_check.tcl`, its answer in
`s1/logs/proof_check.txt`): the proof as the bank has it answers 1 over the tree, 0 with
the right-click door's test taken out, 0 with the key's test taken out; the proof as it
stood answered 1 in all three.

Alt-minus's short form (`Highlight style: the cursor could not be stepped`) is reached by
no hand: `xschem decr_hilight_color` answers an error only where there is no window at all,
and a real key steps the style. The line stays; row `I2348-R15` holds it by making the step
fail and says so in its name.

### Choice 23: issue 2348's Limit

The Limit no longer says that Alt-e stopped below the top and the way down whose way up
does not move are out of a hand's reach: the closing reader reached both (one level down,
an unsaved edit, `Ask Save` answered Cancel; rows N7 and N8 of the report). Row
`I2348-R14`, with the way up made to stay, is as it was. Only Alt-minus stays out of reach.

### Choice 24: nothing built

## Seen beside, older

- `test_copy_retarget` has two red rows on the `--logdir` arm, on Before and After alike
  (the closing reader ran both); the regression never runs it on that arm (`hcases` alone).
- `test_context_menu_descend_edit` is red on `--nogui` on Before and After alike (the
  closing reader's run); it is in no list.
- Four suites write a work folder of a fixed name in `/tmp`:
  `test_context_menu_descend_refusal_0249`, `test_descend_newwin_return`,
  `test_descend_goback_selflog`, `test_save_reload_copy_selflog`.

## Rows of the last small pass, and how each was seen red

| row | what it holds | seen red |
|---|---|---|
| `I2349-F8`, `F9`, `F10` (new) | Ctrl-Alt-d with nothing selected and a place remembered, under `Edit Properties`, Search, `Text input` | on the copy as it stood, display arm: 3 FAILED (10 passed); each raised `window name "dialog" already exists in parent` and said nothing; under `Edit Properties` and `Text input` the shared value had changed (`s1/logs/red_test_insert_text_while_a_form_waits_2349_d.out`) |
| `I2348-R17` (new) | the row is empty when the reading time is over; the helper's time is the editor's | on the copy as it stood: the line was still there, and the helper had no time (`s1/logs/red_test_same_cell_refusal_where_you_look_2348_d.out`: 2 FAILED (32 passed), this row and the next) |
| `I2348-R18` (new) | a line the Library Manager wrote meanwhile stays | NOT red by the product on the copy as it stood (nothing took a line down then); its red in that first run was a fault of the row itself (it picked the library by a call the list does not have), put right. Red on a helper changed to take down whatever the row shows (`S2348_UTILS=s1/mut18`): 1 FAILED (33 passed) |
| `I2348-R19` (new) | nothing is raised when the Library Manager was closed meanwhile | red on a helper with the window's test taken out (`S2348_UTILS=s1/mut19`): 1 FAILED (33 passed), raised `invalid command name ".libmgr.status"` |

Rows `F8` to `F10` put the remembered place there themselves and take what the binding
raises with a stand-in for Tk's error box; rows `R17` to `R19` make the reading time short
and put the helper's own time back; each says so in its name or in the comment above it.

## Procs changed in the last small pass

`cadence::place_note_prefilled` (`utils/cadence_nav.tcl`); `locate_selected_in_libmgr` and
the new `locate_row_down` with its two globals `::locate_row_ms` and `::locate_row_timer`
(`utils/lib_mgr_helpers.tcl`); the proof of the question `insert-text-while-a-form-is-up`
(`src/startup_quiz_bank.tcl`). No other item's proc is changed; `libmgr::status` and
`text_door_form_up_say` are called and not changed.

## What I ran in the last small pass

Every start behind the guard, niced, off screen on a private display, TMPDIR
`/home/analog/t15/i`. The binary is the repair pass's (`src/xschem`, linked 06:14:13; no C
file changed; `make -C src -q` answers 0).

18 suites, 24 runs (the two suites and the quiz on three arms; the Library Manager's own suites, by `ls tests/headless | /usr/bin/grep -i 'lib_\?m'`, on the display arm):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_same_cell_refusal_where_you_look_2348` | PASS 6 (2 skip) | PASS 34 (2 skip) | PASS 35 (1 skip) |
| `test_insert_text_while_a_form_waits_2349` | PASS 3 (2 skip) | PASS 13 (1 skip) | PASS 14 |
| `test_startup_quiz` | PASS 830 | PASS 915 | PASS 915 |
| `test_action_log_libmgr` | not run | NORESULT | not run |
| `test_gf180mcud_libmgr` | not run | PASS 29 | not run |
| `test_ihp_sg13g2_libmgr` | not run | PASS | not run |
| `test_lib_manager_bold` | not run | PASS | not run |
| `test_lib_manager_checkin` | not run | PASS | not run |
| `test_lib_manager_ctx` | not run | PASS | not run |
| `test_lib_manager_gui` | not run | FAIL (2 FAILED) | not run |
| `test_lib_manager_history` | not run | PASS | not run |
| `test_lib_manager_launch` | not run | PASS | not run |
| `test_lib_manager_locate` | not run | PASS 3 | not run |
| `test_lib_manager_maintain` | not run | PASS | not run |
| `test_libmgr_mutation_log` | not run | PASS | not run |
| `test_libmgr_raise_1738` | not run | PASS 24 | not run |
| `test_libmgr_refresh_reentrancy` | not run | PASS 2 | not run |
| `test_sky130a_libmgr` | not run | PASS 22 | not run |

Also run:

- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15i`: `hcases: 606 entries, last=headless/test_no_untitled_litter, dups=0 ; dcases: 595 entries, last=headless/test_no_untitled_litter, dups=0 ; quiz: complete=1 questions=633 dups= ; stray entries outside the lists: 0`.
- `tclsh /home/analog/gbs15/R15/I/s1/proof_check.tcl` (plain Tcl, no start of the program):
  the six answers under choice 22.
- the red runs and the two changed helpers of the table of rows (`s1/logs/verdicts_red.txt`,
  `verdicts_m18.txt`, `verdicts_m19.txt`), and the first green run on the display
  (`verdicts_g1.txt`).
- the probe in the user's form (the user's start line, a copy of the user's settings in a
  throwaway HOME of mine, tabs on, real keys and a real pointer, openbox on a private Xvfb):
  `G_768`, `G_1080` (the runs the papers quote); before them `S_768`, `S_1080` (they ran a
  step set of the reader's that has the same name as mine: not used) and `F_768`, `F_1080`
  (two of my steps were wrong: the text form of the step before was closed in a way that
  made its text, and a click took `Text input` down; their lines `S2` and `S4` agree with
  the `G` runs). Each ended with exit 0 and no probe error.

Not a PASS in that table, each named:

- **`test_lib_manager_gui`: 2 rows red** (`GUI8`, `GUI9`: the count of tabs after an open in
  new-window and in current-window mode), the same on the display (twice) and on `--logdir`.
  The suite sources nothing of `utils/` and does not load the key set, so the helper this
  pass changed is not in it; it is in no list. Not run on Before (read-only for me).
- **`test_action_log_libmgr`: NORESULT** on the display and on `--logdir` (exit 1, no
  banner): its header asks for `XSCHEM_AL_LOGDIR` and a start from `src/`. It is in no list.

## Files changed in the last small pass (lines against `/home/analog/gbs15/R15/snap_I3/`)

- `src/startup_quiz_bank.tcl`: 2 lines in, 1 lines out
- `utils/cadence_nav.tcl`: 4 lines in, 0 lines out
- `utils/lib_mgr_helpers.tcl`: 21 lines in, 3 lines out
- `doc/claude/issues/2348-a-refusal-of-the-same-cell-key-is-said-short-where-you-look-and-three-more-doors-with-it.md`: 24 lines in, 14 lines out
- `doc/claude/issues/2349-the-toolbars-insert-text-while-a-form-of-the-window-waits-does-what-the-key-does-nothing.md`: 29 lines in, 7 lines out
- `tests/headless/test_insert_text_while_a_form_waits_2349.tcl`: 86 lines in, 1 lines out
- `tests/headless/test_same_cell_refusal_where_you_look_2348.tcl`: 40 lines in, 0 lines out

## What changed that nobody asked for (last small pass)

1. **The key's take-down at its next press asks the row's text too.** The repair pass's line
   asked `libmgr::last_status`; the closing reader measured that a click on a library writes
   the row without that note, so the next press could clear a line of the Library Manager's.
   The head of `locate_selected_in_libmgr` now calls the same `locate_row_down` (with no
   line: any line of this helper that the row shows). Row `I2348-R6` holds the take-down as
   before. If it must go back, it is that one line.
2. Issue 2349's sentence about the right-click entry and the selection (the reader's F4).

## Gaps I know of (last small pass)

- **Under `Text input` no hand of mine reached the fifth door**: with the pointer on the
  sheet the keyboard stayed in the form. Row `I2349-F10` gives the key to the canvas. In an
  earlier run of the probe a LEFT click on the sheet while `Text input` waited took that
  form down (`r1/v/logs/F_768.txt`, line `S3 after the click on the sheet`); not looked
  into, not mine.
- **Rows `I2348-R18` and `R19` were not red on the copy as it stood** (above).
- **The reader's fourth point of F4** (a read-only sheet with `Edit Properties` up as a
  viewer: the right-click entry answers with the read-only box, the key and the button with
  the form's sentence) is in no issue file: it was not among the choices.
- **The reading time by a hand** was read at three moments, not at its edge.

## What the driver must decide (last small pass)

1. The one line more than chosen (the take-down at the next press asks the row's text): keep
   or put back.
2. Whether the left click that takes `Text input` down gets a card (seen once, older).

## About my own runs (last small pass)

- **Time**: own work from 07:26:45 to 07:41:34 by `date` (40 minutes were given). **Guard
  waits**: none (both wait logs are empty).
- **No build**: no C file changed; `make -C src -q` answers 0.
- **A slip of mine: two probe runs overlapped for about two seconds.** I started the chain
  `G_768`, `G_1080` at 07:35:13 while `F_1080` was still up (it ended 07:35:15; the program
  of `G_768` started 07:35:17). The runner of `G_768` remade the probe's throwaway HOME
  under `F_1080`'s last two seconds. `F_1080` is not quoted in the papers.
- **Nothing started on the user's screen** and nothing was read from it: every start had
  `DISPLAY` unset and `AUDIT_DISPLAY=private`. No `kill`, no sub-agent, no commit, no full
  regression.
- **`/tmp`**: the newest `/tmp/Xschem.log*` is `17 20:36:51 /tmp/Xschem.log`, as at every reading before; no start of mine wrote one.
  Read in this pass, and true of every start of the program in every pass: on this system
  its temporary folder is `/tmp` whatever `TMPDIR` is (`XSCHEM_TMP_DIR`, `src/xschem.tcl`),
  so each start makes its `xschem_undo_*` and `xschem_web_*` folders there and removes them
  at its end. None of mine was left: the entries of that kind newer than the start of the
  pass were made at 07:39:29 and 07:39:42 by a program of another agent that has been up
  since 07:39:29 (`/home/analog/gbs15/R15/Bv/p3b/sb/src/xschem`), and at 07:40:33 and
  07:40:40, when no start of mine was alive. The suites of this pass were not seen to leave
  a file or folder in `/tmp`; the emergency-save folders were not looked at.
- **TMPDIR `/home/analog/t15/i`**: empty at the end.
- **Autosave files in the copy** (`*~.sch`, `*~.sym` outside the suites' scratch): 0.
- **The simulator's build behind `~/.local/bin/ngspice`**: sha256 begins `a40bbbfbb1c3e17b` at the
  end of this pass; it began `ef172526b47403e3` at the end of the repair pass, so the build
  behind the link was replaced by its own session between the two. None of this pass's
  suites showed a difference; whether one of them starts the simulator was not looked into.
- **Read-only trees**: nothing was written to `/home/analog/g15l`, the reader's folders
  (`/home/analog/gbs15/R15/Iv/`), `~/.xschem`, the private tree, the design workarea, an
  ngspice tree or a port folder.
