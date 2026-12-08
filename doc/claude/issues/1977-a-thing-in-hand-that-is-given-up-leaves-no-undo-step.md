# 1977 — A thing in hand that is given up leaves no undo step, and Escape after `t` leaves the selected devices on the sheet

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=4`

Item U of the eighth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page, answered by the user on the night of 2026-12-07, both with `repair`:
`u-after-a-paste-given-up-puts-the-copy-on-the-sheet` ("A paste that is given up leaves no undo
step") and `escape-after-t-deletes-the-selected-devices` ("Escape gives up the text and leaves
the selected devices on the sheet"). Built in three passes (the third a small one after the
reader's closing read: a screen grab asked for with a thing in hand): the first for Escape; the second,
after the second reader (`/home/analog/gbs15/driver/verify8_U.md`) and the driver's rulings
(`/home/analog/gbs15/R8/rulings8_U.md`), for the keys `u` and `U`, for the autosave file of a
paste, and for the pin and label forms, the graph, the image and the screen grab. The receipt
is `doc/claude/left_1915_batch/receipts/R8-U-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R8/U/` and, the reader's, in `/home/analog/gbs15/R8/Uv/`. Suite:
`tests/headless/test_given_up_leaves_no_step_1977.tcl` (registered, both arms). Issue 1976 is
its twin for a click that moves nothing and a move that is given up.

"A thing in hand" below is: a paste (Ctrl-v), a text (`t`), a symbol, a pin placed from the
Add-Pin form (of a symbol or of a schematic), a label placed from the Add Wire Label form or
with Ctrl-p, a graph, an image, a screen grab. "Given up" is: Escape, the `u` key, the `U` key,
or another gesture started over it.

## What a user did and saw

Measured on the code before the cure, on a test bench with the user's settings and, for the
cards' own steps, from the user's start line on a copy of the bandgap bench:

1. **A paste given up.** Click a device, Ctrl-c, Ctrl-v, Escape: the copy is gone and the title
   is clean. Then `u`: the copy that was given up stood on the sheet, with the `*`. `u` again
   took it away, `U` put it back. A paste given up after `u` had cut off what could be redone,
   and after an edit the first `u` put the copy down in place of taking the edit back.
2. **Escape after `t` with devices selected.** Two devices selected, `t`, a text typed, `OK`:
   the text hangs on the pointer and the two devices ride along. Escape gave up the text and
   DELETED the two devices. `u` gave them back, and put the text that was given up on the sheet
   with them.
3. **The same family:**
   - A text, a symbol, a graph or an image given up with Escape: `u` put it on the sheet.
   - A pin or a label of a form given up: the first `u` showed nothing and set the `*`.
   - Each of them wrote an autosave file beside a sheet nobody had edited, and what could be
     redone before it was lost.
   - A graph or an image that was PUT DOWN had no undo step at all: `u` did not take it away.
   - `u` pressed with a symbol or a text in hand left it on the sheet, put down. `u` with a
     paste in hand took the copy away, but `U` then put it on the sheet. `U` with a paste in
     hand and nothing to redo left the copy on the sheet, exactly on the original.
   - After Ctrl-c, Ctrl-v, Escape on a sheet just opened, the autosave file stayed beside the
     cell under a clean title. File > `Quit Xschem` asked nothing, and the next start asked
     `Recover unsaved changes?` for edits that did not exist.

## What it does now

- **A thing in hand that is given up leaves no undo step, whichever key gives it up** (Escape,
  `u`, `U`). `u` afterwards takes back the edit made before the gesture, or does nothing on a
  sheet with no edit; `U` afterwards never puts the thing on the sheet; and what could be
  redone before the gesture can still be redone.
- **`u` or `U` pressed with a thing in hand gives up the thing in hand, and nothing else.** The
  next `u` takes back the edit made before it; the next `U` makes again what could be redone.
- **Escape after `t` gives up the text only.** The devices that were selected before `t` stay
  on the sheet, where they were, and are still selected. The same for a screen grab with
  devices selected.
  **Changed by issue 2006 (2026-12-08):** `t`, the context menu's `Insert text` and a screen
  grab drop the selection when they start, so the devices are not selected after Escape.
- **A thing given up writes nothing and leaves the title as it was.** A text, a symbol, a pin,
  a label, a graph, an image or a screen grab given up on a sheet with no unsaved edit leaves
  no autosave file; one that is there is not written again. **A paste given up on a sheet
  with no unsaved edit leaves no autosave file either** (it is written while the copy is in
  hand, and removed when the paste is given up), so the next start asks nothing. On a sheet
  WITH unsaved edits the file stays and holds the edits, without the copy.
  **Changed by issue 2005 (2026-12-08):** no file is written while the copy is in hand, so
  none is removed either.
- **A thing that is put down is one undo step:** one `u` takes it away, one `U` puts it back.
  That is new for a graph and an image, which had no step.
- **A screen grab asked for with a thing in hand** (a symbol, a paste, a pin of a form): the
  thing in hand is given up and the grab is in hand like any other grab. Before, the picture
  lay ON the sheet, not in hand and not selected, under a clean title.

## The cause

Every one of these gestures takes an undo step when it STARTS, before anything is put down
(`merge_file()` in src/paste.c; `place_text()` and `place_symbol()` in src/actions.c; the three
form arms `xschem add_symbol_pin|add_sch_pin|add_wire_label -place` in src/scheduler.c;
`grabscreen()` in src/draw.c), or took none at all (`xschem add_graph`, `xschem add_image`).
The teardown of a paste (`abort_pending_merge()`, src/callback.c) and of a placement
(`abort_placement_preview()`) then deleted the thing with `delete(1)`, which takes ANOTHER
step, and that one holds the thing that was given up: `u` put it on the sheet. The forms
deleted with no step and left the one of their start, whose `u` showed nothing. The `u` and `U`
keys had gates of their own: `u` let the pop take the paste's step (so `U` could put the copy
back), and `U` with nothing to redo only dropped the paste's bits and left the copy.

The deleted set was the placement's stamp (issue 0241), which is the whole selection at the
moment the thing was taken in hand; at the `t` key and at a screen grab the user's selection
rides along and is in it, so Escape deleted those devices too.

Now each start notes the undo list just before its push (`undo_gesture_note()`, src/save.c);
a graph and an image take their step at the start too, as a symbol does. A teardown takes that
push back and deletes without a step (`undo_gesture_drop()`), as long as that one push is the
only thing that happened to the list; otherwise it does what it did before. A placement given
up declares nothing (the sheet is what it was; `xctx->modify_hold`), so the title and the
autosave file are left alone; a paste given up on a sheet that was clean before Ctrl-v removes
the file it wrote (`remove_backup_if_owned()`). The `u` and `U` keys give up what is in hand
before the undo list moves (`undo_gives_up_gesture()`, src/scheduler.c), and that is then all
the key does. And the teardown deletes only what the placement created (`select_placement_created()`,
src/select.c, on issue 1956's note of what a placement made); what rode along is selected
again (`select_placement_riders()`).

## Limits

- **Issue 1956's "in hand" now covers a graph, an image and a screen grab too.** They carry
  the note of what a placement made, as a symbol does, so the write that leaves the sheet (the
  way down, `xschem backup write`) leaves them out while they are in hand. A paste in hand is
  still the user's own material and is written.
- **A graph and an image take an undo step when they are taken in hand** (they took none).
  Put down, that is their step; before, `u` did not take away a graph or an image that had
  been put down.
- An autosave file that stood beside a clean sheet before Ctrl-v (one that was not taken at
  the start) is replaced by the paste's write, as by any first edit, and goes when that paste
  is given up; before, it stayed, holding the clean sheet. Read from the code, not driven.
- A symbol, a pin, a label, a graph and an image drop the selection when they start, as
  before, so nothing is selected after they are given up. `t`, the context menu's
  `Insert text` and the screen grab carry a selection along.
- A wire held by one end (a stretch box) before `t` is not selected any more after Escape, as
  before; it is not deleted, as before.
- A screen grab asked for with a thing in hand was wrong after the second pass (the second
  reader's C1): the picture lay on the sheet and, new with that pass, was in no file, so a
  Quit that asks nothing lost it. `grabscreen()` gave up the thing in hand AFTER it had noted
  its step and stored its picture; it does so before now (third pass; rows GS of the suite,
  with a symbol, a paste and a pin of a form in hand; display arm).
- The label placed with Ctrl-p (`place_net_label()`) goes the road of a symbol: before, `u`
  after its Escape put the label on the sheet; now nothing comes. Measured by the second
  reader (`pD` rows c6 to c8), not by a row of the suite.
- The context menu's `Insert text` takes the road of the `t` key; not driven.
- With the undo switched off, or when something else moved the undo list while the thing was
  in hand (a command typed in the Command window), the teardown is what it was before.
- Driven two ways: on a test bench with the user's settings, the keys and the mouse events
  given to the editor directly, on both arms (the screen grab on a display only); and from the
  user's start line on a scratch copy of the bandgap bench with a copy of the user's settings,
  with real mouse and key events, at 1920x1080: the cards' own steps in the first pass, and the
  second reader's probes for the keys `u` and `U` and for the next start in the second. There
  the text dialog of `t` was answered by a stand-in. The forms, the graph, the image and the
  grab were driven on the test bench only.
- The line of issue 1962 over operating-point values ("before an edit") after a paste given up
  (`verify7_O.md`, M3) was not measured again.

## Open (the user's to decide)

1. **`u` with a thing in hand gives up only the thing in hand.** Before: a symbol or a text
   was left on the sheet, put down. The other way: `u` gives the thing up and also takes back
   the last edit before it.
2. **After Escape following `t` the devices that rode along stay selected,** as they were
   before `t`. The other way: Escape deselects them, as Escape with nothing in hand does.
3. **`U` with a thing in hand only gives it up;** the next `U` makes again what could be
   redone. The other way: that one press gives the thing up and also makes one step again.
4. **`Cancel` at the recovery question, then a paste: the earlier session's edits are gone at
   Ctrl-v** (the second reader's C2; older, the same on the code before this issue). His
   steps: a session deletes `V4` and is killed. The next start asks `Recover unsaved changes?`
   and the user answers `Cancel` (the box says: "Cancel: open the sheet as saved and leave the
   file; the first edit made here replaces it.").
   Click `V1`, Ctrl-c, Ctrl-v: the autosave file is written over with the saved sheet and the
   copy, and the deleted `V4` of the earlier session is lost there, by a paste that is not yet
   put down. Escape: before this issue the file then held the saved sheet; now it is removed
   and the next start asks nothing. **The removal of the file after the giving up comes AFTER
   that loss and does not make it:** what the earlier session held is gone at Ctrl-v in both;
   this issue only takes the last trace away, a file that no longer held it. A cure is not
   small: the paste's write would have to wait until the copy is put down, and that runs into
   issue 0244's rows on the paste's flag. Not built; a card.
   **Built as issue 2005 (2026-12-08):** a copy in hand declares nothing, and a paste that is
   given up leaves the earlier session's file as it was.
