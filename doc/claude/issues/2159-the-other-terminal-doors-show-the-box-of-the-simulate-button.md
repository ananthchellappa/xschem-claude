# 2159 — The other doors that start the terminal program show the box of the Simulate button

**STAMP:** `v1 claim=fixed tree=3dc409451 stamped=2026-12-10 fix=taken open=1`

Item Y of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`shell-in-the-simulation-path-with-no-terminal-program-says-the-old-words` (issue 2061,
Limits; Open 1), answered `same`: "The same box as the `Simulate` button at these doors: a
title, what was not found, the ways on". Receipt:
`doc/claude/left_1915_batch/receipts/R11-Y-fix.md`.

## What a designer did and saw

On a machine with no terminal program (`terminal` is `xterm` as shipped), Simulation > `Shell
[simulation path]`, a tab's `Open circuit dir. term.` and `Open sim. dir. term.` (right click
on the tab), and Waves > `External viewer` with the viewer `Ngspice Viewer` (its command is
`$terminal -e ngspice`) showed a box with a blank title: `Can not execute 'xterm': ensure it
is available on the system. Error: couldn't execute "xterm": no such file or directory`.
Measured again on the code before the change (rows S1, S1b, S3, S4, B1, B3b, W1, W1b and L1
of the suite red on it); all four doors were pressed.

## What it does now

Each of these doors asks what Simulate asks (`simulate_no_terminal`, called by `get_shell`,
`tab_ctx_cmd` and `waves`) before it starts anything, and shows the same box in its own words:

- Simulation > `Shell [simulation path]`: a box titled `Shell [simulation path]: no terminal
  program`:
  `Shell [simulation path] started nothing: the terminal program 'xterm' was not found in any folder of PATH.`
  `Install 'xterm', or name the terminal program you have with 'set terminal' in your xschemrc.`
  (the box writes the last words with backquotes)
- a tab's `Open circuit dir. term.` and `Open sim. dir. term.`: the same, under the titles
  `Open circuit dir. term.: no terminal program` and `Open sim. dir. term.: no terminal program`;
- Waves > `External viewer`, where the viewer's command begins with `$terminal`: a box titled
  `Waves > External viewer: no terminal program`:
  `Waves > External viewer started nothing: the viewer's command opens a terminal, and the terminal program 'xterm' was not found in any folder of PATH.`
  `Choose another viewer in Simulation > Configure simulators and tools (one whose command does not begin with $terminal), or install 'xterm', or name the terminal program you have with 'set terminal' in your xschemrc.`

The first sentence says what was found, as at Simulate: `was not found in any folder of
PATH`, `is not there` (a name with a folder), `is there (<file>) and cannot be executed`; in
the last two cases the box does not say to install the program. The look is made from the
folder the door starts the terminal in (the circuit's folder, the netlist folder).

Nothing is started, the folder xschem works in is as it was, the standard error holds the same
words once, and the session log holds a comment for the press (`# Shell [simulation path]
started nothing: the terminal program 'xterm' was not found`) where it held the entry's own
words, which a replay would have pressed again.

A terminal program that is there starts as before, in the same folder, with the same words.
The Simulate button's box and words are unchanged.

In the user's form off screen each box was in view: at 1366x768 `Shell [simulation path]`
359x242+526+479, the tab's two entries 355x242+528+479, Waves > `External viewer`
342x382+534+386 (its lower edge at the screen's, as the Simulate box's); at 1920x1080 all
inside the screen. The tab menu is gone after `OK`.

Each way on was followed right after the refusal (rows S5, S6, B2, W3): the program
installed; `set terminal` to a program that is there; another viewer chosen.

## Limits

- A terminal setting that is a variable or a bracket (`set terminal {$env(MYTERM)}`) is worked
  out only when the command is started: it is not asked, and a program missing behind it says
  the old words. The same for one that starts the terminal through another program (`{env
  FOO=1 xterm}`, `{nice xterm}`): silent, as at Simulate (issue 2160, Limits).
- An empty terminal setting names no program: the old words.
- A terminal setting of several words (`xterm -geometry 100x35`) starts at `Shell [simulation
  path]` and at Simulate; at the tab's two entries it fails with the old box though the
  program is there (the whole setting is taken as one program name). Older; defect card in
  the receipt.
- `set terminal` to a program whose path holds a space (`/mnt/c/Program Files/x/term`): the
  tab's two entries start it, as before this issue (they start the whole setting as one
  program name, and the look is handed the setting as one word: rows B4). At `Shell
  [simulation path]`, Waves > `External viewer` and Simulate the same setting failed before
  this issue too (they split the setting into words): only the words changed there (`the
  terminal program '<the path up to the space>' is not there` in place of `Can not execute
  ...`).
- A netlist folder that cannot be entered AND no terminal program, at `Open sim. dir. term.`:
  the box about the terminal comes first and the error of the folder is not raised (before:
  the error of the folder). With a terminal program there the folder's error is raised as
  before.
- A viewer that reaches the terminal through its own script is started as before.
- Unix only.

## Open (the user's to decide)

1. The titles and first words name the door as its menu names it (`Open circuit dir. term.:
   no terminal program`); one title for all four (`No terminal program`) was the other way.

## Suite

`tests/headless/test_terminal_doors_no_terminal_said_2159.tcl` (both arms; the box's title
and the tab menu with a display; rows L with `--logdir`). The terminal program of the rows is
a name of the suite's own, its stand-ins are scripts in the suite's scratch folder.
