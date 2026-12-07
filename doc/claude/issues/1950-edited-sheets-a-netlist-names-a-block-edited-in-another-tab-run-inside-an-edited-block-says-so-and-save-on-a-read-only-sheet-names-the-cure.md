# 1950 — Edited sheets: a netlist names a block edited in another tab, `Run` inside an edited block says so, File > Save on a read-only sheet names the cure

**STAMP:** `v1 claim=fixed tree=0104ce013 stamped=2026-12-07 fix=taken open=10`

Item E of the sixth round of the batch `doc/claude/left_1915_batch/`: three cards the user
answered on the morning of 2026-12-07, all three from the Open list and the Limits of
issue 1937. Built in two passes (a first cut, and a repair pass after the second reader,
`/home/analog/gbs15/driver/verify6_E.md`). The receipt is
`doc/claude/left_1915_batch/receipts/R6-E-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R6/E/`.

## What a user did and saw

On the bandgap bench of the sky130 workarea (`sky130_tests_ase/tb_bandgap`), ASE-L
launched and `ngspice_state1` loaded.

1. **A block edited in another tab.** The block `bandgap` is opened in a second tab, the
   capacitor `c2` is deleted there and not saved. Back on the bench's tab, Simulation >
   Netlist > `Recreate`: the netlist was written and held `c2` (a netlist reads every
   block from its saved file), and nothing said so.
2. **`Run` inside an edited block, or after an edit on the bench.** Ctrl-x into `x1`,
   Edit > `Make Editable`, delete `c2`, do not save, then Simulation > `Run`: `Status:
   Ready` after the run, the deck that was simulated held `c2`, and there was no word
   about the sheet. The same on the bench itself: `Recreate`, delete `V4` on the bench,
   `Run`: the deck held `V4`. `Netlist and Run`, one entry above, is refused inside an
   edited block since issue 1937.
3. **File > Save on a read-only sheet with unsaved edits.** The same block made read-only
   again with its edit (Edit > `Make Read Only`), then File > `Save`: it raised `xschem
   save: schematic is read-only (use 'saveas' to write a copy)`. A raise out of a menu
   entry is shown in Tk's error box, which cuts a line off after 45 characters. Ctrl-s on
   the same sheet wrote nothing and said nothing at all.

## The user's choices

1. "The netlist names a block that is edited in another tab, and goes ahead. A line in
   the Command window that names the sheet. The highlight stays as it is."
2. "`Run` goes ahead and says that the sheet has unsaved edits the netlist does not hold.
   A line in the Command window and over the status bar of the ASE-L window." (Its card
   also says: "The same holds for edits made on the bench since the last netlist.")
3. "A sentence that names Edit > `Make Editable`. In place of the raw error."

## What it does now

Every sentence below is copied from a run on the bandgap bench in the user's form
(`/home/analog/gbs15/R6/E/runs/e1_1920.log`, `runs/e5_1366.log`).

**1. The netlist names the sheet, and is written.** After every netlist ASE-L writes
(`ase::netlist_in_place`: `Recreate`, `Netlist and Run` and its key, `Run Campaign`,
`Re-run Point`, Export for Optimizer, Find in design) `ase::edited_elsewhere_say` asks the
engine which other tabs and windows hold a sheet with unsaved edits (`xschem get
unsaved_elsewhere`, new) and names each one the netlist was made from:

> ase: 'bandgap.sch' has unsaved edits in another tab or window. The netlist was written;
> it reads everything below the design from its saved file, so it is without those edits.
> To have them in the netlist, save that sheet in its own tab (File > Save), then netlist
> again.

The other tab keeps its edit, its `*` and its autosave file, untouched to the time it was
written. A sheet the netlist does not use is not named; a tab with no unsaved edit is not
named. With two tabs, each on an edited block of the bench, two lines are said, one for
each sheet. A symbol of the design flagged as edited in another tab is named in a symbol's
words ("save that symbol in its own tab"). The bench itself open a second time (the editor
asks `Warning: <file> already open.` first), edited in the second copy: asked with the
editor on the first copy, the line is `ase: 'tb_bandgap.sch', the design, is open in
another tab or window too, with unsaved edits there. The netlist was written from the
sheet as this window holds it, so it is without those edits.`; asked with the editor on
the edited copy there is no line and the netlist holds the edit (the second reader's
rows, `/home/analog/gbs15/R6/Ev/runs/p3_after.log`).

**2. `Run` says it, and runs.** `ase::ui::do_run_existing` asks before the run starts and,
once the run has started, says the sentence in the Command window and over the status bar
of the ASE-L window. It is a notice: the status word is the run's (`Running`, then the
green `Ready` or the red `Error`), and the line stands through the run and after it.

- From inside a block with unsaved edits, or below one (`ase::run_stale_why`: the cases a
  netlist is refused for in issue 1937):

  > ase: 'bandgap.sch' has unsaved edits that the netlist does not hold: Run simulates the
  > netlist as it was written last, without them. To simulate with them, save that sheet
  > (File > Save) and press Netlist and Run.

- On a bench that was edited after its netlist was written (`ase::run_stale_bench_why`):

  > ase: 'tb_bandgap.sch' was edited after the netlist was written and is not saved: Run
  > simulates the netlist as it was written then. To simulate the sheet as it stands,
  > press Netlist and Run.

  This one is read from the record ASE-L keeps at every netlist it writes: the bench was
  not marked as edited when the netlist was written, it is marked now, and the netlist
  file is still the one written then. So it is NOT said after a netlist and `Run` with
  nothing between, after a pan, a zoom or a selection, after File > Save, or after a
  netlist written with the edit already on the sheet (that netlist holds it).

The line follows what is true without a click in the ASE-L window: it goes at File > Save
of the sheet it names, and it comes back by itself when that sheet is edited again while
the netlist `Run` simulated still stands. The next netlist ASE-L writes, and the next
`Run`, end it (the next `Run` asks afresh). Followed in the user's form at 1366x768: File
> `Save` in the block: the line is gone at once, `Status: Ready` stays green; one more
Delete in the block: the line is back.

With the notice of issue 1938 standing too (a netlist written without its device OP save
cards), the line over the status bar holds both sentences, that one first, each on lines
of its own; when one cause ends the other sentence stands alone. At 1366x768 the two take
six lines over the status bar, inside the window; the window does not grow, so the table
above shows fewer rows while they stand (the second reader's measurement).

**3. File > Save on a read-only sheet with unsaved edits says the cure.** At the File
menu's `Save`, the toolbar's Save File button, the tab menu's Save and Ctrl-s, with no
raise and no box:

> 'bandgap.sch' is read-only, so it was not saved; its unsaved edits are still in the
> window. Make it editable first (Edit > Make Editable), then save it (File > Save). To
> write a copy under another name instead: File > Save as. Nothing was changed.

in the Command window, and in the status line of the window: `NOT saved: Edit > Make
Editable first, then File > Save (read-only: 'bandgap.sch')`. The way out comes first and
the sheet's name last: the status line is one label that cuts what does not fit at its
end, so a long file name is what is cut, never the cure (measured at 1366x768 with a file
name of 40 characters: the words up to the end of the way out need 386 px of the label's
531 px in the suite's window). The status line names the sheet because the tabs of a
window share it, and the tab menu's Save of another tab says it over the tab in front. It
is taken down by Edit > `Make Editable` (or `Make Read Only`) and by a save that works. The command typed (`xschem save`) still raises, with the same sentence behind
`xschem save: `, so a script cannot take a sheet that was not saved for one that was.

The cure was followed in the user's form, in a copy of the workarea: Edit > `Make
Editable`, File > `Save`: the title loses its `*` and the file on the disk is without
`c2`. File > `Save as` from the read-only sheet still writes a copy with the edit.

**A read-only sheet with NO unsaved edit** (every block the user descends into with their
settings) is not this card's case and does what it did before: Ctrl-s says nothing, the
File menu's `Save`, the toolbar and the typed command raise `xschem save: schematic is
read-only (use 'saveas' to write a copy)` (measured at each door on the tree before this
issue and on this one: `runs/m3_before.out`, `runs/m3_after.out`, the same lines).

## Rows

`tests/headless/test_edited_sheets_say_it_1950.tcl`, in both lists of
`tests/run_regression.tcl`. Its header names the rows that are red without the change;
the receipt says how each was seen red.

- V: `xschem save` typed (V1), the cure (V2), Save as (V7), the no-edit case typed (V9);
  with a display the File menu's entry (V3), Ctrl-s (V4), the toolbar (V5), the status
  line names the sheet (V6), the status line after the cure (V8), the three doors with no
  unsaved edit (V9), the tab menu's Save of another tab (V10).
- N (with a display): the block edited in a second tab (N1), asked from inside the block
  on the bench's tab (N4), a symbol (N5); controls: no unsaved edit (N2), a sheet the
  design does not use (N3).
- R, H: the block's sentence and its end after File > Save (R1); the bench: the plain
  cases say nothing (H1), the card's case (H2), what the record cannot tell (H3), asked
  from inside a block while the bench above was edited (H4). With a display the session
  window: `Run` on the edited bench (HB), the same with the editor on another window
  (HB2), from inside the edited block
  with a run under way (R2), that run's own end (R3), with the notice of issue 1938 in the
  product's words (R4), with the editor on another window (R6), the block saved and edited
  again with the ASE-L window not touched (M1).

Three tips of the day: `ase-netlist-names-block-edited-elsewhere`,
`ase-run-says-unsaved-block-edits`, `save-on-read-only-names-make-editable`.

## Limits

What the bench's record cannot tell, and what the product says there:

- **Undo back to the sheet that was netlisted.** The editor keeps a sheet marked as
  edited after `u`, so `Run` still says the bench's sentence. Its words are true there:
  the sheet was edited after the netlist was written and is not saved. `Netlist and Run`,
  or File > Save, ends it.
- **A bench that already held unsaved edits when its netlist was written, and is edited
  again.** `Run` says nothing: the mark was set before and after, and nothing tells the
  two apart. The netlist is without the later edit.
- **A netlist written by the schematic window's own Netlist button** over the file ASE-L
  wrote: `Run` says nothing about the bench until ASE-L writes the netlist again.
- **A block's own sentence after `u`** in the block back to its saved state: it stays,
  for the same reason (the editor's mark).

Others:

- **The editor's own Netlist button** does not pass `ase::netlist_in_place` and says
  nothing about a block edited in another tab (the second reader drove it).
- **A symbol with no schematic of its own** (a primitive) edited in another tab is not
  named: the netlist has no line that says which file such a symbol came from.
- The Run notice asks the window that holds the bench. With the bench open in two
  windows, the one that shows the bench itself is asked first.
- **Where the Save sentence is at 1366x768.** The long sentence is in the Command window,
  which there lies under the schematic window the key was pressed in; the status line of
  the schematic window carries the short one (`NOT saved: Edit > Make Editable first,
  then File > Save (read-only: '<sheet>')`), in view (the second reader's measurement of
  the status line's place).
- **A line that returns or changes is over the bar only.** The Command window gets its
  sentence at `Run`. When the line comes back at a new edit, or changes from the block's
  sentence to the bench's when the block is saved, only the line over the ASE-L status bar
  shows it.
- The status-line words the tab menu's Save says about ANOTHER tab stay over the tab in
  front until the pointer moves over the drawing. A save or a change of mode of that
  other tab takes them down too, unless another tab was saved in between.
- File > `Check and Save` on a read-only sheet says `Check and Save: read-only, NOT
  saved` in the status line, as before: it does not name the cure.

## Open

For the user to decide. Nothing of this list is built.

1. **`Run` asked on the bench while a block is edited in ANOTHER tab or window** says
   nothing (the netlist names such a block, card 1; `Run` asks only the bench's own
   window). The other way: the same line at `Run`.
2. **After the block (or the bench) is saved, `Run` of the older netlist says nothing**:
   the edits are no longer "unsaved", but the netlist is still without them. The other
   way: a line that the netlist is older than the saved sheet (the product can compare the
   files' times), until the next netlist.
3. **A file that is read-only ON DISK** opens read-only. With no edit, File > Save
   answers what it did before this issue. Made editable and edited, File > Save ends at
   the editor's own alert, because the file cannot be written; and when such a sheet is
   made read-only again with its edit, the new sentence names a cure (Edit > `Make
   Editable`, File > Save) that ends at that same alert. The other way: say there that the
   file cannot be written, and name File > Save as.
4. **The editor's own Netlist button** with a block edited in another tab: say the same
   line there, or leave the editor's button as it is.
5. **File > `Check and Save` on a read-only sheet**: give it the same sentence, or leave
   its status line.
6. **Where the Save sentence is shown**: the Command window and the window's status line.
   The other way: a box in front of the window, as an edit in a read-only view gets.
7. **A new edit after the save brings the line back.** After `Run` said its line and the
   sheet was saved (the line goes), a new edit of that sheet puts the line back over the
   bar, until the next netlist or the next `Run`. The other way: once down it stays down
   until the next `Run`.
8. **A block and the bench both edited: only the block is named**, and the bar changes to
   the bench's sentence when the block is saved. The other way: both sentences at once
   (the bar already carries two with the no-cards notice).
9. **After `u` back to the sheet that was netlisted** the bench's line stays (the editor
   keeps the sheet marked) and still sends the designer to `Netlist and Run`. Leave it,
   or word the line so that it does not.
10. **A netlist file touched or edited by hand** silences the bench's line until the next
    netlist ASE-L writes. Leave it (the designer made that netlist), or say once that the
    netlist was changed outside ASE-L.
