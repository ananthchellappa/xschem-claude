# 2126 — A notice about the netlist file goes down as soon as a netlist written anew makes it untrue

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=3`

Item J of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`one-level-sentence-stays-up-after-the-netlist-file-is-whole-again`, option `recheck`; issue
2094, Limits and Open 5; defect card R3 of item Y of the tenth round). Receipt:
`doc/claude/left_1915_batch/receipts/R11-J-fix.md`; probes and logs in `/home/analog/gbs15/R11/J/`.
Suite: `tests/headless/test_ase_notice_asked_at_netlist_2126.tcl`.

## What a designer did and saw

An ASE-L session with no run directory of its own. The key for a netlist of the current
level at the top of the bench, then Simulation > `Run`: the run fails, the session window
reads `Status: Error` on red and, over its status bar, the sentence of issue 2094:

`The netlist bench.spice is of one sheet alone: the key that Help > Keys lists as Top level only netlist (shift 'N'), or the command xschem netlist -nohier, wrote it, and the blocks on that sheet are not expanded in it. If the simulator stopped at a block that is not defined, Simulation > Netlist and Run writes the whole netlist and runs it.`

Then something else writes the whole netlist: the `Netlist` button in the menu bar of the
schematic window, or Simulation > `Netlist and Run` in a second session window of the same
cell. The first window went on reading the sentence, no longer true of the file, until its
own next run. Measured on the code before this change, both roads driven (rows J2126-W1 and
J2126-W2: the file holds its block's `.subckt` line while the sentence stands).

Why: the sentence, and issue 1989's notice that the netlist lacks a device, are asked of the
netlist FILE (`ase::ui::netlist_lacks_why`), but only when the session window's own status
changed (`ase::ui::nocards_show`, called by `ase::ui::set_status`). Nothing told the session
window that the file had been written anew.

## What it does now

- **A notice that stands is asked again when a netlist has been written.** The editor tells
  ASE-L where a netlist it was asked for has been written (`netlist_unworked_end()` in
  `src/token.c` calls `ase::ui::netlist_written`): the `netlist` command (the menu bar's
  `Netlist`, every door of ASE-L), and the key for a netlist of the current level. Every
  session window whose notice stands over its status bar asks it again by the one way
  (`ase::ui::nocards_show`): what has stopped being true goes, and a line with nothing left
  comes down.
- **The red `Error` stays.** The status word and its colour are not touched: they are true
  of the last run.
- **Both roads of the card**: after the menu bar's `Netlist` the sentence is down at once
  (row J2126-W1); after `Netlist and Run` in a second session window the first window's
  sentence is down and its `Error` stays, while the second window ends on the green `Ready`
  (row J2126-W2).
- **The earlier notice follows** (issue 1989: `The netlist lackb.spice lacks the attribute
  value of R2 on lackb.sch: ...`): after the device is given a value and the menu bar's
  `Netlist` has written a netlist that holds it, the notice is down at once, beside the
  status word as it was (row J2126-W3).
- **Another entry's sentence over the notice is left** when a netlist is written; when that
  entry then works, no line comes back and the status word is the last run's again (row
  J2126-W5).
- **Asked once for a burst**, when the editor is next idle (row J2126-W7: three netlists in
  a row, one question): the door that asked for the netlist has then finished what it does
  with it. No file is watched, and nothing is queued while no notice stands.
- **A notice that is still true stays**: two session windows of two benches, each with its
  notice, and a netlist of the second bench that leaves both true: both lines stand (row
  J2126-W8).

## Limits

- **Nothing new goes up at a netlist.** A notice whose cause BEGINS with a netlist (the key
  pressed beside a failed result with no line standing; a netlist written by the menu bar's
  `Netlist` that lacks a device) comes at the window's next change of status, as before
  (rows J2126-W6 and J2126-W4). The card asks for the line to go down (Open 1).
- **A line that stands is brought up to date as a whole**: should a second notice have
  become true meanwhile, the line that is left says it too (it is one line, asked by one
  proc).
- **A tool's own netlist** (the scratch netlist of the device OP save cards, Find's) tells
  nothing: it goes into a file of its own.
- **The schematic window's own status line** (issue 2011's short form) is the editor's, and
  was already taken down by a netlist asked from that window that holds every device.
- **The main window's Simulate button** asks the file nothing (issue 2094, Limits).
- With no display there is no session window and nothing is asked.

## Open (the user's to decide)

1. **A notice could also go UP as soon as a netlist makes it true** (Limits, first point).
   Built as the card says: down only. The other way: every session window asks its notices
   at every netlist, so the notice of a netlist that lacks a device shows at once after the
   menu bar's `Netlist`; the sentence of a netlist of one level would then come up at the
   key itself when a failed result is in view, which is close to the option `key` of issue
   2094's card that was not chosen.
2. **The other notices of the same line** (a netlist without its device OP save cards, the
   supply of a co-simulation, a `Run` without a block's edits) are asked again at the same
   moment when they stand, because the line is one. None of them is about the file alone;
   each still ends by its own cause.
3. **A look is owed**: driven off screen on a scratch bench with a stand-in simulator; the
   user's own eyes on their own screen have not seen it.
