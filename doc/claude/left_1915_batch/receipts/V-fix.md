# V-fix: Graph > Axes... takes engineering suffixes, and its OK is an undo step of its own (issue 1927)

Third round of the batch, one agent, copy `/home/analog/g3v` (clone at `cd35ea035`), probes
and logs in `/home/analog/gbs15/R3/V/`. Started 10:12, written 11:04 (6 December 2026).
Nothing is committed. Verdict: **Part A done, Part B done.**

## Part A: the dialog did not take `50u`

**What the user saw, and why.** `50u` in a field of Graph > `Axes...` was refused with
`X min: '50u' is not a finite number...`. The three typed doors of the viewer
(`wviewer::axes_ok`, `wviewer::apply_range`, `wviewer::zoom_wins_why` for
`wviewer::zoom_to`) asked `wviewer::finite_num`, which takes one plain decimal number and
nothing else. Reproduced in the user's form before the change: `logs/repro1.out`, line R11.

**The reader the forms use.** `ase::si_parse <text> <table>`, the table being the
simulator's `si_suffixes` hook (`ase::backend::ngspice::si_suffixes`), is what
`ase::analysis_emit_check` judges the Tran form's stop time by. The viewer calls ASE-L
already (the dialog is built with `ase::ui::dialog_frame`), so it uses THAT reader:
`wviewer::num_read <text> <table>` asks `wviewer::finite_num` first (a plain number is
judged exactly as issue 1922 left it) and `ase::si_parse` after it, with the table from
`wviewer::num_suffixes <token>` (`ase::stat_suffixes` of the session's simulator). The
viewer holds no table and no suffix grammar. Row AN4 feeds one list of spellings to both
readers and compares verdict and value; row AN5 names the differences.

**By what that reader does** (probe `pA.tcl`, `logs/pA.out`; rows AN1 to AN5):

- `50u 1m 2.5n 1k 1meg` are taken; `f p n u m k meg g t` in either case, and `a` and `mil`,
  which the table holds too.
- `m` is milli, `meg` / `Meg` / `MEG` mega (longest suffix first). **A capital `M` alone
  (`1M`) is milli**: the reader answers `warn ... caseM`, the forms say nothing about it.
  The viewer takes the value and says one line (`wviewer::num_said`): `wviewer: '1M' was
  read as 1e-3: a capital M is milli, as the simulator reads it. Type 1meg for a million.`
- A unit after a suffix counts for nothing (`50us`, `1ms`, `10mV`). **A unit with no suffix
  is refused** (`2V`, `1s`, `3Hz`: "unknownsuffix" to that reader), as is a bare suffix.
- `1e-6` and every plain number: as before. `inf`, `nan`, `1e400`, hex: refused as before;
  `1e400u` and `1e308k` are refused too (the reader answers `ok Inf` for them; the viewer
  checks the value). A blank field is automatic. Equal limits are refused (`500m` and `0.5`
  are equal), limits the larger first are put in order.
- Where the viewer differs from that reader (row AN5; corrected in the close pass, the
  first writing said "looser nowhere"): stricter for a blank inside or around a value (the
  reader takes `50 u`; the dialog still trims the two ends of a field) and for a value
  that is not finite; LOOSER for three plain spellings issue 1922 settled, `5.`, `08` and
  `08u` (5, 8, 8e-6 to the viewer; the reader refuses the first and throws on the other
  two); and `010u` is ten micro to the viewer, eight to the reader. Refused by both:
  `5.u`, a micro sign in the place of `u`. Taken by both with a tail: `1u2`, `1mm`, `1mu`.

**What is stored and shown.** The scientific spelling of what was typed, the factor folded
into the exponent as text: `50u` is `50e-6` on the strip, in the model, in the log and in
the dialog when it is opened again (`logs/after1.out`, A8 and A9). The reader's own value
for `50u` is 50 times 1e-6, which is not 50e-6 to the last bit (row AN3 prints it); the
folded text is used only when it agrees with the reader's value to twelve figures, and
`mil` is spelled from the reader's value. The engine never sees a suffix from these doors
(its own reader of a rect's range, `atof_eng`, has another alphabet).

**The sentence** (`wviewer::num_cure`; its beginning is unchanged, so the rows of issue
1922 that quote it still match): `X min: '2V' is not a finite number. Type a plain decimal
number such as 0.25, -3 or 1e-6, or one with an engineering suffix such as 50u, 2.5n or
1meg, or leave the field blank for an automatic axis.`

**Doors that set an axis from text:**

| door | suffix now |
|---|---|
| Graph > `Axes...` OK / Return (`wviewer::axes_ok`) | yes |
| `wviewer::axes_apply <token> <strip> {x1 .. y2 .. logx .. logy ..}` (NEW, the line OK writes) | yes |
| `wviewer::apply_range`, typed or scripted | yes |
| `wviewer::apply_range` as the wheel's Y pan calls it (`how` pan) | no (computed numbers) |
| `wviewer::zoom_to`, typed | yes; the line it writes holds plain numbers (row AX16 reads it back with no table) |
| a saved session's ranges | no (they are what the model holds) |
| `xschem setprop rect 2 <i> x1 <v>` by hand | the engine's own door, not changed |

## Part B: `u` after OK, and the strip that lost the box

**Reproduced first, in the user's form** (`start.sh`: `./sky130A/run.sh <bench>` from the
copy on a private Xvfb with openbox, a throwaway HOME holding a copy of `~/.xschem` and
`~/.spiceinit`; Launch ASE-L, Load State `ngspice_state1`, Netlist and Run; menus invoked,
keys and mouse events generated). `repro1.tcl`, `logs/repro1.out`:

| observation of the card | line | seen |
|---|---|---|
| OK with a Y range puts that strip's X back to the whole sweep, the others keep the box | R3 | strip 0 `0 0.0002 27.2 27.8`, strips 1 and 2 on `4.44e-05 1.15e-04` |
| one `u` takes back the Y range and the box together | R4 | undo depth `2 0` before and after OK; after `u` every strip as fitted |
| `u` after an OK goes back before an earlier step, or does nothing | R5, R8, R9 | the next `u` popped the Fit's point; with an empty stack `u` left the typed X range standing |
| (beside) X min typed alone inside a box | R13 | the strip went to the whole sweep, nothing of `60e-6` on screen |

**Causes, by proc.**
1. `wviewer::axes_ok` took no undo point (it never called `wviewer::push_undo`), so
   `wviewer::history_step` popped the point of whatever step came before OK.
2. `wviewer::axes_ok` handed `wviewer::view_keep` the drop `{<strip> xy}`: the dialog's
   strip took nothing from the screen on either axis. Its X, blank in the model and zoomed
   by the engine's box alone, was fitted again by `wviewer::regenerate`.
3. The same as 1: the newest point on the stack was an earlier Fit's.

**Built** (`src/wave_viewer.tcl`):
- `wviewer::axes_load` notes what it put in the fields (`axl(<token>,was)`);
  `wviewer::axes_ok` asks only for the fields and ticks that differ from it (the dialog is
  not modal: a zoom made while it is up is not undone by fields nobody typed in, row AX13).
- `wviewer::axes_judge` (pure): what a change comes to. Only what differs from the strip's
  model is a change; only an axis an end of which changes is judged (issue 1922's rule,
  kept); equal ends and ends too far apart are refused, ends the larger first ordered.
- `wviewer::axes_write`: ONE undo point, the one a zoom step takes (the model with no range
  folded in, and the windows the engine alone knew, `wviewer::step_view`); the model takes
  the changed keys only; the rebuild is handed the view with only the NAMED axes of the
  strip dropped. X named and Y not goes through `wviewer::view_x_step`, so an automatic Y
  is not fitted again over the new X. One line: `wviewer::axes_apply <token> <strip>
  <changes>`.
- `wviewer::axes_apply`: the typed command; it replays the line (rows AD4, AX18).
- OK with nothing changed: the dialog closes, no step, no line, no rebuild.
- `wviewer::axes_one_end` (pure): an end typed alone keeps the other end as shown.

**After, in the user's form** (`after1.tcl`, `logs/after1.out`, the same gestures, the
fields typed with key events): OK with Y on strip 0 inside the box: strip 0 keeps the box's
X, depth 2 to 3 (A3); `u`: the box state (A4); `u`: the fit (A5); `U U`: after OK again
(A6); `50u`/`150u`: taken, shown as `50e-6` `150e-6`, and reopened so (A8, A9); Cancel: no
step (A9); `u` after that OK: back to before it, not before the Fit (A10); OK with nothing
typed and the window closed with a field typed: no step, nothing moved (A11, A12); a strip
whose range came from the state, Y max doubled inside a box: X stays on the box and fixed
in the model, `u` back (A15, A16); X min `60u` alone inside the box: `60e-6` to the box's
end (A18), `u` back (A19); `2V`: the sentence (A21); `1M`: 1e-3 (A22).

**Strips that share X.** With Shared X Axis off an X range typed for one strip was, and
is, that strip's alone (kept: it is the user's own typing; the defect was a Y-only OK
moving X). With Shared X Axis on an X range typed for the first strip moved every strip of
the subwindow before and does now (row AX21's first leg is green on the unrepaired viewer
too); `wviewer::axes_write` calls `wviewer::sharedx_keep` so that an end typed alone lines
the strips up as well.

**The family.** Cancel and the close button: no step, nothing moved (AX6). A strip whose
range the model holds, as a saved state gives it (AX15; A15 on the bench). A log axis: the
Log tick alone is a change and a step, X stays (AX14). A tab: leaving a tab closes its
dialog (it did before), the tab comes back with the typed range (AX19). Two viewer
windows: each has its own dialog and its own undo (AX20).

## Rows, and how each was seen red

`tests/headless/test_wave_axes_dialog_1927.tcl` (new, in `hcases` and `dcases` after the
1922 suite). Without a display 46 checks, with one 105.

Red on the unrepaired viewer: a throwaway copy of the clone (`/home/analog/g3vx`, removed)
with `src/wave_viewer.tcl` of `cd35ea035`, the suite file run there on both arms.
- Display, `logs/red_disp_full.log`: `RESULT: 91 FAILED (14 passed)`. Every AX row that
  states the two answers is red there: AX1's second and third legs (X still the box; one
  step), AX2, AX3, AX5, AX7p (Y keeps its window), AX7 (`250m`), AX8, AX9, AX10, AX11,
  AX12, AX13, AX14, AX15, AX16, AX17, AX18, AX19's `u` leg, AX20, AX21's `u` legs, AX22 to AX24 (OK among
  other steps: a wheel step after it, Fit after it, two OKs on one strip).
- The 14 that are green there, and why: AA0, AV0, AV1, AX0 and AX13's fixture (fixtures);
  AX1's first leg (a Y range was taken before too); AX4 (Y automatic after `u`: true
  before because `u` took back more); AX6's third leg (the dialog shows blanks); AX7's Y
  leg and its `u` leg (`250m` was refused, so nothing had moved: AX7p is the same statement
  with plain numbers and is red); AX19's first leg (a tab closes its dialog); AX21's first
  leg (Shared X, see above); AD3's second leg; AZ1.
- No display, `logs/red_nogui_full.log`: `RESULT: 44 FAILED (2 passed)`. AN, AJ and AD
  are red there because the procs they ask (`wviewer::num_read`, `wviewer::axes_judge`,
  `wviewer::axes_apply`) did not exist: a weak red, said as such. Their teeth:
- Four lines of `wviewer::axes_write` taken out one at a time in the throwaway copy
  (`logs/teeth_*.log`): the drop put back to `xy` reddens AD1, AX1, AX14, AX15; without
  `wviewer::view_x_step` AD4, AD7, AX7p, AX7; without `wviewer::axes_one_end` AD6, AX11,
  AX21; without `wviewer::sharedx_keep` AD7, AX21.
- The Log-tick leg of AJ5 was added with its guard; seen red with the guard taken out in
  memory (`pB.tcl`).
- The `expr` ternary that lost a typed spelling was caught by the probe `pA.tcl` (judge4
  printed `0.5` for `500m`); row AJ2 holds it now.

Rows of older suites that asserted what the answers change (each seen red on the changed
viewer before it was brought along):
- `test_wave_fit_zoom_undo_1922` FX1, its "unit letter" case: it typed `1u`, a number now
  (`logs/s1922_disp_1.log`: `1 FAILED (160 passed)`). It types `1V`.
- `test_wave_grid` (`logs/red_oldgrid_newviewer_disp.log`: `5 FAILED (759 passed)`): GX1,
  GZP20 and GZP21 read the proc `axes_ok` for the fold and the rebuild, which are in
  `axes_write` now (the name in the list `gx_must` changed); the two legs of GV3 asked
  for X fitted after a Y-only OK and for a fit after OK with nothing typed.

## What ran (each suite alone, both arms, `run_suites.sh` with `AUDIT_DISPLAY=private`)

Final pass, verdict lines in `logs/fin_*.log` (the first figure without a display, the
second with one), all `PASS ... RESULT: ALL PASS`:

| suite | checks |
|---|---|
| test_wave_axes_dialog_1927 | 46 / 105 |
| test_wave_fit_zoom_undo_1922 | 40 / 161 (with one `skip:` line: FL8 FL9 FL12 need an action log, as before) |
| test_wave_grid | 510 / 764 |
| test_wave_viewer | 59 / 535 |
| test_wave_overlay_latest_1780 | 167 / 801 |
| test_wave_snap | 64 / 106 |
| test_wave_undo_view_1781 | 8 / 50 |
| test_wave_wheel_axis_1910 | 18 / 137 |
| test_wave_axis_zoom | 200 / 371 |
| test_wave_zoom_steps_1917 | 19 / 125 |
| test_wave_subwindows | 302 / 610 |
| test_wave_tabs | 56 / 174 |
| test_wave_add_graph_undo | 22 / 32 |
| test_wave_axis_menu | 29 / 69 |
| test_wave_ac_axes | 54 / 67 |
| test_startup_quiz | 330 / 415 |
| test_issue_stamp | 102 / 102 |
| test_suite_watchdog_1403 | 40 / 40 |
| test_wave_modes | 212 / 489 |
| test_wave_reload_1766 | 8 / 43 |
| test_wave_cursor_crossdb | 93 / 93 |
| test_wave_crossdb_trace | 56 / 130 |
| test_wave_drag_preview | 43 / 94 |
| test_wave_empty_strips | 28 / 98 |
| test_wave_expr_reattach_1734 | 35 / 76 |
| test_wave_hilight | 139 / 196 |
| test_wave_sigbrowser | 154 / 373 |
| test_wave_sigbrowser_i11 | 50 / 74 |
| test_wave_sigbrowser_i1315 | 89 / 192 |
| test_wave_sigbrowser_i14 | 56 / 109 |
| test_wave_sigsearch | 146 / 250 |
| test_wave_split_strip | 80 / 223 |
| test_wave_trace_menu | 71 / 407 |

That is every `tests/headless/test_wave_*.tcl` that names the Axes dialog, a zoom or an
undo (`/usr/bin/grep -l 'Axes\|zoom\|undo'`), `test_wave_markers` excepted.

`test_wave_markers` was not run (issue 1488: it times out under `run_suites.sh`). The
full regression was not run (the driver's). No suite timed out; nothing was repeated with a longer timeout.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/specs/waveform_viewer.md
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_fit_zoom_undo_1922.tcl
 M tests/headless/test_wave_grid.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1927-waveform-viewer-graph-axes-takes-engineering-suffixes-and-its-ok-is-an-undo-step-of-its-own.md
?? doc/claude/left_1915_batch/receipts/V-fix.md
?? tests/headless/test_wave_axes_dialog_1927.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when it was handed
over.) No C file changed; nothing to build. Tip-of-the-day questions `wv-axes-suffix` and
`wv-axes-ok-undo` (topic `Waveform viewer zoom`). No existing question was found wrong
(the bank names the dialog once, in the question about Linear/Log; `test_startup_quiz`
is green).
`tests/run_regression.tcl`: one line in each list right after
`headless/test_wave_fit_zoom_undo_1922`, and a note for each list.

## Decisions that are the user's (what was chosen; the alternative)

1. **What the dialog shows when opened again after `50u`**: the number as stored, `50e-6`.
   Alternative: the suffix as typed, which needs the typed text kept beside the number.
2. **A capital `M`**: taken as milli, as the forms and the simulator read it, and one line
   says so. Alternative: refuse it with a sentence, as the Calculator does.
3. **A unit with no suffix (`2V`)**: refused, as the forms' reader refuses it.
   Alternative: letters after a plain number are a unit, as the simulator itself reads.
4. **X typed, Y untouched and automatic**: Y keeps the window it shows (the answer's
   words) and stays automatic. Alternative: Y fitted at once over the new X, as before.
5. **An end typed alone**: the other end keeps what the strip shows; before, the axis
   was fitted whole and the typed number was not seen. Alternative: as before.
6. **OK with every field blank on a zoomed strip** used to fit that strip; it now changes
   nothing (it follows from the answer; `f` fits).
7. **A blank inside a value (`50 u`)**: refused; the forms' reader takes it.
8. **Words**: the command `wviewer::axes_apply` and what it says when it refuses
   (`wviewer::axes_why`: `x2 '2V' is not a finite number; ... (or {} for an automatic
   end)`, `logy 'perhaps' is neither 0 nor 1; give 1 for a logarithmic axis and 0 for a
   linear one`, `x1 and x2 are the same number (...), a window of no width; give two ends
   that differ (or {} for both for an automatic axis)`, `'colour' is not a setting of an
   axis; write {x1 <number> x2 <number>}, with y1 y2 for Y, {} for an automatic end, and
   logx or logy with 0 or 1`, `strip '2' is not in this viewer (it has 2 strips, counted
   from 0); name a strip that is on screen`), the tail of the number sentence, the line
   about a capital M.

## New defects met beside the item (not cured)

- `ase::si_parse` converts a number with zeros in front as Tcl does: `010u` answers 8e-6
  and `08u` raises a Tcl error (`pA.tcl`, `logs/pA.out`, lines `'010u'` and `'08u'`). What
  a form of ASE-L shows for `08u` was not probed.
- `ase::si_parse` answers `ok Inf` for `1e400` and `1e308k` (same probe).
- Read in the code, not probed: the dialog is not modal and names its strip by number, so
  a strip deleted while the dialog is up makes OK act on the strip that has that number
  then. Older than this item.
- `wviewer::apply_range` with one end given and the other automatic still fits the axis
  whole (its contract leaves an end given as `{}` as the model holds it), and it takes no
  undo point. Not changed: the wheel's Y pan calls it.

## What is left

- Nothing of the two cards.
- Not measured: a session saved with one end typed alone and restored (by
  `wviewer::regenerate`'s rule the axis is then fitted); the session's log FILE after an
  OK (the rows read the lines handed to `wviewer::log_action`, not the file); the real
  screen.
- The throwaway copy `/home/analog/g3vx` and the throwaway HOME of the probes are removed.

## Probes (`/home/analog/gbs15/R3/V/`)

`lib.tcl` and `start.sh` (the user's form), `repro1.tcl` (before), `after1.tcl` (after),
`pA.tcl` (both readers over a list of spellings), `pB.tcl` (the Log-tick guard), `fam.sh`
(one suite at a time on both arms), `edit*.py` (the edits as they were made), `logs/`.

## Close pass (after the second reader, `/home/analog/gbs15/driver/verify_V.md`)

On top of the checkpoint `e386eb926`, uncommitted. Started 11:29, written 11:48
(6 December 2026). Changed: `src/wave_viewer.tcl`, `src/startup_quiz_bank.tcl`,
`tests/headless/test_wave_axes_dialog_1927.tcl`, `tests/headless/test_wave_grid.tcl`,
`doc/claude/specs/waveform_viewer.md`, the issue file, this receipt.

**R1 (finding 1), done.** A logarithmic axis counts powers of ten, as before. A value
with a suffix is refused there: in the dialog (`wviewer::axes_judge` answers `logsuf`
for an axis that is, or in the same change becomes, logarithmic; the dialog stays up:
`X min: '1k' carries a suffix, and this axis is logarithmic: its limits are powers of
ten. Type the power as a plain number (3 for 1k, 6 for 1meg), or leave the field blank
for an automatic axis.`), and at the three typed doors, which had the same hole
(`wviewer::axes_apply`, `wviewer::apply_range`, `wviewer::zoom_to`: `... carries a
suffix, and that axis ... is logarithmic: its ends are powers of ten; give the power as
a plain number (3 for 1k, 6 for 1meg). Nothing was changed.`, tail in
`wviewer::log_cure`). A plain number there is read as before; nothing else about a log
axis changed. Rows AJ6 (both arms), AX28 (five legs). Limits and Open 9 of the issue.

**R2 (finding 2), done.** The dialog reads what the strip shows: `wviewer::axes_load`
fills the fields from `wviewer::axes_shown` (pure): an axis the engine zoomed
(`wviewer::view_zoomed` of the strip's record) reads the rect, every other axis the
model (a stored range as stored, blanks for an automatic axis nobody zoomed).
`wviewer::axes_ok` counts an axis as changed when one of its two fields no longer says
what was put in it (`wviewer::field_same`: the same number in another spelling is no
change) and hands on BOTH fields of such an axis, so the end nobody typed is the one
shown. `wviewer::axes_write` takes the axes named (by `asked`) and makes the step when
the model changes, or when both ends of a zoomed axis are given and the model has
nothing to change (two fields emptied inside a box: the axis is fitted; the stored
numbers typed over a box: the strip goes to them); otherwise it answers 0 with nothing
touched. The layering of zoom and model was not touched: the model is still written
only with what the dialog says, the zoom stays the engine's, the undo point is the
same one. The line holds the ends named as the model holds them after the step.
Rows AJ7, AJ8, AD9 (both arms); AX25 (the reader's E8, E8b, E8c and `u` / `U`), AX26,
AX27; moved along: AX1, AX6, AX11, AX15, AX21 (what the dialog reads inside a box, and
the model after X min alone on a zoomed axis), new AX11b (the automatic axis nobody
zoomed, where `wviewer::axes_one_end` still carries the end), and GV3's first leg in
`test_wave_grid` (it asked for four blanks on a zoomed strip).
In the user's form (`after2.tcl`, `logs/after2.out`; the `repro1` gestures and the
bench case): the three observations stay cured (OBS1, OBS2, OBS3 read 1; A4, A5, A6,
A10 as before); line C3: X min `70u` typed alone for the state-fixed strip 5 showing
`60.1u .. 85.2u` inside a box gives `70e-6 .. 8.518644e-05` (the other end stays where
the strip showed it); C4 `u`: the box state; C6 `OK` with nothing typed: nothing moved;
C8 Log X ticked with `1k` `1meg`: the sentence.

**R3 (finding 3), done for the first strip; the other corner written down.** With
Shared X on and X typed for the first strip of a subwindow, the strips that follow are
handed the Y they show (`wviewer::view_x_step` for them too, in `wviewer::axes_write`),
so their automatic Y is not fitted again where the first strip's is not. Rows AD8, AX29
(and its next-run leg: both are fitted by the next run). X typed for a strip that is
not the first: no code changed; Limits and Open 8 of the issue.

**R4 (finding 4), done (text).** The sentence is corrected in the issue file, in this
receipt (Part A above) and in the header of `wviewer::num_read`; the spec's copy too.
What both refuse (`5.u`, a micro sign) and what both take with a tail (`1u2`, `1mm`,
`1mu`) is written in the issue file and the header (the second reader's list, not run
again by me).

**R5 (finding 5), not done: there is no message line.** The Waveforms window's status
bar (`wviewer::status_refresh`) shows the plot mode and the sample under the pointer and
is rewritten at every move of the pointer and by every rebuild; a line put there would
be gone at once. No widget was added. Written into Limits (and Open 2 stands: refuse
`1M` in the dialog instead).

**R6 (finding 6), done (text).** The saved state is a measured limit in the issue file,
with the reader's figures (`Vv/d1.tcl`, D6).

**R7 (finding 7), code left; written into Limits.** Strips are known by number: the
model is a list of strips with no id, and the viewer itself matches strips by their
traces (`wviewer::view_map`), which a trace added while the dialog is up would change.

**R8 (finding 8), done.** `catch {unset zoomstep($token)}` of `wviewer::axes_write` is
taken out as dead: a wheel step joins only the point that is newest
(`wviewer::zoom_step`), and the point of `OK` is newer; the comment of the proc says so.
The `wviewer::num_said` call of `wviewer::apply_range` has a row, a leg of AX16
(`wviewer::apply_range <token> 0 {} {} 1M 2`).

**How each row was seen red.** A throwaway copy of the clone (`/home/analog/g3vx`,
removed) with the viewer of the checkpoint: `logs/close_red_disp.log` `RESULT: 27 FAILED
(105 passed)`, `logs/close_red_nogui.log` `RESULT: 8 FAILED (47 passed)`. Red there:
AJ6 (two legs), AJ7, AJ8 (three legs), AD8, AD9; AX25 (four legs), AX26, AX27 (two),
AX28 (four of six legs: the two that are green there say what was so before, plain
numbers on a log axis and a suffix on the linear axis beside it), AX29's first leg; and
the rows moved along (AX1, AX6, AX11 two legs, AX11b's reopened-dialog leg, AX15, AX21).
AJ7 and AJ8 are red there for lack of the procs. Green on the checkpoint and so not
red-first: AX11b's first and `u` legs (the carry on an unzoomed axis was built already),
AX29's next-run leg, and AD9's second leg (one end the model holds already, given
again: no step before either; the leg holds the new "is there anything to do" test).
The leg of AX16 for R8: the call taken out of the copy with the new viewer,
`logs/close_teeth_said.log`: `1 FAILED (131 passed)`, that leg. Before the rows were
moved along, the new viewer against the checkpoint's rows: `logs/c1_*`: six legs of the
1927 suite and GV3's first leg, each asking for what the fields read before.

**Verdict lines** (each suite alone, both arms, `logs/cfin_*.log`; without a display /
with one), all `PASS ... RESULT: ALL PASS`: `test_wave_axes_dialog_1927` 55 / 132,
`test_wave_fit_zoom_undo_1922` 40 / 161, `test_wave_grid` 510 / 764, `test_startup_quiz`
330 / 415, `test_issue_stamp` 102 / 102, `test_wave_viewer` 59 / 535,
`test_wave_undo_view_1781` 8 / 50, `test_wave_axis_zoom` 200 / 371 (and
`test_wave_ac_axes` 54 / 67 in `logs/cf_*`, before the last edit of a comment).
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

**Quiz.** `wv-axes-suffix` says "a limit of a linear axis" and names the powers of ten
of a logarithmic one; the proofs of both questions follow the code as it now stands.

**Not done, or not measured in the close pass.** R5 (above). R7's code. The second
reader's probes were read, not run again. The bench in the user's form was run once
after the last change of code (`after2`). `test_wave_markers` and the full regression
were not run. A designer's view of one more thing the close pass brings: inside a box
the dialog's fields now hold the engine's eight-figure numbers (`4.4427379e-05`), not
blanks.

## Third pass (after the reader's second look, section "Second look" of `verify_V.md`)

On top of the checkpoint `16798fe26`, uncommitted. Started 12:03, written 12:10
(6 December 2026). Changed: `src/wave_viewer.tcl`,
`tests/headless/test_wave_axes_dialog_1927.tcl`, the issue file, the spec, this receipt.

**S1, done.** Cause as the reader read it: since the close pass `wviewer::axes_ok` hands
on both fields of a changed axis, so with one field emptied the field that was left is a
number `wviewer::axes_judge` sees as a change, and `wviewer::axes_one_end` took that for
an end typed alone and carried the emptied end as shown. Cure, in
`wviewer::axes_one_end` (it is handed `asked` now): an end that `asked` names as `{}` on
an axis the engine had zoomed is NOT carried. An emptied field is told from an untouched
one by what the field held when the dialog opened: the fields of a zoomed axis hold
numbers (`wviewer::axes_shown`), so a blank there is an emptied field; on an automatic
axis nobody zoomed the blank field was blank at open and the carry of an end typed alone
stays (row AX11b). The typed command and a replayed line read the same rule from the
same start. What the strip then shows: the engine has no axis with one automatic end, so
the axis is fitted whole, which is what the checkpoint `e386eb926` did for an emptied
end; the other end stays in the model as its field said. The dialog opened again reads a
BLANK for the emptied end (as it shows an automatic end elsewhere) and the other end's
number. One step; `u` puts back the zoom and the model exactly, `U` gives the change
again. Written into the issue file (Part B and Limits: one end automatic and the other
fixed is not shown as such). AX27 (both fields emptied) is unchanged and green.
Rows AX30 (an automatic strip inside a box, X min and X max), AX31 (a strip whose range
the model holds, as a saved state gives it, inside a box), AX32 (a strip whose X a wheel
step wrote, with a box over it), AX33 (no box: X min typed alone, then emptied): each
reads the windows after OK, the model, the reopened dialog's texts, and the windows and
the model after `u` and after `U`.
Seen red on `16798fe26` (a throwaway copy with that viewer, removed):
`logs/third_red_disp.log`, `RESULT: 7 FAILED (130 passed)`: the five rows above, each
with the strip not moved and the reopened field filled again, as the reader saw.

**S2, done.** `wviewer::log_why` words the sentence once: `<end> '<value>' carries a
suffix, and that axis is logarithmic: its ends are powers of ten; give the power as a
plain number (3 for 1k, 6 for 1meg)`; `wviewer::axes_apply`, `wviewer::apply_range` and
`wviewer::zoom_to` put their name (and `zoom_to` the strip) in front. The dialog's own
sentence is unchanged. Rows moved: AJ6's second leg and the typed-doors leg of AX28,
which now quotes the three lines whole; both are among the seven reds above
(`logs/third_red_nogui.log`: `1 FAILED (54 passed)`, AJ6).

**Verdict lines** (each suite alone, both arms, `logs/tfin_*.log`; without a display /
with one), all `PASS ... RESULT: ALL PASS`: `test_wave_axes_dialog_1927` 55 / 137,
`test_wave_fit_zoom_undo_1922` 40 / 161, `test_wave_grid` 510 / 764, `test_startup_quiz`
330 / 415, `test_issue_stamp` 102 / 102.

**In the user's form** (`after3.tcl`, `logs/after3.out`, the bench, the field emptied
with the keyboard, `OK` clicked, `u` / `U` as keys): inside a box, X min emptied on the
state-fixed strip 5 and on the automatic strip 2: the strip goes to `0 .. 0.0002`, the
other six stay on the box, depth 1 to 2, the model reads `aFFF` and `aFaa`, the dialog
opened again reads a blank and `0.00011519358`; `u`: the box state and the model as
before (`FFFF`, `aaaa`); `U`: the whole sweep again.

**Not done.** An emptied end does not show "from the start of the wave to the other
field": see Limits. The reader's own bench probe was not run again. The full regression
was not run.

