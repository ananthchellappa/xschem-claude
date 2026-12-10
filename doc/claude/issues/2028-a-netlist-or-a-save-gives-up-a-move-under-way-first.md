# 2028 — A netlist or a save asked for with a move or a copy under way gives it up first

**STAMP:** `v1 claim=fixed tree=e6f193a84 stamped=2026-12-08 fix=taken open=7`

The one item of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`netlist-or-save-in-the-middle-of-a-move-writes-the-half-made-move` of the batch's decision
page, answered by the user on the evening of 2026-12-08 with `give-up` ("go with your
recommendation ... We just want to fail safe"). It was found by the look of the ninth round
(`/home/analog/gbs15/driver/look9_L.md`, findings F3 and F4) and takes in issue 0358 (a thing
in hand at a save). The receipt is `doc/claude/left_1915_batch/receipts/R10-A-fix.md`; the
probes and their logs are in `/home/analog/gbs15/R10/A/`. Suite:
`tests/headless/test_netlist_or_save_gives_up_a_move_2028.tcl` (registered, both arms).
Four older suites held rows that said "as before" for these doors and now say the rule:
`test_netlist_keeps_selection_1923` (three rows), `test_drag_abort_backup_1716` (O4, O7),
`test_paste_in_hand_writes_nothing_2005` (V2), `test_placement_preview_doors` (F12), and in
the repair pass `test_walks_leave_window_1916` (the four rows of group G; issue 1916's file
says so).

## What a user did and saw

Measured on the code before the cure, on a test bench with the user's settings and (the look)
from the user's start line on a scratch copy of the bandgap bench:

1. **A device clicked, `m`, the pointer moved, then a netlist** (the toolbar button `Netlist`,
   the key `n`, Shift-N, ASE-L's Simulation > `Netlist and Run`). The move was over without
   being put down or given up: the device stayed where the pointer had it, with its wires
   stretched after it, nothing was selected, the title had its `*`, and one more step was on
   the undo list. The netlist was of that sheet. Where the half-made move touched another net
   the netlist was wrong (on the test bench `V1 IN IN 1` in place of `V1 IN 0 1`; on the
   bandgap bench, at the look, five of the block's six pins on unnamed nets), and ASE-L ran
   it and ended on a green `Status: Ready`.
2. **The same with the pointer not moved:** a wire of length zero stayed at the device's pin,
   and the selection was dropped.
3. **`c` in place of `m`:** the copy was off the pointer and nothing was selected; the sheet
   and the netlist were right.
4. **The same move, then Ctrl-s** (or File > `Save`, `Save as`, `Make symbol`, which saves
   first) on a sheet with an unsaved edit: the half-made move was written into the cell's
   file, under a clean title. `u` put the sheet in the window back; the file kept it.
   The hierarchy list and the hierarchy print in mid-move left the half-made move on the
   sheet as a finished edit.
5. **A symbol, a text or a paste still in hand, then Ctrl-s:** it was written into the file as
   if it had been put down (issue 0358).

## What it does now

One rule. A netlist or a save that the designer asks for while a move or a copy is under way
first gives it up, the way Escape, `u` and `U` do:

- the block is back where it was, with its wires as drawn; a copy puts nothing down;
- the netlist is byte for byte the netlist of the sheet as drawn, and so is the saved file;
- what was selected is still selected after a netlist (also with `escape_deselects` on, and
  with several things selected); a save unselects, as every save does;
- no undo step is left: `u` and `U` walk the steps made before the move and nothing else,
  with the disk undo and the memory undo, with fluid editing on and off;
- the title's `*` and the autosave file are as they were before the move started (a sheet
  with no unsaved edit stays clean after a netlist in mid-move);
- one sentence in the status line of that window, and once in the Command window.

The sentences, as the product prints them:

| what was under way | door | status line and Command window |
|---|---|---|
| a move (the pointer moved or not) | a netlist | `Move given up, as Escape does: the netlist is made from the sheet as drawn` |
| a copy | a netlist | `Copy given up, as Escape does: the netlist is made from the sheet as drawn` |
| a move | a save | `Move given up, as Escape does: the file is saved from the sheet as drawn` |
| a copy | a save | `Copy given up, as Escape does: the file is saved from the sheet as drawn` |
| a symbol, a text or a pin in hand | a save | `Placement given up, as Escape does: the file is saved from the sheet as drawn` |
| a paste not yet put down (after a copy, after a cut, or a block merged from a file) | a save | `Paste given up, as Escape does: the file is saved without it; paste or merge it again to place it` |
| any of them | File > `Check and Save` on a sheet with no unsaved edit (nothing is written) | `Move given up, as Escape does: the checks read the sheet as drawn` |
| a move, a copy, a symbol or a text in hand | the hierarchy list | `Move given up, as Escape does: the hierarchy list is made from the sheet as drawn` (`Copy`, `Placement`) |
| a paste not yet put down | the hierarchy list | `Paste given up, as Escape does: the hierarchy list is made without it; paste or merge it again to place it` |
| the same | the hierarchy print | the same sentences with `the hierarchy print` |
| a move or a copy in a block | an ASE-L trip to the bench | `Move given up, as Escape does` |
| any of them | a save that did not happen (a file that cannot be written, a question answered `No`), a netlist directory that cannot be written | `Move given up, as Escape does` (no word about a file) |

Nothing is said when nothing was under way. The line stands as the editor's other held lines
do: until the next click, or a few seconds and a move of the pointer.

**The doors.**

- Netlist: `xschem netlist`, which the toolbar button, the key `n`, the menu's `Netlist`
  entry and every road of ASE-L end in (`Netlist and Run`, Netlist > `Recreate`, the
  campaign: `ase::netlist_in_place`), and the key Shift-N. A placement or a paste in hand at a
  netlist is given up as before (issue 0263) and keeps its own sentence
  (`Netlist: pending placement abandoned`).
- Save: Ctrl-s, File > `Save`, the toolbar's Save, `xschem save`, File > `Save as` and
  `xschem saveas`, and the save that `Make symbol` makes first (the key `a`,
  `xschem make_symbol`).
- File > `Check and Save` gives up what is under way BEFORE its checks, then checks, then
  saves. Before, the checks read the sheet with the half-made move on it, so the status line
  said `Check and Save: 1 error, 0 warnings, saved` (`Net shorted: IN - 0`) for a file that
  was saved as drawn and had none. Now it says `Check and Save: 0 errors, 0 warnings, saved`,
  and the Command window has the give-up sentence once (the summary takes the status line).
  Here the move is given up on a sheet with no unsaved edit too: the checks read the sheet.
  Nothing is written there, and the sentence says only that the checks read the sheet as
  drawn.
- The hierarchy list (Simulation > `Changelog from current hierarchy`, `xschem
  list_hierarchy`) and the hierarchy print (`xschem hier_psprint`) read the sheet back as a
  netlist does. What that did with a thing in hand before this issue, and what it does now:

  | in hand | before, after the list or the print | now |
  |---|---|---|
  | a move | the half-made move was a finished edit (one undo step more) | given up, the device still selected |
  | a symbol, a text | it was an instance (a text) of the sheet, deselected | given up; it is not on the sheet |
  | a paste after a copy | the copy was on the sheet, deselected | given up; a paste and a click put it down |
  | a paste after a CUT (Edit > `Cut`, then a paste) | the block was back where it was cut from: the sheet was the one before the cut, and the list named the block's cell | the block is off the sheet, as Escape leaves it, and the list is made without it (the cut is a finished edit); the clipboard still has it: a paste and a click put it down, and `u` brings it back where it was cut from |
  | a wire begun | still follows the pointer | the same |

  One rule at every door that reads the sheet back: a thing in hand of any kind is given up
  first, and the sentence says so.
- The `Yes` of Quit and of the close button saves with `xschem save`: a symbol, a text or a
  paste still in hand there is given up before the write (measured with a paste from the
  user's start line: the file holds the sheet as drawn). A MOVE under way at Quit is another
  matter, see Limits.
- The `Yes` of the way up (`Save changes to this cell before returning to the upper level?`):
  a symbol or a paste still in hand in the block is given up before that save. Before, the
  block's file held it as if it had been put down (measured on the test bench: two resistors
  in the file of a block that has one).
- The doors that ask before another sheet takes the window (File > `Open`, `New`, a load:
  issue 1994) already gave up what is in hand at their `Yes` (issue 1996) and are unchanged.
- **ASE-L asked from one level down.** With the design window inside a block and a move
  under way there, ASE-L's trip to the bench and back (`ase::with_design_current`) left the
  sheet in mid-move. What that did before this issue, by door:
  - Results > `Highlight Non-Converged Nodes` from a block WITH an unsaved edit: the program
    died (signal 11; driven on the code before this issue with a real session, and the
    trip called by itself died in every run).
  - Netlist > `Recreate` and the run from a block with NO unsaved edit: no crash; the move
    was dropped with nothing said and nothing selected. From a block WITH an unsaved edit
    these doors are refused before any trip (issue 1937), then and now.
  - Find in design: refused before any trip, then and now (`a placement, a move or a drawing
    is under way in this window; end it or press Esc, then ask again`); the move stays
    under way.
  Now the trip gives a move or a copy up before it leaves the sheet (`xschem
  give_up_under_way`): the block's sheet is as before the move when the trip is back, its
  device still selected, and the sentence there is `Move given up, as Escape does`. The
  highlight door from an edited block in mid-move answers and the program lives.

**To keep the move:** click to put the block down, then ask for the netlist or the save.

## Limits

- **A sheet with no unsaved edit and Ctrl-s:** nothing is written, as before, and the move
  goes on; Escape or a click then ends it. Chosen because it is the least change and writes
  nothing.
- **A sheet that was never saved** (issue 2032 opens the Save as form there). File > `Save`,
  the toolbar's Save and the `Yes` of the close and of Quit give the move up BEFORE the
  form and say the sentence when the form is done, with no word about a file when the form
  was given up (`Move given up, as Escape does`). Ctrl-s and File > `Save as` open the form
  first and give up when its Save writes: a form given up there leaves the move under way.
  Rows J of `tests/headless/test_yes_on_never_saved_sheet_opens_save_as_2032.tcl`.
- **A wire, a line or a shape being drawn** is left as it was at a netlist and at a save:
  nothing of it is on the sheet, the netlist and the file are right, and the wire still
  follows the pointer afterwards.
- **A cut block that hangs** (Edit > `Cut`, then a paste, not yet put down; in the Cadence
  profile Ctrl-x is not the cut but the way down into the block) is given up as any paste
  is. At a netlist this is as before: the netlist lacks the block, and `u` brings it back.
  At a save, at the hierarchy list and at the hierarchy print it is new: the block was cut,
  so the sheet as drawn lacks it, and so do the saved FILE (under a clean title) and the
  list. Before, Ctrl-s wrote the block into the file where the pointer had it, and the list
  and the print put it back where it was cut from. The sentence says what is left out and
  how to place the block again: `Paste given up, as Escape does: the file is saved without
  it; paste or merge it again to place it`. A paste does put it on the pointer again, after
  a cut and after a copy; a block merged from a file is placed again by the merge (rows P,
  L); after a cut `u` brings it back where it was cut from as well. See Open 6.
- **The sentences name no key but Escape.** The profiles bind the keys differently (Ctrl-x
  above), so the way to place a paste again is said in words.
- **The program's own writes** are not doors of this rule and leave a thing in hand out, and
  in hand, as issues 1956, 1962 and 2005 built it: the autosave write, `xschem save fast`
  (the cell view machinery), the write before a way down.
- **Quit, the close button and the way up with a MOVE under way are unchanged, and there the
  move is NOT given up.** Since issue 1716 these doors put a move in mid-air down, as a
  release of the button would, BEFORE their box comes up, so that the box asks about it: the
  block is seen where the pointer left it, `Yes` saves the sheet that way, `No` drops it with
  the sheet's other edits, `Cancel` leaves it put down. Measured from the user's start line:
  `x1` clicked, `m`, the pointer moved 40,30, File > `Quit Xschem`, `Yes`: the file holds
  `C {sky130_tests_ase/bandgap} 490 -430 0 0 {name=x1}` (its place is `450 -460`); the second
  reader measured the same at the close button and at the way up. The save
  there is one the designer was asked about with the move on the screen; to change it means
  to change what issue 1716 built for every door that asks. See Open 1.
- **A save drops the selection**, as every save did before: after Ctrl-s in mid-move the
  block is back in its place and not selected. After a netlist it is selected.
- **A move under way in ANOTHER tab** is not given up by a netlist or a save asked for in
  this tab: the rule is about the window the door is pressed in. Measured: the other tab's
  netlist is of its own sheet and says nothing; back in the first tab the block still follows
  the pointer, and Escape or a click ends the move there as ever.
- **A read-only window** refuses the give-up of a placement or a paste, as the netlist's
  older teardowns do (it is a delete); a move or a copy cannot start there.
- **An ASE-L trip that is then refused** (the autosave is off and the block has unsaved
  edits; a sheet above has unsaved edits and no autosave file) has given the move up before
  its refusal: the give-up has to come before the trip's own autosave write.
- **A move's bit with NOTHING selected is not given up** (the hook skips it: Escape's road
  there would put another sheet's wires into the one shown). No door of the editor leaves
  that state today. An ASE-L trip asked in it (a caller that parked the selection before it
  asked) is refused with `ase: a placement, a move or a drawing is under way in this window;
  end it or press Esc, then ask again`, and nothing is touched; before this pass that trip
  died with signal 11.
- **Every `xschem netlist`** gives a move or a copy up, whoever calls it (the cell view
  machinery and the OP save block reach it too; read in the code, not driven). ASE-L's Find
  in design does not get there in mid-move: it refuses first (above).
- **A symbol, a text or a paste in hand when ASE-L's trip leaves the sheet** is dropped by
  the trip with no sentence, as before. It is not given up through the hook: a block that
  was CUT and is in hand comes back where it was cut from after the trip, and given up as
  Escape gives it up it would be off the sheet (and `u` does not work after a trip).
- ASE-L's `Netlist and Run` in mid-move was driven from the user's start line (a move, and
  a copy), and Netlist > `Recreate` by the second reader: the block was back in its place
  and still selected, the netlist had no line different from the one of the sheet as drawn,
  and the run ended on green `Status: Ready`. The campaign reaches the same `xschem netlist`
  and was not driven in mid-move.
- The netlist formats other than SPICE go through the same two doors and were not driven.

## Open

1. **Quit, the close button and the way up with a move under way put the move down and ask
   (issue 1716); they do not give it up.** The alternative: these doors give the move up
   before their box, as the netlist and Ctrl-s now do; then the box asks only about the
   edits made before the move. Not built: it replaces a rule of issue 1716 at five doors.
   (Chosen by the user on 2026-12-09 and built as issue 2113 at File > `Quit Xschem`, the
   close button when it ends xschem, and the way up.)
2. **Ctrl-s on a sheet with no unsaved edit leaves the move under way.** The alternative:
   give the move up there too, for one behaviour of the key (nothing would be written either
   way).
3. **A save in mid-move leaves nothing selected; a netlist leaves the block selected.** The
   alternative: a save keeps the selection too, which would change every save, not only the
   ones in mid-move.
4. **`Make symbol` is a door of the rule** (it saves the sheet first). The card did not name
   it; it was built because the same half-made move went into the same file.
5. **The wording of the sentence** (`... given up, as Escape does: ...`).
6. **A cut block in hand at a save is saved as cut**, and the sentence says how to place it
   again: the file lacks the block until it is pasted and saved again. The alternative: a
   save with a CUT block in hand puts the block back where it was cut from before it writes,
   which is a rule of its own for one kind of thing in hand.
7. **The hierarchy list and print give up a thing in hand of any kind**, a cut block too
   (before: the walk put it back where it was cut from). The alternative: these two doors
   give up a move and a copy only, and leave a symbol, a text and a paste to the walk as
   before (the symbol then stays on the sheet as an object nobody placed).
