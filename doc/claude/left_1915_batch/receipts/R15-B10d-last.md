# R15-B10d, fourth commit: a debt paid at a bar's press and at the first press in the sheet; a form's Escape in its own window (issues 2378 and 2399)

Base `5c4b0a0c4`; on top of `37bfe7347` (the repair after the second reading). Tcl only; no C.
A closing read of that commit found the owed give-up to hold at the pointer's return and at
a hand's change of tab, and three roads of a hand beside them.

**Procs changed** (`src/xschem.tcl`): `formplace::back` (an argument `arm`; it answers how
much was paid; the line of a form that stands is set where nothing is armed),
`menu_window_current` (one call), `set_bindings` (the drawing area's `<ButtonPress>`: one
test before the engine's own handling), the `<Key-Escape>` of the label and pin forms' own
windows; the comment above `tab_by_hand`. **Proc added**: `formplace::escape`.
`src/create_instance.tcl`: the `<Key-Escape>` of the form's own window.
`git diff --numstat -- src/`: 39 lines added and 13 taken out in `src/xschem.tcl`, 1 and 1 in
`src/create_instance.tcl`. Of these the bar's press and the sheet's press together are 27
added (12 of comment) and 9 taken out; the form's Escape 12 added (4 of comment) and 3 taken
out; the comment above `tab_by_hand` 1 and 2.

## What a designer got, seen again on `37bfe7347` before anything was changed

| what a designer does | what they got |
|---|---|
| Create Instance owes in window A (its symbol of before still in hand there, the Cell changed while a move rode in B); a press on A's toolbar `Insert Symbol`, a symbol of their own chosen; the pointer into A's sheet | their symbol is gone; the form's cell is in hand |
| a form armed in tab A; tab T in front, a move taken there by keys, the field changed, the move put down; T closed by Ctrl-w (or a typed switch to A) with the pointer at rest; one click | the OLD thing is put down (label and pin: the list is not made shorter, the sentence stands) |
| a move of the designer's own rides in window B; Escape typed in a form's field | the form closes and the move in B is given up |
| a move of the designer's own rides in the form's window at the pointer's return | left alone, but the form goes on saying `not placing: put down what is in hand in the window in front ...` |

## What it does now

- **A press on the window's toolbar or menu bar** pays what a form owes there before the
  bar's command begins (`menu_window_current`, which `bar_press_window` and every cascade go
  through): the form's own thing is given up, nothing is armed, and the form says
  `placement paused (another action took over) -- edit the cell or reopen to resume` (the
  label and pin forms: `edit the name`, their own words). A press that is refused (the
  window in front in the middle of a command; a copy riding there) pays nothing.
- **The first press in a drawing area** pays before the engine handles it. A press that
  paid is used up: nothing is put down, nothing is selected. The form then has in hand what
  its fields say, as after the pointer's return; a form that is gone leaves nothing in hand.
  With nothing owed the press costs one call that reads the size of an empty dict (0.32
  microseconds, timed over a million calls in `tclsh` 8.6 with the proc's own head), and
  goes on as before.
- **Escape typed in a form's own field** (`formplace::escape`): the form's own `escape`,
  then the engine's Escape only where the window that is current is the form's place.
- **The line of a form that stands is made true** where its debt ends with nothing armed.

## Rows and mutants

Issue 2378's suite: P1 (the toolbar's `Insert Symbol` pressed while the form owes: the
designer's symbol alone in hand, still in hand at the pointer's return, put down by one
click; the line), P2 (the control: that press refused while the window in front is in the
middle of a command pays nothing), Q1 and Q2 (the form's tab in front again with the pointer
at rest, by Ctrl-w and by a typed switch: the first press puts nothing down, the next click
puts down a device of the cell the fields name), E1 (Escape typed in the form's field: the
move in the other window stays in hand); D3 now reads the `placement paused` line.
Issue 2399's suite: Q1, Q2 and E1 once for each form, M1 (the label form's debt and a pin's
preview in hand in its window: the pin stays in hand), D3 as above.
`tests/headless/test_create_instance.tcl`: with no display one `skip:` line and its banner.

Each row red on `37bfe7347` before the change: P1, Q1, Q2, E1 of issue 2378's suite; Q1,
Q2, E1 of both forms in issue 2399's; D3 of both suites and M1 by the line. P2 is a control
and is green before and after.

| mutant (one thing of the product changed in the running program) | red rows, issue 2378's suite | red rows, issue 2399's suite |
|---|---|---|
| a press on the bars pays nothing | P1 | |
| a press on the bars arms the form's thing | P1 | |
| a press in the sheet that pays is not used up | Q1 Q2 | Q1w Q2w Q1p Q2p |
| a press in the sheet pays nothing | Q1 Q2 | |
| Escape typed in a form's field runs the engine's Escape in whatever window is current | E1 | E1w E1p |
| the label's preview is not told from the pin's | | M1 |
| the line is not made true where nothing is armed | D3 P1 | |

One more mutant (a debt of a window that is not the current one is paid, the busy test
left in) leaves every row green: row P2's refused press pays nothing for two reasons at
once (its window is not made current, and the window in front is busy).

## Figures

With the change, each suite alone through `tests/headless/run_suites.sh`, on a private
display (1920x1080, openbox), checks green (`--nogui` / display / `--logdir`):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| issue 2378's | 1 | 41 | 42 |
| issue 2399's | 1 | 70 | 72 |
| `test_create_instance` | 0 and one `skip:` line (it had no verdict) | 75 | 75 |
| issue 2377's | 16 | 53 | 55 |
| `test_toolbar_own_window_2375` | 2 | 28 | 30 |
| `test_tab_menu_save_names_its_tab_2344` | 0 | 34 | 34 |
| `test_small_device_pick_and_pins_alone_2396` | 139 | 141 | 150 |
| `test_close_other_window_1720` | its own skip | 137 | 137 |
| `test_wave_second_form_steps_2307` | 6 | 15 | 15 |
| `test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363` | | | 70 |
| `test_wave_viewer` | | 538 | 541 |
| `test_startup_quiz` | 868 | 953 | |
| `test_issue_stamp`, `test_selflog_grep_guard`, `test_home_isolation` | 102, 394, 123 | 102, 394, 123 | |
| `test_add_wire_label`, `test_sch_add_pin` | 235, 34 | 224, 25 | |

On the display arm also green: `test_form_given_up_is_no_live_line_2329` (57),
`test_put_down_selects_2303` (127), `test_placement_preview_doors` (212),
`test_left_form_and_thing_in_hand_2373` (54), `test_f3_command_options_2390` (80),
`test_cmdmode_0201` (125). The registered suites that name `formplace`,
`bar_press_window` or `menu_window_current` are issue 2378's, `test_toolbar_own_window_2375`,
`test_close_other_window_1720` and `test_wave_second_form_steps_2307`: all in the table.
The suites of issues 2381 and 2385 are not in the tree this was built in. No whole
regression was run.

## Left as it is

- A KEY typed in the sheet pays nothing: with the form's tab in front again and the pointer
  at rest, a key that puts a symbol of the designer's own in hand (Insert) comes before any
  door that pays, and the first press then takes that symbol for the Create Instance form's.
  (No longer so: the part `The last small pass`, below.)
- After `placement paused` the Create Instance form arms again at the next click in its
  sheet (its older second road, kept as it is): the click that puts the designer's own
  symbol down leaves the form's symbol in hand. (No longer so: the same part.)
- A move still riding in another window at the pointer's return: as before.

## The last small pass (fifth commit, on `14b388676`): a key typed in the sheet pays; the second road is off where the line says paused; the press that pays is used up whole

Tcl only; no C. **Procs added** (`src/xschem.tcl`): `formplace::key`, `formplace::press`,
`formplace::under`. **Changed**: the one binding of the key tag in `key_window_attach` (a
second call after the first); `formplace::back` (where the `placement paused` line is set,
Create Instance's mark of a refusal is cleared); in `set_bindings` the drawing area's
`<ButtonPress>` (it asks `formplace::press`), `<ButtonRelease>` and `<Motion>` (each asks
`formplace::under` first). `git diff --numstat -- src/` of this commit: 30 lines added and
8 taken out in `src/xschem.tcl`: the key and the second road 13 and 1 (6 of comment), the
whole click 17 and 7 (4 of comment).

### What a designer got, seen again on `14b388676` before anything was changed

The rows were written first and started against the unchanged product (display arm): the
Create Instance suite 4 red of 45, the label and pin suite 6 red of 78.

| what a hand does | got | row |
|---|---|---|
| a form armed in tab A; tab C in front, a move taken there, the field changed (a debt in A), the move given up; tab A in front again by a typed line, the pointer at rest; the Insert key, a symbol of the designer's own chosen; one click | Create Instance: the click gives the designer's symbol up and leaves the form's cell in hand. The three forms: the sentence of before stands over the designer's command | K1 |
| the same state; Escape typed in the sheet | the form closes; its debt is left standing | K2 |
| the same state; the form's own key typed in the sheet | the form arms; its debt is left standing | K3 |
| a press on the toolbar's `Insert Symbol` while the form owes (row P1), then the click that puts the designer's symbol down | Create Instance arms its own cell at that click (the second road), under a line that says `placement paused` | P1 (its end) |

The whole click (rows G) was written after the cure of the key was in the copy and was not
started against `14b388676` itself: what a designer got there is the measure of the closing
look, by a real pointer (the right button as the press that pays: no menu, and at its
release the thing the fields say is put down; button 1 with the pointer moved while it is
down: the label's name is left in the sheet and a rectangle begins). The rows are seen red
with the press used up alone, as that commit had it (the third mutant of the second table).

### What it does now

A key typed in a drawing area, once its window is current, pays what a form owes there as a
press on the bars does: the old thing is given up, nothing is armed, the line reads
`placement paused ...`. The key is not used up: the Insert key puts the designer's symbol in
hand and the next click puts it down; Escape closes the form; the form's own key arms what
its fields say now. A key that is only a modifier pays nothing. Where the line reads
`placement paused` the Create Instance form arms nothing at a click.

The press that pays is used up whole: the engine and the forms' release hooks see neither
that press, nor a motion while its button is down, nor its release. With any button nothing
is put down, picked, dragged or begun by that click, and the right button brings no menu.

With nothing owed the key's test is one call and one `dict size`: 0.20 microseconds a key
(tclsh, 200000 turns).

### Rows and mutants

Rows K1 to K4 in `test_create_instance_in_the_window_it_was_opened_from_2378.tcl` and, for
each of the two forms, in `test_label_and_pin_forms_in_the_window_they_were_opened_from_2399.tcl`;
row P1's end (`devices, in hand` after the click). K4 (a modifier alone) is a control: it is
green before and after. Row G1 (the right button as the press that pays) in both suites,
for the three forms; row G2 (button 1, the pointer moved while it is down) for the label and
the pin form.

| mutant (one change of the product in the running program) | red in the Create Instance suite | red in the label and pin suite |
|---|---|---|
| a key pays nothing (the tag's binding as it was) | K1 K2 K3 | K1w K2w K3w K1p K2p K3p |
| a key that pays arms the form's thing (`formplace::back` with no `0`) | K1 | K1w K1p |
| a modifier pays as any key | K4 | K4w K4p |
| a key that pays is used up (`break`) | K1 K2 K3 | K1w K2w K3w K1p K2p K3p |
| the mark of a refusal is not cleared where the line says paused | K1 P1 | not run there: these two forms have no such road |

| mutant of the whole click | red in the Create Instance suite | red in the label and pin suite |
|---|---|---|
| the release of the press that pays goes on to the engine | G1 | G1w G1p |
| a motion while that button is down goes on to the engine | not run there: no row moves the pointer there | G2w G2p (and N4p, the first row of the group after it: the rectangle the mutant leaves begun) |
| the press is used up alone, as in `14b388676` | G1 | G1w G2w G1p G2p |

### Figures (each suite alone; `--nogui` / the display / `--logdir`)

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_create_instance_in_the_window_it_was_opened_from_2378` | 1, its rows a named `skip:` | 46 | 47 |
| `test_label_and_pin_forms_in_the_window_they_were_opened_from_2399` | 1, its rows a named `skip:` | 82 | 84 |
| `test_create_instance` | 0 and a `skip:` line | 75 | 75 |
| `test_simulate_callback_in_its_own_window_2377` | 16 | 53 | 55 |
| `test_toolbar_own_window_2375` | 2 | 28 | 30 |
| `test_tab_menu_save_names_its_tab_2344` | 0 | 34 | 34 |

On the display arm, each alone, green: `test_add_wire_label` (224), `test_sch_add_pin` (25),
`test_form_given_up_is_no_live_line_2329` (57), `test_put_down_selects_2303` (127),
`test_placement_preview_doors` (212), `test_left_form_and_thing_in_hand_2373` (54),
`test_f3_command_options_2390` (80), `test_close_other_window_1720` (137),
`test_mid_drag_other_button_turn_or_key_2304` (60), `test_wave_second_form_steps_2307` (15),
`test_startup_quiz` (953), `test_sympin_drop_log`, `test_pin_type_edit`,
`test_add_pin_lib_symbol_view`, `test_own_deselect_line_2278` (9), `test_overbar_2389` (113),
`test_hash_label_crash_0156` (23), `test_pin_names_stay_on_a_symbol_sheet_2046` (147),
`test_push_schematic_menu_asks_already_open_2350` (11), `test_raw_read_dispatch` (139);
`test_issue_stamp` (102) and `test_selflog_grep_guard` (394) with no display.
`test_action_log_libmgr` gives no result when started this way, the same on `5c4b0a0c4`: it
asks for a variable of its own harness and is not a registered case. No whole regression
was run.

### Left as it is

- The wheel and a double click as the click that pays were measured by the closing look on
  `14b388676` and not again after this change: a notch's release is now used up with its
  press; a double click's second press was and is the engine's.
- Two buttons at once: a second button pressed while the button that paid is down clears
  the mark; the first button's release then goes on to the engine.
- The whole click's rows drive a generated motion that carries the button's state and moves
  the real pointer; the pointer's own motion events, which carry no button, go on to the
  engine.

## One more pass (on the join `e31414b25`): the first press after the tab comes back put a device down, by a real hand

Tcl only; no C. **Changed** (`src/xschem.tcl`): in `set_bindings` the drawing area's `<Enter>`
asks `formplace::back` only for an `Enter` of the mode `NotifyNormal`. `git diff --numstat --
src/` of this commit: 4 lines added and 1 taken out (3 of the 4 comment).

### What a designer got, measured first on the join and on the tree before (a real pointer, real keys: the X server's own events)

Create Instance by `i` in the tab, the cell typed; the tab bar's ` + `; one click in the new
tab's sheet; Ctrl-W with the pointer at rest; the left button pressed and held; let go.

| | the join `e31414b25` | the tree before `5c4b0a0c4` |
|---|---|---|
| after the click in the new tab | nothing armed there; `not placing: press i in the sheet you mean (...)` | a second symbol armed in the new tab |
| after Ctrl-W | nothing in hand, the sentence stands | the first symbol still in hand, the line `placing ...` |
| the button held | one device more, the title `*`, nothing in hand, the line `placing ...` | one device more, the title `*` (the thing that was in hand) |
| the button let go | the next one in hand | the next one in hand |

### Why

At a real press the window manager's grab makes the X server send the drawing area a `Leave`
(mode `NotifyGrab`) and an `Enter` (mode `NotifyUngrab`) just before the `ButtonPress` (read by
a tag ahead of the area's own bindings and a trace of the procs; the pair comes before every
real press). The `<Enter>` door took that `Enter` for the pointer coming in: it paid what the
form owed and armed. The press found nothing owed, went to the engine with a symbol in hand,
and the engine put it down. A press made by `event generate` brings no such pair, which is
why the rows with generated events stayed green.

### What it does now

The same road: the button held puts nothing down, the sheet is not marked changed, the cell
of the fields is in hand (the press paid and is used up whole); the next click puts it down.
The same for the label and the pin form. The pointer truly coming into the sheet arms as
before.

### Rows and mutants

Rows H1 (the road above, by `tests/headless/real_keys.py`) in both suites, for the three
forms; a named `skip:` where real keys cannot be made or the tabs are off. Row H2 in the
Create Instance suite is a control (green before and after): the form's second road, reached
by taking the debt away, puts nothing down at its click.

Seen red on `e31414b25` before the change (the display arm): H1-2378 (the button held: 2
devices stand, nothing in hand, the sheet changed; wanted 1, in hand, not changed); H1w-2399
and H1p-2399 (the button held: nothing in hand, `n1` on the sheet, the sheet changed).

| mutant (one change of the product in the running program) | red in the Create Instance suite | red in the label and pin suite |
|---|---|---|
| the `<Enter>` door pays at an `Enter` of any mode, as before | H1 | H1w H1p |
| the `<Enter>` door never pays | R2 R3 R4 R5 D1 D2 D3 E1 (the rows of the pointer's true return) | not run |

### Figures (each suite alone; `--nogui` / the display / `--logdir`)

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_create_instance_in_the_window_it_was_opened_from_2378` | 1, its rows a named `skip:` | 48 | 49 |
| `test_label_and_pin_forms_in_the_window_they_were_opened_from_2399` | 1, its rows a named `skip:` | 84 | 86 |
| `test_create_instance` | 0 and a `skip:` line | 75 | 75 |
| `test_load_notice_keeps_its_window_2400` | 2 | 26 | 26 |
| `test_tab_menu_close_in_a_busy_window_2381` | 0 | 23 | 23 |
| `test_tab_bar_doors_write_their_lines_2292` | 0 | 49 | 49 |
| `test_doors_count_places_first_2000` | green | green | green |
| `test_tab_menu_save_names_its_tab_2344` | 0 | 34 | 34 |
| `test_toolbar_own_window_2375` | 2 | 28 | 30 |

`test_simulate_callback_in_its_own_window_2377` on the display 53; `test_issue_stamp` 102 and
`test_selflog_grep_guard` 394 with no display. `test_startup_quiz` on the display: 960 green and
one red, row A8 (one topic holds seven questions since the join of the batch; not a question
of this item, and cured in the join). No whole regression was run.

## A guard (on `37e4342fc`): a press at the place where the pointer's coming in armed, with no motion since, is used up

Tcl only; no C. **Proc added** (`src/xschem.tcl`): `formplace::enter` (the drawing area's
`<Enter>` asks it in the place of `formplace::back`). **Changed**: `formplace::press` (a
press is used up also where the pointer is still at the noted place), `formplace::back`
(it forgets the place), the namespace's line (`came`), `formplace::look` (the form's line,
below). `git diff --numstat -- src/` of this commit: 21 lines added and 6 taken out: the
guard 14 and 4 (4 of the 14 comment), the form's line 7 and 2 (3 of the 7 comment).

Why: the rule that the first press after a form puts nothing down hung on the modes of
one display's `Enter` events. A display whose server sends an `Enter` of the normal mode
just before a press (none was seen) would have the form arm unseen and that press put the
thing down.

What it does now: where the pointer's coming in pays and leaves a thing to be placed in
hand, the pointer's place is noted. A press at that very place is used up whole; the thing
stays in hand and the next press puts it down. A motion to another place lifts it (the
place is what is compared; motion itself is not followed). What the form's key or field, the door after a
change of tab, or a press that paid armed is not held back.

Rows J1 (an `Enter` of the pointer coming in, generated, then a press at the same place:
no device, no name more; the next click puts it down) in both suites, for the three forms,
red on `37e4342fc` before the change (the click put the device, the name down). Rows J2
(the same with one motion between: the press puts down) are controls, green before and
after; so are the rows K3 (the form's own key typed with the pointer at rest, then a
click). The `Enter` is generated: no display here sends one of the normal mode just before
a press.

| mutant (one change of the product in the running program) | red in the Create Instance suite | red in the label and pin suite |
|---|---|---|
| the guard taken out of `formplace::press` | J1, and no other row | J1w J1p, and no other row |

**The form's line once its tab is in front again by the tab before it closed** (`formplace::look`,
run at idle after a tab or window is closed; 4 program lines added, 1 taken out, inside
the count above): the sentence of before gave a reason that was no longer so (`the window
this form was opened from shows another sheet now`); the line now reads `not placing:
click once in this sheet or press i` (the form's own key or menu entry, as its sentence
named it). Rows W1 in both suites, for the three forms, and the line read in the rows H1:
red before this change (the old sentence stood), green after. After a typed line that
changes the tab nothing is closed and the sentence of before stands until a door pays.

With nothing noted the press's test costs what it did (tclsh, 200000 turns: 0.35
microseconds, 0.37 before): the pointer is asked for only where a place is noted.

### Figures (each suite alone; `--nogui` / the display / `--logdir`)

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_create_instance_in_the_window_it_was_opened_from_2378` | 1, its rows a named `skip:` | 51 | 52 |
| `test_label_and_pin_forms_in_the_window_they_were_opened_from_2399` | 1, its rows a named `skip:` | 90 | 92 |
| `test_create_instance` | 0 and a `skip:` line | 75 | 75 |
| `test_load_notice_keeps_its_window_2400` | 2 | 26 | 26 |
| `test_tab_menu_close_in_a_busy_window_2381` | 0 | 23 | 23 |

`test_issue_stamp` 102 and `test_selflog_grep_guard` 394 with no display. No whole regression
was run.


