# R15-B5a: a press on a window's toolbar, or on Netlist or Simulate in its menu bar, acts on that window's sheet (issue 2375)

Base `5b01cb08e`. Tcl only, no C: `make -q -C src` answers 0 before and after.

**Procs added** (`src/xschem.tcl`): `bar_press_window`, `bar_press_own`, `bar_entry_window`,
`bar_press_refused_say`, `statusbar_entry_leave`.
**Procs changed**: `toolbar_add` (the button's `-command`), `set_bindings` (the `<Leave>`
bindings of the status bar's snap and grid entries), `::menu_invoke_logged`
(`src/action_registry.tcl`: one test at its head).
**Suite changed**: `tests/headless/test_insert_text_while_a_form_waits_2349.tcl`, row
`I2349-F1` (it pinned the whole `-command` of a toolbar button).

## What the user saw and why

With two windows, a press on a toolbar button, or on `Netlist` or `Simulate` in the menu
bar, acted on the OTHER window's sheet when the pointer reached the button without crossing
this window's drawing area. The current window
follows the pointer onto a drawing area only (`handle_window_switching()`, with
`mouse_follows_focus` on, the default); every button `toolbar_add` makes ran its command as
it was, and so did the two command entries `build_widgets` puts on the menu bar. Only the
cascades made their window current (`menu_window_current`, issue 1720, whose file lists
the toolbar as left).

## What changed

1. `toolbar_add` gives its button the command `bar_press_own <window> <name> <command>`.
   `bar_press_own` asks `bar_press_window` and then runs the command with `uplevel #0`, the
   level a button's command always ran at.
2. `bar_press_window <window> <name>` is the one rule: `menu_window_current` (`{}` for the
   main window, `<top>.drw` for a window of its own), then `xschem get current_win_path`
   against the window's own path (`xschem get drw_front_win` for the main window). Equal:
   1. Not equal: `bar_press_refused_say`, 0, and the caller runs nothing.
3. The menu bar's `Netlist` and `Simulate`: `::menu_invoke_logged`, the wrapper every menu
   `invoke` goes through, asks `bar_entry_window` first, which answers for a command entry
   of a schematic window's own menu bar (the menu the toplevel carries as `-menu`, or Tk's
   copy of it in the window) and lets everything else through. The two entries' own
   commands are NOT changed: they are the lines the session log writes for the pick
   (`xschem netlist -erc`, `simulate_from_button`), which issue 2298's replay door and its
   rows read.
4. `bar_press_refused_say`: the whole sentence through `ciw_echo ... error` (on stderr
   where there is no Command window), the short form through `xschem statusmsg -hold -win
   <the pressed window>`. It reads what holds the other window (`ui_state & 64`: a copy;
   `semaphore > 0`: a command) and says that one; a third wording stands for neither.
5. The status bar's snap and grid entries: their `<Leave>` binding is
   `statusbar_entry_leave`. With the entry's window current: as before. With another
   window current: nothing for a pointer that only crossed; for an entry that holds the
   keyboard the rule of point 2.

No line is written into the session log by any of it. `menu_window_current`,
`main_window_current`, `switch_window()` and the busy mark are untouched.

## Rows

Suite `tests/headless/test_toolbar_own_window_2375.tcl`, registered in both lists of
`tests/run_regression.tcl`. A real pointer on a private display under openbox: the road
goes from one window's drawing area straight onto the other window's bars and never over
that window's drawing area. Seen on the untouched tree first (the suite's text with its
paths turned to that tree, through that tree's `gated_xschem.sh`): `RESULT: 18 FAILED (3
passed)`; the three green ones are the controls C1, P0 and K1.

| row | what it holds | on the untouched tree |
|---|---|---|
| N1 | one window alone: the command runs as given, nothing refused (every arm) | red: no such proc |
| N2 | the two places ask the rule: reads the call in `toolbar_add` and in `::menu_invoke_logged` (every arm) | red |
| C1 | one window alone: toolbar and menu bar as before, no sentence | green (control) |
| P0 | in a window's drawing area that window is current | green (control) |
| P1 | `Netlist` in the lower window's menu bar, a click | red: the upper window's netlist written, the upper window current |
| P2 | `Create netlist` on the lower window's toolbar | red: the upper window's netlist |
| P3 | `Delete` on the lower window's toolbar, a device selected in each | red: the upper window's device gone |
| P4 | `Save File` on the lower window's toolbar, an edit in each | red: the upper window's file written, the lower one still unsaved |
| P5 | a button added by `toolbar_add` | red: ran in the upper window |
| P8 | `Simulate` in the menu bar and `Run simulation` on the toolbar (a stand-in takes the place of the simulation) | red: asked in the upper window |
| P6 | the other way round, onto the second window's bars | red |
| P7 | two windows at one place and size, the other raised with the pointer at rest | red: the first window's netlist again |
| S1 | the pointer only crosses the other window's GRID entry | red: this window's grid was given the other entry's text |
| S2 | a value typed into the other window's GRID entry | red: it landed in the window that was current |
| R1 | the other window busy with a command: `Save File` saves nothing, the sentence in the Command window and the status line of the pressed window; `Netlist` in the menu bar the same; once free the same press saves | red: no refusal |
| R2 | a copy rides the pointer in the other window: nothing run, the copy still in hand, the sentence names the copy; after Escape the press runs | red |
| R3 | the form of Tools > Search up in the other window (opened as a hand opens it): the press says the sentence | red |
| K1 | a press in the window that IS current with a copy, then a move, in hand: runs, still in hand, no sentence; a cascade makes its window current as before | green (control) |
| L1 | `--logdir`: the press leaves the window's line (the log's own writer) and the Save's line as it always was, no other | not run there (the display arm has no log) |
| L2 | `--logdir`: a refused press writes no line | not run there |
| T1 | the main window's toolbar with a second tab in front acts on the tab in front; with the first tab in front on that one | red |
| T2 | a tab detached to a window of its own: its toolbar acts on it | red |
| W1 | a window marked as a Waveforms window is current: the main window's toolbar acts on the main window's sheet | red: `untitled.spice` |

## Mutants (display arm, through `gated_xschem.sh`; each taken out again, `git diff --stat` read after)

| mutant | rows that went red |
|---|---|
| the call taken out of `toolbar_add` (the button runs its command as given) | P2 P3 P4 P5 P8 P6 P7 R1 R2 R3 T1 T2 W1; on the arm without a display N2 |
| the test taken out of `::menu_invoke_logged` (it stands for both menu-bar entries: the rule is asked there, not in the entries) | N2 P1 P8 P6 R1 |
| the check after the call dropped in `bar_press_window` (it answers 1 whatever window is current) | P8 R1 R2 R3 |

The first mutant left N2 green in its first shape (the row read the callee's bare name,
which the comment beside the call holds too); the row now reads the call itself.

## Runs of the suite on this copy

Each through `tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`
(a private Xvfb, 1920x1080x24, openbox), the suite's last text:

| arm | verdict line |
|---|---|
| display | `PASS     | test_toolbar_own_window_2375 run 1/1  RESULT: ALL PASS (21 checks)` and one `skip:` line (L1, L2: no session log on this arm) |
| `--logdir` | `PASS     | test_toolbar_own_window_2375 run 1/1  RESULT: ALL PASS (23 checks)` |
| `--nogui` | `PASS     | test_toolbar_own_window_2375 run 1/1  RESULT: ALL PASS (2 checks)` and one `skip:` line (C1 to W1: no display) |

The first `--logdir` run was red in L1 for the row's own fault: the pointer already
rested in the upper window's drawing area, no Enter came, and the lower window was the one
the log had in front. The helper now leaves the drawing area first.

Probes (records folder, each through `gated_xschem.sh` on a private display):
probe 1, the sentence where there is no Command window (standard error) and the status
line's width against the short form; probe 2, the grid entry on the untouched tree (a
typed 60 landed in the other window: `grid A=20 B=60`); probe 4, a real Waveforms window
current on this copy (the main window's toolbar acted on the main window's sheet).

## Families and fences

Each suite alone through `tests/headless/run_suites.sh`, one start at a time (PASS with its
check count; `self-skip`: the suite says it needs a display; `-`: not run on that arm).

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_startup_quiz` | PASS 855 | PASS 940 | - |
| `test_issue_stamp` | PASS 102 | PASS 102 | - |
| `test_home_isolation` | PASS 123 | PASS 123 | - |
| `test_selflog_grep_guard` | PASS 394 | PASS 394 | - |
| `test_registered_banner_1626` | PASS 10 | PASS 10 | - |
| `test_no_untitled_litter` | PASS 30 | PASS 31 | - |
| `test_insert_text_while_a_form_waits_2349` | PASS 3 | PASS 13 | - |
| `test_close_other_window_1720` | self-skip | PASS 137 | - |
| `test_tab_menu_save_names_its_tab_2344` | PASS 0 | PASS 34 | - |
| `test_window_line_at_change_of_front_2313` | PASS 0 | PASS 74 | - |
| `test_replay_holds_editor_simulate_and_netlist_2298` | PASS 2 | PASS 13 | - |
| `test_window_to_look_at_writes_no_line_2374` | PASS 5 | PASS 28 | - |
| `test_edited_sheets_say_it_1950` | PASS 12 | - | - |
| `test_file_doors_ask_1959` | PASS 16 | - | - |
| `test_save_unwritable_says_1960` | PASS 10 | - | - |
| `test_discard_removes_autosave_1980` | PASS 17 | - | - |
| `test_thing_in_hand_given_up_by_u_2117` | PASS 2 | - | - |
| `test_put_down_selects_2303` | PASS 27 | - | - |
| `test_menu_tick_value_in_log_2327` | PASS 6 | PASS 40 | - |
| `test_netlist_log` | PASS | - | - |
| `test_selflog_output` | self-skip | - | - |
| `test_ase_saved_results_1705` | PASS 85 | - | - |

`--nogui`: 22 run, 20 PASS, 2 self-skip, red: none; display: 13 run, 13 PASS, 0 self-skip, red: none; `--logdir`: 0 run, 0 PASS, 0 self-skip, red: none.

The list is the nearest half of the registered suites that name `toolbar_add`,
`menu_window_current`, `main_window_current`, `build_widgets` or `.toolbar.`, with the
fences (`test_startup_quiz`, `test_selflog_grep_guard`, `test_home_isolation`,
`test_issue_stamp`, `test_registered_banner_1626`, `test_no_untitled_litter`). The other
half of that family, the `--logdir` arm of the families and a start of the new suite in a
used test home were NOT run when this section was written (the machine's load held every
start at the guard for minutes); what ran after it is in the family's whole table, in this
file's last section. No family suite was run on the untouched tree: none of those that ran
was red.

`git status --short` after the runs: the seven changed files and the three new ones of this
change, nothing else. No file ending in `~.sch` in the tree outside the suites' scratch
folder, before and after.

## Join

- `tests/headless/test_insert_text_while_a_form_waits_2349.tcl`, row `I2349-F1`, read the
  WHOLE `-command` of a toolbar button and compared it with `xschem place_text`. It now
  takes the last word of a command that begins with `bar_press_own`. A tree that takes this
  change and holds a row of its own that reads a toolbar button's `-command` whole needs
  the same turn: `/usr/bin/grep -n 'toolbar\.b[A-Za-z]* cget -command' tests/headless/*.tcl`
  finds them.
- A window's toolbar button made through `toolbar_add` by an rc file is covered. A button
  an rc file packs into the toolbar with its own `button` command is not: it runs in the
  current window as before.

## Decisions that are the user's

1. **Where the menu bar's rule sits.** In the wrapper of every menu pick, for a command
   entry of a window's own menu bar; the two entries' commands are untouched. The other
   choice: wrap the two commands in `build_widgets` and teach the session log's wrapper to
   write the inner command.
2. **A copy in hand in the other window refuses the press** (issue file, Open 1). The menus
   act on the window with the copy there.
3. **Every button is refused while the other window is busy**, also one that changes
   nothing (Open 2).
4. **The snap and grid entries**: a pointer that only crosses writes nothing into a window
   that is not current and makes no window current (Open 3).
5. **A third wording** for a press that could not make its window current with neither a
   command nor a copy in the other window. No road to it is known; it is there so that
   such a press says something.

## Met beside the item

- `statusmsg()` (the `statusmsg` branch of the dispatcher) puts its text into a braced Tcl
  word. A text with an unpaired brace (a sheet's file name can hold one) would break that
  command. Read, not driven. The short form written here turns braces to parentheses and a
  backslash to a slash before it is given.
- NOT EXPLAINED: in the suite's first shape its last row opened a REAL Waveforms window (a
  session opened from a saved state) after all the other rows and pressed `Create netlist`
  on the main window's toolbar; the run stood there until its `timeout`, on the untouched
  tree and on this copy. Which form waited was not read. A probe that makes only this road
  on this copy (probe 4 in the records folder) does not stand: the added button runs in the
  main window and `Create netlist` writes the main window's netlist. The row now marks a
  window as a Waveforms window and presses the added button first.

## What is left

- The suite's W row marks a window as a Waveforms window. A real one (a session opened
  from a saved state, no simulation) was driven by a probe on this copy only, not by a row.
- No replay of a session log was driven.
- The mutants were run on the display arm (the first one on the arm without a display
  too), not on the `--logdir` arm.
- A 1366 by 768 screen was not started for itself: the status line's widths were measured
  in one start on a 1920 by 1080 screen with the window set to each width.
- The interface with windows only (`tabbed_interface` off) was not driven.
- The user's own screen was not used for any run.

## The short line of a refused press, and rows added (on top of the first commit)

On top of the first commit. A reading of it with a real pointer found one thing of the
product (the short line of a refused press stood on the status line after the same press
had worked) and three of the suite and the papers; each is repaired here.

**Procs and functions changed**: `bar_press_window`, `bar_press_refused_say`
(`src/xschem.tcl`); `window_mark_free()` (`src/xinit.c`), `statusmsg_refusal_cause()` and the
rule's comment (`src/scheduler.c`), one constant and one comment (`src/xschem.h`).
**THIS CHANGE TOUCHES C**: three files of the engine, so the build is needed.
**Suites changed**: `tests/headless/test_toolbar_own_window_2375.tcl` (new rows, three
repairs), `tests/headless/test_refusal_line_comes_down_2174.tcl` (row `E2174-B6` names the
new cause).

### The short line comes down when it has stopped being true

The landed rule is issue 2174's: who holds a refusal's line marks it with its cause
(`xschem statusmsg -hold -refusal <cause>`), and the event that ends the cause takes the
line down if it is still that refusal's (`statusmsg_refusal_down()`). The cause that was
nearest, `command`, does not fit, in two places:

- it is asked of the BUSY window's own line (`window_mark_free()` takes down the line of
  the window whose count came back to 0), and this line stands in the window whose bar was
  pressed;
- it ends when the count of the line's OWN window is 0, and the pressed window's count is 0
  all along: every event that ends in it (a redraw after the button's tip went away) would
  take the line down while the other window is still busy.

So the line has a cause of its own, `other`, the smallest thing in the landed way:
`bar_press_refused_say` writes the line with `-refusal other -win <the pressed window>`;
`bar_press_window` ends it where a press of that window's bars goes through (`xschem
statusmsg -down other`); `window_mark_free()`, where a window gave its busy count back
(the end of a form, of a wait, of every event of a drawing area), ends it once NO window is
busy and none holds a copy that rides the pointer. A newer line is never taken down, the
whole sentence stays in the Command window, nothing goes into the session log, and while
the other window stays busy the line stands. The third wording (neither a command nor a
copy) carries no cause. The busy count itself is only read: nothing raises or lowers it
differently.

### Rows added (red on the first commit's product, the suite's new text)

| row | what it holds | on the first commit's product |
|---|---|---|
| R4 | the other window marked busy by the suite: two presses, two sentences; the line reads `Not done` and still does a second later; the mark off, the same press (the pointer at rest) runs in this window and the line no longer reads `Not done` | red: the line still read `Not done` after the press that worked |
| R5 | the form of Tools > Search up in the other window: refused, the line stays a second and a half; the form closed, NO press, the pointer at rest: the line comes down | red: the line stood |
| R6 | `Run simulation` is the stop of its own window's run (a stand-in command, no simulator): pressed with the pointer from the other window's drawing area, the other window free and current (read before the press), it stops THIS window's run and starts none | green (the first commit built it); on the tree before the item: red: a run of the OTHER window's sheet was started and this window's run went on (`{1 1 .x1.drw .x1.drw 0 1 2 .x1.drw}`) |
| R7 | every button the toolbar holds is refused while the other window is busy (the list read from the toolbar; the added button first) | green (the first commit built it) |
| W2 | a REAL Waveforms window current (a session opened from a saved state, nothing simulated), opened after all the other rows: the main window's toolbar acts on the main window's sheet | green on the first commit's product; on this copy never red with the rule in, in every run of the suite on the display and with `--logdir` (more than three running on each) |

Repairs of the suite: `clear_made` hides the Info window and never destroys it (that, and
nothing of the product, stood the first shape of the suite: Tk's own error box with a
grab); rows R3 and P7 wait for their form and for their restack with a bound (a watcher
every 100 ms up to a bound, a second bound that closes a form nobody closed).

Two refused presses that counted one sentence in one probe made after the first commit:
looked at for a bounded time and NOT FOUND. Read: `ciw_echo` drops nothing and
`bar_press_refused_say` has no branch that says nothing; nothing in the editor disables the
menu bar's `Netlist` entry. In this suite no refused press was short of its sentence: row R1
(the toolbar, then the menu bar), row R4 (the same button twice: two sentences), row R7
(every button of the toolbar, one sentence each, asked after each press).

### Mutants

Each through `run_suites.sh`, the suite's last text; the mutant tool refuses a swap that is
not exact in both directions, and after the last one all five were read back as out and
`make -q -C src` answered 0.

| mutant | display | `--logdir` |
|---|---|---|
| the takedown at a press that goes through dropped (Tcl) | R4 alone | R4 alone |
| the takedown where no window is busy any more dropped (C; built with it, run, taken out, built again) | R5 alone | not run |
| the call out of `toolbar_add` | N2 P2 P3 P4 P5 P8 P6 P7 R1 R2 R3 R4 R5 R6 R7 T1 T2 W1 W2 | the same and L1 L2 |
| the test out of `::menu_invoke_logged` | N2 P1 P8 P6 R1 | the same and L2 |
| the check after the call dropped | P8 R1 R2 R3 R4 R5 R7 | the same and L2 |

So the two rows of the session log were seen red: L1 with the call out of `toolbar_add`, L2
with each of the three.

A slip on the way: the first shape of the mutant tool could not take the first mutant out
again (its text was not unique in that direction) and the script went on, so three mutant
runs and three repeats of the suite carried that mutant too. They are set aside
(`tainted_*` in the records folder) and were made again; nothing of them is counted here.

### Runs

`make -C src` (serial): rc 0, every file compiled because the header moved; the warnings
are five `const` qualifiers in files this change does not touch. `make -q -C src`: 0.

The suite, its last text, each through `tests/headless/run_suites.sh` on a private display:

| arm | verdict line |
|---|---|
| display | `PASS     | test_toolbar_own_window_2375 run 1/1  RESULT: ALL PASS (26 checks)` and one `skip:` line (L1, L2) |
| `--logdir` | `PASS     | test_toolbar_own_window_2375 run 1/1  RESULT: ALL PASS (28 checks)` |
| `--nogui` | `PASS     | test_toolbar_own_window_2375 run 1/1  RESULT: ALL PASS (2 checks)` and one `skip:` line (C1 to W2) |
| display, a used test home (the suite of issue 2174 had just run in it) | `ALL PASS (26 checks)` (the text before the last two repairs of the suite) |

On the product as the first commit left it: `RESULT: 2 FAILED (24 passed)`, R4 and R5.
On the tree before the item: `RESULT: 23 FAILED (3 passed)`; green there the controls C1,
P0, K1.

The suites that read a refusal's line or the busy count, each alone:

| suite | display | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_refusal_line_comes_down_2174` | PASS 22 | PASS 22 | PASS 22 |
| `test_way_down_busy_other_reason_2172` | PASS 27 | PASS 32 | PASS 18 |
| `test_wait_marks_same_window_1963` | PASS 15 | PASS 15 | PASS 3 |

The family of suites left over from the first commit's runs: every run of it is in the
family's whole table, in this file's last section (the queue was still at work when this
section was written).

What the suite's first R6 taught: on the tree before the item it was GREEN, because the
Info window (shown by a netlist of the wrong sheet that an earlier row's press made there)
lay over the upper window, the pointer rested on it, and the press was made with the lower
window current. The helper that walks into a drawing area hides the Info window first, and
R6 reads which window is current before its press.

## A press on the busy window's own bars leaves the line; the copy case's row; the family's whole table (on top of the second commit)

Tcl only, no C: `make -q -C src` answers 0 before and after.

**Proc changed**: `bar_press_window` (`src/xschem.tcl`): one test before its takedown.
**Suite changed**: `tests/headless/test_toolbar_own_window_2375.tcl` (rows R8 and R9 new).

### What was seen and what changed

`bar_press_window` took the short line of a refused press down (`xschem statusmsg -down
other`, every window's) whenever the window of the press was the current one. A press on
the bars of the window that IS busy goes through too (that window is the current one), so
it took down the other window's `Not done` line while the form was still up, and the same
with a copy in hand and a press on the toolbar of the window that held it. Nothing was
lost by it (no file, no log line; the next press said the sentence again), but the line
went while it was still true.

Now the takedown at a press is made only where the window of the press has no count raised
and holds no copy (`xschem get semaphore`, `ui_state` and its copy bit). The engine's
takedown (`window_mark_free()`: no window busy and none with a copy in hand) is as it was:
the form's close, the copy put down and the copy given up take the line down at once, with
no press.

What the line does with a COPY in hand in the other window, said as it is in the issue
file: it lives for its hold, then the pointer's readout takes its place at the next move
of the pointer along the pressed window's bars. With a command under way there it stands.
That difference is the status line's own (a held line whose hold has run out gives way to
the readout), not made by this change and not changed by it.

### Rows

| row | what it holds | on the second commit's product |
|---|---|---|
| R8 | the other window's Search form up, the press here refused, this window's line reads `Not done`; the added button on the BUSY window's own toolbar runs there and this window's line still reads `Not done`; the press here once more: one sentence more. The same with a copy in hand in the other window and a press on that window's toolbar | red: `{{1 .x1.drw 0 {} 1 1} {1 {} 1 .x1.drw 0 1}}`, the line gone after the press on the busy window's own toolbar, in both halves |
| R9 | a copy in hand in the other window, the press here refused; the pointer straight back into that window's drawing area with the copy riding it: the line still reads `Not done`; the copy put down by a click (one device more): the line comes down with no press here; a second copy given up with Escape (no device more): the line comes down | green (the second commit built it; no row read it) |

With both rows in and the second commit's product: `RESULT: 1 FAILED (27 passed)`, R8.

### Mutants

Each through `run_suites.sh`. The tool refuses a swap that is not exact in both directions
(the text to take out occurs once, the text to put in not at all); both were read back as
out, `git diff --stat src/xinit.c` was empty and `make -q -C src` answered 0 after.

| mutant | display | `--logdir` |
|---|---|---|
| the new test in `bar_press_window` always true (Tcl) | R8 alone | R8 alone |
| the engine's loop no longer asks for a copy in hand (C: `window_mark_free()`; built with it, run, put back, built again) | R9 alone: `{1 0}` in the place of `{1 1}` in both halves, the line gone at the first motion of the copy | not run |

After the C mutant was put back and the program built again, the first run was the suite
on the display: `ALL PASS`, row R5 with it.

### Runs

Each through `tests/headless/run_suites.sh` on a private display, one start at a time:

| suite | display | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_toolbar_own_window_2375` | `ALL PASS (28 checks)` and one `skip:` line (L1, L2) | `ALL PASS (30 checks)` | `ALL PASS (2 checks)` and one `skip:` line (C1 to W2) |
| `test_refusal_line_comes_down_2174` | `ALL PASS (22 checks)` | `ALL PASS (22 checks)` | `ALL PASS (22 checks)` |

The case of more windows than two, as the issue file's Limits say it, was made once more
on this product with a probe (a tab's Search form up; the press on a separate window
refused, its line reads `Not done`; the tab row's ` + ` brings a new tab in front, current
and free; the added button on the main toolbar runs in the new tab and the separate
window's line comes down; the same button on the separate window then RUNS there, the
first tab's form still up): the line that went had stopped being true.

No family suite was run again for this change: it adds one test in Tcl in front of a
takedown the second commit's runs had exercised, and the rows that read that takedown (R4,
R5, the suite of issue 2174) are green above. The fences were, with `--nogui`, on this
product: `test_startup_quiz` PASS 855, `test_issue_stamp` PASS 102,
`test_selflog_grep_guard` PASS 394, `test_home_isolation` PASS 123,
`test_registered_banner_1626` PASS 10 (they are not in the table below, which ends with
the second commit).

### The family's whole table

Every run of a family suite or a fence made for the three changes of this file, each alone
through `tests/headless/run_suites.sh` on a private display: `PASS` with its check count;
`self-skip`: the suite says it needs a display; `-`: not run on that arm. The figure in
brackets is the product the run was made on: (1) the first commit's, (2) the second
commit's. Two runs of one suite on one arm are two runs, made at different times.

| suite | display | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_startup_quiz` | PASS 940 (1), PASS 940 (2) | PASS 940 (2) | PASS 855 (1), PASS 855 (2) |
| `test_issue_stamp` | PASS 102 (1) | PASS 102 (2) | PASS 102 (1), PASS 102 (2) |
| `test_home_isolation` | PASS 123 (1) | PASS 123 (2) | PASS 123 (1), PASS 123 (2) |
| `test_selflog_grep_guard` | PASS 394 (1) | PASS 398 (2) | PASS 394 (1), PASS 394 (2) |
| `test_registered_banner_1626` | PASS 10 (1) | PASS 10 (2) | PASS 10 (1), PASS 10 (2) |
| `test_no_untitled_litter` | PASS 31 (1) | PASS 31 (2) | PASS 30 (1), PASS 30 (2) |
| `test_insert_text_while_a_form_waits_2349` | PASS 13 (1), PASS 13 (2) | PASS 14 (1), PASS 14 (1) | PASS 3 (1) |
| `test_close_other_window_1720` | PASS 137 (1) | PASS 137 (2) | self-skip (1) |
| `test_tab_menu_save_names_its_tab_2344` | PASS 34 (1) | PASS 34 (2) | PASS 0 (1) |
| `test_window_line_at_change_of_front_2313` | PASS 74 (1), PASS 74 (2) | PASS 74 (1) | PASS 0 (1) |
| `test_replay_holds_editor_simulate_and_netlist_2298` | PASS 13 (1) | PASS 13 (1) | PASS 2 (1) |
| `test_window_to_look_at_writes_no_line_2374` | PASS 28 (1) | PASS 28 (1) | PASS 5 (1) |
| `test_edited_sheets_say_it_1950` | - | PASS 33 (2) | PASS 12 (1) |
| `test_file_doors_ask_1959` | - | PASS 66 (2) | PASS 16 (1) |
| `test_save_unwritable_says_1960` | - | PASS 18 (2) | PASS 10 (1) |
| `test_discard_removes_autosave_1980` | - | PASS 41 (2) | PASS 17 (1) |
| `test_thing_in_hand_given_up_by_u_2117` | - | PASS 36 (2) | PASS 2 (1) |
| `test_put_down_selects_2303` | - | PASS 431 (2) | PASS 27 (1) |
| `test_menu_tick_value_in_log_2327` | PASS 40 (1) | PASS 43 (2) | PASS 6 (1) |
| `test_netlist_log` | - | PASS (2) | PASS (1) |
| `test_selflog_output` | - | PASS 90 (2) | self-skip (1) |
| `test_ase_saved_results_1705` | - | PASS 98 (2) | PASS 85 (1) |
| `test_ase_find_var_1909` | PASS 296 (2) | PASS 303 (1) | PASS 184 (2) |
| `test_ase_notice_asked_at_netlist_2126` | PASS 10 (2) | PASS 10 (1) | PASS 2 (2) |
| `test_ctrl_w_asks_while_simulate_runs_2308` | PASS 33 (2) | PASS 36 (1) | PASS 3 (2) |
| `test_drag_abort_backup_1716` | PASS 113 (2) | PASS 114 (1) | PASS 75 (2) |
| `test_form_opened_again_2368` | PASS 22 (2) | PASS 22 (1) | PASS 4 (2) |
| `test_form_own_answer_2369` | PASS 48 (2) | PASS 48 (1) | PASS 4 (2) |
| `test_run_key_log_line_2125` | PASS 1 (2) | PASS 16 (2) | PASS 1 (2) |
| `test_netlist_holds_window_1924` | PASS 133 (2) | PASS 133 (2) | PASS 17 (2) |
| `test_simulate_no_terminal_said_2061` | PASS 28 (2) | PASS 30 (2) | PASS 26 (2) |
| `test_key_setting_value_in_log_2327` | PASS 42 (2) | PASS 44 (2) | PASS 2 (2) |
| `test_one_level_netlist_says_it_2094` | PASS 25 (2) | PASS 25 (2) | PASS 15 (2) |
| `test_headless_guards_xarm_1492` | PASS 8 (2) | PASS 8 (2) | self-skip (2) |
| `test_op_annot` | PASS 493 (2) | PASS 494 (2) | PASS 486 (2) |
| `test_own_deselect_line_2278` | PASS 9 (2) | PASS 38 (2) | PASS 9 (2) |
| `test_rdw_window_1245` | PASS 274 (2) | PASS 274 (2) | PASS 216 (2) |
| `test_terminal_doors_no_terminal_said_2159` | PASS 25 (2) | PASS 27 (2) | PASS 14 (2) |
| `test_terminal_setting_unread_says_one_sentence_2215` | PASS 13 (2) | PASS 15 (2) | PASS 10 (2) |
| `test_viewjob_silence` | PASS 31 (2) | PASS 31 (2) | self-skip (2) |
| `test_wave_grid` | PASS 782 (2) | PASS 782 (2) | PASS 525 (2) |
| `test_wave_viewer` | PASS 538 (2) | PASS 541 (2) | PASS 59 (2) |

Read off this table: display 36 runs, 36 PASS; `--logdir` 43 runs, 43 PASS; `--nogui` 48 runs, 44 PASS and 4 self-skip. No run was other than PASS or
self-skip. Three of these suites (`test_one_level_netlist_says_it_2094`, `test_op_annot`,
`test_wave_viewer`) start the simulator by themselves; none was started by hand.

Beside the table, on the second commit's product: the item's own suite in a used test home
(the suite of issue 2174 had just run in it): `ALL PASS (26 checks)`; the suite of issue
2174 once more on the three arms: `ALL PASS (22 checks)` each; the second commit's C
mutant with `--logdir`: R5 alone red. On the first commit's product: the item's own suite
with `--logdir`, a second time: `ALL PASS (23 checks)`.

## The whole regression's one red row: G13 of the ASE-L dialogs suite (a change of that row only, on top of the third commit)

Tests and papers only: no product file. `tests/headless/test_ase_dialogs.tcl` (row G13),
`doc/claude/TEST_LESSONS.md`, this file.

### The whole regression

On the third commit (`cbb7390ba`), 23 December 2026, 07:14:02 to 08:58:21: 1266 cases,
1265 blocks, ONE case red, every other 0:

    headless/test_ase_dialogs (display arm):
    FAIL: G13 a case-mode resolve leaves an OPEN simconf's unsaved edit uncommitted ->
          {G13-USER-IS-STILL-TYPING 1} (exp {{$terminal -e {ngspice -i "$N" -a || sh}} 1})
    RESULT: 1 FAILED (407 passed)

### The row, and what can write the value it reads

The row takes `sim(spice,0,cmd)`, opens the Simulation Configuration dialog (`simconf`),
types `G13-USER-IS-STILL-TYPING` into its first command box, runs `update`, asks
`ase::ui::sod_case_mode` and expects the array to hold what it held before the typing: the
resolve must not write the typed text. But `set_sim_defaults` reads every command box of an
open `.sim` back into `sim()`, it is run by `sim_is_ngspice`, `sim_is_xyce` and
`sim_is_vacask`, and `translate()` asks `sim_is_ngspice` and `sim_is_vacask`. So a redraw
of a sheet with instances while the dialog is up writes the typed text, and a redraw that
came in the row's `update` was counted against the resolve. None of the three commits
above names one of these procs.

The resolve itself was read for a way into the event loop or to a redraw, and has none:
`ase::ui::sod_case_mode`, `ase::session_state`, `ase::state_get`,
`ase::sim_casemode_requested`, `ase::sim_status`, `ase::sim_why`, `ase::sim_entry_kind`,
`ase::sim_check`, `ase::sim_is_editor`, `ase::sim_list`, `ase::sim_casemode_floor`,
`sim_casemode_valid`; and, where the resolver raises, `ase::echo`, `xschem::notify_safe`,
both `xschem::notify`, `xschem::notify_bootstrap`, `xschem::notify_popup`,
`xschem::notify_statusbar`, `ciw_echo`. No `update`, `vwait` or `tkwait`, no `after` that
is waited for, no `xschem redraw`, no call of `set_sim_defaults`. So the row's shape
(one question, asked after an `update`) could stay, with its starting value put right.

### What was measured

Each run is the suite on a private display through `tests/headless/gated_xschem.sh`,
under a probe that prints the callers of every `set_sim_defaults` made while `.sim` exists.

| what | verdict | calls of `set_sim_defaults` with the dialog up |
|---|---|---|
| the suite as it was, six runs (one made first, then five in a row) | `ALL PASS (408 checks)` each | none |
| the suite as it was, a redraw forced at the entry of the resolve | the regression's own line, `1 FAILED (407 passed)` | every one from `xschem redraw`, through `sim_is_ngspice` or `sim_is_vacask` |
| the row as it was, `xschem redraw` put after the typing's `update` | the regression's own line, `1 FAILED (407 passed)` | the same |
| the repaired row, the same `xschem redraw` before its new line | `ALL PASS (408 checks)`, G13 with it | the same |
| the repaired row, the defect put back (`::set_sim_defaults` as the first line of `ase::ui::sod_case_mode`) | G13 alone red, the same line, `1 FAILED (407 passed)` | one, from `ase::ui::sod_case_mode` |

Under the defect put back, the headless twin `test_ase_sod_case` is red too, on the display
and with `--nogui`: rows SC208 and SC208b, `2 FAILED (51 passed)`.

So the row did not go red by itself in six runs alone; it goes red, with the regression's
exact line, whenever the sheet is redrawn between the typing and the question.

### What was repaired

Row G13 only. After the `update` and before the question it puts `sim(spice,0,cmd)` back
to the value it took before the typing, with a comment that says why. The check's text and
its expected value are unchanged. The swaps for the proofs were made with a tool that
refuses a swap that is not exact in both directions; after the last one the copy held the
repaired suite and nothing else changed.

### Rows of the same shape

The registered suites were searched for the dialog's widget path and for `simconf`. Two
suites open the dialog: `test_ase_dialogs` (row G13, the only row that types into it) and
`test_wait_marks_same_window_1963` (row T8: it opens the dialog, makes a tab and presses
Cancel; it types nothing and compares no `sim()` value, so a redraw cannot decide it). No
suite opens the dialog through its menu entry. `test_ase_sod_case` rows SC208 and SC208b
count the calls of `set_sim_defaults` inside one pick, with no dialog and no `update` in
the suite. No other row was exposed, and none was changed.

### Runs after the repair

Each through `tests/headless/run_suites.sh` on a private display, one start at a time:

| suite | display | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_ase_dialogs` | `ALL PASS (408 checks)`, twice | `ALL PASS (408 checks)` | `ALL PASS (38 checks)` and one `skip:` line |
| `test_ase_sod_case` | `ALL PASS (53 checks)` | `ALL PASS (53 checks)` | `ALL PASS (53 checks)` |

### What is NOT known

What redrew the sheet, or ran `set_sim_defaults` another way, in the whole regression's
run. It was not seen again: in the six runs of the suite alone nothing ran that proc while
the dialog was up. The repair does not rest on a cause for that run: it takes out of the
row everything that happens before its question.

Not built: the product is as it was. A redraw still reads an open Simulation Configuration
dialog's boxes into `sim()`, so text typed there and not yet accepted is in the array
from the sheet's next redraw on, while the dialog is up. The dialog's Cancel puts the
array back from the copy it took when it opened (`simconf_snapshot_restore`: read, not run
here). That is the editor's own way with this dialog and older than this item; whether a
redraw should read the dialog at all is a decision, not part of this row.

