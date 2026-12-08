# 2000 — With every tab taken, the other doors into a new tab count the places first

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=3`

Item T of the ninth round of the batch `doc/claude/left_1915_batch/`: the card
`other-doors-into-a-new-tab-at-a-full-house` (issue 1988, Limits and Open 4), answered
`count` by the user on the morning of 2026-12-08. The receipt is
`doc/claude/left_1915_batch/receipts/R9-T-fix.md`; probes and logs are in
`/home/analog/gbs15/R9/T/` (the user's start: `reh/logs/t1_1920.txt`, `reh/logs/t1_1366.txt`;
the doors left as they are: `probe/doors-*.txt`).

## What a user did and saw

The editor has twenty places for windows and tabs together. Since issue 1988 the Descend
form counts them before it does anything. The other doors did not:

- File > `Open selected schematic in new window` (Alt+E) on a selected block, the bench
  edited: refused in both places (`Open in new window: could not open a new window or tab`),
  but only after it had asked `Already open`, written the bench's autosave file again and
  dropped the selection.
- The same entry with nothing selected: `Already open` was asked, then nothing was said
  and nothing opened, and the command answered as if it had opened a tab.
- The ` + ` at the end of the tab row, File > `Create new window/tab` (Ctrl+T) and the typed
  `xschem new_schematic create` (one command): nothing
  opened and nothing was said in any window (one line on the terminal xschem was started
  from).
- The typed `xschem schematic_in_new_window force` and `xschem symbol_in_new_window`:
  answered 1 (opened) with nothing opened.
- The tab menu's `Open` of the other view (schematic or symbol): nothing opened, nothing
  said, and the tab in front was switched to the symbol's kind of netlist.

No tab was taken over and no edit was lost at any of them.

## What it does now

A door that would make a new window or tab counts the places first, and with every place
taken it says its sentence before anything is asked, written or unselected; nothing else
happens. What needs no place comes before the count and is as it was: a window or tab that
already shows the sheet asked for (the question `Already open`, and the way to that tab),
and a selection or a name the door opens nothing for (its own refusal, or its old answer).

| door | Command window | status line |
|---|---|---|
| File > `Open selected schematic in new window`, Alt+E (a block selected, or nothing selected) | `Open in new window: could not open a new window or tab` | the same sentence |
| the ` + ` of the tab row; File > `Create new window/tab` (Ctrl+T) and its typed command `xschem new_schematic create`; File > `Open` into a new tab; the tab menu's `Open` of the other view; `Open selected symbol in new window` (Alt+I); the typed `xschem schematic_in_new_window` and `xschem symbol_in_new_window` | `New window or tab: could not open one, every place is taken (close a window or tab first)` | `Close a window or tab: no new one could be opened` |
| the Descend form, `New tab` or `New window` (issue 1988, as it was) | `hi_descend: could not open a new window/tab` | `Close a window or tab, or choose Current window: no new one could be opened` |

After a refusal the window in front, its level, its sheet, the mark of its edit, what is
selected, the number of places and the autosave file beside the cell (its bytes and its
time) are as they were; no box comes up. The typed commands answer that nothing was
opened: `xschem schematic_in_new_window force` answers 0, `xschem symbol_in_new_window`
answers 3 (refused and said).

The cure the sentences name, followed in the user's start right after the refusal: one tab
closed with Ctrl-w, then the ` + ` again: the new tab opens and nothing is said.

**The cause** was that the count was the last thing the two makers of a place did
(`create_new_tab`, `create_new_window`), after every question, and that they said it on
the error stream alone; and that `open_sub_schematic` asked, wrote and unselected before
it called them. Now both makers look first for a window or tab that shows the sheet (that
road is as it was), then ask `no_place_left`, which says the refusal through
`newwin_no_place`, then ask what is left to ask. `schematic_in_new_window` and
`symbol_in_new_window` ask it where they are about to make a place, after their look at
the selection. `open_sub_schematic` asks `hi_descend_house_full` (issue 1988's count)
after its own refusals and, with nothing selected, after `newwin_shown_elsewhere` has
found no other tab that shows the sheet; the tab menu's `Open` asks it after its own look
for such a tab.

## What did not change

- With a place free every door opens as before and says nothing (rows G1 to G3).
- The Descend form's door and its sentence (issue 1988); Alt+2 below the top level, which
  counts for itself and says its own sentence (issue 1981).
- A new xschem process (the keys and commands that start one for a sheet) needs no place
  and is not counted.
- The line on the error stream (`no more free slots`) is still written.

## Limits

- **File > `Open` of a sheet another tab shows still asks `Already open` first**, then
  says the sentence: that question is asked by the Open command itself before it reaches
  the makers. Measured with both items merged, in a full house: with `open_in_new_window`
  off (the default) File > `Open` needs no place and is never refused (`save file?` about an
  edited sheet, the file dialog, the refusal of a name that cannot be read, `Already open`,
  then the load into the window in front). With the setting on, and at a recent-file entry,
  the order is: the file dialog, the refusal of a name that cannot be read, `Already open`
  (twice at File > `Open` when answered OK, once at a recent-file entry), then the sentence.
  Nothing is saved, dropped or removed before the refusal: nothing is asked about an edit
  there, because the sheet in front stays. From an untouched
  untitled tab File > `Open` needs no place (it takes that tab over, as before) and is not
  refused.
- **A sheet another tab shows is still gone to in a full house**, as before: at
  `Open selected schematic in new window` pressed in a symbol's tab (it asks for the
  symbol's schematic), at the typed `xschem new_schematic create {} <file>` and at
  `xschem symbol_in_new_window` with nothing selected, `Already open` is asked once and
  `Cancel` goes to the tab that shows it (rows H1 to H3). Answered the other way (open it
  beside), the question is asked once and the refusal is said then; before this issue it
  was asked and then nothing was said and nothing opened. `open_sub_schematic` and
  `xschem symbol_in_new_window` answer 1 there, as they did
  (`/home/analog/gbs15/R9/Tv/p7.tcl`, lines `full/ok`). `Open selected symbol in new window` on a symbol a window already
  holds goes to that window and answers 2 (driven: `/home/analog/gbs15/R9/Tv/p2000.tcl`,
  line D3).
- **The typed `xschem schematic_in_new_window` answers as before for what it opens nothing
  for**: a device that is no block, two devices selected (0, nothing said), and, not
  forced, a block whose schematic a tab already shows (1, nothing said): rows H4 to H6.
  Not forced and with nothing selected it asks `Already open` first, as before (the sheet
  is shown by its own window).
- **The reopen flags of File > `Open`'s command** (`xschem load_new_window -lastclosed`,
  `-lastopened`; the two reopen keys run them when `open_in_new_window` is set): refused in
  a full house, they used to leave the tab in front read-only. That tab now stays as it
  was (row H7). Nothing else of that command was changed. The same holds for the command
  the two keys and File > `Open last closed` / `Open most recent` run with the setting off
  (`xschem load -gui -lastclosed`, `-lastopened`, routed to a new tab): refused in a full
  house, the edited tab in front is not made read-only and not announced as `Opened
  Read-Only` (row H8; the routed arm of the dispatcher's `load` branch counts a sheet as
  loaded only when a tab was made).
- A Waveform Viewer window takes one of the places (issue 1988, Limits). Asked for in a
  full house, its window's place is refused with the sentence above; what the viewer's own
  door says then was not driven.
- The sentence is said once for each thing refused: a start line that names more sheets
  than there are places would say it once for each sheet beyond the last place (read in
  the `load` command, not driven).
- The number of places is the editor's own; Tcl asks it through `hi_descend_house_full`
  (issue 1988), and row F0 asks that this count is the editor's.
- The status line is in view only when the schematic window fits the screen (issue 1988,
  Limits, third point).

## Rows

`tests/headless/test_doors_count_places_first_2000.tcl`, registered in both lists of
`tests/run_regression.tcl`. The house is filled for real, with no stand-in; the bench
holds an unsaved edit and its autosave file, the last tab another edited sheet.

- H1 to H3 (another tab shows the sheet asked for: `Already open` and the way to that tab,
  the old answer), H4 to H6 (the typed way with a selection it opens nothing for), H7 (the
  reopen flags: the tab in front is not made read-only): red on a build that counted
  before every look (`/home/analog/gbs15/R9/T/red2-*.log`).
- F1 (`xschem new_schematic create`), F2 (`xschem schematic_in_new_window force`), F3
  (`Open selected schematic in new window`, a block selected: no box, the block still
  selected, the autosave file's bytes and time as they were), F4 (the same door, nothing
  selected: no `Already open`), F5 (`xschem symbol_in_new_window`), F6 (the ` + ` pressed;
  a display), F7 (the tab menu's `Open` of the other view: the tab keeps its kind; a
  display): red on the code before this issue.
- Guards: F0 (the count), F8 (the Descend form's door says its own sentence once and the
  editor's none), G1 to G3 (one place free: the doors open and say nothing), F9, Z1.

## Open

1. File > `Open` in a full house asks `Already open` before the refusal when another tab
   shows the sheet (Limits, first point). Counting first there is a change to the Open
   command, which another item of this round owns.
2. The two sentences of the table's first and second row differ in their words. One
   sentence for all three rows was not built: each door keeps the words it had.
3. A typed command gets the short form in the status line too (the makers cannot tell a
   hand from a script). Issue 1988 left a typed `hi_descend` out of the status line.
