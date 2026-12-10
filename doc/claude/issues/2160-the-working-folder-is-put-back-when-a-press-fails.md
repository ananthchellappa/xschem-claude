# 2160 — The folder xschem works in is put back when a press fails

**STAMP:** `v1 claim=fixed tree=4c8391c43 stamped=2026-12-10 fix=taken open=0`

Item Y of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`terminal-started-through-another-program-says-nothing-and-a-setting-that-raises-leaves-xschem-in-the-netlist-folder`
(issue 2061, Limits), answered `folder`: "Only: xschem's working folder is put back when a
press fails". Receipt: `doc/claude/left_1915_batch/receipts/R11-Y-fix.md`.

## What a designer did and saw

Typed in the Command window: `set terminal {${HOME}/bin/x}`, then `Simulate` in the bar: the
press raises `can't read "HOME": no such variable`, and after it `pwd` answered the netlist
folder: xschem went on working there, and every relative path typed later started from there.
Simulation > `Shell [simulation path]` and Waves > `External viewer` (a viewer whose command
begins with `$terminal`) did the same. So did three doors that go to the netlist folder
around another start: Simulation > `Utile Stimuli Translate` with no stimuli file beside the
sheet (the translation raises), and Simulation > `Edit Netlist` and the tab menu's `Edit
netlist` with an editor setting that raises. Measured again on the code before the change
(rows R1, R2, R3, N1, E1, E2 and E3 of the suite red on it).

Why: these doors go to the folder the command is started in, start it and come back; the
setting was worked out between the two, and a raise there skipped the way back.

## What it does now

The folder is put back whatever the start did, at every door of this kind: `simulate` (the
Simulate button, the key, the typed `xschem simulate`), `waves` (Waves > `External viewer`),
`get_shell` (Simulation > `Shell [simulation path]`), the two terminal entries of a tab's
menu and its `Edit netlist` (`tab_ctx_cmd`; the way back to the tab in front is made too),
`edit_netlist` (Simulation > `Edit Netlist`) and `inutile_translate` (Simulation > `Utile
Stimuli Translate`). The press raises what it raised.

In the user's form off screen at 1366x768: `pwd` typed in the Command window answers
`/home/analog/g11y` before the line `set terminal {${HOME}/bin/x}`, after the bar's Simulate
and after Simulation > `Shell [simulation path]`.

The way on (the setting corrected with `set terminal`) was followed: the next press starts
the run in the netlist folder and xschem works where it worked.

## Limits

- Only the folder (the card's other option, a box for these settings, was not chosen). A
  terminal setting that starts the terminal through another program (`set terminal {env
  FOO=1 noterm}`, `{nice noterm}`) still runs nothing and says nothing: no box, the Simulate
  button's mark as after a run that failed.
- A press of Simulate that raises leaves the run's end-of-run step waiting for the next
  command xschem starts (an editor, a viewer): older, not this issue's (defect card in the
  receipt).
- On Windows the tab menu's two terminal entries start the system's own shell and were not
  touched.

## Suite

`tests/headless/test_working_folder_put_back_2160.tcl` (both arms; the tab menu's entries
with a display).
