# R10-B — typed commands that take the window ask or refuse as the menu does; a clear empties the undo list (issues 2029, 2030, 2031)

Item B of the tenth round. Copy `/home/analog/g10b` (a linked worktree, HEAD detached at
`70c93099c`), nothing committed. Probes, logs and the rehearsal are in
`/home/analog/gbs15/R10/B/` (`logs/`, `reh/`, `probe/`). All three issue numbers are used.

**Procs and C functions changed or added (full names)**

| where | name | what |
|---|---|---|
| `src/actions.c` | `clear_schematic()` | changed: calls `backup_keep_above()` before `drop_owned_backup()` when no answer about the sheets above is held; ends a clear that happened with `last_sheet_given_up()` |
| `src/actions.c` | `discard_backup_noted()` | NEW: does a door's note of the user's answer stand for this window |
| `src/actions.c` | `load_refused_there()` | NEW: 1, with the sentence said, for a file that is there and cannot be read |
| `src/save.c` | `backup_keep_above()` | NEW: gives up this window's claim on an autosave file of a sheet above |
| `src/scheduler.c` | `xschem_cmds_l()`, the `load` branch | changed: a typed load asks `load_refused_there()` before any question; the `above` test waits on `go_on`; the `-gui` arm says `load_refused_say load <f>` where it built `Unable to open file: <f>` |
| `src/scheduler.c` | `xschem_cmds_r()`, the `reload` branch | changed: a typed reload over unsaved edits asks `typed_reload_ask`; after Yes `discard_backup_note()` before and `discard_backup_done()` after the load |
| `src/xschem.h` | prototypes | `load_refused_there()`, `discard_backup_noted()`, `backup_keep_above()` |
| `src/xschem.tcl` | `clear_asks_above` | changed: a typed line (`typed_load_by_hand`) is a door a hand uses |
| `src/xschem.tcl` | `typed_reload_ask` | NEW: the box of the typed reload |
| `src/xschem.tcl` | `load_refused_words` | changed: a third door word, `load` |
| `src/xschem.tcl` | comment over `reload_discard_backup` | one sentence (the proc is untouched) |
| `src/startup_quiz_bank.tcl` | `clear-inside-a-block-asks-about-the-bench` | corrected (its `why` and proof); three questions added (below) |
| REPAIR PASS, `src/xschem.tcl` | `alert_` | changed: where it asks with Yes and No the answer starts from No (the corner and Escape leave it there) and Return presses the button that holds the keyboard |
| REPAIR PASS, `src/xschem.tcl` | `typed_line_declined` | NEW: notes a typed line that stopped at a `No` or a `Cancel` |
| REPAIR PASS, `src/xschem.tcl` | `typed_reload_ask` | changed: an answer that is not Yes calls `typed_line_declined` |
| REPAIR PASS, `src/xschem.tcl` | `load_refused_words` | changed, door `load`: a folder's own sentence; a path that cannot be searched reads `the file cannot be read`; the cure line names the folders of the path |
| REPAIR PASS, `src/ciw.tcl` | `ciw_exec`, `ciw_log_outcome` | changed: the note is taken down before each line; a declined line is logged as `# declined: <line>` |
| REPAIR PASS, `src/actions.c` | `typed_line_declined()` | NEW: the same note from C |
| REPAIR PASS, `src/actions.c` | `clear_schematic()` | changed: a typed clear that stops at Cancel calls `typed_line_declined()` (two places) |
| REPAIR PASS, `src/actions.c` | `load_refused_there()` | changed: `stat()` failing with `EACCES` is refused; `#include <errno.h>` at the file's head |
| REPAIR PASS, `src/scheduler.c` | `xschem_cmds_l()`, the `load` branch | changed: a typed load that stops at Cancel calls `typed_line_declined()` (a local `refused` keeps the refusal out of it) |
| REPAIR PASS, `src/xschem.h` | prototype | `typed_line_declined()` |
| REPAIR PASS, `src/startup_quiz_bank.tcl` | `reload-question-closed-is-no` | NEW question |
| LAST PASS, `src/xschem.tcl` | `alert_` | changed again: a Yes/No question keeps its answer in a slot of the call's own (`::alert_yesno_answer(<n>)`), made after `toplevel .alert` succeeded, starting from No; every way out writes it; `tctx::rcode` is no longer its answer |
| LAST PASS, `src/xschem.tcl` | `reload_asked_about` | NEW: the window in front and its sheet |
| LAST PASS, `src/xschem.tcl` | `add_toolbuttons`, the body of the toolbar's Reload | changed: reloads only when the question's sheet is still in front |
| LAST PASS, `src/action_registry.tcl` | `action_reload` | changed: the same |
| LAST PASS, `src/actions.c` | `open_carries_above()` | changed: a walk that stops under a typed line calls `typed_line_declined()` |
| LAST PASS, `src/scheduler.c` | `xschem_cmds_l()`, the `load` branch | changed: every typed load that did not run is noted, the refused one included (the local `refused` is gone) |
| LAST PASS, `src/startup_quiz_bank.tcl` | `reload-question-closed-is-no` | its proof reads the lines that make the answer |

`xschem_cmds_c()` (the `clear` branch) is NOT changed. `typed_load_by_hand`, `typed_load_asks()`,
`load_refused_say`, `open_asks_above`, `last_sheet_given_up()`, `delete_undo()`,
`mem_delete_undo()`, `undo_park_*`, `ask_save` are called and not changed. This file's first
sections describe the first cut; where the repair pass changed a thing it is said in place
and in `## Repair pass`.

## What is built

### Today, measured first on the unrepaired build

The Before build is `/home/analog/gopw` (same commit, built; its binary and Tcl run with
`XSCHEM=/home/analog/gopw/src/xschem tests/headless/run_suites.sh ...`). All three cards'
"Today" texts hold as written:

- typed `xschem reload` over an edited bench: nothing asked, the edit gone, the autosave file
  left (rows R1, R3, R4 red);
- typed `xschem clear schematic` inside a block: nothing asked, an empty untitled sheet, the
  bench's autosave file removed (C1 to C4 red); `xschem clear force` and a script's `xschem
  clear schematic` the same (K1, K4 red); two levels down the file of the sheet next above
  was removed and the bench's stayed (K6: `files=tb2~.sch`);
- typed `xschem load -inplace <file>` of a file that is there and unreadable: `save file?`,
  then an empty sheet under the file's name, no alert (L1 red: `{save alerts=0 {0 other.sch}
  ...}`); `xschem load -gui`: `Unable to open file: <path>` (G1, G2 red);
- `xschem clear schematic`, `clear symbol`, `clear force`, the menu entry and Ctrl-n: `u`
  changed the sheet three times afterwards (the bench came back), the step files stayed
  (U1, U1b, U2, U3, U4, U4b red; G1: five presses of `u` after two wires).

### Issue 2029 (card `typed-xschem-reload-and-typed-xschem-clear-still-ask-nothing`, `ask`)

- `xschem reload` typed by hand over a sheet with unsaved edits: the box `Reload`, `Are you
  sure you want to reload?`, `Yes` / `No` (`No` has the keyboard). Yes reloads and the
  autosave file goes by issue 1980's rule; No and the corner reload nothing. The file is
  tested before the question (a sheet with no readable file is refused, nothing asked) and
  again after Yes.
- `xschem clear schematic` / `clear symbol` typed inside a block: the questions of File >
  `Clear Schematic` about every edited sheet above, then `save file?`.
- `xschem clear force` and a script's `xschem clear schematic` inside a block: the autosave
  file of every edited sheet above stays; the window is an empty untitled sheet at level 0;
  the next open of the bench offers the edits and Yes gives them (row K3, rehearsal step 2d).

### Issue 2030 (card `typed-load-of-a-file-that-is-there-and-cannot-be-read-gives-an-empty-sheet`, `there`)

- A typed load (`-inplace` in the Command window, plain in Execute TCL, a helper typed by
  name) of a file that is there and cannot be read, a folder included: refused before any
  question, with `Open: the file cannot be read: ...`; everything as it was.
- A new name, a link that leads nowhere: a new cell, as before.
- `xschem load -gui` of a name that cannot be opened (a recent-file entry, a plain load typed
  in the Command window): the sentence in the place of `Unable to open file`.
- What each of the brief's four does: **a folder** is refused; **a link that leads nowhere**
  starts a cell; **`xschem load` without `-inplace`** typed in the Command window runs as
  `load -gui` and says the sentence, typed in Execute TCL it is the plain load and is
  refused; **`load_new_window <file>`** makes a tab with an empty sheet under the name as
  before (row G4), except typed in an empty untitled window, where it loads through the plain
  load and is refused (row G5).

### Issue 2031 (card `clear-schematic-keeps-the-undo-list-and-u-brings-the-cleared-sheet-back`, `empty`)

- `clear_schematic()` ends a clear that happened with `last_sheet_given_up()`, the call the
  close of the last tab makes: both undo kinds, the step files and their folder removed, the
  lists put aside for the sheets above (issue 2008) dropped by the engine's own delete
  (`undo_park_drop_all()`). The two close arms of `xschem exit` still make their own call
  after it; the second call finds nothing.
- A clear inside a block: the lists of the levels above are emptied and their folders
  removed (row U5: no step file, no folder).

### Rows, and how each was seen red

Logs of the Before build: `/home/analog/gbs15/R10/B/logs/before_*.log`.

| suite | red on the Before build | green there (guards, or rows that stand on a red one) |
|---|---|---|
| `test_typed_reload_and_clear_ask_2029` | display arm: K1 K2 K3 K4 K6 R1 R3 R4 R5 R10 R11 R12 R13 C1 to C8 X1 to X4; no-display arm: K1 K2 K4 (K6 aborted its group there in the first cut, reading a file that was not there; the row now tests for it) | K0 K5 K7 K8 K9 R0 R2 R6 R7 R8 R9 C9 Z1 |
| `test_typed_load_unreadable_refused_2030` | display arm: L1 to L8, G1 G2 G5, X1 X2 (G5 was added after the build and seen red in a Before run of its own, `logs/before_2030_gui_g5.log`) | L9 to L13, G3 G4, Z1 |
| `test_clear_empties_undo_2031` | both arms, both engines: U1 G1 U2 U3; U1b and U5 on disk; display arm: U4 U4b | U5 (memory: `u` did nothing there before, the folder is the disk engine's), G2 G3, Z1, H1 |

The first Before run of the 2030 suite on the display arm ended in `TIMEOUT`: the product's
own `save file?` came where row X1 presses `OK`, and nothing answered it. The suites' poll
now gives a box it did not expect up by its corner after three seconds and notes
`<title>:unexpected`, so a wrong box is a named red.

### What ran, with the verdict lines

Everything through `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh`, one
at a time at `nice -n 15 ionice -c 3`; the load was read before each and never stood above 14
(no minute waited).

- My three suites, repaired build: no-display arm `ALL PASS (11 checks)`, `ALL PASS (3
  checks)`, `ALL PASS`; display arm `ALL PASS (38 checks)`, `ALL PASS (21 checks)`, `ALL
  PASS`; with `--logdir` the same three verdicts; the 2029 and 2030 suites at
  `AUDIT_SCREEN=1366x768x24` under openbox: `ALL PASS (38 checks)`, `ALL PASS (21 checks)`
  (their X rows read that every box and its buttons are inside the screen).
- Family, both arms, all PASS (`logs/family_nogui.txt`, `logs/family_gui.txt`):
  `test_doors_ask_before_sheet_goes_1994`, `test_unreadable_file_is_not_loaded_1995`,
  `test_in_hand_given_up_when_sheet_replaced_1996`, `test_last_tab_close_empties_undo_2002`,
  `test_undo_kept_across_a_look_2008`, `test_file_doors_ask_1959`,
  `test_discard_removes_autosave_1980`, `test_ciw_interactive_load`, `test_reopen_recent`
  (not registered, run by hand), `test_undo_snapshot_checked_1973`, and beside them
  `test_pin_marker_1724` (it reads the text of `clear_schematic()`), `test_scripted_shape_undo`,
  `test_untitled_autosave_1486`, `test_level_file_of_another_session_1999`,
  `test_undo_selection`, `test_untitled_reuse`; `test_perform_action_undo` and
  `test_perform_action_redo` skip themselves without Tk and pass on the display arm;
  `test_drag_abort_backup_1716` and `test_paste_modify_flag_0244` on the no-display arm.
- Fences (`logs/fences.txt`), all PASS: on the no-display arm `test_issue_stamp` (102
  checks), `test_home_isolation` (123), `test_startup_quiz` (504), `test_ase_saved_results_1705`
  (79), `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31),
  `test_fluid_capture_1817`, `test_no_untitled_litter` (21), `test_selflog_grep_guard` (391);
  on the display arm `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz`
  (589), `test_no_untitled_litter` (21). `tclsh /home/analog/gbs15/R10/check_lists.tcl`: both
  lists end at `test_no_untitled_litter`, no entry twice, the quiz bank complete.
- Neighbours on the display arm (suites that go down a level, clear and look at autosave
  files, and four that the scan named; `logs/neighbours.txt`), all PASS:
  `test_alt2_new_tab_and_menu_keys_1981` (41 checks), `test_autosave_write_checked_1952` (36),
  `test_close_button_quits_1997` (15), `test_close_other_window_1720` (137),
  `test_descend_refused_without_autosave_1951` (53), `test_other_writes_say_it_1975` (18),
  `test_quit_asks_again_1998` (34), `test_quit_asks_first_1978` (38),
  `test_ase_sod_saved_marks_1901`, `test_drag_abort_backup_1716` (112),
  `test_paste_modify_flag_0244` (445), `test_wire_split`, `test_placement_preview_doors` (212).
  `test_shape_draw_gate` is registered for the no-display arm alone and passes there (421
  checks); started on the display arm it ends in `TIMEOUT` after 200 s on this build AND on
  the Before build (`logs/before_shape_draw_gate_gui.log`): not this change, and not an arm
  the regression runs it on.
- After the last edit of a paper: `test_issue_stamp` once more on the no-display arm, PASS
  (102 checks).
- NOT run: the whole regression (the driver's), eight copies at once (point 57 forbids it),
  a run on `:0`.

### In the user's form

`/home/analog/gbs15/R10/B/reh/` (`start.sh`: the user's start line on a scratch copy of the
workarea inside a throwaway HOME with a copy of the user's settings; `reh.tcl`; logs
`reh/logs/r1366.txt`, `reh/logs/r1920.txt`), at 1366x768 and 1920x1080 under openbox, the
Tip of the day and the Library Manager up as they come:

- V4 deleted with a click and the Delete key; `xschem reload` typed in the Command window
  with Return: the box `Reload` is the top of the stack, `No` has the keyboard, both buttons
  in view (`304x102+553+519` on 1366x768). No: all as it was, and the key `u` then brings V4
  back. The corner: nothing reloaded. Yes: the bench as saved, the autosave file gone. No
  edit: no box.
- Down into `x1` (it opens read-only in the user's settings), `xschem clear schematic` typed:
  `Ask Save` with `Schematic "tb_bandgap.sch" has unsaved changes. Save changes before the
  window is cleared?`; Cancel: still in the block, `tb_bandgap~.sch` there. `xschem clear
  force` typed: `untitled.sch`, level 0, `tb_bandgap~.sch` still there; `u` and Shift-u do
  nothing; the bench typed open again: `Recover unsaved changes?`, Yes: the bench without V4,
  marked `*`.
- File > `Clear Schematic` from the menu, No: `untitled.sch`; the keys `u` and Shift-u change
  nothing.
- A copy of the bench made unreadable; `xschem load -inplace <it>` typed: the alert with the
  sentence, in view (`576x169+470+521` on 1366x768), OK; the bench, its edit and its autosave
  file as they were. A plain `xschem load <it>` typed: the same alert, no tab. `xschem load
  -inplace <a new name>` typed, No at `save file?`: the new cell.

The cures the sentences name: `make the file readable (its permissions), then open it again`
was followed in the suite (row G3 opens the same file after its permissions are given back);
`File > Clear Schematic, then File > Save as` is issue 1995's and was not followed again.

### Rows of other suites that moved

| row | old claim | new claim | why |
|---|---|---|---|
| C16 of `test_doors_ask_before_sheet_goes_1994` | a typed `xschem clear schematic` inside the block asks nothing either | it is asked about the bench above; Cancel clears nothing | issue 2029 |
| O10b of `test_unreadable_file_is_not_loaded_1995` | a typed load of a file that is there and cannot be read gives the empty sheet under its name, no alert | refused with the sentence, the bench stays | issue 2030 |

`test_scripted_shape_undo`: one comment said the undo ring persists across `xschem clear
force`; it says "until issue 2031" now; its rows are as they were and pass.
A scan of the registered suites for an undo or redo within 25 lines after an `xschem clear`
with no load between (`probe/scan_clear_undo.tcl`, 12 places in 6 suites): each undoes steps
made after the clear. No suite of the family went red; whether a suite elsewhere leans on the
list across a clear is what the whole regression answers.

### States beside the item that were tried

Two levels down (K5, K6); the block edited too (K7, K8, C5, R11 to R13); a session started
with `--pipe` (R7, C7, L12); no display (the no-display arm: nothing is asked, R1n, L14n);
both undo kinds and the autosave off (the 2031 suite); a read-only block (the rehearsal); the
Tip of the day and the Library Manager up (the rehearsal); the file gone before the question
and while the box is up (R9, R10); a window that holds a sheet and an empty untitled one
(G3, G4, G5). Not tried: a second ASE-L session window, a run or a campaign under way, twenty
tabs, a full disk, something in hand at the typed line (the doors' own handling of that is
issue 1996's and its suite passes).

## Join with A and C

The second reader's section "For the join with A and C" (`/home/analog/gbs15/driver/verify10_B.md`),
taken as it stands:

- **A, a thing in hand.** One probe on g10a's binary (`pv_g10a.log`) and the same on g10b and
  Before. A move under way at a typed `xschem clear schematic` at the top: Yes writes the bench
  with R1 at its saved place and gives the move up, Cancel leaves the move in hand: the SAME on
  g10a and g10b (`J.clearYes`, `J.clearCancel`). A move under way inside the block at the clear
  that walks up (`J2.*`): the bench is saved right and the block's file is untouched at the menu
  door on Before, g10a and g10b and at B's typed door. At the typed reload B asks while the move
  is in hand: No leaves it in hand, Yes gives it up through `give_up_in_hand()`. A merged tree
  should do exactly this; nothing of A's is needed in the `reload` branch, and B's order
  (`discard_backup_note()` before `give_up_in_hand()`) stays.
- **C, the `reload` branch.** B returns early on No; C's `was_readonly` must be read before the
  load and applied after it on B's Yes path as well (today a typed reload answered Yes drops the
  read-only mark: `RO.reload.Yes ro=0`). The text `strcmp(tcleval("typed_reload_ask"), "yes")`
  and `if(above != 1) backup_keep_above();` are read by quiz proofs: keep them word for word.
- **`clear_schematic()` stays `void`** in g10b; `test_pin_marker_1724` passes on the no-display
  arm (81 checks).
- A, C and B each add a function after `discard_backup_after_load()`: a textual join only.
- If F1 is cured in `alert_`, nothing of B moves. (It was cured there, in the repair pass.)

What the repair pass and the last pass add for a joiner (the table below says each place):
`src/ciw.tcl` (`ciw_exec`, `ciw_log_outcome`) and `src/action_registry.tcl` (`action_reload`)
are touched by B alone as far as A's commit and C's copy show; in `clear_schematic()` B's two
`typed_line_declined()` lines sit at the two Cancel returns, before C's or A's lines are
reached; B's typed reload flows into the one load both paths share, so C's `was_readonly`
read before that load and `reload_keeps_readonly()` after it cover B's Yes path with no
further line; `alert_` is B's (item C owns `ask_save`, which B does not touch).

The box `save file?` and the question about the bench, when a TYPED line raises them, do not
hold the keyboard (it stays in the Command window's entry) and Escape does not close them:
the reader's F7, older, item C's ground (`ask_save`). Rows `C.*`, `CT.*`, `E.clear.Cancel` of
`/home/analog/gbs15/R10/Bv/pv.tcl`; this item's as-typed logs show the same (`keyboard on
.ciw.c.e` under `Ask Save` in `reh/logs/card_L1.txt`). Not touched here.

The places, file by file:

| file, function | A (`8fe0da022` in `/home/analog/g10a`) | C (`/home/analog/g10c`, not committed when read) | B (this item) | a joiner keeps |
|---|---|---|---|---|
| `src/actions.c`, right after `discard_backup_after_load()` | adds `save_schematic_asked()` | adds the comment and functions of issue 2032 (`sheet_never_saved()`, `never_saved_form()`) | adds `discard_backup_noted()` | all three; the order is free |
| `src/actions.c`, `save()` | the unasked arm calls `save_schematic_asked()` | the `Yes` arm opens the Save as form for a sheet never saved | not touched; `clear_schematic()` calls `save(1, 0)` as before | A's and C's lines; a typed clear then gets C's form at its `Yes`, as the menu entry does |
| `src/actions.c`, the file's head | not touched | not touched | `#include <errno.h>` after `#include "xschem.h"` (repair pass) | B's line |
| `src/actions.c`, after `typed_load_asks()` | not touched | not touched | `typed_line_declined()` NEW (repair pass) | B's function |
| `src/actions.c`, `open_carries_above()` | not touched | not touched | `if(!ok && typed_load_asks()) typed_line_declined();` before its `return ok;` (last pass) | B's line |
| `src/actions.c`, `clear_schematic()` | not touched | not touched | `backup_keep_above()` before `drop_owned_backup()`; `last_sheet_given_up()` at the end of the cleared arm; `typed_line_declined()` at its two Cancel returns (repair pass) | B's lines; the function stays `void` (row T6 of `test_pin_marker_1724` reads its text from `void clear_schematic(`), and the line `if(above == 1 && !open_carries_above()) return;` stays word for word (a quiz proof reads it) |
| `src/scheduler.c`, `xschem_cmds_r()`, the `reload` branch | not touched | `int was_readonly;`, its assignment before the load, `reload_keeps_readonly(was_readonly);` after `discard_backup_loaded(...)` | `int typed_yes = 0;`, the typed question after the refusal, `discard_backup_note()` before `give_up_in_hand()`, `if(typed_yes) discard_backup_done();` after `discard_backup_loaded(...)` | both declarations; after the load `discard_backup_loaded(...)`, then B's `discard_backup_done()` and C's `reload_keeps_readonly()` in either order |
| `src/scheduler.c`, `xschem_cmds_l()`, the `load` branch | not touched | not touched | four places: the refusal block before the questions; `go_on &&` in the test before `open_asks_above()`; `if(typed && !go_on) typed_line_declined();` after the `save file?` line (repair pass, last pass); the `-gui` arm's `load_refused_say` | B's |
| `src/scheduler.c`, elsewhere | `give_up_under_way` near `undo_gives_up_gesture()` | `save asked` in `xschem_cmds_s()` | nothing | theirs |
| `src/xschem.tcl` | `check_and_save` | `ask_save`, `ask_save_optional`, `hierarchy_ask`, `hierarchy_carry_saves`, `hierarchy_carry_drops`, a proc after `save_write_failed_alert` | `clear_asks_above`, `typed_reload_ask` and `typed_line_declined` (new, right after it), `load_refused_words`, `alert_` (repair pass, last pass), `reload_asked_about` (new, over `reload_discard_backup`, with its comment), the body of the toolbar's Reload in `add_toolbuttons` (last pass) | no proc is shared; B calls `open_asks_above clear` and `ask_save` as they are |
| `src/action_registry.tcl` | (not in its commit's list) | (not in its copy's list) | `action_reload`: two lines (last pass) | B's; the text `Are you sure you want to reload?` stays in the proc (two quiz proofs read it) |
| `src/ciw.tcl` | (not in its commit's list) | (not in its copy's list) | `ciw_exec` (one line), `ciw_log_outcome` (the declined line as a comment) (repair pass) | B's |
| `src/xschem.h` | five prototypes after `leave_placement_for()` | near `saveas()` and the file's head | `typed_line_declined()` after `typed_load_asks()`; `load_refused_there()` and `discard_backup_noted()` after `load_refused_unreadable()`; `backup_keep_above()` after `drop_owned_backup()` | all |
| `src/startup_quiz_bank.tcl` | questions of its own | one line | `clear-inside-a-block-asks-about-the-bench` corrected; `typed-load-of-unreadable-file-is-refused`, `typed-reload-is-asked` and `reload-question-closed-is-no` (repair pass; its proof rewritten in the last pass) after issue 1995's question; `clear-schematic-undo-empty` after issue 2002's | all; then `check_lists.tcl` (the bank complete, no id twice) and the topic cap |
| `tests/run_regression.tcl` | two lines | (none seen) | three lines after `test_in_hand_given_up_when_sheet_replaced_1996` in both lists | all; `test_no_untitled_litter` last |

With T and J (the close): the two close arms of `xschem exit` keep `clear_schematic(0, 0);
last_sheet_given_up(); /* issue 2002 */` (issue 2002's quiz proof reads that order). With H:
B calls `delete_undo()` / `mem_delete_undo()` through `last_sheet_given_up()` and changes
nothing of `undo_park_*`.

## Quiz

`typed-reload-is-asked` (true; topic `Typed commands`, new), `typed-load-of-unreadable-file-is-refused`
(false; topic `Opening a sheet`, now at its cap of six), `clear-schematic-undo-empty` (false;
topic `New sheet`, new). `clear-inside-a-block-asks-about-the-bench` said that a clear typed
as a command does not ask; corrected, and its proof reads the new lines.

## Decisions that are the user's

1. **A typed reload is asked only over unsaved edits.** File > `Reload` asks always. The
   alternative: ask always.
2. **The typed reload's box is Tk's message box titled `Reload`, `No` first in the keyboard,
   and its corner answers No.** The alternative was the menu's own alert, `Yes` first (its
   corner answered Yes in the first cut: finding F1, cured in the repair pass).
3. **The sentence at the typed doors and at `xschem load -gui` is File > Open's head and
   middle with a last line of its own**: `To open it: make the file and the folders of its
   path readable (their permissions), then open it again.` for a file that is there (the
   words of the repair pass), `To make a new cell: File >
   Clear Schematic, then File > Save as.` for a name that is not. File > Open's line about the
   folder the file dialog shows is not true where no dialog is in play. The alternative: the
   sentence word for word.
4. **Every door that runs `xschem load -gui` says the sentence**, also for a name that is not
   there (the card names the recent-file entry). The Command window now gets the line too
   (`load_refused_say` writes it there); before, only the alert came.
5. **The typed load is refused before `save file?`**, so nothing is asked for a load that
   cannot happen. File > `Open` asks first, because its name comes later.
6. **Every clear empties the undo list, `xschem clear force` in a script included**, and
   every clear that asked nothing about the sheets above leaves their autosave files, a
   script's `xschem clear schematic` included.

## Gaps I know of

- The whole regression was not run; rows of suites outside the family that lean on the undo
  list across `xschem clear force`, or on an autosave file removed by a clear inside a
  block, would show there.
- Not driven by a row: a typed `xschem load -window`; Open most recent, Open last closed and the Library Manager's Open with a file
  that cannot be opened (they share the `-gui` arm that the recent-file entry drives); a
  `Yes` whose save fails at a typed clear (the menu's rows D14, D15 of the 1994 suite drive
  the shared code).
- No new suite was tried with eight copies at once (point 57), and nothing ran on `:0`.

## Findings

### F1 (medium, older; the reader ranks it HIGH; CURED in the repair pass, R1): File > Reload's alert closed by its corner reloads

File > `Reload` (and the toolbar's Reload) on an edited bench; the box `Alert`, `Are you sure
you want to reload?`, closed by the window manager's close button: the bench is reloaded, the
edit is gone and its autosave file is removed (rehearsal step 5a at both screen sizes:
`modified=0 ... V4=1 ... autosave files={}`). `alert_` starts from the answer 1 and its corner
and its Escape only take the box down. Not cured: the card is about the typed command, and
`alert_` with Yes and No has three more callers (`Overwrite <file>?`, two `Continue?`). The
cure would be in `alert_`: with Yes and No, the corner and Escape answer No.

### F2 (low, older): `xschem load_new_window <file>` of a file that cannot be read makes a tab with an empty sheet

Row G4. Nothing is said. It takes no window's sheet, so it was left (issue 2030, Open 1).

### F3 (low): the offer after a clear that left an autosave file speaks of another session

`Recover unsaved changes?` says the file `was left by an earlier session that ended without a
save, or by another session that has this sheet open now`; after `xschem clear force` inside a
block it was this session (issue 2029, Open 3).

### F4 (low; the reader measured it and ranks it MEDIUM; CURED in the repair pass, R4): the action log keeps a typed line whose question was answered No

`ciw_log_outcome` (ciw.tcl) writes the typed line into the action log when the engine logged
nothing itself. A typed `xschem reload` answered No, and a typed `xschem clear schematic`
answered Cancel, are therefore in the log as commands; a replay of that log, which is a
script and is not asked, would run them. The same holds since issue 1994 for a typed `xschem
load` answered Cancel. Not cured here.

## What the driver must decide

- (First cut.) F1: cure `alert_` in this round, or file it. Ruled: cured (R1).
- Decisions 1 to 6 above stand as built unless ruled otherwise; 3 and 4 change words the card
  quoted. Ruled: they stand; each has a confirm card in `## Cards`.
- The whole regression is the one open check on issue 2031.
- After the repair pass: see the end of `## Repair pass`.

## Files changed

```
 M src/action_registry.tcl
 M src/actions.c
 M src/ciw.tcl
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M doc/claude/TEST_LESSONS.md
 M src/xschem.tcl
 M tests/headless/test_doors_ask_before_sheet_goes_1994.tcl
 M tests/headless/test_scripted_shape_undo.tcl
 M tests/headless/test_unreadable_file_is_not_loaded_1995.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2029-typed-xschem-reload-and-xschem-clear-ask-as-the-menu-entries-do.md
?? doc/claude/issues/2030-a-typed-load-of-a-file-that-is-there-and-cannot-be-read-is-refused.md
?? doc/claude/issues/2031-clear-schematic-and-clear-symbol-empty-the-undo-list.md
?? doc/claude/left_1915_batch/receipts/R10-B-fix.md
?? tests/headless/test_clear_empties_undo_2031.tcl
?? tests/headless/test_typed_load_unreadable_refused_2030.tcl
?? tests/headless/test_typed_reload_and_clear_ask_2029.tcl
```

No older tree was made (the Before build was `/home/analog/gopw`, read-only); a copy of the
built `src/` that I made in my folder before point 58 was removed. No worktree to remove.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify10_B.md`: 1 HIGH older, 3 MEDIUM, 4
LOW) and the driver's rulings (`/home/analog/gbs15/R10/rulings10_B.md`, R1 to R10). The first
cut's binary is kept at `/home/analog/gbs15/R10/B/p1/xschem`; logs of this pass in
`/home/analog/gbs15/R10/B/logs/p2/`.

| ruling | what was done |
|---|---|
| R1 (the reader's F1) | BUILT, in `alert_`: where it asks with `Yes` and `No` the answer starts from No, so the corner and Escape answer No; Return presses the button that holds the keyboard (`Yes` when the box comes up, as before). `OK`-only alerts are untouched. No caller, no suite's stand-in and no quiz proof moved. All five callers get it; driven: File > `Reload` (rows M1 to M6) and the classic file dialog's `Overwrite <file>?` through its result proc `file_dialog_getresult`, called as the dialog calls it (M7, M8; the dialog's window itself was not driven). The two `... Continue?` questions and the toolbar's Reload were read, not driven: the same `alert_`. |
| R2 (F3) | BUILT: `load_refused_there()` refuses when `stat()` fails with `EACCES`; `ENOENT` and `ENOTDIR` still start a cell. One cure line for both cases: `To open it: make the file and the folders of its path readable (their permissions), then open it again.` Rows L7b (refused), L7c (the cure followed: the folder made readable, the line typed again, the sheet opens); `skip:` when the user reaches the file all the same (root). |
| R3 (F5) | BUILT (three lines of `load_refused_words`): a folder under the name reads `Open: this is a folder, not a sheet:` / the path / `Nothing was opened. The sheet in the window is as it was.` The refusal is unchanged. Row L7. Issue 2030's Open 2 is closed (its stamp says `open=1`). |
| R4 (F4) | BUILT: a typed reload answered `No`, a typed clear answered `Cancel` and a typed load answered `Cancel` are written by the Command window as `# declined: <the line>`. Rows A1 to A8 run in a session started with `--logdir`: the comment is there and no live line; `replay_action_log_run` of that part of the log leaves the edit, the mark and the autosave file (A2, A4, A6); a reload answered Yes is in the log once, as a command (A7); a line with no question is logged as before (A8). **The Execute TCL dialog**: `tclcmd_ok_button` writes no line of its own into the action log (read; the engine's own log lines are the only ones from that door), so a declined line leaves nothing there and no further line was needed; the note it sets is taken down by the next line of the Command window. |
| R5 (F2) | Papers: issue 2029 now says that File > `Open` of the sheet and a plain load typed in the Command window make the offer, and its Limits say that a typed `xschem load -inplace`, a load typed in Execute TCL and a script's load make none and that the next edit then rewrites the autosave file that was left. Not built. |
| R6 (F8) | Rows X2b (Escape) and X2c (Return) at the typed reload's box, both `No`; X2d: after those answers the key `u`, sent to the drawing window as a key event, brings the device back. Green on the first cut too (the box already behaved): rows for cover, not for a cure. |
| R7 (F6) | Papers: stays issue 2029's Open 3. No card. |
| R8 | Nothing built. Confirm card B1. |
| R9 | `## Cards` below: three look cards, six confirm cards, a line for each of the reader's six points. Run as typed at 1366x768. |
| R10 | `## Join with A and C` takes the reader's section as it stands, with what this pass adds. |

**Rows seen red first, and on what.** On the first cut's binary AND Tcl, before any change of
this pass (`logs/p2/red_2029_logdir.log`, `logs/p2/red_2030_gui.log`): M1, M3, M7 (the corner
and Escape reloaded; `Overwrite` gave the name), A1 to A6 (the live line; the replay dropped
the edit), A7 as their consequence; L7b and L7c (asked `save file?`, then the empty sheet),
L7 (the folder got the file's sentence), and L2, L4, G1, G5, X1, X2 by the cure line's new
words alone. M1, M3 and M7 are a Tcl matter (`alert_`) and A1 to A6 partly (`ciw_log_outcome`):
their red was taken before the Tcl changed, as the rulings ask. Green on the first cut: M2
(it stands on M1: the reload had put the device back), M4, M5, M6, M8, A8, X2b, X2c, X2d.

**Not built, and why.** A typed load that is REFUSED (issue 2030) is still written into the
action log as a command, and a replay, being a script, then loads the unreadable file as a
script does (an empty sheet under its name): met while building R4, outside its words (`No`
or `Cancel`). The cure is one token (drop `!refused` from the test before
`typed_line_declined()` in the `load` branch). A typed clear or load stopped by a `Yes` for a
sheet ABOVE that could not be saved is logged as a command too. Both are in issue 2029's and
2030's Limits.

**A tip-of-the-day question** for R1: `reload-question-closed-is-no` (false; topic `Questions`,
new).

**Suites of this pass**, on the pass's build, one at a time through `run_suites.sh`
(`/home/analog/gbs15/R10/B/p2suites.sh`; verdicts `logs/p2/verdicts.txt`, one log per run):
84 runs PASS, none red.

- My three: no-display arm `ALL PASS (11 checks)`, `(3 checks)`, `ALL PASS`; display arm `(49
  checks)`, `(23 checks)`, `ALL PASS`; with `--logdir` `(57 checks)` (the eight action-log
  rows run there), `(23 checks)`, `ALL PASS`; the 2029 and 2030 suites at 1366x768 `(49
  checks)`, `(23 checks)`.
- The family of the first cut, both arms (18 suites each, `test_perform_action_undo` and
  `test_perform_action_redo` on the display arm, `test_shape_draw_gate` on its no-display
  arm), the first cut's neighbours on the display arm, and the fences: `test_issue_stamp`,
  `test_home_isolation`, `test_startup_quiz` (505 checks without a display, 590 with one),
  `test_no_untitled_litter` on both arms; `test_ase_saved_results_1705`,
  `test_registered_banner_1626`, `test_ase_simchoice_1395`, `test_fluid_capture_1817` on the
  no-display arm.
- The seven suites that stand in for `alert_` and drive the menu's reload:
  `test_autosave_write_checked_1952`, `test_discard_removes_autosave_1980`,
  `test_save_reload_copy_selflog`, `test_selflog_grep_guard`,
  `test_typed_reload_and_clear_ask_2029`, `test_unreadable_file_is_not_loaded_1995`,
  `test_wave_reload_1766`: PASS on both arms. Two more that open the product's own alert
  (`test_window_opens_inside_screen_1955`, `test_input_line_inject_1352`): PASS on the display
  arm.
- The Command window's own suites, since `src/ciw.tcl` changed: `test_ciw_actionlog_output`
  PASS on both arms; `test_ciw` and `test_action_log_dispatch` are not registered and report
  nothing without an action log (`NORESULT` on both arms in the batch); run with `--logdir`
  both PASS (`logs/p2/logdir_test_ciw.log`, `logs/p2/logdir_test_action_log_dispatch.log`).
- The cards: nine starts as typed at 1366x768, no probe error, nothing left in the tree.
- NOT run: the whole regression, anything on `:0`, a side-by-side load test.

**Load.** Read before every build, suite and xschem start; waited 8 minutes in all in this
pass (sleeping 60 s at a time) for a load above 14.

**What the driver must decide after this pass.**
- The refused typed load in the action log (above, "Not built"): one token, or leave it as
  the Limits line.
- The cure line now reads `make the file and the folders of its path readable (their
  permissions)` at every door of the `load` kind, the recent-file entry included.
- The new question `reload-question-closed-is-no` opens a topic `Questions`.

## Cards

Each with the steps as the user types them: their start line, their keys (Delete, Enter, Escape, `u`, Shift-u;
Ctrl-x goes down into the selected block, Ctrl-e comes back up), menus by their labels, and a line typed in the
Command window where the card is about a typed line. The devices are the source `V4` and the block `x1` of
`tb_bandgap`. EVERY CARD WORKS ON A SCRATCH COPY, made in a second terminal: no file of the tree is edited or
saved, no card netlists or simulates, nothing is written into `~/.xschem` but the window's place.

EVERY CARD WAS RUN AS TYPED, off screen: the card's terminal lines, verbatim, by a shell in a throwaway HOME (a
copy of the user's settings), at 1366x768 under openbox with the user's key set, with nothing added to the start
line (`/home/analog/gbs15/R10/B/reh/typed.sh`, after item J's; the lines in `reh/typed/lines_b.txt` and
`lines_wa.txt`; the steps in `reh/cards.tcl`, sourced from the HOME's `~/.xschem/colors`). One start per card; logs
`reh/logs/card_L1.txt` to `card_B6.txt`. What a card says is seen is what its log holds: every box was read with
its words, its buttons, its place, whether every button is in view and whether it is in front (it was, in every
log). Each log ends with what the run left: nothing new in the tree's `sky130A`, no autosave file in the tree, no
`untitled` file at its root, no recent list. Where a card says "press the close button in the box's title bar",
a hand presses that button; the off-screen runs sent the box the request that button sends (the window manager's
close request), and pressed no button of the frame.

Steps common to the cards:

- **S0 (a scratch copy of the bench's folder and the start).** In a second terminal: `cd` to the root of the tree,
  then `mkdir -p ~/r10try_b && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_b/` and
  `./sky130A/run.sh ~/r10try_b/tb_bandgap/schematic/tb_bandgap.sch --norecent`. If the Tip of the day comes up,
  press its `Close`. The bench shown is the copy's. `--norecent` keeps the copy out of File > `Open recent`. For a
  card's next start make the copy anew (`rm -r ~/r10try_b` first); when done, `rm -r ~/r10try_b`.
- **S0w (a scratch workarea and the start: card B-L1).** In a second terminal: `cd` to the root of the tree, then
  these three lines:
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
  (18 MB). If the Tip of the day comes up, press its `Close`. The bench, its block and their library are the
  copy's. When done, `rm -r ~/r10try_wa`.
- **S1.** Click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.

### Look B-L1 (issue 2029): a typed reload and a typed clear inside a block ask

What it does now: `xschem reload` typed over unsaved edits asks File > Reload's question; `xschem clear schematic`
typed inside a block asks about the edited bench above. Before: both did their work with nothing asked; the
reload dropped the edit, the clear removed the bench's autosave file.
Steps:
1. S0w, S1.
2. In the Command window type `xschem reload` and press Enter: the box `Reload` reads `Are you sure you want to
   reload?`, with `Yes` and `No`. Press `No`: `V4` is still gone and the title still ends in `*`. Move the pointer
   onto the sheet and press `u`: `V4` is back.
3. S1 again. Click the block `x1` and press Ctrl-x: the block opens, `bandgap.sch (read-only)`.
4. In the Command window type `xschem clear schematic` and press Enter: the box `Ask Save` reads `Schematic
   "tb_bandgap.sch" has unsaved changes.` / `Save changes before the window is cleared?`, with `Yes`, `Cancel`,
   `No`. Press `Cancel`: the window is still in the block.
5. In the second terminal: `ls ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/` prints
   `tb_bandgap.sch` and `tb_bandgap~.sch` (the bench's unsaved edit is still in its autosave file).
6. To leave: move the pointer onto the sheet and press Ctrl-e (the title reads `tb_bandgap.sch*`), then File >
   `Quit Xschem`, `No` at `Save changes before quitting?`: xschem ends, the copy is as the tree's. `rm -r
   ~/r10try_wa`.

### Look B-L2 (issue 2030): a typed load of a file that cannot be read is refused first, and its cure works

What it does now: the load is refused before any question, with a sentence that names the cure. Before: `save
file?`, and after `No` an empty sheet under the file's name, with nothing said.
Steps:
1. S0, S1.
2. In the second terminal: `cp ~/r10try_b/tb_bandgap/schematic/tb_bandgap.sch ~/r10try_b/locked.sch && chmod 000
   ~/r10try_b/locked.sch`.
3. In the Command window type `xschem load -inplace ~/r10try_b/locked.sch` and press Enter: the box `Alert` reads
   `Open: the file cannot be read:` / the file's path / `Nothing was opened. The sheet in the window is as it
   was.` / `To open it: make the file and the folders of its path readable (their permissions), then open it
   again.` Press `OK`: the bench is as it was (`V4` gone, the title ends in `*`); the Command window shows the same
   sentence once.
4. The cure: in the second terminal `chmod 644 ~/r10try_b/locked.sch`; type the same line again and press Enter:
   `save file?`; press `No`: the sheet `locked.sch` is in the window, with `V4`.
5. To leave: File > `Quit Xschem` (nothing is asked). `rm -r ~/r10try_b`.

### Look B-L3 (issue 2031): after File > Clear Schematic the key `u` brings nothing back

What it does now: the cleared sheet's undo list is emptied. Before: `u` on the empty sheet brought the bench back
under the name `untitled.sch`, marked edited.
Steps:
1. S0, S1.
2. File > `Clear Schematic`: `save file?`; press `No`: the window shows an empty `untitled.sch`.
3. Move the pointer onto the sheet and press `u`, then Shift-u: nothing comes back, the title stays
   `untitled.sch`.
4. To leave: File > `Quit Xschem` (nothing is asked). `rm -r ~/r10try_b`.

### Confirm B1 (ruling R8): the typed reload asks only over unsaved edits, in a box of its own with `No` first

What it does now: a typed `xschem reload` over a sheet with no unsaved edit reloads with nothing asked; over
unsaved edits it asks in the box `Reload`, where `No` holds the keyboard. File > `Reload` asks always, in the
box `Alert`, where `Yes` holds the keyboard. The other choice: the typed reload asks always, or with `Yes`
first.
Steps:
1. S0. In the Command window type `xschem reload` and press Enter: no box; the bench is as it was.
2. S1. File > `Reload`: the box `Alert` reads `Are you sure you want to reload?`, with `Yes` and `No`. Press `No`.
3. In the Command window type `xschem reload` and press Enter: the box `Reload`, the same words. Press Enter
   again (it presses `No`): `V4` is still gone, the title still ends in `*`.
4. To leave: File > `Quit Xschem`, `No` at `Save changes before quitting?`. `rm -r ~/r10try_b`.

### Confirm B2: the sentence at the typed doors and at every `xschem load -gui` door, in the place of `Unable to open file`

What it does now: File > Open's first two parts (`Open: there is no such file:` or `Open: the file cannot be
read:`, the path, `Nothing was opened. The sheet in the window is as it was.`), then a cure line of its own; one
alert, placed by the pointer, and one line in the Command window. Before: `Unable to open file: <path>` at a
fixed place, and no line in the Command window. A plain load typed in the Command window is such a door; so is
a File > `Open recent` entry (row G1 of the 2030 suite invokes one; no step here, the cards keep the recent list
empty). The other choice: File > Open's sentence word for word, with its line about the folder the file dialog
shows.
Steps:
1. S0, S1.
2. In the Command window type `xschem load ~/r10try_b/gone.sch` and press Enter: the box `Alert` reads `Open:
   there is no such file:` / the path / `Nothing was opened. The sheet in the window is as it was.` / `To make a
   new cell: File > Clear Schematic, then File > Save as.` Press `OK`: no tab was made, the bench is as it was;
   the Command window shows the sentence once.
3. To leave: File > `Quit Xschem`, `No`. `rm -r ~/r10try_b`.

### Confirm B3: EVERY `xschem clear` empties the undo list, `clear force`, a script's and `create_graph` included

What it does now: after any clear `u` no longer brings the sheet back. That is wider than the card's two menu
entries: `xschem clear force` typed or in a script, and the tool's own `create_graph` (it clears, then builds),
empty the list too. The other choice: only File > `Clear Schematic` and `Clear Symbol` empty it.
Steps:
1. S0, S1.
2. In the Command window type `xschem clear force` and press Enter: nothing is asked (as its name says); the
   window shows an empty `untitled.sch`. The edit of the copy is dropped.
3. Move the pointer onto the sheet and press `u`: nothing comes back.
4. To leave: File > `Quit Xschem` (nothing is asked). `rm -r ~/r10try_b`.

### Confirm B4 (ruling R1): at File > Reload's question the corner and Escape answer `No`; Return as it was

What it does now: the box `Alert` with `Yes` and `No`, closed by the close button in its title bar or with Escape,
answers `No`. Before: both reloaded, and the unsaved edits and their autosave file were gone with no `Yes` given.
Return still presses the button that holds the keyboard, `Yes`. The same at the toolbar's Reload and at the
classic file dialog's `Overwrite <file>?` and `... Continue?` (not in the steps: rows M7, M8 of the 2029 suite),
and the same when the door is pressed twice, another alert is asked for, or a tab is closed while the box is up
(rows M9 to M12).
Steps:
1. S0, S1.
2. File > `Reload`; press the close button in the box's title bar: `V4` is still gone, the title still ends in
   `*`.
3. File > `Reload`; press Escape: the same. Move the pointer onto the sheet and press `u`: `V4` is back.
4. S1. File > `Reload`; press Enter: the bench is reloaded (`V4` there, no `*`).
5. To leave: File > `Quit Xschem` (nothing is asked). `rm -r ~/r10try_b`.

### Confirm B5 (rulings R2, R3): a sheet in a folder that cannot be searched, and a folder under the name

What it does now: both are refused at a typed load, each with a true sentence. Before this round both gave an
empty sheet under the name; in the first cut of this item the first still did, and the second was told to make
"the file" readable.
Steps:
1. S0, S1.
2. In the second terminal: `mkdir ~/r10try_b/nd && cp ~/r10try_b/tb_bandgap/schematic/tb_bandgap.sch
   ~/r10try_b/nd/in.sch && chmod 000 ~/r10try_b/nd`.
3. In the Command window type `xschem load -inplace ~/r10try_b/nd/in.sch` and press Enter: the box `Alert` reads
   `Open: the file cannot be read:` / the path / `Nothing was opened. The sheet in the window is as it was.` /
   `To open it: make the file and the folders of its path readable (their permissions), then open it again.`
   Press `OK`: the bench is as it was.
4. In the Command window type `xschem load -inplace ~/r10try_b/tb_bandgap` and press Enter: the box `Alert` reads
   `Open: this is a folder, not a sheet:` / the path / `Nothing was opened. The sheet in the window is as it
   was.` Press `OK`: the bench is as it was.
5. To leave: in the second terminal `chmod 755 ~/r10try_b/nd`; File > `Quit Xschem`, `No`. `rm -r ~/r10try_b`.

### Confirm B6 (ruling R4): a declined typed line is a comment in the session's log

What it does now: a typed `xschem reload` answered `No` (and a typed clear or load answered `Cancel`) is written
into the session's action log as `# declined: <the line>`, so that Tools > `Replay action log...` of that
session leaves the sheet. Before (the first cut): the line went in as a command, and a replay reloaded and
dropped the edit. The other choice: leave the line out of the log.
Steps:
1. S0, S1.
2. In the Command window type `xschem reload` and press Enter; press `No` in the box `Reload`.
3. The Command window's title names the session's log (`xschem CIW - /tmp/Xschem.log`, or with a number at its
   end). In the second terminal: `grep -n reload /tmp/Xschem.log` (the name from the title) prints one line: its
   number in the log and `# declined: xschem reload`.
4. To leave: File > `Quit Xschem`, `No`. `rm -r ~/r10try_b`.

### The reader's six points of "What changed that nobody asked for", each with its card

1. Every `xschem load -gui` door says the sentence at another place, plus a line in the Command window: card
   `typed-load-of-a-file-...` (`there`: "the same sentence at a recent-file entry in the place of `Unable to open
   file`") for the sentence; the place and the line: confirm B2.
2. A typed load of an unreadable file is refused BEFORE `save file?`, and a folder under the name is refused: the
   same card (`there`: "Refuse a typed load of a file that is there and cannot be read"); the order and the
   folder: look B-L2 and confirm B5.
3. A typed reload answered Yes removes the autosave file: card `typed-xschem-reload-...` (`ask`: "asked, as at the
   menu entries", whose Yes removes it since issue 1980); confirm B1 covers the box.
4. Every clear empties the undo list, `clear force` and a script's included: confirm B3.
5. A `clear force` or a script's clear inside a block leaves the bench's autosave file, and a later File > `Open`
   of the bench asks `Recover unsaved changes?`: card `typed-xschem-reload-...` (`ask`: "`xschem clear force`,
   which still asks nothing, no longer takes the unsaved edits of a sheet above the one on screen"). The words of
   that offer: issue 2029, Open 3 (ruling R7: no card).
6. The action log held declined typed lines: cured (ruling R4); confirm B6.

Defect cards, NOT built: none new. The box `save file?` raised by a typed line does not hold the keyboard and
Escape does not close it (the reader's F7): item C's ground, named in `## Join with A and C`.

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify10_B2.md`: R1 did not hold in three
states, 1 HIGH; the two things left for the driver measured, 2 MEDIUM; 3 LOW) and the rulings
`/home/analog/gbs15/R10/rulings10_B2.md`, S1 to S4. The second pass's binary is kept at
`/home/analog/gbs15/R10/B/p2/xschem`; logs of this pass in `/home/analog/gbs15/R10/B/logs/p3/`.

| ruling | what was done |
|---|---|
| S1 (F1, HIGH) | BUILT, in `alert_` only. A Yes/No question keeps its answer in a slot of the call's own, `::alert_yesno_answer(<n>)` (a plain global array, not in `tctx::global_list`, one element per question, taken away when the question has been answered), made only after `toplevel .alert` has succeeded and starting from 0. Every way out writes it: the `Yes` button 1; the `No` button, the close button of the title bar (`wm protocol .alert WM_DELETE_WINDOW`) and Escape 0; Return presses the button that holds the keyboard. A second call that fails on `toplevel` writes nothing of the first's; a switch or close of tabs swaps nothing of it. `tctx::rcode` is no longer the answer of a Yes/No question (the pass-2 line `set tctx::rcode 0` is gone). `OK`-only alerts: not one line of theirs changed (the `OK` button's command, the corner, Escape, Return, the value returned). No caller and no stand-in moved for S1. |
| S1b | MEASURED, then BUILT. Row M12 on the pass-2 state: two tabs, File > `Reload` asked in the second, that tab closed under the question, then `Yes`: the FIRST tab's bench was reloaded, its unsaved edit gone and its autosave file removed (`has-V1=1 mod=0 autosave=0`): a `Yes` about a sheet that is gone took another sheet's edit. Built: `action_reload` and the toolbar's Reload note what the question is about (`reload_asked_about`: the window in front and its sheet) and reload only when the same window still shows the same sheet at the `Yes` (two lines in each door, one helper line). |
| S2 (F2) | BUILT: the token is dropped, `if(typed && !go_on) typed_line_declined();`, and with it the local `refused`, which nothing reads any more. Rows A9 (the comment, no live line), A10 (the replay leaves the bench, its edit and its autosave file). |
| S3 (F3) | BUILT, in ONE place that both callers reach: `open_carries_above()` (actions.c) calls `typed_line_declined()` for a typed line when the walk stops. Not as two lines at the two call sites: the line of `clear_schematic()` that calls it, `if(above == 1 && !open_carries_above()) return;`, is read word for word by the proof of the quiz question `clear-inside-a-block-asks-about-the-bench` and cannot take a second statement. `clear_schematic()` stays `void`. Rows A11, A12 (the typed clear), A13, A14 (the typed load): the comment and no live line; the replay leaves the window in the block with the bench's autosave file there. |
| S4 (F4 to F6) | The proof of `reload-question-closed-is-no` reads the line that makes the slot and starts it from 0, the corner's line, Escape's line and Return's line; each occurs once in `xschem.tcl`, so the proof fails when any of them is taken out. Card B4 and the cards' foreword name the close button in the box's title bar. The join table says the repair pass and this pass. Issue 2029's Limits lost the two lines that S2 and S3 cure; issue 2030's Limits line about the action log says what holds now. |

**Rows seen red first, and on what.** On the second pass's binary AND Tcl, before any change of
this pass (`logs/p3/red_2029_logdir.log`, the 2029 suite with `--logdir`: 10 FAILED, 57
passed): M9 (the door pressed twice, then the corner: reloaded), M10 (another alert asked
for, then Escape: reloaded), M11 (a tab closed under the question after an `OK` alert in the
other tab, then the corner: the tab that was left reloaded, its autosave file removed), M12
(S1b's measurement), A9, A10 (the refused typed load: a live line; the replay put an empty
`locked_2029.sch` in the window), A11 to A14 (the walk that stops: a live line; the replays
cleared the window, and loaded the other sheet). S1 is a Tcl matter: its reds were taken
before the Tcl changed. After the change the same run is `ALL PASS (67 checks)`.

**Suites of this pass**, one at a time through `run_suites.sh` on the pass's build
(`/home/analog/gbs15/R10/B/p3suites.sh`; `logs/p3/verdicts.txt`): 24 runs, all PASS.
- My three: no-display arm `(11 checks)`, `(3 checks)`, `ALL PASS`; display arm `(53
  checks)`, `(23 checks)`, `ALL PASS`; with `--logdir` the 2029 suite `(67 checks)`, the 2030
  suite `(23 checks)`.
- The suites that stand in for `alert_`, both arms: `test_autosave_write_checked_1952`,
  `test_discard_removes_autosave_1980`, `test_save_reload_copy_selflog`,
  `test_selflog_grep_guard` (391), `test_unreadable_file_is_not_loaded_1995`,
  `test_wave_reload_1766`, and the 2029 suite above.
- `test_startup_quiz`: 505 checks without a display, 590 with one (1920x1080).
- Display arm: `test_doors_ask_before_sheet_goes_1994` (94), `test_file_doors_ask_1959` (64).
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10b`: both lists end at
  `test_no_untitled_litter`, no entry twice, the bank complete, 308 questions, no id twice.
  `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.
- Card B4 run again as typed at 1366x768 on this build (`reh/logs/card_B4.txt`): every step
  as the card says. The other cards were not run again: their steps touch nothing this pass
  changed but the action log's comment (B6: rows A1 to A14).
- Load: read before every start; no wait in this pass.

**Not done.** The close button of the box's frame pressed by a real pointer; the toolbar's
Reload with a tab closed under its question (the same two lines as `action_reload`, read,
not driven); the whole regression; `:0`.

**What is left for the driver.** Nothing to decide from this pass. S3 sits in one function
instead of two call sites, for the reason in the table.
