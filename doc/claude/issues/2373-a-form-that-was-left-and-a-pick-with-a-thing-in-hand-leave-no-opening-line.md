# 2373 — A form that was left, and a pick that is back with a thing in hand, leave no line that opens the form again

**STAMP:** `v1 claim=fixed tree=41075414a stamped=2026-12-21 fix=taken open=7`

The entries of the menu bar that open a form or begin a placement (the table below names
them) wrote their own command, the OPENING of a form or of a placement, into the session
log, whatever came of it. Given again such a line stood at
the form and waited for a person, left a label on the pointer with nobody at it, or
stopped a replay that had no display. Now a form that was left leaves a comment, and a pick
that is back with a thing in hand leaves no line: what is put down writes its own. Suite:
`tests/headless/test_left_form_and_thing_in_hand_2373.tcl` (registered, both lists).

## What a designer did and saw

| entry | what was done | the log held | that log given again |
|---|---|---|---|
| Properties > `Edit Header/License text` | the form left (Cancel, Escape, its close) | `update_schematic_header` | waits at the form; with no display it stops |
| File > `Reload` | the question answered No, or left | `action_reload` | asks again |
| View > `Change current layer color` | the chooser left | `change_color` | waits at the chooser; stops |
| Tools > `Search` | the form left with no search made | `property_search` | waits at the form; stops |
| Symbol > `Make symbol from schematic` | the form left | `make_symbol_dialog [xschem get schname]` | waits at the form |
| Tools > `Insert text` | a text typed and put down | `xschem place_text`, `xschem abort_operation 1`, the text's line | waits at the text's form |
| Tools > `Insert JPG/PNG/SVG image` | a file chosen, the image put down | `xschem add_image`, `xschem abort_operation 1`, the image's lines | waits at the chooser |
| File > `Merge` | a file chosen, the sheet put down | `xschem merge`, the paste's line | waits at the Merge form |
| Symbol > `Place net wire label`, `Place schematic input port`, `Place schematic output port` | the label put down | `xschem net_label <kind>`, `xschem abort_operation 1`, the label's line | goes on (the first two lines cancel each other) |
| the same three | the label given up, or the log ending there | `xschem net_label <kind>` | a label on the pointer with nobody at it |
| Symbol > `Place symbol pin`, `Add Wire Label` | the form looked at, a pin or a label put down | `xschem add_symbol_pin` or `xschem add_wire_label`, then the line of what was put down | the form stays up with nobody at it |

Each of the last six, left at its form or its chooser, held its opening line alone.

## Why

The wrapper of every menu pick (`::menu_invoke_logged`, `src/action_registry.tcl`) writes
the entry's command where the command wrote no line itself. That is right for a command
that does its work and is done; it is wrong for a command that only asks, or only takes a
thing in hand. Issue 2329 gave the comment of a door that did nothing to the forms of the
ways down, issue 2364 to the forms of one value, issue 2045 the rule that a pick which
only begins a gesture writes no line. The entries of the table had neither.

## What is built

* **A form that was left tells the wrapper of its press** (`form_left_tells`,
  `src/xschem.tcl`). Five procs call it on the arm where they find their form left, once the
  form is gone: `update_schematic_header` (the form's answer code is empty),
  `action_reload` (the question's answer is not Yes, or another sheet came in front while it
  stood), `change_color` (the chooser answered nothing), `property_search` (the form is gone
  and no search was made in this call; also where no form was made because a form of the
  same Tk name stands, which then comes to the front) and `make_symbol_dialog` (the view's
  form answered nothing). The wrapper is told as every door tells it
  (`door_press_declined`) and the entry leaves `# declined: <its command>`. Answered, each
  writes what it wrote: the header's text and Reload the engine's line, Search the search
  that was made (issue 2372), the layer's colour and Make symbol the entry's command.
* **A pick that is back with a thing in hand, or with its placing form up, writes no line**
  (`::menu_pick_places`, `::menu_pick_holds`, `src/action_registry.tcl`). The list holds
  `xschem place_text`, `xschem add_image`, `xschem merge`, `xschem net_label` of every
  kind, `xschem add_symbol_pin` and `xschem add_wire_label`, each bare. Only these are
  measured, where the command is back and has written no line: with a thing in hand (the
  window's state, the selection's bit left out) or with the command's own placing form up
  (`.addpin`, `.addlabel`) the wrapper writes nothing; with nothing in hand and no form
  (the text's form, the chooser or the Merge form was left) it writes the comment of a door
  that did nothing.
* **The start of such a thing is then no line of the log, as a start by its key is none.**
  The wrapper ends the wait for its own line (`xschem log_action -reset inside`), so a line
  that somebody else writes next is not taken for the start's. What follows is the engine's
  own rule for a start with no line (issues 2117, 2193, 2244, 2303): the put-down writes its
  line alone, with no `xschem abort_operation 1` before it; Escape gives the thing up with
  no line; `u` writes its comment; and where the pick let a selection go, the line of that
  (`xschem unselect_all 1 start`) is written before the next line of the log, a comment's
  too.
* **The image's start marks the window** (`start_let_go_note()` in the `add_image` arm of
  xschem(), `src/scheduler.c`), as the text's and the label's starts do: its opening line
  was the only thing that let the selection go at a replay. The image's put-down takes the
  mark off (`log_placed_image()`, `src/callback.c`): its first line lets the selection go.
* **The Command palette's row of such a command leaves what the menu's entry leaves**
  (`::palette_line_due`): nothing where it is back with the thing or the form, the comment
  where it is back with nothing. A row the table marks `nolog` (Insert text, Merge) leaves
  nothing, as before.
* **Beside a separate schematic window a pick that let a selection go keeps its opening
  line.** The engine writes no line of a selection let go while a separate schematic window
  is open (`start_let_go_own()`, `src/save.c`, issue 2303's rule: a log cannot say which of
  two windows a replay stands in). There the opening was the one line that let the selection
  go at a replay: R1 selected, Symbol > `Place net wire label` picked and given up by
  Escape, `xschem delete` typed kept R1 in the session and deleted it when the log was given
  again; the same after the input port, the text's form left and the image's chooser left.
  The wrapper asks the engine ONE read-only question when the command is back, before it
  writes anything (`xschem get start_let_go`, `start_let_go_state()`: 0 no selection was
  let go, 1 one was and the engine writes its line, 2 one was and no line will say so;
  `::menu_pick_let_go`). With 2 the entry's command is written as it was before this issue,
  by the menu's entry and by the palette's row, back with a thing in hand or with nothing
  (a label, the text, the image, Merge with a file taken: the next point says which):
  the log is for that pick what it was. Escape then writes `xschem abort_operation 1`, the
  line of a start that is in the log. With tabs alone the answer is never 2 and nothing
  changes.
* **The command is written for the mark's sake only where, given again, it lets a selection
  go** (`::menu_pick_opens_for_mark`, read by the menu's wrapper and by the palette's line,
  `::palette_line_due`). The engine answers for the window's mark, whoever made it: R1
  selected and a net label by its key given up by Escape leave the mark, and no line since.
  A pick of a label, of the text or of the image after that writes its command: the
  label's opening lets go at a replay what the key's start let go, so the label by the
  menu's entry is then as the session, where the key's start alone is not; the text's and
  the image's stand at their form, a stop that is seen. `xschem add_symbol_pin` and
  `xschem add_wire_label` open their placing form and let nothing go, and `xschem merge`
  lets the selection go only when a file was taken. So the pin's and the wire label's
  command, and Merge back with nothing in hand, are not written for the mark's sake: they
  leave what they leave with no mark, no line while the placing form is up and the comment
  of a door that did nothing for Merge left. Written there, the command only brought its
  form up again when the log was given again (the Merge form, the pin's, the wire label's),
  and the replay then deleted R1 all the same. Merge back with a thing in hand keeps its
  command: without it, Merge answered and given up by Escape and then `xschem delete`
  deleted R1 at a replay with no stop; with it the replay stands at the Merge form.
* **A pick of the list that ended what stood armed or in hand says so**
  (`::menu_pick_hand`, `::menu_pick_ended`, `::menu_pick_ended_line`). A start typed in the
  Command window is a line of the log and stands armed when that line is given again; the
  opening of a pick ended it there, and with no opening the replay kept it armed to its end:
  R1 selected, `xschem move_objects` typed, a net label picked and put down, `xschem
  delete` typed deleted the label in the session and R1 in the replay. The wrapper reads
  what stands armed or in hand before the command (the window's state, the selection's bit
  left out); where a bit of that is down when the command is back it writes one line
  before anything else it leaves: `xschem abort_operation` where the command let a
  selection go (given again it ends what is armed and lets the selection go), `xschem
  abort_operation 1` where it let none go. The wait for a wrapper's line is ended first, so
  the line is not taken for the start's own: the engine's line of the selection let go is
  written before it, and Escape or `u` on the thing in hand writes no line for it. Three
  forms of this line were measured before one was built; the other two are not built. The
  palette's row does the same (`::palette_line`).
* **`property_search` typed while a form of that Tk name stands** brings no Search form, and
  the typed line is now the comment of a line for which no form came: that arm of
  `property_search` tells `door_press_declined` itself. Written live it brought the Search
  form up at a replay.
* A tip of the day, topic `Session log: forms`.

## Limits

* **A line typed in the Command window is written as typed**, also where its form was left
  or a thing came in hand: every command the list answers for is typed in a row.
* **The keys of these doors write what they wrote.** Read, not driven: the keys that the
  engine carries out itself write no line at the start (`t`, Ctrl-F, the three net labels'
  keys, the keys of Merge, Reload and Make symbol where they have one); the keys whose row
  of the engine's table runs a Tcl command wrote that command after it was back
  (`dispatch_input_action()`): Shift-B `update_schematic_header`, `p` `xschem
  add_symbol_pin`, `l` `xschem add_wire_label`, live, also where the form was left.
  **Cured by issue 2374** for these three (driven there with the keys, row `K2-2374`): the
  engine asks `::key_line_due` what the key leaves, by the lists the menu's wrapper reads:
  Shift-B with the header's form left leaves `# declined: update_schematic_header`, `p`
  and `l` with their placing form up leave no line. The keys that the engine carries out
  itself were driven there too (issue 2374, Open 4): `t`, Ctrl-F, `a`, `b`, Alt-L and the
  three net labels' keys write no opening line; the key of Reload was not pressed.
* **The toolbar's buttons** go through no wrapper and write no line of their own.
* **An answered form with nothing changed**: the header's form closed by OK on the text as
  it stood writes no line of the engine, and the entry's command is written live, as before.
  The same with another tab in front at OK.
* **The layer's colour and Make symbol, answered**, keep the entry's command: the colour is
  kept in the user's colours file and in no line, and a line that makes a symbol file again
  would write a file with nobody asked.
* **Tools > `Grab screen area` keeps its line.** Its pick is back with the band armed, and
  what ends a grab was not measured.
* **Beside a separate schematic window the opening line is back where the pick let a
  selection go**, and a replay does there what it did before this issue: a label's opening
  takes the label in hand and the next line ends it (the session's sheet and selection);
  the text's and the image's opening stand at their form, and Merge's at the Merge form
  where a file was taken, also where the session answered the form and put the thing down:
  a stop that is seen. The opening lets the selection go
  in whichever window the replay stands. Not reached there: a start by its KEY (issue
  2303's own open point), and the pin's and the wire label's form, whose start comes with
  the name typed, after the wrapper is gone. After a start by its key that was given up,
  Merge left and the pin's or the wire label's form leave no opening (What is built): the
  replay brings no form and acts on the selection that the key's start let go, as after
  that start alone.
* **The palette's rows that write no line of their own leave nothing beside a separate
  schematic window either** (the rows the table marks `nolog`: Insert text, Merge). R1
  selected, the palette's `Insert text` with its form left, or the palette's `Merge`
  answered and given up by Escape, then `xschem delete`: the session keeps R1, the log
  holds no line of the row, and given again it deletes R1. Older than this issue (Insert
  text's row measured at the head before it; Merge's row, marked the same way, in this
  issue's own states); the menu's entries of the two write their command there.
* **A stretch by its key that a pick ended** (a device selected, Ctrl-M, then Tools >
  `Insert text` picked and its form left): the device stands moved with no line and no undo
  step. Older than this issue and not its matter: the same before it.
* **A start that a pick ended is told only where the window's state shows it.** Not told: a
  typed move after its click, then a label (the move's bit stays up under the label in
  hand); a pick that only begins another gesture after a typed start (Tools > `Insert
  wire` after `xschem move_objects` typed: no line of the pick, and the replay ends with
  the typed move still armed, the sheet equal); the pin's or the wire label's form after a
  typed start (the form's own start comes with the name typed, after the wrapper is gone,
  and ends the typed move with no line: the replay keeps the move armed, and after a pin
  given up and `xschem delete` it deletes the device that the session kept; with tabs and
  beside a separate window, by the menu's entry and by the palette's row); the same starts
  ended by a KEY. The engine alone knows that a start which has a line was ended.
* **A result comment can stand with no line of its own**: a line typed in the Command window
  that waits at its form, while another pick writes a line or a comment meanwhile, is not
  written when its form is left (the Command window's older rule for a line written inside
  its wait), and its `#=` comment stands alone. Comments only; a replay does nothing.
* **With something else in hand that the command did not end** (a wire being drawn while
  File > `Merge` is picked and its form left) the pick writes nothing, not the comment. Not so
  beside a separate schematic window where an earlier start by its key had let a selection go
  with no line: what is armed there reads as a thing in hand, `xschem merge` is written for that
  mark's sake, and the log given again brings the Merge form (measured; a typed start does not
  reach it, because its line ends the mark).
* **What is in hand is read in the window that is in front when the command is back.**

## Rows

`N1` the list; `N2`, `N3` the menu's wrapper given a stand-in menu where no display is;
`N4` the engine's answer about a selection let go, in one window.
`C1`, `C2`, `C3` the five forms left by Cancel, by the window's close and by the real key
Escape (the last also the text's form, the image's chooser and the Merge form); `C4`
answered; `C5` picked while the Search form stands; `C6` `property_search` typed while the
header's form stands. `D1` to `D5` a text, an image, a merged
sheet and a label of three kinds, answered and put down, and left; `D6` a label given up by
Escape, also with a selection let go; `D7` the wait for the pick's own line; `D8`, `D9` the
pin's and the wire label's form; `D10` the image's pick with a selection; `D11` with tabs
alone, a selection, a pick given up or left and then `xschem delete` (the control of the
rows beside a separate window); `D12` Merge's form left with a device selected (the
selection's bit of the measure); `D13` with tabs alone, a label by its key given up and
then a pick of the list (the control of `W8` and `W9`). `G1` the screen grab. `W1` to `W4`
beside a separate
schematic window: the engine's answer, the opening line back for a label, the input port,
the palette's row, the text's form and the image's chooser, and the picks that let nothing
go; `W5`, `W6` those logs given again; `W7` the palette's row of the label after a typed
move; `W8` a label by its key given up and then the label by the menu's entry (the
command written, R1 kept at a replay); `W9` after the same mark Merge left, the pin's and
the wire label's form closed and the palette's row of the pin (no opening); `W10` those
four logs given again (no window comes). `F1`, `F2` a start typed in the Command window and
then a pick of the list. `T1` every command the list answers for, typed. `K1` to `K3` the
palette's rows. `R1` to `R6` the logs given again with a display, `Q1` to `Q6` with none
(`R5`, `Q5` the sessions of `F1` and `F2`; `R6`, `Q6` a move in hand by its key and the
text's form left, which holds the order of the two lines). `Z` nothing left behind; `H`
the test home and the pointer.

Rows of other suites that changed with this issue, each the line of an entry whose form was
left, or of a text or an image put down after a pick:
* `X3` of `test_what_four_forms_did_reaches_the_log_2372`: a Search left by Cancel.
* the four rows `G-menu-text-sel-*` of `test_put_down_selects_2303`: Tools > `Insert text`
  with a selection, its form closed with nothing typed. The comment stands where the
  entry's command stood, and the line of the selection let go stands before it also with
  the pointer at rest.
* `test_form_own_answer_2369`: the text put down after a pick of the menu's entry holds its
  own line alone; the header's and the text's form left hold the comment (the rows that
  read a form left, `F-2369-2` and `F-2369-3` among them).
* `test_image_put_down_gets_its_lines_2367`: the image put down after a pick of the menu's
  entry is asked for no file at a replay, as after the palette's row (`P-2367-menu-answered`
  and the two tables it reads).
* `S2327-I1` to `S2327-I7` of `test_menu_tick_value_in_log_2327`: the entry that waited
  while a tick was made leaves the comment. That suite's reader of a pick's lines dropped
  every comment; those rows read through its proc `segd`, which keeps this one.

## Open

1. (Closed by issue 2374.) **The keys `p`, `l` and Shift-B** wrote their command live
   (Limits). The cure is the same measure in `dispatch_input_action()`, with rows through
   the engine's own road of a key.
2. **The layer's colour answered** has no line that sets the colour again.
3. **Tools > `Grab screen area`**: what a finished grab writes and what gives a band up were
   not reached.
4. **The header's form closed by OK with nothing changed** writes the entry's command live.
5. **A selection let go beside a separate schematic window** (Limits) is issue 2303's own
   open point. The menu's entries and the palette's rows of the list keep their opening
   line there; a start by its key, and the pin's and the wire label's form, have no line
   that lets the selection go, and a replay then acts on a selection the session had let go.
6. **Make symbol answered** keeps its opening line; a replay waits at the form.
7. **A start that has a line and is ended with none** (Limits): a typed move after its
   click and then a label; a pick that only begins another gesture after a typed start; the
   pin's or the wire label's form after a typed start; the same by a key. The replay ends with the typed start still armed. The cure is the
   engine's: it knows that a start which is in the log was ended.
