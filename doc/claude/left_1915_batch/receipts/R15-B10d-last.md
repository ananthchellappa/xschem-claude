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
- After `placement paused` the Create Instance form arms again at the next click in its
  sheet (its older second road, kept as it is): the click that puts the designer's own
  symbol down leaves the form's symbol in hand.
- A move still riding in another window at the pointer's return: as before.
