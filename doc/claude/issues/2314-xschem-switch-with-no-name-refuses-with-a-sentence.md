# 2314 — `xschem switch` with no name refuses with a sentence, as `xschem new_schematic switch` does

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-17 fix=taken open=1`

Item O, part 1, of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`: the
thing `xschem-switch-with-no-name-says-nothing` (found beside issue 2232, when its repair was
carried to another tree).

## What a user did and saw

`xschem switch <window>` is the short form of `xschem new_schematic switch <window>`: it
makes the tab or window of that name the one that keys, menus and typed commands act on, and
answers 0 where it did and 1 where it did not.

Issue 2232 made the long form refuse a missing or an empty name with one sentence (it had
ended xschem). The short form was left answering 1 and saying nothing in the same two cases:

- `xschem switch` typed alone answered `1`;
- `xschem switch {}` answered `1` too. That is what a script's `xschem switch $w` hands over
  when `$w` is empty, so a script whose variable was never set went on as if the window had
  been looked for and not found.

One rule, two answers: the long form raised an error that a script's `catch` sees; the
short form gave the same answer as "no window of that name", which is no error.

## What it does now

`xschem switch` with no name, and `xschem switch {}`, raise an error and change nothing. The
sentence is the long form's, under the short form's own name:

    xschem switch: the name of a tab or window is needed after it (xschem tab_list shows the names). Nothing was changed.

Everything the short form took before, it still takes and answers as before (row `O2314-4`):

- a name that belongs to no tab or window: answers `1`, raises nothing, nothing moves;
- the name of the place already in front: answers `0`;
- the name of another tab or window: answers `0` and that place is in front;
- `xschem switch previous` goes back to the place that was in front before and answers `0`.

The window in front, the sheet, an unsaved edit and the number of tabs are as they were after
a refusal (rows `O2314-1`, `O2314-2`, `O2314-5`).

The change is the `switch` branch of the dispatcher (`src/scheduler.c`); the command's
description there and in `doc/xschem_man/developer_info.html` says it.

## Limits

- A script that ran `xschem switch` with an empty name outside a `catch` went on before and
  now stops at that line with the sentence, as it does at the long form since issue 2232.
  No file of this tree calls the short form (`src/`, `xschem_library/`; the one caller in
  `tests/` was the row that recorded the quiet answer).
- No line of the session log uses the short form (the tabs' and the windows' lines are
  `xschem new_schematic switch ...`), so a replay does not meet this refusal.
- The sentence is said where the command was given: typed in the Command window it is shown
  there as an error, under the echo of the typed line (row `O2314-6`); in a script it is the
  error of that line. Nothing is put in the status line. Run where nothing catches it (a
  binding a user gives a key, an `after` script), it is shown by Tk's own box `Application
  Error`, cut short there (the whole sentence under `Details >>`): the product has no
  handler of its own for such an error.
- **A name that belongs to no tab or window still answers `1` and says nothing** (row
  `O2314-4`). This issue is about no name; a caller may ask for a window that may not be
  there and read the answer. A script writer who reads the new sentence for the empty name
  could expect one here too: left as it is.

## Open (the user's to decide)

1. **Whether a designer should be told at all.** A tip-of-the-day question was added under
   `Scripts` (`switch-with-no-name-refuses`): the command is a script writer's more than a
   designer's. Taking the question out again is one entry of `src/startup_quiz_bank.tcl`.

## Tests

`tests/headless/test_switch_with_no_name_refuses_2314.tcl`, in this xschem, on both arms and
with the session log on (`O2314-6` needs the display). Seen red on the code before the
change (the binary not yet built again): `O2314-1`, `O2314-2`, `O2314-4` and `O2314-5` (the
answer `0 1`: not raised, `1`); `O2314-3` compares the two forms' words and is a guard;
`O2314-6` was written after the build and read off the running program.

Row `R2232-U5` of `tests/headless/test_log_lines_replay_as_the_session_went_2232.tcl`
recorded the quiet answer (`twin 0 1`) and now reads the refusal (`twin 1 1`).
