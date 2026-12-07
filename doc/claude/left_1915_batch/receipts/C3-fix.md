# C3 — fix receipt: Netlist > Recreate reaches the session's own design window (issue 1933)

Fourth round of the batch, agent C, item 3. Copy `/home/analog/g4c` (base `2100f4ecc`),
6 December 2026. Probes and logs: `/home/analog/gbs15/R4/C/`. Nothing committed. The user's
choice on the card: "ASE-L netlists its own design window, wherever the pointer was last.
Recreate goes through the same step that Netlist and Run and Run Campaign already take."

## What the user saw, and why

**Reproduced first.** On a fixture (`probe_menus.tcl`, the code before the change through
`XSCHEM_SHAREDIR=/home/analog/gbs15/R4/C/base_src`, `logs/probe_menus.old.txt`): the
session's design open in one window, another window with another sheet current
(`ase::stack_level` answers -1), every entry of the session window's menus invoked.

```
 > Simulation > Netlist > Recreate   | lev -1->-1 | Status: Ready | why={} | err={ase: design glib/bench is not open in this window; open it via Session > Design Window first}
 > Simulation > Netlist > Display    | lev -1->-1 | Status: Ready | why={} | err={ase: no netlist yet: …/grun/bench.spice. Simulation >…}
```

and in the user's form after the change (their start line, a copy of their settings, the
bandgap bench, Load State `ngspice_state1`; `look/cmd_b1/001.out`): `after Load State:
current=.x1.drw pointer over=.x1.drw stack_level=-1 windows=2`, which is the card's state:
the Waveforms window is the current one.

**The cause.** xschem netlists the window that is current. `ase::ui::do_run` and
`ase::ui::camp_run` call `ase::ui::route_design` first, which brings the session's design
window in (`ase::ui::design_window … ifhidden`); `ase::ui::do_netlist_recreate` called
`ase::netlist` directly, and `ase::netlist` refuses a window that does not hold the design
(`ase::design_unreachable_msg`). The door had nowhere to say it but the Command window: the
status segment is written only by a run.

## THE FAMILY: every entry of the session window's menus

Listed from the menu builder (`ase::ui::build`), read proc by proc, and each invoked from
the card's state on the fixture (`logs/probe_menus.new.txt`, 40 entries; row W8 of the new
suite does the same walk and fails on any entry that leaves the Command window told that
the design is not open).

| entry | proc | the design's window |
|---|---|---|
| Simulation > Netlist and Run | `ase::ui::do_run` | `route_design` (issue 0643) |
| Campaign… > `Run Campaign` | `ase::ui::camp_run` | `route_design` (issue 1464) |
| Tools > Export for Optimizer… | `ase::ui::optexport` | `route_design` |
| **Simulation > Netlist > Recreate** | `ase::ui::do_netlist_recreate` | none before; `route_design` now |
| **Campaign Results > `Re-run Point`** | `ase::ui::campres_rerun` | none before (it calls `ase::ui::camp_netlist_text`, as `camp_run` does); `route_design` now |
| **Results > Highlight Non-Converged Nodes** | `ase::ui::conv_highlight_door` | it called `ase::with_design_current` before the routing inside `ase::ui::conv_highlight` could run, and that proc refuses a design that is not on the current window's stack; `route_design` first now |
| Session > Design Window | `ase::ui::design_window` | it is the step |
| Variables > Find in design, Find next | `ase::ui::var_find` | `ase::ui::var_find_reach` (it calls `design_window`) |
| Outputs > … > Select On Design; Results > Direct Plot | `ase::ui::select_on_design` | `design_window` |
| Results > Annotate (three entries) | the annotate procs | `ase::ui::annot_goto_design`: goes to the design's window when it is open, never opens one |
| Simulation > Run, Stop, Log; Netlist > Display | | not needed (files of the run directory) |
| the forms (Setup, Analyses, Variables > Edit…, Outputs > Save All…, Measurements…, Simulation > Options…, Convergence…, Campaign…, Results > Save…, Select…, Delete…, Session > Load State, Save State) | | not needed. What a form reads of the design it reads from the last netlist or the facts taken at it (`ase::ui::optsheet_netlist_read`, `ase::facts_netlist_text`, `ase::netlist_facts_cached`) and never netlists (issue 1435); it says in the form what it could not read |
| Tools > Waveform Viewer, Calculator | | not needed |

The brief's list, item by item: Display reads the file (no window needed; with no netlist
it now says so in the window); "the options export" is Export for Optimizer (routed
already); the facts behind the Add row of the noise sources are the cached ones
(`ase::ui::nz_build` reads `ase::facts_netlist_text`, which netlists nothing); `Detect` in
Choose Analyses and in Simulators asks the simulator, not the design; the Setup entries are
forms; Outputs from the schematic is Select On Design (routed by `design_window`).

## What changed (`src/ase_window.tcl`)

- `ase::ui::do_netlist_recreate`: `ase::ui::route_design` first; a netlister that raises
  goes through `ase::ui::door_refused`; it answers the netlist's path, or `{}`.
- `ase::ui::campres_rerun`: `route_design` after the run-in-flight refusal, before the
  netlist; a netlist that raises goes through `door_refused`.
- `ase::ui::conv_highlight_door`: `route_design` before the trip to the top level; a trip
  that raises goes through `door_refused`.
- `ase::ui::status_why`, `ase::ui::status_why_text`, `ase::ui::door_refused`,
  `ase::ui::door_done` (new): the sentence on a wrapped line over the status bar (widget
  `<session>.why`, packed like the repair banner of issue 1723), `Status: Error`, and the
  Command window as before; taken down by the next change of the status or by the same
  door when it works. **The window keeps its size while the line stands** (`pack
  propagate` off for that time, then put back). Found on the way, by reading where the
  status bar stood after the refusal: a session window nobody had sized grew by the line
  and shrank again when it went (the fixture's; the user's, restored from the saved
  geometry, did not). Row W2 now reads the window's size before and with the line.
- `ase::ui::set_status`: takes the line down first.
- `ase::ui::route_design`: its two refusals go through `door_refused` (so they are in the
  window for every door that takes the step).
- `ase::ui::design_window`: its refusal goes through `door_refused`.
- `ase::ui::lbl_design_unresolved` (new): the sentence for a design the libraries do not
  resolve, with the design's name and what to do. It replaces `ase: cannot resolve the
  session's design cellview` in `route_design` and `design_window`.
- `ase::ui::view_netlist`: with no netlist, `door_refused` with the sentence it already had
  (it names Recreate); when it shows one, `door_done`.

`ase::with_design_current`, `ase::hier_ascend_to`, `ase::netlist`, `ase::campaign_step`
and `ase::run_deck` were not edited.

## Rows, and how each was seen red

`tests/headless/test_ase_recreate_own_window_1933.tcl`, in both lists of
`tests/run_regression.tcl`. Red = the suite run on the code before the change
(`logs/1933_gui_RED.txt`, `logs/1933_nogui_RED.txt`).

| row | what it reads | on the code before |
|---|---|---|
| W0 | the card's state on the fixture | holds (it is the fixture) |
| W1 | Recreate from the menu, twice: the file, the Command window, the status, the other window and its file | `{0 {Status: Ready} {} 0 1}` twice: the card |
| W2 | Display with no netlist (the status, the sentence, the status bar on the screen, the window's size); after Recreate | status stayed Ready, no sentence; the size part was seen red on this change before the window was held, on both screens: `{1 0}`, the status bar on the screen and the window larger (the log of that run was overwritten by the passing one, `logs/1933_last_*.txt`) |
| W3 | a session naming a cell the libraries do not have: Recreate, Session > Design Window; the design named again | no `Status: Error`, no sentence |
| W4 | the sentence in a narrow window; a run that starts | no line |
| W5 | `Re-run Point` from the other window | `{done 2 2 1 {}}`: not re-run, the Command window told |
| W6 | Highlight Non-Converged Nodes from the other window | `{0 1 {}}`: not lit, the Command window told |
| W7 | Netlist and Run from the other window | holds (it took the step already) |
| W8 | every command of the menus from the card's state | `{Simulation > Netlist > Recreate}` |
| H1 | no display: the door answers the path | red (it answered nothing) |
| H2 | no display: a design that cannot be found | red (the old sentence) |

W1 and W7 also read that the other window still holds its sheet, that its file's time is
unchanged and that no autosave file stands beside it.

## In the user's form

Session `b1` (`look/steps/004.tcl`, `004b.tcl`; outputs `look/cmd_b1/004.out`, `004b.out`),
1920x1080, openbox. The pointer was put over the Waveforms window before each press, as
after Load State:

```
card's state: current=.x1.drw stack_level=-1 pointer over=.x1.drw titles: main={xschem [3] - tb_bandgap.sch} waves={Waveforms tb_bandgap ((unsaved))}
FIRST Recreate from the card's state: netlist after 618 ms: 1 status={Status: Ready} why={} current=.drw sheet=tb_bandgap.sch modified=0
CIW tail: ase: netlist written: /home/analog/gbs15/R4/C/look/rd_b1/tb_bandgap.spice
again: current=.x1.drw stack_level=-1
SECOND Recreate: netlist after 522 ms: 1 status={Status: Ready} why={} titles: main={xschem [3] - tb_bandgap.sch} waves={Waveforms tb_bandgap ((unsaved))}
the Waveforms window still there: 1 windows=2 ; autosave files beside the bench: 0
```

Display before any netlist, in the same session (`look/cmd_b1/004.out`): `status={Status:
Error} why={ase: no netlist yet: /home/analog/gbs15/R4/C/look/rd_b1/tb_bandgap.spice.
Simulation > Netlist > Recreate.}`, the line at `y=1001..1027` and the status bar at
`y=1029..1053` of a 1080-line screen. On 1366x768 (`look/cmd_b2/004.out`): the line at
`y=573..599`, the status bar at `y=601..625`, both inside the screen; and with the final
code, the pointer over the Waveforms window (`look/cmd_b3/004c.out`): `card's state:
current=.x1.drw stack_level=-1`, then `Recreate from the card's state: netlist after 505
ms: 1 status={Status: Ready} why={} current=.drw`. And after the last edit (the window
keeps its size while the line stands), session `b4`, 1366x768 (`look/cmd_b4/003d.out`,
`004d.out`):

```
before: session window 1047x546+317+0 status bar x=318 y=575..599 of 1366x768 IN status={Status: Ready}
Display with no netlist: status={Status: Error} why={ase: no netlist yet: …/.xschem/simulations/tb_bandgap.spice. Simulation > Netlist > Recreate.}
  with the line: session window 1047x546+317+0 (same as before: 1) why x=318 y=527..573 of 1366x768 IN status bar x=318 y=575..599 of 1366x768 IN
card's state: current=.x1.drw stack_level=-1 status={Status: Error} why={ase: no netlist yet: …}
Recreate from the card's state: netlist after 966 ms: 1 status={Status: Ready} why={} current=.drw
  session window 1047x546+317+0 status bar x=318 y=575..599 of 1366x768 IN
```

How the sessions were started is in `C1-fix.md`.

## What changed that nobody asked for

Measured against the code before (`probe_menus` old and new, the suites on both):

- **A line over the status bar**, new in the session window, whenever one of the doors
  above does nothing. It also appears for Netlist and Run, `Run Campaign` and Export for
  Optimizer when the step fails (they showed `Status: Error` alone).
- **Display with no netlist turns the status to `Status: Error`** (it stayed as it was).
- **Session > Design Window that cannot find the design turns the status to `Status:
  Error`** and says a new sentence (it said `ase: cannot resolve the session's design
  cellview` in the Command window alone).
- **Recreate, when it works after its own refusal, puts the status back to the resting
  `Ready`** (`ase::ui::door_done`). A status that is about a run, with no sentence over
  it, is not touched: after a failed run `Status: Error` stays through a Recreate, as
  before.
- **Recreate, `Re-run Point` and the highlight, pressed while another window is the
  current one, bring the design's window to the front and give it the keyboard**
  (`ase::ui::raise_window_entry`: `raise`, `xschem activate_window`, `focus`), re-map it
  when it is hidden, and open the design read-only when no window holds it. It is what
  the step does for Netlist and Run and `Run Campaign`, and what the user's answer names;
  a designer will notice it most at `Re-run Point`, where the schematic can come up over
  the Campaign Results window. With the design's window already current nothing is
  raised (the step is not taken).
- The window current after Recreate is the design's (it was whichever the pointer had
  been over). The other window keeps its sheet and its title (measured above).

Undo: no step of this item edits a sheet. Not measured beyond `modified=0` after Recreate
in the user's form and the unchanged file times of rows W1 and W7.

## Decisions that are the user's

1. The line over the status bar (its place, and that it shortens the panes while it
   stands). Other ways: inside the status segment (cut in a narrow window), or a dialog.
2. Display with no netlist as `Status: Error`. Other way: leave Display as it was.
3. The words of the sentence for a design the libraries cannot find.

## New defects met beside the item (not cured)

- **The doors that fail for another reason still say so in the Command window alone**, with
  the status as it was: `ase::ui::optexport` (`Export for Optimizer failed: …`, a directory
  it refuses), `ase::ui::campres_rerun` with no point selected (`ase: select a point in the
  table first`), `ase::ui::var_find` when it cannot reach the design, `ase::ui::camp_stop`
  with no run. To see one: Tools > Export for Optimizer…, pick a directory it refuses.
  `ase::ui::door_refused` is there for them.
- **The first refusal of `route_design` reads `Session > Design Window did not open it`**
  and names no further cure (older sentence, issue 0643 D5).

## What is left

Nothing of the item. Files: see `C1-fix.md`.

## Close pass

After the second reader (`/home/analog/gbs15/driver/verify_C.md`), on top of the checkpoint
`f0671bdbf`, left uncommitted; 6 December 2026, from 16:51. What the three receipts share
(the runs, the user's form) is in the section "Close pass" of `C1-fix.md`.

**R3, the three entries that ended `Status: Ready` having done nothing** (the reader's
finding 3, from the card's state):

| entry | before | now |
|---|---|---|
| Results > Highlight Non-Converged Nodes, no run made yet | `ase: this session has no run log to read` in the Command window, `Status: Ready` | `ase::ui::door_refused`: `Status: Error` and, over the status bar, `ase: this session has no run log to read: run the bench first (Simulation > Netlist and Run)` (`ase::ui::lbl_hilite_nolog` got the cure) |
| Variables > Find in design, no variable selected | `ase: Find in design — select a variable in the Design Variables pane first` in the Command window, `Status: Ready` | the same sentence through `ase::ui::door_refused` (`ase::ui::var_find`). By hand the menu greys the entry with nothing selected; this arm is the key, a script, or the entry invoked without its menu posted |
| Simulation > Stop, nothing running | `ase: no simulation running for this session`, `Status: Ready` | LEFT AS IT IS: nothing failed and nothing was asked to be made; `Status: Ready` already says that nothing runs, and `Status: Error` over a session with nothing wrong would be the false statement. The Command window still says it |

The highlight's other quiet arm, `ase: the last run reported no node that failed to
converge`, is an answer and not a refusal, and was left.

Row W9 of `test_ase_recreate_own_window_1933` (new): the three entries from the card's
state before any run. On the checkpoint (`preclose_src`): the first two read `Status:
Ready` with no line; the Stop part holds on both.

**Text only:** the reader's finding 4 (the step takes the keyboard from a dialog field,
raises the schematic over the session window and brings back an iconified schematic, now
also for Recreate, `Re-run Point` and the highlight) is item 4 of issue 1933's Open list,
with the other way (reach the design's window without raising it); the stamp reads
`open=4`.

Runs after the last edit: `test_ase_recreate_own_window_1933` 10 checks on a display at
both screen sizes and 2 without one; the whole list in `C1-fix.md`.
