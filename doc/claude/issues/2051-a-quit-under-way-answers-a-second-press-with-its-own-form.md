# 2051 — A Quit that is under way answers a second press with its own form

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=3`

Item J of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`second-press-of-the-close-button-under-save-state-asks-everything-again` of the batch's
decision page, answered by the user on 2026-12-08 with `guard` (found beside issue 1997; the
ninth round's receipt `R9-C-fix.md`, F3). The receipt is
`doc/claude/left_1915_batch/receipts/R10-J-fix.md`; probes, logs and the runs in the user's form
are in `/home/analog/gbs15/R10/J/`.

## What a user did and saw

File > `Quit Xschem` (or the close button of the last window), `No` for the edited sheet, `Yes`
at `Save State?`: the form `Save State` comes up and leaves the editor and its menus free. A
second press of the close button, or of File > `Quit Xschem`, under that form asked about the
sheet and the session again, and its answers were carried out with the first press's form
still up: `No`, `No` there ended xschem with the state not saved. Nothing was dropped unasked,
but one Quit had two rounds of questions with two sets of answers.

Why: nothing in `quit_xschem` knew that a Quit was already waiting for an answer.

## What it does now

While a Quit is between its first question and its last answer carried out, a second press of
File > `Quit Xschem`, of its key, or of the main window's close button brings the form of the
first press to the front, gives it the keyboard, and asks nothing new. Answer that form and
the first Quit goes on as answered.

WITH SEVERAL TABS this changes what the main window's close button does under a Quit's form.
That press used to act on the tab in front: under the form `Save State` it closed that tab
(with no question when the tab held no edit), and when the form was answered the Quit asked
about the bench a second time and did not end; under the Quit's `Ask Save` it brought the box
`<cell>: UNSAVED data: want to exit?` over the Quit's own box. Now it brings the Quit's form
to the front and closes nothing.

It holds under each form of Quit's road:

- the form `Save State` (with its `Browse…` window and its confirmation, when one is up);
- the box `Save State?`;
- the box `Ask Save` (the close button still reaches xschem while that box holds the window);
- the boxes `A simulation is running` and `A campaign is running` come to the front at a
  second press by themselves, one box, as they always did.

Measured at the user's start line (`tb_bandgap`, ASE-L open with unsaved changes, one device
deleted; File > `Quit Xschem`, `No`, `Yes` at `Save State?`), at 1366x768 and at 1920x1080:
with the main window clicked to the front of the form `Save State`, the close button and then
File > `Quit Xschem` each left the same six windows, the form in front of the main window
again and the keyboard in its `View` field; `Cancel` in the form ended the Quit with the
edit, the autosave file and the session as they were, and Quit pressed again asked from its
first question.

The guard is let go on every way out of the questions: `Cancel` at `Ask Save` or at `Save
State?`, either box closed by its corner, `Cancel` in the form `Save State`, the form closed
by its corner, an error raised in between. After each of them Quit asks again from its first
question.

FAIL SAFE: the second press is answered this way only while a form of the Quit is on the
screen to be brought to the front. With none there the press goes on as it always did, so
nothing can leave an xschem that cannot be quit.

Procs: `quit_second_press`, `quit_forms_up` (new), `quit_xschem`, `main_window_close`, and the
two close scripts for the tabbed interface off in `setup_tabbed_interface` and `build_widgets`
(src/xschem.tcl). Suite: `tests/headless/test_quit_second_press_2051.tcl` (display arm).

## Limits

- The forms looked for are the session windows' `Save State` form, its browser and its
  confirmation, the box `Save State?`, and whatever window holds the window with a grab (`Ask
  Save`, a message box). An alert of a save that failed and the file dialog of a `Yes` on a
  sheet that was never saved hold no grab and are not looked for: a second press under one of
  them asks again, as before.
- A Quit whose form is gone and whose wait cannot go on yet (a dialog of the editor or a run
  the editor waits for was started under the form, and the form was answered meanwhile): no
  form is on the screen, so a second press asks again, as before.
- A form `Save State` that was opened from Session > `Save State` of ANOTHER session before
  the Quit is brought to the front with the Quit's own form.
- Ctrl-w, a tab's `Close tab`, File > `Close schematic` and a separate window's close button
  pressed under a form of a Quit are not Quit's doors: they do what they did. Ctrl-w under
  the form `Save State` still closes the tab in front; when the form is then answered the
  Quit asks about the bench a second time, and a `No` there does not end xschem (older, the
  same before this issue; measured).
  (2026-12-10: no longer so. These doors answer a Quit's form with that form, a separate
  window's close button where the window holds a schematic: issue 2105.)
- `xschem exit` typed or run by a script, and a forced quit, are not held, as before.

## Open (the user's to decide)

1. An alert and a file dialog of the first press are not guarded (Limits): guard them too, or
   leave.
2. The second press says nothing in the Command window: the form in front is the answer.
3. With several tabs the main window's close button under a Quit's form no longer closes the
   tab in front (above). The alternative guards File > `Quit Xschem` and its key only.
