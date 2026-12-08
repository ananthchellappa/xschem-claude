# 1956 — The way down does not write what is in hand, and its refusal is said once

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=3`

Two cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user
on the evening of 2026-12-07 and built in its seventh round:
`symbol-in-hand-at-the-way-down-comes-back-dropped` (option `asbefore`) and
`raw-line-under-the-way-down-refusal` (option `repair`). Built in two passes; the second after
the second reader (`/home/analog/gbs15/driver/verify7_W.md`), whose first finding was a block
of the user's lost by the first pass. Receipt: `doc/claude/left_1915_batch/receipts/R7-W-fix.md`.
Suite: `tests/headless/test_in_hand_not_written_at_the_way_down_1956.tcl` (registered, both arms).

## What a user did and saw

1. **A symbol in hand came back put down.** An edit, not saved (a wire drawn); a block's symbol
   taken in hand, so that it hangs on the pointer; without a click, `e`. The editor goes down
   into the symbol in hand. On the way back up (Ctrl-e) the symbol stood on the sheet where the
   pointer had been: put down, not selected, not in hand. Escape did not take it away and `u`
   did not either. Made by issues 1951 and 1952: the way down writes the sheet's autosave file
   afresh, and a symbol in hand is on the sheet's list at that moment.
2. **The refusal was said twice.** With the autosave off and an unsaved edit on the bench, the
   dialog `Descend into x1`, `OK`: the Command window held the refusal's sentence, which names
   the ways out, and under it one more line in the program's own words:
   `hi_descend: cannot descend into x1 (unsaved-not-carried)`.

## What it does now

1. **"In hand" is only what a placement created and has not yet put down: the new symbol, the
   new text, the new pin.** The write that leaves the sheet leaves those out: the way down (`e`,
   Ctrl-x, the menu entry, the form `Descend into ...`, `xschem descend` typed, Descend symbol)
   and `xschem backup write` (which ASE-L's trips, the quiet walks and Open in new window call
   before they go). On the way back up the thing in hand is gone, with and without another
   unsaved edit, as before issues 1951 and 1952. `e` with a block's symbol in hand still goes
   down into it. The click that puts the thing down is an edit and is written as every edit is.
2. **Nothing that was on the sheet before the placement started is ever left out of a file,
   whatever is selected.** At the `t` key (and the context menu's Insert text, the screen grab)
   the user's selection rides along with the thing in hand. Every object of before is in the
   file and on the sheet after the way back.
3. **A paste in hand, a move and a copy under way are the user's own material** (a block that
   was cut lives only in its paste): they are written as before issues 1951 and 1952, at every
   door, and a paste in hand comes back put down.
   **Changed by issue 2005 (2026-12-08) for a COPY:** a copy that hangs on the pointer is
   left out of the write that leaves the sheet, as a text in hand is, and is not on the sheet
   after the way back (the original stands). A block that was CUT from this sheet keeps this
   rule: it is written at every door and comes back put down. And since issue 2006 the `t`
   key drops the selection when it starts, so nothing rides along with a text any more.
4. **The raw line is not said where the sentence was said.** After one of the three refusals
   that have a sentence of their own (the autosave off, the file not writable, another
   session's file) the dialog's road says nothing more. Every other refusal (a press on a
   label, a missing symbol) keeps its `hi_descend: cannot descend into ...` line: it is all
   that is said there. Without a display the editor echoes no sentence, so there the line stays.

**The first pass lost a block** (found by the second reader, in the user's form): `V4` deleted,
a click on `x1`, `t`, a text typed, `OK`, `e`, `OK` in the form, Ctrl-e: `x1` was gone from the
bench, the autosave file did not hold it, and `u` / `U` did not bring it back. The first pass
left out everything the placement had stamped, and at `t` the stamp is the whole selection.
Now only objects made by the placement are left out (point 2).

**In the user's form** (their start line on the bandgap bench, off screen at 1920x1080 and at
1366x768; logs under `/home/analog/gbs15/R7/W/reh/logs/`): `set autosave_backup 0` typed, `V4`
deleted, a click on `x1`, `e`, `OK` in `Descend into x1`: the window stays on the bench and the
last line of the Command window is

`Descend: not going down. 'tb_bandgap.sch' has unsaved edits and the autosave is off: File > Save first, or type set autosave_backup 1 in the Command window, then go down again. The way back up would read the saved sheet and lose the edits. Nothing was changed.`

with no `hi_descend:` line under it. Then `set autosave_backup 1`, the block's symbol taken in
hand, `e`, `OK` in `Descend into x2`: down into the block; Ctrl-e: the bench with its `*`, `V4`
gone, 25 objects as before the symbol; `u` twice: nothing appears. The second reader drove
Ctrl-x and Edit > `Push schematic` with a symbol in hand in the user's form: the same. The
steps of the lost block, after the repair: see the receipt ("Runs", `W2`).

| in hand | the way | what the file holds | what comes back |
|---|---|---|---|
| a block's symbol | `e`, the form, `xschem descend` typed | every object of before, not the symbol | the sheet of before; `u` twice changes nothing |
| a text, the block (or several objects) selected before `t` | `e`, the form, `xschem descend` typed, `xschem backup write` | every object of before, the selected ones included, not the text | the sheet of before, the block on it |
| a pin | `xschem backup write`; the form's road | every object of before, not the pin | the sheet of before |
| a block that was cut from this sheet, in hand as a paste | `e`, the form, `xschem descend` typed, `xschem backup write` | the block, as before issues 1951 and 1952 | the block put down on the sheet |
| a copy in hand as a paste (since issue 2005) | the same | every object of before, not the copy | the sheet of before; the original stands |
| a wire being drawn, a move, a copy under way | `xschem backup write` | as before: they are not on the sheet's list (or stand at their old place) until their end | unchanged |

## The cause

`descend_carry_check()` (`src/save.c`) writes the autosave file through `write_backup()`, which
writes the sheet's whole object list, and what is in hand is already on that list. The creators
of a thing that can be taken in hand (`place_symbol()`, `place_text()`, `create_pin()`) now note
the id counters just before they create (`placement_creates()`, `src/select.c`);
`stamp_placement_preview()` takes that note over, and the writers of the sheet file skip, while
`write_backup_leaving()` asks them to, only a stamped object whose id is above the note
(`skip_in_hand()`, `in_hand_begin()`). A stamp with no note of its own (a paste, a graph, an
image, a screen grab) names nothing as created. With the arm bits taken by a deselect (the
form's road unselects everything first) the thing is left out while no edit was declared since
the stamp (`xctx->preview_modify_seq`). The write after an edit (`set_modify()`) is not
narrowed. The raw line came from `hi_descend_finish` (`src/xschem.tcl`), which now asks
`descend_refusal_said` first.

## Limits

- **A graph, an image or a screen grab in hand is written** and comes back put down, as in the
  sixth round (their creators leave no note; nothing of the sheet is ever left out for them).
- **A text or a pin in hand with nothing else selected cannot be taken down by a key**: `e`
  needs a selected block. With a pin in hand `xschem descend` typed is refused and writes
  nothing.
- **A thing left on the sheet by a deselect is the document's once an edit follows it** (the
  editor's older rule leaves it in place); until then no file held it and the way down leaves
  it out. A pin on a road that goes through the editor's own repair of an abandoned placement
  ("Pending placement abandoned by a deselect; object left in place") is the document's from
  that moment, as before (the second reader, by script).
- After the way down and up `u` takes nothing back, the wire drawn before included: the way
  down and up empties the undo list. Older; measured, not changed.
- Older, met by the second reader and not changed: Escape after `t` with devices selected
  deletes those devices (`u` gives them back).

## Open (the user's to decide)

1. **A graph, an image or a screen grab in hand** at the way down: written (built), or left out
   as a symbol is.
2. **`xschem backup write` leaves out what is in hand too.** It is the write of ASE-L's trips
   and of the quiet walks. The other choice: only the user's own way down.
3. The line `hi_descend: cannot descend into ...` still stands alone for the other refusals,
   and is still said under no sentence when there is no display.
