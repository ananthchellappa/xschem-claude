# R15-Y2: ASE-L's transient form gains `Accuracy` (`conservative`, `moderate`, `liberal`), issue 2333

Builder's receipt, written 16 December 2026. Copy: `/home/analog/g15y` (a linked worktree at
`9c7e6f271`, the commit of item Y1), nothing committed. Probes, logs, pictures:
`/home/analog/gbs15/R15/Y2/`. Issue file:
`doc/claude/issues/2333-ase-l-transient-accuracy-conservative-moderate-liberal.md`. Suite:
`tests/headless/test_ase_accuracy_preset_2333.tcl` (in both lists of `tests/run_regression.tcl`).

**Procs added** (`src/ase.tcl`): `ase::preset_word_ok`, `ase::preset_fields`, `ase::preset_any`,
`ase::preset_facts`, `ase::preset_answer_kept`, `ase::preset_answer_for`,
`ase::preset_answer_run`, `ase::preset_rows`, `ase::preset_chosen`, `ase::preset_default`,
`ase::preset_card_word`, `ase::preset_row_offences`, `ase::preset_refusals`,
`ase::preset_lines`, `ase::preset_rule_says`; in the adapter
`ase::backend::ngspice::preset_lines` and `ase::backend::ngspice::preset_card_word` (both
registered as hooks of the same names). (`src/ase_window.tcl`): `ase::ui::chana_features`,
`ase::ui::chana_choice_row`, `ase::ui::chana_field_under`, `ase::ui::chana_choice_tip_text`,
`ase::ui::chana_choice_tip_motion`, `ase::ui::chana_choice_tip_attach`,
`ase::ui::preset_summary`.

**Procs changed** (`src/ase.tcl`): `ase::analysis_door_offences` (one more kept token,
`preset`), `ase::analysis_emit_check` (a row's words are checked with the bench),
`ase::preflight_gate`, `ase::campaign_run`, `ase::campaign_rerun` (the executable is asked
before the door, only for a bench with a word), `ase::backend::ngspice::analysis_types` (the
transient's sixth field), `ase::backend::ngspice::render_deck` (the last check; the two lines
round the analysis), the adapter's registration (two hooks). (`src/ase_window.tcl`):
`ase::ui::choose_analyses` (the one question of an opening), `ase::ui::chana_field_row` (the
arm `choice`), `ase::ui::chana_show` (a row for the line under a field),
`ase::ui::form_is_absent` (a `choice` at its default is absent), `ase::ui::arg_summary` (the
word behind the line), `ase::ui::gopt_tip_text` (the executable's sentence),
`ase::ui::gopt_ask` (asks for a bench with a word). **None of item Y1's procs is changed.**

## What is built

### (a) The row
Analyses > `Choose…`, `tran`: `Accuracy` under `Stop time`, three radio buttons side by side
named by the words, exactly one chosen, `moderate` for a new transient and for every transient
saved before. The tool tip (on the label and on each button) says what the row is and "what
Spectre calls errpreset", the words and the default, the executable's two sentences as it
prints them, and where the word goes. The words, the default and the two sentences are read
from the executable's answer (`option.accuracy.words`, `option.accuracy.default`,
`option.reltol.rule`, `option.method.rule`) through `ase::feature_get`; none of them is
evaluated; ASE-L holds no copy of a figure.

### (b) `moderate` writes nothing
No key in the stored row (`ase::ui::form_is_absent`), no line in the deck
(`ase::preset_lines`). Another word is a key `accuracy` of the transient's own row. In the deck
it is the simulator's `option` command above that transient's own lines in the
control block (its noise lines, checkpoint lines and verbatim block, where it has any, stand
between the command and the `tran` line), and after the transient's block the option is put back: to the word the deck's
own lines give it (a `.option accuracy=…` line of the schematic, a row of the bench's options)
where there is one the executable states, to the default otherwise
(`ase::preset_card_word`, `ase::backend::ngspice::preset_card_word`).

Measured over all states of the tree's benches that `test_corpus_files` lists (104 files):
the serialized text, the saved file and the deck over one fixed netlist, on the Tcl of the
commit before and on mine: both outputs 410,542 bytes, `cmp` silent; 104 decks rendered, no
program started, the word `accuracy` in none. (`/home/analog/gbs15/R15/Y2/cmp/`; made at
10:30, before card C4, and not made again: "What I ran".)

### (c) Only where the executable says it has the option
`ase::feature_is <answer> capability.accuracy`. Elsewhere the row is there, greyed, shows
`moderate`, and one wrapped line under the row says why: `Accuracy: ` and then the sentence of
`ase::feature_why_not` as it comes. The same sentence is in the tool tip.

A bench that holds another word and meets such an executable: the form shows the stored word,
greyed and chosen, and `moderate` is the one button that can be pressed. `OK` of the form (for
an enabled transient), Run, Netlist and Run, the export and both campaign doors refuse, before
anything is written or started, in one sentence (the transient's handle, the word, the
executable's file, both cures). The deck itself refuses too (`render_deck`), for a caller that
reaches it past the door. The sentences are in the issue file as the product prints them.

Two words for one option: a row `accuracy` among the bench's options with another word than
the transient's is refused with one sentence naming both places.

### (d) The Analyses list
`tran 1n 10u  + accuracy=conservative` (`ase::ui::preset_summary`, behind
`ase::ui::arg_summary`); nothing for `moderate`.

### (e) Simulation > Options, tab Global
While an enabled transient holds a word that is not the default, the tool tips of `reltol` and
`method` gain one line: which analysis, which word, where it was chosen, and the executable's
own sentence (`ase::preset_rule_says`). No shown figure, origin or check moves: rows U12 and
U13 compare the tips and the fields with the ones of before.

### The executable is asked once per opening
`ase::ui::choose_analyses` asks (through `ase::preset_answer_for`, with the SESSION's choice of
simulator applied for the question and put back) and keeps the answer for the form's life. A
form built again, a tool tip, the Analyses list, `OK` and the options form read what is kept.
A run's door and the deck ask only for a bench that has an enabled row with a word. Rows Q1 to
Q4, U3, U8, U9, U21 count the starts with a stand-in that notes each one.

### How the word reaches the simulator, and the proof that it acts
Measured by hand first (16 December 2026, files in `/home/analog/gbs15/R15/Y2/m/`), one deck
with a diode and an RC, `tran 1 200`:

| executable | the line | what it says | time points |
|---|---|---|---|
| stock ngspice (`/usr/bin/ngspice`) | card or command, any word, a bad word too | not one word, status 0 | 328 with and without |
| an earlier build of the fork, with no switch `--features` and no such option (measured at 10:10 on 16 December; a build of that kind stands at `/home/analog/gbs15/R9/simbin/ngspice`) | the same | not one word, status 0 | 319 with and without |
| the staged build that answers `--features` | `option accuracy=conservative` above `tran` | `Note: accuracy=conservative: reltol=0.0001 method=gear maxstep=1` | 620 |
| the same | `moderate`, or no line | no note | 319 |
| the same | `option accuracy=liberal` | `Note: accuracy=liberal: reltol=0.01 method=trap maxstep=4` | 150 |

On that build: the operating point's and the AC analysis's figures are the same before the
command, after it and without it; the command holds over a `.option` card of the deck for that
transient (card `liberal`, command `conservative`: 620; card `conservative`, command
`moderate`: 319); the word holds across `stop after` and `resume`; a bad word prints `Error:
option accuracy: 'fast' is none of conservative, moderate, liberal; the option is left as it
was`. That is why the word is the COMMAND above the transient and not a card: a card would
hold for every transient of the run, and the command serves each transient by itself.

Section P of the suite makes the same runs through ASE-L (`ase::run_deck`) on every run where
an executable states the option, and prints the counts (`note: P1 …`).

### Papers
The issue file (stamp line, `tclsh tests/headless/issue_stamp.tcl` below); the spec
`doc/claude/specs/ase_l.md` gains the section "One word that stands for a set of the
simulator's options (issue 2333)" and the last sentence of the section before it is brought up
to date; `doc/claude/TEST_LESSONS.md` gains one lesson with six points; one tip-of-the-day
question `ase-tran-accuracy-word` (multiple choice, topic `ASE-L simulator options`, which
held two and holds three) with a proof of seven parts. `NUMBERING.md` is not touched (the
number was held for this item).

## In your form (rehearsed, not driven by a real pointer or keys)

Scripted, off screen (a private Xvfb with openbox), the form's own entry procs invoked, a small
bench of the suite, the real executables; at 1366x768 and at 1920x1080. Record:
`/home/analog/gbs15/R15/Y2/look/look_1366x768.txt`, `look_1920x1080.txt`, eighteen pictures
`look/<size>_<what>.png`. At 1366x768:

- stock ngspice: the form 667x523, `OK` and `Cancel` whole on the screen; with `Advanced` open
  667x598, `OK` at y 684; dragged to 260 high, `OK` and `Enable` in view. The row greyed, the
  line under it three lines high inside the form's width.
- stock, a stored `conservative`: `conservative` greyed and chosen, `moderate` live, `OK`
  refused with the door's sentence in the form's status line (wrapped, buttons still in view);
  `moderate` and `OK`: the form closes, no offence left.
- the staged build: the form 667x449, three live buttons, one start for the opening; the
  Analyses list `tran 1n 10u  + accuracy=conservative`; the Options form 787x528 with `OK` in
  view; the tips of `reltol` and `method` carry the sentence. The widest tip line is 1305
  pixels in the balloon's font (the screen is 1366).

**Not driven in your form:** your start line and a bench of yours; a real pointer over the row
(the balloon itself: its text and its bindings are rows U4, U5, U18, its picture is not
taken); the campaign doors (rows drive `ase::campaign_refusals`' road through the kept
offences, not the Campaign window); Windows.

### Look cards (typed as you type them)

(Rewritten in the repair pass: the entry's name, the button's label, and which build is the
everyday one. Since 10:34 on 16 December a bare `ngspice` and your link are the newest build,
so the row is LIVE with no choosing.)

1. Start xschem as you do, open a bench with a transient, Tools > `Launch ASE-L`. In the ASE-L
   window Analyses > `Choose…`, press the button `tran`: the row `Accuracy` shows three
   buttons, `moderate` chosen. Rest the pointer on the word `Accuracy`: the balloon names
   errpreset and gives the executable's own sentences, each beginning with the executable's
   file (three with your everyday build: for reltol, for method, and a long one for accuracy
   about the largest time step), and a last sentence that says the word in force is put back
   after the transient.
2. Press `conservative`, then `OK`. The Analyses list of the ASE-L window shows `+
   accuracy=conservative` behind the transient. Simulation > `Netlist and Run`. In the log: a
   line that begins `Note: accuracy=conservative`.
3. Simulation > `Options…`, tab `Global`: rest the pointer on `reltol`, then on `method`: each
   balloon has a line that begins "The tran analysis".
4. For an executable without the option: Setup > `Simulators…`, `Add…`, type a name at
   `Name:` and `/usr/bin/ngspice` (the stock one) at `Program:`, `OK`, and choose that name
   under `Use this one:`. Analyses > `Choose…`, `tran`: the row is grey, `conservative` is marked, a line
   under the row says why. Press `OK`: refused, the sentence is in the form and ends "or
   choose moderate for Accuracy". Press `moderate`, `OK`: accepted. (Or `Cancel`, and under
   `Use this one:` choose what was there before: the word is still stored and the row live.)

## The suite, and how each row was seen red

`tests/headless/test_ase_accuracy_preset_2333.tcl`. Sections: F (what a row offers, from
answers as text), S (stored), D (deck lines), N (not offered: refused before anything is
written; the stock simulator measured), T (two words), Q (asked once), O (the corpus states),
P (real runs on an executable that states the option; one `skip:` line where none is found),
U (a display: the form, the Analyses list, the tab Global; one `skip:` line without a
display).

**How red was seen.** The whole suite was run with `XSCHEM_SHAREDIR` set to a share folder
that holds the Tcl of the commit before for `ase.tcl` and `ase_window.tcl`
(`/home/analog/gbs15/R15/Y2/before/`, links for the rest): `--nogui` 32 FAILED (16 passed),
display 33 FAILED (17 passed) (`red_nogui.*`, `red_disp.*`). On the display arm section U
raised at its second row on that code (`invalid command name ".ase4.chana.form.laccuracy"`),
so the rows U2 to U25 were seen red together as one raise, not one by one.

**Rows that were green on the code before**, and why they stand: S2 (no template spends the
field), D3 and D5 (nothing written: the claim is that it stays so), N5, N7, N8 (the state and
the cure), N11 (the stock simulator's own behaviour: an instrument), T2 to T5 (no offence
cases), Q1, Q2 (no start: stays so), O1 (the corpus was read), P1 and P4 (runs end; other
analyses untouched), U1. They are controls: each has a red sibling in its section.

**Rows D10 to D13 and P7** (what is put back after the transient) were written before their
code and seen red on the tree as it stood then: see "What I ran".

## What I ran

**Read this first: the last list was not run.** After the family I queued 17 more runs (my
suite's three arms and six of the nine named runs once more, because the tree's text was
edited while they ran; the fences). The guard held that list from 11:25:05 to 13:00:10 (load
16 to 31, the work of other sessions); nothing of it started, and I stopped my own waiting
runner (TaskStop). **Not run by me: `test_issue_stamp`, `test_home_isolation`,
`test_startup_quiz` (both arms), `test_registered_banner_1626`, `test_selflog_grep_guard`,
`test_no_untitled_litter`, `test_ase_saved_results_1705`**, and the second runs named below.
The list is `/home/analog/gbs15/R15/Y2/fences_list2.txt` (lines 2 to 18), the runner
`family.sh` beside it.

Every start behind `sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3`, one at
a time, `TMPDIR=/home/analog/t15/y`, as `env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui|--logdir] <suite>` from the copy's root. The last edits by the
files' own times: `src/ase_window.tcl` 10:49:45 (the tool tip's third sentence: "and moderate
is put back after it" became "and taken back after it"), `src/ase.tcl` and my suite 10:50:22
(three comments and the suite's header; no code). Logs: `/home/analog/gbs15/R15/Y2/` (`fam/`
per run, `family_res2.txt` one line per run).

**My suite**, with all of the code that is in the tree but BEFORE the tool tip's sentence
changed (logs dated 10:49:27 to 10:49:31, `family_res2.txt` lines 1 to 3); no row quotes the
words that changed; the runs after the edit are in the list that was not run:

| arm | verdict line |
|---|---|
| `--nogui` | `RESULT: ALL PASS (53 checks)` |
| display | `RESULT: ALL PASS (78 checks)` |
| `--logdir` | `RESULT: ALL PASS (78 checks)` |

The one `skip:` line on `--nogui` is `U1..U25` (no display). No `skip:` for section P on any
arm: the real runs were made on
`/home/analog/dev/ngspice-ver_55/build-ver_55/stage/bin/ngspice` (`note: P1 time points on
build-ver_55: conservative 620, moderate 319, no word 319, liberal 150`), and section N on the
stock `/usr/bin/ngspice` (`note: N11 … without the line 3.280000e+02 time points, with it
3.280000e+02`).

**Seen red.** The first build's rows: on the Tcl of the commit before (above). The rows of
what is put back: the suite with D10 to D13 and P7 added, on the tree before their code
(`red2_nogui.log`): `RESULT: 4 FAILED (49 passed)`: D10, D11, D13, P7 red; D12 green (a
control: the default is put back for a word the executable does not state). After the code:
53 on `--nogui`.

**The three suites the brief names**, three arms each. The time is the log's; a run that
ended before 10:50:22 ran on a tree whose comments (and, for the first, tool tip sentence)
were edited after it:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_features_switch_2332` | ALL PASS (83 checks), 10:49:44 | ALL PASS (91 checks), 10:49:57 | ALL PASS (91 checks), 10:50:12 |
| `test_ase_global_options_2283` | ALL PASS (123 checks), 10:50:17 | ALL PASS (206 checks), 10:50:29 | ALL PASS (215 checks), 10:50:41 |
| `test_ase_simcaps_0948` | ALL PASS (211 checks) | ALL PASS (211 checks) | ALL PASS (211 checks) |

**The family**: every registered suite whose text names a proc I changed, on the arm it is
registered for (63 suites on `--nogui`, 57 on a display; the list is `family_list1.txt`, made by
`lists.tcl`), plus the nine runs above and my suite's three: 126 runs, started 10:49:25,
ended 11:20:33 (`family_res2.txt`). **125 ended `ALL PASS` with status 0; one was cut:**
`test_ase_plot_outputs` on the display arm, `TIMEOUT … (after 200s)`, while the machine's
load was 16 to 19 from another session's work (its `--nogui` arm: `ALL PASS (131 checks)`).
Run again once, alone at the head of the last list, under the same load: `ALL PASS (295
checks)` in 188 s (`family_res3.txt`). It is slow on a loaded machine and near its 200 s
limit; I did not measure it on the code before (that run was to follow and was held too), so
"my change does not slow it" is reasoned, not measured: the suite names `ase::run_deck`, and
on that road my code starts no program for a bench without a word (rows Q1, Q2).

A first go of the same list (10:33 to 10:41, `family_res1_first_go.txt`, logs `fam1/`) was
stopped by me after 77 runs when I decided to build card C4; it had found the two rows I then
turned (`test_ase_core` GR8, `test_ase_trnoise_gui_1467` NS1) and nothing else red. Both
suites are green in the second go on both arms (`test_ase_core` 698 and 698,
`test_ase_trnoise_gui_1467` 19 and 65).

**Fences: NOT RUN** (held by the guard, above). What stands in their place, and it is less:
`tclsh tests/headless/issue_stamp.tcl` (below) for `test_issue_stamp`; `check_lists.tcl`
(below) for the registration; the quiz question's proof read part by part against the text of
the procs it names (each quoted piece is in the body named), and `startup_quiz::validate`'s
rules read against the entry (a multiple choice of kind `howto`, four options, `ok 0`); my
suite adds no script that starts xschem and prints `OVERALL: ok (<n> checks)` before a last
`RESULT:` line. **The before/after byte comparison of the corpus was made before card C4 and
was not made again**; row O2 (no state gains the key, no start) ran green after it, and C4
reads the deck's text only for a row that writes a line.

**Checkers:** `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
`git merge-base --is-ancestor ee873322f HEAD`: status 0 (and the same against `fluid-editing`
of the main tree, read only); `tclsh /home/analog/gbs15/R15/check_lists.tcl
/home/analog/g15y`: `terminators: 2 (want 2)`, `hcases: 584 entries,
last=headless/test_no_untitled_litter, dups=0`, `dcases: 571 entries,
last=headless/test_no_untitled_litter, dups=0`, `quiz: complete=1 questions=612`, `stray
entries outside the lists: 0`; `info complete` is 1 for `src/ase.tcl`, `src/ase_window.tcl`,
`src/startup_quiz_bank.tcl`, my suite and the two suites I turned.

**Not run:** the whole regression (the driver's); `full_audit.sh`; any run on a screen of
yours.

## Files changed (`git status --porcelain`)

     M doc/claude/TEST_LESSONS.md
     M doc/claude/specs/ase_l.md
     M src/ase.tcl
     M src/ase_window.tcl
     M src/startup_quiz_bank.tcl
     M tests/headless/test_ase_core.tcl
     M tests/headless/test_ase_trnoise_gui_1467.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2333-ase-l-transient-accuracy-conservative-moderate-liberal.md
    ?? doc/claude/left_1915_batch/receipts/R15-Y2-fix.md
    ?? tests/headless/test_ase_accuracy_preset_2333.tcl

## Join

Shared procs I changed, for whoever joins this with the items beside it: in `src/ase.tcl`
`ase::analysis_emit_check` (one catch block inside `if {$state ne {}}`),
`ase::analysis_door_offences` (the token list), `ase::preflight_gate`, `ase::campaign_run`,
`ase::campaign_rerun` (one line each), `ase::backend::ngspice::render_deck` (three places: the
refusal after the `rcref` block, the lines after `supprepre`, the lines before `supprepost`),
`ase::backend::ngspice::analysis_types` (the transient's field list and a comment section),
the `::ase::register_backend ngspice` dict (two entries); in `src/ase_window.tcl`
`ase::ui::choose_analyses`, `ase::ui::chana_field_row`, `ase::ui::chana_show`,
`ase::ui::form_is_absent`, `ase::ui::arg_summary`, `ase::ui::gopt_tip_text`,
`ase::ui::gopt_ask`. `tests/run_regression.tcl`: one line in each list, before
`test_no_untitled_litter`.

**For the item that brings the temperature schedule into the same form:** `ase::ui::chana_show`
now counts a grid row for a field that has a line under itself (`ase::ui::chana_field_under`
answers 1). A second field with a line under it uses the same proc; the form's row counter is
no longer "one per field". The answer of the opening is `dlg($key,anfeat)`
(`ase::ui::chana_features`): a second gated field reads it and must not ask again.

**A throwaway backend in a suite that borrows the transient's entry** must borrow the hook
`preset_lines` too, or the schema names the field (`badspentby`, `fieldunused`): see the turned
row below.

### Rows of other suites I turned, and why

- `test_ase_core` GR8: the pinned list of declared kinds gains `choice` (a deliberate new kind,
  not a number; the comment above the row says why it is neither `mode` nor `sweepkind`). The
  row was red with my field and the old list.
- `test_ase_trnoise_gui_1467` NS1: its throwaway backend `zzq` takes the transient's entry of
  ngspice and registers a few hooks; it now registers `preset_lines` as well, as it does
  `si_suffixes`. The expected value is unchanged. The row was red before the hook was added
  (`{tran badspentby preset_lines} {tran fieldunused accuracy}`).

## Confirm cards (asked; chosen; the other option; how to undo)

**C1. Three buttons, not a drop-down.** Asked: one row with the three choices, exactly one
chosen. Chosen: three radio buttons side by side, as ADE-L's transient form shows its
`Accuracy Defaults (errpreset)` and as the DC form here asks what to sweep. The other option: a
read-only drop-down, as the AC form's sweep kind. To undo: in
`ase::backend::ngspice::analysis_types` the field's `kind` would have to be given a drop-down
arm in `ase::ui::chana_choice_row`; say so and it is one proc.

**C2. The row is in the basic part, under `Stop time`.** Asked: one row in the transient form.
Chosen: always in view. The other option: behind `Advanced`, with `tstart`, `tmax` and `uic`.
To undo: add `advanced 1` to the field's descriptor.

**C3. The word is the `option` command above the transient, and the option is put back after
it.** Asked: "written as an option where the simulator reads it for THAT transient". Chosen:
the command in the control block, measured to act and to leave the operating point and the AC
analysis alone; two transients with two words are both served. The other option: a `.option`
card of the deck, which holds for every transient of the run and would need a refusal for two
words. To undo: the adapter's hook `preset_lines` decides the lines.

**C4. What is put back is what the deck's own lines say, where they say something.** Asked:
"written as an option where the simulator reads it for THAT transient" (the brief), which
says nothing about what holds after it; the case was found while reading my own tool tip
against the code. Chosen: after the transient the
option goes back to the word of the last `.option accuracy=…` line of the deck outside a
subcircuit and a command block (the schematic's line, or a row of the bench's options), if the
executable states that word; else to the default. So a transient left at `moderate` runs as
the schematic's line says wherever it stands in the run. The other option: always the default
(simpler; a later transient would then run `moderate` beside a schematic line that says
`liberal`, with no word). To undo: `ase::preset_lines` without its last argument.

**C5. The greyed row says why on a line of its own under the row.** Asked: "with the one
sentence of `ase::feature_why_not`". Chosen: a wrapped line under the row (and the same in the
tool tip), because a reason only in a balloon is not seen by somebody who does not rest the
pointer there. It costs three text lines of the form's height with the stock executable (the
form still fits 1366x768 with `Advanced` open). The other option: the tool tip alone. To undo:
`ase::ui::chana_field_under` returns 0.

**C6. A stored word on an executable without the option: shown, greyed, and only `moderate`
can be pressed.** Asked: the row greyed and showing `moderate` where not offered. Chosen: for
a row that HOLDS another word the form shows what is stored (it does not show `moderate` for a
bench that says `conservative`), and leaves the cure pressable. The other option: show
`moderate` and drop the stored word at `OK` without a word. To undo: one condition in
`ase::ui::chana_choice_row`.

**C7. The refusal rides the door of the kept offences, and `OK` of the form refuses too.**
Asked: "a run of it is refused at the door with one sentence". Chosen: the token `preset`
among the offences the door keeps, so Run, Netlist and Run, the export and the campaigns
refuse in the same sentence, before anything is written; and `OK` of the form of an ENABLED
transient refuses with it, because that door checks a row with the same proc. A transient
that is switched off is not refused anywhere. The other option: let `OK` pass and refuse only
at Run. To undo: say so; it is a condition in `ase::analysis_emit_check`.

**C8. The Analyses list shows `  + accuracy=<word>`.** Asked: "shows the preset in the
transient's line when it is not `moderate`". Chosen: the spelling the list already uses for a
noise table and a verbatim block (two blanks, a plus). The other option: the bare word behind
the times, as ADE-L does. To undo: `ase::ui::preset_summary`.

**C9. On the tab Global the executable's sentence is in the field's tool tip.** Asked: the
fields "say what the preset does … only while an enabled transient has a non-default preset;
no shown default or check changes". Chosen: one line in the tip of `reltol` and of `method`,
where that tab's own rule sentences already stand; nothing visible on the tab moves. The other
option: a visible line under each of the two fields. To undo: the block in
`ase::ui::gopt_tip_text`.

**C10. An executable that states another default.** Asked: default from
`option.accuracy.default`. Chosen: the form starts with ITS default, that word is the one not
stored and not written, and `moderate` is then a word like another. The other option: always
treat `moderate` as the word that writes nothing, whatever the executable states (a bench left
alone would then get a line with an executable whose default is another word). To undo: in
`ase::preset_facts` take the default from the descriptor only.

**C11. No answer in time at a run's door refuses the run** (rewritten in the repair pass to
what is built after the ruling on it). Asked: nothing for this case. Chosen: the door asks a
second time by itself, once; if that gives no answer either, the run is refused with the
moment's own words and one cure, `press Run again` (`do it again` at the export and the
deck's display). It does not advise giving the word up. "Not asked yet" holds nothing against
a row. The other option: run and trust the stored word. To undo: the moment's arm in
`ase::preset_row_offences`.

**C12. The word goes into the deck in the letters it is stored in.** Asked: nothing for this
case. Chosen: `Conservative` in a state written by hand is written as it is (the simulator
takes capitals); the default is told in any letters. The other option: write the executable's
own spelling of the word (the deck would then differ from the state in letters). To undo: in
`ase::preset_lines` hand the hook the word of the facts' list instead of the stored one.

## Decisions that are the user's

**D1. Should the handle grid of the Choose form and Analyses > List show the word too?**
Today only the Analyses list of the session window does. Choices: leave it (my
recommendation: those two are lists of handles); show it in both.

**D2. A line `.option accuracy=…` in a schematic and the form's `moderate`.** As built the
schematic's line holds for a transient left at `moderate`, and the form's word holds over it
for a transient that has one. So with such a line the form cannot ask for `moderate` for one
transient. Choices: leave it (my recommendation: `moderate` means "nothing written"); or a
fourth state "as the schematic says" beside the three words.

## Gaps I know of

- **The deck preview of Simulation > Options** does not show the two `option` lines round the
  transient (`ase::opt_preview` is not touched). The written deck has them.
- **A `.control` block of the schematic that sets the option, and a file the netlist
  includes, are not read** for what is put back (as the tab Global does not read them). A
  bench that sets the option there and also in the form gets the default put back.
- **`ase::preset_default` reads the simulator choice in force**, not the session's own, in
  `ase::ui::form_is_absent` and `ase::ui::arg_summary` (they have no session at hand). It
  matters only for an executable that states another default than `moderate` while two
  sessions hold two different executables.
- **The DC analysis has a deck path of its own** in the adapter that writes its scoped option
  lines; a `choice` field on `dc` would need the two lines there too. No such field exists.
- **Windows** (no program to bound the question): never asked, so never offered there.
- **The balloon** was not seen as a picture; **the Campaign window** was not driven.
- Rows U2 to U25 were seen red as one raise (above).
- **The fences were not run, and my suite was not run after the last one-sentence edit**
  ("What I ran").

## Findings

### F1 MEDIUM, mine, found by reading my own tool tip against the code, cured: a transient behind one with a word ran `moderate` beside a schematic line that says otherwise
As first built the DEFAULT was put back after a transient with a word. The tool tip said "with
moderate chosen here such a line [of the schematic] holds", which was false for a transient
that stands behind another one with a word in the same run: on the real executable row P7 gave
one `Note: accuracy=…` line where two were due (`red2_nogui.log`: `{0 1 1 0}`). Cured: what is
put back is the word of the deck's own lines where the executable states it (card C4; rows
D10, D11, D13, P7 red before, D12 a control). Not cured, and in the Gaps: a command block of
the schematic and an included file are not read.

### F2 LOW, mine, cured: a helper of my suite matched more than it said
`ctl_lines` took every control line beginning `op`, so the bare `option` line that a bench
with option rows gets at the end of its block came into D13's value. Narrowed to the line `op`
itself and to lines that give the option.

### F3 LOW, for you to know (not a defect of the tree): an earlier build of the fork does not have the option
(Rewritten in the repair pass: it named your link, which since 10:34 on 16 December leads to
the newest build.) Measured by hand at 10:10: an earlier build of the fork takes `option
accuracy=conservative` in silence and gives the points of a run without it, and it has no
switch `--features`. With such a build chosen the row is greyed. With the newest staged build
(`/home/analog/dev/ngspice-ver_55/build-ver_55/stage/bin/ngspice`), which is what a bare
`ngspice` and your link now start, the row is live.

### F4 LOW, older, beside the item, not touched: a throwaway backend in a suite that copies an analysis entry must register every hook the entry's fields name
`test_ase_trnoise_gui_1467` registers `zzq` with the transient's entry and a hand-picked list
of hooks; any new `spentby` hook of the transient reddens its row NS1 until the list gains the
hook. I added mine; the pattern will meet the next item that adds a field to the transient.

## What the driver must decide

0. **Run what the guard did not let me run** (first lines of "What I ran"): 17 runs, a few
   minutes on a free machine: `sh /home/analog/gbs15/R15/Y2/family.sh
   /home/analog/gbs15/R15/Y2/fences_list2.txt <a results file>` from anywhere (it changes to
   the copy and waits at the guard before each start), or the same suites in the join. The
   one I would look at first is `test_startup_quiz` (the new question's proof has not been
   evaluated by its suite).
1. **C4 was built past the brief** (what is put back after the transient). Keep it, or take it
   out and carry F1 as a Limit.
2. **C7:** `OK` of the form refuses for an enabled transient with a word the executable cannot
   run. Keep, or let `OK` pass and refuse at Run only.
3. **Two rows of other suites were turned** (`test_ase_core` GR8, `test_ase_trnoise_gui_1467`
   NS1): read the reasons above.
4. **One sentence of item Y1's spec section was brought up to date** ("shown nowhere yet" is
   no longer so).
5. **D1 and D2 are the user's**; nothing was built for either.
6. **The look cards** (rewritten in the repair pass): with your everyday `ngspice` the row is
   live, so card 1 needs no choosing of a build; card 4 adds an entry for the stock one.

## About my own runs

- **Time.** First command 10:04:45; hand-back about 13:02. Waited at the guard: 240 s (one
  run), 961 s (`family_guard.txt`, seven waits of the family runs), and 5,705 s on the last
  list's second start, which never came (11:25:05 to 13:00:10): about 115 minutes in all. My
  own time is about 61 of the 150 minutes.
- **I stopped my own waiting runner with TaskStop** at 13:00 (it was asleep in the guard; no
  suite of mine was running; `ps` afterwards shows no process of this copy). Another `sh
  /home/analog/gbs15/R15/ok_to_run.sh` that waits since 11:20:16 is not mine.
- **A stray file of mine in the copy, removed.** My first family runner changed folder and
  then read its list by a relative path; it ran nothing and wrote
  `/home/analog/g15y/family_res1.txt` (20 bytes). I removed that one file by its literal path
  and started the runner with absolute paths.
- **I stopped my own family run once** (a file `STOP` beside the runner, which it reads before
  each start; no signal sent) to build card C4, and ran the whole list again after it.
- **Code was edited while the second family go was in its first runs** (the tool tip's
  sentence at 10:49:45, three comments at 10:50:22). The runs that ended before those times
  (my suite's three arms, `test_ase_features_switch_2332` on its three, the first two of
  `test_ase_global_options_2283`) were queued again and are in the list that was not run.
- **One run of mine was cut by its own time limit** (`test_ase_plot_outputs`, display arm,
  200 s) under a load of 16 to 19 that was not mine (`ps` showed no process of this copy
  apart from the waiting runner). Run again: above.
- **Shared logs.** Newest `/tmp/Xschem.log*` before my first start: `14 15:29:00
  /tmp/Xschem.log.5`; at the end: the same line. No start of mine wrote there (`--nolog`, or
  the harness's own log folder).
- **Backup files.** `*~.sch` and `*~.sym` in the copy (outside `tests/headless/.scratch`): 0 at
  the start, 0 at the end.
- **`/home/analog/t15/y`**: empty at the end.
- **Emergency-save folders.** Two folders `/tmp/xschem_emergencysave_*` are newer than my first
  start (one named for `bandgap` at 10:47:54, one for `tb_bandgap` at 11:00:42). I cannot tell
  whose they are (my suite and my probes open no such bench; a suite of the family may); I
  left them where they are.
- **Not done:** nothing was committed; no agent was started; no `kill`; nothing was written
  outside the copy, `/home/analog/gbs15/R15/Y2/` and `/home/analog/t15/y`; no ngspice tree
  was written; the simulators were run by hand only with `env -u DISPLAY`, the null device as
  input and a `timeout`. No permission check refused anything.
- **The rehearsal's pictures** were taken before card C4 and before the tool tip's third
  sentence changed from "moderate is put back after it" to "taken back after it"; neither
  moves the form's geometry. The text records (`look_*.txt`) quote the older sentence.

## Repair pass (16 December)

After the second reader's report (`/home/analog/gbs15/driver/verify15_Y2.md`: 1 HIGH, 3
MEDIUM, 6 LOW) and the driver's rulings (`/home/analog/gbs15/R15/rulings15_Y2.md`, 1 to 13;
11 came at 13:55, 12 and 13 at 14:44).
The rulings are the driver's. Everything above this section is the first build's record; the
sentences of it that were no longer true were changed in place and are listed under "Changed in
place" below. Where the body above gives a count of rows, a run, or the refusal's sentence in
general words, it is the first build's; what stands now is this section, the issue file and the
spec's section. Nothing is committed.

### What is built, ruling by ruling

**1 (F1). The tip's explanation fits.** The explanation of the question
`ase-tran-accuracy-word` is 390 flat characters (the bank's limit is 420); its first option
names the button as the form shows it (`tran`). The proof is as it was.
`test_startup_quiz`: green on three arms (below).

**2 (F2, HIGH). A word reaches a deck only where a believed answer states it.**

- *(a) The writer checks the word itself.* `ase::preset_lines` writes a word only if the
  answer offers the option and the word is one of the words `ase::preset_facts` holds (capitals
  aside; the stored letters are written). For any other word it raises and names the word:
  `ase: the tran analysis holds '<word>' for Accuracy, and no answer of the simulator states
  that word for accuracy, so no line can be written for it`. It no longer runs the adapter's
  hook under a silent `catch`, and `render_deck` no longer swallows its raise: the deck's caller
  gets `…; nothing was rendered`. Rows N12 (the writer called past every door: three raises, a
  bench at `moderate` and a stated word in capitals still served) and N13 (the deck's own check
  taken away: the writer's raise is the refusal, no deck comes back).
- *(b) Every door refuses before anything is written*, for every reason for which the answer
  is not a believed answer that states the option and the word: no such switch, no such line,
  a format not known, no simulator found, the editor chosen, no program to bound the question,
  a word not stated. The sentence is `ase::feature_why_not`'s for the reason, without its last
  full stop, behind `the tran analysis (tran1) asks for accuracy=<word>: ` and with the second
  cure `, or choose moderate for Accuracy` (`ase::preset_row_offences`). The doors: Run and
  Netlist and Run (`ase::preflight_gate`), a campaign's start and rerun
  (`ase::campaign_refusals`), the export, Export for Optimizer and Simulation > Netlist >
  Display (all three through `render_deck`), and `OK` of the form for an enabled transient
  (`ase::analysis_emit_check`). The reader of what is kept (`ase::preset_answer_kept`) now says
  "no simulator found", "the editor" and "no program to bound the question" by itself, so `OK`
  of the form refuses in those three cases without starting anything. Rows: N1 (the sentence),
  N6 (the deck), N16 (no simulator found: the door, Run, the run folder listed before and after
  and the same, the deck not shown, Export for Optimizer raises and writes no file), N18 (the
  editor), N19 (no program to bound the question, nothing started), U23 and U28 (`OK` of the
  form, the form stays), U29 (the second cure followed: `moderate`, `OK`, the form closes).
- *(c) A bench without a word is held by none of it*: row N17 (no sentence at the door, its
  deck rendered, no line for the option), beside the older rows of sections Q and O (nothing
  started, the same bytes).

**3 (F3). No answer in time.** A door that writes or shows a deck asks a second time by itself,
once, when the first answer is a reason of the moment (`ase::preset_answer_run`, new argument
`again`; `ase::preset_moment`). If the second gives none either, the refusal is the moment's
own words (the first part of `ase::feature_why_not`'s sentence, cut before `, so this is not
offered`) and one cure: `…asks for accuracy=conservative, and <executable> did not say what it
has this time (no answer in time): press Run again` (the export and the deck's display: `do it
again`). No advice to give the word up or to choose another build. The window's sentence for it
does not send the reader to Analyses > Choose… (`ase::preflight_kept_text`,
`ase::preset_clause_moment`). The form's opening and the options form's opening ask once, as
built (`ase::ui::gopt_ask` passes `again` 0). Rows: N20 (a stand-in that needs three seconds:
two starts, the sentence, the run folder holds what it held), N21 (the window's sentence), N22
(the deck: two starts of its own, `do it again`), N23 (a stand-in late once: two starts, the
door holds nothing against the word, the deck has it). The issue's Limits and section "When the
executable does not answer in time" say this.

**4 (F4, card C4). The put-back stays; the papers say what it reads.** No code of the put-back
was changed. The tool tip's last sentence now says `a .option accuracy=… line among the
netlist's own cards` and no more (row U4 asserts it and that "line of the schematic" is gone).
The issue's Limits name what is read and what is not (a file the netlist includes, `option
accuracy=…` in a command block of the schematic, four odd spellings) and what then happens,
for an executable at level 1. (The ruling's last sentence, "do not build for an exact
put-back", was replaced by ruling 12: below.)

**5 (F8). The form's word and a line of the transient's own verbatim block.** Refused with one
sentence naming both: `…asks for accuracy=conservative with its Accuracy, and a line of its own
verbatim block asks for accuracy=liberal: take one of the two away` (one arm of
`ase::preset_row_offences`, the adapter's new hook `preset_line_word`). Rows T6 (the refusal)
and T7 (the same word in other letters, a line about another option, a line beside a transient
at `moderate`: no offence).

**6 (F6).** (a) The gate's older second line ("…would have started and produced nothing for
it") is not said for this refusal (`ase::preflight_kept`; row N1b), and is said as before
where a bound of the form is kept beside it (row N1c). (b) A campaign's refusal reads `no point
would run: <the clause, which ends with its cure>` with no second cure behind it (row N1d).
(c) A stored word is quoted at forty characters and an ellipsis, a list of stated words at its
first eight and an ellipsis (`ase::preset_clip`, `ase::preset_clip_list`); every check uses the
whole word (rows N14, N15, and D15: a stated word of fifty letters is written whole). (d) With
the editor chosen as the simulator, `ase::sim_features` answers `iseditor` and the sentence is
the editor's own, where it said "No simulator program was found" (three lines in item Y1's
proc; row R16 of `test_ase_features_switch_2332`, row N18 here).

**7 (F5, rows).** (a) Row U26: an executable whose answer is NOT kept; the opening is one
start and everything after it none. Red, alone, with the reader's mutation D (the form asks
at every read). (b) U17, U23, the two lines behind U23 and U28 ask `winfo exists` first, so
the rows fail by themselves where they raised. Seen red each as its own line: U17 (mutation
C), U20 and U22 (mutation B), U23 and U24 (mutation H; U23 also on the code before the pass). (c) P2 asserts the word of the simulator's
own note; no row holds a point count. (d) The suite's header says what is true about red.

**8 (F7, papers).** See "Changed in place".

**9. Not built**, one sentence each in the issue's Limits: what a word does to the largest
step is said only where the executable states it (F9; ruling 13 then had the tool tip quote
that sentence); Run writes the deck before it finds that no
simulator can be started, for a bench without a word (F10, older); the word is shown in the
session window's Analyses list only (D1); a `.option accuracy=…` line of the netlist and the
form's `moderate` (D2).

**10. Kept as built**: nothing of C1, C2, C3, C5 to C10 and C12 was changed, nor the two rows
of other suites, nor the sentence of item Y1's spec section that the first build brought up to
date. (C4's code is as built; its tip and papers changed, ruling 4. C7's `OK` now refuses in
more cases, ruling 2b. Another sentence of item Y1's spec section, the gate's, now says "a
level of 1 or more", ruling 11.)

**11. A capability line's value is a level.** In item Y1's code: `ase::feature_is` is true for
a whole number of 1 or more, and the new `ase::feature_level` gives the number (`0` where
false). The value is read as digits (`^[0-9]+$`, leading noughts off) and never handed to
`expr`. The sentence of `ase::sim_why` for a line that is not there or is no such number reads
`…says what it has and does not state capability.accuracy as a level of 1 or more (<what it
states>), so this is not offered with it. …`. Rows: C3 (turned: `capability.stb=2` is now
offered), C3b (1, 2, 10; 0, empty, -1, 1.5, 1x; 08; 00; three hundred nines; an answer that
is not believed) and R3 (turned) of `test_ase_features_switch_2332`; F8, D14 and U27 here (a
stand-in that states `capability.accuracy=2`: the row is live, a word is stored, the deck has
it). My suite's own search for a real executable that has the option reads a level too, so
section P goes on running when the build states 2. (Ruling 12 then built on level 2: next.)

**12. The exact put-back, where the executable has it** (added at 14:44; it replaces the last
sentence of ruling 4). Where `ase::feature_level <answer> capability.accuracy` is 2 or more,
the lines round a transient with a word are the simulator's own sequence (its paper on the
option, section 6):

    set ase_kept_accuracy = $curaccuracy
    option accuracy=conservative
    tran 1n 10u
    option accuracy=$ase_kept_accuracy
    unset ase_kept_accuracy

and the deck's text is not read (`ase::preset_lines` does not call `ase::preset_card_word`
there; the adapter's hook `preset_lines` has a fourth argument for it). At level 1 the reading
of the deck's cards is as built: rows D10 to D13 are as they were, on a stand-in that states
level 1. The tool tip's last sentence goes by the level; the issue's "Where the word goes" and
its Limits say both. (Card C4 in the body above describes what is put back with an executable
at level 1; at level 2 nothing of the deck is read and the card's question does not arise.)

MEASURED FIRST, by hand, on the staged build (`/home/analog/gbs15/R15/Y2/m12/`: `make.py`
writes the decks, `run.sh` runs them one at a time behind the guard, `table.txt` is the
result):

The build: `/home/analog/dev/ngspice-ver_55/build-ver_55/stage/bin/ngspice`, sha256 begins
86344bdd; `--features` prints 299 lines, among them `capability.accuracy=2` and
`option.accuracy.rule=…`. One circuit (the suite's: a diode between two RC sections), two
transients `tran 1 200` in one command block, the later one written out with `wrdata` and
compared with `cmp`. A = ASE-L's five lines round the first transient (the word
`conservative`); B = the same deck without those lines; "the earlier way" = `option
accuracy=conservative`, the transient, `option accuracy=moderate`.

| the netlist gives `liberal` by | `$curaccuracy` before / after the five lines | the later transient, A against B | the earlier way against B | B against the deck with no such line |
|---|---|---|---|---|
| `.option accuracy=liberal` (a card the reading takes) | liberal / liberal | same | differ | differ |
| `.option accuracy="liberal"` | liberal / liberal | same | differ | differ |
| `.option accuracy=liberal;comment` | liberal / liberal | same | differ | differ |
| a comment line before `+ accuracy=liberal` | liberal / liberal | same | differ | differ |
| `.optionx accuracy=liberal` | liberal / liberal | same | differ | differ |
| a `.control` block of the netlist | liberal / liberal | same | differ | differ |
| `.include` of a file with the card | liberal / liberal | same | differ | differ |
| nothing (no such line) | moderate / moderate | same | same | same |

So the six forms the reading missed each give the later transient the run of the deck without
ASE-L's lines, and the earlier way does not. After the five lines the variable of ASE-L's own
is gone in every deck (`$?ase_kept_accuracy` is 0).

- **In a loop** (`while`, the five lines and the transient inside, twice): in each turn the
  variable reads `liberal` before, `conservative` after the word is given, `liberal` after the
  put-back; the transient behind the loop is the same as B.
- **After a transient that fails** (`tran 0 200`, which the simulator refuses with an error):
  the variable reads `conservative` behind it, `liberal` after the put-back; the transient
  behind it is the same as B.
- **After a stop and a resume** (`stop after 40`, the transient, `resume`, `delete all`, as a
  checkpoint of ASE-L does it): the variable reads `conservative` while the transient is
  stopped, and after the put-back `liberal` (a netlist with the card) or `moderate` (a netlist
  without); the transient behind it is the same as B in both.

All of it agrees with the simulator's paper (`doc/claude/specs/accuracy.md` of its tree,
section 6), so the ruling was built. Every run: exit status 0, `env -u DISPLAY`, input from
the null device, `timeout 30`, behind the guard.

Rows: D14 (turned: the sequence), D16 (beside a line of the schematic, at level 2 the same
sequence and `ase::preset_card_word` is not called once, counted by an execution trace; at
level 1 the same bench has the line's word read and put back), D17 (two transients with two
words: two sequences), D18 (a transient at `moderate`, one with no word and one switched off
write none of it), U30 (the tool tip at level 2), and on the real build P8 to P10: three
benches whose netlist gives the option its word where the deck's cards are not read for it (an
included file, a command block, double quotes), each run with and without a word on the first
of two transients; every run ends well with two transients (P8), the netlist's word acts on a
transient left alone and the form's word acted on the first (P9), and the transient behind the
one with the form's word is, byte for byte, that of the bench with no word (P10). With a real
build at level 1 the three rows print a `skip:` line.

**13. The executable's third rule sentence.** Where the believed answer states
`option.accuracy.rule`, the tool tip quotes it as printed, behind the two of `reltol` and
`method`: `<executable> states for accuracy: <the sentence>.` Where it is not stated nothing
is said in its place (`ase::ui::chana_choice_tip_text`: the rule of the field's own option
after those of its `rules`). ASE-L holds no figure of its own. Rows U31 (a stand-in that
states the line) and U4b (one that does not). The issue's Limit about the largest step says
what is so now.

### Procs

New, mine: `ase::preset_moment`, `ase::preset_clip`, `ase::preset_clip_list`,
`ase::preset_line_word`, `ase::preset_door_clauses`, `ase::preset_clause_moment`, and the
adapter's `preset_line_word` (registered as a hook). New beside item Y1's:
`ase::feature_level`.

Changed, mine: `ase::preset_answer_kept`, `ase::preset_answer_run`,
`ase::preset_row_offences`, `ase::preset_refusals`, `ase::preset_lines`;
`ase::ui::chana_choice_tip_text`, `ase::ui::gopt_ask`; the adapter's hook `preset_lines` (a
fourth argument, ruling 12).

Changed, shared: `ase::analysis_emit_check` (the block looks only at a row that holds a
word), `render_deck` (the writer's raise is passed on), `ase::preflight_kept`,
`ase::preflight_kept_text`, `ase::campaign_refusals`.

Changed, item Y1's, and only where rulings 6(d) and 11 say: `ase::feature_is` (one line),
`ase::sim_why` (the one sentence of `feature_absent`), `ase::sim_features` (three lines: the
editor), and three comments of that block that said "exactly 1" or "=1" (the list of readers,
the gate's, the kinds above `ase::feature_why_not`). Every other proc of item Y1 is byte for
byte what it was (the changes of `src/ase.tcl` against the commit under the copy sit in these
places and in mine: `/home/analog/gbs15/R15/Y2/ase_diff_u0.txt`).

Taken out: the word-shape test in `ase::preset_lines`. The list of words the facts hold is
made only of words of that shape (`ase::preset_facts`), so "is one of them" already says it;
no row could be red for the shape test alone (it was the reader's mutation E), and a check
with no row was not kept.

### Rows seen red

**On the Tcl as it stood before the pass** (a share folder with the two files of the first
build, `/home/analog/gbs15/R15/Y2/before3`, `XSCHEM_SHAREDIR`), my suite:

- `--nogui`: `RESULT: 20 FAILED (53 passed)`: F4 F8 D14 N1 N1b N1d N3 N6 N12 N13 N14 N15 N16
  N18 N19 N20 N21 N22 N23 T6 (`rp/red4_nogui.log`).
- display: those and U4 U23 U27, and one raise at U28 (`rp/red4_disp.log`; the row was guarded
  after that run, and the run was made again: the last paragraph of this section).

What some of them said, red:

    N12 -> {0 0 0 {pre {} post {}} {{option accuracy=Conservative}}}     (no raise for three words)
    N13 -> {0}                                                           (a deck came back without the line)
    N16 -> {{} {1 {ase: cannot start simulator 'ngspice' (ngspice not runnable)}} 0 {acc.spice acc_ase.log acc_ase.runstate acc_ase.spice} …
                                                                         (no refusal at the door; four files written)
    N18 -> {NOKEY:exe {}}                                                (the editor: no sentence)
    N20 -> {1 {ase: … does not say that it has this option, so a run would give a result of another accuracy with no word: choose moderate for Accu…
    T6  -> {}                                                            (two words, no refusal)
    F8  -> {0 {conservative moderate liberal} moderate 0 0}              (level 2 not offered)
    D14 -> {}                                                            (level 2: no line)
    U27 -> {{conservative disabled moderate disabled liberal disabled} NOKEY:accuracy {tran 1n 10u}}

Green there, as controls: N1c, N17, T7, D15, U26 and the rows of the first build.

`test_ase_features_switch_2332 --nogui` on that folder: `RESULT: 4 FAILED (81 passed)`: C3,
C3b, R3, R16 (`rp/red4_fs_nogui.log`). `R16 -> {{known 0 why noexe} {} {No simulator program
was found, …}}`; `C3b -> {{1 NOPROC} {0 NOPROC} …}`.

**By a share folder with one thing changed in the code as it stands** (display arm,
`/home/analog/gbs15/R15/Y2/mut/<letter>`):

| changed | red | the run |
|---|---|---|
| B: the greyed buttons live | U16 U20 U22 U26 U28 | `5 FAILED (97 passed)` |
| C: no line under the row | U17 U28 | `2 FAILED (100 passed)` |
| D: the form asks at every read | U26 | `1 FAILED (101 passed)`; `U26 -> {1 9 …}` where `{1 1 …}` is due |
| G: the door's token `preset` off | N1 N1c N1d N3 N9 N14 N15 N16 N18 N19 N20 N21 T1 T6 | `14 FAILED (88 passed)` |
| H: the check of the word in `ase::analysis_emit_check` off (the form's `OK` and the door read it there) | N1 N1c N1d N3 N9 N14 N15 N16 N18 N19 N20 N21 T1 T6 U23 U24 U28 U29 | `18 FAILED (93 passed)`: every row ran, none raised |

B, C, D and G were run at 14:10 to 14:11, before the later edits of the suite (the guards of
U28 and of the two lines behind U23, the suite's own reading of a level, the rows of rulings
12 and 13), and not again; H at 15:38:37, on the suite as it stands. A first run of H (15:34:20)
had U23 red and then a raise at the line behind it, which pressed a button of a form that H
lets close; the two lines were guarded, and in the run above U23 and U24 fail each by itself.

**The code before the pass, with the suite as it stands** (display arm, `rp/red5_disp.log`,
15:34:30): `RESULT: 39 FAILED (72 passed)`, no raise: F4 F8 D14 D16 D17 N1 N1b N1d N3 N6 N12
N13 N14 N15 N16 N18 N19 N20 N21 N22 N23 T6 P1 to P10 U4 U23 U27 U28 U29 U30 U31. P1 to P10 are
red there because the staged build states level 2 since 14:43 and the code before the pass
offered the row for exactly `1`: every real run with a word was refused (what ruling 11
foresaw).

**For rulings 12 and 13, on the Tcl as it stood before them** (a share folder with the two
files of 14:45, `/home/analog/gbs15/R15/Y2/before12`; the real build states level 2):

- `--nogui`: `RESULT: 4 FAILED (75 passed)`: D14 D16 D17 P10 (`rp/red12_nogui.log`).
- display: `RESULT: 6 FAILED (105 passed)`: those and U30 U31 (`rp/red12_disp.log`).

      D14 -> {{option accuracy=conservative} {tran 1 200} {option accuracy=moderate}}
      D16 -> {{… {option accuracy=liberal} {tran 1 200}} 2 {…} 1}        (the deck's text read twice at level 2; due: not once)
      P10 -> {0 0 0}                                                      (three forms: the transient behind is not that of the bench with no word)
      U30 -> {0 1 0}     U31 -> {0 1 1}

Green there, as controls: D18, P8, P9, U4b.

### Rows of my own suite that were turned in this pass

- **D14** (added for ruling 11 as "at level 2 the word is written as with level 1") holds the
  simulator's own sequence since ruling 12.
- The rows that quote the refusal's sentence (N1, N3, U23) and the tool tip (U4) hold the
  sentences of rulings 2 and 4.

### Rows of item Y1's suite that were turned, and why

- **C3** expected `capability.stb=2` to be "not offered" (`{1 1 0 …}`). With ruling 11 a 2 is
  a level: `{1 1 1 …}`. Its title says so.
- **R3** quoted the sentence with `=1` and held `capability.stb=2` as a reason; it holds the
  new sentence, and that a level of 2 gives no reason.
- New there: **C3b** (the values of ruling 11) and **R16** (the editor chosen).

### Changed in place in this receipt's earlier body (ruling 8)

- The button of the form is `tran` (it was written "Transient").
- "directly above the analysis's line" is "above that transient's own lines".
- The table row about the user's link, finding F3 and point 6 of "What the driver must
  decide": the link is the newest build since 10:34 on 16 December, so what does not have the
  option is named by what it is, "an earlier build of the fork".
- The look cards: the entry is Tools > `Launch ASE-L`; Simulation > `Netlist and Run`; card 4
  adds an entry for the stock ngspice in Setup > `Simulators…`; with the everyday `ngspice` the
  row is live. Card 1 says what the balloon holds since rulings 12 and 13.
- Card C4 says what was asked; cards C10 and C12 have their other option and their undo; card
  C11 says what is built now.

Not changed there: the counts and times of the first build's runs, and its "About my own
runs".

### Confirm cards of this pass (asked; chosen; the other option; how to undo)

**R1. The moment's sentence.** Asked: the moment's own sentence built from
`ase::feature_why_not`'s words, one cure. Chosen: that sentence cut before `, so this is not
offered`, its first letter lowered, behind `asks for accuracy=<word>, and `, then `: press Run
again`. The other option: a sentence of its own in `ase::sim_why`. To undo: the six lines of
the moment's arm in `ase::preset_row_offences`.

**R2. The window's sentence for a moment's refusal ends at "nothing was written or
started"** (no "Correct it in Analyses > Choose…"). Asked: one cure, to do the thing again.
The other option: the usual tail, which sends the reader to a form that cures nothing. To
undo: the four lines at the head of `ase::preflight_kept_text`. (As first built this card
also said that a campaign's start says `press Run again`; ruling 15 of the last small pass
changed that: every door that is not Run says `do it again`.)

**R3. `08` is level 8 and `00` is none.** Asked: digits only, no `expr`. Chosen: leading
noughts are taken off and the rest is the level. The other option: a value with a leading
nought is no level. To undo: one line of `ase::feature_level`; row C3b holds both.

**R4. The sentence for a line that is not there or is no level**: `does not state <key> as a
level of 1 or more (<what it states>)`. Asked: "does not state <key>" with what it states,
without "=1". Chosen: the words "as a level of 1 or more" say what was looked for, so that
`(it states capability.accuracy=0)` reads as a reason. The other option: `does not state
<key> (<what it states>)`. To undo: the one sentence in `ase::sim_why`; rows R3 and F4 quote
it.

**R5. An executable that states the capability and NO line of words** is served with the
three declared words (as built in the first pass; the rulings do not name the case). Chosen:
left. The other option: refuse every word there ("it states the option and not its words").
To undo: `ase::preset_facts` would answer an empty list of words where the answer has no
`option.accuracy.words` line. **The driver's to say** whether that case is "a believed answer
that states the word".

**R6. A campaign's refusal**: `no point would run: <clause>` with an empty second part.
Asked: the conclusion first, then the cure. Chosen: the clause is not reworded; it ends with
its cure. The other option: the clause taken apart, the conclusion between its reason and its
cure (`…asks for accuracy=conservative: <reason>, so no point would run. <cure>`), which needs
the reason and the cure as two texts. To undo: the arm in `ase::campaign_refusals`.

**R7. `OK` of the form refuses with no simulator found, with the editor chosen and with no
program to bound the question**, from what is kept, with no start. Asked: `OK` of the form for
an enabled transient refuses whenever the answer is not a believed answer. Chosen: for the
three reasons that need no start to be known. Where nothing has been asked and something could
be (`notasked`), `OK` asks nothing and accepts, as built; Run then asks. The other option:
`OK` asks the executable itself (a start at a press of `OK`). To undo: the three arms in
`ase::preset_answer_kept`.

**R8. The second ask is the door's only.** The form's opening and the options form's opening
ask once (ruled for the form; the options form I made the same). The other option: the options
form's opening asks a second time as a door does, and a slow executable then holds that form
up to four seconds before it shows. To undo: the last argument of the call in
`ase::ui::gopt_ask`.

**R9. The name of the variable that keeps the word: `ase_kept_accuracy`** (`ase_kept_` and
the option's name; the adapter's hook builds it). Asked: "a variable of ASE-L's own name".
Chosen: one name per option, set above the transient and let go after it, so two transients
with two words use it one after the other. The other option: a name per analysis
(`ase_kept_accuracy_tran1`). To undo: one line of the adapter's `preset_lines`; rows D14, D16
and D17 quote it.

**R10. The tool tip's sentence where the executable can be asked for the word in force**:
`Another word is given in the simulation deck above this analysis (option accuracy=<word>), and
the word that was in force is put back after it. With moderate chosen here the netlist's own
word holds, wherever the netlist gives it.` Asked: "with a build that has the exact way the
netlist's own word holds for a transient left at the default wherever that word was given".
Chosen: those words; with an earlier build the sentence of ruling 4 stands. The other option:
one sentence for both kinds of build ("…and taken back after it") with the difference in the
issue's Limits only. To undo: the two arms at the end of `ase::ui::chana_choice_tip_text`;
rows U4 and U30 quote them.

**R11. The option's own sentence stands behind the two of `reltol` and `method`** in the tool
tip, as `<executable> states for accuracy: …`. Asked: where the believed answer states
`option.accuracy.rule` the tip quotes it as printed, beside the two it quotes already; where
it is not stated nothing is said in its place. It is long (the staged build's is one sentence
of five clauses); the balloon wraps at the screen's width (`ase::ui::tip_show`). The other
option: in front of the two. To undo: the block's place in `ase::ui::chana_choice_tip_text`;
row U31 holds the order.

### Gaps of this pass

- The run that "goes through" after a late first answer (row N23) is held as: two starts, no
  refusal, the door holds nothing, the deck has the word. A stand-in is no simulator, so no
  result of a run is asserted there; the real runs are section P.
- Mutation E (the writer's shape test) has no row; the test was taken out (above).
- The look cards were not rehearsed again on a display after the tool tip's sentence changed;
  rows U4 and U23 read the new sentences in the form. The pictures in
  `/home/analog/gbs15/R15/Y2/` are the first build's.
- The labels card 4 names (`Add…`, `Name:`, `Program:`, `OK`, `Use this one:`) were read from
  the code (`ase::ui::simdlg_editor`, `ase::ui::dialog_buttons`), not pressed.
- Of the six forms the reading missed, three have a row on the real build (an included file,
  a command block, double quotes: P8 to P10); the other three (a comment glued to the word, a
  comment line before a continuation line, `.optionx`) and the loop, the failed transient and
  the stop and resume are in the hand measurement only (`m12/table.txt`).
- The tool tip with the staged build's own long sentence was not looked at on a display
  (how the balloon wraps it at 1366x768); row U31 reads the text, with a stand-in's sentence.
- The byte comparison of the corpus states was not made again in this pass; rows of sections
  S, Q and O hold what a row can hold of it (no key gained, nothing started).

### What the driver must decide (this pass)

1. **R5** above (the capability stated, no words stated).
2. **R2** (a campaign's refusal says "press Run again"): ruled since, ruling 15: `do it again`.
3. **R3** (`08` is level 8).
4. **`test_ase_features_switch_2332` and issue 2332's file were changed by this item**
   (rulings 6d and 11): rows C3 and R3 turned, C3b and R16 added; two sentences of the issue.
5. **R9** (the variable's name in the user's decks: `ase_kept_accuracy`).
6. **A look**: the tool tip on the user's everyday build now has three sentences of the
   executable, the third a long one (R11).

### What I ran in this pass

Every start behind the guard (`sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c
3 …`), with `TMPDIR=/home/analog/t15/y`, one at a time, each as `env -u DISPLAY
AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui|--logdir] <suite>` from the copy's
root, through `/home/analog/gbs15/R15/Y2/rp.sh` (verdict lines in `rp/<tag>.txt`, the logs
beside them; the lists' results in `res_final_part1.txt` and `res_last.txt`).

**The last edit** of `src/` was at 14:46:58 (rulings 12 and 13). The last edit of `tests/` was
at 15:35:27, in my own suite alone (the two lines behind row U23 ask `winfo exists` first).
Every run below started after 14:46:58; my suite and the six suites that read every suite's
text were run again after 15:35:27, and those are the runs the table gives for them.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_accuracy_preset_2333` | ALL PASS (79 checks), 15:35:45 | ALL PASS (111 checks), 15:35:59 | ALL PASS (111 checks), 15:36:13 |
| `test_startup_quiz` | ALL PASS (809 checks), 15:28:26 | ALL PASS (894 checks), 15:29:05 | ALL PASS (894 checks), 15:29:44 |
| `test_ase_features_switch_2332` | ALL PASS (85 checks), 15:29:55 | ALL PASS (93 checks), 15:30:07 | ALL PASS (93 checks), 15:30:19 |
| `test_ase_global_options_2283` | ALL PASS (123 checks), 15:30:23 | ALL PASS (206 checks), 15:30:31 | ALL PASS (215 checks), 15:30:40 |
| `test_ase_simcaps_0948` | ALL PASS (211 checks), 15:31:16 | ALL PASS (211 checks), 15:31:51 | ALL PASS (211 checks), 15:32:26 |

`--nogui`, after 15:35:27: `test_issue_stamp` ALL PASS (102 checks); `test_home_isolation` ALL
PASS (123 checks); `test_registered_banner_1626` ALL PASS (10 checks);
`test_selflog_grep_guard` ALL PASS (392 checks); `test_no_untitled_litter` ALL PASS (30
checks); `test_ase_saved_results_1705` ALL PASS (85 checks). (The same six were green with the
same counts at 15:32 to 15:34, before that edit.)

My suite found the staged build (level 2) and printed no `skip:` line for section P on any
arm; on `--nogui` its one `skip:` line is for section U (no display).

**Checkers** (15:39:05, after the last edit): `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. `tclsh /home/analog/gbs15/R15/check_lists.tcl
/home/analog/g15y`: hcases 584 entries, dups 0; dcases 571 entries, dups 0; quiz complete,
612 questions, no dups; stray entries 0. `info complete` is 1 for the five Tcl files changed.

**The hand measurement of ruling 12**: 32 batch runs of the staged build, 15:26:33 to
15:26:34 (it had waited 2,280 s at the guard), each with exit status 0:
`/home/analog/gbs15/R15/Y2/m12/table.txt`.

**The runs for red**: named under "Rows seen red".

**The family** (the other suites of ASE-L that the changed procs reach: 65 suites, 60 runs on
`--nogui` and 54 on a display, the list of the first build less the suites named above):
114 runs, 15:34:31 to 15:48:49, **114 green**, 10,066 checks in all, no time-out
(`res_family.txt`). The first 14 of them ended before the suite's last edit at 15:35:27; none
of these suites reads my suite.

**The runs the first hand-back named as not run** (17, the guard had held them) are among the
ones above: all were run in this pass.

**Earlier goes of the same list in this pass**, each on the copy as it then stood and each
green as far as it went: about 14:12:45 to 14:19:34 (18 runs; cut by me for comment lines and
the suite's own reading of a level), 14:20:13 to 14:22:28 (6 runs; cut by me for one comment),
14:22:48 to 14:24:59 (6 runs; then the guard held the next start, and I stopped the runner at
14:32 for comment lines of `src/ase.tcl`), 14:33:14 (held at once; stopped by me at 14:44 for
rulings 12 and 13), 15:27:33 to 15:35:16 (37 runs: the table's rows of the quiz and of the
three suites beside mine, the six suites, the two runs for red, and the family's first 14;
cut by me for the two guarded lines of my suite).

### About my own runs in this pass

- **Time.** First command of the pass 13:50:43; rulings 12 and 13 came at 14:44. A whole
  regression of the driver held the guard from 14:24:37 to 15:26 (the file `HOLD`); in that
  hour I wrote the papers, built rulings 12 and 13 and their rows, and waited. The hand-back
  is at about 15:52. Held at the guard, by the clock: my list's runner from 14:24:59
  to 14:32 and from 14:33:14 to 14:44 (stopped by me both times, below), the hand measurement
  from 14:48:33 to 15:26:33 (2,280 s, its own line in `m12/guard.txt`).
- **I stopped my own runner twice with TaskStop** (about 14:32:55 and 14:44:50), both times
  while it was asleep in the guard with no suite of mine running, to change the copy; and four
  times with the file `STOP`, which the runner reads before each start (no signal sent). No
  `kill`, `pkill` or `killall`.
- **Edits against runs.** Comment lines of `src/ase.tcl` were changed between goes of the
  list (14:19:46, 14:22:37, 14:30:06 and 14:30:12); the code of rulings 12 and 13 at 14:46:58;
  the suite's rows for them at 14:50:10; two guarded lines of the suite at 15:35:27. The list
  was started again from its top after each change of `src/`, and after the last change of
  the suite the runs that read it were made again ("What I ran in this pass").
- **The two file checkers and `info complete` were run without the guard** while the hold
  stood (14:28:19) and again at 15:39:05: each is a `tclsh` over files, under a second, no
  xschem, no simulator, no suite.
- **Shared logs.** Newest `/tmp/Xschem.log*`: `/tmp/Xschem.log.8` of 15:13 today, which an xschem of
  the user's own session wrote (its launch line names another tree) while the guard held my
  starts; before it `14 15:29:00 /tmp/Xschem.log.5` (the line of before my first start
  today). No start of mine wrote there.
- **Backup files** `*~.sch` and `*~.sym` in the copy outside `tests/headless/.scratch`: 0.
- **`/home/analog/t15/y`**: empty at the end (15:49).
- **Emergency-save folders** `/tmp/xschem_emergencysave_*`: none was made while a run of mine went in
  this pass (13:50:43 to 14:24:59, and from 15:26:33 on: none is newer than 15:26). The many
  of 14:46 to 14:52 fall in the hour the guard held my starts; I left every one where it is.
- **Not done:** nothing was committed; `NUMBERING.md` was not edited; no agent was started;
  nothing was written outside the copy, `/home/analog/gbs15/R15/Y2/` and `/home/analog/t15/y`;
  no ngspice tree was written (the staged build and its paper were read and run only); every
  simulator start by hand had `env -u DISPLAY`, the null device as input and a `timeout`. No
  permission check refused anything.

## Last small pass (16 December)

After the closing read (`/home/analog/gbs15/driver/verify15_Y2c.md`: the repair holds, 5 LOW)
and the driver's rulings 14 to 19. First command 16:10:09. Nothing is committed.

### What changed, proc by proc

- **Ruling 14.** `ase::preflight_gate`: the older second line ("…so the run would have started
  and produced nothing for it…") is echoed in the Command window only where some other offence
  than a word the executable cannot run is there (a counter beside its list of offences), the
  condition `ase::preflight_kept` has for its raise.
- **Ruling 15.** New `ase::preset_at_door <door> <script>` and the variable
  `ase::preset_door` (default `run`): the script runs with the door in force and what was in
  force is put back whatever the script does. `ase::analysis_emit_check` hands the door to
  `ase::preset_row_offences`; `ase::optexport_compose` wraps its call of the gate
  (`export`), `ase::campaign_refusals` its reading of the door's clauses (`campaign`). So
  Export for Optimizer and a campaign's start say `do it again`, as the export and the deck's
  display did; Run alone says `press Run again`. The issue's Limits name the four seconds for
  those doors.
- **Ruling 16.** Two Limits sentences in issue 2333 (the keep line or the put-back fails: the
  run is not refused, two `Error:` lines, every later transient runs with the form's word; a
  variable `ase_kept_accuracy` of the user's own block is overwritten and let go). No guard
  line in the deck.
- **Ruling 17.** Rows only: (i) D19; (ii) section N runs on a stand-in that has no switch
  (rows N1 to N10 no longer expect `/usr/bin/ngspice` to lack it), and N11 prints `skip:` where
  the stock file states the capability; the stock file can be named from outside
  (`T2333_STOCK`), which is how that case was run here; (iii) N1b and N1c read what is echoed.
- **Ruling 18.** `ase::ui::chana_choice_tip_text`: the level-1 sentence gains `A line in an
  included file or in a command block is not read for that.` `ase::preset_clip`: line ends of
  a quoted text become blanks. Confirm cards R6, R8 and R10 name their other option, R11 what
  was asked (changed in place, above; card R2 too, which ruling 15 overtook).
- **Ruling 19.** Kept as built; one Limits sentence (the capability stated and no line of
  words: the three declared words are served).

Papers: the issue's section on the refusal and its Limits, the spec's paragraph "Refused".

### Rows seen red

The rows were written first and run on the copy as it stood before any change of the code
(`rp/last_red_*.log`, 16:13:58 to 16:14:46):

- `--nogui`: `RESULT: 3 FAILED (79 passed)`: N1b, N24, N25. Display: `4 FAILED (110 passed)`:
  those and U4.

      N1b -> {1 0 1 1}     (the Command window got the older line once; due: {1 0 1 0})
      N24 -> {{RAISED:ase: … (no answer in time): press Run again} 0 {{noanalysis refuse {no point would run: … press Run again} {}}}}
      N25 -> the clause with the line end in it ('conser<line end>vative')
      U4  -> {1 1 1 1 0 0}  (no sentence about what is not read)

- **17 (i), D19**: green on the copy as it stood (the code of ruling 12 was right); red on the
  code before ruling 12 (`before12`, `rp/last_red_b12.log`): `D19 -> {{-1 16 18 22 23 24 -1
  -1} 0 0 NOBACK}`: no keep line, no put-back.
- **17 (ii)**, the rows as they stood with a stock file that states the capability
  (`T2333_STOCK` = the staged build): `11 FAILED (71 passed)`: N1 N1b N1c N1d N2 N3 N4 N6 N11
  (and N24, N25 of above); `N1 -> {0 {}}` (no refusal at all), `N11 -> {0 0 2 0}`. After the
  change the same run: `RESULT: ALL PASS (81 checks)` with
  `skip: N11 -- <that file> states capability.accuracy, so it is no ngspice without the
  option: …` (`rp/L_stock.txt`, 16:20:26).

### What I ran

Behind the guard, `TMPDIR=/home/analog/t15/y`, one at a time, `env -u DISPLAY
AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui|--logdir] <suite>` through
`/home/analog/gbs15/R15/Y2/rp.sh`; results in `res_L.txt`. The last edit of `src/` and
`tests/` was at 16:15:23, of the issue file 16:16:01; every run below started after both.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_accuracy_preset_2333` | ALL PASS (82 checks), 16:16:37 | ALL PASS (114 checks), 16:16:55 | ALL PASS (114 checks), 16:17:13 |
| `test_ase_features_switch_2332` | ALL PASS (85 checks), 16:17:25 | ALL PASS (93 checks), 16:17:36 | ALL PASS (93 checks), 16:17:48 |

`--nogui`: `test_startup_quiz` ALL PASS (809 checks); `test_issue_stamp` ALL PASS (102
checks); `test_selflog_grep_guard` ALL PASS (392 checks); `test_registered_banner_1626` ALL
PASS (10 checks).

**Suites that quote a sentence this pass respelled**: a grep of `tests/` for each literal
(`press Run again`, `do it again`, `such a line holds`, the older second line, the quoted
word) finds my own suite alone among those about this item (the other suites that hold
`press Run again` or `do it again` quote sentences of other issues). The suites that read the
procs this pass changed (`ase::preflight_gate`'s second line, the export's door, a campaign's
refusals) were run beside them, all ALL PASS: on `--nogui` `test_ase_campaign_1462` (177
checks), `test_ase_campaign_tick_needs_axis_1928` (3), `test_ase_core` (698),
`test_ase_number_readers_1941` (37), `test_ase_optexport` (70), `test_ase_preflight` (381),
`test_ase_rerun_point_bench_words_2018` (2), `test_ase_run_campaign_checks_1932` (5),
`test_ase_rundir_1704` (40), `test_ase_saved_results_1705` (85),
`test_ase_meas_behind_net_deck_2179` (32); on a display `test_ase_campaign_1462` (177),
`test_ase_number_readers_1941` (59), `test_ase_preflight` (381),
`test_ase_run_campaign_checks_1932` (25).

**Checkers** (16:20:36): `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`; `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15y`: hcases 584,
dcases 571, dups 0, quiz complete with 612 questions, stray entries 0. `info complete` is 1
for the three Tcl files changed.

**Not run in this pass:** the family of the repair pass (65 suites) beyond the ones named;
the one-change share folders; a look on a display.

### About my own runs

- **Time.** 16:10:09 to about 16:22. The guard held nothing in this pass (no line in
  `rp/guard.txt`).
- **Order.** Rows first (16:13:32), four runs for red (16:13:58 to 16:14:46), then the code,
  the suite's rows of 17 (ii) and the issue file (16:15:23 to 16:16:01), then the runs.
- **Shared logs.** No `/tmp/Xschem.log*` is newer than 16:10. Backup files `*~.sch`, `*~.sym`
  in the copy: 0. `/home/analog/t15/y`: empty at the end. The emergency-save folders were
  neither listed nor touched.
- **Not done:** no commit, no `kill`, no agent, no edit of `NUMBERING.md`, nothing written
  outside the copy, `/home/analog/gbs15/R15/Y2/` and `/home/analog/t15/y`. The two file
  checkers were run without the guard (a `tclsh` over files, under a second). No permission
  check refused anything.
