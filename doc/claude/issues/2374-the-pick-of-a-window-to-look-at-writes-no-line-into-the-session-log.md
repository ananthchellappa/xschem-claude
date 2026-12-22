# 2374 — The pick of a window to look at writes no line into the session log

**STAMP:** `v1 claim=fixed tree=ecdaa0e20 stamped=2026-12-22 fix=taken open=4`

Eleven entries of the menu bar only bring up a window to look at, and the Library Manager
can come up at the start. Each wrote its opening into the session log. Given again such a
line brought the window up with nobody at it, and where there is no display it ended the
replay for five of them: what was drawn after the window was opened was not drawn. Now the
opening is no line, by any door but a line typed in the Command window. Suite:
`tests/headless/test_window_to_look_at_writes_no_line_2374.tcl` (registered, both lists).

## What a designer did and saw

- Tools > `Calculator`, a look at a result, then a wire. The session log held
  `calc::open` and the wire's line. Given to a fresh xschem by Tools > `Replay action
  log...`, the Calculator came up with nobody at it and the wire was drawn. Given to an
  xschem with no display, the replay ended at `calc::open` and the wire was not drawn.
- The same with a display for all of these, and the same end with no display for the five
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

  (File > `Component browser`, `action_component_browser`, ends too: not built, see Limits.)
- A start with the Library Manager switched on (`launch_library_manager`) began its log
  with `xschem library_manager`: every log of such a session brought the manager up again.
- The key `=` wrote `tclcmd` as the menu's entry did. The Command palette's rows and the
  keys Ctrl-Shift-Q and `/` wrote no line already.

## Why

The menu's wrapper (`::menu_invoke_logged`, `src/action_registry.tcl`) writes the command of
an entry that wrote no line itself, unless the command is of one of its lists (a gesture's
start, issue 2045; the palette and three Help texts, issue 2342; a thing in hand, issue
2373). These eleven were of no list. The engine's `library_manager` arm (`src/scheduler.c`)
wrote its own line for the bare command. The engine's key table writes the script of a row
that runs a Tcl command once it is back (`dispatch_input_action()`, `src/callback.c`).

No later line of a log needs such a window up. What is done IN the window writes its own
lines (a tick of Visible layers, a text evaluated in Execute TCL command, a style set in the
editor, a net sent from the Results window), or is no line at all.

## What is built

1. **One list**, `::menu_pick_shows_window` (`src/action_registry.tcl`): the commands of the
   eleven entries as the menu holds them. Every door reads it; there is no second list.
2. **The menu's entry**: `::menu_pick_begins_gesture` answers 1 for a command of the list,
   so `::menu_invoke_logged` writes no line for it, as for a gesture's start. The sheet's
   right-click menu is no menu of that wrapper: it is a window of buttons whose number the
   engine carries out (`context_menu_action()`), and it holds none of the eleven.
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

- **A TYPED opening given again with no display ends the replay at its line** for the five
  commands marked `ends` above (row `T2-2374` holds it for `calc::open`): the command
  needs a display. With a display it brings the window up, as it did when it was typed.
- **A log written before this change** holds the old lines and reads as it did.
- **The Library Manager's launch that names a cell** keeps its line (read, not driven
  beyond row `AL10b` of `test_action_log_libmgr`): given again it brings the manager up at
  that cell. **In a typed text of two commands that line stands for the whole text**
  (`xschem library_manager {tlib foo} ; xschem wire 0 -500 100 -500` typed in the Command
  window): the log holds `xschem library_manager {tlib foo}` alone, the wire is drawn and is
  in no line, and the log given again has no wire, with a display and with none. The same
  before this issue; not built.
- **File > `Component browser`** keeps its line `action_component_browser`. A symbol taken
  from it and put down was not measured (whether the instance's own line alone makes the
  instance again), so the opening stays. Its keys (Shift-Ins, Ctrl-I) were not driven.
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
  the eleven entries. Given again it raises the Command window.
- **Nothing here brings a window to the front or changes the window in front** from a
  timer, a file event or a job's end.

## Rows

`tests/headless/test_window_to_look_at_writes_no_line_2374.tcl`:
- `N1-2374` to `N3-2374` (every arm): the list answers 1 for each entry's command as its
  menu entry holds it and 0 for a command that acts; the wrapper's switch reads it; what a
  key leaves by the lists.
- With a display: `M1-2374` each of the eleven entries picked: its window comes and no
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
- Rows of other suites that held an old line and were changed: `R2192-L11`
  (`test_given_up_doors_leave_comment_2192`: Properties > `View` under a form writes no
  line), `AL10` and the new `AL10b` (`test_action_log_libmgr`: the bare launch writes none,
  the launch that names a cell writes its line), `X3-2372`
  (`test_what_four_forms_did_reaches_the_log_2372`: the openings of Execute TCL command and
  of Visible layers leave no line), and fourteen rows of `test_put_down_selects_2303` that
  count the lines of a session after the plain key `l` (`G-lform-sel-...` and
  `G-<thing>-then-l-line-esc`, each with `persistent_command` on and off): one line fewer,
  the key's opening; what each replay ends with is as it was.

## Open

1. **File > `Component browser`** (Limits): one measurement decides it.
2. **The Library Manager's launch that names a cell** keeps its line. The other option: no
   line, as for the bare launch (a replay then never brings the manager up).
3. **A typed opening with no display** ends the replay. The other option: a typed line of
   the list is written as a comment (`# form opened:`), as the key `q` writes for its form;
   a replay then never opens the window a person typed for.
4. **The keys the engine carries out itself** write no opening line, measured here with the
   key (they are not rows; nothing of their road was changed): `t`, Ctrl-F and `b` with
   their form left by Cancel, `a` with its question answered no, and Alt-L with its form
   closed leave no line; Ctrl-P, Ctrl-Shift-P and Alt-Shift-L leave none at Escape and the
   instance's own line alone at a click. Not driven: these forms answered (a text put down,
   a search made, a file merged, a symbol made), and the key of File > `Reload`.
