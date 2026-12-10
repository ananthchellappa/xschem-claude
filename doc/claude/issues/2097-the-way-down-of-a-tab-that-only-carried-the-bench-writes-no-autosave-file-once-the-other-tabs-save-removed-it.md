# 2097 — The way down of a tab that only carried the bench writes no autosave file once the other tab's save removed it

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=3`

Item A, part 2, of the eleventh round of the batch `doc/claude/left_1915_batch/`: the second
step of the card
`two-tabs-on-one-bench-the-tab-that-only-looked-writes-its-older-bench-over-what-the-other-tab-saved`,
answered `ask` by the user on 2026-12-09 ("then, as a second step, the way-down change with a
sentence at the next way up"). The first step is issue 2096. The receipt is
`doc/claude/left_1915_batch/receipts/R11-A-fix.md`, section `## Part 2`.

## What a user did and saw

Delete a device on the bench; File > `Open selected schematic in new window` on a block; in
the new tab Edit > `Pop`: it shows the bench with the first tab's unsaved edit and a `*`. That
tab made no edit of its own: it only carries the first tab's sheet. In the first tab delete
another device and File > `Save` (a save removes the bench's autosave file). Then, in the
second tab, go down into the block again: the way down wrote the autosave file ANEW, with the
older bench the second tab still showed. From there Ctrl-w in the second tab asked about the
bench (`Save changes before closing?`), and `Yes` wrote the older bench over what the first
tab had saved (since issue 2096 the save asks first).

## What it does now

The way down of a tab that only carried the sheet writes NO autosave file when none stands
beside the cell (`only_carried_and_no_file()`, asked by `carry_check()`, `src/save.c`). "Only
carried": the tab came up to the sheet from the autosave file of another tab's line of edits
and made no edit there (one test, `sheet_only_carried()`, which the `No` of issue 2098 asks
as well). So on that road:

- no `tb_bandgap~.sch` is made by the second tab's way down;
- Ctrl-w, the close button and File > `Quit Xschem` in the second tab ask nothing about the
  bench: the tab holds nothing of it, and the cell stays as the first tab saved it;
- the second tab's next way up (Edit > `Pop`, Ctrl-e) shows the bench as it is saved, without
  a `*`, and says ONE sentence (`way_up_carried_say()`): in the Command window

      Going up: 'tb_bandgap.sch' is shown as it is saved: this tab only carried the unsaved sheet it showed before, made no edit of its own to it, and kept none of it once the autosave file of that sheet was gone (a save of the cell in another tab or window removes it).

  and on the status line `See the Command window: 'tb_bandgap.sch' is shown as saved; this
  tab only carried the sheet it showed before.`
- when the first tab edited the bench AGAIN after its save while the second tab was below
  (that edit makes the autosave file), the way up takes that sheet, as it always did, and the
  sentence is

      Going up: 'tb_bandgap.sch' comes back with the edits that another tab or window of this xschem has made to it: this tab only carried the unsaved sheet it showed before, made no edit of its own to it and kept none of it.

A tab that edited the bench itself after its way up is not one that only carried: its way down
writes the file and its close asks, as before. A window alone is as before.

When that way up also gives something up (issue 2114: a wire, a line or a shape begun in the
block; issue 2113: a move under way), both sentences are said: this one first, whole in the
Command window, then the give-up's, which is the one that stands on the status line (rows J1
to J4 of `test_wire_or_line_begun_given_up_at_way_up_2114`, the join of the eleventh round).

## Limits

- ONLY WHEN NO FILE IS THERE (the other tab saved). When the first tab edits the bench again
  and does NOT save, its autosave file is there, and the way down of the tab that only
  carried still writes its older sheet into it, as before the round and with nothing asked
  or said: the first tab reads `*` without the device it deleted while the file holds the
  older bench. Measured by the second reading of this part in the user's form: nothing is
  lost while the session lives (the first tab's Quit still asks, and `Yes` saves its newer
  sheet); the first tab's NEXT edit, or its own way down, puts its sheet back in the file; a
  crash inside that window loses ONE edit, the first tab's last, and the next start offers
  the older bench. See Open 1.
- AN AUTOSAVE FILE REMOVED BY ANOTHER PROGRAM while the first tab has NOT saved (nobody does
  this on purpose): the tab that only carried finds no file, writes none, and its way up
  shows the cell as saved with the sentence, whose bracket (`a save of the cell in another
  tab or window removes it`) then names a save that did not happen. The first tab's edit
  stays on its screen with its `*`, in no file until its next edit. Before, the way down made
  the file anew, by luck with the first tab's sheet.
- Only the tab that came UP to the sheet (a block's tab that went up). A tab that a door
  opened on the sheet itself is as before.
- The walks of the product from such a tab (a netlist of the hierarchy, ASE-L's trips) write
  the autosave file as before (issue 2040, Limits and Open 4).
- With the autosave off the way down is refused as before (issue 1951).
- WHERE THE SENTENCE IS SAID: at every ASKING form of the way up. Driven: Edit > `Pop`,
  Ctrl-e, a typed `xschem go_back`, and a script's `xschem go_back` as well; BackSpace, the
  toolbar and the context menu call the same form and were not driven. NOT at `xschem
  go_back 0` (the form that asks nothing), not at a netlist made from that tab, and not at
  the walk of a close, which goes up unasked (the tab is then gone).
- A `No` at the save's question in such a tab (issue 2098) writes nothing either: the tab
  keeps its marks and no file, by the same test, so its next way down is still this issue's.
- After a `No` under Ctrl-w pressed in a block the tab stands on the bench (issue 2096,
  Limits): not changed. On this issue's road the close no longer asks; for a tab that edited
  the bench itself the close still walks up to save it.

## Open (the user's to decide)

1. The road with NO save in the first tab (above, the first Limit). Two ways: (a) as built,
   the way down still writes; (b) it writes nothing there too and the next way up takes the
   first tab's sheet, with the sentence. Tried in the tenth round and not built: with (b),
   when the first tab is closed with `No`, the edit that was answered `No` shows in the
   second tab at its way up. That is the choice issue 2040 keeps open (its Open 2 and 3: one
   line of edits in two tabs, and what a `No` in one tab leaves for the other).
2. The words of the two sentences.
3. The tab that only carried loses the sheet it showed at its way down, with a sentence at
   the way up and none at the way down (the card's wording). The other way: one sentence at
   the way down as well.

## Rows

`tests/headless/test_way_down_of_a_tab_that_only_carried_2097.tcl`, registered on both arms
(its rows need a display). S2, S2u, S2e, S3, SQ: the road after the other tab's save: no
file, the close and the Quit that ask nothing, the way up and its sentence, `u` there, the
next save; the first tab's later edit. S2c, S2q: after that later edit, Ctrl-w in the tab
that is below (nothing asked, the first tab's file as it was) and a Quit there (the bench is
asked about from both tabs, issue 2077's Limit; `Yes` to each saves the first tab's newest
sheet). K1 to K5: a window alone, a tab that edited the bench,
a file that is there, and the first tab closed with `No` in both orders (the edit that was
answered `No` stays dropped). The road of Open 1 is measured and printed, not asserted.

The join of the eleventh round (`doc/claude/left_1915_batch/receipts/R11-JOIN-JT.md`) added J1
and J2 (J2 with the action log open): ONE way down of the tab that only carried the bench,
read for four items: refused with the true reason while a point of a campaign holds the
window (issue 2103), then entered on a block whose `schematic` attribute names a file that
is not there (`xschem descend -own -inst <name>` in the session log, issue 2119), with no
autosave file made (this issue) and the words of an ASE-L trip taken down (issue 2127).
