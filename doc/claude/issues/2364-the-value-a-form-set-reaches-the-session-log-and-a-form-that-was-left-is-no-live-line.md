# 2364 — The value a form set reaches the session log, and a form that was left is no live line

**STAMP:** `v1 claim=fixed tree=ad64bbb83 stamped=2026-12-20 fix=taken open=6`

Twelve entries of the menu bar open a small form for one value, a folder or a file. The
session log held the entry's command, the OPENING of the form, with the value in no line: the
log given again stood at the form and asked a person again, and without a display it stopped
there. Now the log holds the value's own line, which sets the same and asks nothing, and a
form that was left leaves the comment of a door that did nothing. Suite:
`tests/headless/test_form_value_in_log_2364.tcl` (registered, both lists).

## What a designer did and saw

Symbol > `Set symbol width`, 77, OK. The log gained

    input_line "Enter Symbol width ($symbol_width)" "set symbol_width" $symbol_width

and nothing else. Given again with a display, the form came up and waited; with none, the
replay ended at that line and the lines after it were not run. The same line was written
where the form was left by Cancel, by Escape or by its window.

The twelve: Symbol > `Set symbol width`; View > `Set snap value`, `Set grid spacing`, `Set
line width`, `Set grid point size`, `Dim colors`; Options > `Crosshair size`, `Replace [ and ]
for buses in SPICE netlist`; Simulation > `Set top level netlist name`, `Set netlist / graph /
annotation precision`, `Set netlist Dir`; Highlight > `Set schematic to compare and compare
with`. Two of them (`Set snap value`, `Set grid spacing`) wrote their value already when
answered, because their command writes its own line; left, they wrote the opening like the
others.

## Why

The wrapper of every menu pick (`::menu_invoke_logged`) writes the entry's command where the
pick wrote no line. A form's OK runs a command that writes none (a Tcl `set`, `xschem
line_width`, `xschem set netlist_name`, `xschem color_dim`), or the answer is taken by the
engine (the folder, the file), so the wrapper found nothing written and wrote the opening.
No form told the wrapper that it was left.

## What is built (`src/xschem.tcl`, one line in `src/action_registry.tcl`, one in `src/actions.csv`)

- **The form of one value** (`input_line`, read by `input_line_logs` once the form is gone).
  Where OK ran the command and the command wrote no line, `<the command> <the value>` is
  written as one line, the value as one list word: exactly what was run (`set symbol_width
  77`). Where the form did nothing (Cancel, Escape, its window, OK on an emptied field) the
  wrapper is told as every door tells it (`door_press_declined`): the entry leaves `#
  declined: <its command>`. Whether the command wrote a line is read off the log's end
  before and after it, not off the wrapper's flag: OK runs inside the form's own wait.
- **The precision** (`set_ev_precision`, `set_ev_precision_logs`). The entry runs the proc
  on the form's answer, so the proc writes `set_ev_precision <n>` where it set a precision
  that was not the one that stood, and tells the wrapper where it set none (the form left,
  a value refused, the form closed by its window, which answers the number it showed).
- **`Dim colors`** (`color_dim`, `color_dim_logs`). The scale dims while it is moved and the
  tick is a variable, so the form's end is told by what it changed: the lines that bring a
  session from the factor, the background's factor and the tick the form met to the three
  it left (`set enable_dim_bg <0|1>`, `xschem color_dim <factor>`); a form that changed
  none of them did nothing.
- **`Set netlist Dir`** (`set_netlist_dir`, `set_netlist_dir_logs`), where the folder was
  asked for: `set local_netlist_dir 0` and `set_netlist_dir 1 <folder>`; with the chooser
  left, the setting's line and the comment.
- **The compare** (`compare_schematics_ask`, the entry's command now; the Command palette's
  row with it). It does what the entry did and writes `xschem compare_schematics <file>`
  with the file the engine compared with, then `set compare_sch 1`; a compare that was
  given up (issue 2343) did nothing and the wrapper is told.
- **An entry picked while a form stands.** The property form, Tools > `Search` and the form
  of `Dim colors` hold no grab, so the menu bar stays live under them. A form of one value
  asked for while a window of its name stands made no second form and said nothing: the
  wrapper wrote the opening, live. Now, where the call carries a command and keeps the log
  itself, `input_line` brings the form that stands to the front and tells the wrapper: the
  entry leaves `# declined: <its command>`. `Dim colors` picked again while its form is up
  took the busy mark and then raised at the window's name, which is taken: an error box,
  the entry's command in the log as a failed line whose second line was live, and the mark
  never given back, so that for the rest of the session a click on the sheet selected
  nothing and no key worked whose act the busy mark holds back (the key q brought no form;
  the keys of the view, f and Ctrl-A, still worked). Now `color_dim` asks for its form BEFORE the mark is taken, brings it to the
  front and tells the wrapper; the form goes on.
  A line typed in the Command window on these two roads is told the same way and is
  written as the comment of a typed line that did nothing (`# declined: <the line>`,
  issue 2253's form), where it was written as typed: no form came for it.
- **A door's comment stays a comment as a whole** (`door_one_command`,
  `door_declined_text`). The log's writer puts a text into the file as it is, and two of
  these entries' commands are more than one line (the precision's carries comment lines):
  the comment is written with the entry's one command, and `door_press_wrapper` finds that
  command where an entry carries comment lines beside it. The Command palette's comment
  (`palette_line`) and the folder's (`set_netlist_dir_logs`) go through the same text.

`::menu_invoke_logged` is not changed.

## Who calls the form, and what each one's log holds

| caller | answered, before | answered, now | left, before | left, now |
|---|---|---|---|---|
| nine entries of the menu bar | the opening (snap and grid: the value's line) | the value's line, once | the opening | `# declined: <command>` |
| a line typed in the Command window | the line as typed | the same | the line as typed | the same |
| the key Alt-minus (the engine opens the form) | nothing | `xschem line_width <value>` | nothing | nothing |
| the Command palette's three rows (`Dim colors`, `Set netlist Dir`, the compare; it holds no row for the nine forms of one value) | nothing | the lines the menu's entry writes | nothing | the comment the menu's entry leaves (`Set netlist Dir`: the setting's line beside it) |
| the form of the dimming amount | its own line | the same | its own comment | the same |
| the engine's callers that pass no command (a graph cursor's place, an object's sequence number, the instance number of a way down), the unbound action for the snap | by the code: they read the answer themselves, or their command writes its own line | unchanged | | unchanged |

## Limits

- **Without a display the compare's line stops a replay**: the engine refuses a compare
  there (it draws into the window, issue 1492), and a replay ends at a line that is refused:
  the lines before it are run and their values set, the lines after it are not run.
- A switch to another tab while the form of one value waits is not made by the engine, so
  the value's line is the line of the tab the form was opened for; the arm that says
  `another tab is in front` (issue 2078) writes and tells nothing, as before.
- A value that the form's command does not take is written as it was run where the
  command wrote no line, and is run the same way when given again (by the code; not
  driven).
- **The radio entry `Use netlist directory` writes the setting by two writers**, the same
  value in two spellings. Picked while another of the three is set it leaves `set
  local_netlist_dir 0` (the folder's own account, `set_netlist_dir_logs`), then the
  folder's line or the comment, then `set ::local_netlist_dir 0` (the line every radio of
  the menu bar writes, issue 2327). Both stay; given again they set what the session had
  and ask nothing. The other two radio entries beside it and the engine's callers of the
  form were not driven.
- **A script's own call writes the value's lines too.** `set_ev_precision`,
  `set_netlist_dir`, `compare_schematics_ask`, `input_line` with a command and `color_dim`
  called by a script (no menu pick, no line typed in the Command window) wrote no line and
  now write the lines the menu's entry writes.
- **Where a form's command raises**, the form writes neither the value's line nor the
  comment (`input_line_logs`), and the wrapper's own rule stands as it stood before (by the
  code; no value was found that makes one of the nine commands raise, so it is not driven).
- **`color_dim` typed in the Command window and the menu's entry, one while the other's
  form is up** (driven by real keys and clicks). Two typed lines cannot meet: the Command
  window carries out one line at a time. The menu's form up and the line typed: one
  comment, the form brought to the front, a replay as the session. The typed line's form
  up and the menu's entry picked: the pick's comment is written, and then neither the typed
  line nor the factor the form set is in any line, so a replay leaves the factor where it
  was and says nothing. The cause is older than this issue (the Command window does not
  write a typed line where another line was written while the typed line waited); before
  this issue the failed pick's live line stood in for the typed one. The suite's row drives
  the typed line of a form of one value.
- **An entry of one value picked under a standing form** that passes no command (the
  precision's) or that keeps its own account of the log (View > Dimming amount > `Other...`)
  brings nothing to the front; it leaves its one comment, as before.

## Rows

`tests/headless/test_form_value_in_log_2364.tcl`: each of the twelve answered (the lines
gained, the value) and left three ways (its Cancel, a real key Escape, its window); those
logs given again in a fresh xschem with a display (no form comes, the values are the
session's, the wire after the last line is there) and with none; OK on an emptied field; a
switch to another tab asked for under the form; a line typed in the Command window; the key
Alt-minus; the palette's rule called by hand over an entry's command (X-2364-5; the palette
holds no row for the nine forms of one value); a precision that is refused, its box answered
by its own button; the dimming amount's form; `Dim colors` with its tick; a compare that is
given up; the values' lines written by hand and given again without a display; the test
home and the pointer as the suite found them. The rows L also read that each form was ended
by the road's own act. Rows Y: `Dim colors` picked again while its form is up (the comment,
one form, the mark at 0 and a click that selects after the form is closed); entries of one
value picked under the property form of a wire and under Tools > `Search` (the comment, the
form that stands brought to the front, the one comment of the precision's entry and of the
dimming amount's, the form's line typed in the Command window there); the palette's own rows
of `Dim colors` and `Set netlist Dir`, answered and left (the compare's is row K2327-P3 of
`tests/headless/test_key_setting_value_in_log_2327.tcl`); the radio entry `Use netlist
directory`, answered and left; `Dim colors` with the tick alone, and with both factors
moved apart.
Changed: row L1 of `tests/headless/test_compare_with_no_file_gives_up_2343.tcl` held the
entry's command as the line a given-up compare leaves; it holds the comment now. Row
K2327-P3 held that the palette's row of the compare gains no line; it holds the compare's
own two lines now.

## Open

1. **The compare's line where no display is.** Built: `xschem compare_schematics <file>`,
   what was run; it is refused without a display and the replay stops there. The other way:
   `xschem set sch_to_compare <file>` and the tick, which a replay passes everywhere and
   which makes the compare at the next redraw.
2. **A form that set what stood.** OK on an emptied field, a precision that is the one that
   stood, `Dim colors` closed with nothing moved: counted as a door that did nothing (the
   comment). The other way: no line at all.
3. **The key.** The key Alt-minus (the engine opens the form) wrote nothing and writes the
   value's line now. The other way: no line, as before.
4. **`Set netlist Dir` left.** The entry is two commands, so its wrapper cannot be told by
   the door's road: the setting's line stays live (the entry did set it) and the comment
   `# declined: set_netlist_dir 1` is written beside it.
5. **Found beside, not cured.** A compare leaves the snap and the grid at their defaults
   (5 and 40 set before it read 10 and 20 after it): the scratch sheet it reads into sets
   them.
6. **The Command palette's three rows.** The palette holds three of the twelve (`Dim
   colors`, `Set netlist Dir`, the compare) and none of the nine forms of one value. They
   wrote no line. Now, answered, they write the result's own lines, the lines the menu's
   entry writes (the factor; the setting and the folder; the compare's file and the tick);
   left, the comment the menu's entry leaves (`# declined: color_dim`; the setting's line
   and `# declined: set_netlist_dir 1`; a compare that is given up, `# declined:
   compare_schematics_ask`). These lines ask nothing when given again. The way not taken:
   no line, as issue 2359's Opens 1 and 2 chose for a row of the palette that brings up a
   form, or that asks and then acts.
