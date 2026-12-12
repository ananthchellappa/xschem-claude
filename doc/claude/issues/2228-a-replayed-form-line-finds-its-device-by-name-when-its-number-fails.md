# 2228 — A replayed form line finds its device by name when its number fails

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=4`

Item RC of the second batch of the twelfth round of `doc/claude/left_1915_batch/`: the card
`older-a-replayed-form-line-names-its-device-by-a-number-of-one-session`, option `build`
("Find the device by name when the number fails"), with the driver's ruling 3 on the plan
("exactly one device of that cell has the name"). First written down as Open 2 of issue 2168
(card 2168-2). Receipt: `doc/claude/left_1915_batch/receipts/R12-RC-fix.md`; probes and logs
in `/home/analog/gbs15/R13/RC/`.

## What a user did and saw

Edit Properties on a device (key `q`), a value typed, `OK`. The form writes one line into
the session log, which names the device by the number it has in that session:

`xschem apply_properties current <number> {<the new text>} {<the old text>} 1`

The log is given to Tools > `Replay action log...` in an xschem that was not started the
very same way (the sheet was loaded a second time, another sheet was opened first): there
the number is no device of the sheet, or another device. Since issue 2168 the replay then
stops and says so; before it, the line changed nothing or edited the other device. Measured
on the code before this issue (the suite's rows, red there): a session that had loaded its
sheet twice wrote four lines; a fresh xschem stopped at the first (`door 0`), the sheet
unchanged.

## What it does now

(As it stands after the last pass on the closing reader's report, `verify13_RCc.md`; the
receipt's `## Repair pass` and `## Last pass` say what the earlier cuts did and why they
were changed.)

**The form's line says which device it means.** Behind the words the form wrote before, the
line names the cell the device is of after the form, the cell it had (`-of`) and the place
it stood at (`-at`, the device's origin):

`xschem apply_properties current 5 {name=R2 value="3k"} {name=R2 value=1k} 1 devices/res -of devices/res -at 300 0`

and, where the form gave the device another cell,
`... 1 devices/capa -of devices/res -at 300.123456789 -0.1` (row F4). The cell is named at
every line, so that an xschem built before this issue, which reads the word behind `1` as
the cell to give, reads the device's own. The place is written as the sheet's file writes a
number (`%.16g`, `xschem instance_origin`; rows M3, F4) and compared as NUMBERS with an
allowance: two places are the same when x and y each differ by no more than 1e-9 of the
larger of 1 and their sizes. So a place on a step of 0.1 that sixteen digits do not give
back is the line's place, and a place one grid step off, or rounded to six digits, is not
(rows M4, M5).

**At Tools > `Replay action log...` the line is applied only to the device it means.**

- **Under the line's number** that is the device which has the name of the line's old text
  (or the name of its NEW text while no device of the sheet has the old name: issue 2168's
  rule for a rename met again) and stands at `-at`. Its CELL and its TEXT ARE NOT ASKED
  there: the line is applied to it as the command always applied a line (the changed
  fields), whatever it is and reads now. So an edit met again writes what it wrote (row
  B4), a rename's line met again goes on (row B5), a second line on the same device writes
  over the first, also when the log is given a second time or on the sheet the session
  saved after its edits (rows B7, B8), a log whose LATER line gave the device another cell
  goes on to its end when it is given again, the saved sheet byte for byte the first
  time's (row B10), and a value changed by hand since is written over by the line's (row
  B9: 4k on the sheet, the line read 1k and wrote 5k; the sheet then reads 5k). A device
  of another cell that bears the name there, at the line's place, takes the line's value
  and keeps its own cell (row B1, ruled). A number can fit ANOTHER device of that name at
  another place: the place tells it, and it is not written (rows B2, B6, T2).
- **A line whose old text holds no name** (a device that bears none): the device under the
  line's number is asked the cell (of `-of`, or the cell the line leaves its device with)
  and the place, and is never looked up by name (row G1).
- **By name**, where the device under the number is not that device or the number is no
  device of the sheet: for a line of scope `current` that says BOTH `-of` and `-at`, the
  device of the old text's name where **exactly one** device of the sheet has it, when it
  is of the cell of `-of`, has the old text WORD FOR WORD and stands at `-at` (rows N1 to
  N3, N9, M1, P2, F2); not where the device under the number already has the line's NEW
  name while another has the old (a rename's line: which of the two is the line's own
  cannot be told, row N7). A line of the scopes `selected` and `all` is not looked up by
  name (rows S1 to S5; where its number fits it is applied, row S6), nor is a line that
  says only one of the two words (row N13).

The line is applied to the device that is proven; the replay goes on and says nothing more
than for any line. One `u` gives the step back. A line whose cell is the cell of `-of` gives
no cell: the device keeps its symbol.

**Where no device is proven the line changes nothing and the replay stops with one
sentence**, of at most 300 characters without the door's own beginning (row J1). It begins
`xschem apply_properties: `, says what was found and which proof failed first, and ends
`; the line changed nothing and the replay stopped: start from the sheet the session began
with, or make this edit by hand`. What was found, as the rows hold it:

- `the device named R2 under the line's number <n> stands at another place than the
  line's` (row B2b);
- `the device named R1, found by its name under number <m>, has another text than the form
  read`, `... is of another cell (devices/capa)` (row N6b), `... stands at another place
  than the line's` (row M2b);
- `no device of this sheet is named R7 (the line's number is <n>)` (row N4b);
- `2 devices are named R1 and the one under the line's number <n> is not proven the line's`
  (row N5b);
- `a device named R1 stands under number <m>, but the device under the line's number
  already has the line's new name` (row N7b);
- `a device named R2 stands under number <m>, but a line for more than one device is not
  looked up by name` (row S1b);
- `a device named R1 stands under number <m>, but a line without both -of and -at is not
  looked up by name` (row N13b);
- `the device under the line's number <n> has no name and is of another cell than the
  line's (devices/capa)` (row G1b); its twin for the place, `... has no name and stands at
  another place than the line's`, is held by no row.

A name or a cell is cut in the sentence where it is very long (`apply_properties` branch,
the `found` text); no row holds that.

**A line that says neither `-of` nor `-at`** (a log written before this issue, a line
written by hand) is read as before the issue: issue 2168's three stops and their sentences,
word for word, and no lookup by name (rows N6c, N6d; rows I of issue 2168's suite). A line
that says only one of the two words is not looked up by name (row N13); under its number a
line with `-at` alone is asked the name and the place, a line with `-of` alone the name
(the cell is not asked under the number). The form's own call and a script's
call are answered as ever (`-1` for a number that is no instance; with a number that fits
the call is applied and no proof is asked, row N8): the proofs are asked only at the door's
replay, for the lines of the file.

**A `-of` with no word behind it, or a `-at` with fewer than two**, announces a proof and
does not give it: the line changes nothing and says one sentence, typed or replayed alike
(row H1): `xschem apply_properties: -of needs the cell the device had; the line changed
nothing`, `xschem apply_properties: -at needs the place of the device, x and y; the line
changed nothing`.

The command's usage sentence names its last words:
`xschem apply_properties needs: scope displayed_id new_prop old_prop [keep_name] [cell] [-of cell_before] [-at x y]`
(row N10). The words behind the old text are read in a loop, wherever they stand (row N12).

Functions: `slickprop::log_apply` (`src/property_form.tcl`: it adds the cell, `-of` and
`-at` to a line of the shape `slickprop::do_apply` builds, all three or none), the branch
`apply_properties` of `scheduler()` and `apply_line_proof()` (`src/scheduler.c`), and the
branch `instance_origin` (the place of a device as the file writes it; `xschem
instance_coord` rounds to six digits). Nothing changed in `apply_symbol_prop()`,
`apply_instance_properties()` or `slickprop::do_apply`. Suite:
`tests/headless/test_replayed_form_line_finds_by_name_2228.tcl` (rows N, B, G, H, M, S, T, P
on every arm; the sentences and row J1 on a display; rows F drive the form and read its
line from the log's file, so they run with the session log on). Rows F1b and F3b of
`test_replayed_form_line_keeps_cell_2168` hold the new shape.

## Limits

- A log written BEFORE this issue says neither `-of` nor `-at`: its lines stop as they did
  where the number fails. Nothing reads them another way.
- Under the line's number neither the text nor the cell is asked, as before this issue: a
  line whose number fits a device of its name at its place is applied whatever the device
  is and reads now, and writes the line's changed fields over a value changed by hand
  since (row B9); a device of another cell that bears the name there takes the line's text
  and keeps its cell (row B1). What is new there: a device under the number at another
  place is not written (before this issue the name alone was asked).
- By name the device must read as the session's form read it: a replay in an xschem that
  gave the devices other numbers, on a sheet that is not in the state the form saw (the
  sheet as the session saved it, a second replay, a value changed by hand: rows F3, N6),
  stops at the first form line whose number fails.
- A device MOVED since the session (by hand, or the sheet saved after a move the log holds
  before the form line) does not stand at the line's place: the line stops, also where its
  number fits (row M2 by name; rows B2, B6 under the number).
- A way down that does not go down does not stop a replay (it answers 0 and the replay goes
  on, row RC2234-A9 of issue 2234's suite): the lines of the sheet below are then given to
  the sheet above. A form line among them stops unless that sheet holds a device of the
  line's name, cell, text and place; if it does, that device is written. Not cured here.
- The place does not tell two devices of one name, cell and text that stand at the same
  place; there the number decides (row B3 is the case with two places).
- The line names no sheet: a log replayed on another sheet than the session's, which has
  one device of that name, cell, text and place, is applied there.
- An earlier line of a device met again after its LATER rename still stops (issue 2168, row
  I8): no device has the old name any more. Following a device through the renames of the
  file is not built (Open 4).
- The proofs are asked at Tools > `Replay action log...` only, as issue 2168's stops are. A
  log given to `source` or to `replay_action_log` by a script is answered as before.
- Nothing says that a device was found by its name: the replay goes on as for any line.
- An xschem built before this issue (measured on the code before the batch,
  `/home/analog/gbs15/R13/RC/rp/out_before.txt`) reads the cell behind `1` and nothing
  behind it: where the line's number fits the session's device it applies the line as it
  always did and the saved file holds the device's own cell; where the number fails it
  stops with issue 2168's sentences.
- In such an older build, where the line's number has come to stand on a device of ANOTHER
  cell that bears the session's device's name (a capacitor named as the session's
  resistor), the line's value was written into that device before this issue, and with the
  cell in the line that build now also gives it the line's cell (measured: rows `b2-old`
  and `b2` of `/home/analog/gbs15/R13/RC/rp/out_before.txt`). The edit was wrong there
  already; that build cannot be cured from here (ruled, (a)). This build writes the line's
  value there too when the capacitor stands at the line's place, and leaves it a capacitor
  (row B1, ruled: under the number the name and the place decide); at another place it
  stops (row B2).
- A line whose old text holds no name is never looked up by name: where its number fails,
  or fits a device of another cell or at another place, it stops (row G1).
- Two places closer than the allowance (1e-9 of the larger of 1 and their sizes) are one
  place (row M5).

## Open (the user's to decide)

1. RULED by the driver at the second reading (the user's to confirm): the form's line
   names the cell at every `OK` and `Apply`, then `-of` with the cell the device had and
   `-at` with its place (it is what the Command window and the log show from now on).
2. RULED likewise (the last pass, on the closing reader's report): under the line's number
   the name and the place are asked; the cell and the text are not, so a log given again
   goes on as it did before this issue, also where a later line of it gave the device
   another cell. A line whose old text holds no name is asked the cell and the place under
   its number. By name the device must also be of the line's cell and READ as the line's
   old text.
3. RULED likewise: where the device under the line's number already has the line's NEW name
   and one other device has the old name, the stop stays. Measured reason: after a rename a
   device placed later may take the freed name (issue 2168, Limits), and a second replay
   would then rename the newcomer.
4. OPEN, older. An earlier line of a device met again after its later rename stops the
   replay. Options: `follow` (the replay follows a device through the renames of the file
   it runs), `leave` (today: it stops and says so).
5. **Built** beside issue 2226 (it was: with two devices selected by a script after
   `xschem clear force` and `xschem load`, `xschem apply_properties selected ...` answered 0
   and wrote nothing, where the same call after the first load wrote both). The command
   reads the selection as it stands at the write since issue 2226 (`scope_targets()` in
   `src/editprop.c`), and the case was measured again on 12 December 2026 on the landed
   batch: all six of its roads write both devices.
