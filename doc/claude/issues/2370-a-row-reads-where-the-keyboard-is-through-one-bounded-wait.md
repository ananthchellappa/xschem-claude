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

**A second batch** (the table under "The second batch"): the four suites that take the
Command window's last line, or count its lines, leave the activation line out; two rows
of `test_rdw_keys_1245` and the first readings of before-against-after rows read
through `test_keyboard_where`. Row names, expected values and numbers of checks are as
they were there too.

**A third batch** (under "The third batch"): the helpers of the viewer suites that
press a real key and answer whether the canvas had the keyboard read it through
`test_keyboard_where`; three rows of the earlier batches read more firmly; one row more
in the helper's suite.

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
   that moves later is hidden. The first batch did that only where the row itself
   compares that first reading with one widget; the second batch did it for the rows
   whose first reading follows straight on the row's own `focus -force` and `update`.
   Without it such a row fails two ways under a late hand-over: red on a product that
   is right when the keyboard comes between its two readings, and green on a product
   that is wrong when both readings come before it ("no window" against "no window").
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

The lines of class A are in the eleven suites of the first batch and in
`test_rdw_keys_1245` (its rows `E1` and `E6`, in the second batch), and were moved.
The classes Aw, C and N were left; of class B the first readings named under "The second
batch" were moved, and the readings named under "The first batch". Four suites were
classified from the lines' own text and a few looks, not line by line with what stands
around each: `test_rdw_keys_1245`, `test_wave_viewer`,
`test_fullscreen_own_window_2345` and `test_fullscreen_step_leaves_no_guard_2351`
(their subject is where the keyboard lands; their readings after a fixed pause are
counted in class C). Of class C the key helpers named under "The third batch" were
moved.

The same moment by another road (class D; the first four suites of the list below were
cured in the second batch): rows over the Command window's lines.
`/usr/bin/grep -n -E '\.ciw\.l\.t get' tests/headless/test_*.tcl` named 78 lines in 47
suites that day. Most search a sentence or keep lines by a pattern, and a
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
| `test_ase_dialogs` | `G8c` (focus rests on Cancel) | the box's Cancel button, right after the box came, by the second way, waited through the widget the keyboard was in before the box was asked for (the form's field, itself read through the first way) |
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

## The second batch

| suite | rows | what reads differently now |
|---|---|---|
| `test_run_key_log_line_2125` | `L2`, `R3` | `t_ciw_last`, the Command window's last line with text, leaves the activation line out |
| `test_ase_run_entries_write_run_line_2194` | `WA2194-L2`, `WA2194-L5c`, `WA2194-L13` | `t_ciw_last`, and the last four lines `WA2194-L13` takes, over a reader `t_ciw_own` that leaves the activation line out |
| `test_execute_tcl_dialog_one_press_at_a_time_2267` | `C1` to `C3`, `N1`, `N3`, `P1` to `P3` | `ciw_last` leaves the activation line out |
| `test_ase_run_key_refused_keyboard_2068` | `J5`, `J7`, `J8` | `t_ciw_lines`, the count the rows wait on, and `t_ciw_last`, over a reader `t_ciw_own` that leaves the activation line out (`J7` and `J8` read the lines after a line of their own: "The third batch") |
| `test_rdw_keys_1245` | `E1`, `E6` | the text pane, right after the row's own `focus -force` into it |
| `test_ase_saved_results_1705` | `SVR41`, `SVR50` | the reading before the form is opened (`SVR41` compares it with "some window" and names it as the widget the keyboard comes from); the first of the two readings of `SVR50` |
| `test_calc_pick` | `PG27` | the Calculator's buffer, right after the row's own `focus -force` into it |
| `test_start_offer_not_given_up_2290` | `S2290-B11` | the list of the row's own window, before the box is asked for |
| `test_ase_campaign_stop_and_front_1946` | `F1` | the first of the row's two readings |
| `test_ase_campaign_stop_entries_1965` | `D7`, `D12` | the same |
| `test_ase_campres_other_window_after_campaign_2088` | `W2088-P7`, `W2088-P8`, `W2088-P11` | the same; the keyboard is read before the windows' order and the window's place |
| `test_ase_core` | `RG6` | the same |
| `test_wave_subwindows` | `SWA7` | the same |

Every line of this batch follows the row's own `focus -force` and `update` and reads by
the first way, `test_keyboard_where`, with the widget that `focus -force` named. None
reads a hand-over of the product's. A row that reads twice keeps its second reading as
it was.

How each was seen red on the text before, with no load made:

- **The four suites over the Command window** ran with the product's own proc writing
  the activation line at the row's reading (`notify_window_active`, with a window name
  of the probe's). Each was red before in the rows named and is green now, but for two
  rows that were green before too: `J5` counted that line into the number it waits on
  and was green by it, and `WA2194-L13` searches its sentence in the last four lines,
  where one line more did not push it out. Both read through the same readers now.
  With the sentence of the refusal changed in the product at run time, `J7` and `J8`
  are red in the new text.
- **A reading compared with one widget** (`E1`, `E6`, `SVR41`, `PG27`, `S2290-B11`)
  ran with every reading of the keyboard answering "no window" for 700 ms from the
  row's reading on: red before, green now.
- **The first of two readings that a row compares** (`F1`, `D7`, `D12`, `W2088-P7`,
  `W2088-P8`, `W2088-P11`, `RG6`, `SVR50`, `SWA7`) is not seen red that way: both
  readings fall into the 700 ms, the row compares "no window" with "no window" and is
  green before and now. A row that is green there holds nothing: with
  `ase::ui::camp_front` changed at run time to take the keyboard, `F1` stayed green
  in the old text under that window and is red in the new. These rows ran with the
  FIRST reading alone answered "no window", a hand-over that comes between the row's
  two readings: each is red before and green now.

Not moved, and why:

- The other readings of class B that stand alone after the product's action and say
  "the keyboard is still where it was" or "is not in this widget"
  (`test_ase_run_key_minimized_ciw_2013`, `test_ase_run_says_no_netlist_1984`,
  `test_form_stays_above_2272`, `test_info_window_keeps_keyboard_in_sheet_2340`,
  `test_run_from_session_keeps_windows_2122`, `test_plot_join_keeps_keyboard_2336`,
  `test_noise_other_doors_2148`, `test_ase_viewer_keys_2220`,
  `test_wave_selected_to_schematic_2335`, `test_wave_close_tab_asks_2306`,
  `test_yes_writes_named_device_2281`, `test_level_file_of_another_session_1999`,
  `test_limits_line_in_form_2167`, `test_rdw_help`, `test_wave_viewer`, and the readers
  of `test_ase_run_key_refused_keyboard_2068`): a wait for one widget lets a keyboard
  pass that went away and came back.
- A first reading that follows no `focus -force` of the row's own
  (`test_ase_campres_above_form_after_point_2087`, `test_put_down_selects_2303`,
  `test_insert_text_while_a_form_waits_2349`,
  `test_same_cell_refusal_where_you_look_2348`,
  `test_door_refuses_while_another_command_waits_2110`,
  `test_way_down_busy_other_reason_2172`): the row names no widget to wait for.
- The second readings (`F3` of `test_ase_status_bar_says_it_1948`, `R0f` of
  `test_calc_refusal_ciw`, `S2200-K2` of `test_ctrl_w_asks_while_bench_runs_2200`, the
  reading after the box in `S2290-B11`), and `PG2` of `test_calc_pick`, which allows
  two widgets.

## The third batch

Helpers that press a real key on a canvas and answer whether the canvas had the keyboard
when the key went in. Each gives the keyboard itself (`focus -force` and `update`) and
read it at once; the rows compare the answer with "it had". The reading goes through
`test_keyboard_where` now, one line in each helper:

| suite | helpers | rows that read the answer |
|---|---|---|
| `test_wave_reload_1766` | `rl_key` | `RL2`, `RL5` |
| `test_ase_replace_keeps_1765` | `rk_key`, `rk_fkey` | `RK25`, `RK27`, `RK28` |
| `test_wave_follow_at_reload_1987` | `fr_key` | `FV2`, `FV4` |
| `test_wave_log_strip_own_x_2073` | `lx_key` | `S2073-4` |
| `test_wave_overlay_latest_1780` | `ov_key`, `ov32_fkey`, `ov37_fkey` | `OV2`, `OV32`, `OV37` |
| `test_wave_noise_log_x_2024` | `nx_key` | `NX5` |

With every reading of the keyboard answering "no window" from the helper's reading on,
the rows named are red in the text before and green now. The window was 700 ms a call;
in the suite of issue 1780, whose helpers are called so often that 700 ms a call runs
past the runner's own limit of time, 100 ms.

Not moved: `ms_key` of `test_wave_made_strip_x_2027` holds the same line, but no row
reads its answer, and the key goes to the canvas whatever the keyboard. Under the same
window that suite is green before and after, so there is nothing to show red.

Beside the helpers, three rows of the earlier batches read more firmly, and the
helper's suite holds one row more:

- `G8c` of `test_ase_dialogs` names the Save State form's field as the widget the
  keyboard comes from. That name was read at once after the form came; it is read
  through `test_keyboard_where` now. With the form's hand-over held (every reading
  answers the widget before the form for 700 ms) and then the confirm's, the row is red
  before and green now.
- `J7` and `J8` of `test_ase_run_key_refused_keyboard_2068` threw the answer of their
  wait away and searched the sentence in the Command window's last line, where the row
  before had written the same sentence. Each writes a line of its own before its door
  now, takes the wait's answer, and searches the sentence in the lines written after its
  own. With the door of `J7` replaced by a proc that says nothing the suite was green
  before and `J7` is red now; with a reader that leaves one more line out it was green
  before and both rows are red now.
- `S12` of the helper's suite (under "Rows"): the third argument named and the keyboard
  in no window at the start, which is what a window manager does when a window comes.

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
  road alone is fenced by them. For `MWf` there is a plainer reason too: as the suite
  runs, the windows the row asks for stand before the row and the canvas has the
  keyboard already, so the row is green whether or not the engine gives the canvas the
  keyboard.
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
| `S12` | the third argument named and the keyboard in NO window at the start, then in the widget: waited for, as without the argument | a second way that, with the third argument, answers "no window" at once (this row alone); one that reads at once |
| `H1` | the test home and the X pointer as the suite found them | — |

The late hand-over is made by a timer inside the row, and "no window of this xschem" by
a second program of the row's own that takes the keyboard. No row loads the machine.
The last column is what was seen on the arm with a display, each changed helper run by
itself; without a display `K0`, `S0`, `K7`, `K8`, `S7` and `H1` run.

## Open

1. **The lines of class B that are left** (the list under "The second batch"). The
   first readings that follow the row's own `focus -force` are settled through the
   helper now. What would make the other kinds safe: for a reading that stands alone
   after the product's action ("still where it was", "not in this widget", "in no
   window"), a wait of the row's own that lets only the reading it does not expect
   pass, as rows `K7` and `K9` of the suite of issue 2227 do; for a first reading that
   follows no `focus -force` of the row's own, the row gives the keyboard a place
   first. None of these was changed.
2. **The lines of class Aw** wait in loops of their own. Each could read through the
   helper as a pure replacement; none needs it.
3. **The rows over the Command window's lines** (class D above): the last four suites
   of the list read as exposed (`test_setprop_not_taken_said_2062`,
   `test_ciw_autocomplete`, `test_unworked_text_said_1972`,
   `test_one_level_netlist_says_it_2094`), and the road that was not classified.
4. **The suites classified from their lines alone** (the survey's last paragraph): a
   later change reads them line by line. Of `test_rdw_keys_1245` the rows `E1` and
   `E6` were moved; its other readings were not read one by one.
5. **The three earlier repairs keep their own procs.** Moving `kbd_settles` of
   `test_check_and_save` to the helper would be a pure replacement; it was not done
   here.
