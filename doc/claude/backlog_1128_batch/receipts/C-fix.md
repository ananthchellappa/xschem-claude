# Receipt C-fix — issues 1725 and 1706 (backlog batch 2026-11-28, crew C, fix agent)

Clone `/home/analog/bk25` on `21480dcfc`, uncommitted. Base build `/home/analog/bkb`. Probes
and logs in `/home/analog/bks/C/`. Throwaway copy for breaks: `/home/analog/bk25v`.

## One thing to read first: undo is kept in memory, not disabled

PLAN.md, Stage C, item 1 says "Undo stays disabled for that context and the user is told
once". Issue 1706, section "Fix direction, refined by this sighting", which the plan makes
part of the stage, says the opposite: "Do not disable undo on that failure; fall back to
memory undo for that context". I built what the issue says. A window whose undo directory
cannot be created now keeps its undo in memory, as `xschem undo_type memory` would set it,
and the user is told once. My reason: a window with no undo and a window with memory undo
lose the same thing (nothing to recover after a crash), and only one of them still has
undo, redo and the hierarchy walks' own save and restore. It is still a choice the plan did
not make, so it is listed below as the user's. Going back is `undo_dir_failed()` alone.

## What changed

`src/save.c`

- `tmpname_seed()` (new) and `random_string()`: the alphabet is an array, so all of it is
  drawn from; the seed is the second and the process id, each times an odd constant. The
  process id and not `mkdtemp()`, because the one generator also serves `open_tmpfile()`,
  whose names carry a suffix, and has to build on Windows.
- `init_undo()`: now answers whether the context has a directory, and marks it initialised
  only then.
- `undo_dir_failed()` (new): frees the name, moves the context to the memory engine (the
  four function pointers and `undo_type`), prints two lines on stderr (what happened; what
  brings the disk back), holds a line in the status bar with `statusmsg_hold()`, and with a
  display sets the Tcl variable `undo_type` to `memory` so the Options box of that window
  is unticked. Without a display the variable is one global for all contexts and is left.
- `push_undo()`: when `init_undo()` just fell back, hands this push to `mem_push_undo()`.
- `delete_undo()` and `pop_undo()`: return when the context has no directory.

`src/main.c`

- `sig_handler()`: a window on disk undo with no directory yet gets no emergency directory
  and no `rename(NULL, ...)`; it prints one line saying there was nothing to save.

`src/xinit.c` was read and not changed: a failed `xschem_web_` directory leaves the name
empty and every reader tests that.

Tests and records: `tests/headless/test_undo_dir_fail_1725.tcl` (new),
`tests/headless/undo_dir_fail_child.tcl` (new helper, one process per door),
`tests/run_regression.tcl` (the suite in `hcases` and in `dcases`, each after
`test_drag_abort_backup_1716` and not at the tail, so the three crews' entries do not meet;
one note per list), both issue files (stamp `claim=fixed ... fix=taken`, `open=1` for 1725,
`open=2` for 1706).

## What I measured

The issue's probe on the base, `/home/analog/bks/C/p1.tcl` in its first form, through
`gated_xschem.sh`: with `create` and no display, `FATAL: signal 11` at the destroy; with
`create_window` and no display the destroy answers and the process dies at exit. With a
display the probe as the issue words it never returns: the window is modified and the
destroy asks its question. I stopped my two processes by pid. The suite's child clears the
modified flag before it closes a window for that reason.

The suite, by `gated_xschem.sh` with the suite file of the clone:

- base, no display: 0 ok, 23 FAIL, 1 skip (`/home/analog/bks/C/base_nogui.log`).
- base, display: 0 ok, 24 FAIL (`base_disp.log`).
- clone, no display: 23 checks, 1 `skip:` (row E6, the Options box, needs a display).
- clone, display (private Xvfb, openbox): 24 checks.

By `run_suites.sh`: PASS on both arms with the same counts; six runs in a row without a
display and three with one all passed (`soak_nogui.log`, `soak_disp.log`).

Rows N1 to N3 are red on the base only when the six processes read the same second. The
suite starts them just after the second turns. They were red in all five base runs I made.

Breaks made on purpose in `/home/analog/bk25v` (`/home/analog/bks/C/brk/summary.txt` and
`summary2.txt`), each rebuilt, suite without a display unless said:

- the hand-over to `mem_push_undo()` taken out of `push_undo()`: row E0 red.
- the guard taken out of `pop_undo()`: rows D5a and D5b red.
- the guard taken out of `sig_handler()`: row D4a red.
- `tclsetvar` taken out of `undo_dir_failed()`: row E6 red (display).
- `statusmsg_hold()` taken out: row E3 red.
- the process id taken out of the seed: rows N1 and N3 red.
- the alphabet a pointer again: row N2 red.
- `init_undo()` marking the context initialised and setting `no_undo` as before, the other
  guards kept: C2 (both kinds), E1, E2, E3, E4, D3 and D3r red.
- the name test taken out of `delete_undo()`: **no row turns red**, on either arm. With
  `init_undo()` as it is now the state it guards cannot be reached. Issue 1706 asks for the
  guard, so it stays; nothing holds it.

Build: `make -C src` in the clone ends clean. A rebuild of every object in the copy printed
six warnings, all `discards 'const' qualifier`, in actions.c, util.c, save.c and token.c
(three), the base's six. The last two edits after that build (a comment, one call to
`clear_undo()`) recompiled save.c with its one base warning.

Valgrind, no display, the child in modes `edit`, `undotype` and `kissabort` (fall-back):
no report in any of the three (`/home/analog/bks/C/vg_*.log`).

Other suites, `run_suites.sh`, all PASS on both arms: test_suite_watchdog_1403 (40),
test_upstream_memsafety_port (13), test_undo_link_symbols, test_scripted_shape_undo,
test_undo_selection, test_undo_move_keep_selection, test_home_isolation (120),
test_raw_read_failure_0306 (63), test_zero_point_raw_0836 (74), test_startup_guard_0663
(23), test_snprintf_fmt_1608 (48), test_zero_point_pos_at_0852 (41). test_issue_stamp (102)
without a display only. All of them except test_issue_stamp and
test_upstream_memsafety_port (no display only that time) were run again on both arms after
the last C edit (`final2_*.log`, `final3_*.log` in the scratch folder).

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

`git status --short` in the clone: the five modified files above, the two new test files,
and the batch directory. `/home/analog/bkb` shows only the batch directory it came with.

## What I did not do or could not measure

- The full regression (the driver's).
- The tabbed interface was not switched: `create` ran with the default of each arm.
- Only the Verilog walk was driven (rows D2a, D2b). The SPICE, Spectre, tEDAx and VHDL
  walks and `hier_psprint()` go through the same `push_undo()` and were not run.
- Row D2b on the base keeps the top sheet (six instances before and after). The replaced
  sheet that issue 0498 records for a walk without undo was not reproduced with this
  fixture, so my reason for memory undo rests on that issue's record, not on a measurement
  of mine.
- `copy_objects()` has the same call as `move_objects()` (below); only the move was driven.
- `open_tmpfile()` still tests with `stat()` and opens with `fopen("w")`. No exclusive
  create was built; with the process id in the seed two processes no longer draw one name.
- Nothing was reported upstream.
- No tip-of-the-day question was added. This is a repair, and no question in the bank is
  about undo directories; say if one is wanted.
- No Windows build. `getpid()` was already used in `src/save.c`.
- No run on the real screen or on `:0`. Nobody has looked at the status bar line.
- A temporary directory whose name holds a brace was not tried in the status bar line.
- I went over the 45 minutes of the time box.

## Decisions that are the user's

1. Memory undo or no undo for a window whose directory failed (the top of this receipt).
   Rows E0, E1, E2, E6, D3 state the memory behaviour.
2. The wording of the two stderr lines and of the status bar line in `undo_dir_failed()`,
   and that the Options box "Undo buffer on Disk" unticks itself in that window.
3. `sig_handler()` used to make an empty emergency directory and announce it for a window
   that had pushed nothing. It now makes none and says so. The suites that read that
   announcement to reap what a child left (test_raw_read_failure_0306,
   test_zero_point_raw_0836, test_zero_point_pos_at_0852, test_suite_watchdog_1403) pass.

## New defects

1. **An aborted move or copy that had connected two pins by touching calls the disk
   `pop_undo()` by name** (`move_objects()` and `copy_objects()` in `src/move.c`, the two
   `if(xctx->kissing)` arms under ABORT; upstream code). On the base, in a window on
   memory undo by the user's own Options choice, that is `FATAL: signal 11`:

       cd /home/analog/bkb && P_UT=memory env -u DISPLAY AUDIT_DISPLAY=private timeout 60 \
         tests/headless/gated_xschem.sh --nogui --pipe -q --nolog --script /home/analog/bks/C/p3.tcl

   The crash is closed here by the guard in `pop_undo()` (rows D5a, D5b). What is left: the
   push that the kiss made is not popped, so the first undo after such an abort does
   nothing. `/home/analog/bks/C/p4.tcl` prints instances and wires after the abort, after
   one undo and after two: memory undo `2 0 2 0 1 0`, disk undo `2 0 1 0 0 0`. The cure is
   `xctx->pop_undo(0, 0)` at both places. I did not make it: `src/move.c` is wiring code
   outside this stage, and the ABORT arms have rules of their own in `doc/claude/WIRING.md`.

## Notes for the verifier

- `/tmp` on this machine holds several hundred old `xschem_undo_*` directories and some
  `xschem_emergencysave_*` ones from earlier crashes. They are not this stage's; the
  suite's children keep everything inside the suite's scratch.
- I removed the four empty `/tmp/xschem_emergencysave_untitled-1_*` directories my first
  base probes made, by the names their logs printed.
