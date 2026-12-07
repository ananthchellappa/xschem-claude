# R6-S: the co-simulation supply's sentence in the ASE-L window; the status line of Choose Analyses wraps (issue 1949)

Copy `/home/analog/g6s` at `0104ce013`, uncommitted. First cut, one builder, 7 December 2026,
09:03 to the time at the end of this file. Probes and logs: `/home/analog/gbs15/R6/S/`.

## The third pass, after the reader's second look (10:49 to the time at its end)

The reader's "Second look" (appended to `/home/analog/gbs15/driver/verify6_S.md`): S-M1,
S-M2, S-L1. THIS SECTION IS THE LAST STATE; where it differs from the two sections below
(the supply's rule, the two Results dialogs), this one holds.

### Procs changed or added in this pass (full names)

Changed:

- `ase::cosim_supply_keep` (`src/ase.tcl`): now `{state n}`; keeps what the deck just
  written said (`ase::cosim_supply_last`: the state it was written from and the sentence,
  or nothing) and marks no session. The session attribute `cosim_bridged` of the second
  pass is gone.
- `ase::cosim_supply_why` (`src/ase.tcl`): the window's record (the session attribute
  `cosim_supply`: the sentence and the supply's text of the deck); a supply's text that
  has changed ENDS the record.
- `ase::cosim_supply_say`, `ase::backend::ngspice::render_deck` (`src/ase.tcl`): their one
  line each now hands `ase::cosim_supply_keep` the sentence, or nothing.
- `ase::ui::run_started` (`src/ase_window.tcl`): one line, `ase::cosim_supply_take $key`,
  before the status is set.
- `ase::ui::load_state_commit` (`src/ase_window.tcl`): one line, ends the record.
- `ase::ui::status_back` (`src/ase_window.tcl`): a line noted under an entry's sentence
  that is the NOTICE (`nocards(<key>)`) is asked again through `ase::ui::nocards_show`
  and not put back as noted; any other noted line is put back as before.
- `ase::ui::status_wrap` (`src/ase_window.tcl`): a dialog whose line is in a grid stops
  following its rows too (`grid propagate` off once it is on screen), as the packed one
  did; the column's least width of the second pass is gone.
- `ase::ui::nocards_again`: its comment only.

Added: `ase::cosim_supply_take`, `ase::cosim_supply_text`, the variable
`ase::cosim_supply_last` (`src/ase.tcl`).

### Which rule, and why

**(b).** The line is about the last deck written for a run of that session window; it ends
at the first of that window's next run, a Load State in that window, any change of the
supply's text in that window; it does not come back before a deck says it again; a lift
over it gives it back only if it has not ended. It is the smaller one: (a) needs to know
whether the bench as it is now would get the default bridges, and that is decided from
the netlist (a co-simulation model in the circuit, bridges brought by the netlist), which
exists when a deck is written and not before. So "typed back" no longer returns the line
(row SW5 says so), and Load State ends it whatever the state holds (row SW9).

**S-L1.** The window takes the record itself where its run starts
(`ase::ui::run_started`); the renderer attributes nothing. A second window on the same
state text is told nothing (rows SC7, SW8).

**S-M1.** Results Select, Results Delete and the browser of Save State keep width AND
height once they are on screen; the lists give the room of the sentence's lines; the
buttons stay. Measured on dialogs made as tall as the screen (the row makes their lists
taller before they are on screen, since the fixture's fonts give a shorter dialog than
the user's): Results Select 558x728 on 1366x768.

### The rows of this pass, and how each was red

Red on the SECOND PASS: `/home/analog/gbs15/R6/S/red3.tcl` sources the second pass's two
files (kept in `pass2/` before this pass changed them) over the loaded ones, removes the
two procs this pass added, and sources the suite; display arm at 1366x768. Log
`red3_1366.log`: `RESULT: 10 FAILED (18 passed)`.

| row | on the second pass |
|---|---|
| SW9 | red (S-M2): the same text, bridges of the state's own, `cosim bridges 0` and another bench with no co-simulation, each loaded over the line, all still showed the sentence |
| SW10 | red (S-M2): the cure typed under the refusal, the refusal lifted: the sentence back, quoting `'3.3V'` |
| SW8 | red (S-L1): the second window on the same text showed the sentence after the first one's run and an edit |
| RS1 | red (S-M1): the dialog as tall as the screen grew down, `Select` and `Close` not in view |
| RD1 | red (S-M1): the dialog grew down |
| SC2, SC5, SW3, SW5 | red because the rule changed: the second pass brought the line back on a text typed back and quoted a new text |
| SC0 | red: `ase::ui::run_started` did not take the deck's sentence (a row on the code's shape, so that the rows' own "run" is the product's) |
| SB1 | green on both: the browser already kept its height (now measured on one as tall as the screen) |

### What ran last (verdict lines)

Every run through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private OMP_NUM_THREADS=2`, one at a
time, after the last change to `src/`, the suites and the issue file (`family3.sh`; `disp` is the display arm
at 1920x1080, `d1366` the display arm at `AUDIT_SCREEN=1366x768x24`, `nogui` the `--nogui` arm):

```
disp PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (28 checks)
d1366 PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (28 checks)
disp PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (408 checks)
disp PASS     | test_results_select          run 1/1  RESULT: ALL PASS (378 checks)
disp PASS     | test_ase_save_browse_1763    run 1/1  RESULT: ALL PASS (12 checks)
disp PASS     | test_ase_form_buttons_in_view_1925 run 1/1  RESULT: ALL PASS (28 checks)
disp PASS     | test_ase_op_cards_on_edited_bench_1938 run 1/1  RESULT: ALL PASS (28 checks)
disp PASS     | test_ase_campaign_form_follows_1940 run 1/1  RESULT: ALL PASS (44 checks)
disp PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (92 checks)
disp PASS     | test_ase_window              run 1/1  RESULT: ALL PASS (392 checks)
disp PASS     | test_ase_persist             run 1/1  RESULT: ALL PASS (172 checks)
disp PASS     | test_ase_campaign_while_running_1939 run 1/1  RESULT: ALL PASS (22 checks)
disp PASS     | test_ase_number_readers_1941 run 1/1  RESULT: ALL PASS (59 checks)
disp PASS     | test_ase_recreate_own_window_1933 run 1/1  RESULT: ALL PASS (10 checks)
nogui PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (8 checks)
nogui PASS     | test_issue_stamp             run 1/1  RESULT: ALL PASS (102 checks)
nogui PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks)
nogui PASS     | test_startup_quiz            run 1/1  RESULT: ALL PASS (354 checks)
nogui PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (79 checks)
nogui PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
FAMILY-END 11:03:24 load 10.83 10.13 8.09
```

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Files now (`git status --short`):

```
 M doc/claude/issues/1435-the-precondition-banner-needed-a-netlist-a-dialog-may-not-produce.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_dialogs.tcl
 M tests/headless/test_ase_form_buttons_in_view_1925.tcl
 M tests/headless/test_ase_number_readers_1941.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1949-the-cosimulation-supply-sentence-stands-in-the-ase-l-window-and-the-choose-analyses-status-line-wraps.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R6-S-fix.md
?? tests/headless/test_ase_cosim_sentence_and_tran_wrap_1949.tcl
```

Time at the end of the pass: 11:03:37.

### Not done in this pass

- The third pass was not driven on the reader's real co-simulation bench, nor in the
  user's form: fixture windows, at 1920x1080 and 1366x768. The rows hand the deck's
  sentence to the window by calling `ase::cosim_supply_take` themselves (row SC0 reads
  that `ase::ui::run_started` does); no row starts a run.
- S-M1 was not measured with the user's fonts (their Results Select is 673x743).
- The decks of a campaign's points, of Export for Optimizer and of `Re-run Point` neither
  put the line up nor end it (issue file, Limits): not driven.

---

## The repair pass after the second reader (10:03 to the time at its end)

The reader's report: `/home/analog/gbs15/driver/verify6_S.md` (no HIGH, three MEDIUM, five
LOW). This section is the LAST state; the first cut's text below stands where this section
does not say otherwise.

### Procs changed or added in this pass (full names)

Changed:

- `ase::cosim_supply_keep` (`src/ase.tcl`): now `{state on}`; notes the attribute
  `cosim_bridged` (1 or 0) on every session whose state is the one handed. The variable
  `ase::cosim_supply_whyd` of the first cut is gone.
- `ase::cosim_supply_why` (`src/ase.tcl`): now takes the SESSION KEY, not a state; answers
  the Command window's sentence as it is (`ASE: ` kept).
- `ase::cosim_supply_say` (`src/ase.tcl`): its one added line now reads
  `ase::cosim_supply_keep $state 1`.
- `ase::backend::ngspice::render_deck` (`src/ase.tcl`): the `else` now reads
  `ase::cosim_supply_keep $state 0`.
- `ase::ui::nocards_show` (`src/ase_window.tcl`): asks `ase::cosim_supply_why $key`.
- `ase::ui::nocards_again` (`src/ase_window.tcl`): also puts the notice up when nothing
  stands over the bar and the supply's sentence is true again.
- `ase::ui::rsel_dialog`, `ase::ui::rdel_dialog`, `ase::ui::saveas_browse`
  (`src/ase_window.tcl`): one `bind` each (and `-justify left` on the browser's hint).

Added: `ase::ui::status_wrap` (`src/ase_window.tcl`).

Other files of this pass: the suite (rows SC1 to SC7 rewritten on sessions, SW5 changed,
SW8, SW9, RS1, RD1, SB1 added); `src/startup_quiz_bank.tcl` (a third question,
`ase-rsel-status-line-wraps`, topic `ASE-L forms`); `tests/run_regression.tcl` (the
comment paragraph); `tests/headless/test_ase_dialogs.tcl` (two header comments, L3);
`doc/claude/issues/1435-*.md` (one dated line, L3); the issue file, rewritten.

### What changed, by the reader's findings

- **M2, the notice is the session window's.** The deck renderer knows only the state it
  is handed, so the record is put on the session(s) whose state that is, the way a run
  finds its session (`ase::session_holding`); the attribute `cosim_bridged` says whether
  the session's last deck had the default bridges. A deck of another session, or of a
  state no session holds, does not touch it.
- **L1, one rule** (the issue file's sentence): while the last deck written for a session
  window was a co-simulation deck with the default bridge models, that window shows the
  sentence whenever its bench, as it is now, holds a supply that cannot be read; and at no
  other time. `ase::ui::nocards_again` (from `ase::ui::populate`) makes it return: only
  when nothing at all stands over the bar; a door's refusal there is left. A variable
  changed on the sheet: no such road (the Variables menu has Edit…, Find in design, Find
  next; the variables are the state's).
- **M3.** `ase::ui::status_wrap`, bound to the dialog's `<Configure>` as
  `ase::ui::chana_status_wrap` is: Results Select (its line is in a grid: the column
  holds the dialog's width, the line wraps) and the browser of Save State (its hint is
  packed: the browser stops following its rows once it is on screen, so it keeps width
  AND height, and a second line of the hint comes out of the lists). **Results Delete,
  driven**: a saved result made with `ase::saved_save`, the folder of the saved results
  made read-only, Results > Delete…, the row selected, Delete, `OK` in the box that asks:
  `Save failed: error deleting "<the folder's whole path>": permission denied` on one
  line, the dialog from 558 to 1286 px at 1366x768. A real sentence widens it, so it got
  the same `bind`. Load State (4 px) and Measurements (no proc writes the line): left.
- **L2.** The window's line is now the Command window's sentence as it is, `ASE: `
  included, so it reads like issue 1938's beside it. This way changes no row of an
  earlier issue (only this issue's own rows); dropping `ASE: ` from both would have
  changed the rows of issue 1938. At 1366x768 the reader measured the two together at six
  text lines, all in view; row SW7 reads the two in one line inside the window, found at
  its centre, on both screens (with a stand-in for issue 1938's sentence).
- **M1, L3, L4, L5: papers.** Issue file: Limits and Open 3 (M1), the Limit about a
  second window rewritten, the run from the menu told as the reader made it. The two
  header comments of `test_ase_dialogs.tcl` and the dated line in issue 1435's file.

### The rows of this pass, and how each was red

Red on the FIRST CUT: `/home/analog/gbs15/R6/S/red2.tcl` puts the first cut's procs over
the loaded ones (`ase::cosim_supply_keep` per design, `ase::cosim_supply_why` asked per
design, `ase::ui::nocards_again` as it was, `ase::ui::status_wrap` doing nothing; `ASE: `
left as this pass has it, so that a red is M2, L1 or M3) and sources the suite; display
arm at 1366x768. Log `red2_1366.log`: `RESULT: 7 FAILED (19 passed)`.

| row | on the first cut |
|---|---|
| SC3 | red: a deck of the second state ended the first session's sentence |
| SW5 | red: the text typed back, no line (it came back only with the next run) |
| SW8 | red: after the second window's run, an edit of CL in the first took its line down |
| SW9 | red: Load State of the state that holds the text, no line |
| RS1 | red at 1366x768: the dialog as wide as the sentence, `Close` not in view |
| RD1 | red: the dialog 558 px at open, 1286 px with the sentence, on one line |
| SB1 | red: the browser 583 px at open, then 493, 1149 and 531 px at the three clicks |
| the others | green on both (SC1, SC2, SC4 to SC7, SW1 to SW4, SW6, SW7, TW1 to TW6 hold as they did) |

Red on the code before this issue (`red.tcl`, the first cut's method) was not run again
with the suite as it is now.

### What ran last (verdict lines)

Every run through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private OMP_NUM_THREADS=2`, one at a
time, after the last change to `src/`, the suites, the quiz bank and the issue files (`family2.sh`; `disp` is
the display arm at 1920x1080, `d1366` the display arm at `AUDIT_SCREEN=1366x768x24`, `nogui` the `--nogui` arm).
No simulator is started by this issue's suite.

```
disp PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (26 checks)
d1366 PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (26 checks)
disp PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (408 checks)
disp PASS     | test_ase_window              run 1/1  RESULT: ALL PASS (392 checks)
disp PASS     | test_ase_number_readers_1941 run 1/1  RESULT: ALL PASS (59 checks)
disp PASS     | test_ase_form_buttons_in_view_1925 run 1/1  RESULT: ALL PASS (28 checks)
disp PASS     | test_ase_op_cards_on_edited_bench_1938 run 1/1  RESULT: ALL PASS (28 checks)
disp PASS     | test_ase_persist             run 1/1  RESULT: ALL PASS (172 checks)
disp PASS     | test_results_select          run 1/1  RESULT: ALL PASS (378 checks)
disp PASS     | test_ase_save_browse_1763    run 1/1  RESULT: ALL PASS (12 checks)
disp PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (92 checks)
disp PASS     | test_ase_campaign_form_follows_1940 run 1/1  RESULT: ALL PASS (44 checks)
disp PASS     | test_ase_recreate_own_window_1933 run 1/1  RESULT: ALL PASS (10 checks)
nogui PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (7 checks)
nogui PASS     | test_issue_stamp             run 1/1  RESULT: ALL PASS (102 checks)
nogui PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks)
nogui PASS     | test_startup_quiz            run 1/1  RESULT: ALL PASS (354 checks)
nogui PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (79 checks)
nogui PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
nogui PASS     | test_results_select          run 1/1  RESULT: ALL PASS (378 checks)
nogui PASS     | test_ase_save_browse_1763    run 1/1  RESULT: ALL PASS (2 checks)
nogui PASS     | test_ase_persist             run 1/1  RESULT: ALL PASS (64 checks)
nogui PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (38 checks)
nogui PASS     | test_ase_window              run 1/1  RESULT: ALL PASS (72 checks)
nogui PASS     | test_ase_number_readers_1941 run 1/1  RESULT: ALL PASS (37 checks)
nogui PASS     | test_ase_op_cards_on_edited_bench_1938 run 1/1  RESULT: ALL PASS (26 checks)
FAMILY-END 10:24:37 load 2.83 3.48 6.96
```

After that run one thing changed, in the suite only: row RD1 prints a `skip:` line where the folder stays
writable after its permissions are taken (root). The suite on its three arms and the five fences again,
after it (`last.verdict`):

```
disp PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (26 checks)
d1366 PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (26 checks)
nogui PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (7 checks)
nogui PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
nogui PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks)
nogui PASS     | test_issue_stamp             run 1/1  RESULT: ALL PASS (102 checks)
nogui PASS     | test_startup_quiz            run 1/1  RESULT: ALL PASS (354 checks)
nogui PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (79 checks)
```

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Files now (`git status --short`):

```
 M doc/claude/issues/1435-the-precondition-banner-needed-a-netlist-a-dialog-may-not-produce.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_dialogs.tcl
 M tests/headless/test_ase_form_buttons_in_view_1925.tcl
 M tests/headless/test_ase_number_readers_1941.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1949-the-cosimulation-supply-sentence-stands-in-the-ase-l-window-and-the-choose-analyses-status-line-wraps.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R6-S-fix.md
?? tests/headless/test_ase_cosim_sentence_and_tran_wrap_1949.tcl
```

Time at the end of the pass: 10:26:52.

### Not done in this pass

- **The repair was not driven on the reader's real co-simulation bench**: its probes
  write into the reader's folder (run directories, logs), which is read-only for me, and a
  copy with its own run directories did not fit the time. The rows drive the deck renderer
  and the status changes, in two real session windows.
- An entry of issue 1940 refused over the notice and lifted. A campaign as the first
  thing a session runs (a point's deck notes nothing: issue file, Limits).
- The user's form was not driven again for the new things (two windows, Load State, the
  three dialogs): fixture windows only, at 1920x1080 and 1366x768.

### Older things the reader met, not cured here (for the driver)

- After any form that writes the bench the status segment turns grey while its word
  stays (`ase::ui::populate`, its `ase::ui::apply_theme`): the same on the code before
  (the reader's `b1366.txt`, A2 and C1). The cure this item's sentence names walks
  through it.
- An analysis that is not enabled stores any text on `OK` (200 nines became `ac
  points=-999…`; `sens` with Enable ticked took a 45-character number as its output): the
  same on the code before (the reader's `w_b1366.txt`, W9; issue 1941, Open 10 and 16).
- Met by me in this pass, not cured: a DELETE of a saved result that fails says `Save
  failed: …` (`ase::saved_delete` hands the OS error to the sentence of a failed save).
  How to see: row RD1's steps. What the failed delete left inside the result's folder was
  not looked at.

---

# The first cut (as handed back at 09:33)

## Procs changed or added (full names)

Changed:

- `ase::cosim_supply_say` (`src/ase.tcl`): one line, keeps the sentence for the design.
- `ase::backend::ngspice::render_deck` (`src/ase.tcl`): an `else` of two lines on the
  block that writes the default bridges (a deck with none ends what was kept).
- `ase::ui::nocards_show` (`src/ase_window.tcl`): the notice it shows is the cards'
  sentence and the supply's, either or both.
- `ase::ui::populate` (`src/ase_window.tcl`): one line, `ase::ui::nocards_again`.
- `ase::ui::choose_analyses` (`src/ase_window.tcl`): one `bind` after the status label.

Added:

- `ase::cosim_supply_keep`, `ase::cosim_supply_why`, the variable `ase::cosim_supply_whyd`
  (`src/ase.tcl`).
- `ase::ui::nocards_again`, `ase::ui::chana_status_wrap` (`src/ase_window.tcl`).

Nothing else of `src/` changed. `tests/run_regression.tcl`: the suite in both lists and a
comment paragraph. `src/startup_quiz_bank.tcl`: two questions
(`ase-cosim-supply-sentence-in-window`, topic `ASE-L co-simulation`, new;
`ase-chana-status-line-wraps`, topic `ASE-L forms`).

Rows of other suites (the driver joins these too):

- `tests/headless/test_ase_dialogs.tcl`, row GN2: it asserted that the status line of
  Choose Analyses has `-wraplength 0` ("AND IT DOES NOT WRAP"). The user's answer changes
  that fact, and the row went red on the display arm with this change (`{Label 535 1 1}`
  against `{Label 0 1 1}`). It now asserts that the line has a wrap width; its other
  three terms are as they were.
- `tests/headless/test_ase_number_readers_1941.tcl`, row TF2: the NAME said "the status
  line does not wrap, so a sentence sets the width"; the check is unchanged and holds.
- `tests/headless/test_ase_form_buttons_in_view_1925.tcl`: one comment (section W) said
  the same; no row changed.

## What the user saw, and why

1. The sentence for a co-simulation supply that was given and passed over was in the
   Command window only: `ase::cosim_supply_say` said it through `ase::echo` and nothing
   told the session window.
2. A long value widened the Tran form: the status line of Choose Analyses (the label
   `<dialog>.status` of `ase::ui::choose_analyses`, one for the forms of all analyses) had
   no `-wraplength`, and the dialog follows what its rows ask for.

## What changed

**The supply: a notice, by issue 1938's way (COMMON.md point 16), no new way.** It is not
a refusal: the run goes on. `ase::cosim_supply_say` (called by the deck renderer only when
it writes the default bridges) now also keeps the sentence per design (library, cell) in
`ase::cosim_supply_whyd` through `ase::cosim_supply_keep`; a deck of the design with
nothing to say ends it (a supply that is taken: the same call with an empty sentence; no
default bridges: the new `else`). `ase::cosim_supply_why <state>` answers the sentence for
the session window: nothing when no deck of the design is on record, else the sentence of
the state AS IT IS NOW (`ase::cosim_supply_note`), without `ASE: `, first letter a
capital. `ase::ui::nocards_show` joins it to the cards' reason (the cards' first, a
newline, the supply's), so everything issue 1938 built holds for it: put back after
every change of the status (the hook in `ase::ui::set_status`), `nocards(<key>)`,
`ase::ui::nocards_standing`, `ase::ui::door_done` leaving the status alone, the lift of
its own line only. The status word is never written by any of this.

"Lifted when its cause is gone": `ase::ui::populate` (run after every form that writes the
bench, Variables > Edit… among them) calls `ase::ui::nocards_again`, which asks the notice
again ONLY when the line over the bar is the notice itself; a door's refusal standing
there, or nothing, is left as it is.

**The form.** `ase::ui::chana_status_wrap`, bound to the dialog's `<Configure>`: the line's
`-wraplength` is the room between the line's left edge and the form's right edge (less the
row's padding and the label's own border, floor 120 px), and the line's grid column gets
that room as its least width, so the form holds the width it has when a sentence wraps
(first cut without the least width: the form narrowed from 667 to 597 px when the wrapped
sentence asked for less than the one line before it, and then wrapped the next sentence at
597; rows TW1 and TW3 caught it). Not before the dialog is on screen (the opening sentence
stands on one line, as before). Not while the form scrolls with the line in issue 1925's
hands (`ase::ui::fit_sentence` noted it): there the helper wraps it, as before. The
height is issue 1925's own (`ase::ui::fit_idle`, `ase::ui::fit_height`): nothing of the
`fit_*` procs changed.

## Siblings of the wrap (the brief: list them)

- Every form of Choose Analyses (tran, ac, dc, noise and the others): ONE label, cured.
  The sentences that quote a typed value are the Tran bounds of issue 1941 (`Stop time`,
  `Time step`) and every form's `This <type> analysis cannot read '<text>' as a number
  for '<field>'.` Row TW6 types 200 characters into each field of the tran, ac, dc and
  noise forms and prints each answer as a `note:` line (the dc form of the fixture asks
  for its component first, a short sentence).
- `<dialog>.opnote` and `<dialog>.note` of the same dialog already wrap (600 px).
- NOT CURED, same cause, other dialogs (a status label with no `-wraplength`):
  `ase::ui::rsel_dialog`, `ase::ui::rdel_dialog`, `ase::ui::measurements_dialog`,
  `ase::ui::load_state_dialog`, `ase::ui::saveas_browse`. Probe: in a session window open
  the dialog and `ase::ui::dialog_status <dialog> <key> [string repeat {word } 60]`, read
  `winfo width <dialog>`. Not measured here.

## The rows, and how each was seen red

Suite `tests/headless/test_ase_cosim_sentence_and_tran_wrap_1949.tcl`. Red on the
unrepaired code: `/home/analog/gbs15/R6/S/red.tcl` sources `git show HEAD:src/ase.tcl` and
`HEAD:src/ase_window.tcl` (kept in `/home/analog/gbs15/R6/S/before/`) over the loaded
ones, removes the four added procs, then sources the suite; display arm, through
`gated_xschem.sh`. Log `red_disp.log` (the last run, with the suite as handed back):
`RESULT: 15 FAILED (5 passed)`.

| row | on the unrepaired code |
|---|---|
| SC1 to SC5 | red: `invalid command name "ase::cosim_supply_why"` (what the window asks does not exist) |
| SC6 | green on both: the Command window's line is as it was (a guard) |
| SW1, SW2 | red: nothing over the status bar after the deck and the run's start, nor at its end |
| SW3 | red: nothing over the bar to quote the new text |
| SW4, SW5 | green on both (nothing stands where nothing should): guards for the lift |
| SW6 | red: no notice before the refusal and none back after it |
| SW7 | red: only the reason of issue 1938 in the line, the supply's sentence not under it |
| TW1 | red: the form did not keep its width, the sentence on one line |
| TW2 | red: the form wider than the screen, the line and `Cancel` not in view |
| TW3 | red: the form 605 px wide with the short sentence where it opened at 667 |
| TW4 | green on both: the cure closes the form (a guard) |
| TW5 | green on both: a form dragged short already wrapped its line (issue 1925's helper); a guard that this change leaves it so |
| TW6 (two checks) | red: a time step of 200 characters made the form 2393 px wide, `Cancel` off the screen; the ac, dc and noise forms narrowed from 667 to 597 px; the 200 letters quoted on one line |

## What ran (verdict lines)

Every run through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private`, one at a time.

The suite, with the tree as handed back (`run_suites.sh`: the display arm at 1920x1080, `--nogui`, and the
display arm at `AUDIT_SCREEN=1366x768x24`):

```
PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (20 checks)
RESULT: 1/1 runs passed
PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (6 checks)
         | skip: SW1 SW2 SW3 SW4 SW5 SW6 SW7 TW1 TW2 TW3 TW4 TW5 TW6 every row reads the session window or a dialog on a display (no DISPLAY)
RESULT: 1/1 runs passed
1366x768: PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (20 checks)
1366x768: RESULT: 1/1 runs passed
```

The family and the fences of COMMON.md point 15, as the LAST step, after the last change to `src/`, the
suites, the quiz bank and the issue file (`family.sh`, verdicts `family.verdict`; `disp` is the display arm):

```
disp  PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (20 checks)
disp  PASS     | test_ase_form_buttons_in_view_1925 run 1/1  RESULT: ALL PASS (28 checks)
disp  PASS     | test_ase_number_readers_1941 run 1/1  RESULT: ALL PASS (59 checks)
disp  PASS     | test_ase_op_cards_on_edited_bench_1938 run 1/1  RESULT: ALL PASS (28 checks)
disp  PASS     | test_ase_campaign_form_follows_1940 run 1/1  RESULT: ALL PASS (44 checks)
disp  PASS     | test_ase_recreate_own_window_1933 run 1/1  RESULT: ALL PASS (10 checks)
disp  PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (408 checks)
disp  PASS     | test_ase_cosim               run 1/1  RESULT: ALL PASS (342 checks)
disp  PASS     | test_ase_campaign_while_running_1939 run 1/1  RESULT: ALL PASS (22 checks)
disp  PASS     | test_ase_window              run 1/1  RESULT: ALL PASS (392 checks)
nogui PASS     | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1  RESULT: ALL PASS (6 checks)
nogui PASS     | test_issue_stamp             run 1/1  RESULT: ALL PASS (102 checks)
nogui PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks)
nogui PASS     | test_startup_quiz            run 1/1  RESULT: ALL PASS (353 checks)
nogui PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (79 checks)
nogui PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
nogui PASS     | test_ase_form_buttons_in_view_1925 run 1/1  RESULT: ALL PASS (0 checks)
nogui PASS     | test_ase_number_readers_1941 run 1/1  RESULT: ALL PASS (37 checks)
nogui PASS     | test_ase_op_cards_on_edited_bench_1938 run 1/1  RESULT: ALL PASS (26 checks)
nogui PASS     | test_ase_campaign_form_follows_1940 run 1/1  RESULT: ALL PASS (0 checks)
nogui PASS     | test_ase_recreate_own_window_1933 run 1/1  RESULT: ALL PASS (2 checks)
nogui PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (38 checks)
nogui PASS     | test_ase_cosim               run 1/1  RESULT: ALL PASS (342 checks)
nogui PASS     | test_ase_window              run 1/1  RESULT: ALL PASS (72 checks)
FAMILY-END 09:31:58
```

One thing after that run began (09:27:02): at 09:27:45 one word of a comment was taken out of the header of
`ase::ui::chana_status_wrap` in `src/ase_window.tcl` (a count nothing re-checks). No code changed. The
fences and every `--nogui` run above started after it; the display runs of this issue's suite and perhaps of
`test_ase_form_buttons_in_view_1925` had read the file before it, and this issue's suite was run again after
it (the three runs quoted first, above).

The first family run (`family.verdict.first`) had two reds, both made by this change and both cured before
the last run: row GN2 of `test_ase_dialogs` on the display arm (above), and row A9 of `test_startup_quiz`
(the explanation of the first question was 438 characters, the budget is 420; shortened to 408).

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## The lessons of COMMON.md, one by one

1. **The user's form: the wrap done, the supply in part.** `reh/start.sh` (after the
   fifth round's `R5/reh/start.sh`: the user's start line through `gated_xschem.sh`, a
   copy of their settings as HOME, a private Xvfb with openbox) and `reh/look.tcl`, at
   1920x1080 and 1366x768; records `reh/logs/s1920.txt`, `reh/logs/s1366.txt`. Tools >
   Launch ASE-L, Load State `ngspice_state1`, Analyses > Choose…, `tran` clicked, the
   stop time typed key by key, `OK` clicked. The same on both screens: the form opens
   789x520 (the line `Offered because every build of this simulator has it. Nothing was
   measured.` on one line, wrap width 642); 45 characters: 789x540, two lines; 200
   characters: 789x600, five lines, the line from x 135 to 777 of 789; a stop time of 0:
   789x520, one line; `OK` and `Cancel` in view each time (lower edge of the form at most
   620 of 768); `200u`, `OK`: the form closes, the pane reads `tran 10n 200u`.
   The supply there BY SCRIPT (their bench is no co-simulation): a variable VDD of `3.3V`
   put in the session's state in memory, the deck of a co-simulation rendered with it,
   the status changed as a run does: `Status: Running` (orange) and `Status: Ready`
   (Green) with the sentence over the bar on two text lines, in view, the window
   1047x546; the bench edited back: no line. The Command window had its `ASE: ` line.
   NOT DONE: a real co-simulation started from the menu.
2. **What changed that nobody asked for** (measured against the unrepaired Tcl in
   `before/`): see "Decisions that are the user's" 3 to 5. No other difference seen.
3. Sentences: both are in view when said (rows SW1, TW1, TW2 read the window found at the
   line's centre), wrap, and name the cure; the issue file quotes them as the suite read
   them from the product.
4. Unsaved edits: nothing here writes a file or a sheet; the rows save no schematic.
5. No fixed wait: the rows poll with a bound (`f_wait`, `f_mapped`).
6. Undo: nothing on the sheet changes.
9. **The cure followed**: Variables > Edit…, VDD `3.3`, OK (the editor's own widgets and
   OK proc): the line goes, the status word stays (row SW4); a stop time of `5u`, OK: the
   form closes, the state holds `5u` (row TW4). The state file's `vsupply` cure (edit the
   file) was not followed by hand.
10. **Neighbouring states tried** (rows): the notice through `Running`, green `Ready` and
    red `Error`; another text that is no number; the cure, then the text put back with no
    deck since (nothing); a door's refusal over the notice and an edit of the bench under
    it; a deck with no co-simulation; another design; the notice of issue 1938 standing
    too (row SW7: one line, both sentences, then the supply's alone, then none; the
    reason of issue 1938 is put in core's record by the row, not made by an edited sheet);
    the form dragged short; the forms of ac, dc and noise; 1366x768. NOT tried: two
    session windows on one bench; an entry of issue 1940 refused over the notice and
    lifted; a run under way from the menu; a campaign; a state loaded from an older file.
11. Older files: no stored or typed value is read differently.
15. Fences: see the verdict lines above.
17, 18. No refusal was added and no run is stopped.

## Decisions that are the user's

1. The window's line is the Command window's sentence without `ASE: ` and with a capital
   letter. Alternative: exactly the Command window's line.
2. The line follows the bench as it is now (gone when VDD is a plain number, before a new
   run). Alternative: stand until the next deck (the results on screen are still those of
   the 1.8 V bridges).
3. The form no longer narrows by itself (it narrowed 667 to 597 px on a shorter sentence
   before). Alternative: let it narrow and wrap at the narrower width.
4. The opening sentence is not wrapped and has its say in the opening width, as before.
   Alternative: one fixed wrap width, as the note under the form.
5. With both notices standing, one line holds both sentences, the cards' first.
6. The five other dialogs whose status line does not wrap (above): cure them the same way?

## New defects met beside the item (not cured)

- After any form writes the bench (`ase::ui::populate`, its `ase::ui::apply_theme`), the
  status segment loses the run's colour (Green or red becomes the panel's grey) while the
  word stays: seen in this suite's first run (`run1_disp.log`, rows SW3 to SW6 then read
  the colour). Issue 1940's sixth pass names the same for Load State. Not checked on the
  code before by a row of its own.

## What is left

- A real co-simulation run from the menu (lesson 1; issue file, Open 7).
- The states listed under 10 as not tried.
- A second reader.

## Files (`git status --short`)

```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_dialogs.tcl
 M tests/headless/test_ase_form_buttons_in_view_1925.tcl
 M tests/headless/test_ase_number_readers_1941.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1949-the-cosimulation-supply-sentence-stands-in-the-ase-l-window-and-the-choose-analyses-status-line-wraps.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R6-S-fix.md
?? tests/headless/test_ase_cosim_sentence_and_tran_wrap_1949.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as given.)

Time at the end: 09:32:34.
