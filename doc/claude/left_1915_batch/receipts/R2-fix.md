# R2-fix: the second repair pass (the reviewer's findings on commit 487f1958f)

Repair agent, 2026-12-06, 04:44 to 05:03. The clone `/home/analog/gopw` at `487f1958f`, work
left uncommitted. The reviewer's report is `/home/analog/gbs15/driver/review_R_ase_c.md`; its
probes were copied to `/home/analog/gbs15/R2/` (`cm.tcl`, `cm2.tcl`, `st.tcl`, `cs.tcl`, `ng/`,
with `c2.tcl` and `c_harness.tcl` of the pass before) and every log of this pass is there.
Everything ran through `nice -n 15 ionice -c 3`, one process at a time, on a private Xvfb with
openbox or with no display. The build is serial, with no warning (`make.log`).

Files changed: `src/spice_netlist.c`, `src/ase.tcl`, `src/startup_quiz_bank.tcl`,
`doc/claude/specs/ase_l.md`, `doc/claude/specs/ase_l_adapter_authors.md`, and five suites
(`test_walks_leave_window_1916`, `test_netlist_keeps_selection_1923`, `test_ase_trnoise_1466`,
`test_ase_real_sim_1920`, `test_ase_campaign_1462`). No new suite, `tests/run_regression.tcl`
untouched, nothing in `src/wave_viewer.tcl` or a `test_wave_*` suite.

## M1, M2, M3. The modes that wait for clicks are no gesture: CURED

Before (the new rows on the binary of `487f1958f`: `red_test_walks_leave_window_1916_disp.log`,
`red_test_walks_leave_window_1916_--nogui.log`, `red_test_netlist_keeps_selection_1923_*.log`;
the reviewer's `RR/S/cm.log`, `cm2.log` show the same numbers): with the highlight mode, the
unhighlight mode or the deselect mode armed, `xschem list_hierarchy` left the view at
`105 102.8 0.2244`, the print at `66.32 133.6 2.455`, the line width at 5.01 for 1.56,
`current_dirname` in `lib2`; in deselect mode the two selected objects were unselected and the
mode ended; a print given up at its dialog left 24778 pixels (highlight, unhighlight) and 24974
(deselect) different after an Expose; a netlist in deselect mode or in highlight mode with two
objects selected unselected them (all three roads, both undo engines).

Cure: `hier_gesture_under_way()` (`src/spice_netlist.c`) is now
`(xctx->ui_state & ~(SELECTION | MENUSTART | NET_HILIGHT | NET_UNHILIGHT | DESEL_MODE)) != 0`.
The complement form is kept and the comment says why (a bit nobody listed stays a gesture,
`GRABSCREEN` included). One function for `hier_psprint()` (list and print) and
`netlist_sel_keep()`, as before. Nothing else in C changed.

After (`cm_after.log`, `cm2_after.log`, the reviewer's probes unchanged): every row reads as
the window at rest. `hi-list`, `hi-print`, `unhi-list`: `ui_state` 1048576 or 2097152 before
and after, view `150 150 0.7207`, line width 1.5609375, the directory of the top sheet.
`desel-list`, `desel-print`, `desel-netlist`, `desel-nkey`, `desel-Nkey`: `ui_state` 4194312 and
2 selected before and after, same view. `giveup-idle`, `giveup-hi`, `giveup-desel`: 3 draws,
0 pixels after the Expose, mode and selection kept. `menu-list` and the controls unchanged.
The gestures of C2: `c2_after.log` against `/home/analog/gbs15/R/c2_after_gopw.log` (the log
the pass before showed equal to the base build): no line differs once the time stamp of the
answer is masked (`c2_n_after2.txt`, `c2_n_r1.txt`).

The reviewer's "not confirmed 5" is settled by `nkey.tcl` (`nkey_after.log`, display): in
deselect mode the keys n and N each write `tb.spice` into the netlist directory, and the two
objects and the mode are kept.

Rows, each red on the binary before the change:

- `test_walks_leave_window_1916`, groups `M-<mode>-list` and `M-<mode>-print` for highlight,
  unhighlight and deselect, both arms: the fixture, "it answers", one row for the sheet, view,
  line width, name and directory, selection and mode, then the user's next action (highlight:
  a click on a wire highlights its net and the mode waits on; deselect: a click on the
  selected wire deselects it, the resistor stays, the mode waits on; unhighlight: the mode
  still waits), then Esc ends the mode. Groups `M-<mode>-givenup`, display arm: the state row
  and "pixels that differ after an Expose", 0. Without a display one `skip:` line names the
  given-up print. Red before: 8 rows without a display, 14 with one.
- `test_netlist_keeps_selection_1923`, group `I-modes`, both arms: two rows over 12 cases
  (deselect and highlight; hierarchical, Verilog current level, Shift-N; both undo engines):
  the same objects selected and the mode's bit kept after the netlist, and the user's next
  click does the mode's work. Red before: both rows, all 12 cases, both arms.

Words that had become untrue, corrected: the comment above `hier_gesture_under_way()`, the
block above `hier_psprint()` (one sentence added), the block above `netlist_sel_keep()` (the
gesture clause and a new paragraph on the three modes), the paragraph of
`doc/claude/specs/ase_l.md` about the list and the print, and the two quiz explanations
(below). The proof of `netlist-keeps-selection` named the old expression; it now names
`~(SELECTION | MENUSTART | NET_HILIGHT | NET_UNHILIGHT | DESEL_MODE)) != 0;`.

## L5. Rows G-place say the listed defect: CURED

`g_stage` notes the instances of the sheet before the gesture (`::g_before`). The last row of
`G-place-list` and `G-place-print` now reads "...the instance that was being placed STAYS on
the sheet (the listed defect, as before issue 1916): instances, the count before the placement
plus one" and expects that count; the rows of `G-move-*` expect the count before the move. A
comment says which row to change the day the walk takes the instance away.

## L4. Rows R6 and the arm without a display: CURED

One more `skip:` line beside the one of R5: "skip: R Find's release after its window was
closed, and its control in the window the hold was taken from (no display: there is one
window only)". The control row was not moved.

## M4, L6. The seed hook folds as C's atoi does: CURED

Before (`RR/S/st.log`; row NS4h red in `red_test_ase_trnoise_1466_--nogui.log`): the hook
answered `4294967297`, `4294967301` and `2147483648` as typed, `ase::seed_source` answered
`refused` for the first two and the Tran form said "not seeded" over a deck ngspice seeds.

Cure: `ase::backend::ngspice::campaign_seed_read` (`src/ase.tcl`): the digits stop at the ends
of a 64-bit long, then the low 32 bits are read as a signed int. `4294967301` is 5,
`4294967297` is 1, `2147483648` is -2147483648, `5000000000` is 705032704 and `8589934593` is
1 (the two wrapped values the comment above `campaign_seed_range` already recorded as
measured), 2^32 is 0, twenty nines are -1.

After (`st_after.log`): `HOOK <4294967297> read=<1> ... src=options`, `HOOK <4294967301>
read=<5> ... src=options`, `SAID wrap: {RTS noise repeats exactly under the seed.}`,
`HOOK <2147483648> read=<-2147483648> ... src=refused`.

Rows: NS4h of `test_ase_trnoise_1466` (the `2147483648` expectation corrected, seven
spellings added); NS4j (new) holds the Tran form's answer for `4294967301` (`options`) and
`2147483648` (`refused`); NS13 of `test_ase_real_sim_1920` runs `4294967301` twice and holds
it to the run of 5: 2.93587e-03 on ngspice 54 and 2.929581e-03 on 45.2, the same as `5`
(`ns13_user.log`, `ns13_dist.log`). Red before: NS4h, NS4j, NS13.

## M5. Row NS13 has teeth where every deck repeats: CURED

Added to the row: where the kind is `repeats`, the runs of `0x10` and `0b101` equal the run of
`0`, and the run of `0` equals the run of a deck with no seed line at all (a seed row with an
empty value: `how` none, no `.options seed` line in the deck, rc 0); on both kinds both runs of
`0b101` differ from the run of 5. On ngspice 54: `0`, `0x10`, `0b101`, the empty row
3.24354e-03 each, 5 gives 2.93587e-03. These three answers were already true before the
change, so they cannot be shown red on this simulator; they would turn red on a build that
took `0b101` as 5.

## L1. Two seed rows: CURED

`ase::seed_source`: the first row, in deck order, that is a seed the simulator honours or a
request for a new seed at every start decides; a row it skips decides only when no row is
taken. Before: rows `random` then `5` answered `options 5` ("repeats exactly under the seed");
after: `fresh random` (`st_after.log`, `opts=tworand5`). Row NS4j: `random` above `5`, `5`
above `random`, `0` above `random` above `5`, `0` above `7`. Red before. An adapter that
declares no range still gets `options` for any value, as before.

## L2. A seed row with an empty value: CURED

`ase::seed_source` passes over a row whose value is empty, so the answer is `none` and the
form says the sentence of a deck with no seed (before: `refused {}` and "set seed to ,").
After (`st_after.log`, `opts=empty`): `how=none`, `SAID empty: {RTS noise repeats exactly
under a seed (the Seed field of Simulation > Campaign…, or seed in Simulation > Options…);
with none in the deck ngspice 45.2 draws it afresh on every run and a build that seeds its
start-up stream from rndseed draws the same on every run.}`. Rows: NS4j (the answer, the same
words as a bench whose netlist sets the seed, no "set seed to", no seed line in the deck
plan) and NS13 (the real deck carries no seed line). Red before.

## L3. The campaign's own Seed in plain decimal: CURED

`ase::campaign_seed` reads the field as an optional sign and decimal digits, drops leading
zeros and a plus sign, and answers the number used; `ase::campaign_seed_refusals` refuses a
`0x`, `0b` or `0o` spelling first, with or without a declared range. Before (`RR/S/cs.log`):
Seed `010` gave `seed=8`, `seed=9` under "seeded from 010; shard N is seeded 8+N". After
(`cs_after.log`): `campaign_seed=<10>`, shards `seed=10`, `seed=11`; `0x10` and `0b101` give
no seed and the refusal. Row SR3e of `test_ase_campaign_1462` (red before:
`red_test_ase_campaign_1462_--nogui.log`).

Two consequences to know: a Seed `08` was refused before (Tcl took it for a bad octal number)
and is now 8; and a bench saved with Seed `010` now seeds its points from 10, so its campaign
draws other values than before (its Monte-Carlo axis samples too, which take the same seed).

## Sentences the user reads, new or changed, word for word

1. Tip `hier-round-trip-keeps-view`, the explanation: "The netlist is made from the top test
   bench, so the window goes up and comes back down. Since issue 1916 it comes back with your
   zoom, origin and selection, for Netlist > Recreate and the Convergence Aids highlight too. A
   hierarchical PDF print and xschem list_hierarchy keep them too, also in the highlight and
   deselect modes; a move, a copy, a placement, a drawing, a selection box or a zoom box under
   way they end."
2. Tip `netlist-keeps-selection`, the explanation: "It did. Since issue 1923 the same objects
   are selected before and after a netlist, in all five formats, hierarchical or of the current
   sheet only, also when it fails, in the highlight and deselect modes, and behind ASE-L's
   Netlist and Run. The one case left: a hierarchical netlist asked while a move, a copy, a
   placement, a drawing, a selection box or a zoom box is under way ends it and unselects:
   finish that first." (To fit the length limit, "or stops on an ERC error" and "with the
   device OP parameters saved" went out of it.)
3. Simulation > Campaign, a Seed typed as `0x10` (new refusal): "the seed is read in plain
   decimal, and 0x10 is a hexadecimal, binary or octal spelling", with the cure "type the seed
   in decimal digits, or leave it empty".
4. Changed by what they name, not in their words: the campaign note and the Tran form name the
   number used ("campaign: seeded from 10; shard N is seeded 10+N, ..." and "(Seed 10 in
   Simulation > Campaign…" for a Seed typed `010`); a seed row `4294967301` now gets "RTS noise
   repeats exactly under the seed."; a seed row with an empty value gets the sentence of a deck
   with no seed (quoted under L2); rows `random` above `5` get "RTS noise is drawn afresh on
   every run, because the bench's options set seed to random; ...".

## Suites (one at a time; `fin_*.log`, `green_*.log` in `/home/analog/gbs15/R2/`)

| suite | no display | display |
|---|---|---|
| `test_walks_leave_window_1916` | pass, 151 | pass, 212 |
| `test_netlist_keeps_selection_1923` | pass, 144 | pass, 157 |
| `test_ase_trnoise_1466` | pass, 89 | pass, 89 |
| `test_ase_real_sim_1920`, ngspice 54 (PATH) | pass, 24 | pass, 24 |
| `test_ase_real_sim_1920`, ngspice 45.2 first on PATH | pass, 18, one `skip:` (the dump rows need a sound `show` printer) | not run |
| `test_ase_campaign_1462` | pass, 177 | pass, 177 |
| `test_startup_quiz` | pass, 326 | pass, 411 |
| `test_ase_run_seed` | pass, 14, one `skip:` (RS5b, as before) | pass, 14, one `skip:` |
| `test_placement_preview_doors` | not run (asked for the display arm) | pass, 212 |
| `test_ase_trnoise_gui_1467` | pass, 19 | pass, 65 |
| `test_ase_campaign_gui_1464` | pass, 78 | pass, 163 |
| `test_ase_find_var_1909` | pass, 184 | pass, 296 |
| `test_deselect_mode` | pass, 9 | pass, 18 |
| `test_hover_highlight` | NORESULT (a display-only suite, in `dcases` alone) | pass |
| `test_hier_pdf_links_1333` | pass, 89 | pass, 89 |
| `test_own_hilight_stays_1918` | pass, 72 | pass, 75 |
| `test_ps_valid_1350` | pass, 28 | pass, 28 |
| `test_walk_keeps_file_time_1913` | pass, 38 | pass, 38 |
| `test_mem_undo_header_1914` | pass, 20 | pass, 20 |
| `test_cmdmode_descend_0201` | self-skip | pass, 130 |
| `test_placement_wire_gate` | pass, 187 | self-skip |
| `test_issue_stamp` | pass, 102 | pass, 102 |
| `test_undo_dir_fail_1725` | pass, 28 | pass, 30 |
| `test_undo_link_symbols` | pass, 57 | pass, 57 |
| `test_selflog_output` | self-skip | pass, 90 |
| `test_selflog_grep_guard` | pass, 391 | pass, 391 |

The suites of the 1916 and 1923 rows were run after the C change and not again after the Tcl
and document changes, which they do not read. The full regression was not run.

Checks at the end: `tclsh tests/headless/issue_stamp.tcl` answers `ISSUE-STAMP: ok (0
problems)`; `git status --short` shows the eleven changed files (the driver's edit of issue
1915 among them, untouched by me), the untracked brief and this receipt, no `~` file; `wc -m CLAUDE.md`
39991, unchanged.

## Left

Nothing of the list given to this pass. Not for this pass and not touched: L7, L8, the "Not
confirmed" list (item 5 got an answer in passing, above), S4, the Waveform Viewer.

## Not measured

- The unhighlight mode has no row for its click (a net highlighted, then taken off by a click
  after the walk); its rows hold the window's state, that the mode still waits, and Esc.
- The three additions of M5 could not be shown red (see M5).
- The hook's fold assumes a 64-bit `long`, which is what glibc on this machine has; no row
  runs a number past 2^63 through a simulator.
- `test_ase_real_sim_1920` with ngspice 45.2 on the display arm.

## Faults of my own

- To show the Tcl rows red I put the committed `src/ase.tcl` in place for one run of three
  suites (`git show HEAD:src/ase.tcl`, my version kept in `/home/analog/gbs15/R2/ase.tcl.cured`)
  and copied mine back, checked with `cmp`. It is a write into the clone that the brief does
  not describe.
- One loop of suites ran past the tool's three minutes and was moved to the background by the
  harness; I started no xschem, suite or simulator until it had ended.
- The first draft of the quiz explanation `hier-round-trip-keeps-view` was 439 characters; it
  was cut to 417 before any run of `test_startup_quiz`.

## Time

19 minutes of the 40.
