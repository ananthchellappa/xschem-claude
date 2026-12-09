# 2075 — A door into a new tab that is going to be refused says so before the box `Already open`

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=2`

Item T of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`already-open-is-asked-at-doors-that-are-then-refused` (issue 1992, Limits and Open 3; issue
2000, Limits and Open 1), answered `first` by the user on 2026-12-08. The receipt is
`doc/claude/left_1915_batch/receipts/R10-T-fix.md`; probes and logs are in
`/home/analog/gbs15/R10/T/`.

## What a user did and saw

At some doors into a new tab the box `Already open` came first, was answered, and the door
was then refused: the question was asked for a tab that could not open. Measured on the code
before this change (`tests/headless/test_refusal_before_already_open_2075.tcl` against that
build, on a display):

**The bench edited, its autosave file not writable** (`chmod a-w <cell>~.sch`), a block
selected:

- the Descend form's `New tab` and File > `Open selected schematic in new window`: the box,
  `OK`, then a tab was made, was given the bench's edits, tried to write the autosave file,
  and was taken down again. The Command window got two sentences: the autosave sentence (said
  for the write that tab tried) and the refusal;
- the File menu's entry also left a `0` under them: the menu shows what its command answers,
  and this one answers 0 when it opened nothing;
- with another xschem session's autosave file beside the edited bench both doors asked the
  box before they refused too, and the File menu's entry left the block unselected.

**Every place for a window or a tab taken**, and another tab shows the sheet asked for:

- File > `Open selected schematic in new window` pressed in a symbol's tab, the typed
  `xschem new_schematic create {} <sheet>` and `xschem symbol_in_new_window`: the box;
  `Cancel` went to the tab that shows the sheet, `OK` was refused with the sentence;
- a recent-file entry and the typed `xschem load_new_window <sheet>`: the box once, then the
  sentence; File > `Open` with the setting `open_in_new_window` on: the box twice, then the
  sentence.

Nothing was lost at any of these doors.

## What it does now

**The refusal comes first.** With the edited bench's autosave file there and not writable,
both doors are refused before anything is asked, written, unselected or made. As the product
says it, in the status line:

`Not going down: File > Save first (autosave file not writable).`

and in the Command window, at File > `Open selected schematic in new window`:

`Open in new window: not going down. 'tb.sch' has unsaved edits and its autosave file cannot
be written (<folder>/tb~.sch): File > Save first, or make that file and its folder writable,
then go down again. The way back up would lose the edits. The sheet is as it was.`

The first words name the door the hand used: the Descend form's `New tab` and `New window`
say the same sentence beginning `Descend:`, and the form's door into a symbol view `Descend
symbol:`.

No box comes up, no tab is made, the autosave sentence is not said, and the File menu's entry
leaves no `0` (nor a `1` after a tab that opened: the answer of that command is for a
script). The bench, its `*`, the selected block, the count of tabs and the autosave file's
bytes and time are as they were.

Beside another xschem session's autosave file the refusal (issue 1999's, in its words) comes
before the box as well, and the block stays selected.

From a second tab that holds an edit of its own the same doors are refused in the words about
the other tab (issue 2076).

**Only where the tab was refused after the box.** The refusal comes first when the autosave
file cannot be written and the bench's own file can. In a read-only library (the cell file
read-only too, or the whole cell folder) the tab the door makes shows the bench read-only,
takes no edit and was never refused: there the door goes on as it always did (`Already open`,
`OK`, the block opens in a new tab, nothing is said, the first tab keeps its edit and its `*`).

**In a full house** nothing is asked for a tab that cannot be made:

- where ANOTHER tab shows the sheet asked for, the door goes to that tab, as its `Cancel`
  did: File > `Open selected schematic in new window` pressed in a symbol's tab, `xschem
  new_schematic create {} <sheet>`, `xschem symbol_in_new_window` with nothing selected;
- File > `Open` with `open_in_new_window` on, a recent-file entry and `xschem load_new_window
  <sheet>` say the sentence and stay where they are:
  `New window or tab: could not open one, every place is taken (close a window or tab first)`
  (status line: `Close a window or tab: no new one could be opened`);
- where only the tab in front shows the sheet asked for (`xschem new_schematic create {} <the
  sheet in front>`, `xschem schematic_in_new_window` not forced), the sentence.

With a place free, and with an autosave file that can be written, every door asks `Already
open` as before; `Cancel` opens nothing and writes nothing.

**The cause.** `open_sub_schematic` and `hi_descend_newwin` asked the box and only then wrote
the autosave file, made the tab and went down in it, where the way down's own check refused.
Both now ask `newwin_refused_first` where the box would be asked: issue 1999's refusal
(`newwin_foreign_refusal`), then `xschem backup unwritable` (`door_unwritable_check()`,
`src/save.c`), which says what the way down from this window would say, with the door's
first words, and writes nothing; it answers nothing where the sheet's own file cannot be
written.
In a full house `create_new_tab()` and `create_new_window()` (`src/xinit.c`) count the places
before their box, and the `load` and `load_new_window` commands and `ask_new_file()` ask
nothing where the open needs a tab and none can be made; the makers say the sentence as they
did after the box. `menu_action_logged` (`src/action_registry.tcl`) does not show the answer
of `open_sub_schematic`.

**The join of this round (with issues 2040 and 2078).**

- *One first word at each door.* The refusal beside an autosave file that is not this
  window's (another xschem session's, or another tab's after a way up that showed this tab's
  own bench: issue 2040) began `Open in new window:` at the Descend form's doors too. It now
  begins with the door's own word there, `Descend:` (`Descend symbol:` for a symbol view), as
  that door's other refusals do; the File menu's entry keeps `Open in new window:`
  (`newwin_foreign_refusal` takes the word from `newwin_refused_first` and from
  `hi_descend_newwin`). Row A7, and row T3c of the suite of issue 2040.
- *A form waits in the window in front: the door refuses first.* With the window marked busy
  by a command whose form is up (Tools > `Insert text`, a key's dialog), File > `Open selected
  schematic in new window` and the Descend form's `New tab` and `New window` went on: the box
  `Already open`, a tab made and given the bench's edits. `newwin_refused_first` now asks
  first whether the window carries a mark that is not the door's own key's
  (`alt2::other_mark`, `src/alt2_toggle_view.tcl`, issue 1981's test), and then says one
  sentence, the one Alt-2 says there with the door's name, in the Command window and in the
  status line (`Close the dialog of the command under way first, or let it end (Open in new
  window)`): no box, no tab, nothing written or unselected. Rows J1, J2; J3 holds that the
  form's own command (`hi_descend target=new_window ...`), which an older guard of its own
  stops before the door, makes and asks nothing.

## Limits

- **A door pressed while a KEY's dialog waits, by a menu entry or by a key that Tk binds
  itself (the Cadence-style Ctrl-Shift-x of `src/cadence_style_rc`), is NOT refused first.**
  With Shift+B's dialog `Text input` up the window's count is 1 and `::key_mark_win` names
  the window, so `alt2::other_mark` takes that one mark for the key's own and answers 0: the
  door goes on as before the join (`Already open` is asked). Measured at the join with the
  three doors (`/home/analog/gbs15/R10/JT/probe/p2.tcl`); the first open card of
  `doc/claude/left_1915_batch/receipts/R10-JOIN-JT.md`. The clause holds where the mark is
  not a key's (a form of a menu's command, a wait of a run) and for a second key that goes
  through the editor's own key handler.
- Only a plain autosave file that is there and cannot be written is refused first. A full
  disk, a link or a folder under the autosave file's name, and a folder that takes no new
  file while no autosave file is there are found by the write alone: at those the box still
  comes first, as before.
- With a device that is no block selected (or a block whose schematic is not there) the door
  says that refusal, as before, and with the autosave file read-only a tab is still made and
  taken down for it (row G3 reads the sentence and that no tab is left; the making of the
  tab is read from the code).
- In a full house File > `Open` (setting on) and a recent-file entry do not go to the tab
  that shows the sheet: they say the sentence. Their `Cancel` never went there.
- With separate windows instead of tabs and every place taken, a sheet that another window
  shows is answered with the sentence; that window is not brought to the front (its `Cancel`
  did not do that either). Read, not driven.
- File > `Open` with `open_in_new_window` on from an untouched untitled tab takes that tab
  over and needs no place: `Already open` is asked there (once, where it was asked twice).
  Read, not driven.
- Without a display the typed `xschem new_schematic create {} <the sheet in front>` in a full
  house says the sentence in the Command window's record, where it said nothing.
- A bench that has no file of its own (never saved, or its file gone) in a folder that cannot
  be written, the autosave file read-only: as before, the box comes, a tab is made and taken
  down again, and two sentences are said (the autosave sentence, and `Descend: not going down.
  ... File > Save as ...`). The door does not open there, and the refusal does not come first.
- The other refusals of File > `Open selected schematic in new window` keep their first
  words: some begin `Open in new window:`, and the ones the way down in the new tab says (a
  device that is no block, a schematic that is not there) begin `Descend:`.
- The bench's folder gone from the disk: as before, the door makes a tab, takes it down,
  drops the selection and says `Open in new window: cannot descend into the selected instance
  (no-selection)`.
- The way down's short form says `(folder not writable)` for a read-only cell file in a
  folder that can be written (older words of the way down). The doors do not say them: with
  the cell file read-only they open.
- At 1366x768 with a saved window taller than the screen the status line is below the screen:
  a refused pick then shows no box, and the sentence is read in the Command window.

## Open (the user's to decide)

1. The File menu's entry no longer shows `1` in the Command window after it opened a tab
   (it showed the command's answer). The alternative: keep the `1` and leave out only the `0`.
2. In a full house File > `Open` (setting on) and a recent-file entry say the sentence where
   another tab shows the sheet. The alternative: go to that tab, as the other doors do.

## Rows

`tests/headless/test_refusal_before_already_open_2075.tcl`, registered on both arms. Rows A:
the two doors with the autosave file read-only, each with its first words (A1 to A4), the
form's door into a symbol view (A8), the File menu's own command (A5), another session's file
(A6, A7: each door with its own first word). Rows J1 to J3 (a display): a form waits in the
window in front, the door refuses first (the join with issue 2078). Rows R1 to R4: the bench's own file read-only too (the cell file; the whole
folder), at the File menu's door and at the form's `New tab`: the door opens. Rows B: the full house, the doors that go to the tab (B1 to
B3), the sentence where only the tab in front shows the sheet (B4), a recent-file entry, File
> `Open` with the setting on and `xschem load_new_window` (B5 to B7, a display). Rows G: what
stays (the box with a file that can be written and with a place free; a device that is no
block). Rows H1 to H3 of `tests/headless/test_doors_count_places_first_2000.tcl` say what
those doors do now.
