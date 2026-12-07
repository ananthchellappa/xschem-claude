# R6-G — fix receipt: a window or form that would open off the screen is brought inside it

Item G of the sixth round (issue 1955, card `edit-properties-off-screen` -> `inside`). Copy
`/home/analog/g6g` at `0104ce013`, nothing committed. Probes and logs: `/home/analog/gbs15/R6/G/`
(`logs/` the rehearsals in the user's form, `*.out` the suite runs, `share_before/` the
unrepaired Tcl as a share directory, `share_mut/` a mutant). Started 09:03 MST on 7 December
2026, handed back 09:41 MST (the brief's 60 minutes end at 10:03). Second pass: 10:27 to
10:51 MST, the section right below.

## SECOND PASS (after the second reader, `/home/analog/gbs15/driver/verify6_G.md`), 10:27 to 10:51 MST

This section is the last state. The sections below it are the first pass as handed back at
09:41; where they differ (the rule's figures, the frame, the list of forms, the row list, the
sheet's saved place), this section holds. Logs of this pass: `/home/analog/gbs15/R6/G/p2_*.out`,
`logs/Q*.txt`, `logs/W5120.txt`, `logs/X768no.txt`, `logs/R768no*.txt`; the first cut's Tcl as a
share directory: `share_cut1/`.

### Procs changed or added in this pass (full names, all `src/xschem.tcl` unless said)

Added: `::screen_tolerance`, `::screen_usual`, `::screen_menubar`, `::geom_remembered_inside`,
`::geom_brought_inside_forget`.
Changed: `::screen_axis_inside` (tolerance, a margin at the start, an addition to the size),
`::screen_frame` (now `{fw fh top bottom}`; read on the main window first), `::geom_inside_screen`
(arguments now `win geom ?w h? ?frame? ?tol?`; each axis for itself), `::place_inside_screen`
(arguments `win ?again? ?tol?`; a form not yet shown is withdrawn, placed, shown),
`::place_inside_screen_grew` (carries the tolerance), `::set_geom` (binds the note's removal to
the window's `<Destroy>`), `::alert_`, `::text_line_legacy` (the one-line cure),
`::simconf`, `::traversal_body`, `::graph_edit_properties`, `::load_file_dialog` and `::tclcmd`
(one line each: the remembered place of `.sim`, `.trav`, `.graphdialog`, `.load`, `.tclcmd`
through `geom_remembered_inside`), `::slickprop::edit_form` in `src/property_form.tcl` (the tolerance for a place the
user left). `src/startup_quiz_bank.tcl`: the `why` and the proof of
`window-saved-place-inside-screen`. The suite: rows P11 to P16 and D10 to D18 added, P6 turned.

### 1. H1: the tolerance

`screen_tolerance` is **16 pixels**, on every edge. Why: the cases measured are a border of 7
and 8 pixels (a maximised or snapped window on Windows, scale 100 %); 16 is that border at
200 %; it is less than a title bar (30) and less than a row of buttons, so a place inside the
tolerance still has its title bar within reach and its buttons more than half in view. A place
within it comes back character for character; a form the program places by the pointer has no
tolerance (`place_inside_screen`'s `tol` 0), a place the user left a form at has it.
Each axis is now judged and moved for itself (the reader's `+31` to `+30`, and the 42 pixels up
for a window 7 past the right edge, are gone). Row P11 holds the reader's four cases.

### 2. M1: the menu bar

`screen_menubar` reads the bar itself: the child of the window of class `Menu` and type
`menubar` (the copy Tk draws as a bar), `winfo height` when it is on the screen, `winfo
reqheight` of that copy before, one row of 26 where that is less. Measured (`dbg4_*.out`): main
window 30 (the named menu's `winfo reqheight` is 330), a test window with one cascade 32, under
openbox and with no window manager alike. `screen_frame .` is now `8 60 0 48` under openbox
(was `8 382`) and `8 38 30 48` with none. Row D11 runs the product's `screen_frame` and
`screen_menubar` on a mapped window WITH a menu bar against the bar's height measured as the
difference of "own area below the place" between that window and a plain one; row D10 runs the
product's own `screen_room` against the display; row D13 brings a window with a menu bar up
from below and reads how far above the edge it ends.

### 3. M4: the margins (only for a window that has to move)

- Bottom: **48** pixels, a task bar (the figure of `ase::ui::fit_room`).
- Top: **30** pixels, a title bar, where the frame's top reads as nothing: the distance from
  the place `wm geometry` answers to the window's own area, less the menu bar, is under 8
  (read on the main window first: on a form that has just appeared the reading is not true
  yet). With no window manager that is so, under openbox the title bar reads 20 and the top
  margin is 0. Where nothing can be read (no window on the screen yet) the margin is kept.
- The frame itself: a border of 4 on each side, a title bar of 30 inside the span where the
  place is the frame's, the menu bar; more where it measures more. Never less.

In the user's form, 1366x768: the card's window opens at `+51+0` under openbox and `+51+30`
with no window manager; `Edit Properties` in the lower right corner ends 48 above the edge
(`+819+391` under openbox, `+819+413` with none). At 1920x1080 under openbox the card's window
is at `+605+0` as before. Rows P14 to P16 (arithmetic), D12 to D14 (windows; D14 and the 30 of
D12 are what `AUDIT_WM=none` adds).

### 4. M3: the forms

Cured with the one line: `alert_` (every caller; a fixed place that is inside stays) and
`text_line_legacy`. With no window manager at 1366x768, pointer in the lower right corner
(`logs/X768no.txt`): the question 100 % on screen, `Yes` and `No` 100 % (the reader: 19 to 33 %,
`No` 0 %); `q` with nothing selected 99 % on screen, `OK`, `Cancel`, `Load`, `Del` 100 % (the
reader: 0 %). Row D17.

The rest of my list:
- **Could open off the screen where the user left them in the session; cured** by one line
  each (`geom_remembered_inside`, worked out before the window is shown, with the tolerance):
  `.tclcmd`, `.sim`, `.graphdialog`, `.trav`, `.load`. MEASURED only for `.tclcmd`
  (`logs/R768no.txt` against `logs/R768noB.txt`, no window manager, 1366x768: left at
  `600x300+1200+650` it reopened 11 % on screen before, 100 % now; left 6 and 8 pixels past the
  edges it stays to the pixel). `.sim`, `.graphdialog`, `.trav`, `.load`: the same line, NOT
  opened in a probe (my `simconf` call returned before the read; no time left for the others).
- **Cannot** (a size only, or no caller): `.cv`, the layer chooser, `enter_text_legacy`,
  `edit_prop_legacy` (the reader's finding; not re-measured).
- **Left, with the steps:** `.measure` (a readout 10 pixels right of the pointer, no buttons:
  hover a graph with the pointer at the right edge); `.ins` (the symbol chooser: its own test
  of `file_chooser(geometry)` against the screen; leave it past an edge, close, reopen);
  `alert_` called with a fixed place past the screen (no caller gives one); the Waveform
  Viewer's own dialogs.

### 5. M2: placed before shown: built for the forms not yet shown, NOT for `Edit Properties`

`place_inside_screen` now withdraws a form that is not on the screen yet, works out its size
and place, and shows it once (row D16: the first place the form is shown at is inside the
room; red on the first cut). That covers the questions, the pin and one-line forms.
**`Edit Properties` is not covered**: its own code shows the form (an `update idletasks` to
size the field area) before the rule is reached. I tried hiding it from its creation; the
place by the pointer was then lost and the form opened at `+0+0` in every case, pointer
mid-sheet included (`logs/P768ob.txt`; row D18 was written for it and was red). Taken out
again; `Edit Properties` is shown and then moved, as in the first cut. In Limits of the issue
file. Row D18 stays: with room on every side `Edit Properties` and a question open exactly by
the pointer.

### 6. L1 to L3

- The note `::geom_brought_inside(<window>)` is removed at the window's `<Destroy>` (row D15).
- A move from outside the program is saved as the user's: in Limits.
- The papers: in today's file of the user the sheet's entry is `1307x1040+844+183`, the same
  as `untitled.sch`'s (the `+3543+216` of the table below comes from the older copy
  `R5/reh/home0`; the rehearsals of this pass start from a read-only copy of `~/.xschem`
  itself). What holds for the file: **no place in it changes** when a window that was brought
  inside is closed untouched (`logs/Q768ob.txt`, `logs/Q768no.txt`, `logs/Q1920.txt`: "file
  after" equals "file before" for the sheet and for `untitled.sch`); the file as a whole is
  rewritten at every start and quit, as before.

### Wide display, the user's settings of today (`logs/W5120.txt`, Xvfb 5120x1440, openbox)

Main window `1307x1040+844+183`, as saved. `Edit Properties` by the pointer mid-sheet; at the
display's outer right edge and lower right corner brought inside (100 %). Row U2 (every saved
place of the real file against the box that holds them all): none moves.

### Rows of this pass and how each was red (the first cut's Tcl, `share_cut1`; `p2_last_cut1_*.out`)

Red on the first cut by what it does: P11 (the four places moved), P12, P13 (the second axis
moved too), D11 (frame `8 71` for a menu of six entries, no `screen_menubar`), D12, D13 (lifted
by the menu's list), D15 (the note stays), D16 (first shown past the room), D17 (both doors
past the room, under openbox too), and with `AUDIT_WM=none` D14 (top edge, `0` for `30`).
Red on the first cut ONLY because the call's arguments changed, so not evidence: P1 P3 P4 P5
P6 P7 P10 P14 P15. Green on the first cut, as they must be: P2 P8 P9 P16 U1 U2 D1 to D9, D10,
D18 (and D14 under openbox). The first pass's reds on the unrepaired code stand as recorded
below.

### Verdict lines, last step of this pass

The suite: `--nogui` ALL PASS (18 checks); display arm ALL PASS (36 checks) in each of
1920x1080 openbox, 1920x1080 `AUDIT_WM=none`, 1366x768 openbox, 1366x768 `AUDIT_WM=none`
(`p2_final_*.out`).
`--nogui` (`p2_last_nogui.out`): `test_issue_stamp` (102), `test_home_isolation` (123),
`test_startup_quiz` (354), `test_ase_saved_results_1705` (79), `test_registered_banner_1626`
(10), `test_ase_dialogs` (38), `test_ase_window` (72): 8/8 with the suite.
Display arm (`p2_last_disp.out`): `test_geometry_sanity`, `test_launch_context`,
`test_wave_viewer_geometry`, `test_prop_form_field_width_0170`, `test_prop_form_name_scope_1789`,
`test_prop_form_readonly`, `test_editprop_preserve`, `test_ase_form_buttons_in_view_1925` (28),
`test_input_line_inject_1352` (58), `test_close_other_window_1720` (137), `test_calc_skeleton`
(630), `test_startup_quiz` (439), `test_ase_dialogs` (408), `test_ase_window` (392): 15/15 with
the suite. After those runs only the suite's own file changed (the pointer's place in row D18,
for a room 568 high); it was re-run in all five configurations.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

### What I could not do in this pass

- `Edit Properties` placed before it is shown (point 5).
- Open `.sim`, `.graphdialog`, `.trav`, `.load` with a place left past the screen (point 4).
- A row that forces the stale frame reading; the frame is now read on the main window first,
  which is what removed two reds of this pass (rows D13 and D14 read a window just moved).
- Anything on the user's server: the top margin and the task bar margin are built from the
  reading of their saved places and measured on Xvfb with no window manager only. **A `look`
  debt is owed and NOT filed** (the ledger is outside my copy): a window taller than the
  screen, and `Edit Properties` with the pointer at the top edge and at the lower edge over
  the task bar, on the user's screen.
- The full regression (the driver's).

---

## Procs changed or added (full names)

Added, all in `src/xschem.tcl`, global namespace:
`::screen_room`, `::screen_axis_inside`, `::screen_frame`, `::geom_inside_screen`,
`::place_inside_screen_ms`, `::place_inside_screen`, `::place_inside_screen_grew`.
Global state added: `::geom_brought_inside(<window>)`, `::place_inside_watch(<window>)`.

Changed:
- `::set_geom` (`src/xschem.tcl`): the saved place goes through `geom_inside_screen`; the old
  "begins past the screen: do not use" test is applied to what the rule could not bring inside;
  notes `{saved asked shown}` in `::geom_brought_inside`.
- `::store_geom` (`src/xschem.tcl`): writes the saved place while the window is where
  `set_geom` put it.
- `::slickprop::edit_form` (`src/property_form.tcl`): one line, `place_inside_screen .dialog`.
- `::calc::restore_layout_body` (`src/calculator.tcl`): the remembered geometry goes through
  `geom_inside_screen`.
- One line `catch {place_inside_screen .dialog}` before the wait in each of `::enter_text`,
  `::property_search`, `::attach_labels_to_inst`, `::ask_save`, `::text_line_slick`,
  `::schpin::edit_form`, `::input_line` (`src/xschem.tcl`).
- `tests/run_regression.tcl`: the suite in `hcases` and `dcases`, a note under each.
- `src/startup_quiz_bank.tcl`: three questions, topic `Windows and tabs`
  (`window-saved-place-inside-screen`, `form-by-pointer-inside-screen`,
  `window-brought-inside-keeps-saved-place`).

## What the user saw and why

See the issue file. Three causes: `set_geom` handed back a place that begins on the screen and
ends past it; `set_geom` dropped a place that begins past the screen and `store_geom` then
overwrote it; `slickprop::edit_form` and seven more forms open by the pointer without asking
where the screen ends.

**A thing the brief did not know:** the user's `geometry` file holds places on a SECOND MONITOR
(x from 2560 up; the box that holds every saved place is 5120 wide). The sheet of the start line
is saved at `1307x1040+3543+216`. So on one 1920x1080 or 1366x768 screen the main window never
went to the sheet's own place: it took the place of `untitled.sch` (`1307x1040+844+183`, the
first call of `set_geom` at start), the sheet's place was dropped, and quitting wrote +844+183
over +3543+216. That is the second cause above, and it is cured in the same pass.

## The rule (what "inside" means here)

- The room is `screen_room`: `winfo vrootx/vrooty/vrootwidth/vrootheight`. With no virtual root
  (openbox, and a Windows X server in its usual mode) that is the whole X screen, all monitors
  together. `winfo screenwidth` is the same number there; the virtual root form is what
  `ase::ui::fit_room` already uses.
- Inside is judged on the window's own size: a place that fits is returned character for
  character. Only a window that must move gets room for the frame: at least 8 by 30 pixels,
  26 more for a menu bar, more where the mapped window measures more (`screen_frame`).
- One axis: least move that brings it in; longer than the room: its start at the room's start.
- Size never changes. `-X-Y` geometries and `initial_geometry` are not touched.

## Measured in the user's form (start line, a copy of the user's settings in a throwaway HOME)

`logs/A*.txt` after, `logs/B*.txt` before (the same probe with `XSCHEM_SHAREDIR=share_before`).

| window | 1366x768 before | 1366x768 now | 1920x1080 before | 1920x1080 now |
|---|---|---|---|---|
| main window (1307x1040) | +844+183, 21 % on screen | +51+0, 69 % (taller than the screen) | +844+183, 67 % | +605+0, 99 % |
| `Edit Properties`, pointer mid-sheet | 51 %, `OK` 12 % | 100 %, `OK` 100 % | 100 % | 100 % |
| `Edit Properties`, pointer at the right edge | 10 %, `OK` 0 % | 100 %, `OK` 100 % | 11 %, `OK` 0 % | 100 %, `OK` 100 % |
| `Edit Properties`, pointer in the lower right corner | 1 %, `OK` 0 % | 100 %, `OK` 100 % | 1 %, `OK` 0 % | 100 %, `OK` 100 % |
| entry of the sheet in the file after the window is saved unmoved | overwritten with +844+183 | kept, +3543+216 | overwritten | kept |
| a second toplevel given `untitled.sch`'s place through `set_geom` | 22 % | 72 % (taller than the screen) | not run | not run |
| Calculator reopened with a remembered place past the screen | 2 % | 100 % | not run | not run |
| the save question, pointer in the corner | 100 % (the window manager moved it) | 100 % | not run | not run |
| ASE-L session window, Calculator first opening, Results Display Window, Waveform Viewer, Command window | 100 % | 100 % | 100 % | 100 % |

Not measured: the OP Analyzer window (`opaw::key` opened nothing on the bench's first device);
a real second schematic window and a detached tab (they call `set_geom` from C, the same proc:
measured through a plain toplevel); the Waveform Viewer with a saved place of its own past the
screen (the user's file has none under the viewer's key; same proc); a second monitor.

At the user's own screen: row U2 reads every saved place of the real `geometry` file (read only)
against a room as large as the box that holds them all and finds none moved.

## Rows, and how each was seen red

Suite `tests/headless/test_window_opens_inside_screen_1955.tcl`: 21 checks on the display arm,
12 without a display (the D rows print one `skip:`). The room is the product's `screen_room`,
which the suite sets to end inside the screen.

- Unrepaired Tcl (`XSCHEM_SHAREDIR=share_before`, `before_final.out`, `before3--nogui.out`):
  red P1 P3 P4 P5 P6 P7 P10 on both arms, and D2 D3 D5 D7 D8 D9 on the display arm. Green
  there, as they must be (what must not change): P2 P8 P9 U1 U2 D1 D4 D6.
- Mutant (`share_mut`: the save guard of `store_geom` off, the second look of
  `place_inside_screen_grew` off; `last_mutant.out`): D3 and D9 red.
- D7 (Edit Properties in the corner) did not see the first cut's defect in the fixture: in the
  user's form the first cut left `OK` 63 % on the screen in the lower right corner
  (`logs/A768f.txt`), because the frame measured on a form that had just appeared read a title
  bar of no height. Cured in `screen_frame` (never less than the usual frame); seen in
  `logs/A768g.txt` and `logs/A768h.txt` (100 %). No row forces that timing: it is fenced only by
  the rehearsal.

## What ran, last pass (after the last change), verdict lines

`--nogui` (`last_nogui.out`): the suite ALL PASS (12 checks); `test_issue_stamp` (102),
`test_home_isolation` (123), `test_startup_quiz` (354), `test_ase_saved_results_1705` (79),
`test_registered_banner_1626` (10), `test_ase_dialogs` (38), `test_ase_window` (72): 8/8 passed.

Display arm, 1920x1080 (`last_disp.out`): the suite ALL PASS (21 checks);
`test_geometry_sanity`, `test_launch_context`, `test_wave_viewer_geometry`,
`test_prop_form_field_width_0170`, `test_prop_form_name_scope_1789`, `test_prop_form_readonly`,
`test_editprop_preserve`, `test_ase_form_buttons_in_view_1925` (28), `test_calc_skeleton` (630),
`test_startup_quiz` (439): 11/11 passed. `test_ase_dialogs` (408) and `test_ase_window` (392):
2/2 passed (`last_disp_2.out`).

Display arm, `AUDIT_SCREEN=1366x768x24` (`last_768.out`): the suite ALL PASS (21 checks).
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

`test_geometry_sanity` and `test_launch_context` are NOT registered and give NORESULT without a
display (they need one): as found, not mine.

## Files changed (`git status --short`)

```
 M src/calculator.tcl
 M src/property_form.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1955-a-window-or-form-that-would-open-off-the-screen-is-brought-inside-it.md
?? doc/claude/left_1915_batch/receipts/R6-G-fix.md
?? tests/headless/test_window_opens_inside_screen_1955.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked when I started.) No C changed; no
build needed.

## What changed that nobody asked for (against the unrepaired Tcl)

1. A saved place that begins past the screen is now USED, brought inside (before: not used).
   On one screen the main window therefore opens from the sheet's own entry, not from
   `untitled.sch`'s; at 1366x768 both give +51+0 here, at 1920x1080 +605+0.
2. `store_geom` can now write a place the window is not at (the saved one), while the window is
   where `set_geom` put it. When `set_geom` applies nothing for a later sheet, the note of the
   earlier one stays: a sheet loaded in the same unmoved window is saved at the place the window
   was first given. The unrepaired code wrote the same value there (the window was at that
   place).
3. A form by the pointer is now up to its own width left of, or its height above, the pointer
   when the pointer is near an edge.
4. `place_inside_screen` runs `update idletasks` once in each form before its wait.
5. For a moment after a form appears (`place_inside_screen_ms`) a change of its SIZE makes it
   be looked at again; a user who resizes a form in that moment while it hangs past an edge
   sees it pulled inside.

## Decisions that are the user's

1. A window larger than the screen keeps its size (top left corner in view); I did not shrink
   it. Alternative: shrink to the screen and keep the saved size as the saved place is kept.
2. A place on a monitor that is not there is used, brought inside (item 1 above). Alternative:
   leave the window where the start put it and only protect the saved entry.
3. The Calculator's remembered place becomes the brought-inside one for the session.
4. `Edit Properties` left partly past an edge on purpose is brought inside at its next opening
   (its place is remembered in the session, `::slickprop_geometry`).
5. Whether the windows of "Left" should go through the rule.

## Neighbouring states tried

Two toplevels through `set_geom` (the main window and a second one): both inside, each with its
own note. A sheet with no entry after one that was brought inside: the note stays, nothing
overwritten. The user moves the window, then it is saved: the new place is written (row D4).
The same form asked twice: nothing moves (row D6). A form that grows before it is shown (row
D9). An older `geometry` file: the user's own, 101 lines, read as before (two- and three-field
lines are read by the unchanged loop). 1366x768 and 1920x1080 both. Not tried: a run under way,
a block one level down (neither touches a window's place), `tabbed_interface 0`.

## New defects met beside the item (not cured)

- At start `set_geom` is called twice, first for `untitled.sch` and then for the sheet, so a
  user with no entry for a sheet gets the place of the last `untitled.sch` window. Seen in
  `logs/B768f.txt` (the main window at `untitled.sch`'s +844+183 with the sheet's entry
  elsewhere). Older; not dated.
- `store_geom` keeps the 100 newest entries and rewrites the whole file at every save; two
  sessions closing at once can lose each other's entry. Read in the code, not run.

## Left

- Forms and windows that keep a place from earlier in the session and do not go through the
  rule: `enter_text_legacy`, `edit_prop_legacy`, `text_line_legacy`, the file dialogs
  (`.load`, `.ins`), `.sim`, `.graphdialog`, `.tclcmd`, `.trav`, `.alert`, `.measure`, the
  startup quiz (it has its own clamp), `wviewer` dialogs. Probe for any of them: open it with
  the pointer at `[winfo screenwidth .]-2,[winfo screenheight .]-2` as `reh.tcl` does and read
  `rep`.
- No row forces the stale-frame timing (above).
- A second monitor was not measured.
- The probe HOME copies `/home/analog/gbs15/R6/G/home.*` (copies of the user's settings, about
  1.7 MB in all) are still there: a removal with a shell variable was refused by the harness, I
  did not retry it another way. They can be deleted.
