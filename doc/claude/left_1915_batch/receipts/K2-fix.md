# K2 fix: the OP Analyzer's sentence "inputs put back" stays until the user's next change

Item K2 of the second round (`PLAN.md`, "The second round"); issue 1919, Open 2. Fix agent,
6 December, on `/home/analog/gopw` at `6db32a636`, uncommitted. Probes and logs:
`/home/analog/gbs15/K2/`. The reference build `/home/analog/gopa` was read, never run and
never written.

## What was wrong

`opa::_solved` (`src/opa.tcl`) puts the inputs back to the last point that solved in two
cases and then starts ngspice again with `opa::connect`: a solve that got no answer within
the limit, and a size the models refuse when ngspice lost its circuit. In both it emptied
the engine's held sentence (`A($id,note)`, read by `opa::note`) and wrote the sentence
about the put-back straight to the status line, so the line said it only while the models
loaded; the solve after the load wrote `solved in 1.2 ms` over it. With an ngspice that
keeps its circuit the refused size already went through the held sentence, which is why
that one stayed.

## What is built

One mechanism, and it is the one the engine already had: `A($id,note)`, "the engine's word
about the last change of an input". The solve that follows a change shows it in place of
its own summary (`opa::_solved`, the arm that writes `[opa::_summary]`), and every door
through which the user changes something empties it. The two put-back arms of
`opa::_solved` now set it instead of emptying it:

- a solve that was not answered, inputs put back: the note is "that point could not be
  solved (WHY): inputs put back to the last point that solved"; the line while the models
  load is unchanged;
- a refused size with the circuit lost: the note is the sentence the kept-circuit arm has,
  "the models have no device for L = 500: put back"; the line while the models load is the
  note with ", loading again ..." after it, which is the text it had.

Nothing else in the product changed: no writer got a special case, no new variable, no C.
The comment above `opa::note` now says what the held sentence is and who empties it.

## What the user reads, word for word

1. Unanswered solve, while the models load (unchanged):
   `that point could not be solved (no answer within 5000 ms): inputs put back, loading again ...`
2. Unanswered solve, from the moment the window is solved again until the user's next
   change (new):
   `that point could not be solved (no answer within 5000 ms): inputs put back to the last point that solved`
   (the words in brackets are the pipe server's: `no answer within 5000 ms`, or `ngspice
   ended`).
3. Refused size, circuit lost, while the models load (unchanged):
   `the models have no device for L = 500: put back, loading again ...`
4. Refused size, circuit lost, from the solve after the load until the user's next change
   (was `solved in ...`; now the sentence the kept-circuit case always had):
   `the models have no device for L = 500: put back`
5. With design mode on, the search's sentence stands in front, as it did for every held
   sentence: `<what the search found>; <sentence 2 or 4>`.

No timing figure is in sentences 2 and 4 (a held sentence never had one). That the window
is solved is said by "the last point that solved" in sentence 2 and by the missing
", loading again ..." in both.

## Every writer of the status line, and how it is treated

The window's line is `opaw::W($w,status)`. It has one automatic way in, `opaw::heard`,
which copies the engine's status on every `status` event, and the user's own ways in
through `opaw::status_text`.

Engine (`opa::_status`):

- `opa::connect`, "loading the models ...": automatic. It writes over the line while the
  models load and does not touch the note; `opa::_solved` writes the loading sentence
  (1 or 3) right after it, and the solve after the load shows the note.
- `opa::_solved`, the unanswered arm (sentence 1, or "ngspice did not answer (...):
  loading again ..." when nothing was put back): automatic. Sets the note when the inputs
  were put back, empties it when they were not (the inputs are then the user's later ones).
- `opa::_solved`, "the models have no device for a size the search tried: loading again
  ...": automatic, a trial of the search away from the live inputs; nothing is put back
  and the note is left as it is, so a sentence held from before is shown again with the
  search's when the search ends.
- `opa::_solved`, refused size with the circuit kept: automatic. Sets the note and shows
  it (unchanged).
- `opa::_solved`, refused size with the circuit lost (sentence 3): automatic. Sets the note
  (new).
- `opa::_solved`, "no operating point: ..." and "the device cannot carry ...": automatic.
  It is shown INSTEAD of a held sentence and does not empty it: when the point the inputs
  went back to has no operating point itself, "the last point that solved" would be
  untrue on a window that shows no values.
- `opa::_solved`, the solved point: automatic. Shows the note when there is one, the
  summary (`solved in ...`, or the comparison with the simulation) when there is none, the
  search's sentence in front of either. This is the one place the hold is honoured.
- `opa::_fail`, "ngspice stopped answering: ...", "ngspice could not be started: ...",
  "the models could not take the size: ...": automatic. Writes over the line (the analyzer
  has stopped, and Reset to sim, which starts it again, empties the note).
- `opa::set_input` (two places), the sentence of a value stopped at its limit or read in
  metres: the user's. It replaces the note (with its own sentence or with nothing).
- `opa::_run_deferred`, the refusal of a pick or of a switch-on that had to wait for a
  solve: the user's.
- `opa::design_off`, the summary: the user's. Writes its own line when nothing is under
  way; it does not empty the note, and with design mode off nothing shows the note again
  (only the user's own changes start a solve, and each of them empties it).

The doors that empty the note, all the user's: `opa::set_input` (so `opa::set_inputs` and
`opa::step`, the wheel), `opa::set_drive`, `opa::set_diode`, `opa::set_corner`,
`opa::reset`, `opa::design_on`, `opa::design_again`, `opa::set_target`. Another device is
another analyzer with an empty note.

Window (`opaw::status_text`), all the user's, each writes its own line and none touches
the engine's note: `opaw::commit` (a text that is no number, a value stopped at its limit,
the target), `opaw::wheel` (the target), `opaw::do` (Mark, Apply to sheet, a refused pick,
tie, corner, Search or switch-on), `opaw::row_cmd` (Add, Delete, Up, Down with no row),
`opaw::use_as_knob`, `opaw::font_step` (text size at its end). `opaw::build` only empties
the line of a new window.

## Rows

`tests/headless/test_opa_engine.tcl` (in `hcases`), with the missing answer forced as row
E12 forces it (`pre_solve` set to `shell sleep 2`, the request's limit to 300 ms):

- E10b: after a refused size and the solve that followed, the line, the last status the
  listener heard and `opa::note` are all "the models have no device for L = 500: put
  back", with whichever ngspice runs.
- E10c: the next size the user sets takes it off; the line is `solved in ...`, the note
  empty.
- E10d: the load is on the path with every simulator. An ngspice that keeps its circuit
  (the user's, version 54) is made to lose it: the request sends `remcirc` before the
  size. Any other (45.2) loses it by itself at one more size it has no device for. The
  old ngspice is gone, the loading sentence was said, and the line reads the held sentence
  when the point is solved again.
- E10e: the user's next change takes it off.
- E12c: after the unanswered solve, the load and the solve: the analyzer is ready and not
  busy, the line, the last status heard and the note are sentence 2, and sentence 1 was
  heard before it.
- E12d: the next value takes it off; `solved in ...`, the note empty, values shown.
- E12e: a second unanswered solve staged by itself; the line stood until a pick of the
  given quantity, and the pick is taken at the point that was put back.
- E12f: the control. The line of an ordinary solve is not held; the next solve writes its
  own and the engine keeps no sentence.
- DZ17c (and DP17c where the band runs a second time): with design mode on and the
  user's own change not answered, the line is the held sentence, alone or behind what the
  search says, once the knob has been found again.

`tests/headless/test_opa_window.tcl` (in `dcases`), before row L13a:

- L13p: ID is chosen with the selector and the request not answered. The window is back
  at VGS given at 0.850, on a new ngspice, the VGS field live and the ID field read-only,
  the id row holds a value, and the window's status line is sentence 2.
- L13q: a value typed into VGS takes it off; the line is `solved in ...`.

## Red first

The engine file of the tree before was put in place of mine for three runs
(`cp /home/analog/gopa/src/opa.tcl src/opa.tcl`; that file is `HEAD`'s, checked with `cmp`
against `git show HEAD:src/opa.tcl`), then mine was copied back and `cmp` against the
saved copy `/home/analog/gbs15/K2/opa.tcl.mine` said identical.

- `red_eng54.log` (ngspice of PATH): 3 red, E10d, E12c, E12e, each reading `solved in 1.x
  ms` where the sentence is expected. E10b is green there, as it must be: that ngspice
  keeps its circuit, and the sentence always stayed on that path.
- `red_eng45.log` (`/usr/bin/ngspice`): 4 red, E10b, E10d, E12c, E12e.
- `red_win54.log` (display arm): 1 red, L13p, the line reading `solved in 65.7 ms`.
- The controls E10c, E10e, E12d, E12f and L13q are green on the tree before, as controls.
- Row DZ17c was added after those runs; the swap was made once more for it
  (`red2_eng54.log`, ngspice of PATH): 4 red, E10d, E12c, E12e and DZ17c, the last reading
  `{0 {}}`; mine copied back, `cmp` identical again.
- The first draft of E10d sent `remcirc` with every simulator and was red on 45.2 for a
  reason of its own (under "New defects seen"); the row now takes the path each simulator
  really has.

## The tip, the spec, the user guide, the issue

- `src/startup_quiz_bank.tcl`: no question spoke of this line or of a point that cannot be
  solved, so none was made untrue. One is added, `opa-put-back` (the sixth of the topic
  OP Analyzer, which is the topic's limit): "you choose ID as the given quantity, and a
  moment later the window is back on VGS given. Where does it say why?". Its proof holds
  the two sentences, the arm that shows the held sentence, the 5 s limit, and two of the
  doors that empty it.
- `doc/claude/specs/op_analyzer.md`, section 3.4: the two rows of the table say what the
  line reads and until when, and a paragraph under the table describes the held sentence,
  the doors that empty it and the two cases in which it is not shown.
- The user guide (`doc/claude/blog/op-analyzer-user-guide*`, the user's published pages,
  read in the user's tree, not edited): its one sentence on the subject is "A size the
  models have no device for is put back." It is still true. The guide does not speak of a
  solve that is not answered, so nothing in it is untrue now; it does not tell the user
  about the sentence either.
- Issue 1919, Open 2: rewritten as closed, both decisions named as taken (the sentence
  stays: built; the limit: decided, a fixed 5 s, nothing built). The stamp's `open=` went
  from 8 to 7. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Suites run

All through `env -u DISPLAY AUDIT_DISPLAY=private SUITE_TIMEOUT=900 nice -n 15 ionice -c 3
tests/headless/run_suites.sh [--nogui] <suite>`, one at a time, on the final files; the
45.2 runs with `"PATH=/usr/bin:/bin:$PATH"` in front. Logs in `/home/analog/gbs15/K2/`.

- `test_opa_engine`, no display, ngspice of PATH (the user's, 54): ALL PASS, 318 checks,
  67 `skip:` lines (the DP band, which runs only on an ngspice that loses its circuit)
  (`g_eng54_h.log`). It was 309 before: E10b to E10e, E12c to E12f, DZ17c.
- `test_opa_engine`, no display, `/usr/bin/ngspice` 45.2: ALL PASS, 385 checks, no skip
  (`g_eng45_h.log`).
- `test_opa_engine`, private display, ngspice of PATH: ALL PASS, 317 checks
  (`g_eng54_d.log`). No list runs it on that arm.
- `test_opa_window`, private display with openbox, ngspice of PATH: ALL PASS, 128 checks
  (`f_win54_d.log`); it was 126.
- `test_opa_window`, private display, 45.2: ALL PASS, 128 checks (`f_win45_d.log`).
- `test_opa_window`, no display: SKIP, as before ("needs Tk/X") (`f_win54_h.log`).
- `test_startup_quiz`, no display: ALL PASS, 328 checks (`g_quiz_h.log`); private
  display: ALL PASS, 413 checks (`g_quiz_d.log`). Its first run was red on row A9: my
  first right answer was 129 characters, the limit for an option is 110; shortened.
- As the regression driver starts a case (`/home/analog/gbs15/E/e_t1.sh h
  /home/analog/gbs15/K2/list_h.txt K2h 900`): `headless/test_opa_engine h rc=0 52.6s
  T1-PASS banner=1 died=0 selfskip=0 skips=67`, 318 checks. The stand-in writes its own
  files beside itself (`/home/analog/gbs15/E/e_t1_K2h.txt`, `e_home_K2h`, `e_lane_K2h`,
  `e_logdir_K2h`, `e_m/test_opa_engine.h.K2h.log`).
- No other suite names `opa::_solved` or `opa::note`, or uses the engine
  (`/usr/bin/grep -l 'opa::\|opaw::\|op_design\|op_analyze' tests/headless/*.tcl` gives
  the two suites above).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `git status --short`: six files modified (`src/opa.tcl`, `src/startup_quiz_bank.tcl`,
  the two suites, the spec, issue 1919), this receipt new, `CREW_BRIEF.md` untracked as I
  found it; no file with `~` in its name. `wc -m CLAUDE.md`: 39991.
  `src/ase_window.tcl` and `tests/headless/test_ase_dialogs.tcl` are untouched.
- Not run: the full regression (the driver's), and the window suite as the driver starts
  it on the display arm.

## Limits, and what I did not do

- A pick of the given quantity or a tie of the gate made WHILE the unanswered solve was
  under way waits for it (`opa::_run_deferred`) and is made right after the load. It is a
  change of the user's and takes the sentence off, although the user made it before the
  inputs were put back. Not changed: what waited is the user's own action, and dropping it
  is a different behaviour (the analyzer drops what waited only when it gives up, row
  E12a). The spec says so.
- When the point the inputs went back to has no operating point itself, the line says
  "no operating point: ..." and not the held sentence. No row forces that.
- Design mode: the search starts again from the inputs that were put back, and the line
  then reads the search's sentence, a semicolon and the held one. Row DZ17c (new, after
  DZ17b, which stages an unanswered change with a search on) holds that for the
  unanswered solve; the refused size with a search on (row DZ16) has no row of mine.
- The window's width was not measured against sentence 2 (about 105 characters). The
  status line is an entry whose text can be selected and scrolled; a narrow window cuts a
  long sentence at its end, where this one says "to the last point that solved".

## Decisions that are the user's

1. The wording of sentence 2. I chose "inputs put back to the last point that solved"
   because it is true whatever follows (with design mode on, the point shown after the
   search may have another knob value). Alternatives: "inputs put back; the point shown is
   the last one that solved", or a cure after it ("...; set it again or try another
   value").
2. Whether the refused-size sentence should also say that the point shown is solved. I
   left it as the kept-circuit case has had it ("...: put back"), so the same event reads
   the same with either ngspice; and "the last point that solved" would not always be
   true there, because other inputs changed in the same change stay.
3. Whether a pick made during the unanswered solve should be dropped or held back so that
   the sentence survives it (first limit above).

## New defects seen

- Not a defect of the product as a user can reach it, but recorded: an ngspice 45.2 that
  is sent `remcirc` and then a size answers "Error: parameter 'p_l' not found", which
  `opa::_solved` reads as "no operating point" and not as a lost circuit; the analyzer
  then goes on with an ngspice that has no circuit and every later solve fails the same
  way (seen in `/home/analog/gbs15/K2/eng45_1.log`: rows E10d, E10e and G9 of my first
  draft). The window never sends `remcirc`; an ngspice that loses its circuit some other
  way and answers with a text outside the list `opa::_solved` knows would behave like
  this. Reproduction: in row E10d set `pre_solve` to `remcirc` on the 45.2 arm.

## Files changed

`src/opa.tcl` (`opa::_solved`, the comment of `opa::note`), `src/startup_quiz_bank.tcl`
(`opa-put-back`), `tests/headless/test_opa_engine.tcl`, `tests/headless/test_opa_window.tcl`,
`doc/claude/specs/op_analyzer.md`, `doc/claude/issues/1919-*.md`, this receipt.
`info complete` is 1 for the four Tcl files.
