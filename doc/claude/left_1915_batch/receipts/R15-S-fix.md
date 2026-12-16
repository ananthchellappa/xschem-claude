# R15-S: the session log holds the value of a ticked or radio menu entry, and no line of Tk's own dialogs (issue 2327)

Builder of item S, twelfth round, fourth batch, first half. Copy `/home/analog/g15s` (a linked worktree at
`ee873322f`), nothing committed. Started 06:32:23 by `date`; the times below are by `date`.

**Procs added** (all in `src/action_registry.tcl`): `::menu_pick_is_tks`, `::menu_pick_setting`,
`::menu_pick_log_size`, `::menu_pick_logged_setting`, and in the repair pass `::menu_pick_inside_begin`,
`::menu_pick_inside_end` (with the variable `::menu_pick_depth`).
**Procs changed**: `::menu_invoke_logged` (same file; its arguments are as they were: `{w real args}`); in the repair
pass `build_widgets` (`src/xschem.tcl`): the `-command` of ONE entry, Highlight > `View only Probes`.
**C function changed** (the repair pass): `xschem_cmds_o()` (`src/scheduler.c`: the part of the `xschem` command's
dispatcher, `scheduler()`, that holds the sub-commands beginning with `o`), its `only_probes` branch.
No other C function, proc or entry's `-command`, and no sentence of the product changed. Beside them: one comment
above the wrapper is corrected (it said that Tk's copy of a menu bar is not wrapped; measured: it is, and a hand's
pick arrives in it), two questions in `src/startup_quiz_bank.tcl`, one bullet in `doc/claude/TEST_LESSONS.md`
(section 3, after the bullet about `invoke active`), the suite and its two lines in `tests/run_regression.tcl`.
**Every line of `::menu_invoke_logged` that changed** (for item O, which is built after this):
1. new, after `catch {set cmd [$real entrycget $idx -command]}`:
   `if {[::menu_pick_is_tks $w $cmd]} { return [uplevel 1 [list $real {*}$args]] }`
2. new, after it: `set var [::menu_pick_setting $w $real $idx]`
3. changed: `if {$cmd eq {}} { return ... }` became `if {$cmd eq {} && $var eq {}} { return ... }`
4. new, after `catch {xschem log_action -reset}`: `set log0 [::menu_pick_log_size]`
5. new, after `catch {set emitted [xschem log_action -emitted]}`: the block
   `if {$var ne {} && ![catch {set val [set $var]}] && !($emitted && [::menu_pick_logged_setting $log0 $var $val])} { catch {xschem log_action [list set $var $val]} }`
6. changed: `if {!$emitted} {` became `if {!$emitted && $cmd ne {}} {`
7. new (the repair pass), before `catch {xschem log_action -reset}`: `set outer [::menu_pick_inside_begin]`
8. new (the repair pass), around the `uplevel` that runs the pick: `incr ::menu_pick_depth` before it and
   `incr ::menu_pick_depth -1` after it
9. new (the repair pass), after the block that writes the entry's line and before `if {$rc} { return -code error $res }`:
   `::menu_pick_inside_end $outer`
The `uplevel 1 [list $real {*}$args]` that runs the pick, the `-reset` before it, the `-emitted` test after it and
the three lines that write the entry's command (`# failed:`, the gesture test, the command) are as they were.

## What is built

### L3 (the look's F1, cure 1): the setting's own line

Measured first on the unrepaired code (`/home/analog/gbs15/R15/S/m1.tcl`, `m1.out`: every ticked and radio entry
of the main window's menu bar picked by `<menu> invoke <index>` in an untitled sheet, the log read from disk after
each pick). The main bar holds 55 ticked and 31 radio entries (86; `Debug mode` not pressed), 62 variables, all
plain globals. WHO wrote the pick's line, which the look had not asked: nothing at all for 24 entries; the
wrapper's own copy of the entry's command for 56 (all radio entries are among them: `xschem set constr_mv 1`,
`xschem set netlist_type spectre; xschem redraw`, `selection_dim_percent_set 10`, `xschem pin_names on` are copies
of constant commands, not lines of the engine; `Tip of the day at startup` is one too, with a `#=` comment before
it); a line of the ENGINE for 5: `xschem set enable_stretch 1`, `xschem set orthogonal_wiring 1`,
`xschem set selection_dim 1` (the value is in the line), and `xschem trim_wires` (Options > `Auto Join/Trim Wires`
ticked on) and `xschem unhilight_all` (Simulation > LVS > `Set 'lvs_ignore' variable`), which do not hold it.

Built, in `::menu_invoke_logged`:
- for a `checkbutton` or `radiobutton` entry with a `-variable`, in a menu under a window's menu bar
  (`::menu_pick_setting`), once the pick has run: the line `set ::<variable> <its value now>` (a Tcl list, so a
  name or a value with a space is braced), and then the entry's line as before;
- also where the entry has no command (before: an early return, no line);
- not where the pick itself wrote the engine's `xschem set <variable> <value>` (`::menu_pick_logged_setting` reads
  what the log gained during the pick): three entries, one line as before;
- where the pick wrote another line of its own, the setting's line follows it (it cannot come before a line the
  engine wrote during the pick while the value is read after the pick).

### L4 (the look's F2, cure 1): no line for a menu of Tk's own dialogs

`::menu_pick_is_tks`: a menu whose path holds `.__tk_`, or a command that begins with `::tk::`, `tk::` or
`set ::tk::`: the pick is handed straight on, before the wrapper notes a pick's start (`-reset`), and nothing is
written. Found beside it, graver than the look said: in a FRESH xschem the `Directory:` line stops a replay too
(`can't set "::tk::dialog::file::__tk_filedialog(selectPath)": parent namespace doesn't exist`; row S2327-L9 on the
unrepaired code shows it), not only the `Files of type:` line.

### L5 (the look's F5): driven first, nothing built

`/home/analog/gbs15/R15/S/m2.tcl` (script-driven, a throwaway HOME, a recent list of two sheets of my own under
`/home/analog/gbs15/R15/S/work`): File > `Open` by `<menu> invoke`, the form `.load` up, the `Recent` menu filled by
its own `-postcommand`, its first entry picked by `invoke`. The log gained `file_dialog_recent_pick <path>/b.sch`
and then the door's own `xschem load {<path>/b.sch}`; the session ended on `b.sch` (2 wires), no form up
(`m2_session.out`). That log given again in a fresh xschem on `a.sch`: by the door (Tools > `Replay action log...`
by `invoke`, Tk's chooser stood in to answer the file; `m2_door.out`) and typed (the line put into the Command
window's field and `ciw_exec`; `m2_typed.out`): both end on `b.sch` with 2 wires, no form up, `# replayed action
log`, no stop. The replay goes as the session went: NOTHING BUILT. Not driven: a folder entry of the `Recent` menu
(the form stays up there; read: `file_dialog_recent_pick` returns at once with no form), real clicks.

### In the user's form (real pointer clicks and real keys, XTEST on the private Xvfb under openbox, 1920x1080)

The start line `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
typed from a scratch workarea of my own (`/home/analog/gbs15/R15/S/wa`: a copy of my copy's `sky130A`, links to its
`src` and `xschem_libs_newsym`), a throwaway HOME with the kept copy of the user's settings, the Tip of the day
closed by a real click (the look's runner and helpers, copied into my folder with my paths: `run.sh`, `sc/`).
- `logs/hand_rec.txt`: real clicks on Options > Netlist format / Symbol mode > `Flat netlist` (through the copies of
  the menu bar that Tk shows, `.#menubar.#menubar#option.#menubar#option#netlist`): the log gains
  `set ::flat_netlist 1` and the entry's command. Options > `Transparent SVG background`: `set ::transparent_svg 1`.
  Options > `Enable stretch`: `xschem set enable_stretch 1` alone. `Netlist` on the menu bar: the flat netlist's
  sentence, `tb_bandgap.spice`.
- `logs/hand_rep_door.txt` (Tools > `Replay action log...` by real clicks, the file's name typed with real keys,
  `Open` clicked) and `logs/hand_rep_typed.txt` (Alt+F5, the line typed with real keys, Return), each in a fresh
  xschem: `flat_netlist=1 transparent_svg=1 enable_stretch=1` as the session ended, no stop, and the real click on
  `Netlist` then writes THE SAME BYTES as the session's netlist (md5sum of the two files, in both).
- `logs/tkd_hand.txt`: in the chooser of Tools > `Replay action log...`, real picks of `All files (*)` and `Action
  logs` in `Files of type:`, the Up button, a double click on a folder, `Cancel`: after each pick `NO NEW LINE in
  the session log`; after the Cancel the log holds `# declined: replay_action_log_dialog`.
- `logs/hand_rec_768.txt`: the same three picks and the `Netlist` press by real clicks on a screen of 1366x768: the
  same lines, the same netlist (the replays were not repeated at that size).
- `logs/fam_rec.txt`, `logs/fam_rep.txt` (SCRIPT-DRIVEN, the look's own family probes on the repaired code): every
  ticked entry of the main bar and one entry of each radio group picked once (61 settings; `Debug mode` not picked),
  that log given again in a fresh xschem: `the replay ends with another value than the session in 0 ; with the same
  in 61` (the look, on the code before: 55 and 6); the engine's own values are the same in both; the box of `Undo
  buffer on Disk` comes in the replay as in the session (answered Yes by the probe in both); the tab strip is gone
  after both; no folder chooser came in the replay.
- `logs/old_rep_door.txt`: the look's kept log of the code before given again by the door: as it did (below).
- `logs/fam_other.txt` (script-driven, the two windows brought up by their procs as the look did): ASE-L's and the
  Waveforms window's ticked and radio entries each picked and picked back; the lines are in "Findings", F3.
More states, script-driven, on an untitled or a scratch sheet (`m4.tcl`, `m5.tcl`; their records `m4_*.out`,
`m5_*.out`): the tabs off and a second window: a pick in the second window's own bar (`.x1.menubar.option`) writes
the setting's line, and so does the first window's; a log of settings' lines (the main bar's, one of ASE-L's and
one of the Waveforms window's variables) given again with NO display (`--nogui`): no stop, every value set; the box
of `Undo buffer on Disk` answered Yes and No in the session and in the replay (the issue's Limits have the result).
NOT driven in the user's form: a pick by the keyboard (Alt and the arrows); a detached tab; the 58 other entries of
the main bar by real clicks (script); the replays at 1366x768; the user's own window places and X server.

## The suite, and how each row was seen red

`tests/headless/test_menu_tick_value_in_log_2327.tcl`, registered in `hcases` and `dcases` before
`test_no_untitled_litter` (`check_lists.tcl`: 2 terminators, 0 duplicates, 0 strays).
Red: the suite of my copy run with the binary and the Tcl of the code before
(`XSCHEM=/home/analog/g15base/src/xschem tests/headless/run_suites.sh [--nogui|--logdir] ...`), the records in
`/home/analog/gbs15/R15/S/runs/before_*`.

| row | what it holds | on the code before |
|---|---|---|
| S2327-U1 | what counts as Tk's own (fourteen cases) | RED (the proc is not there) |
| S2327-U2 | a pick in a menu of Tk's hands the log nothing (a stand-in menu) | RED |
| S2327-U3 | a command entry writes what it wrote; `# failed:` | green (a control) |
| S2327-U4 | the namespaces of the three bars' settings are there in a fresh xschem | green (a control) |
| S2327-S1 to S4, S6, S7 | a window of the suite's own with a menu bar: no command, a command that reads the setting, a radio entry, a value put back, a pick that raises, a name with a space and a second cascade | RED, each |
| S2327-S5, S9 | a command entry; a pop-up menu and an option menu, as they were | green (controls) |
| S2327-S8 | a pick in the copy of the menu bar that Tk shows (where a hand picks) | RED |
| S2327-M1 | no entry of the menus that are built is taken for Tk's | RED (the proc is not there) |
| S2327-L1 to L4, L6, L7 | a session in a second xschem with the log on: one entry of each class of the look (A no command, B reads the setting, C names neither), the engine's line that does not hold the value, a radio entry, the box answered No | RED, each |
| S2327-L5 | the engine wrote the setting with its value: that one line, no second | green (a control: before and after) |
| S2327-L8 | every entry of every menu of Tk's file chooser picked while it waits: no line | RED |
| S2327-L9 | the session's log given again in a third, fresh xschem: no stop, the six settings as the session's (the menu's marks and the engine's own value of the constrained move, which the session is seen to have set) | RED (it stops at the `Directory:` line of Tk's chooser) |
| S2327-L10 | the netlist of the `Netlist` press after the replay against the session's: both written, the session's flat (no `.subckt` line though the bench holds a block), the same bytes | RED (other bytes) |
| S2327-L11 | a log of before the change (no setting's lines) replays as it did | green (a control) |
| S2327-L12 | an older log with the line of Tk's chooser still stops there (the Limit) | green (a control) |

On the code before, the display arm and `--logdir` each end `RESULT: 19 FAILED (7 passed)`, `--nogui` `2 FAILED (2
passed)` with two `skip:` lines (`runs/before4_test_menu_tick_value_in_log_2327_*.out`, the suite as it stands at the end; `before2` is the same count one edit of two rows earlier). U1 and M1 are red there
because the proc they ask is not there (`invalid command name "::menu_pick_is_tks"`); every other red row is red by
its own value (U2: the log was handed `::tk::dialog::file::SetFilter2327 x`; S1: `{0 {} 0}` for the pick with no
command; L9: `# replay STOPPED ... can't set "::tk::dialog::file::__tk_filedialog(selectPath)": parent namespace
doesn't exist`; L10: `{written written 1 0 0}`, both netlists written, the session's flat, other bytes). No C code is changed, so there is no "old binary before `make`" run:
the code before is `/home/analog/g15base` (its binary and its Tcl).


## What I ran (three arms: `--nogui`, the display, `--logdir`), the repaired code

My suite, the family and the fences, and every suite a grep of `tests/` found for the wrapper's name, the
registry file's name and a ticked entry picked through a menu (one run per arm, each behind the guard, `TMPDIR` my
own; the records are `/home/analog/gbs15/R15/S/runs/<tag>_<suite>_<arm>.out`; what stands after PASS is the suite's
own last line).

The last state (started after the last edit of any file of the tree but this receipt; tag `last2`):

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_menu_tick_value_in_log_2327` | PASS (4 checks) [2 skip lines] | PASS (26 checks) | PASS (26 checks) |
| `test_context_menu_log` | SKIP (the suite skips itself with no display) | PASS (8 checks) | PASS (8 checks) |
| `test_ase_window` | PASS (72 checks) | PASS (392 checks) | PASS (392 checks) |
| `test_ase_simdlg_0937` | PASS (5 checks) | PASS (55 checks) | PASS (55 checks) |
| `test_wave_keep_selected_2161` | PASS (7 checks) [2 skip lines] | PASS (84 checks) [1 skip line] | PASS (90 checks) |
| `test_flat_netlist_param_scan_2175` | PASS (182 checks) [1 skip line] | PASS (175 checks) [2 skip lines] | PASS (176 checks) [1 skip line] |
| `test_log_lines_replay_as_the_session_went_2232` | PASS (9 checks) [8 skip lines] | PASS (8 checks) [9 skip lines] | PASS (62 checks) [1 skip line] |
| `test_replay_end_sentence_names_each_kind_2299` | PASS (6 checks) | PASS (6 checks) | PASS (6 checks) |
| `test_toggle_editmode_log` | SKIP (the suite skips itself with no display) | PASS | PASS |
| `test_selection_dim_1769` | PASS (34 checks) [3 skip lines] | PASS (92 checks) [2 skip lines] | PASS (94 checks) |
| `test_startup_quiz` | PASS (795 checks) | PASS (880 checks) | PASS (880 checks) |
| `test_issue_stamp` | PASS (102 checks) | PASS (102 checks) | PASS (102 checks) |
| `test_home_isolation` | PASS (123 checks) | PASS (123 checks) | PASS (123 checks) |
| `test_ase_saved_results_1705` | PASS (85 checks) | PASS (98 checks) | PASS (98 checks) |
| `test_registered_banner_1626` | PASS (10 checks) | PASS (10 checks) | PASS (10 checks) |
| `test_selflog_grep_guard` | PASS (392 checks) | PASS (392 checks) | PASS (396 checks) |
| `test_ase_simchoice_1395` | PASS (31 checks) | PASS (31 checks) | PASS (31 checks) |
| `test_fluid_capture_1817` | PASS  [1 skip line] | PASS | PASS |
| `test_no_untitled_litter` | PASS (30 checks) [2 skip lines] | PASS (31 checks) [1 skip line] | PASS (31 checks) [1 skip line] |

The other suites the grep found, in the last state too (tag `after3`):

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_thing_in_hand_given_up_by_u_2117` | PASS (2 checks) [1 skip line] | PASS (2 checks) [1 skip line] | PASS (36 checks) |
| `test_wave_grid` | PASS (525 checks) | PASS (782 checks) | PASS (782 checks) |
| `test_wave_casemode` | PASS (74 checks) | PASS (134 checks) | PASS (134 checks) |
| `test_annot_show_menu` | SKIP (the suite skips itself with no display) | PASS (36 checks) | PASS (36 checks) |
| `test_waves_gate` | PASS (33 checks) | PASS (42 checks) | PASS (42 checks) |
| `test_bindings_file` | NORESULT | PASS | PASS |
| `test_startup_guard_0663` | PASS (23 checks) | PASS (23 checks) | PASS (23 checks) |
| `test_ase_plot_difference_1727` | PASS (53 checks) [27 skip lines] | PASS (209 checks) [1 skip line] | PASS (211 checks) |
| `test_wave_sigbrowser` | PASS (154 checks) | PASS (373 checks) | PASS (373 checks) |
| `test_wave_subwindows` | PASS (302 checks) | PASS (610 checks) | PASS (610 checks) |
| `test_wave_viewer` | PASS (59 checks) | PASS (535 checks) | PASS (538 checks) |

The four suites that name the wrapper and may count lines, on the code BEFORE (`XSCHEM=/home/analog/g15base/src/xschem`),
the same three arms; each verdict is the same as on the repaired code:

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_context_menu_log` | SKIP (the suite skips itself with no display) | PASS (8 checks) | PASS (8 checks) |
| `test_ase_window` | PASS (72 checks) | PASS (392 checks) | PASS (392 checks) |
| `test_ase_simdlg_0937` | PASS (5 checks) | PASS (55 checks) | PASS (55 checks) |
| `test_wave_keep_selected_2161` | PASS (7 checks) [2 skip lines] | PASS (84 checks) [1 skip line] | PASS (90 checks) |

Also, before the last edit of two rows of my suite (L9 and L10 say more; no row was added): my suite three times
in a row on `--logdir` (`runs/soak3_logdir.out`: 3/3), and once on the display arm at 1366x768
(`runs/small_screen_display.out`: PASS, 26 checks). Earlier batches of these suites (tags `fences`, `after`,
`after2`, `final`, `final2`, `last`, `final3`) ended with the same verdicts; their verdict lines are `arms_<tag>.txt` in
my folder.
The `skip:` lines: my suite prints two on `--nogui` (the S, M and L rows need a display: they ran on the other two
arms); `test_context_menu_log`, `test_toggle_editmode_log` and `test_annot_show_menu` skip themselves with no display;
the other suites' skip lines are their own.

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M src/action_registry.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2327-the-session-log-holds-the-value-of-a-ticked-or-radio-menu-entry.md
?? doc/claude/left_1915_batch/receipts/R15-S-fix.md
?? tests/headless/test_menu_tick_value_in_log_2327.tcl
```

## Join

- `src/action_registry.tcl`: nobody else of the first half changes it. The second half's item O (its part 3) reads
  the six lines named at the top. The order a merge must keep inside `::menu_invoke_logged`: the test
  `::menu_pick_is_tks` BEFORE `set var [::menu_pick_setting ...]`, both before `catch {xschem log_action -reset}`;
  `set log0 [::menu_pick_log_size]` between that `-reset` and the `uplevel` that runs the pick; the setting's block
  after `-emitted` is read and before the `if {!$emitted && $cmd ne {}} {` that writes the entry's line.
  Check: `/usr/bin/grep -n 'menu_pick_is_tks \$w\|menu_pick_setting \$w\|log_action -reset\|menu_pick_log_size\]\|list set \$var\|!\$emitted && \$cmd' src/action_registry.tcl`
  shows, inside that proc, those six lines in this order (the grep also shows lines outside the proc).
  Since the repair pass the proc also holds, in this order around them: `set outer [::menu_pick_inside_begin]` right
  BEFORE the `-reset`; `incr ::menu_pick_depth` and `incr ::menu_pick_depth -1` on the two lines around the `uplevel`
  that runs the pick; `::menu_pick_inside_end $outer` as the last thing before the `if {$rc}` that returns. A merge that
  moves the `-reset` moves `set outer ...` with it (the flag is read for the pick around this one before it is cleared).
- `tests/run_regression.tcl`: one line, `"headless/test_menu_tick_value_in_log_2327" \`, before the last entry of
  `hcases` and of `dcases`.
- `src/startup_quiz_bank.tcl`: two entries (`log-menu-tick-holds-value`, `log-holds-no-line-of-tks-chooser`) after the
  entry `log-writes-file-name-once`, under a topic of their own, `Session log: menu picks`. Their proofs quote
  `xschem log_action [list set $var $val]` and `[::menu_pick_is_tks $w $cmd]`, pieces of lines that are this item's alone.
- `doc/claude/TEST_LESSONS.md`: one bullet in section 3, after the bullet that begins "A menu entry pressed by a
  hand is `invoke active`".
- One row of another item's suite is turned (the repair pass): `B2278-C5` of `tests/headless/test_own_deselect_line_2278.tcl`
  (registered in both lists) pinned what the file gains for Highlight > `Compare schematics` with something selected; it
  now expects the engine's `xschem unselect_all` and then the setting's line. No sentence of the product is respelled or
  moved (the grep of `tests/` and of the quiz bank for the comment I corrected: no hit).
- `src/scheduler.c`: the `only_probes` branch of `xschem_cmds_o()` alone (an optional word). `src/xschem.tcl`: the one
  entry's `-command` in `build_widgets` and a comment above it. `doc/xschem_man/developer_info.html`: the command's entry.
  `doc/claude/specs/action_logging.md`: one bullet in section 2.

## Gaps I know of

- What a replay of the ASE-L and Waveforms windows' lines does was not measured (it needs a session and a result in
  the replaying xschem); the lines themselves were read (F2), and the variables' namespaces are there in a fresh
  xschem (row S2327-U4), so the setting's line cannot stop a replay.
- The other doors to the same settings were measured by a sample, not a census (F3).
- A ticked entry picked with a thing in hand (a paste, a wire under way) was not driven. Read: the pick of an entry
  with no command now notes a pick's start (`xschem log_action -reset`, so `hand_start_event()`), as the pick of
  every entry with a command did before; without that, the setting's line would count as the line of the thing's
  start (`hand_start_line()`).
- A ticked entry picked while a form that another menu entry opened still waits: driven by script for File > `Open`
  alone (`m6.tcl`, `m6_new.out`, `m6_base.out`; the Load form takes no grab): the log gains `set ::transparent_svg 1`
  while the form waits and `# declined: xschem load` on its Cancel; on the code before, the comment alone. NOT driven,
  read: where the line of the entry that opened the form is the wrapper's copy of its command, the wrapper finds that
  the log gained a line during the pick and writes no copy. So it was before for a ticked entry WITH a command picked
  meanwhile; for one with no command it is new. I did not find or drive such a pair of entries, and built nothing
  for it (the Limits of the issue say it).
- A pick by the keyboard; Tk's Motif-style chooser; `Debug mode`; a torn-off menu (no menu of the three bars can
  be torn off: read).
- No row of the suite picks an entry of the ASE-L or the Waveforms window: rows S1 to S8 use a window of the
  suite's own that carries a menu bar the same way (`configure -menu`), and the two windows were driven by a probe.
- `test_bindings_file` (not registered; found by the grep because it names the registry file) ends `NORESULT` on
  `--nogui`, the same on the code before; it passes on the other two arms.
- `doc/claude/specs/action_logging.md` section 6 says the log is no replay of a session's settings; a menu's tick
  now is one line of it. I did not touch the spec.

## Findings

### F1 LOW, older, beside the item (not cured): the key `5` changes `View only Probes` and writes no line

Measured with the stock keys on the repaired code (`m4.tcl`, `m4_session.out`: `xschem callback .drw 2 400 300 53 0 0
0`): `only_probes` goes 0 to 1 and the session log gains nothing, where the menu's entry writes `xschem
only_probes`. With no line there is nothing for a replay to carry out (not run). The same family at another door;
the brief says to build nothing there. Cure, not sized: the key's action writes the line
the menu's entry writes.

### F2 LOW, older, beside the item (not cured): two keys and one palette entry write a toggle or a comment, no value

Same run: the key `A` writes `xschem toggle_show_netlist`, the key `$` `xschem toggle_draw_pixmap` (a toggle is
carried out from whatever the replaying xschem has; what such a replay ends with was not measured); the command palette's `Toggle tip of the day at startup` (`by_hand
{startup_quiz::toggle}`, as `palette_run` runs it) writes the `#=` comment of its sentence and no line that a
replay carries out. The key `y` writes `xschem set enable_stretch 1`. The keys `%`, `H`, `V` changed none of the 62
settings in this state and wrote nothing. The toolbar has no button for any of these settings (read: the names
`toolbar_add` is given).

### F3 (a measurement, no fault): the lines of the ASE-L and the Waveforms windows' entries on the repaired code

`logs/fam_other.txt` (script-driven; each entry picked and picked back; `<s>` is the session's key):
- ASE-L, Results > `Auto Plot Outputs After Simulation`: `ase::ui::set_plot_after_sim <s> 0`, its `#=` comment,
  then `set ::ase::ui::plotafter(<s>) 0` (the second line of the issue's Open 5);
- Waveforms, View > `Signal Browser`: `wviewer::browser_toggle 1 <s>`, then `set ::wviewer::browsershow(<s>) 1`;
  Graph > `Grid`: `wviewer::grid_toggle 0 <s>`, then `set ::wviewer::gridshow(<s>) 0` (the same);
- Waveforms, Graph > `Shared X Axis`: `set ::wviewer::sharedx(<s>) 1`, then `wviewer::sharedx_toggle <s>`; Cursors >
  `Cursor A`, `Cursor B`, `Readout`: `set ::wviewer::cva(<s>) 1`, then `wviewer::cursor_toggle <s> 1` (and so on):
  these four read the tick, and the tick was in no line before;
- Waveforms, Options > Case Mode (four radio entries): `set ::wviewer::casemodepick(<s>) fold`, then
  `wviewer::set_case_mode <s> fold`;
- ASE-L's three `Annotate` entries: disabled with no result loaded, not picked.
`test_ase_window`, `test_ase_simdlg_0937` and `test_wave_keep_selected_2161` end with the same counts before and
after on the three arms.

### F4 (said for the look's record): the `Directory:` line of Tk's chooser stops a replay in a fresh xschem too

The look measured the `Files of type:` line as the one that stops a typed replay. Row S2327-L9 on the code before:
`# replay STOPPED in {...}: can't set "::tk::dialog::file::__tk_filedialog(selectPath)": parent namespace doesn't
exist` (the namespace is made when a chooser first comes up). New logs hold neither line; an older log still does
(the issue's Open 2).

### F5 (the brief's premise, measured otherwise): the look's class D is mostly the wrapper's own copy

Of the 25 entries of the look's class D, 3 write a line of the engine with the value (`Enable stretch`, `Enable
orthogonal wiring`, `Dim unselected objects`); `View only Probes` and the radio entries are written by the
wrapper as a copy of the entry's constant command, EXCEPT the View > `Dimming amount` entries, whose own proc writes
its line (`selection_dim_percent_set 40`), so their setting's line comes second (corrected in the repair pass; the
second reading measured it). Built as confirm card C2 says. And two entries the look put in
its classes B and C write a line of the engine that does not hold the value (`Auto Join/Trim Wires` ticked on,
`Set 'lvs_ignore' variable`): the issue's Open 4.

### F6 LOW, mine, read and not driven (not cured): a ticked entry with no command picked while a form waits

New with this change for an entry with no command (for one with a command it was so before): the pick notes a
pick's start and its setting's line counts as a line written, so if the entry that opened the still-waiting form
gets its line from the wrapper's copy of its command, the wrapper writes no copy when the form ends. Driven by
script only for File > `Open` (`m6_new.out`, `m6_base.out`), whose line is the door's own: there the log holds the
setting's line and then `# declined: xschem load`, the comment as before. I found no pair of entries that shows the
loss and built nothing for it. Cure, not sized: the wrapper keeps the outer pick's state across a pick made inside it.

### What changed that nobody asked for (measured against the code before)

- After picks in the chooser of Tools > `Replay action log...` and `Cancel`, the log holds `# declined:
  replay_action_log_dialog` (`work/tkd_session2.log`); the look's log of the same steps on the code before
  (`/home/analog/gbs15/R15/LB/work/tkd_session2.log`) holds Tk's two lines and no such comment. Reason: a pick of
  Tk's own no longer counts as a line the door wrote.
- The Command window shows the setting's line (`m4_session.out`, its last line: the pane's last lines).
- A pick of an entry with no command now notes a pick's start (`xschem log_action -reset`) and counts as a line
  written; before it did neither (the Gaps say what follows from it and what was not driven).
- One key further on (`m4_session2.out`, `m4_W_replay.out`, script-driven): a wire typed in the Command window, a
  ticked entry with no command picked, `xschem undo` typed: the wire is gone, the setting stays (a pick is no undo
  step, as before); that log given again in a fresh xschem ends the same (1 wire, `modified` 1, the tick 1).
- A log written by the code before (`/home/analog/gbs15/R15/LB/work/flat_session.log`, the look's kept log) given
  again on the repaired code by the door with real clicks (`logs/old_rep_door.txt`): `flat_netlist=0`, `# replayed
  action log`, and the `Netlist` press writes the hierarchical netlist (8 lines that begin `.subckt`): as it did.

## Decisions that are the user's

Open cards (built: the narrow reading; the issue file's Open list has them, 1 to 5):
1. The setting's line for a ticked or radio entry of a menu that is NOT under a window's menu bar. Built: none, as
   before. Why narrow (the reason corrected in the repair pass): nothing was found that changes a setting whose value
   the log then lacks. The sheet's context menu and a tab's menu hold no ticked or radio entry; the Waveforms axis
   menu's two radio entries run `wviewer::set_axis_scale <session> <strip> <axis> 0|1`, whose own line holds the value
   (row S2327-W3 gives it again); the Descend form's `View` and `Iteration` option menus set a choice that the form's
   `OK` uses, so a setting's line would set a variable no one reads once the form is gone (the form is item O's
   ground). The write trace on the Descend form's variable (`hi_descend_dlg_pathupd`) is there only while the form is
   up and returns at once where the form's label is not there: it was not the reason.
2. An older log with a line of Tk's chooser still stops when given again (the look's cure 2 of thing 3: not built).
3. `Undo buffer on Disk` given again asks its box and waits (not changed).
4. The setting's line AFTER the pick's own line, wherever the pick itself wrote a line while it ran (the engine's
   line without the value, the entry's own proc's line, a comment first: the issue's Open 4 names the kinds). The
   other way: leave those entries as they were.
5. The second line of three entries of the ASE-L and Waveforms windows whose own proc writes the value in its own
   words.

Confirm cards (choices I had to make to build at all; one line each: asked, chosen, the other option):
- C1 the menus reached: asked "a pick of a ticked or radio entry"; chosen: only a menu under a window's menu bar,
  found by the widgets (the top menu is the window's `-menu`, or Tk's copy of it, `-type menubar`); other: every menu.
- C2 class D: the brief says the look's class D gets no second line; chosen: no second line only where the pick
  itself wrote the engine's `xschem set <variable> <value>` (3 entries); the 21 radio entries and `View only Probes`
  of class D get the setting's line, because their line is the wrapper's copy of the command (measured) and the
  look measured `constr_mv`'s mark wrong after a replay; other: a list of entries in the wrapper.
- C3 a pick that raises: chosen: the setting's line is written (Tk has set the value), then `# failed:`; other: no
  setting's line for a failed pick.
- C4 the line's form: `set ::<name> <value>` written as a Tcl list; a name given without `::` is written with it.
- C5 a pick of an entry with no command now begins as every other pick (`-reset`); other: write the line without it.
- C6 a pick of Tk's own is handed on before `-reset`: the door that opened the chooser keeps its own line (measured:
  after picks in the chooser and Cancel the log holds `# declined: replay_action_log_dialog`, where the look's log of
  the code before held Tk's two lines and no such comment).
- C7 L5: nothing built (measured).
- C8 the quiz: two questions under a new topic `Session log: menu picks` (the topics about the log are full).

What I searched before building (COMMON.md, point 76): `doc/claude/issues` for `ticked`, `checkbutton`,
`menu_invoke_logged`, `tk::dialog::file`, `SetFilter`, `file_dialog_recent_pick`, and the marks `THE RULING IS STILL
THE USER'S` and `leave ... for me` among the issues about the log; `tests/headless/owed.sh show` (read only). Issue
1619's Open 5 (`rule/1619`: the menu wording, and whether a replay runs into the current session or a fresh one) is
the user's: nothing of it is built or touched. Issue 0066 (2 July) left the engine's `xschem set` of a display or
session setting without a line of its own: not changed, said in the issue's Limits.

## What the driver must decide

1. Confirm C1 (only menus under a window's menu bar) and C2 (which entries get no second line): both narrow the
   brief's words by what was measured; the other options are named there.
2. The issue's Open 4 and 5: the setting's line after an engine's or an own proc's line (five entries in all).
3. F1 and F2: a card for the keys and the palette entry that leave a setting's value out of the log (older; not
   built here, by the brief).
4. Whether `doc/claude/specs/action_logging.md` section 6 gets a sentence (not touched).
5. Item O (its part 3): the six changed lines of `::menu_invoke_logged` are listed at the top; a pick of Tk's own
   and a pick of a ticked entry of a form's option menu still pass straight through, so the Descend form's two
   option menus write nothing, as before.
6. F6: a ticked entry with no command picked while a form that another entry opened still waits now counts as a
   pick (read, not driven beyond File > `Open`): leave it as the Limit it is, or have the wrapper keep the outer
   pick's state.

## About my own runs

- Time: started 06:32:23, the build and its measurements done by about 07:15, the papers and the last runs after; my last start ended at 07:48:18, this receipt was filled at 07:48:54 (76 of the 130 minutes). The guard never
  waited (`/home/analog/gbs15/R15/S/waits.log` is empty; 0 s). The load read between 3.5 and 8.
- Every start was `sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3 env -u DISPLAY -u WAYLAND_DISPLAY
  AUDIT_DISPLAY=private AUDIT_SCREEN=1920x1080x24 TMPDIR=/home/analog/t15/s ...` with `tests/headless/run_suites.sh`
  or `timeout 400 tests/headless/gated_xschem.sh [--nogui] --pipe -q --nolog --script <probe>`, from my copy's root; a
  probe that reads the session log had `--logdir <a folder under /home/analog/gbs15/R15/S>` in place of `--nolog`;
  the user's-form runs went through `gated_xschem.sh` as well, which started, in place of the binary, a shell that
  runs the user's start line from my scratch workarea (the look's `run.sh`, copied with my paths), their session
  logs in my `TMPDIR`; one process tree at a time. The suite runs
  were started as batches that run one suite after the other (`arms.sh`; the tags are named above), the long ones
  as a background task of the harness, and no other start of mine ran beside one. No run ended at its `timeout`; no `kill`; no sub-agent;
  nothing on the user's screen; no permission check refused anything; no build (no C code changed); nothing
  committed; the simulator was not run.
- My probes' own mistakes, each repaired and run again: `m1.tcl` first ended at once (the script had no wait: the
  window was not up); `m2.tcl` first read a separator's label (the form then went by my probe's own bound of 30 s
  and the record of that try is overwritten); `m2.tcl` typed first needed the Command window, which is there only
  with the session log on (started again with `--logdir` of my own); `m4.tcl` first drew its wire by a script's
  call, which writes no line (replaced by a line typed in the Command window: `m4_session2.out`); the first cut of
  `::menu_pick_setting` asked `winfo toplevel` of a menu, which answers the menu itself, and then took a
  menubutton's own menu for a menu bar (both seen red in my suite, rows S1 to S7 and S9, and repaired).
- The shared session logs: the newest `/tmp/Xschem.log*` before my first start is of 14 December 15:29:00, and after
  my last start the same: no start of mine wrote there. `/tmp/xschem_emergencysave_*`: none is left by a run of
  mine (the one folder dated today after 06:32 is of 06:32, before my first start at 06:38:02).
- My temp folder `/home/analog/t15/s` is empty again (the nine session logs of the user's-form runs, `Xschem.log` and `Xschem.log.1` to `Xschem.log.8`, removed by their full names at 07:48:34, after my last start; the drivers removed their own throwaway homes).
- Autosave files (`*~.sch`, `*~.sym`, `tests/headless/.scratch` left out) in my copy: 0 at my start, 0 at my end;
  in my scratch workarea 0. `git status --short` of my copy is above; nothing else in it changed.
- Left in my folder for the reader: `/home/analog/gbs15/R15/S/wa` (the scratch workarea: a copy of my copy's
  `sky130A`, 18 MB, and two links; the family run's `Use 'simulation' dir` pick made a `simulation` folder in it),
  `home` (the throwaway HOME of the user's-form runs), `sc/` (the look's helpers with my paths), `work/` (kept logs
  and netlists), `logs/`, `runs/`, the probes `m1` to `m6` with their records, and the folders `m1log`, `m2log`, `m2log_typed`, `m4log`, `m5log` and
  `m6log` (the session logs of those probes' last starts, kept in my folder by `--logdir`). Nothing in `/home/analog/gbs15/R15/LB` was changed.
- `doc/claude/TEST_LESSONS.md` was not read whole: I read its headings and the bullets about rows that read the
  session log, a replay in a second process, a child xschem with `--logdir`, menu picks and spies on
  `xschem log_action` (sections 1, 2, 3 and 5), before the suite was written.

# Repair pass

After the second reading (`/home/analog/gbs15/driver/verify15_S1.md`) and the driver's rulings on it
(`/home/analog/gbs15/R15/rulings15_S1.md`). Started 09:47:49 by `date`, 15 December 2026. Probes, records and
stand-ins: `/home/analog/gbs15/R15/S/r1/` (`runs/<tag>_<suite>_<arm>.out`, `arms_<tag>.txt`, `out/<tag>.txt`). Built:
rulings 1, 2, 4, 5, 7, 8 and the row of ruling 9. Not built, by the rulings: 3 (the keys; the issue's Limits name them
now) and 6.

## What is built

### Ruling 1: row B2278-C5 of `test_own_deselect_line_2278` is turned

The row picks Highlight > `Compare schematics` with R1 selected and pins what the file gains. It now expects the
engine's `xschem unselect_all` and then `set ::compare_sch <the value a tick gives: the other one than before the
pick>`, with the reason in a comment above it. `--logdir`: red on the copy as it stood (`RESULT: 1 FAILED (37
passed)`, tag `red0`), turned, green (38 checks, tag `green1`), red again with a stand-in share folder whose wrapper
drops the setting's line (`share_noset`: 1 FAILED, B2278-C5 alone, tags `red1_standin`, `red_noset`), and red with the
binary and Tcl of the code before the item (`XSCHEM=/home/analog/g15base/src/xschem`: 1 FAILED, the same row, tag
`red1_before`). Issue 2278's own sentences about the entry (its line is shown as before) still hold and are not changed.

### Ruling 2: Highlight > `View only Probes` ends as its tick says

- `xschem_cmds_o()` (the dispatcher's function for the sub-commands that begin with `o`), the `only_probes` branch:
  `xschem only_probes 0|1` sets the view to that state; with no word it
  switches, as before; a word that is neither 0 nor 1 switches too, as every word did (the branch ignored its words).
- `build_widgets`: the entry's command is `xschem only_probes $::only_probes` (was the bare command). Tk has set the
  tick's variable when the command runs.
- Measured the same way before and after, in one xschem each on a fresh home (`op.tcl`; `out/op_before.txt`,
  `out/op_after.txt`): the key `5` as a REAL key with the pointer over the sheet (four presses) and as `xschem
  callback .drw 2 400 300 53 0 0 0`; the bare command called by a script (four calls, and once after a script had set
  the variable); a log of the build of before (the one line `xschem only_probes`) given again by the door's runner
  with the view off and with the entry ticked; the entry's accelerator (`5`). 0 lines of those differ. The entry's own
  lines differ as meant: the log gains `set ::only_probes 1` and `xschem only_probes $::only_probes` (invoke and a
  real click in Tk's copy of the bar), and a pick made where a script had set the variable with the view still off
  now ends with the tick and the view off (before: both on).
- The reader's replay, red first on the copy as it stood (`out/repb_before.txt`, row `V|69`: `pre=1 end=0/off
  session=1/ON OTHER`, 84 of 85 as the session); after (`out/repb_after.txt`): `end=1/ON ... SAME`, 85 of 85.
- The command palette and the toolbar, read: the palette lists the action table, and neither `src/actions.csv` nor any
  C file names an action for this view; no `toolbar_add` names it. Nothing changed there. The suites that call the
  bare command (`test_selection_dim_1769`, `test_walks_leave_window_1916`) are in the runs below.
- Rows (the suite's new group P, and L13, L14, L11, L11b). Before `make`, on the binary that was still the old one
  with the new Tcl (tag `oldbin_P`, `--logdir`): `S2327-P1` and `S2327-P2` red, `S2327-P3` (the key 5) green, 27
  passed; after `make`: all green.

### Ruling 4: a pick made while another entry's form waits leaves that entry its line

`::menu_pick_inside_begin` (what the log's one flag says for the pick around this one, read before this pick's
`-reset`; {} for a pick inside no other), `::menu_pick_inside_end` (puts it back: `-nothing` where the pick around it
had its line, else `-reset`), `::menu_pick_depth` (the picks under way on Tcl's stack). Red first on the wrapper as
it stood: by real clicks (`f6.tcl`, the reader's probe: `out/f6_before.txt`, each of the three pairs gained `set
::transparent_svg 1` alone) and in the suite (tag `r4red`: rows I1 to I6 red, 32 passed). After: the three pairs by
real clicks gain the tick's line and then `property_search`, `xschem merge`, `update_schematic_header`
(`out/f6_after.txt`); rows I1 to I6 green. Rows I4 and I5 are a second entry's form inside the first's, left in either
order; I6 is a pick inside a pick inside a pick; U5 holds what the wrapper asks of the flag, in order, also where the
pick around it had its line already (`-nothing`: no second line). With `::menu_pick_inside_end` made empty
(`share_noback`): U5 and I1 to I6 red, no other row.

### Ruling 7: the rows the suite did not hold

- `S2327-L14`: the session's log given again in a fresh xschem where `View only Probes` and `Flat netlist` were ticked
  and the other entry of the constrained move's group picked in the menu before the replay; ends as the session.
- `S2327-W1` (ASE-L, Results > `Auto Plot Outputs After Simulation`), `S2327-W2` (Waveforms, Graph > `Shared X
  Axis`): a session of the suite's own, the windows brought up by their procs, the entry picked, picked back, its
  lines given again by the door's runner in that xschem. They read the session log's file: `--logdir` and the full
  regression's display lane; a `skip:` line elsewhere.
- The control rows made red by a stand-in: `S2327-U4` with the Waveforms window's namespace taken away at the end of
  the startup file (`share_nons`, `--nogui`: U4 alone red, `{1 1 ::wviewer}`); `S2327-L11` with a replay door that
  ticks a setting the log does not name (`share_runner`: L11 and L12 red, no other).

### Ruling 9: the Waveforms axis menu's line (small: built)

`S2327-W3`: `Log X` of the first strip picked in the axis menu (built by `wviewer::axis_menu_build`); the log gains
the one line `wviewer::set_axis_scale <session> 0 x 1` and no setting's line; the scale put back and the line given
again: logarithmic again. Green before and after the item (a control).

### Rulings 5 and 8: the papers

The issue file: the order of the two lines is said by its rule (What it does now, Open 4), `View only Probes` and the
pick inside a pick are in What it does now, the Limits name `Use netlist directory`, the keys of ruling 3 (with the
menu's labels, read in `build_widgets`) and what is not told apart. The tip question `log-menu-tick-holds-value`: its
`why` said "writes the setting's own line first"; it says "writes the setting's own line too: here set
::flat_netlist 1, and then the entry's line" (true of that entry; the order elsewhere is the rule above). Its
sentence "the log ends with those entries ticked as in the session" holds with ruling 2 built. The spec: one bullet in
section 2 of `doc/claude/specs/action_logging.md`; section 6 untouched. This receipt: the reason of C1, the sentence
about the radio entries (F5) and Open card 4 are corrected above. Issue 1619's Open 5 and its menu wording, issue
2240's Open 4 (b) and issue 1620's points: nothing of them is touched, reworded or named as a next step.

## How each new or turned row was seen red

| row | red by |
|---|---|
| B2278-C5 (turned) | the copy as it stood (old expectation); `share_noset`; the code before the item |
| S2327-P1, P2 | the old binary before `make`; the code before the item; `share_bare` (the bare command made to do nothing) |
| S2327-P3 | `share_bare` (a control on both binaries: the key is as it was) |
| S2327-L13, L14 | the entry's command as it was before the pass (`share_oldentry`: P2, L11, L13 and L14 red, L14 with the replay's settings other than the session's); the code before the item; `share_noset`; L14 also `share_bare` |
| S2327-L11 (widened), L11b | `share_bare`; L11 also `share_runner` and the code before the item (its log holds no line to turn back) |
| S2327-I1 to I6 | the wrapper as it stood before ruling 4 (tag `r4red`); `share_noback`; the code before the item |
| S2327-U5 | `share_noback`; the code before the item (the group aborts: no such variable) |
| S2327-W1, W2 | `share_noset`; the code before the item (the group aborts at `::menu_pick_log_size`) |
| S2327-W3 | not seen red (a control: green on `share_noset`; on the code before the item its group aborts before it) |
| S2327-U4 | `share_nons` |

On the code before the item the suite ends `33 FAILED (7 passed)` with `--logdir` and `4 FAILED (2 passed)` with
`--nogui` (tags `red_base`); with the setting's line dropped (`share_noset`) `24 FAILED (18 passed)`.

## The reader's table, before and after the pass

The reader's two census probes run again on the copy after the pass, against the reader's own records of the copy
before it (`/home/analog/gbs15/R15/Sv/out/`), the header lines and the folders' names left out:
- the main bar, 85 entries picked (`cen.tcl`): the lines each pick gained and the values: 1 line differs (entry 69,
  `View only Probes`: its command); the END in a fresh xschem: 0 differ (85 as the session); the END where the
  setting was put at the other value first: 1 differs (entry 69, now `SAME`: 85 of 85);
- the ASE-L and Waveforms bars in the user's form (`win.tcl`, the start line typed from a scratch workarea of mine,
  a copy of the kept copy of the user's settings, the saved state `ngspice_state1`), 11 entries picked: lines, END in
  both modes: 0 differ (11 and 11 as the session);
- the old build's log (the reader's 85 slices of the code before) given again on the new build: 0 lines differ from
  the reader's record of the same before the pass, and 0 from the old build's own.

## Confirm cards (choices the rulings do not spell out; one line each: asked, chosen, the other option)

- C9 (ruling 2) a word that is neither 0 nor 1: chosen: it switches, as every word did before (no caller's result
  changes); other: refuse it.
- C10 (ruling 2) who writes the entry's line: chosen: the wrapper's copy of the command, which names the tick
  (`xschem only_probes $::only_probes`, after `set ::only_probes <value>`), the engine writes none; other: the engine
  writes `xschem only_probes 1` itself (a script's call with a word would then be logged too).
- C11 (ruling 2) `doc/xschem_man/developer_info.html`: chosen: the command's entry follows the comment, by hand;
  other: leave the page.
- C12 (ruling 4) what is put back: chosen: exactly what the flag said for the pick around this one when this one
  began; so a line that the waiting entry's own form writes from a button while a second entry's form waits inside it
  counts for the second entry (read, not driven: the issue's Limits); other: count every line written while a second
  form waits for both picks (then the first entry's line is lost whenever the second wrote its own: rows I4 to I6
  would be red).
- C13 (ruling 4) what "inside" is: chosen: a pick that begins while another menu pick is under way on Tcl's stack; a
  pick made while a form waits that a key or a toolbar button opened is as before (Limits); other: every form that
  waits.
- C14 (ruling 1) the turned row pins the value a tick must give (the other one than before the pick), not the value
  it reads back; other: read the variable.
- C15 (ruling 7) rows W1 to W3 run where the session log is written (`--logdir`, the display lane) and give the lines
  again in the same xschem after the entry was picked back; other: a second and third xschem for them.
- C16 (ruling 2) the old-log rows: L11 now holds the bare `xschem only_probes` of an older log and L11b pins that
  such a log, given again where the view was on, ends OFF, as it did; other: no row for the old behaviour.
- C17 (ruling 5) the tip question's `why` loses the word "first" (above); other: leave it.
- C18 one more control row, `S2327-U5`, and one bullet in `doc/claude/TEST_LESSONS.md` section 3.
- C19 no new tip question for the command's new word (`xschem only_probes 0|1`): the question
  `log-menu-tick-holds-value` holds for the entry now; other: one question more under `Session log: menu picks`
  (the topic holds two).

## What I ran after the last edit of the tree's code

Each start behind the guard, `nice -n 15 ionice -c 3 env -u DISPLAY -u WAYLAND_DISPLAY AUDIT_DISPLAY=private
AUDIT_SCREEN=1920x1080x24 TMPDIR=/home/analog/t15/s tests/headless/run_suites.sh [--nogui|--logdir] <suite>`, one
after the other (`final1.sh`, `final2.sh`, `final3.sh` in my folder; the records `runs/<tag>_<suite>_<arm>.out`).
What stands after the verdict is the suite's own last line; `-` is an arm not run in this pass.

The item's suite, the turned suite, the tip questions and the fences:

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_menu_tick_value_in_log_2327` | PASS (6 checks) [4 skip lines] | PASS (39 checks) [1 skip lines] | PASS (42 checks) |
| `test_own_deselect_line_2278` | PASS (9 checks) [1 skip lines] | PASS (9 checks) [1 skip lines] | PASS (38 checks) |
| `test_startup_quiz` | PASS (795 checks) | PASS (880 checks) | PASS (880 checks) |
| `test_issue_stamp` | PASS (102 checks) | - | - |
| `test_home_isolation` | PASS (123 checks) | - | - |
| `test_registered_banner_1626` | PASS (10 checks) | - | - |
| `test_snprintf_fmt_1608` | PASS (48 checks) | - | - |
| `test_selflog_grep_guard` | PASS (392 checks) | - | PASS (396 checks) |
| `test_ciw_autocomplete` | NORESULT | - | - |

`tests/headless/test_action_replay.sh` (started as itself, armed by its own first line): `RESULT: ALL PASS`, rc 0.
`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15s`: hcases and dcases end on
`headless/test_no_untitled_litter`, dups 0, strays 0, quiz complete. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. `make -q -C src`: rc 0 (one serial `make -C src` after the C edit, no warning).

The family (the brief's list and this receipt's first table), with the two suites that call the bare `xschem
only_probes`:

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_context_menu_log` | SKIP [1 skip lines] | PASS (8 checks) | PASS (8 checks) |
| `test_ase_window` | PASS (72 checks) | PASS (392 checks) | PASS (392 checks) |
| `test_ase_simdlg_0937` | PASS (5 checks) | PASS (55 checks) | PASS (55 checks) |
| `test_wave_keep_selected_2161` | PASS (7 checks) [2 skip lines] | PASS (84 checks) [1 skip lines] | PASS (90 checks) |
| `test_flat_netlist_param_scan_2175` | PASS (182 checks) [1 skip lines] | PASS (175 checks) [2 skip lines] | PASS (176 checks) [1 skip lines] |
| `test_log_lines_replay_as_the_session_went_2232` | PASS (9 checks) [8 skip lines] | PASS (8 checks) [9 skip lines] | PASS (62 checks) [1 skip lines] |
| `test_replay_end_sentence_names_each_kind_2299` | PASS (6 checks) | PASS (6 checks) | PASS (6 checks) |
| `test_toggle_editmode_log` | - | - | PASS |
| `test_selection_dim_1769` | PASS (34 checks) [3 skip lines] | PASS (92 checks) [2 skip lines] | PASS (94 checks) |
| `test_ase_saved_results_1705` | - | - | PASS (98 checks) |
| `test_ase_simchoice_1395` | - | - | PASS (31 checks) |
| `test_fluid_capture_1817` | - | - | PASS |
| `test_no_untitled_litter` | - | - | PASS (31 checks) [1 skip lines] |
| `test_walks_leave_window_1916` | PASS (151 checks) [23 skip lines] | PASS (212 checks) | PASS (212 checks) |

The suites the second reading's greps found (a bar's menu path, `invoke` and the log; the ticked entries' labels; the
other two bars' settings), the four more of this receipt's own grep, and the nine names of the reader's two grep
files that were in neither list, each on `--logdir`:

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_log_ends_as_session_2241` | - | - | PASS (73 checks) |
| `test_ase_replay_starts_no_simulation_2257` | - | - | PASS (27 checks) |
| `test_ase_campaign_gui_1464` | - | - | PASS (164 checks) |
| `test_ase_dialogs` | - | - | PASS (408 checks) |
| `test_ase_final` | - | - | PASS (82 checks) |
| `test_ase_replace_keeps_1765` | - | - | PASS (274 checks) |
| `test_calc_plot` | - | - | PASS (133 checks) |
| `test_drag_abort_backup_1716` | - | - | PASS (114 checks) |
| `test_netlist_case_collision` | - | - | PASS (41 checks) |
| `test_no_at_a_save_writes_autosave_2098` | - | - | PASS (38 checks) |
| `test_op_annot` | - | - | PASS (494 checks) |
| `test_op_dump_altshow` | - | - | PASS (71 checks) |
| `test_terminal_doors_no_terminal_said_2159` | - | - | PASS (27 checks) |
| `test_terminal_setting_unread_says_one_sentence_2215` | - | - | PASS (15 checks) |
| `test_wave_wheel_two_scales_2187` | - | - | PASS (167 checks) |
| `test_ase_find_var_1909` | - | - | PASS (303 checks) |
| `test_run_keyboard_stays_2121` | - | - | PASS (32 checks) |
| `test_wave_axes_dialog_1927` | - | - | PASS (221 checks) |
| `test_wave_overlay_latest_1780` | - | - | PASS (801 checks) |
| `test_wave_pan_line_axes_form_2207` | - | - | PASS (49 checks) |
| `test_wave_sigbrowser_0319` | - | - | PASS (35 checks) |
| `test_wave_sigbrowser_i12` | - | - | PASS (126 checks) |
| `test_wave_sigbrowser_i1315` | - | - | PASS (192 checks) |
| `test_ase_plot_outputs` | - | - | PASS (295 checks) |
| `test_wave_axis_undo_and_follow_1971` | - | - | PASS (68 checks) |
| `test_wave_clear_all` | - | - | PASS (76 checks) |
| `test_wave_emptied_fit_y_2279` | - | - | PASS (89 checks) |
| `test_wave_empty_strip_and_undo_1945` | - | - | PASS (70 checks) |
| `test_wave_expr_reattach_1734` | - | - | PASS (76 checks) |
| `test_wave_modes` | - | - | PASS (489 checks) |
| `test_wave_split_keeps_axis_kind_1942` | - | - | PASS (79 checks) |
| `test_export_that_writes_takes_line_away_2158` | - | - | PASS (13 checks) |
| `test_op_param_store_1245` | - | - | PASS (165 checks) |
| `test_readonly_action_dispatch` | - | - | PASS (4 checks) |
| `test_u_gives_up_a_line_or_a_shape_2045` | - | - | PASS (185 checks) |
| `test_annot_declutter_1244` | - | - | PASS (134 checks) |
| `test_ase_persist` | - | - | PASS (172 checks) |
| `test_close_other_window_1720` | - | - | PASS (137 checks) |
| `test_phase_own_strip_2022` | - | - | PASS (48 checks) |
| `test_selection_look_pixels` | - | - | PASS (201 checks) |
| `test_wave_sigbrowser_i11` | - | - | PASS (74 checks) |
| `test_wave_sigbrowser_i14` | - | - | PASS (109 checks) |
| `test_wave_sigbrowser_keys` | - | - | PASS (49 checks) |
| `test_wave_sigbrowser_panes` | - | - | PASS (115 checks) |

The other suites of this receipt's second table, on `--logdir`:

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_thing_in_hand_given_up_by_u_2117` | - | - | PASS (36 checks) |
| `test_wave_grid` | - | - | PASS (782 checks) |
| `test_wave_casemode` | - | - | PASS (134 checks) |
| `test_annot_show_menu` | - | - | PASS (36 checks) |
| `test_waves_gate` | - | - | PASS (42 checks) |
| `test_bindings_file` | - | - | PASS |
| `test_startup_guard_0663` | - | - | PASS (23 checks) |
| `test_ase_plot_difference_1727` | - | - | PASS (211 checks) |
| `test_wave_sigbrowser` | - | - | PASS (373 checks) |
| `test_wave_subwindows` | - | - | PASS (610 checks) |
| `test_wave_viewer` | - | - | PASS (538 checks) |

The item's suite three times more on `--logdir` (tag `soak`), on a screen of 1366x768 (tag `small`), and with the
entry's command as it was before the pass (a stand-in share folder, `share_oldentry`):

- tag `soak`: `test_menu_tick_value_in_log_2327`, `--logdir`: PASS (ALL PASS (42 checks)); `test_menu_tick_value_in_log_2327`, `--logdir`: PASS (ALL PASS (42 checks)); `test_menu_tick_value_in_log_2327`, `--logdir`: PASS (ALL PASS (42 checks))
- tag `small` (1366x768): `test_menu_tick_value_in_log_2327`, `--logdir`: PASS (ALL PASS (42 checks)); `test_own_deselect_line_2278`, `--logdir`: PASS (ALL PASS (38 checks)); `test_menu_tick_value_in_log_2327`, the display: PASS (ALL PASS (39 checks)) [1 skip lines]
- `share_oldentry`: `test_menu_tick_value_in_log_2327`, `--logdir`: FAIL (4 FAILED (38 passed))

The item's suite once as the full regression's display lane starts a case (from `tests/`, a relative script path,
`--logdir`, a startup folder of my own; through `gated_xschem.sh` with a start script in the binary's place,
`gate.sh`): 42 `ok:` lines, `OVERALL: ok (42 checks)` and `RESULT:` last, the startup folder empty afterwards, no
new file in the tree.

`test_ciw_autocomplete` (not registered; found because it reads the generated list of sub-commands, which `make`
writes again from `scheduler.c`: the list's bytes are the same as the code before's): it gives no verdict under the
launcher on any arm, and none on the code before the item either: `test_ciw_autocomplete`, the display: NORESULT (run 1/1 (exit 1 — binary never reported)); `test_ciw_autocomplete`, `--logdir`: NORESULT (run 1/1 (exit 0 — binary never reported)); on the code before the item: `test_ciw_autocomplete`, `--nogui`: NORESULT (run 1/1 (exit 0 — binary never reported)); and `--nogui` after the pass: NORESULT.

## Gaps I know of (the repair pass)

- NOT DRIVEN IN THE USER'S FORM (the start line of the bandgap bench, the user's settings, real clicks and keys), door
  by door:
  - Highlight > `View only Probes` by a real click and the key `5` as a real key: driven on a fresh home with an
    untitled sheet and the stock keys (`op.tcl`), not with the user's start line, settings and Cadence key set (the
    key there: the second reading's record of before the pass; the key's code is not changed).
  - The entry's new line given again by the door and typed in the Command window: driven by script, not by real
    clicks and keys. The whole log of the 85 picks of after the pass, in a fresh xschem where `View only Probes` was
    ticked first (the reader's `typed.tcl` with that one pick added): `replay_action_log_run <file>`, `replay_action_log
    <file>` and `source <file>` each put into the Command window's field and carried out by `ciw_exec`, and Tools >
    `Replay action log...` by `invoke` with Tk's chooser up for real (`out/typed_{typed,seam,source,door}_pre.txt`): no
    `STOPPED`, the view of the probes on, 60 of the probe's 61 variables at the value of their own pick (the one other
    is finding F9 below: the probe's reading, the session ends so too).
  - A tick made while a form waits: real clicks in Tk's copy of the bar on a fresh home (`f6.tcl`, the three pairs),
    not in the user's form. A second entry's form inside the first's, and three deep (rows I4 to I6): `invoke` and the
    forms' `Cancel` by `invoke` only.
  - The ASE-L and Waveforms windows' entries: `invoke` only, in the user's form (`win.tcl`, 11 entries) and in rows
    W1 to W3; no real click in those two bars in this pass. The axis menu was built by its proc, not posted by a
    right click.
  - Nothing by hand at 1366x768 (the suite once there, above).
- One key further on (`u`, the redo, Delete, the key `q`'s form) after a pick of `View only Probes` or after a tick
  made inside a form: not pressed in this pass. A pick is no undo step (the second reading pressed `u` after ten other
  picks).
- `View only Probes` in a second window or tab: not driven. Read: every window's entry names the one global variable,
  which the engine writes for the window that is current, as before.
- A line that a waiting entry's own form writes from a button while a second entry's form waits inside it (confirm
  card C12), and a pick made while a form waits that a key or a toolbar button opened (C13): read, not driven.
- `S2327-W3` was not seen red.
- The suites of the family were run on `--logdir` (where their rows about the log run); on the other two arms only
  the ones in the family's table above.

## Findings (the repair pass)

### F9 LOW, older, beside the item (not built): after Highlight > `Compare schematics` on an untitled sheet the menu's variable of the netlist format reads `spice` while the engine keeps the format picked

Met when the whole log of the 85 picks was given again (above). In the census's own session (`nt2.tcl`,
`out/nt2_rec.txt`; an untitled sheet whose file is not on disk, so the compare meets no file: the box `Unable to open
file: .../untitled.sch` at every redraw, the second reading's F8): Options > Netlist format / Symbol mode > `Symbol
global attrs` picked (the variable `netlist_type` and the engine's value both `symbol`), and 33 picks later the pick
of `Compare schematics` leaves the variable at `spice` with the engine still at `symbol`; the session ends so, and so
does the replay of its slices (`out/nt2_repa.txt`). The same on the code before the item (`out/nt2_rec_base.txt`).
With only `Symbol global attrs` and `Tabbed interface` picked the two stay together (`out/nt_after.txt`,
`out/nt_before.txt`). Which line of the compare writes the variable was not looked for. It belongs with the second
reading's F8 (ruling 6: noted for the next batch).

## What the driver must decide (the repair pass)

1. Confirm cards C9 to C19 above (C12 and C13 say what a pick inside a pick does not tell apart; C19: no new tip
   question).
2. Ruling 3's card (the keys) and ruling 6's notes are not built; the issue's Limits name the keys with the menu's
   labels.
3. F9 (older, beside): a note for the next batch, with the second reading's F8.

## About my own runs (the repair pass)

- Time: started 09:47:49; the last start ended at 10:43:39; this section filled at 10:44:11 (56 of the 100 minutes). The guard waited once, 60 s
  (`/home/analog/gbs15/R15/S/r1/waits.log`).
- Every start was `sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3 env -u DISPLAY -u WAYLAND_DISPLAY
  AUDIT_DISPLAY=private ... TMPDIR=/home/analog/t15/s` with `tests/headless/run_suites.sh` or `timeout <n>
  tests/headless/gated_xschem.sh ...` (the probes: the reader's `go.sh` and `uf.sh` copied into my folder with my
  paths; the working folder of a probe's xschem is `r1/cwd` or my scratch workarea `r1/wa_a`), or the one `make -C src`;
  one process tree at a time. The three batches ran as background tasks of the harness, each one script that starts
  one suite after the other, and no other start of mine ran beside one. No run ended at its `timeout`; no `kill`; no
  sub-agent; nothing on the user's screen; no permission check refused anything; nothing committed; the simulator
  was not run by a probe of mine.
- Waits: bounded loops of `timeout 10 tail -f /dev/null` with a count (no `tail --pid`); the harness moved two of
  them to the background after three minutes, where each ended by its own count.
- My own mistakes, each repaired and run again: the suite's child script had a helper named `entry`, which hid Tk's
  command, so the first run of rows I1, I2 and I4 to I6 was red for the fixture's reason (the forms raised `wrong #
  args`); the first stand-in for row U4 (the namespace deleted at the end of `wave_viewer.tcl`) stopped the start
  (`NORESULT`), the second (at the end of `xschem.tcl`) made the row red.
- The shared session logs: the newest `/tmp/Xschem.log*` is of 14 December 15:29:00 at my start and at my end: no
  start of mine wrote there. `/tmp/xschem_emergencysave_*`: 19 are dated today after my start, and none was removed. By name and time: one `bandgap` at 09:48:12, before my first start (09:48:32); twelve `blk` and three `tb` between 10:13:38 and 10:13:48, while my one process tree was `test_startup_quiz` on the display arm, which loads neither; one `tb_bandgap` at 10:24 and two `bandgap` at 10:28 and 10:30, while my tree ran the grep-found suites on `--logdir`: those three may be of a suite I started (other agents ran beside me; the names do not tell).
- My temp folder `/home/analog/t15/s`: empty again (three session logs of the user's-form runs, `Xschem.log`, `Xschem.log.1`, `Xschem.log.2`, removed by their full names at 10:40:50 after my last start; the drivers removed their own throwaway homes).
- Autosave files (`*~.sch`, `*~.sym`, `tests/headless/.scratch` left out) in my copy: 0 at my start, 0 at my end; in
  my folder 0.
- Left in my folder `/home/analog/gbs15/R15/S/r1/`: the probes and runners (`op.tcl`, `nt.tcl`, `nt2.tcl`, the
  reader's `cen.tcl`, `win.tcl`, `f6.tcl`, `typed.tcl`, `lib.tcl`, `rc.tcl`, `keys.tcl`, `xt.py`, `go.sh`, `uf.sh`,
  `xa.sh`, `xb.sh`, `arm.sh`, `arm2.sh`, `gate.sh`, `mkshare.sh`, `final1.sh` to `final3.sh`, and the two scripts
  that made this section's tables), `out/`, `runs/`, `logs/`, `sl/` (the reader's kept slices and mine of after the
  pass), `wa_a` (a copy of the reader's scratch workarea, 18 MB, with two links into my copy), `home`, `cwd`,
  `typed`, `work`, `ld1`, `gatepwd` (empty), `gatelog`, and the stand-in share folders `share_noset`, `share_noback`, `share_bare`,
  `share_runner`, `share_nons`, `share_oldentry` (links into my copy's `src` and one changed file each). Nothing in
  `/home/analog/gbs15/R15/Sv`, `/home/analog/gbs15/R15/S` outside `r1`, or any other tree was changed.

## The join with issue 2303 (by the driver, 15 December)

A read of this item together with item A (issue 2303) in a copy of the merged code
(`/home/analog/gbs15/driver/verify15_J.md`; rulings `/home/analog/gbs15/R15/rulings15_J.md`)
found one fault that neither item has alone, and it is repaired here.

- **The fault.** `::menu_pick_inside_end` put a cleared flag back with `xschem log_action
  -reset`. Item A hung a second duty on that call: a door's command begins, and a start made
  inside it writes no line of its own. So after a tick made while an entry's form waited, a
  start made by the toolbar's `Insert Text` button (no event of the drawing area) counted as
  a start of the entry that waited, and that entry's line took the start's line off
  unwritten. With a real pointer at 1366x768 (three of three runs of the reader): V1 clicked,
  File > `Merge`, Options > `Transparent SVG background`, the toolbar's `Insert Text`, both
  forms left by `Cancel`: the file had no `xschem unselect_all 1 start`, and given again it
  kept V1 selected. At 1920x1080 the pointer's way crosses the sheet and the file was right.
- **The cure.** `xschem log_action -reset inside` (the `log_action` arm of `src/scheduler.c`):
  the flag is cleared as by `-reset`, and the scope is left as an event of the drawing area
  leaves it (`start_let_go_scope(0)`). `::menu_pick_inside_end` gives it
  (`src/action_registry.tcl`). The same word in `ase::ui::answer_logged`
  (`src/ase_window.tcl`), which puts the flag back in the same way after the line of a
  dialog's answer written inside another command's wait: the same call with the same second
  duty; read, not driven.
- **Rows.** S2327-I7 (the road with generated events in the session of rows L and I: the
  file's last three lines are the tick's, the start's, the entry's): seen red on the code
  before the cure (`{1 0 {} 0 {{set ::transparent_svg 0} {xschem merge}}}`: the start's line
  missing; `/home/analog/gbs15/R15/J/red_first_display.out`). S2327-U5 now reads the word
  the pick inside ends with (red on the code before the cure for that reason).
- **Accepted with it.** After such a tick, File > `Merge` with a file chosen writes one line
  of a start more than it needs; given again it changes nothing.
- **Left, each a card of the decisions page.** A start made by the toolbar's button while an
  entry's form waits with NO tick and no crossing of the sheet (older; issue 2303's Limit).
  The toolbar's `Insert Text` with the Search form open lets the selection go and opens
  nothing (older). A tick in the Waveforms window's menu bar while a form of the sheet waits
  (the Limit of issue 2327 above).


### The repaired build, measured again by the join's reader (15 December)

On the working files of this repair, with the reader's own probe (a copy of its first one with six
roads added) and no suite run by it:

- The road that showed the fault (a device clicked, File > `Merge`, Options > `Transparent SVG
  background` ticked while the chooser waits, the toolbar's `Insert Text` button, both forms
  cancelled) with the real pointer at 1366x768, three starts: each file holds `xschem unselect_all 1
  start` once, before `xschem merge`, and each replay in a fresh xschem ends as the session did. At
  1920x1080, one start: the same one line.
- The same road with generated events through File > `Merge` and through Tools > `Search`: the
  start's line is there and the replay ends as the session; the control with the inner bracket
  switched off is line for line what it was before the repair.
- A door's command picked after the pick inside has ended (Tools > `Insert text` in the menu bar by
  generated events and by the real pointer at both sizes, Edit > `Paste`, `xschem place_symbol`
  typed) or while the first entry's chooser still waits keeps its own line and gets no line of a
  start. The key `t` and the toolbar's button after it write the start's line as before.
- One road gained a line and none lost one: File > `Merge` with a tick made while its chooser
  waits and a file then chosen now writes `xschem unselect_all 1 start` before `xschem merge`; the
  replay ends as the session.

Not driven by the reader: `ase::ui::answer_logged` by any road (four suites stand on it), a ticked
entry with a command of its own inside a waiting entry, three picks deep.
