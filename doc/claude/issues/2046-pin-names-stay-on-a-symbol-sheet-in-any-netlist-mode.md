# 2046 — The names of the pins stay on a symbol sheet through `u` and `U` in any netlist mode

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=2`

Item G of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`pin-names-leave-a-symbol-sheet-at-u-when-its-netlist-mode-is-not-symbol` of the batch's
decision page, answered by the user on 2026-12-08 with `one-test` ("One test of what a symbol
sheet is, at all three places; pin names stay on a symbol sheet through `u` and `U` in any
netlist mode; the symbol form's command typed on a sheet that is no symbol refuses with a
sentence"). Found by the look `/home/analog/gbs15/driver/look9_L.md` (finding F2). The receipt
is `doc/claude/left_1915_batch/receipts/R10-G-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R10/G/`. Suite:
`tests/headless/test_pin_names_stay_on_a_symbol_sheet_2046.tcl` (registered, both arms).

"The name of a pin" below is the text beside a symbol pin that the form `Add Pin` makes with
the pin. It belongs to the pin: it is not written to the file (the pin's `name` attribute
is), and it is made again from the pin when the sheet is read.

## What a user did and saw

Measured on the code before the cure, on a test bench (a symbol with two pins that own their
names, every netlist mode, both undo kinds) and from the user's start line on a scratch copy
of `bandgap.sym`:

1. **A symbol sheet; Options > Netlist format / Symbol mode > `Spice netlist`; an edit; `u`**
   (the undo kept on disk, as the user keeps it). The names of ALL pins left the sheet, and
   `U` brought none back. The same in the modes VHDL, Verilog, tEDAx and Spectre. The pins
   kept their `name` attribute, so a save lost nothing.
2. **The same sheet and mode, a pin of the form `Add Pin` put down, `u`, `U`:** the pin came
   back with no name, and no other pin had one any more.
3. **A pin moved without its name in such a mode:** the name stayed where it was, away from
   its pin, and the next `u` took it off the sheet.
4. **The name of a pin moved without its pin in such a mode:** the name moved on the sheet,
   but the pin did not note the new place: its `name_dy` was unchanged, and that attribute
   is what a save writes and a reload places the name by.
5. **A pin copied in such a mode:** the copy had no name on the sheet.
6. **Symbol > Pin names > `Hide all pin names` in such a mode:** nothing happened; the names
   stayed.
7. **A netlist asked for on a symbol sheet in the mode `Spice netlist`** (`xschem netlist`):
   the names of all pins left the sheet (the netlist reads the sheet back through the undo).
8. **The command the symbol's form gives (`xschem add_symbol_pin -place`), typed on a
   schematic:** the pin was placed, and came back from `u`, `U` without its name.

With the undo kept in memory lines 1 and 2 did not fail. On a symbol sheet as it opens (the
symbol mode) nothing failed. A reload did not fail in any mode: it puts the sheet back in
the symbol mode.

## What it does now

- **The names of the pins stay on a symbol sheet through `u` and `U` in every netlist mode,**
  with the undo kept on disk as in memory. A pin of the form `Add Pin` goes at `u` with its
  name and comes back at `U` with its name.
- **A pin moved without its name takes the name along; a name moved without its pin is noted
  in the pin** (its `name_dx`, `name_dy`), so a save keeps the new place. In every mode.
- **A copy of a pin has its name on the sheet, and Symbol > Pin names switches the names off
  and on,** in every mode. A netlist asked for on a symbol sheet leaves the names there.
- **The command that makes a symbol pin, typed by a person on a sheet that is no symbol,
  refuses:** `xschem add_symbol_pin -place`, or the same command with a place, a name and a
  direction, typed in the Command window or in Tools > `Execute TCL command`. The Command
  window says: `add_symbol_pin: not done. This sheet is a schematic, not a symbol: the name of
  a symbol pin would not stay on it. For a schematic pin use Symbol > Place symbol pin.`
  Nothing is placed; the sheet, its title, the undo list and the autosave file are as they
  were. The bare command (what Symbol > `Place symbol pin` gives) opens the form as before,
  and the form places a pin of the schematic there.
- **`xschem add_symbol_pin <x> <y> <name> <direction>` marks the sheet as edited,** as any
  edit does: the `*` in the title, the autosave file, the question at a close. Before, the
  pin was made and the sheet left unmarked, so File > `Clear Symbol` asked nothing and the
  pin was gone.
- **A symbol sheet** is a sheet whose file name ends in `.sym`, or any sheet in the mode
  `Symbol global attrs`.

## The cause

A pin of the form owns a name text that is never written to a file: `create_pin()`
(src/actions.c) makes the pin box and the text, `save_text()` (src/save.c) skips a text a
pin owns. The undo on disk writes and reads the sheet in the file format, so `pop_undo()`
(src/save.c) calls `synth_pin_views()` (src/actions.c) to make the texts again, and that
function returned at once unless the sheet's netlist mode was the symbol mode. The form picks
its command by the sheet's NAME (`addpin::place_verb`, `editing_symbol_view()`: a name that
ends in `.sym`). Where the two answers differed, the first `u` or `U` with the undo on disk
dropped every name text and nothing made them again. `pin_views_reconcile_all()` and
`pin_views_reconcile_after_move()` asked the mode the same way.

Now there is one test, `symbol_sheet()` (src/actions.c): the symbol mode OR a `.sym` name.
`synth_pin_views()`, `pin_views_reconcile_all()` and `pin_views_reconcile_after_move()` ask
it, and so does the replay of a pin's drop in the `add_symbol_pin` branch of the `xschem`
command (src/scheduler.c), which must make what the move made. `pop_undo()` and
`mem_pop_undo()` are not changed.

## Limits

- **The refusal is for a line a person types** (the Command window, the Execute TCL dialog;
  a session with a display that was not started with `--pipe`). A script, a file read with
  `source`, a suite and a session with no display place the pin as before, and on a sheet
  that is no symbol the name of such a pin still leaves the sheet at the first `u` or `U`
  with the undo on disk (the pin keeps its `name` attribute). The reason: registered suites
  of the tree take a symbol pin in hand and put it down on a schematic bench with this very
  command (the receipt lists them). Open 1.
- **A sheet that is no `.sym` and was in the symbol mode when its pins were made** (a new
  schematic that holds no device yet is opened in the symbol mode; a bench set to `Symbol
  global attrs` by hand), and is then set to another mode: the names leave it at the next `u`
  or `U` with the undo on disk, as before. This is why the refusal's sentence names one cure
  only: with the symbol mode chosen first the typed command is let through and the name
  stays, but only while that mode is kept; back in `Spice netlist`, which a bench needs for
  its netlist, the name is gone at the next `u`, `U`. Open 2.
- **"Typed by a person" is everything that runs while a typed line is being evaluated:** a
  proc of the user's own that gives the command, called from the Command window, is refused;
  so is a timer's handler, or a line on the port or the pipe, that gives the command while a
  typed line waits (`vwait`). It fails safe: nothing is placed and the call answers the
  sentence. (It is the test issue 1994 made for a typed `xschem load`.)
- **With the undo kept in memory no name was ever lost,** and the typed command is refused
  there too: the refusal does not ask the undo kind.
- **A reload puts a `.sym` sheet back in the symbol mode,** whatever mode was chosen before
  (older; not changed).
- The sentence is said in the Command window, where the line was typed, as that line's
  answer; it is not put on the status line of the sheet. In Tools > `Execute TCL command`
  it is shown in that dialog's result pane (driven by the second reader).
- Driven two ways: on a test bench (a symbol with two pins that own their names; the six
  netlist modes; both undo kinds; both arms), the keys and the mouse events given to the
  editor directly; and from the user's start line on a scratch copy of `bandgap.sym` and of
  the bandgap bench, with real mouse and key events, at 1920x1080 and 1366x768
  (`/home/analog/gbs15/R10/G/logs/a_p_*.txt`, `a_r_*.txt`; before: `b_p_spice.txt`; the
  sentence as it reads now and the mark of the typed command: `c_g1.txt`, `c_r4.txt`). In the
  user's form only the mode `Spice netlist` and the symbol mode were driven.

## Open (the user's to decide)

1. **Whom the typed command refuses.** Built: a line typed by a person. The other way, the
   card's words taken widest: the command refuses on a sheet that is no symbol whoever gives
   it; then the rows of the registered suites that place a symbol pin on a schematic bench
   move to a symbol sheet first (the receipt lists the rows).
2. **A sheet in the symbol mode that is no `.sym`** counts as a symbol sheet while it is in
   that mode. The other way: the name alone decides, and a symbol drawn on an untitled
   schematic shows no pin names until it is saved as a `.sym`.
