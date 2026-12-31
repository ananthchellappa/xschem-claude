# 2341 — The window frame's close button while a property form is up says why it closed nothing

**STAMP:** `v1 claim=fixed tree=2f2021efd stamped=2026-12-17 fix=taken open=3`

Item U of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`, the third of
four small older things. The choice ("a Quit by the window frame's close button while a property
form is up asks its question or says in view why it did nothing") is the driver's, taken on the
live decisions page under the user's standing words of 11 December 2026 ("keep following your
recommendation on any decision point"); the user can overrule it. The rule it is brought to is
issue 2265's (`form_holds_question`), which Ctrl-w and the Quit were under already. Receipt:
`doc/claude/left_1915_batch/receipts/R15-U-fix.md`; probes, logs and pictures:
`/home/analog/gbs15/R15/U/reh/`. Suite:
`tests/headless/test_close_button_says_form_up_2341.tcl` (registered, both lists).

## What a user did and saw

Tabs on, the Cadence key set, a second tab open. A thing of the sheet is clicked, the key `q`
brings up its form, and with the form up the close button of the schematic window's frame is
pressed (a real pointer, openbox, 1366x768, the code before):

| the case | the button | said in view |
|---|---|---|
| the tab in front is edited; the instance's form `Edit Properties` is up | closed nothing | nothing |
| the same with `Enter text`, `Edit Wire properties`, the sheet's own `Text input` | closed nothing | nothing |
| nothing unsaved; a value typed in the instance's form | closed the tab in front; the form with the typed value stayed up over the other tab's sheet | nothing |
| the other tab is edited, the tab in front is not; the form up, nothing typed | closed the tab in front; the form stayed up | nothing |
| one tab only, edited; the form up (the button ends XSCHEM there) | closed nothing | `Close the form `Edit Properties` first: nothing was closed (Quit)` (issue 2265) |

Why: with another tab open the button closes the tab in front (`main_window_close`, issue 2050),
and that road did not ask the rule of a form that is up. For an edited tab it tried the question
`Ask Save` under the form, which cannot come, and said nothing; for a tab with nothing unsaved
it closed the tab whatever the form held. Issue 2265 left the button "as it was" in its Limits
and held that in row K4 of its suite.

**What the forms let through.** None of the four forms holds a grab (`grab current` read empty
with each of them up), and the frame's button is the window manager's request to the window,
which a grab of Tk would not stop either: `main_window_close` runs under every one of them. The
instance's form leaves the editor free; the three forms that wait hold it (the engine's
semaphore reads 2), and the button's script runs all the same.

## What it does now

`main_window_close` asks `form_holds_question close button` before it gives anything up or closes
a tab. One call, one place; the rule and its sentences are issue 2265's.

| the case | the button | said in view |
|---|---|---|
| the tab in front is edited; `Edit Properties` is up | closes nothing, asks nothing | the status line and the form's own line: `Close the form `Edit Properties` first: nothing was closed (Close)`; the Command window: the whole sentence, ending `then close the window again.` |
| the same with `Enter text`, `Edit Wire properties`, `Text input` | closes nothing, asks nothing | the status line names that form (these forms have no line of their own); the Command window as above |
| nothing unsaved; a value typed in the instance's form | closes nothing; the form keeps what was typed | `Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Close)` |
| the other tab is edited, the tab in front is not; nothing typed | as before: the tab in front closes (Open 1) | nothing |
| one tab only, edited; the form up | as before | Quit's line, as before |

- **The cure the sentence names is the button's own**: `close the window again`, where the key's
  sentence says `press Ctrl-w again`.
- **The cure, followed, works**: Cancel in the form, the button again: `Ask Save` comes, and
  answered No the tab closes (row B2).
- **File > `Quit Xschem`, Ctrl-q and the frame's button end alike** with the form up and the tab
  in front edited: nothing closes, nothing is asked, the form keeps what was typed, and the
  status line names the form (row B6). The button says the close's line where it closes a tab
  and Quit's line where it ends XSCHEM; the other two say Quit's.
- **The window whose button was pressed says the line too.** The editor stays on a window whose
  form waits, so with the form in a second window the line stood in that window's status line
  alone; the main window's own status line now says the short line as well (row B8).
- **A refused press writes no line into the session log** (rows L1, L2), and after it Cancel in
  the form, `u` and the redo act on the same tab (row B7).
- **Which doors**: the main window's close button where it closes the tab in front follows what
  issue 2050's own file records for it (`asctrlw`: it asks as Ctrl-w does), and Ctrl-w is under
  issue 2265's rule. The doors that file leaves open are untouched: the tab menu's `Close tab`,
  File > `Close schematic`, and a second window's own close button.

## Limits

- **A form that holds nothing, on a tab with nothing unsaved, does not stop the button**: the
  tab in front is closed and the form stays up over the sheet that is left (Open 1). The key
  Ctrl-w does the same by issue 2265's rule (row C5 of its suite); row B5 of this suite is the
  record of it, not a cure. Driven to its end in 32 cases on 17 December 2026 (seven of them
  under valgrind): whatever is then pressed in the form, the sheet that is left is not written
  to, nothing faults, and OK says that nothing was changed.
- **The forms that wait cannot tell whether something was typed** (`Enter text`, `Edit Wire
  properties`, the sheet's `Text input`): with nothing unsaved the button closes the tab under
  them, words typed there included, where the instance's form and `Edit Pin` now refuse. The one
  rule that would end it ("no tab closes while a property form is up") changes issue 2265's rule
  (its row C5, this suite's B5) and stands beside that issue's Open 3: not built.
- **A move under way stays in hand at a refused press.** Before, the button gave the move up
  first (`Move given up, as Escape does`) and then closed nothing; now a press that is refused
  changes nothing.
- **A form that waits in a second window that shows a saved sheet**: the main window's button
  closes that second window under the form (the editor is on the window whose form waits:
  issue 1720's limit). As before.
- **After its tab was closed under it, OK of a form that waits** says `Open the form again in
  its own tab: nothing was changed`: a cure that cannot be followed, the tab is gone. As before.
- **Ctrl-w while a form that waits is up** does nothing and says nothing (the key does not
  reach the door). As before.
- **A tab's own `Close tab` and File > `Close schematic`** are not under the rule: what they ask
  is among the open questions of issue 2050 (the user's). Not built, not driven.
  (Issue 2449 built the rule for both.)
- **Tabs off** (each sheet in a window of its own): the close button of a second window is
  another script (`xschem new_schematic destroy`), not changed; with a second window open the
  main window's button brings the engine's box `<cell>: UNSAVED data: want to exit?` over the
  form, as before (issue 2050's Open 2); with the main window alone it is Quit's road, which
  issue 2265 covers.
- **The forms driven by a real pointer**: `Edit Properties`, `Enter text`, `Edit Wire properties`
  and the sheet's `Text input` (which lies over the schematic window's close button at 1366x768
  and was moved aside by the probe). `Edit Pin` and the two read-only viewers are under the same
  rule by `property_form_up`; they were not driven at the button.
- A run with no window manager and the user's own Windows X server were not measured.

## Open

1. **Nothing unsaved: the button closes the tab in front under a form that holds nothing, and
   under a form that waits whatever was typed in it.** The form then stands over another sheet.
   The other option: no tab is closed while any property form is up, at the button and at
   Ctrl-w alike, with `Close the form ... first`. That changes issue 2265's rule (its row C5),
   so it was not built here: it is kept for the user.
2. **The words of the cure**: `close the window again`. The other option: `press the close
   button again`. To change: the `again` line of `form_holds_question`.
3. **`Close tab` and File > `Close schematic` with a form up** say nothing where they close
   nothing. They wait for the answers of issue 2050.
