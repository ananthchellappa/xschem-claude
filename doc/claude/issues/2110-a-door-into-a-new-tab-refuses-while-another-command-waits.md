# 2110 — A door into a new tab or window refuses while another command waits, also under a key's dialog

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=4`

Item D of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`door-into-a-new-window-pressed-while-a-keys-dialog-waits-still-asks-already-open` of the
batch's decision page, answered by the user on 2026-12-09 with `inside` ("The door also
refuses when it is pressed while another command waits. It asks the fact itself."). First
written down as Open 2 of issue 2078 and as open card 1 of
`doc/claude/left_1915_batch/receipts/R10-JOIN-JT.md`. Receipt:
`doc/claude/left_1915_batch/receipts/R11-D-fix.md`; probes and logs in
`/home/analog/gbs15/R11/D/`.

## What a user did and saw

With a block selected on a bench, Shift+B pressed (its dialog `Text input` waits), and then
one of the doors that open the block beside its bench: File > `Open selected schematic in new
window`, its key Alt-e, the Descend form's `New tab` or `New window`, or the Cadence-style
key Ctrl-Shift-x. Each asked `Already open` over the dialog, and at `OK` made a tab or a
window while the dialog still waited. The same doors pressed while the form of a MENU's
command waited (Tools > `Insert text`) were already refused with one sentence (issues 2075
and 2078).

The cause: a key of the editor marks its window busy for as long as its script runs, the
dialog included, and says in `::key_mark_win` that the mark is its own. A door pressed while
that dialog waits (a Tk binding, a menu's entry, the Descend form) carries no mark, found one
mark on the window and took it for the pressing key's own (`alt2::other_mark`).

One more door, older: File > `Open selected schematic in new window` with NOTHING selected,
pressed while the form of Tools > `Insert text` waited, asked `Already open` and made a tab
on the bench, with no sentence.

## What it does now

Each of those doors is refused while another command waits, with one sentence and nothing
else. The Command window says

    Close the dialog of the command under way first, or let that command end: this window is busy with it, so nothing was opened (Open in new window)

and the status line of the schematic window says

    Close the dialog of the command under way first, or let it end (Open in new window)

with `(Descend)` in place of `(Open in new window)` at the Descend form's doors and at
Ctrl-Shift-x. `Already open` is not asked, no box comes, no tab or window is made, nothing
is written or unselected, and the dialog that waits is still there and keeps the keyboard.
After the dialog is closed the window's mark is off, as before.

How the door knows (`newwin_other_command_waits`, `newwin_inside_wait`,
`newwin_busy_refusal` in `src/xschem.tcl`): where the older test says no and the window IS
marked, the door asks where its press came from. Going outward through the commands under
way, a `tkwait` or a `vwait` met before the editor's own key handler means that the press was
handed out by the event loop of a command that waits; the mark on the window is then not this
press's. No new mark is put on anything. Alt-e runs through the editor's key handler and
takes its own mark off for the door; it now also withdraws the word `::key_mark_win` for the
door, so that the mark of the key whose dialog waits is not taken for Alt-e's
(`callback()`, `src/callback.c`).

With nothing selected, File > `Open selected schematic in new window` is refused the same way
(`open_sub_schematic`).

The session log: a press of the File menu's entry that was refused this way leaves no line
(it left a live `open_sub_schematic`, which a replay ran as a door that opened a tab); the
door's line typed in the Command window goes in as a comment (`# declined: ...`).

The same door given up at its question, with nothing waiting: `Cancel` at `Already open` of
File > `Open selected schematic in new window` left the live line `open_sub_schematic`, and
a replay of the log asked nothing and made a tab the session never had. Now the question
tells the wrapper that writes the press (`already_open_beside_ask`, `newwin_press_declined`
in `src/xschem.tcl`): the File menu's entry leaves the comment `# declined:
open_sub_schematic`, and the door's line typed in the Command window goes in as its comment.
A press that no wrapper writes (Alt-e, Ctrl-Shift-x, the Descend form) left no line and
leaves none. The press answered `OK` logs what it logged.

**Narrowed in the twelfth round (issue 2171, 2026-12-11).** Both comments are written only
where the typed line IS the door's line. A typed line that did other work and then met the
refused door (`source <file>`, a line of several commands) was written whole as a comment,
and a replay of the log lost that work; it stays the live typed line now (row `D2171-R3`
of `test_new_tab_door_writes_its_line_2171`).

What was not changed: with no other command under way each door asks `Already open` and opens
at `OK`; a key of the editor's table whose own script runs the door is not refused for its
own mark; a door run from the event loop of a wait while the window is not marked (a script
that waits) opens as before.

## Limits

- A key held down says the sentence at every repeat.
- The sentence names a dialog. It is said as well where the command that waits has none (a
  key's script that waits for something with the window marked): "or let that command end"
  is then the part that applies.
- In the Cadence-style key set Alt-e is `return to the top`, not this door; the door's key
  there is Ctrl-Shift-x.
- A wait made in C with no `tkwait` or `vwait` under it is not seen by the new test; the door
  then decides by the window's mark, as before.
- With every place for a tab taken the full-house sentence comes first, as before.
- The Descend form itself (the key `e`) still opens while ONE other command waits; its `New
  tab` and `New window` are then refused at `OK` with this sentence. Older.
- A dialog that holds the pointer and the keyboard (`Ask Save`) cannot be left by a hand for
  one of these doors; nothing was changed there.
- A key that the user's own settings put into the editor's key table for one of these
  commands writes its line into the session log after a refused press, as before (not
  measured: no key of the stock set or of the Cadence-style set does this).
- A menu pick that waits and a door of the File menu refused inside its wait: the pick's
  own line is not written. Measured with `--logdir`, the stock keys, on this code and on the
  code before the round: Tools > `Insert text`, File > `Open selected schematic in new
  window` pressed inside the form's wait (nothing selected), then the form's `OK` and a
  click. The text is placed and its line `xschem text ...` is in the log on both; the pick's
  line `xschem place_text` is in neither (with nothing pressed inside, both write it). Before
  the round the door asked `Already open` there and left a live `open_sub_schematic`; now it
  leaves nothing. The session's "already written" flag is one for the session (older).
- The Descend form's `New tab` given up at `Already open` after `hi_descend ...` was typed in
  the Command window goes through the same question and the same note; not driven.
- With nothing selected the File menu's entry asks `Already open` inside `xschem
  new_schematic create`; a `Cancel` there is as it was (not measured).
- Driven with the stock key set and, for Ctrl-Shift-x, with the binding line of
  `src/cadence_style_rc` itself; see the receipt for what was pressed in the user's form.

## Open (the user's to decide)

1. Alt-e is refused like the File menu's entry (it is that entry's key and the same door);
   the card named the entry, Ctrl-Shift-x and the Descend form. The alternative: leave Alt-e
   asking `Already open` under a key's dialog.
2. The refusal holds for a line typed in the Command window and for a script too
   (`open_sub_schematic`, `hi_descend target=new_tab ...` run while a dialog of another
   command waits in a marked window): before, such a line asked nothing and made the tab
   under the dialog. The alternative: refuse only a door a hand presses.
3. (confirm) The door given up at `Already open` is a comment in the session log (`#
   declined: open_sub_schematic`). The other option: as before the round, the live line.
4. The property form of `q` stays up with no mark on the window (no command waits under
   it), so every door still asks `Already open` over it and at `OK` makes the tab. Measured
   in the user's form at 1366x768, on this code and on the code before the round: one letter
   typed in the form's name field, Ctrl-Shift-x, `OK` at the box (the block's tab comes in
   front, the form stays up), then the form's `OK`: the form closes, the typed edit is on
   neither sheet, `*` stays off on both, and nothing is said. Without the door the same
   `OK` renames the block. `refuse`: the door says its sentence while the property form is
   up. `leave`: as it is.
   **Answered `refuse` in the twelfth round (2026-12-11): built as issue 2170.** This file's
   stamp line counts this point until the landing.

## Suite

`tests/headless/test_door_refuses_while_another_command_waits_2110.tcl` (both registration
lists): rows K1 to K4 (Shift+B's dialog waits; the File menu's entry, Ctrl-Shift-x as a key
on the canvas, the Descend form's `New tab`, Alt-e), K5 (the form of Tools > `Insert text`,
nothing selected), K6 (the door's line typed in the Command window), G1 to G3 (what must
stay), N1 (the same test where there is no display), and with `--logdir` L1 and L2 (what the
session log holds after a refused press), L3 (a line typed in the Command window whose form
waits keeps its own entry when a door is refused inside the wait; seen red with the stop at
the first wait taken out of `newwin_press_wrapper`), L4 and L5 (a replay of what a refused
press wrote opens no tab), L6 (`Cancel` at `Already open` of the File menu's own entry: no
live line, the comment), L7 (a replay of that part asks nothing and makes no tab) and L8 (the
same `Cancel` after the door's line was typed).
