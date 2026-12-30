# 2404 — the label parser ends: a step of zero or below, and a range of very many names, are answered as a name it cannot read

**STAMP:** `v1 claim=fixed tree=ec6c1f333 stamped=2026-12-29 fix=taken open=5`

A name with a range whose step is zero or below (`a[3..0..0]`, `a[3:0:0]`, `a[0..3..-1]`),
or with a range of very many indices (`a[400000000..0]`, a slip of the hand), made the
program take memory until there was none and die. Where the name stood decided when:

| where the name stands | the program died at |
|---|---|
| an instance name | a check of the sheet (`xschem check_schematic`), a netlist, File > Check and Save (before it saved) |
| a net label | the same |
| a pin of a symbol | a netlist; since issue 2401 (the width of a pin is asked at a check) also a check and File > Check and Save |

`xschem expandlabel {a[3..0..0]}` alone did it too.

## Cause

The index rules of `src/expandlabel.y` make one index after another in a loop and grow the
array as they go. The loops of the stepped ranges (`from:to:step`, `from..to..step`) ended
on a test of the next index against `to`; with a step of zero the index never moved, and
with a step below zero it moved AWAY from `to`, in either direction of the range. A range
of two numbers ended, but only after as many indices as it names. No rule asked how many
there would be, and the multiplier rules multiplied whatever they were given.

## Cure

`expandlabel_range_count()` works out, before a loop is entered and before anything is
allocated for the range, how many indices the range adds to those already there. A step of
zero or below, and a count beyond `EXPANDLABEL_MAXNAMES`, raise the parser's error
(`yyerror()`) and the rule gives the parse up (`YYABORT`). The stepped loops run exactly
that count; their direction is taken from a comparison of the two ends, not from their
difference (which passed the largest number for ends far apart). The multiplier rules ask
`expandlabel_mult_too_many()` and the list rules `expandlabel_join_too_many()` the same
question of the whole name, by the names its text holds: the multiplicity is not that
number where an index is a parameter (`a[w-1:0]` counts -1, so `a[w-1:0],b` counts 0).

A parse given up answers as every name the parser cannot read is answered: the name stands
as written, `expandlabel()` gives the multiplicity -1, `syntax error in <name>` goes to
the terminal, and on a display the box `Syntax error in identifier expansion: <name>`
comes as it does for any such name (once at each netlist; at a check once, until the next
netlist; never for a pin's width at a check).

Under that line, on the terminal and in the box, stands ONE more line that says which of
the two reasons it is and what to write instead (`expandlabel_refuse_step()`,
`expandlabel_refuse_many()`, handed to `expandlabel()` in `expandlabel_why`):

- `The step of a range, its third number, is zero or below here. Write a step of 1 or more (a[6..0..2] is a6,a4,a2,a0), or leave the step out.`
- `This would expand to more than <the bound> names. Write a shorter range or a smaller multiplier.`
  The figure is written from `EXPANDLABEL_MAXNAMES`.

A plain syntax error has no such line: its box and its terminal line are what they were.

The bound was first set sixteen times higher. The parser ended there too, but a netlist of
a net label of that many names did not end within the two minutes it was given, while a
check, and an instance name of that size, took seconds: the netlister has a step that grows
with the square of a net label's names. At the bound as it stands every road that was
measured (a net label, an instance name and a pin name of the bound's own size, at a netlist
and at a check, File > Check and Save) ends in seconds.

What the parser's stack still holds when a parse is given up, here or at any syntax error,
is freed by the grammar's `%destructor` lines. Before, the name in front of a syntax error
stayed allocated at every such error.

## What these names do, before and after

| name | before | after |
|---|---|---|
| `a[3..0..0]`, `a[3:0:0]`, `a[3..3..0]` | never ended | refused: `a[3..0..0]`, -1 |
| `a[0..3..-1]`, `a[3..0..-1]` | never ended, in either direction | refused |
| `a[400000000..0]` | all the memory | refused |
| `a[3..3..2]`, `a[5..5..1]`, `a[0..0]` | `a3`, `a5`, `a0`, one name | the same |
| `a[3:0:1:0]` (no repetition), `0*a`, `a*0`, `2*(0*a)` | the name as written, -1 (issue 0182) | the same |
| `a[0..2147483647..2000000000]` | never ended (the next index passed the largest number) | `a0,a2000000000` |
| `a[-2000000000..2000000000..2000000000]` | 45 names, wrong ones (the difference of the two ends passed the largest number) | `a-2000000000,a0,a2000000000` |
| `2000000*a`, `1025*a[1023..0]` | expanded | refused: more names than the bound |

A name that expanded to the bound or fewer names expands to the same bytes, but for the
stepped ranges whose arithmetic passed the largest number (the two rows above): row M2 holds
that for a matrix of names of every form the grammar knows, over a fixture the program
before this issue wrote. Those two give the right indices now, and that is meant: before,
one never ended and the other gave indices nobody wrote. Row E6 holds their answers.

## No tip-of-the-day question

None goes with this issue: it refuses a text nobody writes on purpose, and its two lines
are read only behind such a slip of the hand, where they already say what to write. The
question of these checks is the one of issue 2401 (`width-mismatch-on-a-vector-pin` in
`src/startup_quiz_bank.tcl`).

## Still open

1. The bound is on the number of names, not on memory, time or disk: the text of an
   expansion is that many times the length of the name, and what a caller does with a name
   inside the bound is the caller's (the netlister's step that grows with the square of a
   net label's names is still there, below the bound). A netlist of an instance vector of
   65536 elements on a symbol whose pin is a bus of 65536 bits, both names inside the
   bound, had not ended after 45 s and writes into the netlist folder as it goes: 256
   elements by 65536 bits wrote 150 MB in 13 s. A check of that sheet ends in 44 ms.
   (Measured on 2026-12-29; record `/home/analog/gbs15/R15/B11/a/closeB/out/product_qu.txt`.)
2. A number with more digits than an `int` holds is read by the lexer's `sscanf()`
   (`src/parselabel.l`) as whatever that gives; the count is worked out on it.
3. In the form `from:to:offset:repetitions` an offset times the repetitions beyond the
   largest number wraps, as it did; it ends.
4. A token of more than 8191 characters ended the PROGRAM, not the parse: `xschem
   expandlabel` of 8200 letters and `[3:0]` said `token too large, exceeds YYLMAX` and the
   program exited (the lexer's own fatal error). Older than this issue, the same before it,
   and not cured here: cured as issue 2413
   (`2413-a-piece-of-a-name-longer-than-the-lexer-takes.md`).
5. Once the text of a list passes 131072 characters, `expandlabel_join_too_many()` counts
   the names of the whole list again at every comma. Measured on 2026-12-29 (record
   `/home/analog/gbs15/R15/B11/a/closeB/out/holes_qu.txt` against `holes_qv.txt` there):
   6553 times `a[9:0]` and `b[5:0]`, joined (65536 names), 28 ms before this issue and
   251 ms now; 70000 times `a[w:0]`, joined (a text of 490000 characters), 0.39 s before
   and 3.9 s now. Only a typed list of thousands of pieces pays it; a range or a multiplier
   does not. A count carried beside the text would cure it.

## Fenced

`tests/headless/test_label_parser_ends_2404.tcl` (both arms), with its helper
`tests/headless/label_parser_ends_child.tcl` and the fixture
`tests/headless/fixtures/label_parser_2404/matrix.txt`: M (nothing else moves: the matrix,
answered by a child too), E (the names that did not end, family by family, the range over
every number there is among them, and the bound itself), R (the roads: an
instance name, a net label and a pin name at a check; a pin name, an instance name and a
net label at a netlist; Check and Save's own run), K (a refused name leaves nothing
allocated, also where the join of two ranges that fit one by one gives up, and where one
index follows a range that is full), T (the parser's word on the terminal: the line that says which reason and
what to write; a plain syntax error keeps its one line), D (File > Check and Save by its
menu entry saves; the parser's box and its text for both reasons, at a netlist and at a
check; a plain syntax error's box as it was). Every row that hands a name to the parser
does it in a child process under a memory ceiling and a timeout, the matrix too: the
suite's own text calls the expander nowhere (row M4).
