# 2265 — With a property form up, Ctrl-w and File > Quit Xschem say one line that names the form

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-13 fix=taken open=4`

Item F, part 1, of the third batch of the twelfth round of `doc/claude/left_1915_batch/`:
the card `older-with-a-property-form-up-ctrl-w-on-an-edited-tab-and-file-quit-xschem-with-an-unsaved-edit-do-nothing-and-say`,
option `build` ("The close and the Quit ask as ever, or say one line that names the form";
the card's recommendation, taken under the user's words of 10 December 2026), within the
driver's ruling 8 on the batch's plan (Ctrl-w and File > `Quit Xschem` only), and after its
second reading (`verify14_F1.md`) within the driver's rulings R1, R2, R3, R5, R6 and R7 of
13 December 2026 (the main window's close button where it ends xschem, the read-only
viewers, a form that holds a change on a sheet with nothing unsaved, the other doors that
must ask, where the line is seen), and after its closing read (`verify14_F2.md`) within the
driver's rulings L1 to L5 of 14 December 2026 (the form of a pin placed on a sheet; the line
taken down when its door goes through). Receipt:
`doc/claude/left_1915_batch/receipts/R14-F-fix.md`; probes and logs in
`/home/analog/gbs15/R14/F/`. This file describes the last state.

## What a user did and saw

The form `Edit Properties` of a device is up (it floats) and the tab holds an unsaved
edit. Ctrl-w: no question, the tab stays, not a word. File > `Quit Xschem` (or Ctrl-q)
with an unsaved edit in this tab or in another one: no question, nothing closed, not a
word; with the edit in another tab, that tab came in front for a moment and went back.

Why: the question those doors ask (`Ask Save`) is the same window as every property form.
With a form up the question could not be made and returned at once, and the door took
that for a Cancel.

## What it does now

Of the card's two ways the LINE is built. The other way, the question raised over the
form, would save the sheet (Yes) or drop its edits (No) without the text the form still
holds, and close the form's tab under it; the line loses nothing.

**1. A question to ask, and a property form in its place.** Ctrl-w, File > `Quit Xschem`,
Ctrl-q and the main window's close button where it ends xschem ask nothing, close nothing,
bring no other tab in front, and say one sentence. At Ctrl-w, with the instance's form up:

    Close: nothing was closed, because the question about the unsaved changes cannot be asked while the form `Edit Properties` is open. Close that form first, then press Ctrl-w again.
    Close the form `Edit Properties` first: nothing was closed (Close)

At File > `Quit Xschem` and Ctrl-q the same with `Quit:`, `then quit again.` and `(Quit)`;
at the main window's close button `Quit:`, `then close the window again.` and `(Quit)`. The
form is named by its title: `Edit Properties`, `Enter text` (a text's form, which waits and
leaves the menu free), `Edit <kind> properties` of a wire, a shape or a symbol's pin, `Edit
Pin` of a pin placed on a sheet (`q` on an ipin, opin or iopin; it does not wait, so the key
reaches the doors under it; rows E1 and E2), `Text input`, and the two viewers of a
read-only sheet, `Properties (read-only)`
(what `q` gives one level down, where the way down opens the block read-only) and `Pin
(read-only)`.

"A question to ask" is read as the doors' own questions read it: at Ctrl-w a sheet of this
tab with unsaved edits that the close would ask about; at the Quit also an unsaved sheet of
any other tab or window.

**2. Nothing unsaved, and the form holds a change that was not applied** (older than this
issue: the sheet closed under the form, or xschem ended, and what was typed was gone
without a word). The same doors close nothing and say:

    Close: nothing was closed, because the form `Edit Properties` holds a change that was not applied. Press OK or Cancel in that form first, then press Ctrl-w again.
    Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Close)

(`Quit:` ... `then quit again.` / `then close the window again.` and `(Quit)` at the other
doors.) This is the instance's form `Edit Properties` and the form `Edit Pin` of a pin
placed on a sheet (rows E3 and E5), each of which knows what it holds: for the pin a name
or a direction that its Apply would write (a name left empty is not written and does not
count). The viewer of a read-only sheet writes nothing and holds nothing to lose. At Ctrl-w it is asked
of the window the key would close: with the form of ANOTHER tab holding a change, a tab
with nothing unsaved closes as before (nothing typed is lost). With a form up that holds
nothing typed and nothing unsaved anywhere, the doors go on as before.

**3. Another door that must ask, and a property form in its place**: File > `Open`, File >
`Clear Schematic`, the way up from an edited block. The door does nothing, as before, and
now one sentence says why (the question's own first line is quoted):

    The question `save file?` cannot be asked while the form `Edit Properties` is open, so nothing was done. Close that form first, then do it again.
    Close the form `Edit Properties` first: a question could not be asked, nothing was done

**Where each sentence is said.** Whole in the Command window; its short form (the second
line of each pair above) in the status line of the schematic window AND, when the form
that is up is the instance's form or its read-only viewer, in that form's own line (the
line under its fields where issues 2167 and 2226 speak). The other forms (`Enter text`,
`Edit <kind> properties`, `Edit Pin`, `Text input`, `Pin (read-only)`) have no line of
their own: under them the status line and the Command window carry it. The status line's
copy comes down when the form is closed, if that window still reads it. Since issue 2309
the line of a change that was not applied (`Press OK or Cancel in the form ... first:
nothing was closed (...)`) also comes down at `Apply`, in the instance's form and in the
form `Edit Pin`, when nothing typed is left in the form: from the status line and from the
form's own line. The line of a question that cannot be asked (`Close the form ... first`)
stays at `Apply`.
It is taken down by writing one blank there: an empty text to `xschem statusmsg` only releases
the line's hold and leaves its words standing (row D1 holds the clear itself, row C7 the same
after a real Cancel). The landing's first whole regression showed it: row C7 had passed only
where something else wrote the status line next.

**The line goes when its door goes through.** After a refusal the typed value is taken back
in the field and the same door is pressed again: it closes the sheet under the form, as it
does with nothing typed. A line `... nothing was closed (...)` of this issue that still
stands in the form's own line or in the status line is then taken down (row G1). Only this
issue's two lines are, told by their words; a sentence of another issue stays.

The tab, the form and what was typed in it stay. Followed as it reads: `Cancel` (or `OK`)
in the form, then the door again: the question comes as ever (`Schematic "fb.sch" has
unsaved changes. ... Save changes before closing?`), or, where nothing is unsaved, the
door closes.

Where it is: `form_holds_question`, `property_form_up`, `form_line_say`, `form_line_down`,
`form_line_gone`, `form_holds_ask_say` and `schpin::holds_typed` in `src/xschem.tcl`;
`slickprop::holds_typed` in `src/property_form.tcl`. Asked by `close_schematic_window` (at the key: once before
anything is released, for the form that holds a change; once before its questions), by
`quit_xschem` (File > `Quit Xschem`, its key, the main window's close button) and by
`ask_save` where it cannot make its box.

Measured on the code before (`tests/headless/test_close_quit_say_form_up_2265.tcl` against
the binary of the tree before this issue: 20 rows red): the question was tried, could not
come, and nothing was said; with nothing unsaved and a note typed in the form, Ctrl-w
closed the tab and the Quit took its last steps.

## Limits

- **Where the sentence is seen, measured.** The second reader measured the user's layout
  (the saved main window is 1307x1040) without raising the Command window: at 1366x768 and
  at 1920x1080 the status line is under the screen's edge (root y 1099) and the Command
  window lies wholly under the main window; at 2560x1440 the status line is in view (root
  y 1252) and the Command window is still under the main window. So on the two smaller
  screens the form's own line is the one place in view. Rehearsed on
  13 December 2026 in a copy of the user's settings with a real pointer and real keys,
  the Command window never raised (`/home/analog/gbs15/R14/F/look/out/l3.txt` at 1366x768,
  `l4.txt` at 1920x1080): after Ctrl-w, after File > `Quit Xschem`, after the main window's
  close button (nothing unsaved, a name typed in the form), after Ctrl-w on the edited
  sheet and after File > `Open` the form's own line read the short sentence and was in
  view (root y 279 at both sizes, the form dragged off the block); the status line read
  the same at root y 1099, under the edge; the Command window's last line was under the
  main window.
  Under a form that waits (no line of its own) nothing is in view on those two screens:
  the Quit from the menu is refused in the status line and the Command window alone.
- **Left as they were, beside the open question of issue 2050**: the tab menu's `Close
  tab`, File > `Close schematic`, and the main window's close button where it closes the
  tab in front (another tab is open; a tab has no close button of its own): they ask the box of their
  own or try the question, close nothing under a form, and say nothing (row K4). With the
  form of that tab holding a change and nothing unsaved, they close the tab as before.
  (Since issue 2341 the main window's close button where it closes the tab in front is under
  this issue's rule, and row K4 holds that; the other two are as they were.)
  (Since issue 2449 the tab menu's `Close tab` and File > `Close schematic` close nothing under a
  form that waits or that holds a typed change, and say so.)
- **The forms that wait hold typed text too** (`Enter text`, `Edit <kind> properties`,
  `Text input`): with nothing unsaved, File > `Quit Xschem` under them ends xschem as
  before and what was typed there goes with it. The rule of point 2 is for the instance's
  form and the placed pin's form only. Open 3.
- **The pin's form `Edit Pin` has no line of its own**: its sentences stand in the status
  line and in the Command window, which the measurement above found out of view at
  1366x768 and at 1920x1080 in the user's layout.
- **The line that is taken down is the one that says `nothing was closed`**. The line of
  point 3 (`a question could not be asked, nothing was done`) stays after a later close
  until the form says something else or is closed: it speaks of another door.
- **With nothing unsaved and nothing typed the doors are as they were**: Ctrl-w closes the
  tab under the form (row C5, and row E4 for the pin's form; the form then says its tab was closed, issue 2165), and the
  Quit goes on to end xschem (read, not driven: a row cannot outlive it).
- The forms that wait mark their window busy, so the KEY Ctrl-w does nothing under them,
  as every key (issue 2166); the menu's Quit is reached there and says the line.
- A form that is no property form (`Search`, `Add labels to instances`, `Input number`) is
  not told: under it the doors are silent, as before. Not driven. Open 2.
- The form has ONE line: a sentence of this issue takes the place of the one that stood
  there (a count the limits corrected, issue 2167; what a press left unwritten, issue
  2226), and stays until the form says something else, its door goes through, the form
  is closed, or, for the line of a change that was not applied, `Apply` leaves nothing
  typed in the form (issue 2309). What the user then no longer sees: after the `OK` that issue 2226 keeps up,
  one refused Ctrl-w puts this issue's line in the form's line AND in the status line, and
  issue 2226's instruction (show one of the unwritten devices with Prev or Next and apply
  there) is left in the Command window alone (the second reader's measurement, variant M
  of its probe `count3.tcl`).
- The status line's copy comes down only where the window in front at the form's close is
  the one that reads it; in another tab it stays until that tab's next message.
- An ASE-L session's `Save State?` is another window and can come over a form: a Quit
  with nothing unsaved on any sheet asks it as before.
- A move under way with a form up: the Quit's line is asked before the move is given up,
  so an edit that only the move made is not counted; the door then goes on as before.
- The session log: File > `Quit Xschem` that ended nothing leaves `# declined:
  quit_xschem`, as before (row L1); a `close_schematic_window` entered in the Command
  window and refused this way is the comment `# declined: close_schematic_window`, where
  it was a live line that a replay ran as a close (row L2); the key writes no line.
- **A typed line of SEVERAL commands whose first is the refused close** (`close_schematic_window
  ; xschem wire ...`): in the session the close returns and the wire is drawn; the log gets
  the comment and nothing of the line from the door onward (the rule of issue 2232 for
  every door given up inside a typed line), so a replay is one command short. The same at
  the Quit, older. Not built here: the cure is in the door-line procs of the replay door's
  item. Open 4.
- Separate windows instead of tabs: the form of the first window up, Ctrl-w in a second,
  edited window says the line there and closes nothing (row W1); File > `Quit Xschem`
  picked in the first window's menu says it in that window (row W2).
- Without a display no form is up: nothing changes there.

## Open

1. The tab menu's `Close tab`, File > `Close schematic` and the main window's close button
   where it closes the tab in front (a tab has no close button of its own) ask the engine's box over
   the form or try the question (the second reader of issue 2165 drove a `Cancel`). They
   stand beside the open ruling of issue 2050: left to the user. (The button was brought
   under this issue's rule by issue 2341; `Close tab` and File > `Close schematic` stay open.)
2. The forms that are no property form (Limits). Options: `name` every window that holds
   the question's place (one rule, any title); `leave` (built: the property forms and
   their read-only viewers).
3. The forms that wait and hold typed text, at File > `Quit Xschem` with nothing unsaved
   (Limits). Options: `refuse` the Quit while such a form is up at all (it cannot tell
   whether something was typed); `leave` (built).
4. A typed line of several commands whose first is the refused close or Quit is replayed
   one command short (Limits). Options: `live` lines for the commands behind a door that
   returned (in the door-line procs, with the replay door's item); `leave`.
