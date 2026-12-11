# R12-D: the doors into a new tab and the way down in a busy window (issues 2170, 2171, 2172)

Item D of the twelfth round. Built in `/home/analog/g12d` on `5482231da` (the round's base).
Not committed. Probes, logs and the rehearsal: `/home/analog/gbs15/R12/D/` (`probe/`, `logs/`,
`reh/`, `run_arms.sh`, `run_plan.sh`, `arms_of.tcl`).

Verdict: **done** (the three cards built, the brief's two additions measured and their
`Cancel` halves cured; what is not built or not driven is under `## Gaps I know of`). All
three issue numbers are used.

Clock (`date`): start 07:26:03, limit 09:36; the receipt was closed at 08:47:43. The guard's
waits (the machine's load) are listed at the end of `## What was run`.

## Procs and C functions changed or added (full names)

`src/xschem.tcl`
- added: `descend_busy_other_say`, `newwin_form_typed`, `newwin_form_typed_say`,
  `newwin_door_descend`, `newwin_door_taken_down`, `door_press_declined`,
  `close_schematic_entry_state`
- changed: `newwin_busy_refusal` (issue 2170's test after issue 2110's own),
  `descend_refusal_said` (the reason `busy`, when its sentence was said at this press),
  `open_sub_schematic` (its way down through `newwin_door_descend`, its failing arm through
  `newwin_door_taken_down`, its own line before its last `return 1`), `hi_descend_newwin`
  (the scope around `hi_descend_finish`, the same scope around its teardown, its own line or
  its comment), `quit_xschem` (the `if {!$go} return` after its questions), and
  `close_schematic_entry` (what it writes where the engine wrote nothing)
- NOT changed: `descend_busy_say` (the Tcl proc; item E changes its hold line),
  `newwin_refused_first`, `newwin_descend_failed`, `already_open_beside_ask`,
  `replay_action_log_run`

`src/actions.c`
- added: `descend_busy_say_how()` (static), `descend_busy_say_walk()`, the file-static
  `descend_busy_other_told`
- changed: `descend_busy_say()` (now `descend_busy_say_how(verb, 1)`), `descend_clear_error()`
  (after an other-reason sentence was told, the Tcl variable `descend_busy_said` is unset so
  that the whole sentence comes again after a way down was entered, and the short form
  comes off the status line if it still stands there)

`src/scheduler.c`
- changed: `xschem_cmds_d()`, the busy `else` of its `descend` arm and of its
  `descend_symbol` arm (which of the two C functions says the reason). Nothing in the `exit`
  branch.

`src/xschem.h`: the declaration of `descend_busy_say_walk()`.

`src/startup_quiz_bank.tcl`: three questions (below). `tests/run_regression.tcl`: the three
suites, in both lists, before `test_no_untitled_litter`.
`tests/headless/test_way_down_while_a_point_runs_2103.tcl`: rows U3 and U3b turned (below).

## What is built

### Issue 2170: the door refuses while the property form holds something typed (card `refuse`)

`newwin_busy_refusal` is the one test every door into a new tab or window asks before
`Already open` (issue 2110). It now asks a second fact when no other command waits:
`newwin_form_typed`, which answers 1 only when the `Edit Properties` form is up
(`::slickprop_form_open` and its window `.dialog.fnav` on the screen), shows an instance of
the tab in front (`::slickprop::nav(win)` is `xschem get window_number`) and holds something
that is not applied (`slickprop::is_dirty`). Then `newwin_form_typed_say` says, as the
product prints it:

- Command window: `Press OK or Cancel in the Edit Properties form first: it holds changes
  that are not applied, so nothing was opened (<the door's name>)`
- status line: `Press OK or Cancel in the Edit Properties form first (<the door's name>)`

and the press is kept out of the session log by issue 2110's own rule
(`newwin_press_not_logged`). Nothing is asked, made, unselected or written; the form stays
with what was typed and its `OK` then writes it (rows F1 to F5 read the sheet after the
form's `OK`: the user's NEXT action). The doors: Ctrl-Shift-x of the Cadence-style keys,
File > `Open selected schematic in new window`, its key Alt-e, the Descend form's `New tab`
and `New window`, and the door's line typed in the Command window.

The narrower reading, as ruling 8 says: this one form, and only when something is typed
that would be lost. The other forms are untouched; nothing in `src/editprop.c` or
`src/property_form.tcl`.

### Issue 2171: the door writes the line that makes its tab (card `repair`)

- `open_sub_schematic` writes `open_sub_schematic <instance>` once its tab stands
  (`xschem log_action [list open_sub_schematic $inst]`); `hi_descend_newwin` writes
  `hi_descend_newwin <instance> <view> <tab|window> <iteration> <mode>`, the call as the
  form made it.
- The way down inside the new tab runs in the log's own scope for a composite command
  (`xschem log_action -suppress push` / `pop`): `newwin_door_descend` for the File menu's
  door, the same two lines around `hi_descend_finish` in `hi_descend_newwin`. The scope is
  closed on every way out, an error of the way down included (rows U3 to U5 read the
  scope's depth after each way out).
- A tab made and taken down again writes `# declined: <the door's line>` and no line of the
  teardown (`newwin_door_taken_down`; in `hi_descend_newwin` the scope around its own
  teardown and the comment after it).
- Today's lines do not run twice: `xschem unselect_all` and a click's line stay where they
  were, before the door's line, and the door's line names its instance.

The proof the brief asks for is row L6: the card's road of three tabs is driven through
the log's wrapper, and that part of the log is given to a FRESH xschem (a child process of
the suite, the bench on its start line, `replay_action_log_run`): it ends with the
session's three tabs, each on its level and sheet with its `*`, no `replay STOPPED`, and
nothing beside the cells that the session did not leave. On the code before the cure the
same row reads one tab, `replay STOPPED` and `tb~.sch` left.

**The brief's two additions (measured first, then cured with the cards, the `Cancel`
halves).** `probe/p3.tcl` on three binaries (`logs/p3a_g11z.out`, `p3a_g12e.out`,
`p3a_g12d.out`, identical before any cure):

| door | answer | line left in the log before | now |
|---|---|---|---|
| File > `Quit Xschem` | Cancel | `quit_xschem` (live) | `# declined: quit_xschem` |
| `quit_xschem` typed in the Command window | Cancel | `quit_xschem` (live) | the typed line as its comment |
| the key Ctrl-q | Cancel | no line | no line |
| File > `Close schematic`, the one tab | Cancel | `xschem exit` (live) | `# declined: xschem exit` |
| File > `Close schematic`, a second tab | Cancel | `xschem exit` (live) | `# declined: xschem exit` |
| File > `Close schematic`, a second tab | OK | `xschem new_schematic destroy .x1.drw` | the same |
| File > `Close schematic`, the one tab | OK | `xschem exit` | the same (open card D-O1) |

They are the class of the cards (a door that was stopped writes no live line), so they are
cured here: `quit_xschem` calls `door_press_declined quit_xschem` when its own questions
were answered `Cancel`; `close_schematic_entry` writes the comment instead of the live line
when the sheet held unsaved changes and nothing is different after `xschem exit`
(`close_schematic_entry_state`: the tabs, the tab in front, its sheet, its `*`). The `OK`
half of `Close schematic` on the one tab is NOT in the class (the door was not stopped) and
needs a new form of `xschem exit` in the `exit` branch that items C and E changed: an open
card with its size, not built.

### Issue 2172: one sentence in a window busy for another reason (card `cure`)

`descend_busy_say()` (`src/actions.c`) asked the Tcl proc `descend_busy_say` for the
campaign's sentence and was silent when there was none. Now, when there is none and the
form of the command is one a hand's door uses, it calls the new Tcl proc
`descend_busy_other_say`, by issue 2103's rule:

- status line at every press: `Not going down: another command is under way in this
  window. Close its dialog or let it end, then go down again.`
- Command window once: `<Descend|Descend symbol>: not going down. Another command is under
  way in this window: close its dialog, or let it end, then go down again. Nothing was
  changed.`
- session log: `door_stop_begin()` and `door_stop_log("xschem descend")` (or `"xschem
  descend_symbol"`) at the press that told the whole sentence, after the pending click's
  line was written (`log_action_flush_pending()`); a press that is not told sets the log's
  "already written" flag, so the menu's wrapper and the Command window add no live line.

The walk forms stay silent (`descend_busy_say_walk()`): `-stay`, `-own`, a block by name
with `-inst`, a sheet's number followed by a title word, `descend_symbol` with `-inst`.
The product calls those in windows that may be busy (`wviewer::hier_walk`,
`ase::hier_redescend`, `op_annot`, `hier_traversal`, `ase::ui::var_find_walk`), where nobody
pressed a way down. My first cut said the sentence at every form of the command; row U8
holds the narrowing.

**Two repairs of my own first cut, found by the rehearsal in the user's form** (their way
down is the Descend form: Edit > `Push schematic` opens `Descend into <name>`, its `OK` is
the press):

1. Under my sentence the form's road still said its raw line `hi_descend: cannot descend
   into q (busy)`, at every press (before the round that raw line was all the user got).
   `descend_refusal_said` now answers 1 for `busy` when the reason was said at this press
   (`::descend_busy_told` is 1 or 0; `descend_busy_say()` empties it before it asks), on a
   display, as issue 1956's rule has it for the other refusals. This also takes the raw
   line from under issue 2103's sentence. Row U9.
2. THE CURE FOLLOWED (the dialog closed, the way down pressed again): the block opened one
   level down and the status line still read `Not going down: another command is under way
   in this window. ...`. `descend_clear_error()`, which every way down that is entered
   runs first, now takes the short form off the status line if it still stands there. Row
   U4b. The line still stays between the dialog's end and the next thing said (finding F1).

`tests/headless/test_way_down_while_a_point_runs_2103.tcl` rows `B2103-U3` and `B2103-U3b`
held "busy for another reason: nothing is said, as before". They now hold the new sentence
(answer 0, `busy`, the refusal in the status line, the sentence told, no campaign named).

### The three quiz questions (`src/startup_quiz_bank.tcl`, before `descend-command-says-why-when-busy`)

| slug | kind | topic | proof quotes |
|---|---|---|---|
| `new-tab-door-while-form-holds-typed` | mc, how-to | `Property form` | `newwin_busy_refusal`, `newwin_form_typed_say` |
| `way-down-in-a-busy-window` | tf, myth | `Busy windows` | `descend_busy_other_say`, `src/actions.c`, `src/scheduler.c` |
| `new-tab-door-in-session-log` | mc, how-to | `Doors into a new tab` (new) | `open_sub_schematic`, `newwin_door_descend`, `hi_descend_newwin` |

`Busy windows` now holds as many questions as the bank's cap allows; `info complete` of the
bank says 1; `test_startup_quiz` passes (below). The two additions have no question of
their own (`## Gaps I know of`).

## Rows and how each was seen red

Red first with my suite files on the binary and Tcl of the code before the round
(`XSCHEM=/home/analog/g11z/src/xschem tests/headless/run_suites.sh ...` from my copy;
`git -C /home/analog/g11z status --short` is empty after). Logs: `logs/base*_*.log`.

| suite | arm | red rows on the code before | log |
|---|---|---|---|
| 2170 | `--logdir` | F1 F2 F3 F4 F5 N1 L1 L2 L3 (9 of 17) | `base2_*_2170_logdir.log` |
| 2170 | `--nogui` | N1 (1 of 3) | `base2_*_2170_nogui.log` |
| 2171 | `--logdir` | L1 to L10, Q1 Q2 Q4 Q5 (14 of 24) | `baseq_*_2171_logdir.log` |
| 2171 | `--nogui` | none (7 of 7 pass) | `base_*_2171_nogui.log` |
| 2172 | `--logdir` | U1 U1b U2 U3 U9 U4 U5 U6, D1 to D5, L1 to L5 (18 of 24) | `base4_*_2172_logdir.log` |
| 2172 | `--nogui` | U1 U1b U2 U3 U9 U4 U5 U6 (8 of 13) | `base4_*_2172_nogui.log` |
| 2103 (rows turned) | `--nogui` | U3 U3b (2 of 9) | `base2_*_2103_nogui.log` |

What the red rows read there, in short: 2170 F rows: `Already open` asked, the tab made,
the form's `OK` wrote nothing; L1 `{xschem unselect_all} {xschem descend -inst x1}` live.
2171 L1: the same two lines and no door line; L6 `{0 0 1 0 0 0 tb~.sch}` against `{1 0 0 1
0 1 {}}` (the fresh xschem: the replay's answer 0, `replay STOPPED` once, the end not the
session's, `tb~.sch` left); Q1 and Q2 the live `quit_xschem`; Q4 and Q5 the live `xschem
exit`. 2172 U2: the status line `mouse = ...`, nothing told; L1 `{xschem descend
-fallback} {xschem descend -fallback}` live and no comment; U9: the raw line once per
press and no sentence.

Rows that are NOT red on the code before, and why:
- **2170 N1** is red there only for `invalid command name "newwin_form_typed"`: the test
  did not exist, a red of a door that is not there. On my build it is a guard (the form's
  mark set and no form on any screen: the test answers 0 without raising).
- **Guards, green before and after by design**: 2170 F0 (the fixture's state), F9, G1, G2,
  G3, L4; 2171 U1 to U5 (the door opens as before; the scope's depth, which the code
  before never opened), L11, Q3, Q6; 2172 U7, D9.
- **2172 U8** (a walk's forms stay silent) is green before. It holds the narrowing of my
  own first cut, and was seen red on a build of mine with the walk branch of the
  `descend` arm changed back to the hand's sayer (`logs/mut_*_nogui.log`: four forms
  `{0 busy 1 1}` against `{0 busy 0 0}`); the branch was put back (`cmp` with the saved
  copy: the same; the build after it is the one every run below used).
- **2172 U4b** is green on the code before (the line is never said there); it was written
  with its repair and not run red as a row. Its red state is in
  the rehearsal before the repair (`logs/reh_b.before_raw_line.txt`, step 9: one level
  down, the status line still `Not going down: ...`).
- **2172 U9** on my build before repair 1: its raw-line leg would read 1 and 2 on a display
  (the rehearsal's step 8a in the same file: the Command window's last line the raw line).

## What was run (my build; one process tree at a time, each behind the guard, `nice -n 15 ionice -c 3`)

Through `tests/headless/run_suites.sh [--nogui|--logdir] <suite>` from my copy's root
(`run_arms.sh`, `run_plan.sh`), each suite on the arms it is registered for (`arms_of.tcl`
reads the two lists of `tests/run_regression.tcl`; `--logdir` where the suite reads the
session log; a suite that is not registered was run by hand on `--nogui` and the display).
`--logdir` is the display arm as the regression's lane starts it (a display and a private
log folder). In all, on the final build (`logs/fin_*.log`, `logs/fin.out`): 60 suites, 129
runs, 127 PASS and 2 NORESULT (`test_hi_descend`, finding F4). The same list ran before
the last two repairs with the same verdicts (`logs/fam_*.log`, `logs/fen_*.log`,
`logs/grp_*.log`).

| suite | `--nogui` | display | `--logdir` | build |
|---|---|---|---|---|
| `door_refuses_while_form_holds_typed_2170` | PASS 3 | PASS 13 | PASS 17 | final |
| `new_tab_door_writes_its_line_2171` | PASS 7 | PASS 7 | PASS 24 | final |
| `way_down_busy_other_reason_2172` | PASS 13 | PASS 19 | PASS 24 | final |
| `way_down_while_a_point_runs_2103` | PASS 9 | PASS 14 | PASS 16 | final |
| `door_refuses_while_another_command_waits_2110` | PASS 3 | PASS 14 | PASS 22 | final |
| `open_asks_already_open_once_2109` | - | PASS 11 | PASS 14 | final |
| `block_tab_closes_without_a_word_2077` | PASS 18 | PASS 21 | PASS 23 | final |
| `descend_command_says_why_when_busy_2111` | PASS 6 | PASS 9 | PASS 11 | final |
| `refusal_before_already_open_2075` | PASS 22 | PASS 31 | - | final |
| `block_beside_bench_question_1961` | PASS 3 | PASS 17 | - | final |
| `typed_load_new_window_unreadable_2112` | - | PASS 11 | PASS 13 | final |
| `quit_asks_first_1978` | PASS 23 | PASS 38 | - | final |
| `tab_close_under_quit_form_2105` | - | PASS 16 | PASS 17 | final |
| `quit_second_press_2051` | - | PASS 17 | - | final |
| `quit_without_display_2106` | PASS 13 | PASS 7 | - | final |
| `close_entries_follow_ctrl_w_2107` | - | PASS 16 | PASS 17 | final |
| `key_mark_own_window_2078` | - | PASS 36 | - | final |
| `issue_stamp` | PASS 102 | - | - | final |
| `home_isolation` | PASS 123 | - | - | final |
| `startup_quiz` | PASS 642 | PASS 727 | PASS 727 | final |
| `ase_saved_results_1705` | PASS 79 | PASS 92 | - | final |
| `registered_banner_1626` | PASS 10 | - | - | final |
| `no_untitled_litter` | PASS 21 | PASS 21 | PASS 21 | final |
| `fluid_capture_1817` | PASS | PASS | PASS | final |
| `alt2_new_tab_and_menu_keys_1981` | PASS 6 | PASS 41 | - | final |
| `autosave_sentence_names_the_cause_1992` | PASS 25 | PASS 32 | - | final |
| `clear_leaves_other_tabs_autosave_2100` | PASS 19 | PASS 20 | - | final |
| `close_other_window_1720` | - | PASS 137 | - | final |
| `descend_refusal_channel_0251` | PASS | PASS | - | final |
| `doors_count_places_first_2000` | PASS | PASS | - | final |
| `edit_beside_other_tabs_file_2099` | PASS 15 | PASS 16 | - | final |
| `level_file_of_another_session_1999` | PASS 58 | PASS 89 | - | final |
| `menu_keys_follow_table_2003` | PASS 33 | PASS 54 | - | final |
| `no_at_a_save_writes_autosave_2098` | PASS 2 | PASS 29 | PASS 38 | final |
| `one_set_of_words_second_tab_2076` | PASS 13 | PASS 15 | - | final |
| `save_asks_after_another_tabs_save_2096` | PASS 4 | PASS 75 | PASS 84 | final |
| `tab_way_up_shows_own_bench_2040` | - | PASS 32 | - | final |
| `undo_kept_across_a_look_2008` | PASS 137 | PASS 144 | - | final |
| `way_down_form_and_attribute_2009` | PASS 16 | PASS 36 | - | final |
| `way_down_not_a_schematic_2010` | PASS 29 | PASS 34 | - | final |
| `way_down_of_a_tab_that_only_carried_2097` | PASS 2 | PASS 16 | PASS 17 | final |
| `way_down_refused_stays_1982` | PASS 41 | PASS 48 | - | final |
| `wire_or_line_begun_given_up_at_way_up_2114` | PASS 51 | PASS 54 | PASS 58 | final |
| `descend_log_absorb` | PASS 23 | - | PASS 23 | final |
| `own_schematic_taken_is_logged_2119` | PASS 7 | PASS 7 | PASS 13 | final |
| `ase_run_key_1764` | PASS 4 | PASS 18 | PASS 19 | final |
| `netlist_holds_window_1924` | PASS 17 | PASS 133 | - | final |
| `wave_sigbrowser_panes` | - | PASS 115 | - | final |
| `wait_marks_same_window_1963` | PASS 3 | PASS 15 | - | final |
| `doors_ask_before_sheet_goes_1994` | PASS 3 | PASS 94 | - | final |
| `ase_find_var_1909` | PASS 184 | PASS 296 | PASS 303 | final |
| `quit_asks_again_1998` | PASS 11 | PASS 34 | - | final |
| `quit_names_the_tab_2104` | PASS 2 | PASS 13 | - | final |
| `ase_log_last_line_names_the_door_2014` | PASS 4 | PASS 13 | - | final |
| `ase_campaign_form_and_close_1966` | PASS 2 | PASS 25 | - | final |
| `ase_run_asks_at_close_1979` | PASS 4 | PASS 10 | - | final |
| `simulate_stop_line_2054` | PASS 3 | PASS 7 | PASS 8 | final |
| `ask_save_file_gone_2053` | PASS 11 | PASS 12 | - | final |
| `two_spellings_one_file_2041` | - | PASS 15 | - | final |
| `hi_descend` | NORESULT | NORESULT | - | final |


- `tests/headless/test_action_replay.sh` (not registered, by hand, `timeout 400`):
  `RESULT: 1 FAILED`, the row of finding F3; the other 11 `ok` (`logs/replay_sh2.log`).
- `test_hi_descend`: `NORESULT` on both arms, finding F4.
- The fences: `test_issue_stamp`, `test_home_isolation` (row G2: my suite 2171 starts a
  child xschem from inside xschem), `test_startup_quiz`, `test_ase_saved_results_1705`,
  `test_registered_banner_1626`, `test_no_untitled_litter`, `test_fluid_capture_1817`: all
  in the table, all PASS.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- After the runs: `git status --short` shows my files alone (below); no `*~*` file and no
  `untitled*` in the tree (`git status --short --ignored`), `tests/headless/.scratch/`
  holds no folder of mine; `/home/analog/g11z` unchanged.
- The builds: `make -C src`, four times (`logs/make1.log` to `make4.log`), each rc 0, the
  one older warning (`actions.c:655`, a `const` qualifier) and no new one.
- Guard waits: four, all in the final batch (the machine's load at 14 or more): 240 s,
  60 s, 60 s and 60 s, 420 s together. None in any other run of mine.

## What changed that nobody asked for

Measured against the code before my change (the base binary and its Tcl, as above).

1. The Descend form's `New tab` / `New window` and Ctrl-Shift-x write their own line too
   (the card names the File menu's entry). They wrote the same two lines and broke a
   replay the same way. Confirm card D-C4.
2. A SCRIPT that calls `open_sub_schematic` or `hi_descend_newwin` now leaves the door's
   line in the log where it left `xschem descend -inst <name>`.
3. A tab made and taken down again leaves a comment where it left the live line `xschem
   new_schematic destroy <tab>`. Confirm card D-C5.
4. A script's bare `xschem descend`, `xschem descend -fallback [<number>]` or `xschem
   descend_symbol` in a busy window is told like a hand's press: the sentence, and the
   comment in the log. The command cannot tell a script's bare form from the menu's.
5. After an other-reason sentence was told, the campaign's whole sentence (issue 2103) is
   told again at the next press while a point runs, and the other way round: each reason's
   whole sentence comes again after the other one was said in between.
6. A typed `open_sub_schematic x1` with the form up and typed is refused first; before, it
   failed further on with `no-selection` (measured on the base).
7. `Quit Xschem` and `Close schematic` answered `Cancel` are comments in the log (asked for
   by the brief's additions as "measure, and cure if in the class"). Confirm card D-C7.
8. The Descend form's raw line `hi_descend: cannot descend into <name> (busy)` is no longer
   said, on a display, where a busy sentence was said at that press: also under issue
   2103's sentence while a point of a campaign runs. Confirm card D-C8.

## Neighbouring states tried

Probe `probe/p4.tcl` (a display, `--logdir`; `logs/p4.out`), the suites' own rows, and the
rehearsal:

- **Separate windows, not tabs** (`tabbed_interface 0`): the form typed, the Descend form's
  `New window`: refused with the sentence, no window; the form's `OK` renames the block
  (`x1q`, `*` on). With no form the door makes the window and writes `hi_descend_newwin x1
  {schematic schematic <path>} window 1 edit`; a replay of that part makes the window
  again and asks nothing.
- **The door pressed twice** with the form typed: the sentence at each press, no tab.
- **The typed letter taken out again** (the form holds nothing): the door is not refused.
- **A form that shows a block of another tab** (row G2), **a form with nothing typed** (G1).
- **One level down, the block edited**: `Close schematic` answered `Cancel` writes the
  comment; answered `OK` it writes `xschem exit` and the one tab is cleared (open card D-O1).
- **Two tabs, the second edited and in front**: `Quit Xschem` answered `Cancel` writes the
  comment; the key Ctrl-q answered `Cancel` writes no line, as before.
- **Busy by a wait's mark** (rows U) **and by a real dialog** (Shift+B: rows D; the user's
  form: the Descend form over the dialog); **a point of a campaign in this window and in
  another window** (rows U5, U6); **the window not busy** (U7).
- **Without a display**: every `--nogui` row.
- **1920x1080 and 1366x768**, under openbox: the rehearsal.

Not tried: the list under `## Gaps I know of`.

## The user's form

Their start line (`run.sh`'s line with `--norecent`, the Cadence-style rc; here also
`--logdir <a folder of the run>`), a copy of their settings in a throwaway HOME, a scratch
copy of the one bench folder `tb_bandgap`, a private Xvfb under openbox, at 1920x1080 and
at 1366x768 (`reh/reh.sh`, `reh/reh_d12.tcl`; `logs/reh_a.txt`, `logs/reh_b.txt`): the same
at both sizes but for the mouse's place. Keys are key events on the canvas with the
pointer's place and a time; menu entries are invoked; boxes and forms are read first and
then answered. The tree's bench was not written (`git status --short sky130A` empty).

0. THE `Cancel` HALF OF THE CURE, first: `x1` selected, the key `q`, the letter `q` typed,
   Ctrl-Shift-x (refused: no box, no tab, the status line as in step 3), then `Cancel` in
   the form: the form closes, the block is still `x1`, no `*`. Ctrl-Shift-x again:
   `Already open` once, `OK`: the block's tab at level 1. That tab closed, then:
1. The block `x1` selected, the key `q`: `Edit Properties` (539x299; `OK`, `Apply`,
   `Cancel` all on the screen at both sizes, y 626 to 667), its name field `x1`, the
   window's mark 0.
2. The letter `q` typed in the name field (the name stands selected, so the field then
   reads `q`): the form holds something not applied.
3. Ctrl-Shift-x on the canvas: no box, no tab; the status line `Press OK or Cancel in the
   Edit Properties form first (Descend)`; the Command window's last line `Press OK or Cancel
   in the Edit Properties form first: it holds changes that are not applied, so nothing was
   opened (Descend)`; the form still up with `q`.
4. File > `Open selected schematic in new window`: the same with `(Open in new window)`;
   the session log got no line of the press.
5. THE CURE FOLLOWED: `OK` in the form: the form closes, the block is named `q`, the
   title reads `tb_bandgap.sch*`.
6. Ctrl-Shift-x again, the block selected: `Already open` once (366x442, `OK` and `Cancel`
   on the screen; at 1366x768 at y 727 to 755 of 768), `OK`: the block's tab at level 1.
   The log's last lines: `xschem unselect_all`, `hi_descend_newwin q {schematic schematic
   <the block's file>} window 1 readonly`.
7. File > `Open selected schematic in new window`, the block selected, `OK` at `Already
   open`: the tab; the log's last lines `xschem unselect_all`, `open_sub_schematic q`.
8. The block selected, Shift+B: `Text input` waits, the window's mark 1.
   a) Edit > `Push schematic`: the form `Descend into q` comes over the dialog (older: F3
      of `R11-D-fix.md`), `OK` on the screen, target `current`, `OK` pressed: not entered;
      the status line `Not going down: another command is under way in this window. Close
      its dialog or let it end, then go down again.`; the log got `# declined: xschem
      descend`. After repair 1 the raw line `hi_descend: cannot descend into q (busy)` is
      no longer under it.
   b) The same once more: the status line again, nothing more in the log.
   c) `xschem descend` typed in the Command window: the status line; the Command window
      shows the typed line and `0`.
   d) Edit > `Push symbol`: the status line; no line in the log.
   e) The dialog's `Cancel`: the mark 0, the bench as it was.
9. THE CURE FOLLOWED: Edit > `Push schematic` again, `OK` in the Descend form: the block
   opens at level 1 (`bandgap.sch (read-only)`), and after repair 2 the status line reads
   the mouse's place, not the refusal.
10. File > `Close schematic` with the bench unsaved, the box (320x102, `OK` and `Cancel` on
    the screen) answered `Cancel`: nothing closed; the log's last line `# declined: xschem
    exit`.
11. File > `Quit Xschem`, `Ask Save` (406x130, `Yes`, `Cancel`, `No` at y 465 to 494)
    answered `Cancel`: nothing closed; the log's last line `# declined: quit_xschem`.

**Where the sentences stand.** The status line's label was 874 pixels wide; issue 2170's
short form asks 429, issue 2172's 799: both whole in the label. The main window of the
copied settings is 1307x1040+51+30 (+605+30 on the wide screen): under openbox its lower
edge, and the status line with it, lies below BOTH test screens (the label's y 1099), so
whether the status line is in view on the user's own screen cannot be read from this
rehearsal; nothing of mine places it. The Command window (659x292) was on the screen at
both sizes.

## Gaps I know of

- **`Close schematic` answered `OK` on the one tab** still writes `xschem exit` (open card
  D-O1): not in the class of a stopped door, and its cure is in the `exit` branch.
- **The Quit's other ways of ending nothing** (a second press, a window inside a walk, a
  campaign or a simulation kept at its box, the Quit without a display) and **Ctrl-w
  answered Cancel** were not driven; I changed none of them.
- **The line of issue 2172 stays in the status line** between the dialog's end and the
  next thing said or the next way down entered (finding F1): item E's take-down is not in
  my copy.
- **No quiz question for the two additions** (a comment in the log at a cancelled Quit):
  `Replaying the session log` would be their topic and item C fills it to one below the cap.
- **Row U4b of the 2172 suite** was not run red as a row (`## Rows`).
- **Whether the status line is in view on the user's screen** cannot be read from the
  rehearsal (`## The user's form`, last paragraph).
- **Not driven**: a vector instance (`xb[1:0]`) at the door (the line is written as a Tcl
  list, so its brackets are quoted; the copy's question was not driven); a door pressed one
  level down; a read-only sheet; a thing in hand (a wire begun) at the busy way down; two
  windows busy at once.
- **`hi_descend_newwin`'s line holds the schematic's path** as the form held it: a log
  replayed where that path is gone fails at that line (as `xschem load_new_window <path>`).
- `tests/headless/test_ase_probe_deck_1724`, `test_ase_window` and
  `test_netlist_keeps_selection_1923` name the way down and were NOT run: each looks for
  the `ngspice` of the PATH, which my rules forbid me to start.

## Findings

### F1 (mine at the join, MEDIUM): issue 2172's line stays in the status line after the dialog is closed

`descend_busy_other_say` holds its line with a plain `xschem statusmsg -hold <text>`. Item
E's rule (issue 2174) takes a refusal's line down when its cause is gone, by a cause mark
(`-hold -refusal <autosave|down|busy>`); its `busy` ends at `ase::campaign_live_end`, which
is not this cause. So after the join this line is the one refusal that stays when the
dialog is closed, until something else is said or a way down is entered (repair 2 takes
it down there). The cure at the join: a fourth cause (a
new `STATUSMSG_REFUSAL_*` bit in `src/xschem.h`, its word in `statusmsg_refusal_cause()`),
my line marked with it, and the take-down where the window's mark comes off (`xschem
wait_unmark` and the places where `xctx->semaphore` returns to 0). Not built: E's code is
not in my copy. Also Open 4 of issue 2172.

### F2 (older, LOW): a replay asks `Already open` at `xschem new_schematic create {} <file>`

The line that makes a tab on a sheet another tab shows asks its box of a script too, so a
replay of a session that opened the bench a second time stands at a box. Row L5 of the
2171 suite counts that one question; row L6 answers it in the fresh xschem (a child that
did not answer it stood at the real box until its own `timeout`: `## About my own runs`).
Not my door; the replay is item C's ground.

### F3 (older, LOW): `tests/headless/test_action_replay.sh` is red before and after alike

`FAIL: log missing placed instance`, its other 11 checks `ok` on my build
(`logs/replay_sh.log`). Item C's receipt and `R11-F-fix.md` hold the same line for the
code before. Not registered.

### F4 (older, LOW): `test_hi_descend` reports nothing under `run_suites.sh`

`NORESULT ... binary never reported` on both arms. Not registered. The same on
the binary of the code before (`logs/base2_test_hi_descend_nogui.log`).

## What the driver must decide

1. **F1**: build the fourth cause at the join (the line of issue 2172 comes down as soon as
   the window is free), or leave it as Open 4 of issue 2172.
2. **Open card D-O1** (`Close schematic` answered `OK` on the one tab): a card for the user,
   with its size (a new form of `xschem exit` in the `exit` branch, a row in the 2171
   suite, the replay's rule in item C's ground).
3. **The quiz topic `Busy windows` is full** with my question: an item that adds one there
   after the join needs another topic.
4. **The lessons** under `## Join` (three lines for `doc/claude/TEST_LESSONS.md`): I did not
   edit that file, to keep the join of its sections free.

## Decisions that are the user's

**Open cards (not built, or built in the narrower reading)**

- **D-O1 (`Close schematic` answered `OK`, the one tab).** Today and before (measured): the
  log holds `xschem exit`, the sheet is cleared and its autosave file removed. What a
  replay of that line does was READ, not measured: on a display `xschem exit` on a sheet
  with unsaved changes asks its box again; without one it is the ground of issue 2173
  (item E). `build`: a line of its own that says the discard was
  answered. `leave`: the log there is a record. Size: the `exit` branch (items C and E),
  one row, about an hour with its join.
- **D-O2 (the line of issue 2172 after the dialog is closed).** `take down` at once
  (finding F1) or `leave` until something else is said or a way down is entered (built).
- **D-O3 (once, and when again).** The whole sentence of issue 2172 comes again in the
  Command window only after a way down was next entered. `per dialog`: again at each new
  busy stretch. Built: the first (issue 2103's rule).
- **D-O4 (`hi_descend` with two commands waiting and the target `current`)** still says
  nothing: Open 1 of issue 2111, as the user left it. Not touched.

**Confirm cards (a choice I had to make to build at all)**

- **D-C1 (2170: when the door refuses).** Built: only when the form holds something typed
  and shows an instance of the tab in front. The other option: whenever the form is up.
- **D-C2 (2170: the sentence).** Built: its own, naming the form and its buttons. The
  other option: issue 2110's sentence, which names a command under way.
- **D-C3 (2171: the line).** Built: the door's own command with its instance
  (`open_sub_schematic x1`). The other option: `xschem load_new_window <file>`, which loses
  the instance's place in the hierarchy.
- **D-C4 (2171: the sibling door).** Built: `hi_descend_newwin` cured with it. The other
  option: the File menu's entry alone.
- **D-C5 (2171: a tab made and taken down).** Built: `# declined: <the door's line>`. The
  other option: the live lines of making and closing.
- **D-C6 (2172: who is told).** Built: the forms a hand's door uses; a walk stays silent.
  The other option: every form of the command.
- **D-C7 (the two additions).** Built: `Cancel` at `Quit Xschem` and at `Close schematic`
  is a comment. The other option: the live lines, as before.
- **D-C8 (the raw line under a busy sentence).** Built: on a display the Descend form's
  `hi_descend: cannot descend into <name> (busy)` is not said where the busy sentence was
  said at that press, for this issue's sentence and for issue 2103's. The other option:
  keep the raw line under both.

## Cards

Look cards for the driver's page (typed from a fresh start in the user's form; the steps
were run as written in `reh/reh_d12.tcl`, results under `## The user's form`).

- Defect cards: F1 (MEDIUM, mine at the join), F2, F3, F4 (LOW, older).
- Confirm: D-C1 to D-C8. Open: D-O1 to D-O4.
- Look steps for the driver's page: the steps 0 to 11 of `## The user's form`, as they were
  run from a fresh start at both sizes (start: the user's start line on a scratch copy of
  `tb_bandgap`, with `--logdir` for steps 6, 7, 8, 10 and 11, which read the log; leave:
  File > `Quit Xschem`, `No`). Each sentence there is copied from the running product.

## Join

**Item E (`/home/analog/g12e`, `a26860d4d`).**
- I did NOT change the Tcl proc `descend_busy_say`: E's hold line there stays E's. My new
  proc `descend_busy_other_say` stands right before it (after `descend_busy_words`), more
  than a dozen lines above E's line.
- Where our hunks in `src/xschem.tcl` are near each other (read from both diffs against
  the base; none overlaps, so a three-way merge takes both): `newwin_descend_failed` (E's
  one line inside it; my two new procs start right after its closing brace, 7 lines
  below), and `hi_descend_newwin` (E's one line 4 lines below my hunk around the
  teardown). After the join, row L10 of the 2171 suite and E's row `E2174-D8` read both.
- `hi_descend_newwin`: E's one call (`descend_refused_field_say $b $why` in the failure
  branch) is a few lines below my hunk around the teardown (`xschem log_action -suppress
  push` ... `pop`, then the comment); my other hunks are the scope around
  `hi_descend_finish` near the top of the door's making and the line before `return $ok`.
  Keep both sides.
- `newwin_refused_first`, `newwin_descend_failed`: untouched by me. `newwin_busy_refusal`
  (mine) is called by `newwin_refused_first` as before; with no form up it answers what it
  answered, so E's row `E2174-D8` reads the same.
- E's rows `E2174-B*` press a way down while a campaign is live: they get issue 2103's
  sentence as before. No row of E's suite expects silence in a window busy for another
  reason (read; E's suite needs E's code and was not run in my copy).
- **The join's target for my new line** (finding F1): in `descend_busy_other_say`,
  `xschem statusmsg -hold $brief` becomes `xschem statusmsg -hold -refusal <the new cause
  word> $brief`. With E's three words alone, do NOT mark it `busy`: that mark is taken off
  at `ase::campaign_live_end`, and left on otherwise.
- `src/actions.c`: E added calls of `statusmsg_refusal_mark()` / `_down()` in
  `descend_carry_check()`'s ground; my hunks are in `descend_clear_error()` and
  `descend_busy_say()` (now three functions).

**Item C (`/home/analog/g12c`, `663ea572a`).**
- No hunk of mine in the `exit` branch of `scheduler()` and none in
  `replay_action_log_run`.
- `src/xschem.h`: one new line after the declaration of `descend_busy_say()`.
- The lines the doors write are mine; C's replay reads them as any command. C's look cards
  about "the whole log ends with the Quit's own line" hold: a Quit that goes through writes
  what it wrote; only a Quit answered `Cancel` changed (a comment).
- `quit_xschem`: my hunk replaces `if {!$go} return` after the `catch` of its questions; C
  did not change that proc. `close_schematic_entry`: C and E did not change it; E's
  `xschem give_up_under_way door` line stays right above my `set was ...`.

**Item B (`/home/analog/g12b`, not committed).**
- Nothing of mine in `src/editprop.c` or `src/property_form.tcl`. `newwin_form_typed` reads
  the form's own facts (`::slickprop_form_open`, `.dialog.fnav`, `::slickprop::nav(win)`,
  `slickprop::is_dirty`); if B renames one of them, the test follows.
- Quiz topic `Property form`: mine is one question there.

**Item G (`/home/analog/g12g`).** `ase::hier_redescend`'s forms (`-own -inst`, `-fallback
-inst`, a copy's number with a form word) are walk forms: silent in a busy window, as
before. G's row that reads `xschem descend -inst xb[1:0]` in the log is a trip in a free
window: unchanged.

**Item N2.** `src/callback.c` is untouched; the keys `e` and `i` reach `descend_busy_say()`
through their own arms as before.

**Shared lists.** `tests/run_regression.tcl`: three lines in each list before
`test_no_untitled_litter`. `src/startup_quiz_bank.tcl`: three questions before
`descend-command-says-why-when-busy`; `Busy windows` full.

**A new call across C files (COMMON point 87).** `src/scheduler.c` now calls
`descend_busy_say_walk()` of `src/actions.c`. The suites that name those files
(`test_snprintf_fmt_1608`, `test_empty_value_swallows_token_0183`, `test_rdw_window_1245`,
`test_ev_precision_bound_1606`) link neither against stubs (item E's receipt measured it;
I read their text for `descend_busy_say`: none).

**Lessons for `doc/claude/TEST_LESSONS.md` (not written there by me).**
1. A menu entry whose command is bare (`quit_xschem`) is written by `menu_invoke_logged`,
   not by `menu_action_logged`: a helper that looks for the wrapper by the text of its
   call (`newwin_press_declined`) does not find it; `door_press_declined` looks for the
   frame's proc.
2. A child xschem that a suite starts for a replay must stand in for every box the
   replayed lines can ask (`already_open_question`, `alert_`, `tk_messageBox`), or it
   stands at the real box until its `timeout`.
3. `xschem new_schematic create {} <file>` asks `Already open` of a script too where
   another tab shows the sheet.

## COMMON point 76: what was searched

- `tests/headless/owed.sh show` (read only): no entry names a door into a new tab, a way
  down, a busy window, the Quit, `Close schematic`, the session log or the property form.
- `doc/claude/issues/`: the Open sections of 2110 (Open 4 is card 1 here), 2103 (Open 1 is
  card 3), 2111 (Open 1: kept by the user, not touched), 2112, 2109, 2077, 2078. No kept
  question names what I built beyond the three cards.

## About my own runs

- No `kill`, `pkill` or `killall`; no process was signalled. Every probe had a `timeout`.
- Once, the child xschem of row L6 stood at a real `Already open` box on the private Xvfb
  until its own `timeout 150` (before the child got its stand-ins) and left `tb~.sch` in
  the suite's scratch folder, which the suite removes.
- One command of mine was refused by the tool's own safety check (an `rm -f` with a
  variable in its path); nothing ran; I used new file names instead.
- All builds, suites and probes one at a time behind `ok_to_run.sh`; the two builds ran
  with the default `make` (serial).
- The base binary `/home/analog/g11z/src/xschem` was started with MY suite files through
  `XSCHEM=`; nothing was written in `/home/analog/g11z` (`git status --short` empty).
- A build with one branch changed on purpose (the red check of row U8) stood from 08:25:15
  to 08:25:27 by `date`; the one suite ran on it, then the file was put back and rebuilt.
- The rehearsal ran five times at each size (the first with a step of mine that selected
  nothing after the rename, two around the repairs, two on the final build, the last with
  the `Cancel` half of the cure; the texts quoted above are the last run's); each run left
  a home, a bench and a log folder of its own under `/home/analog/gbs15/R12/D/reh/` (my
  folder, under 2 MB together). They were not removed.

## Repair pass 1 (the driver's rulings `rulings12_D1.md` on the second reader's report)

Clock by `date`: begun 09:48:19, limit 11:08:19, papers closed 10:36:55. Where this part and a part above differ,
this part holds; the sentences above that it replaces are named under "What above no longer
holds".

### What is built, per ruling

- **R1 (F1, HIGH, made by this item).** A typed line that did work is never turned into a
  comment. `door_press_wrapper` (new) finds the wrapper that will write the press AND that
  wrapper's own command: the typed line (`ciw_exec`: the Command window's last history
  entry), the argument of `menu_action_logged`, or the command Tk is running for the
  entry where it is the whole `-command` of an entry of that menu (`menu_invoke_logged`;
  NOT read back through the index of the `invoke`: a hand's press is `invoke active`, and
  the entry is no longer the active one after a question's own loop: row R10). `door_is_whole_line` (new)
  answers whether that command is one command whose first word is the door. The three
  helpers write only then: `door_press_declined` (the Quit), `newwin_press_declined`
  (`Already open` answered `Cancel`) and `newwin_press_not_logged` (a busy window). THE
  SIBLING WAS THERE: measured before the repair with the reader's shape
  (`probe/p5.tcl`, `logs/p5_before.out`): a typed line `xschem wire ... ;
  open_sub_schematic x1` answered `Cancel` at `Already open` became `# declined: <the
  whole line>` with the wire drawn (case B), and a typed `source` of an edit and the door
  in a busy window the same (case D). Both are repaired the same way (row R3).
  Item C's road read first (`replay_quit_line` of `/home/analog/g12c` calls `quit_xschem`
  from inside the replay): the wrapper's own command is then `replay_action_log_run
  <file>` or the Tools menu's entry, not the door, so nothing is written by the Quit and
  the typed line stays live.
- **R2 (F2).** `tab_by_hand` (new, `src/xschem.tcl`): the command of every tab button
  (`setup_tabbed_interface` for the first tab; `create_new_tab()` of `src/xinit.c`, ONE
  line). It runs `xschem new_schematic switch <window>` and, when the tab in front really
  changed to that window, writes that line. The button's command keeps the window as its
  fourth word (two places of the product and six suites read it there). The keys to the
  next and the previous tab invoke the button (`next_tab`, `prev_tab`), so they follow.
  Separate windows: measured, nothing built (issue 2171, Limits).
- **R3 (F3, F6).** `newwin_door_answers` (new): the copy that was taken (`xschem get
  sch_inst_number`) for an instance of more than one copy, and `own` where the cell's own
  schematic was taken at issue 2119's question (`descend_schematic()` leaves it in the Tcl
  variable `descend_took_own_last`: one line in `src/actions.c`). `open_sub_schematic
  <inst> <copy> own` and `hi_descend_newwin ... <mode> own` run `xschem descend -own`
  (`newwin_door_descend`, `hi_descend_finish`), which asks nothing.
- **R4 (F4).** `close_schematic_entry_state` also reads `xschem get hierarchy_modified`.
- **R5 (F5).** `quit_xschem`: `door_press_declined quit_xschem nothing` at
  `quit_second_press`; the comment at every other return that ends nothing (the window
  busy with a walk, `campaign_close_ask`, `run_close_ask`, every `if {!$go}`).
- **R6, R7.** Look steps and cards below. Nothing built for F7, F8, F9, F11.

Changed in this pass: `door_press_declined`, `newwin_press_wrapper`,
`newwin_press_declined`, `newwin_press_not_logged`, `quit_xschem`,
`close_schematic_entry_state`, `close_schematic_entry`, `newwin_door_descend`,
`open_sub_schematic`, `hi_descend_finish`, `hi_descend_newwin`, `setup_tabbed_interface`
(`src/xschem.tcl`); `descend_schematic()` (`src/actions.c`, one line);
`create_new_tab()` (`src/xinit.c`, one line); the proof of the quiz question
`new-tab-door-in-session-log` (it read the body's old text). Added: `door_press_wrapper`,
`door_is_whole_line`, `tab_by_hand`, `newwin_door_answers`, the list
`::newwin_door_lines`. One quiz question added for R2, `tab-click-in-session-log`
(topic `Replaying the session log`, right after the door's question; its proof reads
`tab_by_hand` and the line in `src/xinit.c`).

### Rows (all in `test_new_tab_door_writes_its_line_2171`, with `--logdir`) and how each was seen red

| row | what it reads | seen red |
|---|---|---|
| T1 to T4 | real events on the tab buttons write the line; the reader's roads `a_aoc` (T2) and `a_q2tabsb` (T3), each replayed in a fresh xschem; the guards | base binary (`logs/rb2_*`): all four |
| L5, L6 | the card's road changes tabs by clicks | green on the base only while it sent the switch through the wrapper; the clicks are what T1 fences |
| R1, R2 | `a_qsource`, `a_qreplay` and a line of two commands stay live; the replay draws the wire | the first pass's code (`logs/p5_before.out` E1 to E3; the reader's runs); green on the base, which wrote no comment at all |
| R3 | the sibling at the door into a new tab | base binary, and `logs/p5_before.out` B and D |
| R4 | `a_busmenu`: `open_sub_schematic {xb[1:0]} 2`, no `Input number` at the replay | base binary |
| R5, R6 | `a_ownyes`, `a_ownyesf`: `... 1 own`, the replay asks nothing | base binary |
| R7 | `a_cdown` | base binary |
| R8, R9 | `a_qsecond`; a run kept at its box | base binary; and my own first cut of this pass (`logs/r1_*`: Q1, T3, R8, R9 red while the menu entry's command was looked for at "no proc's level"; Tk runs it in the wrapper's name, read off the frames in `probe/p6.tcl`) |
| R10 | the entry pressed as Tk presses it (`invoke active`), no longer active at the answer: the comment | my second cut of this pass (`logs/r3_*`: a live `quit_xschem`, no comment, while the entry was read back through the index); every other row picks by number and stayed green on that cut |

On the base binary the edited suite ended `25 FAILED (12 passed)` (run before row R10 was
added); in my copy `ALL PASS (38 checks)` with the log, 7 without.

### What was run after the pass (one process tree at a time, each behind the guard; no guard wait in this pass)

Build: `make -C src` once (serial), rc 0, the one older warning (`actions.c`, `const`).
Run `ap` (`after_pass.sh`, `logs/ap.out`, 10:10:15 to 10:23:13 by `date`): 78 suites, 164
runs, 158 PASS, 3 SKIP (`test_cadence_window_hop_log`, `test_close_window_force`,
`test_close_with_viewer` without a display: they need one), 3 NORESULT
(`test_multi_window` without a display; `test_hi_descend` on both arms, as on the base
in the first pass). No FAIL, no TIMEOUT.

| suite | `--nogui` | display | `--logdir` | 1366x768 display / `--logdir` |
|---|---|---|---|---|
| `door_refuses_while_form_holds_typed_2170` | PASS 3 | PASS 13 | PASS 17 | PASS 13 / PASS 17 |
| `new_tab_door_writes_its_line_2171` | PASS 7 | PASS 7 | PASS 38 | PASS 7 / PASS 38 |
| `way_down_busy_other_reason_2172` | PASS 13 | PASS 19 | PASS 24 | PASS 19 / PASS 24 |
| `way_down_while_a_point_runs_2103` | PASS 9 | PASS 14 | PASS 16 | PASS 14 / PASS 16 |
| `cadence_window_hop_log` | SKIP | PASS | PASS | |
| `replay_door_1619` | PASS 63 | PASS 65 | PASS 65 | |

The suites a grep finds for `.tabs.x`, `next_tab`, `prev_tab`, `swap_tabs`, and the six
that read the tab button's command, on the arms each is registered for (by hand on both
where it is in no list), all PASS: `close_button_quits_1997`, `close_button_tab_asks_2050`,
`close_window_force`, `close_window_restores_prev_tab`, `close_with_viewer`,
`doors_ask_before_sheet_goes_1994`, `doors_count_places_first_2000`,
`full_tab_row_can_be_reached_2001`, `last_tab_close_empties_undo_2002`,
`move_given_up_at_quit_and_way_up_2113`, `multi_window` (display),
`pristine_untitled_viewer_0172`, `save_asks_after_another_tabs_save_2096`,
`status_label_follows_tab_2079`, `undo_kept_across_a_look_2008`,
`yes_on_never_saved_sheet_opens_save_as_2032`, `edited_sheets_say_it_1950`,
`block_tab_closes_without_a_word_2077`, `close_entries_follow_ctrl_w_2107`,
`tab_close_under_quit_form_2105`. `test_wave_viewer` (the grep's last name) was not run:
its text names the keys in a comment only.
The family of the first pass (the 60 names of its last batch) and three of the reader's
(`already_open_question_1954`, `file_doors_ask_1959`, `descend_goback_selflog`): PASS but
for `hi_descend` above. The whole table: `/home/analog/gbs15/R12/D/logs/ap_table.md`.
Fences: `test_issue_stamp` PASS 102, `tclsh tests/headless/issue_stamp.tcl` `ok (0
problems)`, `test_home_isolation` PASS 123, `test_no_untitled_litter`,
`test_fluid_capture_1817`, `test_registered_banner_1626` PASS; `test_startup_quiz` after
the new question PASS 643 / 728 / 728.
AFTER THE LAST REPAIR (row R10 and the wrapper's reading, 10:31 by `date`; Tcl only, no
build): the 2171 suite again on the three arms and at 1366x768 (the figures in the table
are these; in the run `ap` it had 37 checks with the log), and the run `ap2`
(`logs/ap2.out`, 10:31:53 to 10:34:36): the other three suites of the table, the suites of
the door's helpers and of the Quit (`2110`, `2109`, `2075`, `1961`, `1978`, `2051`, `2105`,
`2106`, `2104`, `1998`, `2107`, `2111`), `replay_door_1619` and `startup_quiz`: 17 suites,
40 runs, 40 PASS. The other suites of the run `ap` were not run again after it: they do
not reach `door_press_wrapper`'s menu arm, which is all that changed.
Probes of this pass (each one run, bounded): `p5` (the sibling, before the repair), `p6`
(the frames between the Quit and the menu's wrapper), `p7`, `p7b` (two runs that stood to
their bound of 200 s and 100 s: a generated double click on the sheet raised a modal form;
nothing was signalled), `p7c` (the separate-windows measure, also on the base binary).

### What changed that nobody asked for (this pass)

- A click on a tab now adds one line to the session log and, as every line written by
  `xschem log_action`, to the Command window's pane.
- The eleventh round's comments for a typed line that met a refused door are narrowed to
  the typed door itself; the other typed lines are live again, as before that round.
- `hi_descend_finish` has a sixth, optional argument; `open_sub_schematic` now reads its
  second argument (it ignored it) and has a third.

### About my own runs in this pass

No `kill`, `pkill` or `killall`; no process was signalled. Two probe runs (`p7`, `p7b`)
stood at a modal form to their own bounds and ended there. The base binary ran my suite
file and one probe through `XSCHEM=`; `/home/analog/g11z` is unchanged (`git status
--short` empty). The rehearsal ran ten times in this pass (the main card four times,
three of them at 1366x768; the tab card's session three times and its replay three
times, the first replay with the Quit's line in the log); each left a home, a bench and a log folder under
`/home/analog/gbs15/R12/D/reh/`, not removed. One edit of `src/startup_quiz_bank.tcl`
(the new question) was made while the run `ap` was under way, after the quiz suite's
turn in it; the quiz suite was run again after it.

### What above no longer holds

- `## Gaps I know of`, second point: the Quit's other ways of ending nothing are driven
  now (R8, R9; the busy window and the campaign by reading). Ctrl-w answered `Cancel` is
  still not driven and not changed.
- `## Join`, lesson 1, now: a menu entry pressed by a hand is `invoke active`, and `active`
  is gone once the entry's command has run a question's loop; a suite's pick by number
  cannot see a helper that reads the entry back through that index (row R10 presses it
  as Tk does). A fourth lesson for `doc/claude/TEST_LESSONS.md`, not written there by me.
- `## The user's form`, step 3 and "Where the sentences stand": replaced by the steps
  below.

### Look steps (ruling R6), as typed at 1366x768 and at 1920x1080 from the first line

Method as in `## The user's form` (`reh/reh2.sh`, `reh/reh_d12.tcl`; outputs
`logs/reh_b4.txt` at 1366x768, on the final code, and `logs/reh_a3.txt` at 1920x1080,
before the last repair; the R2 card `reh/reh_d12_tab.tcl` and `reh/reh_d12_replay.tcl`,
outputs `logs/reh_t3.txt` and `logs/reh_r3.txt` at 1366x768, on the final code). The
rehearsal picks a menu entry by its number; row R10 is what presses it as Tk does. New here: a click is a pointer move, a press and a
release on the block's own place, followed by `raise .` (what a window manager does at a
click into a window; a generated press does not reach it); a key goes to the widget that
holds the keyboard, not to one forced.

**Where each sentence is read, in the user's saved window on a screen 768 high.** The
main window is 1307x1040+51+30: the status line (label at y 1099) is under the screen's
edge at 768 and at 1080 alike, so no sentence can be read there in this geometry. The
Command window (659x292+352+225) is on the screen but UNDER the main window at the start
(stacking, lowest first: `.ciw . .libmgr`). **Alt+F5 with the pointer on the sheet brings
it in front** (the command `Raise CIW window`, also in the palette of Ctrl-Shift-p); the
keyboard is then in its entry, so the next key on the sheet needs a click on the sheet
first, and that click puts the main window over it again. After Alt+F5 the Command
window's last lines are the sentence, then `ciw_create`, then `window 1 activated: CIW`:
the sentence is the third line from the bottom.

Steps 0 to 2 and 4 to 11 are as written above. Step 3 is replaced:

3. After the letter the keyboard is in the form's name field. Ctrl-Shift-x typed now goes
   to that field: nothing happens (no box, no tab, the status line empty, the form still
   holds `q`). **Click the block `x1` once** (it stays selected; the keyboard is on the
   sheet; no box came and the form still holds `q`), then Ctrl-Shift-x: no box, no tab;
   the status line `Press OK or Cancel in the Edit Properties form first (Descend)`
   (under the edge here). Alt+F5: the Command window in front, third line from the bottom
   `Press OK or Cancel in the Edit Properties form first: it holds changes that are not
   applied, so nothing was opened (Descend)`; the form still holds `q`. Click the block
   again before step 4.
   Step 0's Ctrl-Shift-x needs the same click on the block first.

The same at both sizes but for the places (the block at screen x483,y652 at 1366x768, on
the screen).

**New look steps for ruling R2 (a click on a tab is in the log), from a fresh start with
`--logdir`:**

T1. Click the block `x1`. File > `Open selected schematic in new window`, `OK` at `Already
    open` (366x442, its buttons at y 727 to 755 of 768): a second tab `bandgap.sch`, in
    front, one level down.
T2. Click the bench's tab `tb_bandgap.sch` (the first of the tab row, at screen x112,y116):
    the bench is in front. The log's last line: `xschem new_schematic switch .drw`. A
    second click on the same tab adds nothing.
T3. Alt+F5, then type `xschem wire 600 -300 700 -300` in the Command window: the title
    reads `tb_bandgap.sch*`; the bench has one wire more, the block's tab none. The log's
    last lines: `open_sub_schematic x1`, `xschem new_schematic switch .drw`, `ciw_create`,
    `xschem wire 600 -300 700 -300`.
T4. File > `Quit Xschem`, `No` at `Ask Save` (`Schematic "tb_bandgap.sch" has unsaved
    changes. It is the sheet of tab [3], the tab in front ...`): xschem ends; no autosave
    file is left beside the bench.
T5. THE REPLAY: start again on the same bench, Alt+F5, type `replay_action_log_run <the
    session's Xschem.log>`. Run here on a copy of the log WITHOUT its last line: two tabs
    as in the session (`tb_bandgap.sch*` at level 0 with the wire, `bandgap.sch` one level
    down), the bench's tab in front, no box asked. Before this pass the wire's line ran in
    the block's tab (the reader's F2).
    **What the card must say about the log's last line**: a Quit that went through writes
    `xschem exit closewindow force`. In my copy a replay of that line closes the tab in
    front (measured, `logs/reh_r.txt`: one tab left, on `bandgap.sch`). Item C's rule for
    the replay's quit line is not in my copy; with it the line goes through the asked Quit
    (read in `/home/analog/g12c`, not run). The driver runs T5 whole after the join.

### Cards (ruling R7)

- **D-C1 (2170), reworded.** Built: the door refuses only when the form holds something
  typed AND shows an instance of the tab in front. What the narrowing leaves: a form typed
  for a block of ONE tab does not stop a door taken in ANOTHER tab (the reader's
  `a_form2`). Item B's rule covers it at the join: `newwin_form_typed` asks B's helper
  there, and the driver adds `a_form2` as a row. Not built here.
- **F9 / D-O2 (2172's line after the dialog is closed).** The join's, with item E: a
  fourth cause, taken down by E's mark per window. My flag `descend_busy_other_told` is
  one for the whole program; not changed here.
- **F8, OPEN, recommendation `leave`.** One instance name with an unbalanced brace on the
  sheet stops the replay of the door's line for every instance of that sheet (older;
  Open 6 of issue 2171).
- **F11 second point, OPEN, recommendation `build`, second batch.** The Descend form's
  `OK` in a busy window writes `xschem unselect_all` into the log and the Command window
  at every press (older, before and after alike). F11 first point is item B's ground.
- **D-O1 stays OPEN**, recommendation `build`, second batch. **D-O3, D-O4** as written.
- Older, beside the item: `test_descend_doors_1228` is red with a display before and after
  alike (the reader's measure; in the first list only).

### What the driver does at the join (this pass)

1. Item B: `newwin_form_typed` asks B's helper for the window a typed form belongs to; the
   reader's steps `a_form2` become a row (card D-C1).
2. Item E: the fourth cause for issue 2172's line and its take-down by E's mark per window
   (F9, D-O2).
3. Item C: look step T5 run whole, with the Quit's own last line in the log.
4. `doc/claude/TEST_LESSONS.md`: the four lessons (three under `## Join` above, the
   fourth under "What above no longer holds").
5. Cards for the page: F8 (`leave`), F11 second point (`build`, second batch), D-O1
   (`build`, second batch), D-O3 and D-O4 as written; the look steps of this part replace
   step 3 and add T1 to T5.

### Join (this pass)

- **`src/xinit.c`, `create_new_tab()`: ONE line** (the tab button's `-command`:
  `tab_by_hand new_schematic switch .x<n>.drw`). Read, not merged: item E's commit `a26860d4d` does
  not change that file; item M's uncommitted hunks there are not in `create_new_tab()`.
- `src/xschem.tcl`: the first tab's button in `setup_tabbed_interface` (one line);
  `tab_by_hand` stands right before that proc. Readers of the button's command take its
  fourth word: unchanged.
- `quit_xschem`: my hunks are at its returns (the second press, the walk's refusal, the
  two `*_close_ask` lines, the `if {!$go}` block). Item C did not change that proc; its
  `replay_quit_line` calls it, and the Quit then writes nothing (R1).
- `hi_descend_finish` (sixth optional argument `own`): item G's callers of `xschem
  descend` in `src/ase.tcl` do not call it. Item E's one line in `hi_descend_newwin` is
  below my hunks, as before.
- `src/actions.c`, `descend_schematic()`: one `tclsetvar` line before `descend_took_own =
  0;`. `test_fluid_capture_1817` (C reads and sets of Tcl variables) is green with it.
- The quiz proof of `new-tab-door-in-session-log` names the body's new line.

## Last pass (rulings12_Dc)

The driver's rulings on the closing read (`verify12_Dc.md`). Clock by `date`: begun
11:16:56, limit 12:06:56, papers closed 11:29:28. Where this part and a part above differ, this part holds. R3, R4
and R5 stand as built.

### What is built, per ruling

- **L1 (F1, HIGH, made by repair pass 1).** `door_line_commands` (new) cuts the typed text
  into Tcl commands: a newline or a `;` cuts only where the piece so far answers `info
  complete` and the character is not escaped by a backslash; an empty piece is no command;
  a piece that begins with `#` runs to the end of its line and is no command.
  `door_is_whole_line` now answers 1 when EXACTLY ONE command is left and its first word
  is the door's name, with or without `::`. Nothing is split or rewritten in the log: the
  comment and the live line are the typed text as typed.
- **L2 (F3, HIGH, older).** ONE hunk in `src/callback.c`: in `handle_key_press()`, `case
  XK_Tab`, the branch of Control alone, the call `new_schematic("switch", "previous", "",
  1);` is `tcleval("tab_by_hand new_schematic switch previous");` (and one comment line);
  its guard and the lines around it are as they were. `tab_by_hand` puts the window that
  came in front in the place of `previous` and then applies its own rule: one line `xschem
  new_schematic switch <window>` only when the tab in front really changed. With one tab
  nothing changes and nothing is written; a script's `xschem new_schematic switch
  previous` does not come through that branch.
- **L3, L4.** Nothing built. Issue 2171's Limits say what the closing reader measured
  (the Quit's bare `xschem save`; a tab's line that names a window that is not there;
  `Close schematic` of the block's tab with the bench edited; a line that stays live whole
  and what its replay does; `after idle {door}` written twice). Cards below.
- **L5.** `newwin_press_wrapper` is taken out: `/usr/bin/grep -rn` over my copy finds it
  only at its own definition and in older papers; over `/home/analog/g12{e,c,b,n2,m}` only
  in each copy's `src/xschem.tcl` (the base's text: none of their diffs adds a line that
  names it), and in no suite.

Changed in this pass: `door_is_whole_line`, `tab_by_hand` (`src/xschem.tcl`);
`handle_key_press()` (`src/callback.c`, the one hunk); the `why` and the proof of the quiz
question `tab-click-in-session-log` (the proof now also reads the hunk's line in
`src/callback.c`). Added: `door_line_commands`. Removed: `newwin_press_wrapper`.

### Rows (`test_new_tab_door_writes_its_line_2171`), each seen red on the copy as it stood

Run `w0` before any change of code (`logs/w0_*`): `6 FAILED (38 passed)` with the log, `1
FAILED (7 passed)` without. After: 44 with the log, 8 without.

| row | what it reads | red on the copy as it stood |
|---|---|---|
| W1 (every arm) | the closing reader's unit table, every line with its new answer, and more lines of the same kind; five lines of the door into a new tab | `quit_xschem ;# bye`, `quit_xschem;`, `quit_xschem; `, `quit_xschem ";"` and a comment line before the door answered 0; `open_sub_schematic x1;xschem wire ...` answered 1 |
| W2 | the reader's `semi` by the real road: the door, a click on the bench's tab, the typed line of the door and a wire with no blank at the `;`, `Cancel` at `Already open` | the whole line a comment, the wire lost at the replay |
| W3 | the reader's `bz1`, `bz2` in a busy window | `bz1` a comment, `bz2` live |
| W4 | `a_r1door` d4, d14 (`open_sub_schematic x1 ;# a look`, `open_sub_schematic "x1";`) | both live |
| W5 | `a_r1quit` q3, q4 (`quit_xschem ;# bye`, `quit_xschem;`) | both live |
| W6 | the reader's `s_ctab`: Ctrl-Tab by the REAL key, then a typed wire; the replay in a fresh xschem; the key with one tab | no line for the key; the wire on the bench at the replay |

R1 to R3 and R10 stayed green on every run of this pass.

**Row W2 and the rulings' words "the replay keeps the wire": what is true.** The line is
live and whole, so a replay runs the wire's command; it does not lose it. But the line's
door is pressed again at the replay, a script is asked nothing there, and a tab opens that
the session gave up; the wire is drawn in THAT tab, not on the bench. Row W2 pins it as
measured on the suite's bench (the session: `tb.sch` 4 wires, `blk.sch` 2; the fresh
xschem: `tb.sch` 3, `blk.sch` 2, a third tab `blk.sch` 3). On the user's bench the block's
tab is read-only, so the reader's probe `s_d3.tcl` case `semi` replayed will open the tab
and then stop at the wire (`xschem wire: schematic is read-only`), as its `a_cut_rp` did.
This is ruling L4's Limit (kept as ruled; card below), not something L1 can cure without
splitting the line in the log, which L1 forbids.

**Row R10, what is true (L5).** It fences the second cut of repair pass 1 (the entry read
back through the index of Tk's `invoke`); it is GREEN on the snapshot before that pass, as
the closing reader measured, because that code looked at the frame's proc only. It answers
the Quit's question by a stand-in for `ask_save` that deactivates the entry; with the real
box the reader's `a_r1quit` qm2 and `a_r1door` m2 wrote the comment.

**`close_schematic_entry_state` (L5).** It reads the tabs' count, the tab in front, the
sheet, its `*`, any level's `*` (`hierarchy_modified`) AND the level (`currsch`).

### What was run after the pass (one process tree at a time, each behind the guard; no guard wait)

Build after the C change: `make -C src`, serial and niced, rc 0, no warning line
(`logs/make6.log`). Run `lp` (`last_pass.sh`, `logs/lp.out`, 11:25:08 to 11:28:35 by
`date`), all PASS but one SKIP; then the 2171 suite once more on the final text (`lpf`).

| suite | `--nogui` | display | `--logdir` | 1366x768 `--logdir` |
|---|---|---|---|---|
| `door_refuses_while_form_holds_typed_2170` | PASS 3 | PASS 13 | PASS 17 | PASS 17 |
| `new_tab_door_writes_its_line_2171` | PASS 8 | PASS 8 | PASS 44 | PASS 44 |
| `way_down_busy_other_reason_2172` | PASS 13 | PASS 19 | PASS 24 | PASS 24 |
| `way_down_while_a_point_runs_2103` | PASS 9 | PASS 14 | PASS 16 | PASS 16 |
| `door_refuses_while_another_command_waits_2110` | PASS 3 | PASS 14 | PASS 22 | |
| `thing_in_hand_given_up_by_u_2117` | PASS 2 | PASS 2 | PASS 36 | |
| `save_asks_after_another_tabs_save_2096` | PASS 4 | PASS 75 | PASS 84 | |
| `cadence_window_hop_log` | SKIP (no Tk) | PASS | PASS | |
| `replay_door_1619` | PASS 63 | PASS 65 | PASS 65 | |
| `startup_quiz` | PASS 643 | PASS 728 | PASS 728 | |

`test_issue_stamp` PASS 102; `tclsh tests/headless/issue_stamp.tcl` `ok (0 problems)`;
`test_home_isolation` PASS 123. The family of repair pass 1 (78 suites) was NOT run again
in this pass: the rulings name the list above, and the driver runs the suites itself.

### About my own runs in this pass

No `kill`, `pkill` or `killall`; no process was signalled; no run stood to its bound. The
2171 suite ran once before any change of code (the red rows), three times while row W2
was brought to what is measured, then in the run `lp` and once more after it (both on the
three arms and at 1366x768). Two comments in
`src/xschem.tcl` and one sentence of issue 2171 got the C function's right name
(`handle_key_press()`) while the run `lp` was under way, by an atomic replace of the
file; the 2171 suite was run again after it. The rehearsal ran twice (the tab card with
T6, and its replay), each leaving its folders under `/home/analog/gbs15/R12/D/reh/`.
Nothing was written outside `/home/analog/g12d` and `/home/analog/gbs15/R12/D/`.

### Look step T6 (ruling L2), typed as written at 1366x768 in the user's form

After T2 (two tabs, the bench's in front), before T3:

T6. Ctrl-Tab with the pointer on the sheet: the block's tab `bandgap.sch (read-only)` is
    in front; the log's last line `xschem new_schematic switch .x1.drw`. Ctrl-Tab once
    more: the bench is in front; the last line `xschem new_schematic switch .drw`.

Run in `reh/reh_d12_tab.tcl` between T2 and T3 (`logs/reh_t4.txt`), with T3 and T4 after
it and T5's replay on the log without its last line (`logs/reh_r4.txt`): two tabs, the
wire on the bench, the bench in front, no box, as the session ended.

### Cards (this pass)

- **F2, OPEN, `build`, second batch, with the session log's other cards.** The Quit's save
  says WHICH window was saved and writes nothing for a save that failed (older, HIGH; Open
  7 of issue 2171).
- **F5, OPEN, `build`, second batch.** A replay stops with one sentence at a tab's line
  that names a window that is not there (Open 8).
- **F7, OPEN, `build`, second batch, the same item.** File > `Close schematic` of the
  block's tab with the bench edited asks a box at the replay (Open 9).
- **F4, OPEN, `leave`.** A line of several commands, or a door inside `if`, `catch`,
  `after`, `source` or a proc, stays live whole; its replay presses the door again (Open
  10; the reader's figure: 4 tabs for 2, then `replay STOPPED`).
- F6: a Limits line, no card. The cards of repair pass 1 stand.

### Join (this pass)

- **`src/callback.c`: ONE hunk**, in `handle_key_press()`, `case XK_Tab`, the branch of
  Control alone (named above). Item N2 changes that file; none of its hunks is in that
  function (read: `git diff 5482231da ba7ddb067 -- src/callback.c` of
  `/home/analog/g12n2`, no hunk header names `handle_key_press`). No other copy that I
  read (`g12e`, `g12c`, `g12b`, `g12m`, `g12k`, `g12g`, `g12j`) changes that file.
- **Item C, the closing reader's note, NOT built here.** With `replay_quit_line` (read in
  `/home/analog/g12c`, not run): at a replayed Quit that does NOT go through, C raises; my
  helper sees `replay_action_log_run <file>` as the wrapper's own command and writes
  nothing; `ciw_exec` then writes `# failed: replay_action_log_run <file>`, so a typed
  replay whose lines did work is a comment again. At a Quit that goes through, the process
  ends before `ciw_exec` writes the typed line. The join needs a row for each.
- `door_is_whole_line` keeps its two arguments and its answers 0 and 1; its three callers
  are mine. `newwin_press_wrapper` is gone (no caller anywhere, above).
- The quiz question `tab-click-in-session-log`: its proof has a third leg, the hunk's line
  in `src/callback.c`; a join that moves that line moves the proof.

## Files changed (`git status --short`)

```
 M doc/claude/issues/2077-ctrl-w-in-a-blocks-tab-closes-without-a-word-while-another-tab-holds-the-bench.md
 M doc/claude/issues/2103-a-way-down-pressed-while-a-point-of-a-campaign-runs-says-the-true-reason.md
 M doc/claude/issues/2110-a-door-into-a-new-tab-refuses-while-another-command-waits.md
 M src/actions.c
 M src/callback.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_way_down_while_a_point_runs_2103.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2170-a-door-into-a-new-tab-refuses-while-the-property-form-holds-something-typed.md
?? doc/claude/issues/2171-the-door-into-a-new-tab-writes-the-line-that-makes-its-tab-into-the-session-log.md
?? doc/claude/issues/2172-a-way-down-pressed-in-a-window-busy-for-another-reason-says-one-sentence.md
?? doc/claude/left_1915_batch/receipts/R12-D-fix.md
?? tests/headless/test_door_refuses_while_form_holds_typed_2170.tcl
?? tests/headless/test_new_tab_door_writes_its_line_2171.tcl
?? tests/headless/test_way_down_busy_other_reason_2172.tcl
```
