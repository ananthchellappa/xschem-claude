# 2399 — Add Wire Label and Add Pin put their label or pin in hand in the window they were opened from

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=2`

The Add Wire Label form and the Add Pin form are windows of their own. Each time a name was
typed, and each time a drop armed the next name, the label or pin was put in hand in whatever
window was current, and the current window follows the pointer: on its way from the sheet to
the form the pointer crosses another window's sheet, and the label was then in hand there.
Now each form places in the tab or window it was opened from, by the rule of issue 2378 (the
Create Instance form) and through the same piece of code; where that place is closed, has
another tab in front or cannot be reached, nothing is put in hand and the form's status line
says so. Suite:
`tests/headless/test_label_and_pin_forms_in_the_window_they_were_opened_from_2399.tcl`
(registered, both lists). Found while issue 2378 was built (its Open 4).

## What a designer did and saw

Two windows side by side (a second window by Ctrl-n), the form to the right of both. The key
`l` (Add Wire Label) or `p` (Add Pin) in the left window opens the form; the pointer goes to
the form across the window in the middle; two names are typed.

- The first name was in hand in the window in the MIDDLE. Back in the left window none
  followed the pointer.
- The first click on the left window's wire put nothing down. It could take the first name
  off the form's list all the same (the form counted a drop that never was), armed the
  second name in the left window, and left the first one in hand in the middle window.
- Opened from a window of its own, a form put ONE name in hand: after the drop the list in
  the form still read both names, the status line still said `placing` the first, and no
  next name was armed, where the main window arms the next after every drop. Escape typed in
  that window's sheet gave up the name in hand and left the form up.
- The Add Pin form picked the kind of pin (a pin of a symbol, or a pin device of a
  schematic) by the window the pointer crossed: asked in a symbol sheet, with a schematic in
  the window that was crossed, it put a pin DEVICE in hand in the schematic.

Nothing wrong reached a file by itself: a label in hand is not saved, and Escape in the other
window took it away.

## What it does now

- **Each form places in the tab or window it was opened from**: the one where its key was
  pressed, or whose Symbol > `Add Wire Label` (`Place symbol pin`) was picked. Whatever
  windows the pointer crosses on its way to the form, the name comes into hand in that one,
  and it follows the pointer when the pointer is back there. The window you were in stays
  the current one; with tabs the tab in front stays in front. While the name waits in a
  window that is not the current one the status line names the sheet:

  > placing 'n1' (+1 queued) in 'sheetA.sch' -- click ON a wire or pin there to drop; Esc finishes

  > placing 'n1' (inout) (+1 queued) in 'sheetA.sch' -- click there to place; Ctrl+MMB cycles type; Esc finishes

  Typed with the pointer in the form's own window each line reads as it did. The count
  `(+1 queued)` is written when a name comes to hand: with the whole list put in the field
  at once, and after a drop while more than one name is left. Names typed key by key leave
  the line of the first name as it was written (`placing 'n1' in 'sheetA.sch' ...`, no
  count) until the next name comes to hand.
- **One name in hand, in one place.** No window the form was not opened from gets a label
  or a pin, a click in such a window takes no name off the form's list, and the form's list
  is one name shorter only for a name that was put down.
- **Escape typed in the form, the form's `Close` button and the form's own close button**
  give up the name in hand in the window the form was opened from, wherever the pointer went
  meanwhile.
- **In a window of its own a form goes on as in the main window**: after each drop the list
  is one name shorter and the next name is in hand, and Escape typed in that window's sheet
  ends the placing and closes the form.
- **The Add Pin form picks the kind of pin by the sheet of the window it was opened from**:
  asked in a symbol sheet it places a pin of the symbol there, whatever the window that was
  crossed shows.
- **Opened again from another tab or window** (its key there), a form moves there: the name
  it held in hand in the place before is given up, and a click in the place before arms
  nothing and puts nothing down.
- **Nothing is put in hand, and one sentence in the form's status line** (the line at the
  form's foot), where the place the form was opened from cannot take the name. For Add Wire
  Label:

  > not placing: press l in the sheet you mean (the window this form was opened from is closed)

  > not placing: press l in the sheet you mean (the window this form was opened from shows another sheet now)

  > not placing: let the command under way in the window in front end, then press l in the sheet you mean

  > not placing: let the command under way in the window this form was opened from end, then press l there

  > not placing: put down what is in hand in the window in front, or press Esc there, then press l in the sheet you mean

  For Add Pin the same five with `press p`. The key named is the one the menu shows for the
  form's entry, said as it is typed: one letter in its small letter (the menu writes the
  plain key `p` of Symbol > `Place symbol pin` as a capital `P`, which reads as Shift-P,
  the key of another command), a chord as `Shift-P`. Where the menu shows no key, the
  sentence reads `use Symbol > Add Wire Label` (`use Symbol > Place symbol pin`) in its
  place. The second sentence is said where the form was opened from a tab of the main
  window and another tab is in front: a name the form left in hand in the tab of the key is
  given up then. The way out works as it is written: the key in the sheet that is meant
  makes that sheet's window the one the form places in. A name typed or changed in the form
  tries again as well.
- **After a sentence a form tries again by itself, back in its own sheet**: when the pointer
  comes into the sheet the form was opened from (with tabs: when that tab is in front
  again), the first name of the list is in hand there, with no key and no click, and the
  status line says `placing ...`. Until then the sentence stands. The Create Instance form
  does the same.
- **A name a form had in hand before such a sentence is not left behind.** A name is
  changed, or the form is closed, while the window in front holds a move, the symbol of a
  Create Instance form, or is in the middle of a command: the form's own window cannot be
  gone to at that moment, so the name of before is still in hand there. It is given up the
  moment the pointer is back in that window, before a click there can put it down; where the
  form still stands, the name its field says now is in hand; a form that was closed leaves
  nothing in hand. No name is put down that the field does not say, none twice, and the list
  is one name shorter only for a name that was put down. Only the form's own name is given
  up: a move or a copy that is in hand in that window by then stays in hand, and nothing is
  armed over it.
- **The form's tab in front again with the pointer at rest in the sheet** (the tab in front
  closed by its key, Ctrl-w; a typed line that changes the tab): no pointer comes in, so the
  FIRST PRESS in the sheet pays. That click is used up whole, with any button: it puts
  nothing down, selects nothing, drags nothing and begins no rectangle, also when the
  pointer moves while the button is down, and the right button brings no menu at that
  click. The name of before is given up, the name the field says now is in hand and is seen
  there, and the next click on the wire puts it down. With nothing owed a press is what it
  always was. So also by a real hand (the form by its key, two names, the tab bar's ` + `,
  one click in the new tab's sheet, Ctrl-W with the pointer at rest, the left button
  pressed and held): no name is put down and the sheet is not marked changed. Once the tab
  before it is closed the form's line says what a hand does now, `not placing: click once
  in this sheet or press l` (`press p`), in the place of a reason that is no longer so.
- **A press on that window's toolbar or menu bar** while a form owes there: the form's name
  of before is given up before the command of the bar begins, and the form arms nothing
  under it; its line reads `placement paused (another action took over) -- edit the name or
  reopen to resume`, the words these forms always had for it. The line reads the same where
  something of the designer's own (a move, a copy, a pin of the other form) rides in the
  form's window at the pointer's return.
- **A key typed in the form's sheet** while a form owes there (its tab in front again, the
  pointer at rest) pays as a press on the bars does, before the key's own command: the
  form's name of before is given up, the form arms nothing and its line reads `placement
  paused ...`; the list is whole. The key is not used up. The Insert key and a symbol of
  the designer's own chosen: that symbol is alone in hand and the next click puts it down.
  Escape closes the form with nothing left in hand. The form's own key arms the name the
  field says now. A key that is only a modifier (Shift, Control, Alt, Meta, Super, a Lock
  key) pays nothing. With nothing owed a key is what it always was.
- **Escape typed in a form's own field** gives up the form's name in the form's window and
  ends nothing in another window: a move that rides in the window in front stays in hand.
- **A tab made a window of its own** (the tab's `Detach`) while a form holds a name in hand
  there goes on as any window: each click on a wire puts one name down, the list is one
  name shorter and the next name is in hand.
- **The form's sheet closed while the form is up** (the main window's close button, another
  window being current): the form says at once that its window is closed.
- **A sheet loaded into the window of the key, and a way down or up in it, is still that
  window** (as the Create Instance form has it).
- **With one window, and with tabs in one window where the form is used in the tab it was
  opened from, everything is as it was**: the words of the status line, the drop on a wire,
  the next name of the list, `all labels placed`, F3 (which does nothing here: the form is
  its command's own form), Escape; the same with `persistent_command` on and off. Neither
  form counts a name up; the list in the name field is its only repeat.
- **The session log** gets the lines of a placement as before, the same whether the pointer
  crossed another window or not, and no line of a window made current for the arming.

## How

One piece of code for the three forms that ask a name first: the namespace `formplace` of
`src/xschem.tcl`, above `canvas_esc_release`. `formplace::note` notes the tab or window that
asks by its own number (`xschem get window_number`); `formplace::where` answers where that
place is now (`ok`, `other`: a tab with another tab in front, `gone`) and which drawing area
its clicks come through; `formplace::visit` carries a script out with that place current
(a switch that draws nothing and writes no line, the check that it arrived, issue 2377's
`simulate_callback_back` for the way back) or answers why not (`inhand`, `held`, `busy`);
`formplace::give_up` gives up there what a form holds in hand; `formplace::sentence` and
`formplace::again` make the sentence; `formplace::hook`, `formplace::grab_esc` and
`formplace::release_esc` put a form's release hook and its Escape on the own drawing area of
a window of its own. What moved: `ciform::visit` and the bodies of `ciform::where`,
`ciform::abort_in_place`, `ciform::note_place`, `ciform::grab_place_esc`,
`ciform::release_place_esc` and the sentences of `ciform::not_placed` went from
`src/create_instance.tcl` into `formplace`; the Create Instance form calls them there, and
every row of issue 2378's suite is green as it was.

Each of the two forms got `where`, `abort_in_place`, `not_placed` and `note_place`
(`addlabel::`, `addpin::`); its `arm` puts the name in hand through `formplace::visit` (the
Add Pin form's choice of the kind of pin, the name in hand and the count of drops are read
in the form's place); its `after_drop` takes the drawing area the release came through and
reads the place; `escape` and `on_destroy` give up in the place.

The two forms' keys are keys of the engine's own table, so their door runs in the middle of
the key's command, and the window of that key cannot be left then. A form asked again from
another window therefore does nothing at that moment and runs its door again once the key's
command is over (`formplace::note`, its argument `later`): the name in hand in the place
before is given up first, then the name is put in hand in the new place.

What was added after the second reading is in `formplace`, for the three forms, and is
written out in issue 2378's file (its How): `formplace::owe`, `formplace::back`,
`formplace::own`, `formplace::look`, `formplace::escape`, `formplace::key` (a key typed in
a sheet, from `key_window_attach`), `formplace::press` and `formplace::under` (the press
that pays, used up whole), the lines in `set_bindings` (the drawing area's `<Enter>`,
`<ButtonPress>`, `<ButtonRelease>` and `<Motion>`), `tab_by_hand`, `menu_window_current`,
`clone_canvas_bindings` and `delete_ctx`. In `addlabel::arm` and `addpin::arm` the release
hook and the Escape are put on the place's drawing area before the answer `kept` (a key
that changes nothing).

## Limits

- **What is owed is paid at these doors**: the pointer coming into the form's sheet, a hand's
  change of tab, a press on that window's toolbar or menu bar, the first press in its sheet,
  and a key typed in its sheet (a modifier alone excepted). A designer who brings the form's tab in front by closing the tab before it and
  clicks at once therefore clicks twice: the first click arms, the second puts down. A
  window that is in the middle of a command pays at the next of these doors.
- **A form knows its own name in hand by its kind** (a form's preview; the label's is the
  one the engine marks as a net label, so a pin's preview is not the label form's and the
  other way round).
- **An `Enter` that is no coming in pays nothing** (a grab begins or ends with the pointer
  where it was: a window manager's at a real press, and its own drag of the window with the
  pointer over the sheet). A form does not arm by itself there: as after Ctrl-W with the
  pointer at rest, the first press arms and the second puts down (issue 2378's file, its
  How and Limits).
- **After a typed line that changes the tab** (no tab is closed) a form's line keeps the
  sentence of before with its reason, `shows another sheet now`, until a door pays.
- **A press at the very place where the pointer's coming in armed a form's name, the
  pointer not moved since, is used up whole** (the place is what is compared): nothing is
  put down, the name stays in hand and the
  list is whole, the next press puts it down. It is for a display whose server sends an
  `Enter` of the normal mode just before a press (none was seen). A hand that comes in and
  stops at once, then clicks without having moved, loses that one click. What a form's key
  or its field armed, the door after a change of tab, or a press that paid, is not held
  back.
- **A key that pays leaves the form paused, whatever the key's own command is**: the form
  arms nothing by itself after it, also when the pointer then comes into the sheet (the
  debt is paid). It goes on at its own key, at a name typed, or asked again.
- **A move or a copy still in hand in another window** when the pointer comes back into the
  form's sheet is not looked for: the name is armed all the same, as the form's key typed
  there always armed it, and the thing armed last takes the engine's one record of a gesture
  under way.
- **A press on an object in another window, or in another tab, while a name is in hand**:
  the engine keeps one record of a gesture under way for the whole program and a press on
  an object takes it, before any code of a form runs; the engine's own line about a gesture
  armed twice is written then (older; the same with a symbol of Create Instance in hand).
  The name stays in hand in the form's window and the next click on a wire there puts it
  down (row B4).
- **Two forms asked in two windows** each hold their own thing in hand in their own window,
  as before.
- **The scripted doors** (`xschem add_wire_label -place`, `xschem add_sch_pin -place`,
  `xschem add_symbol_pin -place`) arm in the window that is current, as before: they are
  not the form.
- **The form's status line is one line**, and the form grows as wide as its line. Measured
  at 1366x768: 659 to 820 pixels wide with the five sentences (991 with the menu's entry in
  the place of the key), whole on the screen; made 420 wide by hand the line's end is cut
  and `Close` stays in view.
- **Without a display** there is no form (`xschem add_wire_label` and `xschem
  add_symbol_pin` do nothing there, as before).

## Open (the user's to decide)

1. **After a sentence, how a form goes on**: back in its own sheet the name is in hand again
   without a key or a click, and where no pointer came in the first press in the sheet arms
   it; the same in the three forms (built). After `placement paused` the three are alike:
   each waits for its field edited, its key, or the form asked again (the Create Instance
   form's older second road is off there and stays for its sentences of refusal). The other
   ways: only by a name typed or by the form asked again; or the next click for the three.
2. **The key the sentence names** is the one the menu shows for the form's entry, said as it
   is typed (built: `press l`, `press p`). The other way: the sentence always names the
   menu's entry.

## Tests

`tests/headless/test_label_and_pin_forms_in_the_window_they_were_opened_from_2399.tcl`, on
three arms (`--nogui`, the display, `--logdir`); every group of rows runs once for each
form, and a real pointer walks from one window across the other to the form. Seen red on
the code before the change: `doc/claude/left_1915_batch/receipts/R15-B10d-2399-fix.md`. The
rows D (a name in hand before a sentence; D4: two forms up at once), X (a tab made a window
of its own, the sheet closed) and the pointer's return in the rows R, seen red before their
change: `doc/claude/left_1915_batch/receipts/R15-B10d-repair.md`. The rows Q (the first
press with the pointer at rest), E (Escape in a form's field) and M (the label's preview
against the pin's): `doc/claude/left_1915_batch/receipts/R15-B10d-last.md`. The rows J (an
`Enter` of the pointer coming in, generated, and a press at the same place; a control with
one motion between) and W1 (a form's line once the tab before it is closed) in the same
part. The rows H (a
real hand: the X server's own keys and button; a named `skip:` where they cannot be made),
seen red on the join of the batch before their change: the part `One more pass` of the same
receipt. The rows K (a
key typed in the sheet while a form owes there) and G (the right button, and button 1 with
the pointer moved while it is down, as the press that pays): the part `The last small pass` of the same
receipt.
