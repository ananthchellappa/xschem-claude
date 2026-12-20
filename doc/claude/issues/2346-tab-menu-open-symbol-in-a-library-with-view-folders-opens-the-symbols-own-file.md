# 2346 — the tab menu's `Open symbol` / `Open schematic` in a library that keeps a cell's views in folders opens the other view's own file (it opened an EMPTY sheet under a name that is not there)

**STAMP:** `v1 claim=fixed tree=fcc8b7179 stamped=2026-12-18 fix=taken open=3`

Found by hand on 17 December 2026, in a library of the form the Library Manager keeps: a cell
is a folder, `<cell>/schematic/<cell>.sch` with its symbol in `<cell>/symbol/<cell>.sym`.
Older than issue 2344, which gave the same entry its line in the session log; since then the
line named the wrong file too.

## What a designer did and saw

A block's schematic is open in a tab. A right click on the tab and `Open symbol`: a new tab
`<cell>.sym` comes in front, in symbol mode, and it is **empty**. Its file is
`<cell>/schematic/<cell>.sym`, a file that is not there: the menu made the name by putting
`.sym` on the tab's own file (`abs_sym_path`), which is right only where the two views lie
side by side in one folder. The cell's real symbol, `<cell>/symbol/<cell>.sym`, was not
opened. A designer who draws there and saves writes a stray symbol file into the schematic's
folder. `Open schematic` on a symbol's tab is the mirror: an empty sheet
`<cell>/symbol/<cell>.sch`.

Measured on the code before (17 December 2026, by script on a private display, the menu put
up for the tab as a right click puts it up and its entry pressed; the files are copies in a
scratch folder):

- `Open symbol` on the tab of `lib/cella/schematic/cella.sch`: the new tab's file is
  `lib/cella/schematic/cella.sym`, its sheet holds nothing; a wire typed and a save wrote that
  file, a stray one; the session log's line was `xschem new_schematic create 1
  <...>/lib/cella/schematic/cella.sym`. The symbol `lib/cella/symbol/cella.sym` was untouched;
- `Open schematic` on the tab of `lib/cella/symbol/cella.sym`: the new tab's file is
  `lib/cella/symbol/cella.sch`, empty; the save wrote that stray file.

## What it does now

**Where no file of the other view lies beside the tab's own, the tab's file sits in the
folder of its own view (`schematic` for a schematic, `symbol` for a symbol) and the other
view's file is there in the folder beside it, the entry opens that file** (`tab_other_view_file`, `src/xschem.tcl`, called by `tab_context_menu`;
the layout is the one `chksave::own_symbol` knows). `Open symbol` on the block's tab opens
`<cell>/symbol/<cell>.sym` with the symbol on its sheet; `Open schematic` on the symbol's tab
opens `<cell>/schematic/<cell>.sch`. A save made there writes that file and no stray one, and
the line the entry writes into the session log (issue 2344) names it; the log given again
makes the same tab and writes the same file.

In every other case the entry offers what it offered: the file beside the tab's own, by its
extension (two views side by side in one folder; a cell in folders whose other view is not
there yet; a name with no folder).

**The tab of a new cell's still empty schematic is offered `Open symbol` too** (18 December
2026). For a sheet with no device on it the engine answers `symbol` where the menu asks what
the tab holds, so the tab of `<cell>.sch` was offered `Open schematic` with its own file:
the pick only brought that tab in front, and no entry led to the cell's symbol (measured in
a library with folders and in one folder, with and without a symbol there). Now a tab whose
file is a `.sch` is offered `Open symbol`, with the file a schematic that holds devices is
offered (`tab_context_menu`).

**Where the other view is not there yet, in a library that keeps a cell's views in folders,
the entry opens nothing** (18 December 2026; `tab_other_view_not_there`, `tab_other_view_say`,
called by `tab_ctx_cmd`). It made an empty sheet named in the folder of the tab's own view
(`<cell>/schematic/<cell>.sym`; the mirror `<cell>/symbol/<cell>.sch`), and a save there put
the new view where the library does not look for it; since the paragraph above the tab of a
new cell's empty schematic got there too. Now it says one sentence that names the tree's own
doors for the view. For `Open symbol`, in the Command window: `Open symbol: the cell <cell>
has no symbol view yet, so nothing was opened. Make one with Symbol > `Make symbol from
schematic` (with this cell's schematic in front), or in the Library Manager: right-click the
cell, then `New view…`.`, and short in the status line (`No symbol view of <cell> yet
(Symbol > Make symbol from schematic); see the Command window`). For `Open schematic` from a
symbol's tab: `Open schematic: the cell <cell> has no schematic view yet, so nothing was
opened. Make one in the Library Manager: right-click the cell, then `New view…`.`, and short
`No schematic view of <cell> yet (Library Manager: New view…); see the Command window`. The
session log gets the comment of
a door that did nothing (`# declined: xschem new_schematic create 1 <file>`) and no live
line. Both doors were found by pressing them. The Symbol menu's `Make symbol from schematic`
works on the sheet in front (so the sentence says "in front": the tab's menu can be put up
for a tab that is not); measured on 18 December 2026 by a real click on a schematic with two
pins in a library with view folders: its dialog `Make symbol view`, then `Create`, writes
`<cell>/symbol/<cell>.sym`, the symbol view's own folder, and opens it. Not driven: that
entry on a new cell's still EMPTY schematic. The Library Manager's menu of a cell (a right
click on the cell) holds `New view…`, which brings the window `New view in <cell>` with the
kinds `schematic`, `symbol` and others. Where the two views lie side by side in one folder the
entry is as it was: the empty sheet beside the tab's own file is the right place there.

Measured before this (18 December 2026, each case a tab of its own): a schematic with a
device and no symbol, in folders: an empty tab `<cell>/schematic/<cell>.sym` and the live
line that makes it, on the code before the item and after its first change; a symbol with
no schematic: an empty tab `<cell>/symbol/<cell>.sch`, the same; a new cell's empty
schematic: before the item `Open schematic` with the tab's own file, after its first change
the empty tab named for a symbol in the schematic's folder.

## Limits

- **A cell in folders whose other view is not there yet gets no sheet** (18 December 2026;
  see "What it does now"). The test is the name of the folder the tab's file lies in
  (`schematic` for `Open symbol`, `symbol` for `Open schematic`): two views kept side by side
  in a folder that happens to carry one of these names are refused the same way. See Open, 1.
- **The short sentence in the status line is cut where the window is narrow.** Measured on
  18 December 2026 with the older, shorter wording: all of it in view at the window's own
  size, its tail (`see the Command window`) cut in a window narrowed to 1000 pixels. The
  whole sentence is in the Command window.
- **With the setting `search_schematic` at 1 the entry offers the other view of the tab in
  FRONT, not of the tab the menu was put up for** (older, NOT changed here: those two arms of
  `tab_context_menu` read `xschem get current_name`). Measured on 17 December 2026: two tabs,
  `tb.sch` in front; the menu of the tab of `t2.sch` offers `t2.sym` with the setting at 0 and
  `tb.sym` with it at 1. See Open, 2.
- **The file beside the tab's own wins where it is there**: a cell whose symbol lies beside
  its schematic AND in a folder `symbol` beside is offered the one beside, as before this
  change (so every answer that was a real file before is the same file now); the folder
  above is not asked whether it carries the cell's name.
- Only the two folder names `schematic` and `symbol` are known here. A view kept in a folder
  of another name is offered the file beside the tab's own, as before.
- A log written before this change, with the line of the file that was not there, reads as it
  did: it makes an empty tab of that name.
- A real right click with a pointer was driven by hand on 17 December 2026, on scratch
  copies of two cells of the tree's own library, and it holds (the rows put the menu up by
  the proc the right click runs and press the entry's own button). Not driven: Windows.

## Open (the user's to decide)

1. CONFIRM. **Where the other view is not there yet, in a library with view folders, the
   entry opens nothing and names the door that makes the view** (for a symbol the Symbol
   menu's `Make symbol from schematic` first, then the Library Manager's `New view…`; for a
   schematic the Library Manager's `New view…`); in one folder it is as
   it was (an empty sheet beside the tab's own file). Options: as built; `folder` (the entry
   opens an empty sheet named in the other view's folder, `<cell>/symbol/<cell>.sym`, so
   that a save puts a new symbol where the library keeps symbols); `as-it-was` (the empty
   sheet beside the tab's own file everywhere).
2. DECIDE. **With `search_schematic` at 1 the entry follows the tab in front.** Options:
   `own` (the entry reads the cell of the tab the menu was put up for); `leave` (as now).
   Built as `own` in issue 2366: `tab_context_menu` reads the cell's name while it looks at
   the tab.
3. CONFIRM. **No tip-of-the-day question.** Options: as built; `ask`.

## Tests

`tests/headless/test_tab_menu_save_names_its_tab_2344.tcl` (registered on both arms; its rows
need the display and print a `skip:` line without one), the rows `L`, on a fixture with the
folder layout:

- `L1` (`Open symbol` by the menu's own road on the block's tab, a wire, a save: the tab's
  file is the symbol's own, its sheet holds the symbol, that file is written and no stray one,
  the log's line names it), `L1R` (that log given again on a second copy of the files: the same
  tab, the same file byte for byte, no stray file);
- `L2` (the mirror: `Open schematic` on the symbol's tab);
- `L3` (a guard: what the entry offers for two views side by side, for a cell in folders with
  no symbol and for one with no schematic is what it offered before);
- `L4` (a guard: the other view both beside the tab's own file and in the folder beside: the
  one beside is offered; the mirror);
- `L5` (the tab of a still empty schematic, in folders and in one folder, with and without a
  symbol: `Open symbol` with the file a schematic that holds devices is offered), `L6` (the
  pick there makes a tab with the cell's own symbol). `L5` was seen red before its change
  (`Open schematic` with the tab's own file, four times);
- `L7` `L8` `L9` (the other view not there, in folders: a new cell's empty schematic, a
  schematic with a device, a symbol with no schematic: nothing opened, the sentence in the
  Command window and the status line (for a symbol the Symbol menu's entry first and the
  Library Manager's second, for a schematic the Library Manager's alone), the comment in the
  log, no file changed), `L10` (a
  guard: in one folder the empty sheet beside the tab's own file, as before). `L7` `L8` `L9`
  were seen red before their change (an empty tab named in the folder of the tab's own view).

Seen red on the code before the change: `L1`, `L1R`, `L2`. `L3` is a guard and was green.
`L4` was seen red on the first cut of this change (it offered the file of the folder beside).
