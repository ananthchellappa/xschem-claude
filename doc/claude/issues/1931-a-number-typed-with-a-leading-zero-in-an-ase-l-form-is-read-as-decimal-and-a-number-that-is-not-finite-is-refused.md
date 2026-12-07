# 1931 — A number typed with a leading zero in an ASE-L form: `08u` raised an error, `010u` was read as 8u

**STAMP:** `v1 claim=fixed tree=2100f4ecc stamped=2026-12-06 fix=taken open=6`

A card of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user
on the afternoon of 2026-12-06 and built in its fourth round. The defect was met beside
issue 1927 by its second reader (`/home/analog/gbs15/driver/verify_V.md`, first look,
section C). Receipt: `doc/claude/left_1915_batch/receipts/W3-fix.md`.

## What a user did and saw

In the Tran form of ASE-L (Choose Analyses, `tran`), on the bandgap bench:

- Stop time `08u`, `OK`: a Tcl error box (`expected floating-point number but got "08"
  (looks like invalid octal number)`), the form left up with no sentence in it, nothing
  stored.
- Stop time `010u`, `OK`: taken, and written to the deck as typed (`tran 10n 010u`).
  ASE-L itself read that text as 8u, while the simulator ran to 10u.
- Stop time `1e400`: taken with no word.

## The cause

`ase::si_parse`, ASE-L's reader of a number with a suffix (issue 1415, commit `5a88836a3`),
handed the digits to Tcl as typed (`expr {double($num)}`), and Tcl reads a whole number
with a zero in front as octal: `010` is 8, and `08` is no number at all, which raised an
error out of every form's `OK` (`ase::ui::chana_ok` calls the forms' gate,
`ase::analysis_emit_check`, with no catch around it). The same conversion answered
infinity for `1e400` and for `1e308k`, and the gate let it through.

## The user's answer

"The reader takes the digits as decimal. `08u` is 8u, `010u` is 10u, and a number that is
not finite is refused with a sentence. One reader serves every ASE-L form, so the forms'
tests run with it."

## What it does now

- **The digits are decimal whatever zeros lead them** (`ase::si_parse`, through
  `ase::si_decimal`): `08` is 8, `010` is 10, `08u` is 8u, `010u` is 10u, `-007.50u` is
  -7.5u, `0009k` is 9k, `08e1` is 80; `0.08`, `00` and `0e0` are what they say. No
  spelling with zeros in front raises an error any more.
- **A number that is not finite is refused**, in the form's own status line, with the
  field named, in the sentence the form has for any text that is no number: `This tran
  analysis cannot read '1e400' as a number for 'Stop time (s)'.` The same for `-1e400`
  and for `1e308k` (finite digits, a product that is not). The form stays up and nothing
  is stored. (The first cut had a longer sentence of its own for it, which made the form
  twice as wide; the close pass took it back.)
- **`inf`, `nan` and a spelling of another base** (`0x10`, `0o17`, `0b11`) are no number,
  as before: `This tran analysis cannot read '0x10' as a number for 'Stop time (s)'.` No
  form with a suffix table took `0x10` as 16 before either (the reader read `0` and an
  unknown suffix `x10`).
- **Nothing else about what the reader takes changed.** The second reader's whole list
  of spellings (suffixes in either case, a capital `M` marked as milli, a unit after a
  suffix, what is refused and as what) answers what it answered before, less the seven
  spellings of this issue: `010`, `08`, `08u`, `010u`, `1e400`, `1e400u`, `1e308k` (row
  NR4; the two outputs are compared in the receipt).

## The deck, and what the simulator runs

The deck carries the text as typed, as before: `tran 10n 010u`. Read back on the user's
build (ngspice-46+) and on 45.2: with `010u` as stop time the last time point of the run
is `1e-05`, with `08u` it is `8e-06`. ASE-L's reading and the simulator's agree now. A
source card per spelling (`v1 n 0 dc <spelling>`, the value read back after `op`) says
the same for every spelling of the list this issue is about: both builds read them as
decimal numbers, and each equals what ASE-L reads.

**The one spelling in which the two differed is a blank inside the number** (`50 u`).
The reader takes it as 50u (it trims what follows the digits); the deck carried two words,
and both builds stop on `.tran 10n 50 u` with `unknown parameter on .tran - ignored` and an
empty netlist. The forms' gate now refuses a blank inside a number before a deck is
written, in the sentence it always had: `This tran analysis cannot read '50 u' as a number
for 'Stop time (s)'.` (The Waveform Viewer's dialog refused it already.)

## The family

Every other place found where ASE-L hands text a user typed to Tcl's own number reader,
with what `08` and `010` did there (measured; the receipt has the probe and the two
outputs):

| where | before | now |
|---|---|---|
| the forms' gate, every numeric field of an analysis (`ase::analysis_emit_check`) | `08u`: a Tcl error; `010u`: taken, read as 8u | decimal; no error |
| the fields of the noise sources (`ase::stimuli_num`) | `08`: a Tcl error; `010`: 8 | 8 and 10 |
| the same for a simulator that declares no suffix table | `08`: no number; `010`: 8; `0x10`: 16; `1e400`: infinity | 8, 10, no number, no number |
| a value shown with engineering notation on (`ase::format_value`) | `010` shown as `8` | shown as `10` |
| a typed option against the one the simulator reports (`ase::effective_same`) | `010` not the same as `10` (a difference shown that is none) | the same |
| the temperature field of the toolbar (`ase::ui::temp_commit`, and the deck's own check) | `08`: "temperature must be numeric", the field put back; `0x10`, `inf` and `1e400` taken into the deck | `08` taken; the three refused |
| the Waveform Viewer's Axes dialog (`wviewer::num_read`) | decimal already (issue 1922) | the two readers agree on these spellings now (row NV1) |
| the campaign's Seed field | cured in the first round (the `campaign-seed` rows) | |

Not cured here, listed in the receipt with what was measured: the fields of a Monte Carlo
distribution and the supply of a co-simulation (Open 5 and 6). The sweep lists of a
campaign (`27 085`) go to the deck as typed, and the OP Analyzer's W and L were decimal
already.

## Rows

`tests/headless/test_ase_number_reader_decimal_1931.tcl`, in both lists of
`tests/run_regression.tcl`; nothing in it needs a display. NR: the reader. NG: the forms'
gate on the Tran form's stop time. NS: the card ASE-L writes and what the simulator on
PATH runs for it (`skip:` where no ngspice is on PATH). NF: the family. NV: the viewer's
reader beside the forms' reader, the differences that remain named. Rows AN4 and AN5 of
`test_wave_axes_dialog_1927` were brought along: AN5 stated that the forms' reader makes
`010u` eight micro and raises on `08u`.

## Limits

- **The refusal names no cure.** Every spelling the reader refuses (`1e400`, `50 u`,
  `0x10`, `2V`) gets the form's one short sentence, which says what cannot be read and
  for which field, not what to type. The status line of the Choose Analyses form does not
  wrap while the form shows all of its rows (an older choice of that form), so a sentence
  sets the form's width: 537 px as opened, 707 px with that sentence for `2V`; words of
  cure after it would widen the form further, and a second line would move its buttons
  (Open 1). Row W1 of `test_ase_form_buttons_in_view_1925` holds that the form is no
  wider after `1e400`, `1e308k` and `50 u` than after a spelling of the same length it
  always refused, in a form that shows all of its rows and in one that scrolls.
- **The short refusal still widens the form**: Choose Analyses is 537 px wide with no
  sentence and about 707 to 750 px with the refusal of a number, depending on what was
  typed, as it was before this issue; its buttons stay in view on 1920x1080 and on
  1366x768 (measured by the second reader, second look).
- **A negative stop time is taken** (`-007.50u`: the state holds it and the deck carries
  `tran 10n -007.50u`). Older, the same on the build before (measured by the second
  reader); the gate has no lower bound for a stop time.
- A value too small to hold (`1e-400`) is zero, as before.
- A plain number that ends in its point (`5.`) is refused by the forms, as before; the
  Waveform Viewer's dialog takes it (issue 1922).
- A unit with no suffix (`2V`) is refused, as before, although the simulator reads it as
  2 (Open 3 of issue 1927).
- The temperature is stored as typed (`08`), and the deck carries that text; the
  simulator reads it as 8.
- The read-back of the simulator used the copy `/home/analog/opx_spike/bin/ngspice_v54`
  and `/usr/bin/ngspice`; row NS2 uses the `ngspice` on PATH.

## Open

1. **A cure in the refusal.** Built: the form's own short sentence for every spelling
   the reader refuses, which names no cure. The alternative: a status line that wraps (a
   change of that form's layout), and then a few words of what to type after the
   sentence.
2. **A blank inside a number is refused by the forms now** (`50 u`), where it was taken
   and the run then stopped in the simulator. The alternative: take it and write the deck
   without the blank.
3. **The temperature field** refuses `0x10`, `inf` and `1e400` now (they went into the
   deck) and takes `08`. Its sentence is the one it had, `ase: temperature must be
   numeric`, which names no cure.
4. **The deck carries the text as typed** (`tran 10n 010u`), which the simulator reads as
   ASE-L now does. The alternative: the deck carries the number ASE-L read.
5. **A Monte Carlo distribution reads its numbers as the script language does** (not
   built): `ase::mc_draw` takes a mean of `010` as 8 with no message (the draw is around 8
   where a mean of 10 gives values around 10) and refuses `08` as no number.
6. **The co-simulation's supply** (not built): `ase::cosim_supply` does not take `08` and
   answers the default 1.8 in its place; `010` is handed on as text.
