# R11-W: a device's count: a ceiling in the limits table; a corrected count is said where you look (issues 2153 and 2154)

Item W of the eleventh round, builder's receipt. Copy `/home/analog/g11w` at the round's trunk
`3dc409451`; the code before the round `/home/analog/g11o` (read only, not started); probes and
logs `/home/analog/gbs15/R11/W/`. Started 11:30:35 (MST, 2026-12-10, by `date`); the limit was
13:00:35; papers closed at the time under `## About my own runs`. Both issue numbers are used.

### Repair pass 1

Started 13:48:59 (MST, by `date`), limit 14:43:59; the rulings
`/home/analog/gbs15/R11/rulings11_W1.md` on the reader's report
`/home/analog/gbs15/driver/verify11_W.md` (its findings are "the reader's F<n>" below; my own
three of the first pass are B1 to B3). Probes and logs of this pass:
`/home/analog/gbs15/R11/W/rp1/` and `fam/r1*.verdicts.txt`. Nothing that is the user's choice
is built; nothing is committed.

- **R1, built as ruled.** `devlim::say`: where there is no display (`::has_x` unset or 0) the
  whole sentence is written once on the standard error, `warning: <the Command window's
  sentence>`; with a display the proc does what it did (Command window, and the short form in
  the status line for a count). It holds for every correction of that door: `2.5`, `0`,
  `1001.5`, `5000`, a size. Not built: the card's other option (the typed command refuses a
  number it corrects). The owed ruling `rule/2062` asks ANOTHER question (whether the typed
  command raises or answers for a value NOT taken, and what a corrected number that changes
  nothing answers): it is not answered and not touched. Issue 2062's Limit that read "without
  a display, and in a script, nothing is said for a corrected number" is turned.
  Rows (group E of `test_count_correction_said_2154`, the doors of the reader's
  `Wv/p1_doors.tcl`, standard error and standard output read through a channel transform):
  E1 the typed command with `5000`, `2.5`, `0`, `1001.5`; E2 `-fastundo` and the whole-string
  form; E3 a count that is taken and a word that is refused add nothing; E4 a size. Seen red:
  the one line taken out of `devlim::say` for one `--nogui` run gave E1, E2, E4 red (3 FAILED,
  12 passed, `fam/r1red2.*`); the file was put back and its checksum compared. With a display
  nothing is added: the same rows read an empty standard error there, and S1 to S5 hold "once".
  **Suites that read the standard error of a `--nogui` correction**: the grep the ruling
  names (`set to`, `must be a whole number`) is wide, since `set to` is in many suites;
  narrowed to the suites that set an attribute (`setprop instance`, `allprops`,
  `apply_properties`) on a device of a library with a limits rule AND read a standard error
  (`rp1/stderr_suites.txt`): my two, `test_opa_engine`, `test_op_annot` and
  `test_undo_link_symbols`. All ran on `--nogui` after the change and are green; with the
  limits' family below (which reads the Command window stand-in, the status record and the
  answer) NO older row turned.
- **R2, built as ruled; Before measured first.** Before (the four source files of HEAD in
  place for one `--nogui` run of `rp1/p_load.tcl`, then put back, checksums compared): a load
  of a sheet with 300 resistors `ns=0` printed **300 lines** (`rp1/before_300_ns0.err`;
  `RA0 (res_high_po_0p35): ns=0 must be a whole number >= 1` and 299 like it), so the older
  kinds flooded the same way and the grouping holds for EVERY rule of the standing check: a
  CONFIRM card. Built in the one place the standing check prints: `drc_check_as` (C,
  `src/editprop.c`) hands its list `devlim::drc_lines` through the new `devlim::drc_group`
  before it prints (one `tcleval`, guarded on the proc being there). Up to three devices that
  break the same rule (the cell's prefix at a netlist, the attribute, the rule's words) keep a
  line each; from the fourth on ONE closing line: `and 297 more devices the same way (ns must
  be a whole number from 1 to 1000): RA3, RA4, RA5, ...`. After: 300 devices 4 lines, 4
  devices 4 lines (`and 1 more device ...: RA3`), 3 devices 3 lines (`rp1/after_*.err`). The
  form's `OK`/`Apply` on one instance and the typed command go through `devlim::say`, not this
  list: untouched. To undo: take the one `tcleval` out of `drc_check_as`, or in a session
  `rename ::devlim::drc_group {}` (row D9 holds that every device then has its line).
  Rows (group D of `test_count_ceiling_2153`; with a display what the Command window is told,
  without one the list the check prints from): D1 one device, D2 three, D3 four, D4 300, D5 a
  reload, D6 a top sheet and the way down into a block that holds four, D7 a second tab (a
  display), D8 the proc's rule by itself (another rule's devices, a line of another shape, a
  cell's prefix), D9 the way back. Seen red: with `devlim::drc_group` answering its lines
  unchanged for one `--nogui` run, D3, D4, D5, D6 and D8 were red (5 FAILED, 44 passed,
  `fam/r1red3.*`); put back, checksum compared. Not read by a row: the standard error of the
  C side without a display (measured by the probe instead) and the netlist's box (no netlist
  is made here; by reading, `drc_check_cell` collects its lines through `drc_check_as`, so
  they are grouped cell by cell; D8 holds the cell's prefix on the proc).
- **R3, built as ruled, narrow.** `examine` of `sky130_geometry_cleanup.py`: a count the
  utility itself writes is held to the table's ceiling, and its reason names the range. A
  plain whole count above the ceiling (`ns=5000`) is left and unnamed: NOT built, card O2
  rewritten. Rows: GC8's list gained `1e30`, `1001.5`, `5e3`, `+5000` (the utility against
  `devlim::corrections`, instance for instance); new GC8c on a scratch sheet under the
  suite's scratch folder with `SKY130_GEOMETRY_CLEANUP_DIR` set there: preview, then
  `--apply-all`, reads `RC1=1000 RC2=1000 RC3=1000 RC4=5000 RC5=1000` for `1e30`, `1001.5`,
  `5e3`, `5000`, `1000`. Seen red on the utility before this pass's change (`fam/r1red.*`):
  GC8 (31 digits, 1002, 5000 against the form's 1000) and GC8c
  (`RC1=1000000000000000019884624838656 RC2=1002 RC3=5000 ...`). No netlist of any count.
- **R4, rows and papers.** Rows in `test_count_correction_said_2154`: M1 the unsaved mark
  after a typed correction; G1 the mark after the form's `OK`; G2 Return and Escape in the
  field; G3 a click in another field as the way out; C1 a scope of several (`xschem
  apply_properties all ...`: what the Command window and the status record hold); G4 another
  tab in front (the reader's F8, as built); F5 a read-only sheet (the reader's F6, as built).
  M1, C1 and the G rows were written to what the product does and were not seen red by
  themselves. Papers: issue 2153's Limits and Open list (when the standing check names a
  file's count; the doors that set a count another way; the closing line; the standard
  error; the utility), issue 2154 (the SHOWN instance; the Limits of the reader's F5, F6, F8,
  F13; Open 4), issue 2062 (one Limit), the spec and the README (one sentence each).
- **R5, cards only.** Nothing built. The defect cards D1 to D4 and the open card O4 are in
  the one list under `## Cards`; O1 and O3 stay, O2 is rewritten.

**Procs changed** (full names; one C function, `drc_check_as`, in the repair pass):

- `src/editprop.c`: `drc_check_as` (one `tcleval` that hands `devlim::drc_lines` through
  `devlim::drc_group` before the lines are printed). Item X changes other functions of this
  file: `## Join`.
- `src/property_form.tcl`, repair pass: `devlim::say` (the standard error where there is no
  display); **added** `devlim::drc_group`.

- `src/property_form.tcl`: `devlim::corrections` (the count's sentence; a corrected COUNT's fix
  carries a fourth element, the short form), `devlim::violations` (the sentence),
  `devlim::rule_text` (a count with a ceiling), `devlim::say` (ONE argument list changed: a
  second, optional parameter `{short {}}`; no suite stands in for it or renames it: grep of
  `tests/` for `proc (::)?devlim::` and `rename (::)?devlim::` finds only `devlim::spec` in
  `test_opa_window`), `devlim::clamp_edit` (hands the short form on: one line) and
  `slickprop::limits_check` (hands it on with `In the form:` in front: the field is what is
  set there). **Added**: `devlim::whole_text`.
  NOT changed, though the plan's row names them: `devlim::judge` (a count is not judged there)
  and `devlim::not_taken` (it takes its words from `devlim::corrections`, so its sentence
  follows). `devlim::spec`, `devlim::register`: as they were.
- `sky130A/xschem_libs/sky130_fd_pr/sky130_limits.tcl`: `sky130_limits::spec` (a `count` line's
  second value is handed on as the rule's max).
- `sky130A/xschem_libs/sky130_fd_pr/sky130_res.tcl`: `sky130_res_limits` (the same ceiling),
  `sky130_res::field_tips` (the tip's words), the comment above `sky130_res_limits`.
- `sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_limits.txt`: the header's `count` line and
  the line `res_*  ns count 1 1000`.
- `sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_cleanup.py`: `examine` (the words of a
  corrected count; no count is brought down).
- `sky130A/xschem_libs/sky130_fd_pr/README.md` (the paragraph on `ns`),
  `doc/claude/specs/sky130_geometry_guards.md` (one paragraph).
- `src/startup_quiz_bank.tcl`: two questions added after `sky-res-series`
  (`sky-res-count-ceiling`, topic `sky130 symbols`, which is now FULL at six;
  `propform-count-corrected-said`, a new topic `Property form`, one); one proof literal of
  `setprop-count-not-taken` turned (the resistors' own rule now reads `ns 1 1000 {} count`).
- Tests: `tests/headless/test_count_ceiling_2153.tcl` and
  `tests/headless/test_count_correction_said_2154.tcl` (new, both lists);
  `tests/headless/test_setprop_not_taken_said_2062.tcl` (five rows' words),
  `tests/headless/test_sky130_res_series.tcl` (RS16a's rule and words, RS16b, F7),
  `tests/headless/test_sky130_geometry_guards.tcl` (T10's rule, R1's hover line);
  `tests/run_regression.tcl` (two lines in each list, before
  `"headless/test_no_untitled_litter"`).
- Papers: issues 2153 and 2154, this receipt.

## What is built

**Issue 2153, the ceiling.** "Today" measured first (the suite on the unrepaired code, and the
form pressed): `xschem setprop instance RD2 ns 1e30` answered `RD2` and stored
`1000000000000000019884624838656` with `... must be a whole number >= 1; ns set to
1000000000000000019884624838656`; the form's `OK` did the same; `5000` was taken without a
word. The card's "Today" is right.

The cause: the limits already hold a count to a max where a rule states one
(`devlim::corrections`, `devlim::violations`), and no rule stated one: the table's `count` line
has a minimum only, and `sky130_limits::spec` handed `{}` on as the max. Built: the table's
line states the ceiling (`res_*  ns count 1 1000`), `sky130_limits::spec` hands it on, the
resistors' own rule `sky130_res_limits` states the same number (row T1 holds table, rule and
README to one number), and the sentence names both ends through one helper
(`devlim::whole_text`): the clamp, the standing check, the form's hover line and, through the
clamp, the typed command's refusal of issue 2062.

Which counts get the ceiling: the kind `count` of the table, the count the NETLIST writes out
as that many devices. This tree has one: `ns` of every `sky130_fd_pr/res_*` cell
(`sky130_res_series` writes the chain). Not the kind `whole` (a MOSFET's `nf`,
the simulator's to read), not `mult`/`m` (no rule). gf180 and IHP have no count rule.

Searched before the fix, read only: the tracked `.sch` and `.sym` files of the tree and the
`.sch` files under the user's tree's `sky130A` and `xschem_library` for an `ns` of four digits
or more: none. No real design is above the ceiling.

Each road keeps its way:

| road | a count above the ceiling | what is no number |
|---|---|---|
| typed `xschem setprop instance <name> ns <value>` (also `-fast`, `-fastundo`) | corrected to 1000, the warning, the name as the answer (as `ns 0` is corrected to 1) | not taken, raises (issue 2062), now with both ends |
| the property form: leaving the field; `OK`/`Apply` | the field shows 1000; 1000 stored | back to what the count held (else 1) |
| the whole-string form (`allprops`) | 1000, the warning, the name | back to what the count held |

**Issue 2154, said where you look.** "Today" measured: after each correction the status line
was as it was (the S, F and L rows red with the one call taken out). Built: a corrected COUNT's
fix carries a short form (`ns set to 1000 on RD2: ns=5000 must be a whole number from 1 to
1000`), and `devlim::say`, the one place the form's focus-out check and the apply say a
correction, gives it to `xschem::field_say` (issue 1988's rule) beside the Command window's
line. Where the form's field is left (`slickprop::limits_check`) nothing is on the sheet yet,
and the line says so: `In the form: ns set to 1000 on RD2: ...` (rows F1 and F5; the first
cut said the bare short form there, which read as a change of the sheet after `Cancel` and on
a read-only sheet). The road still corrects and answers as before; nothing is refused; the OP Analyzer's
Apply goes on (it varies sizes, which have no short form: `test_opa_window`, `test_opa_engine`
green).

## Rows, and how each was seen red

`test_count_ceiling_2153` on the code before the change (my copy before any edit, `--nogui`:
`red_2153_nogui.txt`, 30 red, 8 green; then with the four source files put back to `HEAD` for
one run with a display: `red_2153_display.txt`, 33 red, 8 green; the files were restored and
their checksums compared):

- red: T1, A0 to A3, A5 to A9, B1 to B3, C2, the typed edit of a file's count (then named C3,
  now C4), H1, each in both passes (the resistors' own rule, the workarea's table), and F1 to
  F3. Rows C2b (the symbols' own `drc=` check: the same sentence as C2) and today's C3 (what is
  no number given over a file's count) were added after those runs and were not seen red by
  themselves.
- green before and after (controls: what must not change): A4 (999 and 1000 taken), C1 (a
  file's count is as the file has it and an edit of another attribute leaves it), N1, N1b (a
  count rule without a ceiling keeps `>= 1`), N2 (an attribute with no rule), N3 (a finger
  count has no ceiling).

`test_count_correction_said_2154`: with issue 2153 in and the status line's call not yet
written, `--nogui` (`red_2154_nogui.txt`): S1 to S5 and K4 red, K1 to K3 green; with the call
taken out of `devlim::say` for one run on each of the other arms (`red_2154_arm.txt`,
`red_2154_arm--logdir.txt`): S1 to S5, F1, F2 red, and L1 red with the log on; restored,
checksum compared. Green before and after: K1 (a count that is taken), K2 (the typed refusal),
K3 (a size and a finger count: the Command window alone), F3, L2. Rows F4 (`Apply`) and F5 (a
read-only sheet) were added after those runs and were not seen red by themselves: they read
the same call as F2 and F1.

Rows turned in other suites, each because the words or the rule changed: five lines of
`test_setprop_not_taken_said_2062` (the two sentences `SAY_BRACE` and `SAY_WORD` that its N, C
and S rows read; K2; K7b; K7c),
`test_sky130_res_series` RS16a (rule and sentence), RS16b, F7; `test_sky130_geometry_guards`
T10 and R1. GC8 of `test_sky130_geometry_cleanup` (the utility's sentences against the form's)
holds because the utility's words were changed with the form's.

## What changed that nobody asked for (measured against the code before)

1. Every sentence about a sky130 resistor's count reads `must be a whole number from 1 to
   1000` where it read `>= 1`: below the minimum too, issue 2062's refusal, the standing check.
   The brief asked for one form of words; confirm card `count-sentence-names-both-ends`.
2. The standing check now names a count above 1000 that is in a file (`warning: R5
   (res_high_po): ns=5000 must be a whole number from 1 to 1000`, rehearsed on the user's
   start line): at a load, a reload, a way down, a new tab and a netlist, and after an edit
   only at the form's `OK` or `Apply` of that instance. Inherent in a ceiling "in the limits
   table"; confirm card C3.
3. The typed one-token command says its corrected count in the status line too (it goes
   through the same `devlim::clamp_edit`); confirm card
   `typed-count-correction-is-said-in-the-status-line-too`.
4. The form's hover line for `ns`: `Number of series segments (a whole number from 1 to 1000)`
   and `Allowed: a whole number from 1 to 1000`.
5. The cleanup utility's sentence for a count it corrects inside the range names both ends.
6. A session log of an earlier day with `ns 5000` as a command replays to 1000.
7. `devlim::corrections` answers a fourth element for a corrected count. Its readers in the
   tree take three (`lassign`, `lindex`): `slickprop::limits_check`, `devlim::clamp_edit`,
   `devlim::not_taken`, GC8's loop.
8. Repair pass 1: the standing check's lines are grouped for EVERY rule, not only the
   ceiling's (a sheet with many widths off the list gets three lines and a closing line where
   it got a line each). Confirm card C4.
9. Repair pass 1: without a display the standard error of a script holds a `warning:` line
   for every number the limits correct on the typed command and the whole-string form (a
   size too), where it held nothing. Confirm card C5.
10. Repair pass 1: the cleanup utility writes 1000 where it wrote a count above the ceiling
    for a value it corrects (`1e30`, `1001.5`, `5e3`). Confirm card C6.

## States beside the item, and what each did

- no display: both suites' S, A, B, C rows run there; `xschem get statusmsg` holds the short form.
- a sheet loaded from an older file with a count above the ceiling: loads as it is, named by
  the standing check, the form opens with 5000 in the field, `OK` with nothing typed leaves it
  (rehearsal `Wfile_1366`).
- the form on 1366x768 and 1920x1080 under openbox, the user's start line and settings copy:
  the form `539x555`, `OK` in view on both; no line or widget was added to the form.
- undo: one `u` after a corrected count gives the count before back (A5, B1, S2, C3; the key
  `u` in the rehearsal took `ns` off R6 again). `U` was not pressed.
- the session log on: L1 (the typed line, nothing of the status line), L2 (a replay ends well
  with the same count).
- `Apply` (row F4) and a read-only sheet (row F5: the field is corrected and said as a thing of
  the form, the count on the sheet is as it was).
- NOT driven: a second tab or window in front while the form's field is left or `OK` is
  pressed (the line goes to the status line of the window the editor is on at that moment);
  several instances in the form's `Apply to` scope (by reading: each says its line, the status
  line keeps the last); an instance one level down; the OP Analyzer's Apply with a count (it
  varies sizes only).
- Time and memory: no measurement made. The change adds one `xschem statusmsg` call per
  corrected count and one small proc call per sentence; nothing runs at a load that did not.

## Gaps I know of

- A count above the ceiling in a file is still netlisted as written (the brief: no guard in the
  netlister). With a very large count the netlist still does not end. Card O1.
- The cleanup utility holds the counts it writes to the ceiling (repair pass 1) and still
  leaves a plain whole count above it without a word. Card O2.
- A count set by `xschem instance ...`, a copy or a paste is not held to the ceiling and is
  said nowhere until the next load (the reader's F10). Card O1.
- Only a count's correction goes to the status line; a size's and a finger count's stay in the
  Command window alone. Card O3.
- The status line's words are the Command window's (`set to`). After `u`, or after a later
  edit of the count that is taken, a line that still stands still reads `set to ...` until the
  editor's own rule takes it down. In the issue's Limits; B2 below.
- With a main window taller than the screen the status line, and the sentence, are out of
  view (the reader's F13). Card O4.
- No netlist was made by any row, probe or rehearsal, so nothing here measures the netlist of
  a count at the ceiling (1000 devices; the tenth round's reader measured `1e3` as 1000
  devices on the same code path).

## Cards

One list, as it stands after repair pass 1. "The reader's F<n>" is a finding of
`/home/analog/gbs15/driver/verify11_W.md`.

**Confirm** (built; a choice made to build at all; each is in an issue's Open list or Limits):

- C1 `count-above-the-ceiling-is-corrected-on-the-typed-command` (2153 Open 1): corrected to
  1000 as a count below the minimum is corrected to 1; the other way: not taken, raises. On
  the code before the round that command corrects a NUMBER below the minimum (`ns 0` gives 1:
  row K3 of `test_setprop_not_taken_said_2062`) and refuses only what is no number, so "the
  same sentence as below the minimum" is the correction. If the user wants the refusal: in
  `devlim::not_taken`, a number whose rounded value is above the rule's max is answered as
  not taken (a few lines), and rows A1 to A3, A5, A9 and C4 of `test_count_ceiling_2153` and
  S4, L1, L2 and E1, E2 of `test_count_correction_said_2154` turn.
- C2 `count-sentence-names-both-ends` (2153 Open 2): the words `must be a whole number from 1
  to 1000`, below the minimum too; `Allowed: a whole number from 1 to 1000`.
- C3 `standing-check-names-a-count-above-the-ceiling-in-a-file` (2153 Limits): named, never
  changed. When, as the reader measured: at a load, a reload, a way down into a block, a new
  tab and a netlist; after an edit only at the form's `OK` or `Apply` of that instance; a
  typed `setprop` of another attribute says nothing of it.
- C4 `standing-check-says-one-closing-line-from-the-fourth-device-on` (2153 Open 5; repair
  pass 1, R2). Before: a line for every device that breaks a rule, at every load (measured:
  300 lines for 300 resistors with `ns=0`). Now, for every rule of the standing check: three
  devices a line each, then `and <n> more devices the same way (<attribute> <the rule's
  words>): <three names>, ...`. To undo: take the one call of `devlim::drc_group` out of
  `drc_check_as`, or in a session `rename ::devlim::drc_group {}`.
- C5 `corrected-number-is-said-on-the-standard-error-without-a-display` (2153 and 2154
  Limits; repair pass 1, R1): a script's standard error now holds `warning: <the sentence>`
  once for every number the limits correct on the typed command or the whole-string form;
  the standard output, the answer and the exit are as before. To undo: the one line of
  `devlim::say`.
- C6 `cleanup-utility-writes-the-count-the-form-gives` (2153 Limits; repair pass 1, R3): a
  count the utility itself writes (`1e30`, `1001.5`, `5e3` in a file) is 1000, not the 31
  digits, 1002 or 5000 it wrote before; its reason names the range.
- C7 `typed-count-correction-is-said-in-the-status-line-too` (2154 Open 2).
- C8 `words-of-the-status-line-for-a-corrected-count` (2154 Open 3): `ns set to 1000 on RD2:
  ns=5000 must be a whole number from 1 to 1000`, with `In the form:` in front where the
  form's field was set. Its Limits, as built: the status line still reads `set to` after
  `u`, after `Cancel` and after `No` (the last is the ground of the owed ruling
  `device_limit_focus_scope`, which this item does not answer). A read-only sheet gets the
  form's sentence. With another tab or window in front the sentence stands in THAT one's
  status line (its first words `In the form:` keep it true). With the main window taller
  than the screen the status line is out of view (card O4).

**Open** (the user's; not built):

- O1 `count-above-the-ceiling-in-a-file-is-netlisted-as-written` (2153 Open 3). Its ground is
  wider than a file: `xschem instance <symbol> ... {... ns=5000}`, a copy and a paste set a
  count without the limits and it is said nowhere until the next load (the reader's F10).
  Recommended: leave (the load names it). The other ways: the netlister writes the device
  once with the reason, as for a count it cannot read (the netlist's ground: items U and V);
  or those doors are held to the limits too.
- O2 `cleanup-utility-leaves-a-plain-whole-count-above-the-ceiling` (2153 Open 4). After R3
  the utility writes 1000 for `ns=5e3` (a value it corrects anyway) while `ns=5000` (a plain
  whole number) stays and nothing is said of it. Recommended: the same answer for both,
  either `5000` is brought down as the form would, or it is named "for the designer" and
  neither is changed.
- O3 `every-correction-of-the-limits-in-the-status-line` (2154 Open 1). Recommended: yes, the
  same one line for a size the limits set back.
- O4 `correction-is-said-where-the-form-is-not` (2154 Open 4; the reader's F13, new). At
  1366x768 with a main window as tall as the user's the status line lies below the screen's
  edge, and the Command window is under the schematic window. Ways: `form`, one line in the
  form under its fields, as well (recommended); `leave`.

**Defect** (older than the item, beside it; nothing built):

- D1 HIGH `replayed-line-of-a-forms-ok-changes-the-devices-cell` (the reader's F1). The
  session log's line of a form's `OK` or `Apply` (`xschem apply_properties current <id>
  {new} {old} 1`), replayed in a fresh xschem, leaves the instance with no symbol, or, after
  a form was opened on a plain resistor and cancelled, turns a sky130 resistor into
  `res.sym`; the replay answers 1 with no box. Probe `/home/analog/gbs15/R11/Wv/p5_log.tcl`
  and its logs `p5_B_after.log`, `p5_B_before.log`, `p5_C_after.log`, `p5_D_after.log`
  (Before and After the same). Cause: `apply_symbol_prop` reads the Tcl variable `symbol`,
  and the logged line does not carry it. Cure: the cell is the instance's own unless the
  line names another. Recommended: build.
- D2 `word-typed-in-a-count-over-a-scope-of-several-gives-each-the-shown-ones-count` (the
  reader's F7). In the form with `Apply to` on several, what is no number typed in the count
  gives EVERY instance the shown instance's old count (3, 5000, 7 and 1000 all become 2),
  each said in the Command window; one `u` gives them back. Row C1 of
  `test_count_correction_said_2154` reads what is said there. Recommended: build (each keeps
  its own count).
- D3 LOW `setprop-marks-the-sheet-unsaved-when-nothing-changed` (the reader's F11).
- D4 test only `test_apply_properties_readonly-leaves-a-file-beside-a-tracked-cell` (the
  reader's F12; my B1): the suite (not registered) leaves `xschem_library/examples/Q1~.sch`
  beside the cell it loads, on both arms. Cure: a scratch copy of the cell, or autosave off.

**Look** (rehearsed off screen as typed, `reh/logs/W1_1366.txt`, `W1_1920.txt`,
`Wfile_1366.txt`; the start line carries `--norecent`; NO card presses Netlist):

- `look-W1 a count typed too large is held to 1000 and the status line says so`. In a terminal
  at the root of the tree: `rm -rf ~/r11try_w && mkdir -p ~/r11try_w && cp -r
  sky130A/xschem_libs/sky130_tests_ase/test_res ~/r11try_w/`, then `./sky130A/run.sh
  ~/r11try_w/test_res/schematic/test_res.sch --norecent`. (1) Click the resistor `R6` (second
  row, second from the left) and press the key `q` with the pointer over the sheet: the Edit
  Properties form. (2) Click in the `ns` field, type `5000`, press Tab: the field shows `1000`
  and the schematic window's status line reads `In the form: ns set to 1000 on R6: ns=5000
  must be a whole number from 1 to 1000`. (3) Type `abc` into `ns`, Tab: the field shows `1`,
  the status line `In the form: ns set to 1 on R6: ns=abc must be a whole number from 1 to
  1000`. (4) Type `1e30` into `ns`
  and press the form's `OK` button: the form goes, the title gets a star, the status line
  reads `ns set to 1000 on R6: ns=1e30 must be a whole number from 1 to 1000`. (5) Press the
  key `u` with the pointer over the sheet: `ns` is off R6 again. (6) Alt+F5 (the Command
  window takes the keyboard), type `xschem setprop instance R6 ns 5000`, Enter: under the
  typed line `warning: R6 (res_high_po_0p35): ns=5000 must be a whole number from 1 to 1000;
  ns set to 1000`, then the answer `R6`; `xschem setprop instance R6 ns abc`, Enter: `xschem
  setprop: the value was not taken. R6 (res_high_po_0p35): ns=abc must be a whole number from
  1 to 1000. ns is still 1000 and nothing was changed`. (In the rehearsal the two lines were
  put into the Command window's entry whole, then Enter was pressed as a key.) (7) Do not
  press Netlist. File > `Quit Xschem`, `No`.
- `look-W2 a file that came with a count above 1000`. The same two lines with, between them,
  `sed -i '/{name=R5$/,/^ mult=1}$/s/^ mult=1}$/ mult=1 ns=5000}/'
  ~/r11try_w/test_res/schematic/test_res.sch`. (1) The Command window holds `warning: R5
  (res_high_po): ns=5000 must be a whole number from 1 to 1000` (and, as before, a line about
  R5's `W`). (2) Click `R5` (second row, first from the left), key `q`: the `ns` field shows
  `5000`; `OK` with nothing typed leaves it. (3) Do not press Netlist. File > `Quit Xschem`.

  For both: with the copy of the user's settings the main window is 1307x1040, so on the
  rehearsal's screens its status line lay below the screen's lower edge (by 352 px at
  1366x768, by 40 px at 1920x1080); the label is 874 px wide and the line's need is in the
  rehearsal's logs. The words were read from the label.

## Decisions that are the user's

The eight confirm cards and the four open cards above, each with what was chosen and the
alternative; the four defect cards. Nothing of an open or a defect card is built.

## COMMON point 76

Searched: `/usr/bin/grep -rlEi "ceiling|count.*ns\b|\bns\b.*count|devlim" doc/claude/issues`
before building (the hits about the limits: issues 1788, stamped `open=0`, and 2062, whose
Limits and reader's findings are these two cards), and again at the end the files that hold
`THE RULING IS STILL THE USER'S` or `leave .. for me` against the subject's words (`devlim`,
`ceiling`, `series segment`, `ns=`, `limits table`): none. `bash tests/headless/owed.sh show`
and the `rule` entries, read only: two touch the limits.

- `rule/2062` (this tree's): issue 2062's Open list (the typed command raises or answers; the
  corrected numbers that change nothing; the rule with no workarea). None is the ceiling or
  where a correction is said. The typed command's raise for what is no number is kept as it is.
- `rule/device_limit_focus_scope` (filed by the other tree's clone, open): WHEN the form's
  focus-out check runs (also when the whole form loses the keyboard) and that it reads only
  the displayed instance, "kept as built until you rule". Nothing of it is changed: the
  status line's line is said from that same check, at the same moments, and follows whatever
  is ruled there.

No kept question covers either card.

## Findings

### B1 LOW, older, beside the item: an unregistered family suite leaves an autosave file in the tree

`test_apply_properties_readonly` (not in `tests/run_regression.tcl`; the brief has it run by
hand) on the display arm leaves `xschem_library/examples/Q1~.sch` in the tree it runs in
(written 11:45:56 in my copy by its run; `.gitignore` hides it; `/home/analog/g11o` has none).
To see it: `find xschem_library -name '*~*'` after `tests/headless/run_suites.sh
test_apply_properties_readonly`. Not cured; I removed the file from my copy after the last run.

### B2 LOW, my own line, kept as a Limit: after `u` the line still reads `set to`

The status line's held line is taken down by the editor's own rule (the next click on the
sheet, the next thing the editor says, a few seconds and a move of the pointer). Until then,
after `u` or after a later edit of the count that is taken, it still reads `ns set to 1000 on
R6 ...` (rehearsal, step 6). A way down of its own (as issue 1988's
`slickprop::lcv_field_down`) is not built. The line of the form's field says `In the form:`
and so stays true after `Cancel` and on a read-only sheet; the Command window's older line
there has no such word (unchanged).

### B3 older, CURED in repair pass 1 (R2): one line per resistor at every load

`devlim::violations` and the symbols' `drc=` said one line per finding and instance: measured
in repair pass 1 on the code before, 300 lines for 300 devices at a load. Now three lines and
one closing line (card C4). The first pass wrote "after an edit" for when the check speaks:
it speaks at a load, a reload, a way down, a new tab and a netlist, and after an edit only at
the form's `OK` or `Apply` of that instance (the reader's F9).

## Join

- `tests/run_regression.tcl`: my two lines stand in each list after
  `"headless/test_ase_bus_save_says_it_2129"` and before `"headless/test_no_untitled_litter"`.
- `src/startup_quiz_bank.tcl`: the topic `sky130 symbols` is FULL with my question; a new
  topic `Property form` holds one. The proof of `setprop-count-not-taken` (item M of the tenth
  round) quotes the resistors' own rule and was turned to `ns 1 1000 {} count`.
- **The binary must be rebuilt after the join** (repair pass 1 changed C): with a binary
  that lacks the line in `drc_check_as` the rows that read a load with more than three such
  devices (D3 to D7 of `test_count_ceiling_2153`) go red (not run that way: the red I saw
  was with the proc switched off).
- `src/editprop.c` (repair pass 1): ONE `tcleval` added in `drc_check_as`, after the list
  `devlim::drc_lines` is built and before it is printed. Item X changes this file elsewhere;
  the hunk is its own and does not touch the form's code.
- `src/property_form.tcl` (repair pass 1): `devlim::say` gained one line, and
  `devlim::drc_group` is new, beside `devlim::violations`.
- `tests/headless/test_sky130_geometry_cleanup.tcl` (repair pass 1): GC8's list and a new row
  GC8c with its header line.
- `doc/claude/issues/2062-...md`: one Limit's words turned (repair pass 1, R1).
- `src/property_form.tcl`: item X (`g11x`) owns where the form comes up and its smallest size;
  I added no widget and changed no proc of the form but `slickprop::limits_check` (one call's
  argument). No committed unit of the round changed this file.
- Items U and V (the netlist): `sky130_res_series` and its sentence `ns=... is not a whole
  number >= 1` are as they were. My edits in `sky130_res.tcl` are in `sky130_res_limits`, its
  comment, and one line of `sky130_res::field_tips`.
- Whoever carries this to another tree: the table's line, `sky130_limits::spec`,
  `sky130_res_limits`, the utility's words and the turned rows of the three older suites go
  together, or `test_setprop_not_taken_said_2062`, `test_sky130_res_series`,
  `test_sky130_geometry_guards` and GC8 of `test_sky130_geometry_cleanup` go red.
- A look card or a paper of another item that quotes `must be a whole number >= 1` for a
  sky130 resistor's `ns` now reads `from 1 to 1000` (issue 2062's file keeps the words of its
  day). No suite of the items M, K, R, V or T part 3 holds the old words beyond the three
  suites turned here (grep of their copies' `tests/`).

## What the driver must decide

1. The eight confirm cards C1 to C8; of the repair pass: C4 (the closing line, for every
   rule), C5 (the standard error), C6 (the utility's written counts).
2. The four open cards O1 to O4 and the four defect cards D1 to D4 (D1 HIGH and D2:
   recommended to build, in a round of their own).
3. The owed rulings `rule/2062` and `rule/device_limit_focus_scope` are open and untouched.

## Files changed (`git status --short` in the copy)

```
 M doc/claude/issues/2062-a-typed-setprop-whose-value-is-not-taken-says-so.md   (repair pass 1)
 M doc/claude/specs/sky130_geometry_guards.md
 M sky130A/xschem_libs/sky130_fd_pr/README.md
 M sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_cleanup.py
 M sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_limits.txt
 M sky130A/xschem_libs/sky130_fd_pr/sky130_limits.tcl
 M sky130A/xschem_libs/sky130_fd_pr/sky130_res.tcl
 M src/editprop.c                                           (repair pass 1)
 M src/property_form.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_setprop_not_taken_said_2062.tcl
 M tests/headless/test_sky130_geometry_cleanup.tcl          (repair pass 1)
 M tests/headless/test_sky130_geometry_guards.tcl
 M tests/headless/test_sky130_res_series.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2153-a-count-the-netlist-writes-out-has-a-ceiling.md
?? doc/claude/issues/2154-a-count-the-limits-correct-is-said-in-the-status-line-too.md
?? doc/claude/left_1915_batch/receipts/R11-W-fix.md
?? tests/headless/test_count_ceiling_2153.tcl
?? tests/headless/test_count_correction_said_2154.tcl
```

## What I ran after the last change of code and rows (12:05:40), one suite at a time

The verdict lines, with their end times, are `/home/analog/gbs15/R11/W/fam/b5.verdicts.txt`
(the runner `runfam.sh`: `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh
[--nogui|--logdir] <suite>` behind the guard, niced).

- **`--nogui`** (19 suites, all PASS): `test_count_ceiling_2153` PASS (41),
  `test_count_correction_said_2154` PASS (9), `test_setprop_not_taken_said_2062` PASS (25),
  `test_device_limits` PASS (31), `test_sky130_res_series` PASS (23),
  `test_sky130_geometry_guards` PASS, `test_sky130_geometry_cleanup` PASS,
  `test_more_sentences_in_status_line_1988` PASS, `test_notice_in_log_and_status_field_1970`
  PASS (3), `test_apply_properties_readonly` PASS, `test_opa_engine` PASS (321),
  `test_startup_quiz` PASS (620), `test_issue_stamp` PASS (102), `test_home_isolation` PASS
  (123), `test_ase_saved_results_1705` PASS (79), `test_registered_banner_1626` PASS (10),
  `test_no_untitled_litter` PASS (21), `test_sky130_model_bins` PASS, `test_ase_simchoice_1395`
  PASS (31).
- **the display** (20 suites, all PASS): `test_count_ceiling_2153` PASS (44),
  `test_count_correction_said_2154` PASS (14), `test_setprop_not_taken_said_2062` PASS (26),
  `test_device_limits` PASS (43), `test_sky130_res_series` PASS (34),
  `test_sky130_geometry_guards` PASS, `test_sky130_geometry_cleanup` PASS,
  `test_more_sentences_in_status_line_1988` PASS, `test_notice_in_log_and_status_field_1970`
  PASS (11), `test_apply_properties_readonly` PASS, `test_opa_engine` PASS (320),
  `test_shape_setprop_log` PASS, `test_editprop_preserve` PASS, `test_opa_window` PASS (128),
  `test_startup_quiz` PASS (705), `test_issue_stamp` PASS (102), `test_home_isolation` PASS
  (123), `test_ase_saved_results_1705` PASS (92), `test_registered_banner_1626` PASS (10),
  `test_no_untitled_litter` PASS (21).
- **`--logdir`** (8 suites, all PASS): `test_count_ceiling_2153` PASS (44),
  `test_count_correction_said_2154` PASS (16), `test_setprop_not_taken_said_2062` PASS (27),
  `test_more_sentences_in_status_line_1988` PASS, `test_shape_setprop_log` PASS,
  `test_device_limits` PASS (43), `test_sky130_res_series` PASS (34), `test_startup_quiz` PASS
  (705).

A count in brackets is the suite's own check count on that arm, as its verdict line printed it;
a suite without one prints none.

After those runs one comment of `test_count_correction_said_2154` was completed (its header's
line on the F rows), and that suite was run once more on the three arms
(`fam/b6.verdicts.txt`: 9, 14 and 16 checks, PASS).

Not run: the full regression (the driver's); `test_fluid_capture_1817` (no Tcl variable the C
code reads was added); the suites of `src/ciw.tcl` beyond issues 1970 and 1988 (the file is
not changed: one more call of `xschem::field_say`); `test_wave_grid` (the viewer is not
touched). Not run on `--nogui`, because they skip themselves there: `test_shape_setprop_log`,
`test_editprop_preserve`, `test_opa_window`.

`skip:` lines of my two suites: on `--nogui`, F1 to F3 of 2153 and F1 to F5, L1, L2 of 2154
(the form is a window; the session log); with a display and no log, L1 and L2 of 2154. With
`--logdir` every row of both ran.

### Repair pass 1: what I ran after its last change of code and rows (13:58:33), one suite at a time

The verdict lines, with their end times: `/home/analog/gbs15/R11/W/fam/r1f.verdicts.txt` (the
runner `batch3.sh`), and `fam/r1g.verdicts.txt` (`batch4.sh`, after the papers' last change:
the suites that read the README's number and the issue stamps, once more).

- **`--nogui`** (23 suites, all PASS): `test_count_ceiling_2153` (49),
  `test_count_correction_said_2154` (15), `test_setprop_not_taken_said_2062` (25),
  `test_device_limits` (31), `test_sky130_res_series` (23), `test_sky130_geometry_guards`,
  `test_sky130_geometry_cleanup`, `test_sky130_multiplier_shown_1943` (21),
  `test_netlist_unworked_line_said_1989` (19), `test_more_sentences_in_status_line_1988`,
  `test_notice_in_log_and_status_field_1970` (3), `test_apply_properties_readonly`,
  `test_opa_engine` (321), `test_startup_quiz` (620), `test_home_isolation` (123),
  `test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10),
  `test_no_untitled_litter` (21), `test_sky130_model_bins`, `test_ase_simchoice_1395` (31),
  `test_issue_stamp` (102), `test_op_annot` (486), `test_undo_link_symbols` (57).
- **the display** (23 suites, all PASS): `test_count_ceiling_2153` (53),
  `test_count_correction_said_2154` (24), `test_setprop_not_taken_said_2062` (26),
  `test_device_limits` (43), `test_sky130_res_series` (34), `test_sky130_geometry_guards`,
  `test_sky130_geometry_cleanup`, `test_sky130_multiplier_shown_1943` (29),
  `test_netlist_unworked_line_said_1989` (26), `test_more_sentences_in_status_line_1988`,
  `test_notice_in_log_and_status_field_1970` (11), `test_apply_properties_readonly`,
  `test_opa_engine` (320), `test_shape_setprop_log`, `test_editprop_preserve`,
  `test_opa_window` (128), `test_startup_quiz` (705), `test_home_isolation` (123),
  `test_ase_saved_results_1705` (92), `test_registered_banner_1626` (10),
  `test_no_untitled_litter` (21), `test_issue_stamp` (102), `test_fluid_capture_1817` (run
  because a C function now calls a Tcl proc by name).
- **`--logdir`** (9 suites, all PASS): `test_count_ceiling_2153` (53),
  `test_count_correction_said_2154` (26), `test_setprop_not_taken_said_2062` (27),
  `test_more_sentences_in_status_line_1988`, `test_shape_setprop_log`, `test_device_limits`
  (43), `test_sky130_res_series` (34), `test_sky130_geometry_guards`, `test_startup_quiz`
  (705).

A count in brackets is the suite's own check count on that arm, as its verdict line printed it.
`skip:` lines of my two suites on `--nogui`: F1 to F3 and D7 of 2153; F1 to F5, G1 to G4, L1
and L2 of 2154 (a window; the session log). With `--logdir` every row of both ran.

Not run in the repair pass: the full regression (the driver's); any netlist. So the netlist's
box with the closing line is NOT measured: by reading, `drc_check_cell` goes through
`drc_check_as`, so the lines it collects for each cell are grouped the same way, cell by
cell, and row D8 holds the cell's prefix on the proc alone. Also not run:
the reader's probes; the rehearsal of the two look cards again (their steps and what they show
are not changed: look-W2's sheet holds one such resistor, which keeps its one line); suites
outside the limits' family that hold the words `set to` (ASE, the viewer, the Calculator).

## About my own runs

- The guard `ok_to_run.sh` never waited (no HOLD, and the load it read was under its bound
  at every start: `fam/waits.txt` and `reh/logs/waits.log` are empty).
- One process tree at a time. Three sequential runners went in the background
  (`batch1.sh`, `batch2.sh` twice, the rehearsal chain), each with the guard before every
  start; while one ran I wrote files and started nothing.
- One rehearsal start ended at its own `timeout` (exit 124 after 240 s): I had given the
  probe by a relative path, it was never read, and xschem stood with nothing to do. I waited
  for the timeout and gave whole paths. A second one edited nothing (a wrong `sed` address);
  repaired and run again.
- To see rows red after the code was changed I put source files back for ONE run each and
  restored them from copies in my folder, comparing checksums (`pf.md5`, `four.md5`): the
  four files of issue 2153 from `git show HEAD:<file>`, and `devlim::say` without its one new
  line. No `git stash`, `reset` or `checkout`.
- Every run of mine that pressed a large count (the first runs of my suites, the rehearsals)
  started under `ulimit -v 4194304`. NO NETLIST was made of a sheet with a count above the
  ceiling, and none at all by my suites or rehearsals (the rehearsal's after-run line:
  `netlists written under the HOME: []`).
- The first cut of my suites had four rows that read too much (the editor's own readout in
  the status line after a form's `OK`; `-fast` answers the name with the log on; the log's
  mirror lines in what the Command window was told; what a replay answers); repaired before
  the closing runs. `test_startup_quiz` was red once (row A9: my two explanations were over
  the budget of 420 characters) and green after they were shortened.
- `xschem_library/examples/Q1~.sch` (finding B1) was removed from my copy at the end; the
  copy's `git status --short` holds my files only.
- Repair pass 1. The guard stood before every start and never waited. One process tree at a
  time: the closing runs went as ONE sequential runner in the background (`batch3.sh`); while
  it ran I wrote papers and read verdict files. For the Before figure of R2 four source files
  (`src/property_form.tcl`, `sky130_limits.tcl`, `sky130_res.tcl` and the table) were put
  back to HEAD's for ONE `--nogui` run of a load probe and restored from copies in my
  folder, checksums compared (`rp1/four.md5`). Two rows'
  reds were seen the same way: the one line of R1 out of `devlim::say` (`rp1/pf.md5`), and
  `devlim::drc_group` answering its lines unchanged (`rp1/pf2.md5`). No `git stash`, `reset`
  or `checkout`. `make -C src`, serial, once, after the one C line (rc 0, no warning:
  `rp1/make.out`). No netlist was made by any row or probe of this pass. The cleanup utility
  ran only inside its suite, on scratch sheets the suite writes, with
  `SKY130_GEOMETRY_CLEANUP_DIR` in the suite's scratch folder. I copied no probe of the
  reader's: the doors of `Wv/p1_doors.tcl` are written into group E of my suite.
  `test_apply_properties_readonly` left `xschem_library/examples/Q1~.sch` again (card D4);
  the runner removed it after the last run.
- Repair pass 1, the end: `git status --short` in the copy is 20 lines (the 17 of the first
  pass, `src/editprop.c`, `tests/headless/test_sky130_geometry_cleanup.tcl` and issue 2062's
  file); no `*~*` file under `xschem_library` or `sky130A`; `tclsh
  tests/headless/issue_stamp.tcl` says `ok (0 problems)`; the bank parses and got no new
  question (the two of the first pass still hold: `test_startup_quiz` green on the three
  arms). The binary in the copy is built after the C line. Papers of the repair pass closed
  at 14:09:49 (MST, by `date`); nothing committed.
- Nothing was written outside `/home/analog/g11w` and `/home/analog/gbs15/R11/W/`. The
  throwaway homes of the rehearsals were removed by the script. No commit.

Papers closed: 12:16:01 MST, 2026-12-10; about 45 minutes after the start, the guard's waits none (by `date`).
