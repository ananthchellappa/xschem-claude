# 2346 — the tab menu's `Open symbol` / `Open schematic` in a library that keeps a cell's views in folders opens the other view's own file (it opened an EMPTY sheet under a name that is not there)

**STAMP:** `v1 claim=fixed tree=24118009a stamped=2026-12-17 fix=taken open=3`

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

## Limits

- **A cell in folders whose other view is not there yet** still gets an empty sheet named
  beside the tab's own file (`<cell>/schematic/<cell>.sym`), and a save writes it there, as
  before. See Open, 1.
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

1. CONFIRM. **Where the other view is not there yet, the entry is as it was** (an empty
   sheet beside the tab's own file). Options: as built; `folder` (the empty sheet is named in
   the other view's folder, `<cell>/symbol/<cell>.sym`, so that a save puts a new symbol
   where the library keeps symbols).
2. DECIDE. **With `search_schematic` at 1 the entry follows the tab in front.** Options:
   `own` (the entry reads the cell of the tab the menu was put up for); `leave` (as now).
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
  one beside is offered; the mirror).

Seen red on the code before the change: `L1`, `L1R`, `L2`. `L3` is a guard and was green.
`L4` was seen red on the first cut of this change (it offered the file of the folder beside).
