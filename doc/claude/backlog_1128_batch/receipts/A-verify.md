# Crew A, verify — issue 1719 (a position nothing bounds)

Verifier of the backlog batch of 2026-11-28, on the fix agent's uncommitted work in
`/home/analog/bk19` (base `21480dcfc`). I changed no product code and no suite in the clone; this
receipt is my only write there. Probes, logs and break outputs are in `/home/analog/bks/A/v/`.
Verdict: the stage's promise holds on everything I measured; two findings graded **should**, three
notes, no blocker.

## What I measured

**The diff.** Read in full: `src/scheduler.c` (`scheduler_insert_pos()`, `scheduler_logic_level()`,
the `rect`, `line`, `wire`, `logic_set`, `logic_set_net` arms, the four `select` arms, the
`test_store_pos` seam), `src/store.c` (`store_insert_pos()` and its five call sites),
`src/actions.c` (`place_symbol()`), the suite, its child helper, the registration, the fixture
repair of `test_getprop_index_bounds`, the manual page and the two notes files. A scan of every
call of `storeobject()`, `wire_store()`, `store_arc()`, `store_poly()` and `place_symbol()` in
`src/*.c` confirms the fix agent's statement: only the three doors and the seam pass anything but
the constant -1. A scan of the tree for callers of the three doors with a fifth argument
(`/home/analog/bks/A/v/pos_callers_all.txt`) found no caller left with a position past the end;
`tests/stable_handles/gfx_body.tcl` passes position 1 on a layer that holds three rectangles.

**The issue's table on the base, then on the clone.** One process per call, each call once plain
(`env -u DISPLAY AUDIT_DISPLAY=private timeout 400 tests/headless/gated_xschem.sh --nogui --pipe -q
--nolog --script /home/analog/bks/A/v/table_child.tcl`) and once under valgrind (the brief's
valgrind spelling), driven by `/home/analog/bks/A/v/table_run.sh <tree> <tag>`.
On `/home/analog/bkb` (`table_base.out`) every one of the twelve calls is accepted and every one
shows the defect: position 1 leaves a zero object in the file for all three verbs (rc 0, no valgrind
report); `rect … 100` and `line … 100` end with rc 134 and four valgrind reports each; `rect …
100000` and `line … 100000` die inside the call (rc 1, nothing saved); `rect … -5` saves garbage
coordinates (`B 4 3000 -35 3000 5 {}`, ten reports); `line … -5` rc 134; `wire … 100` and `wire …
100000` save `N 0 0 0 0 {}` (the second with sixteen reports); `wire … -5` dies (rc 1, 170
reports). The exact rc and report count of a row differ from the issue's table in places
(`rect … 100000` was rc 0 there, rc 1 here), as an out-of-bounds write does from run to run.
On `/home/analog/bk19` (`table_fix.out`) all twelve are refused with a Tcl error, the process ends
with rc 0, valgrind reports nothing, the sheet is unmodified (`VT modified=0` twelve times) and the
saved file holds no record of that type.

**The new suite, both arms, in the clone.** `env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh --nogui test_obj_pos_bounds_1719`: PASS, 194 checks. The same without
`--nogui` (private Xvfb from :200, openbox): PASS, 194 checks. No `skip:` line on either arm
(valgrind is installed, so band M ran). Outputs `suite_nogui.out`, `suite_disp.out`.

## Breaks made on purpose

All in the throwaway copy `/home/analog/bk19v`. Method: one patch
(`/home/analog/bks/A/v/vbrk_patch.py`, every replacement asserted to match exactly once) makes each
guard switchable through the environment variable `VBRK`, one rebuild, then the suite once per
switch (`/home/analog/bks/A/v/brk_run.sh`, sequential, outputs in `brk/`, summary
`brk_summary.out`). With `VBRK` empty the patched binary scores 194 checks, all pass. The method was
cross-checked with one real deletion and rebuild (the `store_insert_pos()` line of `store_arc()`
removed): the same rows turned red (S4 and M1).

Every guard has a row, with one exception (finding V1):

- the door check taken out of `rect`: T1 to T4 and V1; of `line`: T5 to T8 and V2; of `wire`: T9 to
  T12 and V3;
- `scheduler_insert_pos()` letting negatives through: T4, T8, T12; letting everything from 0 up
  through: the nine other T calls and V1 to V3; accepting count + 1: T1, T5, T9 and V1 to V3;
  refusing the append slot: V1 to V3; refusing -1: V1 to V3; truncating the number to an `int`
  before the test: V1 to V3 (the three "refused, not wrapped" legs and the two after them);
- `push_undo()` before the refusal: the leg "one undo after the refusal takes back the fifth
  object" of V1, V2 and V3, and nothing else; `set_modify(1)` before the refusal: the "left the
  sheet unmodified" leg of all twelve T calls, and nothing else;
- `scheduler_logic_level()` bypassed for `logic_set`: F6, V4, M1; for `logic_set_net`: F5, V4, M1;
  its lower bound dropped: V4; its upper bound dropped: F5, F6, V4, M1; the old spelling 4 refused:
  V4;
- the old order of the test in `select line`: F1 and M1; `select rect`: F2 and M1; `select arc`:
  F3 and M1; `select poly`: F4 and M1;
- `store_insert_pos()` bypassed at one call site: `store_arc()` S4 and M1, `store_poly()` S5 and
  M1, `storeobject()` LINE S2 and M1, `storeobject()` xRECT S1 and M1, `wire_store()` S3 and M1;
  its lower bound dropped: S1 to S5 and M1; its upper bound dropped: S1 to S5 and M1; its `dbg`
  line removed: the "says so on stderr" leg of S1 to S5;
- `place_symbol()` back to `pos==-1`: S6 and M1;
- **`store_insert_pos()` accepting count + 1: no row turns red, 194 checks pass** (finding V1).

## Neighbours run in the clone

Without a display, all PASS: `test_getprop_index_bounds` (103), `test_perform_action_change_elem_order`,
`test_shape_draw_gate` (421), `test_placement_wire_gate` (187), `test_placement_preview_doors` (206),
`test_selflog_grep_guard` (391), `test_home_isolation` (120), `test_registered_banner_1626` (10),
`test_suite_watchdog_1403` (40), `test_upstream_memsafety_port` (13), `test_issue_stamp` (102),
`test_replay_door_1619` (63). On the private display: `test_getprop_index_bounds` PASS (103),
`test_grid_toggle_sel_gc` PASS (10), `test_create_instance` PASS; `test_placement_wire_gate`
self-skipped; `test_shape_draw_gate` and `test_placement_preview_doors` TIMEOUT after 200 s (note
V4: the base does the same, and neither is registered for that arm). Outputs `neigh_nogui.out`,
`neigh_disp.out`.

## Attack

- **Both undo engines** (`p_attack.tcl`, clone, without a display: 266 legs, none bad;
  `p_attack_fix_nogui.out`). For `xschem undo_type disk` and `memory`, and for each of the three
  verbs: the refusal, the count unchanged, one undo takes back the last real object, redo brings it
  back, an insert at 0 and its undo, forty refusals in a row store nothing. The same legs passed on
  the private display before that run stopped in my own context section (below). On the base the
  probe scores six bad legs and the process dies (rc 1).
- **Number spellings** (same probe): 37 spellings a verb. Refused: 3 on a count of 2, -2, both `int`
  limits, 4294967294 to 4294967297, 8589934591, 8589934592, -4294967295 to -4294967297 (the
  negatives `atoi()` wrapped to 1, 0 and -1), both `long` limits and numbers beyond them, ` 3`,
  `+3`, `3.0`, `3e0`. Accepted as before the fix: `0x10` and `-0` (0), `1e9` and ` 1` (1), `2abc`
  and `+2` (2), `-1x` (-1), the empty string and `-` (0).
- **Tabbed interface on and off** (`p_ctx.tcl`, clone, private display: 24 legs, none bad;
  `p_ctx_fix_disp.out`). With five rectangles in the first context, a second one is opened as a tab
  (tabbed on) and as a window (tabbed off): position 3 is refused there for all three verbs, the
  message counts the second context ("which holds 0"), that context stays unmodified, the first is
  untouched; back in the first, position 3 is accepted, position 7 is refused naming 0 to 6, and one
  undo takes back the sixth. My first version of this section opened the same file in the second tab
  and hung on the display arm; that was the probe's fault. I stopped my own xschem process (found by
  the probe's path in its command line) and wrote `p_ctx.tcl` with a second file and a deadline.
- **The wording** (`p_msg.tcl`, `p_msg_fix.out`): `xschem rect 4 0 0 100 100` answers *xschem rect:
  position 100 is not in the array of rectangles on layer 4, which holds 0: give -1 to append, or a
  position from 0 to 0. Usage: xschem rect x1 y1 x2 y2 [pos] [propstring] [draw] (the layer is the
  current one: xschem set rectcolor <layer>)*. It names the cure. `xschem set rectcolor` clamps its
  number to the layer table, so the cure cannot lead outside it.

## Findings

**V1 (should) — the upper edge of the store factories' bound is held by no row.** With
`store_insert_pos()` accepting `pos <= count + 1` (switch `clamp_plus1` in the throwaway copy) the
suite scores 194 checks, all pass, while `xschem test_store_pos <type> 3 300` after two appends
leaves a zero object in the saved file and loses the real one for rect, line, wire, arc and polygon
(`VBRK=clamp_plus1 … gated_xschem.sh --nogui --pipe -q --nolog --script
/home/analog/bks/A/v/p_edge.tcl` in `/home/analog/bk19v`, output `p_edge_plus1.out`: `B 4 100 … ;
B 4 200 … ; B 4 0 0 0 0 {}`). That is the first row of the issue's own table (`rect … 1` on an
empty layer), which the suite holds at the door (T1, T5, T9) and not at the factory: band S stores
at 7, 100000 and -5 on a count of 2. On the clone as built the edge is right (`p_edge_fix.out`).
Cure, tried in the throwaway copy: `set opb_seam_pos {3 7 100000 -5}` in
`tests/headless/obj_pos_bounds_child.tcl`. The suite then scores 217 checks, all pass, on the fix,
and S1 to S5 turn red with the edge off by one (`cure_edge_control.out`,
`cure_edge_clamp_plus1.out`).

**V2 (should) — two doors of the index family were missed: `xschem raw value <node> <point>
<dataset>` and `xschem raw values <node> <dataset>` read `raw->npoints[dataset]` with no upper
bound on the dataset.** With a results file loaded (one dataset, 59 points:
`tests/headless/data/probe_1724_tran.raw`), under valgrind and one process a call
(`/home/analog/bks/A/v/raw_run.sh <tree> <tag>`, child `raw_child.tcl`): dataset 1 and dataset 7
give `Invalid read of size 4` in `xschem_cmds_r`, dataset 100000000 kills the process. The same on
the base and on the clone (`raw_base.out`, `raw_fix.out`). The fix agent's sweep lists both
spellings, but it ran with no results file loaded (its receipt says so), so these arms were never
reached. `raw set` already tests `dataset < xctx->raw->datasets`; `raw points`, `raw pos_at`,
`raw rekey`, `raw switch` and `raw totals_as_op` came back clean. Cure, tried in the throwaway
copy: `dataset < raw->datasets` added to the test of the `value` arm, and the `values` arm reading
`npoints[dataset]` only for `dataset < raw->datasets` (zero points otherwise). All probe calls are
then clean and dataset 0 still answers (`raw_cure.out`). It needs a row of its own with that
fixture, one process a call plus a valgrind leg, as band F does for the layer.

**V3 (note) — a number too big for a `long` is echoed as the limit, not as typed.** `xschem rect 0
0 100 100 99999999999999999999` answers "position 9223372036854775807 is not in the array …"
(`p_msg_fix.out`). The refusal is right; only the echo differs from what the user wrote. Cure:
print the argument string instead of the converted number.

**V4 (note) — `test_shape_draw_gate` and `test_placement_preview_doors` do not end on a display.**
Under `run_suites.sh` without `--nogui` both are TIMEOUT after 200 s in the clone. Run with a 70 s
bound on the private display they stop at the same line on the base and on the clone (71 and 45
lines of output, last rows "B rect + add_graph: ESC leaves fixture whole" and "B5 undo: the real
edit survived"; `hang_*.out`). Both are in `hcases` only, so nothing gates that arm. Not caused by
this fix; a defect of the two suites for the driver to file or drop.

**V5 (note) — stray files in the base tree, not crew A's.** `/home/analog/bkb/untitled~.sch`,
`untitled-1~.sch` and `untitled-2~.sch` (git-ignored, one wire `0 0 100 0` each) were rewritten at
01:49:21 while the only process of mine was a probe running in `/home/analog/bk19`; the earlier
pair the fix agent reported (01:22:40) coincides to the second with crew C's verifier's base runs
(`/home/analog/bks/C/v/base_suite_*.log`). I did not touch them.

## The user's decisions, confirmed as the fix agent described them

A position that is not a number is still read as 0: `xschem wire 0 500 100 500 {lab=x}` on a sheet
with one wire returns without error, stores the new wire at index 0 and drops the attribute
(`p_msg_fix.out`: `wire0=0 500 100 500 lab0={}`). The test seam `xschem test_store_pos` ships in the
binary. Both are the user's to rule, as the fix receipt says.

## What I left in other trees

My four runs of the two hanging suites (two on the base, two on the clone) were ended by `timeout`
before the suites could remove their scratch, which left four directories under
`tests/headless/.scratch/` in each tree (git-ignored). I removed exactly those eight, identified by
name and by the second they were created. `/home/analog/bk19v` is left in a broken-on-purpose state:
the `VBRK` switches, the trial bound of V2 in `src/scheduler.c` and the extra position of V1 in the
child helper.

## Not checked

The full regression (the driver's). Anything on `:0` or the user's screen; the suite has no pixel
row, and the rect verb's ellipse draw the fix agent handed over was not looked at. The `skip:` path
of band M (valgrind is installed). Whether upstream shares the defect. The index family beyond the
raw verbs above: the graph verbs (`get graph_*`, `graph_marker`, `wave_hilight`, `cursor`) were not
measured with a results file and a graph on the sheet. `test_store_pos instance` with a valid
position inside the array (the insert branch of `place_symbol()`, which no caller reaches). An
edge-specific break for position -2 at the door and at the factory (only "all negatives pass" was
broken, held by the -5 rows). The breaks were run-time switches with one real deletion as a
cross-check, not thirty rebuilds. The tab and window contexts were measured for the refusal and the
count only, with the disk undo engine.
