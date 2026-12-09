# 2092 — A device written with `?` for an attribute whose script failed is said

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=3`

Item X of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`device-whose-value-is-a-failing-script-is-written-with-a-question-mark-unsaid`, option
`say`; first written down in issue 2012's Limits). The receipt is
`doc/claude/left_1915_batch/receipts/R10-X-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/X/`. This file describes the last state.

## What a user did and saw

A device whose netlist line is NOT worked out by a script (`format="@name @pinlist @value"`)
and one of whose attributes is (`value="tcleval(...)"`). When that script fails (it reads a
variable that is not set, it calls a command that is not there), the device is in the netlist
with `?` where the attribute's value should be (`V1 net1 net2 ?`), and nothing was said
anywhere. For a voltage source ngspice stops at that line (`unknown parameter (?)`,
`Simulation interrupted due to error!`) and the run ends `Status: Error` with nothing that
names the attribute or the script. Issue 2012 said the sibling, a device whose whole LINE is
such a script.

Why: the attribute is worked out while the line is put together, piece by piece
(`print_spice_element`, `print_spectre_element`); `tclpropeval2` answers `?` for a script
that fails and nobody looked at that answer.

## What it does now

For a **device** (issue 2012's meaning: a symbol with at least one pin that is no block of
netlist commands or options), in the SPICE and the Spectre netlist:

- **In the netlist**, before the device's line (which is written as before, with the `?`), a
  comment names the attribute, the instance, its sheet and Tcl's own words:
  `* NOT IN THIS NETLIST: the attribute value of V1 on bad.sch. A question mark is written for it because its script failed: Tcl says invalid command name "nv_no_such_command"`
  The comment holds no brace and no quote (Tcl's `can't` is written `cannot`), as issue
  1989's.
- **At the netlist, ONE sentence** (the netlist's one sentence of issue 1989), in the Command
  window in its error colour and on the terminal, also without a display:
  `The netlist of bad.sch lacks the attribute value of V1 on bad.sch: it cannot be worked out (its script failed) and ? is written in its place. Tcl says: invalid command name "nv_no_such_command". Correct the attribute (select V1 on bad.sch and press q; a read-only sheet needs Edit > Make Editable first and File > Save after) or set the variable its script names, then netlist again. A comment in the netlist marks the place; the simulator gets the device with ? for that attribute.`
  and a short form on the schematic window's status line:
  `The netlist lacks attribute value of V1: its script failed (see the Command window)`
  (kept short: with a device name of twelve letters it is in view whole in the status line of
  the window that opens on a 1366x768 screen).
- **Several: one sentence with the count**:
  `The netlist of five.sch lacks 5 attributes of devices: value of G1 on five.sch (Tcl: invalid command name "nv_no_such_command"), value of G2 on five.sch (Tcl: ...), value of G3 on five.sch (Tcl: ...) and 2 others. Each cannot be worked out (its script failed) and ? is written in its place. ...`
  with the short form
  `The netlist lacks 5 attributes: their scripts failed (see the Command window)`.
  An attribute that the line reads twice is said once.
- **Together with a device whose line is missing** (issues 1989 and 2012) or a block whose
  definition is left out (issue 2091): still one message; the first kind there is in full
  (a missing device, then a block, then an attribute), the others in a few words, so that
  the line over the ASE-L status bar stays a few text lines:
  `The netlist of mix.sch lacks FA on mix.sch: its netlist line cannot be worked out. ... the simulator does not get the device. Also: the netlist lacks 3 attributes of devices (their scripts failed: ? is written for each); a comment in the netlist marks each.`
  The status line names the missing device. The one-line forms join the same way, after a
  full stop: `... Run Campaign writes the netlist anew. Also: the netlist lacks 3 attributes of devices (their scripts failed: ? is written for each).`
- **A device inside a block** the netlist walks through is named with the block's sheet
  (`... of VK1 on blk.sch`), as in issue 1989.
- **The same doors.** The comment travels with the netlist's file, and every door of issue
  1989 that asks the file says it: over the ASE-L status bar and in the Simulation Log at
  `Netlist and Run`, `Run` of an earlier netlist, `Re-run Point` and the run key (the whole
  sentence, with the file's name), at the end of a run in the schematic window's status line
  (issue 2011), and in the three one-line forms:
  `campaign: the netlist lacks the attribute value of V1 on bad.sch (its script failed: ? is written), and every point is run with it as it is (the Command window and the netlist's comments say why). Correct that (save what you change): Run Campaign writes the netlist anew`
  `The netlist lacks the attribute value of V1 on bad.sch (its script failed: ? is written): these points were run with it as it is.`
  `the netlist lacks the attribute value of V1 on bad.sch (its script failed: ? is written): the exported circuit is as that netlist (the Command window and the netlist's comments say why). Correct that (save what you change) and export again.`
  A tool's own netlist (`netlist -keep_symbols` or `-internal`) holds the comment and says
  nothing, as before.
- **Following the cure.** Both cures the sentence names were followed in the suite: the
  attribute made right, netlist again: the value is in the line, no comment, nothing said,
  the file says nothing and the short form is off the status line; and the variable set,
  netlist again: the same.
- **What is no device stays as it was**: a block of netlist commands or a thing with no pins
  whose attribute's script fails is written with `?`, no comment, no sentence. A value typed
  as `?` is no failed script: nothing is said.
- **A netlist that is right is byte for byte what it was**; a value that works costs one
  comparison of two characters.

## The other netlist formats

- **Spectre**: the comment (`// NOT IN THIS NETLIST: ...`) before the device's line; the
  sentence is said.
- **Verilog, VHDL**: as before, the `?` in the line (`assign #?`,
  `net1 <= net2 after ? ns;` for the suite's device), no comment and no sentence.
- **tEDAx** works nothing out.

## Limits

- **The device's line is left as it was written**, `?` and all. `tclpropeval2`'s answer ends
  with a line end, so what follows the attribute in the format lands on a line of its own
  (`V1 net1 net2 ?`, then ` ac ?`): older, not changed here.
- **Verilog and VHDL netlists say nothing** for such an attribute. In VHDL a comment written
  before a primitive's line takes the line into the comment (`src/vhdl.awk` joins them), so
  the smallest safe thing there is to leave the netlist as it is.
- **An attribute whose script fails on a device whose LINE is a script that fails too**: both
  are said (the missing device first); the comment about the `?` is then about a line that
  is not in the netlist.
- **One comment per device**: a variable that is not set and feeds thousands of devices
  gives thousands of comments in the netlist's file; the sentence is one.
- **A pin whose label's script fails** is said as an attribute of a device, though its own
  line is a comment for the simulator.
- **An attribute that the line reads twice** gets the comment twice in the netlist's file; the
  sentence and the doors say it once.
- **The count is per cell**, not per placed device, and a flat netlist's file is in capitals
  (issue 1989, Limits).
- **Tcl's words are cut** to one line of the length the status line's short forms are cut to,
  with `...`.
- **The word `device`**: a probe or any other symbol with a pin is said as a device (issue
  2012, Limits).
- A netlist written before this change holds no comment for such a device: its `Run` is
  silent about it until the netlist is written again.
- **In a netlist of one level** (issue 2094: the key for a netlist of the current level,
  `xschem netlist -nohier`) the comment and the `?` are written as in any netlist, under that
  issue's own comment, and the netlist's doors say this sentence alone. `Run` of that file
  says this sentence at its start (the Command window, the first lines of the Simulation
  Log, the line over the status bar while the run goes on); beside its FAILED end issue
  2094's sentence stands alone, and this one is said again by the whole netlist that
  `Netlist and Run` writes. One sentence at each place, never both (the join of the two
  items: rows `JXY-J1` to `JXY-J6` of `tests/headless/test_one_level_netlist_says_it_2094.tcl`).

## Open (the user's to decide)

1. **The words `The netlist lacks the attribute ...`**: the device is in the netlist, its
   attribute's value is not. The other way: a sentence that does not start as the other two
   kinds do (`The netlist has ? for ...`); a clean netlist then needs a second rule to take
   the status line's short form down.
2. **Tcl's own words are shown**, as in issue 2012.
3. **Only SPICE and Spectre say it.** The other way: Verilog too (its comment form is safe
   there for a primitive's line), which the card did not name.
