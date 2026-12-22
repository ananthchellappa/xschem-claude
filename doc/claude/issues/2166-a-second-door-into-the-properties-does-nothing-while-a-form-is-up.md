# 2166 — A second door into the properties does nothing while a form is up

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=2`

Item B, part 1, of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card of
the batch's decision page (`with-a-texts-form-up-two-doors-put-the-typed-size-back-and-select-all-then-ok-writes-the-typed-text-into-every-text`,
option `small`, the recommendation the user took on 2026-12-10; the look of the eleventh
round, finding F4). The receipt is `doc/claude/left_1915_batch/receipts/R12-B-fix.md`; the
probes and logs are in `/home/analog/gbs15/R12/B/`. This file describes the last state.

## What a user did and saw

A text on the sheet, a click on it, `q`: the form `Enter text`. A new text, a new size and
the tick `Bold` typed into it. Then, before `OK`, one more press:

- Properties > `Edit` from the menu: the size field went back to the stored size and `Bold`
  was unticked. `OK` wrote the typed text at the OLD size, not bold.
- Ctrl+Shift+Q on the sheet, or Properties > `View`: the size field went back to the stored
  size, and a window `View data` came up beside the form. `OK` wrote the typed text at the
  old size.
- Properties > `Edit with editor`: the size field went back, and the editor was started
  while the form was still up.

The key `q` pressed once more did nothing, and still does: the window is marked busy while
a form waits and the key is refused before it gets to the door.

Why: each of these doors runs the editor's `edit_property()` again. On its way to a second
form, which cannot come up while the first is there, it wrote the variables the form that
is up is bound to (the size, and through the form's start the ticks).

## What it does now

While the form of a text (`Enter text`) is up, a second door into the properties does
nothing at all: no field of the form changes, no second window comes up, no editor is
started, and one line says why, in the Command window and in the status line of the
schematic window:

    Close the form that is open first

The doors are Properties > `Edit`, `Edit with editor` and `View`, Ctrl+Shift+Q, the context
menu's entries for the attributes, and the typed `xschem edit_prop`, `xschem edit_vi_prop`
and `xschem view_prop`. What was typed stays, and `OK` writes it. Followed as it reads:
`Cancel` or `OK` in the form, then the door opens its form as ever. With another tab in
front (one made by the ` + ` of the tab row while the form waits) the door does nothing
there either, and the line is said in the window in front.

With any OTHER form of that window up (a wire's, a rectangle's, a line's, an arc's, a
polygon's, the sheet's own property, `Edit Pin` of a pin placed on the sheet, `Search`):

- Properties > `Edit` (and the typed `xschem edit_prop`) opened nothing and said nothing; it
  still opens nothing, and the same line now says why.
- The view doors are as they were: Properties > `View`, Ctrl+Shift+Q and the typed `xschem
  view_prop` open `View data` beside the form where they did (the sheet's own property,
  `Edit Pin`, `Search`), and `Edit with editor` does what it did. Nothing was lost under
  these forms, so nothing is stopped there.

Where it is: `edit_property()` in `src/editprop.c` asks `form_up_say` (`src/xschem.tcl`),
naming the door, before it sets anything.

Measured on the code before (rows of `tests/headless/test_second_door_form_up_2166.tcl`):
only the text's form lost something at a second door.

## Limits

- **The instance's form `Edit Properties` is left as it was.** It floats and follows the
  selection, and its fields are its own. With it up, `q`, Properties > `Edit` and View do
  what they did (the typed value stays in the form, View opens `View data` beside it, a key
  bound to `xschem edit_prop selected` sets the form's `Apply to`), and nothing is said.
  Pressed for a text, a wire or a shape with that form up, `q` and Properties > `Edit` open
  nothing; since 13 December 2026 they say the same line there (issue 2263).
- **`Select all` then `OK` is as it was** (the user left that option): with the text's form
  up, Edit > `Select all` or Ctrl-a, then `OK`, writes the typed text into every text of the
  sheet. One `u` gives it back.
- **A click on the sheet is still the form's `OK`**, as before.
- The line is said in the Command window and in the status line. The status line of a window
  taller than the screen is under the screen's edge, and a form by the pointer can lie over
  it (issue 2154, Open 1): the Command window has the line then.
- The line is a held line: it stands in the status line after the form is closed, until the
  next line is written there (issue 2078's sentence does the same). Open 4.
- `Edit with editor` with another form than a text's up was not driven: it is not stopped
  (the answer of `form_up_say` for it is 0), so it does what it did before.
- A typed `xschem edit_prop selected` while a form is up set the instance form's `Apply
  to` before the door was asked (older; it is the command's own branch). Since 13 December
  2026 the command asks the door first (issue 2264).
- Without a display no form comes up and the doors answer nothing, as before.
- A script that calls `xschem edit_prop` while a form is up gets no error: the command does
  nothing and answers nothing, as the key does.
- The menu writes its line (`xschem edit_prop`, `xschem view_prop`) into the session log
  before the door runs, as before, also for a press that did nothing. (Since then: a press
  of `Edit` that did nothing leaves a comment, issue 2192; the pick of `View` writes no
  line at all, issue 2374.)
- The forms of a line, an arc and a polygon, and the context menu's entries, were read, not
  driven.

## Open

1. BUILT on 13 December 2026 (issue 2263, the option `say`): with the INSTANCE's form up,
   `q` or Properties > `Edit` for a text, a wire or a shape opened nothing and said nothing
   (the form of that object cannot come while `Edit Properties` is up).
2. `Select all` with a text's form up, then `OK` (the option `selection` of the card, not
   chosen): a form writes only into what was selected when it opened. Left to the user.
   ONE box of the instance's form was answered by the user on the live page on 12 December
   2026, in their words: "Yes writes into the device the question names (RA)." (the `Yes`
   at `Apply your changes to <name> before switching?`: built on 14 December 2026 as issue
   2281); the question in general stays open.
3. BUILT on 13 December 2026 (issue 2264, the option `build`): a typed `xschem edit_prop
   selected` (or `all`) while a form is up set the instance form's sticky `Apply to`
   although the door then did nothing (older). The command now asks the door first.
4. The line stands in the status line after the form is closed, as issue 2078's does.
   Options: `leave` (recommended); `clear` it when the form closes.
