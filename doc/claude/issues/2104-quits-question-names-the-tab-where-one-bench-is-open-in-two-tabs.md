# 2104 — With one bench open in two tabs, the question of a Quit says which tab it is about

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=3`

Item C of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`two-questions-of-one-quit-about-one-cell-in-two-tabs-read-the-same` of the batch's decision
page, answered by the user on 2026-12-09 with `name-tab` ("Name the tab in the question. The
box then says which tab's bench it asks about."). First written down in issue 2040 (What it
does now, Quit) and as open card E5 of `doc/claude/left_1915_batch/receipts/R10-E-fix.md`.
Receipt: `doc/claude/left_1915_batch/receipts/R11-C-fix.md`; probes and logs in
`/home/analog/gbs15/R11/C/`.

## What a user did and saw

One bench open in two tabs, each with an edit of its own (a device deleted in each). File >
`Quit Xschem` asked twice, both times

`Schematic "tb.sch" has unsaved changes.`

`Save changes before quitting?`

The first box was about the first tab's bench, the second about the second tab's. Each answer
goes to the sheet it was asked about (issue 2040), so a `Yes` at the wrong box writes one
tab's bench over the other's, and nothing in the words told the two boxes apart. Only the tab
in front hinted at it, and when that tab is inside a block what it shows is the block.

## What it does now

Where two questions of one Quit would read the same, each says which tab it is about, in one
line under its first sentence. For the bench of `tb.sch` in the tabs numbered 3 and 4:

`Schematic "tb.sch" has unsaved changes.`
`It is the sheet of tab [3], the tab in front (the title bar has its number).`

`Save changes before quitting?`

and, for the second tab, the same with `tab [4]`. The number is the one the title bar of the
main window shows in brackets for the tab in front (`xschem [3] - tb.sch*`): Quit brings each
tab it asks about to the front, so the title bar reads that number while the box is up. The
number stays with a tab for as long as the tab lives.

When the tab is inside a block, what it shows (and what its label reads) is the block, and
the line says so:

`It is the sheet above "blk.sch" in tab [3], the tab in front (the title bar has its number).`

A tab that is two levels down asks about two sheets above the one it shows, and the line
says how far up each is: `It is the sheet above "blk.sch" in tab [3], ...` for the block
right above, `It is the sheet 2 levels above "blk.sch" in tab [3], ...` for the bench (row
N8; before the repair pass of 10 December 2026 both read `the sheet above "blk.sch"`).

A window of its own (not a tab of the main window) is named `window [5]`, with no "in
front": `It is the sheet of window [5] (the title bar has its number).`

When the line is said: at a Quit, for a sheet that ANOTHER tab or window of this xschem holds
too, on screen or on a level above, edited or not. It does not depend on the order of the
answers: after `Yes` for the first tab's bench (saved at once) the second question still
names its tab. Two spellings of one file (the second tab opened through a linked folder,
issue 2041) are one sheet: both questions name their tabs, as with one spelling.

What stays as it was: the first sentence, word for word (also `... has changed since you
answered No for it.`, issue 1998); the paragraph of issue 2053 for a file that is gone, which
comes after the new line; the question `Save changes before quitting?`; the buttons and their
keys. With the bench in one tab only, with two tabs on two cells, and at every other door
that asks through this box (Ctrl-w, the close button on a tab, File > `Open`, File > `Clear
Schematic`) the question reads as it always did.

The real box with the line, for a tab inside its block, measured off screen at 1920x1080 and
at 1366x768 under a window manager: 461x164, its three buttons whole on the screen, the text
not wider than the box.

Procs: `hierarchy_tab_words`, `hierarchy_same_sheet` (new), `hierarchy_ask` (one call added
to its question), `src/xschem.tcl`. Suite: `tests/headless/test_quit_names_the_tab_2104.tcl`
(both arms).

## Limits

- Only a Quit says it. The other doors ask about the tab they were pressed in.
- The tab is named by its number, which only the title bar shows, and only for the tab in
  front; the tab's own label does not carry it (Open 2).
- A window of its own is not raised for its question (issue 1978, Open 5): its number is in
  its own title bar, wherever that window stands.
- Without a display nothing is added: Quit there asks about one window alone (issue 2106).
- The question a SAVE asks when another tab saved the file meanwhile (issue 2096) names the
  file, not the tab; it is not one of Quit's own questions.
- The line under `... has changed since you answered No for it.` is built by the same call and
  was read in the code, not driven by a row.

## Open (the user's to decide)

1. WHEN the line is said. Built: only where another tab or window holds the same sheet, so
   that every other question reads as it always did. The alternative: every question of a
   Quit with more than one tab open names its tab.
2. THE NAME. Built: the number in the title bar (`tab [3]`). The alternatives: the tab's place
   in the row counted from the left; or the number shown on the tab's own label too, so that
   it can be read for a tab that is not in front.
3. WHICH DOORS. Built: Quit alone (the card). The alternative: the close's question (Ctrl-w,
   the close button on a tab) names its tab too when another tab holds the same sheet.
