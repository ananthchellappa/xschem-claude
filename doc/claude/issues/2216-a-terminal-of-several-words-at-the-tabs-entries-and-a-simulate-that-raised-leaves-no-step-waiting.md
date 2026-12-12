# 2216 — A terminal of several words works at a tab's two entries, and a Simulate that raised leaves no step waiting

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=2`

Item XA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `four-older-small-faults-met-beside-the-terminal-and-the-exports` of the batch's
decision page, answered `two` ("Cure the first two") under the user's words of 2026-12-10,
"just go with your recommendation for all". First written down as the cards Y-D2 and Y-D3 of
the eleventh round's item Y. Receipt: `doc/claude/left_1915_batch/receipts/R12-XA-fix.md`.

## What a designer did and saw

**One.** `set terminal {xterm -geometry 100x35}` (a program that is there). Simulate and
Simulation > `Shell [simulation path]` open the terminal. A right click on a tab, `Open
circuit dir. term.` or `Open sim. dir. term.`: a box, `Can not execute '{xterm -geometry
100x35}': ensure it is available on the system. Error: couldn't execute "xterm -geometry
100x35": no such file or directory`. The two entries took the whole setting as ONE program
name (`execute 0 $terminal` in `tab_ctx_cmd`, where the other doors `eval` it).

**Two.** A press of Simulate that raised (a terminal setting that cannot be read: issue
2215) left the step that Simulate hands to the run's end (`execute(callback)`: the button's
colour, the case report, the caller's own step) waiting, and the next command xschem
started the same way (an editor, a viewer) ran it at its end. With a simulator that runs in
the foreground the window stayed marked busy as well (read in the code at the eleventh
round; measured now: row E3 red on the code before).

## What it does now

**One.** The two entries start a setting of several words word by word, as Simulate and
`Shell [simulation path]` do: the terminal opens in the circuit's folder, or in the netlist
folder, with its words (rows T1 and T2). The words are worked out as Simulate works them
out: `$env(MYTERM) -geometry 100x35` starts (row T2b), and a bracket that holds a blank
(`[set ::myterm]`) counts as several words and is worked out too. What they took before,
they take: a setting that
is ONE program whose name holds a space (`/home/me/my bin/term`) is started as one word, and
so is every setting of one word (rows T3 and T4). The rule is `terminal_several_words`: the
setting holds several words and is not the name of one program that can be started from
the door's folder.

**Two.** Where the raise is caught in `simulate`, the step is taken back and the busy mark
comes off: the next command runs to its end and nothing of the Simulate that started
nothing is run at it (rows E1 to E3). That holds for every raise of the start, the terminal
setting's or another (row E4). A run that starts keeps its step and runs it at its end, as
before (row E5).

## Limits

- Several words whose first word is a program that is not there (`nosuchterm -geometry
  100x35`) still show the older box at the two entries, now with the words apart (`Can not
  execute 'nosuchterm -geometry 100x35': ... couldn't execute "nosuchterm"`), not the box
  `no terminal program` of issue 2159 (row T5). Open 1.
- A setting of ONE word is started at the two entries as it is written, as before: a
  variable (`$env(MYTERM)`), which Simulate reads, is not read there. Open 2.
- A setting of several words that cannot be read says the sentence of issue 2215 at the two
  entries (they raised nothing before: they showed the box `Can not execute`).
- The two entries exist only with a display, and were driven off screen only.
- The third and fourth thing of the card (a typed `xschem print png ~nosuchuser/x.png`
  opens the file dialog; `PDF Selection Export` onto a link) were not chosen and are not
  built.

## Open (the user's to decide)

1. **Several words and a program that is not there** at the two entries could show the box
   `no terminal program` (install it, or `set terminal`), as `Shell [simulation path]`
   does. Not built: the card names a program that is there.
2. **A one-word setting written as a variable** could be worked out at the two entries as
   at Simulate. Not built: not in the card, and a one-word setting is what a path with a
   space looks like to them.

## Suite

`tests/headless/test_terminal_several_words_and_end_step_2216.tcl` (both arms; rows T1 to
T5 need a display). The terminal program of the rows is a name of the suite's own, its
stand-in a script in the suite's scratch folder.
