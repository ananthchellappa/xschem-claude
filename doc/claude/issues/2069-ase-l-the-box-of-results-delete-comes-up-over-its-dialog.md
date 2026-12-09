# 2069 — ASE-L: the box of Results > `Delete…` comes up over its dialog

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=4`

Item R of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`question-box-of-results-delete-comes-up-where-the-window-manager-puts-it`, option `over`;
found at the rehearsal of the ninth round's look cards). Receipt:
`doc/claude/left_1915_batch/receipts/R10-R-fix.md`. Suite:
`tests/headless/test_ase_results_box_over_dialog_2069.tcl`.

## What a designer did and saw

Results > `Delete…`, a row clicked, `Delete`: a small box titled `Delete Results` asks

> Delete 1 saved result?

(`OK`, `Cancel`). The box was given no place of its own, so the window manager placed it: at
1366x768 in the top left corner of the screen, away from the dialog whose `Delete` had just
been pressed. Measured on the code before this issue on the suite's bench at 1920x1080 under
openbox: the dialog at `+1+766`, the box at `+109+608` (row W1).

## What it does now

The box comes up centred on the dialog that asked, above it, with the keyboard on its `OK` as
before, and whole inside the screen: with the dialog dragged most of the way off the screen
(bottom right, top left) the box stays inside the screen, its frame included. It is placed
before it is first shown, so it does not jump. Measured under openbox at 1920x1080 and at
1366x768, also with the session window and the schematic window minimized, and with the Tip
of the day up (the box is above it). At the user's start line at 1366x768: the dialog at
`+692+20` (673 by 348), the box at `+920+150` (217 by 88), its middle on the dialog's middle.

The other box of the Results dialogs has the same cause and the same cure: `<name> exists.
Overwrite?` of Results > `Save…` comes up over the Save dialog.

A box goes away with its dialog. `Close` (or Escape, or the close button) in the Delete dialog
while its box was still up left the box on the screen, and its `OK` then deleted the result
named in a dialog that was gone; now the box goes with the dialog and nothing is deleted. Only
the box that dialog asked for: a box another door put up on the same session window (Session
> `Load State`'s question) stays.

The box stays above the window it stands on. Standing on its dialog, it went under it when
the dialog was raised (Results > `Delete…` chosen again; a raise by the window manager) and
was then wholly hidden with a live `OK`; it now belongs to that window for the window manager,
which keeps it above. And where a refused run key or entry brings the Command window forward
(issue 2068), a box that stands in the Command window's place is put back above it.

What the box answers: `OK` deletes and the dialog says `Deleted 1 saved result.`; `Cancel`,
Escape and the box's own close button delete nothing and say nothing; Return with the keyboard
on `OK`, where it starts, is `OK`. Two answers were wrong before this issue, for as long as the
box exists, and are repaired with it:

- **Return with the keyboard on `Cancel`** (one Tab) did what `OK` does: the result was
  deleted, the saved result written over, the session's unsaved edits discarded. It now
  cancels, in all three boxes this code makes (`Delete 1 saved result?`, `<name> exists.
  Overwrite?`, and `Discard unsaved edits of this session and load …?` of Session > `Load
  State`). Measured on the disk in each (rows W10, W11, W13).
- **`OK` in `<name> exists. Overwrite?` wrote over ANOTHER saved result** when the name in the
  Save dialog was changed while the box was up: the box holds neither the pointer nor the
  keys, the dialog under it stays live, and `OK` read the name from the dialog again. The box's
  `OK` now writes over the result the box named and no other: with another name (or Directory)
  in the dialog by then, it asks about that name if it exists (`other exists. Overwrite?`) and
  saves if it is new, as `OK` in the dialog itself does (row W12).

## Limits

- Only the two boxes of the Results dialogs. The same kind of box at Session > `Load State`
  (a session with unsaved changes) and at the overwrite question of `Save State` is placed by
  the window manager, as before.
- When the dialog that asked is not on the screen (a script's call) the box comes up over the
  session window, a menu bar's height above its middle.
- The frame around the box is taken to be the frame the window manager put around the dialog.
- The user's own X server was not measured. That the box stays above its dialog is the window
  manager's doing (measured under openbox); with no window manager at all a raised dialog
  covers it.
- The box `<name> exists. Overwrite?` names the name, never the Directory. After the Directory
  is changed under the box to one that holds a result of that name too, `OK` writes nothing
  and the box comes back reading the same words: it is now about the folder in the dialog.
- The Delete box names no result (`Delete 1 saved result?`), and its `OK` deletes the rows that
  were selected when `Delete` was pressed: another row clicked in the dialog under the box is
  not what is deleted. As before (Open 3).
- A result that is removed while the box is up is said as already gone (issue 2015); one that
  is REPLACED meanwhile by another result of the same name is deleted by that name. As before
  (Open 4).
- The overwrite question of `Save State` was measured for the name typed under the box: its
  `OK` writes the state the box named (it does not read its form again). Nothing was changed
  there.

## Open

1. Whether the two other boxes of the same kind (Session > `Load State`, the overwrite
   question of `Save State`) should come up over the session window or their dialog too.
2. Whether a box should go away with its dialog (built: a box left behind had a live `OK`
   that deleted), or stay up until it is answered.
3. Whether the Delete box should name what it deletes (`Delete r09?`; for several the count
   and the first names).
4. Whether a result replaced by another of the same name while the box is up should be
   looked at again by its saved time before it is removed.
