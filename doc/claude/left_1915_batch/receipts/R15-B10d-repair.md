# R15-B10d, third commit: what a form had in hand before a sentence, a tab made a window, the key's letter (issues 2378 and 2399)

Base `5c4b0a0c4`; on top of issue 2377's three commits, issue 2378's commit `6217fb2e3` and
issue 2399's commit `b72a4a267`. Tcl only (`src/xschem.tcl`, one line of
`src/create_instance.tcl`); no C. A second reading of the two commits found the fault's road
cured in the three forms and six things beside it; this commit is what was done about them.

**Procs added** (`src/xschem.tcl`, namespace `formplace`): `owe`, `own`, `back`, `look`; the
variable `formplace::owed`.
**Procs changed** (`src/xschem.tcl`): `formplace::give_up` (a refused give-up is noted),
`formplace::again` (the key as it is typed), `addlabel::not_placed`, `addpin::not_placed`
(one call each), `addlabel::arm`, `addpin::arm` (two lines moved before the answer `kept`),
`set_bindings` (one call in the drawing area's `<Enter>`), `tab_by_hand` (one call after
idle), `clone_canvas_bindings` (a standing form's hook and Escape on the new canvas),
`delete_ctx` (one call after idle). `src/create_instance.tcl`: `ciform::not_placed` (one
call).
**Not changed**: `formplace::visit`, `where`, `note`, `sentence`, `hook`, `grab_esc`; every
`after_drop`, `escape`, `on_destroy`; no proc of issue 2377; the Library Manager; no C.
`git diff --numstat -- src/` for the whole commit: 86 lines added and 10 taken out in the two
form files (57 of them the owed give-up: 34 of code, 23 of comment), and the two quiz answers.

## What was found, and seen again before anything was changed

Each as rows of the two suites against the unchanged code of `b72a4a267`, on a private
display with a real pointer (window A left, window B in the middle, the form on the right).

| what a designer does | what they got |
|---|---|
| Create Instance has a symbol of cell `dev` in hand in A; a move is in hand in B; the Cell field is changed to `dev2` | the sentence; back in A the `dev` still rides the pointer; ONE click puts a `dev` down where the fields say `dev2` |
| the same, and the form's `Close` in that moment | the form is gone, A holds a symbol in hand with no form; one click puts it down |
| Add Wire Label (Add Pin) has `n1` in hand in A; a move in hand in B; the name changed to `zz` | the sentence; one click on A's wire puts `n1` down; the list stays `zz n2`; nothing armed |
| the same, and the form's `Close` | `n1` in hand in A with no form; one click puts it down |
| Add Wire Label asked in A, Create Instance asked in B (which then always holds a symbol); after a drop in A the name in hand is changed while B is in front | `n2` put down by the next click in A where the field says `zz`; the list not made shorter |
| a form's tab with its thing in hand is made a window of its own (`Detach`), two clicks, no key | the first click puts the thing down, then nothing is armed; label and pin keep `n1` on the list |
| the main window's close button closes the form's sheet while another window is current | the form goes on saying `placing ... in 'sheetA.sch'` |
| a sentence of the Add Pin form | `press P` (the menu's capital for the plain key `p`; Shift-P is another command) |
| after a sentence, the pointer back in the form's own sheet | Create Instance: the next click arms; label and pin: nothing, the sentence stays |

## What it does now

- **A give-up that was refused is owed.** `formplace::give_up` notes it (`formplace::owe`,
  with `had` 1: the form had a thing armed there); each form's `not_placed` notes that a
  sentence stands (`had` 0). `formplace::back` pays what is owed in the window that is
  current: at every drawing area's `<Enter>`, after the engine's own handling made that
  window current and before any press there, and after a hand's change of tab. A debt of a
  place that is closed goes; one of a tab not in front, of another window, or of a window in
  the middle of a command waits.
- **The form's own thing, and nothing else.** `formplace::own`: the form had one armed there
  when it was refused, and what is in hand there is of its kind (Create Instance: a symbol
  to be placed; label and pin: a form's preview, the label's being the one the engine marks
  as a net label). It is given up by the form's own `abort_if_placing`. Anything else that
  rides the pointer there is left alone and nothing is armed over it. (Not so for a symbol
  of the designer's own chosen through that window's toolbar or menu bar while a debt
  stood: it is of the Create Instance form's kind and was given up at the pointer's return.
  The next commit pays the debt at the bar's press: `R15-B10d-last.md`.)
- **Where the form still stands in that place with nothing armed, its own `arm` runs**: the
  road of a changed field, so the thing the fields say now is in hand and the status line
  says `placing ...`. A form that is gone leaves the give-up alone.
- **A canvas that is made** (`clone_canvas_bindings`, called by the engine for a new window
  and for a tab made a window of its own) gets a standing form's release hook and Escape.
- **A place that is closed**: `formplace::look`, after idle from `delete_ctx`, says the
  `closed` sentence in a standing form.
- **The key**: one letter small (`press p`), a chord with `-`.
- No line in the session log for any of it (row L1 of both suites: the same lines whether
  the pointer went round or across).

## Rows

Issue 2378's suite (37 rows with the session log): D1 (the Cell changed), D2 (the form
closed), D3 (the control: a move of the designer's own in the form's window is not given up
and nothing is armed over it), X1 (the tab made a window of its own, two clicks), X2 (the
sheet closed by the main window's close button), X3 (a visit whose script raises takes the
way back), R8 (the tab of the key brought in front by its tab button, the pointer at rest);
R2 to R5 now read the state at the pointer's return, before the form's key. L1 says what it
holds: the same lines round and across, and the line of the device.

Issue 2399's suite (65 rows with the session log): the same D1, D2, D3, X1, X2, R8 once for
each form, R2 to R5 as above, D4 (the two forms up at once), `press p` in every sentence of
the Add Pin form.

`tests/headless/test_create_instance.tcl` (the form's older suite, 75 rows): a green row is
counted, a red row ends in `FAIL`, the suite prints `OVERALL: ok (<count> checks)` and then
`RESULT:` last; one line in the display list of `tests/run_regression.tcl`.

## Seen red

The rows of this pass against the unchanged `b72a4a267` when they were first written: issue
2378's suite 5 red of 35 (R2, D1, D2, X1, X2), issue 2399's 16 red of 61 (D1, D2, X1, X2 of
both forms, D4, and the Add Pin form's sentences by the key's letter). The final rows
against the cure taken out in memory (mutants r01, r06, r09, r10 in one copy of the suite):
8 red of 35 (R2 to R5, D1, D2, X1, X2) and 19 red of 61.

| mutant (one proc changed in the running program) | red rows, issue 2378's suite | red rows, issue 2399's suite |
|---|---|---|
| r01 the debt is never paid | R2 R3 R4 R5 D1 D2 | R2 to R5, D1, D2 of both forms, D4 |
| r02 paid for a thing that is not the form's | D3 | D3w D3p |
| r03 armed over a thing that is not the form's | D3 | D3w D3p |
| r04 a refused give-up not noted as one of a thing the form had | D1 D2 | D1w D2w D1p D2p D4 |
| r06 a canvas that is made gets no hook | X1 | X1w X1p |
| r09 a closed place is not looked for | X2 | X2w X2p |
| r10 the key said as the menu writes it | | R1p to R5p, D1p, D3p, X2p |
| r11 the way back not taken where the script raises | X3 | |
| r12 a hand's change of tab pays nothing | R8 | R8w R8p |

The older suite under one mutant (`ciform::resolve` answers nothing), its whole output given
to the gate's own rule (`banner_complete` and `regression_case_failed` of
`tests/banner_rule.tcl`) beside the clean output: see the figures below.

## Figures

With the cure, each suite alone through `tests/headless/run_suites.sh`, on a private display
(1920x1080, openbox), checks green:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| issue 2378's | 1 | 36 | 37 |
| issue 2399's | 1 | 63 | 65 |
| issue 2377's (`test_simulate_callback_in_its_own_window_2377`) | 16 | 53 | 55 |
| `test_create_instance` | no result, as on the landed code (it needs Tk from its first row) | 75, three runs | 75 |
| `test_startup_quiz` | 868 | 953 | 953 |

The forms' own suites and the neighbours of the procs that changed, each alone on the three
arms, all green: `test_add_wire_label`, `test_sch_add_pin`, `test_add_pin_lib_symbol_view`,
`test_placement_preview_doors`, `test_sympin_drop_log` (no display: its own skip),
`test_left_form_and_thing_in_hand_2373`, `test_form_given_up_is_no_live_line_2329`,
`test_f3_command_options_2390`, `test_overbar_2389`, `test_pin_type_edit`,
`test_pin_names_stay_on_a_symbol_sheet_2046`, `test_put_down_selects_2303`,
`test_own_deselect_line_2278`, `test_hash_label_crash_0156`, `test_selflog_grep_guard`,
`test_issue_stamp`, `test_home_isolation`, `test_registered_banner_1626`,
`test_regression_concurrency_1476`, `test_new_tab_door_writes_its_line_2171`,
`test_log_lines_replay_as_the_session_went_2232`, `test_clone_canvas_bindings` (no display:
no result, as on the landed code), `test_cmdmode_0201`,
`test_alt2_new_tab_and_menu_keys_1981`, `test_cadence_window_hop_log` (no display: its own
skip); on the display arm `test_cmdmode_descend_0201`, `test_pin_marker_1724`,
`test_rdw_keys_1245`, `test_calc_pick`. `test_startup_quiz` was red once in this pass (row
A9: an explanation holds 420 characters; the two answers lengthened here measured 421 and
431) and is green with the answers shortened. No whole regression was run.

The older suite's whole output given to the gate's rule: clean, `banner_complete` answers 1
and `regression_case_failed` 0, no line ends in `FAIL`; under the mutant 13 of its 75 rows
are red, each a line that ends in `FAIL`, `banner_complete` answers 0 and
`regression_case_failed` 1.

## Left as it is

- The debt is paid by the pointer's coming in and by a hand's change of tab. A script that
  makes the form's window current pays nothing.
- With a move still in hand in another window, the pointer back in the form's sheet arms
  there all the same, as the form's key typed there always did: two things are then in hand
  in two windows and the one armed last has the engine's one record of a gesture under way.
- A window closed with a thing in hand leaves that record open until the next gesture (older;
  rows X2 close it themselves so that the rows after them count no engine line of theirs).
- The two lines moved in `addlabel::arm` and `addpin::arm` have no row of their own: with
  the hook put on at the canvas's making, no road without it was found.
