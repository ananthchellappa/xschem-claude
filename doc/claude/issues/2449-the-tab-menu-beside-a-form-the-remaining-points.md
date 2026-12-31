# 2449: the tab's menu beside a form: `Open symbol` makes no tab over it, `Close tab` does not close the sheet under its own form, the refusal's line goes, the entries answer a script, the tab in front stays

**STAMP:** `v1 claim=fixed tree=5c4f01a34 stamped=2026-12-31 fix=taken open=4`

What issue 2381 (`Close tab` in a busy window) left. "Busy" is a window whose form waits: the
property form of a wire, a text or the sheet, `Insert text`, Find; or a point of a campaign.
Suite: `tests/headless/test_tab_menu_busy_window_rest_2449.tcl` (registered, both lists).

## The points

Each was measured again first on the code before, the picks of points 1, 2 and 6 by a real
pointer; every one was still there.

| point | before | now |
|---|---|---|
| 1. `Open symbol` / `Open schematic`, the view in no tab yet, the window busy | a new tab was made and came in front; the form stayed up over a sheet it was not opened for | no tab is made; the sentence, short in the status line |
| 2. the short refusal in the status line | stood after the form was closed, until the pointer moved in the sheet | goes when the window is free again; a newer line stays |
| 3. the answer of `tab_ctx_cmd` to a script | an empty text, for a close and for a refusal | 1 done, 0 not done |
| 4. `Close tab` on another tab while a detached window (or a second one) is the current one | the main window came to show a third tab, the one whose menu was last put up | the tab the main window shows stays the one it shows |
| 5. the first tab closed beside a detached one | | issue 2422 |
| 6. `Close tab` on the tab whose own form is up | the tab closed at once (or behind its question) and the form stayed up over the next tab's sheet | refused with the sentence of the other busy cases |

## What it does now

1. The Command window says `Open symbol of 't2.sch': nothing was opened. This window is busy with
   another command, so no tab was made for 't2.sym'. Let the command under way end (close its
   dialog, or wait for it), then choose Open symbol in the tab's menu again.` and the status line
   `NOT opened: let the command under way end, then Open symbol again (this window is busy:
   't2.sch')`. The same on the menu of the tab in front. The form closed, the same pick makes the
   tab. Where the cell has no such view, or every place is taken, those sentences come as before.
2. This holds for the lines of `Close tab`, `Save`, `Edit netlist`, `Open symbol`, `Open schematic`
   and `Open sim. dir. term.`, and for the line `Close the dialog of the command under way first,
   or let it end (...)` of the doors into a new tab, which had the same cause.
3. 0 is: refused, a question answered Cancel, a form given up, a netlist that is not there, a
   save that left the sheet unsaved. An error is raised as before. The menu reads no answer.
4. **It needed no form.** The close brings up the tab that was current last before the one that
   goes, and a tab that was only looked at counted: its menu put up and left, a close answered
   Cancel. With a tab of the main window current the way back hid that. All 24 choices of a tab
   in front, a tab closed and a third tab looked at (four tabs) went wrong before, by script and
   by the menu; none does now.
6. **A form that waits** refuses the close, with an unsaved edit and without one: `Close tab of
   'tb.sch': nothing was closed. This window is busy with another command, so its sheet is not
   closed under it. Let the command under way end (close its dialog, or wait for it), then choose
   Close tab in the tab's menu again.`
   **The instance's `Edit Properties` and `Edit Pin`**, which do not wait: with a change typed and
   not applied the close is refused with the line Ctrl-w says there, `Press OK or Cancel in the
   form ... first: nothing was closed (Close tab)` (before, the typed change went with no word).
   With nothing typed the tab closes, after its question where the sheet is edited, and **the
   form goes with it**. A form of another tab stays up and stops nothing.
   Why so: a designer who comes from Virtuoso expects a form to belong to its window, to go with
   it when there is nothing to lose, and not to lose what was typed in it.
   **File > `Close schematic`** is the same close and had the same fault: it follows the same rule,
   and names itself in the sentences.

## Limits

- **Another file loaded into a tab under its form with a typed value** (by a script): `Close tab` says to press OK or
  Cancel, and OK is refused there, because the sheet is not the form's any more. Cancel is the way out.
- **The tab is not made behind the form.** The new tab could be made without coming in front, but
  the engine makes a tab by making it the current one, loads and draws the sheet there, and does
  not leave a busy window: it would take a second way through `create_new_tab()` that loads
  without drawing and hands the busy window back, with the tab order, the status line, the
  netlist type and the notices of a load looked at again. Not built.
- **The tab bar's `+` still makes a tab in a busy window**, by a rule of its own (issue 2078). A tab
  that is left with its form up so is refused by its `Close tab`; the look at it puts it in front,
  as it did for every entry of its menu before.
- **Ctrl-w and the main window's close button are as they were** (issues 2265 and 2341): with an
  instance's form up that holds nothing they close the tab and leave the form; the button closes a
  sheet with nothing unsaved under a form that waits.
- The forms Create Instance, Add Wire Label and Add Pin do not mark the window busy and are no
  form of a sheet's object: `Close tab` under them is as it was.
- A tab whose menu was put up and left still counts as the one seen last where the tab IN FRONT is
  closed: that tab comes up then. As before.

## Open

1. CONFIRM. The form with nothing typed goes with its tab at `Close tab` and File > `Close
   schematic`; Ctrl-w and the close button leave it up. Options: as built; the same at all four.
2. CONFIRM. A form that waits stops `Close tab` whether or not anything was typed in it (these forms
   cannot tell). Options: as built; close the form as its Cancel does, then the tab.
3. DECIDE. The tab bar's `+` in a busy window. Options: `leave`; refuse as `Open symbol` is.
4. CONFIRM. `Open symbol` in a busy window makes no tab. Options: as built; make it behind (Limits).
