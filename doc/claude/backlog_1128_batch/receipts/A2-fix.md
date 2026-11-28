# Receipt A2-fix — issue 1719, the verifier's two findings closed

Crew A, close agent, 2026-11-28. Clone `/home/analog/bk19` on `21480dcfc`, nothing committed.
Base build `/home/analog/bkb`, not edited. My probes, logs and break outputs are in
`/home/analog/bks/A/c/`. The verifier's files in `/home/analog/bks/A/v/` were read and run, not
changed (its `table_run.sh` wrote twelve new output files there under the tag `close`).

Both findings graded **should** are cured, each with rows seen red first. Nothing is left in
`not_closed`. The three notes (V3, V4, V5) are left as they are.

## V1 — the upper edge of the store factories' bound had no row

Reproduced. The suite as the fix agent left it, run with the throwaway copy's binary and the
verifier's switch (`cd /home/analog/bk19v && VBRK=clamp_plus1 env -u DISPLAY
AUDIT_DISPLAY=private timeout 400 tests/headless/gated_xschem.sh --nogui --pipe -q --nolog
--script /home/analog/bk19/tests/headless/test_obj_pos_bounds_1719.tcl`): `RESULT: ALL PASS (194
checks)` (`v1_pre_clamp_plus1.out`). The verifier's `p_edge.tcl` on that binary: the saved file
holds `B 4 100 … ; B 4 200 … ; B 4 0 0 0 0 {}` for rect, and the same zero object for line, wire,
arc and polygon (`p_edge_pre_plus1.out`). On the clone as built the edge was already right
(`p_edge_pre_bk19.out`), so this finding needed rows and no product change.

Cure, in `tests/headless/obj_pos_bounds_child.tcl`: `opb_seam_pos` is now `{3 -2 7 100000 -5}`.
After two appends, 3 is one past the append slot, which is the first row of the issue's table at
the factory. I added the mirror edge in the same pass, because it is the same hole with the same
cause and the verifier listed it as not checked: -2, one below the word that appends, at the
factories (the same list) and at the three doors (`opb_door_edge {-2}`, rows T13 to T15 of the
suite, one process a call with the same five legs as the table). The door legs run in a process
of their own because on the base build `xschem wire … -2` kills the process; my first version put
that leg in band V and the base run took the suite with it. To share the legs, the body of the
table's loop became the proc `door_row` in the suite; its legs and the ids T1 to T12 are
unchanged.

## V2 — `xschem raw value` and `xschem raw values` read the point count of a dataset the file does not hold

Reproduced on the clone before the cure with the verifier's runner and child, one process a call
under valgrind (my copy `raw_run.sh` differs from the verifier's only in where it writes):
`raw_pre.out` is the verifier's `raw_fix.out` line for line. Datasets 1 and 7 give `Invalid read
of size 4` in `xschem_cmds_r` and the process lives; dataset 100000000 kills the process (valgrind
rc 1, no `VR end` line), for both verbs. Without valgrind the base and the unfixed clone show it
too: `xschem raw values v(out) 1` on the one-dataset fixture answered some thirty thousand zeros
(the number that lay behind the array, different each run) and `xschem raw value v(out) 0 1`
answered `0`.

Cure, in `src/scheduler.c`, the two arms of `xschem_cmds_r`: the `raw value` arm tests `dataset <
raw->datasets` before it reads `raw->npoints[dataset]`, and the `raw values` arm reads
`npoints[dataset]` only for `dataset < raw->datasets`, with zero points otherwise. That is the
bound `raw set` and `raw points` already had. A dataset the file does not hold answers nothing and
raises no error, which is what `calc::overshoot` (`src/calculator.tcl`) records as measured and
builds on; for `raw value` such a call falls to the cursor arm, as a point the file does not hold
always did (that arm's own defect is issue 0920, not touched). No usage text changed, so the
manual page is not edited.

After the cure all seventeen calls of the verifier's probe are clean: valgrind rc 0, no report,
the `VR end` line present (`raw_post.out`, and again on the final binary `raw_final.out`).

Rows: band **R** of `test_obj_pos_bounds_1719`, with the fixture the verifier used
(`tests/headless/data/probe_1724_tran.raw`, one dataset; the suite reads the point count from the
file's own header). R1 to R6 make one call a process: each verb far out (100000000), at dataset 1
(the first one the file does not hold, so the edge) and at 7. Legs: the file was read and holds
one dataset, the call answers nothing without an error, the process is alive. R7 to R10 hold that
a dataset the file holds, and -1 for all of them, still answer through both verbs. Band **M**
(valgrind, one process) now makes the door-edge calls and the six raw calls too, and has a third
leg: the raw calls were made with the results file loaded. That leg is there because a raw call
with no file loaded is refused before its arm, which is how the first sweep missed these doors.
The child got a mode `raw` and the proc `opb_raw_load`; the calls are the lists `opb_raw_far` and
`opb_raw_near` there, shared by the rows and the valgrind leg.

## Red first

On the base build, the brief's spelling (`cd /home/analog/bkb && env -u DISPLAY
AUDIT_DISPLAY=private timeout 400 tests/headless/gated_xschem.sh --nogui --pipe -q --nolog
--script /home/analog/bk19/tests/headless/test_obj_pos_bounds_1719.tcl`): `RESULT: 206 FAILED (79
passed)` (`suite_base_nogui.out`). Of the new rows: T13 to T15 red on every leg (rect and wire
die, line ends with rc 134 and a zero line in the file); R1 and R2 red (the process dies); R3 and
R5 red (answers that are not empty); R4 and R6 green there, as expected of a read inside the heap;
R7 to R10 green, as they should be (a kept behaviour); the new S legs red only because the base
has no seam.

Breaks made on purpose in the throwaway copy `/home/analog/bk19v`, each alone on sources copied
fresh from the clone (plain `cp`, so `make` rebuilt), a real edit and a rebuild, then the clone's
suite file run with that binary without a display (`brk.sh`, `brk.py`, outputs `brk/<name>.out`,
summaries `brk_summary_1.out` and `brk_summary_2.out`). The control, no edit, scored 285 checks,
all pass.

- `a_raw_value_nobound` (the new term taken out of the `raw value` arm): R2 (two legs), R5, and
  two legs of M1.
- `b_raw_values_nobound` (the `raw values` arm back to reading `npoints[dataset]` unasked): R1
  (two legs), R3, and two legs of M1.
- `c_raw_value_edge` and `d_raw_values_edge` (`dataset <= raw->datasets`): R5 and R3
  respectively, and "no invalid read or write" of M1 (valgrind rc 42).
- `e_raw_value_tight` (`dataset < raw->datasets - 1`): both legs of R9.
- `f_raw_values_tight` (the same in the `raw values` arm): both legs of R7; R8 and the second
  legs of R9 and R10 follow it, because they compare with the value R7 read.
- `g_store_plus1` (`store_insert_pos()` accepting `count + 1`, the verifier's finding as a real
  edit): S1 to S5 at position 3, two legs each (the file reads `100 200 0`, and the factory says
  nothing). S6 stays green, as it should: `place_symbol()` has its own bound.
- `h_store_minus2` (`store_insert_pos()` accepting -2): S1 to S5 at -2, three legs each, and all
  three legs of M1.
- `i_door_minus2` (`scheduler_insert_pos()` accepting -2): T13, T14 and T15, four legs each. The
  "alive" leg stays green there because the factory's clamp holds the write.

The verifier's own switch matrix, run again against the suite as it is now: I put the verifier's
three switchable sources back in the throwaway copy (saved before my breaks in
`bk19v_verifier_src/`, compared byte for byte afterwards), rebuilt, and ran its `brk_run.sh` with
the clone's suite file and `clamp_plus1` added to the list (`vbrk_run.sh`, `vbrk_summary.out`).
With no switch: 285 checks, all pass. Each of the twenty-nine switches of its list is red in the
rows the verifier named (plus T13 to T15 where a door or the lower bound is off, and the new S
legs). **`clamp_plus1`, which scored 194 checks all pass before, is now `RESULT: 10 FAILED (275
passed)`: S1 to S5, two legs each.**

## What was measured on the closed clone

Build: `make -C src` after the last C change compiled `scheduler.c` and linked, with no warning
(`make1.log`, `make2.log`; the second is a comment-only change). `make -C src` now answers that
there is nothing to do. Only `scheduler.c` changed in this pass.

The suite, through `run_suites.sh`, after the last change to it:
`env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh --nogui
test_obj_pos_bounds_1719` answered `PASS … RESULT: ALL PASS (285 checks)`, and the same without
`--nogui` (private Xvfb from :200, openbox) answered `PASS … RESULT: ALL PASS (285 checks)`
(`final_nogui.out`, `final_disp.out`). No `skip:` line on either arm (valgrind is installed). The
direct run ends with `OVERALL: ok (285 checks)` and then `RESULT:` as the last line
(`suite_fix_nogui_2.out`).

The verifier's probes, each run again on the closed clone:

- `raw_run.sh` (finding V2): seventeen calls, all clean (`raw_final.out`).
- `p_edge.tcl` (finding V1): for rect, line, wire, arc and polygon, positions 3 and -2 are
  appended and the file holds the three objects in order (`p_edge_final.out`).
- `table_run.sh /home/analog/bk19 close` (the issue's table, plain and under valgrind): all twelve
  calls refused (`VT call rc=1`), plain rc 0, valgrind rc 0 with no report, no record of that type
  in the file (`table_close.out`).
- `p_attack.tcl` without a display: 266 legs ok, none bad, `PA summary bad=0`
  (`p_attack_nogui.out`).
- `p_attack.tcl` on the private display, bounded at 90 s: 267 legs ok, none bad, then it stops in
  its own section C and my bound ends it (rc 124). The verifier saw the same and called it the
  probe's fault; `p_ctx.tcl` is its replacement. No process was left behind.
- `p_ctx.tcl` on the private display (tabbed interface on and off): 24 legs ok, none bad
  (`p_ctx_disp.out`).
- `p_msg.tcl`: the same sentences as in the verifier's receipt, among them the echo of note V3
  (`p_msg.out`).
- Not run again: the verifier's runs of `test_shape_draw_gate` and
  `test_placement_preview_doors` on the display arm (note V4: 200 s each to a `TIMEOUT` that the
  base shows too, and nothing of mine touches them).

Other suites in the clone, `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh`.
Without a display, all PASS (`neigh_nogui.out`): test_getprop_index_bounds (103),
test_divis_zero_1628 (142), test_calc_eval_text (109), test_zero_point_pos_at_0852 (41),
test_zero_point_raw_0836 (74), test_calc_cross (187), test_calc_engine (335), test_calc_measure
(502), test_registered_banner_1626 (10), test_issue_stamp (102), test_suite_watchdog_1403 (40),
test_home_isolation (120). The calculator and zero-point suites are there because they call the
two raw verbs with a dataset. On the private display, all PASS (`neigh_disp.out`):
test_getprop_index_bounds (103), test_calc_cross (187), test_divis_zero_1628 (142).

`tclsh tests/headless/issue_stamp.tcl` answers `ISSUE-STAMP: ok (0 problems)`; the stamp line is
unchanged (`claim=fixed … fix=taken open=1 by=backlog1128-A`). `git status --short` lists the same
nine modified files and three untracked entries as after the fix agent; HEAD is `21480dcfc`, no
stash.

## Files changed in this pass

`src/scheduler.c` (the `raw value` and `raw values` arms of `xschem_cmds_r`),
`tests/headless/test_obj_pos_bounds_1719.tcl`, `tests/headless/obj_pos_bounds_child.tcl`,
`tests/run_regression.tcl` (one sentence of the fix agent's note under `hcases` names the raw
rows; the two registrations are untouched), the issue file (the two raw doors under "What was
built", bands T, S, R and M under "The rows"), `doc/claude/TEST_LESSONS.md` (two entries at the
end of §1: a bound is held by rows on its edges; a sweep of a verb's doors runs with the state the
arm needs), and this receipt. `src/store.c`, `src/actions.c`, the manual page and
`doc/claude/WIRING.md` are as the fix agent left them.

## Not measured, not done

- The full regression (the driver's). The registration is unchanged, so the trailer moves by
  nothing more than the fix agent said.
- The `skip:` path of band M (valgrind is installed here).
- `xschem raw value` with a dataset the file does not hold **while cursor b is published**: the
  call then falls to the cursor arm and answers the cursor's value, as it does for a point the
  file does not hold (issue 0920, open). I measured it only with no cursor (empty answer).
- The graph verbs with a results file and a graph on the sheet, which the verifier listed as not
  checked. I started no hunt.
- Notes V3 (a number too big for a `long` is echoed as the limit), V4 and V5: untouched.
- No quiz question: no user-facing feature.
- Time: this pass took about fifty minutes against a box of thirty; the extra went into the nine
  real breaks and the re-run of the verifier's switch matrix.

## What I left in other trees

`/home/analog/bk19v`: the verifier's switchable sources are back and built, so it is in the state
the verifier's receipt describes (its copy of the child helper still carries the verifier's trial
list). `/home/analog/bkb`: nothing written by me that git sees; its three `untitled*~.sch` files
are the ones the verifier reported (01:49:21). In the clone I removed two git-ignored leftovers of
my own runs, identified by time and pid: `tests/headless/.scratch/_suitecwd_3515518` (the
display run of `p_attack.tcl` that my bound ended) and `untitled~.sch` at the root (written at
02:21:58, in the last seconds of my display run of the neighbour suites, holding one graph
rectangle). The deliberate
crashes of the base run and of the breaks left `/tmp/xschem_emergencysave_*` directories; like
the fix agent I left them, having no way to tell mine from another crew's by identity.

## Decisions that are the user's

1. **What a dataset the file does not hold should answer.** `xschem raw value` and `xschem raw
   values` answer nothing and raise no error, as before the cure when the heap was kind, and as
   `raw points` and `raw set` do. The alternative is a Tcl error that names the cure ("the file
   holds N datasets: give 0 to N-1, or -1 for all"). I did not build it: `calc::overshoot` tests
   for the empty answer, and other callers may too. If the user wants the error, rows R1 to R6
   change their second leg and the Tcl callers need a look first.
2. The two decisions of the fix agent's receipt (a position that is not a number; the test verb
   in the product) stand as described there.

## New defects

None of my own. A stray `untitled~.sch` written into the clone's root by a registered suite on
the display arm (test_calc_cross or test_divis_zero_1628, by the time and by the graph rectangle
the file holds; the second ran last) is the same kind of leftover the verifier's note V5 reports
in the base tree; I did not look for the line that writes it.
