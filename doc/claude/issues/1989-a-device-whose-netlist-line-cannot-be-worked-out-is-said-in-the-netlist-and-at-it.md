# 1989 — A device whose netlist line cannot be worked out is said in the netlist and at the netlist

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=8`

Item X of the eighth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the night of 2026-12-07
(`sky130-resistor-with-stray-brace-in-ns-missing-from-the-netlist`, option `say`; issue 1972,
Open 2). Built, read by a second reader (`/home/analog/gbs15/driver/verify8_X.md`) and repaired
in a second pass on the driver's rulings (`/home/analog/gbs15/R8/rulings8_X.md`: **the netlist
file is asked**), then in a third on the reader's closing read (the export asks the deck it
exported; only the netlister's own comment counts). The receipt is `doc/claude/left_1915_batch/receipts/R8-X-fix.md`; the probes
and logs are in `/home/analog/gbs15/R8/X/` (second pass: `p2/`, `logs/pa.txt` to `pd.txt`).
This file describes the last state.

## What a user did and saw

A sheet holds a sky130 resistor whose `ns` has a brace without its partner (`ns=3}` in the
sheet's file, or set by a script; through `q` the resistor's form does not take such a value).
Simulation > Netlist. The netlist was written and the resistor was not in it: no line named
it and no comment did, where a right `ns=3` gives its three lines. With `ns=a}{b` (as many
braces, out of order) the resistor's place held a line that reads `?` and nothing else.
Nothing was said at the netlist; a terminal showed only the engine's raw
`tclvareval(): error` lines. (Measured on the code before this issue, without a display:
`/home/analog/gbs15/R8/X/p0_before.log`.)

**The simulator does not fail on it.** The second reader ran the bench with the resistor
missing (the block `bandgap` of `tb_bandgap`, `R12`): ngspice ends with exit 0, the status is
`Status: Ready` on green, and the outputs read `VBG 1.573`, `Icc 15.36u`, where the right bench
gives `VBG 1.178`, `Icc 24.59u` (the reader's figures; the same `VBG 1.573` came in this
pass's rehearsals). A run without the device looks right and is of another circuit.

Why: the netlist line of such a device starts with `tcleval(` and is handed to Tcl whole, as
the texts of the symbol are (`tcl_hook2`, called by `print_spice_element`). A brace without
its partner in the value breaks that hand-over before anything runs and the line comes out
empty; braces that pair in number but not in order let the hand-over through and the script
then fails, which is written as `?`.

## What it does now

The netlist is still written, it says what it lacks, and **every door that uses a netlist
asks the netlist's file**:

- **In the netlist**, where the resistor's line should be, a comment that names the instance,
  its sheet, the attribute and the value:
  `* NOT IN THIS NETLIST: RS1 on close.sch. Its line cannot be worked out: the value of ns, 3(closing brace), has a brace without its partner`
  The comment holds no brace and no quote (they are said in words): the netlist's line
  breaker turns a switch at each of them for the rest of the file, and the first cut's
  comment changed how every later long line was broken. Now the netlist with the comment
  differs from the right one in the resistor's own lines alone. A comment longer than the
  breaker's width is continued on a line that starts `*+`, as every long comment is. For
  `ns=a}{b` the comment stands before the `?` line, which is left as it was.
- **At the netlist, ONE sentence**, in the Command window in its error colour and on the
  terminal (also without a display):
  `The netlist of close.sch lacks RS1 on close.sch: its netlist line cannot be worked out. The value of ns, 3}, has a brace without its partner: look for a stray { or } there (select RS1 on close.sch and press q; a read-only sheet needs Edit > Make Editable first and File > Save after), then netlist again. A comment in the netlist marks the place; the simulator does not get the device.`
  and a short form on the design window's status line:
  `The netlist lacks RS1: stray { or } in ns (see the Command window)`
- **Several such devices in one netlist: still one sentence, with the count.** For five:
  `The netlist of five.sch lacks 5 devices: RF1 on five.sch (ns=3}), RF2 on five.sch (ns=3}), RF3 on five.sch (ns=3}) and 2 others. The netlist line of each cannot be worked out: a brace in it has no partner. Look for a stray { or } in the value shown (select the device and press q; a read-only sheet needs Edit > Make Editable first and File > Save after), then netlist again. A comment in the netlist marks each place (search it for NOT IN THIS NETLIST); the simulator does not get these devices.`
- **A device in a block** the netlist walks through is named with the block's sheet:
  `The netlist of top.sch lacks RK1 on blk.sch: ...`
- **ASE-L asks the netlist file it is about to use.** Nothing is remembered by one xschem: the
  comment travels with the file, and the session window reads it back
  (`The netlist tb_bandgap.spice lacks R12 on bandgap.sch: ...`, the same sentence with the
  file's name). So the sentence stands over the status bar, and is said in the Simulation
  Log by issue 1970's rule, at `Netlist and Run`, at `Run` of a netlist written earlier (in a
  new xschem too, and after another netlist of the same sheet into another file), at
  `Re-run Point` and at the run key; `Run` of an earlier netlist also says it in the Command
  window. It is a notice: the status word stays the run's (`Status: Ready` on green after a
  run that ended). It goes when a netlist into that file holds every device again.
- **Only the netlister's own comment counts.** The reader takes a whole line of the shape the
  netlister writes (a comment leader, the marker, `<name> on <sheet>. Its line cannot be
  worked out: ...`). The words `NOT IN THIS NETLIST` in a user's own comment, in a title line
  or after a device on its line make no netlist lack a device.
- **It is true for THIS session window's netlist file.** A second session window on the same
  run directory says it at its opening; a session with a run directory of its own and no
  netlist shows no such line, so its `Status: Error` for the missing netlist is not read as
  caused by the device.
- **A campaign and Export for Optimizer say it where the user looks.** The Campaign form's
  note gets a first line, before and after the run:
  `campaign: the netlist lacks R12 on bandgap.sch (a brace without its partner in ns), and every point runs without it. Correct the value and save the sheet: Run Campaign writes the netlist anew`
  the line above the Campaign Results table ends with
  `The netlist lacks R12 on bandgap.sch (a brace without its partner in ns): these points ran without it.`
  and the last line of the export in the Command window is
  `ase: Export for Optimizer: the netlist lacks R12 on bandgap.sch (a brace without its partner in ns): the exported circuit is without it. Correct the value, save the sheet and export again.`
  The export asks the deck it has just EXPORTED (it writes a netlist of its own): the line
  comes when that deck lacks the device, whatever the session's older netlist file holds,
  and does not come for a deck that holds every device.
- **A netlist a tool writes for itself** (the scratch netlist of the device OP save cards that
  follows ASE-L's own, Find's, the walk that keeps the symbols: `netlist -keep_symbols` or
  `-internal`) holds the comment and says nothing, so one press says the sentence once.
- **Following the cure.** The sentence names the steps a block needs when it came up read-only
  (as it does from the session's design window): Edit > `Make Editable`, the value made whole
  through `q`, File > `Save`, then netlist again. The second reader followed them by hand:
  the form takes `3`, Recreate before the save is refused with its own sentence, and after
  the save the three `XR12` lines are back, nothing is said and the notice is gone. This
  pass's suite follows the cure with `xschem setprop`.
- **Every netlist says it again**: each netlist that lacks the device is wrong, so each one
  says its one sentence.
- **Which sentence comes when.** Issue 1972 says, once per sheet when the sheet is drawn, that
  a text of the resistor is not drawn (`Stray { or } in ns of ...`). The two never both come
  for one press. With the sheet already drawn, its sentence came then and the netlist says
  only the netlist's. A netlist that meets the value first (a block it walks into that was
  never drawn) says only the netlist's sentence, and that value then counts as said: the way
  down into the block says nothing more about it (one cause, one sentence). It is said again
  as issue 1972 says it again (the value applied anew, the sheet loaded again by a hand).
- **Which devices.** Every device whose netlist line is worked out by Tcl (a `format` that
  starts with `tcleval(`), in every format that works a line out and has comments: SPICE
  (`*`), Spectre and Verilog (`//`), VHDL (`--`). tEDAx works nothing out. In the tree's
  libraries the SPICE lines of this shape that read an attribute a hand sets are the sky130
  resistors' (list them with
  `/usr/bin/grep -l 'format="tcleval(' -r sky130A/xschem_libs xschem_libs_newsym xschem_library --include=*.sym`).
- **A netlist that is right is byte for byte what it was**: the tree's benches (the sky130
  ones among them) netlisted by the code before and after, compared
  (`/home/analog/gbs15/R8/X/p1.tcl`; the second reader compared seven netlist forms).

## Limits

- **The count is per cell, not per placed device.** A block that holds the resistor and is
  placed three times gives one comment and one device in the sentence
  (`lacks RK1 on blk.sch`), also for a flat netlist at the moment it is written. The flat
  netlist's FILE holds one comment per placed device, in capitals and with no path of the
  placed block, so a door that asks that file counts three (`lacks 3 devices: RK1 on BLK.SCH
  (NS=3}), ...`).
- A line that fails for another reason than a stray brace is as before (Open 1). **For a
  device's line, built since: issue 2012**; a line that is no device's is as before.
- The key of the current level's netlist and the command line's `-n` were driven by the
  second reader (one sentence each); `-n` needs the sheet on the command line.
- The Campaign Results line asks the campaign's deck on the disk, the export the deck it
  exported, the Campaign form's note the session's netlist file as it stands: after the
  value is corrected and saved the note still names the device until `Run Campaign` (or
  `Recreate`) has written the netlist anew, as its own words say.
- **A netlist written before this change holds no comment**: its `Run` is silent until the
  netlist is written again. A netlist the bench includes (`.include`) is not read.
- **After a run, the schematic window's status line does not hold the short form.** It is
  said there at the netlist (`Netlist and Run`, the run key); the editor holds it a few
  seconds and the next move of the pointer in the sheet takes it; after `Run` of an earlier
  netlist it was never there. At the end of the run the session window's line and the
  Simulation Log say it. (Not built in the third pass: the run's end was left alone.)
  **Built since: issue 2011** (the end of a run says the short form again there).
- **With the netlist folder following the sheet** (`local_netlist_dir`) and no run directory
  of the session's own, the folder asked is the netlist folder as it was last set, which
  follows the window that was current then: the line can be down while the bench's own
  netlist holds the comment. The second reader found no silent run with it (`Run` there ends
  `Status: Error`, older). The user's own settings have it off.
- Driven in the user's start with the simulator at both screen sizes: `Netlist and Run`,
  `Run` in a new xschem, `Run` after another netlist of the sheet, a campaign of two points,
  Campaign Results, Export for Optimizer; at 1920x1080 only: the run key and `Re-run Point`.
  Not driven: a run directory that cannot be written; a second tab; a session with no run
  directory of its own while the netlist folder follows the sheet (`local_netlist_dir`).

## Open (the user's to decide)

1. **A line that fails for another reason** (a variable of the PDK that is not set, a command
   that is not there) is still written as `?` and nothing is said. For a device's line it has
   the same grave effect by another cause. The driver's ruling: its own card, not built.
   (The card was answered `device` on 2026-12-08: issue 2012.)
2. **The `.subckt` line of a block** whose symbol's format is worked out by Tcl
   (`print_spice_subckt_nodes`, `print_spectre_subckt_nodes`) can fail the same way and is not
   covered. The driver's ruling: a card, not built.
   (The card was answered `say` on 2026-12-08: issue 2091 says a block whose definition is
   left out for a stray brace in its symbol's format.)
3. **One cause, one sentence**: a value the netlist's sentence has named is not said again
   as a text that is not drawn, neither by the netlist's walk (issue 1972 said it there) nor
   at the way down into the block. The other way: the block's first draw says its own
   sentence too. (Kept as built by the driver's ruling.)
4. **The terminal gets the sentence with a display too** (one line per netlist that lacks a
   device). The other way: only without a display. (Kept as built.)
5. **The `?` line is left in the netlist** after the comment (`ns=a}{b`), so the simulator
   reads what it read before. The other way: the comment alone. (Kept as built.)
6. **After Recreate the design window can stand over the notice.** Recreate brings the design
   window forward, and a notice does not bring the session window back (the rule of the
   sixth round's join; the same holds for the notice of issue 1938). The short form is on the
   design window's status line then. Older; the driver's ruling: a card.
7. **A run that goes on without a device ends `Status: Ready` on green.** The card chose `say`
   over `refuse`; whether the word or its colour should differ for such a run is the user's.
8. **Per cell or per placed device** in the count (Limits).
