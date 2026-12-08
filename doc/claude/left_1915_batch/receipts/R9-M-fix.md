# R9-M: the menus follow the keys moved in the editor's table; the three export entries write the view (issues 2003, 2004)

Builder's receipt, item M of the ninth round (8 December 2026). Copy: `/home/analog/g9m` at
`bf872871b`, nothing committed. Probes, logs and pictures: `/home/analog/gbs15/R9/M/`
(`start.sh`, `sc/*.tcl`, `logs/`, `exp_*/`, `before/` = the unrepaired Tcl). The unrepaired
product for every "before": `/home/analog/gopw` (its binary and its share folder, read only).

Procs and C functions changed or added, by full name:

- added (src/action_registry.tcl): `export_selection`, `menukeys::engine_for`,
  `menukeys::action_of`, `menukeys::keys_of`, `menukeys::engine_key`, `menukeys::of_code`, `menukeys::table`,
  `menukeys::engine`, `menukeys::jobs`, `menukeys::job_of`, `menukeys::later`; data of the
  namespace: `menukeys::stock_table`, `menukeys::job`, `menukeys::ours`, `menukeys::code`,
  `menukeys::pending`.
- changed (src/action_registry.tcl): `menukeys::for_entry` (two optional arguments at the end;
  the table is asked after the form's own keys), `menukeys::walk` (two optional arguments at the
  end; an entry built with no key is looked at; a text another hand put beside an entry is left
  alone), `menukeys::follow` (reads the table once per call), `load_input_bindings` (notes the
  table as it ships, after the share folder's files and before the user's).
- changed (C): `xschem_cmds_p()` in src/scheduler.c (the `print` branch of the `xschem` command:
  three new words `svg_view`, `png_view`, `pdf_view`, placed before the old chain, which is not
  touched); `action_cmd_bind()` and `action_cmd_unbind()` in src/callback.c (one line each:
  `menukeys::later` after a key row changed, with a display); `Tcl_AppInit()` in src/xinit.c (an
  `else` to issue 1981's call: `menukeys::follow_all` at the start with no `--script` too).
- data: src/actions.csv (the commands of rows `file.im_exp.svg`, `.png`, `.pdf`; new rows
  `file.im_exp.svg_sel`, `.png_sel`, `.pdf_sel`, `file.im_exp.sep1`); src/startup_quiz_bank.tcl
  (two questions added, two explanations corrected); src/cadence_style_rc (one comment);
  tests/headless/dump_file_menu.tcl (a hand tool's list); tests/run_regression.tcl (two suites,
  both lists).

## What is built

### Card `menu-entries-that-show-no-key-in-your-form` -> `follow` (issue 2003)

"Today", measured first on the unrepaired code in the user's form (start line on `tb_bandgap`,
a copy of the settings; `logs/acc.B.txt`: every entry of the menu bar with its key): Options >
`Draw grid`, `Half Snap Threshold`, `Double Snap Threshold` and Edit > `Toggle Case` show no key.
The card's text holds.

Cause: `menukeys::follow` (issue 1981) read `bind <drawing window>` only. The form gives the four
jobs their key in the engine's key table (`xschem bind key ... canvas view.toggle_draw_grid`, in
`src/cadence_style_rc`), which nothing read; the four entries are built with an empty key text
(`build_widgets`).

Now (`logs/acc.A.txt` against `acc.B.txt`, every entry compared): the four show `Ctrl+G`,
`Alt+Down`, `Alt+Up`, `Ctrl+5`, and no other entry of the user's form changed but the three new
export entries. With no settings at all (`logs/accstock.*.txt`): no entry changed but those
three. With no form and a `keybindings.csv` of the user's own in the throwaway HOME (Ctrl+G the
grid's, F taken away, Zoom Full on F12; `logs/acckb.*.txt`): `Draw grid` shows `Ctrl+G`, View >
`Zoom Full` shows `F12` where it showed `F`; nothing else.

How: `load_input_bindings` notes `xschem bindings dump` as the table ships. `menukeys::engine`
gives the walk three things: that table, the table now, and the keys a binding of the drawing
window keeps from the engine. `menukeys::engine_for` is the rule for one entry (the issue file
lists it; rows P1 to P11b are its cases). An entry's own action (`menukeys::action_of`) is the
action its shown key has in the table as it ships; where the menus know the entry's job by its
command (the action-table row with that command, or `menukeys::job`: four lines, the card's
four entries) AND the table has or shipped with a key for that job, the job. Only a difference
between the table as it ships and the table now changes an entry, so the stock form is
untouched by construction.

When the menus follow: at the start (issue 1981's two calls, and now with no `--script` too), at
a new tab or window (`clone_canvas_bindings`, as before), and once at the next idle moment after
any `xschem bind key` / `xschem unbind key` (`menukeys::later`), so a line typed in the Command
window is followed. One walk of the bar took 9 to 12 ms here (`sc/p3.tcl`, `logs/p3.gui.txt`).

Driven in the user's form, 1920x1080 and 1366x768 (`sc/reh.tcl`, `logs/reh1920.A.txt`,
`logs/reh1366.A.txt`, part A): the four keys read from the menus; then each key pressed on the
drawing window with the keyboard on it: Ctrl+G: `draw_grid 1 -> 0`, again `-> 1`; Alt+Up: snap
`10 -> 20`; Alt+Down: `-> 10`; Ctrl+5 with nothing selected: status line `Toggle Case: select
pins, labels or text first`. Typed binds: F12 given the grid as well: `Draw grid` keeps `Ctrl+G`;
Ctrl+G taken away: `F12`; F12 taken away: none; bound back: `Ctrl+G`. The form's own example
of a key taken away (its commented lines): Edit > `Rotate in place selected objects` shows
`Alt-R`; `xschem unbind key 114 alt canvas`: `Super+R` (the table ships two keys for it);
Super-R taken away too: none; `xschem bind key 82 ctrl canvas edit.rotate_in_place`:
`Ctrl+Shift+R`; all put back: `Alt-R`.

### Card `menu-export-with-a-selection-writes-only-the-selection` -> `view` (issue 2004)

"Today", measured first: the suite's rows V2c to V4d on the unrepaired product (below) and the
look's own measurements (`/home/analog/gbs15/driver/look8_L.md`, F1). The card's text holds.

Cause: the three entries ran `xschem print svg|png|pdf` with no file and no area; the `print`
branch (`xschem_cmds_p()`) takes `calc_drawing_bbox(&boundbox, 1)` and calls `unselect_all(0)`
where `xctx->lastsel` is not zero.

Now: the three rows of `src/actions.csv` run `xschem print svg_view`, `png_view`, `pdf_view`,
three new words that call `svg_draw()`, `print_image()` and `ps_draw(7, 0, 0)` directly, as the
print keys do in `handle_key_press()`; they never look at the selection. The old chain of the
branch is untouched, so every typed form and every script is as before (the issue file has the
table of typed forms; every script of the tree that exports uses `xschem print <format> <file>
...` and none was changed). Three new rows give File > Image export `SVG Selection Export`,
`PNG Selection Export`, `PDF Selection Export` after `EPS Selection Export`, then a separator;
they run `export_selection svg|png|pdf`, which asks the engine's fresh count of selected things
(`xschem get lastsel`) and either refuses (a box, the pattern of the EPS entry's, with both ways
on named) or runs the plain word.

Driven in the user's form, 1920x1080 and 1366x768 (the second with the Tip of the day on;
`sc/reh.tcl`, parts B to D): click `V4`, `q`, `1.9`, `OK`, File > Image export > `SVG Export`
with the file dialog answered by a typed name: picture 1307x972, 55 texts, `V4` still selected;
a second press the same; `PNG Export` 1307x972; `PDF/PS Export` 18600 bytes, page `0 0 842 595`
(the same figures with nothing selected). `SVG Selection Export` with `V4` clicked: 51x65, 3
texts; `PNG Selection Export` 51x65; `PDF Selection Export` 4956 bytes, page `0 0 661 842`; after
each nothing is selected (as after `EPS Selection Export`, 4769 bytes). With nothing selected
each of the three puts up its box (sentences in the issue file, copied from the log): one line,
749 to 751 pixels wide, `OK` in view, the box in front of every window, the Tip of the day
included; nothing written; no file dialog. The cure the sentence names was followed in the same
session, right after the refusals (lines C6, C7): a click on `V4`, the entry again: 51x65, 3
texts; `SVG Export`: 1307x972, 55 texts. `u` after the edit and all the exports: the old value
back at the first `u`, nothing more at the next two.

Without a display (the suite's `--nogui` arm and `sc/p3.tcl`): `xschem print svg_view <file>`
and `pdf_view <file>` write the view (1000x700 there), with a selection the same file and the
selection kept; a PNG is not written (drawn through the display, as before); `export_selection
svg` with nothing selected prints its sentence on the terminal and answers 0; with no file the
engine writes `plot.svg` in the folder it runs in, the old word and the new alike.

### The rows, and how each was seen red

Red = the suite of my copy run against the unrepaired product:
`XSCHEM=/home/analog/gopw/src/xschem tests/headless/run_suites.sh [--nogui] <suite>` (that binary
with its own share folder). Logs `logs/s2003.*.B.log`, `logs/s2004.*.B.log`.

`tests/headless/test_menu_keys_follow_table_2003.tcl`
(repaired: `--nogui` ALL PASS (28 checks), display ALL PASS (46 checks), display with `--logdir`
ALL PASS (46 checks); unrepaired: `--nogui` 26 FAILED (2 passed), display 34 FAILED (12 passed)):

- C1 to C4 (a table row read as a key), P1 to P9 with P2b, P2c, P3b, P5b, P5c, P7b, P7c, and
  P11, P11b (the rule), L1 to L4 (the table noted, read, a moved key seen, the job table's
  actions known to the engine): red on both arms (the procs are not there; `for_entry` takes
  three arguments).
- M2b (the four entries show Ctrl+5, Ctrl+G, Alt+Down, Alt+Up after the form's own `xschem bind`
  lines, and no other entry changed): red with a display (`{}`: nothing changed).
- M5, M5c, M5d (Zoom Full: F given another action shows F12; F12 taken away shows none), M8,
  M8b, M8c (Rotate in place: Alt-R taken away shows Super+R, then none, then Ctrl+Shift+R):
  red with a display (the entry kept its first text).
- M7 (a text another hand put beside an entry is left alone by the walk): red with a display
  (`F`: the walk put the first text back).
- P11, P11b, M8, M8c were red on MY OWN first cut too (F1 below): seen in the user's form,
  `logs/reh1920.firstcut.txt`, lines 13 to 15 (`it shows ''`).
- Not red before, and why they are there: P10 (issue 1981's rule with no table given: must
  stay), L5 and M6 (the suite puts the table back), M0, M1, M1b (the stock form is not
  changed by the walk), M2 (the idle moment comes), M3, M3b (the keys did their jobs before: no
  key is changed; the rows tie the text to what the key does), M4 (a key taken away shows none:
  true before for the wrong reason, it pairs with M2b), M5b (a second key leaves the first),
  M7b (the entry's first text put back by that hand is left alone too).

`tests/headless/test_export_view_and_selection_2004.tcl`
(repaired: `--nogui` ALL PASS (21 checks), display ALL PASS (36 checks), display with `--logdir`
ALL PASS (36 checks); unrepaired: `--nogui` 11 FAILED (9 passed), display 21 FAILED (15 passed)):

- V2c, V2d, V2e, V3b, V3c (a device selected: the same SVG and PostScript as with nothing
  selected, the device still selected, a second press the same) and V6 (two devices selected
  ride along): red on both arms (`58x65, 5 texts` against `1000x700, 16 texts`; `{}` selected;
  V6: `458x65, 15 texts`, `{}`).
- V4c, V4d (PNG): red with a display (`58x65` against `1110x693`).
- T3 (`xschem print svg_view <file>`): red on both arms (no file).
- S1 to S4, S5.*, S5b.*, S6, M1: red (no such entries, no `export_selection`); without a
  display the group stops at S5 on the unrepaired code.
- Not red before: V1, V1b, V3, V4, V4b (the view with nothing selected), V5 (no export marks
  the sheet edited), T1, T2, T2b (the typed words keep their rule: must stay), S5c (nothing
  written), M2 (the keys beside the view's entries).

### What ran, both arms (the last pass; logs `logs/f.<suite>.<arm>.log`, verdicts `logs/fences*.txt`)

After the last change to the source (the repair of F1), 59 suites, each on `--nogui` and on the
display arm, one at a time through `run_suites.sh` (`fences.sh`; verdict lines
`logs/fences2.txt`, ended 12:18): 118 runs, 111 PASS, 5 self-skips on `--nogui` (suites that need
a display: `test_key_graph_context`, `test_perform_action_undo`, `test_perform_action_redo`,
`test_select_same_net_by_label`, `test_annot_show_menu`), 2 not green and the same on the
unrepaired product (run against `/home/analog/gopw`): `test_annot_declutter_1244` on `--nogui`
(`NORESULT`; registered for the display arm only) and `test_descend_doors_1228` on the display
arm (`1 FAILED (0 passed)`; registered for `--nogui` only). The load average stood between 13
and 21; nothing timed out.

The list: my two suites; `test_alt2_new_tab_and_menu_keys_1981` (6 / 41 checks);
`test_cmdmode_0201` (106 / 125; it holds `clone_canvas_bindings`); the fences
`test_issue_stamp` (102 / 102), `test_home_isolation` (123 / 123), `test_startup_quiz` (457 /
542), `test_ase_saved_results_1705` (79 / 92), `test_registered_banner_1626` (10 / 10),
`test_ase_simchoice_1395` (31 / 31), `test_fluid_capture_1817`, `test_no_untitled_litter` (21 /
21); and every registered suite whose text names `xschem print`, `xschem bind`, `bindings dump`,
`menukeys`, `action_table`, `actions.csv`, `build_menu_from_table`, `load_input_bindings` or
`keybindings.csv`, or whose name holds `action`, `menu`, `print`, `export` (the names:
`/home/analog/gbs15/R9/M/tmp/fencelist.txt`). After the suites' last change (rows P11, P11b,
M8 to M8c were added with the repair) my two suites ran again on both products
(`logs/last1.out`), with `test_issue_stamp` (102 / 102) and `test_suite_watchdog_1403` (40 / 40);
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
`/home/analog/gbs15/R9/check_lists.tcl`: `hcases: 308 entries`, `dcases: 247 entries`, both end
at `test_no_untitled_litter`, no entry twice; `quiz: complete=1 questions=260`.

An earlier whole pass of the same list (before the repair of F1; `logs/pass1/`) gave the same
picture: 107 PASS, 5 self-skips, the same two.

### Neighbouring states tried

In the user's form unless said (`logs/reh1920.A.txt`, `reh1366.A.txt`, `reh2.A.txt`; the
unrepaired product beside it: `reh2.B.txt`):

- Nothing selected, one device selected (a click; the property form's `OK`), two devices
  selected (row V6): the view each time, the selection as it was.
- 1920x1080 and 1366x768; the Tip of the day on (1366x768): the box in front of it, `OK` in view.
- The ASE-L window up and minimized, then in front: the box in front both times, `OK` in view;
  the ASE-L window stayed minimized.
- An unsaved edit on the sheet (the title's `*`, its autosave file beside the cell): three view
  exports, a Selection export and a refusal: the file's size and time unchanged, the title and
  the value as they were. Undo, walked: `u`: the old value; `u` again: nothing changes; `U`:
  `1.9` again; `U` again: nothing changes; `u`: the old value. One step, the edit; the exports
  and the refusal made none (the same walk on the unrepaired product).
- The file dialog's `Cancel`: nothing written, the device still selected. The box closed by its
  corner: nothing written, no file dialog.
- A folder that is not there: F2.
- A second window (`xschem new_schematic create_window`, `.x1`): its own menu bar shows the
  four keys and the four Selection entries; `Alt+Down` taken away and the job put on F12, typed:
  `Half Snap Threshold` shows `F12` in both windows.
- No settings at all; no form and a `keybindings.csv` of the user's own: the before/after of
  every menu key (above).
- A key typed in the Command window: bound, taken away, a second key, all put back (above).
- No display: the suites' `--nogui` arm and `sc/p3.tcl`.
- Not tried: one level down; a read-only sheet; twenty tabs; a full disk (the three view words
  call the writers the print keys call; the refusal writes nothing); a second ASE-L session
  window and a campaign under way (the item touches no ASE-L code).

### Tip of the day

- `menu-key-follows-bind`, topic `User interface` (it held 2; `Key bindings` and `Cadence
  profile` are full at 6).
- `export-view-keeps-selection`, topic `Image export` (new).
- Corrected, because this change made them wrong: the explanations of `keys-remap` ("...beside
  the menu entries is display only") and `keys-live` ("...do not follow a remap").

### Files (`git status --short`)

     M doc/claude/issues/1981-alt2-in-a-block-opens-a-new-tab-and-menus-show-the-forms-key.md
     M src/action_registry.tcl
     M src/actions.csv
     M src/cadence_style_rc
     M src/callback.c
     M src/scheduler.c
     M src/startup_quiz_bank.tcl
     M src/xinit.c
     M tests/headless/dump_file_menu.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2003-a-menu-entry-shows-the-key-moved-in-the-editors-key-table.md
    ?? doc/claude/issues/2004-image-export-writes-the-view-whatever-is-selected.md
    ?? doc/claude/left_1915_batch/CREW_BRIEF.md
    ?? doc/claude/left_1915_batch/receipts/R9-M-fix.md
    ?? tests/headless/test_export_view_and_selection_2004.tcl
    ?? tests/headless/test_menu_keys_follow_table_2003.tcl

`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when I got it; it is not
mine. `tests/headless/dump_file_menu.tcl` is a hand tool that no list registers: only its
Image export lines were brought up to date. Nothing committed; `NUMBERING.md` not touched; both
numbers are used.

## Decisions that are the user's

1. The three new Selection entries: wanted at all, or only the first half (the card asks).
   Built; taking them out is three rows of `src/actions.csv`, one separator row and one proc.
2. A separator after the four Selection entries, which stand first (the EPS entry was first).
   Alternative: the view's entries first.
3. A Selection entry unselects afterwards, as the EPS entry and the typed word do (their code
   is not touched). Alternative: keep the selection.
4. The refusal is a box, as the EPS entry's, with a longer sentence that names both ways on;
   the EPS entry's own sentence is left as it was. Alternative: a status line, no click.
5. The Command window shows `xschem print svg_view` (and `png_view`, `pdf_view`) for a pick of
   the view's entries; it showed `xschem print svg`.
6. The menus now follow beyond the four entries: ANY entry whose shown key the form or the
   user's files gave another action in the table, or took away, shows the table's key for its
   job or none (the card's sentence; in the user's form today that changes no entry). And they
   follow a typed `xschem bind key` at the next idle moment, and a `keybindings.csv` with no
   form. Alternative: the four entries alone, at the form's end alone.
7. A job with two keys shows the first in the table's order.
8. The walk leaves alone a text another hand put beside an entry since the last walk (it used
   to put back the text derived from the first one it saw). Needed because the walk can now run
   at an idle moment before a form sets a text of its own. No such text exists in the tree.
9. An older issue file was touched: one line in issue 1981's Limits points to issue 2003.

## New defects met beside the item (not cured)

- Tools > `Insert polygon` shows `P` in the stock form; the key is Shift+P (the engine's table:
  `key 80 0 canvas tools.insert_polygon`), and `p` is Symbol > `Place symbol pin`. See it:
  `sc/p3.tcl` on a display. (Issue 2003, Open 6.)
- `xschem print <format> <file> <w> <h> <x1> <y1> <x2> <y2>` with something selected ignores the
  area given and takes the selection's (read in `xschem_cmds_p()`: the `argc == 10 ||
  xctx->lastsel` arm; the stock rule of December 2023). Not run.
- In the copy of the user's settings the main window comes up 1307x1040 on a 1366x768 screen
  (`logs/reh1366.A.txt`, the window list in line C5): taller than the screen. Older; not looked
  into.

## Gaps I know of

- No row starts xschem with a `keybindings.csv` and no `--script`: the `else` in
  `Tcl_AppInit()` is measured by hand only (`logs/acckb.*.txt`).
- The rows give the engine the keys by its own door (`xschem callback`); real key events were
  pressed in the rehearsal, in the user's form.
- The menus of a second window were driven once by hand (`logs/reh2.A.txt`, lines c1, c2), no
  row; a second tab shares the first window's menu bar.
- The reference of the `xschem` commands under `doc/` was not regenerated for the three new
  words; the comment above the `print` branch names them.
- The user's own X server was not looked at (a private display with openbox).
- `PDF Selection Export` and `PDF/PS Export`: the texts inside the PDF were not compared, only
  the page and the size.
- Issue 2003's Limits list what is not followed (a job the menus do not know, a keypad key,
  Ctrl+Shift with a digit, the Command palette's key column).

## Findings

Both "Today" texts were measured first and hold.

### F1 (made and repaired in this pass): an entry named by an id of its own in the action table lost its key

My first cut took an entry's job from the action table wherever a row had the entry's command.
The table names many menu entries by an id of their own (`edit.rotate_in_place_selected_objects`,
command `xschem rotate_in_place`) while the key's action is the engine's (`edit.rotate_in_place`),
so an entry whose key was taken away showed none although the table had a second key for it.
Found by the rehearsal in the user's form (`logs/reh1920.firstcut.txt`, lines 13 to 15), not by
my rows, which ran on tables I wrote. Cure: `menukeys::action_of` (a job counts only where the
table has or shipped with a key for it). Rows P11, P11b, M8, M8b, M8c. After it every menu key
was measured again in the three forms: the same differences as before the repair.

### F2 (older, beside the item, not cured): an export into a folder that is not there says nothing on screen

File > Image export > `SVG Export`, a name typed into the file dialog whose folder does not
exist, `OK`: nothing is written, no box comes, the Command window holds only the echo, the
status line does not change (`logs/reh2.A.txt`, line d2; the same on the unrepaired product,
`logs/reh2.B.txt`, line d2). The writer is `svg_draw()`, the one the print key calls; issue
1614's guard holds (the grid stays on).

### F3 (withdrawn: my probe): `U` after `u` seemed not to bring the edit back

A first run of the rehearsal sent the key `U` with no Shift state, which the engine reads as
`u`. With Shift held the walk is as it should be (the states above). Left here so that nobody
reads the earlier log lines as a defect.

## What the driver must decide

1. Three C files are in this item (`src/scheduler.c`, `src/callback.c`, `src/xinit.c`), each a
   few lines: the port carries C.
2. The card leaves to the user whether the three Selection entries are wanted, or only the
   first half: they are built; it goes on the page as a question ("Decisions", 1 to 4).
3. The join: `menukeys::walk`, `menukeys::for_entry` and `menukeys::follow` are issue 1981's
   procs, changed here (arguments added at the end, old callers hold); no proc of
   `src/xschem.tcl` was touched. The tabs' item (T) calls `clone_canvas_bindings`, which calls
   `menukeys::follow`: nothing to join unless T changed that call.
4. F2 is older and beside the item (an export into a folder that is not there says nothing on
   screen): file it or look into it.
5. Two display runs of the family are not green and are the same on the unrepaired product:
   `test_descend_doors_1228` with a display (registered without one only) and
   `test_annot_declutter_1244` without a display (registered with one only).

## The repair pass after the second reader (8 December, from 13:05)

The reader's report: `/home/analog/gbs15/driver/verify9_M.md`; the rulings:
`/home/analog/gbs15/R9/rulings9_M.md`. Everything above this section is the state before this
pass; where it differs, this section and the two issue files hold. Lines ruled `stays`, `CARD`
or `CONFIRM CARD` were not changed.

### What is built

Procs and C functions changed or added in this pass, by full name:

- `export_selection` (src/action_registry.tcl), rewritten: it refuses while something is in
  hand; it asks for the file itself and looks at the folder before it asks the engine; it takes
  `eps` too. Added beside it: `export_in_hand`, `export_not_written`.
- `menukeys::of_code` (a lowercase letter's code with `shift` is not spelled),
  `menukeys::for_entry` and `menukeys::engine_for` (one line each: `menukeys::not_its_key`),
  `menukeys::walk` (the entry's job through `menukeys::entry_job`), `menukeys::follow` (the
  action table's labels and the owned keys, once per call). Added: `menukeys::not_its_key`,
  `menukeys::owners`, `menukeys::entry_job`, `menukeys::labels`.
- `svg_draw()` (src/svgdraw.c): after a failed open of the destination, `export_not_written`
  is called and `xctx->plotfile` is emptied. `xschem_cmds_p()` (src/scheduler.c): the comment of
  the three view words names `src/action_registry.tcl`.
- data: `src/actions.csv`, row `file.im_exp.eps`: its command is `export_selection eps` (it was
  `xschem print eps`).

By finding:

- F1 (a Selection entry with a move or a paste in hand put it down): `export_selection` asks
  `export_in_hand` first (the bits of `xschem get ui_state` for a wire, a line, a rectangle, a
  polygon or an arc begun, a move, a copy, a merge or a paste, a text, a symbol or a pin being
  placed) and says no on the status line and in the Command window; it calls nothing of the
  engine, so the thing in hand, the selection and the sheet are not touched. The EPS entry
  goes through the same proc. The typed words and the view's entries are as they were.
- F2 (the selection dropped with nothing written): the proc asks the chooser itself
  (`save_file_dialog`, the call the three writers make) and returns on `Cancel`; a folder that
  is not there or cannot be written, or a file that cannot be written, is said
  (`export_not_written`) and nothing is asked of the engine. Only then `xschem print <format>
  <file>` runs, which unselects.
- F3 (Options > `Enable orthogonal wiring` took the new key of `Insert line`): an entry whose
  shown key is the known job of another entry showing the same key is left as it was built
  (`menukeys::not_its_key`). "Known" needed one more source than the entry's command: Tools >
  `Insert line` runs `xschem line gui` while the action table's row `tools.insert_line` has
  `xschem line`; the entry is known by its LABEL, which that row carries
  (`menukeys::entry_job`). The stock texts are untouched; the older untrue `Shift-L` stays (a
  card).
- F4: a lowercase letter's code with `shift` is not spelled (one condition in
  `menukeys::of_code`); Ctrl+Alt with a function key is still spelled: a Limit of issue 2003.
- Older 1 (after one failed `SVG Export` the next press went to the same name without asking):
  built, in about ten minutes with its rows. `svg_draw()` forgets the destination and says it.
- F5 and Older 3: the papers (issue 2003: the sentence on a second key, the keys the menus
  cannot spell named truly, the rows that cannot fire, the bar's own entries; issue 2004: the
  sentences on the modified mark, the undo list and `Cancel` split between the view's entries
  and the Selection entries, the Limit for scripts). The bar: LOOKED: a key text beside the
  bar's own `Netlist` entry is not drawn (the place of the next entry, 733, and the bar's width,
  926, are the same with and without it; `sc/p5.tcl`, `logs/p5.bar.txt`), so bar entries are
  not treated apart and there is no row.

### Rows, each red before its repair

`test_export_view_and_selection_2004`: H0 to H4b (a display: a move begun with `m`, the device
carried, a paste by Ctrl+C and Ctrl+V, for `SVG Selection Export` and `EPS Selection Export`:
nothing written, still in hand, still selected, every wire where it was, the sheet not marked
edited, one undo finds nothing; the Command window told the way out; `SVG Export` with a move
in hand writes the view and leaves the move in hand), X1.*, X1b.* (a folder that is not there:
nothing written, still selected, said), X2.* (a display: `Cancel` in the chooser for the four
Selection entries: still selected), O1 to O3 (a failed `SVG Export` is said; the next press asks
again and writes; a `PNG Export` pressed after it asks for its own file). The fixture got two
wires.

Seen red on the product before this pass: without a display `logs/r2.s2004.pre.--nogui.log`:
7 FAILED: X1.svg, X1b.svg, X1.eps, X1b.eps, O1, O2, and S6 for its new words. With a display
`logs/r2.s2004.pre.gui.rows.log` (the first cut of `export_selection` and the EPS entry's old
command put back over the session, `sc/pre2.tcl`; the binary not yet rebuilt): 27 FAILED:
H1b, H1c, H2, H3b, H3c, H3d for both entries, H2b.eps, H2c.eps, H4b (the sheet marked edited by
the paste put down), X1.*, X1b.*, X2.svg, X2.png, X2.pdf, X2.eps, O1, O2, O3. My first display
run of the rows on that product ended as `TIMEOUT` after 200 s: once the old code had dropped
the selection, the next row's press met the nothing-selected box and waited. The rows now look
first (`hpress`) and fail instead of waiting. Not red before: H0, H1, H3 (the state the rows
start from), H2b.svg, H2c.svg (true before on this fixture), H4 (the view's entry was safe),
the `skip:` lines.

`test_menu_keys_follow_table_2003`: C5 (a lowercase code with `shift` is not spelled), P12,
P12b (the shared key: the other entry keeps its text; none where a form took the key), M9 (a
display: Shift+L moved to F11: `Insert line` shows `F11`, `Enable orthogonal wiring` keeps
`Shift-L`). Seen red: `logs/r2.s2003.pre.--nogui.log` (3 FAILED: C5, P12, P12b) and
`logs/r2.s2003.pre.gui.log` (4 FAILED: those and M9, `{1 F11 F11}`). M9 stayed red after my
first cut of the repair, which knew an entry's job by its command alone: `Insert line` is
known by its label. P12c (no entry known to own the key: as before) was not red.

### The user's form after the repairs (`sc/reh3.tcl`, 1366x768, `logs/reh3.A.txt`)

The reader's steps. Click `V4`, `m`: `SVG Selection Export`: nothing written, the move still
in hand (ui 40), `V4` still selected, status line `Put down what is in hand or press Escape
first (SVG Selection Export)`; the pointer moved, the entry again: the same; Escape: the 11
wires of the start, not marked edited; a click on `V4`, the entry again, a name typed: written.
Ctrl+C, Ctrl+V, the pointer moved (27 devices): the entry: nothing written, the paste still in
hand; Escape: 26 devices, not marked edited; one undo: nothing changes. `Cancel` in the chooser:
nothing written, `V4` still selected. A name in a folder that is not there: nothing written,
`V4` still selected, status line `Nothing was written: the folder is not there (export)`; the
entry again with a good name: written. The same eight steps with `EPS Selection Export`: the
same. `SVG Export` into the missing folder: said; pressed again: the chooser asks, the file is
written; `PNG Export` after another failed `SVG Export`: the chooser asks, the file is written.
Every menu key was measured again in the three forms (`logs/acc*.txt`): the differences are
those of the first pass, no more.

### What ran after the last change to the source

One run, one suite at a time through `run_suites.sh` (`fences3.sh`, verdict lines
`logs/fences3.txt`, 13:20 to 13:32, the load average between 14 and 23): 102 runs, 102 PASS.

- My two suites three times on each arm: `test_menu_keys_follow_table_2003` 32 checks without a
  display and 51 with one, three times each; `test_export_view_and_selection_2004` 28 and 71,
  three times each. Once more with `--logdir` after it (`logs/last3.out`): 51 and 71.
- The family of the first pass, each suite on the arms it is registered for (`arms.tcl` reads
  the two lists; `tmp/pairs3.txt`): 90 runs, 50 without a display and 40 with one, all PASS;
  the fences are among them without a display (`test_issue_stamp`, `test_home_isolation`,
  `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`,
  `test_ase_simchoice_1395`, `test_fluid_capture_1817`, `test_suite_watchdog_1403`,
  `test_no_untitled_litter`), and `test_alt2_new_tab_and_menu_keys_1981`,
  `test_svg_export_fail_1614`, `test_cmdmode_0201`. The two runs that were not green in the
  first pass were suites on an arm they are not registered for; they are not in this run.
- After it: `test_issue_stamp` without a display again (102 checks), `tclsh
  tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `check_lists.tcl`: 308 and
  247 entries, both end at `test_no_untitled_litter`, no entry twice; the first pass's
  rehearsal again at 1920x1080 (`logs/reh1920.A.txt`): as before, and `EPS Selection Export`
  with nothing selected says `EPS export works only on a selection` in its box.

Files now (`git status --short`; `src/svgdraw.c` is new in this pass):

     M doc/claude/issues/1981-alt2-in-a-block-opens-a-new-tab-and-menus-show-the-forms-key.md
     M src/action_registry.tcl
     M src/actions.csv
     M src/cadence_style_rc
     M src/callback.c
     M src/scheduler.c
     M src/startup_quiz_bank.tcl
     M src/svgdraw.c
     M src/xinit.c
     M tests/headless/dump_file_menu.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2003-a-menu-entry-shows-the-key-moved-in-the-editors-key-table.md
    ?? doc/claude/issues/2004-image-export-writes-the-view-whatever-is-selected.md
    ?? doc/claude/left_1915_batch/CREW_BRIEF.md
    ?? doc/claude/left_1915_batch/receipts/R9-M-fix.md
    ?? tests/headless/test_export_view_and_selection_2004.tcl
    ?? tests/headless/test_menu_keys_follow_table_2003.tcl

The simulator (COMMON.md, point 53): none of my probes or rehearsals of this pass starts a
simulation (no Run, no netlist; `reh3` and the key dumps do not open ASE-L). They ran with
`PATH=/home/analog/gbs15/R9/simbin:$PATH`; the linked binary was used 0 times. In the first
pass `reh2` opened the ASE-L window (minimized, then in front) and pressed nothing in it.

### Decisions that are the user's (this pass)

1. The refusal with something in hand is a line on the status bar and in the Command window,
   not a box (issue 2004, Open 7): a box takes the keyboard from the thing in hand.
2. The EPS entry now refuses with something in hand and keeps the selection when nothing was
   written (ruled); with nothing selected it says its old sentence (Open 4 stands).
3. `Enable orthogonal wiring` goes on showing `Shift-L` when Shift+L is moved or taken away
   (ruled: left alone); the untrue text itself is issue 2003, Open 7.

### Gaps I know of (this pass)

- `PNG Export` and `PDF/PS Export` into a folder that is not there were not looked at (issue
  2004, Limits).
- The in-hand rows take a move and a paste in hand; a placement, a wire begun and a copy are
  refused by the same test of the same bits and have no row of their own.
- A capital's code with `shift` in the table (`key 75 alt+shift`) is still spelled; whether it
  can fire was not measured.
- The Command window's sentence was asserted by the rows through a stand-in; in the rehearsal I
  read the status line and the window's LAST line, which is the echo of the pick (the sentence
  stands above it).

## The last small pass (8 December, 13:58 to 14:01): two defects the repairs made

The closing read (`/home/analog/gbs15/driver/verify9_M.md`, "Closing read of the repair pass")
found F1 to F5 and Older 1 closed and two LOW defects made by the repairs. No C changed.

- C1 (Tools > `Insert polygon` no longer followed its own key): `menukeys::not_its_key` (4
  lines now: its `if` line changed, one line removed, the answer line changed) holds only for an
  entry whose job the menus do NOT know. Rows P13 (both arms) and M10, M10b (a display: Shift+P
  taken away: `Insert polygon` shows none and `Place symbol pin` keeps `P`; its job put on F9:
  `F9`), red before (`logs/r3.s2003.pre.nogui.log`: `{P P}`; `logs/r3.s2003.pre.gui.log`:
  `{1 P P}`, `{1 P}`). Row M9 (`Enable orthogonal wiring` left alone) still holds. The two
  sentences of issue 2003 are true again, read off the menus (`sc/p6.tcl`, `logs/p6.txt`): a
  second key for `tools.insert_polygon`: `Shift+P`; `p` given another action: `Shift+P`.
- C2 (a Selection entry refused a writable file in a folder that cannot be written):
  `export_selection` (39 lines now: one condition line became two, with two comment lines) asks
  about a file that is there itself, and about the folder only for a new name and for a PDF
  (written through a second file beside it, as it was). Row X3 (both arms: `old.svg`, writable,
  in a folder of mode 0555: the cut-out is written), red before
  (`logs/r3.s2004.pre.nogui.log`: `{0 0 {{R2}}}`); X3b (a new name in that folder: nothing
  written, still selected) is a guard and was not red.
- Papers: issue 2004, Open 7, carries the reader's facts for the card (at the user's saved
  window size the status line's lower edge is at y=1120 on both screens and the Command window
  lies under the main window); its Limits say that a wire tool pressed with no first point is
  not refused and that `PNG Export` and `PDF/PS Export` into a missing folder say nothing, as
  before.

Ran after the change, one at a time: `test_menu_keys_follow_table_2003` 33 checks without a
display, 54 with one; `test_export_view_and_selection_2004` 30 and 73; on the arms they are
registered for: `test_alt2_new_tab_and_menu_keys_1981` (6 / 41), `test_cmdmode_0201` (106 /
125), `test_svg_export_fail_1614` (8, no display), `test_startup_quiz` (457 / 542),
`test_toggle_case` (12 / 13); `test_issue_stamp` (102); `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (`logs/r3.*.log`,
`logs/fences4.txt`). Not built: nothing of this pass. Not run again: the whole family and the
rehearsals in the user's form (the change is two conditions).
