# 2411 — no syntax box is raised while a name is being typed into a form

**STAMP:** `v1 claim=fixed tree=ec6c1f333 stamped=2026-12-29 fix=taken open=4`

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

Where it is: `formplace::unreadable`, `formplace::unread` and `formplace::say_unread` in
`src/xschem.tcl`, asked by `ciform::arm` (`src/create_instance.tcl`), `addpin::arm` and
`addlabel::arm`; the command `xschem expandlabel_why <name>` in `src/scheduler.c`, which
answers nothing for a name the parser reads, else `syntax error` or the parser's own reason.
The parser's files are untouched: the command holds the box off from the caller's side, as
the width check of the netlister does.

## Limits

- **Nothing is in hand while the name cannot be read**, and the preview comes back at the
  key that makes the name whole. Typing `RA[3..0]`, the symbol leaves the pointer for three
  keys. A press in the sheet in that time is a plain press of the sheet.
- **The sentence is said at the key**, in the status line of the form, not first at the press.
- **Only the first sentence of the parser's reason** stands in the status line (what is
  wrong); what to write instead is in the parser's box, which a netlist run raises.
- **The Add Wire Label form's own rule of names is as it was**: it refuses a range written
  with two dots (`RA[3..0]`) with its own words, `... fix it to place (use [] or <> for
  buses)`, and the parser is asked only about names that rule lets through.
- **In the Add Pin form a list of names is judged name by name**, each when it becomes the
  pin in hand.
- **The property form is not changed.** It raises no box at a key. At OK, a name the parser
  cannot read still raises the parser's box, and the name is applied (Open 4).
- **The parser's count is not asked alone.** For `A.` and `A:` the parser answers the name
  `A` with a count of 1 and raises its box all the same; the command reads the parser's own
  count of syntax errors as well, so those names are said too.

## Open

1. **What is in hand while the name cannot be read.** Built: nothing. The other way: the last
   name that could be read stays in hand. Then a press would put down a device named `RA[3`
   while the field shows `RA[3..`.
2. **When the sentence is said.** Built: at the key, in the status line. The other way: the
   status line stays as it was while typing and the sentence comes at the press in the sheet.
3. **How much of the parser's reason.** Built: its first sentence. The other way: both
   sentences, what to write instead as well, on a status line that is one line.
4. **The property form at OK.** A name that cannot be read (`RA[3..`) raises the parser's
   box and is applied to the device all the same; a netlist run then raises the box again.
   Older than this issue and not on its road (the box is not in the middle of a name). A
   refusal in the form's own place would be the same question asked there.

## How the rows were seen red

`tests/headless/test_no_syntax_box_while_typing_2411.tcl`. Against the code before, through
that tree's own launcher: rows J1 to J4, N1, C1, C3, C4, C5, P1, P2 and L1 red (the box came
up; there was no command to ask). The same twelve were red in the work copy with the new Tcl
on the binary of before, before `make`. Rows N2, N3, C2 and L2 are controls and were green
there; each was seen red by a change made for the purpose and taken out again: the name on
the sheet made sound, and the sound bench given the name (N2, N3); the question made to
answer `syntax error` for every name (C2); the Add Wire Label form's own rule taken out (L2).
