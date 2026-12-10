# 2134 — An axis called like a column of the campaign's table is told apart in the lists Column, X and Y

**STAMP:** `v1 claim=fixed tree=de78822f8 stamped=2026-12-10 fix=taken open=2`

Item M of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`axis-called-like-a-column-stands-twice-in-the-pick-lists-of-campaign-results` -> `apart`: "The two
are told apart in the lists, and each picks its own column"; issue 2055, Limits). The receipt is
`doc/claude/left_1915_batch/receipts/R11-M-fix.md`; probes and logs are in `/home/analog/gbs15/R11/M/`.

## What a user did and saw

A campaign over a design variable called `exit` (two points, the values 1 and 2). The table of
Campaign Results has two columns of that name: the axis, then the exit code of each point; the
rows are right. The lists beside `Column`, `X` and `Y` read `shard`, `exit`, `exit`, `raw`.
Whichever `exit` was picked, the Distribution read `n = 2 of 2  mean 1.5 ... min 1  max 2`: the
axis. The exit codes could not be picked for the Distribution or for the Scatter.

Measured beside it, on the code before this issue: the heading over the axis column was EMPTY
as drawn (the headings read `shard`, nothing, `exit`, `raw`; the card said `shard exit exit raw`),
and that column was never given its width (it stood at the table widget's own default, wider
than the others). By the code, the width a long axis value needs was given to the other `exit`
column.

Driven in the user's form off screen at 1366x768 (their start line on a scratch copy of the
bench `tb_bandgap`, a copy of their settings, the real simulator, a campaign of two points over
a design variable `exit` set to 1 and 2), on the code before the round: the lists read
`shard exit exit raw vbg top e`, the second and the third entry of `Column` both read
`n = 2 of 2 mean 1.5 sigma 0.707107 min 1 max 2 median 1.5`.

## Why

A pick was the column's NAME, and the column was looked up by its name
(`ase::stat_column`), which finds the first column so called. The table's widget
(`ttk::treeview`) takes a name for the LAST column so called, so its heading and its width were
set twice on the exit codes and never on the axis.

## What it does now

- The three lists hold the PICK NAMES of the columns (`ase::ui::campres_pick_names`). A table
  whose names all differ is unchanged: the lists read the header. Where a name stands twice, the
  table's own column (`shard`, the exit codes, `raw`) keeps its bare name, an axis so called reads
  `<name> (axis)` and a measurement `<name> (measurement)`. Over the axis `exit` the lists read
  `shard`, `exit (axis)`, `exit`, `raw`.
- Each picks its own column (`ase::ui::campres_pick_rows`, read by `ase::ui::campres_refresh`
  and `ase::ui::campres_scatter_draw`): `exit (axis)` picked, the Distribution reads
  `n = 2 of 2  mean 1.5 ... min 1  max 2`; `exit` picked, it reads the exit codes
  (`mean 0 ... min 0  max 0` for two points that ended well). The Scatter's X and Y the same.
- The same rule for every clash: an axis called `raw` or `shard`, a measurement called `exit`,
  `raw` or `shard`, an axis and a measurement of one name (both are marked).
- The window still opens on the bench's own data: with the axis `exit` and no measurement,
  `Column` opens on `exit (axis)` (the same column as before, now under its pick name); the exit
  codes are not taken for the bench's data because an axis is called like them
  (`ase::ui::campres_pref_cols`).
- The table's headings stay the names the index has, and every heading is drawn: the columns
  are addressed by their place (`ase::ui::campaign_results`, `ase::ui::campres_columns`,
  `ase::ui::campres_fit_columns`), so the heading over the axis reads `exit`, and the width a
  value needs goes to its own column.
- The index file and an exported file are not touched: their header is `shard exit exit raw`.
- In the user's form (as above, with this issue): the headings as drawn read
  `shard exit exit raw vbg top e`, the three lists `shard`, `exit (axis)`, `exit`, `raw`, `vbg`,
  `top`, `e`; `exit (axis)` picked reads `n = 2 of 2 mean 1.5 sigma 0.707107 min 1 max 2 median 1.5`,
  `exit` picked reads `n = 2 of 2 mean 0 sigma 0 min 0 max 0 median 0`. At 1366x768 and at
  1920x1080.

Suite: `tests/headless/test_ase_campres_picks_apart_2134.tcl` (rows `M2134-A` and `M2134-E` on
both arms, rows `M2134-D` in the window).

## Limits

- **Two axes called `exit` and `raw` side by side, in that order.** Where the table is the
  session's own campaign's (its header up to `exit raw` is the one that campaign writes:
  `ase::campaign_index_same_points`), the place of the table's own columns is asked with the
  campaign's number of axes (`ase::ui::campres_rows`, `ase::campaign_index_exit_col`,
  `ase::ui::campres_exit_col`): the lists read `shard`, `exit (axis)`, `raw (axis)`, `exit`,
  `raw`, the window opens on the bench's data and the line above the table counts the exit
  codes (rows `M2134-E1`, `E2`; before, `4 of 4 points ran, 4 failed.` over a campaign that
  ended well). A table with no campaign known for it (a file from elsewhere, a session whose
  campaign has other axes now) keeps the older guess, the first `exit` that `raw` follows: the
  lists then read the axis pair as `exit`, `raw` and the table's own columns as
  `exit (measurement)`, `raw (measurement)` (row `M2134-E3`); each entry still reads a column
  of its own.
- The place is remembered for the header of the rows last read for a window: two session
  windows whose tables have the SAME header, one over the axes `exit`, `raw` and one over
  measurements so called, are not told apart.
- Two axes of one name (if a bench has them), and a header that is not a campaign's, are told
  apart by their place: `<name> (axis) (column 2)`.
- A hand-made table whose real names spell the product's own suffixes (the axes `x`, `x` and
  `x (axis) (column 2)`) can still show two entries that read alike, and the second then reads
  the first's column. `Run Campaign` refuses two axes of one name, so no table the product
  writes has it.
- A pick made before a clash arose (the name `temp`, then a measurement called `temp` is added)
  names no column any more and takes the window's default, as a pick does when its column goes.

## Open

1. The words. The table's own column keeps its bare name and the axis or the measurement is
   marked (`exit (axis)`, `exit (measurement)`). The other way: mark the table's column
   (`exit (exit code)`) and leave the axis bare. Built: the first (the bench's column is the one a
   designer named, and the mark says what it is).
2. The headings of the table are left as the index has them: two headings `exit` side by side,
   the axis first. Should the heading of the axis read `exit (axis)` too? Not built: the card
   names the lists, and an exported file's header would then differ from the window's.
