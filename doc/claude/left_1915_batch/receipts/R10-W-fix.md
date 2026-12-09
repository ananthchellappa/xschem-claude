# R10-W: the Campaign Results window: above the form after a point that ran; painted anew in every session window after `Run Campaign`; the short form in front of the reason at `Recreate`; the way-home words come down (issues 2087 to 2090)

Item W of the tenth round. Four cards of `/home/analog/gbs15/R10/chosen10.md`, one issue each; all four numbers
are used. Base `70c93099c`, a linked worktree `/home/analog/g10w`, nothing committed. Probes, logs and pictures:
`/home/analog/gbs15/R10/W/` (`logs/` the suites, `reh/` the cards run as typed, `pre_src/` and `p1/xschem` the
code before).

## Procs and C functions changed or added (full names)

(The last state, after the repair pass and the last pass.)

`src/ase_window.tcl`, CHANGED:
- `ase::ui::campres_rerun` (2087: its last statement puts Campaign Results back above the form, through
  `ase::ui::campres_above_form`; 2090: the press notes the schematic window, two places)
- `ase::ui::camp_run` (2088: the other session windows' Campaign Results are painted when the campaign has ended;
  2090: the mark of the words in the form's note)
- `ase::ui::campaign_results` (2088, the last pass: a new optional argument, `{key {inplace 0}}`; with it the
  table is built into the window that is there instead of into a new toplevel)
- `ase::ui::campres_refresh` (2088, the last pass: its first arm, for a window with no table, asks for
  `inplace`)
- `ase::ui::campres_others_repaint` (a comment only: the repair pass's skip of a window with no table was taken
  out again in the last pass; its code is the base's)
- `ase::ui::do_netlist_recreate` (2089: the short way-home words in front of the reason; 2090: their mark)
- `ase::ui::campres_home_front` (2090: the mark of the words above the table)

`src/ase_window.tcl`, ADDED: `ase::ui::campres_above_form {key}` (2087, the repair pass); and for 2090
`ase::ui::home_here {}`, `ase::ui::home_at {key}`, `ase::ui::home_mark {key place home rest {here {}}}`,
`ase::ui::home_words_down {}`; the arrays `ase::ui::homewas` and `ase::ui::homeat`.

`src/actions.c`, CHANGED: `set_modify()` (2090: ONE statement where the window's title is written, the call of
`ase::ui::home_words_down`). `descend_schematic()` is NOT changed any more: the first cut's statement there was
taken out in the repair pass, the function is as at the base.

`src/startup_quiz_bank.tcl`: four questions added (`campres-above-form-after-point`,
`campaign-paints-other-windows`, `way-home-words-come-down` under the new topic `Campaign Results`;
`recreate-in-block-names-the-bench` under the new topic `ASE-L from inside a block`). No existing question is
made wrong (`test_startup_quiz` green).

`tests/`: four new suites and their shared fixture `tests/headless/campres_fixture_2087.tcl`; four lines in
`dcases` of `tests/run_regression.tcl`; one comment of `tests/headless/test_ase_rerun_point_bench_words_2018.tcl`
brought up to date (no row changed).

ONE argument list of an existing proc changed: `ase::ui::campaign_results {key {inplace 0}}` (an optional
argument at the end; no file of `tests/` or `src/` stands in for that proc or renames it, and every caller that
was there passes the key alone). No C function added.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify10_W.md`) and the rulings
(`/home/analog/gbs15/R10/rulings10_W.md`): points RP1 to RP5. The first cut is kept for the reds: its Tcl as
`/home/analog/gbs15/R10/W/p1_src`, its binary as `/home/analog/gbs15/R10/W/p2/xschem`. The reader's probes were
copied to `/home/analog/gbs15/R10/W/Wv_copy/` and turned into rows; nothing was changed in the reader's folder.
Everything above this section that the pass changed is rewritten to the last state (the list of procs, the
Cards, the Join section); the sections `What is built` to `Findings` are the first cut's record, and where the
pass turned something this section says so.

### RP1: another session's Campaign Results is painted in place, or not at all (TURNED in the last pass: a window with no table is painted in place too; see `## Last pass`, L2)

`ase::ui::campres_others_repaint` paints only a window that shows a table (`<Campaign Results>.tv` exists). **The
pick: a window with no table yet is LEFT ALONE** (the smaller of the two the ruling names): it could only get its
table by being built anew (`ase::ui::campres_refresh` goes through `ase::ui::campaign_results`, which makes the
window again), and a window made again comes to the front, takes the keyboard, is no longer minimized and lies
over the pressing window's form: what the reader measured. It goes on reading `no campaign has run` until it is
closed and opened again (issue 2088, Limits). **The same door at `Re-run Point` is cured by the same change**: it
is the same call (issue 1985's), and there the window was built anew before this round too.
Rows (the 2088 suite), red on the first cut (`logs/rpred_…2088.log`): **W2088-P7** (minimized: was `normal`
with a table, the stacking order and the keyboard changed; now `iconic`, no table, both as before), **W2088-P8**
(under the form: was given a table, restacked, given the keyboard; now its place, the others' order and the
keyboard as before; closed and opened again it shows the file's rows), **W2088-P9** (the same at `Re-run Point`:
was built anew, above the form, with the keyboard). Kept: P1 to P5 green (a table is painted, another run
directory untouched, a closed window not read).

### RP2: above THE FORM, not in front of every window (Confirm W1d turned)

`ase::ui::campres_rerun` ends with the new `ase::ui::campres_above_form` instead of issue 2018's
`ase::ui::campres_reason_front`. **The way taken: the second of the ruling's two**: a plain raise, made only
while (1) the form is above Campaign Results, (2) the form covers a part of it, (3) no window but the form and
the session window lies above Campaign Results. **Why not `raise <Campaign Results> <form>`** (a restack just
above the form): no raise of ASE-L uses a restack relative to another window, and where a window manager does
not honour it the card's own case would silently show nothing; the plain raise is the one the press itself uses
and that the user has confirmed on their screen. What the pick costs: with another window brought in front
meanwhile, the form still covers the line above the table at the point's end until Campaign Results is clicked,
as before this issue (issue 2087, Limits).
Rows (the 2087 suite), red on the first cut (`logs/rpred_…2087.log`): **W2087-A6** (the reader's `p_key3.tcl`:
the sheet clicked while the point runs: was under Campaign Results afterwards with the pointer over Campaign
Results; now the sheet above both, the pointer over the sheet, the keyboard on the sheet), **W2087-A7** (the
reader's `p_key2.tcl`: side by side, the form clicked, then the sheet: the stacking order changed; now it is
the one of before the point's end; on a screen too small to put the two apart, 1366x768, the row prints
`skip:`). Kept: A1 and A2 green (Campaign Results above the form after a point that ran and after a stopped
one, the keyboard where it was), the form in front while the point runs. The press that ran no point (issue
2018) is not touched.

### RP3: a line given back after the window went down is the reason alone

`ase::ui::home_words_down` rewrites, for a mark of the line over the status bar, the text the records hold
(`doorwas` items 0 and 3, `statwas` item 3, `keptwhy` item 5) as the reason alone, whether or not the line is in
view at that moment; issue 1940's rule (`ase::ui::line_back`, `ase::ui::line_stands`) then gives back the reason.
No rule of the status bar is changed. Row **W2090-D8** (the reader's `p_rec.tcl` r4, with the product's own
`ase::ui::campres_selected`), red on the first cut: the line given back held the words.

### RP4: the words come down at every door, from ONE place

**ONE C function is changed: `set_modify()` (`src/actions.c`), one statement where the window's title is
written**, and the first cut's statement in `descend_schematic()` is taken out again (that function is as at
the base). Every door passes there: a sheet loaded with a title (`load_schematic()` forces the title: the way
down, the way up, the way into a symbol, File > `Open`, a typed `xschem load`) and the window or tab that
becomes current when another is closed. `ase::ui::home_words_down` no longer asks the current window alone: it
asks `xschem windows`, which names every open window with its NUMBER and the sheet it is on, so a window that is
gone is never read and a title written for ANOTHER window (a tab switch, an edit elsewhere) changes nothing.
Rows (the 2090 suite), red on the first cut (`logs/rpred_…2090.log`): **W2090-D9** (the way into the symbol:
the reader's s4), **W2090-D10** (another sheet loaded: s7), **W2090-D11** (the named tab closed: g2),
**W2090-D12** (the way up: the bench made a block of a sheet above, the window two levels down in `x1`, the trip
ends on the bench one level down, then the way up). Guards, green on the first cut too: **W2090-D13** (a
netlist made from the bench, whose walk through the block writes no title, and the SAME sheet loaded again
leave the words), W2090-D2 (a refused way down), W2090-D3 (a way down in another window, and the switch back).

**The guards of the new place, measured** (`/home/analog/gbs15/R10/W/p_guard.tcl`, after the reader's
`p_plain.tcl` and `p_down.tcl` s3; logs `logs/guard_new_gui.log`, `guard_new_nogui.log`, `guard_p2_gui.log`,
`guard_p2_nogui.log`): with NO ASE-L session at all the
proc is there (`hasproc 1`, both arms); the way down answers 1 and lands on `blk.sch`, the way up comes back, the
way into a symbol lands on `blk.sym`, a way down with nothing selected answers 0 and stays, `::errorInfo` is
untouched: the same on the repaired code and on the first cut. With the proc made to COUNT: a refused way down 0
calls, a quiet walk (`xschem descend 1 6`, back with `xschem go_back 2`) 0 calls, a netlist 0 calls, a way down 1
call, a way up 1 call (the first cut: 0 there); WITHOUT a display 0 calls at every one of them. With the proc
made to RAISE: the way down answers 1 and lands on `blk.sch`, the way up comes back, no background error. Time,
with a display: 100 rounds down and up 9.2 ms a round against 7.4 on the first cut, 300 changes of the modified
flag and back 0.86 ms each against 1.11; without a display, where neither build makes the call at all, 4.0 ms
against 3.1 and 0.21 against 0.22: the two builds differ by as much where nothing differs, at a load of 12 to
14, so no cost that can be measured. Nothing in the session log: the 2090 suite passes with `--logdir`, and the
proc calls `xschem windows` alone.

### RP5: rows and papers

- F6: row **W2088-P6** reads the selection of the other window's table after the repaint with the product's own
  proc (the fixture's stand-in renamed aside): the second row, selected before the campaign, is selected after.
- F5: the comment in `set_modify()` says what is so (the proc is there at every start and returns at its first
  test while no words stand); the first cut's comment in `descend_schematic()` went with its statement.
- Issue files 2087, 2088 and 2090 rewritten to the last state (2090's Limits lose the way up, the symbol, File >
  `Open` and the close; they keep the point that runs, the whole sentence of 1957/1983, a script's walk, and gain
  `Save as`). The questions `campres-above-form-after-point`, `campaign-paints-other-windows` and
  `way-home-words-come-down` follow (the first one's proof names `ase::ui::campres_above_form`).
- Cards: Look W1 (its sentence about 1920x1080), Confirm W1d (turned), Look W4 and Look W2 (worded to hold
  after item K's join), Look W4b (new: the way into the symbol), Defect O3 (new: the first cut's finding F3).
- The first cut's sentence "with ASE-L never opened: one `info procs`" (What changed that nobody asked for,
  point 4) is NOT so: the proc is there at every start. What is so now: at every title that is written with a
  display, one Tcl line is evaluated; the proc returns at its first test.
- The first cut's Gaps that the pass closed: the way up, the symbol, File > `Open`, the close (first point); a
  Campaign Results with no table at the repaint (fourth point: it is left alone now).

### What was run in the repair pass

One process tree at a time, each at `nice -n 15 ionice -c 3` after a read of the load (the wrapper `run.sh`
and `waitload.sh`: a wait sleeps 60 s). The build: `nice -n 15 make -C src`, serial, once (`make2.log`, the one
older warning).

- **Red on the first cut** (its Tcl `p1_src` and its binary `p2/xschem`; `logs/rpred_<suite>.log`): W2087-A6, A7;
  W2088-P7, P8, P9; W2090-D8, D9, D10, D12, D11. The 2089 suite is green there (no new row). Guards, green there
  too: W2088-P6, W2090-D13.
- **The four suites on the last state**: display arm at 1920x1080 9, 11, 8, 15 checks (`logs/rp3_mine_1920.log`);
  at 1366x768 8, 11, 8, 15 (`rp3_mine_1366.log`; W2087-A7 prints `skip:`: the screen is too small to put the two
  windows apart); with `--logdir` 9, 11, 8, 15 (`rp3_mine_logdir.log`); with `AUDIT_WM=none` 2, 9, 8, 15
  (`rp3_mine_nowm.log`: the 2087 suite's seven rows, W2088-P3 and W2088-P7 print `skip:`); `--nogui` 2, 2, 2, 2
  (`rp3_last_n.log`: each suite's one `skip:` line). All PASS. Two rows of the pass had to be made firm first:
  A6 now places the schematic window over Campaign Results itself (with `--logdir` the start gave it another
  place), A7 skips where Campaign Results does not fit beside the form.
- **The family** (`logs/rp_fam_d.log` display, `rp_fam_n.log` `--nogui`): 2018 15 / 2, 1983 20 / 2, 1946 38 / 18,
  1940 44 / 0, 1966 25 / 2, 1939 22 / 13, 1464 164 / 78, 1935 33 / 29, 1965 30 / 9, 1985 31 / 13, 1948 48 / 8,
  1933 10 / 2, 2016 12 / 8, 2017 9 / 7, 1957 29 / 24; `test_descend_doors_1228` 31 on its own arm (`--nogui`).
  **The fences**: `test_issue_stamp` 102 / 102, `test_home_isolation` 123 / 123, `test_startup_quiz` 590 / 505,
  `test_ase_saved_results_1705` 92 / 79, `test_registered_banner_1626` 10 / 10, `test_ase_simchoice_1395` 31 / 31,
  `test_fluid_capture_1817`, `test_no_untitled_litter` 21 / 21. Display 23 of 23, `--nogui` 24 of 24 PASS; the
  fences once more on the last state (`rp3_last_n.log`): PASS.
- **Because `set_modify()` is every window's**: three suites of tabs on the display arm,
  `test_close_window_restores_prev_tab` (4 checks), `test_last_tab_close_empties_undo_2002`,
  `test_full_tab_row_can_be_reached_2001`: PASS (`logs/rp3_tabs_d.log`). Without a display
  `test_close_window_restores_prev_tab` gives NORESULT, as item J's receipt records for the code before (its
  Defect O3): not this item's.
- **The session log**: `probe_o2.tcl` with a kept `--logdir` on the repaired code (`alog2/Xschem.log`): the same
  24 lines as on the first cut; no line names a repaint, a raise, `windows` or the words.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10w`: `terminators: 2 (want 2)`, `hcases: 339
  entries, last=headless/test_no_untitled_litter, dups=0`, `dcases: 285 entries, last=headless/test_no_untitled_litter,
  dups=0`, `quiz: complete=1 questions=308 dups=`. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
  problems)`.
- **Cards as typed at 1366x768 on the repaired code** (`reh/logs/`): Look W1 (`W1_1366.txt`: the form above while
  the point runs, Campaign Results above after it and after the stopped point, the line in view; also at
  1920x1080, `W1_1920.txt`), Confirm W1d (`W1d_1366.txt`: the schematic window clicked while the point runs is
  above Campaign Results and above the form afterwards, the keyboard on the sheet; under it the form still above
  Campaign Results), Look W4 (`W4_1366.txt`: the words, kept at the refused way down, down at the way down, the
  table's line after a click), Look W4b (`W4b_1366.txt`: Ctrl-y lands on `bandgap.sym`, the line above the table
  reads the reason alone). After each: nothing new in the tree, no autosave file there, the workarea removed.
- Waited on load in the pass: 8 minutes (eight waits of 60 s; `waited.txt` reads 540 s with the first cut's 60).


## Last pass

After the closing read (`/home/analog/gbs15/driver/verify10_W2.md`) and the rulings
(`/home/analog/gbs15/R10/rulings10_W2.md`): L1 to L4. The state before it is `snap_W2`; its Tcl is kept as
`/home/analog/gbs15/R10/W/p3_src` for the reds (the binary did not change in this pass: no C line was touched).

- **L2 is BUILT** (the only change in `src/`, three procs of `src/ase_window.tcl`): `ase::ui::campaign_results`
  takes an optional `inplace`; with it and the window there, what the window holds (its label, its `Close`) is
  destroyed and the table is built into the SAME toplevel; else `ase::ui::dialog_frame` as before (seven lines of
  code). `ase::ui::campres_refresh`'s first arm passes `1` (one line). `ase::ui::campres_others_repaint` loses the
  repair pass's `if {![winfo exists $ow.tv]} { continue }` (its code is the base's again). No new toplevel
  (`winfo id` of the window is the same before and after), no raise, no deiconify, no keyboard; the position is
  put back by the line `campres_refresh` already had. A window that would grow past the screen's edge is moved
  back in by the rule of every Campaign Results that grows (`ase::ui::campres_onscreen`: measured, an empty
  window at +855+916 on 1920x1080 stood at +855+319 with its table; in Limits).
- **Rows of the 2088 suite** (13 checks now), each red on `snap_W2`'s Tcl (`logs/lpred_2088.log`: P7, P8, P10,
  P9, P11 red, the other eight green): **W2088-P7** turned (minimized empty window: still `iconic`, the same
  window, the table in it, the order and the keyboard as before; brought back it shows the file's rows),
  **W2088-P8** turned (under the form: the same window with the file's rows, its place, the others' order, the
  keyboard as before), **W2088-P9** turned (`Re-run Point`: the same), **W2088-P10** new (the window painted in
  place: a row clicked is the selected row by the product's own proc, the line counts the points, a second
  campaign paints it again and keeps the selection, `Close` closes it), **W2088-P11** new (the pressing window's
  own empty Campaign Results: the same window, the table, its place, the keyboard).
- **L1**: the rows read the window's place through `place`: two reads 120 ms apart that agree, bounded at 5 s,
  `UNSETTLED` by name otherwise; and the window is put where it has room to grow before the read. **The 2088
  suite five times on the display arm, one at a time: 5 of 5 PASS** (`logs/lp_2088_five_1.log` to `_5.log`).
- **L3**: row **W2087-A8** (the reader's `p2_side.tcl`: side by side, ONLY the form clicked while the point
  runs: the stacking order after the point is the one of while it ran, the form still above). Green on the
  tree; **red with RP2's second test taken out** of `ase::ui::campres_above_form` in a scratch copy of `src`
  (`/home/analog/gbs15/R10/W/p4_src`, `logs/lpred_2087.log`: A8 alone red, A7 green there as the reader said).
  At 1366x768 A7 and A8 print one `skip:` (the two cannot be put apart).
- **L4**: issue 2088 (What it does now, The cause, Limits: the Limit about the empty window is gone); the
  question `campaign-paints-other-windows` (its last sentence); cards: Look W1 (a look on the user's own X
  server is owed), Look W2b (new: the empty window, run as typed), Confirm W4d (new: the place of RP4's one
  statement, with the reader's figures), Defect O4 (new: the reader's F5).
- **As typed at 1366x768** (`reh/logs/RA_1366.txt`, the case of the reader's section A): a second session window on `~/r10try_wa/run`, `Results…` pressed in its form before any campaign: its Campaign
  Results reads `No campaign has run in this bench's run directory yet.` at `370x112+0+0`. `Run Campaign` in the
  first window (2 of 2 ran). **The second window then reads `The run written 2026-12-09 13:00:53: 2 of 2 points
  ran, 0 failed.` over the rows `shard-0001 27 0 shard-0001/tb_bandgap_ase.raw` and `shard-0002 85 0
  shard-0002/tb_bandgap_ase.raw`** (Python's read of `index.tsv`: 2 points, exit code 0: 2), in the SAME X window
  (`0x00401eea` before and after), state `normal`, grown where it stood to `663x690+0+0`, at the same place in the
  stacking order (under the first session's windows, as before); the keyboard went from the form to the
  schematic window, the campaign's own routing, not to it. Its second row clicked: selected; its `Close`: gone.

### What was run in the last pass

One process tree at a time at `nice -n 15 ionice -c 3`, each start after a read of the load (`run.sh`,
`waitload.sh`; no wait was needed in this pass, `waited.txt` stands at 540 s). **One slip, said plainly**: one
run of the 2088 suite at 1366x768 (`logs/lp_2088_1366b.log`, about 10 s) was started by hand while the queued
runs of this pass were still going (the fences without a display): two process trees of mine side by side for
that time.

- The 2088 suite on its final text, display arm at 1920x1080, five times one after another: **13 checks, PASS,
  five of five** (`logs/lp2_2088_five_1.log` to `_5.log`; five more PASS on the text before the windows' place
  was moved to the screen's top edge, `lp_2088_five_*.log`); at 1366x768 13 PASS (`lp_2088_1366b.log`); `--nogui`
  2 PASS; `--logdir` 13 PASS; `AUDIT_WM=none` 11 PASS (P3 and P7 `skip:`).
- **Not PASS, once**: the 2088 suite at 1366x768 in the queued run (`logs/lp_four_1366.log`: `3 FAILED (10
  passed)`, rows P8, P9, P11, only "its place as before"): the rows had put the empty window at +40+40, where the
  window with its table does not fit a 768 screen and is moved up by the product's own rule (to +40+7,
  measured). The rows now put it at the screen's top edge; green at both sizes since.
- The 2087, 2089, 2090 suites: display arm at 1920x1080 10, 8, 15 PASS (`lp_rest_1920.log`); at 1366x768 8, 8, 15
  PASS (`lp_four_1366.log`; A7 and A8 `skip:`); `--nogui` 2, 2, 2 PASS; `--logdir` 10, 8, 15 PASS.
- Red: the 2088 suite on `snap_W2`'s Tcl (`logs/lpred_2088.log`): P7, P8, P10, P9, P11 red, 8 green; the 2087
  suite on the scratch copy without RP2's second test (`logs/lpred_2087.log`): A8 red, 9 green.
- `test_startup_quiz` (the bank changed: one sentence): display 590 PASS, `--nogui` 505 PASS; `test_issue_stamp`
  102, `test_registered_banner_1626` 10, `test_ase_saved_results_1705` 79 on `--nogui`: PASS.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10w`: `terminators: 2 (want 2)`, `hcases: 339
  entries, last=headless/test_no_untitled_litter, dups=0`, `dcases: 285 entries, last=headless/test_no_untitled_litter,
  dups=0`, `quiz: complete=1 questions=308 dups=`. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
  problems)`.
- Not run again in this pass: the family and the other fences (the change is in three procs of the Campaign
  Results window; the repair pass's runs of them stand).

## What is built

### "Today", measured first on the code before

On the suites' bench (the four suites run with `XSCHEM_SHAREDIR=/home/analog/gbs15/R10/W/pre_src` and
`XSCHEM=/home/analog/gbs15/R10/W/p1/xschem`, the Tcl and the binary of before; logs `red_<suite>.log`), and for
every card in the user's form (`reh/logs/W1pre_1366.txt`, `W1pre_1920.txt`, `W2pre_1366.txt`, `W3pre_1366.txt`,
`W4pre_1366.txt`: the user's start line on a scratch workarea, a copy of their settings and window places, a real
campaign of two points, the Tcl of before):

- **2087: the card's "Today" holds, narrower than the card says.** In the user's form at 1366x768 with one
  measurement in the table: before the press Campaign Results is above the form and covers its `Stop`; while the
  point runs the form is above and covers 29 of the 44 pixel rows of the line above the table; AFTER the point the
  form is still above, covers the line (9 of its 24 rows) and covers `Re-run Point` and `Close`. With NO
  measurement the table is narrower (663 wide at +679 against 786 at +556), Campaign Results does not reach the
  form's `Stop`, and the form never comes above it: nothing to cure (`reh/logs/W1n_1366.txt`, the card without
  its measurement). At 1920x1080 the user's window places leave `Stop` free with the
  measurement too: Campaign Results is above before, during and after, on the code before and after
  (`W1pre_1920.txt`, `W1_1920.txt`). So the cure shows at 1366x768 with a measurement column; elsewhere nothing
  changes.
- **2088: holds.** The other window's rows and line stayed those of the campaign before (rows P1, P3 red; in the
  user's form the second window still read `2 of 2 points ran, 0 failed.` with the time of the first campaign
  after two more campaigns in the first window).
- **2089: holds.** The line over the status bar read the reason alone (row N1 red; the same in the user's form).
- **2090: holds.** The words stood after the way down (rows D1, D7 red; the same in the user's form), and so did
  the same words in the form's note (D4 red).

### 2087: after a point that ran, Campaign Results comes back above the form

`ase::ui::campres_rerun` ends with `catch {ase::ui::campres_above_form $key}` (a plain raise of Campaign Results,
made only when the form is above it, covers a part of it and no window but the form and the session window lies
above it; the keyboard stays; a window not on the screen is left: the repair pass, RP2; the first cut called
issue 2018's `ase::ui::campres_reason_front`, which raised in front of every window). While the point runs
nothing is changed. In the user's form at 1366x768 after the change (`W1_1366.txt`): while the point
runs the form is above (its `Stop` live), after the point Campaign Results is above, no window over the line, the
line `The run written …: 2 of 2 points ran, 0 failed.` in view with `Re-run Point` and `Close`; the table's file
read by Python agrees (2 points, exit code 0: 2). After a stopped point the same, the line counting `1 stopped`.

### 2088: after `Run Campaign` every session window on that run directory paints its Campaign Results anew

`ase::ui::camp_run` notes the run directory before the campaign and calls `ase::ui::campres_others_repaint $key
$rdir` once when the campaign has ended (the call `Re-run Point` uses), before the arm of a campaign that raised.
In the user's form (`W2_1366.txt`): the second window's table reads `1 of 2 points ran, 1 failed.` with the row
`shard-0001 27 -1 -` after a campaign in the first window whose first point did not start; Python's read of
`index.tsv`: exit code 0: 1, another: 1. A minimized Campaign Results is painted and stays minimized.

### 2089: at `Recreate` the short form stands in front of the reason over the status bar

`ase::ui::do_netlist_recreate`: when `ase::netlist` raised and left a way-home sentence
(`::ase::left_above_failed`), the line and its record are `<short form> <reason>` (through `ase::ui::door_note`
and `ase::ui::door_refused` with `noted` and `keep`); the Command window gets the reason alone, as before. In the
user's form at 1366x768 (`W3_1366.txt`): `Status: Error` on red, the line on three text lines, in view, under no
window, `File > Save first (autosave file not writable): the schematic window is left on 'tb_bandgap.sch', not
back in 'x1'. ase: the run directory … cannot be written: make it writable, or set another in Setup > Run
Directory…`. THE CURE FOLLOWED right after, with the windows as the failure left them: the run directory made
writable, `Recreate` again: `ase: netlist written: …`, `Status: Ready`, no line. THE WAY OUT THE WORDS NAME FIRST,
followed on the suites' bench (row W2089-N6): File > Save on the bench with its autosave file still read-only
works, the way down is then made and takes the words off the line, and `Recreate` pressed again (the run
directory still read-only) comes home into the block and says the reason alone.

### 2090: the words come down when the schematic window is no longer on the sheet they name

The ONE call is in `set_modify()` (`src/actions.c`), where a window's title is written (the repair pass, RP4;
the first cut had it in `descend_schematic()` and told of a way down only): `ase::ui::home_words_down` is called
if that proc exists. The session marks each line that carries the words with the schematic window's NUMBER and
its sheet's NAME, read at the press (`ase::ui::home_at`, `ase::ui::home_mark`); `ase::ui::home_words_down` asks
`xschem windows` and rewrites a marked line as the reason alone when the window of that number is on another
sheet or is gone, and the line still reads what was put there. Three lines
carry the words and all three are served: above the table, the Campaign form's note, the line over the status
bar at `Recreate`. In the user's form at 1366x768 (`W4_1366.txt`): the words above the table after the press; a
way down refused (the autosave file read-only) leaves them; with the file writable and Ctrl-x into `x1` the line
reads the reason alone; a click on point 2 gives the table's own line. `W3_1366.txt` step 5: the same for the
line over the status bar.

### The rows, and how each was seen red

Each suite was run on the display arm with the Tcl AND the binary of before (`red_<suite>.log`); the 2090 suite
also with the new Tcl and the binary of before (`redC_…2090.log`), which shows that the C call is what turns it.

| row | on the code before | now |
|---|---|---|
| W2087-A1 | red: after the point `Results above the form` 0, `.ase4.camp` over the line | green |
| W2087-A2 (after a stop) | red (`logs/red2_2087.log`): the form above after the stop | green |
| W2087-A3, A4, A5 | green (guards: minimized windows stay so; a later raise is kept) | green |
| W2088-P1, P3 | red: the second window's rows are not the file's, its line unchanged | green |
| W2088-P2, P4, P5 | green (guards: another run directory; a closed window; a session closed meanwhile) | green |
| W2089-N1 | red: the line is the reason alone | green |
| W2089-N6 (the first way out followed) | red (`logs/red2_2089.log`): no words stood, so none came down | green |
| W2089-N2 to N5 | green (guards) | green |
| W2090-D1, D7, D4, D5 | red (D5 also for want of 2089); with the new Tcl and the binary of before: D1, D7, D4, D5 red | green |
| W2090-D2, D3, D6 | green (guards: a refused way down, another window, the click) | green |

No row needs a quiet machine: every wait is a bounded poll
(`t_until`, `cr_when_sim`, whose record is made when its script starts). The rows that need a window manager print
`skip:` when none is live (`cr_wm` asks the root window): the 2087 suite's five rows (the stacking order) and row
W2088-P3 (a minimized window). Run once with `AUDIT_WM=none` (`logs/mine_nowm.log`, `mine_nowm2.log`): the 2087
suite skips and passes, the 2088 suite passes with P3 skipped (it was red there before the skip was added), the
2089 and 2090 suites pass as they are.

### States beside the item that were driven, and what each did

- A second session window on the same run directory: 2088 rows P1 to P5; 2089 row N5 (nothing of the line);
  2018 row B6 still green (nothing of the words).
- A session window on another run directory: row P2 (its table and its file untouched).
- A session window closed while a campaign runs: row P5; closed while a mark of the words stands, then a way
  down: `probe_o2.tcl` (b) (no error, the mark spent).
- Minimized windows: rows A3, A4, P3.
- A way down that is refused; a way down in another schematic window: rows D2, D3.
- The run directory read-only; the point's folder read-only; the autosave file read-only: the roads of the rows.
- No display: the four suites print `skip:` and pass; `ase::ui::home_at` is under `catch`; the C call asks
  `has_x`.
- The action log on (`--logdir`): see "What was run".
- NOT driven: a way down made while a point runs; the autosave switched off; a campaign of another xschem on the
  same run directory.

### What changed that nobody asked for

1. After a point that was STOPPED Campaign Results comes above the form too (Confirm W1c).
2. The words come down in the Campaign form's note and over the status bar at `Recreate` too (Confirm W4c).
3. (TURNED in the repair pass, RP2: Campaign Results now comes back above the form only; the first cut brought
   it in front of every window: `probe_third.tcl`, `reh/logs/cut1/W1d_1366.txt`.)
4. `set_modify()` evaluates one Tcl line at every window title that is written with a display (the first cut:
   `descend_schematic()`, at every titled way down); the proc is there at every start and returns at its first
   test while no words stand.
5. Nothing else: the status word, the Command window's lines and the session log are as before at all four doors
   (2089 row N1 counts what the Command window was told).

### Tip-of-the-day questions

`campres-above-form-after-point` (2087), `campaign-paints-other-windows` (2088, a false statement),
`way-home-words-come-down` (2090): topic `Campaign Results` (new, three questions).
`recreate-in-block-names-the-bench` (2089): topic `ASE-L from inside a block` (new, one question). At their cap of
six in the bank as it stands in this copy, so not used: `ASE-L netlist`, `ASE-L campaigns`, `ASE-L during a
campaign`, `A campaign under way`, `ASE-L window`, `ASE-L forms`, `ASE-L`, `ASE-L run checks`, `Hierarchy`;
`ASE-L Re-run Point` and `ASE-L run directory` hold five each and were left for the items that own them.

### What was run (one process tree at a time, `nice -n 15 ionice -c 3`, `env -u DISPLAY AUDIT_DISPLAY=private`; `/home/analog/gbs15/R10/W/run.sh`, logs in `logs/`)

Display arm (private Xvfb, 1920x1080, openbox; `logs/fam_d1.log`): the four suites of this item PASS (2087: 7
checks, 2088: 7, 2089: 7, 2090: 9); the family PASS: `test_ase_rerun_point_bench_words_2018` 15,
`test_ase_way_home_three_doors_1983` 20, `test_ase_campaign_stop_and_front_1946` 38,
`test_ase_campaign_form_follows_1940` 44, `test_ase_campaign_form_and_close_1966` 25,
`test_ase_campaign_while_running_1939` 22, `test_ase_campaign_gui_1464` 164,
`test_ase_netlist_in_block_unsaved_1935` 33, and beside the brief's list `test_ase_campaign_stop_entries_1965` 30,
`test_ase_campaign_rerun_running_dash_1985` 31, `test_ase_status_bar_says_it_1948` 48,
`test_ase_recreate_own_window_1933` 10, `test_ase_rerun_point_empty_folder_2016` 12,
`test_ase_rerun_point_keeps_rows_2017` 9, `test_ase_way_home_is_asked_1957` 29; the fences PASS:
`test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz` 590, `test_ase_saved_results_1705` 92,
`test_registered_banner_1626` 10, `test_ase_simchoice_1395` 31, `test_fluid_capture_1817`,
`test_no_untitled_litter` 21, `test_suite_watchdog_1403` 40. **One FAIL on this arm, not of this item**:
`test_descend_doors_1228` (`1 FAILED (0 passed)`, `OVERALL: notok`): it is a suite of the arm without a display
(registered in `hcases` only) and fails the same way with the Tcl and the binary of before
(`logs/pre_descend_doors.log`, `logs/new_descend_doors.log`); on its own arm it passes (31 checks).

The arm without a display (`--nogui`; `logs/fam_n1.log`): 29 of 29 PASS. The four suites of this item print their
`skip:` line and pass (2 checks each: the fixture's own). The family: 2018 2, 1983 2, 1946 18, 1940 0, 1966 2,
1939 13, 1464 78, 1935 29, 1965 9, 1985 13, 1948 8, 1933 2, 2016 8, 2017 7, 1957 24, `test_descend_doors_1228`
31; the fences: `test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz` 505,
`test_ase_saved_results_1705` 79, `test_registered_banner_1626` 10, `test_ase_simchoice_1395` 31,
`test_fluid_capture_1817`, `test_no_untitled_litter` 21, `test_suite_watchdog_1403` 40.

The four suites of this item also at 1366x768 (`AUDIT_SCREEN=1366x768x24`, `logs/mine_1366.log`): 7, 7, 7, 9,
PASS; and with the action log on (`tests/headless/run_suites.sh --logdir`, `logs/mine_logdir.log`): 7, 7, 7, 9,
PASS. The 2088 suite once more in every form after row P3 got its `skip:` (`logs/s2088_d3.log`, `s2088_l3.log`,
`s2088_s3.log`, `s2088_n3.log`): 7, 7, 7 and 2, PASS. The 2089 suite once more in every form after row N6 was
added (`logs/s2089_d3.log`, `s2089_s3.log` at 1366x768, `s2089_l3.log` with `--logdir`, `s2089_n3.log` without a
display, `s2089_w3.log` with no window manager): 8, 8, 8, 2 and 8, PASS; the counts of 7 above are of the suite
before that row. **What the doors write to the action log**: nothing. `probe_o2.tcl` was run with a kept `--logdir`
(`alog/Xschem.log`): for the presses and the ways down it holds the lines it held before (`xschem descend -inst
x1`, the trip's `xschem go_back 0` and `xschem netlist …`, the sentences as `#!` lines) and no line of a repaint,
a raise or of words that came down.

**The last state** (after the last edit of a suite, a question or a paper; `logs/last_d.log`, `logs/last_n.log`):
display arm, the four suites 7, 7, 8, 9 and `test_ase_rerun_point_bench_words_2018` 15,
`test_ase_way_home_three_doors_1983` 20: 6 of 6 PASS; without a display, the four suites (2 each) and the fences
`test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz` 505, `test_ase_saved_results_1705` 79,
`test_registered_banner_1626` 10, `test_ase_simchoice_1395` 31, `test_fluid_capture_1817`,
`test_no_untitled_litter` 21: 12 of 12 PASS.

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10w`: `terminators: 2 (want 2)`, `hcases: 339
entries, last=headless/test_no_untitled_litter, dups=0`, `dcases: 285 entries, last=headless/test_no_untitled_litter,
dups=0`, `quiz: complete=1 questions=308 dups=`. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`. The build: `nice -n 15 make -C src`, serial, once (one older warning in `add_ext()`, not of this
change).

Waited on load: 6 minutes (five waits of 60 s from 10:35 to 10:40, load 14.8 to 21.9, and one at 11:14;
`waits.log`, `waited.txt`). One run was
started at a load of 15.49 before the wrapper held the guard (see Gaps). One run of mine hung and was ended by
its pid (the binary of before started without its share folder: finding F3); one ran into its `timeout 400` (row
W2090-D3 in its first form asked the `already open` box).

### Files changed (`git status --short`)

```
 M src/actions.c
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_rerun_point_bench_words_2018.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2087-campaign-results-comes-back-above-the-campaign-form-after-a-point-that-ran.md
?? doc/claude/issues/2088-after-run-campaign-every-session-window-on-the-run-directory-paints-its-campaign-results-anew.md
?? doc/claude/issues/2089-netlist-recreate-from-inside-a-block-names-the-bench-in-front-of-the-reason.md
?? doc/claude/issues/2090-the-way-home-words-come-down-when-the-schematic-window-is-taken-back-down.md
?? doc/claude/left_1915_batch/receipts/R10-W-fix.md
?? tests/headless/campres_fixture_2087.tcl
?? tests/headless/test_ase_campres_above_form_after_point_2087.tcl
?? tests/headless/test_ase_campres_other_window_after_campaign_2088.tcl
?? tests/headless/test_ase_recreate_names_the_bench_2089.tcl
?? tests/headless/test_ase_way_home_words_come_down_2090.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this item and is not its file.)


## Gaps I know of

- (CLOSED in the repair pass, RP4: the way up, the way into a symbol, File > `Open` and the close of a tab now
  take the words down.) Not driven: the close of a schematic window that is a window of its own, not a tab; a
  typed `xschem load` as against File > `Open` (the row loads by the command).
- 2090, while a point runs: the short form in front of the point's line and the whole sentence over the status bar
  are not taken down by a way down made meanwhile (they go when the point ends). Not driven.
- 2090: a script's walk that goes down in a titled form and comes back up takes the words down although the
  window ends on the bench (the Command window keeps the sentence). Not driven.
- 2088 paints at the campaign's END, not through its points. (A Campaign Results with no table yet gets it in
  place since the last pass, L2.)
- 2087 raises once, when the point ends.
- "Today" in the user's form was driven with the Tcl of before and the NEW binary (the C call is inert without
  its proc); the binary of before was driven on the suites' bench (the red rows).
- Cards W2, W3 and W4 were run as typed at 1366x768 only (W1 at both sizes); the four suites run at 1920x1080 and
  at 1366x768.
- Card W2 opens the second session window by a command typed in the Command window; the Library Manager's road
  to the same view was not driven.
- One run of mine (the 2090 suite with the binary of before) was started at a load of 15.49, before my wrapper
  held the guard; every later run waited.
- `doc/claude/TEST_LESSONS.md` was not written to (several items meet in that file). The lesson of this item: a
  `xschem new_schematic create_window {} <file>` on a file that another window of the suite shows waits in the
  `already open` box until the watchdog; give the second window a file of its own (row W2090-D3 does).

## Findings

### F1 (LOW, older, not built): a second Campaign Results comes up exactly where the first one lies

Card `Defect O1`. `reh/logs/W2_1366.txt`: both at `663x690+679+0`.

### F2 (LOW, older, not built): the WHOLE way-home sentence over the status bar outlives a way down by hand

Card `Defect O2` (run as typed, `reh/logs/O2_1366.txt`); on the suites' bench `probe_o2.tcl` (a), log
`logs/probe_o2.log`. The sentence of issues 1957 and 1983 (`ase: this
window is left on 'bench.sch', above the sheet you were on ...`) after a `Recreate` that wrote its netlist stands
on after the window was taken back down, until the next change of the status.

### F3 (LOW, older, beside the item; card `Defect O3`): xschem started from a copy of its binary with no share folder waits instead of ending

`XSCHEM=<a copy of src/xschem in another folder>` without `XSCHEM_SHAREDIR`: it prints `Tcl_AppInit() err 4: cannot
find /usr/local/share/xschem/xschem.tcl` and then waits until the launcher's `timeout` (seen once by my own
mistake; the process was ended by its pid). A suite driver with no timeout would wait without end.

## What the driver must decide

1. **Confirm W1c**: Campaign Results comes above the form after a STOPPED point too (the other way: one test of
   the status in `ase::ui::campres_rerun`). **Confirm W1d** (turned by the ruling): above the form only; a
   window the user brought in front stays there, and the form then still covers the line until Campaign Results
   is clicked.
2. **Confirm W4c**: the words come down in the form's note and over the status bar at `Recreate` too.
3. (Ruled and built in the repair pass: the words come down at every door, from one statement in
   `set_modify()`.) (A Campaign Results with no table yet: ruled and built in the last pass, in place.)
4. **After the join with K the cards' sentences change**: K shortens the reason of a point that did not start
   (`the point's folder … cannot be written: make it writable`); steps 7 of Look W4 and 8 of Look W2 and the
   sentence quoted in issue 2090 name today's words of this copy (`the run directory …/shard-0001 cannot be
   written: make it writable, or set another in Setup > Run Directory…`). The rows match on `did not start` and
   on `$HOMEWORDS $REASON` built from the product's own line, so they hold either way.
   **Done at the join J_KW** (`R10-JOIN-JK.md`): steps 8 of Look W2 and 7 and 9 of Look W4 were read against
   what the merged code prints and now quote the whole sentence; nothing they said before was untrue of it.
   Issue 2090's own quotation ends in `...` and holds.

## Cards

Steps as the user types them. Every card works in a scratch workarea `~/r10try_wa` that it makes anew: no file of
the tree is edited or saved, the run directory is `~/r10try_wa/run`, the netlist folder `~/r10try_wa/netlist`,
nothing is written into `~/.xschem/simulations`, and `~/.xschem` gets only the window's place (`geometry`, as after
any start). Menus are named by their labels. The keys, pressed in the copy of the user's settings: Delete removes
the selected device, Ctrl-x goes down into the selected block. A point of the bandgap bench takes about 11
seconds here, a `Run Campaign` of two points about 25.

EVERY CARD WAS RUN AS TYPED, off screen, at 1366x768 under openbox: its terminal lines verbatim in a throwaway HOME
that is a copy of the user's settings (the Tip of the day on, `set num_threads=2`), its steps pressed in that order
(`/home/analog/gbs15/R10/W/reh/typed.sh`, the lines `reh/lines_wa.txt`, the steps `reh/cards.tcl` over item K's
helper library, read only; one start per card). Records in `reh/logs/`: Look W1 `W1_1366.txt` (also at 1920x1080,
`W1_1920.txt`, and without its measurement, `W1n_1366.txt`), Confirm W1c the same record (its steps 2 to 7),
Confirm W1d `W1d_1366.txt`, Look W2 and Defect O1 `W2_1366.txt`, Look W3 and Confirm W4c `W3_1366.txt`, Look W4
`W4_1366.txt`, Look W4b `W4b_1366.txt`, Look W2b `RA_1366.txt` (the last pass), Defect O2 `O2_1366.txt`. Confirm W4d has
nothing to run; Defect O4 was NOT run as typed (the second reader's probe is its measurement). Look W1, Confirm W1d, Look W4 and Look W4b were
run as typed on the repaired code (the repair pass; the first cut's records of those are kept as
`reh/logs/cut1/`); Look W2, Look W3, Confirm W4c, the two Defect cards O1 and O2 keep their first-cut records
(their doors were not changed for a window that shows a table; rows W2088-P1 to P9 and W2089-N1 to N6 are green
on the repaired code); Defect O3 was not run as typed. The "Before" of the four Look cards was run the same way with the Tcl of
before (`XSCHEM_SHAREDIR=/home/analog/gbs15/R10/W/pre_src`): `W1pre_1366.txt`, `W1pre_1920.txt`,
`W2pre_1366.txt`, `W3pre_1366.txt`, `W4pre_1366.txt`. What a card says is seen is what its record holds; each
record ends with what the run left (nothing new in the tree, no autosave file there, `~/.xschem` with `geometry`
alone, no `~/.xschem/simulations`, the workarea removed). Three things a hand does differently: a button of a
window that lies under another was pressed by its event, where a hand first clicks that window (the cards say
so); "another terminal" was a shell command run by the script; and "click the Campaign form" / "click the
schematic window" was a raise of that window (under a window manager a click does the same).

### Look W1: after a point that ran, Campaign Results is in front of the Campaign form (issue 2087)

What it does now: while a point runs again the form is in front where Campaign Results would cover its `Stop`;
when the point has ended Campaign Results comes back in front and the line above the table is in view. Before:
the form stayed in front and covered that line, `Re-run Point` and `Close` until Campaign Results was clicked.
This shows at 1366x768 with a measurement in the table; at 1920x1080 your window places leave `Stop` free, the
form does not come in front at the press, and nothing differs, before or after. Campaign Results is put back
above THE FORM only: a window you bring in front while the point runs stays in front (Confirm W1d).
**A look on your own X server is owed for this card**: the product decides from the order in which the windows
lie over each other as the toolkit reports it (`wm stackorder`); off screen under openbox that order is the true
one, and if your Windows X server reports another, step 7 silently does not happen (the form stays in front, as
before this issue). Only your screen can show which.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Outputs > `Measurements…`. Press `Add`: `Name:` `vbg`; `Kind:` `Average`; `Analysis:` the entry that starts
   with `tran1`; `Signal:` `v(vbg)`; `OK`.
5. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`. Campaign Results lies over the
   right part of the form, its `Stop` included.
6. In Campaign Results click the first row and press `Re-run Point`. While the point runs (about 11 seconds):
   `Status: Running`; the Campaign form is in front of Campaign Results, its `Stop` can be pressed, and the line
   above the table (`Point 1 of 2 is being run again; ...`) is partly under the form.
7. When the point has ended: `Status: Ready` on green; Campaign Results is in front of the form; the line above
   the table reads `The run written …: 2 of 2 points ran, 0 failed.`, in view with `Re-run Point` and `Close`.
   Before: the form was still in front and covered them.
8. Click the Campaign form: it is in front again and stays there.
9. To leave: File > `Quit Xschem`; the box `Save State?` asks about the session: press `No`. Then in the second
   terminal: `cd` and `rm -r ~/r10try_wa`.

### Confirm W1c: after a point that was STOPPED, Campaign Results comes in front of the form too

The card said "after a point that ran". Built for every end of a point that ran, stopped ones included: no `Stop`
is live after either. Its cost: the `Stop` you have just pressed in the form is under Campaign Results where the
two overlap, until the form is clicked. The other way: leave the form in front after a stop.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Outputs > `Measurements…`. Press `Add`: `Name:` `vbg`; `Kind:` `Average`; `Analysis:` the entry that starts
   with `tran1`; `Signal:` `v(vbg)`; `OK`.
5. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`. Campaign Results lies over the
   right part of the form, its `Stop` included.
6. In Campaign Results click the first row, press `Re-run Point` and wait until the point has ended
   (`Status: Ready`). Click the Campaign form, then Campaign Results.
7. Click the second row, press `Re-run Point`, and while the point runs press `Stop` in the Campaign form (it
   is in front then).
8. After the stop: Campaign Results is in front of the form; the line above the table reads `The run written …:
   1 of 2 points ran, 0 failed, 1 stopped while it ran (shown as -).`; the form's own line reads `stopped after 1
   of 2 — 0 failed, 1 stopped` (under Campaign Results where the two overlap). Before: the form stayed in front
   and covered the line.
9. To leave: File > `Quit Xschem`; the box `Save State?` asks about the session: press `No`. Then in the second
   terminal: `cd` and `rm -r ~/r10try_wa`.

### Confirm W1d: when the point ends, Campaign Results comes back just above the form; a window you brought in front stays there

Built (it turned in the repair pass): Campaign Results is raised only when that moves nothing but the two: the
form is above it, covers a part of it, and no other window than the form and the ASE-L window lies above it. A
window you brought in front while the point ran (the schematic window, to go on working) stays in front, with
the pointer's place on the sheet and the keyboard as they are; the form then still covers the line above the
table until you click Campaign Results. The other option: Campaign Results in front of every window when the
point ends.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Outputs > `Measurements…`. Press `Add`: `Name:` `vbg`; `Kind:` `Average`; `Analysis:` the entry that starts
   with `tran1`; `Signal:` `v(vbg)`; `OK`.
5. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`. Campaign Results lies over the
   right part of the form, its `Stop` included.
6. In Campaign Results click the first row and press `Re-run Point`. While the point runs, click the schematic
   window: it comes in front of the form and of Campaign Results.
7. When the point has ended: the schematic window is still in front of both; under it the form is still above
   Campaign Results (click Campaign Results to read the line above the table: `The run written …: 2 of 2 points
   ran, 0 failed.`).
8. To leave: File > `Quit Xschem`; the box `Save State?` asks about the session: press `No`. Then in the second
   terminal: `cd` and `rm -r ~/r10try_wa`.

### Look W2: after `Run Campaign`, the Campaign Results of a second session window shows the new table (issue 2088)

What it does now: every session window on that run directory paints its Campaign Results anew when a campaign has
ended. Before: the other window kept the table and the count of the campaign before.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`.
5. A second session window on the same bench: in the Command window type
   `ase::open_state sky130_tests_ase tb_bandgap ngspice_state1` and press Return (the Library Manager opens the
   same view; the rehearsal typed the command). A second ASE-L window comes up, titled `Analog Sim Environment
   tb_bandgap`. In IT: Setup > `Run Directory…`, type `~/r10try_wa/run`, `OK`; Simulation > `Campaign…`, press
   `Results…`: its Campaign Results shows the same two rows and `... 2 of 2 points ran, 0 failed.` (It comes up
   where the first one lies: drag it aside.)
6. In another terminal: `cd ~/r10try_wa/run/campaign` and `chmod a-w shard-0001`.
7. In the FIRST window's Campaign form press `Run Campaign` and wait for `2 of 2 done — 1 ran, 1 failed`.
8. The SECOND window's Campaign Results now reads `The run written …: 1 of 2 points ran, 1 failed.` and its first
   row `shard-0001 27 -1 -` (the file `~/r10try_wa/run/campaign/index.tsv` holds that row: read by a script of
   its own, one point with exit code 0 and one with another). Before: it still read `2 of 2 points ran, 0
   failed.` The second window's status word is as it was (`Status: Ready`). The first window's own line above
   the table says why the point did not start:
   `ase: point shard-0001 of the campaign did not start: the point's folder /home/<you>/r10try_wa/run/campaign/shard-0001 cannot be written: make it writable`
   (the words of the merged code, the join J_KW: `ase:` once, one cure; row W2088-P1 prints that line, rows
   W2087-A9 and W2090-D14 read it word for word).
9. In another terminal: `cd ~/r10try_wa/run/campaign` and `chmod u+w shard-0001`. Minimize the second window's
   Campaign Results; in the first window's form press `Run Campaign` again and wait for `2 of 2 done — 2 ran,
   0 failed`. The second Campaign Results is still minimized; brought back, it reads `... 2 of 2 points ran, 0
   failed.` with both rows filled.
10. To leave: File > `Quit Xschem`; a box `Save State?` asks about each of the two sessions: press `No` in both.
    Then in the second terminal: `cd` and `rm -r ~/r10try_wa`.

### Look W2b: a second window's EMPTY Campaign Results gets its table where it stands (issue 2088)

What it does now: a Campaign Results that was opened before any campaign ran in the run directory reads `No
campaign has run in this bench's run directory yet.`; when a campaign has run in another session window on that
run directory, the table is built into that same window: it is not raised, keeps its place and does not take
the keyboard. Before: it went on reading that sentence (and at `Re-run Point` it was made anew, in front, with
the keyboard).

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. A second session window on the same bench: in the Command window type
   `ase::open_state sky130_tests_ase tb_bandgap ngspice_state1` and press Return. In the second ASE-L window:
   Setup > `Run Directory…`, type `~/r10try_wa/run`, `OK`; Simulation > `Campaign…`, press `Results…`: a small
   Campaign Results comes up that reads `No campaign has run in this bench's run directory yet.`
5. In the FIRST ASE-L window: Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type
   `27 85`; `OK`. Press `Run Campaign` and wait for `2 of 2 done — 2 ran, 0 failed`.
6. The second window's Campaign Results, where it stood (drag the other windows aside if they lie over it), now
   shows the table: `The run written …: 2 of 2 points ran, 0 failed.` and the rows `shard-0001 27 0 …` and
   `shard-0002 85 0 …`. It did not come to the front and did not take the keyboard.
7. Click it, click its second row (the row is selected), press its `Close`: it closes.
8. To leave: File > `Quit Xschem`; a box `Save State?` asks about each of the two sessions: press `No` in both.
   Then in the second terminal: `cd` and `rm -r ~/r10try_wa`.

### Look W3: Netlist > `Recreate` from inside a block says where the schematic window was left (issue 2089)

What it does now: when the trip for the netlist leaves the schematic window on the bench and the netlist cannot be
written, the line over the status bar of the ASE-L window starts with the short way-home words and then gives the
reason. Before: the reason alone.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. In the schematic window click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.
   Click the block `x1` and press Ctrl-x: the block opens (`bandgap.sch (read-only)`).
5. In another terminal: `cd ~/r10try_wa` and
   `chmod a-w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch` and `chmod a-w run`.
6. In the ASE-L window: Simulation > Netlist > `Recreate`. The ASE-L window reads `Status: Error` on red and,
   over its status bar, on three lines: `File > Save first (autosave file not writable): the schematic window is
   left on 'tb_bandgap.sch', not back in 'x1'. ase: the run directory /home/<you>/r10try_wa/run cannot be
   written: make it writable, or set another in Setup > Run Directory…`. The schematic window is on
   `tb_bandgap.sch*` with your edit. Before: the line read from `ase: the run directory` on.
7. In another terminal: `cd ~/r10try_wa` and
   `chmod u+w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`. In the schematic
   window click `x1` and press Ctrl-x: the block opens, and the line over the status bar of the ASE-L window
   (click that window to see it: the schematic window is in front now) reads the reason alone, from `ase: the
   run directory` on (issue 2090).
8. In another terminal: `cd ~/r10try_wa` and `chmod u+w run`. Simulation > Netlist > `Recreate` again: the
   netlist is written (`~/r10try_wa/run/tb_bandgap.spice`), `Status: Ready`, no line over the status bar; the
   schematic window is in the block again.
9. To leave: File > `Quit Xschem`; `No` at `Ask Save` (the bench's edit) and `No` at `Save State?`. Then in
   the second terminal: `cd` and `rm -r ~/r10try_wa`.

### Look W4: the way-home words above the table come down when you take the window back down (issue 2090)

What it does now: the words `the schematic window is left on 'tb_bandgap.sch', not back in 'x1'.` leave the line
above the table when the schematic window goes down into the block; the reason stays. Before: they stood until a
point was clicked.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`.
5. In the schematic window click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.
   Click the block `x1` and press Ctrl-x: the block opens.
6. In another terminal: `cd ~/r10try_wa` and
   `chmod a-w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch` and
   `chmod a-w run/campaign/shard-0001`.
7. Click Campaign Results (the schematic window lies over it), click the first row and press `Re-run Point`. The
   point does not start: `Status: Error` on red, and the line above the table reads `File > Save first (autosave
   file not writable): the schematic window is left on 'tb_bandgap.sch', not back in 'x1'.` and then the reason:
   `ase: point shard-0001 of the campaign did not start: the point's folder /home/<you>/r10try_wa/run/campaign/shard-0001 cannot be written: make it writable`
   (the words of the merged code, the join J_KW: `ase:` once, one cure and no `or set another in Setup > Run
   Directory…`; row W2090-D14 reads the whole line word for word on the suites' bench).
   The schematic window is on `tb_bandgap.sch*`.
8. In the schematic window click `x1` and press Ctrl-x: the way down is refused (the autosave file is still
   read-only), the window stays on `tb_bandgap.sch*`, and the line above the table (click Campaign Results to
   see it) still holds the words.
9. In another terminal: `cd ~/r10try_wa` and
   `chmod u+w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`. In the schematic
   window click `x1` and press Ctrl-x: the block opens. Click Campaign Results: the line above the table now
   reads the reason alone, from `ase: point shard-0001 of the campaign did not start` on to `make it writable`
   (the sentence of step 7, word for word: row W2090-D14). Before: the words still stood in front of it.
10. Click the second row of the table: the line reads `The run written …: 1 of 2 points ran, 1 failed.`
11. To leave: in another terminal `cd ~/r10try_wa` and `chmod u+w run/campaign/shard-0001`; File > `Quit Xschem`; `No` at `Ask Save` (the bench's edit) and `No` at `Save State?`. Then in
   the second terminal: `cd` and `rm -r ~/r10try_wa`.

### Look W4b: the words come down at the way into the block's symbol too (issue 2090, the other doors)

What it does now: the words leave the line whenever the schematic window leaves the sheet they name: at the way
down (Look W4), the way into a symbol (here), the way up, another sheet opened in the window, the window closed
(those three on the suites' bench: rows W2090-D12, D10, D11). Before: only a click on a point took them away.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`.
5. In the schematic window click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.
   Click the block `x1` and press Ctrl-x: the block opens.
6. In another terminal: `cd ~/r10try_wa` and
   `chmod a-w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch` and
   `chmod a-w run/campaign/shard-0001`.
7. Click Campaign Results, click the first row and press `Re-run Point`: the line above the table begins `File >
   Save first (autosave file not writable): the schematic window is left on 'tb_bandgap.sch', not back in 'x1'.`;
   the schematic window is on `tb_bandgap.sch*`.
8. In another terminal: `cd ~/r10try_wa` and
   `chmod u+w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`. In the schematic
   window click `x1` and press Ctrl-y: the block's symbol opens (`bandgap.sym`). Click Campaign Results: the line
   above the table reads the reason alone, from `ase: point shard-0001 of the campaign did not start` on.
9. To leave: in another terminal `cd ~/r10try_wa` and `chmod u+w run/campaign/shard-0001`; File > `Quit Xschem`;
   `No` at every box that asks. Then in the second terminal: `cd` and `rm -r ~/r10try_wa`.

### Confirm W4c: the same words over the status bar at `Recreate` (and in the Campaign form's note) come down too

The card names the line above the table. The same words stand, for the same cause, over the status bar after
Netlist > `Recreate` (issue 2089) and in the Campaign form's note after a `Run Campaign` whose netlist could not
be written (issue 2018), and they come down at the same way down. The other way: above the table only. The note
of the form was driven on the suites' bench (row W2090-D4), the line over the status bar as typed:

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. In the schematic window click the source `V4` and press the Delete key. Click the block `x1` and press
   Ctrl-x: the block opens.
5. In another terminal: `cd ~/r10try_wa` and
   `chmod a-w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch` and `chmod a-w run`.
6. In the ASE-L window: Simulation > Netlist > `Recreate`: over the status bar `File > Save first (autosave file
   not writable): the schematic window is left on 'tb_bandgap.sch', not back in 'x1'. ase: the run directory …
   cannot be written: …`.
7. In another terminal: `cd ~/r10try_wa` and
   `chmod u+w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`. In the schematic
   window click `x1` and press Ctrl-x: the block opens. Click the ASE-L window: the line over its status bar
   reads the reason alone, still under `Status: Error`.
8. To leave: in another terminal `cd ~/r10try_wa` and `chmod u+w run`; File > `Quit Xschem`; `No` at `Ask Save` (the bench's edit) and `No` at `Save State?`. Then in
   the second terminal: `cd` and `rm -r ~/r10try_wa`.

### Confirm W4d: the editor tells ASE-L from ONE place, where it writes a window's title

Built (the repair pass, RP4): one statement in `set_modify()` (`src/actions.c`), in the block that writes a
window's title, calls `ase::ui::home_words_down`. Every door by which a window comes onto another sheet for you
passes there (the way down, the way up, the way into a symbol, a sheet opened in the window, a tab or window
closed), so no door of its own is needed and no neighbour's function is touched. What it costs, measured by the
second reader with the proc wrapped to count and time: no call per edit (200 small edits, a drag, 50 undo
steps, a netlist: 0 calls), one call per save and per switch of tab, three or four at a way down and up; 9
microseconds a call while no words stand, 26 with words standing; nothing a designer sees. The other way: a
call at each door (`descend_schematic()`, `go_back()`, the load, the close: four functions that other items of
this round change too). Nothing to look at on a screen: the card is for the record of the choice; its doors
are Look W4 and Look W4b.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Nothing more: this choice shows in no window. To leave: File > `Quit Xschem`; the box `Save State?` asks
   about the session: press `No`. Then in the second terminal: `cd` and `rm -r ~/r10try_wa`.

### Defect O1 (older, NOT built): a second Campaign Results comes up exactly where the first one lies

Both at `663x690+679+0` at 1366x768, so one covers the other whole until it is dragged aside. Older (the place is
the dialog's own rule); not on a card of this item.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`.
5. In the Command window type `ase::open_state sky130_tests_ase tb_bandgap ngspice_state1` and press Return. In
   the second ASE-L window: Setup > `Run Directory…`, type `~/r10try_wa/run`, `OK`; Simulation > `Campaign…`,
   press `Results…`: its Campaign Results comes up exactly over the first window's.
6. To leave: File > `Quit Xschem`; a box `Save State?` asks about each of the two sessions: press `No` in both.
   Then in the second terminal: `cd` and `rm -r ~/r10try_wa`.

### Defect O2 (older, NOT built): the whole way-home sentence over the status bar outlives a way down

After a Netlist > `Recreate` from inside a block that DID write its netlist, over the status bar stands the whole
sentence of issues 1957 and 1983. With the window taken back down by hand it stands on, until the next change of
the status. The card of issue 2090 names the short words in front of a reason; this sentence is another line
with its own record, and was left.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. In the schematic window click the source `V4` and press the Delete key. Click the block `x1` and press
   Ctrl-x: the block opens.
5. In another terminal: `cd ~/r10try_wa` and
   `chmod a-w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`.
6. In the ASE-L window: Simulation > Netlist > `Recreate`. The netlist is written; `Status: Ready`; over the
   status bar, on five lines: `ase: this window is left on 'tb_bandgap.sch', above the sheet you were on: it was
   not taken back down into 'x1'. 'tb_bandgap.sch' has unsaved edits and its autosave file cannot be written
   (…): File > Save first, or make that file and its folder writable, then go down again. …`. The schematic
   window is on `tb_bandgap.sch*`.
7. In another terminal: `cd ~/r10try_wa` and
   `chmod u+w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`. In the schematic
   window click `x1` and press Ctrl-x: the block opens. Click the ASE-L window: the same sentence still stands
   over its status bar, although the window is in `x1` again.
8. To leave: File > `Quit Xschem`; `No` at `Ask Save` (the bench's edit) and `No` at `Save State?`. Then in
   the second terminal: `cd` and `rm -r ~/r10try_wa`.

### Defect O4 (older, NOT built): a way down refused while a point runs says the autosave file cannot be written when it can

Found by the second reader on the suites' bench (`/home/analog/gbs15/R10/Wv/p2_run2.tcl`), not run as typed: a
point of a campaign is being run again from inside a block (the bench edited, its autosave file read-only, so
the schematic window is on the bench meanwhile); the autosave file is made writable while the point runs; the
way down into the block is then refused with `'<bench>' has unsaved edits and its autosave file cannot be
written`, although it can: the editor is busy for the time of the point. The refusal is right (the window stays
where it is while the point runs), its reason is not. Older, beside this item.

1. In a second terminal, `cd` to the root of the tree, then type these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/netlist`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the ASE-L window: Session > `Load State`, pick `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: beside `Directory:` type `~/r10try_wa/run`, `OK`.
4. Simulation > `Campaign…`. Press `Add…`: `Kind` `Temperature`; beside `List` type `27 85`; `OK`. Press
   `Run Campaign`, wait for `2 of 2 done — 2 ran, 0 failed`, press `Results…`.
5. In the schematic window click the source `V4` and press the Delete key. Click the block `x1` and press
   Ctrl-x: the block opens. In another terminal: `cd ~/r10try_wa` and
   `chmod a-w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`.
6. Click Campaign Results, click the first row and press `Re-run Point`. WHILE the point runs (about 11
   seconds): in another terminal `cd ~/r10try_wa` and
   `chmod u+w sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`; then in the schematic
   window click `x1` and press Ctrl-x. Expected by the reader's measurement: the way down is refused and the
   status line says that the autosave file cannot be written.
7. To leave: when the point has ended, File > `Quit Xschem`; `No` at every box that asks. Then in the second
   terminal: `cd` and `rm -r ~/r10try_wa`.

### Defect O3 (older, NOT built, no code): xschem started from a copy of its binary with no share folder waits instead of ending

Seen once under the suites' launcher, not as typed: a copy of `src/xschem` in another folder, started with
`--pipe -q --nolog --script <a suite>` and no `XSCHEM_SHAREDIR`, prints `Tcl_AppInit() err 4: cannot find
/usr/local/share/xschem/xschem.tcl` and then waits; it ended only at the launcher's `timeout` (or by its pid). A
suite driver with no timeout would wait without end. Nothing of a designer's road: a card for the record.

1. In a second terminal, `cd` to the root of the tree, then: `rm -rf ~/r10try_bin`, `mkdir -p ~/r10try_bin && cp
   src/xschem ~/r10try_bin/` and `~/r10try_bin/xschem --pipe -q --nolog --norecent --netlist_path ~/r10try_bin/netlist --script /dev/null`
   (no window comes up).
2. It prints the line above and does not come back to the prompt. Ctrl-c ends it.
3. To leave: `cd` and `rm -r ~/r10try_bin`.

## Join with K, R, U and the others

Read for this: K's receipt section `## Join with W, J and the others` and its working copy; `git -C /home/analog/g10r
diff -U3 -- src/ase_window.tcl` (R, not committed); the commits of U `f2928cd00`, D `5adb8253a`, E `604c8ea39`, H
`609fd30ad`, T `d64d625ad`, A `8fe0da022`, Y `0c6df3400`, J `ba449ebe4`, X `e4fd49a37`, C `489ec7e0e`, each bounded
to `src/ase_window.tcl` and `src/actions.c`.

### `src/ase_window.tcl`: every proc this item changed or added, and what each change must keep

- `ase::ui::campres_rerun` (CHANGED, three places).
  (a) Its LAST statement before `return $res`: `catch {ase::ui::campres_above_form $key}`, AFTER
  `ase::ui::campres_refresh $key` (issue 2087: at every end of a point that ran, done or stopped). It must stay behind
  the block of a point that did not start (that block returns before it and has its own call) and must not move
  above `ase::ui::camp_rerun_mark $key 0`: while the mark is on, `ase::ui::campres_front` keeps the form above.
  (b), (c) `ase::ui::home_at $key` beside the two `set home [ase::ui::left_above_short $hm]` (issue 2090): inside
  the same `if {$hm ne {}}`, in the same `catch`.
  **R's line** in this proc is in the arm `if {$busy ne {}}` near the top (`catch {ase::run_ciw_raise}` becomes
  `catch {ase::ui::ciw_front}`): another hunk, both stand. Rows that catch a wrong join: W2087-A1 (Results above
  the form after the point), W2087-A2 (after a stop too), W2087-A6 and A7 (above the form only), W2090-D1 and
  W2090-D7 (the window noted at the press);
  1983 R2 to R6, 2018 B1 to B9, 1985 D8b.
- `ase::ui::camp_run` (CHANGED, three places). (a) `set rdir {} ; catch {set rdir [ase::state_get $st rundir]}`
  BEFORE `ase::campaign_run` (the session can be closed by the campaign's end). (b) `catch
  {ase::ui::campres_others_repaint $key $rdir}` right after `catch {ase::ui::campres_follow $key end}` and BEFORE
  `if {$rc}` (issue 2088: however the campaign ended). (c) in the arm where `ase::ui::camp_netlist_text` raised:
  `ase::ui::home_mark $key note $home $nl [ase::ui::home_here]` beside the write of the form's note (issue 2090).
  **R's line** is in the arm `if {$busy ne {}}` near the top: another hunk, both stand. Rows: W2088-P1 to P5,
  W2090-D4; 2018 B10; the family suites of the campaign (1939, 1940, 1946, 1966, 1464).
- `ase::ui::do_netlist_recreate` (CHANGED): the arm `if {[catch {ase::netlist ...} nl]}`. With no way-home
  sentence kept it is `ase::ui::door_refused $key $nl` as before, byte for byte. With one:
  `ase::ui::door_note`, the reason to the Command window, `ase::ui::set_status $key fail`, then
  `ase::ui::door_refused $key "$home $nl" 1 1` (noted, keep) and the mark of issue 2090. The order is
  `ase::ui::door_refused`'s own (note, word, line). **R's line** is in the arm `if {$busy ne {}}` at the top of
  this proc (its `catch {ase::ui::ciw_front}`): another hunk, both stand. Item A changed no proc of this file;
  the netlist's doors end in `ase::netlist`, which this item does not touch. Rows: W2089-N1 to N5, W2090-D5;
  `test_ase_netlist_in_block_unsaved_1935`, `test_ase_recreate_own_window_1933` (if registered),
  `test_ase_status_bar_says_it_1948`.
- `ase::ui::campaign_results` (CHANGED, the last pass): `{key {inplace 0}}`; `set w <the window's path>`, then
  `if {$inplace && [winfo exists $w]} { foreach c [winfo children $w] { catch {destroy $c} } } else { set w
  [ase::ui::dialog_frame $w …] }`. Everything below it is as it was. A neighbour that adds a widget to this
  window adds it below that block and it is built in both ways. `ase::ui::campres_refresh` (CHANGED, the last
  pass): its first arm calls `ase::ui::campaign_results $key 1`. `ase::ui::campres_others_repaint`: a comment
  only. This is issue 1985's call at `Re-run Point` too. Rows: W2088-P7 to P11; 1985's rows of the other window
  (`test_ase_campaign_rerun_running_dash_1985`, green).
- `ase::ui::campres_above_form` (ADDED, the repair pass): asks `wm stackorder .`, the two windows' rectangles and
  `wins`; raises Campaign Results only. Issue 2018's `ase::ui::campres_reason_front` is not changed and is still
  called at the ends of a press that ran no point.
- `ase::ui::campres_home_front` (CHANGED): one line, `catch {ase::ui::home_mark $key campres $home $msg}`, before
  its `ase::ui::campres_say`. Rows: W2090-D1, D7; 2018 B1 to B3, B9.
- ADDED, all issue 2090: `ase::ui::home_here {}`, `ase::ui::home_at {key}`, `ase::ui::home_mark {key place home
  rest {here {}}}`, `ase::ui::home_words_down {}`, and the arrays `ase::ui::homewas`, `ase::ui::homeat` (in the
  namespace `ase::ui`, not in `tctx::global_list`: no tab switch swaps them). `ase::ui::home_words_down` reads
  `xschem windows` (items 4 and 5 of each entry: the sheet and the window's number) and, for the line over the
  status bar, REWRITES TEXT in the records `doorwas` (items 0 and 3), `statwas` (item 3) and `keptwhy` (item 5):
  an item that changes the shape of one of those records must look at it (row W2090-D8).
- No argument list of an existing proc changed (COMMON point 26). No new way to put a sentence over the status
  bar: the line at `Recreate` goes up through `ase::ui::door_refused` and comes down through
  `ase::ui::door_done`; `ase::ui::home_words_down` rewrites the text of a line that stands and its record
  (`doorwas`), and writes no status word (COMMON points 16, 28, 45).

### `src/actions.c`: one function changed

- `set_modify()`: ONE statement added, the last of the block that writes the window's title, right behind the
  two `set_tab_names` lines: `tcleval("if {[info procs ::ase::ui::home_words_down] ne {}} {catch
  {ase::ui::home_words_down}}");`. It must stay INSIDE that block (its tests are the guards: `has_x`, a title
  that is written, not a held one) and behind the `wm title` lines. It writes nothing to the session log
  (`log_action*` is not called; the proc calls `xschem windows` and nothing else of the editor).
  **No item of this round changes `set_modify()`**: `git diff 70c93099c -- src/actions.c` of every copy
  `/home/analog/g10?` (committed or not) has no hunk in it and no line with `set_tab_names` or `wm title`.
- `descend_schematic()`: NOT changed by this item any more (the first cut's statement is out). D's three hunks
  and T's one have that function to themselves; E and H have no hunk in `src/actions.c`. D's `xschem descend
  -stay` and its `ase::ui::var_find_walk`: a walk that is made loads its sheet with a title, so the title is
  written and the words come down (right: the window has left the bench); a refusal loads nothing.
- `go_back()` (A, T; E and H through the silent close), the load (`load_schematic()`, `src/save.c`: B, C), the
  close (J, T): NONE is changed by this item. They reach the one statement through the title they write. What
  the join must keep there: a way up, a load and a close that the USER sees go on writing the title
  (`set_modify(-1)`, or `load_schematic()` with its title flag); a walk that must stay quiet goes on loading
  without it. Rows that catch a wrong join: W2090-D1 (the way down), D9 (the symbol), D10 (a load), D11 (the
  close), D12 (the way up), and for the quiet side D13 (the netlister's walk) and D2 (a refused way down).

### K (the table's data and sentences)

K changed no proc of `src/ase_window.tcl`. The rows of this item read the table through
`ase::ui::campres_rows` and, for the check, from `index.tsv` directly (`cr_disk_rows` drops the `#` lines and the
header): K's change of what a measurement cell holds does not reach them (the fixture has no measurement).
Item K's repair pass REMOVED `ase::campaign_points_undefined` and `ase::campaign_undefined_line`; its sentence is
now `ase::campaign_changed_line`, said in the Command window. No file of this item calls any of the three.
**Issue 2056's sentence** is NOT built onto the line above the table: that line is
one wrapped label (`<Campaign Results>.run`) which holds, after this item, at most the short way-home words and one
reason, or the table's own line; a further sentence would be appended to the table's own line in
`ase::ui::campres_run_line` and has room there (the label wraps and the window is bounded by
`ase::ui::campres_bounds`), but it must not be put in front of a reason: `ase::ui::campres_home_front` and
`ase::ui::home_words_down` compare the label's text with `<words> <reason>` and leave a line alone that reads
anything else. The rows 1983 R6 and 2018 B2 were not edited. K also changed the words of a point that did not
start (`… the point's folder <folder> cannot be written: make it writable`, no second cure): the cards of this
item quote only what both wordings share (Look W4 steps 7 and 9, Look W4b, Look W2 step 8), and the rows match
on `did not start` or on the fixture's own `$::REASON`.

### R (`ase::ui::ciw_front`) and what a later raise does

Campaign Results is raised ONCE, at the end of a point that ran, by a plain `raise`, and only when the form is
above it, covers a part of it and no other window than the form and the session window lies above it
(`ase::ui::campres_above_form`). Nothing holds it there: a later raise of the form (a click of a hand, `ase::ui::camp_front` at the next press)
puts the form above again (row W2087-A5, and step 5 of the first card's record), and a Command window that R's
`ase::ui::ciw_front` brings forward for a later refusal lies over Campaign Results where the two overlap, as over
any other window (by the code: a plain raise; not driven here, R's proc is not in this copy). `ase::ui::ciw_front` puts
the boxes that ask back above the Command window; Campaign Results is not one of them and is not put back.

### U (`ase::ui::back_to_pointer_win`)

`ase::ui::run_finished` is the end of the session's OWN run; a `Re-run Point` ends in `ase::ui::campres_rerun`
(its point is waited for by `ase::campaign_wait`), so after one `Re-run Point` U's idle call is not scheduled at
all and there is no order to keep. Where both happen (a session's run ends while Campaign Results is open),
U's call changes which sheet the editor's keys go to and raises no window; this item's raise moves no keyboard,
and since the repair pass it is not made when the schematic window is in front (row W2087-A6: the pointer's
place on the sheet is not covered).

### `tests/run_regression.tcl`, `src/startup_quiz_bank.tcl`

Four lines of their own in `dcases`, before `"headless/test_no_untitled_litter"]` (display-only suites: not in
`hcases`). Four questions added right behind `rerun-point-no-start-names-the-bench` (K adds behind
`rerun-point-keeps-rows-after-new-measurement`: another place): three under the new topic `Campaign Results`,
one under the new topic `ASE-L from inside a block`.
