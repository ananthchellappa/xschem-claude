# 2168 — A replayed line of a property form's OK keeps the device's own cell

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=3`

Item C of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`a-replayed-line-of-a-property-forms-ok-changes-the-devices-cell`, option `build` ("The cell is
the instance's own unless the line names another"). First written down by the second reader of
the eleventh round's item W (finding F1). The receipt is
`doc/claude/left_1915_batch/receipts/R12-C-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R12/C/` (`c1.tcl`, `c1n.tcl`, `p1/`).

## What a user did and saw

Edit Properties on a device (key `q`), a value typed, `OK` or `Apply`. The form writes one line
into the session log:

`xschem apply_properties current <number> {<the new text>} {<the old text>} 1`

Start xschem again on the same sheet and give that log to Tools > `Replay action log...`.
Measured on the code before this issue, in a fresh xschem, on a bench with two sky130 resistors
and two plain ones:

- the values are set as in the session, **and each device the form had touched has no symbol**
  (`sym=<>`; the terminal says `l_s_d(): Symbol not found:`); the Command window says
  `# replayed action log {...}`, no box comes;
- when a form had been opened on a plain resistor and cancelled before the replay, the same
  lines **turned the sky130 resistors into `devices/res.sym`**.

Why: the command read the cell from the Tcl variable `symbol`, which holds the Symbol field of
whatever form was opened last (empty in a fresh xschem). The line does not carry the cell.

Three more things on the same road, measured on the code before:

- the box `No change properties` of the form is a variable too, and stays ticked once ticked: a
  replay after it changed no attribute and still said `# replayed action log`;
- the line names its instance by a number that holds for one session. On a sheet loaded a second
  time in the same tab the numbers are new: every line found no instance, changed nothing, and
  the replay said `# replayed action log`; where the number was another instance, that one
  would be edited;
- with the variable `symbol` unset (a script can do that; a fresh xschem has it, empty) the
  command ended xschem with signal 11.

## What it does now

**The cell is the instance's own unless the line names another.** The command takes the cell
from a last word of its own:

`xschem apply_properties <scope> <number> <new text> <old text> [keep_name] [cell]`

- No `cell`: the device keeps its cell. The variable `symbol` is not read. So in a log written
  before this issue the lines of every `OK` and `Apply` that left the cell alone set their
  values and keep the cells (measured with the log of the code before, in both states above).
  Two kinds of older line do NOT replay to the session's end: Limits, the first two points.
- The form hands its Symbol field over at every `OK` and `Apply`, so the form does what it did.
  The line `slickprop::do_apply` builds names the cell only when the Symbol field is not the
  instance's own cell (the form gave the device another cell): it reads
  `xschem apply_properties current 4 {...} {name=R9 value=1k} 1 devices/capa.sym`, and given
  again it makes the same device. SINCE ISSUE 2228 THE LINE IN THE LOG NAMES THE CELL AT
  EVERY `OK` AND `Apply` (ruled at that issue's second reading): behind the form's words
  stand the cell the device is of (where the form named none), `-of` with the cell it had
  and `-at` with its place (rows F1b, F3b:
  `... 1 devices/res -of devices/res -at 100 0`). A line whose cell is the cell of `-of`
  gives no cell: the device keeps its own symbol, as a line of an `OK` that left the cell
  alone always did.
- The box `No change properties` is the form's too: ticked, the form hands over the old text as
  the new one (no attribute is written; a new cell still is), in its call and in its line. The
  command does not read the box's variable, so a box left ticked does not hold a replayed line.
- **At Tools > `Replay action log...` the line must find its own instance.** Since issue
  2228 a line that says `-of` or `-at` (the form's line) is applied only to the device it
  means (the name of its old text, the cell of `-of`, the old text, the place of `-at`),
  asked first of the device under its number (its name and its place; not its cell nor
  its text: the line is applied there as it always was, so an edit met again goes on) and
  then (a line with both words) of the one device of that name, which must also be of the
  cell and read as the old text;
  where no device is proven it stops with that issue's sentence: see that issue. THE RULE BELOW IS
  NOW THE RULE OF A LINE THAT SAYS NEITHER WORD (a log written before issue 2228, a line
  written by hand; this suite's rows I): such a line whose old
  text holds a name is stopped, changes nothing and stops the replay in three cases; the
  Command window says the door's two lines, the first with one of these sentences:
  1. the line's number is no instance of the sheet:
     `# replay STOPPED in {<file>}: xschem apply_properties: the instance of this line (RD2, number 2) is not on this sheet under that number; the line changed nothing. The numbers are those of the session that wrote the log: replay it in an xschem started the same way`
  2. the device under the number does not have the old text's name, and a device of that name
     stands under ANOTHER number (the line's own device is elsewhere; checked first, so also
     when the device under the number has the line's new name):
     `... the instance of this line (R1, number 5) stands under number 4 in this sheet, and the device under number 5 is named R2; the line changed nothing and the replay stopped here. The numbers ...`
  3. the device under the number has a THIRD name (neither the old text's nor the new text's)
     and no device of the old name is on the sheet. It may be the line's own device under a
     later name; the replay cannot tell, and says only that:
     `# replay STOPPED in {<file>}: xschem apply_properties: instance 5 is named R9 here and R1 in this line, and the replay cannot tell if it is the same device; the line changed nothing and the replay stopped here. The numbers ...`
     (shortened by issue 2255; it began as the other two and was the long one)
  The door's second line: `# (lines before the failing one have already been applied; undo is
  per line)`. The way out the sentences name was followed: the same log given to a fresh
  xschem started as the session was replays whole (row P1, a second xschem).
  NOT stopped: a device that has the old text's name; a device that has the line's NEW name
  while no device of the old name is on the sheet (the line's own device met again: the sheet
  as the session saved it after a rename, row P2; the same log given a second time, row I5);
  and a line whose old text holds no name (written or cut by hand, the command takes changed
  fields only: it is applied to its number, row I6). The form itself and a script are
  answered as before (`-1` for an instance that is gone, no raise).
- One `u` after a replayed line gives back the value and the cell.

Functions: `apply_symbol_prop()` and `apply_instance_properties()` (`src/editprop.c`), the branch
`apply_properties` of `scheduler()` (`src/scheduler.c`), `slickprop::do_apply`
(`src/property_form.tcl`). Suite: `tests/headless/test_replayed_form_line_keeps_cell_2168.tcl`
(rows K, S, I, Z on both arms; rows P replay in a second xschem, a fresh process, and read the
sheet there; rows F drive the form on a display and read the log's file with the session log
on).

## Limits

- A log written BEFORE this issue by a form that changed the cell does not name the cell. Its
  line now keeps the device's cell and sets the line's attributes: measured, the plain resistor
  stayed `devices/res.sym` and took the capacitor's attributes (a wrong device, and the door
  says `replayed`). Before, it was left with no symbol. The line holds no more than that.
- A line written BEFORE this issue under a ticked box `No change properties` holds the typed
  text the session did not apply, and the replay applies it (measured by the second reader).
- The line still names its instance by the session's number. The check at the replay compares
  names only: a sheet where ANOTHER device of the line's old name sits under that number is
  edited, and a line whose old text holds no name is applied to whatever has the number
  (Open 2). (Since issue 2228 that holds for a line that says neither `-of` nor `-at`; the
  form's line is asked the place of the device under its number too, and a device of that
  name at another place is not edited: rows RC2228-B2, T2; a line whose old text holds no
  name is asked the cell and the place: row RC2228-G1.)
- An EARLIER line of a device met again after its LATER rename stops the replay (measured,
  row I8: an edit of R1, then its rename to R9, the log given a second time; the same on the
  sheet as the session saved it, and with two renames of one device, by the closing reader).
  The first line meets R9 under its number, and the replay cannot tell that it is the line's
  own device: it answers 0 there, the stopped line changes nothing, the lines after it are
  not applied. The code before the round replayed it to the session's end. Finding the
  device by name (Open 2) is its cure; a second replay of a session's own log is not built
  for here. (Issue 2228 finds a device by the name of the line's old text; here no device
  has that name any more, so this line still stops.)
- After a rename, a device placed LATER may take the freed name. The same log given a second
  time then stops at the rename's line (case 2 above: a device of the old name stands under
  another number): a false stop; nothing is changed.
- A replayed line whose values the sheet already has changes nothing and the replay goes on:
  there was nothing to do.
- The check is made at Tools > `Replay action log...` only, for the lines of the file. A log given to `source` or to
  `replay_action_log` by a script is answered as before: `-1` for a number that is no instance,
  and a number that is another instance is edited.
- The two lines go the door's own older way, the Command window. With it closed they go into
  its pane, unseen until it is raised; without a display they are not written, and the door's
  answer 0 tells a script that the replay stopped. Whether the door should also write on the
  terminal is issue 1619's Open 4, the user's; nothing of it is settled here.
- A script that set `no_change_attrs` to 1 and called the command itself now gets the
  attributes written. No such script is in the tree.
- The variable `user_wants_copy_cell` is still read by the command (it makes the symbols be read
  again from disk). In a fresh xschem a replayed line writes `can't read
  "user_wants_copy_cell": no such variable` on the terminal and goes on; older, harmless.
- The editor that waits for its form (the `vim` road of Edit Properties) reads the variables as
  before: it sets them itself a moment earlier.

## Open (the user's to decide)

1. CONFIRM. A replayed line that cannot find its own instance (no instance under its number,
   its own name under another number, or a device of a third name there) stops the replay and
   says so (built: the brief's "the
   replay must not report success where it changed nothing it was asked to"). The alternative: the replay goes on past such a line and says at its end how many
   lines found no instance.
2. BUILT IN PART by issue 2228 (the user's answer `build` of 10 December 2026): where the
   number fails, the device is found by name where the line names its cell and place and
   one device of that name, cell, text and place is on the sheet; following a device through the
   renames of the file is not built (issue 2228, Open 4). As it stood: OPEN, older. The line names the device by a number of one session. Options: `name` (the
   replay finds the device by the name in the line's old text when the number is no instance or
   another one, on a sheet that has exactly one device of that name), `leave` (today: the replay
   stops there, as built above). `name` would also end the stop of an earlier line of a device
   met again after its later rename (Limits: an edit, then a rename, the log given a second
   time), if the replay then follows a device through the renames of the file it runs.
3. CONFIRM. The command no longer reads the form's box `No change properties`; the form hands
   its meaning over. The alternative: the command keeps reading the variable, and a box left
   ticked by an earlier form holds every replayed line with no word.
