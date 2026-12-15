# 2050 — With several tabs open, the window's close button asks as Ctrl-w does

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=3`

Item J of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`close-button-with-several-tabs-asks-in-a-box-that-cannot-save` of the batch's decision page,
answered by the user on 2026-12-08 with `asctrlw` (found at the rehearsal of the ninth round's
look cards; issue 1997, Open 2). The receipt is
`doc/claude/left_1915_batch/receipts/R10-J-fix.md`; probes, logs and the runs in the user's form
are in `/home/analog/gbs15/R10/J/`.

## What a user did and saw

Two or more tabs open, an unsaved edit in the tab in front, the close button of the window: a
box with an empty title, `tb_bandgap.sch: UNSAVED data: want to exit?`, with `OK` and `Cancel`.
`OK` closed that tab only and dropped its edit with its autosave file; nothing could be saved
from the box, and its words spoke of an exit that did not happen. Ctrl-w on the same tab asked
with `Ask Save` (`Yes`, `Cancel`, `No`), and so did the close button of the last window since
issue 1997.

Why: the close button's script (`main_window_close`) ran `xschem exit closewindow` when the
close would not end xschem, and that asks with the engine's own box.

## What it does now

When the close button of the main window closes a tab (another tab or another schematic window
stays, so xschem does not end), it takes Ctrl-w's road, the one function
`close_schematic_window`:

`Schematic "tb_bandgap.sch" has unsaved changes.`

`Save changes before closing?`

in the box `Ask Save`, with `Yes`, `Cancel` and `No`, once for each sheet of that tab with
unsaved edits (the one on screen first, then the sheets above it).

- `Yes` saves the sheet and then the tab closes.
- `No` drops the edits with their autosave file and the tab closes.
- `Cancel` leaves the tab, its edit and its autosave file as they were.
- A `Yes` whose save does not happen (the file cannot be written): the save's own sentence is
  said and the tab stays, with its edit.
- A tab with no unsaved edit on any of its sheets closes with no question and directly, as
  before: it is not walked up to its top sheet first.

The box's first button is `Yes`, so Return SAVES at this door now, as at Ctrl-w; the keys `y`
and `n` answer too, and Escape is `Cancel`. In the old box Return was `OK` and dropped the
edit. A tab one level down with the block and the bench above both edited gets one box per
sheet, where the old box named both in one; a `Yes` for the sheet on screen is carried out at
once, also when the next question is answered `Cancel`, as at Ctrl-w.

Whatever Ctrl-w asks in a tab, the button asks: it is the same function, not a copy.

Measured at the user's start line (`tb_bandgap`, a second tab made with the ` + ` of the tab
row, one device deleted in the first tab), at 1366x768 and at 1920x1080: the box `Ask Save`
is 406x130, whole on the screen with its three buttons, and holds the keyboard; `Cancel` left
both tabs, the edit and the autosave file.

What the three doors onto a tab's close ask now:

| door | question |
|---|---|
| the window's close button, another tab open | `Ask Save` (`Yes`, `Cancel`, `No`), as Ctrl-w |
| a tab's own `Close tab` (the tab's menu) | `<cell>: UNSAVED data: want to exit?` (`OK`, `Cancel`), as before |
| File > `Close schematic` | `<cell>: UNSAVED data: want to exit?` (`OK`, `Cancel`), as before |

Procs: `main_window_close` (src/xschem.tcl). Suite:
`tests/headless/test_close_button_tab_asks_2050.tcl` (display arm). Rows of older suites that
held the old box at this button were brought to the new question:
`test_close_button_quits_1997` (C1, C2), `test_close_other_window_1720` (C1, C2, C3, F6) and
`test_ase_campaign_stop_and_front_1946` (B5 to B8, a stand-in for `Ask Save` beside the one for
the old box).

The join of this round with issue 2077: in a block's tab that a door opened beside its bench,
with the block edited there and the bench still edited in the first tab, the button asks
about the block alone, as Ctrl-w does (the one function `close_schematic_window`); the bench
is the first tab's to ask about. Rows G5n and G5y of
`tests/headless/test_block_tab_closes_without_a_word_2077.tcl`.

## Limits

- With the tabbed interface on and ONE tab plus a separate schematic window, the main window's
  close button does not end xschem either (the other window's sheet moves into the main
  window): it asks with `Ask Save` too, the same road.
- With the tabbed interface OFF and a second schematic window open, the main window's close
  button asks with the box that cannot save, as before (issue 1997, Limits).
- A separate window's own close button asks with the box that cannot save, as before.
- While a netlist, a print or a list of the hierarchy is under way in a window (issue 1924),
  the button does what it did: the window inside that walk refuses the close with its one
  line before anything is asked, and another tab is asked about with the box that cannot
  save.
- A tab WITH unsaved edits is walked up to its top sheet when its questions are answered, as
  at Ctrl-w; a sheet above that cannot be read then raises its own alert (`Unable to open
  file: ...`) before the tab closes.
- A second press of the button while this `Ask Save` is up comes back at once with nothing
  changed, one box on the screen (measured); the guard of issue 2051 is Quit's.
- The box `A campaign is running` is asked first at this button, as before. A run of the
  Simulate button in the tab that closes is not asked about at this button (the key Ctrl-w
  asks about it since issue 2308): the tab closes and the run goes on.
- Something in hand (a symbol being placed) at a `Yes`: the save writes it as put down, as
  the `Yes` of every door that saves does (issue 1997, Limits; item A of this round, issue
  2028, is about that).

## Open (the user's to decide)

1. A tab's own `Close tab` and File > `Close schematic` still ask with the box that cannot
   save; the ninth round's answer left them so, and this card named the window's button only.
2. The tabbed interface off with a second window, and a separate window's own close button
   (Limits).
3. The question's words at the button are the close's (`Save changes before closing?`), as
   at Ctrl-w.
