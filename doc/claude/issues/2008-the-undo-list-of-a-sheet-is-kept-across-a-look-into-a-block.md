# 2008 — The undo list of a sheet is kept across a look into a block

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=4`

Item H of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`undo-list-kept-across-a-look-into-a-block`, option `look`; issue 1956, Limits; sized by the
look `/home/analog/gbs15/driver/look8_L.md`, its third part). The receipt is
`doc/claude/left_1915_batch/receipts/R9-H-fix.md`; the probes and logs are in
`/home/analog/gbs15/R9/H/`.

**Since the tenth round** three things this file leaves open are built, and where the text
below differs their files hold: an edit below that was taken back with `u` or given up
with `No` keeps the list (issue 2047: Limits, first point, and Open 3); `u` on a list that
was given up says why (issue 2048: Open 2); something in hand at the way down costs its
one step only (issue 2049: Open 1).

## What a user did and saw

On the bench (`tb_bandgap`, the Cadence profile, undo on disk): click `V4`, Delete; click
`x1`, `e`, `OK` in the form `Descend into x1`; Ctrl-e. The bench was back with its `*` and
without `V4`. `u`, `u` again, Shift-u: nothing changed, and nothing was said. The same with
Ctrl-x for the way down, and with the undo kept in memory.

Why: a window has one undo list for whatever sheet it shows, and every load of another sheet
into the window emptied it (`load_schematic()` calls `clear_undo()` or `mem_clear_undo()`).
That was on purpose: a step is a whole copy of the sheet, with nothing in it that says which
sheet it is of, so a list kept in the window would let `u` pressed inside the block put the
bench into the block's window.

## What it does now

A look keeps the list. Delete, a look into a block, back up, `u`: the device is back; Shift-u
takes it away again. Everything the list held comes back with the sheet: every step, in
order, and the steps taken back before the trip (Shift-u after the trip redoes them).

- Both undo kinds (Options > `Undo buffer on Disk` ticked or not).
- Every way down of a hand: `e` and the form `Descend into ...`, Ctrl-x, Edit > `Push
  schematic`, the toolbar, `xschem descend` typed; and the way down into a block's symbol
  (Edit > `Push symbol`).
- Several levels: down two blocks and up again, the bench's list is there; a level between
  that has steps of its own gets them back too when it is looked at from below.
- A saved sheet that still has a list (Delete, File > `Save`, a look): `u` works after the
  look as it does without one.
- A netlist made while below, a click below, File > `Reload` of the block, `u` pressed
  below: none of them costs the list, and none of them can show or change a step of the
  sheet above. Below, `u` and Shift-u see only what was done below.
- A new sheet made from inside a block (File > `Clear Schematic`, Ctrl-n, answered `No`): the
  steps made on it are its own list, and a look from it keeps them from the first look on.
- ASE-L's own trip (Simulation > Netlist > `Recreate` pressed while the window is inside a
  block: up to the bench, the netlist, home again): the bench's list is still there
  afterwards.

**The list is empty after the way up, as before, when**

- something was changed below: an edit made there, also one taken back with `u`, one given
  up with `No` at the way up, or one saved; an edit two levels down empties the bench's list
  too; the block's own file written or removed by something else while the window is inside
  it counts as a change below;
- the undo was switched off below by a script (`xschem set no_undo 1`) and is still off at
  the way up;
- the sheet that comes back is not the one that was left: the cell's file, or the autosave
  file that carries the unsaved edits, was written by something else meanwhile (another
  session, a second tab on the same cell, another program);
- the window went to another sheet from inside the block (File > `Open`) or the undo kind
  was switched below;
- something was in hand at the way down (see Open 1), or the way down went into an embedded
  symbol (its way back changes the sheet above).

In doubt the list is empty. Nothing is said in that case (see Open 2).

## How

`undo_park_level()` (`src/save.c`), called by `descend_schematic()` and `descend_symbol()`
after every refusal and just before the level counter moves, puts the list of the sheet that
is left aside in `xctx->undo_park[]` (`Undo_park`, `src/xschem.h`): the three numbers and the
storage itself, which is the folder of step files with its id ring on disk and the slots in
memory (`mem_undo_park()`, `src/in_memory_undo.c`). The level below starts with an empty list
in storage of its own, so nothing done there can read or write a step of the sheet above.
The list goes aside only when it is the list of the sheet shown (`xctx->undo_level`: the
level at which the list was last emptied, given back, or started by its first step in
`push_undo()` and `mem_push_undo()`) and the sheet will provably come back
as it is: the file the way up will read holds the sheet byte for byte. With unsaved edits that file is this window's
autosave file, with none it is the cell's file. What that file is (device, inode, size,
time) is noted.

`go_back()` calls `undo_park_leave()` before its load (was a step left on the list below, is
the sheet below flagged, was the file opened below written: then the steps of the sheet
below are emptied there and then, whatever form the way up has; is the file that brings the
sheet back still the one noted) and `undo_park_back()` after it (the sheet came back as
expected: the storage of the level below is given up and the level's own is the window's
again, with the place of a cut's step on it, issue 2005's `xctx->cut_undo_cur`). `clear_undo()`, `mem_clear_undo()`, `delete_undo()` and `mem_delete_undo()` give up
what was put aside when the window loads another sheet at the same or a higher level, when
the undo kind is switched, and when the window is closed.

A way down that is refused returns before any of this: its list is untouched.

`undo_park_emergency()`, called by `sig_handler()` (`src/main.c`), keeps the step files that
wait for the sheets above when a signal ends xschem (see below).

## What else changed, measured against the code before

- **Folders under `XSCHEM_TMP_DIR`** (undo on disk). A window had one folder of step files
  for its life. Now, while it is inside a block, the folder of the sheet above waits, and a
  second one is made only if a step is taken below; that one is removed on the way up when
  the list comes back. Counted: one folder throughout the user's steps above, and none left
  after File > `Quit Xschem` pressed inside the block (answered `No`), after a tab closed
  inside a block, or after xschem ends on the bench.
- **Memory** (undo in memory). The slots of the sheet above are kept while the window is
  below; before, they were freed at the way down.
- **`xschem go_back 2` after the user's own way down** (a script's form of the way up, which
  does not empty the list): the list of the sheet above comes back when nothing was changed
  below. When something was changed below, the block's steps are emptied; before, they stayed
  in the window and `u` put the block's sheet into the window of the sheet above.
- **A signal that ends xschem while the window is inside a block** (undo on disk). Before,
  the one folder of step files was kept as `xschem_emergencysave_<block>_...`, and the steps
  of the bench in it went under the block's name. Now the steps of each sheet above are kept
  under that sheet's own name (`EMERGENCY SAVE DIR: .../xschem_emergencysave_tb_...` on
  stderr, one line per sheet), and the folder of the block is kept as before when a step was
  taken there. The unsaved edits themselves are in the autosave files, as before.
- **A hang-up (SIGHUP, the terminal closed) while the window is inside a block** (undo on
  disk). xschem keeps and removes nothing at a hang-up, as before; what stays under
  `XSCHEM_TMP_DIR` is now one folder `xschem_undo_...` per level that holds steps, where one
  folder stayed before (measured: three folders two levels down with a step on each level,
  one before).
- **`xschem clear force` typed inside a block.** The folder of the bench's steps stays under
  `XSCHEM_TMP_DIR` until the next way down or the close of the window; `u` on the untitled
  sheet does nothing with it. (File > `Open` and a load remove it at once.)

## Limits

- An edit below costs the list of every sheet above it, also when it was taken back before
  the way up. That is the option chosen; the larger cures of the card (`floor`, `ring`) keep
  it.
- A sheet with no unsaved edit keeps its list only when its file holds exactly what the
  window shows. That is so after File > `Save`; it is not so when a script took the `*` off
  an edited sheet (`xschem set_modify 0`), and then the list is empty, as before.
- The quiet walks (`xschem descend <n> 0`, `xschem go_back 2` after it: the annotations'
  walk) never emptied the list and are as they were.
- A quiet way down typed on a sheet that has a list and not taken back (`xschem descend <n>
  0`, a script's road) leaves the list of the sheet above in the window, as before; `u` there
  puts the sheet above into the block's window (older). A look made from there does not put
  that list aside for the block: the look's load empties it, as before.
- A look into a block in another tab (File > `Open selected schematic in new window`) was
  never a problem and is as it was: each tab has its own list.
- With the autosave off, a sheet with unsaved edits is left only when its autosave file holds
  it (issue 1951); then the list is kept as above. Otherwise the way down is refused and the
  list is untouched.
- A move begun with the key `m` and then left by the key of the way down is put down first
  (the way down ends it as its release would), and the list IS kept, with the move's step and
  the steps before it (driven by keys). Begun and stepped by command and
  left through the form's road, `u` after the look took back the edit before it and showed no
  empty step.
- File > `Clear Schematic` (Ctrl-n) pressed on a sheet that has a list leaves that list in
  the window, as before (older): the steps made on the
  new sheet go on top of it, and `u` pressed past them brings the cleared sheet under
  `untitled.sch`. A look into a block from the new sheet used to empty that list by the way;
  the look keeps it now, so it no longer hides this. Not cured here.
  The close of the last tab is not such a door: it empties the list (issue 2002), from
  inside a block too, where the walk up of the close gives the bench's list back first
  (rows J of the suite).

## Open

1. **Something in hand at the way down.** A symbol, a text or a pin being placed is not put
   down by a way down and does not come back (issue 1956); the step its placement took would
   show nothing at `u`. The list is not kept then, as before. The same when the verb is
   typed with a move, a copy or a paste under way; a move begun with `m` and left by the key
   of the way down is put down first, and then the list is kept. The same for a COPY that
   hangs on the pointer after Ctrl-v, by every way down, the form `Descend into ...`
   included: the copy is given up there (issue 2005), and `u` after the look does nothing,
   so the edits made before the copy can no longer be taken back (measured: a device
   deleted, a wire drawn, Ctrl-c, Ctrl-v, the form, Ctrl-e, `u`: nothing changes). A block
   that was CUT and hangs is the exception: through the form it comes back put down, with
   the list (`u` takes it off, `u` again undoes the cut). The alternative: take that one
   step back and keep the rest.
2. **Nothing is said when `u` finds an empty list after a way up.** The card's option `say`
   was not chosen; it can ride with this one for the cases above where the list is given up.
3. **An edit below that is taken back with `u` before the way up still empties the list.**
   The alternative is to compare the sheet below with what it was.
4. **The autosave file cannot be read at the way up.** The bench then comes back empty, as
   before this issue (the load of that file fails; an older defect, not cured here). The
   file is still the one that was noted, so the list is kept, and `u` brings the sheet of
   before the last edit back; before, nothing did. Shift-u after that `u` shows the empty
   sheet again. File > `Save` pressed on the empty bench without `u` writes the empty sheet
   over the cell's file (older: the code before this issue does the same). By the rule
   above ("the sheet that comes back is not the one that was left") the list would be empty.
   Kept, until that load is cured.

## Tests

`tests/headless/test_undo_kept_across_a_look_2008.tcl`, registered for both arms; its groups
about the list run with the undo on disk and in memory, and two rows start a process of
their own (`tests/headless/undo_kept_child_2008.tcl`) that ends one level down, by `exit` and
by a signal. A tip-of-the-day question
(`undo-kept-across-a-look`, topic `Undo`).
