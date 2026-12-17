# 2335 — A waveform selected in the Waveforms window is taken to the schematic with Shift-E

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-16 fix=taken open=13`

Item X of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/` (card 608 of the
live decisions page). The key is the user's ruling of 15 December 2026: "E is already used to
remove empty strips. I know that here a waveform is selected. But, it is still imposing a heavy
cognitive burden by assigning multiple functionality to a single key. Go with Shift-E for this
one". The receipt is `doc/claude/left_1915_batch/receipts/R15-X-fix.md`; the probes, the runs and
the rehearsal are in `/home/analog/gbs15/R15/X/`. This file describes the last state.

## What a designer did and saw

After a run, a waveform in a strip of the Waveforms window, say the voltage of a net two blocks
down in the design, and the wish to see that net on the sheet. There was no way from the
waveform: only a row selected in the Signal Browser could be descended to (View > `Descend to
here`, Shift-E), the net was not marked after the descend, and Shift-E typed over the strips read
the Signal Browser's row, not the selected waveform. With the Signal Browser closed the key did
nothing and said nothing. The View menu wrote the key as a bare `E`, which reads as the plain key
`e`: Graph > `Delete Empty Strips`.

## What it does now

**Shift-E takes what is selected to the schematic.**

- Typed over the strips with one or more waveforms selected (a click on a waveform; Ctrl+click
  adds one): the session's design window is opened if it is not open (read-only, as ASE-L opens a
  design), taken to the level the waveforms name, and brought to the front; each waveform's net
  is highlighted there, as Highlight > `Highlight selected net/pins` highlights a net picked by
  hand. No wire is selected. One sentence says what was done: whole in the Command window
  (`wviewer: Show in Schematic: net net5 highlighted at X1.X2`, or `... 2 nets highlighted at
  X1 (VB_N, #net1)`), short on the status line of the Waveforms window (`Schematic: net net5
  highlighted at X1.X2`).
- View > `Descend to here` does what the key does over the strips.
- With no waveform selected the key and the View entry take the row selected in the Signal
  Browser, as before. With neither a waveform nor a row they say `select a waveform or a row of
  the Signal Browser`, and nothing moves. In the Signal Browser's tree Shift-E is the row.
- The entry `Show in Schematic` on a waveform's right-click menu takes what the key takes when
  the waveform under the pointer is one of the selected, or when none is selected (then that
  waveform): it is then written with the key, `Shift+E`. On a waveform that is not one of the
  selected it takes that waveform alone (the one the menu's heading names) and is written
  without a key.
- The plain key `e` is Graph > `Delete Empty Strips` and nothing else.
- The key is bound in two places, over the strips and in the Signal Browser's tree.
  `src/cadence_style_rc` ("Shift-E INSIDE the waveform viewer") lists it with the two pairs of
  commented lines that move it to another key in both places. The View menu, the right-click
  menu and the guide (`doc/waveform_viewer_guide.html`, 9.1 and 11) write it `Shift+E`.

**What a waveform names** is read off its expression, never off the name it is shown under: an
output shown as `ENN` whose expression is `v(en_n)` is the net `EN_N`.

- `v(x1.vb_n)` is that net. A bare word (`vin`, `VIN`, `x1.vb_n`) is the net the results file
  holds as `v(<word>)`, compared as that file compares names.
- An expression with one signal in it (`v(x1.vb_n) 2 *`, `v(out) db20()`, a sign, a scale) is
  that signal's. The same signal written twice is one signal.
- A current (`i(x1.x2.r1.p)`, `i(v2) -1 *`, a source's `i(v1)`) is its device's: the window
  goes to the sheet the device is on and the device is selected there, `device R1 selected at
  X1.X2`. A terminal's current written with a colon (`i(x1.xq1:b)`, `i(x1.x1.xm3:s)`,
  `i(x1.xr5:r1)`: the device, a colon, the terminal, as a simulator writes it for a device that
  is a subcircuit) is that device's too: the terminal is cut off the name and the device that
  netlists as `xq1` is selected at `x1`. A net and a source's current of one level can be taken
  together: the net is highlighted and the source selected.
- A node inside a device (`v(x1.xr5.x0.t1)`, a node of the subcircuit a resistor netlists as)
  has no place on a sheet; its device has. The window goes to the device's sheet and the
  device is selected: `in device XR5, selected at X1`, and the Command window adds `'t1' is a
  node inside that device`.
- A device's value that is listed at a level (`@r.x1.r1[i]`) goes to that level and marks
  nothing: `at X1: '@r.x1.r1[i]' is no net's voltage`.

**The names on the sheet.** A results file spells a net in lower case, and a net the netlister
named without its `#`; the sheet has its own spelling. The net is looked for on the sheet by its
name in any case (a spelling that agrees letter for letter wins), by its name with the `#`, and
as one bit of a bus. `v(x1.vb_n)` highlights `VB_N`; `v(x1.net1)` highlights `#net1`;
`v(x1.d[3])` highlights the bit `D[3]` of the bus `D[3:0]`; a pin of a block seen from inside
(`v(x1.a)`) highlights that pin's net on the block's sheet; a net of the top level needs no
descend and goes back up to the top when the sheet stood lower.

**What is refused** says one sentence, at once and wherever the pointer is: short on the status
line of the Waveforms window, the cure first, a long name clipped in its middle (`Schematic:
select a net's waveform: 'expr1' has several`); whole in the Command window, with what the
status line has no room for behind it (`wviewer: Show in Schematic: no net 'nosuch' on the sheet
at X1; the sheet stays at X1.X2`; `... 'expr1' has several signals in its expression`). The
sentence has the status line for six seconds whatever the pointer does; at the pointer's next
move after that the line goes back to its own rule (a sentence that does not fit beside the
pointer's read-out gives way to it), and with the pointer at rest the sentence stays.

| the waveform | the sentence (after `Schematic: `) |
|---|---|
| an expression of several signals | `select a net's waveform: 'expr1' has several` |
| a result of the Calculator drawn over an X of its own | `select a net's waveform: 'gain' is computed` |
| the sweep, a computed vector, a number (no signal of the design) | `select a net's waveform: 'time' is no net` |
| a form that is no net's and no device's own waveform (`ph(x1.vb_n)`) | `select a net's waveform: 'ph(x1.vb_n)' is not one` |
| waveforms of different levels | `select waveforms of one level: these are of several` |
| a net the sheet does not hold at that level | `no net 'nosuch' on the sheet at X1` |
| a net the sheet holds twice, in two cases | `rename a net: two 'sig' at X1` |
| a current whose device the sheet does not hold | `no device 'v9' at the top level` |
| a block the design does not have (a waveform of another design's file) | `select a waveform of this design: no 'x9'` |
| a sheet with unsaved edits that the walk would leave, and Cancel to the editor's question | `save or drop the sheet's edits first` |
| a block whose sheet cannot be opened | `the sheet of 'x9' cannot be opened` |
| a Waveforms window whose session has no design that is found, or that is no session's | `this window has no design window to go to` |
| a design window opened on an ancestor of the session's design | `open the design at its own top: an ancestor is open` |
| a design window that cannot be made the current one | `try again: the design window could not be reached` |
| a fault of the program on the way (a Tcl error) | `the program met a fault: nothing moved` |
| the key, the View entry or the right-click entry while the viewer cannot be read (another command is under way in the window that is current) | `try again when the other command has ended` |
| neither a waveform nor a row of the Signal Browser selected | `select a waveform or a row of the Signal Browser` |

**A refused press leaves the screen as it was.** What the model and the results file's names
know is refused before any window is touched. What only the sheet can say (a net the sheet does
not hold, a device it does not hold) is refused after the walk, and then the level, the view
(origin and zoom), the tab the main window shows, the window in front and the keyboard are
put back, and a design window that was minimized is minimized again and stays so; the
Waveforms window stays in front with the keyboard. A design tab the press itself opened stays
open, out of view.

**The session log** gets ONE line for a press that was done, and the line names what the
waveforms name, not where they are drawn: `wviewer::signals_to_schematic <session> <level>
<nets> <devices> <others>` (for example `wviewer::signals_to_schematic
wvsel2335/wsel_top/schematic x1 vb_n {} {}`: the level and the names as the results file writes
them, the top level as `{}`; `<others>` are the waveforms that have a level and nothing to
mark; a sixth word names the results files where the sentence names them). The line given
again reads no waveform: it opens the session's design window, walks to the level and marks
the same nets and devices, whatever the Waveforms window holds, also in a fresh start of
xschem that started no simulation (band X2335-L gives the lines again in the same start with
another waveform selected and with none; the receipt has the probe of the fresh start). Where
the line cannot do what the session did it is refused with the command's own sentence and no
error, so a replay goes on: a session that is not there (`this window has no design window to
go to`), a level the design does not have (`select a waveform of this design: no 'x9'`). The
door's and the walk's own lines (`xschem load`, `xschem descend`, `xschem go_back`) are not
written. A refused press writes no line, only its sentence as a remark. The Signal Browser's
row writes one line too, `wviewer::browser_descend_path <session> <path>`.

**The first press of a start** is taken like any other, also on a waveform of the level
already shown (a net of the top sheet).

**The keyboard** is on the design window's sheet after a press that was done, and after the
Signal Browser's row: the next key (`f`, Ctrl-e, a key of the user's key set) is the
schematic's, with no click.

**A fault of the program** on the way (a Tcl error, not a refusal of the walk) is said as one:
`the program met a fault: nothing moved`, with the fault's own words behind it in the Command
window; the level and the view are put back first.

## Measured before it was built

1. A highlight made by name plots nothing in the Waveforms window: the strips held the same
   waveforms before and after `xschem hilight_netname` on the design's sheet, and after a
   highlight by hand of the same wire too. The command holds nothing back and needs no guard;
   band X2335-S of the suite counts the waveforms around the key.
2. `xschem hilight_netname` takes only the sheet's own spelling: `vb_n`, `net1` and `d[3]`
   lit nothing where `VB_N`, `#net1` and `D[3]` did (`D[3]` lights that bit alone, `D[3:0]` the
   whole bus). Hence the look-up above.
3. With the design in two windows or tabs the one taken is the first in the order of `xschem
   windows` that shows the design's top sheet, else the first that has descended from it
   (`ase::ui::raise_design_editor`, as for Session > `Design Window`). A design window that
   stands at another level with unsaved edits (driven, `probe/p2.tcl`): the walk goes up with
   the editor's own `go_back`, which asks `Save changes to this cell before returning to the
   upper level?`; `Cancel` leaves the level and the edit, and the command says `save or drop
   the sheet's edits first`; `No` drops the edit, as that question says, and the walk goes on.
   Nothing new is asked, and no file is written. A press for a net of the sheet that is shown
   leaves no level, so it asks nothing (band X2335-E).
4. What is highlighted on the sheet before the command stays (see Open 4).

## Limits

- A bit of a bus is found where the bus is written with a colon (`D[3:0]`), by the engine's own
  expansion of the label; a bus the sheet writes in another form is not looked into, and its bit
  gets the sentence for a net the sheet does not hold.
- The level reached has the mode any descend gives it (the `descend_readonly` setting, which the
  Cadence key file turns on); only a design this command opens is opened read-only.
- The walk clears what is selected on the sheets it passes, as the Signal Browser's descend does.
  A refusal that came after the walk had moved puts the level and the view back, not the
  selection.
- A design window that was not open is opened before the sheet can be asked for the net: a
  refusal for a net the sheet does not hold leaves its tab open, out of view.
- A waveform plotted from another results file is walked in the session's design, as a row of
  the Signal Browser's other-file pane is: where that file is of another design, a block and a
  net of the same names are taken for it. The Command window's sentence names the file (`(from
  run2.raw)`); the status line has no room for it.
- A pin's current of a device and a net of the same sheet count as two levels (the current's
  path ends in the device): selected together they get the sentence for different levels. A
  source's current is of its sheet's level.
- A device ending leaves the device selected with the keyboard in the design window, as from the
  Signal Browser's row: a Delete typed next acts on it where the sheet is editable.
- The view is not moved on a press at the level already shown: the net may lie outside the part
  of the sheet in view; `f` shows the whole sheet. After a descend the sheet is shown whole.
- The design window comes to the front and may lie over the whole Waveforms window; the window
  manager (the title bar, Alt+Tab, the task bar) brings the Waveforms window back, and the
  Command window has the sentence too.
- With Caps Lock on the plain key `e` is the capital and does what Shift-E does, here as for
  every capital key of this window and of the editor: the keys are bound by the key's symbol.
- The status line shows the sentence with a name longer than twelve characters clipped in its
  middle; the Command window has the name whole.
- A level is the one shown when its path agrees with the path shown without regard to capitals
  (a results file writes a block's name in lower case): no step is made and nothing is asked.
  With two blocks on one sheet whose names differ only in capitals (`X1` and `x1`), the one
  shown is kept, and the sentence names it in the sheet's own spelling (`at X1`).
- The session log's line names the level, the nets and the devices, so a replay shows them
  whatever its Waveforms window holds (a replay starts no simulation). It names no waveform:
  given again it selects none in the Waveforms window, and the other lines of that window in
  the log (a strip added, `Add Trace...`) are as they were.

## Open

Each is built one way and waits for the user's word; the receipt has the card for each (asked,
chosen, the other option, how to undo).

1. **A highlight, or the wires selected.** Built: a highlight. The other: the net's wires
   selected, as the user's word was; a Delete or a move typed next would then act on them.
2. **Over the strips with no waveform selected.** Built: the Signal Browser's row, and with no
   row either one sentence. The other: one sentence whenever no waveform is selected.
3. **View > `Descend to here`.** Built: it does what the key does over the strips, under its old
   label. The other: the entry renamed `Show in Schematic`.
4. **Highlights that stand on the sheet.** Built: they stay, and the net gets the next colour, as
   by hand. The others: the sheet cleared first; or the net lit in its waveform's own colour.
5. **The right-click entry on a waveform that is not one of the selected.** Built: that waveform
   alone, written without the key. The other: always the selected ones.
6. **A source's current.** Built: the source selected on its sheet. The other: the sheet of its
   level only, nothing marked.
7. **The view.** Built: not moved at the level already shown. The other: the view taken to the
   highlighted net.
8. **A waveform of another results file.** Built: taken, walked in the session's design. The
   other: refused with one sentence.
9. **An expression of one signal.** Built: taken as that signal's. The other: only a waveform
   that is the signal itself.
10. **Caps Lock.** Built: left as it is. The other: the capital key read with the Shift key's
    own state.
11. **The status line's words.** Built: the lead `Schematic:`, the cure first, names clipped,
    held six seconds over the pointer's read-out. The others: the entry's whole name as the
    lead; the sentence only while the pointer is off the plot.
12. **A design tab a refused press opened.** Built: it stays open, out of view. The other: it is
    closed again.
13. **A node inside a device.** Built: its device is selected on the device's sheet, and the
    sentence says the node is inside it. The other: refused with one sentence.
