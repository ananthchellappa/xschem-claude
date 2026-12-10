# R11-D: the doors into a new tab or window (issues 2109, 2110, 2111, 2112)

Item D of the eleventh round. Built in `/home/analog/g11d` on `8d770b5bc` (the round's base
`ce551a8a6` plus the four committed items A part 1, E, B and C). Not committed. Probes, logs
and the rehearsal: `/home/analog/gbs15/R11/D/` (`probe/`, `logs/`, `reh/`).

Verdict: **done** (all four cards built; what is not driven is under `## Gaps I know of`).
Repair pass 1 after the second reading: done (`### Repair pass 1`, the last part of `## What
is built`); it turns a few sentences of the first pass, each marked where it stands.

## Procs and C functions changed or added (full names)

`src/xschem.tcl`
- added: `newwin_inside_wait`, `newwin_other_command_waits`, `newwin_busy_say`,
  `newwin_press_wrapper`, `newwin_press_not_logged`, `newwin_busy_refusal`; in repair pass 1
  `newwin_press_declined`
- changed: `newwin_refused_first` (its first test and its two sentences moved into
  `newwin_busy_refusal` / `newwin_busy_say`; the words are the same), `open_sub_schematic`
  (one line in the arm with nothing selected), `hi_descend` (its first line: the sentence when
  the target is a new tab or window); in repair pass 1 `already_open_beside_ask` (issue
  1961's question: its Cancel now calls `newwin_press_declined`)

`src/actions.c`
- added: `already_open_answered()` (and the file-static `already_open_answered_for`)
- changed: `ask_new_file()` (a local `asked_ok`, one `else` at its box, three lines around
  its call of `xschem load_new_window`; in repair pass 1 the two lines where `Already open`
  is answered Cancel also write `# declined: xschem load`)

`src/scheduler.c`
- changed: `xschem_cmds_l()`, its `load_new_window` arm (issue 2112's refusal before any
  question; issue 2109's `!already_open_answered(f) &&` in front of its box)

`src/callback.c`
- changed: `handle_key_press()`, the Alt-e branch of `case 'e'` (the word `::key_mark_win`
  is withdrawn for the call of `open_sub_schematic` and put back)

`src/xschem.h`: the declaration of `already_open_answered()`.

`src/startup_quiz_bank.tcl`: four questions (below). `tests/run_regression.tcl`: the four
suites. `tests/headless/test_already_open_question_1954.tcl`: row O8a turned (below).
`doc/claude/issues/2030-*.md` and `2078-*.md`: one pointer each at the open point that is
now built.

## What is built

### Issue 2109: `Already open` once at File > Open into a new tab (card `once`)

Today, measured on `/home/analog/g11o` and on `8d770b5bc`: with `open_in_new_window` on, a
second tab on another sheet, File > `Open` of the bench the first tab shows: the box twice,
then the tab (row O1: `{0 2 0 1 1 {0 tb.sch}}`). Cause: `ask_new_file()` asks
`already_open_box()` and then runs `xschem load_new_window <file>`, whose arm asks the same
box for the same file.

Now: `ask_new_file()` notes the file's name (as the command spells it) after an `OK` at its
own box, for the length of its call of the command; the arm reads `already_open_answered(f)`
before its box. The note is read once and holds for that one name, so the command asks as
before at every other press (a script, the file chooser, a typed line; rows O3 and O4, each
run right after a press of File > `Open`). The first question stays; the second is gone.
With every place taken nothing was changed (no box, the sentence, the tab in front stays).

### Issue 2110: the door refuses while another command waits (card `inside`)

Today, measured on both: with Shift+B's dialog `Text input` up (`xschem get semaphore` 1,
`::key_mark_win` `.drw`, `alt2::other_mark` 0), each of File > `Open selected schematic in new
window`, Ctrl-Shift-x (the rc's own binding, pressed as a key event on the canvas), the
Descend form's `New tab`, Alt-e, and the door's line typed in the Command window asks
`Already open` (rows K1 to K4, K6: asked 1, no sentence). The older door: with the form of
Tools > `Insert text` up and nothing selected, the File menu's entry asks `Already open` and,
even at `Cancel`, leaves the bench changed (row K5: `everything as it was` 0).

THE TEST, CHECKED IN THE EDITOR (`probe/p1.tcl`, `logs/p1_g11d.txt`): from inside the door,
`info frame` lists every command under way, across the event loop of a waiting dialog: the
door's own callers, then `tkwait window .dialog`, then `text_line ...`,
`update_schematic_header`, and the key's `xschem callback .drw 2 300 300 66 0 0 1`. So the
option's test holds in xschem as it held in plain Tcl. Two things the editor showed that
plain Tcl could not:

1. A generated key goes to the window that holds the keyboard: with the dialog up the
   keyboard is in `.dialog`, and Ctrl-Shift-x reaches the canvas only after a click there
   (the row gives the canvas the keyboard first, as a hand's click does). The dialog holds no
   grab (`grab current` is empty), so that click is possible.
2. Alt-e runs through the editor's key handler and takes its own mark off for the door
   (`xctx->semaphore--`): inside Shift+B's dialog the count is then 1 and `::key_mark_win` is
   still `.drw`, the word of Shift+B, so the frame test alone (which trusts a key of the
   handler) would have let Alt-e through. Cured in `callback()`: the word is withdrawn for
   Alt-e's call of the door.

EVERY CALLER OF THE TWO DOORS THAT WAITS ITSELF, read:
- `open_sub_schematic`: the File menu's entry (`menu_action_logged`, through
  `menu_invoke_logged`), Alt-e (`callback()`), the Command palette and a typed line. None
  waits.
- `hi_descend_newwin`: `hi_descend_do_body` from `hi_descend_do`, called by `hi_descend`
  (a key, a script, `cadence::descend_into_inst_newwin_ro`) and by `hi_descend_dialog_body`.
  The form waits (`tkwait window $w`) and calls the door AFTER its wait has ended, so its own
  wait is never above the door. `hi_descend_pick_done` opens the form from an idle callback.
  The context menu has no entry for either door.
So no caller runs a door from inside a wait of its own, and the test needs no exception.

The rule built (`newwin_other_command_waits`): refuse when `alt2::other_mark` says so (as
before), or when the window is marked and, going outward from the door, a `tkwait` or `vwait`
is met before the editor's key handler (`xschem callback`). Asked first of all in
`newwin_refused_first` and, new, in the arm of `open_sub_schematic` with nothing selected.
The mark used is the window's own count; none was added.

### Issue 2111: the Descend form's command says why (card `say`)

Today, measured on both: `hi_descend target=new_tab inst=x1` and `hi_descend target=new_window
mode=readonly` with the window's count at 2 or more: answer empty, nothing said (rows D1, D2,
F1). Now `hi_descend` says `newwin_busy_say Descend` there for those two targets. Silent as
before, and pinned by rows D3 and D4: `target=current`, and no argument (the form).

### Issue 2112: a typed `load_new_window` of an unreadable file makes no tab (card `say`)

Today, measured on both, typed with issue 1930's mark and in the Command window itself: a
tab with an empty sheet under the file's name, no alert, no line (rows T1 to T3). Now the
arm asks `load_refused_there(f)` first when the line is a person's (`typed_load_asks()`),
except in an untouched untitled window (the line loads into that window and the typed load
refuses it there, once: row T7, green before and after). A SCRIPT is answered as before (row
T6: the tab); A HAND gets the alert and the Command window's line, and no tab.

### The four quiz questions (`src/startup_quiz_bank.tcl`, before `This quiz`)

`open-into-new-tab-asks-already-open-once` (topic `Already open`, new, 1),
`new-tab-door-refused-while-a-dialog-waits` and `descend-command-says-why-when-busy` (topic
`Busy windows`, 3 before, 5 now), `typed-load-new-window-of-an-unreadable-file` (topic `Typed
commands`, 1 before, 2 now). Two true, two false. Each proof quotes text that is this
item's alone.

### Repair pass 1 (10 December, after the second reading; rulings `rulings11_D1.md`)

Probes, launchers and logs of this pass: `/home/analog/gbs15/R11/D/rp1/`.

**R1, built (both `Cancel` roads; 16 lines of code, closing braces counted).** `Cancel` at `Already open` left
a live line in the session log: `xschem load` at File > `Open`, `open_sub_schematic` at File
> `Open selected schematic in new window`. Now a comment and no live line:
- `ask_new_file()` (`src/actions.c`): the two places where File > `Open` asks `Already open`
  (the open, into a new tab or into this window, of a sheet another tab shows; the open over
  the window when another window went down from the sheet) write `# declined: xschem load`
  at Cancel, `door_stop_log()`'s form. Row L2 drives the first place with
  `open_in_new_window` on; the setting off and the second place are by reading, no row.
- `already_open_beside_ask` (`src/xschem.tcl`) calls the new `newwin_press_declined` at
  Cancel: the File menu's entry leaves `# declined: open_sub_schematic`, the door's line
  typed in the Command window goes in as its comment (`typed_line_declined`); a press no
  wrapper writes leaves nothing, as before. The wrapper is looked for as
  `newwin_press_wrapper` looks (outward, up to the first wait).
- No line of the log changes for a door that opened (the roads with `OK`).
- Rows, red on this copy before the pass's code and on the code before the round, with
  `--logdir` (`rp1/c1_now_*`, `rp1/c1_before_*`), green after (`rp1/c2_logdir_*`):
  T2109-L2 (`{picked 1 0 {{xschem load}} {}}`), T2109-L3 (the replay: the Load form came
  once, `{1 1 0 0}`), T2110-L6 (`{picked 1 0 open_sub_schematic {}}`), T2110-L7 (the replay
  made a tab, `{1 0 1}`), T2110-L8 (the typed line stayed live). L2 and L6 press the menu's
  own entry (`menu_pick` in the fixture: the entry's command through the wrapper of every
  menu pick). The replay rows give the part of the log back to the SAME xschem with the
  Load form counted and given up.
- The second reader's log probe and its replay in a FRESH xschem, run again on this pass's
  code in the user's form at 1366x768 (copies of `Dv/pC1.tcl` and `Dv/pC2.tcl` in `rp1/`,
  without the reader's `-flush` call, which wrote a line into the log; `rp1/logs/C1_after.txt`,
  `C2_after.txt`). Road R4 (the menu's door, `Cancel`): the live lines are the probe's own
  `xschem unselect_all` and nothing else (it was `open_sub_schematic` too); the replay: the
  session made 0 tabs, the replay 0, no box at the replay (it was one box and a tab). Road
  R7 (File > `Open`, `Cancel`): no live line (it was `xschem load`); the replay: 0 and 0,
  the Load form came 0 times (it was once). The roads with `OK` are as the reader found
  them: R5 `xschem descend -inst x1` and no tab line, the replay leaves the tab out (card
  `B-door-not-in-log`); R8 `xschem load_new_window {<bench>}`, 1 and 1. R1, R2, R3 and R6:
  no tab at the replay, as the reader found.
- Not built, card D-O5: the Load form given up (road R9e). The form's answer is tested in
  another place of `ask_new_file()`, so the lines above do not cover it.
- Not built, said in issue 2110's Limits: `Cancel` with nothing selected (asked inside
  `xschem new_schematic create`); the full house and a selection with no block (F1's rest).
- Confirm card D-C4.

**R2, measured, nothing built; card D-O4, recommendation `refuse`.** In the user's form at
1366x768 (`rp1/pq.tcl`, the second reader's `pD.tcl` as its start; `rp1/q_after.txt`,
`q_before.txt`, `q_ctl_after.txt`): `q` on the selected block, one letter typed in the name
field (the field's text is selected, so the name reads `z`), Ctrl-Shift-x, `OK` at `Already
open`: the block's tab in front, the form still up. The form's `OK`: the form closes, no
name is changed on either sheet, `*` 0 on both, nothing in the Command window. The same on
the code before the round. The control without the door: the block is renamed, `*` 1, and
the Command window shows `xschem apply_properties current 2 name="z" name=x1 1`. So the
typed edit is dropped without a word.

**R3, measured, nothing built; row L3 reworked.** With `--logdir`, the stock keys
(`rp1/p3.tcl`, `rp1/p3_after.txt`, `p3_before.txt`): Tools > `Insert text` (the menu's own
entry), the form's `OK`, a click: the text is placed. With nothing pressed inside the wait
both trees log `xschem place_text` and `xschem text 190 -120 0 0 measured {} 0.4 1`. With
File > `Open selected schematic in new window` pressed inside the wait (nothing selected):
this copy says the sentence and logs `xschem text ...` only; the code before the round asks
`Already open` (answered Cancel) and logs `open_sub_schematic` (live) and `xschem text ...`.
Both lose the pick's line `xschem place_text`; this copy loses no line that the code before
the round wrote. One Limits line in issue 2110.
Row T2110-L3 now drives the product's spelling of a wrapper the walk can meet: `xschem
place_text` typed in the Command window itself (`ciw_exec`), its form waiting, the Descend
form's `New tab` refused inside (no line is logged inside the wait: the lesson is in
`doc/claude/TEST_LESSONS.md`). Seen red with the stop at the first wait taken out of
`newwin_press_wrapper` (one run with that one line out of `src/xschem.tcl`, the file then
put back and compared: `rp1/mut_logdir_*`, 1 failed of 22): the typed line became
`# declined: xschem place_text`. With the real entry of Tools > `Insert text` (a bare
command under `menu_invoke_logged`) the walk meets no wrapper it knows with or without the
stop, so no row there can go red for it.

**R4, papers.** Issue 2111 and the Gaps say where a designer meets the sentence; issue 2112
names the folder (row T2112-T8, red on the code before the round: `rp1/before_gui_*`); the
quiz entry says "Alt-e with the stock keys"; D-C1's steps are in the user's keys; the names
`handle_key_press()` and `xschem_cmds_l()`; `menu_invoke_logged`, the trunk and item F in
`## Join`; the lesson without a path outside the tree; the eight owed entries.

**Runs of this pass** (one process tree at a time, each start behind the guard, which waited
60 s once; `logs/r1_*`; 60 runs, all PASS). Checks on `--nogui` / the display / `--logdir`:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_open_asks_already_open_once_2109` | 2 | 8 | 11 |
| `test_door_refuses_while_another_command_waits_2110` | 3 | 14 | 22 |
| `test_descend_command_says_why_when_busy_2111` | 6 | 9 | 11 |
| `test_typed_load_new_window_unreadable_2112` | 2 | 11 | 13 |
| `test_already_open_question_1954` | 10 | 49 | 49 |
| `test_refusal_before_already_open_2075` | 22 | 31 | 31 |
| `test_key_mark_own_window_2078` | 0 | 31 | 31 |
| `test_typed_load_unreadable_refused_2030` | 3 | 23 | 23 |
| `test_unreadable_file_is_not_loaded_1995` | 13 | 32 | 32 |
| `test_doors_count_places_first_2000` | pass | pass | pass |
| `test_alt2_new_tab_and_menu_keys_1981` | 6 | 41 | 41 |
| `test_descend_form_marks_refused_file_2037` | 21 | 29 | 29 |
| `test_descend_newwin_return` | pass | pass | pass |
| `test_save_asks_after_another_tabs_save_2096` (it pins `# declined: xschem load`) | 4 | 72 | 81 |

Display only: 1959 64, 1961 17, 2077 21, 2076 15, 1982 48, 0251 pass, 2103 14, 2032 80,
2029 57, 1994 94. The quiz: `test_startup_quiz` 593 (`--nogui`) and 678 (display).
`test_no_untitled_litter` 21 and 21, `test_registered_banner_1626` 10 and 10,
`test_issue_stamp` 102, `test_home_isolation` 123 (`--nogui`). `tclsh
tests/headless/issue_stamp.tcl`: `ok (0 problems)`. `check_lists.tcl`: terminators 2, `hcases` 403 and `dcases` 365 entries, no duplicates, the quiz bank complete. Build:
serial `make -C src`, rc 0, the one older warning of `actions.c`. Not run in this pass:
`test_hi_descend` and `test_cadence_descend_newwin_ro` by hand, the whole regression.
D-C1's hand steps were run again on this pass's code: `logs/reh_n1366b.txt`, 1366x768, the same 32 lines as the first pass's but for the pointer's place in two status lines.

## Rows and how each was seen red

Each suite was written before the code, run on the display arm with my copy unchanged
(`logs/start_gui_*.txt`: the starting commit `8d770b5bc`) and with the binary of the code
before the round (`XSCHEM=/home/analog/g11o/src/xschem`, `logs/before_gui_*.txt`), the log
rows on `--logdir` as well (`logs/start_logdir_*`, `logs/before_logdir_*`). The reds were the
same on both:

| row | before the round (`g11o`) | starting commit `8d770b5bc` |
|---|---|---|
| T2109-O1 | red: asked 2 | red: asked 2 |
| T2110-K1 to K4 | red: asked 1, no sentence | red, the same |
| T2110-K5 | red: asked 1, bench not as it was | red, the same |
| T2110-K6 | red: the typed line asked the box (`{1 1 0 0 1 1}`) | not run there (the row came after the code) |
| T2110-L2 (`--logdir`) | red: live `open_sub_schematic`, no comment | not run there |
| T2110-L4, L5 (`--logdir`) | red: a replay of the press's part of the log opened a tab (`{1 0}`) | not run there |
| T2110-N1 (both arms) | red: `{0 1} 0 0 0` | red, the same |
| T2110-L1 (`--logdir`) | not run there | red: `{open_sub_schematic}` live |
| T2111-D1, D2, F1 | red: nothing said | red, the same |
| T2111-L1 (`--logdir`) | red: live `hi_descend target=new_tab inst=x1` | not run there |
| T2111-L2 (`--logdir`) | red: the replay opened the tab (`{1 0}`) | not run there |
| T2112-T1, T2, T3 | red: no alert, a tab | red, the same |
| T2112-L1 (`--logdir`) | red: live `xschem load_new_window {...}` | not run there |
| T2112-L2 (`--logdir`) | red: the replay made the tab (`{1 0 0}`) | not run there |

Green before and after (guards): T2109-O2 to O5, L1; T2110-K0, G1 to G3, L3; T2111-D3 to D5;
T2112-T4 to T7. Row L3 (a door refused while a menu pick's form waits takes nothing from that
pick's own line in the log) guards a fault a first cut of this item had BY READING, never
run: it noted the refusal in a global that the waiting pick's wrapper would have read. The
note is now given only to the wrapper the press itself came through
(`newwin_press_wrapper`); L3 was not seen red in the first pass (reworked and seen red in
repair pass 1). Row O8a of `test_already_open_question_1954` pinned the rule the card
replaces ("asks twice"): it went red on the repaired code and was turned, with its reason.

## What was run (the repaired build; one process tree at a time, each behind the guard)

Build: serial `make -C src` behind the guard, rc 0, the six warnings of the driver's own
build log (`/home/analog/gbs15/R11/g11d_make.log`) and no other (`logs/make3.txt`).

The last pass (`logs/batch3_summary.txt`; the suites of issues 2110, 2111 and 2112 once more
on the three arms after their replay rows were added, `logs/c6_*`): every run PASS. Checks
per arm:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_open_asks_already_open_once_2109` (mine) | 2 | 8 | 9 |
| `test_door_refuses_while_another_command_waits_2110` (mine) | 3 | 14 | 19 |
| `test_descend_command_says_why_when_busy_2111` (mine) | 6 | 9 | 11 |
| `test_typed_load_new_window_unreadable_2112` (mine) | 2 | 10 | 12 |
| `test_already_open_question_1954` (row O8a turned) | 10 | 49 | 49 |
| `test_refusal_before_already_open_2075` | 22 | 31 | 31 |
| `test_key_mark_own_window_2078` | 0 | 31 | 31 |
| `test_typed_load_unreadable_refused_2030` | 3 | 23 | 23 |
| `test_unreadable_file_is_not_loaded_1995` | 13 | 32 | 32 |
| `test_doors_count_places_first_2000` | pass | pass | pass |
| `test_alt2_new_tab_and_menu_keys_1981` | 6 | 41 | 41 |
| `test_descend_form_marks_refused_file_2037` | 21 | 29 | 29 |
| `test_descend_newwin_return` | pass | pass | pass |

`test_hi_descend` and `test_cadence_descend_newwin_ro` (not registered) print no banner of
the gate, so `run_suites.sh` says `NORESULT` for them on this copy and on `g11o` alike; run
by hand through `gated_xschem.sh` with and without a display each ends `all checks passed`,
and the output is the same as on `g11o` line for line (`logs/hand_*`, `logs/hand2*`).

Found by grep (the procs changed, the sentence, the rule replaced), display arm, last pass:
`test_file_doors_ask_1959` 64, `test_block_beside_bench_question_1961` 17,
`test_block_tab_closes_without_a_word_2077` 21, `test_one_set_of_words_second_tab_2076` 15,
`test_way_down_refused_stays_1982` 48, `test_descend_refusal_channel_0251` ok,
`test_way_down_while_a_point_runs_2103` 14, `test_yes_on_never_saved_sheet_opens_save_as_2032`
80, `test_typed_reload_and_clear_ask_2029` 57, `test_doors_ask_before_sheet_goes_1994` 94.
One pass earlier (before the log note was tied to the press's own wrapper), on `--nogui` and
the display, all PASS or self-skipped without a display: `test_tab_way_up_shows_own_bench_2040`,
`test_way_down_form_and_attribute_2009`, `test_way_down_not_a_schematic_2010`,
`test_autosave_sentence_names_the_cause_1992`, `test_cadence_window_hop_log`,
`test_undo_kept_across_a_look_2008`, `test_drag_abort_backup_1716`
(`logs/batch1_summary.txt`).

Fences, last pass: `--nogui`: `test_issue_stamp` 102, `test_home_isolation` 123,
`test_startup_quiz` 593, `test_ase_saved_results_1705` 79, `test_registered_banner_1626` 10,
`test_no_untitled_litter` 21, `test_ase_simchoice_1395` 31, `test_fluid_capture_1817` pass;
display: `test_startup_quiz` 678, `test_no_untitled_litter` 21, `test_registered_banner_1626`
10. `check_lists.tcl`: two terminators, `hcases` 403 and `dcases` 365 entries, each ending at
`test_no_untitled_litter`, no entry twice; the quiz bank complete, no id twice.
`tclsh tests/headless/issue_stamp.tcl` after the last edit of an issue file: `ok (0 problems)`.

The `skip:` lines of my suites, by arm. `--nogui`: every K, G, O, T and F row and the L rows
(a dialog, a box, a tab, a typed line and the session log need a display). Display without
the log: `T2109-L1`, `T2110-L1` to `L5`, `T2111-L1 L2`, `T2112-L1 L2`. `--logdir`: none.

Not run: the whole regression (the driver's); `test_wave_grid` (`src/wave_viewer.tcl` is not
touched); `test_action_log_libmgr` (see Gaps); a replay of a session log.

## What changed that nobody asked for

- A door's line typed in the Command window, or run by a script from a timer, while a dialog
  of another command waits in a marked window, is refused with the sentence. Before, such a
  line asked nothing and made the tab under the dialog (confirm card D-C2).
- Alt-e is refused under a key's dialog (confirm card D-C1).
- The session log: the File menu's entry refused this way leaves no line (it left a live
  `open_sub_schematic`); a typed line that was refused (the door's, `hi_descend target=...`,
  `xschem load_new_window <unreadable>`) is a `# declined:` comment (it was a live line).
- Nothing else: the sentences of `newwin_refused_first` are word for word what they were;
  rows J1 to J3 of `test_refusal_before_already_open_2075` are green unchanged.

## Neighbouring states tried

- Shift+B's dialog (a key's) and the form of Tools > `Insert text` (a menu's): rows K.
- A run's wait (`xschem wait_mark`) with a form inside it: row F1 of the 2111 suite.
- No other command; a key's own mark with nothing else under way; a script's wait with the
  window not marked: rows G1 to G3.
- No display: rows N1 and D1 to D4.
- The bench edited with its autosave file there (every K and D row deletes a device first
  and compares the file's bytes and time, the selection, the tab count, `*`).
- A sheet in a folder that cannot be searched; a new name; a readable file; a script; an
  empty untitled window: rows T2 and T4 to T7.
- The user's form at 1366x768: `## The user's form` below.

## The user's form

Their start line (`run.sh`'s line with `--norecent`, the Cadence-style rc), a copy of their
settings in a throwaway HOME, a scratch copy of the one bench folder `tb_bandgap`, a private
Xvfb under openbox, at 1366x768 and at 1920x1080 (`reh/reh.sh`, `reh/reh_d.tcl`;
`logs/reh_n1366.txt`, `logs/reh_w1920.txt`): the same at both sizes. Keys are key events on
the canvas with the pointer's place and a time; the menu entries are invoked; boxes are read
first and then answered.

1. The bench edited (V5 deleted), x1 selected, Shift+B: `Text input` is up, the keyboard in
   the dialog, no grab, the window's mark 1.
   a) Ctrl-Shift-x on the canvas: no box, no tab; the status line `Close the dialog of the
      command under way first, or let it end (Descend)`, the Command window's last line the
      whole sentence; the dialog still up.
   b) File > `Open selected schematic in new window`: the same with `(Open in new window)`.
   c) Alt-e: in this key set Alt-e is `return to the top` (`already at top level`), not the
      door; nothing opened.
   d) The dialog's `Cancel`: the mark 0, the bench as it was (`*`, x1 there, its autosave file).
2. THE CURE FOLLOWED: with the dialog closed, Ctrl-Shift-x again: `Already open` once (both
   buttons on the screen; at 1366x768 they stand at y 727 to 755 of 768); `Cancel` opens
   nothing; pressed once more and answered `OK`, the block opens in a new window at level 1.
3. `xschem load_new_window {<a file that is there and not readable>}` typed in the Command
   window: one `Alert` (743x186, `OK` on the screen), the sentence as the issue file quotes
   it, no tab, the bench in front with its edit; the Command window holds the typed line and
   the sentence. THE CURE FOLLOWED: the file made readable, the same line typed again: the
   tab.
4. `set open_in_new_window 1` typed, a second tab on another sheet, File > `Open` (the entry
   invoked, the file dialog's answer given by a stand-in for `load_file_dialog`): ONE box
   `Already open`, `OK`, the bench in a third tab.

Issue 2111 was not pressed in my rehearsal. The second reader pressed it in the user's form
on both trees: the form of Tools > `Insert text` waits (the window's count 2), then
Ctrl-Shift-x: before the round nothing said and nothing asked, now the sentence.


## Gaps I know of

- The replay rows (T2110-L4 and L5, T2111-L2, T2112-L2) give the part of the log that a
  refused press wrote back to the SAME xschem (`replay_action_log_run` on that slice, the
  bench put back as it stood at the press), as the suite of issue 2029 does; no whole log
  was replayed in a fresh xschem, and the press of issue 2109 (which opens its tab) has no
  replay row: its log line is the one it was (row L1).
- Not driven: something in hand at a refused press (a wire being drawn, a symbol on the
  pointer); `u` and `U` after a refusal (no step is pushed by this item, and every refusal
  row compares the sheet, the selection and the autosave file); twenty tabs together with a
  waiting dialog (the full-house test runs before the new one, as it did); a second xschem
  on the bench; a second ASE-L session window; a campaign under way with a door pressed (the
  older test of the mark answers there, unchanged); the reopen flags typed by a person
  (issue 2112's Limits); the Execute TCL dialog as the typing door.
- Issue 2111 in the user's form is the second reader's measurement, not mine (Tools >
  `Insert text`'s form up, then Ctrl-Shift-x); rows D and F1 make the count of 2 with the
  product's own marks.
- `test_action_log_libmgr` needs its own launcher's variable (`XSCHEM_AL_LOGDIR`) and says
  `FAIL: AL0 XSCHEM_AL_LOGDIR not set` under `run_suites.sh` on both trees: not run.
- 1920x1080 was the suites' screen; the rehearsal ran at 1366x768 only.

## Findings

Beside the item; none is built.

### F1 (older, MEDIUM): a refused or cancelled File > `Open selected schematic in new window` leaves a live line in the session log

`menu_action_logged` writes `open_sub_schematic` whenever the core logged nothing: after
`Cancel` at `Already open` (CURED in repair pass 1, below), at a full house, for a selection
with no block (both as they were). A replay runs
the door as a script (no box) and opens a tab the session never had. Seen:
`probe/p2.tcl`, `logs/p2.txt`, line B. This item keeps only ITS refusal out of the log.
Cure, sized: the wrapper writes a comment when the door answers 0 (three lines in
`menu_action_logged`, a row in the 2075 suite); a quarter of an hour.

### F2 (older, the handed-over point, card `B-door-not-in-log`): the door that opens leaves its parts in the log and no line that makes the tab

Measured again on the repaired code (`logs/p2.txt`, line A): `xschem unselect_all` and
`xschem descend -inst x1`, and no line for the tab. **What this item does to that line:
nothing where the door opens.** Where the door is refused because another command waits it
now leaves no line at all (before: the box, and after `Cancel` the live `open_sub_schematic`
of F1). Cure, sized in one line: the two doors hold the core's lines back
(`xschem log_action -suppress push/pop` around their body) and write their own one line
(`open_sub_schematic <inst>`; `hi_descend view=... target=... inst=...`) at their success,
with a replay row on `--logdir`: about 20 lines in `open_sub_schematic` and
`hi_descend_newwin`, half an hour with its rows.

### F3 (older, LOW): the Descend form opens over a dialog that waits

`hi_descend` stops only at a count of 2 or more; with one command waiting (Shift+B's
dialog) the key `e` opens the form over that dialog. Its `New tab` and `New window` are
refused at `OK` since this item; `Current window` reaches the engine's own busy refusal.
Seen: the count in `logs/p1_g11d.txt`. Cure: the guard asks `newwin_other_command_waits`;
not built (the card names the command's silence, not the form).

### F4 (older, LOW): while a point of a campaign runs, a door into a new tab names a dialog

The campaign's wait marks the window, so the doors say `Close the dialog of the command
under way first, or let that command end ...`; the way down in the window says item B's
sentence about the campaign (`descend_busy_say`). Both are true ("or let that command end");
one names a dialog that is not there. Not driven here; item B's Join, point 8, names it.

### F5 (older, LOW, read not measured): the log's "already written" flag is one for the session

`actionlog_cmd_logged` is reset by each wrapper and set by every line written, so a command
that waits can lose its own wrapper line when anything is logged while it waits. Measured in
repair pass 1 (below): the File menu's door refused inside the wait of Tools > `Insert text`
takes the pick's line `xschem place_text` on this code and on the code before the round
alike. Row L3 of the 2110 suite pins that a refused press takes nothing from a TYPED line
that waits.

## What the driver must decide

1. Repair pass 1, R1: the two `Cancel` roads are built with 16 lines of code, closing braces
   counted (11 the new proc `newwin_press_declined`, 3 in `already_open_beside_ask`, 2
   changed in `ask_new_file()`), against the stop rule's "about 15". Take it, or have the
   Tcl part cut back to the File menu's entry alone.
2. The cards for the user: confirm D-C1 to D-C4; open D-O1 to D-O5, with D-O4 (`refuse`
   recommended: the typed edit is dropped without a word) and D-O5 (`repair` recommended).
3. F1's rest (the full house and a selection with no block still leave a live
   `open_sub_schematic`), F3, F4, F5: cards or leave.
4. No tip-of-the-day question was written for the log's comment of R1 (nothing a designer
   sees in the window); the entry of issue 2110 was corrected for the user's keys.
5. The replay ROWS of R1 give the part of the log back to the same xschem; the replay in a
   fresh xschem is a probe run once in this pass (the second reader's, on this pass's code),
   not a row.
6. A merged tree: the `--logdir` rows of the four suites and the reader's roads R1, R2, R5
   and R6 again (item F writes what the log says of a way down).

## Decisions that are the user's

Confirm cards (a choice made to build at all; each is in its issue's Open list):

- **D-C1 (issue 2110, Open 1).** Built: Alt-e is refused like the File menu's entry. Other:
  leave Alt-e asking `Already open` under a key's dialog. Alt-e is this door with the stock
  keys only; in the user's key set it is `Return to top`. Hand steps in the user's keys, run
  as typed at 1366x768 from the user's start line (`logs/reh_n1366.txt`): select the block,
  press Shift+B (the dialog `Text input` is up), press Ctrl-Shift-x on the sheet: the
  sentence `... (Descend)` in the status line and the Command window, no box, no tab; Cancel
  the dialog, press Ctrl-Shift-x again: `Already open` once, `OK`, the block in a new window.
- **D-C2 (issue 2110, Open 2).** Built: the refusal holds for a typed line and a script too.
  Other: only a door a hand presses.
- **D-C3 (issue 2112, Open 1).** Built: only a line a person typed; a script's line makes the
  tab as before. Other: refuse for a script too. The same test refuses a typed `xschem
  load_new_window <a folder>` with `Open: this is a folder, not a sheet: ...` and no tab
  (before the round: a tab with an empty sheet under the folder's name; row T2112-T8).
- **D-C4 (issues 2109 Open 2 and 2110 Open 3; repair pass 1).** Built: a door given up at
  `Already open` (File > `Open`; File > `Open selected schematic in new window`, also typed)
  is a comment in the session log (`# declined: xschem load`, `# declined:
  open_sub_schematic`). Other: as before the round, the live line.

Open cards (not built):

- **D-O1 (issue 2111, Open 1).** `target=current` and the bare command stay silent at a busy
  window. Other: a sentence there too.
- **D-O2 (issue 2112, Open 2).** The file chooser's and the Library Manager's door run the
  command for a picked name and are not typed lines: as they were. Other: the same test.
- **D-O3 (F4).** One sentence for a door into a new tab while a campaign's point runs.
- **D-O4 (issue 2110, Open 4; the second reader's F1).** What the user sees, measured in the
  user's form at 1366x768 on this code and on the code before the round (`rp1/q_after.txt`,
  `q_before.txt`, the control `q_ctl_after.txt`): `q` on the selected block, one letter typed
  in the form's name field, Ctrl-Shift-x on the sheet, `OK` at `Already open`: the block's
  tab comes in front and the property form stays up; the form's `OK` then closes it, the
  typed edit is on neither sheet, `*` stays off on both, nothing is said. Without the door
  the same `OK` renames the block (`*` on). Options: `refuse` (the door says its sentence
  while the property form is up) or `leave`. Recommendation: `refuse`, because the edit is
  dropped without a word. Hand steps: select the block, press `q`, type a letter in the
  name field, click the block on the sheet (the probe gave the sheet the keyboard without a
  click), press Ctrl-Shift-x, `OK`, then the form's `OK`. The two runs with the door were
  made before this pass's code was in the copy, the control after it; the pass changes
  nothing on that road but the note at `Cancel`.
- **D-O5 (issue 2109, Open 1).** A File > `Open` given up at the Load form leaves the live
  line `xschem load` in the session log, and a replay waits at the Load form (the second
  reader's road R9e). Not covered by the lines of this pass (the form's answer is tested in
  another place of `ask_new_file()`). `repair`: one more line there and a row, about a
  quarter of an hour; the refusal of a picked file that cannot be read is its neighbour.
  `leave`: as it is. Recommendation: `repair`.

## Cards

- `B-door-not-in-log`: see F2 (what this item does to the line, and the cure's size).
- Defect cards: F1 (MEDIUM; its `Cancel` road cured in repair pass 1), F3, F4, F5 (LOW).
- Confirm: D-C1, D-C2, D-C3, D-C4. Open: D-O1, D-O2, D-O3, D-O4, D-O5.

## Join

Nothing of items A, B, C or E was changed in what it does. Where this item's lines sit in a
proc or function they also changed:

- `ask_new_file()` (`src/actions.c`; A's `door_stop_begin()`/`door_stop_log()`, E's
  `door_before_box()`): this item adds a local, one `else asked_ok = 1;` after the
  `already_open_box(f)` line, and three lines around `tcl_call("xschem load_new_window", ...)`
  in the new-window arm. None of A's or E's lines is touched; a three-way merge is clean
  unless part 2 of A edits those same lines.
- `handle_key_press()` (`src/callback.c`), `case 'e'`: B's `descend_busy_say("Descend")` is
  in the plain-`e` branch; this item's lines are in the Alt-e branch below it.
- `xschem_cmds_l()` (`src/scheduler.c`): the `load_new_window` arm. Item F
  (`/home/analog/g11f`, uncommitted) has its `-reset` branch of the log arm in the same
  function and `hand_start_event()` in `callback()`: by the second reader's reading no line
  is shared.
- `menu_invoke_logged` (`src/action_registry.tcl`), the wrapper of every menu pick: not
  changed. It is the wrapper the measurement of ruling R3 meets: a line written, or `xschem
  log_action -nothing` called, inside a pick's wait takes that pick's own line (one flag for
  the session, F5). `already_open_beside_ask` (issue 1961): its Cancel calls
  `newwin_press_declined`; `ask_new_file()`: two more changed lines (the two Cancels at
  `Already open`), none of A's or E's.
- The trunk (`/home/analog/g11z`, `f0ea49d4f` by the driver's word) holds A part 2 and G part
  2 since this copy was made: not read by me. The second reader's note stands: a merged tree
  needs the roads R1, R2, R5 and R6 of its report read again with `--logdir`, and this
  pass's rows T2109-L2, L3 and T2110-L6 to L8 with them.
- `src/xschem.tcl`: the new procs stand between B's `descend_busy_say` and the comment block
  of `newwin_refused_first`. B's procs are not changed.
- Not changed: `carry_check()`, `write_backup()`, `go_back()`, `quit_xschem`,
  `quit_ask_all`, `close_schematic_entry`, `main_window_close`, `hierarchy_ask`,
  `menu_action_logged`, `alt2::other_mark`.
- Rows of other items: none changed. Row O8a of `test_already_open_question_1954` (issue
  1954, an older round) is turned from two boxes to one.
- B's Join, point 8 (which sentence speaks while a point of a campaign runs): this item's
  rows that pin silence or the dialog sentence set no campaign; F4 and card D-O3.
- The lists: two lines in `hcases`, four in `dcases`, before
  `"headless/test_no_untitled_litter"]`; four quiz entries before the section `This quiz`
  (topics `Already open`, `Busy windows` twice, `Typed commands`). By the driver's word the
  trunk's bank holds 3 in `Busy windows` and takes these two; full there are `The box Ask
  Save`, `Two tabs on one bench`, `Quit and the close button`, `Windows and tabs`, `CIW and
  action log` and the three `Waveform viewer` topics: none is one of mine.
  `check_lists.tcl` on this copy: see the runs.
- A quiz proof a join must keep: `{if(!already_open_answered(f) && !already_open_box(f)) continue;}`
  in `src/scheduler.c`, `{if(kw_had) Tcl_UnsetVar(interp, "key_mark_win"}` in
  `src/callback.c`, `{typed_load_asks() && load_refused_there(f))}` in `src/scheduler.c`.

## COMMON point 76: what was searched

`/usr/bin/grep -rln` under `doc/claude/issues` for `Already open`, `open_in_new_window`,
`load_new_window`, `Open selected schematic in new window`, `hi_descend`, crossed with the
marks `THE RULING IS STILL THE USER'S` and `leave .. for me`: four files carry both (0807,
0812, 0829, 0891), each about a results file or a crafted file name, none about these doors.
`bash tests/headless/owed.sh show` (read only; it is a bash script and fails under `sh`):
the open `rule` entries that name these doors are 1773 (a refused new-window descend leaves
no window: six choices of its builder), 1961 (the box `Already open` at the doors beside a
bench), 1981 (Alt-2 in a block), and, read again in repair pass 1 after the second reader
named them, 2000, 2030, 2037, 2075 and 2078 (Open 1 of 2030 and Open 2 of 2078 are the
cards 2112 and 2110, answered on the page). None holds the
four questions of this item, which the user answered on the page on 9 December; none of the
four cards is marked DELEGATED. Nothing was built that those entries keep open: the box of
1961 is asked as it was wherever the door is not refused.

## About my own runs

- One process tree at a time, each start behind `ok_to_run.sh` and under its own `timeout`,
  serial `make`. The guard waited about sixteen minutes in all (ten waits of about 60 s, one
  of 120 s and one of 240 s; its line says `GO, HOLD or load` and does not say which).
  Light reads ran beside a batch: `owed.sh show`,
  `tclsh tests/headless/issue_stamp.tcl`, `check_lists.tcl`.
- Three rehearsal runs stood until their own `timeout 150` (exit 124), each a fault of my
  probe, none of the product: twice a loop of the probe walked the children of the dialog it
  had just closed (a background error box then waited), once its clean-up closed a window
  whose bench above carried the first tab's edit and met the close's question. Nothing was
  signalled; the fourth and fifth runs are the ones quoted.
- Nothing was written outside `/home/analog/g11d` and `/home/analog/gbs15/R11/D/`
  (`git -C /home/analog/g11o status --short` is empty). The rehearsal's HOME copy and its
  scratch bench were removed by `reh.sh` after each run.
- The suites were run on the code before the round with this copy's launcher and
  `XSCHEM=/home/analog/g11o/src/xschem` (that binary reads its own tree's Tcl; nothing is
  written there).

## Files changed (`git status --short`)

21 lines:

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2030-a-typed-load-of-a-file-that-is-there-and-cannot-be-read-is-refused.md
 M doc/claude/issues/2078-the-busy-mark-of-a-key-is-taken-off-the-window-that-got-it.md
 M src/actions.c
 M src/callback.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_already_open_question_1954.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2109-file-open-into-a-new-tab-asks-already-open-once.md
?? doc/claude/issues/2110-a-door-into-a-new-tab-refuses-while-another-command-waits.md
?? doc/claude/issues/2111-the-descend-commands-new-tab-target-says-why-when-the-window-is-busy.md
?? doc/claude/issues/2112-a-typed-load-new-window-of-a-file-that-cannot-be-read-makes-no-tab.md
?? doc/claude/left_1915_batch/receipts/R11-D-fix.md
?? tests/headless/new_tab_doors_fixture_2109.tcl
?? tests/headless/test_descend_command_says_why_when_busy_2111.tcl
?? tests/headless/test_door_refuses_while_another_command_waits_2110.tcl
?? tests/headless/test_open_asks_already_open_once_2109.tcl
?? tests/headless/test_typed_load_new_window_unreadable_2112.tcl
```

`tests/headless/new_tab_doors_fixture_2109.tcl` is the helper the four suites share (not a
suite of its own). `doc/claude/TEST_LESSONS.md`: three lessons in section 3 (a key generated
while a dialog holds the keyboard; `info frame` across the event loop, in words, with no
path outside the tree; a line logged inside a wait hides the waiting command's own line).
