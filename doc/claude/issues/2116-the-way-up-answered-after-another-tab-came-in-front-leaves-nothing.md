# 2116 — The way up's box answered after another tab came in front saves nothing and leaves no level

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-09 fix=taken open=2`

Item E of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the
batch's decision page, answered by the user on 2026-12-09
(`way-up-from-an-edited-block-with-a-tab-made-by-a-script-ends-xschem-at-yes`, option
`guard`; met at the reading of issue 2078). The receipt is
`doc/claude/left_1915_batch/receipts/R11-E-fix.md`; the probes and logs are in
`/home/analog/gbs15/R11/E/`. Suite:
`tests/headless/test_way_up_answered_after_another_tab_2116.tcl` (registered on the display
arm: a tab needs a window). This file describes the last state.

## What a script did and what happened

No hand gets there: the box `Ask Save` holds the pointer and the keyboard. Measured on the
code before the cure (`/home/analog/g11o`), with a script: one level down in a block with an
unsaved edit, the way up; while its box `Save changes to this cell before returning to the
upper level?` is up, the script presses the ` + ` of the tab row, then `Yes`. xschem ended
with `free(): invalid pointer` (exit 134): the answer was carried out in the NEW tab, which
stands at its top sheet. `No` ended it the same way. `Cancel` changed nothing. The same
through `xschem go_back`, through the key Ctrl-e, and with the real box pressed by a
timer's script.

## What it does now

The way up notes the window its box is asked in. When another tab or window is in front by
the time the box is answered:

- **`Yes`** saves nothing; **`No`** drops nothing; no level is left, in either tab. The
  block's tab is as it was: one level down, its edit unsaved, its autosave file in place;
- one sentence in the Command window, and its short form in the status line of the tab in
  front:

```
Go up: nothing was saved or dropped and no level was left, because another tab came in front while the question was up. Go to the tab of the block and go up again.
Go to the tab of the block and go up again: nothing was saved or dropped (Go up)
```

- **`Cancel`** changes nothing and says nothing, as ever.

The cure the sentence names, followed in the state the guard leaves: the block's tab
brought in front, the way up again, `Yes`: the block is saved and the window is on the
sheet above.

A script that makes a tab and brings the block's tab in front again before the answer gets
the way up as ever.

## How

`go_back()` (`src/actions.c`) reads the number of its window before the box
(`xctx->window_number`, never given twice: issue 2078) and compares it after the box;
`go_back_other_tab_say()` says the sentence.

## Limits

- **Only the way up's own box.** The boxes of Quit and of a close are another item's of
  this round; the `save file?` box of an open or a clear in place was not driven by a
  script here.
- **A move that the way up gave up before the box** (issue 2113) stays given up, and its
  sentence is not said: the status line in front is another tab's.

## Open

1. **The wording** of the sentence and of its short form.
2. **The other boxes that a C function waits on** (`save file?` at an open or a clear in
   place, the embedded symbol's question) were not driven with a tab made by a script.
