# R12-RB: the session log writes a move as what it was, four kinds of click write their line, and Escape of a thing whose start is a line writes the line that gives it up (issues 2225 and 2193)

Item RB of the second batch of the twelfth round. Built in `/home/analog/g13rb` (a linked
worktree at the round's base `da2c31c76`); the code before the batch is `/home/analog/g12t`
(read only: its binary was started on this copy's suites, nothing was written there). Probes
and logs: `/home/analog/gbs15/R13/RB/` (`p/` the probes, `logs/` what they printed, `uf/` the
rehearsal in the user's form). Nothing is committed. Both issue numbers are used: **2225**
(card N10) and **2193** (card P 2193, its third thing).

**C functions changed** (all in `src/callback.c`): `end_move_copy_logged()`,
`net_hilight_mode_click()`, `unselect_at_mouse_pos()`, `deselect_mode_click()`,
`check_menu_start_commands()` (one line in its `MENUSTARTMOVE` arm),
`handle_key_press()` (one line in each of four arms of `case 'm'` / `case 'M'`),
`handle_button_press()` (one line in each of the two drag starts),
`handle_button_release()` (one line in each of the two pin arms), `callback()` (three lines
after its `hand_start_event()` call), `escape_terminal()`.
**C function added** (`src/callback.c`, static): `log_one_deselected()`.
**A field added** (`src/xschem.h`, `Xschem_ctx`): `move_took_wires`, beside `drag_sel_restore`.
**Changed in the repair pass** (`## Repair pass`): `log_action_noecho()`,
`log_action_flush_pending()`, `log_action()` (one test), `log_action_stash_select_at()`
(`src/util.c`); `net_hilight_interactive()` and the arms `hilight_net_interactive`,
`unhilight_net_interactive` of the `xschem` command (`src/scheduler.c`);
`net_hilight_mode_click()` again (`src/callback.c`: the word on its line). A row of
`tests/headless/test_descend_log_absorb.tcl` turned (C5). One paragraph of
`doc/claude/specs/select_at.md`.
**Changed in the last pass** (`## Last pass`): `log_action_stash_select_at()` (one argument
more) and `log_action_noecho()` (`src/util.c`, `src/util.h`); its two callers,
`select_object()` (`src/select.c`) and the arm `select_at` of the `xschem` command
(`src/scheduler.c`); `net_hilight_interactive()` (`src/scheduler.c`); the comment of
`snap_to_grid()` (`src/actions.c`). Rows L of the 2225 suite; row H5 made to prove the item.
**Changed in the pass "The chain's timeout"** (`## The chain's timeout`): two older suites
that no list registers, `tests/headless/test_gesture_end_log.tcl` (it left an autosave file
beside a sheet of the tree) and `tests/headless/test_context_menu_log.tcl` (it waited on
the box that file brings up). No C, no build.
**No Tcl proc changed.** `src/startup_quiz_bank.tcl`: three questions, topic
`Session log: moves, clicks` (new; the three topics nearest were full).
**Suites added**, both registered in `hcases` and `dcases` of `tests/run_regression.tcl` before
`test_no_untitled_litter`: `tests/headless/test_log_pickup_and_clicks_2225.tcl`,
`tests/headless/test_escape_gives_up_a_started_line_2193.tcl`.
**Papers**: `doc/claude/issues/2225-*.md`, `doc/claude/issues/2193-*.md` (new); one sentence
each in `doc/claude/issues/2117-*.md` (Limits, Open 3) and `doc/claude/issues/2162-*.md`; one
bullet in `doc/claude/WIRING.md` (section 2) and one word in its section 10; two lines of
`doc/claude/specs/action_logging.md`; one sentence of `doc/claude/specs/deselect_one_mode.md`
(it said the deselect clicks are not logged; the same sentence in a comment of the action
table of `src/callback.c`); one bullet in `doc/claude/TEST_LESSONS.md` (section 1);
a comment in `tests/headless/test_thing_in_hand_given_up_by_u_2117.tcl` (row Z2).

## Cards

- `older-the-session-log-a-pick-up-after-the-key-m-is-written-as-a-connected-move-and-four-
  kinds-of-click-write-no-line` (N10) -> `build`: BUILT, issue 2225.
- `four-older-places-where-the-session-log-does-not-replay-a-thing-in-hand-as-the-session-
  had-it` (P 2193) -> `three`: its third thing BUILT, issue 2193. Things one, two and four are
  not built (the chosen option; thing one stands on `rule 1620`).

## Repair pass

The second reader's report is `/home/analog/gbs15/driver/verify13_RB1.md` (1 HIGH, 5 MEDIUM,
5 LOW); the driver's rulings on it are `/home/analog/gbs15/R13/rulings13_RB.md`. This pass
did what the rulings say and nothing of the faults they give to items RD and U. Probes and
logs of the pass: `/home/analog/gbs15/R13/RB/p2/`, `/home/analog/gbs15/R13/RB/logs2/` (and
`logs/arm_r*_*.out`, the suites' own output). "Before the pass" below is the binary this
copy had when the pass began, kept beside the new one for the pass
(`src/xschem.prerepair`, removed at the end).

### Ruling 1 (F1, HIGH): BUILT. A typed line is written after the click that came before it
`log_action_noecho()` (`src/util.c`, the writer `ciw_log_outcome` reaches through `xschem
log_action -noecho`) now calls `log_action_flush_pending()` first, as `log_action()` does.
The cause was the reader's, exactly: a typed command whose core writes no line of its own
landed before the held click. One thing more, three lines: while the held click's line is
being written, `log_action()` does not count it as "the line of the start of the thing in
hand" (`actionlog_flushing`; issue 2117). Without that, the new flush made a wrong mark in
one corner: a click held, then a typed line that takes a thing in hand AND fails (its line
is the `# failed:` comment, which is no start), and `u` would have written `xschem undo` for
a thing whose start is not a line.

Rows (group H of `test_escape_gives_up_a_started_line_2193`; H-paste, H-text, H-symbol,
H-pin and H-move are read at the END OF A REPLAY: the devices and texts counted against the
bench's, nothing on the pointer; H-failed and H-descend, the two "keep" rows, read the
log's LINES only, nothing is given again in them). All but the control RED before the
pass, green after:

| row | the steps | before the pass, at the end of the replay |
|---|---|---|
| H-paste (the reader's h1) | RD clicked, Ctrl-c, a click on V1, `xschem paste` typed, Escape | one device more |
| H-text (h3) | a click on V1, `xschem place_text` typed, Escape | one text more |
| H-symbol (m2) | a click on V1, `xschem place_symbol colib/blk.sym` typed, Escape | one device more |
| H-pin (m3) | a click on V1, `xschem add_sch_pin -place` typed, Escape | one pin more |
| H-move (h5) | a click on V1, `xschem move_objects 100 0` typed | V1 not moved |
| H-failed | a click on V1, a line that fails typed | the `# failed:` comment stood before the click |
| H-descend | a click on the block x1, `xschem descend` typed | (green before and after: the control) |

What the ruling asked to keep, each with its row: **the typed line is written after its
command ran** (row H-failed: the comment `# failed:`, and no command of the failed line;
`test_ciw_actionlog_output`, 25 checks, green on the three arms); **the `-emitted` test**
(rows `core self-log sets -emitted` and `non-mutating cmd leaves -emitted 0` of
`test_selflog_output`, and `test_actionlog_suppress_gate`: green); **the absorb by
`descend`** (row H-descend: a typed `descend` after a click writes `xschem descend -inst x1`
and no `select_at`; `test_descend_log_absorb` rows C1 to C4). No row of another suite pinned
the old order: none turned for this ruling.

### Ruling 2 (F2, MEDIUM, made by the item): BUILT at the cause. The bound was NOT hit
`log_action_stash_select_at()` (`src/util.c`) snaps the place only where the crosshair
stands for the pointer (`action_follows_crosshair()`); elsewhere it writes the place as it
was handed in. Four lines of C. With the crosshair (the user's settings) the line is the
same expression as before, byte for byte; without one the line is the arrow's place, which
is where every caller found its object (`action_pos()`), so the plain click, the highlight
click and NB's release are cured at the one place. The
command `xschem select_at <x> <y>` writes through the same place: it finds its object at the
place it is given, and its line now names that place where no crosshair stands for the
pointer.

Rows (group C of `test_log_pickup_and_clicks_2225`; the rows of that suite run with the
stock settings, no crosshair):

| row | the steps | before the pass |
|---|---|---|
| C0 | the premise: at two places on the label l1 the arrow finds l1, and the snap points find nothing, and the wire | green (a fact of the bench) |
| C1 | the highlight mode, a click on l1 between two snap points (the snap point finds nothing), Escape | RED: no highlight in the replay, the mode left on |
| C2 | the same at the other place (the snap point finds the wire) | RED: the wire left selected in the replay |
| C3 | a plain click on l1 between two snap points, Delete | RED: the replay deleted nothing (12 devices for 11) |
| C4 | the crosshair on, the arrow on the label l4, a click: R1 (what the crosshair is on) is selected, the line is `xschem select_at 190 20` | green before and after: the line is byte for byte the line of before |

Rows turned in OTHER suites: ONE suite, one row. `test_descend_log_absorb` (registered) row
`C5 flush: flushed coords are x5's`: it gives `xschem select_at` the middle of a device's
box (off the grid) and read the line back. Old expectation: the line holds that middle
SNAPPED to the grid. New expectation: the line holds the middle as given (the child runs
with the stock settings). The old expectation was the fault at the command's own door (the
command finds its object at the place it is given). In my own suite two rows pinned the
literal snapped line of a click (P1 `xschem select_at 0 0`, H1 `xschem select_at 0 -60`):
they now ask for the click's line by pattern and prove the place by the replay.

A SECOND other suite was touched, with no row turned: `test_snprintf_fmt_1608` (registered)
links the real `src/util.c` into a driver against its own link stubs, and
`log_action_stash_select_at()` now names `action_follows_crosshair()` (`src/callback.c`).
Its driver no longer linked and 23 of its rows went RED on `--nogui`: a red I made, found by
this pass's own fence run and repaired with one stub line in the suite (`int
action_follows_crosshair(void){ return 0; }`, beside the `hand_start_line` stub that issue
2117 added for the same reason). So the bound's count is: rows turned in ONE other suite,
a stub in a second; six was the limit.

The measure in the user's form (the second reader's own instrument, copied:
`uf/chain2.sh`, the user's start line on a scratch copy of the workarea, the session log
on, the log given again in a fresh start on a fresh copy of the sheet):

| case | the steps | the lines recorded | after the pass |
|---|---|---|---|
| `nc`: NO crosshair drawn | plain click, highlight click, Alt click, deselect click, at places where the arrow and its snap point are on different things | 12 | the replay ends where the session ended (selection, wires, devices, highlights: `uf/logs/r2_Anc_rec.end` and `r2_Anc_rep.end` are equal) |
| `mine`: the crosshair on | the six kinds of the build's measure (plain click, Alt click, pick-up after `m`, deselect click, highlight click, Shift click) | 38 | the replay ends where the session ended |
| `m`: the crosshair on | the pick-up after `m` | 68 | the replay ends where the session ended |

Before the pass the steps of case `nc` ended, in the replay, with one wire more selected and
other nets highlighted (the reader's own run: `/home/analog/gbs15/R13/RBv/uf/logs/
chain_nocross.out`, `rq_Ahi_rec.end` against `rq_Ahi_rep.end`). The two logs side by side:
the reader's holds `xschem select_at 290 -450` and `xschem hilight_net_interactive`, mine
`xschem select_at 292.4332361 -446.670973` and `xschem hilight_net_interactive selection`;
every other line is the same. Not measured in the user's form: the code of before the
BATCH without a crosshair (the reader's run is of this copy before the pass).

### Ruling 3 (F3, MEDIUM, made by the item): BUILT, fail safe
No command of the tree does the mode click's work without a mode (`xschem hilight` is
`hilight_net(0)`: other styles than `hilight_net_styled()`), so the two commands took a
word: `xschem hilight_net_interactive selection`, `xschem unhilight_net_interactive
selection` (`net_hilight_interactive()` and its two arms, `src/scheduler.c`). With a net
selected it is the key's work; with none it does nothing: no mode, no line on the status
bar. The click writes that line (`net_hilight_mode_click()`). The plain command, the key's
own, is unchanged. A build of before this pass given a log with the word runs the plain
command (it reads no third word).

Rows: H5 (the reader's c7: the mode, a click on the wire above V1, Escape; the lines given
again on the bench with that wire deleted first: no mode, no highlight, nothing selected;
RED before: the mode on); O-word, on EVERY arm (the two lines with nothing selected: no
mode; with a wire selected: the net highlighted, the wire still selected; RED before). The
same two lines with no display and nothing selected (probe `p2/word_nogui.tcl`, a start with
`--nogui`): nothing on stderr between the probe's marks and no mode at the end
(`logs2/word_nogui_new.out`); the binary of before the pass, given the same two lines,
printed the status bar's error twice (`tclvareval(): error executing .statusbar.10 configure
... invalid command name ".statusbar.10"`) and ended with a mode on
(`logs2/word_nogui_pre.out`). The PLAIN command with nothing selected and no display still
prints that error once and switches the mode on (`logs2/word_nogui_plain.out`): the key's own
road, older, not changed. The third line stays by number (Confirm RB-3); issue 2225's
Limits say what a moved number does.

### Ruling 4 (F8, rows): done
A click held before a typed start: group H of the 2193 suite. Without a crosshair: group C
of the 2225 suite (and every other row of both suites: they run with the stock settings).
G3 says in its name that it pins a limit, and now pins the replay's whole selection (the pin
AND V1), not only that the pin is in it.

### Ruling 5 (F9, F4, F6, papers): done
`doc/claude/TEST_LESSONS.md` (the bullet says which writers write the held line first, that
a session ending on a click leaves it out, and to run such rows without a crosshair);
issue 2225 (the table of lines with the word; Limits rewritten: the place the click read,
what the second and third lines do on a sheet that differs, the key's plain line, the view);
issue 2193 (the click held before the typed line; the competing keys as a limit, item U's);
`doc/claude/specs/select_at.md` (its "effective coordinates" paragraph); this receipt ("Six
of the instrument's ten kinds", Open RB-6, RB-7, RB-8, Gaps, Join).

### Ruling 6 (F10): NOT built
One line in `## Gaps I know of` (the note is taken down on the window current at the entry
of `callback()`).

### Not built, as ruled
F4, F6 with Open RB-6 and RB-7, my F2 / Open RB-8, F7, F11 (item RD's); F5 (item U's).
`log_one_deselected()` is as it was and stays usable from the release and the drag.

### What was run in the pass
Every start behind the guard, one at a time, through `tests/headless/run_suites.sh` on a
private Xvfb (the suites' output: `logs/arm_r*_*.out`; their verdict lines:
`logs2/*.sum`; the order and the clock: `logs2/rp.progress`, `last.progress`,
`fin.progress`). The build: `logs2/make_r1.log`, rc 0, three files compiled, no new warning.

**Red first.** The new rows on the binary of before the pass, `--logdir`
(`logs2/own_pre3_logdir.sum`, `own_pre_logdir.sum`): the 2225 suite 9 FAILED (O-word, H1,
H2, H3, H5, C1, C2, C3, M1; H1 to H3 and M1 for the word on the line), 33 passed (C0 and C4
green, as they must be); the 2193 suite 6 FAILED (H-paste, H-text, H-symbol, H-pin, H-move,
H-failed), 27 passed (H-descend green: the control).

**The own suites after the pass** (`logs2/rO_*.sum`):

| suite | `--logdir` (the log on) | `--nogui` | the display, the log off | `--nogui` with `--logdir` (through `gated_xschem.sh`) |
|---|---|---|---|---|
| `test_log_pickup_and_clicks_2225` | PASS, 42 checks | PASS, 5 checks, 1 `skip:` line | PASS, 5 checks, 1 `skip:` line | ok, 41 checks |
| `test_escape_gives_up_a_started_line_2193` | PASS, 34 checks | PASS, 5 checks, 1 `skip:` line | PASS, 5 checks, 1 `skip:` line | ok, 31 checks |

**The session log's family** (ruling 1): every suite of `tests/headless/` whose name holds
`action_log`, `replay`, `selflog`, `ciw` or `select_at` (20 suites; the list was made by
`ls` and checked against the runs: `logs2/fam_names.txt`), with
`test_actionlog_suppress_gate` and `test_descend_log_absorb`: list A, 22 suites. List B:
the 15 suites of the build's fence (`test_action_pos_2162`,
`test_thing_in_hand_given_up_by_u_2117`, `test_move_given_up_at_quit_and_way_up_2113`,
`test_select_log_1620`, `test_u_gives_up_a_line_or_a_shape_2045`,
`test_click_leaves_nothing_1976`, `test_drag_keeps_selection`, `test_cadence_stretch_move`,
`test_deselect_mode`, `test_pin_at_1724`, `test_ase_terminal_pick_1724`,
`test_netlist_keeps_selection_1923`, `test_cmdmode_descend_0201`,
`test_own_hilight_stays_1918`, `test_walks_leave_window_1916`); with the log on also the 21
suites that only run there (the list `LOGONLY` of `rp_all.sh`); on `--nogui` also the nine
fences (the list `FEN`).

| list | `--logdir` | `--nogui` | the display, the log off |
|---|---|---|---|
| A (22) | 18 PASS (17 in the chain and `test_descend_log_absorb` after its row C5 was turned: 23 checks); not green: 4 | 13 PASS; 7 NORESULT, 2 self-skips | 16 PASS; 5 NORESULT, 1 FAIL |
| B | 36 of 38 PASS; not green: 2 | 23 of 24 PASS or self-skip (3 self-skips: no X); 1 FAIL, MINE (below) | 18 of 18 PASS |

**What is not green, each named.** Every NORESULT and FAIL of list A (the first four lines)
was measured the same, arm by arm, on the binary of before the pass
(`logs2/base_logdir.sum`, `preD_display.sum`, `preN_nogui.sum`); the self-skips are the
suites' own words; the last three lines say for themselves:
- `test_action_log_libmgr`, `test_ciw_autocomplete`, `test_ciw_puts_capture`: NORESULT on
  the three arms (the binary never reports under `run_suites.sh`).
- `test_action_log_dispatch`, `test_ciw`: PASS with the log on, NORESULT on the two other
  arms.
- `test_altf5_ciw`: FAIL with the log on (`un-bound Alt-F5 no longer raises CIW`), NORESULT
  on `--nogui`, PASS on the display with the log off.
- `test_select_at`: PASS with the log on; 5 FAILED on the display with the log off (its
  first red row is `action log open`: it needs the log); NORESULT on `--nogui`.
- `test_calc_refusal_ciw`, `test_selflog_output`: self-skip on `--nogui` (they need X).
- `test_cadence_drag` (not registered), the log on: 2 FAILED, the two rows of Finding F4
  (red on the code before the batch too; not run again on the binary of before the pass).
- `test_context_menu_log` (not registered), the log on: TIMEOUT after 200 s inside the chain
  (Finding F5; what was run after it is there).
- **`test_snprintf_fmt_1608` (registered), `--nogui`: 23 FAILED, 25 passed: a red I MADE**
  (its driver links the real `src/util.c`; ruling 2 above) and repaired with the stub line;
  after the repair PASS, 48 checks, on the three arms (`logs2/rL_*.sum`).

**The smokes and the lists** (`logs2/rp.progress`): `tests/headless/test_action_log.sh` ALL
PASS; `tests/headless/test_action_replay.sh` 1 FAILED (`log missing placed instance`:
Finding F6, older); `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
`/home/analog/gbs15/R13/check_lists.tcl` on the copy: rc 0.

**The text-reading fences after the last edit of a tracked file other than this receipt**
(`--nogui`, `logs2/rF_nogui.sum`): `test_registered_banner_1626` (10 checks),
`test_ase_simchoice_1395` (31), `test_home_isolation` (123), `test_issue_stamp` (102),
`test_no_untitled_litter` (21), `test_startup_quiz` (684): all PASS; `tclsh
tests/headless/issue_stamp.tcl` again: `ISSUE-STAMP: ok (0 problems)`. The own suites were
not edited after their three-arm run above, and the binary is the one they ran on.

**Not run**: the full regression (the driver's).

### Time of the pass
Every time is `date`'s (MST, 11 December 2026). Started 21:54:35. The build 22:01; the red
first runs and the own suites to 22:07; the chain of the family on the three arms 22:07 to
22:27; the fence re-runs, the probe without a display and the measure in the user's form
22:29 to 22:31; the arm-by-arm comparison on the binary of before the pass and the
text-reading fences 22:31 to 22:34; `test_context_menu_log` again to 22:35. The last
reading before this section was written: 22:37:40; what follows it is this section and the
hand-back. On the clock 43 minutes, of which the guard printed 360 s of waits (two of 180 s:
`logs/arm_rA_nogui.out`, `logs/arm_rB_display.out`): about **37 minutes** of the 80.

## The chain's timeout

The driver measured `tests/headless/run_suites.sh --logdir test_ase_run_key_1764
test_context_menu_log` in ONE call: TIMEOUT 2 of 2 in this copy, PASS 2 of 2 in
`/home/analog/g12t` (`/home/analog/gbs15/R13/own/RB_chain.out`), and gave the timeout to
this item. Probes and logs of this pass: `/home/analog/gbs15/R13/RB/ch/`.

### The cause, proved
**Where the suite stands.** The second suite was started through a wrapper that stands for
the binary (`ch/wrap.sh`, `ch/wrap.tcl`: it sources the suite, and at 15 s writes what is on
the screen and exits). The last row printed is `gesture-start (place wire) logs no line`.
The suite is inside its fourth step, the context menu's "load recent" (`ctxpick 9`, which
runs `xschem load {.../xschem_library/examples/nand2.sch}`: the session log's last line).
On its screen is a box with the grab, **`Recover unsaved changes?`** (`tk_messageBox` of
`xschem_recover_backup`, `src/xschem.tcl`), the focus on its Cancel button; behind it the
sheet is open as saved (`ch/a2.dump`). Nobody answers a box in a suite: it waits until the
launcher's timeout.

**What was left behind, and by whom.** Not in the throwaway HOME (it held `.xschem/geometry`,
`op_annot` and `simulations` of the suite before: none of them matters) but in the TREE:
the autosave file **`xschem_library/examples/nand2~.sch`**, beside the tree's own sheet and
newer than it. `.gitignore` hides it: `git status --short` never showed it (`git status
--short --ignored` does, as `!!`). It holds two rectangles, three polygons, two texts
`HELLO` and renamed nets: the edits of **`test_gesture_end_log`**, which loads the tree's
`nand2.sch`, draws on it, and ends with `exit` and no save, the autosave on. That suite
left the file at every run with the log on. `test_ase_run_key_1764` has no part in it.

**Which line of the item's diff: none.** Three measures:
- `test_gesture_end_log` alone, the file removed first: after the run the file is there, on
  this copy's binary AND on the binary of the code before the batch
  (`/home/analog/g12t/src/xschem` through `XSCHEM=`; `ch/ge.sh`: "before 0, after 1" twice).
- With the file there, `test_context_menu_log` ALONE (no suite before it) stands on the
  same box on this copy's binary and on the binary of the code before the batch
  (`ch/a3.dump`, `ch/a4.dump`).
- Why this copy and not `/home/analog/g12t` in the driver's measure: the file in this copy
  was written at 23:59:37 on 11 December, inside the driver's own run of the family with
  the log (`/home/analog/gbs15/R13/own/RB_b.list` holds `test_gesture_end_log`); the family
  was never run in `/home/analog/g12t`, so no such file stood there.
The same in my long chains (Finding F5): `test_gesture_end_log` is the first suite of my
log-only list and `test_context_menu_log` the twentieth, so every long chain ran the one
that leaves the file before the one that waits on it; alone or in a pair the file was not
there. What took the file away between a chain and my later runs alone was not looked
for.

### Product or suite: THE SUITES, both older, both not registered
The box is the product's own question for a sheet with a newer autosave beside it (a
session that ended without a save): a user who reaches that state is asked, which is what
the feature is for. Neither suite relies on anything this item changed. Two faults of
suites, cured in the suites; no line of C, no build in this pass (the binary is the last
pass's).
- `tests/headless/test_gesture_end_log.tcl`: it writes no autosave now (`set
  ::autosave_backup 0` before its load, the line many suites of the folder open with), and a
  last row checks
  that the autosave file beside the tree's sheet is as the suite found it (none written,
  none rewritten).
- `tests/headless/test_context_menu_log.tcl`: `set ::autosave_backup 0` (with it a load
  does not ask), and its load-recent row now opens a COPY of the sheet in the run's own
  log folder with an autosave file planted beside it, newer than the copy: the chain's
  state in one suite, and nothing of the tree is opened. A row more: the sheet was opened
  without a question, as saved, the file left.
**Red first**: the suite as it is now with the one line `set ::autosave_backup 0` taken
out (a scratch copy in my folder, started through the wrapper: `ch/cml_nocure.tcl`,
`ch/c2.dump`): the box `Recover unsaved changes?` on the screen for the planted file, the
suite waiting, the last row printed the same as in the chain. (My first cut of the planted
file was older than the copy, because a copied file keeps its source's time, and the
control PASSED with no box: `ch/c1.dump`; the file's time is set now.)

### What else lies about (found, NOT cured: not this item's road)
Two more autosave files stood in this copy, written during the driver's run of the family
by suites of ITS list (not of mine): `xschem_library/examples/Q1~.sch` (00:01:45) and
`xschem_libs_newsym/SANDBOX/test_hier_descend_etc/schematic/test_hier_descend_etc~.sch`
(23:59:29, eight seconds before `nand2~.sch`; by the list's order the suite before
`test_gesture_end_log` there is `test_fluid_rotate_second_drag_0132`, which opens that
sheet). Which suites wrote them was not measured. Any suite that opens one of those sheets
on a display after them waits on the same box. Copies of the three files are kept in
`ch/litter/`; the three files are removed from this copy (ignored files, in no diff; `git
status --short --ignored` shows no file with `~` now). No registered check sees such a
file: `test_no_untitled_litter` row G1 looks in the startup directory only.

### After the cure
Every start behind the guard, one at a time (`ch/final.progress`; the guard printed no
wait). No build: `src/xschem` is the last pass's (23:37:43).

**The driver's chain, ONE call** (`tests/headless/run_suites.sh --logdir
test_ase_run_key_1764 test_context_menu_log`): PASS and PASS, **3 of 3** (`ch/chain1.out`
to `chain3.out`; load 6.4 to 6.5). The chain of the two suites of the fault in one call
(`test_gesture_end_log test_context_menu_log`): PASS and PASS (`ch/gchain.out`). No file
with `~` beside the examples after any of them.

| suite | `--logdir` | `--nogui` | the display, the log off |
|---|---|---|---|
| `test_log_pickup_and_clicks_2225` | PASS, 48 checks | PASS, 5 checks | PASS, 5 checks |
| `test_escape_gives_up_a_started_line_2193` | PASS, 34 checks | PASS, 5 checks | PASS, 5 checks |
| `test_descend_log_absorb` | PASS, 23 checks | PASS, 23 checks | PASS, 23 checks |
| `test_snprintf_fmt_1608` | PASS, 48 checks | PASS, 48 checks | PASS, 48 checks |
| `test_gesture_end_log` (cured) | PASS | NORESULT | NORESULT |
| `test_context_menu_log` (cured) | PASS | NORESULT | NORESULT |

The two cured suites need the log AND a display, as before: their text of HEAD and their
text of now were started side by side on the two other arms (`ch/oldarms.sh`): without a
display no row and exit 0, both; on a display with the log off one FAIL (`action log
open`) and no row after it, both.

**The family with the log, as before** (`ch/cA_logdir.sum`, `cB_logdir.sum`; the lists of
the last pass): list A with `test_select_at`, 21 suites: 17 PASS; not green, the four of
before the item (`test_altf5_ciw` FAIL, `test_action_log_libmgr`, `test_ciw_autocomplete`,
`test_ciw_puts_capture` NORESULT). List B with the log-only suites, 39 suites: **38 PASS,
`test_context_menu_log` among them, in its old place of the long chain**; not green:
`test_cadence_drag`, 2 FAILED (Finding F4, older). After the family no autosave file lies
in the copy. Fences on `--nogui` after the two suites' edit (`ch/cF_nogui.sum`):
`test_registered_banner_1626` 10, `test_home_isolation` 123, `test_no_untitled_litter` 21,
`test_issue_stamp` 102: all PASS.

### Not done in this pass
Which suites wrote `Q1~.sch` and `test_hier_descend_etc~.sch` (above). What took
`nand2~.sch` away between my chains and my runs alone. Neither cured suite got a deadman
of its own (they do not source `scratch.tcl`), and neither is registered: both as before.
The full regression was not run (the driver's).

### Time of this pass
Every time is `date`'s (MST, 12 December 2026). Started 00:22:51 (the limit: 45 minutes).
The driver's own run of the chain was waited out first (its count read 0 at 00:24:41).
The box seen 00:26; the file and its writer found, on both binaries, 00:27 to 00:29; the
cure and its control 00:30 to 00:31; the closing chain 00:31 to 00:36; the two arms' control
00:36. The last reading before this section was written: 00:36:24. The guard printed no
wait. About **15 minutes** of the 45.

## Last pass

The closing reader's report is `/home/analog/gbs15/driver/verify13_RBc.md` (0 HIGH, 3
MEDIUM, 6 LOW); the driver's rulings on it are `/home/analog/gbs15/R13/rulings13_RB_last.md`.
This pass did what they say. Probes and logs: `/home/analog/gbs15/R13/RB/p3/`,
`/home/analog/gbs15/R13/RB/logs3/` (and `logs/arm_l*_*.out`, the suites' own output).
"Before the pass" below is the binary this copy had when the pass began, kept beside the
new one for the pass (`src/xschem.prelast`, removed at the end). Twelve lines of C in all
(the rulings allowed about 30), comments not counted.

### Ruling 1 (the reader's F3): BUILT. The command's line names the place it was given
`log_action_stash_select_at()` (`src/util.c`, `src/util.h`) takes a last argument: 1 from
the interactive funnel (`select_object()`, `src/select.c`), 0 from the arm `select_at` of
the `xschem` command (`src/scheduler.c`). Only a click is snapped, and only where the
crosshair stands for the pointer; the command's place is written as given. Five lines: the
declaration, the definition, the test, the two calls. A place on the grid gives the line it
gave.

| row (group L of `test_log_pickup_and_clicks_2225`) | the steps | before the pass |
|---|---|---|
| L1 | the crosshair on, the command `xschem select_at 185.3 24.2` (off the grid, on the label l4; its snap point is on R1): l4 is taken and the line is `xschem select_at 185.3 24.2` | RED (the line named the snap point) |
| L2 (the reader's case) | a session with no crosshair (a highlight click on l1, Escape, a click on l4, Delete); its log given again under the crosshair by `source` typed in the Command window; the log THAT session wrote given again: l4 deleted and R1 there, IN highlighted, no mode, nothing selected | RED (the second log named the snap points; given again it deleted R1) |

The place of L1 is not the ruling's own `103.7 52.2`: the command writes its line only when
it finds an object, so the row needs a place off the grid that is ON one.

### Ruling 2 (the reader's F2): (a) BUILT; (b) NOT built
(a) The arm of `net_hilight_interactive()` that finds a net selected writes its line with
the word when it was called with it (`src/scheduler.c`, two lines for one).
(b) The click's third line is the command `xschem select <kind> <n> clear` (written by
`log_one_deselected()`, unchanged). Given again, it writes no line because the `select` arm
of the `xschem` command writes none, with or without `clear`: it is the scripts' own
selection command, and only a line typed ALONE in the Command window is written, by the
window's writer. Its line could be written in fewer than ten lines of C, and it is NOT
built, for a reason the bound does not name: whether a selection command called from a
script or from inside the program writes a line is the question of issue 1620, the user's
by name (`rule 1620` in the ledger: the same line would be written for every caller; the
`select` command is called with `clear` from seven suites and without it from nineteen
places of `src/*.tcl`), and a line for `clear` alone would leave the other half of the same
command (`xschem select instance 3` then `xschem delete` in a sourced script) as it is.
The measure is in issue 2225's Limits; row L3b pins it; it joins item RD's list.

| row | the steps | before the pass |
|---|---|---|
| L3 | a highlight click's lines (log A) given again by the door: the log gains none of them; by a typed `source`: log B holds the click's place as given and `xschem hilight_net_interactive selection`; log B given again on the bench: IN highlighted, no mode; on the bench with the wire deleted first: no mode, no highlight, nothing selected | RED (log B held the plain line; on the changed bench the mode was left on) |
| L3b, A LIMIT, PINNED AS IT IS | log B has two lines, not three, and given again it leaves the wire above V1 selected where the session had nothing selected | green before and after (the limit) |

Without a display (probe `p3/logB_nogui.tcl`, `--nogui` with the log on:
`logs3/logB_nogui_new.out`): log B is `xschem select_at 0 -60`, `xschem
hilight_net_interactive selection`; given again on the bench and on the changed bench:
nothing on stderr between the probe's marks, no mode at either end. The binary of before
the pass (`logs3/logB_nogui_pre.out`): log B holds the plain line; on the changed bench the
highlight mode is on at the end and the status bar's error is on stderr.

### Ruling 3 (the reader's F4): BUILT, five lines
`log_action_noecho()` (`src/util.c`): a held line whose text is the line about to be
written is dropped before the held line is written. Row L4: `xschem select_at 350 0` typed
in the Command window with no click held: RD selected, the line ONCE in the log (RED
before: twice). Row L4b: the same under the crosshair with a place off the grid, `xschem
select_at 185 24` typed (the reader's e2): l4 selected, that ONE line (RED before: the snap
point's line `xschem select_at 190 20` and then the typed line).

### Ruling 4 (the reader's F1): NOT built, as ruled
Ruling 2 of the repair pass stays as built. Issue 2225's Limits carry the reader's measure
(stock settings; a click 3 beside a wire, then Delete; 7 steps in or more; holds to 6 in, 5
out, another window size; the crosshair's form untouched). The open card: Open RB-11 ("a
click's line carries its pick distance"), with the driver's recommendation.

### Ruling 5 (rows and cards): done
- **H5 proves the item now**: it also asks that the click WROTE its second line with the
  word. On the binary of the code before the batch (`/home/analog/g12t/src/xschem`,
  `logs3/l12t_logdir.sum`): RED (the suite there: 33 FAILED, 14 passed).
- Confirm RB-9 (the word `selection`), Confirm RB-10 (the decimals of a stock-settings
  line); Confirm RB-2 made true (it names the word and says the word was added).
- The three stale sentences: Confirm RB-2; ruling 1 of the repair pass (H-failed and
  H-descend read the log's lines, nothing is given again in them); the Gaps bullet about
  what shows on the screen.
- The comment of `snap_to_grid()` (`src/actions.c`) says where a click's line is the snap
  point and where it is not; `doc/claude/specs/select_at.md` has a paragraph for the
  command; issue 2225 has the command's paragraph, the two Limits bullets and the rows L.

### Ruling 6: left, one Gaps line each
The Command window shows the click's line after the typed line; a comment written on a
timer between a click and `e` stops the absorb. Both in `## Gaps I know of`.

### What was run in the last pass
The build: `logs3/make_l1.log`, rc 0, a whole rebuild (`src/util.h` changed), five
warnings, line for line the five of the build pass's whole build (`logs/make2.log`:
`actions.c:659`, `util.c:222`, three in `token.c`), none in a line of this pass. Every start behind the guard, one at a time (`logs3/lp.progress`).

**Red first** (the 2225 suite with the log on, on the binary of before the pass:
`logs3/fpre_logdir.sum`, after the suite's last edit): 5 FAILED (L1, L2, L3, L4, L4b), 43
passed (L3b, the pinned limit, and H5 among them: the word was there before this pass).
After: PASS, 48 checks.

| suite | `--logdir` | `--nogui` | the display, the log off |
|---|---|---|---|
| `test_log_pickup_and_clicks_2225` (after its last edit: `logs3/f_*.sum`) | PASS, 48 checks | PASS, 5 checks, 1 `skip:` line | PASS, 5 checks, 1 `skip:` line |
| `test_escape_gives_up_a_started_line_2193` | PASS, 34 checks | PASS, 5 checks, 1 `skip:` line | PASS, 5 checks, 1 `skip:` line |
| `test_descend_log_absorb` | PASS, 23 checks | PASS, 23 checks | PASS, 23 checks |
| `test_snprintf_fmt_1608` | PASS, 48 checks | PASS, 48 checks | PASS, 48 checks |
| `test_select_at` | PASS | NORESULT (as before the item) | 5 FAILED (it needs the log; the same five rows as before the item) |

The other four rows of the table: `logs3/l5_*.sum`.

**The family with the log on** (`logs3/lA_logdir.sum`, `lB_logdir.sum`; the lists of the
repair pass, with the three suites of the comment writers that the closing reader named:
`test_way_down_while_a_point_runs_2103`, `test_way_down_busy_other_reason_2172`,
`test_save_asks_after_another_tabs_save_2096`): list A without the two suites of the table
above, 20 suites: 16 PASS; not green, the four of before the item (`test_altf5_ciw` FAIL,
`test_action_log_libmgr`, `test_ciw_autocomplete`, `test_ciw_puts_capture` NORESULT). List
B with the suites that only run with the log, 39 suites: 37 PASS (`test_select_log_1620`
34 checks, `test_selflog_grep_guard` 395 and `test_selflog_output` 90 in list A, the three
comment writers 16, 32 and 84); not green: `test_cadence_drag` 2 FAILED (Finding F4,
older) and **`test_context_menu_log` TIMEOUT after 200 s, a FOURTH time, again inside the
long chain and again in the same place of it** (after `test_ase_run_key_1764`; the load was
8 to 9). The closing reader saw it pass 8 of 8 alone and I 10 of 10 outside a chain; every
one of its four runs inside a long chain of mine stalled. So it is not the machine alone:
something a suite earlier in the chain leaves makes it stall. Not looked into in this
pass (Finding F5; the suite is not registered and has no deadman).

**The fences on `--nogui` after the last edit of a tracked file other than this receipt
and the 2225 suite** (`logs3/lF_nogui.sum`): `test_issue_stamp` 102,
`test_home_isolation` 123, `test_startup_quiz` 684, `test_registered_banner_1626` 10 (and
once more after the suite's last edit: `logs3/f_nogui.sum`), `test_ase_simchoice_1395` 31,
`test_no_untitled_litter` 21: all PASS; `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. On the binary of the code before the batch the 2225 suite
with the log: 33 FAILED, 14 passed, H5 among the red (`logs3/l12t_logdir.sum`, run before
row L4b was added).

### Not done in the last pass
Ruling 2 (b) (above). No row for the pane's order (ruling 6 leaves it). The row L2 gives
the second log again under the stock settings only, not under the crosshair as well. The
measure in the user's form was not run again. The full regression was not run (the
driver's).

### Time of the last pass
Every time is `date`'s (MST, 11 December 2026). Started 23:34:33 (the limit: 45 minutes).
The build 23:37; red first and the first green run of the rows 23:39; the chain (five
suites on three arms, the probe without a display, the binary of before the batch, the
family with the log, the fences) 23:40 to 23:49; the closing runs after row L4b 23:49 to
23:50. The last reading before this section was written: 23:50:30; what follows it is this
section and the hand-back. The guard printed no wait. About **17 minutes** of the 45.

## What the user saw, and why (measured FIRST, on the code before the batch)

All of it on the bench of `tests/headless/way_down_fixture_1956.tcl` with the gestures'
settings of `src/cadence_style_rc` (`in_hand_keys_2005.tcl`), the session log on, then the
lines the log gained given again to the bench as saved (`replay_action_log`, the door of
Tools > `Replay action log...`): probes `p/today1.tcl`, `p/today2.tcl`, logs
`logs/today1.out`, `logs/today2.out`.

**The move (card N10, first half). The card's `Today` is right about the fault and narrow
about its reach.** The key `m` with nothing selected, a click on V1, a click 100 to the
left: the log gained `xschem select_at 0 0` and `xschem move_objects -100 0 kissing`. In the
session V1 went with its two wires and the labels l1 and l2 on their far ends. In the replay
V1 and the two wires went and the two labels stayed at (0,-100) and (0,100), off their
wires. EXACTLY the same was measured for V1 selected by a click and then moved with `m`, and
for V1 dragged: the fault is not the pick-up's, it is the line's. The cause, by function:
every one of those doors calls `select_attached_nets()` (it takes the wires on the pins of
what moves and raises `xctx->stretch_select`) and then `move_objects(START)`;
`end_move_copy_logged()` wrote `kissing` from `xctx->connect_by_kissing` and nothing for the
wires taken; the one-shot arm of `xschem move_objects` (`src/scheduler.c`) runs
`select_attached_nets()` only for the word `stretch`. With `stretch` put on the line by hand
(`p/today2.tcl`) the replays of the pick-up and of the selection by hand ended where the
session ended (sheet, selection, highlights), on V1, on R1 (its wire laid again in pieces), on
the block x1 (labels standing on its pins) and on a wire.

**The four clicks (card N10, second half), with the session's end and the replay's:**

| the click | the log gained | session ends with | replay ends with |
|---|---|---|---|
| V1 and R1 selected, Alt click on V1 | nothing for it | R1 selected | V1 and R1 selected |
| the same in the deselect mode | nothing for it | R1 selected | V1 and R1 selected |
| the net highlight mode, a click on the wire above V1 | `xschem select_at 0 -60` and nothing else | net IN highlighted, nothing selected | no highlight, the wire selected |
| a click on the lower pin of R1 (pin selection on) | nothing for it | the pin selected | nothing of it |

The card's "write no line" is exact for three; the highlight click wrote ONE line, the
`select_at` of the wire it selects for a moment (`net_hilight_mode_click()` calls
`select_object()`, which notes it), and that line alone made the replay worse than no line.
A trap of the measure itself: a click's `xschem select_at` waits in a one-line holding area
(`log_action_stash_select_at()`, `src/util.c`) until the next line is written, so the first
probe read each click's line at the head of the NEXT case; the probes and the suites write a
mark line before they read (`doc/claude/TEST_LESSONS.md`, section 1, the new bullet).

**Escape (card P 2193, thing three).** RD clicked, Ctrl-c, `xschem paste` typed in the Command
window, Escape: the log held `xschem select_at 350 0`, `xschem copy`, `xschem paste`; the
replay ended with the copy on the pointer. The same for `xschem place_text`, `xschem
place_symbol colib/blk.sym`, Edit > `Paste` (rows E of the suite, red before). The card's
`Today` is right.

## What is built

**Issue 2225, the move.** `end_move_copy_logged()` writes the word `stretch` after `kissing`
on the line of a move whose door took the wires and started the move in one step:
`xschem move_objects -100 0 kissing stretch`. Two things are asked before the END: the move's
own note, `xctx->move_took_wires` (new; the window's), and the engine's mark
`xctx->stretch_select`. The note is set to what the door did at the seven places of
`src/callback.c` that call `select_attached_nets()` and `move_objects(START)` in one step:

| door | function | measured (row) |
|---|---|---|
| the click that picks an object up after the Cadence `m` (the card) | `check_menu_start_commands()`, `MENUSTARTMOVE` arm | P1 to P4, P12, M1 |
| `m` with a selection, Cadence keys | `handle_key_press()`, `case 'm'` | P5, P6 |
| the plain drag, Cadence keys | `handle_button_press()` | P7 (sheet) |
| `m` with a selection, other profile, `enable_stretch` on | `handle_key_press()`, `case 'm'` | P11 |
| the stretch drag, other profile | `handle_button_press()` | P13 |
| Ctrl-m, other profile, `infix_interface` on | `handle_key_press()`, `case 'm'` | P14 |
| Ctrl-Shift-M, other profile, `infix_interface` on | `handle_key_press()`, `case 'M'` | P15 |

It is taken down in `end_move_copy_logged()` and, for a move given up, at the next press or
key that finds no move under way (`callback()`). The reader of the line is unchanged: the
one-shot arm of `xschem move_objects` has always taken `stretch`.

**Why not the engine's mark alone** (my first cut, taken back before any hand-back): nothing
takes `xctx->stretch_select` down when a stretch move that waited for its click is given up,
and the other profile's `m` with `enable_stretch` raises it with nothing selected and then
picks the object up WITHOUT its wires. With the mark alone both moves' lines carried
`stretch` and the replay took wires the session had left (probe `p/today3.tcl`, case a: the
replay lost 40 units of wire). Rows P16 and P17 hold it: red on the mark-only build
(`logs/2225_CONTROL_markonly_logdir.out`), green on the build handed back.

**Issue 2225, the four clicks** (the command a script has for what the click did):
- the Alt click and the click of the deselect mode (`unselect_at_mouse_pos()`):
  `xschem select instance|wire|text <n> clear`, `xschem select rect|line|poly|arc <layer> <n>
  clear` (`log_one_deselected()`), only for an object that WAS selected;
- the deselect mode on a selected pin (`deselect_mode_click()`): `xschem select pin <inst>
  <pin> clear`;
- the net highlight and unhighlight modes (`net_hilight_mode_click()`): after the click's
  own `xschem select_at`, `xschem hilight_net_interactive` (or `unhilight_net_interactive`:
  the line of the key with a net selected, which does the same work and keeps the
  selection), then `log_one_deselected()` for the object the click lets go again;
- a click that takes a pin, plain or with Shift (`handle_button_release()`): `xschem select
  pin <inst> <pin>`.

**Issue 2193.** `escape_terminal()` asks, before the abort, whether a paste, a text, a symbol
or a pin is in hand and its start is a line of the log (`hand_start_in_log()`, the rule `u`
has had since issue 2117), and after the abort, when the thing is gone, writes `xschem
abort_operation 1`. Nothing of what Escape does is changed: `escape_do()` and
`abort_operation()` are untouched.

## The rows, and how each was seen red

Both suites were run against the binary of `/home/analog/g12t` through
`XSCHEM=/home/analog/g12t/src/xschem tests/headless/run_suites.sh --logdir <suite>`: at the
first cut (`logs/2225_BEFORE_logdir.out`, `logs/2193_BEFORE_logdir.out`) and again in their
last form, at the end (`logs/arm_BF_logdir.out`).

`test_log_pickup_and_clicks_2225` on the code before, in its LAST form (35 rows,
`logs/arm_BF_logdir.out`, 20:53): **23 red, 12 green**. Red: P1, P2, P3, P5, P6, P7, P11,
P12, P13, P14, P15 (the move), A1, A2, D1, D2, H1, H2, H3, G1, G2, G3, M1, T1. Green (the
controls and the fixture): P-older, P-word, P4 (a wire), P8 (Shift-M), P9 (the copy), P10 (the
pick-up given up), P16, P17, A3 (no line for a click that takes nothing off), H4 (the key 9
with a wire selected), E1, E2. P16 and P17 are green there by their nature (the code before
wrote no such word at all); they were seen RED on the mark-only build of my first cut
(above). The first run against the code before (29 rows, 17 red, 10 green) is
`logs/2225_BEFORE_logdir.out`.

`test_escape_gives_up_a_started_line_2193` on the code before, in its LAST form (27 rows,
the same file): **14 red, 13 green**. Red: E-paste, E-text, E-symbol, E-pin, E-deselects,
E-then, E-two, E-sourced, E-menu, Z1, Z5, Z7, T1, T2. Green: O1 to O3, the four K rows, Z2,
Z3, Z4, Z6, E1, E2 (a log of before, a thing taken by its key, `u`, nothing in hand: what
must not change).

What the rows compare ("the replay ends where the session ended"): every device with its
place and turn, every wire by its ends, the WHOLE selection (a device by name, a wire by its
ends, a pin by device and number), the highlighted nets, and what is in hand or which mode is
on (2225); the same with the texts' count, without the highlights (2193). Row M1 is the
card's own measure on the suite's bench: forty mixed actions (clicks, Shift clicks, pick-ups
after `m`, Alt clicks, deselect mode clicks, net highlight clicks, clicks that take a pin),
87 lines, 6 moves, the session ending with 18 wires: the replay ends where the session ended.

## What was run, on which arm, and what it said

Every start went through `tests/headless/run_suites.sh [--nogui|--logdir] <suite>` or
`tests/headless/gated_xschem.sh`, with `env -u DISPLAY AUDIT_DISPLAY=private`, one suite at a
time behind the guard (`/home/analog/gbs15/R13/RB/run_arm.sh`), niced. The outputs are in
`/home/analog/gbs15/R13/RB/logs/`. The full regression was not run (the driver's).

**Builds** (serial `make -C src`): `make1.log` rc 0; `make2.log` (the whole rebuild after the
field in `src/xschem.h`) rc 0, with the older warnings of `actions.c`, `util.c`, `token.c` and
none of mine; `make3_control.log` (the mark-only control) rc 0; `make4.log` (the line restored) rc 0;
`make5.log` (the build handed back: `callback.c` again, for one comment) rc 0.

**Before the cure** (the binary of `/home/analog/g12t`, `--logdir`): the two own suites, above;
`test_cadence_drag` (2 red, F4); `test_context_menu_log` alone (PASS).

**The build of that hour, first pass** (`arm_L2_logdir.out`, `--logdir`, 17:56 to 18:03 on 11
December, before the hold): PASS for both own suites (34 and 22 checks at that cut),
`test_action_pos_2162` (99), `test_thing_in_hand_given_up_by_u_2117` (36), `test_select_at`,
`test_move_given_up_at_quit_and_way_up_2113` (238), `test_gesture_end_log`,
`test_paste_at_log`, `test_rotmove_drop_log`, `test_selflog_grep_guard` (395),
`test_sympin_drop_log`, `test_drag_abort_backup_1716` (114),
`test_no_at_a_save_writes_autosave_2098` (38), `test_dblclick_connected_grow` (193),
`test_select_log_1620` (34), `test_selflog_output` (90), `test_actionlog_suppress_gate`,
`test_replay_door_1619` (65), `test_add_wire_label` (223), `test_drag_keeps_selection` (14),
`test_second_door_form_up_2166` (33), `test_perform_action_wire_cut`,
`test_cadence_stretch_move`, `test_click_leaves_nothing_1976` (63),
`test_u_gives_up_a_line_or_a_shape_2045` (185), `test_issue_stamp` (102),
`test_home_isolation` (123). Not green there: `test_cadence_drag` (2 red, the same two as on
the code before: F4), `test_context_menu_log` (TIMEOUT after 200 s: F5), `test_startup_quiz`
(1 red, MINE: row A9, my topic's name was 29 characters where the budget is 28; renamed to
`Session log: moves, clicks` and run again, below).

**The last pass, after the hold** (one chain, `/home/analog/gbs15/R13/RB/all.sh`, from 20:47 on
11 December; its progress in `logs/all.progress`, each stage's output in
`logs/arm_<tag>_<arm>.out`). It began with the build (`make5.log`, rc 0: `callback.c` again,
for the one comment), so every line below is of the binary handed back.

| what | arm | verdict |
|---|---|---|
| `test_log_pickup_and_clicks_2225` | `--logdir` | PASS, 35 checks |
| | `--nogui` | PASS, 4 checks, one `skip:` (the rows that read the log) |
| | display, log off | PASS, 4 checks, the same `skip:` |
| | `--nogui --logdir` (`gated_xschem.sh`) | 34 checks ok; `skip:` T1 (a second tab needs a display) |
| `test_escape_gives_up_a_started_line_2193` | `--logdir` | PASS, 27 checks |
| | `--nogui` | PASS, 5 checks, one `skip:` |
| | display, log off | PASS, 5 checks, the same `skip:` |
| | `--nogui --logdir` (`gated_xschem.sh`) | 24 checks ok; `skip:` E-menu, T1 T2 (a display) |
| both, on the code BEFORE (`g12t`), last form | `--logdir` | 2225: 23 red, 12 green; 2193: 14 red, 13 green (below) |
| `test_startup_quiz` | `--logdir`, display, `--nogui` | PASS 769, PASS 769, PASS 684 |
| `test_no_untitled_litter` | `--logdir`, display, `--nogui` | PASS 21 on each (its `skip:` G1 needs the full regression) |
| `test_issue_stamp`, `test_home_isolation` | `--nogui` (and the stamp on the display) | PASS 102, PASS 123 |
| `test_ase_saved_results_1705`, `test_registered_banner_1626`, `test_ase_simchoice_1395`, `test_fluid_capture_1817`, `test_snprintf_fmt_1608`, `test_selflog_grep_guard` | `--nogui` | PASS 79, 10, 31, (no count), 48, 391 |
| `test_action_pos_2162` | `--nogui`, display | PASS 86, PASS 97 |
| `test_thing_in_hand_given_up_by_u_2117` | `--nogui`, display | PASS 2, PASS 2 (its rows read the log: 36 on `--logdir`, first pass) |
| `test_move_given_up_at_quit_and_way_up_2113` | `--nogui`, display | PASS 203, PASS 231 |
| `test_select_log_1620`, `test_replay_door_1619`, `test_u_gives_up_a_line_or_a_shape_2045` | `--nogui`, display | PASS 31, 63, 166; PASS 34, 65, 166 |
| `test_cadence_stretch_move`, `test_drag_keeps_selection`, `test_rotmove_drop_log`, `test_click_leaves_nothing_1976` | display | PASS (14 and 63 where counted) |
| `test_deselect_mode`, `test_hover_highlight`, `test_pin_at_1724`, `test_ase_terminal_pick_1724`, `test_netlist_keeps_selection_1923`, `test_cmdmode_descend_0201`, `test_apply_hilight_log`, `test_own_hilight_stays_1918`, `test_walks_leave_window_1916` | `--logdir` | PASS 18, (no count), 97, 272, 159, 130, (no count), 75, 212 |
| the same nine and `test_placement_wire_gate` | `--nogui` | PASS 9, NORESULT, 97, 272, 146, SKIP, SKIP, 72, 151, PASS 189 |
| `tclsh tests/headless/issue_stamp.tcl` | | `ISSUE-STAMP: ok (0 problems)` |
| `check_lists.tcl` | | `hcases` 479, `dcases` 444, no double entry, both ends in place |

Not green in the last pass, each with its reason; NONE is a registered suite, none is mine:
- `test_select_at`: NORESULT on `--nogui`, 5 FAILED on the display arm with the log off. Its
  own header says so ("Without the flag the FIRST check reds and SA5/SA6b/SA7b/SA8b fall with
  it -- 5 FAILED, for want of a log"); it PASSes with `--logdir` (first pass). Not in
  `tests/run_regression.tcl`.
- `test_gesture_end_log`: NORESULT on the display arm with the log off (its header: "Run
  under X with --pipe and --logdir"); PASS with `--logdir` (first pass). Not registered.
- `test_cadence_drag`: 2 FAILED on the display arm, the same two rows as with `--logdir` and
  as on the code before (F4). Not registered.
- `test_hover_highlight` on `--nogui`: NORESULT (a display suite, registered in `dcases`
  alone; PASS on `--logdir`). `test_cmdmode_descend_0201`, `test_apply_hilight_log` on
  `--nogui` and `test_placement_wire_gate` on `--logdir`: they skip themselves whole on the
  arm they do not run on, and say so.
- `sh tests/headless/test_action_replay.sh` (the two-process record and replay smoke, by
  hand, not registered): 11 ok, 1 FAILED, `log missing placed instance` (F6, older, read not
  run on the code before). Its two rows about the replay are green: `replayed state matches
  recorded state`, `replayed schematic file is byte-identical`.

**The `skip:` lines** of the last pass were read, all of them (`/usr/bin/grep '| skip:'
logs/arm_*.out`): every one names an arm (no display: nothing is outlined, no tab, no
menu; the session log off: the rows that read it), and `test_no_untitled_litter`'s G1
names the full regression. None names a thing of this item that did not run on SOME arm: the
rows of both own suites that read the log ran with `--logdir`; the two-tab rows and E-menu
ran there too (it has a display).

**The card's own measure, in the user's form** (`/home/analog/gbs15/R13/RB/uf/chain.sh`, the
instrument the first batch's second reader found the card with, 20:54 to 20:55): the user's
start line `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/
tb_bandgap.sch --norecent` typed from the root of a scratch copy of the workarea, a copy of
the settings folder the driver prepared for the tenth round as HOME, a private display of
1366x768 with a window manager, `--logdir`. Forty actions by events at places where the
arrow and the crosshair stand on different things, then a FRESH start on a fresh copy of the
sheet and the recorded log given to `replay_action_log_run`; the two ends are compared as
files (selection, every wire, every device with its place, highlights, the modified mark,
the level).

**Six of the instrument's ten kinds of action were run, not all ten.** The instrument has
`click b3c dbl dragmove alt mclick desel hi shiftclick b3s`; this measure ran `click alt
mclick desel hi shiftclick` (the kinds the card names) and left out FOUR: the two
right-button selects (`b3c`, `b3s`), the double click (`dbl`) and the drag (`dragmove`). So
"ends where the session ended" below is true of those six kinds. With all ten the second
reader measured on this copy: the sheet and the highlights are the session's, the SELECTION
is not (Ctrl and Shift with the right button add the object and its connected nets, and the
log holds a plain click's line: its F4, older). The four kinds left out are item RD's.

| build | the forty actions | the log gained | the replay |
|---|---|---|---|
| this copy | clicks, Shift clicks, Alt clicks, deselect mode clicks, highlight mode clicks, pick-ups after `m` | 37 lines: 19 `select_at`, 7 `move_objects` (all 7 with `stretch`), 7 of the new `xschem select` lines (`... clear` of the Alt, deselect and highlight clicks; `select pin` of clicks that took a pin), 4 `hilight_net_interactive` | **ends where the session ended** |
| this copy | forty pick-ups after `m` | 67 lines: 38 `move_objects` (all 38 with `stretch`) | **ends where the session ended** |
| the code before | the first forty | 28 lines, no `stretch`, none of the new `xschem select` lines | does NOT end where the session ended |
| the code before | the forty pick-ups | 66 lines, no `stretch` | does NOT end where the session ended |

Each start left the bench file as it was, no backup file in the scratch workarea, and the
tree's `git status` as before (the probe's own closing line); the scratch homes are removed.
Outputs: `/home/analog/gbs15/R13/RB/uf/logs/`, verdicts `logs/all_uf_chain.out`.

**`test_context_menu_log`** (F5): on this copy 2 TIMEOUT (the two first-pass batches, 17:5x
and 18:0x, with other people's runs on the machine) and 7 PASS (alone at 17:46; after
`test_select_log_1620` as in the batches, 20:55; five in a row, 20:56); on the code before 2
PASS (alone; in the same pair).

## The states beside the item, and what each did

- **No display** (`--nogui --logdir`, by `gated_xschem.sh`): both suites green (34 and 24
  rows; the rows that need a display say `skip:`: the menu and the tabs). The lines are written with no display; the
  pane's copy is not (`log_action_echo()` returns without one).
- **A log written before**: runs as it did (rows P-older, O1).
- **The new lines met with nothing to act on**: `xschem abort_operation 1` with nothing in
  hand takes nothing away and keeps the selection (O3).
- **Other things selected** when the thing is given up, two things in a row, a second and a
  third Escape, `u` in place of Escape, the copy put down first, a wire being drawn: rows Z1
  to Z6, E-then.
- **A busy window** (a form up, `xschem set semaphore 2`): Escape is refused, the thing stays,
  no line; the next Escape writes it (Z7).
- **`escape_deselects` on**: the same line, the same end (E-deselects).
- **One typed line of two commands, a typed `source`** (COMMON.md, point 98): the line gives
  up the copy alone (E-two, E-sourced).
- **A move given up** (Escape) and then a move of another kind: no `stretch` on the second
  (P10, P16).
- **A move turned on the way**: P12.
- **Two tabs** (rows T, on a display with the log on): a move under way in tab 1, a click
  and Escape in a second tab, back in tab 1 the click that puts it down: the move was still
  under way and its line carries `stretch` (2225 T1: the note `move_took_wires` is a field
  of the window's own record). A copy asked in the Command window in hand in one tab and a
  copy by its keys in hand in the other: each Escape answers for its own tab, one line in
  all (2193 T1, T2, both ways round). A second WINDOW (not a tab) was not driven; the record
  is the same one.
- **One level down, a read-only sheet, the autosave**: not driven: no line of this item reads
  or writes the sheet, the level or a file; a read-only sheet refuses the move before any of
  these lines (`readonly_block()`).
- **Undo**: not changed by a line of the log; the replay's steps are the commands' own.

## What changed that nobody asked for (against the code before the batch)

- The Command window's pane shows the new lines as it shows every line of the log: one line
  for an Alt click, a deselect click or a pin click, three for a highlight click (its
  `select_at` was shown before, one action late). The card asks for the lines; the noise of
  lines in the pane is the question of `rule 1620` and stands beside this.
- The lines of a drag and of `m` with a selection carry `stretch` too (the card names the
  pick-up): Confirm RB-1.
- Nothing else: no key, no click, no menu does anything it did not do. With the session log
  off (`--nolog`) nothing of this item is written; what still runs is the note's assignments
  and one read in `escape_terminal()` (`hand_start_in_log()`).

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/WIRING.md
 M doc/claude/issues/2117-a-thing-in-hand-given-up-by-u-is-a-comment-in-the-session-log-unless-its-start-is-a-line-there.md
 M doc/claude/issues/2162-the-hover-outline-and-a-press-use-one-position-the-one-the-crosshair-shows.md
 M doc/claude/specs/action_logging.md
 M doc/claude/specs/deselect_one_mode.md
 M doc/claude/specs/select_at.md
 M src/actions.c
 M src/callback.c
 M src/scheduler.c
 M src/select.c
 M src/startup_quiz_bank.tcl
 M src/util.c
 M src/util.h
 M src/xschem.h
 M tests/headless/test_context_menu_log.tcl
 M tests/headless/test_descend_log_absorb.tcl
 M tests/headless/test_gesture_end_log.tcl
 M tests/headless/test_snprintf_fmt_1608.tcl
 M tests/headless/test_thing_in_hand_given_up_by_u_2117.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2193-escape-of-a-thing-whose-start-is-a-line-of-the-session-log-writes-the-line-that-gives-it-up.md
?? doc/claude/issues/2225-the-session-log-writes-a-move-with-its-wires-and-four-kinds-of-click-write-their-line.md
?? doc/claude/left_1915_batch/receipts/R12-RB-fix.md
?? tests/headless/test_escape_gives_up_a_started_line_2193.tcl
?? tests/headless/test_log_pickup_and_clicks_2225.tcl
```

Nothing else: no file of a run, no `untitled*.sch`, no log is left in the copy (read with `git
status --short` after the last run of the repair pass: 21 lines, the 16 of the build and
the five that the pass added: `doc/claude/specs/select_at.md`, `src/scheduler.c`,
`src/util.c`, `tests/headless/test_descend_log_absorb.tcl`,
`tests/headless/test_snprintf_fmt_1608.tcl`). The binary of before the pass that was kept
beside the new one (`src/xschem.prerepair`) is removed. After the last pass: 24 lines, the
three more are `src/actions.c` (a comment), `src/select.c`, `src/util.h`; the binary kept
for that pass (`src/xschem.prelast`) is removed. After the pass "The chain's timeout": 26
lines, the two more are `tests/headless/test_context_menu_log.tcl` and
`tests/headless/test_gesture_end_log.tcl`.

## Join

- **NB** (`/home/analog/g13nb`: `draw_hover()`, the release that keeps only the clicked
  object) also changes `src/callback.c`. My hunks that sit in functions NB may touch:
  `handle_button_release()`: two single lines inside the block `if(xctx->pin_pending) {`
  (after `xctx->ui_state |= SELECTION;` in the Shift arm and in the plain arm; grep
  `log_action("xschem select pin %d %d", pn, pc);`: it must show TWO lines, both inside that
  block); `handle_button_press()`: `xctx->move_took_wires = 1;` before the
  `move_objects(START,0,0,0);` that follows `select_attached_nets(); /* nets that land on
  selected instance pins follow */`, and `xctx->move_took_wires = stretch ? 1 : 0;` as the
  first line of the last `else {` of the non-Cadence drag (the one commented `/* else it is a
  normal move */`); `callback()`: three lines right after the `hand_start_event();` line. If
  NB's release learns to take objects off the selection (the release that keeps only the
  clicked object), each object it lets go has no line: `log_one_deselected()` is there for it,
  and row M1 of my suite does not press that road.
- **U** (`/home/analog/g13u`, after this hand-back: `abort_operation()`, `abort_shape_draw()`):
  `escape_terminal()` reads the hand bits and `hand_start_in_log()` BEFORE it calls
  `escape_do()` and writes AFTER it, only when the bits are gone. If U changes what Escape
  gives up or in which order, the line still follows the outcome. If U gives a thing in hand
  up at a NEW place that is not `escape_terminal()`, that place writes no line. Rows E and Z of
  `test_escape_gives_up_a_started_line_2193` are the fence for U's work. **U takes the second
  reader's F5** (a competing key, `leave_merge_for()`, gives up a typed paste or text with no
  line: the replay ends with the thing on the pointer); issue 2193's Limits say so. The line
  is `abort_operation(0)` in a replay: if U changes what that gives up or its order, every
  log that holds the line changes with it (rows E-then, Z6, O3).
- **NB after the repair pass (ruling 2).** NB's release of issue 2224 finds its object at
  `action_pos()` and calls `select_object(xctx->mousex, xctx->mousey, SELECTED, 0, &sel)`:
  the line is written from the pointer handed in. Before the repair pass that line was the
  SNAP point in every case, so with no crosshair the session kept the arrow's object and the
  replay another one, or none. Now `log_action_stash_select_at()` snaps only where the
  crosshair stands for the pointer: without one the line is the arrow's place, which is
  where NB found the object; with one it is the snap point, which is `action_pos()` there.
  So NB's open card O4 closes with this, and NB needs no line of its own for it. The join's
  row: NB's row of issue 2224 read at the END OF A REPLAY without a crosshair (the same
  object kept); not written here (NB's suite is NB's).
- **After the last pass.** `log_action_stash_select_at()` has a fifth argument (1 a click,
  0 the command); its two callers are `select_object()` and the `select_at` arm, and no
  other place of this copy calls it (grep `log_action_stash_select_at(` in the joined
  tree: a third caller must say which it is). NB's release calls `select_object()`, which says 1:
  nothing changes for NB. `src/util.h` changed: a whole rebuild.
- **RA** (`/home/analog/g13ra`, the replay door in `src/xschem.tcl`) and **RC** (the form
  lines by name, N23): the lines of the four clicks name objects by NUMBER, as the forms'
  lines do. If RC's "by name where the number fails" is to reach `xschem select instance <n>
  clear`, that is one more reader; nothing here needs it.
- `tests/run_regression.tcl`: two lines in each list, before `test_no_untitled_litter`.
  `src/startup_quiz_bank.tcl`: three entries before `startup_quiz::add
  descend-command-says-why-when-busy`; the proofs quote lines of `src/callback.c` that are
  this item's alone.
- `src/xschem.h`: one field after `drag_sel_restore` (a whole rebuild).
- The port to the other tree: `end_move_copy_logged()` is the one function; that tree's own
  doors that call `select_attached_nets()` and the START in one step need the note set (grep
  `select_attached_nets()` in its `callback.c`).

## Decisions that are the user's

### Confirm RB-1 (issue 2225): the word `stretch` is written for every move that took its wires in one step, not for the pick-up alone
The card names the pick-up after `m`. Measured, the same line and the same wrong replay came
from `m` with a selection and from the drag, and the cause is one line of one function.
Built for the seven doors of the table above, each with a row. The alternative: the pick-up
alone (then a drag and a move of a hand-made selection still replay without their labels).

### Confirm RB-2 (issue 2225): a click of the net highlight mode writes three lines
`xschem select_at <place>`, `xschem hilight_net_interactive selection`, `xschem select
<kind> <n> clear`: the click's three parts. The first and the third are commands that
existed; the second is the key's command with a word the repair pass ADDED to it
(`selection`: Confirm RB-9). The alternative the brief allowed: a comment line (then a
replay has no highlight, and the `select_at` that was written before had to go).

### Confirm RB-3 (issue 2225, Open 3): the lines of the clicks name objects by number
`xschem select instance 0 clear`. As the forms' lines do; exact on a sheet built the same
way. The alternative: a device by its name (reads better; takes the first of two devices
with one name).

### Confirm RB-4 (issue 2193): the line is `xschem abort_operation 1`
The `1` keeps the selection, which is what Escape did with a thing in hand; met by a replay
with nothing in hand it takes nothing away. The alternative: `xschem abort_operation` (it
drops the selection when nothing is in hand).

### Confirm RB-5 (issue 2193): a pin being placed is under the rule too
The card names a paste, a text and a symbol; `u`'s rule (issue 2117) names a pin as well, and
`xschem add_sch_pin -place` typed, then Escape, was measured the same (row E-pin). Built.

### Open RB-6 (issue 2225, Open 1): a plain click on a pin lets go of what was selected before it, and that has no line
The pin's line gives the pin again; given again after other things were selected, the log
ends with the pin AND those things selected (row G3). A click on the empty sheet has no line
either (probe `p/today3.tcl`, case k). Whether a line lets a selection go is the question of
issue 1620, the user's by name (`rule 1620`): nothing of it is built. Options: leave it; write
the line that lets a selection go.
Measured by the second reader (its c2c): V1 and R1 selected, a plain click on R1's pin,
Delete: the session deletes NOTHING, the replay deletes V1 and R1. Item RD's now.

### Open RB-7 (issue 2225, Open 2): after a drag of an object that was not selected the replay has another selection
Finding F1. Measured by the second reader (its f1b): R1 selected, V1 dragged, Delete: the
session deletes R1, the replay deletes V1. The drag of an object that was not selected is
the commonest gesture of the Cadence keys, so a Delete after it in a replay takes ANOTHER
device than the session's. Item RD's now.

### Open RB-8 (issue 2193, Open 3): a text or a symbol asked in the Command window and then put down is in the log twice
Finding F2 (the second reader's f2: two texts for one, one on the pointer; the same on the
code before). Item RD's now.

### Confirm RB-9 (issue 2225, the repair pass): two commands took the word `selection`
`xschem hilight_net_interactive selection` and `xschem unhilight_net_interactive
selection`: the key's work on a selected net, and NOTHING when no net is selected (the
plain commands, the keys 9 and 8, switch the mode on then). It is the second line of a
highlight click, and since the last pass the command called with the word writes its line
with the word. New syntax of two commands; no key, menu or form uses it. The alternative:
a new command of its own name for the line (the same work, one more name in the list).

### Confirm RB-10 (issue 2225, the repair pass): with the stock settings a click's line carries the arrow's place with its decimals
`xschem select_at 0.1825485279 -0.1871528745` for a click on a device at the origin, in the
log and in the Command window's pane, where the line was `xschem select_at 0 0`. With the
crosshair standing for the pointer (the Cadence settings, the user's) the lines are byte
for byte what they were. It is what cured a highlight click and a click with Delete given
again onto another object (rows C1 to C3); it reverses the older choice of
`doc/claude/specs/select_at.md` ("never the raw mouse double") for those settings. The
alternative is Open RB-11.

### Open RB-11 (issue 2225, Limits; the closing reader's F1; NOT built): a click's line carries its pick distance
With the stock settings a click BESIDE a wire is written at the arrow's place; given again
in a view zoomed in 7 steps or more the place is outside the wire's pick distance and finds
nothing (a click 3 beside a wire, then Delete: the replay deletes nothing; before the
repair pass the snapped line lay on the wire and found it at any zoom). It holds up to 6
steps in, 5 out and at another window size; devices are found by their box; the crosshair's
form is untouched. Options: (a) leave it, a Limits line (as now); (b) the line carries the
pick distance of the session's view, so a replay finds what the click found at any zoom
(the driver's recommendation: build, third batch); (c) the closing reader's: write the snap
point where it finds the SAME object as the arrow's place, the arrow's place only where it
does not (most lines are then what they were, without decimals).

## COMMON.md point 76: what was searched before a choice was built

`/usr/bin/grep -rlE "THE RULING IS STILL THE USER'S|leave .* for me" doc/claude/issues/`
crossed with the words `action log`, `session log`, `replay`, `select_at`, `unselect_all`,
`abort_operation`, `deselect`, `hilight_net_interactive`, `pin select`: four files (0664,
0807, 0860, 2146), none on this ground. The owed queue was read from its folder
(`~/.claude/xschem_owed/rule/`, read only; `sh tests/headless/owed.sh show` printed nothing
through a pipe here): `rule 1619` (the replay door: its wording, and whether it runs into
the current session), `rule 1620` (a logged `xschem unselect_all` for internal callers: noise
in the Command window against replay fidelity), `rule 2045`, `rule 2117`, `rule 2162` (those
three are the rounds' own issues). Kept: no line `xschem unselect_all` is added or taken
away (Open RB-6, and the first thing of card 2193); nothing of the replay door is changed.
`/home/analog/gbs15/R13/work/kept_check.md` (N10: clear; P 2193: NEAR 2117 Open 1) and
`confirm_check.md` (both clear) were read first.

## Gaps I know of

- **A second window (not a tab) was not driven by me**; the second reader drove it (its W1:
  a move under way in the main window, a whole move, an Alt click and Escape in a second
  window, back: the line carries `stretch`). The two-tab rows prove what is there today and
  were not seen red by a build that breaks them (T1 of each suite is red on the code before
  for want of the line, not for the tab).
- **A stretch move that waits for its click** (Ctrl-m, Ctrl-Shift-M with `infix_interface`
  off; `xschem move_objects stretch` typed): written as before, without the word; its replay
  was not measured (issue 2225, Limits).
- **The highlight click's three lines lean on the click's `select_at`** (made true in the
  repair pass). Its place is the place the click READ: the snap point with the crosshair,
  the arrow's own place without (before the repair pass the line held the snap point in both
  cases, and my sentence here said otherwise: the second reader's F2). On ANOTHER sheet,
  where that place finds another net, the replay highlights that one, and my third line
  clears a number that may not be the selected one; where it finds nothing the second line
  does nothing (the word `selection`; before the repair pass it switched the mode on: F3).
- **The key 9 with a net selected writes the plain line** (`xschem hilight_net_interactive`,
  the core's own, older): given again where nothing is selected at that moment it switches
  the mode on. Not changed: it is the key's line, not the click's.
- **The double click's line** (`xschem select_grow_connected <x> <y>`) is written by its own
  writer, not by the holding area: whether it names the place the double click read where no
  crosshair stands for the pointer was not looked at.
- **The note `move_took_wires` is taken down on the window current at the entry of
  `callback()`** (the three lines stand before `handle_window_switching()`), not on the
  event's own window, and in the Cadence profile every plain click on an object sets it and
  leaves it up (the release without motion ends in `move_objects(ABORT)`, outside
  `end_move_copy_logged()`). The word also needs the engine's mark, which that ABORT takes
  down, so no wrong line was made (the second reader's F10: its cases s1 to s4, and W1 in a
  second window). Not built (the driver's ruling 6).
- **Entering the highlight mode with its key and leaving it with Escape write no line** (as
  before; the core's own comment: the start of a gesture is not logged). A log that ends
  INSIDE the mode replays to the same highlights with the mode off. The rows enter the mode
  with the command the key is bound to (`bind .drw <Key-9> {xschem hilight_net_interactive}`,
  `src/cadence_style_rc`), which is the key's own road.
- **The colours of the highlights** are not compared by the rows (the names of the
  highlighted nets are).
- Rows P11, P13, P14, P15 (the other profile) compare the SHEET, not the selection.
- The look cards: none written. What of this item shows on the screen is in the Command
  window's pane: the new lines of the clicks; since the repair pass a click's line with
  its decimals under the stock settings (Confirm RB-10) and the click's line shown AFTER
  the typed line that followed it (next bullet); the cards of the receipt are confirm and
  open cards.
- **The Command window shows the click's line after the typed line; the log has it
  before** (the closing reader's F5; made by the repair pass's ruling 1; left by ruling).
  A click on V1, `xschem paste` typed: the pane reads `> xschem paste`, then `xschem
  select_at ...`; after a line that fails: the typed line, its error, then the click's
  line (the reader's measure, `k1.tcl`, `k7.tcl`; the window shows a typed line itself,
  and the held click is written when the window's writer writes that line into the log).
  Nothing of the click is shown twice. Before the pass the click's line came later still
  (at the next action).
- **A comment written on a timer between a click and `e` stops the absorb** (the closing
  reader's F7; left by ruling): a click on a block, a report line of the Waveforms window's
  census (`xschem log_action -noecho {#= ...}`), the key `e`: the log holds `xschem
  select_at ...` and `xschem descend -inst x1` where it held the descend's line alone.
  Given again: the same end. Rows that ask for "no `select_at` line" after a click and a
  descend (H-descend; C1 of `test_descend_log_absorb`) lean on no such comment falling
  between.
- **The third line of a highlight click is not in a second log** (ruling 2 (b) of the last
  pass, not built: issue 2225's Limits; row L3b pins it; item RD's list).

## Findings

### F1 (medium; older; NOT built): after a drag of an object that was not selected, the replay ends with another selection than the session
With the Cadence keys a drag of an object that was not selected ends with what was selected
BEFORE the press selected again (nothing, or the earlier selection: `drag_sel_restore_now()`
in `end_move_copy_logged()`). The log holds `xschem select_at <place>` (which replaces the
selection) and the move's line, and nothing for the restore. Measured (`p/today2.tcl` case
A+, `p/today3.tcl` case j): V1 dragged with nothing selected: the session ends with nothing
selected, the replay with V1 selected; with R1 selected before the drag: the session ends
with R1 selected, the replay with V1. The next key of the log (Delete, `m`, `q`) then acts on
another object. The SHEET of the drag is right since this item. Cure, small where nothing was
selected before the press: after the restore, `log_one_deselected()` for the dragged object;
where something was selected, one `xschem select ...` line per object of the earlier
selection (or the question of `rule 1620`). Card Open RB-7; row P7 compares the sheet only
and says why.

### F2 (medium; older; NOT built; found on this item's road): a text or a symbol asked in the Command window and then put down replays as one more and one in hand
`xschem place_text` typed, the text put down with a click: the log holds `xschem place_text`
and `xschem text 620 -280 0 0 hello {} 0.4 1`. Given again: the first line takes a text in
hand, the second makes the text: the replay ends with TWO texts where the session has one,
the second on the pointer. The same for `xschem place_symbol colib/blk.sym` (the replay: x2
AND x3, one on the pointer). A paste asked there and put down replays right (`p/today3.tcl`,
cases b, c, d). Cure, small: the drop of a thing whose start is a line writes the line that
puts the thing in hand down in place of the coordinate form (the rule of issue 2193 at the
drop's three arms of `end_move_copy_logged()`). Card Open RB-8.

### F3 (low; older; the engine's, NOT changed): the mark of "a move with its wires" outlives a stretch move that was given up before its click
`xctx->stretch_select` is raised by `select_attached_nets()` and taken down only by a move's
END or ABORT and by `clear_schematic()`. Ctrl-m (it waits for its click with
`infix_interface` off) and Escape leave it up; the END of the NEXT move, whatever its kind,
runs the passes of a move with wires (measured: Shift-M on R1 by 40 up then cut R1's wire in
two at the pin's new place, `p/today3.tcl` case a). The other profile's `m` with
`enable_stretch` on and nothing selected raises it too and then picks the object up without
its wires. The session log no longer follows the mark alone (rows P16, P17); what the END
does there is unchanged. Cure: take the mark down where a waiting move is given up (the
Escape road: item U's ground).

### F4 (low; older; a suite, not registered): `test_cadence_drag` has two red rows with the session log on
`Ctrl+drag leaves wires behind (detached)` and `non-cadence plain drag leaves wires behind
(enable_stretch=0 stock)` are red under `run_suites.sh --logdir` on the code before the
batch too (`logs/cadence_drag_BEFORE_logdir.out`) and after. The suite is not in
`tests/run_regression.tcl`. Not looked into.

### F5 (low; not reproduced; a suite, not registered): `test_context_menu_log` timed out twice in my first-pass batches
`run_suites.sh --logdir test_context_menu_log` ended `TIMEOUT (after 200s)` in both batches
of the first pass (17:5x and 18:0x on 11 December, while other people's runs were on the
machine) and passed every other time: 7 times on this copy (alone; right after
`test_select_log_1620`, as in the batches; five in a row) and twice on the code before
(alone; in the same pair). The suite takes a few seconds, so the two were stalls, not
slowness. No line of this item is written on its road (read: it fires a right-button
release with a stubbed menu, and sources its own log). It has no deadman of its own (it does
not source `scratch.tcl`). Not in `tests/run_regression.tcl`. Not looked into further.
**The repair pass, a third time**: TIMEOUT inside the pass's chain with the log on (22:1x,
after `test_ase_run_key_1764`; the machine's load was between 10 and 14). After it, on the
new binary: PASS twice alone, and PASS once more in the chain's order with its own output
kept (`rp_cml.sh`, `logs2/cml_own.out`: every row `ok`). So: each of its three runs inside
a LONG chain of mine on this copy stalled (chains of 25, 30 and 38 suites with the log on:
`logs/arm_L_logdir.out`, `arm_L2_logdir.out`, `arm_rB_logdir.out`), and none of its ten
runs alone or after one other suite did; on the code before the batch it ran twice, both
in a pair, both green, and never inside a long chain. Not reproduced, so its cause is not
known, and that the item is its cause is not excluded. `run_suites.sh` keeps nothing of a
run that timed out, so no stalled run's last row was read. Read, not measured: its last row
sources its own log, whose line `xschem load {...}` is the kind of line that can wait in a
form; the stalled row is not known.
**CLOSED in the pass "The chain's timeout"**: the cause is an autosave file that
`test_gesture_end_log` left beside the tree's `nand2.sch`; `test_context_menu_log` waited
on the box `Recover unsaved changes?`. Older, both suites', not the item's; both cured.
What follows is the record of how it looked before the cause was known.
**The last pass, a fourth time**: TIMEOUT again inside the chain of the family with the log
(39 suites, `logs/arm_lB_logdir.out`), in the same place (after `test_ase_run_key_1764`),
at a load of 8 to 9; the closing reader saw 8 of 8 pass alone. Four of four inside a long
chain of mine, none of 18 outside one: it follows the chain. What an earlier suite of the
chain leaves behind was not looked for.

### F6 (low; older; a smoke, not registered): `tests/headless/test_action_replay.sh` has one red row
`FAIL: log missing placed instance`: the smoke greps the log for `^xschem instance
{lab_pin.sym} ` and the line is written without braces (`log_placed_instance()` in
`src/callback.c` writes it through `Tcl_Merge`, which braces a word only where it must;
issue 0048). Read, not run on the code before (the script starts its own tree's binary and
I do not write in that tree); no line of this item is on that road. Its rows about the
replay itself are green (`replayed state matches recorded state`, `replayed schematic file
is byte-identical`).

## What the driver must decide

1. Confirm RB-1: `stretch` on every move that took its wires in one step (seven doors), not
   the pick-up alone.
2. F1 / Open RB-7 (medium, older): the selection after a drag in a replay; cure small, not on
   the card.
3. F2 / Open RB-8 (medium, older): a typed `place_text` / `place_symbol` put down replays as
   one more and one in hand; cure small, not on the card.
4. The field `move_took_wires` in `src/xschem.h` (a whole rebuild at the join; NB and U touch
   `src/callback.c` too: `## Join` names the landmarks).
5. Nothing of F3 to F6 needs a decision for this item (older, low; F4 to F6 are suites that no
   list registers). They are written down so that the next reader does not find them again.

After the repair pass (points 2 and 3 above are item RD's now, by the rulings):

6. Ruling 2 changed what `xschem select_at` writes where NO crosshair stands for the
   pointer: the place as given, no longer snapped (with the crosshair: byte for byte as
   before). A click's line there now carries the arrow's own place with its decimals
   (`xschem select_at 292.4332361 -446.670973`). One registered row of another suite was
   turned for it (`test_descend_log_absorb` C5) and `doc/claude/specs/select_at.md` says it.
   The port to the other tree carries the same turn.
7. Ruling 3 added a word to two commands of the `xschem` command (`hilight_net_interactive
   selection`, `unhilight_net_interactive selection`). A log written by this build and
   given to a build of before the pass runs the plain command there (the mode is switched
   on where nothing is selected: what F3 was).
8. `test_snprintf_fmt_1608` (registered) carries one stub line more: any item of the batch
   that makes `src/util.c` name a function of another file needs its stub there too.
9. `test_context_menu_log` (not registered): a third TIMEOUT inside a long chain of mine,
   never alone (Finding F5). Not reproduced; whether somebody looks is the driver's. A
   FOURTH in the last pass, in the same place of the chain, at a load of 8 to 9: four of
   four inside a long chain, none of 18 outside one (the closing reader's 8 and my 10). It
   follows the chain, not the machine. **Closed** (`## The chain's timeout`): an autosave
   file that `test_gesture_end_log` left beside the tree's `nand2.sch`; both suites cured.
10. The join with NB: its open card O4 closes with ruling 2 (`## Join`); the join's row is
    not written here.

After the last pass:

11. Ruling 2 (b) is NOT built though its line fits in ten lines of C: a line written by the
    `select` command of `xschem` for every caller is the question of `rule 1620` (the
    user's by name). The measure is pinned (row L3b) and in issue 2225's Limits; item RD's
    list. If the driver rules that `clear` alone may write its line, it is about eight
    lines in the `select` arm of `src/scheduler.c`, and row L3b turns with it.
12. `log_action_stash_select_at()` has one argument more (`src/util.h`: a whole rebuild at
    the join). Any other item's caller of it must say 1 (a click) or 0 (a command).
13. Three cards for the page: Confirm RB-9 (the word `selection`), Confirm RB-10 (the
    decimals of a stock-settings line), Open RB-11 (a click's line carries its pick
    distance; the driver's recommendation: build, third batch).
14. The port to the other tree carries: the argument, the two-line arm of
    `net_hilight_interactive()`, the five lines of `log_action_noecho()`, rows L.

After the pass "The chain's timeout":

15. The timeout was not the item's code: two older suites, neither registered. Any tree
    where `test_gesture_end_log` ran with the log on before this cure may still hold
    `xschem_library/examples/nand2~.sch` (ignored by git): `git status --short --ignored |
    /usr/bin/grep '~'` shows it; while it lies there a start that opens that sheet on a
    display waits on the box.
16. Two more such files were written during the driver's family run by suites of its list
    (`Q1~.sch`, `test_hier_descend_etc~.sch`): their writers are not found; no registered
    check looks for an autosave file beside a sheet of the tree. An item for the list, if
    the driver wants one: a T1 row that fails on any file with `~` in the tree's libraries
    after a run.
17. I removed three ignored files from this copy (the three autosave files; copies in
    `/home/analog/gbs15/R13/RB/ch/litter/`) and two kept test homes of my own probe runs
    from `/tmp` (`xschem-test-home.1519677.*`, `xschem-test-home.1535336.*`, made by my
    runs with `XSCHEM_TEST_KEEP_HOME=1`).

## About my own runs

- **No `kill`, `pkill` or `killall`.** Three background runs of mine were ended with TaskStop
  (below); every start carried its own `timeout` (the launchers' 200 s a suite, 400 s for a
  probe).
- **One process tree at a time, each start behind the guard.** Twice I came near breaking
  it and did not: (1) I queued the run of the pair `test_select_log_1620`,
  `test_context_menu_log` on the code before while the wrapper of the batch before it was
  still alive at the guard for its last suite; when the hold came both sat at the guard, so I
  ended the batch's wrapper with TaskStop (its last suite, `test_no_untitled_litter`, was run
  later). (2) My last pass was queued behind that pair with a wait of one hour for it; the
  hold outlasted the hour and the pass went to the guard beside the pair. Before the hold was
  lifted I ended the pair and every queued chain with TaskStop and queued ONE chain
  (`/home/analog/gbs15/R13/RB/all.sh`) that does the build and every run in order. Nothing
  of mine ran while the hold stood, and no two starts of mine ran at once.
- **A read of other people's processes, once.** A `ps` with a pattern too wide showed two
  runs of other sessions by name (their command lines, nothing else). I read nothing of
  them and narrowed every later `ps` to my own paths (`gbs15/R13/RB`, `g13rb`).
- **The binary of the code before the batch** (`/home/analog/g12t/src/xschem`) was started on
  THIS copy's suites through `XSCHEM=`; nothing was written in that tree.
- **A control build that was taken back**: for rows P16 and P17 I built once with the line of
  my first cut (the engine's mark alone), saw the two rows red, restored the line and built
  again (`make3_control.log`, `make4.log`); the copy holds the restored line (`int stretch =
  !is_copy && xctx->move_took_wires && xctx->stretch_select;`).
- **A red I made and repaired**: `test_startup_quiz` row A9 (my topic's name, one character
  too long).
- **A harness refusal**: a `sleep 40; ...` of mine was refused by the tool; waits were done
  with bounded loops on a condition after that.
- **Scripts left in my folder that ran nothing**: `final.sh`, `final2.sh`, `after.sh`,
  `third.sh` (the chains ended before the hold was lifted; `all.sh` did their work).
  `logs/final.progress` holds one line of the first of them.
- No sub-agent. No commit, no stash, no reset. Nothing written outside
  `/home/analog/g13rb` and `/home/analog/gbs15/R13/RB/`. The owed ledger was read from its
  folder only. The environment was never printed.

In the repair pass:

- **No `kill`, `pkill` or `killall`, and no TaskStop was needed.** Every start behind the
  guard with its own `timeout`; one chain at a time (`rp_all.sh`, then `rp_last.sh`, then
  `rp_fin.sh`, then `rp_cml.sh`, each started after the tool's notice that the one before
  had ended; a `ps` narrowed to my own paths was read before the second and after the
  last: nothing of mine was left). Waits were that notice or one bounded read of a progress
  file; never `tail --pid`.
- **The binary of before the pass was kept beside the new one** (`src/xschem.prerepair`, an
  untracked copy made before the build, for the red-first runs and the arm-by-arm
  comparison of what is not green) and removed at the end.
- **A red I made and repaired**: `test_snprintf_fmt_1608` on `--nogui` (above); found by the
  pass's own fence run, not by reading.
- **Two rows of mine written wrong at first, before any verdict was taken from them**: the
  rows C first stood beside a wire after a zoom (the pick radius of a wire shrinks with the
  zoom: the click found nothing), and row C4 first stood at a wire's end (the click with the
  crosshair started a wire). Both now stand on a label, which is found by its box.
- **My chain of the user's-form measure had a wrong word in its record line** (`ONOB` for
  `ONOBJ=1`, and the no-crosshair switch on the replay only); read and repaired before it
  was started.
- **The second reader's folder** (`/home/analog/gbs15/R13/RBv/`) was read and its
  instrument copied; nothing was written or run there. `/home/analog/g13nb` was neither
  written nor run in.
- **In the last pass**: no `kill`, no TaskStop; every start behind the guard with its
  `timeout`, one at a time (the build, two foreground runs of the 2225 suite, the chain
  `lp_all.sh`, then the closing runs); the binary of before the pass kept as
  `src/xschem.prelast` and removed at the end; the binary of the code before the batch
  (`/home/analog/g12t/src/xschem`) started once on this copy's 2225 suite through
  `XSCHEM=`, nothing written there; the closing reader's folder read only. **One `ps` of
  mine was too wide again**: looking for a left-over of my chain I listed the programs of
  this user by NAME and age only (no command line), which shows that other sessions run
  `xschem`, `Xvfb` and `ngspice`; nothing more was read and nothing of theirs was touched.
  Every other `ps` was narrowed to my own two paths.
- **In the pass "The chain's timeout"**: no `kill`, no TaskStop, no build; every start
  behind the guard with its `timeout`, one at a time; the driver's own chain was waited out
  before my first start. The stalled suite was never left to its 200 s: the wrapper ends
  it at 15 s with exit 97 (`exec`, one process, so nothing is orphaned). The binary of the
  code before the batch was started on this copy's suites through `XSCHEM=` /`CML_BIN=`;
  nothing was written in that tree. Two things outside my two folders, both my own runs'
  products: the two kept test homes in `/tmp` (read, then removed). A first cut of my
  wrapper wrote its own output into its dump in a loop (a `puts` it had renamed); repaired
  before the second run.
- The user's-form measure copies the workarea folder `sky130A` of this copy into a scratch
  home in my folder for each start and removes it after (the second reader's `start.sh`,
  copied); nothing of it is left (`uf/home.*` is gone).

## Time

Every time is `date`'s (MST, 11 December 2026).

- Started 17:16:15.
- 17:16:15 to 18:02:40 (the time of the hold file): 46 min 25 s on the clock, of which the
  guard printed 540 s of waits (120 + 180 + 60 + 120 + 60): **37 min** of work.
- The hold, 18:02:40 to 20:47 (2 h 44 min; the coordinator said about 20:45 and that the
  wait does not count): nothing was started. Written meanwhile: the rows E-pin,
  E-deselects, E-then and the two-tab rows T of both suites, the stale sentence of
  `doc/claude/specs/deselect_one_mode.md` and its twin comment in `src/callback.c`, the
  receipt, the chain scripts. The chain's one wait at the guard (3120 s) lies inside the
  hold.
- 20:47 to 21:02: the last pass (the build, every run of the table above, the rehearsal in
  the user's form), the last three-arm run of the own suites after the last edit of their
  text, the text-reading fences once more, the receipt: **15 min**. No wait at the guard was
  printed after the hold.
- In all about **52 minutes** of the 130.
- The repair pass (21:54:35 to 22:38, about 37 minutes of its 80): `## Repair pass`, "Time of
  the pass".
- The last pass (23:34:33 to 23:51, about 17 minutes of its 45): `## Last pass`, "Time of the
  last pass".
- The chain's timeout (12 December, 00:22:51 to 00:38, about 15 minutes of its 45): `## The
  chain's timeout`, "Time of this pass".
