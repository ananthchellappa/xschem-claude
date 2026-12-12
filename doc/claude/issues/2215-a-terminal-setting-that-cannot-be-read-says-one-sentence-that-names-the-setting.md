# 2215 — A terminal setting that cannot be read says one sentence that names the setting

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=4`

Item XA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `a-terminal-setting-that-raises-shows-a-raw-error-box-and-alt-f5-writes-lines-of-its-own`
of the batch's decision page, answered `terminal` ("Build the first: one sentence that names
the setting, in place of the raw box") under the user's words of 2026-12-10, "just go with
your recommendation for all". First written down at the rehearsal of the eleventh round's
look cards (part d, F2). Receipt: `doc/claude/left_1915_batch/receipts/R12-XA-fix.md`.

## What a designer did and saw

`set terminal {${HOME}/bin/x}` (in the xschemrc, or typed in the Command window), then a
click on `Simulate` with the simulator as it ships (its command opens a terminal: `$terminal
-e {ngspice ...}`): a box titled `Application Error` that reads `Error: can't read "HOME": no
such variable`, with `Skip Messages` and `Details >>`. It names neither the setting nor a
way on.

Why: the terminal setting is worked out when the command is started (`eval execute` in
`simulate`), and there is no Tcl variable `HOME` in view there. The raise went up to Tk,
which shows every error nobody caught in that box. Simulation > `Shell [simulation path]`
(`get_shell`) and Waves > `External viewer` with a viewer whose command begins with
`$terminal` (`waves`) raised the same way (rows U3 and U4 of the suite, red on the code
before).

## What it does now

The three doors say one sentence and start nothing. As the product says it at a click on
`Simulate` (read from the box, off screen):

    Simulate started nothing: the terminal setting '${HOME}/bin/x' cannot be read (can't read "HOME": no such variable).

    Name the terminal program you have with `set terminal` in your xschemrc, as a plain name or a whole path.

The first words are the door's, as its menu names it (`Shell [simulation path] started
nothing: ...`, `Waves > External viewer started nothing: ...`). It is said in a box titled
`<door>: the terminal setting cannot be read`, the box of issues 2061 and 2159 for a
terminal program that is not there, and once on the standard error; without a display on
the standard error alone. The session log holds a comment for the press (`# Simulate started
nothing: the terminal setting cannot be read`), not the button's own words, so the log given
again starts nothing. The folder xschem works in is as it was (issue 2160).

The press no longer raises: `simulate` answers -1, as it does where no terminal program is
found or the command cannot be executed; `get_shell` and `waves` answer empty.

The sentence is said only when the terminal setting is what could not be read: the door's
command begins with `$terminal`, and the setting worked out alone, where the door worked the
command out, raises the same words (`terminal_setting_unread`). Every other raise is raised
as before (a simulator's own command that cannot be read: row K2). Settings that are read
start as before: a plain name, `$env(MYTERM)`, a bracket, a variable of the session (row K1).

The cure the sentence names was followed right after it: `set terminal <a plain name>` and
Simulate again starts the run; a whole path at `Shell [simulation path]` starts the terminal
(rows C1 and C2).

A tab's `Open circuit dir. term.` and `Open sim. dir. term.` say the same sentence where a
setting of SEVERAL words cannot be read (issue 2216 made them work such a setting out word
by word; rows U5).

## Limits

- Where the setting holds a `;`, a line end or a bracket, a command of it may have run
  before the raise (`set terminal {xterm ; error x}` starts the terminal and then raises):
  the sentence then begins `<door>: the terminal setting ...` and does not say `started
  nothing`, which it cannot know there (row U6; found by the second reader).
- A tab's two terminal entries with a setting of ONE word that cannot be read
  (`${HOME}/bin/x`) are as they were: they start the word as it is written and show the
  older box `Can not execute '${HOME}/bin/x': ...` (row K3). They never raised.
- The setting is read a second time after a start that raised, to tell whether it is the
  cause. A setting with a bracket whose command does something is run twice at such a
  press.
- A variable of the environment written `$env(HOME)` is read at Simulate and at Waves >
  `External viewer`, and is NOT read at `Shell [simulation path]` (no `env` is in view in
  `get_shell`): there the same setting says this sentence, with `can't read "env(HOME)": no
  such variable` (driven; before: Tk's raw box there too). Older; Open 2.
- An editor setting that cannot be read (`set editor {gvim ${NOVAR}}`) still raises at
  Simulation > `Edit Netlist` and the tab menu's `Edit netlist` (rows E2 and E3 of issue
  2160's suite): the card names the terminal setting. Open 3.
- The box was read off screen only (a private display at 1920x1080 and at 1366x768 under
  openbox: whole in view and in front at both, 368 by 262 pixels), never on a designer's
  own screen.
- The second thing of the card (Alt+F5 writes `ciw_create` and `window 1 activated: CIW`
  into the Command window) was not chosen and is not built.

## Open (the user's to decide)

1. **The press answers -1 and raises nothing** (built; to confirm). A script that calls
   `simulate` and caught the raise now reads -1 and the sentence on the standard error, as
   it does where no terminal program is found. The other way: say the sentence and raise
   still; a click then shows the sentence's box and Tk's raw box after it.
2. **`$env(...)` at `Shell [simulation path]`** (not built; older). One word in `get_shell`
   (`global env`) would make it read the settings Simulate reads.
3. **The same sentence for an editor setting that cannot be read** (not built; not in the
   card).
4. **A terminal program that ends at once says nothing** (not built; older, both trees;
   found by the second reader): `set terminal /bin/false` starts at every door and no door
   says a word. Options: leave | one line when the program ends with a code other than 0
   within a second. Recommended: leave (a terminal whose command is short ends at once
   too, and that is no fault).

## Suite

`tests/headless/test_terminal_setting_unread_says_one_sentence_2215.tcl` (both arms; the
box's title and the tab menu with a display; row L1 with `--logdir`). Rows R1 to R3 of
`tests/headless/test_working_folder_put_back_2160.tcl` pinned the raise and now read the
sentence. The terminal program of the rows is a name of the suite's own, its stand-in a
script in the suite's scratch folder: nothing is installed and no terminal is started.
