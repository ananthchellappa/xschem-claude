# 2098 — A No at a save's question writes the tab's autosave file; a way up that was not made leaves no live line in the session log

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=3`

Item A, part 2, of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`after-a-quit-stopped-at-save-anyway-no-the-tabs-edit-is-in-no-file`, answered `write` by the
user on 2026-12-09, and two things the reading of part 1 (issue 2096) handed to this part. The
receipt is `doc/claude/left_1915_batch/receipts/R11-A-fix.md`, section `## Part 2`.

## What a user did and saw

Two tabs on one bench, an edit in each. The second tab saved the bench: a save removes the
bench's autosave file (`tb_bandgap~.sch`). Then File > `Quit Xschem` in the first tab, `Yes` at
`Save changes before quitting?`, and `No` at the save's own question (since issue 2096:
`Another tab or window of this xschem has saved 'tb_bandgap.sch' since this tab read it.` /
`Save this tab's sheet over it?`; for a change no tab of this xschem made: `Has been changed
since opening.` / `Save anyway?`). The Quit stopped, as it should. The first tab stood on its
bench with its edit and its `*`, and there was NO autosave file beside the cell: the edit that
the `No` was said to keep was in the window alone until the next edit or way down wrote the
file. A crash in between lost it. The same after that `No` at Ctrl-w, at the window's close
button, at Ctrl-s, at File > `Save`, at File > `Clear Schematic`, at a typed `xschem load` and
at the way up from a block.

And, older: Edit > `Pop` (Ctrl-e) in an edited block, answered Cancel, or answered `Yes` when
the save then did not happen, left the line `xschem go_back` in the session log although the
tab had not gone up. A replay of that log ran the way up once more: its question came up
again, and the replay waited there.

## What it does now

**The `No` writes the tab's autosave file.** Right after a `No` (the button, the key, Escape,
the box's corner) at one of the save's two questions, the tab's sheet is written to its
autosave file, by the writer the way down uses (`backup_after_declined_save()`, called by
`save_schematic()`, `src/save.c`). The edit is in a file again as soon as `No` was said. At
every door whose save asks: File > `Quit Xschem`, Ctrl-w, the window's close button, Ctrl-s,
File > `Save`, the toolbar's Save, File > `Clear Schematic`, a load typed over the window, the
way up from a block. The sheet, its `*`, its undo list and the cell on the disk are as they
were; the door stops as before.

It writes ONLY when nothing stands under the autosave file's name. A file that is there is
left byte for byte as it is: it is this tab's own (it holds the sheet), another tab's, or
another xschem's (two xschem started from two terminals on one cell: the second reading of
this part measured it by hand with a real second process, its rows `n_proc2`, the file byte
for byte and time for time as that process wrote it; row N2 reads a file this xschem did not
write, no row starts a second process). Nothing is written when the sheet holds no edit, and
nothing with the autosave off.

**A tab that holds nothing of its own keeps its marks and no file.** A tab that only CARRIED
the bench (a door opened it on a block, it went up and shows the other tab's unsaved sheet,
and it made no edit of its own) writes nothing at its `No`: its sheet is OLDER than the cell
the other tab saved, and a file of it would be offered at the next start as unsaved edits
newer than the cell (issue 2097's rule: such a tab does not write its older bench into the
autosave file). One test, `sheet_only_carried()` (`src/save.c`), is asked by this `No` and by
that tab's way down, so the two answer alike. Row A2098-D8, at Ctrl-s, Ctrl-w and Quit.

When the write fails (the folder takes no new file, the disk is full), the sentence of an
edit whose autosave failed is said as it is (issues 1974 and 1992: `autosave_failed_say`),
once, in the Command window, with its short form on the status line.

**A way up that was not made is a comment in the session log.** `go_back()` (`src/actions.c`)
now writes one comment where it returns with the level kept, in place of the live line the
menu's, the toolbar's or the typed line's wrapper wrote:

| the way up was not made because | the log's line |
|---|---|
| Cancel at `Save changes to this cell before returning to the upper level?` | `# declined: xschem go_back` |
| `Yes`, then `No` at the save's question | `# not saved, answered No: xschem go_back` |
| `Yes`, and the write failed | `# failed: xschem go_back` |
| the answer was given after another tab came in front (issue 2116) | `# declined: xschem go_back` |

A replay of such a log in a fresh xschem ends in the block with its edit, where the session
ended. A way up that is made writes `xschem go_back`, once, as before.

With a move in hand at that way up (issue 2113 gives it up before the question) the comment
is written all the same, after the give-up's sentence, and the log holds no line of the move:
the replay ends in the block with its edit and the device in its place (row A2098-G1m, the
join of the eleventh round).

## Limits

- A file that stands under the autosave file's name is never written by this, so with two
  tabs that each hold an unsaved sheet of one bench, and one tab's sheet in the file, a `No`
  in the other tab leaves that tab's sheet in its window alone, as before. Two tabs on one
  sheet do not keep their unsaved edits apart (issue 2040's words).
- AND THE REVERSE: the file a `No` wrote holds this tab's sheet ONLY UNTIL THE OTHER TAB'S
  NEXT EDIT OR WAY DOWN, which writes that tab's sheet under the same name and says nothing.
  The other tab is always open in the state the card is about (its save made the question),
  so "the edit is in a file again" holds until then, and from then on this tab's sheet is in
  its window alone, as it was before this issue. One autosave file for a cell among the tabs
  is issue 2040's ground (its Open 2 and 3, the user's). Row A2098-O3.
- Two xschem PROCESSES on one cell take each other's autosave file at an EDIT and at a save
  (older, not this issue's: a defect card of this part's receipt). The write of this issue
  looks first and leaves the other process's file.
- This tab's own autosave file that does not hold the last edit (the edit's write failed and
  its sentence was said) is not tried again at the `No`.
- A dangling symbolic link under the autosave file's name is left: nothing is written.
- The `No` at the question before an empty sheet goes over a design (issue 1974) is not one of
  the two questions: the sheet holds nothing to write.
- An answer given after another tab or window came in front writes nothing, in either tab.
- The comment of the way up is written by the form that asks (Edit > `Pop`, Ctrl-e, BackSpace,
  the toolbar, the context menu, a typed `xschem go_back`). The session log holds no switch
  of tabs (older), so a session of two tabs replays in one tab.
- After a `No` under Ctrl-w pressed in a BLOCK, the tab stands on the bench (the close walked
  up to save it). Not changed here: the way down's step (issue 2097) takes the road away for
  a tab that only carried the bench; for a tab that edited the bench itself, putting it back
  in the block needs the close's walk to note where it started.
- A Quit pressed in ANOTHER tab than the one whose save asks (one bench in two tabs, an edit
  in each, `Yes`, `Yes`, `No`): the Quit stops and, as a Quit that stops always did, the tab
  it was pressed in comes back in front. The Command window's `Not saved: ... this tab keeps
  its sheet ... (File > Save as)` then stands under that tab, though it speaks of the other
  one (the tab the box named by its number). Nothing is lost: the other tab has its `*` and
  its sheet is in the autosave file. Row A2098-J1; an open card of the eleventh round's join
  (`doc/claude/left_1915_batch/receipts/R11-JOIN-JT.md`).

## Open (the user's to decide)

1. The write is made at EVERY door whose save asks, not only at a Quit (the card names a
   Quit; the driver ruled the other doors the same fault, under the user's delegation of
   2026-12-09). The other way: only where a Quit stops.
2. The comment in the session log for a way up that was not made (decided by the driver under
   the same delegation). The other way: the live line stays, and a replay runs the way up
   once more and asks its question again.
3. When a file that is another tab's stands under the name, nothing is said at the `No`: the
   tab's edit is in its window alone, as before. A sentence there would be new words.

## Rows

`tests/headless/test_no_at_a_save_writes_autosave_2098.tcl`, registered on both arms. W1, W2:
the card, at each of the two questions. D1 to D7, D9 and D1x: one row per door for a tab with
an edit of its own, the box's corner, the way up from a block. D8: the tab that only carried
the bench writes nothing at its `No` (Ctrl-s, Ctrl-w, Quit). O1, O2: the tab's next way down
and up, and its close with `No`. O3: the Limit, the other tab's next edit. N1 to N6: what is
not written (another tab's file, a file this xschem did not write, the autosave off, a sheet
with no edit, a symbol in hand) and a write that fails. G1 to G5, G1k and G2n (a display, the
action log open): the session log after each way up that was not made (by the menu, Cancel by
Ctrl-e, `No` at each of the save's two questions), the menu's logs of G1 to G4 replayed in a
fresh xschem, and the way up that is made.

The join of the eleventh round (`doc/claude/left_1915_batch/receipts/R11-JOIN-JT.md`) added J1
to J6. J1 to J4: the road where this issue meets issues 2096, 2104, 2041 and 2099: one bench
in two tabs, an edit in each, File > `Quit Xschem` in the first tab, `Yes`, `Yes`, `No`:
each box names its tab, the second `Yes` meets the save's question, and after the `No` the
autosave file holds the second tab's sheet; the same under two spellings of the bench's
path, and with the first tab's autosave file read-only. J5, J6 (J6 with the action log
open): File > `Open` into the window (issue 2109's door with `open_in_new_window` off).
