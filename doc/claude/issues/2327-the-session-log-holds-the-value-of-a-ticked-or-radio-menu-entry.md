# 2327 — The session log holds the value of a ticked or radio menu entry, and no line of Tk's own dialogs

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=5`

Item S of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
Three findings of the look `look15_LB` of 15 December 2026 (its F1, F2 and F5), built on the
driver's recommendation, under the user's standing delegation, open for the user on the
decisions page (the page's cards seq 552 and 549; the user answered OK on 12 December on the
card that asked for the look, seq 218, not on the cure). Receipt:
`doc/claude/left_1915_batch/receipts/R15-S-fix.md`.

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
  given again, the view ends on, whatever it was (rows S2327-P1, P2, L13 and L14). The key
  `5`, which has its own code in the engine, and a script that types the bare command switch
  as before and write no line (row S2327-P3; measured before and after the change with a
  real key, the bare command and a log of before the change: no difference). The command
  palette and the toolbar hold no entry for this view (read).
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

Suite: `tests/headless/test_menu_tick_value_in_log_2327.tcl` (registered in both lists).
Tip-of-the-day questions: `log-menu-tick-holds-value`, `log-holds-no-line-of-tks-chooser`.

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
- **Another door to the same setting is not changed: a key that changes a setting of the
  bar writes no line, or a switch.** Pressed as real keys with the pointer over the sheet,
  in a fresh home (the stock keys) and with a copy of the user's settings (the Cadence key
  set): `:` ticks `Flat netlist`, `5` switches `View only Probes`, Ctrl-b `Symbol text`
  (`sym_txt`), Alt-b the next of the three entries of `hide_symbols` (`Show symbol
  details` and the two `Show instance Bounding boxes ...`), `_` `Toggle variable line
  width` (`change_lw`), and each writes nothing in either key set; Alt-x (`Draw crosshair`)
  and Ctrl-$ (`No XCopyArea drawing model`, `draw_window`) write nothing with the stock
  keys, Alt-z (`Draw snap cursor`) nothing with the user's set. The key `A` (`Show netlist
  after netlist command`) writes `xschem toggle_show_netlist`, a switch with no value. The key `y` writes `xschem set enable_stretch 1`, the value. A log of a
  session that pressed `:` and then `Netlist`, given again, leaves the netlist hierarchical.
  Read and not pressed: `h` and `v` during a move (`constr_mv`, no line); the command
  palette's `Toggle tip of the day at startup` (a `#=` comment, no line that a replay carries
  out) and `Toggle show netlist window` (the switch); the toolbar's one button of this kind,
  `ViewToggleColors` (a switch; the colour scheme is no ticked entry); and the bar's own
  command entries View > `Toggle colorscheme` (a switch) and Options > `Half Snap Threshold`
  and `Double Snap Threshold` (the entry's text, worked out again from what the replaying
  xschem has). The `Don't show anymore` box of the Tip of the day window was not driven.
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
