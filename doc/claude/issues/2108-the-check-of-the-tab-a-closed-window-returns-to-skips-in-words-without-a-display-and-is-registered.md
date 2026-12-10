# 2108 — The tree's check of the tab a closed window returns to skips in words without a display, and is registered

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=0`

Item C of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`one-of-the-trees-checks-of-the-close-of-a-window-gives-no-result-without-a-display` of the
batch's decision page, answered by the user on 2026-12-09 with `repair` ("Make it skip in
words without a display, and register it. It then guards the close of a window at every
regression."). First written down as defect card O3 of
`doc/claude/left_1915_batch/receipts/R10-J-fix.md`. About the tree's tests, not about what
the editor does: no product code changed. Receipt:
`doc/claude/left_1915_batch/receipts/R11-C-fix.md`.

## What was seen

`tests/headless/test_close_window_restores_prev_tab.tcl` (issue 0025: closing a window of
its own while a tab was the context before it returns to that tab, not to the main window's
first tab) was in no list of `tests/run_regression.tcl`, so no regression ran it. Run by
hand without a display (`tests/headless/run_suites.sh --nogui
test_close_window_restores_prev_tab`) it printed `FAIL: CW2 closing the window returns to
the previously-active tab, not main (cur=.x2.drw want .x1.drw)` and then raised at its next
line, which asks Tk for a window: no result line, `NORESULT`. On a display it passed, four
checks. It had no banner the regression accepts (`OVERALL: ok (...)`) and no watchdog.

## What it does now

- Without a display it prints `skip: CW0 CW1 CW2 CW2b a separate window beside a tab is made
  only with a display`, then `OVERALL: ok (0 checks)` and `RESULT: ALL PASS (0 checks)`: a
  named skip, never a silent pass and never a red about nothing.
- On a display its four rows are what they were, followed by `OVERALL: ok (4 checks)` and
  `RESULT:` last. A row that raises is a counted `FAIL`, not a missing result.
- It sources `tests/headless/scratch.tcl` (the suite watchdog).
- It is registered in `dcases`, the list of the display arm, before
  `headless/test_no_untitled_litter`. Every row needs a display, so it is not in `hcases`.

## Limits

- The check's four rows are not changed: it still closes the window with `xschem
  new_schematic destroy`, not with the window's own close button.

## Open (the user's to decide)

Nothing.
