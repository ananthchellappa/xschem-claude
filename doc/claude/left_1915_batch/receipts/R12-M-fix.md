# Twelfth round, item M: the start line's prints and the file dialog (issues 2189, 2190, 2191)

Built in the linked worktree `/home/analog/g12m` on the round's base `5482231da`, 11 December
2026 (09:33 to 10:27 by `date`, and a second pass after one more probe, to the time the last
section gives; the guard never waited), by one builder; not committed. Probes, logs and pictures:
`/home/analog/gbs15/R12/M/` (`p/` the probes, `out/` what they printed, `w/` their scratch).
The code before the round: `/home/analog/g11z` (its binary and its Tcl, started from my copy's
launchers with `XSCHEM=/home/analog/g11z/src/xschem`, or as the second xschem of a probe:
nothing was written in that tree).

All three numbers are used: 2189, 2190, 2191. `NUMBERING.md` is not edited.

## Procs and C functions changed or added (full names, for the join)

`src/xinit.c`
- `Tcl_AppInit()`, the block `if(cli_opt_do_print)` only: `start_line_stderr(1);` as its
  first statement; the two waits (`tkwait visibility .drw`) became
  `if {![winfo viewable .drw]} {tkwait visibility .drw}` where a `--plotfile` is given (both
  keep the old text where none is; the SVG one is asked only with a display); a block before
  `unset -nocomplain export_start_line` that sets `exit_code = 1` unless the mark reads
  `wrote`; `start_line_stderr(0);` as its last statement. Second pass (the last section):
  the SVG arm's wait is under `if(has_x)`; the picture's arm without a display sets the mark
  to `said`; the block that sets `exit_code` also says one line of its own (`fprintf(stderr`)
  when the mark still reads `1` (no writer wrote, none said a word).
- `start_line_stderr()` (new, static), right above `Tcl_AppInit()`.
- Repair pass (rulings12_M1): `start_line_print_code` (new, static `int`,
  above `start_line_stderr()`); in `Tcl_AppInit()`: one block in `if(cli_opt_filename[0])`
  (a print asked and the sheet not there: one line, `exit 1`; since the last pass,
  rulings12_Mc, it stands AFTER the call of `load_schematic()` there, whose fourth argument
  became `!cli_opt_do_print`, and the block before `remove_symbols();` is gone); in
  the block `if(cli_opt_do_print)`: an `else zoom_full(...)` after the SVG arm's wait, one
  line that sets `start_line_print_code`, the reworded own line; in the block
  `if(cli_opt_quit)`: one line that joins `start_line_print_code` into `exit_code`.

`src/main.c`
- `main()`: one `if` (under `#ifdef __unix__`) at the top of the block `if(cli_opt_detach)`,
  before `fclose(stdin);`.

`src/globals.c`, `src/xschem.h`: the new `int cli_opt_print_stderr` (after `cli_opt_do_print`
in both files).

`src/action_registry.tcl`
- `export_wrote`: one line at its top (sets the start line's mark to `wrote`).
- `export_not_written`: one line before its `return` (the sentence on the standard error
  while the start line's mark exists; second pass: the same line sets the mark to `said`).
- `export_refused`: its `puts stderr` line's condition, from
  `![llength [info commands winfo]] || [info exists ::export_start_line]` to
  `![llength [info commands winfo]] && ![info exists ::export_start_line]` (at the start line
  `export_not_written` has said it).

`src/xschem.tcl` (the file dialog only)
- `is_backup_file`: `file tail $name` became `file tail ./$name`.
- `setglob`: one line at its top (`set ::file_dialog_listname {}`).
- `file_dialog_typed_home` (new), right above the comment of `file_dialog_ok_goes_in`.
- `file_dialog_entry_enter`, `file_dialog_ok_goes_in`, `file_dialog_getresult`: in each, the
  one test `[string index ... 0] eq {~}` (or `ne`) became a call of `file_dialog_typed_home`.
- `file_dialog_right_listboxselect`: two lines that set `::file_dialog_listname` (in the loop
  over the other selected names, and after the name is put in the File field).
- `fuzzy_walk`: `[file join $dir $e]` became `$dir/$e`, `[file join $e $sub]` became `$e/$sub`.
- `fuzzy_filter_files2`: `[file tail $f]` became `[file tail ./$f]`. Repair pass: its
  `fuzzy_walk` call is wrapped in `filter_backup_files`.
- `setglob` (repair pass): its first `glob` is under a `catch` (a folder that cannot be
  read: an empty list, one sentence by `ciw_echo`, `return`). Last pass: the sentence is
  under one condition (the new global `::file_dialog_unreadable`, the folder last said),
  and a list that could be read empties that note.

`src/startup_quiz_bank.tcl` (repair pass: a fourth question,
`start-line-print-of-a-sheet-that-is-not-there`, and the first one's `why` and proof):
three questions added after the one of issue 2160
(`start-line-png-svg-with-a-window`, `start-line-print-wrote-nothing-ends-with-1`, topic
`Start line`, new; `file-dialog-in-a-folder-with-a-tilde-file`, topic `File dialog`, new);
the proof of `file-dialog-tilde-is-home` (issue 2157) quotes the new line of
`file_dialog_entry_enter`.

`tests/run_regression.tcl`: three lines in `hcases` and three in `dcases`, before
`"headless/test_no_untitled_litter"]`.

`tests/headless/test_export_names_say_nothing_written_2157.tcl`: rows C1 and C2 expect the
exit code 1 (they pinned 0, the rule card 2190 replaces); a comment says so.

`doc/claude/TEST_LESSONS.md`: two entries at the end of section 3 and two at the end of
section 4.

## Join

- **`src/xinit.c`, `src/main.c`**: no committed item of the round changes either file (E's
  diff `5482231da..a26860d4d` and C's `..663ea572a` have no hunk there). My hunks in
  `Tcl_AppInit()` are all inside the block `if(cli_opt_do_print)`.
- **`src/scheduler.c`**: not touched. The exit code of issue 2190 travels in the C global
  `exit_code` to the `-q` exit at the end of `Tcl_AppInit()` (`exit %d`): if E's work on the
  branch `exit` changes what that `exit <n>` does without a display, rows E1 to E5 and K1 to
  K4 of `test_start_line_print_exit_code_2190` (the `--nogui` arm) are the ones that show it.
- **`src/xschem.tcl`**: my hunks are in the file dialog's procs only (`is_backup_file`,
  `setglob`, `file_dialog_typed_home`, `file_dialog_entry_enter`, `file_dialog_ok_goes_in`,
  `file_dialog_getresult`, `file_dialog_right_listboxselect`, `fuzzy_walk`,
  `fuzzy_filter_files2`). The committed hunks of E (`descend_busy_say`, `newwin_*`,
  `descend_refusal_brief`, `hi_descend_newwin`, `autosave_failed_say`) and C
  (`replay_action_log_run`), and the uncommitted ones of B (`form_other_tab_say`, `schpin::*`)
  and D (`descend_*`, `newwin_*`, `open_sub_schematic`, `hi_descend_newwin`,
  `window_is_viewer`, `close_schematic_entry`, `quit_xschem`) are in other procs.
- **`src/action_registry.tcl`** (batch 2's item X owns the terminal's sentences and the other
  export faults): the contract X must keep. `::export_start_line` exists only while the block
  `if(cli_opt_do_print)` of `Tcl_AppInit()` runs. While it exists: `export_not_written` says
  its sentence on the standard error (once per call); `export_refused` does NOT say it again;
  `export_wrote` sets the mark to `wrote`, and `Tcl_AppInit()` reads any other value as
  "nothing was written" (exit 1). A writer that X adds, or a road on which a file is written
  without `export_wrote` being asked, would end a start line with 1 over a written file: row
  K1 and G2 of the 2190 suite hold the three writers of today.
- **`src/xschem.h`, `src/globals.c`**: one line each, right after `cli_opt_do_print`; no other
  item has a hunk there.
- **`src/startup_quiz_bank.tcl`**: my three entries stand after `working-folder-put-back`
  (issue 2160). The proof of `file-dialog-tilde-is-home` (issue 2157) now quotes
  `if { [file_dialog_typed_home $p] } { catch {set p [file normalize $p]} }`. Topics `Start
  line` (2 entries) and `File dialog` (1 entry) are new; two of my three statements are false
  (row A11's third).
- **`tests/headless/test_export_names_say_nothing_written_2157.tcl`**, rows C1 and C2: the
  expected exit code is 1. If another item changes these rows, the whole new texts are
  `... and the exit code is 1 (issue 2190)` (C1) and `... once (exit code 1: issue 2190)` (C2).
- **The port**: the block `if(cli_opt_do_print)` of `Tcl_AppInit()` and `main()`'s block
  `if(cli_opt_detach)` are the two places; `start_line_stderr()` is called nowhere else.
- **Older look cards** (point 90), `/usr/bin/grep`'d in the tree's papers for `exit code`
  with `--plotfile` and for the two waits: issue 2157's Limits and Open 1 say "the exit code
  ... stays 0" and "`--png --plotfile` and `--svg --plotfile` with a window do not end": both
  are older states now (2157's file is not edited: it is another item's paper; issues 2189
  and 2190 name it). No look card of the page that I could read from the tree quotes the
  start line's exit code.
- **An older look card that my change makes untrue** (point 90; read in
  `/home/analog/opx_spike/rulings_1915/try_cards12.json`, entry 41, and `cards.json`, entry
  41; I change nothing there): `look-the-start-lines-pdf-print-with-a-window-says-its-sentence-on-the-terminal`
  (issue 2157). Its `today` says "the sentence once, exit 0" twice, and its step 2 ends
  "... `Nothing was written: the folder <your home>/r11try_y/nowhere is not there. Export
  again and choose another folder (export)` and `exit=0`. (Before: the same start lines and
  `exit=0`, without the sentence.)". The new step 2, whole: "A window comes and goes; after
  xschem's own start lines (`Using run time directory ...`, `Sourcing ... xschemrc init file`
  and, because this start line does not go through `run.sh`, `l_s_d(): Symbol not found:
  sky130_tests_ase/bandgap`) the terminal prints `Nothing was written: the folder <your
  home>/r11try_y/nowhere is not there. Export again and choose another folder (export)` and
  `exit=1`. (Before the eleventh round: the same start lines and `exit=0`, without the
  sentence.)", and `today`: "... the sentence once, exit 1 (issue 2190)". Run as typed off
  screen after my change: see `## What was run`, the line of `p7`. The cards 106, 169, 401
  and 581 of `cards.json` (and `confirm12.json` 64, `open12.json` 60) quote "exit 0" as what
  was measured THEN; 169 / `open12.json` 60 is the card this item builds.

## What is built

All three cards, each at the doors its chosen text names.

1. **Issue 2189** (`the-start-lines-png-and-svg-print-with-a-window-never-end-and-write-no-file`
   -> `build`). `xschem -q --png --plotfile <file> <sheet>` and `--svg --plotfile <file>`
   with a window write their file and end with 0 (0.3 s off screen); without `-q` the file
   is written and the window stays. One changed line each in `Tcl_AppInit()`: the wait
   `tkwait visibility .drw` is made only while `.drw` is not viewable.
2. **Issue 2190** (`the-exit-code-of-a-start-lines-print-that-wrote-nothing` -> `one`). A
   print of the start line that wrote nothing ends with 1 under `-q`, and its sentence is on
   the standard error wherever that goes: the terminal, `--pipe`, and the file or pipe of a
   makefile (where xschem sends both streams to nowhere: `main()` keeps the descriptor when
   a print is on the start line, `start_line_stderr()` puts it back for the time of the
   print only). The other codes stay: a written file 0, a netlist with an error 10, a print
   with no sheet named 1. The table of every start-line print that writes nothing, with its
   code before and after, is in the issue file and in `out/p1_before_gui.txt`,
   `out/p1_after_gui.txt` (30 start lines each).
3. **Issue 2191** (`a-folder-that-holds-a-file-whose-name-starts-with-a-tilde-...` ->
   `build`). File > `Open`, `Save as`, `Merge` and the export dialogs come up in a folder
   that holds `~x` or Word's lock file `~$name.docx`; a name clicked in the list is that file
   of the folder in view (also `~` and `~root`); a name typed with `~` in front is still the
   home folder (ruling 4). The `Fuzzy:` and `Search:` fields no longer raise there.

Measured "Today" first (point 24), on `/home/analog/g11z`:
- 2189 and 2190: as the cards say (`out/p1_before_gui.txt`).
- 2191: **the card's Today is wider than what the product did.** Save as and Merge (they
  list `*`) were taken away by any `~` file. File > `Open` lists `*.{sch,sym,tcl}` and an
  export its own ending: they came up beside Word's lock file (row D1c, green on the code
  before) and were taken away only by a `~` file with a listed ending, or when the Search
  field was emptied (row F3). The cure is the same one line for all, so it is built for all.

## Rows and how each was seen red

Red runs: the suites of my copy started with the binary and the Tcl of the code before
(`XSCHEM=/home/analog/g11z/src/xschem tests/headless/run_suites.sh [--nogui] <suite>`; logs
`out/s2189_2190_before_gui.log`, `out/s2191_before_gui.log`, `out/s3_before_nogui.log`).

`test_start_line_png_svg_end_2189` (9 rows on a display, 4 without):
- W1, W2, W3, W4 red: `{124 {no file}}` each (the start was ended by the row's own limit of
  40 s; W4 without `-q` too). W5 (`--pdf`), N1, N3 (`--nogui`), Z1 (and N2 as it then was: it
  is turned in the second pass and red on the code before) green before and
  after: they pin what must not change.

`test_start_line_print_exit_code_2190` (15 rows on a display, 11 without):
- E1 `{0 {}}`, E2 `{0 <the sentence>}`, E3 `{0 {}}`, E4 `{0 {}}`, E5 `{0 {}} {0 {}}`, K2
  `{1 <the line>} {1 {}}`, K3 (its third part) `{10 {}}`, K4 `{0 {}}`, G1 `{0 {}} {124 {}}
  {124 {}}`, G2 (PNG and SVG `124`: issue 2189's defect), G3 `{124 {}}`, S1 `{7 {}}`: all red
  for a code or a sentence the older code answered, none for a missing command. K1, S2, Z1
  green before and after.

`test_file_dialog_tilde_names_2191` (23 rows on a display, 3 without):
- T1, T2, T3 and all D, H and F rows but one red: `raised: user "x" doesn't exist` (or
  `"x.sch"`, `"n.png"`, `"$name.docx"`): the kind of red is "the dialog could not come up",
  which is the defect. D1c green before and after (the control: the row's hand does act on
  the code before). H1 to H4 are "as before" rows of issue 2157's rule; they are red before
  only because no dialog comes in that folder.
- The parts of the cure, each taken out alone (three probes that redefine one proc and then
  source the suite): the note of the list's name (`p/p3_sab.tcl`): D5, D6, D8 red; the two
  joins of `fuzzy_walk` (`p/p3b_sab.tcl`): F2 red; the `./` of `fuzzy_filter_files2`
  (`p/p3c_sab.tcl`): F1 and F2 red.
- A defect of my own suite, repaired: on the code before, the polls of dialogs that never
  came all fired in the first dialog that did (F3 read another row's click). Each call now
  has a token (`dlg`, `dlg_poll`); F3's red then read `the hand raised: user "x" doesn't
  exist`. In `doc/claude/TEST_LESSONS.md`, section 3.

`test_export_names_say_nothing_written_2157`: rows C1 and C2 turned (exit code 1).

## What changed that nobody asked for

Measured against the code before; each is on a card below.

1. The `--svg` print of the start line that wrote nothing says the sentence on the standard
   error (it said only the writer's own `can not open file: <file>`; that line stays, so
   there are two). Card M-C2.
2. A print with no sheet named (exit 1 before and now): its line `xschem: can't do a print
   without a filename` now reaches a makefile's standard error too. Card M-C3.
3. For the time of the print everything xschem writes on the standard error goes where the
   standard error went, also the lines of an xschem ended by a signal while its print waits
   (`FATAL: signal 15`, seen in `out/p4_after2.txt`). Card M-C3.
4. A PDF whose PostScript could not be converted ends with 1 (it wrote no PDF). Card M-C4.
5. A click on a list name and then the same letters typed by hand read as the list's name.
   Card M-C1.
6. The `Fuzzy:` and `Search:` fields of the dialog work in such a folder (siblings of the
   same cause). Card M-C5.
7. NOT changed, on purpose: `--png` and `--svg` with a window and no `--plotfile` still
   never end (a first cut took the wait away there too: the print then put up the dialog
   `Select destination file` from the start line, as `--pdf` does today; that is the user's
   choice, card M-O1, and the wait was put back for that case).

## Neighbouring states tried

Start line (probes `p/p1_start.tcl`, `p/p4_noplotfile.tcl`, `p/p5_userform.sh`):
- with `-q` and without; as a makefile starts it, with `--pipe`, and on a terminal of the
  trial's own (`script`); with a window and with `--nogui`; PDF, PostScript, SVG, PNG;
- a folder that is not there, a folder without the right to write, a file without it;
- with `-n` and a netlist that has an error (10 stays) or none (1);
- no sheet named; no `--plotfile` (as before, all three formats);
- in the user's form: HOME a fresh copy of the user's settings, openbox, 1920x1080 and
  1366x768, a library sheet (`xschem_library/examples/nand2.sch`): the picture was looked
  at (`w/p5_after_1366/ok/a.png`: the whole sheet, zoomed to the window).
- NOT tried: the user's own screen; `-l <file>`; `-b`; a start with a second file name (a
  tab); Windows; a build without cairo; the `Tip of the day` over a start line with a print
  and no `-q` (with `-q` the start ends before the tip is asked).
- The user's own start line (`./sky130A/run.sh <sheet>`) cannot print from the start line:
  it hands the sheet to the rc by a variable, so xschem has "no sheet named" and a print
  option ends with 1 (read from `sky130A/run.sh` and the block; before and after the same).

File dialog (`tests/headless/test_file_dialog_tilde_names_2191.tcl`, `p/p6_look_dialog.tcl`):
- Open, Merge, Save as, PNG export, each with its door's list pattern; a click, `OK`, Return
  in the field, a double click, two names selected; typed `~`, `~/sub/t.png`, `~root/t.png`;
  `Up` after a click; the Fuzzy field; the Search field emptied;
- File > `Save as` > `Legacy Xschem` by the menu, in the user's form at 1366x768 and
  1920x1080: the dialog comes up, `OK` and `Cancel` are in view.
- NOT tried: the symbol chooser (`Insert symbol`, the dialog that does not wait); a second
  tab while the dialog is up (the dialog's wait and its mark are not touched); a replay of a
  session log that opened `~x.sch` (the line holds the full path).

## Cards

### Decisions that are the user's (open; none is built beyond its narrow reading)

- **`M-O1` (issue 2189, Open 1).** `--png` or `--svg` on the start line with a window and
  NO `--plotfile`: today the start never ends and writes nothing (before and after; ended by
  the trial's limit, `out/p4_before2.txt`, `out/p4_after2.txt`). `plot-file`: write
  `plot.png` / `plot.svg` in the folder xschem was started in, as `--svg` and `--pdf` do
  without a display. `dialog`: take the wait away there too; the dialog `Select destination
  file` then comes up from the start line, as `--pdf` with a window and no `--plotfile` does
  today (a makefile stands at it until its own `timeout` ends it; my F2, "a TERM does not end
  it", was NOT reproduced by the second reader: 8 of 8 such starts ended within a second of
  the TERM on both builds, so that is no reason against `dialog`). `leave` (built). **OPEN,
  second batch. My recommendation: `plot-file`, on its own reason: it is what `--nogui` does
  today (a makefile gets a file and an end, and asks nobody).**
- **`M-O2` (issue 2190, Open 1).** The other failures of the start line (a `--tcl` or
  `--command` script that raises, a simulation that does not start) end with 0. `code`: give
  them a code too. `leave` (built; nothing measured there). **OPEN. No recommendation.**
- **`M-O3` (issue 2191, Open 1).** A double click, or Return with the keyboard in the list,
  on a file called `~` or `~` and a user's name (`~root`) does nothing (those two doors ask
  first whether the name in the field is a folder, read from the folder xschem runs in:
  older). `take`: they take the file as `OK` does. `leave` (built). **OPEN. My
  recommendation: `leave` (a file of that name is rare, and `OK` works).**

### Confirm cards (built as my reading; each can be taken back alone)

- **`M-C1` (ruling 4 of the plan, CONFIRM).** A name read from the folder's list is plain; a
  name the designer types with `~` in front is their home folder. Built as: the click notes
  the name it put in the `File:` field; `~...` in the field is "typed" unless it is that
  name, letter for letter; the note is forgotten when the list is made again. Measured:
  click `~root` + `OK` -> `<folder in view>/~root` (row D5); click `~` + `OK` -> `<folder
  in view>/~` (D6); typed `~` + `OK` -> the home folder, the dialog stays (H2); typed
  `~root/t.png` -> `/root/t.png` (H4); click `~`, `Up`, typed `~` -> the home folder (H3).
  To take back: `file_dialog_typed_home` answers by the first letter alone.
- **`M-C2`.** The sentence of a `--svg` print that wrote nothing is said on the standard
  error at the start line (the card says "the sentence wherever the standard error goes";
  the SVG writer had no sentence there, only `can not open file: <file>`). Both lines are
  printed. To take back: the one line added to `export_not_written` goes, and
  `export_refused`'s condition returns to what it was.
- **`M-C3`.** `main()` keeps the standard error for a start line with a print, and it is in
  force for the whole block of the print: the line of a print with no sheet named and the
  lines of a start ended by a signal during the print reach a makefile's log too. To take
  back the first: move `start_line_stderr(1);` below the check of the sheet's name.
- **`M-C4`.** "Wrote nothing" is read from the writers: the code is 0 only when a writer
  said that the file is there (`export_wrote`). So a PDF whose conversion failed ends with
  1, and a `-n` netlist's 10 is kept over a print's 1. A build without cairo cannot say
  whether its picture was written: `--png` with a window keeps 0 there (in the issue's
  Limits; not built here: this build has cairo).
- **`M-C5`.** The `Fuzzy:` field (it raised at the first letter in a dialog that lists by
  ending, and lost a file inside a folder called `~dir`) and the `Search:` field emptied
  were cured with the dialog: same cause, three lines.
- **`M-C6`.** Rows C1 and C2 of issue 2157's suite pinned the exit code 0, and the proof of
  the quiz question `file-dialog-tilde-is-home` quoted a line of `file_dialog_entry_enter`:
  both follow the new code.

### Look cards (hand steps from the first line)

The start of all three, in a terminal at the root of the tree:

```
rm -rf ~/r12try_m
mkdir -p ~/r12try_m/pics ~/r12try_m/word
cp xschem_library/examples/nand2.sch ~/r12try_m/word/ && touch ~/r12try_m/word/'~$report.docx'
```

**`look-the-start-lines-png-and-svg-print-write-their-file-and-end`** (issue 2189)
1. On one line: `./src/xschem -q --norecent --png --plotfile ~/r12try_m/pics/x.png xschem_library/examples/nand2.sch ; echo "exit=$?"`
   A window comes and goes; after xschem's own start lines the terminal prints `exit=0` and
   the prompt is back. (Before: the window stayed and the prompt did not come back.)
2. `./src/xschem -q --norecent --svg --plotfile ~/r12try_m/pics/x.svg xschem_library/examples/nand2.sch ; echo "exit=$?"`
   The same: `exit=0`.
3. `ls ~/r12try_m/pics` shows `x.png  x.svg`. Open `x.png` in a picture viewer: the NAND
   gate, the whole sheet with its title block.

**`look-a-start-lines-print-that-wrote-nothing-ends-with-1`** (issue 2190)
1. On one line: `./src/xschem -q --norecent --pdf --plotfile ~/r12try_m/nowhere/x.pdf xschem_library/examples/nand2.sch ; echo "exit=$?"`
   After xschem's own start lines the terminal prints `Nothing was written: the folder <your
   home>/r12try_m/nowhere is not there. Export again and choose another folder (export)` and
   `exit=1`. (Before: the sentence and `exit=0`.)
2. As a makefile does it, on one line: `./src/xschem -q --norecent --pdf --plotfile ~/r12try_m/nowhere/x.pdf xschem_library/examples/nand2.sch > ~/r12try_m/log 2>&1 ; echo "exit=$?" ; cat ~/r12try_m/log`
   The terminal prints `exit=1` and then the log's one line, the sentence of step 1.
   (Before: `exit=0` and an empty log.)
3. `./src/xschem -q --norecent --pdf --plotfile ~/r12try_m/pics/x.pdf xschem_library/examples/nand2.sch ; echo "exit=$?"`
   prints `exit=0`, and `ls ~/r12try_m/pics` shows `x.pdf`.

**`look-a-file-with-a-tilde-in-front-no-longer-takes-the-file-dialog-away`** (issue 2191)
1. `./src/xschem --norecent ~/r12try_m/word/nand2.sch`. Close the `Tip of the day` if it
   comes up.
2. File > `Save as`. In the form `Save As (schematic)` press the button `Legacy Xschem`.
   The dialog `Save file` comes up; its right list shows `~$report.docx` under `nand2.sch`,
   and the `File:` field reads `nand2.sch`. (Before: after `Legacy Xschem` nothing came up
   and nothing was said.)
3. Press `Cancel`. To leave: File > `Quit Xschem`, then `rm -r ~/r12try_m`.

To leave after the first two cards: `rm -r ~/r12try_m`.

Rehearsed off screen: cards 1 and 2 as typed (their lines through
`tests/headless/gated_xschem.sh` in place of `./src/xschem`, on a terminal of the trial's own
and with the outputs sent to files, HOME a copy of the user's settings, 1920x1080 and
1366x768: `out/p5_after_1920.txt`, `out/p5_after_1366.txt`; on the code before:
`out/p5_before_1920.txt`); card 3 by the menu and the button (`out/p6_after_1366.txt`,
`out/p6_after_1920.txt`; before: `out/p6_before_1366.txt`). NOT rehearsed: the picture
viewer of card 1 step 3 (the picture was read here: `w/p5_after_1366/ok/a.png`).

## Gaps I know of

- Nothing was tried on a designer's own screen; every start was off screen (a private Xvfb
  with openbox), the "terminal" was one that `script` made.
- No row holds the no-`--plotfile` start with a window (a row there would pin a start that
  never ends); the probe `p/p4_noplotfile.tcl` holds it.
- No row drives a build without cairo, Windows, `-l <file>` or `-b`.
- The file dialog's rows click and type through generated events and the dialog's own procs;
  the look card was rehearsed through the menu and the form's button, not with a pointer.
- The symbol chooser (the dialog that does not wait) was not driven with a `~` file.
- Rows H1 to H4 ("typed is the home folder, as before") are red on the code before only
  because no dialog comes there; that they hold what issue 2157 built is shown by issue
  2157's own rows H1 to H6 (green before and after) and by the sabotage `p/p3_sab.tcl`.
- I did not run the full regression (the driver's), nor any suite beyond the family, the
  suites a grep of my procs and files found, and the fences.

## Findings

### F1 (LOW, older, not made by the item; met on the road of issue 2157's rule)
A folder that cannot be read, typed in the dialog's `File:` field: `/root` and Return, or
`~root` and `OK` (which issue 2157 reads as that user's home folder): the dialog's own code
raises `couldn't read directory "/root/": permission denied` (a Tk error box in the
product), and the dialog stays where it was. The same on the code before
(`out/p9_before.txt`, `out/p9_after.txt`; probe `p/p9_findings.tcl`). Cause: the two `glob`
lines of `setglob` raise on a folder without the right to read (`-nocomplain` does not cover
that). Cure's size: a `catch` around them, two lines, and one sentence. Not cured: not on
this item's cards.

### F2 (MEDIUM, older; on the road of card M-O1's option `dialog`) -- NOT REPRODUCED, withdrawn
The second reader (`/home/analog/gbs15/driver/verify12_M1.md`, "Not a finding") started
xschem with `timeout -k 15 8` as its own parent, standing at this dialog, at any file dialog,
at a message box and idle, on both builds: all eight ended 0.5 to 0.9 s after the TERM. My
trial polled `/proc/<pid>` of a `timeout` started with `exec ... &` from a probe xschem on the
same display; why that one stayed was not found. What I wrote then, kept as written:

An xschem that stands at the file dialog the start line's print put up is not ended by a
TERM. `xschem -q --pdf <sheet>` with a window and no `--plotfile` (as a makefile starts it)
puts up `Select destination file` and waits; the trial's `timeout 20` sent TERM, xschem
printed `FATAL: signal 15` and was still there 30 seconds later, until its display went
(`out/p4_before2.txt` on the code before, `out/p4_after2.txt` after: the same). Not
looked into further (whether any xschem at a file dialog does this, or only this start).
A makefile that guards such a line with `timeout` is not freed by it. Not cured; it is why
card M-O1's `dialog` is not my recommendation.

### F3 (LOW, older, read and driven once)
The `Fuzzy:` field of the file dialog lists an autosave file (`cell~.sch`), which the
dialog's plain list hides (`out/p9_after.txt`, case 2; the same before). `fuzzy_walk` does
not ask `is_backup_file`. Cure's size: one line. Not cured.

### F4 (paper)
Card `a-folder-that-holds-a-file-whose-name-starts-with-a-tilde-...`: its "Today" said that
File > `Open`, `Save as` and every export dialog raise beside `~x` or Word's lock file.
Measured: `Save as` and `Merge` do; `Open` and the export dialogs came up beside Word's lock
file and failed only beside a `~` file with a listed ending. Issue 2191 says what was
measured.

## What the driver must decide

1. Card **M-O1**: `--png`/`--svg` with a window and no `--plotfile` still never end (left as
   before; `plot-file` recommended).
2. **F2** (MEDIUM, older): a start that stands at the print's file dialog is not ended by TERM.
3. The older look card `look-the-start-lines-pdf-print-with-a-window-says-its-sentence-on-the-terminal`
   (try12, entry 41) now ends with `exit=1`: its step 2 and `today` need the new text (in
   `## Join`); run as typed after my change (`out/p7.txt`).
4. Issue 2157's file still says in its Limits and Open 1 what issues 2189 and 2190 cured; I
   did not edit another item's paper.
5. The ledger holds an open `rule 2157` (the eleventh round's hand-over); my three cards are
   the user's answers of 10 December to parts of it. Said under `## What was run`, with how
   each card is taken back if point 76 is read to cover it.
6. **F1**, **F3** (LOW, older) and cards M-O2, M-O3: as written.
8. After the repair pass (`## Repair pass (rulings12_M1)`, the last section): the new OPEN
   card **M-O4** (a start line with NO print and a sheet that is not there; recommendation
   `build`, second batch) and the two new CONFIRM cards **M-C8**, **M-C9**; my F2 is
   withdrawn, my F1 and F3 are built.
7. Confirm card **M-C7** (section `## Second pass`): the start line
   says one line of its own where a writer wrote nothing and said nothing (a device with no
   room left); and `--nogui --svg` no longer leaves two lines of a failed wait.

## What was run

Builds: `nice -n 15 ionice -c 3 make -C src`, serial, three times (the last at 10:09: rc 0,
no warning in my files; `out/make3.log`). Every start behind
`sh /home/analog/gbs15/R12/ok_to_run.sh &&`, at `nice -n 15 ionice -c 3`, with
`env -u DISPLAY AUDIT_DISPLAY=private`; one process tree at a time. The guard never waited
(0 s).

After the last build, and after the last change of a suite (10:20):

- `run_suites.sh --nogui`, 22 suites, all PASS (`out/runA_nogui.log`):
  `test_start_line_png_svg_end_2189` (4), `test_start_line_print_exit_code_2190` (11),
  `test_file_dialog_tilde_names_2191` (3), `test_export_names_say_nothing_written_2157` (15),
  `test_export_that_writes_takes_line_away_2158` (9), `test_terminal_doors_no_terminal_said_2159`
  (14), `test_working_folder_put_back_2160` (14), `test_typed_reload_and_clear_ask_2029` (11),
  `test_png_pdf_export_no_folder_said_2060` (13), `test_backup_hidden`,
  `test_preview_name_inject_1601` (20), `test_issue_stamp` (102), `test_home_isolation` (123),
  `test_startup_quiz` (642), `test_registered_banner_1626` (10), `test_no_untitled_litter`
  (21), `test_ase_simchoice_1395` (31), `test_fluid_capture_1817`,
  `test_ev_precision_bound_1606` (68), `test_rdw_window_1245` (214), `test_snprintf_fmt_1608`
  (48), `test_ase_saved_results_1705` (79). The last three before it are the suites that
  compile C files of the tree alone (point 87).
  The `skip:` lines of my suites on this arm: `W1 to W5 the start line's print with a window
  needs a display`; `G1 G2 G3 ...`, `S1 a session that stays after the print needs a
  display`; `D1 to D9, H1 to H4, F1 to F3 the file dialog needs a display`.
- `run_suites.sh` (the display arm, a private Xvfb at 1920x1080 under openbox), 16 suites,
  all PASS (`out/runB_gui.log`): 2189 (9), 2190 (15), 2191 (23), 2157 (34), 2158 (13), 2159
  (25), 2160 (18), 2029 (57), 2060 (26), `test_open_asks_already_open_once_2109` (11), 1601
  (38), `test_startup_quiz` (727), `test_no_untitled_litter` (21), `test_ase_simchoice_1395`
  (31), `test_fluid_capture_1817`, `test_ase_saved_results_1705` (92). No `skip:` line of my
  three suites on this arm. (`test_issue_stamp`, `test_home_isolation` and
  `test_registered_banner_1626` stand in `hcases` alone.)
- `run_suites.sh --logdir`: 2189 (9), 2190 (15), 2191 (23), 2157 (34), all PASS
  (`out/runC_logdir.log`); no `skip:` line.
- `test_file_dialog_tilde_names_2191` once more on the three arms after its poll got one
  more condition (the list in view): 23, 3, 23 (`out/s2191_last_*.log`).
- The fences once more after the last paper: see `## Last step`.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- The quiz bank and the three suites: `info complete` 1. Both lists of
  `tests/run_regression.tcl` parse, hold my three entries each, and end with
  `headless/test_no_untitled_litter` (so `planned_cases` grows by 6).

On the code before (`XSCHEM=/home/analog/g11z/src/xschem`): the reds of `## Rows`.

Probes (all in `/home/analog/gbs15/R12/M/p/`, what they printed in `out/`):
- `p1_start.tcl`: 30 start lines, before and after (`p1_before_gui.txt`, `p1_after_gui.txt`).
- `p4_noplotfile.tcl`: no `--plotfile`, before and after the last cut (`p4_before2.txt`,
  `p4_after2.txt`; `p4_after.txt` is the first cut, where the dialog came).
- `p5_userform.sh`: the cards' lines in the user's form, after at 1920x1080 and 1366x768,
  before at 1920x1080. Before: `--png`/`--svg` 124 (the limit), `--pdf nowhere` exit 0 with
  the sentence on the terminal and none in the makefile's file. After: 0 with the file; 1
  with the sentence, on the terminal and in the file.
- `p6_look_dialog.tcl` (`p6_run.sh`): the look card of issue 2191 by the menu, after at both
  sizes, before at 1366x768 (no dialog, `user "x" doesn't exist` in `errorInfo`).
- `p7_oldcard.sh`: the older look card as typed, after: the three start lines it quotes, the
  sentence once, `exit=1`.
- `p8_makefile_log.tcl`: the makefile's log whole: one line, the sentence; exit 1. A print
  that writes: exit 0, an empty log.
- `p9_findings.tcl` (F1, F3), `p10_dblclick.tcl` (card M-O3: a double click on `~root` and on
  `~` leaves the dialog standing; `OK` then takes the file).
- `p3_sab.tcl`, `p3b_sab.tcl`, `p3c_sab.tcl`: the three parts of issue 2191's cure taken out.
- Time: the list's filter over 5000 names, 2.4 ms before and 2.3 ms after (`p/t1_time.tcl`,
  the same answer); a start line's print with a window, 0.3 s.

Searched before building (points 76 and 86): `doc/claude/issues` for the marks `THE RULING IS
STILL THE USER'S` and `for me` together with `plotfile`, `exit code`, `exit status`,
`tilde`, `file dialog`, `--png`, `--svg`: three files, none on these subjects (0812: the raw
file's `~/`; 0618: the simulation log; 0829: the netlisters' folder list).
Kept by the brief as the user's: what a TYPED `xschem print` answers (issue 2157, Open 2):
not changed (row S2 of the 2190 suite, row S1 of 2157's).

The ledger, said plainly: I first read it with `sh tests/headless/owed.sh show`, which fails
on that script, and took its empty answer for "nothing"; read again with the script itself
AFTER the build (`out/owed_show.txt`, read only), it holds three entries on this ground: the
open `rule 2157` and `rule 2060` (the eleventh and tenth rounds' hand-overs of those issues,
waiting 0 and 1 days) and the look entry `a_tilde_a_link_and_a_brace_in_the_file_dialog_of_an_2157`.
None is a question the user kept by name. The three cards I built are answers the user gave
on 10 December (`chosen12.md`, by card id) to things issue 2157 holds: its Open 1 (the exit
code) and the defect cards Y-D1 and Y-D4; ruling 4 of the plan confirms the tilde. What
`rule 2157` still holds beyond them (Open 2 the typed print, Open 3 a PDF onto a link, Open
4 a brace) is not touched. The look entry's card types every name (`~/...`, `~` alone): its
steps read the same after my change (issue 2157's rows H1 to H6 hold them). If the driver
reads point 76 as covering `rule 2157`: each card can be taken back alone (the block of
`Tcl_AppInit()` and `main()`'s `if` for 2190; the two waits for 2189; the file dialog's
procs for 2191).

Choices I took that no card and no ruling names: the confirm cards M-C2 to M-C6, and the
three `leave` readings of the open cards.

## About my own runs

- Rows and probes whose red is a start that never ends wait out their own `timeout` (30 to
  60 s each); the red-first run of the two start-line suites was given `SUITE_TIMEOUT=700`.
  Nothing was ended by a signal of mine; no `kill`, `pkill` or `killall` was run.
- `p8_makefile_log.tcl` raised at its first run (a redirection word in the wrong place);
  corrected and run again.
- One first cut was taken back: the wait removed also where no `--plotfile` is given
  (`out/p4_after.txt`); see "What changed that nobody asked for", 7.
- The session logs of the user-form probes (the card's line has no `--nolog`) went into my
  folder (`TMPDIR=<my folder>`); each copy of the user's settings was removed after its run.
- `git status --short` after the runs shows only the files below; no file was left in the
  tree by a run (`untitled~.sch`, `plot.*`).

## Files changed (`git status --short`; nothing committed)

```
 M doc/claude/TEST_LESSONS.md
 M src/action_registry.tcl
 M src/globals.c
 M src/main.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_export_names_say_nothing_written_2157.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2189-the-start-lines-png-and-svg-print-with-a-window-write-their-file-and-end.md
?? doc/claude/issues/2190-a-start-lines-print-that-wrote-nothing-ends-with-1-and-says-so-on-the-standard-error.md
?? doc/claude/issues/2191-a-file-whose-name-starts-with-a-tilde-no-longer-keeps-the-file-dialog-away.md
?? doc/claude/left_1915_batch/receipts/R12-M-fix.md
?? tests/headless/test_file_dialog_tilde_names_2191.tcl
?? tests/headless/test_start_line_png_svg_end_2189.tcl
?? tests/headless/test_start_line_print_exit_code_2190.tcl
```

## Last step

After the last change of any file but this receipt (row N2 of the 2189 suite got its name as
a pin, 10:26), `run_suites.sh`, all PASS:
- `--nogui` (`out/last_nogui.log`, 10:23 to 10:25): `test_start_line_png_svg_end_2189` (4),
  `test_start_line_print_exit_code_2190` (11), `test_file_dialog_tilde_names_2191` (3),
  `test_export_names_say_nothing_written_2157` (15), `test_issue_stamp` (102),
  `test_home_isolation` (123), `test_startup_quiz` (642), `test_registered_banner_1626` (10),
  `test_ase_saved_results_1705` (79), `test_no_untitled_litter` (21).
- `test_start_line_png_svg_end_2189` with `test_registered_banner_1626` after the row's new
  name, on the three arms (`out/s2189_last_*.log`): 9 and 10, 4 and 10, 9 and 10.
- `git status --short`: the 17 lines of `## Files changed`, nothing else.

Not done: nothing of the three cards is left half built. What is open is on the cards
(M-O1, M-O2, M-O3) and in the findings (F1 to F3, all older).

## Second pass (10:28 to 10:50 by `date`): one more probe, two repairs, the rows that hold them

This section is newer than everything above it; where the two differ, this one holds.

**The probe** `p/p11_more.tcl` (`out/p11.txt`, first block: the build of `## Last step`) started
the print as a makefile does in states the suites did not hold, and printed the WHOLE standard
error of each start:

| start (as a makefile starts it) | the build of `## Last step` | now |
|---|---|---|
| `--nogui --svg --plotfile pics/top.svg` (written) | exit 0, file, TWO lines: `tcleval(): evaluation of script: tkwait visibility .drw failed` and `invalid command name "tkwait"` | exit 0, file, nothing |
| `--nogui --svg --plotfile /dev/full` (the code before the round: exit 0, nothing; row E6 there) | exit 1, the two `tkwait` lines, no sentence | exit 1, the start line's own line |
| window, `--png --plotfile /dev/full` | exit 1, NOTHING said | exit 1, the start line's own line |
| a name that is a folder (`--pdf` with `--nogui`, `--png` with a window) | exit 1, the sentence | the same |
| `--png --plotfile pics/top.png`, a name relative to the folder xschem is started in (the quiz's form), window | exit 0, the file in that folder | the same |
| `--nogui --pdf --plotfile out/top.pdf`, no folder `out` | exit 1, the sentence with the whole path | the same |
| `--nogui --pdf` and `--nogui --svg` with no `--plotfile`; `--pdf --plotfile ok/a.ps` | (not started) | exit 0, `plot.pdf` / `plot.svg` in the folder of the start / the PostScript file; nothing said |

Two things there were mine to repair:

1. **My own change made noise.** `--nogui --svg` has always asked for the wait
   (`tkwait visibility .drw`) where there is no Tk: it raised, and `tcleval()` printed two
   lines. As a makefile starts it those lines went to nowhere; with issue 2190 keeping the
   print's standard error they landed in the makefile's log, on every print that WROTE its
   file. Row K1 said "ends with 0 and says nothing" and was green: its helper kept only the
   lines it knew. Cure: the SVG arm's wait is under `if(has_x)` (`Tcl_AppInit()`); the lines
   are gone, on a terminal too. The helper `startline` now names the first line it does not
   know (`OTHER: ...`, in the makefile form), K1 reads "leaves the file its standard error was
   sent to empty", and row N2 of the 2189 suite, which PINNED the two lines ("a pin, not a
   wish"), is turned: it now asks that they are gone (red on the code before: they are there).
2. **A code of 1 with no word.** A writer that fails while writing (a device with no room
   left) says nothing, in a session too (issue 2158 made it "not written" for the status
   line; issue 2157's Limits name it). At the start line that was `exit 1` alone. Cure: the
   mark of the start line now reads `said` once `export_not_written` or the picture's
   no-display arm has said a line, and the block that sets the exit code says one line of its
   own when the mark still reads `1`:
   `Nothing was written: the write into <--plotfile> did not end well. Look for room on the device, then export again (export)`
   (with no `--plotfile`: `Nothing was written: the print did not end well (export)`).
   Rows E6 (`--nogui --svg` onto `/dev/full`) and G4 (window, `--png` onto `/dev/full`); both
   print `skip:` on a machine without `/dev/full`. `/dev/full` is opened and written into,
   never renamed onto: no `--pdf` is started there (a PDF is put in place by a rename, which
   for root would replace the device), and both rows check that it is still a character
   device afterwards.

The helper's wider reading also brought out what card M-C2 already says: for `--svg` a
makefile's log holds TWO lines, the SVG writer's own older `can not open file: <file>` and
the sentence. Rows E3, E5 and G1 now name both (the older line is put first by the helper,
whichever the C library let through first: a standard error sent to a file is buffered).

**Procs and functions of this pass** (also in the list at the top): `Tcl_AppInit()` (the
block `if(cli_opt_do_print)`: three hunks), `export_not_written` (one line). Suites:
`test_start_line_print_exit_code_2190.tcl` (helper `startline`; rows K1 reworded, E3, E5, G1
name the older line, E6 and G4 new), `test_start_line_png_svg_end_2189.tcl` (row N2 turned).
Papers: the two issue files, `TEST_LESSONS.md` (one entry at the end of section 1), the quiz
question `file-dialog-in-a-folder-with-a-tilde-file` (its words said that such a file took
"Open, Save as and every export dialog" away; measured, finding F4: Word's lock file took
Save as and Merge away, a `~x.sch` took Open; the words now say that. Its proof is unchanged).

**Confirm card `M-C7`.** The start line's own line, its words and when it is said (no writer
wrote, none said a word: a device with no room left; read from the code, not driven: a PDF
whose conversion failed, after the converter's own lines, and a dialog given up). The words
guess at the device. To take back: the `if(silent)` statement in `Tcl_AppInit()` goes; the
code stays 1.

**What changed that nobody asked for (this pass).** `--nogui --svg` no longer prints the two
`tkwait` lines, with `--pipe` (a terminal) either: an older noise, gone because the cure of
my own noise is the same line.

**Gaps of this pass.** A PDF onto a device with no room was not driven (see above). The
converter-failed and dialog-given-up roads of the new line are read from the code. The order
of the two `--svg` lines in a real makefile log is the C library's (sentence first, measured;
the rows do not pin it).

**What was run in this pass** (every start through the guard, niced, off screen; the guard
never waited):

- `make -C src`, serial, a fourth time (10:32): rc 0, no warning.
- `p/p11_more.tcl` before and after the repairs: `out/p11.txt`, two blocks (the table above).
- On the new build, all PASS, after the last change to code and suites:
  display (10:44): `test_start_line_print_exit_code_2190` (17 checks),
  `test_start_line_png_svg_end_2189` (9), `test_file_dialog_tilde_names_2191` (23),
  `test_export_names_say_nothing_written_2157` (34), `test_startup_quiz` (727);
  `--nogui` (10:43): the same five (12, 4, 3, 15, 642), `test_issue_stamp` (102),
  `test_registered_banner_1626` (10), `test_home_isolation` (123),
  `test_no_untitled_litter` (21);
  `--logdir` (10:44): the three suites of the item (17, 9, 23).
  These counts replace the ones written above for the 2190 suite (15 and 11).
- On the code before (`XSCHEM=/home/analog/g11z/src/xschem`), `--nogui` (10:40): the 2190
  suite 9 FAILED (E1 to E6, K2, K3, K4; E6 got `{0 {}}`: exit 0 and no line), 3 passed; the
  2189 suite 1 FAILED (N2: the `tkwait` line is there), 3 passed.
- On the code before, display: with the launcher's own limit both suites now end as
  `TIMEOUT ... (after 200s)` (every start with a window stands for its 40 or 60 seconds
  there, and G4 added one more); that is a named outcome of the code before, not a red of
  the new build (the display arm on the new build takes about 20 s a suite). The 2190 suite
  again with `SUITE_TIMEOUT=540`: 14 FAILED (E1 to E6, K2, K3, K4, G1 to G4, S1; G4 got `{124 {}}`: the start never ended, issue 2189), 3 passed (K1, S2, Z1), in about 4.5 minutes (10:49). The 2189 suite's rows with a window are the
  ones of the first pass (W1 to W4 red there, above).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` after the last edit
  of the issue files.
- `git status --short`: the same 17 lines as in `## Last step`.

**For the driver, added to the list of `## What the driver must decide`:** 7. Confirm card
**M-C7** (the start line's own line for a writer that said nothing; its words are mine), and
the two `tkwait` lines of `--nogui --svg` that are gone.

**Left behind and removed.** The 2189 suite's run that the launcher ended at its 200 s on the
code before left its scratch folder `tests/headless/.scratch/_start_png_svg_2189_<pid>` in my
copy; I removed it (10:49). No process of mine is left; the two throwaway test homes under
`/tmp` at that time belong to live runs of other sessions and were not touched. Time used:
09:33 to 10:50, about 77 of the 110 minutes; the guard waited 0 s.

## Repair pass (rulings12_M1)

After the second reading (`/home/analog/gbs15/driver/verify12_M1.md`, probes in
`/home/analog/gbs15/R12/Mv/`) and the driver's rulings (`/home/analog/gbs15/R12/rulings12_M1.md`),
11:31 to 11:54 by `date` (23 of the 75 minutes; the guard never waited). Nothing committed. This
section is newer than everything above it; where the two differ, this one holds. Probes of
this pass: `p/p12_pic.tcl` (`out/p12.txt`, two blocks: the build as it stood, the new build),
`p/p13_sab.tcl`, `p/chainA1.sh`, `p/chainA2.sh`; logs `out/r3_*.log`, `out/make5.log`.

### What is built, ruling by ruling

- **R1 (the reader's F1, HIGH, older): BUILT.** Without a display `--svg` prints the sheet.
  `Tcl_AppInit()`, the SVG arm of the block `if(cli_opt_do_print)`: `else zoom_full(0, 0, 1 +
  2 * tclgetboolvar("zoom_full_center"), 0.97);` after the wait that is asked only with a
  display. The full zoom with its bit 0 takes the area from the engine's own rectangle there
  (1000 by 700) and sets the zoom: one statement does what the PDF arm's two do. Measured
  (`out/p12.txt`): `--nogui -q --svg` of the two-resistor sheet: 3096 bytes, no device's
  name, md5 `4644e5e7` (the same for `nand2.sch`) -> 6145 bytes, both names, md5 `31ddbc04`, ten `<text` and thirty `<path` elements as the SVG with a window has; `nand2.sch`: 34518 bytes with 33 and 120 (the window's file: 34426 bytes with 33 and 120); `-x`: the same bytes as
  `--nogui`. With a window the bytes are what they were: the two-resistor sheet md5
  `53cf5153` (6137 bytes) and `nand2.sch` `4b96c3f2` (34426 bytes) before the pass,
  `53cf5153` and `4b96c3f2` after it; the PNG `ecb14767` before, `ecb14767` after.
  Rows (2189 suite): N1 (`svg with R1 R2`), N1x (`-x`, as a makefile starts it, the sheet and
  the same bytes as `--nogui`), W2 and W4 ask the names too, W3 asks that the start line's
  PNG and SVG are byte for byte the session's own export on that start.
- **R2 (the reader's F2, HIGH, older): BUILT for a start line that asks a print.**
  `Tcl_AppInit()`, in `if(cli_opt_filename[0])` before `remove_symbols();`: where a print is
  asked and the sheet's file cannot be opened (`my_fopen()`, the load's own test; a name
  from the web is left to the load), `start_line_stderr(1)`, one line, `exit 1`:
  `Nothing was written: the sheet <whole path> is not there or cannot be read. Check its name and the folder xschem is started in (export)`.
  No box, no file, with a window and without, with `-q` and without it. A sheet that is
  there and cannot be read gets the same line by the same test (row X1c). Rows (2190 suite):
  X1 (`--nogui`, `--pdf`, `--svg`, `--png`), X1b (a name without a folder is said with the
  folder of the start), X1c, X2 (window, `--png` and `--pdf`: ends inside the row's bound),
  X3 (a window, NO print: the box `Unable to open file` comes as before; the start's own
  `--tcl` sees `.alert` and ends it with 5), X4 (`--nogui -q`, NO print: exit 0, an empty
  log, as before). Not built, as ruled: `-q` or `-n` with no print; measured as a makefile
  starts it (`out/p12.txt`): `--nogui -q <not there>`: exit 0, nothing on either stream;
  `--nogui -q -n -o <folder> <not there>`: exit 1, no netlist, nothing on either stream; in
  issue 2190's Limits and its Open 2; card M-O4 below.
- **R3 (the reader's F3, LOW, mine): BUILT.** `start_line_print_code` (a static of
  `xinit.c`) is set to 1 where the print's mark does not read `wrote`, and joined at the `-q`
  exit (`if(!exit_code) exit_code = start_line_print_code;`). Rows L1 (a good netlist by
  `--command` and by `--script` after a print that wrote nothing: 1; the netlist is
  written), L2 (the print wrote, the netlist is good: 0, an empty log), L3 (a later netlist
  with an error: its own 10).
- **R4 (the reader's F4, LOW, mine): REWORDED.** The start line's own line no longer guesses:
  `Nothing was written: the write into <file> did not end well. Check that the folder is there, that it can be written and that the device has room, then export again (export)`
  (with no `--plotfile`: `Nothing was written: the print did not end well. Check that ...`).
  The same words after a converter that failed (read from the code). Rows E6, G4. The raw
  lines beside it for `~nosuchuser` are `export_refused`'s (a neighbour's, second batch):
  not cured, one Limits line in issue 2190.
- **R5 (my own F1 and F3, older): BUILT, one line each.** `setglob`: its first `glob` is
  under a `catch`: a folder that cannot be read gives an empty list, no error box, and the
  Command window says `The folder <folder> cannot be read: its list is empty. Choose another
  folder (file dialog)` (the dialog has no line of its own). Rows T5 (the list and the
  sentence, without a dialog) and U1 (typed in the `File:` field and Return: the dialog goes
  there with an empty list). `fuzzy_filter_files2`: the walk's names go through
  `filter_backup_files`: `Fuzzy:` no longer lists an autosave file. Row T4.
- **R6 (the reader's F7, rows): DONE.** The picture is read (R1's rows). Every start of the
  two start-line suites is bounded by `timeout -k 5 20` and a start that does not end reads
  `timed out` in the row. So that the display arm on the code before stays under the
  launcher's 200 s, rows G1 and G2 of the 2190 suite start `--pdf` and `--svg` only (a
  `--png` that wrote nothing with a window: G3, G4 and rows C1, C2 of the 2157 suite; a
  `--png` that wrote: the 2189 suite). On `/home/analog/g11z`, display arm, one run each:
  the 2189 suite reads `FAIL ... RESULT: 7 FAILED (3 passed)` in about two minutes (W1 to W4
  `timed out` and `no file`; N1, N1x the background alone; N2 the wait's line), the 2190
  suite `FAIL ... RESULT: 20 FAILED (6 passed)` in about two minutes (E1 to E6, K2 to K4,
  G1 to G4, X1, X1b, X1c, X2, L1, L3, S1; the starts that stand read `timed out`). Neither
  reads the launcher's `TIMEOUT` (`out/r3_before_2189.log`, `out/r3_before_2190.log`).
- **R7 (papers and cards; nothing built).** Below.

### Join of this pass

- `src/xinit.c`: three places, all in `Tcl_AppInit()` (the block `if(cli_opt_filename[0])`,
  the block `if(cli_opt_do_print)`, the block `if(cli_opt_quit)`), and one static above
  `start_line_stderr()`. Read at 11:45 in every copy of the round (`git diff 5482231da --
  src/xinit.c src/main.c`): only `/home/analog/g12d` has a hunk there, its one line in
  `create_new_tab()`, far from these.
- `src/xschem.tcl`: `setglob` and `fuzzy_filter_files2` only, both already on the item's
  list; no copy of the round has a hunk headed by one of the item's procs.
- `src/scheduler.c`, `src/svgdraw.c`, `src/save.c`: not touched (the sheet's test is made
  before `load_schematic()`, not in it; the SVG writer is not changed).
- `src/startup_quiz_bank.tcl`: one more question after the first of issue 2189 (topic
  `Start line`: three questions now).
- `tests/run_regression.tcl`: not changed by this pass.

### Rows seen red

- On the copy as it stood before this pass's code (the suites changed first, then run on the
  display arm with the old binary and Tcl, `out/r3_asitstands_D.log`): 2189 suite 2 FAILED
  (N1, N1x: `svg without a device's name (3096 bytes)`), 8 passed; 2190 suite 7 FAILED (X1,
  X1b, X1c: exit 0 and a file; X2: `timed out` twice; L1: 0 twice; E6, G4: the old words),
  19 passed (X3, X4, L2, L3 are controls, green before and after); 2191 suite 3 FAILED (T4:
  `cell.sch cell~.sch cell~.sym`; T5; U1), 23 passed.
- U1's first cut pressed `OK` (which closes the dialog on a typed folder path, older, not
  this row's road); it now presses Return, and its red by its own road is the sabotage
  `p/p13_sab.tcl` (the suite with `setglob`'s catch undone): `2 FAILED (24 passed)`, T5 and U1, U1 with `the hand raised: couldn't read directory
  ".../dark/": permission denied` (`out/r3_sab.log`; a first try of the probe did not parse
  and ran nothing: a named outcome, done again).

### Cards

Open (the user's; none built beyond its narrow reading):
- **M-O1** (issue 2189, Open 1): as above; OPEN, second batch, recommendation `plot-file` on
  its own reason. My F2 is withdrawn (not reproduced).
- **M-O2** (issue 2190, Open 1): as it was; OPEN, no recommendation (not built).
- **M-O3** (issue 2191, Open 1): as it was; OPEN, recommendation `leave`.
- **M-O4 (new; issue 2190, Open 2).** A start line with `-q` or `-n` and NO print that names
  a sheet that is not there. Today (measured, both builds the same): with a window it stands
  at the box `Unable to open file`; `--nogui -q`: exit 0 and no word on either stream;
  `--nogui -q -n`: exit 1, no netlist, no word. `build`: the print's cure there too (one
  line where the standard error went, 1, no box). `leave` (built). **OPEN, second batch. My
  recommendation: `build`.**

Confirm (built as my reading; each can be taken back alone): **M-C1** to **M-C6** as written
above, with these additions. M-C1: its untold corner is in issue 2191's Limits (the reader's
F6: a clicked `~` reads as typed once `Search:` or `Fuzzy:` makes the list again). M-C3: for
the time of the print the engine's own lines reach the log, also on a print that WROTE; the
reader found one in thirty prints of ten sheets (`get_surface_from_b64data(): failure
creating image surface from "image_data" attribute`, `0_examples_top.sch`, exit 0, the
picture written); accepted by the driver, in issue 2190's Limits. M-C4: the print's 1 is now
kept under a later netlist (R3). **M-C7**: the start line's own line with the words of R4.
New with this pass, CONFIRM: **M-C8** the line and the exit 1 for a print of a sheet that is
not there (R2; its words are mine; to take back: the block before `remove_symbols();`
goes); **M-C9** the sentence of a folder that cannot be read, said in the Command window
(R5; to take back: the `catch` in `setglob`).

Look cards: no step of the three cards changed its words in this pass (they start a print
that writes, a print into a folder that is not there, and the Save as dialog; the second
reader ran all three as typed at 1366x768, its section 7). Two steps are ADDED for what this
pass built, each rehearsed as typed at 1366x768 with HOME a copy of the user's settings, on
a terminal of the trial's own (`p/p14_newsteps.sh`, `out/p14_after_1366.txt`; the launcher in
place of `./src/xschem`, the sheet's path given whole):

- Card `look-the-start-lines-png-and-svg-print-write-their-file-and-end`, step 4:
  `./src/xschem --nogui -q --norecent --svg --plotfile ~/r12try_m/pics/n.svg xschem_library/examples/nand2.sch ; echo "exit=$?"`
  No window comes; the terminal prints `exit=0`. Open `~/r12try_m/pics/n.svg` in a browser:
  the NAND gate with its wires and texts, the whole sheet. (Before: an empty white page, for
  every sheet. This sheet has no graph: a sheet with graphs comes without them there, card
  M-O5 of the last pass.)
  Rehearsed: rc 0, 34518 bytes, 33 lines with `<text` and 120 with `<path`. The browser was
  not rehearsed.
- Card `look-a-start-lines-print-that-wrote-nothing-ends-with-1`, step 4 (a misspelt sheet):
  `./src/xschem -q --norecent --pdf --plotfile ~/r12try_m/pics/y.pdf xschem_library/examples/nand2x.sch ; echo "exit=$?"`
  No window stays and no box comes; the terminal prints `Nothing was written: the sheet
  <the folder you are in>/xschem_library/examples/nand2x.sch is not there or cannot be read.
  Check its name and the folder xschem is started in (export)` and `exit=1`; `ls
  ~/r12try_m/pics` shows no `y.pdf`. (Before: a box `Unable to open file` that waited for
  you.) Rehearsed: rc 1 within a second, the line once, no file, on the terminal and as a
  makefile starts it; `--png` the same.

As the second reader notes, every start of xschem with a window writes two lines in the
user's real `~/.xschem/geometry` (the place of the window); the cards' own folder is
`~/r12try_m`, removed by their last line.

### The doors of issue 2191, whole

File > `Open`, `Merge`, the compare dialog (`Schematic to compare with`), `Save as` (and the
Save As form's `Legacy Xschem`), the PNG, SVG and PDF export dialogs, and **Insert symbol's
dialog** (the one that does not wait: it comes up in such a folder, lists `~s.sym`, a click
puts the name in the field; driven by the second reader, not by a row of mine). `Choose
symbol` and the two Insert symbol keys ask the same proc and list (read, not driven).

### What changed that nobody asked for (added to the seven above)

The second reader's four:
8. An engine's line of the picture's draw reaches a makefile's log on a print that wrote
   (one of thirty prints; card M-C3).
9. For `--plotfile '~nosuchuser/...'` the log holds four raw lines of `export_refused` and
   `convert_to_pdf` beside the start line's own line (before: nothing, exit 0). The own
   line no longer guesses a cause (R4); the raw lines are the neighbour's.
10. A sheet called `~x.sch` can now be opened by the dialog, and then reads `./~x.sch` in
    the title and in Save as's field (issue 2191's Limits).
11. Insert symbol's dialog comes up in such a folder too.

This pass's own:
12. `--nogui --svg` and `-x --svg` write another file than before: the sheet (R1, ruled).
13. A start line with a print and a sheet that is not there ends with 1 also WITHOUT `-q`
    and with a window (before: the session went on at a box). Ruled (R2).
14. In the file dialog a folder that cannot be read no longer raises, and `Fuzzy:` no longer
    lists autosave files (R5, ruled).

### What was left out, and why

- `-q` / `-n` with no print and a sheet that is not there: ruled "not built here" (M-O4).
- The raw lines for `~nosuchuser`: the neighbour's ground (second batch).
- No quiz question for R5's two one-line cures (a designer meets them rarely; the question
  of issue 2191 stands); R1 is in the first question's `why` and proof, R2 has a question of
  its own (`start-line-print-of-a-sheet-that-is-not-there`, topic `Start line`).
- No row drives a PDF whose conversion fails, a dialog given up at the start line, a folder
  as the sheet's name, or a sheet from the web with a print (read from the code).
- Issue 2157's file (its Limits and Open 1) is still not edited by me.

### What was run in this pass (each start through the guard, niced, off screen)

- `make -C src`, serial (11:39): rc 0, no warning (`out/make5.log`).
- The copy as it stood, display arm, the three suites with the new rows (11:39): the reds
  listed under "Rows seen red".
- The new build, all PASS, after the last change to code and suites (`p/chainA1.sh`, 11:41 to
  11:45):
  `--nogui` (`out/r3_N.log`): `test_start_line_png_svg_end_2189` (5 checks),
  `test_start_line_print_exit_code_2190` (19), `test_file_dialog_tilde_names_2191` (5),
  `test_export_names_say_nothing_written_2157` (15),
  `test_export_that_writes_takes_line_away_2158` (9),
  `test_terminal_doors_no_terminal_said_2159` (14), `test_working_folder_put_back_2160` (14),
  `test_png_pdf_export_no_folder_said_2060` (13), `test_startup_quiz` (643),
  `test_issue_stamp` (102), `test_home_isolation` (123), `test_registered_banner_1626` (10),
  `test_no_untitled_litter` (21);
  display, a private Xvfb at 1920x1080 under openbox (`out/r3_D.log`): the same eight and
  the quiz: 10, 26, 26, 34, 13, 25, 18, 26, 728;
  `--logdir` (`out/r3_L.log`): the three suites of the item: 10, 26, 26;
  display at 1366x768 (`AUDIT_SCREEN=1366x768x24`, `out/r3_S.log`): 10, 26, 26.
  These counts replace every earlier count of the three suites in this file.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (issue 2190's stamp
  now reads `open=2`).
- `p/p12_pic.tcl` on the build as it stood (11:35) and on the new build (11:45): `out/p12.txt`.
- The code before the round (`XSCHEM=/home/analog/g11z/src/xschem`), display arm, the
  launcher's own limits, one run each (`p/chainA2.sh`, 11:45 to 11:49): the 2189 suite
  `7 FAILED (3 passed)`, the 2190 suite `20 FAILED (6 passed)`; no `TIMEOUT`.
- The sabotage `p/p13_sab.tcl` (11:49): `2 FAILED (24 passed)`.
- At the end: `git -C /home/analog/g12m status --short` 17 lines, none a `plot.*`;
  `git -C /home/analog/g11z status --short` nothing. Every start of this pass that prints
  had a `--plotfile` in a folder of the run's own, and the suites' starts stand in a scratch
  folder of their own (rows Z1 of both suites ask that it is left empty). No run outlived
  its `timeout`; no signal was sent by me.
- After the last edit of a paper (11:52): `--nogui` `test_issue_stamp` (102), `test_registered_banner_1626`
  (10), `test_home_isolation` (123), `test_no_untitled_litter` (21): all PASS; `issue_stamp.tcl` ok.
- The two added look steps as typed at 1366x768 (`p/p14_newsteps.sh`, 11:50): as written under "Cards".
- No process of mine is left (the three `run_suites.sh` processes alive at 11:53 are another
  item's, in `/home/analog/g12k`); `tests/headless/.scratch` of my copy is empty.

## Last pass (rulings12_Mc)

After the closing read (`/home/analog/gbs15/driver/verify12_Mc.md`, probes in
`/home/analog/gbs15/R12/Mv/c1/`, read only) and the driver's rulings
(`/home/analog/gbs15/R12/rulings12_Mc.md`), 12:27 to 12:40 by `date` (13 of the 35 minutes; the
guard never waited). Nothing committed. This section is the newest; where it differs from
the ones above, it holds. Logs: `out/r4_*.log`, `out/make6.log`; the chain `p/chainB.sh`.

### What is built, ruling by ruling

- **L1 (the reader's F1, MEDIUM, made by my repair pass): BUILT, the first way the ruling
  names: the load's own result read after it.** In `Tcl_AppInit()`, block
  `if(cli_opt_filename[0])`: the block that opened the file itself before the load is gone;
  the start line's call became `load_schematic(1, fname, !cli_opt_do_netlist,
  !cli_opt_do_print)` (its fourth argument, `alert`, is read in one place of the load: the
  box and the engine's line for a sheet it could not open), and right after it `if(cli_opt_do_print
  && !file_loaded)` says the one line and ends with 1. Why this and not the smaller cure:
  it is no wider (one argument and four lines, nothing changed in `save.c`), and it cannot
  drift from the load: the trimmed name, a generator's sheet, a sheet from the web and
  whatever the load learns to take later are answered by the load itself. A start line with
  no print passes 1 as before. Rows (2190 suite), each by the real start line with
  `--pdf --plotfile <file>.ps` so that the sheet's names are read in the file, green on the
  code before the round and red on the copy as it stood: X5 (`schematicgen.tcl(inv)` with
  `--nogui`: exit 0, an empty log, the names `m1` and `m2`), X6 (a blank after the name, and
  a tab: `R1` and `R2`), X7 (both with a window). X1 to X4 stay green.
- **L2 (F6, LOW, mine): BUILT.** `setglob` says the sentence when the folder is met, not at
  every remake of its list: one condition on `::file_dialog_unreadable` (the folder last
  said, without a trailing `/`); a list that could be read empties the note, so the folder
  met again is said again. Row T5 now makes the list three times (one sentence), then
  another folder and this one again (two).
- **L3 (F3, rows): DONE.** Rows G1p (`--png` with a window into a folder that is not there:
  1 and the sentence once) and G2p (`--png` with a window that wrote: 0, the picture, an
  empty log) are back as rows of their own. What I wrote in the repair pass, that rows C1
  and C2 of the 2157 suite hold a `--png`, was untrue (both start `--pdf`); and W1 and W4 of
  the 2189 suite read the PNG by its size: the row that reads it by bytes is W3 alone.
  The 2190 suite on the code before the round, display arm, the launcher's own bound:
  `FAIL ... RESULT: 22 FAILED (9 passed)` in 171 s (129 s before these rows; the bound is
  200 s, so the margin is about half a minute at a load of 9 to 13: that copy is no gate).
  Red there: E1 to E6, K2 to K4, G1, G1p, G2, G2p, G3, G4, X1, X1b, X1c, X2, L1, L3, S1;
  green there: K1, X3, X4, L2, S2, Z1 and the three rows of L1, X5, X6, X7 (the code before
  the round printed those sheets: that is what the rows hold).
- **L4 (papers and cards; nothing built).** F2: issue 2189's first Limit and its new Open 2
  (stamp `open=2`), the quiz's `why` (`start-line-png-svg-with-a-window`: devices, wires and
  texts; the graphs are left out) and look card 1's step 4 above say what is true; card M-O5
  below. F4: in issue 2190's Limits the three stale sentences are corrected (the dialog
  given up, the words that "guess", the converter: with the reader's measurement) and the
  missing one is added (a sheet from the web; with L1 it is the load's answer there too).
  F5: one Limits line in issue 2190 (a command that ends xschem itself gives its own code).
  F7: card M-C8 below. Issue 2190's text on the sheet that is not there says the load's own
  answer; issue 2191 says "once while that folder stands".

### Rows seen red

On the copy as it stood before this pass's code (the suites changed first; display arm,
`out/r4_asitstands_D.log`): the 2190 suite `3 FAILED (28 passed)`: X5, X6, X7, each exit 1
and the line "is not there or cannot be read" for a sheet that is there (G1p and G2p are
rows put back: green); the 2191 suite `1 FAILED (25 passed)`: T5, the sentence three times.

### Cards

- **M-O5 (new; issue 2189, Open 2). OPEN, second batch. My recommendation: `build`.** Without
  a display `--svg` leaves out the sheet's graphs and says nothing: the window's SVG holds
  each graph as one `<image>`, the file without a display holds none (the closing reader:
  `0_examples_top.sch` 1 of 3 `<image>`, `mos_power_ampli.sch` 2 of 5, `cmos_example.sch` 2
  of 9, `poweramp.sch` 2 of 6, `LCC_instances.sch` 0 of 3; the ones that stay are pictures),
  exit 0. Older (the SVG writer without a display; the typed print in a `--nogui` session
  before the round gives the same); brought out by R1, which made that file hold the sheet.
  `say`: one sentence where graphs were left out. `draw`: the graphs drawn. `leave` (built).
- **M-C8 (CONFIRM), in plain words.** A start line that asks a print of a sheet the load
  cannot open says its one line and ENDS with 1 also where `-q` is not on the line, and
  with a window: no window stays, no box comes. I built it so because a start line's print
  of a sheet that is not there has nothing to show and nothing to print (before: the box,
  then an empty sheet in the window and a print of it), and R2 rules "the start ends with
  1, with a window and without one". The other way: without `-q` say the line and let the
  session go on with the empty sheet, as a print into a folder that is not there does (row
  S1: that session goes on, because its sheet is there). The two failures of a print now
  end differently without `-q`. A start from a desktop entry has no terminal: the line goes
  where no one reads it and no window comes (read, not driven). To take back: the three
  statements after the load go and its fourth argument is 1 again.
- M-O1 to M-O4, M-C1 to M-C7 and M-C9 stand as written (M-C9's sentence is now said once
  per visit of the folder).

### Join of this pass

`src/xinit.c`: the same block of `Tcl_AppInit()` as before, smaller; no new function, no
other file of C. `src/xschem.tcl`: `setglob` only (item F's commit `73ded143e` changes proc
`netlist`, far from it). `src/startup_quiz_bank.tcl`: the proof of
`start-line-print-of-a-sheet-that-is-not-there` quotes the new call of the load, and the
`why` of `start-line-png-svg-with-a-window` is reworded. `tests/run_regression.tcl`: not
changed.

### What was left out, and why

- The graphs without a display (F2) and the code of a script that ends xschem itself (F5):
  ruled papers only.
- No row drives a sheet from the web with a print, or `--lastopened` / `--lastclosed` with
  one (read from the code: the same call of the load).
- The dialog itself says nothing about its empty list (the sentence is in the Command
  window, as ruled in R5).

### What was run in this pass (each start through the guard, niced, off screen)

- `make -C src`, serial (12:30): rc 0, no warning (`out/make6.log`).
- The copy as it stood, display arm, the 2190 and 2191 suites with the new rows (12:29): the
  reds under "Rows seen red".
- The new build, after the last change to code and suites (`p/chainB.sh`, 12:30 to 12:35),
  all PASS but the quiz, which is said next:
  display, a private Xvfb at 1920x1080 under openbox (`out/r4_D.log`):
  `test_start_line_png_svg_end_2189` (10 checks), `test_start_line_print_exit_code_2190`
  (31), `test_file_dialog_tilde_names_2191` (26),
  `test_export_names_say_nothing_written_2157` (34);
  `--nogui` (`out/r4_N.log`): the same four: 5, 21, 5, 15; `test_issue_stamp` (102),
  `test_registered_banner_1626` (10), `test_home_isolation` (123),
  `test_no_untitled_litter` (21);
  `--logdir` (`out/r4_L.log`): 10, 31, 26; display at 1366x768 (`out/r4_S.log`): 10, 31, 26.
  These counts replace every earlier count of the three suites in this file.
- A red of my own in that chain, repaired: `test_startup_quiz` read `1 FAILED` on both arms
  (row A9, the budget of a text: the reworded `why` of `start-line-png-svg-with-a-window`
  was 430 characters for 420). The `why` is shortened (390); the quiz again after it
  (12:38): `--nogui` 643 checks, display 728, both PASS (`out/r4_quizN.log`,
  `out/r4_quizD.log`), with `test_issue_stamp` (102) once more.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (issue 2189's stamp
  now reads `open=2`).
- The code before the round, display arm, the 2190 suite, one run (12:34 to 12:37): above.
- At the end: `git -C /home/analog/g12m status --short` 17 lines, none a `plot.*`;
  `/home/analog/g11z` nothing; `tests/headless/.scratch` of my copy empty; no process of
  mine left; no signal sent; nothing was run from, or written in, the readers' folders.
