# 2244 — A text, a symbol or a pin asked in the Command window and put down is in the session log once

**STAMP:** `v1 claim=fixed tree=285294a47 stamped=2026-12-15 fix=taken open=0`

Item RD of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(the card Open RB-8 of item RB's receipt and Open 3 of issue 2193 as it stood; an older
fault). Receipt: `doc/claude/left_1915_batch/receipts/R12-RD-fix.md`. Suite:
`tests/headless/test_log_ends_as_session_2241.tcl` (rows T; with `--logdir`).

## What a user did and saw

`xschem place_text` typed in the Command window, the text answered in its form, the text put
down with a click. The session has one text. The session log held

    xschem place_text
    xschem text 620 -280 0 0 hello {} 0.4 1

The first line takes a text in hand, the second is whole in itself: Tools > `Replay action
log...` on those lines ended with TWO texts, one of them still on the pointer. The same for
`xschem place_symbol <cell>` (two blocks for one) and `xschem add_sch_pin -place` (two pins).

## What it does now

The put-down of a text, a symbol or a pin whose start is a line of the log writes the line
that gives the thing in hand up, before its own line (`end_move_copy_logged()`,
`src/callback.c`; the rule is the one `u` and Escape have, `hand_start_in_log()`):

    xschem place_text
    xschem abort_operation 1
    xschem text 620 -280 0 0 hello {} 0.4 1

The log's lines given again end with one text and nothing on the pointer (rows T1 to T3).
The same from the menu: Tools > `Insert text` writes `xschem place_text` for its start, had
the same two texts in a replay, and is cured by the same line (measured, no row).

Nothing is added where the session's lines were right: a thing taken by its key (no line for
its start; row T5), and a paste asked in the Command window and put down (`xschem paste`,
then `xschem paste <dx> <dy>`: given again they end with one copy, as before; row T4).

## Limits

- **What the Command window shows**: `> xschem place_text`, then at the put-down `xschem
  abort_operation 1` and `xschem text ...`. The second line is shown where the user put a
  thing down and gave nothing up: it is what makes the log, given again, drop the thing the
  first line took in hand before the third line places it. It is written only for a start
  that is a line of the log (typed, or picked in a menu whose entry writes its command); a
  thing taken by its key shows the put-down's line alone.
- **The start of a placement lets the selection go with no line, and the replay's Delete
  takes the device that was selected before** (older; NOT built; measured with two processes
  by the second reader): V1 clicked, the key `t`, the text put down, the Delete key: the
  session deletes the text and keeps V1; the replay deletes V1 and keeps the text. The same
  after a typed text put down and then a keyed one. For a TYPED start the replay's `xschem
  abort_operation 1` lets V1 go, so there the Delete takes nothing. Not built because the
  starts do not share one place where the selection is dropped: a text drops it in
  `placed_alone()` (`src/callback.c`: the key `t`, the context menu's entry) or in the
  `place_text` arm of `src/scheduler.c` (the verb), a symbol in `place_symbol()`
  (`src/actions.c`), a pin or a label of a form in three arms of `src/scheduler.c`. A card of
  the receipt. **Cured by issue 2303** (2026-12-15), in two halves. The put-down: after V1
  clicked, `t`, the text put down and the Delete key, the replay deletes the text and keeps
  V1, as the session. A start that ends in no put-down (given up by Escape, `u`, the Delete
  key, another tool's key or a form's Close; or `t` with its form closed and nothing typed):
  the log's file gets one line, `xschem unselect_all 1 start`, before the next line of the
  log or when xschem ends, and the replay lets go what the session let go. It is written at
  the starts measured there (`placed_alone()`, `place_symbol()`, the two pin arms,
  `merge_file()`); the `place_text` arm and the net label form's arm are not followed (issue
  2303, Limits).
- **What was put down is selected in the session and not in the replay.** The line of a
  put-down (`xschem text ...`, `xschem instance ...`) leaves nothing selected; that is so
  for a thing taken by its key too, and older (measured: a text put down and the Delete key
  with nothing selected before: the session deletes the text, the replay keeps it; row T5
  pins it). Before this issue the replay had the SECOND text selected, on the pointer. Open 1.
  **Cured by issue 2303** (2026-12-15): the put-down's line ends with the word `selected`,
  and given again it lets the selection go and selects what it made; rows T1 to T3 now
  compare the selection too, and row T5 holds that the replay has the text selected. Two
  places where the line still selects nothing, both in an xschem that is not fresh: one
  where a tool waits for its next click when the log is given again, and the xschem that
  wrote a log holding `xschem create_instance` (issue 2303, Limits).
- **A put-down whose own line is a comment** (`# place symbol (instance not cleanly
  recordable)`, the pin's, the text's): the line `xschem abort_operation 1` is written before
  it all the same, so that replay ends with nothing in hand and nothing placed, where before
  it ended with the thing on the pointer. By reading only: no gesture was found that makes
  that comment. Not built: the real lines are written at three places of
  `end_move_copy_logged()`, one of them inside `log_placed_instance()`.
- `xschem add_symbol_pin -place` and `xschem add_wire_label -place` typed and put down go
  through the same test; they were not measured.
- The rows answer the form of the text at once; what the form of a typed `xschem place_text`
  does while a log is given again was not measured.
- A log written before this issue is run as it was (two for one).

## Open (the user's to decide)

Nothing is left open here: item 1 below was built as issue 2303 on 2026-12-15. What was put
down is selected in the replay too, by one more word on the put-down's own line and with no
added line (the user answered OK on the page's card on 14 December).

1. The line of a put-down does not select what it placed. Options: leave it (a key pressed
   right after a put-down acts on the placed thing in the session and on nothing in the
   replay); or every put-down writes, after its line, the line that selects what it placed
   and, when something else was selected, the line that lets that go (for a thing taken by
   its key too; that second line would be `xschem unselect_all`, the word of the user's
   question in issue 1620).
