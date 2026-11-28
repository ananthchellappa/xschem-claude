# Receipt C2-fix — issues 1725 and 1706 (backlog batch 2026-11-28, crew C, close agent)

Clone `/home/analog/bk25` on `21480dcfc`, uncommitted. Base build `/home/analog/bkb`, run
only. Probes and logs of this pass: `/home/analog/bks/C/c2/`. Breaks were made in the
verifier's throwaway copy `/home/analog/bk25v`: each break first copies the closed sources and
the suite from the clone into it, so nothing of its earlier state is built on; it is left in
the closed state, rebuilt. Every xschem was started through `run_suites.sh` or
`gated_xschem.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`, or under valgrind without a
display and with a HOME inside the scratch folder.

All four findings of grade should are closed, each with a row seen red. Two of the cures need
a sentence here before the list.

Finding 2 named two cures and called the choice between them the user's. I built the smaller
one, because it changes nothing of what xschem does: the message now says what already
happens. The other cure (a window opened from the failed one tries the disk for itself) is
not built and stays the user's decision; it is item 2 of "What is left" in issue 1725.

Finding 1 is cured in `src/psprint.c`, a file the plan's table does not list for this crew.
Item 3 of Stage C asks to look at every caller of `open_tmpfile()`, and no other crew's plan
touches that file, so I took it as inside the stage.

## What changed

`src/psprint.c`, `ps_draw()`: when its prolog call got no temporary file (`create_ps()` has
said so on stderr and left the file handle NULL) it clears the destination and answers 0,
the answer a cancelled file dialog gives. `hier_psprint()` already returns on that answer, so
it no longer goes on to print its pages to the NULL file; a one-page print no longer hands a
file that was never made to `convert_to_pdf`. One test. The verifier's trial patch had a
second one in `create_ps()`; with the first in place nothing can reach it, so it is left out
(two layers of which neither is held alone is what finding 3 is about).

`src/save.c`, `undo_dir_failed()`: with a display the two stderr lines and the status bar line
say `this window, and every window or tab opened from it, keeps its undo in memory` and that
the Options box is ticked `in each such window`. Without a display the wording is as it was
(`this window keeps`), because there a window opened from the failed one is on disk.

`tests/headless/undo_dir_fail_child.tcl`: new modes `diskmem`, `inherit`, `hierps`, `printps`;
mode `netlist` makes an unsaved edit with undo switched off first, takes the netlist type from
the environment and reports the lines of the netlist that name a device of the sub-sheet and
the number of undo directories made by that edit. The child switches `autosave_backup` off:
the doors run in untitled windows and every display-arm run of the suite left three
`untitled*~.sch` in the directory it was started from, the root of the tree (gitignored, so
`git status` never showed them).

`tests/headless/test_undo_dir_fail_1725.tcl`: rows `D2a`, `D2b` changed, rows `D2c`, `D6`,
`W1`, `F1`, `F2` new, a paragraph in the header that the four tests of the directory name are
layers and which pair each row holds. The device symbol of the fixture has a `verilog_format`
so that the Verilog netlist names the devices.

Both issue files: what the closing pass built, the door table of 1706 (three more lines), the
sentence of 1706 that said no caller of `open_tmpfile()` needed a change, and the stamp of
1725, now `open=2`.

`tests/run_regression.tcl` and `src/main.c` are as the fix agent left them.

## The findings

**V1, the hierarchical print.** Reproduced on the clone before the cure:
`./run2.sh /home/analog/bk25 nogui v7.tcl c2pre_v7_hierps V_SEQ=hierps V_LIB=...` gave rc=1 and
`FATAL: signal 11`. After the cure the same probe leaves with status 0, seven instances before
and after, on both arms. Rows `F1` (the hierarchical print: said so, no file, the unsaved top
sheet kept, and the next hierarchical print with the directory fine again writes its file)
and `F2` (the one-page print: said so, no conversion attempted, prints again afterwards).
With the test taken out of `ps_draw()`: `F1` and `F2` red. On the base: `F1` red by the crash,
`F2` red by the conversion of a file never made.

**V2, the window opened from the failed one.** Reproduced: with a display tab x2 has engine 1,
box `memory`, no directory; without one engine 0, box `disk`, one directory. Row `W1` states
each arm: with a display the new window is on memory undo, undo works in it, and the message
carries the sentence above; without a display it is on disk and the message claims no more
than `this window`. With the old wording built: `W1` red on the display arm, green without a
display (there the old wording is the right one).

**V3, the layered name tests.** Row `D6`: the failed window, `xschem undo_type disk`, undo,
redo, `xschem undo_type memory`, alive on the memory engine with its wire, then an edit
undone. With the flag of `init_undo()` and the name test of `delete_undo()` both out: `D6` red
and nothing else. The name test of `delete_undo()` out alone: still no row red, which the
header of the suite now says is what a layer does.

**V4, what the fall-back is for.** Rows `D2a`, `D2b` and the new `D2c` (a SPICE netlist whose
own push meets the bad directory) expect the unsaved edit after the walk (seven instances
before and after), a device of the sub-sheet in the netlist, and no undo directory made by
the edit that ran with undo switched off. With `undo_dir_failed()` setting `no_undo` instead
of the memory engine: `D2b` and `D2c` red (the netlist has no line of the sub-sheet), beside
`E0 E1 E2 D3 D3r D6`. `D2a` stays green in that build, and should: there the failure came
before the walk, the shield retries, and the directory is fine by then. With the `no_undo`
test taken out of `init_undo()`: `D2a`, `D2b`, `D2c` red (one of the items finding 3 listed as
having no row).

## What I measured

The suite, `run_suites.sh`, after the last edit: without a display PASS, 28 checks, one
lowercase `skip:` (row `E6`); with a display (private Xvfb, openbox) PASS, 29 checks.

The clone's suite file run by the base binary: 0 ok and 28 FAIL without a display, 0 ok and
29 FAIL with one (`c2/base_nogui_final.log`, `c2/base_disp_final.log`).

Build: `make -C src` after touching the three changed C files prints one warning, the base's
`discards 'const' qualifier` in save.c; none in psprint.c or main.c.

Every probe of the verifier again on the closed clone, 43 runs
(`c2/probes/all.sh`, lines in `c2/probes/table.txt`; the same Tcl files, logs kept apart from
the verifier's): `v1.tcl` with its eight doors on both arms and three with the tabbed
interface off, `v2.tcl` on both arms, `v5.tcl` for the five netlist formats during and two
before, `v6.tcl` (diskmem, retrybad on both arms, mainfail, loadclear, braces, and a start
with a temporary directory that does not exist on both arms), `v7.tcl` (kisscopy, hierps and
printps on both arms, hilightnet). All 43 leave with status 0, no `FATAL`, no `(null)`, no
emergency directory. The five netlists written during the failure each name the sub-sheet's
device. `v6.tcl braces` still shows the status bar keeping the mouse readout (the verifier's
note 5, left as it is). `v7.tcl kisscopy` still makes no stub wire (note 7).

Valgrind without a display on the child in modes `hierps`, `diskmem` and `printps`: no report
(`c2/vg/*.log`).

Other suites in the clone by `run_suites.sh`, after the last C edit
(`c2/neigh_nogui.log`, `c2/neigh_disp.log`). With a display 15 of 15 PASS:
test_undo_dir_fail_1725, test_hier_pdf_links_1333 (89), test_ps_valid_1350 (28),
test_annot_declutter_1244 (134), test_callback_argc (36), test_nh_export_custom_color,
test_undo_link_symbols, test_scripted_shape_undo, test_undo_selection,
test_undo_move_keep_selection, test_upstream_memsafety_port (13), test_suite_watchdog_1403
(40), test_issue_stamp (102), test_home_isolation (120), test_op_annot (493). Without a
display 13 PASS (test_callback_argc 50, test_op_annot 486, the others as above),
test_nh_export_custom_color skips itself for want of a display, and
test_annot_declutter_1244 answers `NORESULT`: it is registered for the display arm only and
prints no result line without one; the base binary does the same
(`c2/base_declutter_nogui.log`).

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

`git status --short`: modified are the two issue files, `src/main.c`, `src/psprint.c`,
`src/save.c`, `tests/run_regression.tcl`; untracked are the batch directory and the two
test files. No stray file in the root of the clone.

## Breaks made on purpose

In `/home/analog/bk25v`, each rebuilt, by `c2/brk/one.sh` (lines in `c2/brk/summary_c2.txt`
and `c2/brk/table_all.txt`). The new ones are in "The findings" above. Because a repair can
hide an older break, the whole table of the fix agent and the verifier was run again on the
closed sources; its lines are at the end of this receipt.

## What I did not do

- The full regression (the driver's).
- No row holds `clear_undo()` in `undo_dir_failed()` or the `delete_undo` and `clear_undo`
  pointers handed to the memory engine. The verifier says the pointers could only show as a
  leak; its cure for finding 3 did not ask for them and I started no hunt.
- The notes 5 to 9 of the verifier are left as they are.
- No run on the real screen or on `:0`. Nobody has looked at the status bar line.
- No tip-of-the-day question: a repair, as the fix agent says.
- I did not remove three gitignored files in `/home/analog/bkb`: `untitled~.sch`,
  `untitled-1~.sch`, `untitled-2~.sch`, written at 01:49 by my first run of the suite with
  the base binary on the display arm (the brief's own red-first spelling, before the child
  switched the autosave backup off). Earlier runs of the suite there will have written the
  first two as well. The base is not mine to edit; the later base run wrote none.

## Decisions that are the user's

1. Memory undo or no undo for a window whose directory failed (unchanged). Finding 4 is now
   in the rows: with no undo, a netlist whose own push meets the failure comes out without
   the sub-sheet and without a message.
2. Whether a window opened from the failed one should be on memory undo at all. Today it is
   (with a display), and the message says so. The other choice needs a mark on the context
   and a test in `alloc_xschem_data()` in `src/xinit.c`; row `W1` would then expect the disk
   on both arms.
3. The wording of the messages, now with the clause about windows opened from this one.

## New defect, for the driver to file

**The early return of `hier_psprint()` after a refused prolog does not put back what the
function changed before it.** `hier_psprint()` in `src/spice_netlist.c` saves
`xctx->do_copy_area`, sets it to 0, and returns when `ps_draw(1, ...)` answers 0, without
restoring it and without dropping the page set it has just collected (`pspage_set_valid`
stays 1 with its four tables). `draw()` copies its pixmap to the window only while
`do_copy_area` is set, and nothing sets it again for that window. Until this pass the only
way in was to cancel the destination dialog of a hierarchical print (the `do_copy_area` lines
are upstream's, the page set is the fork's, issue 1334). The cure of finding 1 adds a second
way in: a temporary file that cannot be made. This is read from the code, not measured: it
needs a display and something that reads the canvas, which no suite has. What I did measure,
without a display: a one-page print made after the failed hierarchical print is the same
file, line for line apart from the date, as one made before it
(`/home/analog/bks/C/v/c2_p_set.tcl`, log `c2/probes/c2_p_set_nogui.log`), so the page set
left behind does not reach a plain print there. The cure would be the two restores at that
return. I did not make it: another cause, a third file, and no row I could write in the time
box.

## The whole break table again, on the closed sources

Suite without a display unless said; names as in `c2/brk/breaks.py` (the fix agent's and the
verifier's, with `psdraw` and `who` added).

- guard out of `pop_undo()`: D5a, D5b red.
- the hand-over to `mem_push_undo()` out of `push_undo()`: E0, D2b, D2c red.
- the `return` after the hand-over out: C1 (both kinds), E0, E1, E2, E3, E5, E7, D1, D2a, D2b,
  D2c, D3, D3r, D6, W1, F1, D5b, D4b red.
- `xctx->pop_undo = mem_pop_undo` out of `undo_dir_failed()`: E0, E1, E2, D1, D2a, D2b, D2c red.
- `xctx->push_undo = mem_push_undo` out: C2 (both kinds), E1, E2, E4, E5, D1, D2a, D2b, D2c,
  W1, F1 red.
- `xctx->undo_type = 1` out: E0, D2b, D2c red.
- `statusmsg_hold()` out: E3 red.
- `tclsetvar` out (display): E6, W1 red.
- the `no_undo` test out of `init_undo()`: D2a, D2b, D2c red.
- process id out of the seed: N1, N3 red. Alphabet a pointer again: N2 red.
- guard out of `sig_handler()`: D4a red.
- `undo_dir_failed()` setting `no_undo` instead of the memory engine: E0, E1, E2, D2b, D2c, D3,
  D3r, D6 red.
- the test out of `ps_draw()`: F1, F2 red.
- the old wording in `undo_dir_failed()` (display): W1 red.
- pairs of layers: the flag and the name test of `init_undo()`: D3, D3r red. The flag and the
  name half of `pop_undo()`'s test: D5b red. The flag and the name test of `delete_undo()`:
  D6 red.
- no row red, each alone, as the suite's header now says of the layers: the name test in
  `delete_undo()`, the `undo_initialized = 0` beside it, `init_undo()` marking the context
  initialised after a failure, the name test in the first line of `init_undo()`, the name
  half of `pop_undo()`'s test. And without a row on either arm: `clear_undo()` in
  `undo_dir_failed()`, and the `delete_undo` and `clear_undo` pointers handed to the memory
  engine.
- nothing broken, at the end: 28 checks without a display, 29 with one.
