# 2342 — Opening the Command palette by its menu entry writes no line into the session log

**STAMP:** `v1 claim=fixed tree=2f2021efd stamped=2026-12-17 fix=taken open=3`

Item U of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`, the fourth of
four small older things. The choice ("opening the Command palette by its menu entry writes no
line into the session log") is the driver's, taken on the live decisions page under the user's
standing words of 11 December 2026 ("keep following your recommendation on any decision point");
the user can overrule it. Receipt: `doc/claude/left_1915_batch/receipts/R15-U-fix.md`; the sweep
of the menu bar: `/home/analog/gbs15/R15/U/sweep/SWEEP.tsv`. Suite:
`tests/headless/test_palette_menu_entry_writes_no_line_2342.tcl` (registered, both lists).

## What a user did and saw

With the session log on, Help > `Command palette` is picked. The palette comes up, and the log
gains the line `command_palette`: the entry's own command, written by the wrapper every pick of
the menu bar goes through (`::menu_invoke_logged`, issue 0930) because nothing else was written.
Given again, that line brings the palette up with nobody at it; where no display is it stops a
replay (`invalid command name "winfo"`). The palette's key (Ctrl-Shift-P) writes no line.

Every entry of the menu bar was then picked once with the log on, and each line a pick wrote
was given again in a fresh XSCHEM with a display and with none (the file above: the entry, its
command, the line, what the line does given again both ways; the entries that were not picked,
each with its reason). The lines of four entries do exactly what the palette's does (they bring
up a window that is only read or that writes its own lines, leave it up at a replay, and stop a
replay where no display is): Help > `Command palette`, Help > `Help`, Help > `Keys`, Help >
`About XSCHEM`.

## What it does now

The wrapper's one switch for a pick that writes no line (`::menu_pick_begins_gesture`, issue
2045) answers 1 for those four commands: `command_palette` with or without its window, `about`,
and a help text opened read-only (`textwindow <file>.help ro`). Nothing else changed: no special
case in the writer, and the rows of issue 2327's suites are green.

- **The pick brings its window up and writes no line.** Measured with a real pointer: Help >
  `Command palette` picked, the palette up, the keyboard in its field, no line in the log.
- **What is run from the palette leaves the line it left before**: `undo` typed and Return wrote
  `xschem undo`; the redo by its key and `u` after it wrote their lines.
- **That session's log, given again in a fresh XSCHEM**, with a display and with none: no line
  raised, no palette up, the sheet as the session left it.
- **A line typed in the Command window is written as typed**, `command_palette` included.

## Limits

- **An entry run from the palette leaves a line only where the engine writes one itself**
  (`palette_run` writes none of its own). Measured through the palette's own proc: the commands
  `xschem select_all`, `xschem undo`, `xschem netlist -erc` leave their line; `xschem zoom_full`
  and `xschem redraw` (rows of the palette), `xschem unselect_all` and `xschem wire <four
  numbers>` (no rows of it) leave none, where a pick of the menu bar's entry writes its
  command. Of 19 rows of the palette run on 17 December 2026, 6 left no line, 4 of them change the
  selection or the highlight (`Select all connected wires/labels/pins` first), and a session
  that deletes after such a row is given again with fewer things deleted. As before this
  change; not built (Open 2). Since issue 2359 an entry run from the palette writes its
  command where nothing else in the log says what it did and the command did not only begin
  something (that issue's file has the rule and its limits).
- **The other entries whose line brings up a window when given again are as they were** (Open
  1); the file of the sweep names each.
- **Not picked by the sweep**, so not measured: Help > `Show Keybindings` and `Keybindings (from
  table)` (my own filter took them for entries that change the session's keys); the entries
  that end XSCHEM or close a sheet, open a sheet named in the settings, write or delete a file,
  or start another program; ticked and radio entries (their line is the setting's value, issue
  2327); grey entries.
- **The sweep's first pick was File > `New Schematic`**, which cleared the scratch sheet in
  memory: the picks after it ran on an empty sheet with nothing selected.
- **Without a display** the replay was a fresh `--nogui` XSCHEM that was given the lines one by
  one, not the replay door of the Command window.

## Open

1. **The rest of the family**: lines that bring up a window when given again, where the cure is
   not "no line". The entries that ask one value (`input_line ...`: crosshair size, bus
   delimiters, snap, grid spacing, line width, grid point size, symbol width, netlist name,
   precision) write the entry's command with its variable unread, so the value the user typed is
   not in the log and a replay asks again; the forms of settings (`color_dim`, `select_layers`,
   `simconf`, `set_netlist_dir 1`, `reset_colors 1`) likewise; the entries that open a form or a
   chooser on the way to an edit or a load (`action_component_browser`, `xschem merge`,
   `xschem place_text`, `xschem edit_prop`, `xschem view_prop`, `xschem add_symbol_pin`,
   `xschem compare_schematics`, `open_sub_schematic`, `xschem symbol_in_new_window`,
   `action_reload`); the windows to look at whose line does not stop a replay with no display
   (`startup_quiz::show`, `list_running_cmds`, `xschem library_manager`); `xschem grabscreen`.
   Options: the setting's value as issue 2327 writes it for a tick; a comment line as the key
   `q` writes for its form; no line. Not built here. **Since then:** the values and the
   forms of settings by issues 2363, 2364, 2369 and 2372; the forms that were left and the
   picks with a thing in hand by issue 2373; and **the windows to look at by issue 2374**,
   which takes the line off the pick of `xschem view_prop`, `calc::open`, `rdw::open`,
   `list_running_cmds`, `show_bindkeys`, `show_keybindings_help`, `startup_quiz::show`,
   `net_hilight_style_editor`, `tclcmd`, `select_layers`, the bare `xschem
   library_manager`, `action_component_browser`, the two lists of highlighted nets
   (`xschem print_hilight_net 1` and `3`) and three texts of the Simulation menu (the
   changelog of the hierarchy, the last job's data and its errors) (the one list is
   `::menu_pick_shows_window`, read by `::menu_pick_begins_gesture`).
2. **A command run from the palette that the engine does not log leaves no line** (the first
   limit). The other option: the palette writes the command as the menu's wrapper does.
   Built by issue 2359 for the entries that act and are done when their command is back.
3. **The three Help entries beside the palette** got the same switch because they showed the
   same fault. The other option: the palette's entry alone. To change: the first pattern of
   `::menu_pick_begins_gesture`.
