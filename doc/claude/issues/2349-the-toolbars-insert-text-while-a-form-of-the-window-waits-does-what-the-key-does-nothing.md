# 2349 — The toolbar's `Insert Text`, Tools > `Insert text` and the key `t` while a form of the text form's own window name is up: nothing changes, and one sentence names the form and the way out

**STAMP:** `v1 claim=fixed tree=4a341bf48 stamped=2026-12-18 fix=taken open=3`

Item I of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`, the second of
two small doors (the first is issue 2348). Found beside issue 2303 (its Limits: "A start made by
a toolbar button while a menu entry's form waits"). The first choice ("while a form of that
window waits, the button does what the key does there: nothing, and the selection stays") and
the choices after the first build (the test is the form's window name and not the window's
count; one sentence is said, by the key too; the key is cured under `Edit Properties`:
`/home/analog/gbs15/R15/rulings15_I.md`) are the driver's, taken under the user's standing
words of 11 December 2026 ("keep following your recommendation on any decision point"); the
user can overrule them. Receipt:
`doc/claude/left_1915_batch/receipts/R15-I-fix.md`; probes, logs and pictures:
`/home/analog/gbs15/R15/I/reh/`. Suite:
`tests/headless/test_insert_text_while_a_form_waits_2349.tcl`.

## What a user did and saw

Measured on the code before this change with the workarea's start line, a copy of the user's
settings, tabs on, off screen under openbox at 1366x768, with real clicks and a real key
(`/home/analog/gbs15/R15/I/reh/logs/today2_768.txt`, `today3_768.txt`). A resistor selected,
then a form opened, then the toolbar's `Insert Text` button clicked:

| the form that is up | the window's busy count | the button `Insert Text` | the key `t`, the pointer over the sheet |
|---|---|---|---|
| Tools > `Search` | 1 | the selection is let go, no form opens, nothing is said | nothing, the selection stays, nothing is said |
| `Text input` (Shift-B) | 1 | the same | the same |
| the chooser of File > `Merge` (`Merge file`) | 1 | the selection is let go and the form `Enter text` opens beside the chooser | nothing, the selection stays |
| `Edit Properties` (the key `q`) | 0 | the selection is let go, no form opens, nothing is said | the selection is let go, no form opens, nothing is said |

**Why the key and the button differed.** The key's branch (`case 't'` of `callback()`,
`src/callback.c`) leaves at once while the window's count is raised by another command; the
button and Tools > `Insert text` give the command `xschem place_text`, whose branch
(`xschem_cmds_p()`, `src/scheduler.c`) had no such test: it let the selection go and then asked
for the text form. Under the Search form and under `Text input` that form cannot open, because
it has the same Tk name as the form that waits (`.dialog`); beside the Merge chooser, a window
of another name, it opened. The `Edit Properties` form does not raise the count at all: there
the key and the button did the same.

## What it does now

In one state the doors into the text form change nothing and say why: **a form with the
text form's own Tk name is up** (the form of Tools > `Search`, `Text input`, a property
form, the text form itself). There the toolbar's `Insert Text`, Tools > `Insert text`, the
key `t` and the right-click menu's `Insert text` leave the selection, a tool in hand, the
form that is up and the keyboard as they were (the right-click menu offers its entry only
where nothing is selected, so it has no selection to keep), and say one sentence that names
the form by its title and the way out (`text_door_form_up_say`, `src/xschem.tcl`).

**The doors of the text form, by name.** Three go through `place_text()` and ask ONE
function before they change anything, `text_door_refused()` of `src/callback.c`: the
`place_text` branch of `xschem_cmds_p()` (the toolbar's button and the menu's entry),
`case 't'` of `callback()` before the window's count is looked at, and the `place text` case
of `context_menu_action()` (the right-click entry). One function and not the test written at
each of the three: the right-click entry was the door that had been left out. The fourth
door is the text's own property form (`edit_text_property()`), which has an older guard of
its own: `q` on a note under `Edit Properties` says `Close the form that is open first`
(measured by the item's closing reader; not changed here). The fifth is Ctrl-Alt-d of the
user's key set with nothing selected and a place remembered
(`cadence::place_note_prefilled`, `utils/cadence_nav.tcl`), which opens the text form with
that place written in: it asks `text_door_form_up_say` at its own head and leaves with what
its caller reads as nothing done.

| where | the words, with the Search form up |
|---|---|
| the Command window | ``Insert text: nothing was changed, because the form `Search` is open and the text form cannot come up beside it. Close that form first, then insert the text again.`` |
| the status line of the window the editor is on, held (`xschem::short_say`, issue 2321) | ``Close the form `Search` first: no text was inserted; see the Command window`` |
| the form's own line, where the form that is up is the instance's `Edit Properties` | ``Close the form `Edit Properties` first: no text was inserted`` |

The titles are what `wm title .dialog` answers: `Search`, `Text input`, `Edit Properties`,
`Enter text` (rows `I2349-F1`, `F4`, `F5`, `F6`). The short form is said in the status line
and not in the Command window, which has the whole sentence. The status line's copy comes
down when the form is closed, if the window still reads it; the form carries one such
binding however many doors were refused under it (row `I2349-F1`). The sentence raises no window, takes no
keyboard, makes no undo step and writes no line into the session log; the menu's entry, which
writes its command's line, leaves the comment of a door that did nothing (`# declined: xschem
place_text`, shown in the Command window too); the button and the key leave nothing there.

**The key `t`.** Before, it left without a word while the form that is up waits (the Search
form, `Text input`: the window's count is raised), and under the instance's `Edit Properties`,
which does not wait, it let the selection go and opened nothing. Now it says the sentence and
changes nothing under all three.

**The right-click menu's `Insert text`** is reached under the instance's `Edit Properties`,
which does not wait; under the Search form and `Text input` a right click on the sheet brings
no menu. Before, the entry opened nothing there and said nothing. Now it says the sentence,
in the status line, the Command window and the form's own line (row `I2349-F7`; measured
with a real right click and a real click on the entry: before
`/home/analog/gbs15/R15/I/r1/v/logs/Pnow_768.txt`, after `B_768.txt` and `B_1080.txt`, the
lines `P0` to `P2`). The entry writes no line into the session log where it opens the text
form, and none where it is refused.

**Ctrl-Alt-d with nothing selected and a place remembered.** Before, with a form of that
name up, Tk's own error box came up (`Application Error`, `window name "dialog" already
exists in parent`) and took the keyboard; nothing else was said, and under `Edit Properties`
and `Text input` the value the forms share was overwritten with the place. Now the key says
the sentence and changes nothing, under `Edit Properties`, the Search form and `Text input`
alike (rows `I2349-F8`, `F9`, `F10`; by a real key in the user's form at both sizes
under `Edit Properties` and under the Search form after a click on the sheet:
`/home/analog/gbs15/R15/I/r1/v/logs/G_768.txt`, `G_1080.txt`, the lines `S1`, `S2`; under
`Text input` the keyboard stayed in the form in those runs and the key went to the form, so
the row gives the key to the canvas there). With no form up the key opens `Enter text`
with the place in it, as before.

**With no such form up the doors are as they were**: the selection is let go and the
form `Enter text` opens. Where the window's count is raised with no form of that name up (a
run's wait, the chooser of File > `Merge`) the button and the entry open the text form beside
it, and the key `t` does nothing and says nothing, as before (rows `T2111-F1` of
`tests/headless/test_descend_command_says_why_when_busy_2111.tcl`, `S2327-I7` of
`tests/headless/test_menu_tick_value_in_log_2327.tcl`, `I2349-W1`; the key beside the chooser:
`after2_768.txt`, the line `B-Merge | the key t`).

**The test is the cause, not the key's own test.** The first build used the key's test (the
window's count). That also stopped the command inside a run's wait and beside the chooser of
File > `Merge`, where the text form opens and worked before: the two rows of the tree named
above drive those states and went red. The narrower test was built instead and stands.

**Measured in the user's form after the change**, real clicks on the button and a real key
`t`, the pointer over the sheet (`/home/analog/gbs15/R15/I/reh/logs/p2b_768.txt`,
`p2b_1080.txt`, `p2c_768.txt`, `p2c_1080.txt`; pictures `reh/shots/p2b_*`), at 1366x768 and at
1920x1080 alike:

| the form that is up | the button, the entry, the key `t` | the status line's words |
|---|---|---|
| Tools > `Search` | R1 stays selected, the form stays, the sentence is said | whole in view (they need 550 of the label's 874 pixels; rows 685 to 706 of 768, 997 to 1018 of 1080; no window over them) |
| `Text input` | the same | **cut by the form**: it opens at the pointer and is 90 columns wide; in these runs the words in view were ``Close the form `Tex`` |
| `Edit Properties` | the same; the key no longer lets R1 go | the form lies over them; the form's own line carries the sentence, in view |

**The form's own line and the form's buttons.** Only the instance's `Edit Properties` has a
line of its own; the form of a text (`Enter text`) and a symbol's own form (`Text input`)
have none and keep their size. Measured at both sizes with the line up, on devices with two,
eight, fourteen and twenty-two properties: a form with room on the screen grows by the line
and is moved up by as much as it needs; a form that is as tall as the screen lets it be
keeps its size and the rows' pane, which scrolls, gives the line its height. In every case
OK, Apply and Cancel were whole on the screen
(`/home/analog/gbs15/R15/I/r1/v/logs/B_768.txt`, `B_1080.txt`, the lines `P1`, `R1`, `R4`,
`R5`, `R2`, `R3`; pictures `r1/v/shots/B_768_R1.png`, `B_768_R4.png`, `B_768_R5.png`). So no
form was found with no room for the line, and nothing was built for one.

One key further on, the form closed and its command back: R1 is still selected and the status
line no longer says to close the form; `u` changes nothing, the Delete key takes R1, `u` puts
it back.

## Limits

- **The form that is up can lie over the status line's sentence**; the whole sentence is in
  the Command window in every case. Under the form of Tools > `Search` the status line's
  sentence was whole in view. Under `Text input`, which opens at the pointer and is wide,
  and under the text form itself (`Enter text`, the button pressed while it is up) the form
  lay over the status line from its left edge on: with the form opened mid-sheet the first
  words were in view (`Close the form` and the first letters of the form's title); with the
  form opened further left the sentence is not in view, only its tail, which does not name
  the way out (that case was measured by the item's second reader at 1920x1080; the
  builder's runs opened the form mid-sheet). Dragging the form aside shows it whole. Neither form has a line of its own
  and none is added (Open 1). Under the instance's `Edit Properties` the form's own line
  carries the sentence.
- **The right-click menu under a form that waits**: no menu comes (the Search form, `Text
  input`), so its `Insert text` is not reached there.
- **The status line's sentence stands through its reading time** while the form stays up, as
  every line of `xschem::short_say` does; over the readout of a move, a copy or a placement
  under way it is not written (issue 2321's rule), and the Command window alone has the
  sentence then.
- **Beside the chooser of File > `Merge` and inside a run's wait the button is not the key**:
  the key does nothing there (the count is raised), the button and the entry open the text
  form, as before. In the After runs the chooser lay over the toolbar's button, so a real
  click did not reach it: the button there is held by row `S2327-I7`, the entry was invoked.
- **The test asks for the Tk name, whoever owns the form**: a form of that name that is up for
  another tab or window stops the doors too, and the sentence names it. The text form
  could not open there either. Not driven with two windows.
- **A form of that name with no title** is called "the form that is open" (read in the
  source; no such form was found to drive).
- **The key `t` typed while the keyboard is in the form** goes to the form, as any key.
- **The Descend form** (`Descend into <instance>`, the key `e` on a current source) holds the
  pointer and the keyboard: a real click on the toolbar reaches no button and the key reaches
  no sheet while it is up. It has another Tk name: the menu's entry invoked by a script while
  it is up lets the selection go and opens the text form, as before.
- **The other buttons of the toolbar while a form waits**, as measured before this change with
  the Search form up and a resistor selected (the same under `Edit Properties`, and under
  `Text input` for the buttons that form did not lie over); none of them is changed here
  (Open 2):

  | button | what it does while the Search form waits |
  |---|---|
  | `Insert Symbol` | the chooser `Choose symbol` comes up; the selection stays |
  | `Insert Wire`, `Insert Line`, `Insert Rectangle`, `Insert Polygon`, `Insert Arc`, `Insert Circle` | the tool is armed; the selection stays |
  | `Search` | nothing more (the form is up) |
  | `Join/Trim Wires`, `Break wires` | carried out |
  | `Undo`, `Redo` | carried out |
  | `Cut`, `Delete` | carried out: the selected device is taken off the sheet (`u` puts it back) |
  | `Copy` | carried out |
  | `Paste` | the paste comes into hand |
  | `Duplicate objects`, `Move objects` | armed; the selection stays |
  | `Pop` | nothing at the top level |
  | `Redraw` | redraws |
  | `Open File` | nothing opens; with unsaved edits and `Edit Properties` or `Text input` up the status line says ``Close the form `Text input` first: a question could not be asked, nothing was done`` |
  | `Push schematic`, `Push symbol` | refused, said in the status line: `Not going down: another command is under way in this window. Close its dialog or let it end, then go down again.` |

  The keys, pressed with the pointer over the sheet while the Search form or `Text input`
  waits: Delete, `w` and `c` do nothing; `m` starts the move of the selection. Under `Edit
  Properties` Delete, `m`, `w` and `c` act (Delete takes the device off the sheet). `Save
  File`, `Reload File`, `Create netlist`, `Run simulation` and `View results` were not
  pressed.
- **A typed `xschem place_text`** is the same command and follows the same test; a line typed
  in the Command window while a form is up was not driven.
- **With no display** there is no form and nothing is tested: the command is as it was.

## Open (the driver's choices, which the user can overrule; and what is the user's to decide)

1. **Under `Text input` and the text form itself the form can lie over the sentence.** A line
   in those forms, as the instance's form has one, would show it whole; not built, by the
   driver's choice after the second reading.
2. **The other buttons and keys that act on the sheet while a form is up** (the table and the
   keys above): not built here by the driver's choice; a card of their own.
3. **The wording of the sentence** is the builder's: the way out first in the short form, the
   form named by its title.
