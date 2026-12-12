# 2169 — A quit line met by the replay of the session log asks as File > Quit Xschem does

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=3`

Item C of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`a-session-log-given-again-whole-closes-xschem-over-unsaved-edits`, option `build` ("A quit
line met by Tools > `Replay action log...` asks as File > `Quit Xschem` does"). Found at the
rehearsal of the eleventh round's look cards (part b, F3). The receipt is
`doc/claude/left_1915_batch/receipts/R12-C-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R12/C/` (`c2.tcl`, `p2/`).

## What a user did and saw

A session that ends writes its end as the last line of its log. Measured, one session per
door, on the code before this issue:

| the session was ended by | the log's last line |
|---|---|
| File > `Quit Xschem` | `xschem exit closewindow force` |
| the main window's close button | `xschem exit closewindow force` |
| Ctrl-q | `xschem exit closewindow force` |
| `quit_xschem` typed in the Command window | `xschem exit closewindow force` |
| `xschem exit closewindow` typed in the Command window | `xschem exit closewindow force` |
| `exit` typed in the Command window | `exit` |

Start xschem again, draw a wire (the title shows the star), Tools > `Replay action log...` and
that log, whole. Measured before this issue:

- one tab: **xschem ended at once, exit status 0, no question.** The edit was in no window any
  more; with the autosave on its autosave file was left beside the cell. The same with the log
  that ends in a typed `exit`.
- two tabs, each with an edit: the line **closed the tab in front by force**, its edit with it
  (the autosave file left), xschem stayed up on the other tab, and the Command window said
  `# replayed action log {...}`.

## What it does now

While Tools > `Replay action log...` runs a file, a quit line (`xschem exit closewindow force`,
or `exit`) is carried out as File > `Quit Xschem`: every question of issue 1978, once.

- Nothing unsaved: xschem ends, as before.
- An unsaved edit: the box `Ask Save` comes, once (`Schematic "bench.sch" has unsaved changes.`
  / `Save changes before quitting?`). `Yes` saves and ends xschem; `No` drops the edit with its
  autosave file and ends xschem, as at File > `Quit Xschem`.
- `Cancel`: the replay stops at that line, the lines after it are not run, the sheet, its
  edit, its mark and the autosave file are as they were, and the Command window says:

  `# replay stopped at the quit line of {<file>}: Quit was not carried out, xschem stays open; the lines before it have been applied`

  The door answers 0 to a script. By reading, not measured: the same is said whenever the
  Quit leaves xschem open for another reason (a save that cannot happen, the box of a
  simulation under way).
- Two tabs, or two separate windows: each sheet with an edit is asked about as File > `Quit
  Xschem` asks; `Cancel` leaves both with their edits and autosave files.
- The question is asked once: what the Quit itself runs to end xschem is not asked again. The
  next File > `Quit Xschem`, and the same log given a second time, ask again.
- A line `xschem exit closewindow` WITHOUT `force` in a file (typed by hand) asks its own box,
  as before, and nothing more. A line `quit_xschem` in a file (typed in a session and cancelled
  there, it stays a line of the log) asks as that Quit does, once, and not again at its end.

Without a display no box can come up, so the quit line is NOT asked about there: it runs as
written and xschem ends at it, as before this issue (what Quit itself does without a display
is issue 2106's ground and nothing of it is changed). Measured in a second xschem, started
with `-q` and without, the same before and after this issue (rows N1 to N6):

- nothing unsaved, or an unsaved edit in the window: xschem ends at the quit line, status 0;
  nothing after that line runs; no run stands. The saved file is as it was, and the autosave
  file of the edit (`tb~.sch`) is LEFT beside the cell, as the forced end always left it.
- the edit in another tab: the line closes the tab in front by force, the other tab stands
  with its edit, the lines after the quit line run and the door answers 1.
- nothing is written on the terminal by the door; the words `invalid command name "winfo"`
  are not said.

Only a line of the file asks. An `exit` run by a timer, a binding or a proc of xschem while
the door runs a file is the real command with its status word and raises no box, with an
unsaved edit too: a suite's watchdog (`exit 124` from a timer) ends its run with 124 (rows
X1, X2); an `xschem exit closewindow force` run by a timer ends xschem as it always did (row
X5). The stand-in tells by the frame of its caller (`info frame`: a command of a sourced
file whose file is the log the door runs); where that cannot be told, the real command runs.

Procs: `replay_action_log_run`, `replay_quit_line`, `replay_quit_of_file`, `replay_quit_arm`,
`replay_quit_disarm` (`src/xschem.tcl`); the branch `exit` of `scheduler()` (`src/scheduler.c`).
Suite: `tests/headless/test_replayed_quit_line_asks_2169.tcl` (rows Q and T on a display, W
without one, N a second xschem without a display, X a second xschem on the display).

## Limits

- Only the door asks. A log given to `source` or to `replay_action_log` by a script, and a
  script's own `xschem exit closewindow force`, end xschem as the line says (Open 1).
- Without a display nothing is asked (above): an unsaved edit of the session the log is given
  to is dropped at the quit line as before this issue, its autosave file left beside the cell.
- A typed `exit <n>` met by the door on a display ends xschem with status 0, not `<n>` (the
  Quit's own end).
- A proc DEFINED IN the replayed file that runs `exit` is taken for a line of the file and
  asks (measured by the closing reader). A file given to `replay_action_log` or `source` by a
  line of the door's file is another file: its quit line runs as written (Open 1's ground).
- Three shapes where "only a line of the file asks" does not hold as it reads (measured by
  the closing reader; none is a line a session writes):
  an `exit` written with `uplevel #0` as a line of the file runs as written and asks nothing;
  a proc of the file run by a TIMER while a line waits asks, and `Cancel` there ends in Tk's
  box `Application Error`;
  `catch { exit }` in the file asks, and after `Cancel` the door says `replayed`.
- A tab closed by hand writes no quit line: File > `Close schematic`, and `xschem exit
  closewindow force` typed in the second of two tabs, both write `xschem new_schematic destroy
  <tab>` (measured by the second reader). So card 3 below is met only when the quit line of a
  session's END is given to a session that has several tabs or windows.
- The sentence goes the door's own older way, the Command window. Where there is none (no
  display; after this repair no quit sentence is due there) the door's answer 0 tells a
  script that a replay stopped. Whether the door should also write on the terminal is issue
  1619's Open 4, the user's; nothing of it is settled here. With the Command window closed
  the sentence goes into its pane, unseen until it is raised (older, issue 1619, Open 4).
- WHAT THE NEW SESSION'S LOG HOLDS (measured at the join with issue 2171, each case in a
  fresh xschem by the typed `replay_action_log_run <file>` and by Tools > `Replay action
  log...`, the file's lines drawing a wire before its quit line; row X6). `Cancel` at the
  question: the door says its sentence and answers 0; it does not raise to its wrapper, so
  the line that did the work stays LIVE in the log (`replay_action_log_run <file>` with its
  answer `#= 0`; `replay_action_log_dialog` for the menu), not a `# failed:` comment. A
  replay of THAT log runs the file again and asks the Quit's question again. The Quit goes
  through: xschem ends inside that line, before its wrapper writes it, and the Quit's own
  line is not written from inside a replay: the log holds NEITHER line, so a replay of it
  neither draws the wire nor ends xschem. That is older (before this issue the quit line
  ended xschem at once and the log held nothing of it either); the join's open card JD-O1.
- Not measured here: a simulation under way; a second replay started while the form `Save
  State` of the first replay's Quit is up. They are File > `Quit Xschem`'s own roads (issues
  1978, 1979, 1998, 2051). An unsaved ASE-L session at the quit line was measured by the
  second reader (the door and File > `Quit Xschem` alike, Cancel and No).
- Since issue 2233 the session's log holds the line under way, written first, where the
  Quit of a replayed quit line ends xschem (for the menu's replay: `replay_action_log_run`
  with the file the chooser gave); the Quit's own line is still not written. This answers
  the open card JD-O1 of the first batch's join.

## Open (the user's to decide)

1. OPEN. `replay_action_log <file>` typed in the Command window (the way before the door
   existed) and `source <file>` still end xschem at a quit line with no question. Options:
   `ask` (the typed proc asks as the door does), `leave` (a script's road ends as written).
2. CONFIRM. A typed `exit` at the end of a log is taken for a quit line like the others.
   The alternative: only `xschem exit closewindow force` asks, and a log that ends in a typed
   `exit` still ends xschem unasked.
3. CONFIRM. With several tabs open the quit line is a Quit of the whole session (every tab asked
   about, then xschem ends), where before it closed the tab in front by force and left xschem
   up. The alternative: the line asks about the tab in front alone and closes only that tab.
