# 1927 — Waveform Viewer: Graph > Axes... takes engineering suffixes, and its OK is an undo step of its own

**STAMP:** `v1 claim=fixed tree=cd35ea035 stamped=2026-12-06 fix=taken open=9`

Two cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the
user on 2026-12-06 and built in its third round. Both are about one dialog of the Waveform
Viewer, Graph > `Axes...`. The stage this dialog was last changed in is issue 1922 (and
1917 before it); what those issues settled holds. The engine (`src/draw.c`,
`src/callback.c`) is not touched. Receipt: `doc/claude/left_1915_batch/receipts/V-fix.md`.

## Part A: the dialog did not take `50u`

**What a user did and saw.** In Graph > `Axes...`, `50u` typed for X min and `150u` for X
max, `OK`: the dialog stayed up and said `X min: '50u' is not a finite number. Type a
plain decimal number such as 0.25, -3 or 1e-6, or leave the field blank for an automatic
axis.` `50e-6` was taken. The Tran form beside it takes `200u` for the stop time. The
build before the batch refused it as well, in other words.

**The user's answer.** "The dialog takes engineering suffixes: `50u`, `1m`, `2.5n`, `1k`,
`1meg` are read as the forms of ASE-L read them, in the dialog and in the scripted range."

**What it does now.** A limit may be typed with a suffix, in the dialog and in the typed
commands. The reader is the one the forms of ASE-L use (`ase::si_parse` with the suffix
table of the session's simulator, the one `ase::analysis_emit_check` judges the Tran
form's stop time by); the viewer holds no table and no grammar of its own
(`wviewer::num_read`, `wviewer::num_suffixes`). By what that reader does:

| typed | read as |
|---|---|
| `50u` `1m` `2.5n` `1k` `1meg` | 50e-6, 1e-3, 2.5e-9, 1e3, 1e6 |
| `f p n u m k meg g t`, in either case | 1e-15 ... 1e12; also `a` (1e-18) and `mil` (25.4e-6), which are in the simulator's table |
| `1m` against `1meg`, `1Meg`, `1MEG` | a thousandth against a million: the longest suffix is read first |
| `1M` (a capital M alone at the end) | **a thousandth**, as the simulator reads it. The viewer says so in one line: `wviewer: '1M' was read as 1e-3: a capital M is milli, as the simulator reads it. Type 1meg for a million.` |
| `50us` `1ms` `10mV` | letters after a suffix are a unit and count for nothing: 50e-6, 1e-3, 10e-3 |
| `2V` `1s` `3Hz` | refused: a unit with no suffix before it is no number to that reader |
| `u`, `meg` (a suffix with no number), `1x`, `1q` | refused |
| `1e-6`, `0.25`, `-3`, `5.`, `010` | as before (issue 1922): plain numbers, a whole number with zeros in front is the decimal number it says |
| `inf`, `nan`, `1e400`, `1e400u`, `1e308k`, `0x10` | refused, as before: a value that is not finite reaches no graph |
| a blank field | an automatic axis, as before |
| a blank inside the value (`50 u`) | refused (the dialog trims the two ends of a field, as it always did) |
| equal limits, limits the larger first | as before: equal limits are refused with a sentence (`500m` and `0.5` are equal), limits the larger first are put in order |

The sentence of a refusal names both forms: `X min: '2V' is not a finite number. Type a
plain decimal number such as 0.25, -3 or 1e-6, or one with an engineering suffix such as
50u, 2.5n or 1meg, or leave the field blank for an automatic axis.`

**What the dialog shows when it is opened again.** The number as it is stored: after
`50u` the field reads `50e-6`, after `2.5n` `2.5e-9`, after `1meg` `1e6` (the scientific
spelling of what was typed). The suffix itself is not kept. The same text is what the
strip's axis is given and what the session's log holds, so a logged line is read again
by the command that reads it whatever the suffix table. (An axis zoomed by a box or a
drag since then reads what the strip shows: Part B.)

**Where the viewer differs from the forms' reader** (row AN5; the second reader's list,
`/home/analog/gbs15/R3/Vv/pc.tcl`). It is the stricter of the two in two things: no blank
inside or around a value, and a value that is not finite is refused (that reader answers
infinity for `1e400`). It is the looser in three plain spellings that issue 1922 settled:
`5.`, `08` and `08u` are taken by the viewer (5, 8, 8e-6), where that reader refuses the
first and raises an error on the other two; and `010u` is ten micro to the viewer where
that reader makes it eight (see "Beside this issue"). Refused by both: `5.u` (although
`5.` and `.5u` are taken) and `50` followed by a micro sign, either of the two. Taken by
both, the tail counting as a unit: `1u2`, `1mm`, `1mu`.

**A logarithmic axis counts powers of ten** (the close pass). With Log X or Log Y ticked
the two fields of that axis are decades: a sweep of 1 to 1e6 reads 0 to 6, and it did
before this issue. `1k` and `1meg` typed there would be a thousand and a million decades
and an empty strip, so a value WITH A SUFFIX is refused on a logarithmic axis, in the
dialog (`X min: '1k' carries a suffix, and this axis is logarithmic: its limits are
powers of ten. Type the power as a plain number (3 for 1k, 6 for 1meg), or leave the
field blank for an automatic axis.`) and at the typed commands. A plain number there is
read as it always was.

**Every door that sets an axis from text:**

| door | takes a suffix now |
|---|---|
| Graph > `Axes...`, `OK` or Return (`wviewer::axes_ok`) | yes |
| `wviewer::axes_apply <token> <strip> {x1 50u x2 150u}` (new; the line `OK` writes) | yes |
| `wviewer::apply_range <token> <strip> <x1> <x2> <y1> <y2>` typed or scripted | yes |
| the same command as the wheel's Y pan calls it | no: it hands over numbers it worked out |
| `wviewer::zoom_to <token> {<strip> {x1 50u x2 150u}}` typed | yes; the line it writes holds plain numbers |
| a saved session (the ranges a state file holds) | no: it holds what the model holds, plain numbers |
| `xschem setprop rect 2 <strip> x1 <v>` typed by hand | not a door of the viewer: the engine reads it with its own reader (`atof_eng`, another alphabet). The viewer never hands the engine a suffix |

## Part B: one `u` after `OK` took back more than the dialog had changed, and the strip lost the box

**What a user did and saw** (the rehearsal of the batch's cards, on the bandgap bench with
`ngspice_state1`, seven strips; reproduced before the change by
`/home/analog/gbs15/R3/V/repro1.tcl`, started as the user starts xschem):

1. `f`, a right-button box on one strip (every strip then shows the box's X window), Graph
   > `Axes...` with Y min 27.2 and Y max 27.8 typed for strip 0, `OK`. **That strip's X went
   back to the whole sweep (0 to 200u) while the six others kept the box**, so the strips
   no longer lined up in time.
2. One `u`: the Y range **and the box zoom** were gone together.
3. In another order (a Fit that was a step, then `Axes...` with an X range, `OK`, `u`):
   the view went back to before that earlier Fit; with nothing on the undo stack `u` did
   nothing and the range stayed.

**Why.** `wviewer::axes_ok` took no undo point, so `u` (`wviewer::history_step`) popped the
newest point there was, the one of the step before `OK` (the box, a Fit), and took that
step back with the range. And it handed the rebuild "nothing from the screen for this
strip, on either axis" (`wviewer::view_keep` with both axes of the dialog's strip
dropped): the strip's X, automatic in the model and zoomed only by the engine's box, was
fitted again by `wviewer::regenerate`.

**The user's answer.** "OK is an undo step of its own, and leaves what was not typed
alone: one `u` takes back what the dialog changed and nothing else; an axis whose fields
you did not touch keeps its window."

**What it does now** (`wviewer::axes_ok`, `wviewer::axes_judge`, `wviewer::axes_write`):

- `OK` (and Return in a field; the dialog has no Apply) with a real change is exactly one
  undo step. `u` puts back what every strip showed before `OK`; an earlier box zoom is
  still there and is what the NEXT `u` takes back. `U` gives the dialog's change again.
- `OK` with nothing changed closes the dialog and is no step. `Cancel` and the window's
  close button are no step and move nothing.
- **The dialog reads what the strip shows** (the close pass). An axis that a box, a drag
  over the axis numbers or a pan has zoomed reads the window on screen; an automatic axis
  nobody zoomed reads two blanks, and a stored range that is on screen reads as stored.
  Before, the fields read the model alone: inside a box an automatic strip read blanks,
  and a strip whose range a saved state had fixed read that range while it showed the
  box; `OK` with those numbers did nothing, and X min typed alone moved X max to the
  stored number (on the bench: `70u` typed for a strip showing `79.25u .. 83.96u` gave
  `70u .. 110.1u`). Now the end you did not type stays where the strip shows it.
- Only the axes you changed count: an axis counts as changed when one of its two fields
  no longer says what the dialog put in it (the same number in another spelling is no
  change). For such an axis the strip then shows exactly what the two fields say; two
  fields emptied make a zoomed axis automatic again, and the stored numbers typed over a
  box put the strip on them. The dialog is not modal, and "changed" is told against what
  the dialog showed when it filled the fields: a zoom made while it is up is not undone
  by fields nobody typed in.
- An axis whose fields were not touched keeps the window it shows and stays automatic or
  fixed as it was. A Y range typed for a strip inside a box zoom leaves the strip's X on
  the box. An X range typed for a strip leaves its Y as shown and automatic where it was
  (the next run fits it).
- **A field emptied makes that end automatic**, wherever the dialog reads a number for it:
  on a stored range, and (the third pass) on an axis the dialog reads from the screen,
  inside a box on an automatic strip, on a strip fixed by a saved state or by a wheel
  step, and after an end typed alone. The engine has no axis with one automatic end, so
  the AXIS IS FITTED (the whole sweep); the other end is kept in the model as its field
  said, and the dialog opened again reads a blank and that number. It is one step: `u`
  puts back the zoom and the model, `U` gives the change again. Both fields emptied make
  the axis automatic. (In the close pass one field emptied on a zoomed axis left the
  strip where it was and took a step whose `u` showed nothing.)
- **An end typed alone** on an automatic axis nobody zoomed (X min typed, X max left
  blank): the end you did not type keeps what the strip shows. Before, such an axis was
  fitted whole and nothing of the typed number was seen. (On a zoomed axis both fields
  hold numbers, so the axis becomes the range the two fields say.)
- **Strips that share X.** With Shared X Axis off (the default) an X range typed for one
  strip is that strip's alone and the others keep what they show: that was the rule and
  it is kept (the defect was a Y-only `OK` moving X). With Shared X Axis on, an X range
  typed for the first strip of a subwindow moves every strip of it, as before; the strips
  that follow keep the Y they show, as the first does (the close pass: they were fitted
  again). For a strip that is not the first, see Limits.
- **Log X or Log Y ticked inside a box** keeps the other axis on the box (before, X went
  back to the whole sweep): the tick names one axis and the other was not touched.
- **`OK` writes a line to the session's log** (before, none).
- A strip whose range came from a saved state, a log axis (the Log tick is a change like
  a number), a second viewer window (each window has its own dialog and its own undo),
  and a second tab (leaving a tab closes its dialog) have rows.
- The step writes one line to the session's log, `wviewer::axes_apply <token> <strip>
  {y1 27.2 y2 27.8}`, holding only what changed. The command is typable and a replayed
  session ends on the same windows, model and undo depth.

## Rows

`tests/headless/test_wave_axes_dialog_1927.tcl`, in both lists of
`tests/run_regression.tcl`. AN (both arms): the reader, and one list of spellings fed to
`wviewer::num_read` and `ase::si_parse` (AN4), the named differences (AN5). AJ (both
arms): what a change comes to, an end given alone. AD (both arms): `wviewer::axes_apply`
with its callees replaced by recorders. AX (display arm): the real dialog, its fields
filled and its buttons pressed, `u` and `U` sent to the plot as keys.

Rows of older suites that asserted what the answers change, brought along: FX1 of
`test_wave_fit_zoom_undo_1922` (its "unit letter" case typed `1u`, which is a number
now; it types `1V`), and in `test_wave_grid` the two legs of GV3 (a Y-only `OK` on a
zoomed strip used to be asked to fit its X; `OK` with nothing typed used to be asked to
fit the strip) and the name of the proc in its list of rebuilds that fold first
(`axes_ok` became `axes_write`).

## Limits

- A capital `M` is milli. That is how the simulator and the forms read it; the viewer
  takes it and says so (Open 2).
- A unit with no suffix (`2V`) is refused, although the simulator itself reads `2V` as 2:
  the forms' reader refuses it, and the dialog follows that reader (Open 3).
- **One end automatic, the other fixed, is not shown as such.** After a field is emptied
  the strip shows the whole axis, not "from the start of the wave to the number in the
  other field": the engine fits an axis with a blank end whole. The number stays in the
  model and in the dialog; type the other end to get a range.
- **The unit of a logarithmic axis is the power of ten.** The fields of an axis with Log
  ticked, its stored range and the typed commands count decades (3 is 1k, 6 is 1meg), as
  before this issue. Zero and negative numbers are powers there and are taken. A suffix
  is refused there. Whether a logarithmic axis should take the values themselves is the
  user's to say (Open 9).
- An end typed alone, on an automatic axis nobody zoomed, that lies beyond the other end
  as shown (X max typed smaller than the X min on screen): the axis is fitted whole, as
  before.
- An end typed alone on such an axis is stored as one end and the other stays automatic
  in the model. On screen the window is kept as a box zoom is kept. **Measured by the
  second reader** (`/home/analog/gbs15/R3/Vv/d1.tcl`, line D6): a session saved after X
  min `0.3` alone and restored shows the whole sweep on that strip while the dialog still
  reads `0.3`. A range typed with suffixes (`250m .. 750m`) is restored on X; its
  automatic Y comes back fitted over that X (`1.2 .. 1.8`), not as it was on screen
  (`1 .. 2`).
- `OK` with nothing typed on a zoomed strip used to fit that strip (or put a stored range
  back on it). It now changes nothing: the fields read the zoom. Empty the two fields of
  an axis to make it automatic, or type the range wanted; `f` fits every strip.
- **Shared X Axis on, X typed for a strip that is not the first of its subwindow:**
  nothing moves on screen (as before: the strips show the first strip's X), the model
  takes the range, and `OK` is an undo step whose `u` shows nothing a designer can see
  (Open 8).
- **The line about a capital `M` is written to the Command window's log only.** The
  Waveforms window has no message line: its status bar shows the plot mode and the sample
  under the pointer and is rewritten at every move of the pointer. Someone who meant mega
  gets milli and sees the line only in the Command window (Open 2).
- **A strip deleted while the dialog is up.** The dialog is not modal and knows its strip
  by number alone (a strip has no identity that survives a delete: the viewer itself
  matches strips by their traces, and a trace may be added while the dialog is up). `OK`
  after a strip above was deleted lands on the strip that now has that number; only the
  fields typed are written there. Older than this issue (the second reader's probe
  `Vv/b2.tcl`).
- `wviewer::apply_range` with one end given and the other automatic still fits the axis
  whole (its contract: an end given as `{}` is left as the model holds it). It takes no
  undo point, as before; the wheel's Y pan calls it.
- The rows drive synthetic events on a private display; the reproduction and the
  check after the change were also run as the user starts xschem (`sky130A/run.sh` on the
  bandgap bench, menus invoked, keys and mouse events generated).

## Beside this issue (not cured)

- The forms' reader converts a number with zeros in front as Tcl does: `ase::si_parse
  010u <table>` answers 8e-6 and `08u` raises a Tcl error. Seen with
  `/home/analog/gbs15/R3/V/pA.tcl` (lines `'010u'` and `'08u'`). The viewer strips the
  zeros before it asks (issue 1922's rule). Whether a form of ASE-L shows the error was
  not probed.
- `ase::si_parse` answers `{ok Inf}` for `1e400`. The viewer checks the value itself.

## Open

1. **What the dialog shows when it is opened again.** Built: the number as stored
   (`50e-6` after `50u`). The alternative: the suffix as typed (`50u`), which needs the
   viewer to keep the typed text beside the number.
2. **A capital `M`.** Built: taken as milli, as the forms and the simulator read it, with
   one line said. The alternative: refuse it in the dialog with a sentence, as the
   Calculator does.
3. **A unit with no suffix (`2V`, `1s`).** Built: refused, as the forms' reader refuses
   it. The alternative: take letters after a plain number as a unit, as the simulator does.
4. **X typed, Y not touched and automatic.** Built: Y keeps the window it shows (the
   answer's own words) and is fitted again by the next run. The alternative: fit Y at once
   over the new X window, as before this issue.
5. **An end typed alone.** Built: the other end keeps what the strip shows (on a zoomed
   axis the field holds it; on an automatic axis nobody zoomed the viewer carries it).
   The alternative: the axis is fitted whole, as before.
6. **The words** of the new command and of the new sentences are the user's to confirm:
   `wviewer::axes_apply <token> <strip> {x1 <v> x2 <v> y1 <v> y2 <v> logx 0|1 logy 0|1}`,
   the tail `or one with an engineering suffix such as 50u, 2.5n or 1meg`, the line about
   a capital M, and what `wviewer::axes_apply` says when it refuses (the receipt quotes
   each).
7. **A blank inside a value (`50 u`).** Built: refused. The forms' reader takes it.
8. **Shared X Axis on, X typed for a strip that is not the first.** As it is: nothing
   moves on screen, the model takes the range, and `OK` is an undo step whose `u` shows
   nothing. What it should do (refuse with a sentence, move the subwindow, or take no
   step) is the user's.
9. **A logarithmic axis.** As it is, and as it was: its limits are powers of ten, in the
   dialog and in the typed commands; built here only: a suffix is refused there with a
   sentence. Whether such an axis should take the values themselves (`1k` to `1meg` on a
   frequency axis) is the user's.
