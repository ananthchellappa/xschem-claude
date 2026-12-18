# 2348 — A refusal of the same-cell key is also said short where you look, and the other doors of the key set that refused in the Command window alone with it

**STAMP:** `v1 claim=fixed tree=4a341bf48 stamped=2026-12-18 fix=taken open=1`

Item I of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`, the first of
two small doors (the second is issue 2349). Found by the join read of the landing of 17 December
2026 (its finding F3). The choice ("this key's refusal is also said short where the designer
looks, by the proc of issue 2321; the whole sentence stays in the Command window") is the
driver's, taken on the live decisions page under the user's standing words of 11 December 2026
("keep following your recommendation on any decision point"), and so is the choice after the
first build that the rest of the family gets the same line in this item
(`/home/analog/gbs15/R15/rulings15_I.md`); the user can overrule them. Receipt:
`doc/claude/left_1915_batch/receipts/R15-I-fix.md`; probes, logs and pictures:
`/home/analog/gbs15/R15/I/reh/`. Suite:
`tests/headless/test_same_cell_refusal_where_you_look_2348.tcl`.

## What a user did and saw

Measured on the code before this change with the workarea's start line, a copy of the user's
settings, tabs on, off screen under openbox at 1366x768, with real clicks and the real key
Ctrl-Alt-h (`/home/analog/gbs15/R15/I/reh/logs/today2_768.txt`). The Command window is the
lowest window there and the schematic window lies over it. The key (`select_same_cell`,
`utils/select_same_cell.tcl`, sourced by `src/cadence_style_rc`) selects every device of the
selected one's cell. Pressed with something else selected it changes nothing, and its sentence
was in the Command window alone; the status line of the schematic window stayed empty or kept
the pointer's readout:

| what was selected | the Command window | the status line |
|---|---|---|
| a wire | `select one instance, one lib/cell(/view) note, or nothing (use the Library Manager)` | empty |
| a wire and a resistor | the same sentence | empty |
| a wire in hand in a move | the same sentence; the move goes on | the move's readout |
| nothing, the Library Manager open with nothing picked in it | `select a library, cell or view in the Library Manager first` | empty |
| a note with no lib/cell in it | `no lib/cell(/view) token in the selected note` | empty |

**"A pin selected" is two things.** The user's key set selects single pins of a device
(`en_pin_select`, set by `src/cadence_style_rc`): a click within reach of a pin's END selects
that pin alone, drawn as a small crossed box. That is one thing selected that is no device, and
the key refuses with the first sentence of the table (the finding's "pressed with a pin
selected changes nothing"; before the change the status line stayed blank: row `I2348-S8` on
the helpers as they were). A click on the BODY of a pin of the sheet (`devices/ipin`) selects
that device, and the key does its own work: it selects every pin device of that cell and says
`selected 1 instance(s) of devices/ipin/symbol` (`today2_768.txt`, step T2). Which of the two
a click near a pin gives moves with the zoom: 10 units from the end it was the device at one
zoom and the pin at another (`today2_768.txt` against
`/home/analog/gbs15/R15/I/reh/logs/pin2_768.txt`).

## What it does now

Each refusal of the key says its whole sentence in the Command window, word for word as before,
and a short form in the status line of the window the editor is on, by the proc of issue 2321
(`xschem::short_say`, `src/ciw.tcl`; `selsame::refuse` is the one place the key's refusals go
through):

| the Command window | the status line |
|---|---|
| `select one instance, one lib/cell(/view) note, or nothing (use the Library Manager)` | `Same cell: select one instance or one lib/cell note first; see the Command window` |
| `nothing selected, and the Library Manager is not open` | `Same cell: select one instance or one lib/cell note first; see the Command window` |
| `select a library, cell or view in the Library Manager first` | `Same cell: nothing is selected here or in the Library Manager; see the Command window` |
| `no lib/cell(/view) token in the selected note` | `Same cell: the selected note names no lib/cell; see the Command window` |
| `no <view> view for <lib>/<cell>` | `Same cell: no <view> view for <lib>/<cell>; see the Command window` |
| `cannot resolve the selected instance's symbol` | `Same cell: the selected instance's symbol is not found; see the Command window` |

The line is the editor's held line: it stands through its reading time whatever the pointer
does, and the pointer's readout has the line again when the pointer next moves in the sheet
after that (issue 2321's rule, unchanged). The refusal takes no keyboard, raises no window,
makes no undo step and writes no line into the session log; what was selected stays selected.
While a move, a copy or a placement is under way the status line is that gesture's own and the
short form is not written over it; the gesture goes on.

**Three more doors of the key set**, built first, answered in the Command window alone and
say a short form now, by the same call at the same kind of place:

| the door | when | the Command window | the status line |
|---|---|---|---|
| Ctrl-e (`cadence::return_one_level`) | at the top level | `already at top level` | `Already at the top level; see the Command window` |
| Alt-e (`cadence::return_to_top`) | at the top level | `already at top level` | `Already at the top level; see the Command window` |
| Ctrl-minus and Ctrl-plus (`textsize_apply`) | nothing selected | `text size: select text notes, pins or net labels first` | `Text size: select text notes, pins or net labels first; see the Command window` |

**The other doors of the key set that refused in the Command window alone** say a short form
too, by the same call right after their sentence (no helper between: one line at each
sentence, in `utils/cadence_nav.tcl`, `utils/lib_mgr_helpers.tcl`, `utils/bus_resize.tcl`,
`utils/bus_transpose.tcl`, `utils/cadence_clip.tcl`, `utils/toggle_pins_netlabels.tcl`,
`utils/hilight_style_nav.tcl`, and in `enter_deselect_mode()` of `src/callback.c` for the key
`d`). No sentence of the Command window was respelled, and each proc answers what it answered
before (nothing, where the sentence was its last command: a `return` follows the short form). Each short form ends `; see the Command window` in the status line:

| the door | when | the Command window | the status line |
|---|---|---|---|
| `d` | nothing selected | `Deselect mode: nothing is selected.` | `Deselect mode: select something first` |
| Alt-x (`cadence::descend_to_last`) | no place remembered | `no remembered location for this window (use Alt-E first)` | `Go back down: no place is remembered for this window, use Alt-E first` |
| Ctrl-Shift-n (`cadence::open_inst_sch_readonly`) | nothing, a wire or more than one thing selected | `select one instance, or a lib/cell text note, to open its schematic (read-only)` | `Open read-only: select one instance or one lib/cell note first` |
| | the selected instance has no schematic | `selected instance has no schematic view` | `Open read-only: the selected instance has no schematic view` |
| | the selected note names no cell | `no library/cell (lib/cell) in the selected note` | `Open read-only: the selected note names no lib/cell` |
| | the note's cell has no schematic | `no schematic view for <lib>/<cell>` | `Open read-only: no schematic view for <lib>/<cell>` |
| Ctrl-Alt-d (`cadence::deeploc_note`) | nothing selected, no place remembered | `no remembered location (use Alt-E from a deep view first)` | `Deep location: none is remembered, use Alt-E from a deep view first` |
| | a note that is no path selected | `selected note is not a deep location (word/word/...)` | `Deep location: the selected note is no word/word/... path` |
| | anything else selected | `Ctrl-Alt-D: select nothing (save Alt-E location) or a word/word/... note (descend)` | `Deep location: select nothing or one word/word/... note first` |
| Ctrl-Alt-n (`place_libmgr_selection`) | no cell picked in the Library Manager | `select at least a cell in the Library Manager` | `Place: select a cell in the Library Manager first` |
| | the picked cell has no symbol view | `no symbol view for <lib>/<cell>` | `Place: no symbol view for <lib>/<cell>` |
| Alt-e (`cadence::return_to_top`) | the way up stopped at a level below the top (a save question answered Cancel) | `return-to-top stopped at <path> (unsaved edits)` | `Return to top: stopped at <path>, unsaved edits there` |
| Alt-x and Ctrl-Alt-d on their way down (`cadence::descend_instnames`) | the way up to the top did not move | `cannot return to top to begin descent` | `Descend: could not return to the top to begin` |
| | a name of the remembered path is no device of the sheet | `instance '<name>' not found while descending to <names>` | `Descend: instance '<name>' is not found on the way down` |
| | the device has no schematic to go into | `cannot descend into '<name>'` | `Descend: cannot descend into '<name>'` |
| Ctrl-2 (`cadence::make_editable`) | the sheet is editable already | `<sheet>: already editable` | `Already editable` |
| Ctrl-Shift-2 (`cadence::make_readonly`) | the sheet is read-only already | `<sheet>: already read-only` | `Already read-only` |
| Alt-minus (`cadence::prev_hilight_style`) | the highlight style cannot be stepped | `cannot step the highlight style cursor: <why>` | `Highlight style: the cursor could not be stepped` |
| Ctrl-Alt-s (`locate_selected_in_libmgr`) | a wire or more than one thing selected | `select one instance, one lib/cell text note, or nothing (for the current cell): Library Manager raised, nothing located` | `Locate: select one instance, one lib/cell note or nothing first` |
| | the selected instance's cell is not found | `cannot resolve the selected instance's cell (...): Library Manager raised, nothing located` | `Locate: the selected instance's cell is not found` |
| | the selected note names no cell | `no library/cell (lib/cell) in the selected note: Library Manager raised, nothing located` | `Locate: the selected note names no lib/cell` |
| the wheel with Alt (`busresize_apply`) | nothing selected | `grow/shrink: select wires, labels, pins or instances first` | `Grow/shrink: select wires, labels, pins or instances first` |
| the wheel with Alt-Shift (`bustranspose_apply`) | nothing selected | `transpose: select pins, net labels or instances first` | `Transpose: select pins, net labels or instances first` |
| Alt-Shift-c (`cadence::capture_lcv`) | a wire or more than one thing selected | `Capture L/C/V: select one instance, one slash-path text note, or nothing (current cell)` | `Capture L/C/V: select one instance, one slash-path note or nothing first` |
| | nothing selected on a sheet of no library | `current cell is not in a registered library` | `Capture L/C/V: this sheet's cell is in no registered library` |
| | the selected note holds no path | `no a/b/c slash path in the selected text note` | `Capture L/C/V: the selected note holds no a/b/c path` |
| | the selected instance's view is not found | `cannot resolve the selected instance's lib/cell/view (...)` | `Capture L/C/V: the selected instance's lib/cell/view is not found` |
| Ctrl-Shift-t (`toggle_pins_netlabels`) | nothing selected | `toggle pins/labels: nothing selected -- select the ports/wire-labels first` | `Toggle pins/labels: select the ports or wire-labels first` |
| | nothing of the selection is a port or a wire-label (two sentences) | `toggle pins/labels: <n> selected, none are ports/wire-labels: ...`, `toggle pins/labels: <n> object(s) selected but none are instances (wires/text?)` | `Toggle pins/labels: none of the selected are ports or wire-labels` |
| | a read-only sheet | `toggle pins/labels: schematic is read-only` | `Toggle pins/labels: this sheet is read-only` |
| | a symbol view | `toggle pins/labels: not available in symbol view` | `Toggle pins/labels: not in a symbol view` |
| | the conversion failed | `toggle pins/labels: aborted (...)` | `Toggle pins/labels: aborted` |

**Pressed with a real key in the user's form** after the change, with nothing selected and
with a wire selected, at 1366x768 and at 1920x1080
(`/home/analog/gbs15/R15/I/reh/logs/p2b_768.txt`, `p2b_1080.txt`, the lines `R | ...`): `d`,
Alt-x, Ctrl-Shift-n, Ctrl-Alt-d, Ctrl-Alt-n, Ctrl-Shift-t, Alt-Shift-c and Ctrl-Alt-s. Each
short form of the rows these two states reach was read off the status line, held; the
selection and the sheet were as they were; the widest
(`Capture L/C/V: select one instance, one slash-path note or nothing first; see the Command
window`) needs 697 of the label's 874 pixels. Pressed the same way after the last pass (`/home/analog/gbs15/R15/I/r1/v/logs/B_768.txt`,
`B_1080.txt`, the lines `N1` to `N10`): Ctrl-Alt-n with a picked cell that has no symbol
view, Ctrl-2 on an editable sheet, Ctrl-Shift-2 on a read-only one, and Alt-x with a
remembered place that the probe put there (a name that is no device; a device with no
schematic). The other rows of the table are read in the source or held by the suite's rows
`I2348-R1` to `I2348-R15`, whose names say how each door is reached there.

**Ctrl-Alt-s** raises the Library Manager and gives it the keyboard (its library list), as
before: the Command window's line `window 2 activated: Library Manager` is the same before
and after. The short form goes to the status line of the schematic window AND to the Library
Manager's own status row (`libmgr::status`), where the designer then looks: at 1366x768 the
raised Library Manager lies over the first part of the schematic window's line, and its own
row shows the line whole (the picture `/home/analog/gbs15/R15/I/r1/v/shots/B_768_N8.png`).
That row has no reading time of its own: every door of the Library Manager writes its line
there and a line stands until the next one is written (`library: ...`, `opened ...`, `no
<view> view for ...`, `select a library first` and the others of `src/library_manager.tcl`).
So the helper gives its own line the status line's reading time: when that is over the line
comes down, if the Library Manager is still up and its row still shows that line; a line the
Library Manager wrote meanwhile stays (`locate_row_down`, `utils/lib_mgr_helpers.tcl`; rows
`I2348-R17` to `I2348-R19`). A line of this key that the row still shows also comes down at
the key's next press: with nothing selected on a sheet of no library the key is used to get
the window, which is no mistake; the sentence stays in the Command window alone, as the
helper's own comment has it, and the row is left empty (row `I2348-R6`).

**Where the short line is on the screen**, measured in the user's form after the change with
real keys (`/home/analog/gbs15/R15/I/reh/logs/after_768.txt`, `after_1080.txt`, `after2_768.txt`;
the pictures in `reh/shots/`; the step T2 of those logs, labelled "a pin selected", is one pin
of a device selected by a click on its end: the refusal and its short form): the status line's label is 874 pixels wide at both sizes and the widest form
pressed (`Same cell: select one instance or one lib/cell note first; see the Command window`)
needs 580; it is whole on the screen at 1366x768 (rows 685 to 706 of 768, the window
1307x626+51+30) and at 1920x1080 (rows 997 to 1018 of 1080, the window 1307x938+605+30), under
no window of the program. One key further on, after the refusal with a wire selected: `u`
changes nothing, the Delete key takes that wire, `u` puts it back.

## Limits

- **Where the short form is not said**: with no display and with no Command window at all (a
  start with `--nolog`) nothing is written (`xschem::short_say`'s own rule); over a line of
  another door that the window still holds in its reading time; over the readout of a move, a
  copy or a placement under way.
- **The key's two other words are as they were**, in the Command window alone: the count of
  its own use (`selected 2 instance(s) of devices/res/symbol`), and the warning that devices
  of the same cell with another symbol view were not selected.
- **`Already at the top level; see the Command window`**: the Command window has no more to
  say than the status line there. The proc of issue 2321 ends every short form so.
- **The text-size keys with a wire selected** change nothing and say nothing in either place
  (the selection holds no text). Not built.
- **Alt-e stopped below the top and the way down whose way up does not move are reached by a
  hand**: one level down with an unsaved edit, the question `Ask Save` answered Cancel; Alt-x
  then says `Descend: could not return to the top to begin` and Alt-e `Return to top:
  stopped at <path>, unsaved edits there`, each whole in view (pressed by the item's closing
  reader, rows N7 and N8 of `/home/analog/gbs15/driver/verify15_Ic.md`; not by the builder,
  whose probe's sheet has no level below). Row `I2348-R14` holds them with the way up made to
  stay, and says so in its name.
- **Alt-minus's short form is reached by no hand**: `xschem decr_hilight_color` answers an
  error only where there is no window at all (read in `src/scheduler.c`); with a real key it
  steps the style. The line stays, held by row `I2348-R15`, which makes the step fail.
- **The Library Manager's status row** shows the key's line for the status line's reading
  time, or until that window writes its next line, or until the key is pressed again,
  whichever is first. The time is the helper's own number, held equal to the editor's by
  row `I2348-R17`.
- **The survey these doors came from**: every letter and digit key, minus, equal, BackSpace,
  Delete, Insert, Up and Down, bare and with Shift, Ctrl, Alt, Ctrl-Shift, Ctrl-Alt and
  Alt-Shift, each pressed with a real key in the user's form at 1920x1080 with nothing
  selected and with a wire selected (the keys that quit, save, open, close, make a window or
  start the simulator left out); and the command entries of the menu bar behind the File
  menu, invoked by their labels in the same two states
  (`/home/analog/gbs15/R15/I/keys_said.txt`, `/home/analog/gbs15/R15/I/menus_said.txt`). The
  menu bar gave no door that the keys had not given. The list is a record of 18 December 2026;
  nothing in the tree makes it again, so a door the survey did not reach (another state,
  another form up, a key of a helper sourced later) can still answer in the Command window
  alone.
- **Left as they were, on purpose**: the words of a mode that is armed and of what was done
  are no refusals and stay in the Command window alone: the keys 8 and 9 (`Highlight net:
  click a net or label to highlight it; press ESC to end.` and its twin), `d` with something
  selected (`Deselect mode: click a selected object ...`), Alt-minus (`net highlight style ->
  14 (applies to next highlight)`), Alt-Up and Alt-Down (`snap 10 -> 20 (x2)`), and Ctrl-Alt-s
  used to get the Library Manager from a sheet of no library.
- **Rows of the table that were not pressed anywhere**: an instance or a note whose cell has
  no schematic (Ctrl-Shift-n), an instance whose cell or view is not found (Ctrl-Alt-s,
  Alt-Shift-c), the toggle on a read-only sheet, in a symbol view and where the conversion
  fails. Their short forms are read in the source.
- **The wheel with Alt and with Alt-Shift** was not turned (the window manager of the private
  display takes Alt with the wheel): the procs their bindings run are called in rows
  `I2348-R7` and `I2348-R8`.
- **Doors that already said a short form in the status line** and needed nothing: `e` with
  nothing selected, the keys 1, 2, 3 and 7, Ctrl-y, Ctrl-4 and Ctrl-Shift-4, Alt-2, Ctrl-5.
- **Not pressed for the survey**: the keys and the entries that quit, save, open, close,
  print, make a window or a tab, or start the simulator or another program; the File menu;
  the tick boxes; View > `Change current layer color` (its chooser did not come back to the
  probe); the toolbar's buttons (they were pressed for issue 2349, with a form up). The stock
  key set was not started by itself: the keys the user's key set leaves to the editor were
  pressed under the user's key set.

## Open (the driver's choices, which the user can overrule; and what is the user's to decide)

1. **The wording of the short forms** is the builder's; each names the way out or what is
   missing and ends as issue 2321's forms do.

Settled by the driver after the first build: the three doors built first (the two return keys
at the top level, the text-size keys) stand; the rest of the family is built here. Settled by
the driver after the second reading: Ctrl-Alt-s says its short form in the Library Manager's
own status row too (built); the text-size keys with a wire selected stay a Limit.
