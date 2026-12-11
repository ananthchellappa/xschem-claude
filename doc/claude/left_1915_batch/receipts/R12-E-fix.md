# Twelfth round, item E, part 1: the autosave file at `xschem exit` without a display, and a refusal's line in the status line (issues 2173, 2174)

Built in the linked worktree `/home/analog/g12e` on the round's base `5482231da`, 11 December
2026 (05:13 to 06:00 by `date`), by one builder; not committed. Probes, logs and the rehearsal:
`/home/analog/gbs15/R12/E/` (`probe/`, `logs/`, `reh/`). The code before the round:
`/home/analog/g11z` (its `tests/headless/gated_xschem.sh`, started from my folder, with my
probes and with the suite files of my copy: nothing was written in that tree).

Both numbers are used: 2173 and 2174. `NUMBERING.md` is not edited.

## Procs and C functions changed or added (full names, for the join)

`src/scheduler.c`
- `statusmsg()`: where it writes the window's record (`xctx->statusmsg_text`) it now also
  sets `xctx->statusmsg_refusal = 0` (the one-line `if` became a block of two statements).
- `statusmsg_refusal_mark()` (new), `statusmsg_refusal_down()` (new), the static
  `statusmsg_refusal_cause()` (new): one block right above `wire_line_is_line()`, after
  `statusmsg_front_paint()`. The rule of issue 2174 is in the comment over them.
- `xschem_cmds_s()`, the `statusmsg` branch: a block for `statusmsg -down <cause>` right
  after the branch's `if(!xctx)` line; the option `-refusal <cause>` read right after
  `-hold`; one line `if(said) statusmsg_refusal_mark(refusal);` before `xctx = here;`.
- `xschem_cmds_e()`, the `exit` branch, the arm of the tabs, the last tab, not
  `closewindow`: a comment and one `if` (two assignments) right before `clear_schematic(0, 0);`
  (issue 2173). The arm of the interface without tabs is NOT changed.

`src/save.c` (two statements; see `## Join`)
- `write_backup()`: one statement after `if(ok) xctx->backup_said_path[0] = '\0';`.
- `carry_check()`: one statement after its last `descend_set_error(code, NULL, brief, 1);`.

`src/actions.c`
- `set_modify()`: one statement in the block `if(!held && (mod == 0 || mod == 2))`, after
  `xctx->backup_ahead = 0;`.

`src/xschem.h`: the field `statusmsg_refusal` in `Xschem_ctx` (after `statusmsg_text`); three
`#define STATUSMSG_REFUSAL_*` and two `extern` lines before the one of `statusmsg_owed_show()`.

`src/xschem.tcl`
- `autosave_failed_say`: its hold line became `xschem statusmsg -hold -refusal autosave [...]`.
- `descend_busy_say`: its hold line became `xschem statusmsg -hold -refusal busy $brief`.
  Its words, its log line and `descend_busy_words` are NOT changed.
- `descend_refused_field_say` (new): above the comment of `descend_sure_refusal`, after
  `descend_refusal_brief`.
- `newwin_refused_first`, `newwin_descend_failed`, `hi_descend_newwin` (the doors into a new
  tab or window): in each, the ONE call `xschem::field_say <brief>` that says the way down's
  short form again became `descend_refused_field_say <brief> $why`. Nothing else in them.

`src/ase.tcl`
- `ase::campaign_live_end`: one statement between `dict unset campaign_live $tok` and
  `return $e`: `if {![dict size $campaign_live]} { catch {xschem statusmsg -down busy} }`.

NOT changed: `statusmsg_hold()`, `statusmsg_hold_clear()`, `statusmsg_held()`,
`statusmsg_owed_show()`, `statusmsg_front_paint()`, `descend_set_error()`, `descend_speak()`,
the C `descend_busy_say()`, `autosave_failed_short`, `autosave_failed_words`,
`autosave_failed_tab_way`, `descend_busy_words`, `save_readonly_say`, `save_readonly_clear`,
`xschem::field_say`, `quit_xschem`, `close_schematic_window`, `close_schematic_entry`,
`clear_schematic()`, `drop_owned_backup()`, `backup_keep_above()`, `backup_drop_would_unlink()`,
`ask_drop_unsaved()`, `window_close_refused()`, `way_up_carried_say()`, `write_backup_leaving()`,
`beside_close()`, `part_is_ours()`, `save_name_holds_it()`.

`src/startup_quiz_bank.tcl`: two questions (below). `tests/run_regression.tcl`: two lines in
`hcases` and two in `dcases`, before `test_no_untitled_litter`. Two new suites, two new issue
files, a dated note in the issue files 1978 (Limits), 2099 (Open 4) and 2103 (Open 3), and one
bullet in `doc/claude/TEST_LESSONS.md` (section 4: a row that reads the status line after a
step selects with `fast`).

## Join

**`src/save.c` (items A, F, G and Z change it too).** Mine are two added statements and
nothing in `beside_close()`, `part_is_ours()`, `save_name_holds_it()`:

1. `write_backup()`, right after the line
   `if(ok) xctx->backup_said_path[0] = '\0'; /* issue 1992: what was said for this file is over */`:
   a comment of two lines and
   `if(ok) statusmsg_refusal_down(STATUSMSG_REFUSAL_AUTOSAVE | STATUSMSG_REFUSAL_DOWN);`
2. `carry_check()`, right after `descend_set_error(code, NULL, brief, 1);` near its end:
   `statusmsg_refusal_mark(STATUSMSG_REFUSAL_DOWN); /* issue 2174: ... */`

If another item moves either anchor line, the statement goes with it: (1) belongs where a
write of the autosave file is known to have worked, (2) right after the status line was
given the way down's refusal.

**A new call across C files (COMMON point 87).** `src/save.c` and `src/actions.c` now call
`statusmsg_refusal_down()` and `statusmsg_refusal_mark()` of `src/scheduler.c`. The suites
that name those files (`test_snprintf_fmt_1608`, `test_empty_value_swallows_token_0183`,
`test_rdw_window_1245`, `test_ev_precision_bound_1606`) ran: none links `save.c` or
`actions.c` against stubs (verdicts under `## What was run`).

**Item D (the doors into a new tab and the way down; it starts after this hand-back).** The
procs of the doors I changed: `newwin_refused_first`, `newwin_descend_failed`,
`hi_descend_newwin` (one call each, as above), `descend_busy_say` (its hold line), and the new
`descend_refused_field_say`. Nothing of mine reads the WORDS: the take-down goes by a mark of
the window, not by the text, so D may reword `descend_busy_words` and the door's sentences
freely. Two rules for D:
- a place that says the short form of one of `descend_carry_check()`'s three refusals
  (`unsaved-not-carried`, `autosave-write-failed`, `foreign-autosave-file`) in the status
  line says it through `descend_refused_field_say <brief> <why>`;
- a new refusal held from Tcl whose cause ends with an event:
  `xschem statusmsg -hold -refusal <autosave|down|busy> <text>`. Any other
  `xschem statusmsg ...` takes the mark off, which is the rule ("a newer line stays").
- THE CAUSE WORDS (ruling R2 of the second reading; `## Last pass`). Three, one word each:
  `autosave` (the autosave file could not be written; ends at a write of that file that
  worked and at a sheet that holds nothing unsaved), `down` (a way down refused for what the
  sheet holds; the same two events end it), `busy` (a way down pressed while a campaign or a
  point of one runs; ends at `ase::campaign_live_end`, by `xschem statusmsg -down busy`).
  Any other word, after `-refusal` or after `-down`, is a Tcl error: `xschem statusmsg:
  unknown cause "<word>": must be autosave, down or busy`. D's callers that `catch` the
  command would hide a mistyped word; a refusal D adds with a NEW cause needs a new bit
  (`STATUSMSG_REFUSAL_*`, `src/xschem.h`), its word in `statusmsg_refusal_cause()` and the
  event that ends it. `-hold -refusal <cause> -win <tab> <text>` keeps the mark until the
  tab comes in front and after (`statusmsg_owed_show()`); `-down` reads one cause word.
Row `E2174-D8` of my suite presses `newwin_refused_first {} Descend`; rows `E2174-B*` stand
in for `::ase::campaign_under_way` and call the product's `descend_busy_say` through
`xschem descend`: if D changes the short forms, the constants `D_FILE`, `B_POINT`, `B_CAMP`
at the top of `tests/headless/test_refusal_line_comes_down_2174.tcl` take the new words.

**Item S (batch 2, the words around two tabs).** `autosave_failed_say` keeps its words; only
its hold line gained `-refusal autosave`. Row `E2174-T1` quotes `Autosave file is read-only:
save in the other tab and Reload here, or close it and Save here.` (the constant `T_FILE`).

**Item C (a quit line met by a replay).** Nothing of this item writes or changes a line of
the session log; the `exit` branch logs what it logged.

**`src/ase.tcl`.** One statement in `ase::campaign_live_end` (above). A suite that stands in
for that proc loses the take-down of the busy line and nothing else.

**The quiz bank.** `exit-without-display-keeps-autosave-file` (topic `Scripts`, now four of
six) stands right after `quit-xschem-in-script-without-display`;
`refusal-line-comes-down-when-cause-gone` (a new topic, `Refusals in the status line`: the
topics `Status line` and `Autosave` are full) stands right before `typed-load-asks-save-file`.
Both are multiple choice, so the share of false true/false statements is as it was. Each
proof quotes lines that are mine alone.

**Stamps.** 2173 and 2174 name the round's base (`tree=5482231da`), to be named anew at the
landing as in the earlier rounds. I did not touch the stamp lines of 2099 and 2103: their
`open=` counts each drop by one when this lands (Open 4 of 2099 and Open 3 of 2103 are
built; each carries a dated note).

**Older look cards (COMMON point 90).** Searched, read only,
`/home/analog/opx_spike/rulings_1915/try_cards{8,9,10,11,12}.json` for the three refusals'
lines. They are quoted by `look-an-edit-in-a-second-tab-beside-a-read-only-autosave-file-names-the-two-ways-of-two-tabs`
and `look-a-way-down-pressed-while-a-point-is-run-again-says-the-true-reason` (12),
`look-the-refusal-comes-before-already-open-at-the-three-doors-then-both-cures` (11) and
`look-autosave-sentence-names-its-cause-and-the-new-tab-refusal-names-the-file` (10); each
quotes the line where it is SAID. In `try_cards9.json` no step reads such a line as still
standing after its cause ended; I did not read the steps of 10, 11 and 12 one by one for
that: a step there that follows a cure (File > Save, the file made writable and an edit) and
then reads the status line now reads an empty line. The rehearser should read those four.

## What is built

**Issue 2173 (card `without-a-display-xschem-exit-in-the-last-tab-removes-the-autosave-file`,
`keep`).** Today, measured on `/home/analog/g11z` (`probe/p1.tcl`, `logs/p1_before_*.log`):
without a display, the tabs on, `xschem exit` in the last tab with the bench edited clears the
sheet to `untitled.sch`, asks nothing, and `tb~.sch` is gone; `quit_xschem force` ends xschem
and leaves `tb~.sch`. The card holds. One word of it does not: "or window". With the tabs
off the plain `xschem exit` does nothing there (the box cannot come up: issue 0363, open);
only `xschem exit force` clears and removes.

Built: in the tabs' arm of the `exit` branch, at the last tab, when there is no display, no
`force` and the window holds unsaved edits (`hierarchy_modified()`), the window gives up its
claim on the autosave file (`xctx->backup_owned`, `xctx->backup_line_of`) right before
`clear_schematic(0, 0)`. The clear then removes nothing (`drop_owned_backup()` finds no
claim), as `backup_keep_above()` already does for a sheet above. The sheet is cleared as
before; the file stays byte for byte. Nothing is said (`quit_xschem force` says nothing).
`xschem exit force` is as it was: it is the form the doors use after their question
(`close_schematic_window`), so a discard that was answered still removes the file (issue
1980, ruling 10).

**Issue 2174 (card `a-held-line-of-the-status-line-stays-after-its-cause-is-gone`,
`take-down`).** Today, measured on `/home/analog/g11z` (the suite's rows, below, and the
user's form, `reh/logs/e2174d_1366_o.txt`): the three lines stand after their cause is gone.
The card holds.

Built: ONE rule in two C functions. Who holds such a line says whose it is
(`statusmsg_refusal_mark()`; from Tcl `xschem statusmsg -hold -refusal <cause> <text>`): the
mark is the window's own (`xctx->statusmsg_refusal`), and `statusmsg()` takes it off whenever
it writes the window's record, so the mark means "the line still held is that refusal's".
The event that ends the cause calls `statusmsg_refusal_down(<causes>)`: an empty line, only
where the mark stands.

| the refusal (who holds it) | cause | the events that take it down |
|---|---|---|
| an edit whose autosave file was not written (`autosave_failed_say`) | `autosave` | a write of the autosave file that worked (`write_backup()`); the sheet holds nothing unsaved (`set_modify()` with 0 or 2: a save, a reload, a load, a clear) |
| the way down refused for what the sheet holds (`carry_check()`; the same short form said again by a door: `descend_refused_field_say`) | `down` | the same two (the way down that is made writes the file first) |
| the way down pressed while a campaign or a point runs (`descend_busy_say`) | `busy` | the campaign or the point has ended (`ase::campaign_live_end`, when nothing is under way any more): every window and tab |

A tab that is not in view has its record blanked alone (the main window's one label is the
front tab's: issues 2011, 2079); a window of its own has its own label. The answer of the
command under way is kept (the Tcl result is put back around the label's write).

## Rows and how each was seen red

Each suite file of my copy was run by the UNREPAIRED build (`/home/analog/g11z`'s
`gated_xschem.sh --script <my suite file>`, `probe/run_s.sh`), then by mine.

`tests/headless/test_exit_without_display_keeps_autosave_2173.tcl` (12 rows without a
display, 2 on a display):
- RED before, without a display (`logs/s2173_before_nogui.log`): `E2173-W1` (the file gone:
  `{0 {} untitled.sch 0 {} 0 1 1}`), `W2` (`nofile`), `W3`, `W4` (one level down, the block's
  file gone), `W5` (the block's file gone, the bench's kept).
- Green before and after (what is as it was): `W6` (`xschem exit force` removes), `W7`
  (Ctrl-w's road answered No removes), `W8` (nothing unsaved), `W9` (the autosave off),
  `W10` (a tab that is not the last), `W11`, `W12` (the tabs off, the box answered by a
  stand-in: OK removes, Cancel leaves), `E2173-D1`, `D2` (on a display: asked; OK removes,
  Cancel leaves).

`tests/headless/test_refusal_line_comes_down_2174.tcl` (20 rows, the same on both arms):
- RED before on BOTH arms (`logs/s2174_before_nogui.log`, `s2174_before_gui.log`): `E2174-A1`
  (a save), `A2` (the next write that works), `A5` (two tabs: this tab's own write), `T1`
  (two tabs on one bench, the line that speaks of the other tab, a save), `D1` (the way
  down made), `D2` (a save), `D3` (the next write), `D5` (the autosave off, then on),
  `D8` (a door refused first), `B1` (a point), `B2` (a campaign), `B4` (the campaign's tab
  not in view). Each read the refusal's own line where the row expects an empty one.
- Green before and after (guards): `A3`, `D4` (while the cause holds the line stays, and
  the next press says it again), `A4`, `D6`, `B3` (a newer line stays), `D7` (another
  refusal of the way down is not touched), `E1`, `E2` (nothing left beside the fixture).
- A control for `D8` (`probe/p5.tcl`, `logs/p5_control_D8.log`): with
  `descend_refused_field_say` stood in for by the old call, the repaired build is red at
  `D8` alone.

A read-only file does not stop a privileged user: the suite of issue 2174 tries one first
and, where it can be written, names the rows of its groups A, T and D in one `skip:` line
and runs group B alone.

The rows do not rest on the machine's pace: their selections are `fast` (a plain selection
writes its readout into the status line once a held line's time is over:
`probe/p4.tcl`), nothing waits, nothing polls.

## What changed that nobody asked for

Measured against `/home/analog/g11z`:
- `xschem statusmsg -down <word>` and `xschem statusmsg -hold -refusal <word> <text>` are
  read as the new forms. Before, the first wrote the text `-down`, the second the text
  `-refusal`. No caller in `src/` or `tests/` used either (grep).
- The line of a way down's refusal and of the autosave refusal comes down at EVERY moment
  the sheet holds nothing unsaved (a reload, another sheet loaded, a clear,
  `xschem set_modify 0`), not only at a save: `probe/p8.tcl`. Confirm card `E-C2`.
- After the exit of issue 2173 the window does not name the kept file any more: a later
  `xschem clear force` leaves it (row `W3`).
- Nothing else: the words, the Command window's lines, the session log, what is written on
  the disk and when are as they were (the family's suites).

## Neighbouring states tried

- Two tabs, each on its own sheet (`A5`); two tabs on one bench (`T1`, and the user's form
  below); a tab not in view when the cause ends (`B4`); a window of its own with the tabs
  off, the main window's line untouched (`probe/p8.tcl` (e), on a display).
- One level down (`W4`, `W5`); the autosave off (`W9`, `D5`); a tab that is not the last
  (`W10`); the tabs off (`W11`, `W12`, `probe/p1.tcl` cases `tab0_*`).
- A cure that is named, followed (`File > Save`: `A1`, `D2`, `T1`, the user's form; the
  file made writable and the next edit: `A2`, `D3`; the way down again: `D1`).
- No display and a display, and the session log on (`--logdir`): below.
- The product's own Re-run Point, on a display (`probe/p10.tcl`: the suite of issue 2103
  with one line more after each real point has ended; `logs/p10_g11z.log`,
  `logs/p10_g12e.log`): before, the status line still reads `Not going down: a point of a
  campaign is being run again. Wait for it to end, then go down again.` after the point is
  `done`, on the bench and in the block; now the refusal is gone, and the line reads the
  pointer's readout that the end of the point writes next (`mouse = 430 -70 - selected: 0
  path: .`).
- A walk of the hierarchy while the cause holds (`probe/p9.tcl`: `xschem netlist` with the
  autosave refusal's line up, and with the way down's): the line stays, before and after.
- A save that FAILS (`probe/p11.tcl`: the cell file read-only too, `xschem save`): the
  sheet keeps its `*`, and the line stays, before and after.
- Something in hand, an undo, a campaign of several points, a second ASE-L session window:
  not driven. The take-down writes nothing but the status line; a line written by a gesture
  takes the mark off like any other.
- A read-only sheet, a read-only library: the autosave is not written for them and the
  three refusals are not said; not driven.

Time and memory: one integer test per autosave write and per `set_modify(0)`; no loop over
objects, no allocation; not measured.

## What was run

One process tree at a time, each start behind `ok_to_run.sh`, at `nice -n 15 ionice -c 3`
(`probe/fam.sh`: one `run_suites.sh` per suite). The guard never waited (0 s). The load was
7.2 at the start. Builds: two serial `make -C src` (`logs/make1.log`, `make2.log`; no new
warning).

The last run of each after the last edit:

- `--nogui` (`logs/fam_nogui.txt`, 44 suites): 40 PASS, 3 SKIP (`test_tab_way_up_shows_own_bench_2040`,
  `test_close_other_window_1720`, `test_close_window_force`: display-only), 1 NORESULT
  (`test_hi_descend`, an older suite with a banner of its own, not registered: 26 ok and no
  FAIL on both builds, `logs/hi_descend_g11z.log`, `hi_descend_g12e.log`). Mine:
  `test_exit_without_display_keeps_autosave_2173` ALL PASS (12 checks),
  `test_refusal_line_comes_down_2174` ALL PASS (20 checks).
- the display (`logs/fam_gui.txt`, the same 44): 41 PASS, 1 SKIP (`test_placement_wire_gate`:
  needs `--nogui`), 1 NORESULT (`test_hi_descend`, as above), 1 FAIL: row `HT5` of
  `test_rdw_window_1245` (finding F2: red the same way on the unrepaired build,
  `logs/rdw_gui_g11z.log`). Mine: ALL PASS (2 checks), ALL PASS (20 checks).
- `--logdir` (`logs/fam_logdir.txt`, my two, the brief's ten and
  `test_quit_without_display_2106`): 13 PASS.
- the fences (`logs/fences_nogui.txt`, `logs/quiz_nogui.txt`, `logs/fences_gui.txt`,
  `logs/fences_last.txt`): `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`,
  `test_ase_saved_results_1705`, `test_registered_banner_1626`, `test_ase_simchoice_1395`,
  `test_fluid_capture_1817`, `test_wave_grid`, `test_no_untitled_litter`: 9 PASS on
  `--nogui` (`test_startup_quiz` after its one red: ALL PASS, 641 checks) and 9 PASS on the
  display (`test_startup_quiz`: 726 checks).
- the suites that reach the plain `xschem exit` (a grep of `tests/` for `xschem exit`
  without `force` or `closewindow`, `close_schematic_entry`, `tab_ctx_cmd`; the action
  `file.close` is run by none): 17, each started WITHOUT a display from a folder of my own
  (`probe/run_s.sh`, `logs/litter_*.log`), the way the full regression's lane starts them,
  so that an autosave file the exit now keeps would be seen: every one passes or skips
  itself as before. THE LITTER HALF OF THIS CHECK PROVED NOTHING (the second reading's F2):
  the launcher gives each run a private `$PWD` and removes it, so my folder was empty
  whatever a suite did, and an untitled sheet's `untitled~.sch` was in fact kept. Cured
  and measured where the file lands in `## Last pass` (ruling R1, row `E2173-W13`). The twelve of them that were not in the list above also ran on
  the display (`logs/exit_doors_gui.txt`): 12 PASS.
- my two suites once more after their last edit (`logs/mine_last_nogui.txt`,
  `mine_last_gui.txt`, `mine_last_logdir.txt`): 2174 ALL PASS (20 checks) on each of the
  three arms; 2173 ALL PASS (12 checks) without a display, (2 checks) on the display and
  with `--logdir`. The unrepaired build once more with the last suite file: the same twelve
  rows red on both arms.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `info complete` of `src/startup_quiz_bank.tcl` and `tests/run_regression.tcl`: 1.

The family: `test_edit_beside_other_tabs_file_2099`, `test_way_down_while_a_point_runs_2103`,
`test_way_up_short_form_says_tab_2102`, `test_clear_leaves_other_tabs_autosave_2100`,
`test_no_at_a_save_writes_autosave_2098`, `test_way_down_of_a_tab_that_only_carried_2097`,
`test_tab_way_up_shows_own_bench_2040`, `test_quit_asks_first_1978`,
`test_quit_asks_again_1998`, `test_discard_removes_autosave_1980` and
`test_quit_without_display_2106`; by a grep of `tests/` for every proc and C function I
changed (COMMON point 68) 29 more, listed in `probe/list_family.txt`.

`skip:` lines read: each names a row of another suite that runs on the other arm or with
`--logdir`; those arms ran. My two suites printed none then; since the last pass the suite
of 2173 prints one line on each arm for the rows that arm does not run (ruling R3).

The user's form, off screen at 1366x768 under openbox, a copy of the user's settings, the
user's start line on a scratch workarea, keys and clicks with a pointer place and a time
(`reh/typed.sh`, `reh/cards.tcl`, after the eleventh round's reader's; logs `reh/logs/`):
- the card's own steps (`v2099b_1366.txt`): step 5 `Autosave file is read-only: save in the
  other tab and Reload here, or close it and Save here.`; step 6 Ctrl-w in the first tab,
  `No`; step 7 File > `Save` in the tab that is left: no `*`, the cell holds both edits, no
  autosave file, **status line ''**; step 8 the next edit: the selection's readout, the
  autosave file written.
- the way down (`e2174d_1366.txt`; the unrepaired build `e2174d_1366_o.txt`): step 4 Ctrl-x,
  refused: `Not going down: File > Save first (autosave file not writable).`; step 6, the
  file made writable in another terminal, Ctrl-x again: the window shows `bandgap.sch` and
  the **status line is ''** (before: the window in `bandgap.sch` under `Not going down:
  File > Save first (autosave file not writable).`).
- where the line is: in the SUITE's window at 1366x768 the status label stands at 430,742,
  677 by 21 pixels, viewable, inside the screen (`logs/p8_gui1366.log`). In the user's form
  it is not: the stored window is 1307x1040 and the label stands at y=1069..1090, under a
  screen of 768 lines, and `V4` of both cards' step 1 at screen y 880 (the second reading's
  F5, its `reh/logs/ev1_1366.txt`, `ev2_1366.txt`). The look cards now say what to do.

## Cards

### Decisions that are the user's (open; none is built beyond its narrow reading)

- **`E-O1` (issue 2173, Open 1).** `xschem exit force` typed by a script, where no door asked
  anything, removes the autosave file of the unsaved edits, with or without a display.
  `keep`: the file stays there too, and the doors of the window say in a word of their own
  that their question was answered. `leave` (built): `force` is the script's word for "do
  not keep", and the doors call the same command after their question. Probe:
  `probe/p1.tcl`, case `tab1_force`. **OPEN. The driver's recommendation: `leave`.**
- **`E-O2` (issue 2173, Open 2; issue 0363, open since August).** With the tabs off and no
  display `xschem exit` does nothing where the sheet has unsaved edits (the box cannot come
  up). `as-tabs`: clear and keep the file, as with the tabs on now. `leave` (built): the
  brief leaves what a question that cannot be asked does. Probe: case `tab0_exit`.
  **OPEN. The driver's recommendation: `leave`.**
- **`E-O3` (issue 2174, Open 1).** The note of a way up (`See the Command window: ... comes
  back with another tab's edits.`) still stands in a tab that is cleared afterwards (the
  eleventh round's reader named it with this class). `take-down` at the clear, or `leave`
  (built: it is a note, not a refusal, and what stands at a way up is a question the user
  kept, issue 2040). **OPEN. The driver's recommendation: `leave`.**
- **`E-O4` (issue 2174, Open 2).** Down is an empty line. `put-back`: the line that stood
  before the refusal comes back (the status line keeps no earlier line today). `empty`
  (built). **OPEN. The driver's recommendation: `leave` (the empty line, as built).**
- **`E-O5` (finding F1).** Without a display an open of a cell beside a newer autosave file
  says nothing, and the first edit writes that file anew. `say`: one sentence on the
  terminal at such an open. `leave` (as it is; older, scripts only). The second reading
  confirmed it: the kept file is replaced by the first edit of a reopened cell without a
  display; nothing a designer with a display meets. **OPEN. The driver's recommendation:
  `leave`.**
- **`E-O6` (issue 2173, Open 3; the second reading's F1, MEDIUM; ruling R5: NOT built here,
  item D's ground).** File > `Close schematic` writes the plain line `xschem exit` into the
  session log whether its box was answered OK or Cancel. Replayed without a display, that
  line now keeps the autosave file of an edit the designer discarded with OK (before the
  round it discarded what a Cancel had kept), and the next open of the cell by hand asks
  `Recover unsaved changes?` once. The line cannot say what was answered. `log-the-answer`:
  a door that was stopped writes no live line, and a discard that was answered writes the
  forced form, so a replay does what was answered (the session log's cure, for item D's
  brief). `leave`: as it is; nothing is lost, the designer meets one question. **OPEN; the
  driver adds it to D's brief.**

### Confirm cards (CONFIRM, ruling R6: built as my reading; each can be taken back alone)

- **`E-C1`** Down means an empty status line, as the line of a refused Save comes down
  (`save_readonly_clear`) and as `xschem statusmsg` with no text writes it.
- **`E-C2`** The events: a write of the autosave file that worked, and every moment the
  sheet holds nothing unsaved (a save, a reload, another sheet loaded, a clear; also
  `xschem set_modify 0` and `xschem set_modify 2` typed by a script, which read as "nothing
  unsaved" and take the line down while the file still cannot be written: the next edit
  says the refusal again; issue 2174, Limits). A file made
  writable by hand is no event: nothing looks at the disk between events, and the line
  stays until the next edit, save or way down (issue 2174, Limits).
- **`E-C3`** The line of a way down pressed while a campaign runs comes down when the
  campaign has ENDED, not after each of its points (its words are "a campaign is running");
  and in every window and tab that still shows it.
- **`E-C4`** The same short form said again by a door into a new tab or window that was
  refused is that refusal's line too (three procs, one call each). `newwin_refused_first`
  is driven (row `D8`, with a control); in `newwin_descend_failed` and `hi_descend_newwin`
  I found no state that reaches the call with one of the three reasons (since issue 2075
  the unwritable file is refused first; with the autosave off both doors go through:
  `probe/p6.tcl`): read, not driven.
- **`E-C5`** Issue 2173 keeps the file only at `xschem exit` WITHOUT `force`, only where
  the window holds unsaved edits (where a display would have asked), and says nothing
  (`quit_xschem force` says nothing either). Since the last pass (ruling R1) not for an
  untitled sheet that was never saved: its file is removed, as before the round.

### Look cards (hand steps from the first line; each run as typed at 1366x768, `reh/`)

The start of both, in a terminal at the root of the tree:

```
rm -rf ~/r12try_e
mkdir -p ~/r12try_e && cp -r sky130A ~/r12try_e/
ln -s "$PWD/src" ~/r12try_e/src && ln -s "$PWD/xschem_libs_newsym" ~/r12try_e/xschem_libs_newsym
cd ~/r12try_e && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r12try_e/netlist
```

Close the `Tip of the day` if it comes up.

WHERE THE LINES ARE READ (ruling R4). The status line is the bottom line of the schematic
window. The window comes up as it was stored, 1040 pixels high: on a screen of 768 lines
the status line and the source `V4` are under the screen's edge. There, MAKE THE WINDOW
SHORTER FIRST, until its bottom line and `V4` are in view: the last reading of both cards,
an EMPTY status line, can be read nowhere else. The two refusals that are said (steps 3
and 4 of the first card, step 5 of the second) are also in the Command window, each as its
whole sentence, longer than the status line's short form: Alt+F5 with the pointer over the
sheet brings that window in front.

**`look-a-refused-way-downs-line-comes-down-when-the-way-down-is-made`** (issue 2174)
1. Click the source `V4`, press Delete (the title gets `*`).
2. In another terminal:
   `chmod a-w ~/r12try_e/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`
3. Click the source `V1`, press Delete. The status line reads
   `Autosave file is read-only: File > Save.`
4. Click the block `x1`, press Ctrl-x. The window stays on the bench; the status line reads
   `Not going down: File > Save first (autosave file not writable).`
5. In the other terminal:
   `chmod u+w ~/r12try_e/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`
6. Click `x1`, press Ctrl-x. The window shows `bandgap.sch`, and the status line is empty
   (before: it still read `Not going down: ...`).
7. To leave: Edit > `Pop`, File > `Quit Xschem`, `No` in `Ask Save`.

**`look-the-autosave-refusals-line-comes-down-at-the-save-that-works`** (issue 2174; the
card's own steps)
1. Click `V4`, press Delete.
2. Click `x1`; File > `Open selected schematic in new window`; `OK` in the box `Already
   open` (its buttons are `OK` and `Cancel`). A second tab shows `bandgap.sch`.
3. Edit > `Pop`. The second tab shows the bench with `V4` gone.
4. In another terminal:
   `chmod a-w ~/r12try_e/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`
5. Click `V1`, press Delete. The status line reads `Autosave file is read-only: save in the
   other tab and Reload here, or close it and Save here.`
6. Click the first tab; press Ctrl-w; `No` in `Ask Save`. One tab is left.
7. File > `Save`. The title loses its `*`, and the status line is empty (before: it still
   read the line of step 5).
8. To leave: File > `Quit Xschem`.

Issue 2173 has no look card: a script without a display reaches it. Its check is the suite.

## Gaps I know of

- A file made writable by hand takes no line down by itself (confirm card `E-C2`).
- `newwin_descend_failed` and `hi_descend_newwin`: the changed call is read, not driven
  (`E-C4`).
- Not driven: a campaign really running in a second ASE-L session window while the line
  stands; a move, a wire or a text in hand at the moment of a take-down; the take-down with
  the Command window closed (it writes the status line only, nothing to the Command window).
- The replay of a session log (COMMON point 61): not run by me; neither issue writes a line
  or changes one. The second reading ran it and found what a replayed line of File > `Close
  schematic` now does (its F1; ruling R5; card `E-O6`; issue 2173, Limits and Open 3).
- The steps of the look cards of `try_cards{10,11,12}.json` that quote the three lines were
  not read one by one (see `## Join`).
- The second look card's step 2: the box is `Already open`, buttons `OK` and `Cancel` (named
  by the second reading; the card says so now).

## Findings

### F1 (LOW, older, on the road of issue 2173; scripts only)

Without a display the offer of an autosave file is never made (`xschem_recover_backup` is
called only with a display, at a door a hand uses). A script that opens the cell again
beside the file issue 2173 now keeps gets the saved sheet with nothing said, and the first
edit writes the autosave file anew: the edits the file held are gone. It is what a session
without a display does with any autosave file it finds, one left by a crash too. Probe:
`probe/p1.tcl`, case `tab1_reopen_edit` (`logs/p1_after_tab1_reopen_edit.log`: the kept file
`R1=0 R2=1`, after the edit of the reopened sheet `R1=1 R2=0`). Card `E-O5`. The cure's
size: one sentence at a load without a display beside a newer autosave file.

### F2 (not this item's; a red of the display arm on the unrepaired build)

Row `HT5` of `test_rdw_window_1245` is red on the display arm run by hand
(`run_suites.sh test_rdw_window_1245`, a private Xvfb, 1920x1080, openbox): "the re-assert
timer is armed" reads 0. The same on `/home/analog/g11z` with the same suite file
(`logs/rdw_gui_g11z.log`), three runs of three. `--nogui`: ALL PASS (214 checks). Nothing of
this item is on that row's road (the mode slot `.statusbar.10`).

### F3 (LOW, paper)

The card's `Today` says "in the last tab or window". With the tabs off the plain
`xschem exit` does nothing there (issue 0363); only `xschem exit force` clears and removes.
Issue 2173's file says what was measured.

## What the driver must decide

1. `E-O1`: `xschem exit force` typed by a script still removes the autosave file (built:
   leave).
2. `E-C3`: the busy line comes down at the campaign's end, not after each point.
3. `E-C4`: the door's short form is included (three procs of item D's doors, one call each).
4. F2: `HT5` of `test_rdw_window_1245` is red on the display arm on the unrepaired build too.
5. The stamps of 2099 and 2103 (`open=` minus one each) at the landing.

## About my own runs

- The guard never waited: 0 s. No `kill`, no signal. Nothing ran beside another run of mine.
- `probe/run_s.sh` was first called with a relative log path, and `probe/fam.sh` once with
  a relative list path: nothing ran either time; run again with full paths.
- The first cut of row `W2` read a file that is not there on the unrepaired build and the
  group aborted there; the row reads `nofile` now and the unrepaired run gives every row.
- `probe/p8.tcl`, first cut: a wrong line of my own in its last case ended the script with
  an error (`can not execute ... please fix`); corrected, run again (`logs/p8_gui1366.log`).
- `test_startup_quiz` was red once: row `A9`, my explanation was 449 characters against a
  budget of 420. Shortened (387); ALL PASS (641 checks).
- After the runs `git status --short` shows the files below and nothing else; no
  `tests/headless/.scratch`, no `untitled~.sch`, no autosave file in the tree.
- My folder holds the probes' scratch (`work/`, small) and the rehearsal's logs.

## Files changed (`git status --short`; nothing committed)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1978-quit-asks-all-its-questions-first-and-closes-afterwards.md
 M doc/claude/issues/2099-the-sentence-of-an-edit-beside-another-tabs-autosave-file-speaks-of-the-other-tab.md
 M doc/claude/issues/2103-a-way-down-pressed-while-a-point-of-a-campaign-runs-says-the-true-reason.md
 M src/actions.c
 M src/ase.tcl
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2173-without-a-display-xschem-exit-in-the-last-tab-keeps-the-autosave-file.md
?? doc/claude/issues/2174-a-refusals-line-in-the-status-line-comes-down-when-its-cause-is-gone.md
?? doc/claude/left_1915_batch/receipts/R12-E-fix.md
?? tests/headless/test_exit_without_display_keeps_autosave_2173.tcl
?? tests/headless/test_refusal_line_comes_down_2174.tcl
```

## Last pass

The driver's rulings on the second reading (`/home/analog/gbs15/R12/rulings12_E1.md`, R1 to
R6; the reading is `/home/analog/gbs15/driver/verify12_E1.md`). Started 06:41 by `date`,
limit 45 minutes. Nothing committed; `git status --short` is the list below, unchanged.

### What changed, by ruling

- **R1, built (one condition).** The `exit` branch of `xschem_cmds_e()` (`src/scheduler.c`)
  gives the claim up only if `!sheet_never_saved()` too: the tree's own test of the tool's
  untitled name with no file under it (`actions.c`). For such a sheet `xschem exit` without
  a display does what it did before the round: the file is removed. Row `E2173-W13` edits
  the untitled sheet, calls `xschem exit` and reads the folder of that sheet's own name,
  `[file dirname [xschem get schname]]`, where `untitled~.sch` lands (the private startup
  folder the launcher gives the run; the row also states that it is not the scratch
  folder, and prints a `skip:` if that folder already held such a file). Red on the build
  before this pass (`logs/lp_red_2173_nogui.txt`: 1 FAILED, 12 passed; after the exit the
  folder still held `untitled~.sch`). One bullet in issue 2173's Limits; the lesson in
  `doc/claude/TEST_LESSONS.md`, section 5, after the paragraph on a suite that litters its
  startup folder.
- **R2, built (about ten lines of C).** `statusmsg_owed_show()` puts the mark back after it holds
  the owed line anew (the hold goes through `statusmsg()`, which takes the mark off);
  `statusmsg_refusal_cause()` sets a Tcl error for a word that is none of the three, and
  both callers (`-hold -refusal <cause>`, `-down <cause>`) return it: `xschem statusmsg:
  unknown cause "bogus": must be autosave, down or busy`. Rows `E2174-B5` (a line given
  with `-win` to a tab that is not in view; the tab comes in front; `-down busy` takes one
  line down) and `E2174-B6` (both forms raise, each names the three, the line stands as it
  was). Red on the build before this pass (`logs/lp_red_2174_nogui.txt`: 2 FAILED, 20
  passed). The cause words are in `## Join` (item D); two bullets in issue 2174's Limits.
- **R3, built.** The suite of 2173 prints one `skip:` line on each arm for the rows that arm
  does not run (`E2173-D1`, `D2` without a display; `E2173-W1` to `W13` on the display and
  with `--logdir`). Seen under `run_suites.sh` on the three arms (`logs/fam/…2173.*.log`).
- **R4, built (papers).** A paragraph before both look cards, WHERE THE LINES ARE READ: on a
  screen of 768 lines make the window shorter first, because the cards' last reading is an
  empty status line; the two refusals are also in the Command window (Alt+F5), as their
  whole sentences. Card 2, step 2 names the box `Already open` and its buttons.
- **R5, papers only.** Issue 2173: one bullet in Limits (a replayed line of File > `Close
  schematic`), Open 3, the stamp's `open=3`. Card `E-O6` under `## Cards`. No code.
- **R6.** `E-C1` to `E-C5` are headed CONFIRM; `E-C2` names `xschem set_modify 0` and `2`
  typed by a script; `E-C5` names R1's exception. `E-O1` to `E-O5` each carry "OPEN. The
  driver's recommendation: `leave`"; `E-O5` carries the reader's confirmation.

### What changed that no ruling asked for

- The proof of the quiz question `exit-without-display-keeps-autosave-file` quotes the
  condition as it reads now (R1 changed the quoted line).
- The header comments of both suites name the new rows.
- This receipt: the litter paragraph under `## What was run`, the bullet on where the status
  label stands, two bullets of `## Gaps I know of` say what the second reading showed.
- Issue 2174's Limits: the forms for a script (with R2), beside the `set_modify` bullet.
- The empty folder `tests/headless/.scratch` the launchers left in my copy: removed.

### Not done

- `xschem statusmsg -down` still reads ONE cause word (the third edge of the reading's F3;
  the ruling names two). Said in issue 2174's Limits and in `## Join`.
- R5's cure: item D's.
- The new rows were seen red on `--nogui` only (the build before the pass); green on the
  three arms after.
- The paragraph R4 added was not rehearsed in the user's form by me: the places are the
  second reading's (`reh/logs/ev1_1366.txt` in its folder). How the window is made shorter
  is left to the hand.
- The five suites of my family list that are in neither registration list
  (`test_descend_refusal_channel_0251`, `test_hi_descend`, `test_close_window_force`,
  `test_empty_value_swallows_token_0183`, `test_rdw_window_1245`) have no registered arm
  and were not run again; nor were the eleven other suites of the `--logdir` list.

### A finding of the pass (LOW, older, not made by the item, not cured)

An untitled top that was never saved, edited, then a way down into a block with a file, the
block edited, `xschem exit` down there, no display (`probe/lp1.tcl`): the top's
`untitled~.sch` stays in the startup folder on the code before the round and now alike
(`logs/lp1_g11z.log`, `logs/lp1_g12e.log`); the block's autosave file was removed before
and is kept now (the block has a cell file: the rule). R1's condition reads the sheet in
front. No suite of the family does this; one that did would leave the file where row `G1`
of `test_no_untitled_litter` reads in the whole regression. One sentence in issue 2173's
Limits.

### The runs (after the last `make -C src`: rc 0, no warning; then "Nothing to be done")

One suite at a time through `run_suites.sh`, the guard before each start (it never waited),
a private Xvfb for the display arm. Verdict files in `/home/analog/gbs15/R12/E/logs/`.

| what | arm | verdict |
|---|---|---|
| `test_refusal_line_comes_down_2174` | `--nogui`, display, `--logdir` | ALL PASS (22 checks) on each |
| `test_exit_without_display_keeps_autosave_2173` | `--nogui` | ALL PASS (13 checks), 1 `skip:` line |
| the same | display, `--logdir` | ALL PASS (2 checks) on each, 1 `skip:` line each |
| `test_no_untitled_litter` | `--nogui`, display | ALL PASS (21 checks) on each |
| the family, each suite on the arm it is registered for (`probe/lp_nogui.txt`, `probe/lp_gui.txt`: of my 44 and the reading's six, five are in no list, four in `hcases` alone, four in `dcases` alone) | `--nogui` | 41 PASS of 41 (`lp_fam_nogui.txt`) |
| the same | display | 41 PASS of 41 (`lp_fam_gui.txt`) |
| `test_startup_quiz` | `--nogui`, display | ALL PASS (641 checks), ALL PASS (726 checks) |
| `test_issue_stamp` | `--nogui`, display | ALL PASS (102 checks) on each |
| `tclsh tests/headless/issue_stamp.tcl` | | `ISSUE-STAMP: ok (0 problems)` |

Nothing red. The family's `skip:` lines (74 in 34 suites without a display, 14 in 10 on the
display) each name a row the other arm runs; both arms ran. `test_no_untitled_litter`
under the launcher reads a folder of its own: its green here says nothing about another
suite's litter; row `E2173-W13` and the whole regression do.

No `kill`, no signal; nothing ran beside another run of mine; `/home/analog/g11z` was read
and run, never written (`git status --short` there: 0 lines).
