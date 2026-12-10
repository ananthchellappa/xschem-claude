# 2078 — The busy mark of a key is taken off the window that got it

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=2`

Item U of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`new-tab-made-while-a-keys-dialog-waits-leaves-the-first-tab-dead`, option `own`; look N of
the ninth round, finding F4). The receipt is
`doc/claude/left_1915_batch/receipts/R10-U-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/U/`. This file describes the last state.

## What a user did and saw

Inside a block made editable, with the dialog of a key open (the `Text input` of Shift+B, or
the form `Enter text` of `t`), a door that makes a new tab was used: Ctrl-Shift-O, the ` + `
of the tab row, File > `Open recent`, File > `Create new window/tab`, File > `Open most
recent`, File > `Open selected schematic in new window`. The new tab came in front. Once the
dialog was closed, the first tab was dead: Ctrl-e did nothing, a click selected nothing, and a
click on the other tab did not bring that tab forward. The edited bench above the block could
not be reached, and nothing was said. Only File > `Quit Xschem` still asked about the bench.

And the form itself, confirmed with that other tab in front, wrote into the other tab: the
global property typed for one sheet (`q` with nothing selected) went into the file just
opened in the new tab, and that file was marked edited; a wire's or a text's form went into
the wire or the text selected in the other tab; with nothing selected there the edit was
dropped and that tab was marked edited; and `q` on a text, the ` + `, then any way out of the
form (`OK`, `Cancel`, the corner) ended xschem with signal 11, because the tab in front held
no text. All of it older than the mark's repair; the dead tab had hidden it.

Why: a key marks its window busy for as long as its command runs (`callback()` raises the
window's count at its start), and a form that waits inside a command raises the count once
more (`place_text()`, the `edit_*_property()` forms, `ask_save` and its Tcl siblings). Each of
them lowered the count again on WHATEVER window was in front at the end. With a new tab in
front that was the new tab: the first tab kept its count for good (1 after Shift+B's dialog, 2
after the form of `t`), and after a form the new tab read -1.

## What it does now

Whoever raises a window's count notes the window and lowers it THERE, whatever is in front by
then (`window_mark_lower()`, `window_mark_put()`, `window_ctx_alive()` in `src/xinit.c`):

- the key itself (`callback()`): the mark comes off the window the key was pressed in;
- the branches of the key handler that take the count off for a command that opens or
  switches a tab, and put it back afterwards (Alt-e, Alt-i, Alt-o, Ctrl-o, Ctrl-Shift-O,
  Ctrl-Shift-T, Ctrl-t, Ctrl-w, Ctrl-h, the keys that switch tabs, Ctrl-click on a launcher):
  the count goes back on the window it was taken off;
- the forms that wait inside a command: `place_text()` (`Enter text`), the eight property
  forms of `src/editprop.c`, `xschem place_symbol`, `xschem place_text`, the context menu;
- the forms of the Tcl side that marked the window themselves (`ask_save`, `input_line`,
  `editdata`, `edit_prop_legacy`, `edit_vi_prop`, `edit_vi_netlist_prop`, `change_color`,
  `reset_colors`, `attach_labels_to_inst`, `inutile`): they use the token of issue 1963
  (`xschem wait_mark`, `xschem wait_unmark`), which lowers the window the token was given for.

A window that was closed while it was marked is not written into, nor is the one in front.
The window in front is left as it is: the new tab stays in front after the dialog is closed.

So with the steps above nothing is noticed, except that no tab goes dead: after the dialog is
closed a click on the first tab brings it in front, Ctrl-e goes up to the bench, a click
selects, Delete and `u` work, and a click on the other tab switches to it.

Two procs that leaned on the old rule follow the new one: `alt2::unbusy_for` (Alt-2, issue
1981) puts the key's mark back only on the window the key was pressed in, and
`wviewer::leave_ctx` (issue 0314) gives a borrowed count back only when the way back landed.

**A form answered after another tab came in front changes nothing, and says so.** Each
command notes the number of its window before its form (the engine never gives a number
twice) and asks right after it whether the window current now is another
(`window_form_elsewhere()`, `src/xinit.c`). When it is, the answer is dropped: nothing is
written in any tab, nothing goes on an undo list, no sheet is marked edited, and after an `OK`
one sentence is said, in the Command window

    Edit properties: nothing was changed, because another tab came in front while the form was open. Open the form again in its own tab.

and, short, in the status line of the window in front
(`Open the form again in its own tab: nothing was changed (Edit properties)`). A `Cancel` or
the corner asked for no change and says nothing. `q` on a text no longer reads the text of a
tab that has none. The cure for the user: go back to the form's tab and open the form again.
A second `q` or Shift+B pressed in the tab in front while the form is up opens nothing and
changes none of this.

**The instance's form** (`q` on a device or a block) does not wait: a click on another tab is
taken while it is up, and the form goes on showing its instance. Its `OK` and `Apply` used to
write the typed values into an instance of the tab in front that the form did not show. Now
the form notes the window of the instance it shows (`slickprop::load_pos`) and, with another
window current, `OK` and `Apply` write nothing, say

    Edit properties: nothing was changed, because another tab came in front while the form was open. Go back to the form's own tab and press OK there.

and leave the form up with what was typed. Back in its own tab `OK` writes as ever. Within
its own tab the form follows the selection as before.

A pick of the context menu made after another tab came in front does nothing and says
`Context menu: nothing was changed, because another tab came in front while the menu was
open. Open the menu again in its own tab.`

Where it is asked:

- the nine forms of the engine: the property forms of a rectangle, a line, a wire, an arc, a
  polygon and a text, the global property (`edit_property()`), `Object Sequence number`
  (`change_elem_order()`), and `Enter text` of the key `t` (`place_text()`); for a rectangle,
  a text and the global property also after `Edit with editor` (Shift+Q);
- the properties of an instance edited with the editor (`edit_symbol_property()`, Shift+Q),
  and the instance's own form (`slickprop::do_apply`, its `OK` and its `Apply`);
- a pick of the context menu (`context_menu_action()`): `Delete selection` picked after
  another tab came in front took that tab's selection;
- the procs that write by themselves: the `Text input` form of the global property
  (`text_line_legacy`, at a change of its Mode and after it is left), the header text of
  Shift+B (`update_schematic_header`), `Input number` asked for with a command
  (`input_line`: snap, grid, line width, the netlist's name and their siblings), and the cell
  view's edit of a symbol's `spice_sym_def` (`cellview_edit_item`).

Rows: `tests/headless/test_key_mark_own_window_2078.tcl` (K1 to K8 the mark, F1 to F21 the
forms' answers; display arm; without a display every row is a `skip:`).

## Limits

- **The instance's form follows the selection of the tab that is current**: a click on a
  device of the tab in front makes the form show that device, with a question first when
  something typed is not applied yet (as before); what it then writes is the device it
  shows. At that question's `Yes` with another tab in front nothing is written and the
  sentence is said, and the form then shows the new device: what was typed for the first
  one is gone, and the sentence's way out no longer applies.
- **A symbol chosen after another tab came in front** (`xschem place_symbol`, Insert): the
  symbol hangs on the pointer in the tab in front, as a text did; Escape gives it up.
- **Forms that hold the pointer and the keyboard** while they wait cannot be left for another
  tab by a hand, and what follows them was not changed: `Ask Save` and every door that asks
  with it (`save()`, the way up and down, Quit and the close button), `Input number` where
  its value is handed back (the instance number of the way down into a vector of instances,
  a graph cursor's place), the form of `Attach labels`. A SCRIPT that makes a tab while one
  of them waits meets this: the answer is acted on in the tab in front; and at the way up
  from an edited block (Ctrl-e, the box `Ask Save`), a tab made by a script and then `Yes`
  end xschem with `free(): invalid pointer`. Older: the same before this round.
- **A form of the Tcl side that ends with an error between its mark and its unmark** leaves
  its window marked, as before, and now also keeps its token: after 64 of them `xschem
  wait_mark` marks nothing (a campaign's wait included). No way out that was pressed reaches
  it.
- The question Quit asks for each window with unsaved edits (`destroy_all_windows()`) raises
  and lowers the count of the window it is asking about on whatever is current at the answer,
  as before: it was not changed (the windows are being closed there).
- A window closed while marked and a new one made at once could get the same place in
  memory; the MARK is then lowered only if it is above 0, so it never goes below 0. The test
  of the forms' answers compares the window's number, which is never given twice, and does
  not have this corner.
- `test_key_mark_own_window_2078` drives the stock key set. In the user's key set the same
  doors were pressed once each off screen (the receipt, "The user's form" and `## Cards`).
- The safe read of `tctx::rcode` (see Later) cures the session that has shown no form; a
  later session reads the last form's answer. Where the last form was confirmed the variable
  still holds `ok`, and a script or a suite that replaces a form proc by one that sets
  nothing but the text has that text written at the sheet, the wire and the text. Not
  changed: a stand-in is expected to set the answer, as the forms do.

## Later

- **10 December 2026, item X of the eleventh round (found by the port of the tenth round to
  the user's other tree).** Every return of a form or of the editor in `src/editprop.c`
  compared `tctx::rcode` through `tclgetvar()`, which answers NULL for a variable that is not
  there, and this issue added that read on the editor's road (the
  `window_form_elsewhere(own_n, ...)` lines). A script or a suite that replaces a form proc
  (`edit_vi_prop`, `text_line`, `attach_labels_to_inst`) and leaves the variable unset ended
  xschem with signal 11, in a session that had shown no form yet. Now every such read goes
  through `form_rcode()` (`src/editprop.c`; the one read of `attach_labels_to_inst()` in
  `src/actions.c` too): a variable that is not there reads as a form given up, and nothing is
  changed. It is read with no error message left behind: `tclgetvar()` leaves `can't read
  ...` as the interpreter's result, and the instance road takes that result for what the
  editor returned, so the first cut of this repair lived and wrote the stand-in's text into
  the instance (seen by row X2078-1, which makes its stand-in change the text). `tclgetvar()`
  itself is as it was. Rows X2078-1 to X2078-4 of
  `tests/headless/test_key_mark_own_window_2078.tcl` start a fresh xschem for it and name its
  end (`lives`, `died: FATAL: signal 11` on the code before, `TIMED OUT`); they need a
  display, as the roads do.
- **The same day, after the second reading of that item.** On the instance's editor road the
  engine also takes what the proc ANSWERED: `edit_symbol_property()` hands the interpreter's
  result to `update_symbol()`. With the variable not there, a stand-in whose last command
  answers something (`proc edit_vi_prop {args} { append ::tctx::retval ... }`) had its text
  written into the instance, with an undo step; one ending with a bare `return` did not.
  Now, where `tctx::rcode` is not there, the answer is dropped and nothing is written
  (`form_rcode_there()`, asked in `edit_symbol_property()`). With the variable there and
  empty and an answer, the text is taken as before; the editors of the tree return
  `$tctx::rcode`, so the two never differ in the product. The text beside the answer,
  `tctx::retval`, is read the same way where it is compared or copied (`form_retval()`,
  `src/editprop.c`): a stand-in that UNSETS it ended xschem with signal 11 on a selected
  text, where `edit_text_property()` compares the text before it reads the answer. The calls
  that hand the text to `set_different_token()` keep `tclgetvar()`, since that function
  takes a NULL as "nothing changed"; the two reads of `place_text()` (`src/actions.c`) test
  the NULL themselves and are as they were. Row X2078-1 tries both shapes of the stand-in,
  row X2078-5 the text and the sheet with `tctx::retval` unset.

## Open (the user's to decide)

1. A form confirmed after another tab came in front is dropped with one sentence, and the
   instance's form stays up with what was typed. The alternative: the editor goes back to
   the form's tab and the change is made there.
2. Ctrl-Shift-X inside a block with a dialog open still makes a window it cannot use
   (`hi_descend: cannot descend into x8 (busy)`) and asks `tb_bandgap.sch: UNSAVED data: want
   to exit?` in a box with an empty title. The card expected the chosen cure to take that box
   away; it still comes (driven in the user's form), and the first tab is alive after it.
   Nothing is built at that door here: it is the door of the way down in a new tab or window
   (`open_sub_schematic`, `hi_descend_newwin`), rebuilt by another item of this round; the
   join of the round is to make it refuse first, with one sentence, while a form waits in
   the window in front.
   **After the join (9 December): built as written, and this state is NOT cured by it.** The
   door now asks `alt2::other_mark` first (`newwin_refused_first`; rows J1 to J3 of
   `tests/headless/test_refusal_before_already_open_2075.tcl`) and refuses with one sentence
   where the window's mark is not a key's own (the form of Tools > `Insert text`, a wait of a
   run). In the state of this point the mark IS a key's (Shift+B's) and Ctrl-Shift-x is a Tk
   binding of `src/cadence_style_rc` that carries no mark: the test answers 0 and the box
   still comes (measured, `/home/analog/gbs15/R10/JT/probe/p2.tcl`). Still open: the first
   open card of `doc/claude/left_1915_batch/receipts/R10-JOIN-JT.md`.
   **Built on 10 December 2026 as issue 2110** (the card answered `inside`): the door asks
   whether its press came out of the event loop of a command that waits, and refuses with the
   one sentence under a key's dialog too.
