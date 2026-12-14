# 2264 — A typed `xschem edit_prop selected` asks the door first

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-13 fix=taken open=0`

Item F, part 1, of the third batch of the twelfth round of `doc/claude/left_1915_batch/`:
the card `older-a-typed-xschem-edit-prop-selected-while-a-form-is-up-sets-the-instance-forms-apply-to`,
option `build` ("The command asks the door first"; the card's recommendation, taken under
the user's words of 10 December 2026). First written down as Open 3 of issue 2166.
Receipt: `doc/claude/left_1915_batch/receipts/R14-F-fix.md`; probes and logs in
`/home/analog/gbs15/R14/F/`. This file describes the last state.

## What a user did and saw

`xschem edit_prop <scope>` (`current`, `selected` or `all`; typed, or bound to a key) sets
the `Apply to` of the instance's form and asks for the form. With the form of a text or a
wire up the door does nothing and says `Close the form that is open first` (issue 2166).
But the `Apply to` had been set before the door was asked: after `xschem edit_prop
selected` under a text's form, the NEXT `Edit Properties` of two selected devices came up
on `All Selected`, and its `OK` wrote into both. The card called this "older, not driven";
it was driven first, on the code before (rows S1 to S3 of the suite): the setting went
from `current` to `selected` (and to `all`), and the next form showed `All Selected` (`All
(same symbol)`).

## What it does now

The command asks the door first. While the door is refused it says the door's line, once,
and changes nothing: the `Apply to` stays, and the next form of a device comes up as the
last one was left. The command answers nothing and raises nothing there, as the door does.

The door is refused where Properties > `Edit` is: under every form issue 2166 stops that
door under (driven here under the form of a text and of a wire; the others are that
issue's rows), and under the instance's form when no device is among what is selected
(issue 2263; driven with a text selected and with nothing selected).

As before: with the instance's form up on its devices the command sets the form's `Apply
to` (that is what a key bound to it is for); with no form up it opens the form on that
setting; a wrong word is refused with `xschem edit_prop: scope must be
current|selected|all` and sets nothing; without a display, where no door can be refused,
it sets the `Apply to` and opens nothing.

Where it is: the branch `edit_prop` of `xschem()` in `src/scheduler.c` asks
`edit_property_refused()` (`src/editprop.c`) before it sets `slickprop_apply_scope`.

## Limits

- The same line typed twice while the form waits is refused twice, each with the line (row
  T1: `xschem edit_prop selected`, then `xschem edit_prop all`, in the Command window).
- The session log: a typed line that was refused is written as the comment of a door that
  was stopped, as `xschem edit_prop` without a word is (issue 2192); nothing new.
- A script that calls the command while a form is up gets no error, as the door gives none
  (issue 2166, Limits).
- **A choice, as built: with the instance's OWN form up and its device selected the typed
  word still moves that form's `Apply to`** (measured by the second reader: the form of a
  source up with a value typed, the source selected, `xschem edit_prop selected` entered:
  `Apply to` goes from `Only Current` to `All Selected`, the typed value stays, nothing is
  said). The typed word is taken as a request to that form, which is the door's own there;
  it is what a key bound to the command is for. The other option: the command changes the
  setting only where it opens a form, and leaves an open form's `Apply to` alone. The
  driver's ruling R7 of 13 December 2026 keeps it as built.

## Open

Nothing.
