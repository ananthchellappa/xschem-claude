# R12-N1: Waveform Viewer, one key keeps only the strips of the selected waveforms (issue 2161)

Item N1 of the twelfth round of the batch of issue 1915: the user's own wish of 10 December
2026. Builder's receipt. Copy `/home/analog/g12n1` (a linked worktree at the
round's base `5482231da`); nothing committed. Probes, logs and the rehearsal of the look
card: `/home/analog/gbs15/R12/N1/` (`logs/summary.txt` has one line per run).

Verdict: **done. The key (Alt-Shift-D), the menu entry, the suite on its three arms and at 1366x768, the quiz question, the guide's row, the issue file; the look card rehearsed off screen at both sizes. Findings: 2 medium (both older and beside the item), 2 low**

**Which key was built: Alt-Shift-D** (the user's first choice; shown free in a viewer before
anything was changed, stock settings and the user's). The fallback Ctrl-Alt-D was not needed,
and it was NOT free: in a viewer it is Clear All (below, "The key").

## Procs and C functions changed or added (full names)

No C function. All in `src/wave_viewer.tcl`:

Added, directly after `wviewer::clear_target_subwin_at`:

- `wviewer::keep_strips` (the strips that stay by number, optional token): the removal.
  One undo step, one rebuild that carries the view of the strips that stay, one line of the
  session log (its own call). Modelled on `wviewer::close_subwin`; from
  `wviewer::delete_items` it takes the care of the strip worked on last and of a target
  that was never set, and it adds the step's own view (item 3 below).
- `wviewer::keep_selected_strips` (optional token): reads the selection of the tab in view
  (`wviewer::selection_pairs`, inside the loan `wviewer::enter_ctx` / `wviewer::leave_ctx`),
  and calls `wviewer::keep_strips` with the strips that hold a selected waveform, or says
  one sentence (`wviewer::echo`, `wviewer::status_note`) and changes nothing.
- `wviewer::keep_selected_strips_at` (the canvas of the key): the binding's door.
- `wviewer::keep_note_none` (no argument; repair pass 2): the sentence of a press with
  nothing selected, in one place.
- `wviewer::keep_note_followed` (token; repair pass 2): takes that one sentence off the
  status line when a waveform of the window is selected; 1 when it did. Never throws.

Changed:

- `wviewer::install_default_binds`, two blocks, additions only:
  1. at its top, before the `<Control-Key-d>` lines: `bind WaveViewer <Alt-Shift-Key-D>`
     and, through the variable `wv_keep`, `<Alt-Shift-Key-d>` (the Caps Lock form), both
     `{wviewer::keep_selected_strips_at %W; break}` (the first cut);
  2. INSIDE the `if` that installs the default of `<Control-Key-d>`, after its `bind`
     line: `foreach wv_alt {<Control-Alt-Key-d> <Control-Alt-Shift-Lock-Key-d>
     <Control-Alt-Shift-Lock-Key-D>}`, each bound to `{continue}` if nothing is bound
     there (repair pass 2; moved inside the `if` in the last pass, so that a settings
     file's own `<Control-Key-d>` keeps its Alt presses).
  The line of `<Control-Key-d>` itself and its script are the base's, unchanged.
- `wviewer::strip_drag_release`: four lines added directly before its last
  `catch {wviewer::readout_refresh $token}`: the call
  `catch {wviewer::keep_note_followed $token}` and its comment (repair pass 2). Its
  other caller, `wviewer::strip_release_modified`, reaches the call through it.
- `wviewer::build_menubar`: ONE entry added to the Graph menu, directly above
  `Clear SubWin`: `-label {Keep Selected Only} -accelerator Alt+Shift+D`.

Not changed, and relied on: `wviewer::capture_live_view_state`, `wviewer::view_take`,
`wviewer::view_keep`, `wviewer::step_view`, `wviewer::push_undo`, `wviewer::state_apply`,
`wviewer::remove_graphs`, `wviewer::index_after_removal`, `wviewer::target_clamp`,
`wviewer::worked_strip`, `wviewer::strip_worked`, `wviewer::markers_sweep_numbers`,
`wviewer::wavehl_after_strip_removal`, `wviewer::regenerate`, `wviewer::selection_pairs`,
`wviewer::enter_ctx`, `wviewer::leave_ctx`, `wviewer::status_note`, `wviewer::echo`,
`wviewer::key_filter`, `wviewer::key_chord`, `wviewer::foreign_key`,
`wviewer::install_case_binds`. `wviewer::delete_items` is NOT used (below, item 3).

`git diff 5482231da -- src/wave_viewer.tcl` has four hunks at its default context (five
with `-U0`: the two blocks of `wviewer::install_default_binds` apart), in four procs'
places; all are additions only, no line of the base is changed or removed. (This list is
of both passes and the last one.)

## What is built

1. **The key and the menu entry** (issue 2161, "What it does now"): Alt-Shift-D in a viewer,
   or Graph > `Keep Selected Only`, takes away every strip of the tab in view that holds no
   selected waveform; a strip that holds one stays whole. One undo step, one line of the
   session log (`wviewer::keep_strips {<the strips that stay>} <viewer>`; a pick of the
   menu's entry that changed nothing writes the entry's own command,
   `wviewer::keep_selected_strips <viewer>`, the rule of every menu pick, and a replay of
   it changes nothing: rows N2161-L1 to L6).
2. **Nothing selected**: nothing changes, no undo step, no log line, and one sentence on the
   viewer's status line and in the Command window:
   `Keep Selected Only: click a waveform first`.
   Every strip holds a selected waveform: the same, with
   `Keep Selected Only: no strip to remove`.
   A press repeated while the sentence stands (the key held down) does not tell the
   Command window again. Both sentences were SHORTENED after the first run at 1366x768:
   the first cut's (`... nothing was selected - click a waveform first`, 65 characters)
   needed 726 pixels of the 683 a viewer has on that screen, so with the pointer on a
   waveform the readout stood and the sentence did not (7 rows red there). Measured with
   `/home/analog/gbs15/R12/N1/probe_fit.tcl` (`logs/probe_fit.1366.log`): the first built
   needs 564 of 683 pixels beside the widest readout of the fixture. The second is four
   characters shorter and was not in that probe; the rehearsal read it on the line at 441
   pixels with no readout behind it.
3. **The removal goes as Close SubWin's does, not as the Delete dialog's**, and this was
   CHANGED after the first cut, on a measurement. The first cut handed the strips to
   `wviewer::delete_items` (the engine of Graph > `Delete...`). Probe
   `/home/analog/gbs15/R12/N1/probe_pin.tcl` (`logs/probe_pin.log`, display arm) then
   showed what that does to the strips that stay: their X and Y windows are WRITTEN into the
   model (`storedX {0 1e-08} storedY {0 1}`), and a run twice as long and twice as high,
   read with Ctrl-R, is shown cut off at 10 ns and 1 V; untouched strips follow it
   (`0..2e-08`, `0..2`). For a key whose use is "run, keep one strip, run again" that is
   the wrong engine. `wviewer::keep_strips` therefore reads the view off the rects
   (`wviewer::view_take`), writes no range, and hands the one rebuild the part that still
   applies (`wviewer::view_keep`): a zoomed strip stays zoomed, an automatic one stays
   automatic. The undo step is given its own view (`wviewer::step_view`, the third word of
   a step, read by `wviewer::state_apply`), so `u` shows every strip on the window it
   showed; without it the strips that came back were fitted again beside a strip still
   zoomed (two rows red in the run of 23:50, green after).
   It is a NEW call of `wviewer::regenerate`: `keep_strips` is entered in `gx_must` of
   `test_wave_grid` (COMMON point 55) with its reason, and rows GX1, GX4, GZP20 and GZP21
   hold it (the fold before the rebuild, the count of call sites, a rebuild that carries
   the view, the view read before the model is written).
4. **The papers of a key of the viewer**: the guide's table of keys
   (`doc/waveform_viewer_guide.html`, one row and one sentence in its Caps Lock note), the
   tip-of-the-day question `wv-keep-selected-only` (topic `Waveform viewer strips`, which had
   five and now has its six), the issue file, a bullet in `doc/claude/TEST_LESSONS.md`
   (section 3: a new default on a binding tag and the chords with more modifiers).
5. **The fences that count the viewer's keys and menu entries**, turned in the same change
   with their reason (COMMON point 68; found by `/usr/bin/grep` for the two procs changed):
   `test_wave_grid` rows GH0 (the guide's counts, 23/18 to 24/19) and GH2b (the defaults
   bound through a variable: `wv_keep` named as the third), `test_wave_sigbrowser` row BT09,
   `test_wave_sigbrowser_i12` row BX13 and `test_wave_sigbrowser_keys` row BK10 (the same
   two counts, each with its `WIDENED IN PLACE` line), `test_wave_add_graph_undo` row AF3
   (the ledger of the Graph menu: `Keep Selected Only` reaches an undo step and a log line),
   `test_wave_grid` list `gx_must` (item 3).

## The key: how Alt-Shift-D was shown to be free (before any change)

`/home/analog/gbs15/R12/N1/probe_key_today.tcl`, run on the unchanged code at 22:08 on 10
December (`probe_key_today.before.log`), real key presses on a viewer of three strips with
one waveform selected, first with stock settings, then after `source src/cadence_style_rc`.
Per chord it prints what Tk would run on every binding tag of the viewer's canvas
(`WvFszCanvas`, the canvas, `WaveViewer`, `Frame`, the toplevel, `all`), what reached the
engine (`xschem callback`), what the Command window was told and what changed. The same
answers with both settings:

| chord in the viewer | before |
|---|---|
| Alt-Shift-D (keysym `D`, Alt+Shift) | nothing: `wviewer::key_filter` forwards no key with Alt, no sequence of `WaveViewer` matched, `all`'s `<Alt-Key>` (`tk::TraverseToMenu`) found no letter in the viewer's menu bar; no menu posted, no window, no change |
| the same with Caps Lock on (keysym `d` or `D`) | nothing |
| Caps Lock, Alt, the D key, no Shift | nothing |
| Alt-d | nothing |
| **Ctrl-Alt-d** (the fallback) | **Clear All**: it matches `<Control-Key-d>`; three strips became one empty strip |
| Ctrl-Alt-Shift-D | the editor's dimming flips (`<Control-Shift-Alt-Key-D>`) |

On the schematic window, the user's settings: Alt-Shift-D ran
`ase::plot_difference_for_current` once (on the untitled sheet of the probe it said `ase:
'<sheet>' is not under a registered library`), Ctrl-Alt-d ran `cadence::deeploc_note` once
(`no remembered location (use Alt-E from a deep view first)`). With the keyboard on the
schematic canvas and the pointer in the viewer's plot (the viewer's context current),
Alt-Shift-D reached neither: `wviewer::key_door` took the key for the viewer, which had no
use for it.

After the change the same probe (`logs/probe_key_today.log`, 23:55) differs from the record
before in these lines and no other (`diff` of the two, the scratch names and clock times
left out): Alt-Shift-D in the viewer now runs `wviewer::keep_selected_strips_at` (keysym `D`
with Alt+Shift, and keysym `d` with Caps Lock: three strips became the one of the selected
waveform, one undo step; the next press says `Keep Selected Only: no strip to remove`); the
later presses of the same probe start from that one strip; with the keyboard on the
schematic canvas and the pointer in the viewer's plot the viewer says its sentence (before:
nothing); and one diagnostic line of a timer (`window_report viewer-open+`, 700 ms after a
viewer opens) fell into another press's lines. The schematic window's two keys read the
same in both records: Plot Difference once, the location note once, the viewer unchanged.

## Rows and how each was seen red

Suite `tests/headless/test_wave_keep_selected_2161.tcl`, registered in `hcases` and
`dcases` before `test_no_untitled_litter`. Seen red by running the suite on the code before
the change through `XSCHEM_SHAREDIR=/home/analog/gbs15/R12/N1/before_src` (the files of
`src/` of the copy with `wave_viewer.tcl` and `startup_quiz_bank.tcl` of `HEAD`): 33 rows red
of 56 in the first cut of the suite (`logs/RED_before.gui.log`). The suite as it stands (the rows added after the first
cut: the markers, Shared X, the repeated press, the refused read, the two "stays automatic"
rows, the sentence beside the readout, the command typed by number, the lines of the menu's
entry in the session log) was run on the code before again as rows were added: at 23:53
`36 FAILED (26 passed)` (`logs/RED_before2.gui.log`), at 00:19 on the display arm `RESULT:
39 FAILED (26 passed)` (`logs/RED_before3.gui.log`) and at 00:23 with the session log on
`RESULT: 42 FAILED (29 passed)` (`logs/RED_before4.logdir.log`). The red rows are every row
that names the command, the sentence, the strips left, the undo step, the log's line and
the key in a viewer; the menu band counts once, stopping at the entry that is not there.
The one row added after those runs, `N2161-E the suite leaves nothing behind`, is green
before and after on purpose.

Three reds after the first cut, and what each changed:

| run | red | what it was | repair |
|---|---|---|---|
| 23:40, 1366x768 | 7 rows on the sentence | the 65-character sentence did not fit a 683 pixel viewer beside the readout, so the readout stood and the sentence did not | both sentences shortened (`probe_fit`) |
| 23:40, every display arm | the row of the markers | the ROW was wrong: it took the answer of `xschem graph_marker add_at` for the marker's number | the row reads markers 1 and 2 by number |
| 23:50, after the engine changed | `u gives the four strips back ...` and the Shared X row | the step held no view: `u` gave the strips that had gone back fitted again, beside the zoomed one | the step holds its own view (`wviewer::step_view`) |

And one that no run of the first cut showed, because no row asked: the Delete engine fixed
the windows of the strips that stay (item 3 of "What is built"). The row `N2161-S A STRIP
NOBODY ZOOMED STAYS AUTOMATIC` asks now; on the first cut it reads `storedX {0 1e-08}`
(`logs/probe_pin.log`, the `key` blocks, taken on the first cut at 23:40).

Rows that are GREEN before and after ON PURPOSE (they hold the change to what was there):
the fixture rows; N2161-K `Ctrl-Alt-Shift-D ... still the editor's dimming switch`,
`Ctrl-Shift-D is still Clear SubWin`, `Ctrl-d is still Clear All`, `Alt-d`, `Caps Lock on and
NO Shift`, and the three presses with Caps Lock on and Ctrl-Alt (their expected value is
what the code before did, measured there: with Shift held the press is Clear All, with no
Shift it flips the dimming); N2161-D the two rows of the user's keys on the schematic window
(Plot Difference once, the location note once, the viewer untouched); N2161-A the row of the
profile's lines.

## What was run (one process tree at a time, each behind the guard)

Every run below started after the last change of the product's code (`src/wave_viewer.tcl`,
23:52:06 on 10 December) and, for this item's suite, after the last change of the suite
(00:26 on 11 December). Display arm: a private Xvfb with openbox, 1920x1080 unless said.
`logs/summary.txt` has every line; `logs/<suite>.<arm>.<after|before>.<screen>.log` the
runner's output of each.

| suite | arm | started | verdict line |
|---|---|---|---|
| `test_wave_keep_selected_2161` | display | 00:26:51 | `RESULT: ALL PASS (70 checks)` |
| `test_wave_keep_selected_2161` | display at 1366x768 | 00:27:05 | `RESULT: ALL PASS (70 checks)` |
| `test_wave_keep_selected_2161` | --logdir | 00:26:35 | `RESULT: ALL PASS (76 checks)` |
| `test_wave_keep_selected_2161` | --nogui | 00:27:19 | `RESULT: ALL PASS (6 checks)` |
| `test_wave_keep_selected_2161` | display, ON THE CODE BEFORE | 00:19:05 | `RESULT: 39 FAILED (26 passed)` |
| `test_wave_keep_selected_2161` | --logdir, ON THE CODE BEFORE | 00:23:26 | `RESULT: 42 FAILED (29 passed)` |
| `test_wave_grid` | display | 23:57:05 | `RESULT: ALL PASS (781 checks)` |
| `test_wave_grid` | --logdir | 00:14:49 | `RESULT: ALL PASS (781 checks)` |
| `test_wave_grid` | --nogui | 00:24:12 | `RESULT: ALL PASS (524 checks)` |
| `test_wave_add_graph_undo` | display | 23:59:22 | `RESULT: ALL PASS (32 checks)` |
| `test_wave_add_graph_undo` | --logdir | 00:15:04 | `RESULT: ALL PASS (32 checks)` |
| `test_wave_add_graph_undo` | --nogui | 00:24:28 | `RESULT: ALL PASS (22 checks)` |
| `test_wave_viewer` | display | 23:59:24 | `RESULT: ALL PASS (535 checks)` |
| `test_wave_viewer` | --logdir | 00:15:52 | `RESULT: ALL PASS (538 checks)` |
| `test_wave_viewer` | --nogui | 00:16:27 | `RESULT: ALL PASS (59 checks)` |
| `test_selection_dim_1769` | display | 00:00:04 | `RESULT: ALL PASS (92 checks)` |
| `test_ase_plot_difference_1727` | display | 00:00:18 | `RESULT: ALL PASS (209 checks)` |
| `test_wave_casemode` | display | 00:02:05 | `RESULT: ALL PASS (134 checks)` |
| `test_wave_sigbrowser_keys` | display | 00:04:07 | `RESULT: ALL PASS (49 checks)` |
| `test_wave_sigbrowser_keys` | --logdir | 00:15:05 | `RESULT: ALL PASS (49 checks)` |
| `test_wave_sigbrowser_keys` | --nogui | 00:04:13 | `RESULT: ALL PASS (25 checks)` |
| `test_wave_sigbrowser` | --nogui | 00:04:10 | `RESULT: ALL PASS (154 checks)` |
| `test_wave_sigbrowser_i12` | --nogui | 00:04:12 | `RESULT: ALL PASS (40 checks)` |
| `test_issue_stamp` | --nogui | 00:24:29 | `RESULT: ALL PASS (102 checks)` |
| `test_registered_banner_1626` | --nogui | 00:27:21 | `RESULT: ALL PASS (10 checks)` |
| `test_home_isolation` | --nogui | 00:28:07 | `RESULT: ALL PASS (123 checks)` |
| `test_no_untitled_litter` | display | 00:25:14 | `RESULT: ALL PASS (21 checks)` |
| `test_no_untitled_litter` | --nogui | 00:07:36 | `RESULT: ALL PASS (21 checks)` |
| `test_wave_subwindows` | display | 00:07:49 | `RESULT: ALL PASS (610 checks)` |
| `test_wave_undo_view_1781` | display | 00:09:32 | `RESULT: ALL PASS (50 checks)` |
| `test_wave_undo_follows_view_2085` | display | 00:09:39 | `RESULT: ALL PASS (33 checks)` |
| `test_wave_undo_row_rule_2086` | display | 00:09:47 | `RESULT: ALL PASS (51 checks)` |
| `test_wave_empty_strip_and_undo_1945` | display | 00:09:56 | `RESULT: ALL PASS (70 checks)` |
| `test_wave_axis_undo_and_follow_1971` | display | 00:12:08 | `RESULT: ALL PASS (68 checks)` |
| `test_wave_axes_form_strip_2142` | display | 00:14:15 | `RESULT: ALL PASS (64 checks)` |
| `test_wave_fit_zoom_undo_1922` | display | 00:14:35 | `RESULT: ALL PASS (161 checks)` |
| `test_startup_quiz` | --logdir | 00:15:09 | `RESULT: ALL PASS (725 checks)` |
| `test_startup_quiz` | --nogui | 00:24:16 | `RESULT: ALL PASS (640 checks)` |

No red on the code after the change. `skip:` lines read: this suite on the display arm
with no log, `N2161-L rows -- the session log is off here` (they run on the `--logdir`
arm, above); on `--nogui`, the display bands and the log band. In the family:
`test_selection_dim_1769` T5 and Q4, `test_wave_fit_zoom_undo_1922` FL8 FL9 FL12,
`test_wave_axes_form_strip_2142` its L rows, `test_ase_plot_difference_1727` GL (each: no
session log on that arm), and `test_no_untitled_litter` G1 (a row of the full regression
only: it reads the display lane's startup folder). This suite's own last row
(`N2161-E the suite leaves nothing behind`) reads the same thing for itself on every
display run: the schematic window's sheet not marked modified, no autosave file in the
startup directory.

Not run: the full regression (the driver's), and no suite of the family on an arm the
table does not name.

## What changed that nobody asked for

Measured against the code before (the probe, and the rows above that are green before and
after):

1. **With the pointer resting in the viewer and the keyboard left in the schematic window**
   Alt-Shift-D now takes the strips away. Before, the same press did nothing (the viewer took
   the key, as it takes every key in that state, and had no use for it; the schematic's Plot
   Difference did not start then either). Row N2161-D, last check. Confirm card C2.
2. In a viewer, Tk's own `<Alt-Key>` binding of the tag `all` (the menu traversal) no longer
   runs for this chord, because the viewer's binding ends the event. It found nothing in the
   viewer's menu bar before.
3. The Graph menu is one entry longer: `Clear SubWin` and everything under it moved down by
   one.
4. Nothing else of the viewer's keys: Ctrl-d, Ctrl-Shift-D, Ctrl-Alt-Shift-D and the Caps Lock
   forms go where they went (rows N2161-K, with real keys).

## Neighbouring states tried

With real keys on the display arm, each a row of the suite unless said:

- nothing selected (four strips; a tab with other strips; a second viewer window whose
  selection is not this window's); the key repeated three times (a key held down);
- one waveform selected; two on two strips; a waveform on every strip; a waveform
  selected by a real click on its curve (the strip on a Log X);
- a strip zoomed with a right-button box, then the key, then `u`; `u` and `U` walked until
  nothing changes; Shared X on with a box drawn first;
- a strip nobody zoomed, the key, then a run twice as long and twice as high read with
  Ctrl-R; the same with a zoomed strip, against the same with no key pressed;
- the target strip one that goes, and one that stays; a marker on a strip that stays and
  one on a strip that goes, then `u`;
- two sub-windows, the selected waveform in the second (the first goes whole);
- the second tab in view while the first holds the selection; the key in the second tab;
- the menu entry with the schematic window current; the command while another command
  holds the schematic window (its mark up);
- a setup with two outputs, a run in multi-plot mode, the key, the next run;
- Graph > `Axes...` left up on a strip the key takes away;
- both keysym cases, Caps Lock on with and without Shift, Alt-d, Ctrl-Alt-Shift-D,
  Ctrl-Shift-D, Ctrl-d, and Caps Lock with Ctrl-Alt and the D key (three forms);
- the user's settings sourced: the two schematic keys, the key in the viewer, and the
  pointer in the viewer with the keyboard left in the schematic window;
- with the session log on (`--logdir`): the lines written, and a replay on a viewer with
  nothing selected.

## The user's form

The look card was typed from its first line in a fresh start, off screen, at 1366x768 and
at 1920x1080 (`/home/analog/gbs15/R12/N1/reh/`: `run.sh` starts the card's own start line
through the copy's `gated_xschem.sh` in a throwaway HOME that is a copy of the user's
settings, the Tip of the day up, `./sky130A/run.sh` sourcing `src/cadence_style_rc` as it
does for the user; `sc/n1.tcl` presses the card's steps with real pointer and key events
given to the window that holds the keyboard; `logs/n1_<width>.txt` is the record, `shots/`
the pictures). The bench is the copy's own `sky130A` example `tb_bandgap` with its saved
state `ngspice_state1`; each rehearsal ran it twice (two simulations of about 18 s, one at
a time, two threads).

What the rehearsal changed in the card and in the item:

- **The keyboard after a run** (finding F4): the first rehearsal pressed Alt-Shift-D with
  the pointer on the plot and no click, as the first card said. The key went to the ASE-L
  window and nothing was said. The card's step 3 now clicks the plot first and says why;
  the issue's Limits say it too.
- **The strips' names**: the card names what the legends read (`Icc`, `ENN`), not the
  expressions the model holds (`i(v2) -1 *`, `EN_N`), and says that the state brings two
  strips of its own which a run does not plot again.
- **The sentence at 1366x768**: the first cut's sentence was not on the status line there
  (item 2 of "What is built").

Three rehearsals at each size, and what each showed (`reh/logs/`):

| pair | card's step for "nothing selected" | what it showed |
|---|---|---|
| first (23:55, `n1_*.first.txt`) | pointer onto the plot, Alt-Shift-D | the keyboard was on the ASE-L window: nothing happened, nothing said (F4) |
| second (00:16, `n1_*.second.txt`) | a click on an empty place of the first strip, then the key | at 1920x1080 the sentence, with the readout; at 1366x768 the click fell on the strip's name row and SELECTED its waveform (a click anywhere on that row does), so the key kept that strip |
| third (00:19) | Graph > `Keep Selected Only` | the sentence at both sizes; the card as it stands |

So the card's step 3 uses the menu, which needs neither the keyboard on the plot nor an
empty place to click; steps 4 to 6 use the key after a click on a waveform, which is the
user's road. The session log of the last rehearsal (`reh/logs/session_Xschem.log.8.txt`,
moved there from `/tmp`, where the product writes it) holds for the card's steps:
`wviewer::keep_selected_strips <viewer>` (step 3, the menu's own line),
`wviewer::keep_strips 1 <viewer>` (step 4), `wviewer::undo <viewer>` (step 5),
`wviewer::keep_strips 2 <viewer>` (step 6).

## Gaps I know of

- **Not tried**: a strip of digital waveforms (a bus); Alt-Shift-P's overlay of a kept
  run; a tab whose strips track a dataset (`t`); the signal browser pane open; Graph >
  `Delete...` left up (only `Axes...` was); a viewer with more strips than fit its
  window. (A strip kept on an earlier run, `v(x1.net3)@<time>`, and a strip with no curve
  were in the rehearsal's state: both went with the key and came back at `u`; no row.) The removal reads none of these (it takes whole
  strips by number and carries the view rect to rect), but no row says so.
- **The trace highlights** (the `9` key) of a strip that goes do not come back at `u`:
  the viewer keeps them outside every undo step (`wviewer::history_step` clears the set).
  Said in the issue's Limits; not a row.
- **The form left up** is compared with Graph > `Delete...` of the same strips and found
  the same (`no such graph '3'`); it is not cured (issue 2142).
- **The user's own screen** has not been looked at: the look card was rehearsed off
  screen at two sizes (below), which is not a look.
- **Seen red**: every row of the first cut was seen red on the code before the change.
  The rows added later (the markers, Shared X, the repeated press, the refused read, the
  two "stays automatic" rows) were seen red the same way in the run named under "What was
  run"; the first "stays automatic" row was also red on the FIRST CUT of this item (the
  Delete engine: `logs/probe_pin.log`, `key` lines), which is why the engine changed.
- **A registered suite beside this one was not run on every arm** when the machine was
  loaded: the list under "What was run" says which ran where.

## Findings

### F1 (medium, older, beside the item) Graph > `Delete...` and the Delete key fix the windows of every strip they leave

`wviewer::delete_items` takes the full fold (`wviewer::capture_live_graph_state`) and the
model keeps what it wrote: after a delete of any strip or waveform, every strip that stays
has its X and Y windows stored. A later run that is longer or higher, read with Ctrl-R, is
shown cut off where the old one ended; strips of a viewer nobody deleted in follow it.
Measured: `/home/analog/gbs15/R12/N1/logs/probe_pin.log`, the `delete` blocks
(`storedX {0 1e-08} storedY {0 1}`, and after the longer run `drawnX {0 1e-08} drawnY {0
1}`; the `none` blocks show `0..2e-08` and `0..2`). Issue 1945 made the UNDO POINT of such
a command automatic again (`wviewer::push_undo`, `foldnote`); the model after the command
is still fixed. `test_wave_grid` lists `delete_items` in `gx_pre` ("the view is frozen
into the model first"), so the fence holds it that way on purpose. Not touched here; this
item's key goes the other way (item 3 of "What is built").

### F2 (low, older) Caps Lock on, Ctrl-Alt-Shift-D in a viewer is Clear All

Without Caps Lock that chord flips the editor's dimming (`<Control-Shift-Alt-Key-D>`).
With Caps Lock on and Shift held (either keysym) the Caps Lock rule of the Ctrl letters
reads the press as Ctrl-d: Clear All, which has no undo step. Measured on the code before
the change (`probe_key_today.before.log`); the suite holds the code after to the same
(`::KS_CAPS_CTRL_ALT`), so the row is a record of the oddity, not a wish.

### F3 (low, older) Ctrl-Alt-D in a viewer is Clear All

The user's fallback key. A binding matches a key that carries more modifiers than it
names, and `<Control-Key-d>` is Clear All (no undo step). With the user's settings
Ctrl-Alt-D is the location note on the schematic window; pressed with the pointer in a
viewer it empties the viewer. Not changed.

### F4 (medium, older, on the user's road) after a run the keyboard is on the ASE-L window, and no key of the viewer answers there

Found by the rehearsal of the look card in the user's form (`reh/logs/n1_1366.first.txt`,
step 2): after Simulation > `Netlist and Run` the keyboard stays on the ASE-L window. With
the pointer moved onto the Waveforms plot and NO click, Alt-Shift-D went to the ASE-L
window: no strip changed and no sentence was said, on the viewer's status line or in the
Command window. Measured for this key; by the code it is so for every key of the viewer
(the door that hands a viewer key on stands on the schematic windows, `wviewer::key_door`;
the ASE-L window has none). The
user's road goes through a click on a waveform, which puts the keyboard on the plot, so
the key works there (steps 3 to 5); the press with nothing selected is the one that says
nothing unless the plot was clicked first. Not changed: a door on the ASE-L window would
give every viewer key a new place to answer, which is a choice about the viewer's keys and
not this item's. The look card clicks the plot first and says why.

## What the driver must decide

1. **F1**: file `wviewer::delete_items`' fixed windows as an issue of its own, or leave it.
2. **The engine** (item 3 of "What is built"): the key goes as `Close SubWin` goes
   (windows not written, a strip stays automatic), not as `Delete...` goes. Taken on the
   measurement; say if the Delete way was meant.
3. **A new command in the session log**: `wviewer::keep_strips {numbers} <viewer>`. A log
   written by this build replays only on a build that has the command.
4. **The wording of the two sentences**, shortened to fit a 683 pixel viewer beside the
   readout: `Keep Selected Only: click a waveform first` and `Keep Selected Only: no strip
   to remove`.
5. **Cards C1, C2, C3** (confirm) and the LOOK card go on the round's page.
6. **F2, F3**: record or leave.
7. **F4**: a card of its own (should the viewer's keys answer while the pointer is over its
   plot and the keyboard is still on the ASE-L window, as they do from the schematic
   window?), or leave.

## Decisions that are the user's

None of these was built beyond the narrower reading; each has a card below or a finding
above.

- Whether a kept strip stays whole (C1), whether the key answers from the schematic window
  while the pointer rests in the viewer (C2), whether the press with every strip selected
  speaks (C3).
- The wording of the two sentences.
- Whether the viewer's keys should answer while the keyboard is still on the ASE-L window
  after a run (F4): not built, no card written by me; the driver's item 7.
- Whether Graph > `Delete...` should leave the strips it keeps automatic, as this key does
  (F1): not touched.

## Cards (the one list)

### C1 (confirm) the strip stays whole

- **Built**: a strip that holds at least one selected waveform stays with ALL its waveforms.
- **The other reading**: only the selected waveforms stay; the unselected waveforms of a
  kept strip go too (then the key is "delete everything that is not selected").
- **Why built so**: the user's words, "leave only those strips hosting the selected
  waveforms", and the driver's ruling.
- **Cost of the other**: small to medium (`wviewer::keep_strips` would take the unselected
  waveforms of a kept strip out in the same step, with the markers on them; still one undo
  step and one log line, which then names waveforms too).

### C2 (confirm) your Plot Difference key, with the pointer over the Waveforms window

(Written anew in repair pass 2, ruling R1: as built, not narrowed.)

- **What the chord is**: Alt-Shift-D is YOUR Plot Difference key on the schematic window
  (`src/cadence_style_rc`). With the pointer resting over a Waveforms window it is the
  viewer's key now, also when the keyboard was left in the schematic window. Before this
  issue the chord did nothing there: Plot Difference never started in that state (measured
  before the change).
- **What it takes**: a waveform selected earlier in that Waveforms window is all it takes:
  the press removes every strip with no selected waveform. One `u`, the pointer still over
  the Waveforms window, gives the strips back.
- **Why built so**: every key of the viewer goes by the pointer (`wviewer::key_door`,
  `wviewer::foreign_key`): Ctrl-D, `e`, `u` and the rest.
- **The other way**: the key answers only with the keyboard in the viewer (after a click
  in it).
- **Cost of the other**: small to build. It makes this the one key of the viewer that does
  not answer by the pointer, and after any click on the sheet the plot must be clicked
  again before the key answers.

### C3 (confirm) a press with every strip selected says a sentence

- **Built**: `Keep Selected Only: nothing else to remove` (the words of repair pass 2,
  ruling R4; before: `no strip to remove`). A key held a moment too long ends on this
  line too: its first press took the strips away, each repeat finds every strip selected.
- **The other way**: nothing is said (the brief names the sentence of "nothing selected"
  alone). Built because a press that shows nothing says so everywhere else in the viewer
  (issue 1971, the user's answer of 7 December).

### C4 (confirm) Ctrl-Alt-D does nothing in a Waveforms window

(New in repair pass 2, ruling R2.)

- **What it was**: Ctrl-Alt-D is YOUR location-note key on the sheet, and the fallback you
  named for this feature. Pressed with the pointer over a Waveforms window it was the
  viewer's Clear All: every strip gone, and no `u` brings them back (Clear All makes no
  undo step).
- **Built**: a press of Ctrl-D that carries Alt takes no strip away in a viewer, with
  Caps Lock or Num Lock on too. Ctrl-Alt-D does nothing there. Ctrl-D alone, Graph >
  `Clear All`, Ctrl-Shift-D (`Clear SubWin`) and Ctrl-Alt-Shift-D (the dimming switch)
  are as they were. The location note on the sheet, the pointer over the sheet, is as it
  was.
- **With Caps Lock ON the two chords change places, as they always did in a viewer**
  (issue 1769's rule of the letter as typed): Ctrl and Alt and the D key with NO Shift is
  the dimming switch, as before; the same three WITH Shift is the press that does
  nothing now (it was Clear All). Neither takes a strip.
- **A settings file that binds Ctrl-D on the viewer's tag itself** keeps what it had:
  there Ctrl-Alt-D runs the settings' own script, as before this issue. The
  Cadence-style profile binds no key on that tag (row N2161-A); its recipes for doing so
  are comments.
- **The other way**: leave it: Ctrl-Alt-D clears a viewer, as Ctrl-D with any further
  modifier did.
- **Cost of the other**: none (three bindings come out).
- **Not in this card**: that Clear All makes no undo step (not changed here).

### LOOK (the user's own screen)

(Steps 2 and the schematic step corrected, a step for Ctrl-Alt-D added, and the card typed
again in a fresh throwaway HOME at 1366x768, in repair pass 2: ruling R8.)

**What to look at**: Alt-Shift-D in the Waveforms window after a run, on your own screen
and with your own keys; and that Ctrl-Alt-D no longer empties the Waveforms window.

1. In a terminal at the root of the tree:
   `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   Close the Tip of the day with its `Close`.
2. Schematic window: Tools > `Launch ASE-L`. ASE-L window: Session > `Load State`, click
   `ngspice_state1`, `OK`. Then Simulation > `Netlist and Run`, and wait for `Status: Ready`
   (about 15 seconds). The Waveforms window shows seven strips: `TEMPERAT`, `Icc`, `START`,
   `ENN`, `VBG` (the setup's outputs) and two of the state's own, `v(x1.net3)` and
   `v(x1.x1.net6)` (the last one in red, with no curve).
3. **Nothing selected.** Waveforms window: Graph > `Keep Selected Only` (the entry shows
   `Alt+Shift+D`, right above `Clear SubWin`). **Expect**: the seven strips are as they
   were, and the status line at the bottom of the Waveforms window reads `Keep Selected
   Only: click a waveform first` behind `Plot: multi`. (The menu, not the key, for this
   step: after a run the keyboard is still on the ASE-L window, and a click anywhere on a
   strip's name row selects its waveform.)
4. **One waveform.** Click the green curve of the second strip (`Icc`); it turns bold, the
   keyboard is on the plot now, and the sentence leaves the status line (it has been
   followed). Press Alt-Shift-D. **Expect**: that strip alone is left, as tall as the
   window, on the X and Y it showed.
5. Press `u`. **Expect**: the seven strips again, the curve of `Icc` still bold.
6. **Your location-note key over the Waveforms window.** The pointer still over the plot,
   press Ctrl-Alt-D. **Expect**: nothing happens; the seven strips stay. (Before, this
   emptied the Waveforms window, and `u` did not bring the strips back.)
7. **The menu.** Click the curve of the third strip (`START`). Waveforms window: Graph >
   `Keep Selected Only`. **Expect**: the strip `START` alone.
8. **The next run.** ASE-L window: Simulation > `Netlist and Run`. **Expect**: the five
   strips of the setup's outputs again, and no waveform bold: to keep one strip again,
   click its waveform again. (The two strips the state had of its own are not the setup's
   and are not plotted by a run.)
9. **Your key on the schematic window is as it was.** Bring the schematic window to the
   front first (on a small screen it lies under the ASE-L, Simulation Log and Waveforms
   windows: click its title bar or its button on the taskbar). Click on an empty place of
   the sheet, press Alt-Shift-D: Plot Difference asks for its two nets, as before. Press
   Escape.
10. To leave: schematic window, File > `Quit Xschem`; `No` at a question, if one comes.
    The run wrote its netlist and results into `~/.xschem/simulations/` as every run of
    this bench does.

**Say**: right as it is / the sentence should read otherwise / a strip should not stay
whole (card C1) / Ctrl-Alt-D should clear the Waveforms window as it did (card C4) /
something else.

**Tried off screen, the card as it stands above** (typed from the first line, the copy's
own build, a FRESH throwaway HOME made for this one run from the kept copy of the user's
settings, 1366x768 under openbox; 02:46 to 02:47 on 11 December,
`/home/analog/gbs15/R12/N1/reh/logs/n1b_1366.txt`, `exit=0`, no probe error):
step 2 seven strips, the legends reading `TEMPERAT`, `Icc`, `START`, `ENN`, `VBG`,
`v(x1.net3)` and, in red with no curve, `v(x1.x1.net6)` (picture
`reh/shots/n1b_1366_s1.png`); the run took 11 seconds there; step 3 seven strips
unchanged and the status line `Plot: multi    Keep Selected Only: click a waveform first`
(466 of 683 pixels, the label at screen 61,741 to 744,765 of 768: in view); step 4 after
the click and before the key the status line reads `Plot: multi` alone, then one strip
(`Icc`), its waveform still the selected one; step 5 seven strips, the waveform of `Icc`
selected; step 6 Ctrl-Alt-D with the keyboard on the plot: seven strips, the same
waveform selected, nothing on the status line; step 7 the strip `START` alone, the entry
reading `Keep Selected Only` with `Alt+Shift+D`; step 8 five strips after the next run,
nothing selected; step 9 the schematic window second from the bottom before (under the
Library Manager, ASE-L, Simulation Log and Waveforms windows), on top after it was
raised, Plot Difference's two-net mode on, off after Escape; step 10 xschem ended,
nothing left in the tree (`git status` the same before and after). Beside the card, after
step 9: the pointer moved from the sheet onto the plot of the Waveforms window with no
click (the probe raised the Waveforms window for it, and read the keyboard on the plot
after that) and Ctrl-Alt-D typed: the five strips stay and the sheet is not modified.
That press went by the keyboard in the plot, NOT by the door of the schematic window;
the door form is held by rows N2161-C and N2161-D, not by this rehearsal.

The first cut's rehearsals (the card before these corrections, a HOME kept across
rehearsals; `reh/logs/n1_1366.txt` and `n1_1920.txt`, 00:19 to 00:21) stand as they were.
The corrected card was not typed at 1920x1080.

## Join

(Brought up to date in repair pass 2, 02:43 on 11 December, and for the one moved block
in the last pass, 03:17; the copies named were read, never written.)

Line numbers are of this copy (`git diff 5482231da -- src/wave_viewer.tcl`), measured
after the last edit of repair pass 2:

- **`src/wave_viewer.tcl`: four hunks, additions only** (no line of the base changed or
  removed):
  1. after `wviewer::clear_target_subwin_at` (base line 11857): the procs
     `wviewer::keep_strips` (line 11895 here), `wviewer::keep_selected_strips` (11981),
     `wviewer::keep_selected_strips_at` (12021), and, new in pass 2,
     `wviewer::keep_note_none` (12027) and `wviewer::keep_note_followed` (12035), with
     their comments;
  2. new in pass 2, in `wviewer::strip_drag_release` (14549 here): four lines directly
     before its last `catch {wviewer::readout_refresh $token}`, the call
     `catch {wviewer::keep_note_followed $token}` (14618) and its comment. An item that
     changes the end of `wviewer::strip_drag_release` keeps the call AFTER the release
     has been handed to the engine (the selection is read there) and before the readout
     is refreshed;
  3. in `wviewer::install_default_binds` (26450 here), ONE hunk with two blocks: directly
     after `set tagbinds 1` the two bindings of Alt-Shift-D (26475 to 26482), and, new in
     pass 2 and moved in the last pass, INSIDE the `if` of the default of
     `<Control-Key-d>`, after its `bind` line and before its closing brace, the comment
     and the block `foreach wv_alt` (26506 to 26510). The `if` line, the `bind` line of
     `<Control-Key-d>` and the closing brace are the base's, unchanged. An item that
     changes that `if` keeps the block inside it;
  4. in `wviewer::build_menubar` (34048 here), directly above the `Clear SubWin` entry:
     4 lines.
- **Neighbours in this file.** Item A's copy (`/home/analog/g12a`) changes
  `wviewer::sweep_token`, `wviewer::validate_rpn`, `wviewer::result_name`,
  `wviewer::expr_lost_msg`, `wviewer::expr_lost_why`, `wviewer::add_trace_dialog` and
  `wviewer::add_trace_ok` (base lines 5429 to 30121): none inside or beside a hunk of
  this item. The copies `g12c`, `g12e`, `g12g`, `g12h`, `g12n2` and `g12z` change no line
  of the file, and no copy `g12k` stood on the machine when this was read.
- **`doc/claude/TEST_LESSONS.md`: a conflict by construction.** This item adds one bullet
  of 11 lines at the end of section 3 (`@@ -1107,6 +1107,17 @@`; its last sentence is of
  pass 2: the chord with one more modifier and its cure). Item N2's copy adds a
  hunk at the same base line (`@@ -1107,6`), and item A's adds one three lines below
  (`@@ -1110,6`): `git apply -3` of the second and third patch stops there. All bullets
  stay, one after the other; the order does not matter.
- **`tests/run_regression.tcl`: a conflict by construction.** Every item of the round adds
  its registration at the same two places, the end of `hcases` (base line 506) and the
  end of `dcases` (base line 2236), directly before `"headless/test_no_untitled_litter"]`
  (this item: one line in each, `"headless/test_wave_keep_selected_2161" \`; items A, H
  and N2 add theirs there too). All lines stay; `test_no_untitled_litter` stays last.
- **`tests/headless/test_wave_grid.tcl`, row GH2b**: the variables that carry a
  `bind WaveViewer $<name>` are now FOUR, `{wv_keep wv_alt wv_ovl wv_seq}`, in the order
  they stand in `wviewer::install_default_binds`; the row also asks for the `foreach
  wv_alt` line and its `{continue}` script. An item that adds such a variable adds it to
  the list in its place.
- **`tests/headless/test_wave_grid.tcl`**: `keep_strips` is the LAST word of `gx_must`, with
  a comment block above the list. An item that adds a rebuild of its own adds its word to
  one of the three lists too; both words stay.

- **If an item adds a default to the tag `WaveViewer`**: the two lines of Alt-Shift-D must
  stay the first bindings of the letter D on the tag (row N2161-A reads it; the Caps Lock
  rows of N2161-K go red otherwise), the `foreach wv_alt` block stays after the default of
  `<Control-Key-d>`, and the item's own chords are measured the way
  `doc/claude/TEST_LESSONS.md` section 3 (last bullet) says.
- **The guide's counts**: `test_wave_grid` GH0 is 24 keys and 19 menu accelerators after this
  item, and three suites pin the same two numbers (`test_wave_sigbrowser` BT09,
  `test_wave_sigbrowser_i12` BX13, `test_wave_sigbrowser_keys` BK10). An item that adds a
  key or an accelerator to the viewer moves all four again; the `sed` is on the two
  literals `[llength $gh_seqs] 24` and `[llength $gh_menus] 19` and on the lists `[list 24
  19]` / `{24 19 1 1}`.
- **The Graph menu's ledger**: `test_wave_add_graph_undo` row AF3 lists every command entry
  of the Graph menu in the menu's order; `Keep Selected Only {1 1}` stands between
  `Axes...` and `Clear SubWin`.
- **`tests/run_regression.tcl`**: one line in each list, `"headless/test_wave_keep_selected_2161" \`,
  directly before `"headless/test_no_untitled_litter"]`.
- **`src/startup_quiz_bank.tcl`**: one entry, `wv-keep-selected-only`, after
  `wv-row-with-no-name-shows-its-expression`; topic `Waveform viewer strips` is FULL (six)
  with it. Its proof quotes three pieces of lines that are this item's alone.
- A look card of another item that counts the entries of the Graph menu or names "the entry
  under `Axes...`" would be untrue now; none was found
  (`/usr/bin/grep -oh 'Graph > [^"]*' /home/analog/opx_spike/rulings_1915/*.json`: every card
  names an entry of the Graph menu by its label, `Add Graph`, `Split Strip`, `Shared X
  Axis`, `Delete Empty Strips`, `Axes...`; none counts entries).

## COMMON point 76: what was searched

`/usr/bin/grep -rlni 'keep selected\|keep only the strip\|strips of the selected\|strips
hosting' doc/claude/issues` (only `NUMBERING.md`), `/usr/bin/grep -rln 'Alt-Shift-D'
doc/claude/issues` (1727 the schematic's Plot Difference, 1769 the dimming, 1780 the
overlay, 1902, 1987: none holds a question about this key in the viewer; 1727's file has no
`leave ... for me` and its only open look is the wording of its quiz question),
`tests/headless/owed.sh show` read for `wave`, `viewer`, `strip`, `Alt-Shift` (nothing on
this subject). No question the user kept by name covers the item. Choices taken that no
card and no ruling names: the three confirm cards above, and the wording of the three
sentences.

## About my own runs

- **Clock** (`date`): started 22:03:59 on 10 December. The file `HOLD` stood from 22:19 to
  23:39; the guard `ok_to_run.sh` waited 4200 s there (one wait, `logs/waits.log`), and
  780 s more in waits of 60 s for the load to come under 14. Working time without the
  guard's waits: about 62 minutes of the 120 (22:03:59 to 00:30 by `date`, less 83 minutes at the guard).
- **Every start** of a suite, a probe and a rehearsal went through
  `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice -c 3 ...` (the scripts
  `run.sh`, `all.sh`, `all2.sh` and `reh/run.sh` of my folder hold the line), from the root
  of the copy, with `env -u DISPLAY AUDIT_DISPLAY=private`: `run_suites.sh [--nogui|--logdir]`
  for suites, `timeout 400 tests/headless/gated_xschem.sh --pipe -q --nolog --script` for
  probes, `gated_xschem.sh` with a start script for the rehearsals. One process tree at a
  time: the lists run their lines one after the other. Nothing was started on the user's
  screen. No `make`, no full regression, no commit, no `git stash`/`reset`/`checkout`.
- **No `kill`, `pkill`, `killall`.** Two background tasks of mine were ended early with
  TaskStop, each while its current line WAITED AT THE GUARD (no suite was cut in a run):
  `bu9k0iewk` at about 22:30 (two runs waiting under the hold, replaced by one list) and
  `b6gvqpn23` at 23:48 (the first list, at its line `test_selection_dim_1769`, to run the
  lines again in another order after the engine changed). `ps` after each showed no process
  of mine left. No run stood at a dialog and none ended at its `timeout`.
- **One simulation at a time**, in the rehearsals only (the bench `tb_bandgap` of the copy's
  own `sky130A`, two runs per rehearsal, `set num_threads=2` in the throwaway HOME's
  `.spiceinit`); nothing written in an ngspice folder; no sheet of another tree opened.
- **Written**: the copy `/home/analog/g12n1` and my folder `/home/analog/gbs15/R12/N1/`
  only. The rehearsals read the user's saved window places from
  `/home/analog/gbs15/R9/C/reh/home0/.xschem/geometry` and the library scripts of
  `/home/analog/gbs15/R11/reh/b/lib` (copied into my folder first); nothing was written
  there. After the last run `git status --short` shows the files listed below and nothing
  else; the rehearsal's throwaway HOME (`reh/home`) holds the runs' netlist and results.
- **Runs whose result predates a change** are in `logs/summary.txt` with their time and are
  not counted under "What was run": the first list (23:40 to 23:46, the Delete engine and
  the long sentences) and the two display runs of 23:50 (before the step held its view).

## Repair pass 2

After the second reading (`/home/analog/gbs15/driver/verify12_N11.md`) and the driver's
rulings (`/home/analog/gbs15/R12/rulings12_N11.md`), 11 December, 02:24:28 by `date` to
the hand-back. The sections above are the first cut's record and stand as written, except
the cards (C2, C3, C4 and LOOK) and `## Join`, which are the current ones.

### What changed, by ruling

- **R2 (Ctrl-D with Alt is no key of the viewer)**: `wviewer::install_default_binds`
  binds three sequences on the tag `WaveViewer`, `<Control-Alt-Key-d>`,
  `<Control-Alt-Shift-Lock-Key-d>` and `<Control-Alt-Shift-Lock-Key-D>`, to `{continue}`,
  each only if nothing is bound there, directly after the default of `<Control-Key-d>`.
  They name the Alt, so Tk takes them as the closer match for a press of Ctrl-D that
  carries Alt (and its Caps Lock form, where the lower-case letter is typed with Shift
  and a server gives either keysym); the script lets the key go on to the tags below,
  which is what a key with no binding does. The script of `<Control-Key-d>` and
  `wviewer::clear_all_at` are not touched (the quiz proof, the guide's recipe for
  remapping and the one-argument stubs of `test_wave_subwindows` read them).
  With Caps Lock on, Ctrl-Alt and the D key with NO Shift types the capital and is still
  the dimming switch (issue 1769); it takes no strip.
- **R4**: the second sentence is `Keep Selected Only: nothing else to remove` (42
  characters, as the first; beside the widest readout of the fixture at 1366x768 it needs
  577 of 683 pixels, the first 564: `logs/probe_fit.1366x768x24.log`).
- **R5**: `wviewer::keep_note_none` (the sentence, one place) and
  `wviewer::keep_note_followed` (takes that one sentence off when a waveform of the
  window is selected), called at the end of `wviewer::strip_drag_release`, after the
  release has been handed to the engine. My first placing, inside the `if` of the canvas's
  `<ButtonRelease-1>` binding, never ran for a click on a curve
  (`wviewer::strip_drag_release` answers 1 for every viewer canvas, so that body is
  skipped): the row stayed red at 02:33 and showed it; moved, green at 02:37.
- **R6**: no code. One row (the narrow viewer).
- **R7**: three rows (below).
- **R8**: the papers and the LOOK card (below).
- **R10**: `rmdir` of `tests/headless/.scratch/_suitecwd_2238850/run` and of the folder;
  `tests/headless/.scratch/` is empty.
- **R1, R9**: as built. Card C2 written anew; nothing built for R9.
- **R3, R11**: nothing built; the findings above stand as written.

### Rows, and how each was seen red

All in `tests/headless/test_wave_keep_selected_2161.tcl`. The rows were written FIRST and
run on the copy as it stood, before any line of code changed: 02:31, display arm,
`/home/analog/gbs15/R12/N1/logs/RED_pass2_asis.gui.log`, `RESULT: 8 FAILED (73 passed)`.
The suite before the pass is kept as `/home/analog/gbs15/R12/N1/suite_before_pass2.tcl`.

Red there, each for what it names:

| row | red reading at 02:31 | ruling |
|---|---|---|
| N2161-A `Ctrl-D with Alt: three sequences ...` | `{0 0 1}`: none of the three bound, the script of `<Control-Key-d>` as it was | R2 |
| N2161-K `...with Caps Lock on, Ctrl-Alt with the D key` | the two forms with Shift: `{0 {{{} 0}} {0 0}}`, Clear All and no undo step | R2 |
| N2161-C `THE KEYBOARD IN THE PLOT, Ctrl-Alt-D` (five forms) | one empty strip left after each, undo list `{0 0}` | R2 |
| N2161-C `THE USER'S ROAD, stock settings` | one empty strip left | R2 |
| N2161-D `THE USER'S ROAD WITH THE USER'S SETTINGS` | one empty strip left | R2 |
| N2161-K `THE KEY HELD with one waveform selected` | the old sentence `no strip to remove` | R4, R7 |
| N2161-S `EVERY STRIP HOLDS A SELECTED WAVEFORM` | the old sentence | R4 |
| N2161-P `THE CURE FOLLOWED` | the sentence still on the status line after the click | R5 |

Green there on purpose (they hold what is NOT to change, or a limit):

- N2161-C `...in that state Ctrl-D alone is still Clear All` and `Graph > Clear All is as
  it was` (R2's "exactly as they are");
- N2161-D `in that state Ctrl-Alt-Shift-D is the dimming switch, as it was before this
  issue` (R7: the row now has a fixture of its own and says what it holds; it is green on
  the code before the issue too, `logs/test_wave_keep_selected_2161.gui.before.*.log`);
- N2161-D `Ctrl-Alt-D on the schematic window: the location note runs once` (the first
  cut's row; R2's "runs as before with the pointer over the sheet");
- N2161-S `A SELECTION ACROSS TWO STRIPS BY HAND` (R7: a real click, then a real
  Ctrl-click);
- N2161-P `a click on an empty place of the plot selects nothing, and the sentence stands`;
- N2161-P `A VIEWER DRAGGED NARROWER THAN THE SENTENCE (400 pixels wide)` (R6: the status
  line keeps the readout, the Command window holds the sentence);
- N2161-R `...and that plot holds no selected waveform` (R8: what the papers now say;
  added at 02:42, after the red run, so it was never run on the copy as it stood; it is
  green on the first cut's code, below).

Added after the red run: the fifth form of the two door rows (Caps Lock and Num Lock
together; the row of the keyboard in the plot had it from the start). Seen red with the
others on the first cut's code (below).

The whole suite again on the first cut's code and on the code before the issue
(`XSCHEM_SHAREDIR`, the suite as handed back): see "What was run". There the row N2161-A
`Ctrl-D with Alt: three sequences` is GREEN: it reads the bindings from the text of the
tree's `src/wave_viewer.tcl`, which that arm does not swap. Its red is the 02:31 run.

Turned with its reason: N2161-P's old row "the sentence stands after a click on a
waveform" became `THE CURE FOLLOWED` (R5); N2161-K's Caps Lock row (two forms that were
Clear All now do nothing: R2); `test_wave_grid` GH2b lists a fourth variable, `wv_alt`,
and asks for its `foreach` line and its `{continue}` script (`GH2` counts the statements
of `bind WaveViewer <`, which did not move).

### What was run in pass 2 (one process tree at a time, each behind the guard)

Code last changed 02:39:10 (`src/wave_viewer.tcl`, a comment; its last change of
behaviour 02:36), the suite 02:46:38, the guide 02:42:35, the quiz 02:36:28. Every line is
in `/home/analog/gbs15/R12/N1/logs/summary.txt` under its `PASS 2` header (the time at
the head of a line is the START of that run).

**`test_wave_keep_selected_2161` as it is handed back** (02:47 to 02:49):

| arm | verdict |
|---|---|
| display, 1920x1080 | `RESULT: ALL PASS (82 checks)` |
| display, 1366x768 | `RESULT: ALL PASS (82 checks)` |
| `--logdir` | `RESULT: ALL PASS (88 checks)` |
| `--nogui` | `RESULT: ALL PASS (7 checks)`; its `skip:` lines name the display bands (N2161-C among them now) and the L rows |
| display, the FIRST CUT's code (`XSCHEM_SHAREDIR=N1/first_src`: the snapshot's `wave_viewer.tcl` and quiz bank) | `RESULT: 7 FAILED (75 passed)`: the rows of the table above without N2161-A |
| `--logdir`, the first cut's code | `RESULT: 7 FAILED (81 passed)`: the same seven |
| display, the code before the issue (`N1/before_src`) | `RESULT: 45 FAILED (33 passed)` |

**The five widened fences and the family, on the arms they are registered for** (a suite
in `hcases` on `--nogui`, one in `dcases` on the display; 02:39 to 02:46, and again
where a file the suite reads changed later: `test_wave_grid`, the quiz and the stamp at
02:49 to 02:50, the suites that read the guide at 02:51). All `RESULT: ALL PASS`; the
figures are checks, `--nogui` / display:

| suite | `--nogui` | display |
|---|---|---|
| `test_wave_grid` (also `--logdir`: 781) | 524 | 781 |
| `test_wave_add_graph_undo` | 22 | 32 |
| `test_wave_sigbrowser` | 154 | not in `dcases` |
| `test_wave_sigbrowser_i12` | 40 | 126 |
| `test_wave_sigbrowser_keys` | 25 | 49 |
| `test_wave_sigbrowser_0312` (reads the guide) | 20 | 69 |
| `test_wave_viewer` | not in `hcases` | 535 |
| `test_selection_dim_1769` | 34 | 92 |
| `test_wave_subwindows` | 302 | 610 |
| `test_wave_casemode` | 74 | 134 |
| `test_wave_clear_all` | 3 | 76 |
| `test_ase_plot_difference_1727` | 53 | 209 |
| `test_wave_undo_view_1781` | 8 | 50 |
| `test_wave_undo_follows_view_2085` | 10 | 33 |
| `test_wave_undo_row_rule_2086` | 4 | 51 |
| `test_wave_empty_strip_and_undo_1945` | 29 | 70 |
| `test_wave_axis_undo_and_follow_1971` | 30 | 68 |
| `test_wave_axes_form_strip_2142` | 3 | 64 |
| `test_wave_fit_zoom_undo_1922` | 40 | 161 |
| `test_startup_quiz` | 640 | 725 |
| `test_no_untitled_litter` | 21 | 21 |
| `test_issue_stamp` | 102 | not in `dcases` |
| `test_registered_banner_1626` | 10 | not in `dcases` |
| `test_home_isolation` | 123 | not in `dcases` |

The `skip:` lines of the other suites were counted per log, not read one by one (27 on
`test_ase_plot_difference_1727 --nogui`, one to three on the others that have any).

**Earlier in the pass**, each superseded by a run above: 02:31 the red run on the copy as
it stood (8 red); 02:33 the first run on the repaired code (`1 FAILED (80 passed)`, the
R5 row, and `test_wave_viewer`, `test_selection_dim_1769`, `test_wave_clear_all`,
`test_wave_subwindows`, `test_wave_casemode` green on the display); 02:37 the suite green
(81) after the call was moved, and the fit probe at 1366x768; 02:38 the suite on three
arms and at 1366x768 (81, 87, 7) before the last rows and labels.

**The LOOK card** typed once in a fresh throwaway HOME at 1366x768 (02:46 to 02:47,
`reh/logs/n1b_1366.txt`, `exit=0`, no probe error): its record stands under the card.

After the last run: `git status --short` shows the thirteen files listed below and
nothing else, `tests/headless/.scratch/` is empty, and `ps` shows no process of mine.

### The papers (R8)

- The issue file: the second sentence's new words; the sentence comes down at the click
  that selects; a section "Ctrl-D with Alt is no key of the viewer"; the run's plot
  drops the selection, so the waveform is clicked again at every run; a strip a saved
  state brought of its own does not return at a run once the key took it; Limits: the
  dialog of Graph > `Delete...` left up, the viewer dragged narrower than the sentence,
  Caps Lock with Ctrl-Alt and the D key and no Shift; Open: C2 anew, C3's new words, C4;
  stamp `open=4`, `tclsh tests/headless/issue_stamp.tcl` says `ok (0 problems)`.
- The guide: the row of Alt-Shift-D (the next run selects nothing; a state's own strip is
  not plotted again; the status line says so until a waveform is clicked) and the row of
  Ctrl-D (`Ctrl-Alt-D does nothing in a viewer`).
- The quiz question `wv-keep-selected-only`: its explanation says the next run selects
  nothing (417 characters of 420).
- "One made by hand" is NOT said anywhere: I wrote it first and took it out; what a run
  does to a strip added by hand was not measured.
- The pass labels I had put into comments and row labels of this pass are out (COMMON
  point 50).
- `doc/claude/TEST_LESSONS.md`: the bullet's last sentence said Ctrl-Alt-d in a viewer IS
  Clear All; it now says it was, and names the cure (a closer sequence on `{continue}`).

### What is NOT done

- The corrected LOOK card was typed at 1366x768 only, once; not at 1920x1080.
- The door form of Ctrl-Alt-D (the keyboard left in the schematic window) was not typed on
  the bench of the look card: the rehearsal's press went by the keyboard in the plot. Rows
  N2161-C and N2161-D hold the door form on the fixture.
- No full regression, by the rules; `test_wave_markers` not run (issue 1488, its timeout).
- `wviewer::keep_note_followed` runs at the release of mouse button 1 only. A waveform
  selected another way while the sentence stands (I looked for none) leaves the sentence
  up until the status line's own rule takes it down.
- The sentence `nothing else to remove` has no click that takes it down (the issue's
  Limits say so).
- Clear All still makes no undo step (R2: not changed here).
- Nothing was built for R3, R9 and R11.

### What the driver must decide (pass 2)

1. Card C4 (confirm, R2) and the corrected LOOK card go on the round's page; C2 and C3
   replace the first cut's.
2. `wviewer::strip_drag_release` gained one call at its end: a second reader of the pass
   should look at that proc's other caller, `wviewer::strip_release_modified` (the
   release with Shift or Alt held): a release handled there that leaves a waveform
   selected takes the sentence down too. No row of mine presses that form.

### About my own runs in pass 2

- **Clock** (`date`): 02:24:28 to 02:53, 29 minutes of the 50. The guard `ok_to_run.sh` did not wait in the
  pass (`logs/waits.log` and `reh/logs/waits.log` not written since 00:14).
- Every start went through `run.sh`, `all2.sh` or `reh/run.sh` of my folder, which hold
  the guard, `nice -n 15 ionice -c 3` and `env -u DISPLAY AUDIT_DISPLAY=private`; one
  list at a time, each line after the other. No `kill`, `pkill`, `killall`; no task was
  stopped early; no run ended at its `timeout`.
- One simulation at a time, in the one rehearsal (two runs of the bench `tb_bandgap` of
  the copy, `num_threads=2` in the fresh throwaway HOME `reh/home.n1b_1366`).
- The session log the rehearsal left in `/tmp` (`Xschem.log.3`, naming my throwaway HOME
  four times) was moved to `reh/logs/session_n1b_Xschem.log.3.txt`.
- Read and never written: the reading, the rulings, `/home/analog/gbs15/R12/snap_N11/`
  (its two source files copied into `N1/first_src/` for the first-cut arm), the reader's
  `N1v/reh/run.sh`, `/home/analog/gbs15/R9/C/reh/home0` (copied into my fresh HOME), and
  the diffs of the copies `g12a`, `g12c`, `g12e`, `g12g`, `g12h`, `g12n2`, `g12z`.
- No commit, no `git stash`/`reset`/`checkout`, no `make`.

## Last pass

After the closing read of repair pass 2 (`/home/analog/gbs15/driver/verify12_N1c.md`: 0
HIGH, 0 MEDIUM, 5 LOW) and the coordinator's five points, 11 December, 03:12:08 by `date`
to the hand-back.

### What changed

1. **Code, the one change** (`wviewer::install_default_binds`): the block `foreach wv_alt`
   with its comment stands INSIDE the `if` that installs the default of
   `<Control-Key-d>`, after its `bind` line. The three sequences are installed only where
   that default is. A settings file that binds `<Control-Key-d>` on the tag itself keeps
   what it had: Ctrl-Alt-D runs the settings' own script there, as before the round.
   Additions only, as before: the `if` line, the `bind` line and the closing brace are the
   base's.
2. **Papers, both halves of the Caps Lock rule** (the closing read's F1): the guide's row
   of Ctrl-D, the issue's section "Ctrl-D with Alt is no key of the viewer" and card C4
   now say that with Caps Lock ON, Ctrl and Alt and the D key with NO Shift is the
   dimming switch, as before (issue 1769's rule of the letter as typed), and that the
   same three with Shift is the press that does nothing now. The issue and card C4 also
   name the settings file's case.
3. **The list of procs** at the head of this receipt is of both passes and this one
   (F2): `wviewer::keep_note_none`, `wviewer::keep_note_followed`, the lines in
   `wviewer::strip_drag_release`, the two blocks of `wviewer::install_default_binds`.
   `## Join` has the moved block and the line numbers measured again.
4. **Rows worded as what they are** (F4): `N2161-R ...and that plot holds no selected
   waveform` says it is a hold, green before this issue too, of the fixture's stand-in
   for the run (`ms_finished`); nobody saw it red and its label no longer reads as a
   repair's row. The four rows and the comment that said "either keysym" say that the two
   Caps Lock entries are ONE press typed twice (`event generate` takes the keysym from
   the state) and that the sequence of the capital keysym is bound (row N2161-A reads it)
   and pressed by no row.
5. **The quiz stays as it is** (F3; 417 of 420 characters): the question
   `wv-keep-selected-only` says that the next run selects nothing. That a strip a saved
   state brought of its own is not plotted again by a run is said in the issue file and
   in the guide's row ONLY, not in the quiz.

### The row, and how it was red

`N2161-C A SETTINGS FILE THAT BINDS Ctrl-D ITSELF` (in
`tests/headless/test_wave_keep_selected_2161.tcl`; made as `test_wave_clear_all` CG6
makes a settings binding: the tag's default of Ctrl-D and its three Alt forms taken off,
the settings' `<Control-Key-d>` put on the tag, the one-shot guard reset, `wviewer::install_default_binds`
called again, then the five forms of Ctrl-Alt-D typed on the plot, and the shipped
defaults installed again after it).

- **Red on the copy as it stood**, before the code changed (03:13, display arm,
  `/home/analog/gbs15/R12/N1/logs/RED_lastpass_asis.gui.log`, `RESULT: 1 FAILED (83
  passed)`): `{{ok 0 4} x5} {continue continue continue}`, the settings' script reached
  by none of the five presses and the three Alt forms installed; expected `{{ok 1 4} x5}
  {{} {} {}}`.
- **Green on the code before the round** (`XSCHEM_SHAREDIR=N1/before_src`, 03:15): the
  settings' script is reached once per press there; that is the "as before" the row
  names. Its companion row, `...and the shipped defaults are back after it` (the three
  Alt forms bound again), is red there, as it must be: `{} {} {}`.
- **Green now** (03:14 and after).
- The default's own case stays as repair pass 2 left it: the rows N2161-C and N2161-D of
  Ctrl-Alt-D (no strip goes) are green in the same runs.

The suite as it stood before this pass is kept as
`/home/analog/gbs15/R12/N1/suite_before_last_pass.tcl`.

### What was run (one process tree at a time, each behind the guard)

Code last changed 03:14 (the moved block), the guide and the issue file 03:15, the suite
03:13. Lines under the `LAST PASS` headers of `/home/analog/gbs15/R12/N1/logs/summary.txt`.

| run | verdict |
|---|---|
| `test_wave_keep_selected_2161`, display 1920x1080 | `RESULT: ALL PASS (84 checks)` |
| ..., display 1366x768 | `RESULT: ALL PASS (84 checks)` |
| ..., `--logdir` | `RESULT: ALL PASS (90 checks)` |
| ..., `--nogui` | `RESULT: ALL PASS (7 checks)` |
| ..., display, the code before the round (`N1/before_src`) | `RESULT: 46 FAILED (34 passed)`; the settings row green there, its companion red |
| `test_wave_grid` | `--nogui` ALL PASS (524 checks), display ALL PASS (781 checks) |
| `test_startup_quiz` | `--nogui` ALL PASS (640 checks), display ALL PASS (725 checks) |
| `tclsh tests/headless/issue_stamp.tcl` | `ISSUE-STAMP: ok (0 problems)`; `test_issue_stamp --nogui` ALL PASS (102 checks) |
| `test_wave_clear_all` (reinstalls the tag's defaults, CG6) | display ALL PASS (76 checks), `--nogui` ALL PASS (3 checks) |
| `test_wave_viewer` (KM19, every sequence of the tag) | display ALL PASS (535 checks) |
| `test_selection_dim_1769` | display ALL PASS (92 checks) |
| `test_wave_subwindows` | display ALL PASS (610 checks) |
| `test_wave_casemode` | display ALL PASS (134 checks) |
| `test_wave_sigbrowser`, `_i12`, `_keys` (they read the guide) | `--nogui` ALL PASS (154, 40, 25 checks); `_keys` display ALL PASS (49 checks) |

After the last run: `git status --short` shows the same thirteen files,
`tests/headless/.scratch/` is empty, `ps` shows no process of mine.

### What is NOT done

- The LOOK card was not typed again: no step of it changed in this pass (its Ctrl-Alt-D
  step is the default's case).
- The undo family and the other suites of the repair pass's list were not run again; the
  change is confined to which bindings `wviewer::install_default_binds` installs when a
  settings file binds `<Control-Key-d>`, and the suites that press or reinstall the tag's
  defaults were (below).
- The closing read's F5 (Ctrl-D with another extra modifier and no Alt is still Clear
  All) is older and not touched.
- No full regression, by the rules.

### About my own runs in the last pass

Clock (`date`): 03:12:08 to 03:20, 8 minutes of the 15; the guard did not wait. Every start through
`run.sh` or `all2.sh` of my folder (the guard, `nice -n 15 ionice -c 3`, `env -u DISPLAY
AUDIT_DISPLAY=private`), one line after the other. No `kill`, no task stopped early, no
run at its `timeout`, no simulation, nothing started on the user's screen, no commit.

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/waveform_viewer_guide.html
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_add_graph_undo.tcl
 M tests/headless/test_wave_grid.tcl
 M tests/headless/test_wave_sigbrowser.tcl
 M tests/headless/test_wave_sigbrowser_i12.tcl
 M tests/headless/test_wave_sigbrowser_keys.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2161-waveform-viewer-one-key-keeps-only-the-strips-of-the-selected-waveforms.md
?? doc/claude/left_1915_batch/receipts/R12-N1-fix.md
?? tests/headless/test_wave_keep_selected_2161.tcl
```

Nothing committed. `tests/headless/.scratch/` (ignored) is empty after the last run. The
four session logs the rehearsals' xschem wrote in `/tmp` (`Xschem.log.2`, `.7`, `.8`, `.9`,
each naming my throwaway HOME) were moved into `reh/logs/`; no other file of mine is
outside the copy and my folder.
