# 2403 — Check and Save does not stop with a Tcl error at an instance whose name it cannot read

**STAMP:** `v1 claim=fixed tree=3237d1fca stamped=2026-12-29 fix=taken open=2`

File > Check and Save on a sheet with ONE instance whose name is a name script that fails
(the name is then `?` and a line end), or a name with a brace that has no partner (`R{5`),
ended with the Tcl error `unmatched open brace in list`. Nothing was checked, and the
sheet was NOT saved: the command that is asked to save stopped before it did.

## Cause

`xschem instance_list` writes one line `{name} {symbol} {type}` for every instance, the
name as it stands. `chksave::instances` split the answer at its line ends and asked every
piece for its length as a list. A name that holds a line end, or a brace with no partner,
makes a piece that is no list.

## What the user sees now

`check_and_save` and `chksave::run` raise no error on such a sheet. The sheet is checked
and saved as any other, and one WARNING row says which instance and what to do:

    An instance of res.sym has a name that cannot be read ("?\n"): the checks that go by name pass it over. Click this line to select it, then press q and correct its name (no brace without its partner, no line end; a name script must work out)

A click on the row selects the instance (by its number on the sheet, since its name
cannot be used). Instances of one symbol with the same such name share one row.

## The rule

`chksave::read_instances` reads the answer of `xschem instance_list` whole, as a list of
three words for every instance. Where it is no such list, every instance is asked by its
number (`xschem translate <n> @name`, `xschem getprop instance <n> cell::name`). A name
the checks cannot go by is one that holds a line end or does not stand as one word between
braces; the procs of Check and Save hand a name to `xschem` commands whose answers are
read as lists. Such an instance is left out of the checks that go by name, and
`chksave::unreadable_findings` gives it its row. A sheet with ordinary names is read as
before: the same triples, in the same order. `chksave::run` asks in the order it always
asked in: the cell's own symbol first, then the netlister.

The netlister's lines of issues 2401 and 2402 pass over an instance whose name holds a
line end (`erc_width_mismatch()`, `erc_duplicate_names()`). On the sheet this was met on,
a resistor named by a script that should have made `RC[3..0]` stood on a net of four: with
the name `?` the width line said `takes 1 net ... Make the net 1 wide`, the wrong cure for
a net that was drawn right, in a second row about the same instance. Its one row is the
one above.

## Fenced

`tests/headless/test_check_and_save_unreadable_name_2403.tcl`, on both arms of the
regression: the name of a script that fails (A), a brace with no partner, a brace at the
start, a backslash at the end, two instances of one such name (B), a sheet with ordinary
names and an empty sheet (C), the order of the two asks (O), no width line and no name line of the netlister for such
an instance (N), `check_and_save` itself on a copy of the sheet: no error,
the findings, the file written (E), and File > Check and Save on a display: the report,
the row, its click (D).

## Still open

1. `xschem instance_list` still writes a name as it stands. The other procs that read
   it (in `xschem.tcl`, `ase.tcl` and `ase_window.tcl`) meet the same text.
2. The instance is not checked by the checks that go by name (its pins against its
   symbol, its label against a net). Its row says so.
