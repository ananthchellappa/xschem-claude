# 2192 — A door that was given up or refused leaves a comment in the session log, not a live line

**STAMP:** `v1 claim=partial tree=da2c31c76 stamped=2026-12-12 fix=taken open=7`

Item R, part 1, of the second batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`: the card
`doors-given-up-or-refused-that-still-leave-a-live-line-in-the-session-log` of the batch's
decision page, answered `repair` ("A comment line at all four, in one pass") under the user's
words of 2026-12-10, "just go with your recommendation for all". Two of its four doors are
built here; the other two stand at the question about the bench above, which the user kept
by name (issues 1994 and 2029), and are not touched. With them, by the driver's ruling of
2026-12-11, the two lines F1 and F2 of the first batch's rehearsal. First written down in
issue 2109 (Open 1), issue 2166 (Limits) and issue 2171. Receipt:
`doc/claude/left_1915_batch/receipts/R12-R-fix.md`.

## What a user did and saw

The session log (a session started with `--logdir`) holds one line per thing done, and Tools >
`Replay action log...` runs such a file again. Four doors of the menus wrote their line also
when they did nothing:

- **File > `Open`, the Load form left with `Cancel`.** Nothing was loaded, and the log held
  `xschem load`. A replay of that log brought the Load form up and waited there.
- **File > `Save as` (and `Save as symbol`), the form left with `Cancel`** (also through
  `Legacy Xschem` and the file dialog's `Cancel`). Nothing was written, and the log held
  `xschem saveas` (`xschem saveas {} symbol`). A replay brought the form `Save As (schematic)`
  up and waited.
- **File > `Open selected schematic in new window`, refused**: with every place for a window
  or tab taken (`Open in new window: could not open a new window or tab`), or with a
  selection that holds no block (`Open in new window: select an instance to descend into`).
  The log held `open_sub_schematic`. A replay, where a place is free or nothing is selected,
  made a tab the session never had.
- **Properties > `Edit`, `View` or `Edit with editor`, refused while the form `Enter text` is
  up** (`Close the form that is open first`, issue 2166). The log held `xschem edit_prop`,
  `xschem view_prop`, `xschem edit_vi_prop`. A replay brought `Enter text` up and waited until
  `Cancel`.

The cause is one: the door wrote nothing itself, and the wrapper of every menu pick
(`menu_action_logged`, `menu_invoke_logged`) writes the entry's own command where nothing was
written.

## What it does now

Each of these doors tells the wrapper of its press that it did nothing, through the one rule
the first batch built for a Quit that was given up (`door_press_declined`, `src/xschem.tcl`),
and the log holds the comment of a door that did nothing:

    # declined: xschem load
    # declined: xschem saveas
    # declined: xschem saveas {} symbol
    # declined: open_sub_schematic
    # declined: xschem edit_prop
    # declined: xschem view_prop
    # declined: xschem edit_vi_prop

A replay of a comment does nothing: it asks no form and makes no tab, and ends where the
session ended (rows `R2192-L13` and `R2192-L13b`: the four doors on one road, replayed in a
fresh xschem, on a display and without one).

The same line typed in the Command window (`xschem load` left at the Load form,
`open_sub_schematic` at a full house) is written as its comment, as a typed line whose
question was answered `Cancel` is (issue 2029).

The comment is written **only where the wrapper's own command is the door itself**: one
command whose first words are the door's (`door_line_is`). The first word of these doors is
`xschem`, the first word of every command of the editor, so the rule asks for all the door's
words; what stands behind them are the door's own arguments.

Where it is called: `ask_new_file()` and `saveas()` (`src/actions.c`), where the form
answered no name; `form_up_say` (where the second door is refused); `newwin_door_refused`
(the door into a new tab, at its refusals before anything is made).

**File > `Open` on an edited sheet, `save file?` answered `Yes`.** That `Yes` writes the
sheet's file before the Load form comes up, and it wrote no line: the save rode on the door's
line. With the comment in place of that line the save would be in no line at all (measured:
the log given again in a fresh xschem ended with the bench's edit unsaved and its `*`; with
the live `xschem load` of before, `save file?` was asked again there, and a person at the
replay could answer `Yes`). So the save has its own line, written
before the form, in the words File > `Save` and Ctrl-s write:

    xschem save
    # declined: xschem load

and, where a file is chosen at the form, `xschem save` and then `xschem load {<file>}`. The
log given again writes the file and asks nothing (rows `R2192-L2b`, `R2192-Y2`, `R2192-Y3`,
`R2192-Y6`, `R2192-Y7`: each read at the end of the log given again in a fresh xschem on a
fresh copy of the bench). The line is written in `ask_new_file()` only, for every road into it (the menu,
the key Ctrl-o, the toolbar, the typed `xschem load`), and only where the file was written
under the sheet's own name:

- after `No`, and for a read-only sheet with edits (its box answered `OK`), nothing is written
  and no line of a save is logged; the Load form comes, and left there the log holds the
  comment alone;
- a sheet that was never saved gets the form `Save as` at its `Yes` (issue 2032): a name
  given there is logged by that form (`xschem saveas {<name>} schematic`), and the form given
  up stops the door before the Load form with the comment `# declined: xschem load` (rows
  `R2192-Y5` for the two roads that write nothing, `R2192-Y8` for the name given);
- a `Yes` whose write failed, and `No` at `Save anyway?`, stop the door with the comments of
  issue 2096, as before.

A typed `xschem load` answered `Yes` and left at the form leaves `xschem save` alone: the
Command window adds no line of its own where the engine wrote one.

## Limits

- A line typed in the Command window that did work first and then met one of these doors
  given up (`xschem wire ... ; xschem load`, a `source` of a file) stays a live line, whole: its
  work is kept, and a replay of it stops at the form again. This is the rule of issue 2171
  (a typed line that did work is never turned into a comment); rows `R2192-L4` and `R2192-L4b`.
  The same line answered `Yes` at `save file?` gets no `xschem save` either (the engine's
  line would take the typed line out of the log; `door_press_is_own`). Where the Load form
  is then LEFT, the typed line stays live, whole, and given again it asks `save file?` again
  (row `R2192-Y4`). Where A FILE IS CHOSEN at the form, the open's own line `xschem load
  {<file>}` is the one line of that press: the typed line with its first command is in no
  line, and neither is the save; given again, the load goes over the unsaved edit, nothing
  is asked and the bench's file is not written (measured; the same on the code before the
  batch). Open 7.
- `xschem load -inplace {<file>}` typed over the edited bench and answered `Yes`: the session
  writes the bench, the log holds the load's line alone, and the save is in no line; given
  again the load goes over the unsaved edit, nothing is asked, the bench's file is not
  written (measured; the same on the code before the batch). Open 7. `xschem load <file>`
  typed is rewritten to `xschem load -gui <file>`: it asks nothing and opens a tab beside
  the edited sheet, and the log given again does the same.
- Work typed in the dialog of Tools > `Execute TCL command` is in no line of the log (older).
  After such work (`xschem wire ... ; xschem load` typed there, `Yes`, the form left) the
  door's `xschem save` given again writes the bench's file WITHOUT that work, where before
  it wrote no file; Ctrl-s after the same typed work does the same on the code before
  (measured on both).
- With one bench in two tabs and the other tab saved meanwhile, the save's line given again
  met a box in one run of three (`Save anyway?`, by its coming and going with the clock;
  issue 2096's own Limit); Ctrl-s in place of the door does the same on the code before
  (measured). "No box" of the rows holds for one tab.
- `xschem load {}` typed is rewritten to `xschem load -gui {}`, opens no form and stays a
  live line (measured; the same before; it does nothing at a replay).
- A file chosen at the Load form whose name cannot be written between braces is not logged
  by the open (as before); after a `Yes` the log then holds `xschem save` and no line of the
  open, where it held the live `xschem load` (read, not measured).
- The key Ctrl-o and the toolbar's `Open` button write nothing where they did nothing, as
  before (measured: row `R2192-L5`, and the button by hand); the other keys of these doors
  (Alt-e, Ctrl+Shift+Q) by the same rule, read and not measured: no wrapper writes a key.
- Under any other form than the text's, Properties > `View` still opens `View data`, and its
  line `xschem view_prop` stays live (issue 2166; row `R2192-L11`). Properties > `Edit` is
  refused under every such form and leaves its comment.
- Where another tab came in front while the Save as form waited (issue 2032), the line is as
  it was.
- The door into a new tab refused AFTER its count of the places (the tab could not be made
  although a place was counted free) writes what it wrote.
- With the setting `new_file_browser` on, File > `Open` opens another form; not measured.
- An older log that holds one of the live lines replays as it did.

## Open (the user's to decide)

1. **The other two doors of the card** (File > `Open` and File > `Clear Schematic` answered
   `Cancel` at the question about the bench above, one level down in a block) still leave
   `xschem load` and `xschem clear schematic`. They are yours by name (your rulings of issues
   1994 and 2029): nothing was changed there.
2. **File > `Open in new window` (Alt+O) left at the Load form** still leaves the live
   `xschem load_new_window` (measured; the same before). `repair`: the same comment, one more
   line in the `load_new_window` branch of `src/scheduler.c`. `leave`.
3. **Properties > `Edit` whose own form is given up** (or confirmed) leaves the live `xschem
   edit_prop`; replayed, the form comes up and waits (measured; the same before). It is not a
   door that was refused, so it is not built here.
4. **The save made by `Yes` at `save file?` at the OTHER doors** is in no line of the log.
   File > `Open` is cured above. Measured once each, the bench edited, `Yes`: File > `Clear
   Schematic` writes the file and logs `xschem clear schematic` alone; the way up (Ctrl-e in
   an edited block) writes the block's file and logs `xschem go_back` alone; a tab's close
   (Ctrl-w) DOES log `xschem save` before its own line. File > `Open recent`, the Library
   Manager's open (its command, not its window) and the way down (the key `e`) asked no
   `save file?` in that state: the first two made a tab beside the edited sheet, the way down
   kept the edit in the sheet above. Not built here: the save's line at the Quit is card N27
   (1) of this item's second part, and the same writer takes these doors there.
5. **Older, met on the road: `Cancel` at `save file?` after a typed line of two commands**
   (`xschem wire ... ; xschem load`): the engine writes `# declined: xschem load` and the typed
   line is then not written, so the wire is in no line of the log (measured on the code
   before; the engine's comment of issue 2096 is written whatever the typed line was).
6. Under a wire's form Properties > `View` opens nothing (issue 2166, row `W2-2166`) and
   leaves the live `xschem view_prop` (measured; the same before; not replayed).
7. **Two typed roads whose `Yes` saves and whose save is in no line** (measured; both the
   same on the code before the batch): a typed line of several commands that ends in
   `xschem load`, `Yes`, a file chosen (the log holds `xschem load {<file>}` alone); and
   `xschem load -inplace {<file>}` typed, `Yes` (the log holds the load's line alone). Given
   again, each loads over the unsaved edit with nothing asked. `build`: the save's line
   where the open goes on to log its own line, and at the in-place arm of the dispatcher's
   `load`, with the same writer as card N27 (1) of this item's second part. `leave`.

## Tests

`tests/headless/test_given_up_doors_leave_comment_2192.tcl` (both lists of
`tests/run_regression.tcl`). The rows that read the session log run with a display and
`--logdir`; the other arms print a `skip:` line for them. Rows `R2192-L*`: each door's
comment and the lines that stay live; `R2192-Y*`: the `Yes` at `save file?`, each read at the
end of the log given again in a fresh xschem on a fresh copy of the bench; `R2192-D*`: the
doors done keep their live line with the file's name, the real forms left by Escape and by
the close button of their window, the door typed in other spellings.
