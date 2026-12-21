# 2369 — A form that waits answers with what its own buttons gave, and Cancel leaves the data (the sheet's own property form, the header text, a wire's property form, Insert text)

**STAMP:** `v1 claim=fixed tree=ad64bbb83 stamped=2026-12-20 fix=taken open=4`

Four forms hold no grab and answer through one slot that every form writes
(`tctx::retval`, `tctx::rcode`): the sheet's own property form (`q` with nothing selected),
Properties > `Edit Header/License text`, the property form of a wire and of every other
drawn object (`q` on it), and Tools > `Insert text`. While one of them waited, another form
could write that slot, and the code that reads the slot after the form took the other
form's value for this form's answer. Now each call keeps its answer for itself and puts it
into the slot right before it returns. And the sheet's own property form, left by Cancel
after a text was typed, wrote the typed text; now Cancel, the key Escape and the window's
close leave the data as it was, in all four. The sheet's context menu, where it is set to
stay up, read a value another form had left in the slot as the entry that was picked; it
keeps its answer the same way. Suite:
`tests/headless/test_form_own_answer_2369.tcl` (registered, both lists).

## What a designer did and saw

Measured on the code before, on a private display under the window manager Openbox, every
key and click real. The bench: a sheet with the property `.param keep=1`, a wire, and two
blocks whose symbols carry their own subcircuit text.

| what was done | what came |
|---|---|
| `q` with nothing selected (the sheet's property form comes); in the Cellview window the `Sch` of a block (the editor of its subcircuit text comes); the property form closed by its window; the editor left by Cancel | the sheet's own property is the block's subcircuit text (`.subckt sa A B` … `.ends`), the sheet is marked as edited, nothing is said, and the next netlist holds that subcircuit twice |
| the property form up; Simulation > `Utile Stimuli Editor (GUI)` picked; the property form closed by its window | the sheet's property is empty, the sheet is marked as edited |
| the property form up; View > `Set snap value` picked (no second form comes); the property form closed by its window | the sheet's property is `10` |
| ` byhand=1` typed into the property form; the editor of a block opened; the property form left by its OK, the editor by its OK | the sheet's property is the block's subcircuit text; what was typed is lost |
| `byhand` typed into the form of `Edit Header/License text`; the editor opened; the form's OK, the editor's OK | the header text is the block's subcircuit text |
| `q` on the wire, `byhand=1` typed into `Other properties`; the editor opened; the form's OK, the editor's OK | the wire's whole property is the block's subcircuit text: its name is gone |
| Tools > `Insert text`; the editor opened; the text form closed by its window; the editor left by Cancel | a text object with the block's subcircuit text hangs on the pointer, and the next click puts it on the sheet |
| Tools > `Insert text`, `byhand` typed; the editor opened; the form's OK, the editor's OK | the same text object, with the block's text and not with `byhand` |
| ` byhand=1` typed into the sheet's property form, the form left by Cancel, nothing else open | the sheet's property is `.param keep=1 byhand=1` and the sheet is marked as edited |
| with `close_ctxmenu_on_leave` at 0 (not the default): the right button on an empty place of the sheet (the context menu comes and stays); View > `Set snap value`, its form answered by OK; a click on the sheet | the menu goes and the sheet's own property form comes, as if `Edit attributes` had been picked: the snap value in the slot, `10`, was taken for the number of that entry |
| `q` with nothing selected; Simulation > `Utile Stimuli Editor (GUI)` opened and left; the key Escape, with nothing typed into the form | the form stays up: the key is refused as if a text had been typed (the same in the header form and the text form after the editor of a block was opened and left) |
| the same setting; the wire selected and the right button on it; `Set snap value` answered by OK; the menu's entry `Rotate selection` picked | the wire is turned, and then its property form comes: that entry writes no number, and the `10` in the slot was the menu's answer |

Controls of the same runs, as they stayed: each form's OK after the typed edit with nothing
else open writes what was typed; the header form, the wire's form and the text form left
by Cancel or by their window write nothing; Escape over a typed text is refused by the
sheet's form, the header form and the text form (the form stays up) and is Cancel in the
wire's form.

## Why

A form that holds no grab leaves the menu bar and the other windows live. A form opened
after it has its wait on top of the first one's: the first form's call returns only after
the second form's call has returned, whatever order the two windows were left in. The
editor of a block's text writes the slot at its opening and at its OK (issue 2368 kept
that write for scripts that read it), `inutile` writes an empty text at its opening, and
`input_line` writes its preset before it finds that it cannot come up. The first form's
reader then read that value: `text_line_legacy` compares the slot with the text the form
showed and writes the sheet's property where they differ, with no test of the answer code;
`update_schematic_header` and the engine's `edit_wire_property` (and its siblings for the
other drawn objects) test the answer code and then read the slot; the engine's
`place_text` makes a text object of whatever the slot holds.

## What the program this tree comes from did at Cancel

Read in the tree's own history, for each of the four forms.

- **The sheet's own property form.** From the first version in the history (`5e8df730a`,
  2020-08-08) the form's Cancel copied the typed text into the slot with an empty answer
  code, and the engine's `edit_property` took the slot only where the answer code was not
  empty: Cancel left the property as it was. The commit `20bccdc58` (2025-09-10, "global
  attribute editing: add a Mode: combobox to select the global attribute to change")
  made that test hold for the external editor's road alone and moved the write of the
  property into the form's proc, after its wait and at a change of the Mode box, where no
  answer code is tested. Since then a text typed and left by Cancel is written. The commit's
  message, its comments and the manual say nothing of Cancel: the kept text came with the
  Mode box, not on purpose. What the Mode box does on purpose is kept: a change of the box
  writes the text typed so far into the attribute the box showed before.
- **The header text.** `update_schematic_header` writes only where the answer code is not
  empty, in the original program and here: Cancel leaves the header.
- **A wire's property.** The original program asked with the same form as for the sheet
  and the engine tested the answer code: Cancel left the wire. The form of this tree
  (`text_line_slick`) answers an empty code at Cancel, at Escape and at its window's close.
- **Insert text.** The form's Cancel empties the slot and `place_text` makes no text of an
  empty slot, in the original program and here.
- **Escape.** In the sheet's form, the header form and the text form the key leaves the
  form only where nothing was typed (the binding compares the form's text with the slot),
  from the first version on: over a typed text the form stays up. Kept.

## What is built (`src/xschem.tcl`)

Three small procs keep a call's answer under a name of the call's own:
`form_own_begin <window>` when the form's window is made (the answer is the text the slot
holds then, with the answer code of a form that was left); `form_own_take <window>` from
the form's OK, right after it wrote the slot (that is the answer now); `form_own_end
<name>` right before the call returns (the answer goes into the slot). The window's name
only tells a button which call is its own. In a session where no form has answered yet the
slot's answer code does not exist; the three procs read it as empty.

- `text_line_legacy` (the sheet's property, the header text, the property of a drawn
  object that has no fields of its own): begin, take in its OK, end. Its Cancel is as it
  was and takes nothing, so a form left by Cancel answers as a form closed by its window.
  At the end of a form that was left, the text the form compares its answer with is the
  answer: nothing is written, also after the Mode box was changed.
- `text_line_slick` (a wire's property, and every drawn object with fields) and its OK
  `gfxform::ok`: begin, take, end.
- `enter_text` (Insert text, and the form of a text object): begin, take in its OK, end.
- `context_menu` (the sheet's context menu): begin when the menu is made; every entry
  whose button writes its number into the slot takes it after it wrote it; the number of
  the call is put into the slot before the proc answers it. A menu that goes with no entry
  picked answers 0, and so does an entry that turns or flips the selection: those act by
  themselves and write no number.

- The key Escape of `text_line_legacy` and of `enter_text` leaves the form where nothing was
  typed, and asked the slot for that: after another form had written the slot the key was
  refused over an untouched form. The call now keeps, beside its answer, the text the form
  shows untouched: the text it was opened with (`form_own_begin`), and after the form's
  Token or Mode box put another text into it, that text (`form_own_shows`, one line in
  each place of `text_line_legacy` where a box fills the form: a pick in the Token box, a
  key in it, a pick in the Mode box). Both
  handlers ask `form_own_untyped`: nothing was typed where the form's text is that text.
  The slot is not asked any more: with the text kept at every fill it adds no case of
  nothing typed, and it added one of a typed text taken for untouched (below). Escape
  over a typed text is refused as it was in each form, with that one case more: a typed
  text that is, by chance, the text another form left in the slot was dropped by the key,
  and is refused now like any typed text.

The code that reads after the forms is as it was: the comparison in `text_line_legacy`,
`update_schematic_header`, the engine's `edit_property`, `edit_wire_property` and its
siblings, `edit_text_property`, `place_text`. No sentence is new: nothing is refused.

## The procs that wait and read the slot

Every proc of `src/*.tcl` that holds a `tkwait` or `vwait` and names the slot, and the
engine's readers after a form (`src/editprop.c`, `src/actions.c`, `src/hilight.c`).

| proc | what was done, or why it is left |
|---|---|
| `text_line_legacy`, `text_line_slick`, `enter_text` | cured (above) |
| `update_schematic_header` | reads right after `text_line` returns: cured by that form |
| `edit_vi_prop` with no external editor | the same: it reads right after `text_line` |
| `edit_vi_prop`, `edit_vi_netlist_prop` with an external editor | left: the answer is the file the editor wrote; the slot is only compared with it. A write of the slot meanwhile makes an unchanged text count as changed, and the text written is still the user's own (Open 2) |
| `editdata` | answers from a slot of its own (issue 2368) |
| `alert_` | its yes or no has a slot of its own; a plain alert has no answer to read |
| `input_line`, `inutile_line`, `ask_save`, `attach_labels_to_inst` | hold a grab while they wait: no click reaches another form |
| `inutile` | no caller asks it to wait, and it reads nothing after |
| `file_chooser_edit_paths` | writes and reads the slot inside one press of a button |
| `slickprop::edit_form` (an instance's form) | does not wait; the engine reads `tctx::applied` after it, and `slickprop::do_apply` reads the slot in the statement after it wrote it |
| the pin's form (`schpin`) | reads the slot at its entry only |
| `viewdata` | does not wait |
| `context_menu` | cured (above). By default the menu goes when the pointer leaves it and no other form is reached; with `close_ctxmenu_on_leave` at 0 it stays up |
| `tab_context_menu` | its entries act in their own commands, it always goes when the pointer leaves it, and nothing reads what it answers |
| `edit_prop_legacy`, `enter_text_legacy` | no caller in the tree |

## Limits

- **The boxes of the sheet's property form work on shared values** (`tctx::retval_orig`,
  `tctx::selected_tok`, `tctx::selected_mode`), as before. The head of
  `text_line_legacy` writes the first of them before it asks whether a form is up, and
  the instance's form writes it too. Read in the code, not driven (Open 1).
- **The text form's other answers** (the text's attributes and sizes: `props`,
  `tctx::hsize`, `tctx::vsize`) are globals its OK writes, not kept per call. No other form
  of the roads above writes them.
- **The sheet's property set by its form leaves no line in the session log**, before and
  after (row `S-2369-d` reads an empty list): Open 3.
- **Escape over a typed text is refused** by the sheet's form, the header form and the
  text form, as before, and the wire's form takes the key for Cancel, as before. With
  nothing typed the key leaves the form, now also after another form wrote the slot, and
  also after the form's Token or Mode box was changed first. A text typed after such a
  change is a typed text whatever it is, the text the form was opened with included: the
  key is refused and the text stays.
- **The key asks the text the form shows now, and nothing else.** An edit typed under one
  token and put aside by a later pick in the Token box, and in the text form a changed
  size or property beside an untouched text, are not seen by it: the form leaves and they
  are dropped, as before. Read in the code, not driven (Open 4).
- **A text typed into the sheet's form and then a change of its Mode box** is written at
  the change, as before; Cancel after it does not take it back.
- **Where no display is** none of the four forms can be made; row `N1-2369` holds the
  three procs there.

## Rows

`tests/headless/test_form_own_answer_2369.tcl`. With a display, each row in a fresh xschem
with a home, a session log and a copy of the fixture of its own; the forms are asked for
where a designer asks for them (`q` after a click on the sheet or on the wire, the menu
bar's entries), the edits are typed, and every key and click is real where the display
takes them. For each of the four forms: (a) the form up, the editor of a block opened, the
form closed by its window, the editor left by Cancel (for the sheet's form also with the
stimuli editor, and with `Set snap value`): the data, the edited mark and the netlist are
those of before; (b) an edit typed, the editor opened, the form's OK, the editor's OK: the
data is what was typed; (c) an edit typed and the form left by Cancel, by Escape, by its
window: the data is as it was; (d) a control: an edit typed and OK with nothing else open.
(e) nothing typed, the editor of a block opened and left, the key Escape: the form goes
(the sheet's, the header's, on a header that holds text, and the text form, which opens
empty by its nature; for the sheet's form also after the stimuli editor, and, a control,
after its Mode box was set).
(g) the sheet's form after one of its boxes put another text into it, the boxes set by
their own events: the Mode box set and the text the form was opened with typed, the key
Escape: refused, the form still holds the typed text, nothing is written; the Mode box
set, nothing typed, the editor of a block opened and left, Escape: the form goes, nothing
is written, the form asks for no undo step; the same two roads with the Token box set by
its event of a pick, and the second road with the Token box set by its event of a key.
For the sheet's form also: its Mode box set to another netlist type and the form closed by
its window (nothing is written into that type's attribute). The sheet's context menu set
to stay up, `Set snap value` answered under it, in three rows: a click on the sheet (no
entry is taken for picked and no form comes); the entry `Rotate selection` picked on the
selected wire (the wire is turned and no form comes); a control, the entry `Insert text`
picked (its form comes). Those three read "no form came" when the engine call that took
the right button's release has returned. A fourth row reads what the menu's entries are,
with nothing selected and with the wire selected (each gives its number to the menu's
call or is one of those that act by themselves; a child that is neither is named), and
picks `Delete selection` on the selected wire (the wire is gone). Two forms of one window
name: the sheet's form up, the editor of a block opened over it, the form closed by its
window; then the header form, a text typed, left by its OK and by its Cancel: the header
is taken by OK alone, the sheet's property is as it was in both; and with an edit typed
into the sheet's form and that form left by its own OK under the editor, the header form
after it left by Cancel: the sheet's property is what was typed into its form. In all
three no form's proc ends with an error. Every row reads the session
log's lines since the form was asked for; (b) holds the lines of (d). On every arm: the
three procs with no window at all, also where the slot's values do not exist yet, and the
text a form shows untouched as the key Escape asks it (after another form's write of the
slot, after a box's fill, after the call's end); nothing
is left beside the fixtures; the test home and the pointer as the suite found them.

## Open

1. **The shared working values of the sheet's form's boxes**: left; read in the code, no
   road driven.
2. **The external editor's road compares with the slot**: left; the data stays right.
3. **No line in the session log for the sheet's property set by its form**: older, left.
   The other way: the form writes the line the engine writes on the external editor's road
   (`xschem set schprop …`).
4. **Escape with nothing typed after another form wrote the slot**: cured, also after a
   change of the form's Token or Mode box (the call keeps the text the form shows
   untouched). Left, as before this issue: the key asks the text shown alone (an edit put
   aside by a pick in the Token box, or a changed size in the text form, is dropped by
   it); and Escape is not one rule across the four forms (three refuse it over a typed
   text, the wire's form takes it for Cancel): not built.
