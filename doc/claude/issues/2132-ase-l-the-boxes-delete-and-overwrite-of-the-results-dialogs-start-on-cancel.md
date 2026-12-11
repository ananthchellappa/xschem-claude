# 2132 — ASE-L: the boxes `Delete …?` and `<name> exists. Overwrite?` of the Results dialogs start on `Cancel`

**STAMP:** `v1 claim=fixed tree=86f251d48 stamped=2026-12-10 fix=taken open=2`

Item K of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`return-twice-in-save-as-writes-over-a-saved-result-and-return-after-delete-deletes` of the
batch's decision page, answered by the user on 2026-12-09 with `cancel` ("Both boxes start with
the keyboard on `Cancel`. As the overwrite box of Session > `Save State` does: Return then
cancels by whatever road the keyboard came, and `OK` is one click or one Tab away."). Found
beside issue 2069. Receipt: `doc/claude/left_1915_batch/receipts/R11-K-fix.md`. Suite:
`tests/headless/test_ase_delete_overwrite_boxes_start_on_cancel_2132.tcl`.

## What a designer did and saw

Results > `Save…`, a name that exists typed in `Save As`, Return (the form's own way to
submit), Return once more: the saved result was written over. The second Return answered a
question that came up under the finger: the box `keep exists. Overwrite?` came up with the
keyboard on its `OK`. The box of Results > `Delete…` did too: Return right after `Delete`
deleted the result (rows K2132-C1 and K2132-C2, red on the code before this issue: the result
gone from the disk, the saved result's own file written over).

## What it does now

- Both boxes come up with the keyboard on `Cancel`. Return then takes the box away and
  nothing is deleted and nothing is written over; the dialog under the box stays and says
  nothing (rows K2132-C1, K2132-C2, read on the disk).
- `OK` is one click away, or one Tab (the keyboard is then on `OK`) and the space bar (row
  K2132-C3: the result deleted; a click on `OK` in `keep exists. Overwrite?` writes over).
- Escape, `Cancel` and the box's close button answer as before (issue 2069).
- This is the start the overwrite box of Session > `Save State` has had since September
  (`ase::ui::confirm_safe_default`), now asked for by `ase::ui::rdel_delete` and
  `ase::ui::rsave_ok` too.

In the user's form, off screen at 1366x768 under openbox (the user's start line, a result
saved as `r10a`): Results > `Save…`, `r10a` typed in `Save As`, Return: the box `r10a exists.
Overwrite?` on the Save dialog with the keyboard on `Cancel`; Return once more: the box gone,
the saved result's description file byte for byte as it was, the Save dialog still up.
Results > `Delete…`, the row clicked, `Delete`, Return: the box gone, `r10a` on the disk.

## Limits

- **Return cancels with the keyboard on `OK` too.** In a box that starts on `Cancel`, Return
  takes the box away wherever the keyboard is: after one Tab the keyboard is on `OK`, and
  Return still cancels; the space bar presses `OK`. The same in the overwrite box of `Save
  State`, as before (row K2132-C4; Open 1).
- The third box of the family, `Discard unsaved edits of this session and load …?` of Session
  > `Load State`, still starts with the keyboard on `OK` (row K2132-C5; Open 2, and Open 1 of
  issue 2130).
- That a new box is given the keyboard is the window manager's doing (measured under
  openbox). Where the keyboard stays in the Save dialog's `Save As`, a second Return asks the
  same question again and writes nothing (row K2132-C6; the same before this issue).

## Open (the user's to decide)

1. Whether Return with the keyboard on `OK` (after a Tab) should answer `OK`, in the three
   boxes that start on `Cancel`. Today it cancels there and the space bar is the key for `OK`.
   ANSWERED on 2026-12-10 (`ok-on-ok`) and built as issue 2186: Return presses the button
   that holds the keyboard; row K2132-C4 is turned.
2. Whether the box of Session > `Load State` should start on `Cancel` as well (it discards
   the unsaved edits of a session). Measured by the second reader of this item: one Return
   at that box drops the session's unsaved edits (issue 2130, Open 1).
   ANSWERED on 2026-12-10 (`cancel`) and built as issue 2186; row K2132-C5 is turned.
