# R5-W fix: a strip split from another takes its axis kind; a field of Graph > Axes... holds eight figures (issue 1942)

Fifth round of the batch of issue 1915, item W. Copy `/home/analog/g5w` (at `69c1848f5`),
probes in `/home/analog/gbs15/R5/W/`. First cut: 2026-12-06 23:27 to 2026-12-07 00:17 (MST).
Second pass, after the second reader (`/home/analog/gbs15/driver/verify5_W.md`): 00:37 to
01:07. Third pass, after the reader's second look: 01:24 to about 01:50. Nothing
committed. The sections "Second pass" and "Third pass" say what each changed; WHERE THEY
DIFFER FROM THE REST OF THIS RECEIPT, THE THIRD PASS HOLDS (the word is `kind2` now, an
untouched used strip takes the kind, the entry is Graph > `Add Graph`). Issue file:
`doc/claude/issues/1942-waveform-viewer-a-strip-split-from-another-takes-its-axis-kind-and-a-field-of-the-axes-dialog-holds-eight-figures.md`.

## What the user saw, and why

**Split Strip.** On the AC bench (`test_ac`, the user's start line) Graph > `Split Strip`
gave `g0 {out} X 0 .. 12 logx=1` and `g1 {minus} X 1 .. 1e+12 logx=0`: a linear strip beside
the logarithmic one (`logs/uw_old_1920.out`). Cause: `wviewer::split_graph_in_graphs` makes
the new strips with `wviewer::empty_graph` (Log X off) and fills them through
`wviewer::move_trace_in_graphs`, which left an empty destination on its own Log X.
`wviewer::move_trace_to_new_strip` (Move to Separate Strip) makes its strip the same way.

**The field.** Inside a box on that plot Graph > `Axes...` read `1.092184226263197e3` and
`2.300964403100635e6`. Cause: `wviewer::axes_shown` writes `wviewer::log_val` of the stored
power, the shortest text that reads back as that power. The sibling the brief asked about is
there: on a LINEAR strip a step of the wheel with Control (or a pan) stores what Tcl worked
out, and the four fields read `0.26018047491422835 0.42616456291422833 1.26574891030201
1.50538227030201` (`logs/p1_before.out`, A2 to A4).

## What changed (both passes, against `69c1848f5`)

Procs changed in `src/wave_viewer.tcl`: `wviewer::move_trace_in_graphs`,
`wviewer::split_graph_in_graphs`, `wviewer::split_strip`,
`wviewer::move_trace_to_new_strip`, `wviewer::split_target_strip`,
`wviewer::strip_menu_build`, `wviewer::trace_menu_build`, `wviewer::axes_shown`,
`wviewer::axes_ok`. New: `wviewer::num_figs`, `wviewer::num_out`, `wviewer::field_num`,
`wviewer::field_pair`, `wviewer::born_rule`, `wviewer::born_note`, `wviewer::born_why`.
Comments only: the block above `wviewer::shared_graphs`.

- `wviewer::move_trace_in_graphs` takes a fifth argument `born`: 1 when the destination
  was MADE for the trace by the command. Such a strip takes Log X and `yunit` of the strip
  the trace leaves, and so (the scale being the same) its X window. With 0, the default
  and every other caller, the op is the one of `69c1848f5` to the letter.
- `wviewer::split_graph_in_graphs` takes a fifth argument `kind` and hands `born` to the
  strips it makes (not to an empty strip it takes instead of making one).
- `wviewer::split_strip` and `wviewer::move_trace_to_new_strip` take a last word; `kind`
  is the mark of the rule (`wviewer::born_rule`). The menus give it
  (`wviewer::split_target_strip`, `wviewer::strip_menu_build`, `wviewer::trace_menu_build`)
  and the line written then carries it. Without it: typed by hand the rule holds; read
  from a file (`wviewer::read_from`, the test issue 1930 uses) the command runs as before
  the issue and writes its line without the word; the first time that makes a linear strip
  from a logarithmic one in a file, one line says so (`wviewer::born_note`). Another word
  is refused in one sentence (`wviewer::born_why`).
- `wviewer::axes_shown`: the two fields of an axis go through `wviewer::field_pair`: eight
  figures each (`wviewer::field_num`), more when eight cannot tell the two ends apart; a
  linear field in the notation of the stored number (`wviewer::num_out`), a logarithmic one
  in the viewer's spelling (`wviewer::num_figs`).
- `wviewer::axes_ok`: a field that still says what the dialog put in it is handed on as
  the stored number (`raw` of `wviewer::axes_load`) on EVERY axis: `10^<power>` on an axis
  that is and stays logarithmic (as before), the stored number on a linear one (new), the
  value with all its figures when the Log tick moves in the same OK. A field typed to say
  what the other, untouched field of its axis shows goes on as that other end's stored
  number, so the judge refuses the two as equal; the sentence prints the number as a field
  of that axis shows it.

Not changed: `wviewer::log_val`, `wviewer::axes_judge`, `wviewer::axes_load`,
`wviewer::axes_write`, `wviewer::move_trace`, `wviewer::move_traces` and their lines, the
engine.

Other files: `src/startup_quiz_bank.tcl` (two questions, `wv-split-axis-kind` and
`wv-axes-eight-figures`, topic `Waveform viewer axes`; proofs true, `test_startup_quiz` on
both arms), `doc/claude/specs/waveform_viewer.md`, `tests/run_regression.tcl` (the suite in
`hcases` and `dcases`), issue 1930 (Open 1 and Open 10 marked settled, its stamp's count 11
to 9, the sentences that said the old state), `tests/headless/wave_split_1942/` (six files: two session logs written by the Tcl of `69c1848f5`, one written by the
second pass's Tcl, and what each session showed at its end).

## Second pass (after the second reader)

What the reader found is in `/home/analog/gbs15/driver/verify5_W.md`. I had changed the
code before I ran its probes; what the first cut did is in the reader's logs, which I read
(`Wv5/logs/ub_session_lines_before_after.out`, `so_after.out`, `sb_after.out`), and copies of
the three probes were run on the repaired tree (`/home/analog/gbs15/R5/W/r5/`, below).

**Procs changed in this pass**: `wviewer::move_trace_in_graphs`,
`wviewer::split_graph_in_graphs`, `wviewer::split_strip`,
`wviewer::move_trace_to_new_strip`, `wviewer::split_target_strip`,
`wviewer::strip_menu_build`, `wviewer::trace_menu_build`, `wviewer::field_num`,
`wviewer::axes_shown`, `wviewer::axes_ok` (the sentence of equal ends only). New in this
pass: `wviewer::born_rule`, `wviewer::born_note`, `wviewer::born_why`, `wviewer::num_out`,
`wviewer::field_pair`.

1. **A session log written before the change replays as it was written** (the reader's
   M1). The mark as the driver named it; see the list above. The plain move lines carry no
   mark, because after point 3 a plain move does what it did before. Seen in the user's
   form: the reader's Before session, given to `replay_action_log_run` on the repaired tree
   (`r5/logs/ub_session_lines_before_after.out`): `g1 {minus} X 1e3 .. 100e3 logx=0`, its
   dialog `1e3` and `100e3`, as on the reader's Before run; the viewer says the one line
   about the word `kind` (quoted in the issue file from this run).
2. **Two ends eight figures cannot tell apart read apart** (M2). The reader's probe `so.tcl`
   on the repaired tree (`r5/logs/so_after.out`, O3): the dialog reads `0.5249814184941
   0.5249814184943 1.25072820081 1.25072820082`; OK with nothing typed: moved=0.
3. **An empty strip that existed keeps its own ticks** (M3). The rule is now for a strip
   the command MAKES. The reader's `sb.tcl` on the repaired tree (`r5/logs/sb_after.out`,
   V2, M1 to M5) reads as on the reader's Before. `test_wave_subwindows` is back to its
   text at `69c1848f5` (SWW8 untouched; the file no longer shows in `git status`).
4. **A linear field keeps the notation of the stored number** (L3): `81030.80261026177`
   reads `81030.803`, `656966.8` as stored, a number stored with an exponent keeps it. The
   logarithmic fields keep the viewer's spelling.
5. **Papers**: the issue file says what `u` gives back (the picture; the strip stores the
   window afterwards), that Log Y of an empty strip that existed is kept, that the figures
   a field shows typed over it change nothing and say nothing; its Open list holds the
   eleven questions the driver named or that follow from this pass.

**Existing rows changed in this pass** (each quotes a line the menu now writes with the
word `kind`): SG9 (the strip menu's command) and SG11 (the line after Graph > Split Strip)
of `test_wave_split_strip`; TG8 (the trace menu's command) of `test_wave_trace_menu`.
Named by the reader and NOT changed: SG6, SG12, TG6, TG17 (their suites call the command
without the word from a file, which runs and writes its line as before: they pass
untouched); MG15 of `test_wave_modes` and TD1, TD2 of `test_wave_viewer` (lines of
`wviewer::move_trace`, not changed). SWW8: put back.

**Rows of the suite, this pass.** Restated: SP1 to SP8, SD2, SD4, SD8, SD9. New: FG7
(notation), FG8 and FG9 (ends that agree in eight, nine and twelve figures; X and Y;
linear and logarithmic), SP9 (the mark), SD4b (the command without the word in a file:
linear, its line without the word, the one sentence, once), SD4c (typed by hand), SD4d (a
wrong word), a third check of FD7 (notation), FD11 and FD12 (a window narrower than eight
figures in the real dialog, linear and logarithmic), RP1 and RP2 (the two session logs of
`tests/headless/wave_split_1942/`, given again with `replay_action_log`, end on the picture
their `.seen` files hold), RP3 (a session of today, given again, ends on its own picture).

How they were seen red:
- on the FIRST CUT (its Tcl kept as `mutsrc/`; `logs/red5_mutsrc.log`): FG7 (both), FG8
  (both), FG9, SP2, SP3, SP5 (second), SP6, SP7, SP9, SD4b, SD4c, SD4d, SD9 (both), FD7
  (the notation check), FD11, FD12, RP1 (both), RP2 (both), RP3. (Further rows are red
  there only because the first cut's procs do not take the new argument.)
- on the Tcl of `69c1848f5` (`oldsrc/`, byte for byte the Before tree's `wave_viewer.tcl`;
  `logs/red5_oldsrc.log`): RP3 and the second checks of RP1 and RP2 red; the first checks
  of RP1 and RP2 GREEN, which is the claim (Before replays its own log to that picture);
  FD11, FD12, SD9, SP2, SP3 green (Before did these right; the first cut did not).

**What a designer would notice that this pass adds**: a script of today that splits a
strip must say `kind` to get what the menu gives (the one line says so). Listed in the
issue file's Limits and Open 9.

**A decision of this pass that is the user's**: an empty strip that a SPLIT uses instead of
making one keeps its own ticks too (the driver's "an empty strip that already exists"). So
with a linear empty strip in the subwindow (Graph > Add Graph on a Bode plot), Split Strip
still gave one linear strip beside the logarithmic ones. THE THIRD PASS CHANGED THIS: an
untouched used strip takes the kind (see "Third pass").

## Third pass (after the reader's second look)

**Reproduced on the second pass's code first** (its Tcl kept as `pass2src/`): the session
`gen2.tcl` on it (Graph > Add Graph, Split Strip from the strip's menu, X 1k to 100k for
the used strip) ends on `{a1 1 ..} {a2 0 {1e3 100e3 ..}} {b1 1 ..}`: the used strip
linear (`logs/gen2_pass2.out`; kept as the fixture `pass2_split`); the suite on that code:
SD14 `{1 0} {0 0} {1 0}`, SD15 `{1 0} {0 0}`, FG10, SD4e, FD11, FD12 red
(`logs/red6_pass2src.log`). The user's-form red is the reader's (`Wv5/logs2/u2a_after_1080.out`);
I did not run the user's form on the second pass's code.

1. **REPAIRED: an untouched `Add Graph` strip in reach.** When `Split Strip` or `Move to
   Separate Strip` USES an empty strip instead of making one and nobody has set an axis of
   it, the strip is treated as the strip the command makes: kind, Y unit, X window. A used
   strip on which something is set keeps exactly that (the reader's `sb.tcl` V2 case: row
   SD16, second half). A plain move or drag onto an existing empty strip is as before the
   issue (rows SP2, SD9).
   - **How "untouched" is known**: `wviewer::strip_untouched`, by COMPARISON with what
     `wviewer::empty_graph` gives a strip: Log X off, Log Y off, no Y unit, no trace. No
     mark at the doors. **What it cannot tell**: a user who wants those defaults on
     purpose and set nothing (an `Add Graph` strip meant to stay linear on a Bode plot),
     and a tick set and taken off again. The stored window is not asked (an empty strip's
     window is what the last fit left, and a trace that lands replaces it in any case), so
     a window typed for an empty strip does not make it "touched".
   - **Replay**: the word says more now. `kind2` is the rule of this pass (the menus give
     it, the lines carry it); `kind` is the rule as the second pass's code wrote it (made
     strips only), and a line with it is given again as it ran then (row RP4, on a log
     that code wrote); no word in a file: as before the issue (RP1, RP2); a log of today
     replays to its own picture (RP3, with an `Add Graph` strip in reach).
   - User's form, the reader's A6 steps (`ua6.tcl`; `logs/ua6_pass3_1920.out`,
     `logs/ua6_pass3_1366.out`): the Bode plot, Graph > Add Graph, Graph > Split Strip:
     `g1 {minus} X 0 .. 12 logx=1`; a box in strip 0: both strips on `3.0382959 ..
     6.3619099` (`2.1625837 .. 5.984719` on the smaller screen), Log X on both; `u`, `u`:
     the box, then the split, taken back (the `Add Graph` strip empty and linear again).
2. **REPAIRED: the word on a line without a token.** The commands take the word in the
   token's place (`wviewer::born_args`): `wviewer::split_strip 0 kind2` splits in the open
   viewer (row SD4e). The note's words are true of that.
3. **REPAIRED: entry names.** Checked against the menus as printed: Graph > `Add Graph`
   (I had written `Add Strip`), Graph > `Split Strip`, Graph > `Axes...`, Graph > `Shared X
   Axis`, `Move to Separate Strip` (the trace's menu), Tools > `Replay action log...` (I
   had written `Replay Action Log`), Tools > `Launch ASE-L`, Session > `Load State`.
   Corrected in the issue file, the spec, the suite's row names and my comments. The two
   quiz questions name `Split Strip`, `Move to Separate Strip`, `Axes...` and `Shared X
   Axis` only.
4. **REPAIRED: the sentence of equal ends quotes what the field shows**: the text of the
   field nobody typed in, with all the figures it holds (rows FD11, FD12, third check).
5. **REPAIRED: a rounding that carries gives a normal number**: `9.99999999999e5` reads
   `1e6` on a linear axis, `999999.999999` reads `1000000`; logarithmic `999999.99999`
   reads `1e6` (row FG10).

**Procs changed in this pass**: `wviewer::split_graph_in_graphs`, `wviewer::split_strip`,
`wviewer::move_trace_to_new_strip`, `wviewer::split_target_strip`,
`wviewer::strip_menu_build`, `wviewer::trace_menu_build`, `wviewer::born_rule`,
`wviewer::born_note`, `wviewer::born_why`, `wviewer::field_num`, `wviewer::axes_ok` (the
sentence of equal ends). **New in this pass**: `wviewer::strip_untouched`,
`wviewer::born_word`, `wviewer::born_args`. `wviewer::move_trace_in_graphs` is as the
second pass left it.

**Existing rows changed in this pass**: SG9 and SG11 of `test_wave_split_strip`, TG8 of
`test_wave_trace_menu` (the word in the menu's command and its line is `kind2`).

**Rows of the suite, this pass.** New: FG10 (carry), SP10 (`wviewer::strip_untouched`),
SD4e (the word in the token's place), SD14 (Add Graph, Split Strip, a box: the windows
and Log X of every strip; `u`), SD15 (the same for Move to Separate Strip from the
trace's menu), SD16 (a used strip with Log Y set, and one with Log X set under a linear
strip, keep what was set), RP4 (a log the second pass's code wrote), a third check of
FD11 and FD12. Restated: SP6, SP7, SP9, RP3 (an `Add Graph` strip in reach), and every row
that gave the word. Red on the second pass's code (`logs/red6_pass2src.log`): FG10, SP6,
SP9, SP10, SD4e, SD14, SD15, FD11, FD12, RP3; RP4 is green there (that code replays its
own log), SD16 green there (it kept every used strip). Rows that give `kind2` are red
there only because that code does not know the word.

**After the last edit of code and rows** (01:29), one at a time, private display: the new
suite PASS, 77 checks with a display (also on a 1366x768 display, `logs/s8_1366.log`), 26
without; all 46 registered `test_wave_*` suites: with a display 46 PASS, without one 45
PASS and `test_wave_viewer_geometry` skipping itself (`logs/p2_fam_disp.sum`,
`logs/p2_fam_nogui.sum`); `test_replay_door_1619` 65 / 63, `test_startup_quiz` 429 / 344,
and without a display `test_issue_stamp` 102, `test_home_isolation` 123,
`test_ase_saved_results_1705` 79 (`logs/p3_nogui.sum`). AFTER those runs the Tools menu's
entry name was corrected in comments of `src/wave_viewer.tcl` and in three row names of
the suite (no code); the new suite on both arms, `test_startup_quiz` and
`tclsh tests/headless/issue_stamp.tcl` were run once more after it (`logs/s9*.log`).

**Open after this pass** (the issue file's Open list, twelve): a trace moved or dragged
onto an existing empty strip (as before the issue); how an untouched strip is known; the
word `kind2` and an unmarked command in a file; and the ones of the second pass.

## Closing pass (after the reader's third look, 01:52 to about 02:00)

- **A wrong word in the token's place** (`wviewer::split_strip 0 kind3`, `... 0 Kind2`) is
  refused with a sentence about the word: a word there that is not the token of an open
  viewer, with no rule word after it, is answered by `wviewer::born_why` in its second
  form. Row SD4f.
- **Both ends typed equal** are quoted as typed (`0.1234567890123`): `wviewer::axes_ok`
  hands the sentence the judge's number as it is when no field of the two is untouched.
  Row FD13.
- Procs changed: `wviewer::born_why`, `wviewer::split_strip`,
  `wviewer::move_trace_to_new_strip`, `wviewer::axes_ok`. Nothing else.
- SD4f and FD13 seen red on the third pass's code (its Tcl kept as `pass3src/`;
  `logs/red7_pass3src.log`: exactly these two fail, FD13 with `(0.12345679)`).
- **SD16 and RP4 are guards, not rows seen red**: both are green on the second pass's
  code. SD16 guards that a used strip on which the user SET a tick keeps it (the first
  cut broke that; the third pass's rule for an untouched strip must not reach it). RP4
  guards that a line holding the word `kind` runs as the second pass's code ran it.
- Papers: the issue file's limits and Open 12 name the strip made linear on purpose and
  then emptied; Open 13 is the older Y unit of an emptied strip. Thirteen Open entries.
- After the last edit (`logs/s10*.log`, `logs/p4_nogui.sum`): the new suite PASS, 79 checks
  with a display (also at 1366x768), 26 without; `test_wave_axes_dialog_1927`,
  `test_wave_subwindows`, `test_replay_door_1619`, `test_startup_quiz` without a display:
  PASS; `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`. The rest of the family
  was not run again in this pass.

## Rows of the first cut, and how each was seen red

On the Tcl of `69c1848f5` (`logs/red5_oldsrc.log`, `logs/red3_oldsrc--nogui.log`): FG1 to
FG5, SP1, SP4 to SP8, SD2 to SD8, SD10 to SD13, FD1, FD5, FD7 red. Green there because they
state what must not move: AA0, FG6, SD0, SD1, FD2, FD3, FD4, FD6, FD8, FD9, FD10, AZ1. Seen
red by taking a line of the change out (first cut, `logs/red_mut1.log`,
`logs/red2_mutsrc.log`): FD3, FD5, FD6, FD9 (the hand-over of the stored number), FD10 (the
equal-ends branch). Not seen red: FD2, FD4, FD8, SD1, FG6.

Rows of other suites brought along in the first cut: LG3 and the tolerance of LX4 of
`test_wave_axes_dialog_1927`.

## What ran after the last edit, both arms (`run_suites.sh`, private display, one at a time, `nice -n 15 ionice -c 3`)

- The new suite: PASS, 66 checks with a display, 23 without (one `skip:` line there).
- Every registered `test_wave_*` suite (the 46 names of `logs/wave_registered.txt`), each
  alone: with a display 46 PASS (`logs/p2_fam_disp.sum`); without one 45 PASS and
  `test_wave_viewer_geometry` skipping itself (`logs/p2_fam_nogui.sum`). Among them
  `test_wave_axes_dialog_1927` 220 / 77, `test_wave_subwindows` 610 / 302,
  `test_wave_split_strip` 223 / 80, `test_wave_trace_menu` 407 / 71, `test_wave_modes`
  489 / 212, `test_wave_viewer` 535 / 59.
- Without a display (`logs/p2_nogui.sum`): `test_startup_quiz` 344, `test_issue_stamp` 102,
  `test_home_isolation` 123, `test_ase_saved_results_1705` 79, all PASS.
- Not run: `test_wave_markers` (not a registered suite; it times out with a display, issue
  1488). `test_ase_ckpt_settle_1776`, named in COMMON.md, is not a file of this tree.

## The user's form

`/home/analog/gbs15/R5/W/start.sh test_ac uw.tcl` (the user's start line from the copy, a copy
of `~/.xschem` in a throwaway HOME, a private Xvfb with openbox; Tools > Launch ASE-L, Load
State `ngspice_state1`, the transient switched off in memory, Netlist and Run), on the last
state at 1920x1080 (`logs/uw_pass2_1920.out`) and 1366x768 (`logs/uw_pass2_1366.out`), and on
the Tcl of `69c1848f5` (`logs/uw_old_1920.out`).

- Graph > Split Strip: `g0 {out} X 0 .. 12 logx=1`, `g1 {minus} X 0 .. 12 logx=1`.
- A box in strip 0: both strips on `3.0382959 .. 6.3619099` (old: the linear strip got
  those powers as values).
- Graph > Axes...: `1.0921842e3`, `2.3009644e6`, `24.897835`, `80.445168`. OK with nothing
  typed: nothing moved, no step. X max `100k` typed: X min on the rect is still
  `3.0382959`.
- X max typed as X min shows: the dialog stays, `X min and X max are the same number
  (1.0921842e3), a window of no width. Give two limits that differ, or leave both fields
  blank for an automatic axis.` The sentence wraps (label 476x84), the OK button's lower
  edge is at 1069 of 1080 and at 306 of 768.
- Undo, the hand list: split, box, X max typed. `u` until nothing changes: four presses
  (the typed end, the box, the split, and one older step, Open 11 of the issue file);
  after the third the picture of the strip before the split is back. `U`: four presses,
  the same states forward. The same count on the Tcl of `69c1848f5`.
- The cure the tip names (a linear strip on purpose): Graph > Axes... on strip 1, Log X
  unticked, OK with Shared X off: `g1 {minus} X 1 .. 1e+12 logx=0` beside the logarithmic
  `g0`; `u` puts it back.
- The cure the one line names (the word `kind`): rows SD2 and RP3, and the menus.
- No autosave file, `modified=0`.
- Not driven in the user's form in the second pass: a deep wheel zoom and a linear field
  above a thousand (fixture rows FD11, FD12, FD7 and the reader's `so.tcl`); the real
  Command window for "typed by hand" (row SD4c clears the name of the file being read;
  the Command window's own mark is issue 1930's, row LX17 there).

## States beside the item (`p2.tcl`, `p3.tcl`, `p4.tcl` of the first cut; the reader's `sn.tcl`, `sg.tcl`)

- Shared X on, a box, then split: the new strips logarithmic on the box; `u` back to it.
- Two subwindows: a split in the first leaves the empty strip of the second alone.
- A subwindow of two kinds made on purpose, Shared X on: an X typed for the linear strip
  moves every strip, each in its own unit; OK with nothing typed moves nothing; `u` exact.
- A state holding a logarithmic strip above a linear one, saved and restored: as saved
  (the reader loaded states written by Before as well).
- Not tried: two viewer windows, a run under way, a block one level down, a drag of a
  trace with the mouse (the commands of the menu and of the drop were called).

## Decisions that are the user's (the issue file's Open list holds them as questions)

1. A trace moved or dragged onto an empty strip that is already there leaves its ticks
   as they are (as before the issue). A strip a split or Move to Separate Strip USES
   takes the kind when nobody set an axis of it (third pass), told by comparison with
   the defaults: a default wanted on purpose cannot be told.
2. A trace of another analysis leaving a logarithmic strip makes a logarithmic strip.
3. Log Y is not taken.
4. The Y unit (`yunit`) is taken; beyond the card's letter. To take it out: the three
   lines of `wviewer::move_trace_in_graphs` under `born`, rows SP8 and SD13.
5. Move to Separate Strip follows the rule.
6. The linear fields hold eight figures too.
7. The figures a field shows, typed over it, change nothing and say nothing.
8. A number typed with more than eight figures reads in eight on reopening.
9. The word `kind2` (and `kind` kept for a line the second pass wrote), a command without
   a word in a file running the older way, the sentences.

## Older defects met beside the item (not cured)

- After `u` a strip that was automatic is fixed and does not follow the next run (the
  reader's M4; the rows compare the picture only). Open 10.
- The first `u` after an AC run turns the Bode plot linear (`logs/uw_old_1920.out`, step 3;
  confirmed by the reader on Before). Open 11.
- A strip of traces with mixed units gets no Y unit on its split strips.
- A replayed log leaves Graph > Axes... open (the reader's list).

## Files (`git status --short`)

```
 M doc/claude/issues/1930-waveform-viewer-a-logarithmic-axis-takes-and-shows-the-values-and-shared-x-typed-for-any-strip-moves-the-strips-that-share-it.md
 M doc/claude/specs/waveform_viewer.md
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_axes_dialog_1927.tcl
 M tests/headless/test_wave_split_strip.tcl
 M tests/headless/test_wave_trace_menu.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1942-waveform-viewer-a-strip-split-from-another-takes-its-axis-kind-and-a-field-of-the-axes-dialog-holds-eight-figures.md
?? doc/claude/left_1915_batch/receipts/R5-W-fix.md
?? tests/headless/test_wave_split_keeps_axis_kind_1942.tcl
?? tests/headless/wave_split_1942/
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when I got it.)

## Left

- The full regression: the driver's.
- Rows not seen red: FD2, FD4, FD8, SD1, FG6 (they state what must not move and no single
  line of the change makes them).
- The user-form runs write the session log as `/tmp/Xschem.log[.N]`, as the reader's did;
  mine are left there (they cannot be told from another session's by name).
- The probe folder holds what it had when I got it (the fourth round's `f1.py`, `d1.py`,
  `t1.py`, `u2.tcl`, `x1.tcl`, `ckpsrc/`) beside mine: `p1.tcl` to `p4.tcl`, `q1.tcl`,
  `gen.tcl` (it wrote the fixture logs), `uw.tcl`, `fam2.sh`, `logs/`, `oldsrc/` (the Tcl of
  `69c1848f5`), `mutsrc/` (the first cut's Tcl), `r5/` (copies of the reader's probes,
  writing there), and `home/`, a copy of the user's settings made in the fourth round.
