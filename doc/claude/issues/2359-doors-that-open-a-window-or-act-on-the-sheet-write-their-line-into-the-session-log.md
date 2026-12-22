# 2359 — Doors that open a window or act on the sheet write their line into the session log

**STAMP:** `v1 claim=fixed tree=9274565467e stamped=2026-12-19 fix=taken open=4`

Three doors wrote no line into the session log (`Xschem.log`), and one arm of the first wrote
a wrong one, so a session that went through one of them, given again with Tools > `Replay
action log...`, ended somewhere else than the session did. Receipt: `doc/claude/left_1915_batch/receipts/R15-O-fix.md` (the part "The session
log's second piece"). Suite: `tests/headless/test_doors_write_their_line_2359.tcl` (registered,
both lists).

## What a designer did and saw

Every line written after a door that opens a window belongs to the new window. A log that holds
no line for the door, given again, never opens the window and carries those lines out in the
window the door was pressed in.

1. **Ctrl-Shift-N of the Cadence key file on a block** (the block's sheet, read-only, in a new
   window). The log held nothing for the key: no window's line and no read-only line. Given
   again in a fresh XSCHEM on the parent sheet, the log ended in the first window on the parent
   sheet, with one window open, where the session had ended in a second window on the block's
   sheet, read-only.
   **The same key on a `lib/cell` note** (the note's cell, read-only, in a new window) wrote
   `xschem set readonly 1` and no line for the window. Given again, no window came, the PARENT
   sheet was made read-only, and a wire drawn in the parent after going back was refused there:
   one window, the parent read-only, where the session had ended with two windows and the
   parent editable with its wire. With every place for a window taken, or with the note's cell
   already open and no new window made, the key made the window it was pressed in read-only in
   the session itself.
2. **The key Alt-i on a block** (the block's symbol in a new tab or window). The same: the log
   held nothing for the key, where File > `Open selected symbol in new window` and the typed
   command write `xschem symbol_in_new_window`.
3. **An entry run from the Command palette** (Ctrl-Shift-P) left a line only where the engine
   writes the entry's command itself (`xschem select_all`, `xschem delete`, `xschem undo`). Of the
   entries run through the palette on 19 December 2026, those that leave no line and act with no
   form are the ones a replay misses: `Select all connected wires/labels/pins`, `Zoom In`, `Zoom
   Out`, the scrolls and pans, the highlight entries, `Toggle colorscheme`, `Clear Schematic`,
   `Create new window/tab`, `Open selected symbol in new window`. Measured:
   - `Select all connected wires/labels/pins` and then the Delete of what is selected: the log
     held `xschem delete` alone; given again, the wire on the block's pin was left on the sheet,
     which the session had deleted;
   - `Open selected symbol in new window`, then everything in the symbol's tab selected and
     deleted: the log held `xschem select_all` and `xschem delete` alone; given again, both were
     carried out on the parent sheet, which ended empty;
   - `Zoom In`: no line; given again, the view was not zoomed.

## What it does now

- **Ctrl-Shift-N on a block and on a `lib/cell` note** writes two lines: `xschem new_schematic
  create_window noalert <the sheet>` (the open the engine makes for a block: a real window, no
  `Already open` question) and then `xschem set readonly 1`. Given again, the log opens that
  window, read-only, and the lines after it are carried out there; the parent stays editable.
  Both arms end in one proc (`cadence::new_window_readonly`, called by
  `cadence::open_inst_sch_readonly` and `cadence::open_file_readonly_newwin`,
  `utils/cadence_nav.tcl`): the two lines are written, and the window made read-only, only
  where a window came that was not there before. That window is found by its path, not by
  being in front: after the engine's question `Already open` (a note whose cell is open in
  another window, answered OK) the window the key was pressed in MAY be in front again when
  the open is back (met in one session by real keys; in five other sessions by real keys the
  new window was in front), and in both states the new window is the one made read-only.
  Where none came
  (every place taken; the question answered Cancel, or no display to ask it on) nothing is
  made read-only and no line is written.
- **Alt-i** writes `xschem symbol_in_new_window`, the line its menu entry writes, where a tab or
  window was made or the one that already shows the symbol came in front; a press that opened
  nothing leaves no line, as before. (The `i` arm of `handle_key_press()`, `src/callback.c`.)
- **An entry run from the Command palette writes its command**, as a pick of the menu's entry
  and the key write it, where nothing else in the log says what the entry did. One rule, in one
  place (`palette_line`, `src/action_registry.tcl`, called by `palette_run`); an entry leaves
  what it left before where
  - the log gained a line while the entry's command ran (the engine's own line, a setting's
    value, a door's comment, a notice): no second line is written;
  - the table of entries marks it `nolog`, or the menu's own switch says its command only begins
    something (`menu_pick_begins_gesture`);
  - the command only began something: it waited for an answer (a form, a box, a file chooser), a
    thing is in hand or a command waits for its click, or a window came up that is no schematic
    window. The bare command, given again, would wait at that form with nobody there. This is
    seen when the command is back, not read from a list of entries: an entry a designer adds
    to the table falls under the same rule.
  - a door inside the command said that it did nothing (`Create new window/tab` or `Open
    selected schematic in new window` with every place for a tab taken): the live line, given
    again, would stop a replay where the session went on. Where the door wrote nothing itself,
    the entry leaves the comment `# declined: <command>`, as a pick of the menu's entry does
    (issue 2192's rule); an entry the table marks `nolog` leaves none.
  A command that fails leaves the comment `# failed: <command>`, as a failed pick of a menu does.
- **Ctrl-Shift-X of the Cadence key file** (a real descend into a new window, read-only) was
  measured too: it writes the line of its own door (`hi_descend_newwin <block> ... window 1
  readonly`), as before. Nothing changed there.

## Limits

- **An entry of the palette whose command asks or tells with a box and then acts leaves no
  line**, as before: `Clear Schematic` over unsaved edits (the question, then the clear),
  `Toggle pixmap drawing` (a box says the new state). The waiting is what the rule sees; what
  was answered is not read. One such entry opens a place: `Open selected schematic in new
  window` with nothing selected asks `<the sheet> is already open in this tab or window`, and
  at OK a second tab comes on the same sheet with no line in the log. The work done in that
  tab is carried out in the first tab when the log is given again (measured by real keys on
  19 December 2026, and the same before this issue: two tabs in the session, the wire drawn
  in the second; one tab after the replay, the wire in it).
- **An entry of the palette that brings up a form or a window to read leaves no line**, as
  before (`Edit` of the properties, `Search`, `Execute TCL command`, `Dim colors`, `Visible
  layers`, `Configure simulators and tools`, `Calculator`, the Help entries, `Add Wire Label`,
  `Place symbol pin`). What the form then does writes its own line. For `Edit` of the
  properties a pick in the menu bar leaves the same as the palette: the engine's comment `#
  xschem edit_prop current — Edit Properties form opened (non-replayable)` and nothing else
  (measured by real keys in the user's form, 19 December 2026). The other entries of this list were not
  picked by the menu bar.
- **An entry that takes a thing in hand leaves no line when it starts**, as before (`Place
  schematic input port`, `Place net wire label`, `Add waveform graph`, `Paste`, the two `Break
  wires at mouse position` entries, and every entry the table marks `nolog`): the line is
  written when the thing is put down. By the menu bar `Place net wire label` writes `xschem
  net_label 0` (measured by the real menu): a line that puts a thing in hand at a replay
  with nobody there.
- **An entry that only raises a window that is already up writes its command** (`Raise CIW
  window`: `ciw_create`, the line its key Alt-F5 writes). Given again where no display is, that
  line raises an error, as the key's line does.
- **`Pop` at the top level writes `xschem go_back`**, which does nothing there in the session and
  at a replay.
- **The line of Alt-i and of the palette's `Open selected symbol in new window` reads the
  selection when it is given again**, as the menu entry's line does: the replay opens the
  symbol of the block that is selected there. A session's clicks are lines of the log, so the
  block is selected at a replay as it was; a selection made by a script's `xschem select` is
  not.
- **Ctrl-Shift-N with every place for a window taken** opens nothing and says so; no line is
  written, and nothing is made read-only. The same where the note's cell is already open in
  another window and the engine's question `Already open` (`xschem load_new_window -window`)
  is answered Cancel; at OK a further window comes on the same sheet, read-only, with its two
  lines. The cell open in a TAB (not a window) was not driven: the engine asks the same
  question there.
- **With the Cadence key file the key Alt-i is not this door.** That file binds `i` on the
  drawing area to the form `Create Instance`, and the press with Alt held goes there too
  (measured by a real key in the user's form: the form came, and the line `# form opened:
  xschem create_instance`). The key reaches the engine's door only without that file; the menu's
  entry and the palette's reach it with it.
- **Alt-i's line stands at a box where the session's press met one.** With nothing selected,
  or more than one object, on a sheet that has no symbol of its own (a testbench), the press
  brings the box `Unable to open file` (it waits for its OK), then an empty symbol tab, and
  the line `xschem symbol_in_new_window` is written. Given again, the line meets the same box,
  which waits for its OK, and the log ends as the session did. The line stays because the
  session then had that empty symbol tab in front: without the line a replay would carry out
  the later lines in the parent. One box to answer at a replay; the menu's entry is the same
  (issue 2342, Open 1). Measured by a real key, with that one binding of the key file taken
  away.
- **Alt-Shift-I** (the symbol in a new XSCHEM process) writes no line, as before: the other
  process is no part of this session's log.
- **Driven with a real pointer and real keys for Ctrl-Shift-N only**, off screen, with the
  Cadence key file loaded and the tabs on. On a block: the block picked by a click, the key,
  `w` in the new window (the box `Read-only view`, no wire made), the log, and that log given
  again in a fresh XSCHEM (two windows, the block's sheet read-only in front). On a note: the
  note picked by a click, the key, a click back in the parent and a wire there, the note
  clicked and the key again with the cell open (the question answered OK in one session,
  Cancel in another), a second wire; each log given again through the real Tools > `Replay
  action log...` with the file's name typed into its chooser ended with the session's windows
  (sheet, level, read-only) and the parent editable with both wires.
  The rows of the suite go through the proc the key is bound to (Ctrl-Shift-N), through the
  engine's key entry (Alt-i) and through the palette's own run proc.
- **A comment written by a timer while an entry's command runs** (during a command that lets
  the event loop run without waiting for an answer) counts as a line the log gained, and the
  entry then leaves no line of its own, as before. The one such comment known, the report of
  an open Waveforms window (`wviewer::diag`), is written only with the environment variable
  `WVDIAG` set: an ordinary session has none. Not measured.
- **Entries of the palette not run through it** (they end XSCHEM, close a sheet, write or delete
  a file, start another program or a simulation, or open a file chooser): the receipt's table
  names each with the rule's answer by reading.
- **With a Waveforms window open, Ctrl-Shift-N's window has another name than in a replay
  that has none** (the Waveforms window holds a window's place: `.x2.drw` in the session,
  `.x1.drw` in a fresh XSCHEM). The key's two lines name no window, so the log given again
  opens the window, makes IT read-only, carries out there the work that followed in it, and
  back in the parent draws the wire: the replay ends as the session did (measured on a block
  and on a note by a real click and the real key, the log given again by
  `replay_action_log_run` and by the real Tools > `Replay action log...`; rows `W1-2359`,
  `W2-2359`, `W4-2359`). A LATER line that names the new window (the window brought in front
  again after the work in the parent: `xschem new_schematic switch .x2.drw <the sheet>`)
  stops the replay there, with `# replay STOPPED in {<the log>}: xschem new_schematic switch
  .x2.drw: no tab or window of that name is open here, so the lines after this one would land
  on another sheet. Nothing was changed by this line. ...` in the Command window. Nothing is
  carried out in another window, and the lines before it stand (row `W3-2359`). That is the
  limit issue 2358's file names (a replay does not go on at a window whose name is shifted);
  nothing more is built or promised here.

## Open

1. **Entries that bring up a form or a window to read** (the second limit). Chosen: no line
   from the palette, as before, so that a replay never waits at a form the palette's line
   opened. The other option: a comment that names the entry. The entry's command as a live
   line is no option: given again it waits at the form (the rule of issue 2329; issue 2342's
   Open 1 names that state for the menu bar). For the windows to look at the menu bar
   follows since issue 2374: the menu's pick writes no line either, so every door of such a
   command (the entry, the palette's row, the key) leaves none.
2. **An entry that asks or tells with a box and then acts** (the first limit). Chosen: no
   line, as before. The other option: write the command after the box (given again, it asks
   the box again).
3. **Alt-i's line.** Chosen: the menu entry's line (`xschem symbol_in_new_window`), which reads
   the selection when it is given again. The other option: a line that names the symbol's
   file, as Ctrl-Shift-N's line names the sheet.
4. **Ctrl-Shift-N's two lines only where a new window came.** Chosen: the guard, on
   both arms, so that the log never names a window the session did not get and the key never
   makes the window it was pressed in read-only. The other option: the lines whenever the
   engine answers that it opened.

## Rows

`tests/headless/test_doors_write_their_line_2359.tcl`:
- `A1-2359`, `A2-2359` (every arm): a child XSCHEM with a session log goes through Ctrl-Shift-N
  and works in the new window; its log's lines, and where a second child ends that is given the
  log again. `A3-2359`: Ctrl-Shift-X writes its own line (a control).
- `B1-2359`, `B2-2359` (every arm): the same for the key Alt-i. `B3-2359`: with every place
  taken the key writes no line. `B4-2359`: pressed again from the parent, where the window that
  shows the symbol comes in front, the door's line is written again, and the log given again
  ends where the session did.
- `N1-2359`, `N2-2359` (every arm): Ctrl-Shift-N on a `lib/cell` note, work in the new window,
  then a wire back in the parent (drawn through the engine's own key and pointer events): the
  log's lines in order, and the log given again ends with two windows, the note's cell at the
  top level and read-only, the parent editable and holding the wire. `N3-2359`: the same key
  again where the note's cell is already open (no display: no new window, no line, the parent
  editable). `N4-2359`: a note that names no cell, then every place taken: no line, nothing
  made read-only, the wire drawn after it written and replayed. `N5-2359`, `N6-2359` (a
  display and the session log): the key again where the cell is open, the question answered
  OK: a third window, read-only, with its two lines; and the state a real key left there
  once (the new window up, the window the key was pressed in in front again): the new window is
  found by its path and made read-only, the first stays in front and editable.
- `W1-2359` to `W4-2359` (a display and the session log): the key with a Waveforms window
  open, on a block and on a note: the new window under another name, read-only, the key's
  two lines in order; the lines up to the wire given again in a fresh XSCHEM on the display
  with no Waveforms window end as the session did; with a later line that names the new
  window the replay stops there with its sentence and selects nothing in any window.
- `C1-2359` to `C7-2359` (a display and the session log, `run_suites.sh --logdir`): three
  entries of the palette of different kinds (the selection, a new tab, the view), each as a
  session and its log given again; an entry the engine writes itself, once; entries that only
  begin something, no line; an entry that fails, a comment; an entry that ticks a setting of
  the menu bar, the setting's line alone; the entry that opens the symbol again with the tabs
  off (`C8-2359`); `Create new window/tab` with every place taken: the comment of a door that
  did nothing and no live line (`C9-2359`); `Open selected schematic in new window` with every
  place taken: the same, by the door that refuses with its own sentence (`C10-2359`); an entry
  marked `nolog` leaves no line where the same command unmarked leaves its line (`C11-2359`).
