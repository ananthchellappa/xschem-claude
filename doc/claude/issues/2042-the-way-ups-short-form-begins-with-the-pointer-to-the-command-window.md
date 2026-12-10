# 2042 — The way up's short form on the status line begins with the pointer to the Command window

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=1`

Item E of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`status-line-cuts-the-end-of-the-way-ups-short-form-in-a-narrow-window`, answered by the user
on 2026-12-08 with `front` ("Shorten the short form, or put the pointer to the Command window
first, so that a cut takes the words that are needed less"). Receipt:
`doc/claude/left_1915_batch/receipts/R10-E-fix.md`. First written down in issue 1999 (Limits).

## What a designer did and saw

A way back up that does not take the autosave file of the sheet above (issue 1999: another
xschem wrote it, it is gone, it cannot be read) says one sentence: whole in the Command
window, a short form on the status line. The short form ended with the pointer:

`'tb.sch' shows this window's own edits; its autosave file is not this window's (see the Command window).`

The status line cuts what does not fit at its right end. Where its label is 677 px wide this
short form needed 729 px, and what was cut was `(see the Command window)`: the one part that
says where the whole sentence is.

## What it does now

The pointer stands first, then what is shown, then the reason:

- `See the Command window: 'tb.sch' shows this window's own edits; its autosave file is not this window's.`
- `See the Command window: 'tb.sch' shows this window's own edits; its autosave file is gone.`
- `See the Command window: 'tb.sch' shows this window's own edits; its autosave file cannot be read.`
- `See the Command window: 'tb.sch' is shown as saved; this window's unsaved edits of it are not on the sheet.`
- `See the Command window: 'tb.sch' is shown as saved; this window's unsaved edits of it are gone.`

and, for another tab of the same xschem (issue 2040), `this tab's own edits` and `its autosave
file is another tab's`; and that issue's one sentence for one line of edits in two tabs has
the short form `See the Command window: 'tb.sch' comes back with another tab's edits.` A cut now takes the end of the reason. The whole sentence in the
Command window is as it was. Rows P5 and P6 of the suite measure, in the label's own font,
that the pointer and the words up to `own edits;` end inside the 677 px at which the pointer
used to be cut, for the fixture's bench and for one named `a_bench_with_a_long_name.sch`.

Since issue 2102 the five short forms above say `this tab's` (and `is not this tab's`)
wherever the schematic window shows tabs; a window without tabs keeps the word `window`.

## Limits

- The short forms are as long as they were: in a narrow window the end is still cut, and it
  is the reason that goes. With a very long cell name and a very narrow window the words
  `shows this window's own edits` can be cut too; the pointer cannot.
- Only the short forms of the way UP are changed. The other short forms of the product keep
  `(see the Command window)` at their end (the way down's refusals carry their way out first
  and no pointer; the netlist's and the texts' short forms are shorter).
- At the user's saved window size the status line is below the screen's edge (the card
  `status-line-below-the-screen-edge-at-the-saved-window-size`, left by the user).

## Open (the user's to decide)

1. The card offered two ways: shorten the short form, or put the pointer first. Built: the
   pointer first (the same words in another order; it holds for every cell name). The
   alternative: shorter words with the pointer left at the end, which fit a 677 px label for
   a short cell name and are cut again for a long one.

## Suite

`tests/headless/test_way_up_short_form_2042.tcl` (both arms; the pixels of the label's font
are read on a display).
