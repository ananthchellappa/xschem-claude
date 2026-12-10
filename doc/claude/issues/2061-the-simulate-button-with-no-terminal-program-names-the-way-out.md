# 2061 — The Simulate button with no terminal program names the way out

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=2`

Item M of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`simulate-button-with-no-terminal-program-says-a-raw-can-not-execute` (found beside issue 1998),
answered `say`: "The box gets a title and says what to do: choose another simulator in
Simulation > `Configure simulators and tools`, or install the terminal program the setting
names." Receipt: `doc/claude/left_1915_batch/receipts/R10-M-fix.md`.

## What a designer did and saw

The first simulator of the list as it ships opens a terminal window for ngspice
(`$terminal -e {ngspice -i "$N" -a || sh}`, with `terminal` set to `xterm`). On a machine with
no terminal program a press of Simulate started nothing and brought a box with a blank title:
`Can not execute 'xterm -e {ngspice -i ".../tb_bandgap.spice" -a || sh}': ensure it is
available on the system. Error: couldn't execute "xterm": no such file or directory`. It named
no way on. Measured again on the code before the change (row T1b of the suite: the box has no
title and those words; without a display the standard error holds `Proc execute error:
couldn't execute ...`).

## What it does now

Before it starts anything, Simulate asks whether the simulator's command, as the setting writes
it, begins with `$terminal`, whether the terminal setting's first word is a plain name, and
whether a file of that name can be executed: in a folder of `PATH`, or, for a name with a
folder in it, at that place (`simulate_no_terminal`, asked by `simulate`). The look is made
from the folder the command is started in, the netlist folder, so a terminal that lives there
(`./myterm`, or a `.` in `PATH`) is found; xschem's own working folder is not changed by it. If none can, nothing
is started and a box titled `Simulate: no terminal program` says:

`Simulate started nothing: the simulator's command opens a terminal, and the terminal program
'xterm' was not found in any folder of PATH.`

`Choose another simulator in Simulation > Configure simulators and tools (one whose command
does not begin with $terminal), or install 'xterm', or name the terminal program you have with
'set terminal' in your xschemrc.` (the box writes the last words with backquotes)

The first sentence says what was found. For a name with a folder that is not there: `... the
terminal program '/opt/x/xterm' is not there.` For a file that is there without the execute
bit: `... the terminal program 'xterm' is there (/opt/x/xterm) and cannot be executed.` In
these two cases the box does not say to install the program: it names the other simulator and
`set terminal`.

The box is the one Simulate always used for a command it could not start: in front of the
schematic window, also with the Tip of the day up, with its `OK` in view at 1366x768 and at
1920x1080 (357x362; measured in the user's form). Without a display the sentences go to the
standard error. The Simulate button is not marked as running, no run is under way for a Quit to
ask about, the simulator in use is the one it was, and the session log holds a comment for the
press (`# Simulate started nothing: the terminal program 'xterm' was not found`), not the
button's own words.

Each way on was followed right after the refusal:

- another simulator: Simulation > `Configure simulators and tools`, the round button of the row
  `Ngspice batch`, `Accept, no Save and Close`; the next press starts ngspice (in the user's
  form; no `simrc` is written);
- the program installed: the next press starts the run in it (`PATH` is read at every press);
- `set terminal <a program that is there>`: the next press starts the run in that one.

Every other failure to start says what it said, in the box with no title: a simulator program
that is not there, and a command that names a missing terminal program by its own name.

## Limits

- Only the Simulate door (the button, the key that simulates, a typed `xschem simulate`): the
  other doors that start the terminal program say the old words when it is missing:
  Simulation > `Shell [simulation path]` and a tab's `Open circuit dir. term.` and `Open sim.
  dir. term.`
  (`Can not execute 'xterm': ensure it is available on the system. ...`, blank title), and the
  Waves button where its viewer's command begins with `$terminal`.
  Since issue 2159 these doors show the same box in their own words.
- The command is read as the setting writes it: one that reaches the terminal through another
  variable or a script of its own is started as before and says the old words when it fails.
- A terminal setting whose first word holds a `$` or a `[` (`set terminal {$env(MYTERM)}`, a
  bracket) is worked out only when the command is started: it is not asked, the run starts
  as it always did, and a program that is missing behind it says the old words.
- A link on a folder of `PATH` whose target is not there is told as a program that is not
  there: `was not found in any folder of PATH ... or install`. The program is not there; the
  words stand.
- A terminal setting that starts the terminal through another program (`{env FOO=1 xterm}`,
  `{nice xterm}`) is not asked: with the terminal missing behind it a press says nothing and
  runs nothing; and a setting that raises when it is worked out (`{${HOME}/bin/x}`) leaves
  xschem working in the netlist folder. Both older, the same before this issue: defect card
  O11 of the receipt.
  Since issue 2160 the folder is put back; such a setting is still silent.
- A terminal setting with a folder (`/opt/x/xterm`) is asked as a file. A program that has
  the execute bit and cannot run on this machine is started and fails as before. An empty
  terminal setting names no program: the old words.
- On the bench of the look step the run that then starts ends with `Failed: ngspice -b ...
  unknown subckt ...` in its `View data` window: the editor's own netlist of that bench names no
  model library (the bench is run from ASE-L, which adds it). Older, not this issue's.
- Unix only; on Windows the shipped command opens no terminal.

## Open (the user's to decide)

1. The same words at the other terminal doors (`Shell [simulation path]`, the tab's two
   entries, the Waves button). Built: issue 2159.
2. The card's option `batch` was not chosen: where no terminal program is found, Simulate could
   start the batch simulator by itself.

## Suite

`tests/headless/test_simulate_no_terminal_said_2061.tcl` (both arms; the box's title with a
display; rows L with `--logdir`). The terminal program of the rows is a name of the suite's
own, its stand-ins are scripts in the suite's scratch folder: nothing is installed.
