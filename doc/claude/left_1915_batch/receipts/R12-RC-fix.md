# R12-RC: a replayed line finds what the session meant: a form's line finds its device by name when the number fails; the line of a way down names the view and the copy of a bussed block (issues 2228 and 2234)

**READ `## Last pass` (the last section) FIRST, then `## Repair pass` and its second and
third parts: where they differ, the later stands, and the last pass is the state of the
code. `## Cards` and `## Decisions that are the user's` were rewritten at the last pass and
say the item as it now is; the sections between them and `## Repair pass` are the first
pass's record (the line's shape, the stops' sentences and the figures there are older).**

Item RC of the second batch of the twelfth round, builder's receipt. Copy `/home/analog/g13rc`
(a linked worktree at the round's base `da2c31c76`); the code before the batch
`/home/analog/g12t` (read only: only its binary was started, through my copy's launcher with
`XSCHEM=/home/analog/g12t/src/xschem`, with my suite files). Probes and logs:
`/home/analog/gbs15/R13/RC/`. Started 23:11:39 on 2026-12-11 (MST, by `date`), limit 01:01:39 on
2026-12-12; this receipt written from 00:07 and closed at 00:19. The guard never waited (0 s). Both issue numbers
are used. Nothing is committed.

**Procs and C functions changed or added, by full name**

- added: `descend_log_line()` (`src/actions.c`; declared in `src/xschem.h`).
- changed: `descend_schematic()` (`src/actions.c`: it notes the copy and the form's view and
  writes its line through `descend_log_line()`); `descend_symbol()` (`src/save.c`: its one
  line goes through `descend_log_line()`).
- changed: the branches `descend` and `apply_properties` of `scheduler()` (`src/scheduler.c`).
- changed: `slickprop::log_apply` (`src/property_form.tcl`).
- not touched: `apply_symbol_prop()`, `apply_instance_properties()` (`src/editprop.c`: the
  brief named the first; the finding of the device is in the branch, where issue 2168's stops
  are); `slickprop::do_apply`, `slickprop::apply`, `slickprop::refind` (T's and B's);
  `log_action_descend()` (`src/util.c`: called as before, from one place now);
  `hi_descend_current`, `hi_descend_finish`, `hi_descend_do` (the form's road; R part 2's
  `xschem unselect_all` is as it was); every proc of the replay (RA's). (AT THE REPAIR
  PASS `hi_descend_finish` gained two lines: see the list in `## Repair pass`.)

## Cards

(As the item now is, after the last pass.)

- `older-a-replayed-form-line-names-its-device-by-a-number-of-one-session` (N23) -> `build`:
  **built**, issue 2228. The form's line names the cell, the cell before (`-of`) and the
  place (`-at`). At Tools > `Replay action log...` it is applied to the device under its
  number that has its name and stands at its place; where the number fails, to the one
  device of that name, cell, text and place; else nothing is written and the replay stops
  with one sentence. The driver's rulings on the way are the `delegated` cards D1, D2, D4,
  D5, D6 of `## Decisions that are the user's`.
- `older-the-session-log-the-line-of-the-descend-form-names-neither-the-view-nor-the-copy-of-a-bussed-block`
  (N34) -> `build`: **built**, issue 2234: the line names the copy, the view's file and
  (ruled at the repair pass) the form's `Edit` or `Read only` (cards D3, D7).
- The driver's added ruling (18:04): the usage sentence of `xschem apply_properties` names
  `[cell]`: **built**, with row RC2228-N10 (it names `[-of cell_before] [-at x y]` too).

## What is built

### Issue 2234: the line of a way down

"Today" measured first on the unrepaired build (`p1/probe.tcl`, `p1/out.txt`): the log held
`xschem descend -inst x1` for a way down through a second schematic, and
`xschem descend -inst xb[1:0]` (bare, no copy) for a bussed block from the form and from the
way down that asks the box alike; `xschem descend_symbol -inst xb[1:0]` for its symbol. A fresh xschem's replay drew
the session's wire into the DEFAULT schematic and saved it there, then stopped at the bussed
block (`invalid command name "1:0"` in the F3 row's red, `door 0` in W4's). The card's
"Today" holds.

Now `descend_schematic()` writes `xschem descend [-own] -inst <name> [-copy <n>] [-view <file>]`
through `descend_log_line()`: the copy that was entered (from the box, the form or ASE-L's way
home), the form's one-shot view as the form gave it, the name and the file as list words
(`Tcl_Merge`: `x1` stays `x1`, `xb[1:0]` becomes `{xb[1:0]}`). The branch `descend` reads
`-copy` (no box) and `-view` (it sets the form's one-shot `hi_descend_view_path` for the one
way down and empties it after). A `-view` whose file is not there raises and opens nothing.
`descend_symbol()` writes its name the same way (the sibling with the same cause). A line
written before is read as before.

### Issue 2228: the form's line

"Today" measured first (the suite on the before binary): a line whose number is no instance,
or another device, stops the replay (issue 2168's stops). The card's "Today" holds.

Now `slickprop::log_apply` ends the form's line with `-of` and the cell the device had when
the form read it (`nav(sym)`), and the branch `apply_properties`, at the door's replay only,
finds the device by the name in the line's old text where the number fails: exactly one device
of that name, of that cell, whose text is the line's old text, and the device under the number
does not have the line's new name. Otherwise issue 2168's stops and sentences stand, word for
word. A first cut proved by the text alone and left the line as it was; measured on it
(`p5.tcl`, `p5out.txt`), a capacitor with a resistor line's name and text took the line, which
ruling 3 forbids ("the stop stays where the cell differs"): so the line names the cell.

## Rows, and how each was seen red

Red runs: my copy's suites on the before binary (`XSCHEM=/home/analog/g12t/src/xschem`), files
`redfin_arm*_test_descend_line_names_view_and_copy_2234.txt` and
`redfin2_arm*_test_replayed_form_line_finds_by_name_2228.txt` in the probe folder.

- `test_descend_line_names_view_and_copy_2234`: red before A1 A2 A3 A6 A7 A8 W1 W2 W4 W5 V1 V2
  V3 (every arm), F3 (display), F2 (session log on): 13 of 19, 14 of 21, 15 of 22
  (`redfin3_arm*`). Green before, as controls: A4 (an older line), A5 (a bus with no copy asks
  the box), W0, V0, W3 (the sessions themselves), F1 (the form lands right; the session was
  never wrong), A9. Row A9 (a refused way down must not leave its view behind for the next
  one) guards a line of mine: seen red in a control build with that one line taken out
  (`ctl_nogui_*.txt`: `1 FAILED (18 passed)`), the file then put back byte for byte (md5) and
  built again.
- `test_replayed_form_line_finds_by_name_2228`: red before N1 N2 N3 N9 N10 N12 P2 (every arm),
  F1 F2 (session log on): 7 of 16, 7 of 19, 9 of 22. Green before: the stops that stay (N4,
  N5, N6, N6c, N7 and their sentences), N8, N11, P1, F3. N6's second half (the capacitor) and
  N6c were wrong on my first cut (text alone): `p5out.txt` says `door 1 -> 2k devices/capa`.

Rows turned in the same change:

- `test_replayed_form_line_keeps_cell_2168`: F1b and F3b (the log file's line ends with
  `-of devices/res`). I1, I1b and I2, which the plan expected to turn, hold AS THEY WERE: their
  lines name no cell, and a line without `-of` is not looked up by name (a comment at the
  suite's head says so). I9 holds (confirm card C3).
- `test_ase_trip_home_takes_its_sheet_2177`: G2177-L3 (`xschem descend -inst {xb[1:0]} -copy 2`).
- `test_selflog_grep_guard`: the two rows that counted `log_action_descend("descend"` and
  `log_action_descend("descend_symbol"` count `descend_log_line(` now; one row added for the
  one emit inside `descend_log_line()`.
- `src/startup_quiz_bank.tcl`: the proofs of `replay-after-yes-at-own-schematic` and
  `replay-form-ok-keeps-the-cell` quoted two calls I respelled (row A15 was red once); they
  follow the calls, and one word of the second question's `why` ("names another cell").

## What I ran (the last pass; my two suites again after the last build `make6.txt`; one suite at a time)

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_replayed_form_line_finds_by_name_2228` | ALL PASS (16) | ALL PASS (19) | ALL PASS (22) |
| `test_descend_line_names_view_and_copy_2234` | ALL PASS (19) | ALL PASS (21) | ALL PASS (22) |
| `test_replayed_form_line_keeps_cell_2168` | ALL PASS (20) | ALL PASS (31) | ALL PASS (33) |
| `test_ase_trip_home_takes_its_sheet_2177` | ALL PASS (54) | ALL PASS (61) | ALL PASS (64) |
| `test_selflog_grep_guard` | ALL PASS (392) | ALL PASS (392) | ALL PASS (396) |
| `test_new_tab_door_writes_its_line_2171` | ALL PASS (8) | ALL PASS (8) | ALL PASS (44) |
| `test_way_down_busy_other_reason_2172` | ALL PASS (18) | ALL PASS (27) | ALL PASS (32) |
| `test_limits_line_in_form_2167` | ALL PASS (7) | ALL PASS (36) | ALL PASS (38) |
| `test_form_stays_other_tab_2165` | (display only) | ALL PASS (37) | ALL PASS (37) |
| `test_own_schematic_taken_is_logged_2119` | ALL PASS (7) | ALL PASS (7) | ALL PASS (13) |

`skip:` lines of my two suites: on `--nogui` `RC2228-N4b N5b N7b` (the Command window's
sentences), `RC2228-F1 F2 F3` and `RC2234-F1 F2 F3` (the forms); on the display without the
session log `RC2228-F1 F2 F3` and `RC2234-F2`. With `--logdir` no row is skipped.

Fences, `--nogui`, all `ALL PASS`: `test_issue_stamp` (102), `test_home_isolation` (123),
`test_startup_quiz` (683; display 768), `test_ase_saved_results_1705` (79),
`test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31), `test_fluid_capture_1817`,
`test_no_untitled_litter` (21; display 21), `test_snprintf_fmt_1608` (48). On the display also
`test_issue_stamp`, `test_home_isolation`.

From the grep of `tests/` for the literals I respelled (`descend -inst`, `descend_symbol
-inst`, `descend -own`, `log_action_descend`, `apply_properties`), `--nogui`, all pass:
`test_descend_doors_1228` (31), `test_descend_log_absorb` (23; display and `--logdir` too),
`test_descend_goback_selflog` (three arms), `test_descend_symbol`, `test_ase_find_var_1909`
(184), `test_ase_sod_saved_marks_1901`, `test_block_tab_closes_without_a_word_2077` (18),
`test_netlist_block_definition_said_2091` (18), `test_netlist_holds_window_1924` (17),
`test_netlist_keeps_selection_1923` (146), `test_own_hilight_stays_1918` (72),
`test_raw_read_dispatch` (139), `test_u_says_why_after_a_way_up_2048` (42),
`test_undo_kept_across_a_look_2008` (137), `test_undo_kept_when_block_is_as_it_was_2047` (58),
`test_walks_leave_window_1916` (151), `test_way_down_of_a_tab_that_only_carried_2097` (2;
display 16), `test_wave_sigbrowser_0319` (24), `test_wave_sigbrowser_i11` (50),
`test_device_limits` (31), `test_count_correction_said_2154` (17),
`test_unworked_text_said_1972` (15); display: `test_wave_sigbrowser_panes` (115).

`tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13rc`: two terminators, no entry
twice, the quiz bank complete. `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.

As the regression's display lane starts a suite (COMMON, point 88): each of my two suites
started from a startup folder of mine (`/home/analog/gbs15/R13/RC/lane/`) with `--logdir` on
the private display: `ALL PASS (22 checks)` both, and the folder is EMPTY after them;
`git status --short` in the copy is the list below.

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2168-a-replayed-line-of-a-property-forms-ok-keeps-the-devices-own-cell.md
 M src/actions.c
 M src/property_form.tcl
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M tests/headless/test_ase_trip_home_takes_its_sheet_2177.tcl
 M tests/headless/test_replayed_form_line_keeps_cell_2168.tcl
 M tests/headless/test_selflog_grep_guard.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2228-a-replayed-form-line-finds-its-device-by-name-when-its-number-fails.md
?? doc/claude/issues/2234-the-line-of-a-way-down-names-the-view-and-the-copy-of-a-bussed-block.md
?? doc/claude/left_1915_batch/receipts/R12-RC-fix.md
?? tests/headless/test_descend_line_names_view_and_copy_2234.tcl
?? tests/headless/test_replayed_form_line_finds_by_name_2228.tcl
```

Both suites are in `hcases` and `dcases`, before `test_no_untitled_litter`. Quiz: two
questions under a NEW topic `What the session log holds` (the topics `Replaying the session
log`, `CIW and action log`, `Hierarchy` and `Property form` are at the cap):
`replay-form-line-finds-device-by-name` (true) and `descend-line-names-view-and-copy` (false).
`doc/claude/TEST_LESSONS.md`, section 5: two bullets (the quiz bank's proofs quote C calls; a
child xschem with `--logdir` gives a row its session log on every arm).

## Decisions that are the user's

(Rewritten at the last pass: the item AS IT NOW IS. Each `delegated` card is a ruling of the
driver's that changed what the Command window and the session log show, or what a replay
does; the user confirms or undoes it.)

`delegated` cards:

- **D1 (2228) the cell at every form line.** Asked: ruling 3 of the plan ("exactly one
  device of that cell has the name") and the first reading's finding that an older build
  reads the word behind `1` as the cell to GIVE. Chosen: every `OK` and `Apply` of Edit
  Properties writes `... 1 <cell> -of <cell before>`. Other options: `-of` alone (an older
  build then gives the device the cell before: measured wrong), no cell (the text alone as
  the proof; a device of another cell with that name and text is taken). Undo: drop the
  cell and `-of` from the `lappend more` of `slickprop::log_apply`; a line without the
  words is read as before the issue (issue 2168's stops); rows RC2228-F1, F2, F4 and F1b,
  F3b of issue 2168's suite turn back.
- **D2 (2228) `-at <x> <y>`.** Asked: the first reading's findings F1 and F2 (a twin of the
  name, cell and text was written). Chosen: the line holds the place of the device
  (`%.16g`); a replay compares it as numbers with an allowance of 1e-9 (ruling (i)). Other
  options: no place (twins cannot be told), the place as `xschem instance_coord` rounds
  it (a device off the grid is then never found). Undo: drop `-at` from the same
  `lappend`; no place is asked then (rows of group M and B2, B3, T2 turn).
- **D3 (2234) `1 ... -mode edit|read`.** Asked: the first reading (a replay stopped at the
  first edit below: `schematic is read-only`). Chosen: the line of the form `Descend
  into...` holds `1` behind the name and `-mode` with the form's `Edit` or `Read only` at
  its end; a replay makes the sheet below what the session had. Other options: no mode (a
  replay stops at the first edit below), a line of its own for the mode. Undo: the two
  `set ::hi_descend_mode` lines of `hi_descend_finish`; rows RC2234-R0 to R3, W1, V1 and
  F2119-L-form of issue 2119's suite turn back.
- **D4 (2228) the proofs under the line's number.** Asked: rulings (e), (f), (g). Chosen:
  the device under the number is the line's when it has the name of the old text (or of
  the new text while no device has the old name) and stands at `-at`; its cell and its
  text are not asked; a line whose old text holds no name is asked the cell and the place.
  Other options: ask the cell too (the third part: a log whose later line gave the device
  another cell stops when given again), ask the text too (the repair pass: a second replay
  stops), ask the name alone (before the issue: a namesake at another place is written).
  Undo: the call `apply_line_proof(idx, NULL, NULL, atx, aty)` of the branch takes `of`
  and `argv[5]` again (rows B1, B6, B10, then B4, B5, B7 to B9 turn).
- **D5 (2228) the proofs by name.** Asked: ruling 3 of the plan, rulings (c) and (e).
  Chosen: only a line of scope `current` that says both `-of` and `-at`; exactly one device
  of the old text's name; of the cell of `-of`, with the old text word for word, at the
  place; not where the device under the number already has the line's new name. Other
  options: name and cell alone (the plan's letter: it also writes the session's device in
  a later state), no lookup (issue 2168's stop). Undo: the arm `if(named == 1 &&
  elsewhere >= 0 ...` of the branch; every failing number then stops.
- **D6 (2228) what a stop says, and a line cut short.** Asked: rulings (j) and (h). Chosen:
  one sentence of at most 300 characters (what was found, the first proof that failed,
  what to do); a `-of` or `-at` without its words changes nothing and says one sentence,
  typed or replayed. Other options: the longer sentence that named both cells and both
  numbers; a cut line read as a line of an older log. Undo: the `found` texts and the two
  `TCL_ERROR` returns of the words' loop.
- **D7 (2234) the view as a file.** Chosen: `-view` holds the FILE the form gave (a full
  path), since a second schematic that is no named view has no name; a line whose view's
  file is not there raises and opens nothing. Other option: the view's name. Undo:
  `descend_log_line()`.

Open cards (not built):

- **O1 (2228, older).** An earlier line of a device met again after its later rename still
  stops (issue 2168, row I8): `follow` / `leave`.
- **O2 (2234, older).** The context menu's `Descend schematic (edit)` writes no mode
  (issue 2234, Open 3): `build` / `leave`.
- **O3 (2234, older).** A bussed block's bare line of a log written before still stops a
  replay: `read` / `leave`.
- **O4 (2228, older, beside).** A way down that answers 0 does not stop a replay, and the
  lines of the sheet below are given to the sheet above (the driver's card for the third
  batch).
- **O5 (older, issue 2168's).** One of issue 2168's three sentences, for a line with
  neither `-of` nor `-at`, measured 303 characters without the door's beginning (row J1
  does not count them): `shorten` / `leave`.
- **O6 (older, beside).** Finding F1 below: a script's `xschem apply_properties selected`
  after a second load writes nothing: `look` / `leave`.

What I searched for questions the user kept by name (COMMON, points 76 and 86): the issues
that hold `apply_properties`, `descend -inst` or `Replay action log` for the marks
`THE RULING IS STILL THE USER'S` and `for me` (none); `bash tests/headless/owed.sh show` (read
only; `owed_show.txt`): `rule 1619` (the replay door's wording, and which session it runs in)
and `rule 1620` (whether `unselect_all` is logged) stand beside this item. Nothing of either is
decided or changed: no word of the door, no session, no `unselect_all`.

## Findings

### F1 (LOW, older, beside): a script's `xschem apply_properties selected` after a second load writes nothing

`p3.tcl`, `p3out.txt`: after `xschem clear force` and `xschem load`, two devices selected with
`xschem select instance`, the call answers 0 and both keep their value; after the first load
of a fresh xschem the same call writes both (`p2out.txt`). Not on a form's road as far as I
measured (the form's own selection was not tried). Not built. Issue 2228, Open 5.

### F2 (MEDIUM, older, beside): the line of a way down does not name the form's `Edit` or `Read only`

`p4.tcl`, `p4out.txt`: with the setting `descend_readonly 1`, a session that went down by the
form's `Edit` and drew a wire replays into a READ-ONLY sheet and the wire's line raises
(`xschem wire: schematic is read-only (use Edit > Make Editable to enable editing)`): the
replay stops. With the setting at its default, a `Read only` way down of the session is
editable in the replay. Not in the card (view and copy); not built. Issue 2234, Open 3. Cure's
size: one word in `descend_log_line()` and its reading in the branch, with the form's road
handing the mode down (`hi_descend_finish`, R part 2's neighbourhood).

### F3 (LOW, older): two suites of the grep are red or stall on a display, before and after alike

`test_descend_doors_1228` (registered in `hcases` only) says `1 FAILED (0 passed)` on the
display arm; `test_descend_symbol` (not registered) ends at the launcher's 200 s `TIMEOUT`
there. Both the same with the before binary (`before_display_*.txt`). Both pass on `--nogui`.
`tests/headless/test_action_replay.sh` (not registered, by hand): `FAIL: log missing placed
instance`, as receipts R12-C and R12-D recorded before.

## Gaps I know of

- The user's start line, their settings, 1366x768: NOT driven. No form gained a line or a
  sentence; what a designer sees is the log's line in the Command window. The forms were
  driven on the private display at 1920x1080 by the suites: the form `Descend into xn[2:0]`
  itself (its two drop-downs, `Edit`, `OK`: rows RC2234-F1 to F3) and Edit Properties' `OK`
  (rows RC2228-F1 to F3).
- The look steps below were NOT rehearsed in the user's form.
- `tests/property_form/wrap.tcl` (not registered; it writes `/tmp/sh_pf_test.log`) was not
  run: its row pf47 replaces `slickprop::log_apply`, so it does not see `-of`.
- An xschem built before this issue reads `-of` as the cell to give the device (read in the
  code before: its `argv[7]`; not run). The other tree needs the reader with the writer.
- States not tried: a second tab or window in front while a line of the replay runs; a way
  down with something in hand; a read-only library (no code of mine is on those roads: the
  line is written where it was, with more words).

## What changed that nobody asked for

Measured against the before binary with the same suites and probes; nothing else differs
that I found:

- every way down into a bussed block writes `{name} -copy <n>` (the form, the way down that
  asks the box, ASE-L's way home, a walk), not the form's alone: the card says "any way down";
- `xschem descend_symbol -inst` writes a bussed name in braces (sibling, same cause);
- the first plain word behind the name is still the title's number, and a later one is not
  read, as before (`title_read`);
- `xschem apply_properties ... -of <cell>` right behind the old text, with no keep_name word,
  is read as `-of` (row N12); the code before took the word behind it for the cell to give.

## States beside the item, and what each did

- An older log (written by the unrepaired build, `p1/logdir/Xschem.log`) given to the repaired
  door: `door 0`, level 0 on `tb.sch`, as before (`p6out.txt`).
- No display: every replay of the suites' W, V and P groups runs in a child started `--nogui`
  under `timeout`; each ends.
- ASE-L's way home into a copy, on a second schematic: `test_ase_trip_home_takes_its_sheet_2177`
  on three arms (its line carries `-copy`, and `-view` where the level stood on a second
  schematic).
- The cell's own schematic after `Yes` in a bussed block: row A8 (`-own ... -copy 2`).
- A cell kept as library/cell/view and a flat cell with a second file: groups V and W.
- `u` after a line found by name: row N1b. Other devices selected when the line comes: N9.

## Steps to type (rehearsed off screen in the user's start at the repair pass, 01:58 on 12 December, at 02:32, and on the last pass's build at 04:30, the same end each time: `/home/analog/gbs15/R13/RC/uf/logs/rec.txt`, `rep.txt`)

Start, from the root of the workarea, on a COPY of the bench (the rehearsal's copy has the
block `x1` of `tb_bandgap` renamed `x1[1:0]` and a second schematic view `schematic_b` of the
cell `bandgap`, a copy of its `schematic`):
`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --logdir <a folder>`

1. Click the source `V1`, Properties > `Edit`, type another value (`0.2`), `OK`. The Command
   window's line reads
   `xschem apply_properties current 5 {name=V1 value="0.2"} {name=V1 value=0} 1 devices/vsource -of devices/vsource -at 240 -290`
   (the number is the session's). The bench has no resistor.
2. Click the bussed block, Edit > `Push schematic` (or the key `e`): the form
   `Descend into x1[1:0]` comes up. Set `View:` to `schematic_b` and `Iteration:` to the last
   copy, pick `Edit`, press `OK`: the window stands in `.x1[0].` on `schematic_b/bandgap.sch`,
   editable. The Command window's line reads
   `xschem descend -inst {x1[1:0]} 1 -copy 2 -view <the view's file, its full path> -mode edit`.
   Tools > `Insert wire`, two clicks, Escape; File > `Save`; Edit > `Pop`.
3. Quit. Put the schematic files back as they were. Start again the same way on ANOTHER
   sheet (`tb_bandgap_opamp`); after the start the Tip of the day is up (the closing
   reader's rehearsal, `verify13_RCc.md`): close it. File > `Open`, the bench's file (`V1`
   then has another number: 63 for 5 in the rehearsal), Tools > `Replay action log...`, the
   file `<the folder>/Xschem.log`.
   AS IT ENDED in the rehearsal (the run half of the door, `replay_action_log_run`; the
   chooser grabs the display): the door answers 1, the Command window says
   `# replayed action log {<file>}`, no `replay STOPPED`, no box and no form; `V1` reads
   `0.2` and is `devices/vsource`; the way down was made editable and the wire and the save
   were carried out (on the handed-back code and before the batch the replay stopped at the
   first edit below: `schematic is read-only`); the window ends on the bench, at the top, as
   the session did. The bench's file and the cell's default schematic are the session's,
   byte for byte. The second view's file holds the session's wire (`N 880 -190 1280 -190`);
   in MY rehearsals (01:58, 02:32, and again on the last build at 04:30) it differed from
   the session's file in the net names noted on its wires and in nothing else (17 wires,
   `lab=`: finding R-F1 below, older); the closing reader's own run gave the three files
   byte for byte (`verify13_RCc.md`). My run did not, so the sentence stays, as what my
   run measured.

## Join

- **JL (the session log).** `descend_schematic()`'s log site: one call each of
  `descend_log_line("descend -own", ...)` and `descend_log_line("descend", ...)`, then the
  bare `log_action(descend_took_own ? ...)`; `/usr/bin/grep -c 'log_action_descend(' src/actions.c`
  must say 1 (inside `descend_log_line()`), and `src/save.c` holds
  `descend_log_line("descend_symbol", n, instname_log, 0, NULL);`. An item that adds a word to
  the way down's line adds it in `descend_log_line()` and reads it in the `-inst` arm's loop of
  the branch `descend`. R PART 2 (as it stands after the repair pass): the line of a plain
  block on its default schematic is `xschem descend -inst x1`, word for word as before, by
  the key, the menu and a trip; by the FORM it is `xschem descend -inst x1 1 -mode edit`
  (or `read`); the form's `xschem unselect_all` is untouched. A row anywhere that quotes a
  bussed block's line needs `{name} -copy <n>`; one that quotes the form's line needs the
  `1` behind the name and `-mode edit|read` at the end.
- **JF (the property form; as it stands after the repair pass).** `slickprop::log_apply`
  alone changed: to a line of 7 or 8 words whose second word is `apply_properties` it
  appends the device's cell (to a line of 7 words only), `-of $nav(sym)` and `-at <x> <y>`.
  T's `slickprop::do_apply` builds the line as before; a spy that REPLACES `log_apply` sees
  none of the three, one that wraps it sees the words before them. A row that compares the
  LOG FILE's line with the list `do_apply` built must add `<cell> -of <cell> -at <x> <y>`
  (rows F1b, F3b of 2168's suite show how).
- **RB (lines that name objects by number).** My by-name rule cannot serve those lines as it
  is: it proves the device by the line's OLD TEXT and its `-of` cell, and RB's lines
  (`xschem select instance <n> clear`) carry neither. With a NAME in such a line,
  `get_instance()` finds it; that is a rule without a proof (a twin name takes the first).
- **RA (the replay).** No proc of the replay changed. The branch `apply_properties` still
  reads `replay_quit(live)` and `info level`, as issue 2168 built it.
- The quiz bank: the new topic `What the session log holds`; two older proofs respelled
  (`replay-after-yes-at-own-schematic`, `replay-form-ok-keeps-the-cell`): an item that also
  edits those lines of `src/actions.c` or `src/scheduler.c` re-reads the two proofs.
- The other tree: the one call that writes the way down's line is `descend_log_line()`; the
  by-name finding sits in the branch `apply_properties`, beside issue 2168's stops.
- Where the neighbours stand (read only, `diff` of their files against the base `da2c31c76`,
  at 00:14 on 12 December): no hunk of `/home/analog/g13r`, `g13ra`, `g13rb` or `g13s` meets
  mine. Theirs: `src/actions.c` in the load and save doors and in `get_sch_from_sym()` (RA),
  near the end of the file (RB); `src/scheduler.c` in later branches (RB); `src/save.c` in
  other functions than `descend_symbol()` (S). Mine: `descend_schematic()` and the function
  before it, the branches `apply_properties` and `descend`, one line of `descend_symbol()`.
  `/home/analog/g13t` was not there yet.

## About my own runs

- Every start went `sh /home/analog/gbs15/R13/ok_to_run.sh && nice -n 15 ionice -c 3 ...`; the
  guard printed no wait. One process tree at a time; serial `make` (seven builds, one of them
  the control build of row A9).
- Three batches ran past the shell's foreground time and were moved to the background by the
  harness (the display batch with `test_descend_symbol`'s 200 s stall, its before run, and the
  last `--nogui` batch); I started nothing beside them and waited with counted loops.
- No `kill`. No file left in the copy outside the list above; the suites' scratch folders are
  removed by their runs. Probe folders `p1/`, `p2work/`, `p5work/` are in my folder.

## What the driver must decide

1. C1 and C2 together: the form's line now carries `-of <cell>` and the replay asks name, cell
   AND text. Ruling 3 names name and cell. Keep the text proof, or take it out (one condition
   in the branch; rows N6 first half and F3 turn).
2. C3: the stop where the device under the number has the line's new name (2168's I9) stays.
3. F2: the form's `Edit` / `Read only` is not in the line (MEDIUM, older): a card, or a line
   for R part 2.
4. The plan said rows I1 and I2 of 2168's suite turn; they hold as they were (their lines
   name no cell). Say if a line WITHOUT `-of` should be looked up by name with the text alone.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify13_RC1.md`: 3 HIGH, 2 MEDIUM, 5 LOW)
and the driver's rulings (`/home/analog/gbs15/R13/rulings13_RC.md`). Started 01:38:00 on
2026-12-12 (MST, by `date`), limit 03:28:00. The rule of the pass: a replayed line never
writes a device the session did not edit; where it cannot prove the device, it stops with one
sentence. Probes, copies of the reader's probes and logs: `/home/analog/gbs15/R13/RC/rp/`
and `/home/analog/gbs15/R13/RC/uf/`. Nothing is committed.

### Procs and C functions changed or added in the pass, by full name

- added: `apply_line_proof()` (static, `src/scheduler.c`); the branch `instance_origin` of
  `scheduler()` (a read-only command: the place of a device as the sheet's file writes it).
- changed: the branches `apply_properties` and `descend` of `scheduler()`
  (`src/scheduler.c`); `descend_log_line()` (`src/actions.c`); `slickprop::log_apply`
  (`src/property_form.tcl`); `hi_descend_finish` (`src/xschem.tcl`: two lines around its
  `xschem descend`, the one-shot `::hi_descend_mode`).
- not touched in the pass: `descend_schematic()`, `descend_symbol()`, `slickprop::do_apply`
  (T's), `apply_symbol_prop()`, `apply_instance_properties()`, `hi_descend_current`,
  `hi_descend_do`, every proc of the replay (RA's), the context menu's road in
  `callback.c`.
- files of the pass beside those of the first: `src/xschem.tcl`,
  `tests/headless/test_own_schematic_taken_is_logged_2119.tcl` (`git status --porcelain`:
  19 lines, 17 after the first pass).

### The rulings, one by one

| ruling | finding | state | where |
|---|---|---|---|
| 1 | F1, F2: the twin written | BUILT | the proof of the PLACE (`-at <x> <y>`), and the proofs asked of the device under the number too: `apply_line_proof()` and the branch `apply_properties` (`src/scheduler.c`); `slickprop::log_apply`; the new branch `instance_origin` |
| 2 | F3: an older build reads `-of` as the cell | BUILT, measured on `/home/analog/g12t` | the form names the cell at every line: `... 1 <cell> -of <cell_before> -at <x> <y>` (`slickprop::log_apply`); a line whose cell is the cell of `-of` gives none |
| 3 | F5: `selected` and `all` looked up by name | TAKEN OUT | one test of the scope in the branch |
| 4 | F4: the form's `Edit` replays read-only | BUILT, measured on `/home/analog/g12t`; 20 lines of product code (comments not counted) in three functions | `-mode edit|read` in `descend_log_line()` (`src/actions.c`), read in the `-inst` arm's loop of the branch `descend`, handed over by `hi_descend_finish` (`src/xschem.tcl`) through the one-shot `hi_descend_mode` |
| 5 | F6: `-copy` beyond the bus | BUILT | the `-inst` arm raises one sentence, nothing is opened |
| 6 | F7: the stop's sentence | BUILT | one sentence: what was found, which proof failed, what to do |
| 7 | F8, F10 | nothing, as ruled | |
| 7 | F9: papers | DONE | the steps above (rehearsed in the user's start), the tip `replay-form-line-finds-device-by-name` |
| 8 | C2, C3, C4 kept | as ruled | the text proof stays; a line with neither word stops as before; the view by its full path |

**Ruling 1, how the place reads back.** The form writes the device's origin with `xschem
instance_origin` (new, read only): `%.16g`, the format of the sheet's file. At the replay the
line's two numbers and the device's are each printed in that format and the texts compared:
two places are the same when the file would hold the same text for both. Row M3: a device
at `300.123456789 -0.1` (`xschem instance_coord` gives `300.123 -0.1`); the line that
carries the full numbers finds it, the rounded ones are another place (M4). Row F4: the
form's own line of such a device, read from the log's file.

**Ruling 1, what follows from asking the device under the number too** (the driver should
know): a line whose number FITS is now stopped when the device does not read as the form
read it or stands elsewhere. So a log given a SECOND time on the sheet it already changed
stops at its first form line (the text is the new one), where before the item such a line
was applied (row B4). It is the ruling's letter ("the four proofs are asked FIRST of the
device under the line's number").

**Ruling 2, the measure on `/home/analog/g12t`** (its binary and Tcl, through my copy's
launcher, `--nogui`, on scratch sheets in my folder; probe `rp/m.tcl`, output
`rp/out_before.txt`). The reader's lines in the NEW shape:

| the reader's row | what `/home/analog/g12t` did | the saved file |
|---|---|---|
| `c2c` three lines, the numbers fitting (the third gives a cell) | door 1; `R8 1k`, `R2 5k`, `C1` a `devices/res` as the session made it | `devices/res` three times; no `-of`, no `-at` |
| `i4` scope `selected`, the number fitting | door 1, nothing written (as that build does for this call) | own cells |
| `i7` scope `all`, the number fitting | door 1; `R1 5k`, `R2 5k` | own cells: 2 `devices/res`, 1 `devices/capa`, 4 `devices/lab_pin`; 0 `-of`, 0 `-at` in the whole file |
| `m2` the line cut behind `-of`; behind `-at` | door 1, `R2 5k` | own cell |
| `s1` a script's call | answers 1, `R2 5k` | own cell |
| the number no instance; another device's | stops with issue 2168's two sentences | untouched |

ONE CASE WHERE THAT BUILD DOES MORE WITH THE NEW WORD THAN WITH THE OLD LINE (not among the
ruling's lines; the driver's to weigh): F2's own case, the line's number fitting a capacitor
NAMED as the session's resistor. That build wrote the line's value into the capacitor
before (its older defect; row `b2-old`: `R2 5k devices/capa`); with the cell in the line it
also makes it the line's cell (row `b2`: `R2 5k devices/res`). This build stops there (row
RC2228-B1). I did not take it for the ruling's STOP: the word is read as what it is (the
cell the session's device has), on a device that build never proves.

**Ruling 4, the measure on `/home/analog/g12t`** (the same probe, rows `d0` to `d5`): the
lines `xschem descend -inst x1 1 -mode edit` and `... 1 -mode read` go down exactly as the
plain line (level 1, the block's schematic, the start's mode); with `descend_readonly 1`
that build goes down read-only and the next edit stops the replay with `xschem wire:
schematic is read-only (use Edit > Make Editable to enable editing)`, as it does today. The
title's number `1` stands right behind the name BECAUSE of that build: its `-inst` arm reads
the word behind the name with `atoi` as the title's number, and `-mode` there would be the
number 0 (another kind of way down in `descend_schematic()`); so the shape was chosen that
it reads as today. A way down made BY the line (a script's call, a line typed again)
writes the line with its mode again, as it does with the view (row R1's third line; added
after the control build, so not seen red). At a replay through the door nothing is logged
again (measured: the replaying xschem's own session log holds no way down). STOP (b):
`hi_descend_finish` is in no hunk of `/home/analog/g13r`,
`g13ra`, `g13s` (their `git diff da2c31c76 -U0 -- src/xschem.tcl` hunk headers, read at
02:10); the form asks and shows what it did.

**Ruling 6, the sentence** (rows N4b, N5b, N6b, N7b, B1b, M2b, S1b hold every variant, on a
display): `xschem apply_properties: the device of this line (R2, number 999999) is not
proven on this sheet: the device named R2 was found (number <m>) but stands at another place
than when the form was applied; the line changed nothing and the replay stopped here:
replay the log in an xschem started the same way on the sheet as the session found it, or
make this edit by hand`. A line with neither word keeps issue 2168's sentences (row N6d).

### Rows red on the handed-back code and green now

Measured: the handed-back code was built again in my copy (its `src/` files from
`git show HEAD:` plus the reader's `RCv/src.diff`; `save.c` and `xschem.h` came out equal
to mine by `cmp`), my two suites run on it, then my four files put back (`md5sum -c`: OK)
and built again. Logs `hb_*`, `hb2_*`, `make_hb.txt`, `make9.txt`.

- `test_replayed_form_line_finds_by_name_2228`, `--nogui` (14 red of 32): N10, N12, N13,
  B1, B2, M2, M3 and M4 (the group stopped at M3: the command is new), S1 to S5, T2, T3.
  The twin: T2 `{R3 5k}` for `{R3 1k}`; B1 the capacitor made `R2 5k devices/res`.
  With the session log (`--logdir`): also N4b, N5b, N6b, N7b, B1b, S1b (the sentences),
  F1, F4 (the line's shape).
- `test_descend_line_names_view_and_copy_2234`, `--nogui` (10 red): A10, A11, A12, W1, W2,
  R0 to R3, V1; `--logdir` also F2. (R0, R1 and R2 as they stood then; a third way down,
  by the line given again, was added to them after.)
- Green there and now (the controls): N1 to N9, N11, M1, S6, T1, P1, P2; A1 to A9, W0, W3
  to W5, V0, V2, V3.
- Row B4 was written after the control build: it is red with the binary of
  `/home/analog/g12t` (`rp/g12t_2228.txt`: the second time the line is applied there) and
  was not run on the handed-back code.
- The reader's own cases, copies of `RCv/p1`, `p2`, `p4` run from `rp/c1`, `c2`, `c4` on the
  repair build with the reader's lines as they are: the cases whose door changed from 1 to
  0 are `b2`, `i1`, `i2`, `i3`, `i5`, `i8`, `q2` and no other; the reader's road 1 (`p5`)
  is rows T1 to T3 with the line in the new shape (`replayC` ends as the session,
  `replayA` and `replayB` stop and write nothing).

### Suites whose expected lines were turned for the new shape (never for what they prove)

- `test_replayed_form_line_keeps_cell_2168`: F1b and F3b (the log file's line: the words the
  form built, then `devices/res -of devices/res -at 100 0`; for F3b `-of devices/res -at 100 0`
  behind the cell the form gave). As ruled.
- `test_own_schematic_taken_is_logged_2119`: F2119-L-form (the form's line after `Yes`:
  `xschem descend -own -inst x9 1 -mode edit`; the rows of the menu's road and the key keep
  `xschem descend -own -inst x9`).
- My two suites: 2228's lines in the new shape, its sentences (N4b, N5b, N7b), N10 (the
  usage sentence), F1; 2234's W1, W2, V1 and F2 (the form's lines carry `1` and `-mode edit`).
- NOT turned in this pass: `test_ase_trip_home_takes_its_sheet_2177` (the trip's line has no
  mode) and `test_selflog_grep_guard` (no logging call was respelled).

### What I ran (the repair build; every row of the table down to `test_block_tab_closes_without_a_word_2077`, `test_walks_leave_window_1916` and `--nogui` of `test_descend_doors_1228` and `test_descend_symbol` again on the LAST build `make11.txt`, `rp/verdicts_fin6.txt` and `verdicts_fin7.txt`; the others on `make9.txt`; one suite at a time, behind the guard)

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_replayed_form_line_finds_by_name_2228` | ALL PASS (34) | ALL PASS (42) | ALL PASS (46) |
| `test_descend_line_names_view_and_copy_2234` | ALL PASS (26) | ALL PASS (28) | ALL PASS (29) |
| `test_replayed_form_line_keeps_cell_2168` | ALL PASS (20) | ALL PASS (31) | ALL PASS (33) |
| `test_descend_log_absorb` | ALL PASS (23) | ALL PASS (23) | ALL PASS (23) |
| `test_selflog_grep_guard` | ALL PASS (392) | ALL PASS (392) | ALL PASS (396) |
| `test_own_schematic_taken_is_logged_2119` | ALL PASS (7) | ALL PASS (7) | ALL PASS (13) |
| `test_ase_trip_home_takes_its_sheet_2177` | ALL PASS (54) | ALL PASS (61) | ALL PASS (64) |
| `test_new_tab_door_writes_its_line_2171` | ALL PASS (8) | ALL PASS (8) | ALL PASS (44) |
| `test_way_down_busy_other_reason_2172` | ALL PASS (18) | ALL PASS (27) | ALL PASS (32) |
| `test_limits_line_in_form_2167` | ALL PASS (7) | ALL PASS (36) | ALL PASS (38) |
| `test_form_stays_other_tab_2165` | (display only) | ALL PASS (37) | ALL PASS (37) |
| `test_selflog_output` | SKIP (needs Tk) | ALL PASS (90) | ALL PASS (90) |
| `test_raw_read_dispatch` | ALL PASS (139) | ALL PASS (139) | ALL PASS (139) |
| `test_own_hilight_stays_1918` | ALL PASS (72) | ALL PASS (75) | ALL PASS (75) |
| `test_undo_kept_across_a_look_2008` | ALL PASS (137) | ALL PASS (144) | ALL PASS (144) |
| `test_descend_goback_selflog` | PASS | PASS | PASS |
| `test_block_tab_closes_without_a_word_2077` | ALL PASS (18) | ALL PASS (21) | ALL PASS (23) |
| `test_device_limits` | ALL PASS (31) | ALL PASS (43) | ALL PASS (43) |
| `test_count_correction_said_2154` | ALL PASS (17) | ALL PASS (30) | ALL PASS (32) |
| `test_unworked_text_said_1972` | ALL PASS (15) | ALL PASS (18) | ALL PASS (18) |
| `test_startup_quiz` | ALL PASS (683) | ALL PASS (768) | ALL PASS (768) |
| `test_descend_doors_1228` | ALL PASS (31) | `1 FAILED (0 passed)` | `1 FAILED (0 passed)` |
| `test_walks_leave_window_1916` | ALL PASS (151) | ALL PASS (212) | ALL PASS (212) |
| `test_wave_sigbrowser_0319` | ALL PASS (24) | ALL PASS (35) | ALL PASS (35) |
| `test_netlist_keeps_selection_1923` | ALL PASS (146) | ALL PASS (159) | ALL PASS (159) |
| `test_wave_sigbrowser_i11` | ALL PASS (50) | ALL PASS (74) | ALL PASS (74) |
| `test_undo_kept_when_block_is_as_it_was_2047` | ALL PASS (58) | ALL PASS (58) | ALL PASS (58) |
| `test_ase_find_var_1909` | ALL PASS (184) | ALL PASS (296) | ALL PASS (303) |
| `test_ase_sod_saved_marks_1901` | PASS | PASS | PASS |
| `test_u_says_why_after_a_way_up_2048` | ALL PASS (42) | ALL PASS (44) | ALL PASS (44) |
| `test_netlist_holds_window_1924` | ALL PASS (17) | ALL PASS (133) | ALL PASS (133) |
| `test_netlist_block_definition_said_2091` | ALL PASS (18) | ALL PASS (20) | ALL PASS (20) |
| `test_way_down_of_a_tab_that_only_carried_2097` | ALL PASS (2) | ALL PASS (16) | ALL PASS (17) |
| `test_wave_sigbrowser_panes` | (display only) | ALL PASS (115) | ALL PASS (115) |
| `test_sky130_geometry_guards` | PASS | PASS | PASS |
| `test_no_untitled_litter` | ALL PASS (21) | ALL PASS (21) | ALL PASS (21) |
| `test_home_isolation` | ALL PASS (123) | not run | ALL PASS (123) |
| `test_descend_symbol` | PASS | not run (it stalls 200 s there on both builds: the reader's measure and my first pass's) | not run |

THE ONE RED: `test_descend_doors_1228` on a display (with and without the session log) ends
`RESULT: 1 FAILED (0 passed)` and names no row; the same with the binary of
`/home/analog/g12t` on the display arm (`rp/g12t_1228_display.txt`, my run; the reader saw
it too). It is registered for `--nogui` only, where it passes.

`--nogui` only, all pass: `test_registered_banner_1626` (10), `test_snprintf_fmt_1608` (48),
`test_ase_saved_results_1705` (79), `test_ase_simchoice_1395` (31), `test_fluid_capture_1817`,
and the unregistered `test_pin_rename_propagate`, `test_perform_action_reset_inst_prop`,
`test_edit_vi_prop_readonly`, `test_apply_properties_readonly`. `test_shape_setprop_log`:
SKIP (no Tk). `test_readonly_guard` (unregistered): `NORESULT` on this build AND with the
binary of `/home/analog/g12t` (finding R-F2). `test_issue_stamp`: ALL PASS (102),
run again after the last edit of an issue file. `tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13rc`: hcases 479,
dcases 444, no doubles, quiz complete. Builds: five of the repair code (`make7.txt` to
`make11.txt`; the tenth a comment, the eleventh three lines of the `-inst` arm) and one of
the handed-back code (`make_hb.txt`), serial, rc 0; the one warning
(`actions.c`, `assignment discards 'const'`, in a function I did not touch) is in the first
pass's `make1.txt` too.

### Findings of the pass (older, beside; none built)

- **R-F1 (LOW, older).** In the user's start, a wire drawn by hand (Tools > `Insert wire`)
  and saved leaves other net names noted on the sheet's wires (`lab=VSS` for `lab=#net1`,
  17 wires) than the same wire replayed from its log line `xschem wire ...` (which keeps
  the file's notes and writes `{}` on the new wire). The devices and wires are the same;
  the replayed file is not the session's byte for byte. Not traced to its cause.
- **R-F2 (LOW, older).** `test_readonly_guard` (not registered) ends `NORESULT` under
  `run_suites.sh --nogui` and leaves the autosave file `xschem_library/examples/Q1~.sch` in
  the tree, on the code before the batch too. I removed the file it left in my copy.
- **R-F3 (LOW, mine, cured in the pass).** My first name for the new command,
  `instance_at`, was an older command's (`instance_at <x> <y>`); the older branch won, the
  call failed inside `slickprop::log_apply`'s `catch`, and the form's line lost its words
  silently. Seen in the `--logdir` rows and a child's empty report; renamed
  `instance_origin`. `doc/claude/TEST_LESSONS.md` §5 has it.

### What is NOT done

- Road 2 of F1 (a way down that answers 0 and the replay goes on): not cured at its root,
  as ruled; issue 2228's Limits say it. The driver's card for the third batch.
- The context menu's `Descend schematic (edit)` says no mode (issue 2234, Open 3): it sets
  the mode after `descend_schematic()` has written the line, in `callback.c`; no row could
  drive that menu, so nothing was built there.
- (The point about a line that says `-of` and no `-at` is gone: ruling (c) built it, row
  N13.)
- The rehearsal was the run half of the door (`replay_action_log_run`), off screen at
  1920x1080; not the chooser, not at 1366x768, not on the user's screen.
- The tip-of-the-day questions were reworded, not added to (the mode is in the why of
  `descend-line-names-view-and-copy`).
- No full regression (by the brief).

### Join (added to `## Join` above; the reader's five points stand)

- Every word the form's line gains is read in the LOOP of the branch `apply_properties`
  (`-of <cell>`, `-at <x> <y>`, `keep_name` only at the seventh word, the first other word
  the cell), never by position. An item that adds a word adds it to that loop.
- `slickprop::log_apply` writes `<cell>`, `-of` and `-at` only to a line of the shape it
  knows (seven words, or eight with the cell; the second word `apply_properties`), all
  three or none. T owns `slickprop::do_apply`, which builds the line: one more word there
  and the three are silently not written, every form line is then read as a line of a log
  written before (no proof, no lookup). The rows that go red then run where the session log
  is on (`--logdir`): RC2228-F1, F2, F4 and F1b, F3b of 2168's suite. The join runs those
  five on `--logdir`.
- `hi_descend_finish` (`src/xschem.tcl`) sets the one-shot `::hi_descend_mode` before its
  `xschem descend` and empties it after; `descend_log_line()` reads it. An item that moves
  the form's call keeps both lines around it (rows RC2234-R0 to R3, W1, V1 go red if not;
  they run on every arm). R part 2: the mode's word is built here; the form's
  `xschem unselect_all` is untouched.
- The new branch `instance_origin` stands before `instance_bbox` in `scheduler()`; the
  older `instance_at <x> <y>` is untouched.
- The quiz bank: the proofs of `replay-form-line-finds-device-by-name` quote the two calls
  as they are after the last pass, `why = apply_line_proof(idx, NULL, NULL, atx, aty);`
  (under the number: the place) and `why = apply_line_proof(elsewhere, of, argv[5], atx, aty);`
  (by name: cell, text, place), and a line of `slickprop::log_apply`; the proof of
  `descend-line-names-view-and-copy` quotes `av[ac++] = "-mode";`.
- Neighbours, read at 02:10 on 12 December (`git diff da2c31c76 -U0`, hunk headers): no
  hunk of `/home/analog/g13r`, `g13ra`, `g13rb`, `g13s` is in `hi_descend_finish`,
  `descend_log_line()`, `descend_schematic()`, `slickprop::log_apply` or
  `apply_line_proof()`; `/home/analog/g13t` has no change yet.

### About my own runs in the pass

- Every start went `sh /home/analog/gbs15/R13/ok_to_run.sh && nice -n 15 ionice -c 3 ...`
  under a `timeout`; the guard never waited. One process tree at a time, serial `make`. No
  `kill`. No command was moved to the background.
- `/home/analog/g12t`: read, and its binary run from my copy's launcher
  (`XSCHEM=/home/analog/g12t/src/xschem`) with probes and scratch sheets in my folder;
  nothing written there (`find` for new `*~.sch` there: 0).
- The reader's folder `/home/analog/gbs15/R13/RCv/`: read only; copies of its probes ran
  from `rp/c1`, `rp/c2`, `rp/c4`, and of its user's-form scripts from `uf/`.
- The two starts in the user's form (`./sky130A/run.sh ... --norecent --logdir
  /home/analog/gbs15/R13/RC/uf/logs/ld_rec` and `.../ld_rep`, a third for a second replay)
  ran off screen on a private display, on a scratch copy of `sky130A` and of the user's
  settings inside `uf/home.rp`, removed after each run; no file `/tmp/Xschem.log*` was
  written, moved or deleted by me (every start carried `--logdir` or `--nolog`).
- The control build of the handed-back code replaced four files of `src/` for the two runs;
  they were put back from `keep_rp/` and checked by `md5sum -c`.

### What the driver must decide (the repair pass)

1. Ruling 2's shape and F2's own case on an older build: where the line's number fits
   ANOTHER device of the line's name, that build wrote the line's text into it before and
   now also gives it the line's cell (`rp/out_before.txt`, rows `b2`, `b2-old`). The
   ruling's five lines are clean there. Keep the shape (my reading), or weigh it as the
   ruling's STOP.
2. Ruling 1's letter stops a log given a second time on the sheet it already changed, also
   where its numbers fit (row RC2228-B4; before the item such a line was applied). Keep, or
   ask the proofs of the device under the number only where the name does not fit.
3. A line with `-of` and no `-at` is found by name without the place (row N13, by "a proof
   whose word is not in the line is not asked"). Keep, or let the lookup by name need both
   words (one condition; N13 turns).
4. Cards, not built: the context menu's `Descend schematic (edit)` says no mode (issue 2234,
   Open 3); R-F1 (the net names a hand-drawn wire leaves on a saved sheet are not what its
   replayed line leaves); R-F2 (`test_readonly_guard` leaves an autosave file in the tree
   and reports nothing); road 2 of F1 (the driver's own card).

### Last figures (read at 02:33 on 12 December, after the last run)

- `find /home/analog/g13rc -name '*~.sch' -not -path '*/.scratch/*' | wc -l`: 0 (one file,
  `xschem_library/examples/Q1~.sch`, was left by `test_readonly_guard` at 02:08 and removed).
- `git -C /home/analog/g13rc status --porcelain | wc -l`: 19.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- No process of mine is left; `/home/analog/gbs15/R13/HOLD` never appeared in the pass.

## Repair pass, second part

The driver's rulings on the repair pass's hand-back
(`/home/analog/gbs15/R13/rulings13_RC_add.md`): (a) accepted with one Limits line, (b) and
(c) to build, (d) the driver's. Started 02:35:35 on 2026-12-12 (MST, by `date`), limit
03:05:35. Product code only in the branch `apply_properties` of `scheduler()`
(`src/scheduler.c`; `apply_line_proof()` is called once more, unchanged). Nothing is
committed. WHERE THIS SECTION AND `## Repair pass` DIFFER (rows B4 and N13, point 2 and 3 of
its decisions, its Limits), THIS SECTION STANDS.

- **(b) BUILT: the line's own device met again goes on.** After the proofs on the old text
  failed (on the device under the number, and by name where that is asked), the device
  UNDER THE LINE'S NUMBER is asked once more: the name of the line's NEW text, the cell the
  line leaves it with (`<cell>`; the cell of `-of` where the line names none), the NEW text
  word for word, the place of `-at`. If it is all of that, the line changes nothing,
  answers 0 and the replay goes on. Never asked by name.
- **(c) BUILT: the lookup by name needs both words.** A line with `-of` and no `-at`, or
  the reverse, is asked the proofs it carries of the device under its number; where that
  one fails the replay stops, with the sentence `... a device named R1 was found under
  number <m>, and a line that does not say both -of and -at is not looked up by name`
  (row N13b).
- **(a)** issue 2228's Limits say the older build's case in the ruling's words.

**Rows** (`test_replayed_form_line_finds_by_name_2228`). Red on the repair pass's code and
green now (measured: the pass's `scheduler.c` put back from `keep_rp/` and built,
`make_p1.txt`, logs `p1_*`; then mine restored by `md5sum -c` and built, `make13.txt`):
N13 (turned: a line with one word and a failing number is NOT looked up; with a fitting
number it is applied), N13b (the sentence, on a display), B4 (turned: the same line a
second time goes on, door 1 both times, nothing modified, the sheet saved after the second
time byte for byte the one saved after the first), B5 (new: a rename's line met again).
Green there and now, the stops that stay: B6 (new: the device under the number has the new
text at ANOTHER place; or is of another cell), B7 (new, a limit pinned: two lines on one
device, the log given a second time: the device has the second line's text, the first line
stops). Every other row as before.

**What still stops where it was applied before the item** (issue 2228, Limits): a log with
two form lines on ONE device given a second time, or given on the sheet the session saved
at its end (row B7); a second replay in an xschem with other numbers (the met-again rule is
asked under the number only, as ruled).

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_replayed_form_line_finds_by_name_2228` | ALL PASS (37) | ALL PASS (46) | ALL PASS (50) |
| `test_descend_line_names_view_and_copy_2234` | ALL PASS (26) | ALL PASS (28) | ALL PASS (29) |
| `test_replayed_form_line_keeps_cell_2168` | ALL PASS (20) | ALL PASS (31) | ALL PASS (33) |

Also on the last build (`make13.txt`), all pass: `test_startup_quiz` (683 `--nogui`, 768
display; the tip `replay-form-line-finds-device-by-name` reworded, its proof quotes the new
call), `test_issue_stamp` (102), `test_registered_banner_1626`, `test_home_isolation`,
`test_selflog_grep_guard` (`--nogui`, `--logdir`), `test_limits_line_in_form_2167`,
`test_form_stays_other_tab_2165`, `test_selflog_output` (display, `--logdir`),
`test_device_limits`, `test_count_correction_said_2154`, `test_unworked_text_said_1972`
(`--nogui`, `--logdir`). `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`. No red
row. Two builds of the final code (`make12.txt`, `make13.txt`) and one of the pass's code
(`make_p1.txt`), serial, rc 0, no new warning.

Papers: issue 2228 (the rule, the sentences as rows hold them, Limits), issue 2168 (one
sentence), the tip of the day. No suite of another item was turned.

Runs: every start behind the guard at `nice -n 15 ionice -c 3` under a `timeout`, one
process tree at a time; no `kill`; no start of mine wrote in `/tmp/Xschem.log*` (suites
through `run_suites.sh`, whose arms carry `--nolog` or a private `--logdir`; children
`--nolog`). No xschem was started in the user's form in this part.

## Repair pass, third part

The driver's ruling (e) (`/home/analog/gbs15/R13/rulings13_RC_add2.md`): the second part's
own limit (row B7: two form lines on one device, the log given again, stopped at the first)
must not stand; it is the ordinary case of the property form and passed before the batch.
Started 02:44:56 on 2026-12-12 (MST, by `date`), limit 03:09:56. Product code only in the
branch `apply_properties` of `scheduler()` and in `apply_line_proof()` (`src/scheduler.c`).
Nothing is committed. WHERE THIS SECTION AND THE TWO BEFORE IT DIFFER, THIS SECTION STANDS.

- **(e) BUILT: under the line's number the text is not asked.** The device under the
  line's number is the line's device when it has the name of the line's old text (or the
  name of its NEW text while no device of the sheet has the old name: issue 2168's rule
  for a rename met again), is of the cell of `-of` or of the cell the line leaves it with
  (where the line says `-of`), and stands at `-at` (where the line says `-at`). The line is
  then applied to it as the command always applied a line, whatever its text reads now.
  `apply_line_proof()` takes the second cell and asks the text only where a text is given.
- **The text proof stays for the lookup by name** (word for word the old text; the cell of
  `-of`; the place), made as in the second part: scope `current`, both words, exactly one
  device of the name, not where the device under the number has the line's new name.
- **(b)'s code WENT**: the special rule of the second part ("the new text word for word")
  is taken out; its rows B4 and B5 are green under (e) without it.
- **The stop's sentence** names the proof among those asked: under the number
  `the device named R2 under the line's number is of another cell than the form read (...)`
  or `... stands at another place than when the form was applied`; by name
  `the device named R1 was found by its name (number <m>) but has another text than the
  form read` (or another cell, another place).

**Rows** (`test_replayed_form_line_finds_by_name_2228`). Red on the second part's code and
green now (measured: the second part's `scheduler.c` put back from `keep_rp2/` and built,
`make_p2.txt`, logs `p2_*`; then mine restored by `md5sum -c` and built, `make15.txt`):

- B7 (turned): two form lines on one device, the log given twice: door 1 both times, the
  sheet saved after the second time byte for byte the one saved after the first;
- B8 (new, two xschem): a session tunes R2 twice by the form and saves; a fresh xschem on
  the saved sheet is given the session's log: both lines applied again, door 1, the sheet
  as the session left it;
- B9 (new): the device under the number has the line's name, cell and place and its value
  was changed by hand since (4k; the form had read 1k and written 5k): the line is
  applied; THE SHEET THEN READS 5k (the line's value over the hand's);
- the sentences, turned for their wording (on a display): N6b, B1b, M2b, and B2b (new).

Green there and now: B4 and B5 (now by (e) alone; B4 no longer asks that nothing was
modified the second time: the line writes what it wrote, the saved sheet is the same byte
for byte). **The stops that stay, each a row:** B1 (a capacitor named R2 under the fitting
number: another cell; the reader's `b2`), B2 and T2 (a device of that name under the number
at another place; T2 is the reader's road 1 `replayA`), T3 (`replayB`), B6 (the new text at
another place; of another cell), N13 and N13b (a line with `-of` or `-at` alone is never
looked up by name), N4 to N7, S1 to S5, M2, M4, F3.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_replayed_form_line_finds_by_name_2228` | ALL PASS (39) | ALL PASS (49) | ALL PASS (53) |
| `test_descend_line_names_view_and_copy_2234` | ALL PASS (26) | ALL PASS (28) | ALL PASS (29) |
| `test_replayed_form_line_keeps_cell_2168` | ALL PASS (20) | ALL PASS (31) | ALL PASS (33) |

Papers: issue 2228 (its head, the sentences as the rows hold them, its Limits, Open 2),
issue 2168 (one sentence), the tip `replay-form-line-finds-device-by-name` (its why and its
proofs, which quote the two calls of `apply_line_proof()`). No suite of another item was
turned.

What the driver should know: with the text not asked under the number, a line whose number
fits writes its changed fields over a value changed by hand since the session (row B9), as
the command did before the batch. A device MOVED since the session stops the line also
where its number fits (the place is asked there): issue 2228's Limits say it.

Also on the last build (`make15.txt`), all pass: `test_startup_quiz` (683 `--nogui`, 768
display; its first run of the part was red at row A9, my explanation was 431 characters for
420, shortened to 398), `test_issue_stamp` (102), `test_registered_banner_1626`,
`test_home_isolation`, `test_selflog_grep_guard` (`--nogui`, `--logdir`),
`test_limits_line_in_form_2167`, `test_device_limits`, `test_count_correction_said_2154`,
`test_unworked_text_said_1972` (`--nogui`, `--logdir`), `test_form_stays_other_tab_2165`,
`test_selflog_output` (`--logdir`). `tclsh tests/headless/issue_stamp.tcl`:
`ok (0 problems)`. No red row. Builds: two of the final code (`make14.txt`, `make15.txt`)
and one of the second part's code (`make_p2.txt`), serial, rc 0, no new warning.

Runs: every start behind the guard at `nice -n 15 ionice -c 3` under a `timeout`, one
process tree at a time; no `kill`. One batch of sixteen suites ran past the shell's
foreground time and was moved to the background by the harness; I started nothing beside
it (the receipt was written meanwhile) and read its verdicts after it ended. No start of
mine wrote in `/tmp/Xschem.log*` (suites through `run_suites.sh`, whose arms carry `--nolog`
or a private `--logdir`; children `--nolog`); no xschem in the user's form in this part.

Last figures (02:53 on 12 December): `find /home/analog/g13rc -name '*~.sch' -not -path
'*/.scratch/*' | wc -l`: 0; `git -C /home/analog/g13rc status --porcelain | wc -l`: 19; no
process of mine left; `/home/analog/gbs15/R13/HOLD` never appeared.

## Last pass

The driver's last rulings (`/home/analog/gbs15/R13/rulings13_RC_last.md`, (f) to (l)) on the
closing reader's report (`/home/analog/gbs15/driver/verify13_RCc.md`). Started 04:19:22 on
12 December (MST, by `date`), limit 04:59:22. Build: `make18.txt` (rc 0, no warning), the
`src/scheduler.c` kept in `/home/analog/gbs15/R13/RC/keep_rp4/` with its `md5.txt`.
Nothing is committed.

### What changed, by full name

- `apply_line_proof()` (`src/scheduler.c`): it loses the argument `alt` again; the place is
  compared as numbers.
- The branch `apply_properties` of `scheduler()` (`src/scheduler.c`): the words' loop, the
  proofs under the number, the line without a name, the stop's sentences.
- No other product file. Beside it: the rows of
  `tests/headless/test_replayed_form_line_finds_by_name_2228.tcl`, the why and two proofs
  of the tip `replay-form-line-finds-device-by-name` (`src/startup_quiz_bank.tcl`), issue
  2228, this receipt.

### The rulings, one by one

- **(f) BUILT.** Under the line's number the cell is not asked: the device there is the
  line's when it has the name (the old text's, or the new text's while no device has the
  old name) and stands at `-at`. By name nothing changed. Row B1 TURNED as ruled (the
  capacitor that bears the name, under the fitting number at the line's place, takes the
  value and keeps `devices/capa`); row B1b, the sentence of that stop, is gone. **Row B6's
  second half TURNED WITH IT, and the ruling listed B6 among the rows that stay**: a
  capacitor with the line's name and the line's NEW text at the line's place under the
  number was a stop; under (f) it is the line's device (door 1, it keeps its cell), the
  same case as B1. Its first half (another place: a stop) stays. The driver reads this.
  New row B10 (the reader's road S3): three form lines, the second gives the device
  another cell, the log given again on the session's end: door 1 both times, the sheet
  saved after the second time byte for byte the first.
- **(g) BUILT.** A line whose old text holds no name: the device under the number is asked
  the cell (`-of`, or the line's `<cell>`) and the place, never looked up by name. Row G1
  (the reader's NN1: the capacitor under the fitting number is not written, door 0; the
  nameless resistor under its own number takes the value) and row G1b (the sentence).
- **(h) BUILT.** `-of` with no word behind it, `-at` with fewer than two: the line raises
  one sentence and changes nothing, typed or replayed. Row H1 (three cuts, each given to
  the door and typed).
- **(i) BUILT.** The place as numbers, with an allowance of 1e-9 of the larger of 1 and
  their sizes. Row M5 (0.2999999999999999 on the sheet and 0.3 in the line: applied; 0.4
  in the line: stopped); rows M2, M4, B2, T2 hold that another place still stops.
- **(j) BUILT.** The stop's sentence is `xschem apply_properties: `, what was found and the
  first proof that failed, then `; the line changed nothing and the replay stopped: start
  from the sheet the session began with, or make this edit by hand`. Row J1: every
  sentence of this stop that the door said in the suite's rows (more than ten of them) has
  at most 300 characters without the door's beginning. The rows that held the old words
  turned: N4b, N5b, N6b, N7b, N13b, B2b, M2b, S1b. Issue 2168's three sentences (for a
  line with neither word) are as they were; one of them measured 303 characters (card O5).
- **(k) DONE.** Issue 2228 (the rule, the sentences as the rows hold them, Limits, Open 2);
  `## Cards` and `## Decisions that are the user's` above are rewritten, the rulings as
  `delegated` cards D1 to D7; the Join's quiz point quotes the calls as they are; the
  third point of "What is NOT done" is gone; the steps name File > `Open` and the Tip of
  the day. The sentence about 17 wires: see the rehearsal below. Group M: row M3 no longer
  needs `xschem instance_origin` to go on (a `catch`), and the suite started with the
  binary of the code before the batch reaches its end
  (`g12t_lp_nogui_test_replayed_form_line_finds_by_name_2228.txt`: 16 red and 27 green
  there; M1, M3, M5 red, M2 and M4 green).
- **(l)** `test_apply_properties_readonly` and `test_readonly_guard` were not run.

### Rows red on the third part's code and green now

Control: `keep_rp3/scheduler.c` (the code as handed back at the third part) put back and
built (`make17_ctl.txt`), this pass's suite on `--logdir`
(`ctl_logdir_test_replayed_form_line_finds_by_name_2228.txt`): 16 red, 42 green. Then
`keep_rp4/scheduler.c` back (`md5sum -c`: OK) and built again (`make18.txt`).

- new rows, red there: B10, G1, G1b, H1, M5, J1;
- turned by ruling (f), red there: B1, B6;
- turned for the sentence (j), red there: N4b, N5b, N6b, N7b, N13b, B2b, M2b, S1b.

### What I ran on the last build (one suite at a time; `/home/analog/gbs15/R13/RC/lp/verdicts_*.txt`)

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_replayed_form_line_finds_by_name_2228` | 43 | 54 | 58 |
| `test_descend_line_names_view_and_copy_2234` | 26 | 28 | 29 |
| `test_replayed_form_line_keeps_cell_2168` | 20 | 31 | 33 |
| `test_own_schematic_taken_is_logged_2119` | 7 | 7 | 13 |
| `test_selflog_grep_guard` | 392 | 392 | 396 |
| `test_startup_quiz` | 683 | 768 | 768 |

Every cell is the count of checks of a green run; no row is red. `test_snprintf_fmt_1608`
(48) and `test_issue_stamp` (102) are green on `--nogui`; `tclsh
tests/headless/issue_stamp.tcl` says `ISSUE-STAMP: ok (0 problems)`. No full regression.

### Findings and gaps of the pass

- Card O5 (older, issue 2168's): one of its three sentences is 303 characters long.
- No row holds the words of the twin sentence `... has no name and stands at another
  place than the line's`, nor the cut of a very long name or cell in a sentence (issue
  2228 says so at both places).
- Row J1 and the sentences' rows run on a display only (`skip:` lines on `--nogui`).
- The tip's why was reworded for (f) (408 characters); no tip was added.

### The rehearsal in the user's start, on the last build (04:30 to 04:31)

`/home/analog/gbs15/R13/RC/uf/start.sh` twice (record on `tb_bandgap`, replay in a second
start on `tb_bandgap_opamp`; `--logdir` under my folder; off screen at 1920x1080; the
earlier runs' papers kept as `uf/logs/lp/rec_0232.txt`, `rep_0232.txt`). The session's log
holds
`xschem apply_properties current 5 {name=V1 value="0.2"} {name=V1 value=0} 1 devices/vsource -of devices/vsource -at 240 -290`
and `xschem descend -inst {x1[1:0]} 1 -copy 2 -view <the view's file> -mode edit`. The
replay: `replay_action_log_run answered: 1`, the Command window says `# replayed action
log {...}`, no box and no form; `V1`, number 63 there for the session's 5, reads `0.2`
and is `devices/vsource`. The bench's file and the cell's default schematic are the
session's byte for byte; the second view's file differs in 17 wires' `lab=` notes and in
nothing else (the session's read `lab=VSS` and the like, the replay's `lab=#net1` and
the like, the new wire `{}`), as at 01:58 and 02:32. So the sentence about 17 wires
STAYS in the steps: the ruling let it go only if my run gave three files byte for byte.
It was the run half of the door, not the chooser, not at 1366x768, not on the user's
screen.

### About my own runs in the pass

Every start went through `ok_to_run.sh` and `nice -n 15 ionice -c 3` under a `timeout`,
one process tree at a time, on a private off-screen display or none; two batches ran in
the background of the harness (the display and `--logdir` arms; the rehearsal) and nothing
was started beside either. No `kill`. No start wrote `/tmp/Xschem.log*` (suites through
`run_suites.sh`, the rehearsal with `--logdir` under my folder). `/home/analog/g12t`: only
its binary was started (once, through my copy's launcher). The reader's folders were read,
never written. `HOLD` never appeared.


### What the driver must decide (the last pass)

- Row B6's second half turned with (f) though the ruling listed B6 among the rows that
  stay (a capacitor of the line's name and NEW text at the line's place under the number
  is now the line's device, the same case as B1): confirm, or say what should tell the
  two cases apart.
- Card O5: issue 2168's sentence of 303 characters (another item's words): `shorten` or
  `leave`.
- The sentence about 17 wires stays in the steps: my rehearsal on the last build again
  gave two of the three files byte for byte and the second view's file different in its
  wires' `lab=` notes only; the reader's gave three. Which run the page quotes is the
  driver's.

### Last figures (read at 04:32 on 12 December, after the last run)

- Autosave files (`*~.sch`) in the copy: 0.
- `git status --porcelain` in `/home/analog/g13rc`: 19 lines (14 changed, 5 new; the same
  files as at the third part).
- After the papers' last edit: `tclsh tests/headless/issue_stamp.tcl` says `ISSUE-STAMP: ok
  (0 problems)`; `test_issue_stamp` (102) and `test_startup_quiz` (683) green on `--nogui`.
- No process of mine is left; `HOLD` is absent; the rehearsal's scratch home is removed.
- After the suite's header was brought in line (comments only, 04:34): the suite again on
  the three arms, 43 / 54 / 58 green; `test_selflog_grep_guard` (392) and
  `test_registered_banner_1626` (10) green on `--nogui`; autosave files 0; 19 lines.

## The driver's own check (after the last pass)

Run by the driver in this copy on 12 December 2026 between 04:38 and 04:53, one process
tree, on a private display, after reading the last pass's diff (row B6's second half
turned with ruling (f): read, and it is the same case as row B1):

- `make -C src`: rc 0, no warning.
- The item's six suites on the three arms (`--nogui`, the display, `--logdir`): 18 runs,
  every one `PASS`.
- 52 suites of the forms', the doors' and the session log's family on the display and on
  `--logdir`: 104 runs, 102 `PASS`. The two others are `test_descend_doors_1228` on both
  arms (`1 FAILED (0 passed)`): a fence for a run with no display, red with a display on
  the code before the batch too (`/home/analog/g12t`).
- Five fences on `--nogui`: four `PASS`; `test_home_isolation` said `1 FAILED (122 passed)`
  in that run and `ALL PASS (123 checks)` run again alone at 04:51. The failing row was
  not kept; one red not seen again, so nothing is changed for it (it runs again in the
  merge copy and in the whole regression).
- `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`. `check_lists.tcl`: ok.
- One autosave file was left in the copy by the family run:
  `xschem_library/examples/Q1~.sch`, written by `tests/headless/test_edit_vi_prop_readonly.tcl`
  on both arms (run alone, seven suites that open that sheet, one at a time). The suite is
  not one this item changes; the file is removed, and the suite's name goes to the item
  that cures the checks' litter.

The outputs are in the round's folder, `own/RC_a.out`, `own/RC_b.out`, `own/RC_c.out` and
`own/RC_home.txt`.
