# Eleventh round, item G: issues 2121 to 2125 (receipt)

One file for the two parts of the item; each part under its own heading.

# Part 1: issue 2121 (the card `both`)

9 December 2026. Copy `/home/analog/g11g` (a linked worktree, detached at `ce551a8a6`); nothing
committed. Probes, logs and the rehearsal: `/home/analog/gbs15/R11/G/` (`logs/`, `reh/`,
`run1.sh`, `rs.sh`). The unrepaired Tcl is the built copy of the code before the round,
`/home/analog/g11o/src`, used read-only as `XSCHEM_SHAREDIR` with this copy's binary and this
copy's suite (`run1.sh <tag> <suite> old`). No C was changed, so nothing was built.

**Procs changed** (full names, all in `src/ase_window.tcl`):
- `ase::ui::kbd_back`: one more argument at the end, `from` (the list of windows the keyboard
  is taken back from; default `.ciw`, so every call of before is as it was); one watch at a
  time (a first call takes over a watch that still goes on); a watch for a run's windows
  lasts the whole of `ase::ui::kbd_back_ms`, and it ends at a window the pointer was taken
  into since it began; answers at once without a display.
- `ase::ui::run_started`: reads the widget that holds the keyboard and whether the log
  window is on the screen before `ase::ui::log_open`, and starts the watch after it.
- `ase::ui::auto_plot_idle`: reads the widget that holds the keyboard before the plot and
  starts the watch after it, when the plot brought the Waveforms window forward.
- `ase::ui::auto_plot`: ONE statement pair after `if {![wviewer::open $key]} { return }`:
  `variable plotfront` / `set plotfront 1`.

**Variables added** (namespace `ase::ui`): `kbdwatch` (the watch that goes on: its widget,
its windows, its timer; `{}` when none), `kbdptr` (where the pointer was when the watch
began), `plotfront` (1 from the moment a plot asked for the
Waveforms window until `ase::ui::auto_plot_idle` has read it).
(Repair pass 1 added `kbdsince` and the array `kbdclick`.)
**Procs added**: none in the first pass; in repair pass 1 `ase::ui::kbd_went_there`,
`ase::ui::kbd_clicked`, `ase::ui::kbd_click_seams`, `ase::ui::kbd_click_seen`. **Not changed**: `ase::ui::log_open`, `ase::ui::show_log`,
`ase::ui::ciw_front`, `ase::ui::ciw_raise_plain`, `ase::ui::run_for_window`,
`ase::ui::run_finished`, `ase::run_ciw_raise`, `ase::run_refuse`, `wviewer::open`,
`raise_toplevel`, `raise_activate_toplevel`, the head of `callback()`. No C function.
**Numbers**: 2121 is used. 2122 to 2125 are part 2's.
**Quiz**: one question added, `run-key-keyboard-stays`, topic `The end of a run` (now 3 of 6).

**The last state is the repair pass** (section `## Repair pass 1` below). Where an older
section and that one differ, that one holds.

## Closing pass (the last of part 1)

Rulings: `/home/analog/gbs15/R11/rulings11_G1c.md` (C1 to C7), after the closing reader's
report `/home/analog/gbs15/driver/verify11_G1c.md` (its probes in
`/home/analog/gbs15/R11/Gv/c1/`, read only). **Where an older section and this one differ,
this one wins.** Nothing is committed.

### C5: the `Temp` entry, typed BEFORE a run (older, on both trees): BUILT

**The search of point 76, first** (a question the user kept is not built): read
`doc/claude/issues` for the `Temp` entry and for when an entry's text is taken
(`temp_commit`, `Temp` entry, `tb.temp`, `FocusOut`): issues 0694 (a table that names
`ase::ui::temp_commit`), 1391 (the entry's `<FocusOut>` binding once lost under a tip:
fixed), 1931 (WHAT the field takes: `08`, `0x10`, `inf`; its Open list has no entry on
WHEN), 0057, 1306, 1371 (other forms). And the user's queue, `tests/headless/owed.sh show`
(read only; saved in `logs/owed_show_c.txt`): the one entry on a field that loses the
keyboard is the W/L check of the PROPERTY form (the user's request of 2026-11-12). **No
kept question covers when a typed temperature is taken**: built.

**The cure**, in `src/ase_window.tcl`: a proc `ase::ui::temp_take <key>` (with pending text
in the session window's `Temp` entry, that is a text other than the session's temperature,
it calls the entry's own rule `ase::ui::temp_commit`; with none it does nothing), and ONE
line `catch {ase::ui::temp_take $key}` at each door that starts a run of the session and
writes its deck:

| the door the user presses | goes through | the line |
|---|---|---|
| the strip's `N&>`; Simulation > `Netlist and Run` | `ase::ui::do_run` | there, right before the call of `ase::run` (after the refusals: a refused launch takes nothing) |
| the run key on the sheet | `ase::ui::run_for_window`, which calls `ase::ui::do_run` | through `ase::ui::do_run` |
| the strip's `>`; Simulation > `Run` | `ase::ui::do_run_existing` | there, right before the call of `ase::run_existing` (`Run` writes no netlist, and does write the deck: `ase::run_deck`) |
| `Run Campaign` | `ase::ui::camp_run` | there, right before `ase::ui::camp_form_state` makes the campaign's state from the session's |
| `Re-run Point` | `ase::ui::campres_rerun` | there, right before it reads the session's state |

Found by `/usr/bin/grep` of the callers of `ase::run`, `ase::run_existing`,
`ase::campaign_run` and `ase::campaign_rerun` in `src/`: those four procs and no other.
Netlist > `Recreate` starts no run and has no line. Six lines of code in the proc, four at
the doors. A text the rule refuses (`27q`) is refused when the run is asked, with today's
line, the entry says the session's figure again, and the run is made at it. The other
half (text typed DURING a run, taken at the run's end) is as it was: card Delegated G6.

A second tip of the day, `temp-typed-taken-at-run` (topic `ASE-L Run and the sheet`), with
a proof that names the proc and the four doors.

### C1, C2, C4: rows

| row | what it holds | on the build of before this pass (`c3_src`: this pass's Tcl with the four door lines and `%b` taken out) |
|---|---|---|
| W1 (C1) | `catch {ase::ui::touch $gkey}` after row K22: W1's run key starts the FIRST session again, and its first half is read over a log window that key made | (the suite's line, not the product's) |
| K19 (C4) | now reads the NEXT KEY too: a plain key typed after the left click on the plot lands in the Waveforms window | green (a fence of the pass before) |
| K23 (C4) | a click with the left button on the text of the log window that came up over the pointer, inside the watch, the keyboard handed to the window once more: the log window keeps it, the next plain key lands there, during the run and after its end | green there (a guard for this pass: the click's seam on the log window is the pass before's) |
| K24 (C2) | the same with a turn of the wheel (button 4): no click; the keyboard goes back to the sheet and the plain key reaches the schematic window | RED: the keyboard stays on the log window during the run and after its end, the plain key lands there (`.ase4.logwin .ase4.logwin`) |
| K25 (C5) | `5` typed after the 27, no Return, the log window not there, the strip's `N&>` and then `>`: the session says 275 right after the release, the deck says `.temp 275`, 275 after the end | RED, both buttons: right after the release the session says 27, the deck says `.temp 27`, after the end the session says 275 (the reader's O1) |
| K26 (C5) | the same, then the sheet clicked and the run key: a GUARD. The run key cannot be pressed with the keyboard still in the entry (the session window answers no run key; a click on the sheet takes the keyboard out of the entry, which takes its text there) | green (a guard): 275 before the key |
| K27 (C5) | `q` typed (27q), no Return, `N&>`: refused when the run is asked, one line `ase: temperature must be numeric`, the entry says 27, the deck `.temp 27`, no second line at the end | RED: right after the release the entry still reads `27q` and no line is there; the line comes later, during the run |

The receipt's row table said of K20 and K22 that they hold the pass's rule: **they are
fences of the JOIN of a watch** (K20: the one line of `ase::ui::kbd_back` that notes the
pointer's place at a join; K22: the join of the first hand-back), not of
`ase::ui::kbd_went_there`. The fences of that rule are K17, K18 and K19 (the reader's
switch-offs); K19 alone fences the click's seam on the plot (the left button's), K23 the
log window's; no row reads the right button's trace. `Run Campaign` and `Re-run Point`
have no row for the entry's take (the fixture has no campaign): their line is read, not
driven.

### C3, C6: papers

- "A click" now reads, in the issue, the quiz question's last sentence and card Confirm
  G1: on the plot a plain or Ctrl left press and a right press; a middle-button press,
  Shift+left, Alt+left, the wheel and the Waveforms window's bar are not noted, and with
  the pointer over the plot the keys are the plot's anyway. On the Simulation Log window:
  the left, middle or right button; the wheel is no click. One line in the issue's Limits.
- The traces are asked for at every first call of `ase::ui::kbd_back` (the Command
  window's road too), and `wviewer::btn3_filter` sees the right button's press, release
  and double press: said in `## Join` and in the section of the pass before.
- The issue's Limit about a run started from the session window says what was measured
  (the keyboard on the schematic window's FRAME; older; issue 2122's ground).
- `## Join` holds the reader's four points for the merge with item P, and the entry's take
  with its four doors.
- Cards: Confirm G7 (new), Delegated G6 (both halves), Confirm G1 (the click's words).
  The issue's Open list has five entries as before (`open=5`); entry 5 now names the half
  that is left.

### What was run in this pass

Every start behind the guard, one process tree at a time, a private Xvfb, openbox
(`logs/chain_c.out`, `logs/chain_d.out`). No build. No run was stopped early.

**The suite** (30 checks on a display now: the 25 of before, K23 to K27 added):

| arm | verdict | time |
|---|---|---|
| `--nogui`, the launcher | 3 checks, ALL PASS; one `skip:` naming the K rows and W1 (no DISPLAY) | 2 s |
| display, 1920x1080, `gated_xschem.sh` (`r12`) | 30 checks, ALL PASS, no `skip:` | 92 s (load 16) |
| display, 1920x1080, the launcher | 30 checks, ALL PASS | 92 s (load 12) |
| `--logdir`, the launcher | 30 checks, ALL PASS | 92 s (load 11) |
| display, 1366x768 (`r12`) | 30 checks, ALL PASS, no `skip:` | 93 s (load 14) |
| display, the build of before this pass (`c3_src`, `r12`) | 3 FAILED (K24, K25, K27), 27 passed | |

**The suite's time on the display arm after C1: 92 s with 30 checks** (150 s with 25
before the pass; the reader measured 76 s for the 25 with C1's line alone: the five new
rows hold six runs, about 16 s). Under the launcher's bound of 200 s by half.

The suite's header comment got its lines on K23 to K27 at 01:32, while the launcher's
display arm was under way (it had read the file): the `--logdir` run and the 1366x768 run
are on the text as it stands; the three before them differ from it by those comment lines.

**Through the launcher** (tag `g2`): the fences and the suites that pass the run doors or
the `Temp` entry:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_run_keyboard_stays_2121` | PASS 3 | PASS 30 | PASS 30 |
| `test_startup_quiz` | PASS 576 | PASS 661 | - |
| `test_issue_stamp` | PASS 102 | - | - |
| `test_home_isolation` | PASS 123 | - | - |
| `test_registered_banner_1626` | PASS 10 | - | - |
| `test_ase_number_reader_decimal_1931` | PASS 24 | PASS 24 | - |
| `test_ase_window` | - | PASS 392 | - |
| `test_ase_run_key_1764` | - | PASS 18 | - |
| `test_ase_run_key_refused_keyboard_2068` | - | PASS 21 | - |
| `test_ase_run_key_minimized_ciw_2013` | - | PASS 13 | - |
| `test_ase_campaign_gui_1464` | - | PASS 164 | - |
| `test_ase_campaign_rerun_running_dash_1985` | - | PASS 31 | - |
| `test_ase_campaign_while_running_1939` | - | PASS 22 | - |

All 17 launcher runs PASS. `test_startup_quiz` holds one question more than before
(`temp-typed-taken-at-run`) and is green on both arms; `test_ase_window`, the run key's
three suites and the three campaign suites pass the doors that got the line.

**The rehearsal of Confirm G7, as typed** (the card's terminal lines in a throwaway HOME,
1366x768, openbox, the real simulator with 2 threads; `reh/sc/g7.tcl`):
`reh/logs/g7_temp_1366.txt`: the Simulation Log window not there; a click into the `Temp`
entry (the keyboard in it, 27, the session at 27); Backspace twice and 85 typed, no
Return: the entry reads 85, the session's temperature is 27. A click on the strip's
`N&>`: right after it the session's temperature is 85, the run is under way and the deck
`tb_bandgap_ase.spice` reads `.temp 85`; the same 2 s later and after the end (`Status:
Ready`, `ase: simulation finished`); no background error. After the click the keyboard is
on the schematic window's frame (older: the run from the session window brings the
schematic window forward; issue 2122's ground), so the card's last step clicks into the
entry before it types 27 and Return (the session says 27 again). The first run of these
steps typed `5` after the 27 as the suite's rows do (`reh/logs/g7_temp275_1366.txt`): the
deck read `.temp 275` and the session said 275, and the real bench did not converge at 275
degrees (`Status: Error`): the card's figure is 85 for that reason.

### Time of this pass

Started 01:21 (by `date`), limit 40 minutes. The product's lines, the rows and the control
were done by 01:32; the runs after it ended 01:48. The guard waited three times in this pass, 300 s in all (60, 60 and 180 s)
(`logs/waited.txt`; the load at 14 or more: other sessions' work). One process tree at a
time, every start behind the guard; no `kill`, no run stopped early, no run that stood at
a box; no sub-agent; no build. Nothing written outside `/home/analog/g11g` and
`/home/analog/gbs15/R11/G/`.

### Not run, and gaps

- Confirm G7 as typed: the strip's `N&>` alone; the other doors (`>`, the menu entries,
  the run key) are in rows K25 and K26 of the suite's fixture, not in the user's form. Not
  typed on the code before (the reader's `O_before.out` holds the fault).
- `Run Campaign` and `Re-run Point` with pending text in the entry: not driven.
- The family, the 17 suites of the wider grep and the grep-named suites were not run again
  after this pass's lines (they ran green on the pass before, the table below it); the
  suites named above were.
- The user's own X server: as before; Look G1 is owed.

## Repair pass 1

After the second reading (`/home/analog/gbs15/driver/verify11_G1.md`: no HIGH; with a still
pointer both halves of the card hold) and the driver's rulings
(`/home/analog/gbs15/R11/rulings11_G1.md`, R1 to R8). **Where an older section and this one
differ, this one holds**; the sections `## Join` and `## Cards` are brought up to date in
place. The first hand-back's Tcl is kept as `/home/analog/gbs15/R11/G/c2_src` (a share folder
of links with that `ase_window.tcl`; `run1.sh <tag> <suite> c2`).

**Procs changed in this pass** (`src/ase_window.tcl`): `ase::ui::kbd_back` (its exception
for a window the user goes to is a call of the new `ase::ui::kbd_went_there`; every first
call notes the pointer's place, joined or not; it asks for the click seams).
**Procs added**: `ase::ui::kbd_went_there`, `ase::ui::kbd_clicked`,
`ase::ui::kbd_click_seams`, `ase::ui::kbd_click_seen`. **Variables added** (namespace
`ase::ui`): `kbdsince` (when the watch began; kept when a watch is joined), `kbdclick`
(an array: for a run's window, when a button was last pressed in it). **Made at run time**:
one more `<ButtonPress>` script on a run's window itself (the Simulation Log window, the
Waveforms window; added once by the watch, it stays for the window's life), and an
execution trace (`enter`) on `wviewer::strip_drag_press` and `wviewer::btn3_filter`.
(Both are asked for at EVERY first call of `ase::ui::kbd_back`, the Command window's own
road included: there the window loop skips `.ciw` and the trace loop still runs; nothing
reads a click on that road. The closing reader's F5.)
`ase::ui::populate` and `ase::ui::temp_commit` are NOT changed (R5 below). No C.
`src/startup_quiz_bank.tcl`: the question `run-key-keyboard-stays` reworded, its proof two
clauses longer. Nothing committed.

### R1: the rule, and what it holds

A run's window that is found holding the keyboard KEEPS it, and the watch ends, on one of
two signs; else the keyboard goes back (three times at most, as before):

1. **A button was pressed in that window since the watch began** (`kbdclick(<window>)`
   not older than `kbdsince`), the pointer moved or not. What "a button pressed" means (the
   closing pass, rulings C2 and C3): on the Simulation Log window buttons 1 to 3 (the
   wheel is no click); on the plot a plain or Ctrl left press and a right press (a
   middle-button press, Shift+left, Alt+left, the wheel and the Waveforms window's bar
   are not noted, and with the pointer over the plot the keys are the plot's anyway).
2. **The pointer is inside the window now and was OUTSIDE it when the watch began**
   (`kbdptr`, the pointer's place then, asked against the window as it stands now with its
   frame counted in: 16 pixels at the sides and below, 48 above).

So a window that came up over the pointer's place has the pointer "inside from the start":
no move within it, by a pixel or by more, lets it keep the keyboard; the pointer taken
into a window from outside it does; a click does either way. A watch that is joined notes
the pointer's place anew (what counts is where the pointer was before the newest window
came), and keeps `kbdsince`, so that a click made during the first watch still counts.
The first hand-back's rule was "the pointer is inside and has MOVED since the watch began":
one pixel was enough (the reader's F1), and a click with no move was not (its F5).

Where a press is seen (`ase::ui::kbd_click_seams`, asked at the start of each watch): the
window's own `<ButtonPress>` binding sees a press on any widget that lets it through (the
Simulation Log's text does). The plot's canvas ends its button bindings with `break`
(`wviewer::strip_bindings`), so a press on the plot never reaches the window's binding or
`all`: the two procs those bindings call first are watched by an execution trace instead
(`wviewer::strip_drag_press`, the left button; `wviewer::btn3_filter`, the right one: its press, its release and its double press). I
tried the window's binding alone first: row K19 stayed red. **For the join**: a neighbour
that renames one of those two procs, or stops calling it first in the canvas's binding,
turns row K19 red; the trace is put on again at the next watch when a proc of that name has
none.

"The end of the run must not inherit a wrong where-it-was from the start": the start no
longer leaves the keyboard on the log window in the reader's case (row K17 reads the end
too). What is left: a hand-over that the start's watch MISSED (later than 1.5 s) leaves the
keyboard on the log window, and the plot then leaves it there; that is in the issue's
Limits. Not built: giving the keyboard back at the END to where it was at the START when
nobody clicked in the log window meanwhile; it would also undo a switch to the log window
made by the keyboard alone, and no ruling asks for it.

| the ruling's case | row | first hand-back's code (`c2_src`) | now |
|---|---|---|---|
| the log window comes up over the pointer, one pixel of movement as it is made (the reader's U2) | K17 | RED (keyboard on the log window, during the run and after its end) | keyboard on the sheet, the run key once more answered, Ctrl-a selects; on the sheet after the end |
| a hand-over 0.4 s after the plot, the plot under the pointer: still; one pixel before it (D2) | K18 | RED (the second: keyboard on the Waveforms window) | the sheet, both |
| a click on the plot, the pointer not moved (F5) | K19 | RED (given back to the sheet) | the Waveforms window keeps it |
| the pointer taken into the plot from outside, and a click (confirm G1) | K14 | green | green |
| a joined watch takes the pointer's place of the join (the reader's sibling). A fence of the JOIN (the one line of `ase::ui::kbd_back` that notes the pointer's place at a join), not of `ase::ui::kbd_went_there` | K20 | RED (the plot kept the keyboard) | given back to the sheet |
| two runs that end close together, two session windows of the bench (R8). A fence of the JOIN of the first hand-back, not of this pass's rule | K22 | (not run on it) | keyboard on the sheet during and after |

`c2_src`: 4 FAILED (K17, K18, K19, K20), 20 passed, before row K22 was written
(`logs/r4-test_run_keyboard_stays_2121-c2.log`).

### R2 (delegated `leave`): the plot takes the keyboard from another program

Not built. The Limit of issue 2121 now says what a designer sees (the plot comes forward and
is made the active window; what was being typed in the other program stops arriving
there; the watch does nothing). Card: Delegated G5 under `## Cards`, with `cure` as the
driver's recommendation. The check for a kept question: no open issue of this copy keeps
it (the user's kept ones are 0299 and 0861, on other ground). The user's queue holds a
neighbour, not the same question: `rule` 1369 (`doc/claude/issues/1369-rdw-raise-steals-the-keyboard.md`:
the Results Display Window, "raise, but do not activate"); the card names it.

### R3 (delegated `leave`): card G3

The card names the two keys (`u` takes back a step of the Waveforms window's own undo
list; the run key is lost). **To tell the driver**: the user's queue holds two open rulings
on the same ground, both of batch 2026-11-21 item 03b: `viewer_mirror_state_keys` (with the
keyboard on a viewer's plot a key stays with that viewer wherever the pointer is; "Options:
leave; hand such a key to the window under the pointer") and
`viewer_read_only_still_reachable` (a schematic key runs in the viewer right after a
viewer opened while the pointer rests over the schematic; one of its options is "at the
end of an open hand the context back to the canvas under the pointer"). G3's `hold` is a
third answer to the same question, so it stays an open matter for the user; nothing is
built, as ruled.

### R4: Ctrl+w

Confirm G4 and the defect card O4 under `## Cards`; one line in Look G1. Rehearsed as typed
on the card's scratch workarea: 1.5 s into the run the keyboard is on the
sheet; Ctrl+w typed with nothing clicked: no box comes; the schematic window's title turns
from `xschem [3] - tb_bandgap.sch` to `xschem [3] - untitled-1.sch` (the bench's tab is
closed), the Simulation Log window stays up, the session window reads `Status: Running` and
the run goes on to `Status: Ready` on green with no background error; the run key on the
sheet that is left starts no run (the Command window:
`ase: '<the workarea>/untitled-1.sch' is not under a registered library`). 1366x768,
openbox, the user's key set; `reh/logs/g6_ctrlw_1366.txt`, steps `reh/sc/g6.tcl`.

### R5 (delegated, cure only if small): NOT built; it is not the refresh

Measured in the suite's fixture, the repaired code (`logs/r3-test_run_keyboard_stays_2121-disp.log`,
lines `say: M21`; the block was a measurement and is not in the suite): the keyboard in the
session window's `Temp` entry, one key typed and not taken, the run ends and plots.
- `q` typed (`27q`): after the end the entry reads `27`, the Command window got
  `ase: temperature must be numeric` once, the keyboard is in the entry.
- `5` typed (`275`): after the end the entry reads `275`, the keyboard is in the entry, and
  **the session's temperature is 275**: taken without Return.
The cause is not `ase::ui::populate`. I built the ruling's ten lines there first (the
refresh leaves an entry that holds the keyboard and unsent text): the row stayed red. The
entry's own `<FocusOut>` binding calls `ase::ui::temp_commit`, and the plot holds the
keyboard for a moment before the watch gives it back: the entry reads that as "left". A
cure has to tell that FocusOut from a real one (hold the commit while a watch for that
entry goes on, and make it when the watch ends on another window), in the entry's binding
and in the watch: not small, and it changes when a typed temperature is taken. The ten
lines are taken out again. Card: Delegated G6 (a defect card with this measurement). Before
the round the keyboard went to the Waveforms window for good, so the entry was left for
real and the same commit ran: older.

### R6: rows

- U2 and D2 are rows K17 and K18; F5 is K19; the joined watch K20.
- Row T1's FAIL line now starts with what its reader must do ("WHEN THIS FAILS: a proc
  began to call one of the four; name it in this row's list, and give the new door the
  watch, ase::ui::kbd_back, or a reason"). **What T1 cannot see**: it reads the bodies of
  the procs directly in `::ase::ui`, `::ase` and `::wviewer` (`info procs`): a caller in a
  child namespace of those, in `src/xschem.tcl` or any other namespace, in a binding
  script, a menu's `-command` or a timer's script is not seen.
- With no window manager the suite prints one `skip:` that names it and is green:
  `AUDIT_WM=none`: `skip: K1 … K22 W1 no window manager on this display (AUDIT_WM {none}): which
  window gets the keyboard when a window comes up is a window manager's doing, and these
  rows need one`, `OVERALL: ok (2 checks)` (`logs/r9-test_run_keyboard_stays_2121-nowm.log`;
  before this pass: 6 rows red there, the reader's run and my `logs/r4-…-nowm.log`). A window manager is taken as there when it says its name (`xprop`) or when the
  schematic window stands in a frame (its place differs from its frame's): on a machine
  with neither `xprop` nor a decorating window manager the rows skip.
- K2's text now starts "(a guard: green before the repair too, where the plot MAKES the
  Waveforms window)".

### R7: papers

The quiz question has its clause (q: "leave the pointer at rest, clear of where the
Waveforms window stands"; why: "Where the plot comes up over the pointer, the keys are the
plot's ... A click in a window that came forward keeps the keyboard there"; 238 and 400
characters against budgets of 240 and 420). The issue's Limits say R1's rule, R2's sentence,
Ctrl+w, the `Temp` entry and the missed hand-over; its Open list has five entries and the
stamp says `open=5`. Look G1 asks whether both windows STAY in front, tells where to rest
the pointer and names Ctrl+w. `## Join` names every namespace variable. The 17 suites of the
wider grep: under "What was run in this pass".

### R8: the three roads

- **Two runs that end close together**: row K22, with the bench's TWO SESSION WINDOWS (two
  states, two run directories), both started from their windows, held, and let go at once:
  two Simulation Log windows made, two plots, the second session's Waveforms window made by
  its plot; the keyboard on the sheet during and after; the second watch joined the first
  (`given back 1 time(s) at most in one watch`). **Two BENCHES were not driven** (a second
  design in the fixture needs its own schematic window or tab and the routing of part 2's
  card `keep`); the two calls differ from K22 only in which window each plot belongs to.
- **A campaign of three points and `Re-run Point`**, in the user's form: (`reh/sc/g2.tcl`, `reh/logs/g2_camp3_1366.txt`; 1366x768, openbox, the real simulator, the
  repaired code). The Campaign form with one axis of three temperatures, `Run Campaign`
  pressed in the form: before the press the keyboard is in the form; during the campaign
  and after it (`3 of 3 done — 3 ran, 0 failed`, 38 s) the keyboard is on the schematic
  WINDOW (`.`, its frame, not the sheet's canvas), no Simulation Log window was made, no
  plot came, no watch went on, the Campaign form is on top. The next key, nothing clicked:
  a plain key lands on the schematic window's frame, and Ctrl+a selects nothing in the
  sheet: **the key is lost**. That is the road of part 2's card `keep` (issue 2122: a run
  or a campaign started from the session window routes to the design), older, and not a
  door of this issue (row T1). `Results…`, the first row CLICKED, `Re-run Point` pressed
  (the rehearsal run again at 00:20 after the interruption, the row clicked as a hand
  clicks it): **the point ran again** (the Command window's last line 1.5 s after the
  press is `ase: simulation finished (exit 0)` with the log of `shard-0001`; the run was
  over within those 1.5 s, so no reading fell DURING it). The keyboard is in the Campaign
  Results window (its table) before the press, 1.5 s after it and at the end; that window
  stays on top; no Simulation Log window, no plot came forward, no watch went on. The next
  plain key lands in that window's table, and Ctrl+a selects nothing in the sheet: the
  keyboard is where the user clicked last, which is right. In the run before the
  interruption the row had been chosen without a click and the press started no run: a
  fault of my step, not of the product.

### What was run in this pass

Every start behind the guard, one process tree at a time, a private Xvfb, openbox unless
said (`logs/chain_r5.out`, `logs/chain_last.out`, `logs/chain_rest.out`). The guard waited
five times in this pass, 540 s in all (240 s before the last chain; 120, 60, 60 and 60 s during it, the load at 14 or more) (`logs/waited.txt`). No build.

**The session was interrupted at about 00:04** in the middle of the last chain, during the
fences on the `--nogui` arm. No run that was cut off is counted: the set that was under way
(the fences and the family) was run again whole from 00:11 (`logs/chain_rest.out`), and the
sets after it followed. The table takes each suite's LATER line.

**The suite, through `tests/headless/gated_xschem.sh`** (whole output: `logs/r<n>-test_run_keyboard_stays_2121-<arm>.log`):

| arm | verdict |
|---|---|
| `--nogui` | 3 checks, ALL PASS (`skip:` K1 to K22 and W1, no DISPLAY) |
| display, 1920x1080, three times on the suite as it stands (the launcher's run, `r9`, `r10`) | 25 checks, ALL PASS each time; no `skip:` line |
| display, 1366x768 (`r9`) | 25 checks, ALL PASS; no `skip:` line |
| `--logdir` (the launcher's run) | 25 checks, ALL PASS; no `skip:` line |
| display, `AUDIT_WM=none` (`r9`) | 2 checks, ALL PASS; one `skip:` line that names the missing window manager |
| the suite after its header comment was brought up to date at 00:11 (`r11`; a comment only) | `--nogui`: 3 checks, ALL PASS; display, 1920x1080: 25 checks, ALL PASS, no `skip:` line (00:41) |
| display, the first hand-back's Tcl (`c2_src`, `r9`) | 4 FAILED (K17, K18, K19, K20), 21 passed |
| display, the Tcl of before the round (`old`, `r5`, the suite one edit of row K17 earlier) | 19 FAILED, 6 passed (green: T1, K2, K9, K14, K19, Z1; K19 is a guard there: before the round a click kept the keyboard) |

Earlier in this pass, on the way: the display arm three times at 25 checks (`r5`, `r6`, `r7`)
and 1366x768 once (`r5`) with row K17 in its first form, which waited for the window
manager to put the new log window over the pointer; with `--logdir` the window manager put
it elsewhere and the row printed a `skip:` (`r5`, 24 checks). The full regression's display
lane runs with the session log on, so the row would never have run there: it now puts the
new window over the pointer itself, and runs on every arm.

The suite's display arm now takes about 125 s at 1920x1080 and about 150 s at 1366x768 at a
load of 12 (60 s in the first pass: five rows with runs were added, and each run's start
and end waits for the product's watch): under the launcher's own bound of 200 s
(`SUITE_TIMEOUT`) with less room than before; the full regression's bound is 900 s.

**Through the launcher `tests/headless/run_suites.sh`** (tag `g1`): the new suite on its
three arms, the fences, the family of the brief, the 17 suites of the wider grep that
neither the first pass nor the reader had run, and the grep-named suites of the first pass.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_run_keyboard_stays_2121` | PASS 3 | PASS 25 | PASS 25 |
| `test_issue_stamp` | PASS 102 | PASS 102 | - |
| `test_home_isolation` | PASS 123 | PASS 123 | - |
| `test_startup_quiz` | PASS 575 | PASS 660 | - |
| `test_ase_saved_results_1705` | PASS 79 | PASS 92 | - |
| `test_registered_banner_1626` | PASS 10 | PASS 10 | - |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 | - |
| `test_fluid_capture_1817` | PASS | PASS | - |
| `test_no_untitled_litter` | PASS 21 | PASS 21 | - |
| `test_ase_run_key_refused_keyboard_2068` | PASS 2 | PASS 21 | - |
| `test_ase_run_key_minimized_ciw_2013` | PASS 2 | PASS 13 | - |
| `test_ase_run_key_1764` | PASS 4 | PASS 18 | - |
| `test_run_end_back_to_pointer_window_2081` | PASS 0 | PASS 8 | - |
| `test_run_end_keeps_tab_in_view_2080` | PASS 0 | PASS 7 | - |
| `test_key_mark_own_window_2078` | PASS 0 | PASS 31 | - |
| `test_status_label_follows_tab_2079` | PASS 0 | PASS 12 | - |
| `test_altf5_ciw` | NORESULT (exit 0 — binary never reported) | PASS | - |
| `test_netlist_holds_window_1924` | PASS 17 | PASS 133 | - |
| `test_ase_campaign_while_running_1939` | PASS 13 | PASS 22 | - |
| `test_replay_door_1619` | PASS 63 | PASS 65 | - |
| `test_ac_sum_of_magnitudes_2019` | PASS 61 | PASS 61 | - |
| `test_annot_show_menu` | SKIP (self-skipped — nothing ran: SKIP needs Tk/X; the subject is a menu) | PASS 36 | - |
| `test_ase_cosim` | PASS 342 | PASS 342 | - |
| `test_ase_current_repair` | PASS 51 | PASS 54 | - |
| `test_ase_dialogs` | PASS 38 | PASS 408 | - |
| `test_ase_outputs_eval` | PASS 73 | PASS 73 | - |
| `test_ase_plot_row_cure_2023` | PASS 12 | PASS 32 | - |
| `test_ase_row_other_kind_cause_2067` | PASS 8 | PASS 15 | - |
| `test_op_annot` | PASS 486 | PASS 493 | - |
| `test_phase_own_strip_2022` | PASS 24 | PASS 45 | - |
| `test_phase_rows_plot_1986` | PASS 189 | PASS 189 | - |
| `test_reload_row_with_no_curve_2021` | PASS 19 | PASS 63 | - |
| `test_row_legend_and_value_cell_2020` | PASS 27 | PASS 46 | - |
| `test_wave_axis_undo_and_follow_1971` | PASS 30 | PASS 68 | - |
| `test_wave_expr_reattach_1734` | PASS 35 | PASS 76 | - |
| `test_wave_other_doors_no_curve_2064` | PASS 6 | PASS 50 | - |
| `test_wave_subwindows` | PASS 302 | PASS 610 | - |
| `test_ase_window` | PASS 72 | PASS 392 | - |
| `test_ase_plot_outputs` | PASS 131 | PASS 295 | - |
| `test_ase_cosim_sentence_and_tran_wrap_1949` | PASS 8 | PASS 28 | - |
| `test_annot_stale_0684` | PASS 56 | PASS 56 | - |
| `test_ase_plot_difference_1727` | PASS 53 | PASS 209 | - |
| `test_ase_replace_keeps_1765` | PASS 78 | PASS 274 | - |
| `test_wave_overlay_latest_1780` | PASS 167 | PASS 801 | - |
| `test_wave_reload_1766` | PASS 8 | PASS 43 | - |
| `test_notice_in_log_and_status_field_1970` | PASS 3 | PASS 11 | - |
| `test_one_level_netlist_says_it_2094` | PASS 15 | PASS 25 | - |
| `test_ase_status_bar_says_it_1948` | PASS 8 | PASS 48 | - |
| `test_append_plot_undo_2072` | PASS 4 | PASS 29 | - |
| `test_netlist_lacks_said_at_run_end_2011` | PASS 4 | PASS 15 | - |
| `test_ase_plot` | - | PASS 161 | - |
| `test_ase_param_row_handover_2074` | - | PASS 19 | - |
| `test_wave_empty_strip_and_undo_1945` | - | PASS 70 | - |
| `test_wave_follow_at_reload_1987` | - | PASS 36 | - |
| `test_wave_made_strip_x_2027` | - | PASS 22 | - |
| `test_ase_core` | - | PASS 696 | - |

Not PASS in the table, both on the `--nogui` arm and neither from this item:
`test_altf5_ciw` is NORESULT (`exit 0 — binary never reported`), as in the first pass and
with the Tcl of before the round (older; the suite is not registered); and
`test_annot_show_menu` prints its own SKIP there (its subject is a menu: it needs Tk).
`test_startup_quiz` is green on both arms with the question as reworded in this pass.


**The rehearsals of this pass** (as typed, 1366x768, openbox, the real simulator, 2
threads): `reh/logs/g6_ctrlw_1366.txt` (Confirm G4 and Defect O4), `g2_camp3_1366.txt` (a
campaign of three points and `Re-run Point`, with the next key), `g1_1366_min.txt` again
(Look G1's hard case on the repaired code: the new log window over the pointer in 6 of 6
readings; 3 of 3 run keys taken, the key once more answered, Ctrl+a taken 6 of 6, the
keyboard on the sheet in 6 of 6 readings). Each ended with exit 0 and no background error.

### What changed that nobody asked for, in this pass

1. A click in the Simulation Log or the Waveforms window while the watch looks keeps the
   keyboard there also when the pointer did not move (ruled, R1).
2. The pointer moved WITHIN a window that came up over it no longer keeps the keyboard
   there (ruled, R1); to keep it there, click.
3. Those two windows carry one more `<ButtonPress>` script, and two procs of the viewer an
   execution trace; neither does anything but note a time.
4. Nothing else: the Command window's watch is as it was (`from` is `.ciw`: no seam, no
   pointer rule), no sentence, no file, no line of the session log.

### What the driver must decide after this pass

1. **R3, as you asked to be told**: the user's queue holds two open rulings on the ground of
   card G3 (`viewer_mirror_state_keys`, `viewer_read_only_still_reachable`). Nothing is
   built; the card names them.
2. **R5 is NOT built**: the cause is the entry's `<FocusOut>` binding, not the refresh; the
   cure is not small. Card Delegated G6 with the measurement (a typed figure becomes the
   session's temperature at a run's end without Return).
3. **R8, two benches**: not driven; row K22 holds two runs that end together on the bench's
   two session windows. `Re-run Point` ran its point with the
   keyboard left in the Campaign Results window, no window coming forward: nothing to decide.
4. **The suite's display arm takes 125 to 150 s** (60 s before): under the launcher's 200 s
   with less room.
5. **For the join**: an execution trace on `wviewer::strip_drag_press` and
   `wviewer::btn3_filter` (P's and the viewer items' file) is how a click on the plot is
   seen; row K19 fences it.

### Time of this pass

Started 23:02 (by `date`); the product and the suite's rows were done by 23:46, when the
last chain began (the suite on its arms, the controls, the fences, the family, the suites
of the grep); the guard waited five times in this pass, 540 s in all (240 s before the last chain; 120, 60, 60 and 60 s during it, the load at 14 or more). The session was interrupted at about 00:04 and
taken up again at 00:10 with 35 minutes more: the chain's rest ran from 00:11 and ended
00:38. After 23:46 the product did not change; the suite's header comment was brought
up to date at 00:11 (rows K17 to K22 and the two skips), and the suite was run once more
after it (below). One process tree at a time, each start behind the guard; no sub-agent; no
build; the simulator copy with 2 threads in the rehearsals only.

### Gaps of this pass

- The user's own X server: as before; Look G1 is owed.
- Two benches whose runs end together (above). Quitting while a watch is alive, a second
  schematic WINDOW during a run, typing in the viewer's own bar or the Calculator: not
  driven by the reader, not by me.
- The frame's size in rule 2 is a figure (16 and 48 pixels), not read from the window
  manager: a pointer at rest just outside a wider frame, then moved into the window,
  reads as "taken into it" and the window keeps the keyboard. A click is right either way.
- A press with the middle button or the wheel on the plot is not a "click" for rule 1 (the
  canvas's own bindings for them were not looked at); the left and the right button are.
- A replay of the session log was not run (this issue writes no line).

## What is built

### "Today", measured first on the unrepaired code

**In the user's form** (look N of the tenth round, `/home/analog/gbs15/driver/look10_N.md`; its
code `b64161898` differs from this round's base by papers only): the run key on the sheet of
`tb_bandgap`, pointer at rest; a press that has to make the Simulation Log window leaves the
keyboard on it 1.5 s into the run, 20 of 20; 3 s after the end of every run that plots the
keyboard is on the Waveforms window, 32 of 32; keys typed then are lost for the sheet.

**The look card's steps as typed, with the Tcl of before** (`XSCHEM_SHAREDIR=/home/analog/g11o/src`,
1366x768, openbox; `reh/logs/g1_before_1366.txt`): 1.5 s into the first run the keyboard is on the
Simulation Log window; the run key once more adds no sentence (0 of 1); 3 s after the end it
is on the Waveforms window's frame; the next run key is not taken at all (the run key was
taken in 2 of 3 presses); Ctrl+a selects nothing in the sheet, 0 of 6; the keyboard is on
the sheet in 0 of 6 readings. The card's "Today" holds.

**My suite on the Tcl of before** (1920x1080 and 1366x768, openbox): 15 rows red at
1920x1080 with the suite as it stands (14 before row K16 was written, and the same 14 at
1366x768; the table below). Two things the card's "Today" does not say, measured there:
- **A Simulation Log window the user had MINIMIZED** takes the keyboard too when a run's
  start puts it back on the screen (row K15, `1 1 0 0 0`). Same cause; cured with it.
- **The plot that MAKES the Waveforms window** (a session whose saved state brings no
  viewer back) left the keyboard on the sheet before the repair as well, in the suite's
  fixture at both sizes (row K2 green before). In the user's form the saved state brings
  the Waveforms window up before the first run, so every plot there finds it up: that is
  the case the look measured and the case rows K3 and after hold. I did not find out which
  step of the window's making gives the keyboard back; K2 is a guard and the suite's header
  says so.

**Where the card's "Today" needs a word more** (older, not changed by this issue; the open
card G3): between the windows of xschem the POINTER decides which window a key acts on
(`handle_window_switching()` on Enter, `wviewer::key_door`). The Waveforms window that comes
forward UNDER a pointer at rest gets an Enter from the server, becomes the editor's window,
and the keys typed next are its own, whichever window has the keyboard. In the user's
layout the Waveforms window stands at +60+60 (683x652 at 1366x768, 960x918 at 1920x1080)
over the left and middle of the schematic: a pointer at rest there gives its keys to the
Waveforms window before this issue and after it. The look's pointer (canvas 700,80) and my
steps' (canvas 1100,120) rest clear of it.

### The cause, by proc

1. `ase::ui::run_started` calls `ase::ui::log_open`, which makes `<session window>.logwin`
   when it is not there; the window manager gives a window that is newly made the keyboard.
2. `ase::ui::run_finished` schedules `ase::ui::auto_plot_idle` -> `ase::ui::auto_plot` ->
   `wviewer::open`, which puts the Waveforms window on the screen a second time
   (`raise_activate_toplevel`: a withdraw and a map, then `xschem activate_window`) and calls
   `focus` on it.
3. `ase::ui::kbd_back` (issue 2068) gave the keyboard back only from the Command window, and
   only `ase::ui::ciw_front` asked it.

### What changed

- The watch takes its windows. `ase::ui::kbd_back <widget> {} 0 0 <windows>`: for a bounded
  time it looks every 50 ms where the keyboard is; found on one of `<windows>`, it is put
  back on `<widget>` (three times at most); found on any other window of xschem, the watch
  ends; in another program, nothing is done.
- A window the user goes to keeps the keyboard: the watch notes where the pointer is when
  it begins (`kbdptr`); a window of `<windows>` that holds the keyboard with the pointer
  inside it, the pointer having moved since, ends the watch (a click on the plot right
  after it came up). A window that came up under a pointer at rest does not (the look's
  hard case, the new log window over the pointer at 1366x768). Not for the Command
  window's watch, which is as it was. The first cut had no such rule: row K14 red on it
  (`c1_src`).
- `ase::ui::run_started` asks it for the Simulation Log window, only when that window was
  not on the screen before the call (made anew, or minimized: `wm deiconify` maps it again).
- `ase::ui::auto_plot_idle` asks it for the Waveforms window, only when the plot asked for
  that window (`plotfront`): a run with no row to plot, an operating point alone, a plot
  that waits for a campaign's point, Auto Plot off: no watch.
- One watch at a time, and why: a run that ends within the watch of its start (a small
  bench: well under 1.5 s) meets the keyboard on its way to the log window. Two watches
  side by side would each see the keyboard on the OTHER's window, take that for a window
  the user chose, and end; and the plot's would note the log window as "where it was". So
  a first call that finds a watch still going on takes it over: that watch's widget, its
  windows beside the new ones. Not when the caller found the keyboard on a third window
  (its widget is neither that watch's nor in one of that watch's windows): that watch is
  over. Seen: with a control copy in which a second call does not join (`c0_src`), after a
  run that ends at once the keyboard was not on the sheet, three times of three (row K11),
  and row K16 holds the joining itself.
- How long: a run window's watch looks for `ase::ui::kbd_back_ms` (1.5 s) from the call AND
  for 0.4 s after the last time it gave the keyboard back (2.7 s at the very most). The
  Command window's watch (the refused key, issue 2068) ends as it did: 0.4 s after a
  give-back, 1.5 s when the keyboard never left. Why not the same: the Waveforms window is
  handed the keyboard several times (Tk's own `focus` in `wviewer::open`, the map, the
  activation), and the first comes at once: 0.4 s after it would miss a later one on a
  slow server. (Under openbox one give-back per watch was seen in every row.)

### Measured after the change

**The look card's steps as typed** (the user's start line on a scratch workarea in a throwaway
HOME with a copy of their settings, Tip of the day on, `set num_threads=2`; a private display,
openbox; the simulator copy `/home/analog/gbs15/R9/simbin/ngspice`; `reh/typed.sh`, steps
`reh/sc/g1.tcl`, logs `reh/logs/g1_*.txt`). Each start is 3 run keys (the first of the
session; a later one; one after the log window was closed by its corner), the run key once
more during the first run, and Ctrl+a typed 6 times with nothing clicked:

| start | run keys taken | once more answered | Ctrl+a taken by the sheet | keyboard on the sheet (readings 1.5 s into a run and 3 s after its end) | the window manager's active window is the schematic window |
|---|---|---|---|---|---|
| before the repair, 1366x768, session window in view | 2 of 3 | 0 of 1 | 0 of 6 | 0 of 6 | 0 of 6 |
| 1366x768, in view | 3 of 3 | 1 of 1 | 6 of 6 | 6 of 6 | 6 of 6 |
| 1366x768, session window minimized | 3 of 3 | 1 of 1 | 6 of 6 | 6 of 6 | 6 of 6 |
| 1920x1080, in view | 3 of 3 | 1 of 1 | 6 of 6 | 6 of 6 | 6 of 6 |
| 1920x1080, session window minimized | 3 of 3 | 1 of 1 | 6 of 6 | 6 of 6 | 6 of 6 |

At 1366x768 with the session window minimized the new Simulation Log window came up over the
pointer every time (the look's F5; `pointer over .ase4.logwin.t`), and the keys were the
sheet's all the same. The windows come forward as before: the Simulation Log window was
above the schematic window in every reading, and the Waveforms window above it 3 s after
each end (it is under the schematic window right after the click that brings the schematic
window in front, as before); the readings `above the schematic window=` are the same, line
for line, in the run with the code of before and in the four runs after. After
every start: xschem ended with exit 0, no background error, sheet `modified=0`, nothing new
or changed in the tree, the workarea copy equal to the tree's, in the settings the window's
place alone (`~/.xschem/geometry`).

**The suite** (the stand-in simulator; 1920x1080, 1366x768 and with the session log on): 20
checks green on the display, 3 without one. In every watch the keyboard was given back
ONCE (`say:` lines, `given back 1 time(s)`), at both sizes: the limit of three was not
neared under openbox.

**The pointer in no sheet when the run ends** (row K13, where issue 2081 and this issue name
two windows): the pointer over the session window, nothing clicked, the keyboard on the
sheet. After the plot the editor's window is the Waveforms window's (`.x1.drw`), as issue
2081 leaves it, and the keyboard is on the sheet. A key typed then: the sheet takes it
(Ctrl-a selects its 3 objects; a plain key lands in the schematic window): the engine's rule
of issue 1720 makes the sheet current at the key.

**Time and memory**: the watch is one 50 ms timer for 1.5 s (2.7 s at the very most), each
round two or three Tk questions; nothing is allocated per round, no file is read. Not
measured further: there is no size a designer's bench changes here.

## The rows, and how each was seen red

Suite `tests/headless/test_run_keyboard_stays_2121.tcl`, registered in `hcases` and `dcases`
(each before `test_no_untitled_litter`). The stand-in simulator holds while a file is there
and then writes `tests/headless/data/calc_fixture.raw` (a transient among its plots) as the
run's result, so the run plots; no simulator is started.

Red first: the suite run with the source folder of the code before the round as
`XSCHEM_SHAREDIR` (`/home/analog/g11o/src`; this copy's binary, no C changed), on the display
arm at 1920x1080 (`logs/z-test_run_keyboard_stays_2121-old.log`: 15 failed, 5 passed; the run
before row K16 was written, `logs/a-…-old.log`: 14 and 5) and at 1366x768
(`logs/a-…-old1366.log`: the same 14 and 5), and without a display (`…-oldnogui.log`: N1 red).
Two control copies of the REPAIRED source, each a share folder of links with one file of its
own: `c1_src` (the first cut: the watch without the pointer's rule) and `c0_src` (a second
call does not join the watch that goes on).
The window manager live in every display run: Openbox (read from `_NET_WM_NAME` by the
suite's first `say:` line).

| row | what it holds | before the repair |
|---|---|---|
| N1 (both arms) | the watch with no widget, and with a window list, answers 0 and starts nothing; no plot noted | RED: `wrong # args` (no window list), no `plotfront` |
| N2 (no display) | Netlist and Run of the session starts, ends and writes its result with no error | guard (green) |
| T1 (both arms) | the callers of `ase::ui::log_open`, `ase::ui::run_started`, `ase::ui::auto_plot_idle`, `ase::ui::auto_plot` are the ones named: a campaign and Re-run Point pass no door | guard |
| K1 | first run key of a session: log window up and above the schematic window, keyboard on the sheet, a plain key lands in the schematic window, the run key once more answered, Ctrl-a selects 3 | RED: `{0 0} 1 1 0 0 0 0 1` |
| K2 | that run ends and plots, the Waveforms window is MADE: above the schematic window with its waveform; keyboard on the sheet; next keys (where the window did not come up under the pointer) | guard in this fixture (see below) |
| K3 | a later press, both windows up: during the run as before; at the end the keyboard on the sheet, keys taken | RED: after the end `0 0 0` |
| K4 | the log window closed by the user, the key: made again, keyboard on the sheet | RED: `1 1 1 0 0 0` |
| K15 | the log window minimized by the user, the key: on the screen again, keyboard on the sheet | RED: `1 1 0 0 0` |
| K5 | the session window minimized, log window not there: during and after, keys taken; the session window stays minimized | RED: `{1 1 0 0 0} 1 0 0 0 iconic` |
| K6 | Simulation > Netlist and Run, then Simulation > Run, pressed in the session window: the keyboard stays in the session window during and after | RED: during `… 0 0`, after: keyboard in `.x1` |
| K7 | the keyboard on the Command window's line, then in the Campaign form, when a run ends and plots: still there; a letter typed is in the line | RED: `1 1 1 0 0 0 1` / `1 1 1 0 0 - 1` |
| K13 | the pointer over the session window (no click), keyboard on the sheet, the run ends and plots: keyboard on the sheet, Ctrl-a selects in the sheet | RED: `… 0 0 0` |
| K14 | right after the plot the pointer taken into the Waveforms window and a click: that window keeps the keyboard | green before; RED on the first cut (`c1_src`: `1 1 1 0 0`) |
| K8 | a run that fails, log window made anew: keyboard on the sheet during; `Status: Error`, no plot, no watch after; keys taken | RED: `{1 1 0 0} 1 1 0 0 0` |
| K9 | Auto Plot off: no watch after the end; the keyboard the user puts on the Waveforms window stays | guard |
| K10 | the watch itself: gives back from the log window; a box that takes the keyboard keeps it and ends the watch | RED: `wrong # args` (the watch took no window list) |
| K11 | a run that ends at once, three presses, log window closed before each: both windows within one watch; keyboard on the sheet, keys taken | RED: three times `1 0 0 0`; RED the same on `c0_src` (no joining of watches) |
| K16 | the watch itself: a call for the Waveforms window while the log window's watch goes on and the keyboard is on the log window joins that watch (its widget the sheet, its windows both); the keyboard found on the Waveforms window goes back to the sheet | RED: `wrong # args`; RED on `c0_src`: `1 0 .x1 0 0 0` (the keyboard went to the log window) |
| K12 | two session windows on the bench: the one used last runs; keys taken; the other gets no log window, no Waveforms window | RED: `{1 1 0 0} 1 0 0 0 0` |
| W1 | the window manager's own word: its active window is the schematic window after the log window was made and after the end | RED: `0 0` |
| Z1 | no background error | guard |

K2 is a guard here, and that is said in the suite's header: in this fixture the plot that
MAKES the Waveforms window left the keyboard on the sheet before the repair too (both
sizes), while the look measured it on the Waveforms window in the user's form after a first
press. The end half's red rows are K3, K5, K6, K7, K11, K12, K13 and W1 (a Waveforms window
that is up), and the look card's steps as typed hold the first plot of a session in the
user's form (below). At 1366x768 the new Waveforms window came up UNDER the pointer in K2:
the row then reads the keyboard's place alone and says so (`say:`), because the next keys
are that window's by the pointer's rule, before and after.

`skip:` lines: without a display one line names K1 to K16 and W1 (no row of them runs
there). On the display arm none was printed in any of my runs (openbox minimizes; `xprop`
is there). K5 and K15 print a `skip:` under a window manager that minimizes nothing, W1
where `_NET_ACTIVE_WINDOW` cannot be read.

Rows that read the Command window (K1, K3, K4, K15, K5, K8, K12: the sentence `a simulation
is already running for`) were run with the session log on (`--logdir`): green.

## What was run

Every start behind the guard (`sh /home/analog/gbs15/R11/ok_to_run.sh && nice -n 15 ionice -c 3
env -u DISPLAY -u WAYLAND_DISPLAY AUDIT_DISPLAY=private …`), one process tree at a time, on a
private Xvfb with `AUDIT_WM=openbox` (the window manager live: Openbox). Scripts: `run1.sh`
(one suite through `tests/headless/gated_xschem.sh`, its whole output kept in `logs/`),
`rs.sh` and `fam.sh` (suites through `tests/headless/run_suites.sh`, one call per suite),
`reh/typed.sh` (a card's lines as typed). No build: no C was changed.

**The new suite, through `tests/headless/gated_xschem.sh`** (whole output kept:
`logs/z-test_run_keyboard_stays_2121-<arm>.log`; the earlier runs `logs/a-…`). The display
arm was run four times at 1920x1080, twice at 1366x768 and four times with `--logdir` in
the pass, green each time:

| arm | verdict (the last run, `logs/z-…`, with row K16) |
|---|---|
| `--nogui` | 3 checks, ALL PASS |
| display, 1920x1080 | 20 checks, ALL PASS |
| display, 1366x768 (`AUDIT_SCREEN=1366x768x24`) | 20 checks, ALL PASS |
| `--logdir` (the session log on) | 20 checks, ALL PASS |
| display, the Tcl of before (`old`) | 15 FAILED, 5 passed |
| display, the repaired source without the joining of watches (`c0_src`) | 2 FAILED (K11, K16), 18 passed |

Earlier in the pass, before row K16 was written (`logs/a-…`): display 19 checks green at both
sizes and with `--logdir`; the Tcl of before 14 FAILED and 5 passed at 1920x1080 and the same
at 1366x768 (`old1366`); `--nogui` with the Tcl of before 1 FAILED (N1), 2 passed; the first
cut (`c1_src`, before the pointer's rule of the watch) 1 FAILED (K14), 18 passed.

**Through the launcher `tests/headless/run_suites.sh`**, the last step: the new suite on its
three arms, the fences of COMMON.md points 15, 47 and 55, the family of the brief, and the
suites a grep of `tests/` names for the procs I changed (`kbd_back`, `kbdback`,
`run_started`, `auto_plot_idle`, `log_open`) and for runs that plot and type keys. The
figure is the suite's count of checks.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_issue_stamp` | PASS 102 | PASS 102 | - |
| `test_home_isolation` | PASS 123 | PASS 123 | - |
| `test_startup_quiz` | PASS 575 | PASS 660 | - |
| `test_ase_saved_results_1705` | PASS 79 | PASS 92 | - |
| `test_registered_banner_1626` | PASS 10 | PASS 10 | - |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 | - |
| `test_fluid_capture_1817` | PASS | PASS | - |
| `test_no_untitled_litter` | PASS 21 | PASS 21 | - |
| `test_ase_run_key_refused_keyboard_2068` | PASS 2 | PASS 21 | PASS 21 |
| `test_ase_run_key_minimized_ciw_2013` | PASS 2 | PASS 13 | PASS 13 |
| `test_ase_run_key_1764` | PASS 4 | PASS 18 | PASS 19 |
| `test_run_end_back_to_pointer_window_2081` | PASS 0 | PASS 8 | - |
| `test_run_end_keeps_tab_in_view_2080` | PASS 0 | PASS 7 | - |
| `test_key_mark_own_window_2078` | PASS 0 | PASS 31 | - |
| `test_status_label_follows_tab_2079` | PASS 0 | PASS 12 | - |
| `test_altf5_ciw` | NORESULT ((exit 0 — binary never reported)) | PASS | - |
| `test_netlist_holds_window_1924` | PASS 17 | PASS 133 | - |
| `test_ase_campaign_while_running_1939` | PASS 13 | PASS 22 | - |
| `test_replay_door_1619` | PASS 63 | PASS 65 | - |
| `test_ase_window` | PASS 72 | PASS 392 | - |
| `test_ase_plot_outputs` | PASS 131 | PASS 295 | - |
| `test_ase_cosim_sentence_and_tran_wrap_1949` | PASS 8 | PASS 28 | - |
| `test_annot_stale_0684` | PASS 56 | PASS 56 | - |
| `test_ase_plot_difference_1727` | PASS 53 | PASS 209 | - |
| `test_ase_replace_keeps_1765` | PASS 78 | PASS 274 | - |
| `test_wave_overlay_latest_1780` | PASS 167 | PASS 801 | - |
| `test_wave_reload_1766` | PASS 8 | PASS 43 | - |
| `test_notice_in_log_and_status_field_1970` | PASS 3 | PASS 11 | - |
| `test_one_level_netlist_says_it_2094` | PASS 15 | PASS 25 | - |
| `test_ase_status_bar_says_it_1948` | PASS 8 | PASS 48 | - |
| `test_append_plot_undo_2072` | PASS 4 | PASS 29 | - |
| `test_netlist_lacks_said_at_run_end_2011` | PASS 4 | PASS 15 | - |
| `test_ase_plot` | - | PASS 161 | - |
| `test_ase_param_row_handover_2074` | - | PASS 19 | - |
| `test_wave_empty_strip_and_undo_1945` | - | PASS 70 | - |
| `test_wave_follow_at_reload_1987` | - | PASS 36 | - |
| `test_wave_made_strip_x_2027` | - | PASS 22 | - |
| `test_ase_core` | - | PASS 696 | - |
| `test_run_keyboard_stays_2121` | PASS 3 | PASS 20 | PASS 20 |

Not green, and why:
- `test_altf5_ciw` without a display: `NORESULT (exit 0 — binary never reported)`. Older: the
  same with the Tcl of before (`logs/b-test_altf5_ciw-oldnogui.log`: no result line either); it is the tenth round's finding F4 of item R (the
  suite prints no result without a display) and it is in neither registration list.
- `test_startup_quiz` without a display was RED ONCE in this pass, by my question: its
  explanation was 505 characters against the bank's budget of 420 (row of the budgets). Cut
  to 401; run again on that arm: ALL PASS (575 checks); the display arm ran after the cut.

`skip:` lines of the family's suites are theirs (rows that need a display, on the arm
without one); my suite's are told under the rows.

Not run: the whole regression (the driver's); `test_wave_grid` (I did not touch
`src/wave_viewer.tcl`; its fence reads `wviewer::regenerate` call sites); the other suites
that only name `ase::ui::auto_plot` (one statement pair was added to that proc, after its
call of `wviewer::open`): of them I ran those that also plot and type keys, on the display
arm (`test_ase_plot`, `test_ase_param_row_handover_2074`, `test_wave_empty_strip_and_undo_1945`,
`test_wave_follow_at_reload_1987`, `test_wave_made_strip_x_2027`, `test_ase_core`).

**Does the watch slow a suite that plots many runs?** `test_ase_plot_outputs` on the display
arm, the same binary: 128 s with the Tcl of before, 133 s after (295 checks green in both; the load was 8.7 to 8.9): no difference beyond the noise of the machine.

**The rehearsals** (the user's form, as typed; `reh/logs/`): `g1_before_1366`, `g1_1366`,
`g1_1366_min`, `g1_1920`, `g1_1920_min` (Look G1), `g3_conf_1366` (Confirm G1, Confirm G2
and the menu entry of the schematic window), `g4_open_1366` and `g4_open_before_1366` (Open
G3), `g2_camp_1366` (a campaign and `Re-run Point`), `g5_down_1366` (the run key one level
down). Each ended with exit 0 and no
background error. The first chain of Look G1 (21:12 to 21:17) had the script's fault told
under `## Cards` and was run again whole.

## Files changed (`git status --short`)

```
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2121-after-a-run-key-the-keyboard-stays-where-it-was-at-the-start-of-the-run-and-at-its-end.md
?? doc/claude/left_1915_batch/receipts/R11-G-fix.md
?? tests/headless/test_run_keyboard_stays_2121.tcl
```

`src/ase_window.tcl` (the four procs), `src/startup_quiz_bank.tcl` (one question),
`tests/run_regression.tcl` (the suite in `hcases` and in `dcases`, each before
`test_no_untitled_litter`; `tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11g`:
two terminators, no entry twice, the bank complete, no id twice), the new suite, the new
issue file, this receipt. Nothing else; `NUMBERING.md` is not touched.

## Join

For part 2 of this item (issues 2122 to 2125), for P (`g11p`: the undo step of a plot) and for
T's part 2 (`g11t`: which analysis a run plots), who change `ase::ui::auto_plot` after this:

- **`ase::ui::auto_plot`**: my only lines are the two right after
  `if {![wviewer::open $key]} { return }`:
  `variable plotfront` and
  `set plotfront 1   ;# issue 2121: the Waveforms window was brought forward (ase::ui::auto_plot_idle asks)`.
  Keep them right after the call of `wviewer::open` that a run's plot passes. A new call of
  `wviewer::open` in that proc (another branch that brings the window forward for a run's
  plot) needs the same two lines after it, or the keyboard stays on the Waveforms window on
  that branch. A branch that returns BEFORE `wviewer::open` must not set it. Nothing else of
  that proc is mine; the plot button's road (`ase::ui::plot_outputs`) passes the same lines
  and nobody reads the flag there.
- **`ase::ui::auto_plot_idle`** is mine whole: it reads `[focus]` BEFORE
  `ase::ui::auto_plot $key run` and calls `ase::ui::kbd_back` AFTER it. A statement added
  there that brings a window forward (a box, a raise) goes BEFORE the read of `[focus]` or
  after the watch's call, never between.
- **`ase::ui::run_started`**: my lines are those between `ase::ui::touch $key` and
  `ase::ui::log_clear $key` (the names `kw2121`, `up2121`, `lw2121`). Part 2's card `keep`
  (issue 2122) holds back the raise of the schematic window in `ase::ui::route_design` /
  `ase::ui::design_window`: that runs BEFORE `ase::ui::run_started`, so "where the keyboard
  was" at the log window's making is then the session window, and the watch gives it back
  there (row K6 holds that for a run that needs no routing).
- **The namespace variables of the watch** (`ase::ui`): `kbdback` (1 while a watch goes
  on; rows wait for it), `kbdwatch` (the watch that goes on: widget, windows, timer),
  `kbdptr` (the pointer's place when the watch began or was joined), `kbdsince` (when it
  began), `kbdclick(<window>)` (when a button was last pressed in a run's window), and
  `plotfront`. A neighbour that calls `ase::ui::kbd_back` reads none of them and writes
  none; `plotfront` alone is written outside the watch, by `ase::ui::auto_plot`.
- **The procs added in the repair pass**: `ase::ui::kbd_went_there`, `ase::ui::kbd_clicked`,
  `ase::ui::kbd_click_seams`, `ase::ui::kbd_click_seen`. The last is an execution trace on
  `wviewer::strip_drag_press` and `wviewer::btn3_filter` (`src/wave_viewer.tcl`, not
  changed): the plot's canvas calls them first in its `<ButtonPress-1>` and
  `<ButtonPress-3>` bindings, with the canvas as first argument. An item that renames
  them, changes their first argument or stops calling them first turns row K19 red (a
  click on the plot with the pointer not moved): keep the call, or name the new proc in
  `ase::ui::kbd_click_seams`.
  The seams are asked for at EVERY first call of `ase::ui::kbd_back`, the Command window's
  own road (`from` is `.ciw`, issue 2068's refused run key) included: the window loop skips
  `.ciw`, the trace loop still runs; nothing reads a click on that road.
  `wviewer::btn3_filter` is bound to the right button's press, its release and its double
  press: each is noted. The window's own binding notes buttons 1 to 3 (`%b`); a turn of
  the wheel is no click.
- **For the merge with item P** (the closing reader's four points, word for word from
  `/home/analog/gbs15/driver/verify11_G1c.md`, section "For the merge with item P"; to be
  checked by reading after the merge):
  1. Two commands of exactly these names exist when a watch starts:
     `::wviewer::strip_drag_press` and `::wviewer::btn3_filter` (looked up by `info
     commands`; a missing one is skipped without a word, and the left or right click on
     the plot is then not noted: row K19 goes red for the left one, no row reads the
     right one).
  2. The FIRST argument of each is the plot's canvas, a window whose `winfo toplevel` is
     the Waveforms window that `wviewer::window_for <key>` answers (today
     `strip_drag_press {W px py state}` and `btn3_filter {W T x y b s {rx -1} {ry -1}}`).
  3. In `wviewer::strip_bindings` the canvas's `<ButtonPress-1>` script calls
     `wviewer::strip_drag_press %W …` first and for every press it takes, and
     `<ButtonPress-3>` (also `<ButtonRelease-3>` and `<Double-Button-3>`) calls
     `wviewer::btn3_filter %W …`. A press that is handled before or without that call is
     not noted (today Shift+left, Alt+left, the middle button, the wheel).
  4. The traces sit on the commands: a `proc` of the same name made anew (the file sourced
     again, a stand-in in a suite) has none until the next watch; a renamed command keeps
     its trace. Neither proc may come to be called for something that is no press of a
     button (today only the three bindings call `btn3_filter`, one binding
     `strip_drag_press`).
- **The `Temp` entry's take (the closing pass)**: `ase::ui::temp_take` (new, beside
  `ase::ui::temp_commit`) and ONE line, `catch {ase::ui::temp_take $key}`, in each of
  `ase::ui::do_run` and `ase::ui::do_run_existing` (right before the call of `ase::run` /
  `ase::run_existing`), `ase::ui::camp_run` (right before `ase::ui::camp_form_state`) and
  `ase::ui::campres_rerun` (right before it reads the session's state). An item that adds
  a door which writes a deck of the session gives it the line before the state is read.
- **`ase::ui::kbd_back`**: every call of before (`ase::ui::kbd_back $kw`, from
  `ase::ui::ciw_front`) is as it was (the same times and rule; it joins a run window's
  watch that still goes on instead of running beside it). A new caller passes its windows as the fifth argument:
  `ase::ui::kbd_back $kw {} 0 0 [list $win ...]`, with `$kw` read by `[focus]` BEFORE the
  window is brought forward. `ase::ui::kbdback` is still 1 while a watch goes on and 0
  after: rows wait for it (`t_watch_over` in the suite).
- **How a row reads where the keyboard is.** Two readings exist: Tk's `focus -displayof <w>`
  (the widget of this program that holds the keyboard, `{}` when another program has it),
  and the window manager's active window (`xprop -root _NET_ACTIVE_WINDOW`, then `WM_NAME`
  of that window against `wm title`; only under a window manager that keeps it, such as
  openbox, `AUDIT_WM=openbox`). **My rows' verdict rests on the first, and on what the next
  key DID** (the run key once more is answered in the Command window; Ctrl-a selects the
  sheet's three objects; a plain key, the left Shift key, is seen by a binding on `all` and
  the toplevel it landed in is read). Why: Tk hands a generated key to the widget
  `focus -displayof` names, as the server does with a typed one, so that reading is the one
  the next key follows; the window manager's property is written by another process a
  moment later and needs `xprop`. Row W1 alone reads the window manager's word (a `skip:`
  where it cannot be read); the `say:` lines of every row name the window manager that was
  live.
- **Helpers of the suite part 2 can use** (`tests/headless/test_run_keyboard_stays_2121.tcl`):
  `t_sheet_front` (pointer and keyboard on the sheet, the schematic window in front),
  `t_key <keysym> <state>` (a key at the pointer's place, with a time), `t_runkey`,
  `t_again` (the run key during a run: 1 when answered), `t_ctrla`, `t_lands`,
  `t_watch_over` (wait for the product's watch to end, bounded), `t_release` (the held run
  ends), `t_end` (it ends, plots, and the plot's watch is over), `t_free_spot` and
  `t_spot <widget>` (a place the Waveforms window does not cover: between the windows of
  xschem the pointer decides which window a key acts on, so a row that types a key after a
  plot rests the pointer clear of that window), `t_under <window>` (a place of the sheet
  that window covers) and `t_tremble` (one pixel), `t_wm_active_is <toplevel>`. Part 2's rows
  in that suite are named with the issue number (`S2122-…`); mine are `N*`, `T1`, `K*`,
  `W1`, `Z1`. With no window manager every `K*` row and `W1` are one `skip:` line: a new
  row that needs windows goes inside that block, or prints its own.
- **Row T1** names the procs that call `ase::ui::log_open`, `ase::ui::run_started`,
  `ase::ui::auto_plot_idle` and `ase::ui::auto_plot`. An item that adds a caller (P or T, a
  new road to the plot of a run) turns that row red on purpose: add the caller to the row's
  list, and give the new door the watch or a reason.
- **Item E** (`g11e`, `src/callback.c`): I changed nothing in `callback()`.
- **The look card** quotes the sentence `ase: a simulation is already running for
  tb_bandgap_ase.raw; stop it first (Simulation > Stop)` (issue 1389's, said by
  `ase::run_refuse`) and the status words `Status: Running` / `Status: Ready`: J's ground
  (the sentences over the status bar) is not quoted.

## The states beside the item, and what each did

| state | what it did | where |
|---|---|---|
| the first run key of a session; a later one | keyboard on the sheet during the run and after its end; next keys taken | K1, K3; the rehearsal |
| the Simulation Log window closed; minimized; up | made again / put back: the watch; up: raised, no watch | K4, K15, K3 |
| the session window minimized; in view | the same; it stays minimized | K5; the rehearsal at both sizes |
| 1366x768 and 1920x1080 | the same rows green at both; at 1366x768 the new log window comes up over the pointer (minimized) and the keys are still the sheet's | suite `1366`; rehearsal |
| a run that fails | log window made: keyboard back; `Status: Error`, no plot, no watch after the end | K8 |
| a run that does not plot (Auto Plot off) | no window forward, no watch; a window the user then goes to keeps the keyboard | K9 |
| a run that ends at once | both windows within one watch; keyboard on the sheet, three of three | K11 |
| a run from the session window (Netlist and Run, Run) | the keyboard stays in the session window during and after | K6 |
| Tools > `Netlist and Run (ASE-L)` of the schematic window | as the key: keyboard on the sheet during and after, Ctrl+a taken | rehearsal `g3_conf_1366.txt`, step 8 (the entry invoked by its label) |
| the keyboard on the Command window's line, on a form (Campaign) when the run ends | stays; a letter typed is in the line | K7 |
| a box that comes up meanwhile | keeps the keyboard; the watch ends | K10 |
| the pointer in no sheet at the end | keyboard on the sheet; the editor on the Waveforms window as before; the first key brings it to the sheet and acts there | K13 |
| the pointer taken into the Waveforms window and a click, at once | that window keeps the keyboard | K14; rehearsal `g3_conf_1366.txt` steps 4 and 5 |
| the Waveforms window comes up under a pointer at rest | keyboard given back to the sheet; the next keys are the Waveforms window's by the pointer's older rule (before and after) | K2 at 1366x768 (`say:`); the open card G3 |
| the run key one level down, in a block of the bench (a read-only sheet) | the run starts from the bench; the keyboard is on the block's sheet during the run and after its end, Ctrl+a selects there; the level is kept | rehearsal `g5_down_1366.txt` (the descent scripted) |
| a second ASE-L session window on the bench | the one used last runs; keys taken; the other gets no log window, no Waveforms window, its status word as it was | K12 |
| a campaign (2 points) from the Campaign form, in the user's form | no Simulation Log window is made, nothing is plotted, no watch; `Run Campaign` itself moved the keyboard from the form to the schematic window (older: the card `keep`, part 2) | rehearsal `g2_camp_1366.txt`; row T1 |
| `Re-run Point` in Campaign Results | no window of this issue; the keyboard stays in Campaign Results; no watch | the same |
| no display | the two doors answer at once; Netlist and Run starts, ends and writes its result | N1, N2 |
| the session log on (`--logdir`) | the same rows green; this issue writes no line and changes none | suite `logdir` |
| the Tip of the day on | it comes at the start and is closed before the steps, as the card says; a box that comes up during a watch is a third window (K10) | rehearsal |
| undo | nothing is pushed, nothing read: sheet `modified=0` after every rehearsal | rehearsal, step 8 |

Not driven: a run key from a tab that is not the design's or from a second schematic window
(the watch reads the widget that holds the keyboard, whatever sheet it shows);
`mouse_follows_focus` off (the editor then follows the keyboard, not the pointer); no window
manager (`AUDIT_WM=none`); a run directory that cannot be written (a run that does not
start passes neither door); the bench edited above a block one level down.

## What changed that nobody asked for (measured against the Tcl of before, `/home/analog/g11o/src`)

Every difference a designer could meet, Before against After:

1. **After Simulation > `Netlist and Run` or `Run` pressed in the session window, the
   keyboard stays in the session window** (before: on the log window when it had to be made,
   then on the Waveforms window). The card says so ("One thing it changes besides").
2. **The keyboard in the Command window's line or in a form when a run ends stays there**
   (before: on the Waveforms window). The card's "where it was".
3. **A Simulation Log window that was minimized** is treated as one that had to be made
   (confirm card G2).
4. **The pointer taken into the window that came forward keeps the keyboard there** (confirm
   card G1); before, the window had it anyway.
5. **The keyboard that was on the Waveforms window's CANVAS when a run ended is on the canvas
   again after the plot** (before: on that window's frame, where `wviewer::open` puts it and
   where a plain key does nothing). Not asked for; it follows from "where it was".
6. **For up to 2.7 s after a log window was made or a run's plot came forward**, a keyboard
   that arrives on that window without the pointer having been taken into it goes back
   (three times at most): a window switch by the keyboard alone (Alt+Tab) to that window in
   that time is undone once or more. Limits of the issue.
7. **The refused run key (issue 2068)**: its watch is as it was (same times, same rule; rows
   of `test_ase_run_key_refused_keyboard_2068` and `test_ase_run_key_minimized_ciw_2013`
   green on all arms). One difference in the code only: a refusal that comes while a run
   window's watch still goes on joins that watch instead of starting a second one.
8. Nothing else: the windows come forward as before (rows read the stacking), no sentence is
   added or changed, no file is read or written, no line of the session log.

## Decisions that are the user's

As they stand after the repair pass (rulings R1 to R5); each has its card under `## Cards`.

1. **Confirm G1 (built, ruled in R1): a window you go to keeps the keyboard.** A click in
   the Simulation Log or the Waveforms window while the watch looks keeps the keyboard
   there, the pointer moved or not; so does the pointer taken into the window from outside
   it. A window that came up over the pointer never keeps it by a move alone. The other
   way: the plain rule with no exception (the keyboard always goes back while the watch
   looks).
2. **Confirm G2 (built): a Simulation Log window you had minimized counts as one that had
   to be made.** The other way: only a window made anew.
3. **Confirm G4 (follows from the card, R4): Ctrl+w right after a run key is the sheet's
   key** and closes the bench's tab; before, it closed the Simulation Log window.
4. **Delegated G3 (`leave`, R3; older): the Waveforms window that comes forward over the
   pointer gets the next keys**; `u` undoes in the plot, the run key is lost. Other
   options: `hold`, `beside`. Two open rulings of the user's queue stand on the same ground.
5. **Delegated G5 (`leave`, R2; older): the plot of a finished run takes the keyboard from
   another program.** The driver's recommendation on the card: `cure`.
6. **Delegated G6 (R5: cure only if small; it is not small, NOT built; older): text typed
   into the `Temp` entry and not yet taken is taken or dropped when a run ends.**
7. **Defect O4 (older, not built; R4): Ctrl+w closes a bench's tab while its ASE-L run is
   under way, with no question when nothing is unsaved.** The driver's recommendation: ask,
   as Quit does for a run.

## Gaps I know of

- **The user's own X server was not seen.** Everything is openbox on a private Xvfb. Which
  window gets the keyboard, and when, is the window manager's: the look is owed (Look G1).
- **The watch looks for 1.5 s** (the ninth round's figure). A hand-over later than that
  leaves the keyboard on the window that came forward, as before. Under openbox every
  hand-over came within the first rounds; a loaded machine or a slow server was not forced.
  No control copy forces a late hand-over: the rows wait for the watch's end and then read,
  so a late one would be red, not silently green.
- **Why the plot that MAKES the Waveforms window left the keyboard on the sheet before the
  repair in the suite's fixture** (K2 green before) was not found; in the user's form that
  case was measured red before (the keyboard was on the log window at the run's end).
- **The states not driven** are listed under the states table.
- **Part 2's roads** (the route that brings the schematic window forward at a run from the
  session window; the run key while the editor is busy) are untouched and unmeasured here
  beyond what the campaign rehearsal shows.
- Suites of the wider grep (every suite that names `ase::ui::auto_plot`) were run only as
  listed under "What was run"; the whole regression is the driver's.

## Findings

### F1 MEDIUM (older, NOT built): where the Waveforms window comes forward over the pointer, the next keys are still not the sheet's

The card's second half says "a finished run's plot leaves [the keyboard] where it was", and
its "Today" tells of keys lost "with the pointer at rest on the sheet". The keyboard now
stays. But between the windows of xschem the POINTER decides which window a key acts on
(`handle_window_switching()` at an Enter; `wviewer::key_door` / `wviewer::foreign_key` for a
key that arrives through another canvas): a Waveforms window that is put on the screen under
a pointer at rest gets an Enter from the server, becomes the editor's window, and takes the
keys typed next, whichever window has the keyboard. In the copy of the user's settings the
Waveforms window stands at +60+60 and covers the left and middle of the schematic window
(683x652 at 1366x768; 960x918 at 1920x1080): with the pointer at rest THERE, the keys after
the end of a run go to the Waveforms window before this issue and after it (most of them do
nothing there). The look's pointer place (canvas 700,80) and mine (1100,120) are clear of
it, so both measurements read "taken". Measured as typed in the user's form at 1366x768,
the pointer left in the middle of the schematic (`reh/sc/g4.tcl`): after the repair
(`reh/logs/g4_open_1366.txt`) Ctrl+a during the run selects the sheet (before the repair:
lost, the keyboard on the log window); 3 s after the end the pointer is over the Waveforms
window's canvas, the keyboard is on the sheet, the editor's window is the Waveforms
window's, and Ctrl+a selects NOTHING in the sheet; the pointer moved onto a clear part of
the sheet, no click: Ctrl+a selects. Before the repair (`g4_open_before_1366.txt`) the same
two readings after the end. Also row K2 at 1366x768 (`say:` "came up UNDER the pointer").
The look card tells the user where to rest the pointer.
A cure is a rule of the editor's event entry, not of ASE-L: an Enter made by a window coming
up under a pointer at rest would have to leave the editor where it was until the pointer
moves, and the first move would then have to count as the Enter. About 2 to 3 hours with
its reader, in `src/callback.c` (item E's file this round); the first cut of issue 1720 that
let the keyboard win under the pointer was taken back for clicks that acted on the wrong
sheet. Card: Open G3.

### F2 LOW (older, not built; part 2's): `Run Campaign` moves the keyboard from the Campaign form to the schematic window

Measured in the user's form (`reh/logs/g2_camp_1366.txt`): the keyboard is in the Campaign
form before `Run Campaign` and on the schematic window during the campaign and after it;
the Waveforms window was the editor's current one. It is the road of the card `keep` (issue
2122, part 2): a run or a campaign started from the session window routes to the design.

### F3 LOW (the suite's fixture): the plot that MAKES the Waveforms window is not seen red by a row

Row K2 (a session whose state brings no viewer back: the first plot makes the Waveforms
window) is green before the repair in the suite's fixture, at both sizes: the keyboard was
on the sheet after it before too. In the user's form the saved state brings the Waveforms
window up before the first run, so that case does not come up there; the red rows of the
end half are the ones with the window up (K3, K5, K6, K7, K11, K12, K13, W1). K2 stays as a
guard, and its header line says so.

## What the driver must decide

1. **F1**: put the open card G3 before the user, or have the look card say (as it does) to
   rest the pointer clear of the Waveforms window. Without it the user may try the look with
   the pointer in the middle of the sheet and see the keys after the end "lost" as before.
2. **The look on the user's own X server is owed** (Look G1), whatever the suites say: file
   the `look` debt.
3. **Confirm G1 and G2** are choices I made to build (the pointer taken into a window; a
   minimized log window): keep or drop.
4. **The join**: `ase::ui::auto_plot` now holds two statements of mine after its call of
   `wviewer::open` (section `## Join`); P and T's part 2 change that proc after this.
5. Part 2 starts from this copy as it stands; `tests/headless/test_run_keyboard_stays_2121.tcl`
   has helpers for its rows.

## Time and load

Started 19:59 (by `date`). The driver's hold stood from before my start until 21:03: the guard
waited 2640 s (44 minutes; `logs/waited.txt`, one line), from 20:19:42, when my first run was
ready, to 21:03:42. Until then I read the sources and wrote the cure, the suite, the issue
file, the question and the rehearsal's scripts; nothing was started before the guard let it
through. After it every start went through the guard and none waited again (the load was 6
to 12.5 at my starts; 12.5 the highest, at one rehearsal). One process tree at a time: a
chain script starts its runs one after the other, each behind the guard. No sub-agent. No
build. The simulator was the copy `/home/analog/gbs15/R9/simbin/ngspice` with
`set num_threads=2` in the throwaway HOME, one run at a time, in the rehearsals only; the
suites use a stand-in. Nothing was written outside `/home/analog/g11g` and
`/home/analog/gbs15/R11/G/`; `/home/analog/g11o/src` was read as a share folder, never
written. The scratch workareas of the rehearsals (18 MB each, inside the throwaway HOMEs
under `reh/`) were removed by the launcher after each run.

## Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several items meet in that file)

- **A key typed after a plot goes to the window the POINTER is in, when that window is the
  Waveforms window that has just come forward.** A row that types "the next key for the
  sheet" after a run's plot rests the pointer on a place of the sheet that the Waveforms
  window does not cover (`t_spot` in `test_run_keyboard_stays_2121`), or reads what the
  pointer is over with the answer; else it is red or green by where the window manager
  put the window.
- **`event generate <w> <ButtonPress>` reaches `<w>` even where another window covers that
  place**; the real pointer, warped there, is then in the covering window. A rehearsal's
  "click on the sheet" raises the schematic window first, as a hand's click does, and
  checks `winfo containing` after it. The first runs of this item's look card clicked
  "through" the Waveforms window that the saved state brings up, and every key after it
  was that window's.
- **A plot that MAKES the Waveforms window and a plot that finds it up end differently**:
  a row about the keyboard after a plot says which of the two it drives (K2 against K3).
- **Where a run's end starts something by `after idle`**, a row that waits for it polls for
  the thing's own mark (`ase::ui::kbdback` going to 1) with a bound before it waits for
  the mark to go; a wait for "not going on" alone can pass before it began.

## Cards

| card | kind | about | its run as typed, off screen, openbox |
|---|---|---|---|
| Look G1 | look | 2121: after a run key the next keys reach the sheet; do both windows stay in front (your own X server) | `reh/logs/g1_1366.txt`, `g1_1366_min.txt`, `g1_1920.txt`, `g1_1920_min.txt`; with the code before: `g1_before_1366.txt`; after the repair pass: `g1_1366_min.txt` again |
| Confirm G1 | confirm | 2121: a click in a window that came forward keeps the keyboard there (on the plot a plain or Ctrl left press and a right press; the wheel is no click); so does the pointer taken into it | `reh/logs/g3_conf_1366.txt`, steps 3 to 5 (first pass); rows K14, K19, K23, K24 |
| Confirm G2 | confirm | 2121: a Simulation Log window you had minimized | `reh/logs/g3_conf_1366.txt`, step 6 |
| Confirm G4 | confirm | 2121: Ctrl+w right after a run key is the sheet's key | `reh/logs/g6_ctrlw_1366.txt` |
| Confirm G7 | confirm (the cure of an older fault, delegated `take`) | 2121: a temperature typed and not confirmed with Return is taken when a run is started | `reh/logs/g7_temp_1366.txt` (`reh/sc/g7.tcl`); rows K25, K26, K27; the reader's `/home/analog/gbs15/R11/Gv/c1/O_after.out`, `O_before.out` for the fault |
| Delegated G3 | delegated (`leave`) | older: the Waveforms window that comes forward over the pointer gets the next keys; `u` and the run key | `reh/logs/g4_open_1366.txt`; with the code before: `g4_open_before_1366.txt`; the reader's rows D3 |
| Delegated G5 | delegated (`leave`) | older: the plot of a finished run takes the keyboard from another program | the reader's rows A4 (`/home/analog/gbs15/R11/Gv/logs/A_after.out`, `A_before.out`); not typed by me |
| Delegated G6 | delegated (`leave`; part 2 looks at it) | older: text typed into the `Temp` entry DURING a run is taken or dropped when the keyboard leaves the entry at the run's end | the suite's fixture (`logs/r3-test_run_keyboard_stays_2121-disp.log`, `say: M21`); not typed in the user's form |
| Defect O4 | defect (older, not built) | Ctrl+w closes a bench's tab while its run is under way, with no question | `reh/logs/g6_ctrlw_1366.txt` |

EVERY CARD'S STEPS WERE RUN AS TYPED, off screen under the window manager openbox: the card's
terminal lines, verbatim, by a shell in a throwaway HOME (a copy of the user's settings as
the earlier rounds copied them: their key set, the Tip of the day on, `set num_threads=2`),
xschem through the tree's `tests/headless/gated_xschem.sh` on a private display
(`/home/analog/gbs15/R11/G/reh/typed.sh`, the tenth round's launcher with this round's guard
on its start line; the lines in `reh/typed/lines_wa.txt`; the steps pressed by
`reh/sc/g1.tcl` and `reh/sc/g3.tcl`). Menus by their labels; keys as generated events at
the pointer's place with a time; clicks as a warp, a press and a release with a time, on a
place the script first makes sure is on the screen and clear of the Waveforms window, the
schematic window raised as a click raises it. The run key is Ctrl+Alt+Shift+R and Ctrl+a
selects the whole sheet in the user's key set (pressed there: taken as the cards say).
Look G1 at 1366x768 and 1920x1080, the session window in view and minimized; the confirm
cards and the open card at 1366x768 (`reh/sc/g4.tcl` for the open card). THE FIRST RUNS OF
LOOK G1 HAD A FAULT OF THE SCRIPT, not of the product:
the click was generated on a place of the sheet that the Waveforms window covered (the
saved state brings that window up over the schematic), so the pointer rested in the
Waveforms window and the keys were that window's. That is what made step 3 of the card say
where to click, and finding F1. A campaign and `Re-run Point` were driven the same way
(`reh/sc/g2.tcl`, `reh/logs/g2_camp_1366.txt`). Every card makes its scratch workarea anew
(`~/r11try_wa`, 18 MB) and ends with its step to leave. The ledger entry for the look is the
driver's to file.

### Look G1 (issue 2121): after a run key the next keys reach the sheet, during the run and after its end (a look only your own X server can give)

What it does now: the Simulation Log window comes up when a run starts and the Waveforms
window comes forward with the plot when it ends, as before; the keyboard stays on the sheet,
so the keys you type next are the sheet's. Before: the first run key of a session left the
keyboard on the Simulation Log window, and the end of every run that plots left it on the
Waveforms window; keys typed for the sheet were lost until you clicked in it. Off screen
under the window manager openbox every key of the steps below was taken by the sheet
(four starts as typed, 1366x768 and 1920x1080, the session window in view and minimized: 12 of 12 run keys taken, the key once more answered 4 of 4, Ctrl+a taken 24 of 24; with the code before, at 1366x768: 0 of 6). Which window gets the keyboard when a window comes up is your X server's
choice, and it may hand it over later than the product looks (1.5 seconds): only your screen
can say whether the keys are taken there, and whether the Simulation Log and the Waveforms
window STAY in front of the schematic window when the keyboard goes back to it (off screen
they do; a server that brings the window it makes active to the front would put both
behind the schematic window at once). Rest the pointer where step 3 says: where the
Waveforms window comes forward over the pointer, the keys after the end are that window's
(card Delegated G3). And mind Ctrl+w: right after a run key it is now the sheet's key and
closes the bench's tab (card Confirm G4); close the Simulation Log window by its corner.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r11try_wa`
   `mkdir -p ~/r11try_wa/sim && cp -r sky130A ~/r11try_wa/`
   `ln -s "$PWD/src" ~/r11try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r11try_wa/xschem_libs_newsym`
   `cd ~/r11try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r11try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. The saved state has brought the Waveforms window up, empty, over the schematic. Click an
   empty place of the schematic that the Waveforms window does not cover, near the right edge
   of the schematic window (the click brings the schematic window in front), and leave the
   pointer there (it need not be still: let go of the mouse as you do). Press
   Ctrl+Alt+Shift+R. The Simulation Log window comes up (it may come up over the pointer)
   and stays in front; the session window reads `Status: Running` for about 8 seconds. The
   next step is done in that time (if the run ended first, close the Simulation Log window
   by its corner and do this step again).
4. Click nothing. Press Ctrl+Alt+Shift+R once more: the Command window comes in front and its
   last line reads
   `ase: a simulation is already running for tb_bandgap_ase.raw; stop it first (Simulation > Stop)`.
   Then press Ctrl+a: every device of the sheet is drawn selected. Press Escape: nothing is
   selected. If a key does nothing, the keyboard is not on the sheet: say which window has
   it, if you can tell.
5. Wait for the end of the run: `Status: Ready` on green, and the Waveforms window comes
   forward with the plot, where it stood, and stays in front of the schematic window (say
   so if it goes behind it). Click nothing. Press Ctrl+a: every device of the
   sheet is drawn selected (the Waveforms window covers a part of the sheet). Press Escape.
   (Where the Waveforms window comes up over the pointer itself, the keys are that
   window's: between the windows of xschem the pointer decides. That is older and not
   part of this look: the card `Delegated G3`.)
6. Click nothing. Press Ctrl+Alt+Shift+R again (the Simulation Log window is up this time) and
   wait for the end of the run. Press Ctrl+a: the sheet's devices are selected. Press Escape.
7. Close the Simulation Log window by its corner. Click the same empty place of the schematic
   and press Ctrl+Alt+Shift+R: the Simulation Log window is made again. Click nothing; during the
   run press Ctrl+a: the sheet's devices are selected. Press Escape. After the end of the run
   press Ctrl+a once more: selected again. Press Escape.
8. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r11try_wa`.

### Confirm G1 (issue 2121): a click on the plot right after it came up keeps the keyboard on the Waveforms window

What it does now: after the end of a run the Waveforms window comes forward and the keyboard
stays where it was. If you click on the plot at once, that window has the keyboard, whether
you moved the pointer onto it or it came up under the pointer: the product does not take
the keyboard back from a window you clicked in. The pointer taken into the window from
outside it keeps it there too. A window that came up over the pointer does NOT keep the
keyboard because the pointer moved a little within it: the keyboard goes back to the sheet.
The same holds for the Simulation Log window. What counts as a click: on the plot a plain
or Ctrl left press and a right press; on the Simulation Log window a press of the left,
middle or right button. A middle-button press, Shift+left, Alt+left, the wheel and the
Waveforms window's bar are not noted on the plot, and with the pointer over the plot the
keys are the plot's anyway; a turn of the wheel is no click on either window (over a log
window that came up under the pointer it scrolls the log and the keyboard still goes back
to the sheet). (Rows K14, K19, K23, K24, K17, K18 of the suite; the first cut gave a
click's keyboard back to the sheet, the first hand-back let one pixel of movement keep it
on the new window, and until the last pass a turn of the wheel counted as a click on the
log window.)
Other options: any button and the wheel count on the log window (as it was until the last
pass); the middle button and the modified left presses count on the plot too (not built:
the plot's own bindings take them before the seam). To undo the wheel's part: `%b` out of
the binding in `ase::ui::kbd_click_seams`.
Steps:
1. to 2. As in Look G1.
3. Click an empty place of the schematic and press Ctrl+Alt+Shift+R. Wait for the end of the
   run: the Waveforms window comes forward.
4. At once move the pointer onto the plot and click on a waveform strip. Press Ctrl+a:
   nothing is selected in the schematic (the key went to the Waveforms window, which has
   the keyboard).
5. Move the pointer back onto the schematic, to the place of step 3 (no click), and press
   Ctrl+a: the sheet's devices are drawn selected. Press Escape.
6. To leave: as in Look G1.

### Confirm G2 (issue 2121): a Simulation Log window you had minimized

What it does now: with the Simulation Log window minimized, the run key puts it back on the
screen and the keyboard stays on the sheet, as for a window that had to be made.
Steps:
1. to 2. As in Look G1.
3. Click an empty place of the schematic, press Ctrl+Alt+Shift+R and wait for the end of the
   run. Minimize the Simulation Log window (its title bar's button).
4. Click an empty place of the schematic and press Ctrl+Alt+Shift+R: the Simulation Log window
   is on the screen again. Click nothing; press Ctrl+a: the sheet's devices are selected.
   Press Escape.
5. To leave: as in Look G1.

### Confirm G7 (issue 2121; the cure of an OLDER fault, built under your delegation as `take`): a temperature typed and not confirmed with Return is taken when a run is started

Before (on the code before this round too): you click into the session window's `Temp`
entry, type a figure (`5` after the `27`: the entry reads `275`), press no Return, and
start a run with the strip's button `N&>` while the Simulation Log window is not there.
The deck was written with `.temp 27`; a moment later the new log window took the keyboard,
the entry read that as "left" and took its text: the session window said 275 beside a
result that was made at 27, with no word.
What it does now: every door that starts a run of the session takes the entry's pending
text FIRST, by the entry's own rule (what leaving the field does), before the deck is
written: the deck says `.temp 275` and the window says 275 from the start. The doors: the
strip's `N&>` and `>`, Simulation > `Netlist and Run` and `Run`, the run key, `Run
Campaign`, `Re-run Point`. A text the entry refuses (`27q`) is refused when the run is
asked, with the line `ase: temperature must be numeric`; the entry says 27 again and the
run is made at 27. With nothing pending in the entry nothing is done.
The other option: `leave` (the run is made at the old figure, and the typed one is taken
when the keyboard leaves the entry). To undo: the one line `catch {ase::ui::temp_take
$key}` at each of the four doors (`ase::ui::do_run`, `ase::ui::do_run_existing`,
`ase::ui::camp_run`, `ase::ui::campres_rerun`).
Steps:
1. to 2. As in Look G1. Close the Simulation Log window if it is on the screen.
3. Click into the `Temp` entry of the ASE-L window at the end of its figure (27), press
   Backspace twice and type 85. Press no Return.
4. Click the strip's button `N&>`. The run starts; the ASE-L window says 85 at once.
5. After the end of the run the Command window's last line names the run's log
   (`…/tb_bandgap_ase.log`). The deck lies beside it: in a terminal,
   `/usr/bin/grep -i '^\.temp' <that folder>/tb_bandgap_ase.spice` prints `.temp 85`.
6. Put the entry back: click into it, replace the figure by 27 and press Return.
7. To leave: as in Look G1.

### Confirm G4 (issue 2121): Ctrl+w right after a run key is the sheet's key

What it does now: after a run key the keyboard is on the sheet, so Ctrl+w is the sheet's
key and closes the bench's tab, as it always did after a later run key. Before, a run key
that had to make the Simulation Log window left the keyboard on that window, and Ctrl+w
closed the log window (the one key the card's "Today" named as doing something). With an
unsaved edit the box `Ask Save` comes first and `Cancel` leaves everything as it was; with
nothing unsaved the tab is closed at once (the card Defect O4). To close the Simulation Log
window: its corner, or click in it first. It follows from the card you chose; the other
way would be to leave the keyboard on the new log window as before.
Steps (on the scratch workarea of Look G1; nothing of yours is touched):
1. to 2. As in Look G1.
3. Click an empty place of the schematic near its right edge and press Ctrl+Alt+Shift+R. The
   Simulation Log window comes up.
4. Click nothing. Press Ctrl+w: no box comes; the schematic window's title reads
   `untitled-1.sch`: the bench's tab is closed. The Simulation Log window stays up and the
   run goes on to `Status: Ready`. (Before this issue the Simulation Log window closed and
   the bench stayed.)
5. To leave: File > `Quit Xschem`; in a box `Save State?` press `No`; in the second terminal
   `rm -r ~/r11try_wa`.

### Defect O4 (older, NOT built): Ctrl+w closes a bench's tab while its ASE-L run is under way, with no question

Today, before and after this issue: with nothing unsaved on the bench, Ctrl+w on its sheet
closes the tab at once, also while the bench's simulation runs; no box asks. The run goes
on to its end; the sheet left is `untitled-1.sch`, and the run key on it starts no run
(`ase: '…/untitled-1.sch' is not under a registered library`).
Since this issue it is one keystroke nearer: right after a run key the keyboard is on the
sheet (Confirm G4). File > `Quit Xschem` asks while a simulation runs; this door does not.
Steps: those of Confirm G4.
Options: `ask` (the driver's recommendation: the box that Quit shows while a simulation
runs, at this door too) / `leave`.

### Delegated G3 (older, NOT built; `leave` taken for you in this round): the Waveforms window that comes forward over the pointer gets the next keys

Today, before and after this issue: at the end of a run the Waveforms window comes forward
where it stands, and in your layout it stands over the left and middle of the schematic
(at +60+60: 683x652 on a 1366x768 screen, 960x918 on 1920x1080). When the pointer rests
there, the keys typed next are the Waveforms window's: between the windows of xschem the
pointer decides which window a key acts on, whichever window has the keyboard. Two keys
matter there: **`u` takes back a step of the Waveforms window's own undo list** (the strip
and its curve stay on the screen; the sheet is untouched), and **the run key is lost** (no
run starts, no line). `Delete`, `f`, Ctrl+a, Escape, `q` and Ctrl+w do nothing, on the sheet
or in the plot. The keyboard itself is given back to the sheet now; the keys are the
sheet's where the pointer rests clear of the Waveforms window (the look's steps), and as
soon as the pointer is back on the sheet.
Steps to see it:
1. to 2. As in Look G1.
3. Click an empty place near the right edge of the schematic (the schematic window comes in
   front of the Waveforms window). Move the pointer to the middle of the schematic, where
   the Waveforms window stood, and leave it there. Press Ctrl+Alt+Shift+R and wait for the
   end of the run: the Waveforms window comes forward over the pointer.
4. Click nothing. Press Ctrl+a: nothing is selected in the schematic.
5. Move the pointer onto a part of the schematic that the Waveforms window does not cover
   (no click) and press Ctrl+a: the sheet's devices are drawn selected. Press Escape.
6. To leave: as in Look G1.
Options: `leave` (taken: the pointer's rule is older and wider than a run; nothing of the
sheet is touched) / `hold`: a window that
comes up under a pointer at rest leaves the editor where it was until the pointer moves
(about 2 to 3 hours with its reader, about 25 lines in the editor's event entry and a band
of rows; the first cut of issue 1720 that let the keyboard win under the pointer was taken
back for clicks that acted on the wrong sheet) / `beside`: the plot of a finished run does
not put the Waveforms window over the pointer's place.
To undo `leave`: choose `hold` or `beside`; nothing was built that would have to be taken
out. Two rulings that wait in your queue are about the same rule and are best answered
together with this: `viewer_mirror_state_keys` and `viewer_read_only_still_reachable`
(`tests/headless/owed.sh show`).

### Delegated G5 (older, NOT built; `leave` taken for you in this round): the plot of a finished run takes the keyboard from another program

Today, before and after this issue: you start a run and go on typing in another program (a
terminal, a mail). When the run ends, the Waveforms window comes forward and is made the
active window: what you type next goes to the Waveforms window, not to the program you
were in. Measured by the second reader off screen under openbox, with a second program
holding the keyboard at the run's end: 3 seconds later the active window is `Waveforms …`
and the other program has no keyboard, on the code before and after, line for line. The
watch of this issue does nothing there (it gives the keyboard back only to a window of
xschem that held it).
Options: `leave` (taken) / `cure` (the driver's recommendation): when another program holds
the keyboard at a run's end, the plot is put up without asking the window manager for the
keyboard. Not built: the cure sits where the Waveforms window is opened and raised
(`wviewer::open`, `raise_activate_toplevel`), which was made so that the plot comes to the
front on your own X server, and what it does there cannot be measured here. The Results
Display Window has the neighbouring ruling in your queue (`rule` 1369: raise, but do not
activate).
To undo `leave`: choose `cure`; nothing was built.
Steps (your own screen): start a run with the run key, click in another program's window
and type there until the run ends; say where the next keys go.

### Delegated G6 (older, NOT built, `leave`; part 2 looks at it): text typed into the `Temp` entry DURING a run is taken, or dropped, when the keyboard leaves the entry at the run's end

Today, before and after this issue: you type into the session window's `Temp` entry during
a run and have not pressed Return yet. When the run ends and plots, the plot holds the
keyboard for a moment; the entry reads that as "you left" and takes what stands in it. A
figure becomes the session's temperature without Return (typed `5` after `27`: the entry
reads `275` and the temperature of the session is 275); a text that is no number is put
back (`27q` reads `27` again) with the red line `ase: temperature must be numeric`. Since
this issue the keyboard is back in the entry after it, so the keys typed next arrive
there; before, they went to the Waveforms window.
The result on the screen was made at the old figure, and the window then shows the new one
beside it, with no word. THE OTHER HALF IS CURED in the last pass (card Confirm G7): a
figure typed BEFORE the run, with the keyboard still in the entry, was taken a moment AFTER
the run had started (the new Simulation Log window took the keyboard), so the deck said
`.temp 27` under a session window that said 275; a run's doors now take the entry's text
first. This half, typed during the run, is as it was.
Options: `leave` (as it is) / `hold`: while a run's end brings the plot forward, an entry
that held the keyboard keeps its text untaken until Return or until you really leave it
(the entry's binding and the watch: about an hour with its reader; it changes when a
typed temperature is taken).
The ruling was to cure it only if small (about ten lines in the proc that refreshes): the
refresh is not the cause (those ten lines were built, did not cure it and are out again),
so nothing is built. To undo: choose `hold`.

