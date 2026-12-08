# 2005 — A copy in hand is in no autosave file until it is put down

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=4`

Item G of the ninth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page, answered by the user on the morning of 2026-12-08, both with `repair`:
`cancel-at-recovery-then-a-paste-loses-the-earlier-sessions-edits` ("The paste writes the
autosave file only when the copy is put down") and
`copy-still-on-the-pointer-after-ctrl-v-is-in-the-autosave-file-and-comes-back-put-down` ("a
copy that is still in hand is left out of the autosave file, as a text in hand is"). The first
was written down as issue 1977, Open 4; the second was found while the look steps of the
eighth round were rehearsed. The receipt is
`doc/claude/left_1915_batch/receipts/R9-G-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R9/G/`. Suite: `tests/headless/test_paste_in_hand_writes_nothing_2005.tcl`
(registered, both arms).

"A copy in hand" below is what hangs on the pointer after Ctrl-v, Edit > Paste, the context
menu's Paste or File > Merge, until a click puts it down.

## What a user did and saw

Measured on the code before the cure, on a test bench with the user's settings and from the
user's start line on a scratch copy of the bandgap bench:

1. **The copy came back put down.** Click a device, Ctrl-c, Ctrl-v: the copy hangs on the
   pointer. At that moment the title already had its `*` and the autosave file beside the cell
   held the copy. If xschem ended there (a crash, a closed terminal), the next start asked
   `Recover unsaved changes?` for a sheet that had no edit, and `Yes` put the copy on the
   sheet, put down, with no undo step that took it away.
2. **`Cancel` at the recovery question, then a paste.** A session deletes a device and ends
   badly; its edit is in the autosave file. The next start asks `Recover unsaved changes?` and
   the user answers `Cancel` ("Cancel: open the sheet as saved and leave the file; the first
   edit made here replaces it."). Click a device, Ctrl-c, Ctrl-v: the file was written over
   with the saved sheet and the copy, also when the paste was then given up with Escape. The
   earlier session's edit was gone by a copy that was never put down.
3. **The same family:**
   - On a sheet with unsaved edits the autosave file was written again at Ctrl-v, with the copy
     in it, and once more at Escape, without it.
   - A paste that brings nothing (an empty clipboard, a file with no object) set the `*`, wrote
     the autosave file and left an undo step whose `u` showed nothing.
   - The way down into a block with a copy in hand wrote the copy into the bench's file, and on
     the way back it stood on the sheet, put down (issue 1956 had kept that on purpose).

## What it does now

- **A copy in hand declares nothing.** The title keeps the mark it had, no autosave file is
  written, and one that is there is not written again. If xschem ends with the copy on the
  pointer, the next start asks nothing about a sheet that had no edit, and offers a sheet with
  edits as it was before Ctrl-v.
- **The click that puts the copy down is the edit:** the `*`, the autosave file with the copy
  in it, one undo step (`u` takes the copy away, `U` puts it back), as before.
- **A paste that is given up leaves the title and the files beside the cell exactly as they
  were** (Escape, `u`, `U`, Delete, the menu's `Delete` and `Cut`, the cut key Ctrl-x where it
  is one, another gesture started over it). Delete and Cut with a copy in hand are the give-up
  and nothing else: no step is left, and `u` afterwards brings no copy back. (In the user's
  form the key Ctrl-x goes down into a block and is not a cut.) After `Cancel` at the recovery
  question, a paste that is given up leaves the earlier session's file as it was, and the next
  start offers it again. Only a copy that is PUT DOWN is "the first edit made here" and
  replaces that file, as the box says.
- **A write that leaves the sheet leaves the copy out**, as it leaves out a text or a symbol
  in hand: the way down (`e`, the form `Descend into ...`, `xschem descend` typed) and
  `xschem backup write` (which ASE-L's trips, the quiet walks and Open in new window call
  before they go). On the way back the copy is not on the sheet; the original stands. Every
  device that was on the sheet before Ctrl-v is in the file, whatever was selected.
- **A block that was CUT from this sheet and hangs on the pointer is as it was before this
  issue** (issue 1956's third rule): the cut is the edit, the block lives nowhere but in its
  paste, so it is written while it hangs (the autosave file, the way down, `xschem backup
  write`) and is on the sheet, put down, after a look into a block, also when something was
  copied meanwhile below. That holds while the clipboard is still what the cut wrote: after a
  Ctrl-c in this or another xschem, Ctrl-v brings a copy of something else.
- **A paste that brings nothing changes nothing:** no `*`, no file, no undo step.
- **A deselect while the copy hangs** (`xschem unselect_all` typed in the Command window, or
  any command that unselects) leaves
  the copy on the sheet, as it always did, and that copy is an edit from the next event on: the
  `*`, the autosave file with the copy in it; one `u` takes it away (rows L of the suite).

## The cause

`merge_file()` (src/paste.c), the one road of every paste and merge, ended with a flat
`set_modify(1)`: the paste was declared as an edit when it STARTED, and that declaration is
what writes the autosave file. The teardown of a paste that is given up
(`abort_pending_merge()`, src/callback.c) then deleted the copy with a second declaration and
afterwards put the flag back and removed the file it had written (issues 0244 and 1977), which
could not give back a file of an earlier session that the first write had replaced.

Now `merge_file()` holds its declaration while a copy is in hand or nothing came with the
paste (`xctx->modify_hold`, issue 1716: the flag, the title and the file are left alone and
only the caches of the redraw are flushed). The click that puts the copy down declares the edit
in the accept arm of `move_objects(END)` (src/move.c), as it did. `abort_pending_merge()` holds
the declaration of its delete too, as long as nobody else declared an edit since Ctrl-v, and no
longer restores or removes anything. `merge_file()` takes issue 1956's note of what a placement
creates (`placement_creates()`, src/select.c) before it loads, so `in_hand_begin()`
(src/save.c) leaves the copy out of a write that leaves the sheet, with `STARTMERGE` as the
paste's arm bit. A paste that gave out no id takes its undo step back (`undo_gesture_drop()`).
A cut notes the clipboard file as it left it and the sheet (`clipboard_cut_note()`,
src/save.c, at the three doors of a cut); `merge_file()` asks `clipboard_holds_this_cut()`, and
a paste that is the cut of this sheet takes no creator's note and is declared as before
(`xctx->merge_is_cut`; `abort_pending_merge()` then restores what it restored before this
issue, `xctx->pre_merge_modified` included). Delete, Ctrl-x and the verbs `xschem delete` and
`xschem cut` ask `paste_in_hand_given_up()` (src/callback.c) first.
A copy that loses its bit to a deselect (every `unselect_all()` zeroes the gesture bits when
something is selected, and a paste in hand always is) was an edit only because of the
declaration at Ctrl-v; `merge_file()` now notes that a copy is in hand and undeclared
(`xctx->merge_undeclared`), and `callback()` declares it at the entry of the next event when
the bit is gone and the stamp still names the copy (`declare_paste_left_in_place()`,
src/callback.c).

## Limits

- **Issue 1956's third rule holds for a cut of this sheet only.** A COPY in hand is not on the
  sheet after a way down and up (rows M1 to M3 of
  `test_in_hand_not_written_at_the_way_down_1956`); a block that was cut from this sheet is
  (rows M4 to M8). Open 1.
- **The note "this paste is the cut of this sheet" ends** when the clipboard file is written
  again by anyone (a Ctrl-c or a cut in this or another xschem: the paste is then a copy of
  something else, rows W6, W7 of the suite); when the block is put down (a second Ctrl-v is a
  copy of a block that is on the sheet, row W5b); and while `u` has taken the cut back (the
  block is on the sheet again, so a Ctrl-v is a copy and stays out of every write; `U` makes
  the cut again and the note with it; rows W7b to W7d).
- **The note is the window's own.** A block cut on the bench and pasted one level down, or in
  another tab or window, is a copy there: nothing is declared for it and it is left out of
  every write while it hangs. The block then lives in the clipboard and in the undo list of
  the tab it was cut in (`u` there brings it back).
- **The note stays, rightly, where the block is still only in the clipboard:** after a cut and
  a look into a block and back with nothing in hand, and after a cut and a deselect. It also
  stays when the cut block in hand was put on the sheet by a look and back or left there by a
  deselect: a second Ctrl-v is then declared and written while it hangs, as every paste was
  before this issue (nothing is lost). The same after a cut, `u` and another edit: the undo
  list stands where it stood after the cut, so the note holds again.
- **A look into a block and back keeps the undo list (issue 2008), and the place of the cut's
  step comes back with it:** a cut, a look, `u`: the block is on the sheet again and a Ctrl-v
  is a copy, in no file (rows J12 to J14 of the suite). A cut block that hangs at the form's
  way down is on the sheet after the way back, and `u`, `u` take the paste and the cut back
  (rows J1 to J8). A COPY that hangs at the way down is given up, and the list is then not
  kept: `u` after the look does nothing, so the edits made before the copy can no longer be
  taken back (rows J9 to J11; issue 2008, Open 1).
- An edit that is declared WHILE the copy is in hand (a command typed in the Command window)
  is written as every edit is, with everything the sheet holds at that moment, the copy
  included; when the paste is then given up the file is written again without it (rows M0, M1
  of the suite). The same holds for a text or a symbol in hand since issue 1956.
- **File > Save (Ctrl-s) with a copy in hand** (measured; rows V of the suite). On a sheet with
  no unsaved edit Save writes nothing, as for any sheet with no edit, and the copy is still in
  hand; before, the copy was written into the saved file and left on the sheet. On a sheet WITH
  unsaved edits Save is as it was: it unselects, so the copy is left on the sheet, and the saved
  file holds it (issue 0358, older). Open 2.
- A click that does not move the copy (the pointer where it was at Ctrl-v) puts it down, with
  the `*` and the file (measured). The state the suite of issue 0244 calls the bare arm (the
  move of the paste given up by `xschem move_objects abort` typed, the copy lying on the
  sheet) is still not a copy put down: Escape removes it, and nothing is declared.
- **A copy left on the sheet by a deselect is declared at the next event of its window** (a
  move of the pointer over the sheet, a key, a click), not at the deselect itself. Between the
  two the title is clean. Three doors can come in between when commands are typed one after
  another with no event of the sheet (in the user's form a key or a move of the pointer comes
  first): File > `Quit Xschem` picked from the menu asks nothing; `xschem save` on a sheet
  with no other edit saves nothing; and a way down right after the deselect (`xschem
  unselect_all`, then `xschem descend`) leaves the copy out, so it is not on the sheet after
  the way back. The last is also what the form `Descend into ...` does (it unselects and goes
  down in one step), and is why the copy is not declared at the deselect itself: that would
  write it at the form's way down and bring it back put down.
- `xctx->pre_merge_modified` (issue 0244's note of the flag before the paste) is read only for
  a paste that is the cut of this sheet.
- Driven two ways: on a test bench with the user's settings, the keys and the mouse events
  given to the editor directly, on both arms; and from the user's start line on a scratch copy
  of the bandgap bench with a copy of the user's settings, with real mouse and key events at
  1920x1080 (the logs `G/reh/logs/after3_*.txt`; the same steps on the code before,
  `before2_*.txt`): the copy in hand and xschem ended by a signal, then the next start; a copy
  left on the sheet by `xschem unselect_all` typed, then a move of the pointer; and a
  device deleted, xschem ended, `Cancel` at the next start, a paste given up, File > Quit
  Xschem, the third start and its `Yes`.

## Open (the user's to decide)

1. **A COPY that hangs on the pointer is not on the sheet after a way down and up** (issue
   1956's third rule is reversed for a copy only; a block cut from this sheet comes back put
   down as before). The other way keeps every paste in the write that leaves the sheet, and
   then a copy in hand comes back put down after a look into a block.
2. **File > Save with a copy in hand** differs between a sheet with no unsaved edit (nothing
   is saved, the copy stays in hand) and a sheet with one (the copy is saved and left on the
   sheet, as before). The other ways: Save gives the copy up first on both, or leaves it in
   hand and out of the saved file on both (issue 0358).
3. **The `*` comes with the click that puts the copy down, not with Ctrl-v.** A designer who
   read the `*` as "a paste is under way" no longer sees it there; a move and a text in hand
   never showed it.
4. **With a paste in hand, Delete (key or menu) now gives up only the paste;** before, Ctrl-v,
   Ctrl-a, Delete emptied the sheet (one `u` brought it back). The same for the menu's `Cut`.
