# R15-B10d: the Create Instance form puts the symbol in hand in the window it was opened from (issue 2378)

Base `5c4b0a0c4`, on top of issue 2377's three commits. Tcl only (`src/create_instance.tcl`);
no C.

**Procs added** (`src/create_instance.tcl`): `ciform::where`, `ciform::visit`,
`ciform::abort_in_place`, `ciform::not_placed`, `ciform::note_place`,
`ciform::grab_place_esc`, `ciform::release_place_esc`; the variables `ciform::place`,
`ciform::refused`, `ciform::esc_was`.
**Procs changed**: `ciform::open` (one call), `ciform::arm`, `ciform::after_drop` (a second,
optional argument: the canvas of the release), `ciform::install_drop_hook`,
`ciform::is_recursive` (a third, optional argument: the window whose stack is read),
`ciform::escape`, `ciform::on_destroy`, `ciform::grab_esc` (one call), `ciform::legacy`.
**Not changed**: `ciform::placing`, `ciform::abort_if_placing`, `ciform::resolve`,
`ciform::set_fields`, `ciform::set_lcv`, `ciform::canvas_escape`, every proc of `mkinst`,
of the Add Pin and Add Wire Label forms, of the Library Manager; no proc of issue 2377
(`simulate_callback_back` is called as it stands).

## What the user saw and why

`ciform::arm` called `xschem place_symbol` for whatever window was current each time the
fields changed. The form is a window of its own, and the current window follows the pointer
onto a drawing area. Measured on the landed code with a real pointer (the main window on the
left, a window of its own in the middle, the form on the right; `B10/d/out/p1_before_wf.txt`):
the key `i` in the main window, the pointer across the other window to the form, the fields
typed: `in hand A=0 B=1`. Back in the main window nothing followed the pointer; one click
there put nothing down and armed a symbol there too (`in hand A=1 B=1`), and the engine wrote
its line of a gesture armed while another one was armed. Escape typed in the form gave up
the symbol of the window that was crossed last and left the other in hand with no form.

Measured beside it, the same cause in the form's own code:

- `ciform::is_recursive` read the stack of the current window (row `A6`: a cell let through
  for the window that was crossed, and refused for it, both wrong for the window of the key).
- `ciform::install_drop_hook` bound the main canvas alone, and a canvas made later keeps its
  own binding of the release, so the hook is never copied: in a window of its own no next
  symbol was armed after a drop (row `B1`), and Escape typed in that window's sheet left the
  form up (row `B2`).
- `ciform::legacy` (the `Legacy Xschem` button) opened the older dialog for the current
  window (row `A7`).
- With the form opened in a window of its own and its symbol given up there, a click in the
  main window armed a symbol in the main window (row `B4`: the hook armed for the current
  window).
- With tabs: the symbol in hand in the tab of the key, another tab brought in front, one
  click there: a second symbol in the tab in front, the first still in hand in the tab that
  was left (row `R2`).

## What changed

- `ciform::open` notes the tab or window that asks by its own number (`ciform::note_place`).
  Opened again from another one, the form moves there and gives up what it held in the place
  before.
- `ciform::where` answers where that place is now: `ok` (open, and its window shows it),
  `other` (a tab of the main window with another tab in front), `gone` (closed), with the
  name it has now and the canvas its clicks come through.
- `ciform::visit` carries a script out with that place current. From another window: the
  switch that draws nothing and writes no line (`xschem new_schematic switch <w> {} 0`),
  the answer read from `xschem get current_win_path`, the script, then
  `simulate_callback_back` (issue 2377's way back; with it `simulate_callback_quiet_switch`).
  It answers `inhand`, `held` or `busy` where it carried nothing out.
- `ciform::arm` resolves the place, tests the recursion against its stack, arms by a visit,
  and says `ciform::not_placed` where the place is not `ok` or the visit carried nothing
  out. Armed from another window, the status line names the sheet.
- `ciform::abort_in_place` gives the form's symbol up in the place (Escape, the form's end,
  empty fields, a recursion, a refusal). From another window it visits only while the form
  has a symbol armed.
- `ciform::after_drop` takes the canvas of the release: a release in a window that is not
  the form's is no drop. After a refusal the next click in the form's own sheet arms again.
- `ciform::install_drop_hook` and `ciform::grab_place_esc` put the hook and Escape on the
  own canvas of a window of its own (at the key, and at every arming: a tab made a window
  of its own has another canvas). What that canvas had for Escape is put back at the form's
  end.
- `ciform::legacy` asks the older dialog by a visit.

## What "another sheet" is (the choice the brief left)

The place is the tab or window, by its number. It "shows another sheet" where it is a tab
of the main window and another tab is in front: arming there would put a symbol in hand in
a sheet nobody sees. A sheet loaded into the same tab or window, and a way down or up in it,
is still that place: the form goes on in what its window shows, as it always did with one
window. Rows CI12a to CI12f of `test_create_instance` hold exactly that (a load and a way
down with the form up, then the fields set) and stay as they are. The other reading (any
change of the sheet refuses until the key is pressed again) is Open 1 of the issue file.

## Rows

Suite `tests/headless/test_create_instance_in_the_window_it_was_opened_from_2378.tcl`,
registered in both lists. The landed code was measured with this suite's file through the
landed tree's own launcher (a copy whose one `source` line names that tree's `scratch.tcl`).

| arm | this change | the landed code |
|---|---|---|
| `--nogui` | 1 of 1 | 1 of 1 (`N0`, a control) |
| display | 29 of 29 | 22 red of 29 |
| `--logdir` | 30 of 30 | 23 red of 30 |

Green on the landed code are the controls only: `N0`, `N1`, `N2`, `N2b`, `N3`, `N4` (one
window as before) and `T1` (tabs in one window, the form used in the tab it was opened
from). Red there: `A1` to `A8`, `A4b`, `B1` to `B4`, `R1` to `R7`, `S1`, `T2`, and `L1` with
the session log. `S1` (the first tab closed while the form of the second tab is up) is red
there only in its one new fact, the noted number; what it arms is as before.

`skip:` lines: without a display one line for `N1` to `L1` (the form is a window); on the
two display arms without a session log one line for `L1`; with the tabs off one line for
`R2`, `R7`, `S1`, `T1`, `T2`.

Every row that says "nothing in hand" reads bit 8192 of `xschem get ui_state` in each tab
or window by a visit of the suite's own; the rows that say "no engine line of a gesture
armed twice" count the lines `leaked-armed` of the fluid trace.

## Mutants

Each mutant is the suite's file with ONE proc of the product changed in the running xschem
(`B10/d/mut/gen.py`), on the display arm (`B10/d/mut/summary.gui.txt`).

| mutant | what is taken out | rows red |
|---|---|---|
| the note | `ciform::note_place` notes nothing: the form arms for the current window | `A1` `A2` `A3` `A4` `A4b` `A5` `A6` `A7` `A8` `B3` `B4` `R1` to `R7` `S1` `T2` |
| the check | `ciform::visit` does not read which window is current after its switch | `R3` |
| the way back | `ciform::visit` does not go back | `A1` `A6` `A7` `A8` `R2` `R7` `T2` |
| the hook | no hook on the own canvas of a window of its own | `B1` `B2` `B3` `B4` |
| Escape | no Escape on that canvas | `B2` |
| in hand | the test of a move in hand in the window in front | `R5` |
| held | the test of a command under way in the form's window | `R4` |
| the abort | `ciform::abort_in_place` makes no visit | `A4` `A4b` `A8` `B3` `R2` `R7` |
| the stack | `ciform::arm` tests the recursion against the current window | `A6` |
| the other tab | `ciform::where` never answers `other` | `R2` |
| the canvas | `ciform::after_drop` does not ask which canvas the release came through | `B4` |
| Legacy | `ciform::legacy` calls the dialog for the current window | `A7` |

A first round of these, on an earlier state of the suite, left the mutant of the canvas
GREEN: no row held it. Row `B4` was written for it.

## Runs

Every start went through the guard and the copy's lock, on a private display
(`AUDIT_DISPLAY=private`, 1920x1080, openbox), one at a time.

- This suite, the last state, in this change's copy: `--nogui` 1, display 29, `--logdir` 30,
  all green; once more in a test home that two earlier suites had used: display 29,
  `--logdir` 30.
- This suite on the landed code: `--nogui` 1 green, display 22 red of 29, `--logdir` 23 red
  of 30.
- The twelve mutants on the display arm: each red, with the rows of the table above; the
  mutant of the note with the session log as well: `L1` red with the others.
- Probes (records `B10/d/p/`, `B10/d/out/`): the fault and the siblings on the landed code
  (two orders of making the second window); the Add Wire Label and Add Pin forms on the
  landed code; the states beside the item in this copy (a Waveforms window current, the
  browser's answer, a way down with one window, the tab of the key made a window of its
  own); the form's size with every sentence at 1920x1080 and at 1366x768; the user's key
  file loaded, a window by Ctrl-n, the fields typed key by key.
- The suite stood once at the launcher's bound: three clicks of its rows at one place of
  the main canvas, with no time on them, read as a double click on nothing (the sheet's
  own property form came up). The clicks carry times now; `doc/claude/TEST_LESSONS.md` has
  it.

## Families and fences

Each alone, on three arms, in this change's copy, after the last change of the product
(`B10/d/fam/table.txt`). The figures are the checks of a green run.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_create_instance_in_the_window_it_was_opened_from_2378` | 1 | 29 | 30 |
| `test_create_instance` | no result | pass | pass |
| `test_simulate_callback_in_its_own_window_2377` | 16 | 53 | 55 |
| `test_form_given_up_is_no_live_line_2329` | 0 | 57 | 57 |
| `test_f3_command_options_2390` | 47 | 80 | 83 |
| `test_put_down_selects_2303` | 27 | 127 | 431 |
| `test_raw_read_dispatch` | 139 | 139 | 139 |
| `test_add_wire_label` | 235 | 224 | 224 |
| `test_sch_add_pin` | 34 | 25 | 25 |
| `test_startup_quiz` | 867 | 952 | 952 |
| `test_selflog_grep_guard` | 394 | 394 | 398 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_no_untitled_litter` | 30 | 31 | 31 |
| `test_action_log_libmgr` | no result | no result | no result |

- `test_create_instance` (the form's own suite) prints no count; it needs a display and
  gives no result without one, on the landed code as here. It is not registered in
  `tests/run_regression.tcl` (older).
- `test_action_log_libmgr` gives no result through the launcher on any arm, on the landed
  code as here: it wants a folder of its own harness in the environment. It calls
  `ciform::escape` only to take the form down. Not registered (older).
- The lane's first suite (`test_simulate_callback_in_its_own_window_2377`) is green on its
  three arms: no proc of that item is changed.

## Rows and sentences that held the opposite

- `test_create_instance` rows CI12a to CI12f: a sheet loaded into the window and a way down
  in it with the form up, then the fields set: the form arms in what the window shows and
  the recursion test reads that sheet. They decided what "another sheet" is (above) and are
  unchanged.
- `test_create_instance` row CI11b held the whole body of `ciform::legacy` (`xschem
  place_symbol`). The call is made by a visit now; the row holds the call itself with no
  symbol named. Its reason stands in the suite.
- `doc/claude/issues/0122-*.md`, F3, and the comment at `addpin::grab_esc`
  (`src/xschem.tcl`) say that the forms' hook and Escape are on the main canvas alone, "and
  the sibling ciform". The comment is corrected for the Create Instance form; the Add Pin and
  Add Wire Label forms are as that issue left them (Open 4 of the issue file).
- No suite quotes the hook's binding text or a sentence this change words anew
  (`/usr/bin/grep -rn 'after_drop %b' tests/`: nothing; the status line's older texts are
  unchanged and still matched by `test_create_instance`).

## Join

- `src/create_instance.tcl` is this item's alone in the batch. It calls
  `simulate_callback_back` of `src/xschem.tcl` (issue 2377, the lane's first item): a join
  that changes that proc's arguments or its meaning reaches `ciform::visit`.
- `src/xschem.tcl`: one comment (at `addpin::grab_esc`).
- `tests/run_regression.tcl`: one line in each list, under the 2377 line.
- `src/startup_quiz_bank.tcl`: one question under the 2377 question, topic `Create
  Instance` (a topic of its own).
- `doc/claude/issues/NUMBERING.md`: one line under the 2377 line.
- `doc/claude/TEST_LESSONS.md`: one section under the 2377 section.
- After the join with issue 2379 (the Command window's echo names the sheet): no row of
  this suite reads an echo of a typed line.

## Decisions that are the user's

1. A sheet loaded into the window of the key, or a way down in it, while the form is up:
   the form goes on there (built). The other way: the sentence until the key is pressed
   again. (Open 1.)
2. Another tab in front of the tab of the key: nothing armed, the sentence, and the symbol
   left in the tab of the key is given up (built). The other way: the form follows the tab
   in front. (Open 2.)
3. The status line names the sheet when the symbol was armed from another window (built;
   not asked). (Open 3.)
4. After a refusal, the next click in the form's own sheet arms the symbol again (built;
   not asked: without it the sentence stood there after it had stopped being true).
5. A move or a copy in hand in the window in front: nothing armed and a sentence (built;
   not asked: a symbol armed in another window would take the engine's one record of a
   gesture from the move under way).
6. The form's `Legacy Xschem` button goes to the window of the key too (built; the card
   names the form, not the button).
7. In a window of its own the form arms the next symbol after a drop and closes at Escape
   typed in that window's sheet (built: the brief's sibling; issue 0122 had it as a known
   limit of the three forms).
8. The Library Manager's `Place symbol`, the Add Wire Label form and the Add Pin form put
   their thing in hand in the window the pointer crossed last (measured, not changed).
   (Open 4.)

## Met beside the item

- **The engine's fluid invariant line at the second of two drops of the form** (older, one
  window is enough; `B10/d/out/p4_before.txt` on the landed code): `fluid_editing INVARIANT
  (P1): 1 instance pin(s) changed net partition after move -- possible disconnect`. The
  next symbol is armed where the one before was put down, pin on pin, and moving it away
  reads as a pin that left a net. A line on stderr; nothing is refused. To see it: the
  form, a symbol with a pin, two clicks at two places.
- **Add Wire Label and Add Pin** (above; `B10/d/out/p3_before.txt`, `p3b_before.txt`).

## Files changed (`git status --short` before the commit)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/NUMBERING.md
 M src/create_instance.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_create_instance.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2378-create-instance-puts-the-symbol-in-hand-in-the-window-it-was-opened-from.md
?? doc/claude/left_1915_batch/receipts/R15-B10d-fix.md
?? tests/headless/test_create_instance_in_the_window_it_was_opened_from_2378.tcl
```

## Quiz

`create-instance-places-in-its-own-window` (true/false, a false statement; topic `Create
Instance`, a topic of its own), under the 2377 question.

## What is left

- The user's own key file loaded is driven by one probe and not by a row
  (`B10/d/p/p5.tcl`, `out/p5_after.txt`: `src/cadence_style_rc` sourced, a second window
  by the key Ctrl-n, the key `i`, the fields typed key by key, a real pointer: in hand in
  the window of the key, the drop, the next symbol, Escape, in both windows). The rows make
  the second window with `xschem new_schematic create_window`, the call that key makes,
  and set what these gestures read of the key file (the key `i`, `persistent_command`).
- The session log given again in a fresh xschem was not run: the lines of a placement are
  shown to be the same as with the pointer going round the other window (`L1`), which is
  the placement of before.
- The form with the Library Browser (`mkinst`) open was driven by `ciform::set_lcv` (the
  browser's answer), not by clicks in the browser.
- A symbol in hand in a third window, the Waveforms window as the place of the form, and
  the form opened by a line typed in the Command window were not driven.
