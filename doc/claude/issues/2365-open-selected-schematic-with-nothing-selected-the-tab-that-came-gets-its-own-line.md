# 2365 — `Open selected schematic in new window` with nothing selected: the tab that came gets its own line

**STAMP:** `v1 claim=fixed tree=ad64bbb83 stamped=2026-12-20 fix=taken open=3`

With nothing selected the door shows the sheet itself in a second tab (after the question
`Already open`). That tab had no line of its own in the session log: the menu and a typed
line left the bare `open_sub_schematic`, the Command palette and the key left nothing (the
key is Alt-e with the stock keys; in the Cadence key file Alt-e is Return to top and the
door has three doors: the menu, the palette, the typed line).
Now the door writes the line that makes the tab and asks nothing, where the door is the
whole press. Suite:
`tests/headless/test_same_sheet_tab_gets_its_line_2365.tcl` (registered, both lists).

## What a designer did and saw

Nothing selected; File > `Open selected schematic in new window`; the question `Already
open`, OK; a second tab shows the sheet; a wire is drawn there.

| door | the log held | given again with a display | given again with none |
|---|---|---|---|
| the File menu's entry | `open_sub_schematic`, the wire | the question comes again and waits | the line makes no tab: the replay stops there, no wire |
| a line typed in the Command window | `open_sub_schematic`, `#= 1`, the wire | the same | the same |
| the entry run from the Command palette | the wire alone | one tab, the wire in the bench | one tab, the wire in the bench |
| the key Alt-e (the stock keys; no key of the Cadence key file reaches this door) | the wire alone | one tab, the wire in the bench | one tab, the wire in the bench |

## Why

The nothing-selected arm of `open_sub_schematic` made its tab through `xschem new_schematic
create {} <file>` (the empty word is what lets the engine ask the question) and wrote
nothing. So each door wrote what it writes for a command it knows nothing of: the menu's
wrapper and the Command window the command itself, which asks again; the palette and the key
no line, because the entry asks with a box before it acts (issue 2359, its Open 2).

## What is built (`src/xschem.tcl`, `open_sub_schematic`)

The arm counts the windows and tabs before and after the open, the question `tab_door_run`
asks for the tab doors. Where one CAME it writes

    xschem new_schematic create 1 <the sheet's file>

the line the tab menu's `Open symbol` writes for its tab: given again it makes the tab and
asks nothing, with a display and without. The line is the door's own, so all four doors
leave it and none adds a line of its own beside it (a typed line still gets the Command
window's `#= 1`).

**Only where the door is the whole press** (`door_press_is_own`, the question the other
doors of the tree ask before they write a line of their own): the menu's entry, the palette's
row, the key, and a typed line that is the door alone. A line of the log takes the wrapper's
own line away, so under a typed line of several commands the tab's line was the ONE line of
the press: `xschem wire -400 -1400 -300 -1400 ; open_sub_schematic` left the tab's line
alone, and the log given again had the two tabs without the wire. The same for the door
before the wire and for a `source` whose lines draw a wire and take the door. There the arm
now writes nothing and the typed line stays whole and live, as before this issue (issue
2171's Limits: its replay presses the door again, which asks with a display and stops the
replay where none is).

Where no tab came the arm writes nothing and each door leaves what it left before: the
question answered Cancel leaves `# declined: open_sub_schematic` from the menu, the typed
line and the palette, and nothing from the key; a full house leaves the same comment.

## Limits

- The question answered Cancel while another tab shows the same sheet brings that tab in
  front (the engine's own answer to Cancel). No tab came, so no line that makes one is
  written; what the doors leave there is what they left before.
- The door with a block selected is not touched: its own line `open_sub_schematic <the
  block>` and the answers of its question.
- The line names the sheet by its file as the session had it. A log given again in another
  folder finds what that path finds, as every line that names a file.
- A typed line of several commands, a `source`, and a door inside `if`, `catch` or a proc
  keep their live line whole and get no tab's line (above).
- **The door after `after idle`, typed**: the timer presses the door with no wrapper to
  write the press, as a key does, so the tab's line is written beside the typed line; given
  again, the typed line presses the door once more: with a display the replay runs to its
  end with two tabs, then the timer asks `Already open` again and, answered OK, the session
  ends in three tabs where the first had two; without a display there are two tabs and
  nothing is said. The tree's question cannot tell a timer from a key.

## Rows

`tests/headless/test_same_sheet_tab_gets_its_line_2365.tcl`: each of the four doors (the
key by a real click on an empty place and the real key) with the question answered OK (the
lines gained, two tabs, the wire typed next in the second), that log given again in a fresh
xschem with a display (the question is not asked, two tabs, the wire in the second) and with
none; each door with the question answered Cancel (what it left before, one tab); the
menu's Cancel log given again; a full house; the door with the block selected; a typed
line that holds the door beside other work (a wire before it, a wire after it, a `source`,
the door inside `if`, `catch` and a proc: the typed line whole, and for the first three the
log given again without a display with the count of wires); the door after `after idle`; a
sheet whose folder's name holds a space, braces, a `$` and brackets with a command (the
line is one command, given again it makes that tab and runs nothing); the tab's line and a
wire written by hand and given again without a display; nothing left beside the fixture;
the test home and the pointer as the suite found them.
Changed: row D2171-L11 of `tests/headless/test_new_tab_door_writes_its_line_2171.tcl` held
the bare `open_sub_schematic` as the menu entry's line with nothing selected and the
question answered OK; it holds the tab's line now. Its `Cancel` half is as it was.

## Open

1. **The palette's entry leaves a line now.** Issue 2359's Open 2 chose no line for a
   palette entry that asks with a box and then acts. For this ONE entry the log now holds
   the line of the tab that came, written by the door and not by the palette. The other way:
   keep the palette as chosen there, by writing the tab's line only where the door was
   reached from the menu or a typed line; a palette session's log then has one tab where
   the session had two.
2. **The key answered Cancel leaves nothing**, where the menu, the typed line and the
   palette leave the comment of a door that did nothing. The key is Alt-e with the stock
   keys only: in the Cadence key file Alt-e is Return to top, no key reaches this door, and
   a designer with those keys does not meet this. Left as it was. The other way: the comment
   from the key too.
3. **`Already open` answered Cancel with the sheet in another tab** (the first limit).
   From the File menu, with the door taken in the second tab while the first shows the
   sheet, the first tab comes in front and the log gains `# declined: open_sub_schematic`
   and that tab's own line (`xschem new_schematic switch .drw <file>`), as before this
   issue; taken from the first tab, Cancel changes no tab. From the palette the same road
   was not driven. Nothing to choose at the menu; the other way would matter only where a
   door leaves the tab brought in front without its line.
