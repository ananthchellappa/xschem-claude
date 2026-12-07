# W1-fix: a logarithmic axis takes and shows the values; with Shared X on an X typed for any strip moves the strips that share it (issue 1930)

Fourth round of the batch, one agent, copy `/home/analog/g4w` (clone at `2100f4ecc`), probes
and logs in `/home/analog/gbs15/R4/W/`. Started 14:55, written 15:55, last changed 16:22
(6 December 2026).
Nothing is committed. Verdict: **Part A done, Part B done.** One thing could not be built as
the brief words it and is said first.

## What could not be done as asked: an old line of the log (first cut; SETTLED in the close pass, R1, at the end of this receipt: a plain number read from a file is the power, so an old log replays as written)

The brief asks that a line written BEFORE this change (powers) replays to the same windows
as before, and that the logged spelling tells old from new. The lines the viewer writes now
are marked and replay exactly (below). But **an old line cannot be told from the same words
typed today**: `wviewer::axes_apply <token> 0 {x1 3 x2 6}` on a strip with Log X was written
by the third round's viewer for 1 kHz to 1 MHz, and the user's answer makes those words,
typed, 3 Hz to 6 Hz. The log is a file of plain Tcl lines given again with `source`; its
header (`# xschem action log`, the launch line, the directory; looked at in a log of this
machine) carries no version, and a command typed in the CIW that changed nothing is
written to the log as typed (read in `ciw_log_outcome`, not driven), so "an unmarked plain
number inside a log file" is not proof of an old line either. I did not
guess. What is built: a plain number on a logarithmic axis is a value, as the answer says,
and `wviewer::log_plain_powers 1` (0 puts the rule back) makes it the power again at the
typed commands, for giving an older log again (the dialog's fields stay values while it
is on). Row LX13 gives two old lines with it and
reads the windows the viewer before the change gave them (and the same row is green on the
unrepaired viewer, which is the comparison). It is the user's or the driver's to say
whether a replay should set that by itself (Open 2 of the issue); it needs a mark in the
log's header, which is written by the engine (`src/`, C: not this item's).

## Part A: a logarithmic axis

**What the user saw, and why.** Graph > `Axes...` on a strip with Log X read `0` and `6`
for 1 Hz to 1 MHz, refused `1k` with the third round's sentence, and took a plain `1000`
into an empty strip. The model of a strip, its rect and the engine hold the ends of a
logarithmic axis as powers of ten, and the four doors that take or show text
(`wviewer::axes_load` through `wviewer::axes_shown`, `wviewer::axes_ok` and
`wviewer::axes_apply` through `wviewer::axes_judge`, `wviewer::apply_range`,
`wviewer::zoom_to`) handed those numbers through. The tick labels and the readout under
the pointer showed values all along (looked at: `logs/u1_crop.png`, labels `10k 100k
1MEG`; the status line `x: 26.56k`), so the dialog now agrees with them.

**Built** (`src/wave_viewer.tcl`). What is stored is not changed; the doors convert.
- `wviewer::log_pow` (value to stored power; a whole power written as one),
  `wviewer::log_val` (power to the text a field shows: the shortest number that reads back
  as the same power to the last bit, spelled by `wviewer::num_tidy`), `wviewer::log_read`
  (one typed end: `{ok <power>}`, `{bad num}`, `{bad logneg}`; the marked form
  `10^<power>` is the stored number), `wviewer::log_say`, `wviewer::log_why` (the one
  sentence of the typed doors), `wviewer::log_plain_powers`.
- `wviewer::axes_shown` reads values on a logarithmic axis (over `wviewer::axes_raw`, the
  stored numbers). `wviewer::axes_load` notes the stored numbers beside the texts;
  `wviewer::axes_ok` hands a field nobody typed in on as `10^<stored power>`, so an end
  nobody typed is not converted there and back.
- `wviewer::axes_judge`: an end of an axis that is logarithmic ONCE THE CHANGE IS IN is a
  value; zero and negative: `logneg`; a Log tick that changes takes the ends the change
  does not name into the new unit (the cure of the reader's note T2 and of its sibling in
  the other direction); `same` and `far` are said as values.
- `wviewer::axes_write`: the line names an end of a logarithmic axis as `10^<power>`.
  `wviewer::zoom_note` does the same for a zoom's line (`wviewer::zoom_wins_mark`).
- `wviewer::apply_range` and `wviewer::zoom_to` (through `wviewer::zoom_wins_log`) read
  values on a logarithmic axis. The wheel's pan (`how` pan) hands over stored numbers as
  before.

**The form of what a field shows.** `1e3` after `1k`, `1e6` after `1meg`, `3` after `3`,
`20`, `0.5`: a value from a thousandth up to a thousand written out, any other as
`<mantissa>e<exponent>`. Inside a zoom the values of the two ends on screen with all their
figures: on the fixture `5.616200450361345e3` and `2.35441437116554e4`. **A value cannot
always be written so that it reads back as the same end**: ten to a power and the
logarithm of that are not inverse to the last bit (`t_search.tcl`: of 79 stored powers
with eight figures, five have no such text, the power 0.16695416 for one). So the dialog
does not rely on the text: a field nobody typed in is handed on as the stored number
(`10^<power>`). Row LX5b zooms to that power and reads X min back, text for text, after
ten rounds and an X max typed alone; with that hand-over taken out the row is red (see
the rows). Ten open-and-OK rounds inside a box: the rect texts identical, no
step, the four field texts the same every time; then X max typed alone: X min is the text
the rect held; ten more rounds on the stored range: rects, model and depth identical
(`m2.tcl`, `logs/m2_new.out` lines T1 to T4; rows LX4 and LX5).

**The Log tick with limits in one OK**: the limits are values in the unit of the axis after
that OK (rows LX6, LG4). The fields hold values on either scale, so the dialog needs no
conversion by the user. The tick alone keeps the stored range as the same window (LX7);
the reader's T2 is row LX8.

**What keeps working** (each a row; the probes are the before and after of the same
scenario, `fx.sh old|new`, the old one with the Tcl of `2100f4ecc` as the share directory,
`oldsrc/`):
- A saved state: row LX14 (a state holding the powers 2 to 5 restores to them; the dialog
  reads `100` and `1e5`). And a snapshot MADE BY THE VIEWER BEFORE THE CHANGE
  (`logs/m1_old.out.snap`), restored by the one after: the same rect and model
  (`logs/m3_new.out`, S1 to S3).
- The log: lines written after the change replay to the same rect texts, model and depth
  (LX12; four lines: a box, two OKs, a typed zoom). A line written before: see the top.
- The engine's gestures on a logarithmic axis (box, Ctrl+wheel, Shift+wheel, wheel,
  Ctrl+Shift+wheel, Fit, five `u`, two `U`): `m3.tcl`, the windows, models and depths of
  the old and the new run are the same line for line (`diff` of `logs/m3_old.out` and
  `logs/m3_new.out`: only the line of the new dialog read differs). Row LX15.
- Log Y only: row LX9. The typed doors: LX10, LX11.

## Part B: Shared X on, X typed for a strip that is not the first

**Measured before** (`s1.tcl`, `logs/s1_old.out`): X `0.2 .. 0.4` typed for strip 1 with
Shared X on: nothing moves, the range goes into strip 1's own model, depth 0 to 1, `u`
shows nothing. Shared X switched off afterwards: strip 1 comes up on `0.2 .. 0.4` with its
Y fitted over it (`1.2 .. 1.4`), strip 0 on the whole sweep. The dialog of strip 1 read
its own model, not the screen.

**Cause, by proc.** `wviewer::axes_write` wrote the X into the model of the strip named,
and `wviewer::shared_graphs` draws every strip of a subwindow with the X of its first.

**Built.** `wviewer::axes_load`, `wviewer::axes_ok` and `wviewer::axes_apply` read and
judge the strip as it is drawn (`wviewer::shared_graphs`). `wviewer::axes_write`: under
Shared X a changed X (and a Log X tick given with it) is written into EVERY strip of the
subwindow; none of them is handed its X from the screen; the Y of each is carried as shown
(`wviewer::view_x_step`); an end carried as shown (`wviewer::axes_one_end`) goes to the
first strip, from which `wviewer::sharedx_keep` hands it on. `wviewer::apply_range` writes
the same way (no step, as ever). `wviewer::zoom_to` gives an X window named for one strip
to the strips of its subwindow the command names no X for (`wviewer::zoom_wins_shared`).

**After** (`logs/s1_new.out`): S1 both strips on `0.2 .. 0.4`, one step, the dialog of
either reads it; S2 `u` every strip as before; S3 `U` again; S4 Shared X off: both still
on `0.2 .. 0.4`; S7 an end alone; S10 a field emptied (the axis fitted for both, the model
of both `blank, 0.6`); S12 nothing typed: no step; S13 X and Y in one OK: X both, Y that
strip; S16 to S19 inside a box; S21 to S23 the three commands; S26 Log X with Shared X;
S29 the tick in the dialog of strip 1.

**What a strip shows when Shared X is switched off afterwards**: the shared window it just
showed (decided as the brief suggests; row SX2). **Shared X switched on while strips show
different X windows**: not changed (the strips take what the first shows, each keeps its
own stored window; read in `wviewer::sharedx_keep`, and measured on the old viewer:
`logs/s1_old.out` S31, S32). **Two subwindows**: row SX11. **Two viewer windows**: no code
of that path changed; row AX20 is green.

## In the user's form

`start.sh test_ac u1.tcl` (the user's start line from the copy on a private Xvfb with
openbox, a throwaway HOME with a copy of `~/.xschem` and `~/.spiceinit`; Launch ASE-L, Load
State `ngspice_state1`, Netlist and Run; the bench's transient switched off IN MEMORY so
that the viewer shows the AC result, nothing saved; the dialog through the menu, the
fields typed with key events, OK clicked, `u` as a key). `logs/u1_1920.out`,
`logs/u1_1366.out`:
- two Bode strips, X `0 .. 12` (1 Hz to 1e12) with Log X. X min `1k`, X max `1meg`, OK:
  strip 0 on `3 .. 6`, depth 2 to 3; the picture shows the labels `10k`, `100k`, `1MEG`.
  The dialog opened again: `1e3`, `1e6`. `u`: as before OK. `3` and `300`: `0.47712 ..
  2.4771`.
- X min `0`: the sentence, the dialog 492x312 with the sentence wrapped (476x104), the OK
  button's lower edge at 1069 of 1080 and at 326 of 768: in view on both screens.
- Shared X switched on through the menu, X `10k .. 100k` typed for the last strip: both
  strips on `4 .. 5`, one step; `u`: as before.
- No autosave file beside the bench (`git status --short --ignored` shows none either).

## The undo walk

`m4.tcl`, `logs/m4_new.out`: fourteen gestures on logarithmic axes (two Log ticks, OK with
both ends, a box, OK with one end, OK with nothing typed, OK on the shared axis, OK with
Y, a typed zoom, a field emptied, a refused zero, a wheel step, Fit), once with Shared X
off and once with it on from the start. Off: 11 steps; `u` eleven times, each shows
something and gives exactly the state before that step; then nothing; `U` eleven times,
exact; then nothing. On: 10 steps (the second Log tick is no change there, the first went
to both strips), the same walk, exact.

## Rows, and how each was seen red

All in `tests/headless/test_wave_axes_dialog_1927.tcl` (the brief allows it; the harness
is that suite's). Red: the same suite run with the Tcl of `2100f4ecc` as the share
directory (`XSCHEM_SHAREDIR=/home/analog/gbs15/R4/W/oldsrc`: `wave_viewer.tcl`, `ase.tcl`,
`ase_window.tcl` and the quiz bank of that commit, everything else linked), both arms:
`logs/red1930_nogui.log` `RESULT: 20 FAILED (52 passed)`, `logs/red1930_disp.log`
`RESULT: 63 FAILED (134 passed)` (taken before the last leg of LX13 was added; that leg
has its red in the table of lines taken out, W21). Legs red there, of the legs each row has: LG1 2/2, LG2
3/3, LG3 1/1, LG4 2/2, LG5 2/2, LG6 3/5, LG7 2/2, LX1 3/3, LX2 1/1, LX3 2/2, LX4 1/1, LX5
2/3, LX5b 1/1, LX6 1/2, LX7 2/2, LX8 1/1, LX9 3/3, LX10 2/2, LX11 1/1, LX12 1/1, LX13
1/2, LX14 1/1, LX15 1/1, SX1 3/3, SX2 1/1, SX3 1/1, SX5 1/1, SX6 1/1, SX7 2/2, SX8 2/2,
SX9 1/1, SX10 1/1, SX11 1/1, SX12 1/1, SX13 2/3, SX14 1/1; and of the rows brought along
AJ1, AJ6 (2), AX29, AN4, AN5.
Green there, and why: LX0 (fixture); two legs of LG6 (a Y range under Shared X is the
strip's alone; with Shared X off the command writes that strip alone: both "as before");
one leg of LX5 (`u` and `U` after an OK); one leg of LX6 (Log unticked with plain values
typed: the same numbers before); the first leg of LX13 (old lines on the old viewer: that
is what the leg compares with); SX4 (nothing typed under Shared X was no step before
either); the last leg of SX13 (after the next run the dialog of the second strip read the
shared window before too). The LG rows are red on the old viewer mostly for lack of the
procs (a weak red, said as such); their teeth are below.

**One line of the change taken out at a time** (`mut.sh`, `mut.py`: the changed viewer
with that one line reverted, in a share directory of its own; the suite on the display
arm; `logs/mut.sum`, `logs/mut_W*.log`):

| taken out | rows that redden |
|---|---|
| W1 the hand-over of an untouched field as the stored number (`wviewer::axes_ok`) | LX5b |
| W2 the ends a Log tick does not name go into the new unit (`wviewer::axes_judge`) | AJ1, LG4, LX7 (2) |
| W3 the X written into every strip of the subwindow (`wviewer::axes_write`) | AX29, LG6 (2), SX1 (3), SX2, SX5 to SX11 |
| W5 an end carried as shown handed to the first strip | SX3 |
| W6 and W15 the X of a typed zoom given to the subwindow (`wviewer::zoom_wins_shared`, its call) | LG5, SX8 |
| W7 and W16 `wviewer::apply_range` under Shared X (the write; the other strips' X not kept from the screen) | SX8 (2); SX8 |
| W8 the marked form in a zoom's line | LX10, LX12, LX15 |
| W9 the marked form in the line of `wviewer::axes_write` | LG7, LX10, LX12 |
| W10 `wviewer::axes_load` reads the strip as drawn | SX14 |
| W11 and W17 `wviewer::axes_ok`, `wviewer::axes_apply` judge the strip as drawn | SX12; LG6, SX12 |
| W12 `wviewer::log_plain_powers` | LG2, LX13 |
| W21 the dialog's fields stay values while that switch is on (`wviewer::axes_ok`) | LX13 |
| W13 the Log X tick to every strip of the subwindow | LG6, SX10 |
| W14 the other strips' Y carried as shown | AD8, AX29, LG6, SX1 |
| W18 `wviewer::axes_write` works on the strip as drawn | SX13 |
| W19 and W20 `wviewer::apply_range`: the end not given is the subwindow's | SX13; SX13 |

Three of these were green at first and got their row from this pass: LX5b (W1), SX12 to
SX14 (W10, W11, W18 to W20), the second leg of SX8 (W16). One line had no row and no
effect and was taken out of the change instead (an extra `dict set drop $t x` in
`wviewer::axes_write`: the hand-over to the first strip and `wviewer::sharedx_keep` do
that already); the seven nearest suites were run again after it (`logs/fam_m.sum`).

Rows of issue 1927 brought along, each seen red on the changed viewer before it was moved
(`logs/a1927_*.log` of the first run after the change): AJ1's third leg, AJ6 (both), AX28
(four legs; replaced by LX1 to LX11), AX29's model leg. AN4 and AN5 moved with issue 1931.

## What ran (each suite alone, both arms, `run_suites.sh` with `AUDIT_DISPLAY=private`)

`fam.sh`, verdict lines in `logs/fam_a.sum` to `fam_m.sum` (without a display / with one),
all `PASS ... RESULT: ALL PASS` (the figures of the last run of each):

| suite | checks |
|---|---|
| test_wave_axes_dialog_1927 | 72 / 198 (one `skip:` line without a display: the display rows) |
| test_wave_fit_zoom_undo_1922 | 40 / 161 (one `skip:` each arm, as before) |
| test_wave_grid | 510 / 764 |
| test_wave_viewer | 59 / 535 |
| test_wave_axis_zoom | 200 / 371 |
| test_wave_undo_view_1781 | 8 / 50 |
| test_wave_subwindows | 302 / 610 |
| test_wave_ac_axes | 54 / 67 |
| test_wave_axis_menu | 29 / 69 |
| test_wave_clear_all | 3 / 76 |
| test_wave_crossdb_trace | 56 / 130 |
| test_wave_expr_reattach_1734 | 35 / 76 |
| test_wave_hilight | 139 / 196 |
| test_wave_modes | 212 / 489 |
| test_wave_overlay_latest_1780 | 167 / 801 |
| test_wave_sigbrowser | 154 / 373 |
| test_wave_sigbrowser_i1315 | 89 / 192 |
| test_wave_sigsearch | 146 / 250 |
| test_wave_split_strip | 80 / 223 |
| test_wave_tabs | 56 / 174 |
| test_wave_trace_menu | 71 / 407 |
| test_wave_wheel_axis_1910 | 18 / 137 |
| test_wave_zoom_steps_1917 | 19 / 125 |
| test_wave_snap | 64 / 106 |
| test_startup_quiz | 335 / 420 |
| test_issue_stamp | 102 / 102 |

That is every `tests/headless/test_wave_*.tcl` that names `logx`, `logy` or `sharex`
(`/usr/bin/grep -l`), and the suites the brief names. `test_wave_markers` was not run
(issue 1488). The full regression was not run (the driver's). No suite timed out.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## What changed that nobody asked for (measured against the Tcl before the change)

Each is in the issue's Open list where a designer would notice it.
1. **The Log tick alone converts the stored range** (10 to 500k stays that window). Before
   the numbers stayed in the old unit. The axis menu's Linear/Log still makes the axis
   automatic: the two doors differ now (Open 4).
2. **Under Shared X the typed X is written into every strip of the subwindow**, also when
   it is typed for the FIRST strip (row AX29's model leg moved). So after Shared X is
   switched off the strips keep the typed window where before the others went back to
   what they stored (Open 6).
3. **A Log X tick in the dialog under Shared X goes to every strip of the subwindow**
   (Open 5). Before it was that strip's alone.
4. **`wviewer::zoom_to` and `wviewer::apply_range` under Shared X** move the subwindow
   also when they name the first strip (before: that strip's rect or model alone).
5. **The marked form `10^<power>`** is taken in the dialog and the commands, and is what
   the log's lines hold for a logarithmic axis (a box zoom's line included).
6. **Equal limits on a logarithmic axis** are said as values (`(1e3)`), before as powers.
7. Inside a zoom the fields of a logarithmic axis hold up to seventeen figures (Open 1).

## Decisions that are the user's

The nine of the issue's Open list: what a field shows inside a zoom; an older log; the
marked form; the Log tick alone; the Log X tick under Shared X; what a strip stored before
sharing; `wviewer::apply_range` under Shared X; a stored zero when Log is ticked; the
words.

## New defects met beside the item (not cured)

- **A Monte Carlo distribution reads its numbers as Tcl does** (`ase::mc_draw`): a mean of
  `010` draws around 8, `08` is refused as no number (`pg.tcl`, `logs/pg_new.out`). Listed
  in the receipt of issue 1931 too; the campaign's code is another agent's this round.
- With Shared X switched on in the middle of a session (the toggle is no undo step, as
  before), `u` back past steps taken while it was off shows the strips with the first
  strip's X, not the windows they had then (seen once on the changed viewer, in a first
  run of `m4.tcl` whose output the second run replaced: strip 1 on `3 .. 6` where it had
  shown `0 .. 6`). The toggle's rule is older than this item; not compared on the old
  viewer.
- `wviewer::apply_range` followed by a step and `u`: the automatic Y of the strips is
  fitted over the X `apply_range` wrote (it takes no undo point and carries Y on screen
  only); `logs/s1_new.out` S22 to S24. Older (issue 1927's limit).

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1927-waveform-viewer-graph-axes-takes-engineering-suffixes-and-its-ok-is-an-undo-step-of-its-own.md
 M doc/claude/specs/waveform_viewer.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_axes_dialog_1927.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1930-waveform-viewer-a-logarithmic-axis-takes-and-shows-the-values-and-shared-x-typed-for-any-strip-moves-the-strips-that-share-it.md
?? doc/claude/issues/1931-a-number-typed-with-a-leading-zero-in-an-ase-l-form-is-read-as-decimal-and-a-number-that-is-not-finite-is-refused.md
?? doc/claude/left_1915_batch/receipts/W1-fix.md
?? doc/claude/left_1915_batch/receipts/W3-fix.md
?? tests/headless/test_ase_number_reader_decimal_1931.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when it was handed
over.) Of these, issue 1930 is `src/wave_viewer.tcl`, the 1927 suite, the spec, issue
1927's file and two questions of the quiz (`wv-axes-suffix` corrected: it said "a limit of
a linear axis" and named powers of ten; `wv-axes-log-values` and `wv-axes-shared-x` new;
the proof of `wv-axes-ok-undo` follows the code). No C file changed; nothing to build.
Issue 1927: its Open 8 and 9 and its two Limits about a logarithmic axis and Shared X are
marked settled by 1930, and its stamp says `open=7`.

## What is left

- An old line of the log (the top of this receipt).
- Not measured: the real screen; a second viewer window with Shared X on in one and off
  in the other (no code of that path changed).

## Probes (`/home/analog/gbs15/R4/W/`)

`fx.sh` and `fx.tcl` (the second reader's fixture, `old` or `new` Tcl), `oldsrc/` (the Tcl
of `2100f4ecc` as a share directory), `m1.tcl` to `m4.tcl` (a logarithmic axis: before and
after, the corners, the engine's gestures and an old snapshot, the undo walk), `s1.tcl`
(Shared X before and after), `start.sh`, `lib.tcl` and `u1.tcl` (the user's form on the AC
bench), `fam.sh` (one suite at a time on both arms), `e1.py` to `e3.py`, `t1.py`, `t2.py`,
`q1.py` (the edits as they were made), `mut.sh`, `mut.py` and `mutsrc/` (one line taken out
at a time), `t_pure.tcl` and `t_search.tcl` (the conversion in tclsh), `logs/`.

## Close pass (after the second reader, `/home/analog/gbs15/driver/verify_W.md`)

On top of the checkpoint `6549be3e8`, uncommitted. Started 17:00 (6 December 2026).
Changed for issue 1930: `src/wave_viewer.tcl`, `src/startup_quiz_bank.tcl`,
`tests/headless/test_wave_axes_dialog_1927.tcl`, the issue file, the spec, this receipt.

**R1 (finding 1), done.** The first cut read a plain number on a logarithmic axis as a
value at every typed command, so a session log of the build before replayed to other
windows in 9 of 10 steps, mostly without a word; my receipt's "a mark needs the engine"
was wrong, as the reader measured. Built, with no mark in old files:
`wviewer::log_plain_is` asks where the command is read from (`info script`): a plain
number given for a logarithmic axis by a command READ FROM A FILE is the power of ten, as
it always was; typed by hand, and in the dialog's fields (`wviewer::axes_ok` sets
`logdialog` around its judge), it is the value. A suffix and the marked form `10^<power>`
mean the same everywhere. `wviewer::log_plain_powers 0|1` now sets the meaning for the
file it is read from (typed by hand: for what is typed by hand), so a file whose plain
numbers are values says `wviewer::log_plain_powers 0` once. The first plain number read
as a power in a file is said in ONE line, once for that file
(`wviewer::log_plain_note`): the file's name, what the number was read as, the two
spellings that mean one thing everywhere, and the switch.

What "from a file" is at each door (measured: `is_a.tcl`, `is_b.tcl`, `logs/is.out`):

| door | `info script` | a plain `3` on a logarithmic axis |
|---|---|---|
| a file given with `--script` | the file | the power |
| `source <file>` typed in the Command window, or from a `--command` string, or from another file | that file | the power |
| a proc the file defined, called while the file is read | the file | the power |
| a timer or binding that fires while a file is still being read (the file called `update`) | the file | the power |
| a `--command` string | nothing | the value |
| a proc a file defined, CALLED BY HAND later | nothing | the value (in the issue's Limits) |
| a timer that fires once no file is being read | nothing | the value |
| a command typed in the Command window | nothing (the reader's `Wv/logs/is_*.tcl`) | the value |
| the fields of Graph > `Axes...`, wherever OK is pressed from | n/a | the value |

There is no reader of session logs in the product other than `source`
(`ciw_interactive_load` only rewrites `xschem load`). The suites drive from a sourced
file, so `test_wave_axes_dialog_1927` says `wviewer::log_plain_powers 0` once at its top
(its rows state what a user gets who types the command); the rows about the other
meaning set the switch back (LG2, LX13), source a file of their own (LX16) or clear the
name of the file being read (`info script {}`, LG2 and LX16). No other suite types a
plain number for a logarithmic axis at these doors as a value: they were written for
powers and read them again.

Rows (new): a leg of LG2 (both arms: with nothing said, the power in a file and the value
by hand; a suffix and the marked form alike in both), and LX16, six legs on the display
arm: a session log as the viewer before issue 1930 wrote it (a Log tick, a dialog range
`x1 2 x2 5`, a box's line, `u`, a range `x1 -1 x2 3`, Log Y with `y1 0 y2 1`), written
to a file with a log's header and given again with `source` and nothing typed first:
every step ends with the rect holding the numbers of its line, to the last digit; ONE
line is said for the file, with its name and the two spellings; given a second time, the
same windows and the line is not said again; the same line typed by hand (no file being
read) is 2 Hz to 5 Hz; a file that says `wviewer::log_plain_powers 0` first reads values
and says nothing; a log the viewer writes NOW, written to a file and given again: the
same rect texts, model and depth, nothing said.
Seen red on `6549be3e8` (the suite with that commit's Tcl as the share directory,
`ckpsrc/`, made from `git diff --name-only`): `logs/ckp_test_wave_axes_dialog_1927_disp.log`
`4 FAILED (201 passed)`: LG2's new leg and three legs of LX16 (the old log's windows, the
one line, the second time); `..._--nogui.log` `1 FAILED (72 passed)`: LG2. Green there,
and why: the three legs of LX16 that state what was so already (typed by hand: values; a
file that asks for values; a new log's marked lines). The reader's own session
(`/home/analog/gbs15/R4/Wv/logs/old_session.tcl`) was not run again by me: its lines are
given by the reader's probe from a sourced file, which is the case the rule reads as
powers.

**R3 (finding 2), not done.** Inside a zoom the fields of a logarithmic axis still hold
up to seventeen figures. Showing eight would need the field's text and the stored end
kept apart at one more place (the typed doors would read the eight-figure text as
another end), and the time box went to R1 and R2. Open 1 of the issue stands as it is.

**Text only**, into the issue's Limits as older and measured by the reader on both
builds: steps whose `u` shows nothing (limits the larger first that equal what is
stored; both fields emptied after one); under Shared X, `U` after X and Y in one `OK`
fits the other strips' Y again; `u` showing the first strip's X after Shared X was
switched on mid-session. The issue's sentence about old logs is replaced (its section
"A log or a script written before this change replays as it was written", its Limits,
Open 2). The tip question `wv-axes-log-values` says what a plain number is in a file;
its proof reads a zero with a suffix (`0u`), because the quiz suite is a file.

**What a designer should know that the answer did not ask for** (Open 2 of the issue):
a script that types plain powers for a logarithmic axis KEEPS working when it is read
from a file. The answer said "a habit or a script that types powers does not"; a habit
(typing in the Command window, the dialog) does not, a script does.

**What ran in the close pass, all after the last edit of code and suites** (each suite
alone, both arms, `fam.sh`; `logs/fam_r.sum`, `fam_s.sum`, `fam_t.sum`; without a display
/ with one), all `PASS ... RESULT: ALL PASS`: `test_wave_axes_dialog_1927` 73 / 205, and
on the display arm three times in a row (205 each time);
`test_ase_number_reader_decimal_1931` 24 / 24; `test_wave_fit_zoom_undo_1922` 40 / 161;
`test_wave_grid` 510 / 764; `test_wave_viewer` 59 / 535; `test_wave_subwindows` 302 /
610; `test_ase_dialogs` 38 / 408; `test_ase_form_buttons_in_view_1925` 0 / 28 (a display
suite: one `skip:` line without one); `test_startup_quiz` 335 / 420; `test_issue_stamp`
102 / 102; and every `test_wave_*` suite that names `session_log` or `replay`
(`/usr/bin/grep -l`): `test_wave_add_graph_undo` 22 / 32, `test_wave_axis_zoom` 200 /
371, `test_wave_casemode` 74 / 134, `test_wave_clear_all` 3 / 76,
`test_wave_empty_strips` 28 / 98, `test_wave_hilight` 139 / 196, `test_wave_modes` 212 /
489, `test_wave_sigbrowser` 154 / 373, `test_wave_sigbrowser_i1315` 89 / 192,
`test_wave_sigbrowser_keys` 25 / 49, `test_wave_sigsearch` 146 / 250, `test_wave_snap`
64 / 106, `test_wave_split_strip` 80 / 223, `test_wave_tabs` 56 / 174,
`test_wave_trace_menu` 71 / 407, `test_wave_zoom_steps_1917` 19 / 125; also
`test_wave_ac_axes` 54 / 67 and `test_wave_undo_view_1781` 8 / 50. `test_wave_markers`
(in that list) was not run: issue 1488, it times out under `run_suites.sh`. The full
regression was not run. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`. No line of the close pass was taken out one at a time; its reds are the runs
on the checkpoint's Tcl above. Written 17:18.

Files changed on top of `6549be3e8` (`git status --short`): the two issue files, the two
receipts, `doc/claude/specs/waveform_viewer.md`, `src/ase.tcl`,
`src/startup_quiz_bank.tcl`, `src/wave_viewer.tcl`,
`tests/headless/test_ase_form_buttons_in_view_1925.tcl`,
`tests/headless/test_ase_number_reader_decimal_1931.tcl`,
`tests/headless/test_wave_axes_dialog_1927.tcl`. No autosave file in the copy.

## Third pass (after the reader's second look, top of `/home/analog/gbs15/driver/verify_W.md`)

On top of the checkpoint `7c2b352cd`, uncommitted. Started 17:30, written 17:38
(6 December 2026). Changed: `src/xschem.tcl`, `src/ciw.tcl`, `src/wave_viewer.tcl`,
`tests/headless/test_wave_axes_dialog_1927.tcl`, the two issue files, this receipt.

**S1, done.** While a sourced file sat in the event loop, `info script` named it at the
Command window's prompt too, so `x1 3 x2 6` typed there was read as powers. Built as the
reader names it: `typed_mark_on` / `typed_mark_off` / `typed_by_hand` (`src/xschem.tcl`).
A door at which a person types marks what it evaluates, for the time of that evaluation,
and takes the mark off on every way out (the evaluation is under `catch` at both doors,
so an error in the typed line passes the same line). The mark holds the name of the file
that was being read when it was set; `typed_by_hand` answers 1 with no file being read,
or inside a mark while `info script` is still that name, so a `source` typed at the door
is a file again while it is read. ONE proc answers for the viewer's typed doors,
`wviewer::typed_by_hand` (through `wviewer::read_from`, asked by `wviewer::log_plain_is`,
`wviewer::log_plain_powers` and `wviewer::log_plain_note`).

Doors where a person types a command, each looked at:

| door | how a line arrives | covered |
|---|---|---|
| the Command window | `ciw_exec` (`src/ciw.tcl`), `uplevel #0` under `catch` | yes: marked |
| Simulation > Execute TCL command (the `.tclcmd` dialog) | `tclcmd_ok_button` (`src/xschem.tcl`) | yes: marked (read, not driven) |
| the prompt of the terminal xschem was started from (the script language's own or tclreadline's; `main.c` calls `Tk_Main`) | in C | no: `info script` decides: a value, except while a file sits in the event loop (in the issue's Limits) |
| lines piped to standard input (`stdin_repl_read`, `--pipe`) | `uplevel #0` from a channel event | not marked on purpose: a program feeds it, not a hand; `info script` decides as above (Limits) |

Not measured: the terminal's prompt itself (it needs a terminal on the process).

**Rows**: LX17, two legs on the display arm (the suite creates the Command window with
`ciw_create` when the session has none). A file is sourced that waits in `vwait` and then,
still being read, puts `wviewer::axes_apply <token> 0 {x1 3 x2 6}` into the Command
window's entry and calls `ciw_exec`: 3 Hz to 6 Hz, and the mark is gone afterwards; the
same line called by the file itself: the powers 3 to 6; a typed line that raises an error
leaves no mark and `typed_by_hand` answers 0 in the file after it. Second leg: `source
<file>` typed through `ciw_exec` reads the plain 3 and 6 of that file as powers, and the
next line typed there is values. Seen red on `7c2b352cd` (the suite with that commit's
`wave_viewer.tcl`, `xschem.tcl` and `ciw.tcl` as share directory):
`logs/ckp3_1927_disp.log`, `1 FAILED (206 passed)`: the first leg (the typed line was read
as powers). The second leg is green there: it states what was so already.

**Text, as measured by the reader**: into issue 1930's Limits: an old log pasted by hand
is values; `wviewer::log_plain_powers 1` typed by hand stays until `0` is typed; the line
is said once for a file in a session; what the mark does not cover (the terminal's
prompt, piped input, a file sourced a second time while it waits). Into issue 1931's
Limits: the short refusal still makes Choose Analyses about 707 to 750 px wide where it
is 537 px with no sentence, buttons in view on both screen sizes.

**What ran, after the last edit** (each alone, both arms; `logs/fam_w.sum`, `fam_x.sum`;
without a display / with one): `test_wave_axes_dialog_1927` 73 / 207 and on the display
arm three times in a row (207 each); `test_wave_grid` 510 / 764; `test_startup_quiz` 335
/ 420; `test_issue_stamp` 102 / 102; of the suites that name `ciw_exec`:
`test_ciw_actionlog_output` 25 / 25, `test_ciw_interactive_load` 12 / 12,
`test_selflog_grep_guard` 391 / 391, `test_stdin_tcp_log` pass / pass,
`test_annot_blank_cause_0909` 27 / 27, `test_ase_core` 695 / 695, `test_ase_final` 82 /
82, `test_ase_window` 72 / 392, all `ALL PASS`; `test_annot_show_menu` 36 and
`test_apply_hilight_log` pass on the display arm (no verdict line without a display).
**Four of them give `run_suites.sh` no result, on the changed Tcl and on the
checkpoint's alike**: `test_ciw`, `test_ciw_autocomplete`, `test_ciw_puts_capture` (both
arms) and `test_nolog` (without a display; it passes with one): `NORESULT ... binary
never reported`. Run directly through `gated_xschem.sh --script` the first three print
the same number of lines, the same three `FAIL:` lines (`CIW toplevel exists` first: the
session has no Command window in that launch form) and the same exit code on both
(`logs/raw_test_ciw*_new.log`, `..._ckp.log`). So they say nothing about this change
either way; how the full regression runs them was not looked at. The full regression and
`test_wave_markers` were not run.

## After landing (the rehearsal's finding A, `/home/analog/gbs15/driver/try_cards4_rehearsal.md`)

Copy `/home/analog/g5w` on top of `c71d44ea3`, uncommitted; probes and logs in
`/home/analog/gbs15/R5/W/`. Started 19:32 (6 December 2026). Changed:
`src/wave_viewer.tcl`, `src/startup_quiz_bank.tcl`,
`tests/headless/test_wave_axes_dialog_1927.tcl`, the issue file, the spec, this receipt.

**What was seen, and the cause.** On the AC bench, Graph > `Split Strip` gives the new
strip a linear X beside the logarithmic one. With Shared X on, `1k` and `1meg` typed in
the dialog of the linear strip put `1e3 .. 1e6` on the logarithmic strip too, as powers:
blank. Cause, mine: `wviewer::axes_write` wrote the typed strip's stored NUMBERS into
every strip of the subwindow (and `wviewer::shared_graphs` hands every strip the first
strip's numbers), where a stored end is a power of ten on a logarithmic strip and the
value on a linear one. Reproduced on the fixture before the repair (`x1.tcl`, first run:
both strips `rect[1e3 1e6]`, the dialog of the logarithmic strip reading `10^1e3`).

**The undo "miss" was no miss of the undo point.** `u` restored exactly what both strips
showed and stored before `OK`. The second strip showed `0 .. 12` before `OK` already:
the Shared X toggle had handed the linear strip the first strip's stored numbers (the
powers 0 and 12) as values, and the toggle is no undo step; the rehearsal compared with
the strips as they were before the toggle (`1 .. 1e+12`). Its own output says so (the
dialog of that strip read `0` and `12` before the typing), and `u2.tcl` on the Tcl
before this round shows the toggle doing the same there (`logs/u2_old.out`, step 3: `g1
X 0..12 logx=0`): older, and the same unit mix-up as the defect. What WAS wrong after
`u`: `U` gave the linear strip the first strip's numbers (`rect[3 6]`), through
`wviewer::sharedx_keep`, which `wviewer::state_apply` asks after `u` and `U`.

**Built.** What is shared is the window, each strip storing it in its own unit:
`wviewer::x_unit` (pure: a stored end of one X scale as the other scale stores the same
place; {} when it has none), used by `wviewer::shared_graphs` (what is drawn),
`wviewer::sharedx_keep` (the toggle switched on, and what `u` and `U` hand the strips),
`wviewer::axes_write` (the model of every strip, and an end carried as shown),
`wviewer::apply_range` and `wviewer::zoom_wins_shared`. A value typed for a linear
strip that has no place on a logarithmic strip of its subwindow refuses the change
whole: `wviewer::axes_judge` takes those strips as a fourth argument
(`wviewer::sharedx_logs`) and answers `logother` with the strip; the dialog and the two
commands say it in a sentence that names the strip. One undo step, as before.

**After, on the fixture** (`logs/x1_new.out`): M1 typed for the linear strip: `s0
rect[3 6] model[3 6]`, `s1 rect[1e3 1e6] model[1e3 1e6]`, both dialogs read `1e3 1e6`;
M2 `u` both as before; M3 `U` both again; M4 the same typed for the logarithmic strip;
M6 X min `0`: refused, nothing moved; M7 one end alone; M9 an emptied end; M11 to M13 the
three commands; M14 `apply_range` with `0`: refused.
**In the user's form** (`start.sh test_ac u2.tcl`, the rehearsal's steps; `logs/u2_new.out`):
Split Strip: `g0 {out} X 0..12 logx=1`, `g1 {minus} X 1..1e+12 logx=0`; Shared X on: g1
stays on `1..1e12`; `1k`, `1meg` typed in the new strip, OK: `g0 X 3..6 stored[3 6]`, `g1
X 1e3..1e6 stored[1e3 1e6]`, depth 2 to 3; the dialog of strip 0 reads `1e3 1e6`; `u`:
exactly the strips before OK; `U`: after OK again; X min `0`: the sentence (its label
476x144, the OK button's lower edge at 1069 of 1080). Only 1920x1080 was driven. No
autosave file.

**The other things that move X together, a logarithmic and a linear strip under Shared
X** (`x1.tcl` on the Tcl of `2100f4ecc` and now):

| gesture | before the round | now |
|---|---|---|
| right-button box on the logarithmic strip | every rect gets the box's numbers: the linear strip on `1.5 .. 2.7` | the same: OLDER, not cured (Open 11) |
| box on the linear strip | the logarithmic strip gets `249814 .. 457294` as powers: blank | the same: older, not cured |
| drag on the axis numbers | not measured (the engine's, as the box) | not measured |
| Ctrl+Shift wheel, Shift wheel (through the stored range) | the linear strip on the first strip's numbers (`0.3 .. 5.1`) | the first strip's window in its own unit (`1.99 .. 125.8k`): changed by the repair, not asked for |
| Fit | both whole | both whole |
| Shared X switched on over a zoomed logarithmic first strip | the linear strip on the powers | the window (`31.5 .. 554`): changed by the repair (`U` needs it) |

**`Split Strip` giving a linear X on an AC plot is older** (`logs/u2_old.out`, step 2, the
same strips on the Tcl of `2100f4ecc`): Open 10 of the issue, not built.

**Rows** (in `test_wave_axes_dialog_1927`): MX1 to MX3 on both arms (`wviewer::x_unit`,
`wviewer::shared_graphs`, `wviewer::axes_judge` with a logarithmic strip sharing the X,
`wviewer::sharedx_keep`), MX4 to MX11 on the display arm (a Log X strip and a linear
strip, Shared X on: `1k`/`1meg` typed in each strip's dialog in turn, both dialogs
reading the values, `u` and `U` reading both strips' rects and models; a zero typed:
refused, nothing moved, no step, no line, the two commands 0; one end alone; an emptied
end; the three commands; the toggle over a zoomed logarithmic strip). A leg of LG5 moved
(its fixture pair is a logarithmic and a linear strip: the window named for the linear
one is powers on the other). Seen red on `c71d44ea3` (that commit's `wave_viewer.tcl` as
share directory): `logs/ckp_1927_disp.log` `13 FAILED (207 passed)`: LG5, MX1 (2), MX2,
MX3, MX5 (2), MX6 to MX11; `logs/ckp_1927_--nogui.log` `5 FAILED (72 passed)`. MX4 is
the fixture. No line of the repair was taken out one at a time.

**Quiz**: the proof of `wv-axes-shared-x` follows the changed line of
`wviewer::axes_write`, and its explanation says a logarithmic and a linear strip both
show the values typed.

**What ran after the last edit of code and suites** (each suite alone, both arms,
`fam.sh`; `/home/analog/gbs15/R5/W/logs/fam_b.sum`; without a display / with one), all
`PASS ... RESULT: ALL PASS`: `test_wave_axes_dialog_1927` 77 / 220, and on the display
arm three times in a row (220 each); `test_ase_saved_results_1705` 79 / 92 (its fence
SVR-D1 scans the viewer for the word `log_file`: the repair does not use it);
`test_wave_fit_zoom_undo_1922` 40 / 161; `test_wave_grid` 510 / 764; `test_wave_viewer`
59 / 535; `test_wave_subwindows` 302 / 610; `test_wave_axis_zoom` 200 / 371;
`test_startup_quiz` 342 / 427; `test_issue_stamp` 102 / 102. `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The full regression and
`test_wave_markers` were not run. Written 19:46.

**Not done, or not measured**: the drag on the axis numbers in a mixed subwindow; the
1366x768 screen in the user's form for this repair; no line of the repair was taken out
one at a time. Issue 1930: what it does now (Part B), Limits (the engine's gestures,
Split Strip), Open 10 and 11, stamp `open=11`.
