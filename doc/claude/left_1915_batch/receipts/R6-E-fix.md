# R6-E: edited sheets: a netlist names a block edited in another tab, `Run` inside an edited block says so, File > Save on a read-only sheet names the cure (issue 1950)

Builder of item E, sixth round, 7 December 2026. Copy `/home/analog/g6e` (at `0104ce013`),
nothing committed. Two passes: a first cut (09:01 to 09:40) and a repair pass after the
second reader's report `/home/analog/gbs15/driver/verify6_E.md` (from 10:11). This receipt
describes the state after the repair pass. Probes, logs: `/home/analog/gbs15/R6/E/`
(`runs/`).

## Procs and functions changed or added (full names), both passes

Changed:
- `ase::netlist_in_place` (`src/ase.tcl`): one line, the call of `ase::edited_elsewhere_say`.
- `ase::ui::do_run_existing` (`src/ase_window.tcl`): asks before the run, says after it
  started, notes the stamp of the netlist file the run simulates.
- `ase::ui::nocards_show` (`src/ase_window.tcl`): the line it puts up holds the Run notice too.
  It still ANSWERS the no-cards sentence alone (item M reads that).
- `ase::ui::open` (`src/ase_window.tcl`): one more `<FocusIn>` binding
  (`ase::ui::runstale_lift`), and the note of a closed session's Run is dropped.
- `menu_action_logged` (`src/action_registry.tcl`): File > Save on a read-only sheet that
  holds unsaved edits.
- `add_toolbuttons` (`src/xschem.tcl`): the Save File button's command is `save_door`.
- `tab_ctx_cmd` (`src/xschem.tcl`), its `save` arm: `save_door` in place of `xschem save`.
- `toggle_readonly` (`src/xschem.tcl`): takes down the status line of a refused Save.
- C `xschem_cmds_s` (`src/scheduler.c`), the `save` branch: the sentence for a read-only
  sheet with unsaved edits, the old words without; after a save that worked,
  `save_readonly_clear`.
- C, the `get` branch of `src/scheduler.c`: new `xschem get unsaved_elsewhere`.
- C `handle_key_press` (`src/callback.c`), the Ctrl-s arm of `case 's'`.

Added:
- `ase::edited_elsewhere_say`, `ase::run_stale_why`, `ase::run_stale_msg`,
  `ase::run_stale_bench_why`, `ase::bench_marked_now`, `ase::run_netlist_file` (`src/ase.tcl`).
- `ase::ui::runstale_ask`, `ase::ui::runstale_why`, `ase::ui::runstale_lift`,
  `ase::ui::runstale_watch`, `ase::ui::runstale_event`, `ase::ui::runstale_refresh`, the
  array `ase::ui::runstale` and the flag `ase::ui::runstale_pending` (`src/ase_window.tcl`).
- `save_readonly_sentence`, `save_readonly_say`, `save_readonly_case`,
  `save_readonly_clear`, `save_door`, the global `::save_readonly_status` (`src/xschem.tcl`).

THE REPAIR PASS ALONE changed or added: `ase::run_stale_bench_why`, `ase::bench_marked_now`,
`ase::run_netlist_file` (new); `ase::ui::runstale_ask`, `ase::ui::runstale_why`,
`ase::ui::runstale_lift`, `ase::ui::do_run_existing` (changed); `ase::ui::runstale_watch`,
`ase::ui::runstale_event`, `ase::ui::runstale_refresh` (new); `save_readonly_sentence`,
`save_readonly_say`, `save_door`, `toggle_readonly`, `menu_action_logged` (changed);
`save_readonly_case`, `save_readonly_clear` (new); C `xschem_cmds_s` (the `save` branch) and
C `handle_key_press` (the Ctrl-s arm); two entries of `src/startup_quiz_bank.tcl`
(`ase-run-says-unsaved-block-edits`, `save-on-read-only-names-make-editable`). Not changed
in it: `ase::ui::nocards_show`, `ase::facts_capture` (read only), the getter in C.

## What the user saw and why

1. A block edited in another tab: `ase::netlist` refuses only for this window's own stack
   (`ase::block_edits_refusal`); nothing looked at the other tabs.
2. `Run` inside an edited block, or on a bench edited since its netlist:
   `ase::ui::do_run_existing` calls `ase::run_existing`, which writes no netlist and asked
   nothing about any sheet.
3. File > Save on a read-only sheet: the `save` branch of the dispatcher returned a fixed
   error text; from a menu entry (`menu_action_logged` re-raises) and the toolbar it
   reached Tk's error box. Ctrl-s goes straight to C `save()`, which returns silently on a
   read-only window.

## What changed

The issue file `doc/claude/issues/1950-*.md` has the behaviour and the sentences as the
product prints them. In short:

- `xschem get unsaved_elsewhere` -> `{win_path file level}` for every OTHER tab or window:
  the sheet shown when flagged modified, and each sheet above it whose edits are in an
  autosave file of this session. Reads only.
- `ase::edited_elsewhere_say <netlist>`: of those files, the ones the netlist was made
  from (its `sch_path:` / `sym_path:` comment lines) and the bench itself; one line each.
- `ase::run_stale_why <design> ?win?`: the block's sentence, for the cases of
  `ase::block_edits_refusal`, asked of the window that holds the design (after a run the
  editor is on the window of the run's plots).
- THE REPAIR PASS, point 1 (H1): `ase::run_stale_bench_why <design> <netlist> ?win?`, the
  bench's sentence. THE RECORD: the one `ase::facts_capture` keeps at every netlist of
  ASE-L (`ase::netlist_facts_slot`), read as a pair with the bench's mark now: `schmod` 0
  at the netlist, the bench marked now (`ase::bench_marked_now`: `xschem get modified`
  when the design is the sheet shown, `unsaved_levels` when the window is below it,
  `unsaved_elsewhere` for another window), and the netlist file's stamp still the slot's
  `deckstamp`. Nothing is stored anew. WHAT IT CANNOT TELL (issue file, Limits, each with
  what the product says): `u` back to the netlisted sheet (the mark stays: the sentence is
  said, in words that are true there: "was edited after the netlist was written and is
  not saved"); a bench already marked at its netlist and edited again (nothing said); a
  netlist file written again by another hand (nothing said).
- Point 2 (M1): the notice follows the editor's own event. `set_modify()` (C) calls the
  Tcl proc `set_tab_names` at every change of a sheet's mark; `ase::ui::runstale_watch`
  puts an execution trace on it when a notice first goes up, `ase::ui::runstale_event`
  asks once the editor is idle (`ase::ui::runstale_refresh`). No timer, no loop.
  `runstale(<key>)` is now the stamp of the netlist file the `Run` simulated and is kept
  while that file stands, so the line goes at the save and comes back at the next edit.
  A sentence of a door that stands over the bar is never touched.
- The line over the status bar is the notice of issue 1938's (COMMON point 16: no new
  way): `ase::ui::nocards_show` composes both.
- Save (points 3, 4, 5: M2, M3, L2): `save_readonly_case` is the card's case (read-only
  AND unsaved edits); only then the doors say the sentence (`save_readonly_say`) and the
  command raises with it. The status line names the sheet. `save_readonly_clear` takes it
  down at Edit > `Make Editable` / `Make Read Only` and after a save that worked, only
  when the status line still reads those words. With no unsaved edit every door does what
  it did: measured at each door on `/home/analog/gopw` and on this copy with one probe
  (`M3.tcl`): `runs/m3_before.out` and `runs/m3_after.out` have the same four lines (File >
  Save and the toolbar raise the old words, Ctrl-s nothing, `xschem save` typed raises the
  old words; the status line untouched).

## Rows and how each was seen red

`tests/headless/test_edited_sheets_say_it_1950.tcl`, registered in `hcases` and `dcases`.

- FIRST CUT. Red on the unrepaired code (binary and Tcl of `0104ce013`; the suite's first
  form, written first and run before any source change; `runs/red_nogui.keep`,
  `runs/red_disp.out`): V1, V3, V4, V5, V6, N1, N4, N5, R2, R3, R4. The second reader saw
  the same list on `/home/analog/gopw`. R6: red with `ase::ui::runstale_ask` put back to
  the first cut's form (`firstcut.tcl`, `runs/red2_firstcut_disp.full`).
- REPAIR PASS. Red with the Tcl procs of the first hand-back put back by a wrapper, on
  the repaired binary (`/home/analog/gbs15/R6/E/firsthand.tcl`,
  `runs/red3_firsthand_disp.full`: `9 FAILED (20 passed)`): V6 `{0 1 1}` (the status line
  named no sheet), V8 `{1 1 0 0 0}` (NOT saved still read after Make Editable and after
  the save), V9 with a display `{{0 0 1 1 1} {0 0 0 0 0} {0 0 1 1 1} 1 0}` (the menu and
  the toolbar did not raise and wrote the status line), V10 `{0 1 0 0 1 1}`, H1, H2, H3
  (no proc answered: `NO-ANSWER`), HB (no line for the bench), M1 (the line stood after
  the save). H4 and HB2, added last, were green on their first run with the change; their
  red is the same replay run again (`runs/red4_firsthand_disp.full`: `11 FAILED (20
  passed)`, H4 `NO-ANSWER`, HB2 `{1 0}`).
  NOT seen red that way: V9's typed row and the Ctrl-s leg of V9 (their change is in C).
  Their red is a measurement of the first hand-back: `runs/ro.out` row RO5 (`xschem save`
  on a read-only sheet with no edit answered the new no-edit sentence) and the reader's
  row R1 of `/home/analog/gbs15/R6/Ev/runs/p5_after.log` (Ctrl-s wrote the status line).
- Row R3 now waits for a run the product ends itself: the stand-in for the simulator is a
  child process started through the product's `execute`; its end comes through the door's
  own callback, `ase::ui::run_finished`. Row R4 plants issue 1938's sentence in the
  product's own words, read out of `ase::op_cards_capture`; its cause is not driven.
- Dropped: V0, R0, N0 (they read only that a proc or a getter was there).
- Guards, green without the change: F0, V2, V7, N2, N3, E1; H1 is a guard by its meaning
  (the plain cases must say nothing) and can only be red where the proc is missing.

## The user's form (their start line, a copy of their settings, a COPY of the workarea)

`/home/analog/gbs15/R6/E/startw.sh`. The tree's workarea was never written (`git status
--short sky130A` empty after each run).

- First cut, probe `E1.tcl` (`runs/e1_1920.log`, `runs/e1_1366.log`, `runs/e3_1366.log`):
  card 1 (N4), card 2 for the block (R4 to R7), card 3 with its cure (V2 to V5).
- Repair pass, probe `E3.tcl`, 1366x768, the simulator held to two threads
  (`OMP_NUM_THREADS=2` and `set num_threads=2` in the throwaway HOME's `.spiceinit`),
  `runs/e5_1366.log` (on the binary of 10:31; `runs/e4_1366.log` is the same drive on the
  binary before it, with the same rows):
  - H1, H2: `Recreate`, `Run` with nothing between; `f` and a click on `V4`, `Run`: no line.
  - H3, H4: Delete on `V4`, `Run`: `Status: Running` and the bench's sentence at once, in
    view (y 472..518 of the window's 546, the window at y 55..601 of 768); it stands after
    the run; the deck holds `V4`.
  - H5, H6: `u` (V4 back), `U`: the line stands (the Limit).
  - H7, H8: File > `Save` on the bench, the ASE-L window not touched: the line is gone at
    once. H9: `Run` after that save: no line, the deck holds `V4` (Open 2).
  - B2 to B4: `Run` from inside the edited block: the line; File > `Save` in the block,
    ASE-L not touched: gone at once; one more Delete: back by itself.
  - V2: File > `Save` on the block made read-only with its edit: the status line `'bandgap.sch'
    is read-only: NOT saved. Edit > Make Editable first, then File > Save`. V3, V4: the cure;
    the status line is the pointer's readout (this probe moves the pointer on its way: the
    row with the pointer still is V8 of the suite).
    After the cure's save the Command window has the one line `xschem save`, as before.
  - W2, W3: the block read-only with nothing to save: Ctrl-s: nothing; File > `Save`:
    raises the old words, the status line untouched.
- One run of the first cut to know about: in `runs/e2_1920.log` a second `Run` took over
  70 s at load 28; not reproduced (9 to 11 s in four other runs). The reader measured the
  same kind of run on the tree before the change (143 s at load 31).

## Neighbouring states tried

- Two tabs, each with an edited block (`TW.tcl`, `runs/tw.out`): two lines, one each.
- The bench itself open twice: my probe had no answer for the editor's `already open`
  box; the second reader drove it (issue file, point 1).
- The editor on another window after a run (row R6; user's form R5b to R5e of
  `runs/e3_1366.log`).
- One level further down for the block's sentence: the second reader's rows B1 to B8 of
  `/home/analog/gbs15/R6/Ev/runs/p6_1366.log` (it holds); no row of mine.
- The notice of issue 1938 standing too: row R4 (at 1920x1080 and at 1366x768).
- A read-only FILE on the disk (`RO.tcl`, `runs/ro.out`, first cut): it opens read-only;
  made editable and edited, `xschem save` does not raise, the editor says it cannot open
  the file, the sheet stays flagged: the editor's own, unchanged.
- The other two arms of `ase::bench_marked_now` have rows of their own, added last: the
  window standing inside a block while the bench above holds the unsaved edit (row H4,
  both arms), and the editor on another window while the bench's line is asked again (row
  HB2). In the user's form these two were not driven (in `runs/e4_1366.log` my probe had
  put the editor back on the bench before it read the line).
- NOT tried: the user's own screen and `:0`.
- No stored or typed value is read differently: no older file to replay.

## What changed that nobody asked for (measured against the tree before the item)

- A read-only sheet WITH unsaved edits: Ctrl-s now says the sentence (before: nothing);
  the menu entry and the toolbar say it without a raise (before: the raise).
- The tab menu's Save of a read-only tab with unsaved edits: says the sentence and makes
  its switch back (before: a raise, and the switch back was not made).
- The text of the error of `xschem save` on a read-only sheet WITH unsaved edits changed;
  with no unsaved edit it is the old text, word for word.
- The toolbar's Save File button runs `save_door` (which runs `xschem save`).
- After every save that worked (not `save fast`) and every Edit > `Make Editable` / `Make
  Read Only` one Tcl call asks whether a status line of a refused Save is to be taken down.
- While a note of a `Run` is kept, every change of a sheet's mark asks the Run question
  again once the editor is idle.

## Decisions that are the user's

1. After the line went at a save, a NEW edit of that sheet brings it back by itself (the
   netlist `Run` simulated is without it), until the next netlist or `Run`. Alternative:
   once down it stays down until the next `Run`.
2. With a block AND the bench both to name, the block's sentence is said; the bench's
   follows when the block is saved. Alternative: both at once.
3. The three decisions of the second reader and the three older ones are in the issue
   file's Open list (six in all); none is built.

## Older defects met beside the item (not cured)

- The tab menu's Save of a read-only tab with NO unsaved edit raises, and the switch back
  to the tab in front is then not made (read from `tab_ctx_cmd`; as before the item).
- Tk's error box cuts every line of a raised message after 45 characters.
- `xschem get <unknown word>` answers empty without a raise.

## Files (`git status --short`)

```
 M src/action_registry.tcl
 M src/ase.tcl
 M src/ase_window.tcl
 M src/callback.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1950-edited-sheets-...-names-the-cure.md
?? doc/claude/left_1915_batch/receipts/R6-E-fix.md
?? tests/headless/test_edited_sheets_say_it_1950.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this work.)
`src/scheduler.c` and `src/callback.c` changed in both passes: the driver's build must
recompile. Quiz topics used: `ASE-L netlist` (two questions), `Files` (one).

## The join

`ase::ui::nocards_show` (item M), `ase::ui::do_run_existing`, `ase::ui::open`,
`menu_action_logged`, `src/startup_quiz_bank.tcl`, `tests/run_regression.tcl`, and C in
`scheduler.c` beside item D's. The trace of `ase::ui::runstale_watch` is on the proc
`set_tab_names`: an item that redefines that proc takes the trace off until the next `Run`
puts it back.

## The last step (after the repair pass)

A BINARY THAT WAS OLDER THAN ITS SOURCE, FOUND AND REPAIRED BEFORE THE HAND-BACK. In this
pass I changed `src/scheduler.c` once more after the build of 10:14 (one line: the answer
of `xschem save` is emptied again after `save_readonly_clear`) and did not build. Every
run of this pass up to 10:31 used that binary (`runs/m3_after.out`, `runs/e4_1366.log`,
`runs/fam4.txt`, `runs/fam5.txt`). What it did wrongly: a File > Save that worked wrote a
line `0` in the Command window. I saw it when I compared the times of the binary and the
sources before writing this section. A leg of row V8 now reads the answer of a save that
worked and the lines the Command window got from it: red on that binary
(`runs/red5_stale_binary_disp.full`: V8 `{0 0 {0 {}} 1 0 0}`), green after the build of
10:31 (`runs/make4.out`). Everything below was run after that build.

One suite at a time through `run_suites.sh`, `env -u DISPLAY AUDIT_DISPLAY=private
OMP_NUM_THREADS=2` (`/home/analog/gbs15/R6/E/runs/fam6.txt`, 10:31 to 10:34 on 7 December:
33 verdict lines, all PASS, no other line):

- `test_edited_sheets_say_it_1950`: display 1920x1080 ALL PASS (31 checks); display
  `AUDIT_SCREEN=1366x768x24` ALL PASS (31 checks); `--nogui` ALL PASS (12 checks).
- Display: `test_ase_netlist_refused_in_edited_block_1937`,
  `test_ase_op_cards_on_edited_bench_1938`, `test_ase_netlist_in_block_unsaved_1935`,
  `test_walk_keeps_unsaved_edit_1936`, `test_ase_window`, `test_ase_run_key_1764`,
  `test_ase_campaign_while_running_1939`, `test_ase_recreate_own_window_1933`,
  `test_readonly`, `test_ase_design_window_ro_1761`, `test_go_back_readonly_1905`,
  `test_check_and_save`: all PASS.
- `--nogui`: 1937, 1938, 1935, 1936, `test_ase_run_key_1764`,
  `test_ase_campaign_while_running_1939`, `test_readonly`, `test_descend_readonly`,
  `test_go_back_readonly_1905`, `test_check_and_save`, `test_op_save_walk_keeps_mode_1926`,
  `test_ase_window`, `test_ase_core` (696): all PASS.
- The fences, `--nogui`: `test_issue_stamp` (102), `test_home_isolation` (123),
  `test_startup_quiz` (354), `test_ase_saved_results_1705` (79),
  `test_registered_banner_1626` (10): all PASS.
- After the last edit of the issue file (10:36): `test_issue_stamp` once more, `--nogui`,
  ALL PASS (102 checks), and `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
  problems)`.
- NOT run: the full regression (the driver's), anything on the user's screen or `:0`.

Left behind outside the tree: the probe folders under `/home/analog/gbs15/R6/E/` (`tw/`
holds two autosave files of its own fixture); perhaps one emergency-save folder of the
first cut (`/tmp/xschem_emergencysave_tb_kszLLhG8U9`; not removed: I cannot prove it is
mine). The workarea copy `/home/analog/gbs15/R6/E/wa` is removed; `startw.sh` makes it
afresh.

## The closing pass (10:57 to 11:03, after the reader's second look)

Changed, by file and proc:
- `src/ase_window.tcl`: `ase::ui::runstale_watch` (the trace's command is now a lambda that
  calls the handler under `catch`), new `ase::ui::runstale_trace_cmd` (that command, minted
  once). L-b.
- `src/xschem.tcl`: `save_readonly_say`: the status line is `NOT saved: Edit > Make Editable
  first, then File > Save (read-only: '<sheet>')`, the way out first and the name last. L-d.
- `tests/headless/test_edited_sheets_say_it_1950.tcl`: rows T1 and V11 new, M1 reworked.
- The issue file: the status line's words, one Limit (a line that returns or changes is
  over the bar only), four Open entries (ten in all, the stamp counts them).
- No C changed: `make -C src` answered nothing to build (see below).

Rows and how each was red:
- T1 (the handler made to fail; `set_tab_names` still answers; the title follows an edit):
  red on the repair pass's code, `{1 1 1 1 0}` (`set_tab_names` raised),
  `runs/red6_repairpass_disp1366.full`.
- V11 (a file name of 40 characters): red on the repair pass's code at 1366x768, `{40 1 0
  1 0}`: the words up to the end of the way out needed 801 px of the label's 531 px (same
  log). With the change: 386 px of 531 px; the whole line is 797 px, and what is cut is
  the name.
- M1 now reads the product's own sentence standing before the save (`'mblk.sch'` and `has
  unsaved edits that the netlist does not hold`), gone after it, back after the next edit.
  Red on the code before the item: the suite run with the Tcl of `0104ce013` as the share
  directory (`/home/analog/gbs15/R6/E/base_share`, the binary the repaired one):
  `{{0 0} {NOT-SHOWN {Status: Ready} Green 0} {0 0} NOT-SHOWN}`,
  `runs/red7_codebefore_tcl_disp.full`. It was red on the first hand-back before
  (`runs/red4_firsthand_disp.full`).

The last step of the closing pass:

- `make -C src`: `Nothing to be done for 'all'` (no C changed in this pass; the binary is
  the one built at 10:31, newer than both C sources).
- One suite at a time through `run_suites.sh`, `env -u DISPLAY AUDIT_DISPLAY=private
  OMP_NUM_THREADS=2`, after the last change (`/home/analog/gbs15/R6/E/runs/fam7.txt`, 10:59
  to 11:02, eleven verdict lines, all PASS):
  - `test_edited_sheets_say_it_1950`: display 1920x1080 ALL PASS (33 checks); display
    `AUDIT_SCREEN=1366x768x24` ALL PASS (33 checks); `--nogui` ALL PASS (12 checks).
  - Display: `test_ase_window` ALL PASS (392 checks),
    `test_ase_netlist_refused_in_edited_block_1937` (25),
    `test_ase_op_cards_on_edited_bench_1938` (28).
  - The fences, `--nogui`: `test_issue_stamp` (102), `test_home_isolation` (123),
    `test_startup_quiz` (354), `test_ase_saved_results_1705` (79),
    `test_registered_banner_1626` (10).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (open=10).
- NOT done in the closing pass: the user's form was not driven again (the new status-line
  words and the trace's `catch` are read by rows V6, V8, V10, V11 and T1 only); the rest of
  the family was not rerun; the full regression is the driver's.
