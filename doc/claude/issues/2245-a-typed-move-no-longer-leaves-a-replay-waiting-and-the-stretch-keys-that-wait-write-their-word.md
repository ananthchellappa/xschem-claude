# 2245 — A move asked in the Command window no longer leaves a replay waiting for a click, and the stretch keys and the menu's stretch entry that wait for their click write the word `stretch`

**STAMP:** `v1 claim=fixed tree=285294a47 stamped=2026-12-12 fix=taken open=1`

Item RD of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(finding F7 of the second reading of item RB; an older fault). Receipt:
`doc/claude/left_1915_batch/receipts/R12-RD-fix.md`. Suite:
`tests/headless/test_log_ends_as_session_2241.tcl` (rows O on every arm, rows M with
`--logdir`).

## What a user did and saw

**A move that waits for its click.** V1 clicked, `xschem move_objects` typed in the Command
window (the command of Edit > `Move objects`: the move waits for a click), a click on V1, a
click 100 to the left. The session log held

    xschem select_at 0 0
    xschem move_objects
    xschem move_objects -100 0

Tools > `Replay action log...` on those lines ended on the session's sheet, with the move of
the second line STILL WAITING: the first click after the replay picked an object up. The same
for `xschem copy_objects` (Edit > `Duplicate objects`).

**The stretch doors that wait.** With `infix_interface` off and `enable_stretch` off (the
other profile, and the user's own settings with the Cadence keys), V1 clicked, Ctrl-m (it
takes the wires on V1 and waits), a click on V1, a click 100 to the left: V1 went with its
wires and the labels on them. The log's line was `xschem move_objects -100 0`, and given
again it moved V1 alone: the wires and the labels stayed behind. The same from the menu, in
both profiles: Edit > `Move objects stretching attached wires` takes the wires, waits, and
writes no line for its start (measured by the second reader in the user's start: the wire on
V1 ended at another place in the replay).

## What it does now

- `xschem move_objects <dx> <dy>` given while a move waits for its click carries that move
  out: the wait is over (the `move_objects` arm of `src/scheduler.c`; `xschem copy_objects
  <dx> <dy>` the same for a waiting copy). The session's lines are what they were; given
  again they end with no move waiting (rows M1, M2, M4), and so does a log written before
  this issue (row O4).
- The move's line carries `stretch` when the door that armed it took the wires and wrote no
  line for its start: Ctrl-m (`xschem move_objects -100 0 stretch`) and Ctrl-Shift-M (`xschem
  move_objects -100 0 kissing stretch`) with `infix_interface` off (`handle_key_press()`,
  `src/callback.c`; rows M5, M6), and Edit > `Move objects stretching attached wires` (the
  deferred arm of `xschem_cmds_m()`, `src/scheduler.c`; rows M10 with the Cadence keys, M11
  with the other profile). The door sets the bit `MENUSTARTNETS` of `ui_state2` when
  something was selected (it took wires), and notes its start; the click that starts the move
  (`check_menu_start_commands()`) reads the bit, takes it down, and hands it to the move's
  line (`end_move_copy_logged()`).
- **Where the start is itself a line of the log, the move's line carries NO word**:
  `xschem move_objects stretch` typed in the Command window is written by that window, and
  given again that line takes the wires. The word on the move's line took them a second time
  and left three objects selected for the session's one (measured by the second reader with a
  hand-made log). The door's note is the one of issue 2117 (`hand_start_note()`,
  `hand_start_in_log()`, `src/save.c`: is the start a line of the log); row M2.

**The two entries of the menu.** Edit > `Move objects` writes no line for its start, takes no
wire, and its replay was right: unchanged (row M3). Edit > `Move objects stretching attached
wires` was the fault above (the first cut of this item measured the first entry only and
called the menu right). Edit > `Move objects adding wires to connected pins` was right and
is unchanged (`kissing` comes from the engine's own mark; row M12).

No word is written where the door took no wire: Ctrl-m with nothing selected, whose click
picks the object up (row M7); nothing selected at the key and a selection made before the
click (row M13: the word follows what the door took, not what is selected when the click
comes); `enable_stretch` on (row M8); a wait that was given up before another move began
(row M9). The bit is up only while the move waits: the click takes it down (row M14).
*Since issue 2357 (`doc/claude/issues/2357-a-waiting-move-takes-the-wires-of-its-pick.md`)
the first two are replaced: the click of such a door takes the wires of what is selected
when it comes, whether it picked it or not, and the move's line carries the word (rows M7
and M13 turned).*

## Limits

- **A typed move given up with Escape** still leaves its start in the log and no line for
  the Escape: the replay ends with the move waiting (issue 2193, Limits; not this item's).
- **A stretch move that waited, was given up, and a plain move after it**: the engine's mark
  of a move with wires stays up (item RB's finding F3, older), so the SESSION's plain move
  takes the wires; its line has no word and the replay leaves them (measured: the other
  profile, V1 clicked, Ctrl-m, Escape, `xschem move_objects` typed, two clicks). Not built: the
  fault is the session's move. Since issue 2262 (2026-12-13) a thing being PLACED after such a
  wait (a text, a symbol, a copy pasted) no longer inherits the mark. **Since issue 2285
  (2026-12-13) the give-up of the wait takes the mark down and the wire ends the door took
  out of the selection**, so the plain move of this bullet leaves the wires, in the session
  and in the replay alike.
- **Ctrl-m, then the move TYPED instead of the click** (`xschem move_objects <dx> <dy>` while
  the key's move waits): the key took the wires, the typed command moves them, and the typed
  line has no word: the replay leaves the wires behind (older, the same before this item; the
  second reading's finding F8; not built). The typed line ends the wait (Open 1).
- **A script that calls `xschem move_objects stretch`** with the log on and writes no line of
  its own counts as the menu does: the click's line carries the word.
- **With a thing in hand** (a paste, a text, a symbol, a pin on the pointer) the doors set no
  bit: the note of the start is that thing's.
- `xschem get ui_state2` reads 65792 while a stretch door waits for its click with something
  selected (256 before): the new bit. After the CLICK that starts the move it reads as
  before (256). After the other ends of the wait (Escape, `u`, the same door again and
  Escape, a typed `xschem move_objects <dx> <dy>`, a way down and back) the bit stays up and
  it reads 65792 (measured by the closing read of this item), as the older bit of a waiting
  move stays up after Edit > `Move objects` and Escape (256). Harmless: the bit has one
  reader, the click that starts a waiting move, and every door that arms a wait assigns the
  whole of `ui_state2`, which takes the bit down. Not built: taking it down where a wait is
  given up is the ground of `abort_operation()`, another item's.
- A typed `xschem rotate` or `xschem flip` that waits for a click was not measured.

## Open (the user's to decide)

1. `xschem move_objects <dx> <dy>` (and `copy_objects`) typed by hand while a move waits for
   its click now ends the wait; before, it moved the selection and the wait went on. Options:
   keep it (no line of any session changes, and older logs replay right too); or leave the
   command as it was and have the click that picks the move up write a line that ends the
   wait in a replay (one line more in the log and in the Command window's pane).
