# 1993 — `xschem save` and `xschem saveas` answer a script 1 or 0

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=5`

Item A of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`xschem-save-answers-a-script-nothing-when-the-save-failed`, option `answer`; issue 1974,
Open 3). The receipt is `doc/claude/left_1915_batch/receipts/R9-A-fix.md`; the probes and logs
are in `/home/analog/gbs15/R9/A/`. This file describes the last state.

## What a user did and saw

A script that called `xschem save` got no answer it could use, also when the file could not be
written. Only the `*` that stayed told. Measured on the code before this change: on a display
the command answered nothing after a save that worked; without a display it answered whatever
the last thing done inside had left, the name of the netlist folder after a save that worked
and the words of the alert after one that failed. `xschem saveas <file>` was the same. A script
that went on after the save could not tell from the command whether the file was written.

## What it does now

- **`xschem save` answers 1** when the file holds the sheet after the command: it was written,
  or the sheet had no unsaved edit and there was nothing to write.
- **It answers 0** when the save did not happen: a file that cannot be written, a write that
  failed (a full disk), the question `Has been changed since opening. Save anyway?` answered
  No, the question before an empty sheet goes over a design answered No, the Save as form of a
  sheet that has no name given up. The alert or the terminal's sentence says why, as before.
- **`xschem save fast`** answers the same way.
- **`xschem saveas <file> [schematic|symbol]` answers 1** when the file was written and **0**
  when it was not (the window then keeps its name, issue 1975).
- **A read-only sheet still raises an error**, as before (issue 1950): a script cannot take a
  sheet that was not saved for one that was.

A script that does not read the answer goes on as before. One that wants to know can ask:
`if {![xschem save]} { ... }`.

**A pick of the File menu shows no 1 and no 0.** File > Save, Save as and Save as symbol run
the same commands, and the File menu mirrors a command's answer into the Command window; the
answer of a save is left out there. Measured on a display: a pick that saves tells the Command
window nothing, as before. A pick whose save fails used to show its sentence twice (once as
the sentence, once as what the command had left as its answer); it shows it once now. Typed in
the Command window, `xschem save` shows its answer like any command.

## Limits

- 1 says the file holds the sheet as far as the editor can check (opened, written, flushed,
  closed, put in place). A file system that takes the bytes and loses them later is not seen.
- The other commands that write a file answer what they answered: `xschem make_sch`, `xschem
  make_sch_from_sel`, `xschem make_symbol`, `xschem copy` and `xschem cut` (the clipboard file).
  They are not a save of the sheet; a write that fails there says so in its alert (issue 1975).
  `xschem backup write` already answers 1 or 0 (issue 1938).

## Open (the user's to decide)

1. **A sheet with no unsaved edit answers 1.** Nothing was written, and the file holds the
   sheet. The alternative: a third answer for "nothing to do".
2. **A read-only sheet raises** where every other save that did not happen answers 0. It is
   kept as issue 1950 left it; a script that saves read-only sheets must catch the error.
3. **The File menu does not show the answer** in the Command window. The alternative: a line
   `1` after every File > Save.
4. **The other write commands** (Limits) could answer 1 or 0 in the same way.
5. **A row of an older suite** that expected an empty answer would have to follow; none was
   found (the suites that catch `xschem save` read only whether it raised).

## Rows

`tests/headless/test_xschem_save_answers_1993.tcl`, registered on both arms. Rows S: `xschem
save` (no edit, an edit, a read-only file, a disk that fills, `Save anyway?` answered No, `save
fast`, a read-only sheet). Rows A: `xschem saveas` (written, refused, a symbol). Rows C: a
script that does not read the answer, and one that asks. Rows G: a pick of the File menu tells
the Command window no 1.
