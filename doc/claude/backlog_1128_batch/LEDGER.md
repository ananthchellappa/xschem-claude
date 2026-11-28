# Backlog batch 2026-11-28 — LEDGER

| stage | item | crew receipt | verifier | close | gate | commit |
|---|---|---|---|---|---|---|
| A | issue 1719: a position nothing bounds | `A-fix.md`: the three verbs refuse a position outside -1, 0..count (`scheduler_insert_pos()`), the store functions append (`store_insert_pos()`); family: `select line/rect/arc/poly` layer order, `logic_set` level, one suite's fixture; suite 194 checks on each arm | `A-verify.md`: 2 should (the store functions' upper edge held by no row; `raw value` and `raw values` read a dataset the file does not hold), 3 notes; 30 breaks, 29 red | `A2-fix.md`: both closed, suite 285 checks on each arm | green | `b64e5a370` |
| B | issue 1720: closing a window that is not the current one | `B-fix.md`: `destroy_window()` switches to the window it closes before it asks; tabbed interface on closed the current context; settings of a window that stays; suite 34 checks, display arm | `B-verify.md`: 1 blocker (a second press of the close button while the prompt is up wrote into a freed context), 3 should, 3 notes; 17 breaks, 13 red | `B2-fix.md`: the four closed (two halves left as the user's), suite 52 checks. Driver: the waiting close stops when another door closed the window, row `N3`, 54 checks | green | `6eb9a0aa5` |
| C | issues 1725 and 1706: a failed undo directory, names that collide | `C-fix.md`: a failed directory moves the window to memory undo (the plan said disabled; issue 1706 asks for memory), NULL doors closed, names seeded with the process id; suite 23 and 24 checks | `C-verify.md`: 4 should (a hierarchical print still crashed, a window opened from the failed one, layered tests no row holds alone, the netlist rows did not show why memory), 5 notes; 23 breaks | `C2-fix.md`: the four closed, suite 28 (one skip) and 29 checks | green | `758c0ecd9` |

## Driver (stage D)

**Merge.** The three clones' uncommitted work was applied to `/home/analog/bkg` with `git apply
--3way`. The only conflicts were the three registrations at one place in
`tests/run_regression.tcl`; every entry and note was kept. No two crews changed the same
function.

**Driver's own changes.**

- `destroy_window()`: when its prompt comes back and another door has closed the window, it
  stops (crew B's close pass had left this unmeasured). Row `N3` of
  `test_close_other_window_1720`: red before the guard for the answer OK; the Cancel leg holds
  the behaviour only.
- Tried and taken out: `xctx->pop_undo(0, 0)` for the aborted kissing move in `src/move.c`,
  the cure crew C proposed. Green on a display, `FATAL: signal 11` without one. Filed as item
  4 of issue 1785.
- Issues 1782 to 1785 for what the receipts handed over, `NUMBERING.md`, and the crews'
  lessons in `TEST_LESSONS.md`.

**Before the gate**, on the merged tree: the three new suites and 21 neighbours on both arms.
Without a display all green (`test_multi_window` reports nothing there, as on the base). On the
display arm `test_hier_pdf_links_1333` (rows `S64`, `S64b`), `test_wave_viewer` (four `IX-zoom`
rows and `KM18`) and `test_cmdmode_descend_0201` (`DS8i`) were red once in the 24-suite run and
green in three runs after it, each alone and after each new suite in turn; another session's
jobs were loading the machine during the red run. Not reproduced, nothing changed for it.

**Gate**, `/home/analog/bkg`, `T1_DISPLAY=private`, no other run live in the tree:

```
T1-RUN-END pid=3634703 cases=265 blocks=264 counted_failures=0 skips=118 elapsed=1469s end=2026-11-28 03:07:24
```

`planned_cases` went from 260 to 265 (two entries in `hcases`, three in `dcases`). `skips` went
from 117 to 118: row `E6` of `test_undo_dir_fail_1725` without a display. The issue files'
last sections (the user's decisions, with the page's address) and this ledger were written
after the run; `tclsh tests/headless/issue_stamp.tcl` answered `ok (0 problems)` after them.

**The verifiers' probes, re-run on the gated binary after the merge.** Crew A: the issue's
twelve calls, each plain and under valgrind, all refused with nothing stored and no report;
the seventeen `raw` calls without a report. Crew B: the real-input close (OK and Cancel, with
and without a second delete request), the four nested closes (one prompt each) and the menu
probe, all leaving with status 0. Crew C: 43 runs, every one status 0, no `FATAL`, no
`(null)`, no emergency directory. The probes are kept outside the tree, in
`/home/analog/bks/<crew>/`.

**Not done.** No run on `:0` or the user's screen. The private tree has no patch for these
commits yet.

**For the user.** Sixteen cards (five decisions, eight choices to confirm, three looks) are on
https://claude.ai/artifact/Mc4pfEu5VKddoDQdfVphRd and in the owed ledger under 1719, 1720 and
1725.

**Time.** Nine agents, 93 minutes from launch to the last receipt (the estimate was 90).
Every fix and close agent overran its box. The driver's part took about an hour against an
estimate of 45 minutes; 24 of them were the full regression.
