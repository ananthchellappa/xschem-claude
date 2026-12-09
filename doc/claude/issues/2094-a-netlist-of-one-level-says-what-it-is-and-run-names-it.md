# 2094 — A netlist of one level says what it is, and `Run` names it

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=5`

Item Y of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`netlist-of-the-current-level-then-run-fails-and-nothing-names-the-key`, option `say`; the
look `/home/analog/gbs15/driver/look9_N.md`, finding F2). The receipt is
`doc/claude/left_1915_batch/receipts/R10-Y-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/Y/`. This file describes the last state.

## What a user did and saw

An ASE-L session with no run directory of its own runs in the netlist folder. Simulation >
`Netlist and Run` on a bench that holds a block; then, in the schematic window at the top,
the key for a netlist of the current level (Shift-N); then Simulation > `Run`.

Measured in the user's form on the code before this change (`tb_bandgap`, the state
`ngspice_state1`, 1920x1080): after `Netlist and Run` the netlist `tb_bandgap.spice` held 278
lines and 8 `.subckt` lines and the run ended `Status: Ready` on green; after the key the same
file held 12 lines and no `.subckt` line, and the session window said nothing; `Run` then
ended after 1.7 s in `Status: Error` on red, every row of the outputs table read
`Run failed (exit 1); see the log`, and the Command window held
`ase: the simulator's first error line: Error: unknown subckt: x1 start clk en_n vbg vcc vss bandgap`.
No line over the status bar, nothing of ASE-L's in the Simulation Log: nothing named the key.
`Netlist and Run` again put it right. With a run directory of its own the session's netlist
is not touched by the key and `Run` ends on green (the look's measurement on the code before;
the same now).

Why: the key (the `N` arm of `callback()`, and `xschem netlist -nohier`) calls the netlister
for the sheet on screen alone (`global_spice_netlist(0, 1)`), which writes
`<netlist folder>/<cell>.spice`: the name and the folder of the whole netlist. `Run`
(`ase::run_existing`) simulates `ase::run_netlist_file`, which for a session with no run
directory of its own is that very file. The file did not say what it was, so no door could.

## What it does now

- **The file says what it is.** A SPICE netlist of one level of a sheet that holds a block
  gets one comment line under its title line:
  `* NETLIST OF ONE LEVEL: the netlist of this sheet alone, the blocks placed on it are not expanded here`
  (`netlist_one_level_note()` in `src/spice_netlist.c`; the words are the Tcl proc
  `netlist_one_level_comment`'s). It says what the file IS, not that something is missing: a
  sheet can bring its block's netlist in itself (a code block on the sheet, an included
  file), and its netlist of one level is then complete. The simulator reads the line as a
  comment and still takes line 1 as the title (run with a real simulator: row Y2094-F11).
- **Beside a `Run` of such a file that FAILED, ASE-L says one sentence with the cure**, over
  the session window's status bar, as the last lines of the Simulation Log (under ASE-L's own
  head line) and in the Command window, right after the simulator's failure:
  `The netlist tb_bandgap.spice is of one sheet alone: the key that Help > Keys lists as Top level only netlist (shift 'N'), or the command xschem netlist -nohier, wrote it, and the blocks on that sheet are not expanded in it. If the simulator stopped at a block that is not defined, Simulation > Netlist and Run writes the whole netlist and runs it.`
  The run is started as before and ends as the simulator ends it (the red `Error` with the
  simulator's own line); the sentence stands where the red `Error` is. At the end of that run
  the schematic window's status line reads a short form:
  `The netlist lacks the expansion of its blocks (it is of one sheet alone): if a block is not defined, ASE-L's Simulation > Netlist and Run writes the whole netlist`
  (the next netlist asked from that window takes that line down at once).
- **Over a run that ends well nothing is said.** A bench that defines its block itself gives
  a netlist of one level that both simulators run; its `Run` ends on the green `Ready` with
  no line, nothing in the log and nothing in the Command window (`ase::ui::one_level_why`:
  the sentence only when no run of the session is under way and the run whose result is in
  view failed). Should such a file also lack a device, issue 1989's sentence is said as for
  any netlist.
- **The key is named as Help > `Keys` names it.** The key is the editor's own and no row of
  the key table, and no menu holds it; Help > `Keys` lists it as `Top level only netlist`,
  with its key (`shift 'N'`). The sentence takes both from that table's own line
  (`netlist_one_level_key` reads `src/keys.help`), and names the command beside it.
- **The cure is said as a condition** (`If the simulator stopped at a block that is not
  defined, ...`): the sentence stands beside every failed run of such a file, also one that
  failed for another reason, where the whole netlist would fail the same way.
- **The cure, followed**: Simulation > `Netlist and Run` writes the whole netlist, the run
  ends on the green `Ready`, the line is gone.
- **The other doors the card names do not use the file the key wrote**, so nothing was built
  there. The run key (which is `Netlist and Run`) writes the whole netlist again and runs it
  to the green `Ready`. Export for Optimizer writes a whole netlist of its own into a folder
  of its own: the exported deck is whole; the session's file stays as the key left it, and the
  session's next `Run` fails and says the sentence. `Run Campaign` cannot be pressed in a
  session with no run directory of its own (the Campaign form says to set one); a campaign
  and `Re-run Point` write the whole netlist before they run. The Campaign form's note, the
  Campaign Results line and the export's last line say nothing about it.
- **Which session the key reaches.** The key writes into the netlist folder. A session whose
  run directory is another folder is not touched by it: its netlist stays and its `Run` ends
  as before. A session whose run directory IS the netlist folder (set by hand) is reached like
  one with no run directory of its own: the key writes its file, and its `Run` then fails and
  says the sentence.
- **What is written as before, byte for byte**: the whole netlist; a netlist of one level of
  a sheet with no block (it is whole), or whose blocks are not netlisted (`spice_ignore`) or
  are primitives (`spice_primitive`); a netlist of one level in Spectre, Verilog, VHDL and
  tEDAx (no door of ASE-L runs those).
- **A netlist of one level that also lacks a device** (issue 1989's comment): issue 1989's
  sentence is said at the START of its `Run`, as for any earlier netlist (the Command window,
  the line over the bar while the run goes on, the first lines of the Simulation Log); beside
  its FAILED end ONE sentence, this one, at every place: over the status bar, in the Command
  window, on the schematic window's status line, and in the block at the end of the
  Simulation Log (such a file is not the design's netlist; what the whole netlist lacks is
  said again when `Netlist and Run` has written it). The same holds for a comment of issue
  2092 (a device written with `?` for a value: driven, rows `JXY-J1` to `JXY-J6`) and, by
  the same reader of the file, of issue 2012; a comment of issue 2091 (a block's definition
  left out) is never in such a file, which writes no definitions. At the
  netlist's own doors (the key, the command, the menu bar's `Netlist`, `Netlist and Run`)
  nothing of this issue is said: the sentence there is the netlist's own (issue 1989's road).
  The Campaign form's note, the Campaign Results line and the export say issue 1989's words
  whatever the run did.

## Rows

`tests/headless/test_one_level_netlist_says_it_2094.tcl` (both arms): the file after the
command and after the key, the whole netlist, the sheets whose one-level netlist is whole,
the other formats, the reader, the session's question of its file beside a run that failed
and beside one that did not, a file that also lacks a device, a file from before the change,
and a REAL simulator on two netlists of one level (the block missing: the run fails, the
sentence; the block defined on the sheet: the run ends well, nothing said; line 1 is the
title in both). With a display, in the session window: `Run` after the key (the line in view
and wrapped, the Simulation Log, the Command window, the status word), the cure, a second
session window, a session with a run directory of its own, a file the simulator takes
(nothing said), `Run` pressed twice (said once per run).

The join with issues 2091 and 2092 (rows `JXY-J1` to `JXY-J6` of the same suite; the receipt
is `doc/claude/left_1915_batch/receipts/R10-JOIN-JX.md`): a sheet with a block AND a device
whose value is a script that fails. One level: this issue's comment at line 2, issue 2092's
above the device's line, and which sentence each form of the session's question answers
beside a run that failed and beside one that did not (J1); the whole netlist (J2); the key
and the command (J3a); a block whose symbol's format has a stray brace (J4). With a display:
`Netlist and Run`, the key, `Run` and `Run` again (the line over the bar while the run goes
on, the Command window, both blocks of the Simulation Log, the schematic window's status
line), a change of status, a second session window, the cure (J3b); the schematic window's
status line at the menu bar's `Netlist` after the failed `Run` (J5); a file of one level
that is complete and holds a `?` (J6, as built).

## Limits

- **SPICE only.** A netlist of one level in another format holds no such line.
- **A flat netlist of one level** (Options > `Netlist format / Symbol mode` > `Flat netlist`
  on) holds no such line either: the flattener drops the comments of the file. It says
  nothing, as before.
- **Said at the end of the failed `Run`, not at the key.** Between the key and that `Run` the
  session window shows what it showed.
- **The line stays up until that window's next change of status.** It is asked of the file
  again only when the session window's status changes (the rule of issue 1989's notice,
  `ase::ui::nocards_show`, which this sentence joins). So after the failed `Run`, when
  ANOTHER session window on the same file, or the schematic window's own `Netlist`, has
  written the whole netlist, this window still shows the red `Error` of its last run (true)
  and the sentence (no longer true of the file) until its own next `Run`, which ends on green
  and takes it down. Following the stale sentence costs one more netlist and run. Issue
  1989's own notice does the same.
- **The sentence says what the file is, not why the simulator stopped.** Beside a run of such
  a file that failed for another reason (a file that brings its blocks in itself and names a
  model that is not there: the second reader's runs on both simulators) it is said too, with
  its cure as a condition; the simulator's own first error line stands beside it in the
  Command window. A run that was stopped is no failure and says nothing (`Status: Stopped`,
  no line: driven by the second reader).
- **A file of one level that is complete and holds a device written with `?`** (issue 2092):
  the simulator stops at the device (both simulators: `unknown parameter (?)`), and the
  failed end says this sentence alone, whose cure is said as a condition that is not this
  run's. Issue 2092's sentence, which names the device, is said at that run's start (the
  Command window, the first lines of the Simulation Log), and `Netlist and Run` says it at
  the netlist and over the bar (row `JXY-J6`, as built; an open card of the join's receipt
  asks whether the failed end should say both).
- **"A run that failed" is the result in view, which may be older than the key.** The whole
  netlist's run fails for another reason (red `Error`, no sentence); then the key. A session
  window opened now, which never ran, reads `Status: Ready` with the sentence over it, and
  the first window gets the sentence at its next change of status, beside the red `Error` of
  a run that was not a run of this file. The words are true (the next `Run` would stop at the
  block); the status word beside them is not a failed run of that file.
- **A session window opened on a result that failed** says the sentence at its opening when
  the file is of one level (it shows that failed result), beside a status word that reads
  `Ready`.
- **A netlist written before this change holds no line**: its `Run` fails as before, with the
  simulator's line alone, until a netlist is written again.
- **The line travels with the file.** A netlist of one level that a designer completes by
  hand keeps the comment; nothing is said while its runs end well.
- **The line is the file's second line**, where the netlister writes it; the same words
  anywhere else in a file say nothing.
- **The main window's Simulate button** runs the netlist file as it stands and asks it
  nothing (older; it never did for issue 1989 either; read in `simulate`, not driven): after
  the key there is the simulator's own `unknown subckt` alone.
- With the netlist folder following the sheet (`local_netlist_dir`) the folder asked is the
  one issue 1989's Limits describe.

## Open (the user's to decide)

1. **Refused instead of started.** The card left to the user's note whether such a `Run` is
   refused; there was no note. Built as the option is written and kept by the driver's
   ruling of 9 December (delegated): the run is STARTED, because a refusal would stop a
   bench that both simulators run (a sheet that defines its block itself). The other way:
   `Run` of a file that says it is of one level starts nothing.
2. **The comment line is written only when the sheet holds a block.** The card says "a
   netlist of one level gets one comment line"; a netlist of one level of a sheet with no
   block is the whole netlist, byte for byte, and gets none (kept by the same ruling). The
   other way: every netlist of one level gets the line.
3. **A line at the key too** (the card's option `key`, not chosen): the editor's status line
   and the Command window say at once that the file written is an open session's netlist.
4. **The other formats** get no line (no door reads one). The other way: the same comment in
   every format that has comments.
5. **The sentence could go down as soon as the file is whole again** (Limits: it stays until
   the window's next change of status). That is a change of issue 1989's rule for every
   notice about the netlist file, not of this sentence alone.
