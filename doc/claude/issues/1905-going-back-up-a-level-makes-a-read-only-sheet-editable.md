# 1905 — Going back up a level makes a read-only sheet editable

**STAMP:** `v1 claim=fixed tree=76e2f9af1 stamped=2026-12-03 fix=taken open=0`
Reported by the user on 2026-12-03, from a design workarea that runs the Cadence-style
profile: a bench's saved state launched, ASE-L's Session > Design Window "shows Read-only.
Good. Then, Descend into [a block], then [a block of that block]. Go back up one level,
you're in Editable mode - bad".

## What was wrong

`go_back()` reloads the level it returns to (`load_schematic()`), and the load sets the
window's read-only flag from one thing only: whether the file can be written. A sheet that
was read-only for another reason came back editable:

- a sheet reached by a descend in browse mode (`descend_readonly`, on in the Cadence-style
  profile): the block one level up, after a second descend and a return;
- a sheet OPENED read-only (ASE-L's Design Window, the reopen shortcuts, `xschem load
  -readonly`): the top sheet, after any descend and return, with browse mode on or off.

Measured on a three-level fixture with every file writable: read-only open, descend,
descend (all three read-only), back up one level: editable; back at the top: editable.

The descend spec said the return gives the parent "its own file writability", which is what
the code did; it was written when the only read-only sheet was the one a descend had just
forced.

## What is built

The level comes back in the mode it was left in. `descend_schematic()` and
`descend_symbol()` record the read-only state of the level they leave
(`xctx->sch_readonly[]`, one entry per hierarchy level, beside `sch_backup_mine[]` and
copied with it into a new window's hierarchy), and `go_back()` puts it back after the
reload:

- a level that was read-only is read-only again, and the title shows it;
- a level that was editable stays as the load left it: editable, or read-only when its file
  cannot be written;
- a level the user made editable by hand (Ctrl-2, `xschem set readonly 0`) before going
  further down comes back editable; the mode of the sheet below does not come up with it.

## Tests

`tests/headless/test_go_back_readonly_1905.tcl` (registered, no display needed): the
report, an editable sheet, a sheet made editable by hand, the record of the last leaving,
browse mode off, a descend into the symbol, a file that cannot be written. On the build
before the fix rows `R1`, `R2`, `E2`, `N1` and `N2` are red.

## Open

Nothing.

**Looked at by the user on 2026-12-04**, on the bench of the report in the design
workarea: "both of these are good", of the look step "open the bench read-only, descend
twice, then go back up. Each level should still be read-only". The look debt
`go_back_readonly_1905` is cleared.
