# Sixth round, item O: receipt (issues 1953 and 1954), the last state

Builder of item O, 7 December 2026, in the copy `/home/analog/g6o` (base `0104ce013`), nothing
committed. Three passes: the first cut (09:01 to 09:38), a repair pass after the second
reader (`/home/analog/gbs15/driver/verify6_O.md`; 10:13 to 10:51) and a closing pass after
the reader's second look (11:11 to 11:36). This file describes what stands after the third. Probes, logs and pictures: `/home/analog/gbs15/R6/O/` (`logs/`, `ask/`,
`look/`; `pass1/` holds the first cut's files). "Before" below is `/home/analog/gopw`
(`0104ce013`, nothing changed), whose binary was run from this copy with
`XSCHEM=/home/analog/gopw/src/xschem tests/headless/run_suites.sh ...`: its own Tcl, this
copy's suites. The two issues share no line of code.

## Changed in the closing pass (the third), by file and function

- `src/xinit.c`: `already_open_box()` new (the one box); `already_open_ask()` (it calls the
  box); `create_new_window()`, `create_new_tab()` (the older case's `tk_messageBox` call is
  now `already_open_box()`; the lines they print without a display are untouched);
  `Tcl_AppInit()` (`script_text_in` / `script_text_out` around the text of `--command`).
  `src/xschem.h`: the declaration.
- `src/scheduler.c`: `xschem_cmds_l()`, branches `load` and `load_new_window` (the same swap;
  `xschem load: <f> already open: <win>` without a display is untouched).
- `src/actions.c`: `ask_new_file()` (the same swap).
- `src/xschem.tcl`: `script_text_in`, `script_text_out` new; `already_open_by_hand` (no mark
  counts while the count is up); `stdin_repl_read`, `xschem_getdata` (they count in and out
  around the line they evaluate); the comment above `hand_mark_push`.
- `src/startup_quiz_bank.tcl` (`already-open-sees-above`: one more leg of its proof), the issue
  file of 1954, `tests/headless/test_already_open_question_1954.tcl`, this receipt.
- Nothing of issue 1953 was touched in this pass.

## Procs and functions changed or added over the three passes (full names; * = touched in the second pass)

**Issue 1953** (C only):
- `annot_show_check_root()` * (`src/actions.c`): one test added; since the second pass it holds
  only while the carry is read.
- `annot_show_backup_load()` * (`src/actions.c`, declared in `src/xschem.h`): new, with the
  static `annot_backup_load`.
- `load_backup_as()` * (`src/save.c`): two lines, one before and one after its
  `load_schematic()` call. **Item D rewrites this function: the join must keep the pair
  around the load of the autosave file.**
- `load_schematic()` (`src/save.c`): the comment above its call of the check. No code.

**Issue 1954**:
- `sheet_open_where()` (`src/xinit.c`): new. `already_open_ask()` * (`src/xinit.c`): new; since
  the second pass it serves the two new cases only and asks only a marked request.
- `create_new_window()` *, `create_new_tab()` * (`src/xinit.c`): the older block is the code of
  Before again; one `else if` each for the new case.
- `Tcl_AppInit()` *: as Before again (the first cut's two lines are gone).
- `xschem_cmds_l()` * (`src/scheduler.c`): branch `load` (the older block as Before; an `else`
  for the new cases; `reopen_door`), branch `load_new_window` (the same in the file arm; the
  file dialog's arm marks its request and asks the new cases).
- `xschem_cmds_c()` * (`src/scheduler.c`): branch `callback` (the mark around a key or button
  event), branch `check_loaded` (the flag `-above`, first pass).
- `ask_new_file()` * (`src/actions.c`): the older block as Before; an `else` for the new case at
  the open over the window; the mark around its `xschem load_new_window`.
- `schematic_in_new_window()` *: as Before again (the first cut's line is gone).
- `src/xschem.tcl`: new `hand_mark_push` *, `hand_mark_pop` *, `by_hand` *,
  `already_open_by_hand` * (rewritten), `already_open_words`, `already_open_question` * (it no
  longer decides who is asked). Doors marked in `setup_recent_menu` *, `cellview_edit_item` *,
  `cellview_edit_sym` *, `hier_traversal` *, `load_additional_files` *, `file_chooser_place` *,
  `make_symbol_dialog` *.
- `src/library_manager.tcl`: `libmgr::open_view` *. `src/action_registry.tcl`:
  `menu_action_logged` *, `palette_run` *.
- `check_loaded()` is not changed.

Both: `tests/run_regression.tcl` (two names in `hcases`, two in `dcases`, their notes *),
`src/startup_quiz_bank.tcl` (`op-values-stay-on-way-up`, `already-open-sees-above` *), two issue
files *, two suites *.

---

# Part 1 — issue 1953: the OP values stay on at the way back up

**Cause.** `go_back()` reads the edited top sheet through `load_backup_as()`, which loads it
under the autosave file's own name and renames the sheet afterwards; `annot_show_check_root()`
at the end of that load took the top sheet's own autosave file for another design.

**Change.** While `load_backup_as()` reads (`annot_show_backup_load(1)` ... `(0)`), the check
takes the autosave name of the noted sheet for that sheet. It reads and writes no file.

**L1 (second pass): the autosave file opened by hand is ONE state, the one of Before.** The
first cut exempted the name always, so `<cell>~.sch` opened over the window kept the switch at
1 while nothing was drawn and ASE-L's entry read unticked. Now the exemption holds only inside
the carry: opened by hand, the file is another design, the switch goes off at once. In the
user's form (`logs/p5_l1.log`, S7, S8): switch 0, `::annot_show` 0, ASE-L's entry `tick=0`, and
the picture equals the same sheet with the switch off (0 pixels differ); the bench opened
again: switch 0, tick 0.

**Rows** (`tests/headless/test_op_values_stay_on_way_up_1953.tcl`). Since the second pass the
rows of F, U, K and O read WHAT THE SHEET DRAWS: the fixture has a run (`xschem annotate_op` of
a small operating point), the sheet is printed to SVG and the value under `V1` is looked for;
with it the switch and the Tcl variable of the editor's tick. ASE-L's tick is read in the look
only.
- Red on Before (`logs/p2_1953_before_disp.log`, 7 FAILED, 20 passed): U1, U2, U2a, U3, U5, K1,
  W1.
- Green on Before and now: O3, O3a (the autosave file by hand: off, nothing drawn; the bench
  again: off), U0a (after the edit and before any trip the old values are drawn), O1, O2, O4,
  O5, G1 to G4, S1, S2, W2, F0 to F2, U0, U1a.

**M3, measured.** After an edit, with no trip, the values of the run before the edit are
drawn on both builds (row U0a green on both; the look `logs/p5_l1.log` S3). After the trip:
Before draws none (row U1 red there), now they stay (`logs/p5_l1.log` S5: the sheet's area of
the pictures after the Delete and back from the trip, 0 pixels differ; 364 pixels are the
values, against the switch off). In the issue file's Limits and Open 1. Not built.

**In the user's form** (bandgap bench, the user's start line, a private Xvfb, a copy of the
settings, the simulator on 2 threads): `logs/p1_fix_edit_menu.log`, `logs/p1b_fix_walk.log`,
`logs/p1d_fix_fet.log` (first pass: Ctrl-x and Ctrl-e, `Create device OP .save file`, `Create
FET .save file` with the values on: on after each), `logs/p5_l1.log` (second pass).

---

# Part 2 — issue 1954: the `already open` question

**The rule after the second pass.**
1. **The older case** (another window or tab SHOWS the sheet) is asked where and of whom
   Before asked, at every road, a hand or a script: the same conditions, the double question
   at File > Open with `open in new window` (OK twice), no question at File > Open in new
   window. M2 is undone. **Since the driver's ruling (closing pass) the box there is the one
   box** (`already_open_box()`: title `Already open`, the cell's name, where it is open, what
   is at stake, the cure, the buttons) in the five places that said `Warning: <file> already
   open.`: `ask_new_file()`, the `load` and `load_new_window` branches of `xschem_cmds_l()`,
   `create_new_window()`, `create_new_tab()`. **Left as they are**: the three lines written to
   the terminal without a display (`xschem load: <f> already open: <win>`, `create_new_window:
   <f> already open: <win>`, `create_new_tab: <f> already open: <win>`).
2. **The two new cases** (a window went down from the sheet; the asking window holds it and
   the open makes another view) are asked only when the request carries the mark of a door a
   hand uses. Nothing is read from the interpreter's state. Script text that calls the
   command itself is not asked and gets the windows of Before. M1 is undone in both
   directions: `--command`, the pipe, the port and an `after` body do not wait on a box; a
   door asks also while a script file is being read.

**S1 (closing pass): built for the port, for `--command` and for the pipe's own reader; NOT
for the pipe without the action log.** While `xschem_getdata` (the port), `stdin_repl_read`
(the pipe) or the engine's evaluation of `--command` evaluates its text, a counter is up and
no door's mark counts, so a line that gives `-lastopened` / `-lastclosed` or feeds a key
through `xschem callback` is script text. The brief took the pipe's reader for one proc: it
is `stdin_repl_read` only when the action log is on (`stdin_repl_setup`); under `--pipe
--nolog` Tcl/Tk's own reader evaluates the line and there is no proc of the product to count
in. Measured with the nine ways (`ask/logs/ask_g6o.log`, rows `S1x`): not asked under
`--command` and on the port; still asked on stdin under `--pipe --nolog`, in a `--script`
file, in `after` bodies and in a sourcing handler. In the issue file's Limits and Open 7,
with the reader's steps. `--tcl` runs before any window and can only defer with `after`.

**The mark.** `by_hand {script}` (Tcl) and `hand_mark_push` / `hand_mark_pop` (around a run
in C) note the file being read when the door runs; `already_open_by_hand` answers 1 only while
that is still the file being read, so a file a door's handler reads with `source` is script
text again. It also accepts issue 1930's mark of a typed line (`typed_mark_on`), unchanged.

**The doors marked.**

| door | where the mark is put |
|---|---|
| a key or a mouse button on a schematic window (Ctrl-o, Alt-o, Ctrl-Shift-O, Ctrl-Shift-T, the recent-file key, ...) | the `callback` branch of `xschem_cmds_c()`, around `callback()`, for KeyPress, ButtonPress, ButtonRelease and the double click |
| the menus built from `actions.csv`, the command palette | `menu_action_logged`, `palette_run` |
| the file dialog: File > Open, the toolbar's Open, File > Open in new window | `ask_new_file()` (a name the dialog gave), the dialog's arm of `load_new_window` |
| Open most recent, Open last closed (menu and keys) | the flags `-lastopened`, `-lastclosed` themselves: only these shortcuts give them |
| File > Open recent | the entries built in `setup_recent_menu` |
| the Library Manager's Open and Open in new window | `libmgr::open_view` |
| the file chooser | `file_chooser_place`, `load_additional_files` |
| the Hierarchy list's `Sym` and `Sch` buttons | `hier_traversal` |
| the cell view's buttons; Make symbol's open | `cellview_edit_item`, `cellview_edit_sym`, `make_symbol_dialog` |
| a line typed in the Command window, the Execute TCL dialog | issue 1930's mark, as it stands (`ciw_exec`, `tclcmd_ok_button`) |

**How I looked for a door I might have missed.** Every caller of the guarded roads, by a
search of `src/*.tcl`, `src/actions.csv` and `src/*.c` for `xschem load -gui`, `xschem
load_new_window`, `xschem new_schematic create`, bare `xschem load`, `ask_new_file(`,
`new_schematic("create"`. Callers NOT marked, and why:
- `ase::ui::design_window`: it opens only when no window holds the design, shown or above
  (`ase::ui::raise_design_editor`), so a new case cannot arise.
- `open_sub_schematic` (`xschem new_schematic create {} <the symbol's schematic>`) and
  `alt2_toggle_view`'s `xschem load -gui -inplace`: reached from a key or a menu entry, which
  carry the mark; not marked by themselves. An entry of a context menu that calls them is not
  marked: a hand is not asked there in the new cases (as Before).
- `xschem schematic_in_new_window` (the descend in a new window): not a guarded road any more.
- the command line's files (`Tcl_AppInit()`), `wviewer`'s untitled window, `xschem
  new_schematic create {1} ...` (no confirm): not asked, as Before.

**Rows** (`tests/headless/test_already_open_question_1954.tcl`, rewritten). No row marks a
request itself: a door does (a key through `xschem callback`, a menu entry invoked) or nobody.
- **O1 to O10, O8a, the older case**: `xschem load -gui`, `xschem load_new_window` and `xschem
  new_schematic create` as script text (the last also from the very tab that shows the
  sheet, O10); File > Open by its menu entry and by Ctrl-o; the Open recent entry; OK; the
  double question; File > Open in new window (not asked). Each row reads how many boxes came,
  the windows after and where the tab is: those legs read the same on Before (in the second
  pass the rows were green there with the older words). Since the closing pass each row also
  reads the box's words: the cell's name and `is already open in another tab or window.` (or
  `this tab or window`), what is at stake, the cure, the buttons, no `Warning:` and no path;
  that leg is red on Before and was red on the build before the closing pass
  (`logs/p3_1954_red_disp.log`: O1 to O5, O7, O8a, O10, each `{1 0 ...}`).
- **N1 to N8, the new cases through the doors**: Ctrl-o, Ctrl-o with `open in new window`,
  Alt-o, Ctrl-Shift-O, File > Open, File > Open in new window, File > Open most recent, the
  Open recent entry: asked once, the new words, Cancel opens nothing. Red on Before.
- **Q1 to Q4**: the user's steps through the Open recent entry: words, Cancel (windows, window,
  title, level, autosave file byte for byte), OK. Red on Before.
- **S1 to S5, script text in the new cases**: this file, an `after` body, a file read with
  `source`, a string evaluated at the top level: not asked, one window more. Green on Before
  and now.
- **S6 to S9, the pipe's own reader** (`stdin_repl_read` fed a line from a channel, as
  `--pipe` feeds it): a line with `xschem load -gui -lastopened`, with `xschem
  load_new_window -lastopened`, with a key through `xschem callback`: not asked, the window
  opens, the count back at 0; after a line that raised an error the key itself in the window
  is asked again (S9). S6 to S8 were red on the build before the closing pass (asked 1, no
  window: `logs/p3_1954_red_disp.log`) and are green on Before; **H4**: inside a line of the
  pipe's reader a door's mark does not count, after it it does (red before the closing pass).
- **H1 to H3** the mark (off in script text, on inside a door, off in a file the door reads,
  off after an error); **D1 to D6** where a sheet is held; **C1 to C4** the cure the box names
  (the second view opened through File > Open in new window); **B1** the real box through the
  Open recent entry.
- Before, the suite as it stands (`logs/p3_1954_before_disp.log`): 32 FAILED (D1 to D4, H1 to
  H4, N1 to N8, Q1, Q1a, Q2, Q2a, Q3, Q4, B1, S9, and the words' leg of O1 to O5, O7, O8a,
  O10), 17 passed (D5, D6, O6, O8, O9, S1 to S8, C1 to C4). The second pass's suite on Before
  (`logs/p2_1954_before_disp2.log`): 22 FAILED, 21 passed, every row of O green.

**The other ways of handing xschem a command** (`--command`, a line on stdin under `--pipe`,
the TCP port, `--tcl`, an `after` body once the `--script` file has been read, a handler that
sources a file, `--nogui`) are not suite rows: a suite cannot start a second xschem. They were
run with the second reader's probe, copied to `ask/` (`askall.sh`, `askA.tcl`): the table of
this build (`ask/logs/ask_g6o.log`) is the table of Before (`Ov/logs/ask_gopw.log`) line for
line, 45 answers under nine ways (`ask/logs/ask_diff.txt` is empty), `by_hand=0` in each, every
run `exit=0`: nothing waits on a box.

**In the user's form, the second reader's steps** (copied to `u/`, a scratch copy of the
workarea; `u/logs/u54_p2.log`): a double click by the pointer on the cell in the Library
Manager's tree: the box, Cancel, nothing opened; ASE-L's Session > Design Window: no box,
the holder raised; Ctrl-e at the end: the bench without `V4`, with its `*`. (In that run, which replays the reader's
FIRST probe `u54`, the recent-list entry and the Hierarchy list's `Sch` button named another
file than the one held, so no box came there and none was due; the reader's second probe
`u54b` named the bench and the block, and both doors ask: the reader's second look, point
2b. **A slip of that run of mine, before point 23 of the rules**: the entry pressed in the
recent list, copied from the user's settings, named the bench of the private tree; it came up
read-only in a tab and went with the session. Nothing was written: no file beside it is
newer than the run.)

**In the user's form.** `logs/p6_recent_cancel.log`: with a script file being read, Delete `V4`,
Ctrl-x, the File > Open recent entry invoked: the box (`Already open`, 366x442 at 569,299, both
buttons in view), Cancel, Ctrl-e: the bench without `V4`, with its `*`, the autosave file the
same bytes. `logs/p6_text.log`: the same steps with `xschem load -gui <bench>` as script text:
no box, a second tab with the saved bench, as Before. First pass: `logs/p4_ok_1366b.log` (OK,
1366x768, the cure followed).

**L4, the stray `xschem_library/examples/dlatch~.sch`: older.** `test_load_window_routing`
leaves it with the binary of Before on both arms, and with this build on both arms; without a
display the suite fails the same four rows on both (`logs/p2_lwr_before*.log`,
`logs/p2_lwr_after*.log`; `git status --short --ignored xschem_library/examples` read after
each run). Left as it is; I removed the file after each of my runs.

---

# Decisions that are the user's

- 1953, Open 1: old values after an edit (keep as built, mark them, or clear them).
- 1954, Open 1 to 7: the words; the default button (Enter takes OK, Escape and the close
  button Cancel); the same bench under two names (a symbolic link: not seen, before too);
  File > Open in new window in the older case; the descend in a new tab (Alt-e's command: two
  views on one bench with no question, before too, and the edits cross); Alt-2 one level
  down (the edited bench above is then in no window; older); script text with a reopen flag
  or keys through `xschem callback`. Ruled by the driver and built: the older case has the
  new words.

# New or older defects met beside the item (not cured)

- `test_load_window_routing`'s litter and its four rows without a display (above): older.
- `test_descend_symbol` (not registered) stalls on a display on `Alert: Unable to open file`:
  older (the second reader ran it on Before).
- `test_calc_pick` row PG18 was red once in the first pass's family run and green in every
  run since (the second reader: 5 of 5 on both builds).
- The way back up rewrites the autosave file with the same bytes (its time moves); `u` gives
  nothing back after the trip; one tick of `Operating Point info` for all tabs: older.

- A door's mark is held for as long as its handler runs, a dialog it opens included: script
  text that runs inside that time AND is not read from another file than the door's is taken
  for the door's. Not met in the product; not fenced.

# What ran

**Closing pass, the last step** (all through `run_suites.sh`, `env -u DISPLAY
AUDIT_DISPLAY=private`, `OMP_NUM_THREADS=2`, `nice -n 15 ionice -c 3`, one at a time):
- `make -C src` after the last change: nothing to rebuild (the binary was built at 11:14 with
  the closing pass's C, `logs/make_p3.log`; `logs/make_p3_last.log` has no compile line).
- The two suites, display (`logs/p3_mine_disp.log`): `test_op_values_stay_on_way_up_1953 ...
  RESULT: ALL PASS (27 checks)`, `test_already_open_question_1954 ... RESULT: ALL PASS (49
  checks)`; at `AUDIT_SCREEN=1366x768x24` (`logs/p3_mine_1366.log`): `ALL PASS (27 checks)`,
  `ALL PASS (49 checks)`; `--nogui` (`logs/p3_nogui.log`): `ALL PASS (25 checks)`, `ALL PASS
  (10 checks)` with their `skip:` lines.
- The five fences, `--nogui` (`logs/p3_nogui.log`, `RESULT: 7/7 runs passed`):
  `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (353),
  `test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10).
  `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- On a display (`logs/p3_fence_disp.log`): `test_load_window_routing`, `test_reopen_readonly`
  and ten of the 38 road users: `test_ciw_interactive_load`, `test_close_other_window_1720`,
  `test_drag_abort_backup_1716`, `test_pin_marker_1724`, `test_generator_paren_1604`,
  `test_ase_terminal_pick_1724`, `test_ase_run_key_1764`, `test_preview_name_inject_1601`,
  `test_wave_clear_all`, `test_op_annot`: `RESULT: 12/12 runs passed`
  (`test_load_window_routing` 14 checks, `test_op_annot` 493; the routing suite's older
  `dlatch~.sch` removed from my copy after the run).
- The suite on Before (`logs/p3_1954_before_disp.log`): 32 FAILED (17 passed), the rows named
  above. On the build before the closing pass (`logs/p3_1954_red_disp.log`): 12 FAILED (H4,
  the words' leg of O1 to O5, O7, O8a, O10, and S6 to S8).
- The older case's box as the product words it (`logs/p3_older_box.out`, the fixture):
  `tb.sch is already open in another tab or window.`, then the three paragraphs of the new
  cases (what is at stake; `To be safe, edit this sheet in one of them only.`; `OK opens it
  all the same. Cancel opens nothing.`).
- Script text with the reopen flag and with the fed key, the real ways (`ask/logs/ask_g6o.log`
  of 11:14, `ask/logs/ask_g6o_stdinlog.log`): not asked, a second tab, `exit=0` under
  `--command`, on the TCP port, and on stdin under `--pipe` with the action log on; asked
  under `--pipe --nolog`, in the `--script` file, in `after` bodies and in a sourcing handler.

**Second pass, for the record** (logs `logs/p2_*`): the 38 registered suites that use the
guarded roads, `test_load_window_routing` and the family on a display, `RESULT: 46/46 runs
passed`; the fences and the family on `--nogui`, `RESULT: 25/25 runs passed`.

# Files changed (`git status --short`)

```
 M src/action_registry.tcl
 M src/actions.c
 M src/library_manager.tcl
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1953-the-op-values-stay-on-at-the-way-back-up-to-a-bench-with-unsaved-edits.md
?? doc/claude/issues/1954-the-already-open-question-sees-sheets-open-above-and-is-asked-from-the-same-window.md
?? doc/claude/left_1915_batch/receipts/R6-O-fix.md
?? tests/headless/test_already_open_question_1954.tcl
?? tests/headless/test_op_values_stay_on_way_up_1953.tcl
```

To carry 1953 alone: `annot_show_check_root()`, `annot_show_backup_load()` and the static
above them in `src/actions.c`, the one extern in `src/xschem.h`, the two lines and the comment
in `src/save.c`, its suite, its issue file, its quiz entry and its registration lines with
their notes. Everything else is 1954. Against Before, the older case's five places
differ in the box they put up only (the `tk_messageBox` lines are one call of
`already_open_box()`); the conditions around them and the lines printed without a display
are Before's. `src/scheduler.c` also wraps the two lines of the `callback` call and changes
two comment lines of `check_loaded`.

# What is left, and what I could not do

- **Rows for `--command`, the port and an `after` body once the script file has returned**
  are not suite rows (a suite cannot start a second xschem without tripping the home fence
  in the time I had): they are the probe run above. The suite has the same request as text
  of the file, of a sourced file, of an `after` body, of a string evaluated at the top level,
  and as a line handed to the pipe's own reader.
- **S1 is cured in part**: the pipe without the action log is not covered (above).
- **Doors marked but not driven on a held sheet in this pass**: the file chooser, the
  Hierarchy list's buttons, the cell view's buttons, Make symbol's open, the command palette,
  Open last closed, a line typed in the Command window and the Execute TCL dialog (issue
  1930's mark). Driven: keys, the File menu's entries, the Open recent entry, the Library
  Manager's tree by the pointer.
- **Row O3 reads the screen through an SVG print of the sheet and the editor's tick variable;
  ASE-L's own tick is read in the look only** (`logs/p5_l1.log`), not by a row.
- An entry of a context menu that opens a sheet through `open_sub_schematic` is not marked.
- M3, L2 (the same bench under two names): papers only, as asked.
