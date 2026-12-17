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

# Part 2: a key that changes a setting of the menu bar writes the setting's value (issue 2327, second part)

Builder of part 2 of item S, twelfth round, fourth batch. Copy `/home/analog/g15s` (a linked worktree at
`1cdfb8885`), nothing committed. Started 06:32:23 by `date` on 17 December 2026; the times below are by `date`.
Probes, logs and records: `/home/analog/gbs15/R15/S2/`.

**C function added** (`src/callback.c`): `setting_by_hand_logged()` (static).
**C functions changed** (`src/callback.c`): `act_toggle_show_netlist()` (one call added); `handle_key_press()`: one call
added in each of the arms of `case '5'`, `case 'b'` (Ctrl and Alt), `case 'V'` (Ctrl), `case 'x'` (Alt), `case 'z'` (Alt
with the Cadence switch), `case '_'`, `case '$'` (Ctrl), `case ':'`; the row of `view.toggle_draw_grid` in
`action_registry[]` (its script gains `; catch {setting_by_hand_logged draw_grid}`).
**Procs added**: `::setting_by_hand_logged`, `::menu_setting_entry`, `::menu_setting_entry_in`
(`src/action_registry.tcl`); `infowindow_closed_by_hand`, `infowindow_follows_tick` (`src/xschem.tcl`).
**Procs changed**: `::menu_pick_logged_setting` (`src/action_registry.tcl`: one more line counts as "the pick wrote the
setting": the setting's own line); `infowindow` (`src/xschem.tcl`: the scripts of the window's corner, its `Dismiss`
button and its Escape are one call each); `build_widgets` (`src/xschem.tcl`): the `-command` of ONE entry, View > Show /
Hide > `Show ERC Info window`. `::menu_invoke_logged` is not touched. No sentence of the product is changed.

## What was measured first (the copy as it stands, before any change of mine)

`/home/analog/gbs15/R15/S2/census.tcl` (records `out/census_stock_a.txt`, `out/census_cad_a.txt`; the logs
`logs/census_*_a/Xschem.log`): each key pressed as a REAL key (XTEST on a private Xvfb, openbox, 1920x1080) with the
pointer over the sheet and the keyboard in the drawing window (waited for), on an untitled sheet, the Command window
open; after each key every one of the bar's 62 variables is read again, the marks of the entries that show a changed
one, what the log's file gained and what the Command window's pane gained. Stock keys: a fresh throwaway home.
Cadence key set: the same start, the probe first reads a workarea file of my folder that reads the tree's
`src/cadence_style_rc`. The candidates came from reading: the engine's key table (`init_input_bindings`,
`src/keybindings.csv`), the arms of `handle_key_press()` that write a Tcl variable, the `xschem bind` lines and the
`bind .drw` lines of `src/cadence_style_rc`, the scripts of the Tcl-backed actions, and every writer of one of the 62
variables in `src/*.c`, `src/*.tcl`, `utils/*.tcl` (`c_writers.txt`, `tcl_writers.txt`), against the accelerators the
bar's entries show.

| key | the action it runs | the setting | stock keys: the log's file, the Command window | Cadence key set: the log's file, the Command window |
|---|---|---|---|---|
| `:` | `handle_key_press()`, `case ':'` | `flat_netlist` 0 to 1, the entry ticked | nothing, nothing | nothing, nothing |
| `5` | `handle_key_press()`, `case '5'` | `only_probes` 0 to 1 | nothing, nothing | nothing, nothing |
| Ctrl-b | `handle_key_press()`, `case 'b'` | `sym_txt` 1 to 0 | nothing, nothing | nothing, nothing |
| Alt-b | `handle_key_press()`, `case 'b'` | `hide_symbols` 0 to 1 (the second of three) | nothing, nothing | nothing, nothing |
| `_` | `handle_key_press()`, `case '_'` | `change_lw` 1 to 0 | nothing, nothing | nothing, nothing |
| Alt-x | `handle_key_press()`, `case 'x'` | `draw_crosshair` 0 to 1 | nothing, nothing | no setting changes (`cadence::descend_to_last`, a sentence) |
| Alt-z | `handle_key_press()`, `case 'z'`, with the Cadence switch | `snap_cursor` 1 to 0 | no setting changes, nothing | nothing, nothing |
| Ctrl-$ | `handle_key_press()`, `case '$'` | `draw_window` 0 to 1 | nothing, nothing | no setting changes (the plot mode's key, a `#!` comment) |
| Ctrl-Shift-V | `handle_key_press()`, `case 'V'` | `netlist_type` spice to vhdl, the radio mark moves | nothing, nothing | nothing, nothing |
| Shift-A | `act_toggle_show_netlist()` (`view.toggle_show_netlist`) | `netlist_show` 0 to 1 | `xschem toggle_show_netlist`, the same line | the same |
| Ctrl-g | the script of `view.toggle_draw_grid` | `draw_grid` 1 to 0 | no setting changes (the chord is not given) | `set draw_grid [expr {!$draw_grid}]; xschem redraw`, the same line |
| `y` | `toggle_stretch_cmd()` | `enable_stretch` 0 to 1 | `xschem set enable_stretch 1`, the same line | the same |
| Ctrl-Alt-Shift-D | `sel_dim_toggle()` | `selection_dim` 0 to 1 | `xschem set selection_dim 1`, the same line | the same |

Thirteen keys change a ticked or radio setting of the main window's bar in one key set or both (eleven in each): nine
wrote nothing, two a switch, two the value. Beside them, pressed as controls: `$` (the pixmap drawing, no entry of the
bar: `xschem toggle_draw_pixmap`), Shift-O (the colour scheme, no ticked entry: `xschem toggle_colorscheme`), `%` (no
setting changes in either key set). Found by the read and not in the issue: Ctrl-Shift-V; and a key of another window:
Escape in the Info window (with its `Dismiss` button and its corner: `wm withdraw .infotext; set show_infowindow 0`,
no line), pressed as a real key only in the suite's sessions, after the change.

The card's "Today" held: a log of a session that pressed `:` and then `Netlist`, given again, writes the hierarchical
netlist (row K2327-R6 keeps that road for a log of before).

## What is built

- **One writer**, in two halves. `setting_by_hand_logged()` (`src/callback.c`) is called from the code a key runs,
  right after the setting has changed: ten places (the arms of `handle_key_press()` for `:`, `5`, Ctrl-b, Alt-b, `_`,
  Alt-x, Alt-z, Ctrl-$, Ctrl-Shift-V, and `act_toggle_show_netlist()`, the action the key table runs for Shift-A). It
  calls the proc `::setting_by_hand_logged <variable>` (`src/action_registry.tcl`), which writes with `xschem
  log_action`, as part 1's wrapper does: first `set ::<variable> <its value now>` (the same `[list set $var $val]`),
  then the `-command` of the entry that shows the setting at that value, where it has one and does not begin a
  gesture (`::menu_setting_entry` finds the entry in the menu bar of the window in front, then in the main
  window's: a ticked entry of the variable, or the radio entry whose `-value` is the value). So a key writes the
  two lines a pick of the entry writes, and the replay of a key is the replay of a pick, which part 1 measured for
  61 settings.
- **Why the entry's command and not the setting's line alone**: six of the settings have a copy in the engine
  that only the entry's command reaches when the log is given again (`xctx->only_probes`, `sym_txt`,
  `hide_symbols`, `change_lw`, `draw_window`, `netlist_type`; `set ::sym_txt 0` alone leaves the texts drawn).
- **Shift-A's switch becomes the value**: the writer's line raises the mark "a line was written", so
  `dispatch_input_action()` does not add the copy of the key's command (`xschem toggle_show_netlist`).
- **Ctrl-g of the Cadence key set** (`view.toggle_draw_grid`, a script of the key table): the script ends with the
  writer, and for the same reason its own text (a switch) is no longer written.
- **A setting of several values** (Alt-b, Ctrl-Shift-V) writes the value it ends on and the command of that value's
  own entry.
- **No line where nothing changed**: the calls stand inside the arms that change the setting (Alt-b returns before where the engine's own busy count is up, `xctx->semaphore >= 2`; a move under way does
  not raise it, and Alt-b then changes the setting and writes its lines: corrected in the repair pass; Alt-z with
  the stock keys runs no arm).
- **No second line from the menu's wrapper**: `::menu_pick_logged_setting` also takes the setting's own line,
  written during the pick, for "the pick wrote the setting" (rows K2327-D1; D2 is its control).
- **The Info window** (found by the read; View > Show / Hide > `Show ERC Info window`): Escape in it, its `Dismiss`
  button and its corner ran `wm withdraw .infotext; set show_infowindow 0` and wrote no line. The three run one
  proc now (`infowindow_closed_by_hand`), which calls the writer. The entry's command was spelled with `wm` in the
  menu; as a line of the log it would stop a replay where no display is, so it is a proc
  (`infowindow_follows_tick`, which does nothing there): a pick of that entry now writes `set ::show_infowindow 1`
  and `infowindow_follows_tick`.
- **Not changed** (the issue's Limits, by name): a script's `xschem toggle_show_netlist` (and, as this part
  was handed over, the command palette's `Toggle show netlist window`, which runs that command and wrote NO line, not
  a switch: measured in the repair pass, where the palette's door now writes the setting) (the writer is in the key table's action, not in
  `toggle_show_netlist_cmd()`: row "pure-view toggles ... log NOTHING" of `test_toggle_editmode_log` pins the
  script's road); `h` and `v` during a move; the palette's tip toggle; the toolbar's `ViewToggleColors`; View >
  `Toggle colorscheme`; the two snap thresholds; the box of the Tip of the day window. The writer covers none of
  them for nothing.
- **What the Command window shows**: every line of the log is shown there (`log_action()` mirrors it), so the new
  lines show as a pick's do; no second rule.

## The suite, and how each row was seen red

`tests/headless/test_key_setting_value_in_log_2327.tcl`, registered in `hcases` and `dcases` before
`test_no_untitled_litter` (`check_lists.tcl`: 2 terminators, 0 duplicates, 0 strays).

Red, first way (COMMON.md point 122): the suite run with `--logdir` on the binary that was still the old one, after the
C file and the Tcl were edited and BEFORE `make` (`runs/red_test_key_setting_value_in_log_2327_logdir.out`, 07:18):
`RESULT: 22 FAILED (6 passed)`. Red, second way, for the rows whose cure is Tcl alone: the same suite with the binary
and the Tcl of the code before the batch (`XSCHEM=/home/analog/g15base/src/xschem`,
`runs/redbase_test_key_setting_value_in_log_2327_logdir.out`, 07:25): `RESULT: 25 FAILED (3 passed)`: U1 and U2
because the proc they ask is not there (raised), I1 by its own value (`{0 {}}`: each of the three ways handed the log
nothing), the group of rows A ends at D2 (`::menu_pick_logged_setting` is of part 1); green there: R2, C2, R6.

| row | what it holds | on the old binary (before `make`) |
|---|---|---|
| K2327-U1 | the writer for a setting no entry shows: the setting's line alone; a name and a value with a space; a variable that is not there | green there (Tcl alone); red on the code before the batch |
| K2327-U2 | the command of the Info window's entry raises nothing with no display; with one, the window follows the tick | green there (Tcl alone); red on the code before the batch |
| K2327-A1 to A11 | each key given to the engine's key entry (`xschem callback`), twice: the log is handed the setting's line with the value the key left and the entry's command; the entry's mark follows the value | RED, each: `{0 {}}`, no line handed |
| K2327-A12 | the words of three of them (`:`, `5`, Shift-A) | RED: no line |
| K2327-I1 | the Info window closed by its Escape script, its `Dismiss` button, its corner: the setting's line with 0 and the entry's command | green there (Tcl alone); red on the code before the batch |
| K2327-D1 | an entry whose command runs the key's action writes the setting's line once (the log's file) | RED: the wrapper's own line and its copy of the command (`xschem callback ...`) |
| K2327-D2 | the control of D1: with the wrapper's question answered "no", the setting's line stands twice | RED there (no line of the action to double) |
| K2327-R1, C1 | REAL keys in a second xschem with the log on (stock keys; the Cadence key set): each key had the keyboard, changed its setting, the entry follows, and the log's file holds the two lines | RED: every key changed its setting and wrote nothing; Shift-A the switch; Ctrl-g its switch |
| K2327-R2, C2 | what depends on them in the session: `Netlist` after `:` is flat and brings no window, after Shift-A it brings the netlist's window; the Info window is gone after its Escape | green (a control: the session itself) |
| K2327-R3, C3 | the log given again in a fresh xschem of the same key set: no stop, every setting as the session's (the variable, the mark, the engine's value read by one key further on), the sheet the session's | RED: other settings |
| K2327-R4, C4 | the `Netlist` press after the replay: the session's bytes, and the netlist's window | RED: other bytes |
| K2327-R5, C5 | the same where every setting already stood at the session's last value and the Info window was up | RED: Shift-A's switch ends on the other value, and the Info window stays |
| K2327-R6 | a log of before (the session's lines without the keys' lines) replays as it did: `Flat netlist` unticked, the other netlist | green (a control) |

Two rows of other suites are TURNED, each because it pinned the rule this part replaces:
- `S2327-P3` of `tests/headless/test_menu_tick_value_in_log_2327.tcl` said "the key 5, as it was: neither press hands
  the log a line". It now expects the two lines of the entry's pick at each press (`set ::only_probes 1`, `xschem
  only_probes $::only_probes`; then with 0). Every other row of that suite is as it was.
- the row `key A logs 'xschem toggle_show_netlist'` of `tests/headless/test_phase3_mints.tcl` (not registered): it
  now expects `set ::netlist_show 1`.
The row "pure-view toggles (colorscheme/draw_pixmap/show_netlist) log NOTHING" of `test_toggle_editmode_log` (a
script's `xschem toggle_show_netlist`) is NOT turned: it holds, and it is why the writer is in the key table's action.

## The words of the lines, read from the running program

The session log of the suite's stock session on the rebuilt binary (`logdir_R/Xschem.log` of the suite's scratch
folder, read at 07:25; the marks `# key:` are the suite's):

```
# key: colon
set ::flat_netlist 1
        if { $flat_netlist==1 } {xschem set flat_netlist 1} else { xschem set flat_netlist 0}
# key: A
set ::netlist_show 1
# key: five
set ::only_probes 1
xschem only_probes $::only_probes
# key: ctrl-b
set ::sym_txt 0
 xschem set sym_txt $sym_txt; xschem redraw 
# key: alt-b
set ::hide_symbols 1
xschem set hide_symbols $hide_symbols; xschem redraw
# key: underscore
set ::change_lw 0
xschem set change_lw $change_lw
# key: alt-x
set ::draw_crosshair 1
# key: ctrl-dollar
set ::draw_window 1
           if { $draw_window == 1} { xschem set draw_window 1} else { xschem set draw_window 0}
# key: ctrl-shift-v
set ::netlist_type vhdl
xschem set netlist_type vhdl; xschem redraw
# key: Escape
set ::show_infowindow 0
infowindow_follows_tick
# key: u
xschem undo
```

(the blank lines around a command that the menu spells over several lines are left out here; they are in the file as
a pick of the entry writes them.) The Cadence session's own: `set ::snap_cursor 0` for Alt-z and `set ::draw_grid 0`,
`xschem redraw` for Ctrl-g (row K2327-C1).

## What "depends on it" was measured as, per setting (rows R2 to R5, C2 to C5)

| setting | in the session and at the replay's end |
|---|---|
| `flat_netlist` | the bytes of the file the `Netlist` press of the menu bar writes: no `.subckt` line though the bench holds a block; the same bytes after the replay |
| `netlist_show` | the window that shows the netlist comes at the `Netlist` press (one new `.win*` window), in the session after Shift-A and after the replay |
| `only_probes` | the engine's own value, read by one key further on (`5` pressed once more writes the variable from the engine's value, then pressed back) |
| `sym_txt`, `hide_symbols` | the engine's own value, read the same way by Ctrl-b and Alt-b; the picture itself was not compared |
| `change_lw`, `draw_window`, `netlist_type` | the engine's answer (`xschem get`) |
| `draw_crosshair`, `snap_cursor`, `draw_grid` | the variable and the entry's mark: the engine reads the variable itself at each draw; the picture was not compared |
| `show_infowindow` | the Info window on the screen or not (`winfo ismapped`) |
| all | the sheet's wires, instances and its modified mark, the same at both ends; `u` typed at the session's end (`xschem undo`, nothing to take back) is in the log and the replay ends on the same sheet |

"From the other value": rows R5 and C5 give the log again in an xschem where every one of these settings was first put
at the session's LAST value by a script (and the Info window put on the screen): a switch would end each on the other
value; the replay ends on the session's. Rows R3 and C3 start from a fresh xschem of the same key set, where each
setting stands at the value the session began with.

## What changed that nobody asked for (against the copy as it stood)

- A pick of View > Show / Hide > `Show ERC Info window` writes `infowindow_follows_tick` as its second line, where it
  wrote the entry's two-line `if { $show_infowindow != 0 } {wm deiconify .infotext ...`. The window does what it did.
  A log written before holds the older command and replays as before (where a display is).
- The Info window closed by a hand writes two lines where it wrote none.
- `xschem callback <window> 2 ... <keysym> ...` called by a SCRIPT runs the key's code and so writes the key's lines
  (a suite that fires such a key with the log on gains lines; `test_phase3_mints` did, its row is turned).
- The Command window shows two lines more per such key (one for an entry with no command).
- Each press of one of these keys looks through the menu bar once for the setting's entry (the figure is under
  "In the user's form").
- Nothing else: no sentence, no key, no entry's label; `::menu_invoke_logged` and the lines of every pick but the Info
  window's are as they were (the 43 rows of part 1's suite, P3 turned).

## Confirm cards (choices the brief does not spell out; each: asked; chosen; the other option; how to undo)

1. **The form of a key's lines.** Asked: "the SAME form the menu entry's line has", "two doors to one setting write the
   same line", and a replay that ends as the session with the engine's view. Chosen: both lines of a pick, the
   setting's line and the entry's command, the second read from the menu when the key is pressed. The other option:
   the setting's line and a command of the engine's own written from C (`xschem set sym_txt 0`), which needs no
   menu but is a second spelling of each entry. Undo: in `::setting_by_hand_logged`, drop the block that writes
   `$cmd` and write the engine's command at each call (the issue's Open 6).
2. **Where the writer of Shift-A stands.** Asked: one writer at the action; the palette's two toggles are not mine.
   Chosen: in `act_toggle_show_netlist()`, the action of the key table, so a script's `xschem toggle_show_netlist`
   writes nothing (the row of `test_toggle_editmode_log`) and the palette's entry what it wrote (NOTHING, not a switch: corrected in the repair pass, which
   gives the palette's door the setting's line). The other
   option: in `toggle_show_netlist_cmd()`: the palette's entry writes the value too, a script's call writes a line,
   that row is turned. Undo: move the one call (the issue's Open 7).
3. **Row S2327-P3 is turned** though the brief says every row of part 1's suite stays: it pinned "the key 5 writes no
   line", which is what this part replaces. The other option: the key `5` left without a line. Undo: none sensible.
4. **A key the issue did not name is built**: Ctrl-Shift-V (the netlist's format; both key sets). Asked: "a key the
   issue does not name is part of your task". The other option: that key left without a line (a replay then leaves
   the format of the replaying xschem). Undo: take the one call out of the arm of `case 'V'` in `handle_key_press()`
   and the key out of rows A9, R1, C1 and F1.
5. **The Info window is built** (Escape in it, `Dismiss`, the corner): a key of another window found by the read, the
   same cause. And the entry's command became a proc so that its line stops no replay with no display. The other
   option: a Limit by name and the entry left as it was. Undo: the three scripts of `infowindow` and the entry's
   `-command` back to their text, the two procs out, row K2327-I1, U2 and the Escape of rows R1/C1 out.
6. **A new tip question** (`log-setting-key-holds-value`, topic `Session log: menu picks`, now three of six): due,
   because a designer who presses `:` and gives the log again meets this; part 1's question is still right as it
   stands and is not changed. The other option: no question (the feature is then met by a designer with no tip).
   Undo: take the one entry out of `src/startup_quiz_bank.tcl`; nothing else names it.
7. **The keys of the Waveforms and ASE-L windows** (Ctrl-G, Ctrl-B in the Waveforms window) are a Limit: read, not
   pressed, not changed; `src/wave_viewer.tcl` is a neighbour's ground in this batch. The other option: the writer
   called from that window's two procs (`wviewer::grid_apply` still writes a switch where the strips differ: read in
   the repair pass). Undo: nothing was built; the Limit of the issue names what was read.

## Join

- `src/callback.c`: `setting_by_hand_logged()` stands right before `toggle_show_netlist_cmd()`; ten calls of it
  (`/usr/bin/grep -c 'setting_by_hand_logged("' src/callback.c` says how many) and the script of
  `view.toggle_draw_grid` in `action_registry[]`. Issues 2310 to 2312 changed other parts of the file; no hunk of
  mine touches the lines of a selection rectangle's texts.
- `src/action_registry.tcl`: three procs added right after `::menu_pick_logged_setting`, and that proc's last
  statement changed (one `||` clause). `::menu_invoke_logged`, `tab_line_log`, `window_front_line` and `xschem
  log_action -front` are not touched; the writer calls `xschem log_action <line>` as the wrapper does.
- `src/xschem.tcl`: `infowindow_closed_by_hand` and `infowindow_follows_tick` before `proc infowindow`; three
  scripts inside `infowindow`; one entry's `-command` in `build_widgets`.
- `tests/run_regression.tcl`: one line, `"headless/test_key_setting_value_in_log_2327" \`, before the last entry of
  `hcases` and of `dcases`.
- `src/startup_quiz_bank.tcl`: one entry, `log-setting-key-holds-value`, after `log-holds-no-line-of-tks-chooser`.
  Its proof quotes `setting_by_hand_logged("flat_netlist")` (a piece of `src/callback.c` that is this part's alone)
  and `xschem log_action [list set $var $val]` in the body of `::setting_by_hand_logged`.
- `doc/claude/TEST_LESSONS.md`: one bullet in section 3, after the bullet that ends "(`probes_engine` there)".
  `doc/claude/specs/action_logging.md`: one bullet in section 2 after part 1's.
- The issue's stamp names `87d1c663c` (the user's tree as it stands; an ancestor of `fluid-editing`, checked), not
  the copy's base, which the user's branch does not hold yet.

## Gaps I know of

- **A setting's key pressed over the sheet while a menu entry's form waits with no grab** (Tools > `Search` up, then
  `:`): read, not driven. The key's line raises the session's one mark "a line was written", so the entry that waits
  writes no copy of its command when its form ends, as it does after any key that writes a line (`y`, a zoom's key).
  Before this part these ten keys wrote nothing and left that entry its copy. Part 1's Limit "A pick made while a
  form waits, what is not told apart" names the class; the issue's Limits now name the keys. The bracket of part 1
  (`::menu_pick_inside_begin`, `::menu_pick_inside_end`) is not used by the writer: it would also take the mark
  down where an entry's own command runs the key's action, and that entry would then write the setting twice (row
  K2327-D1 asks the opposite).
- **A key pressed with a thing in hand**: driven for a wire begun by its key, by a probe and not by a row (`hand.tcl`,
  `out/hand_session.txt`, `out/hand_replay.txt`, 07:59; stock keys, real keys and clicks, a wire selected at the
  start): `w`, then `5` and `:` (their lines come at once, before the wire's), a click (`xschem wire 0 100 200 100`),
  Escape; then `w`, `5`, Escape (given up), `u` (`xschem undo`). The gain given again in a FRESH xschem with the
  same start: no stop, and the same end as the session (wires 1, 1 selected, nothing in hand, `only_probes` 0,
  `flat_netlist` 1). The key `w` did not let the selection go there, so the held line of a start that does (`xschem
  unselect_all 1 start`, issue 2303: a text's key, a symbol's) was NOT met: for that, read only: the line is written
  at the key's event; `callback()` has called `hand_start_event()` for that event before, so the line is not taken
  for the line of the thing's start, and a start's held line comes out before it, in `log_action()`.
- **A second window (the tabs off), a detached tab**: read, not driven: the writer looks in the menu bar of the
  window in front first (`xschem get top_path`), then in the main window's.
- **The keys of the Waveforms window and of the ASE-L window** (Ctrl-G, Ctrl-B there): read, not pressed.
- **`h` and `v` in a move, the palette's two toggles, the toolbar's `ViewToggleColors`, View > `Toggle colorscheme`,
  the two snap thresholds, the box of the Tip of the day window**: the brief's "not yours"; none is covered by the
  writer, none was pressed.
- **The picture** after Ctrl-b, Alt-b, Alt-x, Alt-z, Ctrl-g was not compared between session and replay; the engine's
  value (or the variable the engine reads) was.
- **No display**: the keys' rows need a window; on `--nogui` the suite runs the writer's two rows. A log that holds
  the keys' lines given again under `--nogui` is measured by a probe, not by a row (`ng.tcl`, `out/ng_replay.txt`,
  07:56): the lines the keys write now end with no stop and every setting at the log's value (the format `vhdl` in
  the engine); the same lines with the Info window entry's command as the menu spelled it before stop at it (`#
  replay STOPPED in ...: invalid command name "wm"`) and the lines after it are not carried out. Row K2327-U2 holds
  the proc that cures it.
- **An older log**: one of before this part replays as it did (row K2327-R6); one that holds Shift-A's switch
  `xschem toggle_show_netlist` still switches (read: the command is as it was).
- `test_phase3_mints` (not registered) ends `NORESULT` on the two arms without the session log: it opens the log's
  file at its first rows (read; so it was).

## Findings

### F1 LOW, mine (not cured): a setting's key pressed while a menu entry's form waits takes that entry's copy of its command
The first gap above. How to see it: Tools > `Search` (the form waits with no grab), the pointer over the sheet, `:`,
then the form's `Cancel`: the log holds the key's two lines and no `property_search` (read from the code, not run).
Cure, not sized: the mark "a line was written" kept per door instead of one for the session.

### F2 LOW, older, beside the item (not cured): the keys of the Waveforms window that tick an entry of its bar
`wviewer::grid_toggle_at` (Ctrl-G) and `wviewer::browser_toggle_at` (Ctrl-B) are that window's own procs; what each
writes into the session log was not measured. A neighbour of this batch changes `src/wave_viewer.tcl`.

## In the user's form

The start line `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
typed from a scratch workarea of my folder, a throwaway HOME with a fresh copy of the kept copy of the settings (the
Cadence key set), off screen (a private Xvfb, openbox, 1920x1080), the session log in my TMPDIR, the Command window
open (`uf.sh`, `uf_keys.tcl`, `uf_rep.tcl`; records `out/uf_keys.txt`, `out/uf_rep.txt`, `out/uf_session.log`, 08:02).

- **The session, real keys with the pointer over the sheet** (the keyboard in the drawing window, waited for, each
  time): `:` (0 to 1, `Flat netlist` ticked), then a REAL click on `Netlist` in the menu bar: the file written, 43052
  bytes, no `.subckt` line; `5`, Ctrl-b, Alt-b, `_`, Alt-z, Shift-A, Ctrl-g: each changed its setting, the entry
  follows, the log's file gained the lines of the table under "The words of the lines" (Alt-z `set ::snap_cursor 0`;
  Ctrl-g `set ::draw_grid 0` and `xschem redraw`), and the Command window gained the SAME text each time.
- **The log given again in a fresh xschem by the user's road**: Alt+F5 (the keyboard is in the Command window's
  line), `replay_action_log_run <file>` typed with real keys, Return. No `replay STOPPED`. The same as the session's
  last value in 11 of 11 settings, each entry's mark with it. The replay's one sentence is its own rule: `1 netlist
  was not written. A replay starts no simulation, stops none and writes no netlist.`
- **What depends on it, after the replay**: a real click on `Netlist`: the same bytes as the session's file (flat),
  and the netlist's window came (`.win2`: `netlist_show` is 1 from the replay).
- **One key further on, after the replay**: `:` 1 to 0 (the entry unticked), `5` 1 to 0, Ctrl-b 0 to 1, Alt-b 1 to 2:
  each key goes on from the session's value, so the engine's own copy was the session's too.
- **What the look-up costs** (`time`, 200 times each, in that session, niced on a loaded machine): the entry of
  `only_probes` 0.42 ms, of `flat_netlist` 0.16 ms, a setting that no entry shows (the whole bar walked) 1.19 ms. Once
  per press of one of these keys.
- **The census again on the rebuilt copy** (the untitled sheet; `out/census_stock_after.txt`,
  `out/census_cad_after.txt`, 07:56 to 07:57): stock keys: `5`, Ctrl-b, Alt-b, Alt-x, `_`, Ctrl-$, `:`, Shift-A,
  Ctrl-Shift-V write the lines above; Cadence key set: `5`, Ctrl-b, Alt-b, Alt-z, `_`, `:`, Shift-A, Ctrl-Shift-V,
  Ctrl-g. In every one the Command window gained the text the log's file gained. As before and not mine: `y` and
  Ctrl-Alt-Shift-D the value, `$` and Shift-O their switch, `%` nothing; with the Cadence key set Alt-x a sentence
  and Ctrl-$ a `#!` comment of that set's own keys.

NOT driven in the user's form, door by door: Alt-x, Ctrl-$ and Ctrl-Shift-V (pressed as real keys on an untitled sheet
with the stock keys and in the suite's sessions, not from the user's start line; the first two are other keys in the
Cadence key set); the Info window's Escape, `Dismiss` and corner (real Escape in the suite's sessions, rows R1 and
C1; the button and the corner by their scripts, row I1); a key pressed while a form waits; a key with a symbol or a
text in hand; a second window, a detached tab; a key the user gave another chord in a key file of their own (row A11
gives the grid's action a chord with `xschem bind`, by script); nothing on the user's real screen and nothing with
the user's real settings folder.

## What I ran on the copy as it stands at the end

Last change of the code: `src/xschem.tcl` 07:08:40; the binary 07:18:55 (`make -C src`, exit 0, no warning). Last
change of a suite's text: 07:41 (one comment each in my suite and in part 1's; both were run again after it). Last
change of the issue file: 08:03; the stamp's checker and its suite were run again after it. Verdict lines:
`/home/analog/gbs15/R15/S2/arms_end.txt`, `arms_last.txt`, `arms_last2.txt`; whole outputs: `runs/`. "logdir" is the
display arm with the session log on (`run_suites.sh --logdir`), "display" the arm the display list is run on,
"nogui" the arm of the other list. The skip lines are counted from the outputs (`skip:`).

| suite | lists | logdir | display | nogui |
|---|---|---|---|---|
| `test_key_setting_value_in_log_2327` (new) | both | ALL PASS (28 checks), 0 skip lines | ALL PASS (26), 1 (D1, D2: no session log there) | ALL PASS (2), 2 (the rows that need a window) |
| `test_menu_tick_value_in_log_2327` | both | ALL PASS (43), 0 | ALL PASS (40), 1 | ALL PASS (6), 4 |
| `test_put_down_selects_2303` | both | ALL PASS (431), 0 | ALL PASS (127), 11 | ALL PASS (27), 7 |
| `test_log_lines_replay_as_the_session_went_2232` | both | ALL PASS (62), 1 | ALL PASS (8), 9 | ALL PASS (9), 8 |
| `test_rectangle_line_2251` | both | ALL PASS (49), 0 | ALL PASS (9), 1 | ALL PASS (9), 1 |
| `test_own_deselect_line_2278` | both | ALL PASS (38), 0 | ALL PASS (9), 1 | ALL PASS (9), 1 |
| `test_startup_quiz` | both | ALL PASS (904), 0 | ALL PASS (904), 0 | ALL PASS (819), 0 |
| `test_remap_verify` | none | ALL PASS, 0 | not run | not run |
| `test_selflog_grep_guard` | no display | | | ALL PASS (392), 0 |
| `test_home_isolation` | no display | | | ALL PASS (123), 0 |
| `test_issue_stamp` | no display | | | ALL PASS (102), 0 (run again after the last edit of the issue file) |
| `test_registered_banner_1626` | no display | | | ALL PASS (10), 0 |
| `test_menu_keys_follow_table_2003` | both | ALL PASS (54), 0 | not run | ALL PASS (33), 1 |
| `test_info_window_in_view_2156` | both | ALL PASS (10), 0 | not run | ALL PASS (1), 1 |
| `test_key_graph_context`, `test_grid_toggle_sel_gc` | display | ALL PASS (75), ALL PASS (10) | not run | |
| `test_keybind_snap_grid`, `test_netlist_case_collision`, `test_toggle_editmode_log` | none | ALL PASS (6), ALL PASS (41), ALL PASS | | |
| `test_phase3_mints` (its row turned) | none | ALL PASS | NORESULT | NORESULT |

`test_phase3_mints` ends with no result on the two arms without the session log: it opens the log's file at its first
rows (read; the code before was not run on those arms). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`. `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15s`: `terminators: 2 (want 2)`, `hcases: 593
entries ... dups=0`, `dcases: 580 entries ... dups=0`, `quiz: complete=1 questions=622`, `stray entries outside the
lists: 0`. The suite's banner: `OVERALL: ok (<n> checks)` and then `RESULT:` last, on every arm
(`test_registered_banner_1626` reads it). `test_home_isolation`, `test_selflog_grep_guard` and
`test_registered_banner_1626` read the suites' text: the three were run once more after the last edit of a suite's
comment (08:06 to 08:09, `arms_last3.txt`): ALL PASS (123 checks), (392), (10). No full regression was run (the rule
of the batch).

The reds, once more in one place: the suite on the old binary before `make`, `--logdir`: `RESULT: 22 FAILED (6
passed)`; on the binary and Tcl of the code before the batch: `RESULT: 25 FAILED (3 passed)`.

## What the driver must decide

1. Confirm card 1: a key's lines are the two lines of a pick of the entry (the second read from the menu), or the
   setting's line and a command of the engine's own (the issue's Open 6).
2. Confirm card 2: the writer of Shift-A is in the key table's action; a script's `xschem toggle_show_netlist` and
   the palette's entry write what they wrote (the issue's Open 7).
3. Confirm card 3: row `S2327-P3` of part 1's suite is turned though the brief said every row stays (it pinned "the
   key 5 writes no line"); so is one row of the unregistered `test_phase3_mints`.
4. Confirm card 5: the Info window (Escape, `Dismiss`, the corner) is built, and its entry's command is a proc now:
   a pick of View > Show / Hide > `Show ERC Info window` writes another second line than part 1 measured.
5. Confirm card 6: one new tip question (`log-setting-key-holds-value`); the topic `Session log: menu picks` holds
   three of six.
6. F1 LOW, mine, not cured: a setting's key pressed while a menu entry's form waits takes that entry's copy of its
   command (a Limit of the issue).
7. Join: `src/startup_quiz_bank.tcl` and `tests/run_regression.tcl` gain one entry and one line in each list; the
   neighbours' lines go beside them. `src/xschem.tcl`: my hunks are in `infowindow`, before it, and one entry of
   `build_widgets`; none in `tab_line_log` or `window_front_line`.

## About my own runs

- Time: started 06:32:23; the census of before done by 07:12, the build at 07:18:55, the suite green on three arms at
  07:24; my last start ended at 08:09:14; this section filled at 08:10 (98 minutes by the clock). The guard waited
  thirteen times, 3962 s in all (66 minutes; the longest 1200 s; `/home/analog/gbs15/R15/S2/waits.log`): the load stood
  between 12 and 20 the whole time. I wrote meanwhile.
- Every start was `sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3 env -u DISPLAY -u WAYLAND_DISPLAY
  AUDIT_DISPLAY=private AUDIT_SCREEN=1920x1080x24 AUDIT_WM=openbox TMPDIR=/home/analog/t15/s2 ...` with
  `tests/headless/run_suites.sh` (`arms.sh`) or `tests/headless/gated_xschem.sh` under a `timeout` (`go.sh`, from a
  scratch folder of mine, `S2/cwd`; `uf.sh` for the user's start line, which gave `gated_xschem.sh` a shell that
  types it from `S2/wa`). The runs were started as chains, each a background task of the harness that waits for the
  line "done" of the chain before it: one process tree of mine at a time. `make -C src` once, serial, niced, behind
  the guard. No run ended at its `timeout`; no `kill`; no sub-agent; nothing on the user's screen; no permission
  check refused anything; nothing committed; no simulator was run (the netlists were written, not run).
- Two starts of mine were NOT behind the guard and not niced: `tclsh tests/headless/issue_stamp.tcl` and `tclsh
  /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15s`, once each at about 07:00 (two readers of text, a few
  seconds, no xschem). Their runs that count (08:00, 08:03) were behind the guard.
- The first try of the user's form (07:55) ended at a fault of my own click helper (`rpick` asked a command entry of
  the bar for its `-menu`); corrected in `rc.tcl` and run again (08:02). The first run of the suite on the rebuilt
  binary was red by a fault of the suite's own expectation (the mark of an unticked entry), corrected before the
  runs above.
- `/tmp/Xschem.log*`: the newest was of 16 December 22:30:27 before my first start and is the same after my last: no
  start of mine wrote there (each had `--nolog`, `--logdir <a folder of mine>` or my TMPDIR). No folder
  `/tmp/xschem_emergencysave_*` was listed or removed. Autosave files (`*~.sch`, `*~.sym`) in the copy outside
  `tests/headless/.scratch`: 0 at the start, 0 at the end. No sheet of the tree was saved; no untitled sheet in the
  copy's root.
- My TMPDIR `/home/analog/t15/s2` is empty (the four session logs of the user's-form starts were removed by their
  full paths). My folder holds 19 MB: the probes, their records (`out/`, `runs/`, `logs/`), `wa/` (18 MB: a copy of
  my copy's `sky130A` folder, the scratch workarea of the user's start line) and `home/` (the throwaway HOME: a copy
  of the kept copy of the settings, `/home/analog/gbs15/R9/C/reh/home0/.xschem`; never `~/.xschem`). They can go
  once the item is read.
- I wrote only in `/home/analog/g15s`, `/home/analog/gbs15/R15/S2/` and `/home/analog/t15/s2`. `/home/analog/g15base`
  was read and its binary run (the red of the code before), never written.

`git status --short` of the copy at the end:

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2327-the-session-log-holds-the-value-of-a-ticked-or-radio-menu-entry.md
 M doc/claude/left_1915_batch/receipts/R15-S-fix.md
 M doc/claude/specs/action_logging.md
 M src/action_registry.tcl
 M src/callback.c
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_menu_tick_value_in_log_2327.tcl
 M tests/headless/test_phase3_mints.tcl
 M tests/run_regression.tcl
?? tests/headless/test_key_setting_value_in_log_2327.tcl
```

# Repair pass (17 December)

Repair pass of part 2 of item S after its second reading (`/home/analog/gbs15/driver/verify15_S2.md`: 1 HIGH, 1
MEDIUM, 5 LOW) and the driver's ten rulings (`/home/analog/gbs15/R15/rulings15_S2.md`). Copy `/home/analog/g15s`,
uncommitted on `1cdfb8885`. Started 09:56:06 by `date` on 17 December 2026. Probes, runner, logs and records:
`/home/analog/gbs15/R15/S2/r1/` (`q/log` one line per start, `q/out/` the output of each job) and
`/home/analog/gbs15/R15/S2/out/r1_*`, `/home/analog/gbs15/R15/S2/runs/r1*`.

**No C changed in this pass** (no build). **Procs added** (`src/action_registry.tcl`): `::menu_bars_now`,
`::settings_by_hand_begin`, `::settings_by_hand_where`, `::settings_by_hand_end`, `::menu_setting_vars_in`. **Procs
changed** (`src/action_registry.tcl`): `::menu_setting_entry` (it asks `::menu_bars_now` for the menus), `palette_run`
(two calls around the entry's command). `::setting_by_hand_logged`, `::menu_setting_entry_in`,
`::menu_pick_logged_setting`, `::menu_invoke_logged` and every engine command are as they were. One entry of
`src/startup_quiz_bank.tcl` is reworded.

## What is built

### Ruling 1: the drawing area alone on the screen (the reader's F1, HIGH)

- The look-up of the setting's entry no longer depends on the bar a window CARRIES. `::menu_bars_now` gives, for the
  window in front and then for the main window, the bar the window carries and then its menu widget by its name
  (`<window>.menubar`, `.menubar` for the main window and its tabs); `::menu_setting_entry` looks into them in that
  order. With the sheet alone (`toggle_fullscreen()` has done `<window> configure -menu {}`) the widget is still
  there, so the key writes the two lines of a pick, byte for byte the lines with the bars on.
- The form of a key's lines is as it was (the two lines of a pick).
- How the state is reached in the rows: by the engine's own command twice (`xschem fullscreen`, rows K2327-W1 to W3)
  and by the REAL key `\` twice in a second xschem (rows K2327-F1 to F4). In both the rows hold that the window's
  bar is `{}` there (`. cget -menu`) and `fullscreen` is 2.
- A second tab in that state: row W2 (the tabs share the main window's bar; `xschem fullscreen` with no window's
  name). A second window in that state, the tabs off: row W3; it was right before this pass too, because the old
  look-up went on to the MAIN window's bar when the window in front carried none; it is a control now.

### Ruling 3: the command palette (the reader's F2, MEDIUM)

- **Measured first, real keys** (`r1/pal.tcl`, record `out/r1_pal_before2.txt`, 10:07; the Tcl of the code as it
  stood, given as a share folder `r1/sh0`; stock keys, a fresh home, an untitled sheet, the Command window open):
  Ctrl-Shift-P, the entry's words typed, the row in front read, Return, the product's box answered by a real
  Return (a timer set before the Return: the box waits inside the entry's command), each entry twice.

  | setting (of the thirteen of the keys' table) | the palette's entry | the log's file, before | the log's file, now | the Command window |
  |---|---|---|---|---|
  | `flat_netlist`, `only_probes`, `sym_txt`, `hide_symbols`, `change_lw`, `draw_crosshair`, `snap_cursor`, `draw_window`, `netlist_type`, `draw_grid` | NONE: the entry's words typed bring no row to the front, and no row of the palette's table names the setting in its command or id (165 rows it can run) | - | - | - |
  | `netlist_show` | `Toggle show netlist window` (`xschem toggle_show_netlist`); the box `enabling show netlist window`, the keyboard in it, Return | NOTHING (0 to 1, the entry ticked; the second press 1 to 0, nothing) | `set ::netlist_show 1`; the second press `set ::netlist_show 0` | the same text |
  | `enable_stretch` | `Toggle wire stretching` (`xschem toggle_stretch`) | `xschem set enable_stretch 1`, then `... 0` | the same, once | the same text |
  | `selection_dim` | `Dim unselected objects` (`xschem toggle_selection_dim`) | `xschem set selection_dim 1`, then `... 0` | the same, once | the same text |
  | beside the thirteen: `orthogonal_wiring` | `Toggle orthogonal wiring` | `xschem set orthogonal_wiring 1`, then `... 0` | the same, once | the same text |
  | beside the thirteen: `startup_quiz` | `Toggle tip of the day at startup` (`startup_quiz::toggle`) | a `#=` comment alone (no line a replay carries out) | the comment, then `set ::startup_quiz 0` and `startup_quiz::pref_changed` (then with 1) | the sentence, then the two lines |

  After every press the keyboard was back in the sheet (`.drw`). The table again on the repaired code:
  `out/r1_pal_after2.txt`, 10:30 (the column "now"). While the box of `Toggle show netlist window` was up the
  log's file had gained nothing; the line comes when the box is closed.
- **The door**: `palette_run` notes, before it runs the entry's command, the value of every variable that a ticked
  or radio entry of the menus of the window in front shows (`::settings_by_hand_begin`: `::menu_setting_vars_in`
  walks the menu; no table), with the window and sheet in front and the size of the log's file; after the command
  `::settings_by_hand_end` writes each setting that CHANGED as the wrapper of a pick does: nothing where the command
  wrote the value itself (`::menu_pick_logged_setting`: `xschem set <setting> <value>` or the setting's own line);
  the setting's line alone where the command wrote another line of its own that a replay carries out; the one
  writer `::setting_by_hand_logged` (the setting's line and the entry's command) where it wrote none (a comment
  is none). Nothing where another window or sheet is in front after the command, where the command gave a log
  again, or with no session log.
- **Not inside the engine's command**: `toggle_show_netlist_cmd()` and every `xschem` sub-command are untouched; a
  script's `xschem toggle_show_netlist` writes no line, and the row "pure-view toggles ... log NOTHING" of
  `test_toggle_editmode_log` stays as it is (run, below).
- **The palette's door can tell a setting's entry from another without a table kept by hand**: by what the command
  changed. No table was added.
- **Rows of `tests/` that name a palette entry of a setting**, searched before the door was touched
  (`/usr/bin/grep -rn` for the five entries' ids, labels and commands and for `palette_run`): none drives one of
  the five entries through the palette but row D29/D30 of `test_startup_quiz` (`Toggle tip of the day at startup`
  by `palette_run`: the switch, its saved file, the palette closed: they hold, run below). The others name the
  engine's commands called by a script (`test_toggle_editmode_log`, `test_selection_dim_1769`) or the key table
  (`test_key_graph_context`, `test_two_menu_texts_name_their_own_key_2059`, `test_wave_viewer`). **No row turned.**
  `palette_run` is named by `test_replay_door_asks_once_over_unsaved_work_2240`,
  `test_replay_door_writes_its_file_2294` and `test_startup_quiz`: run below.

### Rulings 2, 4, 5, 8

- **Ruling 2** (the Limit, in a designer's words): the issue's Limit "A key's lines are the entry's, found in the
  window's menu when the key is pressed" now says what a replay of such a log leaves for the six settings (the
  entry ticked as the session left it, the program drawing and netlisting as before the replay, the next `Netlist`
  in the engine's format, the key seeming dead once), and that the sheet alone is not such a case.
- **Ruling 4** (rows): K2327-B1 has the REAL box (`alert_` as the product has it, in a second xschem; a real `:`,
  then a real Return while the box is up: at the box the setting has not changed and the log has no line; after it
  the box is gone, the keyboard is back in `.drw`, the two lines are in the file). The suite's head says that B1 is
  the only row with the real box. K2327-W2: a second tab. K2327-R7: the stock session's log given again in an
  xschem with no display (`--nogui`): no stop, the variables and the engine's three answers as the session's;
  K2327-R8 its control (the Info window entry's older command, which names `wm`, stops it there).
- **Ruling 5** (papers): the tip question's statement and explanation and the issue's opening sentence say that a
  replay writes no netlist and the next `Netlist` writes the flat one (the explanation: 419 characters by the
  count that gave 409 before); the issue's Limits and this receipt about the palette follow ruling 3 (three
  sentences of my part above are corrected where they stand, each marked "corrected in the repair pass"); "Alt-b
  while a command is under way" now says what the code tests (`xctx->semaphore >= 2`, the engine's own busy count;
  a move under way does not raise it); the Limit about the Waveforms window's keys says what was read (Ctrl-B's
  line holds the value; Ctrl-G's is a switch where the strips differ); confirm cards 4, 6 and 7 have their other
  option and their undo, where they stand.
- **Ruling 8** (the look): the two cards are under "The look" below, tried as a designer types them at 1920x1080
  and at 1366x768.

## The rows, and how each was seen red

New rows of `tests/headless/test_key_setting_value_in_log_2327.tcl` (40 checks with `--logdir` now). Red: the suite
with the Tcl of the code as it stood (a share folder of links to the copy's `src/` with ONE real file, the
`action_registry.tcl` of before this pass, the same bytes as the driver's snapshot; given as `XSCHEM_SHAREDIR`), the
copy's binary, `--logdir` (`runs/r1red2_test_key_setting_value_in_log_2327_logdir.out`, 10:25): `RESULT: 7 FAILED (33
passed)`.

| row | what it holds | on the code as it stood |
|---|---|---|
| K2327-W1 | the main window, `xschem fullscreen` twice (`fullscreen` 2, `. cget -menu` is `{}`): each of the six keys (`5`, Ctrl-b, Alt-b, `_`, Ctrl-$, Ctrl-Shift-V, by the engine's key entry) hands the log the SAME texts, not trimmed, as with the bars on; each has two; the third call puts `fullscreen` at 0 | RED `{{2 {}} 0 0 0 12}`: other texts, no key with two lines |
| K2327-W2 | the same in a second tab | RED, the same |
| K2327-W3 | the same in a second window, the tabs off (the window has `<window>.menubar` of its own; `xschem fullscreen <its drawing area>`) | green: a control (the look-up of before went on to the main window's bar) |
| K2327-F1 | a second xschem, the log on, REAL keys: `\` twice (`fullscreen` 2, the bar `{}`, `.menubar` exists), the six keys, `\` once more (`fullscreen` 0, the bar `.menubar`): each key had the keyboard, changed its setting, and the log's file holds the setting's line and the entry's command | RED: each key the setting's line ALONE (`{set ::netlist_type vhdl}` ...) |
| K2327-F2 | in that session the `Netlist` press writes `tb.vhdl` | green (the session itself) |
| K2327-F3 | that log given again in a third, fresh xschem: no stop; the engine's format and the menu's are both the session's; the same end record as the session (variables, marks, the engine's values) | RED `{spice vhdl}`: the engine at SPICE under the VHDL tick |
| K2327-F4 | the `Netlist` press after that replay (the format NOT put back by the row): the session's file, byte for byte | RED: `tb.spice` |
| K2327-B1 | the product's own box: `:` by a real key, the box up (the setting still 0, no line), a real Return, the box gone, the keyboard in `.drw`, the entry ticked, the two lines | green: a row that was missing, it holds what the part built |
| K2327-R7 | the stock session's log in a fresh xschem with NO display: no stop, the variables and the engine's three answers the session's | green: a row that was missing |
| K2327-R8 | its control: with the Info window entry's older command the replay stops there | green |
| K2327-P1 | the palette by real keys: each of five entries changes its setting, the bar's entry follows, and the log's file gains what a PICK of that setting's entry gains from the same value, at the press and at the press back; `Toggle pixmap drawing` writes no setting's line | RED: `Toggle show netlist window` and `Toggle tip of the day at startup` wrote no line a pick writes |
| K2327-P2 | that log given again in a fresh xschem: the five settings and marks the session's, and `Netlist` brings the netlist's window | RED: `netlist_show` 0, no window |

No row of another suite is turned in this pass. The first red run (10:12) had rows F1 to F4 red for a fault of the
suite itself (a file name written as `{...}.<name>`); corrected, and the red above is the second.

## The look (ruling 8): two cards, tried as a designer types them

**Note of 17 December, after the cards were typed off screen on the joined code:** as written
below, cards 1 and 2 quit and then give the session's own log again. That log's last line is
the quit's, which ends the fresh xschem at once (issue 2169's rule). The look cards handed to
the user copy the log BEFORE the quit and say why in one clause; the steps below are kept as
they were tried.

In the user's form, off screen: the start line typed from a scratch workarea of my folder, a throwaway HOME with a
fresh copy of the kept copy of the settings (the Cadence key set, the tabs on), a private Xvfb with openbox at
1920x1080 and at 1366x768, REAL keys and REAL clicks only (`r1/look.tcl`; records `out/r1_look<card>_<size>_<step>.txt`).

**Card 1 (a key's lines, the flat netlist):**
1. In a scratch copy of the workarea: `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`. If the Tip of the day comes, click its `Close`.
2. Click an empty place of the sheet, near its top (after the start the keyboard is in the Library Manager; a key
   pressed before the click goes there).
3. Press `:`. A small box `enabling flat netlist` comes by the pointer: press Return. Options > Netlist format /
   Symbol mode: `Flat netlist` is ticked.
4. Click `Netlist` in the menu bar. Keep a copy of `~/.xschem/simulations/tb_bandgap.spice` (flat: it has no
   `.subckt` line).
5. Alt+F5: the Command window. Type `xschem get actionlog_filename` and Return: the name of this session's log is
   printed (`/tmp/Xschem.log`, or `/tmp/Xschem.log.<n>`). Above it stand `set ::flat_netlist 1`, the line `if {
   $flat_netlist==1 } {xschem set flat_netlist 1} else { xschem set flat_netlist 0}` and the netlist's. Quit.
6. Start again (step 1), close the Tip of the day, Alt+F5, type `replay_action_log_run <the name of step 5>` and
   Return. The Command window says `1 netlist was not written. A replay starts no simulation, stops none and writes
   no netlist.`
7. `Flat netlist` is ticked. Click `Netlist`: the file is the copy of step 4, byte for byte. (Before the part: not
   ticked, and the file had `.subckt` lines.)

**Card 2 (the sheet alone on the screen):**
1. and 2. as in card 1.
3. Press `\` twice: the drawing area alone fills the screen, no menu bar.
4. Press Ctrl-Shift-V (the netlist's format goes from SPICE to VHDL).
5. Press `\` once more: the bars are back. Options > Netlist format / Symbol mode: `VHDL netlist` is ticked.
6. Click `Netlist`: `~/.xschem/simulations/tb_bandgap.vhdl` is written. Keep a copy.
7. Alt+F5, type `xschem get actionlog_filename`, Return: note the name. Quit.
8. Start again, close the Tip of the day, Alt+F5, type `replay_action_log_run <that name>`, Return.
9. `VHDL netlist` is ticked. Click `Netlist`: `tb_bandgap.vhdl` again, the copy of step 6 byte for byte. (Before
   this pass: `VHDL netlist` ticked and `tb_bandgap.spice` written.)

Tried on the repaired copy, 10:22 to 10:33 (each card a session and then a fresh start for the replay, at each size):

| step | 1920x1080 | 1366x768 |
|---|---|---|
| after the start (both cards) | the window 1307x1040 at 605,0; the Tip of the day up, its `Close` in view; the keyboard in the Library Manager | the window 1307x1040 at 51,0 (taller than the screen); the same |
| 1: a real click on the Tip's `Close` | the Tip is gone | the same |
| 2: a real click on the sheet near its top | the keyboard in the sheet, nothing selected | the same |
| card 1, 3: `:` | the box `enabling flat netlist` at 1190,85 (175x84, in view), the keyboard in its button; a real Return; `Flat netlist` ticked, the keyboard back in the sheet; the log's file gained `set ::flat_netlist 1` and the entry's command | the box at 636,85, in view; the same |
| card 1, 4: `Netlist`, a real click (x 1358 / 804 of the bar, in view) | `tb_bandgap.spice` 43052 bytes, no `.subckt` line | the same bytes |
| card 1, 5: Alt+F5, `xschem get actionlog_filename`, Return | the keyboard in the Command window's line, the window in view; the log's name is printed as the last line | the same |
| card 1, 6: a fresh start, Alt+F5, `replay_action_log_run <name>`, Return | no `STOPPED`; `1 netlist was not written. A replay starts no simulation, stops none and writes no netlist.` | the same |
| card 1, 7 | `Flat netlist` ticked; `Netlist`: 43052 bytes, the session's bytes | the same |
| card 2, 3: `\` twice | `fullscreen` 2, the window carries no bar, the window 1920x1080 at 0,0, the keyboard in the sheet | 1366x768 at 0,0; the same |
| card 2, 4: Ctrl-Shift-V | the format `vhdl` in the menu's variable and in the engine; the log's file gained `set ::netlist_type vhdl` and `xschem set netlist_type vhdl; xschem redraw` | the same |
| card 2, 5: `\` once more | the bar is back, `VHDL netlist` ticked | the same |
| card 2, 6: `Netlist` | `tb_bandgap.vhdl` 27798 bytes | the same bytes |
| card 2, 8 and 9: a fresh start, the replay typed | no `STOPPED`; `VHDL netlist` ticked and the engine at `vhdl`; `Netlist`: `tb_bandgap.vhdl`, the session's bytes | the same |

What the probe did in a hand's place: it read the values and the entries' marks (it did not open the menu to look at
the tick), copied the files, and ended each session by script where the card says Quit.

## What changed that nobody asked for (this pass, against my part as it was handed over)

- The palette's `Toggle tip of the day at startup` writes two lines more (card 11): given again they set and save
  the switch.
- Every entry run from the palette reads the variables of the menu's ticked and radio entries before and after its
  command (a walk of the menus of the window in front, twice).
- A pick, a key with the bars on, the Info window, the engine's commands, the lists of the regression: as they
  were (rows A, I, D, R, C of the suite and part 1's suite are green as before; `test_toggle_editmode_log` green).
- No new tip question for the palette's door: the part's question is reworded (ruling 5), and its explanation (419
  of 420 characters) names the keys alone.

## Confirm cards of this pass (choices inside the rulings; each: asked; chosen; the other option; how to undo)

8. **Where the entry is looked for (ruling 1).** Asked: "the writer finds the entry in the window's menu WIDGET by
   its name, in the main window and in a second window or tab". Chosen: for the window in front and then the main
   window, the bar the window carries first and then `<window>.menubar` (`::menu_bars_now`). The other option: by
   the name alone. Undo: the inner list of `::menu_bars_now`.
9. **How the palette's door tells a setting's entry (ruling 3).** Asked: at the palette's door, not in the engine's
   command, and no table kept by hand. Chosen: by what the entry's command CHANGED: the variables of the ticked and
   radio entries of the window's menus are read before and after the command. The other option: a column of
   `src/actions.csv` that names the setting (a table kept by hand). Undo: the two calls in `palette_run`.
10. **What the door writes for a changed setting (ruling 3: "what a pick writes").** Chosen: the rule of the pick's
    wrapper: nothing where the command wrote the value itself; the setting's line alone where the command wrote
    another line that a replay carries out; the two lines of the one writer where it wrote none, a comment
    counting as none (measured: a pick of Help > `Tip of the day at startup` writes its command's copy beside the
    comment). The other option: the two lines always. Undo: the `if {$own}` of `::settings_by_hand_end`.
11. **Two entries beside the thirteen are covered for nothing.** `Toggle orthogonal wiring` writes what it wrote.
    `Toggle tip of the day at startup` wrote a comment alone and now gains `set ::startup_quiz <value>` and
    `startup_quiz::pref_changed`, the lines of a pick of Help > `Tip of the day at startup`; given again they set
    the switch and SAVE it in the replaying xschem's own settings, as the replay of that pick does since part 1.
    The Limit of the issue about the palette's tip toggle is gone (row K2327-P1 holds the entry). The other
    option: that entry left out by its variable's name. Undo: one test of `$var` in `::settings_by_hand_end`.
12. **Where the door writes nothing**: another window or sheet in front after the command; a command that gave a
    log again (the counter `replay_door_began` moved: the palette's `Replay action log...` then writes what the
    menu's entry writes, its own line); no session log. Each is in the issue's Limits. The other option: the
    settings written there too (after a replay run from the palette: one line for each setting the replayed log
    changed). Undo: the last element of `::settings_by_hand_where`.
13. **Row R7 runs on the display arms** and starts its xschem with `--nogui`: it gives the REAL session's log again,
    not lines typed into the suite; the suite's own `--nogui` arm still has two rows. The other option: a row on
    the `--nogui` arm with the lines written in the suite (they would rot with the menu's commands). Undo: the
    last word of the `child` call of rows R7 and R8 (`1`: start with `--nogui`), and the two rows moved into a group
    of the `--nogui` arm with the session's lines written out (added in the last pass).
14. **Open 7 of the issue is reworded, not closed**: the palette is ruled; what is left there is a script's `xschem
    toggle_show_netlist` (it writes no line). The stamp keeps `open=7`. The other option: Open 7 closed, the script's
    call left to the Limit "A script's call writes what it wrote" alone, the stamp at `open=6`. Undo: the text of
    Open 7 as `git diff` of the issue file shows it (added in the last pass).

## Join (this pass)

- `src/action_registry.tcl`: `::menu_setting_entry` is rewritten (five lines) and `::menu_bars_now` stands right after
  it; the block `settings_by_hand_begin` ... `menu_setting_vars_in` stands right before the comment "A PICK MADE
  WHILE ANOTHER PICK'S FORM STILL WAITS"; `palette_run` gains three lines around its `by_hand` call. Nothing of
  `tab_line_log`, `window_front_line`, `xschem log_action -front`, `src/xinit.c`, `src/ciw.tcl`,
  `src/wave_viewer.tcl`, `src/ase_window.tcl`, `src/opa*.tcl`.
- `src/startup_quiz_bank.tcl`: the statement and the explanation of `log-setting-key-holds-value` reworded; no
  entry added.
- `tests/headless/test_key_setting_value_in_log_2327.tcl`: groups W, F, B, P and rows R7, R8 added; `child` takes a
  fourth argument (no display); the key procs of a session are a piece of their own (`KEYPROCSK2327`). No list of
  `tests/run_regression.tcl` changed in this pass.
- **The reader's F3 is not built here (ruling 6)**: a key's lines in a second WINDOW with the tabs off name no
  window; that line is the neighbour item's writer, and the join of the two has to try "a key's lines in a second
  window". With tabs the lines stand right (the reader's measurement).

## Gaps I know of (this pass)

- **The palette in the user's form** (the user's start line and key set): not driven; the palette was driven with
  real keys on an untitled sheet with the stock keys (the table) and on the suite's bench (rows P1, P2).
- **The palette opened from the Help menu's entry** (`Command palette`), a palette row picked with the pointer or
  the arrow keys: not driven (the rows type the words and press Return; `palette_run` is the one runner of all).
- **A palette entry whose command asks first** (`Dimming amount`), and a key or a pick made while a palette
  entry's box waits: read, not driven.
- **The door reads every variable the menu shows twice per palette entry** (62 on the main window): not timed
  alone; the palette's presses of the table and the rows took no time a hand could tell.
- **The sheet alone in a second tab by the REAL key**: a probe, not a row (F8 below); rows W2 and W3 use `xschem
  fullscreen`.
- **A second window that comes back from the sheet alone** (finding F9 below): read, not driven; row W3 does not
  hold which bar the window carries afterwards.
- **F1's replay in the user's form** is card 2 above, driven at both sizes; a second window in the user's form was
  not driven.
- **The first state of `\`** (full screen WITH the bars): the window carries its bar there (read; the rows pass
  through it on the way to the second state and back).
- **No whole regression** (the rule of the batch).

## Findings (this pass)

### F8 (withdrawn: a reading of mine that the run did not bear out): the key `\` in a second tab
Read: `toggle_fullscreen()` asks `winfo id` of `xctx->top_path`, empty for a tab, where the drawing area is not
`.drw`. Driven (`r1/tabkey.tcl`, `out/r1_tabkey2.txt`, 10:31; real keys, the tabs on, a second tab in front): a tab
has no drawing widget of its own, its keys arrive on `.drw`: `\` twice gives `fullscreen` 2 and the bar `{}`, the
key `5` there writes `set ::only_probes 1` and `xschem only_probes $::only_probes`, the third `\` brings the bar
back. No fault.

### F9 LOW, older, beside the item, read and NOT driven: a second window that comes back from the sheet alone is given the MAIN window's menu bar
`toggle_fullscreen()` puts the bar back with `<window> configure -menu .menubar` for every window; a second window's
own bar is `<window>.menubar` (`build_widgets`). The key's lines are right either way (the entry is found in the bar
the window carries, and the two bars hold the same commands).

## What I ran on the copy as it stands at the end (ruling 10)

Last change of the code: `src/action_registry.tcl` 10:22:57 (no C changed: the binary is the one of 07:18:55); of the
suite: 10:31:46; of `src/startup_quiz_bank.tcl`: 10:38:01; of the issue file: 10:46:26. The whole list ran after the
first two (10:33:45 to 10:49:58), the quiz suite again after the third, the stamp's suite and checker after the
fourth. ONE runner took the jobs one after the other (`r1/q/log`); verdict lines `arms_r1end.txt`, `arms_r1end2.txt`;
outputs `runs/r1end*_<suite>_<arm>.out`. "logdir" is the display arm with the session log on. After each verdict:
the count of `skip:` lines of that output.

| suite | logdir | display | nogui |
|---|---|---|---|
| `test_key_setting_value_in_log_2327` | ALL PASS (40), 0 | ALL PASS (38), 1 | ALL PASS (2), 6 |
| `test_menu_tick_value_in_log_2327` | ALL PASS (43), 0 | ALL PASS (40), 1 | ALL PASS (6), 4 |
| `test_toggle_editmode_log` | ALL PASS, 0 | ALL PASS, 0 | SKIP (the suite skips itself where no display is), 0 |
| `test_replay_door_asks_once_over_unsaved_work_2240` | ALL PASS (54), 0 | ALL PASS (44), 1 | ALL PASS (7), 1 |
| `test_replay_door_writes_its_file_2294` | ALL PASS (40), 0 | ALL PASS (40), 0 | ALL PASS (0), 2 |
| `test_startup_quiz` | ALL PASS (904), 0 (again, after the correction of the tip question) | ALL PASS (904), 0 (again, after the correction of the tip question) | ALL PASS (819), 0 (again, after the correction of the tip question) |
| `test_log_lines_replay_as_the_session_went_2232` | ALL PASS (62), 1 | ALL PASS (8), 9 | ALL PASS (9), 8 |
| `test_rectangle_line_2251` | ALL PASS (49), 0 | ALL PASS (9), 1 | ALL PASS (9), 1 |
| `test_own_deselect_line_2278` | ALL PASS (38), 0 | ALL PASS (9), 1 | ALL PASS (9), 1 |
| `test_put_down_selects_2303` | ALL PASS (431), 0 | ALL PASS (127), 11 | ALL PASS (27), 7 |
| `test_remap_verify` | ALL PASS, 0 | ALL PASS, 0 | SKIP (the suite skips itself where no display is), 0 |
| `test_home_isolation` | ALL PASS (123), 0 | ALL PASS (123), 0 | ALL PASS (123), 0 |
| `test_no_untitled_litter` | ALL PASS (31), 1 | ALL PASS (31), 1 | ALL PASS (30), 2 |
| `test_selflog_grep_guard` | ALL PASS (396), 0 | ALL PASS (392), 0 | ALL PASS (392), 0 |
| `test_registered_banner_1626` | ALL PASS (10), 0 | ALL PASS (10), 0 | ALL PASS (10), 0 |
| `test_issue_stamp` | ALL PASS (102), 0 | ALL PASS (102), 0 | ALL PASS (102), 0 |

- `test_startup_quiz` was RED at its first run of this list on all three arms (10:37 to 10:38: `1 FAILED (903
  passed)`, `(818 passed)` with no display): row A9, the statement of my reworded question was 267 characters
  (budget 240). Shortened to 226 (the explanation 419 of 420), and the three arms run again: the row of the table.
- `test_toggle_editmode_log` (its row "pure-view toggles ... log NOTHING" as it is) and `test_remap_verify` are in
  no list; with no display each skips itself (`RESULT: SKIP (no Tk)`, `SKIP: no X connection`).
- `tclsh tests/headless/issue_stamp.tcl` (10:48:12, behind the guard, under `timeout`): `ISSUE-STAMP: ok (0
  problems)`. `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15s` (the same): `terminators: 2 (want
  2)`, `hcases: 593 entries ... dups=0`, `dcases: 580 entries ... dups=0`, `quiz: complete=1 questions=622`, `stray
  entries outside the lists: 0`.
- The suite itself once more by `gated_xschem.sh` with `--logdir` for its whole output (`out/r1_suite_raw2.run`,
  10:26): `OVERALL: ok (40 checks)`, then `RESULT: ALL PASS (40 checks)` last. No note "the keyboard did not come
  to the box by itself" was printed: in row B1 the box had the keyboard without help.
- No whole regression was run (the rule of the batch).

## What the driver must decide (this pass)

1. Card 9: the palette's door finds a setting by what its command CHANGED (no table); the other option is a column
   of `src/actions.csv`.
2. Card 11: `Toggle tip of the day at startup` of the palette now writes the two lines of a pick; given again they
   set AND save the switch in the replaying xschem's settings (as a pick's lines do since part 1). Leave it, or
   take that entry out by name.
3. Card 12: the door writes nothing after a command that gave a log again, with another window or sheet in front,
   or with no session log.
4. Card 14: Open 7 of the issue is reworded (a script's `xschem toggle_show_netlist`), the stamp keeps `open=7`.
5. F9 LOW, older, beside (not built, `src/xinit.c` is a neighbour's): a second window back from the sheet alone
   carries the main window's bar.
6. The join (ruling 6): "a key's lines in a second window with the tabs off" is to be tried where this part meets
   the neighbour's window line.
7. No tip question was added for the palette's door (the part's one question is reworded and at its budget).

## About my own runs (this pass)

- Time: started 09:56:06; the palette's table of before at 10:08, the red run at 10:25, the suite green at 10:26, the
  look cards 10:22 to 10:33, the last list 10:33 to 10:50; this section filled at 10:52 (56 minutes by the clock).
  The guard waited eight times, 1080 s in all (18 minutes; the longest 360 s; `r1/q/waits.log`); I wrote meanwhile.
- How the starts were made: ONE runner (`r1/q.sh`, a background task of the harness) took 38 job files one after
  the other: `sh /home/analog/gbs15/R15/ok_to_run.sh` first, then `nice -n 15 ionice -c 3` with
  `TMPDIR=/home/analog/t15/s2`; each job one launcher of mine (`arms.sh` with `tests/headless/run_suites.sh`,
  `SUITE_TIMEOUT=900`; `go.sh` and `uf.sh` with `tests/headless/gated_xschem.sh` under `timeout`), which asks the
  guard again and starts with `env -u DISPLAY -u WAYLAND_DISPLAY AUDIT_DISPLAY=private AUDIT_WM=openbox`; the two
  text checkers were jobs too, under `timeout 300`. The runner ended by its own END file. No `kill`, no sub-agent,
  no commit, nothing on the user's screen, no build, no simulator run, no permission check refused anything.
- **One start ended at its own `timeout`** (400 s; `010_pal_before`, 10:00:23 to 10:07:03): a fault of my probe. It
  sent the Return that runs `Toggle show netlist window`, waited, and only then went to answer the box, which waits
  inside the entry's command. Corrected (the answer is a timer set before the Return) and run again. It may have
  left a folder `/tmp/xschem_emergencysave_*` (not listed, not removed: the driver's to decide) and it left one
  `xvfb-run.*` folder in my TMPDIR (removed at the end by its full path; no process of mine was alive then, asked
  of `ps` by my folders' names).
- **One slip against "a text checker goes behind the guard too"**: at about 10:00, before the runner was started, a
  `tclsh` that asked `info complete` of my probe file `r1/pal.tcl` ran with no guard (a fraction of a second,
  beside nothing of mine). Beside the runner only readers of text ran: `git` read commands, greps, `python3` as an
  editor on the copy's files and on my own.
- The red runs used a share folder of my own (`r1/sh0`: links to every file of the copy's `src/` and one real file,
  `action_registry.tcl` as it stood, the same bytes as the driver's snapshot), given as `XSCHEM_SHAREDIR`. Nothing
  of `/home/analog/g15l` or `/home/analog/g15base` was run or written in this pass.
- `/tmp/Xschem.log*`: the newest is of 16 December 22:30:27, before my first start and after my last: no start of
  mine wrote there. No folder `/tmp/xschem_emergencysave_*` was listed or removed. Autosave files (`*~.sch`,
  `*~.sym`) in the copy outside the suites' scratch: 0 at the start, 0 at the end; no sheet of the tree saved; no
  untitled sheet in the copy's root or in my scratch folder `S2/cwd`.
- My TMPDIR `/home/analog/t15/s2` is empty (eight session logs of the user's-form starts and the one
  `xvfb-run.*` folder removed by their full paths). My folder holds 20 MB (`wa/` 18 MB and `home/` as before; `r1/`
  the probes, the runner's log and outputs, the share folder of links).
- I wrote only in `/home/analog/g15s`, `/home/analog/gbs15/R15/S2/` and `/home/analog/t15/s2`.

`git status --short` of the copy at the end: the same twelve lines as at the end of my part (eleven files changed,
`tests/headless/test_key_setting_value_in_log_2327.tcl` untracked); in this pass the changed files are
`src/action_registry.tcl`, `src/startup_quiz_bank.tcl`, the suite, the issue file, `doc/claude/TEST_LESSONS.md`,
`doc/claude/specs/action_logging.md` and this receipt.

# Last pass (17 December)

After the closing read (`/home/analog/gbs15/driver/verify15_S2c.md`: 0 HIGH, 2 MEDIUM, 5 LOW) and the driver's
rulings 15 to 21 (`/home/analog/gbs15/R15/rulings15_S2.md`). The copy is `/home/analog/g15s` as the repair pass left
it (`1cdfb8885`, nothing committed). Started 11:22:39 by `date`. Two source files changed: `src/action_registry.tcl`
(the palette's door) and `src/xinit.c` (one name in `toggle_fullscreen()`); every changed line of both is quoted
below. Probes, the runner's log and every output of this pass: `/home/analog/gbs15/R15/S2/l1/`.

## What is built

### Ruling 15: the palette's door is narrowed (the closing read's F1, MEDIUM; cards 9, 10, 11 are replaced by this)

- **The rule**: for a setting of the bar that the palette entry's command changed, the door writes a line of the
  bar's entry only where the session ran it. (i) The bar's entry has no command: the setting's line alone. (ii) The
  palette entry's command is the bar entry's command, the same text (both trimmed): what a pick of the entry writes
  (the setting's line and the entry's command; the setting's line alone where the command wrote a line of its own,
  as the pick's wrapper does). (iii) Every other case: NOTHING, as before this part. Also nothing where the command
  wrote the value itself (as before), and nothing for a value that no entry of the bar shows (card 15).
- **The code**: `::settings_by_hand_end` takes the palette's command as a second word; four lines in its loop find
  the setting's entry (`::menu_setting_entry`), read its command and leave the loop's turn where the command is
  another one; `palette_run` hands the command over. `::settings_by_hand_begin`, `::settings_by_hand_where`,
  `::menu_setting_vars_in`, the one writer and the keys are untouched.
- **Each palette entry that changes a setting of the bar, measured** (row K2327-P1 and P3: real keys, a second
  xschem with the session log on; the two commands are read from the running program, the palette's row and the
  bar's entry, and printed by the suite as `note:` lines; record `runs/l1new_test_key_setting_value_in_log_2327_logdir.out`):

  | the palette's entry | its command | the bar's entry, its command | which | the log's file before the part | after the repair pass | now (first press, press back) | a pick of the bar's entry |
  |---|---|---|---|---|---|---|---|
  | `Toggle show netlist window` | `xschem toggle_show_netlist` | Simulation > `Show netlist after netlist command`: none | (i) | nothing | `set ::netlist_show 1` | `set ::netlist_show 1`, `set ::netlist_show 0` | the same lines |
  | `Toggle wire stretching` | `xschem toggle_stretch` | Options > `Enable stretch`: a script of its own (it flips the variable back and runs `xschem toggle_stretch`) | (iii) | `xschem set enable_stretch 1` (the engine's own line) | the same | `xschem set enable_stretch 1`, `... 0`, once each, nothing from the door | the same lines |
  | `Dim unselected objects` | `xschem toggle_selection_dim` | View > `Dim unselected objects`: `set selection_dim [expr {!$selection_dim}]`, `xschem toggle_selection_dim` | (iii) | `xschem set selection_dim 1` | the same | `xschem set selection_dim 1`, `... 0`, nothing from the door | the same lines |
  | `Toggle orthogonal wiring` | `xschem toggle_orthogonal_wiring` | Options > `Enable orthogonal wiring`: a script of its own | (iii) | `xschem set orthogonal_wiring 1` | the same | `xschem set orthogonal_wiring 1`, `... 0`, nothing from the door | the same lines |
  | `Toggle tip of the day at startup` | `startup_quiz::toggle` | Help > `Tip of the day at startup`: `startup_quiz::pref_changed` | (iii) | a `#=` comment alone | the comment, `set ::startup_quiz 1`, `startup_quiz::pref_changed` | the comment alone, both ways | `set ::startup_quiz 1`, `startup_quiz::pref_changed` (other lines than the palette's) |
  | `Set schematic to compare and compare with` | `xschem compare_schematics; set compare_sch 1` | Highlight > `Compare schematics`: `xschem unselect_all`, `xschem redraw` | (iii) | nothing | `set ::compare_sch 1`, `xschem unselect_all`, `xschem redraw` | nothing | `xschem unselect_all`, then the setting's line (the closing read's pick) |

  "Which" is worked out by the suite from the two commands as the program holds them (`class_of`), not written by
  hand beside them; the lines are the log's file between two marks, comments left out. **No entry of the palette
  as it ships falls under (ii) and changes its setting**: the read below found one row whose command is the text of
  a ticked entry's command (`Redraw`, `xschem redraw`, the command of Options > `Draw grid` and of others), and it
  changes no setting. Case (ii) is held by a row of the suite's own (K2327-P4: the text of Options > Netlist format
  > `VHDL netlist`'s command run from the palette's own proc writes `set ::netlist_type vhdl`, `xschem set
  netlist_type vhdl; xschem redraw`).
- **The palette's table read, not run** (`l1/classes.tcl`, record `l1/out/l1_classes.txt`: for each of the rows the
  palette can run, the variables of the bar's ticked and radio entries that the row's command names, or that the
  body of the proc it calls names, one level). Of the six above it finds two by the variable's name and four among
  the engine's switches; and it names a SEVENTH entry that changes a setting of the bar: `Set netlist Dir` (`set local_netlist_dir 0; set_netlist_dir 1`; the radio group of Simulation > `Use
  netlist directory`, whose entries run `set_netlist_dir 1`): another command, so (iii), nothing from the door (read
  and not driven: it raises Tk's folder chooser; after the repair pass the door would have written the setting's
  line and `set_netlist_dir 1` there, which asks that chooser again at a replay). The other rows it names only read
  a setting (`tabbed_interface`, `netlist_type`, `search_schematic`, `compare_sch` in `Swap compare schematics`),
  or may change one after their command returned (`Tip of the day (quiz)...`, from its window's own box; not
  driven). The engine's
  switches (`xschem toggle_...`) are the four above, `Toggle pixmap drawing` and `Toggle colorscheme` (no setting
  the bar shows) and `Toggle *_ignore attribute on selected instances` (no setting). An entry that changes a setting
  through the engine under another name, or two procs deep, is not found by this read; with the narrowed door it
  can get the setting's line alone or nothing, never a command the session did not run.

- **The compare entry** (the closing read's steps; row K2327-P3): the bench with everything selected, Ctrl-Shift-P,
  `set schematic to compare` typed, Return, the file chooser left by a real Escape (a timer set before the Return
  looks for the chooser: it waits inside the entry's command). On the copy as it stood (the red run): `Compare schematics` ticked (0 to 1), the selection kept, the log's file
  gained `set ::compare_sch 1`, `xschem unselect_all`, `xschem redraw`; those lines given again with the tick back at
  0 and the same selection: the tick at 1 and NOTHING selected. Now: ticked, the selection kept, the log's file
  gains no line; what it gained (the mark's comment alone), given again from the same state: no stop, the tick as
  it was (0: no line carries it, the Limit), the selection as before the replay. The chooser went at the real
  Escape in both runs (the row prints a note where the script had to close it; none was printed).
- **Cards 9, 10 and 11 of the repair pass are replaced**: 9 stands in its first half (the setting is found by what
  the command changed, no table); 10 ("what a pick writes" for every changed setting) is the rule above; 11 (the tip
  toggle gains the two lines of a pick) is undone: the tip toggle falls under (iii) and writes its comment alone, as
  before the part.

### Ruling 16: a second window that comes back from the sheet alone carries its own bar (the closing read's F2, MEDIUM, older, beside)

- **The control FIRST, on the code before the part** (`l1/f16.tcl`, the closing read's steps of `c_f9.tcl`, the
  probe my own; real keys and real clicks, the tabs off, a sheet of five wires in the main window and one of two
  wires in a second window; record `l1/out/l1_f16_before.txt`). The binary is the copy's `src/xschem` of 07:18,
  kept as `l1/xschem_before` before this pass's build: its `src/xinit.c` is `1cdfb8885`'s (`git diff HEAD --
  src/xinit.c` was empty when it was built and until this pass). The Tcl is `1cdfb8885`'s (`l1/shB`: links to the
  copy's `src/` and three real files from `git show HEAD:`). **No worktree of `1cdfb8885` was built**: the fault is
  in a C file the part had not touched.

  | | the second window carries | Highlight > `View only Probes` picked in its bar (a real click) | Edit > `Select all` picked in its bar (a real click) |
  |---|---|---|---|
  | before any `\` | `.x1.menubar` | the SECOND window's setting 0 to 1, the main window's stays 0; the log: `set ::only_probes 1`, `xschem only_probes $::only_probes` | the second window has 2 selected (its two wires), the main window 0; the log: `xschem select_all` |
  | after `\` three times (`fullscreen` back at 0) | `.menubar`, the MAIN window's (the main window carries `.menubar` too) | the second window's setting stays 1, the MAIN window's goes 0 to 1; the same two lines | the second window has 0 selected, the MAIN window has 5 (its five wires); the same line |

  The fault is seen there: after the window came back, both picks were carried out in the main window's sheet,
  with the same lines in the log as a pick in the right window writes.

- **The cure is the one name**: `toggle_fullscreen()` puts back `<window>.menubar` (`xctx->top_path` and
  `.menubar`; for the main window and for tabs `top_path` is empty and the name is `.menubar`, as it was). Nothing
  else of the function is changed. C89; `make -C src` (serial, niced, behind the guard): `xinit.c` compiled and the binary linked, exit 0, no warning and no error line in the output (`l1/out/make.txt`, four lines; the
  tree's own flags, `gcc -c -pipe -O2`); `make -q -C src` answers 0 after it; binary of 12:24.
- **The same probe on the build of this pass** (`l1/out/l1_f16_after.txt`): before any `\` as above; after `\` three times the second window carries `.x1.menubar`; the tick picked there
  changes the SECOND window's setting (1 to 0, the main window's stays 0); Edit > `Select all` picked there leaves 2
  selected in the second window and 0 in the main window.
- **The row**: K2327-W4, on the display arms, in the second window of row W3 after its third `xschem fullscreen`:
  the bar the window carries is `<window>.menubar`; with the MAIN window in front, Edit > `Select all` picked in
  that bar (the menu's own `-postcommand`, then the entry, as a pick runs them) leaves a selection in the second
  window's sheet and none in the main window's.

### Rulings 17, 18, 20

- **17** (the closing read's F3, F4). Its five rows of its own, looked at again against the narrowed door (read
  from the door's code; rows K2327-P4 and P5 drive the cases they hold): two settings flipped, each with its engine
  command: (iii), nothing, so the tick and the engine are both as the replaying xschem had them (before this pass
  the tick was carried with the entry's command); flipped and flipped back: nothing; flipped and a throw: the
  setting's line where its entry has no command (`draw_crosshair`), which is (i); a line of its own, `change_lw`
  flipped and given to the engine: (iii), nothing, so the tick no longer runs ahead of the engine (it did: the
  closing read's `eng:change_lw=1 (session 0)`); flipped 700 ms after the command returned: nothing. What is still
  not carried is in the issue's Limits by name: a palette entry whose command is not the bar entry's (the tip
  toggle, the compare entry); a value no entry shows (`Dimming amount`); a change made after the palette's command
  returned (a form that does not wait, a timer); the order where the command wrote a line of its own.
- **18** (F5). Cards 13 and 14 have their undo, and 14 its other option (edited in place in the section of the
  repair pass, marked "added in the last pass"). The three Limit sentences are written: what the door leaves where
  the entry's command wrote a line of its own; a change made after the command returned; a palette entry run while
  a log is being given again. The words "read, not driven" are gone from the `Dimming amount` Limit, which now says
  what the narrowed door does there and that this is read. "Five entries" and "an entry for three": the issue names
  the entries now (the compare entry among them) and gives no count; row K2327-P1's sentence gives none.
- **20** (F7): the tip toggle's palette command is `startup_quiz::toggle`, the bar entry's is
  `startup_quiz::pref_changed` (read from the running program by row K2327-P1): not the same text, so it falls
  under (iii) and F7 falls with ruling 15. Measured: the palette's press writes the `#=` comment and no line a replay carries out, both ways (row P1; a pick of
  the bar's entry writes `set ::startup_quiz 1`, `startup_quiz::pref_changed`); the session's log given again in a
  fresh xschem leaves the switch as that xschem had it, and the file the switch is saved in (`startup_quiz` in the
  settings folder of the replaying xschem, a throwaway home here) reads after the replay as before it (row P2; on
  the copy as it stood the replay set the switch and rewrote the file: the row's third and fourth answers were 0).
- **19** (F6, older, beside, NOT built): a note for the next batch and a card are below ("What the driver must
  decide").

## Every line of source changed in this pass

`src/action_registry.tcl`, against the file as the repair pass left it (`diff -U0 l1/shA/action_registry.tcl
src/action_registry.tcl`; `l1/shA` holds that file, the same bytes as the driver's second snapshot):

```diff
--- /home/analog/gbs15/R15/S2/l1/shA/action_registry.tcl	2026-12-17 10:22:57.512584470 -0700
+++ src/action_registry.tcl	2026-12-17 11:33:35.556780225 -0700
@@ -1196,8 +1196,13 @@
-# writes each one the command CHANGED as a pick of the setting's entry writes it
-# (settings_by_hand_end). The setting is found by what changed, with no table of the door's
-# entries: every variable of a ticked or radio entry of the menus of the window in front. As
-# the wrapper of a pick does: nothing where the command wrote the value itself (`xschem set
-# enable_stretch 1`, the engine's own line); the setting's line alone where the command wrote
-# another line of its own that a replay carries out; the setting's line and the entry's
-# command where it wrote none (a comment is none: `Toggle tip of the day at startup` says a
-# sentence, and gets the two lines of a pick of Help > `Tip of the day at startup`).
+# looks at each one the command CHANGED (settings_by_hand_end). The setting is found by what
+# changed, with no table of the door's entries: every variable of a ticked or radio entry of
+# the menus of the window in front. A LINE OF THE BAR'S ENTRY IS WRITTEN ONLY WHERE THE SESSION
+# RAN IT: the bar entry's command may do more than carry the value (Highlight > `Compare
+# schematics` lets the selection go), and written after a command of the door that did not run
+# it (`Set schematic to compare and compare with`), the log given again did what the session
+# never did. So: where the setting's entry has no command, the setting's line alone (`set
+# ::netlist_show 1`); where the door's command is the entry's command, the same text, what a
+# pick of the entry writes; in every other case nothing: the door's command wrote what it
+# writes (`xschem set enable_stretch 1`, the engine's own line, which carries the value; a
+# comment for `Toggle tip of the day at startup`; nothing for the compare entry), and a
+# setting that this leaves with no line is not carried by the log. Nothing either where the
+# command wrote the value itself.
@@ -1228 +1233 @@
-proc ::settings_by_hand_end {note} {
+proc ::settings_by_hand_end {note cmd} {
@@ -1243 +1248,6 @@
-    if {$own} { catch {xschem log_action [list set $var $val]} } else { ::setting_by_hand_logged $var }
+    set m {}
+    catch {lassign [::menu_setting_entry $var $val] m i}
+    if {$m eq {}} continue
+    set ecmd [string trim [$m entrycget $i -command]]
+    if {$ecmd ne {} && $ecmd ne [string trim $cmd]} continue
+    if {$ecmd eq {} || $own} { catch {xschem log_action [list set $var $val]} } else { ::setting_by_hand_logged $var }
@@ -1666 +1676,2 @@
-    ## session log as a pick of the setting's entry writes it (settings_by_hand_begin)
+    ## session log where its entry has no command, or the command run here is the entry's
+    ## (settings_by_hand_begin)
@@ -1670 +1681 @@
-    catch {::settings_by_hand_end $note}
+    catch {::settings_by_hand_end $note $cmd}
```

`src/xinit.c` (`git diff -U0 HEAD -- src/xinit.c`):

```diff
diff --git a/src/xinit.c b/src/xinit.c
index 970b20901..0a69f51dd 100644
--- a/src/xinit.c
+++ b/src/xinit.c
@@ -2314 +2314,5 @@ void toggle_fullscreen(const char *topwin)
-    tclvareval(toplevel, " configure -menu .menubar", NULL);
+    /* the window's OWN bar, <window>.menubar. A second window was handed the main window's
+     * here, whose menus make the MAIN window current when they are posted: a pick in the
+     * second window's bar was then carried out in the main window's sheet, the fault of
+     * issue 1720 back through this door (issue 2327, row K2327-W4) */
+    tclvareval(toplevel, " configure -menu ", xctx->top_path, ".menubar", NULL);
```

Not source: the suite (`tests/headless/test_key_setting_value_in_log_2327.tcl`: rows W4, P1 and P2 as they now
read, P3, P4, P5, the procs `pick_in_bar`, `leave_chooser`, `door`, `quizfile`, `dget`, `class_of`), the issue file
(the palette's bullet, a bullet for the second window's bar, the Limits of the palette's door), the spec's bullet,
one bullet of `doc/claude/TEST_LESSONS.md`, this receipt. No change in `src/startup_quiz_bank.tcl`,
`tests/run_regression.tcl`, `src/callback.c`, `src/xschem.tcl`.

## The rows, and how each was seen red

Rows FIRST. The red run is the suite as it now reads on the copy as it stood: the binary of before this pass's
build (`l1/xschem_before`) with the Tcl as the repair pass left it (`l1/shA`, given as `XSCHEM_SHAREDIR`), `--logdir`,
12:23:36 to 12:24:12: **`RESULT: 4 FAILED (40 passed)`** (`runs/l1red_test_key_setting_value_in_log_2327_logdir.out`).
On the build of this pass, 12:24:14 to 12:24:49: **`RESULT: ALL PASS (44 checks)`**; run by itself with its whole
output (`l1/out/l1_suite_raw.run`): `OVERALL: ok (44 checks)`.

| row | what it holds | on the copy as it stood | how else seen red |
|---|---|---|---|
| K2327-W4 (new) | a second window that came back from the sheet alone carries `<window>.menubar`, and Edit > `Select all` picked in that bar, the main window in front, selects in the second window | RED: `{.menubar 1 0 1}` for `{.x1.menubar 1 1 0}` (the main window's bar; nothing selected in the second window, a selection in the main window) | - |
| K2327-P1 (turned) | each of the five entries: the setting changes, the bar's entry follows, which of the three it is, the lines of the press and of the press back, whether they are a pick's | RED at the tip toggle alone: its lines `set ::startup_quiz 1`, `startup_quiz::pref_changed` for none, "a pick's" 1 for 0; the other four as now | - |
| K2327-P2 (turned) | that log given again: no stop; the four settings with a line are the session's; the tip's switch is as the replaying xschem had it and its file is not written | RED: `{1 {} 0 0 1 1}` for `{1 {} 1 1 1 1}` (the switch carried, its file rewritten) | - |
| K2327-P3 (new) | the compare entry with a selection: ticked, the selection kept, no line; given again, the selection kept | RED: three lines gained; given again the tick at 1 and nothing selected | - |
| K2327-P4 (new) | (ii): a row whose command is the text of the `VHDL netlist` entry's command writes the setting's line and that command | green (the repair pass's door wrote the two lines for every changed setting) | RED with the comparison of the two commands made "nothing where the entry has a command" (`l1/shM`): `{1 spice vhdl {}}` |
| K2327-P5 (new) | card 12's states: the control writes `set ::netlist_show 1`; nothing with another sheet in front after the command; nothing after a command that gave a log again; with no session log nothing is handed to the Command window | green (the door's tests stood) | RED with the line `if {$where ne [::settings_by_hand_where]} return` taken out (`l1/shM`): the setting's line after the second and the third command too |

The run with `l1/shM` (links to the copy's `src/` and ONE real file, `action_registry.tcl` with those two lines
changed; `--logdir`, 12:27:30 to 12:28:07): **`RESULT: 2 FAILED (42 passed)`**, P4 and P5 and no other row
(`runs/l1mut_test_key_setting_value_in_log_2327_logdir.out`). The closing read's own change of the same line had
left the suite green: P5 is the row for it. P5's third state cannot go red by a line of the door (card 20).

## Confirm cards of this pass (each: asked; chosen; the other option; how to undo)

15. **A value that no entry of the bar shows** (a radio group moved to a value between its entries: `Dimming
    amount` typed as 35). Asked: "(i) where the bar's entry has NO command ... (iii) in every other case NOTHING".
    Chosen: nothing, there is no entry of the bar there, so it is "every other case"; the entry's own line
    (`selection_dim_percent_set 35`) carries the value, as before the part. The other option: the setting's line
    alone, as the repair pass wrote it (one line more, the same value). Undo: the line `if {$m eq {}} continue` of
    `::settings_by_hand_end` made to write the setting's line.
16. **"The same text"** is the two commands compared after `string trim` of each, nothing else (no blank or line
    folded inside). The other option: the commands compared line by line, each trimmed. Undo: the one `if` that
    compares them.
17. **Under (ii) the door writes what the pick's wrapper writes**: the setting's line and the entry's command, or
    the setting's line alone where the command wrote a line of its own that is no comment. The other option: the
    two lines always. Undo: `|| $own` in the last line of the loop.
18. **Where the row of ruling 16 lives**: in the part's suite, beside row W3, which already has the second window
    in that state (the cure is beside the item; the suite of issue 1720 has no window that shows the sheet alone).
    The other option: a row of `tests/headless/test_close_other_window_1720.tcl`. Undo: move the row and
    `pick_in_bar`.
19. **The control of ruling 16 ran on the copy's binary of before this pass with the Tcl of `1cdfb8885`**, not on
    a built worktree of `1cdfb8885`. The other option: `BASE=1cdfb8885 sh /home/analog/gbs15/R15/mk_copy_at.sh sb2`
    (a whole build) and the probe there.
20. **Row K2327-P5's third state (no session log) cannot be made red by a line of the door**: with no log open
    `log_action()` writes nothing whoever calls it. The row holds the state (the log's file name is empty, the
    setting flips, the Command window is handed no line); its first two states go red with the door's test taken
    out.

## What changed that nobody asked for (this pass)

- The palette's `Toggle tip of the day at startup` writes its comment alone again: two lines fewer than after the
  repair pass, as before the part. A log of a session held between the two passes does not exist outside the
  crews' runs.
- The palette's `Dimming amount`: the setting's line no longer follows the entry's own line (as before the part).
- A row that a designer adds to the palette's table (`::action_table`) and whose command changes a setting of the
  bar: after the repair pass it gained the setting's line and the bar entry's command; now the setting's line alone
  where the bar's entry has no command, a pick's lines where its command is the bar entry's text, else nothing.
- The part's suite prints one `note:` line for each palette entry of row K2327-P1 at every run (the two commands
  and the lines written; it counts for no verdict).
- Nothing else: the keys, the Info window, the one writer, `::menu_bars_now` and the question of the tip of the day
  are as the repair pass left them.

## Gaps I know of (this pass)

- **Which entries of the palette change a setting of the bar is still found by names**, now also in the body of
  the proc an entry calls (one level; `l1/classes.tcl`): seven are known, six driven. An entry that does it through
  the engine under another name is found only when it is run.
- **`Set netlist Dir` and `Dimming amount` from the palette were not driven after the narrowing** (read from the
  door's code: nothing from the door at either). The closing read's five rows of its own were not driven again.
- **Ruling 16 was driven for a tick and for Edit > `Select all`**, not for File > `Save` or `Close schematic` in a
  second window that came back: with the window's own bar those go the road that the suite of issue 1720 holds
  (run at the end, below).
- **The row K2327-W4 picks without the pointer** (the menu's `-postcommand` and the entry's `invoke`, in process);
  the real clicks are the control's (`l1/f16.tcl`), which is a probe of mine and not a row.
- **Nothing was tried in the user's form in this pass**, and no look card was tried at 1366x768 (the two cards of
  the repair pass do not go through the palette or a second window).
- **No tip-of-the-day question** for the palette's door or the second window's bar: the part's one question is
  about the keys and is still true (not touched).
- The third state of card 12 (no session log) is held by the engine, not by the door (card 20).

## Findings (this pass)

### F10 LOW, read and not driven: a seventh entry of the palette changes a setting of the bar
`Set netlist Dir` (`set local_netlist_dir 0; set_netlist_dir 1`) moves the radio group of Simulation > `Use netlist
directory`. Found by the read of the palette's table (`l1/classes.tcl`), not by the papers so far. Under the
narrowed door it is (iii): nothing from the door, as before the part. The issue's Limits name it.

### F11 LOW, older, beside: `tests/headless/test_geometry_sanity.tcl` gives no verdict with no display
`NORESULT (exit 0 — binary never reported)` on the `--nogui` arm, on the code before this pass too. The suite is
in neither list of `tests/run_regression.tcl`. Not touched.

## What I ran on the copy as it stands at the end (ruling 21)

After the build of this pass (12:24) and after the last edit of `src/` and of the suite (the suite 11:44, the
sources 11:33; the issue file's last sentence 12:30, before the stamp's suite and checker ran). ONE runner, each
suite on three arms, `tests/headless/run_suites.sh`, a private Xvfb, 1920x1080, openbox, `SUITE_TIMEOUT=900`,
12:28:48 to 12:45:04. Each cell: the verdict (checks), then the number of `skip:` lines in the output.

| suite | logdir | display | nogui |
|---|---|---|---|
| `test_key_setting_value_in_log_2327` | ALL PASS (44), 0 | ALL PASS (42), 1 | ALL PASS (2), 6 |
| `test_menu_tick_value_in_log_2327` | ALL PASS (43), 0 | ALL PASS (40), 1 | ALL PASS (6), 4 |
| `test_close_other_window_1720` | ALL PASS (137), 0 | ALL PASS (137), 0 | SKIP (the suite skips itself where no display is), 1 |
| `test_callback_argc` | ALL PASS (36), 7 | ALL PASS (36), 7 | ALL PASS (50), 0 |
| `test_window_opens_inside_screen_1955` | ALL PASS (36), 0 | ALL PASS (36), 0 | ALL PASS (18), 1 |
| `test_geometry_sanity` | ALL PASS, 0 | ALL PASS, 0 | NORESULT (exit 0, no verdict line), 0 |
| `test_suite_watchdog_1403` | ALL PASS (40), 0 | ALL PASS (40), 0 | ALL PASS (40), 0 |
| `test_drag_abort_backup_1716` | ALL PASS (114), 0 | ALL PASS (113), 0 | ALL PASS (75), 0 |
| `test_ase_run_key_refused_keyboard_2068` | ALL PASS (21), 0 | ALL PASS (21), 0 | ALL PASS (2), 1 |
| `test_remap_verify` | ALL PASS, 0 | ALL PASS, 0 | SKIP (the suite skips itself where no display is), 0 |
| `test_replay_door_asks_once_over_unsaved_work_2240` | ALL PASS (54), 0 | ALL PASS (44), 1 | ALL PASS (7), 1 |
| `test_replay_door_writes_its_file_2294` | ALL PASS (40), 0 | ALL PASS (40), 0 | ALL PASS (0), 2 |
| `test_startup_quiz` | ALL PASS (904), 0 | ALL PASS (904), 0 | ALL PASS (819), 0 |
| `test_toggle_editmode_log` | ALL PASS, 0 | ALL PASS, 0 | SKIP (the suite skips itself where no display is), 0 |
| `test_log_lines_replay_as_the_session_went_2232` | ALL PASS (62), 1 | ALL PASS (8), 9 | ALL PASS (9), 8 |
| `test_rectangle_line_2251` | ALL PASS (49), 0 | ALL PASS (9), 1 | ALL PASS (9), 1 |
| `test_own_deselect_line_2278` | ALL PASS (38), 0 | ALL PASS (9), 1 | ALL PASS (9), 1 |
| `test_put_down_selects_2303` | ALL PASS (431), 0 | ALL PASS (127), 11 | ALL PASS (27), 7 |
| `test_home_isolation` | ALL PASS (123), 0 | ALL PASS (123), 0 | ALL PASS (123), 0 |
| `test_no_untitled_litter` | ALL PASS (31), 1 | ALL PASS (31), 1 | ALL PASS (30), 2 |
| `test_selflog_grep_guard` | ALL PASS (396), 0 | ALL PASS (392), 0 | ALL PASS (392), 0 |
| `test_registered_banner_1626` | ALL PASS (10), 0 | ALL PASS (10), 0 | ALL PASS (10), 0 |
| `test_issue_stamp` | ALL PASS (102), 0 | ALL PASS (102), 0 | ALL PASS (102), 0 |

- 23 suites, 69 arms: no FAIL, no TIMEOUT, no crash. The list is the repair pass's sixteen and, for ruling 21:
  `test_remap_verify` (in the sixteen); the suites of issue 1720: `test_close_other_window_1720`, and the two whose
  rows name its rule, `test_drag_abort_backup_1716` and `test_ase_run_key_refused_keyboard_2068`; every suite of
  `tests/` that names `toggle_fullscreen` or `fullscreen` (`/usr/bin/grep -rln`): `test_callback_argc`,
  `test_window_opens_inside_screen_1955`, `test_geometry_sanity`, `test_suite_watchdog_1403` and the part's own.
- `test_geometry_sanity` with no display: `NORESULT (exit 0 — binary never reported)`. It is in neither list of
  `tests/run_regression.tcl` and needs a display. The same on the copy as it stood (the binary of before the build,
  the Tcl of before the pass; `arms_l1geo.txt`, 12:45:04): `NORESULT`. Not this pass's.
- The self-skips with no display are the suites' own (`test_close_other_window_1720`, `test_remap_verify`,
  `test_toggle_editmode_log`).
- `timeout 300 tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (`l1/out/final_stamp.txt`).
  `timeout 300 tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15s`: terminators 2, hcases 593, dcases
  580, dups 0, quiz complete=1 questions=622, stray entries 0 (`l1/out/final_lists.txt`).
- `make -q -C src` after the build: 0. The part's suite went from 40 / 38 / 2 checks to 44 / 42 / 2.
- **Not run**: the whole regression (never mine); `tests/headless/test_wave_viewer.tcl` (see what the driver must
  decide, 7); the user's form; the look cards.

## What the driver must decide (this pass)

1. **Card 15**: a value that no entry of the bar shows (`Dimming amount` typed as 35) gets nothing from the door
   (it got the setting's line after the repair pass). Keep, or the setting's line alone there.
2. **`src/xinit.c` was a neighbour's file until this pass**: one name changed in `toggle_fullscreen()`, with a
   comment of four lines; the row lives in the part's suite (card 18). Nothing else of that file is touched.
3. **Card 19**: the control of ruling 16 ran on the copy's binary of before this pass with the Tcl of `1cdfb8885`;
   no worktree of `1cdfb8885` was built.
4. **F6 of the closing read (older, beside, NOT built): a note for the next batch and a card.** A pick of Help >
   `Command palette` writes the line `command_palette ` (the menu wrapper's copy of the entry's command). Given
   again with a display, a palette stays on the screen that the session had closed; with no display the replay
   STOPS there (`invalid command name "winfo"`) and no line after it is carried out. The card: (a) that entry's
   pick writes no line (what is run from the palette writes its own), the way the wrapper already leaves out an
   entry that begins a gesture; or (b) the line is kept and a replay steps over it. Not this part's door.
5. **A look for ruling 16** (it is a thing on the screen; no suite stands for a designer's eye): the tabs off (View
   > `Tabbed interface` unticked), File > `Open in new window` (Alt-O) on a second sheet, `\` three times with the
   pointer over that window, then Edit > `Select all` in THAT window's bar: its own objects are selected, the main
   window's are not. On the code before, the main window's objects are selected. Tried by my probe with real keys
   and real clicks on a private Xvfb (the second window made by a script), not in the user's form.
6. **The compare entry's tick is not carried by the log** (as before the part; the Limit says so). If it is to be
   carried without the bar entry's command, the rule would be "the setting's line alone" for an entry of (iii)
   whose own command wrote no line: not built, the ruling says nothing there.
7. **`tests/headless/test_wave_viewer.tcl` was not run**: its row KM14 names issue 1720 for the date of a rule
   about keys and the pointer, not for a window's bar. Say if it belongs to "the suites of issue 1720".

## About my own runs (this pass)

- **Time**: started 11:22:39; the rows, the door, the name in `xinit.c`, the probes, the papers' first text and
  the queue were written by 11:46; the driver's HOLD stood from 11:14:24 until about 12:21 and the runner waited at
  the guard ONCE, 2520 s (42 minutes, 11:40 to 12:22; `l1/q/waits.log`); meanwhile I wrote and then only waited.
  The starts ran 12:22:06 to 12:45:07; this section was filled at 12:47. 84 minutes by the clock, 42 of them the
  wait at the guard: about 42 minutes of own work.
- **How the starts were made**: ONE runner (`l1/q.sh`, a background task of the harness) took 36 job files one
  after the other: `sh /home/analog/gbs15/R15/ok_to_run.sh` first, then `nice -n 15 ionice -c 3` with
  `TMPDIR=/home/analog/t15/s2`; each job one launcher of mine (`arms.sh` with `tests/headless/run_suites.sh`;
  `l1/go.sh` with `tests/headless/gated_xschem.sh` under `timeout 400`, or 900 for the suite run by itself), which
  asks the guard again and starts with `env -u DISPLAY -u WAYLAND_DISPLAY AUDIT_DISPLAY=private AUDIT_WM=openbox`;
  the working folder of every probe's xschem is my scratch `S2/cwd`. The build was a job (`timeout 1800 make -C
  src`, serial, two seconds: `xinit.c` and the link). The three text checkers were jobs too (`timeout 300 tclsh`:
  `info complete` of the files I wrote, the stamp checker, the lists' checker). The runner ended by its own END
  file at 12:45:17. No start ended at its `timeout`; no `BGERROR` and no probe fault in any record.
- No `kill`, no sub-agent, no commit, nothing on the user's screen, no simulator run, no worktree made, no
  permission check refused anything. Beside the runner only readers and writers of text ran: `git` read commands
  (`status`, `diff`, `show HEAD:src/<file>` into my folder), greps, `diff`, `python3` as an editor on the copy's
  files and on my own, `cp` of the copy's binary into my folder, `ln -s`, and waits on the HOLD file's name
  (`sleep` loops under `timeout`).
- **The code before, without a worktree**: `l1/xschem_before` is a copy of the copy's `src/xschem` of 07:18, taken
  at 11:32 before anything of this pass was written (the same md5 then). `l1/shA`: links to every file of the
  copy's `src/` and ONE real file, `action_registry.tcl` as the repair pass left it. `l1/shB`: the same links and
  three real files from `git show HEAD:` (`action_registry.tcl`, `xschem.tcl`, `startup_quiz_bank.tcl`): the Tcl of
  `1cdfb8885`. `l1/shM`: the links and `action_registry.tcl` of this pass with two lines changed. Each was given
  as `XSCHEM_SHAREDIR`. Nothing of `/home/analog/g15l`, `/home/analog/g15base` or another copy was run or written.
  The closing read's folder `/home/analog/gbs15/R15/S2v/r2/` was read only (`c_cmp.tcl`, `c_f9.tcl`, two records).
- `/tmp/Xschem.log*`: listed only; the newest is of 17 December 12:11:44, before my first start (12:22:06), and it
  is the same after my last: no start of mine wrote there. No folder `/tmp/xschem_emergencysave_*` was listed or
  removed. Autosave files (`*~.sch`, `*~.sym`) in the copy outside the suites' scratch: 0 at the end; the suites'
  scratch `tests/headless/.scratch` is empty; no sheet of the tree saved; no untitled sheet in the copy's root or
  in `S2/cwd`.
- My TMPDIR `/home/analog/t15/s2` is empty at the end (the launchers removed their own throwaway homes; nothing
  was left for me to remove). No process of mine is alive (asked of `ps` by my folders' names). `l1/` holds 4.9 MB
  (the kept binary 2.1 MB, three share folders of links, the outputs).
- I wrote only in `/home/analog/g15s`, `/home/analog/gbs15/R15/S2/` and `/home/analog/t15/s2`.

`git status --short` of the copy at the end: thirteen lines, the twelve of the repair pass and ` M src/xinit.c`
(twelve files changed, `tests/headless/test_key_setting_value_in_log_2327.tcl` untracked). In this pass the changed
files are `src/action_registry.tcl`, `src/xinit.c`, the suite, the issue file, `doc/claude/specs/action_logging.md`,
`doc/claude/TEST_LESSONS.md` and this receipt.
