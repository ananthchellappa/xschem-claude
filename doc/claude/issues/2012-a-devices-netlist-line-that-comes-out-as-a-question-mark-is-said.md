# 2012 — A device's netlist line that comes out as `?` is said, as the stray brace is

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=4`

Item X of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`netlist-line-that-comes-out-as-question-mark-is-unsaid`, option `device`; issue 1989,
Open 1). The receipt is `doc/claude/left_1915_batch/receipts/R9-X-fix.md`; the probes and logs
are in `/home/analog/gbs15/R9/X/`. This file describes the last state.

## What a user did and saw

The netlist line of some devices is worked out by a script in the symbol's `format` (a
`format` that starts with `tcleval(`): the sky130 resistors, `res_noisy`, `rcline`, a device
of the user's own. When that script fails for another reason than a brace without its partner
(it reads a variable that is not set, it calls a command that is not there), the netlist got
a line that reads `?` where the device's line should be, and nothing was said anywhere, the
terminal included. ngspice prints `Warning: Unusual leading characters like '?'` in its log
for such a line and goes on with exit 0: a run without the device that ends on green. Issue
1989 said this for one cause only, the stray brace.

Measured on the code before this issue, without a display
(`/home/analog/gbs15/R9/X/logs/p0_before.log`): a sheet with two devices whose script fails
and a block of netlist commands whose line fails the same way gives three `?` lines in the
SPICE netlist, two in Verilog and in VHDL, no line at all in Spectre, and no sentence.

## What it does now

For a **device**, the netlist says it as issue 1989 says the stray brace: the comment, the one
sentence, the same doors.

- **In the netlist**, before the `?` (which is left as it was), a comment that names the
  instance, its sheet and Tcl's own words for what failed:
  `* NOT IN THIS NETLIST: F1 on other.sch. Its line cannot be worked out: Tcl says invalid command name "nd_no_such_command"`
  `* NOT IN THIS NETLIST: F3 on var.sch. Its line cannot be worked out: Tcl says cannot read "::ND_UNSET": no such variable`
  The comment holds no brace and no quote, as issue 1989's (Tcl's `can't` is written
  `cannot`), so the rest of the netlist is broken into lines as before.
- **At the netlist, ONE sentence**, in the Command window in its error colour and on the
  terminal (also without a display):
  `The netlist of other.sch lacks F1 on other.sch: its netlist line cannot be worked out. Tcl says: invalid command name "nd_no_such_command". Correct what the line reads: an attribute of F1 (select it on other.sch and press q; a read-only sheet needs Edit > Make Editable first and File > Save after), the format of its symbol, or a variable the format names that is not set (the PDK's settings), then netlist again. A comment in the netlist marks the place; the simulator does not get the device.`
  and a short form on the schematic window's status line:
  `The netlist lacks F1: its line cannot be worked out (see the Command window)`
- **Several such devices: still one sentence, with the count**; a device with a stray brace
  among them is counted with them and shown with its value:
  `The netlist of mix.sch lacks 3 devices: FA on mix.sch (Tcl: invalid command name "nd_no_such_command"), FB on mix.sch (Tcl: cannot read "::ND_UNSET": no such variable), RC1 on mix.sch (ns=3}). The netlist line of each cannot be worked out: Tcl's words, or the value with a stray { or }, are shown. Correct what each line reads (select the device and press q; a read-only sheet needs Edit > Make Editable first and File > Save after; or set the variable its symbol's format names), then netlist again. A comment in the netlist marks each place (search it for NOT IN THIS NETLIST); the simulator does not get these devices.`
  with the short form
  `The netlist lacks 3 devices: the line of each cannot be worked out (see the Command window)`.
  Beyond three devices the sentence ends the list with `and 2 others`.
- **A device inside a block** the netlist walks through is named with the block's sheet, as
  in issue 1989: `The netlist of top.sch lacks FK1 on blk.sch: ...`. (A block's cell is
  netlisted once, whatever the number of places it is used in, so there is one path to name:
  the sheet.)
- **The same doors.** The comment travels with the netlist's file, and every door of issue
  1989 that asks the file says it in its own words: over the ASE-L status bar and in the
  Simulation Log at `Netlist and Run`, `Run` of an earlier netlist, `Re-run Point` and the run
  key (the whole sentence, with the file's name), at the end of a run in the schematic
  window's status line (issue 2011), and
  `campaign: the netlist lacks F1 on other.sch (its line cannot be worked out: the Command window and the netlist's comment say why), and every point runs without it. Correct what its line reads (save the sheet if you change it): Run Campaign writes the netlist anew`
  `The netlist lacks F1 on other.sch (its line cannot be worked out: the Command window and the netlist's comment say why): these points ran without it.`
  `the netlist lacks F1 on other.sch (its line cannot be worked out: the Command window and the netlist's comment say why): the exported circuit is without it. Correct what its line reads (save the sheet if you change it) and export again.`
  (These three one-line forms do not carry Tcl's words. They say where the whole reason is:
  the Command window, where the sentence was said at the netlist and at `Run`, and the
  netlist's comment, which is there in a session that did not write the netlist too. They
  advise a save only for a change of the sheet: a variable that is not set is cured outside
  it.)
  A tool's own netlist (`netlist -keep_symbols` or `-internal`) holds the comment and says
  nothing, as before.
- **Following the cure.** Both cures the sentence names were followed in the suite: the
  attribute made right (`val` set to 3), netlist again: the device's line is in the netlist,
  no comment, no `?`, nothing said, and the file says nothing; and the variable set, netlist
  again: the same.
- **What is a device.** A symbol with at least one pin whose type is not `netlist_commands`
  or `netlist_options`. **A line that is no device's stays as it was**: the corner's `.lib`
  line of the sky130 benches in a session that has not read the PDK's settings, a block of
  commands, a thing with no pins: written as `?`, no comment, no sentence, and the netlist's
  file says nothing.
- **A netlist that is right is byte for byte what it was**, and so is one whose only failing
  line is no device's: the tree's benches netlisted by the code before and after, in a session
  that has not read the PDK's settings, compared (`/home/analog/gbs15/R9/X/p1.tcl`; the
  receipt has the figures).

## The other netlist formats

- **Spectre**: the device had no line at all before (not even `?`); now the comment
  (`// NOT IN THIS NETLIST: ...`) stands in its place and the sentence is said.
- **Verilog**: the comment (`// ...`), then the `?` as before; the sentence is said.
- **VHDL**: the lines of a primitive are joined into one, so the line is the comment and the
  `?` ends it (`-- NOT IN THIS NETLIST: F1 on other.sch. Its line cannot be worked out: Tcl says invalid command name "nd_no_such_command" ?`):
  the same form issue 1989's case of a line that comes out as `?` has there, whose VHDL text
  is byte for byte what it was (row ND8b). The netlist is legal VHDL without the device; the
  sentence is said.
- **tEDAx** works nothing out: no comment, no sentence.

## Limits

- **A netlist written before this change holds no comment** for such a device: its `Run` is
  silent until the netlist is written again (as in issue 1989).
- **The count is per cell**, not per placed device, and a flat netlist's file is in capitals
  (issue 1989, Limits): Tcl's words read from such a file are in capitals too.
- **Tcl's words are cut** to one line of the length the status line's short forms are cut
  to, with `...` (`netlist_unworked_note`, as the value of a stray brace is).
- **In the sky130 library of the tree** the resistors' own format answers most wrong values
  itself (a comment of its own and a line); a script failure of a device's line needs a
  variable or a command the format names to be missing. It was driven in the user's start
  with an instance-level `format` on the block's `R12` (the receipt).
- **VHDL**: a compiler gets a netlist without the device and no error (the `?` is in the
  comment); only the sentence at the netlist says it. No door of ASE-L asks a VHDL netlist.
  Before this issue the VHDL netlist held a bare `?` and a compiler stopped at it; the new
  case is now legal VHDL without the device, the form the eighth round chose for the brace
  case. Whether a VHDL netlist should rather keep a line the compiler stops at is the
  user's (Open 4).
- **The word `device`**: a probe or any other symbol with a pin whose line's script fails is
  said as a device (`The netlist lacks p1: ...`, `the simulator does not get the device`).
  True of the line, loose in the word. The tree's own probe symbols hold no script.
- **A device whose VALUE is a failing script** (a `format` without `tcleval(` and an
  attribute like `value="tcleval(...)"` whose script fails) comes out as `V1 net1 net2 ?`:
  the device is in the netlist with `?` for its value, and nothing is said (older, the same
  on the code before). Not built here: the value is worked out while the line is put
  together, token by token, not at the line's end where this issue's note is made, and the
  words differ (the netlist does not lack the device). Its own card.
- The `.subckt` line of a block whose symbol's format is worked out by Tcl can fail the same
  way and is not covered (issue 1989, Open 2: its own card).
- Driven in the user's start with the simulator, at 1366x768 and at 1920x1080: `Netlist and
  Run` (the comment, the sentence in the Command window, the line over the session window's
  status bar on five text lines inside the window, the Simulation Log's last lines, the
  schematic window's status line at the end of the run), then the cure (the variable set,
  Netlist > `Recreate`: the line is down) and the cause back (`Recreate`: the line is up).
  `Run` of an earlier netlist, `Re-run Point`, a campaign and Export for Optimizer were not
  driven with such a device: they ask the same file through the same proc
  (`netlist_unworked_file_why`), whose five forms the suite reads.

## Open (the user's to decide)

1. **What counts as a device**: a symbol with pins that is no block of netlist commands or
   options. The other way: a list of types. A thing with no pins whose line matters to the
   run (a block of `.param` lines of another type than `netlist_commands`) is not said.
2. **Tcl's own words are shown** (`cannot read "::X": no such variable`). The other way: a
   sentence of ours for the two common causes and Tcl's words only in the comment.
3. **The `?` line is left in the netlist** after the comment, so the simulator reads what it
   read before (as issue 1989, Open 5).
4. **In VHDL the comment takes the `?`** (the form of issue 1989's case there; the driver's
   ruling). The other way, built first and taken back: the `?` before the comment, so that a
   VHDL compiler stops at it.
