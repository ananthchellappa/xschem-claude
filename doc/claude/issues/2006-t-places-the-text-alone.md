# 2006 — `t` places the text alone: the selection is dropped when the text starts

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=2`

Item G of the ninth round of the batch `doc/claude/left_1915_batch/`: the card
`text-put-down-with-devices-selected-moves-them-too` of the batch's decision page, answered by
the user on the morning of 2026-12-08 with `alone` ("`t` drops the selection when it starts, as
a symbol does: the text is placed alone"). It was found beside issue 1977 and is older than that
round. The receipt is `doc/claude/left_1915_batch/receipts/R9-G-fix.md`; the probes and their
logs are in `/home/analog/gbs15/R9/G/`. Suite: `tests/headless/test_text_placed_alone_2006.tcl`
(registered, both arms; the screen grab on a display only).

## What a user did and saw

Measured on the code before the cure, on a test bench with the user's settings and from the
user's start line on a scratch copy of the bandgap bench:

1. **Devices selected, `t`, a text typed, `OK`:** the text hangs on the pointer and the
   selected devices ride along with it. A click puts the text down, and the devices are put
   down with it, moved by as much as the text was carried. One `u` took the move back.
2. **The context menu's `Insert text`** did the same.
3. **A screen grab** (Tools > `Grab screen area`) taken with devices selected carried them along
   with the picture and moved them when the picture was put down.
4. A wire or a label that was selected rode along and was moved the same way.

A symbol, a pin, a label of a form, a graph, an image and Tools > `Insert text` dropped the
selection when they started; these three doors did not.

## What it does now

- **The `t` key and the context menu's `Insert text` drop the selection when they start**, as
  Tools > `Insert text` always did: the text is in hand alone, and when it is put down nothing
  else moves. One `u` takes the text away, one `U` puts it back.
- **A screen grab drops the selection when the picture is taken** (when the band is let go):
  the picture is in hand alone.
- **Escape after `t` gives up the text, and nothing is selected afterwards.** The devices that
  were selected before `t` stand where they stood. (Issue 1977 had made Escape leave them on
  the sheet AND selected; they are not selected any more, because `t` itself dropped the
  selection.)

## The cause

The `t` arm of `handle_key_press()`, the `Insert text` pick of `context_menu_action()` (both
src/callback.c) and `grabscreen()` (src/draw.c) took the new thing in hand without
`unselect_all()`, so `move_objects(START)` grabbed the whole selection with it. Each now calls
`placed_alone()` (src/callback.c) after its gates, where the `place_text` verb of the menu
unselects: it gives up a move, a copy or a drag under way (`abort_operation()`, so
`move_objects(ABORT)` or `copy_objects(ABORT)`) and then unselects.

## Limits

- **A move, a copy or a drag under way when the text starts is given up first**, by its own
  give-up: the device is back where it stood, its rubber wires are gone, no step is left and
  no `*` comes that was not there. That holds for `t`, the context menu's `Insert text` and the
  screen grab, also when the text dialog is then closed with `Cancel`, and during a drag with
  the button held (the release that follows moves nothing). Before this issue `t` with
  `Cancel` in mid-move changed nothing and the move went on in hand; with a text typed the
  moved device was deleted at Escape. Rows E, F, D of the suite; the screen grab in mid-move
  was read from the code, not driven.
- **The selection is dropped when `t` is pressed, before the text dialog comes up.** A dialog
  that is closed with `Cancel` leaves nothing selected, as Tools > `Insert text` does. Open 1.
- A screen grab that fails (a band too small) drops nothing: the selection goes only when the
  picture is taken in hand.
- The rows of issue 1956 that took a text in hand with a block selected and went down into the
  block by `xschem descend` or the `e` key (RD1, RD3 of
  `test_in_hand_not_written_at_the_way_down_1956`) now read that nothing is selected to go down
  into; the form `Descend into ...`, which selects the block itself, still goes down with the
  text in hand left out of the file (RD2, RD6).
- The label placed with Ctrl-p whose symbol cannot be placed still does not unselect (the last
  arm that does not; nothing is in hand there).
- Driven two ways: on a test bench with the user's settings, the keys and the mouse events
  given to the editor directly, on both arms (the text dialog and the context menu answered by
  stand-ins; the screen grab with a real pointer, on a display); and from the user's start line
  on a scratch copy of the bandgap bench, with real mouse and key events and the real text
  dialog, at 1920x1080 and at 1366x768 (`G/reh/logs/after3_t_*.txt`). The context menu and the
  screen grab were driven on the test bench only.

## Open (the user's to decide)

1. **`t` and then `Cancel` in the text dialog leaves nothing selected.** The other way: the
   selection is dropped only when the text is typed and `OK` is pressed, so a dialog that is
   cancelled changes nothing (Tools > `Insert text` would then be changed the same way).
2. **After Escape following `t` nothing is selected** (issue 1977, Open 2, asked whether the
   devices should stay selected; with `t` placing the text alone they cannot).
