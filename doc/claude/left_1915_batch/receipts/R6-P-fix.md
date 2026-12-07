# R6-P: the sky130 npn shows its multiplier only when it is not 1, left of the bar under the base (issue 1944)

Builder's receipt, 2026-12-07, 09:01 to 09:25 by `date`; closing pass after the second reader
(`/home/analog/gbs15/driver/verify6_P.md`) 09:52 to 09:58. This text is the last state. Copy `/home/analog/g6p` at `0104ce013`,
nothing committed. Probes, logs and pictures: `/home/analog/gbs15/R6/P/`.

## Procs and records changed or added (full names)

- **No C function and no Tcl proc of `src/` changed.**
- Symbol `sky130A/xschem_libs/sky130_fd_pr/npn_05v5/symbol/npn_05v5.sym`: the model's record is
  `@model` again; one new text record, an expression, at `-2.5 5`, right-aligned, size 0.2.
- `src/startup_quiz_bank.tcl`: entry `sky-npn-multiplier` corrected; entry
  `sky-npn-multiplier-place` added (topic `sky130 symbols`, now 5 of its cap of 6).
- `tests/headless/test_sky130_multiplier_shown_1943.tcl` (suite procs): `ms_drawn` and
  `ms_meets` changed; `ms_pix`, `ms_data`, `ms_inkdiff` added; `ms_resolve` removed. Closing
  pass: one row, MS15, added (no proc); the `why` of `sky-npn-multiplier-place` reworded.
- `pnp_05v5` is NOT changed.

## READ FIRST: what the evaluated text brings with it (the user's call, Open 3 and 4 of the issue)

"Only when it is not 1" needs a text that is evaluated, and the evaluated text holds the value.
Two consequences, both the library's standing form (the resistors' `ns`), neither cured here
(no C was changed; a cure sits in `translate()` or `tcl_hook2`, `src/token.c`, and reaches
every library):

1. **An attribute value can run Tcl at the draw; with this item the npn joins that form, and
   a narrower one than the resistors'.** My first account called it a new door; the second
   reader measured that it is not (`/home/analog/gbs15/R6/Pv/logs/v1_before.out`,
   `v1_after.out`). On the code BEFORE: a resistor's `ns="[cmd]"` and `L="[cmd]"` run the
   command at every draw with no brace trick, and any attribute value that starts with
   `tcleval(` runs (the npn's `m`, the resistor's `ns`, a FET's `W`); a plain text object on
   the sheet and a FET's plain texts run nothing. AFTER: the npn's `m` runs a command only with
   a value that closes a brace first (`1} + [cmd] + {1`, `}}}; cmd; #`); `m="[cmd]"` is drawn
   as typed, nothing runs. My own probe of the brace-closing value: `probeE.tcl`,
   `logs/probeE.log`.
2. **A value with an unbalanced brace (`2*{N`, `a}b`) draws no multiplier and nothing is
   said** (the reader's M1): the form takes it, the npn looks as at 1, the attribute and the
   netlist line carry it as typed; the fifth round drew it as typed. No box, no line in the
   Command window; under `--pipe` one error line per such npn per redraw. The resistors do the
   same for `ns` on both trees. Held as it is by row MS15.

## What the user saw and why

Issue 1943 put the multiplier at the end of the model's line as a plain attribute (`@model
m=@m`), so every npn read `... m=1`. The user: "We don't display ns=1 for resistors. So, this
(display even m=1) was a poor call. Why add clutter? Only display when m>1", and for the place
the runner-up: left of the bar, under the base.

## What changed

The record: `tcleval([string trim [expr {[regexp {^ *0*1([.]0*)? *$} { @m }] ? {} : {m=@m }}]])`
(braces escaped in the file as the format wants). It is the resistors' form for `ns`, with one
difference: the test is "a decimal spelling of one", not "the text `1`". The spaces around `@m`
are needed: `translate()` takes `@m}` as one token (seen in the first run of `probeA.tcl`:
`missing close-brace`; that log was overwritten by the rerun).

### The values (`probeA.tcl`, `logs/probeA.log`, column `rex`; rows MS5, MS6)

| on the instance | sheet | netlist line |
|---|---|---|
| `m=1`, no `m`, `m=` blank | nothing | `m=1 mult=1` |
| `m=1.0`, `m=01`, `m=" 1 "` | nothing | as typed |
| `m=4`, `m=8`, `m=0`, `m=0.5` | `m=4` ... | the same |
| `m=mult_total`, `m={2*N}`, `m='2*N'`, `m="2 * N"` | as typed, `m=` in front | the same |
| `m=1e0`, `m=0x1`, `m=08`, `m=true` | as typed | the same |
| `m="[pid]"` | `m=[pid]` (not run) | the same |
| `m="a}b"` (unbalanced brace) | nothing (the expression fails) | `m=a}b` |

### The cost (`probeB.tcl`, `logs/probeB_before.out`, `probeB_before2.out`, `probeB_after.out`)

200 npn on a scratch sheet, all in view at about 1.07 units per pixel, texts drawn, half with
`m=4`; private Xvfb 1920x1080; load average 3.4 to 5.3. Medians of 15, three rounds:
full redraw 9.0 to 9.2 ms and 7.5 to 8.1 ms before (two runs), 12.1 to 12.2 ms after; a wheel
turn (generated `ButtonPress-4/5`) 10.8 and 8.2 ms before, 13.4 after; a middle-button drag
move 9.9 and 7.5 ms before, 12.7 after: 3 to 4.5 ms more per redraw. **The second reader, load
average 8 to 18** (three rounds alternating, medians of 25, `/home/analog/gbs15/R6/Pv/logs/v5_rounds.txt`):
before 10.3 to 15.1 ms, after 15.6 to 22.3 ms, 4 to 11 ms more per redraw. Together: 3 to 11 ms
more for 200 npn, 15 to 55 microseconds per npn per redraw. Not felt at 200 by either measure;
shipped.

### The place

- The fifth round's record for this place (`-2.5 2.5`) was measured again and **moved to
  `-2.5 5`**: at 2.5, by pixels, with `m=mult_total` on the four orientations where the text's
  underside faces the base line, the box of the multiplier's ink held 23 pixels of the red
  square of the base pin (the square reaches 3 units, the underscore reached 2). Kept red
  log: `logs/red_place_2p5_disp.log` (`RESULT: 2 FAILED (26 passed)`: MS11 and MS14). At 5
  it is clear.
- By pixels (row MS14): eight orientations, `m=8` and `m=mult_total`, wires straight out of
  the four pins, a label on `s`, a ground on `e`: the ink is on the base's side of the bar,
  more than 3 units under the base line, and its box holds no other pixel; at `m=1` each
  picture equals the picture of the symbol without the record.
- The fifth round's 224 cases, its tool re-run with the record at `-2.5 5` (`place3.tcl`,
  `logs/place3_D_8.out`, `place3_D_mult_total.out`; by the boxes of the drawn texts): **26**
  with `m=8`, **34** with the parameter name (label on `b` 12, wire from `b` straight down 8,
  label on `s` with its text inward 4, ground on `s` 1, ground on `e` 1; plus wire from `b`
  out 20 and down 8). The same figures at `-2.5 2.5`.
- The user's sheets, read-only as text, counts only (`py/e_counts6.py`, `logs/e_counts6.txt`):
  14 npn in 5 files; **nothing lies in the place on any**; 9 of the 14 carry a multiplier that
  is not 1 and show it now, 5 show none; 6 are flipped. The tree's 4 npn: nothing in the
  place, all at 1, and no other instance (an annotator included) within 30 units of it.
- The OP annotation: issue 1943's statement (no descriptor for the type `npn`) was NOT
  measured again.
- Pictures (off screen, `shots/`): `close_m8_unflipped_flipped.png`, `close_m8_turned_a/b/c.png`,
  the same with `mparam` and `m1`; `bench_zoom_m8_all.png`, `bench_zoom_mparam_all.png`,
  `bench_zoom_m1_all.png` (one pixel per unit); `uf_uf1080_1_open.png` to `_4_undone.png` and
  `uf_uf768_*` (the bench).

### The user's form (`start.sh`, `userform.tcl`; `logs/userform_uf1080.out`, `userform_uf768.out`)

The start line's exec (cadence_style_rc, the sheet a scratch copy of `test_bipolar`, a copy of
the user's settings), 1920x1080 and 1366x768: click the npn, `q`, `m=4`, OK: the sheet reads
`m=4`; `q`, `m=1`, OK: nothing; `u`: `m=4`; `u`: as opened; a third `u` changes nothing.
With `m=4`: SVG `m=4` once, PostScript once; with `m=1`: none; no `tcleval` text in either.
PDF is written; its text was not read back (`pdftotext` is not installed). The tree's bench is
the same bytes, no autosave file beside it; the scratch copy got the editor's own autosave.

### An older release

Read, not measured (no other xschem is on this machine): a release that evaluates `tcleval(`
texts (`tcl_hook2`, `tclpropeval2`) draws the same, the expression uses `string trim`, `expr`,
`regexp` only. A tool that does not evaluate them draws the expression's text.

## Rows, and how each was seen red

Suite `tests/headless/test_sky130_multiplier_shown_1943.tcl` (changed, already registered in
`hcases`). Red run on the unrepaired symbol, display arm: `logs/red_disp.log`,
`RESULT: 14 FAILED (14 passed)`: MS3, MS5, MS6 (three rows), MS7, MS8 (two), MS9, MS10, MS11
(the place), MS14 (three).

- MS1, MS2 unchanged. MS2 seen red again with the new record taken out of the symbol
  (`logs/red_ms2_nogui.log`: `npn_05v5:m`), the symbol put back (`cmp` equal).
- **Changed with the user's choice**: MS3 (one record, an expression, the model alone; pnp
  as it is), MS5 (`m=4` on its own line), MS6 (nothing at 1, absent, blank; nothing at `1.0`,
  `01`; as typed otherwise; pnp and FET as before), MS7 (export), MS8 (set to 16, then back to
  1), MS9 (the copy without the record), MS10 (bench shows none at 1). Before they said
  `m=1` after the model.
- MS11 to MS13: the new place by boxes. MS14 (new): by pixels. MS11's margin under the base
  line and MS14 were seen red with the record put back at 2.5 (`logs/red_place_2p5_disp.log`);
  the symbol was then restored (`cmp` equal) and the suite run again on both arms as the last
  step (`logs/last_disp.log`, `logs/last_--nogui.log`: 28 and 20 checks, `PASS`).

- **MS15 (closing pass, new): a limit held as it is.** A scratch sheet with an npn whose `m`
  is `2*{N`, a second npn at `m=4` and a pnp: the first draws no multiplier, the export still
  paints the other npn's `m=4`, the pnp's `m=1` and both model names and nothing of the value,
  the attribute reads as typed, the netlist line says `m=2*{N mult=2*{N`. Seen red on the
  fifth round's symbol put in for one run (`logs/red_ms15_nogui.log`: it drew
  `npn_05v5_w1p00l2p00 m=2*{N`), the symbol restored (`cmp` equal).
- **L4 of the reader (the quiz sentence nothing re-checked): I reworded the question, I did
  not add the two cases to MS14.** `sky-npn-multiplier-place` now claims only what rows MS11
  to MS14 check (clear of a label on `s` with its text outward and of a wire leaving a pin
  straight out). The label on the base pin and the base wire going down stay in the issue
  file's Limits with the reader's pixel figures; no row holds them.

## What ran (all through `run_suites.sh`, `env -u DISPLAY AUDIT_DISPLAY=private`, niced)

The last step of the closing pass, after the last edit of the code, the suite, the bank and
the issue file (logs `logs/close_last_*`; the machine's load average was about 40):

- `test_sky130_multiplier_shown_1943`: display `RESULT: ALL PASS (29 checks)`; `--nogui`
  `RESULT: ALL PASS (21 checks)` with one `skip:` line (MS11 to MS14 need a display).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `--nogui`: `test_issue_stamp` (102), `test_startup_quiz` (352), `test_registered_banner_1626`
  (10), `test_ase_saved_results_1705` (79), `test_home_isolation` (123): all `PASS`.
- display: `test_startup_quiz` `ALL PASS (437 checks)`.
- First pass only (not run again in the closing pass, which changed no library file but the
  suite's row and the bank's sentence): `test_sky130_fet_pin_voltage` (17),
  `test_sky130_geometry_cleanup`, `test_sky130_geometry_guards`, `test_sky130_model_bins`,
  `test_sky130_res_series` (23), `test_sky130a_libmgr` (22), `--nogui`, all `PASS`.
- No other registered suite names `npn_05v5` or `test_bipolar` in its text or gold.
- Not run: the full regression; the sky130 family on the display arm.

## Files (`git status --short`)

```
 M sky130A/xschem_libs/sky130_fd_pr/npn_05v5/symbol/npn_05v5.sym
 M src/startup_quiz_bank.tcl
 M tests/headless/test_sky130_multiplier_shown_1943.tcl
?? doc/claude/issues/1944-the-sky130-npn-shows-its-multiplier-only-when-it-is-not-1-left-of-the-bar-under-the-base.md
?? doc/claude/left_1915_batch/receipts/R6-P-fix.md
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before I started.)

## Decisions that are the user's

1. **`m=1.0` and `m=01` show nothing** (they are 1). The alternative is the resistors' test on
   the text itself, where only `1` is left out.
2. **The record is 5 units under the base line, not 2.5** (the measurement above).
3. **An attribute value that runs Tcl at the draw** (top of this receipt, 1): leave the door
   as the library has it, or close it for all evaluated texts.
4. **The unbalanced brace** (top of this receipt, 2): accept it as the resistors have it, or
   have the editor say something (a change in the engine that reaches every library).
5. **The npn's own symbol view shows the expression as a line of code**, and its zoom-to-fit
   is about 3.9 times smaller (the reader: 0.121 units per pixel before, 0.475 after), as the
   resistors' view already is (0.380); the insert dialog's preview fits the same way (read,
   not measured). The user's to accept; the symbol was not changed for it.
6. **Other spellings**: `1.`, `1.00` and ` 1 ` are hidden too; `+1` and `1e0` show as typed
   (the reader's L6; part of decision 1).
7. **The pnp.** Unchanged. The same record in place of its `T {m=@m} 22.5 2.5 0 0 0.2 0.2 {}`
   would show nothing at 1 (its template carries `m=1` too, row MS1), so every sheet with a pnp
   would lose its `m=1`, and it would cost the same per redraw and bring the same two consequences (top of this receipt). It
   takes: that one record, row MS6's pnp line and row MS3's, and the proof of
   `sky-npn-multiplier`. Not measured on the pnp itself.

## What changed that nobody asked for

- The instance's box: at `m=1` the npn's box ends where the model name ends (it was longer
  by ` m=1`); with a long value it now reaches left past the base pin (`logs/probeE.log`).
  A zoom-to-fit of a sheet can differ by that (the reader, 200 npn: 2.094 before, 2.040 after).
- `m=1.0` and `m=01` are hidden (decision 1).

## Neighbouring states tried

Flipped and the six turned orientations (pictures, MS11 to MS14); 1366x768 (the form: its OK
button's lower edge is at y=865 of 768 there, as in the fifth round's log, y=853: the button is
below the screen; older than this item, NOT cured, see `logs/userform_uf768.out`); an older
sheet (the bench as it is: no multiplier shown; a sheet with `m=4` saved shows it in the new
place); undo; SVG, PNG, PostScript. Not tried: a second window, an npn inside a block one
level down, a sheet while a run is under way.

## Left

- The three open points the evaluated text brings (Open 3, 4, 5 of the issue file): the
  user's.
- The OP annotation against the new place: not measured.
- PDF text not read back; an older release not measured.
- The 224 cases are by boxes; by pixels only the set of row MS14.
- The user's look on their own screen.
