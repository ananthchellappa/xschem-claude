# 2102 — The way up's short form says `tab` wherever the schematic window shows tabs

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item B of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`the-way-ups-short-form-says-this-windows-in-a-window-with-tabs` (the join of the tenth
round's tab-in-front and ASE-L items, Open JU3; issue 2042), answered `tab` by the user on
2026-12-09. The receipt is `doc/claude/left_1915_batch/receipts/R11-B-fix.md`.

## What a designer did and saw

A device deleted on a bench, the way down into a block; the bench's autosave file written
by another xschem meanwhile; the way up. The status line read

`See the Command window: 'tb.sch' shows this window's own edits; its autosave file is not this window's.`

in the first tab of the schematic window, and the same in a second tab (measured on the
code before the change, `/home/analog/gbs15/R11/B/logs/m1_o.log`): the window holds several
sheets, and the sentence is about one of them.

## What it does now

The short forms of the way up (`level_backup_return()`, `src/save.c`: the status line,
`::way_up_file_brief`) say `tab` wherever the schematic window shows its tab strip
(`window_shows_tabs()`):

- `See the Command window: 'tb.sch' shows this tab's own edits; its autosave file is not this tab's.`
- `See the Command window: 'tb.sch' shows this tab's own edits; its autosave file is gone.`
- `See the Command window: 'tb.sch' shows this tab's own edits; its autosave file cannot be read.`
- `See the Command window: 'tb.sch' is shown as saved; this tab's unsaved edits of it are not on the sheet.`
- `See the Command window: 'tb.sch' is shown as saved; this tab's unsaved edits of it are gone.`

in the first tab and in every other tab. `this window's` stays in a window of its own (the
Descend form's `New window`; a door with the tabbed interface off), in a main window whose
tab strip is switched off, and in a session with no display. Where another tab of this
xschem wrote or removed the file the short form said `tab` already (issue 2040) and is as
it was.

## Limits

- Only the short forms. The whole sentence in the Command window is as it was: for another
  xschem session's file it says `This window shows 'tb.sch' with its own unsaved edits` and
  `gives up this window's edits`. (Since issue 2198 the whole sentence says `tab` too,
  wherever the short form does: Open 1 below was answered `tab-words`.)
- The word follows the tab strip as it is when the way up is made.
- In a narrow window the short form is cut at its end in the status line; the whole
  sentence is in the Command window.

## Open (the user's to decide)

1. The whole sentence in the Command window (Limits, first point): say `tab` there too
   wherever the window shows tabs, or leave it (the card names the short form).
2. Other short lines of the editor that say `window` in a tab were not looked for.

## Suite

`tests/headless/test_way_up_short_form_says_tab_2102.tcl` (both arms; without a display
rows W1 to W3 hold `this window's`). W1 the first tab, W2 a second tab, W3 the file gone,
W4 a window of its own, W5 the strip taken down. The rows of
`tests/headless/test_level_file_of_another_session_1999.tcl` and
`tests/headless/test_way_up_short_form_2042.tcl` that pinned `this window's` read the word
by the arm now (`b2102`). The tip-of-the-day question is `way-up-short-form-says-tab`.
