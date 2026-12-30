# 2430 — Two forms up in one window left a device nobody placed

**STAMP:** `v1 claim=fixed tree=58ce35c25 stamped=2026-12-30 fix=taken open=0`

Create Instance's symbol was in hand, the key of Add Wire Label was typed, and a name was typed
in that form: the symbol stayed on the sheet as a device nobody had clicked. Now the thing asked
last is the one in hand; the other goes with nothing left on the sheet, and its form's line says
that its placing is paused. Suite: `tests/headless/test_two_forms_in_one_window_2430.tcl`
(registered, both lists). Found beside issues 2378 and 2399.

## What a designer did and saw

- **Create Instance, then Add Wire Label or Add Pin.** At the first letter of the name the
  symbol in hand became a device of the sheet, wired to whatever it lay on. The title showed no
  `*`, and `u` did not take it away. The click that put the label down also put the next symbol
  in hand, and the next click put that one down.
- **Add Wire Label or Add Pin, then Create Instance**, and the two of them one after the other:
  the sheet was right, but the first form went on saying `placing 'n1' ...` until the next
  click. The second form opened with nothing typed in it took the first one's label or pin out
  of hand, and closing it did too.
- **A second form asked in another tab** left the first one's thing in hand in the tab nobody
  saw: back in that tab it was put down by the next click.
- **Escape on the sheet with a second, empty form up** gave the symbol up, but Create Instance
  stood on and put its symbol in hand again at the next click.
- **The key of a wire with Create Instance up** (with or without F3's options form): the click
  that ended the first piece put the symbol in hand again, over the wire command.

The same without any form: a symbol, a graph or a net label (its own key) in hand, then a name
typed in Add Wire Label or Add Pin, left that thing on the sheet.

## What it does now

- **One thing in hand in one window, of the form asked last.** The other form's thing is given
  up as Escape gives it up: nothing on the sheet, no undo step, the sheet not marked. `u`
  afterwards walks the clicks alone.
- **The other form says so at once** in its own line, with the key that asks it again as it is
  bound now, or its menu entry where it has no key; the form does not grow for it:

  > placement paused -- press i or edit the cell to go on

  > placement paused -- use Edit > Create Instance to go on

  (`edit the name` in Add Wire Label and Add Pin.)
- **Create Instance comes back by itself.** When the command that took over has ended, its symbol
  is in hand again with no click and no key: after the click of a paste, of a text, of a graph,
  of a wire of one piece, after the last label or pin of the other form's list, after a text
  whose window was closed with Escape, after a letter typed in the other form and taken back. It
  waits while something is in hand, while a wire command goes on (`persistent_command`), while
  the other form still has a name to put down, while a mouse button is held, and while another
  tab is in front.
- **After an Escape, or the other form closed with its label or pin in hand**, nothing comes by
  itself. The line reads `placement paused -- click in the sheet or press i to go on`, and it
  does what it says: that click puts nothing down.
- **Add Wire Label and Add Pin** do not come back by themselves, as before: they go on at their
  key or at a name typed.
- **The first form may be up, hidden or closed**: the same.
- **A second form opened with nothing typed in it takes nothing**: the first one's thing stays
  in hand until a name or a cell is given, also when the second form is closed again.
- **Another tab of the main window**: the first form's thing is given up in its tab. **A window
  of its own** keeps its own thing in hand, as before (issue 2399, Limits).
- **Escape on the sheet** closes the form that was opened last and gives up what is in hand; a
  form that stays up says so and how to go on.
- **A wire, a line or a shape started by its key, a symbol inserted by its own command**: Create
  Instance no longer puts its symbol in hand over that command. An undo, a save, a netlist and
  the zoom box give the thing up and take nothing over: after them the forms go on at a click as
  they did.
- **Ctrl + the middle button** with Add Pin up and a label in hand leaves the label in hand. It
  took the label away and armed a pin.
- **The session log** of such a pair, given again, makes the same sheet.

## How

The engine's `-place` arms of `add_wire_label`, `add_sch_pin` and `add_symbol_pin`
(`src/scheduler.c`) knew one thing in hand, a form's own preview, and took any other one's bit
away with `unselect_all(1)`. They ask `leave_placement_for()` first now, as every other arm does.
`leave_placement_for()` (`src/callback.c`) and the change from a label to a pin or back tell the
forms (`tell_place_forms()`): `formplace::taken` (`src/xschem.tcl`) pauses each form that has a
thing armed in the current window and has it no longer in hand (`formplace::pause`). It is also
asked after an Escape. `formplace::alone`, called by the three forms' `arm`, gives up a thing
another form holds in another tab of the main window; where that tab cannot be gone to at that
moment the give-up is owed (`formplace::owe`, `had` 2) and paid when the tab is in front again,
with nothing armed by it. `addlabel::abort_if_placing` and `addpin::abort_if_placing` give up the
form's own thing alone (`formplace::own`).

How Create Instance comes back: `ciform::waits` is 1 while it is paused for another command. At
the end of an event of a drawing area the engine calls `formplace::follow` (`callback()`; one
lookup of a variable while nothing waits), and `formplace::resume` looks at idle, after the forms'
own hooks of the button's release: the hand empty, no command active, the form's own window
current, no name of another form in hand on the same drawing area. `ciform::waits` 2
(`formplace::given_up`): the same look, at the release of a click alone. The paused line is made
by `formplace::paused_line`; `formplace::again` finds a key that the menu does not show.

The wait is for one sheet. `formplace::await` notes the window, the file and the level it began
at (`formplace::sheet_id`), and a look that finds another one (a load, a way down or up, the tab
closed) ends the wait for good; File > New tells it itself (`formplace::new_sheet`, from
`clear_schematic()`), because two new sheets can have one name. The form stays up and its line
says how to go on. No symbol comes while a form waits for its answer (`formplace::asked`): one
that has the grab, or the Descend form and its kin that wait without it. On a read-only sheet
the three forms' `arm` asks `formplace::read_only` first: a line in the form, where the engine's
refusal had come up as Tk's error box. A label or pin given up in ANOTHER tab leaves Create
Instance waiting as it was, so its symbol is in hand when its own tab is in front again.

## Limits

- A label or pin still in hand in a second tab stays the thing in hand when the first tab is in
  front again: Create Instance's symbol is there after one click, which puts nothing down. (Put
  in hand by the change of tab alone, it would take the label away at a mere look at the first
  tab.)
- A sheet saved under another name while Create Instance waits is another sheet to it.
- A read-only window refuses the give-up, as before; the forms do not arm there.
- Between the second form's arming and the return to the first tab, a thing whose give-up is owed
  is still in hand in the tab that is not in front (only where the window was in the middle of a
  key's command at that moment).
- The sheet stays marked after `u` has taken the last click back, as it always did.
- The other points of the card this came from (two windows, a replay started with a symbol in
  hand, a form's line after a click on a tab) have other causes and are as they were.

## Rulings

- **Create Instance after another command** (ruled on 30 December 2026): it comes back by itself
  when that command has ended, so that no everyday sequence costs an act more than before. (The
  first cut left it paused until its key was typed.)
- **The one Escape that ends a wire also closes Create Instance**, as before.
- **The second form opened empty takes nothing** (ruled as built, 30 December 2026).
- **The symbol comes back only in the sheet where it was in hand** (30 December 2026).

## Tests

The rows G (the engine's commands, on every arm), P (every ordered pair; the first form up,
hidden, closed), E, O, T and W (tabs, a window), F (a wire with F3's options form; a symbol by
the engine's command), R (Create Instance comes back by itself; its line), C and L (the session log; run with `--logdir`). Seen red on the code
before the change, the same suite file run on a build of it.
