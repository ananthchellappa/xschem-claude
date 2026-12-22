# R15-R: issue 2320, the comments of `src/` without the names of the work's steps (comment text only)

Built on 22 December 2026 in a linked worktree at `26a78c0de`. Issue file:
`doc/claude/issues/2320-the-comments-of-src-say-what-the-code-does-without-the-name-of-the-work-step-that-wrote-them.md`.
Records (outside the tree): `/home/analog/gbs15/R15/R/`: `table.txt` (every changed line: file, line
number, the old piece, the new piece), `sweep.py` (applies the table and counts), `quoted.py` (what
quotes a changed line), `cmp_comments.py` (the first proof), `o_md5_before.txt`, `o_md5_after.txt`,
`proof_scheduler_o.txt`, `proof_comments.txt`, `make_after.log`, `logs/`; for the second commit
`table_repair.txt`, `repair.py`, `proof_comments_repair.txt`, `proof_scheduler_o_repair.txt`,
`make_repair.log`, `logs/queue3.txt`.

**Procs and C functions changed or added: none.** No statement, no string the product shows and no
name changed. No suite, no row and no tip-of-the-day question was added or turned.

## What is built

The note's search (the issue file gives it) found 207 lines in 16 files of `src/` at `26a78c0de`.
Each was read with the lines around it. A line that named a step of the work (a round of repair, a
numbered decision, the person who read or measured) lost the name; the sentence stands. Where the
name was the only pointer to the reason, the comment got the reason in plain words, the number of
the issue that holds it, or the path of the paper of the tree that holds it. The same was done for
the like names seen in the lines beside (a role of the work, a numbered round in a heading), and for
the lines of the second search the brief allowed, judged one by one.

Lines changed, by file (one line for one line everywhere: no line added, none removed, in Tcl too):

| file | lines changed | of the note's search | beside it |
|---|---|---|---|
| `src/actions.c` | 5 | 5 | 0 |
| `src/ase.tcl` | 31 | 26 | 5 |
| `src/ase_window.tcl` | 60 | 52 | 8 |
| `src/calculator.tcl` | 7 | 2 | 5 |
| `src/op_annot.tcl` | 4 | 3 | 1 |
| `src/op_param_lists.tcl` | 1 | 0 | 1 |
| `src/property_form.tcl` | 1 | 1 | 0 |
| `src/rdw.tcl` | 2 | 2 | 0 |
| `src/save.c` | 5 | 5 | 0 |
| `src/scheduler.c` | 4 | 4 | 0 |
| `src/startup_quiz_bank.tcl` | 1 | 1 | 0 |
| `src/util.c` | 2 | 2 | 0 |
| `src/wave_viewer.tcl` | 35 | 27 | 8 |
| `src/xschem.h` | 3 | 1 | 2 |
| `src/xschem.tcl` | 40 | 36 | 4 |
| all, 15 files | 201 | 167 | 34 |

C and header files: 19 lines in 5 files; Tcl: 182 lines in 10 files, 5 of them the `;#` tail of a
statement's line (`src/ase.tcl` 2, `src/ase_window.tcl` 2, `src/xschem.tcl` 1), the rest whole `#` lines.

Near the two places another item works on (one list of `src/action_registry.tcl`; the
`print_hilight_net` arm of `scheduler()`): nothing was changed in `src/action_registry.tcl` at all,
and the four changed lines of `src/scheduler.c` are thousands of lines from that arm. No comment
within ten lines of either place was a candidate, so none is listed as left for that reason.

### Choices that the brief does not spell out

1. **A decision of the user named with its date is left** (31 lines, and with them 4 dated lines
   of two other kinds: group A below). The other way: reword each to the section of the spec alone.
2. **Numbered decisions of earlier rounds of the work are cured too**, not only the last round's
   (the brief's own examples name one of them). The other way: leave the earlier ones.
3. **Where a decision's letter and number point into a paper of the tree, the path stays as the
   pointer, with the paper's own name of the rule where it has one**, and only the word in front
   goes: `doc/claude/results_batch/DECISIONS.md` (`src/ase_window.tcl` 12341, `src/xschem.tcl` 25758
   and 25789), `doc/claude/op_param_batch/DECISIONS.md` (`src/op_param_lists.tcl` 6),
   `doc/claude/specs/op_annotation.md` with its `D5-1` (`src/scheduler.c` 3319: the comment says
   where the spec files the matter, so it names the spec's place and quotes no words the spec does
   not hold), and `doc/claude/signal_browser_batch/PLAN.md`, which says that
   `tests/headless/test_wave_sigbrowser.tcl` is frozen (`src/wave_viewer.tcl` 21283, 26131, 26233,
   26326: one and the same freeze in the four places). The other way: plain words alone.
4. **The line of `src/startup_quiz_bank.tcl` is a comment between two questions**, not a question's
   text (the brief took it for the text): it named two rounds of repair and was changed as every
   other comment. No designer reads it. The other way: leave it.
5. **Issue numbers put where the name was the only pointer**: 2252 (three headings of
   `src/xschem.tcl` and two comments of `scheduler()`; its file holds the replay that stops at a
   line that makes no tab, and the comment of `replay_stop_front` already named it), 2171
   (two lines of `src/xschem.tcl` whose neighbours name it), 2194 (one tail in
   `ase::netlist_in_place`), and the word "issue" in front of 0881 and 0900, which are issue numbers.
6. **One rule got words of its own**: "one place for a sentence" / "the one-place rule", for the
   rule that a sentence about a simulator is made in `ase::sim_why` and only shown elsewhere. The
   words come from the comment of `src/ase.tcl` itself ("in exactly one place") and from
   `doc/claude/ase_simchoice_batch/CREW_BRIEF.md`.
7. **The words "a wrong number is worse than none"** stand, with no quotation marks, in two
   comments of `src/xschem.tcl` that pointed at the rule about a number shown on a sheet; they are
   the words of the comment over the three states in `src/save.c`, not the spec's.

## Lines left, each with its reason

Line numbers are those of this change's commit; they are the numbers at `26a78c0de` too.

Of the note's search, 40 lines are left:

- **A, 35 lines: a date beside the word the search looks for.** Three kinds, by the record that
  stands behind each (looked up matter by matter in the tree):
  - **A1, 31 lines: a decision of the user about the product, held under that date by a paper of
    the tree.** It is the product's own rule and tells the next person that the choice is not free.
    The outputs pane, 2026-10-11 and 2026-10-13 (`doc/claude/specs/ase_l.md`: its rules R-OUT2,
    R-OUT3, R-OUT7): `ase.tcl` 14801, 16439, 43780. The plot destination, 2026-10-16 (the viewer
    has none, the Calculator and ASE-L have their own, the default is Replace:
    `doc/claude/specs/waveform_viewer_subwindows.md`, its rule SW26 and its section "As built — the
    viewer has no destination", and issue 1663): `ase_window.tcl` 29671; `calculator.tcl` 4524,
    4653, 13338, 13361, 13365; `wave_viewer.tcl` 716, 12740, 26574, 33498, 38698; `xschem.tcl`
    30168, 30176. The viewer's text size, 2026-10-16 (the same spec, SW27 to SW31):
    `wave_viewer.tcl` 281, 19475. Caps Lock, 2026-10-16 (the same spec): `wave_viewer.tcl` 28903,
    35436. A Direct Plot appends, 2026-11-16 (issue 1663): `ase_window.tcl` 9710. The view is kept
    across a rebuild, 2026-11-16 (`doc/claude/specs/waveform_viewer.md`, issue 1733):
    `wave_viewer.tcl` 5022, 29262. A re-run keeps the zoom, 2026-11-22 (issue 1733):
    `ase_window.tcl` 31810. Ctrl-W closes a tab, 2026-08-03
    (`doc/claude/specs/waveform_viewer_tabs.md`): `wave_viewer.tcl` 28880. The selection look and
    its default, 2026-11-15 (`doc/claude/selection_look_batch/LEDGER.md` and `PLAN.md`): `xinit.c`
    1620, 1639; `xschem.h` 355; `xschem.tcl` 30331. The label on a bare device pin, 2026-11-10
    (`doc/claude/specs/wire_label_ride.md`): `actions.c` 4534; `move.c` 11518.
  - **A2, 2 lines: a rule of the spec by the spec's own name, `R-OUT8`, with the spec's date**:
    `ase.tcl` 14790, 41375. `doc/claude/specs/ase_l.md` does not call that rule a decision of the
    user; in its words it was a default "stated to the user and unobjected". A pointer into the
    tree, left.
  - **A3, 2 lines: a decision of the user of 2026-11-12 that no paper of the tree holds** (the
    read-only view of a property form): `property_form.tcl` 2965, `xschem.tcl` 22142. The record is
    the message of the commit that brought the words, `9283540a4`, which opens "User ruling
    2026-11-12, reversing d564910d4's freeze"; the file of issue 0051, which the first of the two
    names, holds neither a ruling nor that date. Left as they are.
- **B, 5 lines: the word names a piece of code.** A second reader of a file or of a value (a second
  parser): `ase.tcl` 9097, 38869; `rdw.tcl` 7458. The pass of a drawing or of a computation:
  `move.c` 870; `scheduler.c` 6909.

Of the second search (the brief's, for the like names), 39 lines are left, 3 of them in group B above:

- **C, 30 lines: the word names a piece of code**, the netlist drivers, the driver of the fluid
  passes, a proc that builds a list or a sentence: `ase.tcl` 25613; `calculator.tcl` 16157, 16371;
  `callback.c` 10609, 10625; `draw.c` 9061, 9065; `move.c` 8442, 8450, 8454, 8609, 8610, 8696, 8797;
  `rdw.tcl` 1602, 1648; `save.c` 10988, 10993, 11028; `scheduler.c` 12422, 12494, 12520, 12531;
  `spice_netlist.c` 1303, 1304, 1308, 1322, 1345; `xinit.c` 3617; and `ase_window.tcl` 25400,
  where the builder is `ase::ui::build`: that proc's own comment says that the three rows named
  there read the menu's label list.
- **D, 6 lines: no comment at all**, a statement with a variable whose name ends in `card`:
  `ase.tcl` 15253, 15417; `opa.tcl` 3238, 3240, 3269, 3273.

## Proofs

**1. Only comments changed** (`python3 /home/analog/gbs15/R15/R/cmp_comments.py /home/analog/g15r`;
Tcl: lines whose first non-blank is `#` dropped, the five `;#` tails cut where they begin; C and H:
every `/* */` taken out by a scanner that knows string and character literals, line ends kept):

    ok   src/actions.c                lines:  10524 =  10524   lines that differ:   5   /* */ taken out
    ok   src/ase.tcl                  lines:  52339 =  52339   lines that differ:  31   # lines dropped, 2 ;# tails cut
    ok   src/ase_window.tcl           lines:  39799 =  39799   lines that differ:  60   # lines dropped, 2 ;# tails cut
    ok   src/calculator.tcl           lines:  18506 =  18506   lines that differ:   7   # lines dropped, 0 ;# tails cut
    ok   src/op_annot.tcl             lines:   4145 =   4145   lines that differ:   4   # lines dropped, 0 ;# tails cut
    ok   src/op_param_lists.tcl       lines:   2795 =   2795   lines that differ:   1   # lines dropped, 0 ;# tails cut
    ok   src/property_form.tcl        lines:   3591 =   3591   lines that differ:   1   # lines dropped, 0 ;# tails cut
    ok   src/rdw.tcl                  lines:   8139 =   8139   lines that differ:   2   # lines dropped, 0 ;# tails cut
    ok   src/save.c                   lines:  15023 =  15023   lines that differ:   5   /* */ taken out
    ok   src/scheduler.c              lines:  20621 =  20621   lines that differ:   4   /* */ taken out
    ok   src/startup_quiz_bank.tcl    lines:  11044 =  11044   lines that differ:   1   # lines dropped, 0 ;# tails cut
    ok   src/util.c                   lines:   2567 =   2567   lines that differ:   2   /* */ taken out
    ok   src/wave_viewer.tcl          lines:  38730 =  38730   lines that differ:  35   # lines dropped, 0 ;# tails cut
    ok   src/xschem.h                 lines:   4999 =   4999   lines that differ:   3   /* */ taken out
    ok   src/xschem.tcl               lines:  30910 =  30910   lines that differ:  40   # lines dropped, 1 ;# tails cut
    RESULT: 15 files changed under src/, 201 lines differ, 0 files fail: ONLY COMMENTS CHANGED

Beside it: `git diff --numstat` gives 201 added and 201 deleted; every pair of old and new piece has
the same count of `{`, `}`, `[`, `]`, `$` and backslash; `info complete` answers 1 for each of the ten
Tcl files; no new line is longer than 150 characters.

**2. The object code is the same.** The md5 of the 40 files `src/*.o` was taken before the first
edit and after `make -C src` (serial, rc 0): 39 are equal. `src/scheduler.o` differs:

    < e0edf8fec0867ef5d4a50e4bd4c15e6b  src/scheduler.o
    > 26f1a83022de0fec89fd24ef96c23473  src/scheduler.o

Why: `scheduler()` holds the date and time of its own compilation (`__DATE__ " : " __TIME__`, the
answer of `xschem get build_date`), so that object is another one at every rebuild, with or without
this change. With the time held still (`SOURCE_DATE_EPOCH`, the make's own compiler flags, both
sources given on standard input from `src/`), the file of `26a78c0de` and the changed file give one
object, and a minute later another:

    8282df04e3fb952548204f1011c29aa6  sched_old_e1.o     (scheduler.c of 26a78c0de, time held)
    8282df04e3fb952548204f1011c29aa6  sched_new_e1.o     (scheduler.c of this change, the same time)
    0f205ffac848a837214610140d42588b  sched_new_e2.o     (scheduler.c of this change, 60 seconds later)

(the changed `xschem.h` was read in all three; the other 39 objects, which all read it, are equal.)

**3. `make -C src`**: rc 0; 5 warnings, the same five as the copy's first build
(`actions.c:724`, `util.c:222`, `token.c:1696`, `1697`, `1698`, all `-Wdiscarded-qualifiers`);
`make -q -C src` answers 0 after it.

**4. What reads a comment.** Before the edit: every `{...}` and `"..."` piece of 8 characters or more
on a code line of every file under `tests/` and of `src/startup_quiz_bank.tcl` (252176 pieces) was
looked for in the old text of the changed lines. Four pieces are text of a changed line and missing
from its new text, and none quotes it: `{measurement}`, a branch of an expression in the proof of
one question (the changed lines are two comments outside any proc), and `{the third}`, a row's own
value in `tests/headless/test_working_folder_put_back_2160.tcl`. A search of the code lines of
`tests/` for the names themselves beside a search verb found nothing. The four lines changed last
were looked for by their old words: nowhere under `tests/`, not in the bank.

**5. The note's search after the change**: 40 lines (207 before), the groups A and B above. The
second search: 39 lines (82 before).

## Suites

Each alone, behind the load guard, niced, `TMPDIR=/home/analog/t15/r`,
`env -u DISPLAY AUDIT_DISPLAY=private timeout 900 tests/headless/run_suites.sh [--nogui|--logdir] <suite>`:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_startup_quiz` | PASS, 854 checks | PASS, 939 | PASS, 939 |
| `test_selflog_grep_guard` | PASS, 394 | PASS, 394 | PASS, 398 |
| `test_issue_stamp` | PASS, 102 | PASS, 102 | PASS, 102 |
| `test_home_isolation` | PASS, 123 | PASS, 123 | PASS, 123 |
| `test_audit_classifier` | PASS, 75 | PASS, 75 | PASS, 75 |

No `skip:` line in any of the fifteen runs. `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15r`:
`dcases: 627 entries, last=headless/test_no_untitled_litter, dups=0`, `quiz: complete=1 questions=657
dups=`, `stray entries outside the lists: 0`. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Four comment lines of `src/ase_window.tcl` were changed after those fifteen runs (the heading
above `ase::ui::run_entry_logged` and three lines of the block above `ase::ui::status_mine`; written
by a rename, with no run under way). After them the first proof was made again (the output above is that one), and the two
suites that read source text ran again on the three arms: `test_startup_quiz` PASS with 854, 939
and 939 checks, `test_selflog_grep_guard` PASS with 394, 394 and 398, no `skip:` line.

No suite quotes a changed line, so no other suite was run. The whole regression was not run here.

## A second commit: seven comment lines and the two papers

After the first commit three small things were put right, in 7 lines of 4 files, one line for one
line. All seven are among the 201 lines above, so the table by file stands as it is.

- `src/scheduler.c` 3319 (in `scheduler()`, the comment about `annotate_at` and a measurement the
  simulator never produced). The sentence says where the spec files the matter, and it had plain
  words of this change in quotation marks, which the spec does not hold. It now gives the spec's
  own name of the rule with the spec's path: `D5-1 (doc/claude/specs/op_annotation.md)`.
- `src/wave_viewer.tcl` 21283, 26131, 26233, 26326. Where a comment says that
  `tests/headless/test_wave_sigbrowser.tcl` is frozen, the pointer is back, as the path of the paper
  of the tree that says so: `doc/claude/signal_browser_batch/PLAN.md` (it holds the words
  "`test_wave_sigbrowser.tcl` IS FROZEN" and says that no item appends to that suite again). The
  place at 21283 is the same freeze of the same suite and got the same pointer.
- `src/ase.tcl` 20538 and `src/ase_window.tcl` 19069: the scales sign in front of "An earlier
  change" is gone; nothing else of the two lines moved.

The papers were set right with it: the issue file names no folder outside the tree and says that the
record of every changed line is the diff; group A above is told apart by the record behind each
line; `ase_window.tcl` 25400 is said for what it is.

Proofs of the second commit, with the same two tools:

    ok   src/ase.tcl                  lines:  52339 =  52339   lines that differ:   1   # lines dropped, 0 ;# tails cut
    ok   src/ase_window.tcl           lines:  39799 =  39799   lines that differ:   1   # lines dropped, 0 ;# tails cut
    ok   src/scheduler.c              lines:  20621 =  20621   lines that differ:   1   /* */ taken out
    ok   src/wave_viewer.tcl          lines:  38730 =  38730   lines that differ:   4   # lines dropped, 0 ;# tails cut
    RESULT: 4 files changed under src/, 7 lines differ, 0 files fail: ONLY COMMENTS CHANGED

Against `26a78c0de` the whole change gives, file for file, the lines of the first proof above
(15 files, 201 lines differ, 0 fail). `info complete` answers 1 for the three Tcl files; every pair
of old and new piece has the same count of `{`, `}`, `[`, `]`, `$` and backslash.

The object: `scheduler.c` of the first commit and the repaired one, compiled with the time held
still, give one object, `8282df04e3fb952548204f1011c29aa6`, the md5 the file of `26a78c0de` gave
above. `make -C src`: rc 0, `scheduler.c` alone compiled again, no warning; of the 40 objects only
`scheduler.o` differs from the list after the first build, by its build date.

The old pieces of the seven lines are quoted nowhere under `tests/` and not in the bank. The two
searches after it: 40 and 39 lines, the same lines as before it.

Suites after it, as above: `test_selflog_grep_guard` PASS with 394, 394 and 398 checks on
`--nogui`, the display and `--logdir`; `test_startup_quiz` PASS with 854, 939 and 939; no `skip:`
line. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Gaps I know of

- A heading in capitals that names a round of repair, on a line the note's search does not find
  and that was not seen beside a found line, is still there. `src/` was not hunted with a wider search.
- The first proof takes a Tcl line whose first non-blank is `#` for a comment. Each changed line
  was read in its place: all stand at top level or in a proc body, none inside a text the product shows.
- A row that would find a comment by a pattern and not by its words is not seen by the quoted-piece
  search; the search for the names beside a search verb found none.
- The whole regression is not run by this item.

## Findings

### F1 (a note): `src/scheduler.o` is another object at every rebuild

It carries the build's date and time. A proof by md5 of the objects has to hold the time still for
that one file, as above.

### F2 (a note): the stamp's `tree=` is ahead of the user's branch

The issue file's stamp names `26a78c0de`, as the brief says. That commit is 11 commits ahead of the
user's branch `fluid-editing` (`4a54f9768` when measured) and not yet its ancestor:
`git merge-base --is-ancestor 26a78c0de fluid-editing` answers 1, the other way round 0. Landed by a
fast-forward the stamp resolves; if those commits land under other names, the stamp's `tree=` has to
be turned to the landed name in the same step.

## What is to be decided

1. The 31 lines of group A1: leave (as built) or reword.
2. The 2 lines of group A3: the decision they name has no paper of the tree behind it; it could be
   written into the file of issue 0051. Not done here (comments and these two papers only).
3. Whether this change travels to the other tree with the next patch: the table above is the count.
