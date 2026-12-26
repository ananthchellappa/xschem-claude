# 2379 — With a second window open, the echo of a line typed in the Command window ends with the sheet it is carried out on

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=2`

A line typed in the Command window acts on the current window, and the current window is
the one whose drawing area the pointer went into last. With two schematic windows that is
not something a designer can see, and a netlist or a save typed there went to the other
sheet with no word. Now, while the line could go to more than one window, its echo ends with
the sheet it is carried out on. Suite:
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

The echo of a typed line ends with the sheet the line is carried out on, in brackets after
three spaces, while more than one window holds a sheet:

    > xschem get schname   [sheetA.sch]

- **Only when the line could have gone elsewhere.** The rule asks the editor for its sheets
  (`xschem windows`) and counts the windows they are in: a second schematic window, a tab
  detached to a window of its own, or a Waveforms window makes two. With one window, with
  one tab or with several, the echo is the typed line and nothing more, as it always was;
  it is that again once the other window is closed.
- **The name** is the file name of the sheet in front in the current window (the tab in
  front; the level the window is at).
- **Two open sheets of one file name** (two files of one name in two folders, or a second
  view of one file in a window of its own) are told apart by the window's number before the name, the number
  the window's title bar shows in brackets and the Command window's own line
  `window 5 activated: sheetB.sch` says:

      > xschem get schname   [window 5, sheetB.sch]

- **A Waveforms window** that is current is named as its title bar names it:

      > xschem get instances   [Waveforms test_nfet_final (ngspice_state1)]

  The sheet of no name that such a window keeps is not counted as a twin of a schematic
  window's sheet.
- **The words name the window the line STARTED in.** They are read where the echo is
  written, before the line is evaluated: `xschem new_schematic switch .drw` typed with the
  lower window current is echoed as `> xschem new_schematic switch .drw   [sheetB.sch]`,
  and the line `window 3 activated: sheetA.sch` follows it.
- **Only the echo carries them.** The line's own history (the Up key) and the session log
  hold the line as it was typed, so a log replays as before. A line that fails is echoed
  the same way and its error follows as it did. A line entered while another is under way
  is refused as it was, with no echo.

The rule is one proc, `ciw_line_target` (`src/ciw.tcl`), asked once by `ciw_exec`.

## Limits

- The words say where the line is carried out; they do not change where. The line still
  acts on the window whose drawing area the pointer went into last. A designer who reads
  the wrong sheet in the echo of a `xschem save` has already saved that sheet (its file
  holds what the window showed); the echo is what tells them.
- With the session log on, the Command window also shows the log's own line of a window
  (`xschem new_schematic switch <window> <file>`) after the answer of the first line that
  works in another window than the log's last line did. That line is as it was, so the
  sheet can be read twice there.
- The words are in the echo of a line typed in the Command window alone. A text given
  through Tools > `Execute TCL command`, a line of a replayed log, a text sent to the
  command port and a script carry none: they have no echo of this kind.
- With one window and several tabs nothing is added: the sheet the line acts on is the tab
  in front, which the window shows.
- Two sheets are twins by the file name alone, whatever their folders. A sheet in a tab
  that is not in front counts too, so the number can come where the two windows on screen
  show different names.
- A line that makes a new window (`xschem load` of a file typed with a sheet open) is named
  by the sheet it started on, not by the one it opened.
- Without a display there is no Command window and no echo; the rule itself answers there
  as with one (rows H of the suite).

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
  of one file name, a window marked as a Waveforms window, a tab detached; and that the echo
  asks before the line is evaluated.
- **C** (a display) one window alone, one window again after the second was closed, two tabs:
  the echo compared whole.
- **P** (a real pointer) the road across the other window's sheet, the road round it, a
  line that makes the other window current, a line that fails, a line refused while another
  is under way.
- **S** two windows on sheets of one file name: the number in the echo is the number in
  that window's title bar; the name alone again once the twin's window is closed.
- **L** (the session log on) the log gains the window's own line and the typed line as it
  was typed; those lines given again act where the session's line acted.
- **T** a tab detached to a window of its own. **W** a real Waveforms window opened from a
  saved state of the library's test cell, nothing simulated.
