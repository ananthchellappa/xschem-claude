# W3-fix: a number typed with a leading zero in an ASE-L form is decimal; a number that is not finite is refused (issue 1931)

Fourth round of the batch, one agent, copy `/home/analog/g4w` (clone at `2100f4ecc`), probes
and logs in `/home/analog/gbs15/R4/W/`. Written 15:58 (6 December 2026), after issue 1930
in the same copy. Nothing is committed. Verdict: **done**; the family is cured where it is
a form of ASE-L and a reader of `src/ase.tcl`, and listed where it is the campaign's.

## What the user saw, and why

Stop time `08u` in the Tran form, `OK`: a Tcl error box, the form left up, nothing stored.
`010u`: taken, the deck says `tran 10n 010u`, ASE-L reads it as 8u. `1e400`: taken.
`ase::si_parse` handed the digits to `expr {double($num)}` as typed, and Tcl reads a whole
number with a zero in front as octal (`010` is 8, `08` an error). `ase::ui::chana_ok` calls
the forms' gate `ase::analysis_emit_check` with no catch, so the error left the button's
command. `double("1e400")` is infinity and nothing looked at the value.

## What changed (`src/ase.tcl`, `src/ase_window.tcl`)

- `ase::si_parse`: the mantissa goes through `ase::si_decimal` (the zeros in front of the
  whole part of a plain decimal number taken off) before `double()`; a value that is not
  finite (`ase::si_finite`) answers `{bad notfinite}`.
- (First cut; the close pass at the end of this receipt took the longer sentence back:
  every refused spelling gets the form's own short one.)
- `ase::analysis_emit_check`: `notfinite` is worded by a new token of
  `ase::analysis_emit_msg` (the offence's kind stays `fill`, so every consumer treats it
  as the refusal it had): `cannot read '1e400' as a number for 'Stop time (s)': it is too
  large; type a smaller one`. A blank inside a number is refused there before the reader
  is asked (see "The deck").
- The family, each through the same helpers: `ase::stimuli_num` with no suffix table
  (`ase::si_plain_ok`), `ase::format_value`, `ase::effective_same`, the temperature
  (`ase::ui::temp_commit` in `src/ase_window.tcl`, and the check of the deck's renderer,
  `render_deck`).
- `wviewer::num_read` is not changed; the header above it and row AN5 say what the two
  readers still differ in.

## The reader over the second reader's whole list, before and after

`pf.tcl` (the list of `Vv/pc.tcl` and a second list of zeros, other bases and values that
are not finite), run with the Tcl of `2100f4ecc` and with the changed one:
`diff logs/pf_old.out logs/pf_new.out`. In the reader's list the lines that differ are
exactly `010` (8.0 to 10.0), `08` and `08u` (an error to 8.0 and 8e-6), `010u` (8e-6 to
ten micro), `1e400`, `1e400u`, `1e308k` (`ok Inf` to `bad notfinite`). Row NR4 holds the
list with the answer each spelling had before, and is GREEN on the unrepaired reader for
everything but those seven, which is the same statement as a row.

Other bases: `0x10`, `0X1F`, `0o17`, `0b11`, `0x10u`, `0d10` were `bad unknownsuffix` with
the simulator's table before and are now (the reader reads `0` and a suffix it does not
know). No form took `0x10` as 16 on purpose. `ase::stimuli_num` for a simulator with NO
table did (`string is double` says yes to it): 16.0 before, no number now; its own header
says "only a plain number reads" there.

## The deck, and what the simulator runs

`ng/mk.tcl` writes the decks; run with `/home/analog/opx_spike/bin/ngspice_v54` (a copy of
the user's build, it reports ngspice-46+) and `/usr/bin/ngspice` (45.2), `HOME` set to the
probe folder. Both builds:
- `.tran 10n 010u`: the last time point is `1.000000000000e-05`; `.tran 10n 08u`:
  `8.000000000000e-06`.
- one source per spelling, read back after `op` (`ng/num_*.out`): `010u` 1e-05, `08u`
  8e-06, `010` 10, `08` 8, `09.5u` 9.5e-06, `-007.50u` -7.5e-06, `0009k` 9000, `08e1` 80,
  `010e-1` 1, `00` 0, `0e0` 0, `0.08` 0.08, `1M` 1e-03, `1meg` 1e+06, `50us` 5e-05, `7mil`
  1.778e-04, `1a` 1e-18, `.5u` 5e-07, `+3m` 3e-03, `1u2` 1e-06, `1mm` 1e-03, `01.5n`
  1.5e-09, `0800m` 0.8. Each is what `ase::si_parse` answers now.
- `.tran 10n 50 u` (a blank inside): both builds answer `Error: unknown parameter on .tran
  - ignored`, `Simulation interrupted due to error!`, an empty netlist, rc 1.

**Decision: the deck carries the text as typed**, as before. For every spelling the reader
takes without a blank, the simulator reads the number ASE-L reads (measured above), so
there is nothing to rewrite, and a deck that shows what was typed is what a designer
checks against the form. The one spelling in which the two differed, a blank inside the
number (ASE-L: 50u; the simulator: a card it stops on), is **refused by the forms' gate**
now, in the sentence it always had. The alternative for that spelling would have been to
write the deck without the blank; that is the adapter's emission, another agent's this
round.

**In the user's form** (`start.sh tb_bandgap c3.tcl`, the user's start line, the stop
field typed with key events, OK invoked, Netlist and Run through the menu;
`logs/c3.out`): `08u`: the form closes, no error, the state holds `stop 08u`, ASE-L reads
8e-6, the run's last time point is `8e-06`. `010u`: taken, read as ten micro, the last
time point is `1e-05`. `1e400`: the form stays up with `This tran analysis cannot read
'1e400' as a number for 'Stop time (s)': ...` in its status line (the sentence was
shortened after that run to the one quoted above; `c4.tcl` reads the final one).
`c4.tcl` (`logs/c4_1920.out`, `logs/c4_1366.out`, pictures `logs/c4_*.png`): the form is
537 px wide as opened; with the sentence it always had for `2V` 707 px; with the new one
1028 px (`1e400`) and 1038 px (`1e308k`); on 1366x768 its right edge is at 1031 and the OK
button's lower edge at 757 of 768; on 1920x1080 the form is placed at the right edge and
its status label ends at 1911. The label is mapped and whole in both; it does not wrap
(the form's status line has `-wraplength 0`, as the comment in `ase::ui::choose_analyses`
about a 101-character sentence already says). In the 1920 run the key events for `1e400`
did not reach the field (the machine's load was above 20 and the bench's first run took
160 s): that line of `logs/c4_1920.out` reads "needs a value"; the 1366 run and the
`1e308k` line of both runs show the sentence.

## The family: what `08` and `010` did, and what was done

`pf.tcl` (before and after), `pg.tcl` (the rest), `t1.tcl` (the temperature field in the
user's form):

| where | `08` / `010` before | now |
|---|---|---|
| every numeric field of an analysis (`ase::analysis_emit_check`) | a Tcl error / taken and read as 8 | 8 / 10 |
| the noise sources' fields (`ase::stimuli_num`) | a Tcl error / 8.0 | 8.0 / 10.0 |
| the same with no suffix table | no number / 8.0 (and `0x10` 16.0, `1e400` Inf) | 8.0 / 10.0 (and no number) |
| `ase::format_value` (engineering notation on) | shown `08` / shown `8` | `8` / `10` |
| `ase::effective_same` against the simulator's `10` and `8` | not the same / not the same (and `010` the same as `8`) | the same / the same |
| the temperature field | refused, the field put back / taken | taken (`t1.tcl`: the state holds `08`, the deck `.temp 08`, the simulator's log `Doing analysis at TEMP = 8.000000`) / taken; `0x10`, `1e400`, `inf` now refused with the field put back (Tcl's test took them: measured at the test, `pf.tcl`; the field with them was driven on the changed code only) |
| the OP Analyzer's W and L (`opa::parse`) | 8.0 / 10.0: decimal already (it reads with `scan %f`), `1e400` "is too large", `0x10` "is not a number" | not touched |
| the campaign's Seed field | cured in the first round | not touched |
| a campaign's list of values (`ase::campaign_axis_values` with `27 085 010`) | the text goes on as typed | not touched (the campaign's, another agent's this round) |
| **a Monte Carlo distribution (`ase::mc_draw`)** | `08`: `ase: distribution 'normal' needs a number for 'mean'`; **`010`: the draw is around 8** (`6.6258 8.59425 5.62177` where a mean of 10 gives `8.6258 10.5942 7.62177`); a uniform `min 010` draws as `min 8` | **not cured: the campaign's code. A defect of this family, with a wrong number and no word.** `pg.tcl`, `logs/pg_new.out` |
| the co-simulation's supply (`ase::cosim_supply`) | `08`: not taken, the default 1.8 answers / `010` handed on as text | not cured; `pg.tcl` |
| a design variable's value, a corner's value, a measurement's threshold | text that goes to the deck as typed; no reader of ASE-L was found that converts them, other than `ase::format_value` for what is shown (cured above). Searched: every `string is double`, `double(` and `int(` of `src/ase.tcl` and `src/ase_window.tcl` (read one by one); the `string is integer` sites were listed and not all read |

The viewer's own guard: `wviewer::num_read` took `08u`, `010u` and `5.` by its own rule.
The first two are what the forms' reader answers now, so the two agree there (rows AN4 of
the 1927 suite and NV1 of the new one feed one list to both). What remains, named in AN5
and NV2: a blank inside or around the value (the reader takes it, the viewer refuses; the
forms' gate refuses a blank inside), and `5.` (the viewer takes it since issue 1922).

## Rows, and how each was seen red

`tests/headless/test_ase_number_reader_decimal_1931.tcl` (new; in `hcases` and `dcases`
after the 1927 suite, with a note). 24 checks on each arm; nothing needs a display.
Red: the suite run with the Tcl of `2100f4ecc` as the share directory,
`logs/red1931_nogui.log`: `RESULT: 17 FAILED (7 passed)`. Red there: NR1 (both legs), NR3
(first leg), NR4 (the seven), NR5, NG1, NG2 (first leg), NG3, NS1, NF1 (both), NF2, NF3,
NF4, NF5 (both: the deck's check of the temperature, and the field's proc), NV1. Green
there, and why: NR0 (the table); NR2 (other bases were refused before);
NR3's second leg (`inf`, `nan`, `1e-400`: as before); NR4's first leg (the list less the
seven answers what it answered: the "nothing else changed" statement); NG2's second leg
(the old sentence for `inf`, `0x10`, `2V`); NS2 (the simulator ran `010u` to 1e-05 before
too; it is ASE-L's reading that moved, which NS1 holds); NV2 (the differences that
remain). NR5, NF4 are red there for lack of the procs.

One line taken out at a time (`mut.sh --nogui`, `logs/mut.sum`): the decimal digits of
`ase::si_parse` (A1): NR1 (2), NR4, NG1, NS1, NF1, NV1; its two finite checks (A2, A3):
NR3, NR4, NG2, NV1 (and NF1 for the plain one); the gate's refusal of a blank inside
(A4): NG3; the gate's own sentence for a value that is not finite (A5): NG2.

Brought along in `test_wave_axes_dialog_1927`: AN4's list gained the spellings with zeros
in front and the values that are not finite; AN5 asserted that the forms' reader makes
`010u` eight micro, raises on `08u` and takes `1e400` (seen red on the changed reader:
the first run of that suite after the change).

## What ran (each suite alone, both arms; `logs/fam_*.sum`; without a display / with one)

All `PASS ... RESULT: ALL PASS`: `test_ase_number_reader_decimal_1931` 24 / 24,
`test_ase_core` 695 / 695, `test_ase_dialogs` 38 / 408, `test_ase_real_sim_1920` 89 / 93,
`test_ase_campaign_1462` 177 / 177, `test_ase_effective_1442` 102 / 102,
`test_ase_trnoise_1466` 91 / 91, `test_ase_preflight` 381 / 381, `test_ase_window` 72 /
392, `test_ase_campaign_gui_1464` 78 / 164, `test_ase_dc_param_sweep` 59 / 73,
`test_ase_meas_in_measures_1768` 122 / 189, `test_ase_op_measures` 20 / 20,
`test_ase_outputs_eval` 73 / 73, `test_ase_outputs_tabs` 45 / 79, `test_ase_persist` 64 /
172, `test_ase_plot_outputs` 131 / 295, `test_ase_sp_1452` 73 / 73, `test_calc_measure`
507 / 507, `test_suite_watchdog_1403` 40 / 40, and the suites of the receipt W1 (the
viewer's, `test_startup_quiz` 335 / 420, `test_issue_stamp` 102 / 102). That is every
suite that names `si_parse`, `format_value`, `effective_same`, `stimuli_num` or the
forms' gate. `skip:` lines: the display rows of `test_ase_dialogs` and
`test_ase_real_sim_1920` on the arm without a display, one row of
`test_ase_dc_param_sweep` there, as before; none in the new suite (ngspice is on PATH
here).

## Decisions that are the user's

1. The sentence for a number that is not finite, and that the form's status line does not
   wrap (the form is 1028 px wide while it is shown; 707 px with the form's older
   sentence).
2. A blank inside a number is refused by the forms now. The alternative: take it and
   write the deck without the blank.
3. The temperature field refuses `0x10`, `inf` and `1e400` now and takes `08`; its
   sentence (`ase: temperature must be numeric`) is the old one and names no cure.
4. The deck carries the text as typed.
5. The family's rest: the Monte Carlo draw (a wrong mean with no word), the co-simulation
   supply.

## New defects met beside the item (not cured)

- `ase::mc_draw` reads `010` as 8 and refuses `08` (above; a probe is `pg.tcl`).
- `ase::cosim_supply` falls back to another supply for `08` (above).
- The status line of the Choose Analyses form does not wrap; a long sentence sets the
  form's width (older; measured above).

## Files changed

`src/ase.tcl` (`ase::si_parse`, `ase::si_decimal`, `ase::si_finite`, `ase::si_plain_ok`,
`ase::analysis_emit_check`, `ase::analysis_emit_msg`, `ase::stimuli_num`,
`ase::format_value`, `ase::effective_same`, the temperature check of `render_deck`),
`src/ase_window.tcl` (`ase::ui::temp_commit`), `src/startup_quiz_bank.tcl` (the question
`ase-number-leading-zero`), `tests/headless/test_ase_number_reader_decimal_1931.tcl`,
`tests/run_regression.tcl`, `tests/headless/test_wave_axes_dialog_1927.tcl` (AN4, AN5),
the issue file, the comment above `wviewer::num_read`, the spec's sentence about the two
readers, issue 1927's "Beside this issue". The whole list of the copy is in the receipt
W1. No C file changed.

## What is left

- The Monte Carlo draw and the co-simulation supply (listed, not cured).
- The `string is integer` sites of `src/ase.tcl` and `src/ase_window.tcl` were listed,
  not read one by one: a whole number typed with a zero in front in a field that takes a
  count was not probed except for the campaign's Seed (cured in the first round).
- The temperature field with `0x10`, `inf` and `1e400` on the code before the change was
  measured at Tcl's test and at the deck's renderer (row NF5, red on the old code), not
  at the field.

## Probes (`/home/analog/gbs15/R4/W/`)

`pf.sh`, `pf.tcl` (the reader and the family, old and new), `pg.tcl` (the family's rest),
`ng/` (the decks and what two builds of the simulator answer), `c3.tcl`, `c4.tcl`,
`t1.tcl` (the user's form: the Tran form, the form's size on two screens, the temperature
field), `e4.py` (the edit), `logs/`.

## Close pass (after the second reader, `/home/analog/gbs15/driver/verify_W.md`)

On top of the checkpoint `6549be3e8`, uncommitted. Started 17:00 (6 December 2026).
Changed for issue 1931: `src/ase.tcl` (`ase::analysis_emit_check`,
`ase::analysis_emit_msg`), `tests/headless/test_ase_number_reader_decimal_1931.tcl` (NG2),
`tests/headless/test_ase_form_buttons_in_view_1925.tcl` (row W1), the issue file, this
receipt.

**R2 (finding 5), done in part.** Done: every spelling the reader refuses (`1e400`,
`1e308k`, `50 u`, and `0x10`, `2V` as ever) is said in the form's own short sentence,
`This tran analysis cannot read '1e400' as a number for 'Stop time (s)'.`; the token
`notfinite` of `ase::analysis_emit_msg` and its longer sentence are gone, so the form is
no wider with any of them than with the sentence it always had for a spelling of the
same length. Row W1 of `test_ase_form_buttons_in_view_1925` (display arm, two legs: the
dialog showing all of its form, and scrolling in a room of 430 px): after `1e400`,
`1e308k` and `50 u` as stop time the dialog stays up with exactly that sentence, its
width is within 24 px (a few glyphs) of its width after `0x100`, `0x1000`, `0x10`, and
OK is found at its own centre. Seen red on `6549be3e8`
(`logs/ckp_test_ase_form_buttons_in_view_1925_disp.log`: `2 FAILED (26 passed)`, both
legs of W1); NG2 of the reader's suite red there too
(`logs/ckp_test_ase_number_reader_decimal_1931_--nogui.log`: `1 FAILED (23 passed)`).
**Not done: the few words of cure after the sentence.** On one line they widen the
form (its status line does not wrap while the form shows all of its rows; the reader's
707 px for `2V` is the sentence alone, and `1e400` is three characters more already),
and on a second line they move the buttons of a form whose status row is reserved one
line high. So the refusals name no cure, as the form's sentence never did: Limits and
Open 1 of the issue (the alternative there: a status line that wraps, a change of that
form's layout). The two screens were not driven again in the user's form in this pass;
the row measures the dialog on the private display in both of its modes.

**Text only**, into the issue: Limits, older and measured by the reader on both builds:
the Tran form takes a negative stop time (`-007.50u`). Open 5 and 6, not built:
`ase::mc_draw` reads a mean of `010` as 8 with no message; `ase::cosim_supply` answers
1.8 for `08`. The stamp says `open=6`.

**What ran in the close pass, after the last edit**: the list is in the close pass of the
receipt W1 (one copy, one set of runs); for this issue `test_ase_number_reader_decimal_1931`
24 / 24, `test_ase_form_buttons_in_view_1925` 0 / 28, `test_ase_dialogs` 38 / 408,
`test_startup_quiz` 335 / 420, `test_issue_stamp` 102 / 102, all `PASS ... RESULT: ALL
PASS`; and `test_ase_core` 695 / 695 (it quotes the form's sentence once) and
`test_ase_real_sim_1920` 89 / 93 (`logs/fam_u.sum`). Written 17:19.
