# 1942 — Waveform Viewer: a strip split from another takes its axis kind, and a field of Graph > Axes... holds eight figures

**STAMP:** `v1 claim=fixed tree=69c1848f5 stamped=2026-12-07 fix=taken open=9`

Two cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the
user on the late evening of 2026-12-06 and built in its fifth round (a first cut, and a
second and a third pass after the second reader, `/home/analog/gbs15/driver/verify5_W.md`). They settle
Open 10 and Open 1 of issue 1930; what that issue settled otherwise holds. The engine
(`src/draw.c`, `src/callback.c`) is not touched. Receipt:
`doc/claude/left_1915_batch/receipts/R5-W-fix.md`.

## Part A: Split Strip on a Bode plot made a linear strip

**What a user did and saw.** On an AC plot (one strip, `out` and `minus` over a logarithmic
X) Graph > `Split Strip` gave two strips: the first kept Log X, the new one came up with a
linear X on `1 .. 1e12`. One subwindow then held a strip of each scale without anybody
asking for it, and a right-button box drawn in one of them misplaced the other (the box
writes one pair of numbers onto every strip: the linear strip showed the powers of ten as
values, or the logarithmic one went blank; issue 1930, Open 11).

**The user's answer.** "Split Strip gives the new strip the axis kind of the strip it was
split from. A strip split from a Bode plot is logarithmic too, so a subwindow of both kinds
no longer comes about by itself; one made on purpose (Log X ticked for one strip) still
behaves as described."

**What it does now.**

- **Every strip a split MAKES is logarithmic in X when the strip it is split from is**, and
  shows the same X window as that strip (the whole sweep, or the zoom the strip was in).
  The same from Graph > `Split Strip`, from `Split Strip` in the menu of a right click on
  a strip's empty space, from the command typed by hand, and after a state was loaded.
  There is no key for a split.
- **`Move to Separate Strip`** (the menu of a right click on a trace) follows the same
  rule: the strip it makes for the trace takes the kind of the strip the trace leaves.
- **The unit of the Y axis goes with it**: the strips split from a strip that reads in dB
  read in dB (before, the new strips carried no unit).
- **Log Y is not taken.** The Y of a strip the command makes is linear and fitted.
- **An empty strip the command uses instead of making one** (a split and `Move to
  Separate Strip` take an empty strip that is in reach before they add one, for example
  one made with Graph > `Add Graph`): when nobody has set an axis of it, it is treated as
  the strip the command makes and takes the kind, the Y unit and the X window. So the
  Bode plot, Graph > `Add Graph`, Graph > `Split Strip` gives logarithmic strips, and a box
  then is right on all of them. (The second pass left that strip linear: `minus` on `X 1
  .. 1e+12`, and after a box on 3 Hz to 6.4 Hz under `out` on 1 kHz to 2.3 MHz.)
- **A used strip on which the user set something keeps exactly that**: Log X or Log Y
  ticked for it in Graph > `Axes...`, or a Y unit. CHANGED BY ISSUE 1945 (the sixth round),
  for the user to confirm (its Open 1 and 2): the ticks are kept as said here, but the
  strip now READS IN THE UNIT OF THE TRACE that lands on it (`dB`, `deg`), where this
  issue left it without one; and no empty strip holds a Y unit any more (a strip that is
  emptied drops it), so a phase strip made linear on purpose and then emptied counts as a
  strip nobody set and turns logarithmic at the next split, where it stayed linear in
  `deg`. It is fitted in X when its scale is not
  the source's. (The first cut gave such a strip the kind of the trace's strip, and an
  empty strip the user had ticked Log X for turned linear.)
- **A trace moved or dragged onto an empty strip that is already there** is as before
  this issue: the strip keeps its own ticks, set or not. Open 1; settled by issue 1945: an
  empty strip nobody set anything on takes the kind of the trace dragged onto it.
- **A strip that already holds a trace keeps its own kind** when another trace lands on it.
- **Undo**: the split is one step. `u` gives back the picture of the strip before: its
  traces, its Log X and the window it showed; `U` gives the split again. (See the limit
  about what the strip stores after `u`.)
- **A box zoom after the split is right on every strip**, since all of them are of one
  scale.
- **A subwindow of two kinds made on purpose** behaves as issue 1930 describes: after a
  split, Log X unticked for one strip in Graph > `Axes...` (with `Shared X Axis` off; with
  it on the tick goes to every strip of the subwindow) leaves that strip linear between
  logarithmic ones, and with Shared X on, X min `1k` and X max `1meg` typed for the
  linear strip show 1 kHz to 1 MHz on every strip, each in its own unit, in one undo step.

**The session's log, and a log written before this change.** The two commands take a last
word, `kind2`, the mark of the rule: `wviewer::split_strip <strip> <token> kind2`,
`wviewer::move_trace_to_new_strip <strip> <trace> <token> kind2`. The menus give it, and
the line the viewer writes then carries it. The word may stand in the place of a token
that is left out (`wviewer::split_strip 0 kind2`, the viewer that is open). The word
`kind` is what the second pass of this issue wrote for one evening (the strip the command
makes only, a used empty strip keeps its own); a line that holds it is given again as it
ran then. Without a word:
- typed by hand (the Command window) the command does what the menu does;
- READ FROM A FILE (a session log given again with Tools > `Replay action log...`, a script)
  it runs as it did before this issue: the new strip keeps a linear X. A log written
  before holds the command without the word, was written against linear new strips, and
  its later lines name their X in linear numbers. So such a log is given again to the
  picture it was written on (replayed the first cut's way, the strip was logarithmic with
  no trace on it and its axis read `infT infT`). A log written now replays to its own
  picture.
- The first time in a file that such a command makes a linear strip from a logarithmic
  one, one line says so, once for that file: `wviewer: before_split.session:
  wviewer::split_strip there is given without the word kind2, as a session log or a script
  written before this version gives it, so the strip it made from strip 0 (Log X) has a
  linear X, as it had then. Write kind2 as the last word of the command for a strip of the
  same axis kind: that is what the menus do, and the same command typed by hand.`
- Another last word is refused: `wviewer: wviewer::split_strip: 'linear' is not a word of
  this command; write kind2 there for a new strip with the axis kind of the strip it comes
  from, or leave the word out. Nothing was changed.`
- A word in the token's place that is neither the token of an open viewer nor a word of
  the command is refused too: `wviewer: wviewer::split_strip: 'kind3' is neither the token
  of an open waveform viewer nor a word of this command; the words it takes are kind2 and
  kind (write kind2 for a new strip with the axis kind of the strip it comes from), or
  leave the word out. Nothing was changed.`
The lines of a plain move (`wviewer::move_trace`, `wviewer::move_traces`) are as they were.

## Part B: inside a zoom a field held sixteen figures

**What a user did and saw.** After a box zoom on a Bode plot, Graph > `Axes...` read X min
`1.092184226263197e3` and X max `2.300964403100635e6`. A designer reads 1.09 kHz out of
sixteen figures. The same on a linear axis after a step of the wheel with Control or a pan:
`0.26018047491422835`.

**The user's answer.** "Eight figures in the field. A field you did not touch is still
handed on as the stored number, because it is judged against the text the dialog put there
when it opened; a figure you type is taken as typed."

**What it does now.**

- **A field holds eight figures**: `1.0921842e3` and `2.3009644e6` for the box above,
  `0.26018047` on the linear axis. The four fields, on a logarithmic and on a linear
  axis. A number that fits is shown as it is stored (`1e3`, `50e-6`), as before.
- **More than eight only where eight cannot tell the two ends of an axis apart** (a deep
  zoom: a late edge of a long transient): then both fields of that axis get as many
  figures as it takes for the two texts to differ, `0.5249814184941` and
  `0.5249814184943`. (The first cut read both as `0.52498142`.)
- **The notation.** A linear field keeps the notation of the stored number, which is what
  the field showed before: a number stored written out reads written out
  (`81030.80261026177` reads `81030.803`), one stored with an exponent keeps it. A
  logarithmic field keeps the viewer's spelling it had (written out from a thousandth up
  to a thousand, any other as mantissa and exponent).
- **A field nobody typed in is no word about that end.** `OK` with nothing typed moves
  nothing and is no step, ten times over. An end typed alone leaves the other end on the
  number the strip holds, to its last figure, not on the figures its field showed.
- **A figure you type is taken as typed**: one more figure typed behind what a field shows
  is that number.
- **A field typed to say what the other field of its axis shows** is refused as before, and
  the dialog stays up: `X min and X max are the same number (31.5417), a window of no
  width. Give two limits that differ, or leave both fields blank for an automatic axis.`
  The sentence quotes the text of the field nobody typed in, with however many figures it
  holds; when both fields were typed, the number as it was typed (`0.1234567890123`).
- **A rounding that carries gives a normal number**: a linear `9.99999999999e5` reads
  `1e6`, `999999.999999` reads `1000000`.
- **Log X ticked or unticked in the same `OK` as a typed end**: the end nobody typed goes
  to the other scale as the value with all its figures, as before.

## Rows

`tests/headless/test_wave_split_keeps_axis_kind_1942.tcl` (in both lists of
`tests/run_regression.tcl`). FG and SP run on both arms: the text of a field against the
stored number behind it, two ends that agree in eight, nine and twelve figures, the
notation of a linear field; a move of a trace and a split on the model, with and without
the rule; the mark. SD, FD and RP need a display: the real viewer split by the command, by
the two menus, after a state was loaded and inside a box, `u` and `U` as keys until
nothing changes; Graph > `Add Graph`, a split or `Move to Separate Strip`, and a box, the
windows read in every strip; an `Add Graph` strip with a tick set; a trace moved onto an
empty strip; a subwindow of two kinds made on purpose;
the real dialog inside a zoom and inside a window narrower than eight figures, on a
logarithmic and on a linear strip; a session log written by the tree before this issue,
one written by the second pass's code (`tests/headless/wave_split_1942/`) and one written
now, each given again with the proc Tools > `Replay action log...` calls.

Rows of other suites that stated what this issue changes, brought along: LG3 and the
tolerance of LX4 of `test_wave_axes_dialog_1927` (a field read every figure); SG9 and SG11
of `test_wave_split_strip` and TG8 of `test_wave_trace_menu` (the menu's command and the
line it writes carry the word `kind2`).

## Limits

- **After `u` of a split the strip stores the window it shows.** The picture is the one
  before, but a strip that was automatic is fixed on those numbers afterwards, so the next
  run on another sweep is not fitted. Older and the same before this issue, as after `u`
  of any command that folds the view into the model; the rows of this issue compare the
  picture after `u` and do not see it. Open 10; settled by issue 1945: an axis that was
  automatic is automatic again after `u`.
- **The eight figures a field shows, typed over it, change nothing and say nothing**: the
  field counts as untouched, the dialog closes, no step. Typing `500000.12` over a field
  that reads `500000.12` for a stored `500000.123456` does not round the end. Open 7.
- **The field is not the stored number.** A number typed with more than eight figures is
  stored as typed and reads in eight when the dialog is opened again. The typed commands
  (`wviewer::axes_apply`, `wviewer::zoom_to`) and the lines of the session log hold every
  figure.
- **How "nobody has set an axis of it" is known**: by comparison with what a new strip is
  made with (Log X off, Log Y off, no Y unit), not by a mark at the doors that set an
  axis. It cannot tell a user who wants those defaults on purpose and so set nothing (an
  `Add Graph` strip meant to stay linear on a Bode plot: untick Log X for it after the
  split, Shared X off), nor a tick set and taken off again. In steps: a strip split off a
  Bode plot, Log X unticked for it in Graph > `Axes...` (a linear strip on purpose), its
  trace moved away: the strip is empty with the defaults again, and a later `Split Strip`
  uses it and makes it logarithmic, where before this issue it stayed linear. The strip's
  stored window is not asked: a trace that lands replaces it in any case. Open 12.
- **A script of today that splits a strip must say `kind2`** to get what the menu gives:
  read from a file, the command without the word is taken for a line of an older log. The
  one line above says so the first time it matters in that file.
- **A strip that gets its trace by a plot** takes its axis from the analysis
  (logarithmic for an AC result), as before; the rule above is for a strip made from
  another strip.
- **A trace of another analysis that sits on a logarithmic strip** (a transient trace on
  the Bode strip) makes a logarithmic strip when it is split off: the rule looks at the
  strip, not at the trace. Not driven in a viewer with two databases. Open 2.
- **A strip of traces with mixed units** has no Y unit, and the strips split from it get
  none, though each holds one trace of one unit.
- **With Shared X off the strips of a split each keep their own X afterwards**: an X typed
  for one of them is that strip's alone, as before.
- **A box zoom or a drag on the axis numbers in a subwindow of two kinds made on purpose**
  still writes one pair of numbers onto every strip (issue 1930, Open 11; the user chose
  the split, not the engine's gestures).
  **Answered since by issue 2141**: each strip is handed the window in its own scale.
- **A replayed log leaves Graph > `Axes...` open** when it holds the line the menu wrote
  for opening it. Older.
- The rows drive synthetic events on a private display. The item was also driven as the
  user starts xschem (`sky130A/run.sh` on the bench `test_ac` of `sky130_tests_ase`, its
  transient switched off in memory; nothing was saved), on 1920x1080 and on 1366x768.

## Open

1. **A trace moved or dragged onto an empty strip that is already there.** SETTLED by the
   user's answer of the morning of 2026-12-07 and built as issue 1945 (an empty strip
   nobody set anything on takes the kind of the trace that lands on it). As it stood: the
   strip keeps its own ticks, as before. The question: should an empty strip take the axis
   kind of the trace that lands on it? The road it matters on: a strip added to a Bode
   plot with Graph > `Add Graph` is linear, and a trace dragged into it leaves a linear
   strip beside the logarithmic ones. (`Split Strip` and `Move to Separate Strip` no longer
   do: a strip they use that nobody touched takes the kind.)
2. **A trace of another analysis leaving a logarithmic strip** makes a logarithmic strip.
   The alternative: the kind follows the trace's analysis, not the strip it sat on.
3. **Log Y.** Built: not taken; the new strip's Y is linear and fitted, so one split of a
   strip with Log Y gives two Y kinds. The alternative: the new strips take Log Y too.
4. **The unit of the Y axis** (dB, deg). Built: taken, with the kind. The card named Log X
   alone.
5. **`Move to Separate Strip`** follows the rule. The alternative: the split alone.
6. **The linear fields.** Built: eight figures there too. The card named the logarithmic
   axis; the linear one showed up to seventeen after a wheel step or a pan.
7. **Typing exactly the figures a field shows** changes nothing and says nothing. The
   alternative: a way to round the end to what the field reads.
8. **A number typed with more than eight figures** reads in eight when the dialog is opened
   again. The alternative: a number the user typed is shown as typed.
9. **The word `kind2`**, that a command without it in a file runs the older way, and the
   two sentences quoted above.
10. **After `u` a strip that was automatic is fixed** and does not follow the next run
    (older, not to be repaired here). SETTLED by the user's answer of the morning of
    2026-12-07 and repaired as issue 1945.
11. **The first `u` after an AC run turns the Bode plot linear** (older, the same on the
    tree before this issue; `U` gives Log X back). SETTLED by the same answer and repaired
    as issue 1945: that `u` leaves Log X as it is.
12. **How an untouched strip is known.** Built: an empty strip with Log X and Log Y off and
    no Y unit counts as one nobody has set an axis of. So a strip made linear on purpose
    (Log X unticked for it in Graph > `Axes...`) and then emptied is taken for an untouched
    one: a later `Split Strip` uses it and makes it logarithmic. The alternative: a mark
    set by the doors through which a user sets an axis, which could tell a default chosen
    on purpose.
13. **An emptied strip keeps the Y unit of the traces that left it** (SETTLED by the user's
    answer of the morning of 2026-12-07 and built as issue 1945: a strip that is emptied
    drops its Y unit; older, the same on
    the tree before this issue): two phase traces plotted on an added strip and deleted,
    then `Split Strip` of the Bode strip uses that strip, and the trace on it reads in
    `deg`.
