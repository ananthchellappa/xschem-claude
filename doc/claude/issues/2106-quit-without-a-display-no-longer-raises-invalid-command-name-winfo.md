# 2106 — Quit in a session without a display no longer raises `invalid command name "winfo"`

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item C of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`quit-with-two-tabs-and-no-display-raises-invalid-command-name-winfo` of the batch's decision
page, answered by the user on 2026-12-09 with `fix` ("Repair it."). First written down as
the defect card of `doc/claude/left_1915_batch/receipts/R10-JOIN-JT.md`. Receipt:
`doc/claude/left_1915_batch/receipts/R11-C-fix.md`.

## What a user did and saw

A user with a display does not meet this. A script does, and so do the tree's own checks:
in a session started without a display (`--nogui`), `quit_xschem` (what File > `Quit Xschem`
runs) raised `invalid command name "winfo"` and xschem did not end.

Measured on the code before this change, the questions answered by a stand-in:

- One tab, nothing unsaved: the raise, and xschem went on running.
- One tab, the bench edited, `No`: the question was asked, the `No` was carried out (the
  autosave file removed), then the raise: xschem went on running with the edit in its window
  and no autosave file. `Yes`: the bench saved, then the raise.
- Two tabs, each edited, Quit pressed in the second: the second tab was asked about, its
  answer carried out and the tab closed; then the raise. The first tab stood, edited, never
  asked about.

The card named two tabs; one tab is enough.

Why: after its questions `quit_xschem` closes the other tabs and then asks Tk whether a
window of the Insert-symbol form is there (`winfo exists .ins`), before it ends xschem.
Without a display there is no `winfo` command.

## What it does now

That line asks only where Tk is there. Without a display a Quit whose questions are answered
ends xschem, as it does on a display:

- nothing unsaved: xschem ends;
- `Yes`: the sheet is saved, xschem ends; `No`: the edit is dropped with its autosave file,
  xschem ends; `Cancel`: nothing ends, the edit and its autosave file are as they were.

What becomes of the second tab's question (the card said it was not measured): WITHOUT A
DISPLAY ONLY THE TAB OR WINDOW QUIT IS CALLED IN CAN BE ASKED ABOUT (issue 1978: the others
cannot be brought to the front), and the Quit's teardown closes the others by force. So,
since the repair pass of 10 December 2026:

WITHOUT A DISPLAY A QUIT WHILE A SHEET IN ANOTHER TAB OR WINDOW HAS UNSAVED CHANGES CLOSES
NOTHING AND ENDS NOTHING. It asks nothing and ends with an error whose message is one
sentence (since the last pass of 10 December 2026 it RAISES; the pass before returned the
empty string and wrote the sentence on the terminal):

`Quit: unsaved changes in another tab or window (tb.sch), and without a display Quit cannot
ask about them. Nothing was closed. Save them first, or end without saving: quit_xschem
force`

What a script sees: `catch {quit_xschem} r` gives 1 and the sentence in `r` (and as the
first line of `errorInfo`); a script without a `catch` stops at the Quit, as it did before
this issue (then with `invalid command name "winfo"`), and xschem writes the sentence once
with its own report of the failed script, typed line or `--command`. A name that stands
for more than one sheet (the same file name in two folders, each edited) says how many:
`(tb.sch (2 sheets))`.

Both ways round: the edit in the main window's sheet and the Quit called in another tab or
window; the edit in another tab or window and the Quit called in the main one. After that
Quit xschem is up, every tab and window stands, the edit is on its sheet with its mark, and
every file on the disk (the cells, the autosave files) is byte for byte as before.

The command the sentence names, measured in that state: `quit_xschem force` ends xschem; the
saved cells are as they were; with the autosave on, the autosave file of the unsaved sheet
stays on the disk with that edit (the offer `Recover unsaved changes?` when the cell is next
opened on a display); with the autosave off there is no such file and the edit ends with
xschem, as the sentence says ("end without saving"). `xschem exit closewindow force` is NOT
that command with two tabs or windows: it closes the one it is called in and xschem stays
up with the other.

That refused Quit gives nothing up: a move under way in the tab the Quit is called in is
still in hand after the error (issue 2113's give-up stands at Quit's questions, which this
Quit does not reach; row W9, the join of the eleventh round).

What stays as it was: a Quit with nothing unsaved elsewhere ends (no raise); the question
about the tab or window the Quit is called in (a script's own `ask_save` answers it; the
real box still raises there, Open 1); a forced quit and `xschem exit` are never asked.

Proc: `quit_xschem` (`src/xschem.tcl`): one condition on its teardown line, and the block
that refuses before anything is asked. Suite:
`tests/headless/test_quit_without_display_2106.tcl` (rows W and R without a display, rows R
through the real end of a child xschem; rows D on a display).

## Limits

- Before this issue, without a display: a Quit called in another tab or window than the
  main one closed that tab, raised, and left the MAIN window's sheet standing with its edit
  (the raise alone kept it); a Quit called in the main window closed every other tab or
  window unasked, their edits with them (the autosave file of each stayed; none with the
  autosave off), and then raised. Both end the same way now: nothing closed, the sentence.
- The error is the saying: nothing else is written. Where xschem is started WITHOUT `--pipe`
  and its output is not a terminal (`xschem --nogui -q --script job.tcl > job.log 2>&1`) it
  detaches and sends both streams away (`cli_opt_detach` in `main()`, `src/main.c`): there
  neither this sentence nor any other error of a script is seen (older, for every error).
  Start such a job with `--pipe`, or `catch` the Quit and write what it says.
- The real box `Ask Save` cannot come up without a display: a Quit whose own window holds an
  unsaved edit raises `invalid command name "winfo"` AT THE QUESTION, before anything is
  saved, dropped or closed (Open 1). The suites answer the question with a stand-in. For a
  script: `xschem save` first, then `quit_xschem`; or `quit_xschem force`.

## Open (the user's to decide)

1. `Ask Save` without a display (older; not built). Today: the raise above, nothing lost.
   Options: leave it; or the box answers `Cancel` there with one sentence on the terminal
   (`... has unsaved changes and there is no display to ask on; nothing was closed`). The box
   is asked by every door that asks (the way up, File > `Open`, `Clear`), so the second
   option changes what each of them does in a script.
2. What a refused Quit without a display does. Built: it closes nothing and RAISES its
   sentence (a `catch` is told; a script without one stops at the Quit). The alternatives:
   close nothing, write the sentence as one line and return (the script goes on in a
   session it took for ended); or let such a Quit end xschem (each of those edits is then
   left in its autosave file, and lost with the autosave off).
