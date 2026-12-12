# R12-NA: the Waveforms window after a run (issues 2220, 2221 and 2222 built)

Item NA of the second batch of the twelfth round of the batch of issue 1915. Builder's
receipt. Copy `/home/analog/g13na` (a linked worktree at the round's base `da2c31c76`);
nothing committed. Probes, logs and the parked work: `/home/analog/gbs15/R13/NA/`
(`logs/summary.txt` has one line per run; `reh/logs/` the roads in the user's form).

Verdict, THE LAST STATE (after the last pass, 12 December 2026): **the three
cards are in the tree.** N3 (issue 2221) and N4 (issue 2222) are built; **N2 (issue 2220)
IS TAKEN IN** by the driver's ruling under the user's delegation of 11 December (finding
F1 says what was asked, what was chosen, the other option and how it comes out again).
Each has a suite on three arms, an issue file and a quiz question. The sections in the
order they were written: the first hand-back (down to `## Findings`), `## Repair pass`,
`## N2 taken in`, `## Second repair pass`, `## Last pass`; where an earlier section says
otherwise, the later one holds.

(The first hand-back's verdict, kept for the record: done in part; N2 measured and not in
the tree, because its build meets a question that is open in the user's queue, the owed
`rule` entry `viewer_keys_focus_elsewhere`, found by my own search after I had built it;
parked whole as a patch, `/home/analog/gbs15/R13/NA/N2-ready/`.)

**CARD N2 (issue 2220) WAS TAKEN IN AFTER THE REPAIR PASS**, by the driver's rulings
`/home/analog/gbs15/R13/rulings13_NA_n2.md`: the section `## N2 taken in` near the end.
Where this receipt says above that section that N2 is parked or out, it describes the
state before it.

**A REPAIR PASS followed the second reading** (`/home/analog/gbs15/driver/verify13_NA1.md`,
rulings `/home/analog/gbs15/R13/rulings13_NA.md`): the section `## Repair pass` near the
end says what changed since the first hand-back, and where a sentence above it was
taken back it says so in place.

## Procs and C functions changed or added (full names)

No C function. All in `src/wave_viewer.tcl`:

Changed:

- `wviewer::delete_items` (issue 2221): `wviewer::capture_live_view_state $token` in
  the place of `wviewer::capture_live_graph_state $token`; `set view [wviewer::view_take
  $token]` before `wviewer::push_undo $token`; `wviewer::step_holds_view $token $view`
  after it; the one rebuild is `wviewer::regenerate $token [wviewer::view_keep $token
  $view {} <the strips that went>]` in the place of the plain `wviewer::regenerate
  $token`. Its header comment says the last state. Nothing else of the proc moved.
- `wviewer::clear_all` (issue 2222): four lines before the layout is emptied, inside one
  `if` (the window is not already one empty strip): the fold, the view, `wviewer::push_undo
  $token`, `wviewer::step_holds_view $token $view`. Its header gained one paragraph.
- `wviewer::install_default_binds` (issue 2222): one `foreach wv_mod {Mod4 Mod5}` block
  directly after the first batch's `foreach wv_alt` block, inside the same `if` (only
  beside the default of Ctrl-D): six sequences bound to `{continue}` through the variable
  `wv_x`.

Added, directly after `wviewer::push_undo`:

- `wviewer::step_holds_view` (token, a `wviewer::view_take` answer): puts the view beside
  the step just pushed, as `wviewer::keep_strips` does inline. 1 when it did.

Comment only: the paragraph over `wviewer::capture_live_view_state` that lists the
exemptions (`clear_all` is no longer one), and the header of `wviewer::keep_strips` (item
N1's: its sentence "NOT AS Graph > Delete...'s" and the one after it were made untrue by
issue 2221 and say the past now).

IN THE REPAIR PASS (all in `src/wave_viewer.tcl`):

- Changed: `wviewer::delete_items` (the strip it empties: two lines before the model is
  written, and the one rebuild's argument wrapped in `wviewer::emptied_carry_x`);
  `wviewer::delete_empty_strips` (the delete's fold: `wviewer::capture_live_view_state`,
  `wviewer::view_take`, `wviewer::push_undo`, `wviewer::step_holds_view`, the rebuild
  handed `wviewer::view_keep ... $kill`); `wviewer::marker_changed` (the fold with no
  markers and no ranges, `wviewer::capture_live_graph_state $token 1 1`; the call of
  `wviewer::drawn_refresh` taken out; `wviewer::view_take` and
  `wviewer::step_holds_view` round its `wviewer::push_undo`);
  `wviewer::sharedx_toggle` and `wviewer::state_apply` (the answer of
  `wviewer::sharedx_keep` passed through `wviewer::empty_keeps_x` before the rebuild);
  `wviewer::install_default_binds` (a second loop over Mod4
  and Mod5 inside the `if` of Ctrl-Shift-D's default: five sequences each, bound to
  `{continue}` through the variable `wv_up`).
- Added: `wviewer::emptied_by_delete`, `wviewer::emptied_hold_y`,
  `wviewer::emptied_carry_x` (before `wviewer::delete_in_graphs`),
  `wviewer::empty_keeps_x` (after `wviewer::sharedx_toggle`). The first two and the last
  are pure.
- Comment only: the header of `wviewer::drawn_refresh` and the paragraph over
  `wviewer::push_undo` (they named the marker's fold and the delete's).

PARKED, not in the tree (`N2-ready/N2.patch`): `ase::ui::viewer_keys` (new, in
`src/ase_window.tcl` after `ase::ui::build`), one line at the end of `ase::ui::build`,
and two comment hunks over `wviewer::key_door` and `wviewer::key_door_attach`.
`src/ase_window.tcl` is byte for byte the base's.

## Cards

| card | issue | state |
|---|---|---|
The last state (12 December 2026, after the second repair pass):

| card | issue | state |
|---|---|---|
| N2 `older-after-a-run-the-keyboard-is-on-the-ase-l-window-...` | 2220 | **TAKEN IN** (`## N2 taken in`), one card taken under the delegation of 11 December 2026; it can be overruled on the round's page of decisions. Asked: with the keyboard on the ASE-L window after a run and the pointer on the plot, is a viewer key handed on? Chosen: yes, from the session window's FRAME (`ase::ui::viewer_keys`); since the second repair pass only a key a binding of the viewer took is stopped there (Tab, F10 and the rest go on). The other option: keys typed in ASE-L stay there (the sentence of the owed rule `viewer_keys_focus_elsewhere`, which STAYS OPEN with the user: this card does not answer it). Out again: `git apply -R /home/analog/gbs15/R13/NA/N2-ready/N2.patch`, the suite and its two registration lines, the tip `ase-run-then-viewer-key-no-click`, the issue file. History: measured from six doors; built, tested, taken OUT at the first hand-back (F1), taken in by ruling. |
| N3 `older-graph-delete-and-the-delete-key-fix-the-x-and-y-windows-...` | 2221 | built; the strip a delete empties: X carried, Y held (the repair pass); at the four doors that carry nothing its X is written back (the second repair pass) |
| N4 `older-clear-all-in-the-waveforms-window-makes-no-undo-step-...` | 2222 | built, both halves (the chord was pressed first: it answered); the capital and Caps Lock forms in the two repair passes |

## What is built

### N3, issue 2221: a delete leaves the windows of the strips that stay

"Today", measured on the unrepaired Tcl (`NA/before_src`, the base's `src/wave_viewer.tcl`):
four automatic strips, `wviewer::delete_items {3}`: the three left store X `0 1e-08` and Y
`0 1`; a run of 20 ns and 2 V read with Ctrl-R is drawn on `0..1e-08` and `0..1` (row
NA2221-S1 red). The same after the Delete key on a selected waveform (NA2221-K1 red). The
card's "Today" is right.

The cause: `wviewer::delete_items` took the full fold (`wviewer::capture_live_graph_state`),
which writes the window every rect shows into the model. The cure is the way
`wviewer::close_subwin` and `wviewer::keep_strips` go: the fold that writes no axis, the
view carried rect to rect (`wviewer::view_take`, `wviewer::view_keep`), the step's own
view beside the undo step.

What a designer notices beyond the card's sentence (each is the viewer's one rule,
`wviewer::view_entries`; a confirm card below): a strip that lost one waveform and was
automatic is fitted again to what is left.

The check of the tree that held the present way on purpose: `tests/headless/test_wave_grid.tcl`,
list `gx_pre` (row `GX3 delete_items still takes the full capture, not the selection-only
one`). `delete_items` moved to `gx_must` (rows GX1 and GZP20 read it there); the lists'
comments say why and when.

### N4, issue 2222: Clear All is one undo step, and only Ctrl-D itself answers

"Today", measured: `Clear All` pushes no step (row NA2222-U1 red: `{{}} {0 0}`), `u` gives
nothing back (with an edit before, `u` takes that edit: NA2222-U4 red). The chord half was
PRESSED FIRST, as the brief asks, in a real viewer with generated key presses that carry
the modifier bit: Ctrl-D with Mod4 (state 68) and with Mod5 (state 132), plain, with Num
Lock, with Caps Lock in both keysyms: four strips became one empty strip at every press,
with the keyboard in the plot (NA2222-C1 red twice) and on the user's road, the keyboard
left in the schematic window and the pointer in the plot (NA2222-C3 red). It answers; the
half is built.

The step is taken the way `wviewer::keep_strips` takes its own. No step for a window that
already is one empty strip (COMMON.md point 6: a step whose `u` shows nothing).

The checks of the tree that held the present way and turned (three suites):
`tests/headless/test_wave_add_graph_undo.tcl` row AF3 (`{Clear All} {0 1}` is now `{1 1}`;
its comment said "the day one of them gains an undo point ... AF3 says so");
`tests/headless/test_wave_grid.tcl`: `clear_all` moved from `gx_exempt` to `gx_must` (it
folds before it empties; it stays among the plain rebuilds of GZP20), and row GH2b names
the fifth variable through which defaults are bound (`wv_x`);
`tests/headless/test_wave_overlay_latest_1780.tcl`, the two rows `OV30 ...real u until OUT
is back` and `OV30 ...real u until IN is back`: FOUND RED by the family run on my copy (2
FAILED, 799 passed; nothing told me before the run). They press `u` back across a
`wviewer::clear_all` the suite uses to empty the viewer; the `u` that crosses it now takes
the `Clear All` back and shows the five waveforms that stood before it, where it went one
step further back to four. Expected values and sentences turned; the count of `u` presses
is the same. The suite's other rows did not move.

### What changed that nobody asked for (measured against the unrepaired Tcl)

- Under Shared X a delete used to copy the first strip's X window into every strip's
  stored X (`nb_before.log`, line c1); now nothing is stored (`nb_after.log`, c1). The
  picture is the same.
- `u` after `Clear All` used to take back the edit BEFORE it; it now takes the `Clear All`
  back. That is the card.
- A session log written before, with `wviewer::clear_all` and then `wviewer::undo`,
  replays to another end (issue 2222, Limits).
- (TAKEN BACK IN THE REPAIR PASS, ruling 1: the emptied strip goes on showing what it
  showed. What the first hand-back did:) **A strip a delete EMPTIED** (its one waveform
  deleted) now shows the window of an empty
  strip, the one a strip made by Graph > `Add Graph` shows beside the others (X 0..1e-05, Y
  0..2 next to strips on 0..1e-08: `nb_after.log`, f0 and f1; the user's road, second line
  of its table). Before, it stayed on the window of the waveform that left, because the
  delete had stored it (`nb_before.log`, f1). A waveform plotted into it is fitted, nothing
  stored (f2; the picture is the same Before and After in this fixture). Issue 1945's
  Limits said "A strip without a unit keeps that window, as before. Open 5": one dated
  sentence added there. Confirm card 8 below.
- **Time at forty strips** (`nb.tcl`, g1; one run each on a loaded machine): a strip
  deleted in 84 ms (81 before), `Clear All` in 6 ms (4 before), the `u` after it in 136 ms
  (the `u` of Before, which takes the delete back: 139 ms). One step that holds forty
  one-waveform strips is 3604 characters of the undo list (the delete's step, read after
  the `u`); the step a `Clear All` adds is of that kind and was not read by itself.
- The suite of issue 1780 presses `u` across a `Clear All` in two rows: turned (above).
  Issue 1780 has an open entry in the user's queue (`rule` 1780: among its choices "the
  undo history is pinned with the model" and "u past the keep"). No choice of it is built
  or changed here: the two rows show the rules that suite already held (waveforms of the
  undo history come back kept on their run, with the cue; on a run that is gone, on the
  result in view) on ONE MORE STEP of the history, the `Clear All`'s. Said so that the
  page of that rule is read with it: after a `Clear All` and a plot from a newer run, `u`
  twice now shows the cleared strips, kept on the older run.

## The neighbouring states tried (`nb.tcl`; `logs/nb_before.log`, `logs/nb_after.log`)

| state | after the change |
|---|---|
| markers on two strips, `Clear All`, `u` | four strips, both markers back on their strips |
| two sub-windows, `Clear All`, `u` | five strips in two sub-windows again |
| two sub-windows, the second's one strip deleted, `u` | one sub-window, nothing stored; `u`: two again |
| Shared X on, a box in the first strip, a strip deleted, `u`; `Clear All`, `u` | every strip on the box's X before and after, nothing stored |
| a second tab, `Clear All` in it, `u` | the tab's waveform back; two tabs throughout |
| a second viewer window | not touched by `Clear All` or `u` in the first |
| an edit before the delete / before `Clear All` | `u` gives back exactly the step, the second `u` the edit (rows NA2221-U1, NA2222-U4) |
| the session log on, a replay | the lines are the ones they were; a replay ends on the session's strips (rows NA2221-L, NA2222-L) |
| no display | both commands answer `{}` for a viewer that is not there (rows A1); a viewer cannot be made there |
| a strip emptied by the delete, beside one made by `Add Graph`; a plot into it | FIRST HAND-BACK (taken back in the repair pass, where the emptied strip goes on showing what it showed): both show the empty-strip window; the plot is fitted, nothing stored (f0 to f2) |
| forty strips | a delete, `Clear All` and its `u` in the times above (g1); `u` gives the 39 strips that stood before the `Clear All` |
| the delete in a SECOND TAB, the first tab selected and the second again, then the longer run, then `u` | nothing stored in either tab; the run is shown whole (Before: cut off at 0 to 1e-08 and 0 to 1); `u` gives the three strips back, automatic (`sib.tcl`, t1 and t2) |

The undo list at its limit: row NA2222-U6. Not tried: a campaign under way; a state saved
before and loaded after (a saved state holds no undo list; the windows an old delete
stored stay stored: issue 2221, Limits).

## Rows, and how each was seen red

The unrepaired code is the same binary with `XSCHEM_SHAREDIR=/home/analog/gbs15/R13/NA/before_src`
(links to my copy's `src/`, with `wave_viewer.tcl` and `ase_window.tcl` of `git show HEAD:`;
`wave_viewer.tcl` there is byte for byte `/home/analog/g12t`'s).

- `test_wave_delete_keeps_windows_2221` on Before, display arm: 6 red (S1, K1, K2, Z1,
  Z1b, Z3), 10 green (before row K2 was added: 5 red, 9 green; with the session log on 5
  red, 11 green). Green on Before, guards: A1,
  S2 (the step: issue 1945 already blanked the ends in the undo point), Z2, U1, L1, L2,
  and A2, which reads the SOURCE of my copy (it is red only with the repair taken out of
  the source: not run that way).
- `test_wave_clear_all_undo_2222` on Before, display arm: 12 red (C1 twice, C2, C3, C4, C6,
  U1 to U6), 7 green (before row U6 was added: 11 red; with the session log on 13 red, L1
  and L2 too). Green on Before,
  guards: A1, A4 (the pure matcher), C5 (a settings file's own Ctrl-D), the two
  "no background error" rows; A2 and A3 read the source of my copy.

Two rows were added while the guard held every start (they ran when it lifted):
NA2221-K2, a strip that loses its tallest waveform (v(a) and an expression three times as
high; the Delete key on the expression): on Before the strip stays on 0 to 3, stored, and
the higher run is drawn on 0 to 3; After it is fitted to 0 to 1, nothing stored, and the
higher run shows on 0 to 2. NA2222-U6, the undo list at its limit (more strips added than
the list holds steps, then `Clear All`): the step of the `Clear All` is the last of the
list and holds its view, `u` gives every strip back.

- `tests/headless/test_wave_overlay_latest_1780.tcl` with the two turned rows, on Before,
  display arm: 2 red (the two rows), 799 green.

A first cut of two rows was wrong and was repaired before the last runs: NA2221-Z1 and
NA2222-U3 expected the X of an untouched strip to stay at the whole run after a
right-button box in another strip; the box moves the X of every strip of its sub-window.
Both now compare with the same road with no delete or no `Clear All` at all.

## What I ran, with the verdict lines

Every line is `tests/headless/run_suites.sh` on one arm (`NA/run.sh <arm> <suite> [before|after]`),
screen 1920x1080x24, a private Xvfb with openbox, behind the guard; the log of a run is
`NA/logs/<suite>.<arm>.<after|before>.1920x1080x24.log` (the LAST run of a line; `gui` is the display arm),
and `NA/logs/summary.txt` holds every run in order. Counts are the suite's own `RESULT:` line.
"(start)" is the time the run reached the guard: the line stamped 18:02:46 ran when the hold lifted,
after 20:48. The three lines of `test_ase_viewer_keys_2220` are of the parked N2 build, run while it
was in the tree (it is not in the tree now, and not registered). After the last edit of a source or
a suite (a comment of `src/wave_viewer.tcl` at 17:51; rows K2 and U6 and the two rows of the suite of
1780 by 18:16) every suite I added or changed ran again on its three arms: the lines stamped 20:48 and
later, and `test_wave_overlay_latest_1780` on the display at 18:00:57.

On my copy (After):

| suite | arm | last verdict (start) | runs | earlier verdicts that differ |
|---|---|---|---|---|
| `test_wave_delete_keeps_windows_2221` | display | ALL PASS (16 checks) (20:58:07) | 4 | 1 FAILED (12 passed); ALL PASS (14 checks) |
| `test_wave_clear_all_undo_2222` | display | ALL PASS (19 checks) (20:58:12) | 4 | 1 FAILED (17 passed); ALL PASS (18 checks) |
| `test_ase_viewer_keys_2220` | display | ALL PASS (13 checks) (17:35:34) | 1 |  |
| `test_wave_delete_keeps_windows_2221` | --logdir | ALL PASS (18 checks) (20:59:17) | 3 | ALL PASS (16 checks) |
| `test_wave_clear_all_undo_2222` | --logdir | ALL PASS (21 checks) (20:59:21) | 3 | ALL PASS (20 checks) |
| `test_ase_viewer_keys_2220` | --logdir | ALL PASS (13 checks) (17:36:58) | 1 |  |
| `test_wave_delete_keeps_windows_2221` | --nogui | ALL PASS (2 checks) (20:52:35) | 2 |  |
| `test_wave_clear_all_undo_2222` | --nogui | ALL PASS (4 checks) (20:52:36) | 2 |  |
| `test_ase_viewer_keys_2220` | --nogui | ALL PASS (2 checks) (17:37:20) | 1 |  |
| `test_wave_grid` | display | ALL PASS (781 checks) (20:58:24) | 3 | 1 FAILED (780 passed) |
| `test_wave_grid` | --nogui | ALL PASS (524 checks) (20:58:36) | 3 | 1 FAILED (523 passed) |
| `test_wave_add_graph_undo` | display | ALL PASS (32 checks) (20:58:40) | 3 |  |
| `test_wave_add_graph_undo` | --nogui | ALL PASS (22 checks) (21:21:41) | 2 |  |
| `test_wave_keep_selected_2161` | display | ALL PASS (84 checks) (20:58:42) | 3 |  |
| `test_wave_clear_all` | display | ALL PASS (76 checks) (17:48:02) | 2 |  |
| `test_wave_empty_strip_and_undo_1945` | display | ALL PASS (70 checks) (17:48:04) | 1 |  |
| `test_wave_undo_view_1781` | display | ALL PASS (50 checks) (17:49:19) | 1 |  |
| `test_wave_undo_follows_view_2085` | display | ALL PASS (33 checks) (17:49:24) | 1 |  |
| `test_wave_axes_form_strip_2142` | display | ALL PASS (64 checks) (17:49:29) | 1 |  |
| `test_wave_wheel_two_scales_2187` | display | ALL PASS (165 checks) (17:49:45) | 1 |  |
| `test_wave_zoom_other_scale_2141` | display | ALL PASS (72 checks) (17:51:03) | 1 |  |
| `test_wave_subwindows` | display | ALL PASS (610 checks) (17:51:09) | 1 |  |
| `test_wave_tabs` | display | ALL PASS (174 checks) (17:51:51) | 1 |  |
| `test_wave_empty_strips` | display | ALL PASS (98 checks) (17:51:54) | 1 |  |
| `test_wave_trace_menu` | display | ALL PASS (407 checks) (17:54:57) | 1 |  |
| `test_wave_modes` | display | ALL PASS (489 checks) (17:55:03) | 1 |  |
| `test_wave_hilight` | display | ALL PASS (196 checks) (17:55:06) | 1 |  |
| `test_wave_reload_1766` | display | ALL PASS (43 checks) (17:55:08) | 1 |  |
| `test_wave_wheel_axis_1910` | display | ALL PASS (137 checks) (17:55:10) | 1 |  |
| `test_wave_expr_reattach_1734` | display | ALL PASS (76 checks) (17:55:27) | 1 |  |
| `test_selection_dim_1769` | display | ALL PASS (92 checks) (17:55:32) | 1 |  |
| `test_ase_replace_keeps_1765` | display | ALL PASS (274 checks) (17:55:44) | 1 |  |
| `test_plot_no_row_cells_2137` | display | ALL PASS (22 checks) (17:56:06) | 1 |  |
| `test_ase_plot_difference_1727` | display | ALL PASS (209 checks) (17:56:11) | 1 |  |
| `test_wave_overlay_latest_1780` | display | ALL PASS (801 checks) (18:00:57) | 2 | 2 FAILED (799 passed) |
| `test_wave_viewer` | display | ALL PASS (535 checks) (17:57:54) | 1 |  |
| `test_run_keyboard_stays_2121` | display | ALL PASS (32 checks) (17:58:27) | 1 |  |
| `test_run_from_session_keeps_windows_2122` | display | ALL PASS (10 checks) (17:59:58) | 1 |  |
| `test_wave_overlay_latest_1780` | --nogui | ALL PASS (167 checks) (18:02:46) | 1 |  |
| `test_wave_overlay_latest_1780` | --logdir | ALL PASS (801 checks) (20:48:47) | 1 |  |
| `test_ase_plot_outputs` | display | ALL PASS (295 checks) (20:50:03) | 1 |  |
| `test_startup_quiz` | --nogui | ALL PASS (683 checks) (20:52:53) | 1 |  |
| `test_startup_quiz` | display | ALL PASS (768 checks) (20:53:06) | 1 |  |
| `test_startup_quiz` | --logdir | ALL PASS (768 checks) (20:53:46) | 1 |  |
| `test_issue_stamp` | --nogui | ALL PASS (102 checks) (20:54:26) | 1 |  |
| `test_home_isolation` | --nogui | ALL PASS (123 checks) (20:54:39) | 1 |  |
| `test_ase_saved_results_1705` | --nogui | ALL PASS (79 checks) (20:55:32) | 1 |  |
| `test_registered_banner_1626` | --nogui | ALL PASS (10 checks) (20:55:34) | 1 |  |
| `test_no_untitled_litter` | --nogui | ALL PASS (21 checks) (20:56:24) | 1 |  |
| `test_no_untitled_litter` | display | ALL PASS (21 checks) (20:56:34) | 1 |  |
| `test_wave_keep_selected_2161` | --nogui | ALL PASS (7 checks) (20:56:44) | 1 |  |
| `test_wave_keep_selected_2161` | --logdir | ALL PASS (90 checks) (20:56:45) | 1 |  |
| `test_wave_wheel_two_scales_2187` | --nogui | ALL PASS (12 checks) (20:57:07) | 1 |  |
| `test_wave_axes_form_strip_2142` | --nogui | ALL PASS (3 checks) (20:57:08) | 1 |  |
| `test_wave_zoom_other_scale_2141` | --nogui | ALL PASS (10 checks) (20:57:09) | 1 |  |
| `test_run_keyboard_stays_2121` | --nogui | ALL PASS (5 checks) (20:57:10) | 1 |  |
| `test_run_from_session_keeps_windows_2122` | --nogui | ALL PASS (1 checks) (20:57:11) | 1 |  |
| `test_wave_clear_all` | --nogui | ALL PASS (3 checks) (20:57:13) | 1 |  |
| `test_wave_clear_all` | --logdir | ALL PASS (76 checks) (20:57:13) | 1 |  |
| `test_wave_add_graph_undo` | --logdir | ALL PASS (32 checks) (20:57:15) | 1 |  |
| `test_wave_empty_strip_and_undo_1945` | --nogui | ALL PASS (29 checks) (20:57:17) | 1 |  |
| `test_wave_viewer` | --nogui | ALL PASS (59 checks) (20:57:18) | 1 |  |
| `test_wave_viewer` | --logdir | ALL PASS (538 checks) (20:57:19) | 1 |  |
| `test_wave_subwindows` | --nogui | ALL PASS (302 checks) (20:57:53) | 1 |  |
| `test_wave_tabs` | --nogui | ALL PASS (56 checks) (20:57:54) | 1 |  |
| `test_selection_dim_1769` | --nogui | ALL PASS (34 checks) (20:57:55) | 1 |  |
| `test_wave_grid` | --logdir | ALL PASS (781 checks) (20:57:56) | 1 |  |
| `test_wave_markers` | display | TIMEOUT (21:01:19) | 1 |  |

On the unrepaired Tcl (Before):

| suite | arm | last verdict (start) | runs | earlier verdicts that differ |
|---|---|---|---|---|
| `test_wave_delete_keeps_windows_2221` | display | 6 FAILED (10 passed) (20:59:02) | 3 | 4 FAILED (9 passed); 5 FAILED (9 passed) |
| `test_wave_clear_all_undo_2222` | display | 12 FAILED (7 passed) (20:59:06) | 3 | 10 FAILED (8 passed); 11 FAILED (7 passed) |
| `test_ase_viewer_keys_2220` | display | 6 FAILED (7 passed) (17:35:14) | 1 |  |
| `test_wave_delete_keeps_windows_2221` | --logdir | 5 FAILED (11 passed) (17:37:09) | 1 |  |
| `test_wave_clear_all_undo_2222` | --logdir | 13 FAILED (7 passed) (17:37:13) | 1 |  |
| `test_wave_overlay_latest_1780` | display | 2 FAILED (799 passed) (18:01:55) | 1 |  |
| `test_wave_markers` | display | TIMEOUT (21:06:19) | 1 |  |

The `skip:` lines of my two suites: on `--nogui` each prints two (the bands that need the
real viewer; the band of the session log), on the display arm one (the band of the session
log: that arm runs with `--nolog`), with `--logdir` none. So every row of both ran on
some arm, the L bands on `--logdir` alone. The turned suites print no `skip:` line on the
arms I ran.

`test_wave_markers` is not registered and times out under `run_suites.sh` before and after
this item (issue 1488; the two `TIMEOUT` lines above, at 300 s). `run_suites.sh` keeps no
row of a run that timed out, so the suite was also started directly on both codes, each
ended by its own `timeout 300` (`NA/probes5.sh`; `logs/markers_direct_after.log`,
`logs/markers_direct_before.log`): both runs end at
the same place (the group that edits `mf13`, exit 124) with 548 lines, 467 rows green and
30 red, and the list of rows, green and red, is the same line for line (`diff` of
`logs/markers_rows_after.txt` and `logs/markers_rows_before.txt` is empty). The 30 red
rows are the suite's own before this item (bands MF9, MF2, MF10, MF8, MF7: a marker to
drag is not placed), none names a delete or `Clear All`.

Probes, not suites (their lines are in `logs/summary.txt` too): `NA/nb.tcl` (the
neighbouring states, sections a to g), `NA/sib.tcl` (F2's siblings and the second tab),
the roads in the user's form `NA/reh/sc/kbd.tcl` (where the keyboard is after a run),
`road.tcl` and `road3.tcl`. Each ended with no probe error and no background error, but
the first run of `kbd.tcl` ("About my own runs").

Not run: the full regression (the driver's). `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. The driver's `/home/analog/gbs15/R13/check_lists.tcl` on
my copy after the two registrations: both terminators, no duplicate in either list, each
list ending in `test_no_untitled_litter`, the quiz bank complete with no duplicate.

## The user's form (`reh/sc/road.tcl`; `reh/logs/road_before.txt`, `reh/logs/road_after.txt`)

The user's start line on a scratch copy of the bench `tb_bandgap`, a copy of the user's
settings in a throwaway HOME, 1366x768, openbox; Tools > `Launch ASE-L`, Session > `Load
State`, `ngspice_state1`, Simulation > `Netlist and Run` (seven strips), one click on the
waveform `Icc` and the Delete key, then the keys in the plot. Before is `/home/analog/g12t`.

| step | Before (`road_before.txt`) | After (`road_after.txt`) |
|---|---|---|
| the Delete key on `Icc` | every strip stores its window (`TEMPERAT`: X 0..0.0002, Y 27..28) | nothing stored but the two Y ranges the saved state itself holds |
| the emptied strip shows | the window of the waveform that left | FIRST HAND-BACK: the window of an empty strip (X 0..1e-05, Y 0..2). After the repair pass: the window of the waveform that left ("Repair pass", the road typed again) |
| Ctrl-D with Mod4, with Mod5 | `wviewer::clear_all_at` runs: one empty strip, no step | nothing runs, seven strips |
| Ctrl-D | one empty strip, the undo count as it was | one empty strip, one more step |
| `u` | takes back the DELETE made before (`Icc` is back), not the Clear All | the seven strips as they stood before Ctrl-D |
| `U`, `u` | (walks the delete) | the window empty again, then the seven strips |

A second run at 125 degrees, meant as "a higher run", ended in `Status: Error` after 33 to
35 s on Before and After alike (the bench at that temperature, not this change). The road
was therefore driven again with the second run at 50 degrees (`reh/sc/road3.tcl`;
`reh/logs/road3_before.txt`, `reh/logs/road3_after.txt`; both runs end `Status: Ready`):

| step | Before (`road3_before.txt`) | After (`road3_after.txt`) |
|---|---|---|
| the Delete key on `Icc` | every strip stores its window (`TEMPERAT`: X 0..0.0002, Y 27..28) | nothing stored but the two Y ranges of the saved state |
| the temperature typed as 50 and Return, Simulation > `Netlist and Run` | the strip `TEMPERAT` still shows Y 27..28: the waveform, now at 50, is outside it and the strip looks empty; `Icc` (plotted again by the run) is held on the old run's Y and cut at the top | `TEMPERAT` shows Y 50..51; `Icc` shows the new run whole (to 0.00015) |
| Ctrl-R on the plot | the same held windows | the same fitted windows |
| `u` | (takes the run's plot back) | takes the run's plot back; the strips automatic, the emptied strip empty |

That is the card's "Today" in the user's form: after one delete a later run at another
temperature is drawn in windows of the old run, with no word. Nothing was left in the
scratch workareas (the runner lists them).

## The look that is owed (issue 2222, Open 2; not filed: I do not write the ledger)

(Written again in the repair pass, ruling 5: the first hand-back's steps left out how the
strips are plotted and the click that must come before the first key, and asked for a
chord Windows keeps for itself.)

On the user's own screen (the Windows X server), in the user's form:

1. In a scratch copy of a workarea, start with the bench's schematic and `--norecent`
   (the rehearsal: `./sky130A/run.sh
   sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`).
2. Tools > `Launch ASE-L`; in the ASE-L window Session > `Load State`, the state
   `ngspice_state1`; Simulation > `Netlist and Run`; wait for `Status: Ready`: seven
   strips stand in the Waveforms window.
3. Take the pointer onto the plot of the Waveforms window and CLICK NOTHING. (Since issue
   2220, card N2, a key typed after a run started in the ASE-L window reaches the
   Waveforms window with the pointer on its plot and no click: the keyboard stays on the
   ASE-L window and that window hands the key on. Should the card be taken out again,
   click on a waveform in the plot here. Until the second repair pass this step said
   "CLICK ON A WAVEFORM IN THE PLOT".)
4. Hold AltGr and press Ctrl-D: nothing is taken away. On Windows 10 and 11 the Windows
   key with Ctrl-D is the system's own chord (a new virtual desktop), so the step that
   can be pressed there is the AltGr one.
5. Ctrl-D alone: one empty strip is left.
6. `u`: the seven strips are back as they stood. `U` empties the window again, `u` brings
   them back.

What may differ there and is not a fault of this change: only that keyboard map can say
which modifier AltGr is (it may arrive as Ctrl with Alt, the chord issue 2161 took away
from `Clear All` already; then step 4 holds by that issue). Off screen the two modifiers
were pressed as the state bits Mod4 and Mod5 of generated keys (rows NA2222-C, NA2222-D).
The steps were typed from the first line off screen at 1366x768: "Repair pass" below.

## Quiz

Two questions, both in `src/startup_quiz_bank.tcl`: `wv-clear-all-undo` (mc, topic
`Waveform viewer undo`, which is full with it) and `wv-delete-keeps-windows` (true/false,
false, topic `Waveform viewer reload`, full with it). Each proof quotes a line that is
this item's alone (`wviewer::step_holds_view $token $view`). The parked third,
`ase-run-then-viewer-key-no-click` (topic `The end of a run`), is in `N2-ready/quiz_question.tcl`.
The question `wv-clear-all` (what Ctrl+D removes) is still right.

## Join

(Rewritten in the repair pass. Items V: the axes form, pan, wheel,
`wviewer::set_axis_scale`; W: `wviewer::status_note`.)

- `src/wave_viewer.tcl` only. `src/ase_window.tcl`: not touched. What must survive a
  merge, proc by proc:
  - **`wviewer::delete_items`**, in this order: `wviewer::capture_live_view_state $token`
    (the selection alone, NOT the full fold `wviewer::capture_live_graph_state $token`),
    `wviewer::view_take`, `wviewer::push_undo`, `wviewer::step_holds_view $token $view`,
    the model written with `wviewer::emptied_by_delete` and `wviewer::emptied_hold_y`
    before it, and ONE rebuild whose argument is `wviewer::emptied_carry_x` around
    `wviewer::view_keep $token $view {} <the strips that went>`. The landmark comment
    there reads "`$delg`: a strip that went hands its view to nobody".
  - **`wviewer::delete_empty_strips`**: the same four lines (`capture_live_view_state`,
    `view_take`, `push_undo`, `step_holds_view`) and the rebuild handed
    `wviewer::view_keep $token $view {} <the strips that went>`.
  - **`wviewer::marker_changed`**: the fold is `wviewer::capture_live_graph_state $token 1 1`
    (no markers, NO ranges); it does not call `wviewer::drawn_refresh`; `view_take` and
    `step_holds_view` stand round its `push_undo`; it rebuilds nothing.
  - **`wviewer::clear_all`**: the fold, `view_take`, `push_undo`, `step_holds_view`
    before the model is emptied; no step when the window already is one empty strip.
  - **`wviewer::sharedx_toggle` and `wviewer::state_apply`**: the answer of
    `wviewer::sharedx_keep` goes through `wviewer::empty_keeps_x` before the rebuild.
    Rows NA2221-D3 (the tick) and NA2221-D7, D7b (`u`) go red without it.
  - **the keys' door, `wviewer::install_default_binds`**: the `wv_x` block stands beside
    Ctrl-D's default (Mod4 and Mod5 with the lower-case letter); the `wv_up` block stands
    inside the `if` of Ctrl-Shift-D's default and BEFORE the loop over `wv_seq` that
    binds the editor's dimming chord. Moved after it, Ctrl-Alt-Shift-D with Mod4 or Mod5
    stops switching the dimming (row NA2222-D5).
- **THE EMPTIED STRIP'S X IS CARRIED, NOT STORED.** It lives in the strip's rect and in
  the carried view, nowhere in the model. Two ways another item can lose or spoil it:
  a rebuild that carries nothing (`wviewer::regenerate $token` alone) puts the strip on
  the window of an empty strip (X 0 to 10u), and a right-button box drawn in it then
  sends every strip there, which is the second reader's F1: hand the rebuild
  `wviewer::view_keep`. And a line that writes the window on screen into the model of
  EVERY strip (the full fold, `wviewer::capture_live_graph_state $token`, before a pan, a
  wheel step or an axis scale) stores it with the others and holds every strip there at
  the next run, which is the fault issue 2221 cured: such a line keeps to the strip it
  is about, or takes `wviewer::capture_live_view_state`.
- **Card N2 (issue 2220, taken in after the repair pass) adds**: in `src/ase_window.tcl`
  the new proc `ase::ui::viewer_keys` and ONE caught call of it as the last line of
  `ase::ui::build`; in `src/wave_viewer.tcl` two comment hunks (over `wviewer::key_door`
  and `wviewer::key_door_attach`), no code. NO NEW BINDING: the session window's toplevel
  is given the tag every schematic canvas carries (`wviewer::key_door_tag`, put first in
  its tag list by `wviewer::key_door_attach`, which binds the tag's two sequences the
  first time, as before). An item that changes `wviewer::key_door`,
  `wviewer::key_door_attach`, the tag list of the session window's toplevel or the end
  of `ase::ui::build` meets it; row NA2220-K1 holds that the tag is first on the toplevel
  and on no widget inside the window. One more suite in both lists of
  `tests/run_regression.tcl` (`test_ase_viewer_keys_2220`, after mine and before
  `test_no_untitled_litter`) and one more tip (`ase-run-then-viewer-key-no-click`, before
  `run-key-says-when-busy`).
- `tests/headless/test_wave_grid.tcl`: a new rebuild site of another item goes into ONE
  of the three lists as before; `delete_items`, `clear_all` and `delete_empty_strips` are
  now the last three words of `gx_must`, and `gx_pre` begins with `move_strip`. After a
  merge: `/usr/bin/grep -n 'delete_items clear_all delete_empty_strips}' tests/headless/test_wave_grid.tcl`
  shows one line, and `set gx_exempt {restore state_apply}` one line. Row GH2b expects the
  list `{wv_keep wv_alt wv_x wv_ovl wv_up wv_seq}`: an item that binds another default
  through a variable in `wviewer::install_default_binds` adds its word there. Row GV18
  expects that the marker hook writes no window.
- `tests/run_regression.tcl`: two entries of mine in both lists, before
  `test_no_untitled_litter`.
- The quiz bank: two entries, each before another entry's `startup_quiz::add` line.
- `tests/headless/test_wave_empty_strip_and_undo_1945.tcl` (row TR8) and
  `tests/headless/test_wave_axis_undo_and_follow_1971.tcl` (row YD1): the setup has one more
  command (`wviewer::move_strip 1 0 $tok` before `wviewer::delete_empty_strips`) and the
  sentence says so. If the user rules that a move no longer stores the windows (`rule
  1945`; issue 2221, Open 1), those two rows need another way to make a strip that
  stores.
- `tests/headless/test_wave_overlay_latest_1780.tcl`: two rows of group OV30 turned (their
  sentences and expected lists) and one comment before them. After a merge:
  `/usr/bin/grep -c 'a step of its own since issue 2222\|a step since issue 2222' tests/headless/test_wave_overlay_latest_1780.tcl`
  answers 2. An item that adds an undo step of its own between that suite's `Clear All`
  and those rows moves their count of `u` presses.
- Papers of other issues with a dated sentence of mine: issue 1945 (Limits, ONE
  parenthesis: a delete no longer stores, a split and a move still do; the sentence about
  an emptied strip is HEAD's word for word), issue 2161 (one parenthesis),
  `doc/claude/specs/graph_markers.md` (two notes: `clear_all` folds; the delete's fold
  writes no axis), `doc/claude/TEST_LESSONS.md` (one bullet at the end of its section 4),
  `doc/waveform_viewer_guide.html` (one sentence).
- ANY new caller of `wviewer::clear_all` from code (none today: the key and the menu
  alone) now makes an undo step with it; a plot that clears first would need to say
  whether that is one step or two.

## About my own runs

- **Time**: started 17:16:15, receipt closed 21:22:33 by `date`; with the guard's waits taken
  off, about 72 minutes of the 110.
- **One process tree at a time**, every start behind `sh /home/analog/gbs15/R13/ok_to_run.sh`
  and at `nice -n 15 ionice -c 3`; no build was needed (no C changed; the binary is the
  copy's own, as found). Nothing was killed: every start carried its `timeout` and ended by
  itself. The full regression was not run. Nothing committed.
- **Guard waits: 10440 s** (the lines of `reh/logs/waits.log` and `logs/waits.log`
  added up; the load was at or above 14 from other people's jobs).
- **A probe of mine failed once and was run again**: the keyboard measurement's third door
  ended in `bad window path name .x1.drw` (my probe sent a key release to the Waveforms
  window it had just closed with Ctrl-Q). The probe was repaired and doors 3 to 7 run again
  (`reh/logs/kbd_before2.txt`); the first file's doors 1 and 2 stand.
- **Unrepaired code** was the same binary with `XSCHEM_SHAREDIR` on a folder of links
  (`NA/before_src`), never a second build; the roads in the user's form ran on
  `/home/analog/g12t` itself, read only, with scratch workareas in my folder (`NA/wa`,
  `NA/wab`: one copy of the bench `tb_bandgap` of the tree's own test library).
- **The tree-status lines of the road runs** (`reh/logs/*.txt`) differ between the first and
  the last run of my copy by my own edits only.
- **`/tmp/Xschem.log` and `/tmp/Xschem.log.1` to `.9`** are written on this machine by
  xschem starts, other sessions' among them (their times move while I start nothing);
  the roads in the user's form start without `--nolog`, as the user does. I removed none.
- **I searched the user's kept questions AFTER building N2**, not before (F1). The build
  was taken out by hand (`git show HEAD:src/ase_window.tcl > src/ase_window.tcl`, which is
  a write of one file and no `git checkout`), and `git diff --stat src/ase_window.tcl` is
  empty.
- **A comment of `src/wave_viewer.tcl` was corrected while a suite of the family was
  running** (one band name, `NA2222-C`): the suites that read the source's text
  (`test_wave_grid`) and my two were run again after it (the last lines of the table above).
- The scratch workareas `NA/wa` and `NA/wab` and the folder `NA/before_src` are still
  there for the second reader; they are small and hold no build.
- **Four folders in `/tmp` are from my runs and I did not remove them** (outside my
  folder): `/tmp/xschem_emergencysave_mf13_cSOyjKA8hh`, `..._sxVYhyGnUg`, `..._A5rVR1Y9dD`
  and `..._x8Lyd6K3OH`, 272K or less each. The binary writes one when a run is ended by
  its `timeout` (signal 15), and the four runs of the markers suite each ended so, as that
  suite does before this item (issue 1488).
- **The hold**: the file `HOLD` stood from 18:02:40 to about 20:47 (two whole regressions
  of the other tree). One start of mine waited at the guard all that time (9960 s of the
  figure above) and nothing of mine ran; I wrote rows NA2221-K2 and NA2222-U6, the probes
  `sib.tcl` and `road3.tcl` and papers meanwhile, and ran them when it lifted.

## Gaps I know of

- A strip that lost a waveform and whose Y SOMEBODY HAD MOVED keeps that Y: read in the
  viewer's rule (`wviewer::view_entries`), no row of mine (row NA2221-K2 is the other
  half: a Y nobody moved is fitted to what is left).
- The marker arm of the Delete key (a selected marker) has no row of mine; the delete of a
  marker by number is in `nb.tcl` (line a1) and in `test_wave_markers`.
- Graph > `Delete...` is driven by the command its `OK` runs (`wviewer::delete_items`),
  not through the dialog.
- READ, NOT MEASURED BY ITSELF: the step of a `Clear All` holds the waveforms it took, so
  the rules of the viewer that look through the undo history see them (issue 1780: a run
  stays loaded for the waveforms the history holds, and they come back kept on it). In
  the suite of 1780 an earlier step held the same waveforms already, so its figures did
  not move (two databases before and after); a session whose ONLY trace of an older run is
  the `Clear All`'s step was not driven.
- Mod4 and Mod5 are pressed as state bits of generated keys; which keys of the user's
  keyboard carry them is their X server's map (issue 2222, Open 2, a look).
- ONE LOOK IS OWED and not filed (I do not write the ledger): issue 2222, Open 2, on the
  user's own X server: after one click on a waveform, Ctrl-D with AltGr held over the
  Waveforms window takes nothing away; Ctrl-D alone empties it and `u` brings the strips
  back. Its steps were typed off screen from the first line in the repair pass
  (`reh/sc/look.tcl`); the Windows X server itself was not driven.
- The emptied strip's carried X has no row for the roads that rebuild with nothing
  carried (another result from the results bar, a saved state loaded): "Repair pass".

## Findings

### F1 (HIGH for the round's rule, not a fault of the product): card N2 meets an open question of the user's queue; parked at the first hand-back, TAKEN IN by ruling

**THE LAST STATE (12 December 2026): N2 IS IN THE TREE, as one card taken under the
delegation of 11 December 2026.**

- What was asked: after a run started in the ASE-L window the keyboard is on that window;
  with the pointer on the plot of the Waveforms window, is a key of the viewer handed on
  with no click?
- What was chosen (the card's recommendation, the driver's ruling
  `/home/analog/gbs15/R13/rulings13_NA_n2.md` under the user's words of that evening as
  the driver passed them on; I did not see them myself): yes, from the FRAME of the
  session window. A key typed in a field, a pane or a form of the session window stays
  there. Since the second repair pass only a key a binding of the viewer took is stopped
  on the frame; Tab, F10 and every other key go on to the session window.
- The other option: keys typed in ASE-L stay there, one click in the plot before the
  first key (the code before the card; the sentence the owed rule holds).
- The owed rule `viewer_keys_focus_elsewhere` STAYS OPEN with the user. This card builds
  one answer for the ASE-L window's frame; it does not answer the rule, which was not
  cleared and not touched (I do not write the ledger).
- How it comes out again: `git apply -R /home/analog/gbs15/R13/NA/N2-ready/N2.patch`
  (`ase::ui::viewer_keys` and its one call in `ase::ui::build`, two comments in
  `src/wave_viewer.tcl`), with `tests/headless/test_ase_viewer_keys_2220.tcl` and its two
  registration lines, the tip `ase-run-then-viewer-key-no-click` and the issue file
  2220. The second repair pass's change of `wviewer::key_door`, `wviewer::foreign_key`
  and `wviewer::key_filter` does nothing with the card out (no toplevel carries the tag)
  and can stay or go with it.

What follows is the finding as the first hand-back wrote it, when the card was parked:

`tests/headless/owed.sh show` lists the rule `viewer_keys_focus_elsewhere` (filed 22
November 2026, waiting; `~/.claude/xschem_owed/rule/viewer_keys_focus_elsewhere`): "Batch
2026-11-21 item 03b, decided by the LEAD, not by you: a key typed in a schematic window
while a viewer is the working window and the pointer is in that viewer is the viewer's
...; keys typed in ASE-L, the Calculator or the Signal Browser's search box stay there;
... Confirm or overrule the item as a whole." Card N2 ("the ASE-L window hands a viewer
key on to the Waveforms window under the pointer") reverses that clause for the ASE-L
window. The user took the card under "just go with your recommendation for all"; COMMON.md
points 76 and 86 say a question in the user's queue is not built under a delegation. The
driver's check (`work/kept_check.md`, line N2) names the neighbour `viewer_mirror_state_keys`
and not this entry. I found it by my own search AFTER the build (my fault: the search
comes before the build), and took the build out again.

What I searched: `owed.sh show` (read only), the file names of `~/.claude/xschem_owed/rule/`
for view, key, clear, undo, delete, wave, focus; `/usr/bin/grep -rln` under
`doc/claude/issues` for `viewer_mirror_state_keys`, `Clear All`, `delete_items`; issues
0171, 0176, 1945, 2121, 2122, 2161 (their Open lists); the receipt of item 03b
(`doc/claude/overnight_batch_2026_11_21/receipts/03b_viewer-keys-with-focus-elsewhere.md`).
Nothing found for N3 or N4.

What is ready if the answer is "build": `N2-ready/N2.patch` (`git apply --check` passes on
this tree), `N2-ready/test_ase_viewer_keys_2220.tcl` (13 checks; all green on the display
arm and with the session log on, 2 on `--nogui`; on Before 6 red: A2, K1, K3, K4, K5, K7),
`N2-ready/quiz_question.tcl`, the issue file `N2-ready/2220-*.md`, and two registration
lines (`"headless/test_ase_viewer_keys_2220" \` before `test_no_untitled_litter` in both
lists). The suite registers a stand-in simulator and calls `test_sim_registry_isolate`.

THE MEASUREMENT the driver ruled (the user's form, 1366x768, openbox, `tb_bandgap`,
Session > `Load State`, runs of 12 to 16 s; `reh/logs/kbd_before.txt`, `kbd_before2.txt`
on `/home/analog/g12t`, `kbd_after.txt` with the patch in):

| the run was started with | the keyboard after the run | a viewer key, pointer onto the plot, no click: Before | with the patch |
|---|---|---|---|
| the strip's `N&>`, the Waveforms window there (after `Load State`) | `.ase4`, the session window's toplevel | goes to `.ase4`: nothing | Ctrl-G switches the grid; Alt-Shift-D says its sentence |
| Simulation > `Netlist and Run`, the window there | `.ase4` | nothing | answers |
| `N&>`, the run BRINGS the Waveforms window up (it was closed with Ctrl-Q) | `.ase4` (the Waveforms window in front; the keyboard given back, issue 2121) | nothing | answers |
| the run key Ctrl+Alt+Shift+R on the sheet | `.drw`; it goes to the plot when the pointer does | answers | not run (not changed) |
| Tools > `Netlist and Run (ASE-L)` of the schematic window | `.drw`, the same | answers | not run |
| `N&>` after a click on a row of the Outputs pane | `.ase4.body.outs.tv`, the pane | goes to the pane: nothing | nothing (the patch is the toplevel alone) |
| the keyboard in the `Temp` entry, pointer on the plot, the key `g` | (no run) | the entry holds `g27` | the entry holds `g27` |

After `Load State` alone the keyboard is on the Waveforms window's toplevel (`.x1`), as the
rehearsal's F2 says; a click on the session window (made here as a raise and the keyboard
to the widget of it that had it last, because a generated click does not reach the window
manager) puts it on `.ase4`. So the card's "Today" is right for every run started in the
session window, the first one included, and "the rehearsal's F2" is the state before that
click.

### F2 (MEDIUM, older, siblings with the same cause, not cured): seven more commands fix the window of every strip

(REPAIR PASS, ruling 2: lines s2, the marker, and s8, `Delete Empty Strips`, are cured;
the moves and the split, s3 to s7, are left: the user's by name under `rule 1945`.)

Measured with `NA/sib.tcl` (`logs/sib_before.log`, `logs/sib_after.log`; the two logs differ
in the delete's lines alone): four automatic strips, ONE command, then a run twice as long
and twice as high read with Ctrl-R. With nothing done (the control) every strip shows
0 to 2e-08 and 0 to 2. After each of these every strip stores X `0 1e-08` and Y `0 1`
and the new run is drawn cut off there, on the code before this item and after it alike:

| line | the command | what it runs |
|---|---|---|
| s2 | a marker placed (the engine's `xschem graph_marker add_at`) | the hook `wviewer::marker_changed` |
| s3 | a strip moved | `wviewer::move_strip` |
| s4, s5 | a waveform moved to another strip | `wviewer::move_trace`, `wviewer::move_traces` |
| s6 | a waveform moved to a new strip | `wviewer::move_trace_to_new_strip` (the new strip stores its X alone) |
| s7 | Graph > `Split Strip` | `wviewer::split_strip` (the same) |
| s8 | Graph > `Delete Empty Strips` | `wviewer::delete_empty_strips` |

The cause is the delete's old one: the full fold, `wviewer::capture_live_graph_state` (the
list `gx_pre` of `tests/headless/test_wave_grid.tcl` names six of them). Not cured: the
card names the delete (COMMON.md point 94), and issue 1945's Limits say on purpose that a
split and a move store the window they show. Issue 2221, Open 1. Size of the cure: the
delete's four lines in each proc and one row of `gx_pre` turned per proc;
`wviewer::marker_changed` needs the fold with the markers and without the ranges.

### F3 (LOW, mine, repaired): two rows of a first cut expected the wrong picture

See "Rows" above; repaired before the last runs.

## Decisions that are the user's

OPEN:

1. **N2 / issue 2220, yours by name** (the owed rule `viewer_keys_focus_elsewhere`): with
   the keyboard on the ASE-L window after a run and the pointer on the plot, is a viewer
   key handed on? Options that entry holds: keys typed in ASE-L stay there (today); or the
   card's: the session window hands the key on, as the schematic window does (parked,
   ready). If it is built, a second question follows: with the keyboard in a PANE of the
   session window (a row clicked before the run: measured, the keyboard is in the pane
   after the run) the patch hands nothing on; hand on from the panes too, and then a
   Delete typed for a row while the pointer rests over the Waveforms window is the
   viewer's.
   THE LAST STATE (12 December 2026): the card was TAKEN IN under the delegation of 11
   December (finding F1, `## N2 taken in`); the owed rule stays open with the user, and
   the second question (the panes) is issue 2220's Open 1.
2. **Issue 2221, Open 1** (F2): the commands that still fix every strip's window: a strip
   or a waveform moved, a split (each measured; the table is in issue 2221, Open 1): leave,
   or give them the delete's way. Issue 1945's Limits record the present way for a split
   and a move, and `rule 1945` is open: yours by name. (`Delete Empty Strips` and a marker
   placed were built in the repair pass, ruling 2.)
3. **Issue 2222, Open 1**: Ctrl-D with Mod3 is still `Clear All` (it has an undo step now).
3a. **Issue 2221, Open 2** (the second repair pass, ruling 2; the closing read's F9): a
   window set by hand does not survive the results bar or `Save State` and `Load State`,
   and a marker, the key `e` or a delete no longer store it by a side effect. Leave (the
   driver's recommendation), or `Save State` holds the windows on screen always.
3b. **Issue 2221, Open 3** (ruling 6; F4): a box, a wheel step or a pan in a strip that
   holds no waveform. Leave, or it acts through the first strip of its sub-window that
   holds one (the driver's recommendation, for the third batch).

CONFIRM (choices I had to make to build):

4. A strip that lost one of its waveforms, and whose Y nobody moved, is fitted to the
   waveforms left (the viewer's rule for a strip whose waveforms changed). What a designer
   sees, measured by the second reader (its rows `C3.1`, `C3.k`): with X set by hand to
   2 ns .. 5 ns on every strip, the strip that loses one of two waveforms goes from Y
   0 .. 1 to 0.5 .. 0.8, fitted over the zoomed X, while its neighbours on the same X stay
   on 0 .. 1 (before this issue it stayed on 0 .. 1 too). Zoomed by a box, or in Y alone,
   the strip keeps both numbers exactly, through `u`, `U` and a longer run. The other
   way: keep the numbers it showed without storing them, which no command of the viewer
   does.
5. `Clear All` on a window that already is one empty strip makes no undo step.
6. Mod4 and Mod5 are bound away with the same three forms the first batch used for Alt
   (the lower-case letter as typed: plain, and with Caps Lock in both keysyms). (The first
   hand-back left Ctrl-Shift-D, `Clear SubWin`, with Mod4 or Mod5 as it was; the repair
   pass, ruling 4, binds the capital away too.)
7. One sentence added to the guide (`doc/waveform_viewer_guide.html`, "Clear All is not
   close and reopen"): "It is one undo step: u gives the strips back as they stood."
8. WITHDRAWN IN THE REPAIR PASS (ruling 1: a question the user kept is not answered by a
   build; the strip a delete empties goes on showing what it showed, and issue 1945's
   Limits sentence stands word for word). As first handed back:
   A strip a delete emptied shows the window of an empty strip (as one made by `Add Graph`
   does) and a waveform plotted into it is fitted; it no longer stays on the window of the
   waveform that left. It follows from the card (that window was one the delete stored) and
   it meets issue 1945, Open 5 ("a strip in `dB` or `deg` emptied and filled again by a
   plot is fitted in Y; the alternative: it keeps the Y window of the traces that left"),
   which the user has not answered there for a strip without a unit. The other way: the
   delete stores the window of the one strip it empties, and that strip alone is held.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify13_NA1.md`: 1 HIGH made by the
item, 2 MEDIUM, 5 LOW) under the rulings `/home/analog/gbs15/R13/rulings13_NA.md`. Started
22:20:00 on 11 December 2026 by `date`; closed 23:25:17. Nothing committed; no C changed,
so no build; every start behind the guard, niced, one process tree at a time, each with its
`timeout`; nothing killed. The reader's folder `/home/analog/gbs15/R13/NAv/` was read and
copied from, never written (its probes run from copies in `NA/rv/`).

### Each ruling

| ruling | finding | built | what |
|---|---|---|---|
| 1 | F1 HIGH | YES, with one departure that is the driver's (below) | the strip a delete empties goes on showing the X and Y it showed; issue 1945's Limits sentence is HEAD's word for word again; confirm card 8 withdrawn |
| 2a | F3 | YES | `wviewer::delete_empty_strips` (the key `e`) takes the delete's fold |
| 2b | F3 | YES, the bound was NOT hit | `wviewer::marker_changed` (the key `m`): 5 lines of code differ from the hand-back; the markers are kept, no window stored |
| 2, the rest | F3 | NOT built, as ruled | `wviewer::move_strip`, `move_trace`, `move_traces`, `move_trace_to_new_strip`, `split_strip`: one open card, issue 2221 Open 1, with the reader's table (the user's by name under `rule 1945`) |
| 3 | F2 | papers only, as ruled | N4 stays; issue 2222's Limits say the reader's figures and whose choice it is; the two sentences for the page are below |
| 4 | F4 | YES | Ctrl-Shift-D with Mod4 or Mod5 held takes nothing away, with and without Caps Lock; Mod3 stays (Open 1) |
| 5 | F5 | YES | the owed look written again (issue 2222 Open 2 and "The look that is owed" above) and typed again from its first line at 1366x768 |
| 6 | F6 | YES | confirm card 4 says the reader's measure |
| 7, F8 | F7, F8 | YES | rows and papers, below |
| 8 | N2 | stays OUT | nothing of it in the copy; `NA/N2-ready/` untouched; `git apply --check NA/N2-ready/N2.patch` still passes |

### Ruling 1: how, and the departure

`wviewer::delete_items` now asks `wviewer::emptied_by_delete` which strips held a waveform
before and none after, and for those strips alone:

- **X is CARRIED, not stored**: `wviewer::emptied_carry_x` wraps the argument of the one
  rebuild and gives the emptied strip an entry of the carried view with the X its rect
  showed and blank `left` ends, so that the next `wviewer::view_take` counts it as moved
  and carries it on. It is skipped where the model as drawn (Shared X included) already
  says an X. The model's `x1`, `x2` of every strip stay as they were (row NA2221-D1 reads
  them: blank).
- **Y is STORED in that one strip** (`wviewer::emptied_hold_y`, only where the model holds
  no Y end). THIS DEPARTS FROM THE RULING'S LETTER ("carried ... NOT stored") AND IS THE
  DRIVER'S TO CONFIRM OR TURN. Why: carried alone, a waveform plotted into the emptied
  strip was fitted in Y (the reader's `D1.z2`: 0.25 to 0.45 where the code before shows 0
  to 1), which is the very thing issue 1945's Limits sentence says does not happen ("A
  strip without a unit keeps that window, as before. Open 5") and would answer the user's
  open question by a build. A stored Y is handed to no other strip (Shared X is about X),
  so the reason the ruling gives against storing does not reach it. Row NA2221-D4 holds
  it; the other way is to delete the call of `wviewer::emptied_hold_y` (one line) and
  turn that row.
- **Two more places had to change, both under Shared X**, found by rows that were red on
  a first cut of this pass: the Shared X tick (`wviewer::sharedx_toggle`) and `u` / `U`
  (`wviewer::state_apply`) hand the first strip's X to the others through
  `wviewer::sharedx_keep`, which takes away the X a strip carried when the first strip
  names none; the emptied strip then came up on the window of an empty strip, and a box
  drawn in it sent every strip there (F1's road again). Both now pass the answer through
  the pure `wviewer::empty_keeps_x` (a strip with NO waveform keeps the X its own entry
  carried). `wviewer::sharedx_keep` itself and its pure rows are untouched. The third
  caller, the Axes form (`wviewer::axes_write`, item V's ground), was measured and needs
  nothing (row NA2221-D8 was green before the wrap).

What still differs from the code before the item for an emptied strip, and is not built:

- Carried lasts as long as the rebuilds carry the view. By the code a rebuild that
  carries nothing puts the emptied strip on the window of an empty strip: another result
  shown from the results bar (`wviewer::display_raw`, `wviewer::rawbar_load`), a saved
  state loaded (`wviewer::restore`). The reader's probe calls the rebuild directly (its
  rows `D1.3` to `D1.7`, `D0.3` to `D0.7`): those rows still differ from Before for that
  reason and no other. No row of mine holds these roads. Issue 2221, Limits.
- Under Shared X, a strip made by `Add Graph` AFTER a delete used to take the first
  strip's window (the delete had stored it there); it now comes up as an added strip does
  when no delete came before (the reader's row `Sf.1`). Issue 2221, Limits.
- `u` of a marker after a longer run was read puts X back where the step held it and fits
  Y over it (the reader's row `R.4`: X as before the item, Y fitted). It is the rule every
  step of the viewer follows since issue 2085.

### Ruling 3: the two sentences for the page of rule 1780

> Since issue 2222 a `Clear All` is an undo step, and like every other step it keeps the
> results its waveforms came from loaded: on Run, plot, `Clear All`, a newer run, plot,
> two results are loaded where one was (up to three with five runs), and `u` pressed twice
> shows the cleared strips again, kept on the older run, each legend name ending in that
> run's time.
>
> Whichever way you rule on whether the undo history may keep an older run loaded applies
> to this step as to the others; nothing of rule 1780 was built or changed by it.

### Ruling 4: the keys

In `wviewer::install_default_binds`, inside the `if` of Ctrl-Shift-D's default and BEFORE
the loop that binds the editor's dimming chord: for each of Mod4 and Mod5 five sequences
(the capital with Shift, the lower-case keysym with Shift, the two Caps Lock forms, the
bare capital) bound to `{continue}` through the variable `wv_up`. The order matters: of
two sequences that name as many modifiers Tk runs the one bound later, so Ctrl-Alt-Shift-D
with Mod4 or Mod5 held as well is still the dimming's (row NA2222-D5, by the product's own
matcher `wviewer::tag_key_seq` on the live tag).

The reader's `p2.tcl` again on the repaired code (`NA/rv/p2_repaired.log`): of its 352
lines 12 differ from the hand-back, and they are the capital D with Ctrl and Mod4 or Mod5
on both roads (states 69, 70, 86, 133, 134, 150): the strips stay and no step is made.
The other 340 lines are the hand-back's to the letter, Alt-Shift-D among them.

The tip `wv-clear-all-undo` now says "with Alt held, or with the X server's Mod4 or Mod5
modifier held (which keys carry those is the keyboard map's)"; its proof quotes the two
lines the rows pin.

### Rows, and how each was seen red

Three codes: **handed** is the copy's `src/` with `wave_viewer.tcl` as handed back at
21:23 (`NA/handed_src`, by `XSCHEM_SHAREDIR`); **first cut** is this pass before a repair
of its own; **after** is the copy as it stands.

| suite | on handed | rows red there | after |
|---|---|---|---|
| `test_wave_delete_keeps_windows_2221` (display) | 16 FAILED (25 passed) | D1, D2, D3, D3b, D3c, D4, D6, D7, D7b, D8, R (twice), R3, E1, M1, M3 | ALL PASS (41 checks) |
| `test_wave_clear_all_undo_2222` (display) | 3 FAILED (24 passed) | D1 (twice), D3 | ALL PASS (27 checks) |

- **NA2221-D** (ruling 1, row a and more): D1 the emptied strip shows what it showed, X
  not stored; D2 a right-button box drawn in it: every strip inside the data's range; D3
  after Ctrl-G twice and the Shared X tick; D3b a box then; D3c a second tab and back; D4
  a waveform plotted into it keeps the Y of the one that left; D5 `u`; D6 the longer run;
  D7 Shared X on, a box in it, `u`; D7b a second box; D8 Graph > `Axes...` on another
  strip. Red on a first cut of this pass: D3 (the tick) and D7, D7b (`u`): the two wraps
  above (`NA/logs/test_wave_delete_keeps_windows_2221.gui.firstcut.log`: 2 FAILED, 39
  passed, before the wrap in `wviewer::state_apply`). D5 is a guard (green on every
  code); D8 is red on the hand-back for the delete's own reason and was green on the
  first cut, which is why the Axes form's line is not changed.
- **NA2221-R** (ruling 1, row b): Shared X on, the FIRST strip emptied, then a waveform
  moved between two other strips, a strip moved (one row each by a loop), R3 a marker and
  a rebuild, then the longer run.
- **NA2221-E** (ruling 2a): E1 the key `e` after a delete that left an empty strip, then
  the longer run drawn whole; E2 a zoomed strip, a strip added, `e`, `u` (a guard).
- **NA2221-M** (ruling 2b): M1 a marker placed stores no window and the longer run is
  drawn whole; M2 `u` (a guard); M3 a zoom, a marker, two rebuilds, `u`.
- **NA2221-A3, A4**: the lines of the two procs, by text.
- **NA2222-D** (ruling 4): D1 the capital's six forms for Mod4 and for Mod5 on the plot;
  D2 Ctrl-Shift-D itself is still `Clear SubWin`; D3 the user's road (the keyboard left in
  the schematic window), twelve presses; D4; D5 the dimming chord. D2, D4 and D5 are
  guards. NA2222-A3b: the five forms by text.

Rows turned in another suite, `tests/headless/test_wave_grid.tcl`: `delete_empty_strips`
moved from the list `gx_pre` to `gx_must` (rows GX1, GX3, GZP20 follow the lists); **GH2b**
(a sixth variable, `wv_up`, and two lines of the Mod loop); **GV18** (the marker hook: "the
model takes NO window").

And one row of `tests/headless/test_wave_empty_strip_and_undo_1945.tcl`, **TR8**, by its
SETUP and its sentence, not by what it expects: the row is about a strip that stores the
windows it shows, and it made that strip with `Add Graph` and `Delete Empty Strips`, which
no longer stores (ruling 2a; the row went red on the first whole run of this pass: 1
FAILED, 69 passed, `{{a a a a}}` where `{{F F F F}}` is expected). The empty strip is now
moved to the first place before it is deleted (a move still stores: issue 1945's Limits),
so the row stands on the state it was written for and expects what it expected. It is a
suite of an issue with an open `rule` in the user's queue: no choice of that rule is
built or changed by the turn.

The same for **YD1** of `tests/headless/test_wave_axis_undo_and_follow_1971.tcl` ("a box
zoom that Add Graph and Delete Empty Strips left STORED in the strip"; red on the first
whole run: 1 FAILED, 67 passed, the same two lists): the same one command added to its
setup, its expectation untouched. What both rows show a designer: a box zoom followed by
`Add Graph` and `Delete Empty Strips` no longer leaves the zoom STORED in the strip (it
is still shown, carried), so the two older defects those rows guard are now reached
through a move or a split alone. No other suite's row was turned in this pass.

### What I ran in this pass (the final code; one line a run, `NA/logs/summary.txt`)

| started | suite | arm | code | verdict | result |
|---|---|---|---|---|---|
| 22:50:04 | `test_wave_delete_keeps_windows_2221` | display | after | PASS | ALL PASS (41 checks) |
| 22:50:14 | `test_wave_clear_all_undo_2222` | display | after | PASS | ALL PASS (27 checks) |
| 22:50:32 | `test_wave_grid` | display | after | PASS | ALL PASS (782 checks) |
| 22:50:44 | `test_wave_delete_keeps_windows_2221` | display | handed | FAIL | 16 FAILED (25 passed) |
| 22:50:53 | `test_wave_clear_all_undo_2222` | display | handed | FAIL | 3 FAILED (24 passed) |
| 22:51:11 | `test_wave_delete_keeps_windows_2221` | --nogui | after | PASS | ALL PASS (4 checks) |
| 22:51:12 | `test_wave_delete_keeps_windows_2221` | --logdir | after | PASS | ALL PASS (43 checks) |
| 22:51:24 | `test_wave_clear_all_undo_2222` | --nogui | after | PASS | ALL PASS (5 checks) |
| 22:51:25 | `test_wave_clear_all_undo_2222` | --logdir | after | PASS | ALL PASS (29 checks) |
| 22:51:43 | `test_wave_grid` | --logdir | after | PASS | ALL PASS (782 checks) |
| 22:51:56 | `test_wave_grid` | --nogui | after | PASS | ALL PASS (525 checks) |
| 22:52:00 | `test_wave_add_graph_undo` | display | after | PASS | ALL PASS (32 checks) |
| 22:52:02 | `test_wave_overlay_latest_1780` | display | after | PASS | ALL PASS (801 checks) |
| 22:53:32 | `test_wave_keep_selected_2161` | display | after | PASS | ALL PASS (84 checks) |
| 22:53:53 | `test_wave_clear_all` | display | after | PASS | ALL PASS (76 checks) |
| 22:53:56 | `test_wave_empty_strip_and_undo_1945` | display | after | FAIL | 1 FAILED (69 passed) |
| 22:55:20 | `test_wave_undo_view_1781` | display | after | PASS | ALL PASS (50 checks) |
| 22:55:25 | `test_wave_undo_follows_view_2085` | display | after | PASS | ALL PASS (33 checks) |
| 22:55:31 | `test_wave_axes_form_strip_2142` | display | after | PASS | ALL PASS (64 checks) |
| 22:55:46 | `test_wave_wheel_two_scales_2187` | display | after | PASS | ALL PASS (165 checks) |
| 22:56:58 | `test_wave_zoom_other_scale_2141` | display | after | PASS | ALL PASS (72 checks) |
| 22:57:04 | `test_wave_subwindows` | display | after | PASS | ALL PASS (610 checks) |
| 22:57:44 | `test_wave_tabs` | display | after | PASS | ALL PASS (174 checks) |
| 22:57:46 | `test_wave_empty_strips` | display | after | PASS | ALL PASS (98 checks) |
| 22:57:48 | `test_wave_trace_menu` | display | after | PASS | ALL PASS (407 checks) |
| 22:57:53 | `test_wave_modes` | display | after | PASS | ALL PASS (489 checks) |
| 22:57:55 | `test_wave_hilight` | display | after | PASS | ALL PASS (196 checks) |
| 22:57:57 | `test_wave_reload_1766` | display | after | PASS | ALL PASS (43 checks) |
| 22:57:58 | `test_wave_wheel_axis_1910` | display | after | PASS | ALL PASS (137 checks) |
| 22:58:12 | `test_wave_viewer` | display | after | PASS | ALL PASS (535 checks) |
| 22:58:45 | `test_wave_axes_dialog_1927` | display | after | PASS | ALL PASS (221 checks) |
| 22:59:01 | `test_selection_dim_1769` | display | after | PASS | ALL PASS (92 checks) |
| 22:59:14 | `test_ase_plot_outputs` | display | after | PASS | ALL PASS (295 checks) |
| 23:01:54 | `test_ase_replace_keeps_1765` | display | after | PASS | ALL PASS (274 checks) |
| 23:02:16 | `test_wave_expr_reattach_1734` | display | after | PASS | ALL PASS (76 checks) |
| 23:03:36 | `test_startup_quiz` | --nogui | after | PASS | ALL PASS (683 checks) |
| 23:03:49 | `test_startup_quiz` | display | after | PASS | ALL PASS (768 checks) |
| 23:04:31 | `test_startup_quiz` | --logdir | after | PASS | ALL PASS (768 checks) |
| 23:05:11 | `test_issue_stamp` | --nogui | after | PASS | ALL PASS (102 checks) |
| 23:05:24 | `test_home_isolation` | --nogui | after | PASS | ALL PASS (123 checks) |
| 23:06:20 | `test_registered_banner_1626` | --nogui | after | PASS | ALL PASS (10 checks) |
| 23:07:12 | `test_no_untitled_litter` | display | after | PASS | ALL PASS (21 checks) |
| 23:07:21 | `test_wave_keep_selected_2161` | --logdir | after | PASS | ALL PASS (90 checks) |
| 23:07:43 | `test_wave_overlay_latest_1780` | --logdir | after | PASS | ALL PASS (801 checks) |
| 23:08:49 | `test_wave_viewer` | --logdir | after | PASS | ALL PASS (538 checks) |
| 23:09:23 | `test_calc_plot` | display | after | PASS | ALL PASS (133 checks) |
| 23:09:26 | `test_cmdmode_0201` | display | after | PASS | ALL PASS (125 checks) |
| 23:09:27 | `test_wave_sigbrowser` | display | after | PASS | ALL PASS (373 checks) |
| 23:09:30 | `test_wave_sigbrowser_keys` | display | after | PASS | ALL PASS (49 checks) |
| 23:09:33 | `test_wave_sigbrowser_i11` | display | after | PASS | ALL PASS (74 checks) |
| 23:09:34 | `test_wave_sigbrowser_i12` | display | after | PASS | ALL PASS (126 checks) |
| 23:09:36 | `test_wave_sigbrowser_digital` | display | after | PASS | ALL PASS (82 checks) |
| 23:09:37 | `test_menu_keys_follow_table_2003` | display | after | PASS | ALL PASS (54 checks) |
| 23:09:38 | `test_run_keyboard_stays_2121` | display | after | PASS | ALL PASS (32 checks) |
| 23:11:17 | `test_run_from_session_keeps_windows_2122` | display | after | PASS | ALL PASS (10 checks) |
| 23:12:48 | `test_wave_fit_zoom_undo_1922` | display | after | PASS | ALL PASS (161 checks) |
| 23:15:03 | `test_wave_empty_strip_and_undo_1945` | display | after | PASS | ALL PASS (70 checks) |
| 23:16:05 | `test_wave_empty_strip_and_undo_1945` | display | handed | PASS | ALL PASS (70 checks) |
| 23:17:10 | `test_wave_empty_strip_and_undo_1945` | --nogui | after | PASS | ALL PASS (29 checks) |
| 23:17:11 | `test_wave_empty_strip_and_undo_1945` | --logdir | after | PASS | ALL PASS (70 checks) |
| 23:18:14 | `test_wave_sharedx_user_strip_2082` | display | after | PASS | ALL PASS (34 checks) |
| 23:18:17 | `test_phase_own_strip_2022` | display | after | PASS | ALL PASS (48 checks) |
| 23:18:27 | `test_unit_own_strip_2071` | display | after | PASS | ALL PASS (43 checks) |
| 23:18:34 | `test_wave_split_keeps_axis_kind_1942` | display | after | PASS | ALL PASS (79 checks) |
| 23:18:59 | `test_wave_split_strip` | display | after | PASS | ALL PASS (223 checks) |
| 23:19:01 | `test_append_plot_undo_2072` | display | after | PASS | ALL PASS (29 checks) |
| 23:19:06 | `test_wave_axis_undo_and_follow_1971` | display | after | FAIL | 1 FAILED (67 passed) |
| 23:19:12 | `test_wave_snap` | display | after | PASS | ALL PASS (106 checks) |
| 23:19:14 | `test_calc_wave_dest` | display | after | PASS | ALL PASS (125 checks) |
| 23:19:15 | `test_divis_zero_1628` | display | after | PASS | ALL PASS (142 checks) |
| 23:19:24 | `test_ev_precision_bound_1606` | display | after | PASS | ALL PASS (68 checks) |
| 23:19:34 | `test_node_token_split` | display | after | PASS | ALL PASS (174 checks) |
| 23:19:35 | `test_create_instance` | display | after | PASS | ALL PASS |
| 23:19:37 | `test_pristine_untitled_viewer_0172` | display | after | PASS | ALL PASS (41 checks) |
| 23:24:44 | `test_wave_axis_undo_and_follow_1971` | display | after | PASS | ALL PASS (68 checks) |
| 23:24:49 | `test_wave_axis_undo_and_follow_1971` | display | handed | PASS | ALL PASS (68 checks) |
| 23:24:54 | `test_wave_axis_undo_and_follow_1971` | --nogui | after | PASS | ALL PASS (30 checks) |
| 23:24:54 | `test_wave_axis_undo_and_follow_1971` | --logdir | after | PASS | ALL PASS (68 checks) |

(`handed` is the hand-back's viewer source under the same binary; every other line is the
copy as it stands. The two FAILs on `after`, `test_wave_empty_strip_and_undo_1945` at
22:53:56 and `test_wave_axis_undo_and_follow_1971` at 23:19:06, are rows TR8 and YD1
before their setups were turned; the four lines of each suite further down are after
it, the hand-back's among them (green there too: the turned rows hold on both codes).
The times are each run's start.)

Runs: 78 ; not PASS among the runs of the final code: 2.
Before this table the pass ran its two suites and the fence on the hand-back and on a
first cut, and began the same lists (`NA/logs/summary.txt`, the lines of this evening
above the mark "chain10 starts"); that chain was stopped with TaskStop when the reader's
row `D1.e2` showed one more place to wrap, and everything was run again from the start.

### The reader's probes on the repaired code

`NA/rv.sh` runs a copy of the reader's probe (paths to `NAv/` rewritten to `NA/rv/`);
`NA/rv/cmp.py` compares what each strip DRAWS line by line (the stored fields set aside,
since storing nothing is the item's purpose).

- **`p2.tcl`** (the keys; 352 lines): 12 lines differ from the hand-back, the capital D with
  Ctrl and Mod4 or Mod5 on both roads (ruling 4); the other 340 are the hand-back's.
- **`p1.tcl`** (80 lines; 56 draw as the code before the item). The 24 that differ:
  `B0.4`, `B1.4`, `C1.3`, `C2.3`, `C3.3`, `E.3` (the longer run drawn whole: the item);
  `C3.1`, `C3.k` (confirm card 4: fitted in Y over the X set by hand); `H.2` to `H.7`,
  `J.1` (the `Clear All` step; in `H.7` the strips with a marker are no longer held on a
  stored window, ruling 2b, so the zoomed strips are fitted in Y over their X at the
  longer run); `D1.3` to `D1.7` and `D0.3` to `D0.7` (after the probe calls the rebuild
  directly with nothing carried: the limit named above). `D1.e1`, `D0.e1` (a box in the
  emptied strip), `D1.e2`, `D0.e2` (`u` after it), `D1.z2`, `D0.z2` (a waveform plotted
  into it) and `D1.1`, `D1.2` draw as before the item.
- **`p4.tcl`** at 1366x768 (23 lines): `Sd.1` (Shared X, the first strip emptied, the
  longer run: the emptied strip on its window as before, the three others show the run
  whole) and `Sf.1` (the strip `Add Graph` makes after it: the limit named above); the
  other differing lines are the names of the pictures.
- **`p5.tcl`** at 1366x768 (28 lines): `R.1`, `R.2`, `R.5`, `R.6`, `R.8` draw as before the
  item (a marker, Ctrl-G, a waveform moved, `Delete Empty Strips`, a strip moved, each
  with the first strip emptied under Shared X); `R.3` and `R.7` show the longer run whole
  where the code before held every strip (rulings 2b and 2a); `R.4` is the `u` named
  above.

### The look, typed again (ruling 5)

`NA/reh/sc/look.tcl` types issue 2222's Open 2 from its first line in the user's form
(`./sky130A/run.sh ... --norecent` in the scratch workarea `NA/wa`, 1366x768, openbox):
Tools > `Launch ASE-L`, Session > `Load State`, `ngspice_state1`, Simulation > `Netlist
and Run`, ONE click on a waveform in the plot, then the keys. Log
`NA/reh/logs/look_repaired.txt`:

| step | what the log says |
|---|---|
| 1, 2 | the start line; Tools > `Launch ASE-L`; `Load State`, `ngspice_state1`; `Netlist and Run`: `Status: Ready` after 17.8 s; 7 strips; the keyboard on the ASE-L window, the pointer over the plot |
| 3 | one click on a waveform of strip 2: selected; the keyboard on the Waveforms window |
| 4 | AltGr held, Ctrl-D (state 132): no command, 7 strips, no step. Also typed: the Windows key (state 68), Caps Lock with AltGr and the D key (state 134), AltGr with Ctrl-Shift-D (state 133): no command each |
| 5 | Ctrl-D alone: `wviewer::clear_all_at`, 1 strip, one step |
| 6 | `u`: 7 strips; `U`: 1 strip; `u`: 7 strips |

`exit=0`, 0 probe errors, no file left in the workarea, the tree's status the same before
and after. The Tip of the day came up at the start and was closed with its Close, as a
user's first start does.

The reader's road in the user's form again (`NA/reh/sc/roadv.tcl`, a copy of the reader's
with its pictures sent to `NA/reh/logs/`; log `NA/reh/logs/roadv_repaired.txt`):

| the reader's step | what every strip shows |
|---|---|
| 5: the FIRST strip's waveform deleted (the Delete key) | X 0 to 0.0002 in all seven; the emptied strip on Y 27 to 28 as it stood; the model holds that Y in that one strip and no X anywhere |
| 6: Graph > `Shared X Axis` ticked, the key `m` in strip 3, Ctrl-G twice | X 0 to 0.0002 in all seven (the hand-back: every strip on 0 to 1e-05) |
| 7: `u`; a right-button box in the emptied first strip; `u` | 0 to 0.0002; then the box's place, 6.659e-05 to 0.0001333, in all seven, inside the data; then 0 to 0.0002 again |

The window of an empty strip (0 to 1e-05) appears on no line of the log. Pictures:
`NA/reh/logs/pic_first_emptied_roadv_repaired.png`, `pic_marker_grid_roadv_repaired.png`,
`pic_box_in_emptied_roadv_repaired.png`. `exit=0`, 0 probe errors.

### The family (F7)

The ten suites the reader found by grep and the first receipt did not name:

`test_calc_plot`, `test_cmdmode_0201`, `test_wave_sigbrowser`, `test_wave_sigbrowser_keys`,
`test_wave_sigbrowser_i11`, `test_wave_sigbrowser_i12`, `test_wave_sigbrowser_digital`,
`test_menu_keys_follow_table_2003` (registered), `test_create_instance` and
`test_pristine_untitled_viewer_0172` (not registered). All ten were run on the display arm
on the final code; their lines are in the table above.

Suites this pass reaches and the first receipt did not run, found by grep for
`delete_empty_strips`, the marker hook and Shared X in `tests/headless/test_*.tcl`:
`test_wave_sharedx_user_strip_2082`, `test_phase_own_strip_2022`, `test_unit_own_strip_2071`,
`test_wave_split_keeps_axis_kind_1942`, `test_wave_split_strip`, `test_append_plot_undo_2072`,
`test_wave_axis_undo_and_follow_1971`, `test_wave_snap`, `test_calc_wave_dest`,
`test_divis_zero_1628`, `test_ev_precision_bound_1606`, `test_node_token_split`: in the
table above too. `test_wave_markers` (not registered; it times out under `run_suites.sh`,
issue 1488) was started directly, ended by its own `timeout 300`, and its rows compared
with the hand-back's (`NA/probes6.sh`): it ended at the same place (exit 124 at 300 s, 548 lines), with 497 rows, 30 of them red, and the list of rows, green and red, is the hand-back's line for line (`NA/logs/markers_rows_repaired.txt` against `NA/logs/markers_rows_after.txt`; two labels differ by the three characters `(s)`, which the first build's extraction had cut out of them, and with them cut the `diff` is empty). The 30 red rows are the ones the first receipt names as red before the item.

### Time and waits

Started 22:20:00, closed 23:25:17 by `date`: inside the 80 minutes. Guard waits in this
pass: 120 s (one line added to `NA/logs/waits.log`; its other three lines and the one of
`NA/reh/logs/waits.log` are the first build's). One background chain of mine was stopped with TaskStop
(above); nothing else was stopped and nothing was killed. No source or suite file was
edited while a suite that reads it was running: the edits made while a chain ran (the
expected spelling of row NA2222-D5 during the first chain; the setups of rows TR8 and
YD1 and papers during the second and third) were to files whose own runs had ended and whose readers had not
started, and each suite among them was run after its edit.

## N2 taken in

After the repair pass, by the driver's rulings `/home/analog/gbs15/R13/rulings13_NA_n2.md`
(written 23:28 on 11 December 2026). Started 23:46:34 by `date`, closed 00:02:30; 30
minutes allowed. Nothing committed. Nothing else of the repair pass was changed.

**Taken on 11 December 2026 under the user's words of 23:09 as the driver passed them on
("keep following your recommendation on any decision point, but, be sure to capture (so
I can overrule if needed) those in a web-artifact"); it is a card of the round's page of
decisions and can be overruled there. It comes out again with
`git apply -R /home/analog/gbs15/R13/NA/N2-ready/N2.patch`, the suite
`tests/headless/test_ase_viewer_keys_2220.tcl` and its two registration lines, the tip
`ase-run-then-viewer-key-no-click` and the issue file 2220.** I did not see the user's
messages myself: the words are the rulings file's. The owed rule
`viewer_keys_focus_elsewhere` is NOT cleared and was not touched (I do not write the
ledger); finding F1 above says what that entry asks.

### What went in

- `git apply --check` and `git apply` of `NA/N2-ready/N2.patch` on the repair pass's code:
  CLEAN, nothing had to move (`src/ase_window.tcl` 28 lines added: `ase::ui::viewer_keys`
  and its caught call at the end of `ase::ui::build`; `src/wave_viewer.tcl` two comment
  hunks).
- `tests/headless/test_ase_viewer_keys_2220.tcl` as parked; registered in BOTH lists of
  `tests/run_regression.tcl` (it prints its banner on the no-display arm too), a line of
  its own before `test_no_untitled_litter`; `check_lists.tcl`: no duplicate, the last
  entry of both lists as it was.
- `doc/claude/issues/2220-*.md` as parked, with one paragraph added after its head (taken
  under the user's words, overrulable, how it comes out); `ISSUE-STAMP: ok (0 problems)`.
- The tip `ase-run-then-viewer-key-no-click` before `run-key-says-when-busy` in
  `src/startup_quiz_bank.tcl` (topic `The end of a run`).
- Build: `make -C src` behind the guard: `Nothing to be done for 'all'` (no C in the
  patch; the binary is the copy's own).

### Point 3 of the rulings: where it can hurt

The keys are the fixture's (`t_key` of `tests/headless/run_doors_fixture_2122.tcl`: a key
at the pointer's place, with a time, given to the widget that holds the keyboard, which
is how Tk hands on a typed one); they are generated presses, not presses of a hardware
keyboard. Probe `NA/n2p3.tcl`, log `NA/logs/n2p3.log` (the windows and the run of the
suite's fixture, 1920x1080, openbox), and for (d) door 1 of `NA/reh/sc/kbd.tcl` in the
user's form at 1366x768, log `NA/reh/logs/kbd_n2.txt`.

**(a) A key typed into an ENTRY of another window while the pointer rests over the plot**
(the keyboard put in the entry, the pointer taken onto the plot with no click, the viewer's
context the current one; six keys each: Alt-Shift-D, `u`, Ctrl-G, the letter `f`, Delete,
Return; "the viewer as it was" compares its whole model, the grid, the undo depth and the
status line before and after the key):

| the entry | keys that went to the entry | the viewer as it was | what the entry did with them |
|---|---|---|---|
| the Temp entry of the ASE-L window (`.ase4.tb.temp`) | 6 of 6 | 6 of 6 | `27` became `u27`, `f27`, `7` (Delete); Return left `27` |
| the Command window's line (`.ciw.c.e`) | 6 of 6 | 6 of 6 | `u27`, `f27`, `7`; Return ran the line and emptied it |
| the Calculator's line (`.calc.buf`) | 6 of 6 | 6 of 6 | `u27`, `f27`, `7`; Return left `27` |
| a form, Graph > `Axes...`, its field `y1` | 6 of 6 | 6 of 6 | `u`, `f` typed in; Return is the form's OK: the form closed, the viewer as it was |

The door's tag is on the session window's toplevel and on the schematic canvas, and on
neither the Temp entry nor the Command window's line (line `0.` of the log).

**(b) The keyboard on the schematic window (`.drw`), the pointer over the plot**: the
keyboard goes to the plot's canvas (`.x1.drw`) with the pointer, as it did before the card
(the schematic's own way between its canvases), and the viewer answers: Ctrl-G twice (the
grid off and on again), Alt-Shift-D (its sentence in the viewer's status line); the
context is the viewer's. With the pointer over the sheet: the key went to `.drw`, the
viewer did NOT answer (2 of 2), the context is the sheet's. N2 is not on this road.

**(c) The keyboard is where it was after the viewer answered**: with the keyboard on the
session window's toplevel and the pointer over the plot, Ctrl-G twice, Alt-Shift-D and
`f`: the key went to the toplevel 4 of 4, the viewer answered 4 of 4, the keyboard was
where it was 4 of 4 and the windows stood in the order they stood in 4 of 4. In (a) and
(b) the keyboard was where it was after every key but the form's Return, where the form
closed and the keyboard went back to the widget that had it before the form. Rows
NA2220-K6, and the suites of issues 2121 and 2122 below, hold the same.

**(d) The user's form at 1366x768, off screen** (the start line, Tools > `Launch ASE-L`,
`Load State`, then door 1 of `kbd.tcl`): the strip's `N&>` clicked, `Status: Ready` after
12.0 s, the keyboard on the ASE-L window; the pointer taken onto the plot, nothing
clicked; Alt-Shift-D: the key was given to the ASE-L window and the viewer's status line
says `Keep Selected Only: click a waveform first`, 7 strips, no undo step; Ctrl-G: the
grid goes off, and on again at the second press. `exit=0`, 0 probe errors, nothing left
in the workarea. (On the code before the card the same step said nothing: the table in
finding F1.)

The probe's first run stopped at the form's Return (the form closed between the press
and the release and the probe's key helper raised: `NA/logs/n2p3_first.log`); the helper
now catches it and the whole probe was run again. No background error in either run.

### Suites (the repair pass's code with N2 in; one line a run, `NA/logs/summary.txt`)

| started | suite | arm | code | verdict | result |
|---|---|---|---|---|---|
| 23:48:52 | `test_ase_viewer_keys_2220` | display | after | PASS | ALL PASS (13 checks) |
| 23:49:02 | `test_ase_viewer_keys_2220` | --nogui | after | PASS | ALL PASS (2 checks) |
| 23:49:03 | `test_ase_viewer_keys_2220` | --logdir | after | PASS | ALL PASS (13 checks) |
| 23:49:14 | `test_wave_clear_all_undo_2222` | display | after | PASS | ALL PASS (27 checks) |
| 23:49:29 | `test_wave_clear_all_undo_2222` | --nogui | after | PASS | ALL PASS (5 checks) |
| 23:49:29 | `test_wave_clear_all_undo_2222` | --logdir | after | PASS | ALL PASS (29 checks) |
| 23:49:46 | `test_wave_delete_keeps_windows_2221` | display | after | PASS | ALL PASS (41 checks) |
| 23:49:55 | `test_wave_delete_keeps_windows_2221` | --nogui | after | PASS | ALL PASS (4 checks) |
| 23:49:55 | `test_wave_delete_keeps_windows_2221` | --logdir | after | PASS | ALL PASS (43 checks) |
| 23:50:04 | `test_rdw_keys_1245` | display | after | PASS | ALL PASS (107 checks) |
| 23:50:18 | `test_rdw_keys_1245` | --nogui | after | SKIP | SKIP (needs Tk/X; canvas bindings and real key events)) |
| 23:50:19 | `test_rdw_keys_1245` | --logdir | after | PASS | ALL PASS (107 checks) |
| 23:50:33 | `test_wave_grid` | display | after | PASS | ALL PASS (782 checks) |
| 23:50:44 | `test_wave_grid` | --nogui | after | PASS | ALL PASS (525 checks) |
| 23:50:47 | `test_wave_grid` | --logdir | after | PASS | ALL PASS (782 checks) |
| 23:50:57 | `test_issue_stamp` | --nogui | after | PASS | ALL PASS (102 checks) |
| 23:51:07 | `test_registered_banner_1626` | --nogui | after | PASS | ALL PASS (10 checks) |
| 23:51:45 | `test_home_isolation` | --nogui | after | PASS | ALL PASS (123 checks) |
| 23:52:33 | `test_startup_quiz` | --nogui | after | PASS | ALL PASS (684 checks) |
| 23:52:46 | `test_startup_quiz` | display | after | PASS | ALL PASS (769 checks) |
| 23:53:25 | `test_startup_quiz` | --logdir | after | PASS | ALL PASS (769 checks) |
| 23:54:04 | `test_wave_viewer` | display | after | PASS | ALL PASS (535 checks) |
| 23:54:36 | `test_wave_subwindows` | display | after | PASS | ALL PASS (610 checks) |
| 23:55:13 | `test_close_other_window_1720` | display | after | PASS | ALL PASS (137 checks) |
| 23:55:28 | `test_run_keyboard_stays_2121` | display | after | PASS | ALL PASS (32 checks) |
| 23:56:59 | `test_run_from_session_keeps_windows_2122` | display | after | PASS | ALL PASS (10 checks) |
| 23:57:38 | `test_ase_window` | display | after | PASS | ALL PASS (392 checks) |
| 23:57:51 | `test_ase_dirty` | display | after | PASS | ALL PASS (41 checks) |
| 23:57:53 | `test_ase_dialogs` | display | after | PASS | ALL PASS (408 checks) |
| 23:58:38 | `test_selection_dim_1769` | display | after | PASS | ALL PASS (92 checks) |
| 23:58:49 | `test_menu_keys_follow_table_2003` | display | after | PASS | ALL PASS (54 checks) |
| 23:58:50 | `test_rdw_window_1245` | display | after | FAIL | 1 FAILED (273 passed) |
| 23:59:07 | `test_ase_wheel_over_dropdown_1934` | display | after | PASS | ALL PASS (9 checks) |
| 23:59:10 | `test_ase_plot_difference_1727` | display | after | PASS | ALL PASS (209 checks) |
| 00:01:03 | `test_rdw_window_1245` | display | after | FAIL | 1 FAILED (273 passed) |
| 00:01:20 | `test_rdw_window_1245` | display | before | FAIL | 2 FAILED (272 passed) |
| 00:01:38 | `test_rdw_window_1245` | display | after | FAIL | 1 FAILED (273 passed) |

37 suite runs. Green on the three arms: `test_ase_viewer_keys_2220` (13 / 2 / 13),
`test_wave_clear_all_undo_2222` (27 / 5 / 29), `test_wave_delete_keeps_windows_2221`
(41 / 4 / 43), `test_wave_grid` (782 / 525 / 782), `test_startup_quiz` (769 / 684 / 769);
`test_rdw_keys_1245` 107 on the display and with the session log on, and it skips itself
with no display ("needs Tk/X"), as before. The stamp check, the banner check of the
registered suites and the home check are green with the new suite registered.

**`test_rdw_window_1245` is red and it is not this card's**: row HT5 (the hint's
re-assert timer) is red in three runs of the copy and in the run of the code before the
item (`before`: HT5 and, that once, K13b). The suite is in no list of
`tests/run_regression.tcl` (the comment there names issue 1655), so it gates nothing; I
ran it because its name sits beside `test_rdw_keys_1245`.

### Not done

- Hardware key presses: every key above is a generated press handed to the widget that
  holds the keyboard. The user's own X server was not driven.
- The whole regression was not run (the driver's).
- The owed entry `viewer_keys_focus_elsewhere` was not read again, cleared or touched.
- Issue 2220's own Open list (a key typed with the keyboard in a PANE of the session
  window is not handed on; the second question of "Decisions that are the user's", 1)
  stands as parked: the narrow build, the toplevel alone.

## Second repair pass

After the closing read (`/home/analog/gbs15/driver/verify13_NAc.md`: 1 HIGH, 4 MEDIUM, 4 LOW),
by the driver's rulings `/home/analog/gbs15/R13/rulings13_NA_last.md`. Started 00:56:42 on
12 December 2026 by `date`, closed 01:56:48; 75 minutes allowed. Nothing committed. Product
code changed in `src/wave_viewer.tcl` only.

"The handed-back code" below is the code the closing reader read: `NA/handed2_src` (links to
the copy's `src/` with copies of `wave_viewer.tcl` and `ase_window.tcl` taken before the first
edit of this pass), the arm `handed2` of `NA/run.sh`.

### The rulings, one by one

| ruling | finding | what was done |
|---|---|---|
| 1 | F1 HIGH | BUILT, as ONE pure helper and three call sites; the STOP was not needed (below) |
| 2 | F9 MEDIUM | not built, by the ruling: one Limits bullet and Open 2 in issue 2221 |
| 3 | F3 MEDIUM | confirmed by the ruling: one Limits bullet in issue 2221 (the Y of the emptied strip) |
| 4 | F2 MEDIUM | BUILT: the key door of the session window stops a key only when a binding of the viewer took it (below, with one departure from the letter) |
| 5 | F5 LOW | BUILT: it is the two sequences, one for Mod4 and one for Mod5 (below) |
| 6 | F4 MEDIUM | not built, by the ruling: one Limits bullet and Open 3 in issue 2221 |
| 7 | F6 LOW | one Limits bullet in issue 2221 |
| 8 | F7 papers | done: this receipt's head, `## Cards` and finding F1 turned to the last state; issue 2222 Open 2 step 3 and "The look that is owed" step 3; the guide's row `A key "does nothing"` and the bullet of its key rules that said the same; issue 2220's second paragraph and Limits; the look typed again (below) |
| 9 | F8 rows | the rows of rulings 1, 4 and 5 (below); no row for a fault left as a Limit |

### Ruling 1: the doors that carry nothing

`wviewer::emptied_x_held {gs sharedx view}` (new, pure, beside `wviewer::emptied_carry_x`):
it answers the strips with the X an emptied strip shows written into that strip. A strip is
taken only when it holds no waveform, holds no X end in the model, holds both Y ends in the
model, and its record of the carried view (`wviewer::view_take`) has numbers on screen and
blank ends in `left` (the entry `wviewer::emptied_carry_x` makes). Called at three places:

| door | call site | where the X goes |
|---|---|---|
| the results bar, another file and the same file | `wviewer::rawbar_load`, after its `wviewer::capture_live_view_state` | the model (`wviewer::set_graphs`, only when something changed) |
| `wviewer::display_raw` | where it reads the strips of the layout | the strips it rebuilds from, so the model |
| a saved state (`ase::ui::viewer_snapshot`, `wviewer::restore`), the window closed and restored | `wviewer::snapshot`, inside the window's own context (`wviewer::enter_ctx`, `wviewer::leave_ctx`) | the SNAPSHOT alone: `wviewer::tabs_serialize` takes the layout as a new optional argument and writes the tab in view from it; the live model is not written |

The STOP was not needed: no new key in the saved state, and `wviewer::capture_live_graph_state`,
a move and a split are untouched. Nothing here answers the user's question of issue 1945.

Two things the ruling's words do not say, both needed by its rows:

- **The Y condition.** A strip Graph > `Add Graph` made, aligned to a zoom of its neighbours,
  has the same record as an emptied strip (`wviewer::view_align` gives it blank `left` ends).
  What tells the two apart is the model: the delete wrote the emptied strip's Y there
  (`wviewer::emptied_hold_y`, the departure ruling 3 confirms); a fresh strip holds none.
  Without it the control (row X3) is red: a fresh first strip under Shared X is stored and
  hands its window to all.
  (WRONG, corrected in `## Last pass`: the record's blank `left` X already tells the two
  apart, and the Y test passed by a strip with one typed Y end; it is gone.)
- **Under Shared X, a strip that is not the first of its sub-window is drawn on the FIRST
  strip's X** (`wviewer::shared_graphs`), blank included. Written into the emptied strip
  alone, the X would not show: the variants A1 and L of row (a) stayed red. So when the first
  strip of the sub-window holds no X, the X goes there too (through `wviewer::x_unit`), and
  from that door on the strips of that sub-window are held on it, as every strip was before
  issue 2221. Said in issue 2221's Limits. If the driver wants the narrower reading (the
  emptied strip alone), it is the last block of the helper, and rows X1 for A1 and L go red.

### Ruling 4: the session window's key door

`wviewer::key_filter` (the plot's generic key binding, which swallows a key it has no use
for) now says so: `keyused` is 1 while it has a use for the key and 0 when it falls through
its last arm. `wviewer::foreign_key` sets `keytook` to 1 when a binding it ran took the key
(a binding that ran took it, but for the generic one). `wviewer::key_door` answers 0 for a
key no binding took **when the widget that had the keyboard is a toplevel**, which is the
ASE-L session window and nothing else that carries the tag; the tag's script `break`s only
on 1, so Tab, F10 and every other key go on to the session window's bindings.

DEPARTURE from the letter ("`wviewer::foreign_key` answers whether one did"): the answer of
`wviewer::foreign_key` is NOT changed. It is read by two other doors (the C door
`viewer_takes_foreign_key` and `wviewer::top_key`), where "every key offered to the viewer is
the viewer's" is the rule that ships for a schematic window; changing its answer would let a
key the viewer has no use for fall through to the sheet (a letter typed over the plot would
start a command of the editor). So the fact is carried beside the answer and read by the one
door the ruling is about.

F10: the row counts a binding put on the session window for the row (`<KeyPress-F10>`): the
binding is reached. A posted menu is not driven off screen.

### Ruling 5: Ctrl-Alt-Shift-D with Caps Lock and Mod4 or Mod5

Two sequences, one for each modifier, bound `{continue}` in the `wv_up` block of
`wviewer::install_default_binds`: `<Control-Alt-Mod4-Shift-Lock-Key-d>` and the Mod5 one.
Two things measured on the way (`NA/f5p.tcl`, `NA/logs/f5p.log`):

- with Shift and Caps Lock both in the state the server gives the SMALL letter, so the
  sequence is `-Key-d`, not `-Key-D` (my first cut bound the capital and changed nothing);
- Tk's choice among sequences is not a single order: of two sequences neither of which names
  all the other's modifiers the newer one wins. The Caps Lock dispatcher's
  `<Control-Shift-Lock-Key-d>` won over the four-modifier `{continue}` forms; only a sequence
  that names ALL the modifiers of the press is safe. The new one names all five.

### Rows red on the handed-back code and green now (display arm, 1920x1080x24)

| suite | on the handed-back code | red rows there | now |
|---|---|---|---|
| `test_wave_delete_keeps_windows_2221` | 19 FAILED (51 passed) | NA2221-X1, fifteen rows (five doors, the variants Shared X off, on, and on with the last strip emptied and the longer run); NA2221-X2, four rows (Shared X on, the first strip emptied, the door, a strip moved; the fifth, at `wviewer::display_raw`, is green on both codes: that door plots into the emptied first strip) | ALL PASS (70 checks) |
| `test_ase_viewer_keys_2220` | 2 FAILED (14 passed) | NA2220-K8 (F10), NA2220-K9 (Tab) | ALL PASS (16 checks) |
| `test_wave_clear_all_undo_2222` | 1 FAILED (28 passed) | NA2222-F1 (the four key states 79, 95, 143, 159) | ALL PASS (29 checks) |

The five doors of band X are the four of the ruling with the results bar counted twice
(another file, the same file). Controls, green on both codes: NA2221-X3 (five rows: a first
strip that never held a waveform is not stored at the door; at `wviewer::display_raw` it
shows the plotted node's range, because that door plots into the first strip), NA2221-X4
(saving a state leaves the model's strips to the letter, and what they show), NA2221-X5 (a
typed X, at the results bar and at a saved state), NA2220-K10 (Ctrl-G after Tab and F10
still switches the grid, the keyboard where it was), K1 to K7.

Two rows changed otherwise: A3b of the suite of issue 2222 (a text row over the `wv_up`
block: six forms now); and band NA2222-F stands BEFORE band NA2222-C on purpose: rows C5 and
C6 bind nine sequences again, which makes them the newer ones and hid the fault (the row was
green on the handed-back code when it stood after them).

### A fault of this pass, found by its own first chain and repaired

The first chain of this pass (`NA/chain14.sh`, from 01:16:19) went red in ONE suite of
its 41 finished runs: `test_wave_subwindows`, rows `SWS1` (two rows) and `SWF9`. They save the state of a
window that is a model alone (no rects), and my new lines in `wviewer::snapshot` raised
there: the snapshot of such a window was lost whole. Repaired at 01:29:27: the helper's call
is caught at each of its three sites (the context that cannot be entered, the view that
cannot be read: the strips go on as the model has them, which is the code before this
pass). I stopped that chain with TaskStop at 01:28:50 and started the whole of it again
(`NA/chain15.sh`, from 01:29:49): the 40 green runs of the first chain are in
`NA/logs/summary.txt` above the line "chain14 STOPPED" and are not counted below. A run of
`test_run_keyboard_stays_2121` was under way when the chain was stopped and has no verdict
there; it is green in the second chain.

### Suites on the final code (one line a run in `NA/logs/summary.txt`, after "chain15 starts")

100 runs of 43 suites, each behind the guard on a private Xvfb (1920x1080x24, openbox),
from 01:29:49 to 01:54:18: **every one ALL PASS; no red row.** The figure in a cell is the
run's check count. The three of the item, `test_wave_grid` and the two of issues 1945 and
1971 ran on the three arms; so did the twenty suites that name `rawbar_load`, `display_raw`,
`viewer_snapshot` or `viewer_restore` (`/usr/bin/grep -l` over `tests/headless/*.tcl`, my
own three and `test_wave_grid` left out of the count), and `test_wave_subwindows`. The
others ran on the display arm (the suites that read the guide, the keys' and the run's
neighbours) or on `--nogui` alone (the four text suites).

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_wave_subwindows` | 610 | 302 | 610 |
| `test_wave_delete_keeps_windows_2221` | 70 | 4 | 72 |
| `test_wave_clear_all_undo_2222` | 29 | 5 | 31 |
| `test_ase_viewer_keys_2220` | 16 | 2 | 16 |
| `test_wave_grid` | 782 | 525 | 782 |
| `test_wave_empty_strip_and_undo_1945` | 70 | 29 | 70 |
| `test_wave_axis_undo_and_follow_1971` | 68 | 30 | 68 |
| `test_ase_current_repair` | 54 | 51 | 54 |
| `test_ase_persist` | 172 | 64 | 172 |
| `test_ase_plot_difference_1727` | 209 | 53 | 211 |
| `test_ase_plot_outputs` | 295 | 131 | 295 |
| `test_ase_saved_results_1705` | 92 | 79 | 92 |
| `test_ase_window` | 392 | 72 | 392 |
| `test_noise_run_plots_2147` | 88 | 64 | 88 |
| `test_reload_row_with_no_curve_2021` | 63 | 19 | 63 |
| `test_results_select` | 378 | 378 | 378 |
| `test_wave_crossdb_trace` | 130 | 56 | 130 |
| `test_wave_follow_at_reload_1987` | 36 | 5 | 36 |
| `test_wave_noise_log_x_2024` | 26 | 11 | 26 |
| `test_wave_one_point_said_2065` | 8 | 3 | 8 |
| `test_wave_other_doors_no_curve_2064` | 50 | 6 | 50 |
| `test_wave_overlay_latest_1780` | 801 | 167 | 801 |
| `test_wave_sigbrowser_digital` | 82 | 26 | 82 |
| `test_wave_sigbrowser_i1315` | 192 | 89 | 192 |
| `test_wave_sigbrowser_i14` | 109 | 56 | 109 |
| `test_wave_undo_row_rule_2086` | 51 | 4 | 51 |
| `test_wave_viewer` | 535 | 59 | 538 |
| `test_close_other_window_1720` | 137 | not run | not run |
| `test_key_graph_context` | 75 | not run | not run |
| `test_run_keyboard_stays_2121` | 32 | not run | not run |
| `test_run_from_session_keeps_windows_2122` | 10 | not run | not run |
| `test_wave_keep_selected_2161` | 84 | not run | not run |
| `test_wave_sigbrowser_keys` | 49 | not run | not run |
| `test_selection_dim_1769` | 92 | not run | not run |
| `test_menu_keys_follow_table_2003` | 54 | not run | not run |
| `test_wave_tabs` | 174 | not run | not run |
| `test_issue_stamp` | not run | 102 | not run |
| `test_registered_banner_1626` | not run | 10 | not run |
| `test_home_isolation` | not run | 123 | not run |
| `test_startup_quiz` | not run | 684 | not run |
| `test_wave_sigbrowser` | 373 | not run | not run |
| `test_wave_sigbrowser_0312` | 69 | not run | not run |
| `test_wave_sigbrowser_i12` | 126 | not run | not run |

The closing reader's probes, copies run from `NA/rv/c/` on the final code (they print and
assert nothing; logs `NA/rv/c/c1_<variant>_after.log`, `c5_k_after.log`):

- `c1`, the variants A0, A1, L and C: at the results bar (another file, the same file), at
  a state saved and restored and at the window closed and its state restored the emptied
  strip shows X 0 to 1e-08 after the door; a right-button box drawn in it puts every strip
  on 2.498e-09 to 4.573e-09 (the data runs from 0 to 10 ns; on the handed-back code a
  thousand times off); variant C, a strip moved after the door: every strip on 0 to 1e-08,
  and the longer run read after it is cut there, held, which is the Limits line. A window
  closed and opened with NO state is one empty strip, as on `/home/analog/g12t`
  (`NAv/c/c1_C_before.log`).
- `c5`, the keys: the four presses of Ctrl-Alt-Shift-D with Caps Lock and Mod4 or Mod5
  (states 79, 95, 143, 159) call nothing and leave the four strips; on the handed-back code,
  and on this pass's first cut (`c5_k_after_first.log`, before the letter was corrected),
  each ran `clear_all`.

**`test_wave_markers`** (in no list; issue 1488: it stalls under `run_suites.sh`): by hand
through `gated_xschem.sh` under `timeout 230`, private Xvfb (`NA/logs/markers_direct_pass2.log`;
ended at its `timeout`, rc 124, as on every code): 30 red rows and 467 green. Compared by
name with the closing reader's run on `/home/analog/g12t` (`NAv/c/markers_before.log`, read
only; `NA/mcmp.sh`): the same 30 rows, the 30 lines the same to the letter; none red only
here, none red only there. `/home/analog/g12t` has every one of them. The two scratch
folders that timed-out run left in the copy (`tests/headless/.scratch/_suitecwd_3865067`,
`_wvmark_3865289`) are removed, as the reader's two were at the start of the pass.

### The look of issue 2222, typed again after N2 and after this pass

`NA/reh/sc/look2.tcl` (a copy of the repair pass's `look.tcl` whose step 3 takes the pointer
onto the plot and clicks nothing), in the user's start (`./sky130A/run.sh <the bench's
sheet> --norecent` in a scratch copy of a workarea, a throwaway HOME made from the kept copy
of the user's settings), off screen at 1366x768 under openbox, from this copy's code; log
`NA/reh/logs/look2.txt`, started 01:44:08, exit 0, no probe error, no autosave or untitled
file in the workarea, the tree's status the same before and after.

| step of the card | what was seen |
|---|---|
| 1, 2: the start line, Tools > `Launch ASE-L`, Session > `Load State` (`ngspice_state1`), Simulation > `Netlist and Run` | `Status: Ready` after 8.8 s; seven strips; the keyboard on the ASE-L window, the pointer over the plot |
| 3: the pointer onto the plot, NOTHING CLICKED | the keyboard still on the ASE-L window |
| 4: AltGr held, Ctrl-D (state 132); the Windows key held (68); Caps Lock on with AltGr (134, the capital); AltGr with Ctrl-Shift-D (133) | each key given to the ASE-L window and handed to the viewer (`wviewer::key_door`, `wviewer::foreign_key`); nothing taken away: seven strips, no step |
| 5: Ctrl-D alone | `wviewer::clear_all_at` ran: one strip, one step |
| 6: `u`, `U`, `u` | seven strips, one, seven |

No step differs from the card as it reads now. The one step that differed from the card as
handed back is step 3: it said "CLICK ON A WAVEFORM IN THE PLOT"; since card N2 the click is
not needed, and the card (issue 2222, Open 2; "The look that is owed" above) says so. The
keys were generated presses with their state bits, given to the widget that held the
keyboard; no hardware key and not the user's X server: the look is still owed.

### Join: what this pass adds

- `src/wave_viewer.tcl` only (`src/ase_window.tcl` is as card N2 left it).
  - **`wviewer::emptied_x_held`** (new, pure) and its THREE call sites:
    `wviewer::rawbar_load` (after `wviewer::capture_live_view_state $token`, before the
    file is read: the strips go through the helper and `wviewer::set_graphs` writes them
    only when they changed), `wviewer::display_raw` (the strips it reads from the layout
    go through the helper), `wviewer::snapshot` (the layout it serialises, inside
    `wviewer::enter_ctx $token 1` and `wviewer::leave_ctx`; the live model is NOT
    written). An item that adds a door which rebuilds from the model alone (a rebuild
    with no carried view, by design) passes the strips through the helper first; a
    rebuild that can carry hands `wviewer::view_keep`, as the Join above says.
  - **`wviewer::tabs_serialize {token {lay {}}}`**: one optional argument, the layout to
    write for the tab in view. Its other callers pass none and get what they got.
  - **`wviewer::key_filter`**: `keyused` set to 1 on entry and to 0 in a last `elseif`
    after its forward block; an item that adds an arm to that proc which RETURNS early
    leaves 1 (the key was used), which is right for an arm that does something.
  - **`wviewer::foreign_key`**: `keytook`, set round each binding it runs; its answer is
    unchanged. **`wviewer::key_door`**: answers 0 for a key no binding took when the
    widget is a toplevel.
  - **`wviewer::install_default_binds`**, the `wv_up` block: SIX forms a modifier now
    (the sixth: `<Control-Alt-$wv_mod-Shift-Lock-Key-d>`, the small letter). Row
    NA2222-A3b reads the block's text.
- `tests/headless/test_wave_clear_all_undo_2222.tcl`: band NA2222-F stands before band
  NA2222-C and must stay there (rows C5 and C6 bind nine sequences again and change which
  sequence Tk chooses).
- `tests/headless/test_ase_viewer_keys_2220.tcl`: row K9 clears the Temp entry's
  selection after Tab (a letter typed next would replace the selected text and row N2
  goes red).
- `doc/waveform_viewer_guide.html`: two passages reworded in place (the bullet of the key
  rules that begins "A key typed into a window that is not a drawing window", and the row
  `A key "does nothing"` of its table of troubles); no row, bullet or key tag added.
- Issue 2221's stamp says `open=3` now (Open 2 and Open 3 are the two cards of rulings 2
  and 6).

### What is NOT done

- Rulings 2 and 6, by the rulings: Limits and open cards (issue 2221, Open 2 and Open 3).
- A window with several tabs: `wviewer::snapshot` writes the X of an emptied strip for the
  tab in view; a tab that is not in view is written as its model has it. Not measured.
- A strip Graph > `Add Graph` made whose Y was TYPED (Graph > `Axes...`, X left blank) and
  that never held a waveform passes the helper's test if it shows an aligned X: its X would
  be stored at a door. Not measured; by the code.
- No hardware key was pressed: every key is a generated press with its state bits.
- The whole regression was not run (the driver's).
- The owed ledger was not read for writing and not written.
- The suites outside the lists above were not run after this pass, and
  `test_wave_markers` only by hand (it stalls under `run_suites.sh`, issue 1488).
- What raised in `wviewer::snapshot` for a window that is a model alone was not traced to
  its line: the three steps are caught and the suite is green on the three arms.

### About my own runs

- One process tree at a time, each start behind `/home/analog/gbs15/R13/ok_to_run.sh`, niced
  (`nice -n 15 ionice -c 3`), on a private Xvfb; nothing on the user's screen; no `kill`.
  The guard made no wait in this pass (`NA/logs/waits.log` has the four lines it had at the
  start).
- I stopped one background task of mine with TaskStop (the first chain, at 01:28:50, to
  repair the fault above); the run it was in (`test_run_keyboard_stays_2121`) ended there.
- The timed-out run of `test_wave_markers` left two scratch folders in the copy; removed
  after checking that their processes were gone. The reader's two were removed at the
  start of the pass, and nothing else there.
- Product code was edited once while no suite ran (the three `catch` wraps, between the
  two chains). The guide, the issue files, the test lessons and this receipt were edited
  while suites ran: the guide before the suites that read it started
  (`test_wave_sigbrowser_keys` in the lists, `test_wave_grid`, `test_wave_sigbrowser`,
  `_0312`, `_i12` run again after it), the issue files before `test_issue_stamp` ran;
  `tclsh tests/headless/issue_stamp.tcl` says `ISSUE-STAMP: ok (0 problems)`.
- At the end: `find /home/analog/g13na -name '*~.sch' -not -path '*/.scratch/*' | wc -l`
  answers 0; `git status --porcelain` has 21 lines (no file added or removed by this
  pass); `tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13na` shows no
  duplicate; every Tcl file I edited answers 1 to `info complete`; nothing committed; the
  owed ledger not touched; no sheet of the tree was edited by a probe (the look ran on a
  scratch copy of the workarea in my folder: no autosave file there either).

## Last pass

After the second closing read (`/home/analog/gbs15/driver/verify13_NAc2.md`: 0 HIGH, 3 MEDIUM,
10 LOW), by the driver's rulings `/home/analog/gbs15/R13/rulings13_NA_last2.md`. Started
03:52:17 on 12 December 2026 by `date`, closed 04:18:14; 50 minutes allowed. Nothing committed.
Product code changed in `src/wave_viewer.tcl` only. No reader comes after this pass: its own
check is the section "The check" below.

"The code before this pass" is the code the second closing reader read (`NA/handed3_src`: links
to the copy's `src/` with `wave_viewer.tcl` taken from the driver's `snap_NA4`, the same md5 as
my file at the start of the pass), the arm `handed3` of `NA/run.sh`.

### The rulings, one by one

| ruling | finding | what was done |
|---|---|---|
| 1 | M1 MEDIUM | **STOPPED by its own clause, no code.** The X the delete carried is not at hand at the door (below). Limits of issue 2221 in true words; the sentence of ruling 2 of the pass before narrowed. No row (a fault left as a Limit). |
| 2 | M2 MEDIUM | BUILT, one condition: the "both Y ends" test is gone from `wviewer::emptied_x_held` |
| 3 | M3 MEDIUM | BUILT: the carried X of a tab not in view IS at hand in its stash (`seen`, the view `wviewer::tab_freeze` took when the tab was left); `wviewer::tabs_serialize` asks the same helper of each stashed tab |
| 4 | L2 LOW | BUILT, an order of statements in `wviewer::rawbar_load`: the view is taken before the file is read, the model is written once the file is taken |
| 5 | L1, L3, L4, L5 | nothing built; a Limits line each in issue 2221. L5 is NOT cured by ruling 2's condition (it is the Y after the delete, `wviewer::emptied_hold_y`; the reader's case `TY1`, step .0, reads Y -1 to 2 on the new code as before) |
| 6 | L7, L9, L8 | the comment at `wviewer::tabs_serialize` says what it is; the look script's header (`NA/reh/sc/look2.tcl`) says what the card says; rows below; L6 and L10 nothing |

### Ruling 1: why it stopped

The helper reads the view record of the emptied strip (`wviewer::view_take`): its `cur` is the
rect's X as it is on screen NOW, and its `left` X is blank, on purpose
(`wviewer::emptied_carry_x` makes it blank so that the X counts as moved and is carried again
at the next rebuild; `wviewer::drawn_records` copies the entry's `left` and nothing else). No
key of the record, the model or the stash holds the X the delete left once a zoom came after
it. To have it, `wviewer::emptied_carry_x` and `wviewer::drawn_records` must carry one more
pair from rebuild to rebuild: outside the bound of this pass and not one expression. So, as
the clause says, no code: issue 2221's Limits now say that with an emptied strip in the
sub-window a zoom made after the delete survives these doors and is held (under Shared X in
every strip of the sub-window, else in the emptied strip alone), that `f` frees the strips
that hold a waveform and not the emptied one, and the sentence "A window set by hand does not
survive these doors" is narrowed to a sub-window that holds no emptied strip. The reader's
probe of it (`d5`) reads the same on the new code as before the pass, row for row.

### Rulings 2, 3 and 4: what changed

- `wviewer::emptied_x_held`: two lines out (the Y test) and its comment. What keeps the
  fresh strip of Graph > `Add Graph` out is the record's `left` X: no rebuild carries an X
  for a strip with no waveform but the delete's (`wviewer::view_align` aligns only a strip
  that holds one), so that strip's `left` holds numbers. The control rows NA2221-X3 (five
  doors) stay green, and the reader's cases `AG` and `AGZ` read as on g12t. (The second
  repair pass's receipt says the Y test was needed for row X3: that was wrong.)
- `wviewer::tabs_serialize`: for a tab that is not in view, the stashed layout goes through
  the helper with the stash's `seen` before it is written; caught; the stash is not written.
- `wviewer::rawbar_load`: `wviewer::view_take` stays where it was (before the file is read:
  the rects are the old picture's); the helper and `wviewer::set_graphs` moved below the
  refusal's `return 0`, before the door's rebuild. A refused file leaves the model to the
  letter.

### The check (the reader's probes, copies run from `NA/rv/c2/` on the new code)

`NA/rv/c2/run.sh` (the reader's `run2.sh` with my folder's paths), `worse.py` and `cmp3.py`
(copies). The g12t column is the reader's own run on `/home/analog/g12t` (`NAv/c2/*_before.txt`,
read only; the reader found it the same, line for line, as the earlier reader's); "before the
pass" is the reader's run of the code I held at the start (the same md5).

**The door matrix (`d1`, 770 cells, 3080 strip-cells), X against g12t:**

| | as on g12t | whole where g12t cut | off the data |
|---|---|---|---|
| before the pass | 2812 | 268 | 0 |
| after the pass | 2812 | 268 | 0 |

No strip-cell that was as g12t left it; of the 770 rows none differs from before the pass, in
what is drawn or in what is stored.

**The cases (`d2`: `TY1`, `TB`, `RF`, `LD`, `AG`, `AGZ` and the others; 1088 strip-cells):**
off the data 42 before the pass, **0 after**; as on g12t 947 before, 995 after; whole where
g12t cut 97 before, 91 after; 2 cells of the log strips differ another way, before and after
alike. Against the run before the pass 32 rows of 250 differ, all in `TY1` (16), `TB` (8)
and `RF` (8). `TY1`: after the door the emptied strip shows 0 to 1e-08 and a box drawn in it
lands on 2.498e-09 to 4.573e-09. `TB`: back in the first tab the emptied strip shows 0 to
1e-08, the box in the data. `RF`: the refused file leaves the model with no X; under Shared X the longer
run read after it is whole in the strips that hold a waveform (g12t: cut at the first run's
range). `AG`, `AGZ`: not stored,
the window of an empty strip, as on g12t. Cell by cell against g12t: 42 went from off the
data to as g12t (`TY1` 28, `TB` 14); 9 from whole to as g12t (`TY1` 6, `TB` 3, Shared X on:
the longer run read after the door is cut there, held, which is the Limits line); 3 from
as g12t to whole (`RF`, Shared X on: ruling 4's own effect). No other cell moved.

**The zoom after the delete (`d5`, M1):** 161 rows, none differs from before the pass (ruling 1
stopped): 120 strip-cells stand on the box where g12t shows the first run's range.

### Rows red on the code before this pass and green now (display arm)

`test_wave_delete_keeps_windows_2221` on the code before the pass: **5 FAILED (71 passed)**;
now ALL PASS (76 checks).

| row | what it drives | before | now |
|---|---|---|---|
| NA2221-X6 (two rows: the results bar, a saved state) | Y min typed alone, the waveform deleted, the door, a box in the emptied strip | red | green |
| NA2221-X7 (two rows: Shared X off, on) | a waveform deleted in the first tab, a second tab in view, the state saved and restored, back to the first tab, a box | red | green |
| NA2221-X8 | Shared X on, a strip emptied, a file the results bar refuses: the model to the letter | red | green |
| NA2221-X4 (two rows now: Shared X off, on) | saving a state leaves the live model to the letter | green | green |

No row for M1 (stopped, a Limit).

### Suites on the code of the last pass (one line a run in `NA/logs/summary.txt`, after "chain16 starts")

85 runs of 30 suites, each behind the guard on a private Xvfb (1920x1080x24, openbox): **every one ALL PASS; no red row.** The
figure in a cell is the run's check count. The rulings name the first seven (three arms),
the stamp check and the tips of the day (`test_issue_stamp`, `test_startup_quiz`, `--nogui`);
`test_wave_tabs` and `test_results_select` ran on the display arm for the changed lines; the
twenty suites that name a door ran again on the three arms beyond what the rulings name
(`NA/chain17.sh`), because the order in `wviewer::rawbar_load` changed.

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_wave_delete_keeps_windows_2221` | 76 | 4 | 78 |
| `test_wave_clear_all_undo_2222` | 29 | 5 | 31 |
| `test_ase_viewer_keys_2220` | 16 | 2 | 16 |
| `test_wave_subwindows` | 610 | 302 | 610 |
| `test_wave_grid` | 782 | 525 | 782 |
| `test_wave_empty_strip_and_undo_1945` | 70 | 29 | 70 |
| `test_wave_axis_undo_and_follow_1971` | 68 | 30 | 68 |
| `test_wave_tabs` | 174 | not run | not run |
| `test_results_select` | 378 | 378 | 378 |
| `test_startup_quiz` | not run | 684 | not run |
| `test_issue_stamp` | not run | 102 | not run |
| `test_ase_current_repair` | 54 | 51 | 54 |
| `test_ase_persist` | 172 | 64 | 172 |
| `test_ase_plot_difference_1727` | 209 | 53 | 211 |
| `test_ase_plot_outputs` | 295 | 131 | 295 |
| `test_ase_saved_results_1705` | 92 | 79 | 92 |
| `test_ase_window` | 392 | 72 | 392 |
| `test_noise_run_plots_2147` | 88 | 64 | 88 |
| `test_reload_row_with_no_curve_2021` | 63 | 19 | 63 |
| `test_wave_crossdb_trace` | 130 | 56 | 130 |
| `test_wave_follow_at_reload_1987` | 36 | 5 | 36 |
| `test_wave_noise_log_x_2024` | 26 | 11 | 26 |
| `test_wave_one_point_said_2065` | 8 | 3 | 8 |
| `test_wave_other_doors_no_curve_2064` | 50 | 6 | 50 |
| `test_wave_overlay_latest_1780` | 801 | 167 | 801 |
| `test_wave_sigbrowser_digital` | 82 | 26 | 82 |
| `test_wave_sigbrowser_i1315` | 192 | 89 | 192 |
| `test_wave_sigbrowser_i14` | 109 | 56 | 109 |
| `test_wave_undo_row_rule_2086` | 51 | 4 | 51 |
| `test_wave_viewer` | 535 | 59 | 538 |

`tclsh tests/headless/issue_stamp.tcl` by hand after the last paper edit: `ISSUE-STAMP: ok (0 problems)`.

### Join: what this pass adds

- `wviewer::emptied_x_held`: no Y test any more; three conditions (no waveform, no X end in
  the model, a carried X with blank `left` ends in the record). An item that makes a rebuild
  carry an X for a strip with NO waveform other than through `wviewer::emptied_carry_x`
  (blank `left` ends) makes that strip an "emptied" one at the doors.
- `wviewer::tabs_serialize`: the branch for a tab not in view reads the stash's `seen`
  (written by `wviewer::tab_freeze`); an item that renames that key or stops writing it
  turns rows NA2221-X7 red.
- `wviewer::rawbar_load`: `set view2221 ...` before `results::select`, the helper and
  `wviewer::set_graphs` after the refusal's `return 0` and before
  `catch {wviewer::data_from $token hand}` and the rebuild. Row NA2221-X8 holds the order.
- `tests/headless/test_wave_delete_keeps_windows_2221.tcl`: rows X6, X7, X8 new, X4 in a
  loop over Shared X; 76 checks on the display arm.

### For the driver

1. Ruling 1 stopped: say whether the Limits line stands or a card is wanted (the delete's
   X kept in the carried view: `wviewer::emptied_carry_x` and `wviewer::drawn_records`
   carry one more pair; then the helper writes that pair and not the X on screen).
2. Ruling 4 moved three cells of the reader's cases from "as g12t" to "whole" (a refused
   file under Shared X, then a longer run): the ruling's own effect; none in the matrix.
3. A sentence of the pass before was wrong and is corrected here: the Y test was not what
   kept the `Add Graph` strip out.

### What is NOT done

- Ruling 1 (stopped): a zoom made after the delete is held at the doors. It needs the
  delete's X kept in the carried view; a card for the next batch if the driver wants it.
- `test_wave_markers` was not run again in this pass (the rulings do not name it; the pass
  before: 30 red rows, the same to the letter as `/home/analog/g12t`).
- `test_wave_tabs` ran on the display arm only (the twenty suites that name a door ran on
  the three arms, table above).
- The g12t column of the check is the reader's run, not one of mine.
- The user's form was not typed again (no step of a card changed in this pass).
- The whole regression (the driver's); the owed ledger not touched.

### About my own runs

- One process tree at a time, each start behind `/home/analog/gbs15/R13/ok_to_run.sh`, niced
  (`nice -n 15 ionice -c 3`), under a `timeout`, on a private Xvfb; nothing on the user's
  screen; no `kill`; no background task stopped. The guard made no wait
  (`NA/logs/waits.log` has the four lines it had before the pass).
- Every start was a suite through `run_suites.sh` or a probe through `gated_xschem.sh
  --nolog`; no start in the user's form in this pass. No file `/tmp/Xschem.log*` is newer
  than my start (the newest is of 02:20).
- Product code and the suite were edited before the first run of the pass and not after it;
  the issue file, the look script's header (in my folder) and this receipt were edited
  while suites ran, the issue file before `test_issue_stamp` started.
- `/home/analog/g12t` was read only (its tests and its `src` by no run of mine in this
  pass: the g12t column is the reader's). Nothing was written in `NAv/c2/`.
- The scratch folder the reader named as left in my copy
  (`tests/headless/.scratch/_suitecwd_1894343`) was not there any more when I looked;
  I removed nothing.
- At the end: `find /home/analog/g13na -name '*~.sch' -not -path '*/.scratch/*' | wc -l`
  answers 0; `git status --porcelain` has 21 lines (no file added or removed by this
  pass); `check_lists.tcl` shows no duplicate; the two Tcl files I edited answer 1 to
  `info complete`; nothing committed; the owed ledger not touched.

## What the driver must decide

(As it stands after the repair pass.)

1. **Ruling 1, the departure**: the emptied strip's X is carried and not stored, as ruled;
   its Y is STORED in that one strip (`wviewer::emptied_hold_y`), because carried alone a
   waveform plotted into it was fitted and issue 1945's restored sentence would be untrue.
   Confirm, or have the one call taken out and row NA2221-D4 turned.
2. **Two wraps outside the procs the rulings name**: `wviewer::sharedx_toggle` and
   `wviewer::state_apply` pass `wviewer::sharedx_keep`'s answer through
   `wviewer::empty_keeps_x` (rows NA2221-D3, D7, D7b were red without them: the emptied
   strip came up on the empty-strip window under Shared X). `state_apply` is the core of
   `u` and `U`: a closing read of that one line is worth its minutes.
3. **Carried is not for ever** (issue 2221, Limits): another result shown from the results
   bar or a saved state loaded puts the emptied strip on the window of an empty strip,
   by the code. Leave, or a card. (CLOSED by the second repair pass, ruling 1: at those
   doors the X is written back.)
4. **Two rows of other issues' suites were turned by their SETUP** (TR8 of the suite of
   issue 1945, YD1 of the suite of issue 1971: one move added so that the strip stores
   its windows again; expectations untouched, green on the hand-back's code too). Ruling
   2a made them red; say if they should stand another way.
5. (Before `## N2 taken in`:) N2 stays out (an open card "yours by name"), the parked
   patch is ready. It was taken in afterwards by the driver's rulings: that section.
6. The look of issue 2222, Open 2, is owed and not filed (its steps are above): file it.
   Its step 3 changed in the second repair pass (no click since card N2).
7. The two sentences for the page of rule 1780 are in "Repair pass".

After the second repair pass:

8. **Ruling 1, one thing beyond its words**: under Shared X, when the emptied strip is not
   the first of its sub-window, its X is written into the first strip too if that one
   holds none (the others are drawn on the first strip's X; rows NA2221-X1 for the
   variants "Shared X ON" were red without it). From that door on the sub-window is held
   on it, as before issue 2221. Confirm, or have the last block of
   `wviewer::emptied_x_held` taken out and those rows turned.
9. **Ruling 4, one departure from its letter**: the answer of `wviewer::foreign_key` is
   unchanged; whether a binding took the key is carried beside it (`keytook`) and read by
   `wviewer::key_door` for a toplevel alone. A schematic window and the C door are as they
   were. Confirm, or say that a key the viewer has no use for should fall through to the
   sheet too (it would start the editor's commands with the pointer over the plot).
10. **Two cards for the round's page** (issue 2221, Open 2 and Open 3; the closing read's
    F9 and F4), with the driver's recommendations as the rulings give them.
11. **The owed rule `viewer_keys_focus_elsewhere` stays open with the user**; nothing of
    mine reads as an answer to it any more (issue 2220's second paragraph, finding F1).

## Files (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1945-waveform-viewer-a-trace-onto-an-empty-strip-an-emptied-strip-and-two-older-defects-of-undo.md
 M doc/claude/issues/2161-waveform-viewer-one-key-keeps-only-the-strips-of-the-selected-waveforms.md
 M doc/claude/specs/graph_markers.md
 M doc/waveform_viewer_guide.html
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_add_graph_undo.tcl
 M tests/headless/test_wave_axis_undo_and_follow_1971.tcl
 M tests/headless/test_wave_empty_strip_and_undo_1945.tcl
 M tests/headless/test_wave_grid.tcl
 M tests/headless/test_wave_overlay_latest_1780.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2220-after-a-run-started-in-the-ase-l-window-a-key-of-the-waveforms-window-answers-with-no-click.md
?? doc/claude/issues/2221-waveform-viewer-a-delete-leaves-the-windows-of-the-strips-that-stay.md
?? doc/claude/issues/2222-waveform-viewer-clear-all-is-one-undo-step-and-only-ctrl-d-itself-answers.md
?? doc/claude/left_1915_batch/receipts/R12-NA-fix.md
?? tests/headless/test_ase_viewer_keys_2220.tcl
?? tests/headless/test_wave_clear_all_undo_2222.tcl
?? tests/headless/test_wave_delete_keeps_windows_2221.tcl
```
(and ` M src/ase_window.tcl` since N2 was taken in)

(After the last pass too: 21 lines.)

(After the second repair pass `git status --porcelain` has 21 lines: the twenty above and
` M src/ase_window.tcl`. The pass added and removed no file.)

## The driver's own check (after the last pass)

Run by the driver in this copy on 12 December 2026 between 04:26 and 04:38, one process
tree, on a private display, after reading the last pass's diff:

- `make -C src`: rc 0.
- The item's seven suites on the three arms (`--nogui`, the display, `--logdir`): 21 runs,
  every one `PASS`.
- Eleven suites of the viewer's and the keys' family on the display: every one `PASS`.
- Six fences on `--nogui` (the lists, the quiz, the stamp, the litter and the home rows):
  every one `PASS`.
- `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.
- `check_lists.tcl`: ok.
- No autosave file of this copy's sheets left behind.

The outputs are in the round's folder, `own/NA_a.out`, `own/NA_b.out` and `own/NA_c.out`.
