# 1933 — Netlist > Recreate reaches the session's own design window, wherever the pointer was last

**STAMP:** `v1 claim=fixed tree=2100f4ecc stamped=2026-12-06 fix=taken open=4`

An item of the fourth round of the batch `doc/claude/left_1915_batch/`. Receipt:
`doc/claude/left_1915_batch/receipts/C3-fix.md`; probes and logs: `/home/analog/gbs15/R4/C/`.

## What a user did and saw

ASE-L on a bench, Session > Load State. The pointer was last over the Waveforms window,
which xschem then takes as its current window. Simulation > Netlist > `Recreate`, twice:
no netlist file after 20 and after 10 seconds, ASE-L's status line read `Status: Ready`,
and only the Command window said `ase: design sky130_tests_ase/tb_bandgap is not open in
this window; open it via Session > Design Window first`. With the pointer moved over the
schematic first, the same `Recreate` wrote the netlist in 0.6 seconds
(`/home/analog/gbs15/driver/try_cards2_rehearsal.md`, "Looks wrong", B). A form that reads
the netlist, such as the note of Simulation > `Campaign…`, then went on describing a bench
that had none.

The user's answer of 6 December 2026: "ASE-L netlists its own design window, wherever the
pointer was last. Recreate goes through the same step that Netlist and Run and Run Campaign
already take."

## Why

xschem netlists the window that is current, and that is the one the pointer was over last.
Netlist and Run and `Run Campaign` first bring the session's design window in
(`ase::ui::route_design`); `ase::ui::do_netlist_recreate` called the netlister directly,
and the netlister refuses a window that does not hold the design. The refusal went to the
Command window alone, because that door had no other place to say it.

## What it does now

- **Recreate takes the step.** It brings the session's design window in and netlists it,
  wherever the pointer was last. The window the pointer was over keeps its sheet and is
  not written to.
- **Two more doors took no step and now do** (same cause, found by reading every door of
  the menus and by invoking each from the card's state):
  - `Re-run Point` in the Campaign Results window. It netlists as `Run Campaign` does, and
    with the pointer last over another window it re-ran nothing.
  - Results > Highlight Non-Converged Nodes. It went to the design's top level before it
    looked for the design's window, and lit nothing.
- **A door that does nothing says so in the session window.** Three things happen
  (`ase::ui::door_refused`): the sentence in the Command window, as before; the status
  reads `Status: Error`; and the sentence stands on a line of its own over the status bar,
  wrapped to the window's width (`ase::ui::status_why`). The line goes when the status next
  changes (a run that starts or ends) and when the same door then works. The doors that
  use it:
  - the step itself, for Recreate, Netlist and Run, `Run Campaign`, `Re-run Point`, Export
    for Optimizer and the highlight: when the design's window cannot be opened, `ase: design
    <cell> is not open in this window; Session > Design Window did not open it`, and when
    the libraries have no such cell, `ase: cannot find the schematic of this session's
    design glib/gone in the libraries: put its file back, or name the design in Setup >
    Design…` (it used to read `ase: cannot resolve the session's design cellview`);
  - Session > Design Window, with that second sentence;
  - Recreate, when the netlister itself refuses;
  - Simulation > Netlist > Display with no netlist yet: `ase: no netlist yet: <file>.
    Simulation > Netlist > Recreate.`
- **Two more entries say why in the session window** (the close pass): Results > Highlight
  Non-Converged Nodes with no run made yet, `ase: this session has no run log to read:
  run the bench first (Simulation > Netlist and Run)`; Variables > Find in design with no
  variable selected, `ase: Find in design — select a variable in the Design Variables pane
  first`. Simulation > Stop with nothing running is left as it was: nothing failed, the
  status already reads `Status: Ready`, and the Command window says `ase: no simulation
  running for this session`.
- **Recreate answers the path of the netlist it wrote**, or nothing when it wrote none, so
  a script can tell the two apart.

Every entry of the session window's menus, and how it reaches the design:

| entry | the design's window |
|---|---|
| Simulation > Netlist and Run (also the `N&>` button and the run key) | the step, since issue 0643 |
| Simulation > `Campaign…` > `Run Campaign` | the step, since issue 1464 |
| Tools > Export for Optimizer… | the step |
| Simulation > Netlist > Recreate | the step, since this issue |
| Campaign Results > `Re-run Point` | the step, since this issue |
| Results > Highlight Non-Converged Nodes | the step, since this issue |
| Session > Design Window | it is the step |
| Variables > Find in design, Find next | their own way in (`ase::ui::var_find_reach`), which says in the Command window why it could not |
| Outputs > To Be Saved, To Be Plotted > Select On Design; Results > Direct Plot | Session > Design Window's proc |
| Results > Annotate (three entries) | they go to the design's window when it is open and never open one |
| Simulation > Run, Stop, Log, Netlist > Display | not needed: they read the files of the run directory |
| Simulation > Options…, `Campaign…`, Convergence…; Analyses > Choose…, List; Outputs > Save All…, Measurements…; Setup (five entries); Variables > Edit…; Results > Save…, Select…, Delete…; Session > Load State, Save State | not needed: forms. Where a form shows something read from the netlist (the options preview, the Campaign note, the Add row of the noise sources, Add from Schematic…) it reads the last netlist and never makes one, and says in the form what it could not read |
| Tools > Waveform Viewer, Calculator | not needed |

## Rows

`tests/headless/test_ase_recreate_own_window_1933.tcl`, registered on both arms. The card's
state is made on a fixture: the session's design open in one window and another window,
with another sheet, current.

- W9 (the close pass): the highlight with no run log, Find in design with nothing
  selected, Stop with nothing running, from the card's state.
- W0 the state; W1 Recreate from the menu, twice (the file, the Command window, the status,
  the other window and its file untouched, no autosave file beside it); W2 Display with no
  netlist, then after Recreate; W3 a session that names a cell the libraries do not have
  (Recreate and Session > Design Window), then the design named again; W4 the sentence in a
  narrow window and when a run starts; W5 `Re-run Point`; W6 the highlight; W7 Netlist and
  Run still takes the step; W8 every command of the menus invoked from the card's state,
  none of which may leave the Command window told that the design is not open.
- H1 and H2, with no display: what a script sees of the door (the path it answers; the
  sentence of a design that cannot be found). With no display there is one sheet and the
  netlister loads the design itself, so the card's state needs the display arm.

Seen red on the code before the change (`/home/analog/gbs15/R4/C/logs/1933_gui_RED.txt`,
`1933_nogui_RED.txt`): W1 to W6, W8, H1, H2. W1 there reads as the card: no file, `Status:
Ready`, the Command window told. W0 and W7 hold on both.

## Limits

- The step, when another window was the current one, brings the design's window to the
  front and gives it the keyboard, re-maps it when it is hidden and opens the design,
  read-only, when no window holds it (as Netlist and Run always did, issues 0616 and
  1761). After `Re-run Point` the schematic can therefore stand over the Campaign Results
  window. A design
  inside a block that is being edited is reached by the trip to the top level, which
  another item of this round looks after.
- The doors that fail for a reason other than the design's window still say so in the
  Command window alone, unless they already set the status: a refused Export for
  Optimizer, `select a point in the table first`, a Find in design that cannot reach the
  design, the highlight when the last run reported no node that failed to converge (an
  answer, not a refusal) (receipt, "What is left").
- With no display (a script, `--nogui`) nothing changes but the door's answer and the
  sentence for a design that cannot be found.

## Open (the user's to decide)

1. **The line over the status bar.** New in the session window: it appears with `Status:
   Error` and makes the window's panes one line shorter (two when it wraps) while it
   stands. The other ways: the sentence inside the status segment (it is cut in a narrow
   window), or a dialog (it has to be dismissed).
2. **Display with no netlist now turns the status to `Status: Error`** with the sentence
   that names Recreate. Before, the status stayed as it was and only the Command window
   said it. The other way: leave Display as it was, since nothing failed that the user
   cannot see (no window came up).
3. **The words** of the sentence for a design the libraries cannot find, quoted above.
4. **What the step does to the windows, now also for Recreate, `Re-run Point` and the
   highlight** (the second reader's measurement, `/home/analog/gbs15/R4/Cv/logs/d1366.txt`,
   lines `B before`, `B after`, `I …`; the build before does the same for Netlist and Run,
   `logs/do1366.txt`). With another window current, Recreate takes the keyboard from a
   field of an ASE-L dialog (the next keys go to the schematic, where single letters are
   commands), raises the schematic's window above the session window and its dialog, and
   brings back a schematic window the user had iconified. No window is moved or resized.
   It is the step the user's answer names. The other way: reach the design's window for
   the netlist without raising it or giving it the keyboard, for Recreate, `Re-run Point`
   and the highlight, or for every door.
