# 2455 — A warning of the netlister is noticed after Netlist

**STAMP:** `v1 claim=fixed tree=ddaa433d9 stamped=2026-12-31 fix=taken open=3`

## What a designer did and saw

After Netlist in the editor the Info window comes up for an error only
(`show_infowindow_after_netlist`, default `onerror`). A netlist with a warning, such as the
line of issue 2406 about a block with nothing behind it, turned the `Netlist` button green
and said nothing: the warning was read by whoever ran File > Check and Save or opened View >
Show / Hide > `Show ERC Info window`. In that window a long message ran off to the right, and
the cure stands at its end.

## What it does now

A netlist asked in the editor (the toolbar button, the `Netlist` entry of the menu bar, the
key `n`, Shift-N for the sheet alone, `xschem netlist -erc` typed) that was written with
warnings says one line in the status line of its window:

```text
Netlist written, 1 warning: View > Show / Hide > Show ERC Info window (also 1 open net)
```

- No window comes up and the keyboard stays where it is. The line is held for its reading
  time as the editor's other sentences are; after that the next thing said there has it.
- A click on the line opens the Info window, as the menu entry does.
- The next netlist of the window that does not bear the line out takes it down: nothing to
  say, another count, an error. That holds for a script's or ASE-L's netlist too, which
  never puts the line up and answers as before.
- It goes with its sheet: another sheet opened in the same window or tab (Open, Open recent),
  the same one read again (Reload), Clear Schematic and Clear Symbol, the way down into a
  block and the way back up. Undo and redo stay on the sheet, and the line stays.
- On a symbol's sheet no netlist is written (a box says to set the netlisting mode), and no
  line is said there.
- Where the same netlist said a line of its own (`The netlist lacks R12: ...`, a flat
  netlist's warning, a move given up), that line stays in front and the count stands behind.
- `show_infowindow_after_netlist` keeps its values and default. With `always` the window is
  up and the line is not said; with `never` the line is said.
- The Info window folds a long message at a word's end, the folded parts indented. Copying a
  message gives one line. Its scroll bar to the right is gone: nothing is there any more.
- `Show ERC Info window`, when ticked, shows the messages of the sheet in the window it was
  picked in. It showed those of the sheet that was netlisted last, in any tab.

## What is counted

| line of the netlister | counted |
|---|---|
| `Warning: ...` | yes, but for the next row |
| `Warning: open net: ...` | no: said in brackets beside other warnings, alone it gives no line |
| `Error: ...` of a netlist that is answered 0 (a width mismatch, a name used twice, a name the parser cannot read) | yes, as an error |
| `Note: ...`, the rulers with a sheet's name, lines that continue another | no |

An open net is a net with one pin on it: every labelled output of a bench. The netlister
lights it up on the sheet. The sweep of the tree's own sheets that settled this (one SPICE
netlist of each `.sch` file, 31 December 2026): of 182 sheets under `xschem_library` 35 give
the line, of 139 under `sky130A` 20; with open nets counted it would have been 59 and 54,
the bandgap and amplifier benches among them. The 20 are the `mips_cpu` sheets and the
adders (width mismatches) and four test sheets.

## Limits

- A netlist that answers with an error says no line. With `never` such a netlist shows the
  red `Netlist` button and nothing else, as before.
- After a tool's own netlist of the same window (`xschem netlist -internal`) the Info window
  holds that netlist's messages, while the line stands.
- The line says how many lines the netlister wrote: one fault in two blocks counts twice.
- The Info window shows the last text put into it. Selecting an object writes that object's
  properties there (as before): after a selection the menu entry shows the object, and so does
  a click on a line that still stands (a selection made by a script or a placement; a mouse
  press ends the line's reading time). Netlist again to read the warnings.
- `xschem load -noundoreset`, which the program's own tools use, leaves the line.
- A line behind another sentence of the same netlist can be cut at the right in a narrow window.

## Open

1. Open nets alone give no line. The other choice: count them, and the line is there at most
   netlists of a bench.
2. ASE-L's own netlist before a run says nothing about the netlister's warnings, as before.
3. A netlist with an error under `never`: a line `Netlist written with errors` could be said.

## Rows

`tests/headless/test_netlist_warning_notice_2455.tcl`, in both lists of
`tests/run_regression.tcl`. Groups: N every arm, D the display, L the session log, F the fold.
