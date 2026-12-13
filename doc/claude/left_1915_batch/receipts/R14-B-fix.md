# R14-B: the session log, what a press selects is what a replay selects (issues 2249, 2250; 2251 is part 2's)

Builder's receipt, item B of the third batch of the twelfth round. Copy `/home/analog/g14b`
(a linked worktree at `764c0bf5d`: the round's base plus item WE). The code before:
`/home/analog/g14trunk` at the same commit, built, read only (every "Before" below is its
binary, started as `XSCHEM=/home/analog/g14trunk/src/xschem tests/headless/run_suites.sh ...`
on this copy's suite files). Nothing is committed. Probes, logs and the user-form chain:
`/home/analog/gbs15/R14/B/`.

This file is one receipt for the whole item. **Part 1 (this section, to the end of the file as
it stands now): O16 (issue 2249) and O24 (issue 2250).** Part 2 (D50, issue 2251), the
repair of part 1 by the driver's rulings and issue 2278 are under the heading `## Part 2 and
the repair of part 1` further down; where the two differ, that part is the later state. The
one repair pass after the second reading (rulings T1 to T10) is under `## The repair pass` at
the end, with the `## Join` that is whole for the item; where it differs from part 2, it is
the later state.

# Part 1: the lines of a press (O16, O24)

**C functions changed or added** (for the join of `src/callback.c` with item E):

| name | file | what changed |
|---|---|---|
| `handle_button_press()` | `src/callback.c` | ONE line and its comment, at the press's own `select_object()` call: `select_at_add = no_shift_no_ctrl ? 0 : 1;` (was `(state & ShiftMask) ? 1 : 0`) |
| `launcher_logged()` | `src/callback.c` | NEW, static, between `launcher_off_at_press()` and `handle_button_release()`: notes the one selected object, calls `launcher()` and `launcher_off_at_press()`, and writes `log_one_deselected()` for that object when nothing is selected afterwards on the same window |
| `handle_button_release()` | `src/callback.c` | its two launcher places (`launcher, no intuitive interface` and `launcher, intuitive_interface`) call `launcher_logged(own)` in place of the pair `launcher(); launcher_off_at_press(own);` |
| `view_pick_dist()`, `set_pick_dist()` | `src/findnet.c` | NEW, public (prototypes in `src/xschem.h` after `find_closest_obj()`): the view's pick distance in the sheet's units; a distance given for the next looks, 0 takes it down |
| `pick_dist2()` | `src/findnet.c` | NEW, static: the squared distance the finders compare with |
| `find_closest_wire()`, `find_closest_polygon()`, `find_closest_line()`, `find_closest_arc()`, `find_closest_box()` | `src/findnet.c` | each reads its threshold through `pick_dist2()` (the box finder the linear form): the view's own expression, unchanged, unless a distance was given |
| `select_object()` | `src/select.c` | its one call of `log_action_stash_select_at()` hands in `view_pick_dist()` |
| `log_action_stash_select_at()` | `src/util.c`, `src/util.h` | one more argument, `double pick`; the held line ends with ` -pick <d>` when the place is written as handed in and `pick > 0` (never where the click's place is snapped: the crosshair's form) |
| `xschem_cmds_s()`, the `select_at` arm | `src/scheduler.c` | reads `-pick <d>` (refused when no number above 0, before anything is let go), calls `set_pick_dist(pick)` before its one `select_object()` and `set_pick_dist(0.0)` after it, hands `pick` to the stash; its usage comment |

No Tcl proc of the product changed. No Tcl variable is newly read by C. `launcher()` (actions.c)
and `log_one_deselected()` are called, not changed.

**Other files**: `tests/headless/test_ctrl_press_line_2249.tcl`,
`tests/headless/test_click_line_pick_distance_2250.tcl`, `tests/headless/press_lines_2249.tcl`
(new: the helper both suites source; not a suite), `tests/run_regression.tcl` (both suites in
both lists, before `headless/test_no_untitled_litter`), `tests/headless/test_select_at.tcl` (row
SA8b turned), `tests/headless/test_log_ends_as_session_2241.tcl` (rows RD2241-R1 and RD2241-R3
turned), `src/startup_quiz_bank.tcl` (two questions, topic `What the session log holds`),
`doc/claude/issues/2249-*.md` and `2250-*.md` (new), `doc/claude/issues/2225-*.md` (one Limits
bullet says the thing is built), `doc/claude/specs/select_at.md`, `doc/new_tcl_commands.md`,
`doc/claude/WIRING.md` (one bullet in section 2.1), `doc/claude/TEST_LESSONS.md` (one bullet at
the end of section 1), this receipt.

## Cards

- O16 `session-log-ctrl-with-a-drag-and-ctrl-with-a-click-are-written-as-the-plain-clicks-line`
  -> `build`: built (issue 2249).
- O24 `session-log-with-the-stock-settings-a-click-beside-a-wire-is-not-found-again-in-a-zoomed-view`
  -> `build`: built (issue 2250), for every click's line written at the arrow's place; the
  crosshair's line is left as it was, as the brief orders, and the same fault is measured there
  (finding F2).
- Issue number 2251 is not used by this part (it is part 2's).

## What the user saw, and why (measured FIRST, on the unrepaired build)

**O16.** Both cases of the card hold on Before, two processes (session here, replay in a fresh
xschem without a display), with and without the crosshair:

- R1 clicked, V1 dragged 100 to the left with Ctrl held: the session moves R1 and V1; the log:
  `xschem select_at 199.7850376 -0.1871528745`, `xschem select_at 0.1825485279 -0.1871528745`,
  `xschem move_objects -100 0`; the replay leaves R1 at (200,0) and has V1 alone selected; the
  Delete key then deletes V1 alone (session: both).
- R1 clicked, Ctrl + click on V1: the session ends with nothing selected; the log holds the
  click's line twice; the replay ends with V1 selected, and the Delete key deletes V1.

Why: `handle_button_press()` skips its unselect for Shift and for Ctrl but set `select_at_add`
for Shift only; and the click's release (`handle_button_release()`, the launcher's road) ends in
`launcher()`, which takes the object off the selection and writes nothing.

**The brief's "two rows of `test_cadence_drag` that are red on every build" are not red**: 19 of
19 green on this copy before any change, on the display arm and with `--logdir` (the rows'
instrument was cured by issue 2239 in the second batch). Nothing was there to turn.

**O24.** On Before, on the bench of the suites: `xschem select_at 3 -60` (3 beside the wire above
V1) finds the wire at the view of the whole sheet and nothing zoomed in 7, 10 and 15 steps (row
W2, green on both builds, pins it for a line without the word). A click there and the Delete
key: the two lines given again in fresh xschems zoomed in 7, 10, 15 steps delete nothing.
**One more case, found while building (not on the card):** in a view zoomed in 5 steps a click
at (5,-25), inside V1's box and 7 from the end of the wire above it, takes V1; the same line at
the view of the whole sheet takes the WIRE (probe `probes/probe_limits.tcl`: `in10=inst V1
in5=inst V1 in0=wire out3=wire out6=wire out10=wire`), and the Delete after it deletes the wire
and keeps V1. Not measured on the code before the second batch.

Why: `find_closest_wire()` and its four siblings compare with `CADWIREMINDIST` pixels times the
zoom, and `find_closest_obj()` takes the closest object of all kinds, so the view decides both
whether a wire is found and whether a wire beats a device.

## What is built

1. **A press with Ctrl held writes `add`** (issue 2249). 2. **A click with Ctrl held that ends
with nothing selected writes `xschem select <kind> <n> clear`** for the object it let go
(`launcher_logged()`), at both launcher places of the release. 3. **Every click's line written at
the arrow's place ends with `-pick <d>`**, the view's pick distance in the sheet's units
(issue 2250), and **`xschem select_at x y [add] [nodraw] [-pick <d>]` looks within `<d>`**. The
crosshair's line (the user's settings) is byte for byte what it was. The lines as the product
writes them are quoted in the two issue files (copied from runs).

In the user's form (the start line `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/
tb_bandgap/schematic/tb_bandgap.sch --norecent` from a scratch copy of the workarea, a copy of
the user's settings, a private screen of 1366x768 with openbox; `uf/chain.sh`, record in one
start, replay in a fresh one, then the Delete key in both):

| case | this copy | Before |
|---|---|---|
| x1 clicked, V1 dragged with Ctrl held (crosshair) | lines `xschem select_at 450 -470`, `xschem select_at 250 -290 add`, `xschem move_objects 60 0`; the replay ends as the session; Delete: 24 devices in both | second line without `add`; the replay does NOT end as the session; Delete: session 24, replay 25 |
| x1 clicked, Ctrl + click on V1 (crosshair) | ..., `xschem select_at 250 -290`, `xschem select instance 4 clear`; ends as the session; Delete deletes nothing in both | no last line; the replay ends with V1 selected; Delete: session 26, replay 25 |
| a click 3 beside a wire, Delete; replay zoomed in 10 steps (crosshair) | `xschem select_at 270 -460` (the same bytes on both builds); the wire is deleted in both | the same |
| the same with no crosshair drawn | `xschem select_at 273.1671896 -456.8109975 -pick 16.89828749`; the wire is deleted in the replay | no word; the replay deletes nothing |

## The rows, and how each was seen red

Before = the suite's file of this copy run with the unrepaired binary.

`test_ctrl_press_line_2249` (21 checks with `--logdir`; 5 on the two other arms: K1 to K3, E1,
E2). On Before with `--logdir`: 13 red (P1, P2, P3, P4, P5, P8, P9, L1, L2, L3, L4, X1, X2), 8
green (the controls K1 to K3, P6, P7, X3, and E1, E2). L4 is red on Before for the opposite
reason: it pins a limit this part MADE (finding F1); on Before the replay there ended as the
session.

`test_click_line_pick_distance_2250` (18 checks with `--logdir`; 10 on the two other arms: W1
to W8, E1, E2). On Before: with `--logdir` 12 red (W1, W3, W4, W5, W6, W8, C1, C2, C3, C5, C7,
C8), 6 green (the controls W2, W7, C4, C6, and E1, E2); with `--nogui` 6 red (W1, W3 to W6, W8).
Row C3 first zoomed in 8 steps and was GREEN on Before (at 760x560 the wire was still within
the view's distance); it zooms 12 steps now and is red there (`TEST_LESSONS.md`).

Every row of both suites that reads a replay reads it twice: in this xschem on the bench as
saved, and in a FRESH xschem (another process, `--nogui`, the door's own runner
`replay_action_log_run`), where the keys "one further on" are pressed too: the Delete key (all
rows), `u` and the redo (P1, P3, C1, C2, C5), `m` and a click (P2). Each row reads WHICH devices
and wires went or moved, by name and by place.

## What was run, on which arm, and what it said (the last state)

Each suite once per arm after the last edit of code and suites, one at a time, behind the guard,
`TMPDIR=/home/analog/t14/b`, `env -u DISPLAY AUDIT_DISPLAY=private`. Verdict lines in
`/home/analog/gbs15/R14/B/logs/set_ldF.txt` (+ `set_ld9`, `set_ldG`), `set_ngF.txt`, `set_dpF.txt`
(+ `set_dpG`).

- `--logdir` (27 suites): ALL PASS: `test_ctrl_press_line_2249` (21), `test_click_line_pick_distance_2250`
  (18), `test_log_pickup_and_clicks_2225` (48), `test_log_ends_as_session_2241` (73, which holds
  the rows of issues 2242 to 2246: no suite file is named `_2242` to `_2246`),
  `test_wire_end_click_selects_its_wire_2237` (115), `test_cadence_drag` (19),
  `test_coordlog_precision`, `test_select_at` (15), `test_action_pos_2162` (99),
  `test_hover_pin_release_2223` (43), `test_descend_log_absorb` (23), `test_apply_hilight_log`,
  `test_dblclick_connected_grow` (193), `test_delete_cut_selflog`, `test_descend_goback_selflog`,
  `test_escape_gives_up_a_started_line_2193` (65), `test_move_given_up_at_quit_and_way_up_2113`
  (238), `test_thing_in_hand_given_up_by_u_2117` (36), `test_select_same_net_by_label` (28),
  `test_selflog_grep_guard` (396), `test_block_tab_closes_without_a_word_2077` (23),
  `test_new_tab_door_writes_its_line_2171` (44), `test_no_at_a_save_writes_autosave_2098` (38),
  `test_save_asks_after_another_tabs_save_2096` (84), `test_way_down_busy_other_reason_2172` (32),
  `test_way_down_while_a_point_runs_2103` (16), `test_ase_log_seam_0207` (49); and
  `test_startup_quiz` (822), `test_no_untitled_litter` (29) run again alone after the two reds
  below were cured.
- `--nogui` (22 suites): PASS: the two new suites (5 and 10), 2225 (5), 2241 (10), 2237 (94),
  `test_action_pos_2162` (86), `test_hover_pin_release_2223` (13), `test_pin_at_1724` (97),
  `test_snprintf_fmt_1608` (48), `test_selflog_grep_guard` (392), `test_issue_stamp` (102),
  `test_home_isolation` (123), `test_startup_quiz` (737), `test_ase_saved_results_1705` (85),
  `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31), `test_fluid_capture_1817`,
  `test_suite_watchdog_1403` (40), `test_no_untitled_litter` (28); `test_cadence_drag` and
  `test_select_at` skip themselves (they need a display); `test_coordlog_precision`: NORESULT
  (finding F3; the same on Before).
- the display (14 suites, and `test_graph_box_zoom_xy`): PASS: the two new suites (5 and 10), 2225 (5), 2241 (10), 2237 (100),
  `test_cadence_drag` (19), `test_select_at` (15), `test_action_pos_2162` (97),
  `test_hover_pin_release_2223` (41), `test_startup_quiz` (822), `test_issue_stamp` (102),
  `test_home_isolation` (123), `test_no_untitled_litter` (29), `test_graph_box_zoom_xy` (10);
  `test_coordlog_precision`: NORESULT (F3).
- The `skip:` lines of my two suites: on `--nogui` and on the display without the log,
  `B2249-P B2249-L B2249-X rows` and `B2250-C rows` (they run with `--logdir`: run, above);
  with `--logdir` none (row C3 needs a display and `--logdir` has one).

Reds I made on the way and cured: `test_select_at` SA8b and `test_log_ends_as_session_2241`
RD2241-R1, RD2241-R3 quoted a click's line ending in `add` (turned: the pattern goes on with
` -pick *`); `test_startup_quiz` A9 (my explanation was 548 characters, the budget is 420: cut
to 392); `test_no_untitled_litter` X2217-Q2 twice, each time behind `test_coordlog_precision`
(F3; the file removed, the suite green alone on all three arms).

Not mine, red on both builds: `test_rdw_window_1245` with `--logdir`: K7, K8, HT5 (3 of 274;
finding F4). The full regression was not run (the driver's).

## The states beside the item, and what each did

Measured with `probes/probe_ctrl_wire.tcl` (session, replay here, replay in a fresh xschem, the
Delete key in both); `same` = both replays ended as the session and the Delete took the same
objects:

- Ctrl + click ON a wire, with R1 selected and with nothing selected: nothing selected at the
  end; last line `xschem select wire 0 clear`; same (row P8).
- Ctrl + drag of a wire with R1 selected: the wire went 40, R1 and the wire selected; same (P9).
- Ctrl + press on the END of a wire (a wire begins there) and on a label's pin: `xschem
  unselect_all` as issue 2242 built it; same.
- The crosshair's form of the two wire cases: same.
- The other profile (no Cadence keys): Ctrl + click on a wire with R1 selected: both selected,
  same; Ctrl + click with nothing selected: nothing selected, same (L3); **Ctrl + DRAG begun on
  a device: NOT the same** (F1, row L4).
- Shift + drag of a device with R1 selected (a copy): same (P7 holds a Shift row).
- A launcher with a `tclcommand`: the command ran once in the session; three lines; row L1.
- A read-only sheet, the Cadence profile (`probes/probe_states.tcl`, without a display, the
  boxes stubbed, both builds): R1 clicked, Ctrl + click on V1: both selected (no drag is armed
  there, no launcher runs); same (Before: not the same, the replay had V1 alone). Nothing
  selected, Ctrl + click on V1: V1 selected; same on both builds. **R1 clicked, a drag begun on
  V1 with Ctrl held: a selection rectangle there too; NOT the same** (F1; Before: the same).
- A pin selected before (pin selection on; a click on R1's lower pin): Ctrl + click on V1:
  nothing selected, the lines `xschem select pin 7 1`, the press's, the click's, `xschem select
  instance 0 clear`; same (Before: not the same). Ctrl + drag of V1: V1 and the pin selected;
  same (Before: not the same).
- Not driven: two tabs or a detached window; a locked object; the key `q` and its form after
  the gesture (the selection read before it is the session's in every row, by name).

## What changed that nobody asked for

- With no crosshair, EVERY click's line in the Command window and the log is longer by
  ` -pick <d>` (devices too): confirm card C4.
- A Ctrl press with nothing selected writes `add` (C1).
- One more line shows in the Command window after a Ctrl click that ends with nothing selected:
  `xschem select <kind> <n> clear`.
- `xschem select_at` raises on a `-pick` that is no distance (C7); every other spelling of the
  command is as it was (an unknown word is still ignored).
- The other profile's Ctrl + drag begun on an object replays to another selection than Before
  (F1).

## Files changed (`git status --short`)

    M doc/claude/TEST_LESSONS.md
    M doc/claude/WIRING.md
    M doc/claude/issues/2225-the-session-log-writes-a-move-with-its-wires-and-four-kinds-of-click-write-their-line.md
    M doc/claude/specs/select_at.md
    M doc/new_tcl_commands.md
    M src/callback.c
    M src/findnet.c
    M src/scheduler.c
    M src/select.c
    M src/startup_quiz_bank.tcl
    M src/util.c
    M src/util.h
    M src/xschem.h
    M tests/headless/test_log_ends_as_session_2241.tcl
    M tests/headless/test_select_at.tcl
    M tests/run_regression.tcl
    ?? doc/claude/issues/2249-the-session-log-writes-a-press-with-ctrl-as-what-it-did.md
    ?? doc/claude/issues/2250-the-line-of-a-click-carries-the-pick-distance-of-its-view.md
    ?? doc/claude/left_1915_batch/receipts/R14-B-fix.md
    ?? tests/headless/press_lines_2249.tcl
    ?? tests/headless/test_click_line_pick_distance_2250.tcl
    ?? tests/headless/test_ctrl_press_line_2249.tcl

## Join

**Superseded: the `## Join` under `## Part 2 and the repair of part 1` below is whole for both
parts (the first grep of this one no longer holds: ruling R1 changed that line).**

- **`src/callback.c` with item E** (E owns `handle_key_press()`, `abort_operation()`,
  `check_menu_start_commands()`, `toggle_stretch_cmd()`, the text's branch of
  `end_move_copy_logged()`; none is touched here). My three hunks are far apart; after the
  merge these must each answer the figure given:
  `/usr/bin/grep -c 'select_at_add = no_shift_no_ctrl ? 0 : 1;' src/callback.c` -> 1;
  `/usr/bin/grep -c 'launcher_logged(own);' src/callback.c` -> 2, the first under the comment
  `/* launcher, no intuitive interface */`, the second under `/* launcher, intuitive_interface,
  only if no movement has been done */`; `/usr/bin/grep -c 'launcher_off_at_press(own);'
  src/callback.c` -> 1 (inside `launcher_logged()`), and `static void launcher_logged(` stands
  after `launcher_off_at_press()` and before `handle_button_release()`.
- **`src/scheduler.c`**: `test_selflog_grep_guard` wants the name `log_action_stash_select_at`
  exactly ONCE in the file: my comments there do not spell it. A join that adds a caller, or a
  comment naming it, turns that row.
- **`src/util.c`**: `test_snprintf_fmt_1608` compiles it alone against stubs; the new argument
  needs no stub (no new call across files).
- **Part 2 of this item (D50)**: row B2249-L4 pins the state its rectangle line must change (the
  other profile, R1 clicked, a drag begun on V1 with Ctrl held: the session ends with V1 alone);
  when the rectangle writes its line the row's last two fields become `{{inst V1}} {{inst V1}}`
  and its name and the Limits bullet of issue 2249 are turned. The same gesture on a read-only
  sheet in the Cadence profile (`probes/probe_states.tcl`, `rodrag`) wants a row there. A command that selects by an
  area may want the same `set_pick_dist()` word if it ever looks by a place; `select_inside`
  does not (it takes what lies inside).
- **Item C (the replay)**: nothing of `replay_*` is touched; both suites call
  `replay_action_log` and `replay_action_log_run` as they are.
- **The quiz bank**: two entries after `descend-line-names-view-and-copy`, ids
  `ctrl-press-line-takes-beside` and `click-line-carries-pick-distance`; the topic `What the
  session log holds` then holds five (cap six): one more item adding there fills it.
- **Look LC (O15)**: issue 2249's Limits and rows K3 and P5 say what a Ctrl click on one of
  several selected objects does today; if LC's look ends in a change of that click, P5 and K3
  turn with it.

## Decisions that are the user's

Open cards (two sensible behaviours a designer notices; the narrower or the ordered one built):

- **O-B1 (issue 2250, Open 1; finding F2).** The crosshair's click line carries no distance
  (ordered by the brief: byte for byte). Measured: the same fault is there. Options: leave
  (built); or the word on that line too.
- **O-B2 (issue 2249, Open 2).** The new line of a Ctrl click's deselect beside the kept
  question of issue 1620: written by the gesture; nothing of 1620 is decided.

Confirm cards (choices I had to make to build at all; one line each, COMMON point 115):

- **C1** asked: the Ctrl press's line; chose: `add` whenever the press lets nothing go, also
  with nothing selected; other: only when something was selected.
- **C2** asked: the line of the object a Ctrl click lets go; chose: `xschem select <kind> <n>
  clear`, the line of issue 2225's clicks; other: `xschem unselect_all`.
- **C3** asked: how the line carries the distance; chose: `-pick <d>` last on the line, the
  view's whole pick distance in sheet units, `%.10g`; other: a bare number, or the click's own
  distance from its object.
- **C4** asked: which lines carry it; chose: every click's line written at the arrow's place,
  also where a device or a text was found (measured: a device beside a wire's end replayed as
  the wire); other: only a wire, a line, an arc, a polygon, a rectangle's border.
- **C5** asked: a `-pick` that is no distance; chose: refused with one sentence, nothing let
  go; other: ignored, as an older xschem ignores the word.
- **C6** asked: the command's own line; chose: the distance as given, none when none was given
  (a typed line is what was typed); other: the view's distance added to every command's line.
- **C7** asked: the stock profile's Ctrl + drag begun on an object (F1); chose: pinned as a
  limit (row L4), the press's line left true to the press; other: no `add` in that profile.
- **C8** rows of older suites turned to the new line: SA8b, RD2241-R1, RD2241-R3.

Every new line that shows in the Command window (ruling 7 of the plan): `xschem select <kind>
<n> clear` after a Ctrl click that ends with nothing selected. Lines that existed and gained a
word: a Ctrl press's `xschem select_at ... add`; with no crosshair every click's `xschem
select_at ... -pick <d>`.

## COMMON.md point 76: what was searched before a choice was built

`/usr/bin/grep -rlE "THE RULING IS STILL THE USER'S|leave .* for me" doc/claude/issues` (20
files: none about a click's line, a launcher or a pick distance); `/usr/bin/grep -rliE
'launcher|pick distance|CADWIREMINDIST|ctrl.?click|ctrl \+ click' doc/claude/issues` (read the
titles; 2162 and 2223 are built items, none open on this); `tests/headless/owed.sh show` (read
only): the one entry on this ground is `rule 1620` ("logging unselect_all makes the CIW noisier
... keep for replay fidelity, or suppress for internal callers?"). Nothing of it is built or
decided: no `unselect_all()` caller gained or lost a line; the new line is the gesture's own
`xschem select ... clear` (card O-B2).

## Gaps I know of

- The key `q` and its form answered `OK` after each gesture was not pressed (the Delete key,
  `u`, the redo and `m` were, in two processes).
- Two tabs, a detached window, a locked object: not driven (read: the launcher places test
  `xctx == own`).
- An arc and a polygon under `-pick`: read (`find_closest_arc()`, `find_closest_polygon()` read
  the same threshold), not driven; a line and a rectangle's border are (row W8).
- The text finder's box follows the font: read, not measured (issue 2250, Limits).
- The device-beside-a-wire case was not measured on the code before the SECOND batch.
- No look card was written for the user's own screen; the user-form chain (`uf/`) is the
  rehearsal, off screen.

## Findings

### F1 MEDIUM, made by this part, ends with part 2: the other profile's Ctrl + drag begun on an object

In the profile without the Cadence keys a drag is a selection rectangle, whatever it begins on.
R1 clicked, a drag begun on V1 with Ctrl held: the press takes V1 beside R1 (its line now ends
with `add`), the rectangle lets both go and takes V1, and writes no line (D50's ground). The
session ends with V1 alone; the replay now ends with R1 AND V1, and a Delete after it deletes
both. On Before the press's plain line gave V1 alone, as the session, by accident. Row
B2249-L4 pins it; issue 2249's Limits says it. The same on a read-only sheet in the Cadence
profile, measured (no drag of an object is armed there, so the drag is a rectangle):
`probes/probe_states.tcl`, case `rodrag`, both builds. Cure: part 2's rectangle line (in
place of the selection). See it: `probes/probe_ctrl_wire.tcl`, case `sdrag`.

### F2 MEDIUM, older, the user's settings: the crosshair's line has the same fault

With the crosshair standing for the pointer, in a view zoomed out 3 steps, a click whose snap
point (10,-60) lies 10 beside the wire takes the wire and Delete deletes it; the line is
`xschem select_at 10 -60`; given again at the view of the whole sheet and in a fresh xschem
zoomed in 10 steps it finds nothing and Delete deletes nothing (`probes/probe_limits.tcl`,
`PROBE-A`). Not built: the brief orders that line byte for byte. Card O-B1.

### F3 LOW, beside (another item's card, O41): `test_coordlog_precision`

Run with `--logdir` it passes and leaves `xschem_library/examples/nand2~.sch` in the tree (it
rotates a device of the tree's own cell with the autosave on and ends unsaved); the next run of
`test_no_untitled_litter` is red on X2217-Q2. Without the log it dies at its first read of the
log (`NORESULT`, both builds). I removed the file after each of my three `--logdir` runs of it.

### F4 LOW, beside: `test_rdw_window_1245` with `--logdir`

K7, K8 and HT5 red on both builds (3 of 274). Not registered today (item J registers it).

### F5 LOW, older: a launcher's own command is not in the log

Row L1: the command ran once in the session; the log holds the click's three lines; a replay
does not run it. Issue 2249, Limits.

## What the driver must decide

1. F1: whether part 1 may land before part 2 (the corner is wrong in between), or the two land
   together.
2. F2 / O-B1: the crosshair's line stays as it is, or a card for the user.
3. C4: every stock click's line carries the word (built), or only wire-like finds.

## About my own runs

- Every start went through `sh /home/analog/gbs15/R14/ok_to_run.sh && nice -n 15 ionice -c 3 ...`,
  one process tree at a time, `TMPDIR=/home/analog/t14/b`, never on the user's screen. One set
  of suites was moved to the background by the harness after 180 s; I waited for it with a
  bounded loop and started nothing beside it. No `kill`, no timeout met, no start stood at a box.
- The guard waited twice: 60 s and 180 s (the load).
- Autosave files in the copy (`find /home/analog/g14b -name '*~.sch' -o -name '*~.sym'`, without
  `tests/headless/.scratch`): 0 at my start, 0 at my end. `xschem_library/examples/nand2~.sch`
  was made three times by `test_coordlog_precision` (F3) and removed each time by its full path.
- `/tmp/Xschem.log*`: the newest is of 12 December 14:56:35 before my first start and after my
  last: no start of mine wrote there. `/home/analog/t14/b` is empty.
- **One probe of mine stood at a box.** The first cut of `probes/probe_states.tcl` pressed the
  Delete key on a read-only sheet on the private display; the product's read-only box came up
  and nobody answered it. It stood 200 s of its `timeout 400`; I ended my own background task
  with the harness's TaskStop (task id `b6hhwg8ne`; no `kill`), and its whole tree was gone
  (checked with `ps`, read only). It left `/home/analog/t14/b/xvfb-run.Fszl88` and, in the
  copy, `tests/headless/.scratch/_probe_states_2249_1522647` and `_suitecwd_1522543`: I
  removed the three by their full paths. No emergency-save folder of that moment is in `/tmp`.
  The probe was run again without a display and with the boxes stubbed (150 s bound).
- `/tmp/xschem_emergencysave_*`: one whole run of my suite left none (counted before and after:
  15871 `..._tb_*` both times); I removed none.
- The user-form chain copies `sky130A` and the prepared settings into
  `/home/analog/gbs15/R14/B/uf/home.rp` and removes it at each end; the bench file's md5 after
  each start is the tree's.
- Three builds (`make -C src`, serial), each after a change of a header or a C file.

## Time

Begun 23:32:18 on 12 December (`date`, MST); the last probe ended 00:28:18 on 13 December; the
last run after the last edit of a paper ended 00:34:01: the two suites on the three arms (21
and 18 with `--logdir`, 5 and 10 on `--nogui` and on the display), `test_issue_stamp` (102),
`test_home_isolation` (123), `test_startup_quiz` (737) on `--nogui`, `test_no_untitled_litter`
(29) on the display: ALL PASS (`logs/set_endL.txt`, `set_endN.txt`, `set_endD.txt`). About 62
minutes of the 130. Waited at the guard: 240 s in all (60 s and 180 s, the load); at my own
stood probe: about 3 minutes.


## Part 2 and the repair of part 1

Everything below this heading is the second builder's: the repair of part 1 by the driver's
rulings R1 to R5 (`/home/analog/gbs15/R14/rulings14_B1.md`, on the reader's report
`/home/analog/gbs15/driver/verify14_B1.md`), part 2 (D50, issue 2251) and the extra piece the
driver added (issue 2278, the user's answer K1 on issue 1620). The headings of part 1 repeat
here with part 2's content; the `## Join` below is whole for BOTH parts and takes the place of
part 1's. Same copy (`/home/analog/g14b`, a linked worktree at `764c0bf5d`), nothing committed.
The code before the item: `/home/analog/g14wb` (`764c0bf5d`, built, read only); every "Before"
below is its binary on this copy's suite files
(`XSCHEM=/home/analog/g14wb/src/xschem tests/headless/run_suites.sh ...`). Probes, logs and
the user-form chain of this part: `/home/analog/gbs15/R14/B/p2/`.

**C functions and Tcl procs changed or added by this part** (for the join):

| name | file | what changed |
|---|---|---|
| `handle_button_press()` | `src/callback.c` | R1: the press's own `select_object()` call sets `select_at_add = had_sel;` where `had_sel` is read, only with Shift or Ctrl held, from the marks (`sel_marks_walk(4, ...)`) or `pin_sel_active` (part 1: `no_shift_no_ctrl ? 0 : 1`). One more line: `rect_line_drop();` behind `drag_sel_free();` at the head of a Button1 press |
| `handle_motion_notify()` | `src/callback.c` | `rect_line_begin();` in front of each of its three `select_rect(stretch, START, ...)` calls (the plain rectangle, the unselect area, the Shift rectangle) |
| `handle_button_release()` | `src/callback.c` | in the `STARTSELECT` block: notes `xctx->nl_probe` before the END, whether an END ran and with which `stretch`; after the block's own `rebuild_selected_array()` calls `rect_line_end(ended_stretch)` when an END ran and the band was no pick mode's |
| `rect_line_drop()`, `rect_line_begin()`, `log_one_selected()`, `rect_line_differs()`, `rect_line_say()`, `rect_line_take()`, `rect_line_end()`, `rect_line_given_up()` | `src/callback.c` | NEW, static, with five static variables (`rect_base` and its fellows), between `log_selection_given_back()` and `net_hilight_click_logged()`'s comment: the rectangle's line and its proof |
| `escape_terminal()` | `src/callback.c` | reads, before `escape_do()`, whether something is selected (only with the log on and nothing in hand, no move, no copy) and whether a rectangle of the hand is under way; after it, a rectangle given up writes what it changed (`rect_line_given_up()`), and Escape that let the selection go writes `xschem unselect_all`. `escape_do()` and `abort_operation()` are called, not changed |
| `sel_marks_walk()` | `src/select.c` (prototype in `src/xschem.h`) | NEW, public, in front of `unselect_all()`: the marks of the selection as one row (count, save, put back, report what differs, count the marked without touching anything) |
| `log_action_on()` | `src/util.c`, `src/util.h` | NEW, public: 1 when a line would be written now |
| `log_action_stash_select_at()` | `src/util.c` | R3: the word ` -pick <d>` is written whenever `pick > 0`, also where the click's place is snapped (part 1: `else if`) |
| `xschem_cmds_s()`, the `select_inside` arm | `src/scheduler.c` | reads the words `replace`, `touch`, `stretch`, `nostretch` behind the four figures (the `0` as before); makes the list of what is selected anew when a word is given |
| `xschem_cmds_u()`, the `unselect_all` arm | `src/scheduler.c` | issue 2278: asks `info level`; a call from inside a proc writes its line with `log_action_noecho()` (the file alone), the command at the top level with `log_action()` as before |
| `hi_descend_current` | `src/xschem.tcl` | issue 2278: reads `xschem get semaphore` first; in a busy window the pair `xschem unselect_all` + `xschem select instance $instname fast` is not carried out |

Part 1's table named the dispatcher function `xschem()`; the function that holds the
`select_at` arm is `xschem_cmds_s()` (reader's F5). No other Tcl proc of the product changed.
One Tcl variable is newly read by C in a new place: `select_touch` (`rect_line_end()`, as
`select_rect()` reads it). `abort_operation()`, `escape_do()`, `select_rect()`,
`select_inside()`, `select_touch()`, `unselect_all()` are called, not changed.

## What R1 to R5 of the rulings became

- **R1 (built).** The word `add` is written on a Ctrl press's line and on a Shift press's line
  only when something was selected at that press (an object or a pin). With nothing selected
  the press took the one object and its line is the plain one. An older log that holds `add`
  on such a line replays as it did (row R7). Rows R1 to R7 of
  `tests/headless/test_ctrl_press_line_2249.tcl`: the reader's seven failing cases, its eight
  controls, the two Shift cases, each ended in a fresh xschem as the session. Rows P4, P6, L1
  and L3 read a first line without the word. On Before R1 to R4 and R6 are red; R5 and R7
  are controls.
- **R2 (built).** Part 2 writes a line for every let-go: the rectangle that takes nothing
  (Ctrl held on the empty sheet), the Alt rectangle, the read-only sheet, one level down in a
  block, Escape with `escape_deselects` on. Row B2249-L4 is turned (the session and both
  replays end with V1 alone). The six states of the reader's hazard probe (`dragobj`, `rodrag`,
  `blkdrag`, `shrectcd`, `rtakescd`, `undocd`) end as the session in the three profiles (rows
  FU, FC, FS of `tests/headless/test_rectangle_line_2251.tcl`: 18 of 18; on Before 2 of 12 in
  the two Cadence profiles).
- **R3 (built; a decision the user can overrule: card O-B1 below).** Every click's line ends
  with ` -pick <d>`, the crosshair's too. Rows C4 (turned), C9, C10 (the reader's 240 replays)
  and C11 (every snap point of a bench at three views, each line given again at eight) of
  `tests/headless/test_click_line_pick_distance_2250.tcl`: C10: 240 replays, none ends with
  another selection than its click (on Before 18 do, the reader's 18); C11: more than 800
  lines, each given again at eight views: none finds another object (on Before 2,172 replays
  lose theirs); the one kind still lost is a click on the edge of a text's box (finding F2).
  The reader's bench of 3,207 lines is not copied: row C11 is its like on the suites' bench.
- **R4 (papers).** F4: issue 2249's Open 1 said a thing that was not so; the file's `What it
  does now`, `Limits` and `Open` are written anew for the rule of R1. F5: the function is
  `xschem_cmds_s()` (said above). F6: the first tip said a thing true with the Cadence keys
  only; it now begins `With the Cadence keys` and its proof reads the new literal. F7: issue
  2250's Limits say what C5 and C6 do at the edges, as the reader measured (a distance above 0
  too small to reach anything is taken and lets the selection go; the distance is the NUMBER
  as read, not the typed bytes: `-pick 0x10` is written `-pick 16`, so part 1's card C6 "as
  given" means the number; `-PICK` is an unknown word; a replay stops at a line whose word is
  no distance). F8: not this item's rows (finding F4 below). F9: the rows the reader missed
  are there now: a let-go without a line before a Ctrl press (R1), a Ctrl drag of a text
  (R1), one level down in a block (L15, `blkdrag`), a read-only sheet (L14, `rodrag`). No look
  card: nothing that is drawn changed but the lines in the Command window's pane; the
  user-form rehearsal is the check in the user's form.
- **R5 (kept).** The autosave file under `xschem_libs_newsym/SANDBOX/` was not touched and is
  not added.

## What is built

**Issue 2251 (D50): a selection rectangle writes its line.** At the release of a rectangle of
the hand that took or let go something, one line:
`xschem select_inside <x1> <y1> <x2> <y2> [replace] [touch | stretch | nostretch]`, or
`xschem select_inside <x1> <y1> <x2> <y2> 0 [touch]` for the rectangle that unselects (Alt
held). `xschem select_inside` gained the words (it was the four figures and `0`). The line is
proved before it is written: the marks of the selection are saved when the rectangle begins,
and at the release the command of the line is carried out on those marks with the figures as
the line prints them and compared with what the session has; the session's marks are put back.
Where the command alone does not give the session's end (dragged out and back with
`incremental_select`; a Shift rectangle begun on an object) the line is followed by one
`xschem select <kind> <n> [clear]` for each object that differs. A rectangle that changed
nothing writes nothing. A rectangle given up by Escape writes what it changed until then.
The band of a pick mode writes nothing (it selects nothing).

**Escape that lets the selection go** (`escape_deselects` on, nothing in hand) writes
`xschem unselect_all`, after the abort and only when something was selected and nothing is.

**Issue 2278 (the user's answer on issue 1620, point 2).** The line `xschem unselect_all` is
written into the file for every caller, with the same bytes as before. It is shown in the
Command window only when the command was given at the top level (`info level` is 0: typed in
the Command window or in Tools > `Execute TCL command`, bound to a key or a menu entry, read
by `source`); a call from inside a Tcl proc goes to the file alone (`log_action_noecho()`).

The callers, MEASURED by a grep of `src/*.tcl` (issue 1620 said "about ten"; there are
sixteen places: fifteen procs and one menu entry) and pinned by rows T1 to T3 of
`tests/headless/test_own_deselect_line_2278.tcl`; "now" is after this change:

| caller | what it is | its line now | row |
|---|---|---|---|
| `descend_hierarchy` | the way to a path | file only | C1 |
| `chksave::show` | Check and Save: select what a finding points at | file only | C2 |
| `addpin::cycle_type` | a pin's type cycled with no pin to cycle | file only | C3 |
| `hi_descend_current` | the Descend form's `OK` | file only; in a busy window no line and nothing let go | C4, R1, D1 |
| `traversal_body` | the hierarchy walk's window (`traversal`) | file only | C6 |
| `reroute_net` | labels a net anew | none on the two roads driven: its walk leaves the sheet first, so its own call meets nothing selected | C7 |
| `slickprop::restore_selection` | the property form puts a selection back | file only (its `xschem select instance <name>` lines shown as before) | C8 |
| `op_annot::_descend_to` | the operating-point walk's way down | file only | C9 |
| `wviewer::hier_stay` | the waveform viewer's walk ending on a device | file only | C10 |
| `open_sub_schematic`, `hi_descend_newwin` | a block into a new tab or window | file only | the file's lines: rows L of `test_new_tab_door_writes_its_line_2171` (green before and after); the rule: M1 |
| `op_annot::save_cards`, `ase::hier_redescend` | the operating-point cards; ASE-L's trip back down | no line at all, before and after: the call stands inside `xschem log_action -suppress push` | T3 |
| `ase::ui::var_find_walk`, `ase::ui::var_find_goto` | ASE-L's Find of a variable's use | file only by the rule; not driven | T1, M1 |
| the menu entry Highlight > `Compare schematics` | a script at the top level in `build_widgets` | shown, as before (card O-B4) | C5 |

For each of the eight callers that write the line and are driven (C1 to C4, C6, C8 to C10)
the row lists the file's lines, and on the build before the row differs in ONE field: what
the Command window was told (1 for 0). No new word is in the file. A replay of a session
that went down through the Descend form ends where the session ended (row R1).

Shown as now (point 2 of the extra piece): the line of a press or a click on the sheet
(`log_selection_let_go()`, callback.c: the press on the empty sheet, on a pin, on a wire's
end), Escape's line and a rectangle's lines (issue 2251), the typed command (row M5 in the Command
window; row M6 in Tools > `Execute TCL command`, green on the build before too), a
replayed line (the replay keeps lines out of the log and shows what it showed). **A key or a
menu entry whose own purpose is to deselect: none found in the tree** (searched: the menus
of `build_widgets`, `src/action_registry.tcl`, the key cases of `handle_key_press()`); a key
a user binds to `xschem unselect_all`, as the note of the setting `escape_deselects` in
`src/xschem.tcl` tells them to, runs at the top level and is shown (row M4). One C function
writes the line itself, not through the command (`descend_stay_log_selection()`, actions.c,
with the select line of the block behind it: left shown, card C20).

**The Descend form's `OK` in a busy window**, measured first on the build before (row D1
there: R1 and x1 selected, another command waiting in the window, `OK` pressed twice): the
way down is refused both times (0, still on the bench), R1 is let go at the first press (x1
alone stays selected), and the log gains `xschem unselect_all`. Built: `hi_descend_current`
reads `xschem get semaphore` first and, in a busy window, leaves the selection alone; the
refusal and its sentence are the engine's, unchanged. After: R1 and x1 stay selected at both
presses and the log holds no such line (row D1); in a window that is not busy the `OK` goes
down as before (row D2). Not built: issue 1620's points 1, 3 and 4.

**The papers.** Issues 2249 and 2250 written anew where the rulings changed them; issue 2251
(new); issue 2278 (new); issue 1620: point 2 carries the answer with its date and the user's
words, its stamp says `open=3`; `doc/claude/specs/select_at.md`, `doc/new_tcl_commands.md`
(the row of `select_inside`), `doc/claude/WIRING.md`, `doc/claude/TEST_LESSONS.md`; the tip of
the day: part 1's two questions turned, three new ones under the topic `Session log:
selections`.

## The rows, and how each was seen red

Before = `/home/analog/g14wb/src/xschem` (the code before the item) on this copy's suite
files, `--logdir`; verdicts in `/home/analog/gbs15/R14/B/p2/logs/set_bf.txt`, the suites'
lines in `logs/bf_<suite>.log`.

- `test_ctrl_press_line_2249` (28 rows after): **19 FAILED, 9 passed on Before**: P1 to P5,
  P8, P9, L1 to L4, X1 to X3, R1 to R4, R6. Rows R1 and R4 (the reader's seven cases and the
  two Shift cases) are red on PART 1's build for the reason of the ruling (the word `add`
  with nothing selected): the reader's logs `/home/analog/gbs15/R14/Bv/logs/p1_A_*` and
  `p7_A.out` are that red-before; on Before they are red too (no line of a let-go at all). R5
  and R7 are controls (green on both).
- `test_click_line_pick_distance_2250` (21 after): **16 FAILED, 5 passed on Before**. Of the
  rows of R3: C10 on Before: 240 replays, 18 end with another selection than the click (the
  reader's 18: beside a wire's middle and beside its free end, made at three views, each lost
  zoomed in 3, 5 and 10 steps); C11 on Before: 2,172 replays lose their object; C9 red; C4
  red (no word).
- `test_rectangle_line_2251` (39 after; the run on Before had 38, before row L22 was added):
  **29 FAILED, 9 passed on Before** (`set_bf5.txt`): K2, K4, K5 (the words), L1 to L8, L10
  to L19, L21, FU, FC, E1, E3, E4. Green on Before: the
  controls K1, K3, K6, L9, L20, E2, and FS (the stock profile's six states end as the session
  on Before, where no press wrote `add`: F1 of part 1 was made by part 1 and ends here). FU
  and FC on Before: `rodrag` alone ended as the session.
- `test_own_deselect_line_2278` (24 after): **11 FAILED, 13 passed on Before**
  (`set_bf6.txt`): D1 (the busy window: R1 let go, the line written), M1, M2 (shown from a
  proc), C1 to C4, C6, C8, C9, C10 (eight callers driven: on Before each row differs from
  After in ONE field, what the Command window was told, 1 for 0; the file's lines are the
  same in both). Green on Before: T1 to T3 (the callers by name), D2, M3 to M6, C5 (the menu
  entry, shown on both), C7 (`reroute_net`: no line on either), R1 (the replay: the file's
  bytes did not change).

Rows whose expected value I had guessed and corrected at their first run, from the line the
run printed (not from a second guess): the order of names in K2, L1 to L3, L14 (`V1 l1 l2`);
K5 moved to the stock profile (with the Cadence keys a stretched end makes a jog); L12 reads
"the wires are not what they were" (under fluid editing the end pushed down into the device
was held); L13 lost its Delete key (finding F1); M5 reads the typed line as the pane shows it
(`> xschem unselect_all`); C5 puts the pointer on its object before it zooms; C11's count;
C7 of the suite of issue 2278 (the road on which `reroute_net`'s own call lets something go
was not found: the row pins what was measured).

## What was run, on which arm, and what it said (the last state)

Each suite once per arm after the last edit of the code, one at a time, behind the guard,
`TMPDIR=/home/analog/t14/b2`, `env -u DISPLAY AUDIT_DISPLAY=private`, through
`tests/headless/run_suites.sh`. Verdict lines in `/home/analog/gbs15/R14/B/p2/logs/`:
`set_fL.txt`, `set_fL2.txt`, `set_c1.txt` to `set_c3.txt` (`--logdir`), `set_n1.txt`
(`--nogui`), `set_fD.txt` (the display). The regression starts a registered suite twice:
without a display and without the log (the arm `--nogui`), and on the display with the log
(the arm `--logdir`); both are among the three.

- **The four suites of the item**: `--logdir`: `test_ctrl_press_line_2249` 28,
  `test_click_line_pick_distance_2250` 21, `test_rectangle_line_2251` 39,
  `test_own_deselect_line_2278` 24: ALL PASS, no `skip:` line (`set_fL.txt`, and for the two
  suites that gained rows after it `set_h1.txt` and `set_k1.txt`). `--nogui`: 5, 10, 8, 7:
  ALL PASS, one `skip:` line each (the rows that read the session log run with `--logdir`).
  The display (no log): 5, 10, 8, 7, the same `skip:` lines (`set_h2.txt`, `set_h3.txt`,
  `set_k2.txt`, `set_k3.txt` for the two).
- **`--logdir`, the family and the fences (69 more suites)**: ALL PASS but the three named
  below: `test_log_ends_as_session_2241` 73, `test_log_pickup_and_clicks_2225` 48,
  `test_select_at` 15, `test_action_pos_2162` 99, `test_hover_pin_release_2223` 43,
  `test_wire_end_click_selects_its_wire_2237` 115, `test_cadence_drag` 19,
  `test_select_log_1620` 34, `test_escape_gives_up_a_started_line_2193` 65,
  `test_descend_log_absorb` 23, `test_log_lines_replay_as_the_session_went_2232` 62,
  `test_way_down_refused_stays_1982` 48, `test_descend_line_names_view_and_copy_2234` 29,
  `test_select_inside_argc` 8, `test_callback_argc` 36, `test_drag_keeps_selection` 14,
  `test_block_tab_closes_without_a_word_2077` 23, `test_move_given_up_at_quit_and_way_up_2113`
  238, `test_new_tab_door_writes_its_line_2171` 44, `test_no_at_a_save_writes_autosave_2098`
  38, `test_save_asks_after_another_tabs_save_2096` 84, `test_thing_in_hand_given_up_by_u_2117`
  36, `test_way_down_busy_other_reason_2172` 32, `test_way_down_while_a_point_runs_2103` 16,
  `test_add_wire_label` 223, `test_connected_drag_keeps_selection_0113` 7,
  `test_descend_refusal_channel_0251`, `test_move_floating_pin_1819`,
  `test_move_rail_tail_1825`, `test_netlist_keeps_selection_1923` 159,
  `test_paste_modify_flag_0244` 445, `test_sod_rect_1902` 52, `test_wire_drag_junction_1740`
  59, `test_ase_trip_home_takes_its_sheet_2177` 64, `test_descend_form_marks_refused_file_2037`
  29, `test_in_hand_not_written_at_the_way_down_1956` 57,
  `test_own_schematic_taken_is_logged_2119` 13, `test_paste_in_hand_writes_nothing_2005` 100,
  `test_short_form_after_yes_2038` 14, `test_way_down_form_and_attribute_2009` 36,
  `test_way_down_not_a_schematic_2010` 34, `test_netlist_or_save_gives_up_a_move_2028` 844,
  `test_u_steps_a_wire_run_2007` 144, `test_yes_on_never_saved_sheet_opens_save_as_2032` 91,
  `test_hi_descend` 26, `test_descend_doors_1228` 33, `test_op_annot` 494, `test_pin_type_edit`,
  `test_given_up_doors_leave_comment_2192` 32, `test_key_mark_own_window_2078` 36,
  `test_close_schematic_ok_writes_discard_line_2231` 12,
  `test_replayed_form_line_finds_by_name_2228` 58, `test_ciw_actionlog_output` 25,
  `test_escape_move_then_polygon_2205` 33, `test_dblclick_connected_grow` 193; the fences
  `test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz` 825,
  `test_ase_saved_results_1705` 98, `test_registered_banner_1626` 10,
  `test_selflog_grep_guard` 396, `test_snprintf_fmt_1608` 48, `test_fluid_capture_1817`,
  `test_ase_simchoice_1395` 31, `test_suite_watchdog_1403` 40, `test_no_untitled_litter` 29.
  Not a pass, none of them mine (finding F3): `test_placement_wire_gate` skips itself there
  (it needs `--nogui`), `test_descend_symbol` TIMEOUT after 200 s (the same on Before),
  `test_cadence_descend_newwin_ro` NORESULT (the same on Before; it prints its own banner).
- **`--nogui` (73 suites with the four)**: ALL PASS but: `test_select_at`, `test_cadence_drag`,
  `test_drag_keeps_selection`, `test_connected_drag_keeps_selection_0113` and
  `test_sod_rect_1902` skip themselves (they need a display); `test_cadence_descend_newwin_ro`
  NORESULT. The fences there: `test_issue_stamp` 102, `test_home_isolation` 123,
  `test_startup_quiz` 740, `test_ase_saved_results_1705` 85, `test_registered_banner_1626` 10,
  `test_selflog_grep_guard` 392, `test_snprintf_fmt_1608` 48, `test_fluid_capture_1817`,
  `test_ase_simchoice_1395` 31, `test_suite_watchdog_1403` 40, `test_no_untitled_litter` 28.
- **The display (73 suites with the four)**: ALL PASS but the same three as with `--logdir`
  (`test_placement_wire_gate` skips itself, `test_descend_symbol` TIMEOUT,
  `test_cadence_descend_newwin_ro` NORESULT). Among them `test_select_at` 15,
  `test_cadence_drag` 19, `test_action_pos_2162` 97, `test_hover_pin_release_2223` 41,
  `test_wire_end_click_selects_its_wire_2237` 100, `test_select_log_1620` 34,
  `test_log_ends_as_session_2241` 10, `test_log_pickup_and_clicks_2225` 5 (their log rows
  skip there), `test_dblclick_connected_grow` 189; the fences `test_issue_stamp` 102,
  `test_home_isolation` 123, `test_startup_quiz` 825, `test_ase_saved_results_1705` 98,
  `test_registered_banner_1626` 10, `test_selflog_grep_guard` 392, `test_snprintf_fmt_1608`
  48, `test_fluid_capture_1817`, `test_ase_simchoice_1395` 31, `test_suite_watchdog_1403` 40,
  `test_no_untitled_litter` 29.
- After the last edit of a suite's or an issue's text the fences that read those texts ran
  once more without a display (`set_h2.txt`, `set_k2.txt`): `test_registered_banner_1626` 10,
  `test_suite_watchdog_1403` 40, `test_issue_stamp` 102, `test_no_untitled_litter` 28.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Reds I made on the way and cured: `test_startup_quiz` A1 and A2 (a stray closing brace behind
my last entry: the bank stopped loading there; taken out, 825 green);
`test_log_ends_as_session_2241` (five rows) and `test_log_pickup_and_clicks_2225` (one row)
quoted the crosshair's line without the word (turned, card C21). The full regression was not
run (the driver's).


## Decisions that are the user's

Open cards (two sensible behaviours a designer notices; what is built is named first):

- **O-B1 (issue 2250, Open 1; the driver's ruling R3, which the user can overrule).** Built:
  every click's line ends with ` -pick <d>`, the crosshair's too. The reader's table (240
  replays of ten kinds of click made at four views and given again at six): without the word
  18 replays end with another selection than the click; with it none. Other options: leave
  the crosshair's line as it was (byte for byte with older logs); or the narrow rule (the
  word only where the click's object is a wire, a line, an arc, a polygon or a rectangle's
  border).
- O-B2 of part 1 (the line of a Ctrl click's deselect beside issue 1620's question) is
  CLOSED by the user's answer on that question (issue 2278): a line of the user's own click is
  shown as now. Issue 2249 has nothing open.
- **O-B3 (issue 2251, Open 1).** The words of the rectangle's line. Built: bare words behind
  the four figures of the command a script has for an area (`replace`, `touch`, `stretch`,
  `nostretch`), as `add` and `nodraw` are on `xschem select_at`. Other: dashed options
  (`-replace`).
- **O-B4 (issue 2278, Open 1).** The menu entry Highlight > `Compare schematics` lets the
  selection go by a script at the top level: its line is shown as before (built). Other: the
  file alone, with the entry's command made a proc's call; the menu's logger then writes that
  proc's name where it wrote the entry's two commands on a pick with nothing selected (a
  change of the file's bytes, which the answer keeps).
- **O-B5 (issue 2251, Open 2).** Built: every rectangle's line says `stretch` or `nostretch`,
  also where the setting would have said the same, so a replay under another setting takes
  the same ends. Other: the word only where Ctrl turned the setting round (a shorter line; a
  replay under another `enable_stretch` then differs).

- **O-B6 (issue 2251, Open 3; row L22).** A wire or a shape left with one END taken for a
  stretch on the rectangle's way, outside its last shape: no command names an end. Built:
  the log says it in one comment line and the replay has that object unselected (measured:
  the replay then does NOT end as the session). Other: a new word of `xschem select` that
  names an end, written behind the rectangle's line.

Confirm cards (choices I had to make to build at all; COMMON point 115):

- **C9** asked: when is a deselect "xschem's own"; chose: the command called from inside a
  Tcl proc (`info level` above 0); other: a list of callers by name, or a word the caller
  passes.
- **C10** asked: a proc of the user's own that calls the command; chose: the same rule (the
  file alone); other: shown.
- **C11** asked: which form of the line when two give the session's end; chose: `replace`
  (in place) whenever the rectangle selects and no pin stays selected; other: the adding form
  when nothing was selected.
- **C12** asked: a rectangle whose end the command alone does not give; chose: the line, then
  one `xschem select <kind> <n> [clear]` per object that differs, in the form (in place or
  adding) that leaves fewer objects to name, and with as many the adding form where
  something was selected before; other: no line and a comment.
- **C14** asked: Escape's line; chose: `xschem unselect_all`, only when nothing was in hand
  and the selection is gone after; other: `xschem escape` (it would stop a simulation in the
  replay).
- **C15** asked: `xschem select_inside` with a word behind the area; chose: the list of what
  is selected is made anew there (the next line of a log reads it); the four figures alone as
  before.
- **C16** asked: the Descend form's `OK` in a busy window; chose: the form reads `xschem get
  semaphore` and leaves the selection alone; other: the engine's refusal read after the fact.
- **C17** asked: the Button3 chords of the Cadence mouse (`select_at_add = 1` in two places);
  chose: left as they are (not a Ctrl or Shift press of Button1; no row of the reader's);
  other: the same rule there.
- **C18** asked: R1's test of "something selected"; chose: the marks read without making the
  list anew, and a selected pin counts; other: `xctx->lastsel`.
- **C19** asked: issue 1620's stamp; chose: `tree=764c0bf5d stamped=2026-12-13 open=3` (point
  2 answered).
- **C20** asked: the one C place that writes the line itself (`descend_stay_log_selection()`,
  actions.c: after a refused way down that stays, the pair `xschem unselect_all` and `xschem
  select instance {<name>}` says what is selected); chose: left shown, as it was (it is not a
  call of the command, and the pair is the record of the user's own refused way down); other:
  the file alone.
- **C22** asked: a rectangle given up by Escape before its release (not briefed); chose: one
  line per object it had changed until then; other: nothing (the replay then ends with
  another selection than the session).
- **C23** asked: `xschem escape` typed, or run by a form that took the Escape key; chose: the
  same road as the key (`escape_terminal()`): it writes `xschem unselect_all` when it let
  the selection go; read, not driven.
- **C21** rows of older suites turned to the new lines: `test_log_ends_as_session_2241` rows
  RD2242-C10, RD-X1, RD-X2, RD-X3, RD-X4 and `test_log_pickup_and_clicks_2225` row RB2225-C4
  quoted the crosshair's click line byte for byte; they now read the lines without the word
  (`nopick`) and assert that every click's line had it (`allpick`). In each of the six the
  replay ended as the session before the turn and after it: NO ROW SAID THAT R1 OR R3 IS
  WRONG. Rows of this item's own suites turned by the rulings: B2249-P4, P6, L1, L3 (no
  `add` with nothing selected), B2249-L4 (the rectangle's line), B2249-X1 to X3 and B2250-C4
  (the word on the crosshair's line).

Every new line that shows in the Command window (ruling 7 of the plan): `xschem select_inside
<four figures> [replace] [touch|stretch|nostretch]` and `... 0 [touch]` at a rectangle's
release; `xschem select <kind> <n>` and `xschem select <kind> <n> clear` behind it where the
rectangle's last shape does not give its end; `# a selection rectangle left <n> object(s)
with an end taken for a stretch outside its last shape: no line of the log names an end`;
`xschem unselect_all` at Escape with `escape_deselects` on. A line that gained a word: the
crosshair's `xschem select_at <x> <y> -pick <d>`. A line that lost a word: a Ctrl or Shift
press with nothing selected (no `add`). Lines no longer shown: `xschem unselect_all` from
inside a proc.

## The states beside the item, and what each did

- **Three profiles** (the crosshair standing for the pointer; the Cadence keys without it; the
  stock keys and mouse): rows L1 to L3, L7u/L7s, L8u/L8s, FU, FC, FS; R1, R2, R4 of the suite
  of issue 2249.
- **A read-only sheet**: row L14 and `rodrag` of rows F (a drag is a rectangle there).
- **One level down in a block**: row L15 and `blkdrag` of rows F; the Descend form's way down
  itself: rows C4 and R1 of the suite of issue 2278.
- **A replay in another process, without a display**: every row L, F, E and R gives its lines
  to a fresh xschem (`--nogui`) and compares the end and one key further on.
- **Another view**: row L4 (the rectangle's line given again zoomed in 5 steps and out 3);
  rows C9 to C11 for the click's line.
- **A busy window**: the Descend form's `OK` (row D1). A rectangle's release in a window that
  holds a form (`semaphore >= 2`) returns before the END as it did: read, not driven.
- **The classic selection look**: row L16 (the proof marks and unmarks on the way; the sheet is
  painted anew where a trial differed).
- **The log off, or a replay under way**: `log_action_on()` is 0, nothing is noted and no
  trial is made; rows K run on every arm.
- **`u` and the redo**: a rectangle is no edit; `u` after the Delete key in rows L1 to L3.
- **A pin selected**: row R6 of the suite of issue 2249 (a pin counts as something selected
  at a press); row L21 (a Shift rectangle keeps the pin, a rectangle that lets everything go
  lets the pin go, both replays end as the session).
- **Other settings in the replay than in the session** (`incremental_select`, `select_touch`,
  `enable_stretch`): rows L17 to L19. A rectangle of a few pixels: row L20.
- **Two tabs, a detached window**: the marks are kept with their window (`rect_base_ctx`) and
  dropped at the next press: read, not driven.

## What changed that nobody asked for

- `xschem select_inside` with a word behind its four figures makes the list of what is
  selected anew before it returns (the four figures alone: as before). Card C15.
- Under the classic selection look a rectangle whose line needed a trial that differed is
  followed by one whole repaint of the sheet (the trial's marks were painted). Styled looks:
  the overlay's own repair.
- A rectangle given up by Escape writes lines (not briefed; without them the replay ended
  with another selection than the session, row L13).
- The why-line of a failing row of the four suites begins `FAIL-why:` so that
  `run_suites.sh` hands it on; `tests/headless/press_lines_2249.tcl` gained `rec`, `rep`,
  `pl_drag_via`, `nopick`, `allpick`.
- Rows of older suites turned to the new lines (card C21 below).
- Not changed though near: `abort_operation()`, `escape_do()`, the Button3 chords, the
  replay door, `descend_stay_log_selection()`.

## Files changed by this part (on top of part 1's list)

    M doc/claude/issues/1620-select-all-and-unselect-all-were-the-only-wholly-unlogged-selection-primitives.md
    M src/xschem.tcl
    M tests/headless/test_log_pickup_and_clicks_2225.tcl
    ?? doc/claude/issues/2251-a-selection-rectangle-writes-its-line-into-the-session-log.md
    ?? doc/claude/issues/2278-the-line-of-a-deselect-xschem-made-for-another-command-is-kept-in-the-file-and-not-shown.md
    ?? tests/headless/test_own_deselect_line_2278.tcl
    ?? tests/headless/test_rectangle_line_2251.tcl

and changed again: `src/callback.c`, `src/scheduler.c`, `src/select.c`, `src/util.c`,
`src/util.h`, `src/xschem.h`, `src/startup_quiz_bank.tcl`, `tests/run_regression.tcl`,
`tests/headless/press_lines_2249.tcl`, `tests/headless/test_ctrl_press_line_2249.tcl`,
`tests/headless/test_click_line_pick_distance_2250.tcl`,
`tests/headless/test_log_ends_as_session_2241.tcl`, `doc/claude/issues/2249-*.md`,
`2250-*.md`, `doc/claude/specs/select_at.md`, `doc/new_tcl_commands.md`,
`doc/claude/WIRING.md`, `doc/claude/TEST_LESSONS.md`, this receipt. `src/findnet.c` and
`tests/headless/test_select_at.tcl` are part 1's, untouched by this part.
`doc/claude/issues/NUMBERING.md` is not edited (the driver records 2251 and 2278).

## Join

Whole for BOTH parts; it takes the place of part 1's `## Join`.

**Superseded: the `## Join` under `## The repair pass` below is whole for the item (both parts
and the repair pass). This one is kept as it was written; three of its sentences are no
longer so: the usage sentence of the `select_inside` arm is changed, `src/xschem.tcl` has
more than one hunk, and the "level rule" of issue 2278 is now a word of the command.**

- **`src/callback.c` with item E** (E owns `handle_key_press()`, `abort_operation()`,
  `check_menu_start_commands()`, `toggle_stretch_cmd()`, the text's branch of
  `end_move_copy_logged()`; none is touched). After the merge each of these must answer the
  figure given:
  `/usr/bin/grep -c 'select_at_add = had_sel;' src/callback.c` -> 1 (part 1's
  `select_at_add = no_shift_no_ctrl ? 0 : 1;` -> 0);
  `/usr/bin/grep -c 'launcher_logged(own);' src/callback.c` -> 2, the first under the comment
  `/* launcher, no intuitive interface */`, the second under `/* launcher, intuitive_interface,
  only if no movement has been done */`;
  `/usr/bin/grep -c 'launcher_off_at_press(own);' src/callback.c` -> 1 (inside
  `launcher_logged()`);
  `/usr/bin/grep -c 'rect_line_begin();' src/callback.c` -> 3, all in
  `handle_motion_notify()`, each in front of a `select_rect(stretch, START,`;
  `/usr/bin/grep -c 'rect_line_end(ended_stretch);' src/callback.c` -> 1, in the
  `STARTSELECT` block of `handle_button_release()`, after its `rebuild_selected_array();`;
  `/usr/bin/grep -c 'rect_line_drop();  /\* issue 2251' src/callback.c` -> 1, in
  `handle_button_press()` behind `drag_sel_free();`;
  `/usr/bin/grep -c 'rect_line_given_up();' src/callback.c` -> 1, in `escape_terminal()`.
  **`escape_terminal()` calls `escape_do(1, deselect)` once, as it did**; if E changed what
  that function does around the call, my lines before it (the three ints `deselect`, `rect`,
  `had` and the pointer `own`) and after it (the block behind the `xschem abort_operation 1`
  line) are to be kept round E's. The statics `rect_base` and its fellows stand between
  `log_selection_given_back()` and the comment of `net_hilight_click_logged()`; they need
  `log_one_deselected()` above them.
- **`src/select.c`**: `sel_marks_walk()` stands in front of `unselect_all()`. A NEW FIELD THAT
  RIDES WITH A SELECTED OBJECT (as `selected_point[]` of a polygon does) must be taken into
  its walk, or the rectangle's proof puts back less than it took.
- **`src/scheduler.c`**: `test_selflog_grep_guard` wants the name `log_action_stash_select_at`
  exactly ONCE in the file (my comments do not spell it), and `test_select_log_1620` row G4
  wants `log_action("xschem unselect_all` exactly twice there (the two `log_action_noecho(`
  beside them do not count). The `select_inside` arm's usage sentence is unchanged (row K6,
  `test_select_inside_argc`).
- **`src/util.c`**: `test_snprintf_fmt_1608` compiles it alone against stubs; neither the new
  argument of part 1 nor `log_action_on()` needs a stub.
- **`src/xschem.tcl`**: one hunk, in `hi_descend_current` (the pair `xschem unselect_all` and
  `xschem select instance $instname fast` inside `if {!$busy}`); the items that own the way
  down (the suites of issues 1982, 2009, 2010, 2037, 2038, 2103, 2172, 2234 ran green on it).
- **Item C (the replay)**: nothing of `replay_*` is touched; the four suites call
  `replay_action_log` and `replay_action_log_run` as they are. A replay that begins to show
  or to write lines while it runs would meet the level rule of issue 2278 (a line run by
  `uplevel #0` is at the top level).
- **A new Tcl caller of `xschem unselect_all`** that is no proc turns row T2 of
  `test_own_deselect_line_2278` (it lists the one there is); a new proc that calls it needs
  nothing.
- **The quiz bank**: five entries of this item. `ctrl-press-line-takes-beside` and
  `click-line-carries-pick-distance` after `descend-line-names-view-and-copy` (topic `What
  the session log holds`, which then holds five, cap six); `rectangle-writes-its-line`,
  `escape-deselect-writes-its-line`, `own-deselect-line-file-only` behind them (topic
  `Session log: selections`, new, three). The proof of the first reads
  `select_at_add = had_sel;`.
- **`tests/run_regression.tcl`**: four suites of this item in both lists, in this order,
  before `headless/test_no_untitled_litter`: `test_ctrl_press_line_2249`,
  `test_click_line_pick_distance_2250`, `test_rectangle_line_2251`,
  `test_own_deselect_line_2278`.
- **Look LC (O15)**: issue 2249's Limits and rows K3 and P5 say what a Ctrl click on one of
  several selected objects does today; if LC's look ends in a change of that click, P5 and K3
  turn with it.
- **A change of what a rectangle takes** (`select_inside()`, `select_touch()`,
  `select_rect()`): the line follows by itself (the proof calls the same two functions); a
  new way for a rectangle to END must call `rect_line_end()` or it has no line.

## COMMON.md point 76: what was searched before a choice was built

`/usr/bin/grep -rliE "THE RULING IS STILL THE USER'S|leave .* for me" doc/claude/issues` (23
files; none of them names a rectangle, `select_inside`, `escape_deselects`, `unselect_all` or
`Compare schematics`); `/usr/bin/grep -rliE 'selection rectangle|select_inside|
escape_deselects' doc/claude/issues` (24 files, titles read: issue 0005 is the known ground
of "by kind and number", issues 1902 and 1907 are the pick modes' band, which is not
touched); `tests/headless/owed.sh show` (read only): no entry on a rectangle's line, on
Escape's line or on the menu entry; the question of issue 1620 is answered (issue 2278).
The user's words on that question are quoted in issue 2278 and in issue 1620 and nowhere
else; R1 to R5 are the driver's rulings and are called that.

## Gaps I know of

- `doc/claude/WIRING.md` and `doc/claude/TEST_LESSONS.md` were not read whole by me (section
  0 of the first and the session-log bullets of both were).
- Of the fifteen caller procs of `xschem unselect_all`, nine are driven through their own
  procs; `open_sub_schematic` and `hi_descend_newwin` have their file lines pinned by another
  suite and their "not shown" by the rule's rows only; `ase::ui::var_find_walk` and
  `ase::ui::var_find_goto` are named by row T1 alone (they need a bussed block and a result
  on disk); the road on which `reroute_net`'s own call lets a selection go was not found.
- Not driven: the band of a pick mode (it writes nothing: read, `xctx->nl_probe`); a locked
  object inside the rectangle; two tabs or a detached window with a rectangle under way; a
  rectangle's release in a window that holds a form.
- A LIMIT THAT A REPLAY SHOWS (card O-B6, row L22): an end taken for a stretch outside the
  rectangle's last shape is selected in the session and not in the replay.
- The key `q` after a rectangle was not pressed; the Delete key, `u`, `m` and a click were.
- The classic selection look was driven for two rectangles (row L16), not for all.
- The user-form rehearsal is four gestures on one bench at 1366x768 (below); the user's own
  X server was not used, and nothing was looked at with eyes.
- `test_coordlog_precision` was not run with `--logdir` (part 1's finding F3: it leaves an
  autosave file there); `test_rdw_window_1245` was not run (ruling R4: its three reds are on
  both builds).
- One start of mine was made while HOLD stood: `tclsh tests/headless/issue_stamp.tcl` (a text
  check of about a second, at 08:52). A mistake; after it nothing was started under HOLD.

## The user's form (1366x768, the user's start line, a copy of the user's settings)

`/home/analog/gbs15/R14/B/p2/uf/chain.sh <tag> /home/analog/g14b <case>`: one start records
the gesture by the hand's events with `--logdir`, a second start on a fresh copy of the
sheet replays the log's lines through `replay_action_log_run`; the ends are compared, then
the Delete key is pressed in both and the ends compared again. Bench: the one part 1's chain
used (26 devices, 11 wires); the crosshair on (the user's setting).
Verdicts in `p2/uf/logs/chain_all.txt` (the crosshair case) and `chain_all2.txt`:

- a click on one device, then a rectangle round another: three lines (the click with its
  word, `xschem unselect_all`, `xschem select_inside ... replace nostretch`); the replay ends
  where the session ended, and the Delete key leaves 24 devices in both;
- the same with Shift held: two lines (`... nostretch`, the adding form); the Delete key
  leaves 23 in both;
- a click, a rectangle on the empty sheet with Ctrl held, then the second device dragged
  with Ctrl held (the reader's failing case of R1): the rectangle's line says `replace
  stretch`, the press's line has NO `add`, `xschem move_objects 60 0`; the replay ends where
  the session ended, and the Delete key leaves 25 in both;
- with the crosshair, a click on a snap point 10 beside a wire, the replay zoomed in 4
  steps: the line ends with `-pick 16.89828749`, the wire is found, and the Delete key leaves
  10 wires in both.

The first run of the Shift case said "does NOT end where the session ended": my probe
selected by command between the click and the rectangle, and those commands' deselect was a
line of the log while their select was not. The probe was corrected (it measures before the
gestures begin) and all three rectangle cases were run again. Not a fault of the product.

## Findings

### F1 MEDIUM, older, beside: after Escape the Delete key does nothing though the objects stay shown selected
With `escape_deselects` off (the setting as shipped): R1 clicked, Escape, the Delete key: R1
is not deleted; it stays marked and listed (`xschem get lastsel` 1) and `xschem get ui_state`
is 0 (the selection bit is off) until the next click. The same after Escape in the middle of
a rectangle (five objects shown selected, the Delete key does nothing). Measured on Before
and After, both profiles: `/home/analog/gbs15/R14/B/p2/logs/p_escrect_before.txt` and
`p_escrect_after.txt` (probe `p2/probes/p_escrect.tcl`). `abort_operation()` (E's) sets
`ui_state = 0` and unselects only when asked to. Not touched. For the log it means: the
session's Delete key wrote no line and the replay deletes nothing either; a key pressed by
hand after the replay finds the selection whole. Issue 2251, Limits; row L13 presses no key.

### F2 LOW, older: a click on the edge of a text's box can miss the text in another view
Row C11 of the suite of issue 2250 (every snap point, three views, each line given again at
eight): nine replays, all at one view (zoomed out 4 steps), all clicks on the right edge of
the bench's text, find nothing where the click found the text; with the word or without.
Issue 2250, Limits. No line that names a place cures it.

### F3 LOW, beside: two suites that this launcher does not score
`test_descend_symbol` with `--logdir`: TIMEOUT after 200 s; `test_cadence_descend_newwin_ro`
with `--logdir` and with `--nogui`: NORESULT (it prints its own banner, which this launcher
does not read). Both are the same with Before's binary (`logs/set_bf2.txt`, `set_bf3.txt`),
and neither is registered in `tests/run_regression.tcl`.

### F4 LOW, older, beside (reader's F8, F9): not this item's rows
`test_rdw_window_1245` K7, K8, HT5 with `--logdir` (the same on Before, ruling R4) and
`test_coordlog_precision`'s autosave file: not run again, not changed.

## What the driver must decide

1. F1: whether Escape's selection bit (E's `abort_operation()`) is a card of its own.
2. The five open cards O-B1, O-B3, O-B4, O-B5, O-B6 go to the page; O-B1 with the reader's
   table.
3. Whether the caller `descend_stay_log_selection()` (card C20) is to be shown or not.
4. The full regression (not run by me).

## About my own runs

- Every start behind `sh /home/analog/gbs15/R14/ok_to_run.sh`, niced (`nice -n 15 ionice -c
  3`), `TMPDIR=/home/analog/t14/b2`, `env -u DISPLAY AUDIT_DISPLAY=private`, one process tree
  at a time, each with a `timeout`; `make -C src` serial. No `kill`, `pkill` or `killall`.
- HOLD stood from 07:27:54 to about 08:19 (the guard printed `waited 2880 s`): I wrote code,
  rows and papers meanwhile and started nothing. A second HOLD stood from 08:44:53 to about
  09:36 (a gate of the first half): a runner of mine started before it waited in the guard,
  and I wrote rows and papers (one mistake: the text check named under Gaps). Together about
  103 minutes of HOLD. Other guard waits: the guard's own step of up to two minutes after
  each HOLD went; none for the load.
- Autosave files (`*~.sch`, `*~.sym`) in the copy, without `tests/headless/.scratch`: 1 at
  my start (the one of ruling R5), 1 at my end (the same file).
- `/tmp/Xschem.log*`: the newest was of 13 December 00:41:44 before my first start; at my
  end it is of 13 December 08:49:50, and its launch line names an xschem started from
  `/home/analog/dev/xschem-claude` with `--logdir /tmp` (not mine: at that minute HOLD stood
  and my runner waited in the guard). Every start of mine had `--nolog` or a `--logdir` of
  its own.
- `/home/analog/t14/b2`: empty at my end.
- Probes, logs and the runner: `/home/analog/gbs15/R14/B/p2/` (`run_set.sh`, `run_raw.sh`,
  `probes/`, `logs/`, `uf/`).

## Time

By `date`: my own work ran 07:19:23 to 07:27:54 (about 9 minutes, until the first HOLD),
about 08:19 to 08:44:53 (about 26 minutes, between the two HOLDs) and 09:36:15 to about 10:16
(about 40 minutes, to the end of this receipt): about 75 minutes of the 210. HOLD stood for
about 103 minutes between them (not counted; what I did meanwhile is under "About my own
runs"). No write and no removal of mine was refused.

## The repair pass

Everything below this heading is the one repair pass after the second reading of the pass
above: the driver's rulings T1 to T10 (`/home/analog/gbs15/R14/rulings14_B3.md`) on the
reader's report `/home/analog/gbs15/driver/verify14_B3.md` (its F1 to F9). Same copy
(`/home/analog/g14b`, a linked worktree at `764c0bf5d`), nothing committed. The reader's
probes and logs (`/home/analog/gbs15/R14/Bv/r2/`, read only) are the models of my rows and
the red-before of this pass: they were run by the reader on this copy as it stood before
the pass. My copies of those probes, my logs and the runner: `/home/analog/gbs15/R14/B/p3/`
(`logs/queue.txt` holds every probe's verdict line, `logs/set_<tag>.txt` every suite's).
"Before" below is `/home/analog/g14wb` (`764c0bf5d`, built, read only), the code before the
item. T1 to T10 are the DRIVER's rulings; the one text of the user's is the kept answer K1
on issue 1620, quoted in issue 2278.

### What each ruling became

- **T1 (built).** The line of a rectangle is looked for among the last shape and the largest
  shape of its way, each with the stretch of the release and, where the steps of the way
  were given both, with the other one (`rect_line_solve()`, `rect_line_way()`,
  `src/callback.c`). The reader's gesture (Ctrl held on the way, let go before the button)
  writes `... replace stretch` and replays with the wire's END; so do its mirrors with
  `enable_stretch` on (Ctrl pressed only for the release; Escape in the middle of a plain
  rectangle). The comment line is written only where no line gives the end, and its words
  were made true (`# <n> object(s) of the selection rectangle keep one end or some points
  taken for a stretch where the line(s) above take the whole object, another end or
  nothing: no line of the log names an end or a point`). Rows L23u, L23s, L24, L25 of
  `tests/headless/test_rectangle_line_2251.tcl`. The reader's rows on the repaired build:
  `Q1 U ctrlrel`, `Q1 U outback`, `Q1 UST ctrllate`, `Q1 UST escend`, `Q1 UST shapesback`,
  `Q1D U ctrlmid`: `same=1` (they were `same=0`); `ctrl`, `ctrllate` (U), `wireend`,
  `zoomedc` stay `same=1`.
- **T2 (built, in the order ruled).** (a) The largest shape the way reached is the second
  area; it is asked FIRST where the steps took what they held (an unselecting rectangle, or
  `incremental_select` on), so that an overshoot costs one trial; where its line gives the
  session's end that ONE line is written. (b) Where no line gives it, the line that comes
  nearest and the `xschem select <kind> <n> [clear]` lines go to the FILE alone
  (`log_action_noecho()`), and the Command window shows ONE line: `# a selection rectangle:
  <n> object(s) selected after it; <m> line(s) in the file of the session log say which`.
  (c) The release, measured on the reader's two sheets: under "The release's figures"
  below. The file's lines alone cost a few milliseconds at most there (a release that
  writes 117,274 to 157,864 bytes of them takes less than the release of the rectangle
  dragged out and back, which writes one line), so no bound by a count was built. The same
  for a rectangle given up by Escape (`rect_line_given_up()` calls the same function). Rows
  L10, L11, L13, L16, L26 (what is SHOWN and what the file ends with; no clock).
- **T3 (built in part; the rest by the ruling's second sentence).** (1) The form's door to a
  new tab or window where the block's schematic is not there, in a BUSY window: the busy
  refusal is now asked on that road too (`hi_descend_newwin`: `if {$sure &&
  [newwin_busy_refusal $doorverb]} { return 0 }`): nothing is let go, no tab is made, no
  line (row R4; the reader's `NW busysuretab` and `NW busysurewin`: `kept=1`, `file {}`).
  (2) Every other refusal (unsaved edits with the autosave off in the current window; the
  new-tab door with the schematic away in an idle window) is the engine's and is known only
  after the form let the selection go and took the block; I found no way to know it before
  without changing what the way down writes when it succeeds, so there the ruling's second
  sentence is built: the log writes what is selected after the refusal, shown, as a refused
  walk of a hand does (`xschem log_action -selection`, which calls
  `descend_stay_log_selection()`). The session's selection and the replay's are then the
  same (rows R2, R3 of `tests/headless/test_own_deselect_line_2278.tcl`; the reader's `DESC
  move` and `NW idlesuretab` now end with the pair in the file). What is NOT built: keeping
  the selection beside the block at those refusals (gap 1).
- **T4 (built).** `sel_marks_walk()` with `what == 3` now reports a polygon whose points
  alone differ (`src/select.c`), so the comment line is written for it, in the words of T1.
  The reader's `polyback` no longer needs it: the largest shape's line takes both corners
  (`POLY polyback ... same=1`, one line). Row L28.
- **T5 (built; the stop rule was not met).** What goes to the file alone is told at the
  call by a word of the command: xschem's own callers say `xschem unselect_all own` (fifteen
  call sites in six files of `src/`). The line they write is `xschem unselect_all` (or
  `xschem unselect_all 0`), without the word: the file's bytes are what they were, and a
  script's own `xschem unselect_all` writes and shows what it did before the issue. `info
  level` is no longer asked. Card C10 is turned (a proc of the user's own is shown). Rows T1,
  T2, T2b, M1, M2, M3, M7; the reader's 30 `SHOW` rows on the repaired build are the same
  lines as on Before except `launcher`, which differs by part 1's word `-pick` and line
  (`p3/logs/q3_before.txt` against `q3_mine.txt`); the callers' rows C1 to C10 are as they
  were (file only).
- **T6 (papers, each point).** The source comment over the rectangle's line now says that a
  text's box follows the view; the comment line's words (T1); this receipt's table of part
  2 names `xschem_cmds_u()` for the `unselect_all` arm (corrected in place); the comment over
  `log_selection_let_go()` no longer says the rectangle has no line; `doc/new_tcl_commands.md`
  and the arm's comment say that `0` unselects only as the FIRST word and that `REPLACE` and
  `-replace` are no words (row K7), and the usage sentence of the command names the words
  (`xschem select_inside: usage: select_inside x1 y1 x2 y2 [0] [replace] [touch]
  [stretch|nostretch]`, row K6: a changed sentence of a refused call; card C26). Issue
  2251's Limit names the text's edge at another zoom with the reader's figures.
- **T7 (a Limit, measured on Before too).** Issue 2251's Limits. Measured with the reader's probe `q6_tab.tcl` on Before and
  on the repaired build (`p3/logs/q6_B.out`, `q6_A.out`): the same line on both. What the
  rectangle took on the way stays selected in the tab it left, with the rectangle still
  open there (`ui_state 24`), and the log gains no line. So it is older: the switch of a tab
  under a drag leaves the rectangle open on Before too; the item only has no line for it.
- **T8 (rows).** `allpick` and `nopick` refuse a token that is no number (`pickword`, in
  `tests/headless/press_lines_2249.tcl` and in `test_log_ends_as_session_2241.tcl`; row
  B2250-W9). The family's suites the reader names are in the list of runs below. Rows for
  F1's gesture (L23u, L23s, L24, L25), a polygon's points (L28), the new-tab door of the
  Descend form (R3, R4).
- **T9 (a card and a Limit, not built).** Card O-B7 below; issue 2251, Limits and Open 4.
  Measured on Before too (`p3/logs/q1_B_UST_locked.out`): there as well the session's
  rectangle takes the locked wire's end and the move turns the wire into two; so it is older,
  as the reader read it.
- **T10.** Card O-B6's sentence, as it stands in issue 2251 (Open 3): "An end or a point that
  only a step took, on a way that is no one shape": what is left after T1 and T4 is a way
  whose largest shape takes something else of the object than the step did (the whole wire
  where the step took its end). Pinned as measured by row L22b.

### The release's figures (ruling T2c), Before and After turn by turn

`p3/q4_time.tcl` (the reader's probe, with one gesture added: `ell-way`, out to the right
edge at half height, then to the lower edge at half width: a way that is no one shape),
style brightbox unless said, the second of two repeats, the release of the button alone.
"Reader" is the reader's table for this copy before the pass.

| sheet | gesture | Before | reader (before the pass) | after the pass |
|---|---|---|---|---|
| the tree's largest (6,306 objects) | whole sheet, plain | 12.5 ms | 19.9 ms | 25.8 ms |
| | half, plain | 7.3 ms | 11.2 ms | 14.2 ms |
| | out and back | 8.7 ms, 1 line shown | 807.7 ms, 6,302 lines shown, 156,886 bytes | 22.6 ms, 1 line shown, 96 bytes |
| | classic look, out and back | 5.6 ms | (not in the table) | 22.6 ms, 1 line |
| | ell-way | 15.8 ms | (not run) | 27.1 ms, 1 line (its largest shape gives the end there) |
| made-up (4,000 devices, 4,000 texts, their wires) | whole sheet, plain | 91.8 ms | 112.1 ms | 126.5 ms |
| | half, plain | 25.2 ms | 33.3 ms | 38.1 ms |
| | Shift, Ctrl, Alt rectangles | 122.3 / 328.2 / 17.7 ms | 95.7 / 238.4 / 13.4 ms | 117.2 / 313.7 / 17.3 ms |
| | out and back | 76.3 ms, 1 line shown | 2,010.3 ms, 17,069 lines shown, 430,388 bytes | 133.1 ms (139.0 in the second run), 1 line shown, 96 bytes |
| | classic look, out and back | 25.9 ms | (not in the table) | 99.3 ms, 1 line |
| | ell-way (no one line gives the end) | 54.3 to 62.2 ms, 1 line shown | (not run) | 111.6 to 119.0 ms, ONE line shown, 117,274 to 157,864 bytes in the file |

Read: the flood is gone (one line shown in every case) and the stall is gone (0.8 s and 2.0 s
became 23 ms and 133 ms). What is left is what the reader's table already had for the plain
rectangle: the proof costs about one more pass over the sheet, so a release costs about
twice Before's (the machine was busier in my minutes than in the reader's: Before's own
figures are 12.5 against 10.7 ms and 91.8 against 70.4 ms). The rectangle dragged out and
back costs what the plain one costs (its largest shape is asked first: one trial). Where
no line gives the end, two trials are made and the lines go to the file: 112 to 119 ms on
the made-up sheet with up to 157,864 bytes written, less than the 133 ms of the one-line
case beside it, so the file's lines are not what costs. Logs: `p3/logs/big_q4_B1.out`,
`big_q4_A1b.out`, `big_q4_B2.out`, `big_q4_A2b.out` (one after another in the same minutes),
`big_q4_B1e.out`, `big_q4_A1e.out`, `big_q4_B2e.out`, `big_q4_A2e.out` (with `ell-way`).

### The rows, and how each was seen red

Red before THIS pass (the reader's logs, on this copy before the pass):

| ruling | the reader's row, before the pass | my row |
|---|---|---|
| T1 | `Q1 U,S,C,UF,RO ctrlrel same=0` (`replace nostretch` and the comment); `Q1 UST ctrllate same=0`; `Q1 UST escend same=0` | L23u, L23s, L24, L25 |
| T2 | `TIME ... out-and-back ... told 6302` / `told 17069` (`Bv/r2/logs/big_q4_A1.out`, `big_q4_A2.out`) | L10 (one line, none shown beside it), L11, L26 (file alone, ONE line shown), L13 (Escape: one line) |
| T3 | `DESC move`: file `{xschem unselect_all} {xschem unselect_all}`, the replay with nothing selected; `NW idlesuretab`, `NW busysuretab`, `NW busysurewin`: `kept=0` | R2, R3, R4 |
| T4 | `POLY polyback`: the session moves three points, the replay two, no comment | L28 |
| T5 | `SHOW userproc, userproc2, nsproc, nseval, apply, afterproc, sourceproc, bindproc, menuproc, byhandproc`: `told-unselect_all 0` on that build, 1 on Before | M1 (its second door), M7 |
| T6 | K7 (`0` as the first word, `REPLACE`, `-replace`), K6 (the usage sentence) | K6, K7 |
| T8 | `allpick` took `-pick abc` for a distance | B2250-W9 |

Rows turned by this pass (each was green on the build before the pass with its old text):
L10 (one line where there were five), L11 (the two lines in the file, one comment shown),
L13 (one line where there were five), L22 (the replay now ends as the session; it pinned
the opposite), M1 and M2 (a proc of the user's own is shown), T1 (the word), K6 (the usage
sentence). New rows: K7, L22b, L23u, L23s, L24, L25, L26, L28, T2b, M7, R2, R3, R4, W9.

On Before (`XS=/home/analog/g14wb/src/xschem`, `--logdir`): `test_rectangle_line_2251` 38 FAILED (9 passed: K1,
K3, K7, L9, L20, E2, FS and two more controls), `test_own_deselect_line_2278` 15 FAILED (14
passed), `test_click_line_pick_distance_2250` 16 FAILED (6 passed) (`p3/logs/set_bf_L.txt`).
In the suite of issue 2278 the rows red there are T1, D1, M1, M2, C1 to C4, C6, C8 to C10,
R2, R3, R4; green there, by design: M7 (the user's own forms are shown on Before as on the
repaired build: ruling T5's "the same on Before and After"), M3 to M6, T2, T2b, T3, D2, C5,
C7, R1. R2 and R3 are red on Before for the missing lines (the replay ends with nothing
selected), R4 because R1 is let go there.

### What was run, on which arm, and what it said (the last state)

Each `run_suites.sh` start alone, behind the guard. The verdict files:
`p3/logs/set_<tag>.txt`; a suite's own lines: `p3/logs/<tag>_<suite>.log`.

| arm | suites | result |
|---|---|---|
| `--logdir` (`set_f_L.txt`) | `test_rectangle_line_2251` 47, `test_own_deselect_line_2278` 29, `test_click_line_pick_distance_2250` 22, `test_ctrl_press_line_2249` 28, `test_log_ends_as_session_2241` 73, `test_log_pickup_and_clicks_2225` 48 | ALL PASS |
| `--nogui`, as the regression starts a registered suite (`set_f_N.txt`) | the same six: 9, 8, 11, 5, 10, 5 checks | ALL PASS; one `skip:` line each for the rows that read the log |
| the display, no log (`set_f_D.txt`) | the same six: 9, 8, 11, 5, 10, 5 checks | ALL PASS; the same `skip:` lines |
| the fences, `--nogui` (`set_f_fN.txt`, `set_g_qN.txt`) | `test_issue_stamp` 102, `test_startup_quiz` 740, `test_home_isolation` 123, `test_no_untitled_litter` 28, `test_registered_banner_1626` 10, `test_selflog_grep_guard` 392, `test_select_inside_argc` 8, `test_select_log_1620` 31, `test_suite_watchdog_1403` 40, `test_placement_wire_gate` 189 | ALL PASS |
| the fences, `--logdir` (`set_f_fL.txt`) | `test_startup_quiz` 825, `test_no_untitled_litter` 29, `test_selflog_grep_guard` 396, `test_select_log_1620` 34, `test_select_at` 15, `test_new_tab_door_writes_its_line_2171` 44 | ALL PASS |
| the family, `--logdir` (`set_g_fam.txt`): 60 suites | the 53 of part 2's list that are scored with `--logdir` (without the six above; `test_placement_wire_gate` runs without a display, above; `test_descend_symbol` and `test_cadence_descend_newwin_ro` are the two unregistered suites this launcher does not score, finding F3 of part 2, not run again) and the seven the reader names: `test_in_hand_costs_one_step_2049` 38, `test_u_says_why_after_a_way_up_2048` 44, `test_undo_kept_when_block_is_as_it_was_2047` 58, `test_form_stays_other_tab_2165` 37, `test_calc_pick` 177, `test_rdw_keys_1245` 107, `test_cmdmode_0201` 125 | ALL PASS, 60 of 60 |
| the family, `--nogui` (`set_g_famN.txt`): 13 suites | `test_in_hand_costs_one_step_2049` 38, `test_u_says_why_after_a_way_up_2048` 42, `test_undo_kept_when_block_is_as_it_was_2047` 58, `test_cmdmode_0201` 106, `test_calc_selector_names` 139, `test_snprintf_fmt_1608` 48, `test_fluid_capture_1817`, `test_ase_saved_results_1705` 85, `test_hi_descend` 26, `test_descend_doors_1228` 31, `test_op_annot` 486, `test_way_down_refused_stays_1982` 41, `test_descend_refusal_channel_0251` | ALL PASS |

Among the family with `--logdir`, the suites of the way down and of the Descend form, which
the Tcl of this pass touches: `test_way_down_refused_stays_1982` 48,
`test_descend_form_marks_refused_file_2037` 29, `test_short_form_after_yes_2038` 14,
`test_way_down_form_and_attribute_2009` 36, `test_way_down_not_a_schematic_2010` 34,
`test_way_down_busy_other_reason_2172` 32, `test_way_down_while_a_point_runs_2103` 16,
`test_descend_line_names_view_and_copy_2234` 29, `test_new_tab_door_writes_its_line_2171` 44,
`test_key_mark_own_window_2078` 36, `test_hi_descend` 26, `test_descend_doors_1228` 33,
`test_op_annot` 494, `test_pin_type_edit`, `test_netlist_keeps_selection_1923` 159.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (after the last edit of
an issue file).

The reader's probes on the last state (`p3/logs/queue.txt`; my copies of the probes in
`p3/`): `q1_rect.tcl` in the profiles U, S, C (39 rows each): every row `same=1`; UST (39
rows): every row `same=1` but `locked` (ruling T9, not built); `q1d_more.tcl` U and UST (6
rows each): `same=1`; `q1e_poly.tcl`: the five rows `same=1`; `q3_show.tcl`, `q3b_newwin.tcl`:
under T3 and T5 above; `q2_cmd.tcl`: under "What changed that nobody asked for".

Reds I made on the way and cured: row L25's rectangle ended exactly on the wire's x and took
nothing at the suite's zoom (the row measured nothing: its edge now lies ten units further);
row L23s compared a move's wires across a display and none (finding F1 below; it compares
the ends); row B2278-T1 read a comment of mine for a call without the word (it takes the
comment lines out); `test_startup_quiz` A9 (a tip's text 457 characters of 420; cut to 403).
The full regression was not run (the driver's).

### What changed that nobody asked for

- **A rectangle after an overshoot names its largest shape**, not the shape at the release
  (they take the same objects on the session's sheet; the largest is what the steps held).
  A rectangle that never came back names its last shape, as before the pass.
- **Where no one line gives a rectangle's end, the Command window no longer shows the
  rectangle's own `xschem select_inside` line**: it shows the one comment line with the
  count. Before the pass it showed that line and one per object. Card C24.
- **The usage sentence of `xschem select_inside`** with too few figures names the new words
  (T6). A script that compares that sentence byte for byte sees another sentence.
- **`xschem unselect_all own`** is a new word of an old command, and `xschem log_action
  -selection` a new word of a helper command; both are for xschem's own Tcl.
- **After a refused way down of the Descend form (not the busy window) the Command window
  shows two lines** it did not show: `xschem unselect_all` and `xschem select instance
  {<name>}` (T3, by the ruling).
- **The Descend form's door to a new tab or window, in a busy window, with the block's
  schematic away**, now says the busy sentence where it said the missing schematic's (T3).
- Nothing else found: the reader's probe of the older forms of `xschem select_inside`
  (`q2_cmd.tcl`) on this build and on Before: 36 forms
  (`p3/logs/q2_B2.out`, `q2_A2.out`): 23 answer byte for byte as on Before; 11 carry the new
  words (part 2's, as the page says); 2 are the refused calls with too few figures, which
  differ by the usage sentence alone.

### Files changed by this pass (on top of the lists above)

    src/callback.c  src/select.c  src/scheduler.c
    src/xschem.tcl  src/ase.tcl  src/ase_window.tcl  src/op_annot.tcl  src/property_form.tcl
    src/wave_viewer.tcl  src/startup_quiz_bank.tcl
    tests/headless/press_lines_2249.tcl
    tests/headless/test_rectangle_line_2251.tcl
    tests/headless/test_own_deselect_line_2278.tcl
    tests/headless/test_click_line_pick_distance_2250.tcl
    tests/headless/test_log_ends_as_session_2241.tcl
    doc/claude/issues/2251-*.md  doc/claude/issues/2278-*.md  doc/claude/issues/1620-*.md
    doc/new_tcl_commands.md  doc/claude/TEST_LESSONS.md
    doc/claude/left_1915_batch/receipts/R14-B-fix.md

`git status --short` in the copy: 34 lines (29 before the pass; the five more are
the Tcl files that hold a caller and were not touched before: `src/ase.tcl`,
`src/ase_window.tcl`, `src/op_annot.tcl`, `src/property_form.tcl`, `src/wave_viewer.tcl`).
No stash; HEAD `764c0bf5d`.

## Join

Whole for the item (both parts, the repair pass and the last pass); it takes the place of the
`## Join` of part 2 above, which is kept as it was written.

- **`src/callback.c` with item E** (E owns `handle_key_press()`, `abort_operation()`,
  `check_menu_start_commands()`, `toggle_stretch_cmd()`, the text's branch of
  `end_move_copy_logged()`; none is touched). After the merge each of these must answer the
  figure given:
  `/usr/bin/grep -c 'select_at_add = had_sel;' src/callback.c` -> 1;
  `/usr/bin/grep -c 'launcher_logged(own);' src/callback.c` -> 2, the first under the comment
  `/* launcher, no intuitive interface */`, the second under `/* launcher, intuitive_interface,
  only if no movement has been done */`;
  `/usr/bin/grep -c 'launcher_off_at_press(own);' src/callback.c` -> 1 (inside
  `launcher_logged()`);
  `/usr/bin/grep -c 'rect_line_begin();' src/callback.c` -> 3, all in
  `handle_motion_notify()`, each in front of a `select_rect(stretch, START,`;
  `/usr/bin/grep -c 'rect_line_way(stretch);' src/callback.c` -> 2 (the repair pass), both in
  `handle_motion_notify()`, each in the line in front of a `select_rect(stretch, RUBBER,`: a
  step of the rectangle that is not told to `rect_line_way()` is a shape the line cannot
  name;
  `/usr/bin/grep -c 'rect_line_end(ended_stretch);' src/callback.c` -> 1, in the
  `STARTSELECT` block of `handle_button_release()`, after its `rebuild_selected_array();`;
  `/usr/bin/grep -c 'rect_line_drop();  /\* issue 2251' src/callback.c` -> 1, in
  `handle_button_press()` behind `drag_sel_free();`;
  `/usr/bin/grep -c 'rect_line_given_up();' src/callback.c` -> 1, in `escape_terminal()`;
  `/usr/bin/grep -c 'rect_line_solve(1, stretch);' src/callback.c` -> 1 (in
  `rect_line_end()`) and `/usr/bin/grep -c 'rect_line_solve(0, 0);' src/callback.c` -> 1 (in
  `rect_line_given_up()`); `/usr/bin/grep -c 'log_one_selected' src/callback.c` -> 0.
  **`escape_terminal()` calls `escape_do(1, deselect)` once, as it did**; if E changed what
  that function does around the call, my lines before it (the three ints `deselect`, `rect`,
  `had` and the pointer `own`) and after it (the block behind the `xschem abort_operation 1`
  line) are to be kept round E's. **`rect_line_solve()` with `ended` 0 puts back
  `xctx->ui_state`, `xctx->lastsel` and `xctx->need_reb_sel_arr` as Escape left them** (its
  trials make the list of the selection anew): if E's repair of Escape's selection bit
  (finding F1 of part 2) lands, those three lines can go, and row L13's note with them. The
  statics `rect_base`, `rect_way_box` and their fellows stand between
  `log_selection_given_back()` and the comment of `net_hilight_click_logged()`.
  `log_one_selected()` of part 2 is gone (`rect_line_differs()` writes those lines).
- **`src/select.c`**: `sel_marks_walk()` stands in front of `unselect_all()`. A NEW FIELD THAT
  RIDES WITH A SELECTED OBJECT (as `selected_point[]` of a polygon does) must be taken into
  its walk, also into its `what == 3` arm (the repair pass: a polygon whose points alone
  differ is reported), or the rectangle's proof puts back less than it took.
- **`src/scheduler.c`**: `test_selflog_grep_guard` wants the name `log_action_stash_select_at`
  exactly ONCE in the file (my comments do not spell it), and `test_select_log_1620` row G4
  wants `log_action("xschem unselect_all` exactly twice there (the two `log_action_noecho(`
  beside them do not count). `/usr/bin/grep -c 'if(!strcmp(argv\[a\], "own")) own = 1;'
  src/scheduler.c` -> 1 (the `unselect_all` arm, which stands in `xschem_cmds_u()`); the
  quiz bank's proof reads that line and the line `if(own) log_action_noecho("xschem
  unselect_all"); else log_action("xschem unselect_all");`. **ITEM E ADDS A CALL IN THAT
  ARM** (a waiting stretch move is given up first, before the selection is let go): at the
  join it must stand for BOTH spellings, the call with the word `own` and the call without
  it, and for both forms of the draw argument: that is behind the loop that reads the words
  and in front of `if(have_dr)`, whose two branches each hold one `unselect_all(...)` call,
  and not inside a branch of an `if(own)`, which only chooses where the line is written. Rows
  B2278-M1 (with and without the word, the same selection let go) and B2278-C1 to C10 are
  the ones that would notice a call placed in one branch alone. The `log_action` arm has the
  new word `-selection` in front of its "flag without a value" branch. The `select_inside`
  arm's usage sentence names the new words (row K6; `test_select_inside_argc` asks only
  `*select_inside: usage*`).
- **`src/util.c`**: `test_snprintf_fmt_1608` compiles it alone against stubs; neither the new
  argument of part 1 nor `log_action_on()` needs a stub. Not touched by the repair pass.
- **The Tcl callers** (`/usr/bin/grep -c 'xschem unselect_all own'`): `src/xschem.tcl` 8,
  `src/ase_window.tcl` 2, `src/op_annot.tcl` 2, `src/ase.tcl` 1, `src/property_form.tcl` 1,
  `src/wave_viewer.tcl` 1; and outside `src/` (the last pass): `utils/toggle_pins_netlabels.tcl`
  2, `utils/select_same_cell.tcl` 1, `utils/cadence_nav.tcl` 1, `utils/find_helper.tcl` 1,
  `utils/apply_hilight.tcl` 1, `sky130A/sky130_procs.tcl` 1, `ihp-sg13g2/sg13g2_procs.tcl` 1.
  **A new proc of the tree that lets the selection go for its own work must give the word**
  (`xschem unselect_all own`) and be added to the list `procs` (in `src/`) or `helpers`
  (outside it) of group T of `test_own_deselect_line_2278`, or its line shows in the Command
  window (rows T2, T2b and T2c then say where; they scan `src/*.tcl`, `utils/*.tcl` and the
  two kits' helper files). A merge that brings back a call without the word in one of the
  fifteen procs turns row T1, in one of the seven helpers row T2c. `addpin::cycle_type` is
  the one proc with both spellings (`xschem unselect_all` over the empty sheet, `xschem
  unselect_all own` over an object, each on its own line: the rows count lines).
- **`src/xschem.tcl`**: three hunks beside the callers' word. `hi_descend_current`: the pair
  `xschem unselect_all own` and `xschem select instance $instname fast` inside `if
  {!$busy}`, and after `hi_descend_finish` the line `catch { if {[xschem get currsch] ==
  $lvl0} { xschem log_action -selection } }` where the way down was refused
  (`/usr/bin/grep -c 'xschem log_action -selection' src/xschem.tcl` -> 4: that call, the one
  of `hi_descend_newwin`, the one in the refusal branch of `open_sub_schematic` (the last
  pass: behind `newwin_door_taken_down`, whose answer is kept and given back; an error of
  it is raised again), and one comment). `hi_descend_newwin`: `if {$sure &&
  [newwin_busy_refusal $doorverb]} { return 0 }` in front of the line of
  `newwin_refused_first`, and `catch { xschem log_action -selection }` behind the `xschem
  select instance $instname fast` of its refusal branch. The items that own the way down
  (the suites of issues 1982, 2009, 2010, 2037, 2038, 2103, 2172, 2234): ran green on it
  with `--logdir` (the list under "What was run").
- **Item C (the replay)**: nothing of `replay_*` is touched; the four suites call
  `replay_action_log` and `replay_action_log_run` as they are. A replay that begins to show
  or to write lines while it runs writes them as the commands of its lines do (a line
  `xschem unselect_all` of a log has no word `own`, so it would be shown).
- **The quiz bank**: five entries of this item. `ctrl-press-line-takes-beside` and
  `click-line-carries-pick-distance` after `descend-line-names-view-and-copy` (topic `What
  the session log holds`, which then holds five, cap six); `rectangle-writes-its-line`,
  `escape-deselect-writes-its-line`, `own-deselect-line-file-only` behind them (topic
  `Session log: selections`, new, three). The proof of the first reads
  `select_at_add = had_sel;`; the proof of `rectangle-writes-its-line` reads
  `wr("xschem select_inside %s replace%s", box, how);` and `static double rect_way_box[4];`
  in `src/callback.c`; the proof of `own-deselect-line-file-only` reads the two lines of
  `src/scheduler.c` named above and `xschem unselect_all own` and `xschem log_action
  -selection` in the body of `hi_descend_current`.
- **`tests/run_regression.tcl`**: four suites of this item in both lists, in this order,
  before `headless/test_no_untitled_litter`: `test_ctrl_press_line_2249`,
  `test_click_line_pick_distance_2250`, `test_rectangle_line_2251`,
  `test_own_deselect_line_2278`. Not touched by the repair pass.
- **Look LC (O15)**: issue 2249's Limits and rows K3 and P5 say what a Ctrl click on one of
  several selected objects does today; if LC's look ends in a change of that click, P5 and K3
  turn with it.
- **A change of what a rectangle takes** (`select_inside()`, `select_touch()`,
  `select_rect()`): the line follows by itself (the proof calls the same two functions); a
  new way for a rectangle to END must call `rect_line_end()` or it has no line, and a new
  way for it to STEP must call `rect_line_way()` first.
- **The driver's row at the join of items B and E** ("a rectangle, Escape with the button
  held, Delete: the replay ends as the session", R14/DEBTS.md): the nearest of this item's
  rows is **B2251-L13** (a rectangle round V1's column given up by Escape before the
  release, `escape_deselects` off: what it had taken stays selected, the log holds the line
  of it, the replays end as the session; its note says that the Delete key after that Escape
  does nothing in the session today, finding F1 of part 2, which is item E's to repair), and
  beside it **B2251-L25** (the same Escape with `enable_stretch` on and an END taken). L13
  has the gesture and the replay and no Delete key: the join's row is L13 with `[list $DEL]`
  as its `further` steps, once E's repair makes the Delete key act after that Escape. The
  helper is `g_escend` of `tests/headless/test_rectangle_line_2251.tcl`.
- **The helpers outside `src/`** (`utils/*.tcl`, the kits' two files) are files the private
  tree holds too: a port takes the word `own` there only together with the `unselect_all`
  arm that reads it (an xschem without that arm reads `own` as the draw word 0: it deselects
  without drawing; issue 2278's Limits).

## Decisions that are the user's (the repair pass)

Open cards (the list of part 2 stands: O-B1, O-B3, O-B4, O-B5; O-B6 with a new sentence;
one new):

- **O-B6 (issue 2251, Open 3; row L22b), the sentence as ruling T10 asks for it.** An end
  of a wire or a shape, or some points of a polygon, that only a STEP of the rectangle took,
  on a way that is no one shape (the largest shape of the way takes something else of that
  object: the whole wire where the step took its end): no command names an end or a point.
  Built: the file says it in one comment line, the Command window's one line says it, and
  the replay has that object selected otherwise than the session. Cured by this pass and no
  longer part of the card: the way straight out and back, Ctrl let go before the button,
  Ctrl pressed only for the release, Escape in the middle, a polygon's corners on a straight
  way. Other: a new word of `xschem select` that names an end or the points, written behind
  the rectangle's line.
- **O-B7 (issue 2251, Open 4; ruling T9; older).** With `enable_stretch` on, the hand's
  rectangle takes the END of a LOCKED wire and a move then stretches the locked wire; the
  command `xschem select_inside ... stretch` takes nothing of a locked wire, so the replay
  does not. Built: neither is touched; the comment line says the replay differs. Options:
  the rectangle leaves a locked wire's end alone, as the command does; or the command takes
  it, as the rectangle does.

Confirm cards (choices I had to make to build at all):

- **C10, turned (ruling T5).** asked: a proc of the user's own that calls the command;
  built now: shown, as before the issue (it was: the file alone).
- **C9, turned with it.** asked: when is a deselect "xschem's own"; built now: the caller
  says so with the word `own` (it was: the command called from inside a Tcl proc).
- **C24** asked: what the Command window shows where no one line gives a rectangle's end;
  chose: ONE comment line with the count of objects selected after the rectangle and the
  count of the file's lines, and not the rectangle's own `xschem select_inside` line (the
  ruling says ONE line); other: the rectangle's line and the comment (two lines).
- **C25** asked: which of two lines stands where neither gives the end and both leave as
  many objects to name; chose: the one asked first (the largest shape where the steps took
  what they held, else the last shape); other: always the last shape.
- **C26** asked: the usage sentence of `xschem select_inside` (the reader's F6 names it as
  stale); chose: it names the new words; other: the sentence as it was, and the page says
  that it names `[0]` alone.
- **C27** asked: the name of the word xschem's own callers give; chose: the bare word `own`
  behind or in front of the command's `draw` argument (as `add`, `nodraw`, `replace` are bare
  words); other: a dashed option, or a mark in a Tcl variable that the caller sets round its
  call.
- **C28** asked: a refused way down of the Descend form whose refusal is the engine's;
  chose: the ruling's second sentence (the log writes what is selected after it, shown: the
  pair of `descend_stay_log_selection()`); other: keep the selection beside the block (a
  save and a putting back of the marks round the way down, and the form's own `xschem
  unselect_all` line held back until the way down has succeeded: that changes when the line
  of a successful way down is written, so it was not built in a repair pass).
- **C29** asked: which shape is asked first; chose: the largest shape of the way where the
  steps took what they held (an overshoot then costs one trial, as the plain rectangle), the
  last shape otherwise; other: always the last shape first (the ruling's order of words;
  it costs a second trial at every overshoot: about 50 ms more on the made-up sheet).

## Gaps I know of (the repair pass)

1. **T3, the engine's refusals: the selection beside the block is still let go** (older; the
   log now says so and the replay ends as the session). Card C28 names what keeping it
   would take.
2. **A polygon whose every point a step took, where the largest shape holds the polygon
   whole** (the reader's `Q1 UST shapesback`, `enable_stretch` on): the marks differ (all its
   points taken one by one against the whole polygon), so no one line "gives the end", the
   lines go to the file with the comment and the Command window shows the count line; a move
   after the replay is the same as the session's (`same=1` in the reader's probe). The
   comment's words are true of the marks and say more than the effect.
3. **The stock profile's move of a stretched end** draws its wires otherwise in a fresh
   xschem than in the session (two right-angled wires against one slanted; row L23s compares
   the ends and that the wire went along). CORRECTED in the last pass: the cause is which
   profile the process ran first, not the display (finding F1 below, as corrected).
4. **The Descend form itself** (its window, its `OK` button) was not driven: the rows call
   the procs its button runs, as the reader's did.
5. **No look card**: what the Command window shows at a rectangle changed again (one line;
   the count line where no one line gives the end). Not rehearsed at 1366x768 by me in this
   pass as a picture; what is shown was counted in the user's form (under "The user's form"
   below): one line at each of the two gestures.
6. The receipt of part 2 above is kept as written except the one name ruling T6 corrects
   (`xschem_cmds_u()`); its figures (39 and 24 rows, the lines of L10 and L22) are those of
   its own state.

## Findings (the repair pass)

### F1 LOW, beside, older: the stock profile's move of a stretched end depends on which profile the process ran first (corrected in the last pass: I had named the display)

Gap 3. Seen in row L23s: after `xschem move_objects 10 10` the session has
`{200 -100 210 -100} {210 -100 210 -20}` and the label `l3` at 210 -90; the fresh xschem has
`{200 -100 210 -20}` and `l3` at 201.385 -88.9231. The selections are the same.
**The cause, as the closing reader measured it on four arms** (its probe `c6_f1.tcl`, logs
`c6_{A,B}_{gui,nogui}.out` in its folder `Bv/c2/logs`): with the stock profile as the FIRST
profile of the process the move gives the one slanted wire and `l3` at 201.385 -88.9231; with
the stock profile set AFTER the Cadence profile in the same process it gives the two wires
and `l3` at 210 -90. The same with and without a display, the same on the build before the
item and after it. So it is what the Cadence profile leaves set and the stock settings line
does not put back, not the display: my session ran the Cadence rows first, the fresh xschem
did not. My first write-up named the display without having varied it; that was wrong. The
move itself is older and beside (a label off the grid). `doc/claude/TEST_LESSONS.md` and the
comment at row L23s say it this way now.

### F2 LOW, older (the reader's F9): the end of a locked wire

Card O-B7. Measured on Before (`p3/logs/q1_B_UST_locked.out`) and on the repaired build
(`q1_A_UST2.out`, the one row of 39 that is `same=0` there): with `enable_stretch` on the
hand's rectangle takes the end of the wire `N 300 300 400 300 {lock=true}` and a move turns
it into `{310 300 310 310}` and `{310 300 400 300}`; the command of the line takes nothing of
a locked wire. The file says so in the comment line. Which is right is the user's.

## What the driver must decide (the repair pass)

1. Card C28 / gap 1: whether keeping the selection at the engine's refusals of the Descend
   form is wanted (it changes when the line of a successful way down is written), or the
   log's two lines are the end of it.
2. Card C24: one line shown (built) or the rectangle's line beside the count line.
3. Card O-B7 goes to the page (T9); O-B6 with its new sentence.
4. Gap 5: whether the Command window's new lines at a rectangle want a look card.
5. The full regression (not run by me).

## About my own runs (the repair pass)

- Every start behind `sh /home/analog/gbs15/R14/ok_to_run.sh`, niced (`nice -n 15 ionice -c
  3`), `TMPDIR=/home/analog/t14/b2`, `env -u DISPLAY AUDIT_DISPLAY=private`, each with a
  `timeout`, one process tree at a time (each chain of runs was started when the one before
  had ended); `make -C src` serial, three times (`p3/logs/make1.txt` to `make3.txt`: rc 0, no
  warning in a file of mine). No `kill`, `pkill` or `killall`.
- Before's probes ran from `/home/analog/g14wb` (its own binary and Tcl, as the reader ran
  `/home/analog/g13trunk`), with everything they write in `p3/` and `/home/analog/t14/b2`;
  `git -C /home/analog/g14wb status --short`: 0 lines before and after.
- `/tmp/Xschem.log*`: the newest is of 13 December 08:49:50, the same file as before the
  pass. Every start of mine had `--nolog` or a `--logdir` of its own.
- `/tmp/xschem_emergencysave_*`: 59 folders dated 12:31 to 12:40 of 13 December appeared
  while the pass ran (1 at 12:31, 3 at 12:36, 50 at 12:37, 5 at 12:40:11 to 12:40:12). In
  none of those moments did a start of mine run an xschem (12:31 and 12:36: I was writing
  code; 12:37:04 to 12:37:17: my `make`; my first probe started at 12:38:31, the first chain
  ended at 12:39:23 and the second began at 12:40:21). None appeared while my runs of
  `test_home_isolation` (12:51) and `test_registered_banner_1626` (12:52) ran. I removed
  none.
- The guard never waited in this pass (no `HOLD` stood from 12:28 to 13:02, the load stayed
  under 14): waited 0 s.
- At the end: `/home/analog/t14/b2` is empty; autosave files in the copy (`*~.sch`, `*~.sym`,
  without `tests/headless/.scratch`): 1, the same file as before (ruling R5's); `git status
  --short`: 34 lines, no stash; the copies of the user's settings made for the user-form
  chain (`p3/uf/home.*`) were removed after each start.
- No write and no removal of mine was refused.

## The user's form (the repair pass; 1366x768, the user's start line, a copy of the user's settings)

`/home/analog/gbs15/R14/B/p3/uf/chain.sh <tag> /home/analog/g14b <case>` (part 2's chain with
two cases added): one start records the gesture by the hand's events with `--logdir` and
counts what the Command window is told while it runs, a second start on a fresh copy of the
sheet replays the log's lines through `replay_action_log_run`; the ends are compared, then
the Delete key is pressed in both and the ends compared again. The bench of part 1's chain
(26 devices, 11 wires); `incremental_select` on and the crosshair on (the user's settings).
Verdicts: `p3/uf/logs/chain_all.txt`.

- **A rectangle dragged out to the far corner of the window (18 objects selected there) and
  back round one device**: ONE line in the file and ONE line shown, `xschem select_inside
  ... replace nostretch` with the largest shape; the replay ends where the session ended,
  and the Delete key leaves 11 devices and 8 wires in both.
- **A rectangle with Ctrl held round a device, Ctrl let go before the button**: ONE line,
  shown, `... replace stretch`; the session has the device, its label and a wire's END; the
  replay ends where the session ended, also after the Delete key (24 devices, 11 wires).
- The four cases of part 2 again (a click and a rectangle; the same with Shift; a Ctrl
  rectangle on the empty sheet and a Ctrl drag; the crosshair's click replayed zoomed in):
  each replay ends where the session ended, also after the Delete key.

## Time (the repair pass)

By `date`: this pass ran from 12:28:06 to about 13:04 of 13 December 2026: about 36 minutes of
my own work of the 110. No hold stood and the guard did not wait: 0 minutes waited.

## The last pass

After the closing reading (`/home/analog/gbs15/driver/verify14_B4.md`: 0 HIGH, 1 MEDIUM older,
8 LOW) and the driver's rulings on it (`/home/analog/gbs15/R14/rulings14_B4.md`, V1 to V7).
Started 15:07:57, on the copy as it was handed back (34 status lines on `764c0bf5d`). The
sections above are kept as written except three places this pass corrects in place and marks:
finding F1 of the repair pass and its gap 3 (the cause), and `## Join` (brought up to date:
the place of item E's call in the `unselect_all` arm, the call sites outside `src/`, the
fourth `xschem log_action -selection`, the tip's proof, and which row is nearest to the
driver's row at the join of items B and E: B2251-L13, beside it L25).

### What each ruling became

- **V1 built (the reader's F1, MEDIUM, older).** The refusal branch of `open_sub_schematic`
  (Open in new tab / window) now writes what is selected after it: behind
  `newwin_door_taken_down` it calls `xschem log_action -selection`, the pair the Descend
  form's refusals write, shown. One branch. The teardown's answer is kept and given back; an
  error of it is raised again. Rows B2278-R5 (the block clicked, its schematic away) and
  B2278-R6 (R1 and the block selected, R1 first: the door is refused for R1, which stays
  selected): the replay ends with the session's selection and the Delete key after it loses
  the same device in both. Seen red first: `same` 0, the log's last two lines `xschem
  unselect_all`, `# declined: open_sub_schematic x1`. The busy window at this door is
  untouched. One slip of mine on the way, caught by those two rows before anything else ran:
  my first edit ended the branch with `return -options $o $r` on the options of a call that
  had ended normally, which does not leave the proc, so the door went on and wrote its own
  line `open_sub_schematic x1`; the branch now returns the answer plainly.
- **V3 built (the reader's F4).** The word `own` at the five call sites the ruling names
  (`select_same_cell`, `cadence::descend_instnames`, `find_helper::apply_selection`,
  `aphl::try_apply`, `sky130_sch_expand`) and at three more of the same family (card C30
  below): both calls of `toggle_pins_netlabels` and the other kit's twin `sg13g2_sch_expand`.
  Rows T2 and T2b now scan every Tcl file the tree ships and sources (`src/*.tcl`,
  `utils/*.tcl`, the two kits' helper files); new row T2c: each of the seven helpers gives
  the word and never calls without it. Driven: `select_same_cell` (U1),
  `cadence::descend_instnames {x1}` (U2), and of the three the reader only read
  `find_helper::apply_selection` (U3). Each red first (the line was shown once). Issue 2278's
  table lists them.
- **F9 with V3: NOT built, a Limit of issue 2278.** One call of the pair at the end of
  `select_same_cell` does not make the replay end as the session: the pair
  (`descend_stay_log_selection()`) is written only where exactly ONE device is selected, and
  that key selects every device of the cell. Measured in row U1: with two devices selected
  after the key, `xschem log_action -selection` writes no line. It takes a line for each
  device, or a line of the key's own: more than one call, so by the ruling it is not built.
- **V4 built (the reader's F5).** `addpin::cycle_type` asks `xschem object_at` at the pointer
  before it lets the selection go: over the empty sheet it calls `xschem unselect_all`
  without the word (shown, as before the batch), over an object `xschem unselect_all own`
  (the file alone) as it did. Rows: C3 (the proc, pointer over nothing) TURNED to "shown
  once"; C3b the press itself (R1 selected, Ctrl + middle button over nothing: the file
  gains `xschem unselect_all` alone and it is shown once), both red first; C3c the same
  press over V1 and C3d over an input pin placed for the row (its type is cycled): the
  deselect is the file's alone, as it was (controls, green before and after this pass).
- **V6 done.** F6 a: the tip `own-deselect-line-file-only` now asks about the form's `OK`
  that TAKES YOU DOWN, and its explanation says that a refused way down shows two lines; its
  proof also reads `xschem log_action -selection` in `hi_descend_current`. F6 b: the cause
  of my finding F1 is corrected in this receipt (in place, marked), in
  `doc/claude/TEST_LESSONS.md` and in the comment at row L23s: which profile the process ran
  first, not the display. F6 c, d, e: issue 2251 says the largest-first condition as the code
  has it (`incremental_select` on AND the rectangle dragged to the right or taking what it
  touches), says that the pane shows the count line in place of the rectangle's line where
  no one line gives the end, that the count is of the objects selected AFTER the rectangle,
  and that the "keep an end or points" comment is said from the marks and can say too much.
  F7: no comment this item added to a source file names a pass, a ruling or a reader any
  more (`git diff -U0 -- src utils sky130A ihp-sg13g2 | /usr/bin/grep '^+'` searched for
  those words: none), and the rows' own texts of the item's suites neither; every card has
  its way back (below); the look card is written (V7). F8: below, "The rows".
- **V7 done**: `/home/analog/gbs15/R14/cards/B_look.md`, typed once in the user's form; what
  stood in the pane is under "The look card, as typed" below.
- **V2, papers only.** The reader's figures are in issue 2251's Limits ("What the release
  costs") and here:

  | sheet | way | after | before the item |
  |---|---|---|---|
  | the tree's largest (6,306 selected) | whole, plain | 22.5 ms | 12.9 ms |
  | | out and back | 19.6 | 9.6 |
  | | L-way | 26.1 | 12.4 |
  | | Alt L-way | 9.4 | 4.6 |
  | | classic look, L-way | 20.8 | 8.5 |
  | made-up (4,000 devices, 4,080 wires, 4,000 texts) | whole, plain | 89.2 | 54.9 |
  | | out and back | 83.5 | 51.1 |
  | | L-way (1,841 file lines, 1 shown) | 89.2 | 50.7 |
  | | Ctrl let go early, L-way | 108.5 | 49.5 |
  | | Shift, L-way | 113.1 | 48.3 |
  | | Shift, Ctrl let go early, L-way | 147.3 | 49.2 |
  | | **Alt L-way (1,851 file lines, 46,956 bytes)** | **219.5** | **24.1** |
  | | classic look, Ctrl let go early, L-way | 97.2 | 20.9 |
  | `show_all_syms.sch` (1,287 devices, the tree's most) | whole, plain | 2.4 | 0.8 |
  | | Alt L-way | 27.2 | 3.2 |

  Medians of 9 releases, the user's profile with the crosshair (the reader's probe
  `c4_time.tcl`, its logs `big_c4_{A,B}_s{1,2,3}_i{1,0}.out`); not run again by me. With
  `incremental_select` off: the tree's largest whole 20.1 / 10.8; made-up whole 92.1 / 49.8,
  L-way 51.3 / 28.0, Alt L-way 186.6 / 18.8. Read: the release costs about twice the time
  before the item; the unselecting rectangle on an L-shaped way is the worst case, 27 ms
  against 3 ms on the tree's sheet with the most devices and 220 ms against 24 ms on the
  made-up one. My own table above did not have the Alt way. **No count bounds it**: the cost
  follows the objects on the sheet and the lines tried. Nothing built.
- **V5, papers only.** Issue 2251's Limits and card C29 (below) say it: the largest shape's
  one line, proved in the session's view, can replay otherwise at another zoom where its
  edge lies on the edge of a text (the reader's gesture `ob-textedge-z` of its probe
  `c1_rect.tcl`: the text's edge at 682.3755 at one zoom and 682.5188 at another, the line's
  edge at 682.433; 1 gesture of 29, in 4 of 5 profiles; the window was 0.14 sheet units).
  Before the repair pass the same way wrote the last shape and `xschem select text <n>`,
  which holds at any view. Nothing built; a card for the next batch is the driver's.
- **Cards C24, C28 and C29 stand as built.**

### The rows, and how each was seen red

`test_own_deselect_line_2278`: 38 rows with `--logdir` (it had 29), 9 without the session log
(8). `test_rectangle_line_2251`: 48 (47). Run `v_red` (15:16, the code as it stood in the
copy, only the rows changed): **10 FAILED (28 passed)** in the first, the second all green.

| row | what it holds | on the code as it stood |
|---|---|---|
| B2278-T1 (changed) | fifteen procs of `src/` give the word; `addpin::cycle_type` alone also calls once without it | red: `{14 addpin::cycle_type}` |
| B2278-T2, T2b (wider scan) | no unknown caller and no stray word in `src/`, `utils/`, the kits' two files | green (the helpers are listed as known; T2c asks the word of them) |
| B2278-T2c (new) | each of the seven helpers gives the word, never calls without; the calls without the word in all those files are two | red: all seven lacked the word |
| B2278-C3 (turned) | `addpin::cycle_type`, pointer over nothing: shown once | red: shown 0 |
| B2278-C3b (new) | Ctrl + middle button over nothing, the press itself: the file gains the line alone, shown once | red: shown 0 |
| B2278-C3c (new) | the same press over V1: file alone, the click's line shown, V1 selected | green (a control) |
| B2278-C3d (new) | the same press over an input pin: its type is cycled, file alone | a control; red at first for the row's own fault (the pointer stood ten units beside the pin: the snapped place was off it), green after the row was corrected, on the code before and after V4 |
| B2278-R5, R6 (new) | `open_sub_schematic` refused: the replay ends with the session's selection, Delete loses the same in both | red: `same` 0, the replay ended with nothing selected |
| B2278-U1, U2, U3 (new) | three helpers of `utils/` driven: the file gains the line, the pane does not | red: shown 1 each |
| B2251-L29 (new) | an unselecting (Alt) rectangle on a way that is no one shape: ONE line shown, the replays end as the session with the Delete key after | green (a gap of the reader's F8 closed, not a repair; red on the build before the item, which writes no line for a rectangle) |

On the build before the item (`/home/analog/g14wb`, `--logdir`, run `z_bf`): 2278 **21 FAILED
(17 passed)**: T1 D1 M1 M2 C1 C2 C3c C3d C4 C6 C8 C9 C10 R2 R3 R4 R5 R6 U1 U2 U3; rows C3
and C3b are green there, which is what V4 asks ("as on Before"). 2251 **39 FAILED (9
passed)**.

**The reader's F8, row by row.** Closed here: the sibling door (R5, R6); an unselecting
rectangle on an L-way (L29); a proc outside `src/` (T2c, U1 to U3); the comment at L23s.
LEFT, with no row: (1) a way down refused for a VIEW that is not there (the form's `OK`
with a view path that is away): the engine answers through a box that waits for an answer,
the reader's start stood at it until its `timeout`, and a row needs that box answered from
inside, which is more than a few lines; (2) K7, T2b, M7 and W9 stay green on the build
before the item (controls and a helper's own test, as the reader says); (3) for the nine
callers C1 to C10 the file's lines are the same before and after: the rows are red on the
build before only through the count of shown lines, which is the thing this issue changes;
(4) the four helpers not driven (`aphl::try_apply`, `toggle_pins_netlabels`,
`sky130_sch_expand`, `sg13g2_sch_expand`) are held by the word alone (T2c).

### What was run, on which arm, and what it said (the last state)

All after the last change of code and rows (`make` of 15:19:21, rc 0, no warning; one more
`make` at 15:44:24 after a comment's line break in `src/scheduler.c`, rc 0, and the six suites
and four fences again on that binary: `--logdir` 48, 38, 22, 28, 73, 48; `--nogui` and display 9, 9, 11, 5, 10, 5; `test_issue_stamp` 102, `test_startup_quiz` 740, `test_selflog_grep_guard` 392, `test_select_log_1620` 31 on `--nogui`: all PASS, 15:44 to 15:46). Verdict files `p3/logs/set_z_*.txt` and
`set_y_*.txt`; the script `p4/final.sh`.

| what | `--logdir` | `--nogui` | display |
|---|---|---|---|
| `test_rectangle_line_2251` | 48 | 9 | 9 |
| `test_own_deselect_line_2278` | 38 | 9 | 9 |
| `test_click_line_pick_distance_2250` | 22 | 11 | 11 |
| `test_ctrl_press_line_2249` | 28 | 5 | 5 |
| `test_log_ends_as_session_2241` | 73 | 10 | 10 |
| `test_log_pickup_and_clicks_2225` | 48 | 5 | 5 |
| the fences (16 suites) | 15 pass, 1 self-skip | 14 pass, 2 self-skip | 15 pass, 1 self-skip |
| the family (60 suites, `p3/family3.txt`) | 60 pass | 53 pass, 7 self-skip | 60 pass |

All PASS; nothing red, no `TIMEOUT`, no `NORESULT`. The six suites print one `skip:` line each
without the session log (their rows that read the log), as before.

- **The fences**, checks on `--logdir` / `--nogui` / display: `test_issue_stamp` 102 / 102 /
  102; `test_startup_quiz` 825 / 740 / 825; `test_home_isolation` 123 / 123 / 123;
  `test_no_untitled_litter` 29 / 28 / 29; `test_registered_banner_1626` 10 / 10 / 10;
  `test_selflog_grep_guard` 396 / 392 / 392; `test_select_inside_argc` 8 / 8 / 8;
  `test_select_log_1620` 34 / 31 / 34; `test_suite_watchdog_1403` 40 / 40 / 40;
  `test_placement_wire_gate` self-skip / 189 / self-skip (it needs `--nogui`);
  `test_select_at` 15 / self-skip / 15; `test_new_tab_door_writes_its_line_2171` 44 / 8 / 8;
  `test_pin_type_edit` pass on all three (the suite of Ctrl + middle button's pin cycle);
  `test_find_helper` 126 / 126 / 126; `test_apply_hilight_log` pass / self-skip (no Tk) /
  pass; `test_utils_install_0458` 13 / 13 / 13.
- **The family without a display**: the seven self-skips are suites that need a display
  (`test_select_at`, `test_cadence_drag`, `test_drag_keeps_selection`,
  `test_connected_drag_keeps_selection_0113`, `test_sod_rect_1902`, `test_calc_pick`,
  `test_rdw_keys_1245`).
- **Two older suites of the helpers**, run under xschem as their heads say, through the gated
  launcher without a display: `tests/select_same_cell.tcl` and `tests/cadence_note_nav.tcl`:
  `all checks PASS` each (`p4/logs/tcase_*.out`). They are not in `tests/run_regression.tcl`.
- **Six more suites that call the helpers changed here** and are not in the family list, on
  `--logdir` / `--nogui` (run `x_hL`, `x_hN`, 15:48 to 15:49): `test_level_file_of_another_session_1999`
  89 / 58, `test_op_save_walk_keeps_mode_1926` 78 / 48, `test_op_values_stay_on_way_up_1953` 27 /
  25, `test_unused_attr_0970` 67 / 67, `test_walk_keeps_unsaved_edit_1936` 160 / 110,
  `test_wave_hilight` 196 / 139: all PASS.
- **The build before the item** (`/home/analog/g14wb`, `--logdir`): `test_own_deselect_line_2278`
  21 FAILED (17 passed), `test_rectangle_line_2251` 39 FAILED (9 passed).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (15:46:53, the last state). The four issue files of the item are
  stamped `tree=764c0bf5d`; `git -C /home/analog/dev/xschem-claude merge-base --is-ancestor
  764c0bf5d fluid-editing` answers 0 (COMMON point 116; read only).


### Cards: what was asked, what is built, and the way back

Open cards (the user's): as the repair pass left them (O-B1, O-B3, O-B4, O-B5, O-B6, O-B7);
none new, none closed. Confirm cards, each now with how to undo it:

- **C24** (one count line shown where no one line gives a rectangle's end). Way back: in
  `rect_line_solve()` (`src/callback.c`) the writer of the rectangle's own line is chosen by
  `best_d == 0 ? log_action : log_action_noecho`; with `log_action` alone the rectangle's
  line is shown beside the count line (two lines). Rows L11, L22b and L26 hold the count of
  shown lines and turn with it.
- **C25** (of two lines that leave as many objects to name, the one asked first stands). Way
  back: the comparison `d < best_d` in the same function keeps the first; preferring the
  last shape at a tie is one more condition there. No row pins a tie.
- **C26** (the usage sentence of `xschem select_inside` names the new words). Way back: the
  sentence in the `select_inside` arm of `xschem_cmds_s()` (`src/scheduler.c`) was
  `xschem select_inside: usage: select_inside x1 y1 x2 y2 [0]`; row K6 turns with it.
- **C27** (the word is the bare word `own`). Way back: the one comparison `!strcmp(argv[a],
  "own")` in the `unselect_all` arm of `xschem_cmds_u()` and the call sites (file by file
  under "The Tcl callers" in `## Join`); rows T1, T2b, T2c, M1, M2, the tip's proof and the
  page `doc/new_tcl_commands.md` turn with it.
- **C28** (a refused way down writes what is selected after it, shown). Way back: take out
  the three calls `xschem log_action -selection` (`hi_descend_current`, `hi_descend_newwin`,
  the refusal branch of `open_sub_schematic`) and the word `-selection` of the `log_action`
  arm; rows R2, R3, R5 and R6 turn (the replay then ends with nothing selected, as before
  the item).
- **C29** (the largest shape of the way is asked first where the steps took what they held).
  Way back: delete the block that swaps `area[0]` and `area[1]` in `rect_line_solve()`: the
  last shape is then always asked first, a second trial is paid at every overshoot (about
  50 ms more on the made-up sheet), and no row's verdict turns. **New words of this card
  (ruling V5):** with the largest shape first, a rectangle dragged out over the edge of a
  TEXT and back writes the largest shape's one line; that line is proved in the session's
  view, and at another zoom the text's box has another edge, so the replay can end without
  the text (1 gesture of 29 the reader drove, in 4 of 5 profiles; the window was 0.14 sheet
  units). With the last shape first that gesture wrote the last shape and `xschem select
  text <n>`, which holds at any view.

Choices of this pass that the rulings do not spell out (COMMON point 115):

- **C30** asked: which call sites outside `src/` get the word (the ruling names five).
  Built: eight, the five and three of the same family, both calls of `toggle_pins_netlabels`
  (one stands inside `xschem log_action -suppress push` and writes no line either way) and
  `sg13g2_sch_expand`, the twin of `sky130_sch_expand` in the other kit's file. Other: the
  five alone; rows T2 and T2c would then list the three as calls without the word. Way back:
  take the word off those three lines and out of the row's list `helpers`.
- **C31** asked: which files rows T2, T2b and T2c scan (the ruling: `src/*.tcl` and the
  `utils/` files). Built: those and the two kits' helper files (`sky130A/sky130_procs.tcl`,
  `ihp-sg13g2/sg13g2_procs.tcl`), because `sky130_sch_expand`, which the ruling names, lives
  there. Other: `src/` and `utils/` alone. Way back: one line of group T.
- **C32** asked: how `addpin::cycle_type` knows that its press only lets the selection go.
  Built: it asks `xschem object_at` at the pointer BEFORE the deselect (the read-only twin
  of `select_at`): over nothing the line is shown; over ANY object, a pin or not, the
  deselect is the file's alone and the click's own line is the one shown. Other: decide
  after the click (show the line where nothing is selected at the end). Way back: the one
  `if` in that proc.
- **C33** asked: where the pair of `open_sub_schematic` refused stands. Built: behind the
  door's `# declined:` line, so the log's last two lines say what is selected; also where
  the refused device is no block (row R6). Other: in front of the `# declined:` line.
- **C34** asked: which refusal the look card shows. Built: the Descend form's `OK` on a
  primitive cell (a way down the engine refuses with the settings as shipped, by hand,
  nothing changed on the sheet). Other: unsaved edits with the autosave off (it needs a
  setting typed first and an edit made).

### What changed that nobody asked for (the last pass)

- `utils/` and the two kits' helper files are changed for the first time by this item (seven
  files, one or two lines each and a comment). The private tree holds those files too: see
  `## Join`.
- A helper of `utils/` run by an xschem of before this issue reads `own` as the draw word 0
  (it deselects without drawing): issue 2278's Limits. The tree's helpers run with the
  tree's xschem.
- The tip `own-deselect-line-file-only` asks another sentence than it did (V6) and its proof
  reads one more line.
- Row texts of the item's suites lost their pass labels (the row names are unchanged):
  B2278-M1, B2278-R4, B2251-K7, L10, L13, L22, L28.
- `doc/new_tcl_commands.md`: the rows of `unselect_all` and `log_action -selection` name the
  helpers and the second door.

### Files changed by this pass (on top of the lists above)

`src/xschem.tcl` (`open_sub_schematic`, `addpin::cycle_type`, three comments),
`src/callback.c`, `src/scheduler.c`, `src/select.c` (comments alone), `src/startup_quiz_bank.tcl`
(one tip), `utils/select_same_cell.tcl`, `utils/cadence_nav.tcl`, `utils/find_helper.tcl`,
`utils/apply_hilight.tcl`, `utils/toggle_pins_netlabels.tcl`, `sky130A/sky130_procs.tcl`,
`ihp-sg13g2/sg13g2_procs.tcl`, `tests/headless/test_own_deselect_line_2278.tcl`,
`tests/headless/test_rectangle_line_2251.tcl`, `tests/headless/test_log_ends_as_session_2241.tcl`
(one comment), `doc/claude/issues/2251-*.md`, `doc/claude/issues/2278-*.md`,
`doc/claude/TEST_LESSONS.md`, `doc/new_tcl_commands.md`, this receipt. Outside the copy: the
card `/home/analog/gbs15/R14/cards/B_look.md` and my folder `/home/analog/gbs15/R14/B/p4`.

### The look card, as typed

`/home/analog/gbs15/R14/cards/B_look.md`, seven steps. Typed once in the user's form (the
start line on the tree's bench `tb_bandgap`, a copy of the user's settings, a private Xvfb
with openbox at 1366x768, `--logdir`); the probe `p4/look.tcl`, its log
`p4/logs/look_final.txt` (the last run: 15:46, after the last `make`). What stood there:

- **The windows**: the main window is 1307x1040 at +52+50, taller than the screen (the size
  of the user's settings); the Command window (`xschem CIW - <the log's path>`) is 659x292 at
  +353+245, UNDER the main window; the drawing area shows 671 rows of pixels. The block `x1`
  is on the screen whole, the three sources only with their upper halves: the card uses the
  block and the upper half of `V1`.
- **Alt+F5** (the key as the binding of `src/cadence_style_rc` reads it, state Mod1): the
  Command window is the top of the stacking order and its line holds the keyboard. Alt+F5
  itself adds `ciw_create` and `window 1 activated: CIW` to the pane, so the card tells the
  reader to look right above those two.
- **A click on `x1`**: the pane gains nothing at the click; after Alt+F5 it holds `xschem
  select_at 450 -470 -pick 16.89828749`.
- **A Ctrl click on `V1`** (with `x1` selected): `xschem select_at 240 -300 add -pick
  16.89828749`, `xschem select_at 240 -300 -pick 16.89828749`, `xschem select instance 4
  clear`; nothing is selected after it (as row B2249-K2 holds for today's Ctrl click).
- **A rectangle out and back round `x1`** (from (298,422) out to (1247,646) and back to
  (629,562) in the drawing area, all on the screen): 7 objects selected; the pane gains ONE
  line, `xschem select_inside 282.2932116 -536.9171909 1244.581535 -309.7806424 replace
  nostretch`.
- **The Descend form refused**: `V1` clicked, the key `e` (the user's settings bind the form
  to `e`), the form `Descend into V1` comes up at 723x206+344+452 (whole on the screen), its
  view `schematic`; its `OK` (the button `.hi_descend.b.ok`, invoked): still on the bench,
  `V1` selected; the pane gains the click's line, the sentence `Descend: not going down. 'V1'
  is not a block: its symbol is a 'vsource', and there is no sheet under it. Select a block
  (a symbol that has a schematic) and go down again. Nothing was changed.`, then `xschem
  unselect_all` and `xschem select instance {V1}`. A second `e` and `OK`: the sentence and
  the two lines again. The file holds two `xschem unselect_all` lines at each `OK` (the
  form's own and the pair's), the pane one.
- The sheet is not marked changed at the end (`modified 0`); the bench file of the scratch
  copy has the tree's md5.

Two things the typing taught, both in the card: with the key given as `<Alt-Key-F5>` the
private X server gave no Mod1 and the binding ran plain F5 (Apply highlight), so the key is
given with its state; and the form's key is `e` in the user's settings, not `E`. The first
two runs are kept (`p4/logs/look_try1.txt` to `look_try3.txt`).


## Gaps I know of (the last pass)

1. **A way down refused for a VIEW that is not there** has no row (the engine's answer waits
   in a box; the reader's start stood at it until its `timeout`). The other refusals of the
   engine (an autosave that cannot be written, another session's autosave file, an unreadable
   file, a file that is no schematic, a missing symbol) are not driven either; the pair is
   written by the same call for all of them.
2. **`select_same_cell` in a replay** (the reader's F9): not cured, a Limit of issue 2278.
3. **Four of the seven helpers are held by the word alone** (row T2c): `aphl::try_apply`,
   `toggle_pins_netlabels`, `sky130_sch_expand`, `sg13g2_sch_expand` were not driven.
4. **The release's figures are the reader's**, not measured again by me in this pass.
5. **The look was typed with made events**, not with a real pointer: the presses, the drags
   and the click on `OK` were given to the drawing area and the button as the events a hand
   makes, the keys Alt+F5 and `E` as Tk key events; the pane was read from its widget, and
   which window was in front was read from the window manager's stacking order. No picture
   was looked at by me. What the user's own X server does with Alt+F5 and with a click on a
   title bar is what the look is for.
6. **No full regression** (not mine to run).

## Findings (the last pass)

### F1 LOW, beside, older: `tests/cadence_note_nav.tcl` leaves an autosave file of its fixture in the tree

Run under xschem as its head says (through the gated launcher, without a display), the suite
passed and left `tests/buried_hilight/a~.sch` (143 bytes, 15:40:51) beside the fixture
`a.sch`, which is unchanged. The file is ignored by git (`*~.sch`), so `git status` does not
show it; I removed it, as my own run's litter (the count of autosave files in the copy is 1
again, ruling R5's). The suite is not in `tests/run_regression.tcl`, so the full regression
does not make that file; a hand run does, every time. Not this item's.

### F2 LOW, beside, older: Alt+F5 writes `ciw_create` into the session log

Seen in the look's typing: each Alt+F5 adds the line `ciw_create` to the pane and to the
log's file (the key's action is logged as a command). A replay of such a log brings the
Command window to the front at that place; nothing of the sheet changes. Not this item's;
the look card tells the reader to look above that line.

### F3 LOW, beside, older: `test_level_file_of_another_session_1999` leaves folders in `/tmp`

Run by `tests/headless/run_suites.sh`, the suite passed (89 checks with `--logdir`, 58 with
`--nogui`) and left 82 folders `/tmp/xschem_emergencysave_tb_*` behind (15:48:24 to
15:49:15, one `undo0` in each): the xschems it starts and ends hard leave their undo folder,
and that path does not follow `TMPDIR`. The full regression sweeps such folders; a run of
the one suite does not. Not this item's; I did not remove them (the round's standing rule).

## What the driver must decide (the last pass)

1. The reader's F9 (`select_same_cell` in a replay): a Limit now (the ruling's second
   branch); whether it becomes a card of the next batch.
2. Card C30: the word at three call sites the ruling did not name (both of
   `toggle_pins_netlabels`, `sg13g2_sch_expand`), or the five alone.
3. Gap 1: whether the refused way down for a view that is not there gets its row in the next
   batch (it needs the engine's box answered from inside a suite).
4. The helpers of `utils/` and the kits' files changed: they ride in the port to the private
   tree only together with the `unselect_all` arm (`## Join`, last point).
5. The 82 folders in `/tmp` of finding F3 (mine, left in place): whether they are removed.
6. The full regression (not run by me).

## About my own runs (the last pass)

- Every start behind `sh /home/analog/gbs15/R14/ok_to_run.sh`, niced (`nice -n 15 ionice -c
  3`), `TMPDIR=/home/analog/t14/b2`, `env -u DISPLAY AUDIT_DISPLAY=private`, each with a
  `timeout`, one process tree at a time; `make -C src` serial, twice (`p4/logs/make4.txt`, `make5.txt`: rc 0, no warning). No `kill`, `pkill`
  or `killall`. The guard never made a start wait in this pass (no HOLD stood; the load was
  between 6 and 10).
- The build before the item ran from `/home/analog/g14wb` (read only; `git -C
  /home/analog/g14wb status --short`: 0 lines).
- `/tmp/Xschem.log*`: the newest is `/tmp/Xschem.log.2` of 13 December 13:31:45, written
  before this pass began and not by a start of mine (every start of mine had `--nolog` or a
  `--logdir` of its own); unchanged at the end.
- `/tmp/xschem_emergencysave_*`: none was newer than the start of this pass at 15:46:53
  (`find /tmp -maxdepth 1 -name 'xschem_emergencysave_*' -newermt '2026-12-13 15:07:00'`: 0),
  after the closing runs and the look. **82 are mine**: `xschem_emergencysave_tb_*`, dated
  15:48:24 to 15:49:15, each with one file `undo0`, made by my run of
  `test_level_file_of_another_session_1999` on two arms (50 in the minute of its `--logdir`
  run, 32 in the minute of its `--nogui` run; finding F3 of this pass). Not removed: the
  standing rule of the round leaves those folders alone.
- The readers' folders (`Bv/r2`, `Bv/c2`) were read, nothing in them was run or written.
- Nothing was refused by the harness.
- **One file removed in the copy**: `tests/buried_hilight/a~.sch`, the autosave file that
  the older suite `tests/cadence_note_nav.tcl` left when I ran it (finding F1 of this pass).
- At the end: `/home/analog/t14/b2` is empty; the copies of the user's settings made for the
  look's starts (`p3/uf/home.*`) were removed after each start; autosave files in the copy: 1 (ruling
  R5's file, unchanged); `git status --short` in the copy: 41 lines (34 at the
  start; the seven more are the five files of `utils/` and the two kits' files), HEAD
  `764c0bf5d`, no stash; nothing committed.

## Time (the last pass)

Started 15:07:57 by `date`. The rows red first at 15:16; V1, V3 and V4 built and green at
15:17:43; the comments, the tip and the first `make` by 15:19:21; the closing runs 15:22:04
to 15:40:52 (the six suites, the fences and the family on three arms, the build before, two
older suites), with the papers written meanwhile; the look typed 15:41 to 15:46 (five starts
of about half a minute); the last `make` 15:44:24 and the six suites again until 15:46:06;
the end checks at 15:46:53; six more suites of the helpers 15:48 to 15:49; this section
written by 15:52. About 45 minutes of my own work of the 70. The guard made no start wait (0 s).



## The row where this item meets item E (by the driver, 13 December)

The second reader of item E's second part found that in E's copy alone, which writes no line for a
selection rectangle, "a rectangle, Escape with the button still held, the Delete key" deleted in the
session and nothing in the replay (E makes the Delete key act on what Escape leaves shown selected).
With both items joined the rectangle's one line makes the replay select what the session had selected.
Row `B2251-L13d` of `tests/headless/test_rectangle_line_2251.tcl` holds these steps: the session loses
V1 and its two labels and the replay of its log ends as the session did. Seen red on this item's own
build without item E (`XSCHEM=<this item's copy>/src/xschem`, the `--logdir` arm): `{1 0 0 0}` where
`{1 1 1 1}` is expected, because there the Delete key after Escape does nothing. Green on the joined
build on the three arms.

In the arm of the command `unselect_all` (`src/scheduler.c`) item E's call `stretch_wait_given_up(0)`
stands in front of this item's loop over the words, so a waiting stretch move is given up for both
spellings of the command, with and without `own`.
