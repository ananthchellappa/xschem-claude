# 2062 — A typed `xschem setprop` whose value is not taken says so

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=3`

Item M of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`typed-setprop-of-a-value-with-a-stray-brace-is-dropped-without-a-word` (found beside issue
2011), answered `say`: "The command says that the value was not taken, and why." Receipt:
`doc/claude/left_1915_batch/receipts/R10-M-fix.md`.

## What a designer did and saw

A sky130 resistor's segment count `ns` is kept a whole number by a count rule of the limits
(`src/property_form.tcl`). In the sky130 workarea (the user's start line) the workarea's limits
table holds that rule from the start; with no workarea the resistors' own rule
(`sky130_res_limits`) is loaded with the resistors' procedures at the first netlist of a sheet
that has such resistors. Once a rule stands, a value that is no
number, typed or set by a script (`xschem setprop instance RD2 ns "3}"`, or a word), was put
back by the rule to what the attribute held, or to 1 where it held nothing, and the command
answered the instance's name as if it had set it. Measured first on the code before the
change, which showed more than the card said:

- in a script, and without a display, nothing was said anywhere;
- typed in the Command window, a line in the note colour stood under the typed one, `warning:
  RD2 (res_high_po_0p35): ns=3} must be a whole number >= 1; ns set to 2`, and then the answer
  `RD2`: "set to 2" where 2 was the value before;
- the sheet was marked as edited (a star in the title) and an undo step was made that takes
  nothing back;
- on a resistor with no `ns` of its own (the test sheet's `R6`) the attribute `ns=1` was added.

## What it does now

`xschem setprop instance <name> <attribute> <value>` asks the rule before it writes anything
(`devlim_not_taken()`, `devlim::not_taken`). A value that is no number, for an attribute the
rule keeps a count, is not taken: the command raises one sentence, and the sheet, its title,
the undo list and the attribute are as they were. No number is also what the rule cannot
round: `inf`, `nan`, a number too large to hold (`1e400`).

`xschem setprop: the value was not taken. RD2 (res_high_po_0p35): ns=3} must be a whole number
>= 1. ns is still 2 and nothing was changed`

(`ns is still not set` where the instance has no `ns` of its own.) Where it is read: typed in
the Command window, the sentence stands under the typed line in the error colour, and no answer
follows; in a script the command raises it, so the script stops at that line unless it catches
the error; the session log holds the typed line as a comment (`# failed: xschem setprop
instance RD2 ns "3}"`), which a replay does not run. The `-fast` and `-fastundo` forms say the
same.

A value that is taken is answered as before, with the instance's name. A NUMBER the rule
corrects is corrected and said as before (2.5 becomes 3, 0 becomes 1, with `warning: ...; ns
set to 3` in the Command window and the instance's name as the answer). An attribute the rule
does not name, and a device with no rule, take a value with a stray brace as before (issue 1989
says it at the netlist).

## Limits

- Where no count rule stands yet, the same command sets the value, as before (the netlist then
  says it: issue 1989). That is a start with no workarea, before the first netlist of a sheet
  with such resistors; in the sky130 workarea the rule stands from the start and the typed
  line is refused before any netlist.
- A script that sets such a value now stops at that line. A session log of an earlier day that
  holds such a line as a command (it was answered as done) stops there when it is given again
  with Tools > `Replay action log...`: `# replay STOPPED in {<file>}: xschem setprop: the value
  was not taken. ...`; the lines before it are applied.
- A number the rule corrects to the value the attribute already holds (`ns 0` on `ns=1`; a
  width below the minimum on a device at the minimum) changes nothing and still answers the
  instance's name, with the rule's warning in the Command window. Without a display the
  same warning is written once on the standard error for every number the rule corrects
  (issue 2153; it was silent there when this issue was written), and nothing is added to
  the standard output or to the answer.
- The whole-string form (`xschem setprop instance R1 allprops {...}`) is not asked: the rule
  corrects the count inside it as before, with the warning in the Command window only and
  the instance's name as the answer. The OP Analyzer's Apply goes this way.
- The property form (`q`) is unchanged: it corrects on leaving the field and at `OK`.
- With the session log on (the usual start), a script that is not run from the Command window
  (a file read at the start, a timer, a hook) reads the EMPTY string as the answer of a
  command that did its work, where the instance's name is expected; typed in the Command
  window, and in a file given there with `source`, the answer is the name. Before this issue
  and after it; older, not looked into here. Such a script can tell a refusal by the raise
  alone.
- Any PDK whose limits keep a count behaves the same; this tree has the sky130 resistors'.

## Open (the user's to decide)

1. An error or an answer: the command raises, so a script stops there. The other way: answer
   the sentence without raising, and the script goes on (the session log would then hold the
   line as a command).
2. The corrected numbers that change nothing (third Limit): say them too.
3. With no workarea: load the resistors' rule at the start, so that the command behaves the
   same before the first netlist (in the sky130 workarea it already does).

## Suite

`tests/headless/test_setprop_not_taken_said_2062.tcl` (both arms; the Command window's rows
with a display, the session log's with `--logdir`). Row RS16b of `test_sky130_res_series` was
brought to the new behaviour (a parameter name is not taken and the command raises).
