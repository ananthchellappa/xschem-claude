# 2354 — ASE-L: the devices' operating points at chosen times of a transient (`infotimes`), and `Transient Operating Points` in Results > Annotate

**STAMP:** `v1 claim=fixed tree=9b493e7ff stamped=2026-12-19 fix=taken open=9`

The receipt is `doc/claude/left_1915_batch/receipts/R12-OPT-fix.md`; the hand decks, their logs
and the suite's outputs are in `/home/analog/gbs15/R15/OPT/p1/`. The suite is
`tests/headless/test_ase_tran_infotimes_2354.tcl`. It stands on issue 2332 (ASE-L asks the
executable what it has), on issue 2333 (the accuracy word) and on issue 2334 (a temperature that
changes during a transient), whose way of offering, greying and refusing a part of the transient's
form this follows.

## What the user asked

On 18 December 2026, word for word:

1. "Am I right that you have incorporated OP analyses at user-specified instants in transient
   simulation into the ASE-L GUI?"
2. "For the OP at chosen times of transient, am I right that you already did some research into
   how Cadence ADE-L supports it so that the GUI looks similar?"
3. "Yes, proceed with the build of this feature. When done, also do a blog post (images embedded)
   using the theme you have previously, on the new feature. We'd like to present screen captures
   so people know what to expect." and "Not urgent. Schedule per your convenience and minimize
   disruption of ongoing work".

The user's own in it: the feature is to be in the ASE-L GUI, looking like ADE-L's, and a blog
post with screen captures follows it. Everything else here was chosen in the build, on
recommendation, under the user's standing words of 11 December 2026 ("keep following your
recommendation on any decision point"): each such choice is an entry of `Open` below, for the
user to overrule.

## What it was

An ngspice of the fork's ver_55 keeps every device's operating point at the times of a list on
the tran line (`infotimes=[t1 t2 ...]`, the word of the transient options of Cadence's
simulators). ASE-L did not know the word. A designer who wanted a transistor's gm at 5 ns of a
transient typed the word into the transient's verbatim block by hand, and nothing kept the
simulator's second plot, which lives only in the simulator's memory: it was gone when the run
ended. On the schematic there was the operating point's values, and no other.

## What it is now

**The field.** Analyses > `Choose…`, `tran`: under the rows of `Dynamic Parameter`, one entry
`Operating points at times (infotimes):`. It takes single times of the run, in seconds, typed as
they are written on the line: `1u 1.5u 2u` (square brackets round them are taken; a number takes
the simulator's scale factors, as the times of a temperature schedule do). One line under it
follows what is typed:

- empty: `Times of the run, for example 1u 1.5u 2u: the simulator keeps every device's operating
  point at each. After the run: Results > Annotate > Transient Operating Points.`
- with times: `3 times: 2n, 5n and 12n`; and where the stop time is a plain number, the times the
  run will not reach, before any run: `4 times: 2n, 5n, 12n and 30n. 1 of them is outside the run
  (below 0, or later than 'Stop time (s)') and is dropped by the simulator: 30n` (with `Use
  initial conditions` ticked a time of 0 is such a time too, and the line says so);
- a list that cannot be read: the first reason with its cure, and OK is refused with it in the
  form's status line. A word that is no number: `cannot read 'tstop' as a number for 'Operating
  points at times (infotimes)': type each time as a number (5n, 1.5e-6); a design variable is not
  read here`. A comma: `cannot read '5n,10n' as a number for …: separate the times with spaces,
  and write a decimal point, not a comma` (a comma is not taken as a separator: `1,5n` would be
  read as two times where a decimal comma was meant);
- a time named twice is one time (`5n 5e-9 12n` reads back as `2 times: 5n and 12n`): on the
  line read back, on the deck's line and in the count after the run.

The entry's tool-tip says what it is, how a time is written, what holds for a time outside the
run, where the word goes and where the values are seen. The Analyses list shows the list behind
the row's line: `tran 0.1n 20n  + infotimes (3 times)`.

**Offered only where the simulator has it.** The entry is live when the executable chosen states
`capability.tran-infotimes` at a level of 1 or more in its answer to `--features`
(`ase::sim_features`); with any other it is greyed, and a line under it says why. Where the same
reason already stands in the form under a field above it (a greyed `Accuracy`, a greyed `Dynamic
Parameter`: an executable with no `--features` at all) that line is ONE line that names the
field above, `Operating points at times (infotimes): not offered by this simulator either, for
the reason given above under '<that field>'.`, so that the line of the times under it stays in
view on a small screen; where no field above says it, it is the sentence of
`ase::feature_why_not`, whole. A state
saved with times keeps them whatever the executable (they are a row's own key, written and read
back as any other). Opened with an executable that does not have the feature, the entry holds the
times and can be emptied, and every door that writes or shows a deck refuses the bench before
anything is written, in one sentence that names both cures:

`ase: the tran analysis (tran1) keeps the devices' operating points at times of the run
(Operating points at times (infotimes)): <the reason of ase::feature_why_not, with its cure>, or
empty 'Operating points at times (infotimes)'`

**The deck.** The word stands behind the tran line's own words and behind a schedule's:
`tran 0.1n 20n infotimes=[2n 5n 12n]`, each time as it was typed. The simulator makes a second
plot (`Infotimes Snapshot`) in its memory and names it in the variable `infotimes_plot`. Behind
the transient's own block the deck writes that plot, whole, into a file of its own beside the
results file, `<run directory>/<cell>_ase.infotimes`, by a name beside it and then a move, with
appending off for that one write:

```
if $?infotimes_plot
  unset appendwrite
  write <file>.tmp {$infotimes_plot}.all
  shell mv -f <file>.tmp <file>
  set appendwrite
end
```

In a transient long enough for checkpoints (`ase::ckpt_plan`) the same write and move stand inside
the checkpoint loop, behind the checkpoint's own move, so that a run that Stop ends keeps the
times it had reached at its last checkpoint. The results file, its plot map and the
reconciliation of plots are untouched: the results file of such a run holds the transient alone,
as before. A transient with no list has a deck that holds nothing of this. Where two transients
of one bench name times, the later one removes the file of the earlier one before it runs
(`shell rm -f <file>` in front of its line), so that the file is the later one's or none.

**The file travels with the result.** A run deletes the file of the run before it (and the name
beside it, and the file of one point made for the schematic) before it starts its simulator.
Results > `Save…` copies it with the result (`ase::saved_artifacts`); a saved result put in view
shows its own kept points; Results > `Delete…` removes it with the folder. Load State changes
nothing about it: it is in the run directory, beside the results file. A second session on the
same run directory reads the same file.

**After the run** the designer is told, in the Command window and the action log, where the
other notes about a run's results are (`ase::itimes_report`):

- every line the simulator wrote about the word, as it wrote it:
  `ase: the simulator says: Warning: infotimes: 1 of 4 times are outside the run and are dropped,
  the first of them 3e-08 s`;
- `ase: the transient kept its devices' operating points at 3 of the 4 times named in 'Operating
  points at times (infotimes)' (2n, 5n and 12n). Results > Annotate > Transient Operating Points
  puts them on the schematic.`;
- where the run did not finish, how it ended: `… (100u) before it was stopped. Results > …`,
  `… (20u and 60u) before it failed. Results > …`;
- where it kept none: `ase: the transient kept no operating point of its devices: the run reached
  none of the 2 times named in '…' (a time outside the run).`; for a run that failed, `… the run
  failed before any of the 2 times named in '…' was written (a run that fails keeps what its last
  checkpoint wrote, and a run too short for checkpoints nothing).`; for a run that was stopped,
  `… the run was stopped before any of the 2 times named in '…' was written (a run that is
  stopped keeps what its last checkpoint wrote).`; and where every named time lies outside the
  transient and the run did not finish (a later analysis of the bench failed, a Stop), that the
  times lie outside it, not that the run ended before them: `… all 2 times named in '…' lie
  outside the transient, so there was no operating point to keep before the run failed.` (`…
  before the run was stopped.`; with one time, `the time named in '…' lies outside …`);
- after a point of a campaign the sentence names the point's folder and not the entry: `… (2n, 5n
  and 12n). They are in this point's folder (<folder>); Results > Annotate reads the points of a
  plain run only.`

**The entry.** Results > Annotate has a fourth entry under the three, with ADE-L's label:
`Transient Operating Points`. Pressed,

- with several kept times, a small form asks which: the times in a list, as the form writes
  them, the last one chosen, and ADE-L's row of buttons, `OK`, `Apply`, `Cancel`. `OK` (Return,
  a double click) puts the chosen time on the schematic and closes the list. `Apply` puts it on
  the schematic and leaves the list up with that time chosen, so that the times are stepped
  through without picking the entry again. `Cancel` (Escape, the window's close button) closes
  the list and changes nothing: what `Apply` put up stays. The list goes where the entry goes
  off; left up over a newer result, `Apply` and `OK` are refused with the times that result
  holds and the list is closed;
- with one kept time nothing is asked;
- with none, the entry names the cure that fits what the result in view holds about its own
  run (`ase::ui::annot_top_none_says`; the section "What a result holds about the times its run
  named" below). Each begins `ase: Transient Operating Points: the result in view kept no
  operating points of its transient`, and goes on:
  - its run named no time: `. Name the times in the transient's form (Analyses > Choose…, tran,
    'Operating points at times (infotimes)') and run again; the stop time, named there as a
    time, keeps the final point.`
  - its run named times and was stopped before the first of them was written: `: its run was
    stopped before the first of the 2 times it named, 1.5m, was written. Run again and let the
    run go on past 1.5m (a run that is stopped keeps what its last checkpoint wrote), or name an
    earlier time in the transient's form (…) first.`
  - it failed before that: `: its run failed before the time it named, 12n, was written. Run
    again and let the run go on past 12n (the Simulation Log says why it failed), or name an
    earlier time in the transient's form (…) first.`
  - a run of the session is under way and has written none of them yet: `: its run has not
    written the first of the 2 times it named, 1.5m. Let the run go on past 1.5m and pick the
    entry again (the times are written at a checkpoint and at the transient's end), or name an
    earlier time in the transient's form (…) and run again.`
  - its log has no closing line and no run is under way (an xschem that ended during the run):
    `: its run did not end before the first of the 2 times it named, 1.5m, was written. Run
    again and let the run go on past 1.5m, or name an earlier time in the transient's form (…)
    first.`
  - every time it named lies outside the transient: `: all 2 times its run named lie outside the
    transient (the simulator drops a time below 0 or later than the stop time, and 0 with
    initial conditions). Name times within the run in the transient's form (…) and run again;
    the stop time, named there as a time, keeps the final point.`; and where the run ended well
    and the row cannot tell (a stop time that is no plain number): `: its run ended without
    keeping any of the 2 times it named (…). Name times within the run …`
  - nothing says what its run named: `. Where its run named no times, name them in the
    transient's form (…) and run again (the stop time, named there as a time, keeps the final
    point); where it named times, let the run go on past the first of them, or name an earlier
    one.`

  The three for a run that was stopped, that failed or that is under way are read where a
  session with no window loses its values and where a script gives the entry's command. At a
  session window, after a run that was stopped or that failed the entry is grey (the session
  has no result in view), and the Command window said at the run's end why nothing was kept
  and what such a run keeps (the sentence after the run). While a run is under way no run's
  end has spoken yet, and at a session window the entry is live where the tick of the run
  before is still on.
- picked while it is ticked, the entry unticks (a tick is a tick), and says so in one sentence, a
  note: `ase: Transient Operating Points at 5n went off the schematic: the entry was unticked.`
  On a bench of a transient alone the result holds no operating point to come back, and the
  designer did not ask for one (the entry's own show switched `Operating Point info` on): the
  same one sentence says so, `… the entry was unticked, and the result in view holds no
  operating point to show in its place.`, and the sentence about the results file (`ase: could
  not put the results from … onto the schematic …`) is not said, there or at the end of a
  later run, for as long as `Operating Point info` is on by the entry's doing alone. A designer
  who ticks `Operating Point info` on such a result hears that sentence as before (row A21).

Then the values of that time are on the schematic the way `Operating Point info` puts the
operating point's: the devices' blocks, the branch currents, and the node voltages where `DC
Node Voltages` is ticked, one level down as well. A script, or a session with no window, uses
`ase::ui::annot_top_show <session key> <time>` (seconds, or as the form writes a time: `12n`);
pressed where no window can ask, the entry says so and names that door.

**How it lives with the three entries.** The three own the three bits of the design's one mask
(what is shown). The fourth owns no bit: it says WHICH RESULT the first two show. Ticking it turns
`Operating Point info` on where it is off (through `ase::ui::annot_apply`, the one writer of the
mask) and leaves `DC Node Voltages` as it is; unticking it puts the run's operating point back
under the two as they stand; the third entry (at a cursor) is not touched. The reason: the values
of a kept time are an operating point, and the sheet has one place where a device's operating
point is drawn. A bit of its own would need a second set of texts on every symbol.

**The chosen time is seen while its values are up**: as the first row of every device's block on
the sheet (`time = 5n`), behind `State:` in the session window's status bar (` — sheet: transient
at 5n`), and in the sentence said when the values go up. The menu's tick and the status bar's
words are one answer, "the values are on the sheet" (`ase::ui::annot_top_shown`): both are off
while the design's window shows another sheet, and while the design's mask shows nothing of an
operating point (`Operating Point info` and `DC Node Voltages` both unticked); the status bar
follows when the Annotate menu is posted and when the session window gets the keyboard.

**The session log.** The list's opening writes one line, `set ::ase::ui::annot(<session>,top) 0`
(the line of the entry's tick, which the menu's wrapper writes; given again it changes nothing),
and not the entry's call, which given again would open the list (row U20b). `OK` and `Apply`
write the call that puts the time up, `ase::ui::annot_top_show <session> 5n`, so that the line given again puts the same time
up with no list. An untick, and a pick with one kept time, stay the two lines the menu's wrapper
writes (the tick's value and the entry's command), which given again do the same.

**The values are the result in view's, or they go.** Every place that asks whether the sheet's
numbers are the session's asks `ase::ui::annot_top_here` first: a tick, the end of a run however
it ended (finished, failed, stopped), another result in view, Session > Load State, and the end
of a run of another session window of this xschem on the same results file. While the entry is
ticked the values are made again from the result now in view where that holds the chosen time;
where it does not, the entry goes off with one sentence, said once, and the two entries show
that result's operating point, or nothing where there is none:

- `ase: Transient Operating Points at 12n went off the schematic: the result in view did not
  keep that time.`
- `… the result in view kept no operating points of its transient`, and behind it the reason
  and the cure that the entry picked for that result says, word for word (row A25).
- `… no result is in view now.` (a run that failed or was stopped and left none; a state loaded
  that has none)
- `… another ASE-L window put its own values on that schematic.` (a note: one design window
  shows one result, and the session whose values go says so). Said only where the other window
  did put its own result there: its pick of a time, its `Apply`, the end of a run of its own that
  left a result. A window that has nothing of its own to put (its run failed or was stopped, or
  its results are older than the circuit on screen) leaves the other's kept time on the sheet,
  with its tick, and nothing is said (rows R10, R11), as it leaves the other's operating point.

**The same holds for `Operating Point info` and `DC Node Voltages`.** A results file that the
session itself put on the schematic, and that is not its result in view any more, comes off at
the same doors (`ase::ui::annot_ensure_loaded`, by the record of `ase::ui::annot_put_note`):
after a run that failed or that Stop ended, and after Load State of a state with another run
directory, the sheet shows the result now in view or nothing, never the numbers of the run
before. Before this, those numbers stayed on the sheet under the tick until a run finished well.
A database the designer loaded from somewhere else is left alone, as before.

**Through the keys too.** With annotation switched off (`Ctrl-6`) the end of a run and Session >
Load State take nothing off the window: nothing is owed to a sheet that shows nothing (row F29
of `tests/headless/test_annot_stale_0684.tcl`, unchanged). The file of the run before then stays
on the window, and the key that switches annotation on again (`6`, `Alt-6`:
`cadence::annot_mode` in `utils/annot_mode.tcl`) showed its numbers under "These results were
already loaded." The key now asks the session first (`ase::ui::annot_put_gone`): a file that a
session put on the window itself (its results file, or the one-point file of a kept time) and
that is not that session's result in view any more is taken off. Where the session has no
results now, nothing is looked for in its place, the sheet shows nothing, the kept time's tick
and the status bar's time are off, and the key says one sentence, whole in the Command window
and the session window:

- after a run that failed or was stopped: `Showing device operating-point values on the
  schematic. The values that were here were taken off: they are from an earlier run, and this
  state has no results now (a failed or stopped run leaves none). Run the simulation again.`
- after a state loaded with another run directory and no results: `… The values that were here
  were taken off: they are from another run directory, and the state loaded now has no results
  in its own. Run it, or load its results.`

The schematic window's status line shows only a part of a line that long, so it holds the short
form, which names the cure: `Values of an earlier run taken off. Run the simulation again.` and
`Values of another run directory taken off. Run it, or load results.` (row R20 measures both
against the label's width in the schematic window at the size it has where no place is
remembered for it; a window made much narrower, or one that comes up at a narrower remembered place,
leaves the label less than either needs, as it does for every sentence of these keys).

Where the session has another result in view (a state loaded that has results; a run that ended
well with annotation off), the key shows that result. A kept time's tick is off then, and the
entry says why, once, as at every place it goes off: `ase: Transient Operating Points at 5n went
off the schematic: a newer result is in view; tick the entry again to see that time of the new
run.` where the new run kept the time too (the key does not make the values again; row R19),
`… another result is in view; tick the entry again to see that time of it.` where another result
that holds the time came in view, and the reasons of the list above where it does not. The file
that the key itself puts up for a session is the session's from then on, so that a run of it that
fails takes the numbers off as where the menu's entry put them there. A database from anywhere
else is shown as before (rows R15, R16). So "never the numbers of the run before" holds at the
keys by rows R12, R12b, R13, R13b, R14, R14b (the three doors, `Operating Point info` and a kept
time, `6` and `Alt-6`), R17 and R18 of `tests/headless/test_ase_tran_infotimes_2354.tcl`.

Kept points of an earlier run
than the deck now on disk are not used, as the results file of such a run is not: `ase:
Transient Operating Points: <file> is from an earlier run than the circuit now on screen, so it
was not used. Run the simulation again first.`

**How the values reach the sheet.** The schematic's annotation reads an operating point from a
results file. ASE-L makes one from the chosen row (`ase::itimes_op_write`): a file of one plot
`Operating Point`, one point, every variable of the row under its own name with the row's own
number, at `<the session's run directory>/<cell>_ase.infotimes.op` (never in a saved result's
folder), and attaches it (`op_annot::db_attach`). The row `time = <t>` over a block is written
by `op_annot::text` from what `op_annot::_tcaption_here` answers for the file the window paints
from; the draw-time proc itself asks the window nothing it did not ask before (issue 0447's
rule, which row D9 of `tests/headless/test_op_param_store_1245.tcl` holds). No C code changed.

## What a result holds about the times its run named

A run writes the state it was made from beside its deck (`<cell>_ase.runstate`,
`ase::run_deck`; a run that starts deletes the one of the run before), and its log ends with a
line that says how the run ended (`=== exit <status> after <t> s ===`, or `=== stopped after
<t> s ===` for a run that Simulation > Stop ended). Results > Save copies both with the result.
So for a fresh result and for a saved result that is selected alike, `ase::itimes_result_facts`
reads from the result in view, and never from the form's present row:

- whether anything says what the run named (`known`): the state of the run is there. It is not
  there before the first run of a run directory, in a saved result whose state Save made from
  the session's state of that moment (the meta's `state_source current`: the run's own was
  gone), and in a folder of files put there by hand;
- how many times the run's transient named, and the earliest of them that the row itself does
  not put outside the run (the row the sentence after a run counts against: the last enabled
  one with a list);
- whether every one of them lies outside the transient, by the row (`ase::itimes_all_outside`);
- how the run ended, by the log's last line: well, failed, stopped; and where it has no such
  line, whether a run of the session's results file is under way in this xschem
  (`ase::run_in_flight`) or the run did not end (an xschem that ended during it).

The session's own mark of a stopped run is not asked: it is in memory only, and a run that a
script starts does not reset it (measured: it stayed set over later runs that ended well).

## Three things that a later reading found (19 December)

Measured first, on the head `9b493e7ff`, with real runs on the fork build and no session
window, on a private display and with no display (the same on both):

| the road | before | now |
|---|---|---|
| a transient that names 1.5m and 1.99m, stopped behind its first checkpoint and before 1.5m; the entry picked (the same for that result saved and selected) | `… kept no operating points of its transient. Name the times in the transient's form … and run again …` (the times were named) | `…: its run was stopped before the first of the 2 times it named, 1.5m, was written. Run again and let the run go on past 1.5m (…), or name an earlier time … first.` |
| a transient whose two times lie behind its stop time, and a transfer function from a source that is not there (the deck writes it behind the transient); the run fails | the simulator's warning that 2 of 2 times are dropped, and then `… the run failed before any of the 2 times named in '…' was written (…)` | the warning, and `… all 2 times named in '…' lie outside the transient, so there was no operating point to keep before the run failed.` |
| a session with no session window: a run ends, 5n is put on the sheet; a second run of the session is stopped (and one that fails) | the first run's values stay on the sheet with the tick, until something asks | when the event loop has turned they are off, with the tick, and the entry says once `… at 5n went off the schematic: no result is in view now.` |

1. **The entry's cure.** One text for a result that kept nothing, by what the result holds about
   its own run (the list above), said by the entry picked for it and by the entry going off over
   it (rows A22 to A25, A10, P5, P8d, U18).
2. **Times outside the transient.** The form lets such times through with a line under the field
   (`… are outside the run … No operating point is kept`): the simulator drops them with one
   warning and runs, which row P8 holds for a run that ends well. A time before a start of
   saving is no such time: the simulator keeps it (measured: `tstart` 5n, the time 2n, one row
   kept). The deck writes the operating point, a DC sweep and an AC analysis in front of the
   transient, and a noise analysis, a transfer function and a sensitivity behind it (read off
   the decks): one of the latter that fails ends the run behind a transient that ended. The
   sentence then says that the times lie outside the transient (rows A19b, A19c, P8d); the two
   sentences of a run that failed, or was stopped, before its times are as they were.
3. **A session with no session window.** The sheet's question at a run's end was asked only by
   the callback of a run that a session window starts. `ase::run_done` now asks it, at idle as
   that callback does, for every open session that has no window, whose own run writes the
   results file of the run that ended, and that holds a record of numbers it put on a sheet
   (`ase::ui::annot_run_ended`; rows A26, A26b, A26c). A session whose own callback ends the
   run (a run started through the session's doors) asks there, as before, and is not asked
   twice. A session WITH a window is asked there too, where the run's own callback does not ask
   it: a run of its session that a script starts, a run of a second session with no window on
   the same results file (rows R21, R22); two session windows on one file with one running
   through its own door are each asked once (rows R23, R24). A session that shows a kept
   time's values is asked in front of one that holds only the note of its results file, so
   that its values go with its own reason and cure and not because the other put its numbers
   first (row R25). A script may not turn the event
   loop between two runs: the question of the first
   run's end then comes up inside the wait for the second, whose start deleted the results. It
   is not asked while a run of the session's results file is under way: that run's end asks
   (`ase::ui::annot_run_ended_idle`; row A26d, and row P5, which was red on the cut without
   this).

## What was measured first, by hand decks

On the fork build of 18 December 2026 (`ngspice-55`, built 02:03:20 UTC) and on the stock 45.2:

1. The plot: `tran 0.1n 20n infotimes=[2n 5n 12n 30n]` ends with status 0, warns once about the
   time behind the stop time, and leaves a second plot of 3 rows that is never the current plot;
   the transient's own `write` holds the transient alone.
2. The file: `write <file> {$infotimes_plot}.all` gives, byte for byte, the file that `setplot`
   and a bare `write` give, without changing the current plot; names as in an operating point's
   file (`i(@d1[id])`, `@d1[gd]`, `v(out)`, `i(v1)`), `time` as the scale.
3. In checkpoint pieces (`stop after` / `resume`): one plot throughout, and it holds at each stop
   the times reached so far (1, 2, 3, 3 and at the end 4 rows of 4).
4. Stop: a Stop is the end of the process; the file of the last checkpoint stays (row P10: a
   transient stopped after the first of two named times keeps that one).
5. With a schedule of the temperature on the same line, in either order, with and without `uic`:
   both act; a later transient without the word removes the variable.
6. The stock ngspice: `Error: unknown parameter on .tran - ignored` and the analysis is not run
   (status 1); with `uic` on the line it runs the transient with no word about the list and keeps
   nothing. So such a bench is refused at ASE-L's doors.

On 19 December, on the fork build that was in use then (sha256 `c505d28f39e38753`), with
ASE-L's own decks and no session window:

7. A transient that names 1.5m and 1.99m, stopped behind its first checkpoint: no results
   file, no file of kept points, a checkpoint file, the state the run was made from (it names
   `1.5m 1.99m`) and a log whose last line is `=== stopped after <t> s ===`; Results > Save
   copies all of them.
8. A time before a start of saving (`tstart` 5n, the time 2n) is kept: one row. Two times
   behind the stop time and a transfer function from a source that is not there: status 1,
   the transient's warning `2 of 2 times are outside the run and are dropped` in the log, the
   transfer function's line behind the transient's in the deck. With a DC sweep of such a
   source the run fails in front of the transient, and the log has no such warning.
9. With no session window, the values of a kept time on the sheet and a second run of the
   session stopped (or failing): nothing asked the sheet's question at that run's end.

## Limits

1. **Numbers only.** A time is a number in the simulator's spelling (`5n`, `1.5e-6`): no design
   variable, no expression, no comma between the times. (The times of a temperature schedule are
   read the same way.)
2. **One file per run.** A bench with two transients that each name times keeps the kept points
   of the later one, or none where the later one reached none of its times: it removes the file
   of the earlier one before it runs, and the sentence after the run counts against its list.
3. **What is kept is the simulator's choice**: every node, every branch, and the values of every
   device that its `infotimes` keeps, whatever the bench saves. A block on the sheet shows the
   rows its symbol's descriptor declares; a row the simulator did not keep is blank.
4. **A run that Stop ends, and a run that fails, keep what the last checkpoint had.** A time
   reached after the last checkpoint is lost with the run. A transient too short for checkpoints
   writes the file only at its end, so stopped or failed it keeps nothing. The sentence after
   the run says which of these it was. A time that the simulator reached behind the last
   checkpoint of a run that then failed is not kept, so the Simulation Log's own count of times
   (`Run: infotimes 3 of 4 times`) can be higher than the count in ASE-L's sentence (`… at 2 of
   the 4 times …`), which counts what the kept file holds. The only simulator that takes times
   is the one whose failed run keeps its last checkpoint: the stock ngspice, whose failed run
   keeps every row it computed (issue 2353), takes no times.
5. **The file of one point is the session's run directory's**, and it stays there after an
   untick until the next run deletes it. Two session windows of one xschem on one run directory
   that each tick the entry write the same file, and one design window shows one result: the
   window whose values go says so. On ONE run directory a run of the other window is this
   window's run too: its kept time is made again from what that run left where it kept the
   time (a stopped run's last checkpoint too), and goes with this window's own reason where it
   did not. With a run directory EACH, a run of the other window that ends well takes the sheet
   (the last run to end has it) and this window's kept time goes with the note; one that fails
   or is stopped has nothing to put and leaves this window's values, tick and all. A SECOND XSCHEM on the same run directory is not told when
   the other one's run ends: its sheet keeps what it shows until something there asks (a tick,
   a run, another result in view). A run directory that cannot be written: refused, with its
   cure.
6. **Where the time is not seen.** The node voltages and branch currents on the sheet carry no
   caption of their own: with the entry ticked they are the kept time's, and the time is in the
   devices' blocks and in the session window's status bar. A sheet with no device block (the top
   sheet of a bench made of blocks) shows the time only in the status bar. The schematic window
   is not raised when the values go up (a finished run does not raise it either): on a small
   screen it may lie under the other windows.
7. **A campaign's points** each write their own file into the point's folder, and the sentence
   after a point names that folder. The entry does not read a campaign's points: after a
   campaign it shows the kept points of the last plain run, or is greyed where there is none.
8. **The file is read as this machine wrote it** (native doubles): a file of kept points copied
   from a machine of another byte order is not read.
9. **A file whose bytes are fewer than its header counts** (a write cut short) is read as holding
   no time; the deck writes by a name beside the file and moves it, so that no such file is left
   under the file's name.
10. **The waveform viewer, the Calculator and Results > Print** know nothing of the kept points.
11. **A state that carries times, taken back to a build of before this issue**, runs without
    them and says nothing there; the times stay in the state file.
12. **A value printed with a unit letter behind an exponent** (`1.37e-09a`) is the older
    formatter's, seen where a kept value is very small; not changed here.
13. **What the entry knows of a result that kept nothing** is what the state of its run and its
    log's last line say. Where the state is not there (a saved result whose state was made at
    Save, files put there by hand, no run yet) one sentence names both cures. A log with no
    closing line reads as a run that is under way only while a run of the session's results
    file is under way in THIS xschem; else as a run that did not end, which is also what is
    said while another xschem runs in that folder. "The first of the times" is the earliest
    that the row does not put outside the run. Where the row cannot tell (a stop time that is
    no plain number) a run that ended well and kept none has its own sentence (`its run ended
    without keeping …`): no run reaches it today, because a stop time that is no plain number
    fails the run at the start of its transient (measured for a parameter of the netlist,
    written bare, in braces and in quotes: the simulator's `TSTOP is invalid`); it holds a
    state written by hand.
14. **"Every time lies outside the transient" after a run that did not finish** is told by the
    row where its stop time is a plain number, and else by the simulator's own warning, which
    is taken only where one enabled analysis of the bench names times: with two transients that
    each name times the line may be the other's, and the sentence is then the one of a run that
    failed, or was stopped, before its times (row A19d). No run reaches the simulator's line
    today, for the reason of Limit 13: a stop time that is no plain number fails the run at
    the start of its transient. Rows A19c and A19d hold it on a log of the suite's own.
15. **The sheet's question at the end of a run that a session's own door did not start** (a
    script's run; a run of another session on the results file) is asked when the event loop
    turns after the run's end, not inside it: a script that reads the sheet directly behind
    `ase::wait` reads the values of the run before until it calls `update`. Where the loop
    first turns inside the wait for the next run of that results file, nothing is asked until
    that run ends, so the values of the run before last stay on the sheet for that run. Only a
    session that holds a record of numbers it put on a sheet is asked (a kept time's record,
    the note of its results file), and a second xschem on the run directory is not reached
    (Limit 5).

## Not built

- **A field for the devices** (`infodevices`, which the fork states as
  `capability.tran-infodevices`): a second entry of names under the first, a second word on the
  line through the same hook, and a reader of device names that follows the netlist's hierarchy.
- **A Print door** (ADE-L prints the kept points as a table): a form that lists
  `ase::itimes_scan`'s variables against the kept times, beside Results > Print.
- **A device value against the listed times as a curve**: the file is a results file of one
  plot with `time` as its scale; the waveform viewer would need a door that reads it as such.

## Open

Each of these was chosen in the build and is the user's to overrule.

1. **The label**: `Operating points at times (infotimes)`. ADE-L's field is `infotimes` alone.
2. **Where the field sits**: last in the transient's form, under `Dynamic Parameter`, always in
   view (not among the advanced fields).
3. **Numbers only** (Limit 1): ADE-L takes design variables, and expressions of them, in the
   list; a designer who knows ADE-L will type one. Here the refusal names the cure. The user's to
   rule.
4. **A file of its own beside the results file**, and not a second plot inside the results file:
   the results file, the plot map and every reader of them stay as they were; the price is one
   more file per run.
5. **The fourth entry owns no bit of the mask** and turns `Operating Point info` on: ADE-L's
   entry is a result to annotate, as this is; another reading would be a fourth, independent
   layer of texts.
6. **How the time is seen**: a first row `time = 5n` in every device's block, and behind `State:`
   in the status bar. Limit 6 is what that leaves out.
7. **The question**: a list with the last kept time chosen and `OK`, `Apply`, `Cancel`; with one
   kept time nothing is asked. The entry picked while it is ticked unticks: to change the time
   without `Apply` the entry is picked twice (ADE-L asks again on a second pick).
8. **One file per run** (Limit 2), and not one per transient of the bench.
9. **The sentences after a run**: the simulator's own lines quoted behind `ase: the simulator
   says:`, then one sentence with the count and the door; how the run ended where it did not
   finish; the point's folder and not the door after a point of a campaign.
