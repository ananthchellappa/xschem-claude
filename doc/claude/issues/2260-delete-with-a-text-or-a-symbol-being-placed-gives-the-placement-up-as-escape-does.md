# 2260 — Delete with a text or a symbol being placed gives the placement up, as Escape does

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=1`

Item E of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card
`delete-with-a-text-or-a-symbol-being-placed-leaves-the-placement-up-and-the-next-click-is-swallowed`
(found beside the Escape items, issues 2205 and 2193; the second reading of item U, its F5).
The receipt is `doc/claude/left_1915_batch/receipts/R14-E-fix.md`; the probes and their logs
are in `/home/analog/gbs15/R14/E/`. Suite:
`tests/headless/test_delete_gives_up_a_placement_2260.tcl` (registered, both lists).

## What a user did and saw

`t`, a text typed, `OK`: the text hangs on the pointer. A change of mind, and the Delete key
instead of Escape. Measured on the code before this issue, with the settings of the Cadence
keys:

- The text went, but as a DELETE of a thing on the sheet: the title got its `*` on a sheet
  nothing had been done to, and `u` put the text ON the sheet, at the place where the pointer
  had been.
- The placement's state stayed up with nothing on the pointer (`ui_state` 1056 for a text,
  8224 for a symbol asked by `xschem place_symbol`), and the next click took that state down
  and did nothing else: a click on a device selected nothing. The second click worked.
- The session log held `xschem delete` for it.
- The same with Edit > `Cut` (`xschem cut`), with `xschem delete` typed, and with Ctrl-x in
  the profile where that key cuts; the cut also wrote the thing in hand over the clipboard.

## What it does now

Delete with a text or a symbol on the pointer is the give-up and nothing else, by Escape's
own road: the thing goes, nothing is selected, nothing is in hand, no undo step is made (`u`
after it takes back the edit made before the placement, and nothing comes onto the sheet),
the title is as it was, and the next click is an ordinary click. The clipboard file is byte
for byte what it was.

The doors: the Delete key, Ctrl-x where it cuts, Edit > `Cut` and `xschem cut`, Edit >
`Delete` and `xschem delete`, and the right-button menu's `Cut` and `Delete` (the right
button raises that menu with a thing in hand too). They are the doors that give a copy in
hand up since issue 2005, through the same function (`paste_in_hand_given_up()`,
`src/callback.c`), which now takes a text and a symbol in as well. The right-button menu's
`Delete` did not ask that function before: with a copy in hand it deleted the copy as an edit
(the `*`, a step); it now gives the copy up as the other doors do.

**The session log.** A thing asked in the Command window (`xschem place_text`, `xschem
place_symbol ...`) has a line for its start, and the give-up writes the line Escape writes
for it (issue 2193):

    xschem place_text
    xschem abort_operation 1

and no `xschem delete` for the Delete key. A typed `xschem delete` or `xschem cut` is still
written, after that line, and given again it deletes nothing, as in the session. A text
taken by `t` has no line for its start and the Delete key writes none. Given again, each of
these ends as the session did.

## Limits

- **A pin or a label of a form being placed** (Add Pin, Add Wire Label; the bit
  `START_SYMPIN`) is not taken in: Delete there is as before. Its form has its own way out
  (Escape, the form's Cancel), and what Delete does with a pin in hand was not measured (a
  probe's `xschem add_sch_pin -place` put nothing in hand on the fixture bench).
- **A read-only sheet**: a placement cannot begin there; not driven.
- The give-up keeps what Escape keeps: with `escape_deselects` off the selection made before
  a placement that kept it stays (a text by `t` drops the selection when it starts, issue
  2006).
- A window that is busy (a form up) refuses the give-up as it refuses Escape: the thing stays
  in hand and the key does nothing.

## Open (the user's to decide)

1. **Cut gives the placement up too.** The card names Delete. Built: Ctrl-x, Edit > `Cut`
   and the right-button menu's `Cut` do the same, and the right-button menu's `Delete` gives
   a copy in hand up as well. The other option: only the Delete key and Edit > `Delete`;
   the cut of a thing in hand then stays what it was (the thing is written over the
   clipboard, the click after it is lost).

## Suite

`tests/headless/test_delete_gives_up_a_placement_2260.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows D (the Delete key with a text by `t`, a text and a symbol
asked by their commands: what is in hand, the sheet, the next click, `u` and `U` against a
hand list; the second Delete deletes what the click selected), X (the other doors, and the
clipboard file's bytes), S (what was selected before the `t`), N (a copy in hand at the
Delete key, as before, and at the right-button menu's `Delete`; nothing in hand), L (the
session's lines given again through the replay door; with `--logdir`).
