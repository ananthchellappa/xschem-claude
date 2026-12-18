# R15-M: the OP Analyzer in a corner that draws the process terms, and its font button after a device change (issues 2337, 2338)

Builder of item M, twelfth round, fourth batch. Copy `/home/analog/g15m` (a linked worktree at `0f6a11679`),
nothing committed. Started 05:51:28 by `date` on 17 December 2026; times and waits are in "About my own runs".
Probes, logs and pictures: `/home/analog/gbs15/R15/M/` (`logs/chain.txt` is the record of every start).

**Procs changed** (`src/opa.tcl`): `opa::_mm_drawn` (also answers for a corner that draws the process terms
alone; its search for the corner to name moved out, word for word, into `opa::_mm_corner`), `opa::_mm_connect`
(in such a corner: no second ngspice, the row's words, a search for the row that is on ends),
`opa::design_on` (a search for the row is refused first), `opa::_cmd_body` (one note for `op_analyze`).
**Added** (`src/opa.tcl`): `opa::_mm_corner`, `opa::_mm_process`; a key `process` in the analyzer's `mm` record.
**Procs changed** (`src/opa_window.tcl`): `opaw::build` (the size given back to the content after
`raise_toplevel`; one `update idletasks`); two comments in `opaw::refresh_info` and `opaw::rows_tip`. No C
function. No sentence of the product was respelled or moved; four were added.
Beside them: the suites `tests/headless/test_opa_process_corner_2337.tcl` (both lists) and
`tests/headless/test_opa_font_step_after_device_change_2338.tcl` (`dcases` alone) with their lines in
`tests/run_regression.tcl` before `test_no_untitled_litter`; row S7 of
`tests/headless/test_opa_mm_corner_draw_2316.tcl` turned (below); one question in
`src/startup_quiz_bank.tcl` (`opa-process-corner-no-sigma`, topic `OP Analyzer, matching`, that topic's third);
one bullet in `doc/claude/specs/op_analyzer.md`; the issue files 2337 and 2338; the Limits and Open points of
2282 and 2316 that speak of `mc`, corrected where they stand and restamped.

## What is built

1. **Issue 2337, the row.** Where the corner is read as setting `MC_PR_SWITCH` to a plain number that is not 0
   (`opa::_mm_switch`, as landed), `opa::_mm_connect` starts no second ngspice and the row `sigma(dVGS)` has no
   figure: the words `not in this corner` stand in its place, and the tip of the operating point says
   `No figure there now: in the corner mc the model draws its process terms at random, and the transistors this
   row is worked out from would take such draws too: the row is not worked out in such a corner; the corner tt
   gives the figure.` The same in a corner that sets both switches. A model whose row has words for another
   reason keeps those words (the model's reason comes first).
2. **Issue 2337, design mode and the commands.** `opa::design_on` refuses the row as a target in such a corner
   before anything else: `sigma(dVGS) cannot be the target in the corner mc, which draws the process terms at
   random: choose the corner tt`. Every door of the window that names a target goes through it and shows its
   error in the status line under the Design row (`Set sigma(dVGS) as target`, the box `Target`, the target
   list while design mode is on, the knob list and `Use ... as knob` with a target waiting); a switch-on that
   waited for a solve is told the same when its turn comes (`opa::_run_deferred` writes it to the status line).
   A search for the row that is ON when such a corner is chosen ends there: design mode goes off, the knob keeps
   what the search left, and the sentence is held for the status line of the solve that follows (`opa::note`).
   `op_design` with the row as its measure is refused with the same sentence; `op_analyze` asked for the row
   answers `sigma(dVGS) = ?` and `note: sigma(dVGS) has no figure: <the tip's sentence>`.
3. **Issue 2337, the device's own rows.** `opa::_mm_drawn` says, where the process terms alone are drawn: `In the
   corner mc the model draws its process terms at random: every row is for one such draw of this transistor, not
   for the typical one; the corner tt makes no draw`. `opa::mm_note` carries it as its third element as before,
   so the mark `(one random draw)` in the info line, the info line's tip and the last paragraph of the table's
   tip follow with no change of the window's code. Both switches on: the landed sentence, word for word; the
   mismatch alone: likewise.
4. **One source.** `opa::_mm_corner` gives the corner's names and the corner to name as the way out (the landed
   search, moved out of `opa::_mm_drawn` unchanged); `opa::_mm_drawn` and `opa::_mm_process` make every sentence
   from it.
5. **Issue 2338.** The cause: `opaw::build` ends with `raise_toplevel` (`src/xschem.tcl`); for a window that is
   mapped that proc reads `wm geometry`, withdraws and maps the window again and writes the geometry back, and a
   size written with `wm geometry` is a size GIVEN to the window, so Tk stops sizing it by its content. A new
   window is not mapped yet at that call (the proc's other arm writes nothing): hence "until the first device
   change". The cure, in `opaw::build` alone: before the rebuild it notes whether the window is exactly as large
   as its content asks; if so, after `raise_toplevel` it lets the new content's size be worked out (`update
   idletasks`, while the written size still holds) and gives the size back to the content (`wm geometry $w {}`;
   the place stays). A window sized by hand is not as large as its content asks and keeps its size.
   `raise_toplevel` is not touched.

### Measured first (logs `logs/today_before.txt`, `logs/font_before_1366.txt`; the engine and window of `0f6a11679`)

**Part 1** (`m_today.tcl`: an nfet_01v8 4/0.5 at VGS 0.65 V, a library with corners made as the tree's are:
`tt`, `mc` = `MC_MM_SWITCH=0`, `MC_PR_SWITCH=1`, `both`, `tt_mm`; the staged build sha256 `6813ff39614c36e4`...
and stock `/usr/bin/ngspice` sha256 `25b6a73fafd9b489`...). `sigma(dVGS)` at the opening and after the same
corner was loaded again, the drain current, and what the window says:

| simulator, deck | corner | id | `sigma(dVGS)` opening / again | words, sentence |
|---|---|---|---|---|
| latest, seed 1 or none | tt | 4.0446 uA | 3.936 / 3.936 mV | `2 FETs eq size`, nothing |
| latest, seed 1 or none | mc | 4.0425 uA | 4.3889 / 4.3889 mV | `2 FETs eq size`, nothing |
| latest, seed 1 or none | both | 4.4506 uA | 4.3889 / 4.3889 mV | `2 FETs eq size`, the mismatch sentence ("every row") |
| stock, seed 1 | tt | 4.0446 uA | 3.936 / 3.936 mV | nothing |
| stock, seed 1 | mc | 4.0807 uA | 4.9474 / 4.9474 mV | nothing |
| stock, seed 1 | both | 4.4931 uA | 4.9474 / 4.9474 mV | the mismatch sentence |
| stock, no seed | mc, one start | 4.0166 then 4.0568 uA | 0.0261 / 2.4421 mV | nothing |
| stock, no seed | mc, another start | 4.0521 then 4.0366 uA | 5.8734 / 2.9220 mV | nothing |
| stock, no seed | both | 3.8541 then 4.2468 uA | 3.7508 / 7.3060 mV | the mismatch sentence |

The reviewer's table holds (4.3889 and 4.9474 mV; 4.0425 for 4.0446 uA). Design mode and the commands before:
`opa::design_on dvgs_sigma W 2e-3` in `mc` searched on the wrong figures: `W = 37.31 gives sigma(dVGS) 2m  (12
solves, 587 ms)` on the latest build, `sigma(dVGS) = 2m is not reached with W ...` (nearest 2.594 mV, 13 solves)
on stock; with no value it started at 4.389 mV (4.947 on stock); a search on in `tt` (W = 6.44 for 3 mV) ran
again when `mc` was chosen and gave W = 5.325 (latest) and `W = 5 gives sigma(dVGS) 3.669m` (stock).
`op_analyze output=sigma(dVGS)` printed `sigma(dVGS) = 4.39m`; `op_design measure=sigma(dVGS) target=2m knob=W`
ran that search. The tree's own library: `mc` sets `{0 1}`, `tt` `{0 0}`; `tt` is the file's first corner, so
`tt` is the corner named (row T1; the look).

**Part 2** (`m_font.tcl`, a private display 1366x768 with openbox; the button itself pressed):

| state | start | `aA` | `aA` | Ctrl+`aA` | Ctrl+`aA` |
|---|---|---|---|---|---|
| before any device change | 940x561 at 425,202 | 1019x609 at 346,154 | 1108x633 at 257,130 | 1092x609 | 1079x561 |
| a size 1000x640 written as a drag writes it, before any device change | 1000x640 | 1000x640 | 1000x640 | 1000x640 | 1000x640 |
| the same with 900x500 | 900x500 | 900x500 | 900x500 | 900x500 | 900x500 |
| after M_BIAS and back, BEFORE the cure | 940x561 (asks 940x561) | 940x561 (asks 1019x609) | 940x561 (asks 1108x633) | 940x561 | 940x561 |
| 1000x640 by hand, then M_BIAS, before the cure | 1000x640 | 1000x640 | 1000x640 | 1000x640 | 1000x640 |

So today's rule before a device change, which the cure keeps: a window as large as its content follows it
(openbox moves it left and up as it grows: right edge 1365, status line's bottom 759 of 768); a window given a
size keeps that size at every press. Two windows (the second made by script): the font is one for both, the
second grows with a press in the first; a device change in the first leaves the second's geometry.
After the cure (`logs/font_after_1366.txt`, `logs/font_freshC_after2_1366.txt`): after M_BIAS and back 940x561,
1019x609 at 346,154, 1108x633 at 257,130, 1092x609, 1079x561: the first line of the table again, place for
place. Sizes the window has while it is moved to another device: before the cure `{940x561}`; with my FIRST cut
(the size given back before the new content was laid out) `{940x561 573x59 940x561}`, a strip for a moment;
as built `{940x561}` (and `{1079x561 940x561}` where the window still had the width the font steps left it).

### The rows, and how each was seen red

`test_opa_process_corner_2337` (T text, S on each simulator, W in the window). Red on the engine and window as
they were (`red_2337.tcl`: the files of `0f6a11679`, kept in `before/`, read over the copy's and the two new
procs taken away; `logs/red_2337end_display.log`, the suite as it stands at the end): every row but T1 (a fact
of the tree's library, read with a proc that was there) and T3 (the landed words, a row that must not move).
T6 (where nothing is said) is red there only because the proc it asks is missing. Singly, with one piece of the
change taken out (`mut_2337.tcl`, `logs/mut_*.log`): see "What I ran".

| row | what it holds |
|---|---|
| T1 | the tree's library: `mc` is `{0 1}`, `tt` `{0 0}` |
| T2 | the process sentence in the tree's `mc`, names `tt`; said whatever the scan found; nothing in `tt` |
| T3 | the landed words in a mismatch corner and in one that draws both, word for word |
| T4 | the row's words, the tip's sentence and the refusal, in `mc` and in a corner that draws both; nothing in `tt`, `tt_mm` |
| T5 | the corner named draws nothing (never a mismatch or process corner); no such corner: the sentences end without; no name: they begin without |
| T6 | nothing said where the switch is no plain number, or a bench line sets it another way than the corner |
| T7 | an analyzer in `mc` with no simulator at all: no second ngspice asked for, the note's three elements, the refusal, design mode off |
| S1 | `mc` on each simulator: ready, no figure, the words, the note; the drain current there and not `tt`'s |
| S2 | a search refused with a value, without one, with `W*L`; nothing moved, no solve |
| S3 | gm = 60u by W is found in `mc` as ever |
| S4 | `tt` chosen: the figure of an analyzer opened in `tt` to six figures; `mc` again: the words |
| S5 | a search on in `tt`, `mc` chosen: design mode off, the width kept, the status line is the sentence; `tt` again: off, the figure |
| S6 | the commands: `?`, the note, the refusal; the same with `corner=mc`; in `tt` the figure and no note |
| S7 | both switches: no figure, the row's sentence, the landed sentence of the rows; `tt_mm`: the figure of `tt` |
| W1 | the corner box: no figure, the words, the tip's two last paragraphs |
| W2 | the mark in the info line and the info line's tip; gone in `tt` |
| W3 | `Set sigma(dVGS) as target` and the box `Target`: the sentence in the status line, whole (measured against the line's width), the box not ticked, the width as it was |
| W4 | the row the target in `tt`, `mc` chosen in the box: the box unticked, the sentence in the status line |
| W5 | gm the target in `mc`, the row chosen in the target list: the sentence, gm still the target |

`test_opa_font_step_after_device_change_2338` (display). Seen on the copy BEFORE the cure was written
(`logs/s_red_display_...2338.log`, 06:06): F4 and the row now called F6 red (`{ready 0 {0 0} {0 0}}` and
`{... {0 1} ... {0 1}}`), the keep-rows green.

| row | what it holds | before the cure |
|---|---|---|
| F1 | before any device change the window follows its content up and down | green (kept) |
| F2 | a window made 1000x640 by hand keeps it at the button | green (kept) |
| F3 | that size goes with the window to another device and stays at the button there | green (kept) |
| F4 | after a device change and back `aA` grows the window, as large as its content asks; two presses give the size two presses gave before any device change | RED |
| F5 | the grown window is on the screen after a device change where it was before one | green (kept) |
| F7 | no other size on the way than the one before and the one after | green before the cure, RED on my first cut (`red_2338_strip.tcl`: `{573x59}`), green as built |
| F6 | the grown window moved to another device follows Ctrl+`aA`; a second window keeps its geometry; `aA` grows both | RED |

**Row S7 of `test_opa_mm_corner_draw_2316`, turned.** It was written to hold that a corner with BOTH switches on
gets the sentence that speaks of every row, and it showed the reason by the row's figure being a draw too ("is
there and is not its figure of the corner tt"). The sentence part is as it was. The figure part is what this
issue changes for every corner that draws the process terms: the row now shows no figure there, and the row
says so (`$sgp` empty, the words not `2 FETs eq size`). It still proves what it was written for: in such a
corner no row of the table is the typical device's. No other row of that suite or of
`test_opa_mismatch_sigma_2282` changed.

### What I ran on the copy as it stands at the end (`logs/chain.txt`; each start behind the guard, one at a time)

The staged ngspice (what the user's link points to) had the sha256 `6813ff39614c36e4...` at every run of this
table that starts a simulator (06:21:04 to 06:36:25; the last tree file a suite reads was written at
06:17:27). At 07:01:01 that file was installed anew (`61cbb11735aecd26...`) while my queue stood at the guard
and no start of mine was under way: the second table is on that build. "both" means the latest
build (the user's link) and stock `/usr/bin/ngspice`; "stock alone" is the same suite with the link's folder
taken off `PATH`. Display arms under `AUDIT_WM=openbox`, 1920x1080 unless said.

| suite | display | `--nogui` | `--logdir` | stock alone |
|---|---|---|---|---|
| `test_opa_process_corner_2337` | ALL PASS (26) | ALL PASS (21), 5 skips (`W1` to `W5`: no display) | ALL PASS (26) | display: ALL PASS (19), 1 skip (`S1.2`: no second simulator); `--nogui`: ALL PASS (14), 6 skips |
| `test_opa_font_step_after_device_change_2338` | ALL PASS (7); at 1366x768: ALL PASS (7) | ALL PASS (0), 7 skips (every row needs a display; registered in `dcases` alone) | ALL PASS (7) | display: ALL PASS (7) |
| `test_opa_mm_corner_draw_2316` (both lists; row S7 turned) | ALL PASS (33) | ALL PASS (30) | ALL PASS (33) | |
| `test_opa_mismatch_sigma_2282` (both lists) | ALL PASS (88) | ALL PASS (70) | | |
| `test_opa_window` (`dcases`) | ALL PASS (128) | | | |
| `test_opa_engine` (`hcases`) | | ALL PASS (321) | | |
| `test_startup_quiz` (both lists) | ALL PASS (901) | ALL PASS (816) | | |

`test_startup_quiz` ran after the bank's last change (06:35:39), `test_issue_stamp` and `issue_stamp.tcl`
once more at 07:27, after the last change of an issue file (07:26, one Limit in 2337). Also on the copy as it stands: `test_registered_banner_1626` `--nogui` ALL PASS (10);
`test_issue_stamp` `--nogui` ALL PASS (102); `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`; `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15m`: `hcases` 590 entries, `dcases`
578, no entry twice, each list ends with `test_no_untitled_litter`, the bank complete with 619 questions, no
entry outside a list.

Once more on the build installed at 07:01:01 (sha256 `61cbb11735aecd26...` before and after the list; 07:24:36
to 07:26:18):

| suite | display | `--nogui` |
|---|---|---|
| `test_opa_process_corner_2337` | ALL PASS (26) | ALL PASS (21), 5 skips |
| `test_opa_font_step_after_device_change_2338` | ALL PASS (7) | |
| `test_opa_mm_corner_draw_2316` | ALL PASS (33) | |

Not run on that build: stock alone (stock did not change), `--logdir`, `test_opa_mismatch_sigma_2282`,
`test_opa_window`, `test_opa_engine`.

Control runs of the 2337 suite on the display arm (`logs/chain.txt`, lines `red` and `mut`):

| what was taken out | result |
|---|---|
| the whole change (the engine and window of `0f6a11679`; the suite as it stood at 06:08, without W5) | 23 FAILED, 2 passed (T1, T3); `--nogui`: 19 FAILED, 2 passed, 4 skips |
| the whole change, the suite as it stands at the end (07:16:33, on the build installed at 07:01:01) | 24 FAILED, 2 passed (T1, T3) |
| the two lines of `opa::_mm_connect` that end a search for the row when the corner changes (`mut connect`) | 3 FAILED (S5 on both simulators, W4), 23 passed |
| the refusal of `opa::design_on` (`mut design`) | 7 FAILED (T7, S2 and S6 on both simulators, W3, W5), 19 passed |
| the note line of `opa::_cmd_body` (`mut note`) | 2 FAILED (S6 on both simulators), 24 passed |
| issue 2338's cure (the copy itself at 06:06, before it was written; the suite without F7) | 2 FAILED (F4, F6), 4 passed |
| the `update idletasks` of the cure (`red_2338_strip.tcl`) | 1 FAILED (F7: `{573x59}`), 6 passed |

### Look cards, as the user types them (tried at 1366x768 with real clicks: `m_look.tcl`, logs `logs/look_f_1366.txt`, `logs/look_drag_1366.txt`, pictures `shots/*.png`; the Gaps name the ones looked at)

**Card M-1 (issue 2337).**
1. From the copy's root: `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_ft_test/schematic/tb_ft_test.sch --norecent`.
2. If the `Tip of the day` is up, press its `Close` (it lies over the transistor).
3. Click the transistor `M_DUT` (the right one), then Tools > `OP Analyzer`. The window `OP Analyzer - M_DUT
   nfet_01v8_lvt` opens; its info line begins `tt`; the row `sigma(dVGS)` reads `5.96m` and, at the right, `2 FETs
   eq size`; `id` reads `959u`.
4. In the row `Environment` click the box `corner` and pick `mc` (the last of the list: scroll down).
   The info line begins `mc (one random draw)`; the row `sigma(dVGS)` has nothing under `now` and the words `not
   in this corner`; `id` reads `978u`.
5. Rest the pointer on the table. The tip's last paragraph: `In the corner mc the model draws its process terms
   at random: every row is for one such draw of this transistor, not for the typical one, and sigma(dVGS) is not
   worked out, as its two transistors would take such draws too; the corner tt makes no draw and gives the
   figure.` Rest it on the info line: `In the corner mc the model draws its process terms at random: every row is
   for one such draw of this transistor, not for the typical one; the corner tt makes no draw.`
6. Right-click the row `sigma(dVGS)` and pick `Set sigma(dVGS) as target`. The line at the window's foot reads
   `sigma(dVGS) cannot be the target in the corner mc, which draws the process terms at random: choose the corner
   tt`; the box `Target` is not ticked; W is still 10.
7. Do what it says: pick `tt` in the box `corner` (the row reads `5.96m` again, the mark is gone), right-click the
   row, `Set sigma(dVGS) as target`: `Target` is ticked, the foot reads `W = 10 gives sigma(dVGS) 5.958m  (1 solve,
   ... ms)`. Now pick `mc` again: `Target` is not ticked any more and the foot reads the sentence of step 6.
8. The design variable. Open the bench's saved state: in the Library Manager click the library
   `sky130_tests_ase` and the cell `tb_ft_test`, and double click the view `ngspice_state1`. The window `Analog
   Sim Environment tb_ft_test` opens; its pane `Design Variables` is empty.
9. Press the strip button `=`; in the form `Add Variable` type Name `MC_PR_SWITCH` and Value `1`, Return. Press
   the strip button `N&>` (Netlist and Run): the window `Simulation Log` ends with `Run: end run ...` and the
   Waveforms window opens.
10. In the design window click `M_DUT`, then Tools > `OP Analyzer`. The info line begins `tt (one random
    draw)`; the row `sigma(dVGS)` has nothing under `now` and the words `not with this variable`; `id` reads
    `899u`. Rest the pointer on the table: the tip's last paragraph is `By the design variable
    `MC_PR_SWITCH=1` the model draws its process terms at random: every row is for one such draw of this
    transistor, not for the typical one, and sigma(dVGS) is not worked out, as its two transistors would take
    such draws too; delete it or set it to 0, run again, then open this window again.` Right-click the row,
    `Set sigma(dVGS) as target`: the foot reads `sigma(dVGS) cannot be the target with the design variable
    `MC_PR_SWITCH=1`: delete it or set it to 0`, whole in view; `Target` is not ticked.
11. Do what the tip says, one step at a time. In the ASE-L window click the row `MC_PR_SWITCH` and press the
    strip button `X` (or double click the row and make its Value `0`, Return). Click `M_DUT`, Tools > `OP
    Analyzer`: nothing has changed, the row still says `not with this variable` (the analyzer reads the last
    run).
12. Press `N&>` again. The analyzer's window, left alone, still has the words. Click `M_DUT`, Tools > `OP
    Analyzer` (the window may stay up): the info line begins `tt` with no mark, the row reads `5.96m` and `2
    FETs eq size`, `id` reads `959u`; `Set sigma(dVGS) as target` now ticks `Target` (`W = 10 gives sigma(dVGS)
    5.958m ...`).
13. Close the ASE-L window. With the variable deleted the state is as it was saved; if you set it to 0
    instead, do not save the state if you are asked. (Not driven: the close of the ASE-L window after a run and
    what it asks.)
14. Close the analyzer's window by its corner. File > `Quit Xschem`: after steps 1 to 7 alone nothing is asked
    (nothing was changed); after a run of steps 8 to 13 it was not driven.

Steps 8 to 12 were driven on 17 December (the last small pass, below) with the real pointer and keys on a
private display 1366x768 with openbox, on a scratch copy of the bench and its saved state loaded as a script's
sheet, not from the start line of step 1: a run from that line would have written its files from my copy of
the tree.

**Card M-2 (issue 2338).** Steps 1 to 3 of card M-1, then:
4. Click the transistor `M_BIAS` (the left one), Tools > `OP Analyzer`: the same window now says `OP Analyzer -
   M_BIAS  nfet_01v8_lvt`. Click `M_DUT`, Tools > `OP Analyzer`: back on `M_DUT`.
5. Press `aA` twice: the window grows with the text at each press (940x561, 1019x609, 1108x633 on this screen)
   and stays whole on the screen. Hold Control and click `aA` twice: it shrinks again (1092x609, 1079x561).
6. Drag the window's lower right corner to another size, press `aA`: the text grows, the size stays. Tools > `OP
   Analyzer` on the other transistor: the size stays; `aA` there: the size stays. Ctrl+click `aA` to go back.
7. Close the analyzer and open it again on `M_DUT` (step 3). Drag its RIGHT edge to the left and press `aA`: the
   width stays and the window grows in height with the text. Ctrl+click `aA`. Tools > `OP Analyzer` on `M_BIAS`,
   then `aA`: now BOTH stay, the text is larger in a window of the same height (a Limit of issue 2338: a window
   made wider or narrower at one edge no longer follows its content after a device change).

What the rehearsal did: every step by real clicks at 1366x768 under openbox (`logs/look_f_1366.txt`): the Tip of the
day's `Close`, both transistors on the sheet, Tools > `OP Analyzer` through the menu bar, the corner list, the
right-click menu and its entry, the box `Target`, the button `aA` with and without Control; the corner list was
scrolled to `mc` by the script, and the width was typed (8, then 10, Return) in `mc` after the refusal: it
solves as ever (`id=781u`, `id=978u`). What stood on the screen is on the cards as the log has it. The first
rehearsal (`logs/look_a_1366.txt`) had no step 2, and its click on `M_DUT` met the Tip of the day (`its place
441,465 lies under {.startup_quiz.why}`): hence step 2. The cure the refusal names was followed right after it
(step 7 of card M-1): `tt` picked, the row is the target, `W = 10 gives sigma(dVGS) 5.958m  (1 solve, 21 ms)`.
Step 6 of card M-2: in the look of 06:20 no real drag of the frame took and the size was written
by the script; in the last look (`logs/look_drag_1366.txt`, 07:23) a real drag at the frame's lower right
corner made 940x561 into 871x601, and that size stayed through `aA`, Tools > `OP Analyzer` on `M_BIAS`, `aA`
there and two Ctrl+clicks (`asks 1019x609`, `1108x633`, `940x561`; the window 871x601 at 425,33 each time). The session logs of these starts were `/home/analog/t15/m/Xschem.log*`, not `/tmp` (removed at the end);
the sheet was not modified (`sheet modified=0` at the end of each look).

### What changed that nobody asked for (against the code of `0f6a11679`)

* In a corner that draws the process terms no second ngspice runs beside the device's own (it was started in
  every corner).
* A search for the row that is on ends when such a corner is chosen (card C3).
* The corner's switches are read for every model at every load of the models, not only for a model with a draw
  under the mismatch switch: the first reading of a very large library costs its time once for every model
  (the Limit of issue 2316, corrected).
* In `mc` the table's tip is two paragraphs longer (finding F3 says where it then lies on a 1366 screen).
* After a device change the window follows its content in every respect again, as a new window does, not only
  at the font button: it takes the size the new device's content asks for (card C8).
* `opa::mm_note` has its third element in `mc` too; its readers take elements by index.
* Nothing else: no C, no line that writes to a sheet, to the undo list, to the session log or to a state.

### Neighbouring states (`m_states.tcl`, `logs/states_end.txt`, a private display; and the engine rows)

Driven by rows on both simulators (the engine): an analyzer OPENED in `mc` (S1); `tt` chosen and `mc` again, the
second ngspice started and stopped with the corner (S4); a search for another row in `mc` (S3); a corner that
draws both (S7); `mc` reached through `corner=` of a command on a device of `tt`, and the kept analyzer used by
the next command (S6); no display at all (the `--nogui` arm: T7 and S1 to S7, where the refusal is an error of
`opa::design_on` and of `op_design`, and the note a line of `op_analyze`). In the window, by real clicks (the
look): a width typed in `mc` after a refused target (solves as ever), the corner changed under a search and
back. With the session log on (`--logdir`): both suites as on the display arm; nothing of the item writes a
line of the session log, touches the sheet or the undo list. Two analyzer windows: rows F6 (the second made by
script).
By a probe in an xschem with the bench loaded, on a private display at 1366x768 (`m_states.tcl`,
`logs/states_end.txt`; the controls' own commands, not real clicks): the window OPENED in `mc` (no figure, the
words, the mark; the tip's last two paragraphs are the two sentences); `Mark` there (the ref column takes the
empty value: no figure, no change shown); `Reset to sim` (comes back to `mc`, the state it was opened in, with
no figure); the box `gate tied to drain` ticked in `mc` (the tip's paragraph about the diode-connected pair
stands before the reason); the corner list walked `tt`, `mc`, `tt_mm`, `mc`, `tt` (5.96m and no mark; no
figure and the mark; 5.96m and the mark; no figure; 5.96m and no mark: nothing sticks); the refusal at text
size 12 (979 of 1092 px: whole); a window made 700 wide (the refusal needs 818 of 684 px and is cut, the
words' column is out of view: both in the issue's Limits); the row switched off by a script (`opa::mm_on 0`:
the words stay `switched off`, no mark, and a target without a value is told what it is told in every corner).
The two commands typed as lines: `op_analyze M_DUT corner=mc output=sigma(dVGS),id` prints the note and
`sigma(dVGS) = ?`; `op_design ... measure=sigma(dVGS) target=2m knob=W` ends with the refusal as its error;
`op_design ... measure=gm target=4m knob=W output=sigma(dVGS)` searches (`W = 9.085 gives gm 3.999m`) and
prints the note; `op_analyze M_DUT output=sigma(dVGS),id` in `tt` prints `5.96m` and no note. The sheet was
not modified.
Not met by this item: a second ASE-L session window, a campaign under way, a block one level down, a read-only
sheet or library (the analyzer reads the sheet and writes nothing in any of these doors); an older saved state
or session log (nothing stored or typed is read another way).

### What I searched before building (COMMON.md, points 76, 86, 96, 118)

`/usr/bin/grep -rlE 'MC_PR_SWITCH|process terms|corner .mc.|font_step|font button' doc/claude/issues`: 2315,
2316 and 1368 (the Results Display Window has no text-size control: another window). No issue with the marks
`THE RULING IS STILL THE USER'S` or `leave ... for me` names the OP Analyzer. `tests/headless/owed.sh show`
(read only): the open entries that name the OP Analyzer are about `Apply to sheet`, `Stop` and issue 1970's
entry sentence; none about a corner, the mismatch row or the window's size. `tests/` searched for
`MC_PR_SWITCH` (five suites; the two that set it to 1 are 2316's fixtures `both` and `named`), for
`_mm_drawn|_mm_switch|mm_note|_mm_connect|one random draw|draws its mismatch at random` (2282's and 2316's
suites, `src/startup_quiz_bank.tcl`, the spec), for `opaw::build` (no suite reads its text) and for a suite
that reads `src/opa_window.tcl` as text for the word `update` (none). The quiz proofs of `opa-mm-corner-draw`
name three pieces of text that are still where they were.

## Join

* `tests/run_regression.tcl`: one line in `hcases` (`"headless/test_opa_process_corner_2337" \`) and two in
  `dcases` (that one and `"headless/test_opa_font_step_after_device_change_2338" \`), each after
  `"headless/test_opa_mm_corner_draw_2316" \` and before `test_no_untitled_litter`.
* `src/startup_quiz_bank.tcl`: one entry, `opa-process-corner-no-sigma`, right after `opa-mm-corner-draw`. Its
  proof quotes `not in this corner` in `opa::_mm_process`, `opa::_mm_process $ctx` in `opa::_mm_connect`,
  `dict get $A($id,mm) process` in `opa::design_on` and `draws its process terms at random` in
  `opa::_mm_drawn`: all lines of this item alone.
* No neighbour of this batch changes `src/opa.tcl` or `src/opa_window.tcl`. `raise_toplevel`
  (`src/xschem.tcl`, a neighbour's file) is read, not changed: if a neighbour changes what it writes for a
  mapped window, rows F4, F6 and F7 are the ones to run.

## Gaps I know of

* **Driven by a script and not by keys and clicks** (COMMON.md point 121): the target list with
  another row the target (row W5: the list's own event, generated); the knob doors with a target waiting (read
  only: they call `opa::design_on` like the others); a switch-on that waited for a solve (read only:
  `opa::_run_deferred` writes the error to the status line); the second analyzer window (a script is the only
  way to have one); `Reset to sim` and the box `gate tied to drain` (their own commands invoked, `m_states.tcl`).
  The two commands were run as typed lines in an xschem with the bench loaded (`m_states.tcl`, part 7), not
  typed into the Command window.
* **Not driven at all**: a bench whose own saved ASE-L state is in `mc` (the window opened in `mc` through the
  default models stands for it); the 20 V and 16 V transistors and any PMOS in `mc` (their case is read by row
  T2 as text: a plan of the scan with no draw under the switch); the binned sky130 library; a library whose
  process switch is on and that draws nothing (a Limit).
* **Not run**: the whole regression (the driver's); stock alone on the `--logdir` arm; the suites of 2282 on
  `--logdir`; `test_home_isolation` (no launcher was added to the tree: both suites are sourced by the drivers
  that arm the test home).
* **Seen red wholesale, not singly**: rows T2, T4, T5, T7, S1, S4, S7, W1, W2 (over the code as it was). Seen
  singly with one piece taken out: S5 and W4 (`mut connect`), the refusal's rows (`mut design`), S6 (`mut
  note`), F7 (the first cut). Rows F4 and F6 were seen red on the copy itself before the cure was written.
* The pictures `shots/f_1366_1_open.png` to `_9_font_back.png` were made; looked at: `a_1366_5_mc_refused`,
  `f_1366_3_mc_tip`, `f_1366_4_mc_info_tip`, `f_1366_6_tt_target`, `f_1366_7_mc_search_ended`,
  `f_1366_8_font_grown_after_device_change`, `f_1366_1_open`, `f_1366_9_font_back`,
  `drag_1366_10_hand_size_kept` (the size made by a real drag), `drag_1366_11_mc_target_box_tip` (the state `mc`
  with the refusal). NOT opened: `f_1366_2_mc` and `f_1366_5_mc_refused` (the same two states are on
  `drag_1366_11` and `a_1366_5`), `f_1366_10_hand_size_kept` (the size written by the script), `drag_1366_1_open`
  and the other pictures of the first rehearsal (`a_1366_*`).
* **The user's own screen** (the Windows X server) was not used: every look is on a private Xvfb with
  openbox at 1366x768. A look of theirs is owed for the row, the refusal and the grown window (cards M-1 and
  M-2); no entry was written to the owed ledger (it is outside what this builder writes).

## Findings

### F1. After `aA`, `aA`, Ctrl+`aA`, Ctrl+`aA` the window is wider than at first (older; LOW; not cured)

940x561 at first, 1079x561 after two presses up and two down (1092x609 in between where the way up had
1019x609): the content asks for that width (`asks 1079x561`), so it is the table's columns that keep what the
larger text gave them, not the window's size that sticks. Before and after a device change alike, on the code
of `0f6a11679` too (`logs/font_before_1366.txt`, part A). A device change now puts it right as a side effect
(the table is built again: `sizes seen {1079x561 940x561}`). Rows F1 and F4 read the height on the way down and
the size on the way up, for that reason. To see it: open the analyzer, press `aA` twice, Ctrl+click it twice.

### F2. A window sized by hand that the window manager had pushed up comes back 7 pixels lower after a device change (older; LOW; not cured)

1000x640 written on a 1366x768 screen: openbox holds it at 257,123 (its status line's bottom 759). After Tools
> `OP Analyzer` on the other transistor it stands at 257,130 (766 of 768): the place `raise_toplevel` read and
wrote back. The same before the cure (`logs/font_before_1366.txt`, part D). Not on this item's road beyond the
proc it shares.

### F3. In `mc` the table's tip is two paragraphs longer, and at the window's first place on a 1366 screen it lies under the table (this item's text meeting issue 2315's rule; LOW)

The tip in `mc` is 426x263 (the look: `tip {819 452 1245 715}`), 4 pixels wider than the tip the earlier look
measured in `tt_mm` (422): a paragraph of mine wraps a little later. Openbox opens the window at x = 425 on that
screen, where a tip of 422 has its room left of the window "exact to the pixel" (R15-Q's words) and one of 426
has not; above the table there is no room either, so `opaw::tip_place` takes its last place, under the table:
over the right half of the Environment row, of the Design row and of the status line, while the pointer rests
on the table (picture `shots/f_1366_3_mc_tip.png`, looked at; the tip is whole on the screen). A move of the
pointer takes it away, and after the right-click menu no tip comes (issue 2315), so the refusal of `Set
sigma(dVGS) as target` is read. With the window anywhere else the tip stands beside it. The rule is 2315's and
is not changed here; a narrower wrap for long tips would be its cure.

### F4. The box `Target`'s own tip and the status line (older; measured in the last look)

No defect. The box has a tip of its own (`Design mode: the tool changes the knob ...`), and a tip of a
control near the bottom could lie over the status line just when the refusal is written there. Measured with
real clicks (`logs/look_drag_1366.txt`): in `mc`, the row in the list, the box clicked and the pointer left on
it for three seconds: no tip comes (a press takes the tip away and only a new entry of the pointer arms it:
`opaw::tip`'s bindings), the box is unticked again, and the status line (`433 569 1357 590`) carries the
sentence whole (818 of 924 px, it ends at x = 1251). Picture `shots/drag_1366_11_mc_target_box_tip.png`,
looked at.

### F5. Siblings not measured: the Calculator and the Results Display Window

Both have a font button (`calc::font_step`, `rdw::font_step`) and both are brought to the front through
`raise_toplevel` while they are mapped (`src/calculator.tcl`, `src/rdw.tcl`), which is what pinned the OP
Analyzer's size. Whether their windows then stop following their content is NOT measured here (other windows,
other files, and each sets its own geometry elsewhere). The probe: open the window, bring it to the front
again by its own door (key 7's sibling for the Calculator; a second print for the Results Display Window),
press its font button, and compare `winfo width`/`winfo height` with `winfo reqwidth`/`winfo reqheight`, as
`m_font.tcl` does for `.opa`.

### F6. A window sized by hand keeps its size when the text grows, and then cuts its right edge (older; LOW; kept as the brief asks)

The brief keeps the hand-made size. Seen in the last look: 871x601 by a real drag, then text size 12 on
`M_BIAS`: the content asks 1108x633, the window stays 871 wide, the Environment row ends at `T` (the corner
list is out of view) and the status line is cut; the top row's buttons are all in view (picture
`shots/drag_1366_10_hand_size_kept.png`, looked at). The same on the code of `0f6a11679`
(`logs/font_before_1366.txt`, part B: 1000x640 kept where the content asks 1108x633). Ctrl+`aA` or a drag
puts it right. Whether a window sized by hand
should grow when its content no longer fits is a choice nobody asked this item to make.

### F7. In a window dragged narrower than its table the rows' words are out of view (older; LOW)

At 700 wide the last column of the table is 0 px (`logs/states_end.txt`, part 5): `not in this corner` is not
seen, as `2 FETs eq size` is not; the row is then empty with nothing beside it and the tip is where the reason
stands. In issue 2337's Limits.

## What the driver must decide

Each is a choice the brief did not spell out, as a confirm card: asked; chosen; the other option; how to undo.

* **C1, the words in the row.** Asked: "in a few words that it is not worked out in such a corner". Chosen:
  `not in this corner`. Other: `no figure in this corner`, `not worked out here` (`not worked out` alone is
  taken: it is what the row says when the second ngspice has no answer). Undo: the one literal in
  `opa::_mm_process` (and `WORDS` in the suite, the quiz question, the issue file).
* **C2, the three sentences' wording** (the tip's, the refusal, the note of `op_analyze`): as quoted under "What
  is built". The refusal is short on purpose: it is 818 of the status line's 924 pixels at the window's first
  size (row W3 measures it), and one line is all that line has. Other: a longer refusal that also says "the row
  has no figure there". Undo: the literals in `opa::_mm_process` and `opa::_cmd_body`.
* **C3, a corner change that meets a search for the row.** Asked: "a search for a figure the window no longer
  shows is refused before it starts ... nothing else of design mode moves"; the brief names the doors that start
  one, not the corner box with one on. Chosen: design mode goes off at the load of such a corner, the knob keeps
  what the search left, and the refusal is the status line of the solve that follows (rows S5, W4). Other: leave
  design mode on; the search then runs its solves on a row that has no value and ends with its own words
  (`... is not reached ...: no value of sigma(dVGS) at W = ...`), the box `Target` ticked and red. Undo: the
  four lines in `opa::_mm_connect` that call `opa::design_off` and set the held sentence (control run
  `mut connect`: rows S5 and W4 red).
* **C4, where the refusal stands.** Asked: "SEEN where the designer looks". Chosen: the window's status line,
  under the Design row, where every refusal of that row stands today (`... has no value right now: type the
  value you want as the target`); nothing new is put up. Other: the Design row's own words beside `Stop`. Undo:
  nothing to undo (no new place was made). Finding F4 is about that line and a tip.
* **C5, a corner that draws BOTH kinds.** Asked: "a corner that draws the process terms". Chosen: the row has
  no figure there too (it is the same wrong figure: 4.3889 and 4.9474 mV), and the landed sentence stays word
  for word; row S7 of 2316's suite is turned (above). Other: keep the figure where the landed sentence already
  warns of "every row". Undo: `opa::_mm_process` answers `{}` where the mismatch switch is on too.
* **C6, for which models the process sentence is said.** Chosen: for every model in such a corner, whatever the
  scan of its mismatch terms found (the process terms are drawn outside the sub-circuit the scan reads), so
  also for the 20 V and 16 V transistors; their row keeps its own words (`mismatch model not read`). Other: only
  where the scan read the model. Undo: the first test in `opa::_mm_drawn`.
* **C7, the note of `op_analyze`.** Chosen: one `note:` line, only when the row was asked for and only for this
  reason; a row with no figure for another reason prints `?` and no note, as before (wider would change what
  the command says for every model without a mismatch term). Other: a note for every reason. Undo: the block
  in `opa::_cmd_body` (control run `mut note`: row S6 red).
* **C8, issue 2338: how a size made by hand is told, and how far the window follows its content.** Asked: "the
  smallest cure: after a device change the button grows and shrinks the window as it does before one". Chosen:
  the window is taken as sized by hand when it is not exactly as large as its content asks at the rebuild; a
  window at its content's size is given back to its content, so after a device change it follows its content in
  every respect, as a new window does (the button, longer words in the row, another device's content), and one
  `update idletasks` in `opaw::build` keeps it from being a strip for a moment. Other: leave the written size
  and give it back only when the button is pressed (then the window obeys the button and nothing else, as
  before). Undo: the `own` lines in `opaw::build`.
* **C9, the quiz.** One question for part 1 (`opa-process-corner-no-sigma`, topic `OP Analyzer, matching`: two
  questions before, three now; explanation 387 characters). None for part 2: a designer is not asked about a
  button that does what it says.
* **C10, a model whose row has words for another reason.** Chosen: the model's reason first (`no mismatch
  model`, `mismatch model not read`) in every corner; a search for such a row is told in `mc` what it is told
  in `tt`. Other: the corner's words first. Undo: the order of the two tests in `opa::_mm_connect`.

## About my own runs

* **Time.** Started 05:51:28; the last tree file was written at 07:26 (one Limit added to issue 2337's file; the last file a suite reads at 06:17:27, the quiz bank at 06:35:39); this receipt at 07:29 by
  `date`. Waits behind the guard (it holds a start while the load is 14 or more): 15 waits, 3482 s in all (58 minutes; the longest 18 minutes), as `logs/guard.log` has them. From the
  start to this receipt 98 minutes by the clock, the waits included (I wrote while the starts stood).
* **One process tree at a time**, each start `sh ok_to_run.sh && nice -n 15 ionice -c 3 ...` with
  `TMPDIR=/home/analog/t15/m`, `env -u DISPLAY AUDIT_DISPLAY=private`, through `run_suites.sh` or
  `gated_xschem.sh`, under a `timeout`; the starts were queued by small runners (`q1.sh` to `q10.sh`), each
  waiting for the one before. No `kill`, no build, no commit, no sub-agent, nothing typed round the guard.
* **Slips of mine.** (1) The engine's change was written before the 2337 suite: its rows were seen red
  afterwards over the files of `0f6a11679` kept in `before/`. The first such run (06:06) was no clean "before":
  reading the old file over the new one leaves the NEW procs defined, so T4 passed; repeated at 06:08 with the
  two new procs taken away (`red_2337.tcl`). Rows F4 and F6 of 2338 were seen red on the copy itself before
  its cure was written. (2) My first cut of 2338's cure made the window a strip of 573x59 for a moment at
  every device change; found by my own probe of the sizes on the way, cured (`update idletasks`), row F7 holds
  it. (3) Row T1 first said that `mc` stands before `tt` in the tree's library: untrue (`tt` is first), found
  by the row's own red; S4 first compared a figure at another width; both corrected before any run that
  counts. (4) A `sleep 150` of a poll outlived the tool's limit and ran on as a background wait of 30 s more;
  it started nothing. (5) Runner `q7.sh` gave up after its 40 minutes (`q6 had not ended`): a named end; its
  work went to `q8.sh`.
* **Shared places.** `/tmp/Xschem.log*`: the newest file before my first start and after my last is `16
  22:30:27 /tmp/Xschem.log.7`: no start of mine wrote there (the looks' session logs were
  three files `Xschem.log*` in my own `TMPDIR`, removed at the end by their full names: the folder is empty). No folder `/tmp/xschem_emergencysave_*` was listed or removed; no start of
  mine ended at its `timeout`. Autosave files in the copy (`*~.sch`, `*~.sym`, outside
  `tests/headless/.scratch`): 0 at my start, 0 at my end. Nothing of the tree was saved; `git status
  --short` shows the eight changed and five new files of this item (this receipt among them) and nothing else. Nothing written under
  `/home/analog/dev`, `/home/analog/private`, `/mnt/c`, `~/.xschem`, `~/.spiceinit` or any ngspice tree; the
  build `.../build-ver_55/src/ngspice` was never run.
* **Two lessons for `doc/claude/TEST_LESSONS.md`, not written there** (a shared file): a "before" run made by
  reading the old Tcl over the new must also take away the procs the change ADDED; and `raise_toplevel` on a
  mapped window writes its geometry back, after which the window no longer follows its content
  (`wm geometry $w {}` gives it back).

## Repair pass (17 December)

After the second reading (`/home/analog/gbs15/driver/verify15_M.md`) and the driver's eleven rulings on it
(`/home/analog/gbs15/R15/rulings15_M.md`). Same builder, same copy (uncommitted on `0f6a11679`). Started 09:09:01
by `date`. Probes, runners and logs of the pass are in `/home/analog/gbs15/R15/M/` beside the first pass's
(`logs/chain.txt` has one line per start, from `q11 begins` on).

**Procs changed in this pass** (`src/opa.tcl`): `opa::_mm_switch` (now the first two answers of the new
`opa::_mm_switch_src`, which reads the head line by line and says which setting holds), `opa::_mm_switch_values`
(an option: the setting as the line has it), `opa::_mm_drawn` (its pieces moved, word for word, into the new
`opa::_mm_drawn_parts`), `opa::_mm_process` (a line of the bench named), `opa::_mm_connect` (keeps the tip's
paragraph). **Added**: `opa::_mm_switch_src`, `opa::_mm_drawn_parts`, `opa::_mm_place`, `opa::_mm_tip`,
`opa::mm_tip`. (`src/opa_window.tcl`): `opaw::rows_tip`. **NOT changed**: `raise_toplevel` and
`raise_activate_toplevel` (`src/xschem.tcl` is the base's text), `opaw::build` (the first pass's cure stands as
it was). Beside them: rows in the two suites of the item, rows T5 and T9 of
`tests/headless/test_opa_mm_corner_draw_2316.tcl` turned, the proof of the quiz question (one proc's name), the
issue files 2337 and 2338, the spec's bullet.

### Rulings 1 to 4: the shared proc is NOT changed; the stop of ruling 4 was reached

Ruling 4 was measured first, on the tree before the item, and then with the shared proc as ruling 1 words it.
**Three callers change in a way a designer sees, so `raise_toplevel` is as it was, the item's own cure in
`opaw::build` is kept as it was built (its `own` lines stay), and the family is a card for a later part.**

Private Xvfb 1366x768 with openbox (the probe's first line says `window manager: openbox`), the user's settings
file `sky130A/cadence_style_rc` read at the start, the bench `tb_ft_test` in a scratch copy. Probe
`/home/analog/gbs15/R15/M/m_callers.tcl`; "as it is" = the tree before the item, `/home/analog/g15q`, run through
its own launcher (`logs/callers_before.txt`, `logs/callers_before2.txt`); "place only" = the same tree with the
shared proc as it would be written (`trial_raise.tcl`: the place written back, never the size) read into the
probe's interpreter, no file changed (`logs/callers_before_trial.txt`). The same table on my copy, whose
`src/xschem.tcl` is the same text (`logs/callers_copy.txt`): every size the same as "as it is". Each door is the
product's own command for it; real keys and the real pointer where the table says so. "Follows" = a frame that
asks 40 pixels more in width and 30 in height was put into the window after the last step and taken out again.

| window | its door (the raise), then its content's next change | before the raise | after the raise: as it is / place only | after the content's next change: as it is / place only | follows its content then: as it is / place only | |
|---|---|---|---|---|---|---|
| `Add Pin` | its key's command a second time while the form is up (`addpin::open`); then a letter typed in the name field (real key), which changes the form's message | 539x133 at 826,291 | 539x133 / 539x133 | 539x133 (its content asks 498x133) / **498x133** | no / yes | **differs later, seen**: 41 pixels narrower |
| `Add Wire Label` | the same (`addlabel::open`) | 616x154 at 749,291 | 616x154 / 616x154 | 616x154 (asks 396x154) / **396x154** | no / yes | **differs later, seen**: 220 pixels narrower |
| a design window, maximized | the window list's entry (`ase::ui::raise_window_entry`); then maximized taken off | 1366x719 at 0,49, maximized | 1366x719 at 1,50 / **1366x689** at 1,50 (no longer maximized in both) | 1366x719 / 1366x689 | no / no | **differs at the raise**: 30 pixels lower |
| the Command window | its door a second time (`ciw_create`); then its text size two up (`ciw_set_font_size`) | 819x334 at 546,20 | 819x334 / 819x334 | 819x334 / 819x334 | no / yes | the same sizes; it would follow a content that asks more |
| ASE-L's session window | Escape (real key) ends Select On Design after one net was picked (`ase::ui::sod_end`); then a second net picked | 1047x546 at 1,217 | 1047x546 / 1047x546 | 1047x546 / 1047x546 | no / yes | the same sizes; it would follow |
| the Library Manager | its key's command while it is up (`libmgr::raise_to_front`); then its first library clicked (real) | 760x460 at 605,303 | 760x460 / 760x460 | 760x460 / 760x460 | no / no | the same |
| the Waveforms window, at the size it comes with | opened again (`wviewer::open`); then a graph added | 683x652 at 61,113 | 683x652 / 683x652 | 683x652 / 683x652 | no / no | the same |
| the same | Plot from the Calculator (`calc::viewer_front`); then a graph added | 683x652 at 61,113 | 683x652 / 683x652 | 683x652 / 683x652 | no / no | the same |
| a design window of 1307x1040 | the window list's entry; then the toolbar hidden | 1307x1040 at 1,50 | 1307x1040 / 1307x1040 | 1307x1040 / 1307x1040 | no / no | the same |

For comparison, a NEW form before any raise, in both: `Add Pin` 539x133 becomes 498x133 at its next message, `Add
Wire Label` 616x154 becomes 396x154: the form's width is its message's. With the place only, a form brought
forward a second time goes on doing that; as it is, it stands at the width it had.

**Nine lines driven: four the same in every column, two the same in size but following their content where
they stood, three that differ in a way a designer sees (one at the raise, two at the next change).** NOT
measured: the Waveforms window after a real drag (both doors): the drag of its right edge and the window
manager's own drag (Alt and the right button) did not take on that window (`took=0` in four starts); the forms
`Create Instance`, `Save As` and `Copy` and the viewer's other callers (`wviewer::browser_descend_path`,
`wviewer::wave_sch_restore`, `wviewer::waves_to_schematic`), which the ruling does not name. The sheet was not
modified in any start (`sheet modified=0`).

What follows from the stop:

* **Ruling 1**: not built. The proc as it would be written is `/home/analog/gbs15/R15/M/trial_raise.tcl` (one
  line differs from the tree's: the place alone is written back). It was only ever read into a probe's
  interpreter; no file of a tree held it.
* **Ruling 2**: not built; `opaw::build` is the first pass's. (With the shared proc changed the analyzer would
  need its content laid out before its raise: the second reading's measurement, not repeated.)
* **Ruling 3**: (a) the Results Display Window's row and (b) the analyzer's row after a drag of ONE edge are NOT
  in the suite: both are red while the shared proc is as it is (the second reading's figures: 893x498 stays
  where the content asks 890x493; 871x561 stays where it asks 1019x609; the look below shows (b) with a real
  drag in the user's form), and a red row cannot be registered. (c) holds as rows F2 and F3; their comment and
  names now say what the script writes (a size in both directions) and that no row drives a drag of one edge.
* **The Limits** of issue 2338 say all of it: the one-edge window, the family with the three lines above, and
  the three that ruling 8 names.

### Ruling 5: the tip is one paragraph for the corner

`opaw::rows_tip` has, where the process terms are drawn, ONE paragraph after the row's own (`opa::mm_tip`, made
by `opa::_mm_tip` from the same pieces as the other sentences): the sentence about the device's own rows, the
missing row with its reason, the way out. The paragraph on how the figure is worked out (`Both drains are held
...` / `Gate tied to drain ...`) is not said there: the row has no figure. In `mc`:

    In the corner mc the model draws its process terms at random: every row is for one such draw of this
    transistor, not for the typical one, and sigma(dVGS) is not worked out, as its two transistors would take
    such draws too; the corner tt makes no draw and gives the figure.

In a corner that draws both: `In the corner both the model draws its mismatch at random: every row is for one
such draw of this transistor, not for the typical one, and sigma(dVGS) is not worked out, as the process terms
are drawn too; the corner tt makes no draw and gives the figure.` The info line's tip, the refusal and the note
of `op_analyze` have the words they had.

**The acceptance, measured** (`m_tip.tcl`, `logs/tip_after.txt`, pictures `shots/tip_after_size*.png`): a private
Xvfb 1366x768 with openbox, the analyzer on `M_DUT` where the window manager first puts it, the real pointer
resting on the row `sigma(dVGS)`:

| text size, the window at | corner | the tip, before this pass | the tip now |
|---|---|---|---|
| 11, 346,154 (1019x609) | `tt_mm` | 472x236 at 753,0, above the table | the same |
| the same | `mc` | 470x293 at 753,475: over the table's last rows, the Environment row, the Design row and the status line (the second reading's figure) | **470x217 at 753,0**, above the table, four paragraphs |
| the same | a corner that draws both | 470x293, the same place as `mc` | **469x217 at 753,0**, above the table |
| 10, 425,202 (940x561) | `tt_mm` | 422x212 at 0,261, left of the window | the same |
| the same | `mc` | 426x263 at 819,452, under the table (my first look) | **422x195 at 0,261**, left of the window |
| the same | a corner that draws both | (not measured) | 422x195 at 0,261 |

So at text size 11 the tip in `mc` and in a corner that draws both is 19 pixels lower than the tip in `tt_mm`
and stands where that one stands; it lies over nothing of the Design row and the status line at either size.
The picture `shots/tip_after_size11_mc.png` was looked at. Row W6 of the suite holds the two heights and the
place against `tt_mm`'s on whatever screen the suite runs.

### Ruling 6: a line of the bench that sets a switch

**Measured first, on both simulators** (`m_bench.tcl`, `logs/bench_first.txt`; nfet_01v8 4/0.5, seed 1; the
drain current tells which setting the simulator follows: `tt` 4.0446 uA on both, `mc` 4.0425 uA on the latest
build and 4.0807 uA on stock, `tt_mm` 4.4532 uA on both):

| head, in this order | latest: id / the row | stock: id / the row | the simulator follows | the window said before |
|---|---|---|---|---|
| `.lib tt`, then `.param MC_PR_SWITCH=1` | 4.0425 uA / 4.3889 mV | 4.0807 uA / 4.9474 mV | the line | nothing; a wrong figure |
| `.param MC_PR_SWITCH=1`, then `.lib tt` | 4.0446 uA / 3.936 mV | 4.0446 uA / 3.936 mV | the corner | nothing (right) |
| `.lib mc`, then `.param MC_PR_SWITCH=0` | 4.0446 uA / 3.936 mV | 4.0446 uA / 3.936 mV | the line | nothing (right) |
| `.param MC_PR_SWITCH=0`, then `.lib mc` | 4.0425 uA / 4.3889 mV | 4.0807 uA / 4.9474 mV | the corner | **nothing; a wrong figure** (the first pass's words of `mc` were taken away by such a line) |
| `.lib tt`, then `.param MC_MM_SWITCH=1` | 4.4532 uA / 3.936 mV | 4.4532 uA / 3.936 mV | the line | nothing (the row is right; the device's rows are one draw) |
| `.param MC_MM_SWITCH=1`, then `.lib tt` | 4.0446 uA / 3.936 mV | 4.0446 uA / 3.936 mV | the corner | nothing (right) |
| `.lib tt_mm`, then `.param MC_MM_SWITCH=0` | 4.0446 uA / 3.936 mV | 4.0446 uA / 3.936 mV | the line | nothing (right) |
| `.param MC_MM_SWITCH=0`, then `.lib tt_mm` | 4.4532 uA / 3.936 mV | 4.4532 uA / 3.936 mV | the corner | nothing; the mark of issue 2316 was missing |
| `.lib tt`, `.param sw=1`, `.param MC_PR_SWITCH=sw` | 4.0425 uA / 4.3889 mV | 4.0807 uA / 4.9474 mV | the line (a name) | nothing; a wrong figure: stays a Limit |

So on both simulators the LAST setting in the order of the text holds, a library's or the bench's. Built:
`opa::_mm_switch_src` reads the head in that order (it used to read the libraries first and to answer `?`
wherever a line of the bench and the corner disagreed), and where a line of the bench is the setting that
holds, every sentence names the line (`opa::_mm_place`) and the way out is to take it out:
`By the bench's line `MC_PR_SWITCH=1` the model draws its process terms at random: every row is for one such
draw of this transistor, not for the typical one; take the line out`; the row's words are `not with this line`;
the refusal `sigma(dVGS) cannot be the target with the bench's line `MC_PR_SWITCH=1`, which draws the process
terms at random: take the line out`. The mismatch switch is cured by the same lines: the mark `(one random
draw)` and the sentence of issue 2316 are said with the line named. A setting that is no plain number says
nothing (a Limit, written).

**Row T6, turned.** It held that nothing is said where a line of the bench and the corner set the process
switch two ways. It proves now: a line AFTER the corner's line holds (set to 1 in `tt`: the words of a line,
the three sentences with the line named; set to 0 in `mc`: nothing said), a line BEFORE it counts for nothing
(`tt`: nothing; `mc`: the corner's words as ever). Row T6b holds what is still not said (a name in braces in a
library, a name on a line of the bench) and the mismatch switch by a line. Rows S8 hold on each simulator that
the simulator does follow that order (the drain current to six figures). In the suite of issue 2316, row T5's
last term and row T9's third term turned the same way (a line of the bench that sets the mismatch switch to 1
now gets the sentence, with the line named), and T9 keeps its "no corner's name" case with a library's corner.

### Rulings 7 and 8: the papers

* Card M-1 step 4: `mc` is the last of the list (49 of 49 in the user's form); step 5: the tip's one paragraph.
* Card M-2 step 6: written as the tree does it, since the family is not cured: a drag of the corner keeps
  both directions; a drag of ONE edge keeps that direction and the other follows the text until the window is
  moved to another device, and keeps both after (a Limit of issue 2338). Ruling 7's wording of this step
  presumed the cure.
* Issue 2337's table: the figures are named as those of one device in one corner file with one seed; the
  second reading's figures of the tree's own `mc` section, of seed 2 and of the bench stand beside them; "in
  every bench" is gone.
* Row F5 of the 2338 suite asserts that the grown window is in view before a device change and after one
  (`{1 1}`), and prints a `skip:` on a screen that has no room for the grown window.
* Issue 2338's Limits: the one-edge window; the family; some pixels lower after a device change (with the
  second reading's figure at 1920x1080); wider after two steps up and two down; a window sized by hand keeps
  its size when the text grows and cuts its right edge. Issue 2337's Limits: the bench's line and what is
  still not read; the tip.

### What this pass overtakes of the first pass's text above

The findings named here are the first pass's own ("Findings", above), not the second reading's.

* F3 (in `mc` the tip lay under the table) is cured by ruling 5. F1, F2, F6 and F7 are Limits of their issue
  files (ruling 8). F5 (the siblings not measured) is answered by the second reading: the Results Display
  Window is of the family, the Calculator is not; both are in the Limits of issue 2338. F4 (the box `Target`'s
  own tip and the status line) stands as written; no ruling names it.
* "What changed that nobody asked for", fourth bullet (`In mc the table's tip is two paragraphs longer`): now
  one paragraph in place of the paragraph on how the figure is worked out, and the tip is lower than in `tt_mm`.
* The first pass's rows table: W1 is turned; rows T6b, T8, S8 and W6 are new beside it; row T6 is turned. The
  counts of "What I ran" above are the first pass's; this pass's are below.
* Cards C1 to C10 stand as built (ruling 9). C8's wording is as it was: the shared proc is not changed, so the
  analyzer's cure is still the one C8 describes.
* The join (ruling 10) is the driver's: `tests/run_regression.tcl` is the first pass's, byte for byte (compared
  with `/home/analog/gbs15/R15/snap_M1/tests/run_regression.tcl`).

### The rows of this pass, and how each was seen red

On the copy as it stood, the engine and the window not yet changed (`md5sum` of `src/opa.tcl` `b5047845b513`,
of `src/opa_window.tcl` `95bfffcd6314`, the same before and after the runs; `logs/chain.txt`, lines `red2`):

| suite, arm | result | red |
|---|---|---|
| `test_opa_process_corner_2337`, display | 8 FAILED, 23 passed | T6, T6b, T8, T7, S8 on both simulators, W1, W6 |
| `test_opa_mm_corner_draw_2316`, `--nogui` | 2 FAILED, 28 passed | T5, T9 |
| `test_opa_font_step_after_device_change_2338`, display | ALL PASS (7) | none: F5 asserts now what it compared before, and no new row of ruling 3 is in the suite (card R2) |

| row | what it holds now |
|---|---|
| T6 (turned) | a line of the bench that sets the process switch counts at its place in the head: after the corner's line it holds (1 in `tt`: the words of a line and the three sentences with the line named; 0 in `mc`: nothing said), before it it counts for nothing |
| T6b (new) | still not said: a name in braces in a library, a name on a line of the bench; the mismatch switch by a line of the bench: the sentence with the line named after the corner's line, the corner's own before it |
| T8 (new) | the tip's one paragraph in the tree's `mc`, in a corner that draws both, with a line of the bench; none in `tt` and `tt_mm` |
| T7 (one term added) | the analyzer in `mc` carries that paragraph (`opa::mm_tip`) |
| S8 (new, each simulator) | `tt` with the line after the corner's: the drain current is the one of `mc` to six figures, no figure in the row, the line's words and sentences, a search refused with the line's sentence; the line before the corner's: the current and the row's figure of `tt`, nothing said |
| W1 (turned) | in `mc` the tip of the operating point has four paragraphs, the last the one paragraph; none begins `No figure there now`, `Both drains` or `Gate tied` |
| W6 (new) | one text size up, the tip as it is shown: in `mc` and in a corner that draws both no taller than in `tt_mm`, and standing where that one stands |
| F5 of the 2338 suite (reworded) | the grown window is in view before a device change and after one; a `skip:` where the screen has no room for the grown window |
| T5, T9 of the 2316 suite (one term each turned) | the mismatch switch set to 1 by a line of the bench: the sentence, with the line named |

After the change (`801aa4298e26`, `5ab7bec63102`), the same three starts: ALL PASS (31), ALL PASS (30), ALL PASS
(7).

### The look cards, tried again as a designer types them

Both cards as they now stand in this receipt (corrected in place: card M-1 steps 4 and 5, card M-2 steps 6 and
7), in the user's form: the start line `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_ft_test/
schematic/tb_ft_test.sch --norecent` from the copy's root through `tests/headless/gated_xschem.sh`, a copy of
the settings as the home (`/home/analog/gbs15/R15/M/home`; never `~/.xschem`), a private Xvfb 1366x768 with
openbox, the Tip of the day up, every step by the real pointer and real keys (`m_look.tcl`; logs
`logs/look_r_1366.txt` and `logs/look_r2_1366.txt`; pictures `shots/r_1366_*.png`, `shots/r2_1366_*.png`).

* **Card M-1**: every step shows what the card says. The corner box lists 49 corners and `mc` is the 49th,
  the last. In `mc`: no figure, `not in this corner`, `mc (one random draw)`, `id` 978u. The table's tip has
  four paragraphs, the last the one paragraph (422x195 at 0,92: left of the window, over nothing of it); the
  info line's tip is the sentence about the device's own rows. `Set sigma(dVGS) as target` and the box
  `Target`: the refusal whole in the status line (818 of 924 pixels), the box not ticked, W 10. In `tt` the
  search: `W = 10 gives sigma(dVGS) 5.958m  (1 solve, 26 ms)`; `mc` picked again: the box unticked and the
  refusal. A width typed in `mc` (8, then 10) solves as ever.
* **Card M-2**, steps 4 and 5: 940x561 on `M_BIAS` and back; `aA` twice 1019x609, 1108x633 (right edge 1365
  of 1366, the status line's bottom 662 of 768); Ctrl+`aA` twice 1092x609, 1079x561.
* **Step 6, a real drag of the frame's corner** (the grip under the window's lower right corner): 1079x561
  became 1009x601, and that size stood at `aA`, on `M_BIAS`, at `aA` there and at two Ctrl+clicks (the content
  asked 1022x609, 1019x609, 1108x633, 996x561 meanwhile). In the first of the two looks my press missed the
  frame (it fell one pixel beside it, on what lay under) and the step ran on a window not sized by hand; the
  second look pressed on the grip.
* **Step 7, a real drag of ONE edge** (the right one, 70 pixels to the left, a new window): 940x561 became
  871x561 (870x561 in the second look). `aA` before a device change: 871x609, the width kept and the height
  following the text. Ctrl+`aA`: 871x561. On `M_BIAS`: 871x561; `aA` there: **871x561 while the content asks
  1019x609**: both directions stay, as the card and the Limit say.

Pictures looked at: `shots/tip_after_size11_mc.png` (the tip above the table at text size 11),
`shots/r_1366_3_mc_tip.png` (the tip in the user's form at the first text size, left of the window),
`shots/r_1366_15_edge_dragged_after_device_change.png` (the one-edge window after a device change: larger text
in the same window, the table and the Environment row cut at the right), `shots/r2_1366_13_corner_size_kept.png`
(the corner-dragged size kept at text size 12 on `M_BIAS`), `shots/r2_1366_14_edge_dragged_aa.png` (the
one-edge window before a device change: taller, as wide). The other pictures of the two looks were made and
not opened; their states are in the logs. The sheet was not modified (`sheet modified=0` at the end of each
look).

### What I ran on the copy as it stands at the end (`logs/chain.txt` after `q17 begins`)

One runner (`q17.sh`), one start at a time, each behind the guard and under `run_suites.sh`'s own `timeout`
(900 s), on a private Xvfb with openbox, 1920x1080 unless said. `ngspice` on PATH is the latest build
(`/home/analog/.local/bin/ngspice`) unless the line says "stock alone" (`/usr/bin/ngspice`; the latest build's
folder taken off PATH for that start). At its begin, 10:01:44: sha256 of the staged ngspice: 61cbb11735aecd26; md5 of src/opa.tcl 801aa4298e26, src/opa_window.tcl 5ab7bec63102, src/xschem.tcl 6d10f1ff1025.
Issue 2315's rows (`Q2315`) are rows of `test_opa_mismatch_sigma_2282`.

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_opa_process_corner_2337` | ALL PASS (31) | ALL PASS (25), 6 skips | ALL PASS (31) |
| `test_opa_font_step_after_device_change_2338` | ALL PASS (7) | ALL PASS (0), 7 skips | ALL PASS (7) |
| `test_opa_mm_corner_draw_2316` | ALL PASS (33) | ALL PASS (30), 3 skips | ALL PASS (33) |
| `test_opa_mismatch_sigma_2282` | ALL PASS (88) | ALL PASS (70), 18 skips | ALL PASS (88) |
| `test_opa_window` | ALL PASS (128) | skips itself (no window): nothing ran | ALL PASS (128) |
| `test_opa_engine` | ALL PASS (320), 70 skips | ALL PASS (321), 69 skips | ALL PASS (320), 70 skips |
| `test_startup_quiz` | ALL PASS (901) | ALL PASS (816) | ALL PASS (901) |
| `test_issue_stamp` | ALL PASS (102) | ALL PASS (102) | ALL PASS (102) |
| `test_opa_process_corner_2337` (stock alone) | ALL PASS (23), 1 skip | ALL PASS (17), 7 skips |  |
| `test_opa_mm_corner_draw_2316` (stock alone) |  | ALL PASS (21), 4 skips |  |
| `test_opa_mismatch_sigma_2282` (stock alone) |  | ALL PASS (52), 19 skips |  |
| `test_opa_engine` (stock alone) |  | ALL PASS (390) |  |
| `test_opa_font_step_after_device_change_2338` (stock alone) | ALL PASS (7) |  |  |
| `test_opa_font_step_after_device_change_2338` (1366x768) | ALL PASS (7) |  |  |
| `test_home_isolation` | ALL PASS (123) | ALL PASS (123) | ALL PASS (123) |
| `test_no_untitled_litter` | ALL PASS (31), 1 skip | ALL PASS (30), 2 skips | ALL PASS (31), 1 skip |
| `test_registered_banner_1626` | ALL PASS (10) | ALL PASS (10) | ALL PASS (10) |
| `test_rdw_keys_1245` | ALL PASS (107) | skips itself (no window): nothing ran | ALL PASS (107) |
| `test_rdw_window_1245` | ALL PASS (274) | ALL PASS (216) | ALL PASS (274) |
| `test_remap_verify` | ALL PASS (the suite prints no count) | skips itself (no window): nothing ran | ALL PASS (the suite prints no count) |
| `test_calc_measure` | ALL PASS (507) | ALL PASS (507) | ALL PASS (507) |
| `test_calc_pick` | ALL PASS (177) | skips itself (no window): nothing ran | ALL PASS (177) |
| `test_form_stays_above_2272` | ALL PASS (47), 4 skips | ALL PASS (9), 2 skips | ALL PASS (51) |
| `test_wave_viewer_geometry` | ALL PASS (the suite prints no count) | skips itself (no window): nothing ran | ALL PASS (the suite prints no count) |
| `test_wave_selected_to_schematic_2335` | ALL PASS (133), 1 skip | ALL PASS (62), 1 skip | ALL PASS (138) |
| `test_wave_sigbrowser_i11` | ALL PASS (74) | ALL PASS (50) | ALL PASS (74) |
| `test_wave_sigbrowser_i12` | ALL PASS (126) | ALL PASS (40) | ALL PASS (126) |
| `test_ase_core` | ALL PASS (698) | ALL PASS (698) | ALL PASS (698) |
| `test_ase_plot` | ALL PASS (161) | ALL PASS (31) | ALL PASS (161) |
| `test_ase_window` | ALL PASS (392) | ALL PASS (72) | ALL PASS (392) |

* **79 starts: 74 green, 5 where the suite skips itself because it has no window on `--nogui`** (`test_opa_window`,
  `test_rdw_keys_1245`, `test_remap_verify`, `test_calc_pick`, `test_wave_viewer_geometry`); none red, none
  timed out, no start left out. The list is ruling 11's: the two suites of the item, those of issues 2316, 2282
  and 2315, `test_opa_window`, `test_opa_engine`, the thirteen suites of `tests/` that name `raise_toplevel`,
  `raise_activate_toplevel` or `_remap_verify`, `test_startup_quiz`, `test_home_isolation`,
  `test_no_untitled_litter`, and beside them `test_issue_stamp` and `test_registered_banner_1626`.
* `tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The driver's `check_lists.tcl` on the copy:
  `stray entries outside the lists: 0`.
* The list began at 10:01:44 and its last line is of 10:51:19; the staged ngspice and the three source files
  have the same sums at its begin, at 10:48:25 and at its end (`61cbb11735aecd26`; `801aa4298e26`,
  `5ab7bec63102`, `6d10f1ff1025`, the last one also the sum of `src/xschem.tcl` in the tree before the item).
* **The order was changed twice while it ran**, both by a word my start script reads at each start, never by
  stopping a process. (1) At 10:25, while the guard held the runner (the load stood over 14 for seven minutes),
  the four starts of `test_startup_quiz` and `test_issue_stamp` on `--nogui` and on the display arm were put
  first: they read the papers this pass changed. (2) At 10:14 the suites of the shared raise were set to start
  on the display arm alone, for time; the load fell, the word was taken back at 10:48, and the two arms left
  out were started after the list by a second runner (`q19.sh`, 10:48:36 to 10:51:19, the same record).
* The first start of the list (the 2337 suite on the display arm, its line of 10:01:55) ended before my last
  three edits in the copy (10:02:17 the Limit of issue 2316, 10:02:58 the proof in the quiz bank, 10:05:51 the
  Limit of issue 2337: no source, no suite). Every other start is later, and the suites that read those files
  ran from 10:30 on. Of the copy's thirteen changed or new files none but this receipt was written after
  10:05:51.

### Gaps I know of in this pass

* **Rulings 1 and 2 and the rows (a), (b) of ruling 3 are not built** (the stop of ruling 4). For a window
  dragged at ONE edge the fault of issue 2338 is still there in the other direction, and the family is as it
  was; both are Limits of the issue file and its Open point 2.
* **The Waveforms window after a real drag is not measured** at either door: my drags did not take on that
  window. If the cure is taken up later, that line is still owed, and so are the callers the ruling does not
  name (listed under the table).
* **No row drives a real drag.** The tree's `tests/headless/real_keys.py` types real keys; I found no tool of
  the tree that moves the real pointer (its `.py` and `.sh` files searched). The two drags are look steps (card M-2, steps 6 and 7) and were tried by `m_look.tcl` on a private display.
* **The acceptance of ruling 5 at 1366x768** is a probe's measurement and a picture; row W6 holds the same two
  heights and the place against the tip of `tt_mm` on the screen the suite runs on (1920x1080 in the list
  below), not at 1366x768.
* **A setting that is no plain number** (a name, an expression), a switch set inside a sub-circuit or a control
  block, and a switch of another name: nothing is said (Limits of issue 2337). The measurement of ruling 6 is
  of one device (nfet_01v8 4/0.5) with one seed.
* **In a bench with an ASE-L state the "line" is a design variable** of the session (card R4): the sentence
  says "the bench's line", and no row drives the case through ASE-L's own form.
* **The looks** were on a private Xvfb at 1366x768 with openbox, in the user's form. The user's own screen has
  not shown the tip's paragraph or the two drags: both cards are still look debts.
* **The end list** ran whole (79 starts, three arms); nothing of ruling 11's list was left out. The whole
  regression was not run (it is the driver's).

### Choices of mine inside the rulings (each a confirm card)

* **R1, where the stop of ruling 4 was reached.** Asked: change `raise_toplevel`, run the same table on my
  copy, and put the proc back if a line differs. Chosen: the proc as it would be written was read into the
  probe's interpreter on the tree before the item (one start as it is, one with the trial), three lines
  differ, and the tree's file was never changed; the table on my copy is the unchanged proc's and equals the
  first. The other option: change the file, run, change it back (the same answer, with a window of time in which
  the copy holds a proc the ruling forbids to leave there). To undo: nothing; to build the cure later, the
  proc's text is `/home/analog/gbs15/R15/M/trial_raise.tcl`.
* **R2, the rows of ruling 3 (a) and (b) are not in the suite.** Asked: new rows, seen red on the copy as it
  stands. Chosen: not written into the suite, because they stay red while the shared proc is as it is and a
  red row cannot be registered; (b) is shown by a real drag in the look, (a) by the second reading's probe
  (`ps.tcl`, parts `rdw2` and `opa1d`). The other option: the two rows in a suite of their own that is not
  registered (it would rot, as the tree's rules say). To add them with the cure: `ps.tcl`'s two parts are the
  steps; a real drag in a suite needs a pointer tool in the tree (`tests/headless/real_keys.py` types keys
  only).
* **R3, the tip's one paragraph.** Asked: the draw and the missing row in ONE paragraph, no taller than the tip
  in `tt_mm`. Chosen: `<the sentence about the device's own rows>, and sigma(dVGS) is not worked out, as its
  two transistors would take such draws too; the corner tt makes no draw and gives the figure` (in a corner
  that draws both: `..., as the process terms are drawn too; ...`), and the paragraph on how the figure is
  worked out is not said there. The other options: keep that paragraph (the tip is then taller than in
  `tt_mm`: the acceptance fails); a shorter clause with no reason (`and sigma(dVGS) is not worked out`). To
  undo: the three lines at the head of `opaw::rows_tip` that return early.
* **R4, how a line of the bench is named, and its words.** Asked: "naming the line and not a corner, with the
  cure". Chosen: the line is named by its setting as written, between backticks (`MC_PR_SWITCH=1`); the row's
  words are `not with this line`; the way out is `take the line out`, and no corner is offered beside it, also
  where the corner draws too (with the line out, the corner's own sentence follows). **To know before
  confirming:** in a bench with an ASE-L state the head's own `.param` lines are the session's design
  variables, written after the libraries' lines (`opa::run_setup`), so for the designer the "line" is a
  variable of that name in ASE-L, and "take the line out" is: delete that variable, or set it to 0. The ruling
  says "line"; the other wording is `By the bench's variable `MC_PR_SWITCH=1` the model ...; take the variable
  out`. The other options beside that: quote the whole line (it may be long); `not in this bench`; name a
  corner as well. To change or undo: `opa::_mm_place` and the `line` arms of `opa::_mm_drawn_parts`,
  `opa::_mm_process` and `opa::_mm_tip` (the suite's helpers `line_sentence`, `line_why`, `line_refusal`).
* **R5, one rule for every setting of a switch.** Asked: "measure on both simulators which wins ... and follow
  the simulator". Chosen: the last setting in the order of the text holds for both switches, a library's or the
  bench's, which is what both simulators do in all eight orders measured. That also changes two cases nobody
  named: a line of the bench BEFORE the corner's line now counts for nothing (before, it made the window say
  nothing in `mc` while the simulator drew), and a line of the bench that agrees with the corner is named as
  the setting that holds when it stands after the corner's line. The other option: keep `?` (nothing said)
  wherever the bench and the corner disagree and add only the one case of the ruling. To undo:
  `opa::_mm_switch_src` (the old `opa::_mm_switch` is in `/home/analog/gbs15/R15/M/before/opa.tcl`).
* **R6, the mismatch switch by a line of the bench: two rows of issue 2316's suite turned.** Asked: "if the
  same lines cure it, the mark of issue 2316 is said there". Chosen: said (the same proc reads both switches);
  row T5's last term and row T9's third term of `test_opa_mm_corner_draw_2316` now expect the sentence with the
  line named, and T9 keeps its "no corner's name" case with a library's corner. The other option: leave the
  mismatch switch as it was read (two readings of one head in one proc). To undo: with R5.
* **R7, row F5 on a small screen.** Asked: "asserts what is in view, not two readings of one predicate".
  Chosen: `{1 1}` (in view before a device change and after one), and a `skip:` that names the screen where
  the grown window has no room at all (a window 1108 wide on a screen 1024 wide is out of view before any
  device change: older, not this issue). The other option: assert `{1 1}` on every screen (red at 1024x768 for
  a reason that is not the item's). To undo: the `if` around the row.
* **R8, card M-2's steps 6 and 7 say what the tree does.** Asked (ruling 7): "a drag of one edge keeps that
  direction and the other follows; a drag of the corner keeps both". Chosen: that, for a window before a
  device change, and for a window after one what is true while the family is not cured: both directions stay
  (the Limit). The other option: the ruling's words alone, which a designer would find untrue at step 7. To
  undo: steps 6 and 7 of card M-2 in this receipt (put ruling 7's two clauses in their place: `a drag of one
  edge keeps that direction and the other follows; a drag of the corner keeps both`); no code goes with it.
* **R9, the proof of a landed quiz question follows the moved text.** Asked: nothing; nobody asked for it, it
  follows from ruling 5 (the tip's paragraph is made from the pieces of the sentence of the device's own rows,
  so that sentence moved, word for word, from `opa::_mm_drawn` into `opa::_mm_drawn_parts`). Chosen: the proof
  of the question `opa-mm-corner-draw` (issue 2316) named the old proc for that text and would have gone red:
  one proc's name changed in it, and in the proof of this item's own question. The other
  option: keep the words in `opa::_mm_drawn` and give it a third argument that asks for the pieces. To undo:
  the two names in `src/startup_quiz_bank.tcl`.

### About my own runs in this pass

* **Time.** Started 09:09:01; the source was changed at 09:49:38 (after the red runs); this section at
  10:52 by `date`. Waits behind the guard in this pass: 17 waits, 59 minutes in all (the load stood between 13
  and 21 until about 10:33 and under 12 after; the longest wait was the red run's, 18 minutes). I wrote while
  the starts stood.
* **One process tree at a time**, each start `sh ok_to_run.sh && nice -n 15 ionice -c 3 ...` under a `timeout`
  (the suites under `run_suites.sh`'s own, 900 s), `TMPDIR=/home/analog/t15/m`, `env -u DISPLAY
  AUDIT_DISPLAY=private`, queued by small runners (`q11.sh` to `q19.sh`), each waiting for the one before; the
  end list's order was changed twice by a word its start script reads (said under the list's table), never by
  stopping a process. The tree before the item (`/home/analog/g15q`) was run through its own `tests/headless/gated_xschem.sh` and not
  written (`git status --short` there: 0 lines before my first start and 0 at the end). No `kill`, no
  build, no commit, no sub-agent, nothing started round the guard.
* **The staged ngspice** had the sha256 `61cbb11735aecd26` at `q11 begins` (09:16), `q16 begins` (09:49) and
  `q17 begins` (10:01), at `q17 ends` (10:48), at `q19 ends` (10:51) and at 10:52 by my own command.
* **Slips of mine.** (1) One text check typed without the guard (09:26: `tclsh` asked whether the two suites
  I had just changed are complete scripts; it read two files and started nothing; the brief puts a text
  checker behind the guard too). (2) The first start of the callers' probe failed at the design window (my
  probe named a frame `..m_probe_frame`); those two lines come from a second start of the same tree. (3) My
  real drags did not take on the Waveforms window (four starts, two ways): its two "after a drag" lines are
  not measured. (4) In the first of the two looks my press at the frame's corner missed the frame; the second
  look pressed on the grip. (5) The proof of the landed quiz question would have gone red through my move of
  a sentence into another proc; found by reading the bank, before any run of `test_startup_quiz` (card R9).
  (6) Issue files and the bank's proof were still being written while the end list's first starts ran
  (10:01 to 10:06); the suites that read them (`test_issue_stamp`, `test_startup_quiz`) stand later in the
  list; they ran from 10:30 on, after the last of those edits (10:05:51), and are green. (7) A syntax check of
  my own start script (`sh -n`, 10:14) was typed without the guard; the two after it went behind it.
* **Shared places.** `/tmp/Xschem.log*`: the newest is `16 22:30:27 /tmp/Xschem.log.7` before my first start
  of this pass and the same after my last one (10:52; listed, nothing written). The looks' session logs were
  files `Xschem.log*` in my own `TMPDIR`; I removed the two that were left there at the end by their full
  names (`/home/analog/t15/m/Xschem.log`, `/home/analog/t15/m/Xschem.log.1`), and the folder is empty. No
  folder `/tmp/xschem_emergencysave_*` was listed or removed. Autosave files in the copy (`*~.sch`, `*~.sym`,
  outside `tests/headless/.scratch`): 0 at the start, 0 at the end. `git status --short` of the copy: 13
  lines (eight changed, five new), as before the pass. Nothing written under `/home/analog/dev`,
  `/home/analog/private`, `/mnt/c`, `~/.xschem`, `~/.spiceinit` or an ngspice tree; the build
  `.../build-ver_55/src/ngspice` was never run. No permission check refused a step.

## Last small pass (17 December)

After the closing read (`/home/analog/gbs15/driver/verify15_Mc.md`: 0 HIGH, 2 MEDIUM, 2 LOW) and the driver's
rulings 18 to 24 (`/home/analog/gbs15/R15/rulings15_M.md`; they replace ruling 13). Brief
`/home/analog/gbs15/R15/prompts/Ml1.md`. Same builder, same copy (uncommitted on `0f6a11679`, 13 lines of `git
status --short` before and after). Started 12:43:37 by `date`. Everything below is against the driver's second
snapshot `/home/analog/gbs15/R15/snap_M2/`, with which the copy was the same, file for file, at my start.
Probes, runners and logs are in `/home/analog/gbs15/R15/M/` (`logs/chain.txt`: one line per start, from `q20
begins` on).

### By ruling

* **18, built.** `opa::_mm_switch_values` takes a value that begins with a brace or a quote whole, up to the
  brace or quote that closes it: `{1 - 1}` and `'1 - 1'` read `?` and nothing is said (they read `1` before,
  with the words and a setting cut in the middle). A plain number alone between braces or quotes (`{1}`,
  `'1'`) reads as before. Two terms in row T6b, red first.
* **19, built.** Everywhere the window names it: `the design variable `MC_PR_SWITCH=1``. The row's words:
  `not with this variable`. The status line's refusal, word for word: `sigma(dVGS) cannot be the target with
  the design variable `MC_PR_SWITCH=1`: delete it or set it to 0`. The two tips: `By the design variable
  `MC_PR_SWITCH=1` the model draws its process terms at random: ...` with no parenthesis and the way out of
  ruling 20. Measured below: the refusal fits at text sizes 10 to 13, and the tip is no taller than the tip in
  `tt_mm` at those sizes. The rows that held the old words are turned (T6, T8, S8; T5 and T9 of the 2316
  suite); row W7 is new: the window with a design variable.
* **20, driven before it was written; only (b) shows the figure.** The way out as written:
  `delete it or set it to 0, run again, then open this window again`. What each step showed is below.
* **21, 22, papers written** (issue 2338's Limits and Open point 2; the two comments; cards R8 and R9).
* **23, written**: card M-1 has the design variable as steps 8 to 13 (above, in its place); card M-2 is as it
  was.
* **24, run**: the list below.

### Ruling 20: the drive, and what each step showed

Probe `/home/analog/gbs15/R15/M/m_drive.tcl` (runner `run_drive.sh`; logs `logs/drive_d2.txt`, `drive_d3.txt`,
`drive_z1.txt`, `drive_lm1.txt`; pictures `shots/drive_*.png`): the copy's xschem through its own
`tests/headless/gated_xschem.sh` on a private Xvfb 1366x768 with openbox, the home the launcher arms (not the
user's), `sky130A/cadence_style_rc` read at the start; `ngspice` on PATH is the user's link, which names the
staged newest build (sha256 `61cbb11735aecd26` before and after each start). The bench is the tree's
`tb_ft_test` with its saved state `ngspice_state1`, in a scratch copy under my folder (the run's deck, results
and run state went there; nothing of a tree was written; `sheet modified=0` at the end of each). Every door is
ASE-L's own, used with the real pointer and real keys (XTEST): the strip button `=` and its form `Add
Variable` (the name and the value typed), the strip button `N&>` (Netlist and Run), a click on the transistor
`M_DUT` and Tools > `OP Analyzer`, a click on the variable's row and the strip button `X`, a double click on
the row and its form `Edit Variable`.

| step | what was seen (`drive_d3.txt`: the changed source; `drive_d2.txt`: the same steps before the change, with the old words) |
|---|---|
| the state opened; `=`; `MC_PR_SWITCH`, `1`, Return | the pane `Design Variables` has the row; the session's variables `{name MC_PR_SWITCH value 1}`; no run yet |
| `N&>` | the Simulation Log ends `Run: end run, elapsed ...` and a line that names the results file; the Waveforms window opens; the last run's state has the variable |
| `M_DUT`, Tools > `OP Analyzer` | info line `tt (one random draw)  ·  27 C  ·  ngspice  ·  the last run of tb_ft_test`; the row `sigma(dVGS)` no figure, `not with this variable`; `id` 899u (959u without the variable); the table's tip (pointer resting on the row) ends `By the design variable `MC_PR_SWITCH=1` the model draws its process terms at random: every row is for one such draw of this transistor, not for the typical one, and sigma(dVGS) is not worked out, as its two transistors would take such draws too; delete it or set it to 0, run again, then open this window again.`; the info line's tip `By the design variable `MC_PR_SWITCH=1` the model draws its process terms at random: every row is for one such draw of this transistor, not for the typical one; delete it or set it to 0, run again, then open this window again.` |
| `Set sigma(dVGS) as target` | status line `sigma(dVGS) cannot be the target with the design variable `MC_PR_SWITCH=1`: delete it or set it to 0`, 717 of 924 pixels; `Target` not ticked (before the change: 966 of 924, cut) |
| the variable's row clicked, `X` | the pane is empty; the session's variables `{}`; the last run's state still has the variable |
| **(a) before a second run** | the window as it stands: the same words. Tools > `OP Analyzer` on `M_DUT` again, the window up: **the same words, no figure**. The window closed and opened again: **the same** |
| `N&>` again | the last run's state has no variable |
| **(b) after the second run** | the window as it stands, nothing done to it: still the old words. Tools > `OP Analyzer` on `M_DUT` again, the window up: **the figure `5.96m`, `2 FETs eq size`, `id` 959u, info line `tt` with no mark, no paragraph**. Closed and opened again: the same; `Set sigma(dVGS) as target`: `W = 10 gives sigma(dVGS) 5.958m  (1 solve, 17 ms)`, `Target` ticked |
| the other half, `drive_z1.txt`: a double click on the row, `0` typed in `Edit Variable`, Return | the session's variables `{name MC_PR_SWITCH value 0}`; Tools > `OP Analyzer` again before a second run: the same words; after `N&>` and Tools > `OP Analyzer` again: the figure `5.96m`, `id` 959u; the search runs |

**So only (b) shows the figure, and the way out is written as ruling 20 lays it out for that case:**
`delete it or set it to 0, run again, then open this window again`. Nothing else was seen: the sentence does
not stay after (b) and does not go without the variable deleted or set to 0. "Open this window again" is
Tools > `OP Analyzer` on the device; the window may stay up, but left alone it does not change.

**The Library Manager's door** (`drive_lm1.txt`, the changed source). The Library Manager up (opened by its
command `libmgr::open`: the key or menu entry a designer uses for it was not driven), the library
`sky130_tests_ase` and the cell `tb_ft_test` clicked and the view `ngspice_state1` double clicked, all with
the real pointer: the window `Analog Sim Environment tb_ft_test` opens, and every step after it shows what it
shows above (the figure `5.96m` and `id` 959u after the second run and Tools > `OP Analyzer` again). In the
other three starts the state was opened by the command that double click runs (`ase::open_state`); the
probe's line "the saved state ... opened (ase::open_state)" is the same fixed text in all four logs.

Two things of the probe, not of the product. (1) My first start (`drive_d1.txt`) never opened the analyzer:
after the run the Waveforms window is xschem's current window, and my probe asked for the transistor's place
without first clicking in the design window as a designer does; it waited 90 seconds five times and ended by
itself after nine minutes. The second start clicks in the drawing area first. (2) One line of `drive_d2.txt`
and `drive_d3.txt` ("what an analyzer opened NOW would read: the default models") is my probe asking while
the Waveforms window was the current one; the next line, after the click in the design window, reads `the
last run of tb_ft_test`.

### Ruling 19: the status line and the tip, measured

Probe `/home/analog/gbs15/R15/M/m_pt.tcl`, made from the closing reader's `pt.tcl` (its helpers word for word;
the part `tips4` is mine), log `logs/pt_t4.txt`, pictures `shots/pt_t4_*.png`: a private Xvfb 1366x768 with
openbox, the analyzer on `M_DUT` at the size its content asks, a new window at each text size where the window
manager first puts it, the real pointer resting on the row `sigma(dVGS)`; the design variable is in a state
made as the reader made it (`ase::state_default` with the variable added in the probe's interpreter, read by
the product's `opa::run_setup`). On the changed source.

**The status line** (`Set sigma(dVGS) as target` with the design variable; the room is the line less 4
pixels):

| text size (window) | the status line's room | the refusal shown needs |
|---|---|---|
| 10 (940 wide) | 920 | 717, whole |
| 11 (1019) | 999 | 786, whole |
| 12 (1108) | 1088 | 866, whole |
| 13 (1177) | 1157 | 922, whole |

The reader's four figures for sentence D, to the pixel; here it is the sentence the window shows.

**The tip of the operating point**, as shown (width x height, and where it stands):

| text size (window at) | `tt_mm` | `mc` | both | the design variable in `tt` | the design variable in `tt_mm` | the variable's tip with the first step alone (measured, not shown) |
|---|---|---|---|---|---|---|
| 10 (940x561 at 425,202) | 422x212, left of the window | 422x195, left | 422x195, left | 428x**212**, above the table (over the toolbar) | 427x**212**, the same place | 195 |
| 11 (1019x609 at 346,154) | 472x236 at 753,0: over the table's heading | 470x217, above the table | 469x217, above | 471x**236** at 753,0: over the table's heading, as `tt_mm`'s | 469x**236**, the same | 217 |
| 12 (1108x633 at 257,130) | 520x248 at 680,0: over the table's first rows | 520x228, the same place | 520x228 | 520x**248**, the same place | 520x**248** | 228 |
| 13 (1177x681 at 188,82) | 520x316 at 624,452, below the row: over the table's last rows, the Environment row, the Design row and the status line | 520x294 at 624,474, the same | 520x272 | 520x**294** at 624,474 | 520x**294** | 272 |

Ruling 5 holds with the whole way out at all four sizes: the variable's tip is exactly as tall as the tip of
`tt_mm` at sizes 10, 11 and 12 and 22 pixels lower at 13; never taller. So the tips say the whole way out
(ruling 20). It holds with nothing to spare: one more word that makes a line would break it (card L3). Four
paragraphs everywhere, five in `tt_mm`. Where the tip stands at sizes 12 and 13 is the same for every corner,
`tt_mm` included (the place is the rule of issue 2315, older than the item): at 13 every one of these tips lies
over the status line while the pointer rests on the row.

### The rows turned, and how each was seen red

On the Tcl as it stood, the suites already turned (`md5sum` of `src/opa.tcl` `801aa4298e26`, of
`src/opa_window.tcl` `5ab7bec63102`, the same before and after the three starts; `logs/chain.txt`, lines
`red3`, 12:57):

| suite, arm | result | red |
|---|---|---|
| `test_opa_process_corner_2337`, `--nogui` | 5 FAILED, 20 passed | T6, T6b, T8, S8 on both simulators |
| `test_opa_process_corner_2337`, display | 5 FAILED, 26 passed | the same five |
| `test_opa_mm_corner_draw_2316`, `--nogui` | 2 FAILED, 28 passed | T5, T9 |

After the change (`98a0116b5e2e`, `cc729ee54ae9`; lines `grn3`, 12:59): ALL PASS (25) with 6 skips, ALL PASS
(31), ALL PASS (30) with 3 skips.

| row | what was turned or added | how it was red |
|---|---|---|
| T6b (two terms added) | `.param MC_PR_SWITCH={1 - 1}` and `.param MC_PR_SWITCH='1 - 1'` after the line of the corner `tt`: the switches read `{0 ?}`, no words, no sentence | got `{0 1}`, the words, and the sentences with ``MC_PR_SWITCH={1`` and ``MC_PR_SWITCH='1`` named: the reader's F1 |
| T6 (turned) | the row's words `not with this variable`; the sentence that says why and the sentence of the device's own rows name the design variable; the refusal is the one fixed sentence | got the old words (`not with this line`, `the bench's line`, `take the line out`) |
| T8 (turned, one term added) | the tip's paragraph with a design variable in `tt` has the whole way out; new: in a corner that draws the mismatch (`tt_mm`) with the variable, the way out names it (`delete the design variable `MC_PR_SWITCH=1` or set it to 0, run again, then open this window again`) | the old tail |
| S8 on each simulator (turned through its helpers) | the simulator follows the line (the drain current of `mc` to six figures); the row's note carries the new words; a search is refused with the fixed sentence | the old words |
| T5, T9 of the 2316 suite (turned) | a design variable `MC_MM_SWITCH=1`: `By the design variable `MC_MM_SWITCH=1` the model draws its mismatch at random: ...; delete it or set it to 0, run again, then open this window again` | the old words |

**A second red, for the note of the command** (card L1). The sentence that says why reaches a designer only as
the note of `op_analyze`, which has no window to open again. Its row was turned first (the helper `line_why`
ends `delete it or set it to 0, then run again`) and seen red on the Tcl as it then stood (`98a0116b5e2e`; line
`red4`, 13:02: `--nogui` 3 FAILED, 22 passed: T6, S8 on both simulators), then the one line of
`opa::_mm_process` was changed (`7e9480cada07`; lines `grn4`, 13:03: ALL PASS (25) with 6 skips, ALL PASS
(31) on the display arm).

**Row W7, new: the design variable in the window.** Until this pass no row opened the window with such a
variable (rows T and S hold the engine's sentences; W1 to W6 the corners). W7 gives the state the analyzer
reads with no ASE-L session the variable `MC_PR_SWITCH=1` for the time of the row and holds, in the corner
`tt`: no figure and `not with this variable` in the row, four paragraphs in the tip of the operating point
with the last one in whole, the info line's tip in whole, the one fixed sentence in the status line and that
it is whole in view there, the `Target` box not ticked, design mode off. It was written after the source was
changed, so it was never red on the tree's own Tcl; **its control run** (`mut_2337.tcl`, case `place`: the
copy's Tcl with `opa::_mm_place` naming "the bench's line" again, in the probe's interpreter only; line `mut
place` of `logs/chain.txt`, 13:18, the display arm): 6 FAILED, 26 passed: W7 red, and with it T6, T6b, T8 and S8
on both simulators. What the window showed before the change is in `logs/drive_d2.txt`.
It does NOT hold the tip's height against the tip of `tt_mm` (card L3: equal, with nothing to spare; a row on
that would turn with a font) and measures the refusal against the status line at the first text size only.

No row is loosened: every term that held the old words holds the new ones in full, and T6b and T8 hold more.
The rows W1 to W6 and the rows of the 2338 suite are not changed. I also corrected the WORDS of row S8's
description (it still said "the words of a line"); no term of it changed.

### Every changed source line (`diff -u` of the second snapshot against the copy)

`src/xschem.tcl` is not changed (md5 `6d10f1ff1025`, the base's). `src/startup_quiz_bank.tcl` is not changed
in this pass. The two source files, whole:

`src/opa.tcl` (63 changed lines):

~~~diff
--- snap_M2/src/opa.tcl
+++ g15m/src/opa.tcl
@@ -3381,16 +3381,19 @@
 
 ## The settings one line gives the two switches, as a flat list of switch
 ## (`mm`, `pr`) and value: a `.param` line or a `+` line, its comment left out.
-## A value is 0 (a plain number that is zero), 1 (any other plain number) or ?
-## (anything else: an expression, a brace's name, a number with a scale
-## letter). The number is read as text: 08 is a number here. With `texts`
-## each setting is three elements: the third is the setting as the line has
-## it, its blanks taken out (the name a sentence gives a line of the bench).
+## A value that begins with a brace or a quote is taken whole, up to the brace
+## or the quote that closes it (to the line's end where none does), its blanks
+## with it; any other value ends at the first blank. A value is 0 (a plain number that is zero, bare or alone
+## between such braces or quotes), 1 (any other plain number) or ? (anything
+## else: an expression, a brace's name, a number with a scale letter). The
+## number is read as text: 08 is a number here. With `texts` each setting is
+## three elements: the third is the setting as the line has it, its blanks
+## taken out (the name a sentence gives the design variable).
 proc opa::_mm_switch_values {line {texts 0}} {
   set code [lindex [opa::_mm_code $line] 0]
   if {![regexp -nocase {^\s*(\.param\M|\+)} $code]} { return {} }
   set out {}
-  foreach {all name v} [regexp -all -inline -nocase {\mMC_(MM|PR)_SWITCH\s*=\s*([^\s=]+)} $code] {
+  foreach {all name v} [regexp -all -inline -nocase {\mMC_(MM|PR)_SWITCH\s*=\s*(\{[^\}]*\}?|'[^']*'?|"[^"]*"?|[^\s=]+)} $code] {
     set v [string trim $v "{}\"'"]
     if {![regexp {^[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?$} $v]} {
       set v ?
@@ -3450,8 +3453,8 @@
 ## last setting in the order of the text holds, whether a library's or a line
 ## of the bench: that is the one the simulator follows (a line of the bench
 ## after the corner's line holds over the corner, one before it does not).
-## `mmline` and `prline` are that setting as the bench's line has it
-## (`MC_PR_SWITCH=1`) where a line of the bench is the one that holds, else
+## `mmline` and `prline` are that setting as the head's line has it
+## (`MC_PR_SWITCH=1`) where a line of the head is the one that holds, else
 ## {}. With `as` given, a library of the head that has a section of that name
 ## is read as if the head named it.
 proc opa::_mm_switch_src {ctx {as {}}} {
@@ -3514,9 +3517,9 @@
 ## That sentence in its pieces, or {}: {what cure mismatch}. `what` is the
 ## sentence with no way out, `cure` the way out ({} where there is none) and
 ## `mismatch` says whether it is the model's mismatch that is spoken of (else
-## the process terms). Where a line of the bench is what switches the draw on
-## (opa::_mm_switch_src) the line is named and not a corner, and the way out
-## is to take the line out.
+## the process terms). Where a `.param` line of the head is what switches the
+## draw on (opa::_mm_switch_src) the design variable is named and not a
+## corner, and the way out is the variable's (opa::_mm_var_out).
 proc opa::_mm_drawn_parts {ctx plan} {
   lassign [opa::_mm_switch $ctx] mm pr
   set mismatch [expr {[dict exists $plan sw] && [dict get $plan sw] && $mm eq {1}}]
@@ -3531,7 +3534,7 @@
     set what "$where draws its process terms at random: every row is for one such draw of this transistor, not for the typical one"
   }
   if {$line ne {}} {
-    set cure "take the line out"
+    set cure [opa::_mm_var_out]
   } elseif {$cure ne {}} {
     set cure "the corner $cure makes no draw"
   }
@@ -3539,15 +3542,17 @@
 }
 
 ## How a sentence names where a draw is switched on: {where in line}. `where`
-## begins a sentence, `in` stands inside one, and `line` is the bench's own
+## begins a sentence, `in` stands inside one, and `line` is the head's own
 ## setting of the switch `k` (mm, pr) where that is the one that holds, else
-## {}: the line is named then, and not the corner. One answer for every
-## sentence about a draw (opa::_mm_drawn_parts, opa::_mm_process,
-## opa::_mm_tip).
+## {}: it is named then, and not the corner, as a design variable, which is
+## what every `.param` line of the head is (opa::run_setup writes them from
+## the design variables of the ASE-L state, and nothing of the sheet's own
+## text). One answer for every sentence about a draw (opa::_mm_drawn_parts,
+## opa::_mm_process, opa::_mm_tip).
 proc opa::_mm_place {ctx k names} {
   set line [lindex [opa::_mm_switch_src $ctx] [expr {$k eq {mm} ? 2 : 3}]]
   if {$line ne {}} {
-    return [list "By the bench's line `$line` the model" "with the bench's line `$line`" $line]
+    return [list "By the design variable `$line` the model" "with the design variable `$line`" $line]
   }
   if {[llength $names]} {
     set c [join $names {, }]
@@ -3556,6 +3561,16 @@
   return [list "The model" "in this corner" {}]
 }
 
+## The way out of a design variable that switches a draw on, said as far as a
+## designer has to go: the analyzer takes the state of the bench's last run
+## where there is one (opa::run_state) and reads it when it is opened on a
+## device (opa::context_from_instance), so a variable deleted in ASE-L counts
+## after the next run, in a window opened again. `what` names the variable
+## where "it" would point at nothing.
+proc opa::_mm_var_out {{what it}} {
+  return "delete $what or set it to 0, run again, then open this window again"
+}
+
 ## The names of the corner the context is in, each once, and the way out of a
 ## corner that draws: {names cure}. `cure` is the name of a corner of the same
 ## libraries that is read as making no draw at all (the mismatch switch off,
@@ -3595,8 +3610,11 @@
 ## names the corner that gives the figure (opa::_mm_corner), and the refusal
 ## is what a search for the row is told before it begins (opa::design_on).
 ## Told from the setting of the process switch alone: a plain number that is
-## not 0, the corner's or a line's of the bench (opa::_mm_place: the line is
-## then named, the words are the line's, and the way out is to take it out).
+## not 0, the corner's or a design variable's (opa::_mm_place: the variable
+## is then named and the words are the variable's; the sentence, which is the
+## note of the command op_analyze, says the way out as far as a command goes
+## (it has no window to open again), and the refusal, which has the one line
+## of the window's status line, says its first step and not the reason).
 proc opa::_mm_process {ctx} {
   lassign [opa::_mm_switch $ctx] mm pr
   if {$pr ne {1}} { return {} }
@@ -3607,9 +3625,8 @@
   append why " draws its process terms at random, and the transistors this row is worked out from would take such draws too: the row is not worked out "
   set refuse "$lab cannot be the target $in, which draws the process terms at random"
   if {$line ne {}} {
-    append why "with such a line; take the line out"
-    append refuse ": take the line out"
-    return [list "not with this line" $why $refuse]
+    append why "with such a variable; delete it or set it to 0, then run again"
+    return [list "not with this variable" $why "$lab cannot be the target $in: delete it or set it to 0"]
   }
   append why "in such a corner"
   if {$cure ne {}} {
@@ -3635,7 +3652,7 @@
   set t "$what, and [opa::label dvgs_sigma] is not worked out, as "
   append t [expr {$mismatch ? {the process terms are drawn too} : {its two transistors would take such draws too}}]
   if {$line ne {}} {
-    append t [expr {$mismatch ? "; take the bench's line `$line` out" : {; take the line out}}]
+    append t "; [opa::_mm_var_out [expr {$mismatch ? "the design variable `$line`" : {it}}]]"
   } elseif {$cure ne {}} {
     append t "; the corner $cure makes no draw and gives the figure"
   }
~~~

`src/opa_window.tcl` (7 changed lines):

~~~diff
--- snap_M2/src/opa_window.tcl
+++ g15m/src/opa_window.tcl
@@ -318,8 +318,11 @@
   ## raise_toplevel writes the size a mapped window has back as a size given
   ## to it, and a window with a given size no longer follows its content (the
   ## font button then changed the text and not the window). A window that had
-  ## its content's size gets it back as its own; the place stays. One that was
-  ## given a size by hand keeps that size, as it does at the font button.
+  ## its content's size gets it back as its own; the place stays. One that is
+  ## not as large as its content asks keeps the written size, both directions
+  ## of it: a size given by hand in both stays, as it does at the font button;
+  ## a window given ONE direction by hand (a drag of one edge) followed its
+  ## content in the other until now and no longer does (issue 2338, Limits).
   ## (The new content's size is worked out first, while the written size still
   ## holds: given back before that, the window was a strip for a moment.)
   if {$own} {
~~~

The two suites (`tests/headless/test_opa_font_step_after_device_change_2338.tcl` is not changed):

`tests/headless/test_opa_process_corner_2337.tcl` (72 changed lines):

~~~diff
--- snap_M2/tests/headless/test_opa_process_corner_2337.tcl
+++ g15m/tests/headless/test_opa_process_corner_2337.tcl
@@ -145,17 +145,22 @@
   if {$cure ne {}} { append s ": choose the corner $cure" }
   return $s
 }
-## The same where a line of the bench sets the switch and the simulator follows
-## that line: the line is named, not a corner, and the way out is the line's.
-set WORDS_LINE {not with this line}
+## The same where a `.param` line of the head sets the switch and the
+## simulator follows that line. Such a line is a design variable of the ASE-L
+## state: the variable is named, not a corner; the two tips say the way out in
+## whole, the refusal, which has one line of the window, its first step, and
+## the sentence that says why, which is the note of the command op_analyze,
+## the way out without the window (a command has none to open again).
+set WORDS_LINE {not with this variable}
+set WAY_OUT {delete it or set it to 0, run again, then open this window again}
 proc line_sentence {line what rows} {
-  return "By the bench's line `$line` the model draws its $what at random: $rows is for one such draw of this transistor, not for the typical one; take the line out"
+  return "By the design variable `$line` the model draws its $what at random: $rows is for one such draw of this transistor, not for the typical one; $::WAY_OUT"
 }
 proc line_why {line} {
-  return "by the bench's line `$line` the model draws its process terms at random, and the transistors this row is worked out from would take such draws too: the row is not worked out with such a line; take the line out"
+  return "by the design variable `$line` the model draws its process terms at random, and the transistors this row is worked out from would take such draws too: the row is not worked out with such a variable; delete it or set it to 0, then run again"
 }
 proc line_refusal {line} {
-  return "sigma(dVGS) cannot be the target with the bench's line `$line`, which draws the process terms at random: take the line out"
+  return "sigma(dVGS) cannot be the target with the design variable `$line`: delete it or set it to 0"
 }
 ## The one paragraph the tip of the operating point has where the process terms
 ## are drawn: the sentence about the device's own rows (`core`, with no way
@@ -213,21 +218,27 @@
   set c_name    [with_head t6e tt [list ".lib $tiny tt" ".param sw=1" ".param MC_PR_SWITCH=sw"]]
   set c_mm1     [with_head t6f tt [list ".lib $tiny tt" ".param MC_MM_SWITCH=1"]]
   set c_mm0     [with_head t6g tt_mm [list ".param MC_MM_SWITCH=0" ".lib $tiny tt_mm"]]
-  check {T6 a line of the bench that sets the process switch, read at its place in the head: AFTER the corner's line and set to 1 in tt, the row has the words of a line, and the three sentences name the line and say to take it out; BEFORE the corner's line it counts for nothing (tt: nothing said); a line that sets it to 0 after the line of the corner mc: nothing said; the same line before it: the corner mc as ever} \
+  set c_brace   [with_head t6i tt [list ".lib $tiny tt" ".param MC_PR_SWITCH={1 - 1}"]]
+  set c_quote   [with_head t6j tt [list ".lib $tiny tt" ".param MC_PR_SWITCH='1 - 1'"]]
+  set c_bothvar [with_head t6k tt_mm [list ".lib $tiny tt_mm" ".param MC_PR_SWITCH=1"]]
+  check {T6 a `.param` line of the head (a design variable of the bench) that sets the process switch, read at its place in the head: AFTER the corner's line and set to 1 in tt, the row has the words of a variable, the three sentences name the design variable, the two for the tips say the way out in whole and the refusal says to delete it or set it to 0; BEFORE the corner's line it counts for nothing (tt: nothing said); a line that sets it to 0 after the line of the corner mc: nothing said; the same line before it: the corner mc as ever} \
     [list [process $c_after1] [drawn $c_after1 $p1] [process $c_before1] [drawn $c_before1 $p1] \
           [process $c_after0] [drawn $c_after0 $p1] [process $c_before0] [drawn $c_before0 $p1]] \
     [list [list $WORDS_LINE [line_why MC_PR_SWITCH=1] [line_refusal MC_PR_SWITCH=1]] [line_sentence MC_PR_SWITCH=1 {process terms} {every row}] {} {} \
           {} {} [list $WORDS [why mc tt] [refusal mc tt]] [sentence mc tt]]
-  check {T6b nothing is said where the process switch is no plain number: in a library (a name in braces) and in a line of the bench after the corner's (a name); the mismatch switch set to 1 by a line of the bench after the line of the corner tt: the sentence of a mismatch draw, naming the line; set to 0 by a line before the line of a mismatch corner: that corner's sentence as ever} \
+  check {T6b nothing is said where the process switch is no plain number: in a library (a name in braces) and in a line of the head after the corner's (a name); the mismatch switch set to 1 by a line of the head after the line of the corner tt: the sentence of a mismatch draw, naming the design variable; set to 0 by a line before the line of a mismatch corner: that corner's sentence as ever; a value in braces or in quotes that holds blanks is taken whole and is no plain number: the switch reads as set, not as on, and nothing is said} \
     [list [process [ctx_fet [file join $scratch t6h] $odd mc]] [drawn [ctx_fet [file join $scratch t6h] $odd mc] $p1] \
-          [process $c_name] [drawn $c_name $p1] [process $c_mm1] [drawn $c_mm1 $p1] [drawn $c_mm0 $p1]] \
-    [list {} {} {} {} {} [line_sentence MC_MM_SWITCH=1 mismatch {every row but sigma(dVGS)}] [sentence_mm tt_mm tt {every row but sigma(dVGS)}]]
-  check {T8 the one paragraph the tip of the operating point has where the process terms are drawn: the sentence about the device's own rows, the missing row with its reason, and the way out, in the tree's corner mc, in a corner that draws both, and with a line of the bench; none in tt and in a corner that draws the mismatch alone} \
-    [list [tip_of [ctx_fet [file join $scratch t8a] $LIB mc] $p1] [tip_of [ctx_fet [file join $scratch t8b] $tiny both] $p1] [tip_of $c_after1 $p1] \
+          [process $c_name] [drawn $c_name $p1] [process $c_mm1] [drawn $c_mm1 $p1] [drawn $c_mm0 $p1] \
+          [list [switch_of $c_brace] [process $c_brace] [drawn $c_brace $p1]] [list [switch_of $c_quote] [process $c_quote] [drawn $c_quote $p1]]] \
+    [list {} {} {} {} {} [line_sentence MC_MM_SWITCH=1 mismatch {every row but sigma(dVGS)}] [sentence_mm tt_mm tt {every row but sigma(dVGS)}] \
+          {{0 ?} {} {}} {{0 ?} {} {}}]
+  check {T8 the one paragraph the tip of the operating point has where the process terms are drawn: the sentence about the device's own rows, the missing row with its reason, and the way out, in the tree's corner mc, in a corner that draws both, with a design variable in tt, and with one in a corner that draws the mismatch (the variable is named where the way out is said); none in tt and in a corner that draws the mismatch alone} \
+    [list [tip_of [ctx_fet [file join $scratch t8a] $LIB mc] $p1] [tip_of [ctx_fet [file join $scratch t8b] $tiny both] $p1] [tip_of $c_after1 $p1] [tip_of $c_bothvar $p1] \
           [tip_of [ctx_fet [file join $scratch t8c] $tiny tt] $p1] [tip_of [ctx_fet [file join $scratch t8d] $tiny tt_mm] $p1]] \
     [list [paragraph [sentence mc {}] 0 {the corner tt makes no draw and gives the figure}] \
           [paragraph [sentence_mm both {} {every row}] 1 {the corner tt makes no draw and gives the figure}] \
-          [paragraph "By the bench's line `MC_PR_SWITCH=1` the model draws its process terms at random: every row is for one such draw of this transistor, not for the typical one" 0 {take the line out}] {} {}]
+          [paragraph "By the design variable `MC_PR_SWITCH=1` the model draws its process terms at random: every row is for one such draw of this transistor, not for the typical one" 0 $WAY_OUT] \
+          [paragraph [sentence_mm tt_mm {} {every row}] 1 [string map [list {delete it} {delete the design variable `MC_PR_SWITCH=1`}] $WAY_OUT]] {} {}]
   ## the engine with no simulator: what the row's note carries in the corner
   ## mc, and what a search for the row is told
   set id [opa::new [ctx_fet [file join $scratch nosrv] $tiny mc]]
@@ -385,7 +396,7 @@
     set lb [list $st2 [there [out $id dvgs_sigma] $sg_tt] [expr {[relerr [out $id dvgs_sigma] $sg_tt] < 1e-6}] [safe {opa::mm_note $id}] \
                  [there [out $id id] $id_tt] [expr {[relerr [out $id id] $id_tt] < 1e-6}]]
     opa::destroy $id
-    check "[format $P 8] the corner tt and, after its line, a line of the bench that sets the process switch to 1: the drain current is the one of the corner mc to six figures (the simulator follows the line), the row has no figure, the words of a line, and the sentences name the line; a search for the row is refused with the line's sentence; the same line BEFORE the corner's line: the current and the row's figure are the ones of tt to six figures, and nothing is said" \
+    check "[format $P 8] the corner tt and, after its line, a `.param` line of the head (a design variable of the bench) that sets the process switch to 1: the drain current is the one of the corner mc to six figures (the simulator follows the line), the row has no figure, the words of a variable, and the sentences name the design variable; a search for the row is refused with the variable's sentence; the same line BEFORE the corner's line: the current and the row's figure are the ones of tt to six figures, and nothing is said" \
       [list $la $rl $lb] \
       [list [list ready {} [list $WORDS_LINE [line_why MC_PR_SWITCH=1] [line_sentence MC_PR_SWITCH=1 {process terms} {every row}]] 1 1] \
             [list 1 [line_refusal MC_PR_SWITCH=1]] [list ready 1 1 {{2 FETs eq size} {}} 1 1]]
@@ -393,7 +404,7 @@
 }
 
 ## ----------------------------------------------------- W: in the window
-set W_ROWS {W1 W2 W3 W4 W5 W6}
+set W_ROWS {W1 W2 W3 W4 W5 W6 W7}
 if {[catch {winfo exists .}] || [info commands ::opaw::key] eq {}} {
   foreach r $W_ROWS { skip $r "needs a display (the window): run on the display arm" }
 } elseif {!$have_srv || ![llength $exes]} {
@@ -515,6 +526,37 @@
   event generate .opa.tb.aa <ButtonRelease-1>
   settle
   opaw::close
+  ## a design variable that sets the process switch, in the window: with no
+  ## ASE-L session the analyzer reads the default state, which gets the
+  ## variable for the time of this row
+  rename ::ase::state_default ::ase::state_default_as_it_is
+  proc ::ase::state_default {} {
+    set s [::ase::state_default_as_it_is]
+    dict lappend s variables [list name MC_PR_SWITCH value 1]
+    return $s
+  }
+  set w7 [list [catch {
+    xschem unselect_all
+    xschem select instance M_DUT
+    opaw::key
+    set st7 [settle]
+    set tv $::opaw::W(.opa,tv)
+    set vals7 [$tv item dvgs_sigma -values]
+    set tip7 [split [opaw::tip_text $tv] \n]
+    set itip7 [opaw::tip_text $::opaw::W(.opa,info)]
+    opaw::set_as_target .opa dvgs_sigma
+    update
+    set said7 $::opaw::W(.opa,status)
+    list $st7 [lindex $vals7 0] [lindex $vals7 3] [llength $tip7] [lindex $tip7 end] $itip7 $said7 \
+         [expr {[font measure OpaFont $said7] <= [winfo width .opa.status] - 4}] $::opaw::W(.opa,dzon) [dict get [opa::design [opaw::id]] on]
+  } r7] $r7]
+  rename ::ase::state_default {}
+  rename ::ase::state_default_as_it_is ::ase::state_default
+  check {W7 a design variable that sets the process switch, in the window (the corner tt): the row sigma(dVGS) shows no figure and the words of a variable; the tip of the operating point has four paragraphs, the last the one paragraph with the way out in whole; the info line's own tip is the sentence with the way out in whole; `Set sigma(dVGS) as target` starts no search: the status line has the one sentence of a variable, whole in view, the Target box is not ticked and design mode is off} \
+    $w7 \
+    [list 0 [list ready {} $WORDS_LINE 4 "[paragraph "By the design variable `MC_PR_SWITCH=1` the model draws its process terms at random: every row is for one such draw of this transistor, not for the typical one" 0 $WAY_OUT]." \
+               "[line_sentence MC_PR_SWITCH=1 {process terms} {every row}]." [line_refusal MC_PR_SWITCH=1] 1 0 0]]
+  catch {opaw::close}
   set ::autosave_backup $ab
 }
 
~~~

`tests/headless/test_opa_mm_corner_draw_2316.tcl` (8 changed lines):

~~~diff
--- snap_M2/tests/headless/test_opa_mm_corner_draw_2316.tcl
+++ g15m/tests/headless/test_opa_mm_corner_draw_2316.tcl
@@ -218,12 +218,12 @@
   dict set cb head [list ".lib $tiny tt_mm" ".param MC_MM_SWITCH=0"]
   set cq [ctx_fet [file join $scratch t5b] 1 0.15 $tiny tt]
   dict set cq head [list ".lib $tiny tt" ".param MC_MM_SWITCH=1"]
-  check {T5 nothing is said where the draw does not stand under the switch, where a line of the bench after the corner's line sets the switch to 0, where the switch is no plain number, and where the model was not read; a library whose every corner has the switch on gets the sentence with no corner to go to; a line of the bench that sets the switch to 1 after the line of a corner that has none: the sentence, naming the line and not a corner, and to take the line out as the way out (issue 2337: the simulator follows the last setting in the order of the text)} \
+  check {T5 nothing is said where the draw does not stand under the switch, where a line of the bench after the corner's line sets the switch to 0, where the switch is no plain number, and where the model was not read; a library whose every corner has the switch on gets the sentence with no corner to go to; a `.param` line of the head (a design variable of the bench) that sets the switch to 1 after the line of a corner that has none: the sentence, naming the design variable and not a corner, with its way out (issue 2337: the simulator follows the last setting in the order of the text)} \
     [list [drawn $c1 $p0] [drawn $cb $p1] [drawn [ctx_fet [file join $scratch t5c] 1 0.15 $odd tt_mm] $p1] \
           [drawn $c1 [dict create n 0 short x why y]] \
           [drawn [ctx_fet [file join $scratch t5d] 1 0.15 $allon tt] $p1] [drawn $cq $p1]] \
     [list {} {} {} {} [sentence tt {}] \
-          "By the bench's line `MC_MM_SWITCH=1` the model draws its mismatch at random: every row but sigma(dVGS) is for one such draw of this transistor, not for the typical one; take the line out"]
+          "By the design variable `MC_MM_SWITCH=1` the model draws its mismatch at random: every row but sigma(dVGS) is for one such draw of this transistor, not for the typical one; delete it or set it to 0, run again, then open this window again"]
   ## what the row's note carries: a third element there, and only there
   set id [opa::new [ctx_fet [file join $scratch nosrv] 1 0.15 $tiny tt]]
   set ::opa::A($id,state) ready
@@ -258,11 +258,11 @@
   dict set c2 corner {tt_mm, tt_mm}
   set cn [ctx_fet [file join $scratch t9e] 1 0.15 $tiny tt_mm]
   dict set cn corner {}
-  check {T9 with the process terms switched on as well the sentence speaks of every row, the row of the matched pair too; a corner that draws the process terms is never named as the way out (the next one that draws nothing is); where a line of the bench alone sets the switch, that line is named and to take it out is the way out (issue 2337); a name is said once; with no corner's name the sentence begins without one} \
+  check {T9 with the process terms switched on as well the sentence speaks of every row, the row of the matched pair too; a corner that draws the process terms is never named as the way out (the next one that draws nothing is); where a `.param` line of the head alone sets the switch, the design variable is named with its way out (issue 2337); a name is said once; with no corner's name the sentence begins without one} \
     [list [drawn [ctx_fet [file join $scratch t9a] 1 0.15 $both tt_mm] $p1] \
           [drawn [ctx_fet [file join $scratch t9b] 1 0.15 $named mismatch] $p1] [drawn $cg $p1] [drawn $c2 $p1] [drawn $cn $p1]] \
     [list [sentence tt_mm tt {every row}] [sentence mismatch tt] \
-          "By the bench's line `MC_MM_SWITCH=1` the model draws its mismatch at random: every row but sigma(dVGS) is for one such draw of this transistor, not for the typical one; take the line out" \
+          "By the design variable `MC_MM_SWITCH=1` the model draws its mismatch at random: every row but sigma(dVGS) is for one such draw of this transistor, not for the typical one; delete it or set it to 0, run again, then open this window again" \
           [sentence tt_mm tt] [sentence {} tt]]
   ## the order of the text: a line of the section itself holds over what a
   ## file read on an earlier line sets, and not over one read on a later line
~~~

### The papers

* **Issue 2337**: "What it does now" has the bullet `A design variable that sets the switch` with the three
  sentences as the window shows them. Limits: the value taken whole (ruling 18: `{1 - 1}`, `'1 - 1'`, and that
  `{1}` and `'1'` read as numbers); the way out as it was driven, with what the status line and the note of
  `op_analyze` say of it; the refusal's four widths; the tip's four heights against `tt_mm`'s. Open point 5
  is reworded (a design variable that holds). The stamp is as it was (`open=6`: six Open points).
* **Issue 2338** (rulings 21, 22): the Limit of the family says "a design window that had a size written
  before it was maximized" and that one maximized from the size it came with is the same either way, and
  names the Waveforms window after a real drag as NOT measured; Open point 2 has the closing read's two facts
  (the form `Add Wire Label` cuts its message today after a second raise, 395 of 616 pixels, and shows it
  whole with the place alone; the maximized design window differs only where it had a written size) and names
  the Waveforms window as still to measure. The stamp is as it was (`open=2`).
* **Issue 2316**: its Limit that names the sentence of a line of the bench has the new words.
* **The spec** `doc/claude/specs/op_analyzer.md`: the bullet is `A design variable that sets a switch`, with
  `opa::_mm_var_out` and the value taken whole.
* **The two comments** (ruling 21): `opa::_mm_switch_values` says what it takes as a value; the one in
  `opaw::build` says that a window not as large as its content asks keeps the written size in both directions,
  and what that means for a window given ONE direction by hand. Both are in the diff above.
* **This receipt**: card R8 has its "to undo", card R9 its "asked" (in the repair pass's cards, above); look
  card M-1 has steps 8 to 14.

### The runs at the end, on the copy as it stands (`logs/chain.txt` after `q28 begins`)

One runner (`q28.sh`), one start at a time, each behind the guard and under `run_suites.sh`'s own `timeout`
(900 s), on a private Xvfb with openbox, 1920x1080 unless said. `ngspice` on PATH is the latest build
(`/home/analog/.local/bin/ngspice`) unless the line says "stock alone" (`/usr/bin/ngspice`; the latest build's
folder taken off PATH for that start). At its begin, 13:18:17: sha256 of the staged ngspice: 61cbb11735aecd26; md5 of src/opa.tcl 4a141e91485d, src/opa_window.tcl cc729ee54ae9, src/xschem.tcl 6d10f1ff1025.

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_opa_process_corner_2337` | ALL PASS (32) | ALL PASS (25), 7 skips | ALL PASS (32) |
| `test_opa_font_step_after_device_change_2338` | ALL PASS (7) | ALL PASS (0), 7 skips | ALL PASS (7) |
| `test_opa_mm_corner_draw_2316` | ALL PASS (33) | ALL PASS (30), 3 skips | ALL PASS (33) |
| `test_opa_mismatch_sigma_2282` | ALL PASS (88) | ALL PASS (70), 18 skips | ALL PASS (88) |
| `test_opa_window` | ALL PASS (128) | skips itself (no window): nothing ran | ALL PASS (128) |
| `test_opa_engine` | ALL PASS (320), 70 skips | ALL PASS (321), 69 skips | ALL PASS (320), 70 skips |
| `test_startup_quiz` | ALL PASS (901) | ALL PASS (816) | ALL PASS (901) |
| `test_opa_process_corner_2337` (stock alone) | ALL PASS (24), 1 skip | ALL PASS (17), 8 skips |  |
| `test_opa_mm_corner_draw_2316` (stock alone) |  | ALL PASS (21), 4 skips |  |
| `test_opa_mismatch_sigma_2282` (stock alone) |  | ALL PASS (52), 19 skips |  |
| `test_opa_font_step_after_device_change_2338` (stock alone) | ALL PASS (7) |  |  |
| `test_issue_stamp` | ALL PASS (102) | ALL PASS (102) |  |
| `test_registered_banner_1626` | ALL PASS (10) | ALL PASS (10) |  |
| `test_home_isolation` | ALL PASS (123) | ALL PASS (123) |  |
| `test_no_untitled_litter` | ALL PASS (31), 1 skip | ALL PASS (30), 2 skips |  |

* **34 starts: 33 green, 1 where the suite skips itself because it has no window on `--nogui`**
  (`test_opa_window`); none red, none timed out, none left out. The list is ruling 24's: the item's two suites,
  `test_opa_mm_corner_draw_2316`, `test_opa_mismatch_sigma_2282`, `test_opa_window`, `test_opa_engine` and
  `test_startup_quiz` on three arms, the first four on stock alone where they reach a simulator,
  `test_issue_stamp`, `test_registered_banner_1626`, `test_home_isolation` and `test_no_untitled_litter` on
  two. The 2337 suite has 32 checks on the display arm since row W7 (31 before).
* `tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The driver's `check_lists.tcl` on the copy: `stray entries outside the lists: 0`.
* The list began at 13:18:17 and its last line is of 13:31:00; the staged ngspice and the three source files have the
  same sums at its begin and at its end (sha256 of the staged ngspice: 61cbb11735aecd26; md5 of src/opa.tcl 4a141e91485d, src/opa_window.tcl cc729ee54ae9, src/xschem.tcl 6d10f1ff1025).
* **It is the second run of the list in this pass.** The first (lines `end3`, 13:03:24 to 13:16:24: 34 starts,
  33 green and the one that skips itself, the two checkers clean) had begun when I corrected a row's
  description, added row W7, one clause of a Limit of issue 2337 and one of a source comment (13:05 to 13:10:39);
  so after it, and after the
  2337 suite alone on five arms (lines `end3r`, green), the whole list ran again. No file of the copy's
  thirteen but this receipt was written after 13:10:39.

### Gaps I know of in this pass

* **The drive was not from the user's start line.** The bench was a scratch copy loaded as a script's sheet
  (`--pipe -q --script`, the settings file read by the probe), in the home the launcher arms. Not driven: the
  start line of card M-1's step 1 with a run after it, the key or menu entry that opens the Library Manager
  for a designer, the close of the ASE-L window after a run and what it asks, the quit after a run. Card M-1's
  steps 8 to 14 are a look debt for the user's own screen like the rest of the card (I filed nothing in the
  ledger).
* **The mismatch switch as a design variable** (`MC_MM_SWITCH=1`) was not driven through ASE-L; rows T6b and
  T5, T9 of the 2316 suite hold its sentence, and its way out is the same by the same reading of the last run.
* **The note of the command `op_analyze`** with a design variable was not driven as a command: rows T6 and S8
  hold the sentence (`opa::_mm_process`, `opa::mm_note`), and that a second call after a run reads the new
  state is by reading (`opa::run_state`).
* **No row holds the two measures of ruling 19.** The refusal's width against the status line and the tip's
  height against the tip of `tt_mm` with a design variable are a probe's figures at 1366x768 (rows W3 and W6
  hold them for the corners only; the window rows open no state with a variable). Row T8 holds the tip's text
  and rows T6, S8 the refusal's, so a change of the words reddens a row, but a longer true sentence would not
  be caught as too tall or too wide. Not measured at 1920x1080.
* **A value taken whole** is held by text rows (T6b); on a simulator it was measured by the closing reader
  (`{1 - 1}`: no draw on both), not again by me. `{ 1 }`, a number with blanks between braces, reads `?` as it
  did before the pass (card L2); what the simulators do with it is not measured.
* **The place of the tip at text sizes 12 and 13** (over the table's first rows; at 13 over the status line)
  is the same for every corner and older than the item; nothing was changed for it.
* **Not run**: the whole regression (the driver's); the thirteen suites of the shared raise (its text is the
  base's, and this pass changed nothing a window is raised by); `test_opa_engine` on stock alone.

### Choices of mine inside the rulings (each a confirm card)

* **L1, the note of `op_analyze` ends without the window.** Asked (rulings 19, 20): the tips say the way out;
  the status line keeps its fixed sentence; the note of the command is not named. Chosen: the sentence that
  says why, which a designer meets only as the command's `note:` line, ends `... the row is not worked out with
  such a variable; delete it or set it to 0, then run again`: a command has no window to open again. The other
  option: the tips' words there too (`..., run again, then open this window again`). To undo: the one literal
  in `opa::_mm_process` and the helper `line_why` of the suite.
* **L2, a number with blanks between braces.** Asked (ruling 18): a value that begins with a brace or a quote
  is taken whole and reads `?`; a plain number alone there reads as before. Chosen: the braces and quotes are
  taken off and nothing else, so `{1}` and `'1'` are numbers and `{ 1 }` is `?`, exactly as before the pass
  (nothing said for it). The other option: blanks inside taken off too, so that `{ 1 }` is said (a new
  behaviour nobody measured on a simulator). To undo or change: the `string trim` in
  `opa::_mm_switch_values`.
* **L3, the tips say the whole way out, with nothing to spare.** Asked (ruling 20): the whole way out if
  ruling 5 still holds with it. It holds: the tip is exactly as tall as the tip of `tt_mm` at text sizes 10,
  11 and 12 and lower at 13. To know before confirming: at text size 11 on a 1366 screen it therefore lies
  over the table's heading by 19 pixels, as the tip of `tt_mm` does, where the tip of `mc` (and this one with
  the first step alone: 217 high) stands clear above the table. The other option, ruling 20's own second
  arm: the tips say `delete it or set it to 0` and the Limit and the look card say the rest. To change:
  the one literal in `opa::_mm_var_out` and `WAY_OUT` in the suite.
* **L4, the way out where the variable is not the subject of the sentence.** In a corner that draws the
  mismatch (`tt_mm`) with the design variable, the tip's paragraph begins with the corner, so "it" would point
  at the corner. Chosen: `...; delete the design variable `MC_PR_SWITCH=1` or set it to 0, run again, then open
  this window again` (it was `; take the bench's line `MC_PR_SWITCH=1` out`); the tip is 212, 236, 248 and
  294 high there too. The info line's tip in that case is the corner's sentence with no way out, as before
  (no corner makes no draw while the variable holds). Row T8 has a term for it. The other option: the same
  pronoun as elsewhere. To undo: the argument of `opa::_mm_var_out` in `opa::_mm_tip`.
* **L5, what "open this window again" is.** Driven: Tools > `OP Analyzer` on the device again changes the
  window that is up; a window left alone does not change, also after the run. The words are the ruling's; the
  look card says "the window may stay up". Nothing to undo.
* **L6, where the drive ran.** Asked: "on a private display, in a rehearsal home, on a bench of the tree".
  Chosen: a scratch copy of the tree's bench `tb_ft_test` and its saved state, in the home the launcher arms,
  loaded as a script's sheet; the state opened by the product's command in three starts and through the
  Library Manager's lists in one. The other option: the user's start line with my copy of the settings as the
  home, as the earlier looks did; a run from there writes its files where the tree's bench stands, and I
  write no file of the tree that is not the item's. To do it that way: `run_look.sh` with a part that runs.
* **L7, `TMPDIR`.** The brief names `/home/analog/t15/M`; that folder does not exist and is not one of the
  three places I write in. I used `/home/analog/t15/m`, as in both earlier passes, and left it empty.
* **L8, a window row nobody asked for.** Asked: turn the rows that hold the old words; two terms in T6b.
  Chosen: besides those, row W7 (the window with a design variable: the row's words, the two tips in whole,
  the fixed refusal and that it is whole in the status line), with a control run that shows it red; until this
  pass no row opened the window with such a variable. It is not registered anew (the suite is). The other
  option: the probes' figures alone. To undo: the block of row W7 in the suite and its name in `W_ROWS`.

### About my own runs in this pass

* **Time.** Started 12:43:37 by `date`; the red runs at 12:57, the source changed at 12:58:53, 13:02:58 (the
  note of the command) and 13:10:39 (one clause of a comment; row W7 into the suite); this section at 13:31.
  Waits behind the guard in this pass: none (the load stood between 5 and 8). Nine minutes went to my first drive, whose probe was at fault
  (above); I wrote meanwhile.
* **One process tree at a time**, each start `sh ok_to_run.sh && nice -n 15 ionice -c 3 ...` under a `timeout`
  (`run_suites.sh`'s own for the suites, 900 s; 900 s for the drives and the measure; 600 s for the control
  run), `TMPDIR=/home/analog/t15/m` (card L7), `env -u DISPLAY AUDIT_DISPLAY=private`, queued by small runners
  (`q20.sh` to `q28.sh`), each waiting for the one before or for a word in the record. No `kill`, no build, no
  commit, no sub-agent; nothing started round the guard; `/home/analog/g15q` not run and not written in this
  pass; the reader's folder `/home/analog/gbs15/R15/Mv/r2/` only read (its `pt.tcl` copied into mine).
* **The staged ngspice** (the build behind the user's link `/home/analog/.local/bin/ngspice`) had the sha256
  `61cbb11735aecd26` at my first start (12:48:24), before and after each drive, and at my last (13:31, by my own command).
* **Slips of mine.** (1) The first drive's probe (above): nine minutes of a run that showed nothing. (2) I
  changed a row's description, added row W7, one clause of a Limit and one of a source comment after the end
  list had begun (13:05 to 13:10); so the list was run a second time, whole, after the last of those changes, and the second
  one is the list reported (the first: 34 starts, 33 green and one suite that skips itself, 13:03:24 to 13:16:24). (3) Nothing typed round the guard: the one syntax check of a runner script (`sh -n
  q28.sh`) went behind it.
* **Shared places.** `/tmp/Xschem.log*`: the newest was `17 12:11:44 /tmp/Xschem.log.9` before my first start
  (not mine: the pass began at 12:43) and the same at my end (listed, nothing written). No folder `/tmp/xschem_emergencysave_*` was listed or
  removed. My `TMPDIR`: empty at the end. Autosave files in the copy (`*~.sch`, `*~.sym`, outside
  `tests/headless/.scratch`): 0 at the start, 0 at the end. `git status --short` of the copy: 13 lines at
  the start and 13 at the end; the copy's head is `0f6a11679` as before. Nothing written under
  `/home/analog/dev`, `/home/analog/private`, `/mnt/c`, `~/.xschem`, `~/.spiceinit` or an ngspice tree; the
  build `.../build-ver_55/src/ngspice` was never run. No permission check refused a step.
## One more small pass (17 December): the first column

What was seen (`/home/analog/gbs15/driver/look22.md`, F1): in the window as it opens (940x561, text size 10) with
the design variable `MC_PR_SWITCH=1` the row's words `not with this variable` took their room from the names'
column: `sigma(dVGS`, `Operating po`, `-- compute`. Figures and sentences were right. Nothing of any sentence
is changed in this pass; the rulings on the words stand.

### Measured first: where the table's widths come from, on three builds

By reading (the same text in all three: `diff` of the block `opaw::note_width` to the end of `opaw::fit_note`
gives 0 lines between `/home/analog/g15q` at `8a41ff479` and the copy at `242902ae6`, and 0 between the joined
`/home/analog/g15trunk` at `121edb8f7` and the copy; the three column lines of `opaw::build` are the same too):

* `opaw::build` gives the names' column (`#0`) 130 pixels and makes it the table's one stretch column; the three
  figure columns get 78 each, fixed; the words' column gets `opaw::note_width` (the words' measure in `OpaMono`
  plus 16), fixed, with a least width of 0. The names' column had no least width of its own (the toolkit's 20).
* `opaw::fit_note` runs at every turn (from `opaw::refresh_rows`) and at every `<Configure>` of the table. At a
  turn in a table that was not short it gives the words' column the whole width of the words that stand there.
* The toolkit's own rule does the rest: a table that is on the screen does not ask for more when a column grows;
  it takes the growth from its stretch column, down to that column's least width. So words that come longer
  into a window that is already open are paid by the names. The landed code has this with its own longer words
  too (`mismatch model not read`, 23 letters): the cause is the words' column of issue 2282, not this item's
  words; this item's words (`not in this corner` 18 letters, `not with this variable` 22) are what shows it in
  two states a designer reaches by one choice.

Measured (`M/m_col.tcl` through each tree's own `tests/headless/gated_xschem.sh`, a private Xvfb of 1366x768
under openbox, `M_DUT` of the bench `tb_ft_test` with the suite's small library; logs `M/logs/col_before.txt`,
`col_copy0.txt`, `col_beforew.txt`, after the first cut `col_copy1.txt` and after the second `col_copy2.txt`
(the same figures); pictures `M/shots/col_*`). What the names
need there, by `font measure`: at text sizes 10, 11, 12, 13 the name `sigma(dVGS)` 88, 99, 110, 121 (and 20
pixels of the cell's own space before a name), the heading `Operating point` 126, 136, 149, 161 in its bold
face, the section line `-- everything else --` 168, 189, 210, 231. The window is 940, 1019, 1108, 1177 wide and
the table 527, 593, 666, 722, the same in every state and on every build.

| the names' column, pixels | as it opens (10) | 11 | 12 | 13 | back at 10 (window 1135) | made 150 narrower by hand | made wider |
|---|---|---|---|---|---|---|---|
| before the item (`8a41ff479`): `tt`, `mc`, with the variable (all three the same: the row has its figure and `2 FETs eq size`) | 163 | 215 | 274 | 316 | 358 | 208 | 400 |
| before the item, its own longest words given to the row before the window opens | 130 (window 979) | 134 | 184 | | 286 | 136 | 328 |
| the copy before this pass (`242902ae6`), `tt` | 163 | 215 | 274 | 316 | 358 | 208 | 400 |
| the copy before this pass, `mc` | 131 | 179 | 234 | 272 | 326 | 176 | 368 |
| the copy before this pass, the variable | **99** | 143 | 194 | 228 | 294 | 144 | 336 |
| the joined code (`121edb8f7`) | by reading: the copy's text, so the copy's widths | | | | | | |
| the copy after this pass, `tt` | 163 | 215 | 274 | 316 | 358 | 208 | 400 |
| the copy after this pass, `mc` | 134 | 179 | 234 | 272 | 326 | 176 | 368 |
| the copy after this pass, the variable | **134** | 144 | 194 | 228 | 294 | 144 | 336 |

What the column shows as the window opens: at 99 pixels `Operating po`, `-- compute`, `sigma(dVGS` (my picture
`M/shots/c_two.png`, the same as the look's); at 131 the names and the heading whole and the section line
`-- everything e`; at 163 `-- everything else` with its closing ` --` out of view.

**Is the cut in `mc` older than this item?** In part. Before the item `mc` had the names' column of `tt`, 163
pixels: the section line read `-- everything else`, its closing dashes cut. That cut is older (it is there in
`tt` on every build, at the first size) and it is NOT cured here: see the DECIDE below. From 163 to 131 in `mc`
is this item's (its words are longer than `2 FETs eq size`), and the squeeze itself is the landed words'
column's: one cause, cured in one place.

### Built: the names' column keeps its width (`opaw::fit_note`, one place)

The names' column gets a least width at every turn and every `<Configure>`: what its heading and the longest
name of a row need in the bold face of the target's row at the text size in use (8 pixels for the heading's
inset, 24 for the cell's own space before a name; 134, 144, 157, 169 at text sizes 10 to 13), and the room the
words' column may take is counted from that figure instead of the literal 130. The toolkit's stretch then stops
at it: words that come longer into a window that does not grow end at the table's right edge (this Tk's table
has no mark of its own for a cut), and the names stay. Nothing else is changed: the turn that gives the words
their whole width is as it was, so a window at its own size grows with a text size as it did (the table's
widths at the four text sizes are the same before and after).

The least width holds only while the table has room for its three columns of figures and that need. Below it
the names have what is left, as they had: the figures come before the names. My first cut of this change had
the least width at every width, and row W8 of `test_opa_mismatch_sigma_2282` (a row of the landed words'
column: a window dragged to 700x420 has no words' column, the three columns of figures whole and the names with
all the rest, 51 pixels) went red on it on the display and the `--logdir` arm (tag `fam5`, 16:57 and 16:57;
`{0 1 0 {78 78 78}}` for `{0 1 1 {78 78 78}}`). That row is the landed rule and I changed nothing of it: the
second cut (16:59) keeps it, in the same proc. The change is 11 lines of code and 8 of comment.

Every changed source line (`git diff src/opa_window.tcl` in the copy):

```diff
diff --git a/src/opa_window.tcl b/src/opa_window.tcl
index 25a89b622..0ed4e2631 100644
--- a/src/opa_window.tcl
+++ b/src/opa_window.tcl
@@ -1217,6 +1217,13 @@ proc opaw::note_width {{words {}}} {
 ## size must never be taken for a narrow one, or it would shrink at every
 ## turn); and words that change in a table that was not short get their whole
 ## width, so that a window at its own size grows with them as it did.
+## The names' column is never narrower than its heading and the longest name of
+## a row need at the text size in use (a name in the bold face of the target's
+## row, with the cell's own space before it): words that come longer into a
+## window that cannot grow are cut at the table's right edge, never the names.
+## (A section line is no row's name: it has the room that is there. And the
+## figures come before the names, as they did: in a table too narrow for the
+## three columns of figures and the names, the names have what is left.)
 proc opaw::fit_note {w {width {}}} {
   variable W
   if {![info exists W($w,tv)] || ![winfo exists $W($w,tv)]} { return }
@@ -1224,16 +1231,26 @@ proc opaw::fit_note {w {width {}}} {
   set words {}
   if {[info exists W($w,id)]} { catch {set words [opa::row_note $W($w,id) dvgs_sigma]} }
   set nw [opaw::note_width $words]
+  set need [expr {[font measure OpaBold [$tv heading #0 -text]] + 8}]
+  foreach it [$tv children {}] {
+    if {[lsearch -exact [$tv item $it -tags] head] >= 0} { continue }
+    set n [expr {[font measure OpaBold [$tv item $it -text]] + 24}]
+    if {$n > $need} { set need $n }
+  }
   set turn [expr {$width eq {}}]
   if {$turn} { set width [winfo width $tv] }
   set short 0
   set room 0
   if {[winfo ismapped $tv] && $width > 1} {
     ## (the names' own width, and the table's border on both sides)
-    set room [expr {$width - 130 - 4}]
+    set room [expr {$width - $need - 4}]
     foreach c {now ref change} { set room [expr {$room - [$tv column $c -width]}] }
     if {$room < $nw - 8} { set short 1 }
   }
+  ## (a table too narrow for its figures: the names have the rest, as they had)
+  set least [expr {$room >= 0 ? $need : ($need + $room > 20 ? $need + $room : 20)}]
+  if {[$tv column #0 -minwidth] != $least} { $tv column #0 -minwidth $least }
+  if {[$tv column #0 -width] < $least} { $tv column #0 -width $least }
   if {$turn && ![info exists W($w,note_short)]} { set short 0 }
   if {$short} {
     set nw [expr {$room < 0 ? 0 : $room}]
```

After the change, the variable, as the window opens: `Operating point`, `-- computed --`, `sigma(dVGS)` whole,
the words read `not with this varia` at the table's right edge (`M/shots/c_copy1_var.png`); `tt` is pixel for
pixel what it was (163); `mc` 134, the words whole.

### The rows, and how they were seen red

`tests/headless/test_opa_process_corner_2337.tcl`, display arm only (each prints its `skip:` line with the
reason on the arm without a display, as the suite's other window rows do):

* **W8** (the design variable): in the window as it opens the row has the words of a variable, the row's name
  has the whole width it needs (its place in its cell is read off the table by `identify element`, against
  `font measure` of the name) and the column is as wide as its heading's measure; the same one text size up and
  two; then the window made 820 wide by hand: name and heading as before and the words' column narrower than
  its words. **Red first** on the copy before the edit (`M/logs/s_red5_display_test_opa_process_corner_2337.log`,
  16:52): `{0 {{not with this variable} {0 0} {1 1} {1 1} {1 1} 1}}` against `{1 1}` in the first place: the
  window as it opens, and nothing else. Green after the edit (`s_green5_display_...`, 34 checks).
* **W9** (the corner `mc`): the same three places. It was GREEN before the edit as well (131 pixels hold the
  name and the heading): it is a fence for the state, not a row seen red, and I say so.

### The paper

Issue 2337's file, Limits: one bullet (the words give way to the names; a section line is no row's name and is
cut where the column has less than it needs, as before this issue). The stamp line is untouched.

### The family on the copy as it stands, three arms (`M/logs/chain.txt`, tag `fam6`, 17:00:36 to 17:17:16)

One start at a time behind the guard, niced, `TMPDIR=/home/analog/t15/m2`, a private Xvfb of 1920x1080 under
openbox on the display arms. Checks passed (and `skip:` lines) per arm; 32 of 33 starts green and one that skips itself where there is no window. The last two
suites of the list are not files of this copy (they came with other items and are in the joined copy): their
six starts ended at once with `FATAL: no such test file` and verify nothing here; they are the joined copy's to run.
(A first list, tag `fam5`, on the first cut: 15 starts, 13 green and the two red ones named above; I ended it
with my runner's own word file and it left 24 starts out, each a line of the record. The table is the whole
list run again after the second cut.)

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_opa_process_corner_2337` | 34 | 25 (9 skip) | 34 |
| `test_opa_font_step_after_device_change_2338` | 7 | 0 (7 skip) | 7 |
| `test_opa_mm_corner_draw_2316` | 33 | 30 (3 skip) | 33 |
| `test_opa_mismatch_sigma_2282` | 88 | 70 (18 skip) | 88 |
| `test_opa_window` | 128 | skips itself (it needs a window) | 128 |
| `test_opa_engine` | 320 (70 skip) | 321 (69 skip) | 320 (70 skip) |
| `test_startup_quiz` | 901 | 816 | 901 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_no_untitled_litter` | 31 (1 skip) | 30 (2 skip) | 31 (1 skip) |
| `test_short_line_where_you_look_2321` | no such file in this copy | no such file in this copy | no such file in this copy |
| `test_key_setting_value_in_log_2327` | no such file in this copy | no such file in this copy | no such file in this copy |

### What was not done, and what the driver must decide

* **DECIDE: the section line `-- everything else --`.** The brief names it among what the names' column must
  hold. I left the section lines out of the least width, because with them in it the plain state loses: the
  column would need 192 pixels at text size 10, the window as it opens gives the table 527, the figures take 234
  and the border 4, so the words' column would have about 97 and `2 FETs eq size` would read `2 FETs eq s` in `tt` (computed from the widths, not driven),
  where it is whole on every build. As built, the section line has what room is there: `-- everything else` in
  `tt` (as before the item) and `-- everything e` in `mc` and with the variable (134 pixels). The ways on:
  (a) as built; (b) the section lines in the least width too (one line less in `opaw::fit_note`): the words
  give way to them in every state as the window opens, `tt` included; (c) the window opens about 31 pixels
  wider at text size 10 (971 for 940; the names' first width in `opaw::build` from the names instead of 130),
  then (b) costs `tt` nothing: that is the second place the brief told me to stop at, so it is not built.
* **DECIDE: words cut with no mark.** This Tk's table cuts a cell at its edge without a mark; `not with this
  varia` ends at the table's right edge. The whole words are in the tip of the operating point and in the
  status line's refusal. Making the window as it opens wide enough for them is (c) again, with 64 pixels more.
* Not measured: the user's own Windows X server; a screen smaller than 1366x768; a real drag of the window's
  edge in the suite's row (it sets the width through the window manager; my probe's drags are real ones).
* The rulings 25 to 28 named in the brief I have not read (my copy of the rulings file ended at 24 when I read
  it); I changed no word of any sentence, so none of them is touched.

### About my own runs in this pass

* **Time.** The pass began at 16:40:26 by `date`; these lines were written at 17:18:13. The guard made none of my
  starts wait in this pass (`M/logs/guard.log` has 32 lines, the 32 it had when the pass began: it writes a
  line only for a wait). Of the minutes between, about 17 were the two family lists running, which I waited on.
* **My starts**, each behind the guard, niced, one at a time (`M/logs/chain.txt` from `q30 begins`): five
  column probes through a tree's own `gated_xschem.sh` (one on the copy before the change and one after each
  cut; two on `/home/analog/g15q` through its own launcher, nothing written there); the suite once before the
  edit (red) and once after; the first family list (15 starts) and the whole second one (39); a few `convert`
  crops of my own pictures. No simulator by hand, no build, no `kill`.
* **Slips of mine.** (1) The first cut held the names' least width at every width and reddened a row of the
  landed words' column (above); the family found it, not I before it: one more cut and the whole list a second
  time. (2) My column probe's own verdict `whole` compares the column with the name's measure alone, without the
  20 pixels before a name: at 99 pixels it printed `whole` where the picture shows `sigma(dVGS`; the suite's
  row reads the name's real place and does not have this fault. The probe's widths are right, its verdict word
  is not used anywhere in this receipt.
* **Shared places.** `/tmp/Xschem.log*`: the newest was `17 14:18:32 /tmp/Xschem.log.9` before my first start
  and is `17 14:18:32 /tmp/Xschem.log.9` now (listed, nothing written). No folder `/tmp/xschem_emergencysave_*` was listed or
  removed. `/home/analog/t15/m2`: 0 entries at the end. Autosave files in the copy (`*~.sch`, `*~.sym`,
  outside `tests/headless/.scratch`): 0 at the start, 0 at the end. `git status --short` of the copy: 0
  lines at the start, 4 at the end (`src/opa_window.tcl`, the suite, the issue's file, this receipt); the
  head is `242902ae6`, nothing committed. The staged ngspice: sha256 `61cbb11735aecd26` at the start and at the end. Nothing
  written under `/home/analog/dev`, `/home/analog/private`, `/mnt/c`, `~/.xschem`, `~/.spiceinit` or an
  ngspice tree; the build `.../build-ver_55/src/ngspice` was never run. No permission check refused a step.
## A last small pass (17 December): a window dragged wider

What was seen (`/home/analog/gbs15/driver/look22b.md`, F1): the analyzer's right edge dragged 41 pixels to the
right (981x561), the design variable deleted in ASE-L, the device clicked, Tools > `OP Analyzer` picked again:
the window was back at 940x561. A window dragged narrower (870) kept its width through the same pick. Issue
2338's Limit said both keep it.

### Measured first, on three builds

`M/m_wide.tcl` through each tree's own `tests/headless/gated_xschem.sh` on a private Xvfb of 1920x1080 under
openbox, `M_DUT` of the bench `tb_ft_test`; the right edge dragged with a real pointer in every case (no case
fell back to a written size); the window opens 940x561 at text size 10. Each cell is the window's size after
the action, in a window opened anew for the case. Logs `M/logs/wide_before.txt`, `wide_joined.txt`,
`wide_copy0.txt` (nothing between the drag and the action), `wide_tbefore.txt`, `wide_tjoined.txt`,
`wide_tcopy0.txt` (a ttk style set between them) and `wide_tcopy1.txt` (the copy after the change).

| build, and what stood between the drag and the action | dragged wider by 40 (980x561): Tools > `OP Analyzer` on the same device / on another (`M_BIAS`) / `aA` / a corner change | dragged narrower by 70 (870x561): the same four |
|---|---|---|
| before the item (`/home/analog/g15q`, `8a41ff479`), nothing between | 980x561 / 980x561 / 980x609 / 980x561 | 870x561 / 870x561 / 870x609 / 870x561 |
| the item as first joined (`/home/analog/g15j`, `121edb8f7`), nothing between | 980x561 / 980x561 / 980x609 / 980x561 | 870x561 / 870x561 / 870x609 / 870x561 |
| the copy before this pass (`06522f751`), nothing between | 980x561 / 980x561 / 980x609 / 980x561 | 870x561 / 870x561 / 870x609 / 870x561 |
| before the item, a ttk style set between | 980x561 / 980x561 / 980x609 / 980x561 | 870x561 / 870x561 / 870x609 / 870x561 |
| the item as first joined, a ttk style set between | **940x561 / 940x561** / 980x609 / 980x561 | 870x561 / 870x561 / 870x609 / 870x561 |
| the copy before this pass, a ttk style set between | **940x561 / 940x561** / 980x609 / 980x561 | 870x561 / 870x561 / 870x609 / 870x561 |
| the copy after this pass, a ttk style set between | 980x561 / 980x561 / 980x609 / 980x561 | 870x561 / 870x561 / 870x609 / 870x561 |
| the copy after this pass, nothing between (same device, another) | 980x561 / 980x561 | 870x561 / 870x561 |

**Did a window dragged wider keep its width before the item?** Yes, in every case, with a style set or not.
**Which change of mine lets it go?** Issue 2338's test in `opaw::build` ("is the window as large as its
content asks?"), not the names' least width: the item as first joined, which has no least width, does the same.
It does not show by the drag and the pick alone. It needs one more thing between them, which a session with
ASE-L has: a ttk style set anywhere in the program (`ttk::style configure`; ASE-L's `ase::theme` sets several).
The toolkit then lets every ttk widget ask for its size again, and a table asks for the sum of the widths its
columns HAVE: the names' column has taken the 40 pixels of the drag as the table's stretch column, so the table
asks 567 for 498 and the window asks 980x561, exactly what it is. The test then read "nobody sized it", gave
the size back to the content, and the new content asked 940. A window dragged narrower is never as large as
its content asks (the rows above and below the table ask 940), so it kept its width. `aA` and a corner change
build nothing again and never ran the test: there the toolkit's own record of a size given by a drag holds.

### Built: a size given by hand is remembered when the window gets it

`opaw::build` (the test for "sized by hand") and a small proc that feeds it, `opaw::_sized`: 7 lines of code
and 8 of comment. The window's `<Configure>` says each change of its size; a size that is not what the content
asks at that moment was given by hand, and the window keeps that mark until its size changes again. The test
in `opaw::build` is the one it was, and a window with the mark is not "as large as its content asks" whatever
its content asks later. A move of the window (the same size) changes nothing; a size given back to the content
(`wm geometry .opa {}`) changes the size and so takes the mark away.

Why not the brief's example (the content's width measured with the names at their least width): I worked it
through and it has a fault. A window that grew by its own content (the words of a design variable are 64
pixels longer than `2 FETs eq size`; by the toolkit's rule above a window nobody sized follows them once a
style is set: read, not driven) and whose words then become
short again would be read as dragged wider, would keep the written size at the next pick, and from then on
`aA` would change the text and not the window: issue 2338's own fault back, in the flow of the look card. The
mark says what happened to the window, the widths cannot.

Every changed source line (`git diff src/opa_window.tcl` in the copy):

```diff
diff --git a/src/opa_window.tcl b/src/opa_window.tcl
index 0ed4e2631..6141a540b 100644
--- a/src/opa_window.tcl
+++ b/src/opa_window.tcl
@@ -161,16 +161,19 @@ proc opaw::build {w} {
   opaw::fonts
   set panel [opaw::color panel]
   ## Is a window that is there as large as its content asks (nobody gave it a
-  ## size by hand)? Then it is to follow its content after this too.
+  ## size by hand)? Then it is to follow its content after this too. (A size
+  ## given by hand stays one though the content asks for it now: opaw::_sized.)
   set own 0
   if {[winfo exists $w]} {
     set own [expr {[winfo ismapped $w] && [winfo width $w] == [winfo reqwidth $w]
-                   && [winfo height $w] == [winfo reqheight $w]}]
+                   && [winfo height $w] == [winfo reqheight $w]
+                   && !([info exists W($w,hand)] && $W($w,hand))}]
     foreach c [winfo children $w] { destroy $c }
   } else {
     toplevel $w -background $panel
     wm protocol $w WM_DELETE_WINDOW [list opaw::close $w]
     bind $w <Destroy> [list opaw::_destroyed $w %W]
+    bind $w <Configure> [list opaw::_sized $w %W %w %h]
   }
   wm title $w "OP Analyzer - [dict get $ctx inst]  [string map {sky130_fd_pr__ {}} [dict get $ctx model]]"
   set W($w,fields) {}
@@ -331,6 +334,19 @@ proc opaw::build {w} {
   }
 }
 
+## Did the window's last change of size give it what its content asked? One
+## that did not was given by hand (a drag of an edge, a size written to the
+## window), and that is remembered: the table asks for the width it has as soon
+## as a style of the toolkit is set anywhere in the program, so a window
+## dragged wider is later as large as its content asks, and it lost its width
+## at the next Tools > OP Analyzer.
+proc opaw::_sized {w which width height} {
+  variable W
+  if {$which ne $w || ([info exists W($w,size)] && $W($w,size) eq "$width $height")} { return }
+  set W($w,size) "$width $height"
+  set W($w,hand) [expr {$width != [winfo reqwidth $w] || $height != [winfo reqheight $w]}]
+}
+
 proc opaw::_destroyed {w which} {
   variable W
   if {$which ne $w} { return }
```

### The row, and how it was seen red

`tests/headless/test_opa_font_step_after_device_change_2338.tcl`, display arm only (a `skip:` line with its
reason on the arm without a display, as the suite's other rows):

* **F8**: the window made 40 pixels wider (the size written with `wm geometry`, as the suite's other rows size
  a window), a ttk style set, then Tools > `OP Analyzer` on the same transistor, `aA` and Ctrl+`aA`: the window
  is 40 pixels wider than it was after each. **Red first** on the copy before the edit
  (`M/logs/s_red6_display_test_opa_font_step_after_device_change_2338.log`, 17:40): `{40 ready -66 13 0}` for
  `{40 ready 40 40 40}`: the pick gave the window its content's width. Green after the edit (`s_green6_...`,
  8 checks).
* Row F7 of that suite cleared every `<Configure>` binding of the window when it was done with its own; it now
  puts back what was bound before (two lines), or the rows after it would run without the window's own binding.

### The papers

Issue 2338's file, Limits: the first bullet says what "nobody gave it a size" is read as now (the size at the
moment the window is built again AND the last change of its size); the bullet on a window made wider or
narrower at ONE edge says that a wider one does what a narrower one does, and why that needed the mark. The
stamp line is untouched.

### The family on the copy as it stands, three arms (`M/logs/chain.txt`, tag `fam7`, 17:42:57 to 17:57:05)

The 11 suites of `/home/analog/gbs15/R15/joinM_list.txt` that are files of this copy (the two that are not are
left out, each a line of the record), one start at a time behind the guard, niced,
`TMPDIR=/home/analog/t15/m2`, a private Xvfb of 1920x1080 under openbox on the display arms. Checks passed (and
`skip:` lines) per arm; 32 of 33 starts green and one that skips itself where there is no window.

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_opa_process_corner_2337` | 34 (run again alone: see the slip) | 25 (9 skip) (run again alone: see the slip) | 34 (run again alone: see the slip) |
| `test_opa_font_step_after_device_change_2338` | 8 | 0 (8 skip) | 8 |
| `test_opa_mm_corner_draw_2316` | 33 | 30 (3 skip) | 33 |
| `test_opa_mismatch_sigma_2282` | 88 | 70 (18 skip) | 88 |
| `test_opa_window` | 128 | skips itself (it needs a window) | 128 |
| `test_opa_engine` | 320 (70 skip) | 321 (69 skip) | 320 (70 skip) |
| `test_startup_quiz` | 901 | 816 | 901 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_no_untitled_litter` | 31 (1 skip) | 30 (2 skip) | 31 (1 skip) |

### What was not done, and what the driver must decide

* **DECIDE: is this one place?** The brief allows `opaw::build` or the test it uses, about 10 lines, one place.
  What is built is that test and a 5-line proc beside it that the window's `<Configure>` calls. If that is a
  second place for the driver, the way back is to take these lines out and to let the Limit say: "A window
  made wider keeps its width at `aA` and at a corner change; at the next Tools > `OP Analyzer` it goes back to
  the width its content asks once a ttk style was set anywhere in the program after the drag (ASE-L sets
  one), because its table then asks for the width it has."
* Not driven through ASE-L's own doors: my probe and the row set a ttk style of their own; that ASE-L's
  `ase::theme` runs when a design variable is deleted is read off the look's finding and the code, not driven
  by me. The look card typed again is the check of that.
* The mark is taken when a size ARRIVES. A window that is given its content's size while a newer request is
  on its way (two presses of `aA` at once) has the mark for a moment and loses it when the last size arrives;
  Tools > `OP Analyzer` picked in that moment keeps the size the window has, as issue 2338's first Limit
  already says of a size on its way.
* Not measured: a drag of the LEFT, top or bottom edge; the user's own Windows X server; a window manager
  other than openbox.

### About my own runs in this pass

* **Time.** The pass began at 17:33:03 by `date`; these lines were written at 17:57:18. The guard made none of my
  starts wait (`M/logs/guard.log` has 32 lines, as when the pass began: it writes a line only for a wait).
  About 17 of the minutes between were the family list running, which I waited on.
* **My starts**, each behind the guard and niced (`M/logs/chain.txt` from `q40 begins`): seven probes through a
  tree's own `gated_xschem.sh` (three on the copy, two on `/home/analog/g15q`, two on `/home/analog/g15j`;
  nothing written in the last two: each tree's `git status` is as it was); the suite once before the edit
  (red) and once after; the family list; three starts run again (the slip below). No simulator by hand, no
  build, no `kill`.
* **Slips of mine.** (1) TWO process trees of mine ran at once for 18 seconds: I started the family's runner at
  17:42:50 on a look at the record that showed the suite's line, while the last probe of the runner before it
  was still on its last cases (it ended at 17:43:08). The three starts of `test_opa_process_corner_2337`
  fell into that time; they were green, and I ran the three again alone at the end (tag `fam7b`): the table
  has those. (2) What the receipt says of a window that grows by its own words once a style is set is read off
  the toolkit's rule and the measured case of the dragged window; that case itself was not driven.
* **Shared places.** `/tmp/Xschem.log*`: the newest was `17 14:18:32 /tmp/Xschem.log.9` before my first start
  and is `17 14:18:32 /tmp/Xschem.log.9` now (listed, nothing written). No folder `/tmp/xschem_emergencysave_*` was listed or
  removed. `/home/analog/t15/m2`: 0 entries at the end. Autosave files in the copy (`*~.sch`, `*~.sym`,
  outside `tests/headless/.scratch`): 0 at the start, 0 at the end. `git status --short` of the copy: 0
  lines at the start, 4 at the end (`src/opa_window.tcl`, the 2338 suite, issue 2338's file, this
  receipt); the head is `06522f751`, nothing committed. The staged ngspice: sha256 `61cbb11735aecd26` at the start and at the
  end. Nothing written under `/home/analog/dev`, `/home/analog/private`, `/mnt/c`, `~/.xschem`,
  `~/.spiceinit` or an ngspice tree; the build `.../build-ver_55/src/ngspice` was never run. No permission
  check refused a step.
