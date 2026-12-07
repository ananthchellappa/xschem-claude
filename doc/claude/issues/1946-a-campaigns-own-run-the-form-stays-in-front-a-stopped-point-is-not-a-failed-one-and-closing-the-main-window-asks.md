# 1946 — A campaign's own run: the Campaign form stays in front, a point you stopped is stopped and not failed, and closing the main window asks

**STAMP:** `v1 claim=fixed tree=0104ce013 stamped=2026-12-07 fix=taken open=17`

Item K of the sixth round of the batch `doc/claude/left_1915_batch/`: three cards about
ASE-L's campaign runner (Simulation > `Campaign…`), answered by the user on the morning of
7 December 2026. The first two were found while the look steps of the fifth round were
rehearsed in the user's form (`/home/analog/gbs15/R5/reh/rehearsal.md`, P2 and P3); the third
is the last Limit of issue 1939. Built in a first cut, a repair pass and a closing pass after the
second reader (`/home/analog/gbs15/driver/verify6_K.md`); this file describes the last
state.
Receipt: `doc/claude/left_1915_batch/receipts/R6-K-fix.md`; probes and logs:
`/home/analog/gbs15/R6/K/`.

## Part 1. A point that `Stop` interrupts

### What a user did and saw

A campaign of four points, `Stop` pressed in the Campaign form while the second point's
simulator ran (where a hand finds the campaign nearly always). The form said `stopped after
2 of 4 — every completed point is kept`, the index file gave the interrupted point its exit
code 1, Campaign Results read `2 of 4 points ran, 1 failed.`, and the session window read
`Status: Error` on red with no sentence, also after a `Re-run Point` of another row that
ended well. A `Stop` that fell between two points gave `stopped after 1 of 4`, `0 failed`
and `Status: Ready`.

The user's answer: "A point you stopped is stopped, not failed. The interrupted point is
shown as not run (the `-` of this round), the count says how many were stopped, and the
session window does not read `Error` for a campaign you stopped yourself."

### Why

`ase::ui::camp_stop` ended the simulator of the point under way itself and told nobody.
The runner (`ase::campaign_run_points`) saw a simulator that ended with a nonzero exit
code, wrote that code into the index and counted the point as one that ran; the form
(`ase::ui::camp_step`) counted every nonzero exit as failed, and the status after the
campaign is `Error` when one point failed.

### What it does now

- **Core is asked to stop, and notes which point it interrupted** (`ase::campaign_stop`,
  called by `ase::ui::camp_stop`). The campaign under way knows which simulator is the
  running point's (`ase::campaign_live_point`, written by `ase::campaign_step` around its
  wait), so the stop ends that simulator and nothing else. A point whose simulator a stop
  ended, and that did not end well, is a STOPPED point: not run, not failed.
- **The index file** (`campaign/index.tsv`) gives the stopped point the row of a point that
  did not run (`-` for its exit code, its results file and every measurement), and names it
  in a comment line, which is how the count survives a restart. As the product writes it:
  `# stopped while it ran (shown as not run): shard-0002`. A reader of the rows sees the
  file it always saw (`#` lines are prose).
- **The Campaign form** says, beside its buttons, the three figures of the line above the
  table of Campaign Results (ran, failed, stopped): `stopped after 1 of 4 — 0 failed, 1
  stopped`, and when an earlier point had failed `stopped after 1 of 4 — 1 failed, 1
  stopped` (beside `Status: Error`). A stop that fell between two points keeps its line:
  `stopped after 1 of 4 — every completed point is kept`.
- **Campaign Results** shows the row as `-` from the exit code on (so the point is no value
  for Scatter and Histogram, like every point that did not run) and counts it in the line
  above the table: `The run written 2026-12-07 09:22:38: 1 of 4 points ran, 0 failed, 1
  stopped while it ran (shown as -).` A run with no stopped point reads as before.
- **The session window** reads `Status: Ready` on green after a campaign that was stopped
  with no failed point, also after the user's next `Re-run Point`. A point that FAILED
  before the stop still counts as failed, and the window then reads `Status: Error`.
- **The Command window** is told once, as a note: `ase: the campaign was stopped: 1 of its
  4 points ran, and shard-0002 was stopped while it ran: that point is shown as not run
  (-), not as failed`. The stopped point's own line, one above it, reads `ase: simulation
  stopped, log: …/shard-0002/…_ase.log` (it read `simulation finished (exit 1)`), and no
  "first error line" is quoted for it.
- **The stopped point's log** closes `=== stopped after 1.40 s ===` (it closed `=== exit 1
  after 1.40 s ===`: the exit code of a simulator that was ended says nothing). The two
  readers of that footer, `ase::run_failed` and `ase::saved_log_exit`, ask for `=== exit N
  after T s ===` and answer nothing for a stopped point: no evidence that it failed.
- **`Re-run Point`** of the stopped point runs it: its row then has its exit code and
  results and it is no longer named as stopped. `Re-run Point` of another point leaves it
  named.
- **A point that is being run again can be stopped too** (by the box of Part 3, and by a
  script): it then reads as every stopped point does. Its row says `-` (the results it
  held went when the run started, as for every run), it is named in the index's comment
  line, its log closes `=== stopped after … s ===`, and the Command window says `ase:
  shard-0001 was stopped while it ran again: that point is shown as not run (-), not as
  failed`. The session window then reads what it reads after the form's own `Stop` of a
  campaign: `Status: Ready` on green, or `Status: Error` when a point of the campaign
  failed, and no line. The form's `Stop` button is greyed while a point is run again
  (measured), so the box is a hand's one way to stop it.
- **A script** whose campaign has no form stops it with `ase::campaign_stop` (optionally
  the session's key; a second argument 0 lets the running point end by itself and stops
  the campaign after it). `ase::campaign_run` then answers `status stopped` with the key
  `stopped` holding the names of the interrupted points; `ase::campaign_rerun` answers
  `status stopped` for a point run again that was stopped.

## Part 2. The Campaign form while its campaign runs

### What a user did and saw

`Run Campaign` brought the schematic window to the front. With the user's window positions
on a 1920x1080 screen (schematic window `1307x1040+844+183`, Campaign form `943x664+975+0`)
the form then lay behind the schematic window while the campaign ran: `Stop`, `Results…`
and the progress text could not be seen or clicked until Simulation > `Campaign…` was
picked again.

The user's answer: "The form stays in front while its campaign runs. A campaign started
from the form leaves the form above the windows the run raises, so `Stop` and the progress
stay in reach."

### Why

`ase::ui::camp_run` routes to the design as `Netlist and Run` does (`ase::ui::route_design`),
and when another window was the current one that brings the design's window forward and
gives it the keyboard. Nothing put the form back above it.

### What it does now

- **The form is raised again after the windows its run raised** (`ase::ui::camp_front`,
  called by `ase::ui::camp_run` once the campaign is under way). Measured in the user's
  form at 1920x1080: while the second point ran the windows were, lowest first, `.ciw
  .libmgr .x1 .ase4 . .ase4.camp` (the schematic window above the session window, the form
  above the schematic window), and no button of the form was covered.
- **A refusal said while the form's campaign runs**: every sentence a session window says
  goes through `ase::ui::door_refused`, which now puts the forms whose campaign runs back
  in front when the door that spoke has returned (`ase::ui::camp_front_later`; a door may
  bring the Command window forward after its sentence), so the `Stop` the sentence names
  can be pressed. **But never over the sentence**: where the form, in front, would lie
  over the line over the status bar of the session window that spoke
  (`ase::ui::camp_front_covers`), the windows stay as the door left them. That is the case
  with the user's window positions at 1920x1080 and at 1366x768. Measured there, Simulation
  > `Netlist and Run` picked from the session window's menu during a campaign: the sentence
  `ase: a campaign of this session is running, so Netlist and Run starts nothing now: wait
  for it to end, or press Stop in Simulation > Campaign…, then press Netlist and Run again`
  in view on two text lines, the form behind the session window, and the form's `Stop`
  still in view beside it.
- **It is a plain raise.** The keyboard stays where it was (the form does not take it), a
  form that was minimized stays so, and at no other time is the form raised: a window the
  user brings over the form by hand stays over it, also when the next point starts.
- **A box that asks stays above the form** (a box that holds the pointer, and the box of
  Part 3).

## Part 3. Closing xschem while a campaign runs

### What a user did and saw

The main window's close button, pressed while a campaign ran: xschem ended at once, and the
campaign with it. No question was asked.

The user's answer: "Ask before closing while a campaign runs. A box that says a campaign is
running, with the choice to let it finish."

### What it does now

- **The main window's close button and File > `Quit Xschem` ask first** while a campaign,
  or a point being run again, is under way (`campaign_close_ask` in `src/xschem.tcl`, the
  box of `ase::ui::campquit_ask`). The box is titled `A campaign is running` and says `A
  campaign is running.`, or `A point of a campaign is being run again.`, then what each
  button does. It names no point number: it is written once and the campaign goes on
  behind it.
  - `Let it finish`: nothing is closed and the campaign goes on. Nothing closes later by
    itself: the box says so, and the close is pressed again when the campaign has ended.
  - `Stop it and close`: the campaign, or the point being run again, is stopped first, as
    `Stop` stops it (the point that is running is ended and reads as not run, the points
    that have ended keep their results). The close then WAITS until what was stopped has
    ended and its index is written, with the stopped point named
    (`ase::ui::campquit_close_when_ended`; a simulator that does not end is waited for
    eight seconds; at that bound the index file is told at once what the runner would
    have written, the stopped point's row `-` and its name: `ase::campaign_stop_note`),
    and goes on as it does at any other time, with its questions about
    unsaved edits and unsaved sessions. With an unsaved edit on the sheet the editor's own
    question comes (`UNSAVED data: want to exit?`); `Cancel` there keeps xschem and the
    edit, and the campaign stays stopped.
- **The box is not modal.** A box that waits for its answer in a loop of its own would hold
  the campaign at the point under way until it was answered; this one is a window with two
  buttons, and the campaign runs on behind it. Escape, Return and the box's own close
  button are `Let it finish`. A box left unanswered goes when the campaign of a form ends.
- **`xschem exit` typed or run by a script is not held**, with or without `force`: every
  test and every script that ends xschem that way ends as before.

## Rows

`tests/headless/test_ase_campaign_stop_and_front_1946.tcl`, registered on both arms. Rows S,
I and Q need no window: a script's stop while a point runs, twice, between two points, at
the last point, after a point that failed, a stop that lets the point end; the index file
read from disk; `Re-run Point` after the stop; an index file written before; the close
with nothing under way. Rows W, F and B need a display: the form's `Stop` and what the
form, the session window and Campaign Results then say, also after the user's next
`Re-run Point`; the form's width; the stacking of the form and the schematic window when
the press is made with another window current, after the user brings the schematic window
over the form, after a refusal, and after a refusal whose sentence the form would cover;
the box at the main window's close and at File > Quit,
its buttons on the screen, each answer. The repair pass added: the stopped point's log
footer and the Command window's line (S6, S3b), a point run again and stopped (S7), the
form's three figures (S8, W2), the box's words (Q2), the Scatter and the Histogram with a
stopped point (W1d), the form's `Stop` during `Re-run Point` (W3), and `Stop it and close`
by the main window's own close script with an unsaved edit on the sheet, during a
campaign and during `Re-run Point`, and `Let it finish` followed by the close button after
the campaign's end (B5, B6, B7). The closing pass added: the index written at once after
a stop, before the runner is back (S9), the session window after a stopped point run
again (B6b, B6c), and the close that does not wait (B8). Row W2 of `test_ase_campaign_while_running_1939.tcl` read
the form's old line after a `Stop` during a point and now reads the new one.

## Limits

- **Ctrl-q during a campaign does nothing and says nothing**, as before: keys on the sheet
  are not served while a point is waited for (measured in the user's form; Open 10).
  File > `Quit Xschem` and the close button ask.
- **A window manager's kill** (the X connection cut) cannot ask: xschem ends. Not measured
  here; the index file is written before each point starts, with `-` for that point.
- **File > `Close schematic` on the bench** during a campaign is not asked: the bench's tab
  closes at once and the campaign runs on to its end (the second reader's measurement in
  the user's form, `/home/analog/gbs15/R6/Kv/logs/nA.txt`; Open 9). Ctrl-w is the same
  command.
- **The tabbed interface** is on in the user's form, and that is what was measured there.
  With it off (not reachable in the user's form: View > `Tabbed interface` is greyed) the
  box runs the close script again with the answer given; rows B run whichever script the
  suite's session has.
- **Closing a second schematic window** while a campaign runs in the first is not asked and
  was not measured, before or after.
- **A simulator is left running** when xschem ends during a point by a road that does not
  ask (`xschem exit … force`, a kill): older (Open 11).
- **`Let it finish` does not close afterwards.** The box says so.
- **A box left unanswered while a campaign a script started ends** stays up; its `Stop it
  and close` then stops nothing and closes.
- **The form is raised where the product raises a window.** A window another program or
  the window manager brings forward by itself is not answered.
- **On an X server that ignores a plain raise** (issue 0054 records WSLg's own) the form
  stays where it was; a raise that works there takes the keyboard, which this one must
  not. The user's Windows X server needs a look of its own.

## Open (the user's to decide)

1. `Let it finish` leaves xschem open. The alternative: close by itself when the campaign
   has ended (the close would then ask its questions about unsaved edits at a moment the
   user did not choose).
2. The box asks at the main window's close button also when another tab or schematic
   window is open, where the close would not end xschem; `Stop it and close` then stops the
   campaign to close one tab. The alternative: ask only when the close ends xschem.
3. The form's line after a stop over a running point gives the three figures (`stopped
   after 1 of 4 — 0 failed, 1 stopped`) and no longer says `every completed point is
   kept`: a longer sentence made the form wider under the user's hand. The alternative:
   both, on two lines.
4. After a refusal said during the form's campaign the form is put back in front only
   where it does not cover the sentence; with the user's window positions it would, so
   there nothing is raised and the sentence stays in view. The alternative: the form always
   comes forward (`Stop` in reach at once, the sentence partly behind the form; it is in
   the Command window too).
5. The index file names a stopped point in a comment line. The alternative: a word of its
   own in the exit column (a reader of the rows would then meet a value that is neither a
   number nor `-`).
6. The stopped point's log closes `=== stopped after … s ===` with no exit code. The
   alternative: the word and the exit code. A single run stopped with Simulation > `Stop`
   still closes `=== exit 1 …` (older; after a restart its log reads as a failed run's).
7. `Stop` of a campaign started by a script has no button: `ase::campaign_stop` is its
   only door.
8. The only hand's way to stop a point that is being run again (`Re-run Point`) is the box
   at the close, which then closes xschem: the form's `Stop` is greyed there (the same on
   the code before, where such a point could not be stopped at all). The alternative:
   `Stop` live during `Re-run Point`, and named in the refusals said meanwhile. Not built.
9. File > `Close schematic` on the bench during a campaign closes it with no question and
   the campaign runs on. The alternative: the same box there. Not built.
10. Ctrl-q during a campaign does and says nothing (older: keys on the sheet are not
    served during a point, the same cause as the run key's silence the user chose to
    leave). The alternative: the same box. Not built.
11. A simulator is left running when xschem ends during a point by a road that does not
    ask (`xschem exit … force` from a script, a kill): older. The alternative: end it when
    xschem ends. Not built.
12. Simulation > `Stop` of the session window's menu during a campaign says `ase: no
    simulation running for this session` and stops nothing (older). The alternative: it
    stops the campaign, or says where its `Stop` is. Not built.
13. The main window's close button ends xschem with an unsaved ASE-L session and no `Save
    State?` question; File > `Quit Xschem` asks it (older). Not built.
14. After a FAILED point is run again and ends well, the session window still reads
    `Status: Error` on red with no sentence, while Campaign Results reads `0 failed`:
    `Re-run Point` does not write the status word when it ends well (the second reader's
    measurement; not run on the code before). The alternative: the status follows the
    index after every `Re-run Point`. Not built.
15. A single run the user stops with Simulation > `Stop` reads `Status: Error` on red and
    the Command window quotes a "first error line" of the ended simulator (the same on the
    code before; Open 6 is its log's footer). The alternative: a stopped run reads stopped,
    as a campaign's point now does. Not built.
16. `Re-run Point` in a session that has not run the campaign itself (the index is an
    earlier session's) says `ase: campaign has no point 1`: it counts from 0 and names no
    cure (the same on the code before). Not built.
17. `Re-run Point` pressed as a session's first run brings the schematic window over
    Campaign Results, covering its line and its buttons with the user's window positions
    at 1920x1080 (the same on the code before). The Campaign form is held in front during
    a campaign; Campaign Results during `Re-run Point` is not. Not built.
