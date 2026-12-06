# C4 — fix receipt: the mouse wheel over a drop-down of an ASE-L form (issue 1934)

Fourth round of the batch, agent C, item 4. Copy `/home/analog/g4c` (base `2100f4ecc`),
6 December 2026. Probes and logs: `/home/analog/gbs15/R4/C/`. Nothing committed. The user's
choice on the card: "The wheel never changes a drop-down in an ASE-L form. A value changes
only by a click or the keyboard; each ASE-L dialog's drop-downs get a tag, so that the
other drop-downs of xschem are not touched."

## What the user saw, and why

In a form that does not scroll, a turn of the wheel with the pointer over a drop-down
stepped it to its next value with no click. Reproduced on the code before the change, row
D3 of the new suite (`logs/1934_gui_RED.txt`): Choose Analyses, `sens`, the wheel over Mode:
`DC` became `AC` and the widgets of the form on screen changed; `ac`, the wheel over Sweep:
`dec` became `lin` (three turns down, then two up).

**The cause** is the toolkit's: the class `TCombobox` answers the wheel by stepping its
value. Measured here (the suite prints it): Tk 8.6.17 on X11; `bind TCombobox <Button-4>`
is `ttk::combobox::Scroll %W -1`, `<Button-5>` is `ttk::combobox::Scroll %W +1`, and
`<MouseWheel>` is `ttk::combobox::Scroll %W [expr {-%D / 120}]`. Issue 1925 had put a tag,
`AseFitWheel`, in front of the class on the drop-downs of a dialog while it scrolls
(`ase::ui::fit_wheeltags`), whose bindings broke the event only when the form scrolled.

## What changed (`src/ase_window.tcl`)

- `ase::ui::fit_wheelbind`: the tag's bindings for buttons 4 and 5 and `<MouseWheel>` now
  stop the event whether or not the form scrolled (they call `ase::ui::fit_wheel` first, as
  before); `<TouchpadScroll>` is bound to stop too where Tk knows the event (it does not
  here: the `bind` is under `catch`).
- `ase::ui::wheel_guard` (new): puts the tag in front of one drop-down's tags, and binds
  the tag the first time (the file is read with no display too).
- `ase::ui::wheel_ours` (new): 1 for a widget of a session window or of one of its dialogs
  (every ASE-L dialog is a child of its session's toplevel).
- `ase::ui::_theme_widget`, the arm for `TCombobox`: calls `wheel_guard` when `wheel_ours`.
  This is the walk every ASE-L window builder ends in (`ase::ui::apply_theme`), and
  `ase::ui::populate` runs it over the session window at every change of the state, so rows
  that appear later get the tag with their colours.
- `ase::ui::fit_wheeltags`: calls `wheel_guard` (one place puts the tag on).

No class binding, no option-database line. The Waveform Viewer sends windows of its own
through `ase::ui::apply_theme`; `wheel_ours` is what keeps the tag off their drop-downs.

**Spin boxes and sliders:** ASE-L has none (`/usr/bin/grep -n -i 'spinbox\|ttk::scale'
src/ase_window.tcl` finds nothing). Nothing was done for them.

## Rows, and how each was seen red

`tests/headless/test_ase_wheel_over_dropdown_1934.tcl`, registered in `dcases` alone (with
no display it prints one `skip:` line and checks nothing).

| row | what it reads | red |
|---|---|---|
| D1 | the fence: every drop-down of every ASE-L window carries the tag; no window with a drop-down stands outside the session window | old code: the list of the untagged ones |
| D2 | the wheel both ways, buttons and `<MouseWheel>`, over every drop-down on screen in a form that does not scroll | old code: the values changed |
| D3 | the card's two by name, with the rows of the form | old code: `{AC 0} lin` |
| D4 | the keyboard (Down, an arrow, Return) and a click still change the Sweep of `ac` | holds on both: what must not change |
| D5 | the list of an opened drop-down (forty rows) scrolls with the wheel | holds on both |
| D6 | a form made to scroll: the wheel over a drop-down scrolls it, the value stays | holds on both (issue 1925's behaviour) |
| D7 | a drop-down outside ASE-L, and one in such a window sent through ASE-L's colour walk: no tag, the wheel steps them, the class's bindings unchanged | red with `wheel_ours` answering 1 always (`leak_src`, `logs/1934_gui_D7RED.txt`): `{-1 0 two one 1 0}` |
| D8 | the plot destination in the status bar | old code: no tag |

D1 opens, on the day of the change (its MEASURE line): 20 menu entries, 16 buttons with an
ellipsis, Choose Analyses on 22 analysis types with the noise section opened and a source
added, and after every pick in the form; it met 25 drop-downs in ten windows (`campax 2
campres 3 chana 10 design 3 meas 2 saveas 1 simdlg 1 simopt 1 simrow 1`, the session window
1). The row asks for at least 15 drop-downs in at least 8 windows, the noise editor's and
the noise bar's among them.

## What was run

`run_suites.sh`, `env -u DISPLAY AUDIT_DISPLAY=private`, `nice -n 15 ionice -c 3`, one suite
at a time (`family.sh`; verdict lines in `logs/family_nogui.txt`, `logs/family_gui.txt`,
`logs/family_gui_1366.txt`). The last runs of this suite:

```
PASS     | test_ase_wheel_over_dropdown_1934 run 1/1  RESULT: ALL PASS (8 checks)      display, 1920x1080
PASS     | test_ase_wheel_over_dropdown_1934 run 1/1  RESULT: ALL PASS (8 checks)      display, 1366x768
PASS     | test_ase_wheel_over_dropdown_1934 run 1/1  RESULT: ALL PASS (0 checks)      no display (one skip: line)
```

The family is listed in `C1-fix.md` (one list for the three receipts).

**In the user's form** (their start line from the copy, a copy of their settings in a
throwaway HOME, the bandgap bench, Load State `ngspice_state1`; the pointer warped over the
drop-down, then button 5 twice and button 4 once; `look/cmd_b1/009.out`, `look/cmd_b3/009.out`): see `C1-fix.md`,
"In the user's form", lines WHEEL.

## What changed that nobody asked for

- The wheel over the **plot destination** in the session window's status bar no longer
  steps it (it is a drop-down of the main window; the brief names the main window). Before:
  Append, Replace, New SubWin, New Win in turn.
- In a form that does not scroll the wheel over a drop-down now does nothing; nothing else
  in such a form answered the wheel before either.
- Nothing else: the forms that scroll behave as they did (row D6 and
  `test_ase_form_buttons_in_view_1925`, 26 checks at 1920x1080 and 24 at 1366x768, where its
  rows E1 and E2 print one `skip:` line: they need a screen 810 lines high).

## Decisions that are the user's

1. The plot destination is covered (above). The other way: leave that one to the toolkit.
2. The fence opens windows by their menu entries and by buttons whose label ends in an
   ellipsis. A window reached only by a button with another label, or a row that appears
   only after typing, is not met unless the row's list is extended (it has the noise
   section by name for that reason).

## New defects met beside the item

None in this item.

## What is left

Nothing of the item. Files: see `C1-fix.md`.
