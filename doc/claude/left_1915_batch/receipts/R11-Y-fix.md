# R11-Y: exports and the terminal (issues 2157, 2158, 2159, 2160)

Item Y of the eleventh round, built in `/home/analog/g11y` (a linked worktree, detached at the
round's trunk `3dc409451`: the base `ce551a8a6` plus the fifteen units committed before me),
nothing committed. Probes, logs and the as-typed harness: `/home/analog/gbs15/R11/Y/`.
All four issue numbers are used.
Clock (by `date`, 2026-12-10): begun 12:16:43, closed at 13:21:30; the guard printed no
wait (no HOLD came, the load stayed under 14). Repair pass 1 after the second reading: begun
14:16:41, closed at 14:41:06 (`### Repair pass 1` at the end; everything above it reads as the
copy is NOW).

**Procs and C functions changed** (full names):
- `src/action_registry.tcl`: `export_not_written` (a second argument `kind`; the words for a
  link and for a brace), `export_refused` (the folder asked for a link; the brace; the start
  line's mark), `export_selection` (the kind of write handed on; the brace and the link
  looked at before the engine unselects).
- `src/xschem.tcl`: `file_dialog_getresult` (`~`), `convert_to_pdf` (three calls of
  `export_wrote`), `simulate_no_terminal` (two more arguments, `door` and `from`; the words
  by door), `simulate`, `waves`, `get_shell`, `tab_ctx_cmd` (its arms `term`, `simterm` and
  `netlist`), `edit_netlist`, `inutile_translate`.
- `src/draw.c`: `print_image()` (the cairo writer's answer is read; one call at the end).
- `src/svgdraw.c`: `svg_draw()` (one call after the file is closed).
- `src/xinit.c`: `Tcl_AppInit()` (the start line's print sets and unsets the Tcl variable
  `export_start_line`).
- Repair pass 1: `load_file_dialog` (`src/xschem.tcl`: the `OK` button's command asks
  `file_dialog_ok_goes_in` first), `file_dialog_getresult` (a `~` folder answers nothing),
  `tab_ctx_cmd` (the look handed the setting as one word), `svg_draw()` (the stream's state
  and its close are read), `export_lands_in` (40 links), `export_not_written`,
  `export_refused`, `export_selection` (a link that leads nowhere).

**Added**:
- `src/action_registry.tcl`: `export_lands_in`, `export_name_braces`, `export_wrote`, and in
  repair pass 1 `export_link_loops`.
- `src/xschem.tcl`: in repair pass 1 `file_dialog_ok_goes_in`.
- Four suites, four issue files, five quiz questions, the two lists (below).

Not changed: the `print` arm of `scheduler()` (`src/scheduler.c`): the answer of the typed
`xschem print` is the card's sixth thing, measured and left.

## What is built

### Issue 2157 (card `exports-that-still-write-nothing-without-a-word`, `say`)

- **(1) `~`**: `file_dialog_getresult` reads a `~` at the start of the typed name as the home
  folder, by the very line `file_dialog_entry_enter` has for Return in the field. Before, the
  `OK` button made `<the folder in view>/~/...` of it. `~` alone, `~/` and `~/<a folder>` at
  `OK` go into that folder and the dialog stays, as at Return: `file_dialog_ok_goes_in` asks
  `file_dialog_entry_enter` (called, not copied); nothing is asked, nothing is answered.
- **(2) a link**: `export_refused` asks the folder the write lands in (`export_lands_in`
  follows the link, target there or not); `export_not_written` says what the name is, and its
  way on is `choose another name`. `SVG Export` (whose writer calls `export_not_written` after
  its own open failed) says the same sentence in place of "cannot be written in <the link's
  own folder>". A link that leads nowhere (a link to itself, a pair, more links in a row than
  the system follows: `export_link_loops`) is said with one sentence at `PNG Export`, `SVG
  Export`, their Selection entries and the typed word, before the engine is asked.
- **(3) a brace**: `export_refused` (asked with `folder` 1 by `ps_draw()`'s prolog) refuses a
  name that `export_name_braces` says cannot be carried as the braced word `ps_draw()` hands
  to `convert_to_pdf`; nothing is drawn, no temporary file is made.
- **(5) the start line**: see finding F1: with `--nogui` on a terminal the sentence was
  already printed. Built where it was missing: with a window, `export_refused` prints the
  sentence on the standard error when the print is the start line's (`Tcl_AppInit()` sets
  `export_start_line` around it). The exit code stays 0.
- **(4) and (6)**: measured (rows S2, S1), not changed, open cards Y-O3 and Y-O2.
- The Selection entries (`export_selection`): the brace and the link are looked at before the
  engine is asked, because the engine unselects first: the selection is kept at a refusal, as
  for a folder that is not there (issue 2004's rule).

### Issue 2158 (card `status-line-keeps-nothing-was-written-...`, `clear`)

`export_wrote` takes the line down when this tab's record reads `Nothing was written: *
(export)`. Asked where the write itself answers: `print_image()` when the cairo writer
answers success, `svg_draw()` after its file is closed (only when the stream took every write
and the close is good: a full device takes nothing down), `convert_to_pdf` after each rename
that puts the file in place. The record is the tab's own (`xschem get statusmsg`), and the
label follows it (issue 2079), so another tab's line is not touched.

### Issue 2159 (card `shell-in-the-simulation-path-...`, `same`)

`simulate_no_terminal` is called, not copied: by `get_shell`, by `tab_ctx_cmd` (arms `term`
and `simterm`) and by `waves` (where the viewer's command begins with `$terminal`), each with
the door's name and the folder it starts the terminal in. The tab's two arms hand the look
the setting as ONE word, because they start the whole setting as one program name: a program
whose path holds a space starts there as it did before the round. The Simulate door's words are
byte for byte what they were (the 2061 suite's rows hold). All four doors were pressed, in
the suite and in the user's form at both screen sizes.

### Issue 2160 (card `terminal-started-through-another-program-...`, `folder`)

At each door the start sits in a `catch`, the folder is put back, and what was raised is
raised again with its own trace (`return -options`): `simulate`, `waves`, `get_shell`,
`tab_ctx_cmd` (`term`, `simterm`, `netlist`), `edit_netlist`, `inutile_translate`. The
settings that start the terminal through another program stay silent (row P1; Limits).

## Rows (four suites, registered in both lists before `test_no_untitled_litter`)

How each red was seen: the suites were written first and run on the copy before any product
line was changed (`/home/analog/gbs15/R11/Y/logs/red_gui_*.out`, the display arm); the rows
added later (group E of 2160, K6 and B6 of 2157, L1 of 2159) on the unrepaired Tcl kept as a
share folder beside the built binary (`/home/analog/gbs15/R11/Y/share_before`, `git show
HEAD:src/xschem.tcl` and `action_registry.tcl`; `XSCHEM_SHAREDIR` names it). `/home/analog/g11o`
was not run in (a run writes its scratch there).

**`tests/headless/test_export_names_say_nothing_written_2157.tcl`**
- H1 the dialog's own reading of the typed name (no display needed). RED before: `<the folder
  in view>/~/s2157_none/t.png`.
- H2, H3, H4 the file dialog driven as a hand does (the name typed in the `File:` field, the
  `OK` button): the picture or the file is in the home folder; the sentence names the home
  folder's folder. RED before: `Nothing was written: the folder <start folder>/~/... is not
  there`. They write in the home folder only when it is the drivers' throwaway one.
- K1 a link into a folder that is not there, `PNG Export`. RED before: nothing said. K2 the
  way on. K3 a good link: through the link, as before (green before). K4 a link to a file
  that cannot be written. RED before by its words (`tolocked.png cannot be written in <the
  link's folder>`). K5 `SVG Export` onto such a link. RED before by its words. K6 `PNG
  Selection Export` onto it: said, the selection kept. RED before: `1 {} {}` (the engine
  asked, nothing said, the selection gone).
- B1 (four names: `a{b.ps`, `a}b.ps`, `a{b.pdf`, a name that ends in a backslash): nothing
  written (the folder's listing unchanged), said once, the status line. RED before: nothing
  said. B2 the way on. B3, B3b a pair of braces, a space, a dollar and brackets: written, as
  before (green before). B4 `PNG Export` with a brace: written, as before. B5 the typed
  `xschem print pdf`. RED before. B6 `PDF Selection Export`: said, the selection kept. RED
  before.
- C1, C1b the start line with `--nogui` (a second xschem, with `--pipe` so that its standard
  error is kept): GREEN before (finding F1): a pin. C2 the same with a window. RED before:
  nothing on the standard error.
- S1 the typed `xschem print` answers empty both ways; S2 a PostScript export onto a link
  takes the link's place: pins of what was measured and left (green before).
- Repair pass 1: H5.save, H5.open (`~`, `~/`, `~/<a folder>` at `OK` of the real dialog: it
  stays and shows that folder, nothing asked, nothing answered. RED before the pass: closed,
  `Overwrite <home>?` asked); H6.save, H6.open (`~nosuchuser/x`, a new name `~nouser.sch`: as
  before, a pin); H1 now expects nothing answered for `~` alone (RED before the pass); K7.png,
  K7.svg (a pair, a link to itself, 42 links in a row. RED before: a picture said nothing,
  SVG named the folder); K7b (34 links into a folder that is not there: said with that
  folder. RED before: nothing said); K8 (`PNG Selection Export` onto the pair: said, the
  selection kept. RED before: `1 {} {}`); S3 (a PostScript export onto the pair takes the
  link's place: a pin).

**`tests/headless/test_export_that_writes_takes_line_away_2158.tcl`**
- C1.ps, C1.png, C1.svg, C2 (a picture refused, a PostScript file written), C3 (a PDF), C4
  (the typed `xschem print ps`): the line is gone after the export that wrote. All RED
  before (`Nothing was written: the folder is not there (export)` still there). With a
  display the row reads the label too and says so when label and record differ.
- D1 another door's sentence stays; D2 a line that begins the same and is not an export's
  stays; D3 refused after refused; D4 refused after written; D5 nothing there: pins (green
  before).
- W1 two tabs. RED before.
- Repair pass 1: D6 an SVG export onto `/dev/full` leaves the line up, and the same word with
  a good name takes it down. RED on the binary before the pass (the line was gone).

**`tests/headless/test_terminal_doors_no_terminal_said_2159.tcl`**
- S1, S1b, S3, S4 `Shell [simulation path]`: RED before (`Proc execute error: couldn't
  execute ...`, a box with no title). S2 nothing left behind; S5, S6 the ways on followed;
  S7 a variable as the setting: the old words (pins).
- B1.term, B1.simterm the tab's two entries: RED before. B2 the way on. B3 a terminal that
  lives in the circuit's folder is found from there; B3b and not from the netlist folder
  (RED before by its words).
- Repair pass 1: B4.term, B4.simterm a stand-in terminal under a folder whose name holds a
  space: it ran, in the folder each entry names, no box, no word. RED on the Tcl before the
  pass (the box `... '<path up to the space>' is not there`); green on the Tcl of HEAD.
- W0 the fixture; W1, W1b Waves > `External viewer`: RED before. W2 the terminal there: as
  before. W3 another viewer: the way on. W4 a viewer that is not there: the old words.
- O1, O1b the Simulate button's words unchanged; O2 an empty setting.
- L0, L1 (with `--logdir`): a press that starts is in the log as the entry's own words; a
  refused press is one comment. L1 RED on the unrepaired Tcl (the entry's own words).

**`tests/headless/test_working_folder_put_back_2160.tcl`**
- R1 Simulate, R2 `Shell [simulation path]`, R3 Waves > `External viewer`, N1 the next
  relative name: RED before (the netlist folder). R4.term, R4.simterm the tab's two entries
  (they do not raise: pins, and their names say so since repair pass 1). N2 the way on.
- E1 `Utile Stimuli Translate` with no stimuli file, E2 `Edit Netlist`, E3 the tab menu's
  `Edit netlist` with an editor setting that raises: RED on the unrepaired Tcl. E4 an editor
  that is there: as before. Repair pass 1: E3b three tabs, the third in front, the entry of
  the second tab's menu: the tab in front is still the third. RED on the Tcl of HEAD (the
  second tab in front, the netlist folder).
- F1, F2, F3 a press that fails without raising, one that works, a folder that is not there;
  P1 `env FOO=1 <missing>`: pins.

A row's `press` puts the folder back after it has its answer, so that on the unrepaired code
the rows after a red one still start where the suite started.

## What I ran after the last change of the first cut (each suite once per arm, one at a time, the guard before each; the runs after repair pass 1 are in its section)

Runner `/home/analog/gbs15/R11/Y/runfam.sh final2` (verdict lines `/home/analog/gbs15/R11/Y/logs/fam_final2.txt`,
each run's own lines in `logs/fam_final2/`): begun 13:05:28 load 5.28 ; ended 13:16:02 load 10.73.
Then, no file of the copy but this receipt written between, the rest of the family and the fences on the third arm:
`/home/analog/gbs15/R11/Y/runfam3.sh final3` (`logs/fam_final3.txt`, `logs/fam_final3/`): begun 13:18:06 load 10.10 ; ended 13:21:11 load 11.98.
A cell `not run` is a suite the item's grep found, run on two arms.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_export_names_say_nothing_written_2157` | ALL PASS (14), 4 skip lines | ALL PASS (25) | ALL PASS (25) |
| `test_export_that_writes_takes_line_away_2158` | ALL PASS (8), 2 skip lines | ALL PASS (12) | ALL PASS (12) |
| `test_terminal_doors_no_terminal_said_2159` | ALL PASS (14), 5 skip lines | ALL PASS (23), 1 skip line | ALL PASS (25) |
| `test_working_folder_put_back_2160` | ALL PASS (14), 2 skip lines | ALL PASS (17) | ALL PASS (17) |
| `test_png_pdf_export_no_folder_said_2060` | ALL PASS (13), 4 skip lines | ALL PASS (26), 1 skip line | ALL PASS (28) |
| `test_simulate_no_terminal_said_2061` | ALL PASS (26), 3 skip lines | ALL PASS (28), 1 skip line | ALL PASS (30) |
| `test_simulate_stop_line_2054` | ALL PASS (3), 1 skip line | ALL PASS (7), 1 skip line | ALL PASS (8) |
| `test_export_view_and_selection_2004` | ALL PASS (30), 7 skip lines | ALL PASS (73) | ALL PASS (73) |
| `test_svg_export_fail_1614` | ALL PASS (8) | ALL PASS (8) | ALL PASS (8) |
| `test_more_sentences_in_status_line_1988` | ALL PASS, 2 skip lines | ALL PASS | ALL PASS |
| `test_ase_terminal_pick_1724` | ALL PASS (272) | ALL PASS (272) | ALL PASS (272) |
| `test_menu_keys_follow_table_2003` | ALL PASS (33), 1 skip line | ALL PASS (54) | ALL PASS (54) |
| `test_preview_name_inject_1601` | ALL PASS (20), 1 skip line | ALL PASS (38) | not run |
| `test_file_doors_ask_1959` | ALL PASS (16), 2 skip lines | ALL PASS (64) | not run |
| `test_yes_on_never_saved_sheet_opens_save_as_2032` | ALL PASS (2), 1 skip line | ALL PASS (80), 1 skip line | not run |
| `test_save_asks_after_another_tabs_save_2096` | ALL PASS (4), 3 skip lines | ALL PASS (73), 1 skip line | not run |
| `test_ps_valid_1350` | ALL PASS (28), 1 skip line | ALL PASS (28), 1 skip line | not run |
| `test_hier_pdf_links_1333` | ALL PASS (89) | ALL PASS (89) | not run |
| `test_waves_gate` | ALL PASS (33) | ALL PASS (42) | not run |
| `test_sim_plain_run` | ALL PASS (54) | ALL PASS (54) | not run |
| `test_quit_asks_again_1998` | ALL PASS (11), 1 skip line | ALL PASS (34) | not run |
| `test_close_entries_follow_ctrl_w_2107` | ALL PASS (2), 1 skip line | ALL PASS (16), 1 skip line | not run |
| `test_wait_marks_same_window_1963` | ALL PASS (3), 9 skip lines | ALL PASS (15) | not run |
| `test_selection_dim_1769` | ALL PASS (34), 3 skip lines | ALL PASS (92), 2 skip lines | not run |
| `test_op_values_marked_after_edit_1962` | ALL PASS (25), 2 skip lines | ALL PASS (37) | not run |
| `test_status_label_follows_tab_2079` | ALL PASS (0), 8 skip lines | ALL PASS (12) | not run |
| `test_notice_in_log_and_status_field_1970` | ALL PASS (3), 3 skip lines | ALL PASS (11) | not run |
| `test_netlist_case_collision` | ALL PASS (40) | ALL PASS (41) | not run |
| `test_results_select` | ALL PASS (378) | ALL PASS (378) | not run |
| `test_issue_stamp` | ALL PASS (102) | ALL PASS (102) | ALL PASS (102) |
| `test_home_isolation` | ALL PASS (123) | ALL PASS (123) | ALL PASS (123) |
| `test_startup_quiz` | ALL PASS (623) | ALL PASS (708) | ALL PASS (708) |
| `test_ase_saved_results_1705` | ALL PASS (79) | ALL PASS (92) | ALL PASS (92) |
| `test_registered_banner_1626` | ALL PASS (10) | ALL PASS (10) | ALL PASS (10) |
| `test_ase_simchoice_1395` | ALL PASS (31) | ALL PASS (31) | ALL PASS (31) |
| `test_fluid_capture_1817` | ALL PASS, 1 skip line | ALL PASS | ALL PASS |
| `test_no_untitled_litter` | ALL PASS (21), 1 skip line | ALL PASS (21), 1 skip line | ALL PASS (21), 1 skip line |

## Join

- **`tab_ctx_cmd` (`src/xschem.tcl`)** is the one proc of mine a committed unit of this round
  also changed: C (issue 2105, `if {[quit_second_press]} { return }`) and E (issue 2113,
  `catch {xschem give_up_under_way door}`), both in its arm `close`. My lines are in the arms
  `term`, `simterm` (the look `simulate_no_terminal ...` before the `cd`, the `catch` around
  `execute 0 $terminal`) and `netlist` (the `catch` around `eval execute 0 $editor ...`, with
  the way back `xschem new_schematic switch $old {} 0` before the raise goes on). No line of
  C's or E's is touched; the two quiz proofs that quote this proc (`[P_body ::tab_ctx_cmd
  {if {[quit_second_press]} { return }}]`, `{catch {xschem give_up_under_way door}}`) hold.
- No committed unit of the round changed `src/action_registry.tcl`, `src/draw.c`,
  `src/svgdraw.c` or `src/xinit.c` (`git log ce551a8a6..HEAD -- <file>` is empty for each),
  nor `export_not_written`, `export_refused`, `export_selection`, `simulate_no_terminal`,
  `simulate`, `waves`, `get_shell`, `file_dialog_getresult`, `convert_to_pdf`, `edit_netlist`
  or `inutile_translate` (`git log -L` for each: no commit of the round). `src/scheduler.c`
  is not changed by me.
- Uncommitted beside me: item X (`g11x`) works in `src/xschem.tcl`'s placing procs; if it
  touches `load_file_dialog`, my line is in `file_dialog_getresult` alone (the first branch
  of its `if`). Item K (`g11k`), the boxes of a session, and item W (`src/property_form.tcl`)
  do not meet mine by their plan rows. Not looked into their copies.
- **`simulate_no_terminal` has two more arguments, both with defaults** (`door`, `from`):
  a caller with two arguments gets the Simulate door as before. A new door that starts the
  terminal calls it with its own menu name; the words for a door that has no list to choose
  from are the `else` arm of the sentence.
- **`export_not_written` has a second argument with a default** (`kind`): `svgdraw.c` and any
  caller with one argument get the write-through reading (a link is said as a link).
- **A new writer of an export file** calls `export_wrote` once its file is there (three
  places today: `print_image()`, `svg_draw()`, `convert_to_pdf`).
- **The Tcl variable `export_start_line`** exists only while the start line's print runs
  (`Tcl_AppInit()`); it is read in `export_refused` alone.
- **The quiz bank**: my block of five stands before `# Issue 2062.`; topics `Image export`
  (now 5 of 6) and `Simulate button` (now 3 of 6). The proofs quote lines that are mine
  alone, except the second proof of `file-dialog-tilde-is-home`, which quotes
  `file_dialog_entry_enter`'s older line on purpose (the two readings must stay one rule).
- **The lists**: four lines in each list of `tests/run_regression.tcl`, before
  `"headless/test_no_untitled_litter"`.
- **Older issue files**: `2060-*.md` and `2061-*.md` gained `Since issue 21xx ...` lines at
  the Limits and Open entries this item built (no entry removed, the stamps as they were).
- **For the port to the other tree**: `tab_ctx_cmd`, `edit_netlist` and `inutile_translate`
  are changed by this item only for the way back of the folder; where that tree has its own
  repair of the same, the cut is the user's (the folder rows R, N and E say what must hold).

## Cards

The look cards are written for a second terminal at the root of the tree. Each was run as
typed, off screen (a throwaway home with a copy of the user's settings, the Tip of the day
on, a private screen with openbox), by `/home/analog/gbs15/R11/Y/reh/typed.sh`; the records
are `/home/analog/gbs15/R11/Y/reh/logs/Y1_1366.txt`, `Y1_1920.txt`, `Y2.txt`, `Y3.txt`,
`Y4.txt`. This machine has no `xterm`, which is what the cards need; where a terminal
program is installed, type `set terminal noterm` in the Command window first (Alt+F5).

### Look Y-1 (issue 2159): the doors that open the terminal say what the Simulate button says

1. In a terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r11try_y && mkdir -p ~/r11try_y/sim ~/r11try_y/pics && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r11try_y/`
   `./sky130A/run.sh ~/r11try_y/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r11try_y/sim`
   If the Tip of the day comes up, press its `Close`.
2. Simulation > `Shell [simulation path]`: a box titled `Shell [simulation path]: no terminal
   program`: `Shell [simulation path] started nothing: the terminal program 'xterm' was not
   found in any folder of PATH.` and under it `Install 'xterm', or name the terminal program
   you have with` `set terminal` `in your xschemrc.` Press `OK`. (Before: a box with a blank
   title, `Can not execute 'xterm': ensure it is available on the system. ...`.)
3. Click the tab `tb_bandgap` with the right mouse button and click `Open circuit dir. term.`
   in the menu that comes: the same box, titled `Open circuit dir. term.: no terminal
   program`. `OK`. The same for `Open sim. dir. term.`.
4. Press Alt+F5 and type `set sim(spicewave,default) 1` in the Command window (the viewer
   `Ngspice Viewer`, whose command is `$terminal -e ngspice`; Simulation > `Configure
   simulators and tools` chooses it too). Then Waves > `External viewer`: a box titled `Waves
   > External viewer: no terminal program`, which names three ways on: another viewer, the
   program installed, `set terminal`. `OK`.
5. To leave: File > `Quit Xschem`; then in the terminal `rm -r ~/r11try_y`.

Measured: at 1366x768 the boxes stand at 359x242+526+479 (Shell), 355x242+528+479 (the tab's
two) and 342x382+534+386 (Waves; its lower edge at the screen's, as the Simulate box's
357x362+527+406); at 1920x1080 all inside the screen. The tab menu is gone after `OK`.

### Look Y-2 (issue 2157): `~`, a link and a brace in the file dialog of an export

1. Step 1 of Look Y-1.
2. File > Image export > `PNG Export`; in the `File:` field type `~/r11try_y/pics/t.png` and
   press the `OK` button: the picture is in `~/r11try_y/pics`, and nothing is said. (Before:
   `Nothing was written: the folder <the root of the tree>/~/r11try_y/pics is not there ...`.)
3. In the terminal: `ln -s ~/r11try_y/nowhere/gone.png ~/r11try_y/dang.png`. Then `PNG
   Export`, the name `~/r11try_y/dang.png`, `OK`. Press Alt+F5: the Command window's last
   line, in red: `Nothing was written: dang.png is a link to /home/analog/r11try_y/nowhere/gone.png,
   and the folder /home/analog/r11try_y/nowhere is not there. Export again and choose another
   name (export)`. (Before: nothing written, nothing said.)
4. File > Image export > `PDF/PS Export`, the name `~/r11try_y/a{b.pdf`, `OK`: `Nothing was
   written: the name a{b.pdf holds a brace or a backslash that a PDF or PostScript export
   cannot write. Export again and choose a name without them (export)`. (Before: nothing
   written, nothing said.)
5. The same entry, the name `~/r11try_y/ab.pdf`, `OK`: the file is written.
6. `PNG Export` again, the name `~` alone, `OK`: the dialog stays and now shows your home
   folder (nothing is asked); `~/r11try_y/pics` and `OK`: it shows that folder. `Cancel`.
7. To leave: File > `Quit Xschem`; then `rm -r ~/r11try_y`.

In the saved place of the main window the status line lies below the screen's edge (by 352
pixels at 1366x768): the sentences are read in the Command window (issue 2060's limit).

### Look Y-3 (issue 2158): an export that writes takes `Nothing was written` off the status line

1. Step 1 of Look Y-1. Make the window short enough for its status line to be on the screen.
2. File > Image export > `PNG Export`, the name `~/r11try_y/nowhere/x.png`, `OK`: the status
   line says `Nothing was written: the folder is not there (export)`.
3. The same entry again, the name `~/r11try_y/pics/x.png`, `OK`, without moving the pointer
   into the sheet: the picture is written and the status line is empty. (Before: it still
   said `Nothing was written: the folder is not there (export)`.)
4. To leave: File > `Quit Xschem`; then `rm -r ~/r11try_y`.

### Look Y-4 (issue 2160): the working folder after a press that raises

1. Step 1 of Look Y-1.
2. Press Alt+F5 and type `pwd`: the root of the tree. Type `set terminal {${HOME}/bin/x}`.
3. Click `Simulate` in the bar: the press raises `can't read "HOME": no such variable`. (In
   the trial the entry was pressed by the trial's script and the error read there, as in the
   card's own trial; a click by hand shows the error in Tk's own error box, which was not
   looked at: press its `OK`.)
4. Type `pwd` in the Command window: the root of the tree. (Before: `/home/analog/r11try_y/sim`,
   the netlist folder.)
5. Type `set terminal xterm`. To leave: File > `Quit Xschem`; then `rm -r ~/r11try_y`.

Run as typed with the bar's `Simulate` and Simulation > `Shell [simulation path]` pressed by
the trial's script (`Y4.txt`): `pwd` answered `/home/analog/g11y` before and after both.

### Look Y-5 (issue 2157): the start line's print with a window says its sentence on the terminal

1. In a terminal at the root of the tree:
   `mkdir -p ~/r11try_y && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r11try_y/`
   `./src/xschem -q --norecent --pdf --plotfile ~/r11try_y/nowhere/x.pdf ~/r11try_y/tb_bandgap/schematic/tb_bandgap.sch ; echo "exit=$?"`
   A window comes and goes; the terminal prints `Nothing was written: the folder
   /home/analog/r11try_y/nowhere is not there. Export again and choose another folder
   (export)` and `exit=0`. (Before: `exit=0` alone.)
2. To leave: `rm -r ~/r11try_y`.

Measured on a terminal of the trial's own (a pty), off screen, with a one-device sheet
(`/home/analog/gbs15/R11/Y/logs/after_cl_pdf_win_pty.out`): the sentence once, exit 0. The
line above was not run as typed: it starts xschem on the screen it is typed on.

### Confirm Y-C1 (issue 2159): each door's box is named and worded after the door

The card says "the same box ... a title, what was not found, the ways on". The Simulate
box's own words ("the simulator's command opens a terminal", "Choose another simulator")
are not true at a door that only opens the terminal, so: the title is `<the door as its menu
names it>: no terminal program`; `Shell [simulation path]` and the tab's two entries name
two ways on (install it, `set terminal`); Waves > `External viewer` names three (another
viewer in Simulation > `Configure simulators and tools`, install it, `set terminal`). The
other way: one title (`No terminal program`) and the Simulate box's words at every door.
One order of two faults changed: a netlist folder that cannot be entered AND no terminal
program at `Open sim. dir. term.`: the box about the terminal comes first and the folder's
error is not raised (before: the folder's error). To undo: the look after the `cd`.

### Confirm Y-C2 (issue 2157): `~` at the `OK` button, at every door of the file dialog

Return in the `File:` field already took `~` as the home folder; the `OK` button now reads
the name the same way, and so do File > `Open`, `Save as` and the symbol chooser, which use
the same dialog. The other way: at the exports alone (a second reading of the name beside
the dialog's). `~` alone, `~/` and `~/<a folder>` at `OK` go into that folder and the dialog
stays, as at Return (the card's own words; repair pass 1).

### Confirm Y-C3 (issue 2157): the words for a link and for a brace

`... <name> is a link to <target>, and the folder <folder> is not there. Export again and
choose another name (export)`; `... is a link to <target>, which cannot be written. ...`;
`... the name <name> holds a brace or a backslash that a PDF or PostScript export cannot
write. Export again and choose a name without them (export)`; the short forms on the status
line: `the name is a link into a folder that is not there`, `the name is a link to a file
that cannot be written`, `the name holds a brace or a backslash`. For a link that leads
nowhere (the driver's sentence): `... <name> is a link that leads back to itself or through
too many links. Export again and choose another name (export)`, short `the name is a link that
leads nowhere`.
One thing changed with the link's rule: `PNG Export` onto a dangling link that lies in a
folder that cannot be written, its target's folder writable, was refused before (with a cause
that was not true) and is now written through the link, as `SVG Export` did before and does
now. To undo: ask the link's own folder too in `export_refused`.

### Confirm Y-C4 (issue 2157): the start line's print with a window says it on the terminal

The card's fifth thing named `--nogui`, where the sentence was already printed on a terminal
(see finding F1). Built where it was missing: the start line's `--pdf --plotfile` with a
window says the sentence on the standard error too. Exactly where the sentence shows: on a
terminal, and with `--pipe`. Where it does NOT: a start line whose output goes to a file or a
pipe without `--pipe` (a makefile) gets no line on either stream and exit 0, with a window
and with `--nogui`, as before the round; and `--png` and `--svg` with `--plotfile` and a
window never end (Defect Y-D1), so the sentence is not reached there. The exit code stays 0
(Open Y-O1).

### Confirm Y-C5 (issue 2160): the same way back at three more doors

The folder is put back also at Simulation > `Utile Stimuli Translate` (with no stimuli file
beside the sheet the translation raises: the likeliest way into the same state), Simulation >
`Edit Netlist` and the tab menu's `Edit netlist` (an editor setting that raises): the same
cause, the same three lines. The other way: the terminal's doors alone.

### Confirm Y-C6 (issue 2158): which line is "the export's own"

A line of this tab's record that reads `Nothing was written: ... (export)`: the sentences of
`PNG Export`, `PDF/PS Export`, `SVG Export` and the Selection entries for a file that was
not written. The Selection entries' line about something in hand (`Put down what is in hand
or press Escape first (...)`) is not taken down by an export that writes.

### Confirm Y-C7 (issue 2159): a refused press is a comment in the session log

`Shell [simulation path]` and Waves > `External viewer` refused are in the session log as
one comment (`# Shell [simulation path] started nothing: the terminal program 'xterm' was
not found`), as the Simulate button's refused press is since issue 2061. Before, the log
held the entry's own words, and a replay pressed the entry again.

### Open Y-O1 (issue 2157, Open 1): the exit code of a start line's print that wrote nothing

Today (before and after): 0. The start line's other failures: a netlist with an error ends
with 10, a print with no file name with 1, a PNG print without a display with 0. A makefile
today gets NEITHER the sentence NOR an exit code: with the output sent to files, `-q --pdf
--plotfile <a folder that is not there>/a.pdf` gives no line on either stream and exit 0,
with a window and with `--nogui`, before and after (the second reader's rows:
`/home/analog/gbs15/R11/Yv/p/p4_start.sh`, `p4b_start.sh`, records `Yv/out/p4_*.txt`,
`p4b_*.txt`). Options: `one` (recommended): exit 1 when the start line's print wrote nothing,
and the sentence wherever the standard error goes; `leave`: 0 and no line, as measured.

### Open Y-O2 (issue 2157, Open 2; the card's sixth thing): what the typed `xschem print` answers

Measured, not changed (row S1): the answer is empty when nothing was written as when the
file was; the sentence is in the Command window (the standard error without a display).
Options: `leave` (recommended: scripts written for the empty answer go on working; a script
asks `file exists`); `answer`: 1 or 0; `raise`: an error, as the user chose for a typed
`setprop` that takes nothing.

### Open Y-O3 (issue 2157, Open 3; the card's fourth thing): a PDF or PostScript export onto a link

Measured, not changed (row S2): the file takes the link's place and the link's target is as
it was; a picture goes through the link. A file is written either way. Options: `leave`
(recommended); `through`: write through the link as a picture does.

### Open Y-O4 (issue 2157, Open 4): a brace in a PDF name could be written

The card chose a sentence, and that is built. The name could instead be handed to the writer
as data (three lines in `ps_draw()`), and `a{b.pdf` would be written as `PNG Export` writes
`a{b.png`. Options: `leave` (as chosen); `write`.

### Defect Y-D1 (older, NOT built): the start line's `--png --plotfile` and `--svg --plotfile` with a window do not end and write no file

Measured off screen only (a private screen with openbox; with `--pipe` and on a terminal of
the trial's own), on the code before this item and after: `xschem -q --norecent --png
--plotfile <a folder that is there>/x.png <sheet>` writes no picture and does not end (ended
by the trial's time limit after 60 s). The print waits for the drawing area to become
visible (`tkwait visibility .drw` in `Tcl_AppInit()`), which it already is by then. Without
`-q` the window comes up and no picture is ever written, without a word. `--svg` waits the
same way: the second reader drove it (no file, ended by its time limit, on the code before
the round and after). Cure's size: one line each (wait only while the window is not
viewable). Not on the card; the user's own screen was not tried.
How to see it: `./src/xschem -q --norecent --png --plotfile ~/r11try_y/x.png <a sheet>` in a
terminal: the window stays; `ls ~/r11try_y` shows no picture.

### Defect Y-D2 (older, NOT built): a terminal setting of several words fails at the tab's two entries

`set terminal {xterm -geometry 100x35}` (a program that is there): Simulation > `Shell
[simulation path]` and Simulate start it; a tab's `Open circuit dir. term.` and `Open sim.
dir. term.` show the old box, `Can not execute '{xterm -geometry 100x35}': ... couldn't
execute "xterm -geometry 100x35"`: the whole setting is taken as one program name. Probe
`/home/analog/gbs15/R11/Y/probes/p1.tcl` (`logs/p1_before.out`, `logs/p1_after.out`: the
same). Cure's size: one word at two places (`eval`, as `get_shell` has it).

### Defect Y-D3 (older, NOT built): a Simulate press that raises leaves the run's end step armed

After `set terminal {${HOME}/bin/x}` and a press of Simulate, the step that Simulate hands
to the run's end (`execute(callback)`: the button's mark, the case report) stays waiting,
and the next command xschem starts through the same road (an editor, a viewer) runs it at
its end. Same probe (`execute(callback) left armed=1`, before and after). With a simulator
that runs in the foreground the window's busy mark would stay too (read in `simulate`, not
driven). Cure's size: two lines where the raise is caught.

### Defect Y-D4 (older, MEDIUM, NOT built): a folder that holds a file whose name starts with `~` keeps the file dialog from coming up

A folder in view that holds `~x`, or the lock file Word leaves beside an open document
(`~$name.docx`): File > `Open`, `Save as` and every export dialog raise `user "x" doesn't
exist` and no dialog comes, before the round and after. Cause: `is_backup_file` (`file tail`
of such a name, in `filter_backup_files`). Found by the second reader:
`/home/analog/gbs15/R11/Yv/p/p2b_tildefile.tcl` (records `Yv/out/p2b_*.txt`). Recommended:
build (a few lines: the two `string match` on the name's last part without `file tail`).

### Defect Y-D5 (older, LOW, NOT built): a typed `xschem print png ~nosuchuser/x.png` opens the file dialog

A typed `xschem print png|svg|pdf|ps` with a name that starts with `~` and names no user
(`~nosuchuser/x.png`, `~name.png`): the engine's reading of the name fails (`user "..."
doesn't exist` on the standard error), the name is dropped and the file dialog comes: a
script stands at it. Before = after (the second reader's rows of `Yv/p/p1_names.tcl`).

### Defect Y-D6 (older, LOW, NOT built): `PDF Selection Export` onto a link to a read-only file refuses where `PDF/PS Export` writes

`PDF Selection Export` onto a link whose target cannot be written says `<name> cannot be
written in <folder>. Export again and choose another folder` (the folder is fine: the cause
is not the true one), where `PDF/PS Export` onto the same name writes (the file takes the
link's place). The two PDF doors differ. Before = after (`Yv/p/p1b_doors.tcl`).


## Decisions that are the user's

What I searched before building a choice (COMMON point 76): `/usr/bin/grep -rln` under
`doc/claude/issues` for the marks `leave .. for me` and `THE RULING IS STILL THE USER'S` (the
files found are about results files, annotation and the viewer: none about exports, the
terminal or the working folder), the Open lists of issues 2060, 2061, 2004, 1614 and 1988,
and `tests/headless/owed.sh show` (read only): no `rule` or `look` entry about an export, a
print, the terminal doors or the working folder. Nothing of this item sits on a question the
user kept.

Built, each the narrower reading, each a card above:
- Confirm Y-C1: the box's title and words by door.
- Confirm Y-C2: `~` at the `OK` button at every door of the file dialog.
- Confirm Y-C3: the words for a link and for a brace.
- Confirm Y-C4: the start line's print with a window says it on the terminal.
- Confirm Y-C5: the way back of the folder at three more doors.
- Confirm Y-C6: which line is the export's own.
- Confirm Y-C7: a refused press is a comment in the session log.

Not built, open:
- Open Y-O1: the exit code of a start line's print that wrote nothing (recommended: 1).
- Open Y-O2: what the typed `xschem print` answers (recommended: leave).
- Open Y-O3: a PDF or PostScript export onto a link (recommended: leave).
- Open Y-O4: a brace in a PDF name written instead of refused (as chosen: leave).

Older defects, carded, nothing built (the driver's ruling R8): Y-D1 (`--png` and `--svg` of
the start line with a window), Y-D2 (several words at the tab's two entries), Y-D3 (the run's
end step left armed), Y-D4 (a file whose name starts with `~`), Y-D5 (a typed print with
`~nosuchuser`), Y-D6 (the two PDF doors onto a link to a read-only file).

What changed that nobody asked for, measured against the unrepaired Tcl (the share folder):
- the standard error of a refused terminal door holds the new sentence where it held `Proc
  execute error: couldn't execute "xterm": no such file or directory` (as at Simulate since
  issue 2061);
- `SVG Export` and `PNG Export` onto a link that cannot be written through say the link's
  sentence where they said `<name> cannot be written in <the link's folder>` (K4, K5);
- a PDF or PostScript export with a brace in its name no longer leaves a temporary
  PostScript file behind (nothing is drawn);
- `PNG Selection Export` onto a dangling link and `PDF Selection Export` with a brace keep
  the selection (before: the engine unselected and then wrote nothing);
- the tab menu's `Edit netlist` whose start raises makes the way back to the tab in front;
- (found by the second reader) `PNG Export` onto a dangling link in a folder that cannot be
  written, its target's folder writable: written through the link now, refused before
  (Confirm Y-C3); and at `Open sim. dir. term.` with a netlist folder that cannot be entered
  and no terminal program the box comes before the folder's error (Confirm Y-C1);
- at `Shell [simulation path]`, Waves and Simulate a terminal path that holds a space failed
  before too: only the words changed there (issue 2159, Limits).
Nothing else differs in the rows that are pins (green before and after).

## Gaps I know of

- The card's fifth thing is built with a window, not with `--nogui` (finding F1): if the
  user meant the start line whose output goes to a file or a pipe, that is not built and
  cannot be without changing what a start line off a terminal prints (all of it goes to
  nowhere there); Open Y-O1's exit code is what reaches such a start.
- The start line's `--png --plotfile` and `--svg --plotfile` with a window do not end
  (Defect Y-D1; the second reader drove both), so the sentence is not reached there and row
  C3 of an earlier cut was taken out: those doors are not covered by a row.
- `Tcl_AppInit()` sets `export_start_line` before the start line's print and unsets it after.
  For `--png` and `--svg` the print waits first for the window (Defect Y-D1): while that wait
  lasts, an export refused from the menu prints its sentence on the terminal as well as in
  the Command window. One line more on the terminal, in a state that is itself the defect.
- Look Y-4's step 3 and Look Y-5 were not run exactly as typed (a click on `Simulate` by
  hand; a start on the screen the line is typed on); what was run is said in each card.
- The boxes were measured in the user's form by their windows' places, not by the place of
  their `OK` button; the window manager keeps the whole box on the screen (the lower edge of
  the Waves box and of the Simulate box is the screen's at 1366x768).
- Not tried: Windows; a build without cairo (2158's limit); a second xschem on the same
  sheet; the user's own screen.
- States beside the item that were tried: two tabs (row W1 of 2158; the tab's entries act on
  the tab clicked); no display (the `--nogui` arm of every suite); the session log on (rows
  L, the `--logdir` arm); a terminal that lives in the circuit's folder alone (B3, B3b); the
  Tip of the day on and the Library Manager up (the user's form); a refused export followed
  by a refused one and by one that wrote (D3, D4); a terminal setting of several words, a
  variable, a folder, a file that cannot be executed (S3, S4, S7, and the 2061 suite's rows).
  Not met by this item: ASE-L's session windows, a campaign, a read-only sheet, an autosave
  file (no line of mine writes or reads the sheet).

## Findings

### F1 MEDIUM (the card's "Today", thing 5): the start line with `--nogui` already printed the sentence on a terminal

The card says `--pdf --plotfile` into a folder that is not there, with `--nogui`, "prints no
sentence and ends with exit 0". Measured on the unrepaired code three ways
(`/home/analog/gbs15/R11/Y/logs/today_cl_pdf.out`, `today_cl_pdf_pipe.out`,
`today_cl_pdf_pty.out`): with the output sent to a file, nothing; with `--pipe`, the
sentence; on a terminal of the trial's own (a pty), the sentence. The cause is `main()`
(`src/main.c`): a start that is not in the foreground of a terminal and has no `--pipe`
"detaches" and reopens its standard output and error on `/dev/null`. The tenth round's
receipt gave another cause (the look not loaded yet); `export_refused` is a command by then.
So on a terminal the door already said it; what was missing, and is built, is the same
sentence when the print is made with a window. Exit 0 in every case, before and after.

### F2 MEDIUM, older, not built: Defect Y-D1 (the start line's `--png --plotfile` with a window)

See the card. It is a door where nothing is written without a word, and it is not one of
the card's six.

### F3 LOW, older, not built: Defect Y-D2 (several words at the tab's entries) and Y-D3 (the run's end step left armed)

See the cards.

## What the driver must decide

After repair pass 1 (the first cut's three points were ruled on: R5, Confirm Y-C5 stays, R8):

1. R3: the going-in sits in the `OK` button's command (`load_file_dialog` asks
   `file_dialog_ok_goes_in`), because `file_dialog_getresult` runs after the dialog is gone;
   the hunk of the first cut can only answer nothing, and does.
2. R4: built, with one choice inside it: `export_lands_in` follows 40 links (the system's own
   bound) in place of 32, so that the reader's 34 links are said with their true cause and no
   name the system still writes through is refused.
3. For the next page: Defect Y-D4 (MEDIUM, recommended: build) and Open Y-O1 (a makefile
   gets neither the sentence nor an exit code).

## Files changed (`git status --short`)

```
 M doc/claude/issues/2060-png-and-pdf-export-into-a-folder-that-is-not-there-say-so.md
 M doc/claude/issues/2061-the-simulate-button-with-no-terminal-program-names-the-way-out.md
 M src/action_registry.tcl
 M src/draw.c
 M src/startup_quiz_bank.tcl
 M src/svgdraw.c
 M src/xinit.c
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2157-export-names-and-doors-that-wrote-nothing-say-so-and-tilde-is-the-home-folder.md
?? doc/claude/issues/2158-an-export-that-writes-takes-the-line-nothing-was-written-away.md
?? doc/claude/issues/2159-the-other-terminal-doors-show-the-box-of-the-simulate-button.md
?? doc/claude/issues/2160-the-working-folder-is-put-back-when-a-press-fails.md
?? doc/claude/left_1915_batch/receipts/R11-Y-fix.md
?? tests/headless/test_export_names_say_nothing_written_2157.tcl
?? tests/headless/test_export_that_writes_takes_line_away_2158.tcl
?? tests/headless/test_terminal_doors_no_terminal_said_2159.tcl
?? tests/headless/test_working_folder_put_back_2160.tcl
```

## About my own runs

- Every build, suite, probe and xschem start went behind the guard, at `nice -n 15 ionice -c
  3`, one process tree at a time; one serial `make -C src` (no warning). The guard printed no
  wait: no HOLD came in my time and the load stayed under 14.
- Never on the user's screen: every xschem ran under `env -u DISPLAY AUDIT_DISPLAY=private`
  through `run_suites.sh` or `gated_xschem.sh`. No terminal program and no simulator window
  was started: the terminal, the editor and the viewer of the rows are stand-in scripts in the
  suites' scratch folders. No simulation of mine; the registered suite `test_sim_plain_run`
  ran as it is written.
- No `kill`, `pkill` or `killall`; TaskStop was not needed. Two commands outlived the tool's
  foreground time and were moved to the background by the harness (the first red run of the
  2157 suite, and the first runner); both ended by themselves. The last runner was started
  as a background task of my own and ended by itself too.
- One TIMEOUT of my own making: the first cut of the 2157 suite stood at rows that start a
  second xschem with `--png --plotfile` and a window (200 s of `run_suites.sh`). Run again
  directly with its whole output, the rows were found, their limit cut to 60 s and then the
  rows taken out: that start does not end (Defect Y-D1).
- Three reds of my own first cuts, each repaired and run again: row L0 of the 2159 suite
  expected one log line where the entry's command is three (the expectation was wrong, the
  product as before); Tcl's `file link` refuses a target that is not there (the links of the
  rows are made with `ln -s`); row A9 of `test_startup_quiz` in the first runner (my
  explanation of one question was 424 characters, the budget is 420: shortened to 403).
- The file dialog's poll in the 2157 suite answers only once the dialog waits (its search
  field holds the keyboard, the dialog's last step before it waits): a poll that came while
  the dialog was being built would have pressed `OK` on half a dialog. Read, not forced with
  a control copy.
- The start line was measured on a terminal of the trial's own three times with `script`
  (a pty) around `gated_xschem.sh`.
- The code before: my copy before any product line was changed (the first red runs), and
  later the unrepaired `xschem.tcl` and `action_registry.tcl` (`git show HEAD:`) in
  `/home/analog/gbs15/R11/Y/share_before` beside links to my copy's other share files.
  `/home/analog/g11o` was read, never run in.
- The user's form: `/home/analog/gbs15/R11/Y/reh/typed.sh` (after the tenth round's item M's):
  a throwaway home with a copy of the user's settings, their start line on a scratch copy of
  the bench folder inside that home, at 1366x768 and (Look Y-1) at 1920x1080 under openbox.
  The homes are removed after each run; the tree's `sky130A` was unchanged after each
  (`git status`), no autosave file, no `untitled` or `plot` file at the tree's root.
- Not run: the full regression (the driver's); the `--logdir` arm of the suites the grep
  found (the table's `not run` cells; my four, the family and the fences ran on all three arms); the other suites a wide grep finds for
  `xschem print` and `xschem get statusmsg` (they export a picture or read the status line
  on roads this item does not change; the two that exercise the changed writers,
  `test_selection_dim_1769` and `test_op_values_marked_after_edit_1962`, were run);
  `test_wave_grid` (no line of `src/wave_viewer.tcl` is mine); anything on Windows.
- Left in my folder: `logs/`, `probes/`, `reh/`, `share_before/`, `wa/` (a one-device sheet
  and two exports of the first measurements), the drafts of this receipt. Nothing was
  written outside `/home/analog/g11y` and `/home/analog/gbs15/R11/Y/`.

## Repair passes

### Repair pass 1

After the second reading (`/home/analog/gbs15/driver/verify11_Y.md`: 1 HIGH made by the item,
2 MEDIUM older, 5 LOW) and the driver's rulings (`/home/analog/gbs15/R11/rulings11_Y1.md`, R1
to R8). Clock by `date`: begun 14:16:41, closed at 14:41:06 (limit 50 minutes); the guard waited once, 60 s (the load), inside the last runner.
The reader's probes were read, not run. Everything above this section reads as the copy is
now; the cards are the one list under `## Cards`.

**R1 (the reader's F1, HIGH, made by the item): BUILT.** `tab_ctx_cmd`, arms `term` and
`simterm`: the look is handed the setting as ONE word (`[list $terminal]` as the second
argument of `simulate_no_terminal`), because those two arms start the whole setting as one
program name. A program whose path holds a space starts there again; a single word that is
not there still gets the box; several words still get the old box (Defect Y-D2, as it was).
Rows B4.term, B4.simterm: RED on the Tcl before this pass, green now. Kept: B1, B2, B3, B3b,
O1 (green before and after). Issue 2159's Limits say that at `Shell [simulation path]`,
Waves and Simulate only the words changed.

**R2 (F4, made by the item): BUILT.** `svg_draw()` reads `ferror()` before the close and what
`fclose()` answers; `export_wrote` is asked only when both are good. Row D6 (`/dev/full`):
RED on the binary before this pass, green now. One `make -C src` (one file, no warning).
Issue 2158's Limits say that such a failed SVG write says nothing of its own (older).

**R3 (F6, made by the item): BUILT.** The `OK` button's command (`load_file_dialog`) asks
`file_dialog_ok_goes_in` first: a typed name that starts with `~` and is a folder once read
goes into that folder through `file_dialog_entry_enter` (called, not copied) and the dialog
stays; nothing is asked, nothing is answered. `file_dialog_getresult` itself runs after the
dialog is gone, so the going-in could not sit in the hunk of the first cut alone: that hunk
now answers nothing for such a name (reached without the dialog). Rows H5.save, H5.open: RED
before this pass; H6.save, H6.open (`~nosuchuser/x`, `~nouser.sch`): as before; H1's
expectation for `~` alone follows. A typed folder without `~` at `OK`: as it was (issue
2157, Limits).

**R4 (F5): BUILT, the small way** (thirteen product lines). `export_link_loops`: the walk of
`export_lands_in` ends on a link still. `export_refused` (a picture), `export_selection` (the
Selection entries of PNG and SVG) and `export_not_written` (what `svg_draw()` asks after its
open failed) say the driver's sentence, before the engine is asked where there is a look
before. One choice of mine inside it: `export_lands_in` follows 40 links, not 32, as the
system does when it opens a file, so that no name the system can still write through is
refused, and the reader's 34 links into a folder that is not there are said with their true
cause (row K7b). Rows K7.png, K7.svg, K7b, K8: RED before this pass. A PDF or PostScript
export onto such a link takes the link's place, as before (row S3, a pin).

**R5 (F2): papers, nothing built.** Issue 2157's Limits and Confirm Y-C4 say exactly where
the start line's sentence shows (a terminal; `--pipe`) and where not (output to a file: no
line on either stream, exit 0, with a window and with `--nogui`; `--png` and `--svg` with a
window never end). Open Y-O1 says that a makefile gets neither the sentence nor an exit
code, with the reader's rows, recommended `1` and the sentence wherever the standard error
goes. Defect Y-D1 names `--png` and `--svg`.

**R6: two lines on the confirm cards, nothing built.** Confirm Y-C3 (the PNG through a
dangling link in a folder that cannot be written: what it did, what it does, how to undo);
Confirm Y-C1 (the box before the folder's error at `Open sim. dir. term.`).

**R7 (F7): rows.** E3b of the 2160 suite (three tabs): RED on the Tcl of HEAD (the second
tab in front, the netlist folder), green now. R4.term and R4.simterm say `a pin` in their
names.

**R8: cards, nothing built.** Defect Y-D4 (MEDIUM, a file whose name starts with `~`;
recommended: build), Y-D5 (LOW, a typed print with `~nosuchuser`), Y-D6 (LOW, the two PDF
doors onto a link to a read-only file); Y-D2 and Y-D3 as they were. Confirm Y-C5 stays.

Two quiz proofs quoted lines this pass changed and were brought along (the questions' words
hold): `file-dialog-tilde-is-home` (`file_dialog_getresult`'s line, and `[P_proc
::file_dialog_ok_goes_in]`), `terminal-doors-no-terminal` (`tab_ctx_cmd`'s line with `[list
$terminal]`).

How each red was seen (`/home/analog/gbs15/R11/Y/rp1/logs/red_*.out`, the display arm): the
new rows were written first and run on the code before the pass: the 2158 suite on the
binary of the first cut (D6), the 2157 and 2159 suites on the Tcl of the first cut rebuilt as
a share folder (`/home/analog/gbs15/R11/Y/share_p1`: `git show HEAD:` plus the first cut's
diff; 7 red in 2157: H1, H5.save, H5.open, K7.png, K7.svg, K7b, K8; 2 red in 2159: B4.term,
B4.simterm), the 2160 suite on the Tcl of HEAD (`share_before`: E3b red beside the rows the
receipt names; R4.term and R4.simterm green there).

The look cards Y-2 (with its new step 6) and Y-1 were run again as typed after the last
change, off screen in the user's form at 1366x768 (`/home/analog/gbs15/R11/Y/reh/logs/Y2_rp1.txt`,
`Y1_rp1.txt`): `~` typed in the `File:` field and `OK` clicked: no box comes, the dialog
stays (827x373+537+370, its `OK` in view) and shows the home folder; `~/r11try_y/pics`: it
shows that folder; `Cancel` closes it. The earlier steps as before (the picture written, the
link's sentence, the brace's sentence, `ab.pdf` written). Look Y-1: the five boxes with their
titles and words as before, the tab menu gone after `OK`, xschem works in the folder it was
started in; xschem ended with exit 0 and the tree's `sky130A` was unchanged after each run.

About this pass's runs: every start behind the guard, at `nice -n 15 ionice -c 3`, one
process tree at a time, with one slip: a `tclsh tests/headless/issue_stamp.tcl` of about a
second ran beside the runner at 14:25. The issue files were edited at 14:25:10, while the
runner (begun 14:24:20) was at the family's suites and before its fences began
(`test_issue_stamp` ran after 14:33); no product, suite, list or quiz file changed after the
runner began. No `kill`; no TaskStop needed; nothing on the user's screen; no terminal
program, no simulator (the stand-ins of the rows).

What I ran after the last change of this pass (each suite once per arm, one at a time, the guard before
each): runner `/home/analog/gbs15/R11/Y/rp1/run.sh rp1` (verdict lines `/home/analog/gbs15/R11/Y/logs/fam_rp1.txt`,
each run's own lines in `logs/fam_rp1/`): begun 14:24:20 load 12.08 ; ok_to_run: waited 60 s (GO, HOLD or load) ; ended 14:39:10 load 9.19. The fourth column is the display arm
at 1366x768 (`AUDIT_SCREEN=1366x768x24`), for the four suites of the item.

| suite | `--nogui` | display | `--logdir` | display, 1366x768 |
|---|---|---|---|---|
| `test_export_names_say_nothing_written_2157` | ALL PASS (15), 4 skip lines | ALL PASS (34) | ALL PASS (34) | ALL PASS (34) |
| `test_export_that_writes_takes_line_away_2158` | ALL PASS (9), 2 skip lines | ALL PASS (13) | ALL PASS (13) | ALL PASS (13) |
| `test_terminal_doors_no_terminal_said_2159` | ALL PASS (14), 5 skip lines | ALL PASS (25), 1 skip line | ALL PASS (27) | ALL PASS (25), 1 skip line |
| `test_working_folder_put_back_2160` | ALL PASS (14), 2 skip lines | ALL PASS (18) | ALL PASS (18) | ALL PASS (18) |
| `test_png_pdf_export_no_folder_said_2060` | ALL PASS (13), 4 skip lines | ALL PASS (26), 1 skip line | ALL PASS (28) |  |
| `test_simulate_no_terminal_said_2061` | ALL PASS (26), 3 skip lines | ALL PASS (28), 1 skip line | ALL PASS (30) |  |
| `test_simulate_stop_line_2054` | ALL PASS (3), 1 skip line | ALL PASS (7), 1 skip line | ALL PASS (8) |  |
| `test_export_view_and_selection_2004` | ALL PASS (30), 7 skip lines | ALL PASS (73) | ALL PASS (73) |  |
| `test_svg_export_fail_1614` | ALL PASS (8) | ALL PASS (8) | ALL PASS (8) |  |
| `test_more_sentences_in_status_line_1988` | ALL PASS, 2 skip lines | ALL PASS | ALL PASS |  |
| `test_ase_terminal_pick_1724` | ALL PASS (272) | ALL PASS (272) | ALL PASS (272) |  |
| `test_menu_keys_follow_table_2003` | ALL PASS (33), 1 skip line | ALL PASS (54) | ALL PASS (54) |  |
| `test_preview_name_inject_1601` | ALL PASS (20), 1 skip line | ALL PASS (38) | not run |  |
| `test_file_doors_ask_1959` | ALL PASS (16), 2 skip lines | ALL PASS (64) | not run |  |
| `test_yes_on_never_saved_sheet_opens_save_as_2032` | ALL PASS (2), 1 skip line | ALL PASS (80), 1 skip line | not run |  |
| `test_save_asks_after_another_tabs_save_2096` | ALL PASS (4), 3 skip lines | ALL PASS (73), 1 skip line | not run |  |
| `test_ps_valid_1350` | ALL PASS (28), 1 skip line | ALL PASS (28), 1 skip line | not run |  |
| `test_hier_pdf_links_1333` | ALL PASS (89) | ALL PASS (89) | not run |  |
| `test_waves_gate` | ALL PASS (33) | ALL PASS (42) | not run |  |
| `test_sim_plain_run` | ALL PASS (54) | ALL PASS (54) | not run |  |
| `test_quit_asks_again_1998` | ALL PASS (11), 1 skip line | ALL PASS (34) | not run |  |
| `test_close_entries_follow_ctrl_w_2107` | ALL PASS (2), 1 skip line | ALL PASS (16), 1 skip line | not run |  |
| `test_wait_marks_same_window_1963` | ALL PASS (3), 9 skip lines | ALL PASS (15) | not run |  |
| `test_selection_dim_1769` | ALL PASS (34), 3 skip lines | ALL PASS (92), 2 skip lines | not run |  |
| `test_op_values_marked_after_edit_1962` | ALL PASS (25), 2 skip lines | ALL PASS (37) | not run |  |
| `test_status_label_follows_tab_2079` | ALL PASS (0), 8 skip lines | ALL PASS (12) | not run |  |
| `test_notice_in_log_and_status_field_1970` | ALL PASS (3), 3 skip lines | ALL PASS (11) | not run |  |
| `test_netlist_case_collision` | ALL PASS (40) | ALL PASS (41) | not run |  |
| `test_results_select` | ALL PASS (378) | ALL PASS (378) | not run |  |
| `test_issue_stamp` | ALL PASS (102) | ALL PASS (102) | ALL PASS (102) |  |
| `test_home_isolation` | ALL PASS (123) | ALL PASS (123) | ALL PASS (123) |  |
| `test_startup_quiz` | ALL PASS (623) | ALL PASS (708) | ALL PASS (708) |  |
| `test_ase_saved_results_1705` | ALL PASS (79) | ALL PASS (92) | ALL PASS (92) |  |
| `test_registered_banner_1626` | ALL PASS (10) | ALL PASS (10) | ALL PASS (10) |  |
| `test_ase_simchoice_1395` | ALL PASS (31) | ALL PASS (31) | ALL PASS (31) |  |
| `test_fluid_capture_1817` | ALL PASS, 1 skip line | ALL PASS | ALL PASS |  |
| `test_no_untitled_litter` | ALL PASS (21), 1 skip line | ALL PASS (21), 1 skip line | ALL PASS (21), 1 skip line |  |

Not run in this pass: the full regression; the `--logdir` arm of the suites the grep found
(the `not run` cells); the reader's probes; anything in `/home/analog/g11o` or another copy;
Windows; the user's screen; a real terminal program or a simulator; the Look cards Y-3, Y-4
and Y-5 again (no line of theirs changed).
