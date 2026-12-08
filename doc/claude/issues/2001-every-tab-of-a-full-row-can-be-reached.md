# 2001 — Every tab of a full row can be reached

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=3`

Item T of the ninth round of the batch `doc/claude/left_1915_batch/`: the card
`with-twenty-tabs-seven-tabs-and-the-plus-button-are-beyond-the-windows-right-edge`,
answered `repair` by the user on the morning of 2026-12-08. The receipt is
`doc/claude/left_1915_batch/receipts/R9-T-fix.md`; probes and logs are in
`/home/analog/gbs15/R9/T/` (the user's start: `reh/logs/t1_1920.txt`, `reh/logs/t1_1366.txt`).

## What a user did and saw

With all twenty places for a tab taken, in a window 1300 or 1307 px wide, the row of tabs
showed the first thirteen. The other seven and the ` + ` were beyond the window's right
edge: no click reached them, so those tabs could not be brought forward or closed that way.

Measured on the code before this issue: the row is one line of buttons packed from the
left, and the packer takes a button off the screen when no room is left for it. The keys'
road along the row did not reach them either: `next_tab` asks every tab where it is on the
screen, and with twenty tabs it visited fourteen and never came back to the first.

## What it does now

The row stays inside the window. While the names fit as they are, nothing changes: a row
of few tabs looks as it did. When they do not fit, the whole row changes its form:

- the `.sch` every schematic ends with is left out of every tab of the row (a short name
  like `a1.sch` reads `a1` beside the cut ones);
- a symbol keeps its `.sym`, so a symbol's tab still reads differently from its
  schematic's;
- the letters before the extension are cut in the middle to a common length, the longest
  at which the whole row fits: the first letters, `..`, the last letters. The end of a
  name is where a family of names differs (`ban..mp.sym` beside `bandgap.sym`; `unt..-1`
  beside `unt..14`);
- two tabs of different sheets that still read alike are given a letter more each, as long
  as the row has the room;
- the `*` of an unsaved edit stays at the end (`tb_..ap*`, `ba..ap.sym*`);
- the whole path is in the tab's balloon (rest the pointer on the tab), and the whole name
  of the tab in front is in the window's title, as before.

The names grow again when a tab is closed or the window is made wider, and are whole again
as soon as they fit.

Measured in the user's start (the window at its saved 1307 px on a screen of 1366x768, the
Tip of the day on; `reh/logs/t3_1366.txt`): the bench, its two blocks as symbol and as
schematic, and fifteen new tabs, twenty in all. Every tab and the ` + ` are on the screen
and inside the window, the ` + ` ends at x=1238 of 1307, no two tabs read alike, and the
row reads

`tb_..ap bandgap.sym ban..mp.sym bandgap ban..mp unt..ed unt..-1 unt..-2 unt..-3 unt..-4
unt..-5 unt..-6 unt..-7 unt..-8 unt..-9 unt..10 unt..11 unt..12 unt..13 unt..14`.

With five of those tabs the row reads the whole names, as before
(`tb_bandgap.sch bandgap.sym bandgap_opamp.sym bandgap.sch bandgap_opamp.sch`). The last
tab is what a click at its middle lands on, and the click brings its sheet forward.
`next_tab` visits all twenty and comes back.

The cause was in Tcl alone: nothing told the row how wide the window is. `tabs_fit` now
does, run when a tab is named or renamed (`set_tab_names`), when one goes (`delete_tab`)
and when the row changes its width (a `<Configure>` binding on `.tabs`, set in
`setup_tabbed_interface`); `tabs_fit_short` is the short form of one name.

**The fit is made only when something it depends on has changed** (the join of the round).
`set_modify()` calls `set_tab_names` at every forced refresh of the title, which is every
window or tab switch and every trip ASE-L or the Waveform Viewer makes to a window and back,
and `set_tab_names` writes the whole name of the tab in front before it calls `tabs_fit`.
In a full row every such call measured every tab at every length it tried (the family of
band S, twenty tabs at 1307 px: two hundred cuts tried at each call). `tabs_fit` now notes
what its last fit was made for (the row's width, the width of the ` + `, and for every tab,
in the row's order, its whole name and its font as the font measures) and, while that is
unchanged, only gives the tab in front its cut name back. Measured, 200 forced refreshes
(`xschem set_modify -1`) with twenty tabs in a full row at 1307 px, three turns of three at
a load average of 11 to 12: 60 to 78 ms on the code before this issue (no fit at all), 341
to 365 ms with the fit at every call, 71 to 118 ms with the guard; with two tabs 15 to 20
ms, 37 to 39 ms, and 23 to 45 ms.

## What did not change

- A row whose names fit: the names, the widths, the colours.
- The order of the tabs, the drag that swaps two tabs, the tab menu, the balloon.
- The number of places (twenty for windows and tabs together).

## Limits

- **Where the room is too small, two names can still read alike.** The same twenty tabs,
  the window dragged narrower (`reh/logs/t3_1366.txt`): at 1000 px three pairs of new tabs
  read alike (`un..2`, `un..3`, `un..4`: `untitled-2` and `untitled-12` and so on), with
  the row full to x=997; at 800 px the two symbols both read `ba..p.sym` and four pairs of
  new tabs read alike; at 640 px fourteen new tabs read `un`. The balloon tells them apart,
  and so does a wider window.
- **A window narrower than the row at one letter a tab cuts the row again.** With those
  twenty tabs the row fits down to 400 px (at 500 px it ends at x=498; at 400 px a symbol's
  mark is `.s` and the row ends at x=400); at 300 px five of its widgets cannot be
  reached.
- **In a row of many symbols the mark `.sym` takes the room of the names.** The mark stays
  whole until every name is down to one letter. Measured with the bench and nineteen
  symbols (`/home/analog/gbs15/R9/Tv/p9.tcl`, `c9_after.log`): at 1307 px every name keeps
  four or five letters and two pairs read alike (`a..p.sym` twice, `o..e.sym` twice), with
  the row full to x=1303; at 1000 px `a.sym` reads five times and `o.sym` four times; at
  800 px, where the mark is `.s`, the same row tells more names apart
  (`a..e.s a..s.s a..p.s` ...). Ten symbols beside ten schematics at 800 px: `am.sym` four
  times.
- **A row of symbols needs more width than a row of schematics.** Nineteen symbols and the
  bench need 639 px: at 500 px three widgets of that row are beyond the edge, because the
  mark `.s` never goes. The user's row above (two symbols among twenty tabs) fits down to
  400 px.
- **The letter more can go to tabs it does not tell apart.** At 800 px with many new tabs,
  `untitled-1` and `untitled-11` each get a letter and both still read `un..1`, beside
  neighbours one letter shorter (`u..7`): the row is uneven. Two names can also differ by
  their length alone (`amp` and `am` for `amp_core` and `amp_bias`).
- A name with dots in it keeps them beside the dots of the cut: `my.design.v2.sch` reads
  `my...v2`. An extension in capitals (`.SCH`) or a long one is kept whole, as a mark.
- A symbol's `.sym` takes room that a schematic's name does not: in a cut row a symbol's
  tab is wider than a schematic's of the same name.
- The cut is counted in letters, with the tab's own font measured for each name, so the
  row can end short of the window's edge (69 px at 1307 px with the twenty tabs above).
  That room is given only to tabs that read alike.
- A name another piece of code writes on a tab is taken as the tab's whole name; `tabs_fit`
  knows its own cut by what it wrote last. Nothing else in the tree reads a tab's text
  except the drag that swaps two tabs, which shows the cut name while it drags.
- Windows (the tabbed interface off) have no row of tabs.

## Rows

`tests/headless/test_full_tab_row_can_be_reached_2001.tcl`, a display-only suite,
registered in the display list of `tests/run_regression.tcl`.

- T2 (twenty tabs at 1300 px: none that cannot be reached), T3 (a click at the middle of
  the last tab and of the ` + ` lands on them; a click generated on the last tab brings
  its sheet forward), T4 (the `*` stays), T5 (800 px, then wider), T7 (`next_tab` visits
  twenty): red on the code before this issue.
- S1 (a family of names that begin alike, six symbols and fourteen schematics, twenty tabs
  at 1307 px: none that cannot be reached, no two alike), S2 (every symbol's tab ends in
  `.sym`, and a cut name ends with the letters before the extension), S3 (`.sch` in no tab
  of the cut row, a short name included), S4 (the `*` after a symbol's mark): red on a cut
  that kept the extension's letters as the end of the name
  (`/home/analog/gbs15/R9/T/red2-test_full_tab_row_can_be_reached_2001-disp.log`).
- T2b: twenty names that differ only at their end read differently.
- Guards: T1 (three tabs: every name whole), T6 (closed down to five: whole again).
- G1 (a full row, nothing changed: `set_tab_names` again and the forced refresh try no
  cut and leave every tab's text) and G2 (the `*` comes with a fit, stands at a refresh with
  none, goes with a fit): red on the fit at every call, by the count of `tabs_fit_short`.
  G3 to G6 hold that what must make the fit again does: a tab renamed by Save as, a tab
  closed and a tab made, the window narrower and wider, the tabs' font given another size
  under the same name.

## Open

1. **How a full row is reached is a choice.** Built: the names are cut and the row stays
   one line. The other ways: the row wraps onto a second line (takes height from the
   sheet, and the keys' road along the row would need work), or the row scrolls with two
   arrows (tabs out of view again, one click further away).
2. **What a cut name keeps is a choice.** Built: no `.sch` in a cut row, `.sym` whole, the
   first and the last letters of what stands before the extension.
3. A tab narrower than about three letters says little. A least width per tab, with the
   row wrapping only then, was not built.
