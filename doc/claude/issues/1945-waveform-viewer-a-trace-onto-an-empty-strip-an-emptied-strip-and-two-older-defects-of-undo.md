# 1945 — Waveform Viewer: a trace onto an empty strip gives it its axis kind, an emptied strip drops its Y unit, and two older defects of `u`

**STAMP:** `v1 claim=fixed tree=0104ce013 stamped=2026-12-07 fix=taken open=15`

Three cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the
user on the morning of 2026-12-07 and built in its sixth round. They settle Open 1, 13, 10
and 11 of issue 1942; what that issue settled otherwise holds. The engine (`src/draw.c`,
`src/callback.c`) is not touched; the change is in `src/wave_viewer.tcl`. Receipt:
`doc/claude/left_1915_batch/receipts/R6-V-fix.md`.

## Part A: a trace dragged onto an empty strip left a linear strip beside the Bode plot

**What a user did and saw.** On a Bode plot (one strip, logarithmic X, in dB) Graph > `Add
Graph` gives an empty strip, which is linear. A trace dragged into it stayed on that linear
strip, on `1 .. 1e6` beside the powers `0 .. 6` of the strip it came from, and without the
`dB` behind its numbers. `Split Strip` and `Move to Separate Strip` no longer did this since
issue 1942; the drag still did.

**The user's answer.** "An empty strip nobody set anything on takes the kind of the trace
that lands on it. The rule `Split Strip` now uses: a strip you set keeps its own."

**What it does now.**

- **An empty strip nobody has set an axis of takes the kind of the trace that is dragged
  onto it**: Log X, the unit its Y reads in (dB, deg) and the X window of the strip the trace
  leaves. Its Y is fitted. Log Y is not taken (as for a split).
- **A strip you set keeps its own**: an empty strip with Log X or Log Y ticked in Graph >
  `Axes...` keeps both ticks when a trace lands on it.
- **Several traces dragged together**: the strip takes the kind of the strip the first of
  them leaves, once.
- **A strip in another subwindow** takes the kind too and is fitted in X (another subwindow
  is another axis, as before).
- **A strip that already holds a trace keeps its own kind**, as before.
- **Undo**: the drag is one step. `u` gives back the strip as it was (empty, linear), `U`
  the strip with the taken kind.
- **The unit goes with the trace onto any empty strip**, also one you set a tick on: the unit
  is the trace's, nobody sets one on a strip. The same now for an empty strip that `Split
  Strip` or `Move to Separate Strip` uses and that had a tick set (issue 1942 left such a
  strip without a unit). Open 1.
- **A paste follows the same two rules** (after the second reader: the user's words are
  "the trace that lands on it"). A trace copied from a strip and pasted onto an empty strip
  nobody set anything on gives that strip Log X and the unit of the strip it was copied
  from; a strip you set keeps its ticks and reads in the trace's unit. The strip's windows
  are fitted, as after every paste. A paste lands on the current strip (the one with the
  bar). One undo step: `u` gives the empty strip back as it was. A strip a paste MAKES
  (multi-plot) goes the same way; that is read in the code, the rows paste onto a strip
  that is there.

**The roads that land a trace on a strip**, and what each does:

| road | an empty strip nobody set | an empty strip with a tick set |
|---|---|---|
| a drag of one trace or of several | takes Log X, the unit, the X window | keeps its ticks, takes the unit |
| Graph > `Split Strip`, `Split Strip` of a strip's menu, `Move to Separate Strip` (a strip they use instead of making one) | the same (issue 1942) | keeps its ticks, takes the unit (new) |
| the commands typed by hand in the Command window | as the drag and the menus | as the drag and the menus |
| a plot: Direct Plot, the Calculator sending a trace, ASE-L's plot after a run | the axis of the analysis (Log X for an AC result), as before | the axis of the analysis, as before |
| a paste of copied traces | takes Log X and the unit of the strip the trace was copied from; fitted | keeps its ticks, takes the unit |
| a new run (ASE-L's plot, destination Replace) | the plot's rule, as before: its traces go out and in again, and the strip gets the axis of the analysis | the plot's rule too: a Log X you set is overwritten (older; Open 9), and `u` gives it back |
| a new run whose results no longer hold a plotted trace | the trace stays on its strip, not drawn; kind and unit stay (measured by the second reader) | the same |
| Session > `Load State` | the strips come as the state holds them; a strip it holds empty comes without a unit, in every tab | the same |

The plot roads (Direct Plot, the Calculator, ASE-L's plot to any destination) do NOT follow
the cards' second rule and never did: a strip a plot fills takes the axis of the analysis
whether or not a tick was set on it (issue 1942, Limits). The cards name a move and a drag;
the plot's rule is left as it is.

There is no menu entry that moves a trace onto an existing strip; the drag is that door.

**The session's log, and a log written before this change.** The two commands of a move
take a last word, the mark of the rule: `wviewer::move_trace <strip> <trace> <to> <token>
kind2` and `wviewer::move_traces <pairs> <to> <token> kind2`. The drag gives it, and the line
the viewer writes then carries it. Without a word:
- typed by hand the command does what the drag does;
- READ FROM A FILE (a session log given again with Tools > `Replay action log...`, a script)
  it runs as it did before: the empty strip keeps its linear X and gets no unit, and the
  line written carries no word. A log written before holds the command without the word and
  is given again to the picture it was written on.
- The word `kind` (what issue 1942 wrote for one evening, for a strip a command MAKES) asks
  nothing of a move, which makes no strip: the strip keeps its own.
- Another last word is refused: `wviewer: wviewer::move_trace: 'linear' is not a word of this
  command; write kind2 there for an empty strip that takes the axis kind of the strip the
  trace comes from, or leave the word out. Nothing was changed.`
- **The line of a paste** is `wviewer::paste_payload <groups> <sites> <colors> <token>
  <kinds> kind2`: the kinds are Log X and the unit of the strip each group was copied from.
  A line without the last two (a log written before) pastes as it did: the strip keeps its
  ticks and gets no unit.

## Part B: an emptied strip kept the Y unit of the traces that had left it

**What a user did and saw.** Two phase traces plotted on an added strip and deleted: the
empty strip still read in `deg`. `Split Strip` of the Bode strip then used that strip, and
the magnitude on it read in `deg`.

**The user's answer.** "A strip that is emptied drops its Y unit."

**What it does now.**

- **A strip whose last trace is deleted, or moved or dragged away, shows no unit.**
- **The next trace to land on it reads in its own unit**: after the steps above every strip
  of the split reads in `dB`.
- **Undo**: `u` brings the traces back, and the strip reads in its unit again; `U` empties it
  again, without a unit.
- **The roads that empty a strip**: deleting its traces and a move or a drag of its last
  trace now drop the unit. Graph > `Clear All`, `Clear SubWin` and ASE-L's plot after a run
  (which takes its own traces out first) already did. A plot under Replace empties its
  landing strip and fills it in the same gesture; the plot sets the unit then, as before.
- **An older session log** that empties a strip replays to the same strips and windows; the
  emptied strip shows no unit where it showed the stale one.
- **A state saved before this issue** can hold an emptied strip with the unit of the traces
  that left it. Loaded now, that strip shows no unit, in the tab shown and in every other
  tab of the state, and a trace that lands on it (pasted too) reads in its own. (The first
  pass of this issue cleaned a state of one tab only; a state of two or more tabs kept the
  unit in every tab. The second reader's M2.)

## Part C: two older defects of `u`

**The first: the first `u` after an AC run turned the Bode plot linear.** Measured in the
user's form on the bench `test_ac` of `sky130_tests_ase`: the state as loaded plots a
transient (`out` and `minus` over a linear X); with the transient switched off, the next run
plots the same outputs as a Bode plot. The first `u` then showed the same traces over a
linear X of `1 .. 1e+12`, and `U` gave Log X back. Cause: ASE-L's plot after a run takes its
own traces out first, as one undo step, so that `u` brings the replaced traces back. When the
run plots the same traces again, going back to that step undid nothing but the logarithmic X
the AC plot had set.

**What it does now (the last state, after three looks of the second reader).** The rule:
**after `u` takes back the step of a run's plot, no strip is left on the other analysis' X
axis. A strip that holds the same traces keeps the X axis kind it has on screen, and the X
window on screen with it. A strip that comes back with other traces takes the X axis kind
the data in view is plotted on and the X window the strips of its own subwindow show on
screen (with none there to take it from: the whole X range of the data; never the window of
another subwindow). Not so a strip whose X kind the user had set to
another than the plot's own: it keeps the user's kind. Everything else the step holds comes
back, and `U` gives back exactly what `u` took.**

- **Nobody set anything**: transient plot, AC run, `u`: the Bode plot stays logarithmic on
  the window it showed. The run's plot is still one step, as it always was, so the presses
  of `u` that reach an edit made before the run are as they were; that press shows nothing
  new (Open 3).
- **The step holds more than the kind** (the reader's second look; before the third pass
  `u` turned the plot linear here, as before this issue). A Y range typed in Graph >
  `Axes...` on the transient plot, AC run (the run drops the range), `u`: the typed Y range
  is back and the Bode plot is logarithmic on its X window. Transient plot, Graph > `Add
  Graph`, `Delete Empty Strips` (the strip then stores the windows it shows), AC run, `u`:
  the Bode plot stays logarithmic on its X window, where the AC curves stood on the
  transient's `X 0 .. 1e-07`.
- **A Log X the user set comes back.** A Bode plot; Graph > `Axes...`, untick Log X, OK;
  Netlist and Run (the run's plot ticks Log X again, as it always did); `u`: the user's
  linear axis; `u`: the Log X of before the untick; `U`, `U` the same forward. As before
  this issue. The viewer marks a strip whose Log X the user sets to ANOTHER kind than the
  plot's own for what the strip shows (logarithmic for an AC result, linear for anything
  else), at Graph > `Axes...`, at Linear/Log of the axis menu and at the typed command. The
  mark goes when the user sets the kind back to the plot's own (a tick and an untick leave
  none), when a plot's rule changes the kind, and when the strip takes the kind of a trace
  that lands on it. A strip of the step without the mark is judged by itself: it keeps the
  kind on screen even when another strip of the same step is the user's.
- **A run that plots other traces** is one step as before: `u` brings the replaced traces
  and strips back, ON THE X AXIS OF THE DATA IN VIEW (the fourth pass, the reader's third
  look). A transient plot of two outputs, one unticked for the plot, the first AC run, `u`:
  the two traces are back on Log X, on the window the Bode plot showed (it was a linear
  `X 1 .. 1e+12`, the card's picture). A transient plot, Graph > `Split Strip`, the first AC
  run, `u`: the split is back with each trace on Log X (it was `out` on the transient's
  `X 0 .. 1e-07` over the AC data). The other way round the same: a Bode plot, the first
  transient run, `u`: the strips come back linear. A strip of the step whose kind is the
  plot's own already (a second run of the same analysis) comes back with its own X window,
  as before; an empty strip as it is. The Y of every strip comes back as the step holds
  it (Open 14).
- **An axis the user sets after the run** is a step of its own and comes back with `u`.

**The second: after `u` a strip that was automatic stored the window it showed.** After
`Split Strip` and `u` the picture was the one before, but the next run on another sweep was
not fitted: the strip stayed on `1 .. 1e6` where the new sweep was `0 .. 5`. The same after
`u` of a move of a trace, of a delete and of `Move to Separate Strip`. Cause: these commands
write the window every strip shows into the strip before they take their undo point, and
the point held those numbers.

**What it does now.** `u` gives back the strip as it was, not only its picture: an axis that
was automatic before the command is automatic again and follows the next run. A window the
user had zoomed with a box comes back as it was shown (a wheel step and a drag on the axis
go the same road; the box is what the rows drive); an axis typed in Graph > `Axes...` keeps its numbers. The same for every command
that takes its undo point this way: a move or a drag of a trace or of a strip, a split,
`Move to Separate Strip`, a delete, `Delete Empty Strips`, a marker placed or moved.

## Rows

`tests/headless/test_wave_empty_strip_and_undo_1945.tcl` (in both lists of
`tests/run_regression.tcl`). TK, CL and UN run on both arms: a move of one trace and of
several onto an empty strip on the model, with and without the rule; a strip a move or a
delete leaves empty; the card's steps on the model; the comparison a step of a run's own
plot is judged by. TD, TU and TR need a display: the real viewer, Graph > `Add Graph` and a
trace dragged into the strip (the drag's three handlers at the pixels of the two strips), a
strip with a tick set, the command without the word, the refusal; a strip in `deg` emptied
by a delete and by a drag, then Graph > `Split Strip`; `u` and `U` as keys until nothing
changes; a split, a delete and `Move to Separate Strip`, `u`, then a new run on another
sweep; a box zoom, a split and `u`; the door of a run's own plot with the same traces on
another axis kind, on the same kind, and with other traces; a state that holds an emptied
strip with a unit, loaded.

Added after the second reader: UN3, UN4, PS1 to PS3 and LT1 on both arms (the step of a run
with and without the user's mark; the mark at the two doors and under a plot's rule; a paste
on the model with and without the kinds; what a copy keeps; a layout of a loaded tab). With
a display: TR5 (Log X unticked, a run's plot, `u`, `u`, `U`, `U`), TD11 and TD12 (a state of
two tabs saved before, both tabs read, a paste onto the emptied strip and the line it
writes), TD13 and TD14 (a paste onto an `Add Graph` strip, `u` and `U`; the line of an older
log; the refusal), and TA1 and TA2: the card's first defect and the user's Log X through
REAL RUNS of ASE-L (a transient and two AC analyses of `tb_ft_test_2` on the registry
ngspice; a `skip:` line where that simulator is not installed).

Added in the third pass: UN5 on both arms (the run's step strip by strip: a typed Y range
and a stored X window, a marked strip beside an unmarked one, other traces, another number
of strips) and UN4 restated (the mark for a kind unlike the plot's own, at both doors, set
back). With a display: TR6 (tick and untick, then the run), TR7 and TR8 (a typed Y range;
`Add Graph` and `Delete Empty Strips`; `u` and `U`), and through real runs TA3 and TA4 (both
orders of a kind set back), TA5 and TA6 (the typed Y range; the stored windows). TR5 is now
the mirror on the fixture's own data, a DC sweep: Log X ticked on a linear plot.

Rows of other suites that stated what this issue changes, brought along: SWG15 of
`test_wave_subwindows`, MM4, MM5, MM6, MM7 and MM14 of `test_wave_trace_menu` and TD1 and TD2
of `test_wave_viewer` (the line a drag writes carries the word `kind2`); LG6 of
`test_wave_axes_dialog_1927` (the strips it states whole carry the user's mark after a Log X
tick).

## Limits

- **How "nobody has set an axis of it" is known** is issue 1942's: by comparison with what a
  new strip is made with (Log X off, Log Y off, no Y unit). So a strip that an AC plot made
  logarithmic and that was then emptied counts as one somebody set: it keeps Log X when a
  trace of a linear strip lands on it. Issue 1942, Open 12.
- **A trace that lands on a strip which already holds traces of another unit** leaves that
  strip's unit as it is: a phase trace dragged onto a strip in `dB` reads in `dB` there.
  Older, the same before this issue; a plot (Direct Plot, the Calculator) drops the unit of
  such a strip, a move does not. Open 8.
- **The first `u` after a run that plotted the same traces shows nothing new**: it takes the
  step of the run's plot, and the picture is the one before the press. Older for a run on
  the same axis kind; now the same after the first AC run, where it turned the plot linear.
  The next `u` takes the user's last edit. Open 3.
- **`u` across a run**: an edit made before a run and undone after it comes back on the
  strips of that time (a linear strip under AC data). Older; not changed.
- **A session log written from now on is not replayed by an older build.** Every drag writes
  the word `kind2` at the end of its line, also onto a strip that holds traces, and a paste
  writes its kinds and the word; a build before this issue stops the replay at such a line
  (`wrong # args`) and applies nothing after it (measured by the second reader on the tree
  before this round). An older log replays on this build as it did, except that a strip it
  empties shows no unit.
- **`wviewer::paste_payload` is the line a paste writes, for a replay**; the door of a paste
  is File > `Paste Traces` and Ctrl-V, which always follow the rules. The line without its
  last two words is a line of a log written before and pastes the older way whoever gives
  it, typed by hand too. That is meant, and unlike `wviewer::move_trace`, which is a
  command of its own and follows the rule when typed by hand.
- **Linear/Log of the axis menu** sets the mark but is no undo step: `u` does not take the
  choice back. Older (this issue added only the mark there). Open 13.
- **What comes back with the run's step besides the kind**: its Y window, typed or stored.
  After `Add Graph`, `Delete Empty Strips` and the first AC run, `u` leaves Log X and the X
  window but puts the Y window the transient's strip stored under the AC curves: measured
  in the user's form on `test_ac`, `Y 0.9 .. 0.92` where the curves lie between 0.31 and
  110, so most of them are outside it until View > `Fit` or `U`. A typed range and a stored
  one cannot be told apart in a strip. Open 14.
- **"Another kind of sweep" is told by Log X alone**: a linear window of a transient given
  back over a DC sweep (both linear) is as before. And the plot's own kind is judged by the
  analysis in view; a strip of traces of another loaded result is judged by that too.
- **A state saved by this build and loaded by a build before it** loads as it was saved
  (measured on the Tcl of before this round: the Bode strip logarithmic on its window, the
  empty strip linear, `Split Strip` and `u` work there the older way). A strip whose Log X
  the user set carries one more key in the state, the mark; the older build carries it
  along and does not read it.
- **The mark of a Log X the user set is not kept by `Clear All`**, which makes a new strip,
  and is not asked when an untouched strip is told (issue 1942, Open 12, stands as it is).
- **The strips a split, a move or a delete leaves on screen store the window they show**, as
  before: these commands write the view into the strips, so without `u` the next run on
  another sweep is not fitted in them (View > `Fit` fits). The repair is for what `u`
  gives back. (Since issue 2221, 2026-12-11, a delete no longer does: it leaves the
  windows of the strips that stay as they were. A split and a move still do.)
- **A new run whose results no longer hold a trace** keeps the trace on its strip, not drawn,
  as before; the strip is not emptied and keeps its unit. Read in the code, not driven.
- **A strip in `dB` or `deg` emptied by a delete and then filled by a plot** is fitted in Y,
  where before it kept the Y window of the traces that had left (the unit it had kept was
  the same as the new trace's). A strip without a unit kept that window until issue 2279
  (2026-12-13): since then the plot fits it too, by the user's answer on Open 5, and so
  it does a strip a move emptied (the answer of 2026-12-13, under Open 5).
- **Markers.** The undo point of a marker placed or moved goes the new way too; it is read
  in the code and not driven: the markers' suite times out before and after this issue
  (issue 1488).
- The rows drive synthetic events on a private display. The item was also driven as the user
  starts xschem (`sky130A/run.sh` on the bench `test_ac` of `sky130_tests_ase`, its
  transient switched off in memory; nothing was saved).

## Open

**For the user to confirm** (what this issue changes in two cards confirmed on the morning
of 2026-12-07, `empty-strip-nobody-set-takes-the-kind` and `split-takes-y-unit-not-log-y`):

1. **(a) A strip you set now shows the trace's unit.** An empty strip with Log X or Log Y
   ticked and no unit, used by `Split Strip` or `Move to Separate Strip`, or the landing
   place of a move, a drag or a paste, keeps its ticks and reads in the unit of the trace
   (`dB`, `deg`). The fifth round left such a strip without a unit ("a strip on which you
   set something keeps exactly that"). It is needed so that a trace that lands on an emptied
   Bode strip, which still has the Log X of its plot, reads in its own unit. The
   alternative: such a strip gets no unit.
2. **(b) A phase strip made linear on purpose and then emptied turns logarithmic at the
   next split.** Emptied, it drops its unit; with Log X unticked and no unit it is a strip
   nobody set, by the confirmed rule (issue 1942, Open 12). Before this round it kept `deg`,
   so it counted as set and stayed linear (and the trace on it read in `deg`). The
   alternative: the mark this issue now puts on a strip whose Log X the user set also tells
   an untouched strip, so that a strip unticked on purpose stays linear.

**Choices of this issue:**

3. **The first `u` after a run that plotted the same traces changes nothing and says
   nothing.** Built: the run's plot stays one step, and `u` of it leaves the picture as it
   is (unless the run overwrote a Log X the user had set: then that comes back). The
   alternatives: `u` passes that step over, so the first `u` after a run takes the user's
   last edit; or a word in the status line at such a press. Passing it over changes how many
   presses of `u` reach an edit made before a run: rows OV34 of
   `test_wave_overlay_latest_1780` and RK28 of `test_ase_replace_keeps_1765` count those
   presses (a first cut of this issue passed the step over, and they went red).
4. **The word `kind2` at `wviewer::move_trace`, `wviewer::move_traces` and
   `wviewer::paste_payload`**, that a command without it in a file runs the older way, and
   the sentence quoted above.
5. **A strip in `dB` or `deg` emptied and filled again by a plot is fitted in Y.** The
   alternative: it keeps the Y window of the traces that left.
   **ANSWERED by the user on 2026-12-12** (the page of decisions, card
   `rule-1945-emptied-strip-given-a-waveform-again`), the option taken, word for word:
   "Every such strip is fitted in Y to the new waveform. The old window belonged to curves
   that are gone, and a new curve outside it would not be seen. While the strip is empty it
   goes on showing what it showed, as today." Built as issue 2279 (2026-12-13): a strip a
   delete emptied is fitted by the plot that fills it, with a unit or without; what that
   issue leaves open is in its own Open list.
   **The same for a strip a MOVE emptied, ANSWERED by the user on 2026-12-13** (the page
   of decisions, card `strip-emptied-by-moving-its-waveform-away`). The card's question,
   word for word: "A strip that lost its last waveform because you MOVED the waveform to
   another strip, and then gets a waveform by a plot: it keeps its old Y window, before
   the batch and now. Your answer of 12 December names a delete." The text the `ok`
   accepts, word for word: "Not built: moving and splitting waveforms onto or off an
   emptied strip is a question you kept. My recommendation: the same as for a delete, the
   plot that fills it fits Y." Built in issue 2279's repair pass (2026-12-13): the move
   marks the strip it empties, as the delete does. What a waveform moved ONTO an emptied
   strip shows is not on the card and is not changed.
6. **A strip in another subwindow** takes the kind of a trace dragged onto it. The
   alternative: only a strip of the same subwindow does.
7. **A paste takes no X window** from the strip the trace was copied from (a move within a
   subwindow does): the pasted strip is fitted, as a paste always was.

**Older, met beside the item, not repaired:**

8. **A trace moved or pasted onto a strip that holds traces of another unit** keeps that
   strip's unit: a phase trace dragged onto the `dB` strip reads in `dB`, a `dB` trace pasted
   onto the strip that holds phase traces reads in `deg`, and `Split Strip` of such a strip
   then leaves the trace alone on a strip of the wrong unit (measured by the second reader;
   the move on both trees). The alternative: the strip drops its unit, as after a plot.
9. **A run ticks Log X again on a strip the user unticked it for** (and unticks one the
   user ticked on a transient plot): the plot's rule sets the axis of the analysis on every
   strip it fills. Should a run keep an axis kind the user set? Until then `u` gives it
   back.
10. **A press of `u` or `U` with nothing to take says nothing**, in the viewer or in the
    Command window.
11. **ASE-L on the bench `test_ac` does not plot the bench's own output `ph(out)` after an AC
    run.** The state holds the output `phout` (`ph(out)`, plot ticked); after the AC run the
    viewer shows `out` and `minus` alone, and nothing is said. Older: the same on the tree
    before this round (one run on each, the user's form).
12. **An emptied Bode strip counts as one somebody set** (its Log X came from the plot's
    rule): it keeps Log X whatever lands on it. Issue 1942, Open 12, is the same question.
13. **Linear/Log of the axis menu takes no undo step** (older): should `u` take the choice
    back, as it does for the tick in Graph > `Axes...`?
14. **A Y window the strip stored before the run comes back with the run's step**, like a
    typed one. The alternative: only a Y range the user typed comes back; that needs a mark
    at the doors that type a range.
15. **The mark of a Log X the user set is kept in a saved state** and read back at Load
    State; a build before this issue carries the key and does not read it (measured twice).
    The alternative: the mark is not saved, and a kind the user set is the plot's own after
    a load.
