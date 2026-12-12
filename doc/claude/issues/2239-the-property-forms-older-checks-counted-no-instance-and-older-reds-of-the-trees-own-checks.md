# 2239 — The property form's older checks counted no instance of their bench; older reds and flakes of the tree's own checks

**STAMP:** `v1 claim=partial tree=503fe897f stamped=2026-12-12 fix=partial open=4`

Item X of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
two open cards the first batch found, each answered by its recommendation
(`looked-into-the-red-row-of-the-property-forms-own-older-checks-is-the-checks-fault-test-only`:
`path`; `older-reds-and-flakes-of-the-trees-own-checks-met-beside-the-round-test-only`:
`build`). The first is built (part 1 of the item); the second is part 2 of the item, the
section "The older reds and flakes, by name" below. The look that found the first is
`/home/analog/gbs15/driver/look12_P.md` (thing 2). The receipt is
`doc/claude/left_1915_batch/receipts/R12-X-fix.md` (its `# Part 2` for the second card); the
probes and logs are in `/home/analog/gbs15/R13/X/` and `/home/analog/gbs15/R13/X2/`.

**Nothing a designer sees changes.** Checks, their two lists and their papers change; no
line of xschem is touched.

## What a user did and saw

The property form has checks of its own, older than the regression's lists:
`tests/property_form/wrap.tcl`, which reads the rows of `tests/property_form/body.tcl`. Its
block PF9 is the one the file calls the release gate: over every device of a real bench, a
form opened and closed with no edit leaves the property string byte for byte (row PF9b), and
every token of the symbol's template survives being written back (row PF9c). Row PF9a wants
that more than fifty devices were looked at.

Started the way every check is started now, through `tests/headless/gated_xschem.sh` from
the tree's root, row PF9a was red and the two rows after it were green. The bench was named
by a path that begins `../`, read against the working folder; it holds only when xschem is
started in `src/`, as the file's header still says. From the root the path names no file,
`xschem load` of a file that is not there gives an empty sheet, and the block looked at no
device at all: PF9a said so, and PF9b and PF9c passed over nothing.

## What it does now

The bench is found from the script's own folder (`$::pf_dir`, which `wrap.tcl` sets), so
the block reads `xschem_library/examples/mos_power_ampli.sch` of the tree wherever xschem
is started. Rows PF9a, PF9b and PF9c pass over the bench's devices on a display and without
one; the verdict file of a display run differs from the one before in the line of PF9a
alone. Where the bench is not found after all (the sheet holds no instance), row PF9a is red
with a sentence that says so, and that the two rows after it looked at nothing.

## How it is built

`tests/property_form/body.tcl`: the `xschem load` line of block PF9, one line and its
comment; row PF9a's sentence for an empty sheet.

## The older reds and flakes, by name (part 2)

Each was run as it stood, on the arm it was red on, with this tree's xschem and with the
xschem of the code before the batch: every one was the same on both, so none is the batch's.
For each the first question was whether the check or the product is at fault.

**A suite that needs a display, or the session log, and was started without it.**
`test_select_at`, `test_action_log_dispatch`, `test_gesture_end_log`,
`test_context_menu_log` and `test_snap_bindkeys` need a display and the session log;
`test_readonly_action_dispatch`, `test_multi_window`, `test_load_window_routing`,
`test_cadence_drag` and `test_wire_vertex_grab` need a display. Without a display each
died at its first window command (`invalid command name "focus"`, `"winfo"`), printed no
verdict, and the launcher said NORESULT; on a display without a log the first five went
red at `action log open` or died reading a log that was not there. The checks' fault.
Each now calls `arm_need` (`tests/headless/arm_need.tcl`) before its first window command:
without what it needs it prints one `skip:` line that names what it needs and the armed
spelling (`tests/headless/run_suites.sh [--logdir] <suite>`), then `RESULT: SKIP (...)`,
and ends. For a missing log the line is `RESULT: SKIP (no log)`, which the launcher answers
by running the suite once more on the same arm with a log, so on a display the rows run.
A start that asked for a log and has none is not excused: the row `action log open` is
red as before. `test_load_window_routing` ran ten of its rows on one sheet without a
display and was red at four that need a second window; it is one of the ten now.

**A verdict no launcher read.** `test_hi_descend` printed a sentence of its own
(`hi_descend headless: all checks passed`) and `test_readonly_action_dispatch` a word of
its own; `run_suites.sh` said NORESULT on every arm with every row green. Both print the
gate's banner now (`OVERALL: ok (<n> checks)`, then `RESULT:`), beside their own line.
The other suites named here print it too.

**`test_cadence_drag`, two rows; the check.** `Ctrl+drag leaves wires behind` and
`non-cadence plain drag leaves wires behind` counted every wire whose coordinates differ,
by its place in the list. No wire moved: the gate came to rest with a pin on a wire that
stayed where it was, and xschem broke that wire in two there, as it does for any pin that
lands on a wire. The rows compare what the wires cover now (`wire_cover`), so a break
where a wire lay changes nothing and a wire that went with the gate, was added or was
taken away does; a third row holds the instrument itself. Their sibling `plain drag
carries attached wires` counted the same way and could not fail (a detached drag passed
it); it uses the same instrument now and wants what the wires cover to have changed.

**`test_wire_vertex_grab`, one row; the check.** Its "stock" case set the cadence switch
off and wanted a free wire end not to be grabbed. Fluid editing came after the suite, is
on by default, and gates that grab by itself. The row sets both switches off now, and a
new row holds what the default does: cadence off, fluid editing on, the end is grabbed.

**`test_op_param_store_1245`, row PK1; the check.** The row's first reading is "nothing
set answers empty", and it set nothing: a caller whose shell exports `PDK` handed that
name to the launch, and the row was red for that caller on every arm. The row now reads
the inherited name (it must answer itself), takes it away, and goes on as before.

**`test_calc_selector_names`, row PK11 on a display; the check.** The band is about the
arm without a display and its fixture row wants `winfo` absent, which a display never
gives. On a display that row is one `skip:` line naming `--nogui`; without a display it
is the row it was.

**`test_ase_core`, rows NT17 and NT18 with the session log on; the check.** With the
notice channel taken away the fallback's one sink is the session log. The rows wanted an
empty sink list, which is right with `--nolog`; with a log the honest list is `log`. Each
row wants the arm's list now, and with a log also that the notice is in the file.

**The saved-results suite of issue 1705, rows SVR0 and SVR10 under a path with a capital
letter; the check, on a limit that is the simulator's.** xschem hands the simulator the
OP dump's path in lower case, all of it, because the simulator folds a redirect's path,
folders included (`op_annot::opdump_path`; the sentence of `op_annot::opdump_read` says
so). The fixture plants the dump where the simulator would write it. Under a tree whose
path has a capital that is a twin folder beside the real one: the two rows looked in the
real one, and every run left twenty files in the twin, outside the tree. The lowercased
path is not changed. Where its scratch root has a capital the suite takes a root without
one (a folder of that run's own, its process number in the name, under `$TMPDIR`, else
`/tmp`), says so in a `note:` line, takes the folder away at its end, and a new first row
of band SVR0 holds that the planted dump is inside the scratch. That a run folder with a
capital loses nothing but speed, and what a saved result under a capital did lose: Open 1
and issue 2199.

**`test_action_replay.sh`, one row; the check.** It wanted the placed symbol's name in
braces in the session log; the log writes `xschem instance lab_pin.sym ...`, the same Tcl
word, and the replay rows below it pass on that line. The row takes both spellings.

**Row W7 of `test_ase_run_says_no_netlist_1984`, a flake; the check, cause found.** The
row read the stacking order in the moment the refusal's sentence went up. The session
window comes forward by a `raise` that the window manager carries out in its own time;
read at once, the order could still be the old one (the one record of the flake has
exactly that value wrong). With the product's raise put 300 ms late in memory the row as
it was is red every time with that same value. The row now waits, bounded, for the order
and then reads it; a session window that never comes forward is still red.

**Rows H7 and H2b of `test_home_isolation`: not made red.** See Open.

**Two small things of the launchers.** `tests/headless/full_audit.sh` started
`test_descend_doors_1228` and `test_shape_draw_gate` without a display only; both run on
one since issue 2217 and are out of its `nogui_tests` string. The property form's checks
wrote their verdict to the fixed file `/tmp/sh_pf_test.log`, whoever ran them; each run
has a file of its own now (`PF_VERDICT`, else `sh_pf_test.<pid>.log` under `$TMPDIR`, else
under `/tmp`) and prints its path and counts.

**In the lists.** `test_arm_need_2239` (new), `test_hi_descend` and
`test_op_param_store_1245` are in both lists; the ten display suites are in `dcases`
alone; `test_calc_selector_names` and `test_ase_core` gain their display arm.

**As the regression starts them.** The regression starts a case from `tests/` with a
relative script path, and a display lane keeps one startup folder for all its cases; the
launchers do neither. `test_gesture_end_log`, `test_context_menu_log`, `test_cadence_drag`
and `test_snap_bindkeys` named files of the tree from the working folder and were red in
that start, green under every launcher: each finds them from its own place now
(`[info script]`). `test_select_at` and `test_wire_vertex_grab` edit the untitled sheet
and left `untitled~.sch` in the lane's startup folder, where row G1 of
`test_no_untitled_litter` (the last case) finds it: both take the autosave off at their
head and are in that suite's `guarded` list.

### How part 2 is built

- `tests/headless/arm_need.tcl` (new): the proc `arm_need`. Called by the ten suites
  named above.
- `tests/headless/test_arm_need_2239.tcl` (new, registered): rows U1 to U4 (the proc, each
  branch, with stand-ins), T1 (its list is the list of callers), T2 (the audit's
  `nogui_tests` names none of them, nor the two display suites of issue 2217), one row N
  per caller (started without a display) and one row L per caller that needs the log
  (started on a display with `--nolog`).
- `tests/headless/test_cadence_drag.tcl`: `wire_cover`, `wires_left_behind`, the two rows,
  the instrument's row. `tests/headless/test_wire_vertex_grab.tcl`: the stock row and the
  row after it. `tests/headless/test_op_param_store_1245.tcl`: row PK1.
  `tests/headless/test_calc_selector_names.tcl`: the PK11 fixture row.
  `tests/headless/test_ase_core.tcl`: `nt_want_sinks`, `nt_in_log`, `nt_want_in_log`, rows
  NT17 and NT18. `tests/headless/test_ase_saved_results_1705.tcl`: the scratch root, the
  first row of SVR0. `tests/headless/test_action_replay.sh`: one pattern.
  `tests/headless/test_ase_run_says_no_netlist_1984.tcl`: the wait of row W7.
- The four suites' paths (`ge_repo`, `sb_repo`, `cd_repo`, and the fixture copy of
  `test_context_menu_log`); `set ::autosave_backup 0` in `test_select_at` and
  `test_wire_vertex_grab`; `tests/headless/test_no_untitled_litter.tcl`: two names more in
  `guarded`, and in the loop of its N rows a child that ended at its own skip and left
  nothing is one `skip:` line (as its row F4 says it), no longer a pass.
- `tests/headless/full_audit.sh`: two names out of `nogui_tests`.
  `tests/property_form/wrap.tcl`: `pf_verdict_path`. `tests/run_regression.tcl`: the entries
  and their notes.

## Limits

- `arm_need` tells a missing display by the absence of the command `winfo`, and a start
  that asked for no log by `::cli_opt_nolog`. A display that is there and cannot be used
  is not its case.
- The ten display suites are scored by the gate on a display only. Without one each is a
  self-skip, which the gate does not read as a completion; that is why they are in
  `dcases` alone.
- `wire_cover` joins pieces on one line that touch or overlap. Two wires on one line that
  met end to end before a drag and after it read the same whether or not they were merged.
- Under a path with a capital letter the saved-results suite runs in another folder: one
  of that run's own (its process number is in the name) under `$TMPDIR`, else under
  `/tmp`, taken away at the end when it is empty. What the product does in a run folder
  with a capital (Open 1) is held by row X5 of `test_op_dump_altshow`, not by this suite.
- The rows L of `test_arm_need_2239` need a display; without one they are one `skip:`
  line.
- The checks are in no list of `tests/run_regression.tcl` (the card's other option,
  `register`, was not the one chosen): they are run by hand, on a display.
- Without a display the run stops after the rows that need no window, at the first row
  that asks for a font (`invalid command name "font"`), and still writes `DONE`. Older.
- Where neither `PF_VERDICT` nor `TMPDIR` is set the verdict still goes under `/tmp`, in a
  file named with the run's process number; nothing removes it.

## Open (the user's to decide)

1. **In a run folder with a capital letter in its path an operating point takes the
   slower way, and says so** (older; the simulator's limit, which the product already
   answers). Measured by the second reader with both simulators (the stock one and the
   fork build): each folds the path of a redirect to lower case, folders included, so in a
   folder with a capital the dump cannot be written, nothing is written, and the
   simulator ends with status 0. The product therefore does not ASK for the dump there:
   `ase::op_dump_reachable_dir` answers 0 for such a folder, `ase::op_save_tier` takes
   the per-device shape (reason `dumppath`), and `ase::sim_why` says that the run
   folder's name has a capital letter or a space and names the cure, a run folder in
   lower case with no spaces. Row X5 of `tests/headless/test_op_dump_altshow.tcl`
   (registered) holds it. A designer loses speed there, not the operating point. An
   earlier wording of this point described a lost dump; that was read from two procs and
   is not what a run does. What a capital DID lose is issue 2199 (a saved result),
   cured. Recommended: `leave`.
2. **Without a display `xschem load -window <a path that is no window> <file>` loads the
   file into the one sheet and says nothing** (the product's; older; it was row LR6 of
   `test_load_window_routing`, red there). On a display the same line is refused with
   `xschem load -window: no such window`. Steps: `xschem --nogui --pipe -q --nolog`, then
   `xschem load -window .nope.drw <a schematic>`: no error, the sheet is loaded.
   Recommended: `leave` (no window exists without a display; one sentence of refusal is
   the other choice).
3. **Rows H7 and H2b of `test_home_isolation`: not made red.** Alone the suite was green
   on every run of this item, on both arms (eight runs). It was not run beside another run
   (one process tree at a time). The one red on record (`1 FAILED (122 passed)`, without a
   display, in another copy; its record was written at 04:49:44 on 12 December and keeps
   the verdict line only, so which row it was is not on record) fell while the suite's
   sibling fence, `test_home_isolation_sh`, ran on a display in a third copy (04:48:58 to
   04:49:50, this item's part 1). Both fences start and reap private X servers and read
   the machine's process list. That is two fences of one family side by side, a collision
   candidate; it is not a cause shown. Recommended: `try the pair`: once, on purpose, the
   suite without a display in one copy beside `test_home_isolation_sh` on a display in
   another, and keep the red row's own line, which names the display numbers and the pids.
   The second reader did try the pair on purpose, three times, and every try was green:
   nothing is changed for an observation that nobody can repeat.
4. **The property form's older checks are still in no list.** They run by hand, on a
   display. Recommended: `leave`, or a driver suite of a later item that starts the
   wrapper and reads its verdict file.

## Suite

Rows PF9a, PF9b and PF9c of `tests/property_form/body.tcl`. How PF9a was seen red on the
code before, and the counts of both runs: the receipt.

Part 2: every row of `test_arm_need_2239`; the two "leaves wires behind" rows and the
instrument's row of `test_cadence_drag`; the two last rows of `test_wire_vertex_grab`; PK1
of `test_op_param_store_1245`; the PK11 fixture row of `test_calc_selector_names`; NT17 and
NT18 of `test_ase_core`; the first row of SVR0, and SVR0 and SVR10, of
`test_ase_saved_results_1705`; the placed-instance row of `test_action_replay.sh`; W7 of
`test_ase_run_says_no_netlist_1984`. How each was seen red: the receipt's `# Part 2`.
