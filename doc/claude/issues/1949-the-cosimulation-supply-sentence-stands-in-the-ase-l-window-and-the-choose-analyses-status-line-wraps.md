# 1949 — The co-simulation supply's sentence also stands in the ASE-L window, and the status line of Choose Analyses wraps

**STAMP:** `v1 claim=fixed tree=0104ce013 stamped=2026-12-07 fix=taken open=8`

Two cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the
user on the morning of 2026-12-07 and built in its sixth round (item S: a first cut, and
two repair passes after the second reader, `/home/analog/gbs15/driver/verify6_S.md`). They settle
Open 15 and Open 13 of issue 1941; what that issue settled otherwise holds. Receipt:
`doc/claude/left_1915_batch/receipts/R6-S-fix.md`.

## What the user saw

- **The supply of a co-simulation.** A bench whose design variable VDD holds a text that
  is no plain number (`3.3V`), or whose state file gives `vsupply 0x10`: the default
  bridge models between the digital and the analog side use 1.8 V, and the sentence that
  says so was in xschem's Command window only. Measured in the user's session (the card):
  that window was 53 % covered at 1920x1080 and wholly covered at 1366x768, and nothing
  stood in the ASE-L window.
- **The Tran form** (Analyses > Choose…, `tran`). A long value typed as the stop time,
  `OK`: the form became as wide as the sentence that refuses it (the card: 1217 px for a
  stop time of 45 characters). Measured on the code before: a time step of 200 characters
  made the form 2393 px wide on a screen of 1920, with `Cancel` off the screen.
- **Three other dialogs with the same cause.** The second reader, at 1366x768: Results >
  Select…, a path that does not exist typed in the Path field, Return: with a long file
  name the dialog went from 673 to 1810 px and `Close` left the screen; Session > Save
  State, Browse…: the browser changed its width at each cell clicked (867, 924, 879 px).
  In the repair pass: Results > Delete…, a saved result whose folder cannot be removed
  (the folder of the saved results read-only), Delete, `OK`: the dialog went from 558 to
  1286 px with the folder's whole path on one line.

## The cause

The supply's sentence was said by `ase::cosim_supply_say` through `ase::echo` and nowhere
else. The status lines of Choose Analyses (`ase::ui::choose_analyses`, one line for the
forms of all analyses), of Results Select (`ase::ui::rsel_dialog`), of Results Delete
(`ase::ui::rdel_dialog`) and of the browser of Save State (`ase::ui::saveas_browse`) had
no `-wraplength`, and each dialog follows what its rows ask for.

## The user's answers

"The sentence also in the ASE-L window. Over the status bar, as the other notices of this
round." and "The form's status line wraps. The form keeps its width and grows by a line."

## What it does now

**The supply: one rule.** The line over the status bar is about the last deck written for
a run of that session window: it goes up when that deck gave the default bridge models a
supply nobody typed, and it ends at the first of that window's next run, a Load State in
that window, or any change of the supply's text in that window (the variable VDD, the
`vsupply` of the state's line `cosim`); it does not come back before a deck says it again.

    ASE: the design variable VDD holds '3.3V', which cannot be read as a plain number, so the default bridge models of the co-simulation use 1.8 V. Give VDD a plain number such as 3.3 (Variables > Edit…).

    ASE: the co-simulation supply '0x10' cannot be read as a number, so the default bridge models use 1.8 V. It is the `vsupply` of the line `cosim` in this bench's .state file, which no form edits: write a plain number such as 3.3 there, or take `vsupply` out and give the bench a design variable named VDD (Variables > Edit…).

What follows from the rule, each with a row:

- It is a notice, as the one of issue 1938 (a netlist written without its device OP save
  cards): the run goes on, the status word and its colour are the run's (`Status:
  Running`, then the green `Ready` or the red `Error`), and the line is put back after
  every change of the status. The line is wrapped at the window's width.
- **Corrected, it goes**: Variables > Edit…, VDD given `3.3`, `OK`, and the line is gone at
  once, the status word untouched (the cure the sentence names). Given another text that
  is no number (`5V`), it goes too: the sentence quoted the text of the last deck.
- **Typed back, it does not return**: the next run's deck says it again. (The second pass
  made it return; that rule could not tell a state that would get the default bridges
  from one that would not.)
- **Session > Load State ends it**, whatever the loaded state holds: a plain VDD, the same
  text, the text with bridges of the state's own, the text with `cosim bridges 0`, the
  text in a state of another bench with no co-simulation. (On the second pass the last
  three read "the default bridge models … use 1.8 V" until the next run, which is untrue
  of them: the second reader's finding.)
- **A bench that is no co-simulation** (or whose state has bridges of its own, or `cosim
  bridges 0`): its deck does not say the sentence, so never.
- **Only the window whose run it was.** With two session windows on one bench, a run in
  the second shows nothing in the first and takes nothing from it; a second window that
  holds the very same text and never ran shows nothing.
- A door's refusal said over the notice is not taken down or written over by an edit of
  the bench. **When that refusal is lifted the notice is asked again**: it comes back if
  it has not ended, and stays away if its cure was typed under the refusal (it came back
  quoting `'3.3V'` with VDD at `3.3`).
- **With the notice of issue 1938 standing too**, the one line holds both sentences, that
  one first, each on a line of its own, both opening `ASE: ` (the window's line is the
  Command window's sentence as it is; keeping `ASE: ` changes no row of an earlier
  issue). The second reader measured the two together at 1366x768: six text lines, all
  in view with the window in front, the two panes above giving the room.
- The Command window still has its line, once.

Why this rule and not "the line stands exactly while the next deck would say the
sentence": whether a bench gets the default bridges is decided from its netlist (does the
circuit hold a co-simulation model, does the netlist bring bridges of its own), which
exists when a deck is written and not before; asking it at every edit would need a netlist
written for the question.

**The form.** The status line of Choose Analyses wraps at the room the form has: from its
own left edge to the form's right edge. The form keeps the width it has and grows by the
lines the sentence takes; `OK` and `Cancel` stay in view; when a sentence of one line comes
the form is back at the height it opened with. A value of 200 characters with no blank in
it is broken where the form ends, and stands whole inside the form:

    This tran analysis needs 'Stop time (s)' to be above 0, and '-0.000000000000000000000000000000000000000001' is not.

In the user's form (their start line, a copy of their settings, Analyses > Choose…, `tran`
clicked, the value typed, `OK` clicked; screens of 1920x1080 and 1366x768, the same figures
on both, and the second reader's at 1366x768 agree): the form opens 789x520; with the 45
characters it is 789x540 and the sentence has two lines; with a stop time of 200
characters 789x600 and five lines; with a stop time of `0` (a sentence of one line)
789x520 again; `OK` and `Cancel` in view each time; a stop time of `200u`, `OK`: the form
closes and the Analyses pane reads `tran 10n 200u`. The form no longer jumps sideways, as
it did when it widened.

The form dragged short keeps the width and the height the user gave it, scrolls its rows
as since issue 1925, and shows the sentence whole above the buttons. The line is one
widget for every analysis: the forms of `ac`, `dc`, `noise` and the others are cured with
it. Two kinds of sentence quote what was typed: the Tran bounds of issue 1941 (above), and
every form's sentence for a text it cannot read as a number (`This ac analysis cannot
read '…' as a number for 'Points per decade'.`).

**Results Select, Results Delete and the browser of Save State** (`ase::ui::status_wrap`):
each keeps its width AND its height once it is on screen; the line wraps, the lists above
it give the room of the added lines and scroll, the buttons stay where they are. (The
second pass held the width only in the two Results dialogs: on the user's bench at
1366x768 Results Select opens 673x743, its lower edge at 763 of 768, and a wrapped
sentence then put `Select` and `Close` under the screen's edge: the second reader's
finding.) Results > Select…, a path that does not exist, Return: the dialog keeps its
size, and

    No such result file '<the file's name>'.

wraps inside it, a long name broken where the dialog ends; `Select` and `Close` stay in
view. Results > Delete…, a result that cannot be removed: the dialog keeps its width and

    Save failed: error deleting "<the folder's whole path>": permission denied

wraps inside it, `Delete` and `Close` in view (the words `Save failed` for a delete are
older and were left). Session > Save State, Browse…: the browser keeps the size it opened
with at every library and cell clicked; a hint longer than the browser is wide takes a
second line. A drag still sizes all three.

## The run from the menu (made by the second reader, on the first cut)

Bench: the tree's own `xschem_libraries_oa/ngspice_verilog_cosim_ase/tb_counter_wrapper`,
in a scratch copy with three more states (VDD `3.3V` and no bridges of its own; VDD `3.3`;
VDD `3.3V` with bridges of its own). Steps: Tools > Launch ASE-L, Session > Load State,
Simulation > Netlist and Run, each by the menu, at 1920x1080 and 1366x768. Seen: the deck
reads `in_low = '0.9 * 1.8` and `out_high = 1.8` with VDD `3.3V`, and the plot shows the
clock at 3.3 V and the counter's outputs at 1.8 V, so the sentence is true; after a good
run `Status: Ready`, Green, the sentence on two text lines in a window 1047 px wide; after
a failed run `Status: Error`, red, the sentence; during a campaign `Status: Running`,
orange, the sentence under it; a refusal of issue 1939 over it, then the sentence back.
After the cure (Variables > Edit…, `3.3`, `OK`) and a new run the deck reads `'0.9 * 3.3`,
`out_high = 3.3` and no line stands. A state with bridges of its own, and one with a plain
VDD: no line. The reader drove the second pass on that bench too (two and three windows,
the notice under issue 1940's refusals, both notices together): held, but for the two
findings the third pass repairs (Load State of a state that gets no default bridges, the
cure typed under a refusal) and a second window on the same text. The third pass was NOT
driven on that bench (its rows are below).

## Rows

`tests/headless/test_ase_cosim_sentence_and_tran_wrap_1949.tcl`, registered in both lists
of `tests/run_regression.tcl`. SC: the rule, asked of core, on both arms. SW: the session
window (SW8: two windows on one bench; SW5: the text typed back; SW9: five kinds of state
loaded; SW10: the cure typed under a refusal).
TW: the Choose Analyses dialog. RS, RD, SB: Results Select, Results Delete and the browser
of Save State. The
rows that read a window print one `skip:` line without a display. The three dialogs are
measured on dialogs made as tall as the screen (their lists made taller before they are
on screen), at 1920x1080 and 1366x768. No simulator is started: the rows render the deck
of the session's bench (what Netlist and Run does first), hand its sentence to the window
as the run's start does (`ase::ui::run_started`), and change the status as a run's start
and end do.

A row of another suite stated what the answer changed and was corrected: GN2 of
`test_ase_dialogs` read that the status line has no wrap width; it now reads that it has
one. The name of row TF2 of `test_ase_number_readers_1941` and comments of
`test_ase_dialogs` and `test_ase_form_buttons_in_view_1925` said the line does not wrap;
their checks are as they were and hold.

## Limits

- **Right after a run that plots, the line is mostly under other windows** (the second
  reader, with the user's saved window positions): the Waveforms window and the Simulation
  Log come up over the session window, and 7 % of the line is in view at 1920x1080, 47 % at
  1366x768, until the session window is brought forward. The stacking is the same on the
  code before this round, and the notice of issue 1938 has it too. Nothing was built for
  it (Open 3).
- **Only a run's deck counts**, the one written by Simulation > Netlist and Run or
  Simulation > Run of that window. The decks of a campaign's points, of Export for
  Optimizer and of a preview neither put the line up nor end it: a window that has only
  ever run a campaign shows the line after its first plain run, and a line that stands
  stands through a campaign.
- **The record of the last deck is the session's**: after xschem is started again, or the
  session window closed and opened, the line comes with the first run.
- **The line says what the last run's bridges used.** After a Load State, or a variable
  typed back, the bench may again hold a supply that cannot be read and the window says
  nothing until the next run (the Command window says it then, once per sentence).
- **The form's line wraps at the room the form has when the sentence comes**, and the
  sentence the form opens with stands on one line as before and has its say in the width
  the form opens with.
- **Two dialogs left as they are**: Load State's moves by 4 px with the longest cell name
  of the user's library (the second reader), and no proc writes the status line of the
  Measurements dialog.
- A design variable named VDD that is switched off still gives the supply (issue 1941).

## Open

1. **The line is the last run's and ends early** (at a Load State, at any change of the
   supply's text) and comes back only with a run. The alternative: the line stands exactly
   while the next deck would say the sentence, which needs the bench's netlist asked at
   every edit (it returned on a typed-back text in the second pass, and was untrue of
   three kinds of loaded state).
2. **With the notice of issue 1938 standing too**, both sentences are in the one line over
   the status bar (six text lines at 1366x768). The alternative: one at a time.
3. **After a run that plots, the session window lies under the Waveforms window and the
   Simulation Log**, and the line with it. Built: left as it is. The alternatives: bring
   the session window forward when a notice stands (a notice is no refusal, and the
   plots were asked for), or say the sentence in the Simulation Log too.
4. **The form no longer gets narrower by itself.** On the code before, a shorter sentence
   after a longer one narrowed it (667 px to 597 px on the suite's bench; not found on the
   user's bench, whose form takes its width from its rows). Now the form holds the width
   it has until it is closed. The alternative: let it narrow.
5. **The sentence the form opens with is not wrapped** and sets the opening width with the
   rows, as before. The alternative: one fixed width for the line.
6. **Results Select, Results Delete and the browser of Save State keep their height**: a
   sentence of more lines takes its room from the lists. The alternative: let a dialog
   that has room on the screen grow by the line, as the Tran form does.
7. **Load State and Measurements**: not changed (Limits). Cure them the same way if a
   sentence is found that widens them.
8. **A supply that cannot be read still does not stop the run** (issue 1941, Open 7): the
   notice is in the window now, the run goes on at 1.8 V.
