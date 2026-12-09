# 2079 — At a tab switch the status label is painted from the record of the tab that comes in front

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=1`

Item U of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`status-line-is-not-painted-from-the-tabs-record-at-a-tab-switch`, option `repaint`; found
beside issue 2011). The receipt is `doc/claude/left_1915_batch/receipts/R10-U-fix.md`; the
probes and logs are in `/home/analog/gbs15/R10/U/`. This file describes the last state.

## What a user did and saw

The schematic window has ONE status label for all its tabs, and each tab keeps a record of
its own line (`xschem get statusmsg` there). After a switch to another tab the label was not
painted anew: it kept the line of the tab that was left (its sentence, its pointer readout)
until the pointer moved in the sheet. With `Save: refused, the sheet is read-only` said in
one tab, a click on another tab left that sentence standing under a sheet it was not about.

## What it does now

Where a tab comes in front, the label is painted from that tab's record
(`statusmsg_front_paint()`, `src/scheduler.c`):

- a click on the tab, the keys that switch tabs (Ctrl-Right, Ctrl-Left, Ctrl-Tab and their
  siblings), a typed `xschem new_schematic switch` (`switch_tab()`);
- a new tab (`create_new_tab()`): a tab that has said nothing yet shows an empty line;
- the close of the tab in front (`destroy_tab()`): the label shows the line of the tab that
  comes in front.

The record and its hold are not written by the paint. A line that was given to a tab while
it was not in view (issue 2011: the short form at the end of a run) is still held anew when
its tab comes in front (`statusmsg_owed_show()`, called right after the paint). A line with a
brace is painted as it is.

Rows: `tests/headless/test_status_label_follows_tab_2079.tcl` (L1 to L7, display arm; the
label is a widget, so without a display every row is a `skip:`).

The sentences the tenth round's other items say from inside a door are in the record of the
tab the door was used in, and are painted with it (band S of the same suite, the join of the
tenth round): `Move given up, as Escape does: ...` (issue 2028), `Opened the cell's own
schematic, ...` (issue 2038), `Search: no instance ...; the walk ends here ...` (issue 2039),
`See the Command window: '<cell>' shows ...` (issue 2042), `Undo: nothing to take back after
going down and up: ...` (issue 2048). Each is said in one tab by its real door; the other tab
is clicked, says a line of its own, and the first tab is clicked again: the sentence is there
again in its tab, the other tab never showed it, and the other tab's line is not lost.

## Limits

- Nothing is painted on the way OUT of a tab, and nothing where no tab comes in front: a
  look at another tab that does not show it (`xschem new_schematic switch <tab> {} 0`, the
  tab menu's visits) leaves the label on the line of the tab in view.
- The label shows the record as it stands: a pointer readout of minutes ago
  (`mouse = 440 -300 - selected: 0 path: .`) is shown again when its tab comes back, until the
  pointer moves in the sheet.
- A window of its own has its own label and was never wrong.
- The other writers of the label (every item that says a sentence in the status line) are
  not changed: only the painting at a switch is this issue's.

## Open (the user's to decide)

1. A tab that comes back shows its last line, which can be an old pointer readout. Built: the
   record as it stands (the card's words). The alternative: an empty line when the record is
   a pointer readout, until the pointer moves.
