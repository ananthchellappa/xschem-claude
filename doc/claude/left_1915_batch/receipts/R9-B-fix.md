# R9-B: doors that replace the sheet in the window: asked first, refused when the file cannot be read, what is in hand given up

Ninth round, item B (issues 1994, 1995, 1996; all three numbers used). Copy `/home/analog/g9b`,
uncommitted. Probes, logs, the unrepaired binary and Tcl: `/home/analog/gbs15/R9/B/`
(`old/src` the code before; `work/` suite logs; `reh/` the drive in the user's form).

## Procs and C functions changed or added (full names)

(This list is the item's LAST state, the repair pass included; what that pass changed is in
"The repair pass" near the end.)

Added, C: `typed_load_asks()`, `open_asks_above()`, `open_carries_above()`,
`load_refused_unreadable()`, `clear_asks_above()` (static) (actions.c); `give_up_in_hand()`
(callback.c). Declared in xschem.h (not the static one).
`load_refused_unreadable()` is the helper that tells whether a file can be read (my_fopen's
test; for a reload also `is_xschem_file`'s "is it a sheet").

Changed, C: `save()`, `ask_new_file()`, `clear_schematic()` (actions.c); the `load` and `reload`
branches of the dispatcher (`xschem_cmds_l`, `xschem_cmds_r`, scheduler.c); the reload key's arm
of the key handler (callback.c).

Added, Tcl (xschem.tcl, after `hierarchy_carry`): `::typed_load_by_hand`,
`::readonly_edits_words`, `::readonly_edits_ask`, `::open_asks_above`, `::open_carries_above`,
`::load_refused_words`, `::load_refused_say`. New globals: `::open_above_answers`,
`::load_refused_said`.

Changed, Tcl: none. `hierarchy_ask`, `hierarchy_carry`, `ask_save`, `typed_by_hand`,
`already_open_by_hand`, `abort_operation()` and `abort_shape_draw()` are CALLED, not changed.

Other files: `src/startup_quiz_bank.tcl` (5 questions added, 1 explanation corrected),
`tests/run_regression.tcl` (3 suites, both lists), `tests/headless/test_discard_removes_autosave_1980.tcl`
(rows L4, L5, L7, L8 and a comment), `doc/claude/WIRING.md` (one entry in 2.1), three issue files,
three suites.

## What is built

### Card `typed-xschem-load-replaces-an-edited-sheet-with-no-question` -> `ask` (issue 1994)

"Today", measured first (COMMON point 24), in the user's form on the unrepaired code
(`reh/logs/b0_old_1920.txt`, `b00_old_1920.txt`; binary of `/home/analog/gopw`):
- a PLAIN `xschem load <file>` typed in the Command window over the edited bench opens a NEW
  TAB and the bench stays in its tab with its `*` (the Command window runs it as `load -gui`,
  `ciw_interactive_load`). **The card's "Today" is wrong for that road: nothing was lost there.**
- `xschem load -inplace <file>` typed there replaced the edited bench with no question (V4 gone,
  `u` did nothing). A plain load typed in the Execute TCL dialog carries the same mark and no
  `-gui`: the same hole (read in `tclcmd_ok_button`; driven in the suite through the mark, not
  through the dialog).

Built: a load typed by hand that loads over the window is asked `save file?` first. How a typed
command is told from a script: issue 1930's mark (`typed_mark_on`), read by `typed_load_by_hand`
with issue 1974's two guards (a display; not `--pipe`) and issue 1954's count of script text.
Issue 1974's `typed_by_hand` itself is NOT used: it answers 1 for every step of the event loop,
and the tool's own loads from a menu's handler (`xschem load -keep_symbols -nodraw ...` in the
cell-view and symbol walks) would then be asked in the middle of their work. No second way of
marking was written.

`xschem load -gui`: asks as before (in place) or opens a new tab (window occupied): not the hole.
`load_new_window`: never replaces a sheet: not the hole. `reload`: has no question of its own
(`xschem reload` typed or scripted drops edits unasked; the menu, the toolbar and the key ask):
NOT cured, listed under Gaps. `clear`: `xschem clear schematic` asks `save file?` already;
`xschem clear force` asks nothing by design.

### Card `edited-sheet-made-read-only-is-dropped-unasked-at-file-open` -> `ask` (issue 1994)

Cause: `save()` returns 0 at once for a read-only sheet, the answer of `No`, with no question.
Built in `save()`: with a display and a caller that asks, the box `Read-only sheet with edits`
(`readonly_edits_ask`: OK / Cancel, default Cancel). OK is noted as a `No` (issue 1980's removal
then applies). So every door that asks `save file?` asks: File > Open, Ctrl-o, the toolbar's
Open, a load over the window, a typed load, and also File > Clear Schematic and the way down
into an embedded symbol (same function). Reload asked already; the recent files open a new tab.
The cure the box names was followed by hand right after Cancel (suite row R3; user's form step
15): File > Save as under another name writes the sheet with its edits; the window is on the
new cell, not read-only.

### Card `file-open-inside-a-block-drops-the-edited-bench-above` -> `ask` (issue 1994)

Built with the close's own functions, called, not copied: `open_asks_above` ->
`hierarchy_ask close <old>` (the sheet on screen, answered just before at `save file?`, is
handed in as an answer that stands, so it is not asked twice); `open_carries_above` ->
`hierarchy_carry close <answers>`, called only when a readable file has been picked. Doors:
`ask_new_file()` (File > Open, toolbar, Ctrl-o) and the dispatcher's in-place load at a hand's
door (a typed load; `-gui` under issue 1954's mark or a reopen shortcut). A script's load,
with `-gui` too, asks what it asked (a suite that loads `-gui -inplace` below an edited bench
would otherwise meet a real box).

### Card `open-or-reload-of-a-file-that-cannot-be-read-empties-the-window` -> `refuse` (issue 1995)

Cause: `load_schematic()` alerts and then clears the window when the file cannot be opened.
Built: `load_refused_unreadable()` before anything is unselected or taken down, in
`ask_new_file()` (a name the dialog gave; in the window and into a new tab), the `reload`
branch, the reload key, and the file-dialog arm of `xschem load_new_window` (File > Open in new
window; added in the repair pass). The `load` branch's older probe is as it was (`-gui` only: a
typed load of a new name was refused in the first cut and is taken back). A reload is also
refused for a file that opens and is no sheet.
A NAME THAT DOES NOT EXIST at File > Open: before this batch it gave an alert `Unable to open
file` and then an empty sheet under the name. `xschem load -gui` of such a name was already
refused in this tree (its comment: the renamed buffer "strands the buffer and cascades into
broken untitled-reuse and window-close"). I did not narrow: refused everywhere, in an empty
untitled window too; listed under Decisions. A script's `xschem load <new name>` is as it was
(row O12).

### Card `wire-begun-at-file-open-stays-on-over-the-new-sheet` -> `repair` (issue 1996)

"Today" on the unrepaired code (suite rows W1, W2, W6): the wire begun and the wire command stay
on, and the next click on the new sheet stores a wire there (wires 0 -> 1, the sheet marked).
Built: `give_up_in_hand()` = `abort_shape_draw()` + `abort_operation(1)` until no command is on;
called after the answers and before the old sheet is taken down by `ask_new_file()`,
`clear_schematic()`, the in-place `load` (not `-nodraw` / `-noundoreset` passing loads), the
`reload` branch and the reload key. Siblings cured in the same pass: a line, a rectangle, an
arc, a polygon begun (dropped, not stored), the wire/line command resting, a move, a copy, a
symbol in hand (rows S1 to S10). What gives a wire up today (`abort_operation()`) is called,
not renamed (neighbour G).

Found while probing the thing in hand (COMMON point 29; `probe/p_inhand_old.log`,
`p_inhand_new.log`), and cured because my new question at a typed load made a second door of
it: with an edit on the sheet and a symbol in hand, `Yes` at `save file?` wrote the symbol
nobody had put down into the saved file (File > Open, on the unrepaired code too). `save()`
now calls `give_up_in_hand()` before the write when its caller asks (the `Yes` arm, and the
arm that saves without the question because the file changed on the disk). Rows S14 to S16.

## The rows and how each was seen red

Red = the suite run with `XSCHEM=/home/analog/gbs15/R9/B/old/src/xschem` (the binary and Tcl of
`bf872871b`), logs `work/red_*.log`.

- `test_doors_ask_before_sheet_goes_1994` (40 with a display, 3 without): red on the old code:
  T1 T1b T1c T2 T3 T4 T5 T6, R1 to R6, B1 to B7, B9 B10 B12 B14 B15 B16 B17 (28). Green on both
  (guards): T0 T7 T8 T9 T10 R0 R7 R8 B0 B8 B11 B13, and Tn1 Rn1 Bn1 without a display.
- `test_unreadable_file_is_not_loaded_1995` (24 / 12): red: O1 to O10, L1 to L9, L11, L12 (21;
  10 without a display). Guards: O11 O12 L10.
- `test_in_hand_given_up_when_sheet_replaced_1996` (27 / 17): red: W1 W2 W3 W4 W5 W6 W9 S1 S3
  S4 S5 S10 S14 S15 (14; 8 without a display). Guards: W0 W7 W8 S0 S2 S6 S7 S8 S9 S11 S12 S13
  S16 (a symbol in hand, a move and a copy were already dropped by the load's unselect; the
  rows hold that).
- `test_discard_removes_autosave_1980`: L4 (text), L5, L7, L8 rewritten for the new behaviour;
  L8's guard (a note does not outlive its load) was re-proved: with `discard_backup_forget()`
  taken out of `ask_new_file()` the new L8 is red (`work/mut_L8.log`), then put back.

## What I ran, both arms

See "Last pass" at the end of this file.

## In the user's form (start line, a copy of the settings, Tip of the day on, openbox)

`reh/start.sh` (the eighth round's, pointed at this copy), probes `reh/sc/b1.tcl`, `b2.tcl`,
logs `reh/logs/b1a_1920_first_two_cards.txt`, `b2_1920.txt`, `b1_1366.txt`, `b2_1366.txt`.
Every step as a hand does it (menu entries invoked, keys, clicks, the Command window typed).
- Unreadable: Delete V4; File > Open, No, `tb_bandgap.sch` typed bare, then a typo name: the
  alert each time, the bench stays with `*` and 25 devices; Reload Yes with the file moved away:
  refused, bench as it was; `u` brings V4 back.
- Read-only: box, Cancel: all as it was; Save as: `kept_r9b.sch`; again, OK: dialog, other sheet.
- Block: Delete V4, `e` (Descend form OK; the block opens read-only in the user's form), File >
  Open: `Schematic "tb_bandgap.sch" has unsaved changes. Save changes before closing?`, Cancel:
  still level 1; No + other sheet: level 0, no autosave file; File > Open of the bench: as saved,
  nothing offered.
- Wire: `w`, a click, File > Open other: `ui_state` 0, command off; a click stores no wire.
- Typed: `-inplace` Cancel (all as it was, `u` works), No (loaded); plain: new tab.
- Yes with a symbol in hand (`reh/sc/b3.tcl`, `logs/b3_1920.txt`): Delete V4, `xschem
  place_symbol devices/capa.sym` typed (a capacitor in hand), File > Open, Yes, the other
  sheet: the saved bench holds no V4 and no capacitor; opened again it has 25 devices.
Boxes at 1920x1080 and 1366x768, all in front with their buttons in view: `Ask Save` 406x130
(bench question) and 360x110; `Read-only sheet with edits` 367x302+522+419 on 1366x768 (lower
edge 721 of 768); the refusal's alert 751x203+473+487 on 1366x768 (lower edge 690).

## Neighbouring states tried (COMMON points 10, 32, 39, 43)

- A second tab: an open into a new tab leaves the first tab's wire begun (row S11); with `open
  in new window` on, a refused name makes no tab (row O8).
- Inside a block: every card (rows B*, O9; user's form).
- A save that fails at Yes (folder and file not writable): nothing loaded, at the top level
  (T6) and for the bench above (B14).
- An edit made while `save file?` is up, then Yes: saved with both edits (T5).
- The box cancelled, the file dialog cancelled, the file refused: all as it was (T1, R1, B1,
  B7, B9, W7, W8, W9).
- Things selected when a wire is begun (S10); a copy of two devices (S9).
- No display: nothing asked, loads as before (Tn1, Rn1, Bn1); refusals said on the terminal.
- A file written before the change: nothing stored or read changed its format.
- NOT tried: a second ASE-L session window, a campaign or Re-run Point under way, the ASE-L
  window minimized, the box closed by its corner by a real window manager (Tk's okcancel box
  answers `cancel` there; `ask_save` answers Cancel), a second xschem on the same bench.

## Decisions that are the user's

1. File > Open and File > Open in new window of a NEW name are refused, in an empty untitled
   window too (they gave an empty sheet under the name). A typed or scripted load of a new
   name, `xschem load_new_window <name>` and the start line are as they were. Alternative:
   allow it in an empty untitled window, or ask `Make a new cell?`.
2. The bench's question at an open reads `... Save changes before closing?` (the close's words;
   its function is called). Alternative: a verb of its own, which needs `hierarchy_ask` changed
   (neighbour C's ground).
3. The wire or line command goes OFF at such a door (after one Escape it stays on).
   Alternative: only the wire begun is given up.
4. The read-only box comes at File > Clear Schematic and at the way down into an embedded
   symbol too (same function as `save file?`).
5. A script's `xschem reload` of a sheet with no readable file, and a reload of a 0-byte file,
   are refused too (the card names "cannot be read").
6. A typed load in a `--pipe` session is not asked (issue 1974's rule).
7. A script's `-gui` load inside a block does not ask about the bench above (only a hand's).
8. What is in hand is given up at a script's load, reload and clear as well, not only at File >
   Open.
9. `Yes` at `save file?` gives up what is in hand BEFORE the save (a symbol never put down was
   written into the file). Alternative: leave the save as it was and file it.

## What changed that nobody asked for (measured against `old/src`)

Items 1, 3, 4, 5, 8 above; and: after `No` at `save file?` and a refused name the bench is
still edited, so the next File > Open asks `save file?` again (before, the window was empty and
the autosave file was offered at the next open of the bench: row L5 of the 1980 suite
rewritten); the explanation of the quiz question `discard-removes-autosave` was corrected.

## Quiz

Topic `Opening a sheet` (new; `Files` holds 7 already): `typed-load-asks-save-file`,
`readonly-sheet-with-edits-is-asked`, `open-inside-a-block-asks-about-the-bench`,
`file-that-cannot-be-read-is-not-loaded` (4 of 6). Topic `Wires` (now 3):
`wire-begun-is-given-up-at-file-open`.

## Gaps I know of

- `xschem reload` typed by hand over an edited sheet asks nothing (as before); the card names
  `xschem load`. Probe: edit, type `xschem reload` in the Command window.
- `xschem load -gui` of a name that cannot be read keeps its older words `Unable to open file:
  <path>` (rows of `test_workarea_launch_sheet_1900` read those words; not unified).
- The Execute TCL dialog was not driven in the user's form (the mark it sets was).
- File > Open of a readable file that is not a schematic is not refused (neighbour D has the way
  down into such a file).
- A close or a Quit answered `Yes` with a symbol in hand (the close's own `xschem save`) was
  not looked at: neighbour C's ground. Probe: an edit, `xschem place_symbol`, Ctrl-w, Yes,
  read the saved file.
- When the save at `Yes` fails, what was in hand has been given up although nothing is loaded.
- States not tried: see the list above.

## Findings

### F1 (card text, not a defect of the build)
The card's "Today" for a plain typed load in the Command window is wrong: it opens a new tab
(measured on the unrepaired code, `reh/logs/b00_old_1920.txt`). The hole is the typed load that
loads in place (`-inplace` there, a plain load in the Execute TCL dialog).

### F2 (beside the item, not cured)
After File > Save as under another name on an edited bench, the bench's autosave file stays
beside the bench, and the next open of the bench asks `Recover unsaved changes?` (seen in the
user's form, `reh/logs/b1_1366.txt` step 16). Older than this item.

### F3 (beside the item, not cured)
The topic `Files` of the quiz bank holds 7 questions (cap 6), before this item.

### F4 (a row that needs a quiet machine, not mine)
Row T3 of `test_file_doors_ask_1959` (the offer at the start against the Tip of the day) was
red once in my last pass at a load average of 20 and green in two reruns and in the pass
before. See "Last pass".

### F5 (the same family, not cured: the user's or the driver's call)
`xschem reload` typed by hand over an edited sheet asks nothing and drops the edits
(`probe/p_inhand_new.log`: has-R1 back, the mark off, the autosave file left). File > Reload,
the toolbar and the key ask. I left it: the command's own purpose is to drop the edits, and
the card names `xschem load`.

## What the driver must decide

- Decisions 1, 2, 3 above are the ones a designer will notice first.
- Join: `save()`, `ask_new_file()`, `clear_schematic()`, the `load` and `reload` branches and
  the reload key are shared ground with T, C, D and G; my Tcl is all new procs after
  `hierarchy_carry`.

## Last pass of the first cut (logs `/home/analog/gbs15/R9/B/work/last2/`; the repair pass's runs are in "The repair pass")

One suite at a time through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui] <suite>`; load average 13 to 20 during the pass.

Mine:
- `test_doors_ask_before_sheet_goes_1994`: no display PASS (3 checks), display PASS (40), `--logdir` PASS (40)
- `test_unreadable_file_is_not_loaded_1995`: no display PASS (12), display PASS (24), `--logdir` PASS (24)
- `test_in_hand_given_up_when_sheet_replaced_1996`: no display PASS (17), display PASS (27), `--logdir` PASS (27)

The family (no display / display): `test_file_doors_ask_1959` 16 / 63 (see the flake below),
`test_discard_removes_autosave_1980` 17 / 41, `test_alt2_new_tab_and_menu_keys_1981` 6 / 41,
`test_save_written_beside_and_renamed_1974` 38 / 46, `test_quit_asks_first_1978` 23 / 38,
`test_backup_file` PASS / PASS.

The fences: `test_issue_stamp` 102 / 102, `test_home_isolation` 123 / 123, `test_startup_quiz`
460 / 545, `test_ase_saved_results_1705` 79 / 92, `test_registered_banner_1626` 10 / 10,
`test_ase_simchoice_1395` 31 / 31, `test_fluid_capture_1817` PASS / PASS.

Suites of the files touched and of the doors' neighbours: `test_placement_wire_gate` 189 (its
arm is the one without a display), `test_shape_draw_gate` 421 (the same),
`test_drag_abort_backup_1716` 74 / 112, `test_close_other_window_1720` skip (no X) / 137,
`test_workarea_launch_sheet_1900` PASS / PASS, `test_way_down_refused_stays_1982` 41 / 48,
`test_descend_untitled_preserve` PASS / PASS, `test_no_untitled_litter` 21 / 21,
`test_pin_marker_1724` 81 / 151, `test_save_reload_copy_selflog` PASS / PASS,
`test_selflog_grep_guard` 391 / 391, `test_descend_refused_without_autosave_1951` 49 / 53,
`test_autosave_write_checked_1952` 34 / 36, `test_already_open_question_1954` 10 / 49,
`test_block_beside_bench_question_1961` 3 / 17, `test_go_back_readonly_1905` 9 / 9,
`test_untitled_autosave_1486` 13 / 13, `test_click_leaves_nothing_1976` 63 / 63,
`test_given_up_leaves_no_step_1977` 152 / 181.

Two things in that pass that are not green rows, each looked at:
- `test_file_doors_ask_1959`, display arm: row T3 red ONCE (`box-never-seen`: a row that
  times the offer at the start against the Tip of the day, 2.5 s), with the load average at
  20; rerun twice at the same code: 63 of 63 both times (`last2/rerun_1959_1.log`, `_2.log`),
  and 63 of 63 in the pass before the last change. A row that needs a quiet machine; not
  changed by me. The driver's full regression may meet it.
- `test_shape_draw_gate` run on the display arm (not its arm: it is registered for the arm
  without a display only) times out after 200 s, with the unrepaired binary too
  (`work/old_shape_draw_gate_display.log`). Not run there in the last pass.

`tclsh /home/analog/gbs15/R9/check_lists.tcl /home/analog/g9b`: terminators 2, no entry
twice, the quiz bank complete with no id twice. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. The full regression was not run (the driver's).

## The repair pass (the second reader's findings; rulings `/home/analog/gbs15/R9/rulings9_B.md`)

Each finding was reproduced first: the new rows were run against the first cut's binary and
Tcl kept in `/home/analog/gbs15/R9/B/p1/src` (red lists below, logs `work/last3/p1_*.log`).

### What this pass changed (function and proc names)

- C, added: `clear_asks_above()` (static, actions.c).
- C, changed: `clear_schematic()` (asks about the sheets above at a hand's door, carries the
  answers out before it clears); `ask_new_file()` (the sheets above are asked about BEFORE
  `save file?`); `open_carries_above()` (the walk from inside a key's handler; its last state
  is in "The third pass"); the `load` branch of `xschem_cmds_l` (the same order of the
  questions; the probe is `!force` again, the take-back); the `load_new_window` arm of
  `xschem_cmds_l`; `give_up_in_hand()` (callback.c: `STARTSELECT` in its list).
- IN THE `load_new_window` ARM (item T works there too), my change is in the arm that takes
  NO name (the file dialog), nowhere else: right after `my_strncpy(fa, abs_sym_path(f, ""),
  S(fa));` a two-line comment and the line `if(load_refused_unreadable("open", fa)) cancel =
  1;`, and the word `else` put in front of the `if(!(check_loaded(fa, wp) && ...` that
  follows. The arm that is given a name, and its reopen lines, are untouched.
- Tcl, added: `::clear_asks_above`. Tcl, changed: `::load_refused_words` (the words
  for a reload: no file, cannot be read, empty, not a sheet, each its own); `::build_widgets` (one entry:
  Highlight > `Swap compare schematics` runs `by_hand swap_compare_schematics`).
- Not changed: `hierarchy_ask`, `hierarchy_ask_head`, `hierarchy_carry` (item C's ground).

### The findings, what was done, the rows (red on the first cut)

- **F1 HIGH** (File > Clear Schematic, Ctrl-n, File > Clear Symbol inside a block): REPAIRED.
  Asked only under the mark of a door a hand uses (the menu entry, the key); a typed or
  scripted `xschem clear schematic` and `xschem clear force` ask what they asked. A first
  attempt cleared nothing from the key: `xschem go_back` does nothing while the window is
  marked busy, and the key's handler marks it (the menu does not); found by the row that
  presses the key with `No`. (How the walk gets up under the mark: "The third pass".) Rows C1 C2 C3 C5 C6 C7 C8 C9 C9b C11 C12 C13 C14 and X4 (the
  product's own box): red on the first cut. One level down (C1 to C9b) and two (C10 to C14),
  the menu entry and the key. Guards (green before too): C0 C4 C10 C15 C16 C17 C18 C19. Rows
  U1 to U5 of `test_untitled_autosave_1486`: 13 of 13 on both arms.
  In the user's form (`reh/sc/b4.tcl`, `b5.tcl`; logs `reh/logs/b4_1920.txt`, `b4_1366.txt`,
  `b5_1920.txt`): File > Clear Schematic inside the block, Cancel (all as it was), No (the
  empty sheet at the top level, no autosave file; the bench opened again is as saved, nothing
  offered), Yes (the bench saved without V4). **In the user's key form Ctrl-n is not the
  clear**: the Cadence profile binds it to a new blank window; the stock key is in the rows.
- **F3 MEDIUM**: TAKEN BACK. A typed load of a name that is not there is asked `save file?`
  on an edited sheet and then gives the empty sheet under the name, as a script gets and as
  before the item. A typed load of a file that IS there and cannot be read is as before too:
  no sentence of the card covers it (its title and its "Today" name File > `Open` and
  File > `Reload`; "An open or a reload" in the chosen option reads as those two doors).
  Rows O10 and O10b: red on the first cut.
- **F2 MEDIUM**: REPAIRED by the card's letter. File > `Open in new window` (Alt+O) refuses a
  name the dialog gave that cannot be read: the sentence, no tab. `xschem load_new_window
  <name>` given the name is as it was. Rows O14 (red on the first cut; O15 was red there too,
  through O14's tab), guards O13 O16. User's form: `b4` step 61.
- **F4 MEDIUM**: for the join, nothing changed in C's procs. THE CALLS THAT HAND THE DOOR:
  in `::open_asks_above` the call `hierarchy_ask close $old`, and in `::open_carries_above`
  the call `hierarchy_carry close $answers` (xschem.tcl; the literal word `close` in both).
  Every door of this item comes through those two calls: File > Open, the typed and the `-gui`
  load, Swap compare (the open), and the clears (`::clear_asks_above` calls
  `::open_asks_above` with no argument). To give the clear a word of its own the join passes
  one argument down from `::clear_asks_above` / `clear_asks_above()`; `open_carries_above()`
  is the one C entry for the carrying. Limits line written in issue 1994.
- **F5 LOW**: (2) REPAIRED IN THE PRODUCT, in less than 20 minutes: the sheets above are
  asked about first, `save file?` about the sheet on screen last, at File > Open, the typed
  and the hand's `-gui` load and the clears. Nothing is saved before the last answer; a
  Cancel at either question leaves all as it was. Rows B9 B10 B17 B18 B19 (B18 is the reader's
  corner): red on the first cut. (1), (3), (4): the sentences corrected (the quiz question
  `wire-begun-is-given-up-at-file-open`, issue 1996, WIRING.md, issue 1994's Open 5); row S17
  holds what the product does after `Yes` and a cancelled dialog.
- **F6 LOW**: a selection rectangle being dragged is given up (rows S18, red on the first
  cut, and S19). Highlight > `Swap compare schematics` inside a block asks about the bench
  above: one line (the menu entry runs under the hand's mark, so its `-gui` load is a hand's
  door); row C20, red on the first cut.
- **F7 LOW**: rows X in each suite, on the display arm: the product's own boxes (`ask_save`,
  the read-only box, the alert) come up and are answered with generated clicks on their
  buttons, and a line is entered in the Command window with Return (`ciw_exec` runs it under
  its own mark; the row unsets `--pipe` for its length): 1994 X1 X2 (typed `xschem load
  -inplace`, the real `save file?`), X3 (the real read-only box), X4 (the real question at a
  clear); 1995 X1 (the real alert at File > Open), X2 (typed `xschem reload`, the real
  alert); 1996 X1 (the real `save file?`, Yes, a symbol in hand), X2 (typed load with a wire
  begun). All X rows are red on the unrepaired code (`work/last3/old_*.log`); on the first cut
  only X4 is (the others drive what the first cut built).
- **The reader's two on the Reload**: the words are true now (`is empty (a save that failed
  can leave an empty file)` only for 0 bytes; `does not read as a schematic or symbol`
  otherwise): rows L8, L8b, red on the first cut. The rule stays; the exact condition is in
  issue 1995's Limits.
- Lines marked stays, CARD or CONFIRM CARD: not changed.

### Decisions that are the user's, new in this pass

1. The sheets above are asked about BEFORE the sheet on screen, which is asked about LAST (a
   close and a Quit ask about the sheet in front first). The last question, `save file?`,
   is the only one that names no sheet; after `Schematic "tb.sch" has unsaved changes...` it
   can be read as one more question about the bench. And the sheet in front answered `Yes`
   at `save file?` stays saved when the file dialog is then cancelled (as at the top level,
   as before the item): "a Cancel in the dialog leaves all as it was" holds except for that
   one saved sheet. Alternative: keep the close's order and accept that a `Yes` for the
   sheet on screen is written before a `Cancel` at the next question; or give the last
   question the sheet's name (the words are item C's).
2. Highlight > `Swap compare schematics` now runs under the hand's mark, so its load also
   meets issue 1954's `Already open` questions where a hand's `-gui` load meets them.
3. A typed `xschem clear schematic` inside a block below an edited bench still clears with no
   question and removes the bench's autosave file (the ruling; in issue 1994's Limits).

### What I ran in this pass (logs `/home/analog/gbs15/R9/B/work/last3/`, verdict lines `summary.txt`)

One suite at a time, `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui|--logdir] <suite>`, after the last change of code.
- Mine, 2 times on each arm and once with `--logdir`, all PASS: `1994` 3, 3 / 68, 68 / 68;
  `1995` 13, 13 / 32, 32 / 32; `1996` 17, 17 / 32, 32 / 32.
- On the first cut's code: `1994` 20 red (B9 B18 B19 B10 B17 C1 C2 C3 C5 C6 C7 C8 C9 C9b C11
  C12 C13 C14 C20 X4); `1995` 6 red (O10 O10b O14 O15 L8 L8b); `1996` 1 red (S18).
- The family, no display / display, all PASS: `test_file_doors_ask_1959` 16 / 63,
  `test_discard_removes_autosave_1980` 17 / 41, `test_alt2_new_tab_and_menu_keys_1981` 6 / 41,
  `test_save_written_beside_and_renamed_1974` 38 / 46, `test_quit_asks_first_1978` 23 / 38,
  `test_backup_file`, `test_untitled_autosave_1486` 13 / 13.
- The neighbours of the first pass, on the arms they are registered for, all PASS:
  `test_drag_abort_backup_1716` 74 / 112, `test_workarea_launch_sheet_1900`,
  `test_way_down_refused_stays_1982` 41 / 48, `test_descend_untitled_preserve`,
  `test_no_untitled_litter` 21 / 21, `test_pin_marker_1724` 81 / 151,
  `test_save_reload_copy_selflog`, `test_selflog_grep_guard` 391 / 391,
  `test_descend_refused_without_autosave_1951` 49 / 53, `test_autosave_write_checked_1952`
  34 / 36, `test_already_open_question_1954` 10 / 49, `test_block_beside_bench_question_1961`
  3 / 17, `test_go_back_readonly_1905` 9 / 9, `test_click_leaves_nothing_1976` 63 / 63,
  `test_given_up_leaves_no_step_1977` 152 / 181, `test_close_other_window_1720` 137 (display),
  `test_placement_wire_gate` 189 and `test_shape_draw_gate` 421 (no display).
- The fences without a display, all PASS: `test_issue_stamp` 102, `test_home_isolation` 123,
  `test_startup_quiz` 461, `test_ase_saved_results_1705` 79, `test_registered_banner_1626`
  10, `test_ase_simchoice_1395` 31, `test_fluid_capture_1817`.
- `check_lists.tcl`: terminators 2, no entry twice, the quiz complete, no id twice.
  `issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The full regression was not run.

### The simulator (COMMON.md, point 53)

None of my probes or rehearsals, in either pass, starts a simulation (no Run, no Netlist and
Run, ASE-L never launched): 0 used the linked binary. `reh/start.sh` now puts
`/home/analog/gbs15/R9/simbin` first on the PATH (checked in the same shell: `ngspice`
resolves to `/home/analog/gbs15/R9/simbin/ngspice`), and `reh/home0/.xschem/ase_simulators`
names that copy.

### Quiz

One question added: `clear-inside-a-block-asks-about-the-bench` (topic `Opening a sheet`, now
5 of 6). Three explanations corrected: `open-inside-a-block-asks-about-the-bench`,
`wire-begun-is-given-up-at-file-open`, `file-that-cannot-be-read-is-not-loaded`.

### What is left

- F4's words (`Close: stopped ...`, `before closing?`) wait for the join with item C.
- A typed or scripted clear inside a block (decision 3 above); a typed `xschem reload`
  (issue 1994, Open 5).
- Not driven in the user's form: the Execute TCL dialog; the stock Ctrl-n (the profile
  rebinds it); Swap compare schematics (suite row C20 only).

## The third pass (the closing read's N1 and N2; `/home/analog/gbs15/driver/verify9_B.md`, "Closing read of the repair pass")

N1 reproduced first: the new rows N1 and N3 are red on the repair pass's binary and Tcl kept
in `/home/analog/gbs15/R9/B/p2/src` (`work/p3_red_1994.log`: 2 FAILED, 73 passed).

### What this pass changed (function and proc names)

- C, changed: `open_carries_above()` (actions.c): the busy mark is NOT taken off any more. It
  notes the window and a token of its own (a counter and the time), hands the token to the
  Tcl proc as its argument (`open_carries_above <token>`), and gives back what stood before
  on every way out (`tcleval()` returns on a Tcl error too; a walk begun inside another one's
  box gets its own and restores the outer one's).
- C, added: `go_back_let_through()` (actions.c; declared in xschem.h). THE ALLOWANCE IS ONE
  CONDITION IN C, in the `go_back` branch of the dispatcher (`xschem_cmds_g`,
  scheduler.c): `if(xctx->semaphore == 0 || go_back_let_through()) go_back(what);`. It answers
  1 only when the window in front is the one `open_carries_above()` noted AND the command is
  running below that very call of the Tcl proc: it evaluates `walk_up_token` in the CALLER'S
  frame (`Tcl_EvalEx`, not at the top) and compares what comes back with the token in C.
- Tcl, added: `::walk_up_token` (reads the frames above its caller for `open_carries_above`
  and returns that frame's argument). Tcl, changed: `::open_carries_above` takes an optional
  argument `token` (not used in its body).
- What cannot pass: a `xschem go_back` typed while a box of the walk waits runs from the
  event loop, below no frame of the proc (row N3); a typed call of the Tcl proc
  `open_carries_above` carries no token C knows; another window is not the noted one. The
  walk from the menu entry (no mark) is as it was.

### Rows (1994 suite, display arm)

- N1: the reader's steps (stock key): bench edited, a second tab, down into the block, the
  bench's file and folder not writable, Ctrl-n, `Yes` on the product's own question; while the
  product's own alert of the save that cannot happen waits, the other tab is pressed; `OK`.
  Read for EACH tab: `xschem new_schematic switch` brings it in front, `xschem get semaphore`
  is 0, a key (w) reaches it. Red on the repair pass's code (the first tab kept its mark).
  The tab is pressed through its button's own command (`<button> invoke`): a generated press
  and release on a tab also start the tab bar's drag-to-reorder handlers, which raised a
  background error with no real pointer; said in the row's helper.
- N2: nothing was cleared or lost (the block, the bench's autosave file, the bench's file).
- N3: the same steps, and while the alert waits `xschem go_back` is run from the event loop:
  refused, the window stays in the block. Red on the repair pass's code (it went up).
- N4: the other tab pressed while the QUESTION waits, then Cancel: all as it was, no mark.
- C21, C22: Ctrl-n answered `Yes`, one level down and two: the walk from inside the key's
  handler saves the sheets above under the mark, and the window is not left busy. C1 to C14:
  green as before (the walk from the key still works).

### N2, papers, and the line for a card

- Issue 1994 ("What it does now" 3, Limits) and this receipt (Decisions new in the repair
  pass, 1) now say: the sheets above first and the sheet in front LAST, the reverse of a
  close; the last question names no sheet; a `Yes` at `save file?` stays saved when the file
  dialog is then cancelled. Both are for the user's card.
- Issue 1994, Open 6: Ctrl-n pressed twice or held answers its own question `No` (the box
  takes the key `n`); older at the top level, now also at the bench's question. Not repaired.

### What I ran in this pass (logs `/home/analog/gbs15/R9/B/work/last4/`, verdict lines `summary.txt`)

One suite at a time, `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui|--logdir] <suite>`, after the last change of code.
- `test_doors_ask_before_sheet_goes_1994`: 3 times on each arm and once with `--logdir`, all
  PASS: display 75, 75, 75; no display 3, 3, 3; `--logdir` 75. On the repair pass's code:
  2 red (N1, N3), 73 green.
- Both arms, all PASS (no display / display): `test_unreadable_file_is_not_loaded_1995`
  13 / 32, `test_in_hand_given_up_when_sheet_replaced_1996` 17 / 32,
  `test_file_doors_ask_1959` 16 / 63, `test_discard_removes_autosave_1980` 17 / 41,
  `test_quit_asks_first_1978` 23 / 38, `test_untitled_autosave_1486` 13 / 13.
- The tab suites: `test_wave_tabs` 56 / 174 PASS (both lists),
  `test_close_other_window_1720` 137 PASS (display). `test_multi_window` is in NEITHER
  registration list; run all the same: display PASS (15 checks); without a display it prints
  no result (`NORESULT`, exit 0), and it does the same with the unrepaired binary.
- The fences without a display, all PASS: `test_issue_stamp` 102, `test_home_isolation` 123,
  `test_startup_quiz` 461, `test_ase_saved_results_1705` 79, `test_registered_banner_1626`
  10, `test_ase_simchoice_1395` 31, `test_fluid_capture_1817`.
- `issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The full regression was not run. No
  probe or rehearsal of this pass started a simulation (0 used the linked binary).

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/WIRING.md
 M src/actions.c
 M src/callback.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_discard_removes_autosave_1980.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1994-doors-that-put-another-sheet-in-the-window-ask-first.md
?? doc/claude/issues/1995-an-open-or-a-reload-whose-file-cannot-be-read-leaves-the-window-as-it-was.md
?? doc/claude/issues/1996-what-is-in-hand-is-given-up-when-another-sheet-takes-the-window.md
?? doc/claude/left_1915_batch/receipts/R9-B-fix.md
?? tests/headless/test_doors_ask_before_sheet_goes_1994.tcl
?? tests/headless/test_in_hand_given_up_when_sheet_replaced_1996.tcl
?? tests/headless/test_unreadable_file_is_not_loaded_1995.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before I began.)

