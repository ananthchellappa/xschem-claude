# R15-U: four small older things met beside the round's work (issues 2339 to 2342)

Item U of the fourth batch of the twelfth round. Builder's receipt, 17 December 2026. Base
`34711dd9f` (the copy `/home/analog/g15u`); the issue files' stamps name `2f2021efd`, the user's
tree as it stands (`34711dd9f` is not an ancestor of `fluid-editing`). Probes, logs and pictures:
`/home/analog/gbs15/R15/U/`. Nothing is committed. The first hand-over changed no C file; the
repair pass after the second reading changed one (`src/xinit.c`, issue 2343) and the copy was
built again (see "Runs at the end of the repair pass"). The repair pass and issue 2343 have
their own sections at the end; where they and the sections before them differ, they hold.

**Procs added:** `geom_cut_to_screen` (`src/xschem.tcl`, issue 2339).
**Procs changed:** `set_geom` (one line, issue 2339); `show_infotext` (issue 2340);
`main_window_close` (one arm) and `form_holds_question` (the cure's words at the button)
(issue 2341), all in `src/xschem.tcl`; `::menu_pick_begins_gesture` (`src/action_registry.tcl`,
issue 2342). No argument list changed.
**Repair pass:** `store_geom` (a move alone keeps the saved size) and `geom_cut_to_screen` again
(issue 2339); `main_window_close` again (one call: the pressed window's own status line, issue
2341), in `src/xschem.tcl`. **C functions** (`src/xinit.c`, issue 2343): `compare_schematics()`
changed; `compare_file_not_there()` added (static), with the file-static flag
`compare_gave_up_at_chooser`. A fifth suite, `test_compare_with_no_file_gives_up_2343`
(registered, both lists), and a fifth issue file.
**Last small pass:** `compare_schematics()` again (the load inside it raises no box and is the
test for every name); `compare_file_not_there()` and the flag `compare_gave_up_at_chooser` are
gone; the command of the entry Highlight > `Set schematic to compare and compare with` in
`build_widgets`' menu (`src/xschem.tcl`) and in the palette's table (`src/actions.csv`, one
row). See "Last small pass (17 December)" below.
**Other files:** `src/startup_quiz_bank.tcl` (two new questions, the `why` of two older ones and
the `q` of one corrected); `tests/run_regression.tcl` (four lines in each list, before
`test_no_untitled_litter`); four new suites; row `K4-2265` of
`tests/headless/test_close_quit_say_form_up_2265.tcl` turned; four new issue files; a pointer
sentence in the issue files 1955, 2321 and 2265.

## What is built

### Thing 1, issue 2339: a schematic window restored larger than the screen is cut to the screen

**Today, measured first** (my copy before the edit; the user's start line
`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
from the copy's root, started in place of the binary by `tests/headless/gated_xschem.sh`; a copy of
the user's settings of 17 December as HOME, whose `geometry` file holds `1307x1040+620+240` for the
bench; tabs on; a private Xvfb; logs `reh/logs/today1_*.txt`, pictures `reh/shots/today1_*_A.png`):

| screen | window manager | the schematic window | its status line |
|---|---|---|---|
| 1366x768 | openbox | `1307x1040+51+0` | rows 1069 to 1090 of 768: past the lower edge |
| 1920x1080 | openbox | `1307x1040+620+0` | rows 1069 to 1090 of 1080: cut by the lower edge |
| 2560x1440 | openbox | `1307x1040+620+240` | rows 1309 to 1330 of 1440: whole |
| 1366x768 | none | `1307x1040+51+30` | rows 1079 to 1100 of 768: past the lower edge |

The card's Today holds. "The screen" as the product reads it (`screen_room`) is the whole X screen
in all four; openbox reports the same as its work area (`_NET_WORKAREA` 0,0 to the screen's size:
it has no panel). No panel program is installed on this machine (`tint2`, `lxpanel`,
`xfce4-panel`, `polybar`, `fbpanel`: none): a screen with a panel was NOT measured.

**Built.** `geom_cut_to_screen` (new, beside `geom_inside_screen`, the rule of issue 1955) and one
line in `set_geom`, which asks it for the main window before it asks `geom_inside_screen` for the
place. Each axis for itself: an axis that is not inside at its saved place (by issue 1955's
tolerance) and whose span with border, title bar and menu bar is longer than the screen is made
as long as what the screen leaves after them and after a task bar's height (48) at the lower edge.
The saved line of the file is not rewritten: issue 1955's note (`::geom_brought_inside`) holds the
whole saved geometry, and `store_geom` writes it back while the window is where `set_geom` put it.

**After** (`reh/logs/after1_*.txt`, `reh/shots/after1_*_A.png`):

| screen | window manager | the schematic window | its status line | the bench's line in the file after the run |
|---|---|---|---|---|
| 1366x768 | openbox | `1307x660+51+0` | rows 689 to 710 of 768: whole | `1307x1040+620+240` |
| 2560x1440, the same HOME right after that run | openbox | `1307x1040+620+240` | rows 1309 to 1330 of 1440: whole | `1307x1040+620+240` |
| 1920x1080 | openbox | `1307x972+620+0` | rows 1001 to 1022 of 1080: whole | `1307x1040+620+240` |
| 1366x768 | none | `1307x652+51+30` | rows 691 to 712 of 768: whole | `1307x1040+620+240` |
| 1920x1080 | none | `1307x964+620+30` | rows 1003 to 1024 of 1080: whole | `1307x1040+620+240` |

The sweep of the other windows of that start at 1366x768 (`reh/logs/after1_768_more.txt`): the
Command window rows 245 to 537, the Library Manager rows 303 to 763, the ASE-L session window
(Tools > `Launch ASE-L`) rows 55 to 601: each whole on the screen. The Waveforms window was not
opened; nothing was built for any of them.

**Rows red first** (`logs/red_2339_display.txt`, the suite on my copy before the edit, display
arm): 9 of 18 red: P1, P2, P3, P6, P7, P9, P12 (the rule), D1 (`rows 1069 to 1090 of 768`), D4
(`rows 1069 to 1090 of 1080`). Green before and after, as guards: P4, P5, P8, P10, P11, D2, D3, D5,
D6.

**Arms** (`logs/green_2339_*.txt`, and again in the family below): display 18 PASS, `--nogui` 12
PASS (skip D1 to D6: no window without a display), `--logdir` 18 PASS.

**Tip of the day**: new `main-window-larger-than-screen-is-cut` (topic `Starting up`, now at its
cap of six; its proof reads `geom_cut_to_screen` and the line in `set_geom`); the `why` of
`window-saved-place-inside-screen` said "The size is never changed": corrected.

**Look card** (rehearsed as typed at 1366x768 and 1920x1080 under openbox, steps 1 to 4, with File > `Quit Xschem` picked by the probe: `reh/logs/look1_768.txt`, `look1_1080.txt`, pictures `reh/shots/look1_*_A.png`; step 5 was measured in `reh/logs/after1_1440_same_home.txt`):

1. On a screen of 1080 lines or fewer (on the 2560x1440 screen nothing changes), from the root of
   the tree: `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
2. EXPECT: the schematic window is whole on the screen; its last line, the status line, is in view.
3. File > `Quit Xschem`.
4. `grep tb_bandgap ~/.xschem/geometry`. EXPECT: the line still reads `1307x1040+620+240`.
5. Start again on the large screen. EXPECT: the window at its large size.

### Thing 2, issue 2340: the ERC's Info window comes up and the keyboard stays where it was

**Today, measured first** (my copy before the edit; the user's start line on a scratch sheet with a
loose wire, real keys through XTEST on a private Xvfb; `reh/logs/today2_768.txt`,
`reh/logs/today2_768_nowm.txt`):

| | openbox, 1366x768 | no window manager, 1366x768 |
|---|---|---|
| after the key `n`: the keyboard | on `.infotext` | on `.drw` |
| the key `w` next | `ui_state` 0: nothing on the sheet | `ui_state` 65536: the wire tool |
| Escape next | closed the Info window | ended the wire tool |
| letters after a click that met the Info window | went into its text (`...u_loose.schquUu`) | the same |

The same under openbox at the menu bar's `Netlist` and at the View menu's tick. The card's Today
holds under a window manager; with none there was nothing to cure.

**Built.** `show_infotext`, the one proc every netlister and `xschem check_pin_names` show the
window through: it reads the widget that has the keyboard and whether the window is on the screen,
shows the window as before, and where the window was not up and a widget of XSCHEM had the keyboard
it starts the tree's own watch `ase::ui::kbd_back <widget> {} 0 0 [list .infotext]` (issue 2121).
Nothing else changed: the window, its place (issue 2156), its keys, the tick.

**After** (`reh/logs/after2_768.txt`, `after2_1080.txt`, `after2_768_nowm.txt`,
`after2_ase_768.txt`):

| | openbox 1366x768 | openbox 1920x1080 | no window manager 1366x768 |
|---|---|---|---|
| after `n`: the keyboard | `.drw`; the Info window up, top of the stack | the same | `.drw` |
| `w` next | `ui_state` 65536 | the same | the same |
| Escape next | `ui_state` 0; the Info window stays | the same | the same |
| `n` again with the window up | `.drw` | the same | the same |
| click on R1, `q`, a real click on OK, Delete, `u`, `Shift-u`, `u` | selected; the form closed; instances 5, 6, 5, 6 | the same | not driven |
| a double click in the Info text, `Ctrl-c`, Escape | the keyboard in `.infotext.f1.text`, the word `Info` selected and in the clipboard, the window closed, the keyboard on `.drw` | the same | not driven |
| the menu bar's `Netlist` (invoked by the probe) | `.drw`; `w` arms the tool | the same | not driven |
| View > Show / Hide > `Show ERC Info window` | the keyboard goes to the Info window, as before | the same | not driven |
| `xschem netlist -erc` typed in the Command window | the keyboard stays on `.ciw.c.e`; the next letter lands there | the same | not driven |

ASE-L's doors on the bench (`after2_ase_768.txt`): Netlist > `Recreate` and Simulation >
`Netlist and Run` with the keyboard in the ASE-L window: the Info window did not come up at either
(ASE-L's `xschem netlist` carries no `-erc`, which sets `show_infowindow_after_netlist` to `never`
for that call), the keyboard stayed in `.ase4`. The run had no state loaded and ended `Status:
Error` (`Undefined parameter [vcc]`); no ngspice was left running. Nothing was built there.

**Rows red first** (`logs/red_2340_display.txt`, before the edit, Openbox live): 4 red: N1 (the
proc does not name the watch), K1 `{1 .infotext 0}`, K2 `{0 0 0}`, K7 `{1 .infotext.f1.text}`;
green before and after: K4, K5, K6; `skip:` K3 (the plain display arm has no Command window).
One row of mine was wrong at its first green run: the suite runs with the default keys, where `w`
sets `ui_state` 1 and not 65536; `t_wire_tool` now reads both bits.

**Arms** (`logs/green_2340_*.txt`): display 7 PASS (skip K3), `--nogui` 3 PASS (skip K1 to K7),
`--logdir` 8 PASS, `AUDIT_WM=none` 4 PASS (skip K1 K2 K3 K4: no window manager is live). Every
row that reads the keyboard names the window manager it ran under.

**Tip of the day**: new `info-window-leaves-keyboard-where-it-was` (topic `Netlist names and
notes`, at its cap of six with it; its proof reads the watch's call in `show_infotext`).

**Look card** (rehearsed as typed, real keys and a real pointer, 1366x768, openbox:
`reh/logs/look2_768.txt`, picture `reh/shots/look2_768_L3.png`):

1. From the root of the tree: `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
2. Click the `+` right of the tab: an empty sheet `untitled.sch` is in front.
3. Pointer on the sheet, `w`, click, move right, click, Escape: one loose wire.
4. Press `n`. EXPECT: the `Info window` comes up with its report, in front.
5. Without clicking anywhere press `w`, click, move down, click, Escape. EXPECT: a second wire is
   drawn (before the change the `w` went to the Info window and nothing was drawn).
6. Click into the Info window's text and press Escape. EXPECT: the Info window closes.
7. Click on the sheet, `Ctrl-w`, answer `No`: the scratch tab is gone. File > `Quit Xschem`.

The key `n` writes `untitled.spice` into `~/.xschem/simulations` (in the rehearsal: of the
throwaway HOME); nothing else is written, and nothing of the tree is saved.

### Thing 3, issue 2341: the window frame's close button while a property form is up

**Today, measured first** (my copy before the edit; the user's start line on a scratch sheet, a
second tab made by command, a real click on the thing, the real key `q`, a real click on the close
button of the schematic window's frame; openbox, 1366x768; `reh/logs/today3_*_768.txt`):

| case | the button | in view |
|---|---|---|
| `v2`: the tab in front edited, `Edit Properties` up | nothing closed | nothing: status line and Command window unchanged |
| `text`, `wire`: the same with `Enter text`, `Edit Wire properties` | nothing closed | nothing |
| `sheet2`: the same with the sheet's `Text input` (moved aside by the probe: it lies over the button) | nothing closed | nothing |
| `v1`: nothing unsaved, the word `PROBE` typed in the instance's form | the tab in front CLOSED; the form with the word stayed up over the other tab's sheet | nothing |
| `v3` (the second reader's case): the other tab edited, the tab in front not, nothing typed | the tab in front closed; the form stayed up | nothing; the Command window gained `xschem new_schematic switch .drw ...` and `xschem exit` |
| `one`: one tab, edited (the button ends XSCHEM) | nothing closed | `Close the form `Edit Properties` first: nothing was closed (Quit)` (issue 2265) |

The card's Today holds, and one case is worse than the card says: in `v1` the tab went with a
typed value still standing in its form.

**What the forms let through.** `grab current` read empty with each of the four forms up; the
frame's button is the window manager's request (`WM_DELETE_WINDOW`), which no grab of Tk stops:
`main_window_close` ran under every one. The instance's form leaves the editor free (`xschem get
semaphore` 0); `Enter text`, `Edit Wire properties` and `Text input` wait (semaphore 2).

**Built.** One arm in `main_window_close`: `elseif {[form_holds_question close button]}` before
anything is given up, asked or closed on the road that closes the tab in front. In
`form_holds_question` the cure of the close's sentence is the door's own: `close the window again`
at `button`, `press Ctrl-w again` at the key as before. The rule itself (issue 2265) is unchanged.
Row `K4-2265`, which held the button "as it was: nothing is said", is turned to the new sentence
and now drives `main_window_close` itself. The `why` of the quiz question
`form-typed-not-lost-at-close` named the button only "where it ends xschem": corrected.

**After** (`reh/logs/after3_*_768.txt`):

| case | the button | in view |
|---|---|---|
| `v2` | nothing closed, nothing asked | status line and the form's own line (rows 630 to 653 of 768, whole): `Close the form `Edit Properties` first: nothing was closed (Close)`; Command window: `Close: nothing was closed, because the question about the unsaved changes cannot be asked while the form `Edit Properties` is open. Close that form first, then close the window again.` |
| `text`, `wire`, `sheet2` | nothing closed | the status line names the form; the Command window the whole sentence |
| `v1` | nothing closed; the word is still in the form | `Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Close)` in both places |
| `v3` | as before: the tab in front closes, the form stays up | nothing (DECIDE 3) |
| `one` | as before | Quit's line as before |

After each case File > `Quit Xschem` was picked with the form still up: Quit's own line (issue
2265), nothing closed; then Cancel in the form, and the real key `u` on the sheet.

**Rows red first** (`logs/red_2341_display.txt`, before the edit): 5 red: N1, B1, B3 (the tab
closed with the note in the form), B4, B6; green before and after: B2, B5, B7; `skip:` L1.
**Arms** (`logs/g3_*`): `test_close_button_says_form_up_2341` display 8 PASS (skip L1), `--nogui`
2 PASS (skip B1 to B7, L1), `--logdir` 9 PASS; `test_close_quit_say_form_up_2265` display 35,
`--nogui` 2, `--logdir` 37, all PASS.

**No tip-of-the-day question**: the topic `Closing a tab` is at its cap, and the question that
teaches this rule exists (`form-typed-not-lost-at-close`); its `why` now names the button.

**Look card** (rehearsed as typed, real keys and a real pointer, 1366x768, openbox:
`reh/logs/look3_768.txt`, pictures `reh/shots/look3_768_L4.png`, `look3_768_L9.png`):

1. From the root of the tree: `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
2. Click the `+` right of the tab; on the empty sheet `w`, click, move right, click, Escape.
3. Click the wire, press `q`: the form `Edit Wire properties` is up.
4. Click the close button (X) of the schematic window's frame. EXPECT: nothing closes; the status
   line reads `Close the form `Edit Wire properties` first: nothing was closed (Close)`.
5. Cancel in the form. Click the first tab (`tb_bandgap.sch`), click a device, press `q`, type a
   letter into the form.
6. Click the X of the frame again. EXPECT: the tab stays; the form's own line and the status line
   read `Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Close)`.
7. Cancel in the form. Click the tab `untitled.sch*`, click on the sheet, `Ctrl-w`, answer `No`.
   File > `Quit Xschem`.

Nothing of the tree is saved by these steps.

### Thing 4, issue 2342: opening the Command palette by its menu entry writes no line

**Today, measured first** (my copy before the edit; the user's start line on a scratch sheet, the
session log on, as it is in the user's form; `sweep/picks_sweep.tsv`, `sweep/session_sweep.log`):
a pick of Help > `Command palette` wrote the live line `command_palette`. Given again in a fresh
XSCHEM: with a display it left `.cmd_palette` up; with none it raised `invalid command name
"winfo"` (a replay stops there).

**The sweep the brief asks for**: one file, `/home/analog/gbs15/R15/U/sweep/SWEEP.tsv`: all 292
entries of the menu bar, each with its command; 112 picked once, 180 not picked, each with its
reason: 86 ticks and radio entries (their line is the setting's value, issue 2327), 1 grey, and
93 by my own filter, which is wide (40 start another program or a window with menus of its own,
ASE-L, the OP Analyzer and the Waveforms window among them; 27 change the session's interface
for the picks that follow; 15 write a picture; 7 write or delete a file; 2 open a sheet named in
the settings; 2 end XSCHEM or close a sheet). 95 distinct live lines were written; each was given
again in a fresh XSCHEM with a display (the user's form; `sweep/replay_display.tsv`) and with
none (`--nogui`; `sweep/replay_nogui.tsv`). 29 lines left a window up, 21 stopped the replay
with no display; 32 entries have one fault or both.

**Built.** `::menu_pick_begins_gesture` (the wrapper's one switch, issue 2045) answers 1 for
`command_palette [window]`, and for the three entries that showed the SAME fault (a window that is
only read, left up at a replay, and a stop where no display is): `about` and
`textwindow <file>.help ro` (Help > `About XSCHEM`, `Help`, `Keys`). No special case in the
writer. The other 28 entries are named in the issue's Open 1 and in F4, not built.

**After** (`reh/logs/after4_pick.txt`, `after4_replay_d.txt`, `replay_after4_nogui.txt`,
`sweep/session_after4.log`): a wire by hand; a real click on `Help` in the menu bar and on its
entry `Command palette`: the palette up, the keyboard in `.cmd_palette.q`, the log's lines since
the start `{xschem wire 580 -20 640 -20}` only; `undo` typed and Return: the wire gone, the line
`xschem undo`; one key further on: Shift-u (wires 2, `xschem redo`), `u` (wires 1, `xschem
undo`). That log given again in a fresh XSCHEM with the same sheet: with a display 5 live lines,
none raised, no palette up, no other window, wires 1 as the session ended; with no display the
same. Delete and the key `q` were not pressed after this gesture (it leaves the sheet alone).

**Rows red first** (`logs/red_2342_final_--logdir.txt`: the suite as handed back, run with
`XSCHEM_SHAREDIR` on my kept copy of the Tcl before any edit): 7 red: N1, N2, P0, P1, P2, P4, P5;
green before and after: P3 (the key writes no line). Two rows of mine were wrong at first: the
suite's own palette row ran `xschem wire <numbers>`, which writes no line from the palette (F3),
and `xschem select_all` writes one only when something is there to select; both corrected before
the green runs.
**Arms** (`logs/g4_*`): `--logdir` 8 PASS, display 3 PASS (skip: the log is off there),
`--nogui` 2 PASS (skip: no menu). `test_key_setting_value_in_log_2327` 44,
`test_menu_tick_value_in_log_2327` 43, `test_u_gives_up_a_line_or_a_shape_2045` 185 on
`--logdir`: all PASS.

**No tip-of-the-day question**: nothing a designer does or sees at the palette changes; the line
that is gone was read only by a replay.

### The family at the end, three arms

Each start through the guard, niced, one at a time, on a private Xvfb with openbox, `TMPDIR` my
own folder (`logs/family.txt`, `logs/fam_*`, `logs/fam2_*`, `logs/fam3_*`). The figure is the
count of checks.

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_restored_window_cut_to_screen_2339` | PASS 18 | PASS 12 (skip lines 1) | PASS 18 |
| `test_info_window_keeps_keyboard_in_sheet_2340` | PASS 7 (skip lines 1) | PASS 3 (skip lines 1) | PASS 8 |
| `test_close_button_says_form_up_2341` | PASS 8 (skip lines 1) | PASS 2 (skip lines 1) | PASS 9 |
| `test_palette_menu_entry_writes_no_line_2342` | PASS 3 (skip lines 1) | PASS 2 (skip lines 1) | PASS 8 |
| `test_window_opens_inside_screen_1955` | PASS 36 | PASS 18 (skip lines 1) | PASS 36 |
| `test_close_quit_say_form_up_2265` | PASS 35 (skip lines 1) | PASS 2 (skip lines 36) | PASS 37 |
| `test_short_line_where_you_look_2321` | PASS 40 | PASS 7 (skip lines 1) | PASS 38 (skip lines 1) |
| `test_key_setting_value_in_log_2327` | PASS 42 (skip lines 1) | PASS 2 (skip lines 6) | PASS 44 |
| `test_menu_tick_value_in_log_2327` | PASS 40 (skip lines 1) | PASS 6 (skip lines 4) | PASS 43 |
| `test_log_lines_replay_as_the_session_went_2232` | PASS 8 (skip lines 9) | PASS 9 (skip lines 8) | PASS 62 (skip lines 1) |
| `test_startup_quiz` | PASS 910 (second run, after the tip's text was cut to its budget) | PASS 825 (second run, after the tip's text was cut to its budget) | PASS 910 (second run, after the tip's text was cut to its budget) |
| `test_home_isolation` | PASS 123 | PASS 123 | PASS 123 |
| `test_issue_stamp` | PASS 102 | PASS 102 | PASS 102 |
| `test_no_untitled_litter` | PASS 31 (skip lines 1) | PASS 30 (skip lines 2) | PASS 31 (skip lines 1) |
| `test_ase_saved_results_1705` | PASS 98 | PASS 85 | PASS 98 |
| `test_registered_banner_1626` | PASS 10 | PASS 10 | PASS 10 |
| `test_info_window_in_view_2156` | PASS 10 | PASS 1 (skip lines 1) | PASS 10 |
| `test_run_keyboard_stays_2121` | PASS 32 | PASS 5 (skip lines 1) | PASS 32 |
| `test_u_gives_up_a_line_or_a_shape_2045` | PASS 166 (skip lines 2) | PASS 166 (skip lines 2) | PASS 185 |
| `test_close_button_tab_asks_2050` | PASS 12 | PASS 0 (skip lines 1) | PASS 12 |
| `test_tab_close_under_quit_form_2105` | PASS 16 (skip lines 1) | PASS 0 (skip lines 1) | PASS 17 |
| `test_palette` | NORESULT | NORESULT | NORESULT |
| `test_clone_canvas_bindings` | PASS 3 | NORESULT | PASS 3 |
| `test_keybindings_help` | PASS | NORESULT | PASS |

`test_startup_quiz` was red at its first display run (row A9: the `why` I had lengthened in
`window-saved-place-inside-screen` was 472 characters, over its budget of 420); the text was cut
and the suite run again on the three arms: green. `test_palette` is an older smoke script that
prints no verdict line on any arm, and `test_clone_canvas_bindings` and `test_keybindings_help`
print none without a display; none of the three is registered, I added them to the family for
the palette. The fences of COMMON.md points 15 and 47 that apply (`test_ase_saved_results_1705`,
`test_registered_banner_1626`) are green; no ASE-L simulator choice and no fluid capture was
touched. After the family a comment in `show_infotext` lost three words: the suite of issue
2340 was run again on the three arms and `test_startup_quiz` on the display, green.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. No C file changed: no
build.

### Bounds

- Nothing is committed. `git status --short` of the copy: 8 files changed (`src/xschem.tcl`,
  `src/action_registry.tcl`, `src/startup_quiz_bank.tcl`, `tests/run_regression.tcl`,
  `tests/headless/test_close_quit_say_form_up_2265.tcl`, the issue files 1955, 2265, 2321), 9
  new (four suites, four issue files, this receipt).
- Time by `date`: 13:37 to 14:23 and 15:37 to 16:33 at the keys (about 100 minutes), and writing
  while the guard held. The guard held one queued run for 6000 s (the driver's HOLD, 13:55 to 15:37) and one for
  120 s.
- Every start of XSCHEM and of a suite went through the guard, niced, one process tree at a
  time, on a private Xvfb; none on the user's screen. Real keys and a real pointer (XTEST) only
  there. No `kill`, no sub-agent, no step refused by a permission check.
- `/tmp/Xschem.log*` listed before my first start and after my last: the newest,
  `/tmp/Xschem.log.9`, changed at 14:18:32; its header names the user's own session (the private
  XSCHEM in the design workarea). My starts wrote their session logs in `/home/analog/t15/u`
  (`TMPDIR`), which is empty again (each file removed by its whole path).
- Autosave files in the copy: 0 at the start, 0 at the end. No schematic of the tree was saved;
  the scratch sheets are in `/home/analog/gbs15/R15/U/sheets/`. The rehearsal HOME is
  `/home/analog/gbs15/R15/U/reh/home` (a copy of the user's settings; `~/.xschem` was only read).
- The sweep picked Help > Debug > `Start FLUID trace`, which left three empty trace files in my
  `TMPDIR` (removed), and the menu bar's `Netlist`, which wrote `u_top.spice` into the rehearsal
  HOME.

## Choices this brief does not spell out (asked; chose; others; undo)

1. **What the window is cut to** (2339). Chose: the screen less the margins issue 1955 keeps round a window it moves (a task bar's 48 below; a title bar's 30 above where the frame reads as nothing). Others: the bare edge of the screen. Undo: the `$bottom` and `$top` terms of `geom_cut_to_screen`.
2. **Which windows are cut** (2339). Chose: the main window only. Others: every schematic window `set_geom` restores (changes what `size_new_window` does today). Undo: the test `$win eq {.}` in `set_geom`.
3. **When an axis is cut** (2339). Chose: when it is not inside at its saved place (issue 1955's 16 pixels) and is longer than the screen with border, title bar and menu bar. Others: also when it only fails to leave room for a task bar. Undo: the two conditions in `geom_cut_to_screen`.
4. **The smallest window a cut may leave** (2339). Chose: 100 pixels an axis; below that the saved size is given back as before. Others: no floor. Undo: the floor line.
5. **Older issue files** (2339, 2341). Chose: one sentence in issue 1955 (Open 4) and in issue 2321 (Limits), two in issue 2265 (Limits, Open 1), each saying which issue settled the point. Others: leave them. Undo: delete the sentences.
6. **An existing tip that became untrue** (2339, 2341). Chose: the `why` of `window-saved-place-inside-screen` ("The size is never changed") and of `form-typed-not-lost-at-close` (the button "where it ends xschem") corrected in the same change. Others: none sound.
7. **How the keyboard is kept** (2340). Chose: the tree's general watch `ase::ui::kbd_back` (issue 2121): bounded at 1500 ms, joins a watch a run has under way, ends at a click. Others: a copy of the Results Display Window's hand-back at the first `FocusIn` (issue 1340), which with no window manager would wait for the user's own first click into the window and take the keyboard from it. Undo: the call in `show_infotext`.
8. **When the watch is begun** (2340). Chose: only where the Info window was not on the screen and a widget of XSCHEM had the keyboard. Others: at every show. Undo: the `!$up_` test.
9. **The View menu's tick and the window shown at the start** (2340). Chose: as before (the tick is the user's own pick of the window). Others: the same watch there. Undo: nothing built.
10. **Where the rule is asked** (2341). Chose: one arm in `main_window_close`, before anything is given up, asked or closed. Others: inside `close_schematic_window` at the door `button` (after a move under way was already given up). Undo: delete the arm.
11. **The cure's words at the button** (2341). Chose: `close the window again`, as Quit's sentence says at the same button. Others: `press the close button again`. Undo: the `again` line of `form_holds_question`.
12. **A form that holds nothing, on a tab with nothing unsaved** (2341). Chose: issue 2265's rule as it stands: the button closes the tab, as Ctrl-w does. Others: no tab closes under any property form. DECIDE 3.
13. **Issue 2265's Open 1 names the button beside the open question of issue 2050** (2341). Chose: built, as the brief orders: issue 2050 records the button's road as answered (`asctrlw`, as Ctrl-w), and Ctrl-w is under the rule; `Close tab` and File > `Close schematic` are untouched. DECIDE 4.
14. **Row `K4-2265`** (2341) held the fault ("nothing is said"). Chose: turned to the new sentence, and it now drives `main_window_close` itself.
15. **Which siblings get the switch** (2342). Chose: the three Help entries with the palette's fault in both halves. Others: the palette alone; the whole family of 32 (wrong cure for most: a value typed would stay out of the log). Undo: the first pattern of `::menu_pick_begins_gesture`.
16. **The pattern of a help text** (2342). Chose: `textwindow <file>.help ro` only: another file, or a help text opened to be edited, still writes its line (row N2).

## Gaps I know of

- **2339**: no panel program is installed, so a screen with a task bar was not measured; 2560x1440 only under openbox; the Waveforms window was not opened; the user's Windows X server was not measured.
- **2340**: Symbol > `Check pin names` read, not driven; the window XSCHEM shows at its start not driven; with no window manager only the first four steps were driven.
- **2341**: Ctrl-q was not pressed as a real key in the user's form (row B6 drives the three doors by their procs); `Edit Pin` and the two read-only viewers not driven at the button; tabs off not driven; no run with no window manager; what OK does in a form left standing over another tab's sheet (F2) was not driven.
- **2342**: 93 entries were not picked by my own filter, Help > `Show Keybindings` and `Keybindings (from table)` among them; the sweep's first pick (File > `New Schematic`) cleared the scratch sheet in memory, so the later picks ran on an empty sheet; the no-display replay gave the lines one by one to a `--nogui` XSCHEM, not through the replay door.
- The whole regression was not run (not mine to run).

## Findings

### F1: at the frame's button a tab closed with a typed value still standing in its form (2341, cured)
Today's case `v1`: nothing unsaved, a word typed into the instance's form, the button: the tab in front closed and the form stayed up over the other tab's sheet. The card named only the edited tab. Cured by the same arm (row B3).

### F2: a form that holds nothing is left standing over another sheet when its tab closes (2341, not cured)
Case `v3`, before and after: the tab in front closes under the form, and the form stays up over the sheet that is left. Ctrl-w does the same by issue 2265's rule (its row C5). DECIDE 3.

### F3: a command run from the palette leaves a line only where the engine writes one itself (2342, not cured)
`palette_run` writes no line of its own. Measured on the `--logdir` arm (`tmp4/p4.txt`): `xschem select_all`, `xschem undo`, `xschem netlist -erc` leave their line; `xschem zoom_full` (a real row of the palette), `xschem redraw`, `xschem unselect_all` and `xschem wire <four numbers>` leave none, where the menu's pick of the same entry writes it. As before the change. DECIDE 6.

### F4: 28 more entries of the menu bar write a line that brings up a window when given again (2342, not cured)
`sweep/SWEEP.tsv`, the issue's Open 1. Nine entries that ask one value write `input_line ...` with the variable unread: the value typed is not in the log, a replay asks again, and with no display it stops. The others: forms of settings, forms on the way to an edit or a load, three windows to look at whose line does not stop a replay. The cure is not "no line" for most. DECIDE 5.

### F5: XSCHEM ended `Aborted` (exit 134) twice, at its `exit`, after a sweep of the menus
The sweep's XSCHEM and the display replay's (`reh/logs/xschem_sweep.out`, `xschem_replay_d.out`) both ended `Aborted` at the probe's `exit 0`, after every line of their files was written; no other start of mine ended so (41 ended 0). Both runs had picked or given again many entries whose forms the probe then destroyed under them. Not narrowed to an entry; no file of the copy was written by either. DECIDE 7.

### F6: the cut also serves a sheet that takes the `untitled` line (2339)
The settings' line for `untitled.sch` is `1010x792+271+305`; a scratch sheet started at 1366x768 had its status line at rows 851 to 872 before the change (`reh/logs/today3_sheet2_768.txt`, run on the Tcl before any edit) and at rows 715 to 736 after it.

## What the driver must decide

1. **(2339) What the window is cut to, and which windows.** Built with issue 1955's margins (a task bar's 48 pixels stay free below the cut window; under openbox nothing lies there) and for the main window only. Issue 2339, Open 1 to 3.
2. **(2340) The mechanism and the tick.** Issue 2121's watch is used, not the Results Display Window's one-shot hand-back the brief names as the precedent; the View menu's tick still gives the Info window the keyboard. Issue 2340, Open 1 and 2.
3. **(2341) A form that holds nothing, on a tab with nothing unsaved** (F2): the button and Ctrl-w close the tab and the form stands over another sheet. Refuse every tab close while a property form is up? That changes issue 2265's rule and its row C5.
4. **(2341) Issue 2265's Open 1** lists the button, where it closes a tab, beside the open question of issue 2050 as "left to the user". I built it because the brief orders it and issue 2050 records the button's road as answered (`asctrlw`). If the driver reads that Open 1 as a question the user kept by name, the arm in `main_window_close`, the `again` line and the turned row `K4-2265` come out together.
5. **(2342) The rest of the family** (F4): three Help entries got the palette's switch; 28 more entries write a line that brings up a window when given again and are not built. An issue of their own?
6. **(2342) A command run from the palette that the engine does not log leaves no line** (F3): the palette writes it as the menu's wrapper does, or it stays?
7. **XSCHEM ended `Aborted` twice at its exit after a sweep of the menus** (F5): a card to narrow it?

## Repair pass after the second reading (17 December)

The reading: `/home/analog/gbs15/driver/verify15_U.md`; the driver's eleven points:
`/home/analog/gbs15/R15/rulings15_U.md`. Where this section and the ones above differ, this one
holds (the tables of thing 1 above are the first hand-over's; the look cards are given again
below). The diffs of this pass against the files as first handed over
(`/home/analog/gbs15/R15/snap_U1/`) are in `/home/analog/gbs15/R15/U/diffs/`:
`rp_xschem.tcl.diff`, `rp_xinit.c.diff`, `rp_test_restored_window_cut_to_screen_2339.tcl.diff`,
`rp_test_close_button_says_form_up_2341.tcl.diff`, `rp_run_regression.tcl.diff`; the scripts
that made the edits are in `/home/analog/gbs15/R15/U/patches/` (`r_*.py`).

| point | what it asks | done |
|---|---|---|
| 1 | issue 2343, cured last | done: see "Issue 2343" |
| 2 | a cut window only moved saves the size it was restored from | done: `store_geom` |
| 3 | longer than the room: cut whatever the saved place; the foot clear of the band | done where the frame is read: `geom_cut_to_screen` (card 17; DECIDE 2) |
| 4 | the forms that wait: not built, a Limit | done: issue 2341's Limits; row B5 named a record |
| 5 | the pressed window's own status line, if one call | done, one call: `main_window_close` |
| 6 | the refused press changes nothing: stands | done: issue 2341's Limits; card 10 below |
| 7 | the palette's rows without a line: not this item's | nothing built; issue 2342's Limit says what the reading measured |
| 8 | papers, rows, the look card's steps | done: below |
| 9 | F5, F8, F9, F10: Limits by name | done: issue 2341 (three), issue 2340 (one) |
| 10 | issue 2341 says which doors are left | done: issue 2341, "Which doors" |
| 11 | build, suites, family, stamps | see "Runs at the end" |

### Point 2: `store_geom` (issue 2339)

Changed lines (`src/xschem.tcl`, proc `store_geom`):

```tcl
    if {$geom eq $_asked || $geom eq $_shown} {
      set geom $_saved
    } elseif {[regexp {^([0-9]+x[0-9]+)(\+.*)$} $geom -> _size _place]
        && [regexp {^([0-9]+x[0-9]+)\+} $_saved -> _ssize] && $_ssize ne $_size
        && ([string first ${_size}+ $_asked] == 0 || [string first ${_size}+ $_shown] == 0)} {
      set geom $_ssize$_place
    }
```

A window that still has the size the cut asked for (or was shown at) and another place is
written with the saved line's size and the new place. A window that was only brought inside
(same size) and a window the user resized are written as before.

**Rows red first** (`logs/rp_red_test_restored_window_cut_to_screen_2339_display.txt`): D7
`{1 1307x660+120+40}` (wanted `1307x1040+120+40`), D8 (the next start on a screen that holds it
got 660 lines). D3 (cut, resized, saved: the size the user made) was green before and after.
**In the user's form** (`reh/logs/rp_768_move.txt`, `rp_1440_after_move.txt`): 1366x768, the cut
window `1307x660+51+0` dragged by its title bar with a real pointer to `+120+40`, File > `Quit
Xschem`: the file's line `1307x1040+120+40`; the same HOME at 2560x1440: `1307x1040+120+40`.

### Point 3: `geom_cut_to_screen` (issue 2339)

The proc's new body is in `diffs/rp_xschem.tcl.diff`; its three changes:

1. An axis that, as the display draws it (own size and the frame read), is longer than the room
   is cut whatever place was saved: `($dh > 0 && $h + $dh > $y1 - $y0) || !(inside at the saved
   place)`, the same for the width.
2. A cut axis is put at the room's start (`set ny [expr {$y0 + $top}]`, `set nx $x0`): the one
   place where the foot is clear of the band kept below.
3. Where nothing is on the screen to read the frame from (the first restore of a start), a
   title bar's usual height is kept inside the span too (`lset frame 1 ...`).

**Rows red first** (the same log): P13 (`1307x1040+300+0` and `+300+5` on 1080 lines came back
uncut, `3000x1040+100+0` kept its height), P14 (the foot of a cut window saved at `y` 16 stood
inside the band), D9 (`{622 240 0}`, wanted `{592 30 1}`), and P1, P3, P6, P7, P9, whose wanted
geometry now has the cut axis at the room's start. P15 is a guard (green before and after):
where the frame reads as nothing the saved place stays the test. After: display 24 PASS,
`--nogui` 15 PASS (skip: the D rows), `--logdir` 24 PASS.
**In the user's form** (`reh/logs/rp_1080_top0.txt`, `rp_1080_top5.txt`, `rp_768_noline.txt`):
`1307x1040+300+0` and `+300+5` at 1920x1080: `1307x972+300+0`, the status line rows 1001 to 1022,
the file's line as it was; a sheet with no line of its own at 1366x768: `1010x626+271+30`, the
status line rows 685 to 706 (the band begins at row 720).

### Point 5: the pressed window's own status line (issue 2341)

One call, in the arm of `main_window_close` (`src/xschem.tcl`):

```tcl
      catch {
        set front [xschem get drw_front_win]
        if {$front ne [xschem get current_win_path]} { xschem statusmsg -hold -win $front [xschem get statusmsg] }
      }
```

**Row red first** (`logs/rp_red_test_close_button_says_form_up_2341_display.txt`): B8: the form
`Enter text` waits in an edited second window, the main window's button: the main window's
status line read `mouse = -100 -90 - selected: 0 path: .`, the form's window the line. After:
both read `Close the form `Enter text` first: nothing was closed (Close)`. L2 (that press
writes no live line into the session log) is a guard, green from its first run; it is the row
the reading names for the join with the session log's window line. After: display 9 PASS (skip:
L1, L2), `--nogui` 2 PASS, `--logdir` 11 PASS.

### Points 4, 6, 8, 9, 10: words

- Row `B5-2341` now says what it is: a record of what is left as it was, not a cure.
- The comment in `show_infotext` no longer says "every door": the netlisters and the check of
  pin names show the window through it, the View menu's tick and the start do not.
- Issue 2339: the place no longer matters for a window longer than the screen; a move alone
  keeps the saved size; `-geometry` is no option (the variable `initial_geometry`); the Limits
  for a frame that reads as nothing and for the first restore of a start; a second After table.
- Issue 2340: the Limit for the Info window's place over the lower left of the sheet.
- Issue 2341: the pressed window's line; which doors follow issue 2050's own file and which it
  leaves open; the Limits for the forms that wait, the move that stays in hand, a second
  window with a saved sheet, the cure that cannot be followed, Ctrl-w under a form that waits;
  the sentence about tabs off corrected (with a second window the engine's box comes).
- Issue 2342: what was run through the palette's own proc and what are rows of the palette
  (`xschem unselect_all` and `xschem wire <numbers>` are not), with the reading's own count.
  F3 above lists them side by side: the issue file is the corrected wording.
- The tip `main-window-larger-than-screen-is-cut` says "until you resize the window yourself":
  true again with point 2. No tip was added in this pass (the topics stand at their cap, and
  issue 2343 is a road few walk).

### The look cards, again

**Card 1 (2339).** 0. Before the start, note the line: `grep '^sky130A/xschem_libs/sky130_tests_ase/tb_bandgap' ~/.xschem/geometry`.
1. On a screen of 1080 lines or fewer, from the root of the tree: `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`.
2. EXPECT: the schematic window whole on the screen, its status line in view. 3. Drag the window
aside by its title bar; File > `Quit Xschem`. 4. The command of step 0 again. EXPECT: the size
is the one noted, the place is where the window was dragged to. 5. Start on the large screen.
EXPECT: the window at its large size, at that place. (Rehearsed: `rp_768_move`,
`rp_1440_after_move`; without the drag: `look1_768`, `look1_1080`.)

**Card 2 (2340).** Steps 1 to 4 as above. 5. With the pointer on a part of the sheet the Info
window does not cover (it stands at the lower left of the screen), press `w`, click, move,
click, Escape. EXPECT: a second wire. 6. Click into the Info window's text, on the part of it
that shows left of the schematic window (on a small screen only a strip at the left edge
shows), and press Escape. EXPECT: the Info window closes. 7. as above.

**Card 3 (2341).** As above; the reading typed it and it held.

### Choices of this pass (asked; chose; others; undo)

17. **What "longer than the room" is judged on** (point 3). Chose: what the display draws (own size and the frame read), and only where a frame is read; where it reads as nothing the saved place stays the test, because a window maximised on such a display is saved past the edges by its border (row P5: `2576x1416+-8+-8` on 2560x1440) and would be cut on its own screen. Others: the usual sizes everywhere. Undo: the terms `$dh > 0 &&` and `$dw > 0 &&`. DECIDE 2.
18. **Where a cut window is put** (point 3). Chose: a cut axis at the room's start. Others: leave the place to `geom_inside_screen` (a place inside by the 16 pixels keeps the foot in the band: row P14). Undo: `set ny`, `set nx`.
19. **Nothing on the screen at the first restore** (point 3). Chose: a title bar's usual height more is kept. Others: look again once the window is up. Undo: the `unseen` lines.
20. **What "only moved" is** (point 2). Chose: the window still has the size the cut asked for or was shown at. Undo: the `elseif` in `store_geom`.
21. **How the pressed window's line is written** (point 5). Chose: `xschem statusmsg -hold -win`, without `-polite`: the press just made is the news. Others: `-polite` (a line that window still holds, or a move in hand there, keeps it out). Undo: the `catch` block.
10 (again). **Before anything is given up**: before this item the button gave a move under way up first and then closed nothing; now a refused press leaves the move in hand (issue 2341's Limits).

## Issue 2343: a compare whose file cannot be opened is given up with one sentence

(The look before the load, `compare_file_not_there()`, and the quiet redraw described in this
section were taken out again in the last small pass: see "Last small pass (17 December)".)

Point 1 of the driver's eleven. Issue file:
`doc/claude/issues/2343-a-compare-whose-file-cannot-be-opened-is-given-up-with-one-sentence.md`.
C changed: `src/xinit.c` alone (`diffs/rp_xinit.c.diff`, 67 lines): `compare_schematics()`
changed; `compare_file_not_there()` added (static); one file-static flag,
`compare_gave_up_at_chooser`. No Tcl changed for it: the entry's own command is as it was
(choice 22).

**Read first.** `compare_schematics()` whole and its callers: `xschem compare_schematics [file]`
(`src/scheduler.c`; the menu's entry `xschem compare_schematics; set compare_sch 1`, and
`swap_compare_schematics`), the end of `draw()` (`src/draw.c`) and the expose branch of
`callback()` (`src/callback.c`), both `if(tclgetboolvar("compare_sch")) compare_schematics("")`.
What can leave `compare_sch` on with no file to open: the entry with the chooser cancelled
(the sheet's own name is taken, and the entry then sets the tick whatever happened); the tick
of Highlight > `Compare schematics` with nothing set; `xschem set sch_to_compare <file>` and
the tick; the start line's `--diff <file>` (`src/xinit.c`, which sets the tick); a tab with no
file brought in front while the tick is on (the tick is one variable for every tab);
`swap_compare_schematics`. Every one comes through the one function at the next redraw.

**Today, measured first** (my copy before the cure; the reading's probe copied to
`reh/sc/c1.tcl`, its box answered at most nine times; `reh/logs/today5_untitled_none.txt`,
`today5_untitled2_button.txt`): the bench's tab with an unsaved wire, a new tab with a wire,
the entry, Cancel in the chooser: the box `Unable to open file: /home/analog/g15u/untitled.sch`
nine times, the same after every OK, until the probe switched the compare off; while it stood
the editor's sheet was the compare's empty one (wires 0, not unsaved). With the third box up,
the frame's close button: `Ask Save` about `untitled.sch`, `No`: the tab closed and XSCHEM
ended, exit status 1; the first tab's unsaved wire was never asked about. That start may have
left a folder of the crash handler in `/tmp`: by the rule I neither listed nor removed any.

**Built.** Before the scratch context is made, the file is tried (`my_fopen`; a name of the
web or of a generator is left to the load). Where it cannot be opened:

```c
  if(compare_file_not_there(xctx->sch_to_compare)) { /* issue 2343: given up, see above */
    int quiet = (f && !f[0] && compare_gave_up_at_chooser);

    compare_gave_up_at_chooser = (f == NULL);
    tclsetvar("compare_sch", "0");
    if(!quiet) {
      tclsetvar("compare_gave_up_file", xctx->sch_to_compare);
      tcleval("catch {ciw_echo \"Compare schematics: nothing is compared, because the file "
              "$::compare_gave_up_file cannot be opened. Choose a file that is there (Highlight > "
              "Set schematic to compare and compare with), or save this sheet first to compare it "
              "with its saved file.\" error}; "
              "catch {xschem::field_say {Choose a file that is there, or save this sheet first: "
              "nothing is compared (Compare schematics)}}");
    }
    xctx->sch_to_compare[0] = '\0';
    int_hash_free(&table1);
    int_hash_free(&table2);
    return -1;
  }
  compare_gave_up_at_chooser = 0;
```

**Rows red first** (`logs/rp_red_2343_raw_display.txt`: the suite on the binary before the
cure, started by `gated_xschem.sh` so that the rows before the fault can be read): C1 red (4
boxes after the pick and three redraws, the compare on, the sheet's own name set), C2 red (the
tick: boxes), C3 red (a file named that is not there: a box, the answer 1), then at C6 `FATAL:
signal 11`: the fault itself, with the product's own box up and the frame's button pressed.
C0 (the fixture), C4 (a compare with a file that is there) and C5 (the same road on the saved
sheet: compared with its saved file, as before) were green before and after; C7 could not run
before. Under `run_suites.sh` that run reads `NORESULT ... (exit 1 — binary never reported)`.
**After**: display 8 PASS, `--logdir` 8 PASS, `--nogui` 1 PASS (N1: the command is refused
without a display, as before; skip: C0 to C7).

**In the user's form after the cure** (`reh/sc/c2.tcl`, `reh/logs/after5_road.txt`, picture
`reh/shots/after5_road_S5.png`; 1366x768, openbox): the entry (invoked by the probe), the
chooser's Cancel (pressed by the probe): 0 boxes, `compare_sch` 0, no file set, the status
line `Choose a file that is there, or save this sheet first: nothing is compared (Compare
schematics)`, the tab's own sheet in front (unsaved, 1 wire); real keys `w`, click, click,
Escape: a second wire; a real click on the frame's close button: `Ask Save` about
`untitled.sch`; a real click on `No`: the tab is gone, XSCHEM lives, `u_top.sch` in front,
unsaved, 2 wires; the button again: `Ask Save` about `u_top.sch` (`Save changes before
quitting?`); a real click on Cancel: nothing closed; the real key `u`: 1 wire. Exit 0, nothing
on the error output. The start line with `--diff /home/analog/gbs15/R15/U/sheets/not_there.sch`
(`reh/sc/c3.tcl`, `after5_diff.txt`): 0 boxes at the start and after three redraws,
`compare_sch` 0, the same short sentence.

**Look steps** (as rehearsed; no card was asked): the start line of card 1; the ` + ` of the
tab row; a wire; Highlight > `Set schematic to compare and compare with`; Cancel in the
chooser. EXPECT: no box; the status line says `Choose a file that is there, or save this sheet
first: nothing is compared (Compare schematics)`. Click the X of the window's frame, answer
`No`. EXPECT: the tab is gone and XSCHEM is still up. File > `Quit Xschem`.

**No tip of the day**: a compare on a sheet that was never saved is a road few walk, and the
sentence says the cure where it is met.

### Choices of issue 2343 (asked; chose; others; undo)

22. **One sentence for one press, and the entry's command.** The entry sets the tick after the command has come back, so a give-up at the chooser is followed by a redraw that comes to the same place. Chose: the entry's command is left as it is, and that one redraw is quiet (the file-static flag). The command's text is also a row of `src/actions.csv` (the palette) and is held by row `K2327-P3` of `test_key_setting_value_in_log_2327`. Others: the entry sets the tick only where a compare was made (the entry, the table and that suite change). Undo: the `quiet` lines.
23. **"A cancelled chooser sets no compare at all"** is built for the sheet with no file. On a saved sheet a cancelled chooser still compares it with its saved file, as the same point's row says ("the same road with a saved sheet as before"; row C5). Others: a cancelled chooser never compares. DECIDE 1.
24. **The answer** of the command for a file that cannot be opened: -1. Others: 0. Undo: the `return -1`.
25. **Which names are tried**: a plain file, opened for reading; a name of the web and a generator are left to the load as before. Undo: `compare_file_not_there()`.
26. **No file stays set after a give-up** (`sch_to_compare` emptied), so `Swap compare schematics` and the next tick start from nothing.

## Runs at the end of the repair pass

Measured on 17 December 2026 in the copy `/home/analog/g15u` (HEAD `34711dd9f`, nothing
committed), every start through the guard, niced, one at a time, on a private Xvfb
(1920x1080x24, openbox). Logs: `/home/analog/gbs15/R15/U/logs/`.

**The build.** `make -C src` (serial; `make_2343.txt`): exit 0, no warning; `xinit.c` alone was
compiled and the binary linked. `make -q -C src` after the last run: exit 0.

**The stamp check.** `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

**The suites, three arms** (checks passed: display / `--nogui` / `--logdir`; verdict lines in
`family_rp.txt`, one log a run `famrp_<suite>_<arm>.txt`, the table `family_rp_table.txt`). 78
runs: 77 `PASS`, no `FAIL`, and one self-skip (`test_close_other_window_1720` on `--nogui`
says `RESULT: SKIP (no X)`: the suite needs a display).

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_restored_window_cut_to_screen_2339` | 24 | 15 | 24 |
| `test_info_window_keeps_keyboard_in_sheet_2340` | 7 | 3 | 8 |
| `test_close_button_says_form_up_2341` | 9 | 2 | 11 |
| `test_palette_menu_entry_writes_no_line_2342` | 3 | 2 | 8 |
| `test_compare_with_no_file_gives_up_2343` | 8 | 1 | 8 |
| `test_close_quit_say_form_up_2265` | 35 | 2 | 37 |
| `test_window_opens_inside_screen_1955` | 36 | 18 | 36 |
| `test_short_line_where_you_look_2321` | 40 | 7 | 38 |
| `test_key_setting_value_in_log_2327` | 42 | 2 | 44 |
| `test_menu_tick_value_in_log_2327` | 40 | 6 | 43 |
| `test_log_lines_replay_as_the_session_went_2232` | 8 | 9 | 62 |
| `test_startup_quiz` | 910 | 825 | 910 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_no_untitled_litter` | 31 | 30 | 31 |
| `test_ase_saved_results_1705` | 98 | 85 | 98 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_info_window_in_view_2156` | 10 | 1 | 10 |
| `test_run_keyboard_stays_2121` | 32 | 5 | 32 |
| `test_u_gives_up_a_line_or_a_shape_2045` | 166 | 166 | 185 |
| `test_close_button_tab_asks_2050` | 12 | 0 (skip line) | 12 |
| `test_tab_close_under_quit_form_2105` | 16 | 0 (skip line) | 17 |
| `test_own_deselect_line_2278` | 9 | 9 | 38 |
| `test_selection_look_plumbing` | 29 | 29 | 29 |
| `test_form_frame_in_view_2155` | 17 | 9 | 17 |
| `test_close_other_window_1720` | 137 | self-skip | 137 |

Against the first hand-over the suites of this item moved as built (2339: 18/12/18 before;
2341: 8/2/9 before; 2343 is new) and the others of that table read the same figures. Row
`K2327-P3` of `test_key_setting_value_in_log_2327` (the compare entry through the palette) is
green on the display and `--logdir` arms with the entry's command unchanged.

**Not run by me:** the whole regression (the driver's), and nothing on a display without a
window manager after the pass.

**The clock and the bounds of the pass.** Began 17:57:47 by `date`; built, measured and written
up to 18:19:37; the guard then held the last runs 3960 s (`reh/logs/waits.log`; the HOLD file
of the driver's whole regression stood from 18:15:32 to about 19:21); the runs above went from
19:22:57 to 19:37:50; the end readings and this section after. About 45 minutes of own work.
No `kill`, `pkill` or `killall`; no helper started; no step refused by a permission check;
nothing on the user's screen. Three starts on the binary before the cure ended by the fault of
issue 2343 (the today probe `today5_untitled2_button`, exit 1; the new suite's display run,
exit 1; the same suite run raw, signal 11): a folder `/tmp/xschem_emergencysave_*` they may
have left was neither listed nor removed. Autosave files in the copy at the end: 0. The files
`/tmp/Xschem.log*` were not written, moved or removed (the newest is of 17 December 14:18:32,
before this pass). The folder `/home/analog/t15/u` is empty (ten log files of my own starts
removed by their whole names). `git status --short`: 20 lines, HEAD `34711dd9f`.

## What the driver must decide after the repair pass

1. **(2343, choice 23) A cancelled chooser on a saved sheet still compares it with its saved file.** Point 1 says both "a cancelled chooser sets no compare at all" and "the same road with a saved sheet as before"; I built the second for the saved sheet and the first for the sheet with no file. If the first is meant for every sheet, it is the branch `f == NULL` of `compare_schematics()` and row C5.
2. **(2339, choice 17) Where the frame reads as nothing the saved place stays the test.** The repair of point 3 reaches a display whose frame is read (openbox: the point's own numbers). On a display that reports the window's own area, a 1040-line window saved near the top of 1080 lines is still judged inside. Whether the user's Windows X server is such a display was not measured (a look is owed there since issue 1955).
3. **(2343) A box the load raises inside the compare for a file that is there** (a sheet with a symbol that cannot be found, say) stands in the same place as the box of this fault; a tab closed while it stands was not driven and nothing was built for it.
4. **(2339, choice 19) The first restore of a start keeps a title bar's height more**: a sheet with no line of its own comes up 30 lines shorter than it could where no title bar is drawn inside the span (no window manager; a display that reports the own area).
5. **(2343, choice 24) The answer -1** of `xschem compare_schematics <file>` for a file that cannot be opened is new for a script.

## Last small pass (17 December)

The driver's points 18 to 21, after the closing read (`/home/analog/gbs15/driver/verify15_Uc.md`:
issues 2339 to 2342 hold; two things in issue 2343's cure, C1 and C2).

| point | what it asks | what was done |
|---|---|---|
| 18 (C1) | inside `compare_schematics()` the load raises no box; a load that fails is given up with the one sentence, for every name | done, in `compare_schematics()`; rows G1 to G4 red first |
| 19 (C2) | the static mark goes; the entry sets the tick only where a compare was made; `src/actions.csv` and row `K2327-P3` follow | done: the mark and the look are gone; the entry's command in `build_widgets` and the palette's row; row `K2327-P3` is green as it stands; rows C1b, T1, T2, L1 red first |
| 20 | a box for a file that IS there: a Limit by name | issue 2343, Limits |
| 21 (C3, C4) | words; `Swap compare schematics` with no file set: a Limit and a note | issue files 2339, 2341, 2342, 2343; issue 2343's Limits and Open 3 |

No STOP: point 19 needed its three places and the C, no more.

### What changed, by C function and proc

`src/xinit.c` (diff against the files as handed over before: `diffs/lp_xinit.c.diff`):

- **`compare_file_not_there()` and the file-static flag `compare_gave_up_at_chooser` are gone**,
  with the block of `compare_schematics()` that used them (the look before the scratch
  context, the `quiet` redraw).
- **`compare_schematics()`**: the load of the file to compare with is asked for no box (its
  last argument), and where it reads nothing the compare is given up there:

```c
  /* Load schematic 2 for comparing: third param 0, do not alter window title; last param 0,
   * no box (issue 2343) */
  if(!load_schematic(1, xctx->sch_to_compare, 0, 0)) { /* issue 2343: given up, see above */
    delete_schematic_data(0); /* do not delete save_pixmap */
    xctx = save_xctx;
    set_tcl_netlist_type();
    tclsetvar("compare_sch", "0");
    tclsetvar("compare_gave_up_file", xctx->sch_to_compare);
    tcleval("catch {ciw_echo \"Compare schematics: nothing is compared, because the file "
            "$::compare_gave_up_file cannot be opened. Choose a file that is there (Highlight > "
            "Set schematic to compare and compare with), or save this sheet first to compare it "
            "with its saved file.\" error}; "
            "catch {xschem::field_say {Choose a file that is there, or save this sheet first: "
            "nothing is compared (Compare schematics)}}");
    xctx->sch_to_compare[0] = '\0';
    int_hash_free(&table1);
    int_hash_free(&table2);
    my_free(_ALLOC_ID_, &s);
    return -1;
  }
```

  The comment above the function says the same in the product's words (the load is the test
  for every kind of name; every call that gives up says the sentence). `load_schematic()`
  itself is not touched: with its last argument 0 it says nothing and answers 0 where the file,
  the generator's command or the fetched copy cannot be opened.

`src/xschem.tcl`, `build_widgets`, the entry Highlight > `Set schematic to compare and compare
with` (one line; `diffs/lp_xschem.tcl.diff`):

```tcl
   -command {if {[xschem compare_schematics] >= 0} {set compare_sch 1}}
```

`src/actions.csv`, the row `hilight.set_schematic_to_compare_and_compare_with` (the palette's
copy of that command; `diffs/lp_actions.csv.diff`, against HEAD): its command column reads
`if {[xschem compare_schematics] >= 0} {set compare_sch 1}`.

**Why the table and row `K2327-P3` follow.** The palette runs the command of the table's row,
not the menu entry's, so the old text there would still have ticked a compare that was given
up. Row `K2327-P3` of `test_key_setting_value_in_log_2327` drives that row with real keys on a
saved bench and reads: the row in front, that its command is not the tick entry's, the tick
before and after (0, 1), the selection kept, no line gained. With the new text the compare of
a saved bench is made (the answer is not -1), so the tick is 1 as before: the row is green on
the display and `--logdir` arms with no edit of its text.

`tests/headless/test_compare_with_no_file_gives_up_2343.tcl` (`diffs/lp_test_compare_with_no_file_gives_up_2343.tcl.diff`):
rows C1b, T1, T2, L1 (with a session log), G1, G2, G3, G4 added; the head and the skip line
follow. Issue files 2339, 2341, 2342 (one sentence each) and 2343 (its text; `diffs/lp_issue_*.diff`).

### The copy as it stood, and the rows red first

The suite with its new rows, run raw on the copy before any product line of this pass
(`/home/analog/gbs15/R15/U/logs/lp_red_2343_raw_logdir.txt`, with a session log; 7 rows ok,
then):

| row | what it read on the copy as it stood |
|---|---|
| C1b | the tick 1 as the entry's pick came back from a give-up |
| T1 | six presses: `{1 1} {0 1} {0 1} {0 2} {0 2} {0 3}` (the tick; sentences so far): three presses changed nothing and said nothing |
| T2 | a give-up in one tab, the tick in a second new tab: no sentence there, its status line untouched |
| L1 | the log gained `xschem compare_schematics; set compare_sch 1`; the tick 1 here after the give-up |
| G1 | a generator's name that is not there: 4 boxes (the stand-in), the answer 1, the tick on, the name still set |
| G2 | the product's own box: 8 answered; Ctrl-w's proc asked nothing and closed nothing |
| G3 | the frame's button and `No`: `FATAL: signal 11`, the run ended there (exit 1) |
| G4 | (a scratch copy of the suite without G3's press, `lp_red_2343_g4_raw.txt`, removed after) a box up and the compare unanswered when the suite's own exit came |

After the build: display 15 checks, `--logdir` 16, `--nogui` 1, all passed.

**In the user's form after** (`reh/logs/lp_gen_road.txt`, probe `reh/sc/c4.tcl`; openbox,
1920x1080, the start line `./sky130A/run.sh <sheet> --norecent`): a wire in the first tab; the
` + ` of the tab row by a real click; a wire; the line `xschem compare_schematics
{…/no_generator_here.tcl(1)}` answers -1; the tick set and a redraw: 0 boxes, the tick off, no
file set, the status line `Choose a file that is there, or save this sheet first: nothing is
compared (Compare schematics)`; a real click on the frame's close button: `Ask Save` about
`untitled.sch`; a real click on `No`: the tab is gone, XSCHEM lives, the first tab in front
with its two wires and its unsaved mark; the button again: `Ask Save` about that sheet (`Save
changes before quitting?`); Cancel; the real key `u`: one wire less; exit 0, nothing on the
error output.

**The look steps of issue 2343 gain one line**: after Cancel in the chooser, open Highlight:
EXPECT `Compare schematics` is not ticked; tick it: EXPECT the same sentence in the status
line again and the tick off.

### Choices of the last small pass (asked; chose; others; undo)

27. **The look before the load.** Point 18 leaves it to what is needed. Chose: it goes; the load is the one test, so no kind of name has a road of its own. A give-up now makes and frees the scratch context, as every compare that is made does. Others: keep the look for a plain file (nothing is made for the commonest road), with the load's answer as the test for the other names. Undo: `compare_file_not_there()` back before the hash of sheet 1 (`diffs/lp_xinit.c.diff`).
28. **The window's netlist format is put back at a give-up** (`set_tcl_netlist_type()`): the scratch context sets the Tcl word to `spice`, and a failed load of a name ending in `.sym` sets it to `symbol`. Others: leave it, as a compare that is made leaves it (see the gap below). Undo: that one call.
29. **The entry's text** is the closing read's own: `if {[xschem compare_schematics] >= 0} {set compare_sch 1}`, the same in the menu and in the palette's table. Others: a proc of its own for the entry (one more name; the palette's row and the log's line would name the proc).
30. **Row G4** (an `exit` there ends as an `exit`): the suite's own exit is asked for by a timer set before the compare; where a box stood, the exit came from inside it and the row reads a box up. Others: a second xschem ended by `exit` (one more start).
31. **Row L1's second xschem** is started by the suite from inside xschem (`[info nameofexecutable] --nolog --norecent --rcfile <its own> --script <its own>`, under `timeout 120`, in the suite's scratch folder), as `test_log_lines_replay_as_the_session_went_2232` starts its own; the chooser is cancelled by a stand-in in both. Row G2 of `test_home_isolation` passes with it.
32. **Texts that still quote the entry's old command**: `doc/claude/code_analysis/menu_inventory/menu_items.md` and `.csv`, and issue 2327's file. Dated records; left.

### Gaps I know of after the last small pass

- **A compare that is made leaves the Tcl word `netlist_type` at `spice`** whatever the window's format (the scratch context sets it and nothing puts it back). Older; not built. Measured (`/home/analog/gbs15/R15/U/logs/lp_nt_probe.txt`, probe `reh/sc/nt.tcl`): the format set to `verilog`, a compare with a file that is there (answer 0): the Tcl word reads `spice`, the window's own `verilog`; set again, a compare given up (answer -1): both read `verilog` (choice 28).
- A name of the web was read, not driven. `xschem set sch_to_compare <name>` and the tick: read.
- The box `Symbol recursively instantiating symbol` and the chooser's own case (issue 2343's Limits) were not measured again after the load became the test.
- No run without a window manager; nothing on the user's Windows X server.

## Runs at the end of the last small pass

Measured on 17 December 2026 in the copy `/home/analog/g15u` (HEAD `34711dd9f`, nothing
committed), on a private Xvfb (1920x1080x24, openbox). Logs: `/home/analog/gbs15/R15/U/logs/`.

**The build.** `make -C src` (serial, niced, behind the guard; `make_lp.txt`): exit 0, no
warning; `xinit.c` alone was compiled and the binary linked. `make -q -C src` after the last
run (behind the guard): exit 0. (A first `make -q` right after the build was niced but not
sent through the guard: my slip; nothing else of mine ran beside it.)

**The stamp check.** `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

**The suites, three arms** (checks passed: display / `--nogui` / `--logdir`; verdict lines in
`family_lp.txt`, one log a run `famlp_<suite>_<arm>.txt`): the item's six, every suite that
names the compare's entry, its command or its tick, and the neighbours of the changed table
row. 69 runs: 67 `PASS`, no `FAIL`, one self-skip, one `NORESULT` that is older.

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_restored_window_cut_to_screen_2339` | 24 | 15 | 24 |
| `test_info_window_keeps_keyboard_in_sheet_2340` | 7 | 3 | 8 |
| `test_close_button_says_form_up_2341` | 9 | 2 | 11 |
| `test_palette_menu_entry_writes_no_line_2342` | 3 | 2 | 8 |
| `test_compare_with_no_file_gives_up_2343` | 15 | 1 | 16 |
| `test_close_quit_say_form_up_2265` | 35 | 2 | 37 |
| `test_key_setting_value_in_log_2327` | 42 | 2 | 44 |
| `test_callback_argc` | 36 | 50 | 36 |
| `test_doors_ask_before_sheet_goes_1994` | 94 | 3 | 94 |
| `test_ngspice_data_view` | 139 | 139 | 139 |
| `test_own_deselect_line_2278` | 9 | 9 | 38 |
| `test_placement_preview_doors` | 212 | 210 | 212 |
| `test_raw_read_dispatch` | 139 | 139 | 139 |
| `test_selection_look_plumbing` | 29 | 29 | 29 |
| `test_menu_tick_value_in_log_2327` | 40 | 6 | 43 |
| `test_action_log_dispatch` | 17 | self-skip | 17 |
| `test_selflog_grep_guard` | 392 | 392 | 396 |
| `test_keybindings_help` | PASS | NORESULT | PASS |
| `test_startup_quiz` | 910 | 825 | 910 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_no_untitled_litter` | 31 | 30 | 31 |
| `test_registered_banner_1626` | 10 | 10 | 10 |

- `test_action_log_dispatch` on `--nogui` says `RESULT: SKIP (no X: … needs a display)`.
- `test_keybindings_help` on `--nogui`: `NORESULT (exit 0 — binary never reported)`. Run raw
  (`lp_kbh_nogui_raw.txt`): its rows are ok down to its own call `command_palette .`, which
  stops with `invalid command name "winfo"` where there is no display. The suite is not in
  `tests/run_regression.tcl`, has no guard for a start without a display, and no line of it
  or of the palette was changed here: older, said and left.
- `test_keybindings_help` prints `RESULT: ALL PASS` with no count on the other two arms.

**Not run by me:** the whole regression (the driver's).

**The clock and the bounds of the pass.** Began 20:11:05 by `date`; the guard never held a
start (no new line in `reh/logs/waits.log`); the last run ended 20:32:50; the papers after.
No `kill`, `pkill` or `killall`; no helper started; no step refused by a permission check;
nothing on the user's screen. One start on the binary before the build ended by the fault this
pass cures (the suite run raw with a session log: `FATAL: signal 11` at row G3), and a second
ended by the suite's own `exit 1` from inside the box (row G4's red): a folder
`/tmp/xschem_emergencysave_*` they may have left was neither listed nor removed. Autosave
files in the copy at the end: 0. The files `/tmp/Xschem.log*` were not written, moved or
removed. The folder `/home/analog/t15/u` is empty (my own log files removed by their whole
names). `git status --short`: 21 lines (`src/actions.csv` is the new one), HEAD `34711dd9f`.

## What the driver must decide after the last small pass

1. **(2343, choice 27) The look before the load is gone**, as point 18 allows: a compare that is given up now makes and frees the scratch context, as every compare that is made does (no drawing; the window's own context and netlist format are put back). If the look is wanted back for a plain file (nothing made on the commonest road), it is `compare_file_not_there()` again before the hash of sheet 1, with the load's answer kept as the test for the other names.
2. **(older, measured) A compare that is made leaves the Tcl word `netlist_type` at `spice`** whatever the window's format (`logs/lp_nt_probe.txt`). Not built: not in the four points. One call (`set_tcl_netlist_type()` after the window's own context is put back at the function's end) would cure it; a row would set `verilog`, compare, and read the word.
3. **(older) `test_keybindings_help` reports nothing without a display** (its call of the palette). Not registered, so no gate reads it; a guard at its head or a `skip:` line is its cure. Not built.
4. **(2343) The line the entry's pick leaves in the session log opens the chooser again when the log is given again** (as the old line did). Row L1 cancels the chooser in both. Kept as a Limit of issue 2343.

## One more call (17 December, the driver's point 22)

Point 22 cures point 2 of the list above: `compare_schematics()` (`src/xinit.c`) puts the window's own netlist format word back at its end too, where a compare that is made restores the window's context (`diffs/l2_xinit.c.diff`):

```c
  xctx = save_xctx;
  set_tcl_netlist_type(); /* issue 2343: the scratch context set the Tcl word to spice */
```

Row `V1-2343` (a window whose format is Verilog, a compare with a file that is there, the word after it), red first on the copy as it stood (`logs/l2_red_2343_raw.txt`): `{0 1 verilog spice 0 {}}`, the other 15 rows ok. After the build (`make -C src` behind the guard: exit 0, no warning, `xinit.c` alone compiled; `make -q` exit 0): `test_compare_with_no_file_gives_up_2343` display 16, `--nogui` 1, `--logdir` 17, all passed; `ISSUE-STAMP: ok (0 problems)`. One bullet in issue 2343's "What it does now". Nothing else changed; nothing committed.
