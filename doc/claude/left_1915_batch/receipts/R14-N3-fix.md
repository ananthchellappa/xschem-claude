# R14-N3-fix: Ctrl+Up and Ctrl+Down make every pin of the sheet 10 per cent bigger or smaller (issue 2284)

Builder's receipt, 13 December 2026. Copy `/home/analog/g14n3` (a linked worktree at
`764c0bf5d`, nothing committed), the build of before `/home/analog/g14wb`, probes, logs and the
rehearsal in `/home/analog/gbs15/R14/N3/` (`work/`, `reh/`). Issue file:
`doc/claude/issues/2284-ctrl-up-and-ctrl-down-make-every-pin-of-the-sheet-bigger-or-smaller.md`.
Suite: `tests/headless/test_pins_size_keys_2284.tcl` (registered in both lists).

**A repair pass followed** (the rulings R1 to R7 on the second reader's findings): its section
`## The repair pass` stands after `## What the driver must decide`. **A last small pass followed
it** (the rulings L1 to L6 on the closing reader's findings): its section `## The last pass`
stands at the end, and where the repair pass's section says otherwise the last pass's
holds: `symbol_bbox()` writes the eight stock doubles at every call, for every instance, and
the two lines that pull and sync the annotation caches stand in `symbol_bbox()` itself.
`## Join` is whole for the item and the two passes together. Where a sentence of the item's
own sections says otherwise, the repair pass's section holds: the smallest size is 0.5 and not 0.25 (7 presses down, `0.513158`); the wiring reads a
sized pin's stock body; Make Symbol leaves the size out; the box of a pin whose direction is
changed is measured at once (this receipt's own F1 is cured); the text-size, snap, grid and
case chords over a graph were measured (this receipt's own F2).

**Functions and procs changed or added (full names).**
Added: `inst_pin_scale()` (`src/draw.c`), `pin_scale_write()` (`src/scheduler.c`, static),
`new_pin_takes_sheet_size()` (`src/actions.c`, static), the branch `pins_size` of
`xschem_cmds_p()` (`src/scheduler.c`), the macro `ROTATION_PS` and the flag bit `PIN_SCALED` with the three
figures `PIN_SCALE_MIN`, `PIN_SCALE_MAX`, `PIN_SCALE_STEP` (`src/xschem.h`), two rows of
`action_registry[]` (`src/callback.c`: `edit.pins_bigger`, `edit.pins_smaller`).
Changed: `set_inst_flags()`, `place_symbol()` (`src/actions.c`); `draw_symbol()`,
`draw_temp_symbol_parts()`, `inst_text_bbox()` (`src/draw.c`); `symbol_bbox()`
(`src/select.c`); `svg_draw_symbol()` (`src/svgdraw.c`); `ps_draw_symbol()`
(`src/psprint.c`); `schpin::edit_form` (`src/xschem.tcl`). Four lines and a comment in
`src/cadence_style_rc`; one entry (`pins-size-keys`) in `src/startup_quiz_bank.tcl`; one row in
`doc/new_tcl_commands.md`; one line in each list of `tests/run_regression.tcl`.
No line of `handle_key_press()` or of any other function of `src/callback.c` was changed.

## What the user asked, and what was there

"Get me support (and update cadence_style_rc) for Ctrl+Up/Dwn_Arrow to increase/decrease size
(and text-size) of ALL pins (input/output/input-output) in the schematic by 10%. Helpful for
large schematics. It was a big time-saver in cadence."

Before: a pin instance is drawn at the size of its symbol; no attribute of an instance changes
that. Ctrl+Up and Ctrl+Down pan in the stock settings (an arrow key with a modifier reaches
the pan of the plain arrow; measured, row K1), and the Cadence-style settings had no line for
the two chords (read). With the pointer over a graph the key goes to the graph (read:
`handle_key_press()`).

## What is built

- **The size of a pin** is one attribute on the pin instance, `pin_scale=<factor>`, read by
  `inst_pin_scale()`: exactly 1 unless the instance's symbol is of type `ipin`, `opin` or
  `iopin` and the value is a number from 0.5 to 8. `set_inst_flags()` sets the bit
  `PIN_SCALED` when the attribute's name is in the instance's text, so an instance without it
  costs one bit test.
- **Drawing.** `ROTATION_PS` is `ROTATION` about the symbol's origin, then a multiplication by
  the factor. The six functions that turn a symbol's shapes into sheet coordinates use it, and
  multiply text sizes and arc radii by the factor. With the factor 1 the multiplication is by
  1.0, so every other instance comes out bit for bit as before (rows A18, N0 to N4 hold what
  follows from it; the pixel suites of the fence list are green).
- **Nothing of the symbol is changed**, so the connection point (`get_inst_pin_coord()`, the
  symbol's pin rectangle) is where it was: the origin of the three pin symbols of `devices/`.
- **The command** `xschem pins_size bigger|smaller|<factor>`: the LARGEST factor of the sheet's
  pins times 1.1 or divided by 1.1 (or the typed factor), written to EVERY pin; one undo step;
  the sheet modified; the factor as the answer. Bounds 0.5 and 8.
- **The two actions** `edit.pins_bigger` and `edit.pins_smaller` (Tcl-backed rows, so the
  session log gets the command's own line), and in `src/cadence_style_rc`:
  `xschem bind key 65362 ctrl canvas edit.pins_bigger idle` and
  `xschem bind key 65364 ctrl canvas edit.pins_smaller idle`, and two lines that leave the
  two chords to a graph when the pointer is over one (`... ctrl graph graph.forward`), as the
  stock settings do. The three other
  `cadence_style_rc` files (`sky130A/`, `gf180mcuD/`, `ihp-sg13g2/`) only `source` this one
  (read; no line of their own binds a key), so they were not changed. The stock settings bind
  nothing new: there the two chords pan as before.
- **A pin placed later** takes the sheet's size (`new_pin_takes_sheet_size()` in
  `place_symbol()`), when every other pin of the sheet has one and the same size other than 1.
- **The form `Edit Pin`** (`schpin::edit_form`) shows a line `Size:` `<f> times the stock size`
  when the pin has a size, and keeps the attribute over a change of name or direction.
- **A tip of the day**, `pins-size-keys`, topic `{Labels and pins}` (5 of the topic's 6 after
  it), with a proof that reads the command, the registry row and the two rc lines.
- **The issue file** (stamped `claim=fixed`, `open=6`), **the look card**
  `/home/analog/gbs15/R14/N3/N3_look.md` (see the first line of "What the driver must decide").

What a designer sees is in the issue file's "What it does now"; its sentences were read
against the suite's rows and the rehearsal's logs once more after the last change.

## Proof that the netlist and the wiring are untouched

- **Bytes of the netlist** (rows N0 to N4, every arm): three sheets, each at the factors 1.21,
  2.5 and 0.5 against the stock size: (1) the suite's own sheet (three pins, a wire on each) in
  spice, verilog and vhdl; (2) a copy of `tests/headless/fixtures/ase_hier`, the pins of both
  blocks below the bench saved at each factor, the bench netlisted whole, flat and in verilog;
  (3) a copy of `xschem_library/examples/mos_power_ampli.sch` in spice and vhdl; and the
  suite's sheet in the two other formats, tedax and spectre (row N5). Identical bytes
  everywhere. First probe (`work/probe1.tcl`): the same on `mos_power_ampli.sch` in
  three formats, md5 by md5.
- **The connection point** (rows W1 to W3): at 2.5 each pin is on the net it was on and the
  resistor's end is on the input pin's net; `xschem instance_pin_coord` of each pin is the
  number it was; a highlight of the net, and a selection of what it runs through, take the pin
  and its wire.
- **What reads an instance's box in the wiring and netlist code** (read, by function):
  `hash_inst()` (the spatial hash of instances: rebuilt after a press, `prep_hash_inst = 0`);
  `get_pin_escape_normal()` (the side a pin leaves its body by: it compares where the pin
  lies in the box, and a pin's box grows about the pin itself, so the comparison holds; read,
  not measured); `break_wires_at_pins()` with `remove` (Tools > `Remove wires running through
  selected inst. pins`: it reads the drawn body, see Gaps); the fluid passes read the
  SYMBOL's box (`fluid_inst_body_box()`), which is unscaled. **Corrected:** that sentence was
  wrong. Five functions of the fluid passes read the INSTANCE's box, which grew with the pin,
  and a wired device dragged near a pin at 7.4 got other wires than at the stock size (7 of
  46 moves measured). They and `break_wires_at_pins()` now read the stock-size box through
  `inst_wire_box()`: see "The repair pass", R1. `doc/claude/WIRING.md`'s parts
  on pins were read: the connection itself is `get_inst_pin_coord()` and the symbol's pin
  rectangles, which do not read `pin_scale`.
- **A sheet saved after the keys in the xschem of before** (`work/compat.tcl`, with
  `/home/analog/g14wb`): a copy of `mos_power_ampli.sch` saved at 1.331 (6 attribute lines);
  the build of before loads it (117 instances, not modified), writes a netlist with the md5 of
  the stock sheet's (`1cd2ff87…`), draws the pins at the stock size, answers the attribute to
  `xschem getprop`; saved again there, the file has the same bytes; after an edit there the 6
  attributes are still in the file; the new build loads that file at 1.331; `xschem pins_size 1`
  leaves no attribute line.
- **Back to the stock size is the file it was** (row S3): bigger, smaller, save: identical
  bytes with the sheet before the keys.

## Rows, and how each was seen red

The suite ran on the build of before (`XSCHEM=/home/analog/g14wb/src/xschem`, the suite of my
copy). First cut of the suite: `RESULT: 46 FAILED (25 passed)` without a display, `60 FAILED
(30 passed)` with one. Seven of the rows that were green there (A18, U1, S3, W1, W3, K3, V3)
were then made to read a size as well. The suite as it is handed over, on the build of
before (`work/before4_nogui.out`, `work/before4_.out`): see "What ran". The rows that are
green on the build of before, and why each is: A1, B1, F4, K1, N0, N2, P1, T1, T5, T8, W2,
X0 state the stock behaviour, which must hold before and after; T2, T3, T9 read the text of
the rc files; A12, P3, P4, P5, R5, U2, U3, U4, U6 hold there because nothing is ever written
there (as many presses back as forth, a pin that takes no size, an undo that changes nothing
more): each of these has a row beside it that is red there (A9 and A11, P2, R4, U1 and U5).
Rows K6 to K8, N5, F5 and R8 to R10 were added last (each is red on the build of before);
K8 and T9 were seen red on my own build before the rc file had its two `graph` lines
(`work/s_r7_red.out`: with the pointer over a graph the pins took 1.1).

| group | what it holds | arm |
|---|---|---|
| A1 to A22 | the command: bigger, smaller, a typed factor, the largest rules a mixed sheet, 21 presses up and 14 down then the refusal with its sentence, n up and n down end with no attribute, no pin, a wrong word, read-only by the command, labels and devices untouched, the selection kept | all |
| U1 to U8 | one undo step a press, redo, a refused press makes no step, both kinds of undo | all |
| S1 to S3 | save and load keep the size; back at the stock size the file's bytes are the old ones | all |
| N0 to N5 | the netlists' bytes (above) | all |
| W1 to W3 | net of each pin, connection point, highlight | all |
| B1 to B7 | the instance's box follows the factor about the connection point; `instance_at` takes the bigger body and not the place beside it | all |
| R1 to R10 | rotate and flip in place at a size (the connection point does not move); a copy carries the size, its undo and redo; a press writes the copy too; a pin copied to the clipboard and pasted carries the size, undo and redo of the paste; pasted on a sheet of stock pins it keeps its size and one press makes all equal | all |
| P1 to P5 | a pin placed later takes the sheet's size; not when the sizes differ or are stock, not when it brings its own; a label or a resistor placed takes none | all |
| T1 to T9 | the stock table has no Ctrl+Up or Ctrl+Down row; the rc file's own lines are read out of the file and run; the three other rc files bind nothing; Alt+Up and Alt+Down untouched; the engine given the chord sizes the pins; plain Up pans | all |
| V1 to V3 | hover outline, the selection's pixels (2 to 3 times as wide and high at 2.5), the key `f` at 8 holds every pin's whole box | display |
| K1 to K8 | real keys on the canvas: stock settings pan; with the rc lines Ctrl+Up sizes and does not pan; back to stock; `u`; plain Up pans; a wire in hand (the sentence, the view not moved); a read-only sheet (the box `Read-only view`, once); the pointer over a graph (the chord is the graph's) | display |
| X0 to X2 | SVG, PostScript and PDF of the view: the pin's arrow and its text read as numbers in the file, 2.5 times those of the stock size (PDF streams inflated) | display |
| F1 to F5 | the form `Edit Pin`: the line `Size:`, kept over a rename and a change of direction, absent at the stock size; a value typed by hand (`08`, `2abc`, `big`, `40`): the form names the size that is drawn | display |
| H1 to H3 | a wire in hand refuses the command and stays in hand; after Escape it is taken; the Command window is told a refusal once and nothing of a press that is taken | display |
| L1 to L4 | the session log: one command line a press, a refused press is a comment, the log given again ends at the same sizes | `--logdir` |

## What ran

One suite at a time behind the guard, each as `env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui|--logdir] <suite>` from the copy's root (a private Xvfb
with openbox at 1920x1080), `TMPDIR=/home/analog/t14/n3`, niced. One verdict line a run in
`work/fence_*.txt` (written by `work/fence.sh`); the whole output of every run that did not
pass beside it; my suite's whole outputs in `work/s_r10_*.out`.

**The item's suite as it is handed over** (99 rows by name; the netlist rows count once a
factor):

- without a display: `PASS | test_pins_size_keys_2284 run 1/1 RESULT: ALL PASS (79 checks)`.
  Its skip lines: `skip: V1-V3 K1-K8 X0-X2 F1-F5 H1-H3 the hover outline, the selection's
  pixels, the real keys, the exports and the property form need a display` and `skip: L1-L4
  the action log is off (run_suites.sh --logdir runs them)`.
- with a display: `RESULT: ALL PASS (103 checks)`. Its skip line: `skip: L1-L4 the action log
  is off (run_suites.sh --logdir runs them)`.
- `--logdir`: `RESULT: ALL PASS (107 checks)`. No skip line: every row ran on this arm.
- on the build of before (`work/before4_nogui.out`, `work/before4_.out`): without a display
  `RESULT: 58 FAILED (21 passed)`, with one `RESULT: 79 FAILED (24 passed)`.

**The fences.** `work/list1.txt` (33 suites: the gates every item meets, and the suites of
pins, keys, the table, forms, exports, the selection's pixels), run before the last changes;
`work/list3.txt` (13: the suites that read the rc file or the binding table, and the gates
that read the tree's text), run on all three arms AFTER the rc file's last change;
`work/list4.txt` (5: the pin forms and the quiz), run after the form's last change;
`work/list2.txt` (39: the wider family: hover, exports, pin names, wires, undo, the key
table's other suites, the graphs' keys).

| list | without a display | with a display | `--logdir` |
|---|---|---|---|
| 1 (33) | 23 PASS, 6 say they need a display, 4 print no verdict without one | 31 PASS, 1 says it needs `--nogui`, 1 no verdict | 30 PASS, 1 FAIL, 1 needs `--nogui`, 1 no verdict |
| 3 (13) | 7 PASS, 5 say they need a display, 1 prints no verdict without one | 13 PASS | 13 PASS |
| 4 (5) | 4 PASS, 1 says it needs a display | 5 PASS | not run |
| 2 (39) | 29 PASS, 2 say they need a display, 8 print no verdict without one | 38 PASS, 1 no verdict | 5 of them (`work/list6.txt`: the ones with rows for the session log): 5 PASS |
| 5 (4: `test_issue_stamp`, `test_registered_banner_1626`, `test_home_isolation`, `test_no_untitled_litter`; run twice, the second time after the last edit of the sources, the suite and the issue file: `work/fence_*_l5b.txt`) | 4 PASS, both times | 4 PASS, both times (and `test_issue_stamp` once more after the issue file's last sentence: 102 checks) | not run again |

Every verdict that is not PASS, by name:

- `test_home_isolation`, list 1, `--logdir`, 02:42: `RESULT: 1 FAILED (122 passed)`, row
  `H2b-the-persistent-display-inherits-no-harness-variable` (`openbox {}`: the fixture
  display's window manager had no pid when the row read it). The same suite: `ALL PASS (123
  checks)` on the two other arms in list 1 and on all three arms in list 3 (the `--logdir`
  one at 02:56) and in the last run of the gates (list 5). It did not come back; no line of
  this change is near it. Named for the driver.
- `test_ciw_autocomplete`: `NORESULT (binary never reported)` on every arm, and the same on
  the build of before (`work/before_ciw_autocomplete.out`); it is not in
  `tests/run_regression.tcl`.
- `test_keybindings_help`, `test_create_instance` (neither is in `tests/run_regression.tcl`)
  and `test_annot_declutter_1244` (in the display list only): no verdict without a display,
  PASS with one. The same in list 2 for `test_hover_highlight`, `test_bindings_file`,
  `test_binding_precedence`, `test_remap`, `test_accelerators`, `test_gesture_bindings` and
  `test_launch_context`: no verdict without a display, PASS with one.
- `test_phase3_mints` (not in `tests/run_regression.tcl`): no verdict without a display or
  with one; its header says it is run with `--logdir`, and there it passed.
- Self-skips (the suite says which arm it needs and runs nothing): without a display
  `test_prop_form_readonly`, `test_snap_bindkeys`, `test_readonly_action_dispatch`,
  `test_action_log_dispatch`, `test_statusmsg_hold_0248`, `test_selection_look_pixels`,
  `test_key_graph_context`, `test_rdw_keys_1245`, `test_paste_at_log`; with a display and on
  `--logdir` `test_placement_wire_gate`
  (it needs `--nogui`, where it passed with 189 checks).
- Skip lines inside runs that passed (the column `skips=` of the fence files):
  `test_no_untitled_litter` (1, and 2 without a display), `test_ev_precision_bound_1606`,
  `test_ps_valid_1350`, `test_typeless_symbol_1603`, `test_pin_marker_1724`,
  `test_menu_keys_follow_table_2003`, and without a display `test_form_stays_other_tab_2165`
  (37; it ran 0 checks there) and `test_second_door_form_up_2166` (33). In list 2 and its
  five on `--logdir`: `test_action_pos_2162`, `test_callback_argc`,
  `test_export_that_writes_takes_line_away_2158`, `test_export_view_and_selection_2004`,
  `test_fluid_capture_1817`, `test_given_up_leaves_no_step_1977`,
  `test_hover_pin_release_2223`, `test_op_annot`,
  `test_pin_names_stay_on_a_symbol_sheet_2046`,
  `test_two_menu_texts_name_their_own_key_2059`, `test_wave_zoom_other_scale_2141`,
  `test_wire_end_click_selects_its_wire_2237` (rows of theirs that need another arm; the
  count of each run is in the files).

Counts of the gates on the last run of each: `test_startup_quiz` 736 checks without a
display and 821 with one (after the form's last change); `test_issue_stamp` 102 on every arm
with the issue file in place; `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
`test_registered_banner_1626` 10; `test_no_untitled_litter` 28 without a display and 29 with one; the round's
`check_lists.tcl`: both lists end with `test_no_untitled_litter`, no duplicate, no stray
entry, the quiz bank complete with 539 questions.

Not run: the whole regression (the rules: the driver's), and most of the suites that name
the rc file (98 files of `tests/headless/` name it, most to source it for its other
settings; a search of `tests/` for a press of Ctrl+Up or Ctrl+Down found this item's suite
alone, and the nine other suites that name the arrow keys' numbers are in lists 1 to 3).

## Checks beside the suite

- **Build.** `make -C src` (serial, behind the guard) four times, rc 0; a whole rebuild shows
  the 5 warnings of the build of before (one in `actions.c`, one in `util.c`, three in
  `token.c`; `work/make*.log`), none new.
- **Two processes, the session log** (`work/twoproc.tcl`, `--logdir` in my folder): a session
  of 3 presses up, 1 down, 20 down (4 of them refused), 1 up, `u`, 1 up ended with all 6 pins
  at 0.289664 and the sheet modified; its log holds 22 command lines, 4 `# failed:` comments
  and 1 `xschem undo`; a second xschem given that log on the same sheet ended at the same
  sizes.
- **Time** (`work/timing.tcl`, 300 redraws each, two runs each build, microseconds a redraw,
  1300x900): `mos_power_ampli.sch` before 6476 / 6884, after 6712 / 7062;
  `stdcells_xspice.sch` 938 / 1064 against 940 / 968; `bandgap.sch` 2946 / 3279 against
  3132 / 3092: inside the spread between two runs. With the pins at 2: 7787 / 7679,
  1062 / 1006, 3299 / 3396. One press up and one down together: 25534 / 23512, 5359 / 4835,
  8396 / 10959.
- **Memory** (`work/mem.tcl`, without a display, a copy of `mos_power_ampli.sch`, 117
  instances): the process held 31672 kB before the presses and 31976 kB after 400 presses (200
  up, 200 down, each one undo step); the peak is the same figure. The change keeps nothing of
  its own in memory but the attribute's text on each pin.
- **The rehearsal in the user's form** (`reh/run.sh`, the card's four lines typed, a copy of
  the user's settings as a throwaway home, `bandgap.sch` of the sky130 benches, 6 pins), on a
  private screen of 1366x768 and of 1920x1080 (`reh/logs/look3_768.txt`, `look3_1080.txt`,
  pictures in `reh/shots/`): no missing symbol; the Library Manager holds the keyboard at the
  start and the Tip of the day goes with `Close`; three Ctrl+Up give `Pin size: 6 pins set to
  1.331 times the stock size`, the title `bandgap.sch*`, and `xschem pins_size bigger` as the
  Command window's last line; Ctrl+Down 1.21; `u` 1.331; Shift+U 1.21; the 17th Ctrl+Down is
  refused with its sentence in the status line and the Command window; `xschem pins_size 2`
  typed in the Command window; plain Up pans; a click on `EN_N` and `q` open `Edit Pin` with
  `Size:` `2 times the stock size`, OK and Cancel whole on the screen at both sizes; File >
  `Quit Xschem` asks `Ask Save` and `No` ends with exit 0. No autosave file was left in the
  tree or the scratch workarea. After the last change to the rc file and the form the card
  was typed once more at 1366x768 (`reh/logs/look5_768.txt`): line for line the earlier run
  but for the log's name and the tip's size. (`look4_768.txt` is a run of mine that did not
  answer the box at the end: started without the probe's answer, ended by the probe with
  the box up; it left `bandgap~.sch` in the scratch workarea of the throwaway home, which
  the card's first line removed at the next run.)
- **What was searched before building** (point 76): `/usr/bin/grep -rlni 'pin size\|pins
  bigger\|size of.*pins\|pin_scale\|Ctrl+Up\|Ctrl-Up\|Control-Up' doc/claude/issues` printed
  nothing; `tests/headless/owed.sh show` holds no entry on pins' size or the arrow keys. No
  question the user kept touches this item.
- **User-facing documents.** No document of `doc/` lists the Cadence-style keys (searched for
  the snap keys' names): the list is the rc file's own comments, which got the four lines.
  `doc/new_tcl_commands.md` lists commands: one row added.

## Every choice built that the brief does not spell out (cards)

Each: what was asked / what is built / the other option / how to undo.

1. **The attribute's name.** Asked: one attribute, `pin_scale` suggested. Built: `pin_scale`
   (no file of the tree at `764c0bf5d` holds the word: `git grep`).
   Other: a name of the house's `pin_*` family read by nothing else. Undo: the name is in
   `inst_pin_scale()`, `set_inst_flags()`, `pin_scale_write()`, `new_pin_takes_sheet_size()`,
   the branch `pins_size`, `schpin::edit_form`.
2. **A step is an exact power of 1.1.** Asked: times 1.1, divided by 1.1. Built: a factor
   within one thousandth of a whole number of steps from the stock size is written as that
   power, six figures (`1.331`, `0.826446`), so as many presses back as forth end with no
   attribute. Other: the plain product of the presses (whether it drifts within the six
   figures that are written was not measured). Undo: the three lines with `log()` in the
   branch.
3. **The bounds are inclusive and the keys stop before them.** Asked: 0.25 and 8, beyond one
   sentence; the smallest was then ruled 0.5 (R2 of the repair pass). Built: a typed 8 or 0.5
   is taken; from the stock size the keys reach 7.40025 (21 presses up) and 0.513158 (7
   presses down), the press beyond is refused (rows A9, A12b and A14, green in the last
   pass's runs on its build). Other: the last press lands on the bound itself
   (then the way back no longer ends at the stock size). Undo: the bounds test of the branch.
4. **A value typed by hand.** Asked: nothing. Built: it is read by the number it begins with
   (`08` is 8, `2abc` is 2: C's `atof()`); one that begins with no number, or whose number
   is beyond the bounds, is drawn at the stock size, kept in the file, and counted as 1 by
   the next press; the form names the size that is drawn (row F5). Other: clamp to the
   nearest bound; or refuse all but a clean number. Undo: the last lines of
   `inst_pin_scale()`.
5. **Where the attribute sits.** Asked: one attribute on the instance. Built: at the END of
   the pin's attributes after one space, and cut off exactly there again, so a sheet back at
   the stock size is byte for byte the old file. Other: the house's `subst_token()` (measured:
   it puts the attribute on a line of its own and leaves that line's break on removal). Undo:
   `pin_scale_write()`.
6. **A refusal is an error.** Asked: one sentence, nothing changed. Built: the sentence in the
   status line (held five seconds), in the Command window, and as the command's error, so the
   session log writes `# failed: xschem pins_size bigger` (a comment) and a script's `catch`
   sees it. Other: a sentence and a normal return (the log would then carry a line that acts
   on another sheet when given again). Undo: the block after `if(msg[0])`.
7. **The line of a press that is taken.** Asked: nothing. Built: `Pin size: 6 pins set to
   1.331 times the stock size`, held five seconds; nothing in the Command window but the
   command's logged line. Other: no line (a press at a size where 10 per cent is hard to see
   would say nothing). Undo: the last `statusmsg_hold()` of the branch.
8. **Something in hand** (a wire, a move, a copy, a paste, a placement, a shape being drawn).
   Asked: nothing. Built: refused with one sentence; the thing stays in hand. Other: take the
   press (its undo step would sit in the middle of the move). Undo: the `ui_state` test.
9. **A pin placed later.** Asked: "if it is one small place". Built: it is (`place_symbol()`,
   so a placement by hand and `xschem instance` by a script alike); only when all
   other pins have one same size other than 1. A pasted or copied pin keeps its own. Other:
   stock size always. Undo: the one call in `place_symbol()`.
10. **The form.** Asked: the form shows and keeps the attribute. Built: the form of a pin is
    `Edit Pin` (name and direction), which got one line to read. Other: a field to type the
    size of that one pin (the next press makes all equal again). Undo: the block with
    `.dialog.f.ls` in `schpin::edit_form`.
11. **The attribute on something that is no pin** (a label, a device). Asked: pins only.
    Built: kept, ignored, never written by the command. Other: none sensible.
12. **Read-only.** Asked: refused with one sentence. Built: by the command the house's
    sentence (`scheduler_readonly_reject()`); by the key the house's box `Read-only view`
    (`readonly_block()`, what every table action that edits gets). Other: the sentence for the
    key too (a special case in the dispatcher: outside the brief's bounds for `callback.c`).
13. **No rows in `src/actions.csv`.** Asked: two named actions. Built: registry rows only
    (`edit.text_grow` has no row in that file either; `view.snap_double` has one); so Help >
    `Keybindings (from table)` shows `Ctrl+Up  edit.pins_bigger (when idle)` and the Command
    palette has no entry. Other: two rows with labels (the file is read by many suites).
    Undo: nothing to undo.
14. **The word `idle` on the two rc lines.** Asked: nothing. Built: while another command is
    still running the chord is not taken by the table and does what it did before (read from
    the code, not measured), as the table's own rows of undo and redo are marked. Other:
    without the word (a press could then write pins in the middle of another command). Undo:
    the word.
15. **The command writes every pin, a typed factor too**, and leaves the selection as it was.
    Asked: every pin. Other: only the selected pins when some are selected (a second meaning
    for one key). Undo: none needed.
16. **The sheet in view only.** Asked: "ALL pins ... in the schematic". Built: the sheet in
    view. Other: the blocks below too (it writes other files). See the user's decisions.
17. **Ctrl+Up and Ctrl+Down no longer pan in the Cadence-style settings** (the plain arrows
    do); the stock settings are as they were. Asked for by the item itself; named because a
    designer who panned with them will notice. The user's own settings folder was read (not
    written): it holds no key table of its own and no line with the two keys' numbers, so the
    pan (and over a graph the graph's own use) is all the two chords did there.
18. **The document.** One row in `doc/new_tcl_commands.md` section F, whose heading count went
    from 8 to 9. Undo: the row and the figure.
19. **The tip's topic**: `{Labels and pins}`, which had room.
20. **The pointer over a graph.** Asked: nothing. Built: there the two chords stay the
    graph's, as in the stock settings (two more lines in the rc file). Other: the pins are
    sized wherever the pointer is; that is what the two lines on the sheet alone did (row K8
    was red so: the pins took 1.1 with the pointer over a graph), and it takes a key from the
    graph. Undo: the two `graph` lines.

21. **The command's name.** Asked: `xschem pins_size bigger|smaller|<factor>`, and to say
    if the house style asked for another. Built: that name. The house's commands about pins
    are of both shapes (`pin_names`, `pin_marker`, `set_pin_type`, `check_pin_names`,
    `instance_pins`); none is called `pins_size` or `pin_scale`, and no other name was
    chosen. Undo: the branch's one `strcmp`, the registry's two rows, the tip's proof.

## Decisions that are the user's

1. **A press on a bench: the pins of the blocks below too?** Built: the sheet in view. The
   other writes the files of other sheets from one key press.
2. **Labels (`lab_pin`, `lab_wire`): should they grow with the pins?** Built: pins only, as
   asked. On a sheet wired by labels the pins are few.
3. **`Edit Pin`: a field for one pin's size, or the line to read?** Built: the line.
4. **Rows in `src/actions.csv`** for a label in Help > `Keybindings (from table)` and an entry
   in the Command palette? Not built.
5. **The split**: the chords in the Cadence-style settings only, the command and the two
   actions everywhere. Is that wanted, or the chords in the stock settings too (where they
   pan today)?
6. **The pointer over a graph**: the two chords stay the graph's (built, card 20), or size
   the pins there too?

## Gaps I know of

- Not measured, read from the code: a pin symbol of one's own whose connection point is not
  the symbol's origin (the body grows about the origin; the connection holds); the place that
  takes a pin's own connection square (the stock square); Tools > `Remove wires running
  through selected inst. pins` on a bigger pin (`break_wires_at_pins()` reads the drawn body);
  the chord while another command is still running (`idle`).
- Not measured at all: what a graph does with the chord it is left (its own code, unchanged);
  a second tab or window (the command acts on the window's own sheet as
  every command of `scheduler()` does); one level down in a block (the rows save each sheet at
  a size and netlist from the top, they do not press a key below); the symbol view (a symbol
  holds no pin instances: the sentence for "no pin" is what the command says there, by the
  code).
- **The status line of the main window is below the screen's edge with the user's saved window
  places** (the window comes up 1307x1040 at +51+30; measured at 1366x768 and at 1920x1080)
  until the window is maximized. The Command window shows the command of each press and the
  sentence of each refusal; the size after a press that is taken is said in the status line
  only. The look card says so.
- **The Command window comes up behind the main window** with the user's saved window
  places (the rehearsal's stacking order at both screen sizes: the Command window lowest, its
  rectangle inside the main window's). So a refusal's sentence is in a status line that may
  be below the screen and in a window that is covered, until the user maximizes or brings
  the Command window forward. The look card says both. Older than this item; it is what
  every sentence of the house meets on that screen.
- **Pins that stand 20 apart overlap at size 2** (the five stacked input pins of `bandgap.sch`
  in the rehearsal's pictures): what bigger pins do on a tight sheet.
- The selection's pixels were read for one pin (row V2), not for every direction.
- The PNG export was not read in a file (it draws with `draw_symbol()`, the screen's own
  function; SVG, PostScript and PDF have their own functions and their rows).
- After `u` the held line of the press that was undone can still stand for its five seconds
  (it says what was SET).

## Findings

### F1 low, older, beside the item: a pin's box is stale after its direction is changed

`work/probe5.tcl`, the same on `/home/analog/g14wb`: after a change of a pin's direction (the
form `Edit Pin`, `xschem set_pin_type`) the instance's box is still the old direction's until
it is measured again (`xschem update_all_sym_bboxes`, a reload). At the stock size too. Not
cured; row F3 measures the box again before it reads it.

### F2 low, older, beside the item: a chord the rc file binds on the sheet alone is taken over a graph too

`handle_key_press()` asks where the pointer is only for a chord that has a row for a graph.
Measured for this item's two chords before they had their two `graph` lines (row K8 red: the
pins were sized with the pointer over a graph); cured for these two. The rc file's text-size
chords (Ctrl with plus or minus) are rows of the same kind: read, not measured, not touched.

### F3 no fault: two traps met while the suite was written

`xschem save` on a sheet that does not read as modified writes nothing, and a variable trace
on `XSCHEM_LIBRARY_PATH` fires only for the bare name. Each cost a red row once; both are in
the lessons of the join section.

## Join

Whole: the item, the repair pass and the last pass.

**Every function and proc changed or added, by full name.**

- `src/xschem.h`: the macro `ROTATION_PS`; the flag bit `PIN_SCALED`; the three figures
  `PIN_SCALE_MIN` (0.5 since the repair pass), `PIN_SCALE_MAX`, `PIN_SCALE_STEP`; in the struct
  `xInstance` the eight fields `wx1 wy1 wx2 wy2` and `wxx1 wyy1 wxx2 wyy2` after `yy2`; the
  declarations of `inst_pin_scale()` and `inst_wire_box()`.
- `src/draw.c`: added `inst_pin_scale()`; changed `draw_symbol()`, `draw_temp_symbol_parts()`,
  `inst_text_bbox()`.
- `src/select.c`: added `symbol_bbox_at()` (static: the former body of `symbol_bbox()` with
  the factor as an argument, without the two lines that pull and sync the annotation caches)
  and `inst_wire_box()`; changed `symbol_bbox()` (it keeps those two lines as its prologue,
  measures, and writes the eight stock doubles at every call).
- `src/move.c`: changed `get_pin_escape_normal()`, `fluid_seg_crosses_body()`,
  `fluid_perp_extent()`, `fluid_reroute_around_obstacles()`,
  `fluid_offset_foreign_pin_landing()`: in each only the reading of an instance's box.
- `src/check.c`: changed `break_wires_at_pins()`.
- `src/actions.c`: added `new_pin_takes_sheet_size()` (static); changed `set_inst_flags()`,
  `place_symbol()`.
- `src/scheduler.c`: added `pin_scale_write()` (static) and the branch `pins_size` of
  `xschem_cmds_p()`; changed the branch `set_pin_type` of `xschem_cmds_s()`.
- `src/callback.c`: two rows of `action_registry[]` (`edit.pins_bigger`, `edit.pins_smaller`).
- `src/svgdraw.c`: changed `svg_draw_symbol()`. `src/psprint.c`: changed `ps_draw_symbol()`.
- `src/xschem.tcl`: changed `schpin::edit_form`.
- `src/make_sym.awk` and `src/make_sym_lcc.awk`: changed `rest_of_props()` in each.
- No function: four lines and a comment in `src/cadence_style_rc`; the entry `pins-size-keys`
  in `src/startup_quiz_bank.tcl`; one row in `doc/new_tcl_commands.md`; §1.5 in
  `doc/claude/WIRING.md`; one line in each list of `tests/run_regression.tcl`; the suite
  `tests/headless/test_pins_size_keys_2284.tcl`; the issue file; this receipt.

**Where each meets another item.**

- `src/xschem.h`, `xInstance`: the eight fields stand right after `double xx1, yy1, xx2, yy2;`.
  An item that adds fields there merges as lines. Instances are copied as whole structs, so a
  copy carries the fields. They are NOT born zeroed: the array is zeroed when it is made
  (`my_calloc`, `src/xinit.c`); grown, its new slots hold what the allocator gave
  (`check_inst_storage()`, `src/store.c`: the zeroing stands under `ZERO_REALLOC`, which no
  file of `src/` defines); a slot used again, after another sheet or a deleted instance, holds
  what its last occupant left; the loader and `place_symbol()` fill an instance field by
  field. The eight fields are right from the instance's first measurement on:
  `symbol_bbox()` writes them at every call, for every instance (the last pass, rows M7 to
  M10). A place that would build an instance field by field must call `symbol_bbox()` on it,
  as every such place does for `x1..y2`.
- `src/move.c`, `src/check.c`: an item that adds a reading of `inst[].x1..y2` or `xx1..yy2`
  to a pass must take `inst_wire_box()` instead, or a sized pin's drawn size steers its
  wires. `/usr/bin/grep -nE 'inst\[[^]]*\]\.(xx|x|yy|y)[12]\b' src/move.c src/check.c` prints
  after this change only the calls of `symbol_bbox()` (which write the box) and the lines of
  `sel_entry_fp()` and `fluid_case_begin()`. An item that changes one of the five functions
  of `src/move.c` meets a one-line change at the place where the box is read.
- `src/select.c`: an item that changes the body of `symbol_bbox()` finds it in
  `symbol_bbox_at()`; the lines are the same but for `ps` and `stock`, and but for the two
  lines `annot_show_pull_cache();` and `if(xctx->annot_show & ANNOT_SHOW_NOPARAM)
  annot_overlay_sync();`, which stand in `symbol_bbox()` itself, before the measuring: row
  A56 of `test_annot_declutter_1244` (a case of the display arm) reads `src/select.c` for
  them within 20 lines after `void symbol_bbox(`, and rows A55 and A56 count each once in
  the file's code lines. An item that adds lines at the head of `symbol_bbox()` keeps the two
  within that reach.
- `src/make_sym.awk`, `src/make_sym_lcc.awk`: seven lines at the head of `rest_of_props()`,
  after the closing brace is cut off. The LCC file has CRLF line ends: an editor or a script
  that writes it with LF ends makes the whole file a diff.
- `src/scheduler.c`, the branch `set_pin_type`: one call of `symbol_bbox()` after
  `xschem replace_symbol`, inside the loop over the pins.
- `tests/run_regression.tcl`: the line `"headless/test_pins_size_keys_2284" \` stands before
  `"headless/test_no_untitled_litter"]` in BOTH lists; a merged copy must show it twice
  (`/usr/bin/grep -c '"headless/test_pins_size_keys_2284"' tests/run_regression.tcl` → 2) and
  `test_no_untitled_litter` last in both.
- `src/startup_quiz_bank.tcl`: the entry `pins-size-keys` stands after `hover-outline-on-pin`,
  topic `{Labels and pins}`; the topic's cap is 6 and it holds 5 with it: one more tip of
  another item in that topic still fits, two do not.
- `src/callback.c`: the two rows stand after the row `edit.text_shrink` of
  `action_registry[]`. An item that adds rows there merges as lines; an item that changes
  `handle_key_press()` does not meet this one.
- `src/cadence_style_rc`: the block (a comment and four lines) stands after the keypad line
  of `edit.text_shrink`. Any other item that binds key 65362 or 65364 with `ctrl`, on the
  sheet or over a graph, meets this one: the later line wins.
- `src/scheduler.c`: the branch stands between `pinlist` and `place_symbol`; `pin_scale_write()`
  above the comment of issue 2228. `src/xschem.h`: the flag `PIN_SCALED` is 262144, the next
  bit after `SPECTRE_IGNORE`; an item that takes the same bit for another flag must move one.
- `src/draw.c`, `src/select.c`, `src/svgdraw.c`, `src/psprint.c`: every `ROTATION(rot, flip,
  0.0, 0.0, …)` of the six functions named at the top became `ROTATION_PS(ps, rot, flip, …)`.
  An item that adds a shape to one of them must use the macro too, or its shape will not grow
  with the pin: `/usr/bin/grep -n 'ROTATION(rot, flip, 0.0, 0.0' src/draw.c src/select.c
  src/svgdraw.c src/psprint.c` prints after this change only the two lines of the block that
  is commented out in `draw_temp_symbol_parts()` (the repair pass put the one the item had
  rewritten there back, so the item no longer touches that comment).
- `doc/new_tcl_commands.md`: the heading of section F carries a count; two items that each add
  a row there must add up.
- `doc/claude/TEST_LESSONS.md` was not touched (a file every item of the batch would append
  to at the same place). Four lessons of this item for it, at the join: (1) a row that
  compares an instance's box before and after a change of zoom measures the boxes again
  first (`xschem update_all_sym_bboxes`): a text's box is measured at the zoom of the moment,
  and a load measures before it zooms; (2) a suite that sets the library path writes the
  bare name `XSCHEM_LIBRARY_PATH` at global level: the trace does not fire for
  `::XSCHEM_LIBRARY_PATH`; (3) `xschem save` on a sheet that does not read as modified
  writes nothing; (4) a chord the binding table has on the sheet alone is taken with the
  pointer over a graph too: a row about a new chord presses it over a graph.

## Housekeeping

- Times by `date`: started 01:49:06 MST; the receipt closed at 03:19:12 MST. The guard
  (`ok_to_run.sh`) waited three times, 60 s each (the load): 180 s in all.
- Every build, suite and xschem start of mine was behind the guard, niced, one at a time,
  with `TMPDIR=/home/analog/t14/n3`, on a private Xvfb or without a display; no `kill`, no
  sub-agent, no commit, no stash, no whole regression. Real keys were sent on the private
  Xvfb only. A few one-line `tclsh` reads of a file's text (does it parse, the lists'
  checker) ran beside a suite of mine.
- Autosave files (`*~.sch`, `*~.sym`, outside `tests/headless/.scratch`): `/home/analog/g14n3`
  0 at the start and 0 at the end; `/home/analog/g14wb` 0 at the end, its `git
  status` empty.
- `/tmp/Xschem.log*`: the newest was written at `13 00:41:44` before my first start and is
  the same at the end (my runs' logs went under my temp folder). `/tmp/xschem_emergencysave_*`:
  none made since my start; none touched.
- My temp folder `/home/analog/t14/n3`: empty at the end (it held the logs of the xschem of my rehearsal runs, `Xschem.log` to `Xschem.log.5`, removed by name; the runs' own folders there went with their runs).
- The rehearsal's scratch workarea in my folder (`reh/home/n3look`, 18 MB) was removed at
  the end; my folder holds 6 MB of probes, logs and pictures. `df -h /mnt/c` read 117 G free.
- No sheet of the tree was saved: the suite works on copies in its scratch folder, the
  probes on copies in my folder or in memory (`git status` below shows no sheet, and the
  count of autosave files is the measure of the in-memory ones).
- Files changed (`git status --short` in `/home/analog/g14n3`): `M doc/new_tcl_commands.md`,
  `M src/actions.c`, `M src/cadence_style_rc`, `M src/callback.c`, `M src/draw.c`,
  `M src/psprint.c`, `M src/scheduler.c`, `M src/select.c`, `M src/startup_quiz_bank.tcl`,
  `M src/svgdraw.c`, `M src/xschem.h`, `M src/xschem.tcl`, `M tests/run_regression.tcl`,
  `?? doc/claude/issues/2284-ctrl-up-and-ctrl-down-make-every-pin-of-the-sheet-bigger-or-smaller.md`,
  `?? doc/claude/left_1915_batch/receipts/R14-N3-fix.md`,
  `?? tests/headless/test_pins_size_keys_2284.tcl`.

## What the driver must decide

1. **The look card is in my folder**, `/home/analog/gbs15/R14/N3/N3_look.md`, not in
   `/home/analog/gbs15/R14/cards/`: my rule of where I may write names my copy, my folder and
   my temp folder only. Copy it there. The look debt and the rule debt are not in the ledger
   either (it lies in `~/.claude`): `owed.sh add look` for the card, `owed.sh add rule 2284`
   for the six questions.
2. **The six questions that are the user's** (above; the issue file's "Open"): the blocks
   below, labels, a field in `Edit Pin`, rows in `src/actions.csv`, the chords in the stock
   settings, the pointer over a graph.
3. **`doc/claude/issues/NUMBERING.md`** does not name 2284 (the brief: not mine to edit).
4. **F1 and F2**, both older and beside the item: the stale box after a pin's direction
   change (not cured), and the rc file's chords bound on the sheet alone being taken over a
   graph (cured for this item's two; read, not measured, for the text-size chords). An issue
   each, or not.
5. **`test_home_isolation` row H2b was red once** on the session-log arm at 02:42 (the
   fixture display's window manager had no pid yet when the row read it; `uptime` had read a
   load of 16.5 three minutes before); the same arm was green at 02:56, the two other arms
   green every time ("What ran"). No line of this change is near it.

## The repair pass

Builder of the repair pass, 13 December 2026, 04:16:45 to 05:12:36 (the last line written) (clock times from `date`).
The rulings: `/home/analog/gbs15/R14/rulings14_N3.md`, R1 to R7. Copy `/home/analog/g14n3`
(nothing committed), the build of before the item `/home/analog/g14wb` (read only), my folder
`/home/analog/gbs15/R14/N3p1` (probes, `logs/`, `reh/`, `work/`). **The code as I found it**
is kept in `N3p1/found/`: the binary of 02:22 with its own Tcl and awk files (`found/src/`),
the item's diff (`found/item_as_found.diff`), the suite, the issue file, this receipt and the
look card as they were. Every "red on the code as found" below is the suite of now run with
`XSCHEM=/home/analog/gbs15/R14/N3p1/found/src/xschem`.

**The binary `src/xschem` is of my last change**: built once, serial, behind the guard, ended
04:25:30, rc 0, the same five warnings as before (`actions.c`, `util.c`, three in `token.c`);
no C file or header was changed after it (the binary is of 04:25:30, the newest C file or header of `src/` of 04:24:00, `src/draw.c`). What changed after the build is Tcl,
awk, the suite and papers.

### What is built: what each ruling became

- **R1 (the wiring reads a sized pin's stock body): built.** `symbol_bbox()` (`src/select.c`)
  measures a sized pin twice in the one call (its body is now the static `symbol_bbox_at()`):
  the drawn boxes as before, and the boxes of the stock size, kept beside them in the instance
  (`wx1..wy2` with texts, `wxx1..wyy2` without; `src/xschem.h`). One helper,
  `inst_wire_box(i, notext, ...)` (`src/select.c`), answers the stock boxes for a sized pin and
  the drawn fields, the same doubles as before, for every other instance. Six readers take it
  (list below). In `src/move.c` nothing else changed: `git diff --stat` counts 17 lines, in five
  functions, each the reading of the box. `doc/claude/WIRING.md` has the paragraph (§1.5).
- **R2 (the smallest size is 0.5): built.** `PIN_SCALE_MIN` is 0.5 (`src/xschem.h`); the keys
  stop at 0.513158 (7 presses down from the stock size), the 8th says
  `Pin size: the pins are at 0.513158 times the stock size and 0.5 is the smallest; nothing changed`;
  a typed factor below 0.5 is refused with
  `Pin size: a factor from 0.5 to 8 is taken (1 is the stock size); nothing changed`; a value
  typed by hand below it is drawn at the stock size, and the form `Edit Pin` shows no `Size:`
  line for it (`schpin::edit_form`). The issue file, the command's help comment, the row of
  `doc/new_tcl_commands.md`, the rows and the look card follow. The tip (`pins-size-keys`)
  names no bound: not changed. The Limits line is in the issue file.
- **R3 (Make Symbol leaves the size out): built**, in `rest_of_props()` of `src/make_sym.awk`
  and of `src/make_sym_lcc.awk` (the LCC twin has the same function and the same fault: a
  choice, card 3).
- **R4 (the stale box after a direction change): built**, one call: the `set_pin_type` branch
  of `xschem_cmds_s()` (`src/scheduler.c`) measures the pin's box after the symbol was
  replaced. The form `Edit Pin` goes through that command. Rows at the stock size and at 2.
- **R5 (asked of the attribute, not of the word): built.** `new_pin_takes_sheet_size()`
  (`src/actions.c`) asks `get_tok_value()` for the attribute. `set_inst_flags()` keeps the word
  as a first filter only (the bit says "may carry it"); every reader of the size
  (`inst_pin_scale()`, `inst_wire_box()`, `pin_scale_write()`, the branch `pins_size`) reads
  the attribute.
- **R6 (the card, the six sentences, the rows): built.** The look card's step 10 says to click
  the letters of a pin's name (card 7) and its step 7 has the new sentence. The six sentences:
  (1) and (2) corrected in place above in this receipt ("Proof that the netlist ...", the
  first list); (3) and (4) in the issue file ("What follows the drawn size", "What does not
  follow it: the wires", the Limits on a value typed by hand and on `0x2`); (5) the commented
  line of `draw_temp_symbol_parts()` reads `ROTATION` again, so the item's diff no longer
  touches that comment; (6) the help comment of `pins_size` and the row of
  `doc/new_tcl_commands.md` say how a typed factor is written. Rows for what the second reader
  named: the moves (M1 to M6), a real click with a button press (C1), the file Make Symbol
  writes (Y1 to Y3).
- **R7 (the other chords bound on the sheet alone, over a graph): measured, no line added.**
  Real keys, the pointer over a graph, then over the sheet (`r7_keys.tcl`):
  in a copy of the user's settings started as the user types it at 1366x768
  (`reh/logs/r7_user.txt`) and in the stock settings (`logs/r7_stock.txt`).

  | chord | the table's line (`src/cadence_style_rc`) | user's settings, over a graph | stock settings, over a graph |
  |---|---|---|---|
  | Ctrl+5 | `edit.toggle_case` | acts on the sheet (`hello` became `HELLO`) | selects layer 5, as over the sheet; the graph unchanged |
  | Ctrl+G | `view.toggle_draw_grid` | acts on the sheet (grid 1 to 0) | the graph unchanged, the same as over the sheet |
  | Alt+Up | `view.snap_double` | acts on the sheet (snap 10 to 20) | pans the sheet, as over the sheet; the graph unchanged |
  | Alt+Down | `view.snap_half` | acts on the sheet (snap 10 to 5) | pans the sheet, as over the sheet; the graph unchanged |
  | Ctrl+Shift+Plus (main row) | `edit.text_grow` | acts on the sheet (text 0.4 to 0.45) | the graph unchanged, the same as over the sheet |
  | Ctrl+keypad Plus | `edit.text_grow` | acts on the sheet (0.4 to 0.45) | the graph unchanged, the same as over the sheet |
  | Ctrl+Minus (main row) | `edit.text_shrink` | acts on the sheet (0.4 to 0.35) | the graph unchanged, the same as over the sheet |
  | Ctrl+keypad Minus | `edit.text_shrink` | acts on the sheet (0.4 to 0.35) | the graph unchanged, the same as over the sheet |
  | control: Ctrl+Up, Ctrl+Down | `edit.pins_bigger`, `edit.pins_smaller` and the two `graph` lines | the graph's (its x range changed, no pin written); over the sheet the pins are sized | the graph's (its x range changed); over the sheet it pans |

  Each of the eight acts on the sheet with the pointer over a graph, and in the stock settings
  the graph has a use of its own for none of them: all eight are left as they are, by the
  ruling. The issue file's Limits say so.

### The readers of an instance's box in the wiring code (R1)

Changed to `inst_wire_box()`:

| function | file | what it decides with the box |
|---|---|---|
| `get_pin_escape_normal()` | `src/move.c` | which way a wire leaves a pin (where the pin lies in its instance's box, with texts) |
| `fluid_seg_crosses_body()` | `src/move.c` | whether a wire's piece runs through an instance's body (both boxes, by its `notext` argument) |
| `fluid_perp_extent()` | `src/move.c` | how far a body reaches across a wire's direction |
| `fluid_reroute_around_obstacles()` | `src/move.c` | the box of the obstacle a wire is led round |
| `fluid_offset_foreign_pin_landing()` | `src/move.c` | the box of the device a wire's landing is kept clear of |
| `break_wires_at_pins()` | `src/check.c` | which piece of a wire lies under a selected instance's body (Tools > `Remove wires running through selected inst. pins`) |

Read and left on the drawn box, each with its reason: `fluid_case_begin()` and
`fluid_case_box()` (`src/move.c`: the record of a captured case and its replay; a replay
measures the pin anew, card 4); `sel_entry_fp()` (`src/move.c`: the selection's drawn
footprint); `hash_inst()` and `hash_object()` (the spatial index of instances: what lies in
which bucket, not where a wire may go; the netlister connects by the pin hash);
`find_closest_element()`, `pins_in_pick_radius()`, `select_inside()`, `inst_touched_by_rect()`
(click, hover, rectangle: the drawn box by the ruling); `calc_drawing_bbox()` (Zoom full);
`get_annot_overlay()`, the highlight and drawing functions; `warning_overlapped_symbols()`
(two symbols drawn one on the other); `hier_psprint()` (it puts the saved boxes back after a
print, gap 3). `fluid_inst_body_box()` reads the symbol's own box, not the instance's.

### The rows, and how each was seen red

Suite `tests/headless/test_pins_size_keys_2284.tcl`. Red on the code as found
(`logs/suite_found_ng.out`, `logs/suite_found_gui.out`), green on the repaired build
(`logs/fam/*_test_pins_size_keys_2284.out`).

| row | what it asks | on the code as found | now |
|---|---|---|---|
| A11 (changed) | the keys stop at 0.513158 and say the sentence with 0.5 | `0.263331 ... 0.25 is the smallest` | `0.513158 ... 0.5 is the smallest` |
| A12b | 7 presses down from the stock size are taken, the 8th refused, 7 up end at the stock size | `{7 0.263331 ... {0.513158 0.513158 0.513158}}` | `{7 0.513158 ... {{} {} {}}}` |
| A13b | 0.4999, 0.3, 0.25 typed: refused with the sentence, nothing changed | `{{0.4999 0.3 0.25} 0}` (taken) | three times the sentence, `1` |
| A14 (changed) | the bounds themselves, 8 and 0.5, are taken | green (0.5 lay within 0.25 to 8) | green |
| A19b | `pin_scale=0.3` typed by hand: the stock box; a press counts it as the stock size | `{0 0.466507 ...}` | `{1 0.909091 ...}` |
| P6 | on a sheet at 2 a pin named `my_pin_scale`, one with `note=pin_scale_off` and the pin placed after them take the size | none of the three got it | each ends in ` pin_scale=2` |
| P7 | ... and each is drawn at 2 | `{0 0 0}` | `{1 1 1}` |
| P8 | back at the stock size the two keep their own text whole | green | green |
| M1, M3 | the second reader's two moves at the stock size: the wires named | green (the stock size was never wrong) | green |
| M2 | the move to (-60,-10) at 0.5 and at 7.4: the stock wires | `{1 {0.5 0.5 0.5} 0 ...}` (other wires at 7.4) | `{1 ... 1 ...}` |
| M4 | the move to (50,90) at 0.5 and at 7.4: the stock wires | `{1 0}` | `{1 1}` |
| M5 | forty moves from one seed, three pins, four wired devices | five moves differ at 7.4: `2:R2,90,-150 9:R1,210,190 24:C1,-60,80 38:R2,0,-210 40:C1,-180,-110` | none differs |
| M6 | `xschem break_wires 1` on a wire through a selected pin: the same cut at 0.5 and 7.4 | red on the display arm only (`... 1 0`); green without a display | green on every arm |
| Y1 | `make_symbol` of a sheet saved at 7.4: no size in the symbol, the bytes of the stock symbol | `{3 3 3 0}` | `{3 3 0 1}` |
| Y2 | the same for `make_symbol_lcc` | `{1 3 0}` | `{1 0 1}` |
| Y3 | the attribute first, in the middle, on a line of its own; a pin named `my_pin_scale` keeps its name | `{0 0 1 3}` | `{1 1 1 0}` |
| D1 | `xschem set_pin_type out p1` at the stock size and at 2: the box is at once that of a fresh measurement | `{1 opin {} 0 0 0 0} {1 opin 2 0 0 0 0}` | `... 1 1 1 1` twice |
| D2 | undo: an input pin again with its box | green | green |
| C1 (display) | a real click (button press) at nine tenths of the arrow at the smallest size the keys reach takes the pin; at half the arrow nothing | `{0.263331 {{} {}}}` | `{0.513158 {{{p1}} {}}}` |
| F3 (changed, display) | the form's direction change: the box is read with no second measuring | `... 2.5 0 ...` (stale box) | `... 2.5 1 ...` |
| F6 (display) | by hand 0.3 and 0.25: no `Size:` line, stock size; 0.5: the line; `0x2`: drawn at 2, no line | `{0.3 times the stock size} 0.375`, `{0.25 times ...} 0.3125` | `{} 1.25` twice |

On the code as found the changed sentence also reddens A13 and H3 (they hold the sentence of
the bounds), and A12, A17, A18 follow A11's state (the keys went on below 0.5).

**With no pin sized every wire is laid as before** (`p1_moves.tcl`, `cmp_moves.tcl`,
`logs/mv_*`): the second reader's six moves of R1 and my forty moves, 46 in all, at the stock
size: the wires have one and the same md5 (`f28bc68a3cef`) on Before's build, on the code as
found and on the repaired build, without a display and with one. At 7.4 the code as found
laid other wires in 7 of the 46 (the five of M5 and the reader's two); the repaired build in
none; at 0.5 neither.

**A wider check, the pins themselves moved too** (`p2_moves.tcl`, `logs/mv2_*`, 05:12): 84
moves from another seed (7741) on the same sheet, the three pins and the four devices in turn,
each at the stock size and at 0.5, 2 and 7.4, the wires and every instance's place compared.
The repaired build: none differs at any size, without a display and with one. The code as
found (with a display): 1 differs at 2 and 11 at 7.4. The stock results have one md5
(`00468b189e37`) on Before's build, on the code as found and on the repaired build.

### What ran

Every start behind the guard (`ok_to_run.sh`), niced, one at a time, with
`TMPDIR=/home/analog/t14/n3p1`, on no display or on a private one. The guard held no start
back that I saw (each run began within seconds of its line). One runner, `N3p1/fam.sh`, 04:48:54 to 05:03:43; its
verdict lines are `logs/fam_item.txt`, `logs/fam_nogui.txt`, `logs/fam_gui.txt`, each run's
output `logs/fam/<arm>_<suite>.out`.

- **The item's suite**, after its last change: without a display `ALL PASS (96 checks)`; on
  the display arm `ALL PASS (122 checks)`; on the session-log arm (`--logdir`)
  `ALL PASS (126 checks)`. **As the regression starts a headless case** (from `tests/`, no
  display, `--nogui --pipe -q --script headless/test_pins_size_keys_2284.tcl`, through
  `gated_xschem.sh`): rc 0, the whole line `OVERALL: ok (96 checks)`, then
  `RESULT: ALL PASS (96 checks)`; nothing new in `tests/` after it.
  Run once more on the three arms and in the regression's form at 05:11, after a line of the
  suite's header comment was added: the same four verdicts (`logs/final_item.txt`).
- **The families**: every suite of `tests/headless/` whose name holds `fluid`, `wire`,
  `move`, `drag`, `stretch` or `connect`: 69 suites (`N3p1/fam_list.txt`), each on both arms.
  - Without a display: 32 PASS, 35 self-skipped (they need a display), 2 with no result
    (`test_wire_complete_with_selection`, `test_wire_stub_bindings`: "exit 0, binary never
    reported"); **the same two give the same no result with Before's build**
    (`logs/chk_before_ng_*.out`). Neither is in `tests/run_regression.tcl`.
  - On the display arm: 67 PASS, 1 self-skipped (`test_placement_wire_gate`: it needs
    `--nogui`), 1 FAIL: `test_rotate_stretch_short_0104`, one row of 76,
    `rot180-ip (-30,70): no NEW dangling endpoints (... post=... {-120 -50})`. **The same row
    is red with Before's build and with the code as found**, with the same line
    (`logs/chk_before_gui_*`, `chk_found_gui_*`, `chk_new_gui_*`): older, not of the item or
    the pass. The suite is not in `tests/run_regression.tcl`.
- **The fences**, on both arms: `test_startup_quiz` (736 checks without a display, 821 with),
  `test_issue_stamp` (102), `test_home_isolation` (123), `test_no_untitled_litter` (28, 29),
  `test_registered_banner_1626` (10), and the suites that read what the pass changed:
  `test_make_symbol_view`, `test_pin_type_edit`, `test_pin_marker_1724`,
  `test_typeless_symbol_1603`, `test_toggle_case`, `test_keybind_snap_grid`,
  `test_snap_bindkeys` (self-skipped without a display), `test_make_symbol_dialog`: all PASS
  but `test_make_symbol_dialog` on the display arm, `TIMEOUT (after 200s)`; **with Before's
  build it times out the same way** (`logs/chk_before_gui_test_make_symbol_dialog.out`;
  without a display it passes; it is not in `tests/run_regression.tcl`).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (05:04).
  `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14n3`: `dcases: 504 entries,
  last=headless/test_no_untitled_litter, dups=0`, `quiz: complete=1 questions=539 dups=`,
  `stray entries outside the lists: 0`. `info complete` of the quiz bank and of the suite: 1.
- **Netlists** (`nl.tcl`, `logs/nl_new.txt`): scratch copies of ten sheets with pins (nand2,
  cmos_inv, flop, dlatch, sr_flop, xnor, bus_keeper, pump, TwoStageAmp, mos_power_ampli), the
  SPICE netlist whole and flat at 0.5, 1.331 and 7.4 against the stock size: 60 netlists, 60
  byte for byte the stock one.
- **Pictures** (`pics.tcl`, `pics/before`, `pics/new`): six sheets with no pin sized
  (mos_power_ampli, cmos_example, poweramp, test_bus_tap, LCC_instances, greycnt), each as a
  PNG export at two zooms and as the window's own pixels at both, with Before's build and
  with the repaired one: 24 files, 24 the same bytes (`cmp`).
- **The moves** against Before: above ("With no pin sized every wire is laid as before").
- **The look card**, typed as written at 1366x768 in a copy of the user's settings
  (`reh/run.sh`, `look_card.tcl`, `reh/logs/card768.txt`, 04:47): every step as the card
  says; step 7 took nine presses and refused the tenth with the new sentence, the status line
  in the screen; step 10's click on the letters `VBG` took the pin `VBG` and `q` gave the form
  with `Size:` `2 times the stock size`; step 12's box `Ask Save`, `No`; no autosave file in
  the tree or in the scratch workarea after it.
- **Not run:** the whole regression; the suites outside the list above.

### The choices of this pass (cards)

1. **The stock boxes are kept in the instance.** Asked: for a sized pin the wiring reads the
   stock-size box through one helper. Built: `symbol_bbox()` measures both in the one call
   and keeps eight doubles more in `xInstance`; the helper only reads. Other: measure the
   stock box inside the helper at every call (no field, but a text measurement inside the
   fluid passes' loops, and at the zoom of that moment and not of the drawn box's
   measurement). Undo: drop the fields and the second call in `symbol_bbox()`, let
   `inst_wire_box()` call `symbol_bbox_at()`.
2. **`break_wires_at_pins()` is one of the readers.** Asked: every place of the wiring code
   that reads an instance's box to decide where a wire may go. Built: the tool cuts by the
   stock body. Other: leave it on the drawn body and keep the item's Limits line. Undo: the
   three reads back to `xx1..yy2`.
3. **The LCC twin too.** Asked: Make Symbol leaves the size out. Built: `rest_of_props()` of
   `src/make_sym.awk` and of `src/make_sym_lcc.awk` (the same function, the same fault; the
   file keeps its CRLF line ends). Other: the first only. Undo: the seven lines of the second.
4. **A captured fluid case keeps the drawn box.** Asked (R1): every place of the wiring code
   that reads an instance's box takes the stock one for a sized pin. `fluid_case_begin()`
   records `inst[].x1..y2` and `fluid_case_box()` writes them at a replay. Built: not touched
   (the record is a report's, not a pass; R1 names what the wiring reads). Other: record the
   wiring's box. Undo: no line was built; the other option is lines in those two functions
   (`src/move.c`). Gap 2; ruled L3 of the last pass (left, with the Limits line).
5. **The attribute is taken out of the pin's text before the other edits of
   `rest_of_props()`, with the blank before it.** Asked (R3): Make Symbol leaves the size out.
   Built: the seven lines stand at the head of the function, so that what is left is byte for
   byte the stock pin's text. Other: after the other edits (left a blank at the end in the LCC
   twin: tried, red). Undo: the seven lines of each awk file (those of card 3).
6. **R4 in the command's branch, not in `replace_symbol`.** The box is measured where the
   direction is changed. Other: inside the symbol replacement for every caller (wider: every
   replacement of any symbol would measure). Undo: one line.
7. **The card's step 10 names `VBG`.** Asked: click the letters of the pin's name. Built: the
   output pin `VBG`, which stands alone; at twice the size the five input pins lie over one
   another and a click on the letters `VCC` took `EN_N` in the rehearsal's survey. Other:
   `EN_N` as before (its own letters took it in the survey). Undo: the name in step 10 of
   `/home/analog/gbs15/R14/N3/N3_look.md`.
8. **Row C1, a real click.** Asked (R6): a row for what the second reader named, a real click
   with a button press. No ruling changes the click. Built: the group C of the suite (a
   display); the row holds the reason of R2 (at the smallest size the keys reach, the arrow's
   outer part takes a click). Other: no row, the click left to the look card's step 10.
   Undo: the group C.
9. **F3 lost its second measuring.** Asked (R4): the box of a pin whose direction is changed
   is measured at once. Built: row F3 (the form `Edit Pin`, the direction changed, OK) reads
   the box with no measuring of the suite's own before it, so that the form's own road is the
   row of R4 on the display arm. Other: keep the measuring in F3 and leave R4 to the rows D
   (the command) alone. Undo: the `rebox` line back.
10. **A value typed by hand below 0.5 counts as the stock size for a press.** Asked (R2): the
    smallest size is 0.5. Built: `inst_pin_scale()` answers 1 for such a value, as it did for
    one beyond 8. Row A19b. Other: read it as 0.5 (the pin drawn at the smallest size). Undo:
    the test against `PIN_SCALE_MIN` in `inst_pin_scale()` (`src/draw.c`).

Not changed, though read for it: the two chords with a command armed and nothing in hand
(taken, as ruled); the six open decisions; `src/cadence_style_rc` (no line of this pass);
`src/startup_quiz_bank.tcl`; `tests/run_regression.tcl`; `doc/claude/TEST_LESSONS.md`.
Nothing was changed that no ruling asks for but cards 2, 3 and 8 and the comment of the flag
`PIN_SCALED` (`src/xschem.h`), which now says what the bit means.

### Gaps I know of (of the pass; the item's own stand above)

1. **The whole regression was not run** (the rules: the driver's). What ran is under "What
   ran"; a suite outside the families and the fences that reads a pin's box, the symbol a
   sheet makes or the bounds was not looked for beyond the list there.
2. **A captured fluid case** records a sized pin's drawn box (card 4); not measured.
3. **`hier_psprint()`** puts the drawn boxes back after a print, not the stock ones of a sized
   pin, which keep the print's measurement of their texts until the sheet is measured again
   (read, not measured; the bodies without texts do not depend on the zoom).
4. **For a sized pin every read of `inst_wire_box()` reads the attribute again** (a token
   search in the pin's text); an instance without the flag costs one bit test. Not timed on a
   sheet with many sized pins under a drag.
5. **The look card was typed again at 1366x768 only**, not at 1920x1080; the letters `VBG`
   were clicked at their middle as the rehearsal computes it, not by eye. The picture
   `reh/shots/card768_s10.png` was looked at: the form `Edit Pin`, `p2 — opin`, `VBG`, `output`,
   `Size:` `2 times the stock size`, `OK` `Apply` `Cancel`; the form came up over the pin
   itself. `card768_s10a.png`: the letters `VBG` stand alone, right of the five input pins
   whose names lie over one another.
6. **R7's stock column says "the graph unchanged"** from the graph's own attributes
   (`x1 x2 y1 y2` and the rest of its text); a use of the graph that changes none of them
   (a cursor, a selection in the graph) would not show there. Read in `waves_callback()`: its
   keys are letters and the four arrows, none of the eight chords.
7. **Row M6 is red on the code as found only with a display** (measured; why the no-display
   arm cuts alike at 7.4 there was not looked into).
8. `xInstance` grew by eight doubles for every instance (card 1): not measured on a large
   sheet's memory.

### Findings of the pass

Numbered after the second reader's eight (F1 to F8 of `/home/analog/gbs15/driver/verify14_N3.md`),
so that no number here meets one of the reader's or of the rulings.

#### F9 low, older, beside the item: eight chords of the Cadence-style settings act on the sheet with the pointer over a graph
The table under R7. In the stock settings the graph has no use of its own for any of them, so
by the ruling they are left. A user who has text selected on the sheet and presses Ctrl+Minus
with the pointer over a graph changes that text's size.

#### F10 low, made by this pass: a captured fluid case records a sized pin's drawn box
Card 4, gap 2. The wiring of the capture read the stock box; the record says the drawn one.

#### F11 low, a trap met: `event generate ... -keysym plus -state 4` is not Ctrl+Plus
Tk sends the key of `=` with Control and no Shift; in the stock settings that opened a form
that waited, and the probe stood until its timeout (400 s, once, `logs/r7_stock.out` of the
first run was overwritten by the second). The chord a user presses is Control+Shift (state 5)
on the main row, or the keypad key. A lesson for `doc/claude/TEST_LESSONS.md` at the join.

#### F12 no fault: the item's suite prints a blank line after `RESULT:` in the regression's form
`logs/fam/regform.out` ends `OVERALL: ok (96 checks)`, `RESULT: ALL PASS (96 checks)`, then an
empty line (the process's own end); the whole-line banner is there.

#### F13 low, older, not of the item: two suites of the fluid family leave an autosave file in the tree
`test_fluid_sibling_pin_backbone_short_0098` (`tests/headless/fixture_0098_pre~.sch`) and
`test_fluid_rotate_body_route_0130`
(`xschem_libs_newsym/SANDBOX/test_hier_descend_etc/schematic/test_hier_descend_etc~.sch`), each
on the display arm, with Before's build too ("Housekeeping of the pass"). Both files are
ignored by git; neither suite is in `tests/run_regression.tcl`. The sibling
`test_fluid_rotate_second_drag_0132` switches the autosave off for this reason (its header
names issue 1919).

#### F14 low, older, not of the item: two suites outside the regression are not green on the display arm
`test_rotate_stretch_short_0104`: one row red (`rot180-ip (-30,70): no NEW dangling
endpoints`), the same line with Before's build, with the code as found and with the repaired
build. `test_make_symbol_dialog`: `TIMEOUT (after 200s)` on the display arm with Before's
build and with the repaired one; green without a display.

### What the driver must decide (of the pass)

1. **F10 low**: whether a captured fluid case should record the box the wiring read (the stock
   one of a sized pin) or the drawn one as now.
2. **Card 1**: eight doubles more in every `xInstance`, against measuring the stock box at
   every read.
3. **Card 3**: the LCC twin was cured with Make Symbol; say if it should not have been.
4. **The look card** changed at steps 7 and 10 and was typed again at 1366x768; the look debt
   and the rule debt are still not in the ledger (as the item's point 1 says).
5. **`doc/claude/TEST_LESSONS.md`**: one more lesson at the join (F11), with the item's four.
6. **F9 low**: left by the ruling; an issue for the eight older chords, or not.
7. **Three autosave files are left** (a removal of mine was refused by the harness's safety
   check): the two of F13 in the copy and `/home/analog/gbs15/R14/N3p1/work/r7~.sch`. Remove
   them before the copy is joined or measured for litter.
8. **F13 and F14 low, older**: an issue each, or not.

### Housekeeping of the pass

- Starts: one build; the suites and probes named above; three starts in the user's form in a
  throwaway HOME (`reh/home_*`, copies of `/home/analog/gbs15/R9/C/reh/home0`). No start on
  the user's screen, no bare `./src/xschem`, no `kill`, no sub-agent, no commit, no stash, no
  whole regression. `~/.xschem` was not written.
- **One probe stood until its own timeout** (400 s, 04:37 to 04:44, F11): nothing else of
  mine ran beside it.
- `/tmp/Xschem.log*`: the newest before my first start and after my last is `/tmp/Xschem.log`
  of 13 December 00:41:44: none written by my starts (the user's form writes its log into my
  temp folder).
- `/tmp/xschem_emergencysave_*`: 19589 folders before my first start (names in
  `logs/emerg_before.txt`), 19684 at the end: 95 more
  (names in `logs/emerg_mine.txt`). Other sessions of the machine write there too, so the
  list is an upper bound of what my starts left. None was removed.
- **Autosave files: 0 at the start, 2 in the copy at the end, and 1 in my folder; a removal
  was refused and they are left.** `tests/headless/fixture_0098_pre~.sch` is written by
  `test_fluid_sibling_pin_backbone_short_0098` and
  `xschem_libs_newsym/SANDBOX/test_hier_descend_etc/schematic/test_hier_descend_etc~.sch` by
  `test_fluid_rotate_body_route_0130`, each on the display arm (the files' times are the
  suites' ends, 04:55:41 and 04:55:38); **with Before's build each suite writes its file
  anew** (05:08:14, 05:08:13): the two suites' own habit (both ignored by git, neither suite
  in `tests/run_regression.tcl`). `/home/analog/gbs15/R14/N3p1/work/r7~.sch` is of my key
  probe in the stock settings. My one `rm -f` of the three, by their full paths, was refused
  by a built-in safety check of the harness (05:08); I did not go round it. The driver or
  the user removes the three.
- My temp folder `/home/analog/t14/n3p1`: empty at the end. I removed, by their full
  paths, what my starts had left there: the three session logs of the starts in the user's
  form (`Xschem.log`, `Xschem.log.1`, `Xschem.log.2`) and the folder `xvfb-run.P80TO1` with
  its `Xauthority`, left by the probe that ended at its timeout. That removal was a separate
  command from the refused one and was not refused. No Xvfb and no xschem of mine is alive
  (`ps`, 05:09).
- Left in my folder: `reh/home_card768` and `reh/home_r7_user` (the throwaway HOMEs of the
  two last starts in the user's form, each with its scratch workarea `n3look`), `found/`,
  `pics/`, `nl/`, `logs/`.
- `git status --short` in the copy at the end: the item's 16 lines and
  `M doc/claude/WIRING.md`, `M src/check.c`, `M src/make_sym.awk`, `M src/make_sym_lcc.awk`,
  `M src/move.c` (21 lines; the three untracked are the issue file, this receipt, the suite).

## The last pass

Builder of the last small pass, 13 December 2026, 05:57:02 to 06:36 (the last line written;
clock times from `date`).
The rulings: `/home/analog/gbs15/R14/rulings14_N3c.md`, L1 to L6, on the closing reader's
report `/home/analog/gbs15/driver/verify14_N3c.md`. Copy `/home/analog/g14n3` (nothing
committed), the build of before the item `/home/analog/g14wb` (read only), my folder
`/home/analog/gbs15/R14/N3l1` (the reader's probes copied byte for byte, `run.sh`,
`suites.sh`, `chain1.sh`, `rest.sh`, `logs/`). **The code as I found it** is the build the
repair pass left (`src/xschem` of 04:25:30): the four new rows were run on it once, before
any line of C was changed.

**The binary `src/xschem` is of my one change of C**: built once, serial, behind the guard,
ended 06:03:31, rc 0 (`logs/make1.out`), the same five warnings as before (`actions.c`,
`util.c`, three in `token.c`), none in `select.c`; every object was compiled anew because the
comment of the eight fields in `src/xschem.h` changed.

### What is built: what each ruling became

- **L2 (the sync pair in `symbol_bbox()`'s own prologue): built.** `annot_show_pull_cache();`
  and `if(xctx->annot_show & ANNOT_SHOW_NOPARAM) annot_overlay_sync();` are the first two
  statements of `symbol_bbox()` (`src/select.c`), the same two lines as before the item, before
  the size is read and before the measuring; `symbol_bbox_at()` calls neither, so they run
  once a call for a sized pin too. `test_annot_declutter_1244` on the display arm:
  `ALL PASS (134 checks)`, the count of Before, with no change to that suite
  (`logs/suite_test_annot_declutter_1244_gui.out`).
- **L1 (the wiring's box is written at every measurement): built.** `symbol_bbox()` writes the
  eight doubles `wx1..wy2`, `wxx1..wyy2` at every call, for every instance: a pin that has a
  size is measured a second time at 1, as the repair pass built it; any other instance gets
  the two boxes the call has just measured (the box with the texts as the call answers it,
  the box without them from `xx1..yy2`). `inst_wire_box()` is as it was: no row showed that it
  must change. The comment of the fields (`src/xschem.h`), `doc/claude/WIRING.md` §1.5 and
  the issue file ("How it is built") say so. Rows M7 to M10.
- **L3 (the kept box with texts through a print or a replayed case): nothing built.** The
  issue file's Limits: the line of the hierarchical print says what the closing reader
  measured (2 to 5 units between the load and three zooms, the figure measured far out
  beside it, a sized pin only, the body without texts not at all, no wire shown to change); the line of the recorded fluid case says that the replay's stock body without
  texts is the one the drag read and that the box with texts is the replay's own measurement.
- **L4 (the papers): built.** The item's card 3 and the two sentences of "What is built" say
  0.5; the keys' reach was measured again by rows A9, A12b and A14 on this pass's build (21
  presses up to 7.40025, 7 down to 0.513158, 8 and 0.5 taken), not copied. The repair pass's
  cards 4, 5, 7, 8, 9 and 10 have what was asked, what was built, the other option and the
  undo (cards 1, 2, 3 and 6 had them). The issue file has a Limits line for L1's road ("A size
  given with no measurement").
- **L5: nothing built**, no issue file. **L6:** the three autosave files were not removed,
  moved or added to by a command of mine (see "Housekeeping of the last pass" for what the
  suites of the families did to the two in the copy).

`git diff` of this pass against the code as found, C: `src/select.c` (the two lines moved from
`symbol_bbox_at()` to `symbol_bbox()`; `ps` assigned after them; the `else` arm that writes
the eight doubles for an instance with no size; two comments) and `src/xschem.h` (the comment
of the eight fields). No other C file, no Tcl of `src/`, no awk.

### The rows, and how each was seen red

Red: the suite of now on the code as found, without a display, 06:02:07, before the change of
C (`logs/suite_found_2284_ng.out`: `4 FAILED (96 passed)`, the four below and no other).

| row | what it reads | on the code as found | on this pass's build |
|---|---|---|---|
| M7 | sheet Y (an input pin turned by 90 degrees, no size) loaded after sheet X (a pin sized 2 in the same slot, not turned); `xschem setprop -fast instance p9 pin_scale 2`; the box the wiring reads, by the reader's instrument (`xschem break_wires 1` on a wire through the pin) | `{W- -N 2 W- -N}`: after `-fast` the box of sheet X's pin (the reader's A3) | `{W- -N 2 -N -N}` |
| M8 | the same pin as the last of 1201 instances, a slot no sheet filled before, then `setprop -fast` | `{1201 p9 -N 2 --}`: a box nothing wrote (the reader's A0) | `{1201 p9 -N 2 -N}` |
| M9 | sheet Z (a label turned by 90 degrees whose text holds `pin_scale=2`) loaded after sheet X; `xschem replace_symbol p9 devices/ipin.sym fast`; then a measurement | `{devices/lab_pin.sym -- devices/ipin.sym W- -N}`: sheet X's box (the reader's `q15_fast2.tcl`) | `{devices/lab_pin.sym -- devices/ipin.sym -- -N}`: the label's own last measured box, then the pin's |
| M10 | the reader's 70 gestures in a row on five pins and five wired devices, the wires read after each: the pins at the stock size, given 2 by `xschem pins_size 2`, given 2 by `xschem setprop -fast` | `{70 ... 0 68 1}`: 68 of 70 steps differ after `-fast` (the reader's part B) | `{70 ... 0 0 1}`: no step differs either way; 56 of the 70 steps changed the wires |
| A56 of `test_annot_declutter_1244` (not a new row, not changed) | `src/select.c`: the pair within 20 lines after `void symbol_bbox(`, each once | `{0 0 1 1}` (the closing reader's `N3v/c1/logs/suite_test_annot_declutter_1244_gui.out`) | `{1 1 1 1}`, the suite `ALL PASS (134 checks)` |

The rows stand in a proc of the suite (`mfast_rows`, group `Mfast`), so that no variable of
theirs meets a later row. No row waits or reads a clock.

### The choices of the last pass (cards)

Each: what was asked / what is built / the other option / how to undo.

1. **For an instance with no size, the kept box with texts is the one the call answers.**
   Asked (L1): for an instance with no size the eight doubles are "the drawn boxes
   themselves". Built: `wx1..wy2` take the box this call of `symbol_bbox()` measured (what it
   hands back through its four pointers), `wxx1..wyy2` take `xx1..yy2`. Other: copy the
   instance's fields `x1..y2`. The two are the same doubles wherever the caller passes the
   instance's own fields, and all 26 calls of `symbol_bbox()` in `src/*.c` do (counted by a
   script over the sources, 06:08). Undo: the first line of the `else` arm.
2. **The pair stands before the size is read.** Asked (L2): the pair in `symbol_bbox()`
   itself, before the two measurements. Built: the two lines are the function's first
   statements, as they were before the item; `ps = inst_pin_scale(i)` follows them. Other:
   after the size is read (the item's first line kept as a declaration with its value).
   Undo: one line moved.
3. **Row M8 takes a slot beyond every earlier sheet of the suite.** Asked (L1): the reader's
   A0, a pin given its size by `-fast` with no sized pin ever in the process. In the suite
   the process has had sized pins long before, so the row makes the pin the last of 1201
   instances, a slot no earlier sheet of the suite filled (the row reads the count, 1201; the
   largest sheet the suite loads before it is the amplifier's of the group N, 117 instances by
   `/usr/bin/grep -c '^C {'`). Built: that row; the reader's own A0, in a process of its own, is the
   probe `q6_fast.tcl` under "What ran". Other: a second suite, started fresh, for the one
   row. Undo: the row and its sheet of 1200 resistors.
4. **Row M9 expects the label's own box.** Asked (L1): the label made a pin by
   `replace_symbol ... fast` on a sheet loaded after another, and "the last measured stock
   box". Built: the row expects `--` (a label has no body about its point: the box of its last
   measurement, which is also what the code before the repair pass answered there, the
   reader's `logs/q15_fast2_partfound.a.gui.txt`), then `-N` after a measurement. Other: have
   `replace_symbol ... fast` measure (then `-N` at once): against what `fast` means there
   (card 6 of the repair pass left `replace_symbol` itself without a measurement too). Undo:
   none built.
5. **Before's build is started from inside my copy.** Asked: the 70 gestures and the
   netlists against Before. Built: `run.sh b` starts my copy's `gated_xschem.sh` with
   `XSCHEM=/home/analog/g14wb/src/xschem`, so that nothing is started or written inside
   `/home/analog/g14wb`. Other: start it from inside that tree, as the reader did. Undo: one
   line of `run.sh`.
6. **The look card was not edited.** Asked: corrected only where a sentence changed. Built:
   no sentence of `/home/analog/gbs15/R14/N3/N3_look.md` names the `-fast` road, the print, a
   replayed case or the old bound (it names 0.513158 and 0.5 already): nothing changed, the
   file was not written. Other: none.
7. **The two suites of the families that write an autosave file were run with the rest.**
   Asked: the wiring fences the repair pass ran, and: the three autosave files are left, not
   removed, moved or added. Built: the list as the repair pass ran it; what those two suites
   did to the two files of the copy is under "Housekeeping of the last pass". Other: leave
   the two suites out of the display arm.

### Findings of the last pass

Numbered after the repair pass's F9 to F14, so that no number here meets one of this receipt.

#### F15 low, a sentence of the closing reader's report that the code does not bear out: a grown instance array is not zeroed
`check_inst_storage()` (`src/store.c`) grows the array with `my_realloc()`; the `memset` of
the new slots stands under `#ifdef ZERO_REALLOC`, and no file of `src/` defines it (only the
flags of the new slots are cleared). So before L1 a pin in a slot of a grown array, given its
size by `-fast`, was read with what the allocator left there (row M8's red: `--`). After L1
nothing reads the eight doubles before `symbol_bbox()` wrote them. The Join says it as the
code has it. Nothing to build.

#### F16 low, of this pass's reach: an instance with no size keeps, in the eight doubles, the box of its LAST call of `symbol_bbox()`
Where a walk measures and then puts the drawn boxes back (`hier_psprint()`, L3), the eight
doubles of every instance now hold the walk's measurement, not only a sized pin's. Nothing
reads them for an instance with no size; they would be read if that instance were given a
size by `-fast` before its next measurement: the Limits line of the print and the one of the
`-fast` road together. Not measured (no walk was driven).

### The suites found by the grep, and their verdicts

`/usr/bin/grep -l symbol_bbox tests/headless/*.tcl` names nine suites
(`N3l1/grep_symbol_bbox.txt`). A second grep, of `tests/` for the lines that were moved and
the names this pass touched (`annot_show_pull_cache`, `annot_overlay_sync`,
`ANNOT_SHOW_NOPARAM`, `inst_wire_box`, `symbol_bbox_at`, `wxx1`, `inst_pin_scale`), adds one,
`test_op_param_store_1245`. Each one that is in `tests/run_regression.tcl` was run on the arm
it is registered on, on this pass's build, each `1/1 runs passed`, no `skip:` line:

| suite | registered in | without a display | on the display arm |
|---|---|---|---|
| `test_add_wire_label` | both lists | `ALL PASS (234 checks)` | `ALL PASS (223 checks)` |
| `test_annot_declutter_1244` | the display list | not registered there | `ALL PASS (134 checks)` |
| `test_hier_pdf_links_1333` | the headless list | `ALL PASS (89 checks)` | not registered there |
| `test_op_annot` | both lists | `ALL PASS (486 checks)` | `ALL PASS (493 checks)` |
| `test_perform_action_move_instance` | neither | not run | not run |
| `test_pins_size_keys_2284` | both lists | `ALL PASS (100 checks)` | `ALL PASS (126 checks)` |
| `test_rdw_keys_1245` | the display list | not registered there | `ALL PASS (107 checks)` |
| `test_selection_look_pixels` | the display list | not registered there | `ALL PASS (201 checks)` |
| `test_selflog_grep_guard` | the headless list | `ALL PASS (392 checks)` | not registered there |
| `test_op_param_store_1245` (the second grep) | both lists | `ALL PASS (165 checks)` | `ALL PASS (165 checks)` |

The verdict lines: `N3l1/logs/chain1.out`, `N3l1/logs/rest.out`; each run's output
`N3l1/logs/suite_<suite>_<ng|gui>.out`.

### What ran (the last pass)

Every start behind the guard (`ok_to_run.sh`), niced (`nice -n 15 ionice -c 3`), one at a
time, with `TMPDIR=/home/analog/t14/n3l1`, on no display or on a private Xvfb, each under a
`timeout`. Runners: `N3l1/chain1.sh`, `N3l1/rest.sh`, `N3l1/rest2.sh`; verdict lines
`N3l1/logs/chain1.out`, `logs/rest.out`, `logs/rest2.out`; each run's output
`logs/suite_<label>.out`, each probe's `logs/<probe>.<a|b>.gui.txt`. The guard held
8 starts back, 1020 s in all (`logs/waits.log`: six of 60 s, one of 240 s, one of 420 s).

- **The item's suite** on this pass's build: without a display `ALL PASS (100 checks)`; on the
  display arm `ALL PASS (126 checks)`; on the session-log arm (`--logdir`)
  `ALL PASS (130 checks)`: four more than the repair pass on each arm, M7 to M10. **As the
  regression starts a headless case** (from `tests/`, no display, `--nogui --pipe -q --script
  headless/test_pins_size_keys_2284.tcl`, through `gated_xschem.sh`): rc 0, the whole line
  `OVERALL: ok (100 checks)`, then `RESULT: ALL PASS (100 checks)` (`logs/regform.out`).
- **`test_annot_declutter_1244` on the display arm:** `ALL PASS (134 checks)`.
- **The suites the greps name:** the table above; all green.
- **The closing reader's probes**, copied byte for byte, on this pass's build, on a private
  display:
  - `q6_fast.tcl` (the second run, `logs/q6_fast_part2.a.gui.txt`): A0 `-N` (the code as
    found: `--`), A3 `-N` (found: `W-`), A4 and A5 `-N`; part B: md5 of the stock run
    `80cd243400cd`; the five pins given 2 by `xschem pins_size 2`: 0 of 70 steps differ; given
    2 by `xschem setprop -fast`: 0 of 70 (found: 68). **In my first run of it** part B loaded
    a sheet that was not there yet (my chain ran it before `q1_seq.tcl` had written
    `work/q1.sch`), so it compared three runs on an empty sheet (`0 steps differ`, md5
    `bdd8cc4b86c2`): that part B is not counted; its part A answers as the second run's.
  - `q15_fast2.tcl`: sheet Z after `xschem replace_symbol p9 devices/ipin.sym fast`: `--`
    (found: `W-`), after a measurement `-N`; sheet Y after `xschem setprop instance p9
    pin_scale 2 fast` (the trailing word, which measures): `-N`.
  - `q1_seq.tcl`, the 70 gestures: on this pass's build the stock run's md5 is
    `80cd243400cd`, 56 of the 70 steps changed the wires, and at 0.5, at 2 and at 7.4 no
    step's wires and no step's places differ from the stock run; on Before's build
    (`logs/q1_seq.b.gui.txt`) the stock run's md5 is `80cd243400cd`: one md5.
  - `q9_nl.tcl`: the SPICE netlist of six sheets, whole and flat, with every pin at 0.5 and at
    7.4 against the stock size: 24 netlists, 24 the stock one's bytes; the 12 stock netlists
    of this pass's build against those of Before's build (`nl/a`, `nl/b`, `cmp`): 12 the same
    bytes (a netlist was read: `nl/a/Q1_h_1.spice` holds the transistor's devices).
- **The fences**, each without a display and on the display arm: `test_startup_quiz`
  (736 checks, 821), `test_issue_stamp` (102, 102), `test_no_untitled_litter` (28, 29),
  `test_home_isolation` (123, 123), `test_registered_banner_1626` (10, 10): all
  `ALL PASS`, `1/1 runs passed`.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (06:10,
  `logs/issue_stamp.out`). `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14n3`:
  `terminators: 2 (want 2)`, `hcases: 524 entries, last=headless/test_no_untitled_litter,
  dups=0`, `dcases: 504 entries, last=headless/test_no_untitled_litter, dups=0`,
  `quiz: complete=1 questions=539 dups=`, `stray entries outside the lists: 0`.
  `info complete` of the suite: 1.
- **The wiring families** (the repair pass's list of 69 suites, `N3l1/fam_list.txt`):
  each on the display arm and without a display, on this pass's build. The figures of both
  arms are those of the repair pass's run.
  - On the display arm (`logs/rest.out`, 06:20 to 06:32): 67 PASS, 1 self-skipped
    (`test_placement_wire_gate`: it needs `--nogui`; it is in the headless list and green
    there, 189 checks), 1 FAIL: `test_rotate_stretch_short_0104`, one row of 76,
    `rot180-ip (-30,70): no NEW dangling endpoints (... post=... {-120 -50})`, the same line
    as with Before's build in the repair pass's log
    (`N3p1/logs/chk_before_gui_test_rotate_stretch_short_0104.out`): older, not of the item
    or of a pass. The suite is not in `tests/run_regression.tcl`.
  - Without a display (`logs/rest2.out`, 06:32 to 06:34; my queue ran this arm after the
    display arm): 32 PASS, 35 self-skipped (they need a display), 2 with no result
    (`test_wire_complete_with_selection`, `test_wire_stub_bindings`: "exit 0 — binary never
    reported"), the two that gave the same no result with Before's build in the repair
    pass. Neither is in `tests/run_regression.tcl`.
- **Not run:** the whole regression; the 24 pictures of the repair pass (no line of the
  drawing code was changed by this pass); the look card was not typed again (no sentence of
  it changed and no line of what it shows was changed).

### Gaps I know of (of the last pass)

1. **The whole regression was not run** (the rules: the driver's). The fences and
   the families ran whole ("What ran (the last pass)").
2. **F16 was not measured**: no hierarchical print or `xschem list_hierarchy` was driven, and
   none followed by a `-fast` size and a move.
3. **Row M8 rests on the order of the suite's own sheets**: its red on the code as found is
   the red of a slot nothing filled; a larger sheet loaded before it by a later change of the
   suite would make it a second M7 (green with L1 all the same).
4. **A pin made from a label by `replace_symbol ... fast` has the label's box for the wiring
   until its next measurement** (row M9, the Limits line): no body about its point, so a
   wire through it is not cut by `break_wires` there until then. By the ruling.
5. **The pictures and the look card were not run again** ("What ran").
6. The repair pass's gaps 4 to 8 stand as they were; its gaps 2 and 3 were ruled by L3
   (left, with the two Limits lines).

### What the driver must decide (of the last pass)

1. **F15 low**: nothing to build; the Join's sentence about a grown array is the code's, not
   the closing reader's.
2. **F16 low**: left under L3's Limits line and L1's, or the eight doubles kept and put back
   where the drawn boxes are (`hier_psprint()`), which L3 ruled out for a sized pin already.
3. **Card 1 of this pass**: the kept box with texts of an instance with no size is the call's
   answer; the same doubles as the instance's fields for all 26 callers of today.
4. **Card 7 of this pass**: the two suites of the families that write an autosave file ran
   on the display arm and wrote their two files anew, as they do with every build (the same
   names and sizes; none added, none removed: "Housekeeping of the last pass"). Say if the
   two suites should have been left out.
5. **`doc/claude/TEST_LESSONS.md`** at the join: nothing new of this pass that the file's
   rules do not say (a probe that loads a sheet another probe writes ran on an empty sheet
   and said `0 steps differ`: point 99 of `COMMON.md`).

### Housekeeping of the last pass

- Starts: one build; 163 suite runs through `run_suites.sh` (1 on the code as found, 4 of
  `chain1.sh`, 10 of the greps' suites, 10 of the fences, 69 and 69 of the families); 8 starts
  through `gated_xschem.sh` (seven probes, one in the regression's form);
  `tclsh tests/headless/issue_stamp.tcl` once, behind the guard and niced, beside the queue;
  `check_lists.tcl` twice, a text check of under a second, not behind the guard. No start on
  the user's screen, no bare `./src/xschem`, no `kill`, no sub-agent, no commit, stash, reset
  or checkout, no whole regression. `~/.xschem` was not written. Nothing of mine was refused.
- Nothing stood until a timeout. No Xvfb and no xschem of mine is alive (`ps`, 06:34); both
  queues wrote their last line (`REST END 06:32:04`, `REST2 END 06:34:11`).
- `/tmp/Xschem.log*`: the newest before and after is `/tmp/Xschem.log` of 13 December
  00:41:44: none written by my starts.
- `/tmp/xschem_emergencysave_*`: 19694 folders at 06:09 (the closing reader's count at its
  end), 19699 at 06:34: 5 more, of 06:21:43 to 06:21:44 (three) and of 06:32:13 (two), while
  my queue ran the families on the display arm and then without a display. Other sessions
  write there too; none was removed.
- **Autosave files: 2 in the copy at the start and 2 at the end, the same two names;
  `/home/analog/gbs15/R14/N3p1/work/r7~.sch` untouched (04:45:09); none in my folder.** The
  two in the copy were written anew by the two suites that write them at every run
  (`test_fluid_sibling_pin_backbone_short_0098`: `tests/headless/fixture_0098_pre~.sch`,
  06:30:47, 795 bytes as before; `test_fluid_rotate_body_route_0130`:
  `xschem_libs_newsym/SANDBOX/test_hier_descend_etc/schematic/test_hier_descend_etc~.sch`,
  06:30:44, 891 bytes as before). No command of mine removed, moved or added one.
- Written inside the tree by my runs, beside what I edited: those two files again, and one
  file of an ignored folder, `tests/headless/results/test_statusmsg_hold_0248.log` (a suite
  writes it as it runs). `git status --short`: 21 lines at my start and at my end;
  `git status --short tests`: the same two lines.
- My temp folder `/home/analog/t14/n3l1`: empty at the end (the launchers removed their own
  throwaway HOMEs and Xvfb folders; I removed nothing by hand).
- `N3l1/suites.sh` was changed three times while the queue ran, each time by a new file
  moved into its place: to run one queued probe between two suites (`once.sh`: the second run
  of `q6_fast.tcl`), to run the families' display arm before the arm without a display
  (`rest2.sh` ran the latter), and to end the queue at my time limit by a file `STOP` with no
  kill (never used: the queue ended by itself).
- Left in my folder (1.2 MB): the probes and their sheets (`work/`, `nsheets/`), `nl/`,
  `logs/`, the scripts, `grep_symbol_bbox.txt`, `fam_list.txt`, and `last_pass.diff`: this
  pass against the driver's snapshot `/home/analog/gbs15/R14/snap_N32`, six files
  (`src/select.c`, `src/xschem.h`, the suite, the issue file, `doc/claude/WIRING.md`, this
  receipt).
