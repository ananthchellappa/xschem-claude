# 2340 — The ERC's Info window comes up and the keyboard stays where it was

**STAMP:** `v1 claim=fixed tree=2f2021efd stamped=2026-12-17 fix=taken open=3`

Item U of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`, the second of
four small older things. The choice ("the Info window comes up and the keyboard stays in the
sheet") is the driver's, taken on the live decisions page under the user's standing words of 11
December 2026 ("keep following your recommendation on any decision point"); the user can overrule
it. The rule it follows is the user's own for the Results Display Window (issue 1340: raised, not
focused) and for the two windows a run brings forward (issue 2121). Receipt:
`doc/claude/left_1915_batch/receipts/R15-U-fix.md`; probes and logs:
`/home/analog/gbs15/R15/U/reh/`. Suite:
`tests/headless/test_info_window_keeps_keyboard_in_sheet_2340.tcl` (registered, both lists).

## What a user did and saw

A sheet with a loose wire, the pointer on the sheet, the key `n` (netlist; the Cadence key set,
tabs on, `show_infowindow_after_netlist` at its default `onerror`). The netlist is written and the
ERC's `Info window` comes up with its report. Measured with real keys on the code before, at
1366x768:

| | under openbox | with no window manager |
|---|---|---|
| after `n`: the keyboard | on the Info window | on the sheet |
| the key `w` next (the wire tool) | nothing on the sheet | the wire tool is armed |
| Escape next | closes the Info window | ends the wire tool; the Info window stays |
| letters typed after a click that met the Info window | go into the Info window's text (`quUu` at its end) | the same |

The same under openbox at the menu bar's `Netlist`, and at View > Show / Hide > `Show ERC Info
window`. Why: a window manager gives a window that is shown the keyboard, and `show_infotext`,
the one proc every netlist and every check shows the window through, showed it and did nothing
about the keyboard. With no window manager nothing hands the keyboard over, so nothing was wrong
there.

## What it does now

`show_infotext` reads which widget has the keyboard before it shows the window. Where the window
was not on the screen and a widget of XSCHEM had the keyboard, it starts the watch the tree
already has for a window that comes up by itself (`ase::ui::kbd_back`, issue 2121): for a short
time, whenever the window manager hands the keyboard to the Info window, the watch gives it back
to the widget that had it.

- **The Info window comes up, on top, and the keyboard stays where it was**: on the sheet after
  the key `n` or the menu bar's `Netlist`, in the Command window's line after a typed
  `xschem netlist -erc`.
- **The next key is the sheet's**: `w` arms the wire tool, Escape ends it and the Info window
  stays up; a click on a device, `q` and OK, Delete, `u`, `Shift-u` act on the sheet.
- **The Info window's own keys are as before once it is clicked**: a click in its text gives it
  the keyboard (the watch ends at a click outside the window that had the keyboard), a double
  click selects a word, `Ctrl-c` copies it, Escape closes the window and the keyboard is on the
  sheet again.
- **An Info window that is already up is only refreshed**, as before: no watch is begun, so a
  user who is reading in it keeps the keyboard there.

Measured after the change with real keys (`/home/analog/gbs15/R15/U/reh/logs/after2_*.txt`):

| | openbox, 1366x768 | openbox, 1920x1080 | no window manager, 1366x768 |
|---|---|---|---|
| after `n`: the keyboard | on the sheet; the Info window up and on top | the same | on the sheet |
| the key `w` next | the wire tool is armed | the same | the same |
| Escape next | ends the wire tool; the Info window stays | the same | the same |
| a click on a device, `q`, OK, Delete, `u`, `Shift-u`, `u` | each acts on the sheet | the same | not driven |
| a double click in the Info window, `Ctrl-c`, Escape | the word is copied; the window closes; the keyboard is on the sheet | the same | not driven |
| `xschem netlist -erc` typed in the Command window | the keyboard stays in its line | the same | not driven |

The rows of the suite name the window manager that was live; the rows that need one (the keyboard
goes nowhere without it) print `skip:` where none is.

## Limits

- **View > Show / Hide > `Show ERC Info window` is left as it was**: that tick is the user's own
  pick of the window, and the window it shows takes the keyboard under a window manager (measured
  after the change: the keyboard is on the Info window). So does the window XSCHEM shows at its
  start where the tick was saved on.
- **The watch is short** (the 1500 ms of `ase::ui::kbd_back_ms`). A window manager that hands the
  keyboard over later than that is not answered; none was met (openbox hands it over at once).
- **A netlist that ASE-L writes does not show the Info window** (its `xschem netlist` carries no
  `-erc`, which sets `show_infowindow_after_netlist` to `never` for that call): measured at
  Netlist > `Recreate` and Simulation > `Netlist and Run` of the ASE-L window, where the Info
  window did not come up and the keyboard stayed in the ASE-L window. Nothing was built there.
- **Symbol > `Check pin names`** shows its report through the same proc; it was read, not driven.
- **A keyboard that no widget of XSCHEM had** (another program's window in front) is not taken:
  the window is shown as before and the window manager decides.
- **The Info window comes up over the lower left of the sheet** (at 1366x768: columns 1 to 740,
  rows 254 to 710; its older place, issue 2156). A designer who goes on drawing without a
  click meets it there: a click of the wire tool that falls on the Info window is the Info
  window's, it takes the keyboard, no wire is drawn and the tool stays armed. Right of it and
  above it the next key and click are the sheet's.
- **With no window manager nothing changed**: the keyboard stayed on the sheet before the change
  and stays there after it.
- The user's own Windows X server was not measured.

## Open

1. **The View menu's tick still gives the Info window the keyboard.** The other option: the
   keyboard stays in the sheet there too, as at a netlist. To change: the same lines in
   `infowindow_follows_tick`.
2. **The mechanism is the watch of issue 2121** (`ase::ui::kbd_back`), not a copy of the Results
   Display Window's own hand-back at the first `FocusIn` (issue 1340). The watch is bounded in
   time, joins a watch a run has under way and ends at a click; the other one waits for one
   `FocusIn` however late it comes, and with no window manager it would wait until the user's own
   first click into the window and take the keyboard away from it. To change: the call in
   `show_infotext`.
3. **An Info window that is already up is refreshed and nothing is done about the keyboard.** The
   other option: raise it at every netlist that has something to say (it can lie under the
   schematic window after a click on the sheet). Not built: nothing was measured wrong there
   (the key `n` given again with the window up left the keyboard on the sheet, under openbox).
