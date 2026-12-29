# 2404 — the label parser ends: a step of zero or below, and a range of very many names, are answered as a name it cannot read

**STAMP:** `v1 claim=fixed tree=7c1a45b49 stamped=2026-12-29 fix=taken open=4`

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
stepped ranges whose arithmetic passed the largest number (the two rows above, rows E6):
row M2 holds that for a matrix of names of every form the grammar knows, over a fixture
the program before this issue wrote.

## Still open

1. The box and the terminal line say `Syntax error` and the name. They do not say that the
   step is zero or that the range is too long; only the debug line of `yyerror()` on the
   terminal does (`a step of zero or below in identifier expansion`).
2. The bound is on the number of names, not on memory: the text of an expansion is that
   many times the length of the name, and a caller may be slow on a name inside the bound
   (a net label of the bound's own size at a netlist was stopped by the probe's timeout
   of two minutes; an instance name of that size, and a check, took seconds).
3. A number with more digits than an `int` holds is read by the lexer's `sscanf()`
   (`src/parselabel.l`) as whatever that gives; the count is worked out on it.
4. In the form `from:to:offset:repetitions` an offset times the repetitions beyond the
   largest number wraps, as it did; it ends.

## Fenced

`tests/headless/test_label_parser_ends_2404.tcl` (both arms), with its helper
`tests/headless/label_parser_ends_child.tcl` and the fixture
`tests/headless/fixtures/label_parser_2404/matrix.txt`: M (nothing else moves), E (the
names that did not end, family by family, and the bound itself), R (the roads: an
instance name, a net label and a pin name at a check; a pin name, an instance name and a
net label at a netlist; Check and Save's own run), K (a refused name leaves nothing
allocated), D (File > Check and Save by its menu entry saves; the parser's box). Every
row that hands such a name to the program does it in a child process under a memory
ceiling and a timeout.
