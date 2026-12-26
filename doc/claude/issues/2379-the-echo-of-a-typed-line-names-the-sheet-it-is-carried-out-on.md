# 2379 — With a second window open, the echo of a line typed in the Command window ends with the sheet the line started on, and a line that moved is followed by the sheet it ended on

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=2`

A line typed in the Command window acts on the current window, and the current window is
the one whose drawing area the pointer went into last. With two schematic windows that is
not something a designer can see, and a netlist or a save typed there went to the other
sheet with no word. Now, while the line could go to more than one window, its echo ends with
the sheet the line started on, and a line that moved the place itself (a load, a way down or
up, a switch to another window) is followed by one more tag: the sheet it ended on. Suite:
`tests/headless/test_typed_line_echo_names_its_sheet_2379.tcl` (registered, both lists).

## What a designer did and saw

Two schematic windows, `sheetA.sch` in the upper one and `sheetB.sch` in the lower one, the
Command window to the right of the upper one. Seen with a real pointer:

- A click in the lower window's drawing area (work on `sheetB.sch`). The pointer goes up
  across the upper window's sheet and then to the Command window's line. `xschem get schname`
  typed there answers the path of `sheetA.sch`: the line was carried out on the UPPER sheet.
  `xschem netlist` or `xschem save` typed there writes that sheet's netlist or file.
- The same click, and the pointer to the Command window by a road that goes round the upper
  window: the line is carried out on `sheetB.sch`.

The echo was the same both times, `> xschem get schname`: nothing said which sheet the line
had gone to. The same holds beside a tab detached to a window of its own, and beside a
Waveforms window: with the pointer in the Waveforms window last, a typed line acts on that
window's own context (`xschem get schname` answers a sheet `untitled.sch` that nobody made,
`xschem get instances` answers 0).

It is how the editor was made (a typed line acts on the current window), not a fault of
December 2026.

## What it does now

The echo of a typed line ends with the sheet the line STARTED on, in brackets after three
spaces, while more than one window holds a sheet:

    > xschem get schname   [sheetA.sch]

- **Only when the line could have gone elsewhere.** The rule asks the editor for its sheets
  (`xschem windows`) and counts the windows they are in: a second schematic window, a tab
  detached to a window of its own, or a Waveforms window makes two. With one window, with
  one tab or with several, the echo is the typed line and nothing more, as it always was;
  it is that again once the other window is closed.
- **The name** is the file name of the sheet the current window shows: the tab in front, at
  the level the window is at. A window that is one level down in a block is named by the
  block's sheet, and by the upper sheet again after the way up.
- **Two open sheets of one file name** (two files of one name in two folders, or a second
  view of one file in a window of its own) are told apart by the window's number before the name, the number
  the window's title bar shows in brackets and the Command window's own line
  `window 5 activated: sheetB.sch` says:

      > xschem get schname   [window 5, sheetB.sch]

- **A Waveforms window** that is current is named by the word Waveforms and its cell. The
  state's name and the word `(unsaved)` that its title bar adds are left out (they made the
  echo long):

      > xschem get instances   [Waveforms test_nfet_final]

  The sheet of no name that such a window keeps is not counted as a twin of a schematic
  window's sheet. Two Waveforms windows of one cell are told apart by their title bars' own
  words, the state's name and all, which a designer reads on the window (its title bar
  shows no number): `[Waveforms test_nfet_final (ngspice_state1)]` and
  `[Waveforms test_nfet_final (unsaved)]`. Only where the two titles read the same too, the
  window's number stands before the short words (`[window 6, Waveforms test_nfet_final]`),
  the number the line `window 6 activated:` says.
- **Where the line started, and where it ended.** The echo's words are read where the echo
  is written, before the line is evaluated: they name the sheet the line started on. A line
  can move the place itself and act afterwards. Typed with `sheetB.sch` current:

      > xschem load -gui /path/to/sheetC.sch; xschem netlist   [sheetB.sch]
      0
         [-> sheetC.sch]

  The netlist that line wrote is `sheetC.sch`'s. So when the line has come back and the
  current place is another one than the place it started on, one more tag is written after
  what the line printed and its answer: an arrow and the sheet the line ENDED on, in the
  same words as the first tag (the window's number for twins, `Waveforms <cell>`). With the
  session log on it is written after the log's own lines of the line, which the pane shows
  too, so it is the last line the pane gains. It has the echo's colour. The
  place is the window (by its number, which is never given twice), the level and the file,
  compared as they are, not by the words. It holds for a load, for a way down
  (`xschem descend`) and up (`xschem go_back`), for a switch to another window, and for a
  typed `xschem load <file>` alone, which with tabs on brings its sheet up as a tab of the
  MAIN window even when it is typed with another window current.
- **No tag of the end** follows a line that ended where it started, and none follows a line
  whose echo carried no tag: with one window, a line that puts another tab in front is
  echoed as it always was and nothing follows it.
- **A line that fails** is echoed the same way and its error follows as it did; if the place
  moved before the error, the tag of the end follows the error.
- **A line that closes its own window** (`xschem new_schematic destroy <its window> {}`) is
  echoed with the sheet of the window it closed, and the tag of the end names the sheet of
  the window that is current after it (the main window's, in the cases measured), also when
  that is the one window left. Both tags are written in the Command window's pane, as every
  echo is; nothing is written into the window that is gone.
- **Only the pane carries the two tags.** The line's own history (the Up key) and the
  session log hold the line as it was typed, so a log replays as before. A line entered
  while another is under way is refused as it was, with no echo.

The words are `ciw_line_target`'s (`src/ciw.tcl`; `ciw_waves_name` for a Waveforms window),
the place is `ciw_line_place`'s, and `ciw_exec` asks them: the words before the line is
evaluated, the place before and after it.

## Limits

- The tags say where the line started and where it ended; they do not change where it
  acts. The line still acts on the window whose drawing area the pointer went into last. A
  designer who reads the wrong sheet in the echo of a `xschem save` has already saved that
  sheet (its file holds what the window showed); the echo is what tells them.
- **A line of several commands** is one line to the two tags. The first names the place
  before its first command, the second the place after its last. They do not say which of
  the commands acted where, and a line that goes away and comes back
  (`xschem descend; xschem netlist; xschem go_back`) ends where it started: no tag of the
  end follows it, though its netlist was the block's.
- **Work that a line delays** (`after 1500 {xschem netlist}`) is carried out when its time
  comes, on the window that is current THEN. The line itself came back at once: its echo
  names where it started, and no tag knows where the delayed work was done.
- **A long line still breaks inside the brackets.** The pane wraps a long line where the
  row ends, at any character, as it did; a tag at the end of a line longer than the pane is
  wide can stand on two rows.
- A line that gives the sheet another file name (`xschem saveas <file> schematic`) counts
  as a move, the file being part of the place: its echo ends with the name the sheet had,
  and the tag of the end names the new file.
- With the session log on, the Command window also shows the log's own line of a window
  (`xschem new_schematic switch <window> <file>`) after the answer of the first line that
  works in another window than the log's last line did. That line is as it was, so the
  sheet can be read twice there. The tag of the end stands after the log's lines of the
  line, last.
- The tags are in the pane of a line typed in the Command window alone. A text given
  through Tools > `Execute TCL command`, a line of a replayed log, a text sent to the
  command port and a script carry none: they have no echo of this kind.
- With one window and several tabs nothing is added: the sheet the line acts on is the tab
  in front, which the window shows.
- Two sheets are twins by the file name alone, whatever their folders. A sheet in a tab
  that is not in front counts too, so the number can come where the two windows on screen
  show different names.
- The tag of the end names a sheet, not a window: after a typed load it does not say that
  the sheet came up in the main window.
- Without a display there is no Command window and no echo; the rule itself answers there
  as with one (rows H, K and E of the suite).

## Open

1. The form of the words where two open sheets have one file name: `[window 5, sheetB.sch]`
   was chosen because the title bar and the line `window 5 activated:` already name a
   window by that number. The other form is the number on every echo, also where the names
   differ.
2. The wider cure was not built and stays a choice: the Command window keeping the window
   last WORKED in (the last key or click on a sheet) and making it current for the line.

## Rows

`tests/headless/test_typed_line_echo_names_its_sheet_2379.tcl`:

- **H** (every arm) the rule's words with one window, two tabs, a second window, two sheets
  of one file name, a window marked as a Waveforms window, two of one cell and two states,
  two whose titles read the same, one file in two windows, a tab detached; and that the
  echo asks before the line is evaluated.
- **K** (every arm) one level down in a window and up again. **E** the tag of the end and
  the place it is compared by (every arm); its colour in the pane (a display); that it is
  the pane's last line after the log's own lines, and the log's file as it was (the session
  log on).
- **C** (a display) one window alone, one window again after the second was closed, two tabs
  and a line that changes the tab: the echo compared whole, no tag at either end.
- **P** (a real pointer) the road across the other window's sheet, the road round it, a
  line that makes the other window current, a line that fails, a line refused while another
  is under way.
- **S** two windows on sheets of one file name: the number in the echo is the number in
  that window's title bar; the twin's window closed by a line typed with the other twin
  current (the words change, the place does not: no tag of an end); the name alone again.
- **L** (the session log on) the log gains the window's own line and the typed line as it
  was typed; those lines given again act where the session's line acted; a line that moves
  leaves its tag of the end in the pane alone.
- **G** a load and a netlist in one line, a typed load alone, a way down and a netlist, the
  next line one level down, a way up and a question, a save under another name, a switch
  and a netlist, a line that moves and then fails, a line that closes its own window (two
  others left; the main window alone left): the echo, the netlist made, the tag of the end
  and the line before it.
- **T** a tab detached to a window of its own. **W** a real Waveforms window opened from a
  saved state of the library's test cell, nothing simulated.
