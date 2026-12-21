# 2370 — A row reads where the keyboard is through one bounded wait (tests alone: a shared helper, its own suite, a first batch of suites, a survey of the rest)

**STAMP:** `v1 claim=partial tree=ad64bbb83 stamped=2026-12-21 fix=partial open=5`

This issue changes tests alone. No file of `src/` changes, and nothing a designer sees.

## What went wrong

On a loaded machine the window manager hands the keyboard over late. After a top-level
is made, mapped, raised or closed, after a box is answered or a grab is let go, the
keyboard is for a moment in no window of xschem, or still in the window it comes from. A
row that reads `[focus]` (or `focus -displayof`) straight after an `update` reads that
moment and is red, although the program is right.

In the night of 20 to 21 December 2026 this made whole regressions red in three suites,
in two trees. Each suite was repaired by itself, with a proc of its own:

| suite | the row that was red | its own repair |
|---|---|---|
| `test_replay_door_asks_once_over_unsaved_work_2240` | `C1` (the keyboard read in the drawing window where the Command window's line was expected), `W1` (one line more in the Command window, `window 1 activated: CIW`) | `kbd_now <widget>`; `pane` leaves the activation line out |
| `test_check_and_save` | `CS19` (the keyboard read in no window right after the report had closed) | `kbd_settles <widget>` |
| `test_a_replay_goes_on_where_its_session_went_on_2358` | a real key sent to a box that Tk said had the keyboard and the X server did not yet | `answer_again`, `box_kbd` |

All three do the same thing: given the widget a row EXPECTS, wait for it, bounded; what
the row then compares is where the keyboard IS at the end of the wait. A keyboard that
stays elsewhere is read as elsewhere and the row is red, as before.

## What is built

**One helper for every suite**, in `tests/headless/scratch.tcl`:

```
test_keyboard_where <widget> ?bound_ms?
```

- It waits until the keyboard is in `<widget>`, `bound_ms` at most (4000 when not
  given), and answers where the keyboard is at the end: `<widget>`, another widget, or
  the empty string when no window of this xschem has it.
- With the keyboard already there it answers at once and does not enter the event loop.
- It never gives the keyboard and never raises a window. A row that wants the keyboard
  somewhere says `focus -force` itself, before the reading.
- It waits in the event loop on a timer of its own (none is left when it returns), so
  the product's timers and the suite watchdog of `scratch.tcl` run meanwhile.
- With no display (`--nogui`: `focus` is no command there) it answers the empty string
  at once, without an error.
- The widget must be named: an empty name raises an error.
- A wait of a second or more is said in one line of the suite's output, `note:
  test_keyboard_where waited <n> ms for the keyboard in <widget> (it is in <where>)`, so
  that a slow hand-over shows without a red. No verdict rule reads that line
  (`banner_complete` and `banner_died` of `tests/banner_rule.tcl`, the `RESULT`, `OVERALL`,
  `FAIL`, `FATAL` and `skip:` shapes of `tests/headless/run_suites.sh`, `summarize_all` of
  `tests/run_regression.tcl`).

**A second way to wait, for the moment after the product moved the keyboard**, beside
it:

```
test_keyboard_first <widget> ?bound_ms? ?from?
```

- For a row that reads where the PRODUCT gives the keyboard: back after a window has
  gone (a box answered, a small window closed), on to a window that has come (a form
  with its field, a box with its button, a new window's canvas), or to a canvas the
  pointer came back onto. A keyboard that goes somewhere else first must stay red
  there, because a key typed meanwhile lands there.
- It waits, bounded as above, only while NO window of this xschem has the keyboard, and
  answers the FIRST widget it reads, right or wrong, at once. `<widget>` is what the row
  expects and what the `note:` line names; it is not waited for.
- `from` is the widget the keyboard was in before the product's action, for a moment
  where no window has gone: until a window that comes is on the screen the keyboard
  still reads in the widget it comes from. With it the helper waits through that widget
  as it waits through "no window": a keyboard that is late and still reads there is
  waited for, one that lands in a third widget is answered at once, one that never
  leaves is answered at the bound. Without it nothing changes.
- Everything else is as for the first: it never gives the keyboard, it answers the
  empty string at once with no display, an empty name is an error.

**Its own suite**, `tests/headless/test_keyboard_where_2370.tcl`, registered in both
lists of `tests/run_regression.tcl` (rows below).

**A first batch of eleven suites** reads its rows of this kind through the helper
(the table under "The first batch"). In each the row's name, its expected value and
the number of checks are as they were.

**One paragraph for a test writer** in `doc/claude/TEST_LESSONS.md`, section 3.

## What the helper is not for

1. **A row that says the keyboard did not move, is not in a widget, is in no window, or
   that compares a reading before with a reading after.** A wait for one widget lets a
   keyboard pass that went away and came back within the bound. Rows `K7` and `K9` of
   `test_replayed_quit_box_takes_keyboard_2227` keep that detour red with a wait of
   their own that lets only the empty reading pass; they are left as they are, and
   `test_keyboard_first` is that wait for every suite. For a before-against-after
   row the helper fits the FIRST reading alone, with the widget the row's own
   `focus -force` named: the comparison then starts from a settled keyboard and nothing
   that moves later is hidden. This change did that only where the row itself compares
   that first reading with one widget.
2. **A row that compares every line the Command window gained since a mark, its last
   line, or a count of its lines.** A late hand-over writes `window <n> activated:
   <name>` there (`notify_window_active`, `src/ciw.tcl`), and no wait for a widget keeps
   that line out. Such a row leaves the line out by its own pattern, as `pane` does in
   the suite of issue 2240, or counts the sentence it is about.

## The survey (a measurement of 21 December 2026, on the tree this change was made on; not a standing figure)

`/usr/bin/grep -n -E '\[focus( -displayof [^]]*| -lastfor [^]]*)?\]' tests/headless/test_*.tcl`
named 478 lines in 134 suites on that day. Each line was read with the lines around it
and put in one class:

| class | what the line is | lines | suites |
|---|---|---|---|
| A | read at once after a hand-over (a top-level made, raised or closed, a box answered, `focus -force` into another top-level) and compared with ONE widget: the helper's lines | 20 | 12 |
| Aw | the same, but the suite already waits, bounded, for that widget before it reads (a loop of its own, `t_until`) | 44 | 21 |
| B | not moved, not in a widget, in no window, before against after, or two widgets allowed | 92 | 34 |
| C | inside a helper that answers a box or presses a key (it gives or waits for the keyboard, then sends the key), a reader used by such helpers or by a diagnostic alone, or the suite's own subject or control | 267 | 101 |
| N | no reading of a hand-over: a comment, a message's text, a literal in a text check, `focus -lastfor` (Tk's own note of a top-level), a move inside a form that holds the keyboard (Tab, a button's `invoke`) | 55 | 21 |

The lines of class A are in the eleven suites of the first batch and were moved, but
for the rows `E` and `E6` of `test_rdw_keys_1245` (they read the keyboard at once after
their own `focus -force` into the pane), which wait.
The classes Aw, B, C and N were left, with the exceptions named under "The first
batch". Four suites were classified from the lines' own text and a few looks, not line
by line with what stands around each: `test_rdw_keys_1245`, `test_wave_viewer`,
`test_fullscreen_own_window_2345` and `test_fullscreen_step_leaves_no_guard_2351`
(their subject is where the keyboard lands; their readings after a fixed pause are
counted in class C).

The same moment by another road (class D; none was changed): rows over the Command
window's lines. `/usr/bin/grep -n -E '\.ciw\.l\.t get' tests/headless/test_*.tcl` named
78 lines in 47 suites that day. Most search a sentence or keep lines by a pattern, and a
late activation line cannot fall into those. Read as exposed, because they take the
last line, a count of lines, the line under a typed line, or compare the text before
with the text after:

- `test_ase_run_entries_write_run_line_2194` (the last line with text; the last four lines);
- `test_ase_run_key_refused_keyboard_2068` (the count of lines grows; the last line);
- `test_execute_tcl_dialog_one_press_at_a_time_2267` (the last line);
- `test_run_key_log_line_2125` (the last line with text);
- `test_setprop_not_taken_said_2062` (the line right under the typed line);
- `test_ciw_autocomplete` (the text grew: a late line makes it pass, not fail);
- `test_unworked_text_said_1972` (a count of lines used as a place to read from);
- `test_one_level_netlist_says_it_2094` (every line since a mark is handed to its rows; the rows were not read one by one).

A second road was not classified at all: suites that stand in for `ciw_echo` or trace
it and compare everything it was told
(`/usr/bin/grep -l -E 'proc (::)?ciw_echo|rename (::)?ciw_echo|trace add execution (::)?ciw_echo' tests/headless/test_*.tcl`,
156 suites that day).

## The first batch

Chosen in this order: suites of the session log, the replay and the forms; then suites
that make or close a top-level and read the keyboard in the next line; then the other
suites that hold a line of class A.

| suite | rows | what reads through the helper now |
|---|---|---|
| `test_replay_chooser_lists_session_logs_2196` | `T4` | the keyboard before the box (the row's own `focus -force` into the Library Manager's list); after the box has gone, by the second way |
| `test_replayed_quit_box_takes_keyboard_2227` | `K7` | the keyboard before the box alone; after the box the row keeps its own wait |
| `test_close_quit_say_form_up_2265` | `C8-2265` | the keyboard on the sheet before Ctrl-w is pressed |
| `test_multi_window` | `MWf` | the new window's canvas, right after the window is made, by the second way |
| `test_ase_saved_results_1705` | `SVR41` | the Save As field, right after the form is opened, by the second way, waited through the widget the keyboard was in before |
| `test_wave_overlay_latest_1780` | `OV25` (the third) | the plot, right after the small window is closed by a key, by the second way; with the viewer's window gone the row is red by itself |
| `test_ase_dialogs` | `G8c` (focus rests on Cancel) | the box's Cancel button, right after the box came, by the second way, waited through the widget the keyboard was in before the box was asked for |
| `test_ase_status_bar_says_it_1948` | `F3` | the form's field before the refusal (the first reading; the second stays) |
| `test_calc_refusal_ciw` | `R0f0` | the Calculator's buffer before the probe (the first reading; `R0f` stays) |
| `test_close_other_window_1720` | `Y6.f`, `Y7.f`, `Y8`, `F1` | the second window's canvas before the keys; the main canvas after the pointer came back (`F1`), by the second way, waited through the canvas the keyboard was in before |
| `test_ctrl_w_asks_while_bench_runs_2200` | `S2200-K1`, `S2200-K2` | the entry and the box's button before the run ends; the sheet after the box took itself down, by the second way |

Seven of these lines read a hand-over the PRODUCT makes (`T4` after the box, `SVR41`,
`OV25`, `G8c`, `F1`, `S2200-K1` after the box, `MWf`); the others read the row's own
`focus -force`. All seven read by the second way. Each was run with a detour made at
run time: the product's own call that gives the keyboard was sent to another widget,
and the keyboard given to the right one 600 ms later (1500 ms for `S2200-K1`, whose
reading follows a pause of the row's own). Where the product gives the keyboard by two
calls the detour held both (under "Limits"). Under it each of the seven rows is red as
it stood before this issue and red by the second way. With every reading of the
keyboard answering "no window" for 700 ms from the row's reading on, all seven are
green. For `SVR41`, `G8c` and `F1`, where no window has gone, a third run held the
hand-over the other way: for 700 ms from the row's reading on every reading answered
the widget the keyboard was in before the product's action. Without the third argument
the three rows are red under it, with it green.

Where a row's list holds other live readings (the current window, the window in front)
the keyboard is read first, into a variable, so that those are read after the wait as
they were read after the `update`.

## Limits

- **A keyboard that goes elsewhere and comes back within the bound passes the first
  way.** The readings at once saw such a detour only when it was still under way at the
  reading; `test_keyboard_where` never sees it. `test_keyboard_first` sees it when the
  keyboard is in the other widget at the reading; a detour that is over before the row
  reads is seen by neither, as it was not seen before.
- **A place the keyboard reaches by two calls of the product is seen late only with
  both held.** The engine calls twice for a new window's canvas (`MWf` of
  `test_multi_window`), and `ase::ui::runquit_follow` gives the sheet the keyboard
  before the box is taken down and once more at idle (`S2200-K1` of
  `test_ctrl_w_asks_while_bench_runs_2200`). A detour of the first call alone leaves
  both rows green, as they stood before this issue and by either way of the helper: the
  second call puts the keyboard right before the row reads. For `S2200-K1` that holds
  with a detour of 1500 ms too, longer than the row's own pause before its reading, so
  the pause is not what hides it. With both calls held (600 ms for `MWf`, 1500 ms for
  `S2200-K1`) both rows are red as they stood before this issue, green by
  `test_keyboard_where`, which waits the detour out, and red by `test_keyboard_first`.
  That is why both read by the second way.
- **Without its third argument the second way waits through nothing but "no window".**
  Where a window comes, a late hand-over can leave the keyboard reading in the widget it
  comes from; the rows `SVR41`, `G8c` and `F1` name that widget and are waited through
  it. `MWf` and the rows after a window has gone name none: a hand-over that is late
  with the keyboard still read in another widget of xschem is red there, as it was
  before this issue.
- **What is run inside the wait can hold it longer than its bound**: a handler that
  waits itself (a box that stands, a `vwait` of the product) is waited out first, and
  one that never returns is ended by the suite watchdog alone.
- **A row that is red by `test_keyboard_where` waits out the bound first** (four seconds
  for each reading, unless the row gives another bound). By `test_keyboard_first` a row
  that is red on a wrong widget is answered at once (row `S3`); the bound is waited out
  only while no window of xschem has the keyboard, or, with the third argument, while
  the keyboard never leaves the widget named.
- **The helper runs the event loop while it waits**, so timers of the product run
  before the row reads its other values. That is why the keyboard is read first.
- **A hand-over later than the bound is still red.** The bound is not a measurement of
  this machine under load; no load was made to find one.
- **Two rows of the first batch do not turn red when the product stops giving the
  keyboard**, with or without the helper, because something else gives it: the third
  `OV25` of `test_wave_overlay_latest_1780` (with `wviewer::notice_close` no longer
  giving the keyboard back, the window manager and Tk's own note of the top-level
  still put it in the plot) and `MWf` of `test_multi_window` (the pointer of the test
  display lies in the new window, and the engine gives the canvas the keyboard when the
  pointer enters). Both rows hold a place the keyboard reaches by two roads; neither
  road alone is fenced by them.
- The three earlier repairs keep their own procs (`kbd_now`, `kbd_settles`,
  `answer_again` with `box_kbd`): `kbd_now` with no widget waits while no window of
  xschem has the keyboard, which is what `test_keyboard_first` does for every suite
  now, and `box_kbd` belongs to a helper that presses a key. None was moved here.

## Rows

`tests/headless/test_keyboard_where_2370.tcl` (three arms; a row that cannot run on an
arm prints `skip:`):

| row | what it holds | red on |
|---|---|---|
| `K0` | without a display: the empty string, at once, no error (the arm without a display alone) | a helper without its answer for no display |
| `K1` | the keyboard already there: the widget, at once, the event loop not entered | — |
| `K2` | the keyboard given by a timer of the row a while after the helper was asked: waited for, read at the widget, and answered soon after it has come | a helper that answers the expected widget; one that forces the keyboard; one that reads at once; one that waits out its bound on one timer |
| `K3` | the keyboard never comes: the widget that has it, when the bound is over | a helper that answers the expected widget; one with no bound; one that forces; one that reads at once |
| `K4` | the keyboard with another program at the end: the empty string | the same four |
| `K5` | a wait that failed made no call but the question, and the windows' order and the keyboard's place are as before | a helper that answers the expected widget; one with no bound; one that forces |
| `K6` | a wait that failed made timers of the helper's and left none; the suite watchdog still waits | a helper that answers the expected widget; one that forces; one that reads at once |
| `K7` | an empty name is an error | — |
| `K8` | the bound when none is given | — |
| `K9` | a wait of a second or more is said in one line `note:` with the widget and the time; a shorter wait says nothing | a helper that says nothing; one that says every wait; one that answers the expected widget; one that forces; one that reads at once |
| `S0` | the second way without a display: the empty string, at once, no error (the arm without a display alone) | a helper without its answer for no display |
| `S1` | the second way (the reading after the product moved the keyboard) with the keyboard already in the widget: at once, the event loop not entered | — |
| `S2` | the second way, in no window and then in the widget: answered soon after the keyboard has come, and the long wait said in one line | a helper that waits out its bound on one timer; one that says nothing; one that answers the expected widget; one that forces; one that reads at once |
| `S3` | the second way, in no window and then in a WRONG widget: that widget is the answer, given before the keyboard goes on to the widget expected | a second way that waits on through a wrong widget; a helper that waits out its bound on one timer; one that answers the expected widget; one that forces; one that reads at once |
| `S4` | the second way, in no window to the bound: the empty string | a helper that answers the expected widget; one with no bound; one that forces; one that reads at once |
| `S5` | that wait made no call but the question, and the windows' order and the keyboard's place are as before | a helper that answers the expected widget; one with no bound; one that forces |
| `S6` | the second way asked while ANOTHER widget of xschem has the keyboard, no third argument: that widget, at once, the event loop not entered, the bound not waited out | a second way that waits while the keyboard is still where it was when asked; one that waits on through a wrong widget |
| `S7` | the second way refuses an empty name and has the same bound | — |
| `S8` | the third argument, the keyboard still in the widget it comes from and then in the widget expected: waited for, and answered soon after it has come | a second way that leaves the third argument out; one that reads at once; one that waits out its bound on one timer |
| `S9` | the third argument, still there and then in a WRONG widget: that widget is the answer, given before the keyboard goes on to the widget expected | a second way that leaves the third argument out; one that waits on through a wrong widget; one that reads at once; one that waits out its bound on one timer |
| `S10` | the third argument, the keyboard never leaves the widget it comes from: that widget, when the bound is over | a second way that leaves the third argument out; one with no bound; one that reads at once |
| `S11` | the third argument with the keyboard already in the widget expected: at once, the event loop not entered | — |
| `H1` | the test home and the X pointer as the suite found them | — |

The late hand-over is made by a timer inside the row, and "no window of this xschem" by
a second program of the row's own that takes the keyboard. No row loads the machine.
The last column is what was seen on the arm with a display, each changed helper run by
itself; without a display `K0`, `S0`, `K7`, `K8`, `S7` and `H1` run.

## Open

1. **The lines of class B.** What would make each kind safe: for a
   before-against-after row, the keyboard settled through the helper before the FIRST
   reading, with the widget the row's own `focus -force` named (the second reading as
   it is); for "in no window" and "not in this widget", a wait of the row's own that
   lets only the reading it does not expect pass, as rows `K7` and `K9` of the suite of
   issue 2227 do. None of these was changed but the first readings named above.
2. **The lines of class Aw** wait in loops of their own. Each could read through the
   helper as a pure replacement; none needs it.
3. **The rows over the Command window's lines** (class D above): the suites read as
   exposed, and the road that was not classified.
4. **The suites classified from their lines alone** (the survey's last paragraph): a
   later change reads them line by line; the rows `E` and `E6` of `test_rdw_keys_1245`
   wait for it.
5. **The three earlier repairs keep their own procs.** Moving `kbd_settles` of
   `test_check_and_save` to the helper would be a pure replacement; it was not done
   here.
