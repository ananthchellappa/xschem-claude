# K1 fix — Choose Analyses: the form follows a field's `depends`

Item K1 of the second round (`PLAN.md`, "The second round"; issue 1919, Open 3; issue
1436). Fix agent, 6 December, 06:08 to 06:31 of wall clock (box: 40 minutes). Clone
`/home/analog/gopw` at `07a865905`, work left uncommitted. Tcl only; nothing was built.
Reference build: `/home/analog/gopa` (`ba26812d6`; `git diff --stat ba26812d6 HEAD -- src
tests` in the clone is empty, so its `src/` is the clone's before this item). Probes and
logs: `/home/analog/gbs15/K1/`.

## Before

`ase::ui::chana_show` built a row for every field of the type that is not `advanced` and
never read a field's `depends`. Measured on the reference build, display arm
(`p_deck.tcl`, log `p_deck_ref.log`): the form of `sens` opens on Mode DC with Sweep type,
Points per decade, Start frequency and Stop frequency all on screen, and they stay
whatever Mode is; noise's "Report every N points" is on screen under Advanced whether
"Per-device contributor table" is ticked or not. The suite as it was, on the reference
build's display arm: `RESULT: 1 FAILED (390 passed)`, the one red being G2sens with
`{1 1 0 1 0 Entry Entry normal}` (`base_disp_oldsuite.log`).

What the validation and the deck did before, which the item asked me to check and not to
assume: with Mode on DC and 7, 1k and 1meg in the three boxes, OK commits, the stored row
is `type sens enabled 1 out v(D) points 7 start 1k stop 1meg` and the deck line is
`sens v(D) dc`; with `abc` in the points box and the start box emptied, OK commits in
silence, the row stores `points abc`, and the deck is the same. `ase::analysis_expand`
and `ase::analysis_emit_check` both pass over a field that `ase::field_active` says is
not live. So a hidden value did not reach the deck and did not stop OK before either.

## The cure, by proc (all in `src/ase_window.tcl`)

- `ase::ui::chana_depends_apply` (new): for every field of the shown type that has a
  `depends` and a widget, asks `ase::field_active` (the reader the deck and the commit
  door use) over the row as the dialog holds it (stored row, this dialog's edits, the
  live widgets) and either puts the field's label and box back in the grid or takes them
  out with `grid remove`. The widget is kept, so what was typed is in it when the row
  comes back, and `form_get`, `chana_form_vals` and `chana_ok` read it as before.
- `ase::ui::chana_gates` (new): the fields of a type that another field's `depends`
  names.
- `ase::ui::chana_show`: calls `chana_depends_apply` once the rows are built, so a row
  stored in DC mode opens without the four rows and one stored in AC mode with them.
- `ase::ui::chana_mode_changed`: calls `chana_depends_apply` first, before its early
  return for a field that relabels nothing. A `mode` picker (`<<ComboboxSelected>>`) and
  a sweep kind's radio buttons called this proc already.
- `ase::ui::chana_field_row`: a checkbox that is a gate gets `chana_mode_changed` as its
  command (noise's "Per-device contributor table").

Nothing names `sens`: the rule is read from the catalogue through `ase::field_depends`.
Validation was not changed (item 4): what I chose is to leave `ase::analysis_emit_check`
as it is, because it already passes over a field whose `depends` does not hold, and to
hold that with rows.

## After (changed tree, display arm, `p_deck_new.log`)

`sens` opens on DC with the four rows not shown; AC shows them; DC hides them with 7, 1k
and 1meg typed; AC shows them again holding 7, 1k, 1meg; with DC chosen OK commits and
the row keeps the three values. The same for noise: under Advanced, "Report every N
points" is shown only while the checkbox is ticked.

**The deck for DC with values in the four boxes, reference build against mine:** the two
files `deck_ref.txt` and `deck_new.txt` (1048 bytes each) differ in the four lines that
carry the run's own scratch folder (`.scratch/_ase_dialogs_<pid>`); with that pid masked
they are the same bytes (`cmp deck_ref.norm deck_new.norm`, same md5). The second pair
(a word that is no number in the hidden points box) is the same bytes too
(`deck_ref.norm2`, `deck_new.norm2`).

## Rows (`tests/headless/test_ase_dialogs.tcl`)

- **DEP1** (both arms): every field of every analysis of every simulator that has a
  `depends`, with its gate, the value and the gate's kind. Today: noise `ptssum` on
  `contributors 1` (bool), and sens `sweep`, `points`, `start`, `stop` on `mode ac`
  (mode).
- **G2sens**, first row, rewritten: reads what is shown (`winfo ismapped` of the box and
  of its label, through the helper `g2s_seen`), after a bounded wait for the dialog
  itself to be mapped: Output, Parameters and Mode shown, Mode on DC, the four not shown.
- **G2sens**, new: the mode changed with the form open (AC shows, DC hides, AC shows);
  the typed values are kept while hidden and come back; DC with the four hidden boxes
  filled commits, the deck is the same bytes as with them empty, the row keeps them;
  reopened on DC the rows are not shown and AC shows them holding what the row kept; OK
  in AC writes `sens v(D) r*:r m*:vth0 ac dec 7 1k 1meg` and the form reopened on that
  row shows the four at once; a hidden box holding `abc` and another emptied do not stop
  OK, no error sentence is echoed and the deck is unchanged; the same word, once AC shows
  its box, is refused by the box's caption.
- **G2dep**, new: noise, Advanced open, "Report every N points" follows the tick.

**Red first.** The new suite on the reference build, display arm
(`red_before_disp_final.log`): `RESULT: 4 FAILED (396 passed)`. Red: G2sens "selecting
sens shows ..." (`{1 1 1 1}` where `{0 0 0 0}` is expected), G2sens "a change of the mode
..." (`{{1 1 1 1} {1 1 1 1} {1 1 1 1}}`), G2sens "reopened on the DC row ...", G2dep
(`{{1 1} {1 1} {1 1}}`). The other new rows are green on the reference build and cannot
be red there: they hold what was true before and must stay true (DEP1 reads the
catalogue; kept values; the same deck; an OK that is not stopped). Without a display the
reference build reads `ALL PASS (38 checks)` (`ref_nogui_final.log`).

**Each guard taken out, in memory** (`mut.tcl` redefines one proc in the session and then
sources the suite; no file of the clone is touched; `mut.out`, `mut_M*.log`):

- M1, `chana_depends_apply` destroys the box where it should take it out of the grid:
  `2 FAILED (379 passed)`. The suite is red through its section guards, not through a
  row of its own: `GT0 ... RAISED:invalid command name ".ase5.chana.form.points"` (the
  row that types into the box met no widget, and the rest of the section did not run)
  and `GO0 section GR6 ... ".ase7.chana.form.ptssum"`. A kept widget is therefore held,
  by a raise; the row "what was typed ... is kept" was not reached.
- M2, `chana_show` without its call: `2 FAILED (398 passed)`, G2sens "selecting sens
  shows ..." and G2sens "reopened on the DC row ...".
- M3, `chana_field_row` gives the checkbox no command: `1 FAILED (399 passed)`, G2dep.
- M4, `chana_mode_changed` without its call: `4 FAILED (396 passed)`, G2sens "a change
  of the mode ...", "reopened on the DC row ...", "the same word, once AC shows its box
  ...", and G2dep.
- M5, not my code but the guard the item leans on, `ase::field_active` answering 1 for
  every field: `11 FAILED`, among them G2sens "DC with the four hidden boxes filled ...
  the deck is the same bytes" and "DC with a hidden box holding a word that is no number
  ... OK commits, says nothing". So the two rows that could not be red on the reference
  build do turn red when a hidden value reaches the deck or the commit door.

## Suites (changed tree, all through `run_suites.sh`, one at a time, `nice -n 15 ionice -c 3`)

`test_ase_dialogs`: display arm `ALL PASS (400 checks)` three runs of three on the final
tree (`chain.out`), and three of three before I took two unexercised arms out of
`chana_field_row` (see "Faults"); without a display `ALL PASS (38 checks)`.
`test_startup_quiz`: 327 without a display, 412 on the display arm, both after the last
change. Suites that name a proc I changed: `test_ase_dc_param_sweep` 73 (display) and 59
with one skip (without), `test_ase_core` 695 and 695, `test_ase_trnoise_1466` 89 and 89,
`test_ase_conv_gui_1460` 105 and 45, `test_ase_optsheet_1441` 105 and 72. Because the
registration moved: `test_registered_banner_1626` 10 and 10, `test_no_untitled_litter`
21 and 21, `test_suite_watchdog_1403` 40 (without a display), `test_issue_stamp` 102
(without). All `PASS` (`chain1.out`, `chain.out`).

**Registered on the display arm:** `headless/test_ase_dialogs` is in `dcases` of
`tests/run_regression.tcl`, before `headless/test_no_untitled_litter`, which is still the
last entry of both lists. Started as the driver starts a display case, with the stand-in
`/home/analog/gbs15/E/e_t1.sh d /home/analog/gbs15/K1/list_d.txt <tag> 600` under a
private `xvfb-run -n 385` (tags `K1` and `K1b`, results `/home/analog/gbs15/E/e_t1_K1.txt`
and `e_t1_K1b.txt`): `T1-PASS banner=1 died=0 selfskip=0 skips=0`, `ALL PASS (400
checks)`, 31.9 s and 28.2 s at a load of 7 to 9. That is the wall-clock cost the comment
in `run_regression.tcl` asks for. The full regression was not run.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `wc -m CLAUDE.md`:
39991. `git status --short`: the seven files below modified, this receipt and
`CREW_BRIEF.md` untracked, no `~` file. `info complete` is 1 for the four Tcl files.

## Files

`src/ase_window.tcl`, `src/startup_quiz_bank.tcl`, `tests/headless/test_ase_dialogs.tcl`,
`tests/run_regression.tcl`, `doc/claude/specs/ase_l.md` (the paragraph under "Choose
Analyses dialog"), `doc/claude/issues/1919-*.md` (stamp `open=9` to `open=8`; "Not
registered, and why"; Open 3 marked closed with what was built; one clause under item
13), `doc/claude/issues/1436-*.md` (a paragraph at its head: the G2sens half is decided
and built, the GG9 half is as filed).

## Sentences the user reads

No message of the product is new or changed; no label changed. New, in the tip of the
day (topic "ASE-L analyses", a new topic because "ASE-L" and "ASE-L window" hold six
each; id `sens-ac-boxes-follow-mode`, true/false, answer true):

Question: "In ASE-L's Choose Analyses, the sweep boxes of a sensitivity analysis (Sweep
type, Points per decade, Start frequency, Stop frequency) are on the form only while its
Mode is AC."

Explanation: "A DC sensitivity has no sweep, so with Mode on DC the four boxes are not
offered and the line reads sens <output> dc. Choose AC and they appear, holding what you
typed before. What a hidden box holds never reaches the netlist and never stops OK. Under
Advanced, noise's Report every N points follows the Per-device contributor table box in
the same way."

## Decisions that are the user's

1. **Noise changed too.** Reading `depends` generally means "Report every N points"
   (under Advanced) is now shown only while "Per-device contributor table" is ticked.
   The item named `sens`; this is the other field of the catalogue with a `depends`.
2. **A hidden box's value is still written to the bench**, as it was when the box was
   always shown, a word that is no number included (`points abc` is stored with Mode on
   DC and refused, by the caption "Points per decade", the next time AC is chosen and OK
   pressed). The other choice is to refuse or drop it at OK; not taken, the item says
   "as before".
3. **A look is owed.** The dialog gets shorter and taller as the rows go and come. No
   suite judges how that looks; I did not file a `look` (the ledger is the driver's).
   Steps: ASE-L, the Analyses button of the strip, the cell `sens`, Mode AC, then DC.
4. **A gate the user types into is followed only at the next build of the form.** The
   two kinds of gate that exist (a `mode` picker, a checkbox) and a sweep kind's radio
   buttons move the form at once. No field depends on a typed box today; DEP1 shows a
   gate's kind, and the comment beside it and the spec say what to add.

## What is left

- The precondition banner under the form (`ase::ui::chana_note`) is not repainted on a
  Mode pick of `sens` (only a sweep kind repaints it). Not looked into: whether any
  precondition of `sens` depends on the mode.
- The header of `tests/headless/test_ase_dialogs.tcl` and a comment in
  `tests/run_regression.tcl` still carry dated check counts of earlier stages; I added a
  dated note and left the history as it is.
- Row GG9 of issue 1436 (the capability cache) is not this item; it was green in every
  run here.

## New defects seen

- **Not mine, in this clone while I worked:** three folders
  `tests/headless/.scratch/_vabort_3601239`, `_vabort_3617447` and `_vabort_3634744`
  (git-ignored) appeared between 06:23 and 06:28, written by runs of `/home/analog/gbs15/D/v_abort_small.tcl` or
  `v_abort_min.tcl` (the probes of issue 1919, Open 1 and 7) that I did not start; the
  first two pids are gone and the folders stayed. The driver-shaped run `K1b` lists their files
  under `NEW:` for that reason. I left them.
- None in the product.

## Faults of my own

- I first wrote two more arms in `chana_field_row` (a `<KeyRelease>` call for an entry
  gate and for an editable picker) that no field of the catalogue exercises and no row
  held, and took them out; the first three display runs and the first driver-shaped run
  (`K1`) were on the tree with those arms, so I ran the three display runs, the run
  without a display, the quiz on both arms and the driver-shaped run again on the final
  tree.
- I edited `src/ase_window.tcl`, the spec and the suite's comments while the queue of
  suites was running (by an atomic rename, so no run read half a file); the run `K1`
  lists two of those edits under `NEW:`. The final runs were started after the last
  change to `src/` and to the suite.
- The reference runs wrote their scratch under the clone's `tests/headless/.scratch`
  (the suite file is the clone's), not under `/home/analog/gopa`; it was removed by the
  suite at exit. `git -C /home/analog/gopa status --short` shows only its own marker file.
