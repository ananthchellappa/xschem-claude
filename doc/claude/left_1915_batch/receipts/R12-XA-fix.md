# R12-XA — outside the windows: the terminal setting, the tab's two terminal entries, three things of the start line, the cleanup utility (issues 2204, 2215, 2216, 2238)

Item XA of the second batch of the twelfth round. Builder. Copy `/home/analog/g13xa` (a linked
worktree at `da2c31c76`), uncommitted. Probes and logs: `/home/analog/gbs15/R13/XA/` (`out/`,
`probes/`). Clock: started 04:17:38, ended 05:25:11 on 12 December 2026 (by `date`; 130 minutes allowed); the guard
never made me wait (no `ok_to_run: waited` line in any run).

## Procs and C functions changed or added (full names)

- `Tcl_AppInit()` (`src/xinit.c`): the load of the start line's sheet (issue 2238 (2)); the
  block `if(cli_opt_do_print)` (issue 2238 (1) and (3)); the kept standard error is closed
  after the load where no print is asked.
- `main()` (`src/main.c`): where the standard error went is kept for a start line with `-q`
  or `-n` too (was: with a print), close-on-exec, and (repair pass) at descriptor 3 or above.
- Repair pass: `start_line_stderr()` (`src/xinit.c`), `svg_draw()` (`src/svgdraw.c`).
- `::terminal_setting_unread` (new), `::terminal_several_words` (new), `::simulate`,
  `::waves`, `::get_shell`, `::tab_ctx_cmd` (its two terminal arms, and `env` added to its
  `global` line) (`src/xschem.tcl`). `::simulate_no_terminal` is NOT changed.
- `examine()` (`sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_cleanup.py`).
- `src/startup_quiz_bank.tcl`: six questions added, three corrected (below).
- `tests/run_regression.tcl`: four lines in `hcases` and four in `dcases`, before
  `test_no_untitled_litter`.

## What is built

All four cards, each at the narrow reading; nothing of a card's other options.

### 2215 (card `terminal`): a terminal setting that cannot be read says one sentence

Cause: the setting is worked out by `eval execute` in `simulate`, `waves` and `get_shell`;
`${HOME}` is no variable there; the raise went to Tk's `bgerror` box. Measured on the code
before, off screen, by the menus (`out/p_box_before_1366.txt`): `RAW BOX (bgerror): can't read
"HOME": no such variable` at `Simulate` and at Simulation > `Shell [simulation path]`.

Built: where each door catches its start's raise (the catch of issue 2160), it asks
`terminal_setting_unread <template> <door> <what was raised>`. That answers 1, having said the
sentence (a box titled `<door>: the terminal setting cannot be read`, the standard error, a
comment in the session log), only when the template begins with `$terminal` AND the terminal
setting worked out alone in the door's scope raises the same words. The door then returns
(`simulate`: -1). Every other raise is raised as before. The box as read off screen at
1920x1080 and 1366x768 under openbox (`out/p_box_after_1920.txt`, `out/p_box_after_1366.txt`):
368 by 262, whole in view, top of the stack, the OK button in view; text in the issue file.

Doors: `Simulate`, Waves > `External viewer`, Simulation > `Shell [simulation path]` (each
raised the raw box before: rows U1 to U4), and the tab's two entries for a setting of several
words (a road 2216 opens: rows U5). The cure named was followed (rows C1, C2).

### 2216 (card `two`): several words at the tab's two entries; no step left waiting

(1) `tab_ctx_cmd`: `if {[terminal_several_words]} {eval execute 0 $terminal} else {execute 0
$terminal}` at both entries. `terminal_several_words` is 1 when the setting holds several
words and is not the name of ONE program that can be started from the folder the door has
gone to (so a path with a space is still one word: COMMON.md point 84, row T3). The words
are worked out where `env` is in view, as in `simulate` (one word on the proc's `global`
line): without it `$env(MYTERM) -geometry 100x35`, which Simulate starts, said the sentence
of 2215 on the road this item opens (measured: `out/p_table_after.txt` against
`out/p_table_after2.txt`; row T2b).

**Before and After over what the doors took (COMMON.md point 84).** `probes/p_table.tcl`:
sixteen terminal settings (a plain name, several words, a path with a space, `$env(..)`,
a bracket, a session variable, each also with words; a variable that is not there; a
program that is not there; `~nosuchuser/..`; empty; an open brace; a quoted first word) at
five doors, one line per press, on the code before and on my copy
(`out/p_table_before.txt`, `out/p_table_after2.txt`; 80 presses each). `diff` shows only:
the tab's entries start several words (4 settings); the sentence in place of the raise at
Simulate, Shell and Waves (3 settings; `STEP LEFT WAITING` gone at Simulate); the sentence
at the tab's entries for several words that cannot be read; the sentence at Shell for
`$env(..)` (finding F1); the braces gone from the older box's text for several words. Every
other line is the same, so nothing that started before fails now.
(2) `simulate`: where the raise is caught, `unset -nocomplain execute(callback)` and, for a
simulator in the foreground, `xschem wait_unmark $waitmark`. The busy mark was "read, not
driven" in the card's source: driven now, red on the code before (row E3: the window's count
stays up by one), so it is cured with the step.

### 2238 (card N44 `build`): three things of the start line; its (4) is NOT built

(1) `--png` / `--svg` with a window and no `--plotfile`: `xctx->plotfile` is set to
`<start folder>/plot.png` / `plot.svg` before the writer is asked, and the wait is the one of
issue 2189 (only while the drawing is not in view). (2) the load is told to put up no box
where the line has `-n`, or `-q` and nothing that runs after the load; when it answers 0: one
line where the standard error went, `exit 1`. (3) without a display the SVG arm counts the
sheet's graphs (`flags & 1` on the grid layer) and, when the file was written, says one
sentence with the count; the code stays 0. The graphs are NOT drawn: `svg_embedded_graph()`
paints a graph into a pixmap of the display and returns at once without one; the brief's
fallback ("the one sentence is the cure") is what is built.

A defect of my own first cut, repaired (row S12): `main()` now keeps the makefile's standard
error for every start with `-q` or `-n`, and a program such a start leaves running (an rc
file's, `--tcl {exec sleep 25 &}`) inherited the kept descriptor: `xschem -q ... 2>&1 | cat`
then stood until that program ended (`held open 25012 ms`, a build with the line taken out:
`out/b_nogui8w_test_start_line_three_things_2238.log`). The descriptor is marked
close-on-exec in `main()`; the print's own programs still get the standard error through
descriptor 2, as before (the 2190 and 2157 suites). On the code before the row is green for
`-q` without a print (nothing was kept there); a start WITH a print had the hold there since
issue 2190 (finding F4; row S12b, red on the code before).

### 2204 (card `name`): the cleanup utility names a count above the ceiling

`examine()`: in the `count` rule, a value above the table's ceiling is appended to the
finding's `cannot` list (`not corrected by this tool: ns=5000 must be a whole number from 1 to
1000: a count above the range is left as it is, set it by hand`) and no edit is made, for a
plain whole number and for one the utility would have rewritten. The clamp to the ceiling is
gone. Every run of mine set `SKY130_GEOMETRY_CLEANUP_DIR` under the suite's scratch folder.

## Rows, and how each was seen red

Red runs: MY suites run from my copy against the code before, `XSCHEM=/home/analog/g12t/src/xschem
tests/headless/run_suites.sh ...` (that binary reads its own `src/`), and for the utility
`S2204_TOOL=/home/analog/g12t/sky130A/.../sky130_geometry_cleanup.py` (a knob of the 2204
suite, named in its header). Logs `out/*_before_*.log`.

| suite | red on the code before | green there (pins) |
|---|---|---|
| `test_terminal_setting_unread_says_one_sentence_2215` | `--nogui`: U1 U2 U3 U4 C1 C2 (`6 FAILED (3 passed)`); display: those and U5.term U5.simterm (`8 FAILED (4 passed)`); `--logdir`, the suite as handed back: those and L1 L2 (`10 FAILED (4 passed)`: the log held `# failed:` and the entry's own words) | U0 K1 K2 K3 |
| `test_terminal_several_words_and_end_step_2216` | `--nogui`: E1 E2 E3 E4 (`4 FAILED (3 passed)`); display, the suite as handed back: T1 T2 T2b E1 E2 E3 E4 (`7 FAILED (7 passed)`) | T0 T3 T4 T5 T5b T6 E5 |
| `test_start_line_three_things_2238` | `--nogui`, the suite as handed back: S1 S2 S3 S4 S5 S12b G1 G4 G5 G7 (`10 FAILED (6 passed)`); display: those of `--nogui` then and P1 P2 P3 P4 P5 S8 S9 (`16 FAILED (10 passed)`, before P8, S12 and S12b were added; P1 to P5 `timed out`) | P6 P7 S6 S6b S7 S10 S11 S12 G2 G3 G6 |
| `test_cleanup_names_count_above_ceiling_2204` | N1 N2 N3 W1 K2 (`5 FAILED (2 passed)`) | K1 K3 |

Rows added after those red runs: U-suite L2, T2b (both then run on the code before: red, in
the counts above), the pins T5b and S6b (run there: green), and P8, which was NOT run on the
code before (its first half is the start line of P1, which never ends there). S12 is a pin
against my own change: green on the code before, red on a build of my copy with the
close-on-exec line taken out, green with it. S12b (the print's half of S12) was added last:
run on the code before on `--nogui`, red (`held open 25012 ms`, in the count above); NOT run
there on the display arm or with `--logdir` (the row is the same start line on every arm).

Rows turned in older suites, each with its reason in the row's words:
- `test_working_folder_put_back_2160` R1, R2, R3: pinned "the press raises what it raised";
  they read the sentence, no raise, the folder as it was. Header comment follows.
- `test_start_line_print_exit_code_2190` X3 (stood at the box with `-q`: now drives the start
  with neither `-q` nor `-n`, where the box stays), X4 (`--nogui -q`: exit 0 and an empty log;
  now 1 and the line); its helper `startline` knows the line `Nothing was done`.
- `test_sky130_geometry_cleanup` GC8 (the four counts above the ceiling left its list of
  cases the utility and the form answer alike; two counts within the range took their place)
  and GC8c (pinned 1000 written for `1e30`, `1001.5`, `5e3` and a silent `5000`; now all four
  named, none changed, exit 1).

## What I ran (my copy; every start behind the guard, niced, one at a time)

`tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`, a private display
at 1920x1080. Counts are the checks of the LAST run of each suite, made after the last change
of the files it reads (verdict lines in `out/batch_*.verdicts`, logs `out/b_<batch>_<suite>.log`).
The last pass of my four suites, of 2189, 2190, 2157, 2160, 1900, the quiz, the stamps, the
home and the litter fences (batches `nogui9`, `disp9`, `logd9`; the 2238 suite once more
after its last row, `nogui10`, `disp10`, `logd10`) ran on the final build with
`TMPDIR=/home/analog/t13/xa` (COMMON.md point 106): the same verdicts as without it. Every
other suite named below ran once more after that, on the final build and with that temp
folder (batches `nogui11`, `disp11`, `logd11`, `nogui12`, `disp12`, ended 05:24:49): the same
counts, all ALL PASS.

My four suites, three arms:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_cleanup_names_count_above_ceiling_2204` | ALL PASS (7) | ALL PASS (7) | ALL PASS (7) |
| `test_terminal_setting_unread_says_one_sentence_2215` | ALL PASS (9) | ALL PASS (12) | ALL PASS (14) |
| `test_terminal_several_words_and_end_step_2216` | ALL PASS (7) | ALL PASS (14) | ALL PASS (14) |
| `test_start_line_three_things_2238` | ALL PASS (16) | ALL PASS (29) | ALL PASS (29) |

Their `skip:` lines: 2238 `--nogui`: P1 to P8, S8 to S11, G2 (a window needs a display); 2215
`--nogui`: U5, K3, L1 L2; 2215 display: L1 L2 (read with `--logdir`: run there, green); 2216
`--nogui`: T1 T2 T2b T3 T4 T5 T5b. No skip on `--logdir`. The 2204 suite needs python3 (there).

The family and the suites I turned:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_start_line_png_svg_end_2189` | 5 | 10 | 10 |
| `test_start_line_print_exit_code_2190` (X3, X4 turned) | 21 | 31 | 31 |
| `test_count_ceiling_2153` | 49 | 53 | - |
| `test_sky130_geometry_cleanup` (GC8, GC8c turned; `hcases` only) | ALL PASS | - | - |
| `test_working_folder_put_back_2160` (R1 to R3 turned) | 14 | 18 | 18 |
| `test_terminal_doors_no_terminal_said_2159` | 14 | 25 | 27 |
| `test_simulate_no_terminal_said_2061` | 26 | 28 | 30 |
| `test_export_names_say_nothing_written_2157` | 15 | 34 | - |
| `test_workarea_launch_sheet_1900` (`dcases` only; rows WL13 start `-q --command` on a name that is no file) | - | ALL PASS | ALL PASS |
| `test_tab_close_under_quit_form_2105` (`dcases` only; names `tab_ctx_cmd`) | - | 16 | 17 |

Fences (COMMON.md points 15, 47, 55) and the suites a grep found (points 68, 96): on `--nogui`:
`test_startup_quiz` 687 (display: 772), `test_issue_stamp` 102, `test_home_isolation` 123,
`test_ase_saved_results_1705` 79 (display: 92), `test_registered_banner_1626` 10,
`test_ase_simchoice_1395` 31 (display: 31), `test_no_untitled_litter` 21 (display: 21; its row G1
is a `skip:` in a run by hand), `test_selflog_grep_guard` 391, `test_descend_doors_1228` 31,
`test_sim_plain_run` 54, `test_netlist_lacks_said_at_run_end_2011` 4 (display: 15),
`test_run_says_stale_netlist_1969` 7 (display: 16), `test_export_view_and_selection_2004` 30
(display: 73), and the suites that read `src/xinit.c` as text: `test_backing_store_0413` 3,
`test_callback_argc` 50, `test_file_doors_ask_1959` 16 (display: 64), `test_pin_marker_1724` 81,
`test_raw_read_dispatch` 139, `test_startup_guard_0663` 23, `test_wave_hilight` 139. All ALL PASS.

One red on the way, mine, repaired: `test_startup_quiz` `2 FAILED (685 passed)`: A9 (two of my
explanations over 420 characters: shortened) and A15 (`working-folder-put-back` quotes the
one-line return of `waves`, which my first cut had folded into a block: the line is back as it
was). Greps made for points 68 and 96: `tests/` for `return -options $opts`, `execute 0
$terminal`, `eval execute`, `!cli_opt_do_print`, `cli_opt_print_stderr`, `tkwait visibility
.drw`, `plot.png`, `Unable to open file`, `handed as ONE word`, `global terminal editor`,
`sky130_geometry_cleanup`, and for the suites that read `xinit.c` or `main.c`; the bank for the
lines I changed (three proofs).

Builds: `make -C src` five times (serial, niced): the first cut; twice after comment-only
changes of `src/xinit.c`; once with the close-on-exec line of `main()` taken out, for row
S12's red; the final state. No warning in any. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`. `check_lists.tcl`: `hcases: 481 entries`, `dcases: 446 entries`, `dups=0`, the
litter suite last in both; `quiz: complete=1 questions=490`.

## Quiz

Topic counts before: `Start line` 3, `Simulate button` 3. Added: `start-line-png-svg-with-no-plotfile`
(true), `start-line-netlist-of-a-sheet-that-is-not-there` (false), `start-line-svg-without-a-display-names-its-graphs`
(true) in `Start line` (now 6: FULL); `simulate-terminal-setting-unread` (false),
`terminal-of-several-words-at-the-tab-menu` (true) in `Simulate button` (now 5);
`cleanup-names-a-count-above-the-range` (multiple choice) in a topic of its own, `sky130 cleanup
utility` (`sky130 symbols` is full). Corrected, because my change moved the line their proof
quotes or made a sentence untrue: `start-line-png-svg-with-a-window` (proof: the wait's line
and the zoom's line; why: "it says so"), `start-line-print-of-a-sheet-that-is-not-there`
(proof: the load's line; why: its last sentence), `start-line-print-wrote-nothing-ends-with-1`
(proof: `main()`'s line). `working-folder-put-back` quotes the one-line `if {$rc} { return
-options $opts $id }` of `waves`: I kept that line as it was (my test stands on a line of its
own before it), in all four procs.

## Join

- `src/main.c`, `main()`: the block `if(cli_opt_do_print || cli_opt_quit || cli_opt_do_netlist)`
  that takes the kept descriptor (since the repair pass with `fcntl(..., F_DUPFD_CLOEXEC, 3)`
  under `#ifdef F_DUPFD_CLOEXEC`). Not in the brief's list of my places; needed for (2)'s
  line to reach a makefile's log. Nobody else of the batch is named there.
- `src/main.c`, `main()` (last pass): a block at the very top, before the `signal()` calls
  (a loop over the descriptors 0, 1, 2 that opens /dev/null on each that is closed), and
  `#include <errno.h>` under `#ifdef __unix__` beside the other includes. A merged `main()`
  keeps the block before `init_action_log()` and before anything else that opens a file.
- `src/svgdraw.c`, `svg_draw()` (repair pass): one `if` before the line `can not open file`
  of the branch with a plot file's name. `src/xinit.c`, `start_line_stderr()`: the line that
  takes `nowhere`.
- `src/xinit.c`: all inside `Tcl_AppInit()`: the `if(cli_opt_filename[0])` branch (one new
  local, the load's fourth argument, one new `if`), a `#ifdef __unix__` block after
  `set_geom`, and the block `if(cli_opt_do_print)`. The names `start_line_batch` and
  `graphs_left_out` are mine alone: after a merge `/usr/bin/grep -n` them and read that each
  line stands inside `Tcl_AppInit()`.
- `src/xschem.tcl`: two new procs between `simulate_no_terminal` and `simulate_from_button`;
  in `simulate`, `waves`, `get_shell` and twice in `tab_ctx_cmd` a line or a block BEFORE
  the unchanged `if {$rc} { return -options ... }`.
- The quiz: `Start line` is full with my three; a neighbour's question there needs another
  topic. The three proofs I corrected quote lines of `src/xinit.c` and `src/main.c`.
- `tests/run_regression.tcl`: my four lines stand before `"headless/test_no_untitled_litter"]`
  in both lists; `tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13xa` says
  `dups=0` and the litter suite last in both.

## Gaps I know of

- Not driven in the user's own form (their start line, a copy of their settings): the four
  things are outside the windows. The start line was driven as a makefile starts it and with
  the outputs kept; the terminal box by the menus off screen at both sizes.
- The session log's comment (row L1) is read in the log; the log was not given again in a
  fresh xschem.
- States not tried: a run under way while Simulate is pressed with the unreadable setting; a
  second window or a detached tab at the tab's two entries (the entries act on the tab whose
  menu was opened: unchanged code); a netlist folder that cannot be gone into.
- `--pdf` and graphs: driven on this build only, which has no libjpeg (finding F2).
- The four suites were not run inside a whole regression (the driver's).

## Findings

### F1 LOW, older: `$env(HOME)` in the terminal setting is read at Simulate and not at `Shell [simulation path]`
`set terminal {$env(MYTERM)}`: Simulate and Waves read it (`global env`); `get_shell` has no
`env` in view and raised Tk's raw box before (`out/p_box_before_1366.txt`, the last lines;
`out/p_table_before.txt`); now it says the sentence of 2215 with `can't read "env(MYTERM)":
no such variable`, which is true of that door and reads oddly beside a Simulate that
starts. Cure's size: one word (`global env`) in `get_shell`. Not built: not in a card (in
`tab_ctx_cmd` the word is added, for the road 2216 opens). Issue 2215, Open 2.

### F2 LOW, older: `--pdf` leaves the graphs out too, with no word
Driven (`probes/p_pdf.tcl`, `out/p_pdf.txt`): this build is configured without libjpeg
(`/*#undef HAS_LIBJPEG */` in `config.h`), and the PostScript of a sheet with two graphs holds
no picture with a window (5016 bytes) and none without a display (5011 bytes).
`ps_embedded_graph()` (`src/psprint.c`) is empty without libjpeg and returns where there is no
display. The sentence of (3) ("drawn only where there is a display") would be untrue for a PDF
here, and the card's (3) names `--svg`. Not built. Issue 2238, Open 3.

### F3 LOW, older: an editor setting that cannot be read still raises Tk's raw box
Rows E2 and E3 of issue 2160's suite pin it (`Edit Netlist`, the tab menu's `Edit netlist`).
The card names the terminal setting. Not built. Issue 2215, Open 3.

### F4 LOW, older (the first batch's, issue 2190), CURED by a line this item needs anyway: a start-line print held a makefile's pipe open
`xschem --nogui -q --tcl {exec sleep 12 &} --pdf --plotfile a.ps fx.sch 2>&1 | cat` on the code
before: the file is written, xschem ends, and the pipe stays open until the program the
start left running ends (`out/p_hold_before.txt`: 12010 ms; on my copy 93 ms). The kept
standard error of issue 2190 was inherited by every program started before the print's end.
The close-on-exec line of `main()` cures it; row S12b.

## What the driver must decide

1. O1: (2) of issue 2238 is built narrow: a start line with `-q` AND a `--script` or a
   `--command` after the load is as it was. Wider (the line and 1 before the script runs)
   turns rows WL13 to WL13c of `test_workarea_launch_sheet_1900` and stops a script that makes
   the sheet it names.
2. C1 and C2: issue 2215's sentence is a box of the house's kind at three doors, and the
   press answers -1 with no raise (rows R1 to R3 of issue 2160's suite turned for it).
3. F1: one word (`global env`) in `get_shell` would make `Shell [simulation path]` read what
   Simulate reads; not built.
4. Two lines of `main()` in `src/main.c`, outside the places my brief names (Join). The
   second (close-on-exec) also cures F4, an older hold of the first batch's start-line print.
5. C5: the cleanup utility ends with 1 for a sheet whose only finding is a count above the
   range, and gives `1e30`, `1001.5`, `+5000` the answer of `5e3`.
6. Three issue files of the first batch (2153, 2189, 2190) are brought to the last state in
   my copy: take them or leave them at the join.

## Cards

Decisions that are the user's. Each card's options and recommendation are in its issue
file's Open list.

Open (not built, or built narrow):
- O1 (2238, Open 2): a sheet that is not there with `-q` AND a `--script` / `--command` after
  the load is as it was (the box with a window; the script runs on the empty sheet of that
  name). Why narrow: only `-q <sheet>` and `-q -n` were measured; row WL13 of
  `test_workarea_launch_sheet_1900` starts `-q --command` on a name that is no file and pins
  the empty sheet of that name, and a script that makes the sheet it names would stop.
  Options: leave (built) | the line, no box, and the script still runs | end with 1 before it.
- O2 (2238, Open 1): the card's (4), not built.
- O3 (2238, Open 3): F2.
- O4 (2215, Open 2): F1. O5 (2215, Open 3): F3.
- O6 (2216, Open 1 and 2): several words whose program is not there show the older box, not
  the box of 2159; a one-word setting written as a variable is not worked out at the two
  entries.
- O7 (issue 2238, Open 5; older, both trees; the second reader's F7; nothing built): a
  start with `-n`, no `-q` and no display never ends on a sheet that is there (a makefile
  line that forgets `-q`). Options: leave | end after the netlist where there is no display
  and the start is off a terminal | say one line and stay. Recommended: end after the
  netlist.
- O8 (issue 2215, Open 4; older, both trees; the reader's F8; nothing built): a terminal
  program that ends at once (`set terminal /bin/false`) says nothing at any of the five
  doors. Options: leave | one line when it ends with a code other than 0 within a second.
  Recommended: leave.
- O9 (issue 2204, Open 3; older, both trees; the reader's F9; nothing built): under
  `--apply-all` the cleanup utility rewrites a transistor's finger count above the range
  (`nf=5e3` to `W=1009.68 nf=2404`; said in the preview), where issue 2204 leaves `ns`
  alone. Options: name it and leave it, as for `ns` | leave. Recommended: name it and
  leave it.
- O10 (issue 2238, Open 6; older, the first batch's; the closing reader's F6; nothing
  built; for the third batch): without a display `--svg` with no `--plotfile` into a start
  folder that cannot be written says two lines, and its sentence names neither the file
  nor the folder. Options: leave | the one sentence of the road with a window.
  Recommended: the one sentence.

Confirm (a choice I had to make to build at all):
- C1 (2215): the sentence is said in the box of issues 2061 and 2159 (a title, OK), on the
  standard error and as a log comment, and the press answers -1 with no raise. The other way:
  the status line and the Command window only, no box; or the sentence and the raise still.
- C2 (2215): the sentence is said at all three doors that raised the same box, not at
  `Simulate` alone (the card's `Today` names the click on Simulate; U3 and U4 measured the
  other two red).
- C3 (2216): the busy mark of a foreground simulator comes off with the step (measured red).
- C6 (2216): at the tab's two entries several words are worked out as Simulate works them
  out: `env` is in view there, and a bracket that holds a blank (`[set ::myterm]`) counts as
  several words, so it starts where it showed `Can not execute` before. A setting of one
  word is as it was.
- C4 (2238): the words of the two lines and of the graphs' sentence (issue 2238, Open 4);
  `(start line)` at the end of (2)'s line as `(export)` ends the print's.
- C7 (2238 (1)): a `plot.png` / `plot.svg` that is already in the start folder is written
  over without a question, as the print without a display has always written over its
  `plot.svg` (row P8). The other way: refuse and say so, exit 1.
- C5 (2204): the answer is given to every count above the ceiling (`1e30`, `1001.5`, `+5000`
  too), and such a sheet ends the utility with 1.

Kept questions searched (COMMON.md points 76 and 86), before the build: `tests/headless/owed.sh
show` (read only): the `rule` entries 2061, 2153, 2157, 2159, 2160, 2189, 2190 name these
issues; I read each one's Open list. `rule 2157` (Open 2: what a typed `xschem print`
answers): nothing of it is built; (3)'s sentence is the start line's alone. 2061 Open 2
(`batch`) and 2159 Open 1 (the titles): untouched. `/usr/bin/grep -rln` under
`doc/claude/issues` for `terminal setting`, `set terminal`, `plot.png`, `sky130_geometry_cleanup`:
only 2061, 2159, 2160, 2189, 2190, 2153, 1788. None of the issues marked `THE RULING IS STILL
THE USER'S` or `for me` is on these roads.

Older look cards (COMMON.md point 90): of the first batch's 32 look cards two name the start
line (`look-the-start-lines-png-and-svg-print-...`, `look-a-start-lines-print-that-wrote-nothing-...`);
both use `--plotfile` and `nand2.sch` (no graph): their steps read as before.

## Look steps (typed in a terminal at the root of the tree; not rehearsed as a card)

1. `mkdir -p ~/r13try_xa && cd ~/r13try_xa && <tree>/src/xschem -q --norecent --nolog --png
   <tree>/xschem_library/examples/nand2.sch ; echo "exit=$?" ; ls` : a window comes and goes,
   `exit=0`, `plot.png`.
2. `<tree>/src/xschem --nogui -q --norecent -n -o /tmp/xa_none nand2x.sch ; echo "exit=$?"` :
   `No netlist was written: the sheet <folder>/nand2x.sch is not there or cannot be read. ...`
   and `exit=1`.
3. `<tree>/src/xschem --nogui -q --norecent --svg --plotfile a.svg
   <tree>/xschem_library/examples/cmos_example.sch ; echo "exit=$?"` : `a.svg was written
   without the sheet's 7 graphs: ...` (the name as it was typed) and `exit=0`.
4. In a session: `set terminal {${HOME}/bin/x}` in the Command window, a click on `Simulate`:
   the box `Simulate: the terminal setting cannot be read`.
5. To leave: `rm -r ~/r13try_xa`.

## About my own runs

- Every build, suite and xschem start went through `sh /home/analog/gbs15/R13/ok_to_run.sh &&
  nice -n 15 ionice -c 3`, one process tree at a time (the batches are one loop that starts
  the next suite when the last has ended: `run_batch.sh` in my folder). Waited for the guard:
  0 s. No `kill`, no run that stood at a dialog, no timeout met on my copy (the five rows P1
  to P5 `timed out` on the code before are the measurement).
- The code before was run only through MY copy's launcher with `XSCHEM=/home/analog/g12t/src/xschem`
  (and the utility of `/home/analog/g12t` read by python3): nothing written in that tree
  (`git status --porcelain` there: 0 lines; no `__pycache__`).
- Autosave files (`*~.sch`, `*~.sym`, `tests/headless/.scratch` left out): 0 in my copy at the
  start and 0 at the end; 0 in `/home/analog/g12t`. No `plot.*` and no `untitled*` in my copy's
  root. No sheet of the tree was edited or saved; every start line of my suite runs in the
  suite's scratch folder.
- Session logs (COMMON.md points 105 and 106): every start of mine carried `--nolog`, a
  private `--logdir`, or `TMPDIR` under my folder (the probes). No start of mine wrote a file
  `/tmp/Xschem.log*`. The listings (read only): at 04:49, after my first three batches (the
  whole family on the display arm and with `--logdir` among them), the newest file there was
  of 02:20; at 05:11, at 05:20 and again at 05:25 (my end, after my last run) the newest is
  of 04:53:52, and all ten
  files there are launches of another copy (`# launch: /home/analog/g13x/src/xschem ...`);
  none names `g13xa`, my folder or my temp folder. I never ran `test_t1_display_arm`. The
  rule of 05:09 reached me at 05:11: from then every run carried
  `TMPDIR=/home/analog/t13/xa` (the folder is empty at my end). ONE suite run started after
  05:09 without it, before the message reached me: `test_start_line_three_things_2238` on
  `--nogui` at about 05:10 (the build with the line taken out); it wrote no log there.
- `git status --porcelain` in my copy: 21 lines (12 changed, 9 new files); 22 after the
  repair pass (`src/svgdraw.c`). Nothing committed, stashed or branched.
- Issue numbers: 2204, 2215, 2216 and 2238 are all used. `NUMBERING.md` is not edited.
- I also brought three issue files of the first batch to the last state, because my change
  made sentences in them untrue (a Limits line and an Open item each): 2153, 2189, 2190. Their
  stamps and their counts of Open items are as they were.

## Repair pass

The second reader's report (`/home/analog/gbs15/driver/verify13_XA1.md`: 1 HIGH made by this
item, 9 LOW) and the rulings on it (`/home/analog/gbs15/R13/rulings13_XA.md`). Clock: started
07:36:23, ended 08:16:26 on 12 December 2026 (by `date`; 70 minutes allowed). Logs of this
pass: `/home/analog/gbs15/R13/XA/out/` (`b_r1cur_*`: my copy before the repair; `b_r1bef_*`,
`b_r3bef_*`: the code before, `/home/analog/g12t`; `b_f_*`, `b_o_*`: the last pass).

### Each ruling

1. **F1 HIGH: BUILT.** `main()` (`src/main.c`): the kept descriptor is taken with
   `fcntl(STDERR_FILENO, F_DUPFD_CLOEXEC, 3)` (where the platform has no such call: `F_DUPFD`
   with 3 and then `FD_CLOEXEC`; under `#ifdef __unix__`), so it is never 0, 1 or 2.
   (Written here first: "and -1 where the standard error itself is closed". Not so with the
   session log on, where the log had taken descriptor 2: the closing reader's F2. Since the
   last pass `main()` opens /dev/null on a closed standard error first, and what is kept is
   a copy of that.) `start_line_stderr()` (`src/xinit.c`): its own
   descriptor `nowhere` is taken the same way (`F_DUPFD` with 3), and only where it is not
   already held. Read for the same slip: the close after the load in `Tcl_AppInit()` (closes
   the kept one alone, once, sets -1: unchanged), every `dup2` and `close` of
   `start_line_stderr()` (the kept one and `nowhere` alone), every `fprintf(stderr)` after
   `start_line_stderr(1)` (descriptor 2, which then is the kept one): none touches 0 or 1.
   Said in issue 2238 (a paragraph of its own) and in issue 2190 (a Limits line).
2. **F2: STANDS; PAPERS.** Issue 2238's Limits: written over as `--plotfile` writes over its
   file; two starts in one folder leave one file. Control row P8c.
3. **F3: BUILT** (5 lines in `::terminal_setting_unread`, `src/xschem.tcl`): where the
   setting holds a `;`, a line end or a `[`, the sentence and the log comment begin
   `<door>: the terminal setting ...` without `started nothing`. Row U6. Issue 2215, Limits.
4. **F4: BUILT** (4 lines in `svg_draw()`, `src/svgdraw.c`): the writer's older line `can not
   open file` is not said while a start line's print with no `--plotfile` runs; the one
   sentence stands alone, as for the picture. Row P5 now reads the SVG's log whole.
5. **F5: PAPERS**, all four: issue 2238 quotes the sentence with the name as typed
   (`top.svg was written ...`; the tip already did); issue 2190's sentence and the tip
   `start-line-print-of-a-sheet-that-is-not-there` name the narrowing (with `-q` and a
   script or a command after the load the start is as it was); the header of
   `test_sky130_geometry_cleanup.tcl` says what GC8c pins now; issue 2238 says what ruling 1
   cures.
6. **F6: ROWS.** Controls P3c/P4c (one check), P5c, P8c: the same starts WITH `--plotfile`.
   On `/home/analog/g12t` each is green: the named SVG is byte for byte the session's export,
   the window stays without `-q`, the sentence of a folder that cannot be written is said
   with the name given, a named file that is there is written over. So P3, P4, P5 and P8
   prove on the code before only that the start never ended there (said in the suite's
   comment and in issue 2238); what each names is what a named file already did. S12 and
   S12b: a comment in the suite and a paragraph in issue 2238 say what each can see (a
   program left by `--tcl`, no display, `2>&1 | cat`; not a display, not a program of the
   print itself, not a closed stream).
7. **C1, C2, C5, O1: STAND**, nothing changed. Issue 2204's Limits say C5's cost in one line.
8. **F7, F8, F9: OPEN CARDS**, nothing built: O7, O8, O9 in the cards above.
9. **My F4 and the three issue files of the first batch: TAKEN**, nothing to do.

### Rows added, and how each was seen red

Group C of `test_start_line_three_things_2238` (helper `startline_closed`: the start under
`timeout -k 5`, no `setsid`; the streams closed by `<&-`, `>&-`, `2>&-` of an `sh -c`):

| row | what it reads | my copy BEFORE the repair (`b_r1cur_*`) | the code before (`b_r3bef_*`) |
|---|---|---|---|
| C1.spice.nodisplay, C1.tedax.nodisplay, C1.spice.display, C1.tedax.display | `-n -s -q` / `-n -t -q -o <folder> <sheet>` with the input closed, the output closed, both, the error closed: exit 0 and the netlist's size and first line equal the run with all three open | RED, all four: with `<&-` and with both closed the netlist is 0 bytes and the exit 0 (146 bytes SPICE, 273 tEDAx with all open) | green (nothing was kept for `-q` / `-n` there) |
| C2.nodisplay, C2.display | `-q <not there>` with the input closed, the output closed, both, and `-q -n` with the input closed: exit 1 AND the line | RED: exit 1 and no line with `<&-` | RED for (2)'s own reason (no line; exit 0 with `-q`) |
| C3 | `--nogui -q --svg --plotfile` on a sheet with a graph, input closed, output closed: the file, 0, the sentence | RED: no sentence with `<&-` | RED for (3)'s own reason (no sentence) |
| C4 | the standard error closed: `-q` 0, `-q <not there>` 1, `-q -n` 1, `--svg` 0 and its file, a print that cannot write 1 | green (a pin) | RED for (2)'s own reason (exit 0 with `-q <not there>`) |
| C5 (display) | `-q <sheet>` with the input closed, the output closed, both, the error closed: 0 | RED: `ended by SIGABRT` with `<&-` and with both | green |
| C6 (display) | a PRINT (`--svg`, `--png` with `--plotfile`) with the input closed, the output closed, the error closed: the file and 0 | RED: file written, then `ended by SIGABRT` with `<&-` | RED the same way: the first batch's fault (issue 2190) |

Counts: my copy before the repair `--nogui` 4 FAILED (17 passed), display 9 FAILED (30
passed); the code before, the suite as handed back, `--nogui` 13 FAILED (8 passed), display
23 FAILED (19 passed: P1 P2 P3 P4 P5 P8 S1 S2 S3 S4 S5 S12b S8 S9 C2.nodisplay C2.display C3
C4 C6 G1 G4 G5 G7; the controls P3c/P4c, P5c, P8c and C1, C5 green there).

`test_terminal_setting_unread_says_one_sentence_2215` row U6 (`Shell [simulation path]`, a
setting `<a program that is there> -x ; error ...`): the program IS started and the sentence
has no `started nothing`. On the code before: RED, the press raises (2215's own reason; the
suite there `--nogui` 7 FAILED (3 passed), display 9 FAILED (4 passed)). The words `started
nothing` over a started terminal were measured on my first cut by the reader
(`/home/analog/gbs15/R13/XAv/doors/out/p_extra_after.txt`), not by a row of mine before the
change.

Row P5 was turned to read ONE line for the SVG (ruling 4): not run red on my copy before
the change (the reader's `svg_ro_folder` is that measurement).

### What changed that nobody asked for

- `start_line_stderr()`: `nowhere` is taken at 3 or above and only once (inside ruling 1's
  "read every other close, dup2").
- The quiz proof of `start-line-print-wrote-nothing-ends-with-1` quotes `main()`'s new line
  (the old literal is gone).
- My three suites: `file delete -force $var` became `file delete $var` (single files of the
  suite's scratch; the pass's rule), and the 2238 suite's helper was split (`sl_said`).
- `src/svgdraw.c` is a new file in the diff (ruling 4).

### Gaps

- The `#else` arm of `main()` (a platform without `F_DUPFD_CLOEXEC`) is read, not built: this
  compiler has the call.
- In my harness the output closed ALONE (`>&-`, the input from `/dev/null`) did not break my
  first cut (the reader's table has an abort there with a display): the red cells of C1, C2,
  C5 and C6 are the input closed and both closed.
- Not driven: a real `make` recipe, a job runner, the `-w`, `-V`, `--spectre` netlists (the
  reader: not affected), a start on Windows.
- F3: driven at `Shell [simulation path]` alone (the door whose command is the setting
  alone). The test is by character: a `;` inside braces or quotes also takes the shorter
  sentence, which is true and says less.
- F4: with `--plotfile`, and without a display, an SVG that cannot be written still says the
  writer's older line beside the sentence (below).
- The whole regression was not run.

### What the rulings did not foresee

1. Ruling 4 and issue 2190's rows: `test_start_line_print_exit_code_2190` pins the writer's
   older line `can not open file: <file>` beside the sentence for a print WITH `--plotfile`
   (its helper `cno`). I held the line back on the start-folder road alone (no `--plotfile`,
   a window), which is what ruling 4 names. Recommendation: leave; holding it back everywhere
   turns rows of the first batch and is a card of its own.
2. Ruling 1's rows on `/home/analog/g12t`: the netlist rows and C5 cannot be red there (the
   fault for `-q` / `-n` was made by my first cut); they were seen red on my copy before the
   repair. On the code before the red ones are C6 (the print's abort) and C2, C3, C4 for the
   reasons of (2) and (3). Recommendation: take the table above as the evidence.
3. No tip for ruling 1: the topic `Start line` is full, and a closed descriptor is not a
   thing a designer notices. Recommendation: none.

### Runs after the last build

Build: `make -C src` once in this pass (serial, niced, behind the guard): rc 0, no warning
(`out/make6.log`: `main.c`, `xinit.c`, `svgdraw.c` and the link). Every run carried
`TMPDIR=/home/analog/t13/xa`, a private display, `timeout`; one suite at a time. All of the
table is ALL PASS (checks; `pass` where the suite's last line gives no count; `-`: not this
suite's arm):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_cleanup_names_count_above_ceiling_2204` | 7 | 7 | 7 |
| `test_terminal_setting_unread_says_one_sentence_2215` | 10 | 13 | 15 |
| `test_terminal_several_words_and_end_step_2216` | 7 | 14 | 14 |
| `test_start_line_three_things_2238` | 21 | 42 | 42 |
| `test_start_line_png_svg_end_2189` | 5 | 10 | 10 |
| `test_start_line_print_exit_code_2190` | 21 | 31 | 31 |
| `test_working_folder_put_back_2160` | 14 | 18 | 18 |
| `test_terminal_doors_no_terminal_said_2159` | 14 | 25 | 27 |
| `test_simulate_no_terminal_said_2061` | 26 | 28 | 30 |
| `test_count_ceiling_2153` | 49 | 53 | 53 |
| `test_export_names_say_nothing_written_2157` | 15 | 34 | 34 |
| `test_workarea_launch_sheet_1900` (`dcases` only) | - | pass | pass |
| `test_tab_close_under_quit_form_2105` (`dcases` only) | - | 16 | 17 |
| `test_sky130_geometry_cleanup` | pass | pass | pass |
| `test_startup_quiz` | 687 | 772 | 772 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_no_untitled_litter` | 21 | 21 | 21 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_selflog_grep_guard` | 391 | 391 | 395 |

`skip:` lines of the 2238 suite: `--nogui`: the rows with a window (P1 to P8 and the
controls, S8 to S11, C1.*.display, C2.display, C5, C6, G2); none on the display or with
`--logdir`.

Twenty and more suites of other families, after ruling 1 (every suite starts xschem with
`-q`): on BOTH `--nogui` and the display, 22: `test_op_annot`, `test_undo_link_symbols`,
`test_file_doors_ask_1959`, `test_pin_marker_1724`, `test_wave_hilight`,
`test_ase_saved_results_1705`, `test_ase_simchoice_1395`,
`test_netlist_lacks_said_at_run_end_2011`, `test_run_says_stale_netlist_1969`,
`test_export_view_and_selection_2004`, `test_ase_print_bracket_0167`,
`test_walk_keeps_file_time_1913`, `test_u_steps_a_wire_run_2007`,
`test_one_set_of_words_second_tab_2076`, `test_file_dialog_tilde_names_2191`,
`test_ase_launch`, `test_obj_pos_bounds_1719`, `test_unreadable_file_is_not_loaded_1995`,
`test_netlist_block_definition_said_2091`, `test_one_level_netlist_says_it_2094`,
`test_edited_sheets_say_it_1950`, `test_doors_count_places_first_2000`; on `--nogui` alone
(their arm), 11, the readers of `src/svgdraw.c` and `src/xinit.c` among them:
`test_callback_argc`, `test_ps_valid_1350`, `test_raw_read_dispatch`,
`test_snprintf_fmt_1608`, `test_spice_get_node_0861`, `test_svg_export_fail_1614`,
`test_typeless_symbol_1603`, `test_descend_doors_1228`, `test_backing_store_0413`,
`test_startup_guard_0663`, `test_sim_plain_run`; on the display alone, 2:
`test_annot_declutter_1244`, `test_headless_guards_xarm_1492`. Verdicts
(`out/batch_o_nogui.verdicts`, `out/batch_o_disp.verdicts`): 33 of 33 and 24 of 24 PASS. No
non-green suite in this pass on my copy.

### At the end of the pass

- Autosave files (`tests/headless/.scratch` left out): 0 in my copy, 0 in `/home/analog/g12t`
  (`git status --porcelain` there: 0 lines). No `plot.*`, `untitled*` or core file in my
  copy's root. `git status --porcelain` in my copy: 22 lines. Nothing committed.
- `/tmp/Xschem.log*` (read only): newest 04:53:52 at 07:36 (before my first start of the
  pass) and 04:53:52 at 08:15 (after my last); ten files, none names my copy. Every start
  carried `TMPDIR=/home/analog/t13/xa`; that folder is empty. `test_t1_display_arm` never run.
- `ps -eo pid,etimes,args | /usr/bin/grep '[g]13xa/src/xschem'`: nothing. No `kill`, no
  `setsid`, no `nohup`; every start under `timeout` (the suites' own, and `timeout` on each
  chain). No `rm` at all in this pass.
- The guard made me wait twice: 120 s and 61 s (`ok_to_run: waited`), 181 s in all.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `check_lists.tcl`:
  `hcases: 481`, `dcases: 446`, `dups=0`, `quiz: complete=1 questions=490`.

## Last pass

The closing reader's report (`/home/analog/gbs15/driver/verify13_XAc.md`: the repair holds in
the product; 0 HIGH, 0 MEDIUM, 7 LOW) and the rulings on it
(`/home/analog/gbs15/R13/rulings13_XA_last.md`). Clock: started 10:24:25, ended 10:39:12 on
12 December 2026 (by `date`; 45 minutes allowed). Logs: `/home/analog/gbs15/R13/XA/out/`
(`b_l1cur_*`: my copy before this pass's C change; `b_l2_*`: after it; `b_l2bef_*`: the code
before, `/home/analog/g12t`; `b_z_*`: the last runs).

### Ruling by ruling

0. **The fact of this machine** (`timeout`, `nice`, `env` are uutils builds and hand a closed
   output or error on as /dev/null): taken. My repair pass's cells `out`, `err`, `in out` and
   row C4 closed nothing; its sentence "the output closed ALONE did not break my first cut"
   was the helper's fault, not the product's.
1. **F1 (rows): BUILT.** `closed_start` (and `startline_closed` on it) in
   `test_start_line_three_things_2238`: the close is made by the `sh` that becomes xschem,
   AFTER `timeout` (`timeout -k 5 <lim> sh -c 'exec "$@" <&- >&- 2>&-' sh <xschem> ...`, each
   stream by its own word). Row C0 proves the helper on every run: a stand-in started the
   same way says which of its descriptors 0, 1, 2 it finds closed, for none, `in`, `out`,
   `err`, `in out` and all three. C6 gained the cells `in out svg` and `out png`.
   On `/home/analog/g12t` with a display (`b_l2bef_disp_*`, group C alone: 8 FAILED (6
   passed)): C6 `in svg`, `out svg`, `in out svg`, `in png`, `out png` each `ended by
   SIGABRT` with the file whole (`err svg` 0); C7's `png` cell: the print's line in the
   session log; C8: the log lost with `in`, `out`, `err` and all three closed, without a
   display and with one; C2, C3, C4, C9 red there for the reasons of (2) and (3) (no line,
   exit 0); C0, C1 (four rows) and C5 green there (nothing was kept for `-q` / `-n` before
   the item). On my copy: all green (below). The cells `out`, `err`, `in out` of C1, C2 and
   C5 and row C4 could not be taken red where their fault was: that was my first cut, whose
   binary is gone (the first reader's tables hold it).
2. **F2 and F3, the root: BUILT**, in `main()` (`src/main.c`): at the very top, before the
   `signal()` calls and before anything opens a file, under `#ifdef __unix__`, each of the
   descriptors 0, 1, 2 for which `fcntl(fd, F_GETFD) == -1 && errno == EBADF` is opened on
   /dev/null (read-only for 0, write-only for 1 and 2; a descriptor of another number is
   closed again). `#include <errno.h>` under `#ifdef __unix__`. What the repair pass built is
   kept. Nothing remembers which were closed: no sentence and no row needed it.
   Rows, streams truly closed: (a) C7 (`--logdir`, the error closed: `-q <not there>` without
   a display and with one, `--svg --plotfile` on a sheet with a graph, `--png` without a
   display): no line of the start line's own words in the session log. RED on my copy before
   this pass's C change (`b_l1cur_*`: one such line in each of the four logs), red on g12t in
   its `png` cell. (b) C8 (each of the three closed in turn, and all three; without a
   display and with one): the session log holds the comment the start's `--command` logs.
   RED on g12t in every closed cell; on my copy before the C change the row's first reader
   matched the log's header and was green for that (repaired before the build; not taken
   red on my own earlier binary). (c) C1: the netlist's size and first line, unchanged,
   green. (d) C9, `--pipe` with the input closed: AS BEFORE this pass, measured on my copy
   before the C change and after it: with `-q` exit 0; without `-q` the `--command` runs,
   its line is on the standard output, and the start stands waiting for commands (it did not
   end before and does not end now; the row's bound of 6 s ends it); `-q <not there>` 1 and
   the line. So the input's /dev/null stays in.
   The reader's own table, run again on my copy after the build (a copy of its `m1.sh` in
   `/home/analog/gbs15/R13/XA/c_tab/`, writing there alone; set `print`, a private display,
   `gnutimeout` on each start, streams truly closed): 112 starts, no `rc=134`; 99 end with
   0, 12 with 1 (the sheet that is not there, as its all-open cell), 1 with 124 (`--pdf`
   with a window and no `--plotfile` at its dialog, as before). Every file has the size and
   md5 of its all-open cell but the PDFs, which have its size and another md5 in every run
   (17 cells; the reader's note: a time inside the file). `tab_Ag_disp_print.txt`,
   `ana_print_disp.txt` there. Row C6's six cells are the same road in the suite.
   The three sentences made true: the comment of `main()` (where the standard error was
   closed, what is kept is a copy of the /dev/null opened there, and nothing is said); issue
   2238 (a paragraph of its own, "No file takes a standard stream's number"); this
   receipt's repair-pass ruling 1 (the old words are quoted and corrected in place).
3. **F4: PAPERS.** O7 is issue 2238's Open 5, O8 issue 2215's Open 4, O9 issue 2204's Open
   3, each with its options and a recommendation (the stamps' `open=` follow: 6, 4, 3); the
   receipt has its `## Cards` heading, and the cards there carry the same.
4. **F5: PAPERS.** Look step 3 says `a.svg was written ...`; issues 2190 and 2238 tell the
   whole of the first batch's fault (the input closed, the output closed, or both: the abort
   with a display; without a display and for a sheet that is not there the line or the
   sentence lost with the exit code kept; the error closed and the log on: the lines in the
   session log). Issue 2238's `## Suite` says what group C is and that C1 and C5 are green
   on the code before.
5. **F6: NOT BUILT**, a card: issue 2238's Open 6 and a Limits line (O10 in `## Cards`).
   **F7: left.**
6. **The lesson: WRITTEN**, one bullet at the end of section 1 of `doc/claude/TEST_LESSONS.md`
   ("Close a stream on the program itself").

### What I did not foresee, and what nobody asked for

- A knob in the 2238 suite, `S2238_GROUPS=<letters>`: only those groups run, and each group
  left out prints a `skip:` line. I added it to take group C alone against the code
  before (group P waits at its bound six times there). Unset, the suite runs whole.
  Recommendation: keep; or take it out at the join (one `set`, one `foreach`, four `if`).
- C9 pins a start that does not end (`--pipe`, no `-q`, the input closed) with a bound of
  6 s: the whole regression pays those seconds on each arm. Recommendation: keep while
  ruling 2's (d) is to be seen; drop the cell if the time matters.
- On my copy before the C change C8 was green for a wrong reason (the helper `log_holds`
  matched the probe's words in the log's header line, which quotes the start line). It now
  matches a whole line. Its red is the code before's.

### Runs after the last build of this pass

Build: `make -C src` once (serial, niced, behind the guard): rc 0, no warning
(`out/make7.log`: `main.c` and the link). Every run with `TMPDIR=/home/analog/t13/xa`, a
private display or none, the `timeout` on each xschem start (the launcher's; the rows' own
`timeout -k 5`), one suite at a time. All ALL PASS:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_start_line_three_things_2238` | 25 | 46 | 46 |
| `test_terminal_setting_unread_says_one_sentence_2215` | 10 | 13 | 15 |
| `test_start_line_print_exit_code_2190` | 21 | 31 | 31 |
| `test_startup_quiz` | 687 | 772 | - |

Once on the display arm, the twenty suites the reader ran (`out/batch_z_disp.verdicts`): 20
of 20 PASS: the three above and the quiz, `test_terminal_several_words_and_end_step_2216` 14,
`test_cleanup_names_count_above_ceiling_2204` 7, `test_start_line_png_svg_end_2189` 10,
`test_working_folder_put_back_2160` 18, `test_terminal_doors_no_terminal_said_2159` 25,
`test_simulate_no_terminal_said_2061` 28, `test_count_ceiling_2153` 53,
`test_export_names_say_nothing_written_2157` 34, `test_workarea_launch_sheet_1900` pass,
`test_tab_close_under_quit_form_2105` 16, `test_sky130_geometry_cleanup` pass,
`test_issue_stamp` 102, `test_home_isolation` 123, `test_no_untitled_litter` 21,
`test_registered_banner_1626` 10, `test_selflog_grep_guard` 391. The 2238 suite ran once
more on its three arms after a comment of its header was written (25 / 46 / 46).
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

### At the end of the last pass

- Autosave files (`tests/headless/.scratch` left out): 0 in my copy, 0 in `/home/analog/g12t`
  (`git status --porcelain` there: 0 lines). No `plot.*`, `untitled*` or core file in my
  copy's root. `git status --short | wc -l` in my copy: 23 (`doc/claude/TEST_LESSONS.md` is
  new in the diff). Nothing committed.
- `/tmp/Xschem.log*` (read only): newest 04:53:52 at 10:24 and 04:53:52 at 10:38; ten
  files, none names my copy. Every start with the session log on gave `--logdir` (the rows'
  own folders under the suite's scratch; the table's under `c_tab/`); the others `--nolog`.
  `/home/analog/t13/xa` is empty. No folder `/tmp/xschem_emergencysave_*` or
  `/tmp/xschem_web_*` was removed. `test_t1_display_arm` never run.
- The guard never made me wait in this pass. No `kill`, no signal, no `setsid`, no `nohup`,
  no `rm`. `check_lists.tcl`: `hcases: 481`, `dcases: 446`, `dups=0`, `quiz: complete=1
  questions=490`, `stray entries outside the lists: 0`.

## The driver's own check (after the last pass), 10:58 on 12 December

Read by the driver: the last pass's C (the top of `main()`: each of the three standard descriptors that is
closed is opened on /dev/null, under `__unix__`; the comment at the kept descriptor). Built in this copy
with no warning. Run by the driver in this copy, one start at a time, each on the `--nogui` arm, a private
display and `--logdir`, with a temp folder of its own: the item's four suites
(`test_start_line_three_things_2238`, `test_terminal_setting_unread_says_one_sentence_2215`,
`test_terminal_several_words_and_end_step_2216`, `test_cleanup_names_count_above_ceiling_2204`), the print's
suites (`test_start_line_png_svg_end_2189`, `test_start_line_print_exit_code_2190`), the suites the closing
reader ran (the terminal doors, the export's names, the working folder, the cleanup utility, the count's
ceiling, the workarea's start) and the fences. Every run said PASS; the stamp check said ok; the lists hold
no stray entry. No session log was written outside the temp folder and no autosave file was left in the copy.
The knob `S2238_GROUPS` of the 2238 suite is kept: unset, the suite runs whole.
Not run by the driver: the whole regression (once, in the merge copy, before the landing); a real
makefile; the look steps as typed (the rehearsal after the landing).
