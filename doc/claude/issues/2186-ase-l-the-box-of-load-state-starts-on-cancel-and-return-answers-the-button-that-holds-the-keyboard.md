# 2186 — ASE-L: the box of Load State starts on `Cancel`, and Return answers the button that holds the keyboard

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=3`

Item J of the twelfth round of the batch `doc/claude/left_1915_batch/`: two cards of the
batch's decision page, answered on 2026-12-10 under the user's words "just go with your
recommendation for all":
`the-box-discard-unsaved-edits-and-load-starts-on-ok-and-one-return-drops-the-sessions-edits`
with `cancel` ("It starts on `Cancel`, as the other two") and
`return-with-the-keyboard-on-ok-after-a-tab-cancels-in-the-boxes-that-start-on-cancel` with
`ok-on-ok` ("Return answers the button that holds the keyboard. The first Return ... still
cancels."). They are Open 1 of issue 2130 and Open 1 and 2 of issue 2132. Receipt:
`doc/claude/left_1915_batch/receipts/R12-J-fix.md`. Suite:
`tests/headless/test_ase_boxes_return_on_focus_2186.tcl`.

## What a designer did and saw

- Session > `Load State` on a session with unsaved edits, a state chosen, `OK`: the box
  `Discard unsaved edits of this session and load …?` came up with the keyboard on its `OK`.
  ONE Return dropped the session's unsaved edits (row J2186-L1 on the code before this
  issue: the keyboard on `OK`, the state loaded, the edit gone).
- Results > `Delete…`, a row, `Delete`, Tab, Return: the box went and the row was still
  listed. In the boxes that start on `Cancel`, Return cancelled wherever the keyboard was,
  also after Tab had taken it to `OK` (rows J2186-D1, R1, S1 before this issue).

## What it does now

- **The box of Load State starts with the keyboard on `Cancel`**, as the overwrite box of
  Session > `Save State` and the two Results boxes do (`ase::ui::load_state_ok` asks for
  `ase::ui::confirm_safe_default`). Return right after the browser's `OK` takes the box away
  and nothing is loaded: the unsaved edits are still there (row J2186-L1).
- **In the four boxes that start on `Cancel`, Return answers the button that holds the
  keyboard**: the first Return, where the box starts, cancels; with the keyboard taken to
  `OK` by Tab, Return presses `OK`, as the space bar does (one more binding in
  `ase::ui::confirm_safe_default`). Read on the disk and in the session for all four:
  `Discard unsaved edits …?` loads the state (row J2186-L2); `Delete …?` deletes the result
  and the dialog says `Deleted 1 saved result.` (row J2186-D1); `<name> exists. Overwrite?`
  writes over the saved result (row J2186-R1); `Overwrite State` writes the state's file
  (row J2186-S1).
- Tab twice brings the keyboard back to `Cancel`, and Return cancels there; Escape cancels
  wherever the keyboard is; a click on `OK` answers `OK` (row J2186-L3). The close corner is
  as before.
- Where a box comes up (centred on its window, kept inside the screen, its row of buttons
  off the pointer; issues 2069 and 2130) is not changed: rows K2130-L1 to L5 and S1 to S3 of
  `tests/headless/test_ase_state_boxes_over_window_2130.tcl` hold, with L1 now reading the
  keyboard on `Cancel`.

## Rows

`tests/headless/test_ase_boxes_return_on_focus_2186.tcl`, both lists. Red on the code before
this issue (the suite with a copy of that source folder as `XSCHEM_SHAREDIR`): J2186-L1
(`{1 1 1 proceed 1 1 0 0}`: the keyboard on `OK`, the edit gone), L2 and L3 (Tab took the
keyboard to `Cancel`), D1, R1, S1 (Return on `OK` cancelled: the result there, the old file
there, the state's file unchanged). G1 is a guard. Three older rows pinned what this issue
replaces and are turned, with the reason beside each: K2130-L1 (the keyboard on `OK`),
K2132-C4 (Tab, Return cancels) and K2132-C5 (the third box starts on `OK`).

## Limits

- **Return with the keyboard anywhere else in the box cancels**, as before: only the two
  buttons take the keyboard, so this is the box's own window before a button has it.
- That a new box is given the keyboard is the window manager's doing (measured under
  openbox). Where it is not given, the keyboard stays where it was and no key reaches the
  box (issue 2132, Limits).
- A box asked through a script with no session window is not made; `ase::ui::do_load_state_from`
  called by a script loads without a question, as before (row J2186-G1 reads that nothing
  raises).
- The other questions of ASE-L (the quit and close roads' `Save State?`) are other boxes
  with their own buttons and are not changed.

## Open (the user's to decide)

1. **Tab then Return now deletes, writes over and discards** where it cancelled until this
   issue: a designer who learned "Return is always safe in these boxes" presses `OK` with
   it. This is the chosen option; it is listed because it changes what a key does in four
   boxes.
3. **The number pad's Enter answers nothing in the four boxes**, on `Cancel` and on `OK`
   (older: the boxes bind `<Return>` only; the second reader's rows `B1b`, `B2a`, `B3`: the
   safe side). Recommendation: `build` (the number pad's Enter does what Return does), in
   the second batch.
2. **A look is owed**: driven off screen, in the user's form too (their start line on a
   scratch workarea, the bench `test_ac`, under openbox): the box came up whole inside the
   screen at `464x108+609+401` on 1366x768 and at `464x108+292+713` on 1920x1080, above the
   ASE-L window and in front, the keyboard on `Cancel`; Return left the edits (the title kept
   its ` *`); Tab, Return loaded the state. Not seen on the user's own screen.
