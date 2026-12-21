# 2372 — What four forms did reaches the session log

**STAMP:** `v1 claim=fixed tree=713954f5d stamped=2026-12-21 fix=taken open=6`

The sheet's own property changed through its form, a text evaluated in Tools > `Execute TCL
command`, a search made in Tools > `Search` and a tick in `Visible layers` changed the
session and left no line that makes the change again. Now each writes what it did. Suite:
`tests/headless/test_what_four_forms_did_reaches_the_log_2372.tcl` (registered, both lists).

## What a designer did and saw

| door | what was done | the log held | that log given again |
|---|---|---|---|
| the key `q` with nothing selected: the sheet's own property form | a text put in, OK | nothing | the old property |
| the same form | a wire drawn before it, one undo after it | the wire's line and `xschem undo` | the undo took back the wire: no wire, the old property |
| the same property through the external editor (`xschem edit_vi_prop`) | the text changed in the editor | the property's line alone | the property on a sheet that read unchanged, so a quit asked nothing; one undo after it did not bring the old text back |
| Tools > `Execute TCL command` | a wire's command, `Evaluate` | nothing | no wire |
| Tools > `Search` | `Select`, the token `name`, a value, OK | the entry's command, `property_search` | the form opened and waited; with no display the replay ended there |
| View > Show/Hide > `Visible layers` | a layer ticked off | nothing | the layers the replaying session had |

## Why

* The form writes the sheet's property itself, in `text_line_legacy` (`src/xschem.tcl`), at
  two places: at a change of its `Mode` box, for the kind it showed, and after it is left,
  for the kind it shows. Each place carried out three commands of the engine (`xschem
  push_undo`, `xschem set_modify 1`, `xschem set <kind> <text>`), and none of the three
  writes a line. The engine had a line for the property, written on the external editor's
  road only, and alone: the command it names writes the field and nothing else, so the
  replayed sheet had no mark and no undo point.
* `tclcmd_ok_button` evaluated its text and wrote nothing.
* The OK of `property_search` ran the search with the command that shows a box, and the
  menu's wrapper then wrote the entry's own command.
* A tick's command told the engine and wrote nothing.

## What is built

* **`sheet_prop_write {kind text}`** (`src/xschem.tcl`): both places of `text_line_legacy`
  go through it. It carries the three commands out as before and writes them as lines, in
  the order carried out; the property's line is a list, so a text of several lines stays
  one word. The undo point is a line because the log holds `xschem undo` lines; the mark is
  a line because the engine's command for the property sets no mark. Each write is logged
  where it is made, with the kind it wrote: the `Mode` box needs no comparison.
* **`log_sheet_prop_write()`** (`src/editprop.c`), static: `edit_property()` calls it after
  the six arms of the external editor's road, and it writes the same three lines.
* **`tclcmd_log_begin`, `tclcmd_log_end`** (`src/xschem.tcl`), called by
  `tclcmd_ok_button` around the evaluation. The text is written as the Command window writes
  a typed line: live where it came through, as the comment of a command that failed, whole
  (`log_comment_text`, issue 2371), where it raised, and not at all where a command of the
  text wrote its own line in the engine.
* **`property_search_line {how select token value}`** (`src/xschem.tcl`), called by the OK
  of `property_search` after the search: the engine's command of the same search, the one
  that shows no box (`xschem search regex|exact <select> <token> <value>`), also where
  nothing was found. The entry's wrapper finds a line written and adds none of its own.
* **`select_layers_tick {n}`** (`src/xschem.tcl`), the command of every box of
  `select_layers`: it tells the engine as before and writes the layer's switch with the
  value the tick left (`set enable_layer(<n>) <0|1>`) and `xschem enable_layers`.
* The dialog of `Execute TCL command` and the window of `Visible layers` stay up beside the
  menus. Where a pick of the menu bar waits at its form while one of them writes, that pick
  keeps its own account (`::menu_pick_inside_begin`, `::menu_pick_inside_end`).
* A tip of the day, topic `Session log: forms`. The tip of issue 2369 proves itself by the
  form's call of `sheet_prop_write` now.

## What a log holds meanwhile

The openings' own lines are as they were: `tclcmd` at the pick of `Execute TCL command`,
`select_layers` and `xschem redraw` at the pick of `Visible layers`, and `property_search`
where the Search form was left by Cancel. At a replay with a display the first two open
their window and the replay goes on to the lines after them; the third opens the form and
waits. With no display each of the three ends the replay at that line, before the lines of
what was done in the window are reached. A Search that was answered leaves no such line.

## Limits

* The evaluated text is one line of the log whatever it holds: the result and what it
  printed are not written (the Command window writes both as comments).
* A text that did part of its work before it raised is a comment as a whole (issue 2371's
  limit).
* A search whose command raises (a pattern the engine refuses) leaves no line: the line is
  written after the search. (Read in the code, not driven.)
* The `Match case` box of the Search form is not in the line: the form hands the engine the
  box's value where the engine reads a word, so the search is carried out the same way
  ticked or not, and the line makes that search again. (Read in the code, not driven.)
* A tick writes the switch and the engine's command, not `xschem redraw`: a replay shows
  the layers at its next redraw.
* `xschem set sch<kind>prop` typed by hand writes the property and leaves the sheet
  unmarked, as before.

## Rows

`N1`, `N2` the four writers called by hand where no display is; `N3` their lines, written
by hand, given again with no display (control); `P1` the form, a text of two lines, OK;
`P2` three steps (a wire, the form, one undo); `P3` the `Mode` box moved once with a
changed text, then Cancel; `P4` nothing changed, Cancel, a read-only sheet (control); `P5`
the external editor's road with a stand-in editor; `P6` the kinds of a VHDL and a Verilog
netlist (the other three kinds are read: one map names all six); `P7` another tab in front
at OK (control); `X1`, `X2` an evaluated wire, a text that raises, a command that writes
its own line, two commands; `X3` the openings' lines and a Search that was left (control);
`S1`, `S2` a search that finds a device and one that finds nothing; `L1` three ticks; `R1`
to `R5` the logs given again with a display, `Q1` to `Q5` with none; `Z`, `H`.

Red first on the code before: `N1`, `N2` on every arm; with a display and under `--logdir`
also `P1`, `P2`, `P3`, `P5`, `P6`, `X1`, `X2`, `S1`, `S2`, `L1`, `R1` to `R5`, `Q1` to
`Q5`. The controls were green before and after.

Mutants, each put into the built tree and taken out again: `sheet_prop_write` without its
undo point's line, without its mark's line, without its property's line, with the property
not as a list; the `Mode` box's place and the place after the form each back to the three
bare commands; the engine's helper with the property's line alone, and without the undo
point's line; `tclcmd_log_end` writing nothing, writing a text that raised with the mark
before its first line only, and writing without asking whether the engine wrote; the OK of
the Search form writing nothing, and writing the command that shows a box; a tick without
the switch's line, and without the engine's command. Each turned rows of its own piece red
and no other.

## Open

1. **The openings' lines** (above) are the next pass.
2. **A row cannot see that the engine took a layer's switch over**: no command reads the
   engine's own copy. Rows `R5` and `Q5` read the switch; the mutant without the engine's
   command is caught by the lines (`L1`, `N2`), not by a replay.
3. **The result and the printed text of an evaluated command** as comments, as the Command
   window writes them: two more calls in `tclcmd_log_end`, and rows.
4. **The `Match case` box does nothing** (Limits). The cure is the box's value mapped to
   the engine's word in the form's OK, and then that word in the line.
5. **A sheet file with no object opens the form on `Symbol[K]`** (seen in a probe; not
   followed).
6. **`xschem set sch<kind>prop` by hand leaves the sheet unmarked** (Limits). The cure is in
   the engine's six arms and reaches three other callers.
