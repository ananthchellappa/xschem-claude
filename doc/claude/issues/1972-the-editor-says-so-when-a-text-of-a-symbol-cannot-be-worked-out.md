# 1972 — The editor says so when a text of a symbol cannot be worked out

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=11`

Item X of the seventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-07
(`evaluated-text-fails-silently`, option `say`; issue 1944, Limits and Open 4), built, read by a
second reader (`/home/analog/gbs15/driver/verify7_X.md`) and repaired in a second pass the same
evening. The receipt is `doc/claude/left_1915_batch/receipts/R7-X-fix.md`; the probes and logs
are in `/home/analog/gbs15/R7/X/` (second pass: `p2/`; a closing pass: `p3/`).

## What a user did and saw

Click an npn of the sky130 library, `q`, type `2*{N` (a brace that is never closed) in `m`,
`OK`. The form takes it. The sheet then shows no multiplier for that npn, as it does at 1,
while the attribute and the netlist line carry `2*{N`. Nothing was said: no line on the
status bar, none in the Command window (measured on the code before this issue, in the user's
start, at 1920x1080).

The same happens to any text of a symbol that is worked out from an attribute, when such a
value is in the sheet's file or is set by a script (`xschem setprop`): a sky130 resistor whose
`ns` holds one loses both its `R=` text and its `ns` text. Through `q` the resistor's form does
not take it: it answers `ns=2*{N must be a whole number >= 1; ns set to 7` and keeps the old
value (both before and after this issue).

Why: a text of a symbol that starts with `tcleval(` is worked out at every redraw. The
attribute's value is put into the text first, and the whole text is handed to Tcl as one word
in braces; a brace without its partner in the value breaks that word before anything runs,
the answer is empty, and the text is drawn as nothing (`tcl_hook2`, called by `translate`,
`src/token.c`).

## What it does now

The text is still left out, and now the editor says why, once:

- on the status bar, a short line:
  `Stray { or } in m of QL1: a text of it is not drawn (see the Command window)`
- in the Command window, in its error colour, the whole sentence, which also names the sheet:
  `QL1 on stray.sch: a text of its symbol cannot be worked out and is not drawn. The value of m, 2*{N, has a brace without its partner: look for a stray { or } there (select QL1 and press q); the attribute itself is kept as typed.`

(Copied from the suite's sheet `stray.sch`, npn `QL1`; in the user's start on a copy of
`test_bipolar` the same two lines name `Q2` and `test_bipolar.sch`.)

Following it (select the npn, `q`, the value made whole, `OK`) draws the multiplier again and
says nothing more.

- **Once per sheet, not at every redraw.** Redraws, pans, zooms and prints say nothing more.
  It is said again when the value changes to another one that cannot be worked out, when the
  same stray value is applied again after a repair (the property form and `xschem setprop`),
  when an instance is made under the name of one that was deleted (a copy, deleted, copied
  again), and when a hand loads the sheet again (File > Open, a reload, `xschem load`).
- **Not again for coming back.** The way down into a block and the way back up do not say a
  sheet's sentence a second time.
- **A sheet with many such texts does not flood.** The first is said in full (it is also the
  one on the status bar); the rest get ONE line once the redraw is over. For a sheet with
  fifty:
  `... and 49 more on many.sch: QF1, QF2, QF3 and 46 others. Each has a text that is not drawn for a stray { or } in a value. Type text_unworked_list here to list them all with their values.`
  `text_unworked_list`, typed in the Command window, answers one line per such text of the
  sheet in the window it is typed for, each with the sheet's whole file name, the instance and
  the value (`<folder>/many/schematic/many.sch: QF7: m=2*{N`); `text_unworked_list all`
  answers for every sheet on record. A count line for a sheet that is not the one in the
  window (a block the netlist walked through) names the `all` form.
- **A netlist that walks into blocks** works out the blocks' texts too: each block's sheet
  gets its one sentence (with the sheet in it) and, where it holds more, its one count line
  (`... and 1 more on ba.sch: Q2. It has a text ...`), the first time; later runs say nothing,
  and so does the way down into a block that was said that way. Instances that share a name
  across sheets (`Q1` on the top and in every block) are each said for their own sheet.
- **A symbol with two texts that read the attribute says it once**: the sky130 resistors'
  `R=` and `ns` texts give one sentence, which names `ns`.
- **Where the brace is not in an attribute of the instance** (the symbol's own default, or
  the symbol's text itself) the sentence names the instance and shows the text:
  `xd1 on dflt.sch: a text of its symbol cannot be worked out and is not drawn: a brace in it has no partner. Look for a stray { or } in an attribute of xd1 (select it and press q) or in the symbol's text: tcleval(v=7{ )`
- **A text of the sheet itself** (a text object that is worked out):
  `A text of the sheet sheettext.sch cannot be worked out and is not drawn: a brace in it has no partner. Look for a stray { or } in: tcleval(a{b)`
- **The file dialog's preview pane says nothing**: the file it draws is not open.
- **No box.** A redraw, a print and a netlist never stop for it.
- **Without a display** no window is asked for anything; the sentence is in the Tcl variable
  `text_unworked(msg)`, the short form in `text_unworked(brief)` and `xschem get statusmsg`,
  the count line in `text_unworked(rest)`; `text_unworked(count)` and `text_unworked(rests)`
  count them, for a script (Open 10).

## What did not change

- **What is drawn**: nothing in place of the text, as before. SVG and PostScript of a sheet
  with such values are the same bytes before and after; PDF is made as before.
- **The netlist**: the same bytes before and after (a sheet with an npn and a resistor that
  carry stray braces; the second reader: 62 sheets of the tree), and the registered netlist
  suites pass.
- **What is worked out and how**: the evaluation itself is untouched. A value with a stray
  bracket, a semicolon, or a command still does what it did.
- **The tree's own sheets say nothing**: every sheet and symbol of `xschem_library/` and
  `sky130A/xschem_libs/` loaded and exported without a display gave no sentence (first pass),
  and a control sheet with one stray brace gave one.
- **The time of a redraw**: a sheet that works out adds two tests of a pointer per text
  (figures of both passes in the receipt).

## Limits

- **A stray value that `u` or `U` brings back** is said again only if it was not said for that
  instance since its attributes were last applied; otherwise the text goes undrawn without a
  new line.
- **Started from a terminal**, the engine's own line (`tclvareval(): error executing ...`)
  still goes to the terminal once per such text per redraw, as before.
- **The status line holds the short form for a few seconds**, then the mouse line is back;
  the Command window keeps the sentence. With the Command window closed the short form is all
  that is seen (the line is in its pane when it comes back). The short form does not name the
  sheet: after a netlist that walked into a block it names an instance of the block on the
  status bar of the sheet in view (the whole sentence says which sheet).
- **The count line names three instances**; the others are listed only on request
  (`text_unworked_list`).
- **The count line is said when the editor comes to rest** after the redraw, the netlist or
  the print. A script that never lets it rest gets the line at its next `update`, by then
  perhaps with another sheet in the window; the line names its sheet. Without a display it
  reaches `text_unworked(rest)` only.
- **A sheet replaced in its window by another** (File > Open over it) stays on record until
  that file is loaded there again, the sheet is cleared or the window closes: it is in the
  answer of `text_unworked_list all` only.
- **Two tabs on one file** each say the sentence once (measured by the second reader);
  opening a sheet that is already open asks the `Already open` question first, as before.
- **The record is let go** when its tab or window closes (also when all are closed at once)
  and when the sheet is cleared (File > New, `xschem clear`); a long value in the sentence is
  cut at a whole character.

## Rows

`tests/headless/test_unworked_text_said_1972.tcl`, registered in `hcases` (no display) and
`dcases` (display): UT1 a sheet with nothing wrong says nothing; UT2 the sentence and the short
form; UT3 the Command window's line and its colour (display); UT4 once; UT5 what is drawn and
the netlist line are as they were; UT6 the value changes (`xschem setprop`); UT6b the property
form's door; UT7 the sheet loaded again by a hand; UT8 the resistor says it once and names
`ns`; UT9 a stray bracket says nothing; UT10 the other two sentences; UT11 fifty texts: one
sentence and one count line, and the list; UT12 a netlist through two blocks: one sentence and
one count line per sheet, nothing more at a second netlist, on the way down and on the way
back up; UT13 a copy, deleted and made again, is said; UT14 the preview pane says nothing
(display); UT15 the list answers for the sheet in the window, `all` for every sheet; UT16 the
record of a tab goes when every tab is closed at once (display). One tip-of-the-day question, `stray-brace-text-said`, topic `Symbol texts`.

## Open

1. **What is drawn in place of the text.** Nothing, as before (built). The other way: a mark
   where the text stands (a `?`, as a text whose expression fails inside already draws), so the
   place is seen on the sheet and in the prints; it changes what the prints of such a sheet
   hold.
2. **A sky130 resistor with a stray brace in `ns` in its file has no line and no comment in
   the netlist** (older; the second reader's measure on the code before this issue: `ns=3}` in
   the file gives 0 lines that name the resistor and no comment, where `ns=3` gives its three
   lines and `ns={2}` a comment and one `ns_not_expanded__` line; `ns=a}{b` loses the line the
   same way). The netlist line of these resistors is worked out the same way and comes out
   empty. Through `q` the form's guard keeps such a value out; a file or `xschem setprop` does
   not. The sheet now says `Stray { or } in ns of ...` when it is drawn; the netlist itself
   says nothing. To decide: a sentence or a comment at the netlist, a netlist that is refused,
   or leave it.
3. **A refused `ns` in the property form leaves an undo step whose `u` shows nothing** (older,
   the same before this issue; the second reader's rows `R4 u #1` and `u #2`).
4. **An export right after the property form's `OK` lacks the edited instance's texts** until
   the instance is unselected (older, the same before this issue; a selection alone changes
   nothing).
5. **A stray value brought back by `u` or `U`** (Limits): leave, or say it at every undo step
   that leaves such a text on the sheet.
6. **The terminal's line per redraw** (Limits): leave, or quiet it once the sentence is said.
7. **A text that comes out as `?`** (braces in the wrong order, `a}{b`; an annotation with no
   result) is drawn as `?` and nothing is said, as before: leave, or a sentence there too; it
   would also speak for every annotation text that has no result to show.
8. **A misspelt command or a division by zero in such a text is drawn as typed and silent**
   (beside the card: those texts are not hidden; the same before this issue).
9. **The short form on the status line does not name the sheet** (Limits; the whole sentence
   does). Leave it, put the sheet's name there too (a long cell name may not fit the line), or
   say nothing for a sheet that is not in view.
10. **Nothing is readable without a display** (a netlist run from a terminal): the sentence
    reaches three Tcl variables, and the terminal has the engine's own line as before. Leave,
    or print the sentence on the terminal once.
11. **The user's look on their own screen**: the status line and the Command window were read
    off screen, at 1920x1080 and 1366x768, in the user's start on a copy of `test_bipolar`
    (the npn's `m` through `q`, and a sheet with fifty such texts opened by hand).
