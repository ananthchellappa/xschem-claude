# Receipt C-verify — issues 1725 and 1706 (backlog batch 2026-11-28, crew C, verify agent)

Clone `/home/analog/bk25` on `21480dcfc`, read and run only; this receipt is my one write
there. Base build `/home/analog/bkb`, run only. Throwaway copy for breaks `/home/analog/bk25v`
(left in the fix state, rebuilt). Probes and logs: `/home/analog/bks/C/v/`. Every xschem was
started through `gated_xschem.sh` or `run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`,
or under valgrind and gdb without a display and with a throwaway HOME.

Verdict: the crash of both issues is gone on every door I drove, on both arms, with the
tabbed interface on and off. No blocker. Four findings of grade should, five notes.

## What I measured

**The issues' own tables, base against clone.** Probe `v/v1.tcl`, one process per door, run by
`v/run1.sh <tree> <nogui|disp> <door> [create|create_window]` (and `v/run3.sh` with
`set tabbed_interface 0` in the preinit). Doors: the failed window closed, xschem left with the
failed window open, `xschem set no_undo 0` and an edit, `xschem undo_type memory`, undo and
redo and the next edit, a Verilog netlist. Base: every door ends `FATAL: signal 11` with
`rename dir (null)` and one `xschem_emergencysave_*` directory, on both arms (8 runs without
a display, 8 with one, 3 more with the tabbed interface off, where `create` opens a window
and not a tab). Clone: every one of the same 19 leaves with status 0, no `(null)`, no
emergency directory, told once. Lines:
`v/v1_table.txt`, logs `v/v1_<tree>_<arm>_<door>_<kind>.log`, `v/v1tab0_*`.

**The suite.** `run_suites.sh --nogui test_undo_dir_fail_1725`: PASS, 23 checks, one lowercase
`skip:` (E6). `run_suites.sh test_undo_dir_fail_1725` (private Xvfb from :200, openbox): PASS,
24 checks. Two more runs without a display passed; one run takes about two seconds. The
clone's suite file run by the base binary: 0 ok, 23 FAIL, 1 skip without a display; 0 ok,
24 FAIL with one (`v/base_suite_*.log`). `banner_complete` from `tests/banner_rule.tcl` answers
1 and `banner_died` 0 on the full output of both arms. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`.

**Breaks**, in `/home/analog/bk25v`, each rebuilt (`v/brk/breaks.py`, `v/brk/one.sh`; lines in
`v/brk/summary_v.txt` and `summary_v2.txt`). A mistake of mine first: `breaks.py` restored the
sources with their old modification time, so after the one break in `main.c` make kept stale
objects; the lines of `summary_v.txt` after `alphabet` are void and were run again with the
harness corrected (`summary_v2.txt`).

- guard out of `pop_undo()`: D5a, D5b red.
- the hand-over to `mem_push_undo()` out of `push_undo()`: E0 red.
- `return` after the hand-over out (the push goes on with no name): C1 (both kinds), E0, E1,
  E2, E3, E5, E7, D1, D2a, D2b, D3, D3r, D4b, D5b red.
- `xctx->pop_undo = mem_pop_undo` out of `undo_dir_failed()`: E0, E1, E2, D1 red.
- `xctx->push_undo = mem_push_undo` out: C2 (both kinds), E1, E2, E4, E5, D1, D2a, D2b red.
- `xctx->undo_type = 1` out: E0 red.
- `statusmsg_hold()` out: E3 red.
- `tclsetvar` out: E6 red (display).
- guard out of `sig_handler()`: D4a red, on both arms.
- process id out of the seed: N1, N3 red. Alphabet a pointer again: N2 red.
- **No row red**, each alone: the name test in `delete_undo()` (both arms); the
  `undo_initialized = 0` beside it; `init_undo()` marking the context initialised after a
  failure; the name test in the first line of `init_undo()`; the name half of the test in
  `pop_undo()`; `clear_undo()` in
  `undo_dir_failed()` (both arms); `xctx->delete_undo` and `xctx->clear_undo` handed to the
  memory engine (both arms); `if(xctx->no_undo) return 0` in `init_undo()`.
- Pairs: the flag and the name test of `init_undo()` out together: D3, D3r red. The flag and
  the name half of `pop_undo()`'s test: D5b red. The flag and the name test of
  `delete_undo()`: no row red (finding 3).
- The plan's wording built instead of the fall-back (`undo_dir_failed()` sets `no_undo`):
  E0, E1, E2, D3, D3r red; D2a and D2b stay green (finding 4).

**Neighbours**, `run_suites.sh` in the clone. Without a display, 17 of 17 PASS:
test_upstream_memsafety_port (13), test_scripted_shape_undo, test_undo_link_symbols,
test_undo_selection, test_undo_move_keep_selection, test_raw_read_failure_0306 (63),
test_suite_watchdog_1403 (40), test_startup_guard_0663 (23), test_hier_pdf_links_1333 (89),
test_ev_precision_bound_1606 (68), test_selflog_grep_guard (391), test_snprintf_fmt_1608 (48),
test_zero_point_raw_0836 (74), test_drag_abort_backup_1716 (73), test_wave_subwindows (302),
test_home_isolation (120), test_issue_stamp (102). With a display, 16 of 17 PASS (same list;
test_drag_abort_backup_1716 111 checks); test_wave_subwindows had one red, see note 9.
Logs `v/neigh_nogui.log`, `v/neigh_disp.log`.

**Attacks that found nothing.** All five hierarchy walks (verilog, spice, vhdl, tedax, spectre)
whose own push meets the bad directory, on a top sheet with an unsaved edit: alive, seven
instances before and after, and the netlist holds the sub-sheet (`v/v5.tcl`). The retry the
message names while the directory is still bad: told a second time, memory again, undo works;
once the directory is fine the window is on disk with one directory (`v6.tcl retrybad`, both
arms). Failed, then `undo_type disk`, undo, redo, `undo_type memory`: alive (`v6.tcl diskmem`).
The first window failing; xschem started with a temporary directory that does not exist
(`v6startbad`, both arms): status 0, told once. `xschem clear force` in the failed window.
`xschem print ps|pdf` and `xschem print_hilight_net 0..4` with the bad directory: alive.
Valgrind on `retrybad` and `diskmem`: no report (`v/vg_*.log`).

## Findings

**1. should — a hierarchical print still crashes when the temporary directory cannot take a
file.** The plan asks to look at every caller of `open_tmpfile()`; the fix receipt says each
tests the answer and none needed a change. `create_ps()` in `src/psprint.c` reports the
failure and returns, `ps_draw(1, ...)` still answers 1, and `hier_psprint()` goes on to
`ps_draw(2, ...)`, which prints to the NULL file. gdb: `fprintf(NULL, "%%BeginSetup")` in
`create_ps` from `ps_draw` from `hier_psprint` (`v/gdb_hierps.log`). Clone: `FATAL: signal 11`;
base: a segmentation fault. After this stage the window's undo is in memory by then, so
nothing of it is left.

    cd /home/analog/bks/C/v && ./run2.sh /home/analog/bk25 nogui v7.tcl v7_hierps \
      V_SEQ=hierps V_LIB=/home/analog/bks/C/v/lib

(`run2.sh` is the probe spelling of the brief: `gated_xschem.sh --nogui --pipe -q --nolog`
with a temporary directory of its own in the preinit.)

Cure, tried in the throwaway copy (`v/cure_hierps.patch`, two tests): `create_ps()` returns
when it has no file, and `ps_draw()` answers 0 when its prolog got none, so `hier_psprint()`
takes the return it already has. With it the probe leaves with status 0 and seven instances.
It also stops the plain print from calling `convert_to_pdf` on a file never made (today a
Tcl error about renaming it).

**2. should — with a display, a window opened from the failed one is on memory undo too, and
nobody is told.** `undo_dir_failed()` sets the Tcl variable `undo_type`, and
`alloc_xschem_data()` reads that variable for every new context. `v/v2.tcl`: tab x1 fails;
tab x2 opened from it, with the directory fine again, has engine 1, box `memory`, no
directory, and the run was told once (about x1). Without a display x2 is on disk with a
directory, so the two arms differ. The base does the same with the user's own choice of
memory, so the inheritance is old; what is new is that a failure now spreads it.

    cd /home/analog/bk25 && /home/analog/bks/C/v/run2.sh /home/analog/bk25 disp v2.tcl v2fail V_HOW=fail

Smallest cure: the two messages say "this window and the windows opened from it", and a
row states it on the display arm. Not inheriting needs a mark on the context and a change
in `src/xinit.c`. Which one is the user's (it belongs with decision 1 of the fix receipt).

**3. should — the layered tests of the directory name: none is held alone, and one pair is
not held at all.** Each of the four (the flag in `init_undo()`, its name test, the name test
in `delete_undo()`, the name half of the test in `pop_undo()`) can go alone with every row
green. With the flag and the test of `delete_undo()` both out, the suite is still green on
23 checks and

    cd /home/analog/bks/C/v && ./run2.sh /home/analog/bk25v nogui v6.tcl v6pair_diskmem V_SEQ=diskmem

is `FATAL: signal 11` (it needs that double break built; the base crashes on it too).
Cure: one row with that sequence in the failed window (`xschem undo_type disk`, undo, redo,
`xschem undo_type memory`, alive), and a sentence in the suite's header that the name tests
are layers. `clear_undo()` in `undo_dir_failed()` and the `no_undo` test in `init_undo()` have
no row either; the two memory pointers for delete and clear could only show as a leak.

**4. should — rows D2a and D2b do not hold what the fall-back is for.** They count the top
sheet's instances and the files written. With undo disabled instead of kept in memory both
stay green, while the netlist a walk writes when its own push meets the bad directory then
lacks the sub-sheet, silently: 0 lines of the sub-sheet's device for spice and for verilog
(`v/tmp/bk25v_nogui_v5dis_*`), 1 with the fix. The base writes the same short netlist and
prints `propagate_hilights(): .ptr<0, unbound symbol` for every instance (spice). This is the
measurement the fix receipt says it could not make, and it speaks for decision 1.
Cure: the child's `netlist` mode makes an unsaved edit first and reports whether a device of
the sub-sheet is in the netlist; D2a and D2b expect it.

**5. note — the status bar line is lost when the directory name holds a closing brace.**
`statusmsg()` quotes with braces; `tclvareval(): error ... extra characters after
close-brace`, and the bar keeps the mouse readout (`v6.tcl braces`, display). `xschem get
statusmsg` reads the C copy, so row E3 cannot see it. The stderr lines are intact.

**6. note — `xinit()` says `problems creating /tmp/xschem_web_xxxx dir`** whatever the
directory is, and names no cure (seen in `v6startbad`). Upstream text, not changed.

**7. note — the `copy_objects()` door was not reached.** `v7.tcl kisscopy` made no stub wire
on either tree, so the abort had nothing to pop. Not demonstrated either way.

**8. note — the status bar line is held five seconds and released by the next button
press** (`statusmsg_hold()`); a user without a terminal has only that. Read, not measured.

**9. note — one red beside my own load.** test_wave_subwindows row SWA14 (a window's place in
the stack) failed once on the display arm while my probes and valgrind ran next to it; three
runs alone in the clone and three in the base passed with 609 checks (`v/wsw_*_disp.log`).
Not reproduced.

## Not done

The full regression. No run on the real screen or on `:0`; nobody has looked at the status
bar. The Options menu was not clicked (only its variable read). `raw_read_from_attr()` with
a failing temporary file. Sixteen processes in one shared directory beyond rows N1 and N3.
The leak the two memory pointers guard, under valgrind. No Windows build.

## Decisions that are the user's

Memory undo or none (finding 4 is evidence for memory); whether windows opened from a failed
one inherit memory undo or are told (finding 2); the wording of the messages.
