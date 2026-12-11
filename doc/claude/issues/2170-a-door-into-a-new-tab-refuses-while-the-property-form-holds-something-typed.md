# 2170 — A door into a new tab refuses while the property form holds something typed

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=3`

Item D of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`a-property-forms-typed-edit-is-dropped-when-a-door-into-a-new-tab-is-taken-with-the-form-up`
of the round's decision page, answered by the user with `refuse` (ruling 8: "the one door the
card names; the other forms stay as the user left them"). First written down as Open 4 of
issue 2110. Receipt: `doc/claude/left_1915_batch/receipts/R12-D-fix.md`; probes and logs in
`/home/analog/gbs15/R12/D/`.

## What a user did and saw

The key `q` on a block of the bench opens `Edit Properties`. The form leaves the editor
free: no command waits under it and the window carries no mark. One letter is typed in the
form's name field. Then a door into a new tab is taken with the form still up (Ctrl-Shift-x
of the Cadence-style keys, File > `Open selected schematic in new window`, its key Alt-e,
the Descend form's `New tab`, or the door's line typed in the Command window).

Measured on the code before this issue (`/home/analog/gbs15/R12/D/logs/today_base.out`):
`Already open` was asked, at `OK` the block's tab came in front and the form stayed up with
the typed letter. The form's `OK` then closed the form with nothing said, or (after the File
menu's entry) said issue 2078's sentence about another tab in front and stayed. Either way
the typed edit was on neither sheet and `*` stayed off on both. Without the door the same
`OK` renames the block.

## What it does now

While the `Edit Properties` form is up, its own sheet is in front and it holds something
that is not applied, each of those doors refuses before it asks anything:

- the Command window says once per press:
  `Press OK or Cancel in the Edit Properties form first: it holds changes that are not
  applied, so nothing was opened (<the door's name>)`
- the status line says: `Press OK or Cancel in the Edit Properties form first (<the door's
  name>)`
- `Already open` is not asked, no tab is made, nothing is unselected, no autosave file is
  written, and the form stays with what was typed. Its `OK` then writes the edit: the block
  is renamed and the sheet reads `*`.
- the session log keeps no live line of the refused press: the File menu's entry writes
  nothing, a line typed in the Command window is written as its comment
  (`newwin_press_not_logged`, the rule of issue 2110).

The test is `newwin_form_typed` (`src/xschem.tcl`), asked by `newwin_busy_refusal` after
issue 2110's own test and before `Already open`; the sentence is `newwin_form_typed_say`.
It asks the facts themselves: the form's mark (`::slickprop_form_open`), the form's window
on the screen, whether the form's own sheet is in front, and whether the form holds
something that differs from the sheet (`slickprop::is_dirty`).

**The form's own sheet (joined with issue 2165).** The form belongs to a sheet: one window,
one level, one file (`slickprop::home_away` of the form's home). The door is refused only
where that sheet is in front, because only there the form's `OK` writes: the sentence names
a way out that works. Where the sheet is away the form's `OK` is itself refused, and issue
2165 keeps the typed edit: the form stays, says where it belongs, and its `OK` writes once
its sheet is in front again. So there the door is NOT refused for the form:

- another tab in front (the form typed for a block of the bench's tab, a click on the
  block's tab, the door taken there): the door opens its tab; back on the bench's tab the
  form's `OK` writes the typed name (row J1; this road was right before the join too);
- one level down in the form's own window (the plain way down with the form up, then the
  door): the door opens its tab; after the way up the form's `OK` writes (row J2). Before
  the join the door was refused there with `Press OK or Cancel in the Edit Properties form
  first`, and that `OK` answered that the form belongs to another sheet;
- another file loaded in place in the form's window and level: the same rule (read in
  `slickprop::home_away`; no row drives it).

## Limits

- A form that is up and holds NOTHING typed does not refuse the door (row G1): the door
  asks `Already open` as before and nothing can be lost. Confirm card 1 of the receipt.
- A form whose own sheet is not in front does not refuse a door (rows G2, J1 and J2):
  the typed edit is kept by issue 2165's rule, not by this refusal. If the form's own tab
  is CLOSED while the form holds something typed, issue 2165's sentence says that the
  changes were given up; no door is refused for it.
- The other forms that leave the editor free (the text form, the symbol's own properties,
  a wire's) are as the user left them (ruling 8).
- Without a display there is no form: the test answers 0 there and nothing is said (row N1).
- The doors that stay on this tab (the way down, the way up, a switch of tab) are not this
  issue's: with the form up they do what they did.

## Open (the user's to decide)

1. (confirm) The door refuses only when the form holds something typed. The alternative:
   whenever the form is up for an instance of the tab in front.
2. (confirm) The sentence is this issue's own and names the form and its two buttons. The
   alternative: issue 2110's sentence ("Close the dialog of the command under way first"),
   which names a command that does not wait here.
3. **A look is owed**: driven off screen; the user's own eyes on their own screen have not
   seen it.

## Suite

`tests/headless/test_door_refuses_while_form_holds_typed_2170.tcl` (both registration
lists): rows F0 (the state of the card), F1 to F5 (the five doors: refused with the one
sentence, nothing asked or made, the form's `OK` then writes the edit), F9 (nothing raised
in the background), G1 to G3 (what must stay: a form with nothing typed, a form for a block
of another tab, no form), J1 and J2 (the join with issue 2165: the form's sheet away in
another tab and one level down: the door is not refused, and the form's `OK` writes once its
sheet is in front again), J9, N1 (both arms: the form's mark set with no form on any screen),
and with `--logdir` L1 and L2 (the log after a refused press of the menu's entry and of the
typed line), L3 and L4 (a replay of those parts opens no tab).
