# R15-N: two selections that the session log replays otherwise, and a finger count above the range (issues 2310, 2311, 2312)

Builder's receipt, item N of the fourth batch of the twelfth round. Copy `/home/analog/g15n`
(a linked worktree at `b0238dca5`; the issue stamps name `87d1c663c`, the user's tree, of
which `b0238dca5` is not yet an ancestor). The code before: the copy's own first build (the
binary before my C change went in) and the three files kept as they were in
`/home/analog/gbs15/R15/N/pristine/`. Nothing is committed. Probes, logs and the user-form
chain: `/home/analog/gbs15/R15/N/`.

**Read the last section first.** `## Repair pass (17 December)` at the end of this file is
what stands after the second reading and the rulings of the batch's driver: the rule of
`rect_line_edge_texts()` is wider than the tables and "What is built" below say (every text
the rectangle holds, touches or comes near is named), three more doors of issue 2311 are
cured, the sentence of issue 2312 is respelled, and a series count follows the finger
count's rule. The sections between here and there are the first pass as handed back, with
three corrections marked in place.

**C functions changed or added**

| name | file | what changed |
|---|---|---|
| `rect_line_edge_texts()` | `src/callback.c` | NEW, static, between `rect_line_try()` and `rect_line_solve()`, with the constant `RECT_EDGE_PART` before it: for every text whose own line is not written yet, the box (as `select_inside()` measures it) made smaller and made larger by one part in `RECT_EDGE_PART` is asked the line's own test against the line's area; where the answers differ it writes `xschem select text <n>` or `xschem select text <n> clear` through `log_action_noecho()` |
| `rect_line_solve()` | `src/callback.c` | two calls of it: behind the one line that gives the end (`best_d == 0`), and behind `rect_line_say()` in the fallback, where its lines are counted in the count line |

One sentence of the comment over the rectangle's writer (issue 2251's) names the new function.
No other C function, no header, no Tcl variable newly read by C.

**Tcl procs changed**

| name | file | what changed |
|---|---|---|
| `select_same_cell` | `utils/select_same_cell.tcl` | its loop over the devices it takes writes one `xschem log_action -noecho "xschem select instance $i"` behind each `xschem select instance $i` |

**Python functions changed**

| name | file | what changed |
|---|---|---|
| `examine()` | `sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_cleanup.py` | a pass before its loop over the table's lines names a finger count that is more fingers than fit (set `left`); the loop passes over that count's line and the line of the width it divides; at the end, where such a device has other corrections, they are said as not corrected and dropped. Two lines of the module's help text |

**Other files**: the three suites named below (new); `tests/run_regression.tcl` (the three in
both lists, before `headless/test_no_untitled_litter`); `tests/headless/test_own_deselect_line_2278.tcl`
(row B2278-U1 turned); `tests/headless/test_sky130_geometry_cleanup.tcl` (the fixture's M11,
rows GC0, GC5 and GC8 turned); `src/startup_quiz_bank.tcl` (three questions);
`doc/claude/issues/2310-*.md`, `2311-*.md`, `2312-*.md` (new); `doc/claude/issues/2251-*.md`,
`2278-*.md`, `2204-*.md` (one sentence each: built since); `doc/claude/specs/sky130_geometry_guards.md`
(one bullet).

## What is built

### Issue 2310: a text with its edge on a selection rectangle's edge is named by itself

**What a user saw, measured on the code before** (the binary of the copy's first build; rows
T1 to T5, each red; the lines are the product's own, from the suite's `FAIL-why:` lines).
A selection rectangle writes one line, `xschem select_inside` with its four figures, proved
in the session's view. A text is held by its box, and `text_bbox()` measures the box with
the view's font at the view's zoom, so the box's edge lies elsewhere at another zoom. With
the rectangle's edge on the text's edge:

| the rectangle | the session ended with | its line given again at the other zoom ended with |
|---|---|---|
| plain, right edge on the text's edge (T1) | the text and the wire | the wire alone |
| dragged out past the text and back, `incremental_select` on (T2) | the text | nothing |
| the same rectangle where the text lies a hair outside (T3) | the wire alone | the wire AND the text |
| dragged to the left, touching the text by a hair (T4) | the text | nothing |
| Alt held, everything selected before (T5) | nothing | the text |

The same in all three replays (this xschem, a fresh one on the display, a fresh one without a
display), and the Delete key after it deleted another set than in the session.

**Why.** The line is right in the view it was proved in; nothing in it says which texts
lay so near the area's edge that the font's measure decides.

**What it does now.** Behind the rectangle's line the log's FILE holds one line for every
text whose box the line's area takes or leaves by less than one eighth of the box's own
width and height, with the mark the session ended with:

    xschem select_inside 759.4787301 20.35540267 990 149.4473138 replace nostretch
    xschem select text 0

    xschem select_inside 760 20 990 149.4473138 0
    xschem select text 0 clear

(from the log of the suite's own run). The Command window is shown what it was shown before.
A rectangle with no text near its edge writes what it wrote (row B1); the lines of the
fallback (no one line gives the end) are what they were, with such a text named behind them
and counted in the count line (read, not driven).

**Measured on the suite's display** (a private Xvfb, 1920x1080, the suite's `note:` line,
run M): the right edge of the bench's text (`hello edge`, size 0.4) at nine zooms from the
whole-sheet view 0.96051 to twice that: least 1007.1924 (zoom 1.1526), most 1011.4186 (zoom
1.921), apart by 4.2262 sheet units; the text is 107.192 to 111.419 wide. So the edge moved
by four hundredths of the text's width; the band is twelve and a half.

CORRECTED in the repair pass (the second reader's measurement): that figure holds for this
one text (size 0.4, ten letters, zooms 0.96 to 1.92) and, in general, for sizes 0.6 and up at
zooms below 2. At the whole-sheet zooms of the tree's benches the worst movement of an edge
between neighbouring zooms is 0.457 of the box at size 0.2, 0.224 at size 0.3 and 0.146 at
size 0.4, and between zooms 2 and 4 every size up to 1.0 is outside the band for some string
(0.129 to 0.520). The figures are in issue 2310's first Limit; what was built for it is under
`Repair pass (17 December)` below.

**A premise of mine that the runs corrected.** I had read `text_bbox()` as measuring
without a font where there is no display. It does not: `create_memory_cairo_ctx()` gives a
display-less xschem a font to measure with, and in the red runs its replay ended as the
display's replay did. The suite's comments, the source comment and the issue file say what
was measured.

### Issue 2311: the same-cell key writes one line for each device it selects

**What a user saw, measured on the helper as it was** (rows L1 to L3 red, `S2311_HELPER`
naming the unchanged file): R1 clicked, Ctrl-Alt-h's proc: the session ended with R1 and RD
selected; the file gained `xschem select_at ... -pick ...` and `xschem unselect_all`, and
nothing for the two devices. The log given again ended with NOTHING selected (this xschem
and a fresh one), and the Delete key that took R1 and RD in the session took nothing in
the replay. The same with V1 (one device) and with a label (eight).

**Why.** Issue 2278 made the helper's deselect a line of the file; the selects that follow
it (`xschem select instance $i`, a scripted call) write nothing.

**What it does now.** `select_same_cell` writes `xschem select instance <n>` into the file
alone for each device it takes, behind its deselect. The Command window is told the count
once, as before (`selected 2 instance(s) of ...`). The key that takes nothing (nothing
selected and no Library Manager; devices of several cells selected) writes no line (rows N1,
N2).

**In the user's form** (run U, 03:25: their start line `./sky130A/run.sh ...tb_bandgap.sch
--norecent` from a scratch copy of the workarea, a copy of their settings, a private Xvfb
of 1366x768 with openbox, the REAL key through its binding `select_same_cell; break`;
`/home/analog/gbs15/R15/N/uf/logs/uf_samecell_rec.txt` and `_rep.txt`): V1 clicked, Ctrl-Alt-h:
5 devices selected (V1 to V5). The Command window was shown two lines, the click's and
`selected 5 instance(s) of devices/vsource/symbol`. The file gained

    xschem select_at 250 -290 -pick 16.89828749
    xschem unselect_all
    xschem select instance 4
    xschem select instance 6
    xschem select instance 10
    xschem select instance 18
    xschem select instance 21

The Delete key then left 21 of the 26 devices. In a fresh xschem on a fresh copy of the
sheet the log given again ran clean, and after it and the Delete key the same 21 devices
stood: the two ends compare equal, after the replay and after the Delete key. The sheet's file was left
as it was (same md5 as the tree's), no file with `~` beside it.

### Issue 2312: the cleanup utility names a finger count above the range

**Measured first, what it does today** (the unchanged utility with its table beside it, on a
sheet of my own folder, `SKY130_GEOMETRY_CLEANUP_DIR` under my folder; a first run that
previews, then `--apply-all --allow-unversioned`; `/home/analog/gbs15/R15/N/today/`):

| as written | today's `--apply-all` wrote |
|---|---|
| `W=1 nf=5e3` (nfet_01v8) | `W=1009.68 nf=2404` |
| `W=1 nf=5000` | `W=1009.68 nf=2404` |
| `W=1 nf=1e30` | `W=1009.68 nf=2404` |
| `W=1000 nf=250` (nfet_g5v0d16v0) | `W=1010 nf=202` |
| `W=wp nf=5000` | `W=wp nf=2404` |
| no `W`, `nf=3000` | `nf=2404` |
| `W=0.42 nf=3000` (the `_nf` cell) | `nf=2404` |
| `W=1010 nf=2405` | `nf=2404` |

All eight under "CHANGES THE CIRCUIT (written only by --apply-all)", exit 0, "CHANGED (8
instances)". So the card's case is real and wider than `5e3`: a plain count above the range
is rewritten too, and where the width was small the width is raised with it (a transistor
of width 1 becomes one of width 1009.68).

**What it does now.** `examine()` names every finger count that is more fingers than fit
(the count, as the rule of a whole number reads it, times the least width of a finger above
the most the whole width may be), in the words of today's reason with the cure added:
`nf=5e3 is more fingers than fit: at least 0.42 each and at most 1010 in all allows 2404: a
count above the range is left as it is, set it by hand`, under "not corrected by this
tool", and writes NOTHING of that device: not the count, not the width, and not another
correction of it (a length below the least is said as `... not corrected on a device whose
finger count is left as it is, correct it by hand`).

**Measured as safe and left as it was** (rows K1 to K3, green on the utility as it was and
now): the last count that fits (`W=1010 nf=2404`) is not named; a count that fits and is no
whole number is still written as one (2.5 to 3, 0 to 1, 5e2 to 500; 08 is left); a width too
small for a count that fits is still raised (`W=1 nf=5` to `W=2.1`); a width above the most
is still brought down (`W=2000 nf=4` to `W=1010`); a device whose table has no range for the
count (an ESD transistor) still has `5e3` written as `5000`.

**The changed utility on that sheet** (run P, 03:35, the eight devices as written plus `L=0.1
W=1 nf=5000` and `L=0.1 W=1 nf=1`; `/home/analog/gbs15/R15/N/today/after_*.out`): the preview
names each of the nine counts under "not corrected by this tool" in the sentence above,
proposes nothing for them, says the ninth device's length with it (`L=0.1 is below the
minimum 0.15: not corrected on a device whose finger count is left as it is, correct it by
hand`), and proposes `L=0.1 -> L=0.15` for the tenth. `--apply-all` wrote that one line and
nothing else (the diff is that line), "10 findings this tool does not correct", exit 1.

### Rows, and how each was seen red

| suite | rows | red on the code before |
|---|---|---|
| `test_text_edge_line_2310` | T1 T2 T3 T4 T5 B2 | run A_2310_logdir, 23:42, the binary of the copy's first build (sha256 `2e1fa578c4ee`, `callback.c` as it was): `RESULT: 6 FAILED (5 passed)`: T1 to T5 red as in the table above, B2 red (no line names the text); C1 M1 B1 E1 E2 green. The layout of the suite was moved after that run (About my own runs), so the rows as they stand were run on the code before once more: run R_2310_logdir_before, 03:35 (the unchanged `callback.c` put in, `make`, binary `2e1fa578c4ee` again): `RESULT: 6 FAILED (5 passed)`, the same six, e.g. T1 `{0 1 1 1 {xschem select_inside 759.4787301 20.35540267 990 149.4473138 replace nostretch} 1 ...}`: one line, and the replays did not end as the session. The changed file went back in (`make`, binary `f8e4d1841baf` again; `cmp` says the tree holds the changed file) |
| `test_same_cell_key_selects_2311` | L1 L2 L3 | run A_2311_logdir, 23:42: `RESULT: 3 FAILED (5 passed)`, the helper as it was (`S2311_HELPER`): no `xschem select instance` line, the replays end with nothing selected. K1 N1 N2 E1 E2 green |
| `test_cleanup_names_finger_count_above_range_2312` | F1 F2 F3 W1 W2 S1 | run A_2312_nogui, 23:46, the utility as it was (`S2312_TOOL`, its table beside it): `RESULT: 7 FAILED (2 passed)`: F1 F2 F3 W1 W2 S1 red (the count and the width proposed, and written by `--apply-all`); K2 K3 green; K1 red through my own fixture, corrected since. With the fixture corrected: run T_2312_nogui_before, 03:35: `RESULT: 6 FAILED (3 passed)`: the same six red, K1 K2 K3 green |

Rows that are green before and after by design (what stays): 2310 C1 M1 B1; 2311 K1 N1 N2;
2312 K1 K2 K3; and the fixture's own E1 E2 in the first two.

### Runs on the copy as it stands

Binary `f8e4d1841baf` (the copy's build with the changed `callback.c`), every run through
`tests/headless/run_suites.sh` on a private Xvfb, 17 December 03:25 to 03:38 unless a time is
given; "log" is `--logdir`, "none" is `--nogui`, "display" is the plain display arm.

| suite | log | none | display |
|---|---|---|---|
| `test_text_edge_line_2310` | ALL PASS (11) | ALL PASS (3), 1 skip | ALL PASS (3), 1 skip |
| `test_same_cell_key_selects_2311` (23:50) | ALL PASS (8) | ALL PASS (3), 1 skip | ALL PASS (3), 1 skip |
| `test_cleanup_names_finger_count_above_range_2312` | ALL PASS (9) | ALL PASS (9) | ALL PASS (9) |
| `test_own_deselect_line_2278` (row turned) | ALL PASS (38) | ALL PASS (9), 1 skip | ALL PASS (9), 1 skip |
| `test_sky130_geometry_cleanup` (rows turned) | | ALL PASS | ALL PASS |
| `test_cleanup_names_count_above_ceiling_2204` | | ALL PASS (7) | ALL PASS (7) |
| `test_rectangle_line_2251` | ALL PASS (49) | ALL PASS (9), 1 skip | |
| `test_ctrl_press_line_2249` | ALL PASS (28) | ALL PASS (5), 1 skip | |
| `test_put_down_selects_2303` | ALL PASS (431) | | |
| `test_menu_tick_value_in_log_2327` | ALL PASS (43) | | |
| `test_log_ends_as_session_2241` | ALL PASS (73) | | |
| `test_click_line_pick_distance_2250` | ALL PASS (22) | | |
| `test_text_after_stretch_key_twice_2262` | ALL PASS (20) | | |
| `test_stretch_wait_given_up_2285` | ALL PASS (162) | | |
| `test_log_pickup_and_clicks_2225` | ALL PASS (48) | | |

The skips of the three log suites on the other two arms are their own named ones (the rows
that read the session log run with `--logdir`).

Fences, `--nogui`: `test_issue_stamp` ALL PASS (102), `test_home_isolation` ALL PASS (123),
`test_startup_quiz` ALL PASS (814), `test_ase_saved_results_1705` ALL PASS (85),
`test_registered_banner_1626` ALL PASS (10), `test_selflog_grep_guard` ALL PASS (392),
`test_ase_simchoice_1395` ALL PASS (31), `test_fluid_capture_1817` ALL PASS (1 skip),
`test_sky130_geometry_guards` ALL PASS (1 skip), `test_limits_line_in_form_2167` ALL PASS
(7, 2 skips), `test_no_untitled_litter` ALL PASS (30, 2 skips); `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `test_issue_stamp` and
`test_startup_quiz` were run once more at 03:37 on the papers as they stand: the same.
The skips of the fences were not read one by one: they are those suites' own, on the arm
without a display.

No `TIMEOUT`, no red run on the copy as it stands. One line per run:
`/home/analog/gbs15/R15/N/logs/STATUS`.

### Files changed (`git status --short` of the copy)

    M doc/claude/issues/2204-*.md  2251-*.md  2278-*.md      (one "built since" sentence each)
    M doc/claude/specs/sky130_geometry_guards.md              (one bullet)
    M sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_cleanup.py
    M src/callback.c
    M src/startup_quiz_bank.tcl                               (three questions)
    M tests/headless/test_own_deselect_line_2278.tcl          (row B2278-U1 turned)
    M tests/headless/test_sky130_geometry_cleanup.tcl         (fixture M11; rows GC0, GC5, GC8 turned)
    M tests/run_regression.tcl                                (three suites, both lists)
    M utils/select_same_cell.tcl
    ?? doc/claude/issues/2310-*.md  2311-*.md  2312-*.md
    ?? doc/claude/left_1915_batch/receipts/R15-N-fix.md
    ?? tests/headless/test_text_edge_line_2310.tcl
    ?? tests/headless/test_same_cell_key_selects_2311.tcl
    ?? tests/headless/test_cleanup_names_finger_count_above_range_2312.tcl

Eleven files changed, seven new, nothing else (`git status --short`, read at the end).
The C change alone, against the copy's base: `/home/analog/gbs15/R15/N/work/callback.patch`.

## Gaps I know of

- **2310, read and not driven**: the fallback of issue 2251 with a text near the edge (a way
  that is no one shape: the text's line behind the lines that name single objects, counted
  in the count line); a rectangle given up by Escape; the classic selection look; a text
  with a font of its own, turned, mirrored or of several lines; a sheet one level down; a
  second tab or window; the user's own form (their settings, their start line).
- **2310, the cost at the release**: one `text_bbox()` for every text of the sheet, once per
  rectangle that writes a line. Each trial of the rectangle's line already does the same
  inside `select_inside()`, so the release gains at most one pass more over the texts. Not
  timed on a large sheet.
- **2310, one display**: every run was on a private Xvfb (1920x1080, openbox). The rows
  measure their fixture on the display they meet and print a `skip:` by name where it gives
  no edge to meet; on another display (the dev display, another font) they were not run.
- **2311**: the rows call the key's proc, not the key (the real key was pressed once, in the user-form run); the road with nothing
  selected and a cell picked in the Library Manager runs the same loop and was read, not
  driven; a second tab or window was not driven.
- **2312**: one transistor family with a whole width, the cell whose width is one finger's
  and the 16 V device are driven; a pfet and the other cells with the same kind of rule run
  the same code and were not driven. xschem's own form (the guard on the sheet) is not
  touched and still offers the correction (confirm card C1).
- **Not read**: `doc/claude/left_1915_batch/CREW_BRIEF.md`, which the common brief names, is
  in neither the copy nor the user's tree. `doc/claude/TEST_LESSONS.md` was searched for the
  traps of these suites, not read whole.
- **No full regression** (the driver's).

## Findings

### F1 The Find form's selection writes no line for the devices it takes (older, beside; CURED in the repair pass)

`find_helper::apply_selection` (`utils/find_helper.tcl`, its three modes) calls
`xschem unselect_all` and then `xschem select instance $i` for each match, as the same-cell
key did: the file of the session log gains the deselect and nothing for the devices (row
B2278-U3 of `test_own_deselect_line_2278` already pins that the file gains only
`xschem unselect_all`). The log given again then ends with nothing selected where the
session had the matches selected, and the next key acts on other objects: the cause of
issue 2311, at another door. Read, not driven. ~~`toggle_pins_netlabels` reads the same way.~~
CORRECTED in the repair pass: `toggle_pins_netlabels` is NOT of this family. Driven by the
second reader, it writes its own line `toggle_pins_netlabels` and its log given again ends
as the session. The Find form, the report of Check and Save and ASE-L's Find of a variable
are cured under `Repair pass (17 December)` below.
The card names the key alone, so I built the key alone. The cure is the one line of issue
2311 in each loop.

## What the driver must decide

Each is a choice I built that the card does not spell out (a confirm card: asked; chosen; the
other option; how to undo).

**C1 (issue 2312): which finger counts are left.** Asked: the card names `nf=5e3` and says "a
finger count above the range ... as for `ns`". Chosen: every count that is more fingers than
fit, however it is written, a PLAIN one too, as issue 2204 built "above the ceiling" for
`ns`. So the correction of before for a plain count (`W=1000 nf=250` to `W=1010 nf=202`, shown
in the preview and written by `--apply-all`; the fixture's M11 and six instances of row GC8 of
`test_sky130_geometry_cleanup`) is no longer made. The other option: leave only a count that
is not written as a plain whole number (`5e3`, `1e30`, `5000.4`) and go on bringing a plain
count down (two answers for one count, which issue 2204 took away for `ns`). Undo: in
`examine()`, in the pass that fills `left`, add `or WHOLE.match(text)` to the test that passes
a count over, and put the turned rows back (`git checkout` of
`tests/headless/test_sky130_geometry_cleanup.tcl`; rows F1 (MB), W1 (MD, ME, MF), W2 of the
new suite then hold the older answer). A consequence either way: xschem's own form still
offers the correction for such a count (the count brought down, the width set with it: row
GC8 of that suite held the two equal for these instances until now), so the form and the
utility now differ for a finger count above the range as they differ for a series count
since issue 2204; the six such instances left row GC8's list, with a comment that says why.

**C2 (issue 2312): nothing of that device is written, another finding of it included.** Asked:
the card says "changes nothing of that device"; its model, issue 2204, still writes another
correction of the same device (rows K1, K2 there). Chosen: the card's words: where a device's
finger count is left, its other corrections (a length below the least) are said as not
corrected and not written (row N2312-S1). The other option: as issue 2204, a size that does
not depend on the count is still corrected. Undo: delete the block `if left and f.edits:` at
the end of `examine()` and turn row N2312-S1.

**C3 (issue 2310): the text left out by a hair, the text touched by a hair, the text taken off
by an Alt rectangle are built with the card's case.** Asked: the card says "where a text was
taken with its edge on the rectangle's edge, the log names that text by itself". Chosen: one
rule for the four: a text whose box the line's area takes OR LEAVES by less than the band is
named with the mark the session ended with (`xschem select text <n>` or `... clear`), for a
rectangle that holds, one that touches and one that unselects. Each of the three siblings
was measured red on the code before (rows T3, T4, T5), with the same cause. The other
option: only a text the rectangle took (rows T1, T2); the siblings then stay a Limit. Undo:
in `rect_line_edge_texts()` name a text only where `fin[t0 + i]` is set and `touch` is 0 and
the line is no unselecting one, and turn rows T3 to T5 into pinned limits.

**C4 (issue 2310): the text's line goes to the log's file alone.** Asked: nothing. Chosen:
`log_action_noecho()`; the Command window shows the rectangle's line as before and nothing
about the text. The other option: show the text's line, or one count line as issue 2251
shows where no one line gives the end. Undo: `log_action` in place of `log_action_noecho` in
`rect_line_edge_texts()`, and rows T1, T3, T5 (their `shown` figures).

**C5 (issue 2310): the band is one eighth of the text's own width and height.** Asked: "its
edge on the rectangle's edge". Chosen: `RECT_EDGE_PART 8.0`. Measured, the edge moved by four
hundredths of the text's width over a factor of two in zoom (the figures above), so the band
is three times that (true of that one text only: see the correction under "Measured on the
suite's display"; since the repair pass the eighth is the reach OUTSIDE the rectangle alone,
and every text the area holds or touches is named). Its price: a rectangle whose edge lies within an eighth of a text's
width of that text's box gets the text's line whether or not any zoom would move the edge
across (my own first fixture met it: a rectangle that began 13 sheet units left of a text 107
wide wrote the text's line); the line says what the session ended with and changes no
replay. The other option: a narrower band (fewer lines, a smaller margin over the measured
four hundredths) or a wider one. Undo: the one constant, and row B2's two distances.

**C6 (issue 2311): by number, and in the file alone.** Asked: "one line per device". Chosen:
`xschem select instance <n>` (as a rectangle's lines name single objects), through
`xschem log_action -noecho` (the Command window is told the count once, as before). The other
options: by the device's name where the name finds it again (as `slickprop::restore_selection`
writes its lines); shown in the Command window. Undo: the one line of `select_same_cell`.

**F1: the Find form's selection gets the same one line, or stays.**
Not built in the first pass: the card names the key alone. Built in the repair pass (below).
`toggle_pins_netlabels`, which this card named too, is not of the family (the correction
under F1).

## Join

- **Registration.** The three suites are in BOTH lists of `tests/run_regression.tcl`, before
  `headless/test_no_untitled_litter`. `/home/analog/gbs15/R15/check_lists.tcl` on the copy
  as it stands: two terminators, no entry twice in either list, no stray entry, the quiz
  bank complete with no id twice.
- **`doc/claude/issues/NUMBERING.md` is untouched**: 2310, 2311 and 2312 are the driver's to
  record.
- **Stamps.** The three new issue files name `87d1c663c` (an ancestor of the user's
  `fluid-editing`; the copy's own `b0238dca5` is not). Issue 2204's stamp still says
  `open=3` though its third open point now carries a "built since" sentence: restamp or
  leave, the driver's.
- **Quiz.** Three questions at the end of `src/startup_quiz_bank.tcl`: two under the topic
  `Selections given again`, one under `sky130 cleanup utility`. Another item that adds to
  either topic meets the cap of six per topic at the join.
- **`src/callback.c`** is touched in one place of its own (a new static function before
  `rect_line_solve()`, two calls in it, one sentence of the comment over the rectangle's
  writer). The change alone: `/home/analog/gbs15/R15/N/work/callback.patch`.
- **Rows turned in suites of other issues**: B2278-U1 (`test_own_deselect_line_2278`: the
  key now writes its selects behind the deselect); the fixture's M11 and rows GC0, GC5, GC8
  of `test_sky130_geometry_cleanup` (the correction of a plain finger count above the range
  is gone: confirm card C1).
- **Limits.** Every Limit a source comment states is in the issue file's Limits (2310: the
  band, a view or a font that moves the edge further; 2311 and 2312 have no source comment
  with a Limit).
- **CLAUDE.md, WIRING.md, TEST_LESSONS.md** are untouched.

## About my own runs

- **Time** (every clock time from `date`): started 21:24 on 16 December. My own work came to about 145 minutes. The guard held
  my starts for about 5 hours 35 minutes in all: 21:48 to 23:42 (the HOLD of another tree's
  whole regression, then the copy's first build), 21 minutes on the load between 23:46 and
  00:06, and 00:06 to 03:25 (the load above 14, then a second HOLD from 01:20). Everything
  queued ran in the end; nothing is left held.
- **Every start** went through one background runner behind the guard
  (`/home/analog/gbs15/R15/N/runner.sh`, then `runner2.sh` and `runner3.sh`; one line per run
  in `/home/analog/gbs15/R15/N/logs/STATUS`, whole outputs beside it), with
  `TMPDIR=/home/analog/t15/n`, `env -u DISPLAY AUDIT_DISPLAY=private` through
  `tests/headless/run_suites.sh` (once through `gated_xschem.sh`, for the 2310 suite's
  whole output). No xschem on the user's screen, no `kill`, no commit, no sub-agent, no
  full regression. The cleanup utility ran only on sheets of my own folder with
  `SKY130_GEOMETRY_CLEANUP_DIR` under it.
- **A slip of mine, mended before it did harm**: I added two phases to `runner.sh` while a
  shell was running it (it was waiting in its first loop). A shell reads its script as it
  goes, so the grown file could have been run in pieces. I wrote the script's first bytes
  back to the same file at once, kept the grown copy as `runner2.sh`, and checked that the
  running shell was still in its wait. After that no script a shell was running was touched.
- **Three wrong first answers of my own fixtures, each seen in a run and corrected**:
  (1) the first red run of the 2312 suite on the utility as it was failed all nine rows with
  exit 2: my copy of the unchanged utility had no limits table beside it. That run is
  thrown away; the table was put beside the copy and the run repeated. (2) Row N2312-K1
  expected `W=2 nf=08` to be left; the utility, before and now, rightly raises that width
  to 3.36 (eight fingers). The fixture now has `W=4`. (3) Row N2310-B1's wide rectangle
  began 13 sheet units left of the text (107 wide on that display): inside the band, so the
  text was rightly named and the row was red on the new code. The suite's wire, text and
  rectangles now stand far right of the fixture's own objects, and a display that gives a
  text too wide or an edge that moves too far for that layout prints a `skip:` by name.
- **Shared files**: `*~.sch` and `*~.sym` files in the copy: 0 at the start and 0 at the end. The
  newest `/tmp/Xschem.log*` before my first start: `/tmp/Xschem.log.7` of 16 December
  22:30:27 (another session's); after my last start the newest is the same file with the same time. I listed and removed no
  `/tmp/xschem_emergencysave_*` folder. `/home/analog/t15/n` is empty.

## Repair pass (17 December)

The brief `/home/analog/gbs15/R15/prompts/Nr1.md`, the second reader's report
`/home/analog/gbs15/driver/verify15_N.md` and the eleven rulings of the batch's driver
`/home/analog/gbs15/R15/rulings15_N.md`. Begun 04:29:24 on 17 December in the same copy
(`/home/analog/g15n`, nothing committed). Probes, logs, the staged files and the copies of
the code as it stood before this pass: `/home/analog/gbs15/R15/N/r1/` (`asitstands/`,
`work/`, `logs/STATUS` one line per run). The sections above are the first pass; where this
pass corrects one of their sentences the correction is marked there.

### What is built, ruling by ruling

**Ruling 1 (the file names every text the rectangle decided).** `rect_line_edge_texts()`
(`src/callback.c`): its test is now ONE condition, the rectangle's area made larger on every
side by one eighth of the text's own width and height touches the text's box
(`RECT_TOUCH`), so every text the area holds, every text it touches without taking and
every text within that eighth outside it gets its line, with the mark the session ended
with. The function lost its `touch` parameter and takes the area; the two calls in
`rect_line_solve()` pass `area[best_a]`. No new command, no second pass over the texts, the
file alone (`log_action_noecho()`). The comment over it and one sentence of the comment over
the rectangle's writer say the rule and what is not covered.

**Ruling 2 (card C3 stands; a row each).** Rows `N2310-S1` (a rectangle with Shift held),
`N2310-S2` (the rectangle one level down, on the block's sheet), `N2310-S3` (the rectangle
in a second tab). Green before and after the change: the first pass's code wrote the line
there too.

**Ruling 3 (the family cured).** One line in each selecting loop:
`find_helper::apply_selection` (`utils/find_helper.tcl`; three loops: `xschem log_action
-noecho "xschem select instance $i"`, and `... clear` in the mode that takes off);
`chksave::show` (`src/xschem.tcl`; two loops, `xschem log_action -noecho [list xschem
select instance <what was selected>]`, written when the select succeeded; by NUMBER since
the last pass, below).
`ase::ui::var_find_goto` (`src/ase_window.tcl`) was DRIVEN first (row `N2311-V1` on the code
as it stood, 04:46): it answered `ok {the top level}` with V1 selected, the file gained the
deselect alone, the log given again ended with nothing selected and the Delete key took V1
in the session only. It ends otherwise, so the same one line went into that proc, behind
its own check that the instance is selected, and nothing else of that file was touched.
`wviewer::hier_stay` is not touched. The doors are named in issue 2311's "What it does
now"; no new issue number.

**Ruling 4 (the count that fits the width as written).** `examine()` of
`sky130_geometry_cleanup.py`: the sentence is now `nf=5000 is more fingers than fit: 2 fit
W=1 (at least 0.42 each), more fingers need a wider device: a count above the range is left
as it is, set it by hand`. Its forms are listed in issue 2312 (a width in range; the widest
device; a cell whose width is one finger's; a width that is a parameter or not written; a
width itself out of its range, where no count is named). Row `N2312-C1`: six devices, the
designer sets the count each sentence names, the next preview proposes nothing and
`--apply-all` writes nothing. Row `N2312-C2`: a width out of its range gets no count.

**Ruling 5 (card C1 stands).** Nothing changed.

**Ruling 6 (one rule for a count above its range).** `examine()`: a series count above the
ceiling now leaves the device as the finger count does (the count's token joins the set
`left`), and the last block says every other finding of such a device as `...: not corrected
on a device whose count (ns) is left as it is, correct it by hand` (`(nf)` for a finger
count) and writes nothing of it. The report still lists every finding. Row K2 of
`test_cleanup_names_count_above_ceiling_2204` turned (below); issue 2204's "What it does
now" and `doc/claude/specs/sky130_geometry_guards.md` say the one rule.

**Ruling 7 (card C6 stands).** Nothing changed.

**Ruling 8 (papers).** The band's figures as the second reader measured them: issue 2310's
first Limit, issue 2251's added sentence, and a correction under "Measured on the suite's
display" above. `toggle_pins_netlabels` is not of the family: corrected under F1 and in its
card above, and said in issue 2311's Limits. Issue 2204's stamp: `open=2`, restamped today.
The second tip question's proof rests on `utils/select_same_cell.tcl` and
`utils/find_helper.tcl`, no line of `src/cadence_style_rc`.

**Ruling 9 (rows).** A `note:` line whenever `S2311_HELPER` or `S2312_TOOL` swaps the file
under test (both suites). Row `N2310-L1` pins the Limit that stays.

**Ruling 10 (look cards).** Below, under "Look cards".

**Ruling 11.** Not built, as ruled: `wviewer::hier_stay`; the form on the sheet, which
still offers the correction of a count above its range.

Touched in this pass and nowhere else: `src/callback.c`, `utils/find_helper.tcl`,
`src/xschem.tcl` (`chksave::show` alone), `src/ase_window.tcl` (`ase::ui::var_find_goto`
alone, three lines), the cleanup utility, `src/startup_quiz_bank.tcl` (my three questions),
the suites and papers named here. Not `src/wave_viewer.tcl`, not `src/cadence_style_rc`.

### What ruling 1's proof showed

- **The second reader's case as written** (`r1/g2310/g.sh after far_in cmp`, a copy of the
  reader's probe with its paths pointed at my folder): the comparator bench, the session in
  a window of 1307x1040 on a 1920x1080 screen (zoom 3.344), the replay in a fresh xschem on a
  1366x768 screen (window 1110x713, zoom 3.938), then Delete, `u` and the redo. On the code
  as it stood (04:34): "the replay does NOT end as the session" (two lines in the file,
  nothing names `VCC`; evidence `r1/g2310/red/`). After the change (04:53): "the replay ENDS
  AS THE SESSION": eleven lines in the file (`r1/g2310/logs/after_far_in_cmp.lines`), 19
  objects selected on both sides, 33 texts after the Delete key on both sides, `u` and the
  redo the same.
- **Rows at two views** (`N2310-K1` to `K5`: sizes 0.2, 0.4 and 1, a centred text, a turned
  one). Each kind is measured on the running display at ten zooms; the two that move an
  edge of its box most are the session's view and the replay's (on this display the edge
  moves by 0.31 to 0.54 of the box, the suite's `note:` lines), the rectangle's edge lies
  between the two places of the text's edge, further inside than an eighth, and the log is
  given again at the other zoom in a fresh xschem whose window is set to 780x580 and in one
  without a display: the text taken stays taken, the text left out stays out, the Delete
  key and `u` the same.
- **Can a text wholly outside a holding rectangle be taken when the line is given again?**
  Not found, and I did not have to stop. A rectangle takes a text only when it holds the
  whole box, and the box holds the text's anchor, which no view moves. Measured
  (`r1/anchor/anchor.tcl`, 05:06): 14 kinds of text (three sizes, two sizes in one, centred
  either way and both, turned three ways, mirrored, turned and mirrored, three lines,
  Monospace) at 17 zooms from 0.25 to 100, on a display and without one: in all 238 boxes of
  each arm the anchor lies inside the box (worst distance outside: 0.0000 of the box). Rows
  K1 to K5 assert it for their kind at their two views in every run.
- **The Limit that stays**, pinned by row `N2310-L1`: a rectangle that takes what it
  touches, a text further from it than an eighth of its box at the session's view, a replay
  at a view where the box is larger: the replay takes the text. The second reader's figures
  are in issue 2310's first Limit.
- **The price**, in issue 2310 ("What it costs"). The reader's count in the user's form:
  about three lines for a rectangle that takes texts, none round devices alone. Measured by
  me with the reader's probe copied (`r1/t2310/`, 04:57, the release of a rectangle, three
  times each, the Before binary `/home/analog/g15f/src/xschem` against the copy's): a
  whole sheet of 5000 texts: 5000 lines, the log grows by 118979 bytes (Before: 89), 133.3
  to 134.2 ms (Before: 127.7 to 133.5); half of it: 2525 lines, 77.3 to 81.0 ms (Before:
  71.3 to 76.5); 20000 texts: 20000 lines, 488978 bytes, 437.4 to 474.7 ms (Before: 420.9 to
  503.0). One machine under changing load; the two builds ran one after the other.
  CORRECTED in the last pass: "about three lines for a rectangle that takes texts" was the
  second reader's count of texts TAKEN, before the wider rule. As the closing read measured
  the rule as built: about three lines a rectangle over ALL rectangles, 8 to 14 for one that
  reaches texts (issue 2310, "What it costs").

### Rows seen red first (on the code as it stood, binary `f8e4d1841baf`, 04:46 to 04:48)

| suite | rows | what the red run showed |
|---|---|---|
| `test_text_edge_line_2310` | K1 K2 K3 K4 K5 | whole output `r1/logs/RED3_2310_full.out`: `RESULT: 5 FAILED (15 passed)`: one line in the file and no text line; the session's text taken, the replay without it; the session's text left out, the replay with it |
| `test_same_cell_key_selects_2311` | F1 F2 F3 R1 V1 | `r1/logs/RED_2311_full.out`: `RESULT: 5 FAILED (8 passed)`: no `xschem select instance` line; the replays end with nothing selected (F1, R1, V1), with R1 alone (F2), with V1 still selected and deleted by the Delete key in the replay only (F3). Red once more on the new binary before the Tcl lines were in (04:53) |
| `test_cleanup_names_finger_count_above_range_2312` | C1 C2 (and F1 F2 W1 W2 S1, whose sentence was respelled) | `r1/logs/RED_2312_nogui.out`: `7 FAILED (4 passed)`: C1 `{MA 2404 MB 202 ...}`, the counts set brought 3 proposals and `--apply-all` wrote them |
| `test_cleanup_names_count_above_ceiling_2204` | K2 | `r1/logs/RED_2204_nogui.out`: `1 FAILED (6 passed)`: the width of the device with `ns=5000` was proposed and written |

Green before and after by design: S1 S2 S3 (ruling 2: the first pass already wrote the line
there) and L1 (it pins what stays). A first red run of the K rows was red for a wrong reason
(the press at high zoom picked the free wire near the corner: the pick distance grows with
the zoom); the rows were laid out again (the text far from the fixture, the margin scaled
with the zoom) and run red again before the change.

### Rows turned, and why each still proves something

- `N2310-B1` (2310 suite): its second rectangle, far round the text and the wire, now
  expects two lines, the rectangle's and `xschem select text 0` (a text well inside is
  named); its first rectangle (no text in it or near it) still proves that a rectangle that
  reaches no text writes its one line.
- `N2310-B2`: where the band ends was a text INSIDE the rectangle half its width from the
  edge (no line); that text is now named. The row now proves the band's end OUTSIDE: a
  rectangle whose edge lies a sixteenth of the text's width short of the text is named
  `clear`, one half of the width short of it writes its one line alone.
- `B2278-U3` and `B2278-C2` (`test_own_deselect_line_2278`): the Find form and Check and
  Save's `show` now gain `xschem unselect_all` AND the line that selects V1; both rows
  expect the two lines whole. They still prove what issue 2278 built: the deselect's line
  is in the file and not shown.
- `GC5` (`test_sky130_geometry_cleanup`): the sentence for the fixture's M11 is the
  respelled one (`200 fit W=1000 (at least 5 each), more fingers need a wider device`); the
  row still proves that `--apply-all` writes the five corrections and names the rest.
- `K2` (`test_cleanup_names_count_above_ceiling_2204`): was "the width of a device with
  `ns=5000` is still corrected"; now a device with the width alone beside it is corrected
  and the device with the count has nothing written and its width said as not corrected.
  `K1` of that suite holds no count above the ceiling and needed no turn (counts within the
  range are corrected as before).
- `N2312-F1 F2 W1 W2 S1`: the respelled sentences, each read from the utility's own output
  (`r1/words/w.out`, `w2.out`, `w3.out`).
- The tip questions: the first's `why` says the wider rule; the second's proof is the two
  helpers' own lines; the third's question, `why` and proof follow the respelled sentence.
  `/usr/bin/grep -rn` over `tests/` for the old literals: what is left is the FORM's own
  sentence (`test_limits_line_in_form_2167`, `test_sky130_geometry_guards`: "allows 2404",
  "allows 202"), which this pass does not change (ruling 11).

### What the driver must decide (this pass)

Each is a choice of mine inside a ruling (asked; chosen; the other option; how to undo).

**R1 (ruling 3): `chksave::show` writes the instance as the finding names it.** Asked: the
one line in its loops. Chosen: for a finding that names instances, the finding's own word
(a number or a name); for a finding that names a symbol, the instance's NAME, which is what
the report's list holds (`xschem select instance R1`). The other option: the number in both
loops, as the key and the Find form write. Price as built: two devices of one name select
the first when the line is given again (issue 2311, Limits). Undo: the two lines of
`chksave::show`, row R1's second half.
TURNED in the last pass, on the driver's ruling after the closing read: the report selects
and writes by NUMBER (`Last pass (17 December)` below). The price named here was worse than
I wrote: with a floater text on the sheet the name finds another device in a fresh xschem.

**R2 (ruling 4): no count is named where the width is itself out of its range.** Asked: the
count that fits the width as written, never one the next run answers by a rewrite of the
width. Chosen: for `W=0.3` or `W=2000` the sentence says `W=0.3 is itself out of its range
(0.42 to 1010)` in the count's place; for a width that is a parameter or not written it
names the most the widest device holds (`2404 fit the widest device (at least 0.42 each, at
most 1010 in all)`), which the next run cannot answer by a rewrite (row C1, device MD). The
other option: no count there either. Undo: the branch that builds `fits` in `examine()`,
rows C1 and C2, the clause variables of the 2312 suite.

**R3 (ruling 6): one sentence for both counts, with the count's name in brackets.** Asked:
other findings said as not corrected, "correct it by hand". Chosen: `not corrected on a
device whose count (ns) is left as it is, correct it by hand`, and `(nf)` for fingers; it
replaces the first pass's "whose finger count is left as it is". The other option: two
sentences ("finger count", "series count"). Undo: the last block of `examine()`, rows S1
(2312) and K2 (2204), the third tip question's proof.

**R4 (ruling 1): what "within an eighth outside" is at a corner.** Chosen: the area grown by
the eighth on all four sides touches the box, so a text diagonal to a corner within both
eighths is named too. The other option: the first pass's two-box test (the box made smaller
and larger). Undo: the one condition in `rect_line_edge_texts()`.

**R5 (ruling 1, the rows): the kind rows measure their own two zooms and skip by name.**
Chosen: ten zooms from the whole-sheet view to 46; a kind whose edge moves by less than 0.16
of its box between every two of them prints a `skip:` that names it (on the suite's display
all five kinds run; a text of size 1 moves its lower edge between zooms 23 and 46, and its
right edge not beyond the band at any zoom tried, which issue 2310's "Not driven" says). The
other option: fixed zooms, which would fail on a display with another font. Undo: the list
`KZ` and the figure 0.16 in group K of the 2310 suite (a fixed pair of zooms in their
place).

**R6 (ruling 9): the pinned row asserts the miss.** Row `N2310-L1` expects the replay to
take a text the session did not have. If the Limit is cured later the row goes red and has
to be turned: that is what pins it. The other option: no row for the Limit. Undo: group L of
the 2310 suite.

**R7 (ruling 8): issue 2204 is restamped today** (`tree=87d1c663c stamped=2026-12-17
open=2`), because its "What it does now" changed. The other option: only `open=`. Undo: the
stamp line of issue 2204 (`tree=da2c31c76 stamped=2026-12-12`, with `open=2`).

**R8 (ruling 3): two rows of issue 2278's suite were turned** (`B2278-U3`, `B2278-C2`, above),
and the second tip question's `why` gained one sentence about the Find form. Asked: the one line in the loops; it changes what those two rows read, and
the second tip question had to rest on the helpers. Chosen: the rows turned to the two lines
whole; the question's `why` names the Find form. The other option: leave the rows on their
first line alone (`lindex 0 0`) and the `why` as it was. Undo: the two expected values of
those rows; the sentence "The Find form writes what it selects the same way." in the
question.

### Look cards

Each step was typed once off screen as the user types it: the start line
`./sky130A/run.sh <sheet> --norecent` from the root of a scratch copy of the workarea, with
`HOME` a fresh copy of the rehearsal copy of the user's settings
(`/home/analog/gbs15/R9/C/reh/home0`, copied under `r1/look/`, removed after; never the real
`~/.xschem`), on a private display with a window manager, the events through Tk's own
bindings (the second reader's rig, copied: `r1/look/`, runs `k2_band_in` and `k1_samecell`
of 05:04 to 05:05, pictures `r1/look/logs/*.png`, looked at).

**Look 1 (issue 2310): a rectangle round texts, and its log given again.**
1. Start `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_comparator/schematic/test_comparator.sch --norecent`.
   The Library Manager comes up too and holds the keyboard: click once on the schematic
   window's sheet before any key.
2. Drag a rectangle from empty sheet, to the right and down, round the lines of the block
   "Comparator - design goals" from "1.8V VCC +/- 10%" to "Sensing time: ...", so that its
   bottom edge runs along the lower edge of the line "Sensing time: ...". Those five lines,
   their bullets and the small label LEFT of them (the label beside the EN device) turn orange (12 objects). The Command
   window shows ONE line, `xschem select_inside ... replace nostretch`. The file of the
   session log holds six more behind it: `xschem select text 2 clear` (the line above, which
   the rectangle cut) and `xschem select text 3`, `4`, `5`, `6`, `18`.
3. In a fresh xschem on the same sheet, in a window of another size (rehearsed: 1000x700,
   zoom 4.54 against the session's 3.47): Tools > `Replay action log...` with the session's
   file. The same five lines, bullets and label are orange.

**Look 2 (issue 2311): the same-cell key, and its log given again.**
1. Start the same way on `.../bandgap_opamp/schematic/bandgap_opamp.sch`; click once on the
   sheet.
2. Click M4 (with the crosshair on, a click takes what lies at the SNAPPED place: click on
   the device's body at a grid point, not beside it), then `Ctrl-Alt-h`. M1, M3 and M4 turn
   orange; the Command window says `selected 3 instance(s) of
   sky130_fd_pr/pfet_01v8/symbol`; the file holds `xschem unselect_all` and
   `xschem select instance 19`, `43`, `62`.
3. In a fresh xschem on the same sheet: Tools > `Replay action log...` with the session's
   file. M1, M3 and M4 are orange.

Not rehearsed in the user's form: the Find form, the report of Check and Save and ASE-L's
Find of a variable (rows F1 to F3, R1 and V1 call the procs their buttons run); the cleanup
utility (a command line; its words are in `r1/words/*.out`). In the rig's own pairing of
the two screens the user's window is 1307x1040 on both, so the zoom is the same and a replay
with the same settings cannot differ: the replay of look 1 was given a window of another
size on purpose.

### Runs on the copy as it stands

Binary `1cc7f0a0f19a` (the copy's build with this pass's `callback.c`; `make -C src` 04:53,
0 warnings, 0 errors), every run through `tests/headless/run_suites.sh` on a private Xvfb
with `env -u DISPLAY AUDIT_DISPLAY=private`, 17 December 05:12 to 05:17 unless a time is
given (`r1/logs/FINAL`, one line per run); "log" is `--logdir`, "none" is `--nogui`,
"display" is the plain display arm.

| suite | log | none | display |
|---|---|---|---|
| `test_text_edge_line_2310` | ALL PASS (20); at `AUDIT_SCREEN=1366x768x24`: ALL PASS (20) | ALL PASS (3), 1 skip | ALL PASS (3), 1 skip |
| `test_same_cell_key_selects_2311` | ALL PASS (13) | ALL PASS (3), 1 skip | ALL PASS (3), 1 skip |
| `test_cleanup_names_finger_count_above_range_2312` | ALL PASS (11) | ALL PASS (11) | ALL PASS (11) |
| `test_own_deselect_line_2278` (rows turned) | ALL PASS (38) | ALL PASS (9), 1 skip | ALL PASS (9), 1 skip |
| `test_sky130_geometry_cleanup` (row turned) | | ALL PASS | ALL PASS |
| `test_cleanup_names_count_above_ceiling_2204` (row turned) | | ALL PASS (7) | ALL PASS (7) |
| `test_rectangle_line_2251` | ALL PASS (49) | ALL PASS (9), 1 skip | |
| `test_ctrl_press_line_2249` | ALL PASS (28) | ALL PASS (5), 1 skip | |
| `test_put_down_selects_2303` (05:09) | ALL PASS (431) | | |
| `test_menu_tick_value_in_log_2327` | ALL PASS (43) | | |
| `test_log_ends_as_session_2241` (05:11) | ALL PASS (73) | | |
| `test_click_line_pick_distance_2250` (05:11) | ALL PASS (22) | | |
| `test_text_after_stretch_key_twice_2262` (05:11) | ALL PASS (20) | | |
| `test_stretch_wait_given_up_2285` (05:12) | ALL PASS (162) | | |
| `test_log_pickup_and_clicks_2225` (05:12) | ALL PASS (48) | | |
| `test_find_helper` (05:12) | | ALL PASS (126) | ALL PASS (126) |
| `test_check_and_save` (05:12) | | ALL PASS (15) | ALL PASS (21) |
| `test_ase_find_var_1909` (05:12) | ALL PASS (303) | ALL PASS (184), 11 skips | |
| `test_walks_stay_on_the_sheet_2039` (05:12) | ALL PASS (59) | ALL PASS (47), 4 skips | |
| `test_walks_leave_window_1916` (05:12) | ALL PASS (212) | ALL PASS (151), 23 skips | |

The skips of the 2310 and 2311 suites on the two arms without a session log are their own
named ones (rows M T B S K L, and rows L N F R V: "they run with --logdir"). The skips of
the three ASE-L suites, `test_rectangle_line_2251` and `test_ctrl_press_line_2249` on
`--nogui` were not read one by one: they are those suites' own on the arm without a
display or a log.

Fences, `--nogui`: `test_startup_quiz` ALL PASS (814), `test_issue_stamp` ALL PASS (102),
`test_home_isolation` ALL PASS (123), `test_ase_saved_results_1705` ALL PASS (85),
`test_registered_banner_1626` ALL PASS (10), `test_selflog_grep_guard` ALL PASS (392),
`test_ase_simchoice_1395` ALL PASS (31), `test_fluid_capture_1817` ALL PASS (1 skip),
`test_sky130_geometry_guards` ALL PASS (1 skip), `test_limits_line_in_form_2167` ALL PASS
(7, 2 skips), `test_no_untitled_litter` ALL PASS (30, 2 skips). `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `tclsh
/home/analog/gbs15/R15/check_lists.tcl /home/analog/g15n`: terminators 2, hcases 589,
dcases 576, dups 0, quiz complete=1 questions=617, stray entries 0.

The suites of 2310 and 2311 were run once more at 05:20 on every arm of the table (and the
2310 suite at 1366x768), after the redo key was added behind the Delete key and `u` in the
replays of their new rows (S1, S2, K1 to K5; F1 to F3, R1, V1): the same counts
(`r1/logs/FINAL3`, with `test_registered_banner_1626`, `test_selflog_grep_guard`,
`issue_stamp.tcl` and `check_lists.tcl` once more: the same). Row S3 (the second tab)
compares the selection alone, in this xschem and in a fresh one: no key after it.

No `TIMEOUT` and no red run on the copy as it stands. The red runs of this pass are the
ones under "Rows seen red first".

### What was not run

- The full regression (not mine to run).
- The second reader's own probes other than the three copied (`g2310`, `t2310`, the look
  rig): `p2311/v2311*.tcl`, `m2310`, `c2312`. Rows F1 to F3, R1, V1, C1 and C2 of my suites
  hold their cases.
- The Find form, the report of Check and Save and ASE-L's Find by hand or in the user's
  form (the procs their buttons run are driven).
- `ase::ui::var_find_goto` to a use on another sheet (driven on the top sheet alone).
- The fallback of issue 2251 (no one line gives the end) with texts in the area; the
  classic selection look; a mirrored text; a second window.
- The display arm of `test_rectangle_line_2251`, `test_ctrl_press_line_2249` and the other
  log readers (their rows run with `--logdir`, which was run).
- The cleanup utility on a design's sheets: only on fixtures of the suites and on three
  sheets of my own folder (`r1/words/`), with `SKY130_GEOMETRY_CLEANUP_DIR` under it.

### Join (this pass)

- `src/ase_window.tcl` is a neighbour's file: my change is three lines (a comment and one
  `catch {xschem log_action -noecho ...}`) inside `ase::ui::var_find_goto`, before its
  `zoom_full` line. `src/xschem.tcl`: `chksave::show` alone. `utils/find_helper.tcl`:
  `find_helper::apply_selection` alone.
- The second tip question no longer reads `src/cadence_style_rc`.
- Two rows of `test_own_deselect_line_2278` (`B2278-U3`, `B2278-C2`) and row K2 of
  `test_cleanup_names_count_above_ceiling_2204` are turned: an item that changes those
  suites meets them.
- `git status --short` of the copy: 15 modified, 7 new. New against the first pass's list:
  `src/ase_window.tcl`, `src/xschem.tcl`, `utils/find_helper.tcl`,
  `tests/headless/test_cleanup_names_count_above_ceiling_2204.tcl`.

### About my own runs (this pass)

- One process tree at a time, each behind the guard, niced; no `kill`; nothing on the
  user's screen; the cleanup utility only with `SKY130_GEOMETRY_CLEANUP_DIR` under my
  folder. The guard made me wait twice: about three minutes at 05:00 (one run of the
  utility) and 120 s at 05:09 (the neighbour suites).
- A mistake of mine, seen and put right in the same minutes: the first command that was to
  write the three Tcl lines checked for a live runner with a pattern that matched other
  sessions' runs, skipped the edit and said nothing; the 2311 rows stayed red on the new
  binary (04:53), the edit was made at 04:54 and the rows went green (04:56).
- The look rig's own verdict line says "does NOT end" for two runs in which it found no
  candidate rectangle (`k1_band_in`, `k2_far_in`: the session did nothing, and the rig
  compares the words "no candidate" with a state). They are not replays that differ; the
  runs with a rectangle (`k2_band_in`, `k1_samecell`) end as the session.
- The sheets my probes wrote are files of my own folder (`r1/t2310/big_*.sch`,
  `r1/anchor/kinds.sch`, `r1/words/*.sch`); no schematic of the tree was saved.
- Two things the rows taught, for `doc/claude/TEST_LESSONS.md` if the driver wants them
  there (I did not edit that file: other items write it): the pick distance of a press
  grows with the zoom (about 17 pixels' worth of sheet units), so at a high zoom a press
  "on empty sheet" near an object picks it and the drag stretches it; and in a Tcl regular
  expression a non-greedy `*?` early in the pattern makes a later `[0-9]+` match one digit.
- End checks (05:22): `git status --short` 22 lines (15 modified, 7 new), nothing committed;
  `src/callback.c` is the staged file byte for byte; no `*~.sch` or `*~.sym` in the copy;
  the newest `/tmp/Xschem.log*` is still `/tmp/Xschem.log.7` of 16 December 22:30:27;
  `/home/analog/t15/n` is empty; no process of mine is left.

## Last pass (17 December)

The brief `/home/analog/gbs15/R15/prompts/Nl1.md`, the closing read
`/home/analog/gbs15/driver/verify15_Nc.md` and rulings 12 to 17 of the batch's driver (the
end of `/home/analog/gbs15/R15/rulings15_N.md`). Begun 05:56:37 on 17 December in the same
copy, nothing committed. Logs, the code as it stood and the scratch copy of the utility:
`/home/analog/gbs15/R15/N/l1/` (`logs/STATUS`, `logs/FINAL`, `asitstands/`, `mut/`, `words/`).

### What is built

**Ruling 12 (the report selects and writes by number).** `chksave::numbers` (NEW,
`src/xschem.tcl`): the numbers, on the sheet, of the instances a finding is about, each
once, in the sheet's order: every instance one of the finding's `inst` words stands for (a
word of digits is that number, as `xschem select instance` reads it; a name stands for
EVERY instance that carries it) and every instance of its `sym`. `chksave::show`: one loop
over those numbers, `xschem select instance <n>` and, where the select succeeded, `xschem
log_action -noecho "xschem select instance <n>"`. The select by name and the line with the
name are gone. A finding about a name that two devices carry selects both. Nothing else of
`src/xschem.tcl` was touched. What the Command window is told by the report's click is what
it was told before (card L3).

**Ruling 13 (the lines of a rectangle: as built).** No code. Issue 2310's "What it costs"
and the price bullet of the repair pass above say what the closing read measured: about
three lines a rectangle over all rectangles, 8 to 14 for one that reaches texts; about
0.1 ms a line when the log is given again.

**Ruling 14 (two rows for the cleanup's suite).** `test_cleanup_names_count_above_ceiling_2204`:
row `K4` (`ns=1e9` beside a length below the least: the count named and left, the length
said as not corrected, nothing of that device written; the device with the length alone
still corrected); the knob `S2204_TOOL` prints its `note:` (proc `tool_choice` of the
suite, which answers the file under test and the line to print), and row `P1` pins it on
every arm.

**Ruling 15 (papers).** Look card 1, step 2: the label is LEFT of the lines. Issue 2311:
"What it does now" says what the report writes now and why the name was wrong; its Limits
say what readers drove (the Library Manager road and the real key; the Find form and the
report by key and pointer; ASE-L's Find one level down) in place of "read, not driven".
Cards R5 to R8 of the repair pass have their "how to undo"; card R1 there is marked turned.
Issue 2204 names row K4.

**Rulings 16 and 17.** Nothing built, as ruled.

### Rows seen red first

- `N2311-R1` as it now reads, `N2311-R2`, `N2311-R3`, on the copy as it stood (05:59,
  `l1/logs/RED_2311_full.out`): `RESULT: 3 FAILED (12 passed)`. R2 (two resistors named R1
  and a text that floats on V1; V1 clicked, the sheet drawn, the check's own finding
  "Instance name R1 is used 2 times" shown): the session selected ONE R1, the file held
  `xschem select instance R1`, the replays did not end as the session (`same` 0), and after
  the Delete key the session's sheet had no device at 200,0 and one at 350,0. R3 (a finding
  that names the symbol `devices/res`): the file held `xschem select instance R1` twice, one
  device selected, the replays otherwise. R1: its second half still by name. Green after
  the change (06:00): `RESULT: ALL PASS (15 checks)`.
- `K4`, with the second place where `examine()` adds a series count to the set of counts
  left taken out in a scratch copy of the utility (`l1/mut/cleanup_no_second_arm.py`, its
  table beside it; never in the copy; through the knob `S2204_TOOL`, 06:02): `RESULT: 1
  FAILED (8 passed)`, K4 alone (the length of the device with `ns=1e9` was proposed and
  written); K2 stays green there. The whole output of that run holds the knob's `note:`
  line (`l1/logs/NOTE_2204_full.out`). On the tree's utility: `ALL PASS (9 checks)`.
- `P1` was not seen red (card L4).

Turned with the change: row `B2278-C2` of `test_own_deselect_line_2278` (the report's line
for V1 is `xschem select instance <V1's number>`; it still proves the deselect is in the
file and not shown) and the second half of row `N2311-R1`.

### What the driver must decide (this pass)

**L1 (ruling 12): how a finding's word becomes numbers.** Asked: every instance the finding
is about, by its number. Chosen: `chksave::numbers` asks each instance by its number for its
name and its symbol (`xschem getprop instance <n> name`, `... cell::name`): two commands an
instance at a click on the report. The other option: the positions of the lines of `xschem
instance_list`, one command, which a name that holds a line break would shift. Undo:
`chksave::numbers` (the loop over the numbers).

**L2 (ruling 12): one selecting loop.** Asked: "both loops of `chksave::show` select by
number". Chosen: the finding's two kinds (its `inst` words, its `sym`) are read in
`chksave::numbers`, and `chksave::show` has ONE loop that selects and writes, each number
once, in the sheet's order (before: the finding's order, and a device met by both kinds
twice). The other option: two selecting loops as before. Undo: `chksave::show`, rows R1 to
R3 (they sort the lines).

**L3 (the brief's "What the Command window shows stays one count line").** The report's
click tells the Command window nothing about its selection, before and now (rows R1, R2:
no select line shown; the closing read saw `xschem save` alone there). Chosen: nothing
added. The other option: a count line as the key's (`selected <n> instance(s) of ...`).
Undo: nothing to undo.

**L4 (ruling 14): what pins the knob's note.** Asked: the note "with the row that pins it".
Chosen: the choice of the file and its line are one proc of the suite (`tool_choice`), and
row `P1` asks it on every arm: no knob and a knob that names no file give the tree's
utility and no line; a knob that names a file gives that file and a `note:` line that names
knob and file; this run printed its line exactly when it tests another file. Not seen red.
The other options: a scan of the suite's text for the `puts`; a child run of the suite with
the knob set. Undo: `tool_choice` and row P1 (the one `if` of before).

**L5 (ruling 14): row K4's device.** The reader's case is a `res_high_po_0p35` with `L=0.2`;
the suite's own sheets hold `res_generic_po`. Chosen: `W=1 L=0.2 ns=1e9` on that cell (its
least length is 1.65), the words read from the utility's own output (`l1/words/a1.out`).
The other option: a second kind of resistor in the suite's `sheet`. Undo: row K4.

**L6 (ruling 14): the two newer knobs have no pin row.** `S2311_HELPER` and `S2312_TOOL`
print their note (the repair pass); ruling 14 names `S2204_TOOL` alone, so only its suite
got the proc and the row. The other option: the same proc and row in the two suites.

### Runs on the copy as it stands

Binary `1cc7f0a0f19a` (unchanged: no C in this pass), through `tests/headless/run_suites.sh`
on a private Xvfb with `env -u DISPLAY AUDIT_DISPLAY=private`, 06:04 to 06:06
(`l1/logs/FINAL`); "log" is `--logdir`, "none" is `--nogui`.

| suite | log | none | display |
|---|---|---|---|
| `test_text_edge_line_2310` | ALL PASS (20) | ALL PASS (3), 1 skip | ALL PASS (3), 1 skip |
| `test_same_cell_key_selects_2311` | ALL PASS (15) | ALL PASS (3), 1 skip | ALL PASS (3), 1 skip |
| `test_cleanup_names_finger_count_above_range_2312` | ALL PASS (11) | ALL PASS (11) | ALL PASS (11) |
| `test_own_deselect_line_2278` | ALL PASS (38) | ALL PASS (9), 1 skip | ALL PASS (9), 1 skip |
| `test_sky130_geometry_cleanup` | | ALL PASS | ALL PASS |
| `test_cleanup_names_count_above_ceiling_2204` | | ALL PASS (9) | ALL PASS (9) |
| `test_find_helper` | | ALL PASS (126) | ALL PASS (126) |
| `test_check_and_save` | | ALL PASS (15) | ALL PASS (21) |

`test_startup_quiz` ALL PASS (814), `test_issue_stamp` ALL PASS (102),
`test_selflog_grep_guard` ALL PASS (392), `test_registered_banner_1626` ALL PASS (10), all
`--nogui`. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `tclsh
/home/analog/gbs15/R15/check_lists.tcl /home/analog/g15n`: terminators 2, hcases 589,
dcases 576, dups 0, quiz complete=1 questions=617, stray entries 0. The skips are the
suites' own named ones on the arms without a session log. No `TIMEOUT`, no red run on the
copy as it stands; the guard made no run wait.

### What was not run

- The full regression. The 2310 suite at 1366x768 (nothing of issue 2310 changed in this
  pass but papers). The neighbour suites of the repair pass other than those in the table.
- The report's line clicked by key and pointer in the user's form AFTER the change (the
  closing read drove it before the change): rows R2 and R3 call `chksave::show` with the
  check's own finding (`chksave::name_findings`) and with a finding that names a symbol.
- The reader's probes (`p2311/fam3.tcl` and the others): I took their steps into rows R2
  and R3, not their files. Row `G1` of the reader and row V1 on the joined code are the
  driver's (ruling 17).
- The cleanup utility on a design's sheets: only on the suites' fixtures and on one sheet of
  my folder (`l1/words/a.sch`), each with `SKY130_GEOMETRY_CLEANUP_DIR` under
  `/home/analog/gbs15/R15/N/`.

### Files changed in this pass

`src/xschem.tcl` (`chksave::numbers` new, `chksave::show`);
`tests/headless/test_same_cell_key_selects_2311.tcl` (rows R2, R3, row R1's second half, two
helpers); `tests/headless/test_cleanup_names_count_above_ceiling_2204.tcl` (rows P1, K4,
`tool_choice`); `tests/headless/test_own_deselect_line_2278.tcl` (row B2278-C2);
`doc/claude/issues/2310-*.md`, `2311-*.md`, `2204-*.md`; this receipt. `git status --short`
of the copy: 15 modified, 7 new, as after the repair pass.
