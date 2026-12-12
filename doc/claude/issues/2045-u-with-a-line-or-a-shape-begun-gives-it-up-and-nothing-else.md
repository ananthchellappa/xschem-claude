# 2045 — `u` with a line or a shape begun gives it up and takes back nothing else

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=5`

Item G of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`u-with-a-line-or-a-shape-begun-still-takes-back-the-edit-before` of the batch's decision
page, answered by the user on 2026-12-08 with `same` ("The wire's rule for a line and a
shape: `u` gives the line or the shape up and nothing else; in a run of line pieces it steps
back one point"). It was written down as issue 2007, Open 2. The receipt is
`doc/claude/left_1915_batch/receipts/R10-G-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R10/G/`. Suite: `tests/headless/test_u_gives_up_a_line_or_a_shape_2045.tcl`
(registered, both arms).

"A line" below is the graphic line (Shift-L in the user's form of the keys). "A run" is what
one Shift-L draws: the first click, then one piece per click, until Escape ends it. "A shape"
is a rectangle (`r`), a polygon (Shift-P), an arc (Shift-C), a circle (Ctrl-Shift-C) and the
zoom box (`z`).

## What a user did and saw

Measured on the code before the cure, on a test bench with the user's settings (both undo
kinds, fluid editing on and off) and from the user's start line on a scratch copy of the
bandgap bench:

1. **An edit, then Shift-L and a click, then `u`.** The line hangs on the pointer and nothing
   of it is put down yet. `u` took back the EDIT made before, and the line stayed in hand.
2. **A run of three line points, then `u`.** The last piece went, but the line in hand still
   started at the end of the piece that was gone: the next click put a piece down from there.
   Two more `u`: the first piece went, then the edit made before the run, and the line still
   hung on the pointer.
3. **An edit, then a shape begun, then `u`.** The shape was given up AND the edit made before
   was taken back, by that one press. The same for a rectangle, a polygon, an arc, a circle
   and a zoom box (each measured).
4. **Shift-L pressed and no click yet, then `u`:** the edit before was taken back and the
   line command still waited for its first click. **`r`, Shift-P or Shift-C pressed and no
   click yet, then `u`:** the command was given up and the edit before was taken back.
5. **Two devices selected, then a run of two line pieces, then `u` three times:** both pieces
   and the edit made before were gone, and the line was no longer in hand.

## What it does now

- **`u` with a line begun and no piece of its run put down gives the line up, as Escape does,
  and takes back nothing else.** The next `u` takes back the edit made before.
- **`u` inside a run that has put pieces down steps the run back one point:** the last piece
  goes and the line in hand starts where that piece started. `u` again steps back once more;
  when no piece of the run is left, the next `u` gives the line up, and the one after that
  takes back the edit made before the run.
- **`U` inside a run makes the piece again that `u` took back,** and the line in hand starts
  at its end. A new click after a step back cuts off what `U` could make again.
- **A line given up says so on the status line:** `Undo: in-progress line abandoned`, so
  that the designer is told this press took no edit back. A step back inside a run says
  nothing more than before; a wire is as issue 2007 has it (no word).
- **`u` with a rectangle, a polygon, an arc, a circle or a zoom box begun gives the shape up
  and takes back nothing else.** The status line says `Undo: in-progress shape abandoned`.
  The next `u` takes back the edit made before. A polygon is given up whole, with every
  point clicked so far (nothing of it is on the sheet before it is closed).
- **`u` with the line command or a shape's command waiting for its first click gives that
  command up** and takes back nothing else, as it does for the wire command (issue 2007).
- **What is selected stays selected** at that give-up.
- **The session log is told the truth about such a press.** A `u` that only gave up what
  was begun is written as the comment line `# undo: what was begun is given up, no edit is
  taken back` (the Command window shows it too), not as `xschem undo`: the start of the
  thing is not in the log, and `xschem undo` given again from the log took back the edit the
  session had kept. The same now for a wire begun (issue 2007) and for a move or a copy on
  the pointer (issues 1976, 1977).
- **A gesture begun from a menu leaves no line of its start in the session log,** as one
  begun by its key, from the context menu or from the toolbar leaves none: Tools > `Insert
  wire`, `Insert snap wire`, `Insert line`, `Insert rect`, `Insert polygon`, `Insert arc`,
  `Insert circle`, Edit > `Move objects` (and its two neighbours), `Duplicate objects`, View
  > `Zoom box`. Its result is written when it ends (`xschem line x1 y1 x2 y2`). Before, the
  menu's command (`xschem line gui`) was written, and given again it left a command waiting
  for ever, so that the next `xschem undo` of the log took nothing back.
- The same with the undo kept on disk and in memory, and with fluid editing on and off.

The walk, by hand: an edit, Shift-L, three clicks (two pieces `a`, `b`), then `u` five times:
`b` goes; `a` goes; the line is given up; the edit is taken back; nothing. Then `U` four
times: the edit; `a`; `b`; nothing. With a shape: an edit, the shape begun, `u` three times:
the shape is given up; the edit is taken back; nothing. Then `U` twice: the edit; nothing.

## The cause

The `undo` arm of `run_core()` (src/scheduler.c) gave a wire up or stepped its run (issue
2007) and knew nothing of a line: the pop ran, and the start of the line in hand
(`xctx->nl_x1`, `nl_y1`) stayed where the last click had put it. For a shape the arm called
the gate that gives a shape up (`leave_shape_draw_for()`, src/callback.c, issue 0269) and
then went on to the pop.

Now `new_line()` (src/actions.c) notes the points of its run where `new_wire()` notes a
wire's (`line_run_note()`, the same fields `xctx->wire_run_*`, with `wire_run_what` for whose
run the note is), `wire_run_step()` steps a run
of line pieces as it steps a run of wire pieces, and `undo_gives_up_wire_or_waiting()`
(src/scheduler.c) gives a line, or the line command that waits for its first click, up as it
gives a wire up. `leave_shape_draw_for()` answers whether it gave a shape up; when it did,
that is the whole `u`.

For the session log the `undo` arm notes that its press only gave something up
(`undo_only_gave_up`, src/scheduler.c), and the one place that writes the press's line (the
`undo` arm of `core_log_action()`) writes the comment line instead of `xschem undo`. A line
written through `log_action()` counts as the press's own, so neither the key's wrapper nor
the Command window adds `xschem undo` after it.
The menu bar's logger (`::menu_invoke_logged`, src/action_registry.tcl) asks
`::menu_pick_begins_gesture` and writes no line for a pick that only begins a gesture.

## Limits

- **`U` with a line or a shape begun is not changed.** Inside a run that `u` stepped back it
  makes the piece again. With nothing of the run to make again it makes again what could be
  redone before, and the line stays in hand; with a shape begun the shape is given up and the
  step is made again by the same press. Open 1.
- **After `u` gave a line up the line command is still on**, as after the first Escape: the
  next click begins a new line, and Escape lets the command go. For a wire the user's form
  lets the command go at once (issue 2007). Open 2.
- **The zoom box (`z`) follows the rule too:** it is given up by the same gate as the four
  shapes. Before, `u` with a zoom box begun also took back the edit made before. Open 3.
- **`u` with a command that only waits for its first click** (Shift-L, `r`, Shift-P, Shift-C
  pressed, no click yet) gives the command up and takes back nothing. Open 4. Since issue
  2206 a line command that only waits is given up with no word (`Undo: in-progress line
  abandoned` is said for a line BEGUN only); rows T2, J-disk-2 and J-memory-2 of the suite
  were turned for it.
- **A line and a wire could both hang** when this issue was built: `w` pressed with a line
  begun did not give the line up, and Shift-L with a wire begun did not give the wire up.
  Since issue 2115 the second command gives the first one up, so only one hangs, and `u`
  steps the run of that command.
- **A polygon begun is given up whole,** with every point clicked so far: `u` does not take
  one point of it back. (Escape closes a polygon and stores it, as before.) Open 5.
- **When something else moved the undo list in the middle of a run** (a command typed in the
  Command window), or with the undo switched off, `u` gives the line up and does not step:
  the pieces of the run are then ordinary steps for the next `u`.
- A run remembers a bounded number of points (`WIRE_RUN_MAX`, src/xschem.h); in a longer run
  the oldest pieces are ordinary steps.
- **After a look into a block** (issues 2047, 2048): with a line or a shape begun on the
  sheet that came back, the first `u` gives it up with its word and says nothing about the
  undo list; the next `u` takes the last edit back, or says why the list is empty (issue
  2048's sentence). **A line or a wire begun IN the block stayed in hand across the way up**
  when this issue was built; since issue 2114 the way up a hand makes gives it up, so on the
  sheet above nothing is in hand and `u` reads the list of that sheet as it is. A script's
  way up still carries it, and the run it noted below is over there
  (`undo_park_back()`, src/save.c, starts the run's note anew when it gives a list back).
  Rows J-1 to J-6 of the suite.
- `xschem undo` typed, Edit > `Undo` and the toolbar give the key's own command and go the
  same road: a script that begins a shape and then calls `xschem undo` now needs a second
  `xschem undo` to take back the edit before. The two forms only scripts use (`xschem undo 2`,
  `xschem undo 4`) are as they were: the shape goes and the list is read or moved.
- A selection rectangle being dragged is not a shape of this issue and is as it was.
- **What the session log still says `xschem undo` for** (older, not changed): a paste on the
  pointer (Ctrl-v) and a symbol, a text or a pin being placed, given up by `u`. Measured for
  the paste: the log holds `xschem copy` and no line for the paste itself, so that
  `xschem undo` given again takes back the edit made before. A paste or a placement given
  as a COMMAND has its start in the log and needs the line; the two cannot be told apart
  where the line is written. `U` that only gives a move up is still written as
  `xschem redo`.
- **A gesture's command TYPED in the Command window** (`xschem line gui`, `xschem rect`) is
  still written to the log as typed, while its clicks and its Escape are not: a replay keeps
  that command waiting, and the next `xschem undo` of the log only lets it go, so the replay
  is one undo short. For a wire this is issue 2007's; for a line and a shape it is NEW with
  this issue (since `u` lets a command go that only waits).
- **The word `Undo: in-progress line abandoned` stays on the status line until a click,**
  while the pointer only moves and over a later real undo too, as the shape's word does
  (older for the shape).
- **After `u` stepped a run back, no band is painted from the new start until the pointer
  moves** (the line is in hand; the first motion paints it from the right place). The same
  for a wire since issue 2007. Not changed here.
- Driven two ways: on a test bench with the user's settings, the keys and the mouse events
  given to the editor directly, on both arms, for both undo kinds, fluid editing on and off;
  and from the user's start line on a scratch copy of the bandgap bench, with real mouse and
  key events, at 1920x1080 and (a run of line pieces, a rectangle) at 1366x768
  (`/home/analog/gbs15/R10/G/logs/a_u_*.txt`; the same steps on the code before, `b_u_*.txt`;
  the last state, with the status line's word and the session log, `c_g2*.txt`, `c_g3.txt`,
  `c_g4.txt`, `c_r1.txt`).

## Open (the user's to decide)

1. **`U` with a line or a shape begun and nothing of a run to make again.** Left as it was.
   The other way, the rule issue 1976 gave `U` with a move under way: that press only gives
   the line or the shape up.
2. **The line command after `u` gave a line up.** It stays on, as after the first Escape.
   The other way: `u` lets the command go too, as it does for a wire in the user's form.
3. **The zoom box.** `u` gives it up and takes back nothing else, as for a shape. The other
   way: the zoom box is a matter of the view, and `u` goes on to take back the last edit as
   it did.
4. **`u` with a line or shape command that only waits for its first click** gives the command
   up and takes back nothing. The other way: with nothing in hand yet, `u` takes back the
   last edit and leaves the command on.
5. **A polygon begun is given up whole by `u`,** with every point clicked. The other way: a
   polygon is points too, and `u` takes one point of it back, as in a run of line pieces.
