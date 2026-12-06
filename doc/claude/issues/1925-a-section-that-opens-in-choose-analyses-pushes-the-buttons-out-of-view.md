# 1925 — A section that opens in the Choose Analyses form pushes Options…, OK and Cancel out of view

**STAMP:** `v1 claim=fixed tree=cd35ea035 stamped=2026-12-06 fix=taken open=7`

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

For Choose Analyses the rows that stay are `Options…` with `Detect`, and `OK` with `Cancel`;
and, while the form scrolls, the `Enable` box with the status line beside it, which then
stand just above `Options…` (in a dialog that shows all of its form they stay above the
form, as before). The status line is where a refused `OK` says why, so that sentence is in
view whenever it is set, and the field it names is scrolled into view. The rows a click
brings (the fields of a new noise source after `Add`) are scrolled into view too, without
scrolling the button that was pressed out of view when both have room; when they do not,
the first of the new rows wins. The rule runs after every rebuild of the form (another type, a line of the list at the top,
the Advanced triangle), the noise triangle, Add, Delete, a pick of another noise source or
of another kind of source, and a mode pick.

The same rule is on three more dialogs whose rows come and go, each measured with the dialog
held at its shortest form and its tallest form picked: Campaign Axis (313 to 336 pixels over
its kinds), Convergence (567 to 627: a tick brings a sentence), Measurements (406 to 658 over
its kinds). In Measurements the list of measurements still gives way first when the dialog
is a little short, as before.

No widget of any of these dialogs changed its name: the rows are handed to two frames of the
same window with `grid -in`, not put inside a canvas. Each column is as wide in the two frames
as it was in the one grid (`ase::ui::fit_columns`), so nothing is drawn over its neighbour
and the dialog asks for the same width whether it scrolls or not.

**The second reader's second look**, on the close pass, cured in the third pass: a status
sentence wider than the dialog (a refused `OK` for a noise source that names nothing, 102
characters) pushed `Detect` and `Cancel` past the dialog's right edge while the form
scrolled. The sentence now wraps to the width the dialog has and the pinned part grows by its
lines (`ase::ui::fit_columns`, `ase::ui::fit_sentence`); in a dialog that shows all of its form
the sentence is on one line and widens the dialog, as before this issue. A click on another
analysis type shows the form from its top (`ase::ui::fit_top`). The seed sentence under the
noise table, which grows while the values are typed, is brought into view
(`ase::ui::fit_show`). The scrolling part has its room beside the scrollbar. A dialog that
opens taller than the screen, which the window manager cuts to the screen, is given the
room's height at its first look (it used to keep the screen's, its last row in the strip
kept free at the bottom).

**The second reader's findings** (`/home/analog/gbs15/driver/verify_S.md`) on the first cut,
all cured in the close pass: while the form scrolled the status sentence was drawn over the
`Enable` box; a refused `OK` in a form scrolled to its end left its reason above the dialog's
top; after `Add` on a small screen the new fields were under the fold; a dialog the window
manager had made shorter got 13 pixels narrower at the next click; and after a size set by a
script that openbox answered with a move, the next click put the dialog 56 pixels too low.

## Rows

`tests/headless/test_ase_form_buttons_in_view_1925.tcl` (display arm; registered in
`tests/run_regression.tcl`). After each click it reads whether the button row lies inside the
dialog and inside the room, and whether OK is the window found at its own centre. Rows A to
F are Choose Analyses (nobody sized it and the room ends under it; the user dragged it short;
a room smaller than the form, with the scrollbar, the last field reached by scrolling, the
wheel, the wheel over a picker, Tab, and the dialog opening that way; dragged short and tall
again; grows and goes back without moving where there is room, also for a sentence that
grows with no click; moved up by what is missing and not back). Row G is the three other dialogs; row H the Measurements list giving way. Rows K are the
review: K1 every analysis type, scrolling and not: `Enable`, the status sentence, `Options…`,
`Detect`, `OK`, `Cancel` each the window at their own centre and none over another; K2 a
refused `OK` with the form scrolled to its end; K3 and K4 the fields `Add` brings; K5 the
width the dialog asks for in both layouts; K6 a size set by a script low on the screen.
Rows of the third pass: L1 and L2 (rooms of 720 and 672) the long refusal from the form, a
sentence of 200 characters through `ase::ui::dialog_status`, and the same with the fonts
raised: every control of the pinned rows wholly inside the dialog, the sentence's label no
wider than the dialog, its last line in view; K7 another type clicked in a form scrolled
down; K8 the seed sentence while values are typed. E1, E2 and F1 say what screen they need:
on one too short E1 and E2 print a `skip:`, and F1 takes its place from the screen.
The suite answers for `ase::ui::fit_room` itself, because a suite cannot change the screen.
The rows of item K1 in `test_ase_dialogs` are unchanged and green.

## Limits

- **The user's Windows X server was not tried by anyone**, the fix agent or the second
  reader: no window may be started there from a session. Tried: private screens of 1920x1080,
  1366x768 and 1280x720, under openbox and with no window manager.
- **Where the helper depends on the window manager.** (1) The width: a dialog the window
  manager resized keeps a width Tk follows, so it is as wide as the form asks; the form now
  asks for the same width in both layouts, which is what keeps it (tried from the window
  manager's side with the reader's `wmresize.py`, 789 before and after; the first cut gave
  776). (2) The place: where the frame is, is the window's real place less the frame's border
  and title bar (`ase::ui::fit_pos`, `ase::ui::fit_ext`); those two are measured once, from
  what `wm geometry` says when the dialog is first looked at. A window manager that reports
  the frame's place wrongly at that moment, or changes its frame later, would shift a moved
  dialog by the difference. (3) A window manager that refuses a size was not met: the layout
  follows the height the dialog really has, so that case ends in the scrolling form.
- The refusal in rows L1 and L2 is the longest one the two looks of the second reader met
  from the form; the refusals the form can say were not all listed and measured. Row K8 is
  green on the close pass too on the suite's bench; that the seed sentence is brought into
  view was measured in the user's form (1366x768 and 1280x720, the card's three values:
  last line in view, where the reader had found it under the pinned row).
- A sentence that changes while the user types is revealed for the seed sentence of the
  noise section; the sentence under the form (what the analysis needs) and the readout of a
  noise source are not, they scroll with the form.
- The room is the screen less 48 pixels at the bottom (Open 1). Two monitors of different
  heights are one screen to Tk, as tall as the taller one.
- The wheel over the noise table or another list scrolls that list and the form together.
- A sentence that grows by a line while a field is typed (the seed line under the noise
  table) moves no row at a click, so it is handled by the dialog's own look at itself a
  moment later (`ase::ui::fit_idle`): a dialog at the height the rule left it at is given
  its height again, and a dialog that follows its form is kept in the room. A dialog the
  user dragged after the last click scrolls for such a line rather than grows. Until the
  next click the dialog can stay taller than its form (measured by the reader on 1920x1080
  with the three values typed: the form asks 984, the dialog is 1011, an empty band of 27).
- The dialogs not given to the rule were checked dragged 80 pixels short: Analysis Options
  (Choose Analyses > `Options…`), Simulation Options and Campaign keep their button row in
  view by themselves (the row is packed first, or a table stretches). Campaign Results lets
  its table give way (the reader, 1280x720). Setup and Matrix were read, not measured: a
  matrix taller than the screen would open with `OK` and `Cancel` under the edge.

## Open (the user's to decide)

The first four are what changed that nobody asked for, as the second reader measured it on
1366x768 against the build before (its finding 7).

1. **The 48 pixels kept free at the bottom make a dialog that stands low jump further than
   before** (about 44 more). Same clicks: Choose Analyses `dc` ends at `+575+131` (before:
   `+575+175`, where openbox put it); Convergence, tick `restore`: moved up 89 (before: 45);
   Campaign Axis standing with its lower edge 20 pixels above the screen's, kind `Instance
   parameter` (8 pixels taller): moved up 37 (before: not moved). The figure is in the one
   proc `ase::ui::fit_room`. Other ways: none (the whole screen), or another figure.
2. **A dialog dragged short grows again at EVERY click that moves rows.** The build before did
   that for the mode pickers only; a type or the triangle clicked in a short dialog left it
   short with the buttons cut (`short: sens clicked … 1007x420`). Now `short: sens clicked`
   gives 476, `tran` 520, the triangle 699. Other way, possible now that a short dialog
   scrolls: keep the user's height and scroll.
3. **It is not moved back down when rows leave**: 1366x768, triangle closed: `+575+0` where it
   opened at `+575+350`. Chosen so that a triangle pressed twice does not run from the
   pointer. Other way: back to where the user had it.
4. **The Campaign form opens 40 pixels taller** (`943x424`, before `943x384`): the longer
   sentence for a campaign with no axis (issue 1928).
5. **Where `Enable` and the status line stand while the form scrolls**: just above
   `Options…`, with the buttons (so that the reason of a refused `OK` is always in view).
   In a dialog that shows all of its form they are above the form, as before. As the second
   reader measured it (its S6): plain, they are under the table of analyses (y 210 of the
   dialog); scrolling, above `Options…` (y 593 of 699). On a laptop screen the click on the
   triangle moves them from the top to the bottom, and the second click back. There is no
   line between the scrolled part and the pinned rows. Other way: at
   the top of the scrolling part, scrolled into view when a sentence is set (then the
   sentence and a field far below it cannot both be seen).
6. **What else stays at the bottom of Choose Analyses**: the two sentences above `Options…`
   (the last operating point, what the analysis needs) scroll with the form.
7. **A look on the user's own screen.** The steps of the card `look-seed-line` on the Windows
   X server: the section opens, the buttons are in view; then the dialog dragged short to
   see the scrollbar, `Enable` and the status line above `Options…`.
