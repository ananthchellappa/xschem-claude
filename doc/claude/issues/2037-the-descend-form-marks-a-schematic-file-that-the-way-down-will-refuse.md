# 2037 — The form `Descend into ...` marks a schematic file that the way down will refuse

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=3`

Item D of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`descend-forms-view-line-shows-no-mark-for-a-file-that-will-be-refused` (issue 2009, Limits and
Open 3 and 5; issue 2010, Limits and Open 4), answered `mark` by the user on 2026-12-08. The
receipt is `doc/claude/left_1915_batch/receipts/R10-D-fix.md`; probes and logs are in
`/home/analog/gbs15/R10/D/`. The other two cards of the item are issues 2038 and 2039.

## What a user did and saw

A block whose schematic file is there and is a text (notes, a netlist), `e`: the form `Descend
into x1` showed the file's path on its `View:` line with no mark, and `OK` was refused: the
status line said `Not going down: name a schematic in 'schematic' on 'x1' (q). bandgap.sch is
there and is not a schematic.` The same for a file that cannot be read and for a folder under
the schematic's name, and for a file that the block's `schematic` attribute names. Only a
missing file had a mark, `(missing)`.

## What it does now

- The line shows the file with a mark behind it when `OK` will be refused for the file:
  `(not a schematic)`, `(cannot be read)`, `(a folder, not a schematic)`, and `(missing)` as
  before. A file the way down opens has no mark. Run as typed at 1366x768 on a copy of the
  bench: `.../bandgap/schematic/bandgap.sch  (not a schematic)`, then, the file made
  unreadable, `.../bandgap.sch  (cannot be read)`, then, made readable again, the path alone,
  and `OK` went down.
- The mark is for the file `OK` will open: the cell's own schematic, the file a `schematic`
  attribute of the block or of its symbol names, or the view picked in the form's menu.
- ONE test decides the mark and the refusal. `descend_sch_file_state()` (`src/actions.c`) is
  what the refusal asks (`descend_no_sch_file()`), and the form asks it through `xschem
  descend_file_state <file>`, which answers `ok`, `missing`, `unreadable`, `not-a-schematic`
  or `folder`. The form cannot mark a file the way down opens, nor show unmarked a file it
  refuses.
- A path with a mark keeps its END in view when the form is dragged narrower than the line:
  the file's name and the mark stay, the leading folders are cut. A line that is a sentence
  (`not a block: 'V1' is a 'vsource' ...`) is cut at its end, as before.
- The form is one window's. When another tab or window is in front by the time `OK` is given
  (a run that ended, a script, a tab made meanwhile), nothing is opened and one sentence says
  so, naming the sheet of the tab the form was opened in: `Descend: nothing was opened,
  because another tab came in front while the form 'Descend into x1' was open. Go to the tab
  of tb.sch, where the form was opened, and go down again.` in the Command window, and `Go to
  the tab of tb.sch and go down again: nothing was opened (another tab came in front).` in
  the status line of the tab in front. When the form's own tab was closed meanwhile: `Descend:
  nothing was opened, because the tab of tb2.sch, where the form 'Descend into x1' was opened,
  was closed.` Before, `OK` went down in the tab that had come in front when it held a block
  of that name.

## Limits

- The line is worked out when the form comes up and when another view is picked. A file that
  changes while the form is open is judged again at `OK`, by the same test, so the refusal is
  right and the line can be the older of the two.
- A text of more than 16 MiB in which no line begins as a record is not judged (issue 2010):
  no mark, and the way down goes.
- A generator and a sheet of the web are no files to ask for: no mark.
- A symbol view's line is as it was: its path, with `(missing)` when it is not there.
- The word for a device that is not a block is the symbol's own type word (`vsource`), as
  before; the card's other option (a plainer word, from a table of types) was not chosen.
- In a form dragged narrower than its `View:` label and menu nothing of the line is in view.
- A marked path is kept at its end only when it begins with `/`: a path of the Windows build
  (`C:/...`) with a mark is cut at its end, the mark first. Read, not run.
- A file in a folder that cannot be searched is marked `(missing)` and refused as not there:
  the mark and the refusal agree (one test), and the word is the older one for a file that
  may be there.
- The doors that ask a box before they make a tab (`descend_sure_refusal`) keep their own copy
  of the test in Tcl (`descend_file_not_a_schematic`), with the two limits issue 2010 names
  for it. The form does not use that copy.
- The form holds the pointer and the keyboard while it is up, so a hand cannot bring another
  tab in front; a run that ends or a script can. That road was driven by a script (rows G).

## Open (the user's to decide)

1. The words of the marks: `(not a schematic)`, `(cannot be read)`, `(a folder, not a
   schematic)`.
2. In a narrow form a marked path is cut at its beginning, so that the mark stays in view.
   The alternative: cut at its end, like every other line; the mark is then the first thing
   lost.
3. `OK` given after another tab came in front opens nothing and says a sentence. The
   alternative: bring the form's own tab back in front and go down there.

## Tests

`tests/headless/test_descend_form_marks_refused_file_2037.tcl`, registered on both arms. Rows
M (the mark for each kind of file, beside what `OK` then does), O (one test: marked exactly
when refused), V (a view picked in the form), N (the form dragged narrow; display arm), G (the
form is one window's: another tab in front, and its own tab closed; display arm), K (kept:
`(missing)`, no mark for a file that opens).
