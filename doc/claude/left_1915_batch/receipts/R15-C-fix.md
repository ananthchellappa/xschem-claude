# R15-C: a pin answers no further than one grid step (ten units) from itself (issue 2305)

Item C of the fourth batch of the twelfth round (first half). Builder's receipt; nothing is
committed. Base: `ee873322f` (the copy's head and the `tree=` of the new stamp; an ancestor of
`fluid-editing` in the user's tree, checked read only). Copy: `/home/analog/g15c`; the code
before, built, read only: `/home/analog/g15base`. Probes, logs: `/home/analog/gbs15/R15/C/`.
The card `look-a-pin-answers-far-from-itself-on-a-small-device` (D426): the user answered OK on
the page's card on 14 December 2026; its `Chosen` is the small way built here. The choices the
card does not spell out are in "Cards" below and open for the user.

**Procs and functions changed or added (full names):**

- changed: `pins_in_pick_radius()` (`src/findnet.c`): ONE statement,
  `t = MINOR(t, MAJOR(tclgetcadsnap(), PIN_REACH_MAX));` (first built as
  `if(t > PIN_REACH_MAX) t = PIN_REACH_MAX;`: see "Repair pass" at the end, which is the rule
  as it stands and wins over every sentence above it that says "ten units" alone), after the
  screen's distance is worked out, and `#define PIN_REACH_MAX 10.0` on the line above the
  function; the comment above the function gained one paragraph.
- no other C function and no Tcl proc changed. `find_closest_pin()`, `find_pins_at()`,
  `hover_press_pin()`, `draw_hover()`, `handle_button_press()`, `deselect_mode_click()`,
  `net_name_at()` and the `pin_at` arm of `xschem()` are read, not changed: they ask the one
  function. `src/callback.c` was not opened for writing.
- comment only: two lines of the comment above `ase::ui::sod_terminal_at` (`src/ase_window.tcl`);
  the proc's body is untouched (see "Join").
- added: the quiz question `pin-reach-one-grid-step` (`src/startup_quiz_bank.tcl`), topic
  `Pin selection` (a new topic, this one question in it).
- new suite: `tests/headless/test_pin_reach_one_grid_step_2305.tcl`, registered in `hcases` and
  `dcases` before `test_no_untitled_litter` (`check_lists.tcl`: 572 and 559 entries, no entry
  twice, the bank complete).
- turned, because they pinned the rule the card replaces: `tests/headless/test_pin_at_1724.tcl`
  and `tests/headless/test_ase_terminal_pick_1724.tcl` (see "Two older suites turned").
- papers: `doc/claude/issues/2305-a-pin-answers-no-further-than-one-grid-step-from-itself.md`
  (new), `doc/claude/specs/pin_selection.md` (one clause in 4.1, one bullet in 4.2).

## What is built

### The card's "Today", measured first

On the code before, in the user's form (`./sky130A/run.sh
sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch` with a copy of the user's
settings in a throwaway HOME; the binary of `/home/analog/g15base` started in my copy's
workarea; a 1920x1080 screen, canvas 1307x972, `tk scaling` 1.388; the user's settings have the
crosshair and pin selection on): the card is right. `logs/ub1920.txt`, `logs/ub1920b.txt`:

| zoom (units a pixel) | places of 441 over `x5` that take a pin, before | after | the middle of `x5`, before | after |
|---|---|---|---|---|
| 1.82 (the start leaves it) | 211 | 35 | pin `GP` (outline and click) | the device |
| 1.52 (one step in) | 158 | 32 | the device | the device |
| 1.27 (two steps in) | 100 | 35 | the device | the device |
| 2.19 (one step out) | 276 | 35 | pin `GP` | the device |

`x6`: 203, 166, 98, 272 before; 37, 32, 37, 34 after. After: `logs/ua1920.txt`. The maps of
the 441 places are in that file (lines `U1 map`): before, the pins' zones cover the device's
body; after, each pin's zone is the pin's snap point and its four neighbours.

A screen of 1366x768 (the second reader's run; my own `logs/ua1366.txt` was NOT a second
measurement: the throwaway HOME's `geometry` file handed the 1920x1080 window's size on, so
the canvas was 1307x972 and the zoom the same 1.81). With the geometry file left out of the
HOME the 1366x768 start gives a canvas of 1110x645 at 2.15 units a pixel (the screen's
distance 35.8 units); walked there on both builds, every snap point over the devices of the
bandgap sheet (`/home/analog/gbs15/R15/Cv/logs/bgng_a1366.txt`, `bgng_b1366.txt`): a pin is
taken at 571 of 7093 places where 3018 took one; outline and click differ at 9 places where
3 did (the wire corners of issue 2330); the drags over six devices begin a move, a rectangle
or a wire 879, 161 and 101 times where 608, 140 and 393 did.

Properties > `Edit` after a click on the middle of `x5`, opened once before and once after (the
entry invoked, the window read, then left by its own button): before, the window `.pinpropview`
titled `Pin properties (read-only)` (378x141+191+738, the keyboard on its `Close`); after, the
window `.dialog` titled `Edit Properties` (539x681+900+374 on 1920x1080; 539x681+623+62 on
1366x768, its foot at line 743 of 768), left by `Cancel`, `x5` still selected.

One key further on, in the user's form: after the click on the middle of `x5` the Delete key:
before, 101 devices stay (a pin was selected); after, `x5` is deleted (100) and `u` puts it
back (101). The session's own log (`logs/session_ua1920.log`): `xschem select_at 1380 -530
-pick 30.36741507`, `xschem delete`, `xschem undo`; before (`logs/session_ub1920b.log`):
`xschem select pin 28 2`, `xschem delete`, `xschem undo`.

### The cure

`pins_in_pick_radius()` works out the screen's distance in sheet units (12 pixels times the
zoom times the display's scaling) and now takes the smaller of that and ten units (since
the repair pass: of that and one snap step of the sheet, a step counting as ten units at
least). The pin's
own square still answers (`point_in_inst_pin_rect()`, issue 1724, untouched). The cheap reject
by the instance's box uses the same smaller distance; a place inside a pin's square is inside
the instance's box, so nothing is lost there (row `C2305-R3`).

### Every door that asks the one function (found by a grep of its two entries)

| door | function | row |
|---|---|---|
| the dashed hover outline | `draw_hover()` -> `hover_press_pin()` | `C2305-W1` to `W9`, `X1` to `X3`, `B1` to `B4` (display) |
| a plain press: click selects the pin, drag begins a wire | `handle_button_press()` | `C2305-B1` to `B5`, `W1` to `W9`, `X1` to `X3` |
| Shift and a click adds a pin | `handle_button_press()` | `C2305-D1` |
| the deselect mode's click on a selected pin | `deselect_mode_click()` | `C2305-D2` |
| `xschem select_same_net <x> <y>` | `net_name_at()` (`src/select.c`) | `C2305-D3` |
| a press in a read-only window (the pin is selected at the press) | `handle_button_press()` | `C2305-D6` |
| `xschem pin_at <x> <y> [-all]` | the `pin_at` arm | `C2305-R1` to `R6`; `PA2f`, `PA4f` of `test_pin_at_1724` |
| the ASE-L pick `Select On Design` | `ase::ui::sod_terminal_at` (asks `pin_at -all`, has had its own bound of ten units since issue 1724) | unchanged by arithmetic; `test_ase_terminal_pick_1724` 272 checks on three arms |

A device turned a quarter and flipped: row `C2305-D7` (ten units along the lead and across it
answer, twelve along and the middle do not).

### Rows, and how each was seen red

The suite: `tests/headless/test_pin_reach_one_grid_step_2305.tcl`. Its fixture is in memory:
the tree's resistor (two pins 30 units from its middle), a pass-gate shape (four pins at 40 and
30), a block of 160 by 120 with eight pins, and a symbol whose one pin is drawn 24 units wide.
Three views, SET by the suite as the screen's distance in sheet units so that both arms run the
same rows: NEAR 6, MID 18, FAR 30.3 (on the display arm, scaling 1.388: 0.36, 1.08 and 1.82
units a pixel; with no display, scaling 1: 0.5, 1.5, 2.525). The window's size is taken first
(`wm geometry . {}`) and no place is worked out from the window.

Seen red (point 122): the suite was run on my copy's binary BEFORE `make` on the three arms
(`logs/old_nogui.rows`, `old_display.rows`, `old_logdir.rows`), and the last form of the suite
again on the binary of `/home/analog/g15base` (`XSCHEM=`; `logs/on7_nogui.rows`,
`on7_display.rows`): 12 rows green and 25 red with no display, 12 green and 26 red on the
display; with the session log (first form of the suite, before `make`) `L1` and `L2` red too.

| rows | what they hold | on the code before |
|---|---|---|
| `C2305-R1`, `R2`, `R4`, `R6` | `xschem pin_at`: ten units answers, 10.01 does not; the middle of a device answers no pin; outside a wide pin's square and past ten units nothing | RED |
| `C2305-B1`, `B2`, `B4` | a click on the middle of the resistor and of the pass-gate shape (FAR), on a lead 16 units from a pin (MID): the device, a drag moves it, the outline on the device | RED (a pin, a wire begun) |
| `C2305-W1` to `W6` | the walk, 276 + 285 + 320 places over the three devices in FAR and MID: no pin from further than ten units, every place nearer takes a pin, click = `pin_at`, outline = click at every place | RED (places that took a pin on the display, FAR then MID: 254, 235, 117, 130, 107, 58; after: 36, 39, 18, 34, 33, 16) |
| `C2305-X1`, `X2` | the crosshair standing for the pointer: the pin's snap point and its four neighbours | RED (nine snap points in MID, more in FAR) |
| `C2305-N1`, `N2` | the click on the middle, then Delete, `u`, the redo, `u`: what is selected and which devices stand after each, and FAR ends as NEAR | RED (Delete deleted nothing, `u` took a fixture step back) |
| `C2305-N3` (display) | the key `q` after that click asks for the device's form | RED (`pin_property_viewer` for `R1 M`) |
| `C2305-D1` to `D8` | Shift and a click, the deselect mode, `select_same_net`, a net label's text 20 units from its tip, a pin off a snap of 20, a read-only window, a resistor turned a quarter and flipped, a wire on a pin of the pass-gate shape (finding F1: the far view takes the WIRE 20 units from the pin, a stated limit) | RED (`D8`: the pin) |
| `C2305-L1`, `L2` (`--logdir`) | the click's line is `xschem select_at ...`, given again here and in a fresh xschem it selects the device | RED (`xschem select pin 0 1`) |
| `C2305-P1`, `P2`, `P9`, `R3`, `R5`, `B3`, `B5`, `W7` to `W9`, `X3`, `S1` | what must NOT change: the fixture; the pin's square; zoomed in (NEAR) the screen's distance is the rule; a click on a pin; a drag from a pin; pin selection off | green on both, by design: each prints the SAME line on the two binaries (compared) |

`C2305-S1` drives `add_wire_from_inst()` (pin selection off, with and without the crosshair,
three views): a press on the pin's own snap point and a drag begins a wire, one snap point down
the lead and on the middle it moves the device. It never asked the reach; it stays.

### Two older suites turned (they pinned the rule the card replaces)

- `tests/headless/test_pin_at_1724.tcl` was red in 11 rows: it set "the radius" to 30.5, 50.5,
  12.3 or "wider than the sheet" to get many pins in range. `pa_radius` now reads the smaller of
  the screen's distance and ten units (`pa_screen` is the old reading). Turned: `PA2b` (wording),
  `PA2c`, `PA2d` (the radius follows the zoom under ten units: from 6 to 9.6 and to 1.5; the
  points lie outside the pin's square), `PA2e` (the exact edge, searched under ten), `PA3`
  fixture, `PA3c` and `PA4a` (the tie inside one instance and "nearest first" are read on a new
  small fixture, one instance with two pins eight units apart), `PA4b` (every unlocked pin,
  asked pin by pin), `PA4c` to `PA4e` (the sweep at 7.5), `PA6b` (one probe point moved),
  `PA7a` (the text row also wants `PIN_REACH_MAX` in the one function and in neither caller),
  `PA8` fixture and `PA8c`, `PA9k` (12.3 -> 9.3). New: `PA2f` (the bound: ten answers, eleven
  does not, with the screen's distance at 40), `PA3d` (the fixture's sheet loads again),
  `PA4f` (the sweep of 7585 places with the screen's distance at 50.5: the pins within ten
  units, edge included). 100 checks on three arms. On the binary before, the turned suite is
  red in `PA2f`, `PA4f`, `PA8c` (`logs/old_pin_at_nogui.out`).
- `tests/headless/test_ase_terminal_pick_1724.tcl` was red in `TPR5` and `TPR6`: each carried
  as a premise "the pin probe lists this pin from 30 (15) units", which the engine no longer
  does; what the click queues is unchanged. The premise is now 0 with its reason in a comment;
  `TPR0`'s words and the helper's comment say "the screen's pick distance". 272 checks on
  three arms.

### The family and the fences on three arms (the last build)

My suite: `--nogui` 37 checks (`skip:` `C2305-N3`: with no display the key `q` asks for no
form; `C2305-L1 L2`: no session log), the display 38 (`skip:` `L1 L2`), `--logdir` 40 (no
`skip:`). Run once as the display lane starts it (through `gated_xschem.sh` with a startup
folder of my own in `PWD` and `--logdir`; the suite as it stood before rows `D4` to `D8`
were added: 35 checks, all green): the startup folder held nothing after it and `git status`
showed only my files.

One at a time through `/home/analog/gbs15/R15/C/fam.sh` (guard, nice, private display, my temp
folder). The whole family was run AGAIN at the end, on the last binary (built 03:58:13) and
the last form of every file of the tree but the issue file's last paragraph, from 05:43 to
05:56 (`logs/final3.summary`); these are that run's verdicts:

- `--nogui`, 38 suites: 32 PASS, 5 self-skipped (display-only: `test_fluid_reversal_0089`,
  `test_fluid_loop_0088`, `test_fluid_reversal_0096`, `test_drag_keeps_selection`,
  `test_select_same_net_by_label`), 1 NORESULT (`test_annot_declutter_1244`, registered in
  `dcases` alone; the same NORESULT on the binary before).
- the display, 44 suites: 43 PASS, 1 self-skipped (`test_placement_wire_gate`: needs `--nogui`).
- `--logdir`, 46 suites: 46 PASS.

The family: `test_hover_pin_release_2223` (13 / 41 / 43), `test_pin_at_1724` (100 / 100 /
100), `test_click_line_pick_distance_2250` (11 / 11 / 22), `test_ase_terminal_pick_1724`
(272 / 272 / 272), `test_pin_marker_1724`, `test_action_pos_2162`, `test_ase_probe_deck_1724`,
and three registered suites the grep below finds that were not in these runs and joined the
family at the repair pass: `test_cmdmode_descend_0201`, `test_netlist_keeps_selection_1923`,
`test_walks_leave_window_1916` (the second reader ran them green; their figures after the
repair are under "Repair pass").
No registered suite has `pin_sel` or `pinsel` in its name; `tests/pin_select.tcl` (24 checks,
no display) and `tests/pin_gestures.tcl` (9 checks, display) are unregistered and were run by
hand, green. The fences, last, with no display: `test_issue_stamp` 102 (run once more after the
issue file's last paragraph), `test_home_isolation` 123, `test_startup_quiz` 794 (879 on the
display and with the session log), `test_ase_saved_results_1705` 85,
`test_registered_banner_1626` 10, `test_ase_simchoice_1395` 31, `test_fluid_capture_1817`,
`test_no_untitled_litter` 30. Found by a grep of `tests/` for `find_closest_pin`, `pin_at`,
`pins_in_pick_radius`, `findnet`, `en_pin_select`, `select_same_net`, `deselect_mode`, and for
the suites that load the Cadence-style settings (they switch pin selection on) and press: the
rest of the 46, all green (names in `logs/fam_*.out`). Not run: `test_wave_markers` (issue
1488), `test_ase_plot_difference_1727`, `test_wave_expr_reattach_1734` (the Waveform Viewer;
no pin of a sheet is pressed there by my reading), and the whole regression (the driver's).

**A red of my own, found by the last runs and repaired:** I had reworded the tip's explanation
after the fences' first run; it was 441 characters, over the bank's budget of 420, and row `A9`
of `test_startup_quiz` was red on two arms (`logs/final.summary`). Cut to 380 characters (the
question is 220 of 240); green on three arms after it.

The `skip:` lines of the family's runs name an arm each (rows that need the session log, read
on `--logdir`; `N2162-D3 D4` needs `--nogui`, read there); none is new.

## What changed that nobody asked for (against the code before)

Each of these a designer can notice, each follows from the one line, each is a confirm card
below:

1. With a crosshair standing for the pointer, in a view wide enough, the diagonal neighbours
   of a pin's snap point (14.1 units) and the points two steps away took the pin; they take
   the object under the crosshair now (rows `X1`, `X2`).
2. Shift and a click, the deselect mode, `xschem select_same_net <x> <y>` and `xschem pin_at`
   reach a pin from ten units at most (rows `D1` to `D3`, `R1`).
3. A click on a net label's text 20 units from its tip took the label's pin in a wide view;
   it takes the label (row `D4`).
4. With a snap of 20, a crosshair and a pin 14.1 units from every snap point, a wide view took
   the pin at four snap points. As first built no click with the crosshair took it; since the
   repair pass one snap step is the bound and those four snap points take it again (row `D5`).
5. The session log's line for a click that used to take a pin is `xschem select_at ...` where
   it was `xschem select pin <i> <j>`. A log written before replays as it did: neither line
   asks the pin's reach (`select pin` goes by number; `select_at` does not look for pins).

6. **Where a wire ends on a pin, some places that took the pin take the wire now** (finding
   F1). In the user's form, 9 of 441 places over `Q2` and 9 over `Q1`: the transistor's bar
   (its origin and the snap points above and below), 20 units from the base pin; over `x5`,
   61 places take a wire where 27 did. The outline there is on the wire, so outline and click
   agree (row `D8`).

Nothing changes zoomed in past the view where the screen's distance is ten units, with pin
selection off, or on a pin's own square.

## Cards

### Decisions that are the user's

None built beyond the card. The card's own open question stays as it was put: **the number**
(ten units; the card named 15 as the other figure). It is one `#define`.

Not built, a new open card (finding F1): **a click on the bar of a transistor takes the wire on
its base.** Asked: nothing (the card is about pins). Today, after this item: where a pin no
longer answers, the pick of an object decides, and a wire answers from as far as the screen's
distance (30 units at the zoom the start leaves), a device by the distance to the nearest edge
of its box; on `Q2` and `Q1` of the bandgap sheet 9 of 441 places take the wire on the base
(before this item they took the base pin; neither took the transistor). Options: leave it (the
outline says what the click takes) | the bound of ten units for a wire too | a device under
the pointer goes before a wire that is not under it. Not mine to choose: it changes what every
click near a wire takes.

### Confirm cards (choices the card does not spell out; one line each)

1. **Fixed ten units, or the sheet's snap step?** Asked: "one grid step of the sheet (10
   units)". First built: the fixed ten units. Replaced at the repair pass by the driver's
   choice (open for the user on the decisions page): the LARGER of ten units and the sheet's
   snap step. Others: the fixed ten units (then a pin off a coarse snap's grid is taken by no
   click with the crosshair on); the `cadsnap` setting's value (then a sheet snapped at 5 has
   a reach of 5).
2. **Is exactly one grid step away inside?** Asked: "never more than one grid step". Chose:
   edge included, as the rule's distance always was, so with a crosshair the pin's four
   neighbour snap points take the pin (measured: rows `X1`, `X2`). Other: strictly nearer, so
   only the pin's own snap point takes it.
3. **Do the other doors follow?** Asked: "the dashed outline and the click stay in step,
   because both ask the one function". Chose: the one line in the one function, so Shift and
   a click, the deselect mode, `xschem select_same_net <x> <y>` and `xschem pin_at` have the
   same reach. Other: a reach of their own for those doors (they could then disagree with the
   outline).
4. **The topic of the tip.** Chose a new topic `Pin selection` with this one question (`Labels
   and pins` holds five of its six). Other: `Labels and pins`.

## What I searched before building (point 76)

`/usr/bin/grep -rln` under `doc/claude/issues` for `pick radius`, `find_closest_pin`,
`pins_in_pick_radius`, `en_pin_select`, `pin selection`: 11 issue files, none with a mark of a
question kept (`THE RULING IS STILL THE USER'S`, `for me`). `tests/headless/owed.sh show` (read
only), filtered for pin, pick, radius, hover, 2223, 1724, 2162: the only entry about pins is
`1244_A5b_pin_names_vanish` (pin NAMES under the declutter), not this. Nothing the user kept
covers how far a pin answers.

## Neighbouring states tried

- pin selection off, with and without the crosshair, three views: unchanged (`S1`).
- the crosshair standing for the pointer (the user's own setting), three views (`X1` to `X3`),
  and the user's form at four zooms on two screen sizes.
- something selected before the gesture: Shift and a click with another device selected
  (`D1`); the deselect mode with a pin selected (`D2`).
- the session log on: the click's line, given again here and in a fresh xschem (`L1`, `L2`).
- no display: every row but the outline and the form (`skip:` lines above).
- a read-only window (`D6`); a device turned a quarter and flipped (`D7`); a wire on the pin
  beside the place clicked (`D8`); a net label (`D4`); a snap coarser than the reach (`D5`).
- Not tried: see "Gaps I know of".

## Join

- No proc or function is shared with another item of this half. `src/findnet.c` is mine alone.
- `tests/run_regression.tcl` and `src/startup_quiz_bank.tcl`: one entry in each list, one
  question; `keepboth.py`, then `check_lists.tcl`.
- `src/ase_window.tcl`: a comment-only hunk above `ase::ui::sod_terminal_at`, CARRIED (the
  driver's ruling on the second reading); since the repair pass it is the whole paragraph
  "IN RANGE" (what the probe's own test is now, and where the proc's own bound of ten units
  decides). Nothing reads it; rows `TPR5b`, `TPR6b` hold the proc's bound itself.
- For the port: the product change is the `#define` and the one statement in
  `pins_in_pick_radius()`; the two older suites must travel with it (they are red without the
  turn: 11 rows and 2 rows).
- **Three older look cards carry a sentence that is no longer true** (point 90; found in
  `/home/analog/opx_spike/rulings_1915/try_cards6.json`, `try_cards7.json`, `try_cards14.json`,
  read only; I changed nothing there). Each still works as typed; the workaround in brackets
  describes the fault this item cures:
  - `look-edit-properties-keeps-its-foot-and-its-buttons-on-the-screen-on-your-own-screen-with-its-task-bar`,
    step 3. Old: "Click the device `x5` near a corner of its box, with the pointer where the
    dashed outline goes round the whole device (nearer its middle a click takes one of its
    pins, and Properties > `Edit` then shows `Pin properties (read-only)`: `Close` it and
    click again); Properties > `Edit` (your key `q`). ..." New: "Click the device `x5` on its
    body, with the pointer where the dashed outline goes round the whole device (on a pin
    and one grid step from it the outline is a small box on the pin, and on a lead it can be
    on the pin's wire: move to the middle); Properties > `Edit` (your key `q`). ..." Step 4's
    "(near its corner again)" can stay.
  - `look-npn-multiplier` and `look-npn-multiplier-only-when-not-one`, step 3. Old: "Click the
    body of `Q2` (on a small window zoom in on it first: there the click picks one of the
    transistor's pins, and `q` then brings up `Pin properties (read-only)`; press its `Close`,
    zoom in and click again) and press `q`: ..." New: "Click the body of `Q2` right of its
    bar (where the dashed outline goes round the whole transistor) and press `q`: ...".
    Measured in the user's form at the zoom the start leaves (`probes/u3.tcl`;
    `logs/u3b.txt`, `logs/u3a.txt`), places of 441 over the device's box (its texts included):

    | device | a pin, before | after | the device, before | after | something else, before | after | its origin, before | after |
    |---|---|---|---|---|---|---|---|---|
    | `Q2` | 168 | 42 | 273 | 390 | 0 | 9 (the wire on the base) | pin `base` | the wire on the base |
    | `Q1` | 168 | 42 | 273 | 390 | 0 | 9 | pin `base` | the wire on the base |
    | `R12` | 154 | 47 | 273 | 374 | 14 | 20 | the pin of the net label `l20` | `R12` |

    So the workaround of the two `Q2` cards is no longer needed on the body right of the bar;
    ON the bar the click takes the base's wire (finding F1); what `q` asks for with that wire
    selected was not driven. `probes/u2.tcl` (run first) read the symbol's own
    box where it wanted the device's box on the sheet: its "middle" lines are of a place near
    the sheet's origin and mean nothing; its "origin" lines agree with `u3`.

## About my own runs

- Every start went through `sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3
  ...`, one process tree at a time, with `env -u DISPLAY AUDIT_DISPLAY=private` and
  `TMPDIR=/home/analog/t15/c`. Two serial `make -C src` (0 warnings; `make -q` answers 0 at
  the end).
- The user's form: ten starts through `run_user.sh` in my folder (probes `u1` four times,
  `u2`, `u3` and `u4` twice each: once on each binary) (the copy's
  `tests/headless/gated_xschem.sh` with `XSCHEM=` a script that types the start line; private
  Xvfb with openbox at 1920x1080 or 1366x768; `XSCHEM_TEST_HOME=/home/analog/gbs15/R15/C/home`,
  which holds a copy of the rehearsals' copy of the user's settings,
  `/home/analog/gbs15/R9/C/reh/home0/.xschem`; `~/.xschem` was neither read nor written).
  "Before" there is the BINARY of `/home/analog/g15base` started from my copy's root with my
  copy's `sky130A/cadence_style_rc`: nothing was started in that tree's folder and its status
  is clean. Events were generated (`xschem callback` for motion, press, release and keys, each
  with the pointer's place; `.menubar.prop invoke Edit` for the menu entry): no real key or
  mouse, and not the user's own X server.
- `tests/pin_select.tcl` and `tests/pin_gestures.tcl` were started from the copy's `tests/`
  folder (their own header says so), through the copy's `gated_xschem.sh`, not from the root.
- **One command was refused by the permission system and not worked round**: a `rm -f` of a
  log file named by two shell variables. I dropped the removal (the files had new names and
  did not exist) and removed nothing by a computed path.
- Shared session logs: `/tmp/Xschem.log*` newest `14 15:29:00` before my first start and after
  my last; no start of mine wrote there. The ten user-form starts wrote their logs in my temp
  folder; I copied them to `logs/session_*.log` and removed the ten files by their literal
  paths; the temp folder is empty. No line of a save is in them.
- `/tmp/xschem_emergencysave_*`: 4692 folders before my first start, 4789 after my last. The
  97 new ones were all made between 04:50 and 04:54 (listed by minute), inside the hold, when
  no process of mine ran (my one script stood in the guard from 04:09:08 to 05:29:08): not
  mine. No start of mine timed out.
- Autosave files (`*~.sch`, `*~.sym`, outside `tests/headless/.scratch`): 0 in my copy and 0 in
  `/home/analog/g15base`, before and after. `tests/headless/.scratch` is empty.
- Time: begun 03:11:46 by `date`. The guard never waited until a HOLD (the file
  `/home/analog/gbs15/R14/HOLD`, dated 04:00:14) came while the probe `u2` was being started.
  That start stood in the guard, the tool moved it to the background, and I stopped it with
  TaskStop (it had started nothing). A guard process seen then (pid 1023848) had its working
  folder in another item's copy: not mine, untouched. I put the last runs in one script behind
  the guard (`final.sh`): the guard printed `waited 4800 s` (04:09:08 to 05:29:08). In the
  hold's first nine minutes I wrote rows `D6` and `D7` and reworded the tip; after that I only
  read and waited. One more guard wait of 60 s (load) at 05:36. Working time: 03:11:46 to
  04:09 and 05:29:08 to 05:59 (the end, by `date`), less 60 s: about 86 minutes of the 120.
- After my last start: no process of mine runs; `git status --short` shows the seven changed
  files, the new suite, the new issue file and this receipt; nothing is committed; `make -q`
  answers 0.

## Gaps I know of

- **Not driven with real keys and a real mouse, nor on the user's own X server.** Every door
  was driven by generated events; the user's form was the start line with a copy of the
  settings, on a private display.
- **One level down**: the user's form ran on `bandgap.sch` as the sheet of the start line,
  not reached by Edit > `Push schematic` from the bench.
- **A second tab or window** at another zoom: not driven (the function reads the zoom of the
  window it is asked in).
- **Rotated and flipped devices**: one resistor turned a quarter and flipped (`D7`); the
  walk's devices stand unrotated, and no other turn was driven.
- **A port** (`ipin`, `opin`): not driven; a net label was (`D4`).
- **A display scaling other than 1.388 and 1** was not run.
- **The decisions page's cards** were not searched beyond the three files named in "Join".
- Rows `D6` to `D8` were seen red on the binary before on two arms (`logs/on7_*.rows`), not
  with `--logdir`.
- `C2305-N3` stands in for both forms; the real forms were opened once each in the user's form.
- The last form of the suite was not run on the binary before with `--logdir` (`L1`, `L2` were
  seen red there in its first form; those two rows did not change).
- Finding F1's places were counted on three devices of one sheet at two zooms; how many
  devices of the user's other sheets have a wire's end nearer to their middle than their box's
  edge was not counted.
- Time and memory: one comparison more per call of `pins_in_pick_radius()`, and a smaller
  box for the cheap reject; not measured.

## Findings

### F1 Where the pin no longer answers, a wire 20 units away takes a click on a transistor's bar

- Measured in the user's form (the start line on `bandgap.sch`, a copy of the user's settings,
  1920x1080, 1.81 units a pixel; `logs/u3b.txt`, `logs/u3a.txt`): after this item 9 of 441
  places over `Q2` (and 9 over `Q1`) show the outline on, and select at a click, the wire that
  ends on the base pin: the snap points (310,-320), (310,-310), (310,-300) of `Q2`, on the
  transistor's bar, 20 to 22 units from the wire's end at (290,-310). Before this item those
  places took the base pin. Neither takes the transistor.
- The same over the card's own device (`logs/u4b.txt`, `logs/u4a.txt`; of 441 places over
  `x5`): a pin of `x5` 207 before and 35 after; `x5` itself 190 and 318; a WIRE 27 and 61;
  another device or a net label (or, before, its pin) 17 and 27. So of the 172 places that left
  the pin, 128 went to the device, 34 to a wire and 10 to a label or another device. The middle
  and the origin of `x5` take `x5`. (`x6`: 200 and 37; 200 and 321; a wire 24 and 57; 17 and 26.)
- Why: `find_closest_obj()` is older than this item and unchanged. `find_closest_wire()` lets a
  wire answer within the screen's pick distance (`pick_dist2()`: 30 units in that view);
  `find_closest_element()` gives a device the distance to the nearest edge of its box
  (`dist_from_rect()`: 22.5 units at the bar of that symbol); the nearer wins.
- Fenced as a stated limit: row `C2305-D8` (the far view takes the wire, the middle view the
  device; red on the code before, where the place took the pin).
- Not built: it is the object pick's rule, it changes what every click near a wire takes, and
  the choice is the user's (the open card under "Decisions that are the user's"; Open 5 of the
  issue file).
- Not grave: nothing is lost or changed on the sheet, and the outline says what the click
  takes.

## What the driver must decide

1. Confirm cards 1 to 3 go to the page (fixed ten units; the edge included; every door of the
   one function follows).
2. The three older look cards of "Join": reword step 3 of each, or leave them (they still work).
3. The two-line comment in `src/ase_window.tcl`: carry or drop.
4. Finding F1 (a click on the bar of `Q2` takes the base's wire): an open card for the user,
   or a look first; it is not built.
5. A look on the user's own screen with real keys: the middle of `x5` at the zoom the start
   leaves (the outline round the device, the click, Properties > `Edit`, the Delete key and
   `u`); every door here was driven by generated events on a private display.

## Repair pass

After the second reading (the driver's rulings 1, 5, 6 and 7 on it; rulings 3 and 4 are not
this pass's). Nothing is committed. Folder of this pass: `/home/analog/gbs15/R15/C/r1/` (probes,
logs, the copy's binary as it stood before the pass: `xschem_item_before_pass`). The user
answered OK on the card "a pin's reach of at most one grid step"; **the snap step in the bound
is the driver's choice, open for the user on the decisions page.**

**Procs and functions changed in this pass (full names):** `pins_in_pick_radius()`
(`src/findnet.c`): the one statement and the comment's paragraph. Nothing else of that
function, and nothing of `find_closest_obj()`, `find_closest_wire()`, `handle_button_press()`
or `hover_press_pin()`. Comment only: the paragraph above `ase::ui::sod_terminal_at`
(`src/ase_window.tcl`). The quiz question `pin-reach-one-grid-step` (its explanation and its
proof). Rows: `C2305-R7` (new), `C2305-D5` (turned), `C2305-K1`, `K2` (new), `TPR5b`, `TPR6b`
(new, `test_ase_terminal_pick_1724`), `TPR5`, `PA2f`, `PA7a` (a premise or a word added).

### The rule as built (ruling 1)

`t = MINOR(t, MAJOR(tclgetcadsnap(), PIN_REACH_MAX));` in place of
`if(t > PIN_REACH_MAX) t = PIN_REACH_MAX;`: the reach is the smaller of the screen's distance
and the LARGER of ten units and the snap step of the window asked. The snap step is the Tcl
variable `cadsnap`, one of the variables every tab and window keeps for itself
(`tctx::global_list`, `src/xschem.tcl`) and the asked window's own while that window is
current; C reads it through `tclgetcadsnap()` (`src/scheduler.c`), the cached reader that the
event entry `callback()` already calls once an event, so the statement adds no read of a Tcl
variable to a pointer motion. A snap finer than ten units does not shrink the reach; a snap
that is no number above ten (zero, negative, not a number) counts as ten.

**Red first, on the copy as it stood** (the second reader's probe `walk.tcl`, phase `snap`,
my copy `probes/walk.tcl` prints every lost pin's name; the user's form: the start line, a
copy of the user's settings in a throwaway HOME, 1920x1080, the zoom the start leaves; a pin
is taken when `xschem pin_at` at some snap point answers it or a pin on its point). Pins of
the sheet that no snap point takes, by snap:

| sheet (pins) | snap 20: the code before / as first built / now | snap 40 | snaps 10, 5, 2.5 |
|---|---|---|---|
| `sky130_tests_ase/bandgap` (177) | 0 / 35 / 0 | 13 / 110 / 13 | 0 / 0 / 0 |
| `sky130_tests/passgate` (18) | 0 / 2 / 0 | 4 / 6 / 4 | 0 / 0 / 0 |
| `sky130_tests_ase/charge_pump` (113) | 0 / 42 / 0 | 16 / 85 / 16 | 0 / 0 / 0 |

Compared BY NAME (`logs/*_before_snap.txt`, `*_item_snap.txt`, `*_after_snap.txt`): at every
snap and on every sheet the pins lost now are exactly the pins lost on the code before
(`/home/analog/g15base`); none is lost that the code before took.

**At the snap of ten units every answer is what the copy gave before the pass.** The reader's
walk (the outline, a click and a press-and-drag at every snap point over the devices) on the
copy's binary of before the pass and on the rebuilt one, compared line by line
(`logs/pg_item_walk.txt` against `pg_after_walk.txt`, `bg_item_walk.txt` against
`bg_after_walk.txt`): passgate at the three zooms, 1397 places and 1176 drags; bandgap at the
zoom the start leaves, 7239 places and 1570 drags: 0 lines differ.

**Two tabs with different snaps** (`probes/reach2.tcl`, the reach of one pin by bisection
with `xschem pin_at`): in the first tab (the bandgap sheet, the screen's
distance 30.1 units) the reach is 10.000 under the snap of 10 and 20.000 after Options >
`Double Snap Threshold`; two zoom steps out (43.4 units) and doubled again (40) it is 40.000;
a second tab made then (`tb_bandgap`, 28.8 units) comes up with a snap of 10 and a reach of
10.000, and of 10.000 still with its snap set to 5; back in the first tab 40.000, back in
the second 10.000 (`logs/reach2_after.txt`). Each tab's reach follows its own snap.

### Rows, and how each was seen red (point 122)

The suite was run on the copy's binary BEFORE `make` (`make -q` answered 1; `--nogui`,
`logs/old_nogui.rows`): 4 red, 36 green. Red: `C2305-R7` (a pin did not answer 20 units away
under a snap of 20), `C2305-D5` (no snap point took the pin), `C2305-K1` (12 pin points of
the sheet lost at a snap of 20), `C2305-K2` (40 lost at a snap of 40). After `make`: 0 red.

- `C2305-R7` (new): the snap's part of the rule through `xschem pin_at`: 20 answers and
  20.01 does not under a snap of 20 seen from far away; the screen's distance stays the upper
  bound (a snap of 40 in the view of 30.3 units, a snap of 20 in the view of 18, zoomed in);
  ten units under snaps of 10, 5 and 2.5; the middle of the resistor answers no pin under a
  snap of 20 and its pin under a snap of 40 (a stated limit); a snap variable holding 0, -20
  or a word counts as ten units (this leg answers the same on the binary of before the pass:
  it holds a sentence of the comment, not the cure).
- `C2305-D5` (turned): under a snap of 20 with the crosshair standing for the pointer the
  pin 14.1 units from every snap point IS taken at the four snap points about it and at no
  other, the outline is on what the click takes, a press and a drag there begins a wire.
- `C2305-K1`, `K2` (new): a sheet of the tree (`xschem_library/examples/cmos_example.sch`)
  under snaps of 20 and 40 in the far view: every pin that the screen's distance alone lets a
  snap point take is answered by `xschem pin_at` at some snap point. The row asks; it holds
  no figure. "The screen's distance alone" is worked out in the row (at each snap point the
  nearest pin no further than the screen's distance) and was checked against the code before
  itself: on the binary of `/home/analog/g15base` both rows are green with the same counts in
  their detail (`logs/rows_base_nogui_*.rows`). The row's premise is in its test: some of
  those pins lie further than ten units from every snap point.
- `TPR5b`, `TPR6b` (new, `test_ase_terminal_pick_1724`): under a snap of 40 seen from far
  away the pin probe lists a source's pins from 30 units again, and the ASE-L pick's own
  bound of ten units still decides. Seen red on the binary of before the pass
  (`logs/fam_item_nogui_test_ase_terminal_pick_1724.out`: the probe listed neither). They
  hold the line `if {$d > 10.0} { continue }` of `ase::ui::sod_terminal_at`, which no row
  could tell after the first build.
- The controls are named in the suite's head comment (ruling 6).

### Papers (ruling 5) and the sentences reworded (point 118)

- `src/ase_window.tcl`: the comment hunk is CARRIED and its next sentence says what is true
  now (the proc's own bound decides under a snap coarser than ten units and inside a pin
  square wider than ten units).
- `doc/claude/specs/pin_selection.md`: 4.1 and the bullet of 4.2 say the rule as built; the
  bullet's last sentence has its condition.
- `doc/claude/issues/2305-*.md`: the rule as built; Limits carry the snap, the ASE-L pick,
  the wire corners (issue 2330), the drags and the true run on 1366x768; Open 1 is "ten
  units, or the snap step where that is larger", Open 2 the snap step in the bound; the
  paths outside the tree are gone (they are in this receipt).
- `doc/claude/issues/2162-*.md`, Limits: a dated note of one sentence under "A finer snap ...
  or a wider view reaches it with a click".
- The tip `pin-reach-one-grid-step`: its explanation says the rule as built (410 of the 420
  characters) and its proof quotes the new statement.
- Searched for the older sentences ("never more than ten units", "does not follow the
  `cadsnap`", "one step of the default grid", the old statement's text) under `src/`,
  `tests/` (every suite) and `doc/claude/specs`, `issues`: the hits were in the two turned
  suites and are reworded with their condition ("under the snap of ten units these rows run
  at"); `PA2f` and `TPR5` now read that snap as a premise; `PA7a` also wants
  `tclgetcadsnap(` in the one function and in neither caller.

The issue file's evidence, by file (in `/home/analog/gbs15/R15/C/logs/` unless a folder is
named): the look this item came from, `/home/analog/gbs15/driver/look14_LC.md` (F2); the
card's "Today" and the forms, `ub1920.txt`, `ub1920b.txt`; after, `ua1920.txt`; `Q2`, `Q1`
and `R12`, `u3b.txt`, `u3a.txt`; `x5` and `x6` by kind, `u4b.txt`, `u4a.txt`; the 1366x768
run, the second reader's `/home/analog/gbs15/R15/Cv/logs/bgng_a1366.txt`, `bgng_b1366.txt`;
the wire corners and the drags, the second reader's report `verify15_C1.md` (F1, F3).

### The family and the fences after the repair (three arms)

One suite at a time through `r1/fam.sh` (guard, nice, private display, my temp folder), on
the binary built in this pass, the builder's lists of each arm with the reader's three
suites, `test_drag_tclvar_reads` (it counts the reads of `cadsnap` a step makes) and
`test_snap_bindkeys` added (`logs/chain2.out`, 07:26 to 07:41):

- `--nogui`, 43 suites: 35 PASS, 7 self-skipped (display-only: `test_drag_keeps_selection`,
  `test_fluid_loop_0088`, `test_fluid_reversal_0089`, `test_fluid_reversal_0096`,
  `test_select_same_net_by_label`, `test_cmdmode_descend_0201`, `test_snap_bindkeys`), 1
  NORESULT (`test_annot_declutter_1244`, registered in `dcases` alone, as before the item).
- the display, 51 suites: 50 PASS, 1 self-skipped (`test_placement_wire_gate`: needs
  `--nogui`).
- `--logdir`, 54 suites: 54 PASS.

No FAIL, no TIMEOUT. Checks on the three arms (`--nogui` / display / `--logdir`):

| suite | checks |
|---|---|
| `test_pin_reach_one_grid_step_2305` | 40 / 41 / 43 (`skip:` `N3` and `L1 L2` with no display, `L1 L2` on the display, none with the session log) |
| `test_pin_at_1724` | 100 / 100 / 100 |
| `test_ase_terminal_pick_1724` | 274 / 274 / 274 |
| `test_hover_pin_release_2223` | 13 / 41 / 43 |
| `test_click_line_pick_distance_2250` | 11 / 11 / 22 |
| `test_cmdmode_descend_0201` | self-skip / 130 / 130 |
| `test_netlist_keeps_selection_1923` | 146 / 159 / 159 |
| `test_walks_leave_window_1916` | 151 / 212 / 212 |
| `test_drag_tclvar_reads` | 41 / 41 / 41 |
| `test_snap_bindkeys` | self-skip / 46 / 46 |
| `test_issue_stamp` | 102 / 102 / 102 |
| `test_home_isolation` | 123 / 123 / 123 |
| `test_startup_quiz` | 794 / 879 / 879 |
| `test_registered_banner_1626` | 10 / 10 / 10 |

The receipt's grep run again (`find_closest_pin|pin_at|pins_in_pick_radius|findnet|
en_pin_select|select_same_net|deselect_mode` over `tests/`) finds, beside the suites of
those lists, two unregistered suites and four files that are no suite (`banner_rule.tcl`,
`data/README.md`, `full_audit.sh`, `run_regression.tcl`). The two were run by hand from the
copy's `tests/` folder through `gated_xschem.sh`: `tests/pin_select.tcl` 24 lines `ok`, none
`FAIL` (no display); `tests/pin_gestures.tcl` 9 lines `ok`, none `FAIL` (display).

After the family one word of the function's comment was made exact and the copy built again
(`make -q` answers 0; the binary is byte for byte the one the family ran on, the same md5).
Then once more on three arms (`logs/chain4.out`): `test_pin_reach_one_grid_step_2305`
40 / 41 / 43, `test_pin_at_1724` 100 / 100 / 100, `test_ase_terminal_pick_1724` 274 / 274 /
274, `test_startup_quiz` 794 / 879 / 879, `test_issue_stamp` 102 / 102 / 102: green.
Last of all row `C2305-R7` gained its leg about a snap that is no number above ten and the
issue file two sentences of its Limits: the suite again 40 / 41 / 43 and `test_issue_stamp`
102 with no display (`logs/*last2*`, ended 07:46).

`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15c`: `hcases` 572 entries,
`dcases` 559, each ending in `test_no_untitled_litter`, no entry twice, the bank complete,
no stray entry. `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`; the stamp's
`tree=ee873322f` is an ancestor of `fluid-editing` in the user's tree (checked read only).

### Confirm cards of this pass (choices the rulings do not spell out; one line each)

1. **The reach follows the snap with or without the crosshair.** Ruled: the larger of ten
   units and the snap step. Built: for every click, so under a snap of 20 the arrow alone
   also takes a pin from 20 units in a wide view. Other: the snap step only while a
   crosshair stands for the pointer.
2. **Under a snap of 40 the middle of a resistor takes its pin again in a wide view** (the
   screen's distance is then the smaller of the two, as before the item; row `C2305-R7`).
   Follows from the rule as ruled. Other: a second bound for a coarse snap.
3. **A snap that is no number above ten counts as ten units.** Other: no bound at all for
   such a snap.
4. **The statement's form:** one statement with the tree's `MINOR` and `MAJOR`, the snap
   read through `tclgetcadsnap()` every time. Other: a local variable and a test that skips
   the read while the screen's distance is under ten units.
5. **The sheet of rows `K1`, `K2`:** `xschem_library/examples/cmos_example.sch` (it loads
   with the tree's own libraries), snaps of 20 and 40, the far view. Other: a sheet of the
   sky130 workarea (measured by the probe above, not in a row: it needs the workarea's
   libraries).
6. **Rows for the ASE-L pick's own bound** (`TPR5b`, `TPR6b`). The rulings asked for its
   comment; the rows are added because nothing else holds that line.
7. **The issue file keeps five entries under Open** (its stamp says so): the first is the
   number, the second the snap step in the bound.

### For part 2 (a plain click on a wire's end takes what the outline shows)

What the next builder must know of `pins_in_pick_radius()`:

- It is the ONE rule of a pin's precedence. `hover_press_pin()` (`src/callback.c`) asks it
  through `find_closest_pin()` for the outline and for the plain press alike, so wherever a
  pin answers, the pin goes before a wire's end, and a wire's end with a pin ON it is the
  pin's (a click selects the pin, a drag begins a wire from it). Part 2's places are the
  wire ends where NO pin answers.
- Where a pin answers depends on three things: the screen's distance (12 pixels times the
  display's scaling times the zoom), the snap step of the window (`cadsnap`), and ten units:
  `min(screen, max(10, snap))`, the edge included, plus the pin's own drawn square. So the
  set of wire ends with no pin in reach CHANGES WITH THE SNAP AND THE ZOOM: under the snap of
  ten units a pin exactly ten units from the wire's end still answers there; under a snap of
  20 a pin up to 20 units away answers again in a wide view. Measure part 2's corners at the
  snap you name, and at 10 and 20 at least.
- The order to keep in the function: the screen's distance, then the bound, then
  `threshold = t * t`, then the cheap reject by the instance's box with the SAME `t`.
  The quiz proof quotes the statement `t = MINOR(t, MAJOR(tclgetcadsnap(), PIN_REACH_MAX));`
  and the `#define`; row `PA7a` of `test_pin_at_1724` wants `PIN_REACH_MAX` and
  `tclgetcadsnap(` in the one function and in neither caller: a respelling reddens both.
- A wire's own reach is NOT this function's: `find_closest_wire()` looks with the screen's
  distance (`pick_dist2()`), so the outline is on a wire from as far as that distance, while
  the press begins a wire only with the snap point ON the wire's end
  (`add_wire_from_wire()`). Those two are untouched by this item.
- A row that sets the snap uses `xschem set cadsnap <n>` and sets it back; the suite's
  fixture sets 10. The second reader's walk is in `r1/probes/walk.tcl` with `r1/run_user.sh`;
  `r1/logs/bg_after_walk.txt` and `pg_after_walk.txt` are this code at the snap of ten units
  (the lines `PT` whose outline and click differ are the wire corners:
  `awk '$1=="PT" && $6!=$7'` gives the nine of the bandgap sheet at the zoom the start leaves).

### About my own runs (this pass)

- Every build, suite and xschem start went through `sh /home/analog/gbs15/R15/ok_to_run.sh &&
  nice -n 15 ionice -c 3 ...` with `env -u DISPLAY AUDIT_DISPLAY=private` and
  `TMPDIR=/home/analog/t15/c`, one process tree at a time: `chain1.sh` (07:17:21 to 07:20:19),
  the suite on the binary of before the pass, `make`, the suite, `chain2.sh` (07:24:30 to
  07:41:22), `chain3.sh` (to 07:41:35), `chain4.sh` (07:41:36 to 07:44:04); the third and the
  fourth were queued behind their predecessor by a loop that waits and starts nothing.
  **The guard never waited** (0 s in every record) and I saw no HOLD file.
- Two serial `make -C src`, 0 warnings; `make -q` answers 0 at the end.
- The user's form: 14 starts through `r1/run_user.sh` (the copy's `gated_xschem.sh` with
  `XSCHEM=` a script that types the start line; a private Xvfb with openbox at 1920x1080; a
  copy of the reader's copy of the user's settings as the throwaway HOME, `r1/home`): the
  snap phase on three sheets on three binaries, the walk on two sheets on two binaries, the
  two-tab probe. "The code before" there is the binary of `/home/analog/g15base` started in
  the copy's workarea; "as first built" is the copy's binary kept as a file before the pass,
  started with the copy's share folder. Events were generated; the menu entries were invoked.
- While `chain2.sh` ran I started two plain `tclsh` readers that start no xschem
  (`tests/headless/issue_stamp.tcl`, `check_lists.tcl`), not behind the guard.
- No run ended at its timeout. No `kill`, `pkill` or `killall`. No permission check refused
  anything.
- `/tmp/Xschem.log*`: the newest is `14 15:29` at my end: no start of mine wrote there. My
  starts' session logs went to my temp folder: ten files, no line of a save in them, removed
  by their full paths; the folder is empty.
- `/tmp/xschem_emergencysave_*`: 4802 at my end, the second reader's figure at its close; I
  took no count at my start and removed none.
- Autosave files in the copy: 0; `tests/headless/.scratch` is empty; `/home/analog/g15base`:
  `git status --short` is empty. Nothing written in `/home/analog/gbs15/R15/Cv/` (read and
  copied from). No sheet was saved (`modified-and-undone 0` in every walk).
- The copy at the end: `git status --short` shows eight changed files (the builder's seven
  and `doc/claude/issues/2162-*.md`) and the three new ones; nothing is committed; no
  process of mine runs.
- Time: begun 07:14:43 by `date`, the last run ended 07:46; the guard waited 0 s.

### Not driven in this pass

- No real pointer and no real keys, not the user's own X server: generated events on a
  private display, as the builder and the reader did.
- The snap was set by `xschem set cadsnap` in the rows and by the menu entries Options >
  `Double Snap Threshold` / `Half Snap Threshold` in the probes; the keys Alt+Up and Alt+Down
  were not sent.
- A second WINDOW with its own snap (a second tab was measured). One level down.
- The reader's walk after the pass: passgate at three zooms and bandgap at the zoom the
  start leaves, under the snap of ten units; not `tb_bandgap`, not `charge_pump`, and no walk
  of outline, click and drag under a snap of 20 (the snap phase asks `xschem pin_at`; the
  gesture under a snap of 20 is row `C2305-D5` on the fixture).
- The whole regression (the driver's).

# Part 2 (issue 2330): where a press would begin a wire from a wire's end, the dashed outline is on that end

Builder's receipt of the second part; nothing is committed. The copy's head is the checkpoint
`c6f3e4865` (part 1 as built, read and repaired), so `git diff` shows this part alone. The
binary of the checkpoint is kept as a file: `/home/analog/gbs15/R15/C/p2/xschem_checkpoint`.
Probes, logs, scratch builds: `/home/analog/gbs15/R15/C/p2/`. **Who chose this part:** the
driver, on 15 December 2026, under the user's standing delegation; it is open for the user
on the decisions page (the card `a-click-on-a-wire-corner-leaves-a-wire-in-hand`). The user's
own rule that it serves is of 10 December (the dashed outline shows what the click takes).
The stamp of the new issue file names `tree=ee873322f` (an ancestor of `fluid-editing` in the
user's tree, checked read only; the checkpoint is not).

**Procs and functions changed or added (full names), all C:**

- added, `src/callback.c`: `press_wire_end()` (the one test), `hover_press_wire_end()` (the
  outline's caller of it), `wire_end_on()` (the snap point exactly on an end of a wire),
  `wire_handle_at()` (the grab's handle about an end); the four `#define PRESS_END_NONE`,
  `PRESS_END_GRAB`, `PRESS_END_TRY`, `PRESS_END_WIRE`.
- changed, `src/callback.c`: `handle_button_press()` (its two wire arms stand under one
  `switch` on `press_wire_end()`; the arms' calls are the lines they were), `draw_hover()` (one
  `else if`), `add_wire_from_wire()` and `grab_free_wire_vertex()` (their end test is
  `wire_end_on()`), `edit_wire_point()` (its handle test is `wire_handle_at()`).
- changed, `src/draw.c`: `draw_hover_shape()` (a `case WIRE_END`: the box of `case INST_PIN`
  about the end's point). `src/scheduler.c`: `object_descriptor()` (`wire_end` for `xschem
  hover`) and the comment of the `hover` arm of `xschem()`. `src/xschem.h`: `#define WIRE_END
  256`, the hover outline's pseudo-type alone.
- not changed: `pins_in_pick_radius()`, `find_closest_pin()`, `hover_press_pin()`,
  `find_closest_obj()`, `find_closest_wire()`, `add_wire_from_inst()`,
  `wire_endpoint_is_free()`, `start_wire()`, everything of `src/move.c`, `src/select.c`,
  `src/findnet.c`, every Tcl proc.
- added: the quiz question `hover-box-on-a-wire-corner` (`src/startup_quiz_bank.tcl`), topic
  `Wires` (it held five of its six).
- new suite: `tests/headless/test_hover_wire_end_2330.tcl`, registered in `hcases` and
  `dcases` before `test_no_untitled_litter`.
- two older rows turned (they compared the outline with the object under the press's place
  and went red on an end's box): `N2162-H7` of `tests/headless/test_action_pos_2162.tcl` and
  `NB2223-H8` of `tests/headless/test_hover_pin_release_2223.tcl` (card 14).
- papers: `doc/claude/issues/2330-where-a-press-would-begin-a-wire-from-a-wires-end-the-outline-is-on-that-end.md`
  (new), `doc/claude/WIRING.md` (one bullet in 2.1), `doc/claude/specs/pin_selection.md` (one
  bullet in 4.4), `doc/claude/TEST_LESSONS.md` (one bullet in section 4).
  `doc/claude/issues/NUMBERING.md` is not edited.

## What is built

### What a designer saw

The Cadence-style settings, the crosshair on the corner where two wires meet (or a T of
three, a cross of four) with no pin on that point: the dashed outline on one of the wires; a
plain click: nothing selected, a new wire in hand from that point, the wire tool armed; a
press and a drag: that wire drawn. Cause, by name: `handle_button_press()` begins a wire at a
wire's end (`add_wire_from_wire()`) before it selects; `draw_hover()` knew of the pin's
precedence only (`hover_press_pin()`).

Now the outline there is a dashed box on the END's point, the box a pin's outline is. The
press, the click and the drag are what they were.

### Measured first, on the checkpoint (before anything was built)

The user's form: the start line `./sky130A/run.sh <sheet> --norecent` from the copy's root, a
copy of the user's settings in a throwaway HOME (`p2/home`), a private display of 1920x1080
under openbox, display scaling 1.388; the settings as the start leaves them (`cadence_compat=1
en_pin_select=1 draw_crosshair=1 snap_cursor=1 use_cursor_for_selection=1 crosshair_size=2
persistent_command=1 fluid_editing=1 hover_highlight=1 autotrim_wires=1 cadsnap=10`). Events
are generated (`xschem callback` for motion, press, release, each with the pointer's place).
The probe `p2/probes/ends.tcl` walks EVERY wire end and every wire's middle snap point of the
sheet (bandgap 134 places, passgate 38, charge_pump 259, at the zoom the start leaves: 1.81,
0.93 and 2.09 units a pixel) and of a fixture in memory on the untitled sheet of the start
line (61 places: a corner, a T, a cross, a bus corner, free ends, ends on a device's pin, on a
net label's pin, on an input pin, under a device's body, one step from a pin, a crossing). At
each place: the outline (`xschem hover`), a plain click (what is selected, whether a wire is
in hand), a press and a drag of 30 units (what is in hand in mid drag; then given up). The
kind of each place is worked out from the wire list and the pins' points. Twelve variants:
the user's settings (U), fluid editing off (F0), pin selection off (P0), no crosshair with
the arrow on the place (X0) and 4 units off it on both axes (X0o), `persistent_command` off
(PC0), a snap of 20 (S20), a read-only window (RO), the first wire of the place selected
before (WS), a device selected before (OS), two zoom steps in (IN2) and out (OUT2). Nothing
was edited (`modified-and-undone 0` in every line `EZ`). Logs: `p2/logs/{fx,bg,pg,cp}_ckpt.txt`
(the checkpoint's binary), `..._fin.txt` (the last build); `p2/an_sum.py` makes the tables.

Places where outline and click differ (`agree 0`), of 492 places a variant (431 for OUT2:
the walk of charge_pump two steps out ended at its time budget on both builds):

| variant | checkpoint | now | lines whose click or drag changed |
|---|---|---|---|
| U, the user's settings | 85 | 0 | 0 |
| F0, fluid editing off | 117 | 0 | 0 |
| P0, pin selection off | 246 | 0 | 0 |
| X0, no crosshair | 90 | 0 | 0 |
| X0o, no crosshair, the arrow 4 units off | 94 | 0 | 0 |
| PC0, `persistent_command` off | 85 | 0 | 0 |
| S20, a snap of 20 | 20 | 0 | 0 |
| RO, read-only | 0 | 0 | 0 |
| WS, the wire selected | 0 | 0 | 0 |
| OS, a device selected | 85 | 0 | 0 |
| IN2 / OUT2 | 85 / 80 | 0 / 0 | 0 |
| CC0, the Cadence-style settings off (bandgap alone, 134 places) | 22 | 0 | 0 |
| CC0PC0, the same and `persistent_command` off (bandgap alone) | 22 | 22 (card 13) | 0 |

Every one of the differing places is a wire's end where the press begins a wire
(`click -+WIREINHAND`, `drag WIRE`); no place differs for another reason in these walks.

**The one variant where outline and CLICK still differ** (CC0PC0; found late, walked on
bandgap alone, `p2/logs/bgcc_ckpt.txt`, `bgcc_fin.txt`): with the Cadence-style settings off
AND `persistent_command` off a plain click on a corner or a T takes NOTHING on either binary
(`click - ui=0`: the press begins the wire, the release at the same place gives it up), and a
press and a drag draws a wire. Before, the outline there was on a wire; now it is the box on
the end. The box is true of the press and of the drag; no outline can agree with a click
that takes nothing. It is the driver's to say whether the box belongs there (card 13).

### The table: every kind of wire end (the user's settings unless said)

Counts are places of the four walks. "E" is the new outline on the end.

| kind of place | outline before | now | a plain click (both) | a press and a drag of 30 units (both) | places |
|---|---|---|---|---|---|
| a corner of two wires, no pin answering | wire | E | nothing selected, a wire in hand | a wire is drawn | 27 |
| the same under a device's body | wire | E | the same | the same | 4 |
| a bus corner | wire | E | the same | the same | 1 |
| a T of three (also under a body) | wire | E | the same | the same | 51 + 1 |
| a cross of four | wire | E | the same | the same | 1 |
| a corner or a T with a pin within its reach | pin | pin | the pin | a wire from the pin | 6 + 2 + 1 |
| a FREE end (also a bus's, also under a body) | wire | wire | the wire | the END moves | 29 + 2 + 1 |
| a free end one step from a pin | pin | pin | the pin | a wire from the pin | 1 |
| an end ON a device's pin (one wire, or two) | pin | pin | the pin | a wire from the pin | 117 + 4 |
| an end on a net label's or a port's pin | pin | pin | the pin | a wire from the pin | 27 + 4 |
| a wire's middle (also a bus's, under a body) | wire | wire | the wire | the wire moves | 159 + 2 + 20 |
| a wire's middle with a pin in reach | pin | pin | the pin | a wire from the pin | 22 + 7 |
| a wire's middle where a polygon is nearer | polygon | polygon | the polygon | the polygon moves | 2 |
| a crossing with no end | wire | wire | the wire | the wire moves | 1 |
| fluid editing OFF: a free end | wire | E | a wire in hand | a wire is drawn | 32 |
| pin selection OFF: an end on a pin (device, label) | wire | E | a wire in hand | a wire is drawn | 152 |
| pin selection OFF: a corner or a T near a pin | wire | E | a wire in hand | a wire is drawn | 9 |
| the wire of the place SELECTED: every end | wire | wire | keeps the wire | the wire moves | 492 of 492 agree |
| a device selected before: as with nothing selected | | | the device is let go | | 85 -> 0 differ |
| a READ-ONLY window: every end | wire or pin | the same | selects it | a selection rectangle | 492 of 492 agree |
| no crosshair, the arrow on the place | as U, with 5 places more where the pin no longer answers at the arrow | E there | a wire in hand | a wire is drawn | 90 -> 0 differ |
| Shift or Ctrl held, a corner (`p2/probes/mods.tcl`, a fixture) | wire | E | the press begins a wire | | 1 |
| Shift or Ctrl held, a FREE end | wire | wire | the press begins a wire (the outline is of a plain press: card 7) | | 1 |
| the Cadence-style settings OFF, the intuitive interface on, `persistent_command` off: a corner | wire | E | the press begins a wire, the release at the same place gives it up: nothing selected, nothing in hand | a wire is drawn | 1 (card 13) |
| the same with `persistent_command` on: a corner | wire | E | nothing selected, a wire in hand | a wire is drawn | 1 |
| the same, a free end (fluid editing on / off) | wire / wire | wire / E | the wire / as the corner | the end moves / a wire is drawn | 1 |
| pin selection OFF, a device's pin with NO wire | device | device | nothing selected, a wire in hand | a wire from the pin | 1 (finding F1) |

The same walk of bandgap on a screen of 1366x768, started with a home that has no geometry
file (`p2/home_ng`; with `p2/home` the start hands the 1920 window's size on, a canvas of
1307x972, which is no 1366 run): canvas 1110x645, 2.15 units a pixel. Outline and click differ
at 22 (U), 22 (F0) and 76 (P0) of 134 places on the checkpoint and at none now; 0 of 402 lines
differ in the click's and the drag's columns; the two session logs are the same (912 lines
that are no comment). Logs: `p2/logs/bgng_ckpt.txt`, `bgng_fin.txt`, `session_bgng_*.log`.

### What changed

`press_wire_end()` answers, for the object under the action position and the pointer's snap
point, which of the press's two wire arms takes the press: none (no wire, not on an end, the
wire already selected, a read-only window, not the intuitive interface), the grab of a free
end (fluid editing, no Shift and no Ctrl, the end under the grab's handle), the grab TRIED
and handed on (the same end with the arrow outside the handle: the old road, in which
`grab_free_wire_vertex()` selects the wire, `edit_wire_point()` says no, and
`add_wire_from_wire()` begins the wire), or the wire begun. `handle_button_press()` switches
on it and calls the two arms in the order they had; `hover_press_wire_end()` asks it with no
key held, after `hover_press_pin()` found no pin, and where the answer is "a wire is begun"
(or "tried and handed on") the outline's object becomes `WIRE_END` (the wire, which end).
`draw_hover_shape()` draws the pin's box about that end's point. As for the pin's box: none
while a net highlight mode waits for its click, while the persistent wire or line tool rests
armed, and while a pick written in Tcl holds the canvas's press.

**The press is the same, measured three ways.** (1) The walks above on the checkpoint's
binary and on the last build, compared line by line with the outline's column taken out: 0
of 5843 lines differ (`fx` 671, `bg` 1608, `pg` 456, `cp` 3108). (2) The session logs those
walks wrote (in my temp folder; copied to `p2/logs/session_*_ckpt.log`, `..._after.log`,
`..._fin.log`): every line that is no comment is the same (2280, 4322, 1153 and 8562 lines;
the comment lines that differ are the header's two). (3) Rows `C2330-N1` to `N5` and `L1`
hold the click and the drag at every kind of end and are green on the checkpoint's binary.

### Cost (the hover runs at every pointer motion)

The probe `p2/probes/speed2.tcl`, the user's form, 1920x1080, the outline on, three starts
of each binary taken in turn, two repeats a start; microseconds a motion (`xschem callback`
with a motion event and nothing else between two reads of the clock):

| sheet | walk | checkpoint | now |
|---|---|---|---|
| `gates_sky130.sch` (the tree's largest: 826 devices, no wire) | a lattice of 4000 motions over the window | 219 to 267 | 186 to 258 |
| `charge_pump.sch` (60 devices, 118 wires) | the same lattice | 188 to 228 | 135 to 185 |
| `charge_pump.sch` | 944 motions from wire end to wire end (the new question is asked at each) | 191 to 289 | 169 to 277 |

No cost that these runs can tell from their own spread (the machine was shared and the
figures of one binary differ more between two starts than the two binaries do). What is
added to a motion: nothing where the object under the place is no wire (one comparison);
over a wire, one read of two Tcl variables and the end test; where the answer is an end, one
`expr` in Tcl (the pick's question, as for a pin's box). On the walk from end to end the
outline was on an end at 135 of the 236 ends, on a pin at 97 and on the wire at 4 (free ends).
Logs: `p2/logs/spdg_*.txt`, `p2/logs/spdc_*.txt`.

### Rows, and how each was seen red

The suite: `tests/headless/test_hover_wire_end_2330.tcl`; a fixture in memory (eighteen wires,
three resistors, a net label), the view SET to a screen's distance of 18 units (6 for one
leg), the window's size taken first, places in sheet units. Row lines go to the file named in
`C2330_OUT`.

Seen red (point 122): the suite was run on the copy's binary BEFORE `make` on three arms
(`p2/logs/old_*.rows`), and its LAST form again on the checkpoint's binary kept as a file
(`XSCHEM=p2/xs_ckpt.sh`; `p2/logs/ckptbin3_{nogui,display,logdir}.rows`): 17 rows red and 11
green with a display, 17 and 12 with the session log, 9 green with no display (the outline
needs a window). Red there: `K1 K3 V1 V2 V3 V4 V6 V7 V8 W1 W2 X1 X2 X3 X4 X5 X6`; green: the
controls and `T1`.

| rows | what they hold | on the checkpoint's binary |
|---|---|---|
| `C2330-K1` | the outline is on the END at a corner, a T, a cross, a bus corner; the click leaves a wire in hand, the drag draws a wire | RED (the outline on a wire) |
| `C2330-K3` | `xschem hover` names the end: `type wire_end index <wire> layer <1 or 2> id <the wire's id>` | RED (`type wire`) |
| `C2330-V1` | fluid editing off: a free end carries the box, the click leaves a wire in hand; on again: the wire | RED |
| `C2330-V2` | pin selection off: an end on a device's pin, on a label's pin, one step from a pin carries the box | RED |
| `C2330-V3` | no crosshair: the arrow on the corner; zoomed in, the arrow beside a free end inside and outside the grab's handle (both met) | RED |
| `C2330-V4` | the wire selected: the outline on the wire; another thing selected: on the end | RED (the second leg) |
| `C2330-V6` | no box in the net highlight mode, with the wire tool at rest, while a pick written in Tcl holds the press; back after the pick | RED (the last leg) |
| `C2330-V7` | a snap of 20: the T on that grid carries the box; a corner between two snap points: outline and click agree | RED (the first leg) |
| `C2330-W1` | the walk over every wire end and middle of the fixture, fluid editing and pin selection each on and off: outline and click agree at every place; ends, pins and wires are met | RED |
| `C2330-W2` | the walk over a sheet of the tree (`xschem_library/examples/cmos_example.sch`): outline and click agree at every place; the row asks and holds no figure; the sheet is not edited | RED |
| `C2330-X1`, `X2` | the pixels, classic and styled look: a dashed box in the hover colour about the end's point, as wide as a pin's; gone with the arrow; the window is what a fresh redraw shows | RED |
| `C2330-X3` to `X5` | after a press (the first motion takes it away), a zoom, a pan, a redraw, a second tab: nothing of the box stays; back on the corner the box is back | RED (their first leg: the box is not there) |
| `C2330-X6` | a focus change of the window, a key at the pointer's place, a redraw with the arrow resting there: the outline is on the end after each | RED (the box is not there). Its first form asked for the box after a focus change AND a redraw with no key between: that is false on both binaries for every kind of outline (finding F3), so the row was reshaped |
| `C2330-V8` | the Cadence-style settings off, the intuitive interface on: the outline at the corner is on the END, the press there begins a wire; a free end and a middle: the wire | RED (the outline on a wire) |
| `N2162-H7`, `NB2223-H8` (older suites, turned) | their walks of a whole fixture: where the outline is on a wire's END, the object the press reads is that wire, such places are MET, and a press (2162; the stock interface) or a click (2223; the Cadence-style settings) done for real at each begins a wire and selects nothing | RED on the checkpoint's binary (no such place is met: `p2/logs/ckpt_2162_display.out`, `ckpt_2223_display.out`); before the turn RED on the last build (13 and 50 places "differ": `p2/logs/fam_fin_display_test_action_pos_2162.out`, `..._test_hover_pin_release_2223.out`) |
| `C2330-T1` | the source: `hover_press_wire_end()` asks `press_wire_end()` and holds no end test of its own; `handle_button_press()` asks it once before its two arms; `draw_hover()` asks `hover_press_wire_end()` | reads the tree's source, not the binary: on the checkpoint's `src/callback.c` neither function exists (`git show c6f3e4865:src/callback.c` holds neither name), so its first leg is false |
| `C2330-P1`, `P9`, `N1` to `N6`, `K2`, `V5`, `L1` | CONTROLS, named in the suite's head: the fixture; the click and the drag at every kind of end, with fluid editing off, pin selection off, the wire selected, another thing selected, read-only, with the Cadence-style settings off (`N6`); the outline where the press does NOT begin a wire; a read-only window and the interface that is not the intuitive one; the session log's lines | green on both, by design |

**The control that goes red when the outline's test and the press's test are made to
differ** (two scratch binaries, `p2/build/build_variant.sh`: one changed line of a copy of
`src/callback.c` each, linked against the copy's other objects, which are read and not
written), on the suite's last form (`p2/logs/var2_*.out`): the OUTLINE asks with Shift
(`xschem_hov`): red `K2 V1 V3 V8 W1`, 23 green. The PRESS asks with Shift (`xschem_prs`):
red `N1 N3 N6 K2 V3 W1` with a display, `N1 N3 N6` with none. So the walks (`W1`) and the
kinds (`K2`) hold the pair from both sides, and the controls `N` hold the press alone.

### The suite on its arms (the last build)

`tests/headless/run_suites.sh`, off the user's screen (`AUDIT_DISPLAY=private`), the last
build (`src/xschem`, md5 `dd6c9cbb06d2`, `make -q` 0), the suite's last form:

| arm | verdict | log |
|---|---|---|
| `--nogui` | ALL PASS (9 checks); skips: the rows `K`, `V`, `W`, `X` (they need a window), `L1` (the session log) | `p2/logs/last_nogui.out` |
| a private display, 1920x1080, openbox | ALL PASS (28 checks); skip: `L1` | `p2/logs/last_display.out` |
| `--logdir` | ALL PASS (29 checks) | `p2/logs/last_logdir.out` |
| a private display, 1366x768 | ALL PASS (28 checks); skip: `L1` | `p2/logs/fin2_1366.out` |
| as the display lane starts it (`gated_xschem.sh --pipe -q --logdir`, a startup folder of its own) | ALL PASS, the startup folder empty after; run on the form of 26 rows, before `X6`, `N6` and `V8` were added | `p2/logs/lane.out` |

**The family** (every registered suite that hovers or presses on a wire or a pin, the
receipt's grep run again: 73 suites, `p2/logs/fam_reg.txt`; part 1's suite, the two suites
part 1 turned and the five fences are among them), each on the three arms on the last build
(`p2/logs/chain2.out`, one file a run `p2/logs/fam_fin_<arm>_<suite>.out`):

| arm | PASS | self-skip | not green |
|---|---|---|---|
| display | 69 | 1 (`test_placement_wire_gate`: needs `--nogui`) | 3 FAIL, all this part's, all mended (below) |
| `--logdir` | 71 | 1 (the same) | 1 FAIL: `N2162-H7` in the first form of its turn (it read the click; it reads the press) |
| `--nogui` | 65 | 7 (they need a display: `test_close_other_window_1720`, `test_cmdmode_descend_0201`, `test_fluid_editing`, `test_select_same_net_by_label`, `test_selection_look_pixels`, `test_snap_bindkeys`, `test_wire_vertex_grab`) | 1 NORESULT: `test_hover_highlight`, registered for the display arm alone; the same on the checkpoint's binary (`p2/logs/ckpt_hh.out`): not this part's |

The three reds of the display arm: `N2162-H7` (13 places) and `NB2223-H8` (50 places) said
"outline `wire_end#0/1`, the press reads `wire#0`": the two rows are turned (card 14) and the
two suites run again on the three arms: `test_action_pos_2162` 97, 99 and 86 checks ALL PASS,
`test_hover_pin_release_2223` 41, 43 and 13 (`p2/logs/t2162_*.out`, `t2223_*.out`). The third
was row `X6` of the new suite in its first form (card 15). No TIMEOUT. After the three suite
files were mended the family was run AGAIN on the display arm (`p2/logs/chain5.out`, the
lines `fin2`): 72 PASS, 1 self-skip (`test_placement_wire_gate`), no FAIL. On `--logdir` and
`--nogui` the family was run once, before the mends; after it the three mended suites, the
fences and the new suite were run again on those arms (no source file changed after the
family's first run: the binary's md5 is the same).

The fences and part 1's suites on display / `--logdir` / `--nogui` (checks, ALL PASS):
`test_issue_stamp` 102 / 102 / 102, `test_home_isolation` 123 / 123 / 123,
`test_startup_quiz` 880 / 880 / 795, `test_registered_banner_1626` 10 / 10 / 10,
`test_no_untitled_litter` 31 / 31 / 30, `test_pin_reach_one_grid_step_2305` 41 / 43 / 40,
`test_pin_at_1724` 100 / 100 / 100, `test_ase_terminal_pick_1724` 274 / 274 / 274. The five fences once more on
`--nogui` after an edit of the issue file: ALL PASS, the same counts (`p2/logs/chain4.out`).
After the LAST edits (the tip's wording: "a plain press", and a click leaves the wire in hand
"in the Cadence-style settings"; one sentence of the issue file): `test_startup_quiz` 795 /
880 / 880 on `--nogui` / display / `--logdir`, `test_issue_stamp` 102 on `--nogui`, the new
suite 9 / 28 / 29, ALL PASS (`p2/logs/chain6.out`).

The family's suites that are NOT registered (15; they gate nothing): 14 run once on the
display arm (`test_wave_markers` left out: its known timeout, issue 1488): 12 PASS; NORESULT
`test_phase3_mints` and FAIL `test_rotate_stretch_short_0104` (row `rot180-ip (-30,70)`),
each the same on the checkpoint's binary (`p2/logs/ckpt_p3m.out`, `ckpt_rss.out`): older,
not this part's.

`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15c`: `hcases` 573, `dcases` 560,
both end in `test_no_untitled_litter`, no duplicate, the quiz bank complete, no stray entry.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `ee873322f` is an
ancestor of `fluid-editing` in the user's tree (`git merge-base --is-ancestor`, read only).

## What changed that nobody asked for (against the checkpoint)

1. `xschem hover` can answer a new type, `wire_end`. A script or a suite that expected
   `type wire` at a corner reads the end now (a bullet in `doc/claude/TEST_LESSONS.md`).
2. With fluid editing off every FREE end carries the box, and with pin selection off every
   wire's end on a pin: they are places where the press begins a wire from a wire's end, so
   the one function answers them (confirm card 4).
3. Two rows of older suites are turned (card 14): they said "the outline is on the object
   under the press's place" and an end's box is on an END of that object.
4. Nothing else a designer can notice: the click, the drag and the session log are line for
   line what they were.

## Cards (choices the brief does not spell out; one line each, each a confirm card)

1. **The mark** is the pin's dashed box about the end's point, without a cross. Other: a
   mark of its own (Open 2 of the issue file).
2. **`xschem hover` names the end** `type wire_end index <wire> layer <1 or 2> id <the wire's
   id>`. Other: `type wire` with the point.
3. **Which wire names the end** where several end at the point: the one the pick finds
   there, which is the one the press is handed. The box is the same whichever it is.
4. **A free end with fluid editing off and a wire's end on a pin with pin selection off
   carry the box**: the press begins a wire there. Other: only where two or more wires meet.
5. **No crosshair, zoomed in, the arrow beside a free end and outside the grab's handle**:
   the box is on the end (the press begins a wire there, as before). Follows from the one
   function.
6. **No box** while a net highlight mode waits, while the wire or line tool rests armed, and
   while a pick written in Tcl holds the press: as the pin's box (issue 2223).
7. **The outline is of a plain press**: Shift and Ctrl are not read (a limit, as at a pin).
   Other: read the keys at every key event.
8. **The one function covers the two WIRE arms.** The pin arm stays `hover_press_pin()`'s
   own repetition of the press's test (issue 2223), not folded in. Other: one function for
   every arm of the press, a wider change of `handle_button_press()`.
9. **The helpers**: `wire_end_on()` and `wire_handle_at()` replace the same test written
   out in `add_wire_from_wire()`, `grab_free_wire_vertex()` and `edit_wire_point()`. Other:
   leave those three as they were and repeat the test in the new function.
10. **The tip's topic** is `Wires` (now six of six); a true statement.
11. **The sheet of row `W2`** is `xschem_library/examples/cmos_example.sch`. Other: a sheet
    of the sky130 workarea (measured by the probe, not in a row: it needs the workarea).
12. **One early return** in `hover_press_wire_end()` for an object that is no wire, before
    its other questions: it spares every other motion two reads of a Tcl variable.
13. **With the Cadence-style settings off and `persistent_command` off** the box is on a
    corner too, though a plain CLICK there takes nothing (the press begins the wire, the
    release at the same place gives it up, as before): the box says what a press and a drag
    does; outline and click differ there as they did (22 places of bandgap). Other: no box
    where both are off, the outline on the wire as before.
14. **Two older rows turned**, `N2162-H7` and `NB2223-H8`: an outline on a wire's END counts
    as on the wire the press reads, such places must be met, and a real press (click) at
    each must begin a wire. Other: leave their model and take the end's places out of the walk.
15. **Row `C2330-X6` holds the key and the redraw, not "a focus change and then a redraw"**:
    that sequence loses every kind of outline on both binaries (finding F3), not built here.

## What I searched before building (point 76)

`/usr/bin/grep -rln` under `doc/claude/issues` for `add_wire_from_wire`, `wire in hand`,
`begins a wire from a wire`, `click on a wire corner`, `hover outline`: fifteen issue files
(0011, 0017, 0173, 0200, 1724, 1769, 1961, 1976, 2007, 2011, 2162, 2223, 2242, 2284, 2305),
none with a mark of a question kept (`THE RULING IS STILL THE USER'S`, `for me`).
`tests/headless/owed.sh show` (read only), filtered for hover, wire end, outline, corner,
2223, 2162, 2330: nothing about this. The card's other option ("a click selects the wire")
is not built: it is Open 1 of the issue file.

## WIRING.md, the landmines met

- 2.1, "where a press is read" (issue 2162): the END is asked at the pointer's snap point
  and the grab's handle at `action_pos()`. Both are kept as they were: `press_wire_end()`
  reads the snap point through `wire_end_on()` and the handle through `wire_handle_at()`.
- Landmine 17 (the `sel` VALUE): "already selected" is any non-zero `wire[].sel`, a held
  end included, as the press's own switch has it.
- Landmines 10 and 20 (indices and aliases go stale): the outline keeps a wire's index and
  its end between two motions, as it keeps a wire's index today; `draw_hover_shape()` checks
  the index against the list at every stroke, and every full redraw forgets the outline and
  reads it again. No alias of `xctx->wire` is kept across a call.
- 2.1, the tip grabs bypass `select_attached_nets()`: untouched. Class D (an early return in
  a teardown): no teardown is touched. Nothing of `move.c`, the follow set or a pass.
- The road "grab tried, wire selected, handed on" keeps its select and its unselect (the
  session log's lines of it are the same): that is why `PRESS_END_TRY` exists.

## Neighbouring states tried

- fluid editing on and off, pin selection on and off, the crosshair on and off (the arrow on
  and beside the place), `persistent_command` on and off, snaps of 10 and 20, three zooms: the
  walks, and rows `V1` to `V3`, `V7`, `W1`.
- the wire of the place selected, another thing selected: the walks, rows `N4`, `V4`.
- a read-only window (`xschem set readonly 1`), the stock interface: the walks, rows `N5`, `V5`.
- the net highlight mode, the tool at rest, a pick written in Tcl: row `V6`.
- a second tab, a zoom, a pan, a redraw, a press, a focus change: rows `X3` to `X6`.
- the session log on: row `L1`, and the walks' own logs.
- no display: rows `P`, `N`, `T` (nothing is outlined there).
- Shift and Ctrl held at a free end and at a corner; pin selection off at a device's pin
  with no wire; the Escape key with a wire in hand (in the user's settings it leaves the tool
  at once, and the box is back on the corner); the Cadence-style settings off with
  `persistent_command` off and on and fluid editing off; a focus change and a redraw at four
  kinds of outline: `p2/probes/mods.tcl` in the user's form on both binaries
  (`p2/logs/mods_ckpt.txt`, `mods_fin.txt`): with the outline's column taken out no line
  differs between the two.

## Join

- `src/callback.c`: `handle_button_press()` is the one shared function of this part. The
  hunk replaces the two `if` blocks of the wire arms (from the comment "Issue 0017 (cadence
  fluid editing)" to "Clicking and drag on a wire end") by one `switch`. After a merge the
  order must read: the pin arm (`find_closest_pin(ax, ay, &psel)`), the Shift pin arm,
  `add_wire_from_inst(&sel`, then `switch(press_wire_end(&sel, state, intuitive, NULL))`
  with `grab_free_wire_vertex(&sel` and `add_wire_from_wire(&sel` inside it, each once, then
  "In intuitive interface a button1 press with no modifiers will unselect everything". Row
  `C2330-T1` reads exactly that. Item A's lines in `src/callback.c` are not touched by this
  hunk.
- `draw_hover()`: one `else if` after the line of `hover_press_pin(`.
- `src/callback.c`, the other hunks, each in the function named or right after it: the four
  `#define PRESS_END_*`, the declaration of `press_wire_end()` and the new
  `hover_press_wire_end()` right after `hover_press_pin()`; the new `wire_end_on()` right
  after `add_wire_from_inst()`; `add_wire_from_wire()` (its own end test is gone, it calls
  `wire_end_on()`); the new `wire_handle_at()` right after `edit_line_point()`;
  `edit_wire_point()` (its own handle test is gone, it calls `wire_handle_at()`);
  `grab_free_wire_vertex()` (its own end test is gone, it calls `wire_end_on()`), and the new
  `press_wire_end()` right after it. If another item changed the end test or the handle test
  inside one of those three functions, its change goes into the helper and the function
  keeps the call: `press_wire_end()` asks the same two helpers, and a test left written out
  in one of the three would let the outline and the press part again.
- `src/draw.c` `draw_hover_shape()`: one new `case` between `INST_PIN` and `WIRE`.
- `src/scheduler.c` `object_descriptor()`: one new `case`, and two comments: the `hover`
  arm's (it stands in `xschem_cmds_h()`) and the one above `object_descriptor()` (git heads
  that hunk with `object_type_from_name()`, the function before it).
- `src/xschem.h`: `WIRE_END 256` after `INST_PIN 128` (a type of `Selected.type`, an
  unsigned short; no other type has that value).
- `tests/headless/test_action_pos_2162.tcl` (row `N2162-H7`) and
  `tests/headless/test_hover_pin_release_2223.tcl` (row `NB2223-H8`): the loop of each walk
  gained the end's rule and a leg of real presses. If another item touched those rows, keep
  both hunks: the rule is the lines about `wire_end#` inside the loop and the loop over
  `endplaces` after it.
- `tests/run_regression.tcl` and `src/startup_quiz_bank.tcl`: one entry in each list, one
  question (`keepboth.py`, then `check_lists.tcl`). The quiz proof quotes
  `static int hover_press_wire_end(const Selected *obj, Selected *esel)`,
  `press_wire_end(&sel, state, intuitive, NULL)`, `case WIRE_END:` and `#define WIRE_END 256`:
  a respelling at the join or the port reddens `test_startup_quiz` and row `C2330-T1`.
- Papers, each an added bullet (keep both sides): `doc/claude/WIRING.md` (in 2.1),
  `doc/claude/specs/pin_selection.md` (in 4.4), `doc/claude/TEST_LESSONS.md` (in section 4).
  The issue file `doc/claude/issues/2330-...md` is new. Since the paper pass (the last
  section of this receipt) two older issue files are in the item's list too:
  `doc/claude/issues/2162-...md` (one sentence in Limits) and `doc/claude/issues/2223-...md`
  (one Limits bullet and Open 1); neither stamp line is touched, and `open=` of 2223 stays 5
  (Open 1 is built in part). `doc/claude/issues/NUMBERING.md` is not edited: it holds neither
  2305 nor 2330.
- For the port: the product change is C alone (four files); a suite of that tree that
  compares `xschem hover` with the object under the press's place at a wire's end needs the
  turn of `N2162-H7`; the suite reads
  `src/callback.c` as text (row `T1`) and `xschem_library/examples/cmos_example.sch`.
- The decisions page (searched read only: every `*.json` of
  `/home/analog/opx_spike/rulings_1915/` for a sentence with `outline` and `wire` or
  `corner`): no look card's step reads an outline on a wire's corner. ONE card's text is made
  false by this part: `small-things-left-as-they-are-each-with-leave-recommended` (in
  `cards.json` and `open14.json`) says "The hover outline: no mark where a press begins a
  wire and takes no pin (at a junction, a connected wire end, a pin with pin selection
  off)". Now there is a mark at a junction and at a connected wire's end; none still at a
  device's pin with no wire and pin selection off (finding F1).

## About my own runs (part 2)

- **Time**: begun 08:08:24 by `date`, the last `date` before the hand-back 09:12:26 (64 minutes). The guard
  (`ok_to_run.sh`) never held a start back: every guard file of my starts is empty (0 s
  waited).
- **Every start of xschem** went through `tests/headless/run_suites.sh` or
  `tests/headless/gated_xschem.sh`, behind the guard, niced, with `env -u DISPLAY
  AUDIT_DISPLAY=private` and `TMPDIR=/home/analog/t15/c`; one process tree at a time (six
  chains, `p2/chain1.sh` to `chain6.sh`, each start after the one before; their outputs
  `p2/logs/chain*.out`). No real pointer, no real key.
- **Builds**: two serial `make -C src` in my copy behind the guard (the second compiled one
  file); two scratch binaries in `p2/build/` for the control. No `make -j`. The full
  regression was not run.
- **No `kill`, `pkill`, `killall`.** No run ended at its `timeout`. No permission check
  refused anything. Two refusals of the tools themselves: an edit of a file not read first
  (read, then edited), and a `sleep` before a command (the wait became a bounded loop on the
  chain's end line, as the refusal's text says).
- **`/tmp/Xschem.log*`**: the newest is `14 15:29:00 /tmp/Xschem.log.5`, as at my start; none
  written, none deleted by me. My starts' session logs were written in my temp folder,
  copied to `p2/logs/session_*.log` and removed there by their full paths.
- **`/tmp/xschem_emergencysave_*`**: 4812 at my start, 4814 at the end. The two new ones
  are `/tmp/xschem_emergencysave_bench_9PvQs4m2pi` (08:21:37, when nothing of mine ran) and
  `/tmp/xschem_emergencysave_bench_b6xX7qdrAs` (08:25:08, while my suite ran on the display
  arm), each holding `undo0`; no start of mine opens a sheet named `bench`, and every start
  of mine ended by itself. Whose they are I cannot tell. None removed.
- **Autosave files** (`*~.sch`, `*~.sym`): none in `/home/analog/g15c`, none in
  `/home/analog/g15base`, at my start and at the end. No probe saved a sheet.
- **My temp folder** `/home/analog/t15/c` is empty at the end.
- **My copy**: nothing committed (head `c6f3e4865`), nothing stashed, reset or checked out.
  I wrote only there, in `/home/analog/gbs15/R15/C/p2/` and in my temp folder.

## Gaps I know of

- **No real pointer and no real key.** Every event was generated (`xschem callback`), on a
  private display under openbox; not the user's X server. How the box LOOKS on the user's own
  screen is a look debt, not recorded by me (the ledger is not in my folders).
- **Not read whole:** `doc/claude/TEST_LESSONS.md` (its headings and the bullets on hover,
  walks, banners, registration) and `doc/claude/specs/pin_selection.md` (its hover lines).
  `doc/claude/WIRING.md` was read whole.
- **Not driven in the user's form, door by door:** a sheet one level down; a second window (a
  second tab only, in the suite, on a fixture); a wire's end inside a graph's box; a bus on a
  real sheet (a fixture's only); the keys one step further on after a click on an end (`u`,
  Delete, `q`); the persistent tool AT REST in the user's form (the Escape key leaves it at
  once there; the rest was reached in the suite through `xschem abort_operation`); a real
  focus change (Alt-Tab, a form closed): generated focus events only (finding F3).
- **The interface with the Cadence-style settings off** was found late (the older row
  `N2162-H7` runs in it): measured on a fixture (`mods.tcl`, rows `N6`, `V8`) and by one walk
  of bandgap (CC0, CC0PC0), not on the other sheets, not at the other variants (fluid editing
  off, pin selection off, no crosshair) and not at 1366x768.
- **The family on `--logdir` and `--nogui` was run whole once**, before three suite files
  were mended (on the display arm again after); on those two arms the three mended suites
  and the fences were run again, the other suites were not. The full regression was not run
  (it is the driver's).
- **The walk two zoom steps out** ended at its time budget on charge_pump on both binaries
  (431 of 492 places). **At 1366x768** only bandgap, three variants.
- **The cost** is told from the time of a generated motion, with a spread between starts
  larger than any difference; no frame rate of an X server was read.
- The unregistered suites of the family were run on the display arm alone.

## Findings

### F1 (medium; older; not built): pin selection off, a device's pin with NO wire on it

The press begins a wire from the pin (`add_wire_from_inst()`) and the outline is on the
device; a click leaves a wire in hand. Measured on both binaries (`mods.tcl`: `outline
instance#0/0 ; after the press: ui=1 ... sel=-`). The same family as this part, another arm
of the press; Open 3 of the issue file. Its sibling, stated since issue 2223: the persistent
tool at rest begins a wire at any place with the outline on the object.

### F2 (medium): a card of the decisions page says a thing this part makes false

`small-things-left-as-they-are-each-with-leave-recommended` (`cards.json`, `open14.json` of
`/home/analog/opx_spike/rulings_1915/`, read only): "The hover outline: no mark where a press
begins a wire and takes no pin (at a junction, a connected wire end, a pin with pin selection
off)". Now there is a mark at a junction and at a connected wire's end; none still at a pin
with no wire and pin selection off (F1). I wrote nothing there.

### F3 (low; older; every kind of outline): after a focus change, a redraw shows no outline until the pointer moves or a key is pressed

`callback()` stores the place of EVERY event as the pointer's, and `draw()` reads the outline
again at the stored place; a focus event carries no place (pixel 0,0). Measured on both
binaries with generated FocusOut and FocusIn at a wire, a corner, a pin and a device
(`mods.tcl`, the `FOCUS` lines: `after a redraw -`). What a REAL focus change hands
`callback()` (the binding goes through `switch_window`) was not read. Not built; row `X6`
was reshaped round it (card 15).

### F4 (low; older): three suites of the family are not green for reasons older than this part

`test_hover_highlight` on `--nogui` (NORESULT; it is registered for the display arm alone),
and the unregistered `test_phase3_mints` (NORESULT) and `test_rotate_stretch_short_0104` (1
FAIL, `rot180-ip (-30,70)`): each the same on the checkpoint's binary.

### F5 (low; older; measured, not followed): the Cadence-style settings off, `persistent_command` off

After a plain click on a corner nothing is in hand and nothing selected, and `last_command`
stays 1 (`mods.tcl`, both binaries: `after the release: ui=0 last_command=1`). Whether
switching `persistent_command` on afterwards finds the tool at rest was not tried.

## What the driver must decide

1. **Cards 1 to 15** above: confirm or turn. The ones a designer would feel: 4 (the box at a
   free end with fluid editing off and at a pin with pin selection off), 7 (Shift and Ctrl
   are not read), 13 (the box where a click leaves nothing, the Cadence-style settings off),
   14 (two older rows turned).
2. **F2**: correct the sentence of the card
   `small-things-left-as-they-are-each-with-leave-recommended` on the decisions page.
3. **F1 / Open 1 to 3 of the issue file**: they stay the user's; Open 3 (the pin's box at a
   device's pin with no wire, pin selection off) is the next arm of the same fault.
4. **The look**: a look debt for the box on the user's own screen (and whether it should
   differ from a pin's box: Open 2).
5. **F3**: an issue of its own, or left (older, every kind of outline).
6. **The join and the port**: the product change is C in four files; three suites changed
   (one new, two rows turned); the Join section names the order `handle_button_press()` must
   keep.

## Paper pass after the second reading of part 2 (rulings 2 to 6 of `rulings15_C2.md`)

Papers, the tip's text and one suite's head comment; no line of C (`git diff --stat -- src/`
reads as before for the four C files; `make -q -C src` rc 0, nothing built). Nothing is
committed (head `c6f3e4865`; 16 status lines: the 14 of part 2 and the two older issue
files). Probes, logs and pictures of this pass: `/home/analog/gbs15/R15/C/p3/`.

**What was changed**

- `doc/claude/issues/2330-...md`, Limits: the bullet on the settings with the Cadence-style
  settings and `persistent_command` off says now that in the stock settings the box stands
  wherever a plain click takes nothing (pin selection is off there too: every corner and T
  and every wire's end on a device's pin), that it is true of a press and a drag there,
  before and now, and that outline and click differ at as many places as they did (ruling
  2; no figure). The bullet on the box that stays is whole (after a press, a click, the
  tool's key, a focus change, until the pointer moves; what takes it away at once; F9). A
  new bullet: `xschem hover` asked before any redraw after a change can name the end of a
  wire that is gone, as it named the wire (F8). Open 3 carries the second reader's counts
  of 15 December 2026 with the sheets they were measured on, and says that no row re-checks
  them (ruling 3). The stamp line is untouched, `open=3`.
- `doc/claude/issues/2162-...md`, Limits: "...the outline is on one of the wires, before the
  round and after (still so: issue 2223, Open 1)" reads "was on one of the wires ... Since
  issue 2330 the outline there is a dashed box on the wires' end".
- `doc/claude/issues/2223-...md`: Open 1 says what is built since issue 2330 (a wire's end)
  and what is not (a device's pin with no wire, pin selection off; the resting tool). One
  more sentence of that file said the same untrue thing and is made true with it: the Limits
  bullet "A press that begins a wire where no pin is taken has no mark of its own". Both
  stamp lines untouched (`tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`).
- The tip `hover-box-on-a-wire-corner` (`src/startup_quiz_bank.tcl`): the question's
  condition is "on a sheet you can edit, ... no pin within reach, none of them selected and
  no wire tool resting armed"; the explanation says where no box is drawn (a pin within
  reach, a selected wire, the tool at rest after a double click, a read-only sheet, a free
  end with fluid editing on) and that a click takes nothing in the stock settings. As the
  bank stores them the question is 236 characters of 240 and the explanation 402 of 420
  (`p3/len.tcl`; row `A9` of `test_startup_quiz` holds the budget). The proof is untouched.
- `tests/headless/test_hover_wire_end_2330.tcl`, head comment: only the arms with a window
  tell a binary built before the change from this one (F6).
- This receipt: `## Join` of part 2 is whole (F7: the three functions that call the two
  helpers, where each new function stands, the two comments of `src/scheduler.c`, the three
  papers, the two older issue files), and the look card below (F5).

**The old words looked for (point 118)**, `/usr/bin/grep -rln` over `src`, `tests`,
`doc/claude` for `still so: issue 2223`, `no mark of its own`, `mark where a press begins a
wire and takes no pin`, `gives up the wire the press began`, `box stays until the pointer
first moves`, `with no pin on the point`, `from the wires' end instead`: no suite holds any
of them. Papers that still hold the older words and are left as the records they are: the
receipts `R12-NB-fix.md`, `R12-N2-fix.md` and `R10-JOIN-JT.md` of this batch (what was true
when they were written). The card of the decisions page named in F2 of part 2 is not mine
to write.

### Look card (typed as the user types it)

**LOOK C-2: the dashed box on a wire's corner** (issue 2330). The look debt is not filed by
me. The start lines, typed at the root of the tree:

```
rm -rf ~/look2330 && mkdir -p ~/look2330 && cp sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch ~/look2330/
./sky130A/run.sh ~/look2330/bandgap.sch --norecent
```

1. Type the two lines. Close the Tip of the day (its button `Close`), then the Library
   Manager (its button `Close`): they lie over the sheet, the Tip of the day over the place
   of step 2. Click an empty place of the sheet (the keyboard is in the Library Manager's
   list after the start) and press `f`.
2. Move the pointer onto the corner of two wires just left of the inverter `x10`, the first
   of the lower row of inverters, below the label `CLK`, until the status line reads `mouse
   = 1020 -680`. SEE: a small dashed box about the corner's point, the box a pin's outline
   is, and no dashes along either wire (before: the dashes ran along one of the two wires).
3. Move the pointer up along the vertical wire to `mouse = 1020 -730`. SEE: the dashes
   along that wire, no box. Further up, at `mouse = 1020 -780`, where the wire of the label
   `CLK` meets it: the box again.
4. Back on the corner (`mouse = 1020 -680`), click. SEE: nothing selected, a new wire in
   hand from the corner that follows the pointer, `DRAW WIRE!` in the status line (the click
   is what it was: the box said so). Press Escape: the wire in hand is gone, and with the
   pointer on the corner the box is back.
5. Click the vertical wire's middle (`mouse = 1020 -730`): that wire is selected. Move the
   pointer onto the corner. SEE: the dashes along the selected wire, no box (a press there
   picks the selected wire up).
6. File > `Quit Xschem`: xschem ends with no question (nothing was changed). In the
   terminal: `rm -rf ~/look2330`.

To judge: whether the box reads as "a press here begins a wire", and whether it should look
different from a pin's box (Open 2 of the issue file).

### The card typed off screen (what I saw)

`p3/look.sh` runs the card's two lines verbatim from the copy's root (`p3/typed/*.run.sh`)
on the copy's binary, in a throwaway HOME that is a copy of the user's settings with no
geometry file and the Tip of the day not switched off, on a private screen with openbox;
`p3/look.tcl` does the steps with Tk's own events on the sheet (a warped pointer, button and
key events through the window's bindings; no real pointer, no real key). Logs
`p3/logs/l768.txt`, `l1080.txt`; pictures `p3/shots/`.

| | 1366x768 | 1920x1080 |
|---|---|---|
| after the start | the main window 1110x713+0+0; the Tip of the day 611x405+250+152 over the sheet and over the corner; the Library Manager 760x460+604+251 over the sheet's right half; the keyboard in the Library Manager's list; no missing symbol (101 instances, 58 wires) | the main window 1110x761+808+0; the Tip of the day 608x405+1060+168 over the corner; the Library Manager 760x460+0+563 beside the main window; the keyboard in the Library Manager's list; no missing symbol |
| step 1 | both go with `Close`; a click at the sheet's top left takes nothing and the keyboard is on the sheet | the same |
| step 2 | after `f` the corner is at 519,412 of the screen, inside the sheet's window; `mouse = 1020 -680`; `xschem hover` names `wire_end`, wire 26, end 2; the picture: a dashed yellow box about the corner, no dashes on a wire (`l768_b_box_crop.png`) | at 1327,459; the same answer and the same picture (`l1080_b_box_crop.png`) |
| step 3 | the wire's middle: `wire`, dashes along the wire; the meeting point at 1020,-780: `wire_end`, the box (`l768_three.png`) | the same answers (pictures not looked at) |
| step 4 | the click: nothing selected, `DRAW WIRE!`, something in hand (read from the log; the picture not looked at); Escape: nothing in hand, 58 wires as before, the outline names the end again | the same answers; the picture: a wire in hand from the corner, right and then down to the pointer (`l1080_e_inhand_x4.png`) |
| step 5 | the wire selected; on the corner the outline is the wire, no box | the same (`l1080_two.png`) |
| step 6 | `Quit Xschem` ends xschem at once, the sheet not modified, no question | the same |

One thing the typing turned: Escape with a wire selected leaves it selected in the user's
settings, so the card ends at the selected wire and does not ask for the box a third time.
Left in the throwaway HOME after each run: `look2330/bandgap.sch` alone, no autosave file.

### Suites after the pass (the copy's binary, `tests/headless/run_suites.sh`, off the user's screen)

| suite | `--nogui` | a private display, 1920x1080, openbox | `--logdir` |
|---|---|---|---|
| `test_startup_quiz` | ALL PASS (795 checks) | ALL PASS (880) | ALL PASS (880) |
| `test_hover_wire_end_2330` | ALL PASS (9); skips: the rows `K`, `V`, `W`, `X` (a window), `L1` (the session log) | ALL PASS (28); skip: `L1` | ALL PASS (29) |
| `test_issue_stamp` | ALL PASS (102) | not run | not run |

Logs `p3/logs/fin_nogui.out`, `fin_display.out`, `fin_logdir.out`; `test_issue_stamp` once
more on `--nogui` after the last reflow of the issue file (`fin_stamp2.out`, the same
verdict). No other suite was run:
no old word of a reworded sentence stands in one.

### About my own runs (the paper pass)

- Seven chains, one process tree at a time, each behind `ok_to_run.sh` (it never waited),
  niced, `env -u DISPLAY AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t15/c`: three starts of
  the look card (`gated_xschem.sh` under `timeout 150`; the first ended at a slip of my probe
  after the Tip of the day was closed and was run again) and four calls of `run_suites.sh`
  (eight suite runs). No run ended at its `timeout`. No `kill`. No permission check
  refused anything. I ran no agent.
- `/tmp/Xschem.log*`: the newest is `14 15:29:00 /tmp/Xschem.log.5`, none written, moved or
  deleted by me; the three session logs of the look runs were written in my temp folder
  and moved to `p3/logs/session_*`. My temp folder is empty at the end.
- `/tmp/xschem_emergencysave_*`: 15 folders are newer than my start (13:14:26), all of
  13:22:11 to 13:22:20, when no start of mine ran, named `blk` (12) and `tb` (3), which no
  start of mine opens; none removed. Autosave files in the copy: none.
- Not done by me: the look debt in the ledger, the card of the decisions page, the full
  regression, the family's other suites.
