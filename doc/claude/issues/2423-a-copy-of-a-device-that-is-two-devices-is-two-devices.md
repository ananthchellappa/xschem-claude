# 2423 — a copy of a device that is two devices is two devices: `x1,x2` became the one device `x3`

**STAMP:** `v1 claim=fixed tree=06136bd80 stamped=2026-12-30 fix=taken open=6`

## What a designer saw

One symbol named `x1,x2` is two devices in the netlist. Its copy (the key `c`, a paste, a second
one placed, the rename of names used twice) got the name `x3`: one device. The netlist lost a
device and nothing was said. The same with `x1,x2,x3`, `RA1,RB1`, `R12,R13`, `x1,x1`,
`x1,x2[1:0]` and `x1*2`: every name where something that counts stands behind the first digit
and ahead of the first bracket.

## The cause

`new_prop_string()` (`src/token.c`) makes a used name new by a number: the text before the
first digit or bracket, the number, the text from the first bracket on. What stands between the
first digit and that bracket is dropped: for `R1` its number, for `x1,x2` also the comma and
the second name.

## The cure

A new name holds as many single names as the old one. `new_name_by_number()`, the one function
that makes a name, for a whole name and for a piece of it, asks this of its candidates
(`same_width()`) before it searches. Where the answer is no:

- a name of several pieces goes piece by piece, by the road of issue 2417: a piece that nothing
  holds stays, a held one gets the first free number of its own. `x1,x2` copied is `x3,x4`,
  then `x5,x6`; with only `x2` on the sheet, `x1,x2` is `x1,x3`.
- one piece with a count behind it keeps the text behind its first digits: `x1*2` is `x2*2`.
- where no number gives the width (`2*x1`, `2*(x1,x2)`, `(x1,x2)`, `(a,b)`), the name is kept and
  the line of issue 2417 says so. Before, `2*x1` became the device `1`, and `(a,b)` became
  `(a,b)1`, which the parser refuses.

Every road ends in `new_prop_string()`: placing, copying, pasting, `xschem setprop`, a property
form, `xschem replace_symbol`, and `xschem check_unique_names 1`. That last one also left a pair
behind (issue 2417, item 7): with `RA,RB` on the sheet, `RD,RA` holds `RD` itself, and the check
stopped at that first name. It asks for every single name now (`name_held_by_other()`), and the
device is renamed.

Blanks around the commas are left out of a new name (`x1 , x2` is `x3,x4`): the attribute is
written without quotes, and the name would end at the first of them.

## What each shape gives

| name placed again | before | now |
|---|---|---|
| `x1,x2` | `x3` | `x3,x4` |
| `x1,x2,x3` | `x4` | `x4,x5,x6` |
| `RA1,RB1` | `RA2` | `RA2,RB2` |
| `x1,x1` | `x2` | `x2,x3` |
| `x1*2` | `x2` | `x2*2` |
| `x[3:0]` | `x1[3:0]` | the same |
| `x[1:0],y` | `x1[1:0],y1` | the same |
| `RA,RB` | `RA1,RB1` | the same |
| `R1`, `x1_a`, `U3:3` | `R2`, `x1`, `U1` | the same |

Every instance name of the tree's own sheets, placed twice, gives the second device the name it
gave before. Of 1500 sheets drawn at random by the second reader, two gave another name than
before where the old one had the right width: both held a count behind a star (`x2*1`) or a
bare number as a name.

## The rows

`tests/headless/test_copy_keeps_its_devices_2423.tcl`, on both arms: W the shapes that lost
devices, H the shapes that keep their answer, K kept and said, R the roads, N the netlist's
devices, D the form, the presses, the keys `c` and `u` on a display. Rows S1 and S7 of
`test_new_name_search_ends_2417.tcl` held the lost device as the answer of that day and hold
the new names now.

## Limits and what is still open

1. A name kept and said (`2*x1`, `(x1,x2)`) leaves two devices under one name until one of them is
   renamed; the netlist's check of names used twice names the pair.
2. A piece keeps its own way of being numbered: `x1_a,x1_b` is `x1,x2` after a copy, as `x1_a`
   alone is `x1`.
3. The rename of names used twice gives a number also to a piece that only the renamed device
   holds (`RD,RA` is `RD1,RA1`, though `RD` could stay): issue 2417, item 3, unchanged.
4. A symbol replaced by one with another first letter changes the first letter of the first name
   alone (`x1,x2` to a resistor is `R1,x2`; read in the code of `xschem replace_symbol` and
   `apply_symbol_prop()`). Older, another cause, not changed here.
5. A blank between a closing bracket and a comma makes the parser lose the comma:
   `x1[1:0] , x2` is read as the two devices `x1[1]x2` and `x1[0]x2`, on the sheet and in the
   netlist. A copy is written without the blanks and holds the three devices of the text
   (`x1[1:0],x2`). The reading is the parser's, for net names too, and is not changed here.
6. A sheet saved with a copy that had already lost its device is not repaired: such a copy is an
   ordinary single device.
