# 1925 — A section that opens in the Choose Analyses form pushes Options…, OK and Cancel out of view

**STAMP:** `v1 claim=fixed tree=cd35ea035 stamped=2026-12-06 fix=taken open=5`

Item S1 of the third round of the batch `doc/claude/left_1915_batch/` (the user's answers of
6 December 2026). Receipt: `doc/claude/left_1915_batch/receipts/S1-fix.md`; probes and their
logs: `/home/analog/gbs15/R3/S/`.

## What a user did and saw

ASE-L, Analyses > `Choose…`, a click on `tran`, a click on the triangle `▸ Noise sources (0)`.
The user's words: "When user clicks the > (triangle button) left of "Noise sources" to
interact with those fields, and the new fields come into view, the buttons like Options, OK,
Cancel are no longer visible. There is no scrollbar on the right of the form to let the user
know about those. The user has to manually resize the form (Choose Analyses form) to see
those buttons. Quality issue!"

## Why

Choose Analyses grows and shrinks with its rows, and the code left its size to Tk except at
one place (a mode pick, issue 1919's item K1). Reproduced off screen in the user's form
(their start line, a copy of their settings, Load State `ngspice_state1`), on the bench the
user named. The form asks for 393 pixels as opened, 520 with `tran`, 793 with the noise
section open, 984 with one source added, 1068 with Advanced open as well.

1. **The dialog holds a height.** A drag of its border, or any height given to it, stops Tk
   from following the form. Held at 520, the section opened: the dialog stayed 520 high, the
   form asked for 793, and the OK row ended 267 pixels under the dialog's lower edge. The
   noise triangle (`ase::ui::nz_toggle`), Add and Delete, the Advanced triangle and a click on
   another analysis type did not go through the height rule of item K1 at all.
2. **The form is taller than the screen.** On a screen 1080 lines high the form with a
   source added and Advanced open (1068, plus the title bar) ends under the screen's lower
   edge with the dialog at the very top. On 768 lines the section alone does it (793).
3. **The dialog stands low on the screen and grows down.** A window manager that does not
   move a growing window back (openbox does; the user's Windows X server was not tried, see
   Open 5) leaves the last rows under the screen's edge.

ASE-L does not store or restore the geometry of this dialog (`~/.xschem/geometry` holds the
main windows only), so no saved size is involved.

## What it does now

One rule, for every dialog handed to `ase::ui::fit_arm` (beside the dialog scaffold in
`src/ase_window.tcl`):

- After any click that moves rows the dialog is as tall as the larger of what the user set
  and what the form asks for (`ase::ui::fit_height`), so nothing has to be resized. When the
  rows leave it goes back. The width is never touched.
- It is never taller than the room of the screen (`ase::ui::fit_room`). A dialog that would
  pass the end of the room is moved up by exactly what is missing. It is not moved back when
  the rows leave: the triangle that was pressed is where the next press finds it.
- Where the room is smaller than the form, and whenever the dialog is shorter than its form
  for any reason (the user dragged it, a window manager did not grant the size), the last
  rows stay at the dialog's lower edge and the rest of the form scrolls behind a scrollbar at
  the right (`ase::ui::fit_layout`). The mouse wheel scrolls it; over a picker the wheel
  scrolls the form and does not change the pick; a field reached with Tab is brought into
  view.

For Choose Analyses the rows that stay are `Options…` with `Detect`, and `OK` with `Cancel`.
The rule runs after every rebuild of the form (another type, a line of the list at the top,
the Advanced triangle), the noise triangle, Add, Delete, a pick of another noise source or
of another kind of source, and a mode pick.

The same rule is on three more dialogs whose rows come and go, each measured with the dialog
held at its shortest form and its tallest form picked: Campaign Axis (313 to 336 pixels over
its kinds), Convergence (567 to 627: a tick brings a sentence), Measurements (406 to 658 over
its kinds). In Measurements the list of measurements still gives way first when the dialog
is a little short, as before.

No widget of any of these dialogs changed its name: the rows are handed to two frames of the
same window with `grid -in`, not put inside a canvas.

## Rows

`tests/headless/test_ase_form_buttons_in_view_1925.tcl` (display arm; registered in
`tests/run_regression.tcl`). After each click it reads whether the button row lies inside the
dialog and inside the room, and whether OK is the window found at its own centre. Rows A to
F are Choose Analyses (nobody sized it and the room ends under it; the user dragged it short;
a room smaller than the form, with the scrollbar, the last field reached by scrolling, the
wheel, the wheel over a picker, Tab, and the dialog opening that way; dragged short and tall
again; grows and goes back without moving where there is room, also for a sentence that
grows with no click; moved up by what is missing and not back). Row G is the three other dialogs; row H the Measurements list giving way.
The suite answers for `ase::ui::fit_room` itself, because a suite cannot change the screen.
The rows of item K1 in `test_ase_dialogs` are unchanged and green.

## Limits

- Tried on a private screen under openbox, on a screen of 1366 by 768, and with no window
  manager. Not on the user's Windows X server (Open 5).
- The room is the screen less 48 pixels at the bottom (Open 1). Two monitors of different
  heights are one screen to Tk, as tall as the taller one.
- The wheel over the noise table or another list scrolls that list and the form together.
- A sentence that grows by a line while a field is typed (the seed line under the noise
  table) moves no row at a click, so it is handled by the dialog's own look at itself a
  moment later (`ase::ui::fit_idle`): a dialog at the height the rule left it at is given
  its height again, and a dialog that follows its form is kept in the room. A dialog the
  user dragged after the last click scrolls for such a line rather than grows.
- The dialogs not given to the rule were checked dragged 80 pixels short: Analysis Options
  (Choose Analyses > `Options…`), Simulation Options and Campaign keep their button row in
  view by themselves (the row is packed first, or a table stretches). None of them moves
  rows by more than a sentence; none was made to respect the room of the screen.

## Open (the user's to decide)

1. **The 48 pixels kept free at the bottom of the screen** for a panel or task bar. A window
   manager does not tell Tk about one. Chosen: a fixed 48, in the one proc
   `ase::ui::fit_room`. Other ways: none (the whole screen), or another figure.
2. **The dialog is not moved back down when the rows leave.** Chosen so that a triangle
   pressed twice does not run from the pointer. Other way: back to where the user had it.
3. **A dialog the user dragged shorter than its form grows again at the next click that moves
   rows** (the rule of item K1, kept as the brief asked). Now that a short dialog scrolls,
   the other way is possible: keep the user's height and scroll.
4. **What stays at the bottom of Choose Analyses.** `Options…`/`Detect` and `OK`/`Cancel`
   stay; the two sentences above them (the last operating point, what the analysis needs)
   scroll with the form.
5. **A look on the user's own screen.** The same steps as the card `look-seed-line`, on the
   Windows X server: the section opens, the buttons are in view; then the dialog dragged
   short to see the scrollbar.
