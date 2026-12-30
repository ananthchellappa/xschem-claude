# 2411 — no syntax box is raised while a name is being typed into a form

**STAMP:** `v1 claim=fixed tree=8517d37d6 stamped=2026-12-29 fix=taken open=1`

## What a designer met

Making a vector instance by its name: the key `i`, a cell chosen, and `RA[3..0]` typed into
`Instance Name` of the Create Instance form. In the middle of the name, after the first
`.`, a modal box came up:

    Syntax error in identifier expansion: RA[3.
    schematic:
    <the sheet's file>

It had to be answered before the rest of the name could be typed. The same at `RA[3:` on
the way to `RA[3:0]`, at `x1,` on the way to `x1,x2`, at `2*` on the way to `2*A`, and at
`A.`. Measured with real keys on a private display, one key at a time:

| form, field | the box came up at |
|---|---|
| Create Instance, `Instance Name` | `RA[3.`, `RA[3:`, `x1,`, `2*`, `A.` |
| Add Pin, `Pin Name` | the same |
| Add Wire Label, `Label Name` | `2*`, `A.` (names the form's own rule of names lets through) |
| the property form (key `q`), the name of a device, the `lab` of a label | at no key |
| the Find Navigator | at no key |

Why: these three forms put a thing in hand, and they hand the name to the engine again at
every key so that the thing in hand carries the name typed so far. The label parser raises
its box for the first name it cannot read after a netlist run (one box between two netlist
runs), and a name on the way to a whole one is often such a name. The box also ran the event
loop inside the arming, where the next key armed again.

## What the forms do now

No box while a name is typed, and no key is refused. Before a form hands a name to the
engine it asks whether the label parser reads it. A name it does not read is not put in
hand: what was in hand is given up, and the form's status line says, in the colours the Add
Wire Label form has for a name it refuses,

    'RA[3.' has a syntax error -- fix it to place

The key that makes the name whole puts the thing in hand again, under the whole name. Where
the parser has a reason of its own, its first sentence stands behind the words:

    'A[3..0..0]' has a syntax error -- fix it to place: The step of a range, its third number, is zero or below here.
    'A[70000..0]' has a syntax error -- fix it to place: This would expand to more than 65536 names.

- **The name is judged where the form is asked to place.** With a name in the field that
  cannot be read, nothing is in hand: a press in the sheet puts nothing down, and the
  sentence stands. Nothing is ever put down under another name than the field shows.
- **A name the parser reads behaves as before at every key**: `R1` at both keys; `RA[3..0]`
  at `R`, `RA`, `RA[`, `RA[3` and at the closing bracket; the symbol, pin or label in hand
  carries the name typed so far.
- **A netlist run still raises its box** for a name on the sheet that cannot be read, once,
  and the parser's one box between two netlist runs is where it was: asking the question
  neither uses it up nor gives it back.
- **The form goes by the parser's error, never by its count.** A range that holds a
  parameter (`DIN[width-1:0]`, `ADD[dim-1:0]`, `A[max:0]`: the pins of
  `xschem_library/logic` are written so) and a list that collapses to nothing (`0*A`) are
  names the parser reads without an error, though it answers no count for them: they are in
  hand at their last key and are placed, as before. In the middle of such a name
  (`DIN[width-1:`) the sentence stands, as for any name on its way.
- **A negative multiplier is a name that cannot be read**, for the form as for the parser:
  `-1*A,B` raises no box at any key, nothing is in hand from `-1*` on, and a press puts
  nothing down. (Before this issue the box came at `-1*` and the press put down a device
  named `-1`.)
- **The Create Instance form asks about the name alone**, as the engine reads it out of the
  field: the field goes to the engine as `name=<field>`, where a blank ends the name, so
  `R7 value=1.5k` puts R7 down with that value, as before.
- **A pasted text with a piece longer than the parser takes** (9000 letters and an index)
  raises no box in any of the three forms and nothing is in hand; the sentence carries the
  parser's line for it (issue 2413), and the name is cut to its first 30 characters in the
  sentence, so that the form stays inside the screen.

Where it is: `formplace::unreadable`, `formplace::unread` and `formplace::say_unread` in
`src/xschem.tcl`, asked by `ciform::arm` (`src/create_instance.tcl`), `addpin::arm` and
`addlabel::arm`; the command `xschem expandlabel_why <name>` in `src/scheduler.c`, which
answers nothing for a name the parser reads, else `syntax error` or the parser's own reason.
The command holds the box off from the caller's side, as the width check of the netlister
does, and answers by the parser's error: `yyerror()` of `src/expandlabel.y` counts every
call into Bison's own count of errors (one line there: an error the parser calls by hand, a
negative multiplier, was in no count), and a name refused before the parse has the parser's
reason set. `formplace::name_of` reads the name out of the field with the engine's own
reader of attributes.

## Limits

- **Nothing is in hand while the name cannot be read**, and the preview comes back at the
  key that makes the name whole. Typing `RA[3..0]`, the symbol leaves the pointer for three
  keys. A press in the sheet in that time is a plain press of the sheet.
- **The sentence is said at the key**, in the status line of the form, not first at the press.
- **Only the first sentence of the parser's reason** stands in the status line (what is
  wrong); what to write instead is in the parser's box, which a netlist run raises.
- **The sentence wraps within the form.** With the parser's reason for a piece too long behind
  it, the sentence is longer than any of the three forms is wide; on one line it made the form
  as wide as itself. The status line wraps at its own width, so the form is no wider with the
  sentence than before it and stays within a small screen (row K2, seen red with the wrap
  taken out on a screen of 1366 by 768). The wrap goes with that sentence: the form's next
  sentence of its own is on one line as it always was (row W1).
- **The Add Wire Label form's own rule of names is as it was, but for a range that holds a
  parameter** (ruling R554). It refuses a range written with two dots (`RA[3..0]`) with its
  own words, `... fix it to place (use [] or <> for buses)`, and the parser is asked only
  about names that rule lets through. The rule took numbers only between the brackets and so
  refused `DIN[width-1:0]` and `A[max:0]`, which the tree's own cells carry and the other two
  forms let through: a name of the rule's shape (a base, one pair of brackets, one colon) with
  a word in a bound is now passed on to the parser's question, the one helper of all three
  forms (rows L3, L4; L5 holds the refusals that stay).
- **A word as multiplier is refused by all three forms** (`n*VCC`): the label parser does not
  read it (`xschem expandlabel_why n*VCC` answers `syntax error`), and the forms go by the
  parser. Nothing was built for it.
- **In the Add Pin form a list of names is judged name by name**, each when it becomes the
  pin in hand.
- **The property form is not changed.** It raises no box at a key. At OK, a name the parser
  cannot read still raises the parser's box, and the name is applied (Open 4).
- **The parser's count is not asked at all.** For `A.` and `A:` the parser answers the name
  `A` with a count of 1 and raises its box all the same; for `A[a:b]` and `0*A` it answers a
  count below zero and raises none. The first cut of the command asked the count beside the
  errors and refused the second kind (found by the second reader, cured in the repair pass).
- **A name longer than 30 characters is cut in the sentence**, never in the field.
- **Only the Create Instance form's field is read as name and attributes.** The Add Pin form
  takes its field as a list of names, the Add Wire Label form as one name.

## Ruled (R456 of the batch's rulings)

1. **What is in hand while the name cannot be read**: nothing (not the last name that could
   be read: a press would put down a device named `RA[3` while the field shows `RA[3..`).
2. **When the sentence is said**: at the key, in the status line.
3. **How much of the parser's reason**: its first sentence.

## Open

1. **The property form at OK.** A name that cannot be read (`RA[3..`) raises the parser's
   box and is applied to the device all the same; a netlist run then raises the box again.
   Older than this issue and not on its road (the box is not in the middle of a name). A
   refusal in the form's own place would be the same question asked there. Left as it is by
   ruling R457.

## How the rows were seen red

`tests/headless/test_no_syntax_box_while_typing_2411.tcl`. Against the code before, through
that tree's own launcher: rows J1 to J4, N1, C1, C3, C4, C5, P1, P2 and L1 red (the box came
up; there was no command to ask). The same twelve were red in the work copy with the new Tcl
on the binary of before, before `make`. Rows N2, N3, C2 and L2 are controls and were green
there; each was seen red by a change made for the purpose and taken out again: the name on
the sheet made sound, and the sound bench given the name (N2, N3); the question made to
answer `syntax error` for every name (C2); the Add Wire Label form's own rule taken out (L2).

The repair pass (after the second reader, on the base with issues 2412, 2413 and 2415 in
it). Seen red on the build before its cures, on a private display: J5 (the question answered
`syntax error` for the six names with a parameter and for `0*A`), J6 (it answered nothing
for `-1*A,B`), J7 (no such proc), C6 and P3 (the sentence at the last key, nothing in hand),
C7 and P4 (a box at the key `B`, the thing in hand), C8 (`R7 value=1.5k` refused), K2 (the
status line held the 9000 letters). K1 was green before and after (the question about a
piece too long is answered by the reason the parser sets); it was seen red, with K2, by
making the command go by the count of errors alone for the purpose.
