# 2372 — What four forms did reaches the session log

**STAMP:** `v1 claim=fixed tree=41075414a stamped=2026-12-21 fix=taken open=5`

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
  where it is made, with the kind it wrote: the `Mode` box needs no comparison. Where the
  form was called by a typed text of several commands (a wire's command, then `xschem
  edit_prop`), it first writes the commands typed before the form live, by the rule that
  places a door in a typed line (`door_typed_first`): the form's lines alone left the wire
  in no line, and the log given again lacked it (Limits for what it does not reach).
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
    command typed after such a door is its own line where it has a line of the engine (a
    setting; a command with none is in the Limits). Two doors differ inside a text of
    several commands, through the dialog as through the Command window: `xschem reload`
    answered No makes the WHOLE text one declined comment, with the commands of the text
    that were carried out (that comment is one line whatever the text's line ends: a
    carriage return in the text is a blank in it, and a final odd run of backslashes gets
    its blank, `typed_outcome_line`; and where a door or a form of the same text is given
    up after it, the commands before that door are one declined comment and the door's
    comment follows: `door_typed_first` reads who made the note,
    `typed_question_given_up_before`;
    they were written live there, and the log given again reloaded over the work), and
    `xschem descend -inst` that did not go down stays a live
    line as a second command (Limits). Before, the text was written live: a
    replay is asked nothing and carried the door out. The door of a log given again, typed
    there as one command, leaves the door's own line with the record of the log it read, as
    it does typed in the Command window (the text named the file alone before).
  - **A form of the text is not the Command window's.** The wrapper's answer says that the
    press came through the dialog, and the writers of the forms go on for it
    (`typed_in_command_window`; `input_line_logs`, `set_ev_precision_logs`,
    `set_netlist_dir_logs`, `color_dim_logs`, `form_left_tells`, `compare_schematics_ask`). A
    form that was answered writes its own line with the value, and a replay sets the value
    and asks nothing; a form that was left is the comment of a door that did nothing, where
    the text is that one command. The text was never a line of the log: what it did is, and
    the text itself is written only where nothing else was.
  - **The same for what an ASE-L dialog was answered with** (`ase::ui::answer_logged`,
    `src/ase_window.tcl`: the load of a state, a state kept, a results save, the
    annotation's time). Where the answer comes in the text's own call, the answer's line is
    written as with no wrapper and the text is no line: given again the text would ask or
    save once more, where the answer's line only reads what was answered.
  - **A door of ASE-L reads the text as its typed line**, as every door does:
    `ase::ui::run_entry_logged` writes a text of the dialog that is the door's name alone,
    evaluated inside the run key's work, under the name that starts nothing, as it writes
    the same line typed in the Command window.
  - **A text that came through and ends in a backslash** is written without it (the field's
    text ends in a line end, so the line was continued onto nothing): with it, the line
    took the next line of the log as its words. A blank or a tab right after such a
    backslash is escaped, the last character of the command's last word: it is written with
    its backslash (`tclcmd_cut_right`). The cut at the text's ends took it before, and a
    replay set `abc` where the session had set `abc` and a blank.
  - **One press at a time across the two typed doors.** A line of the Command window that
    waits at a form which holds no grab (the Search form) leaves the dialog free, and the
    other way round. `Evaluate` pressed meanwhile cleared the notes of the line that waited:
    a `xschem reload` answered No went into the log live and a replay reloaded over the
    work; and what the line had done before its form (a wire) stood in no line. Now
    `tclcmd_ok_button` refuses `Evaluate` while a line of the Command window is under way,
    and `ciw_exec` (`src/ciw.tcl`) refuses a line while a text of the dialog is under way.
    Each says one sentence where that door says its refusals (the dialog's result pane, the
    Command window's pane): what is under way, and to let it end, or to answer or close the
    form it waits at, and then to press, or enter, again (the sentence holds with a form up
    and with none). Nothing is evaluated or written, the refused text stays
    where it was typed, and the notes of the door that waits stay as they are. A pick of the
    menu bar inside such a wait goes on and keeps its own account, as before.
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

The openings' own lines were as they had been: `tclcmd` at the pick of `Execute TCL command`,
`select_layers` and `xschem redraw` at the pick of `Visible layers`. At a replay with a
display the two opened their window and the replay went on to the lines after them; with no
display each ended the replay at that line, before the lines of what was done in the window
were reached. **Since issue 2374 the two picks write no line** (row `X3`): the log holds
what was done in the window alone, and a replay with no display reaches it. A Search that was left by Cancel wrote `property_search`, which opened the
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
  session and a replay ends without it (row `X4` holds it as it is). The same beside a
  FORM's own line: a form answered inside a text of several commands through Execute TCL
  command leaves the form's line alone, and a `set` or a wire of the same text is in no
  line. For the two forms whose answer is a line whoever called them, the Search form
  (`property_search`) and the sheet's own property form (`xschem edit_prop` with nothing
  selected), a line typed in the Command window is not written either once the form is
  answered, and THE TWO FORMS DIFFER there, through both typed doors alike:
  - **The sheet's own property form keeps what was typed before it.** The commands before
    it are written live first, then the form's three lines: `sheet_prop_write` calls the
    rule that places a door in a typed line (`door_typed_first`; rows `D14`, `R11`, `Q11`).
    Not where the form's first write is made at a change of its Mode box: that write is
    made inside the form's wait, and the commands before it are in no line (row `D15`).
  - **The Search form answered there writes the search's line alone**: a wire typed before
    it is in no line and a replay lacks it (row `D15`; before this issue the Command window
    wrote the typed line as typed: its replay drew the wire and stood at the form). The
    form makes its search and writes its line inside its own OK, inside the wait of the
    typed text, where `door_press_wrapper` answers nothing on purpose (what is pressed
    inside a wait is another press's); the place would have to be found before the form
    opens and kept until its OK. Not built.
  - **What was typed after either form is in no line** (row `D15` for the sheet's form), as
    after every door that writes its own line.

  The cure for all of these, the text as a comment after the engine's lines, is not built.
* **Two doors inside a text of several commands**, through both typed doors alike:
  `xschem reload` answered No makes the whole text one declined comment, so a mark, a wire
  or a tab switch that the text carried out before it is not replayed (the same where a
  door of the text is given up after it: the commands before that door are one declined
  comment, rows `D9` to `D13`; a door that notes its own question, `xschem clear schematic`
  or `xschem load` left, writes the commands before it live, row `D11`); `xschem descend
  -inst <name>` on a device that is no block, as a second command, stays a live line and a
  replay ends at it. Not built.
  - **Every maker of the note does the same as the reload**: a typed move or copy answered
    "not now", a typed load that is refused, a log given again that is asked for over
    unsaved work and not started. And what the text carries out AFTER the note is in the
    one comment too, `xschem clear schematic` answered Yes among it (the sheet is cleared
    in the session and not at the replay); `xschem load` answered writes its own line.
  - **A wire, then a move or copy answered "not now", then a door that is left**: the wire
    is in the one comment before the door and the replay lacks it. Before the commands
    before a door looked at the note, the wire's line was live there and the replay was as
    the session; it is now what the same text without the door always was. The narrower
    way, live up to the command that made the note, is not built.
  - **A command typed after a door that was given up is its own line only where it has a
    line of the engine** (row `D7`: a setting). A wire typed after `xschem clear schematic`
    that was left is drawn in the session, and the log holds the door's comment and then
    the whole text again as a second declined comment; between two doors that are left the
    wire is in no line. A replay lacks the wire. Not built.
* **A plain `xschem load <file>` is not the same door through the two**: typed in the
  Command window it is the asking load of File > Open (`ciw_interactive_load`), which for
  a file that is open in another tab is given up and is its comment; through Execute TCL
  command it is the plain load, carried out and written as its live line, and over
  unsaved work it asks `save file?` and is its comment where that is left. Each log given
  again ends as its session.
* **A text or a line that never comes back leaves no typed door until it ends.** One that
  waits on something only a typed command can give (a `vwait` on a variable that nothing
  else sets) is under way for good: the dialog and the Command window both refuse, so the
  `set` that would release it cannot be typed in either. Before, the other door took it
  (issue 2267 measured that, and its rows `D6`, `D8`, `C1`, `C2` now hold the refusal).
  The menus, the keys and the command port go on.
* **A pick of the menu bar inside the wait of a typed line or of a text** is carried out
  and writes its line; the line or the text that waited then finds a line written and adds
  none for what it did itself: a wire it drew before its form is in no line (row `E4` holds
  it as it is). It is older than this issue: measured at commit `41075414a`, a line of the
  Command window (a wire, then the Search form) with View > `Zoom Full` picked by real
  clicks inside the wait left the pick's line alone, the form answered or left, and the
  log given again lacked the wire. A pick inside another pick's wait keeps the two accounts apart
  (`::menu_pick_inside_begin`); the same for a typed door that waits is not built.
* **A form of no door called by a line typed in the Command window** (`input_line ...`,
  `color_dim`, the five forms of issue 2373) leaves the typed line as typed, answered or
  left: a replay with a display waits at the form (rows `D3`, `D4` hold it as it is; issue
  2364's table). Two forms are not so when ANSWERED, the Search form and the sheet's own
  property form: their answer's lines stand in the typed line's place, and the Limit above
  on the other commands of a text says what of the typed line each keeps; left, they too
  leave the typed line as typed. The sheet's own property form
  left leaves `xschem edit_prop` live through Execute TCL command as well (no writer tells
  that it was left), and a replay with a display waits at it.
  Through Execute TCL command the form writes what it did (What is built);
  a form left inside a text of several commands leaves the commands before it live (as
  one declined comment where a question of an earlier command of the text was given up,
  row `D10`) and the comment of a door that did nothing (row `E3`). There, a form that the text reaches
  through a proc of its own and that is then left leaves the text as its line: a replay
  with a display waits at the form, and with none it ends at that line.
* **A carriage return inside a property's text**: the property's line holds it as it is,
  and a replay reads it as a line end, so the replayed sheet reads a line feed there (a
  live TYPED line is cured of it, rows `D19` to `D28`: issue 2371's Limits say what is
  left). One text turns by that cure: a wire's command, a carriage return and `xschem
  reload`, then `xschem clear schematic` answered No at `save file?`. Before, the replay
  reloaded first and so asked nothing; now it draws the wire and the clear asks `save
  file?` again at the replay, as the same text with a carriage return and a line feed
  always did (issue 2232's Limits). A
  control-Z inside a text, or in a line of a result, ends a replay at that place, and
  nothing says so (the replay answers that it ran). The cure is the
  replay reading the file itself; not built (it changes how every log is read).
* **One typed text of three commands with two doors given up in it** (`xschem clear
  schematic` left at `save file?`, then a tab's door refused at `Already open`, then a plain
  command, here `set` of a variable; measured at `27e8cbb76` through both typed doors, with a
  blank between the words, so the carriage return's cures do not touch it): the plain command
  is carried out and is in no live line, and the log holds the two doors' comments and then
  the whole text as a third comment; not built.
* **A tab's door refused inside a typed text of several commands, whose own command holds a
  braced file name of two lines** (`xschem load_new_window {<folder>/no`, a line feed,
  `file.sch}`, refused at a full house of 20 tabs; measured at `a4c8feb00` through both
  typed doors, on both arms of `tab_door_in_typed_line`): the comment's second line is live
  and the replay ends there, with nothing reloaded and nothing drawn by it; with a backslash
  and a line end in the braces' place the comment is carried on and the replay is as the
  session; older than the carriage return's cures; not built.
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
`D3` the five forms of issue 2373 called by a text and left by their window (the comment
through Execute TCL command, the typed line through the Command window), `D4` a form of one
value called by a text, answered and left, through both; `R8`, `Q8` the logs of those forms
through Execute TCL command given again: no form comes;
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

The forms of a text (`D3`, `D4`, `R8`, `Q8`) were red, with a display and under `--logdir`,
on the code where the dialog's text was a typed text for the forms' writers too: the text
stayed its line, and given again it brought each form up. Mutants: the wrapper's answer
without the word for the dialog (red: `D3`, `D4`, `R8`, `Q8`); the writer of the form of
one value returning at once for the dialog (`D4`, `R8`, `Q8`); `form_left_tells` returning
at once for the dialog (`D3`, `R8`, `Q8`); the Command window not told apart, so that the
forms' writers go on for it too (`D3`, `D4`). The precision, the netlist folder, the dim
and the compare forms through the dialog: row `D8` (each answered: its own lines with the
value). The two words that `replay_quit_line_under_way` hands on: row `W10` of
`tests/headless/test_session_ending_in_replay_writes_line_2233.tcl` (a text of two
commands whose replay ends xschem at its quit line: the text's two lines are written
first).

One press at a time across the two typed doors: rows `E1` to `E6`, each press a real click
of the pointer or the real key Return in a second xschem, the form that waits being the
Search form with no grab held. `E1` a `xschem reload` answered No and then the Search form
in a line of the Command window, `Evaluate` on an empty field; `E2` a wire and then the
Search form, a command in the field; `E3` the mirror, a line entered in the Command window
while a text of the dialog waits; each beside the same steps with nothing pressed
meanwhile; `E4` what is not refused, as it was (a pick of the menu bar inside either wait,
both doors after the refusals, a click on `Evaluate` under the grab of the form of one
value); `E5`, `E6` the three logs given again with a display and two with none. Red on the
code before: `E1`, `E2`, `E3`, `E5`, `E6` (the reload's line was live and the replay
reloaded over the wire; the wire of the other two was in no line).

Added with them: `N4`, `N5` a text that ends in an escaped blank, with the lines of a
result, of an error and of printed text that end in a backslash (issue 2371), written by
hand and given again on every arm; `X7`, `X8` the same typed in the Command window and
evaluated in the dialog; `R9`, `Q9` those logs given again (each of these red on the code
before); `X6` the dialog writes no line of a result or of an error; `X9` a text whose first
command writes its own line and whose second raises; `D7` a command that writes its own
line, typed after a door that was given up; `Y3` a door behind a tab switch reads the text
of its own evaluation.

Added after those: `D9` a question of an earlier command answered No
and then a door given up in one text (`xschem reload`, then `xschem load` with its question
left; the same after a wire's command), through both typed doors; `D10` the same before the
Search form that is left; `D11` a door that notes its own question writes the commands
before it live (control); `D12`, `D13` those logs given again over an unsaved wire, with a
display and with none: nothing is reloaded; `N6`, `N7` the lines of a result and of an error
with a carriage return (a backslash before it; a command behind a bare one), written by
hand on both branches of the engine's writer and given again, on every arm; `X10`, `R10`,
`Q10` the same typed in the Command window and given again. Red on the code before: `N6`,
`N7` on every arm; with a display and under `--logdir` also `D9`, `D10`, `D12`, `D13`, `X10`,
`R10`, `Q10`; `D11` held before and after. Mutants: the writer of the commands before a door
live again (red: `D9`, `D10`, `D12`, `D13`); the note taken for another command's whoever
made it (`D11`, and rows `R2232-A14`, `R2232-F2` of issue 2232's suite); in the engine's
writer, each built in and built back: no blank before a carriage return, and no prefix
after a bare one (each `N6`, `N7`, by the step written as the log is); the same two in the
branch of the system's encoding (each `N6`, `N7` by the twin step, and `X10`, `R10`, `Q10`:
under the suites' launcher the second xschem's locale is not UTF-8, so its typed lines take
that branch; a UTF-8 locale was not driven).

The sheet's own property form inside a typed text: `D14` a wire's command and then `xschem
edit_prop`, the form answered, through both typed doors: the wire's line, then the form's
three; `R11`, `Q11` those logs given again: the wire is drawn and the property reads the
text; `D15` what the rule does not reach, held as it is: a command typed after the form (in
no line), the Mode box moved inside the form's wait (the wire in no line), the Search form
answered after a wire's command, through both doors (the search's line alone). Red on the
code before, with a display and under `--logdir`: `D14`, `R11`, `Q11`, and `D15` in its first
piece (the lines of the text with a command behind the form lacked the wire); the other
pieces of `D15` held before and after. Mutant: `sheet_prop_write` without its call of the
rule (red: `D14`, `D15`, `R11`, `Q11`).

The comment of a whole typed text whose question was given up: `D16` a wire's command and
`xschem reload` answered No typed with line ends of a carriage return and a line feed, the
reload and a word that holds a carriage return, the reload and a command that ends in a
backslash and answers nothing, through both typed doors: one comment, no carriage return in
it, the blank after the backslash (the dialog drops the backslash); `D17`, `D18` those logs
given again over an unsaved wire, with a display and with none: nothing is reloaded,
nothing that stood after a carriage return runs, the line after the comment runs. Red on
the code before, with a display and under `--logdir`: `D16`, `D17`, `D18`. Mutants: the
carriage return not made a blank; the blank after the backslash out (each red: `D16`,
`D17`, `D18`).

A live typed text with a carriage return that no line feed follows: `D19` a wire's
command, a carriage return and `xschem reload` (one command for Tcl: a wire, no question);
a note, a carriage return and `xschem reload` (a comment for Tcl); the first text typed
after `xschem load` whose chooser is left; through both typed doors: the carriage return is
a blank in the line; two commands with the pair between them stay as typed (control);
`D20`, `D21` those logs given again over an unsaved wire, with a display and with none:
nothing is reloaded, the one command's wire is drawn. Red on the code before, with a
display and under `--logdir`: `D19`, `D20`, `D21`. Mutants: the whole text written as
typed again; the commands typed after a door written as typed again (each red: `D19`,
`D20`, `D21`, by its own texts).

The lines that a door of a typed text writes (`door_typed_first`): `D22` a wire's
command, a carriage return and `xschem reload`, then `xschem clear schematic` with `save
file?` left by Cancel, and the same then `xschem load` with `save file?` answered No and
its chooser left; through both typed doors: the wire's line holds a blank there, then the
door's comment; two commands and the door with the pair between them leave their lines as
they did (control); `D23`, `D24` those logs given again over an unsaved wire, with a
display and with none: nothing is reloaded, the one command's wire is drawn; `D25` the
door's own command with a carriage return inside it (`xschem clear`, a carriage return,
`schematic`), answered Yes on a copy of the fixture: the wire's line, the save's line and
the door's own line, one line each. Red on the code before, with a display and under
`--logdir`: `D22` to `D25`. Mutants: the commands before the door written as typed again
(red: `D22`, `D23`, `D24`); the door's own command kept as typed (red: `D25`).

The comment of a tab's door refused as a later door of a typed text
(`tab_door_in_typed_line`): `D26` in a session of two tabs, `xschem clear schematic` left at
`save file?`, then `xschem load_new_window`, a carriage return and the other tab's sheet
with `Already open` answered No; then one more command, typed by itself; through both typed
doors: the tab door's comment is one line with a blank there;
`D27`, `D28` those logs given again over an unsaved wire, with a display and with none: the
log runs to its last line and the line after the comment runs. Red on the code before, with
a display and under `--logdir`: `D26`, `D27`, `D28`. Mutant: that comment made from the
command as typed again (red: `D26`, `D27`, `D28`).

The answer of an ASE-L dialog in a text's own call: row `D2258-L3` of
`tests/headless/test_ase_kept_state_named_in_log_2258.tcl` (the first save of a launched
session as a text of the dialog, with the session log on: the kept state's line and no line
of the text; given again it reads the state and writes no file). Red on the code before it:
the log held the text, and given again the text wrote the state's file anew. Mutants: the
dialog's text a wrapper for an answer again; the mark put back for the dialog too, so that
the text is written beside the answer's line. Each turns that row red. Row `D2258-L4`
holds the other side: the same save as a line typed in the Command window is written as
typed, with no line of the kept state beside it; the mutant that takes the Command window
for the dialog turns it red.

One row of an existing suite changed with the code it reads: `S4 ciw_exec: -emitted gates`
of `tests/headless/test_selflog_grep_guard.tcl` read the gates in `src/ciw.tcl`; it reads
them in `typed_outcome_line` now, one on each of that writer's arms, and the Command
window's call of that proc.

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

1. (Closed.) **The openings' lines** (above): the Search's is cured by issue 2373; `tclcmd`
   and `select_layers` by issue 2374 (the pick writes no line).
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
