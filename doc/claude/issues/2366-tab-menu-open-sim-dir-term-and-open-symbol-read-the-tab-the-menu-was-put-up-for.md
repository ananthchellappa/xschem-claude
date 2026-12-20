# 2366 — A tab's menu: `Open sim. dir. term.` and `Open symbol` / `Open schematic` read the tab the menu was put up for

**STAMP:** `v1 claim=fixed tree=ad64bbb83 stamped=2026-12-20 fix=taken open=2`

Two entries of the menu a right click on a tab puts up read the tab in FRONT in the place of
the tab the menu was put up for. Now both read their own tab. Suite:
`tests/headless/test_tab_menu_reads_its_own_tab_2366.tcl` (registered, both lists).

## What a designer did and saw

Two tabs, each with a netlist folder of its own (Simulation > `Set netlist Dir`); the first
in front; a right click on the second tab.

| entry | setting | it read | now |
|---|---|---|---|
| `Open sim. dir. term.` | any | the netlist folder of the tab in front: the terminal came up in another sheet's folder | the folder of its own tab |
| `Open symbol` / `Open schematic` | `search_schematic` 0 | its own tab's file | the same |
| `Open symbol` / `Open schematic` | `search_schematic` 1 | the cell of the tab in front: that cell's other view was offered and opened | the cell of its own tab |

The other entries of the menu read their own tab already (`Copy filename`, `Open directory`,
`Open circuit dir. term.` by the tab's file; `Edit netlist`, `Save`, `Close tab` by a look at
the tab).

## Why

`tab_context_menu` looks at its tab (`xschem new_schematic switch <tab> {} 0`, a read, the
way back) to learn the tab's kind. After the way back it asked the cell's name (`xschem get
current_name`) where `search_schematic` is 1, which is the front tab's by then. And
`tab_ctx_cmd` took the folder of `Open sim. dir. term.` from the variable `netlist_dir`,
which every window keeps for itself and which holds the front tab's whenever the menu is up.

## What is built (`src/xschem.tcl`)

- `tab_context_menu` reads the cell's name and the netlist folder DURING the look it makes
  anyway, and only where the look was made (the place that is current then is the tab's).
  No second look, no timer, and no line in the session log comes of it.
- With `search_schematic` at 1 the other view is found from that name. Where the look was
  not made it is found from the tab's own file, as with the setting at 0.
- The folder is handed to the entry as a second word (`tab_ctx_cmd <tab> {simterm
  <folder>}`), and the `simterm` arm of `tab_ctx_cmd` uses the folder it is handed. A bare
  `simterm` reads the variable as before.
- Where the look was not made the entry is handed a third word (`unread`) and the arm says
  its sentence and opens nothing; and before the terminal is started the arm asks whether
  the folder is there (one check), and says one sentence where it is not
  (`tab_simterm_say`). Neither writes a line in the session log, as the entry writes none.

## Limits

- **Where the look cannot be made.** A window that is busy does not change its tab, so the
  menu of a tab that is not in front cannot read that tab. A designer meets it with the Edit
  form of a TEXT up (the text selected, `q`: the form holds no grab, the tab bar stays live)
  and right after the canvas's own right-click menu; a move in hand, a wire begun, and the
  Edit form of a device are not busy in this sense, and the look is made. There `Open sim.
  dir. term.` opens nothing and says one sentence (`tab_simterm_say`: "Close the form that
  is open, or finish the command in hand, then pick again"), where it opened a terminal in
  the folder of the tab in FRONT; `Open symbol` / `Open schematic` find the other view from
  the tab's own file; the menu is built for the kind of the tab in front, as before. The tab
  in front needs no look and is as it was.
- **A netlist folder that is not there.** A tab that was never netlisted holds a folder
  nothing has made yet (the default one of a tab made a moment ago). `Open sim. dir. term.`
  says one sentence that names the folder ("Make the netlist of that sheet once, then pick
  again"), starts no terminal anywhere and makes no folder, for a tab that is not in front
  and for the tab in front; Tcl's own error about the working directory came up there, raw,
  and the tab's menu stayed on the screen. One check before the terminal is started; a
  folder that is there and cannot be entered still gives Tcl's error.
- The folder is read when the menu is put up. A folder set between the right click and the
  pick (by a script; a hand cannot while the menu is up) is not seen.
- The setting `search_schematic` itself is read after the way back, as before.

## Rows

`tests/headless/test_tab_menu_reads_its_own_tab_2366.tcl`, each in a fresh xschem with three
tabs and three netlist folders, the terminal's start stood in for, for both settings: the
menu of a tab that is not in front (`Open sim. dir. term.`: the folder asked for, the tab in
front stays; `Open symbol`: the view opened, its line in the log); the menu of the tab in
front (as before); the menu of a tab while a tab that was given a window of its own is the
current place; the menu's other entries on a tab that is not in front (as before); the
look that cannot be made (the window's busy mark out, and the Edit form of a text up: no
terminal, the sentence, the menu gone; the same pick once the window is free; `Open symbol`
for the tab's own cell with `search_schematic` at 1); a netlist folder that is not there,
for a tab not in front and for the tab in front (the sentence, no terminal, nothing raised,
the menu gone, no folder made); a folder whose name holds a space, braces, a `$`, brackets
with a command, and one with a brace that has no partner (the terminal in that folder,
nothing ran); nothing left beside the fixture; the test home and the pointer as the suite
found them.

## Open

1. **Issue 2346's Open 2** asked which tab `Open symbol` follows with `search_schematic` at
   1: built here as `own`. The other way, `leave`, is the text before this issue.
2. **Found beside, not cured.** A tab given a window of its own (`Detach to window`) read,
   once it was current, the netlist folder of the tab that was in front at the detach and
   not the folder set in the tab. Measured in this suite's fixture only; the row sets the
   folder again after the detach.
