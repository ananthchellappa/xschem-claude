# 2003 — A menu entry shows the key moved in the editor's key table too

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=7`

Item M of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, `menu-entries-that-show-no-key-in-your-form` (issue 1981, part 2: Limits; Open 1, 4
and 8), answered `follow`: "The menus follow the keys moved in the editor's table too. The four
entries then show the key your form has for them." Receipt:
`doc/claude/left_1915_batch/receipts/R9-M-fix.md`.

## What a designer saw

In the user's form (`src/cadence_style_rc`) four menu entries showed no key although the form has
one for each: Options > `Draw grid` (Ctrl+G), `Half Snap Threshold` (Alt+Down), `Double Snap
Threshold` (Alt+Up) and Edit > `Toggle Case` (Ctrl+5). Measured again over all menus of that form
on the code before this change (`/home/analog/gbs15/R9/M/logs/acc.B.txt`).

Why: the form gives those four jobs a key in the editor's own key table (`xschem bind key 103 ctrl
canvas view.toggle_draw_grid` and its like), and issue 1981's walk (`menukeys::follow`) read only
the keys a form gives a new job with a binding on the drawing window. The text beside the four
entries is built empty (`build_widgets`), and nothing looked at the table.

## What it does now

A menu entry shows the key the editor's key table has for its job. No key is changed: only the
text beside the entries.

| entry | showed | shows in the user's form | the key, pressed on the drawing window |
|---|---|---|---|
| Options > Draw grid | none | Ctrl+G | the grid goes off, and on again |
| Options > Half Snap Threshold | none | Alt+Down | the snap goes from 20 to 10 |
| Options > Double Snap Threshold | none | Alt+Up | the snap goes from 10 to 20 |
| Edit > Toggle Case | none | Ctrl+5 | `Toggle Case: select pins, labels or text first` on the status line |

Every other entry of the user's form shows what it showed (all menus compared before and after:
`logs/acc.B.txt`, `logs/acc.A.txt`); with no settings at all no entry changes
(`logs/accstock.*.txt`).

The rule, entry by entry (`menukeys::engine_for`; the table as it ships is noted at the start by
`load_input_bindings`, before the user's files and the form move anything in it):

- Nothing moved in the table: every entry shows what it showed.
- An entry that shows no key, and whose job the form or the user's files put on a key: it shows
  that key.
- An entry whose shown key was given another action in the table, or taken away (`xschem unbind`,
  an action of `-` in a `keybindings.csv`): it shows the key the table has now for its job, or
  none. Tried with a `keybindings.csv` of the user's own and no form: View > `Zoom Full` showed
  `F` with F taken away and the job put on F12; it shows `F12` (`logs/acckb.*.txt`).
- An entry whose key still does its job keeps it, whatever second key the job got. Not so an
  entry whose text names another job's key: Tools > `Insert polygon` shows `P` (its key is
  Shift+P) and goes to `Shift+P` as soon as the keys of its job change, a second key included.
- Two entries show the same key and the menus know that it is the job of one of them: the
  other is left as it was built. Tools > `Insert line` and Options > `Enable orthogonal wiring`
  both show Shift+L, which inserts a line; with Shift+L moved to F11 `Insert line` shows `F11`
  and `Enable orthogonal wiring` keeps `Shift-L` (it showed `F11` too before this rule).
- A job with two keys of which the shown one is taken away: the other. Tried in the user's form
  with the form's own example lines: Edit > `Rotate in place selected objects` shows `Alt-R`;
  `xschem unbind key 114 alt canvas`: it shows `Super+R`, the second key the table ships for
  it; that one taken away too: none; `xschem bind key 82 ctrl canvas edit.rotate_in_place`:
  `Ctrl+Shift+R`; all put back: `Alt-R`.
- A job with two keys in the table: the first of them in the table's order that the menus can
  spell.
- A key that a binding of the drawing window keeps from the engine is never shown for a job of
  the table; with a key the form took on the drawing window (issue 1981) the table is asked
  last, for the entry's own job.

When: at the start (with a `--script` form as before, and now with none too, so a
`keybindings.csv` of the user's own is followed), when a new tab or window is made, and at the next
idle moment after any `xschem bind key` or `xschem unbind key`, typed or run by a script
(`menukeys::later`). Tried by hand in the user's form: `xschem bind key 65481 0 canvas
view.toggle_draw_grid` typed: `Draw grid` keeps `Ctrl+G`; `xschem unbind key 103 ctrl canvas`: it
shows `F12`; F12 taken away too: none; bound back: `Ctrl+G`.

Which action of the table is an entry's own (`menukeys::action_of`): the action its shown key
has in the table as it ships. Where the menus know the entry's job by its command, and the
table has or shipped with a key for that job, the job: that is how an entry that shows no key
is followed, and an entry whose text names another job's key. The menus know a job from the
row of the action table (`src/actions.csv`) whose command is the entry's, or from the small
table `menukeys::job` in `src/action_registry.tcl`, which holds the four entries of this issue
(a check box is spelled by what a press does: its variable flipped, then its command), or
from the entry's label where the action table names the action of the key the entry shows by
that very label (Tools > `Insert line`, row `tools.insert_line`).

## Limits

- An entry that is built with no key and whose job the menus do not know (neither the action
  table nor `menukeys::job` has its command, or the action table names it by an id of its own
  that is not the engine's action) stays without a key, whatever key its action gets.
- A radio-button entry is followed by the key it shows only: its command alone names no job,
  so one built with no key stays without.
- A key the menus cannot spell is not shown, and the entry shows none: a keypad key (the form's
  Ctrl with keypad `+` and `-`); a character outside the menus' own list (measured by the second
  reader: `<`, `>`, `%`, the brackets and braces, the quotes, the backtick, `~`, `|`, the
  backslash, and `;`, `,`, `.` with Ctrl or Alt); Shift+Insert; Alt+Return. The form's own
  comment offers `%` for the grid: `Draw grid` would then show no key. The form's text-size
  keys (Ctrl with `+` and `-`) have no menu entry.
- Rows of the table that cannot fire. A lowercase letter's code with `shift` (`key 107
  alt+shift`, or `key 103 shift` beside `key 71 0`) never runs, because with Shift held the
  engine is given the capital's code: such a row is not spelled. A key with Ctrl+Alt and a
  function key (`key 65477 ctrl+alt`) is spelled `Ctrl+Alt+F8` and did nothing when pressed on
  the second reader's display: it is still spelled.
- An entry left alone because another entry owns its key keeps its built text when that key is
  moved or taken away too: `Enable orthogonal wiring` goes on showing `Shift-L`.
- The bar's own entries (`Netlist`, `Simulate`) can be given a key text by the follower (a
  second key for `toolbar.netlist`); the bar does not draw it (measured: the place of the next
  entry and the bar's width are the same with and without, `logs/p5.bar.txt`).
- Only keys of the drawing area (`canvas` rows) are read; a key with Ctrl+Shift and a digit is
  spelled by the table as the shifted character and is not matched to a menu text such as
  `Ctrl+Shift+2`: such an entry stays as it was.
- An entry whose text does not name its key as the table spells it is followed by its job where
  the menus know the job: Tools > `Insert polygon` shows `P` and the table has Shift+P; it keeps
  `P` while its job's keys stay, and shows `Shift+P` once the key `p` is given another action.
- A key with no row in the table as it ships (a key the engine handles outside the table) that
  the form puts in the table: an entry that showed that key shows none, unless the menus know
  that the new action is the entry's job. No entry of the user's form is in that case (measured).
- The Command palette shows the action table's own key text; it is not followed (as before).
- An entry built with no key whose command a BINDING OF THE DRAWING WINDOW runs (issue 1981's
  kind of key) is not followed: only an entry that shows a key is, there.
- Without a display there are no menus.

## Open (the user's to decide)

1. Other entries without a key whose action a user may bind: each needs its job told to the
   menus (one line in `menukeys::job`, or the entry's command spelled as the action table's).
   Name the entries, or leave it to the four.
2. A job with two keys shows the first in the table's order. Both, or the last bound?
3. The older case of issue 1981, Open 4: `Ctrl+Shift+P` beside Symbol > `Place schematic output
   port` and Help > `Command palette`; the key opens the palette. Left as it was again.
4. The eleven entries of issue 1981, Open 1, show no key: their jobs have none in the form (the
   card's other option, `keys`, was not chosen).
5. The Command palette's key column: follow it too?
6. Tools > `Insert polygon` shows `P` in the stock form, and the key is Shift+P: correct the
   text in the stock form as well? (Answered and built: issue 2059; the entry shows `Shift+P`.)
7. Options > `Enable orthogonal wiring` shows `Shift-L` in the stock form and in the user's,
   and Shift+L inserts a line (older, untrue): take the text away, or give the entry a key.
   (Answered and built: issue 2059; the text is gone. What this file says above about the two
   texts is the state before that.)

## Suite

`tests/headless/test_menu_keys_follow_table_2003.tcl` (both arms; the menus need a display).
