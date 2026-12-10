# R11-F: `u` and the session log: a thing in hand given up by `u`; the block's undo list across ASE-L's trip; the cell's own schematic taken; the pick of Results > `Select…`

Item F of the eleventh round. Issues **2117, 2118, 2119 and 2120** (all four numbers used).
Built on 10 December 2026 in `/home/analog/g11f` (a linked worktree at `ce551a8a6`), not
committed. Probes, logs and the user-form runs: `/home/analog/gbs15/R11/F/` (`p*.tcl` the
probes, `u18.tcl` and `u18e.tcl` the user's form through `ustart.sh` and `ustart_e.sh`,
`logs/` the records; `run.sh <probe> a|b` runs a probe on
my copy or on the code before the round, `red.sh <suite>` runs a suite of my copy on the code
before the round, `suite.sh` and `chain.sh` the arms).

## Procs and C functions changed or added (full names)

Added:
- `hand_start_note()`, `hand_start_event()`, `hand_start_line()`, `hand_start_in_log()`
  (src/save.c; prototypes in src/xschem.h): is the start of the thing in hand a line of the
  session log (issue 2117). Since repair pass 1 the note is two fields of the window's
  context, `hand_start_fresh` and `hand_start_logged` (`Xschem_ctx`, src/xschem.h, beside
  `gest_undo_kind`); the three statics of the first cut are gone.
- `undo_trip_park()`, `undo_trip_back()`, `undo_trip_drop()` (src/save.c; prototypes in
  src/xschem.h), `undo_trip_gone()` and `undo_trip_written()` (src/save.c, static): the undo
  list of the sheet ASE-L's trip leaves from (issue 2118). Statics `undo_trip`,
  `undo_trip_ctx`, `undo_trip_lev`, `undo_trip_sheet`.
- the subcommand `xschem undo_trip park|back|drop` (`xschem()`, src/scheduler.c, a new arm
  before `undo_type`).
- the form `xschem descend -own` (the `descend` arm of `xschem()`, src/scheduler.c: three
  lines; `fallback` 3).
- `descend_took_own` (src/actions.c, a static int).
- `log_text_is_comment()` (src/util.c, static; the last pass): is a text of the log a
  comment as a whole (issue 2117).
- `ase::ui::rsel_replay` (src/ase_window.tcl): the line of a pick, and the pick made again
  from it (issue 2120).

Changed:
- `undo_gesture_note()` (src/save.c): ONE line, calls `hand_start_note()` for a placement and
  a paste.
- `undo_park_drop_all()` (src/save.c): ONE line at its end, `undo_trip_gone();` (and a forward
  declaration above it).
- `log_action()`, `log_action_noecho()` (src/util.c): after the line is written,
  `hand_start_line();` unless the text is a comment as a whole (repair pass 1: five lines
  each, reading the first character; the last pass: `log_text_is_comment()` in its place).
- `xschem_cmds_l()` (src/scheduler.c), the word `xschem log_action -reset` only: it also calls
  `hand_start_event()` (repair pass 1: one statement).
- `ase::hier_redescend` (src/ase.tcl; repair pass 1): a fifth argument `sheets`; the way down
  is `xschem descend -own` into a level that stood on a file that is there, `-fallback` as
  before otherwise. The statement a quiz proof quotes (`xschem descend -fallback -inst $n
  $form`) is kept letter for letter in its own arm.
- `callback()` (src/callback.c): two lines after `check_placement_preview_invariant()`:
  a key, a click or a pointer move calls `hand_start_event()`.
- `run_core()` (src/scheduler.c), the `undo` arm only: the statement that set
  `undo_only_gave_up` before `undo_gives_up_gesture()` is now an `if`/`else`: with a paste, a
  symbol, a text or a pin in hand it is `!redo && !hand_start_in_log()`, otherwise what it
  was. The statements that quiz proofs quote
  (`if(!redo && undo_gives_up_wire_or_waiting()) return TCL_OK;`,
  `if(undo_gives_up_gesture(redo ? "Redo" : "Undo")) return TCL_OK;`) are left letter for
  letter. `undo_gives_up_gesture()`, `undo_gives_up_wire_or_waiting()` and
  `core_log_action()` are not touched (two comments above `undo_only_gave_up` gained a
  sentence).
- `get_sch_from_sym()` (src/actions.c): a local `own` (`fallback == 3`); one `if` before the
  question (`if(base_ok && own) yes = 1; else if(base_ok && !stay) {`); one line
  `descend_took_own = 1;` where the cell's own schematic is taken.
- `descend_schematic()` (src/actions.c): `descend_took_own = 0;` at its start; the log site
  writes `descend -own` when the flag is up (the literal call
  `log_action_descend("descend", n, descend_logname)` is kept: row S1 of
  `test_selflog_grep_guard` greps for it).
- `ase::with_design_current` (src/ase.tcl; repair pass 1): two lines after `set names
  [ase::hier_instnames]` read the sheet of every level of the path (`sheets`), handed to
  `ase::hier_redescend`.
- `ase::with_design_current` (src/ase.tcl): `xschem undo_trip park` after the selection is
  parked; `xschem undo_trip back` after the edits are read back (`xschem load_backup`), before
  the autosave switch is given back. Nothing else of the proc is touched.
- `ase::ui::rsel_commit` (src/ase_window.tcl): two places write the line through
  `ase::ui::log_action`: the saved failed run with no results file (before its `return 1`),
  and the end of the proc for a pick the engine took. No step, no zoom, no sentence changed.

Suites and papers: four new suites, `tests/run_regression.tcl` (four lines in each list,
before `test_no_untitled_litter`), row `G-paste` of
`tests/headless/test_u_gives_up_a_line_or_a_shape_2045.tcl` turned, four questions in
`src/startup_quiz_bank.tcl`, four issue files.

## What is built

### Issue 2117 (card `copy-on-the-pointer-given-up-by-u-...` -> `log-it-right`)

Today, measured first on the code before the round (`logs/p17_b.txt`, with a display and the
log on): the card holds as written (`paste_keys`: the log gains `xschem wire`, `xschem
select_at`, `xschem copy`, `xschem undo`; given again: 3 wires where the session has 4). The
two cases the card names "by reading" are the same case, measured: a text by its key `t`
(`text_key`) and a symbol by Shift-I (`symbol_key`). Three more doors are the same line and
were measured red before: the right button's menu (`Paste clipboard`, `Insert text`, `Insert
symbol`; `logs/p17b_b.txt`), and a script's own `xschem paste`, `xschem place_text`, `xschem
place_symbol` (no wrapper writes a line for a script). A paste, a text or a symbol asked in the
Command window, and Edit > `Paste`, have their start in the log and replayed right before
(`paste_typed`, `text_typed`, `symbol_typed`, `paste_menu`).

The cure tells the two apart by asking the log's own writers, not by the door: the thing that
comes in hand notes its start (`undo_gesture_note()` already runs there), and a line written
to the log before the next event of the user is that start's line. `u` then writes the comment
when the start is not in the log and `xschem undo` when it is. All the doors above are cured by
that one statement of the `undo` arm; a log written before replays as it did (row O1).

After (`logs/p17_a.txt`, `logs/p17b_a.txt`): every case replays to 4 wires; the typed and the
menu cases keep `xschem undo` and end with nothing in hand.

Measured at the end (`p17t.tcl`; `logs/p17t_b.txt`, `logs/p17t_a.txt`): the toolbar's buttons
`Paste`, `Insert Text` and `Insert Symbol` write no line for their start either: before, the
replay was one wire short; after, the comment is written and the replay keeps the wire (rows
K-paste-tb, K-text-tb, K-symbol-tb). Tools > `Insert text` and Edit > `Paste` write their
line (`xschem place_text`, `xschem paste`) and replay right, before and after.

### Issue 2118 (card `u-takes-nothing-back-after-ase-l-took-the-window-...` -> `fix`)

Today, measured first (`logs/p18_b_nogui.txt`): the card holds (T1: after the trip `u` leaves
the 3 wires; both undo kinds). The cause, found by reading the trip: `ase::with_design_current`
goes up with `go_back` (its load empties the window's list) and comes back with `descend` and
`xschem load_backup`: the sheet is as it was, the list is empty. Nothing of issue 2008's record
is involved (that record keeps the list of the sheet ABOVE across a look down).

The cure: the trip puts the list aside before it moves and asks for it back when it is home;
the engine gives it back only to the window, the level and the cell it was taken from, with the
same undo kind, nothing in hand, and the sheet byte for byte as it was left (the sheet is
written into a temporary file at both moments and the two are compared). After
(`logs/p18_a_nogui.txt`): T1, T2 walk as with no trip (T3); T4 (the flag taken off by a
script: the sheet came back as the file) gives the list up; T5 the bench's own list is as
before; T6 (a copy in hand) and T7 (undo off) as before; T8 (the trip's script draws on the
bench): the block's list comes back and the bench's sheet never enters the block's window.

Nothing is changed for a script's own quiet way up and down: only
`ase::with_design_current` names `xschem undo_trip` (row S4).

### Issue 2119 (card `replay-of-the-session-log-after-yes-...` -> `log`)

Today, measured first (`logs/p19_b.txt`, `logs/p19_b_nogui.txt`): the card holds (after `Yes`
the log holds `xschem descend -inst x9`; given again it ends on `1 gone.sch` with no device).
Without a display, where nobody is asked and `xschem descend -fallback` takes the cell's own
schematic, the log and its replay had the same fault.

The cure: one word in the line (`xschem descend -own -inst x9`), written for a way down that
took the cell's own schematic, with or without a display; the form takes it again with nothing
asked. The file chooser's filter is not touched.

### Issue 2120 (card `replay-of-a-session-with-results-select-...` -> `log-select`)

Today, measured first (`logs/p20_b.raw`, the tenth round's reader's probe run on the code
before this round): the log has no line for the two picks; the replay does not end on the
session's strips (depth `1 2` where the session has `2 1`).

The cure: `ase::ui::rsel_commit` writes `ase::ui::rsel_replay <session> <file> <analysis>
<kind>` for a pick the engine took; the line makes the pick again without the dialog. A result
that is gone, or a session that is not open, says one sentence and the replay goes on; a pick
refused or given up writes nothing. After (`logs/p20_a.raw`): the replay ends on the session's
strips, data in view and undo steps.

## The user's form

`u18.tcl` through `ustart.sh` (the user's start line `./sky130A/run.sh
sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch` from the root of my
copy, a copy of the settings as the eighth round's rehearsal kept them, 1920x1080, openbox,
the session log on; keys and clicks sent to the canvas with the pointer's place; nothing
saved; the two autosave files the run left in MY copy were removed). Record:
`logs/u18a.txt`.

- 2117: a wire by `w`, two clicks, Escape; `x1` clicked; Ctrl-c, Ctrl-v (27 devices, the copy
  in hand); `u` (26 devices, 12 wires). The log gained `xschem wire 1380 -690 1480 -690`,
  `xschem select_at 450 -470`, `xschem copy`, `# undo: what was begun is given up, no edit is
  taken back`. Those lines given again on the bench as it was: 12 wires, as the session had.
- 2118: `x1` selected, the way down (the block opens read-only: 101 devices, 58 wires), Edit >
  `Make Editable`, a wire by the keys (59, the title has its `*`), the trip asked as ASE-L
  asks it (`ase::with_design_current`, 29 ms): the block again, 59 wires, `*`. `u`: 58.
  Shift-u: 59. `u`: 58. Eight more wires, a second trip (31 ms), `u` until nothing changes:
  9 presses, 58 wires.
- The entry itself (Results > `Highlight Non-Converged Nodes`) is driven in the suite through
  its door `ase::ui::conv_highlight_door` with a real session on a test bench and the log's
  two readers answered by stand-ins (rows D1, D2, on a display). At the end it was also
  driven from the user's start line, from ASE-L's own menu, after a real run, with the table
  of nodes written into that run's log by hand, on my copy and on the code before (card F-2
  below has the record: `logs/u18e_a.txt`, `logs/u18e_b.txt`).
- 2119 and 2120 were not driven from the user's start line (2119 needs a block whose attribute
  names a missing file; 2120 a run and the viewer): their rows run the real doors on test
  benches (`e`, the form's `OK`, `xschem descend -fallback`; the real viewer, real keys, the
  dialog's own commit).

## States beside the item that were tried

- 2117: other things selected before the gesture (row K-paste-two); a line written with the
  copy still in hand (Z1); a thing asked in the Command window before a paste by keys (Z2);
  the copy put down and then taken back (O3); a real undo (O2); `xschem undo` typed in the
  Command window with a keyed copy in hand (the comment; `logs/p17b_a.txt`,
  `paste_keys_undo_typed`); the undo switched off (the press is a real undo, as before).
  NOT tried: two tabs (Limits, by reading); a second window.
- 2118: both undo kinds; an edit before on the bench (B1); a step taken back before the trip
  (T4); two trips (B3); the trip's script changing the bench (B2); something in hand (G2); the
  undo off (G3); the sheet come back otherwise (G1); the trip asked on the bench itself (B4);
  a real session and the entry's door (D). NOT tried: a block two levels down; a second tab on
  the same bench during the trip; the window closed during the trip (the engine's check is by
  the window's context, by reading); a campaign under way; a read-only block (it has no list).
- 2119: every door of a hand (`e`, the form, the toolbar's and the menu's command); `No`; no
  display; a block with no attribute; the cell's own schematic gone at the replay; an edit
  below after `Yes` replayed onto the right sheet (L-edit).
- 2120: the last run, a saved result, a file by path that is gone; a session that is not open;
  no viewer open (rows S); the card's whole session (V1, V2).

More, measured after the first cut (`logs/p18c_*_nogui.txt`, `logs/p17b_*.txt`,
`logs/p20c_a.txt`, `logs/p18t_*_nogui.txt`):

- 2118, the block's edit SAVED before the trip (a scratch copy of the test block, put back
  after): before `u` takes nothing back, after it takes the wire back. A move under way at
  the trip: the trip gives the move up (as before, issue 2028); after, the list is kept (row
  G4). A symbol in hand at the trip: the symbol is gone and `u` takes nothing (the same
  before and after; finding F5). The trip's script raises an error: the list is back.
- 2118, the time of one trip with 40 steps in the list: 4.8 ms before, 5.0 ms after (disk
  and memory alike); 41 presses of `u` after it walk the whole list.
- 2120, the dialog Results > `Select…` open when the line is given again: its entry and its
  status line show the pick, the stacking and the keyboard stay; with no dialog none is made.

## What ran, with the verdict lines

Every start went behind the guard, one at a time, niced, each under its own `timeout`;
suites through `tests/headless/run_suites.sh` on a private Xvfb at 1920x1080 (`env -u
DISPLAY AUDIT_DISPLAY=private`). The verdict lines of the last pass are in
`/home/analog/gbs15/R11/F/logs/chain_core.txt`, `chain_fences.txt`, `chain_grepd.txt` and
`chain_grepnl.txt`; one file per suite and arm is `logs/s_<suite>_<n|d|l>.txt`.

Builds (`make -C src`, serial): `make1.log` rc=0 (every object: `xschem.h` moved), `make2.log`
rc=0 (`actions.c`, after the log site's repair). The warning lines are of lines outside my
hunks (`actions.c:652`, `util.c:222`, `save.c:11151`, `token.c`, at this copy's state).

### My four suites, the last pass (after the last change of code and of a row)

| suite | `--nogui` | the display (log off) | `--logdir` (display, log on) |
|---|---|---|---|
| `test_thing_in_hand_given_up_by_u_2117` | PASS, 2 checks | PASS, 2 checks | PASS, 24 checks |
| `test_undo_kept_across_ase_trip_2118` | PASS, 30 checks | PASS, 32 checks | PASS, 32 checks |
| `test_own_schematic_taken_is_logged_2119` | PASS, 7 checks | PASS, 7 checks | PASS, 13 checks |
| `test_results_select_is_logged_2120` | PASS, 7 checks | PASS, 7 checks | PASS, 11 checks |

The skips, read out. Suite 2117 on the two arms without the log verifies only that its
fixture stands (`skip: K C Z O rows -- the session log is off here`): every row of it reads
the log, so its rows run with `--logdir` and on the display lane of the full regression
(which passes `--logdir`). Suite 2118: `skip: F2118-D rows need a display` on `--nogui`.
Suite 2119: `skip: F2119-L rows -- the session log is off here` on the two arms without the
log. Suite 2120: `skip: F2120-V rows need a display` on `--nogui`, `skip: F2120-V rows -- the
session log is off here` on the display arm.

By hand with the log ON and NO display (`green.sh`: `gated_xschem.sh --nogui --pipe -q
--logdir <dir> --script <suite>`; no arm of `run_suites.sh` and no lane of the full
regression is that): suite 2118 ALL PASS (30 checks), suite 2119 ALL PASS (9 checks: here
its two rows `F2119-L-nogui`, `F2119-L-nogui-plain` run, and nowhere else), suite 2120 ALL
PASS (7 checks), suite 2117 ALL PASS (20 checks; its row
C-menu and its three rows of the toolbar are skipped there: they need a display). The first such run of suite 2117
had two groups stop at `can't read "::ciw_out_pending"`: the suite's own stand-in for a line
typed in the Command window (used only without a display) did not set what `ciw_exec` sets;
one line of the helper `typed`, no product code.

### How each row was seen red (the suite of my copy on the binary and the Tcl of the code before the round, `red.sh`, records `logs/red_<suite>[_nogui|_nolog].txt`)

- Suite 2117, a display and the log on (`15 FAILED (9 passed)`). Red: K-paste, K-paste-two,
  K-paste-cmd, K-text, K-text-cmd, K-symbol, K-symbol-cmd, K-paste-ctx, K-text-ctx,
  K-symbol-ctx, K-paste-tb, K-text-tb, K-symbol-tb, Z1, Z2. Green there too, as they must be (they pin what does not change): the
  four C rows (a start that is a line of the log) and O1, O2, O3 (a log written before, a real
  undo, a copy put down and taken back).
- Suite 2118, a display, the log off (`17 FAILED (13 passed)`). Red, for each undo kind: T2,
  T3, T4, G4, B1, B2, B3; and S1, the rest of group S (`xschem undo_trip: invalid command`),
  D2. Green there too: T1 (the walk with no trip, the comparand), G1, G2, G3 (what is given
  up, the same before), B4 (the trip asked on the bench), D1 (the entry's door makes its
  trip). Without a display: `16 FAILED (12 passed)`, the same rows less D.
- Suite 2119, a display and the log on (`7 FAILED (6 passed)`). Red: O1, O2, O4, L-cmd, L-key,
  L-form, L-edit. Green there too: O3, O5, L-no, L-plain. Without a display, the log on
  (`4 FAILED (5 passed)`): red O1, O2, O4, L-nogui; green O3, O5, L-nogui-plain.
- Suite 2120, a display and the log on (`7 FAILED (4 passed)`). Red: S1, S4, S5, S6, V1, V2,
  V4. Green there too: S2, S3 (a pick refused or given up writes nothing), V3, E. Without a
  display (`4 FAILED (3 passed)`): red S1, S4, S5, S6.

The red runs were made again after the last row was added (suite 2117's three rows of the
right button's menu and three of the toolbar, suite 2118's G4 and T4, suite 2120's sentence).

### The family, the last pass (`logs/chain_core.txt`)

All thirteen PASS on `--logdir` (2045: 185 checks, 2047: 58, 2048: 44, 2049: 38, 2038: 14,
2085: 33, 2008: 144, 2005: 100, 1973: 29, `test_replay_door_1619`: 65,
`test_action_log_dispatch`: PASS, `test_ciw_actionlog_output`: 25,
`test_descend_log_absorb`: 23). On the display arm the same counts, with 2045 passing with
its `skip: J rows` (the log is off) and `test_action_log_dispatch` NORESULT. On `--nogui`
they pass with their own skips (2045 J rows; 2048 P1; 2038 Y, P, R, T rows; 2085 V rows; 2008
T rows; 2005 R2b; 1973 D2), `test_replay_door_1619` 63 checks, and
`test_action_log_dispatch` NORESULT. That NORESULT is not a red of mine: the suite is in no
list of `tests/run_regression.tcl`, it prints no banner without the log, and on the code
before the round it does the same (`logs/red_test_action_log_dispatch_nolog.txt`: `couldn't
open ""`).

### The fences, the last pass, three arms (`logs/chain_fences.txt`)

All ten pass on the three arms (30 of 30), after the last change of code, of the bank, of the
lists and of the issue files:

| fence | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_startup_quiz` | 578 | 663 | 663 |
| `test_ase_saved_results_1705` | 79 | 92 | 92 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_ase_simchoice_1395` | 31 | 31 | 31 |
| `test_fluid_capture_1817` | PASS (it prints no count) | PASS | PASS |
| `test_wave_grid` | 520 | 774 | 774 |
| `test_vhdl_component_index_1611` | 18 | 18 | 18 |
| `test_no_untitled_litter` | 21 | 21 | 21 |

`test_no_untitled_litter` passes with its own `skip: G1` (it was not started by the full
regression). After the last change of a suite's text (a skip sentence of suite 2119, a helper of suite
2117) the fences that read text ran once more: `test_issue_stamp` (102),
`test_home_isolation` (123), `test_registered_banner_1626` (10) and `test_no_untitled_litter`
on `--nogui`; `test_home_isolation` and `test_registered_banner_1626` on the display; with
them suite 2117 (2 / 2 / 24 checks, after its three rows of the toolbar were added) and
suite 2119 (7 / 7 / 13) on the three arms; all pass (`logs/post.txt`, `logs/last.txt`,
`logs/last4.txt`). After the bank's last change: `info complete` of
`src/startup_quiz_bank.tcl` is 1; `check_lists.tcl`: `terminators: 2`, `hcases: 395
entries`, `dcases: 351 entries`, both ending at `headless/test_no_untitled_litter`, no entry
twice, `quiz: complete=1 questions=381`, no id twice; `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

### Three shell suites of the log, by hand (they are in no list)

- `tests/headless/test_action_log.sh`: `RESULT: ALL PASS`.
- `tests/headless/test_action_replay.sh`: `RESULT: 1 FAILED` (`FAIL: log missing placed
  instance`), on my copy and on the code before the round alike (`logs/tar_a.txt`,
  `logs/tar_b.txt`, `tar_probe.sh`). The check greps for `xschem instance {lab_pin.sym} `;
  the log's line is `xschem instance lab_pin.sym 210 -570 0 0 {name=p4 ...}`, the name with
  no braces. Its other checks pass; the replay's sheet is byte for byte the session's.
  Finding F7.
- `tests/headless/test_file_menu_log.sh` (not executable in the tree; run as `sh ...`):
  `RESULT: 1 FAILED` (`FAIL: -gui load logs resolved file once`, `FAIL: process-1: 1 failed
  / 3 ok (want 9)`), on my copy and on the code before alike (`logs/sh_test_file_menu_log.txt`,
  `logs/fml_b.txt`, `fml_probe.sh`). Finding F7.

### Time and memory (COMMON.md, point 72)

- Issue 2118, a trip on a real block: about 10 ms more (+22 %), the second reading's figure
  (`/home/analog/gbs15/R11/Fv/p6.tcl`: 117 devices, 91 wires, three runs of 10 trips: 45.2,
  44.5, 45.5 ms before and 56.8, 53.8, 56.0 ms after on disk; 42.9, 42.9, 44.8 and 54.9,
  53.0, 53.4 in memory). My own figures are of the test block of three devices with 40
  steps in the list (`p18t.tcl`, 20 trips each): 4.77 ms (disk) and 4.81 ms (memory) before,
  4.95 ms and 5.02 ms after. On the user's
  block (101 devices, 58 wires, a file of 11 kB), the entry from the pick in ASE-L's menu to
  its return: 55 ms and 75 ms on the code before (two runs), 52 ms after (one run): no
  difference beyond the spread of the two runs before. Memory: one temporary file holding
  the sheet's text as a save writes it, from the trip's start to its end, and a second one
  while the two are compared; nothing after the trip.
- Issue 2117: one assignment per key, click or pointer move; one test per line written to
  the log. Issues 2119 and 2120: one line of the log per way down and per pick. Not timed.

### The suites a grep found (COMMON.md, point 68), beside the family

The grep was over `tests/headless/*.tcl` for the procs, functions and commands this build
changes (the pick's procs, the trip's procs, the way down and its log line, what `u` gives
up, the log's writers); the lists are `G_RSEL`, `G_TRIP`, `G_DESC`,
`G_UNDO` in `/home/analog/gbs15/R11/F/chain.sh` (42 suites).

After the last change of code, on the three arms (`logs/chain_grepnl.txt` for `--nogui` and
`--logdir`, `logs/chain_grepd.txt` for the display): 39 of 42 pass on `--nogui`, 38 of 42 on
the display, 39 of 42 on `--logdir`. What does not pass, none of it from this build:

- `test_context_menu_log`, `test_ciw`, `test_ciw_autocomplete`: NORESULT where the log is off
  (`--nogui`, the display). They are in no list of `tests/run_regression.tcl`, are run by
  hand with the log, and print no banner without it. With `--logdir` the first two PASS;
  `test_ciw_autocomplete` prints `PASS: ciw autocomplete (0 failure(s))` and no `RESULT:`
  line, so it is NORESULT on every arm, on the code before the round too
  (`logs/red_test_ciw_autocomplete.txt`); on a display with the log off it stops at `FATAL:
  CIW entry .ciw.c.e does not exist`, on my copy and on the code before alike
  (`logs/direct_test_ciw_autocomplete_a.txt`, `_b.txt`).
- `test_descend_doors_1228`: `1 FAILED (0 passed)` on the two arms with a display. The suite
  is in `hcases` only and refuses itself on a display (its own header says so); on `--nogui`
  it passes.
- `test_ase_core`: on `--logdir` rows NT17 and NT18 fail (`2 FAILED (694 passed)`), on my copy
  and on the code before the round alike (`logs/red_test_ase_core.txt`); it passes on
  `--nogui` and on the display (696 checks). In `hcases` only. Finding F6.

A first run of these lists on `--nogui` and `--logdir` (`logs/chain_grepnl_pass1.txt`) is how
my own red was found: row S1 of `test_selflog_grep_guard` (the literal
`log_action_descend("descend"` had gone from `descend_schematic()`); repaired, rebuilt, and
the row passes in the run above (391 checks on `--nogui`).

## Repair pass 1 (rulings `/home/analog/gbs15/R11/rulings11_F1.md`; the second reading `/home/analog/gbs15/driver/verify11_F.md`)

Begun 06:44:13 on 10 December 2026, limit 60 minutes; nothing committed. The sections above
were brought to the state after the pass where it changed them (the proc list, the cards,
the cost, the join); the suites' counts further up are the first hand-back's and are given
again here as they are after the pass.

### R1 (the reader's F1): the start's note is the window's. BUILT

`hand_start_ctx`, `hand_start_fresh`, `hand_start_logged` were one record for the program.
The two flags are now fields of the window's context (`Xschem_ctx`, beside `gest_undo_kind`;
zero in a new window: the context is allocated cleared); `hand_start_note()`,
`hand_start_event()`, `hand_start_line()`, `hand_start_in_log()` read and write the window
in front. Rows, suite 2117, group T (a display and the log):

- `F2117-TT1`, the reader's road: `xschem paste` typed in the Command window (the copy in
  hand in tab 1), a second tab, there the key `t` and Escape, back in tab 1, `u`. Before the
  pass RED: `{1 1 1 0 1 {1 0}}` (the comment was written; the log given again ended with the
  copy in hand and one device more than the session). After: `{1 1 1 1 0 {0 1}}` (`xschem
  undo`; nothing in hand at the replay's end, the session's count of devices).
- `F2117-TT2`, the mirror: a text asked in the Command window in tab 2 (in hand there), then
  Ctrl-c, Ctrl-v in tab 1 (a copy in hand there); `u` in tab 2, then `u` in tab 1. Before the
  pass RED: tab 2's press was the comment. After: `xschem undo` for tab 2, the comment for
  tab 1. The mirror in the ruling's literal order (the keyed paste first, the typed thing
  second, `u` in the first tab) is right before the pass too: the answer "not in the log" is
  the true one for a keyed paste. The row therefore takes the order that the one record got
  wrong, with the same two things in the same two tabs.

Rows K, C, Z, O stay green (29 checks with `--logdir`).

### R2 (the reader's F2): BOTH cuts built

- A line that starts with `#` is never the start's line: `log_action()` and
  `log_action_noecho()` (src/util.c) look at the line's first character (the format's, or
  the first argument's where the format is `%s`: the road of `xschem log_action <text>`).
  (The closing reading found that cut too coarse for a text whose first line is a comment
  and whose second is live; the last pass replaced it: see `### Last pass`, L1.)
  Row `F2117-Z3` (Ctrl-v, the pointer not moved, a `#=` report written, `u`): RED before
  (`{1 1 0 1 0 0}`: `xschem undo`, the replay one edit short), green after.
- A typed line of the Command window and a menu's pick begun after the thing came in hand
  close the wait: ONE statement, in the word `xschem log_action -reset` (`xschem_cmds_l()`,
  src/scheduler.c), which `ciw_exec`, `menu_invoke_logged` and `menu_action_logged` already
  call first, before their command runs. Within the stop rule: no change in those three
  procs, no line of the log moved. Rows `F2117-Z4` (`xschem zoom_full` typed) and `F2117-Z5`
  (View > `Zoom Full` picked), both with the pointer not moved after Ctrl-v: RED before,
  green after. The four typed and menu rows (C-paste, C-text, C-symbol, C-menu) are
  unchanged and green: their note comes during the command, after `-reset`.
- Not run: the keyboard's own road to the Command window (Ctrl-v, Alt+F5, the line, back to
  the sheet, `u`). The rows put the line into the Command window's entry and call its own
  `ciw_exec`, with no key on the sheet between Ctrl-v and the line (the reader's row `n3`).

### R3 (the reader's F3): the trip's way home takes the cell's own schematic again. BUILT, within the stop rule

Size: 9 lines of code in `src/ase.tcl` and no new record in the engine. The trip reads,
before it goes up, the sheet each level of its path stands on (`xschem get schname <level>`:
the engine keeps it), and `ase::hier_redescend` goes down with `xschem descend -own` into a
level that stood on a file that is there, with `-fallback` as before into a level that
stood on none. `-own` acts only where the attribute's file is missing and the cell's own
schematic is there (`get_sch_from_sym()`), so a level entered plainly goes down as before.
**That cut was wider than the ruling's words and the last pass narrowed it** (see `### Last
pass`, L2): `-own` is now taken only for the level `Yes` opened; a level on such a block
that was entered through a view of the form or through the symbol is asked in the trip.

COMMON.md, point 76, before building: `/usr/bin/grep -rln` over `doc/claude/issues` for
`hier_redescend`, "own schematic instead", "asks again" and the kept-by-name phrases, and
`bash tests/headless/owed.sh show` (read only; `logs/owed_show2.txt`). Nearest: issue 2009,
Open 1 (`rule` 2009: whether the question exists at all on the user's own way down), issue
1957 (`rule`: the way home's sentences), issue 2038 (`rule`: the short form's words). None
keeps this question: whichever way 2009 is ruled, the trip has to come home to the sheet the
designer stood on.

Rows, suite 2118 (per undo kind): `F2118-O1` (the block entered with `Yes`, a wire, the
trip with every further question answered `No`): on a display RED before the pass (asked
once; `ase: could not put you back where you were: descend into 'x9' failed (view-missing).
You are now in tb.sch at hierarchy level 0.`), green after (nothing asked, the window in the
block as it was left, `u` and `U` walk the wire). Without a display it is green before and
after: nobody is asked there. `F2118-O2` (a block entered plainly: nothing asked, `u` takes
the wire back): green before and after.

One quiz proof (`ase-way-home-asked`) quotes `xschem descend -fallback -inst $n $form` in
`ase::hier_redescend`: the statement is kept letter for letter in its own arm
(`test_startup_quiz` green on the three arms).

### R4 (cards)

Cards F-2 and F-3 say Ctrl-x and name the form that `e` opens; F-6 is split into F-6a and
F-6b, each with what the user sees; F-5 is a confirm card. Run as typed from the start at
1366x768 after the pass: card F-2 (`u18e.tcl`, `logs/u18e_1366.txt`:
Ctrl-x, the entry from ASE-L's menu, `u` 58, Shift-u 59, `u` 58; two more wires, the entry
again, `u` 59, 58, 58: as before the pass) and card F-3 (`u19.tcl`, `logs/u19_a.txt` and
`logs/u19_b.txt` for the code before the round: the record is at the card). Cards F-1 and
F-4 were not run again (F-1's record is the first pass's at 1920x1080; F-4 was not run from
the user's start line).

### R5 (rows)

Two rows more per undo kind in suite 2118, each a few lines on the suite's own fixture:
`F2118-L1` (a block two levels down: a second block `blk2` is written beside the fixture
and `blk` holds it for the length of the group) and `F2118-E1` (an error raised in the
trip's script). Both green before and after the pass (the behaviour was there).

The lane that gates the rows that need the session log: the full regression's display lane
runs with the log on (`--logdir`, the `dcases` loop of `tests/run_regression.tcl`), so suite
2117's K, C, Z, O, T rows, suite 2119's L rows of a display and suite 2120's V rows gate
there. No lane and no arm of `run_suites.sh` runs a suite with the log on and no display:
`F2119-L-nogui`, `F2119-L-nogui-plain` and suite 2117's rows without a display stay by hand
(`green.sh`). After the pass by hand: suite 2117 ALL PASS (22
checks; four `skip:` lines: its rows of a menu, of the toolbar and of two tabs need a
display), suite 2118 ALL PASS (38 checks). Suite 2119's two rows were run by hand in the
first pass (9 checks); the pass changed nothing on their road.

### R6 (papers)

`## Join` has items E, B and A (its own section below, with what `git apply --check` says on
the trunk). The trip's cost is the reader's figure for a real block. Issue file 2117 has
"The repair pass" and Limits that hold after it; issue file 2118 has the way home, the cost
and the rows; the comment over the note in `src/save.c` says what holds now.

### What ran after the pass (`--nogui` / the display / `--logdir`; `logs/r1_core.txt`, `r1_family.txt`, `r1_fences.txt`, `r1_trip.txt`, `r1_rest.txt`)

Build: `make -C src` serial, rc=0 (`make3.log`: every object, `xschem.h` moved; the six
warning lines are the ones of before, outside my hunks).

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_thing_in_hand_given_up_by_u_2117` | 2 | 2 | 29 |
| `test_undo_kept_across_ase_trip_2118` | 38 | 40 | 40 |
| `test_own_schematic_taken_is_logged_2119` | 7 | 7 | 13 |
| `test_results_select_is_logged_2120` | 7 | 7 | 11 |
| `test_u_gives_up_a_line_or_a_shape_2045` | 166 | 166 | 185 |
| `test_ase_core` | 696 | 696 | `2 FAILED (694 passed)` |
| `test_undo_kept_across_a_look_2008` | 137 | 144 | 144 |
| `test_pin_names_stay_on_a_symbol_sheet_2046` | 135 | 147 | 147 |
| `test_undo_kept_when_block_is_as_it_was_2047` | 58 | 58 | 58 |
| `test_u_says_why_after_a_way_up_2048` | 42 | 44 | 44 |

All PASS but `test_ase_core` with `--logdir`: its rows NT17 and NT18, red there on the code
before the round and on the build before this pass alike (finding F6; the suite is in
`hcases` only, where the log is off). The skips are the ones read out above (suite 2117's
rows need the log; suite 2118's D rows a display; and so on).

The rest of the family: all PASS on the three arms, `test_action_log_dispatch` NORESULT
without the log, as before. The ten fences: all PASS on the three arms after the pass (30
of 30; counts as in the table of the first pass, `test_startup_quiz` 578 / 663 / 663).

The suites on the roads the pass touched, after it (`logs/r1_c.txt`): the nine suites of the
trip (`test_ase_netlist_in_block_unsaved_1935`, `..._refused_in_edited_block_1937`,
`test_ase_op_cards_on_edited_bench_1938`, `test_ase_way_home_is_asked_1957`,
`test_level_file_of_another_session_1999`, `test_netlist_keeps_selection_1923`,
`test_netlist_or_save_gives_up_a_move_2028`, `test_tab_way_up_shows_own_bench_2040`,
`test_walks_leave_window_1916`) PASS on the three arms; the ten of the way down PASS but
`test_descend_doors_1228` on the two arms with a display (it refuses itself there, by its
own header) and `test_context_menu_log` NORESULT without the log (a by-hand suite), both as
before the pass; ten suites of the undo and the log with `--logdir`
(`test_click_leaves_nothing_1976`, `test_given_up_leaves_no_step_1977`,
`test_u_steps_a_wire_run_2007`, `test_drag_abort_backup_1716`, `test_text_placed_alone_2006`,
`test_actionlog_suppress_gate`, `test_ciw`, `test_noncairo_verbs_ungated`,
`test_pin_at_1724`, `test_raw_schname_0514`) PASS; `test_descend_refused_without_autosave_1951`
(its row N4 drives the way home's form) PASS on the three arms.

### Red on the build of before this pass (the new rows first, then the code; `logs/r1_before_2117_l.txt`, `r1_before_2118_l.txt`, `r1_before_2118_n.txt`)

Suite 2117 with `--logdir`: `5 FAILED (24 passed)`: Z3, Z4, Z5, TT1, TT2. Suite 2118 with
`--logdir` (a display): `2 FAILED (38 passed)`: O1-disk, O1-memory; without a display `ALL
PASS (38 checks)`.

### Not run in the pass

- The full regression (the driver's). Nothing was built or run on the trunk.
- The eleven suites of the pick (the `G_RSEL` list) and the undo-and-log list without the
  log were not run again after the pass (it changed nothing on their roads); the three shell
  suites of the log were not run again.
- The keyboard's own road to the Command window (Alt+F5) for row Z4's case; a second WINDOW
  (not a tab) for R1; a block entered through the question two levels down for R3.
- Cards F-1 and F-4 as typed at 1366x768.
- The residual road of issue 2117's Limits (the Waveforms window's census calls `xschem
  log_action -reset` from a timer): by reading, not measured.

Guard waits in the pass: 60 s before the first runs, 540 s in the fences, 60 s after (660 s
in all), not in the 60 minutes. The last run ended 07:22:07. One background chain of mine
that had started nothing yet (it waited for the fences) was stopped with TaskStop and
replaced by a shorter one; no `kill` of any kind was run.


### Last pass (rulings `/home/analog/gbs15/R11/rulings11_Fc.md`; the closing reading `/home/analog/gbs15/driver/verify11_Fc.md`)

Clock (`date`): 07:59:35 to 08:18:07 on 10 December 2026, of 50 minutes; guard waits 0 s (no line `ok_to_run:
waited` in any of the pass's verdict files).
Nothing committed, no snapshot taken.

**L1 (the reading's F1, HIGH, made by pass 1): BUILT.** One static helper in `src/util.c`,
`log_text_is_comment()` (13 lines), asked by `log_action()` and `log_action_noecho()` in
place of the test of the first character (one line each). A text is NOT the start's line
only when it has a line that starts with `#` (after blanks and tabs) and every other
physical line of it is blank; any text with a live line is the start's line. A text with no
line at all counts as before. Read line by line: a backslash at a line's end is not
followed. Rows in suite 2117: `F2117-C-comment-first` (two lines typed as one text, a
comment then `xschem paste`) and `F2117-C-comment-first-key` (the same after Alt+F5, through
the Command window's own entry and its own `ciw_exec`; a display): RED on the copy as it was
before this pass (`logs/c_before_2117_l.txt`: `2 FAILED (32 passed)`, both `{1 1 0 0 1 1}`:
the comment written, the replay with the copy in hand), green after (`{1 1 1 1 0 0}`). The
rows that must stay the comment are rows now too and are green before and after: Z3, Z6 (a
`# declined:` line), Z7 (a result's `#=` line), Z8 (a typed line that takes the copy and
then fails: `# failed: ...`); Z9 (a text of two comment lines and a blank one) was added
after the red run and is green after. Papers: issue 2117 (the repair section, three Limits lines: a
text is read line by line, a failed text of several lines, a text sent to the port by
reading), the comment over `hand_start_note()` in `src/save.c`.

**L2 (the reading's F3, MEDIUM, made by pass 1): BUILT, inside the stop rule.** In
`ase::hier_redescend` (`src/ase.tcl`) `-own` is taken only where both hold for the instance
on its parent's sheet: the file its way down names is not there (`xschem get_sch_from_sym
<name>`), and the sheet the level stood on is the cell's own schematic (`xschem
get_sch_from_sym -1 <its symbol>`; `file normalize` on both). Every other level goes down
with `-fallback`, as before pass 1. Size, the way home in all (pass 1 and this pass): 17
lines added in `src/ase.tcl`, 3 of them in place of an older line (14 net); no new field
and no change in the engine. Rows in suite 2118 (a display; per undo kind): `F2118-V1` (the
block whose attribute names a missing file entered through a view picked in the form,
`hi_descend_view_path`, not edited) and `F2118-V2` (entered through its symbol; disk undo
only, as the reading drove it): the question comes in the trip, once, and `No` leaves the
window on the bench with the sentence. RED on the copy as it was before this pass
(`logs/c_before_2118_d.txt`: `3 FAILED (40 passed)`: nothing asked, the window in
`blk.sch`), green after. `F2118-O1`, `O2`, `L1`, `E1` green before and after. Papers: this
receipt's R3, the comment over `ase::hier_redescend`, issues 2118 and 2119.

**L3 (the reading's F2, older): NOT built. Card F-9** (the ruling names it F-7; ids F-7 and
F-8 were taken by the cards of the word `-own` and of the pick's line). Hand steps run as
typed from the user's start line at 1366x768 for the symbol's face (`u7.tcl`, records
`logs/u7_a.txt`, `logs/u7_b.txt`); the face of another schematic view has no hand steps on the user's bench
(the form lists `ngspice_state1`, `schematic`, `symbol` for `x1`): measured by the reading's
probe `Fv/c1/c5.tcl`. Issue 2118's Limits name the road.

**L4 (the reading's F4): left as built.** Named under "What changed that nobody asked for"
and in issue 2118's Limits.

**L5 (rows).** `F2117-TT1` is red only on the build before pass 1, which cannot be run
again; on the code before the round it is green (there `u` always writes `xschem undo`).
Red on the code before the round by the closing reading's run: Z3, Z4, Z5, TT2 (suite 2117)
and O1, O2, L1, E1 (suite 2118; O2, L1, E1 for the item's own reason, `u` after a trip). No
row makes a tab through the log (`xschem new_schematic create` writes no line), so a replay
of a session with two tabs is driven by no row.

**L6 (the join):** `## Join`, "Added in the last pass". **L7 (cards):** F-3 without the
box's figures; F-6a's sentence.

Counts after the last change of code and of a row, on the binary built last (`make -C src`
rc=0, `make5.log`; `--nogui` / the display / `--logdir`; `logs/c_final.txt`), every one `ALL
PASS`:

| suite | `--nogui` | display | `--logdir` | log on, no display (by hand) |
|---|---|---|---|---|
| `test_thing_in_hand_given_up_by_u_2117` | 2 | 2 | 35 | 27 (5 skips) |
| `test_undo_kept_across_ase_trip_2118` | 38 | 43 | 43 | 38 |
| `test_own_schematic_taken_is_logged_2119` | 7 | 7 | 13 | not run again |
| `test_results_select_is_logged_2120` | 7 | 7 | 11 | not run again |
| `test_u_gives_up_a_line_or_a_shape_2045` | 166 | 166 | 185 | not run again |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `test_issue_stamp`
102, `test_startup_quiz` 578 (`--nogui`).

Beside them, after the last change of code (`logs/c_wide.txt`, 109 runs): the trip's nine
suites PASS on the three arms (`test_tab_way_up_shows_own_bench_2040` skips itself without a
display); 2008 137 / 144 / 144, 2046 135 / 147 / 147, 2047 58 / 58 / 58, 2048 42 / 44 / 44;
the family's ten PASS on the three arms but `test_action_log_dispatch`, NORESULT without the
log as before; eight suites of the way down PASS on the three arms; nine suites of the undo
and the log PASS with the log on; `test_ase_core` with `--logdir` `2 FAILED (694 passed)`
(NT17, NT18: older, the same on the code before the round); six fences on `--nogui` PASS
(`test_home_isolation` 123, `test_ase_saved_results_1705` 79, `test_registered_banner_1626`
10, `test_no_untitled_litter` 21).

The closing reading's probes for L2, read only, run on my copy with their records in my
folder (`runv.sh`; `logs/rv_c5.txt`, `rv_c9.txt`, `rv_c4.txt`, `rv_c4_nogui.txt`):
`VIEW-x9-noedit-tripNo` and `SYM-x9-noedit-tripNo`: asked 1, the window on the bench with the
sentence, as before the round; `-tripYes`: asked 1, `blk.sch`; `OWN-yes-*`, `TWO-*`,
`OWN-yes-edit-error`: asked 0, home, `u` and `U` equal the walk with no trip; `BLANK-bare`,
`ENTRY-no`, the three `-renamed` roads and `attr-file-made`: as in the reading's table.
`Fv/c1/c6.tcl` and `Fv/c1/c7.tcl` (L1) were NOT run by me: they write the session's lines
into the reader's own folder; rows C-comment-first and C-comment-first-key are their roads.

Card F-9's steps ran as typed at 1366x768 on my copy and on the code before the round
(`logs/u7_a.txt`, `logs/u7_b.txt`): the same on both (`bandgap.sym`, then `bandgap.sch`
after the entry).

COMMON.md, point 76: L1 and L2 move the build back toward what it did before the round on
roads nobody ruled (the question comes again where nobody answered it; issue 2009's Open 1
is not touched); card F-9 is the user's and is not built; nothing built here answers an
open rule. Point 77: no `kill` of any kind; the chains ended on their own.

My runs in the pass: 181 starts, each behind the guard, niced, one at a time (2 serial
`make`; 172 suite runs, of which 2 the red runs and 5 by hand with the log on and no
display; 4 probe runs; 2 runs from the user's start line with one simulation each,
`num_threads=2` from the settings copy; 1 run of the stamps' script); nothing of a tree was saved; the
scratch copies in my folder were removed; `/home/analog/g11o` shows no change.

Not done in this pass: the full regression; anything built or run on the trunk or a merged
copy (`git apply --check` of my whole diff on the trunk at `f0ea49d4f`, read only, fails
only in `tests/run_regression.tcl`; `f_last.patch`); the reading's probes `c6.tcl` and
`c7.tcl` on my copy (above); card F-9's steps at 1920x1080 and its face of another schematic
view by hand; `F2118-V2` with the memory undo; L1 through the port (by reading); the row for G's late line (G is not in
my copy: the join's lines say what to run).

## Cards

What was rehearsed is said per card. The replays were given with the command
(`replay_action_log <file>`), not through Tools > `Replay action log...` and its file
chooser.

**Confirm F-1 (issue 2117). A copy, a text or a symbol on the pointer given up by `u` is a
comment in the session log; the log given again ends on the session's sheet.**
Rehearsed from the user's start line with their settings and real keys, 1920x1080
(`logs/u18a.txt`), for the copy; the text and the symbol on a test bench (rows K-text,
K-symbol).
1. Start the bench (`./sky130A/run.sh
   sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`). Draw a wire at
   an empty place: `w`, a click, a click, Escape.
2. Click `x1`. Ctrl-c, Ctrl-v: a copy hangs on the pointer. Press `u`: the copy is gone, the
   wire stays (as before this round).
3. In the Command window type `xschem get actionlog_filename` and read the end of that file:
   `xschem wire ...`, `xschem select_at ...`, `xschem copy`, and last `# undo: what was begun
   is given up, no edit is taken back`. Before this round the last line was `xschem undo`.
4. Start the bench again and give that file to Tools > `Replay action log...`: the wire is
   on the sheet, as in the session. Before this round the replay took the wire away.

**Confirm F-2 (issue 2118). After ASE-L's Results > `Highlight Non-Converged Nodes` took the
window to the bench and back from an edited block, `u` takes the edit back.**
Rehearsed with the entry itself, on my copy and on the code before the round (`u18e.tcl`
through `ustart_e.sh`; records `logs/u18e_a.txt`, `logs/u18e_b.txt`): the user's start line
typed in a scratch copy of the benches inside my folder, a copy of their settings,
1920x1080. Tools > `Launch ASE-L`, Session > `Load State` (`ngspice_state1`), Simulation >
`Netlist and Run` (a real run, about 15 s, `Status: Ready`), the table of one node (`vbg`)
written at the end of that run's log by hand (the bench converges), `x1` clicked, Ctrl-x as
a key event on the sheet, Edit > `Make Editable`, the wire, the entry from ASE-L's menu
(`ase: highlighted 1 node that did not converge: VBG`), `u`, Shift-u. Not real: the menus'
entries were invoked, not clicked; the wire's keys and clicks and `u` were sent to the
canvas with the pointer's place. On my copy: 59 wires and `*` after the entry, `u` 58,
Shift-u 59, `u` 58; two more wires, the entry again, `u` 59, `u` 58, `u` 58. On the code
before: `u` leaves the 59 wires, and after the second entry the 61.
1. Start the bench, click `x1`, go down with Ctrl-x (in your key set `e` opens the form
   `Descend into x1`, whose `OK` goes down too), Edit > `Make Editable`. Draw a wire (`w`, a
   click, a click, Escape): the title has its `*`.
2. With an ASE-L session of the bench whose last run's log names nodes that did not converge:
   Results > `Highlight Non-Converged Nodes`. The window is in the block again, the wire is
   there, the title has its `*`.
3. Press `u`: the wire is gone. Shift-u: it is back. Before this round `u` did nothing here.

**Confirm F-3 (issue 2119). After `Yes` at "open the cell's own schematic instead?" the
session log says so, and the log given again goes down into that schematic with no
question.**
Run as typed from the user's start line at 1366x768 after the repair pass, on my copy and on
the code before the round (`u19.tcl` through `ustart_f3.sh`: a scratch copy of the benches
in which `x1` of the bench names `bandgap_gone.sch`; records `logs/u19_a.txt`,
`logs/u19_b.txt`): `x1` clicked, Ctrl-x as a key event on the sheet (the keyboard given to
the sheet as a click in the main window gives it), the box `Ask Save` (in view at 1366x768;
`Yes`, `No`) answered `Yes`: the window is in `bandgap.sch` (read-only),
the status line says `Opened the cell's own schematic, bandgap.sch: 'schematic' on 'x1'
names bandgap_gone.sch, which is not there.`, and the log gained `xschem descend -own -inst
x1`; that line given again on the bench read again from its file ends in `bandgap.sch` with
no box. On the code before the round the log gained `xschem descend -inst x1` and the
replay ended in `bandgap_gone.sch`, an empty sheet. `No` at the question: the window stays
on the bench and the log gains nothing, on both. The other doors (`e` and the form's `OK`, the menu's command)
run on a test bench (rows L-key, L-form, L-cmd, L-edit).
1. On a block whose attribute `schematic=` names a missing file (click it) press Ctrl-x;
   answer `Yes` at the question. The cell's own schematic opens (as before). In your key set
   `e` opens the form `Descend into <name>` first; its `OK` then asks the same question.
2. Read the end of the session log: `xschem descend -own -inst <name>` (before this round:
   `xschem descend -inst <name>`).
3. Give the log again on the bench as saved: the window ends in the cell's own schematic and
   nothing is asked. Before this round it ended in an empty sheet named after the missing
   file. `No` at the question writes nothing, as before.

**Confirm F-4 (issue 2120). A pick in Results > `Select…` is a line of the session log, and
the log given again ends on the session's strips.**
Not rehearsed from the user's start line (it needs two runs and the viewer); run on a test
bench with the real viewer, real keys and the dialog's own commit (rows V1, V2, V4).
1. In an ASE-L session with a run and a saved result: Results > `Select…`, pick the saved
   result, `OK`. The viewer shows it (as before).
2. The Command window and the session log gain one line, `ase::ui::rsel_replay <session>
   <file> <analysis> <kind>`.
3. Give the log again: the viewer ends on the strips the session ended on. A result that is
   no longer there says one sentence (`ase: the replay did not select the result '<file>'
   again (<why>); it goes on with the result that is in view, and Results > Select picks
   another.`) and the replay goes on.

**Confirm F-5 (issue 2117; the doors beyond the card's).** The cure asks "is the
start of the thing in hand a line of the log", so it also turns the line for doors
the card did not name: the right button's menu (`Paste clipboard`, `Insert text`, `Insert
symbol`), the toolbar's buttons (`Paste`, `Insert Text`, `Insert Symbol`) and a script's own
`xschem paste`, `xschem place_text`, `xschem place_symbol` followed by `xschem undo`. All were measured red before (replay one wire short) and are
right after; the second reading measured all nine doors the same: red before, green after,
the same fault. To confirm: at any of them, an edit, the thing taken in hand, `u`; the log's
last line is the comment, and the log given again keeps the edit.

**Open F-6a (issue 2118, Open 1): the list is also kept for a block with NO unsaved edit.**
What you see: in a block, a wire drawn and SAVED (no `*`); Simulation > `Netlist and Run`
from ASE-L (it makes the trip from a block with no unsaved edit); back in the block `u`
takes the saved wire back. Before this round `u` took nothing back there. Measured
with the trip asked as ASE-L asks it (`logs/p18c_a_nogui.txt`, C1), not through the menu. `keep`: as built (recommended: `u` works after a trip as it does with no
trip, the second reading's finding); `unsaved-only`: the list is kept only for a block with
an unsaved edit, the card's own case, and `u` after `Netlist and Run` in a saved block does
nothing, as before.

**Open F-6b (issue 2118, Open 2): no sentence says why when the list is given up.**
What you see: the list cannot be given back when the block did not come back as it was
left, when something was in hand at the entry, when the undo was switched off meanwhile:
`u` then does nothing and nothing is said, as before this round. `silent`: as built;
`say`: one sentence in the status line and the Command window at that `u`, as issue 2048
says one after a way up.

**Open F-7 (issue 2119).** `-own` is a word of `xschem descend` that anyone can type in the
Command window or a script: it takes the cell's own schematic with no question when the
attribute's file is missing, and is refused as a way down into a missing schematic is when
the cell's own is missing too. It is also written without a display, where `xschem descend
-fallback` takes the cell's own schematic with nobody asked. `keep` (recommended) / `hide`:
a word only the replay may give.

**Open F-8 (issue 2120).** The pick's line is echoed in the Command window like the session's
other ASE-L lines; the sentence of a result that is gone is my wording; a line whose session
is not open is refused with the same sentence (`its ASE-L session is not open`) and the
replay goes on. `keep` / other wording.

**Open F-9 (issue 2118; the last pass's ruling L3 names it F-7, an id the card of the word
`-own` already has). OLDER than this round, the same before and after it, NOT built: after a
trip of ASE-L the window is in another sheet of the block than the one you went into.**
What you see, two faces:
- *The symbol.* You go into a block's symbol through the form (`e`, View `symbol`, `OK`) and
  do not edit it. Any trip of ASE-L to the bench and back (Results > `Highlight
  Non-Converged Nodes`, Simulation > `Netlist and Run`, ...) brings the window home in the
  block's SCHEMATIC. Nothing is asked and nothing says it: only the title bar's file name
  changed. The next edit goes into the schematic.
- *Another view.* The same when the form's View list offers a second schematic of the cell
  and you pick it: the window comes home on the block's default schematic.
With an unsaved edit in the sheet you went into, the trip comes home right. On a block whose
`schematic` attribute names a missing file the question "open the cell's own schematic
instead?" comes in the middle of such a trip, as before the round.
Hand steps, RUN AS TYPED from the user's start line at 1366x768 on my copy and on the code
before the round, the same on both (`u7.tcl` through `ustart_e.sh`, records `logs/u7_a.txt`,
`logs/u7_b.txt`; the menus' entries and the form's View entry were invoked, not clicked; the
key `e` was a key event on the sheet):
1. Start the bench (`./sky130A/run.sh
   sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`), Tools > `Launch
   ASE-L`, Session > `Load State` (`ngspice_state1`), Simulation > `Netlist and Run`.
2. Click `x1`, press `e`: the form `Descend into x1` opens (in view at 1366x768; View list
   `ngspice_state1`, `schematic`, `symbol`; `schematic` preselected; `OK`, `Cancel`). Pick
   View `symbol`, `OK`: the title bar says `bandgap.sym (read-only)`.
3. In ASE-L: Results > `Highlight Non-Converged Nodes`. The title bar says `bandgap.sch
   (read-only)`: the window is in the schematic. The Command window gained `xschem go_back
   0`, `xschem descend -inst x1` and the entry's own sentence; nothing about the sheet.
The face of another schematic view has no hand steps on this bench (its form lists no second
schematic for `x1`): measured by probe, the closing reading's `Fv/c1/c5.tcl` (rows
`VIEW-x1-noedit-*`) and `Fv/c1/c9.tcl` for the symbol on a test bench, both the same on the
code before the round.
Options: `repair` (recommended by the driver): the way home takes the sheet each level
stood on. My estimate: about 15 to 25 lines in `ase::hier_redescend` (`src/ase.tcl`) and no
new field in the engine, since the trip already reads the sheet of every level: a level that
stood on another schematic goes down through the form's own one-shot
(`hi_descend_view_path`), a level that stood on the symbol through `xschem descend_symbol`;
the read-only state of the level has to be carried, and the rows are the reading's four
roads turned to "home on the same sheet" plus the trip's nine suites. `say`: one sentence
when the window comes home on another sheet than it left. `leave`: as it is.

**Defect cards (not built): findings F1 to F5 below, each with what is seen, how it was
measured and the options; F6 and F7 are tests' and need no card.**

## What changed that nobody asked for

- 2117: the three doors of the right button's menu, the toolbar's three buttons and a
  script's own commands (card F-5).
- 2117: `callback()` calls `hand_start_event()` (one assignment) on every key, button and
  motion event; `log_action()` and `log_action_noecho()` call `hand_start_line()` for every
  line written.
- 2118: a new engine door `xschem undo_trip park|back|drop`. Only
  `ase::with_design_current` names it in the tree's Tcl (row S4). A script that types it
  gets the list back only into the same window, level and cell with the sheet byte for byte
  as it was left, so it cannot bring another level's sheet (rows G1, B2).
- 2118: `undo_park_drop_all()` now also lets the trip's record go.
- 2118: every trip writes the sheet twice into a temporary file to compare: about 10 ms more
  a trip on a real block (the second reading's figure, `xschem_library/examples/poweramp.sch`
  inside `mos_power_ampli.sch`, 117 devices and 91 wires: 43 to 45 ms before, 53 to 57 ms
  after, both undo kinds); 0.2 ms on the test block of three devices.
- 2119: the word `-own` (card F-7), and the line also for the way down without a display.
- 2118 with 2119 (repair pass 1, ruling R3): from a block entered with `Yes` every trip of
  ASE-L now writes the line `xschem descend -own -inst <name>` and the whole own-schematic
  sentence into the Command window, and the short form on the status line. Before pass 1 the
  question box came there instead. True sentences; they stand on the ground of issue 1957's
  Open 2 (the editor's sentences during a trip), which the user kept. Left as built (the
  last pass's ruling L4).
- 2117 (repair pass 1): `xschem log_action -reset` closes the wait for the start's line at
  every door that begins a command, ten callers in the tree's Tcl (the closing reading's
  count), not only the three the pass names.
- 2120: a line is also written for the pick of a saved result whose run failed (the dialog
  takes that pick and says so; the line makes it again).
- Row `G-paste` of `test_u_gives_up_a_line_or_a_shape_2045` turned: it pinned the line of
  a keyed paste given up, which is now the comment.
- The quiz: a new topic `Replaying the session log` (3 questions); `Undo and blocks` has 4.

## Decisions that are the user's

Cards F-5 to F-8 above (built as recommended, each can be turned), card F-9 (older, not
built, open), and findings F1 to F5.
Nothing of mine was added to the owed ledger (the driver records).

## Gaps I know of

- Card F-4 was not rehearsed from the user's start line (the card says what it needs); its
  real doors ran on a test bench. Card F-3 was run as typed in repair pass 1. Card F-2's rehearsal ran at 1920x1080 and at
  1366x768 (`logs/u18e_1366.txt`: the same walk), with the menus' entries invoked, not
  clicked.
- The replays were given with the command `replay_action_log <file>`, never through Tools >
  `Replay action log...` and its file chooser.
- Rows `F2119-L-nogui` and `F2119-L-nogui-plain` run by hand only (the log on, no display):
  no arm and no lane gives that. The suite's skip sentence and the issue file say so.
- 1366x768: only card F-2's rehearsal ran at that size. Nothing of this build is a form, a
  box or a status line; the two sentences go to the Command window (the sentence of issue 2120 is one long
  line there).
- Issue 2117: two tabs have rows since repair pass 1 (TT1, TT2). A second WINDOW, three
  tabs, a tab closed or made with a thing in hand, and the keyboard's own road to the
  Command window (Alt+F5) for row Z4's case were driven by the closing reading (all hold;
  no row). Not tried: a text sent to the port (the same writers, by reading); a comment's
  line that ends with a backslash (read line by line, by the rule); a replay of a session
  with two tabs (no row makes a tab through the log);
  the placing of a symbol from the library browser (by reading it writes no line, or a line
  after the start as the menus do, so the rule holds; no row).
- Issue 2118: a block two levels down and an error in the trip's script have rows since
  repair pass 1 (L1, E1); a second tab on the same block and a tab closed during the trip
  were driven by the second reading (both hold); a block entered through the question two
  levels down by the closing reading (it holds). Not tried: a campaign under way; row
  `F2118-V2` (the symbol) with the memory undo; a block entered through a view or its
  symbol and not edited comes home on the default schematic (older, card F-9, not built).
- Issue 2120, not tried: two ASE-L sessions open at the replay; a replay into an xschem
  whose session of that name holds another design.
- The time of a trip on the user's largest sheet was not taken (the block of 101 devices
  was).
- The three shell suites of the log are in no list: the full regression does not run them.
- The full regression was not run (the driver's). Simulations: the run from ASE-L's menu in
  the rehearsal, seven starts in all (two ended in 3 s on an unset variable before the state
  was loaded), each alone, `num_threads=2` from the settings copy.

## Findings

### F1 (LOW, older, not built): a keyed copy given up leaves the copied device selected in the replay

In the session, after Ctrl-c, Ctrl-v and `u` (or Escape) nothing is selected. Given again,
the log's `xschem select_at` and `xschem copy` leave the device selected (`ui_state` 8), for
the log has no line that lets the selection go. The sheets are equal. Measured
(`logs/p17_a.txt`, `logs/p17b_a.txt`); the same before. An open ruling in the ledger is
about writing `xschem unselect_all` for callers inside the engine, which is why the line was
not built here. Options: `line` (write the selection's end as a line) / `leave`.

### F2 (LOW, older, not built): Shift-u with a keyed copy in hand writes `xschem redo`

Measured (`logs/p17b_a.txt`, case `paste_keys_U`), the same before: the session gives the
copy up, the log holds `xschem redo`, and a replay then runs a redo the session never made
(nothing to take forward in the measured case; the sheets are equal). Options: `comment` as for `u` / `leave`.

### F3 (MEDIUM, older, not built): Escape of a thing asked in the Command window leaves its start in the log and no line for the giving up

`xschem paste` (or `place_text`, `place_symbol`) typed, then Escape: the log holds the start
and nothing else; given again, the replay ends with the copy still on the pointer (measured:
13 devices where the session has 12, `ui_state` 296; `logs/p17b_a.txt`, case
`paste_typed_Esc`). The same
before. Escape of a KEYED paste writes no line and needs none, except the selection of F1.
Options: `line` (Escape of a thing whose start is a line writes a line that gives it up) /
`leave`.

### F4 (LOW to MEDIUM, older; the reader of item E's F5): a wire asked as a command and given up by `u` leaves the replay with the wire command on

`xschem wire gui` typed (issues 2114 and 2115's doors too), then `u`: the comment is
written (the wire's rule of issue 2045, not this round's), and the replay ends with the
wire command still on (`ui_state` 65536). Measured (`logs/p17b_a.txt`, case `wire_typed_u`),
the same before. The cure of issue 2117 (ask whether the start is a line) is at hand for it but
the wire's start is not noted by `undo_gesture_note()`; not built: the pair is item E's.

### F5 (LOW, older, not built): a thing in hand at ASE-L's trip is dropped without a word, and the block's undo list with it

A copy or a symbol on the pointer in the edited block, then the trip: the thing is gone,
nothing is said, and `u` takes nothing back (rows G2; `logs/p18_a_nogui.txt` T6,
`logs/p18c_a_nogui.txt` C3). The same before. The list is not kept there on purpose: the
sheet that comes back is not the sheet that was left. Options: `refuse` the entry with a
thing in hand, with one sentence / `leave`.

### F6 (LOW, older, a test's): `test_ase_core` rows NT17 and NT18 are red when the session log is on

On `--logdir` the two rows fail, on my copy and on the code before the round alike
(`logs/red_test_ase_core.txt`: 2 FAILED, 694 passed); they pass with the log off. The suite
is in `hcases` only, where the log is off, so the full regression does not see it. Not
touched.

### F7 (LOW, older, tests'): two shell suites of the log fail, and nothing runs them

`tests/headless/test_action_replay.sh` greps for `xschem instance {lab_pin.sym} ` where the
log writes the name without braces; `tests/headless/test_file_menu_log.sh` fails two checks
of its first process (`-gui load logs resolved file once`) and is not executable. Both the
same on the code before the round (records under "Three shell suites" above). Neither is in
a list of `tests/run_regression.tcl`. Not touched.

## Join

- At 04:55 the other copies' `git status --short` (read only) showed three that change files
  I change: C (`g11c`: `src/save.c` in `ask_drop_unsaved()` and `carried_levels_let_go()`,
  `src/scheduler.c` in `xschem_cmds_e()`, `src/xschem.h`), G (`g11g`: `src/callback.c` in
  `handle_key_press()` and `set_input_binding_idle()`, `src/scheduler.c` in
  `xschem_cmds_g()`, `src/ase_window.tcl` in the run's procs), T (`g11t`: `src/ase.tcl`,
  `src/ase_window.tcl` in the plot's procs). No function or proc of theirs is one of mine
  (mine: `run_core()`, the comment above `undo_only_gave_up`, `xschem_cmds_d()`,
  `xschem_cmds_u()`, `callback()`, `log_action()`, `log_action_noecho()`, `pop_undo()`'s
  neighbourhood (new functions after it), `undo_gesture_note()`, `undo_park_drop_all()`,
  new functions after `undo_park_other_level()`, `get_sch_from_sym()`,
  `descend_schematic()`, `ase::with_design_current`, `ase::ui::rsel_commit`, new proc
  `ase::ui::rsel_replay`). The other copies showed no change in these files at that minute.
- By hand at every join: `tests/run_regression.tcl` (my four lines stand before
  `"headless/test_no_untitled_litter"]` in both lists), `src/startup_quiz_bank.tcl` (four
  questions after `undo-in-hand-costs-one-step`; the topic caps), `src/xschem.h` (seven
  prototypes after `undo_gesture_note`).
- `tests/headless/test_u_gives_up_a_line_or_a_shape_2045.tcl`: I turned row `G-paste`; item
  E owns that suite's ground this round. If E's copy changes the same row, mine is the value
  to keep (`{1 1 0 1}`: the comment is written, no `xschem undo`).
- Items P and R change the viewer's steps and zoom: `ase::ui::rsel_commit` gained two calls
  of the log seam and no step; rows V1, V2 compare the strips after a replay and would show
  a change of theirs.
- Item G owns the run key's line: the session of rows V1, V2 has runs in it; if G turns the
  run's line into a comment, those rows' replay has fewer runs and the rows must be read
  again in the merged copy.

## Join, added in repair pass 1 (ruling R6): items E, B and A on the trunk

The trunk with eight committed units is `/home/analog/g11z` (read only; at `6e40a7f86` when
read). Measured: `git apply --check` of my whole diff there fails only in
`tests/run_regression.tcl` (the two lists: by hand); without that file it applies clean
(`/home/analog/gbs15/R11/F/f_pass1.patch`). Nothing was built or run on the trunk.

- **E** (`cfaf4b20c`, issues 2113 to 2116): `go_back()`, `descend_schematic()`,
  `handle_key_press()`, `xschem_cmds_d()`, and the doors' own procs (`door_gives_up_in_hand()`,
  `leave_merge_for()`, `leave_shape_draw_for()`, `leave_wire_draw_for()`).
  Mine in the same functions: in `descend_schematic()` the flag `descend_took_own` (reset at
  its start, read at the log site, whose two literal calls I added beside the kept one); in
  `xschem_cmds_d()` the word `-own` of the `descend` arm (three lines). `go_back()` and
  `handle_key_press()` I did not change: the trip goes up through `go_back()` after `xschem
  undo_trip park`, and `u` reaches the `undo` arm of `run_core()` through
  `handle_key_press()`; my one call in that file is in `callback()`. If E's way up gives a
  thing in hand up before it leaves, rows G2 and G4 of suite 2118 are the ones to read (what
  is in hand at the trip decides whether the list is kept). The merged copy must run: suite
  2118 whole on the three arms (G2, G4, O1 above all), suite 2119 (O and, with `--logdir`,
  L), suite 2117 with `--logdir` (K, Z, TT), `test_selflog_grep_guard` (row S1 greps
  `descend_schematic()`), `test_descend_log_absorb`.
- **B** (`f2d59ed38`, issues 2099 to 2103): `load_backup_as()`, `load_backup_mine()`,
  `level_backup_return()`, one line near the top of `load_schematic()`, `xschem_cmds_d()`,
  `handle_key_press()`. I changed none of the first four. They are the way the trip reads
  the block's unsaved edits back (`xschem load_backup $entrysch 0` in
  `ase::with_design_current`), and `undo_trip_back()` gives the list back only if the sheet
  that comes back is byte for byte the sheet that was left (`undo_trip_written()` writes
  both). If B's road brings the sheet back with anything different, the list is given up and
  rows T1 to T4, B1 to B3, O1, L1, E1 and D2 of suite 2118 go red: that suite on the three
  arms is the check. B's ground (two tabs on one bench) also meets rows TT1 and TT2 of suite
  2117 (`--logdir`).
- **A** (`869f72d03`, issue 2096; its part 2 is committed, `98b315229`: `go_back()`,
  `carry_check()`, `save_schematic()`, `level_backup_return()`): none is a
  function I changed. `undo_trip_written()` writes the sheet with `write_xschem_file()`
  between `in_hand_begin()` and `backup_skip_in_hand = 0`, as the backup's writer in save.c
  does: if A's `save_schematic()` changes that pair, read `undo_trip_written()` against it.
  A's `go_back()` and `carry_check()` are on the trip's way up and home. The merged copy
  must run: suite 2118 whole, `test_ase_way_home_is_asked_1957`,
  `test_ase_netlist_in_block_unsaved_1935`, `test_undo_kept_when_block_is_as_it_was_2047`,
  `test_undo_kept_across_a_look_2008`.
- Repair pass 1 itself adds to the join: `ase::hier_redescend` and `ase::with_design_current`
  (the way home's `-own`; item T changes `src/ase.tcl` elsewhere), `xschem_cmds_l()` (the
  word `-reset`; items E and G change other `xschem_cmds_*`, item D the same one, below), two
  fields in `Xschem_ctx` (src/xschem.h, beside `gest_undo_kind`).

### Added in the last pass (ruling L6)

- **D** (`/home/analog/g11d`, uncommitted, issues 2109 to 2112) changes `xschem_cmds_l()`
  too: its `load_new_window` arm, far above the `log_action` arm where my `-reset` branch
  calls `hand_start_event()`; the hunks do not touch. D's hunk in `handle_key_press()` (the
  door's `key_mark_win`) runs after `callback()` has called `hand_start_event()`. No meeting,
  by reading.
- **G part 2** (committed, `2386e4962`): THE RUN KEY'S LINE IS WRITTEN LATE. G writes it
  from `after idle` (`ase::ui::run_for_window`, `xschem log_action $line`), after the press
  has returned and with no `xschem log_action -reset` before it. For issue 2117 that is "a
  line written by code": if Ctrl-v is typed between the run key and that idle call and the
  pointer is not moved, the run's line is taken for the paste's start, `u` then writes
  `xschem undo`, and the log given again takes back one edit more than the session did.
  WHAT TO DO IN THE MERGED COPY: add to group Z of
  `tests/headless/test_thing_in_hand_given_up_by_u_2117.tcl` a row of Z3's shape with G's
  line in place of the `#=` report: `replayed {clickat 350 0 ; key 99 4 ; key 118 4 ;
  <G's own idle call that writes the run's line>}` and expect `{1 1 1 0 1 0}` (the comment,
  no `xschem undo`, the replay on the session's sheet, nothing in hand). If it is red, the
  cure is ONE line in `ase::ui::run_for_window` before G's `xschem log_action $line`:
  `xschem log_action -reset` (it closes the wait, as every door that begins a command does;
  the branch is in `xschem_cmds_l()`). Not measured by me: G is not in my copy.
- **A part 2** is committed (`98b315229`); E and B as written above.
- **The rows for the merged copy:** suite 2118 whole on the three arms (O1 and V1, V2 above
  all: the way home's `-own` only for the level `Yes` opened), `test_ase_way_home_is_asked_1957`,
  `test_ase_netlist_in_block_unsaved_1935`, `test_undo_kept_when_block_is_as_it_was_2047`,
  `test_undo_kept_across_a_look_2008`; suite 2117 with `--logdir` (C-comment-first,
  C-comment-first-key, Z3, Z6, Z7, Z8: a text is a comment only as a whole); and the
  closing reading's roads by probe if wanted: `Fv/c1/c6.tcl`, `Fv/c1/c7.tcl` (L1),
  `Fv/c1/c5.tcl`, `Fv/c1/c9.tcl`, `Fv/c1/c4.tcl` (L2).

## What the driver must decide

1. Card F-5 is a confirm card since repair pass 1 (the second reading measured the nine
   doors beyond the card's: the same fault, cured). Nothing to decide unless it is to be
   narrowed.
2. F3 (MEDIUM, older): a card for the user or not.
3. Rows `F2119-L-nogui` and `F2119-L-nogui-plain` run on no arm and no lane (log on, no
   display); they were run by hand. Leave, or give the hand run a place.
4. F6 and F7: tests that are red on the code before the round too (`test_ase_core` NT17,
   NT18 with the log on; two shell suites of the log that nothing runs): file or leave.
5. The entry of issue 2118 from the user's start line: done at the end (card F-2), at 1920x1080 and
   1366x768, with the menus' entries invoked rather than clicked. The driver's rehearsal can take the
   steps of `/home/analog/gbs15/R11/F/u18e.tcl` as they are.
6. Card F-9 (the last pass's L3; ruled as "F-7", an id that was taken): older, not built,
   open; hand steps run as typed for the symbol's face, the other face by the reading's probe.

## The search of COMMON.md, point 76

`/usr/bin/grep -rln "THE RULING IS STILL THE USER'S\|leave .* for me" doc/claude/issues` (20
files; none is about the replay of the log, the undo list across the trip, the line of
Results > `Select…` or the own-schematic line), and `bash tests/headless/owed.sh show` (read
only; kept in `/home/analog/gbs15/R11/F/logs/owed_show.txt`). Open entries near this
ground: `rule` 1619 (the replay door's wording and whether it replays onto the current
session: not decided by this build), a `rule` about writing `xschem unselect_all` for
callers inside the engine (why F1 was not built), issue 1780's `rule` about the builder's
choices in Results > `Select…` (this change writes a line and changes no choice), `rule`
0643. Nothing the user kept by name covers a choice built here.

## About my own runs

- Every start went through the guard, one at a time, niced, under its own `timeout`. The
  guard waited eight times for the load, 840 s in all (60 s three times in the first
  passes, 120 s and 360 s in the fences of the last pass, 60 s three times after it); the
  lines are in the chain logs, but one of a single suite's run. Those minutes are not in the
  130.
- The clock: begun 04:10:58, the last run ended 05:39:24 (`date`, 10 December 2026).
- My own slips, repaired: the stand-in of suite 2117 for a line typed in the Command window
  without a display (found by the hand run with the log on and no display); the first two
  cuts of the probe `u18e.tcl` (no state loaded, so the run stopped on an unset variable; a
  key sent past the user's key set, which cut the block: nothing was saved, the scratch copy
  was removed); and: a helper defined after the group that used it (suite 2120, first
  run); row S4 of suite 2118 counted my own quiz proof as a caller of `xschem undo_trip`
  (the bank is left out of that row now); the log site of `descend_schematic()` in its first
  form folded the two calls into one and took the literal away that row S1 of
  `test_selflog_grep_guard` greps for (found by the grep of point 68, repaired, rebuilt).
- No `kill` of any kind was run. The only simulations were the runs from ASE-L's menu in the
  rehearsal of card F-2 (see Gaps), each alone. Nothing of a tree was saved; `/home/analog/g11o`
  shows no change (`git status --short`: 0 lines before and after each run there); the scratch
  copies of the benches and of the settings in my folder were removed after each run.

## Files changed (`git status --short`, 20 lines, nothing committed)

```
 M src/actions.c
 M src/ase.tcl
 M src/ase_window.tcl
 M src/callback.c
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/util.c
 M src/xschem.h
 M tests/headless/test_u_gives_up_a_line_or_a_shape_2045.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2117-a-thing-in-hand-given-up-by-u-is-a-comment-in-the-session-log-unless-its-start-is-a-line-there.md
?? doc/claude/issues/2118-the-undo-list-of-a-block-is-kept-across-ase-ls-trip-to-the-bench-and-back.md
?? doc/claude/issues/2119-the-session-log-says-that-the-cells-own-schematic-was-taken.md
?? doc/claude/issues/2120-the-pick-of-results-select-is-a-line-of-the-session-log.md
?? doc/claude/left_1915_batch/receipts/R11-F-fix.md
?? tests/headless/test_own_schematic_taken_is_logged_2119.tcl
?? tests/headless/test_results_select_is_logged_2120.tcl
?? tests/headless/test_thing_in_hand_given_up_by_u_2117.tcl
?? tests/headless/test_undo_kept_across_ase_trip_2118.tcl
```
