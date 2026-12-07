# 1947 — While a campaign runs: Load State of its own session and a Waveform Viewer that is not open say why they do nothing, and the Campaign form says the notice about missing OP cards

**STAMP:** `v1 claim=fixed tree=0104ce013 stamped=2026-12-07 fix=taken open=8`

Three cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the
user on the morning of 2026-12-07 and built in its sixth round (item M: a first cut, then
two repair passes after the second reader, `/home/analog/gbs15/driver/verify6_M.md`). They settle
Open 13 and two Limits of issue 1939 and Open 8 of issue 1938. Receipt:
`doc/claude/left_1915_batch/receipts/R6-M-fix.md`. Suite:
`tests/headless/test_ase_campaign_says_why_1947.tcl`.

**Two of the three cards described the product wrongly** (below, "What it did"). The rule
of the repair pass: a sentence only where the product failed or left a mess before; where
it worked cleanly, it works as before. The user confirms or turns it round on the page
(Open 1 and 2).

## Part 1. Session > Load State while a campaign runs

### What it did (measured on the code before, by the builder and by the second reader)

The card said: the browser comes up, a state is picked, `OK` closes it, nothing is loaded,
nothing is said. Measured: after `OK` a box asks `Discard unsaved edits of this session and
load <library>/<cell>/<view>?` when the session has unsaved edits (it has, whenever the
campaign's axes were not saved); the earlier measurements had left that box unanswered.
Answered `OK`, **the picked state was loaded**; a session with no unsaved edits loaded at
once. Nothing was said.

The campaign was not disturbed: it holds the state it was started with, its points ran on
in its own run directory, and its index file was whole. What the load left behind depends
on the session:

- **In the campaign's own session, a mess.** The Campaign form went on describing the
  campaign that ran while the session held a state with no campaign; Campaign Results read
  the loaded state's run directory (`No campaign has run in this bench's run directory
  yet.`), so the results of the campaign that had just run were not shown; and `Run
  Campaign` pressed next in the form that was still open wrote the form's old axes into the
  loaded state and ran them in that state's run directory, at its temperature.
- **In another session of the same xschem, nothing.** The load worked cleanly; the
  campaign and its session were untouched.

The user's answer (on the card as it read): "Say why nothing was loaded. A sentence in the
ASE-L window that a campaign is running and the state was not loaded."

### What it does now

**In the campaign's own session a state is not loaded while the campaign, or a point being
run again, is under way; in another session it loads as before, and nothing is said**
(`ase::campaign_blocking`, entries `loadstate` and `revert`). Refused in the campaign's own
session:

- Session > `Load State`: no browser comes up (`ase::ui::load_state_dialog`).
- A browser that was already up: `OK` closes it and loads nothing; no question about
  unsaved edits is asked (`ase::ui::load_state_ok`).
- A question box that was already up: its `OK` loads nothing
  (`ase::ui::do_load_state_from`).
- For a script: `ase::session_load` and `ase::session_revert` raise the sentence (an error
  it can catch, as `ase::run` does); `ase::ui::load_state`, `ase::ui::revert_state` and
  `ase::ui::do_load_state_from` answer 0 and say it in the session window.

Not refused, for a script only (no menu entry leads to them): `ase::ui::load_state_commit
<session> <state>` and `ase::session_open <session> <the path of another state>` still put
another state into the campaign's own session.

The sentence stands over the status bar of the session window, in view and wrapped (two
text lines at 1920x1080 and at 1366x768 in the user's form), and is told to the Command
window. As the product prints it:

`ase: a campaign of this session is running, so the state is not loaded now: wait for it to end, or press Stop in Simulation > Campaign…, then ask for Load State again`

(a script's `ase::session_revert`: `…, so the state is not put back now: …, then ask for it
again`; for a campaign a script started, which has no form, the words `, or press Stop in
…` are left out.) The status word stays `Status: Running`. When the campaign ends the
sentence goes and the bar shows what it showed before; `Load State` then works as before,
its question about unsaved edits included.

## Part 2. Tools > Waveform Viewer while a point is waited for

### What it did

A viewer's window is a window of the editor, and the editor is busy for as long as a point
of a campaign is waited for. Measured on the code before, the viewer not open:

| pressed | during a point | between two points |
|---|---|---|
| Tools > `Waveform Viewer`, the campaign's own session | the viewer's window comes up and a background error says `wviewer: cannot switch to the viewer window (context busy)` | the viewer opens, no error |
| the same, another session | the same error | the viewer opens, no error |

A viewer that was open was raised, with no error. The same error came from the other doors
that open a session's viewer during a point: the `~` button of the session window, the
plot a run's end makes, the end of a Results > `Direct Plot` pick, and a session opened
whose state says its viewer was open.

The user's answer: "Each says that a campaign point is running, and to ask again when it
has ended. A sentence in place of the error and of the silence."

### What it does now

While a point of a campaign is waited for, a viewer that is not open is not opened, from
any of those doors and in any session (`ase::ui::viewer_refused`: the viewer not open, a
campaign under way, the editor busy). No window comes up and no error is raised; the
session window whose door was used says, over its status bar:

- `ase: a campaign of this session is running, so the Waveform Viewer is not opened now: wait for it to end, or press Stop in Simulation > Campaign…, then ask for Waveform Viewer again`
- in another session's window: `ase: a campaign of another session (<session>) is running in <run directory>, so the Waveform Viewer is not opened now: wait for it to end, or press Stop in that session's Simulation > Campaign…, then ask for Waveform Viewer again`

**A press is refused; a door nobody pressed says a notice.** Where a hand pressed for the
viewer (Tools > `Waveform Viewer`, the `~` button) the sentence is a refusal: the
campaign's own session keeps `Status: Running`; another session, where nothing runs, reads
`Status: Error` with the sentence until the campaign ends. At a door nobody pressed for the
viewer the sentence alone goes over the status bar, and the status word and its colour stay
what the load or the run made them:

- A state loaded in another session (Session > `Load State`), or a session opened, whose
  state says its viewer was open (the user's `ngspice_state1` does): the state is loaded,
  or the session comes up, as before; `Status: Ready`; the sentence; the viewer is not
  opened. Measured on the code before by a hand's road in the user's form, the editor busy
  at that instant: the viewer came up and the error was raised twice. With the editor not
  busy at that instant the viewer came up cleanly, and it still does.
- A run of another session that ends well while a point is waited for: `Status: Ready`,
  green, the sentence; its automatic plot is not made. Before: `Ready`, green, and the
  plot was not made, without a word.
- The end of a Results > `Direct Plot` pick.

The sentence goes when the campaign ends, or when the plot is next asked and made. Neither
the viewer that was saved open nor the plot the run missed comes by itself then (Open 8):
Tools > `Waveform Viewer` or the `~` button brings it.

Unchanged: a viewer that is open is raised and gets its traces; between two points the
viewer opens; Ctrl+Alt+V of the schematic window works. When the campaign has ended the
entry opens the viewer as before.

### Tools > OP Analyzer: nothing is built

The card said the entry "opens nothing and says nothing" during a point. Measured on the
code before: that was a press with nothing selected, which says the analyzer's ordinary
`OP Analyzer: select one transistor on the schematic first, then press 7 (or Tools > OP
Analyzer).`; with a transistor selected the analyzer OPENS during a point. The first cut of
this issue refused it; the repair pass gave it back, after a campaign of real simulator
points on the bench `tb_ft_test` in the user's form: the analyzer opened on `M_DUT` while
the second point was waited for, took its operating point (`vgs=0.900 vds=0.900 id=959u`),
solved one change (`vgs` typed `1.0`: `id=1.39m`), both equal to the same steps with no
campaign; the campaign ended `5 of 5 done — 5 ran, 0 failed`, every point with exit code 0
and its results file, the index file and the files equal to the same campaign run with
nothing beside it. So the OP Analyzer works during a campaign as it did, in both cases.

## Part 3. The Campaign form says the notice about missing device OP save cards

### What a user did and saw

A netlist of a bench with unsaved edits that no autosave file holds is written without the
device OP save cards (issue 1938); the session window says so over its status bar. `Run
Campaign` clicked in the Campaign form while that reason stood: the campaign ran, every
point's OP values read blank, the form said nothing about the cards, and in the user's
window layout the form covers nearly all of the session window's line. (This card's text
held.)

The user's answer: "The Campaign form's note says it too. The campaign runs as today; the
sentence is where the hand pressed, as the refusal for an edited block already is."

### What it does now

While the reason stands for the session's bench, the Campaign form's note carries it, after
anything that stops a Run and before the form's own notes (`ase::ui::camp_note`, the words
from `ase::op_cards_unsaved_note`). As the product prints it:

`campaign: the last netlist of tb_bandgap.sch has no device OP save cards (the sheet has unsaved edits that no autosave file holds), and the OP values of every point then read blank. Save the sheet (File > Save) first: Run Campaign then writes the netlist with the cards`

An open form follows the reason both ways without being closed
(`ase::ui::camp_note_notice`, asked by `ase::ui::nocards_show`): the notice comes into the
note when a netlist asked from the session window (Simulation > Netlist > `Recreate`) is
written without the cards, and goes when a netlist of the sheet has them. Nothing is
refused: the campaign runs as before. The session window's line is as issue 1938 left it.

The form's notice is shorter than the session window's sentence on purpose: with the whole
sentence the form was taller than a 1366x768 screen in the user's fonts and its `OK` and
`Cancel` left the screen. With the short one `OK`'s lower edge is at 738 to 757 of 768
there; one more text line would still fit, two would not.

## Rows

`tests/headless/test_ase_campaign_says_why_1947.tcl`, registered on both arms. L1, L2: the
sentences and the menu words. C1, C2: a script's roads in the campaign's own session,
during a point and between two points, and the next action. C3: another session loads as
before. C4: with no campaign under way the question of the viewer's doors answers nothing
and raises nothing, with or without a display. F1, F2: the form's note with the notice. F3: an open form follows the notice. W4:
between two points the viewer opens. W1: the user's cards in the windows of both sessions.
W2: each entry pressed next. W3: a viewer that is open is raised. W5: a session opened
during a point with its viewer saved open. W6: another session's Load State of a state with
its viewer saved open. W7: the notice over a run that ended well.

## Limits

- The `~` button and the end of a Direct Plot pick were driven in the user's form with real
  results (the button clicked, the pick's end called); no row holds them, because the
  stand-in simulator of the suite writes an operating point, which has nothing to plot. A
  run's end was reached by a hand's road in the user's form (another session's run started
  first, the campaign second). Plot Difference carries the same question and was not
  driven, and whether a pick can be finished on the busy editor was not driven.
- A campaign a script started through `ase::campaign_run` has no form and no end hook in
  the window (issue 1939's Limit): a sentence of this issue then stays until the entry next
  works or the session's next action.
- An OP Analyzer's `Apply to sheet` during a campaign was not driven.
- The second thing the third card's title names (the notice outlives the switch `Save
  device OP parameters`, issue 1938 Open 7) is not built: the user's choice did not ask for
  it.
- A campaign of another xschem process is not seen (issue 1939's Limit).

## Open (the user's to decide)

1. **Load State in the campaign's own session loaded before; it is refused now.** The card
   said "nothing was loaded". Loading as before costs no point and no result on disk; it
   leaves the form, Campaign Results and the session disagreeing until they are sorted out,
   and one press of `Run Campaign` that mixes the two states. The other way: let it load,
   as before.
2. **The OP Analyzer during a campaign is as it was** (it opens on a selected transistor
   and works; with nothing selected it says its ordinary sentence). The card's choice "says
   that a campaign point is running" was made on a text that said it opened nothing. The
   other way: refuse it during a campaign after all.
3. **One rule for the status word, or two.** Pressed in the campaign's own session, the
   entries of issue 1939 (Netlist > Recreate, Netlist and Run, Run, a second Run Campaign,
   Re-run Point, Export for Optimizer) turn the status to `Error`, red, with their line (the
   user confirmed that on 7 December); Load State and Waveform Viewer leave it `Running`,
   orange, with their line. Pressed in another session, where nothing runs, all of them
   read `Error`, red, with the line. At the campaign's end every window shows what it
   showed before. One rule (which), or the two side by side.
4. **Where the OP Analyzer's ordinary sentences are said** (older, not built): the Command
   window, which in the user's layout lies wholly under the schematic window, at 1920x1080
   and at 1366x768; the schematic window's own status field stays empty. The other way:
   the status field of the schematic window, or the Command window raised.
5. **The refusal of Load State is said at the press**: no browser comes up in the
   campaign's own session. The other way: the browser comes up and the refusal is said at
   `OK`.
6. **The form's notice is a short form** of the session window's sentence (Part 3). The
   other way: the whole sentence, with a form that scrolls.
7. **`ase::session_revert` is refused too** in the campaign's own session (a script's road;
   no menu entry asks it). The other way: leave it.
8. **When the campaign ends**, should a viewer that was saved open in a state loaded or
   opened meanwhile, and the automatic plot of a run that ended meanwhile, come by
   themselves? Today neither does; the sentence names the entry that brings the viewer.
   (Before this round the plot was lost too, without a word.) Not built.
