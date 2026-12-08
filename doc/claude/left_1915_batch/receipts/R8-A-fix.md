# R8-A: edits thrown away are not offered back (1980); Alt-2 in a block opens a new tab, the menus show the form's key (1981)

Eighth round, item A, built in `/home/analog/g8a` on `7d7b1da00`, not committed. Probes, logs:
`/home/analog/gbs15/R8/A/` (`go.sh`, `u.tcl`: the user's start line on a scratch workarea, `wa` = this
code, `wb` = the unrepaired code of `/home/analog/gopw`; `logs/`).

## Procs and C functions changed or added (full names): THE LAST STATE, after pass 3

The sections of this file are in the order of the passes; where they differ, the later one
holds (`## Pass 2`, then `## Pass 3`, at the end): the removal is AFTER the load and by the
three-part rule; `discard_backup_after_no()` is gone; `alt2::unbusy_for` lowers only the key's
own mark; with another mark on the window Alt-2 in a block opens no tab and says so.

C:
- actions.c: `save()` (notes a `No` at `save file?`: static `save_answer_no`);
  `save_answered_no()` NEW; `discard_backup_note()`, `discard_backup_loaded()`,
  `discard_backup_done()`, `discard_backup_after_load()`, `discard_backup_forget()` NEW
  (statics `discard_bak`, `discard_ctx`, `discard_loaded`); `ask_new_file()`.
- save.c: `backup_stat_nsec()`, `backup_note_identity()`, `backup_is_as_noted()` NEW (static);
  `remove_backup_file_if_owned()` NEW; `write_backup()`, `remove_backup_if_owned()`,
  `load_backup_as_1()` changed (the lines are listed under Pass 2); `drop_owned_backup()`,
  `ask_drop_unsaved()` changed (one condition each, listed under Pass 3).
- scheduler.c, `scheduler()`: the `load` branch (`asked_save`, `said_no`, `target_said_no`, the
  note, the call after the in-place load), the `reload` branch (one call), the `backup` branch
  (`discard_note`, `discard_done`). No other branch.
- callback.c: `callback()`, the reload key's arm only; `dispatch_input_action()` (the Tcl
  variable `::key_mark_win` around a Tcl-backed key action).
- xinit.c: `Tcl_AppInit()`, the `--script` block: one `tcleval` after the script is read
  (`menukeys::follow_all`).
- xschem.h: `Xschem_ctx` gains `backup_owned_st`, `backup_owned_nsec`, `backup_owned_known`;
  the declarations of the new functions.

Tcl:
- `alt2_toggle_view`, `alt2::activate` (src/alt2_toggle_view.tcl) changed; `alt2::unbusy_for`,
  `alt2::other_mark` NEW.
- `action_reload` (src/action_registry.tcl) changed.
- NEW in src/action_registry.tcl, namespace `menukeys`: `menukeys::parse`, `menukeys::canon`,
  `menukeys::of_seq`, `menukeys::plain`, `menukeys::is_stock`, `menukeys::form_keys`,
  `menukeys::text`, `menukeys::for_entry`, `menukeys::does`, `menukeys::walk`,
  `menukeys::is_editor_bar`, `menukeys::follow`, `menukeys::follow_all`; variables
  `menukeys::stock`, `menukeys::same`, `menukeys::sym`.
- `reload_discard_backup` NEW (it runs `xschem reload` itself), `add_toolbuttons` (the Reload
  button's script), and `clone_canvas_bindings` (a call at its end, then `return`) in
  src/xschem.tcl.
- src/cadence_style_rc: the table `::menukeys::same` and the call `menukeys::follow_all` before its
  last line. No binding changed.
- src/startup_quiz_bank.tcl: three questions added (`discard-removes-autosave`,
  `toggle-view-in-block-new-tab`, `menu-key-follows-profile`); none corrected (the old Alt+2
  question `toggle-view` is still right).
- tests/run_regression.tcl: two suites, each in `hcases` and `dcases`, before
  `test_no_untitled_litter`.

## What is built

### "Today", measured first (unrepaired code, the user's form, 1920x1080, `logs/*.B.log`)

- File > Open, `No` at `save file?`, another bench: the bench's autosave file stays (md5 of the
  dropped edit). File > Reload `Yes` (menu and toolbar): stays. Both cards' "Today" are right.
- Delete V4, Ctrl-x into x1, Alt-2: `bandgap.sym (read-only)` at level 0 in the one window,
  `windows=1`; Ctrl-e: nothing above. The card's "Today" is right.
- Menus: 129 entries show a key; twelve show a key the form gave another job (the table in issue
  1981). Alt-e with x1 selected: `already at top level`. The card's "Today" is right, and it is
  twelve entries, not one.

### 1980 (issue file `doc/claude/issues/1980-*.md`)

The user's `No` (File > Open, toolbar Open, Ctrl-o: `ask_new_file()`) and `Yes`/`OK` (File > Reload,
toolbar Reload, reload key) remove the autosave file of the sheet on screen, through
`remove_backup_if_owned()`: only a file this window wrote for that sheet, never while another tab
relies on it. Also at `No` of a load over the window (`xschem load -gui -inplace` = Alt-2 at the
top level; `xschem load -window`). Removed just before the load, while the sheet on screen is the
one the answer was about (in the `load` branch: before the level is set to 0). Not removed: after
Cancel, after a cancelled file dialog, with no answer (a script's `xschem reload`: the file stays;
measured, row R4 and `logs/reload.A.log`).

In the user's form after the change (`logs/saveno.A.log`, `reload.A.log`): file GONE after `No` and
the load; the next File > Open of the bench brings no box, bench as saved; `No` then a cancelled
dialog: sheet, `*` and file as they were; Reload `Yes` by menu and by toolbar: file GONE.

### 1981, Alt-2 (issue file `doc/claude/issues/1981-*.md`)

`alt2_toggle_view`: with `xschem get currsch` above 0 the load is `xschem load -gui [-readonly]`
(no `-inplace`): the dispatcher's `load` branch makes the tab (or window). The `opened ...` line is
said only when the view is the sheet in front afterwards, and names the new tab.

The key's busy mark (`alt2::unbusy_for`): Alt-2 runs inside `callback()` with the window's
semaphore up. With the new tab in front at the key's end the engine took the mark off the NEW tab
and the first tab stayed busy: Ctrl-e dead there (seen in the user's form on my first cut,
`logs/alt2.A.log` of 23:47, and in the suite: T4 red). And `xschem new_schematic switch` is refused
while the mark is up, so "Alt-2 again brings the first tab forward" said `activated existing
window` and did nothing (seen on my first cut in the user's form). That half is OLDER than this
round, measured: two tabs on one cell (its schematic, its symbol), Alt-2 by the key in the
symbol's tab: on the unrepaired build the symbol's tab stays in front, on this one the
schematic's tab comes forward (`/home/analog/gbs15/R8/A/act.tcl`, `logs/act.gopw.out`,
`logs/act.g8a.out`; `switch_tab()` refuses while the mark is up). Cure: the mark is taken off for the script and put on the
window in front after it, the pattern of `callback()`'s own keys that open a tab. No wait is
added.

In the user's form after the last change (`logs/alt2b.A.log`, 1920x1080, tabs): Delete V4, Ctrl-x,
Alt-2: `bandgap.sym (read-only)` in a second tab, `windows=2`, the first tab `bandgap.sch` at
level 1. Alt-2 again: the first tab in front, level 1. A third Alt-2: the symbol's tab in front,
still two tabs. First tab, Ctrl-e (the form's `cadence::return_one_level`): `tb_bandgap.sch*`,
level 0, V4 not on the sheet, the autosave file there; the first tab's busy mark reads 0. Alt-2
on the bench at the top level then asks `save file?` as before (box read at 1247,192..1607,302,
buttons in view); my probe left that box standing and ended on its time limit there (the probe's
fault: exit 124 in `logs/alt2b.A.out`), so the steps after it are in `logs/alt2s.A.log` only.
With the tabbed interface off and at 1366x768: see "Runs".

### 1981, the menus

`menukeys::follow` reads `[bind <drawing window>]`, leaves out what `set_bindings` makes for every
form (`menukeys::is_stock`) and what a command mode holds for its length (`cmdmode::pristine`), and
for each menu entry with a key text asks `menukeys::for_entry`. Called after a `--script` file is
read (xinit.c), at the end of `src/cadence_style_rc`, and by `clone_canvas_bindings` for a new
canvas. The stock text of each entry is kept, so a second walk after the form changes gives the
right answer (row K7: bindings taken away, every entry back).

## Rows, and how each was seen red

Both suites run against the UNREPAIRED build with
`/home/analog/gopw/tests/headless/gated_xschem.sh [--nogui] --pipe -q --nolog --script <suite>`
(`logs/red.*.out`):

- `test_discard_removes_autosave_1980`: display 10 FAIL (D1 D2 A1 A2 R2 R3 R5 R6 R8.b R8.c), 13 ok
  (the guards D0 D3 D4 D5 A0 A3 R0 R1 R4 R7 R8.a G1 G2 hold on both codes, as they must);
  `--nogui` 3 FAIL (R2 R8.b R8.c).
- `test_alt2_new_tab_and_menu_keys_1981`: display 11 FAIL (T1 T1.b T2 T3 T4 T4.b, group K aborted:
  no `menukeys::parse`, K2 K3 K4.a, group Km aborted at K4.b); `--nogui` group K aborted.
- T3.b (no tab left busy) and T4 were also seen red on my own first cut, before
  `alt2::unbusy_for`.

## What ran, both arms (verdict lines in `logs/`)

Each through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui|--logdir] <suite>`, one at a time; the number is the suite's
check count. "last pass" = after the last source change and the rebuild. The two FAIL entries are
my own first cut, repaired and rerun green (F4 below; and two rows of the 1981 suite that read
the LAST line told to the Command window, which with the action log on is the key's log line:
they now read every line).

- `test_file_doors_ask_1959`: gui PASS 63; nogui PASS 16
- `test_backup_recovery`: gui PASS; nogui PASS
- `test_block_beside_bench_question_1961`: gui PASS 17; nogui PASS 3
- `test_already_open_question_1954`: gui PASS 49; nogui PASS 10
- `test_notice_in_log_and_status_field_1970`: gui PASS 11; nogui PASS 3
- `test_rdw_keys_1245`: gui PASS 106; nogui self-skipped (display-only suite)
- `test_cadence_q_scope`: gui PASS 29; nogui self-skipped (display-only suite)
- `test_cmdmode_0201`: gui FAIL 6 of 125; nogui PASS 106; gui (last pass) PASS 125
- `test_alt2_new_tab_and_menu_keys_1981`: logdir FAIL 2 of 25; gui (last pass) PASS 25; nogui (last pass) PASS 6; logdir (last pass) PASS 25
- `test_discard_removes_autosave_1980`: logdir PASS 23; gui (last pass) PASS 23; nogui (last pass) PASS 8
- `test_startup_quiz`: nogui PASS 419
- `test_registered_banner_1626`: nogui PASS 10
- `test_home_isolation`: nogui PASS 123
- `test_ase_saved_results_1705`: nogui PASS 79
- `test_issue_stamp`: nogui PASS 102
- `test_untitled_autosave_1486`: gui PASS 13; nogui PASS 13
- `test_autosave_written_beside_and_renamed_1958`: gui PASS 21; nogui PASS 21
- `test_autosave_write_checked_1952`: gui PASS 36; nogui PASS 34
- `test_descend_refused_without_autosave_1951`: gui PASS 53; nogui PASS 49
- `test_drag_abort_backup_1716`: gui PASS 112; nogui PASS 74
- `test_close_other_window_1720`: gui PASS 137; nogui self-skipped (display-only suite)
- `test_edited_sheets_say_it_1950`: gui PASS 33; nogui PASS 12
- `test_selection_dim_1769`: gui PASS 92; nogui PASS 34
- `test_ase_run_key_1764`: gui PASS 18; nogui PASS 4
- `test_selflog_grep_guard`: gui PASS 391; nogui PASS 391
- `test_startup_guard_0663`: gui PASS 23; nogui PASS 23

The fences once more on the final build (the last step of the pass): see "Final fence pass" at
the end of this file.

### The user's form, last state (`go.sh`, a copy of the user's settings, the user's start line)

- `logs/saveno.A.log`, `logs/reload.A.log` (1920x1080): the two discards, as above.
- `logs/alt2b.A.log` (1920x1080, tabs), `logs/alt2w.A.log` (the tabbed interface off: the symbol in
  a new WINDOW `.x1.drw`, the first window at level 1, Ctrl-e there: `tb_bandgap.sch*`, busy mark
  0; keys of my probe go to the first window only, so Alt-2 IN the new window is not driven),
  `logs/alt2s.A.log` (1366x768, tabs: the whole walk; then Alt-2 on the edited bench at the top
  level: `save file?` at 693,192..1053,302 with its three buttons in view, `Cancel`: nothing
  changed; Ctrl-x and Alt-2 again: the symbol's tab comes forward, two tabs; Ctrl-e: the bench
  with its `*`; File > `Quit Xschem`: `Schematic "tb_bandgap.sch" has unsaved changes.` / `Save
  changes before quitting?` at 693,192..1099,322, buttons in view, `Cancel`: all as it was).
- `logs/menu4.A.log`, `logs/accels.A.*.txt` against `logs/accels.B.*.txt`: the twelve entries of
  the table in issue 1981, nothing else differs; 129 entries showed a key, 118 do.

### States beside the item (what each did)

- Two tabs on one bench, the other one down from it with unsaved edits: File > Open `No` in the
  second leaves the file (row G2). A block one level down with the bench edited above: Reload in
  the block removes the block's file only (rows R8); Alt-2 there is the item itself.
- The autosave off, an earlier session's file beside the bench: Reload `Yes` leaves it byte for
  byte (row G1). A read-only block one level down: Alt-2's new tab is read-only (row T1).
- A read-only sheet WITH unsaved edits at File > Open: `save()` puts no question there and answers
  0, so nothing is removed (read in the code; not driven). A sheet of a read-only library, a run
  directory that cannot be written, a second ASE-L session window, a campaign or `Re-run Point`
  under way: not driven; no ASE-L code is touched.
- No display: the reload rows and the pure rows of the menu keys run there; Alt-2 below the top
  level loads in place (row T7).
- No stored or typed value is read differently: no older file to replay.
- Sentences that name a cure: none of mine does. The quiz's `why` of `menu-key-follows-profile`
  says the entry "is picked from the menu"; the entry was not pressed by me (issue 1961 measured
  it).

## Gaps I know of

- NOT driven: `Yes` and `No` of File > Quit after Alt-2's new tab (only `Cancel`, once; item Q owns
  the quit); the two discards at 1366x768 (no box or form of mine gains a line; the boxes are the
  old ones); Alt-2 pressed IN the new window with the tabbed interface off; the Tip of the day
  switched on (no new box).
- NOT driven: something in hand (a symbol or wire being placed) at File > Open `No` or at Alt-2
  below the top level; things selected at Alt-2 (the first tab is not touched by the load; not
  measured). Undo: nothing of mine adds or removes a step; `u`/`U` walks not driven.
- NOT driven: the `Already open` box at Alt-2's new tab when another tab went DOWN from the wanted
  view (read in `already_open_ask()`: it is asked, a key being a hand's door).
- The other discard doors (close `OK`, quit `No`, way up `No`, Clear Schematic) are described in
  issue 1980 from the code, not measured.
- Engine-level key remaps (`xschem bind key`, a user's `keybindings.csv`) are not followed by the
  menus (issue 1981, Limits).
- Without a display Alt-2 below the top level loads in place (row T7 says so).
- The family beyond the list in "Runs" (the many suites that read `src/cadence_style_rc`) was not
  run: time.

## Findings

### F1 (older, on my path, cured): a key whose script changes the tab in front leaves the first tab busy
`dispatch_input_action()` runs a Tcl-backed action with the window's semaphore up; `callback()`
takes it off whichever context is current at the end. Cured for Alt-2 only (`alt2::unbusy_for`).
Any OTHER Tcl-backed key action that makes or switches a tab has the same hole; none looked for.

### F2 (new defect beside the item, not cured): the stock form shows Ctrl+Shift+P beside two entries
Symbol > `Place schematic output port` and Help > `Command palette`; the key opens the palette
(`set_bindings`). See: stock start, Symbol menu. Left: "the stock form shows what it showed".

### F3 (beside the item, not cured): File > Open one level down below an edited bench drops the bench
`ask_new_file()` asks only about the sheet on screen and sets the level to 0 (the Alt-2 look's
"other entries that replace what a window shows"). Not driven; read in the code.

### F4 (made and repaired in this pass): `clone_canvas_bindings` answered `0`
My call at its end made the proc return the `catch` result; rows CR8c/f/f2/f3/j/k of
`test_cmdmode_0201` (display arm) went red. An explicit `return` put it back.

## What the driver must decide (also "Decisions that are the user's")

1. 1980 was cured at the siblings of the card's two discards too (toolbar Reload, reload key, `No`
   of Alt-2 at the top level, `xschem load -window`). Alternative: only File > Open and File >
   Reload.
2. Eleven menu entries show NO key in the user's form now, one shows another (table in issue
   1981). Alternative: only the Alt+E entry. I built the whole menu, as the brief says.
3. `::menukeys::same` in `src/cadence_style_rc`: I named three procs of the form as doing the
   entry's job (`cadence::return_one_level` for Pop, `cadence::q_key` for Properties > Edit and
   Edit with editor, `cadence::make_readonly` for Make Read Only), so those four entries keep
   their key. Alternative: an empty table (they show none).
4. `Open selected schematic in new window` shows none, not `Ctrl+Shift+X` (that key opens
   read-only).
5. The Command window's line after Alt-2 in a block has new words; after `Cancel` at a question of
   Alt-2's load no `opened ...` line is said any more (it was said and untrue).
6. Alt-2 on a tab that already shows the view now really brings that tab forward under the key
   (it said so and did nothing).
7. `xinit.c` calls `menukeys::follow_all` after every `--script` file (so a form other than
   `cadence_style_rc` is followed). Alternative: only the call at the end of `src/cadence_style_rc`.
8. Join: `src/xschem.tcl`, `src/startup_quiz_bank.tcl`, `tests/run_regression.tcl`,
   `src/scheduler.c` (`load` branch), `src/actions.c` (`save()`, `ask_new_file()`), `src/callback.c`
   (reload key arm), `src/xinit.c` are shared with other items. Item Q (quit) and any item on
   `save()`/`ask_new_file()` should read `save_answered_no()`.

## Final fence pass (the last step, on the final build; `logs/fences.out`, ended 00:11 on 8 December)

- `test_file_doors_ask_1959`: gui PASS 63; nogui PASS 16
- `test_backup_recovery`: gui PASS; nogui PASS
- `test_block_beside_bench_question_1961`: gui PASS 17; nogui PASS 3
- `test_already_open_question_1954`: gui PASS 49; nogui PASS 10
- `test_notice_in_log_and_status_field_1970`: gui PASS 11; nogui PASS 3
- `test_rdw_keys_1245`: gui PASS 106; nogui self-skipped
- `test_cadence_q_scope`: gui PASS 29; nogui self-skipped
- `test_cmdmode_0201`: gui PASS 125; nogui PASS 106
- `test_alt2_new_tab_and_menu_keys_1981`: gui PASS 25; nogui PASS 6
- `test_discard_removes_autosave_1980`: gui PASS 23; nogui PASS 8
- `test_startup_quiz`: nogui PASS 419
- `test_registered_banner_1626`: nogui PASS 10
- `test_home_isolation`: nogui PASS 123
- `test_ase_saved_results_1705`: nogui PASS 79
- `test_issue_stamp`: nogui PASS 102
- `test_selflog_grep_guard`: nogui PASS 391

After this pass began two files of the change were still edited: the `why` text of the quiz
question `menu-key-follows-profile` (before `test_startup_quiz` ran in the pass) and issue file
1981's Limits and Open 7 (before `test_issue_stamp` ran in it). No C or other Tcl after the
rebuild of 00:01.

## Files (`git status --short`)

```
 M src/action_registry.tcl
 M src/actions.c
 M src/alt2_toggle_view.tcl
 M src/cadence_style_rc
 M src/callback.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1980-edits-thrown-away-are-not-offered-back.md
?? doc/claude/issues/1981-alt2-in-a-block-opens-a-new-tab-and-menus-show-the-forms-key.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R8-A-fix.md
?? tests/headless/test_alt2_new_tab_and_menu_keys_1981.tcl
?? tests/headless/test_discard_removes_autosave_1980.tcl
```
`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when I got it; not mine.
Issue numbers 1980 and 1981 are both used. `NUMBERING.md` not edited. Nothing committed.

## Pass 2

Repair pass 2 (8 December 2026, begun 00:49), on the second reader's report
`/home/analog/gbs15/driver/verify8_A.md` and the driver's rulings
`/home/analog/gbs15/R8/rulings8_A.md`. Repaired: F1, F2, F3, F4, F6, F7. Kept as built: F8. Not
mine: F5. Nothing else was changed. Not committed.

### What is built

**The one rule** (at the top of issue 1980, and above `discard_backup_note()` in actions.c): the
autosave file is removed only when (a) the user answered that the edits may go, (b) the load
that follows has SUCCEEDED, and (c) the file is beyond doubt still the one this window wrote.

- **F1, F2 by (b).** The removal moved from BEFORE the load to AFTER it. The door notes the file
  after the answer (`discard_backup_note()`: the autosave path of the sheet on screen, only when
  the sheet is marked), and after the load `discard_backup_after_load(<what load_schematic()
  answered>)` removes it only when that answer is 1. The two Tcl doors (File > Reload, the
  toolbar's) call `reload_discard_backup`, which now runs `xschem backup discard_note`, `xschem
  reload`, `xschem backup discard_done`; the `reload` branch of the dispatcher hands the load's
  answer to `discard_backup_loaded()`. A load with no note before it removes nothing (a
  script's `xschem reload`: row R4 as before). Reload `Yes` with the bench's file gone or
  unreadable, the reload key `OK` with the file gone, File > Open `No` then a name that cannot
  be opened: the file stays (rows L1 to L4), and the next File > Open of the bench offers the
  edits (row L5). An untitled sheet never saved: its file does not exist, `load_schematic()`
  answers 0, the file stays (no row: the autosave file of an untitled sheet is written outside
  the scratch folder; the reader's row `1n` is the instrument).
- **F4 by (c), at the root.** `write_backup()` and the two places of `load_backup_as_1()` that
  make a file this window's note what the file IS (`backup_note_identity()`: device, inode, size,
  time, and the time below the second where the system gives it), for this window and for every
  other window or tab of this session that names the same path (two tabs on one cell write one
  file in turn). `remove_backup_file_if_owned()` (the body of `remove_backup_if_owned()`, now
  with the path as its argument) leaves a file that is no longer that
  (`backup_is_as_noted()`), and gives up the claim. So it holds for the older doors too: the
  `No` of a quit, of Ctrl-w, of the way up, `xschem backup drop`. Driven with a REAL second
  xschem, still running, on the scratch fixture (rows X0, X1, both arms): it loads the same
  bench, deletes another device (its first edit replaces the file: X0 reads its sheet in the
  file), this window answers Reload `Yes`: the file is there afterwards, byte for byte.
- **F3.** `dispatch_input_action()` (callback.c) sets the Tcl variable `::key_mark_win` to the
  window that carries the key's mark for the length of the key's Tcl script, and unsets it
  after. `alt2::unbusy_for` lowers the count only when that variable names the window in front
  and the count is above 0, and after the script moves the name to the window then in front.
  From the Command palette, a typed command or a script there is no such variable: nothing is
  lowered. Rows W1, W2, W2.b (the reader's 3c, 3c2), W3, W3.b (3d); T3.b and T4 kept. The
  comment in the proc is corrected.
- **F6.** `alt2_toggle_view`, below the top level, before the load: with
  `[llength [xschem windows]] >= $::tctx::max_new_windows` it says one sentence in the Command
  window (`ciw_echo ... error`) and on the status line (`xschem::field_say`), the cure first,
  and opens nothing. As printed on the fixture: see "Sentences" below. Rows F1 (a real full
  house: tabs made until no more can be), F2 (the cure followed: one tab closed, Alt-2 again:
  the new tab comes), F3 (Ctrl-e afterwards).
- **F7.** Papers: issue 1981 names the Command palette as the proc's other door (no menu has the
  entry); the comment of `alt2::unbusy_for`. Rows Kf1 to Kf3: the suite's last group sources
  `$XSCHEM_SHAREDIR/cadence_style_rc` as the start reads a `--script` file, makes the walk the
  start makes after it, and reads (Kf1) the twelve changed entries and two kept ones by label,
  (Kf2) EVERY entry's shown key against what `.drw` is bound to there (none shows a key the
  form gave another job), (Kf3) what Alt-e, Ctrl-y and i run there.
- **F8 kept as built**, with a row (L6): an earlier session's edits taken with `Yes` at the
  offer, then File > Reload: the question at that moment reads `Are you sure you want to
  reload?` with the buttons `Yes` and `No` (the `alert_` of `action_reload`; nothing in it says
  that the edits came from an earlier session's file); `Yes` gives the bench as saved and the
  file is gone. Issue 1980, Open 5, holds the reader's alternative.

### Exactly what was touched, by function (for the join with items S and Q)

save.c:
- NEW, right after the forward declaration `static int backup_claimed_elsewhere(const char
  *bak);`: `backup_stat_nsec()`, `backup_note_identity()`, `backup_is_as_noted()` (static).
- `write_backup()`: three lines at its end, around the existing `my_strncpy(xctx->backup_owned,
  bak, ...)`: before it `if(!ok && strcmp(bak, xctx->backup_owned)) xctx->backup_owned_known =
  0;`, after it `if(ok) backup_note_identity(bak);`. Nothing else in the function.
- `remove_backup_if_owned()`: its last four lines (the `strcmp`, the comment, the unlink, the
  clearing of `backup_owned`) moved into the NEW `remove_backup_file_if_owned(const char *bak)`
  right below it; the old function now ends with `remove_backup_file_if_owned(bak);`. In the
  moved lines the unlink's condition gained `&& backup_is_as_noted(bak)`.
- `load_backup_as_1()`: `if(mine) my_strncpy(...)` became a block with
  `backup_note_identity(bak);` after the copy; and in its `if(mine && !on)` block one line
  `backup_note_identity(bak);` after the copy.
- NOT touched: `remove_backup()`, `drop_owned_backup()`, `ask_drop_unsaved()`,
  `backup_claimed_elsewhere()`, `backup_held_by_a_window()`, `backup_disown_unheld()`,
  `hierarchy_modified()`, `load_schematic()`.

xschem.h: three fields of `Xschem_ctx` after `backup_owned` (`struct stat backup_owned_st`,
`long backup_owned_nsec`, `int backup_owned_known`); `remove_backup_file_if_owned()`,
`discard_backup_note()`, `discard_backup_loaded()`, `discard_backup_done()`,
`discard_backup_after_load()` declared; `discard_backup_after_no()` is gone (pass 1's).

actions.c: `discard_backup_after_no()` replaced by the four `discard_backup_*` functions and
their three statics; `ask_new_file()`: `if(said_no) discard_backup_note();` where the removal
was, and `discard_backup_after_load(load_schematic(1, f, 1, 1));` in place of the bare load.
`save()` and `save_answered_no()` as in pass 1.

scheduler.c, `scheduler()`: the `load` branch (`discard_backup_note()` where the removal was;
`discard_backup_after_load(ret);` after the in-place `load_schematic`); the `reload` branch
(`discard_backup_loaded(load_schematic(...))`); the `backup` branch (two subcommands,
`discard_note` and `discard_done`).

callback.c: `callback()`'s reload key arm (note before, `discard_backup_after_load(...)` around
the load); `dispatch_input_action()` (a local `key_tcl_rc`, `Tcl_SetVar`/`Tcl_UnsetVar` of
`key_mark_win` around the Tcl-backed action's evaluation).

Tcl: `reload_discard_backup` (xschem.tcl; now runs the reload), `add_toolbuttons` (the Reload
button's script: the one call), `action_reload` (action_registry.tcl: the one call),
`alt2::unbusy_for` and `alt2_toggle_view` (alt2_toggle_view.tcl), the quiz question
`discard-removes-autosave` (its `why` and its proof, which named pass 1's function).

### Rows, and how each was seen red

On the pass-1 build (this copy before the repair; logs `logs/red2.*.out`): 1980 L1 L2 L3 L4 L5
and X1 red on the display arm, L1 L2 X1 without a display; 1981 W1 W2 W2.b W3 W3.b F1 red.
X0 (the second xschem's sheet is in the file) held there, as a guard must.
On the code before the item (`/home/analog/gopw`, `logs/before2.*.out`): Kf1 Kf2 and group Kf
red (no `menukeys`), L6 red (the file stays there), W1 W2.b W3 F1 F2 F3 red. Kf1 to Kf3, L6, F2
and F3 are green on the pass-1 build: they hold what pass 1 built and the reader found unrowed.

### What ran in pass 2, both arms (after the repair; `logs/pass2.out`, `logs/q.*.out`)

One suite at a time through `run_suites.sh`, as in pass 1:

- `test_discard_removes_autosave_1980`: gui PASS 31; nogui PASS 12; logdir PASS 31
- `test_alt2_new_tab_and_menu_keys_1981`: gui PASS 36; nogui PASS 6; logdir PASS 36
- `test_file_doors_ask_1959`: gui PASS 63; nogui PASS 16
- `test_backup_recovery`: gui PASS; nogui PASS
- `test_close_other_window_1720`: gui PASS 137; nogui self-skipped (display-only)
- `test_untitled_autosave_1486`: gui PASS 13; nogui PASS 13
- `test_autosave_written_beside_and_renamed_1958`: gui PASS 21; nogui PASS 21
- `test_autosave_write_checked_1952`: gui PASS 36; nogui PASS 34
- `test_descend_refused_without_autosave_1951`: gui PASS 53; nogui PASS 49
- `test_in_hand_not_written_at_the_way_down_1956`: gui PASS 56; nogui PASS 52
- `test_wait_marks_same_window_1963`: gui PASS 15; nogui PASS 3
- `test_block_beside_bench_question_1961`: gui PASS 17; nogui PASS 3
- `test_already_open_question_1954`: gui PASS 49; nogui PASS 10
- `test_notice_in_log_and_status_field_1970`: gui PASS 11; nogui PASS 3
- `test_rdw_keys_1245`: gui PASS 106; nogui self-skipped (display-only)
- `test_cadence_q_scope`: gui PASS 29; nogui self-skipped (display-only)
- `test_cmdmode_0201`: gui PASS 125; nogui PASS 106
- `test_drag_abort_backup_1716`: gui PASS 112; nogui PASS 74
- `test_edited_sheets_say_it_1950`: gui PASS 33; nogui PASS 12
- `test_ase_way_home_is_asked_1957`: gui PASS 29; nogui PASS 24
- `test_registered_banner_1626`: nogui PASS 10
- `test_home_isolation`: nogui PASS 123
- `test_ase_saved_results_1705`: nogui PASS 79
- `test_selflog_grep_guard`: nogui PASS 391
- `test_issue_stamp`: nogui PASS 102
- `test_startup_quiz`: nogui PASS 419

`test_startup_quiz` was red in that chain (1 of 419: row A9, the `why` of my question was 478
characters against a budget of 420); the text was shortened and the suite rerun green (419).
After that last change the two new suites on both arms and the fences on `--nogui` were run
once more, all green (`logs/fences2.out`, ended 01:08): 1981 36 and 6, 1980 31 and 12,
`test_startup_quiz` 419, `test_registered_banner_1626` 10, `test_home_isolation` 123,
`test_ase_saved_results_1705` 79, `test_selflog_grep_guard` 391, `test_issue_stamp` 102.

### The user's form after the repair (`go.sh`, 1920x1080; `logs/unread.A.log`, `logs/openbad.A.log`)

- Delete V4, the bench's file made unreadable, File > Reload, `Yes`: the alert `Unable to open
  file: .../tb_bandgap.sch`, the window empty and unmarked (older), `tb_bandgap~.sch` THERE with
  the same bytes. The file readable again, File > Open of the bench: `Recover unsaved changes?`,
  `Yes`: `tb_bandgap.sch*`, 25 devices, V4 not on the sheet. The sheet is back.
- Delete V4, File > Open, `No`, `tb_bandgap_typo.sch` typed: the alert, an empty sheet under
  that name (older), the bench's autosave file THERE; File > Open of the bench: the offer,
  `Cancel`: the bench as saved, the file there.
- Not driven in the user's form in this pass: the full house, the Command palette under a
  wait, the second session (the suite's rows hold them).

### Sentences, as the product prints them (run on the fixture, `logs/said.1981.out`)

    Close a tab or window first: all 20 are in use, so the symbol view of blk has no tab to open in (toggle view)
    Close a tab or window first: all 20 are in use (toggle view)

The first goes to the Command window (as an error line), the second to the status line. The
cure was followed (row F2). I did not offer "go up and press Alt-2 at the top level" (the
reader's second cure): from the bench Alt-2 toggles the BENCH's view, not the block's.

### Gaps I know of (pass 2)

- The time below the second is read only on Linux (`backup_stat_nsec()`); elsewhere a file
  rewritten in place within the same second to the same size is not told apart.
- `ask_drop_unsaved()` (the `OK` of a close) and `drop_owned_backup()` (File > Clear Schematic)
  still remove by the path alone: the ruling named `remove_backup_if_owned()`.
- The other session's side of F4 was not driven (what the second xschem has after this window's
  discard: its file is there, so nothing is lost; its own way down and up was not walked).
- An untitled sheet at Reload `Yes` has no row (see F1 above).
- The line `activated existing window for ...` is still said by the palette's door when the
  engine refuses the switch under a wait's mark (row W3 reads the tab and the mark, not the
  line): older, and not ruled.
- With `::tctx::max_new_windows` missing (it is set in `Tcl_AppInit()`) the full-house sentence
  would not be said; row F1 would go red.

### Findings (pass 2)

None new. One red made and repaired in the pass: the quiz question's `why` over its budget
(row A9 of `test_startup_quiz`).

### What the driver must decide (pass 2)

1. The join with items S and Q in save.c: `write_backup()` (three lines at its end),
   `remove_backup_if_owned()` (its tail moved into `remove_backup_file_if_owned()`),
   `load_backup_as_1()` (two notes). Item Q's quit `No` goes through
   `remove_backup_if_owned()` and now leaves a file another session replaced.
2. Part (c) holds for the older doors too (quit `No`, Ctrl-w `No`, the way up's `No`, `xschem
   backup drop`), not for the close's `OK` and Clear Schematic (Gaps). Widen, or leave.
3. `reload_discard_backup` now RUNS the reload (the two doors call it in place of `xschem
   reload`); `xschem backup` has two new subcommands, `discard_note` and `discard_done`.
4. `::key_mark_win` is a global Tcl variable the engine sets around EVERY Tcl-backed key
   action; only `alt2::unbusy_for` reads it.
5. F8 kept as built: issue 1980, Open 5, has the reader's alternative for the card.
6. Cards the rulings name: the empty sheet under a name that cannot be opened (issue 1980, Open
   6); the entries whose job the form reaches by an engine key (issue 1981, Open 8); Alt-2 by
   key under a campaign's wait (issue 1981, Open 9); the quit from the new tab (issue 1981,
   Open 7, to the join of A and Q).

The last changes of the pass were in the 1980 suite only: one line in its fixture helper
(`fresh` gives the bench its read permission back before it rewrites it: row L2 takes it
away), and a guard row G3 for the note that every tab of this session shares (two tabs on the
bench, both edited, the second wrote the file last: the second's Reload `Yes` leaves the file
for the first, the first's then removes it). G3 is a guard: green on the repaired build, red on
the code before the item only because that code removes nothing at a reload
(`logs/g3.gopw.out`); it was NOT seen red against a build without the shared note (that would
have taken a build of its own). My first cut of the row made no second tab (the `Already open`
question answered Cancel by the stand-in) and passed nothing: found by tracing it, repaired.
After these: `test_discard_removes_autosave_1980` display 32, no display 12, `--logdir` 32;
`test_registered_banner_1626` 10, `test_home_isolation` 123, `test_selflog_grep_guard` 391,
`test_issue_stamp` 102 on `--nogui` (`logs/z3.*.out`, `logs/z5.*.out`). No source file of the
product changed after `logs/fences2.out`.

### Files after pass 2 (`git status --short`)

```
 M src/action_registry.tcl
 M src/actions.c
 M src/alt2_toggle_view.tcl
 M src/cadence_style_rc
 M src/callback.c
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1980-edits-thrown-away-are-not-offered-back.md
?? doc/claude/issues/1981-alt2-in-a-block-opens-a-new-tab-and-menus-show-the-forms-key.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R8-A-fix.md
?? tests/headless/test_alt2_new_tab_and_menu_keys_1981.tcl
?? tests/headless/test_discard_removes_autosave_1980.tcl
```
Not committed. Issue numbers 1980 and 1981 both used; `NUMBERING.md` not edited.

## Pass 3

Repair pass 3 (8 December 2026, begun 01:39), on the second reader's closing read (`## Closing
read of pass 2` of `/home/analog/gbs15/driver/verify8_A.md`) and the driver's rulings in the
pass's message. Repaired: C1, C2 (the level on screen), C3, C4, C5. Not built, written in the
issues: C2's levels above (issue 1980, Limits), C6 (issue 1980, Open 6). Every change is a
narrowing: a file is kept where it went before, a tab is not opened where it was. Not committed.

### What is built

- **C1** (`alt2_toggle_view`, `alt2::other_mark` NEW; no change in `callback()`). Below the top
  level, when the window carries more than the key's own mark (`xschem get semaphore` above 1
  when the key runs the proc, told by `::key_mark_win`; above 0 from the Command palette, a
  typed command or a script), Alt-2 opens no tab and says one sentence, the cure first, where
  the full-house sentence goes (`ciw_echo ... error` and `xschem::field_say`). As printed (the
  rows match the whole text):

      Close the dialog of the command under way first, or let that command end: this window is busy with it, so the symbol view of blk was not opened (toggle view)
      Close the dialog of the command under way first, or let it end (toggle view)

  The same now answers Alt-2 during a campaign's wait, by the key and from the palette (issue
  1981, Open 9, says so and names the alternative). The branch that brings an existing tab
  forward is as it was (under such a mark the engine refuses the switch; no mark is left).
  Rows H1, H2 (the reader's, with Shift+B's dialog open), H3 (the cure followed: the dialog
  closed, Alt-2 again: the new tab; Ctrl-e in the first tab: the bench with its edit), W1 (the
  palette under a wait: no tab, the sentence, the wait's mark stays), W4 (the key under a wait:
  the same), W2 and W2.b (after the wait the palette's door opens the tab and the tab is alive).
  Pass 2's W1, W2, W2.b said "the new tab comes" under a wait; they were rewritten, because
  that tab is what this ruling takes away.
- **C2**, the level on screen at both doors (save.c): `&& backup_is_as_noted(bak)` on the unlink
  in the `named_cur` arm of `ask_drop_unsaved()`; in `drop_owned_backup()` the unlink and the
  sweep are inside `if(backup_is_as_noted(xctx->backup_owned))`. The claim is given up as
  before. Rows X2 (a second tab on the bench, edited; the suite's real second xschem replaces
  the file; the tab closed with `OK` at `UNSAVED data: want to exit?`) and X3 (File > Clear
  Schematic, `No` at `save file?`; both arms): the other xschem's file stays, byte for byte.
  The levels above at a close (the reader's A5) are NOT built: issue 1980, Limits.
- **C3** (`discard_backup_loaded()`, actions.c): with a note standing and `load_schematic()`
  answering 1, the file that was read is asked of `is_xschem_file` (xschem.tcl); answer `0`
  makes the load one that did not succeed, and the autosave file stays. Asked only while a note
  stands, so no other load pays for it. Row L7 (the bench's file with 0 bytes, Reload `Yes`;
  both arms).
- **C4**, the SECOND of the reader's two cures (the smaller: two `else` lines and a three-line
  function; the first would have changed `xschem reload`, the door proc, the two subcommands
  and the quiz proof): `ask_new_file()` and the in-place road of the `load` branch call
  `discard_backup_forget()` when they make no note of their own. Row L8 (the reader's B1: a
  lone `xschem backup discard_note` on the edited bench, down into the unedited block, File >
  Open of another sheet: the bench's file stays).
- **C5** (`dispatch_input_action()`, callback.c): the value of `::key_mark_win` that stood
  before the key is read first and put back at the key's end (unset when there was none).
  Row B3 (a stand-in for Shift+B's proc that waits with the event loop open; Alt-2 pressed
  during the wait: the variable reads `.drw` before the wait and after the inner key's end,
  is gone after the outer key, and no mark is left).

### Exactly what was touched in pass 3, by function

- save.c: `drop_owned_backup()` (the two removal lines now inside one `if`), `ask_drop_unsaved()`
  (one condition added in the last `if` of its `named_cur` arm). Nothing else; the loop over
  the levels above in `ask_drop_unsaved()` is as it was.
- actions.c: `discard_backup_loaded()` (the sheet test), `discard_backup_forget()` NEW,
  `ask_new_file()` (one `else` line). xschem.h: the declaration of `discard_backup_forget()`.
- scheduler.c, `scheduler()`, the `load` branch: the note's `if` became a block with the `else`.
- callback.c, `dispatch_input_action()`: three locals, two lines before and two after the
  evaluation of the Tcl-backed action.
- src/alt2_toggle_view.tcl: `alt2::other_mark` NEW; `alt2_toggle_view` (the test and the
  sentence before the full-house test; `what` is worked out once for both sentences).
- Not touched in pass 3: `callback()`, `alt2::unbusy_for`, `alt2::activate`, the reload doors,
  `remove_backup_if_owned()`, `remove_backup_file_if_owned()`, `write_backup()`, the menus, the
  quiz bank, `tests/run_regression.tcl`.

### Rows, and how each was seen red

On the pass-2 build (this copy before the repair; `logs/red3.*.out`): 1980 L7, L8, X2, X3 red
on the display arm, L7 and X3 without a display; 1981 W1, W4, H1, H2, H3, B3 red (and F1, F2,
F3 red behind them: the tab the pass-2 code left busy in group H was still busy when group F
began; they are green again with the repair).

### What ran in pass 3 (after the last source change and the rebuild of 01:44; `logs/pass3.out`, `logs/q3.*.out`)

Serial `make` at `nice -n 15 ionice -c 3`, then one suite at a time through `run_suites.sh`. No
suite was red and none was rerun; `test_startup_quiz` (its budget rows too) is in the list.

- `test_discard_removes_autosave_1980`: gui PASS 36; nogui PASS 14; logdir PASS 36
- `test_alt2_new_tab_and_menu_keys_1981`: gui PASS 41; nogui PASS 6; logdir PASS 41
- `test_file_doors_ask_1959`: gui PASS 63; nogui PASS 16
- `test_backup_recovery`: gui PASS; nogui PASS
- `test_close_other_window_1720`: gui PASS 137; nogui self-skipped (display-only)
- `test_untitled_autosave_1486`: gui PASS 13; nogui PASS 13
- `test_autosave_written_beside_and_renamed_1958`: gui PASS 21; nogui PASS 21
- `test_autosave_write_checked_1952`: gui PASS 36; nogui PASS 34
- `test_descend_refused_without_autosave_1951`: gui PASS 53; nogui PASS 49
- `test_in_hand_not_written_at_the_way_down_1956`: gui PASS 56; nogui PASS 52
- `test_wait_marks_same_window_1963`: gui PASS 15; nogui PASS 3
- `test_block_beside_bench_question_1961`: gui PASS 17; nogui PASS 3
- `test_already_open_question_1954`: gui PASS 49; nogui PASS 10
- `test_notice_in_log_and_status_field_1970`: gui PASS 11; nogui PASS 3
- `test_rdw_keys_1245`: gui PASS 106; nogui self-skipped (display-only)
- `test_cadence_q_scope`: gui PASS 29; nogui self-skipped (display-only)
- `test_cmdmode_0201`: gui PASS 125; nogui PASS 106
- `test_drag_abort_backup_1716`: gui PASS 112; nogui PASS 74
- `test_edited_sheets_say_it_1950`: gui PASS 33; nogui PASS 12
- `test_ase_way_home_is_asked_1957`: gui PASS 29; nogui PASS 24
- `test_startup_quiz`: nogui PASS 419
- `test_registered_banner_1626`: nogui PASS 10
- `test_home_isolation`: nogui PASS 123
- `test_ase_saved_results_1705`: nogui PASS 79
- `test_selflog_grep_guard`: nogui PASS 391
- `test_issue_stamp`: nogui PASS 102

No source file, suite or issue file changed after this chain began, but the two issue files
(their Limits and Open texts), edited before `test_issue_stamp` ran in it, and this receipt.

### The user's form after the repair (`go.sh`; `logs/dlg.A.log` 1920x1080, `logs/dlgs.A.log` 1366x768)

Delete V4, Ctrl-x into x1, Edit > `Make Editable` (the block opens read-only in the user's form,
and Shift+B does nothing on a read-only sheet), Shift+B: the dialog `Text input` (`Header/License
text:`) is up, no grab. Alt-2 on the canvas with the dialog open: one tab still, the window's
count 1 (the dialog's key), and the Command window says `Close the dialog of the command under
way first, or let that command end: this window is busy with it, so the symbol view of bandgap
was not opened (toggle view)`. The dialog closed: the count is 0. Alt-2 again: `bandgap.sym
(read-only)` in a second tab. The first tab: count 0; Ctrl-e: `tb_bandgap.sch*`, V4 not on the
sheet, the autosave file there. The same at both screen sizes.

### Gaps I know of (pass 3)

- C1 was driven with Shift+B's dialog only (fixture and the user's form), and with a wait's mark
  (`xschem wait_mark`), not with a real campaign. Other keys whose dialog waits (`q`, `t`,
  Insert) were not pressed; the test is the window's count, not the key.
- The status line's text is read by the rows through a wrapper around `xschem::field_say`; in
  the user's form only the Command window's line was read.
- C2's other side (what the second xschem has afterwards) was not walked. The levels above at a
  close are not built (issue 1980, Limits).
- C3 asks `is_xschem_file`: a sheet's file that Tcl proc does not know as a sheet keeps its
  autosave file at a discard (a narrowing; no such file was looked for).
- C4: a note still stands after a lone `xschem backup discard_note` until the next File > Open,
  in-place `load`, reload door or reload key of that window; only those can spend it, and the
  first two now forget it. A typed `xschem backup discard_done` after a typed note and a typed
  `xschem reload` removes the file: that is the door's own sequence, typed.
- Seen beside the item, older, not cured: at 1366x768 the `Text input` dialog of Shift+B is
  739x749 at 620,20 and its lower edge is one pixel below the screen (its four buttons are at
  the top, in view): `logs/dlgs.A.log`.

### Findings (pass 3)

None new in the item. The older dialog size above is the only thing met.

### What the driver must decide (pass 3)

1. Issue 1981, Open 9: under a campaign's wait Alt-2 in a block now says the sentence and opens
   nothing, by the key and from the palette (C1's ruling). The alternative is written there.
2. The sentence's words (`Close the dialog of the command under way first, or let that command
   end: ...`): one sentence serves a key's dialog and a campaign's wait.
3. Cards the rulings name: the levels above at a close's `OK` (issue 1980, Limits); the empty
   window after a reload that gave no sheet, whose first edit replaces the autosave file (issue
   1980, Open 6).
4. Join: pass 3 touched `drop_owned_backup()` and `ask_drop_unsaved()` in save.c (one condition
   each), `discard_backup_loaded()`/`discard_backup_forget()`/`ask_new_file()` in actions.c, the
   `load` branch of `scheduler()`, `dispatch_input_action()` in callback.c, and
   `alt2_toggle_view`/`alt2::other_mark`.

### Files after pass 3 (`git status --short`)

```
 M src/action_registry.tcl
 M src/actions.c
 M src/alt2_toggle_view.tcl
 M src/cadence_style_rc
 M src/callback.c
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1980-edits-thrown-away-are-not-offered-back.md
?? doc/claude/issues/1981-alt2-in-a-block-opens-a-new-tab-and-menus-show-the-forms-key.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R8-A-fix.md
?? tests/headless/test_alt2_new_tab_and_menu_keys_1981.tcl
?? tests/headless/test_discard_removes_autosave_1980.tcl
```
Not committed.
