# 2089 — Netlist > `Recreate` from inside a block: the short form of the way-home words stands in front of the reason over the status bar

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=1`

Item W of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`netlist-recreate-from-inside-a-block-says-the-reason-alone-when-the-netlist-cannot-be-written`
-> `front`: "At `Recreate` the short form stands in front of the reason over the status bar.
The one line that door has in view"; issue 2018, Limits and Open 5). The receipt is
`doc/claude/left_1915_batch/receipts/R10-W-fix.md`; probes and logs are in
`/home/analog/gbs15/R10/W/`.

## What a user did and saw

The road of issues 1957 and 1983: the bench edited and not saved, the schematic window one
level down in a block, the bench's autosave file not writable; and the session's run directory
read-only. Simulation > Netlist > `Recreate`. The trip for the netlist ends on the bench (the
way back down is not made over an edit that no autosave file holds), and the netlist cannot be
written. The line over the status bar of the session window said the reason alone. That the
schematic window had been left on the bench was said in the Command window only; the title of
the schematic window showed the bench.

## What it does now

The line over the status bar starts with the short form of the way-home words and then gives
the reason, under `Status: Error` on red:

`File > Save first (autosave file not writable): the schematic window is left on 'bench.sch', not back in 'x1'. ase: the run directory <run directory> cannot be written: make it writable, or set another in Setup > Run Directory…`

- The line is in view inside the session window, wrapped; the window keeps its size (row
  W2089-N1). It is read in the ASE-L session window, over its status bar; that window comes to
  the front when it says a refusal (issue 1948).
- The Command window is told the reason once and the whole way-home sentence once, as before;
  the short form is not said there (row W2089-N1).
- **The cure followed** (the run directory made writable, `Recreate` again with the window as
  the press left it): the netlist is written, the reason and the words are lifted and the
  status word is the one of before the refusal (row W2089-N2).
- **The way out the words name first, followed** (File > `Save` on the bench as the press left
  it, down into the block again, `Recreate` again with the run directory still read-only): the
  save works, the way down takes the words off the line, and the second press comes home into
  the block and says the reason alone (row W2089-N6).
- **Nothing is added where the window was not left above**: pressed on the bench itself (row
  W2089-N3), or with the autosave file writable, when the trip comes home into the block (row
  W2089-N4): the reason alone, as before.
- A second session window on the same run directory shows none of it (row W2089-N5).
- The words come down when the schematic window leaves that sheet (issue 2090); and when
  another sentence stood over them at that moment, the line that is given back when that
  sentence is lifted is the reason alone (row W2090-D8).

## The cause

`ase::ui::do_netlist_recreate` said what `ase::netlist` raised with. For a trip that ended
above while the netlist was not written, `ase::netlist` keeps the way-home sentence beside
its own raise (`::ase::left_above_failed`, issue 2018); the door now takes its short form
(`ase::ui::left_above_failed_short`) and puts it in front of the reason on the line and in
the line's record, so the entry that then works lifts it as one sentence
(`ase::ui::door_note`, `ase::ui::door_done`). The Command window gets the reason alone.

## Limits

- The way out named first is the editor's own short form of what ended the trip (`File > Save
  first (autosave file not writable)`); when the trip ended for another reason the words are
  `See the Command window`, as since issue 1983.
- The words say where the window is; they do not take it back down. The whole sentence, with
  the second way out, is in the Command window.
- Netlist and Run is refused before the trip (issue 1968), so the window stays in the block;
  Export for Optimizer says issue 1983's whole sentence over the status bar. Neither is changed.
- The line over the status bar of the session window can lie under other windows of the
  session (the card `line-over-the-status-bar-behind-the-campaign-windows-at-1366x768` was left
  by the user).

## Open (the user's to decide)

1. **A look is owed**: driven off screen in the user's form; the user's own eyes on their own
   screen have not seen it.

## Tests

`tests/headless/test_ase_recreate_names_the_bench_2089.tcl` (registered in `dcases`: the trip
of the netlist is made only with a display; without one it prints a `skip:` line). The
tip-of-the-day question is `recreate-in-block-names-the-bench`. Row W2089-N7 is the join with
issue 2056: over a campaign table that holds `-` under a measurement whose definition changed,
with Campaign Results open, the press says the same line and leaves the table as it was, in
its file (none of its writers is called) and in the window.
