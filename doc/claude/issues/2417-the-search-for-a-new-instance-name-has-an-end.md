# 2417 — the search for a new instance name has an end: a second device named `RA,RB` stopped the program

**STAMP:** `v1 claim=fixed tree=fc6fe6f6d stamped=2026-12-29 fix=taken open=3`

## What a designer saw

A device is named `RA,RB` (one symbol, two devices in the netlist). A second device placed,
copied or pasted under that name: the program stands still, no window answers, and only
ending it from outside helps. The same with `A,B1`, `x[1:0],y`, `y,x[1:0]`, `a,b,c`, `a,,b`
and `a,`: every name that has a comma outside its brackets and a piece without a number before
the comma, or any piece behind a bracket's comma.

## The cause

`new_prop_string()` (`src/token.c`) makes a used name new by a number: the text before the
first digit or bracket, a number, the text from the first bracket on, the first of them that
no instance holds. For `RA,RB` the candidates are `RA,RB1`, `RA,RB2`, and so on: the number
reaches the last piece only, `RA` is in every candidate, an instance holds `RA`, so no
candidate is free. The loop had no end condition but a free candidate.

## The cure

- `new_name_number_stuck()` asks before the search: a single name that the candidates of two
  numbers share is in the candidate of every number; if an instance holds it, no number helps.
- Such a name is made new piece by piece (`new_name_by_pieces()`): each piece between commas
  that stand outside brackets and parentheses is treated the way a name of one piece is. A
  piece that nothing holds stays; a piece that is held gets the first free number of its own;
  the pieces chosen before it count as held. `RA,RB` placed three times is `RA,RB`,
  `RA1,RB1`, `RA2,RB2`: two devices stay two devices, each under a new name.
- Every search stops when it has tried more numbers than the table of names has entries
  (`new_name_search_over()`): each number that is taken is taken by an entry of its own, so a
  longer search cannot end. The entries are counted only by a search longer than the sheet
  has instances.
- Where no new name is found the old name stays and one line says so, on the terminal and in
  the status line: `Instance name a*2 is in use and no free name was found for it: the name is
  kept, rename one of the two instances`. The two instances then share a name, and the
  netlist's check of names used twice (`erc_duplicate_names()`, issue 2402) names the pair.
- An empty piece (`a,,b`) is no name: nothing is asked of the table for it and it stays.

A name whose search by one number ended before gets the name it got before: the search by
one number runs first and unchanged (`new_name_by_number()`), with the same memory of the
last number given.

## What was compared

Every distinct instance name that the text of the tree's sheets holds was placed twice in
the program before the cure and in the program with it, and the name of the second device
compared: the same for every name. None of those names has a comma outside brackets, so rows
S1 to S7 of the suite hold the shapes with a comma whose search ended before (`x1,x2`,
`RA,RB` beside a lone `RB`, `RA1,RB1`).

## The rows

`tests/headless/test_new_name_search_ends_2417.tcl`, every name in a child process under a
timeout (`new_name_search_child.tcl`), so that a search without an end is a red row:

- P: the shapes above placed again, the names the sheet then holds; three devices of two
  pieces are six single names, no two the same, and the netlist names no pair.
- K: `a*2` placed twice keeps its name, the line is said once, the netlist names the pair.
- S: names whose search ended before get the name they got before.
- D (a display): Edit > Create Instance, `RA,RB` typed into its field, two presses in the
  sheet, Escape, a copy by the key `c`, undo by the key `u`.

With the search as it was (no test before it, no bound), every row of P is red by its
child's timeout, K1 and K2 by the name the device then gets, and no row of S.

## Limits and what is still open

1. A name whose pieces all carry a number loses its second piece when it is placed again:
   `x1,x2` becomes the one device `x3`, `RA1,RB1` becomes `RA2`. The number replaces
   everything behind the first digit. Older than this issue, unchanged by it (rows S1, S7
   hold today's answer so that a change of it is seen).
2. `a*2` (a count behind a star) placed again: before, the search went on until the count
   was larger than the parser takes and the device got that unreadable name; now the name is
   kept and said. It is the one shape found whose name differs from before. Whether such a
   name should get a new name in another way (`a1*2`) is open.
3. Where duplicates are renamed (`check_unique_names()`), a piece that only the renamed
   instance itself holds gets a number too, though it could stay.
