# R12-B: the property forms keep what was typed (issues 2165 and 2166; part 2, issue 2167, comes after)

# PART 1 (issues 2165 and 2166), builder's receipt

Item B, part 1, of the twelfth round. Copy `/home/analog/g12b` (a linked worktree at the
round's base `5482231da`); the code before the round `/home/analog/g11z` (read only; started
only through this copy's launcher with `XSCHEM=/home/analog/g11z/src/xschem` and my suite and
probe files; nothing was written there). Probes and logs: `/home/analog/gbs15/R12/B/`. Started
06:43:29 (MST, 2026-12-11, by `date`), limit 08:53:29. Handed back first at 07:51. The repair
pass of `/home/analog/gbs15/R12/rulings12_B1.md` (after the second reading,
`/home/analog/gbs15/driver/verify12_B1.md`): started 08:34:15, limit 75 minutes, handed back
at 09:06; the guard made me wait 60 s twice. Then ruling L1 of
`/home/analog/gbs15/R12/rulings12_B1b.md` (card B1-8, `refind`): started 09:06:29, limit 30
minutes, handed back at 09:13, no wait at the guard. This receipt describes the state after it. Issue numbers 2165 and 2166 are used;
2167 is part 2's and is not used here. Nothing is committed.

**Procs and C functions changed or added, by full name** (the last state, after the repair
pass of `/home/analog/gbs15/R12/rulings12_B1.md`)

- added, `src/property_form.tcl`: `slickprop::stays_elsewhere`, `slickprop::sheet_mark`,
  `slickprop::home_away` (the ONE helper of ruling R1), `slickprop::home_name`,
  `slickprop::refused_say`, `slickprop::closed_say`, `slickprop::refind` (ruling L1 of
  `/home/analog/gbs15/R12/rulings12_B1b.md`). Added, `src/xschem.tcl`: `form_up_say`.
- changed, `src/property_form.tcl`: `slickprop::do_apply` (its head only: the guard of issue
  2078 asks `slickprop::home_away` and stands BEFORE the read-only test, and ONE line after
  that test calls `slickprop::refind`; C's hunks are lower in the proc and are not
  touched), `slickprop::maybe_apply_then` (three lines at its head), `slickprop::load_pos`
  (four lines: `nav(home)`, `nav(stay_said)`, `nav(name)`, `nav(sym)`).
- changed, `src/xschem.tcl`: `schpin::apply` (a guard at its head, the answer -1),
  `schpin::edit_form` (it notes the sheet; `OK` and Return close the form only after an apply
  that was taken). Changed, `src/editprop.c`: `edit_property()` (one test at its head, after
  `if(!has_x) return;`, naming the door).
- new keys of the form's own array `slickprop::nav`: `home`, `name`, `sym`, `stay_said`; new
  variable `schpin::home`.
- not touched: `slickprop::log_apply`, `apply_symbol_prop()`, `apply_instance_properties()`,
  `update_symbol()` and C's lines of `slickprop::do_apply` (C's); `scheduler()`;
  `slickprop::on_selection_changed`, `slickprop::nav`, `slickprop::restore_selection`,
  `slickprop::disp_name`, `slickprop::ok`, `slickprop::apply_now`, `slickprop::cancel`,
  `form_other_tab_say`, `window_form_elsewhere()`, `edit_text_property()`, `enter_text`,
  `text_line`, `callback()` (read, called, not changed).

## Cards

- `an-instances-form-with-a-typed-value-and-a-click-on-a-device-in-another-tab-loses-the-value-at-yes-and-at-no`
  -> `stay`: **built**, issue 2165. "Today" measured on `/home/analog/g11z` first (rows S1 to
  S3, S7): holds as the card says, and Prev / Next of the form with the other tab in front
  lose the typed value the same way (the card does not name them).
- `with-a-texts-form-up-two-doors-put-the-typed-size-back-and-select-all-then-ok-writes-the-typed-text-into-every-text`
  -> `small`: **built**, issue 2166. "Today" measured on the unrepaired code first (rows T1
  to T4): holds; `Edit with editor` is a third door with the same loss, and it started the
  editor while the form was up (the card names two doors). `Select all` then `OK` is left
  as it is, as chosen.

Cards for the page (nothing of these is built beyond what is said):

- **B1-1, CONFIRM (issue 2165, Open 1): how often the sentence is said.** Built: once, and
  again only after the form's own tab took a click that asks the form's question, or the
  form loaded a device anew. The other reading: at every click in the other tab (a line in
  the Command window per click).
- **B1-2, CONFIRM (issue 2165): Prev and Next of the form are under the same rule.** The card
  names the click. Measured Before (row S7): with x1 and x2 selected, a note typed, another
  tab in front, `Next` asked `Apply your changes to x7 before switching?` and at `Yes` the
  form showed x8 of the OTHER tab; the typed note was gone. Built: the form stays, the same
  sentence. The rule sits in the one proc both doors ask (`slickprop::maybe_apply_then`).
- **B1-3, CONFIRM (issue 2166; narrowed by ruling R3): which form stops which door.** The
  text's form (`Enter text`) stops every second door: it is the one form where a second door
  did harm. With any other form of that window up (a wire's, a shape's, the sheet's own
  property, `Edit Pin`, `Search`) only Properties > `Edit` is answered by the line (it did
  nothing and said nothing before; now the line says why); the view doors (Properties >
  `View`, Ctrl+Shift+Q, a typed `xschem view_prop`) open `View data` beside the form as
  before the round, and `Edit with editor` does there what it did (not stopped, not driven).
  The instance's `Edit Properties` is as it was.
- **B1-4, CONFIRM (issue 2166): `Edit with editor` is stopped too** (the card names View and
  Edit). Before: the size field went back and the editor started with the form still up.
- **B1-5, OPEN (issue 2166, Open 1): the instance's form up, `q` or Properties > `Edit` for a
  text, a wire or a shape.** Older, unchanged: nothing comes and nothing is said (row I4; the
  terminal gets `tcleval(): evaluation of script: enter_text {text:} normal failed`).
  Options: `say` the same line there | `leave`.
- **B1-6, OPEN (issue 2165, Open 2): nothing typed, another tab in front, Prev or Next.**
  Older, unchanged, read not driven: the form shows the device of the tab in front that has
  the next device's number. Options: `stay` | `leave`.
- **B1-7, CONFIRM (issue 2165, Open 3; my finding F1, the reader's F1): `Edit Pin` is under
  the sheet rule.** No card names it; it is the instance's form for a pin placed on the
  sheet, and it wrote the typed name into the pin of the same name of whatever sheet was in
  front (another tab, a sheet loaded in place, one level down). Built: with another sheet in
  front `OK`, `Apply` and Return write nothing, say issue 2078's sentence (`tab`, or `sheet`
  in the form's own tab), and the form stays with what was typed; its tab closed: nothing
  written, one sentence, the form closes. The other reading: say it and close the form at
  once, as the forms that wait do (what was typed is then gone).
- **B1-8, CONFIRM (issue 2165, Open 4; ruling L1): the instance's form after the way down and
  up finds its device by name, under three guards.** Found by ruling R1's "drive and report":
  the way down and up makes the sheet's devices anew, the form holds its device by the
  session's own number, and `OK` answered the box `The object being edited no longer exists
  ... Your changes were NOT applied.`, where the sentence said one level down names `OK`.
  Built: `refind`: back on its own sheet the form takes the device of its name when exactly
  one instance carries the name, its symbol is the one the form loaded and its stored
  properties are character for character the ones the form loaded; `OK`, `Apply` and Return
  then write. If one fails: the box as before, nothing written. The device is NOT looked for
  with `Apply to` on `All Selected` (the box, the form stays with what was typed) nor with
  another file in the form's own window and level (the sentence that says `sheet`, nothing
  written): the driver's last pass. The other option: the box.
- **B1-9, OPEN (the reader's F7, older, not driven): a typed `xschem edit_prop selected` while
  a form is up sets the instance form's `Apply to`** before the door is asked. Options:
  `build` (recommended; it is in `scheduler()`, a later batch) | `leave`.
- **B1-10, OPEN (the reader's F8): the line of issue 2166 stands in the status line after the
  form is closed**, until the next line is written there, as issue 2078's does. Options:
  `leave` (recommended) | `clear`.
- **B1-11, OPEN (my finding F2, item D's ground): the menu writes a live `xschem edit_prop` /
  `xschem view_prop` line into the session log for a press that did nothing.** Nothing built.

### Look cards (ruling R4: each typed from its first line in a fresh start, at 1366x768)

Rehearsed AS TYPED off screen at 1366x768 under openbox, in a throwaway HOME (a copy of the
prepared settings copy), by `/home/analog/gbs15/R12/B/cards/typed.sh` (the method of item A's
`reh/typed.sh`: the card's terminal lines run as they stand, the probe `cards/card.tcl`
presses the steps); what each step shows is copied from the logs `cards/logs/card_2165.txt`,
`card_2166.txt`, `card_pin.txt`. The two sheets are the tree's own
(`doc/claude/left_1915_batch/receipts/R12-B-sheets/`): R1, R2, the texts ALPHA and BETA and
an input pin `IN_A` in `tabA.sch`; R7, R8 and an input pin `IN_B` in `tabB.sch`.

The start of every card, in a terminal, from the tree's root:

    rm -rf ~/r12try_b && mkdir -p ~/r12try_b && cp -r sky130A ~/r12try_b/
    ln -s "$PWD/src" ~/r12try_b/src && ln -s "$PWD/xschem_libs_newsym" ~/r12try_b/xschem_libs_newsym
    cp doc/claude/left_1915_batch/receipts/R12-B-sheets/tabA.sch doc/claude/left_1915_batch/receipts/R12-B-sheets/tabB.sch ~/r12try_b/
    cd ~/r12try_b && ./sky130A/run.sh tabA.sch tabB.sch --norecent

It shows: the schematic window with the tabs `tabA.sch` and `tabB.sch` (`tabB.sch` in
front), the Command window (its title begins `xschem CIW`), the `Library Manager` and the
`Tip of the day`. The schematic window comes up at its saved size; on a screen lower than
that window its status line is under the screen's edge, so every sentence below is read in
the COMMAND WINDOW (the status line holds the short form where it can be seen).

The way to leave, for every card: File > `Quit Xschem`. It asks `Schematic "tabA.sch" has
unsaved changes. Save changes before quitting?` (`Yes`, `Cancel`, `No`): click `No`. Then
`rm -rf ~/r12try_b` in the terminal.

**LOOK L-B1 (issue 2165, the instance's form).**
1. In the `Tip of the day` window click `Close`. If the `Library Manager` lies over the tabs
   of the schematic window (it does in the start as saved), drag it aside by its title bar.
   Click the tab `tabA.sch`.
2. Click on the resistor R1 (the left one) and press `q` with the pointer on the sheet: the
   form `Edit Properties` comes up, its heading `R1  —  devices/res.sym`.
3. In the field `value` replace `1k` by `15k`. Do not press Apply or OK.
4. Click the tab `tabB.sch` (the form stays up, showing R1 with 15k), then click on the
   resistor R8 (the right one). Expect: no box; R8 is selected; the form still shows R1 with
   15k; the Command window says `Edit properties: the form holds changes for R1 that are not
   applied. Go back to its tab and press OK or Cancel there.` (the status line: `Go back to
   the form's own tab and press OK or Cancel there: it holds changes for R1`).
5. Click the tab `tabA.sch`, then `OK` in the form. Expect: the form closes, R1 reads 15k,
   the tab row reads `tabA.sch*` and `tabB.sch`. Press `u` with the pointer on the sheet: R1
   reads 1k again (the tab keeps its `*`).
6. Leave as said above.

**LOOK L-B2 (issue 2166, the text's form).**
1. In the `Tip of the day` window click `Close`. If the `Library Manager` lies over the tabs
   of the schematic window (it does in the start as saved), drag it aside by its title bar.
   Click the tab `tabA.sch`.
2. Click on the text `ALPHA` (upper left) and press `q` with the pointer on the sheet: the
   form `Enter text` comes up.
3. In the form replace the text by `ALPHA typed` and the size `0.4` by `0.7`, and tick
   `Bold`. Do not press OK.
4. In the schematic window's menu bar: Properties > `Edit`. Expect: nothing changes in the
   form (the text, 0.7, `Bold` ticked), no second window comes, and the Command window says
   `Close the form that is open first` (so does the status line).
5. Step 4's click on the menu bar gave the schematic window the keyboard. Do not click in
   the form again, and do not click on the sheet (a click on the sheet is the form's `OK`);
   move the pointer over the sheet and press Ctrl+Shift+Q. Expect: the same line once more
   in the Command window, no window `View data`, the form as typed. (If you clicked in the
   form since step 4, do step 4 again first: a key typed with the keyboard in the form goes
   into the form's field.)
6. Click `OK` in the form. Expect: the text reads `ALPHA typed`, larger and bold; the tab row
   reads `tabA.sch*`. Press `u` with the pointer on the sheet: `ALPHA` at its old size.
7. Leave as said above.

**LOOK L-B3 (issue 2165, the form of a pin placed on the sheet).**
1. In the `Tip of the day` window click `Close`. If the `Library Manager` lies over the tabs
   of the schematic window (it does in the start as saved), drag it aside by its title bar.
   Click the tab `tabA.sch`.
2. Click on the input pin below R1 (its name reads `IN_A`) and press `q` with the pointer on
   the sheet: the form `Edit Pin` comes up with `IN_A` in `Pin Name:`.
3. Replace the name by `IN_TYPED`. Do not press OK. Click the tab `tabB.sch`, then `OK` in
   the form. Expect: the form stays with `IN_TYPED`; the pin of `tabB.sch` still reads
   `IN_B` and the tab row shows no `*`; the Command window says `Edit Pin: nothing was
   changed, because another tab came in front while the form was open. Go back to the
   form's own tab and press OK there.`
4. Click the tab `tabA.sch`, then `OK` in the form. Expect: the form closes, the pin reads
   `IN_TYPED`, the tab row reads `tabA.sch*`.
5. Leave as said above.

How far "as typed" went: the terminal lines ran as they stand; clicks on the sheet and keys
were generated with a place and a time; the form's fields were written into the widgets;
a tab was pressed by its button's own command (a generated press and release with no motion
between them raised `bad window path name ".tabs.mm"` in `swap_tabs` in this start, seen in
the first run of the probe, whose log the next run replaced: not followed up; it is either
the probe's press or an older defect of a click with no motion at all); the
keyboard of L-B2 step 5 was given to the sheet by the probe (the hand's way is step 4's
click on the menu bar, which the reader measured). Not rehearsed by a hand, and not on the
user's Windows X server. At 1920x1080 the cards were not run again after the repair pass.

## What is built

### Issue 2165 (the instance's form, something typed, its own sheet not in front)

What the user saw, and why: the issue file
`doc/claude/issues/2165-an-instances-form-with-something-typed-stays-when-a-device-of-another-tab-is-clicked.md`.
The cause by proc: `slickprop::on_selection_changed` follows the selection of whatever sheet is
in front and hands on to `slickprop::maybe_apply_then`, which asks with
`slickprop::disp_name` (the form's instance number looked up in the sheet in front), runs
`slickprop::do_apply` at `Yes` and then the switch; `slickprop::restore_selection` at
`Cancel` selects the old numbers in the sheet in front. `slickprop::nav` (Prev, Next,
Alt-Left, Alt-Right) comes through the same proc.

**The one helper (ruling R1).** `slickprop::load_pos` notes `nav(home)`, the sheet the form
took its device from: `slickprop::sheet_mark` = {window number; level; file}.
`slickprop::home_away <mark>` answers where that sheet is against the one in front now: `{}`
(in front), `tab` (another window), `level` (its own window, another level), `file` (its own
window and level, another file), `closed` (no entry of `xschem windows` carries its number:
ruling R2; the number is never given twice). Every place that asked "is the form's own tab in
front" asks it: `slickprop::stays_elsewhere` (so `slickprop::maybe_apply_then`), the head of
`slickprop::do_apply`, and `schpin::apply`.

**The stay (the card).** `slickprop::maybe_apply_then` asks `slickprop::stays_elsewhere`
first. With `tab` or `level` and `slickprop::is_dirty` (the form's own test; no second one
was written) it answers 1: neither the action nor the cancel action runs, and the sentence
is said through `::ciw_echo` (tag `error`, as issue 2078's) with its short form through
`xschem::field_say`, once (`nav(stay_said)` holds the window and level it was said for;
cleared when the form's own sheet is seen at the next question, and by
`slickprop::load_pos`). For `tab` the sentence is the card's, word for word; for `level` it
says `sheet` where the card says `tab`. With the form clean, in the form's own sheet, and
for `file` (ruling R1: the instance's form with a sheet loaded in place is left as it was)
it answers 0 and everything runs as before.

**`OK`, `Apply`, Return (issue 2078's guard, ruling R1).** At the head of
`slickprop::do_apply`, BEFORE the read-only test: `tab` and `level` say issue 2078's sentence
(`slickprop::refused_say`: `form_other_tab_say` for a tab, the same sentence with `sheet`
for a level) and answer -1: nothing written, the form stays with its device and what was
typed. A read-only tab in front no longer closes the form without a word or shows a device
of that tab in it (the reader's F2; rows RO1, RO2). `file` (another file in the form's own
window and level) is refused the same way, with `sheet`: the driver's last pass, at the end
of this receipt.

**The form's tab closed (ruling R2).** At a click (`slickprop::stays_elsewhere` answers 2):
with something typed, `slickprop::closed_say` says one sentence that names the device and
says its tab was closed and nothing was applied; `slickprop::maybe_apply_then` then runs the
action with no question, so the form follows that click as a clean form does (row CL1). At
`OK`, `Apply` and Return (`slickprop::do_apply`): nothing written, that sentence (only if
something was typed), and `slickprop::cancel` closes the form (rows CL2, CL3). No sentence
names a tab that is gone.

**Down, a click, up again, `OK` (ruling R1's "drive and report", then ruling L1).** One
level down the form stays and says where to go back; `OK` there is refused with the `sheet`
sentence (rows DN1, DN2). The way down and up makes the sheet's devices anew (older), and
the form holds its device by the session's own number: up again, `OK` answered the box
`The object being edited no longer exists ... Your changes were NOT applied.`, so the cure
the sentence names could not be followed. Now `slickprop::do_apply` calls
`slickprop::refind` after its read-only test, above C's lines: when no instance carries the
number (`xschem instance_index` answers -1), the form takes the device of its NAME
(`nav(name)`) on the sheet in front, only when all three hold: (1) exactly one instance's
stored `name` is that name; (2) its symbol (`xschem getprop instance <i> cell::name`, as C's
code reads the cell) is `nav(sym)`, the one `slickprop::load_pos` loaded; (3) its stored
text (`xschem getprop instance <i>`) is character for character `loaded_prop`, the old
text `slickprop::do_apply` hands to `xschem apply_properties`. Then `nav(disp_id)` (and its
place in `nav(ids)`) is that device's `xschem instance_id`, and the apply goes on as ever:
`OK`, `Apply` and Return write the typed values, the sheet is marked edited, one `u` takes
them back (rows DN3, DN4, DN5). If one fails nothing is changed and the apply ends at the
box as before (rows GD1 to GD3: no instance of the name; another symbol; another stored
text; each state made by a typed command after the way up, the box answered by the row).
No new sentence, no new box.

**An undo with the form up (driven, row UN1; the code before and now alike).** The form of
x1 with a typed note, a change of x2 made by a typed command and taken back by the key `u`,
then `OK`: the typed note is written into x1 and no box comes, on `/home/analog/g11z` too:
the device keeps its number through that undo, so `slickprop::refind` is not asked. Where
an undo makes the devices anew (the engine's comment names the undo kept on disk; not
driven), the same three guards decide.

### Issue 2165, the form of a pin placed on the sheet (my finding F1 and the reader's F1)

`q` on an ipin, opin or iopin instance opens `Edit Pin` (`schpin::edit_form`, handed over by
`slickprop::edit_form`) in place of `Edit Properties`. It floats, and `schpin::apply`
addresses the pin by its NAME in the sheet in front (`xschem setprop instance $inst lab`,
`xschem set_pin_type`): with another sheet in front (a tab; a sheet loaded into the form's
own tab by a typed `xschem load <file>`; one level down) the typed name went into that
sheet's pin of the same name, or a Tcl error came up (`xschem setprop: schematic is
read-only`, `instance not found`).

What changed: `schpin::edit_form` notes `slickprop::sheet_mark` in `schpin::home`.
`schpin::apply`, with the form up (`.dialog.f.cd`, the form's own direction box), asks
`slickprop::home_away`: `tab`, `level` and `file` write nothing, say
`slickprop::refused_say {Edit Pin} <tab|sheet>` and answer -1 (`OK` and the Return key
destroy the form only when the answer is not -1); `closed` writes nothing, says
`slickprop::closed_say {Edit Pin} <the pin>` when something was typed, and closes the form.
A call of `schpin::apply` with no form up (`tests/headless/test_pin_rename_propagate.tcl`
makes one) is as before. Rows S13 to S15, PK1, PL1, PL2, PD1, PD2.

### Issue 2166 (a second door while the text's form is up)

What the user saw, and why: the issue file
`doc/claude/issues/2166-a-second-door-into-the-properties-does-nothing-while-a-form-is-up.md`.
The cause by function: `edit_property()` runs again for the second door; `edit_text_property()`
sets `tctx::retval`, `props`, `tctx::hsize` and `tctx::vsize` before its form, and the form
that is up is bound to the two sizes; `enter_text` runs `slicktext::init` (the ticks) before
it fails on the window that is there.

What changed: `edit_property()` asks `form_up_say <door>` (`edit`, `editor` or `view`) right
after `if(!has_x) return;`, before anything is set, and returns when it answers 1.
`form_up_say` answers 0 with no window `.dialog`, and with the instance's floating form up
(`::slickprop_form_open` set AND that form's own row `.dialog.fnav` there: the mark alone
does not let a door through, row T9). With the text's form up (the window's title is `Enter
text`) it answers 1 for every door. With any other form up it answers 1 for the door `edit`
only (ruling R3): the view doors and the editor are as they were. Where it answers 1 it
gives the one line to `::ciw_echo` (the Command window, ruling R4) and to
`xschem::field_say` (the status line). Without a display (`winfo` is not there) it answers
0, and `edit_property()` has returned before it anyway.

Every form of that window, with a second door, Before against After (rows of the suite;
Before = the code before the round; ruling R3's table):

| the form that is up | the door | Before | After |
|---|---|---|---|
| a text's (`Enter text`) | Properties > `Edit` | size back to stored, `Bold` unticked; OK writes the typed text at the old size, not bold | nothing changes; the line (status line and Command window); OK writes text, size, tick (T1, T6, C1) |
| a text's | Ctrl+Shift+Q, Properties > `View` | size back; `View data` comes; OK writes at the old size | nothing changes, no window; the line (T2, T3, C2) |
| a text's | Properties > `Edit with editor` | size back; the editor starts | nothing changes, no editor; the line (T4) |
| a text's | `q` | refused by the window's busy mark; nothing said | the same (T5, C3) |
| a wire's | Properties > `Edit` | nothing changes, nothing said; OK writes | nothing changes; the line; OK writes (W1) |
| a wire's | Ctrl+Shift+Q | nothing comes, nothing said | the same (W2) |
| a rectangle's | Properties > `Edit` | nothing changes, nothing said; OK writes | the same with the line (R1) |
| the sheet's own property | Properties > `Edit` | nothing changes, nothing said; OK writes | the same with the line (G1) |
| the sheet's own property | Ctrl+Shift+Q, Properties > `View` | `View data` comes beside the form; OK writes | the same (G2, G3) |
| `Edit Pin` (floats) | Properties > `Edit` for a text | nothing comes, nothing said | nothing comes; the line (E1) |
| `Edit Pin` | Ctrl+Shift+Q on the pin | `View data` comes | the same (E2) |
| `Search` | Properties > `View`, Ctrl+Shift+Q | `View data` comes for the device selected | the same (SR1, SR2) |
| `Search` | Properties > `Edit` | nothing comes, nothing said | nothing comes; the line (SR3) |
| any of these but the text's | Properties > `Edit with editor` | not driven | not stopped: what it did before (the answer 0; not driven) |
| the instance's `Edit Properties` (floats) | `Edit`, `q` | nothing changes, nothing said; OK writes | the same (I1, I3) |
| the instance's | Ctrl+Shift+Q | `View data` comes beside the form; OK writes | the same (I2) |
| the instance's | `Edit` for a text selected meanwhile | nothing comes, nothing said | the same (I4) |
| none | `Edit`, Ctrl+Shift+Q, `View` | the form / `View data` comes | the same (N1 to N3) |

## Rows, and how each was seen red

`tests/headless/test_form_stays_other_tab_2165.tcl` (34 rows; display only, registered in
`dcases`). Red run on the code before the round: `XSCHEM=/home/analog/g11z/src/xschem ...
gated_xschem.sh --script <the suite>`, log `/home/analog/gbs15/R12/B/red_2165_display.log`
(`XSCHEM_SHAREDIR = /home/analog/g11z/src` in it; the last run, all rows): `RESULT: 29 FAILED
(5 passed)`.

| row | what it reads | red on the code before |
|---|---|---|
| S1 | the card, the old box answered `Yes`: the form, the boxes, the Command window, the status line, tab C's selection, both tabs, then OK back in tab A | the box `Apply your changes to x7 before switching?`; issue 2078's sentence; the form shows x8; x1 keeps NOTE_A |
| S2 | the same, `No` | the box; the form shows x8; x1 keeps NOTE_A |
| S3 | the same, `Cancel` | the box; tab C's selection is x7, not x8 |
| S4 | three clicks in tab C: said once; the question in the own tab; a second visit says it again | the box at the first click; the form shows x8 |
| S5 | nothing typed: the form follows to x8, and its OK writes x8 | green Before and After (the control; its first cut expected the row's own line in the status line, where the click's line stands on both: the expectation was corrected) |
| S6 | the question stays in the form's own tab | green Before and After (the control) |
| S7 | Prev / Next: x1 and x2 selected, typed, tab C in front, `Next` | the box names x7; the form shows x8 |
| S8 | then OK back in tab A writes x1 and leaves x2 | the form shows x8; x1 keeps NOTE_A |
| S9 | the other way out: Cancel back in tab A | the box |
| S10 | the short form is narrower than the status line, in pixels; the pin form's short form too | green Before and After (it measures the sentences) |
| S12 | the next press a hand makes: `q` on x8 in tab C with the form up; then OK back in tab A writes x1 alone | the box `Apply your changes to x7 before switching?` at the click; the form shows x8; after the OK back in tab A x1 keeps NOTE_A |
| S11 | after Apply back in the own tab, a second note typed and a click in tab C: said once more | the box; the form shows x8; x1 keeps NOTE_A. A break run too (`p/break_s11.tcl`: `slickprop::load_pos` without its `set nav(stay_said) {}`): S11 alone red, `1 FAILED (10 passed)` |
| S13 | `Edit Pin` of tab A's p1, a name typed, tab C in front (it holds a p1 too), `OK`: nothing written, the form stays, the sentence and its short form; then `OK` back in tab A writes tab A's pin alone | the form closed; tab C's p1 reads `PIN_TYPED` and tab C is marked edited; tab A's p1 keeps `PIN_A`; nothing said |
| S14 | the same with `Apply`, then the Return key; then `Cancel` back in tab A | `Apply` wrote tab C's p1 and marked it edited; Return closed the form; nothing said |
| S15 | the control: `OK` in the form's own tab writes and closes; `schpin::apply` called with no form up, another tab in front, writes that tab's pin | green Before and After |
| RO1 | tab C read-only, a click on x8 there: the form stays, the sentence once | the form went over to x8 with no question; the typed note gone |
| RO2 | then `OK`, `Apply`, Return with the read-only tab in front: the form stays with x1 and the note, issue 2078's sentence at each, tab C untouched; `OK` back in tab A writes x1 | (the form was x8's) |
| DN1 | the way down into x1's block, a click on x9 there: the form stays; the sentence says `sheet` | the question, and the form went over to x9 |
| DN2 | `OK` one level down: refused, the `sheet` sentence, nothing written | (the form was x9's) |
| DN3 | up again, `OK`: the typed note is written into x1 (found by its name), the form closes, no box, the sheet is edited, one `u` takes it back | red by the road (the form had gone over to x9); the box itself was measured on this copy before ruling L1 (the row then pinned it) |
| DN4, DN5 | the same road with `Apply` (the form stays and shows the note) and with the Return key | red by the road |
| GD1 | guard 1: after the way up no instance is called x1 (a typed `xschem setprop instance x1 name xz`): the box, nothing written | red by the road |
| GD2 | guard 2: the symbol replaced (a typed `xschem replace_symbol`): the box, nothing written. A break run (`p/break_gd.tcl`, `BREAK=sym`: the guard taken out): GD2 alone red, `1 FAILED (33 passed)` | red by the road |
| GD3 | guard 3: the note changed by a typed `xschem setprop`: the box, and the command's note is not written over. A break run (`BREAK=prop`): GD3 alone red, `1 FAILED (33 passed)` | red by the road |
| UN1 | an undo with the form up, then `OK`: the typed note is written, no box | green Before and After (the device keeps its number through that undo) |
| CL1 | tab A closed, a click on x8 of tab C: one sentence (the tab was closed, nothing applied), no box, the form follows; the next click with no word; a note typed then is written by `OK` | the box `Apply your changes to x7 before switching?` |
| CL2, CL3 | tab A closed, `OK` / `Apply` with tab C in front: nothing written, the sentence, the form closes | issue 2078's sentence (it names a tab that is gone); the form stayed |
| PK1 | `Edit Pin`, tab A closed, `OK` with tab C in front: nothing written, the sentence, the form closes | tab C's p1 took the typed name |
| PL1, PL2 | `Edit Pin`, another sheet loaded into tab A by a typed `xschem load`: `OK` refused with the `sheet` sentence, that sheet's p1 untouched; the form's own sheet loaded again, `OK` writes its pin | that sheet's p1 took the typed name |
| PD1, PD2 | `Edit Pin`, the way down into x1's block (its sheet holds a p1): `OK` refused, nothing raised; up again, `OK` writes tab A's pin | the block's p1 took the typed name |

`tests/headless/test_second_door_form_up_2166.tcl` (33 rows on a display, 1 without;
registered in both lists). Red run on `/home/analog/g11z` (the last, all rows), log
`/home/analog/gbs15/R12/B/red_2166_display.log`: `RESULT: 15 FAILED (18 passed)`.

| row | red on the code before |
|---|---|
| T1, T6 | the fields after the door read `{ALPHA typed} 0.4 0`; the sheet holds size 0.4, not bold; the status line is the row's own |
| T2, T3 | the fields read 0.4; `View data` came; the sheet holds 0.4 |
| T4 | the fields read 0.4; the editor was started once |
| T7 | the line is not said (the cure cannot be followed from a line that is not there) |
| T8 | another tab in front (the ` + ` of the tab row pressed while the form waits), Properties > `Edit` there: the line is not said in the window in front |
| T9 | the mark of the floating form left set (its window taken away from outside): as T1. A break run too (`p/break_t9.tcl`: `form_up_say` told by the mark alone): T9 alone red, `1 FAILED (25 passed)` |
| W1, R1, G1, E1, SR3 | the line is not said (nothing else differs) |
| C1, C2 | the line is not given to the Command window (C2 also: `View data` came over the text's form) |
| W2, G2, G3, E2, SR1, SR2 | green Before and After: the view doors under another form than the text's are as before the round (ruling R3) |
| T5, C3, W0, R0, I1 to I4, N1 to N3, P1, and N2166-0 without a display | green Before and After: the controls |

## What changed that nobody asked for (measured against the code before)

1. With the form of a wire, a rectangle, the sheet's own property, `Edit Pin` or `Search` up,
   Properties > `Edit` now says the line (Before: silent; nothing was lost). The view doors
   and the editor under those forms are as before the round. Card B1-3.
2. `Edit with editor` with the text's form up no longer starts the editor (row T4). Card B1-4.
3. Prev / Next with another sheet in front and something typed: the form stays (rows S7, S8).
   Card B1-2.
4. A read-only tab in front, something typed: the form stays at the click AND at `OK`,
   `Apply`, Return (rows RO1, RO2). Before the round the click made the form follow with no
   question and the typed value was dropped.
5. One level down in the form's own tab, something typed: the form stays at a click and
   refuses `OK` with the `sheet` sentence (Before: the question, or with a read-only block's
   sheet no question, and the form went over). Up again, `OK`, `Apply` and Return write the
   form's own device, found by its name under three guards (card B1-8).
6. The form's tab closed with something typed: one sentence, and the form follows the click
   with no question (Before: the question with a wrong name); `OK` and `Apply` then close
   the form with that sentence (Before: issue 2078's sentence, the form stayed).
7. `Edit Pin` with another sheet in front (a tab, a sheet loaded in place, one level down):
   `OK`, `Apply` and Return write nothing and the form stays (Before: the other sheet's pin
   was written, or a Tcl error came up); its tab closed: the form closes with one sentence.
   Card B1-7.
8. The line of issue 2166 is written into the Command window too (a line per stopped press).
9. Nothing else: a clean form follows as before (S5), the own sheet asks as before (S6), the
   instance's form with a second door is as before (I1 to I4), no form up is as before (N),
   `Edit Pin` in its own sheet and `schpin::apply` with no form up are as before (S15), the
   instance's form with a sheet loaded in place is as before (the reader's case `loaded`;
   `slickprop::home_away` answers `file` and both callers go on to the old code).

## States beside the item, and what each did

- Another tab in front with the text's form up (issue 2166): a plain switch to another tab
  is not taken while the form waits; the ` + ` of the tab row makes one (issue 2078). In the
  new tab Properties > `Edit`: the form keeps `TEXT typed` and 0.7, the status line of the
  window in front says the line (probe `p/states.tcl`, part 1, `p/states_after.out`; row T8).
- Windows in place of tabs (issue 2165; `tabbed_interface` 0, probe part 2): the form of
  window A's x1 with a typed note, a click on x8 of window C: x8 is selected, the form still
  shows x1 with the note, window C's status line has the short form. The OK back in window
  A was not read: my probe lost the window to the pointer there (an artefact of the probe).
- `u` after the OK back in the form's own tab (probe part 3): the OK writes x1's note, one
  `u` gives the old note back, one `U` the typed one: one step, as before.
- The mark of the floating form left set by something that takes its window away without
  its Cancel: the stop holds all the same (row T9; `form_up_say` asks for the form's own row
  of Prev and Next beside the mark).
- The property form's own unregistered checks (`tests/property_form/wrap.tcl`, which calls
  `slickprop::on_selection_changed` six times): 287 PASS, 1 FAIL (`PF9a`) Before and After
  alike (`p/pf_before.log`, `p/pf_after.log`).
- Where the line stands (issue 2166, in the user's form, `c3/text_form_geo_*.out`): the
  status line's own label holds `Close the form that is open first` (222 px of a line 874 px
  wide), and the form `Enter text` (737x324, opened by the pointer on the text) does not lie
  over it, at 1920x1080 and at 1366x768. The user's saved window is taller than both test
  screens, so the line itself is under the screen's lower edge in those runs (the saved
  geometry's doing, measured: its y is 1099).
- The session log (`--logdir`): the stay writes no line; the OK back in the form's own tab
  writes the form's one line as ever (C's ground). A stopped door of issue 2166: the menu
  writes `xschem edit_prop` / `xschem view_prop` into the log before the door runs, Before
  and After alike (`p/log_before.out`, `p/log_after.out`); the stop adds and removes no line.
  After the stop the form's own OK writes its three `xschem setprop text ...` lines with the
  typed size (Before: no line, nothing was written).
- 1366x768 (`AUDIT_SCREEN=1366x768x24`, openbox): both suites green; rows S10 and P1 measure
  the two status-line texts against the line's width there too. No form gained a line.
- In the user's form (their `cadence_style_rc` sourced, a copy of their settings as HOME, the
  look's own probes pointed at this copy, `c3/`): the card of 2165 at 1920x1080 and at
  1366x768 (no box; the sentence; the form keeps R1 with 15k; R8 selected; OK back in tab A
  writes 15k); nothing typed (the form follows to R8, nothing said); the card of 2166 by the
  menu's Edit (1920x1080), by Ctrl+Shift+Q (1366x768) and by `q` (the form keeps the text,
  0.7 and Bold; OK writes them). Outputs `c3/*.out`.
- `Edit Pin` (the pin form's cure): the form's own tab (S15: as before); `Apply`, then Return,
  then `Cancel` back in its tab (S14); a call with no form up, as a script makes it (S15);
  a read-only sheet: its `OK` and `Apply` are disabled and Return only closes, as before
  (read, not driven; `test_prop_form_readonly` is green). The pin's form has no Prev and
  Next and does not follow the selection, so a click in another tab does nothing to it. In
  the user's form (`c3/pin_form.tcl`, `c3/run3p.sh`, outputs `c3/pin_form_ok_1920x1080.out`
  and `c3/pin_form_ok_1366x768.out`): a click on the pin, `q`, a name typed, a click on the
  other tab, `OK` and `Apply` there: the form stays with the name, the other tab's pin keeps
  its own and is not marked edited, the Command window and the status line have the
  sentence; `OK` back in tab A writes tab A's pin. The form (312x117, no line added) and its
  buttons are inside the screen at both sizes.
- A read-only tab in front, the way down, the form's tab closed, a sheet loaded in place,
  for both forms: rows RO, DN, CL, PK, PL, PD (the repair pass; the reader's probes
  `p1_inst.tcl`, `p2_pin.tcl`, `p8_roads.tcl` drove them first, in the user's form).
- The `Search` form with a second door: rows SR1 to SR3.
- Without a display: no form comes up; `xschem edit_prop` and `xschem view_prop` answer
  nothing and raise nothing (row N2166-0); the suite of 2165 skips all its rows there.
- The Command window closed: not driven. By reading: the whole sentence of 2165 is then in
  no window (`ciw_echo` returns when its pane is not there), and the status line has the
  short form, which names the way out and the device. Issue 2078's sentence has that shape.
- A block whose sheet is read-only one level down (the user's form) was the reader's; my
  rows go down into an editable block. An ASE-L session window, a run under way: not driven.
- Something in hand (a wire being drawn, a move): not driven; neither change acts at a new
  moment (no write, no load, no wait is added).

## Findings

### F1 HIGH, older, a sibling: CURED in this pass. `Edit Pin` with another tab in front wrote the typed name into the OTHER tab's pin

Probe `/home/analog/gbs15/R12/B/p/pinform.tcl`, run on the code before the round
(`p/pinform_before.out`): tab A holds the pin `p1` (lab PIN_A), tab C a pin `p1` (lab PIN_C).
Tab A: `q` on p1, the form `Edit Pin`; a new name typed; a click on tab C; `OK`. The form
closed, tab C's p1 read the typed name and tab C was marked edited; tab A's p1 was as it
was. Nothing was said. Cause: `schpin::apply` addresses the pin by its NAME in the sheet in
front; the form does not wait, and issue 2078's guard was given to `slickprop::do_apply`
only. Cured as "What is built" says (rows S13 to S15, red first; card B1-7; a question in
the bank). It was first written here as a finding to decide; with the first whole family
pass green and 77 minutes of the limit left it was built, because it is the instance's form
of a pin and the harm the item's rule names, and the whole family was run again after it.

### F2 LOW, older (the session log): the menu writes a live `xschem edit_prop` / `xschem view_prop` line for a press that did nothing

Before and After alike (`p/log_before.out`, `p/log_after.out`): the menu's entry writes its
line before the door runs. A replay opens the form there and waits (the look card
`a-log-of-an-ase-l-session-given-again-opens-its-dialogs-and-answers-none` is about this
class). Not cured: the line is the menu's, on D's and the look's ground.

### F3 LOW, older, unchanged: with the instance's form up, a second door for a text, a wire or a shape is silent

Row I4; card B1-5.

### The second reader's findings (`/home/analog/gbs15/driver/verify12_B1.md`) and what the rulings made of them

- its F1 (MEDIUM, older: `Edit Pin`, a sheet brought into the form's own tab) and F2
  (MEDIUM, older: a read-only tab in front; one level down): BUILT, ruling R1 (the helper
  `slickprop::home_away`; rows RO, DN, PL, PD). What "drive and report" found: card B1-8.
- its F3 (MEDIUM, made by part 1: the form's tab closed): REPAIRED, ruling R2 (rows CL, PK).
- its F4 (MEDIUM, made by part 1's wide reading): NARROWED, ruling R3 (rows W2, G2, G3, E2,
  SR1 to SR3; the table of forms; card B1-3).
- its F5 (LOW, the cards) and the place of 2166's line: ruling R4 (the line in the Command
  window, rows C1 to C3; the cards written anew and run as typed at 1366x768).
- its F6 (LOW, the papers): issue 2165 and this receipt say the last state.
- its F7, F8 (LOW): cards B1-9, B1-10; nothing built. Its F9 (rows): see Gaps.

## Gaps I know of

- `doc/claude/TEST_LESSONS.md` was NOT read whole (184 kB). Read whole: its sections 1 to 3
  (rows that pass for the wrong reason; text scans and parse traps; Tk and event traps),
  sections 1 and 3 only after the suites' first cut. Of sections 4 to 7: every lesson's
  first sentence, and whole the lessons on a command run from a key, the count of a busy
  window, the status line's seam, `xschem select`, a door pressed by a script, the stand-ins
  for `tk_messageBox` and a form proc, and the session log's arm.
- The look cards were typed from their start line by a probe, not by a hand (the section of
  the cards says how far "as typed" went), at 1366x768 only after the repair pass.
- The rows the reader's F9 lists and that I did not add: Alt-Left / Alt-Right (the suite
  presses `Next`), a click on nothing, a rectangle, Ctrl-a, a wire and a double click in the
  other tab, the layer / Italic / other-attributes fields of the text's form, the typed
  `xschem edit_prop` / `xschem view_prop`, separate windows for the pin's form. They hold in
  the reader's probes of part 1's state; the repair pass does not change those roads.
- Not driven, read only: the forms of a line, an arc and a polygon; the context menu's
  entries for the attributes; the Command window closed; `Edit with editor` with another
  form than a text's up; File > `Reload` with a form up; the tab menu's `Close tab` (the
  rows close the tab by `xschem new_schematic destroy`); a sheet saved under another name
  with a form up (by reading: the instance's form is as before, `Edit Pin` refuses with the
  `sheet` sentence and `Cancel` is its way out).
- The pin form: windows in place of tabs were the reader's (`p2_pin.tcl`), not mine.
- Ruling L1: two instances with ONE name were not made (guard 1's row drives "no instance of
  the name"); an undo that makes the devices anew (the undo kept on disk) was not driven; the
  refind was not rehearsed in the user's form or on a look card (rows only); the others of a
  selection made before the way down are not found again (Prev and Next do not step to them).
- The user's Windows X server was not looked at; `:0` was not used (private Xvfb, openbox).
- The fences ran on `--nogui` and the display after the repair pass; of the family only the
  suites that read the session log ran on `--logdir` again (the table).

## Decisions that are the user's

Cards B1-1 to B1-11 above.

## COMMON point 76

Searched before building: `/usr/bin/grep -rl` under `doc/claude/issues` for `Apply your
changes`, `before switching`, `Enter text`, `second door`, `Edit Properties`, crossed with the
marks `RULING IS STILL THE USER'S` and `leave ... for me`: no issue holds both.
`tests/headless/owed.sh show` (read only): no entry about the property forms, the text's
form or a second door. Nothing was built on a kept question. Choices taken that no card and
no ruling names: B1-1, B1-2, B1-4 (confirmed by the rulings); B1-3 and B1-7 are built as
rulings R3 and R1 say, B1-8 as ruling L1 says.

## Join

**`src/property_form.tcl` (item C, committed `663ea572a`; batch 2's item T)**
- `slickprop::do_apply`: my hunk is at the HEAD of the proc and nowhere else: the line
  `if {[xschem get readonly]} { return 0 }` moved below the guard, and the guard's `if
  {[info exists nav(win)] && ...} { ... return -1 }` became `if {[info exists nav(home)]} {
  switch -- [slickprop::home_away $nav(home)] { tab ... level ... closed ... } }` with five
  comment lines added to issue 2078's comment. C's hunks (read as `git -C /home/analog/g12c
  show 663ea572a:src/property_form.tcl`: `set cellnamed ...`, `set newprop ...`, the call's
  last words `$newprop $oldprop 1 $symbol]`, the logged line with `lappend line $symbol`) are
  some forty lines lower and no line is shared: a three-way merge takes both. Check after it:
  `/usr/bin/grep -c 'slickprop::home_away \$nav(home)' src/property_form.tcl` answers 2 (the
  stay and the guard), and the read-only test of `do_apply` stands after the guard's closing
  brace. C's logged line is written only where `xschem apply_properties` answered 1, which
  is after the guard has returned: a refusal still writes no line.
- Ruling L1: ONE more line in `slickprop::do_apply`, `slickprop::refind`, right after
  `if {[xschem get readonly]} { return 0 }` and before `slickprop::lcv_compose_symbol`: above
  every hunk of C's. It changes `nav(disp_id)` before C's `set cellnamed [catch {xschem
  getprop instance [xschem instance_index $nav(disp_id)] cell::name} own]` reads it, so C's
  line reads the device found again; the sixth word of `xschem apply_properties` (the cell)
  is C's and is not given by me. One line more in `slickprop::load_pos`: `set nav(sym) $sym`
  after `set nav(name) ...`.
- New procs, in one block between `slickprop::stays_elsewhere` and the comment of
  `slickprop::maybe_apply_then`: `slickprop::sheet_mark`, `slickprop::home_away`,
  `slickprop::home_name`, `slickprop::refind`, `slickprop::refused_say`,
  `slickprop::closed_say`.
  `slickprop::maybe_apply_then`: three lines at its head (`set st [slickprop::stays_elsewhere]`
  and the two answers). `slickprop::load_pos`: `set nav(home) [slickprop::sheet_mark]` after
  `set nav(win) ...` (`nav(win)` stays, nothing of mine reads it), `set nav(stay_said) {}`,
  and `set nav(name) $inst_name` after `set inst_name ...`.
- T (Prev and Next, the form's growth): `slickprop::nav` itself is not changed; its question
  comes through `maybe_apply_then`, so with another sheet in front and something typed Prev
  and Next do not step (rows S7, S8). A change of T's that loads a device from `nav` keeps
  the three lines at the head of `maybe_apply_then`.
- Part 2 of this item (issue 2167, a line in the form): `slickprop::home_name` gives the name.

**`src/editprop.c` (items C, D)**
- Mine is ONE block at the head of `edit_property()`, right after `if(!has_x) return;`: a
  comment and `if(tcleval(x == 2 ? "form_up_say view" : x == 1 ? "form_up_say editor" :
  "form_up_say edit")[0] == '1') return;`. C's lines are in `apply_symbol_prop()` and
  `update_symbol()`: no line is shared and I add no call of either function. Check after
  the merge: `/usr/bin/grep -c 'form_up_say' src/editprop.c` answers 2 (the comment, the test).
- D (the door into a new tab taken with the form up, `newwin_other_command_waits`): my
  `form_up_say` answers 0 for the instance's `Edit Properties`; D's door does not come
  through `edit_property()`.

**`src/xschem.tcl`**
- `form_up_say {door}` (new) stands between `form_other_tab_say` and `proc newwin_no_place`,
  with its comment. `form_other_tab_say` is called, not changed.
- `schpin` (the pin's form; no brief of the round names it, by a grep of the briefs): one
  variable more in its `namespace eval` (`home`); `schpin::apply` has a comment before it,
  `variable home` and one guard block after `if {$inst eq {}} return`; `schpin::edit_form`
  has `variable home`, the line that notes `slickprop::sheet_mark` after its `.dialog` test,
  and its `OK` button and Return binding read `if {[schpin::apply] ne {-1}} { destroy .dialog }`.
- C's `replay_action_log_run` is elsewhere in the file; no hunk is shared.

**Shared lists**
- `tests/run_regression.tcl`: `headless/test_second_door_form_up_2166` in `hcases`;
  `headless/test_form_stays_other_tab_2165` and `headless/test_second_door_form_up_2166` in
  `dcases`; each a line of its own before `"headless/test_no_untitled_litter"]`.
- `src/startup_quiz_bank.tcl`: three questions after `form-answer-in-its-own-tab`, topic
  `{Property form}` (it held 1, now 4 of 6): `propform-typed-stays-other-tab` (shipped,
  true), `text-form-second-door` and `pin-form-ok-other-tab` (myths, false). And ONE proof of
  another question changed with the code under it: `form-answer-in-its-own-tab` (issue 2078)
  quoted `[xschem get window_number] ne $nav(win)` of `src/property_form.tcl`; it now reads
  the body of `::slickprop::do_apply` for `slickprop::home_away $nav(home)` and the body of
  `::slickprop::home_away` for `[xschem get window_number] ne $win`. `info complete` of the
  bank says 1; two items add questions here (C's is after `replay-reads-the-result-selected`).
- The suites of others that name what I touched (grep of `tests/`): `test_prop_form_readonly`
  (`maybe_apply_then`, `schpin::edit_form`), `test_pin_rename_propagate` (not registered; it
  calls `schpin::apply` with no form up), `test_prop_form_name_scope_1789` (`before
  switching`), `test_key_mark_own_window_2078` (rows F20, F21: the guard of `do_apply`),
  each green after the pass (the table). `tests/property_form/body.tcl` (not registered) was
  run in the first pass only (287 PASS, 1 FAIL `PF9a`, Before and After alike), not after
  the repair pass.
- New in the tree beside the receipt: `doc/claude/left_1915_batch/receipts/R12-B-sheets/tabA.sch`
  and `tabB.sch`, the two sheets the look cards copy into their scratch folder.

## Files changed (`git status --short` in the copy)

```
 M src/editprop.c
 M src/property_form.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2165-an-instances-form-with-something-typed-stays-when-a-device-of-another-tab-is-clicked.md
?? doc/claude/issues/2166-a-second-door-into-the-properties-does-nothing-while-a-form-is-up.md
?? doc/claude/left_1915_batch/receipts/R12-B-fix.md
?? doc/claude/left_1915_batch/receipts/R12-B-sheets/
?? tests/headless/test_form_stays_other_tab_2165.tcl
?? tests/headless/test_second_door_form_up_2166.tcl
```

## What I ran, one suite at a time behind the guard (the last run of each, per arm)

After ruling L1 (the last change of a product file: `src/property_form.tcl` 09:07; of a suite:
09:08): my two suites on the four arms, the suites of issues 2078, 2153, 2154, 2155,
`test_prop_form_readonly`, `test_prop_form_name_scope_1789`, the quiz and the stamp fence on
both arms (`/home/analog/gbs15/R12/B/fam7.log`: 24 runs, 23 PASS, 1 that skips itself whole
without a display); `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
The rows of the table with a time before 09:09 are the repair pass's runs, before ruling L1's
one line in `slickprop::do_apply`; they were not run again. Red run of the 2165 suite on the
code before the round, after the last change of the suite: `RESULT: 29 FAILED (5 passed)`
(green there: S5, S6, S10, S15, UN1).

After the repair pass. Every line is `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice
-c 3 env -u DISPLAY AUDIT_DISPLAY=private AUDIT_SCREEN=<screen> tests/headless/run_suites.sh
[--nogui|--logdir] <suite>` from the copy's root (`/home/analog/gbs15/R12/B/arms.sh`,
`family4.sh`; the rulings' list, then the rest of the first pass's family and the five suites
the reader's grep added), on 2026-12-11, after the last change of a product file (`src/property_form.tcl`
08:39:16, `src/xschem.tcl` 08:39:16, `src/editprop.c` 08:39:16 and the build, `src/startup_quiz_bank.tcl`
08:46:44) and of a row of a suite (08:44; the two suites' header comments changed at 09:04, and
both ran again on the four arms after that: `own4.log`). A cell is the verdict, the suite's own check count where it
prints one, the number of `skip:` lines, and the time the run ended. The logs:
`/home/analog/gbs15/R12/B/fam4.log`, `fam5.log` and `fam6.log` (71 runs: 66 PASS, 5 that skip
themselves whole without a display, nothing else), and one `.out` per run. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`.

| suite | `--nogui` | display | `--logdir` | display at 1366x768 |
|---|---|---|---|---|
| `test_form_stays_other_tab_2165` | PASS 0 (34 skip) 09:09:40 | PASS 34 09:09:37 | PASS 34 09:09:44 | PASS 34 09:09:49 |
| `test_second_door_form_up_2166` | PASS 1 (33 skip) 09:09:40 | PASS 33 09:09:39 | PASS 33 09:09:46 | PASS 33 09:09:51 |
| `test_key_mark_own_window_2078` | PASS 0 (30 skip) 09:11:04 | PASS 36 09:09:55 | PASS 36 08:53:02 | not run |
| `test_count_ceiling_2153` | PASS 49 (2 skip) 09:11:05 | PASS 53 09:09:56 | not run | not run |
| `test_count_correction_said_2154` | PASS 17 (3 skip) 09:11:06 | PASS 30 (1 skip) 09:10:00 | PASS 32 08:53:07 | not run |
| `test_form_frame_in_view_2155` | PASS 9 (1 skip) 09:11:06 | PASS 17 09:10:10 | not run | not run |
| `test_pin_rename_propagate` | PASS 08:50:43 | PASS 08:47:40 | not run | not run |
| `test_prop_form_readonly` | SKIP (itself: needs a display) 09:11:07 | PASS 7 09:10:11 | not run | not run |
| `test_prop_form_name_scope_1789` | PASS (1 skip) 09:11:08 | PASS 09:10:12 | not run | not run |
| `test_startup_quiz` | PASS 642 09:11:20 | PASS 727 09:10:53 | not run | not run |
| `test_issue_stamp` | PASS 102 09:11:30 | PASS 102 09:11:04 | not run | not run |
| `test_home_isolation` | PASS 123 08:52:00 | PASS 123 08:49:25 | not run | not run |
| `test_registered_banner_1626` | PASS 10 08:52:42 | PASS 10 08:50:08 | not run | not run |
| `test_no_untitled_litter` | PASS 21 (1 skip) 08:52:52 | PASS 21 (1 skip) 08:50:21 | not run | not run |
| `test_op_annot` | PASS 486 (5 skip) 08:52:58 | PASS 493 (1 skip) 08:50:38 | not run | not run |
| `test_more_sentences_in_status_line_1988` | PASS (2 skip) 09:01:05 | PASS 09:00:44 | not run | not run |
| `test_dblclick_connected_grow` | PASS 144 (2 skip) 09:01:06 | PASS 186 (1 skip) 09:00:49 | not run | not run |
| `test_window_opens_inside_screen_1955` | PASS 18 (1 skip) 09:01:07 | PASS 36 09:00:54 | not run | not run |
| `test_sky130_res_series` | PASS 23 (1 skip) 09:01:08 | PASS 34 09:00:56 | not run | not run |
| `test_sky130_geometry_guards` | PASS (1 skip) 09:01:13 | PASS 09:01:04 | not run | not run |
| `test_selflog_grep_guard` | PASS 391 09:03:04 | PASS 391 09:02:31 | PASS 395 09:03:31 | not run |
| `test_selflog_output` | SKIP (itself: needs a display) 09:03:05 | PASS 90 09:02:33 | PASS 90 09:03:32 | not run |
| `test_shape_setprop_log` | SKIP (itself: needs a display) 09:03:06 | PASS 09:02:34 | PASS 09:03:33 | not run |
| `test_editprop_preserve` | SKIP (itself: needs a display) 09:03:06 | PASS editprop_preserve 09:02:35 | not run | not run |
| `test_edit_vi_prop_readonly` | PASS (3 skip) 09:03:07 | PASS 09:02:36 | not run | not run |
| `test_perform_action_change_elem_order` | PASS 09:03:08 | PASS 09:02:38 | not run | not run |
| `test_device_limits` | PASS 31 (1 skip) 09:03:09 | PASS 43 09:02:40 | not run | not run |
| `test_ase_saved_results_1705` | PASS 79 09:03:11 | PASS 92 09:02:42 | not run | not run |
| `test_ase_simchoice_1395` | PASS 31 09:03:17 | PASS 31 09:02:48 | not run | not run |
| `test_fluid_capture_1817` | PASS (1 skip) 09:03:27 | PASS 09:03:00 | not run | not run |
| `test_prop_form_field_width_0170` | SKIP (itself: needs a display) 09:03:28 | PASS 12 09:03:01 | not run | not run |

The `skip:` lines of my two suites (COMMON point 75): without a display the suite of 2165
skips every row (each needs a form and tabs) and the suite of 2166 every row but `N2166-0`; on
the display and with `--logdir` neither prints one. No row of mine reads the session log, so
the `--logdir` arm runs the same rows as the display arm. The whole regression was not run
(the driver's).

Red runs on the code before the round (the binary and the share directory of
`/home/analog/g11z`, through this copy's `tests/headless/gated_xschem.sh`), after the last
change of the suites: `red_2165_display.log` `RESULT: 29 FAILED (5 passed)` (green there: S5, S6,
S10, S15, UN1), `red_2166_display.log` `RESULT: 15 FAILED (18 passed)`.

## About my own runs

- The first run of the 2165 suite stood 400 s to its `timeout` (06:55 to 07:02): my click
  helper clicked the block's middle, which selects nothing (the middle is the pin's), and
  `q` with nothing selected opened the sheet's own form, which waited. Nothing was signalled;
  the run ended by itself. The helper now clicks off the middle and does not press `q` when
  the block is not selected. It left nothing in `/tmp` that I could find by name.
- The first cut of `slickprop::stays_elsewhere` tested `info procs ciw_echo` inside the
  namespace, which does not see the global proc: the Command window got no sentence. Rows S1
  to S4 and S7 saw it; repaired (`::ciw_echo` under `catch`).
- The first cut named the proc `form_waits_say`; `Edit Pin` does not wait, so it is
  `form_up_say` now.
- The first run of the probe `p/states.tcl` stood 200 s to its `timeout` (07:17 to 07:20):
  again a `q` pressed with nothing selected (a click helper of the probe), the sheet's own
  form waited. Its second run ended with signal 11: the probe had a proc named `menu`,
  which hid Tk's own `menu` command, and the build of a second WINDOW failed inside xschem
  (`tclvareval(): error executing build_widgets .x1: wrong # args`); no emergency save was
  written (`No emergency save: this window has no undo directory`). Renamed; run again. That
  a failed window build ends xschem is older and beside the item (a script must break `menu`
  to get there). The three scratch folders these runs left in
  `tests/headless/.scratch/` of this copy were removed; the folder is empty after the runs.
- The pin form's cure was built after the first whole family pass was green (`fam2.log`,
  `fen2.log`, 07:25 to 07:35), from 07:38 on; rows S13 and S14 were seen red on the code
  before the round at 07:40 and green in this copy at 07:40:44; every suite of the table
  above ran again after it (`fam3.log`).
- The two rehearsals of the pin form left an autosave file `tabA~.sch` in their scratch copy
  of the fixtures (`c3/fix.run`, in my folder), removed with the copy after the runs.
- The guard never made me wait (it printed no line). `kill`, `pkill`, `killall`: never run.
  No worktree made; `/home/analog/g11z` was only started, through this copy's launcher.
- In my folder: `c3/` is the look's probe set (`/home/analog/gbs15/R11/L/c3`: its `home0`,
  `fix0`, three scripts) pointed at this copy; `p/` the probes of this part; `red_*.log` the
  red runs; `fam3.*` the arm runs of the table above (`fam2.*`, `own2.*`, `fen2.*`, `own3.*`:
  the pass before the pin form's cure); `runs_table.md` the table.

### The repair pass (08:34:15 to the hand-back; limit 75 minutes; the guard made me wait 60 s twice)

- The guard waited 60 s before the build and 60 s before the second red run (`ok_to_run:
  waited 60 s`); no other wait.
- Two runs of the card rehearsal stood to their own `timeout` (150 s, then 60 s): I had hooked
  the probe into the throwaway HOME's `~/.xschem/xschemrc`, which that start does not read;
  xschem stood idle on the private display with no probe. Hooked through `~/.xschem/colors`
  (item A's way) it ran. A third run ended at once on the probe's own error (the tab was not
  switched by my generated click, see the cards). Nothing was signalled. The card's lines
  ran with HOME set to the throwaway (the generated start script refuses any other HOME), so
  `~/r12try_b` was made inside it and removed with it; `/home/analog/r12try_b` does not exist.
- My probe procs carry a prefix (`cw_`, `c_`, `t_`); none is named `menu`. Every box was
  answered (the stand-in for `tk_messageBox` in the suites, a watcher in the card probe,
  which pressed `No` at the question of File > Quit).
- In my folder, new: `cards/` (the as-typed runner, the probe, `logs/`), `family4.sh`,
  `fam4.*`, `fam5.*`, `fam6.*`, `r1.*`, `make3.log`, the two `red_*_display.log` made anew.

### The pass of ruling L1 (09:06:29 to 09:13; limit 30 minutes; no wait at the guard)

- Built first, then seen: the rows DN3 to DN5 green on this copy, the suite red on the code
  before the round (`29 FAILED (5 passed)`), two break runs (`p/break_gd.tcl`: one guard
  taken out of `slickprop::refind` each; `p/break_gd_sym.out`, `p/break_gd_prop.out`): the
  guard's own row alone red. Guard 1 has no break run: its row's state (no instance of the
  name) leaves nothing to compare.
- No run stood; every box was answered by the suite's stand-in. `tests/headless/.scratch` is
  empty after the runs. In my folder, new: `r2.*`, `fam7.*`, `family7.sh`, `p/break_gd*`.
- The ruling names `test_form_answers_in_its_own_tab` for issue 2078: there is no suite of
  that name; I ran `test_key_mark_own_window_2078`, the one suite of issue 2078 (its rows
  F20 and F21 drive the form answered with another tab in front).

## What the driver must decide

1. `Edit with editor` with another form than a text's up is not stopped and was not driven,
   and the `bad window path name ".tabs.mm"` of a generated click with no motion: ruling L2
   gives both to the closing reader.
2. Cards for the page: B1-1, B1-2, B1-4, B1-3 (narrowed), B1-7 (the sheet rule), B1-8
   (`refind` under three guards) CONFIRM; B1-5, B1-6, B1-9, B1-10, B1-11 OPEN.
3. Ruling L1 left out: two instances with ONE name (guard 1's other half) were not made (the
   row drives "no instance of the name"); an undo that makes the devices anew (the undo kept
   on disk) was not driven; only the device the form shows is found again, not the others of
   a selection made before the way down.

## The driver's last pass (after the closing read, 11 December, about 09:47 to 09:53)

The closing read (`/home/analog/gbs15/driver/verify12_Bc.md`) found the repair pass holding at
every door it drove, and two HIGH faults made by the short pass (`slickprop::refind`, ruling
L1). The driver repaired both itself, in `src/property_form.tcl`:

- **F2 (the typed value written into another cell's device of the same name).**
  `slickprop::do_apply` stopped for `tab`, `level` and `closed` and went on for `file`, so
  `slickprop::refind` looked for the name on whatever file was in front. Now `file` is refused
  like `level` (the sentence with `sheet`, nothing written, the form stays), and
  `slickprop::stays_elsewhere` keeps the form at a click there too (no question). By a hand:
  the way up and then down into another cell. Rows FL1, FL2.
- **F1 (`Apply to` on `All Selected`: `OK` closed the form over what was typed, nothing
  written, nothing said).** `slickprop::refind` is not tried with that setting: the box as
  before the short pass, the form stays with what was typed. Row GD4.
- Rows GD4, FL1, FL2 were seen red (3 FAILED, 34 passed) with `src/property_form.tcl` of the
  copy as the short pass left it, and green (37 checks) with the change.
- Papers: issue 2165's Limits (the device is known by name, symbol and text only; Prev and
  Next after the way up move the counter and not the fields; another file is another sheet);
  card B1-8; the first step of each look card (the Library Manager lies over the tabs in the
  start as saved).
- Left as Limits, not built: the closing read's F3 (Prev and Next after the way up) and F4
  (two devices that changed names).
- New cards: **B1-12, OPEN** (older, the closing read's F10): Ctrl-w on an EDITED tab while
  the instance's form is up does nothing and says nothing. Options: `build` (recommended, a
  later batch: the close asks as ever) | `leave`. **B1-13, OPEN** (older): `Edit with editor`
  with the sheet's own property form up starts the editor beside the form, before and now
  alike. Options: `leave` (recommended) | `stop`.
- For the join: `slickprop::do_apply` (the two arms `level` and `file` of its first switch),
  `slickprop::stays_elsewhere` (one condition), `slickprop::refind` (its first line). Item D's
  `newwin_form_typed` reads `::slickprop::nav(win)`: at the join it asks
  `slickprop::home_away`, and D's sentence one level down must not name `OK` (the closing
  read's F7).
