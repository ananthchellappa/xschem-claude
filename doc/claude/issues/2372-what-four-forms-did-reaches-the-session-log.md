# 2372 — What four forms did reaches the session log

**STAMP:** `v1 claim=fixed tree=713954f5d stamped=2026-12-21 fix=taken open=5`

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
  - **The text is this call's own.** `tclcmd_ok_button` evaluates and hands on a local: the
    global `tclcmd_txt` is one of the settings every window keeps for itself, and after a
    text that brought another tab in front it held the text last evaluated THERE, which the
    log then got in the place of the text that was carried out.
  - **The text is a typed text for the doors.** `door_press_wrapper` answers the Command
    window's wrapper for a press that came through the dialog's evaluation, with the dialog's
    text as the typed line (`door_typed_first` finds a door's place in it); `tclcmd_log_begin`
    clears what `ciw_exec` clears; and the line is written by `typed_outcome_line`, the one
    writer that `ciw_log_outcome` calls too. A door that asked and was given up (`xschem
    clear schematic` left by Cancel, `xschem load` with its form left, `xschem reload`
    answered No, `xschem descend -inst` on a device that is no block) is its comment, and a
    command typed after such a door is its own line. Before, the text was written live: a
    replay is asked nothing and carried the door out. The door of a log given again, typed
    there as one command, leaves the door's own line with the record of the log it read, as
    it does typed in the Command window (the text named the file alone before).
  - **A text that came through and ends in a backslash** is written without it (the field's
    text ends in a line end, so the line was continued onto nothing): with it, the line
    took the next line of the log as its words.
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
`select_layers` and `xschem redraw` at the pick of `Visible layers`. At a replay with a
display the two open their window and the replay goes on to the lines after them; with no
display each ends the replay at that line, before the lines of what was done in the window
are reached. A Search that was left by Cancel wrote `property_search`, which opened the
form again; since issue 2373 it leaves the comment of a door that did nothing. A Search
that was answered leaves no such line.

## Limits

* The evaluated text is one line of the log whatever it holds: the result and what it
  printed are not written (the Command window writes both as comments).
* A text that did part of its work before it raised is a comment as a whole (issue 2371's
  limit).
* **The other commands of a text beside a command that wrote its own line are in no line**,
  through Execute TCL command and the Command window alike: `xschem set cadsnap 20` and a
  plain `set` on two lines leave the engine's line alone, the `set` is carried out in the
  session and a replay ends without it (row `X4` holds it as it is). The cure, the text
  as a comment after the engine's lines, is not built.
* **A form of no door that a text opens and that is then left** (`input_line ...`,
  `color_dim`, the five forms of issue 2373) is a live line through both doors: a replay
  with a display waits at the form (row `D3` holds it as it is). A form that was ANSWERED
  from a typed text keeps the typed text and writes no line of its own, through both doors
  (row `D4`): older for the Command window; through Execute TCL command the form's own line
  (the command with the value) was written before the text became a typed text for the doors.
* **A carriage return inside a property's text**: the property's line holds it as it is,
  and a replay reads it as a line end, so the replayed sheet reads a line feed there. A
  control-Z inside a text ends a replay at that place, and nothing says so. The cure is the
  replay reading the file itself; not built (it changes how every log is read).
* A text evaluated in Execute TCL command while a line of the Command window waits at a
  form clears that line's note of a question given up and of the commands typed after a
  door, as a second line typed in the Command window does. Not driven.
* A search whose command raises (a pattern the engine refuses) leaves no line: the line is
  written after the search. No pattern was found that raises (`x{` does not); not driven.
* The `Match case` box of the Search form is not in the line: the form hands the engine the
  box's value where the engine reads a word, so the search is carried out the same way
  ticked or not, and the line makes that search again. Driven: with the box off the value
  `r1` finds `r1` and not `R1`, as with the box on.
* A sheet with no device opens the property form on `Symbol[K]`, and its three lines name
  the symbol's property (seen twice; older).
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

Added after the first commit of this issue: `Y1`, `Y2` two tabs, a text that brings the
other tab in front after a text evaluated there, and that log given again; `D1`, `D2` five
doors through Execute TCL command, each beside the same line typed in the Command window;
`D3` the five forms of issue 2373 called by a text and left by their window, `D4` a form of
one value called by a text and answered, through both (they hold the Limits as they are);
`D5` a note that an earlier line left is not the text's; `D6` the door of a log given
again, typed as one command, through both;
`W1`, `W2` a text evaluated, and a tick made, while File > `Merge` or Tools > `Search`
waits at its form, the form then left; `S3`, `S4` a Highlight, an Unselect and an exact
search through the form; `X4` a text of two commands, one of which writes its own line
(holds the Limit as it is); `X5` a text that ends in a backslash, raised and come through,
and a carriage return in a text that raised; `L2` what the engine lets an area take of two
rectangles after the ticks; `R5`, `Q5` read that after the replay too; `R6`, `Q6` the
doors' logs given again (no window comes) and `R7`, `Q7` the backslash's and the carriage
return's.

Of these, red on the code before them, with a display and under `--logdir`: `Y1`, `Y2`,
`D1`, `D4`, `D6`, `X5`, `R6`, `R7`, `Q7`. The others held before and after. Mutants, each
put in and taken out again: the global handed to the writer again (red: `Y1`, `Y2`); the
dialog's evaluation unknown to `door_press_wrapper` (`D1`, `D4`, `D6`, `R6`); the notes not
cleared before a text (`D5`); `tclcmd_log_end` writing as it did (`D1`, `R6`);
`door_typed_first` without the dialog's frame (`D1`, `R6`, `Q6`); the helper without its
blank (`R7`, `Q7`, and the rows of issue 2371's suite); a text that came through written
with its backslash (`X5`, `R7`, `Q7`); the helper without the `#` after a carriage return
(`X5`, `R7`, `Q7`, and the rows of issue 2371's suite); the dialog's and the layers'
window's account of a pick that waits taken out (`W1`; `W2`); the search's line with a
fixed choice, and with a fixed kind (`S3`; `S4`); a tick without the line of the engine's
command (`N2`, `L1`, `W2`, `R5`, `Q5`: the replay leaves the engine's copy as it was).

One row of an existing suite changed with the code it reads: `S4 ciw_exec: -emitted gates`
of `tests/headless/test_selflog_grep_guard.tcl` read the gates in `src/ciw.tcl`; it reads
them in `typed_outcome_line` now, and the Command window's call of that proc.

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

1. **The openings' lines** (above): the Search's is cured by issue 2373; `tclcmd` and
   `select_layers` are as they were.
2. (Closed.) **The engine's own copy of a layer's switch is read by the area selection**: `xschem
   select_inside` passes over the shapes of a layer that is off in the engine. Rows `L2`,
   `R5` and `Q5` read it with one rectangle on each of two layers; the mutant of a tick
   without the engine's command is caught by the replay too. (This point said that no
   command reads the copy; that was not so.)
3. **The result and the printed text of an evaluated command** as comments, as the Command
   window writes them: two more calls in `tclcmd_log_end`, and rows.
4. **The `Match case` box does nothing** (Limits). The cure is the box's value mapped to
   the engine's word in the form's OK, and then that word in the line.
5. **A sheet file with no object opens the form on `Symbol[K]`** (seen in a probe; not
   followed).
6. **`xschem set sch<kind>prop` by hand leaves the sheet unmarked** (Limits). The cure is in
   the engine's six arms and reaches three other callers.
