# 2320 — The comments of `src/` say what the code does without the name of the work step that wrote them

**STAMP:** `v1 claim=fixed tree=26a78c0de stamped=2026-12-22 fix=taken open=3`

A change of comment text only, in the batch `doc/claude/left_1915_batch/`. Nothing a designer sees,
types or reads in a netlist, a log or a window is different: no statement, no string the product
shows and no name changed. The receipt is `doc/claude/left_1915_batch/receipts/R15-R-fix.md`; the
table of every changed line, the scripts of the two proofs and their outputs are in
`/home/analog/gbs15/R15/R/`.

## What it was

Comments in `src/` named the step of the work that wrote them: which round of repair a line came
from, which numbered decision asked for it, who had measured it. A reader of the code met the name
of a repair round, a decision's letter and number, or the person who had read the work, in front of
the sentence that says what the code does. Such a name tells nothing about the code, points at
papers that are not in the tree, and goes stale with the next change. The note that asked for the
sweep gave one search to find them:

    /usr/bin/grep -n -E '(ruling|rulings) [A-Z]?[0-9]+|REPAIR PASS|[Ll]ast pass|closing read|second reader' src/*.tcl src/*.c src/*.h

## What it does now

Every line that search found was read by itself. Where the line named a step of the work, the name
is gone and the sentence stands as it was. Where the name was the comment's only pointer to its
reason, the comment now carries the reason in plain words (for example "a wrong number is worse
than none", "a graph rect with autoload= is left alone", "one place for a sentence"), or the number
of the issue whose file holds it (2171, 2194, 2252, 0881, 0900), or the path of the decisions
document that holds it (`doc/claude/results_batch/DECISIONS.md`). The same was done for the like
names seen beside those lines: a role of the work (the one who led it or built it, where the word
meant a person and not a piece of code) and a numbered round in a heading.

How it was kept to comments:

- In the C and header files no line was added or removed, so every line number stands. With the
  `/* */` comments taken out, each changed file is equal to itself before the change.
- In the Tcl files only lines whose first character is `#`, and the `;#` tail of five lines, were
  changed, one line for one line; with those dropped, each file is equal to itself before.
- The object files of a rebuild are the same, byte for byte, as before the change, except
  `scheduler.o`: that file holds the date and the time of its own compilation (`__DATE__` and
  `__TIME__`, which `xschem get build_date` answers with), so it differs at every rebuild. Compiled
  with the time held still, the file before and the file after give one and the same object.
- No row of a suite and no proof of a tip-of-the-day question quotes text of a changed line: every
  quoted string of `tests/` and of `src/startup_quiz_bank.tcl` was looked for in the old text of
  the changed lines, and none of those found is missing from the new text.

## Limits

- Lines the search finds that were left, each for a reason the receipt lists. The largest group
  names a decision of the user about the product's behaviour with its date: that is the product's
  own rule, it tells the next person that the choice is not theirs to change, and the spec or the
  issue beside it holds it. The others use the same words for a piece of code (a drawing pass, a
  second reader of a file).
- The search is the note's own and is case-sensitive: a heading in capitals that names a round and
  stands on a line the search does not find was changed only where it stood beside a found line.
  `src/` was not hunted for every such word.
- Words of the same history that are no name of a step were left: "the first cut", "item 9", a
  row's name, a spec's section.
- A comment in a file outside `src/` (the suites, the documents) is not part of this change.

## Open

1. The dated decisions of the user named in comments: leave them (as built), or reword them to the
   spec's section alone. Left, because the date is the pointer and the sentence is a fact about the
   product.
2. Capital headings that name a round on lines the note's search does not find: a second sweep with
   a search of its own, if wanted.
3. Whether this change travels to the other tree with the next patch: the count of lines by file is
   in the receipt.
