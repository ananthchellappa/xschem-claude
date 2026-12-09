# 2035 — The box `Ask Save` takes a key as its answer only when it is pressed afresh

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=3`

Item C of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`ctrl-n-pressed-twice-or-held-answers-its-own-question-no`, option `fresh`; issue 1994, Open
6). The receipt is `doc/claude/left_1915_batch/receipts/R10-C-fix.md`; the probes and logs are
in `/home/analog/gbs15/R10/C/`.

## What a designer did and saw

With the stock keys Ctrl-n is File > `Clear Schematic`. On a bench with an unsaved edit Ctrl-n
puts the question `save file?` in the box `Ask Save` (Yes, Cancel, No). The box took the key
`n` for `No`, with Control held too. So the Ctrl-n that opened the box, held down, or pressed
once more, answered `No`: the sheet was cleared and its autosave file removed. Measured on the
code before this change with real keys (a press with no release yet, and the server's own
repeat):

- Ctrl-n held for 2.5 seconds: the window is `untitled.sch`, empty; the bench's autosave file
  is gone.
- Ctrl-n, then `n` let go and pressed again with Control still down: the same.
- Control let go first, `n` still held: the same.
- Inside a block, below an edited bench: the question about the bench (`Schematic "tb.sch" has
  unsaved changes. Save changes before the window is cleared?`) was answered `No` the same way;
  the bench's edit was dropped and its autosave file was gone.

In the user's key form Ctrl-n has another job; their road to the entry is the menu.

## What it does now

The box takes a key as its answer only when it is pressed afresh:

- **A key that is held down is no answer**, for as long as it is held, also after Control is let
  go first. Ctrl-n held for 2.5 seconds: the box is still up, the sheet, its edit, its `*` and
  its autosave file are as they were; Escape then cancels.
- **A letter with Control or Alt held is no answer**: Ctrl-n pressed once more, or a third
  time, does nothing while the box is up.
- **`n`, `y`, Return and Escape pressed afresh answer as before** (No, Yes, Yes, Cancel).

The rule is the box's, so it holds at every door that asks with it and where the box holds
the keyboard: `save file?` at File > `Open` and `Clear Schematic`, the close's and Quit's
questions, the question about a sheet above a block, `Save anyway?` for a file that changed on
the disk, the way up. A Return HELD while File > `Clear Schematic` is chosen in the menu is no
answer either: before, its repeat answered `Yes` and the bench was saved and cleared; now the
box stays and Escape cancels (measured with a real key).

**At the box that a line typed in the Command window raises, no key answers, before this
change or after it** (measured with real keys, word for word the same on both): the keyboard
stays in the Command window's entry, a real Escape leaves the box up, a real `n` lands in the
entry, and only a click on a button answers. The rule of this issue does not come into play
there; that the box does not take the keyboard is older and was left (the receipt's card C6).

## How it is built

`ask_save` (xschem.tcl) binds its keys to `ask_save_key` and notes every release with
`ask_save_key_up`. The X server repeats a held key as a release and a press with one time
stamp (measured here through the XTEST extension: every repeat's press came 0 ms after its
release); a press whose key was released at that moment is a repeat and is dropped. A press
that carries the Control or the Alt bit is dropped for `y` and `n`.

## Limits

- A letter key held down AFTER the box came up by the menu: its first press is a fresh press
  and answers, as before; its repeats come after the box is gone.
- Ctrl-y, Ctrl-n, Alt-y and Alt-n answered before and do nothing now. Return and Escape answer
  with any modifier, as before.
- The rule reads the server's stream as measured on Xvfb: a repeat is a release and a press
  with one time stamp. On a server that repeats with presses alone, a held Ctrl-n is still no
  answer (it carries Control), but `n` held on after Control was let go would answer. The
  user's Windows X server was not measured.
- A key that a script generates with no time stamp is never taken for a repeat.
- The box of a line typed in the Command window (a typed `xschem load`, `xschem clear
  schematic`) does not hold the keyboard: no key answers it, as before; a click does.
- The other boxes are not touched: the box about a read-only sheet with edits and the
  reload's question (Tk's message box: no letter key answers there), and ASE-L's own `Save
  State?` box, which takes `y` and `n` the old way; no door opens that one with `y` or `n`.

## Open (the user's to decide)

1. Ctrl-y and Alt-y no longer answer `Yes` (nor Ctrl-n, Alt-n `No`). The alternative: only the
   repeat is dropped, and Ctrl-n pressed a second time answers `No` again.
2. ASE-L's `Save State?` box could take the same rule.
3. What the user's Windows X server sends for a held key is not measured: a look with the
   stock keys there (Ctrl-n held on an edited sheet: the box must stay up).

## Suite

`tests/headless/test_ask_save_key_pressed_afresh_2035.tcl` (the display arm's list). The keys
are generated in the shape the server sends them (a held key as releases and presses with one
time stamp, the chord's Control bit on them). Rows K: the box alone (a held chord, Control let
go first, the chord pressed once more, Alt, a held Return, the fresh keys, NumLock on, a key
with no time stamp, the box of two buttons, the question about a sheet above). Rows D: Ctrl-n
through the key's own handler on an edited sheet and inside a block below an edited bench, the
key held: nothing is cleared and the autosave file stands.
