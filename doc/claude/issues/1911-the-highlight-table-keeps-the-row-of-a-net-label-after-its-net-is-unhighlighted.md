# 1911 — The highlight table keeps the row of a net label after its net is unhighlighted

**STAMP:** `v1 claim=fixed tree=7f86348f4 stamped=2026-12-04 fix=taken open=0`
Found beside issues 1907 and 1908 by the crew that built them (the fix agent's probe
`plabel.tcl`, the verifier's `pD_b.tcl` and `pD_b2.tcl`); no words of the user's. The
user's own sight of it would be the sentence of issue 1906, "the highlights that were on
the schematic are set aside", said by a pick mode with nothing coloured on the sheet.

## What was wrong

A highlighted net gives its colour to the net labels and pins on it, and
`propagate_hilights()` (`src/hilight.c`) enters a row of its own for each of them in the
highlight table (`inst_hilight_hash_lookup()`, the instance's name behind two blanks).
When the net was unhighlighted, the clear arm of `propagate_hilights()` put the label's
colour back and left its row. So after a highlight and an unhighlight of a labelled net:

- nothing on the sheet is coloured, and `xschem get hilight_nets` answers 1
  (`there_are_hilights()` counts every row);
- `xschem hilight_snapshot` carries the label's row, so whoever asks "is anything
  highlighted" through it is told yes;
- a net highlighted again in another colour found its labels' rows still holding the old
  value (the set arm enters them with `XINSERT_NOREPLACE`).

The same function has the same hole one arm higher: a device that takes its net's colour
(`highlight=true` on the instance or its symbol, with the editor's option
`en_hilight_conn_inst` on) got a row when the net was highlighted and kept it when the net
was unhighlighted; `xschem instname_hilighted` then answered 1 for a device drawn plain.

## How a user meets it

Not by pick, take back, ESC in a pick mode: the mode's end puts the snapshot of its entry
back, the table is empty again, and the next Ctrl-4 says nothing about highlights (the
verifier's `pD_b.tcl`, steps b3 and b4; the fix agent's receipt said otherwise). It is met
through the editor's own highlight and unhighlight of a labelled wire (the wire selected,
the highlight key, the unhighlight key): the labels' rows stay, and the next Ctrl-4 or
Outputs > Select On Design says "the highlights that were on the schematic are set aside"
with nothing coloured on the sheet. Inside a pick mode the stale row also kept its old
value when its net was picked again in another colour.

## What is built

`propagate_hilights()`, both clear arms: where the instance's colour is put back, its row
is deleted (`inst_hilight_hash_lookup(i, 0, XDELETE)`): for a label or pin whose net has
no entry, and for a device lit through its nets when none of them has one. Nothing else
is changed: `xctx->hilight_nets` is worked out from the table at the end of the function
as before, and now comes out 0 when the last net goes.

## Rows

`tests/headless/test_sod_rect_toggle_1907.tcl`, both arms:

- H1: net A carries two labels; highlighted, the table holds three rows; after
  `xschem unhilight_netname`, and again after the editor's own highlight and unhighlight
  of the selected wire, the table is empty and `xschem get hilight_nets` answers 0.
- H1b: Direct Plot entered right after that says nothing about highlights; entered with
  a net that is highlighted it says so once.
- H1c: a net picked, taken back and picked again in another colour: its labels' rows hold
  the new colour.
- H2: the device arm, with `highlight=true` on a resistor and `en_hilight_conn_inst` on.

Seen red: the suite run with the base build (H1, H1b, H1c, H2 fail), and each of the two
statements taken out in a throwaway copy and rebuilt (the label's: H1, H1b, H1c; the
device's: H2).

## Limits

- A device with `highlight=true` that the user highlighted by itself loses that highlight
  at the first clear pass in which none of its nets is highlighted. It lost the colour
  there before this change too; now its row goes with the colour, so the table says what
  the sheet shows. No row drives that case.
- No pixel was looked at. A label is drawn from its instance's colour, which the same
  statement sets as before.

## Open

Nothing. (`lit` of `test_sod_rect_toggle_1907` still leaves the rows of labels out of
"what the sheet shows": a label's row says what its net's row says.)
