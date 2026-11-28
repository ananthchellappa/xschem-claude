# 1784 — suites that gate nothing, two that hang on a display, and suites that leave backup files in the tree root

**STAMP:** `v1 claim=open tree=21480dcfc stamped=2026-11-28 fix=untried open=3 by=backlog1128-driver`

Seen on 2026-11-28 by the three crews of the backlog batch while they ran the neighbours of
their own suites. Every one of these is the same on the base `21480dcfc`; none was caused by
the batch. Receipts: `doc/claude/backlog_1128_batch/receipts/A-fix.md`, `A-verify.md`,
`A2-fix.md`, `B-verify.md`, `C2-fix.md`.

## 1. Two suites registered for the arm without a display do not end on a display

```
env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh test_shape_draw_gate test_placement_preview_doors
```

Both are `TIMEOUT` after 200 s. With a 70 s bound each stops at the same line every time:
`test_shape_draw_gate` after `B rect + add_graph: ESC leaves fixture whole`,
`test_placement_preview_doors` after `B5 undo: the real edit survived`. Both are in `hcases`
only, so the regression never runs that arm and nothing shows it. Either the suites skip
themselves on a display, or the hang is a defect of the product that only a display shows; not
looked into.

## 2. Suites that answer `NORESULT` under `run_suites.sh`, so they would gate nothing if registered

- `test_readonly_guard`: prints its own word `READONLY_GUARD_TEST_PASS` and no `OVERALL:` line.
- `test_ciw_autocomplete`: stops at `FATAL: CIW entry .ciw.c.e does not exist`, on a private
  display too.
- `test_cadence_descend_newwin_ro`: its banner is `all checks passed`.
- `test_multi_window` without a display: exit 0, nothing reported (it passes 15 checks on a
  display).

None is registered in `tests/run_regression.tcl`.

## 3. Suites that leave `untitled~.sch` files in the root of the tree

A display-arm run of `test_calc_cross` or `test_divis_zero_1628` (one of the two, by the
content: a single graph rectangle) wrote a git-ignored `untitled~.sch` into the clone's root.
The first runs of `test_undo_dir_fail_1725` did the same (`untitled~.sch`, `untitled-1~.sch`,
`untitled-2~.sch`, one wire each) until its child switched `autosave_backup` off. The files are
the automatic backup of an untitled sheet, written to the current directory, which for a suite
is the tree.

Cure, not tried: `scratch.tcl` switches `autosave_backup` off for every suite that does not
ask for it, or the backup of an untitled sheet goes to the scratch directory.

## The user's ruling of 2026-11-28

On the rulings page (https://claude.ai/artifact/Mc4pfEu5VKddoDQdfVphRd), card "Defects the crews found beside the three":
"Repair (a) and (b)", which are items 1 and 5 of issue 1783. Everything in this file is left
filed.
