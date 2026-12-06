# 1934 — The mouse wheel over a drop-down of an ASE-L form changed its value

**STAMP:** `v1 claim=fixed tree=2100f4ecc stamped=2026-12-06 fix=taken open=2`

An item of the fourth round of the batch `doc/claude/left_1915_batch/`. Receipt:
`doc/claude/left_1915_batch/receipts/C4-fix.md`; probes and logs: `/home/analog/gbs15/R4/C/`.

## What a user did and saw

In an ASE-L form that does not scroll, a turn of the mouse wheel with the pointer resting
over a drop-down stepped it to its next value, with no click. Measured in Analyses >
Choose…: the Mode of `sens` went from `DC` to `AC` and the rows of the form changed; the
Sweep of `ac` went from `dec` to `oct`
(`/home/analog/gbs15/driver/verify_S.md`, section H, 2). The kind of a noise source, the
Column of Campaign Results and the plot destination in the session window's status bar are
the same widget. It is how the toolkit's drop-down behaves. In the dialogs that can
scroll, and while they scroll, issue 1925 already gave the wheel to the scrolling.

The user's answer of 6 December 2026: "The wheel never changes a drop-down in an ASE-L
form. A value changes only by a click or the keyboard; each ASE-L dialog's drop-downs get
a tag, so that the other drop-downs of xschem are not touched."

## What it does now

- **In every window ASE-L makes, the wheel over a drop-down does not change its value.**
  In a form that scrolls it scrolls the form, as before; in one that shows all of its
  form, nothing happens.
- **A click and the keyboard change it as before.** A click on the arrow opens the list and
  a click on a row takes it. With the keyboard: Down opens the list, the arrows move in
  it, Return takes the row, Escape closes it. (The toolkit has no key that steps a closed
  drop-down, and none was added.)
- **The list of an opened drop-down still scrolls with the wheel.**
- **The drop-downs of xschem outside ASE-L are not touched**: the Waveform Viewer's, the
  Calculator's, the editor's own. There is no binding on the toolkit's class and no line
  in the option database.

How: every drop-down of a session window and of its dialogs carries the tag `AseFitWheel`
in front of its class (`ase::ui::wheel_guard`). The tag's bindings
(`ase::ui::fit_wheelbind`) scroll the form when the dialog scrolls and stop the event
either way, so the class never sees it. The tag is put on by the walk every ASE-L window
builder ends in for its colours (`ase::ui::_theme_widget`, reached through
`ase::ui::apply_theme`), so a drop-down that is themed is one that is guarded, and only
for widgets of a session window (`ase::ui::wheel_ours`): the Waveform Viewer sends windows
of its own through that walk, and their drop-downs keep the toolkit's wheel.

The windows the fence row met a drop-down in on the day of the change (the row prints
how many it met): the session window (the plot destination); Choose Analyses, on
every analysis type, with the section of the noise sources opened and a source added;
Campaign Axis; Campaign Results; Setup > Design…; Measurements… and its template form;
Save State; Simulators… and its row editor; Simulation > Options…. The other windows held
none that day: Load State, Model Files…, Include Files…, Run Directory…, Variables >
Edit…, Save All…, Convergence… and its Remedies, the Campaign form, Results > Save…,
Select… and Delete…, the list of analyses, the log. ASE-L has no spin box and no slider.

What the wheel is here: Tk 8.6.17 on X11 delivers it as buttons 4 and 5, and the toolkit's
drop-down also answers `<MouseWheel>` (Windows, macOS, and Tk 8.7 or later on X11). The
tag binds the three, and `<TouchpadScroll>` where Tk knows that event.

## Rows

`tests/headless/test_ase_wheel_over_dropdown_1934.tcl`, registered on the display arm
alone (with no display it prints one `skip:` line: every row turns the wheel over a
widget).

- D1, the fence: every window the session window's menus open, every window behind a
  button of those whose label ends in an ellipsis, Choose Analyses on every analysis type
  and after every pick in it, and the Campaign Results table. It fails on a drop-down
  without the tag, and on a window that came up outside the session window holding one.
  A dialog added later is met by that walk.
- D2: the wheel both ways, as buttons 4 and 5 and as `<MouseWheel>`, over every drop-down
  on screen in a form that does not scroll: none changes.
- D3: the card's two by name (Mode of `sens`, with the rows of the form; Sweep of `ac`).
- D4: the keyboard and the click still change the Sweep of `ac`.
- D5: the list of an opened drop-down (forty rows) scrolls with the wheel.
- D6: Choose Analyses made shorter than its form: the wheel over a drop-down scrolls the
  form, and the drop-down keeps its value.
- D7: a drop-down in a window that is not ASE-L's, and one in such a window sent through
  ASE-L's colour walk: no tag, the wheel steps them, the class's bindings as they were.
- D8: the plot destination in the status bar.

Seen red on the code before the change (`/home/analog/gbs15/R4/C/logs/1934_gui_RED.txt`):
D1, D2, D3 (`DC` became `AC` and the rows changed; `dec` became `lin`), D8. D4, D5 and D6
say what must not change and hold on both. D7 was seen red with the test of the session
window taken out of the walk (`1934_gui_D7RED.txt`: the second drop-down then got the tag
and stayed at `one`).

## Limits

- A drop-down that a later change builds and does not send through the colour walk gets
  neither ASE-L's style nor the tag; row D1 fails on it when a menu entry or a button with
  an ellipsis reaches it.
- The wheel over a drop-down inside a form that scrolls moves the form by the same step
  as anywhere else in it.
- Entry fields, tables and the log keep their own wheel (a table and the log scroll).

## Open (the user's to decide)

1. **The plot destination in the session window's status bar is covered too.** It is a
   drop-down of the main window, not of a form; the wheel over it no longer steps through
   Append, Replace, New SubWin, New Win. The other way: leave that one to the toolkit.
2. **In a form that does not scroll the wheel over a drop-down now does nothing at all.**
   The other way: nothing was asked for, and nothing else in such a form answers the
   wheel either.
