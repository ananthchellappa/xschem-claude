# 2145 — A measurement typed into the Calculator window reads its arguments as an output row does

**STAMP:** `v1 claim=fixed tree=fe261bc8a stamped=2026-12-10 fix=taken open=0`

Item S of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`measurement-with-an-expression-as-its-argument-is-refused-in-the-calculator-window`, option
`fix`; issue 2043, beside it). Receipt: `doc/claude/left_1915_batch/receipts/R11-S-fix.md`;
probes and logs in `/home/analog/gbs15/R11/S/`.

## What a user did and saw

On the bench `test_ac` with the state `ngspice_state1`, the transient unticked and the run made.
In the ASE-L window Tools > `Calculator`. `vf(out)-vf(minus)` typed in the buffer and `Eval`
answered a figure. `value(vf(out)-vf(minus),1e6)` typed there and `Eval` said

    Cannot measure: unknown token 'v(out)-v(minus)' (not an operator/function, number or raw variable).

(cut in its middle on the status line, whole in the history beside it). The same text as an
output row read `98.33`. Older than the round: the same on the code before it (suite
`test_calc_meas_expr_arg_2145` run on the Tcl of before, both arms; the card's steps typed in the
user's form off screen at 1366x768 on the Tcl of before and on this code: the receipt's
rehearsal).

Why: an output row hands every expression argument of a measurement through the translator that
reads `vf(out)-vf(minus)` (`calc::ix_meas_prep`, in `calc::et_check_text`). The window's `Eval`
handed the arguments on as typed (`calc::meas_eval`), so the engine was given `v(out)-v(minus)`
as one name.

## What it does now

1. **`Eval` of a measurement reads its arguments as an output row does.** The window's
   measurement arm calls the row's own mapping; nothing is copied. `value(vf(out)-vf(minus),1e6)`
   typed in the buffer and `Eval`: the buffer holds the figure the row's Value holds, and the
   status line says

       value(vf(out)-vf(minus), x=1e6) = 98.32985609440333

   (the row's Value is `9.832986e+01`, shown as `98.33`; the buffer holds `98.32985609440333`).

2. **Every measurement that takes an expression**, not `value()` alone: `cross`, `ymax`,
   `bandwidth`, `delay` (both of its expressions) and the others of the Functions panel. Row ME1
   takes the list from the catalogue and holds, for each, that the verb is handed what the row's
   road hands it.
3. **What the status line and the stack keep is the call as it was typed**, not the postfix the
   verb was handed: one undo in the buffer puts the typed call back, as before.
4. **An argument of several words that the row refuses is refused in the window with the row's
   sentence.** An operand missing (`value(vf(out) - ,1e6)` says `Cannot evaluate: '-' has no
   value after it.`), a measurement inside a measurement's expression: refused before the
   result is asked. A signal the results do not hold: refused after, naming the signal as
   typed, for example

       Cannot measure: unknown token 'vf(nosuch)' (not an operator/function, number or raw variable).

5. **An argument that is ONE WORD (no blank in it) and that the row refuses goes to the engine
   as typed, as before this issue**, so it reads in the window what it read there before: a net
   whose name ends in a sign or holds parentheses typed bare (`value(in+, 2m)`, `value(a(b),
   2m)`), a lone number in a spelling the translator refuses (`value(1M, 2m)` reads 0.001).
   One word that names nothing is refused in the engine's words, as before:
   `value(vf(out)-,1e6)` says `Cannot measure: unknown token 'v(out)-' (not an
   operator/function, number or raw variable).` An output row still refuses each of these
   with its own sentence (row ME7; the first of the Limits; confirm card C-S2).
6. **What worked before reads as before**: a call over one signal, over a postfix text
   (`value(vf(out) vf(minus) -,1e6)` is still the difference of the two magnitudes), with quoted
   names, over a bare name: the verb is handed exactly what it was handed (row ME5).
7. **A number in front of a signal reads the product.** `value(2*vf(out), 1e6)` is an
   expression the row's reading takes, so the window translates it and reads twice the
   signal. Before this issue the window handed `2*vf(out)` to the engine as one word and the
   engine read the number 2 and dropped the rest, with no word: a wrong figure, cured here for
   the texts the translator takes (row ME7). The engine's reading itself is not changed:
   Open 2.

Where it is typed: the buffer of the Calculator window, `Eval`. A call the form of a function of
the Functions panel composes into the buffer is read the same way at `Eval`.

## Limits

- **One word that the row's reading refuses** is the class the window and a row read
  differently, as they did before this issue: the window hands it to the engine as typed, a row
  refuses it. Found in it: a net whose name ends in a sign (`in+`, `in-`, `x.y+`, `q[2]-`) or
  holds parentheses (`a(b)`), typed bare, which reads the net in the window; the lone numbers
  `1M` (0.001), `0x10` (16), `1_0` (1) and `1k5` (1000), which read what the engine makes of
  them. Inside `vt( )` such a net reads in both places, quoted or not: `value(vt(in+), 2m)`.
  The first build of this issue refused the class in the window with the row's sentence;
  thirteen texts of the second reader's table read a figure before the round and were refused
  by it. Confirm card C-S2 holds the choice.
  An argument WITH a blank in it that the row's reading refuses (a quoted name that holds a blank
  would be one) is not of this class: the window refuses it with the row's sentence. Not
  measured: no such text was in the readers' tables.
- **A token that begins with a number is read by the engine as that number, the rest dropped
  with no word** (older; `plot_raw_custom_data()`). Where the whole argument is an expression
  the translator takes, the window is cured (item 7). Inside a postfix text it is alive, in the
  window and in a row: `value(2*vt(out) 1 +, 2m)` reads 3, `value(vt(out) 1k5 *, 2m)` reads the
  signal times 1000. Open 2. **Cured by issue 2163**: such a text is refused with one sentence.
  Of the lone numbers in the first of these Limits, `1M` (0.001) and `0x10` (16) read as
  before; `1_0` and `1k5`, which the engine cut to 1 and 1000, are handed to the engine as
  typed, as before, and refused there in that sentence (row ME7 turned for these two).
- **A device's parameter typed bare inside a measurement** (`value(@m1[id], 1m)`) is read by an
  output row through its `i(...)` spelling (issue 2074) and is still refused in the window, as a
  bare `@m1[id]` typed alone there is: `Cannot measure: unknown token '@m1[id]' (not an
  operator/function, number or raw variable).` That step asks the results, not the translator,
  and the card did not name it. Open 1.
  **Cured by issue 2209**: the window reads `@m1[id]` as a row does, alone and inside a
  measurement. (Measured there: the spelling that reads in both places is `it(@m1[id])`;
  `i(@m1[id])` with no analysis named is refused in both by the rule that a signal names
  its analysis.)
- **Which analysis is read when the text names none** is each place's own rule, as before: a row
  reads the run's results file by the row's rules, the window reads the result its Waveforms
  window shows. A text that names its analysis (`vf( )`, `vt( )`) reads the same in both.
- A measurement inside a measurement's expression argument is refused in both places, as before
  (a measurement as a NUMBER argument works in both, issue 1760).
- Older, met beside this issue and not changed (the same before and after, in the window and as
  a row):
  - bare names that slip the rule "a signal names its analysis" read the net with no `vt( )`:
    `vdd!`, `n~1`, `a=b`, `a&b`, `a|b`, `a%b` (`value(out, 2m)` is refused with `out names no
    analysis; write vt(out) or vf(out)`);
  - `value(vt(a:b), 2m)` reads the net `a.b` on a file that holds both `a.b` and `a:b`;
  - two sentences: `value(,1e6)` says `value: value: there is no expression to measure.` (the
    word twice), and a call with no closing parenthesis says `unknown token
    'value(v(out)-v(minus),1e6'`, with `v(` where `vf(` was typed;
  - a `value()` over a transient of a million points takes about 5 s in the window.
- A long sentence is cut in its middle on the status line, as before; the history beside the
  line and the Command window hold it whole.
- The form of a function of the Functions panel (the expression in the buffer, a click on
  `value`, the X point, `OK`, then `Eval`) and the buffer's undo after the figure were pressed in
  a probe, not in a row of the suite.
- The buffer's keys met on the way (Control-a is the start of the line, BackSpace takes one
  character; `ClrBuf` empties the buffer) were not chosen and are as they were.

## Open (the user's to decide)

1. **CLOSED by issue 2209** (the user chose `read` on 2026-12-10; not counted in the stamp
   any more). As it stood:
   **A device's parameter typed bare in the Calculator window.** A row reads `@m1[id]` through
   the results' own name `i(@m1[id])`; the window does not, alone or inside a measurement.
   Options: (a) leave (as built: write `i(@m1[id])` in the window); (b) read it in the window as
   a row does, in a plain expression and in a measurement alike.
2. **CLOSED by issue 2163** (the user chose `refuse` on 2026-12-10; not counted in the stamp
   any more). As it stood:
   **The engine reads a token that begins with a number as that number.** Older, not built.
   `plot_raw_custom_data()` (`src/save.c`) takes `2*vt(out)`, `1k5` or `2*nosuch` as 2, 1000
   and 2 and drops the rest with no word; the viewer's check of a postfix text
   (`wviewer::validate_rpn`) lets such a token through as a number. Alive inside a postfix
   text, in the window and in an output row: `value(2*vt(out) 1 +, 2m)` reads 3 (right: 225 on
   the second reader's file), `value(vt(out) 2*vt(a) +, 2m)` 114 (right: 396),
   `value(2*nosuch 1 +, 2m)` 3, `value(vt(out) 1k5 *, 2m)` 112000. Options: `refuse` (the
   engine refuses a token that begins with a number and is not a number, with one sentence, in
   the window and in a row; recommended) or `leave`.
