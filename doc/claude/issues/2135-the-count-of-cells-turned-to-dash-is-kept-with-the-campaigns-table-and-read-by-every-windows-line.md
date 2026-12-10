# 2135 — The count of points that read `-` is kept with the campaign's table, and the line above the table reads it in every session window

**STAMP:** `v1 claim=fixed tree=8166c5e15 stamped=2026-12-10 fix=taken open=2`

Item M of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`the-sentence-about-dash-cells-is-not-on-the-line-above-the-campaigns-table` -> `writer`: "The
press keeps its count with the table, and every window's line reads it ... The count stands behind
the table's own line, never in front of a reason."; the join of the campaign items, Open JK-1;
issues 2056 and 2088). The receipt is `doc/claude/left_1915_batch/receipts/R11-M-fix.md`; probes
and logs are in `/home/analog/gbs15/R11/M/`.

## What a user did and saw

A campaign of two points ran with the measurement `vavg`. The user gave `vavg` another meaning
(another definition under the name, or the name to a new measurement), selected row 1 of Campaign
Results and pressed `Re-run Point`. Row 2 read `-` under `vavg` (issue 2056), and one sentence in
the Command window said so. The line above the table read
`The run written <date and time>: 2 of 2 points ran, 0 failed.` and nothing else, in the
pressing window and in a second ASE-L session window on the same run directory, whose table is
painted anew at the press (issue 2088): its cells changed with nothing said near them.

## Why

The sentence was made at the press (`ase::campaign_rerun`) and given to the Command window only.
A window cannot make it for itself: it would judge the cells against its own session's
measurements, which need not be those of the session that pressed (measured at the join of the
tenth round: the second session's `vavg` was still an average; the table was written under a
maximum).

## What it does now

- The press counts the points that read `-` under a measurement whose definition is no longer
  the one the point ran with (`ase::campaign_changed_count`, the count the Command window's
  sentence always used) and writes it into the table's file, `index.tsv`, as one more comment
  line (`ase::campaign_index_text`):
  `# points that read - under a measurement whose meaning changed since they ran: 1`.
  A comment line, as the stopped points are kept: a reader of the rows sees the file it always
  saw, and a file with no such cell holds no such line (its text is the text of before, byte for
  byte).
- It is written at both writes of a press: the one that turns the cells when the point is
  started again (`ase::campaign_rerun_dash`) and the one at the point's end
  (`ase::campaign_rerun`).
- The line above the table reads the count from the file (`ase::campaign_index_changed`,
  `ase::ui::campres_run_line`), in every session window on that run directory, behind the table's
  own line (and behind what that line says the netlist lacks):
  `The run written <date and time>: 2 of 2 points ran, 0 failed. 1 point reads -: press Re-run Point on that row, or Run Campaign (a measurement's meaning changed since it ran).`
  (for more points: `2 points read -: press Re-run Point on those rows, or Run Campaign (a measurement's meaning changed since they ran).`)
  THE CURE STANDS BEFORE THE REASON (`ase::ui::lbl_campres_changed`), so that where the line is
  cut at the window's edge what goes out of sight is the reason, not what to press.
- **The line is no taller for the count** (`ase::ui::campres_line_put`,
  `ase::ui::label_put_over`): the count's words take the room that the table's own line leaves
  in the height it has; what does not fit is cut, and the line's tip then holds the whole line
  (`ase::ui::tip_attach`). The window, the table and the button row stand where they stood when
  the count comes, while a reason holds the line and when the count goes; the window's smallest
  size is what it was (row `M2135-D7`, at 1920x1080 and at 1366x768).
- A reason is never behind it or in front of it: a refusal of `Re-run Point` takes the whole
  line, as before (`ase::ui::campres_say`), and the table's own line with the count comes back
  when the reason goes. While a campaign or a point runs the line is the run's, as before.
- The count goes when the points have run again: every write of the table says it anew or leaves
  it out. Followed by hand in the suite: `Re-run Point` on the row that read `-` (the line reads
  the table's own line alone, in both windows), and `Run Campaign` (a new table, no count).
- A press that is refused leaves the file as it was, the count included.
- The Command window's sentence is as it was, once per press.

Suite: `tests/headless/test_ase_campres_dash_count_2135.tcl` (rows `M2135-C` read the file on
disk, both arms; rows `M2135-D` press in two session windows).

## Limits

- A table written before this issue has no count: its line reads as it did. So does a table
  written by a build without this issue (the next press there writes the table without the
  line).
- The count is the file's: it says what the cells of the table read. A definition put back as
  it was does not bring the figures back by itself (the cells still read `-` until a press
  writes the table), and the count stays with them.
- In a session window whose measurements are not the writer's, `Re-run Point` on the row runs
  under THAT session's measurements and can turn the other rows (issue 2056, row M10 there); the
  line then reads that press's count.
- A count line edited by hand is read as it is written when it holds one whole number above
  zero, and not at all otherwise.
- The line above the table had ONE line before this issue, and has one now. With the count's
  words whole it would take two lines at the width of the user's form's window and three over a
  table of five columns (the first cut of this issue let it grow: the window was 34 pixels
  taller at 1920x1080 and the table gave way at 1366x768). Now the count is cut where the line
  ends, and the whole line is in its tip, which needs the pointer over the line: the tip is not
  drivable from a script (the tip family's declared limit), so the rows read the text the tip
  would show.
- Any other text of the line (a reason, a run under way, what the netlist lacks) takes the
  lines it needs, as before this issue.
- On a narrower window the cut falls earlier: over three measurements (the window 1038 pixels
  wide) inside the cure's last words, over the suites' table of five columns (655 pixels) in
  front of the cure. The tip holds the whole line. (Without `on that row` the cure would end
  at 999 pixels instead of 1101.)
- Only one session window was driven in the user's form; two session windows on one run
  directory are the suite's rows `M2135-D1`, `D4`, `D5`.

## Open

1. The words on the line. Built: the cure first, the reason behind it in parentheses (`1 point
   reads -: press Re-run Point on that row, or Run Campaign (a measurement's meaning changed
   since it ran).`); `meaning` where the Command window's sentence says `definition` (a cell
   under a measurement made of a changed one is counted too). Measured in
   the user's form (the window of Campaign Results 1169 pixels wide over four measurements,
   the line's room 1149 pixels), at 1366x768 and at 1920x1080 alike: the line shows up to
   `... 0 failed. 1 point reads -: press Re-run Point on that row, or Run Campaign (a`; the
   cure is whole in sight (it ends at 1101 pixels) and the cut takes the reason.
   The other ways: the reason first (the first words of this issue: `1 point reads - under a
   measurement whose meaning changed since it ran: press Re-run Point on that row, or Run
   Campaign.`; at the same width the cut then took the cure out of sight); the Command
   window's sentence, whole; a line of its own for the count, always there (the window one
   line taller always).
2. In the window that did NOT press, `Re-run Point` runs under that window's own measurements
   (see Limits). Should its line say whose press the count is (`... in another session window`)?
   Not built: the file does not hold who pressed; recommended to leave.
