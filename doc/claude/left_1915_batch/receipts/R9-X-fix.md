# R9-X: the netlist: the short form is said again at the end of a run (issue 2011); a device's line that comes out as `?` is said (issue 2012)

Builder of item X, ninth round, 2026-12-08, 11:57 to 12:50 MST (one pass, with repairs of
its own work after the rehearsals in the user's form; no second reader yet). Copy
`/home/analog/g9x` at `bf872871b`, not committed. Cards
`netlist-lacks-short-form-gone-at-the-end-of-a-run` -> `again` (issue 2011) and
`netlist-line-that-comes-out-as-question-mark-is-unsaid` -> `device` (issue 2012). Probes and
logs: `/home/analog/gbs15/R9/X/`. Both issue numbers are used.

**Procs and C functions changed or added (full names):**

- `src/token.c`, added: `netlist_unworked_device` (static). Changed: `netlist_unworked_note`
  (a device's line whose script failed is noted with Tcl's words; in VHDL the `?` goes before
  the comment), `netlist_unworked_end` (a clean netlist takes a stale short form down), and
  the comment over `netlist_unworked_hook` (no code).
- `src/scheduler.c`, changed: the `statusmsg` branch of `xschem()` (two new words after
  `-hold`: `-polite`, which leaves a held line of other words and a gesture under way, and
  `-win <win_path>`; without them it does and answers what it did).
- `src/xschem.tcl`, added: `netlist_unworked_err`. Changed: `netlist_unworked_comment`,
  `netlist_unworked_read`, `netlist_unworked_words_for`, `netlist_unworked_note`.
- `src/ase_window.tcl`, added: `ase::ui::lacks_field_again`. Changed: `ase::ui::run_finished`
  (one line, after `ase::ui::log_notice $key end`). `ase::ui::nocards_show`, the entries of
  issue 1940 and the rule of the sixth round's join are not touched.
- `src/startup_quiz_bank.tcl`: two questions, topic `Netlist` (it held three; the cap is six):
  `netlist-lacks-said-at-run-end`, `netlist-device-line-script-fails`.
- New suites, each registered in `hcases` AND `dcases` before `test_no_untitled_litter`:
  `tests/headless/test_netlist_lacks_said_at_run_end_2011.tcl`,
  `tests/headless/test_netlist_device_line_said_2012.tcl`.
- Changed suite: `tests/headless/test_netlist_unworked_line_said_1989.tcl`, row NU9 (its
  held line is now a block of netlist commands; a device's line of that kind is issue 2012's).
- Issue files 2011 and 2012 (new); issue 1989's file points at them in three places.
- `doc/claude/TEST_LESSONS.md`: one entry in section 4 (`xschem setprop` and a value the
  symbol's own check refuses).
- No Tcl variable is newly READ by name in C (`tclpropeval2_err` was read before);
  `netlist_unworked(err)` is set by C, as the other elements of that array are.

**A repair pass followed** (the second reader's findings, the driver's rulings in
`/home/analog/gbs15/R9/rulings9_X.md`): the section `## Repair pass` near the end is the last
state. It changed where the line of issue 2011 goes when the design's tab is not in view
(`ase::ui::lacks_field_again` is now one call; the engine keeps a line owed to a tab), took
the VHDL form of the first pass back, and reworded the three one-line forms. The sections
before it describe the first pass as it was handed back.

## What is built

### "Today", measured first (COMMON.md, point 24)

- **Card 1**: the reader's record of the eighth round on the unrepaired code
  (`/home/analog/gbs15/R8/Xv/logs/q14b.txt`, lines `K`: at the end of the run the line read
  `mouse = 570 -780 - selected: 0 path: .`), and this item's suite run with the unrepaired
  build: rows R1, R2, R4, R5 red (the table of rows). The card's "Today" is right.
- **Card 2**: `p0.tcl` with the unrepaired build, no display (`logs/p0_before.log`): a sheet
  with two devices whose script fails (a command that is not there; a variable that is not
  set) and a block of netlist commands that fails the same way: SPICE three `?` lines,
  Verilog two `?`, VHDL two `? `, Spectre NO line for the two devices, tEDAx nothing; no
  sentence anywhere. The card's "Today" is right (and for Spectre worse than it says).

### Issue 2012: the cause and the change

`print_spice_element` (and the Spectre, Verilog, VHDL printers) hand a line that starts with
`tcleval(` to `tcl_hook2` through `netlist_unworked_hook`. A script that raises is caught by
`tclpropeval2`, which answers `?` and leaves Tcl's words in `::tclpropeval2_err`. Issue 1989
said such a line only where a value with a stray brace was the cause (`netlist_unworked_note`
returned for `raised && !attr`). Now, for a DEVICE (`netlist_unworked_device`: the symbol has
at least one pin and its type is neither `netlist_commands` nor `netlist_options`), the note
is made with Tcl's words (cut as the value of a stray brace is, one line): the comment
(`netlist_unworked_comment`: `... Its line cannot be worked out: Tcl says <words>`), the
device in the netlist's one sentence, and, because the comment travels with the file, every
door of issue 1989 that asks the file (`netlist_unworked_read` gives such a device a fifth
element, Tcl's words; `netlist_unworked_words_for` has the words for one such device, for
several, and for a mix with stray braces, in all five forms). A line that is no device's
returns as before. A line that works costs nothing more than before (nothing runs for it).

**VHDL** (found by `p0.tcl`): `vhdl.awk` joins a primitive's lines into one, so a comment
written before the `?` took the `?` into the comment; a compiler that stopped at the `?`
before would get a netlist without the device and no error. There the `?` now goes first
(`? -- NOT IN THIS NETLIST: ...`). The same held for issue 1989's `ns=a}{b` case in VHDL (a
sibling by the same cause: cured by the same line, not driven with that value).

### Issue 2011: the cause and the change

The short form is said by `netlist_unworked_end` (through `statusmsg_hold`) when the netlist
is written, in the window that netlists. The editor's hold is 5 s; after it the pointer's
readout takes the line. `ase::ui::run_finished` now queues `ase::ui::lacks_field_again` for
when the editor is idle (after the plot of the finished run). It asks the session's netlist
file for the short form (`ase::ui::netlist_lacks_why $key brief`) and writes it in the status
line of the window that holds the design (`ase::ui::annot_design_win`).

**Why it was "not small"** (measured, `logs/r1.txt`, `logs/r2.txt`): at the end of a run the
editor is on `.x1.drw`, the Waveforms window, and stays there. `xschem statusmsg` writes the
window the editor is on. So the engine's command got `-win <path>` (the context of that
window or tab is used for the label, the record and the hold, and the editor stays where it
is) and `-polite` (a line still held there that reads otherwise is left, and so is the
status line of a window with something in hand: a move, a copy, a wire or a shape being
drawn, a symbol or a text being placed, a selection box, a verb that waits for its object;
the answer says whether the line was written).

**It goes when it has stopped being true** (found by the rehearsal, `logs/r3.txt` line `B`:
after the cure and Netlist > `Recreate` the schematic window still read the short form):
`netlist_unworked_end` takes down a line that starts `The netlist lacks ` when a netlist a
hand asked for from that window lacks nothing. Row S3 holds the five short forms to that.

### Rows, and how each was seen red

Red = the suite's file run with the unrepaired build and its Tcl
(`XSCHEM=/home/analog/gopw/src/xschem tests/headless/gated_xschem.sh [--nogui] --pipe -q
--nolog --script <suite>`), logs `logs/s2012_red_final--nogui.log` (9 failed, 4 passed),
`logs/s2012_red_final.log` (10 failed, 4 passed), `logs/s2011_red_final--nogui.log` (4 failed,
0 passed), `logs/s2011_red_final.log` (9 failed, 1 passed).

`test_netlist_device_line_said_2012` (13 checks without a display, 14 with):

| row | what it reads | on the unrepaired build |
|---|---|---|
| ND1 | a right sheet: no comment, no `?`, no sentence, five formats | held (passes) |
| ND2a/b | the comment with Tcl's words, then the `?`; ONE sentence, the status line's short form | red |
| ND2c | display: the Command window holds it once, in the error colour | red |
| ND3a | the netlist's file says it in the five forms the doors use | red |
| ND3b | the cure (the attribute made right): the line is back, nothing said | held |
| ND3c | a variable that is not set; with it set (the other cure) the line is back | red |
| ND4 | a block of netlist commands and a thing with no pins: `?` as before, unsaid | held |
| ND5a/b | two failed scripts and a stray brace: ONE sentence, count 3; five: `and 2 others` | red |
| ND6 | a device in a block: named with the block's sheet | red |
| ND7 | a tool's own netlist: the comment, no sentence | red |
| ND8 | Spectre, Verilog comment forms; VHDL `?` first; tEDAx nothing | red |
| ND9 | a netlist written before this change reads as it did; a user's comment is no device | held |

`test_netlist_lacks_said_at_run_end_2011` (4 checks without a display, 10 with; the R rows
need the session window; the simulator is not started: a child process through the product's
own `execute`, ended by the suite, its end handled by `ase::ui::run_finished`):

| row | what it reads | on the unrepaired build |
|---|---|---|
| S1 | `-polite`: written when nothing is held; a held line of other words stands; same words again | red |
| S2 | `-win`: a window that is not there answers 0; the editor's own window is written | red |
| S3 | a clean netlist takes each of the five short forms down, leaves other words | red |
| S4 | something in hand (a move under way): `-polite` writes nothing; after the move is given up it writes | red |
| R1 | `Netlist and Run`, two resistors: the count at the netlist; the readout during; the short form again at the end, held; `Status: Ready` | red |
| R2 | `Run` of an earlier netlist: said at its end | red |
| R3 | a newer sentence the editor holds at the end stands | held |
| R4 | a run that fails says it too; `Status: Error` | red |
| R5 | the editor on another sheet at the end: the design window's line says it, the editor stays | red |
| R6 | after the cure, `Netlist and Run`: the stale line is down at the netlist; the end writes nothing | red |

### The user's form (their start line, a copy of their settings, the Tip of the day on, the simulator a copy at 2 threads)

`start.sh`, a fresh copy of the scratch workarea per run; block `bandgap`'s `R12` with
`ns=3}` (variant `brace`) or with `ns=3` and an instance `format` that reads a variable that
is not set (variant `script`). Records: `logs/r1.txt`, `logs/r2.txt` (1920x1080, brace) and
`logs/r3.txt` (1366x768, script) on the first cut; `logs/r2b.txt` (1366x768, brace) and
`logs/r3b.txt` (1920x1080, script) after the stale line's take-down was built; `logs/r2c.txt`
(1920x1080, brace) on the last build.

- 2011, 1920x1080 (`r2.txt`): `Netlist and Run`; 6 s later the pointer moved in the sheet:
  `mouse = 580 -780 - selected: 0 path: .`; at the end:
  `The netlist lacks R12: stray { or } in ns (see the Command window)` (editor on `.x1.drw`).
  A move right after the end left it (held); a move 6 s later took it. `Run` of the earlier
  netlist and the run key: the same at their end. A newer sentence said every second until
  the end: it stood, 1.5 s after the end too. Two session windows: said once; the second
  window kept its line. `(see the Command window)`: after `Run` the Command window held the
  sentence (line 4 of 11).
- 2012, 1366x768 (`r3.txt`): the netlist holds
  `* NOT IN THIS NETLIST: R12 on bandgap.sch. Its line cannot be worked out: Tcl says cannot read "::R9X_PDK_VAR_NOT_SET": no such` /
  `*+ variable` / `?`. One sentence in the Command window. Over the session window's status
  bar: the whole sentence, 517 characters, five text lines, 106 px, in view with the window
  raised, the window's lower edge at 763 of 768. `Status: Ready` on green, `VBG 1.573` (the
  figure of the bench without `R12`), and the simulator's log holds
  `Warning: Unusual leading characters like '?'`. The Simulation Log says the sentence at
  its end. **The cure followed** (the variable set, Netlist > `Recreate`): no comment in the
  netlist, the line over the bar down, nothing said. The variable unset, `Recreate`: the
  line is back.
- 2011, 1366x768 (`r2b.txt`): the same lines as at 1920x1080, door by door.
- 2012, 1920x1080 (`r3b.txt`): the same; the line over the bar on five text lines, in view
  with the window raised, the window's lower edge at 1075 of 1080. After the cure and
  `Recreate` the schematic window's status line is empty (the short form is taken down; on
  the first cut, `r3.txt` line `B`, it still stood).
- The Campaign form at 1366x768 with such a device (`r4.txt`, variant `script`): the note
  holds its own line about the run directory and
  `campaign: the netlist lacks R12 on bandgap.sch (its line cannot be worked out), and every point runs without it. Correct what its line reads and save the sheet: Run Campaign writes the netlist anew`;
  the note is 124 px tall, in view; the form is 943x484+421+175, `OK` and `Cancel` in view
  with their lower edge at 673 of 768.
- 2011 on the last build, 1920x1080 (`r2c.txt`): the same lines as `r2.txt`, door by door.
- At the end of every run of these records the session window lay partly under the
  schematic window and the Waveforms window (`r3.txt`: the line over the bar `in view at 0 of
  3 points`), which is the layout the card speaks of.

### Byte for byte, and the time of a netlist

`p1run.sh` (`logs/p1run.out`, `logs/p1_before.log`, `logs/p1_after.log`): the SPICE netlists
of every bench of `sky130A/xschem_libs/sky130_tests_ase`, `sky130_tests`, `sky130_fd_pr` and
`xschem_libs_newsym/examples` and `analyses`, the same sheets of this copy netlisted by
`/home/analog/gopw/src/xschem` (before) and by this copy's build (after), in a session that
has not read the PDK's settings, into the same folder. Both: `sheets=184 errors=0
netlist-sentences=0`. Five files differ, in one kind of line each: the path of the binary's
own tree (`** sym_path:` of a generator's symbol) and the name of the throwaway home
(`pre_osdi ...`). With those two names masked, 0 of 184 files differ. Lines that read `?`:
44 before, 44 after; comments of this kind: 0 before, 0 after. So no netlist of the tree's
benches gains a comment or a sentence, and the corner's line stays as it was.
(Made on the build that held every change to what the netlister writes; the two changes
after it are the in-hand guard of `xschem statusmsg -polite` and the words of the three
one-line forms, neither of which writes a netlist.)

The netlist of the bandgap bench (`p2time.tcl`, 30 netlists after 3 to warm up, four times
per build, the builds taking turns, on the shared machine; `logs/p1run.out`,
`logs/ptime2.out`): before, medians 96.1, 85.4, 121.9 and 117.0 ms; after, medians 93.6,
104.4, 100.3 and 96.4 ms. The runs of one build differ by more than the builds do: no
slowdown is measured. Nothing in the change runs for a line that works (one comparison of
the status line's text per netlist is added).

### What changed that nobody asked for (against the unrepaired code)

1. `xschem statusmsg -hold -polite ...` and `-hold -win <path> ...`: before, the words
   `-polite` or `-win` would have been written as the line's text. No caller in the tree
   passed them (`git grep -n 'statusmsg -hold -' bf872871b -- src tests` prints nothing).
2. A line in the schematic window's status line that starts `The netlist lacks ` is taken
   down by the next netlist asked from that window that holds every device. Before, it stood
   until the pointer moved.
3. VHDL: the comment of issue 1989 for braces that pair out of order now comes after the `?`
   on the line instead of taking it into the comment. (Taken back in the repair pass.)
4. Spectre: a device whose script failed had no line; it now has the comment.
5. The netlist's reader gives a fifth element for a device whose script failed
   (`netlist_unworked_read`); entries of a stray brace keep four.

### States beside the item that were tried

- Two session windows on one bench (`r2.txt`, `G`): above.
- The editor on the Waveforms window at the end (`r1.txt`, `D`; it is so after every run).
- A second sheet in a tab of the design's window at the end (row R5; the suite's xschem has
  tabs): the one status line says it and the editor stays on the other sheet.
- A run that fails (row R4). A newer held sentence (row R3, `r2.txt` `E`).
- Something in hand in the design's window (row S4: a move under way keeps the status
  line; driven through the engine's command, not through a run's end).
- No display: the S rows and the whole of the 2012 suite; `ase::ui::lacks_field_again`
  calls no `winfo`, `wm`, `raise` or `focus`.
- An older file: row ND9 (a netlist with issue 1989's comment reads word for word as it did).
- Not tried: Simulation > `Stop`; a campaign under way; `Re-run Point`; a run directory that
  cannot be written; the session window minimized at the end; the design's window closed
  while the run goes on (the code answers 0 for no window; not driven); a block one level
  down in the design's window at the end (`ase::ui::annot_design_win` finds a window
  descended into the design; not driven).

## Decisions that are the user's

1. **What a device is** (2012): a symbol with at least one pin that is no block of netlist
   commands or options. The alternative: a list of types. A thing with no pins is never said.
2. **Tcl's own words are shown** in the comment and the sentence. The alternative: words of
   ours for the common causes.
3. **A newer sentence the editor still holds wins, and so does a gesture under way (a move, a
   wire being drawn, a symbol being placed); the short form is then not said at all** in the
   schematic window at that run's end (2011). The alternative: say it when the hold is over
   or the gesture has ended (a timer).
4. **Every end says it**, a failed run too. The alternative: only a run that ended well.
5. **`Re-run Point` and a campaign's end are not doors of the line.** The card names the
   run; their own windows say it (issue 1989).
6. **The stale short form is taken down by a clean netlist** (not asked for by the card;
   built because the card makes the line stand longer). The alternative: leave it to the
   pointer.
7. **VHDL: the `?` before the comment.** The alternative: the comment alone. (Taken back in
   the repair pass: the comment first, as the eighth round wrote it.)
9. **The Campaign form's note, the Campaign Results line and the export's last line say
   `its line cannot be worked out` without Tcl's words**, so that they stay as long as issue
   1989's (the Campaign form was cut at 1366x768 by one more line in the sixth round). The
   whole sentence (Command window, over the status bar, Simulation Log) has the words. The
   alternative: Tcl's words there too. (Reworded in the repair pass: the three forms now say
   where the whole reason is.)
8. **A device in a block is named with the block's sheet** (`FK1 on blk.sch`), as issue 1989
   names it, not with a path of instances: a block's cell is netlisted once, wherever it is
   placed. The alternative: the first path that reaches it.

## Gaps I know of

- The states listed as not tried.
- 2012 was driven in the user's form with an instance `format` on `R12`: the tree's sky130
  resistors answer most wrong values themselves, so no value of theirs makes the script fail.
- The hold of the design window's line cannot be read from another window's context
  (`xschem get statusmsg_hold` answers for the window the editor is on); the rows read the
  hold with the editor on the design's window.
- The literal `The netlist lacks ` is in `netlist_unworked_end` (C) and in the words of
  `netlist_unworked_words_for` (Tcl); row S3 holds the two together.
- The take-down of the stale short form asks only whether the netlist under way noted a
  device; a netlist that was asked from the window and wrote nothing (a refusal after the
  netlister began) was not driven, and would take the line down too.
- The readers' "states untried" of COMMON.md point 32 that this item can meet and that were
  not driven: a campaign under way, `Re-run Point` under way, a block one level down with
  the bench edited above, a read-only sheet (the block came up read-only in the user's form
  and the line was said), a run directory that cannot be written.

## Findings

### F1 LOW (older, beside the item, its own card left by the user): the schematic window's status line is below the screen's edge in the user's saved window place at 1920x1080

`logs/r2.txt`: `.statusbar.1` is `in view at 0 of 3 points (off the screen)` with the main
window at `1307x1040+605+30`. The line this item says is said there. Card
`status-line-below-the-screen-edge-at-the-saved-window-size` was answered `leave`.

### F2 LOW (older, beside the item): a script cannot set a value with a stray brace once the resistors' check is loaded

`xschem setprop instance RD2 ns "3}"` after the first netlist of a sheet with sky130
resistors answers the instance's name and leaves `ns` as it was, with nothing said
(`logs/s2011_dbg.log`, lines `DEBUG`; before the first netlist it sets it:
`p_setprop.tcl`). Issue 1989's file says "or set by a script". Not cured.

### F3 LOW (older): in Spectre a device whose script failed had no line at all

Before this item not even `?` (`logs/p0_before.log`). Now the comment stands there.

## What the driver must decide

No run is red. The nine decisions above; 3 (a newer sentence or a gesture wins and the short
form is then not said for that run), 5 (`Re-run Point` and a campaign's end are not doors)
and 6 (a clean netlist takes the stale line down) are the ones a designer would notice
first. F1: in the user's saved window place the status line this card speaks through lies
below the screen's edge on the rehearsal screens (the card about it was left).

## Runs on the last state

Each suite alone through `tests/headless/run_suites.sh` with `env -u DISPLAY
AUDIT_DISPLAY=private`, at `nice -n 15 ionice -c 3`, one at a time (`fam.sh`; a suite that
timed out would have been rerun once: none did). Verdict files in
`/home/analog/gbs15/R9/X/logs/`: `finn.verdicts`, `find.verdicts`, `finl.verdicts` (after
the last change of C), then `lastn.verdicts`, `lastd.verdicts`, `lastl.verdicts` (after the
last change of the words, which is the last change of all).

**Without a display (`--nogui`), after the last change of C (`finn`)**

| suite | verdict |
|---|---|
| `test_netlist_lacks_said_at_run_end_2011` | PASS: ALL PASS (4 checks) |
| `test_netlist_device_line_said_2012` | PASS: ALL PASS (13 checks) |
| `test_netlist_unworked_line_said_1989` | PASS: ALL PASS (19 checks) |
| `test_ase_run_says_no_netlist_1984` | PASS: ALL PASS (2 checks) |
| `test_more_sentences_in_status_line_1988` | PASS: ALL PASS |
| `test_fluid_capture_1817` | PASS: ALL PASS |
| `test_issue_stamp` | PASS: ALL PASS (102 checks) |
| `test_home_isolation` | PASS: ALL PASS (123 checks) |
| `test_startup_quiz` | PASS: ALL PASS (457 checks) |
| `test_ase_saved_results_1705` | PASS: ALL PASS (79 checks) |
| `test_registered_banner_1626` | PASS: ALL PASS (10 checks) |
| `test_ase_simchoice_1395` | PASS: ALL PASS (31 checks) |
| `test_annot_stale_0684` | PASS: ALL PASS (56 checks) |
| `test_annot_blank_cause_0909` | PASS: ALL PASS (27 checks) |
| `test_ase_core` | PASS: ALL PASS (696 checks) |

**With a display, after the last change of C (`find`)**

| suite | verdict |
|---|---|
| `test_netlist_lacks_said_at_run_end_2011` | PASS: ALL PASS (10 checks) |
| `test_netlist_device_line_said_2012` | PASS: ALL PASS (14 checks) |
| `test_netlist_unworked_line_said_1989` | PASS: ALL PASS (26 checks) |
| `test_ase_run_says_no_netlist_1984` | PASS: ALL PASS (18 checks) |
| `test_more_sentences_in_status_line_1988` | PASS: ALL PASS |
| `test_notice_in_log_and_status_field_1970` | PASS: ALL PASS (11 checks) |
| `test_annot_stale_0684` | PASS: ALL PASS (56 checks) |
| `test_ase_window` | PASS: ALL PASS (392 checks) |
| `test_ase_plot_outputs` | PASS: ALL PASS (295 checks) |
| `test_netlist_keeps_selection_1923` | PASS: ALL PASS (159 checks) |
| `test_statusmsg_hold_0248` | PASS: ALL PASS (7 checks) |

**With the action log on (`--logdir`; `finl`, `lastl`)**

| suite | verdict |
|---|---|
| `test_netlist_lacks_said_at_run_end_2011` | PASS: ALL PASS (10 checks) |
| `test_netlist_device_line_said_2012` | PASS: ALL PASS (14 checks) |

**Without a display, after the last change of all (`lastn`)**

| suite | verdict |
|---|---|
| `test_netlist_device_line_said_2012` | PASS: ALL PASS (13 checks) |
| `test_netlist_lacks_said_at_run_end_2011` | PASS: ALL PASS (4 checks) |
| `test_netlist_unworked_line_said_1989` | PASS: ALL PASS (19 checks) |
| `test_startup_quiz` | PASS: ALL PASS (457 checks) |
| `test_issue_stamp` | PASS: ALL PASS (102 checks) |
| `test_registered_banner_1626` | PASS: ALL PASS (10 checks) |
| `test_home_isolation` | PASS: ALL PASS (123 checks) |
| `test_ase_saved_results_1705` | PASS: ALL PASS (79 checks) |
| `test_fluid_capture_1817` | PASS: ALL PASS |

**With a display, after the last change of all (`lastd`)**

| suite | verdict |
|---|---|
| `test_netlist_device_line_said_2012` | PASS: ALL PASS (14 checks) |
| `test_netlist_lacks_said_at_run_end_2011` | PASS: ALL PASS (10 checks) |
| `test_netlist_unworked_line_said_1989` | PASS: ALL PASS (26 checks) |

Also, on the build before the last change of the words (`famn`, `famn2`, `famd`, `faml`): the
same suites and `test_unworked_text_said_1972`, `test_ase_status_bar_says_it_1948`,
`test_edited_sheets_say_it_1950`, `test_run_says_stale_netlist_1969`,
`test_ase_op_cards_on_edited_bench_1938`, `test_ase_simchoice_1395` with a display, all
`PASS`; `test_placement_wire_gate` passed without a display (it skips itself with one),
`test_statusmsg_hold_0248` passed with a display (it skips itself without one). One red on
the way: `test_startup_quiz` row A9 (my two questions were over the budget of characters);
shortened, green since.

After that one line was added to the 2011 suite (`catch {test_sim_registry_isolate}`, as the
suite of issue 1970 has it: the R rows open an ASE-L session): the suite again on the three
arms, `PASS` 4, 10 and 10 checks, and `test_ase_simchoice_1395`, `test_registered_banner_1626`,
`test_home_isolation` without a display, `PASS` (`endn.verdicts`, `endd.verdicts`,
`endl.verdicts`).

Not run: the full regression (the driver's). Suites of `src/ase_window.tcl` beyond those
named were not run (the file has many; the change there is one new proc and one line in
`ase::ui::run_finished`, and the suites that read that proc's body or call it were run:
`test_annot_stale_0684`, `test_ase_window`, `test_ase_plot_outputs`,
`test_notice_in_log_and_status_field_1970`, `test_netlist_keeps_selection_1923`).

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R9/check_lists.tcl /home/analog/g9x`: both lists end at
`test_no_untitled_litter`, no entry twice; the quiz bank complete, no id twice.

## Repair pass

2026-12-08, 13:21 to 13:45 MST, on the rulings `/home/analog/gbs15/R9/rulings9_X.md` and the
reader's report `/home/analog/gbs15/driver/verify9_X.md` (probes in
`/home/analog/gbs15/R9/Xv/`). Each finding was seen first: F1, F2 by the reader's rows built
into the 2011 suite and run on the first-pass build (`logs/p2_red_2011_firstpass.log`: T1a,
T1b, T2 red); F3 by `logs/p2_red_2012--nogui.log` (ND8, ND8b red on the first-pass build;
the reader's device, a brace opened in one attribute and closed in another); F4 by ND3a
(red there).

**Procs and C functions changed or added in this pass (full names):**

- `src/scheduler.c`, added: `statusmsg_in_view` (static), `statusmsg_owe` (static),
  `statusmsg_owed_show`, the static tables `statusmsg_owed_ctx` and `statusmsg_owed_text`;
  changed: the `statusmsg` branch of `xschem()` (a tab that is not in view gets its record
  and hold alone, and the line is owed to it).
- `src/xinit.c`, changed: `switch_tab` (one line: a switch that draws shows the tab a line it
  is owed). `src/xschem.h`: one declaration (`statusmsg_owed_show`).
- `src/token.c`, changed: `netlist_unworked_note` (the VHDL special case of the first pass is
  gone: the comment first in every format, as the eighth round wrote it).
- `src/ase_window.tcl`, changed: `ase::ui::lacks_field_again` (one call, `xschem statusmsg
  -hold -polite -win <design's window>`; the three branches are gone).
- `src/xschem.tcl`, changed: `netlist_unworked_words_for` (the forms `campaign`, `results`,
  `export` for a device whose script failed).
- Suites: `test_netlist_lacks_said_at_run_end_2011` (R3 extended, R5 on a window of its own,
  new T1a, T1b, T1c, T2; the waits of R3 and T1a look for the end before the sentence is said
  again), `test_netlist_device_line_said_2012` (ND3a, ND8 changed; new ND8b).
- Issue files 2011 and 2012; `doc/claude/TEST_LESSONS.md` (two entries: a wait that keeps a
  sentence fresh; the design's tab in front at the end of a run that ended well).

**F1 + F2 (REPAIR).** `xschem statusmsg -hold -win <path>` asks whether that context is the
one its window shows: a window of its own always; a tab of the main window when it is the tab
in front (`main_window_ctx_path`). A tab that is not in front gets the line in its own record
and hold; the label, which belongs to the tab in view, is not touched, and the line is owed
(`statusmsg_owe`). `switch_tab`, when it draws, calls `statusmsg_owed_show`: the line is
painted and held anew if the tab's record still reads it. `ase::ui::lacks_field_again` always
addresses the design's own window or tab, so the line never goes up through another tab's
record, and `netlist_unworked_end`, which compares the record of the context that was
netlisted, cannot take it down from another tab (no change there).

**What the rows found on the way (older, beside the item, for a CARD).** A run that ENDS WELL
brings the design's tab in front before the line is said: `ase::ui::annot_refresh_after_run`
(issue 0684) does `xschem new_schematic switch <design's tab>` and then switches back to
where the editor was; with the editor on the Waveforms window (a window of its own, as after
every run) the main window stays on the design's tab. Seen in the suite (the record of the
tab in front moved from the other tab to `.drw` in the `update` that served the run's end,
`logs/p2_dbg.log`) and in the user's form at 1366x768 (`logs/r5.txt`, line `A`: a wire in hand in a tab with
`test_res.sch`, `tab in front .x2.drw`; after the end of the run `tab in front .drw`, the
window's title `xschem [3] - tb_bandgap.sch`, the label
`The netlist lacks R12: stray { or } in ns (see the Command window)`, the other tab's record
still the wire's readout and the wire still in hand there). The same record, line `B`: a run
ended with Simulation > `Stop` leaves the other tab in front: the label keeps the wire's
readout (`mouse = 610 -800 - selected: 0 w=610 h=-800`), and the design's tab brought in
front says the line in its label and record. So in the reader's state of
F1 (a run that ended well, a wire in hand in another tab) the schematic window shows the
design by the time the line is said, and the label is the design's. Rows T1a and T1b
therefore end with a run that FAILS (no refresh of the annotation: the other tab stays in
front); row T1c holds what a run that ended well does. The flip itself (the user's tab taken
from view at a run's end, a gesture begun there left behind) is not changed.

**F3 (TAKE BACK).** The VHDL text of issue 1989's case is byte for byte the eighth round's:
`-- NOT IN THIS NETLIST: F1 on rb.sch. Its line cannot be worked out: the value of val, (opening brace)3, has a brace without its partner ? `
(row ND8b; `logs/p5_before_firstpass.log` is another value of that issue, the same before
and after). Issue 2012's own case takes the same form in VHDL (row ND8): it says what the
card asks (the comment, the one sentence).

**F4 (REPAIR).** The three one-line forms for a device whose script failed:
`campaign: the netlist lacks F1 on other.sch (its line cannot be worked out: the Command window and the netlist's comment say why), and every point runs without it. Correct what its line reads (save the sheet if you change it): Run Campaign writes the netlist anew`,
`The netlist lacks F1 on other.sch (its line cannot be worked out: the Command window and the netlist's comment say why): these points ran without it.`,
`the netlist lacks F1 on other.sch (its line cannot be worked out: the Command window and the netlist's comment say why): the exported circuit is without it. Correct what its line reads (save the sheet if you change it) and export again.`
The netlist's comment is named beside the Command window because a session that did not
write the netlist (a campaign opened the next day) has no such line in its Command window,
and the comment is there. The forms of a stray brace are as they were. The word `device` for
a probe: a Limits line in issue 2012. The Campaign form with the longer line at 1366x768:
`logs/r4b.txt`: the note 144 px tall, in view; the form 943x504+421+155; `OK` and `Cancel` in
view with their lower edge at 673 of 768 (with the shorter line of the first pass: the note
124 px, the form 943x484, the same lower edge).

**F5 (rows).** R3 now also runs the next run's end over the pointer's readout, so it is red
on the code before (nothing said) and red where the line is written over anything; its wait
(and T1a's) looks for the run's end right after the events were served, before the newer
sentence is said again (the first pass's wait said it again first and could not see a write).
The polite blank: a Limits line in issue 2011.

**The sibling (a device whose VALUE is a failing script): NOT built.** The value is worked
out while the line is put together (the token's own `tcl_hook2` in the printers'
substitution), not at the line's end where `netlist_unworked_hook` stands; the device IS in
the netlist (`V1 net1 net2 ?`), so the comment's and the sentence's words (`lacks`, `does not
get the device`) do not fit and a second comment shape, reader branch and set of five forms
are needed. Size: about 40 lines of C in the four printers' substitution, about 50 of Tcl,
six rows, a rehearsal: an hour. A Limits line in issue 2012; a CARD.

**The generator symbol's name (older, the reader's, for a CARD, not repaired):** a name in a
netlist carries the tail of an earlier string, as long as the tree's path makes it:
`*  p1 -  tier_tcl(VDD)chem_libs/sky130_tests/... IS MISSING !!!!` (`gopw`) against
`...(VDD)hem_libs/...` (`g9x`) in `top.spice` of the sky130 benches, and
`M1 : mosgen_tcl(pfet_01v8)chem_library/generators/test_mosgen` instead of
`mosgen_tcl_pfet_01v8` with the sheets outside the binary's library path. The same on both
trees.

**Rows of this pass, and how each was seen red.**

| row | what it reads | red on |
|---|---|---|
| T1a | the design's tab not in view, the tab in view holds a sentence, the editor on another window, a run that fails: the label and that tab's record keep the sentence; the design's tab in front: the label says the line, held | the code before (`logs/c4_red_before_*2011.log`); on the first-pass build its well-ended form was red (`logs/p2_red_2011_firstpass.log`) |
| T1b | the same with a move in hand in the tab in view | the same two |
| T1c | a run that ended well: the design's tab is in front at the end, the line is in its label and record, the other tab's record keeps its own | the code before |
| T2 | the editor on the other tab at the end, then that tab's own clean netlist: its record and the label keep the readout; the design's tab in front says the line | the code before; the first-pass build |
| R3 | a newer held sentence stands; the next run's end says the line | the code before (it could not be red there before this pass) |
| R5 | the editor on a window of its own at the end (was: a second sheet in whatever this xschem opens it in) | the code before |
| ND3a | the three one-line forms | the first-pass build, the code before |
| ND8 | VHDL: the comment, the `?` at its end | the first-pass build, the code before |
| ND8b | issue 1989's VHDL text, byte for byte | the first-pass build (green on the code before: it is that code's text) |

The 2011 suite against the code before: 4 of 4 rows red without a display, 14 of 14 with one.
The 2012 suite: 9 of 14 and 10 of 15 (green there: ND1, ND3b, ND4, ND8b, ND9, the held rows).

**The simulator (COMMON.md, point 53).** First pass: seven rehearsals started simulations;
none ran the linked binary: `PATH` had `/home/analog/gbs15/R9/X/bin` in front, whose `ngspice`
is a link to the copy `/home/analog/opx_spike/bin/ngspice_v54`, the state names no simulator
entry and the copied list selects none, which leaves the program on the `PATH` in charge
(`ase::sim_status`; each record prints `ngspice=/home/analog/gbs15/R9/X/bin/ngspice ; sim=`).
This pass: `start.sh` puts `/home/analog/gbs15/R9/simbin` in front, rewrites the copied
`ase_simulators` to that copy and refuses a binary that leads into the linked tree
(`logs/sim_<name>.out`).

**Gaps of this pass.**

- When the user goes back to another tab after the line was painted for the design's tab,
  the window's label still reads the line until the pointer moves there (`logs/r5.txt`,
  line `A back on that tab`): the label is not repainted from a tab's record at a switch
  (older; every status line behaves so). Only a line OWED to a tab is painted at the switch.
- A tab that comes in front because the tab before it was closed is not shown its owed line
  (only `switch_tab` asks); not driven.
- The first pass's take-down of the stale line (`netlist_unworked_end`) writes the label
  through the context that was netlisted; ASE-L brings the design in front before it
  netlists, so the label is the design's then. A netlist of a tab that is not in view (a
  script's visit) was not driven.
- The rows T1a and T1b on the FIRST-PASS build were seen red in their first form (a run that
  ended well: `logs/p2_red_2011_firstpass.log`); in their last form (a run that fails) they
  were seen red on the code before only, not on the first-pass build, which was rebuilt.
- The user's-form rehearsal of this pass ran at 1366x768 only.

**Runs of this pass, on the last state** (`chain4.sh`, one at a time, `nice -n 15 ionice -c 3`,
`env -u DISPLAY AUDIT_DISPLAY=private`):

- My two suites and the 1989 suite, 2 times each, without a display (`logs/c4_mine_nogui.log`): `test_netlist_lacks_said_at_run_end_2011` PASS (4 checks), PASS (4 checks); `test_netlist_device_line_said_2012` PASS (14 checks), PASS (14 checks); `test_netlist_unworked_line_said_1989` PASS (19 checks), PASS (19 checks).
- The same, 2 times each, with a display (`logs/c4_mine_display.log`): `test_netlist_lacks_said_at_run_end_2011` PASS (14 checks), PASS (14 checks); `test_netlist_device_line_said_2012` PASS (15 checks), PASS (15 checks); `test_netlist_unworked_line_said_1989` PASS (26 checks), PASS (26 checks).
- The same, once each, with the action log on, `--logdir` (`logs/c4_mine_logdir.log`): `test_netlist_lacks_said_at_run_end_2011` PASS (14 checks); `test_netlist_device_line_said_2012` PASS (15 checks); `test_netlist_unworked_line_said_1989` PASS (26 checks).
- The family the reader ran, without a display, once each (`logs/c4_fam_nogui.log`): 29 of 29 `PASS`: `test_ase_netlist_display`, `test_ase_netlist_in_block_unsaved_1935`, `test_ase_netlist_refused_in_edited_block_1937`, `test_ase_run_says_no_netlist_1984`, `test_more_sentences_in_status_line_1988`, `test_netlist_holds_window_1924`, `test_netlist_keeps_selection_1923`, `test_netlist_log`, `test_run_says_stale_netlist_1969`, `test_unworked_text_said_1972`, `test_vhdl_component_index_1611`, `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`, `test_fluid_capture_1817`, `test_ase_simchoice_1395`, `test_notice_in_log_and_status_field_1970`, `test_placement_wire_gate`, `test_edited_sheets_say_it_1950`, `test_descend_refusal_channel_0251`, `test_shape_draw_gate`, `test_placement_preview_doors`, `test_annot_blank_cause_0909`, `test_op_annot`, `test_netlist_lacks_said_at_run_end_2011`, `test_netlist_device_line_said_2012`, `test_netlist_unworked_line_said_1989`.
- The family with a display (openbox), once each (`logs/c4_fam_display.log`): 9 of 10 `PASS`, `test_placement_wire_gate` skips itself there (it needs `--nogui`, issue 0355): `test_more_sentences_in_status_line_1988`, `test_ase_run_says_no_netlist_1984`, `test_notice_in_log_and_status_field_1970`, `test_unworked_text_said_1972`, `test_run_says_stale_netlist_1969`, `test_edited_sheets_say_it_1950`, `test_placement_wire_gate`, `test_netlist_lacks_said_at_run_end_2011`, `test_netlist_device_line_said_2012`, `test_netlist_unworked_line_said_1989`.
- The fences on `--nogui` are in the family above: `test_issue_stamp`, `test_home_isolation`,
  `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`,
  `test_fluid_capture_1817`, `test_ase_simchoice_1395`: `PASS`.
- No suite timed out; none was rerun.
- The netlists of the benches, before and after, once more (`logs/c4_p1run.out`): 184 sheets as
  SPICE by `/home/analog/gopw/src/xschem` and by this copy's build: with the binary's own
  tree and the throwaway home's name masked, 0 of 184 differ; lines that read `?` 44 and 44;
  comments of this kind 0 and 0; sentences 0 and 0.
- The sample of the other kinds (the reader's `n1.tcl`, a copy in the probe folder;
  `work/n1_*`): the sky130 benches (48 as SPICE; 6 each as Spectre, Verilog, VHDL, tEDAx): 0
  differ. The sheets of `xschem_library` (182 as SPICE; 14 each as Spectre, Verilog, VHDL,
  tEDAx): 5 files differ, none by a comment of this item: two `.include` lines name the
  probe's own output folder, one line names a sheet by its path (the binary of the other
  tree) or by its name (the binary's own tree), and `test_mosgen.vhdl` and
  `test_symbolgen.spice` hold the older residue in a generator's name (above).
- The time of the bandgap bench's netlist, once more (four runs of 30 netlists per build, the
  builds taking turns, load average about 15; `logs/c4_p1run.out`, `logs/ptime3.out`):
  before, medians 152.0, 156.6, 133.2 and 155.8 ms (fastest 131.5, 127.2, 118.8, 136.3);
  after, medians 153.8, 187.6, 143.2 and 138.0 ms (fastest 126.1, 136.8, 125.6, 122.8). The
  runs of one build differ by more than the builds do; no slowdown is measured.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
  `tclsh /home/analog/gbs15/R9/check_lists.tcl /home/analog/g9x`: as before.
- After the last edit (a line in the 2011 suite's header comment): that suite again, `PASS`
  4 checks without a display, 14 with one, 14 with `--logdir`, and `test_registered_banner_1626`,
  `test_home_isolation`, `test_ase_simchoice_1395`, `test_issue_stamp` without a display,
  `PASS` (`logs/end2n.verdicts`, `logs/end2d.verdicts`, `logs/end2l.verdicts`).
- Not run: the full regression (the driver's).


## Last small pass

2026-12-08, 14:06 to 14:12 MST, on the closing read's N1
(`/home/analog/gbs15/driver/verify9_X.md`, "Closing read of the repair pass").

- **N1 (repaired, one call).** `destroy_tab` (`src/xinit.c`), +1 line: `statusmsg_owed_show();`
  after `note_drw_front_drawn(); draw();`, the last statements of the branch
  `if(*window_count) { ... }`, where the surviving tab has become the current context and has
  been drawn. It is not in the `else` branch (no other tab: the last tab's close) and not in
  the Tcl proc `delete_tab`; nothing else of `destroy_tab` is touched.
- **Row T3** of `test_netlist_lacks_said_at_run_end_2011` (the tab in view is closed after a
  run's end that left the line owed to the design's tab: the editor is on the design's tab,
  its record and the label say the short form, held). Seen red on the build before the call
  (`logs/p3_red_2011.log`: the label kept the closed tab's readout).
- Issue 2011's Limits: the close is said as built. Issue 2012's Limits: the reader's sentence
  on VHDL (legal VHDL without the device, the eighth round's form), pointing at Open 4.
- Runs after it (`logs/p3d.verdicts`, `logs/p3n.verdicts`, `logs/p3l.verdicts`): the 2011
  suite `PASS` 4 checks without a display, 15 with one, 15 with `--logdir`; the 2012 suite 14
  and 15; the 1989 suite 19 and 26; `test_issue_stamp` and `tclsh
  tests/headless/issue_stamp.tcl`: `PASS` (102 checks) and `ISSUE-STAMP: ok (0 problems)`
  (`logs/p3s.verdicts`).
- Not built: nothing of this pass. N2 of the closing read (a label is not repainted from a
  tab's record at a switch; older) is as it was: a card.

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1989-a-device-whose-netlist-line-cannot-be-worked-out-is-said-in-the-netlist-and-at-it.md
 M src/ase_window.tcl
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/token.c
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_netlist_unworked_line_said_1989.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2011-at-the-end-of-a-run-the-schematic-windows-status-line-says-again-what-the-netlist-lacks.md
?? doc/claude/issues/2012-a-devices-netlist-line-that-comes-out-as-a-question-mark-is-said.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R9-X-fix.md
?? tests/headless/test_netlist_device_line_said_2012.tcl
?? tests/headless/test_netlist_lacks_said_at_run_end_2011.tcl
```

`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as it was given; it is not this item's.
