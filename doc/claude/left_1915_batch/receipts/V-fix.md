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
- Stricter than the reader, looser nowhere: no blank inside or around a value (the reader
  takes `50 u`; the dialog still trims the two ends of a field); the value must be finite;
  zeros in front of a whole part are decimal (`010u` is ten micro).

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
