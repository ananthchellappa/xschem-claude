# 2416 — a text read into a block of fixed size: a graph whose bound is a number and hundreds of letters ended the program at the draw

**STAMP:** `v1 claim=fixed tree=1cf98824e stamped=2026-12-29 fix=taken open=2`

## What a designer saw

A graph whose `x1` (or `x2`, `y1`, `y2`, `ypos1`, `ypos2`, a cursor) is a number with some
hundreds of letters behind it, a slip of a paste: the sheet loads, and at the draw the
program is gone (`*** stack smashing detected ***`, SIGABRT, no emergency save). Without
a display the same sheet is loaded and written as SVG and nothing ends (measured; the SVG
written there is a tenth of the size of the one written on a display).

## The cause

`atof_eng()` (`src/editprop.c`) reads a number with its engineering suffix:
`sscanf(s, "%lf%s", &a, suffix)` with `char suffix[100]`. The `%s` has no bound, and the
text is whatever the sheet holds.

## The cure

The suffix is read with the array's own bound (the width of the format is made from the
same number as the array). Only the first characters of the suffix are ever looked at
(`k`, `meg`, `M`, `m`, ...), so the cut changes no answer: measured through the expression
evaluator (`xschem eval_expr`) and through a graph drawn and written as SVG, for `1`, `1k`,
`2.5meg`, `3u`, `1e-9`, `4.7n`, `1x`, `1 k`, no text, letters only, `1M`, `1m`, `2G`, and
`1` with 99 and with 100 letters: the same answers before and after. With 300 letters the
program before ended on a display; now the graph is drawn as for the number alone.
Nothing is said about the letters: the value is read as far as it can be.

## Every place that reads a text with `sscanf` or `fscanf`

All of `src/*.c`, `src/*.h` and the three grammar files, the generated parsers apart. One
line a place: what is read, where to, where the text comes from.

| place | format | target | the text | |
|---|---|---|---|---|
| `atof_eng()`, `editprop.c` | `%lf%s` | `char suffix[100]` | a graph's bounds and cursors as the sheet holds them, a Tcl result, a number of an expression | CURED: the width is the array's |
| `atof_spice()`, `editprop.c` | `%lf%s` | `char suffix[100]` | its own copy of the text, cut to an array of the same size first | sound |
| `drc_check_as()`, `editprop.c` | `%199[^ \t\n{}]` | `char proc[200]` | a symbol's `drc` attribute | sound: bounded |
| `instcheck()`, `netlist.c` | `%[^[]` | a block of the node name's length | a part of that node name | sound: sized from the text |
| `read_dataset()`, `rawtovcd.c` | `%d %s` | an array as long as the line's | a line read with `fgets` into an array of that size | sound |
| `read_dataset()`, `save.c` | `%[^\t]` | a block of the line's length | that line of a raw file | sound: sized from the text |
| `read_line()`, `save.c` | `%298[^\r\n]` | `char s[300]` | a file | sound: bounded |
| `model_name()`, `spice_netlist.c`, three calls | `%s %s` | two blocks of the text's length | a model attribute | sound: sized from the text |
| `spectre_model_name()`, `spectre_netlist.c`, three calls | `%s %s` | two blocks of the text's length | a model attribute | sound: sized from the text |
| `new_prop_string()`, `token.c` | `%[^[0-9]` | a block of the name's length | an instance name | sound: sized from the text |
| the six slotted places of `token.c` and `xschem instance_pin_coord` | `%s` | a block of the name's length | the text behind an instance name's colon | sound since issue 2415 |
| `spice_get_node()`, `token.c` | `%[^ ]` | a block of the token's length | a part of that token | sound: sized from the text |
| `translate()`, `token.c`, seven calls (`@spice_get_voltage(`, `@spice_get_current...`, `@spice_get_modelparam_`, `@spice_get_modelvoltage_`) | `%[^)]`, `%[^(]`, `%s` | blocks of the token's length | that token | sound: sized from the text |
| `kklex()`, `eval_expr.y` | `%99[.0-9a-zA-Z_-]` | `char s[100]` | an expression | sound: bounded |
| the lexer's numbers, `parselabel.l` | `%d` | an `int` | a token of digits | no text is read |

Every other `sscanf` and `fscanf` of the tree reads numbers or single characters, or
skips a text without keeping it (`%*[...]`).

## The slot that was never read

`xschem getprop instance_pin <instance> <pin> <attribute>` (`src/scheduler.c`) took the
slot of a slotted device with `sscanf(ss + 1, "%d", &slot)` and used it whether or not a
number was read: with `U1:`, `U1:x` or `R:` and letters the slot was what the stack held,
and the answer any piece of the attribute or none (it was none in every run measured).
The slot is used only where a number was read; where none stands behind the colon the
attribute stands as it is written, as in the seven places of issue 2415.

| instance name | before | now |
|---|---|---|
| `U1:2`, `U1:2:3` | `b`, `f` | the same |
| `U1` | `a:b:c:d`, `e:f:g:h` | the same |
| `U1:9`, `U1:0` (a slot that is not there) | nothing | the same |
| `U1:`, `U1:x`, `U1: 2` (the name is `U1:`) | nothing (not defined) | `a:b:c:d`, `e:f:g:h` |

valgrind on the pin's number asked for an instance named `R:letters`: no line.

## The rows

`tests/headless/test_label_parser_ends_2404.tcl`, each in a child under a memory ceiling
and a timeout: `L2404-G1` (the values through the expression evaluator, both arms; the
same on the program before), `L2404-G2` (display: a graph with 99, 100 and 300 letters
behind its number is drawn, each as the number alone; the program before ended at 300),
`L2404-G3` (the pin's number by the pin's name for seven instance names; the program
before answered nothing for the three names with no number).

No tip-of-the-day question: a fault's cure, nothing a designer does differently.

## Still open

1. Other ways a text gets into an array of fixed size (`strcpy`, `sprintf`, a loop) were
   not searched here: this issue is the `scanf` family.
2. A number with hundreds of letters behind it is read as the number and nothing is said.
