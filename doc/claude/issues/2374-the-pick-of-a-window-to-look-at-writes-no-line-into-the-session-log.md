# 2374 — The pick of a window to look at writes no line into the session log

**STAMP:** `v1 claim=fixed tree=1dd2cb183 stamped=2026-12-22 fix=taken open=3`

Seventeen entries of the menu bar only bring up a window to look at, and the Library Manager
can come up at the start. Each wrote its opening into the session log. Given again such a
line brought the window up with nobody at it, and where there is no display it ended the
replay for six of them: what was drawn after the window was opened was not drawn. Now the
opening is no line, by any door but a line typed in the Command window. Suite:
`tests/headless/test_window_to_look_at_writes_no_line_2374.tcl` (registered, both lists).

## What a designer did and saw

- Tools > `Calculator`, a look at a result, then a wire. The session log held
  `calc::open` and the wire's line. Given to a fresh xschem by Tools > `Replay action
  log...`, the Calculator came up with nobody at it and the wire was drawn. Given to an
  xschem with no display, the replay ended at `calc::open` and the wire was not drawn.
- The same with a display for all of these, and the same end with no display for the six
  marked `ends`:

  | menu entry | the line it wrote | no display |
  |---|---|---|
  | Properties > `View` | `xschem view_prop` | goes on |
  | Tools > `Calculator` | `calc::open` | ends |
  | Tools > `Results Display Window` | `rdw::open` | goes on |
  | Simulation > `List running sub-processes` | `list_running_cmds` | goes on |
  | Help > `Show Keybindings` | `show_bindkeys` | ends |
  | Help > `Keybindings (from table)` | `show_keybindings_help` | goes on |
  | Help > `Tip of the day (quiz)...` | `startup_quiz::show` | goes on |
  | Tools > `Net highlight styles...` | `net_hilight_style_editor` | ends |
  | View > Show/Hide > `Visible layers` | `select_layers`, `xschem redraw` | ends |
  | Tools > `Execute TCL command` | `tclcmd` | ends |
  | Tools > `Library Manager` | `xschem library_manager` | goes on |
  | File > `Component browser` | `action_component_browser` | ends |
  | Symbol > List of nets > `Print list of highlight nets` | `xschem print_hilight_net 1` | goes on |
  | Symbol > List of nets > `Print list of highlight nets, with buses expanded` | `xschem print_hilight_net 3` | goes on |
  | Simulation > `Changelog from current hierarchy` | `viewdata [list_hierarchy]` | goes on |
  | Simulation > `View last job data` | the entry's whole script | goes on |
  | Simulation > `View last job errors` | the entry's whole script | goes on |

- A symbol taken from File > `Component browser` and put down. The log held
  `action_component_browser` and then the instance's line. Given again with a display the
  instance was made and a chooser `Insert symbol` was left up with nobody at it; with no
  display the replay ended at the opening and the instance was NOT made. The chooser's own
  keys (Shift-Ins, Ctrl-I) wrote the instance's line alone, and that log made the instance
  again with a display and with none. The same with the other chooser of that entry
  (`new_file_browser` set, the `File Browser`).
- The key `j` and its menu entry wrote `xschem print_hilight_net 1`; the menu's entry of
  the list with buses expanded wrote `xschem print_hilight_net 3`, its key Alt-Ctrl-J
  nothing. Given again either line left a `View data` window up with a display.
- Simulation > `Changelog from current hierarchy` wrote `viewdata [list_hierarchy]`: given
  again with a display its `View data` window was left up. `View last job data` and `View
  last job errors` wrote their whole script: given again they showed what the replaying
  session's own last job had left, or said that there is none.
- A start with the Library Manager switched on (`launch_library_manager`) began its log
  with `xschem library_manager`: every log of such a session brought the manager up again.
- The key `=` wrote `tclcmd` as the menu's entry did. The Command palette's rows and the
  keys Ctrl-Shift-Q and `/` wrote no line already.

## Why

The menu's wrapper (`::menu_invoke_logged`, `src/action_registry.tcl`) writes the command of
an entry that wrote no line itself, unless the command is of one of its lists (a gesture's
start, issue 2045; the palette and three Help texts, issue 2342; a thing in hand, issue
2373). These seventeen were of no list. The engine's `library_manager` arm (`src/scheduler.c`)
wrote its own line for the bare command, and its `print_hilight_net` arm for every form
of that command, the two lists too. The engine's key table writes the script of a row
that runs a Tcl command once it is back (`dispatch_input_action()`, `src/callback.c`).

No later line of a log needs such a window up. What is done IN the window writes its own
lines (a tick of Visible layers, a text evaluated in Execute TCL command, a style set in the
editor, a net sent from the Results window), or is no line at all.

## What is built

1. **One list**, `::menu_pick_shows_window` (`src/action_registry.tcl`): the commands of the
   seventeen entries as the menu holds them. Every door reads it; there is no second list.
2. **The menu's entry**: `::menu_pick_begins_gesture` answers 1 for a command of the list,
   so `::menu_invoke_logged` writes no line for it, as for a gesture's start. The sheet's
   right-click menu is no menu of that wrapper: it is a window of buttons whose number the
   engine carries out (`context_menu_action()`), and it holds none of the seventeen.
3. **The Command palette's row** reads the same switch (`::palette_line_due`). It wrote no
   line for these before (a new window came while the command ran); now by the list.
4. **The key.** `dispatch_input_action()` asks `::key_line_due` what the key's command
   leaves, by the same lists: nothing for a command of this list (`=`); for a command
   that brings a placing form up or takes a thing in hand (`::menu_pick_places`, issue
   2373) what the menu's entry leaves; the comment of a door that did nothing where a form
   inside the command said that it was left (`form_left_tells`); else the command, as
   before. So the keys `p` (the symbol pin's form) and `l` (the wire label's form) write no
   opening line with their form up, and Shift-B with the header's form left writes `#
   declined: update_schematic_header`, as their menu entries do since issue 2373.
5. **The Library Manager's bare launch** writes no line of its own: the `log_action` of the
   bare arm is gone from the `library_manager` branch (`src/scheduler.c`). The start's
   launch, the menu's entry and a key bound to the command leave none; the form that names
   a cell (`xschem library_manager {lib cell}`) keeps its line. A name that is EMPTY names
   no cell and is the bare launch (`xschem library_manager {}`, reached only by a script of
   the designer's own that hands an empty string): it wrote `xschem library_manager {}` and
   writes no line now (row `L4-2374`); what the launch does with an empty name is what it
   did.
   **A typed text whose first command is the bare launch and whose second does something**
   (`xschem library_manager ; xschem wire 0 -500 100 -500`) is written as typed now. Before,
   the engine's line stood for the whole text: the log held `xschem library_manager` alone,
   the wire was drawn and was in no line, and the log given again drew no wire. Now the log
   given again draws the wire, with a display (the manager comes up) and with none (row
   `C2-2374`).
6. **A line typed in the Command window is written as typed**, for every one of them, and
   given again it does what it did (it brings the window up). That is the rule for every
   typed line, and nothing was changed for it.
7. **File > `Component browser`** is of the list (`action_component_browser`): the menu's
   entry and a key bound to the command write no opening line; the palette's row wrote
   none already. What is taken from the chooser and put down writes the instance's own
   line, as it did, and that line is whole without the opening (rows `B1-2374`,
   `B2-2374`). The entry's other chooser (`new_file_browser` set) is the same command and
   the same list entry; it was measured before the change, not driven by a row.
8. **The two lists of highlighted nets** are of the list (`xschem print_hilight_net 1` and
   `3`), and the engine's `print_hilight_net` arm (`src/scheduler.c`) writes its own line
   only for the forms that make things (0, 2, 4: pins and labels taken in hand; the paste
   that puts them down needs that line before it). So the key `j`, the menu's entries and
   the palette's rows of the two lists leave no line (rows `K3-2374`, `M1-2374`,
   `P1-2374`); Alt-Ctrl-J, the engine's own key, left none already. Typed in the Command
   window the command is written as typed, by that window (row `C1-2374`). The forms that
   make things write what they wrote (row `H1-2374`).
   **A landed row became its opposite.** `test_selflog_output` held "print_hilight_net 1
   (print) self-logs", by the general rule of issue 0061 that every verb of the engine
   writes its line. It now holds that both lists write no line of the engine. The row of
   `test_selflog_grep_guard` for that arm pins the guarded line.
9. **Three texts of the Simulation menu** are of the list: `Changelog from current
   hierarchy` (`viewdata [list_hierarchy]`, row `M1-2374`), `View last job data` and `View
   last job errors` (row `J1-2374`). The last two are scripts of the menu itself, with no
   name of their own: the list takes each by its WHOLE text, its blanks made one, as it
   takes every other member. A command that only begins like one of them and does more
   (an entry of the designer's own made from the stock one, with a second command after it
   or another body) is no member and its pick writes its line (rows `N5-2374`,
   `J2-2374`). The first cut took every command with the script's head, whatever followed:
   such an entry of one's own ran and left no line. The two texts stand in the list a
   second time; row `J1-2374` asks the list with the command as the bar holds it, so a
   change of the menu's script that the list does not follow goes red there. The way not
   taken: two named procs listed by name, which would change what the two entries of the
   menu hold. None has a row in the palette or a key.
10. **The key of the labels with a prefix, Alt-Shift-J**, is carried out through the
   command (`xschem print_hilight_net 2`), as the keys of its two sibling forms are (Ctrl-J,
   Alt-J), so the engine's arm of that command writes the form's line by its one rule
   (`handle_key_press()`, `src/callback.c`; the two gates before it, the nested key and
   the read-only sheet, stand where they stood). Before, the engine called the form itself
   and the key wrote no line of it: the log held the paste of the put-down alone, and given
   again that line put down what the clipboard of the replaying session held (nothing
   where it was empty, a label without its prefix after labels were made by Alt-J, a
   resistor after one was copied). Now the key writes what the menu's entry writes: the
   form's line and the paste; the form's line and `xschem abort_operation 1` where it is
   given up by Escape; the form's line and `xschem undo` where `u` is pressed with the
   labels in hand (it left the comment of a start that is not in the log). What is put
   down, the selection after and what an undo takes back are as they were (rows
   `H2-2374`, `H3-2374`).

## The doors, before and now

| command | menu entry | palette row | key | typed in the Command window |
|---|---|---|---|---|
| `xschem view_prop` | the command -> none | none -> none | Ctrl-Shift-Q: none -> none | as typed -> as typed |
| `calc::open` | the command -> none | none -> none | (no key) | as typed -> as typed |
| `rdw::open` | the command -> none | (no row) | (no key) | as typed -> as typed |
| `list_running_cmds` | the command -> none | none -> none | (no key) | as typed -> as typed |
| `show_bindkeys` | the command -> none | none -> none | `/`: none -> none | as typed -> as typed |
| `show_keybindings_help` | the command -> none | none -> none | (no key) | as typed -> as typed |
| `startup_quiz::show` | the command -> none | none -> none | (no key) | as typed -> as typed |
| `net_hilight_style_editor` | the command -> none | none -> none | (no key) | as typed -> as typed |
| `select_layers`, `xschem redraw` | the command -> none | (no row) | (no key) | as typed -> as typed |
| `tclcmd` | the command -> none | none -> none | `=`: the command -> none | as typed -> as typed |
| `xschem library_manager` | the engine's line -> none | (no row) | (none bound) | as typed -> as typed |
| `action_component_browser` | the command -> none | none -> none | Shift-Ins, Ctrl-I (the engine's own): none -> none | as typed -> as typed |
| `xschem print_hilight_net 1` | the engine's line -> none | the engine's line -> none | `j`: the engine's line -> none | the engine's line -> as typed (the same text) |
| `xschem print_hilight_net 3` | the engine's line -> none | the engine's line -> none | Alt-Ctrl-J (the engine's own): none -> none | the engine's line -> as typed (the same text) |
| `xschem print_hilight_net 2` (a form that makes things: its line stays) | the engine's line -> the same | the engine's line, once -> the same | Alt-Shift-J (the engine's own): none -> the engine's line | the engine's line -> the same |
| `viewdata [list_hierarchy]` | the command -> none | (no row) | (no key) | as typed -> as typed |
| the scripts of `View last job data` and `View last job errors` | the script -> none | (no row) | (no key) | (not typed) |

The toolbar's buttons go through no wrapper and wrote no line before or now.

The keys whose row of the engine's table runs a Tcl command, driven through the engine's
own road of a key (`xschem callback`; rows `K1-2374`, `K2-2374`):

| key | what was done | the line before | the line now |
|---|---|---|---|
| `=` | Execute TCL command comes up | `tclcmd` | none |
| Ctrl-Shift-Q, `/` | the window comes up | none | none |
| Shift-B | the header's form left by Cancel | `update_schematic_header` | `# declined: update_schematic_header` |
| Shift-B | a text put in, OK | the engine's `xschem set header_text {...}` alone | the same |
| `p` | the pin's placing form comes up | `xschem add_symbol_pin` | none |
| `l` | the wire label's placing form comes up | `xschem add_wire_label` | none |

For `p` and `l` the key's command is back with the form up and its line was written then:
a form that is closed afterwards, or a pin put down through it, came after that line (read;
a pin put down through the form was not driven).

How a pick that writes no line sits with the rules of the typed doors and of the picks:

- One press at a time between the two typed doors (issue 2372): the pick of `Execute TCL
  command` only brings the dialog up; the rule is about `Evaluate` and about a line entered,
  which are as they were.
- A pick made while a typed line waits at a form (the wrapper's inner pick): the pick
  writes nothing, and the wrapper hands the outer line's state back as for every pick.
- `::menu_pick_opens_for_mark`, `::menu_pick_holds`, `::menu_pick_ended`: asked only for a
  command of `::menu_pick_places`. No command is of both lists, and the wrapper asks that
  list first.
- `door_typed_first` and the comment of a whole typed text: they are about a typed text. A
  typed opening inside such a text is a command like any other there: live before a door,
  inside the one comment where the text's question was given up.
- The comment of a command that raised: a pick of the list that raises is still written as
  its comment (the wrapper's first arm, before the lists).

## Limits

- **A TYPED opening given again with no display ends the replay at its line** for the six
  commands marked `ends` above (row `T2-2374` holds it for `calc::open`): the command
  needs a display. With a display it brings the window up, as it did when it was typed.
- **A log written before this change** holds the old lines and reads as it did. One that
  holds `action_component_browser` still leaves a chooser up with a display and still ends
  there with none; one that holds the line of a list of highlighted nets still brings the
  `View data` window up with a display.
- **The Library Manager's launch that names a cell** keeps its line (read, not driven
  beyond row `AL10b` of `test_action_log_libmgr`): given again it brings the manager up at
  that cell. **In a typed text of two commands that line stands for the whole text**
  (`xschem library_manager {tlib foo} ; xschem wire 0 -500 100 -500` typed in the Command
  window): the log holds `xschem library_manager {tlib foo}` alone, the wire is drawn and is
  in no line, and the log given again has no wire, with a display and with none. The same
  before this issue; not built.
- **The other chooser of File > `Component browser`** (`new_file_browser` set, the `File
  Browser`) was measured before the change only: the entry wrote the same opening and
  then the instance's line, and the log without the opening made the instance again with
  a display and with none. It is the same command and the same entry of the list; no row
  drives it. What that chooser's own buttons do (`Open`, `Open in new Window / Tab`, `Save
  current window`, `Delete`) writes what it wrote (read, not driven).
- **A typed text whose first command is a form of the highlighted nets that makes things**
  (`xschem print_hilight_net 0`, `2` or `4`, then a second command, typed in the Command
  window in one text) is of the same kind as the launch that names a cell: the engine's
  line of the form stands for the whole text, and the second command is carried out and
  is in no line. The same before this issue; not built.
- **A log of the key Alt-Shift-J written before this change** holds the paste's line
  alone and puts down what the clipboard of the replaying session holds.
- **Entries that show something and stay outside the list**, read against the menu bar,
  the sheet's right-click menu and the palette's rows:
  - Symbol > `Check pin names` (`xschem check_pin_names`) keeps its line. It is a check:
    its report goes to the ERC Info window, which comes up only where the check finds
    something. Given again the line runs the check on the replayed sheet and goes on, with
    a display and with none (measured on a clean sheet).
  - View > Show / Hide > `Show ERC Info window` is a tick: the log holds the setting's
    value (issue 2327), and a replay shows or hides the window as the session had it.
  - Tools > `Show in Signal Browser` and `Launch ASE-L` open a tool's own window and are
    of no list. Picked on a sheet that is under no registered library, nothing comes up:
    the log holds the note that the file is under no registered library and then the
    entry's command, and given again the line says the same, brings nothing up and the
    replay goes on, with a display and with none. On a sheet under a registered library
    the tool's window would open: not measured, because the tool's code holds a question
    to the simulator's executable and no simulator may be started from a probe. Tools >
    `OP Analyzer` was not picked for the same reason.
  - Simulation > `Utile Stimuli Editor (GUI)` and `Configure simulators and tools`
    (`simconf`) bring up a tool one works in, not a window to look at, and keep their
    line. Given again with a display the line brings the window up with nobody at it;
    with NO display the replay ENDS at that line, and what the session did after it is
    not done (measured for both). Not built here.
  - The entries that start a program keep their line too (read, not picked: a program
    would start): Simulation > `Shell [simulation path]` and `Edit Netlist`, Waves >
    `External viewer` and the two entries that send to a viewer.
  - The palette's row of `Visible layers` holds its command with a semicolon, which the
    list does not know; it writes no line all the same (a window came while it ran).
  - The right-click menu holds no such entry: `Insert symbol` is the engine's own start
    of a placement and writes no opening line; `Edit attributes` leaves a comment.
- **Not built, as they were:** a way down or up typed in one text with other commands;
  the opening of ASE-L (`Launch ASE-L`) and of `Configure simulators and tools`; View >
  `Change current layer color` and Symbol > `Make symbol from schematic` when answered;
  Tools > `Grab screen area`. Nothing was driven for them here.
- **The key's rule reaches the keys whose row of the engine's table runs a Tcl command.**
  A key that the engine carries out itself writes what it wrote. The line of a pick that
  ENDED what stood armed (`::menu_pick_ended`, issue 2373) is the menu's and the palette's
  alone: a key press goes through the engine, which ends what is armed in its own way.
  The rule is one for all such rows: beyond the keys of the table above, a row whose
  command meets a door that says it did nothing and writes nothing itself now leaves the
  comment where it left its command, as the palette's row does since issue 2359 (the rule
  was read; no other row was driven).
- **The key that raises the Command window** (`ciw_create`) keeps its line: it is none of
  the entries of the list. Given again it raises the Command window.
- **Nothing here brings a window to the front or changes the window in front** from a
  timer, a file event or a job's end.

## Rows

`tests/headless/test_window_to_look_at_writes_no_line_2374.tcl`:
- `N1-2374` to `N3-2374` (every arm): the list answers 1 for each entry's command as its
  menu entry holds it and 0 for a command that acts; the wrapper's switch reads it; what a
  key leaves by the lists.
- With a display: `M1-2374` each of fifteen entries of the list picked: its window comes and no
  line is written; `C1-2374` the same line typed in the Command window is written as typed;
  `C2-2374` one typed text of the bare launch and a wire is written as typed, and its log
  given again draws the wire, with a display and with none;
  `P1-2374` the palette's row; `K1-2374` the keys Ctrl-Shift-Q, `/` and `=`; `K2-2374`
  Shift-B with the header's form left, `p` and `l`; `F1-2374` a session that picked every
  entry and then typed a wire: the log holds the wire's line alone; `L1-2374` a start that
  opens the Library Manager writes no line; `L4-2374` the launch with an empty name brings
  the manager up and writes no line.
- The logs given again: `R1-2374` the family's log with a display (no window comes, the
  wire is drawn), `Q1-2374` with none; `L2-2374`, `L3-2374` the start's log, with a display
  and with none; `T1-2374`, `T2-2374` a typed opening with a display (the window comes, the
  wire is drawn) and with none (the Limit above).
- The Component browser and the lists of highlighted nets: `N4-2374` (every arm) the forms
  that make things are not of the list, and a key leaves nothing for the browser's command
  and for the two lists; with a display `K3-2374` the key `j` writes no line, Alt-Ctrl-J
  none as before; `H1-2374` the forms that make pins and labels, picked and put down, write
  their line and the paste's; `B1-2374` a symbol taken from the Component browser and put
  down leaves the instance's line alone, the same lines as by Shift-Ins; `B2-2374` that log
  given again makes the instance and brings no chooser up, with a display and with none;
  `J1-2374` Simulation > `View last job data` and `View last job errors`, with a text where
  a job leaves one, bring their `View data` window up and write no line.
- The job entries by their whole text, and the key of the labels with a prefix: `N5-2374`
  (every arm) five commands that begin like a job entry's script and do more are not of the
  list, the wrapper's switch says no gesture and a key leaves the command; with a display
  `J2-2374` an entry of one's own added to the Tools menu, made from the stock script with
  a second command after it and picked by a real click on the bar and on the entry, runs
  and writes its line whole; `H2-2374` Alt-Shift-J with the label put down writes the
  form's line and the paste's, and leaves the sheet the menu's entry of the form leaves;
  `H3-2374` that log given again makes the label with its prefix, with a display and with
  none.
- Rows of other suites that held an old line and were changed: `R2192-L11`
  (`test_given_up_doors_leave_comment_2192`: Properties > `View` under a form writes no
  line), `AL10` and the new `AL10b` (`test_action_log_libmgr`: the bare launch writes none,
  the launch that names a cell writes its line), `X3-2372`
  (`test_what_four_forms_did_reaches_the_log_2372`: the openings of Execute TCL command and
  of Visible layers leave no line), and fourteen rows of `test_put_down_selects_2303` that
  count the lines of a session after the plain key `l` (`G-lform-sel-...` and
  `G-<thing>-then-l-line-esc`, each with `persistent_command` on and off): one line fewer,
  the key's opening; what each replay ends with is as it was. With the lists of highlighted
  nets: the row of `test_selflog_output` for the list (it held that the engine writes the
  line; it holds that the engine writes none for either list), and the row of
  `test_selflog_grep_guard` for the engine's arm (it pins the line under its guard).

## Open

1. **The Library Manager's launch that names a cell** keeps its line. The other option: no
   line, as for the bare launch (a replay then never brings the manager up).
2. **A typed opening with no display** ends the replay. The other option: a typed line of
   the list is written as a comment (`# form opened:`), as the key `q` writes for its form;
   a replay then never opens the window a person typed for.
3. **The keys the engine carries out itself** write no opening line, measured here with the
   key (they are not rows; nothing of their road was changed): `t`, Ctrl-F and `b` with
   their form left by Cancel, `a` with its question answered no, and Alt-L with its form
   closed leave no line; Ctrl-P, Ctrl-Shift-P and Alt-Shift-L leave none at Escape and the
   instance's own line alone at a click. Not driven: these forms answered (a text put down,
   a search made, a file merged, a symbol made), and the key of File > `Reload`.
