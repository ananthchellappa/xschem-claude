# 2327 — The session log holds the value of a ticked or radio menu entry, and no line of Tk's own dialogs

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-17 fix=taken open=7`

Item S of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
Three findings of the look `look15_LB` of 15 December 2026 (its F1, F2 and F5), built on the
driver's recommendation, under the user's standing delegation, open for the user on the
decisions page (the page's cards seq 552 and 549; the user answered OK on 12 December on the
card that asked for the look, seq 218, not on the cure). Receipt:
`doc/claude/left_1915_batch/receipts/R15-S-fix.md`. The second part, of 17 December 2026 (a
KEY that changes such a setting writes the value too; that page's card "each such key writes
the value, as the menu entry now does"), is the sub-section "A key that changes such a
setting" below and "Part 2" of the receipt.

## What a designer did and saw

1. **A ticked menu entry.** Options > Netlist format / Symbol mode > `Flat netlist` ticked,
   then `Netlist` on the menu bar: the flat netlist is written. That session's log, given
   again in a fresh xschem (Tools > `Replay action log...`, or `replay_action_log_run <file>`
   typed in the Command window), left `Flat netlist` unticked, and the `Netlist` press that
   the replay's own sentence names then wrote the hierarchical netlist: another file than the
   session's, with no word. The log held the entry's command alone,
   `if { $flat_netlist==1 } {xschem set flat_netlist 1} else { xschem set flat_netlist 0}`,
   which reads the tick; the tick itself is made by Tk inside the menu's `invoke`, and no
   line held it. So it was for most ticked and radio entries of the main window's menu bar:
   an entry with no command wrote nothing at all (Options > `Transparent SVG background`,
   Simulation > LVS > `Top level is a .subckt`), an entry whose command reads the setting or
   names neither the setting nor its value wrote that command (`xschem redraw`).
2. **A pick in Tk's own file chooser.** In the chooser of Tools > `Replay action log...` a
   pick in the `Files of type:` menu wrote
   `::tk::dialog::file::SetFilter .__tk_filedialog {{All files (*)} *}` into the session log,
   a pick in the `Directory:` menu `set ::tk::dialog::file::__tk_filedialog(selectPath)
   <folder>`. Given again where no chooser had been up, the first stops the replay (`bad
   window path name ".__tk_filedialog"`), and in a fresh xschem the second does too (`can't
   set "::tk::dialog::file::__tk_filedialog(selectPath)": parent namespace doesn't exist`).

The cause of both is the wrapper that stands in front of every menu's `invoke`
(`::menu_invoke_logged`, `src/action_registry.tcl`, issue 0930): it wrote the picked entry's
`-command` and nothing else, for every menu that is made, Tk's own included.

## What it does now

- **A pick of a ticked or radio entry of a window's menu bar writes the setting's own line**,
  `set ::<the entry's variable> <its value after the pick>` (`::menu_pick_setting` finds the
  variable; the main window, the ASE-L window and the Waveforms window have such a bar).
  Where the entry's line is the menu's copy of its command, the setting's line stands before
  it. `Flat netlist` ticked writes

      set ::flat_netlist 1
      if { $flat_netlist==1 } {xschem set flat_netlist 1} else { xschem set flat_netlist 0}

  and an entry with no command writes the setting's line alone (`set ::transparent_svg 1`).
  A radio entry writes its value (`set ::constr_mv 1`, then `xschem set constr_mv 1`).
- **The value is the one the pick left.** Options > `Undo buffer on Disk` asks a box; with
  the box answered `No` the entry's own proc (`switch_undo`) puts the value back, and the
  line holds the value that stands (`set ::undo_type disk` in an xschem that keeps its undo
  on disk), not the one Tk had set.
- **Where the engine itself wrote the setting with its value during the pick**, there is no
  second line (`::menu_pick_logged_setting`): Options > `Enable stretch` writes
  `xschem set enable_stretch 1` as before, and so do Options > `Enable orthogonal wiring` and
  View > `Dim unselected objects`.
- **Where the pick itself wrote a line while it ran, the setting's line follows that
  line**: the value is read once the pick has ended, so the setting's line cannot stand
  before a line written during the pick. That is so wherever the entry's command or its own
  proc writes a line: a line of the engine that does not hold the value (Options > `Auto
  Join/Trim Wires` ticked writes `xschem trim_wires` and then `set ::autotrim_wires 1`;
  Simulation > LVS > `Set 'lvs_ignore' variable`; Highlight > `Compare schematics` picked
  with something selected writes `xschem unselect_all` and then `set ::compare_sch 1`, row
  B2278-C5 of `test_own_deselect_line_2278`); the line of the entry's own proc (the View >
  `Dimming amount` entries: `selection_dim_percent_set 40`, then `set
  ::selection_dim_percent 40`; in the other two windows ASE-L's Results > `Auto Plot Outputs
  After Simulation` and the Waveforms window's View > `Signal Browser` and Graph > `Grid`);
  and a `#=` comment that the entry's proc says first (Help > `Tip of the day at startup`,
  the Waveforms window's `Case Mode` entries). Each of them, given again, ends as the
  session, in a fresh xschem and in one where the setting stood at the other value (picked
  by script with nothing selected; `Compare schematics` picked WITH a selection was not
  given again).
- **A pick that raises** writes the setting's line (Tk has set the value) and then
  `# failed: <the entry's command>`, as a failed pick wrote before.
- **Highlight > `View only Probes` ends as its tick says.** Its command was the bare
  `xschem only_probes`, which switches the view whatever the tick says: the two lines of a
  pick (`set ::only_probes 1`, then that command), given again in an xschem where the view
  was already on, left it OFF. The engine's command now takes the state (`xschem only_probes
  0|1`: the view is set to that; with no word it switches, as before; a word that is neither
  0 nor 1 switches too, as every word did), and the entry's command gives its tick (`xschem
  only_probes $::only_probes`). A pick writes `set ::only_probes 1` and then that command;
  given again, the view ends on, whatever it was (rows S2327-P1, P2, L13 and L14). A script
  that types the bare command switches as before and writes no line. The key `5`, which has
  its own code in the engine, switches as before and writes the two lines of the entry's
  pick (the keys, below; row S2327-P3). The command palette and the toolbar hold no entry
  for this view (read).
- **A pick made while another entry's form still waits leaves that entry its line.** "A line
  was written" is one flag for the session; a pick made in the menu bar while the form of
  another entry waits with no grab runs inside that entry's pick, and its own line raised
  the flag, so the entry that waited wrote no line when its form ended. A pick that begins
  inside another now notes what the flag said for the pick around it and puts that back at
  its own end (`::menu_pick_inside_begin`, `::menu_pick_inside_end`; `::menu_pick_depth`
  counts the picks under way). Tools > `Search`, File > `Merge` and Properties > `Edit
  Header/License text` picked, Options > `Transparent SVG background` ticked while the form
  waits, the form left by `Cancel`: the log holds the tick's line and then `property_search`,
  `xschem merge` or `update_schematic_header`, once (rows S2327-I1 to I3, and by real clicks
  in the menu bar). The same for a second entry's form opened inside the first's, whichever
  of the two forms is left first, and for a pick inside a pick inside a pick (rows S2327-I4
  to I6); where the pick around it had written its line already, no second one follows (row
  S2327-U5).
- **A pick in a menu of one of Tk's own dialogs writes no line** (`::menu_pick_is_tks`: a
  menu whose path holds `.__tk_`, or a command that begins with `::tk::`, `tk::` or
  `set ::tk::`). What the door did is in the door's own line
  (`replay_action_log_run <file> <bytes> <sum>`, or `# declined: replay_action_log_dialog`
  where the chooser was given up). That comment is now in the log also after a pick in the
  chooser's menus: before, Tk's lines stood there and the door wrote no comment (measured
  with real picks in the user's form, against the look's log of the same steps).
- **A log given again ends with those entries ticked as in the session**, and the netlist
  that `Netlist` writes next is the session's. Measured in the user's form (the start line of
  the bandgap bench, a copy of the user's settings, real pointer clicks and real keys on a
  screen of 1920x1080): `Flat netlist`, `Transparent SVG background` and `Enable stretch`
  picked and `Netlist` pressed; that log given again in a fresh xschem by the door and typed:
  the three settings stand as in the session, and the `Netlist` press writes the same bytes
  as the session's (rows S2327-L9 and S2327-L10 of the suite compare the two files on a
  bench of the suite's own). And by script on the same bench: every ticked entry of the main
  window's menu bar and one entry of each radio group picked once (61 settings; Options >
  `Debug mode` not picked), that log given again in a fresh xschem: all 61 settings end as
  the session's, where 55 ended otherwise before; the tab strip is gone as in the session,
  and no folder chooser comes where the session opened none. The same where a setting
  already stood at the other value before the log was given again (row S2327-L14: a ticked
  entry whose command gives its tick, one whose command reads the setting, a radio entry),
  and for an entry of the ASE-L window's bar and one of the Waveforms window's, picked,
  picked back and given again (rows S2327-W1 and W2).
- **The Command window shows the setting's line**, as it shows every line of the log: one
  line more per pick, and a line where an entry with no command showed none.
- **The Load form's `Recent` menu is not changed** (the look's F5). Driven first, by script:
  the form up, the first file of a recent list picked; the log gains
  `file_dialog_recent_pick <path>` and then the door's own `xschem load {<path>}`. Given
  again in a fresh xschem, by the door and typed in the Command window, the log ends on the
  session's sheet with no form up and no stop (`file_dialog_recent_pick` answers nothing
  where no form is up). Nothing was built there.

### A key that changes such a setting (the second part, 17 December 2026)

A designer pressed `:` with the pointer over the sheet (`Flat netlist` is ticked), then
`Netlist`: the flat netlist. That session's log held no line of the key: given again it left
`Flat netlist` unticked (a replay itself writes no netlist, and says so), and the next
`Netlist` wrote the hierarchical netlist, with no word. So it was for every key that ticks an
entry of the main window's menu bar or moves one of its radio groups, but two (the table
below).

- **Such a key now writes what a pick of the setting's entry writes**: the setting's own
  line with the value the key LEFT, and then the entry's command where the entry has one.
  `:` from unticked writes

      set ::flat_netlist 1
      if { $flat_netlist==1 } {xschem set flat_netlist 1} else { xschem set flat_netlist 0}

  the key `5` writes `set ::only_probes 1` and `xschem only_probes $::only_probes`; Shift-A
  (`Show netlist after netlist command`, an entry with no command) writes `set
  ::netlist_show 1` alone, where it wrote the switch `xschem toggle_show_netlist`. The
  entry's command is what carries the value into the engine when the log is given again
  (the engine keeps its own copy of the probes' view, the symbols' texts and details, the
  line width, the drawing model and the netlist's format). Two doors to one setting write
  the same lines, and the replay of a key is the replay of a pick.
- **A setting of three or six values writes the value it ends on**: Alt-b writes `set
  ::hide_symbols 1`, the next press `set ::hide_symbols 2`, the third `set ::hide_symbols 0`,
  each with the entry's command; Ctrl-Shift-V writes `set ::netlist_type vhdl` and `xschem
  set netlist_type vhdl; xschem redraw`, the command of the format's own entry.
- **One writer, where the setting changes** (`setting_by_hand_logged`: the C function of
  that name in `src/callback.c`, called from the code each key runs, and the proc of that
  name in `src/action_registry.tcl`, which finds the entry in the menu of the window in
  front). It is called by the action, not by the chord: the key that a key file gives
  `view.toggle_show_netlist` or `view.toggle_draw_grid` writes the lines too (the Cadence
  key set gives the grid's action Ctrl-g).
- **The keys, both key sets** (each pressed as a real key with the pointer over the sheet,
  the stock keys in a fresh home and the Cadence key set of `src/cadence_style_rc`):

  | key | the setting, its entry | wrote before | writes now |
  |---|---|---|---|
  | `:` | `flat_netlist`, Options > Netlist format / Symbol mode > `Flat netlist` | nothing | the two lines |
  | `5` | `only_probes`, Highlight > `View only Probes` | nothing | the two lines |
  | Ctrl-b | `sym_txt`, View > Show / Hide > `Symbol text` | nothing | the two lines |
  | Alt-b | `hide_symbols`, Symbol > Show symbols > its three entries | nothing | the two lines |
  | `_` | `change_lw`, View > `Toggle variable line width` | nothing | the two lines |
  | Alt-x (stock keys) | `draw_crosshair`, Options > Crosshair > `Draw crosshair` | nothing | the setting's line (no command) |
  | Alt-z (Cadence key set) | `snap_cursor`, Options > Crosshair > `Draw snap cursor` | nothing | the setting's line (no command) |
  | Ctrl-$ (stock keys) | `draw_window`, Options > `No XCopyArea drawing model` | nothing | the two lines |
  | Ctrl-Shift-V | `netlist_type`, the six entries of the netlist's format | nothing | the two lines |
  | Shift-A | `netlist_show`, Simulation > `Show netlist after netlist command` | the switch | the setting's line (no command) |
  | Ctrl-g (Cadence key set) | `draw_grid`, Options > `Draw grid` | the switch `set draw_grid [expr {!$draw_grid}]; xschem redraw` | the two lines |
  | `y` | `enable_stretch`, Options > `Enable stretch` | `xschem set enable_stretch 1` | the same (the value was there) |
  | Ctrl-Alt-Shift-D | `selection_dim`, View > `Dim unselected objects` | `xschem set selection_dim 1` | the same (the value was there) |
  | Escape in the Info window, its `Dismiss` button, its corner | `show_infowindow`, View > Show / Hide > `Show ERC Info window` | nothing | the two lines, with 0 |

  With the Cadence key set Alt-x and Ctrl-$ are keys of that set's own and change no
  setting of the bar; with the stock keys Alt-z and Ctrl-g change nothing and write
  nothing. The other keys of the table do the same in both key sets.
- **With the drawing area alone on the screen the lines are the same** (View > `Fullscreen`
  a second time, the key `\` twice: the window carries no menu bar, and a designer has only
  the keys there). The entry is found in the window's menu by its name (`.menubar`,
  `<window>.menubar`), which is still there; so it is in a second tab and in a second
  window. Asked for the bar the window carries alone, a key wrote the setting's line and no
  entry's command there: the log given again ticked `VHDL netlist` while the engine stayed
  at SPICE, and `Netlist` wrote the SPICE file under that tick (found by the second
  reading; rows K2327-W1 to W3 and F1 to F4).
- **Beside, older: a second window that came back from the sheet alone carried the MAIN
  window's bar** (the tabs off; `\` three times in the second window). `toggle_fullscreen()`
  in `src/xinit.c` put `.menubar` back for every window, and every menu of the main window's
  bar makes the MAIN window current when it is posted: a pick in the second window's bar was
  then carried out in the main window's sheet (Edit > `Select all` selected the main
  window's objects; a tick ticked the main window's entry; File > `Save` and `Close
  schematic` go the same road, read and not driven), the fault of issue 1720 back through
  this door. The window's own bar, `<window>.menubar`, is put back now (row K2327-W4; the
  control with real keys and real clicks is in the receipt).
- **The command palette is a door of the hand too** (Ctrl-Shift-P, the entry's words,
  Return). These entries of it change a setting that the bar shows: `Toggle show netlist
  window` changed `Show netlist after netlist command` and wrote NO line (the box answered,
  the entry ticked, the log's file as it was); `Toggle wire stretching`, `Dim unselected
  objects` and `Toggle orthogonal wiring` wrote the value by the engine's own line (`xschem
  set enable_stretch 1`, `xschem set selection_dim 1`, `xschem set orthogonal_wiring 1`);
  `Toggle tip of the day at startup` wrote a comment; `Set schematic to compare and compare
  with` ticks Highlight > `Compare schematics` and wrote nothing. Of the thirteen settings
  of the keys' table the palette has an entry for the first three named; the other ten have
  none.
  Now the palette's door notes the settings the menu shows before it runs an entry's
  command, looks at each one the command CHANGED (`settings_by_hand_begin`,
  `settings_by_hand_end` in `src/action_registry.tcl`, called by `palette_run`), and writes
  a line of the bar's entry ONLY WHERE THE SESSION RAN IT:
  - where the bar's entry has no command, the setting's line alone: `Toggle show netlist
    window` writes `set ::netlist_show 1`, and the log given again ticks the entry;
  - where the palette entry's command is the bar entry's command, the same text, what a
    pick of that entry writes (row K2327-P4 holds the case with a row of its own in the
    palette's table);
  - in every other case nothing: the palette's command writes what it wrote. The three
    that write the engine's own line write it, once, and that line carries the value; the
    tip toggle writes its comment; the compare entry wrote nothing until issue 2364
    (Limits).
  The setting is found by what changed: there is no table of the palette's entries. The
  engine's commands are as they were: a script's `xschem toggle_show_netlist` writes no
  line (rows K2327-P1 to P5).
  The door at first wrote the bar entry's command for every setting the palette's command
  had changed. A bar entry's command can do more than carry the value: Highlight > `Compare
  schematics` lets the selection go. After the palette's compare entry, with a selection on
  the sheet, the log held `xschem unselect_all`, which the session never ran, and given
  again it dropped the selection that the session kept (found by the closing read; row
  K2327-P3).
- **The Info window closed by a hand** (Escape in it, its `Dismiss` button, its corner)
  unticks View > Show / Hide > `Show ERC Info window` and wrote no line; the three now run
  one proc (`infowindow_closed_by_hand`), which calls the writer. The entry's command is a
  proc now, `infowindow_follows_tick`, where it was two lines spelled with `wm` in the
  menu: a pick of the entry writes `set ::show_infowindow 1` and `infowindow_follows_tick`,
  and the window does what it did.
- **A menu entry whose command runs a key's action writes the setting's line once**: the
  wrapper of a pick finds the line the action wrote during the pick and adds no second one
  (`::menu_pick_logged_setting`; rows K2327-D1 and D2).
- **The Command window shows the lines** as it shows a pick's: the setting's line and the
  command, where before it showed nothing (or the switch).
- **Given again, the log ends as the session did**, in a fresh xschem and in one where every
  setting already stood at the session's last value (a switch would end on the other one):
  the variable, the entry's mark, and what depends on the setting.

Suites: `tests/headless/test_menu_tick_value_in_log_2327.tcl` and
`tests/headless/test_key_setting_value_in_log_2327.tcl` (the keys, the sheet alone, the
palette), both registered in both lists. Tip-of-the-day questions: `log-menu-tick-holds-value`,
`log-holds-no-line-of-tks-chooser`, `log-setting-key-holds-value`.

## Limits

- **A log written before the change holds no setting's line and replays as it did** (row
  S2327-L11). It also still holds the lines of Tk's chooser, and given again it still stops
  at one (row S2327-L12): the replay does not step over such a line. And it holds the bare
  `xschem only_probes` for a pick of `View only Probes`, which switches: given again where
  the view was already on, it ends off, as it did (row S2327-L11b).
- **Only menus under a window's menu bar.** A ticked or radio entry of another menu writes
  what it wrote: the two option menus of the Descend form (`View`, the iteration), the
  Waveforms window's axis menu (`Linear`, `Log`), a pop-up menu (row S2327-S9). The axis
  menu's line is its own proc's, `wviewer::set_axis_scale <session> <strip> <axis> 0|1`,
  which holds the value: given again it sets the scale (row S2327-W3).
- **The log holds a setting from its pick on.** A setting that the rc file made, or that was
  made before the log began, is not in the log; a replay starts from the settings its own
  xschem has.
- **`Undo buffer on Disk` given again asks its box again** and waits at it, as before: the
  entry's line is `switch_undo`, which asks. With the setting's line before it the box is
  the one of the value the session's pick LEFT: for a pick answered `Yes` that is the
  session's own box; for a pick answered `No` it is the other one. Either log, given again
  with that box answered `Yes`, ends with the session's setting; answered `No`, with the
  other one (measured by script, the box stood in for).
- **Simulation > `Use netlist directory` given again asks again too**: the entry's line is
  `set_netlist_dir 1`, which opens Tk's folder chooser and waits at it, as before, and the
  folder the session chose there is in no line: a replay ends with the folder that is
  answered at its own chooser.
- **Other doors to the same settings, not changed** (the keys and the command palette are
  in "What it does now"): `h` and `v` during a move (`constr_mv`: no line; read, not
  pressed); the toolbar's one button of this kind, `ViewToggleColors` (a switch; the colour
  scheme is no ticked entry); the bar's own command entries View > `Toggle colorscheme` (a
  switch) and Options > `Half Snap Threshold` and `Double Snap Threshold` (the entry's
  text, worked out again from what the replaying xschem has). The `Don't show anymore` box
  of the Tip of the day window was not driven. The key `$` (the pixmap drawing, which no
  entry of the bar shows) writes its switch `xschem toggle_draw_pixmap`, and Shift-O (the
  colour scheme) `xschem toggle_colorscheme`, as before; the palette's `Toggle pixmap
  drawing` and `Toggle colorscheme` change no setting that the bar shows and write what
  they wrote. (Since issue 2359 the palette's `Toggle colorscheme` writes its command, as
  the key and the bar's entry do; `Toggle pixmap drawing`, whose box waits, writes none.)
- **What the palette's door does not write.**
  - **A palette entry whose command is not the bar entry's writes only what its own command
    writes.** `Toggle tip of the day at startup` (`startup_quiz::toggle`; the bar's entry
    runs `startup_quiz::pref_changed`) writes its comment alone: the log given again leaves
    the switch as the replaying xschem has it and saves nothing in that designer's settings
    (a pick of Help > `Tip of the day at startup` writes the setting's line and the entry's
    command; given again they set the switch and save it). `Set schematic to compare and
    compare with` (`xschem compare_schematics; set compare_sch 1`; the bar's `Compare
    schematics` runs `xschem unselect_all`, `xschem redraw`) writes no line: given again,
    `Compare schematics` is not ticked and no schematic to compare with is set, as before
    this part. (20 December 2026, issue 2364: this entry of the palette now writes the
    compare's own two lines, `xschem compare_schematics <file>` and `set compare_sch 1`,
    and given again they set the file and the tick; row K2327-P3 holds it.) `Toggle wire stretching`, `Dim unselected objects` and `Toggle orthogonal
    wiring` are such entries too; their own line is the engine's, which carries the value.
    So is `Set netlist Dir` (`set local_netlist_dir 0; set_netlist_dir 1`, which moves the
    radio group of Simulation > `Use netlist directory`; read, not driven).
    A row that a designer adds to the palette's table falls under the same rule.
  - **A setting that no entry of the bar shows at the value the command left** gets no line
    from the door. `Dimming amount` typed as 35 writes what its own proc writes,
    `selection_dim_percent_set 35`, which carries the value (read from the door's code as it
    is now; before the door was narrowed the closing read drove it, and the setting's line
    followed).
  - **A change made after the palette's command returned is not seen by the door**: an
    entry whose command asks first in a form that does not wait (the command returns while
    the form is up, and the answer changes the setting later), or one that changes the
    setting from a timer, writes what it writes itself and no line from the door. An entry
    whose form waits inside the command is seen (`Toggle show netlist window` with its box):
    the door looks when the command returns, after the answer.
  - **The setting's line comes after the lines the command wrote itself**, where a pick
    writes it first: a line of the command that depends on the new value is given again
    before the value (no entry of the palette that does both is known; the palette's
    table was not gone through for it).
  - Nothing where another window or another sheet is in front after the entry's command
    (an entry that opens, closes or switches: each window has settings of its own, and the
    command has its own line). Nothing where the entry's command gave a log again (`Replay
    action log...` run from the palette: the settings a replay changes are the replayed
    log's, and the door's own line names that log). Nothing for a palette entry run by a
    hand WHILE a log is being given again: the setting changes and no line is written, the
    log is closed to every door then (driven by the closing read). Nothing in a session
    with no session log (row K2327-P5 holds the first two and the last).
- **A key's lines are the entry's, found in the window's menu when the key is pressed.**
  Where no entry can be found at all, the key writes the setting's line alone: a setting
  that no entry shows at the value the key left (the netlist's format where the engine
  says `unknown`), and a session with no display, where no menu is built (no key reaches a
  sheet there). What a replay of such a log leaves, for
  the six settings whose value the engine keeps a copy of (`View only Probes`, `Symbol
  text`, the three entries of the symbols' details, `Toggle variable line width`, `No
  XCopyArea drawing model`, the netlist's format): the entry is ticked as the session left
  it and the program still draws and netlists as it did before the replay; the next
  `Netlist` writes the format the engine holds, not the one the menu shows ticked, and the
  key of that setting seems dead once (its first press puts the engine where the tick
  already is). For the other settings the tick is the whole setting and the replay ends
  right. A window that shows the drawing area alone is NOT such a case (above).
- **A script's call writes what it wrote**: `xschem toggle_show_netlist`, the bare `xschem
  only_probes` and `xschem callback ...` given a key by a script are no hand's doors; the
  first two write no line (rows of `test_toggle_editmode_log` and S2327-P1), the third runs
  the key's code and writes the key's lines.
- **A setting's key pressed while a menu entry's form waits** (Tools > `Search` up with no
  grab, then `:` over the sheet): the key's lines are written, and the entry that waits
  then writes no copy of its command when its form ends, as after any key that writes a
  line (`y`); before, these keys wrote nothing and left the entry its copy (read, not
  driven).
- **A log written before the second part** holds no line of these keys and none of the
  palette's `Toggle show netlist window`, and the switch `xschem toggle_show_netlist` for
  Shift-A: given again it ends as it did (row K2327-R6:
  `Flat netlist` stays unticked and the other netlist is written). For a pick of `Show ERC
  Info window` it holds the entry's older command, spelled with `wm`: given again where no
  display is (`--nogui`) the replay stops at that line, as before (`invalid command name
  "wm"`, measured by a probe); a log written now holds `infowindow_follows_tick` there and
  does not stop.
- **The Info window that goes with the main window** (the main window minimized) is
  withdrawn and unticked as before, with no line.
- **The keys of the Waveforms window and of the ASE-L window** that change a ticked entry
  of those windows' own bars were read, not pressed and not changed: each runs a proc of
  that window's own, which writes its own line. Read: the Waveforms window's Ctrl-B (`Signal
  Browser`) runs `wviewer::browser_toggle {} <session>`, whose line holds the value
  (`wviewer::browser_toggle <0|1> <session>`); its Ctrl-G (`Grid`) runs
  `wviewer::grid_apply`, whose line holds the value where every strip ends on one value
  (`wviewer::grid_toggle <value> <session>`) and is a switch where the strips differ
  (`wviewer::grid_toggle {} <session>`): that one can still end on the other value when it
  is given again.
- **`xschem set <setting> <value>` of a display or session setting, called by a script,
  writes no line**: the engine logs no such setting itself (issue 0066, read); the setting's
  line is the menu's.
- **An entry whose own proc writes the value in its own words gets a second line.** ASE-L's
  Results > `Auto Plot Outputs After Simulation` and the Waveforms window's View > `Signal
  Browser` and Graph > `Grid` write their value in a line of their own proc
  (`ase::ui::set_plot_after_sim <session> 0`), and the setting's line follows it (`set
  ::ase::ui::plotafter(<session>) 0`): the same end, one line more (row S2327-W1 for the
  first). The namespaces of the two windows' variables are there in a fresh xschem (row
  S2327-U4), so the line itself stops no replay. ASE-L's three `Annotate` entries are
  disabled with no result loaded and were not picked.
- **A pick made while a form waits, what is not told apart.** A line that the WAITING
  entry's own form writes from one of its buttons, while a second entry's form waits inside
  it, counts for the second entry: that entry then writes no copy of its command (as
  before), and the first writes its copy at its end beside the line its form wrote (read,
  not driven: no such pair of entries was found). And a pick made in the menu bar while a
  form waits that a KEY or a toolbar button opened is inside no menu pick: its line raises
  the flag, as a pick of an entry with a command did before, and the key's own line is then
  not written (read, not driven). An entry's command that itself picks another entry with
  `<menu> invoke` (none in `src/*.tcl`) would get both entries' lines.
- **A start made after a pick inside a pick** (found where this issue meets issue 2303, by a
  read of the two together; row S2327-I7). The pick inside put the cleared flag back with
  `xschem log_action -reset`, which also tells the engine that a door's command begins
  (issue 2303: a start made inside a door's command has the door's own line and writes none).
  A start made next by a road that is no event of the drawing area (a device selected, File >
  `Merge` and its chooser up, the tick, then the toolbar's `Insert Text` button) was so taken
  for a start of the entry that waits, and that entry's line took the start's line off
  unwritten: the log given again kept the device selected. The flag is now put back with
  `xschem log_action -reset inside`, which begins no door's command (`menu_pick_inside_end`,
  and the same word in `ase::ui::answer_logged`, which puts the flag back in the same way
  after a dialog's answer: read, not driven there). What it costs: after such a tick, File >
  `Merge` with a file chosen writes one line of a start before its own line where it needed
  none; given again that line changes nothing.
- **A tick in the Waveforms window's menu bar while a form of the sheet waits** (Tools >
  `Insert text` up, Graph > `Shared X Axis` picked): the entry's command is refused (`context
  busy`, older than this issue), and the log holds the setting's line and then `# failed:`
  with the command, so the tick stands where nothing was applied. The log given again holds
  the same two facts and ends as the session (the sheet measured; the strips not read). Left.
- Tk's colour dialog and message box make no menu (the look read them); Tk's Motif-style
  chooser was not driven.

## Open (the user's to decide)

1. **The same line for a ticked or radio entry of a menu that is not a window's menu bar**
   (the Descend form's two option menus, the Waveforms window's axis menu). Built: not
   written, as before. The other way: every menu.
2. **An older log that holds a line of Tk's chooser**: the replay could step over such a
   line (the look's second cure for its thing 3). Built: it stops there, as before.
3. **`Undo buffer on Disk` given again waits at its box.** Built: not changed.
4. **The pick's own line and the setting's line, in that order**, wherever the pick itself
   wrote a line while it ran: a line of the engine that does not hold the value (`Auto
   Join/Trim Wires`, Simulation > LVS > `Set 'lvs_ignore' variable`, `Compare schematics`
   with something selected), the line of the entry's own proc (the `Dimming amount`
   entries), or a comment first (`Tip of the day at startup`, the Waveforms window's `Case
   Mode` entries). Built: the setting's line second. The other way: those entries left as
   they were (for the first kind: their value not in the log).
5. **The second line of the three entries of the ASE-L and Waveforms windows** whose own
   proc writes the value in its own words. Built: the setting's line follows. The other
   way: the wrapper is told the shape of those three lines and writes none.
6. **What a key's lines are.** Built: the two lines of a pick of the setting's entry (the
   setting's line, then the entry's command), so that two doors write the same lines. The
   other way: the setting's line and a command of the engine's own (`xschem set sym_txt
   0`), which does not need the menu to be there.
7. **A script's `xschem toggle_show_netlist`.** Built: it writes no line, as before (the
   key's action and the palette's door write the setting; the engine's command does not).
   The other way: the writer in the engine's function behind them, which makes a script's
   call write a line too.
