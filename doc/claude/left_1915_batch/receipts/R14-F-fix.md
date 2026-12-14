# R14-F part 1: with a property form up (issues 2263, 2264, 2265 and 2266)

Item F, part 1, of the third batch of the twelfth round, built in `/home/analog/g14f` on the
landed head `fb0fa086e` (the brief was written against `c81bc62c2`). C and Tcl; `make -C src`
run once, serial (a header changed, so every file was compiled). Nothing committed. Part 2
(issues 2280 and 2281, `/home/analog/gbs15/R14/F/EXTRA.txt`) is built since 14 December
2026 on top of part 1 as committed (`8c219b909`): the section `## Part 2` below, with its own
list of procs; nothing of part 1 was taken back for it.

**Procs and C functions changed or added, by full name**

- `src/editprop.c`: added `edit_property_refused()` (the one question of the doors into the
  properties: issue 2166's question, moved here word for word, and issue 2263's second one);
  changed `edit_property()` (its first test is now the call of that function).
- `src/scheduler.c`: changed `xschem()`, the branch `edit_prop` (one call before it sets
  `slickprop_apply_scope`).
- `src/xschem.h`: the declaration of `edit_property_refused()`.
- `src/xschem.tcl`: changed `::form_up_say` (a second, optional word `other`; one condition);
  added `::property_form_up`, `::form_holds_question`; changed `::close_schematic_window` (one
  line before `hierarchy_close close`) and `::quit_xschem` (one line before the questions).
- `src/property_form.tcl`: added `slickprop::count_emptied`, `slickprop::count_emptied_say`;
  changed `slickprop::do_apply` (two places: the read before `xschem apply_properties`, the
  call after a write).
- **Added or changed in the repair pass** (the section `## Repair pass (part 1)` below):
  `src/xschem.tcl`: added `::form_line_say`, `::form_line_down`, `::form_holds_ask_say`;
  changed `::form_up_say` (one line more), `::property_form_up` (the list of titles),
  `::form_holds_question` (two more arguments, the rule of ruling R3),
  `::close_schematic_window` (one line more, before `close_without_a_word`), `::quit_xschem`
  (its one line: `$door` passed, the test of `$door` gone), `::ask_save` (ITEM G's proc: its
  first test, ruled by the driver's R5). `src/property_form.tcl`: added
  `slickprop::holds_typed`, `slickprop::press_line`; rewrote `slickprop::count_emptied` and
  `slickprop::count_emptied_say`; changed `slickprop::do_apply` (one variable),
  `slickprop::apply_now` (issue 2226's two lines became one call) and `slickprop::ok` (two
  lines more). No C changed in the repair pass; nothing was built again.
- **Added or changed in the last pass** (the section `## Last pass (part 1)` below):
  `src/xschem.tcl`: added `::form_line_gone` and `schpin::holds_typed`; changed
  `::property_form_up` (the title `Edit Pin` back in its list) and `::form_holds_question`
  (one line more for the pin's form; its answer 0 at the door's own question takes this
  issue's standing line down). `src/property_form.tcl`: changed `slickprop::after_apply`
  (issue 2266's sentence under the corrections' lines). No C changed; nothing built again.
- NOT changed (the neighbours'): `::ask_save`'s helpers, `::alert_`, `::tclcmd`,
  `::tclcmd_ok_button`, `ciw_exec` (item G); `::tab_ctx_cmd`, `::tab_line_log`,
  `::door_press_declined` and the other door-line procs (item C: called, not changed);
  `::hierarchy_ask`, `::hierarchy_close`, `::quit_ask_all`, `slickprop::limits_check`,
  `slickprop::maybe_apply_then`, `devlim::corrections` (by part 1; part 2 changes the first
  two of these three: `## Part 2`).

(`::ask_save` itself has one changed line since the repair pass, see above.)

What the first half changed under the brief's names: nothing I build on. `form_up_say`,
`close_schematic_window`, `quit_xschem`, `edit_property()`, the branch `edit_prop` and
`slickprop::do_apply` read at `fb0fa086e` as the brief describes them; `ask_save` has gained
issue 2267's two early returns and issue 2269's call, which do not touch its first line (`if
{[winfo exists .dialog]} return`), the cause of issue 2265.

## Part 2

Item F, part 2: issues 2280 and 2281 (`/home/analog/gbs15/R14/F/EXTRA.txt`), the two
questions the user kept by name in this form and answered on the live page on 12 December
2026 (`/home/analog/gbs15/R14/rulings14_kept.md`, K3 and K4). Built in `/home/analog/g14f`
on `8c219b909` (the merge copy's head `ccf25d3e2` plus part 1). Tcl only: no C changed, so
the one build was the prompt's first start. Nothing committed. Probes, logs, the staged
files and the chains of runs: `/home/analog/gbs15/R14/F/p2/`. The headings HANDBACK.md asks
for are in this section with `(part 2)` behind them; `## Join` further down is whole for
both parts. A repair pass on the second reading followed (the driver's rulings X1 to X7):
`## Repair pass (part 2)`, right after this section, and after it a last small pass (the
rulings Z1 to Z7): `## Last pass (part 2)`. The later section is the last state where they
differ (the box's words at Prev/Next and under `All (same symbol)`, one sentence after the
selection's `Yes`, the keyboard after the reload; the open card D1 is closed there).

**Procs changed or added in part 2, by full name** (all in `src/property_form.tcl`)

- added `slickprop::word_note`, `slickprop::result_typed` (issue 2280);
- changed `slickprop::limits_check` (two lines: it reads what the field held before it sets
  it, and notes a word; what it reads of the device, what it puts into the field and what
  it says are as they were), `slickprop::update_dirty` (one line: the note goes when the
  field is typed in again), `slickprop::do_apply` (a local `scope` in the place of the four
  reads of `::slickprop_apply_scope`; one line for issue 2280 before the write; two for
  issue 2281 at its head), `slickprop::maybe_apply_then` (three lines at its head; its
  `Yes` arm), `slickprop::on_selection_changed` (one line before its call).
- NOT changed: `devlim::corrections`, `devlim::not_taken` (called, as `xschem setprop
  instance` calls it), `devlim::clamp_edit`, `slickprop::after_apply` (called from one more
  place), `slickprop::unkept_say`, `slickprop::adopt_selection`, `slickprop::nav`,
  `scope_targets()` and `apply_symbol_prop()` in `src/editprop.c`, the branch
  `apply_properties` of `xschem()`.

### What is built (part 2)

**Issue 2280** (the user: "Each device keeps its own count there too, as this batch builds
it for OK without Tab."). The case was measured first on the copy as it stood (row F2 red:
all five had 1000): five resistors with 2, 3, 5000, 7, 1000, the form on the one with
5000, `All Selected`, `abc` typed, Tab, `OK`. The check at the loss of focus
(`slickprop::limits_check`) is NOT changed in what it reads (the shown device only), what
it puts into the field (1000) or what it says: it now also notes, for the field it has
just set, that the number stands in place of a typed WORD (`slickprop::word_note`; "a
word" is `devlim::not_taken`'s own test). At the write, where `Apply to` reaches more than
the shown device (`All Selected`, `All (same symbol)`), `slickprop::do_apply` hands the
engine the word in that field's place (`slickprop::result_typed`): exactly the string an
`OK` with the keyboard still in the field hands over. The engine's rule of issue 2201 then
puts each device back to its own count and says issue 2201's sentence per device; the form
stays up as issue 2167 rules it for an `OK` the limits corrected. The open ruling
`device_limit_focus_scope` (read in the ledger, read only: its two points are WHEN the
check runs and WHAT it reads) is not touched; no stop was needed.

**Issue 2281** (the user: "Yes writes into the device the question names (RA)."). The
case was measured first (row Y1 red: RD had the value, RA had not). The box has ONE
wording (`slickprop::maybe_apply_then`: `Apply your changes to [slickprop::disp_name]
before switching?`), with `this instance` for a device with no name; it names the shown
device whatever is selected. Asked because the selection changed
(`slickprop::on_selection_changed` marks its one call), with `Apply to` on `All Selected`,
that `Yes` now makes `slickprop::do_apply` write with the reach of `Only Current`: the
named device and no other, in the command and in the line of the session log. Then the
form goes over as before. Where that `Yes` wrote and the form kept its device (a press on
the empty sheet) the fields are shown anew (`slickprop::after_apply`), so that a later `OK`
does not find the same edit again. `No` and `Cancel` are untouched.

### Cards (part 2)

| card | the user's answer (verbatim, the option taken on the live page, 12 December 2026) | verdict | where |
|---|---|---|---|
| K3 `count-corrected-at-loss-of-focus-goes-into-every-device` | "Each device keeps its own count there too, as this batch builds it for OK without Tab." | **built** | issue 2280 |
| K4 `yes-at-apply-before-switching-writes-the-device-clicked` | "Yes writes into the device the question names (RA)." | **built**, at the question raised by a change of the selection under `All Selected` (the case); at Prev/Next and under `All (same symbol)` the write is as it was and the box says what it will write (the card D1, closed as `words` in the repair pass) | issue 2281 |

**The choices made while building** (COMMON point 115: what was asked; what was chosen; the
other option; how to undo). P1 to P5 are issue 2280's, P6 to P10 issue 2281's.

- **P1 (2280).** Asked: "after that Tab and OK every device keeps its own count, as issue
  2201 built it for OK without Tab ... the same sentence". Chosen: the write hands the engine
  the typed word, so the end is the `OK` without Tab in every respect: the device that held
  5000 ends at the ceiling (issue 2201's ruled Limit), each device is told once, the form
  stays up for a second `OK` (issue 2167). Other: write nothing for that field (the 5000
  would stay, nothing would be said, the form would close). Undo: the one line in
  `slickprop::do_apply`.
- **P2 (2280).** Asked: `All Selected`. Chosen: also `All (same symbol)`, which makes the
  same write (row F7, red first: all five had 1000). Other: `All Selected` alone. Undo: the
  word `all` out of that line's test.
- **P3 (2280).** Asked: nothing (the check is not to be changed). Chosen: after the Tab the
  field still shows the shown device's count held to the range (1000) and the Tab's sentence
  is the old one, about the shown device; the per-device sentences come at `OK`. Other: a
  word under `All Selected` is left in the field at the Tab (that is the open ruling
  `device_limit_focus_scope`: not touched).
- **P4 (2280).** Asked: nothing. Chosen: the note lives until the field is typed in again
  (the first key that leaves another value) or the fields are shown anew; a number typed
  there after the Tab goes to every device as a typed number does (row F9). Other: the
  note lives until the form closes. A field replaced in ONE step by the very number the
  check had put there is not told apart from an untouched one (issue 2280, Limits).
- **P5 (2280).** Asked: nothing. Chosen: with the shown device INSIDE the limit the Tab
  leaves the field as the device has it and `OK` writes nothing, as before (the card's own
  "which is right", row F8); a device above the ceiling among the others then stays above
  it, where the `OK` without Tab brings it to the ceiling. Other: hand the word over there
  too (an undo step and five sentences where nothing was written before).
- **P6 (2281).** Asked: "`Yes` writes exactly into what the question names, no more and no
  less ... this answers this box only". Chosen: where the question was raised BY A CHANGE OF
  THE SELECTION under `All Selected` (the measured case and its neighbours: a press on a
  device, a Shift-press, a device of another cell, the empty sheet). Asked at Prev or Next
  (the selection is the one the form took) and under `All (same symbol)` the `Yes` writes as
  `Apply` does, as before: there the write goes where `Apply to` says and the outline
  shows, and the other way would take devices out of an everyday press with no word. That
  was issue 2281's Open 1 and line D1 below, closed since as `words`: the write stays and
  the box says what it will write. Other: the named device alone at every door of the box.
  Undo or widen: the one test `$atyes && $switching == 2 && $scope eq {selected}` in
  `slickprop::do_apply` (rows Y9, Y10, Y14, Y15 and Y17 pin the write and the box's words
  there and turn with it).
- **P7 (2281).** Asked: "(one device, several)". Chosen: with several devices selected
  before the press the named device ALONE is written (the driver's reading of K4: "exactly
  what the question names, no more"): RB and RC, selected when the value was typed, are not
  (rows Y3, Y4). Since the repair pass one sentence says how many of them were left as
  they were (rows Y3, Y4, Y6, Y12, R2). Other: the devices that were selected before the
  press. Undo: the same test in `slickprop::do_apply` as P6's.
- **P8 (2281).** Asked: nothing (found on the road). Chosen: after a `Yes` that wrote and
  left the form on its device (a press on the empty sheet) the form shows its fields anew.
  Needed for the case: the field went on holding the value as "typed", and the next `OK`
  would have said issue 2226's `Nothing was written`, untrue after the write. The same line
  cures the same state under `Only Current`, where it is older (finding P2-F1, row Y11 red
  first). Other: under `All Selected` only. Undo: the `elseif` arm in
  `slickprop::maybe_apply_then`.
- **P9 (2281).** Asked: nothing. Chosen: issue 2226's sentence for a `Yes` with nothing to
  write to is left in the code: it is still met at Prev or Next after the selection was
  emptied behind the form (row T2226-B3b, new, green before and after); its second ending
  (`was not written; it is still in the form`) is not met any more; it was left where it
  was in `slickprop::unkept_say` at first and TAKEN OUT in the repair pass (the other
  option then; the proc has one ending and one argument). Undo: the proc as `8c219b909`
  has it.
- **P10 (papers).** Issue 2201's and issue 2226's `Open 1` are marked answered and built and
  their stamps go from `open=1` to `open=0`; issue 2166's Open 2 stays open, with one
  sentence. Rows B3, L3, B5, B6 and L4 of `test_all_selected_says_2226` are turned (they
  pinned the `Yes` this issue replaces; the reason stands in each), row B3b is new, and the
  two sentence helpers `UNW` and `UNWS` went with the ending no row meets.

### Rows, each red first (part 2)

Red on the copy as it stood (the product's file with md5 `993fe3a5...`, the rows already in
the copy: `p2/chain2.sh`, `p2/chain2.out`, logs `p2/logs/red_*`), green after
(`p2/chain3.out`, logs `p2/logs/green_*`).

`tests/headless/test_count_word_after_tab_2280.tcl` (new; 13 checks with a display, 15
with the session log, 3 without a display):

| row | what it drives | before (red) | after |
|---|---|---|---|
| Z1 | the string the write hands over, with and without the note (both arms) | no such proc | `abc` once noted |
| Z2 | the note goes when the field is typed in again; none for a corrected NUMBER (both arms) | no such proc | 999, 1000, no note |
| Z3 | the engine given the word, the form's device the one with 5000 (both arms) | green: issue 2201's part | the same |
| F1 | the Tab: field 1000, one sentence, nothing on the sheet | green: not changed | the same |
| F2 | the user's case, `OK` after the Tab | `1000 1000 1000 1000 1000`, nothing said, the form closed | `2 3 1000 7 1000`, five sentences, the form stays |
| F3 | one key further: second `OK`, `u`, the redo, `u` | follows F2 | closes; all five back; own counts again; back |
| F4 | `Apply` after the Tab | all 1000 | own counts |
| F5 | the field left by a click into another field, Return there | all 1000 | own counts |
| F6 | Next after the Tab, `Yes` at the question | all 1000 | own counts, the form on the next device |
| F7 | `All (same symbol)`, the form on the 5000 alone selected | all 1000 | own counts |
| F8 | the form on a device inside the limit: Tab, `OK` | green: nothing written | the same |
| F9 | a NUMBER typed and corrected; a number typed after a word and Tab | green: every device has it | the same |
| F10 | `Only Current` | green: the one device at 1000 | the same |
| L1 | the `OK`'s line of the session log, given again (`--logdir`) | `ns=1000` in the line; all 1000 again | the word in the line; own counts again |
| L2 | TWO XSCHEM: the whole road by real presses (press, four Shift-presses, the form's own list, `abc`, Tab, `OK` twice), its log given to a fresh xschem (`--logdir`) | all 1000 in the session and in the replay | own counts in both; the door answers 1 |

Row L2 was written after the first green run, so it has a red run of its own
(`p2/chain5.sh`, `p2/chain5.out`, log `p2/logs/L2red_logdir_*`): the product's file put back
as the copy had it (the same md5), the suite on `--logdir`: 10 FAILED (5 passed), L2 among
them with `{1000 1000 1000 1000 1000}` twice; then the staged file again (`cmp`: the same).

`tests/headless/test_yes_writes_named_device_2281.tcl` (new; 14 checks with a display, 17
with the session log, 2 without a display):

| row | what it drives | before (red) | after |
|---|---|---|---|
| Z1 | the mark of a selection change is taken by its one call (both arms) | the mark stays | taken |
| Z2 | the command that `Yes` now gives, three selected (both arms) | green: the engine's part | the same |
| Y1 | THE USER'S CASE (empty sheet, a value, a press on RD, `Yes`) | RD has it, RA has not | RA has it, RD has not |
| Y2 | one key further: `OK` in the form on RD, `u`, the redo, `u` | follows Y1 | closes; RA back; RA again; back |
| Y3 | RA, RB, RC selected, a press on RD | RD alone | RA alone |
| Y4 | RA, RB, RC selected, a Shift-press adds RD; `OK` after | all four | RA alone; `OK` closes, writes nothing |
| Y5 | a press on a capacitor (another cell) | nothing, issue 2226's `was not kept` | RA; nothing said |
| Y6 | a press on the empty sheet with something typed; `OK` after | nothing, `still in the form`; `OK` said `Nothing was written` | RA; the form clean; `OK` closes |
| Y7 | the other wording (`this instance`: a device with no name) | RD | that device |
| Y8 | `No`, `Cancel` | green | the same |
| Y9 | asked at Next, three selected | green: all three (not changed) | the same |
| Y10 | `All (same symbol)` and `Only Current` at a press | green: every device of the symbol; RA alone | the same |
| Y11 | `Only Current`, empty sheet, `Yes`, then `OK` | the form still "typed"; TWO undo steps | clean; one step |
| R1 | the user's case by a hand's presses on the sheet (press, Shift-press, the form's own list, press, press) | RD has it | RA has it |
| L1 | the `Yes` writes one line, `xschem apply_properties current <RA's number> ...` (`--logdir`) | `selected` | `current` |
| L2 | the `OK` after Y11's `Yes` writes no line (`--logdir`) | a second line of the same edit | none |
| L3 | TWO XSCHEM: R1's log given to a fresh xschem (`--logdir`) | the replay wrote RD, as the session | RA alone, as the session |

`tests/headless/test_all_selected_says_2226.tcl` (turned; 11 checks with a display, 22
with the session log): B3, B5, B6, L3, L4 red before, green after; B3b new (green both).

### The three arms (part 2)

Every start behind the guard at `nice -n 15 ionice -c 3`, `TMPDIR=/home/analog/t14/f`,
`env -u DISPLAY AUDIT_DISPLAY=private`, through `tests/headless/run_suites.sh`
(`p2/run.sh`), one at a time.

- **The build** (the prompt's first start): `make` rc 0, `src/xschem` 2122448 bytes (the
  binary of before the join was 2100528 bytes, of 13 December 19:32:51); log `p2/make.log`.
- **The join's proof** (the second start, before anything was changed; `p2/chain1.out`):
  part 1's five suites, all PASS on all three arms. With a display: 2263 13 checks, 2264
  9, 2265 34, 2266 15, 2166 33. `--logdir`: 14, 9, 36, 16, 33. `--nogui`: 1 each.
- **Red first** (`p2/chain2.out`): with a display 2280 8 FAILED (5 passed), 2281 10 FAILED
  (4 passed), 2226 3 FAILED (8 passed); `--nogui` 2 FAILED (1) and 1 FAILED (1);
  `--logdir` 9 FAILED (5), 13 FAILED (4), 5 FAILED (17).
- **Green** (`p2/chain3.out`): with a display 2280 ALL PASS (13 checks), 2281 ALL PASS (14),
  2226 ALL PASS (11); `--nogui` ALL PASS (3) and (2); `--logdir` ALL PASS (14), (17), (22).
- **With row L2** (`p2/chain5.out`): 2280 ALL PASS with a display (13 checks), `--nogui`
  (3), `--logdir` (15). `test_count_word_own_count_2201`, whose header got one comment line
  (a pointer to issue 2280) after the family's first two arms had run, again: ALL PASS with
  a display (10) and on `--logdir` (11).
- **The skip lines**: on `--nogui` each new suite names its display rows in one line (`the
  property form needs a display`); with a display and no log each names its `L` rows (`the
  session log is off on this arm`); on `--logdir` nothing is skipped.
- **The family** (`p2/family.txt`, 32 suites: the two new ones, the turned one, issue
  2201's, part 1's five, and the suites of the form, of the limits and of the session
  log's form lines; `p2/chain4.out`, logs `p2/logs/fam_*`), run on the copy with everything
  of part 2 in it: with a display 32 PASS; `--logdir` 32 PASS; `--nogui` 30 PASS and 2
  that skip themselves whole where there is no display (`test_prop_form_readonly`,
  `test_cadence_q_scope`: `RESULT: SKIP`, both PASS on the other two arms). No FAIL, no
  TIMEOUT and no NORESULT line in the run.
- **The fences** (`p2/fences.txt`, 10 suites) on `--nogui`: all PASS (`test_issue_stamp`
  102 checks, `test_home_isolation` 123, `test_startup_quiz` 773, `test_ase_saved_results_1705`
  85, `test_registered_banner_1626` 10, `test_selflog_grep_guard` 392,
  `test_ase_simchoice_1395` 31, `test_fluid_capture_1817`, `test_suite_watchdog_1403` 40,
  `test_no_untitled_litter` 28). With a display: `test_startup_quiz` 858, `test_issue_stamp`
  102, `test_home_isolation` 123, `test_registered_banner_1626` 10, `test_no_untitled_litter`
  29, all PASS. After row L2 went into the suite the five fences that read the suites' text
  ran again on `--nogui` (`p2/chain6.out`): `test_home_isolation`, `test_selflog_grep_guard`,
  `test_registered_banner_1626`, `test_suite_watchdog_1403`, `test_no_untitled_litter`, all
  PASS with the same counts.
- **The regression's own start line** for the two new suites (the `hcases` arm: `--nogui
  --pipe -q --nolog --script`; the `dcases` arm with a display and `--logdir`; both through
  `tests/headless/gated_xschem.sh`): exit 0, one whole line `OVERALL: ok (N checks)`,
  `RESULT:` after it, no death marker, on each arm for each suite; issue 2280's again after
  row L2 (`p2/chain6.out`).
- **Lists and stamps** (`/home/analog/gbs15/R14/check_lists.tcl`, `tests/headless/issue_stamp.tcl`):
  two terminators, `hcases` 557 entries, `dcases` 537, no entry twice, none outside the
  lists, the quiz bank complete with no key twice; `ISSUE-STAMP: ok (0 problems)`.
- **Not run by me**: the whole regression (the driver's, once, at the gate).

### One key further on, the session log, the user's form (part 2)

- **`u`, the redo, the form's `OK` after** (points 110 and 6): rows F3 (2280) and Y2, Y4,
  Y6, Y11 (2281). Each `Yes` and each `OK` of the two issues is ONE undo step; the redo
  writes the same devices again. The Delete key was not pressed: the selection after a
  `Yes` is what the press left, as before.
- **The session log given again** (point 61): the `OK`'s line of issue 2280 in the same
  xschem with the five selected (row L1) and the whole road of issue 2280 by real presses
  in a fresh xschem (row L2); the road of issue 2281 by real presses in a fresh xschem
  (rows L3 here and T2226-L4). All end where the session ended. A log written
  before the change replays as it did (the engine is not changed): said in both issues'
  Limits, not driven.
- **The user's form** (point 1; `p2/reh/start.sh`, `p2/reh/reh2.tcl`; records
  `p2/reh/a768.txt` and `p2/reh/a1080.txt`, identical but for the size): their start line's
  rc and a copy of their settings on a COPY of the bandgap bench in my folder (five
  resistors of the block's copy given 2, 3, 5000, 7 and 1000 in that copy's file), the REAL
  box answered by its own buttons. Issue 2281: the box `Apply your changes to V1 before
  switching?` has its three buttons on the screen at 1366x768 and 1920x1080; `Yes`: V1 0.77,
  V3 as it was, the form on V3; `No`: nothing written; `Cancel`: the form stays with what
  was typed and both selected again; `Yes` after a press on the empty sheet: V1 written, the
  form clean, `OK` closes, `u` gives it back. Issue 2280: the Tab key, then `OK`: `2 3 1000
  7 1000`, the form stays with its line and `OK`, `Apply`, `Cancel` on the screen. And one
  thing the suite cannot show: with `abc` typed and the keyboard still in the field, Next
  brings the real box, which takes the keyboard, so the check runs WHILE THE BOX IS UP (the
  field held 1000 when the box was answered: the open ruling's point 1, as it was); `Yes`
  then gave `2 3 1000 7 1000`.
- **A typed second door** (point 112): no box and no door is new.

### States beside, and what each did (part 2)

- Without a display: no form comes up; rows Z1 to Z3 and Z1, Z2.
- Another tab in front, one level down, a read-only sheet: `slickprop::stays_elsewhere` and
  the read-only test stand BEFORE the box, unchanged; the suites of issues 2165, 2078, 2170
  and `test_prop_form_readonly` are in the family run.
- Devices of two cells selected, a device made anew under the form, `No change properties`
  ticked, a second ASE-L session: read, not driven. The `Yes` hands the same strings to
  the same command as before with one word changed (`current`).

### What changed that nobody asked for (part 2)

1. Under `Only Current`, after a `Yes` at a press on the empty sheet, the form shows its
   fields anew: the value is the device's own, not "typed", and the next `OK` writes
   nothing (it made a second undo step and a second line of the session log): P8, P2-F1.
2. Issue 2226's sentence at a `Yes` (`was not kept`) is no longer said at a press on a
   device of another cell or on the empty sheet: that `Yes` now writes (P9).
3. After a word, a Tab and `OK` under `All Selected` the form STAYS UP with five sentences,
   as at the `OK` without Tab; before, it closed at once with nothing said at the `OK`.
4. The line of that `Yes` in the session log says `current` where it said `selected`.
5. Papers nobody named: two lessons at the end of section 3 of `doc/claude/TEST_LESSONS.md`
   (a stand-in for the box does not take the keyboard; a row about the box's `Yes` says
   which door asked), and one comment line in the header of
   `tests/headless/test_count_word_own_count_2201.tcl` (a pointer to issue 2280; no row
   changed; the suite ran again on the arms that had run before the line).

### Decisions that are the user's (part 2)

- **D1 (CLOSED as `words` by the driver's ruling X2 on the second reading; it was an open
  card: issue 2281, Open 1).** The box named one device. Asked at Prev or Next under `All
  Selected`, and under `All (same symbol)` at every door, `Yes` writes every device of the
  setting (the write is not changed; rows Y9, Y10). The options were: `leave` (the box asks
  about the edit, `Apply to` says where it goes); `named` (that `Yes` writes the named
  device alone there too); `words` (the box says how many devices it will write), which is
  built: `## Repair pass (part 2)`.
- **D2 (confirm cards).** P1 to P10 above, each with its other option.

### Findings (part 2)

### P2-F1 (medium, older, on the item's road, cured): under `Only Current` a `Yes` after a press on the empty sheet left the form holding the written value as "typed"

Before: the form on RA, a value typed, a press on the empty sheet, `Yes`: RA is written,
the form keeps RA and still counts the value as typed; `OK` then writes the same edit
again: a second undo step (two `u` to get RA back) and a second identical line in the
session log (row Y11: `dirty 1`, 2 steps; row L2). Cured by the reload of P8, which the
user's case needs under `All Selected` anyway.

### P2-F2 (low, left): one ending of issue 2226's sentence is no longer met

`slickprop::unkept_say`'s ending `was not written; it is still in the form` was said only
after a `Yes` at a press on the empty sheet under `All Selected`, which now writes. The
text stands in the proc (P9); the suite's two helpers for it are gone.

### What the driver must decide (part 2)

1. D1: Prev/Next and `All (same symbol)`: DECIDED `words` (ruling X2) and built in the
   repair pass; it stood here as `leave` as built, or `named` / `words`.
2. P8 / P2-F1: the reload also under `Only Current` (built): CONFIRMED (ruling X3).
3. P2: issue 2280's cure also under `All (same symbol)` (built): CONFIRMED (ruling X3).

### Gaps I know of (part 2)

- `doc/claude/TEST_LESSONS.md` was not read whole: its heads and the bullet heads of
  section 3 were; two lessons were added at the end of section 3's list.
- No look card was written for part 2 (none was asked); `p2/reh/reh2.tcl` holds the steps
  in the user's form, typed by script with the real box.
- Not driven: a session log of before the change given again; the legacy form (the vi
  road), which has no check at a loss of focus; two cells' devices selected at the `Yes`;
  `No change properties` ticked at the `Yes`; a field left EMPTY at the selection's `Yes`
  under `All Selected` (the named device alone loses it and issue 2266's sentence is not
  said, as under `Only Current`: read in `slickprop::do_apply`, `## Join`).
- The whole regression was not run by me; the family, the fences and the regression's own
  start line for the two new suites were.
- The rehearsal's B6 (the real box at Next with the keyboard in the field) was measured
  after the change only; its "before" is row F6's (the same write after a Tab).

### About my own runs (part 2)

- **Every start behind the guard** (`sh /home/analog/gbs15/R14/ok_to_run.sh && nice -n 15
  ionice -c 3 ...`), with `TMPDIR=/home/analog/t14/f` and `env -u DISPLAY
  AUDIT_DISPLAY=private`, one process tree at a time: the serial `make`, the suites through
  `tests/headless/run_suites.sh` (`p2/run.sh`), the two start-line checks and the rehearsal
  through `tests/headless/gated_xschem.sh`. No bare `./src/xschem`; nothing on the user's
  screen. No `kill`, `pkill` or `killall`; no run was stuck.
- **Times, by `date`** (14 December 2026, MST): started 01:45:01; the guard let the build go
  after 3480 s (the hold of the other copy's whole regression), `make` rc 0 at 02:44:28;
  the join's proof 02:44:41 to 02:48:28; red first 02:48:38 to 02:50:25; green 02:50:52 to
  02:56:42; the rehearsal 02:57:06 and 02:57:31; family and fences 02:57:38 to 03:32:17;
  row L2 03:34:30 to 03:35:24; the fences again 03:36:02 to 03:38:34. The guard waited
  3480 s at the build and 1500 s in eleven waits for the load before suite runs: 83
  minutes in all, spent reading the code and writing the rows and the papers.
- **Waits**: every wait of mine was a bounded command of under 180 s; the chains of runs
  ran as background tasks of the session, each ending by itself (`p2/chain1.out` to
  `p2/chain6.out`, each with its `done` line).
- **Autosave files in the copy** (`*~.sch`, `*~.sym` outside the suites' scratch): 0 at the
  start, 0 at the end of the family run and of each run after it. `tests/headless/.scratch` empty at the end.
  `/home/analog/t14/f` empty at the start and at the end.
- **`/tmp/Xschem.log*`** (read by a listing only, never written): the newest was
  `/tmp/Xschem.log.3` of 13 December 19:49:04 at the start and is the same file with the
  same time at the end.
- **`/tmp/xschem_emergencysave_*`**: 21460 folders at 02:32, 1762 at 03:38. I removed none
  and no script of mine names them; the count fell while other sessions' runs were ending
  (the whole regression sweeps them), which I did not look into further.
- **Left in my folder** `/home/analog/gbs15/R14/F/p2/` (2.5 MB): the staged files, the
  chains and their outputs, `logs/`, the start-line outputs (`bannerd/`, `bannerd2/`), the
  rehearsal's copy of the bench and its two throwaway homes (`reh/`). Nothing of mine is
  left in the copy besides the changed and new files of `git status`; nothing in any other
  tree.
- **At the end**: `git status --short` 14 lines (10 changed, this receipt among them; 4
  new: the two suites and the two issue files), head `8c219b909`, nothing committed;
  `tests/headless/issue_stamp.tcl` once more after the last paper: `ok (0 problems)`.
- **Searched before building** (point 76): `owed.sh show` and the ledger's entry
  `device_limit_focus_scope` (read only; nothing added or cleared); the open issues for
  the box's wording and for the check at the loss of focus; the older look cards for a
  `Yes` at the box under `All Selected` (one card of issue 2165 names the box; none presses
  its `Yes` under `All Selected`); `tests/` and the quiz bank for a quote of the old end
  (the rows of `test_all_selected_says_2226` that were turned, no tip).

## Repair pass (part 2)

The repair pass on the second reading of part 2 (`/home/analog/gbs15/driver/verify14_F4.md`:
0 HIGH, 2 MEDIUM, 6 LOW), built on the driver's rulings X1 to X7
(`/home/analog/gbs15/R14/rulings14_F4.md`, 14 December 2026), in the same copy
(`/home/analog/g14f` on `8c219b909`, part 2 uncommitted, nothing committed). Tcl only: no C
changed, no build. Probes, the staged files, the chains of runs and the look card's script:
`/home/analog/gbs15/R14/F/p2/r2/`. Where this section and `## Part 2` differ, this section
is the last state.

### What each ruling became (repair pass, part 2)

| ruling | what it asked | verdict | where |
|---|---|---|---|
| X1 (F1) | one sentence where the selection's `Yes` under `All Selected` leaves devices unwritten that were selected when the edit was typed; nothing where none was | **built as ruled** | `slickprop::held_besides`, `slickprop::alone_say`, the `Yes` arm of `slickprop::maybe_apply_then`; rows Y3, Y4, Y6, Y12, R2 (said), Y1, Y5, Y7, Y13 (silent) |
| X2 (F2, card D1) | `words`: where the `Yes` writes more than one device the box says how many and by which setting; the write stays; one device is named as now; question form, three buttons | **built as ruled** | `slickprop::switch_question`; rows Y9, Y10, Y14, Y15, Y17, F2280-F6 (the new words), Y16 and the one-device rows (named) |
| X3 | P8, P2, P1, P3, P4, P5 confirmed; F4: the keyboard back in its field after the reload, if it is one call | **built** (one proc of five lines and one `focus` call) | `slickprop::kbd_tok`, the reload's arm of `slickprop::maybe_apply_then`; rows Y6k (red first), Y11k (control); with the REAL box the look script's line K1, at both sizes |
| X4 (F3) | the one-step paste of the check's own number: a Limit | **as ruled** (nothing built) | issue 2280, Limits (the measured detail added) |
| X5 (F5, F6) | the rows X1 and X2 need; the ending with no door taken out if nothing else reads it | **built as ruled** | rows above; `slickprop::unkept_say` has one ending (no other reader: grep of `src/` and `tests/`) |
| X6 (F7, F8) | F7 not this item's; F8: issue 2281's Limits say what the outline shows; build nothing | **as ruled** | issue 2281, Limits |
| X7 | the look card corrected where X1 and X2 change a step, typed once at both sizes | **built otherwise, said here**: no step of the reader's nine shows a box or a state that X1 or X2 changes (step 4's box is the one-device one, with nothing else selected), so the nine stand as written and THREE steps were added that show the new box and the new sentence; all twelve typed at 1366x768 and at 1920x1080 | `/home/analog/gbs15/R14/F/p2/F2_look.md`; records `p2/r2/look/k768.txt`, `k1080.txt` (and `m768.txt`, `m1080.txt`: the same twelve once more, with the keyboard probe K1 after them) |

Not touched: the owed entry `device_limit_focus_scope` (`slickprop::limits_check` is not in
this pass's diff) and the general question of issue 2166's Open 2.

### Procs changed or added, by full name (repair pass, part 2)

All in `src/property_form.tcl`:

- added `slickprop::held_besides` (X1: the count, before the write), `slickprop::alone_say`
  (X1: the sentence), `slickprop::switch_question` (X2: the box's words), all three right
  after `slickprop::unkept_say`; added `slickprop::kbd_tok` (X3) right before
  `slickprop::maybe_apply_then`;
- changed `slickprop::maybe_apply_then` (the box's `-message` is `[slickprop::switch_question
  $atsel]`; in the `Yes` arm the count before the write, the sentence after it, and the
  keyboard put back after the reload), `slickprop::unkept_say` (one argument, one ending);
- NOT changed in this pass: `slickprop::do_apply`, `slickprop::limits_check`,
  `slickprop::word_note`, `slickprop::result_typed`, `slickprop::update_dirty`,
  `slickprop::on_selection_changed`, `slickprop::after_apply`, `slickprop::adopt_selection`,
  `slickprop::nav`, `slickprop::unkept_line`, the engine.

### The box's new words, and the sentence (repair pass, part 2)

The box, where its `Yes` writes more than one device (the count is the engine's own at the
moment of the box, `xschem highlight_scope <setting> <the shown device>`: what an `OK`
writes):

- `Apply your changes to 3 selected devices (Apply to: All Selected) before switching?`
  (Prev and Next under `All Selected`)
- `Apply your changes to all 5 devices of this symbol (Apply to: All (same symbol)) before switching?`
  (every door under `All (same symbol)`)

Where it writes one device, as before: `Apply your changes to RA before switching?` (`this
instance` for a device with no name). `-type yesnocancel` and the title are as they were.

The sentence (X1), in the Command window and in the form's line:

- `Edit properties: the changes were written to RA alone, the device the question named: 2 other devices that were selected were left as they were.`
- `Written to RA alone, the device the question named: 2 other devices that were selected were left as they were`
  (for one: `1 other device that was selected was left as it was`)

### The choices made in this pass (COMMON point 115)

- **Q1 (X2, the words).** Asked: "how many devices, and by which setting (the selected
  devices; the devices of that symbol)". Chosen: a count and the setting's own name as the
  form's list shows it, and NO device name in the multi-device box (a name beside a count
  reads as "this one and ..." and is untrue where the shown device is not among the written
  ones). Other: `Apply your changes to RA and 2 other selected devices ...`. Undo: the two
  strings in `slickprop::switch_question`.
- **Q2 (X2, the count).** Asked: "the box says what it will write: how many devices".
  Chosen: the engine's own count at the moment the box comes up (`xschem highlight_scope`),
  so a device selected behind the form by a typed command is counted (row Y15: 4) and a
  selected device of another cell is not (row Y15: 2); a selection changed by a script
  while the box waits is not in the number (issue 2281 says so; no hand reaches it). Where
  the count is one the box names the device that is written (the shown one; since the last
  pass also where it is not the shown one, row Y18); where it is none, the shown one.
  Other: count the form's own list (untrue where the selection was changed behind the
  form). Undo: the `if` that asks the engine in `slickprop::switch_question`.
- **Q3 (X1, who is counted).** Asked: "other devices that were selected when the edit was
  typed". Chosen: the devices of the form's own list (the selection as the form last took
  it) that are of the shown device's cell, the shown one not counted: the devices an `OK`
  before the press would have written. A device of another cell is not counted (row Y13);
  the press's own device is counted where it was one of them (row Y12); a device deselected
  behind the form is still counted and one selected behind it is not (measured at the
  closing read). Other: every device of the list. Undo: the test of the cell in
  `slickprop::held_besides`.
- **Q4 (X1, where it is said).** Asked: "the form's line says so". Chosen: the form's line
  and the Command window (as issue 2226's sentences), not the status line. It is also said
  at a press on the empty sheet with others selected (row Y6: `1 other device`), which the
  ruling's list of doors does not name and its rule covers (confirmed, ruling Z7). Other:
  the form's line alone; or not at the empty sheet. Undo: the `::ciw_echo` line of
  `slickprop::alone_say` for the first; for the second a test of `$id1 ne $id0` on the line
  that calls it.
- **Q5 (X3, the keyboard).** Asked: "after the reload the keyboard is where it was, the
  same field of the same device", if it is one call. Chosen: put back only where it WAS in
  a field of the form at that `Yes` (row Y11k: on a button it stays on the button; with a
  hand's press the keyboard may be in the sheet and is left there); one proc of five lines
  and one `focus` call, a little more than one call. Other: a Limit (the keyboard left in
  the form's window, in no field). Undo: the two lines around `slickprop::after_apply` in
  the reload's arm, and `slickprop::kbd_tok`.
- **Q6 (X7).** Said in the table above: three steps added, none of the nine changed.
- **Q7 (the tip).** No new tip (the topic `Apply to` would be at its cap): the tip
  `propform-yes-writes-named` got one sentence for X1, one for X2 and two proof quotes.
  Its explanation has a budget of 420 characters (row A9 of `test_startup_quiz`, which went
  red on my first wording): to fit, the sentences about `No` and `Cancel` were cut to `No
  writes nothing; Cancel stays on RA`, and the box's new words are described, not quoted.

### Rows, each red first (repair pass, part 2)

Red on the copy as part 2 left it (the product's file with md5 `1ddc7e9e...`, the new and
turned rows already in the suites: `p2/r2/chainR1.sh`, `p2/r2/chainR1.out`, logs
`p2/logs/r2red_*`), then the staged repair went in (the script copies it only where the
tree's two files are still the ones the stage was made from) and the same runs were green
(logs `p2/logs/r2green_*`). The reader's rows `S-shift`, `S-dev-in`, `S-rect`, `C2`,
`S-next`, `G5-prev-mid`, `S-typedsel-next`, `A-*`, `G6` of `Fv2/reh/fv2.tcl` were the shapes;
nothing was changed there.

`tests/headless/test_yes_writes_named_device_2281.tcl` (23 checks with a display, 26 with the session log, 2 without a display; it had 14, 17 and 2):

| row | ruling | what it drives | before the pass (red) | after |
|---|---|---|---|---|
| Y3 (turned) | X1 | RA, RB, RC selected, a press on RD, `Yes` | nothing said | the sentence, 2 others, Command window and form's line |
| Y4 (turned) | X1 | a Shift-press that adds RD | nothing said | the sentence, 2 others (RD not counted) |
| Y6 (turned) | X1 | RA, RB selected, a press on the empty sheet | nothing said | the sentence, `1 other device` |
| Y12 (new) | X1 | a press on RB, which was selected | nothing said | the sentence, 2 others |
| R2 (new) | X1 | a rectangle over RB and RC by the editor's own press, drag and release | nothing said | the sentence, 2 others; one box |
| Y13 (new) | X1 | the silent cases: RA and a capacitor selected; `No` | green: nothing said | the same |
| Y9 (turned) | X2 | Next, three selected | the box named RA | `... 3 selected devices (Apply to: All Selected) ...`, three buttons |
| Y14 (new) | X2 | Prev from the middle one of three | the box named RB | 3 selected devices |
| Y15 (new) | X2 | Next with a device selected behind the form; with a device of another cell selected | the box named RA, twice | 4 selected devices; 2 selected devices |
| Y10 (turned) | X2 | a press on RD under `All (same symbol)`; under `Only Current` | the box named RA | `... all 5 devices of this symbol ...`; RA named |
| Y17 (new) | X2 | Next and Prev under `All (same symbol)`; `No` and `Cancel` at a multi-device box | the boxes named one device | all 5 devices; No and Cancel write nothing |
| Y16 (new) | X2 | Next where one device is written (RA and a capacitor selected) | green: RA named | the same |
| Y6k (new) | X3 | the keyboard after the `Yes` at a press on the empty sheet | in the form's window, in no field | in the field `value` |
| Y11k (new) | X3 | the same with the keyboard on the `OK` button | green: on the button | the same |

`tests/headless/test_count_word_after_tab_2280.tcl` (13, 15 and 3 checks, as before): row F6 (turned: it counted
the boxes, now it reads the box) red before with `Apply your changes to RC before
switching?`, green after with `Apply your changes to 5 selected devices (Apply to: All
Selected) before switching?`.

Rows Y1, Y2, Y5, Y7, Y8, Y11, R1, L1 to L3 and the Z rows are as part 2 left them (the
one-device box, the silent cases, No and Cancel).

The red runs: with a display 2281 11 FAILED (12 passed: the rows above marked green and the
rows of part 2), 2280 1 FAILED (12 passed); `--logdir` 11 FAILED (15 passed) and 1 FAILED
(14 passed). In every red row the only difference from the expected list was the ruled one
(the sentence missing, the box's old words, the keyboard not in the field): what was
written, the form's device, the selection and the undo steps were already as expected; in
row R2 the rectangle by the editor's own events selected RB and RC and raised one box.

### What I ran, by arm (repair pass, part 2)

Every start behind the guard at `nice -n 15 ionice -c 3`, `TMPDIR=/home/analog/t14/f`,
`env -u DISPLAY AUDIT_DISPLAY=private`, through `tests/headless/run_suites.sh` (`p2/run.sh`)
or `tests/headless/gated_xschem.sh`, one at a time. No build (Tcl only).

- **Red first** (`p2/r2/chainR1.out`): above.
- **Green, the two new suites** (the same chain, after the repair went in): 2281 ALL PASS
  with a display (23 checks), `--logdir` (26), `--nogui` (2); 2280 ALL PASS (13), (15), (3).
- **The turned suite of issue 2226** (`p2/r2/chainR2.out`, `chainR2b.out`): its row B5 (a
  press on the empty sheet with two resistors selected, `Yes`) expected "nothing is said"
  and went RED on the repaired copy with the ruled sentence (`1 other device that was
  selected was left as it was`): 1 FAILED (10 passed) with a display, 1 FAILED (21 passed)
  on `--logdir`. I had not foreseen it; the run found it. The row was turned to the
  sentence (its reason stands in it), and the suite is ALL PASS: (11), `--logdir` (22),
  `--nogui` (1).
- **Issue 2201's suite and part 1's five** (`p2/r2/chainR2.out`), all PASS. With a display:
  2201 10 checks, 2263 13, 2264 9, 2265 34, 2266 15, 2166 33. `--logdir`: 11, 14, 9, 36,
  16, 33. `--nogui`: 7, 1, 1, 1, 1, 1. The same counts as before the pass.
- **The rest of the family** (`p2/family.txt` less the nine suites above: 23 suites;
  `p2/r2/chainR2b.out`, logs `p2/logs/r2fam_*`), on the repaired copy: with a display 23
  PASS; `--logdir` 23 PASS; `--nogui` 21 PASS and the 2 that skip themselves whole without
  a display (`test_prop_form_readonly`, `test_cadence_q_scope`; both PASS on the other two
  arms). No TIMEOUT, no NORESULT.
- **The fences** (`p2/fences.txt`, 10): `--nogui`: 9 PASS (`test_issue_stamp` 102 checks,
  `test_home_isolation` 123, `test_ase_saved_results_1705` 85, `test_registered_banner_1626`
  10, `test_selflog_grep_guard` 392, `test_ase_simchoice_1395` 31, `test_fluid_capture_1817`,
  `test_suite_watchdog_1403` 40, `test_no_untitled_litter` 28) and ONE RED that the pass had
  made: `test_startup_quiz` row A9 (`propform-yes-writes-named.why=526`: the tip's
  explanation, with the two sentences added, was over its budget of 420 characters), red
  on both arms (1 FAILED of 773; of 858 with a display). The explanation was cut to 411
  characters (the proof quotes as they were) and the fence ran again on both arms
  (`p2/r2/chainR4.out`): ALL PASS (773 checks) and (858). With a display also
  `test_issue_stamp` 102, `test_home_isolation` 123, `test_registered_banner_1626` 10,
  `test_no_untitled_litter` 29: PASS.
- **The regression's own start line** for the two new suites (`hcases` arm: `--nogui --pipe
  -q --nolog --script`; `dcases` arm: a display and `--logdir`), after the pass: exit 0, one
  whole line `OVERALL: ok (N checks)`, one `RESULT: ALL PASS` line, no death marker, on each
  arm for each suite.
- **The form's own checks that are in no list** (`tests/property_form/wrap.tcl`, as the
  reader ran it): exit 0, 288 PASS, 0 FAIL.
- **Lists and stamps**, after the last paper: two terminators, `hcases` 557 entries,
  `dcases` 537, none twice, none outside the lists, the bank complete with no key twice;
  `ISSUE-STAMP: ok (0 problems)`.
- **Not run by me**: the whole regression.
- **The look card** (X7; `p2/r2/look/startlook3.sh`, `look3.tcl`; records `k768.txt` and
  `k1080.txt`): the twelve steps in the user's form (their start line's rc and a copy of
  their settings on my copy of the bandgap bench), at 1366x768 and at 1920x1080, each start
  exit 0. Steps 1 to 9 show what the reader's card says. Step 10: the REAL box reads `Apply
  your changes to 5 selected devices (Apply to: All Selected) before switching?`, three
  buttons on the screen; `Cancel`: nothing written, the form on R1 with 2 in `mult`. Step
  11: a press on R2: the box `Apply your changes to R1 before switching?`; `Yes`: `mult` 2
  in R1 alone, the form on R2, R2 alone selected, the form's line `Written to R1 alone, the
  device the question named: 4 other devices that were selected were left as they were` in
  view with `OK`, `Apply`, `Cancel` in view; the Command window holds the long form. Step
  12: `Cancel`, `u`: all five as they were. The two records differ in the screen's size and
  places only. No autosave file in my bench copy. Typed a second time at both sizes after
  the tip's cut (`m768.txt`, `m1080.txt`: steps 10 to 12 word for word the same), with one
  probe line beside the card, K1 (ruling X3 with the REAL box): the keyboard is in the
  field after the `Yes` at a press on the empty sheet.

### What changed that nobody asked for (repair pass, part 2)

1. The box at Prev/Next under `All Selected` and at every door under `All (same symbol)` no
   longer shows the name of the shown device where more than one device is written (Q1).
2. Asking the engine for the count sets the white outline to what the `Yes` will write and
   redraws the sheet once before the box. At Prev and Next and under `All (same symbol)`
   that is the outline that was already there.
3. `slickprop::unkept_say` takes one argument (it had an optional second); no caller in
   `src/` or `tests/` passed it besides the one changed here.
4. Row F2280-F6 now reads the box's words (it counted the boxes); rows Y9 and Y10 of the
   2281 suite are turned to the new words, rows Y3, Y4 and Y6 to the sentence; row T2226-B5
   (a press on the empty sheet with two resistors selected) is turned from "nothing is said"
   to the sentence: the run found it, I had not listed it.
5. Older cards (COMMON point 90): the box is quoted in the page's sources under
   `/home/analog/opx_spike/rulings_1915/` (`cards.json` and its group files `open11` to
   `open14`, `confirm13`), read only: every quote there is of a state BEFORE a build (issue
   2165's tab cases, issue 2226's card, this item's own card) or of the one-device box; no
   card's step shows the box at Prev or Next under `All Selected` or under `All (same
   symbol)`, so no older step becomes untrue. In the tree: issue 2280 quoted the old box at
   Next (turned), issues 2165, 2263, 1789 quote the one-device box or a state of before
   (left).

### Decisions that are the user's (repair pass, part 2)

- **D1 is closed by the driver's ruling X2 as `words`**; a confirm card for the page. What
  was asked: the box named one device where its `Yes` wrote every device of the setting.
  What is built: "At Prev/Next under `All Selected` and under `All (same symbol)` the box
  now says how many devices its `Yes` writes; the write is unchanged", with the two quoted
  boxes. The other options: `leave` (the box as it was), `named` (that `Yes` writes the
  named device alone there too: one test in `slickprop::do_apply`), and Q1's other wording
  (`RA and 2 other selected devices`). Undo: the two `return` lines with a count in
  `slickprop::switch_question` (the box then names the shown device again).
- **X1's sentence** is the driver's ruling on the reader's F1; a confirm card. What was
  asked: under `All Selected` the selection's `Yes` writes the named device alone, and the
  devices selected with it stayed unwritten with no word. What is built: the sentence as
  quoted, in the form's line and the Command window (Q3, Q4). The other option: say
  nothing (as part 2 first had it). Undo: the line `if {$others > 0} { slickprop::alone_say
  $nm $others }` in `slickprop::maybe_apply_then`.

### Findings (repair pass, part 2)

None new in the product. Two reds were made by the pass itself and are repaired in it: row
T2226-B5 expected silence where the ruled sentence is now said (the row was turned), and
the tip's explanation went over its budget (row A9 of `test_startup_quiz`; cut). One older
Limit met on the way and left in this pass: where the write under `All Selected` at Prev
or Next reaches ONE device and that device is not the shown one (the selection changed
behind the form by a typed command), the box named the shown device. Cured in the last
pass (`## Last pass (part 2)`): the box names the device that is written.

### What the driver must decide (repair pass, part 2)

1. Q1: the multi-device box carries a count and the setting and NO device name (built); or
   `Apply your changes to RA and 2 other selected devices ...`.
2. X7: three steps were ADDED to the look card and none of the nine changed (none shows what
   X1 or X2 change): take the twelve, or keep the nine.
3. Q4: the sentence is also said at a press on the empty sheet where another device was
   selected (the rule covers it; the ruling's list of doors does not name it; row T2226-B5
   turned for it).

### Gaps I know of (repair pass, part 2)

- No row by the editor's own events for the Ctrl-press (the selection ends empty) and for
  the button release after a typed select (the reader's `S-ctrl`, `S-typedsel-press`): at
  the form's hook they are the roads of rows Y6 and Y4. The rectangle has its own row (R2),
  by the editor's own press, drag and release.
- The rows' box is a stand-in: it cannot show the buttons and does not take the keyboard.
  The REAL box with the new words and the sentence after it were driven in the user's form
  at both sizes (the look card's steps 10 and 11), under `All Selected` only: the real box
  under `All (same symbol)` was not raised (rows Y10 and Y17 read its words from the
  stand-in).
- The keyboard after the reload (X3): row Y6k is with the stand-in; with the real box it is
  the probe line K1 of the look script (beside the card: `Only Current`, 3 typed into
  `mult`, a press on the empty sheet, `Yes`: the keyboard is in the field `mult` as it
  stands after the reload, at both sizes). A hand's press on the sheet, which may take the
  keyboard into the sheet, was not driven (no XTEST tool here).
- Where the count is ONE and that one device is not the shown one (the selection changed
  behind the form by a typed command), the box still named the shown device (older): read
  in the code in this pass, measured at the closing read, cured in the last pass (row Y18).
- The white outline at the box (F8): said in issue 2281's Limits, not measured in this
  pass; measured at the closing read, and the Limit corrected to it in the last pass.
- Not driven in this pass either: a session log of before the change given again; the
  legacy form; `No change properties` ticked at the `Yes`; a device made anew under the form.
- The whole regression was not run by me. `tests/property_form/wrap.tcl` (in no list) was.

### About my own runs (repair pass, part 2)

- **Times, by `date`** (14 December 2026, MST): the pass started 05:15:07. The hold of
  another tree's whole regression stood until about 06:31; the guard made my first start
  wait 4080 s (the red chain was started at 05:23:58 and ran from 06:31:58), and that time
  went into the reading, the rows, the staged repair and the papers. Red first 06:31:58 to
  06:33:25; the repair in at 06:33:25; green 06:33:25 to 06:34:52; the turned suite, issue
  2201's, part 1's five and the look card 06:34:57 to 06:36:38; row T2226-B5 turned and its
  suite again 06:37:38 to 06:38:19; the rest of the family, the fences, the start lines and
  the lists 06:38:19 to 06:49:49; the quiz fence again and the look script with the keyboard
  probe 06:50:06 to 06:51:20. No other guard wait in this pass.
- **Every start behind the guard**, `nice -n 15 ionice -c 3`, `TMPDIR=/home/analog/t14/f`,
  `env -u DISPLAY AUDIT_DISPLAY=private`, one process tree at a time (the chains
  `p2/r2/chainR1.sh` to `chainR4.sh` as background tasks of the session, each ending by
  itself with its `done` line; my waits on them were bounded commands of under 180 s). No
  `kill`, `pkill` or `killall`; no run was stuck or timed out. Nothing on the user's screen.
- **The order of the changes in the tree**: the new and turned rows first (the product as
  part 2 left it), the red run, then the staged product and bank (copied by the chain only
  after it had checked the tree's two files against the md5 the stage was made from); row
  T2226-B5 and the tip's explanation after their reds. `/home/analog/g14fb` (the code
  before part 2) and `/home/analog/gbs15/R14/Fv2/` were read, never written.
- **Autosave files in the copy** (`*~.sch`, `*~.sym` outside the suites' scratch): 0 at the
  start and at the end; `tests/headless/.scratch` empty at the end; `/home/analog/t14/f`
  empty at the start and at the end; no autosave file in my bench copy.
- **`/tmp/Xschem.log*`** (read by a listing only): the newest is `/tmp/Xschem.log.3` of 13
  December 19:49:04, at the start and at the end.
- **`/tmp/xschem_emergencysave_*`**: 2053 folders at 05:27, 2150 at 06:51. I removed none.
  My family run holds the two suites the reader names as leaving such folders
  (`test_door_refuses_while_form_holds_typed_2170`, `test_own_deselect_line_2278`: the
  reader's F7, ruled X6 as not this item's), on three arms each; other sessions were
  running too, and I did not tell their folders from mine.
- **Left in my folder** `/home/analog/gbs15/R14/F/p2/r2/`: the staged product and bank
  (`src/`), the suites as they were before the pass (`*.before_repair.tcl`), the chains and
  their outputs, the receipt's parts, `look/` (the look script, its copy of the reader's
  helpers, the reader's card as it was, four records, four throwaway homes, the session
  logs of the four starts), `bannerd/`, `pf/`. The corrected card is
  `/home/analog/gbs15/R14/F/p2/F2_look.md`. Nothing of mine is left in the copy besides
  the files of `git status` (14 lines: 10 changed, 4 new; head `8c219b909`; nothing
  committed), and nothing in any other tree.

## Last pass (part 2)

The last small pass on the closing read of the repair pass
(`/home/analog/gbs15/driver/verify14_F5.md`: HOLDS, 7 LOW), built on the driver's rulings
Z1 to Z7 (`/home/analog/gbs15/R14/rulings14_F5.md`, 14 December 2026) in the same copy
(`/home/analog/g14f` on `8c219b909`, nothing committed). Staged files, the suites and the
card as they were before it, the chain and its output: `/home/analog/gbs15/R14/F/p2/r3/`.
The product's diff of this pass alone: `p2/r3/last_pass_code.diff` (one line of code and
six comments in `src/property_form.tcl`).

| ruling | verdict | what was done |
|---|---|---|
| Z1 | **built as ruled** (the one line and its row) | in `slickprop::switch_question`, before its last `return`: where the engine's list holds ONE device and it is not the shown one, the box names that device (`xschem getprop instance <its number> name`); the write is not changed. Row F2281-Y18, red first. The Limit of issue 2281 that held the case is gone; what is left of it: a written device with NO name (the box then names the shown one), and none selected (the shown name and issue 2226's sentence, the row's second half). |
| Z2 | as ruled (papers) | issue 2281's Limit about the white outline says what the closing read measured |
| Z3 | as ruled | the comment at the head of the `yes` arm of `slickprop::maybe_apply_then`; `### Cards (part 2)` (K4, P6, P7, P9), `### Decisions that are the user's (part 2)` D1 and `### What the driver must decide (part 2)`; the choices Q2 to Q5 and the two confirm cards of the repair pass each with what was asked, the other option and the undo; issue 2281's clause about a device deselected behind the form |
| Z4 | as ruled (one clause, nothing built) | issue 2281: the number is the count when the box comes up |
| Z5 | as ruled | row F2281-Y6k reads `type_into`'s answer: where the keyboard never reached the field it prints a `skip:` line that says so and is not scored against the form |
| Z6 | as ruled, NOT typed | `/home/analog/gbs15/R14/F/p2/F2_look.md`: the start line makes a fresh folder each time (`mktemp -d`), copies the tree's own block `sky130A/xschem_libs/sky130_tests_ase/bandgap` into it and gives R1 to R5 of the copy their counts; a step 13 leaves without saving. The copy-and-set part of the line was run once in my folder (no xschem start): its sheet is byte for byte the one the twelve steps were driven on. Step 13's box is read in the code (`ask_save`), not driven. |
| Z7 | nothing to do | the three choices stand |
| labels | as ruled | no pass, ruling or role label is left in the lines this part added to `src/property_form.tcl` (five places) or in the three suites (the 2281 suite's header, three comments and fourteen row texts; one comment and one row text of the 2226 suite; one row text of the 2280 suite); the rows' checks are unchanged by it |

**The box's words at Z1's door**: `Apply your changes to RD before switching?` (RA, RB, RC
selected, the form on RA, the selection changed behind the form to RD alone, Next; it read
`Apply your changes to RA before switching?` while RD was written).

**Row red first** (`p2/r3/red.out`, log `p2/logs/r3red_gui_*`): the 2281 suite with row Y18
on the product as the repair pass left it, with a display: 1 FAILED (23 passed), Y18 alone,
and in it the box's words alone (RD written, the form on RB and one undo step were as
expected; its second half, none selected, as expected).

**Runs after the line went in** (`p2/r3/chainZ.out`, logs `p2/logs/r3_*`; every start behind
the guard, which did not wait, one at a time): ALL PASS, display / `--nogui` / `--logdir`:
2281 24 / 2 / 27 checks; 2280 13 / 3 / 15; 2226 11 / 1 / 22; 2201 10 / 7 / 11. Part 1's five
with a display: 13, 9, 34, 15, 33. `test_startup_quiz`: `--nogui` 773, with a display 858.
`check_lists.tcl`: two terminators, 557 and 537 entries, none twice, none outside the
lists, the bank complete. `issue_stamp.tcl`: `ok (0 problems)`.

**Not done, not run**: the rest of the family, the other fences, the regression's own start
lines and `tests/property_form/wrap.tcl` were not run again after this pass (the rulings
name the runs above); the whole regression; the look card was not typed (ruled); no row for
a written device with no name; the stale figure in `## Join` that the closing read names
(`check_lists.tcl`: 535 and 515 entries, of part 1's time) is left as it stands.

**About my own runs**: started 07:26:03 by `date`; the red run 07:29; the line in at
07:30:11; the chain ended 07:33:38. No `kill`; no run timed out; nothing on the user's
screen. At the end: `git status --short` 14 lines, 0 autosave files, the suites' scratch
and `/home/analog/t14/f` empty. Left in my folder besides the files named above:
`p2/r3/look_try.iBqCEP` (the copy of the block made by the card's line, 36 K).

## Last pass (part 1)

The last small pass, after the closing read (`/home/analog/gbs15/driver/verify14_F2.md`:
0 HIGH, 1 MEDIUM made by the repair pass, 5 LOW) and the driver's rulings L1 to L5
(`/home/analog/gbs15/R14/rulings14_F2.md`, 14 December 2026). Clock by `date`: started 00:35:26 MST on 14 December 2026; rows, the prepared change and the papers
written by 00:48; the chain's first start then waited behind the guard for 3000 s and its
second for 60 s (a whole regression of another copy held the machine); the runs went from
01:34:18 to 01:39:36; closed at 01:41:03. About 18 of the 45 minutes were my own work.
Tcl only: no C changed, nothing built again, nothing committed.

| ruling | what was done | where |
|---|---|---|
| L1 the title `Edit Pin` | **built**: back in the list of titles; rows E1, E2 red first | `property_form_up` |
| L1 the sibling (R3's rule for that form) | **BUILT** (the first of the ruling's two ways: seven lines of product code): a name or a direction typed into `Edit Pin` and not applied holds Ctrl-w (the form's own window), File > `Quit Xschem` and the main window's close button where it ends xschem, with R3's line; rows E3, E5 red first | `schpin::holds_typed`, one line in `form_holds_question` |
| L2 issue 2266's sentence at a press that corrects a number | **BUILT** (two lines): a line of its own under the corrections' lines, at `Apply` and at the `OK` issue 2167 keeps up; rows M4, M5 red first | `slickprop::after_apply` |
| L3 the line goes when its door goes through | **BUILT** (one proc of six lines, one call): the two lines that say `nothing was closed`, in the form's own line and in the status line; row G1 red first | `form_line_gone`, called in `form_holds_question` |
| L4 papers | card K16 (what the user no longer sees), cards K17 and K18 (how to undo), the receipt's two sentences on the pin's form, issue 2265's words (`Edit Pin`; a tab has no close button of its own), issue 2266's Limit on a press that corrects a number | this receipt, the two issue files |
| L4 "The same file in two tabs ... Not driven" | **TAKEN OUT** of issue 2265: not driven by me (the fixture is issue 2077's block tab; I did not make it in the time the ruling gives), and by the reader's reading the sentence was the other way round. Nothing is said of that case now | issue 2265, Limits |
| L5 rows | E1 to E5, G1, M4, M5; C8 (card K11 with the keyboard on the sheet) | the two suites |

**L1, the words.** No new sentence: under `Edit Pin` the doors say issue 2265's two lines
with that title, e.g. ``Close the form `Edit Pin` first: nothing was closed (Close)`` and
``Press OK or Cancel in the form `Edit Pin` first: nothing was closed (Close)`` (whole in
the Command window as for the instance's form). `Edit Pin` has no line of its own: status
line and Command window (issue 2265, Limits). "Holds something typed" is what that form's
Apply would write (`schpin::apply`'s own two tests): card K19.

**L2.** `slickprop::after_apply`, the branch for a press the limits corrected: the text of
`devlim::press_say` (two lines and the closing one, as before) with `slickprop::emptysaid`
appended as one more line. The status line is as before (issue 2167's short form); issue
2226's sentence is not added at such a press, as before.

**L3.** `form_line_gone` is called where `form_holds_question` answers 0 to the door's own
question with a form up (Ctrl-w's second asking, the Quit's one), not at Ctrl-w's first
asking (the `typed` part, after which the door may still be refused). It tests the text's
words by two patterns and touches nothing else: card K20.

**Rows, RED FIRST on the copy as it stood** (the rows written, the product untouched;
`/home/analog/gbs15/R14/F/logs/l0_gui_*`; the chain `/home/analog/gbs15/R14/F/last/chain.sh`
then applied the prepared change `last_product.patch` and ran the rest):
- `test_close_quit_say_form_up_2265`: `5 FAILED (29 passed)`: E1, E2, E3, E5, G1 (under
  `Edit Pin` the question was tried and nothing was said; with a name typed on a clean
  sheet the tab closed and the Quit took its last steps; the line stood after its door had
  closed the tab). Green as they stood, as meant: E4 (nothing typed: the tab closes) and C8.
- `test_empty_count_all_selected_says_2266`: `2 FAILED (13 passed)`: M4, M5 (the form's
  line held the three lines of the corrections and not this issue's sentence).

**Runs after the change** (`/home/analog/gbs15/R14/F/last/chain.out`, logs `l1_*`, `l1s_*`):
| suite | display | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_other_form_door_says_2263` | ALL PASS (13) | ALL PASS (14) | ALL PASS (1) |
| `test_edit_prop_scope_asks_door_2264` | ALL PASS (9) | ALL PASS (9) | ALL PASS (1) |
| `test_close_quit_say_form_up_2265` | ALL PASS (34) | ALL PASS (36) | ALL PASS (1) |
| `test_empty_count_all_selected_says_2266` | ALL PASS (15) | ALL PASS (16) | ALL PASS (1) |
| `test_second_door_form_up_2166` | ALL PASS (33) | ALL PASS (33) | ALL PASS (1) |

- The two suites with new rows once more on the display arm at `AUDIT_SCREEN=1366x768x24`:
  2266 ALL PASS (15), 2265 ALL PASS (34): rows M4 and M5 hold that OK, Apply and Cancel
  are in view there with four lines in the form's line (the suite's own form).
- Beside them on the display arm, all PASS: `test_limits_line_in_form_2167` (36),
  `test_all_selected_says_2226` (10), `test_form_stays_other_tab_2165` (37),
  `test_pins_size_keys_2284` (126), `test_count_correction_said_2154` (30),
  `test_close_button_tab_asks_2050` (12), `test_block_tab_closes_without_a_word_2077`
  (21), `test_prop_form_readonly` (7).
- The fences on `--nogui`, all PASS: `test_selflog_grep_guard` (392), `test_issue_stamp`
  (102), `test_home_isolation` (123), `test_startup_quiz` (749),
  `test_registered_banner_1626` (10), `test_no_untitled_litter` (28).
- The regression's own start line for the four registered suites (`banner.sh`): 8 of 8
  exit 0, one whole line `OVERALL: ok (<n> checks)`, `RESULT:` the last non-empty line, no
  death marker.
- `check_lists.tcl`: `hcases` 535, `dcases` 515, both end on `test_no_untitled_litter`, no
  duplicate, the quiz bank complete with 552 questions. `issue_stamp.tcl`: `ISSUE-STAMP: ok
  (0 problems)`.
- The skips are the arms' own (the session-log rows on the arms without a log; the rows of
  a form on the arm without a display).

**The look card** `/home/analog/gbs15/R14/F/F1_look.md` is unchanged and was not typed
again: none of its thirteen steps shows the pin's form, a press that corrects a number, or
a door that goes through with the form up.

**Not done in the last pass.** The case of the same file in two tabs (above). No row with a
REAL key from the X server for card K11 (row C8 gives the sheet's window the keyboard and
hands the key to the editor as the suite's other rows do). The rows M4 and M5 ran at
1366x768 in the suite's own form, not in a copy of the user's settings. The whole
regression, the Before binary for the new rows, and the family beyond the suites named
above were not run again.

## Repair pass (part 1)

13 December 2026, 21:17 to 21:50:46 by `date` (35 minutes of the 90; the guard's waits:
none). The driver's rulings `/home/analog/gbs15/R14/rulings14_F1.md` on the second reading
`/home/analog/gbs15/driver/verify14_F1.md` (0 HIGH, 5 MEDIUM, 4 LOW), built in the order
R3, R1, R2, R4, R5; R6 is a Limit; R7. Tcl only.

| ruling | verdict | where |
|---|---|---|
| R3 (F5, older; U1): what is typed into the form is not lost at a close | **built** | `form_holds_question` (the `typed` rule), `slickprop::holds_typed`; `close_schematic_window`, `quit_xschem` |
| R1 (F2): a sentence nobody sees is not said | **built**: the form's own line | `form_line_say`, `form_up_say`, `slickprop::press_line`, `slickprop::apply_now`, `slickprop::ok` |
| R2 (F1): the read-only viewers | **built** | `property_form_up` |
| R4 (F3, U4): every field left empty | **built** | `slickprop::count_emptied`, `slickprop::count_emptied_say` |
| R5 (U3): the other doors that must ask | **built** (1 line in `ask_save`, a proc of 9 lines); File > `Open`, File > `Clear Schematic` and the way up driven | `form_holds_ask_say`, `ask_save` |
| R6 (F4): a typed line of several commands | **NOT built: a Limit** (issue 2265, Open 4) and a line under `## Join` | — |
| R7 F6 | as built; written in issue 2264 as a choice with the other option | papers |
| R7 F7 | **built for this issue's own lines**; NOT for issue 2166's line (card K14) | `form_line_down` |
| R7 F8, F9 | rows and papers, below | — |

**R3.** While the instance's form `Edit Properties` holds a change that was not applied
(`slickprop::is_dirty`) and nothing is unsaved, Ctrl-w, File > `Quit Xschem` (and Ctrl-q)
and the main window's close button where it ends xschem close nothing and say one line
(the words: card K9). With the sheet edited the line is the one first built, and the main
window's close button says it too (`then close the window again`). In
`close_schematic_window` the `typed` rule is asked BEFORE `close_without_a_word`, which
releases things. The read-only viewer holds nothing that can be written: 0 there.

**R1.** `form_line_say <long> <short>`: Command window, status line, and
`slickprop::limits_line $short`, which writes the form's own line where the form is the
instance's (or its read-only viewer) and does nothing under another form. `form_up_say`
writes its line there too when the instance's form is up (issue 2263). Issue 2266's short
sentence is kept by `slickprop::count_emptied_say` (`slickprop::emptysaid`) and written by
`slickprop::press_line` after an `Apply`, and after the `OK` that issue 2226 keeps up
(both short sentences then, issue 2226's first). At a plain `OK` the form is gone: the
status line and the Command window are all there is (issue 2266, Open 2).

**R2.** `Properties (read-only)` and `Pin (read-only)` are in `property_form_up`'s list.
(CORRECTED IN THE LAST PASS, ruling L1: this paragraph said "`Edit Pin`, a title no form
has, is out of it". That was untrue. `Edit Pin` is the title of `schpin::edit_form`, the
form of a pin PLACED on a sheet; `Edit Pin properties`, told by the pattern, is the form
of a SYMBOL's pin. The repair pass took the title out and the doors were silent under that
form again; the last pass put it back, with rows E1 and E2.) The viewer of an instance has
a line of its own; `Pin (read-only)`, `Edit Pin` and the forms that wait have none: status
line and Command window.

**R4.** No rule of the device limits is read any more: every attribute the shown device had
and the edit leaves empty, that a device OTHER than the shown one among the write's targets
has set, is named; several in one sentence. The engine's target list is asked once per
press (it was once per count attribute).

**R5.** `ask_save` returned at once when `.dialog` existed; it now calls
`form_holds_ask_say $ask` first, which says the line when the window in the box's place is
a property form, and nothing when it is the box itself or another form. One road is left
silent by name: `close_schematic_window button` (the main window's close button where it
closes the tab in front: issue 2050's road; row K4).

**R6, not built.** `door_press_declined`'s branch for a typed line of several commands
writes the commands before the door (`door_typed_first`, which walks the call frames and
keeps `::door_typed_rest`) and the comment; the commands behind a door that returned have
not run when the door is refused, and a second door in the same line calls the proc again.
That is not 15 lines and it is the replay door's item's proc. Limit: issue 2265, Open 4.

**R7 F7.** `form_line_say` binds `form_line_down` to the form's end: the status line's copy
of THIS issue's sentences comes down when the form is closed, if the window in front still
reads it (row C7). `Close the form that is open first` is issue 2166's line: its standing
after the form closed is that issue's Open 4, whose recommendation is `leave`, taken under
the user's words of 10 December; it is left (card K14).

### Rows, each red first

Written before the code and run on the copy as it stood (`logs/r0_gui_*`): 2265 `10 FAILED
(14 passed)`: C3 (turned: it had pinned the silent close), K3 (turned: it had pinned the
silent close button), P1, P2, O1, O2, V1, Q6, Q7 and W2 (W2 by its own expectation, put
right: it is green on the code as it stood); 2263 `1 FAILED (12 passed)`: V1; 2266 `3
FAILED (10 passed)`: M1, M2, M3. Rows O3, K4 and C7 were added after the code: O3 and C7
are red and K4 green against the binary of `/home/analog/g14wb` (`logs/rb_gui_*`: 2265 `20
FAILED (7 passed)`, 2263 `9 FAILED (4 passed)`, 2266 `8 FAILED (5 passed)`; that tree's
status empty before and after).

| row | what it drives |
|---|---|
| C3-2265 (turned) | nothing unsaved, a note typed in the form, Ctrl-w: nothing closes; the line in the three places |
| C5-2265 | the same with NOTHING typed: the tab closes as before |
| C6-2265 | the form of the FIRST tab holds a note, Ctrl-w in a second tab with nothing unsaved: that tab closes as before |
| C7-2265 | after the refused Ctrl-w, `Cancel` in the form: the status line no longer reads the line |
| Q6, Q7-2265 | nothing unsaved, a note typed: File > `Quit Xschem`, and the main window's close button's road: xschem does not end (the Quit's last two commands are held back and counted for these rows) |
| K3-2265 (turned) | the main window's close button's road with the tab edited says the Quit's line (`close the window again`) |
| K4-2265 | `close_schematic_window button` (issue 2050's road) is as it was |
| P1, P2-2265 | the viewer `Properties (read-only)`: the Quit with the edit in another tab; Ctrl-w on a sheet edited and then made read-only |
| O1, O2, O3-2265 | File > `Open`, File > `Clear Schematic`, the way up from an edited block |
| V1-2265, V1-2263, M3-2266 | the form's own line: drawn, inside the form, on the screen (the eye's place) |
| W2-2265 | separate windows, File > `Quit Xschem` picked in the first window's menu |
| M1, M2-2266 | `mult` emptied; `mult` and `ns` emptied in one press |

Not written: a row for the hand's click with something typed (the form's own box `Apply
your changes ... before switching?`, part 2's ground: the second reader drove it); a row
for a typed line of two commands (R6 is not built, and a row would pin the Limit).

### Runs after the repair (every start behind the guard; logs `logs/f1_*`, verdict lines `f1_gui.out`, `f1_logdir.out`, `f1_nogui.out`)

**Every verdict PASS; no FAIL, no TIMEOUT; no wait at the guard.**

| suite | display | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_other_form_door_says_2263` | 13 | 14 | 1 |
| `test_edit_prop_scope_asks_door_2264` | 9 | 9 | 1 |
| `test_close_quit_say_form_up_2265` | 27 | 29 | 1 |
| `test_empty_count_all_selected_says_2266` | 13 | 14 | 1 |
| `test_second_door_form_up_2166` | 33 | 33 | 1 |

(The four and issue 2166's were run once more on the display arm after the last change
of a comment in `src/property_form.tcl`: the same figures, `logs/f2_gui_*`.)

The family, from the second reader's grep of the changed procs over `tests/`
(`/home/analog/gbs15/R14/Fv/family_grep.txt`), and the fences:

- **display arm, 40 suites, 40 PASS** (21:31:57 to 21:37:21): the five above and
  `test_all_selected_says_2226` 10, `test_block_tab_closes_without_a_word_2077` 21,
  `test_close_button_quits_1997` 15, `test_close_button_tab_asks_2050` 12,
  `test_close_entries_follow_ctrl_w_2107` 16, `test_close_other_window_1720` 137,
  `test_count_correction_said_2154` 30, `test_count_word_own_count_2201` 10,
  `test_ctrl_w_asks_while_bench_runs_2200` 21, `test_device_limits` 43,
  `test_editprop_preserve`, `test_field_area_follows_screen_2203` 7,
  `test_form_after_prev_next_2202` 12, `test_form_frame_in_view_2155` 17,
  `test_form_stays_other_tab_2165` 37, `test_given_up_doors_leave_comment_2192` 5,
  `test_key_mark_own_window_2078` 36, `test_limits_line_in_form_2167` 36,
  `test_log_lines_replay_as_the_session_went_2232` 8,
  `test_more_sentences_in_status_line_1988`, `test_move_given_up_at_quit_and_way_up_2113`
  231, `test_new_tab_door_writes_its_line_2171` 8, `test_prop_form_name_scope_1789`,
  `test_prop_form_readonly` 7, `test_quit_asks_again_1998` 34, `test_quit_asks_first_1978`
  38, `test_quit_names_the_tab_2104` 13, `test_quit_second_press_2051` 17,
  `test_replayed_form_line_finds_by_name_2228` 54,
  `test_replayed_form_line_keeps_cell_2168` 31, `test_replayed_quit_line_asks_2169` 32,
  `test_session_ending_in_replay_writes_line_2233` 11, `test_shape_setprop_log`,
  `test_tab_close_under_quit_form_2105` 16, `test_pins_size_keys_2284` 126.
- **`--logdir`, 21 suites, 21 PASS** (21:42:39 to 21:46:30): the five above and 2201 11,
  2226 21, 2228 58, 2200 23, 2165 37, 2051 17, 2105 17, 2233 12, 2171 44, 2050 12, 2192
  32, 2232 62, 2169 32, 2168 33, 1997 15, 2167 38.
- **`--nogui`, 20 suites, 20 PASS** (21:46:30 to 21:49:40): the five above (1 each) and
  the fences `test_selflog_grep_guard` 392, `test_issue_stamp` 102, `test_home_isolation`
  123, `test_startup_quiz` 749, `test_registered_banner_1626` 10,
  `test_suite_watchdog_1403` 40, `test_no_untitled_litter` 28,
  `test_ase_saved_results_1705` 85, `test_ase_simchoice_1395` 31,
  `test_fluid_capture_1817`; `test_quit_without_display_2106` 13,
  `test_exit_without_display_keeps_autosave_2173` 13, 2201 7, 2228 43,
  `test_device_limits` 31.
- **`skip:` lines**: display arm `L1-2263`, `L1-2265` (with L2), `T2266-L1` (the session
  log is off there; they run on `--logdir`); `--logdir`: `S2200-N2`, `R2232-U4`;
  `--nogui`: every row of the four suites but their one N or Z row (no display: no form).
- **The regression's own start line** for the four registered suites (my copy of the
  second reader's `banner.sh`; raw output `/home/analog/gbs15/R14/F/bannerd/banner/`):
  without a display (`--nogui --pipe -q --nolog`) and on a display with `--logdir`: 8 of
  8: exit 0, one whole line `OVERALL: ok (<n> checks)`, `RESULT:` the last line, no death
  marker.
- `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14f`: `hcases` 535, `dcases`
  515, both end on `test_no_untitled_litter`, no duplicate, the bank complete (552
  questions). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- On the code before (the binary of `/home/analog/g14wb`), display arm, the rows of the
  last state: 2263 `9 FAILED (4 passed)`, 2265 `20 FAILED (7 passed)`, 2266 `8 FAILED (5
  passed)` (`logs/rb_gui_*`).

### The look card and the rehearsal (ruling R1: each sentence in view without raising the Command window)

`/home/analog/gbs15/R14/F/F1_look.md`, 13 steps, typed once as written at 1366x768 and once
at 1920x1080 in a copy of the user's settings (`look/up.sh`, `look/look.tcl`; real pointer
and keys through XTEST on a private Xvfb, the second reader's helper copied into my folder;
records `look/out/l3.txt`, `l4.txt`; pictures `look/shots/l3_step*.png`). At both sizes:

| after | the form's own line | status line | Command window's last line |
|---|---|---|---|
| Ctrl-w, nothing unsaved, a name typed | IN VIEW (root y 279): ``Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Close)`` | root y 1099: under the edge | under the main window |
| File > `Quit Xschem`, the same state | IN VIEW: ``... (Quit)`` | under the edge | under the main window |
| the main window's close button | IN VIEW: the same | under the edge | under the main window |
| Ctrl-w, the sheet edited | IN VIEW: ``Close the form `Edit Properties` first: nothing was closed (Close)`` | under the edge | under the main window |
| File > `Open`, the sheet edited | IN VIEW: ``Close the form `Edit Properties` first: a question could not be asked, nothing was done`` | under the edge | under the main window |
| `q` on a wire | IN VIEW: `Close the form that is open first` | under the edge | under the main window |
| `Apply` with `mult` emptied under `All Selected` (`look/out/c1.txt`, `c2.txt`, a copy of the block) | IN VIEW (root y 642 of 768, y 954 of 1080): ``mult taken off 3 devices: ...`` | under the edge | under the main window |

The first two starts of the rehearsal were faults of the card and the probe, both run
again: the first draft clicked the source `V1`, which is at root y 794 of 768 at the start
view (the click fell on a pin; `q` gave the pin's viewer); and one start stood at the
probe's 75 s deadman after the Tip of the day was closed by its corner (the probe now
presses its `Close`). The first part's finding F1 below said "the Command window is on the
screen and has every sentence": it is mapped there and lies under the main window, as the
second reader measured; that finding is corrected below.

### What changed that nobody asked for, in the repair pass

1. The form has ONE line: a sentence of this item replaces a sentence that stood there
   (a count the limits corrected, issue 2167; issue 2226's sentence after an `Apply`), and
   stays until the form says something else or closes.
2. After an `OK` that issue 2226 keeps up, the form's line shows issue 2226's short
   sentence AND issue 2266's (it showed the first alone).
3. `ask_save` speaks at EVERY door that asks through it while a property form is in its
   place (the three driven, any other caller: read, not driven), with one generic
   sentence that quotes the question's first line.
4. The second tip of `Closing a tab` and the tip of issue 2226 had proofs that quoted lines
   this pass changed: the first is re-pointed (`[form_holds_question quit $door]`), and
   issue 2226's own line in `slickprop::ok` is kept word for word so that its proof holds.
5. The tips: `form-typed-not-lost-at-close` is new (topic `Closing a tab`, now 4);
   `propform-empty-count-says` and `other-form-door-says-line` say the new places.

### Not done in the repair pass

- R6 (above). The Quit with nothing unsaved and NOTHING typed is not a row (it ends xschem).
- The forms that wait and hold typed text at the menu's Quit with nothing unsaved (issue
  2265, Open 3): not built, the ruling names `slickprop::is_dirty`.
- The Before binary was not run on `--logdir` and `--nogui` for the new rows (display arm
  only). `test_level_file_of_another_session_1999` was not run again (it leaves 50
  emergency folders in `/tmp` per run and reads nothing this pass changed).
- The whole regression. The look card's step 13.

## Cards

The four cards of the item, each answered by its recommendation under the user's words of 10
December 2026 ("just go with your recommendation for all"):

| card | verdict | where |
|---|---|---|
| W14 `older-with-the-instances-form-up-q-or-properties-edit-...` -> `say` | **built**; since the repair pass also in the form's own line | issue 2263 |
| W16 `older-a-typed-xschem-edit-prop-selected-...` -> `build` | **built** (driven first: the typed command DID change `Apply to`) | issue 2264 |
| W17 `older-with-a-property-form-up-ctrl-w-...` -> `build` | **built: the LINE**, at Ctrl-w, File > `Quit Xschem` with its key, the main window's close button where it ends xschem; the read-only viewers; a form that holds a change on a sheet with nothing unsaved; the other doors of `ask_save` | issue 2265 |
| O7 `edit-properties-an-empty-word-as-the-count-...` -> `say` | **built: the sentence only** (ruling 4), for every field left empty (ruling R4) | issue 2266 |

**The choices made for the user while building** (each: what was asked; what was chosen; the
other options; how to undo). K1 to K10 are the first part's D1 to D10 as they stand after
the repair pass; K11 to K18 are the repair pass's.

- **K1 (issue 2263).** Asked: the line for a text, a wire or a shape under the instance's
  form. Chosen: also with nothing selected (the sheet's own property). Other: `leave` that
  door silent. Undo: one test on an empty selection in `edit_property_refused()`
  (`src/editprop.c`), row D5 turned.
- **K2 (issue 2265).** Asked: "ask as ever, or say one line that names the form". Chosen:
  the line. Other: the question raised over the form (it would save or drop the sheet
  without the form's typed text). Undo: none short; the other way is another build.
- **K3 (issue 2265; ruled R2).** Asked: which forms are "a property form". Chosen: the
  instance's form, a text's, a wire's, a shape's and a placed pin's, `Text input`, and the
  two read-only viewers. Other: every window in the question's place, whatever its title
  (issue 2265, Open 2). Undo: the list of titles in `property_form_up`.
- **K4 (issue 2265).** Asked: nothing (found). Chosen: a typed `close_schematic_window`
  refused by the line is a comment in the session log (it was a live line that a replay ran
  as a close). Other: leave the live line. Undo: the two `door_press_declined
  close_schematic_window` calls in `close_schematic_window`, row L2 turned. Its Limit: K15.
- **K5 (issue 2266).** Asked: the sentence under `All Selected`. Chosen: also under `All
  (same symbol)`, with that setting's name. Other: `All Selected` alone. Undo: the word
  `all` out of the test in `slickprop::do_apply`, row F8 turned.
- **K6 (issue 2266; ruled R4).** Asked: "the count field". Chosen: every field left empty;
  the number is the devices that had one of those attributes and lost it, the shown one
  included; said only when a device other than the shown one has it. Other: the count
  attributes of the limits alone (the first part's build); the count of devices written.
  Undo: the two procs `slickprop::count_emptied*`.
- **K7 (issue 2266; ruled R1).** Asked: where the sentence is said. Chosen: at `OK` and at
  `Apply`; Command window and status line; at `Apply` also the form's own line; at `OK`
  the form closes as before. Other: the form stays up at such an `OK` (issue 2266, Open
  2); the Command window raised. Undo: `slickprop::press_line` and its two calls.
- **K8 (issue 2264).** Asked: nothing (found). Chosen: a refused `xschem edit_prop <scope>`
  answers nothing and raises nothing, as the door does. Other: a Tcl error for a script to
  catch. Undo: the one line in the branch `edit_prop` (`src/scheduler.c`).
- **K9 (all four): THE WORDS, each as the product says it** (long form in the Command
  window; short form in the status line and, under the instance's form, in the form's own
  line). The cards ask for "one line that names the form" and "one sentence".
  - Issue 2263, 2264: issue 2166's own line, unchanged: `Close the form that is open first`.
  - Issue 2265, a question to ask: ``Close: nothing was closed, because the question about
    the unsaved changes cannot be asked while the form `Edit Properties` is open. Close
    that form first, then press Ctrl-w again.`` / ``Close the form `Edit Properties`
    first: nothing was closed (Close)``. At the Quit `Quit:` ... `then quit again.` /
    `(Quit)`; at the main window's close button `Quit:` ... `then close the window again.`
  - Issue 2265, NEW (R3), nothing unsaved and the form holds a change: ``Close: nothing was
    closed, because the form `Edit Properties` holds a change that was not applied. Press
    OK or Cancel in that form first, then press Ctrl-w again.`` / ``Press OK or Cancel in
    the form `Edit Properties` first: nothing was closed (Close)`` (the same three endings
    and `(Quit)`).
  - Issue 2265, NEW (R5), another door's question: ``The question `save file?` cannot be
    asked while the form `Edit Properties` is open, so nothing was done. Close that form
    first, then do it again.`` / ``Close the form `Edit Properties` first: a question could
    not be asked, nothing was done`` (the quoted words are the question's own first line).
  - Issue 2266, one field: ``Edit properties: mult was left empty with `Apply to` on `All
    Selected`, so mult was taken off 3 devices (R1, R2, R3). Undo (u) puts it back.`` /
    ``mult taken off 3 devices: the field was empty and `Apply to` is on `All Selected` (u
    undoes it)``.
  - Issue 2266, NEW (R4), several fields: ``Edit properties: mult and ns were left empty
    with `Apply to` on `All Selected`, so they were taken off 3 devices (RA, RB, RC). Undo
    (u) puts them back.`` / ``mult and ns taken off 3 devices: the fields were empty and
    `Apply to` is on `All Selected` (u undoes it)`` (three fields: `a, b and c`; more: `a,
    b, c and 2 more`).
  Other: any other wording. Undo: the strings in `form_holds_question`,
  `form_holds_ask_say`, `slickprop::count_emptied_say` and the suites' `SAY*` / `SW*` procs.
- **K10 (issues 2226 and 2266).** Asked: nothing (found). Chosen: when one press says both
  sentences the status line ends on issue 2266's; the form, which issue 2226 keeps up,
  shows both in its line. Other: issue 2226's last. Undo: the order of the two calls in
  `slickprop::do_apply`.
- **K11 (R3).** Asked: "Ctrl-w ... close NOTHING" while the form holds something typed.
  Chosen: at Ctrl-w only when the form is of the window the key would close; a tab beside
  it with nothing unsaved closes as before (nothing typed is lost; row C6). Other: every
  Ctrl-w refused while any form holds a change. Undo: the argument of
  `slickprop::holds_typed` in `form_holds_question` (0 instead of the test of `close`).
- **K12 (R3).** Asked: "a property form HOLDS SOMETHING TYPED (`slickprop::is_dirty`)".
  Chosen: the instance's form `Edit Properties`, by that proc; not its read-only viewer
  (nothing can be written there); not the forms that wait (`Enter text`, `Edit <kind>
  properties`, `Text input`), which cannot tell (issue 2265, Open 3). Other: refuse the
  menu's Quit under every waiting property form. Undo: `slickprop::holds_typed`.
- **K13 (R5).** Asked: one rule in `ask_save`. Chosen: built there (item G's proc: one
  changed line), with ONE road left silent by its name in the call stack,
  `close_schematic_window button` (issue 2050's road, which the pass was told not to
  touch). Other: speak there too. Undo: the first test of `ask_save`; the `for` line in
  `form_holds_ask_say` for the exemption alone.
- **K14 (R7 F7).** Asked: the line cleared from the status line when the form closes.
  Chosen: built for issue 2265's sentences; NOT for `Close the form that is open first`,
  whose standing after the form closed is issue 2166's Open 4 (`leave` recommended, and
  taken under the user's words). Other: clear that line too (it decides issue 2166's Open
  4 as `clear`). Undo: the `bind` line in `form_line_say`.
- **K15 (R6).** Asked: the typed line taken apart at the door if about 15 lines. Chosen:
  NOT built (above): a Limit, issue 2265 Open 4, and the join's line. Other: build it in
  `door_press_declined` with the replay door's item.
- **K16 (R1).** Asked: the sentence in the form's own line. Chosen: the form has one line
  and the newest sentence stands in it, in place of one that stood there. WHAT THE USER
  THEN NO LONGER SEES (the closing read's F4, measured by its probe `count3.tcl`, variant
  M): after the `OK` that issue 2226 keeps up, the form's line holds that issue's
  instruction (show one of the unwritten devices with Prev or Next and apply there); one
  refused Ctrl-w then puts this issue's line in the form's line AND in the status line,
  and issue 2226's instruction is left in the Command window alone. The same holds for a
  correction's line of issue 2167. Other: both, one under the other. Undo: none short
  (`slickprop::limits_line` holds one text).
- **K17 (R2).** Asked: "any property form in the question's place, the read-only ones
  too". Chosen: `Pin (read-only)` is told by title like the others and has no line of its
  own; `Pin properties (read-only)`, the viewer of a device's pin, is a window of its own
  and not in the question's place: not told. Other: none needed. Undo: the word `{Pin
  (read-only)}` in the list of titles in `property_form_up`.
- **K18 (R3).** Asked: the main window's close button. Chosen: where it ends xschem
  (`quit_xschem {} close`). Where it closes the tab in front (another tab is open) it
  takes issue 2050's road and is left as it was, also with a form that holds a change.
  Other: the `typed` rule there too (it touches the road beside issue 2050's open ruling).
  Undo: the argument `$door` of the one line in `quit_xschem` back to the test `$door eq
  {}` (the main window's close button then ends xschem under the form as before).
- **K19 (L1, the last pass).** Asked: R3's rule for the form `Edit Pin` if about 12 lines.
  Chosen: built (seven lines of product code): "holds something typed" is what that form's
  own Apply would write, a name that differs and is not empty, or another direction (a
  name left EMPTY is not written by Apply and does not hold the door). Other: any
  difference in the field. Undo: the one line of `schpin::holds_typed` in
  `form_holds_question`.
- **K20 (L3, the last pass).** Asked: this issue's standing line taken down when its door
  goes through. Chosen: the two lines that say `nothing was closed`, at the answer 0 of
  the door's own question (Ctrl-w's second asking; the Quit's one); the line of ruling R5
  (`a question could not be asked, nothing was done`) stays: it speaks of another door.
  Other: every line of this issue. Undo: the call of `form_line_gone` in
  `form_holds_question`.

## What is built

(The first part, as it was handed back at 20:25 on 13 December. Where the repair pass
changed a rule, a list or a row count, the section `## Repair pass (part 1)` above holds:
the forms told, the fields that say the sentence, the main window's close button, the
places of each sentence, and the suites' figures.)

**2263.** `edit_property_refused()` asks `form_up_say edit` as before and then, for the door
`edit` only, reads the selection: one pin of a device (its viewer is a window of its own) and
any selection with a device in it are let through; everything else asks `form_up_say edit 1`,
which says the line also when the form that is up is the instance's. Today, measured: the
form of a text was asked for and FAILED (the row's record `{1 1}`: one asking, one failure),
the form of a wire, a rectangle and the sheet's own property was asked for and returned
(`{1 0}`); nothing was said.

**2264.** The branch `edit_prop` calls `edit_property_refused(0)` after it has checked the
word and before it sets the setting; refused, it answers nothing. `edit_property(0)` then
asks the same question a second time when the door is open (it answers 0 and says nothing).
Today, measured (the card said "not driven"): under a text's and a wire's form `current`
became `selected` / `all`, and the next form of two devices came up on `All Selected` / `All
(same symbol)`.

**2265.** `form_holds_question close|quit`: 1 when `property_form_up` names a form (by the
title of `.dialog`: `Edit Properties`, `Enter text`, `Edit * properties`, `Edit Pin`, `Text
input`) AND the door has a question that cannot come (the door's own reading: this window's
`hierarchy_unsaved_sheets` less the carried ones; at a Quit also `xschem get
unsaved_elsewhere` of the other windows). It says the sentence (Command window, tag `error`;
status line through `xschem::field_say`) and the door returns after `door_press_declined`.
WHICH OF THE CARD'S TWO WAYS, and why: the line. "Ask as ever" needs `ask_save` to make its
window beside a form (it is item G's proc), and a question over a form that holds unwritten
text saves or drops the sheet without that text and closes the form's tab; the line loses
nothing and is 2 lines at the doors. Today, measured: `ask_save` was called, returned at
once, the door read a Cancel; with the edit in another tab the Quit brought that tab in front
and back.

**2266.** `slickprop::count_emptied` (before the write, under `All Selected` and `All (same
symbol)`): for each token of a `count` rule that the shown device had and the edit leaves
empty, the names of the devices of the engine's own target list (`xschem highlight_scope
<scope> <id>`) that have the token; nothing unless a device OTHER than the shown one has it.
`slickprop::count_emptied_say` after a write (`did == 1`). What is written is untouched: the
call of `xschem apply_properties` and its arguments are as they were (row Z1 on both arms,
rows F3 to F6).

### Rows, and how each was seen red

The four suites were run on the unrepaired code twice: first in this copy before any change
(`/home/analog/gbs15/R14/F/red_226[3-6]_gui.log`), and at the end, with every row of the last
state, against the binary of `/home/analog/g14wb` (`XSCHEM=/home/analog/g14wb/src/xschem
tests/headless/run_suites.sh ...`, logs `/home/analog/gbs15/R14/F/logs/before_*`; that tree's
`git status` is empty before and after).

| suite | red on the code before | green there (they pin what did not change) |
|---|---|---|
| `test_other_form_door_says_2263` | D1 to D8; L1 (`--logdir`: 1 live `xschem edit_prop`, 0 comments); N2263-0 (`--nogui`) | K1 to K3, U1 |
| `test_edit_prop_scope_asks_door_2264` | S1 to S5, T1 | K1 to K3, N2264-0 |
| `test_close_quit_say_form_up_2265` | C1, C4, Q1 to Q4, T1, W1; L2 (`--logdir`: 1 live `close_schematic_window`); N2265-0 | C2, C3, Q5, K1 to K3, L1 |
| `test_empty_count_all_selected_says_2266` | F1, F2, F7, F8, F9 | Z1, F3 to F6, L1 |

Rows N2263-0 and N2265-0 are red on the code before only because the question they ask is
not there (`wrong # args`, `invalid command name`): they pin what the new procs answer
without a display, not a defect of before.

Row I4 of `test_second_door_form_up_2166` pinned the old silence; it is turned in the same
change (the line, and the Command window's record), with its reason beside it.

Counts on the code before, with the rows of the last state, display arm: 2263 `8 FAILED (4
passed)`, 2264 `6 FAILED (3 passed)`, 2265 `8 FAILED (6 passed)`, 2266 `5 FAILED (5 passed)`.

### The three arms, the last pass

One pass over 31 suites on each arm, 19:49:46 to 20:07:10 (verdict lines in
`/home/analog/gbs15/R14/F/fin.out`, whole logs in `logs/fin_<arm>_<suite>.log`). After it
rows F9 (2266), D8 (2263) and W1 (2265) were added, so those three suites were run again
on the three arms (`logs/g5_*`, `logs/g7_*`, `logs/g9_*`) and their figures below are of
those runs; the fences that read the tree's text were run again last of all (`logs/g10_*`). **Every verdict is PASS;
no FAIL, no TIMEOUT**; two suites that need Tk skip themselves on `--nogui`.

| suite | display | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_other_form_door_says_2263` (new) | 12 | 13 | 1 |
| `test_edit_prop_scope_asks_door_2264` (new) | 9 | 9 | 1 |
| `test_close_quit_say_form_up_2265` (new) | 14 | 16 | 1 |
| `test_empty_count_all_selected_says_2266` (new) | 10 | 11 | 1 |
| `test_second_door_form_up_2166` (row I4 turned) | 33 | 33 | 1 |
| `test_count_word_own_count_2201` | 10 | 11 | 7 |
| `test_all_selected_says_2226` | 10 | 21 | 1 |
| `test_replayed_form_line_finds_by_name_2228` | 54 | 58 | 43 |
| `test_ctrl_w_asks_while_bench_runs_2200` | 21 | 23 | 2 |
| `test_quit_asks_first_1978` | 38 | 38 | 23 |
| `test_form_stays_other_tab_2165` | 37 | 37 | 0 |
| `test_quit_second_press_2051` | 17 | 17 | 0 |
| `test_tab_close_under_quit_form_2105` | 16 | 17 | 0 |
| `test_session_ending_in_replay_writes_line_2233` | 11 | 12 | 2 |
| `test_new_tab_door_writes_its_line_2171` | 8 | 44 | 8 |
| `test_close_button_tab_asks_2050` | 12 | 12 | 0 |
| `test_level_file_of_another_session_1999` | 89 | 89 | 58 |
| `test_selflog_grep_guard` | 392 | 396 | 392 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_startup_quiz` | 833 | 833 | 748 |
| `test_ase_saved_results_1705` | 98 | 98 | 85 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_ase_simchoice_1395` | 31 | 31 | 31 |
| `test_fluid_capture_1817` | PASS | PASS | PASS |
| `test_suite_watchdog_1403` | 40 | 40 | 40 |
| `test_no_untitled_litter` | 29 | 29 | 28 |
| `test_op_annot` | 493 | 494 | 486 |
| `test_shape_setprop_log` | PASS | PASS | SELF-SKIP (no Tk) |
| `test_editprop_preserve` | PASS | PASS | SELF-SKIP (needs Tk) |
| `test_arm_need_2239` | 21 | 21 | 16 |

The `skip:` lines (a skip is a row that did NOT run on that arm):

- the four new suites, display arm: `L1-2263`, `L1-2265` (and L2), `T2266-L1`: "the session
  log is off on this arm (run with --logdir)"; they run on `--logdir`. On `--nogui` every
  row but the one N or Z row of each suite: "no display: no form comes up".
- `--logdir`, the whole leg: two lines, `S2200-N2` (the door of the key with no display)
  and `G1` of `test_no_untitled_litter` (not started by `tests/run_regression.tcl`).
- display arm, the other suites: the rows L of 2201, 2226, 2228, 2200, 2105, 2233 and 2171
  (they need the session log), `S2200-N2`, `G1`, `W23` of `test_op_annot`.
- The whole regression was not run (the brief leaves it to the driver).

### One key further on (points 110, 111)

- 2263, row D8 (added after the last pass): a line, an arc and a polygon, each selected
  alone (the count of what is selected is read at the door), by `q`: the line; red before.
- 2263, row U1: after the refused door for the text ALPHA the Delete key takes ALPHA alone
  (the texts read by content), `u` brings it back, the form's `OK` writes the typed note into
  x1 and not into x2.
- 2264: after each refused command the next form of two devices is opened by `q` and its
  `Apply to` box is read (`Only Current`).
- 2265, rows C2 and Q5: the cure followed in the state the refusal left (`Cancel` in the
  form, the door again): the question comes; `No` closes the tab, `Cancel` closes nothing;
  the two files are compared with what was written (unchanged in every row).
- 2266, row F1: the key `u` on the sheet gives all five counts back, the redo takes them off
  again, `u` again.
- The session log given again in a FRESH xschem was not driven: the lines this item writes
  are comments (`# declined: ...`), and the one live line of issue 2266's road (`xschem
  apply_properties ...`) is given again in the same process (row L1), as issue 2201's suite
  does.

### The typed second door (point 112)

Row T1-2265: Ctrl-w refused with its line, then `quit_xschem` entered in the Command window:
refused with the Quit's line, nothing closed, no question tried. Row T1-2264: the command
entered twice in the Command window while the text's form waits: refused twice.

### The rehearsal in the user's form (`/home/analog/gbs15/R14/F/reh/`: `start.sh`, `reh.tcl`, `a768.txt`, `b768.txt`, `a1080.txt`)

The start line's own exec (`--script sky130A/cadence_style_rc`, `--norecent`, `--logdir` in my
folder), HOME a copy of the settings copy `/home/analog/gbs15/R10/A/home0`, a COPY of the
bandgap bench and block in my folder, private Xvfb with openbox, 1366x768 (twice) and
1920x1080. What it showed:

- 2263: a hand's click on a wire's middle, `q`: the line, in the Command window (its last
  line) and in the status line. A click on a text, Properties > `Edit`: the same. The cure
  (`Cancel`, then `q`): `Enter text` comes. The FIRST run clicked 10 units from a device's
  pin: with the user's pin selection that selects the PIN, and `q` then opens the pin's
  viewer (no line is due; the issue's Limits say it).
- 2264: `Enter text` waits, `xschem edit_prop selected` entered in the Command window:
  `Apply to` `current -> current`, the line said; the next form of V1 and V3 shows `Only
  Current`.
- 2265: an edit, the form of V1 with `0.5` typed, Ctrl-w (the user's keys close with it
  too): the sentence, the form and `0.5` stay; File > `Quit Xschem`: the Quit's sentence,
  xschem lives. The cure: `Cancel`, Ctrl-w: the box `Ask Save` (`Schematic "tb_bandgap.sch"
  has unsaved changes.`), its three buttons on the screen at both sizes; `Cancel` there.
- 2266: R1, R2, R3 of the block copy given 2, 3, 7 in memory, `All Selected`, `ns` emptied,
  Return: the form closes, the Command window's last line is the whole sentence (`... taken
  off 3 devices (R1, R2, R3) ...`); `u` on the sheet: 2, 3, 7.
- **Where the sentences stand in that layout**: the status line is NOT on the screen at
  either size (the saved main window is 1307x1040; item T's rehearsal measured the same:
  issue 2154, Open 1); the Command window is mapped and on the screen, and has every
  sentence. After a menu's refused press the pane's last line is the session log's comment
  (`# declined: ...`) and the sentence is the line above it.

### States beside, and what each did

- Another tab in front (the form belongs to the first tab): rows D7-2263 and C4-2265: the
  line is said in the window in front, nothing closes, the form keeps what was typed.
- The edit in the other tab at a Quit (row Q3): the line; that tab is no longer brought in
  front.
- A form that waits (`Enter text`) at File > `Quit Xschem` (row Q4): the line names it.
- No display (rows N of each suite): no form, no sentence, the commands answer as before.
- The session log on (`--logdir`): rows L; the suites' records of the Command window leave
  the log's own echo out (the first cut of suite 2265 did not, and was red on that arm only).
- Separate windows instead of tabs (row W1-2265, added after the last pass): the form of the
  first window up, a second window made and edited, Ctrl-w in it: the same line there,
  nothing closes; red before (the question was tried and nothing was said).
- The Command window closed: most rows run with it closed and read the status line; rows T
  open it.
- NOT driven: the Quit, and issue 2263's door, with separate windows; a block one level
  down (the line counts the sheets with the door's own procs, `hierarchy_unsaved_sheets`
  and `hierarchy_level_carried`); a read-only sheet (`slickprop::do_apply` returns before
  this item's lines there); an ASE-L session with unsaved changes at the Quit; a campaign
  or a run under way (their boxes come first, as before).

### What changed that nobody asked for

1. With NOTHING selected under the instance's form, `q` says the line too (the sheet's own
   property; same cause, same silence; row D5). D1 below.
2. `All (same symbol)` says issue 2266's sentence too (row F8). D5.
3. Ctrl-q, the key of File > `Quit Xschem`, says the Quit's line (row Q2): it is the same
   proc with the same `door`.
4. `close_schematic_window` entered in the Command window and refused by the line is a
   comment in the session log, where it was a live line (row L2). D4.
5. At a Quit with the edit in another tab that tab is not brought in front any more (it
   follows from asking nothing).
6. When ONE press both leaves a device of another cell unwritten (issue 2226) and takes a
   count off other devices, the status line now ends on this item's sentence, where it had
   issue 2226's short one; the form's own line keeps issue 2226's, and the Command window
   has both, each once (row F9, red before).
7. The proof of the tip `text-form-second-door` (issue 2166) quoted the C line that moved
   into `edit_property_refused()`; the proof now quotes the line as it stands there.

### Papers

- Issues `2263-...`, `2264-...`, `2265-...`, `2266-...` (new, stamped `tree=fb0fa086e`, an
  ancestor of the user's `fluid-editing`: checked with `merge-base --is-ancestor`); issue
  2166: its Limits and its Open 1 and 3 say what was built, its stamp reads `open=2`.
  `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.
- Tips (four, all `myth`, answer false): `other-form-door-says-line` and
  `edit-prop-scope-asks-door-first` under the NEW topic `Property form doors` (`Property
  form` has the six a topic may have); `close-quit-say-form-up` under `Closing a tab` (now
  3); `propform-empty-count-says` under `Apply to` (now 3). `info complete` of the bank: 1.
- Registration: the four suites in `hcases` and in `dcases`, each on a line of its own
  before `test_no_untitled_litter`. No suite edits an untitled sheet (named sheets in the
  suite's scratch folder; row D7-2263 opens an empty tab and only presses `q` there; `set
  ::autosave_backup 0` at each head).

## What the driver must decide

After the last pass: K19 (what "typed" means in the pin's form) and K20 (which standing
lines are taken down) are new, and the sentence about the same file in two tabs is out of
issue 2265 (not driven). After the repair pass: the choices K9 (the words of every sentence, verbatim there), K11,
K12, K13, K14, K16 and K18 are new and each names its other option; K3, K6 and K7 are the
first part's D3, D6 and D7 as the rulings R2, R4 and R1 changed them; K1, K2, K4, K5, K8
and K10 stand as built. All are under `## Cards`.

## Decisions that are the user's

Not built: each is a choice the cards and the driver's rulings leave open.

- **U2 (issue 2265, Open 1).** The tab menu's `Close tab`, File > `Close schematic` and
  the main window's close button where it closes the tab in front: they stand beside the
  open ruling of issue 2050. Left as they are (row K4). (This entry named "the close
  button of a tab" before the last pass; a tab has none. Only the product's description
  is corrected; the question itself is as the user kept it.)
- **U5 (issue 2266, Open 1).** Whether an emptied field is written at all: the driver's
  ruling 4 is the sentence only; the choice stays the user's.
- **U6 (issue 2265, Open 2).** The forms that are no property form (`Search`, `Add labels
  to instances`, `Input number`) in the question's place. Options: `name` every window
  there | `leave` (built).
- **U7 (issue 2265, Open 3).** Typed text in a form that waits, at the menu's Quit with
  nothing unsaved. Options: `refuse` the Quit under such a form | `leave` (built).
- **U8 (issue 2265, Open 4).** A typed line of several commands whose first is the refused
  close or Quit is replayed one command short (R6, not built). Options: `live` lines for
  the commands behind a door that returned | `leave`.
- **U9 (issue 2266, Open 2).** At `OK` on a screen where the status line is under the edge
  the sentence is in no place in view. Options: `stay` (the form stays up with it) |
  `raise` the Command window | `leave` (built). Beside issue 2154, Open 1.
- U1, U3 and U4 of the first part are BUILT (rulings R3, R5, R4).

What I searched before building (point 76): `owed.sh show` (read only) has open `rule`
entries 1978, 1997, 2050, 2166, 2201, 2226 and `device_limit_focus_scope` on this road; the
two questions the brief names as kept (`count-corrected-at-loss-of-focus-...`,
`yes-at-apply-before-switching-...`) and issue 2050's open list. Nothing of them is built or
decided: `slickprop::limits_check`, the loss of focus, the box of the switch and the three
doors beside issue 2050 are untouched.

## Findings

### F1 (medium, cured by ruling R1): in the user's layout no sentence was in view

CORRECTED in the repair pass. The first part wrote here "the Command window is on the
screen there and has every sentence". Measured by the second reader without raising the
Command window (the saved main window is 1307x1040): at 1366x768 and at 1920x1080 the
status line is at root y 1099, under the screen's edge, and the Command window, mapped at
659x292, is the lowest window of the stack and lies wholly under the main window; at
2560x1440 the status line is in view (root y 1252) and the Command window is still under
the main window. My first rehearsal read the pane's place after a step that had raised
it. Since the repair pass every sentence said while the instance's form is up also stands
in that form's own line, in view at 1366x768 and 1920x1080 (the table under `## Repair
pass (part 1)`). Still in no place in view on those screens: a sentence said at an `OK`
that closes the form (issue 2266, Open 2), and a line said under a form that waits.

### F2 (medium, fixed here): card W16 was a live defect, not a suspicion

The card said "not driven". Driven on the code before: under a text's and a wire's form the
typed command moved `Apply to` to `selected` / `all`, and the next form of two devices came
up on `All Selected` / `All (same symbol)` (rows S1 to S5 red there).

### F3 (medium, built in the repair pass by ruling R5): the same silence at every other door of `ask_save`

`ask_save` returned at once when a form was up, so File > `Open`, File > `Clear Schematic`
and the way up from an edited block were as silent under a property form as Ctrl-w was.
Since the repair pass `ask_save` says one line there (rows O1 to O3).

### F4 (low): after a refused MENU press the Command window ends with the log's comment

With the session log on, the pane's last line is `# declined: ...` and the sentence is the
line above it (seen in the rehearsal). Both are there; the order is the log's echo.

### F5 (low, as before): near a pin, the user's pin selection picks the pin

A click 10 units from a device's pin selects the PIN in the user's settings; `q` then opens
the pin's viewer under the instance's form, a window of its own, and no line is due (issue
2263, Limits). The first rehearsal ran into it; the probe then clicked the wire's middle.

### F6 (low, for the driver): two of the tree's own suites leave emergency folders in /tmp

`test_quit_asks_first_1978` and `test_level_file_of_another_session_1999` end child
sessions by a signal, and each such end makes a folder `/tmp/xschem_emergencysave_<cell>_*`
(they land in `/tmp` although every start of mine had `TMPDIR` set to my own folder). Run
through `run_suites.sh` nothing sweeps them: the 244 folders (1.7 MB) made between 19:37 and 20:02
fall minute for minute on my eleven runs of those two suites, and none came with any other
run of mine. They are in `/tmp`, outside my three folders; I removed none (the rule).

## Join

Every changed place, file by file (the state after the repair pass).

- **`src/scheduler.c`**, `xschem()`, branch `edit_prop`: the line `if(edit_property_refused(0))
  { Tcl_ResetResult(interp); return TCL_OK; }` stands AFTER the test of the scope word
  (`scope must be current|selected|all`) and BEFORE `tclsetvar("slickprop_apply_scope",
  argv[2]);`. The tip `edit-prop-scope-asks-door-first` pins that order (`P_order`).
- **`src/editprop.c`**: `edit_property_refused()` is new, right above `edit_property()`,
  whose first test is now its call. The C line `"form_up_say view" : x == 1 ? ...` ends
  `return 1;` and stands in the new function; the proof of issue 2166's tip
  `text-form-second-door` quotes it so. **`src/xschem.h`**: one declaration after
  `extern void edit_property(int x);`.
- **`src/xschem.tcl`**:
  - `form_up_say`: the second word `{other 0}`, the test `!$other &&` in its second line,
    and after `xschem::field_say $line` the line `if {$other} { catch
    {slickprop::limits_line $line} }` (the tip `other-form-door-says-line` quotes both).
  - right after it, six procs of this item in one block: `property_form_up`,
    `form_line_down`, `form_line_gone` (the last pass), `form_line_say`,
    `form_holds_question`, `form_holds_ask_say`. `property_form_up`'s list of titles holds
    `{Edit Pin}` (the tip `close-quit-say-form-up` quotes it; row E1 drives it).
  - `schpin::holds_typed` (the last pass): new, right above `schpin::edit_form`; called
    from `form_holds_question` in the line after `slickprop::holds_typed`'s.
  - `close_schematic_window`: TWO lines, one on each side of `if {[close_without_a_word]}
    ...`: before it `[form_holds_question close {} typed]`, after it `[form_holds_question
    close]`; both only at `$door eq {key}`, both followed by `door_press_declined
    close_schematic_window`. The order matters: `close_without_a_word` releases things.
  - `quit_xschem`: ONE line between the line of `run_close_ask $again` and the comment `#
    Issue 1978: ALL THE QUESTIONS FIRST`: `if {$force eq {} && [form_holds_question quit
    $door]} ...` (the tip `close-quit-say-form-up` quotes `[form_holds_question quit
    $door]`).
  - **`ask_save` (item G's proc)**: its first test `if { [winfo exists .dialog] } return`
    is now `if { [winfo exists .dialog] } { catch {form_holds_ask_say $ask} ; return }`.
    Item G's copy changes the body of that proc: the join keeps this one line at its head.
- **`src/property_form.tcl`**:
  - `slickprop::do_apply`: `variable emptysaid {}` beside issue 2226's `variable leftsaid
    {}`; the read `set lost ... [slickprop::count_emptied $oldprop $newprop]` right before
    `set did [xschem apply_properties`; the saying `slickprop::count_emptied_say $lost`
    AFTER the `slickprop::left_out_say` block inside `$did == 1`. A neighbour that changes
    `do_apply` keeps both places and their order (issue 2226's sentence first).
  - after `slickprop::left_out_say`: `slickprop::count_emptied`,
    `slickprop::count_emptied_say`, `slickprop::press_line`, `slickprop::holds_typed`.
  - `slickprop::apply_now`: issue 2226's two lines (`if {![llength $press] && ... leftsaid
    ...} { catch {slickprop::limits_line $::slickprop::leftsaid} }`) are ONE line now: `if
    {![llength $press]} { catch {slickprop::press_line $::slickprop::leftsaid
    $::slickprop::emptysaid} }`.
  - `slickprop::after_apply` (the last pass), its branch `if {[llength $press]}`: the text
    of `devlim::press_say` goes into a variable, issue 2266's `emptysaid` is appended as a
    line of its own, and that is what `slickprop::limits_line` gets. A neighbour that
    changes the corrections' lines keeps the append after them (issue 2167's tip quotes
    `devlim::press_say $press $shown`, which stands).
  - `slickprop::ok`, inside issue 2226's `stay` branch: one line before `after_apply`
    (`set empty ...`) and one after issue 2226's own `catch {slickprop::limits_line $left}`,
    which is kept word for word (issue 2226's tip quotes it).
- **`tests/run_regression.tcl`**: the four suites, each on a line of its own, in `hcases`
  and in `dcases`, before `test_no_untitled_litter`, which stays last
  (`check_lists.tcl`: 535 and 515 entries, no duplicate).
- **`src/startup_quiz_bank.tcl`**: five tips of this item: `other-form-door-says-line`,
  `edit-prop-scope-asks-door-first` (the new topic `Property form doors`),
  `close-quit-say-form-up`, `form-typed-not-lost-at-close` (topic `Closing a tab`, now 4),
  `propform-empty-count-says` (topic `Apply to`, 3). One proof of an older tip re-pointed:
  `text-form-second-door` (issue 2166). The last pass added one proof clause to
  `close-quit-say-form-up` (`{Edit Pin}` in `property_form_up`) and one to
  `form-typed-not-lost-at-close` (`schpin::holds_typed` in `form_holds_question`); no
  tip's words changed.
- **`tests/headless/test_second_door_form_up_2166.tcl`**: row I4 turned (it pinned the
  silence issue 2263 cured).
- **With item C** (the door lines and the replay): this item CALLS `door_press_declined`
  at three places (two in `close_schematic_window`, one in `quit_xschem`, which had it)
  and changes none of C's procs. **The replay door's second part**: a typed line of
  several commands whose first is a door that this item refuses
  (`close_schematic_window ; xschem wire ...`, and the same with `quit_xschem`, older) is
  written as the door's comment and nothing from the door onward
  (`door_press_declined`'s branch for such a line): the replay is one command short. The
  commands behind a door that RETURNED should be live lines of their own; the second
  reader's probe is `/home/analog/gbs15/R14/Fv/sess.tcl` with `replay.tcl`. Not built here
  (ruling R6's stop rule; issue 2265, Open 4).
- **With item G**: `ask_save`, above; `alert_`, `tclcmd`, `tclcmd_ok_button`, `ciw_exec`
  are untouched.
- **Part 2 (issues 2280 and 2281), all in `src/property_form.tcl`** (a neighbour that
  changes one of these procs keeps each place and its order):
  - `slickprop::update_dirty`: ONE line at its head, before the test of `cur(ind,$tok)`.
  - `slickprop::limits_check`, inside `foreach fix $fixes`: the line `set typed {} ; catch
    {set typed [slickprop::field_value $tok]}` stands BEFORE `if {[slickprop::set_field
    $tok $value] && $msg ne {}}` (it reads what the field held), and `catch
    {slickprop::word_note $tok $typed $value [devlim::not_taken ...]}` is the FIRST line
    inside that `if`, before `devlim::say` (the tip `propform-word-count-after-tab` quotes
    `slickprop::word_note $tok $typed $value`). The two older tips' quotes (`set short "In
    the form: $short"`, `slickprop::limits_line $line $about`) stand.
  - right after `slickprop::limits_check`, before issue 2167's comment block: issue 2280's
    comment block and the two procs `slickprop::word_note`, `slickprop::result_typed`.
  - `slickprop::do_apply`: (1) at its head, AFTER `set atyes ...` and BEFORE `set switching
    0` (the mark is read before it is reset): `set scope {} ; catch {set scope
    $::slickprop_apply_scope}` and `if {$atyes && $switching == 2 && $scope eq {selected}}
    { set scope current }`; (2) issue 2226's block opens `if {$scope eq {selected}} {`;
    (3) AFTER `set newprop $::tctx::retval`, BEFORE the `no_change_attrs` line (the box `No
    change properties` wins) and before issue 2266's `count_emptied` read (which gets the
    string that is written): `if {$scope in {selected all} && [llength [array names cur
    word,*]]} { catch {set newprop [slickprop::result_typed]} }`; (4) issue 2266's read, the
    call `xschem apply_properties $scope ...` and the logged line take `$scope`. The proc
    reads `::slickprop_apply_scope` once, at its head. Part 1's two places (issue 2266) are
    kept in their order. One thing follows for part 1: at the `Yes` raised by a change of
    the selection under `All Selected` the write is `current`, so issue 2266's read is not
    asked and its sentence is not said there (one device is written, as under `Only
    Current`); at `OK`, `Apply` and the `Yes` at Prev or Next it is as part 1 built it.
    Read in the code, not driven by a row. `slickprop::holds_typed`, `slickprop::is_dirty`
    and `slickprop::count_emptied` are not changed.
  - `slickprop::maybe_apply_then`: three lines at its head (`variable selmoved`, `set atsel
    ...`, `set selmoved 0`), before `set ::slickprop::unkept {}`; the box's `-message` is
    `[slickprop::switch_question $atsel]` (the repair pass); in the `yes` arm, in this
    order: `set others 0` and `if {$atsel} { catch {set others [slickprop::held_besides]} }`
    (the repair pass: counted BEFORE the write and before `uplevel #0 $action` gives the
    form the new selection), `set ::slickprop::switching [expr {$atsel ? 2 : 1}]`, `set did
    [slickprop::do_apply]`, the line `set id1 ...` outside `if {$lost}`, then `if {$lost} {
    slickprop::unkept_say $nm } elseif {$did == 1} { ... }` whose body says the sentence
    (`if {$others > 0} { slickprop::alone_say $nm $others }`, quoted by the tip) and, where
    the form kept its device with nothing selected, reads `slickprop::kbd_tok`, calls
    `slickprop::after_apply $did {}` and puts the keyboard back into that field.
  - the repair pass's procs: `slickprop::unkept_say` takes ONE argument and has one ending;
    right after it stand `slickprop::held_besides`, `slickprop::alone_say` and
    `slickprop::switch_question` (the tip quotes `$n selected devices (Apply to: All
    Selected) before switching?` in the last); `slickprop::kbd_tok` stands right before the
    comment block of `slickprop::maybe_apply_then`. A neighbour that changes the box's
    words changes `slickprop::switch_question`, not the call; that proc has three `return`
    lines with the box's words and, before the last of them, the line of the last pass for
    ONE written device that is not the shown one (it reads the engine's list `ids`, which
    exists only where the engine was asked).
  - `slickprop::on_selection_changed`: `set ::slickprop::selmoved 1` on the line before its
    `slickprop::maybe_apply_then` (the tip `propform-yes-writes-named` quotes it).
- **`tests/run_regression.tcl`** (part 2): two more lines in `hcases` and in `dcases`, after
  `test_empty_count_all_selected_says_2266` and before `test_no_untitled_litter`.
- **`src/startup_quiz_bank.tcl`** (part 2): two tips right after `propform-empty-count-says`:
  `propform-word-count-after-tab` and `propform-yes-writes-named` (topic `Apply to`, now 5).
  The repair pass rewrote the second tip's `why` inside its budget of 420 characters (one
  sentence each for X1 and X2) and added two proof quotes (five in all); no tip is new.
- **`tests/headless/test_all_selected_says_2226.tcl`** (part 2): rows B3, L3, B5, B6, L4
  turned, B3b new, the helpers `UNW` and `UNWS` out. **Issue files**: 2280 and 2281 new
  (`tree=fb0fa086e`, an ancestor of the user's branch); 2201 and 2226 (`Open 1` answered
  and built, `open=0`); 2166 (one sentence under its Open 2, which stays open).
- **`doc/claude/TEST_LESSONS.md`** (part 2): two bullets at the end of section 3's list,
  and a third in the repair pass (a row that counts the boxes does not read them).
  **`tests/headless/test_count_word_own_count_2201.tcl`** (part 2): one comment line in its
  header (a pointer to issue 2280); no row changed.
- **The repair pass's rows and papers**: `tests/headless/test_yes_writes_named_device_2281.tcl`
  (rows Y3, Y4, Y6, Y9, Y10 turned; Y6k, Y11k, Y12 to Y17 and R2 new; helpers `QS`, `QA`,
  `LEFT`, `ALONE`, `ALONE_CIW`, `asked_types`, `kbd_in`); `test_count_word_after_tab_2280.tcl`
  (row F6 reads the box's words); issue 2281 (the table, the sentence, the box's words, the
  Limits, `open=0`), issue 2280 (two Limits), issue 2226 (one sentence at its point 3). No
  list changed.
- **The open ruling `device_limit_focus_scope`** (the other tree's ledger entry: when the
  check at a loss of focus runs, and what it reads with several devices in `Apply to`):
  neither is changed. A port carries issue 2280 as a note beside that check, not as a
  change of it.

## Gaps I know of

- `doc/claude/TEST_LESSONS.md` was not read whole (3141 lines): its section heads, and the
  bullets of sections 3, 4 and 5 on forms, keys, menus, the status line, stand-ins and
  registration were. No lesson was added to it.
- A line, an arc and a polygon under the instance's form are driven by `q` (row D8), not
  by Properties > `Edit`. `Text input` as the form that holds a Quit's question: told by
  its title, driven by the second reader, not by a row. (The placed pin's form `Edit Pin`
  is driven by rows E1 to E5 since the last pass; before it this line said it was told by
  its title, which was untrue after the repair pass.)
- The replay of the session log in a fresh xschem: not driven by me (the second reader
  did: the comments are skipped; the hole is R6's).
- The hand's click on another object with something typed in the form (the form's own
  box of the switch): no row.
- `ask_save`'s other callers (the ASE-L window's, about a dozen in `src/xschem.tcl`) under
  a property form: they now say the generic sentence; read, not driven beyond the three
  doors of rows O1 to O3.
- The same file in two tabs with a form that holds a change (`close_without_a_word`
  answers 1 while a sheet counts as unsaved): the close goes on as before. Not driven.
- The look card's pictures were taken at 1366x768 only; I looked at one (`l3_step4.png`).

## About my own runs

- Every start went through `ok_to_run.sh` at `nice -n 15 ionice -c 3`, with
  `TMPDIR=/home/analog/t14/f`, `env -u DISPLAY AUDIT_DISPLAY=private`, one process tree at a
  time. No start timed out; no dialog stood unanswered.
- One slip of mine: a wait line used `timeout 15 tail --pid=$$ -f /dev/null` inside a
  counted loop (point 103 forbids `tail --pid`); it was bounded and I ended it with the
  harness's TaskStop. Nothing was killed with `kill`.
- No probe or suite of mine deletes by a computed path (point 117): the rehearsal's
  `start.sh` deletes nothing (its HOME copies stay in my folder), `reh.tcl` deletes
  nothing; the four suites drop only their own scratch folder (`test_scratch_drop`).
- **Waits at the guard**: four, 60 s each (240 s in all); none longer.
- **Time**: started 19:14:06, the last run ended 20:23:17 (by `date`, 13 December 2026):
  69 minutes of the 130, the guard's waits included. I stopped there because part 1 is built and its rows are green; the
  gaps above are named, not hidden.
- **Autosave files** in my tree (`*~.sch`, `*~.sym`, `tests/headless/.scratch` left out): 0
  at the start, 0 at the end. `tests/headless/.scratch` is empty at the end.
- **`/tmp/Xschem.log*`**: the newest was `13 18:00:07` before my first start; at the end it
  is `/tmp/Xschem.log.3`, `13 19:49:04`, whose own first lines name another session's start
  (another tree's binary, started in another folder). No start of mine wrote there: mine
  ran with `--logdir` in my folder or with no log.
- **My TMPDIR** `/home/analog/t14/f` is empty at the end; I removed nothing from it (the
  launchers' throwaway homes took themselves away).
- **`/tmp/xschem_emergencysave_*`: 244 new folders are from my runs** (finding F6). I
  removed none.
- Nothing was refused to me by the harness. No process of mine is left.

**The repair pass's own runs** (21:17 to 21:50:46):

- Every start behind `ok_to_run.sh` at `nice -n 15 ionice -c 3`, `TMPDIR=/home/analog/t14/f`,
  `env -u DISPLAY AUDIT_DISPLAY=private`, one process tree at a time; nothing built (no C
  changed). Waits at the guard: none.
- One start ended at my probe's own deadman (75 s, exit 9; `look/out/l1.txt`): the Tip of
  the day came up after the probe's first look and was closed by its corner. One start
  ended itself at once (exit 5; `l2`): the card's first draft clicked a source that is
  under the screen's edge. Both run again. No start ended at a `timeout`; no `kill`.
- The second reader's `xin.py` and the head of its `doors.tcl` were COPIED into
  `/home/analog/gbs15/R14/F/look/` (`xin.py`, `lib.tcl`) and its `banner.sh` into my folder,
  with my folder's paths; nothing in `/home/analog/gbs15/R14/Fv/` was changed. `xin.py`
  refuses every display but a local X.Org one numbered 100 or more.
- No probe or script of mine deletes or renames by a computed path (point 117):
  `look/up.sh` copies a HOME and a bench into my folder per tag and deletes nothing;
  `look.tcl` and `cnt.tcl` save no sheet and delete nothing.
- Emergency folders: the family's display leg ran `test_quit_asks_first_1978` once (5
  folders `/tmp/xschem_emergencysave_*`, as finding F6 says); none removed.
- At the end: `git status --short` 18 lines (the same files as after the first part: 9
  changed, 9 new), head `fb0fa086e`, nothing committed; autosave files 0;
  `tests/headless/.scratch` empty; my TMPDIR empty; `/tmp/Xschem.log*` newest still `13
  19:49:04` (not mine); no process of mine left; `/home/analog/g14wb` status empty.

**The last pass's own runs** (14 December 2026, 00:35:26 to 01:41:03):

- ONE chain (`/home/analog/gbs15/R14/F/last/chain.sh`, its output `chain.out` beside it),
  every start behind `ok_to_run.sh` at `nice -n 15 ionice -c 3`, `TMPDIR=/home/analog/t14/f`,
  `env -u DISPLAY AUDIT_DISPLAY=private`, one process tree at a time. Waits at the guard:
  3000 s before the first start and 60 s before the second (a whole regression of another
  copy held the machine until 01:34); none after. No start ended at a `timeout`; no `kill`.
- The product change was prepared on COPIES of three files in my folder
  (`/home/analog/gbs15/R14/F/last/a/` as they stood, `b/` changed), cut as
  `last_product.patch`, and applied to this copy by the chain AFTER the red run (`patch
  -p1`, no backup files; the three files then compared equal to the prepared ones).
  Nothing else wrote product files.
- Not started in the last pass: `test_quit_asks_first_1978` and
  `test_level_file_of_another_session_1999` (the two that leave emergency folders). No
  folder `/tmp/xschem_emergencysave_*` was made inside the window of my runs (01:34:18 to
  01:39:36); the ones newer than that are another run's.
- Deleted by me: two empty marker files of my own in my TMPDIR, by their whole paths.
- At the end: `git status --short` 18 lines (the same files: 9 changed, 9 new), head
  `fb0fa086e`, nothing committed; no `.orig` or `.rej` file; autosave files 0;
  `tests/headless/.scratch` empty; my TMPDIR empty; `/tmp/Xschem.log*` newest still `13
  19:49:04` (not mine); no process of mine left; `/home/analog/g14wb` status empty.
