# 2378 — The Create Instance form puts the symbol in hand in the window it was opened from

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=4`

The Create Instance form is a window of its own. Each time its fields changed it put the
symbol in hand in whatever window was current, and the current window follows the pointer:
on its way from the sheet to the form the pointer crosses another window's sheet, and the
symbol was then in hand there. Now the form places in the tab or window it was opened from;
where that one is closed, shows another tab or cannot be reached, nothing is put in hand
and the form's status line says so. Suite:
`tests/headless/test_create_instance_in_the_window_it_was_opened_from_2378.tcl` (registered,
both lists).

## What a designer did and saw

Two windows side by side (a second window by Ctrl-n), the form to the right of both. The
key `i` in the left window opens the form; the pointer goes to the form across the window
in the middle; Library, Cell and View are typed.

- The symbol was in hand in the window in the MIDDLE. Back in the left window none followed
  the pointer.
- The first click in the left window put nothing down. It armed a second symbol there, and
  from then on each of the two sheets held a symbol in hand.
- Escape typed in the form gave up the symbol of the window the pointer had crossed last
  and left the other one in hand, with no form.
- A cell was tested for a recursion against the sheet of the window that was crossed: it
  could be refused for a sheet it was not going into, or let through for one it was.
- Opened from a window of its own, the form put ONE symbol in hand: after the drop no next
  one was armed, where the main window arms the next after every drop. Escape typed in that
  window's sheet gave up the symbol and left the form up.
- The form's `Legacy Xschem` button opened the older symbol dialog for the window that was
  crossed, too.

Nothing wrong reached a file: a symbol in hand is not saved, and Escape in the other window
took its symbol away.

## What it does now

- **The form places in the tab or window it was opened from**: the one where the key `i`
  was pressed, or whose Edit > `Create Instance` was picked. Whatever windows the pointer
  crosses on its way to the form, the symbol comes into hand in that one, and it follows
  the pointer when the pointer is back there. The window you were in stays the current one;
  with tabs the tab in front stays in front. While the symbol waits in a window that is not
  the current one the status line names the sheet:

  > placing tlib/dev (symbol) in 'sheetA.sch' — click its canvas to place; Esc to finish

  Typed with the pointer in the form's own window it reads as it did: `placing tlib/dev
  (symbol) — click the canvas to place; Esc to finish`.
- **One symbol in hand, in one place.** No window the form was not opened from gets a
  symbol, and no second symbol is armed beside one that is still in hand.
- **Escape typed in the form, the form's `Close` button and the form's own close button**
  give up the symbol in the window the form was opened from, wherever the pointer went
  meanwhile.
- **The recursion test** reads the sheets of the window the form was opened from (the sheet
  it shows and every sheet above it).
- **In a window of its own the form goes on as in the main window**: after each drop the
  next symbol is in hand, and Escape typed in that window's sheet ends the placing and
  closes the form.
- **`Legacy Xschem`** opens the older dialog for the window the form was opened from.
- **Opened again from another tab or window** (the key `i` there), the form moves there:
  the symbol it held in hand in the place before is given up, and a click in the place
  before arms nothing.
- **Nothing is put in hand, and one sentence in the form's status line**, where the place
  the form was opened from cannot take the symbol:

  > not placing: press i in the sheet you mean (the sheet this form was opened from is closed)

  > not placing: press i in the sheet you mean (the window this form was opened from shows another sheet now)

  > not placing: let the command under way in the window in front end, then press i in the sheet you mean

  > not placing: let the command under way in the window this form was opened from end, then press i there

  > not placing: put down what is in hand in the window in front, or press Esc there, then press i in the sheet you mean

  The second is said where the form was opened from a tab of the main window and another
  tab is in front: a symbol the form left in hand in the tab of the key is given up then.
  Where the key `i` does not open the form (the stock keys) each sentence reads `use Edit >
  Create Instance` in the place of `press i`. The way out stands before the reason, so
  that a form made narrow by hand cuts the reason and not the way out. It works as it is
  written: the key in the sheet that is meant makes that sheet's window the one the form
  places in.
- **After a sentence the form tries again by itself, back in its own sheet**: when the
  pointer comes into the sheet the form was opened from (with tabs: when that tab is in
  front again), the symbol is in hand there, with no key and no click, and the status line
  says `placing ...`. Until then the sentence stands. The Add Wire Label and the Add Pin
  form do the same. The pointer must truly come in: an `Enter` that a grab makes with the
  pointer where it was (a window manager's at every real press) arms nothing. This form's
  older second road, which the two other forms do not have, arms at the release of a click
  in its sheet where a sentence stands and nothing is owed any more; while something is
  owed the press of that click pays first and is used up with its release. Where the line
  says that the placing is paused that road is off (below).
- **A symbol the form had in hand before such a sentence is not left behind.** The Cell is
  changed, or the form is closed, while the window in front holds a move or is in the middle
  of a command: the form's own window cannot be gone to at that moment, so the symbol of
  before is still in hand there. It is given up the moment the pointer is back in that
  window, before a click there can put it down; where the form still stands, the cell its
  fields name now is in hand; a form that was closed leaves nothing in hand. Only the form's
  own symbol is given up: a move or a copy that is in hand in that window by then stays in
  hand, and nothing is armed over it.
- **The form's tab in front again with the pointer at rest in the sheet** (the tab in front
  closed by its key, Ctrl-w; a typed line that changes the tab): no pointer comes in, so the
  FIRST PRESS in the sheet pays. That click is used up whole, with any button: it puts
  nothing down, selects nothing, drags nothing and begins nothing, also when the pointer
  moves while the button is down, and the right button brings no menu at that click. The
  symbol of before is given up, the cell the fields name now is in hand and is seen there,
  and the next click puts it down. With nothing owed a press is what it always was. So also
  by a real hand: the form by `i`, the cell typed, the tab bar's ` + `, one click in the new
  tab's sheet (the form says `not placing: press i in the sheet you mean ...`), Ctrl-W with
  the pointer at rest, then the left button pressed and held: no device stands at the
  pointer, the title shows no `*`, the cell of the fields is in hand; the next click puts
  it down. Once the tab before it is closed the form's line says what a hand does now,

  > not placing: click once in this sheet or press i

  in the place of a reason that is no longer so (its window shows its own sheet again).
- **A press on that window's toolbar or menu bar** while the form owes there: the form's
  symbol of before is given up before the command of the bar begins, and the form arms
  nothing under it. A symbol of the designer's own chosen there (the toolbar's `Insert
  Symbol`) is alone in hand and stays in hand when the pointer comes into the sheet. The
  form's line then reads

  > placement paused -- press i or edit the cell to go on

  and it reads the same where a move or a copy of the designer's own rides in the form's
  window at the pointer's return (the sentence of before would no longer be so).
- **A key typed in the form's sheet** while the form owes there (its tab in front again,
  the pointer at rest) pays as a press on the bars does, before the key's own command: the
  form's symbol of before is given up, the form arms nothing and its line reads `placement
  paused ...`. The key is not used up. The Insert key and a symbol of the designer's own
  chosen: that symbol is alone in hand and the next click puts it down. Escape closes the
  form with nothing left in hand. The form's own key arms the cell the fields name now. A
  key that is only a modifier (Shift, Control, Alt, Meta, Super, a Lock key) pays nothing.
  With nothing owed a key is what it always was.
- **Where the line says `placement paused` the form arms nothing at a click**: the click
  that puts a symbol of the designer's own down leaves nothing of the form's in hand. The
  form goes on when the cell is edited, its key is typed or it is asked again.
- **Escape typed in the form's own field** gives up the form's symbol in the form's window
  and ends nothing in another window: a move that rides in the window in front stays in
  hand. With the form's own window current it ends what is under way there, as before.
- **A tab made a window of its own** (the tab's `Detach`) while the form holds a symbol in
  hand there goes on as any window: each click puts one down and the next is in hand, and
  Escape typed in its sheet ends the placing.
- **The form's sheet closed while the form is up** (the main window's close button, another
  window being current): the form says at once that its window is closed.
- **A sheet loaded into the window of the key, and a way down or up in it, is still that
  window**: the form goes on in what its window shows, as it always did with one window.
- **With one window, and with tabs in one window where the form is used in the tab it was
  opened from, everything is as it was**: the words of the status line, the drop, the next
  symbol, Escape.
- **The session log** gets the lines of a placement as before (the line of the device that
  was put down), the same whether the pointer crossed another window or not, and no line
  of a window made current for the arming.

## How

`ciform::open` notes the tab or window that asks by its own number (`ciform::note_place`:
`xschem get window_number`; no other tab or window is ever given that number, and it stays
with the sheet where the close of the first tab gives a sheet another name). `ciform::where`
answers where that place is now (open and shown by its window; a tab with another tab in
front; closed) and which drawing area its clicks come through. `ciform::visit` carries a
script out with that place current: where another window is current it makes the place
current by `xschem new_schematic switch <window> {} 0`, which draws nothing and writes no
line, reads `xschem get current_win_path` to see that the switch arrived, and goes back by
`simulate_callback_back` (issue 2377's way back, used as it stands). `ciform::arm`,
`ciform::abort_in_place` (Escape, the form's end, a re-arm), `ciform::legacy` and the test
of `ciform::after_drop` go through it; `ciform::is_recursive` reads the place's stack from
`xschem windows`. `ciform::install_drop_hook` and `ciform::grab_place_esc` put the form's
two canvas bindings on the own drawing area of a window of its own; `ciform::not_placed`
says the sentence. All in `src/create_instance.tcl`. (Since issue 2399 the way there and
back is one piece of code for three forms: `ciform::visit` and the bodies of
`ciform::where`, `ciform::abort_in_place`, `ciform::note_place`, `ciform::grab_place_esc`,
`ciform::release_place_esc` and the sentences live in the namespace `formplace` of
`src/xschem.tcl`, and the Create Instance form calls them there.)

What was added after the second reading (all in `formplace`, for the three forms).
`formplace::give_up` notes a give-up that was refused (`formplace::owe`, with `had` 1: the
form had a thing armed there), and each form's `not_placed` notes that a sentence stands
(`had` 0). `formplace::back` pays what is owed in the window that is current: it is called
by every drawing area's `<Enter>` (`set_bindings`), after the engine made that window
current, and after a hand's change of tab (`tab_by_hand`). The form's own thing is given
up by the form's `abort_if_placing`; `formplace::own` is how the form knows it: the form
had one armed there, and what is in hand is of its kind (a symbol to be placed; for the
label and pin forms a form's preview, the label's marked by the engine as a net label).
Then, where the form still stands in that place with nothing armed, its own `arm` runs:
the road of a changed field. `clone_canvas_bindings`, which the engine calls for every
drawing area that is made, puts a standing form's release hook and Escape on it.
`formplace::look`, run from `delete_ctx`, says the `closed` sentence when a form's place
goes.

What the closing read added. `formplace::back` answers how much it paid and takes an
argument: the drawing area's `<ButtonPress>` (`set_bindings`) calls it before the engine's
own handling and ends there where something was paid; `menu_window_current`, which every
press on a window's toolbar and menu bar goes through (`bar_press_window`), calls it with
`0`: the give-up, and no arming. Where nothing is armed for a form that stands, its line is
set to the `placement paused` words. `formplace::escape` is the form's own `<Key-Escape>`
for the three forms: the form's `escape`, then the engine's Escape only where the window
that is current is the form's place.

What the pass after the join added. The drawing area's `<Enter>` (`set_bindings`) asks
`formplace::enter` only for an `Enter` of the mode `NotifyNormal`, the pointer truly coming
in: `formplace::back`, and where that left a thing to be placed in hand the pointer's
place is noted (`formplace::came`). `formplace::press` uses a press up whole also where the
pointer is still at that place; every `formplace::back` forgets the place, so a later door
or press starts anew. `formplace::look`, run at idle after a tab or window is closed
(`delete_ctx`), also rewrites the standing sentence of a form whose place is the current
window again. At a real press a window manager's grab makes the server send the area a `Leave`
(`NotifyGrab`) and an `Enter` (`NotifyUngrab`) just before the `ButtonPress`: paid there, the
form armed and the engine got that same press with a symbol in hand.

What the last pass added. `formplace::press`, which the drawing area's `<ButtonPress>` asks
in the place of `formplace::back`, notes the button of a press that paid;
`formplace::under`, asked first by the area's `<ButtonRelease>` and `<Motion>`
(`set_bindings`), ends the event there for that button's release, once, and for a motion
that comes while that button is down. The engine and the forms' own release hooks see
nothing of that click. `formplace::key`, called from the one binding of the key tag every
drawing area carries ahead of its own bindings (`key_window_attach`), after that binding
has made the key's window current: `formplace::back 0`, unless nothing is owed or the key
is only a modifier. The binding does not end there, so the key goes on to the area's own
bindings and to the engine. In `formplace::back`, where the `placement paused` line is set,
the form's mark of a refusal is cleared (Create Instance alone has one): it is what
`ciform::after_drop`, the second road, asks before it arms.

## Limits

- **What is owed is paid at these doors**: the pointer coming into the form's sheet, a hand's
  change of tab, a press on that window's toolbar or menu bar, the first press in its sheet,
  and a key typed in its sheet (a modifier alone excepted). A designer who brings the form's tab in front by closing the tab before it and
  clicks at once therefore clicks twice: the first click arms, the second puts down. A
  window that is in the middle of a command pays at the next of these doors.
- **An `Enter` that is no coming in pays nothing** (a grab begins or ends with the pointer
  where it was: a window manager's at a real press, and its own drag of the window with the
  pointer over the sheet). The form does not arm by itself there: as after Ctrl-W with the
  pointer at rest, the first press arms and the second puts down. (A press on the menu bar
  is a door of its own: it pauses the form, above.)
- **After a typed line that changes the tab** (no tab is closed) the form's line keeps the
  sentence of before with its reason, `shows another sheet now`, until a door pays: the
  first press, the form's key, the pointer coming in. (Until issue 2448: the line now follows
  the tab that is in front.)
- **A press at the very place where the pointer's coming in armed the form's symbol, the
  pointer not moved since, is used up whole**: nothing is put down, the symbol stays in
  hand, the next press puts it down. (Issue 2448: the place is the one the coming in itself
  reports, a motion elsewhere ends this, and so does an Escape.) It is for a display whose server sends an `Enter` of the normal
  mode just before a press (none was seen): the form would arm unseen and that press put the
  symbol down. What the form's key or a field armed, the door after a change of
  tab, or a press that paid, is not held back; a key typed between the coming in and the
  press does not lift it.
- **One notch of the wheel as the first press** is used up as any press that pays: the view
  does not move at that notch, the cell of the fields is in hand, and the next notch moves
  the view. A double click as the first press: its second press is the engine's, as a
  double click on the sheet always was.
- **A key that pays leaves the form paused, whatever the key's own command is**: the form
  arms nothing by itself after it, also when the pointer then comes into the sheet (the
  debt is paid). It goes on at its own key, at a cell edited, or asked again. A key the
  waveform viewer takes for itself never reaches a sheet and pays nothing.
- **A move or a copy still in hand in another window** when the pointer comes back into the
  form's sheet is not looked for, there or in a third window: the symbol is armed all the
  same, as the form's key typed there always armed it. (Issue 2448: each window has the
  engine's record of its own gesture, so neither takes the other's.)
- **Escape typed in another tab of the main window** closes the form, as before; a symbol
  the form holds in hand in its own tab, which is not in front, is given up by a visit.
- **The Library Manager's `Place symbol`** arms for the current window, as it did (measured,
  see Open 4); its line names that window's sheet since issue 2448. The Add Wire Label form and the Add Pin form, which did the same, took this
  issue's rule in issue 2399.
- **The form's status line is one line**, and the form grows as wide as its line, as it
  did for a long cell name; a sentence that says why nothing is in hand wraps within the form
  since issue 2448. A form made narrower by hand cuts the line's end; its buttons
  stay in view.
- **Without a display** there is no form (`xschem create_instance` does nothing there, as
  before).

## Open (the user's to decide)

1. **A sheet loaded into the window of the key, or a way down in it, while the form is
   up**: the form goes on in what that window shows (built: as it always did with one
   window; rows CI12a to CI12f of `test_create_instance` hold it). The other way: nothing
   is armed and the sentence `shows another sheet now` until the key is pressed there again.
2. **Another tab in front of the tab of the key**: nothing is armed and the sentence
   (built). The other way: the form follows the tab in front, as it did before, where a
   click in the new tab armed a second symbol while the first stayed in hand in the tab
   that was left.
3. **The status line names the sheet** when the symbol was armed from another window
   (built). The other way: the line as it was, which does not say where the symbol waits.
4. **The three other doors that put something in hand in the window the pointer crossed
   last**, each measured with a real pointer and not changed: the Library Manager's `Place
   symbol`, the Add Wire Label form and the Add Pin form (opened from one window, the
   pointer across another to the form, the name typed: the label or the pin is in hand in
   the window that was crossed). The Library Manager has no window it was opened for; the
   two forms have one, and took this issue's rule in issue 2399 (their own file).

## Tests

`tests/headless/test_create_instance_in_the_window_it_was_opened_from_2378.tcl`, on three
arms (`--nogui`, the display, `--logdir`); a real pointer walks from one window across the
other to the form. Seen red on the code before the change:
`doc/claude/left_1915_batch/receipts/R15-B10d-fix.md`. The rows D (a symbol in hand before a
sentence), X (a tab made a window of its own, the sheet closed, a visit that raises) and the
pointer's return in the rows R, seen red before their change:
`doc/claude/left_1915_batch/receipts/R15-B10d-repair.md`. The rows P (a press on the
toolbar), Q (the first press with the pointer at rest) and E (Escape in the form's field):
`doc/claude/left_1915_batch/receipts/R15-B10d-last.md`. The rows J (an `Enter` of the
pointer coming in, generated, and a press at the same place; a control with one motion
between) and W1 (the form's line once the tab before it is closed) in the same part. The rows H (a real hand: the X server's own keys
and button, `tests/headless/real_keys.py`; a named `skip:` where they cannot be made), seen
red on the join of the batch before their change: the part `One more pass` of the same
receipt. The rows K (a key typed in the
sheet while the form owes there), G (the right button as the press that pays) and the end
of row P1 (nothing armed at the click after
`placement paused`): the part `The last small pass` of the same receipt.
`tests/headless/test_create_instance.tcl` (the form's older suite) prints the gate's
`OVERALL:` line since then and is registered for the display arm; without a display it
prints a `skip:` line and its banner.
