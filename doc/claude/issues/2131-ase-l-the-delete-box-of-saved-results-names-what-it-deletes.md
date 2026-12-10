# 2131 — ASE-L: the Delete box of saved results names what it deletes

**STAMP:** `v1 claim=fixed tree=86f251d48 stamped=2026-12-10 fix=taken open=2`

Item K of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`delete-box-of-saved-results-names-no-result` of the batch's decision page, answered by the user
on 2026-12-09 with `name` ("The box names what it deletes; a result replaced under the box is
left to its name. `Delete r10a?`; for several results the count and the first names."). First
written down as Open 3 and 4 of issue 2069. Receipt:
`doc/claude/left_1915_batch/receipts/R11-K-fix.md`. Suite:
`tests/headless/test_ase_delete_box_names_result_2131.tcl`.

## What a designer did and saw

Results > `Delete…`, a row clicked, `Delete`: the box asked

> Delete 1 saved result?

and with three rows selected `Delete 3 saved results?`. It did not say which.

## What it does now

- One result is named: `Delete first?`.
- Several get the count and the names: `Delete 3 saved results: fourth, third, second?`, in
  the order of the list.
- More than three get the count, the first three names and how many more:
  `Delete 5 saved results: a, b, c and 2 more?`.
- **The box deletes what it names.** Its `OK` removes the results that were selected when
  `Delete` was pressed, which are the ones it names; the dialog under the box stays live, and
  a row clicked there meanwhile is not deleted (row K2131-D2, read on the disk).
- **Long names fit.** The sentence is folded into lines of at most 72 characters, so a box
  with three names of 64 characters (the longest Results > `Save…` takes) is 608 pixels wide
  and 150 high: whole inside a 1366x768 screen with its two buttons, also with the dialog
  dragged to the screen's corner (rows K2131-D3, K2131-D4). The sentence then stands in five
  lines: `Delete 5 saved results:`, the three names each on a line of its own (a comma after
  the first two), and `and 2 more?`. A name longer than 64 characters (a folder made by hand
  in the folder of the saved results) is shown cut to 63 characters and `…`.

In the user's form, off screen at 1366x768 under openbox (the user's start line, a result
saved as `r10a`): the box `Delete r10a?` (173 by 88) at `+941+130`, its middle on the middle
of the Delete dialog (`673x348+691+0`); `OK`: `r10a` gone from the disk, the dialog says
`Deleted 1 saved result.`

## The cause

`ase::ui::lbl_rdel_confirm` was given a count. It is now given the names that
`ase::ui::rdel_delete` hands to the box's `OK` (`ase::ui::rdel_go`), so the sentence and the
deletion read one list. `ase::ui::lbl_fold` folds a sentence into lines.

## Limits

- **A result replaced under the box is deleted by its name.** A result that is removed while
  the box is up is said as already gone (issue 2015); one that is REPLACED meanwhile by another
  result of the same name (a copy put there in a terminal while the box is up) is deleted by
  that name, as before. The card's other option (`check`: the saved time looked at again
  before the removal) was not chosen.
- Of more than three results the box names the first three and counts the rest; the whole
  list is the selection in the dialog under the box at the moment `Delete` was pressed.
- A result named like a word of the sentence reads oddly (`Delete all?` for a result called
  `all`); the name is not put in quotes (Open 1).
- A name longer than 64 characters is shown cut; the result deleted is the whole name's.

## Open (the user's to decide)

1. Whether the name should stand in quotes (`Delete 'r10a'?`), which reads better for a
   result called `all` or `it`; built as the card says it, without.
2. Whether more than three names should all be listed (a taller box, with a scrollbar past
   some count) instead of `and 2 more`.
