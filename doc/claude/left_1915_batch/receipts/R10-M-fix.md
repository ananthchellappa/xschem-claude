# R10-M: four doors that said nothing or the wrong thing (issues 2059, 2060, 2061, 2062)

Item M of the tenth round of the batch of issue 1915. Builder's receipt, 9 December 2026, 09:21 to
10:42 (130 minutes given; waits on load: 300 seconds in all, five waits of 60 seconds before the
last fences, when the load average read 15.3; every start was made at 14 or below). Copy `/home/analog/g10m` (a linked
worktree, detached at `70c93099c`); nothing committed; probes, logs and the as-typed runs in
`/home/analog/gbs15/R10/M/`. All four issue numbers are used.

The cards (`/home/analog/gbs15/R10/chosen10.md`):
`two-menu-texts-name-a-key-that-does-another-job` -> `correct` (2059);
`png-and-pdf-export-into-a-folder-that-is-not-there-say-nothing` -> `say` (2060);
`simulate-button-with-no-terminal-program-says-a-raw-can-not-execute` -> `say` (2061);
`typed-setprop-of-a-value-with-a-stray-brace-is-dropped-without-a-word` -> `say` (2062).

## Procs and C functions changed or added (full names)

| file | changed | added |
|---|---|---|
| `src/xschem.tcl` | `build_widgets` (two `-accelerator` texts, two comments); `simulate` (one line after `sim_compose_report $compose`) | `simulate_no_terminal` |
| `src/action_registry.tcl` | comments only, in and before `menukeys::engine_for`, `menukeys::action_of`, `menukeys::not_its_key` | `export_refused` (after `export_not_written`) |
| `src/property_form.tcl` | none | `devlim::not_taken` (after `devlim::clamp_edit`) |
| `src/draw.c` | `print_image()` | |
| `src/psprint.c` | `ps_draw()` (its prolog) | |
| `src/editprop.c` | none | `devlim_not_taken()` (after `devlim_clamp()`) |
| `src/scheduler.c` | `xschem_cmds_s()`, arm `setprop`, branch `instance` (one question before anything is written); the arm's help comment | |
| `src/xschem.h` | | the prototype of `devlim_not_taken()` |
| `src/startup_quiz_bank.tcl` | | four questions, before the section `This quiz` |
| `sky130A/xschem_libs/sky130_fd_pr/sky130_res.tcl` | one comment (what `xschem setprop` does with a count) | |
| `tests/run_regression.tcl` | | four entries in `hcases` and in `dcases`, before `test_no_untitled_litter` |
| `tests/headless/test_sky130_res_series.tcl` | row RS16b (a parameter name is not taken and the command raises) | |
| `doc/claude/issues/2003-*.md` | Open 6 and 7 point at issue 2059 | |

Changed once more in the last pass (`## Last pass`): `simulate_no_terminal` alone (the look is
made from the netlist folder).

Changed again in the repair pass (`## Repair pass`): `simulate_no_terminal` (src/xschem.tcl),
`export_refused` (src/action_registry.tcl), `devlim::not_taken` (src/property_form.tcl); no C
function; the question's wording in `src/startup_quiz_bank.tcl` (`setprop-count-not-taken`).

New suites: `tests/headless/test_two_menu_texts_name_their_own_key_2059.tcl`,
`test_png_pdf_export_no_folder_said_2060.tcl`, `test_simulate_no_terminal_said_2061.tcl`,
`test_setprop_not_taken_said_2062.tcl`. New issue files: `doc/claude/issues/2059-*.md` to `2062-*.md`.

## What is built

### "Today", measured first on the unrepaired code

The unrepaired code is this copy before the first change: its Tcl kept as
`/home/analog/gbs15/R10/M/pre_src/` and its binary as `/home/analog/gbs15/R10/M/p1/xschem`; every
"before" run is `XSCHEM=.../p1/xschem XSCHEM_SHAREDIR=.../pre_src tests/headless/run_suites.sh ...`
(for the user's form of `src/cadence_style_rc` the kept Tcl was given its `../utils` by a link in
my folder).

- 2059: as the card says. The four entries read `Shift-L`, `P`, `Shift+L`, `P` with no settings
  and in the user's form (rows M1 and U1 before).
- 2060: as the card says, and wider: the print keys `*` and Ctrl+`*`, `Hierarchical PDF/PS
  Export` and the typed `xschem print pdf` were silent too (rows K1, K3, T2 before). The status
  line went on showing the selection's line.
- 2061: as the card says (row T1b before: a box with no title, `Can not execute '... -e {ngspice
  -i "..." -a || sh}': ensure it is available on the system. Error: couldn't execute ...`).
- 2062: THE CARD'S "nothing said" HOLDS ONLY WITHOUT A COMMAND WINDOW. The cause: the resistors'
  rule (`sky130_res_limits`, a `count` rule of the limits, registered when `sky130_res.tcl` is
  loaded at the first netlist) makes `devlim::clamp_edit`, called by the command after it has
  written, put a value that is no number back to what the token held, or to 1 where it held
  nothing. In a script and without a display nothing was said. Typed in the Command window (the
  user's form, row C1 before and the first as-typed run of card M4) a note-coloured line stood
  under the typed one, `warning: R6 (res_high_po_0p35): ns=3} must be a whole number >= 1; ns set
  to 1`, then the answer `R6`; the sheet got a star and an undo step that takes nothing back, and
  on a resistor with no `ns` of its own the attribute `ns=1` was added. The cure is confined:
  one question asked before the write (below), one new proc and one new C function.

### 2059: the two menu texts

`build_widgets`: Options > `Enable orthogonal wiring` is built with no key text; Tools > `Insert
polygon` with `Shift+P`. No key and no command is touched. The follower of issue 2003 needs no
change: `Insert polygon` now shows the key the table ships for its own job, so it is followed as
every entry is (rows M4 to M5d); `Enable orthogonal wiring` has no text and no job the menus
know, so it stays without one. Where each text comes from is said in the issue file.

### 2060: the look before the write

`export_refused {file {folder 0}}`: a picture is written into its file, so a file that is there
is asked about itself and the folder for a new name (the rule of `export_selection`); `folder` 1,
a file put in place by a rename, asks the folder alone, so a PDF or PostScript export still
takes the place of a file that cannot be written where the folder can (row D4: my first cut
refused that, the rule copied from the Selection entries; found on my own read and cured). A
name that is itself a folder takes no export (the repair pass, rows F1). `print_image()` asks it once it has its file,
`ps_draw()` in its prolog; on 1 the destination is forgotten (as after every print) and nothing
is drawn; `ps_draw()` answers 0, the answer of a cancelled file dialog, so `hier_psprint()` stops
at its prolog. The sentences are `export_not_written`'s, unchanged; on the standard error where
there is no display. `export_selection` itself is not touched.

### 2061: the Simulate door

`simulate` asks `simulate_no_terminal $sim($tool,$def,cmd) $cmd` after the command is composed
and before the callback, the wait mark, the `cd` and `execute`: 1 only when the command as the
setting writes it begins with `$terminal` and the first word of the composed command is on no
folder of `PATH` (read at every press: `auto_execok` remembers what it did not find) or, with a
folder in it, is no executable file, and that word is the first word of the terminal setting (an
empty setting names no program: the old words, row O3) and holds no `$` or `[` (the repair pass:
such a word is worked out only when the command is started; rows V1, V2). The box says what was
found: nothing on `PATH`, no such file, or a file that cannot be executed (rows T5, T6, T6b). Then: the two sentences on the standard error, a comment in
the session log, the box (`tk_messageBox`, as `execute` uses, with a title), -1. `execute` is not
touched: every other failure says what it said.

### 2062: the typed setprop

`xschem setprop instance <name> <tok> <val>` (not `allprops`) asks `devlim_not_taken()` before the
undo step: it builds the string the edit would write (`subst_token`) and asks `devlim::not_taken`,
which answers a sentence when the limits hold a rule of the kind `count` for that token, the
typed value is no number as `devlim::corrections` reads one there (`inf`, `nan` and a number
too large to hold are none: the repair pass, rows N6 and K7c), and `devlim::corrections` would
correct it; the command then raises the sentence. Nothing is written, so the sheet, its
modified mark and the undo list are as they were. A rule that fails is "taken": an error inside
the question does not stop the command.

A defect of my own second cut, caught by the family and cured: when the as-typed run showed that
an attribute that is not set was given `ns=1`, I widened the question to "no number, and the
limits would correct it", and read "number" without the provider's unit. `test_device_limits`
(rows SP) then died on `xschem setprop instance M1 w 0.05u`, a size written with its unit, which
must be corrected to the minimum as before. The question is now tied to the kind `count`, the only
kind that corrects what is no number; row K9 of the suite holds a size with a unit, K9b a size
that is no number (taken as typed, as before).

### The rows, and how each was seen red

Each suite was run on the unrepaired code as said above, on the arms where its rows run; logs
`/home/analog/gbs15/R10/M/fam/g2before.*`, verdict lines in `fam/g2before.verdicts.txt`.

| suite | arm | before | after | red rows before |
|---|---|---|---|---|
| `two_menu_texts_name_their_own_key_2059` | no display | ALL PASS (3 checks) | ALL PASS (3 checks) | none (guards only: the menus need a display) |
| `two_menu_texts_name_their_own_key_2059` | display | 9 FAILED (7 passed) | ALL PASS (16 checks) | M1 M1b M4 M5 M5b M5c M5d U1 U1b |
| `two_menu_texts_name_their_own_key_2059` | display, `--logdir` | 9 FAILED (7 passed) | ALL PASS (16 checks) | M1 M1b M4 M5 M5b M5c M5d U1 U1b |
| `png_pdf_export_no_folder_said_2060` | no display | 6 FAILED (5 passed) | ALL PASS (11 checks) | D1.pdf D1.ps D3 D3b T2 T4 (the group stopped: `export_refused` is not there) |
| `png_pdf_export_no_folder_said_2060` | display | 12 FAILED (11 passed) | ALL PASS (23 checks) | D1.pdf D1.ps D3 D3b G1 G3 G4 K1.star K1.ctrl-star K3 T2 T4 (the group stopped: `export_refused` is not there) |
| `png_pdf_export_no_folder_said_2060` | display, `--logdir` | 13 FAILED (12 passed) | ALL PASS (25 checks) | D1.pdf D1.ps D3 D3b G1 G3 G4 K1.star K1.ctrl-star K3 L1 T2 T4 (the group stopped: `export_refused` is not there) |
| `simulate_no_terminal_said_2061` | no display | 3 FAILED (12 passed) | ALL PASS (15 checks) | T1 T4 T5 |
| `simulate_no_terminal_said_2061` | display | 4 FAILED (13 passed) | ALL PASS (17 checks) | T1 T1b T4 T5 |
| `simulate_no_terminal_said_2061` | display, `--logdir` | 5 FAILED (14 passed) | ALL PASS (19 checks) | T1 T1b T4 T5 L1 |
| `setprop_not_taken_said_2062` | no display | 9 FAILED (14 passed) | ALL PASS (23 checks) | N1 N1b N2 N3 N4 N5 K7b S1 S2 |
| `setprop_not_taken_said_2062` | display | 10 FAILED (14 passed) | ALL PASS (24 checks) | N1 N1b N2 N3 N4 N5 K7b C1 S1 S2 |
| `setprop_not_taken_said_2062` | display, `--logdir` | 11 FAILED (14 passed) | ALL PASS (25 checks) | N1 N1b N2 N3 N4 N5 K7b C2 C1 S1 S2 |

Rows that are guards (green before and after, they hold what must stay): 2059 A1 to A3, M2, M3;
2060 D2, D2b, D4, G2, G3b, K2, T1, T3, L2; 2061 T0, T2, T3, W1 to W3, O1, O1b, O2, O3, L2; 2062 B0 to
B1b, K1 to K9b without K7b.

No row waits a fixed time as a proof: the runs a press starts are awaited with a bounded poll
(`ended`, 30 s), the menus' idle moment likewise (`idle_done`). No poll of these suites records
what it did from a timer callback.

### The user's form (cards run AS TYPED)

`/home/analog/gbs15/R10/M/reh/typed.sh` (after item J's): the card's terminal lines, verbatim, run
by a shell whose HOME is a throwaway copy of the user's settings (`/home/analog/gbs15/R9/C/reh/home0`,
the Tip of the day on, `set num_threads=2` in its `.spiceinit`), off screen on a private display
with openbox at 1366x768; nothing is added to the start line (the steps are sourced from the
HOME's `~/.xschem/colors`); the simulator is the copy `/home/analog/gbs15/R9/simbin/ngspice`. Steps:
`reh/sc/cards.tcl`; the lines typed: `reh/typed/lines_M1.txt` to `lines_M4.txt` and `lines_O5.txt`;
one start per card (`reh/chain.sh`): logs `reh/logs/typed_M1.txt` to `typed_M4.txt`, `typed_C1.txt`
to `typed_C5.txt`, `typed_O1.txt` to `typed_O4.txt`, `typed_O6.txt`, `xschem_typed_O5.out`; earlier
runs at 1920x1080 (`typed_M2w.txt`, `typed_M3w.txt`) and with the Tip of the day left up
(`typed_M3t.txt`).
Each log ends with what the run left: no recent list before or after, in `~/.xschem` the window's
place alone (`geometry`), the copies of the benches equal to the tree's, nothing new in the tree
(its `git status` of `sky130A` shows my comment in `sky130_res.tcl` and nothing else), no autosave
file, no `untitled` or `plot` file at the tree's root.

What the runs showed beyond the suites:

- 1366x768 and 1920x1080, the user's saved main window (1307x1040): THE STATUS LINE IS BELOW THE
  SCREEN'S EDGE (by 352 and by 40 pixels). The export's sentence is read in the Command window,
  which Alt+F5 brings to the front (`.ciw` in front, its log pane on the screen). The Simulate
  box and the setprop's sentence do not depend on the status line.
- The Simulate box: `357x362+527+406` on 1366x768 and `357x362+1081+419` on 1920x1080, `OK` in
  view on both, in front of every window, the Tip of the day included (stack order read with the
  box up), the grab on the box.
- The file dialog of an export: `827x373`, `OK` and `Cancel` in view on both screens.
- A name typed with `~` in the file dialog is not expanded (finding F1).

### States beside the item that were driven

- Export: with a device selected (kept), with the grid on (kept), the sheet's modified mark
  (kept); a folder that cannot be written (new name, and a file that is there); the next press
  after a refusal (asks again, writes); the print keys; the hierarchy's export; the typed words;
  no display (the standard error). Not driven: twenty tabs, a second window, a full disk,
  something in hand (the refusal returns before anything is drawn or changed; an export that is
  not refused is as before).
- Simulate: a second press; a terminal setting of several words; one with a folder; the program
  installed after a refusal and taken away again; another terminal; another simulator; a missing
  simulator; a command that names the terminal by its own name; no display; the Tip of the day
  up; a Quit after a refusal asks nothing about a run (no run is noted). Not driven: a second
  tab or window (the mark of the button is per window and is not set by a refusal), Windows.
- Setprop: before the first netlist; an attribute that holds a value, and one that is not set;
  `-fast` and `-fastundo`; typed twice; an edit made before (the undo list); typed in the Command
  window; a script; a session log given again; a device with no rule; an attribute the rule does
  not name; an instance that is not there. Not driven: a read-only sheet (the command's own
  refusal comes first, as before), a block one level down (the same code).

### An older file

A session log written before this change that holds `xschem setprop instance RD2 ns "3}"` as a
command (it was answered as done): given again with Tools > `Replay action log...` it now stops
at that line and says `# replay STOPPED in {<file>}: xschem setprop: the value was not taken. ...`;
the lines before it are applied (row S2; before: the replay ran through, and the sheet did not
hold what the line asks). Logs with exports: a refused export of an older log is the pick's own
words (`xschem print png_view`), which given again asks for a file, as before.

### Tip-of-the-day questions

Four, before the section `This quiz`: `menu-polygon-key` (mc, a new topic `Menu key texts`),
`export-no-folder-said` (tf, false; topic `Image export`, which held one), `simulate-no-terminal`
(mc, a new topic `Simulate button`), `setprop-count-not-taken` (tf, false; topic `Scripts`, which
held one). No true statement is added, so the share of false ones does not fall. No existing
question was made wrong (`test_startup_quiz` on both arms).

### What changed that nobody asked for

Against the unrepaired Tcl and binary; each is in a confirm card or a Limit of its issue file.

1. A refused export and a refused Simulate press are in the session log as ONE COMMENT, not as the
   pick's own words (confirm card C3).
2. The look is at the two writers, so the print keys, `Hierarchical PDF/PS Export`, `PDF/PS
   Export Full` and the typed `xschem print png|pdf|ps|eps` and `xschem hier_psprint <file>` say
   it too (C4). Driven: the two entries, the two keys, the hierarchy's entry, the typed `pdf`;
   read in the code: `PDF/PS Export Full`, `eps`.
3. A PDF or PostScript export onto a file that is there, in a folder that cannot be written, is
   now refused and said; before it wrote nothing without a word (same file on disk). A PNG export
   onto a file that cannot be written is said (before: nothing written, nothing said).
4. The setprop RAISES (C1): row RS16b of `test_sky130_res_series` had to catch it. No undo step
   and no modified mark are made for a value that is not taken, and `ns=1` is no longer added to
   an instance that has no `ns` (C2).
5. Simulate's check holds for the simulate key and a typed `xschem simulate` too; the box names
   three ways on, the card named two (C5). Without a display the standard error holds the two
   sentences in place of `Proc execute error: ...`, and `Simulation started: execution ID: -1` is
   no longer printed for such a press.
6. Comments: the follower's three comments name issue 2059; the resistor library's comment and
   the help comment of `setprop` say what the command does now.

### What was run (one suite at a time, `nice -n 15 ionice -c 3`, `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh`)

- The item's four suites, after: every one PASS on the three arms (the counts are in the table
  above; the 2059 suite was run once more on the three arms, and on the unrepaired code, after
  it was given a named sheet: `fam/f9.verdicts.txt`, `fam/f9before.verdicts.txt`, the same counts;
  the 2061 suite likewise after its last row O3 and the line that leaves an empty terminal
  setting to the old words, with `sim_plain_run`, `quit_asks_again_1998`, `ase_simreg_0931` and
  `startup_quiz` after it: `fam/f10.verdicts.txt`, `fam/f10before.verdicts.txt`, all PASS; the
  cards M3, C3 and C5 were run as typed once more on that code; the 2060 suite after rows D4 and
  G4 and the rule for a file put in place by a rename, with `export_view_and_selection_2004`,
  `svg_export_fail_1614` and `hier_pdf_links_1333` on the three arms: `fam/f12.verdicts.txt`,
  `fam/f12before.verdicts.txt`, all PASS; the fences after that: `fam/f13.verdicts.txt`).
- The family and the fences, without a display: `menu_keys_follow_table_2003` PASS (33 checks); `alt2_new_tab_and_menu_keys_1981` PASS (6 checks); `export_view_and_selection_2004` PASS (30 checks); `svg_export_fail_1614` PASS (8 checks); `hier_pdf_links_1333` PASS (89 checks); `shape_setprop_log` NOVERDICT; `netlist_unworked_line_said_1989` PASS (19 checks); `netlist_lacks_said_at_run_end_2011` PASS (4 checks); `sky130_res_series` PASS (23 checks); `device_limits` PASS (31 checks); `sky130_geometry_guards` PASS; `sky130_geometry_cleanup` PASS; `sim_plain_run` PASS (54 checks, 0 skipped); `quit_asks_again_1998` PASS (11 checks); `netlist_case_collision` PASS (40 checks); `selflog_grep_guard` PASS (391 checks); `toggle_editmode_log` NOVERDICT; `replay_door_1619` PASS (63 checks); `ase_simreg_0931` PASS (118 checks); `ciw` NORESULT (exit 0 — binary never reported); `startup_guard_0663` PASS (23 checks); `input_line_inject_1352` PASS (13 checks); `preview_name_inject_1601` PASS (20 checks); `ciw_actionlog_output` PASS (25 checks); `select_log_1620` PASS (31 checks); `issue_stamp` PASS (102 checks); `home_isolation` PASS (123 checks); `startup_quiz` PASS (505 checks); `ase_saved_results_1705` PASS (79 checks); `registered_banner_1626` PASS (10 checks); `ase_simchoice_1395` PASS (31 checks); `fluid_capture_1817` PASS; `no_untitled_litter` PASS (21 checks).
- The same with a display: `menu_keys_follow_table_2003` PASS (54 checks); `alt2_new_tab_and_menu_keys_1981` PASS (41 checks); `export_view_and_selection_2004` PASS (73 checks); `svg_export_fail_1614` PASS (8 checks); `hier_pdf_links_1333` PASS (89 checks); `shape_setprop_log` PASS; `netlist_unworked_line_said_1989` PASS (26 checks); `netlist_lacks_said_at_run_end_2011` PASS (15 checks); `sky130_res_series` PASS (34 checks); `device_limits` PASS (43 checks); `sky130_geometry_guards` PASS; `sky130_geometry_cleanup` PASS; `sim_plain_run` PASS (54 checks, 0 skipped); `quit_asks_again_1998` PASS (34 checks); `netlist_case_collision` PASS (41 checks); `selflog_grep_guard` PASS (391 checks); `toggle_editmode_log` PASS; `replay_door_1619` PASS (65 checks); `ase_simreg_0931` PASS (118 checks); `ciw` NORESULT (exit 0 — binary never reported); `startup_guard_0663` PASS (23 checks); `input_line_inject_1352` PASS (58 checks); `preview_name_inject_1601` PASS (38 checks); `ciw_actionlog_output` PASS (25 checks); `select_log_1620` PASS (34 checks); `issue_stamp` PASS (102 checks); `home_isolation` PASS (123 checks); `startup_quiz` PASS (590 checks); `ase_saved_results_1705` PASS (92 checks); `registered_banner_1626` PASS (10 checks); `ase_simchoice_1395` PASS (31 checks); `fluid_capture_1817` PASS; `no_untitled_litter` PASS (21 checks).
- The family with a display and `--logdir` (the arm of the full regression's display lane): `menu_keys_follow_table_2003` PASS (54 checks); `alt2_new_tab_and_menu_keys_1981` PASS (41 checks); `export_view_and_selection_2004` PASS (73 checks); `svg_export_fail_1614` PASS (8 checks); `hier_pdf_links_1333` PASS (89 checks); `shape_setprop_log` PASS; `netlist_unworked_line_said_1989` PASS (26 checks); `netlist_lacks_said_at_run_end_2011` PASS (15 checks); `sky130_res_series` PASS (34 checks); `device_limits` PASS (43 checks); `sky130_geometry_guards` PASS; `sky130_geometry_cleanup` PASS; `sim_plain_run` PASS (54 checks, 0 skipped); `quit_asks_again_1998` PASS (34 checks); `netlist_case_collision` PASS (41 checks); `selflog_grep_guard` PASS (395 checks); `toggle_editmode_log` PASS; `replay_door_1619` PASS (65 checks).
- Not PASS: `shape_setprop_log` and `toggle_editmode_log` without a display (each skips itself:
  `RESULT: SKIP (no Tk)`); `ciw` on both arms (`NORESULT`: it is not registered and wants a start
  of its own; the same on the unrepaired code, `logs/test_ciw_before.log`).
- Verdict lines: `/home/analog/gbs15/R10/M/fam/g2.verdicts.txt`, `fam/g2before.verdicts.txt`; logs beside them.

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10m`: `terminators: 2`, `hcases: 343
entries ... dups=0`, `dcases: 285 entries ... dups=0`, `quiz: complete=1 questions=308 dups=`.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

### Files changed (`git status --short`)

```
 M doc/claude/issues/2003-a-menu-entry-shows-the-key-moved-in-the-editors-key-table.md
 M sky130A/xschem_libs/sky130_fd_pr/sky130_res.tcl
 M src/action_registry.tcl
 M src/draw.c
 M src/editprop.c
 M src/property_form.tcl
 M src/psprint.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_sky130_res_series.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2059-two-menu-texts-named-a-key-that-does-another-job.md
?? doc/claude/issues/2060-png-and-pdf-export-into-a-folder-that-is-not-there-say-so.md
?? doc/claude/issues/2061-the-simulate-button-with-no-terminal-program-names-the-way-out.md
?? doc/claude/issues/2062-a-typed-setprop-whose-value-is-not-taken-says-so.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R10-M-fix.md
?? tests/headless/test_png_pdf_export_no_folder_said_2060.tcl
?? tests/headless/test_setprop_not_taken_said_2062.tcl
?? tests/headless/test_simulate_no_terminal_said_2061.tcl
?? tests/headless/test_two_menu_texts_name_their_own_key_2059.tcl
```

### Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several items meet in that file)

- A row that reads what a command ANSWERS must hold with the session log on: in a suite run
  with `--logdir`, `xschem setprop instance ...` answers the empty string (finding F3); the rows
  of the 2062 suite expect what the arm gives (`done`). And a finding seen in a suite is run as
  typed before it becomes a card: this one did not show in the user's form.
- A row about the session log presses the entry through the menu (`$m invoke $i`), not through
  its `-command`: the wrapper that writes the pick's line is on the menu.
- "Is it a number" has to be asked as the rule asks it: a size is written with its unit in some
  PDKs (`0.05u`). A question added beside `devlim::corrections` is tied to the rule's kind, not
  to a reading of its own.
- A program a suite needs absent is a name of the suite's own, not a program the machine
  happens to lack; `auto_execok` remembers what it did not find, so a row that installs a
  stand-in asks `PATH` itself.

## Gaps I know of

- Not built, by the brief's limits: the other terminal doors (F2), the start line's print (F5),
  the `~` of the file dialog (F1), the numbers the rule corrects to the same value (F6).
- `PDF/PS Export Full` and the typed `eps` were not driven, only read (they call `ps_draw()`).
- The Simulate box was measured as `tk_messageBox` draws it on Tk's own dialog under openbox; the
  user's Windows X server draws its own frame: a look of the user's (card M3).
- No full regression (the driver's). The suites that read other files as text and were not run:
  none that I know names a proc I added; `test_ase_saved_results_1705` (SVR-D1) and
  `test_registered_banner_1626` pass.
- A defect card O3 was written for finding F3 and withdrawn in the first pass: its steps, run as
  typed, showed the name where the card said nothing would show. The reader found where it does
  show in the user's form (a script not run from the Command window): defect card O10 of the
  repair pass.
- `test_ciw` (not registered; it wants a start of its own) gives no result under
  `run_suites.sh`, on the unrepaired code too (`logs/test_ciw_before.log`).

## Findings

### F1 LOW (older, beside 2060, not cured): the export's file dialog does not take `~`

A name typed as `~/r10try_m/t.png` in the file dialog of an export is read as a folder called `~`
under the folder xschem was started in. Before this item: nothing written, nothing said. Now:
`Nothing was written: the folder /home/analog/g10m/~/r10try_m is not there. Export again and choose
another folder (export)` (`reh/logs/typed_M2w.txt`, step 7). Defect card O1.

### F2 LOW (older, beside 2061, a sibling not cured): the other doors that start the terminal

Simulation > `Shell [simulation path]` with no terminal program: a box with a blank title, `Can
not execute 'xterm': ensure it is available on the system. Error: couldn't execute "xterm": no
such file or directory` (`reh/logs/typed_M3.txt`, step 5). The same code is behind a tab's `Open
circuit dir. term.` and `Open sim. dir. term.` (`tab_ctx_cmd`, `get_shell`), and the Waves button
where its viewer's command begins with `$terminal`. The card names the Simulate button. Defect
card O2.

### F3 LOW (older, beside 2062, seen in the suites only): the answer of `xschem setprop instance` is empty in a `--script` session with the session log on

`test_setprop_not_taken_said_2062` run with `--logdir` (a display, the session log on, the suite
given with `--script`): `catch {xschem setprop instance RD2 ns 5} r` leaves `r` empty where the
other arms give `RD2`, on the unrepaired code and after (`logs/s2062_logdir_before.log`: `{0 {}}`).
NOT seen in the user's form by me: a file given with `source` in the Command window gets the
name (`reh/logs/typed_O3.txt`, `typed_O3b.txt`: `answer=<R5>`), and a line typed there shows it.
The second reader found where it does show there (his F9): a script that is not run from the
Command window (a timer, a file read at the start). Defect card O10 of the repair pass, run as
typed (`reh/logs/typed_RO10.txt`: `<>` from a timer, `R5` typed). The suite's rows expect what
the arm gives (`done`). Why the answer is lost there was not looked for.

### F4 LOW (older, the status line's rule): the held short sentence stays over an export that then worked

After a refused export the status line holds `Nothing was written: the folder is not there
(export)` until the pointer moves in the sheet; an export that writes right after it, from the
menu, does not take it down (`reh/logs/typed_M2w.txt`, step 2). The same for `SVG Export` and the
Selection entries since the ninth round. Defect card O4.

### F5 LOW (older, in the card's own "Today"): the start line's print into a folder that is not there

`xschem --nogui -q --pdf --plotfile <folder that is not there>/x.pdf <sheet>`: exit 0, nothing
written, nothing said, before and after (`logs/cl_pdf.after.log`, `logs/cl_pdf.before.log`; `--svg`
the same). The look is asked there too, but `export_refused` is not yet a command when that print
is made.

### F6 LOW (older, a neighbour of 2062 left as it was): a number corrected to the value the attribute holds

`xschem setprop instance RD2 ns 0` on `ns=1` (and a width below the minimum on a device at the
minimum) changes nothing, answers the instance's name, and says the rule's warning in the Command
window only (row K3 holds the correction). Left: the user's ruling of November is that a number
past a limit is corrected with a warning. Defect card O6.

### F7 LOW (older, the bench's): the editor's own Simulate of an ASE-L bench has no model library

With `Ngspice batch` chosen, Simulate on the copy of `tb_bandgap` starts ngspice, and its `View
data` window says `Failed: ngspice -b -r .../tb_bandgap.raw .../tb_bandgap.spice ... Error: unknown
subckt: x1.xq1 ... sky130_fd_pr__pnp_05v5_w0p68l0p68` (`reh/logs/typed_M3w.txt`, step 4): the
bench carries no corner, ASE-L adds the models. Not a finding against this item; card M3 says it.

### F8 LOW (older, the stock key set only): a shape begun by its key and dropped with Escape leaves the sheet marked as edited

With no settings, Shift+P in the sheet begins a polygon at the pointer; Escape drops it, nothing
is drawn, and the sheet's modified mark has gone from 0 to 1 (the suite's note line, on the
unrepaired code and after: `logs/s2059_direct_before.log`, `logs/s2059_direct_after.log`). Not in
the user's form: there the key only arms the shape for its first click, and the as-typed run of
card M1 ends with `modified=0`. Met through this item's own row M3; the 2059 suite therefore works
on a named sheet in its own scratch folder, so that no autosave file can land beside an untitled
sheet in the folder xschem was started in (`test_no_untitled_litter`).

## What the driver must decide

(Ruled on 9 December, `/home/analog/gbs15/R10/rulings10_M.md`: C1 stays a raise; the points
built after it are in `## Repair pass`.)

1. C1: the setprop raises (a script stops; an older session log with such a line stops its
   replay). The other way is an answer without an error.
2. C3: the session log's comment for a refused export and a refused Simulate press; the
   Selection entries and `SVG Export` still log the pick's words (not touched).
3. F3: in a `--script` session with the session log on the command's answer is empty (older,
   LOW, seen in the suites only, not in the user's form): a look of its own, or leave.
4. Row RS16b of `test_sky130_res_series` was changed with the behaviour (the only existing row
   that had to change).

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify10_M.md`: 1 HIGH and 2 LOW made by the
item, 1 MEDIUM = decision C1, papers, 4 older) and the rulings `/home/analog/gbs15/R10/rulings10_M.md`,
9 December, 11:27 to 11:55 (60 minutes given; waits on load: none: the load was read before every start and was 14 or below each time). Tcl and papers only: no
C function changed and nothing was built, so the first cut's binary is this copy's binary (kept
as `/home/analog/gbs15/R10/M/p2/xschem`); the first cut's Tcl is `/home/analog/gbs15/R10/M/p1_src`,
and every new row was seen red with `XSCHEM=.../p2/xschem XSCHEM_SHAREDIR=.../p1_src` on the three
arms (`fam/r2first.verdicts.txt`). The reader's probes were copied into `M/rp/` and run again as
they are. Nothing committed; `snap.sh M 2` taken.

- **RP1 (the reader's F1, HIGH, made by the first cut).** A terminal setting whose first word
  holds a `$` or a `[` (`{$::myt}`, `{$env(MYTERM)}`, `{[file join ...]}`) is no longer asked by
  `simulate_no_terminal`: it goes on to `execute`, as before the round. Cause: the command is
  substituted a second time when it is started, and the question read that word as a file's
  name. Rows of `test_simulate_no_terminal_said_2061`, red on the first cut (the box came and
  nothing started): `V1.variable`, `V1.env-variable`, `V1.bracket`, `V1.bracket-set` (the
  stand-in terminal IS started with the simulator's command, the answer is the run's id, no box,
  nothing on the standard error) and `V2` (such a setting that names a missing program says the
  old words). The reader's `p3_simulate.tcl` on the repair (`rp/p3.repair.txt`): `FP6b`, `FP6c`,
  `FP6d`, `FP6d2` run as on Before; every other false-positive row as on Before (a later folder
  of `PATH`, a link, a full path, arguments, a path with a space, `env FOO=1 myterm`, a trailing
  slash, `PATH` changed during the session); the refusals `RF1`, `RF5`, `RF6` and the three ways
  on as on the first cut. Issue 2061's Limits say it.
- **RP2 (F5, LOW, the words).** The box says what was found. A plain name on no folder of
  `PATH`: the sentence of the first cut, word for word (`... was not found in any folder of
  PATH.` ... `or install 'xterm', or name ...`). A name with a folder that is not there: `... the
  terminal program '<path>' is not there.` A file that is there and cannot be executed: `... the
  terminal program 'x' is there (<path>) and cannot be executed.` (named with its folder: `...
  '<path>' is there and cannot be executed.`). In the last three the box does not say to install
  the program and does not speak of `PATH`. Rows, red on the first cut: `T5` (the reader's
  `RF4`; its expectation was the first cut's words), `T6` (`RF3`), `T6b` (`RF3b`). The session
  log's comment follows (`... was not found`, `... is not there`, `... is there and cannot be
  executed`). The Limit of issue 2061 now says what the product does: a program WITH the execute
  bit that cannot run is started and fails as before.
- **RP3 (F3, LOW).** `devlim::not_taken` calls a number what `devlim::corrections` can read as
  one: `inf`, `nan` and `1e400` are no number (the same `catch {expr {round($t)}}`). Rows of
  `test_setprop_not_taken_said_2062`, red on the first cut: `N6` (the three values on a count
  that holds 2: raised, the count and the modified mark as they were) and `K7c` (`inf` on a
  count that is not set: raised, `ns=1` not added). The reader's `p1_family.tcl` on the repair
  (`rp/p1.repair.txt`, 297 lines): six lines differ from the first cut, `inf`, `nan`, `1e400` on
  `RD2` and on `RN3` (raised; the attribute string, the modified mark and the undo position as
  they were); every other line is the same, K9's size with its unit and every value that was
  taken or corrected among them.
- **RP4 (F4, the first kind).** ONE test in `export_refused`: a name that is a folder takes no
  export; the sentence is `export_not_written`'s own (`Nothing was written: dir.pdf cannot be
  written in <folder>. Export again and choose another folder (export)`, the status line's
  `Nothing was written: the file cannot be written there (export)`). Rows of
  `test_png_pdf_export_no_folder_said_2060`, red on the first cut: `F1.pdf`, `F1.ps` (both arms:
  a file of a temporary name was put inside the folder) and `F1.png` (a display: nothing said);
  each reads the folder's content and its parent's listing. The reader's `p2_export.tcl` on the
  repair (`rp/p2.repair.txt`, 71 rows): the three rows `R5.dir_in_place.*` are refused and said
  with nothing on the disk; four rows differ in a PDF's bytes alone (its date); the rest is the
  same line for line. The other kinds (a dangling link, a link a PDF replaces, a brace in a
  PDF's name) are not built: defect card O7, and a Limit of issue 2060.
- **RP5 (papers, cards).** The function is `xschem_cmds_s()` (the table at the top, the Join
  section). Card M4 has no netlist step any more and says why (in the user's form the count
  rule stands from the start: `reh/logs/typed_RM4.txt` reads it before anything else); issue
  2062's first paragraph, first Limit and Open 3 say the same; the quiz question's `why` too.
  Confirm C1 says what the reader measured (a file given with `source`; an older session log;
  a newer one). Confirm C2 follows RP3. New defect cards O7 (F4's other kinds), O8 (F7), O9
  (F8), O10 (F9); O6 lost its netlist step.

Cards run AS TYPED again at 1366x768 in a throwaway HOME, one start each (`reh/chain2.sh`): Look
M3 (`typed_M3.txt`; its words are the first cut's), Look M4 (`typed_RM4.txt`), Confirm C1
(`typed_RC1.txt`), Confirm C2 (`typed_RC2.txt`), Defect O6 (`typed_RO6.txt`), O7 (`typed_RO7.txt`),
O8 (`typed_RO8.txt`), O9 (`typed_RO9.txt`), O10 (`typed_RO10.txt`).

What was run after the last change (one suite at a time, niced, the load read before each):
| suite | arm | first cut | repair | red rows on the first cut |
|---|---|---|---|---|
| `two_menu_texts_name_their_own_key_2059` | no display | not run (no row of this suite changed) | ALL PASS (3 checks) | - |
| `two_menu_texts_name_their_own_key_2059` | display | not run (no row of this suite changed) | ALL PASS (16 checks) | - |
| `two_menu_texts_name_their_own_key_2059` | display, `--logdir` | not run (no row of this suite changed) | ALL PASS (16 checks) | - |
| `png_pdf_export_no_folder_said_2060` | no display | 2 FAILED (11 passed) | ALL PASS (13 checks) | F1.pdf F1.ps |
| `png_pdf_export_no_folder_said_2060` | display | 3 FAILED (23 passed) | ALL PASS (26 checks) | F1.pdf F1.ps F1.png |
| `png_pdf_export_no_folder_said_2060` | display, `--logdir` | 3 FAILED (25 passed) | ALL PASS (28 checks) | F1.pdf F1.ps F1.png |
| `simulate_no_terminal_said_2061` | no display | 8 FAILED (14 passed) | ALL PASS (22 checks) | T5 T6 T6b V1.variable V1.env-variable V1.bracket V1.bracket-set V2 |
| `simulate_no_terminal_said_2061` | display | 8 FAILED (16 passed) | ALL PASS (24 checks) | T5 T6 T6b V1.variable V1.env-variable V1.bracket V1.bracket-set V2 |
| `simulate_no_terminal_said_2061` | display, `--logdir` | 8 FAILED (18 passed) | ALL PASS (26 checks) | T5 T6 T6b V1.variable V1.env-variable V1.bracket V1.bracket-set V2 |
| `setprop_not_taken_said_2062` | no display | 2 FAILED (23 passed) | ALL PASS (25 checks) | N6 K7c |
| `setprop_not_taken_said_2062` | display | 2 FAILED (24 passed) | ALL PASS (26 checks) | N6 K7c |
| `setprop_not_taken_said_2062` | display, `--logdir` | 2 FAILED (25 passed) | ALL PASS (27 checks) | N6 K7c |

- The family, the text-scanning suites and the fences, without a display: `menu_keys_follow_table_2003` PASS (33 checks); `alt2_new_tab_and_menu_keys_1981` PASS (6 checks); `export_view_and_selection_2004` PASS (30 checks); `svg_export_fail_1614` PASS (8 checks); `hier_pdf_links_1333` PASS (89 checks); `shape_setprop_log` NOVERDICT; `netlist_unworked_line_said_1989` PASS (19 checks); `netlist_lacks_said_at_run_end_2011` PASS (4 checks); `sky130_res_series` PASS (23 checks); `device_limits` PASS (31 checks); `sky130_geometry_guards` PASS; `sky130_geometry_cleanup` PASS; `sim_plain_run` PASS (54 checks, 0 skipped); `quit_asks_again_1998` PASS (11 checks); `netlist_case_collision` PASS (40 checks); `selflog_grep_guard` PASS (391 checks); `toggle_editmode_log` NOVERDICT; `replay_door_1619` PASS (63 checks); `ase_simreg_0931` PASS (118 checks); `startup_guard_0663` PASS (23 checks); `input_line_inject_1352` PASS (13 checks); `preview_name_inject_1601` PASS (20 checks); `ciw_actionlog_output` PASS (25 checks); `select_log_1620` PASS (31 checks); `issue_stamp` PASS (102 checks); `home_isolation` PASS (123 checks); `startup_quiz` PASS (505 checks); `ase_saved_results_1705` PASS (79 checks); `registered_banner_1626` PASS (10 checks); `ase_simchoice_1395` PASS (31 checks); `fluid_capture_1817` PASS; `no_untitled_litter` PASS (21 checks).
- The same with a display: `menu_keys_follow_table_2003` PASS (54 checks); `alt2_new_tab_and_menu_keys_1981` PASS (41 checks); `export_view_and_selection_2004` PASS (73 checks); `svg_export_fail_1614` PASS (8 checks); `hier_pdf_links_1333` PASS (89 checks); `shape_setprop_log` PASS; `netlist_unworked_line_said_1989` PASS (26 checks); `netlist_lacks_said_at_run_end_2011` PASS (15 checks); `sky130_res_series` PASS (34 checks); `device_limits` PASS (43 checks); `sky130_geometry_guards` PASS; `sky130_geometry_cleanup` PASS; `sim_plain_run` PASS (54 checks, 0 skipped); `quit_asks_again_1998` PASS (34 checks); `netlist_case_collision` PASS (41 checks); `selflog_grep_guard` PASS (391 checks); `toggle_editmode_log` PASS; `replay_door_1619` PASS (65 checks); `ase_simreg_0931` PASS (118 checks); `startup_guard_0663` PASS (23 checks); `input_line_inject_1352` PASS (58 checks); `preview_name_inject_1601` PASS (38 checks); `ciw_actionlog_output` PASS (25 checks); `select_log_1620` PASS (34 checks); `issue_stamp` PASS (102 checks); `home_isolation` PASS (123 checks); `startup_quiz` PASS (590 checks); `ase_saved_results_1705` PASS (92 checks); `registered_banner_1626` PASS (10 checks); `ase_simchoice_1395` PASS (31 checks); `fluid_capture_1817` PASS; `no_untitled_litter` PASS (21 checks).
- Not PASS: nogui `shape_setprop_log`: NOVERDICT; nogui `toggle_editmode_log`: NOVERDICT (each of these skips itself without Tk: `RESULT: SKIP (no Tk)`).
- Verdict lines: `/home/analog/gbs15/R10/M/fam/r3.verdicts.txt` (the repair), `fam/r2first.verdicts.txt` (the first cut); the reader's probes on the repair: `/home/analog/gbs15/R10/M/rp/p1.repair.txt`, `p2.repair.txt`, `p3.repair.txt`.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10m` and `tclsh tests/headless/issue_stamp.tcl`: as in the first pass (two terminators, no entry twice, the bank complete; `ISSUE-STAMP: ok (0 problems)`).

What I could not do: the third kind of the reader's F4 as typed (a PDF export onto a link): the
export's file dialog asks before it writes over a name that is there, my first run of card O7
waited at that question until its time limit (`exit=124`), and the step was taken out of the
card; it stays a sentence there that cites the reader's row. The property form's widgets for
F7 (the engine through `allprops`, as the reader did). No full regression (the driver's).

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify10_M2.md`: RP1 to RP5 hold, no HIGH)
and the rulings `/home/analog/gbs15/R10/rulings10_M2.md`, 9 December, 12:24 to 12:34 (25
minutes given; waits on load: 180 seconds in all, three waits of 60 seconds on a load of 14 or more). One product change, in `simulate_no_terminal`
(src/xschem.tcl), and papers; no C, nothing built; `snap.sh M 3` taken; nothing committed.

- **L1 (the closing read's F2, made by the first cut).** A terminal that lives in the netlist
  folder got the box and ran before the round: `simulate` starts the command after `cd
  $netlist_dir`, and the look was made from the folder xschem works in. The look is now made FROM
  the netlist folder without going there: a name with a folder that does not begin at the root,
  and a folder of `PATH` that does not, are joined to `[file join [pwd] $netlist_dir]` (three
  lines: `set from ...`, `set f [file join $from $prog]`, `set f [file join $from $d $prog]`). No
  `cd`, so xschem's working folder cannot differ after the look, whatever raises; `auto_execok`
  is not used at all (it remembers a name whatever folder it was asked from). Rows of
  `test_simulate_no_terminal_said_2061`: `X1` (`./s2061_simterm`, the stand-in in the netlist
  folder alone) and `X2` (the plain name with `.` first in `PATH`): the run starts, nothing is
  said, the working folder as it was; RED on the repair pass's state (its Tcl kept as
  `M/p3_src`: the box came), on the three arms (`fam/l1pass.verdicts.txt`,
  `fam/l2pass.verdicts.txt`). Guards, green on both: `X3` (a name with a folder that is in no
  such place: `is not there`) and `X4` (a name that is nowhere still gets the box). The reader's
  `p3r.tcl` on the last state (`rp/p3r.last.txt`): all 23 rows that ran on Before run the
  same, `FPX1` and `FPX2` among them (on the repair pass's state these two got the box); the
  other 18 rows are what they were on the repair pass (14 said, 2 raised, 2 silent).
- **L2, papers.** Issue 2061: the look's folder in "What it does now"; Limits: a dangling link
  on `PATH` (the words stand), and the settings of defect card O11. Card O10, step 2, says what
  else the Command window shows. New cards: Defect O11, Open O12 (never a netlist).

Run, one at a time: `test_simulate_no_terminal_said_2061` no display 26 checks, display 28,
`--logdir` 30, all PASS (on the repair pass's state: 2 FAILED on each arm, `X1` and `X2`);
`test_two_menu_texts_name_their_own_key_2059` 3 and 16, `test_png_pdf_export_no_folder_said_2060`
13 and 26, `test_setprop_not_taken_said_2062` 25 and 26, each PASS without and with a display
(`fam/l1.verdicts.txt`, `fam/l2.verdicts.txt`, `fam/l1pass.verdicts.txt`, `fam/l2pass.verdicts.txt`);
`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10m` and `tclsh
tests/headless/issue_stamp.tcl` clean. No verdict that is not PASS on the last state.

Cards run AS TYPED at 1366x768 in a throwaway HOME, one start each (`reh/chain3.sh`): O10
(`typed_RO10.txt`), O11 (`typed_LO11.txt`), O12 (`typed_LO12.txt`: no netlist was made; the
value was read, `u` pressed, the sheet left without saving).

## Cards

Every card works in a scratch folder `~/r10try_m`, made anew by the card's first terminal line;
no file of the tree is edited or saved; nothing is written into `~/.xschem` but the window's
place (`~/.xschem/geometry`, as after any start), and nothing into `~/.xschem/simulations` (a
card that netlists carries `--netlist_path`). "The root of the tree" is the folder xschem is
started from. EVERY CARD WAS RUN AS TYPED, one start per card, at 1366x768, in a throwaway HOME
with a copy of the user's settings, the Tip of the day on (`reh/chain.sh`, and `reh/chain2.sh`
for the cards the repair pass changed or added; the log is named at each card and ends with
what the run left: no recent list, the window's place alone in
`~/.xschem`, the copy of the bench equal to the tree's, nothing new in the tree). Keys were
checked against that copy of the settings: Alt+F5 brings the Command window to the front, `*`
(Shift+8) is the PDF/PS print key, Shift+P and Shift+L are where the key table ships them. Where
a path is typed into a file dialog it is written with `/home/analog`, the user's home folder.

### Look M1 (issue 2059): the two menu texts

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Open the Options menu: `Enable orthogonal wiring` shows no key beside it (it showed `Shift-L`).
3. Open the Tools menu: `Insert polygon` shows `Shift+P` (it showed `P`) and `Insert line` shows
   `Shift+L`. Open the Symbol menu: `Place symbol pin` shows `P`.
4. With the pointer in the sheet press Shift+P: the next click would start a polygon. Press
   Escape. Press Shift+L: the next click would start a line, and the tick of `Enable orthogonal
   wiring` is as it was. Press Escape.
5. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed: `reh/logs/typed_M1.txt` (the four texts `''`, `Shift+P`, `Shift+L`, `P`; after each key
a shape waits for its first click, after Escape nothing does; the sheet unmodified).

### Look M2 (issue 2060): `PNG Export` and `PDF/PS Export` into a folder that is not there

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. File > Image export > `PNG Export`. In the file dialog's name field type the whole path
   `/home/analog/r10try_m/nowhere/x.png` and press `OK`.
3. Press Alt+F5: the Command window comes to the front and holds, in red, `Nothing was written:
   the folder /home/analog/r10try_m/nowhere is not there. Export again and choose another folder
   (export)`. The status line says `Nothing was written: the folder is not there (export)`; in
   your saved window place it lies below the screen's edge.
4. File > Image export > `PNG Export` again: the dialog asks again. Type
   `/home/analog/r10try_m/x.png`, `OK`.
5. File > Image export > `PDF/PS Export`, the name `/home/analog/r10try_m/nowhere/x.pdf`, `OK`:
   the same sentence a second time in the Command window. The same entry again, the name
   `/home/analog/r10try_m/x.pdf`, `OK`.
6. In the second terminal: `ls ~/r10try_m` shows `tb_bandgap`, `x.pdf` and `x.png`, and no
   `nowhere`.
7. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed: `reh/logs/typed_M2.txt` (and `typed_M2w.txt` at 1920x1080): the sentence once per
refused export; `x.png` and `x.pdf` written (65746 and 18684 bytes in the last run).

### Look M3 (issue 2061): the Simulate button with no terminal program

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m/sim && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_m/sim`
   If the Tip of the day comes up, press its `Close`.
2. Press `Netlist` in the bar, then `Simulate`. A box titled `Simulate: no terminal program`
   says `Simulate started nothing: the simulator's command opens a terminal, and the terminal
   program 'xterm' was not found in any folder of PATH.` and, below, `Choose another simulator in
   Simulation > Configure simulators and tools (one whose command does not begin with $terminal),
   or install 'xterm', or name the terminal program you have with ... in your xschemrc.` Press
   `OK`.
3. Simulation > `Configure simulators and tools`: click the round button of the row `Ngspice
   batch`, then `Accept, no Save and Close` (nothing is written to your settings).
4. Press `Simulate` again: no box; ngspice is started. On this bench its `View data` window then
   says `Failed: ngspice -b -r ... unknown subckt ...`: the editor's own netlist of this bench
   names no model library (the bench is run from ASE-L); older, not this card's. Press the
   window's `Dismiss`.
5. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed: `reh/logs/typed_M3.txt` (the box `357x362+527+406`, `OK` in view; the button not marked,
no run under way, the simulator in use unchanged after step 2; no `simrc` in `~/.xschem` after
step 3), `typed_M3w.txt` (1920x1080), `typed_M3t.txt` (the Tip of the day left up: the box is
above it).

### Look M4 (issue 2062): a typed setprop whose value is not taken

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/test_res ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/test_res/schematic/test_res.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Press Alt+F5 and type in the Command window: `xschem setprop instance R6 ns "3}"` and Enter.
   Under the typed line, in red: `xschem setprop: the value was not taken. R6
   (res_high_po_0p35): ns=3} must be a whole number >= 1. ns is still not set and nothing was
   changed`. No answer line follows, and the title has no star. (Before: a line `warning: ... ns
   set to 1`, the answer `R6`, a star, and `ns=1` added to `R6`.) No netlist is needed first: in
   your workarea the count rule stands from the start, by the workarea's limits table; only
   with no workarea does it come with the first netlist of a sheet with such resistors.
3. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed (repair pass): `reh/logs/typed_RM4.txt` (before anything the rule stands: the providers
are `sky130_limits::spec sky130_res_limits`; the sentence in the error colour, `R6 ns=` empty,
`modified=0`; the session log: `# failed: xschem setprop instance R6 ns "3}"`, then the sentence
as a comment).

### Confirm C1: the setprop RAISES, so a script stops at that line

Built: the command raises the sentence. What that means, measured by the second reader and
here: a file given with `source` stops at the line (the lines before it are done, the lines
after it are not run); a session log written BEFORE this change that holds such a line as a
command (it was answered as done then) stops its replay at that line, and the rest of that
session is not replayed (`# replay STOPPED in {<file>}: xschem setprop: the value was not taken.
...`); a log written after this change holds the typed line as a comment and replays whole. The
other way: the command answers the sentence without an error, the script and the replay go on,
and the session log has to write the line as a comment by another road.

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/test_res ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/test_res/schematic/test_res.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. In the second terminal:
   `printf 'xschem setprop instance R5 ns 7\nxschem setprop instance R6 ns "3}"\nxschem setprop instance R7 ns 9\n' > ~/r10try_m/s.tcl`
3. Press Alt+F5 and type in the Command window: `source ~/r10try_m/s.tcl` and Enter: the red
   sentence of M4.
4. Type `xschem getprop instance R5 ns`: `7` (the line before is done). Type `xschem getprop
   instance R7 ns`: no answer (the line after is not run).
5. To leave: File > `Quit Xschem`; at `Ask Save` press `No`; then in the second terminal
   `rm -r ~/r10try_m`.

As typed (repair pass): `reh/logs/typed_RC1.txt`. The older log: row S2 of the suite, and the
reader's `Mv/p5_netlist_log.tcl` (a log of the unrepaired tree with five such lines: the replay
stops at the first, nothing of that session is on the sheet).

### Confirm C2: "not taken" is a value that is no number; a number is corrected as before

Built: a value that is no number is refused, also where the attribute is not set (`ns=1` is no
longer added); no number is also what the rule cannot round (`inf`, `nan`, a number too large
to hold). A number is corrected with the rule's warning, as before. The other way: refuse only
where the attribute holds a value.

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/test_res ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/test_res/schematic/test_res.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Press Alt+F5 and type `xschem setprop instance R6 ns "3}"`: the red sentence; the title has
   no star.
3. Type `xschem getprop instance R6 ns`: no answer (the attribute is still not set).
4. Type `xschem setprop instance R6 ns inf`: the red sentence with `ns=inf`; no star.
5. Type `xschem setprop instance R6 ns 2.5`: `warning: R6 (res_high_po_0p35): ns=2.5 must be a
   whole number >= 1; ns set to 3` and the answer `R6`; the title has a star.
6. Type `xschem getprop instance R6 ns`: `3`.
7. To leave: File > `Quit Xschem`; at `Ask Save` press `No`; then in the second terminal
   `rm -r ~/r10try_m`.

As typed (repair pass): `reh/logs/typed_RC2.txt`.

### Confirm C3: the session log holds a comment for a refused export and a refused Simulate press

Chosen: one comment each, in place of the pick's own words (`xschem print png_view`,
`simulate_from_button`), which the log held for a pick that did nothing as for one that worked.
The other way: leave the log as it was. `SVG Export` and the Selection entries are not touched.

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m/sim && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_m/sim`
   If the Tip of the day comes up, press its `Close`.
2. File > Image export > `PNG Export`, the name `/home/analog/r10try_m/nowhere/x.png`, `OK`.
3. Press `Netlist` in the bar, then `Simulate`; press `OK` at the box.
4. The Command window's title names the session log (`xschem CIW - /tmp/Xschem.log`, or with a
   number at its end). In the second terminal: `tail -n 4` of that file shows `xschem
   library_manager`, `# nothing was written: export to /home/analog/r10try_m/nowhere/x.png`,
   `xschem netlist -erc` and `# Simulate started nothing: the terminal program 'xterm' was not
   found`, and neither `xschem print png_view` nor `simulate_from_button`.
5. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed: `reh/logs/typed_C3.txt`.

### Confirm C4: the print key says it too

Chosen: the look is taken where the picture is written, so the print keys, `Hierarchical PDF/PS
Export`, `PDF/PS Export Full` and the typed `xschem print png|pdf|ps` say it as the two entries
do. The other way: the two menu entries alone.

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. With the pointer in the sheet press `*` (Shift+8). In the file dialog type
   `/home/analog/r10try_m/nowhere/k.pdf`, `OK`.
3. Press Alt+F5: the Command window holds `Nothing was written: the folder
   /home/analog/r10try_m/nowhere is not there. Export again and choose another folder (export)`.
4. In the second terminal: `ls ~/r10try_m` shows `tb_bandgap` alone.
5. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed: `reh/logs/typed_C4.txt`.

### Confirm C5: the box names three ways on, and says what is known

Chosen: the box names another simulator, the program installed, and `set terminal` (the card
named the first two), and says `was not found in any folder of PATH`. The other way: the two
ways of the card and the words `is not installed`.

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m/sim && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_m/sim`
   If the Tip of the day comes up, press its `Close`.
2. Press `Netlist` in the bar, then `Simulate`: read the box of M3; press `OK`.
3. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed: `reh/logs/typed_C5.txt`.

### Defect O1 (older, NOT built): the export's file dialog does not take `~`

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. File > Image export > `PNG Export`, the name `~/r10try_m/t.png`, `OK`.
3. Press Alt+F5: the Command window says that the folder `<the root of the tree>/~/r10try_m` is
   not there (before this round: nothing at all).
4. In the second terminal: `ls ~/r10try_m` shows no `t.png`.
5. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed: `reh/logs/typed_O1.txt`.

### Defect O2 (older, NOT built): Simulation > `Shell [simulation path]` with no terminal program says the old words

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m/sim && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_m/sim`
   If the Tip of the day comes up, press its `Close`.
2. Simulation > `Shell [simulation path]`: a box with a blank title, `Can not execute 'xterm':
   ensure it is available on the system. Error: couldn't execute "xterm": no such file or
   directory`. Press `OK`.
3. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed: `reh/logs/typed_O2.txt`.

### Defect O4 (older, NOT built): the status line keeps `Nothing was written` over an export that then worked

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. Make the window short enough for its
   status line to be on the screen.
2. File > Image export > `PNG Export`, the name `/home/analog/r10try_m/nowhere/x.png`, `OK`: the
   status line says `Nothing was written: the folder is not there (export)`.
3. The same entry again, the name `/home/analog/r10try_m/x.png`, `OK`, without moving the pointer
   into the sheet: the picture is written and the status line still says `Nothing was written:
   the folder is not there (export)`.
4. Move the pointer into the sheet: the line goes.
5. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed: `reh/logs/typed_O4.txt` (the line read from the window as it stands in the saved place,
below the screen's edge; the window was not resized by the run).

### Defect O5 (older, NOT built): the start line's print into a folder that is not there says nothing

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./src/xschem --nogui -q --norecent --pdf --plotfile ~/r10try_m/nowhere/x.pdf ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch ; echo "exit=$?" ; ls ~/r10try_m`
   It prints `exit=0` and `tb_bandgap`, and no sentence about the folder (no window comes up:
   `--nogui`).
2. To leave: `rm -r ~/r10try_m`.

As typed: `reh/logs/xschem_typed_O5.out`.

### Defect O6 (older, NOT built): a number corrected to the value the attribute already holds answers as if set

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/test_res ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/test_res/schematic/test_res.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Press Alt+F5 and type `xschem setprop instance R6 ns 1`: the answer `R6`.
3. Type `xschem setprop instance R6 ns 0`: `warning: R6 (res_high_po_0p35): ns=0 must be a whole
   number >= 1; ns set to 1` and the answer `R6`; `ns` is 1 as before.
4. To leave: File > `Quit Xschem`; at `Ask Save` press `No`; then in the second terminal
   `rm -r ~/r10try_m`.

As typed (repair pass): `reh/logs/typed_RO6.txt`.

### Defect O7 (older, NOT built; the reader's F4): kinds of name an export still fails on without a word

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. In the second terminal: `ln -s ~/r10try_m/nowhere/gone.png ~/r10try_m/dang.png` (a link whose
   target lies in a folder that is not there).
3. File > Image export > `PNG Export`, the name `/home/analog/r10try_m/dang.png`, `OK`: nothing
   is written and nothing is said.
4. File > Image export > `PDF/PS Export`, the name `/home/analog/r10try_m/a{b.pdf` (a brace in
   the name, in a folder that is there), `OK`: nothing is written and nothing is said.
5. In the second terminal: `ls -l ~/r10try_m` shows `dang.png`, still a link, and `tb_bandgap`,
   and no `a{b.pdf`. Alt+F5: no `Nothing was written` line in the Command window.
6. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed (repair pass): `reh/logs/typed_RO7.txt`. A third kind, not a step here (the reader's row
`R8.link.pdf` of `Mv/p2_export.tcl`): a PDF or PostScript export onto a link puts a file in the
link's place and leaves the link's target as it was, where a PNG export writes through the
link. A name that IS a folder, the reader's first kind, is refused and said since the repair
pass (rows F1 of the 2060 suite).

### Defect O8 (older, NOT built; the reader's F7): the whole-string form of setprop still corrects without a raise

The property form's engine: `xschem setprop instance <name> allprops {...}` and the form `q`
correct a count that is no number, with a warning in the Command window alone; a script gets
the instance's name. The OP Analyzer's Apply goes this way.

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/test_res ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/test_res/schematic/test_res.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Press Alt+F5 and type in the Command window:
   `xschem setprop instance R6 allprops "name=R6 L=0.35 model=res_high_po_0p35 spiceprefix=X mult=1 ns=abc"`
   Under the typed line: `warning: R6 (res_high_po_0p35): ns=abc must be a whole number >= 1; ns
   set to 1` and the answer `R6` (no error).
3. Type `xschem getprop instance R6 ns`: `1`.
4. To leave: File > `Quit Xschem`; at `Ask Save` press `No`; then in the second terminal
   `rm -r ~/r10try_m`.

As typed (repair pass): `reh/logs/typed_RO8.txt`.

### Defect O9 (older, NOT built; the reader's F8): `xschem print` answers the same when nothing was written as when the file was

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Press Alt+F5 and type in the Command window:
   `puts "answer=<[xschem print pdf /home/analog/r10try_m/nowhere/x.pdf]>"`
   The red sentence `Nothing was written: the folder /home/analog/r10try_m/nowhere is not there.
   ...` and `answer=<>`.
3. Type `puts "answer=<[xschem print pdf /home/analog/r10try_m/x.pdf]>"`: `answer=<>` again.
4. In the second terminal: `ls ~/r10try_m` shows `x.pdf` and no `nowhere`: a script can tell the
   two apart only by the Command window or the standard error.
5. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed (repair pass): `reh/logs/typed_RO9.txt`.

### Defect O10 (older, NOT built; the reader's F9): a script not run from the Command window reads an empty answer from `xschem setprop instance`

With the session log on (the usual start), the instance's name is the answer only for a line
typed in the Command window or a file given there with `source`; a timer, a hook or a file read
at the start gets the empty string for a command that did its work.

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/test_res ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/test_res/schematic/test_res.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Press Alt+F5 and type in the Command window:
   `after 200 {set ::a "<[xschem setprop instance R5 ns 8]>"}` and Enter. Under the typed line
   the Command window shows the timer's name (`after#22`, the number may differ) and then, when
   the timer has run, the timer's own command line, `xschem setprop instance R5 ns 8`.
3. A second later type `set ::a`: `<>` (the timer's script got no name).
4. Type `xschem getprop instance R5 ns`: `8` (the command did its work).
5. Type `xschem setprop instance R5 ns 9`: `R5` (typed, the name is the answer).
6. To leave: File > `Quit Xschem`; at `Ask Save` press `No`; then in the second terminal
   `rm -r ~/r10try_m`.

As typed (repair pass): `reh/logs/typed_RO10.txt`.

### Defect O11 (older, NOT built; the closing read's F4): a terminal started through another program says nothing; a setting that raises leaves xschem in the netlist folder

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m/sim && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_m/sim`
   If the Tip of the day comes up, press its `Close`.
2. Press `Netlist` in the bar.
3. Press Alt+F5 and type in the Command window: `set terminal {env FOO=1 noterm}`. Press
   `Simulate` in the bar: no box comes, no terminal
   window and no line in the Command window; the button's mark goes red, as after a run that
   failed. Nothing ran and nothing says why.
4. Type `set terminal {nice noterm}` and press `Simulate`: the same.
5. Type `set terminal {${HOME}/bin/x}` and press `Simulate`: the press raises
   `can't read "HOME": no such variable` (my run pressed the entry from its script and read the
   error there; the session log holds `# failed:` and `simulate_from_button`).
6. Type `pwd`: `/home/analog/r10try_m/sim`: xschem now works in the netlist folder, not in the
   folder it was started in (after step 4 it still worked in the root of the tree).
7. To leave: File > `Quit Xschem`; then in the second terminal `rm -r ~/r10try_m`.

As typed (last pass): `reh/logs/typed_LO11.txt`. The same on the unrepaired tree (the closing
read's rows `NV2`, `NV3`, `FP6f`).

### Open O12 (older, NOT built; the closing read's F1): a count has a minimum and no ceiling

A sky130 resistor's count `ns` must be a whole number of at least 1; nothing bounds it from
above. `ns 1e30` is taken by a typed `xschem setprop instance` and by the form `q`, and the next
netlist would write that many devices: it does not end and takes the machine's memory (the
second reader measured it on the unrepaired tree: 15.9 GB after 170 seconds, stopped by hand).
Options: `ceiling`: a ceiling on a count in the limits table (recommended: 1000, unless you name
another number), refused or corrected with the same sentence as below the minimum; about 1
hour. `leave`: leave it.

THE STEPS NEVER MAKE A NETLIST WITH SUCH A COUNT: they show that the value is taken, and stop.

1. In a second terminal: `cd` to the root of the tree, then
   `rm -rf ~/r10try_m && mkdir -p ~/r10try_m && cp -r sky130A/xschem_libs/sky130_tests_ase/test_res ~/r10try_m/`
   `./sky130A/run.sh ~/r10try_m/test_res/schematic/test_res.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Press Alt+F5 and type in the Command window: `xschem setprop instance R6 ns 1e30`: a line
   `warning: R6 (res_high_po_0p35): ns=1e30 must be a whole number >= 1; ns set to
   1000000000000000019884624838656`, the answer `R6`, and the title gets a star.
3. Type `xschem getprop instance R6 ns`: `1000000000000000019884624838656`: the count is taken.
4. STOP HERE. Do not press `Netlist`, do not run: a netlist of this sheet would not end (see
   above).
5. With the pointer in the sheet press `u`: the count is gone again (`xschem getprop instance R6
   ns` answers nothing; the title keeps its star).
6. To leave: File > `Quit Xschem`; at `Ask Save` press `No`; then in the second terminal
   `rm -r ~/r10try_m`.

As typed (last pass, no netlist made): `reh/logs/typed_LO12.txt`.

## Join with G, B, X and the others

Read: `git -C /home/analog/g10<x> diff 70c93099c` for every copy of the round, by file and hunk
header. No copy changes a proc or a function this item changes; where a file is shared:

- `src/xschem.tcl`, `build_widgets`: the two entries' texts. No copy touches these lines. KEEP:
  the entries' `-command` and `-variable` as they are (G's `::menu_pick_begins_gesture` matches
  the command `xschem polygon`: a pick of `Insert polygon` writes no log line after the join, by
  G's rule; my change is the text alone). Rows: 2059 M1, M2; `test_menu_keys_follow_table_2003`
  M9, M10.
- `src/xschem.tcl`, `simulate`: one line after `sim_compose_report $compose`; `simulate_no_terminal`
  stands before `simulate_from_button`. No copy changes `simulate`, `simulate_from_button` or
  `execute`. J reads the runs under way (`simulate_runs_under_way`, the mark `tctx::<win>_simulate`):
  KEEP that a refused press sets neither the mark nor `tctx::<win>_simulate_id` (row T2). Rows:
  2061 T1 to T5, W1 to W3; `test_quit_asks_again_1998`.
- `src/action_registry.tcl`: `export_refused` is new, after `export_not_written`; the three
  comments are in the `menukeys` procs. G's hunks are `::menu_pick_begins_gesture` and
  `::menu_invoke_logged`, C's and T's are in `menu_action_logged`, B's in the reload entry: other
  procs. WHERE THEY MEET: `export_refused` and `simulate_no_terminal` write their own comment
  with `xschem log_action -noecho`, and rely on the wrappers adding no line once one is written
  (`xschem log_action -emitted` in `menu_action_logged`, `::menu_invoke_logged` and
  `ciw_log_outcome`). G's `elseif {![::menu_pick_begins_gesture $cmd]}` and C's `xschem log_action
  -nothing` keep that test; B's `ciw_log_outcome` keeps it in both of its branches. Rows that
  catch a wrong join: 2060 L1, L2 and 2061 L1, L2 (with `--logdir`).
- `src/ciw.tcl` (B: `# declined:` for a typed line whose question was answered No): not touched
  here. The typed setprop that is not taken RAISES, so it goes down `ciw_log_outcome`'s error
  branch, which B does not change: the log holds `# failed: <line>`. Row: 2062 C2 (with
  `--logdir`).
- `src/scheduler.c`, `xschem_cmds_s()`, arm `setprop`, branch `instance`, and the arm's help
  comment. ITEM C CHANGED `xschem_cmds_s()` TOO (`489ec7e0e`: six hunks, all in its arms `save`
  and `saveas`, some 1,300 lines above); the hunks do not meet. G, B, J, U and A change other
  dispatchers (`xschem_cmds_a`, `_l`, `_r`, `_g`, `_p`, `_h`, `_m`, `_n`). KEEP: the question
  stands BEFORE `push_undo()`, and `argv` is read after the option words are shifted out. Rows:
  2062 N1b, N2, N4, N6.
- `src/editprop.c`: `devlim_not_taken()` is new, between `devlim_clamp()` and
  `apply_symbol_prop()`. U changes `edit_rect_property()`, `edit_line_property()`,
  `edit_wire_property()`, `edit_arc_property()`, `edit_polygon_property()`, `edit_text_property()`,
  `edit_symbol_property()`, `change_elem_order()` and `edit_property()`: other functions.
- `src/property_form.tcl`: `devlim::not_taken` is new, after `devlim::clamp_edit`. U changes
  `slickprop::do_apply`, `slickprop::apply_now`, `slickprop::load_pos`: other procs.
  `devlim::corrections` and `devlim::clamp_edit` are not touched.
- `src/draw.c` `print_image()`, `src/psprint.c` `ps_draw()`: no copy changes these files.
- `src/xschem.h`: one line after the prototype of `devlim_clamp()`; ten copies add lines
  elsewhere in the file, none next to it.
- X (a stray brace in the netlist; marks by cell name): this item keeps no mark across a netlist
  or a reload; the command finds its instance by name at every call. The resistors' rule is the
  limits' (`devlim`), not the netlister's check that X builds on (`tcl_hook2`): no shared code.
- U (the status line): `export_not_written` (the ninth round's) writes the held short sentence
  with `xschem statusmsg -hold`; not touched. If U changes when a held line is taken down, F4
  goes with it.
- C (the Save as form for a never-saved sheet): the export's file dialog is `save_file_dialog`,
  not touched by C or by this item.
- `src/startup_quiz_bank.tcl`: four entries before `This quiz`; after the join `info complete`
  and the topic count (`Image export` 2, `Scripts` 2, two new topics with one each).
- `tests/run_regression.tcl`: four lines before `test_no_untitled_litter` in both lists.
- `tests/headless/test_sky130_res_series.tcl`, row RS16b: no copy changes this suite.
- AFTER THE JOIN (the reader's notes, ruled): read row L1 of the 2060 suite and card C3 again in
  the merged copy (the comment in the session log relies on "no second line once one is
  written", which G's and C's changes keep); run item X's suites there (no sibling's suite sets
  a count that is no number through `xschem setprop instance <name> ns ...` by a grep of their
  `tests/`, but a spelling through variables would not be found so); read the status line after
  a refused export once more with U's rule (finding F4). Nothing is needed from item B for a
  typed setprop that raised: it goes down the error branch of `ciw_log_outcome`, which B left as
  it was (`# failed: <line>`, then the sentence). Only if C1 were turned into an answer without
  an error would the arm have to call B's `typed_line_declined()`.
- `simulate`: this item's line must stay after `sim_compose_report $compose` and before
  `set execute(callback)`.
