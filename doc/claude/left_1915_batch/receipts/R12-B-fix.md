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


# Part 2 (issue 2167; the two cards of issue 2154, Open 1 and 4), builder's receipt

Item B, part 2, of the twelfth round. Copy `/home/analog/g12b`, with part 1 committed in it
(`664f45141`); everything `git status --short` shows there is part 2's. The code before part 2
is that commit: its `src/property_form.tcl` (`git show HEAD:src/property_form.tcl`) stands in a
share directory of its own beside links to the copy's other files
(`/home/analog/gbs15/R12/B/p2/before_src`, started with `XSCHEM_SHAREDIR=` through this copy's
launcher; the log's first lines name the directory). Probes and logs:
`/home/analog/gbs15/R12/B/p2/`. Started 10:19:18 (MST, 2026-12-11, by `date`), limit 100
minutes. Issue number 2167 is used. Nothing is committed. Tcl only: no C file changed, no build.

**Procs changed or added, by full name**

- added, `src/property_form.tcl`: `slickprop::limits_line`, `slickprop::limits_line_check`,
  `slickprop::limits_line_less`; new variables `slickprop::limline` ({text {token value}
  height-given}) and `devlim::said` (the short form `devlim::say` gave the status line last).
- changed, `src/property_form.tcl`: `devlim::corrections` (two places: a count's and a finger
  count's fix carries the short form whatever its kind; a size's fix carries one),
  `devlim::say` (one statement: it notes `::devlim::said`), the `namespace eval devlim` block
  (one variable), `slickprop::limits_check` (the body of its loop and one line after it),
  `slickprop::apply_now` (two lines), `slickprop::ok` and `slickprop::cancel` (one line each:
  the geometry kept for the next form), `slickprop::build_fields` (one line at its head).
- not touched: every proc of part 1 (`slickprop::sheet_mark`, `slickprop::home_away`,
  `slickprop::stays_elsewhere`, `slickprop::refused_say`, `slickprop::closed_say`,
  `slickprop::refind`, `slickprop::do_apply`, `slickprop::load_pos`,
  `slickprop::maybe_apply_then`, `schpin::edit_form`, `schpin::apply`, `form_up_say`,
  `edit_property()`), item C's (`slickprop::log_apply`, `apply_symbol_prop()`), and
  `slickprop::edit_form`, `slickprop::min_size`, `place_inside_screen`, `geom_inside_screen`,
  `screen_frame`, `screen_room`, `xschem::field_say`, `devlim::clamp_edit`,
  `devlim::not_taken`, `devlim::judge` (read, called, not changed). Part 1's two suites are
  not changed.

## Cards

- `the-property-form-opened-by-q-can-lie-over-the-status-line-that-carries-its-sentence` ->
  `repair`: **built**, issue 2167. "Today" measured first: on the code before, rows F1 to F5
  and F7 to F11 are red (the form has no line); in the user's start the status line is at
  y=1099 on a screen 768 and 1080 high, so the sentence is not on the screen at all there
  (more than the card says: it names the form lying over the line).
- `a-correction-of-the-limits-is-said-in-the-status-line-for-a-count-only-and-not-in-the-form`
  -> `both`: **built**, issue 2167. "Today" measured first: on the code before, a length typed
  below its minimum leaves the status line as it was (rows Z2 to Z5 red).

Cards for the page (issue 2167's Open, the same numbers):

- **B2-1, CONFIRM: where the ONE line stands.** Under the fields, above `Prev` and `Next`; the
  sentence names the field and the field carries the orange dot. The other way: in the row of
  the field itself, inside the area that scrolls (the fields under it move, the line can be
  scrolled out of view, and `slickprop::build_fields` would have to keep a free row per
  field).
- **B2-2, CONFIRM: the form grows by the line; a form that would pass the screen is moved up
  by issue 2155's rule.** Measured in the user's start at both screen sizes: `q` on R6 low in
  the window, the form 539x555 with `OK` 9 pixels above the screen's edge; with the line (45
  pixels) the form is 539x600 and stands 98 pixels higher, `OK` 62 pixels above the edge (the
  rule keeps room under a form that had to move). The other way: the form never changes size
  or place and the line takes its room from the field area (built only for a form that
  cannot grow on the screen).
- **B2-3, CONFIRM: how long the line stands.** Until the form shows its fields anew (`Prev`,
  `Next`, a click on another device, `Apply`, another cell), the field it is about is left
  with another value, or the form closes. The other ways: gone after some seconds; standing
  until the form closes.
- **B2-4, CONFIRM: after `Apply` the line says what `Apply` corrected** (no `In the form:`:
  the sheet's value is set), and the one line holds the correction said last, as the status
  line does. The other way: a line per correction of one press.
- **B2-5, CONFIRM: the words for a size**, in the count's shape: `L set to 0.5 on R6: L=0.1
  is below the minimum 0.5`; two values of one rule in one sentence (`nf set to 10, w set to
  10u on M1: nf=20 is more fingers than fit: ...`); a finger count that is not whole is said
  too (`m set to 3 on R9: m=2.5 must be a whole number >= 1`). The card says "every
  correction"; the typed command says a size in the status line as it says a count.
- **B2-6, OPEN (not built): `OK` (or Return) with the keyboard still in the field.** The form
  closes; the corrected value is said in the status line and the Command window only, which
  on the user's screen are under the screen's edge and under the schematic window. It is the
  one road left where a value changes with nothing said in view. Options: `stay` (the form
  stays up once with the line when `OK` itself corrected a value; a second `OK` closes it;
  recommended) | `leave`. It changes what `OK` does, so it is the user's.
- **B2-7, OPEN (not built): the question at a click on another device** (`Apply your changes
  to ... before switching?`, `Yes`): what that apply corrects is said in the status line and
  the Command window; the form then shows the other device and has no line. Options: `say` |
  `leave` (recommended).

**The cards after the repair pass and the last pass** (rulings12_B4 and rulings12_B4c; they
replace the list above; the driver files them):

- **B2-1 CONFIRM** where the line stands: under the fields, above `Prev` and `Next`.
- **B2-2 CONFIRM** the form grows DOWN by the line, its corner where it is; past the
  screen's lower edge it goes up by exactly the missing pixels; never sideways, never wider;
  a form the screen cannot hold gives the room from its field area. A form the user put
  past the LOWER edge comes up whole at the first line (the buttons in view win); past a
  side or the upper edge it stays.
- **B2-3 CONFIRM** how long the line stands; a press of `Apply` that wrote nothing leaves it.
- **B2-4 CONFIRM** several corrections at one press: the device shown first, the typed field
  first; two sentences in the line and `and <n> more: see the Command window`; the status
  line the first and ` (+<n> more)`.
- **B2-5 CONFIRM** the words for a size.
- **B2-6 CONFIRM** (built: `stay`): every `OK` or Return that corrects keeps the form up with
  the corrected value and the line; an `OK` with nothing to correct closes. A double click
  on `OK`, or Return twice, is two `OK`s: the sentence is then in the Command window and the
  status line only.
- **B2-7 OPEN** (not built): the question at a click on another device; `say` | `leave`
  (recommended).
- **B2-8 OPEN** (older, not built): a size typed as `1/4`, `0.1u`, `100n` or `abc` is written
  unjudged and nothing is said; `judge` | `leave` (recommended).
- **B2-9 OPEN** (older, not built): `Apply to` = `All Selected` over devices of two cells
  writes only the shown cell's and says nothing of the rest; `build` (recommended, second
  batch) | `leave`.
- **B2-10 OPEN** (older, not built): `Apply to` = `All Selected`, then a click on the empty
  sheet, then `OK`: nothing is written, the form closes and the typed value is dropped with
  no word; `stay and say` (recommended, second batch, with B2-9) | `leave`.
- On the round's "small things left" card: the 4 pixels under openbox (the frame's lower
  border is 5, counted as 1); recommendation `leave`.

### Look card (typed from its first line in a fresh start, at 1366x768 and at 1920x1080)

Rehearsed as typed off screen under openbox in a throwaway HOME (a copy of the prepared
settings copy `/home/analog/gbs15/R12/B/c3/home0`), by `p2/cards/typed.sh` (part 1's runner
pointed at `p2/cards/`): the card's terminal lines run as they stand, the probe
`p2/cards/card2167.tcl` presses the steps; what each step shows is copied from the logs
`p2/cards/logs/card_2167_1366.txt` and `card_2167_1920.txt`.

The start, in a terminal, from the tree's root:

    rm -rf ~/r12try_b && mkdir -p ~/r12try_b && cp -r sky130A ~/r12try_b/
    ln -s "$PWD/src" ~/r12try_b/src && ln -s "$PWD/xschem_libs_newsym" ~/r12try_b/xschem_libs_newsym
    cd ~/r12try_b && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_res/schematic/test_res.sch --norecent

It shows: the schematic window with `test_res.sch`, the Command window (its title begins
`xschem CIW`), the `Library Manager` and the `Tip of the day`. The schematic window comes up
at its saved size; on a screen lower than that window its status line is under the screen's
edge (measured: at y=1099 on a screen 768 and 1080 high), which is why every sentence below
is read IN THE FORM.

**LOOK L-B4 (issue 2167, the limits' sentence in the form).**
1. In the `Tip of the day` window click `Close`. Drag the `Library Manager` aside by its
   title bar (in the start as saved it lies over the left part of the schematic window).
2. Click on the resistor `R6` (third row of resistors from the top, second from the left)
   and press `q` with the pointer on it: the form `Edit Properties` comes up by the pointer,
   its heading `R6  —  sky130_fd_pr/res_high_po_0p35`.
3. Double-click the field `ns`, type `5000`, press Tab. Expect: the field shows `1000` and an
   orange dot; under the fields, above `Prev` and `Next`, the form says `In the form: ns set
   to 1000 on R6: ns=5000 must be a whole number from 1 to 1000`; the form is taller by that
   line and, where it stood low on the screen, has moved up: `OK`, `Apply` and `Cancel` are
   whole on the screen.
4. Double-click the field `L`, type `0.1`, press Tab. Expect: `L` shows `0.5`; the line now
   reads `In the form: L set to 0.5 on R6: L=0.1 is below the minimum 0.5`.
5. Click `Apply`. Expect: the form stays, the line is gone, and `ns` and `L` show `1000` and
   `0.5` without the orange dot (they are on the sheet now).
6. Double-click `ns`, type `3`, click `Apply` (no line: 3 is taken). Double-click `ns`, type
   `7000`, and click `Apply` without leaving the field. Expect: the form stays, `ns` shows
   `1000`, and the line reads `ns set to 1000 on R6: ns=7000 must be a whole number from 1 to
   1000` (no `In the form:`: the sheet's count is set).
7. Click `Cancel`: the form closes. File > `Quit Xschem`: it asks `Schematic "test_res.sch"
   has unsaved changes. Save changes before quitting?` (`Yes`, `Cancel`, `No`): click `No`.
   Then `rm -rf ~/r12try_b` in the terminal.

How far "as typed" went: the terminal lines ran as they stand; the click on R6 and the key
`q` were generated with a place and a time; a field was clicked once (press and release in
the field, the keyboard read back there), its text replaced by the probe, and Tab sent as a
key to that field; `Apply` and `Cancel` were pressed by their own command; the Library
Manager was moved aside by the probe (`wm geometry`), not dragged. Not typed by a hand, and
not on the user's Windows X server. The Command window was up in that start and got the
warnings (`warning: R6 (res_high_po_0p35): ns=5000 must be a whole number from 1 to 1000; ns
set to 1000`; `warning: R6 (res_high_po_0p35): L=0.1 is below the minimum 0.5; L set to
0.5`).

**An older look card this change touches** (COMMON point 90): `look-W1 a count typed too
large is held to 1000 and the status line says so` (item W of the eleventh round; receipt
`R11-W-fix.md`, the rehearsal's card 2 with its hint for finding F1). Its steps still hold as
written (the status line reads the same sentences). What is new at its steps (2) and (3):
the form says the same sentence under its fields, grows by that line and may move up; the
hint "drag the form aside to read the status line" is no longer needed. New text for its
step (2): "Double-click the `ns` field, type `5000`, press Tab: the field shows `1000`, and
under the fields the form says `In the form: ns set to 1000 on R6: ns=5000 must be a whole
number from 1 to 1000` (the schematic window's status line reads the same where it is in
view)." Its step (1) says R6 is in the "second row, second from the left": by the bench's
file R6 stands in the THIRD row of resistors from the top (at 580,-490; the one in the second
row, at 580,-690, is R24, of the same kind), which is where the typed runs clicked; the
card's step (1) should say "third row" (finding F4). A grep of the tree (`drag the form aside`, `Command window alone` with a size) finds
no other paper that the change makes untrue; issue 2154's own Limits and Open 1 and 4 were
turned (below).

## What is built

### Every correction of the limits has the status line's short form

What the user saw and why: issue 2167. The cause by proc: `devlim::corrections` gave the
fourth element of a fix (the short form, what the value now is first) to a rule of the kind
`count` only; `devlim::say` hands the short form to `xschem::field_say`, so a size and a
finger count reached the Command window alone.

What changed: in `devlim::corrections` the fix of a count or a finger count always carries
`"$tok set to $v on $inst: $must"`, and the fix of a size carries `"[join $said {, }] on
$inst: $what"` (the values the rule set, then the rule's own words); a second token set by
the same rule keeps an empty sentence and an empty short form. `devlim::say` is as it was but
for noting what it gave the status line last in `devlim::said`. The words of a count's line
are the ones the user was shown (issue 2154, Open 3); a size's are in the same shape. Without
a display `devlim::say` writes the whole sentence on the standard error once, as built, and
`xschem get statusmsg` holds the short form (row Z5).

### One line in the property form

`slickprop::limits_line <text> ?{token value}?` puts ONE label (`.dialog.flim`) under the
field area and above the row of `Prev` and `Next`, or takes it down for an empty text. It is
called from three places, all in the form's own code:

- `slickprop::limits_check` (a field is left): the short form it gives `devlim::say`, with
  `In the form:` in front, goes into the line too (the one said last). When nothing is said
  at a leave, `slickprop::limits_line_check` takes a standing line down if the field it is
  about no longer holds the value the line names.
- `slickprop::apply_now` (the `Apply` button): it clears `devlim::said` before
  `slickprop::do_apply` and puts what stands there afterwards into the line (after
  `slickprop::load_pos` has shown the fields anew); nothing corrected: no line.
- `slickprop::build_fields` (the fields are shown anew): its first statement takes the line
  down.

The geometry, in `slickprop::limits_line`: the label's height is known before it is shown;
the form's new size is set by `wm geometry` BEFORE the label is packed (a form whose size Tk
still follows would otherwise grow by itself at the next idle moment, and on a real 768-high
screen the window manager then moved it by its own rule: measured, the form ended 5 pixels
above the edge; with the size set first it ends 58 above, by the product's rule). The new
place is asked of `geom_inside_screen` with the tolerance of the form's opening
(`screen_tolerance` for a place the session kept, 0 else). Where the grown form could not be
held inside (`screen_room` less `screen_frame`'s margins), it keeps its height, the label
takes its room from the field area, and the field the line is about is scrolled into view.
`slickprop::min_size` is read again after the line comes and after it goes.
`slickprop::limits_line_less` takes the line's height out of the geometry `slickprop::ok` and
`slickprop::cancel` keep for the next form.

Without a display, and with no form up, the three procs return at once (row Z6).

## Rows, and how each was seen red

`tests/headless/test_limits_line_in_form_2167.tcl` (24 checks on a display, 25 with
`--logdir`, 6 without a display; registered in both lists). Red run on the code before part 2
(the share directory `p2/before_src`; log `p2/red_2167_display.log`, whose first lines read
`XSCHEM_SHAREDIR = /home/analog/gbs15/R12/B/p2/before_src` and `the form's line in this code:
0 proc(s)`): `RESULT: 22 FAILED (2 passed)`; without a display (`p2/red_2167_nogui.log`):
see "What I ran".

| row | what it reads | red on the code before |
|---|---|---|
| Z1 | the fix lists of `devlim::corrections`: a size, a finger count, a count, a rule that sets two values | a size's and a finger count's fix has three elements, no short form |
| Z2 | typed `xschem setprop instance RD2 L 0.1` (the PDK's own table): the value, the Command window, the status line, `u` | the status line is as it was |
| Z3 | a finger count that is not whole, typed | the same |
| Z4 | a size and a finger count in one whole-string edit, either rule last: the status line holds the one said last | the same |
| Z5 | stdout, stderr and the editor's record of the status line; without a display the sentence once on stderr | the record does not hold the short form (both arms) |
| Z6 | no form up: the three procs do nothing and raise nothing | the procs are not there |
| F1 | `q`, `5000` into ns, Tab: the field, the Command window, the status line, the form's line (its text, whole, under the fields, above Prev and Next), the form's height, the keyboard, the sheet | no line |
| F2 | a size typed into L and the field left: both places say the size's sentence | the field is corrected, the status line is not told, no line |
| F3 | the line stands while other fields are left; it goes, with its height, when its field is left with another value | no line. Break run (`p2/breaks.py stale`): F3 and G3 red |
| F4 | `Apply` with the keyboard still in the field: the form's line says what the status line says; a second `Apply` takes it down | no line. Break run (`apply`): F4, F8, F11 red |
| F5 | the line of a field that was left, then `Apply`: gone with the fields | no line |
| F6 | `OK` with the keyboard still in the field: the form closes, the two older places say it; the next form has no line | green before and now (the control for Limits' first entry) |
| F7 | the geometry `Cancel` keeps is the form's without the line; the next form opens at that height | the form is not taller with the line. Break run (`kept`): F7 alone red |
| F8 | two resistors, a line from `Apply`, then Next or Prev: the line is gone | no line |
| F9 | a read-only sheet | no line |
| F10 | another tab in front while the field is left: the line stands in the form | no line |
| F11 | `Apply to` on All Selected over two resistors: the one line holds what the status line holds | no line |
| G1 | a room of 1366x768, the pointer low: the line whole, the form taller by it, the smallest size larger by it, the five buttons whole, all inside the room | no line. Break run (`min`: the smallest size not read again): G1 alone red |
| G2 | with the line up, asked to be 150 high: stops at the smallest height that counts the line | red (the smallest height) |
| G3 | the line taken down: the height and the smallest size are back | green before (no line was ever there: a control); red in the break run `stale` |
| G4 | dragged to its smallest height first, then the line: the form grows by it | no line |
| G5 | the form 10 pixels above the room's lower edge, after the watch of issue 1955 has ended: it grows and is moved up, 48 pixels and more free under it | no line. Break run (`inside`: `geom_inside_screen` not asked): G5 alone red, the form ends at 803 of 768 |
| G6 | a form that cannot grow, its lowest limited field scrolled to the lower end of the field area: the form keeps height and place, the line takes its room from the field area, the field is still in view | no line. Break run (`see`: no scroll): G6 alone red |
| G7 | the form made 400 pixels wider by hand and narrow again: the sentence wraps to the width it has | red (the group stops: no line to read) |
| L1 | `--logdir`: the line up and down writes no live line into the session log | not run on the code before (the row's first reading is the line itself) |

The rows' first cut, corrected before the figures above: G5 and G6 were green with the
change taken out (G5: within 1.5 s of its opening the form is moved by issue 1955's own
watch, `place_inside_screen_grew`; G6: the field was in view without a scroll). G5 now waits
past the watch, G6 scrolls the field to the lower end of the view first; each is red in its
break run. Row F1's first expectation asked for a text field after `ns`; `ns` is the last
one, the keyboard goes to what follows it in the form.

Rows of issue 2154's suite turned, each with its reason in the suite
(`tests/headless/test_count_correction_said_2154.tcl`; they pinned what the two cards
replace): **K3** ("a size and a finger count: the status line is as it was" -> the status
line says each), **JN2** (a size's fix had three elements and the status line held the
count's short form whichever rule came last -> every fix has four, the status line holds the
one said last), **JN4** ("the form has gained no line", its smallest size as read when it was
built -> the form is taller by the line and its smallest size larger by it), **JN5** (stops at
the smallest height -> the smallest height counts the line). Seen red with the change before
they were turned (`p2/t1.log`: `4 FAILED (26 passed)`, exactly these four). (Corrected in the
repair pass: JN5 was red with the change only until its expectation was written anew; what it
reads is what it read, and it is green on the code before part 2. It is REWORDED, not turned:
three rows were turned here, K3, JN2 and JN4.)

## What changed that nobody asked for (measured against the code before part 2)

1. The form changes size, and sometimes place, when a correction is said: it grows by the
   line (45 pixels for two lines of text at the form's 539 pixels) and a form low on the
   screen is moved up by issue 2155's rule (card B2-2). Before: the form never moved after it
   was open.
2. Once a line was put up the form has a size of its own (as after a drag by hand): it no
   longer grows by itself when `Prev` or `Next` shows a device with more rows above the
   fields; the field area gives way, as in every later form of the session (issue 2167,
   Limits; by reading, and row JN6 of issue 2154's suite still holds the buttons there).
3. A size and a finger count the limits correct now write the status line's held line at
   every door: the form, the typed command, the whole-string form, a script (the record
   `xschem get statusmsg` without a display), and whatever else goes through the limits (the
   OP Analyzer's Apply: by reading, not driven). Before: a count only.
4. Every fix of `devlim::corrections` has four elements (a size's had three). The callers are
   three procs of one file (row JN1 of issue 2154's suite lists them); the cleanup utility
   reads the table itself, not these lists (`test_sky130_geometry_cleanup`, row GC8, green).
5. Nothing else: the check runs when it ran; the values stored, the Command window's words,
   the undo steps and the session log are as before (rows Z2 to Z4: `u`; L1: no live line);
   `OK` closes as before (F6); the geometry the session keeps for its next form is the form's
   without the line (F7); a form with no correction never has the label.

## States beside the item, and what each did

- Another tab in front while the field is left (row F10): the line stands in the form, the
  status line of the tab in front has it too (issue 2154's built behaviour).
- A read-only sheet (F9): the field is corrected and the line says it, under the fields; the
  red read-only line stays at the form's head.
- `Apply to` on All Selected, two devices (F11): each corrected, the Command window has two
  lines, the form's line holds what the status line holds.
- Two devices selected, `Next` / `Prev` (F8): the line goes with the fields.
- Without a display (rows Z, 6 checks): no form; the sentence once on stderr, the record of
  the status line holds the short form, the three new procs do nothing.
- The Command window closed and up: the display arm runs with it closed, `--logdir` and the
  card runs with it up; the form's line does not depend on it.
- The session log on (`--logdir`, L1): nothing is written for the line.
- A real screen of 1366x768 (the `d1366` arm) and a room of 1366x768 on the larger display
  (rows G): green on both. The first cut was red on the real small screen only (G5: the
  window manager lifted the form before the product's rule was asked); that is why the size
  is set before the label is packed.
- Dragged short before and after the line (G2, G4), a form that cannot grow (G6), the lower
  edge (G5), wider and narrow again (G7).
- In the user's form (their start line, a copy of their settings, the Tip of the day on, the
  Library Manager at its saved place, the schematic window at its saved size): the look
  card's runs at 1366x768 and 1920x1080 (`p2/cards/logs/card_2167_*.txt`): the status line is
  under the screen's edge at both; the form's line is whole on the screen with nothing over
  it; the five buttons are whole on the screen at every step.
- The tallest form of the library (a sky130 MOSFET, the bench `nfet_test_claude`), in the
  user's form: see "What I ran" (`p2/cards/logs/card_mos_*.txt`).
- A block one level down, windows in place of tabs, an ASE-L session window, a run under
  way, something in hand: not driven. The change adds no write, no load and no wait; the
  line is put up from the form's own check and its own `Apply`.
- An undo with the form up: not driven; by reading, nothing takes the line down at `u`
  (issue 2167, Limits).

## Findings

### F1 MEDIUM, older, on the card's road (card B2-6): `OK` with the keyboard still in the field corrects with nothing said in view on the user's screen

Row F6 (green on the code before and now): `5000` typed into `ns`, `OK` pressed without
leaving the field. The form closes, the count is 1000, and the sentence is in the status
line and the Command window. In the user's start both are out of view (the status line at
y=1099 on a screen 768 and 1080 high; the Command window under the schematic window). Part 2
cures the two roads on which the form stays (a field that is left; `Apply`); this one changes
what `OK` does, so it is a card and not built. Size of the cure `stay`: about six lines in
`slickprop::ok` (the form is kept up once when `devlim::said` is set after
`slickprop::do_apply`) and two rows.

### F2 LOW, made by part 2 (issue 2167's Limits; card B2-2): a form that stood low moves up by more than the line's height

Measured in the user's start (the look card's runs): 98 pixels up for a line of 45, because
issue 2155's rule keeps room under a form that HAS to move (the form had opened 5 pixels
above the screen's edge, where that rule leaves it). The buttons are whole before and after.
The other way (the form ends exactly at the edge) would put `OK` where a task bar lies.

### F3 LOW, made by part 2 (issue 2167's Limits): after a line the form no longer grows by itself at `Prev` / `Next`

By reading (a toplevel that got a size from `wm geometry` no longer follows its content;
`doc/claude/TEST_LESSONS.md`, section 3). Every form after the first of a session is already
in that state (it opens at the geometry the session kept), and row JN6 of issue 2154's suite
holds the buttons whole there.

### F4 LOW, older, a paper: the look card `look-W1` names the wrong row for R6

Its step (1) (receipt `R11-W-fix.md`) says "second row, second from the left". In
`sky130A/xschem_libs/sky130_tests_ase/test_res/schematic/test_res.sch` the rows of resistors
stand at y = -880, -690, -490, -300, -110; R6 is at 580,-490, the third; the resistor in the
second row at that x is R24, of the same kind (`res_high_po_0p35`), so the card's sentences
would read `R24` for a user who follows it. My card L-B4 says "third row" and its typed runs
clicked there (the form's heading reads `R6`). Not changed by me: the older card's text is on
the page, the driver's.

## Gaps I know of

- `doc/claude/TEST_LESSONS.md` was NOT read whole: its section 3 (Tk and event traps) whole;
  of the other sections only the headings. The suite is built on the helpers of issue 2154's
  suite (the focus read back with a bound, the stand-in for `screen_room`, a wait until the
  form keeps one geometry).
- The look card was typed from its start line by a probe, not by a hand (the card's section
  says how far "as typed" went); the user's Windows X server was not looked at; `:0` was not
  used (private Xvfb, openbox).
- Not driven, read only: another cell typed into Library / Cell / View with a line up (the
  fields are rebuilt by `slickprop::build_fields`, which takes the line down); the question
  at a click on another device with a correction at its `Yes` (card B2-7); `u` with the form
  up; the OP Analyzer's Apply; a block one level down; windows in place of tabs; the form
  closed by its corner with a line up (it runs `slickprop::cancel`, as the button does).
- The unregistered `tests/property_form/` checks: see "What I ran".
- No row for a correction of two fields at ONE leave in the form (the form's check corrects
  a field when it is left, so two at once need a value set without the keyboard); rows Z4
  and F11 hold "the one said last" for the typed command and for `Apply` over two devices.
- The time the line costs at a leave was not measured apart from the suite's own pace (it is
  one label and one `wm geometry`, whose wait for the new size is Tk's own).

## Decisions that are the user's

Cards B2-1 to B2-7 above (issue 2167, Open 1 to 7).

## COMMON point 76

Searched before the papers were written (after the first cut of the code: the search should
have come first; nothing had to be taken back): `tests/headless/owed.sh show` (read only) and
`/usr/bin/grep -rln` under `doc/claude/issues` for `device_limit_focus_scope`, `devlim`,
`limits_check`, `status line` crossed with the marks `THE RULING IS STILL THE USER'S` and
`leave ... for me`. Found: the open `rule` entry **`device_limit_focus_scope`** (filed in the
user's other tree, waiting 28 days): whether the form's check should also run when the whole
form loses the keyboard, and whether it should read every device of the `Apply to` scope.
**Nothing of it is built or changed**: the check runs exactly when and for what it ran; the
form's line is put up where the check already said its sentence, so a ruling there moves the
line with it. The entries `2154` (the cards this part builds, answered by the user's "for
all") and `2062` (raise or answer for a value that is not taken: not touched) are the only
others on the subject. Choices taken that no card and no ruling names: B2-1 to B2-5.

## Join

**`src/property_form.tcl` (item C, committed `663ea572a`: two hunks, both inside
`slickprop::do_apply`; batch 2's item T; no other item of the round changes the file, by
`git diff --stat` of every committed copy and `git status` of D, K, F, M)**
- No line of mine is in `slickprop::do_apply`, `slickprop::load_pos`,
  `slickprop::maybe_apply_then` or any other proc of part 1 or of C. A three-way merge takes
  C's hunks and mine without a shared line.
- `slickprop::build_fields`: ONE line after `set ew $::slickprop_entry_width`: `catch
  {slickprop::limits_line {}}`.
- `slickprop::limits_check`: the body of its `foreach fix` loop (the call of `devlim::say` is
  now inside a block that notes the line and its field) and one line after the loop; the new
  procs `slickprop::limits_line`, `slickprop::limits_line_check`, `slickprop::limits_line_less`
  with their comment follow it, before the comment of `slickprop::do_apply`.
- `slickprop::apply_now`: `set ::devlim::said {}` before the call of `slickprop::do_apply`,
  and `slickprop::limits_line $::devlim::said` as its last statement.
- `slickprop::ok`, `slickprop::cancel`: in each, `[wm geometry .dialog]` became
  `[slickprop::limits_line_less [wm geometry .dialog]]`. Check after a merge:
  `/usr/bin/grep -c 'limits_line_less \[wm geometry .dialog\]' src/property_form.tcl`
  answers 2.
- `devlim::corrections`, `devlim::say`, `namespace eval devlim`: as the list at the top says.
  The three texts the quiz question `propform-count-corrected-said` (issue 2154) quotes are
  kept character for character (`catch {xschem::field_say $short}`, `lappend fix "$tok set
  to $v on $inst: $must"`, `set short "In the form: $short"`).
- T (Prev and Next, the form's growth, a word typed as a count over several devices,
  1024x600): a change of T's that rebuilds the fields goes through
  `slickprop::build_fields`, which takes the line down; one that shows a device without it
  calls `slickprop::limits_line {}`. A change of T's to `slickprop::min_size` is read by the
  line (it calls that proc, it does not copy it). At 1024x600 the line was not driven.
- `slickprop::min_size` (issue 2155; batch 2's item T may change it) is READ by the line,
  when it comes and when it goes (the repair pass: through `slickprop::limits_min`, which
  keeps the smallest width as it was; see `### Join` of the repair pass below).
- D (`newwin_form_typed` reads `::slickprop::nav(win)`): not touched.
- The form's widget `.dialog.flim` is new; `form_up_say` (part 1) tells the instance's form
  by `.dialog.fnav`, which is as it was.

**Shared lists**
- `tests/run_regression.tcl`: `headless/test_limits_line_in_form_2167` in `hcases` and in
  `dcases`, each a line of its own after `"headless/test_second_door_form_up_2166"` and
  before `"headless/test_no_untitled_litter"]`.
- `src/startup_quiz_bank.tcl`: two questions after `propform-count-corrected-said`:
  `propform-limits-line-in-form` (howto, topic `{Property form}`: it held 4, now 5 of 6) and
  `limits-size-said-status-line` (a myth, false; topic `{Typed commands}`: it held 2, now 3).
  `info complete` of the bank says 1. Their proofs quote lines that are mine alone
  (`slickprop::limits_line $line $about`, `-after .dialog.fnav`, `slickprop::limits_line
  $::devlim::said`, `set short "[join $said {, }] on $inst: $what"`) and one line of the
  PDK's table (`res_high_po*,res_xhigh_po*  L  range  0.5`).
- `tests/headless/test_count_correction_said_2154.tcl` (issue 2154's suite, item W of the
  eleventh round): rows K3, JN2, JN4, JN5 and three comments turned, as the rows' section
  says. `doc/claude/issues/2154-*.md`: its Limits (two entries) and Open 1 and 4 say what
  issue 2167 built; its stamp reads `open=2`.
- The page: the older look card `look-W1` (the eleventh round's item W) gets the new step
  text given under the look card above.

## Files changed (`git status --short` in the copy; part 1 is committed)

```
 M doc/claude/issues/2154-a-count-the-limits-correct-is-said-in-the-status-line-too.md
 M doc/claude/left_1915_batch/receipts/R12-B-fix.md
 M src/property_form.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_count_correction_said_2154.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2167-the-limits-sentence-stands-in-the-property-form-too.md
?? tests/headless/test_limits_line_in_form_2167.tcl
```

## What I ran, one suite at a time behind the guard (the last run of each, per arm)

Every start: `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui|--logdir] <suite>` from the copy's
root (`p2/arms.sh`; the arm `d1366` adds `AUDIT_SCREEN=1366x768x24`), or `timeout 400
tests/headless/gated_xschem.sh ... --script <probe>` for the red, break and card runs. Logs:
`p2/fin1.log` and `p2/fin1.<arm>.<suite>.out` (10:52 to 11:03), `p2/fin2.*` (the two display
runs repeated, 11:03 to 11:04). The last change of the product (`src/property_form.tcl`) was
at 10:41:48, of issue 2154's suite at 10:36:16, of the lists at 10:33:51: every run of the
table is later. My own suite's last change was at 10:53:12 and the bank's at 10:57:50; the
cells of those two suites are later than that (see "About my own runs").

| suite | `--nogui` | display | `--logdir` | display at 1366x768 |
|---|---|---|---|---|
| `test_limits_line_in_form_2167` | PASS 6 (2 skip) 10:53:21 | PASS 24 (1 skip) 11:03:55 | PASS 25 10:53:48 | PASS 24 (1 skip) 10:54:39 |
| `test_count_correction_said_2154` | PASS 17 (3 skip) 10:53:22 | PASS 30 (1 skip) 10:52:56 | PASS 32 10:53:53 | PASS 30 (1 skip) 10:54:44 |
| `test_form_frame_in_view_2155` | PASS 9 (1 skip) 10:53:23 | PASS 17 10:53:06 | PASS 17 10:54:03 | PASS 17 10:54:54 |
| `test_count_ceiling_2153` | PASS 49 (2 skip) 10:53:24 | PASS 53 10:53:07 | PASS 53 10:54:05 | PASS 53 10:54:56 |
| `test_key_mark_own_window_2078` | PASS 0 (30 skip) 10:53:25 | PASS 36 10:53:12 | PASS 36 10:54:11 | PASS 36 10:55:01 |
| `test_form_stays_other_tab_2165` | PASS 0 (37 skip) 10:53:26 | PASS 37 10:53:17 | PASS 37 10:54:16 | PASS 37 10:55:05 |
| `test_second_door_form_up_2166` | PASS 1 (33 skip) 10:53:27 | PASS 33 10:53:20 | PASS 33 10:54:19 | PASS 33 10:55:08 |
| `test_device_limits` | PASS 31 (1 skip) 10:59:37 | PASS 43 10:55:10 | not run | not run |
| `test_sky130_geometry_cleanup` | PASS 10:59:47 | PASS 10:55:18 | not run | not run |
| `test_sky130_geometry_guards` | PASS (1 skip) 10:59:54 | PASS 10:55:28 | not run | not run |
| `test_sky130_res_series` | PASS 23 (1 skip) 10:59:55 | PASS 34 10:55:31 | not run | not run |
| `test_sky130_multiplier_shown_1943` | PASS 21 (1 skip) 10:59:56 | PASS 29 10:55:44 | not run | not run |
| `test_setprop_not_taken_said_2062` | PASS 25 (1 skip) 10:59:57 | PASS 26 (1 skip) 10:55:45 | not run | not run |
| `test_prop_form_readonly` | not run | PASS 7 10:55:47 | not run | not run |
| `test_prop_form_name_scope_1789` | PASS (1 skip) 10:59:59 | PASS 10:55:48 | not run | not run |
| `test_prop_form_field_width_0170` | not run | PASS 12 10:55:49 | not run | not run |
| `test_more_sentences_in_status_line_1988` | PASS (2 skip) 11:00:01 | PASS 10:55:51 | not run | not run |
| `test_notice_in_log_and_status_field_1970` | PASS 3 (3 skip) 11:00:02 | PASS 11 10:55:53 | not run | not run |
| `test_window_opens_inside_screen_1955` | PASS 18 (1 skip) 11:00:03 | PASS 36 10:55:58 | not run | not run |
| `test_startup_quiz` | PASS 644 11:00:17 | PASS 729 11:04:37 | not run | not run |
| `test_issue_stamp` | PASS 102 11:00:29 | PASS 102 10:56:50 | not run | not run |
| `test_home_isolation` | PASS 123 11:01:24 | PASS 123 10:57:51 | not run | not run |
| `test_registered_banner_1626` | PASS 10 11:02:16 | PASS 10 10:58:39 | not run | not run |
| `test_ase_saved_results_1705` | PASS 79 11:02:18 | PASS 92 10:58:41 | not run | not run |
| `test_ase_simchoice_1395` | PASS 31 11:02:23 | PASS 31 10:58:47 | not run | not run |
| `test_fluid_capture_1817` | PASS (1 skip) 11:02:33 | PASS 10:58:58 | not run | not run |
| `test_selflog_grep_guard` | PASS 391 11:02:36 | PASS 391 10:59:01 | PASS 395 11:03:01 | not run |
| `test_selflog_output` | not run | PASS 90 10:59:03 | PASS 90 11:03:02 | not run |
| `test_editprop_preserve` | not run | PASS 10:59:03 | not run | not run |
| `test_add_wire_label` | PASS 234 11:02:38 | PASS 223 10:59:05 | not run | not run |
| `test_cadence_q_scope` | not run | PASS 29 10:59:06 | not run | not run |
| `test_isources` | PASS 9 11:02:40 | PASS 14 10:59:08 | not run | not run |
| `test_vpulse` | PASS 6 11:02:41 | PASS 11 10:59:09 | not run | not run |
| `test_vpwl` | PASS 13 11:02:42 | PASS 21 10:59:09 | not run | not run |
| `test_pin_rename_propagate` | PASS 11:02:43 | PASS 10:59:11 | not run | not run |
| `test_op_annot` | PASS 486 (5 skip) 11:02:49 | PASS 493 (1 skip) 10:59:28 | not run | not run |
| `test_no_untitled_litter` | PASS 21 (1 skip) 11:02:58 | PASS 21 (1 skip) 10:59:36 | not run | not run |

- The cells `not run` in the column `--nogui` are five suites that skip themselves whole
  without a display (`SKIP | <suite> run 1/1 (self-skipped — nothing ran: RESULT: SKIP (needs
  Tk/X ...))`): `test_prop_form_readonly`, `test_prop_form_field_width_0170`,
  `test_selflog_output`, `test_editprop_preserve`, `test_cadence_q_scope`. The fences ran on
  the display and without one; only the family and the two session-log suites ran with
  `--logdir` and only the family at 1366x768.
- The skip lines of my suite: without a display `skip: F1 F2 F3 F4 F5 F6 F7 F8 F9 F10 F11 G1
  G2 G3 G4 G5 G6 G7 the property form is a Tk dialog: the display arm runs them` and `skip: L1
  the session log is read with --logdir, on the display arm`; on the display the second one
  alone; with `--logdir` none. Part 1's suites without a display: `test_form_stays_other_tab_2165`
  0 checks and 37 skips (it is registered for the display arm alone), `test_second_door_form_up_2166`
  1 check and 33 skips, `test_key_mark_own_window_2078` 0 checks and 30 skips, as before part 2.
- Part 1's two suites and issue 2078's, 2153's and 2155's are unchanged and green with the
  figures they had (37, 33, 36, 53, 17 on a display). Issue 2154's is green with four rows
  turned (30 on a display, 17 without, 32 with `--logdir`).

**The red runs on the code before part 2** (`XSCHEM_SHAREDIR=p2/before_src`, the suite as it
stands at the hand-back): on a display, 11:09:13, `p2/red_2167_display_final.log`: `RESULT: 22
FAILED (2 passed)` (green there: F6 and G3, the two controls; the first red run, 10:35, with
the rows' first cut, said the same count); without a display, 11:04:37,
`p2/red_2167_nogui.log`: `RESULT: 6 FAILED (0 passed)`.

**The break runs** (`p2/breaks.py <name>`: a share directory with ONE thing of the change
taken out, the suite on a display; 10:47 to 10:50, `p2/break_<name>.out`): `kept` (`OK` and
`Cancel` keep the geometry with the line's height in it) F7 red; `min` (the smallest size is
not read again when the line comes) G1 red; `stale` (a line is never taken down by a field
left with another value) F3 and G3 red; `apply` (`Apply` does not put its correction into the
form's line) F4, F8, F11 red; `inside` (the screen's rule is not asked for the grown form) G5
red; `see` (the field the line is about is not scrolled into view) G6 red; `none` (the copy
as it is, through the same kind of share directory) `RESULT: ALL PASS (24 checks)`. In each
the rows named are the only red ones.

**Issue 2154's suite with the change, before its rows were turned** (10:29, `p2/t1.log`):
`4 FAILED (26 passed)`: K3, JN2, JN4, JN5.

**The look card as typed** (10:44 and 10:45, after the product's last change;
`p2/cards/logs/card_2167_1366.txt`, `card_2167_1920.txt`): every step showed what the card
says, at both sizes alike: the status line at y=1099 (under the screen's edge); the form
539x555, `OK` 9 pixels above the edge; after `5000` and Tab 539x600, 98 pixels higher, `OK`,
`Apply`, `Cancel` 62 pixels above the edge, the line whole on the screen with nothing over
it; `L` 539x581 with its own sentence; `Apply`: no line, no dots; `3` and `Apply`: no line;
`7000` and `Apply`: the line without `In the form:`; `Cancel`; the question at Quit, `No`.
After each run `git status --short sky130A` in the copy is empty and the try folder holds no
autosave.

**The tallest form, in the user's form** (11:04:58 and 11:05:14; the same start line with the
bench `nfet_test_claude`, the device `M1`, `q`; `p2/cards/logs/card_mos_1366.txt`,
`card_mos_1920.txt`):
- at 1366x768 the form is 539x731 and stands from y=32, `OK` 9 pixels above the edge: it
  cannot grow. `0.1` into `W`, Tab: the form keeps size and place, the field area goes from
  460 to 415 pixels, the line `In the form: W set to 0.42 on M1: W=0.1 is below the minimum
  0.42` is whole on the screen, `W` is in view, the five buttons are whole. `0.01` into `L`:
  `In the form: L set to 0.15 on M1: L=0.01 is below the minimum 0.15`, `L` in view.
  `Cancel`: `W` on the sheet is 1, the geometry kept is `539x731+645+12`, the next form is
  539x731 with no line.
- at 1920x1080 the same form stands low (from y=344, `OK` 9 pixels above the edge): with the
  line it is 539x776 and stands 98 pixels higher, the field area keeps its 460 pixels, `OK`
  62 pixels above the edge; the geometry kept is the form's without the line
  (`539x731+1199+226`).

**The property form's own checks, not registered** (`tests/property_form/wrap.tcl`, on a
private display, 11:04:43; its result file copied to `p2/pf_part2.log`): 287 PASS, 1 FAIL
(`PF9a tested a meaningful number of real instances (> 50)`), the same rows as part 1's run
(`diff` of the two lists of PASS and FAIL lines: no difference; `PF9a` was red before part 1).

**Papers**: `tclsh tests/headless/issue_stamp.tcl` after the last change of the two issue
files: `ISSUE-STAMP: ok (0 problems)`; `test_issue_stamp` 102 on both arms. `info complete`
of `src/property_form.tcl`, of the bank and of the suite: 1. The two lists: the new suite is
the line before `"headless/test_no_untitled_litter"]` in each (`/usr/bin/grep -n
test_limits_line_in_form_2167 tests/run_regression.tcl`: two lines); `test_registered_banner_1626`
and `test_home_isolation` green on both arms. The whole regression was not run (the
driver's).

## About my own runs

- Clock (`date`, and the logs' own times): started 10:19:18; the first run with the change
  10:29 (`p2/t1.log`); the first red run 10:35; the first family run ended 10:39; the
  product's last change 10:41:48; the cards 10:44 and 10:45; the break runs 10:47 to 10:50;
  the final run 10:52 to 11:03; the repeats and the tall form to 11:05; the red run with the
  finished suite 11:09; the papers after; this receipt joined and read again by 11:12:25 (53
  minutes of the 100, the guard's wait inside them). Limit: 11:59:18, plus the guard's wait.
- **The guard made me wait 60 s, once** (`p2/fam1.log`: `ok_to_run: waited 60 s (GO, HOLD or
  load)`, in the first family run). No other wait in any log of `p2/`.
- No run stood to its `timeout`. No process was signalled (`kill`, `pkill`, `killall`: never);
  no background task was stopped. The long runs (`fam.sh`, `final.sh`, `after.sh`) ran as ONE
  background task each, a suite at a time inside, the guard before each start; I wrote papers
  meanwhile and started nothing beside them.
- One thing done wrong, and what it changed: I corrected row F1's expectation in my suite
  (10:53:12) WHILE the final run was under way. Its first step (my suite on the display,
  10:52:51) had read the older text and was red on that expectation alone (`1 FAILED (23
  passed)`); every later step read the new text. The display arm of my suite was run again
  after the final run (11:03:55, `ALL PASS (24 checks)`). The same for the bank: the quiz's
  display run of the final run was red on my new question's explanation (462 characters, the
  budget is 420); shortened at 10:57:50, the arm without a display (11:00:17) and the display
  arm again (11:04:37) are green.
- Faults of my first cuts, each found by a run of mine before the figures above:
  1. The suite read `sky130_res.tcl` alone: no size was corrected (the size rules are in
     `sky130_limits.tcl`, which the user's start reads first). The suite reads both now.
  2. On a real screen of 1366x768 (the arm `d1366`) row G5 was red and the product was at
     fault: the label was packed before the form's size was set, Tk grew the form at the
     next idle moment and openbox lifted it by its own rule (the form ended 5 pixels above
     the edge). Cured in `slickprop::limits_line` (the size and place first, then the label).
  3. Rows G5 and G6 were green in their own break runs (the rows' section says why); both
     rewritten until red there.
  4. Row G7's first form (a form made narrower): the form's smallest width is its natural
     width; the row widens it and takes it back.
  5. The take-down path read the form's height before the new size had arrived when `Apply`
     put a line up straight after: an `update idletasks` after its `wm geometry`.
  6. COMMON point 76's search came after the first cut of the code (its section says so).
- Leftovers: the card runs start as the user does, so each wrote `/tmp/Xschem.log` (or
  `.1`, `.2` where that name was held); the four of mine were removed after reading that each
  named my throwaway HOME under `p2/cards/` and no other tree. The `/tmp/Xschem.log` standing
  there now is another session's (it names item K's folder): left as it is. `~/r12try_b` of
  the card's lines was inside the throwaway HOME, never in the real one (`/home/analog/r12try_b`
  does not exist). `tests/headless/.scratch` is empty; `git status --short` shows the files of
  "Files changed" and nothing else. Nothing was written outside the copy and
  `/home/analog/gbs15/R12/B/p2/`. The owed ledger was read (`owed.sh show`), not written.
- Not read whole: `doc/claude/TEST_LESSONS.md` (section 3 whole, the other sections by their
  headings).

## What the driver must decide

- **F1 MEDIUM (older; card B2-6, OPEN, not built):** `OK` with the keyboard still in the field
  corrects the value and closes the form; on the user's screen nothing in view says so.
  `stay` (recommended) | `leave`; about six lines in `slickprop::ok` and two rows if taken.
- **Cards B2-1 to B2-5, CONFIRM**, for the page: where the one line stands; the form grows by
  it and is moved up by issue 2155's rule (98 pixels for a line of 45 where it stood low: F2
  LOW); how long it stands; what it says after `Apply`; the words for a size. **B2-7, OPEN**
  (the question at a click on another device; `leave` recommended).
- **Four rows of issue 2154's suite were turned** (K3, JN2, JN4, JN5: they pinned what the two
  cards replace), and issue 2154's Limits and Open 1 and 4 with its stamp (`open=2`). The
  ledger's `rule` entry `2154` and the older look card `look-W1` (new text for its step 2,
  under the look card) are the driver's to handle; a look debt for L-B4 is not filed.
- **The join:** `src/property_form.tcl` is shared with item C alone, with no shared line
  (`## Join`); batch 2's item T must take the line down (`slickprop::limits_line {}`) where it
  shows a device without `slickprop::build_fields`, and 1024x600 with a line was not driven.
- **F4 LOW (older, a paper):** the look card `look-W1` says R6 is in the second row; it is in
  the third (the second row's resistor of that kind is R24). The card's text on the page.
- **F3 LOW:** after a line the form has a size of its own and no longer grows by itself at
  `Prev` / `Next` (as every later form of a session already does).
- Part 2 has had no second reader.

## Part 2, repair pass (rulings12_B4)

The driver's rulings on the second reading (`/home/analog/gbs15/R12/rulings12_B4.md`; the
report `/home/analog/gbs15/driver/verify12_B4.md`), done in `/home/analog/g12b` on top of part 2
as handed in. Started 11:54:06 (MST, 11 December, by `date`), limit 75 minutes. Nothing is
committed; part 1 stays `664f45141`. Tcl only: no C file changed, no build. Probes and logs of
this pass: `/home/analog/gbs15/R12/B/p2/rep/` and the `r*`/`fin3` logs of `p2/`. Part 2 as it was
handed in is kept as a share folder (`p2/rep/handed_src`: `git show HEAD:src/property_form.tcl`
with the second reader's `join/property_form.tcl.diff` applied) so that every new or turned row
could be seen red on it.

### What is built, by ruling

**R1 (`stay`), built.** COMMON point 76 first: `bash tests/headless/owed.sh show` (read into
`p2/owed_show_r.txt`, searched for `OK` near close / stay / form / limit / clamp / correct, for
`slickprop`, `Edit Properties`, `property form`) and `/usr/bin/grep -rlE` over
`doc/claude/issues` for `slickprop::ok` and for an `OK` that closes or stays with the limits.
Found: the ledger's `device_limit_focus_scope` (when the focus-out check runs and for which
devices: NOT this question, untouched), the entry `2154` (the cards this item builds), and
issues 0009 and 0042 (history; 0042 is the precedent: for a device that is gone
`slickprop::ok` already returns with the form up). No question the user kept about what `OK`
does when the limits correct at it: built.
- `slickprop::ok`: the write goes through the new `slickprop::apply_press` (`slickprop::do_apply`
  with the corrections said during it collected); where one was said the form is shown anew
  by `slickprop::after_apply`, as after `Apply` (the field holds the corrected value, the line
  the sentence), and `ok` returns; else it closes as before. Return and the keypad's Enter are
  bound to `slickprop::ok` and follow.
- Rows (the real button by `invoke`, the real key as an event to the field): F6 (turned),
  F12 (Return, twice), F13 (a size), F14 (`All Selected`, two devices), F15 (`OK` after Tab
  had corrected: closes at once), L2 (`--logdir`: one command a replay would run, the write;
  none for the second `OK`; what was logged run again on the sheet as it was ends with the
  same count). Issue 2154's rows F2 and G2 pinned "the form has gone" and were turned.

**R2 (the form grows DOWN, moves only by what is missing, never sideways, never wider),
built** in `slickprop::limits_line` and the new `slickprop::limits_min`:
- the new size is set with no place when the grown form ends on the screen (the corner
  stays to the pixel); where it would pass the lower edge (`screen_room`), with what is drawn
  round the form counted (`screen_frame_drawn`), the place is set too, y less exactly the
  pixels over the edge, x as `wm geometry` answers it; no tolerance, no `geom_inside_screen`.
  "Ends on the edge" is by the rule's own count of the frame (issue 2155's: the border read at
  the main window's side, 1 pixel under openbox); what openbox draws under a window is more
  (finding F5 of this pass);
- a form the screen cannot hold at that height (the move would pass the upper edge) keeps
  height and place: the line takes its room from the field area, as built;
- `slickprop::limits_min` reads the smallest height again through `slickprop::min_size` and
  puts the smallest WIDTH back to what it was: the long hint in the button row no longer
  widens the form, and no width is kept for the session because of a line.
- Rows, in a room of 1366x768 (the 1366x768 arm has the real edge): G5 (turned: 5 pixels
  above the edge, up by the line's height less the free room, the frame ends on the edge),
  G6 (its room now ends where the form ends; the place is read too), K1 (a later form of
  the session, 30 pixels above the edge: the second reading's F1), K2 (room under the form:
  not moved at all; height and place back when the line goes), K3 (half past the right edge,
  half past the left: x unchanged), K4 (the long hint: width, smallest width and x unchanged;
  `Cancel` keeps the usual width; the next form opens at it).
- With openbox and with `AUDIT_WM=none` (the launcher allows it; its line reads `wm none`):
  see the runs.

**R3 (several corrections at one press are all said), built**: `devlim::typed`,
`devlim::press_order`, `devlim::press_texts`, `devlim::press_say` (new); `devlim::say` takes
the device and whether the token was typed, and notes the correction while a press is open
(`::devlim::press`, set by `slickprop::apply_press`); `devlim::clamp_edit` gives the status
line the first of one write and ` (+<n> more)`; `slickprop::limits_check` does the same for a
leave and hands the line both sentences. The form's line: the first two sentences, each on a
line of its own, then `and <n> more: see the Command window`. One correction: word for word
as before (rows F1 to F5 unchanged).
- Rows: Z7 (the rule itself, both arms), Z4 (turned), F11 (turned: the device shown first),
  F14, F16 (two at one leave); issue 2154's JN2 and JN3 turned. The second reading's M4 (a
  MOSFET's `nf` typed `2.5`): driven in the user's form, see the cards.

**R4 (a press of `Apply` that wrote nothing leaves the line), built** in
`slickprop::after_apply` (the fields are still shown anew; `slickprop::limits_line {}` does
nothing while `::slickprop::limhold` is set; a line whose field no longer bears it out goes
all the same, `slickprop::limits_line_check`). Row F4 turned: four more presses leave the
line, the form not moved, nothing told again; an `Apply` that writes takes it down.

**R5 (the status line drops `In the form:` once the value is written): NOT built, one Limits
line** (issue 2167). It is not one condition at the write: the write is `slickprop::do_apply`
(part 1's and item C's proc), reached by `Apply`, `OK` and the question's `Yes`, and the
sentence may only be given again where the field still holds the value it names and the
status line still holds that sentence.

**R6.**
- Row G7 is a group of its own and its reads of the line cannot raise: on the code before
  part 2 it is red by its own check (see the red runs).
- JN5 of issue 2154's suite: **reworded, not turned** (it reads what it read and is green on
  the code before part 2; part 2's section above called it turned: corrected there).
- The quiz question `propform-limits-line-in-form`: its explanation says the form grows down
  by the line and that an `OK` or Return which corrects keeps the form up once (384
  characters); its proofs quote `slickprop::limits_check`, `slickprop::limits_line`,
  `slickprop::ok` and `slickprop::after_apply`. Issue 2167 describes the state after R1 to
  R4 (stamp `open=9`); issue 2154's Limit that named the closing `OK` says the new rule.
- Older, NOT built, cards B2-8 and B2-9 below.

### Cards (replacing the list of part 2 above)

- **B2-1 CONFIRM** where the line stands (under the fields, above `Prev` and `Next`).
- **B2-2 CONFIRM** the form grows DOWN by the line, its corner where it is; past the
  screen's lower edge it goes up by exactly the missing pixels; never sideways, never wider;
  a form the screen cannot hold gives the room from its field area. (R2.)
- **B2-3 CONFIRM** how long the line stands; a press of `Apply` that wrote nothing leaves
  it. (R4.)
- **B2-4 CONFIRM** several corrections at one press: the device shown first, the typed field
  first; two sentences in the line and `and <n> more: see the Command window`; the status
  line the first and ` (+<n> more)`. (R3.)
- **B2-5 CONFIRM** the words for a size.
- **B2-6 CONFIRM** (built: `stay`): an `OK` or Return that corrects keeps the form up once
  with the corrected value and the line; a second `OK` closes. The other way: `leave`.
- **B2-7 OPEN** (not built): the question at a click on another device; `say` | `leave`
  (recommended). The second reading measured that the line of the field just left DOES
  stand in the form under the question.
- **B2-8 OPEN** (older, not built): a size typed as `1/4`, `0.1u`, `100n` or `abc` is written
  unjudged and nothing is said (the second reading: `1/4` is under the minimum and stays).
  `judge` | `leave` (recommended: the limits judge plain numbers).
- **B2-9 OPEN** (older, not built): `Apply to` = `All Selected` over devices of two cells
  writes only those of the cell the form shows and says nothing of the rest (the second
  reading: R7 kept its count). `build` (recommended, second batch, with the form's other
  cards) | `leave`.

### Look card L-B4, typed again from its first line (1366x768 and 1920x1080, the user's form)

The start lines and steps 1 to 6 are as in part 2 above; what differs at step 3: the form
grows down and goes up only by what is missing (figures below). Step 7 is new and step 8
replaces the old 7:

7. Double-click `ns`, type `9000`, click `OK` without leaving the field. Expect: the form
   STAYS, `ns` shows `1000`, and the line reads `ns set to 1000 on R6: ns=9000 must be a whole
   number from 1 to 1000`; `OK`, `Apply` and `Cancel` are whole on the screen.
8. Click `OK` again: the form closes. File > `Quit Xschem`: it asks `Schematic "test_res.sch"
   has unsaved changes. Save changes before quitting?`: click `No`. Then `rm -rf ~/r12try_b`.

Typed off screen as in part 2 (`p2/cards/typed.sh`; the probe `p2/cards/card2167.tcl` with the
new steps), at 12:32:49 (1366x768) and 12:33:24 (1920x1080); logs
`p2/cards/logs/card_2167r_1366.txt` and `card_2167r_1920.txt`. What each step showed, at both
sizes alike (the figures of 1920x1080 in brackets):

- the status line is at y=1099, under the screen's edge;
- step 2: the form 539x555 from y=208 [520], `OK` 9 pixels above the screen's edge;
- step 3 (`5000`, Tab): 539x600; the form went up by 41 pixels, to y=167 [479], x unchanged
  (as handed in: 98); the line whole on the screen, nothing over it; `OK`, `Apply`, `Cancel`
  end 5 pixels above the screen's edge, `Prev` and `Next` 50;
- step 4 (`L` `0.1`): 539x581 at the same place; step 5 (`Apply`): 539x555 at the same place,
  no line, no dots; step 6: `3` and `Apply`: no line; `7000` and `Apply`: the line without `In
  the form:`, 539x600, and the form 4 pixels higher (y=163 [475]), `OK` 9 pixels above the
  edge: the window manager's own lift (finding F5 of this pass);
- step 7 (`9000`, `OK`): the form STAYS, 539x600 at the same place, `ns` shows 1000 without a
  dot, the line reads `ns set to 1000 on R6: ns=9000 must be a whole number from 1 to 1000`,
  whole on the screen, nothing over it; the five buttons whole (`OK` 9 pixels above the edge);
  the status line holds the same sentence; the sheet holds `ns=1000`;
- step 8 (`OK` again): no form; Quit asks `Schematic "test_res.sch" has unsaved changes. Save
  changes before quitting?` (`Yes`, `Cancel`, `No`).
After each run `git status --short sky130A` in the copy is empty and the try folder holds no
autosave. How far "as typed" went: as in part 2 (the buttons by their own command, the text
of a field replaced by the probe with the keyboard read back there; not a hand, not the
user's Windows X server).

**The tall form in the user's form, with the second reading's M4** (the bench
`nfet_test_claude`, `M1`; 12:33:06 and 12:33:40; `card_mosr_1366.txt`, `card_mosr_1920.txt`):
- 1366x768: the form 539x731 from y=32 keeps its size and place at every step; the field
  area goes from 460 to 415 pixels under one sentence and to 377 under two. `2.5` typed into
  `nf`, Tab: the fields show `nf=3` and `W=1.26`; the line, 523x80, whole on the screen,
  nothing over it, reads `In the form: nf set to 3 on M1: nf=2.5 must be a whole number >= 1`
  and under it `In the form: W set to 1.26 on M1: W/nf=0.14 is below the minimum 0.42 per
  finger`; the status line holds the first and ` (+1 more)`; the five buttons whole (`OK` 9
  pixels above the edge). `Cancel`: `W` on the sheet is 1; kept `539x731+645+12`.
- 1920x1080: 539x731 from y=344; with one sentence 539x776 from y=303 (41 up); with two
  539x814 from y=265; kept `539x731+1199+245` (the form's size without the line); the next
  form 539x731.

**An older look card this pass makes untrue** (COMMON point 90): `look-W1` (item W of the
eleventh round, receipt `R11-W-fix.md`), its step (4): "Type `1e30` into `ns` and press the
form's `OK` button: the form goes, the title gets a star, the status line reads `ns set to
1000 on R6: ns=1e30 must be a whole number from 1 to 1000`". With `stay` the form does not
go. New text for step (4): "Type `1e30` into `ns` and press the form's `OK` button: the form
stays up, `ns` shows `1000`, the title gets a star, and under the fields the form says `ns
set to 1000 on R6: ns=1e30 must be a whole number from 1 to 1000` (the status line reads
the same where it is in view). Press `OK` again: the form goes." Its steps (1) and (2) as
said in part 2 above (the row of R6; the form's line). Not typed by me with `1e30` (the
value is row F6's and the card's step 7 with other figures; issue 2154's suite types it at
its own rows).

### Rows, and how each was seen red

`tests/headless/test_limits_line_in_form_2167.tcl` now has 35 checks on a display, 37 with
`--logdir`, 7 without a display.

| row | what it reads | on part 2 as handed in (`p2/rep/red_handed_1366.log`, 1366x768, openbox) |
|---|---|---|
| Z4 (turned) | two corrections of one typed write: the status line holds the first and ` (+1 more)` | red: it holds the last |
| Z7 (new) | the rule itself: one, two, four corrections; the device shown first; a typed token before one that followed | red: the procs are not there |
| F4 (turned) | four more presses of `Apply` with nothing typed leave the line, the form not moved; an `Apply` that writes takes it down | red: the second press takes it down |
| F6 (turned) | `5000`, `OK`: sheet 1000, the form up, the field 1000, the line whole, the buttons whole; `OK` again: closed | red: the form closes at the first `OK` |
| F11 (turned) | `All Selected`, `Apply`: the device shown first, both sentences; the status line ` (+1 more)` | red: one sentence, the other device's |
| F12 (new) | the same as F6 with the key Return, twice | red |
| F13 (new) | a size (`L`) at `OK` | red |
| F14 (new) | `All Selected` at `OK`: both written, the form up, two sentences, the device shown first; `OK` again closes; one `u` | red |
| F15 (new) | `OK` after Tab had corrected: closes at once | green there too (the control) |
| F16 (new) | two corrections at ONE leave: both sentences in the line, the status line ` (+1 more)` | red: the one said last |
| G5 (turned) | 5 pixels above the room's edge: up by the line's height less the free room, the frame on the edge, x unchanged | red (it went up by more) |
| G6 (changed) | a form that cannot grow, now in a room that ends where the form ends; its place is read too | green there too |
| G7 (own group) | the line wraps wider and narrow again | green there; on the code before part 2 red by its own check |
| K1 (new) | a later form of the session, 30 pixels above the edge: up by exactly what is missing, the five buttons whole and inside | red: not moved by the product, the frame at 784 of 768 when read |
| K2 (new) | room under the form: not moved at all; the line goes: height and place back | green there too (a control) |
| K3 (new) | half past the right edge, half past the left: x unchanged | red: thrown back onto the screen |
| K4 (new) | the long hint in the button row (asks 759): width, smallest width and x unchanged; `Cancel` keeps the usual width; the next form opens at it | red: wider |
| K5 (new) | the look card's order: the line, `Apply`, a second line: no further move by the form's own rule, the frame not past the edge, the buttons whole (a window manager's few pixels allowed and said) | red (the first move) |
| L2 (new, `--logdir`) | an `OK` that stays and the `OK` that closes: one logged command, the write; run again on the sheet as it was it ends with the same count | not run on the handed-in code (the `--logdir` arm runs through `run_suites.sh` only) |

**The red runs of the finished suite** (`p2/rep/red.sh`: the copy's launcher with `XSCHEM_SHAREDIR=` on another share folder; `p2/rep/red.log`):
- part 2 as handed in, a display of 1366x768: `handed_src  rc=1 RESULT: 14 FAILED (21 passed)`; green there: Z1, Z2, Z3, Z5, Z6, F1, F2, F3, F5, F15, F7, F8, F9, F10, G1, G2, G3, G4, G6, G7, K2; groups stopped: none.
- the code before part 2 (`p2/before_src`), a display: `before_src  rc=1 RESULT: 34 FAILED (1 passed)`; green there: G3 (G3 is the control part 2 named); groups stopped: none, so G7 is red by its own check.
- the code before part 2, no display: `before_src --nogui rc=1 RESULT: 7 FAILED (0 passed)`.

Rows of other suites turned in this pass, each with its reason in the suite: issue 2154's
**F2** and **G2** (`OK` and Return: "the form has gone" -> the form stays up once, a second `OK`
closes), **JN2** and **JN3** (the status line held the correction said last -> the first and
` (+1 more)`); `test_device_limits` **FL8** ("the OK path unchanged", the form gone -> the form
stays up with the corrected length, a second `OK` closes and says nothing more).

### What changed that nobody asked for (against part 2 as handed in)

1. The typed command's whole-string form and a script: with two corrections of ONE write the
   status line (and `xschem get statusmsg`) holds the first and ` (+1 more)`; it held the
   last (rows Z4, JN2).
2. `devlim::say` has two more optional arguments; called with two it does what it did.
3. After an `OK` that stayed the keyboard is in the form, not in the field (as after `Apply`).
4. A form the screen cannot hold at the grown height no longer grows by a part of the line
   (as handed in it grew up to the tallest form the screen's rule held): all or nothing.
5. A form with its lower edge past the screen by the user's own doing is brought up so that
   the grown form ends on the edge (by the ruling's letter; not driven).
Nothing else: one correction reads as before at every door; the Command window's warnings,
the values stored, the undo steps and the session log's lines are the same (rows F1 to F5,
F7 to F10, Z1 to Z3, Z5, L1 unchanged and green).

### Gaps I know of (this pass)

- The look card was typed by a probe, not by a hand; not on the user's Windows X server.
- R5 not built (above). 1024x600 not driven. A form past the LOWER edge by the user's doing,
  the corner with a line up after a staying `OK`, `u` after a staying `OK`: not driven.
  (Corrected in the last pass: the closing reader drove all three, `verify12_B4c.md`: the
  corner and `u` after a staying `OK` hold; a form past the lower edge comes up whole at the
  first line, ruled as built.)
- The second reading's rows A2 (a size under `All Selected`) and M5 (the `Apply` after M4)
  have no row of their own (F11 and F14 hold the rule for a count, F13 a size at `OK`).
- No break runs in this pass (the red runs on part 2 as handed in stand in their place).
- Row K5 allows up to 8 pixels of a window manager's own lift; rows G5 and K1 read "the frame
  ends on the edge" with the border read at the form's left side, which is what the product
  counts too, not the frame's true depth under the form.
- The second `OK` of a staying form was pressed by `invoke`, and Return sent to the form
  itself (after the first Return the keyboard is in the form, not in a field: the suite's
  note for F12 says so).
- `doc/claude/TEST_LESSONS.md`: still only section 3 read whole.

### Findings of this pass

#### F5 LOW, the window manager's own, made visible by R2: under openbox the form is lifted by 4 pixels at its NEXT growth after the line brought it to the screen's edge

Measured: the look card's step 6 at both sizes (the form from y=167 to 163, from 479 to 475:
its second line, after `Apply` had taken the first down); row K5 on the 1366x768 arm (4
pixels; 0 on the 1920x1080 arm, where the room's edge is not the screen's; 0 with no window
manager). The form's own rule asks for no move there (the grown form ends where it ended
with the first line) and sends the size alone. By inference from three measurements, not
read from the frame itself: openbox draws 5 pixels under a window and 1 at its side, and the
rule counts the side border (`screen_frame_read`), so after the move the form's own area
ends 1 pixel above the screen's edge with 4 pixels of the frame under the screen; when the
form next grows by itself openbox brings its frame inside (the second reading's row `K
free=30`: "openbox lifts it by its own rule: lower edge at 763"; a form opened by issue
2155's rule also ends 5 above the edge). A variant of mine that judged by `winfo rooty`
changed nothing and was taken back. The buttons are whole on the screen before and after.
A cure, if wanted, is in `screen_frame_read` (issue 2155's proc: the frame's own extents,
`_NET_FRAME_EXTENTS`), not in the line; not built. What the user's Windows X server does:
not measured.

### Join (what this pass adds to `## Join` above)

- `src/property_form.tcl`: `slickprop::ok` and `slickprop::apply_now` are rewritten (each
  calls `slickprop::apply_press`, then `slickprop::after_apply`); the check after a merge
  (`limits_line_less \[wm geometry .dialog\]` twice) still holds. A merged
  `slickprop::do_apply` must still answer 0 for nothing changed and -1 for a refusal or a
  device that is gone (corrected in the last pass: this sentence said "-1 when nothing is
  written"; `slickprop::ok` depends on the difference: at -1 it returns and leaves the form as
  it is, at 0 with no correction said it closes), and say the limits'
  sentences DURING the write (`devlim::clamp_edit` from `apply_symbol_prop()`): they are
  collected between `set ::devlim::press {}` and `unset ::devlim::press` of
  `slickprop::apply_press`. No line of this pass is in `slickprop::do_apply`,
  `slickprop::load_pos`, `slickprop::maybe_apply_then` or another proc of part 1 or of C.
- **`slickprop::min_size` is read by the line at two moments** (when it comes and when it
  goes), through `slickprop::limits_min`, which keeps the smallest WIDTH as it was. A change
  of batch 2's item T to `slickprop::min_size` is followed for the height; a change of its
  width rule is NOT felt while a line stands.
- `devlim::say` has the signature `{msg {short {}} {inst {}} {typed 0}}`; `devlim::clamp_edit`
  passes all four. The three texts issue 2154's quiz question quotes are kept.
- `tests/headless/test_count_correction_said_2154.tcl`: rows F2, G2, JN2, JN3 turned in this
  pass (K3, JN2, JN4 in part 2; JN5 reworded).
- The page: cards B2-1 to B2-9 as listed; the older look card `look-W1` as said in part 2.

### Files changed (`git status --short` in the copy at the hand-back; part 1 is committed)

```
 M doc/claude/issues/2154-a-count-the-limits-correct-is-said-in-the-status-line-too.md
 M doc/claude/left_1915_batch/receipts/R12-B-fix.md
 M src/property_form.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_count_correction_said_2154.tcl
 M tests/headless/test_device_limits.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2167-the-limits-sentence-stands-in-the-property-form-too.md
?? tests/headless/test_limits_line_in_form_2167.tcl
```

New in this pass against part 2's list: `tests/headless/test_device_limits.tcl` (row FL8).
`tests/run_regression.tcl` is as part 2 left it (the new rows are in the suite that is
already in both lists).

### What I ran in this pass

Every start as in part 2 (`p2/arms.sh`, `p2/final.sh`; the red, card and probe runs through
`tests/headless/gated_xschem.sh` with `timeout 400`), one process tree at a time, the guard
before each. **The last final run** (`p2/fin4.log`, first verdict 12:40:17, ended 12:53:06): the
family on four arms, then the fences on a display and without one, then the two session-log
suites with `--logdir`: 85 PASS, 0 not PASS. It started at 12:39:30, after the last change
of every file it reads: `src/property_form.tcl` and my suite 12:37:35, the bank 12:17:41,
issue 2154's suite 12:03:18, `test_device_limits` 12:23:20, the lists 10:33:51.

| suite | `--nogui` | display | `--logdir` | display at 1366x768 |
|---|---|---|---|---|
| `test_limits_line_in_form_2167` | PASS 7 (2 skip) 12:42:47 | PASS 35 (1 skip) 12:40:17 | PASS 37 12:43:41 | PASS 35 (1 skip) 12:45:00 |
| `test_count_correction_said_2154` | PASS 17 (3 skip) 12:42:48 | PASS 30 (1 skip) 12:40:22 | PASS 32 12:43:46 | PASS 30 (1 skip) 12:45:05 |
| `test_form_frame_in_view_2155` | PASS 9 (1 skip) 12:42:49 | PASS 17 12:40:32 | PASS 17 12:43:57 | PASS 17 12:45:16 |
| `test_count_ceiling_2153` | PASS 49 (2 skip) 12:42:50 | PASS 53 12:40:34 | PASS 53 12:43:58 | PASS 53 12:45:18 |
| `test_key_mark_own_window_2078` | PASS 0 (30 skip) 12:42:51 | PASS 36 12:40:39 | PASS 36 12:44:03 | PASS 36 12:45:23 |
| `test_form_stays_other_tab_2165` | PASS 0 (37 skip) 12:42:52 | PASS 37 12:40:44 | PASS 37 12:44:09 | PASS 37 12:45:28 |
| `test_second_door_form_up_2166` | PASS 1 (33 skip) 12:42:52 | PASS 33 12:42:47 | PASS 33 12:44:13 | PASS 33 12:45:31 |
| `test_device_limits` | PASS 31 (1 skip) 12:49:55 | PASS 43 12:45:33 | not run | not run |
| `test_sky130_geometry_cleanup` | PASS 12:50:04 | PASS 12:45:42 | not run | not run |
| `test_sky130_geometry_guards` | PASS (1 skip) 12:50:11 | PASS 12:45:54 | not run | not run |
| `test_sky130_res_series` | PASS 23 (1 skip) 12:50:12 | PASS 34 12:45:56 | not run | not run |
| `test_sky130_multiplier_shown_1943` | PASS 21 (1 skip) 12:50:13 | PASS 29 12:46:10 | not run | not run |
| `test_setprop_not_taken_said_2062` | PASS 25 (1 skip) 12:50:14 | PASS 26 (1 skip) 12:46:11 | not run | not run |
| `test_prop_form_readonly` | not run | PASS 7 12:46:13 | not run | not run |
| `test_prop_form_name_scope_1789` | PASS (1 skip) 12:50:16 | PASS 12:46:14 | not run | not run |
| `test_prop_form_field_width_0170` | not run | PASS 12 12:46:15 | not run | not run |
| `test_more_sentences_in_status_line_1988` | PASS (2 skip) 12:50:17 | PASS 12:46:17 | not run | not run |
| `test_notice_in_log_and_status_field_1970` | PASS 3 (3 skip) 12:50:18 | PASS 11 12:46:19 | not run | not run |
| `test_window_opens_inside_screen_1955` | PASS 18 (1 skip) 12:50:19 | PASS 36 12:46:24 | not run | not run |
| `test_startup_quiz` | PASS 644 12:50:32 | PASS 729 12:47:06 | not run | not run |
| `test_issue_stamp` | PASS 102 12:50:45 | PASS 102 12:47:20 | not run | not run |
| `test_home_isolation` | PASS 123 12:51:36 | PASS 123 12:48:14 | not run | not run |
| `test_registered_banner_1626` | PASS 10 12:52:17 | PASS 10 12:49:00 | not run | not run |
| `test_ase_saved_results_1705` | PASS 79 12:52:19 | PASS 92 12:49:02 | not run | not run |
| `test_ase_simchoice_1395` | PASS 31 12:52:25 | PASS 31 12:49:07 | not run | not run |
| `test_fluid_capture_1817` | PASS (1 skip) 12:52:36 | PASS 12:49:18 | not run | not run |
| `test_selflog_grep_guard` | PASS 391 12:52:39 | PASS 391 12:49:21 | PASS 395 12:53:05 | not run |
| `test_selflog_output` | not run | PASS 90 12:49:22 | PASS 90 12:53:06 | not run |
| `test_editprop_preserve` | not run | PASS 12:49:23 | not run | not run |
| `test_add_wire_label` | PASS 234 12:52:41 | PASS 223 12:49:24 | not run | not run |
| `test_cadence_q_scope` | not run | PASS 29 12:49:26 | not run | not run |
| `test_isources` | PASS 9 12:52:43 | PASS 14 12:49:26 | not run | not run |
| `test_vpulse` | PASS 6 12:52:43 | PASS 11 12:49:27 | not run | not run |
| `test_vpwl` | PASS 13 12:52:44 | PASS 21 12:49:28 | not run | not run |
| `test_pin_rename_propagate` | PASS 12:52:45 | PASS 12:49:29 | not run | not run |
| `test_op_annot` | PASS 486 (5 skip) 12:52:52 | PASS 493 (1 skip) 12:49:44 | not run | not run |
| `test_no_untitled_litter` | PASS 21 (1 skip) 12:53:02 | PASS 21 (1 skip) 12:49:54 | not run | not run |

- The cells `not run` in the column `--nogui` are the five suites that skip themselves whole
  without a display, as in part 2 (`test_prop_form_readonly`, `test_prop_form_field_width_0170`,
  `test_selflog_output`, `test_editprop_preserve`, `test_cadence_q_scope`).
- `test_property_form_0170`: there is no suite of that name in the copy. The one with 0170 in
  its name, `test_prop_form_field_width_0170` (in no list), is in the table.
- My suite at 1366x768 with NO window manager (`AUDIT_WM=none`; `p2/rep/nowm_1366.out`):
  `12:53:56 RESULT: ALL PASS (35 checks); the launcher's line: display arm: private Xvfb from :200 up, screen 1366x768x24, wm none, GUI_GATE=0`.
- The property form's own unregistered checks (`tests/property_form/wrap.tcl`, 12:32:32, on
  the product text that stands; `p2/rep/pf_repair.log`): 287 PASS, 1 FAIL (`PF9a`), the same
  list of rows as in part 2's run (`diff`: no difference).
- `tclsh tests/headless/issue_stamp.tcl` after the last change of the issue files:
  `ISSUE-STAMP: ok (0 problems)`. `info complete` of the form's file, the bank and the three
  suites changed: 1.
- The first final run of the pass (`p2/fin3.log`, 12:17:42 to 12:30:55): 84 PASS and one
  FAIL, `test_device_limits` on the display (row FL8, which pinned the closing `OK`: turned;
  `p2/r7.log`: `ALL PASS (43 checks)`). It is superseded by the last one.
- The guard: 1 wait(s), 120 s in all, in this pass.
- The whole regression was not run (the driver's).

### About my own runs (this pass)

- Clock (`date` and the logs' own times): started 11:54:06; the rulings and the report read to
  11:56; the first run with the repair 12:01; the product's last change of substance 12:00:47;
  the rows to 12:15; the first final run 12:17:42 to 12:30:55 (`p2/fin3.log`); the cards
  12:32 to 12:33; the look at the card's 4 pixels 12:34 to 12:38; the LAST final run from
  12:39:30 to 12:53:06 (`p2/fin4.log`; the guard made it wait 120 s once: the machine's
  load), the red runs and the arm with no window manager to 12:56:15; this section joined
  12:57. Limit 13:09:06, plus the guard's 120 s.
- **A variant I put in and took back** (12:35:5x to 12:37:35): the look card showed the form 4
  pixels higher at its second line; I first took it for a fault of my rule (the place `wm
  geometry` answers) and changed `slickprop::limits_line` to judge by `winfo rooty`. The row
  written for it (K5) was red just the same: the 4 pixels are the window manager's (finding
  F5). The variant was reversed character for character (the same two replacements run
  backwards), so `src/property_form.tcl` has the text of 12:00:47 with a later time on it;
  because the time moved, the WHOLE final run was made again (fin4) and it is the one in the
  table. The cards of 12:32 ran on that same text.
- Faults of my first cuts in this pass, each found by a run of mine: (1) row F16 made two
  leaves of what should be one (the size written before the keyboard was in the other
  field); (2) row L2 counted the lines of ONE logged command (the device's property string
  has lines of its own); (3) the rows of `OK` raised where `OK` closes the form, so on part 2
  as handed in group F stopped at F6: their reads now answer `no form` and each row is red
  by its own check there; (4) row K4's hint was not the long one at the moment the line came
  (two cuts: the hint stands only while the keyboard is in a field whose value differs
  between the devices); (5) the first final run found `test_device_limits` row FL8 red on the
  display: it pinned that `OK` closes; turned with its reason (12:23:20), green since.
- I edited the two issue files while the first final run was under way (12:18:30, before its
  stamp suite), and issue 2167 once more at 12:39:4x, in the first seconds of the last one
  (its stamp suites ran after: see the table's times).
- The long runs ran as ONE detached task each (`final.sh`), with a second task queued behind
  it that waits for its END line with a stated bound of 25 minutes (`rep/after2.sh`,
  `rep/after3.sh`): never two process trees at once. No run stood to its `timeout`. No
  process was signalled; no task was stopped.
- Leftovers: the four card runs wrote `/tmp/Xschem.log.2`, `.3`, `.5`, `.7`; removed after
  reading that each named my throwaway HOME under `p2/cards/` and nothing else. `.1`, `.4`,
  `.6` name the second reader's folder and the unnumbered one another session's: left. No
  `~/r12try_b` in the real HOME. Nothing written outside the copy and my folder; the reader's
  folder was only read (its `join/property_form.tcl.diff` applied to a file of my own). The
  owed ledger was read, not written.

### What the driver must decide (this pass)

- Cards B2-1 to B2-6 CONFIRM, B2-7 to B2-9 OPEN, as listed; issue 2167's stamp reads `open=9`.
- R5 was left as a Limits line: whether a later pass builds it inside `slickprop::do_apply`
  (the join's proc).
- Six rows of issue 2154's suite are turned over the two passes (K3, JN2, JN3, JN4, F2, G2).
- F5 LOW of this pass (the window manager's 4 pixels): leave, or a later change of
  `screen_frame_read`.
- The repair has had no second reader.

## Part 2, last pass (rulings12_B4c)

The driver's rulings on the closing read (`/home/analog/gbs15/R12/rulings12_B4c.md`; the report
`/home/analog/gbs15/driver/verify12_B4c.md`). Started 13:28:34 (MST, 11 December, by `date`),
limit 30 minutes. Nothing is committed; Tcl only. Probes and logs of this pass:
`/home/analog/gbs15/R12/B/p2/last/` and `p2/l1.log`, `p2/l2.log`.

### What is built

**L1 (the closing reader's F1), the one change in the code: `slickprop::after_apply`.** After a
write by `OK` or `Apply` that left the form up the fields are shown anew also when NOTHING is
selected, by the device the form shows: where `nav(ids)` is empty and `nav(disp_id)` still
names a device of the sheet (`xschem instance_index` answers 0 or more), the list is that one
device for the time of `slickprop::load_pos 0` and is emptied again after it, and
`slickprop::update_nav_ui` and `slickprop::update_highlight` are called as
`slickprop::adopt_selection` calls them for an emptied selection. The field then holds the
corrected value, the form's baseline is the sheet's text, and the second `OK` closes.
`slickprop::apply_now` goes through the same proc, so an `Apply` with nothing selected no
longer finds the same edit at every press (by the code; no row of its own). No other line of
the product is changed; `slickprop::load_pos` (part 1's) is called, not changed.

- **Row F17** (the reader's steps E0 to E6): the form on RD2, then nothing selected, `5000`
  into `ns`, `OK`: the sheet 1000, the form up, the field 1000, the line whole, the list still
  empty; `OK` again: closed; ONE warning in all; ONE `xschem apply_properties` line in the
  session log (read where the log is on: the `--logdir` arm); ONE `u` gives the old count
  back. The empty selection is made by `xschem unselect_all` and the form's own hook
  `slickprop::on_selection_changed` (what the editor calls after a click), not by a pointer
  click on the sheet; the reader's rows are by the pointer.
- **Red on the copy as it stood before this pass** (`p2/last/pass_src`: the copy's
  `property_form.tcl` with this pass's hunk taken out again; `p2/last/red_pass_1366.log`,
  1366x768, openbox): `RESULT: 1 FAILED (35 passed)`, F17 alone: the field shows `5000`, the
  second `OK` leaves the form up, two warnings, and one `u` leaves 1000 on the sheet.
- **The device the form shows is gone from the sheet: nothing new, the form's older answer
  stands** (issue 0042). By one probe (`p2/last/gone.tcl`, its record `p2/last/gone.txt`; a
  plain resistor R9, the form on it, nothing selected, R9 deleted by a command, `2k` typed,
  `OK`): a box titled `Edit not applied` says `The object being edited no longer exists (it
  was regenerated or undone).` / `Your changes were NOT applied.` (`OK`); the Command window
  is told `property edit not applied: the object being edited no longer exists`; the form
  stays up with `2k` in its field and no line; the other device of the sheet is as it was;
  `Cancel` closes the form. `slickprop::do_apply` answers -1 there and `slickprop::ok` returns
  before `slickprop::after_apply`.

**L2, L3, L4: no code, Limits lines in issue 2167** (its stamp reads `open=10`): a form the
user put past the LOWER edge comes up whole at the first line and stays there, a form past a
side or the upper edge stays where it is (L2); the frame's count with the closing reader's
figures (openbox: 20 above, 1 at each side, 5 under; counted as 1 under; 36, 11, 41 where the
frame-true figures are 40, 15, 45; not built, the count is issue 2155's proc) (L3); a double
click on `OK`, or Return twice, is two `OK`s and the sentence is then in the Command window
and the status line only (L4). The issue's "What it does now" says that the form stays at
EVERY `OK` that corrects, and the state with nothing selected.

**L5, papers.** The quiz question `propform-limits-line-in-form`: its explanation now says
"Every OK or Return that itself corrects a value keeps the form up: the field shows the
value, the line the sentence without In the form: (it is written). An OK with nothing to
correct closes." (403 characters of the 420; its proofs are unchanged). The receipt's `###
Join` of the repair pass and its Gaps are corrected in place (below).

### Cards (the list after this pass is in `## Cards` of part 2 above)

- CONFIRM **B2-2** gains: a form the user put past the LOWER edge comes up whole at the
  first line (the buttons in view win); past a side or the upper edge it stays.
- CONFIRM **B2-6** gains: a double click on `OK`, or Return twice, is two `OK`s; the sentence
  is then in the Command window and the status line only.
- OPEN **B2-10** (older, NOT built): `Apply to` = `All Selected`, then a click on the empty
  sheet, then `OK`: nothing is written, the form closes and the typed value is dropped with
  no word. `stay and say` (recommended, second batch, with B2-9) | `leave`.
- The 4 pixels under openbox (the repair pass's F5, the closing reader's F2): a line on the
  round's "small things left" card, recommendation `leave`.

### What changed that nobody asked for (against the repair pass)

With nothing selected, after an `OK` or `Apply` that left the form up: the fields are shown
anew (the typed value and its orange dot give way to the sheet's value), the readout reads `1
of 1` with `Prev` and `Next` greyed, and the sheet the form is of is noted again
(`slickprop::load_pos` does all three for any device it loads). Nothing else.

### Gaps I know of (this pass)

- `Apply` with nothing selected has no row of its own (the same proc as F17's `OK`).
- The click on the empty sheet is not a pointer click in row F17 (above).
- The look card was not typed again in this pass: its steps have the device selected, and
  the change is reached only with an empty selection.
- Not on the user's Windows X server; no second reader for this pass.

### What I ran in this pass

The runs the rulings name, one at a time behind the guard (`p2/last/runs.sh`, `p2/l2.log`), from
13:35:34, after the last change of every file they read (`src/property_form.tcl` 13:30:07, my
suite 13:31:49, the issue file 13:35:07, the bank 13:35:3x); ended 13:39:41: 12 of 12 PASS.

| suite | arm | verdict | at |
|---|---|---|---|
| `test_limits_line_in_form_2167` | `--nogui` | PASS ALL PASS (7 checks) (2 skip) | 13:35:34 |
| `test_limits_line_in_form_2167` | display | PASS ALL PASS (36 checks) (1 skip) | 13:36:22 |
| `test_limits_line_in_form_2167` | `--logdir` | PASS ALL PASS (38 checks) | 13:37:12 |
| `test_limits_line_in_form_2167` | display at 1366x768 | PASS ALL PASS (36 checks) (1 skip) | 13:38:00 |
| `test_count_correction_said_2154` | display | PASS ALL PASS (30 checks) (1 skip) | 13:38:05 |
| `test_form_stays_other_tab_2165` | display | PASS ALL PASS (37 checks) | 13:38:10 |
| `test_second_door_form_up_2166` | display | PASS ALL PASS (33 checks) | 13:38:13 |
| `test_device_limits` | display | PASS ALL PASS (43 checks) | 13:38:16 |
| `test_startup_quiz` | display | PASS ALL PASS (729 checks) | 13:38:58 |
| `test_issue_stamp` | display | PASS ALL PASS (102 checks) | 13:39:12 |
| `test_startup_quiz` | `--nogui` | PASS ALL PASS (644 checks) | 13:39:28 |
| `test_issue_stamp` | `--nogui` | PASS ALL PASS (102 checks) | 13:39:41 |

- `tclsh tests/headless/issue_stamp.tcl` after the last change of the issue file:
  `ISSUE-STAMP: ok (0 problems)`. `info complete` of the form's file, the bank and my suite: 1.
- The red run of the finished suite on the copy as it stood before this pass
  (`p2/last/red_pass_1366.log`, 13:32:35, 1366x768): `1 FAILED (35 passed)`, F17. My suite at
  1366x768 right after the change (`p2/l1.log`, 13:33:23): `ALL PASS (36 checks)`.
- The probe of a device that is gone (`p2/last/gone.tcl`): rc 0 at 13:34:36, its record in
  `p2/last/gone.txt`.
- Not run in this pass: the fences beyond those named, the session-log suites, the cards,
  the arm with no window manager (the change is reached only with an empty selection; the
  repair pass's runs stand for the rest). The whole regression is the driver's.
- The guard: 0 wait(s), 0 s in all, in this pass.

### About my own runs (this pass)

- Clock (`date` and the logs' own times): started 13:28:34; the rulings and the report read
  to 13:30; the change 13:30:07; the row and its red run to 13:32:35; the suite green at
  1366x768 13:33:23; the probe 13:34:36; the papers to 13:35:3x; the named runs from 13:35:34.
  Limit 13:58:34.
- The probe of a device that is gone stood to ITS OWN deadman the first time (60 s, `exit 3`
  by the probe itself, no signal): the box `Edit not applied` is a child of the form and my
  watcher looked at the children of the main window only. Corrected, run again: 12 s, rc 0.
- Row F17's first cut left the count corrected on the sheet where the row is red (two writes,
  one `u`), which made row F7 after it red too on the code before this pass; F17 now puts the
  count back after its check, and the red run shows F17 alone.
- The quiz question's first new wording had 436 characters (the budget is 420): shortened to
  403 before any run.
- The named runs ran as ONE detached task, a suite at a time, the guard before each start;
  nothing ran beside it. No run stood to its `timeout`; no process was signalled; no task was
  stopped.
- Leftovers: the probe's own backup file `p2/last/gone~.sch` removed; the probe and the red
  runs use `--nolog`; nothing of mine in `/tmp`; `tests/headless/.scratch` and `git status
  --short`: see the files list of the repair pass (the same nine entries). Nothing written
  outside the copy and my folder; the reader's folders and the snapshot were only read.

### What the driver must decide (this pass)

- The cards as listed (B2-1 to B2-6 CONFIRM, B2-7 to B2-10 OPEN, the openbox line on the
  "small things left" card). Nothing else is open from this pass.
