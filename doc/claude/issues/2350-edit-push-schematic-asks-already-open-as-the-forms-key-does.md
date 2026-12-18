# 2350 — Edit > `Push schematic`, then `New tab` or `New window` and `OK`, asks `Already open` as the form's key does (it opened the block beside its bench with nothing asked)

**STAMP:** `v1 claim=fixed tree=fcc8b7179 stamped=2026-12-18 fix=taken open=3`

Found on 18 December 2026 while the roads of the Descend form were driven for issue 2329.
Older than that issue: the hole is in issue 1961's table of doors, which names the form's
key and not the menu's entry.

## What a designer did and saw

On a test bench with an unsaved edit, the block selected, Edit > `Push schematic`: the form
`Descend into x1`. `New tab` (or `New window`) and `OK`: the tab comes up one level down, on
the block, and nothing is asked. The same form reached by its key asks the box `Already
open` first (issue 1961), because the tab holds the bench above the block and two views on
one sheet do not keep their unsaved edits apart.

Measured on the code before (18 December 2026, by script on a private display, a fresh
xschem for each session, the entry pressed through the menu's own command, the bench edited
by a wire typed in the Command window, the box a stand-in that counts): the entry, `New tab`
then `OK`: the box asked 0 times, a second tab one level down on the block; the same with
`New window`; the form's key, `New tab` then `OK`: asked once.

## Why

The box is asked of a request that carries the mark of a door a hand uses
(`already_open_beside_ask`, `already_open_by_hand`; issue 1954's rule). The form's key marks
its request (`hi_descend_keybind_script` runs the command under `by_hand`). The menu's entry
runs the bare command `hi_descend`, and nothing marked it.

## What it does now

A press of the command that came through the wrapper of a menu pick, as that entry's whole
command, runs the form under the same mark (`hi_descend`, `hi_descend_pressed_in_menu`,
`src/xschem.tcl`). So the entry, `New tab` or `New window` and `OK` asks the box once,
before anything is opened; the box, its title, its words and what its answers do are issue
1961's:

- `OK` opens the tab or window on the block, as before;
- `Cancel` opens nothing: the bench keeps its edit, its level and its selection;
- the box's window closed answers as `Cancel` does.

The entry's command is not changed, so the session log holds what it held: the door's own
line where the block was opened (`hi_descend_newwin x1 ...`), the comment `# declined:
hi_descend` where the box was answered `Cancel` (issue 2329's comment of a form that did
nothing), and no line for a pick the entry only arms. A log given again asks nothing (a
line of a log is script text) and ends as the session did.

## Limits

- **The mark is taken in the command, not written at the entry**: the entry's `-command`
  stays `hi_descend`, because the wrapper of a menu pick writes and compares that text
  (the comment of a form that did nothing, the pick that writes no line). A program that
  presses the menu's entry is asked too, as issue 1954 has it for every door: the door
  carries the mark, whoever pressed it.
- **`Current window` asks nothing**, as before: no second view of the bench comes of it.
- **The command as script text is not asked**, as before (a `--script` file, a line of a log
  given again, a line on the pipe): it gets the tab it got. A line typed by hand in the
  Command window (`hi_descend`, then `New tab` and `OK`) IS asked, on the code before and
  now: a typed line carries a mark of its own (issue 1954).
- With nothing selected the entry arms the pick; the click that ends it carries its own
  mark, as issue 1961 built it. Not driven here.
- The mark stands while the form waits, as it does for the key.
- Driven by script (the rows below; the real box in one of them) and by hand with a real
  pointer in a designer's own form (18 December 2026: the entry, `New tab` and `New window`,
  the box answered `OK` and `Cancel`). Not driven on Windows.

## Open (the user's to decide)

1. CONFIRM. **The entry asks as the key does.** Options: as built; `leave` (the entry asks
   nothing, as before).
2. CONFIRM. **The mark is taken in the command where its press came through the menu's
   wrapper**, so that the lines of the session log stay what they were. Options: as built;
   `at-the-entry` (the entry's own command carries the mark, and the wrapper of a menu pick
   learns to read through it).
3. CONFIRM. **No tip-of-the-day question.** Options: as built; `ask`.

## Tests

`tests/headless/test_push_schematic_menu_asks_already_open_2350.tcl` (registered on the
display arm; its rows need the display and print a `skip:` line without one). Every row is a
fresh xschem with a session log of its own, the bench edited by a typed wire:

- `M1` `M2` (the entry, `New tab` then `OK`: asked once; `OK` opens the tab; a wire there and
  the key `u`; that log given again asks nothing and ends as the session did);
- `M3` `M4` (`Cancel` in the box: nothing opened, the bench keeps its edit and selection;
  Delete and `u`; the comment in the log; that log given again);
- `M5` `M6` (the same two with `New window`);
- `M7` (the real box: its title `Already open`; its window closed opens nothing);
- `M8` `M9` `M10` (guards: the form's key asks as before; `Current window` asks nothing; the
  command as a line of a log given again asks nothing).

Seen red on the code before the change: `M1`, `M3`, `M5`, `M6`, `M7` (the box asked 0
times, the block opened).
