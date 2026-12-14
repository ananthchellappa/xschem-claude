# 2194 — The run entries of the ASE-L window write their line in the session log by the run key's rule

**STAMP:** `v1 claim=fixed tree=e167d3484 stamped=2026-12-12 fix=taken open=2`

Item WA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `a-run-asked-in-the-ase-l-window-is-not-written-to-the-session-log-as-the-run-keys-is`,
option `same` ("The ASE-L window's run entries, menu and strip alike, write their line by the
key's rule"; issue 2125, Limits). With it, a finding of the second reader of issue 2200: the
stop made by `Stop it and close` wrote no line. Receipt:
`doc/claude/left_1915_batch/receipts/R12-WA-fix.md`. Suite:
`tests/headless/test_ase_run_entries_write_run_line_2194.tcl` (its rows L, T and R read the
session log: they run under `tests/headless/run_suites.sh --logdir`).

## What a designer did and saw

In the ASE-L window, with the session log on:

- Simulation > `Netlist and Run` pressed while a run was under way was refused on the screen,
  and the log held the live line `ase::ui::do_run <session>`. Pressed with nothing running it
  started the run, and the log held the netlist's line (`xschem netlist <file>`) and no line of
  the run.
- Simulation > `Run` wrote its live line `ase::ui::do_run_existing <session>` taken or refused.
- The strip's `N&>` wrote the netlist's line when it was taken and nothing when it was refused;
  the strip's `>` wrote nothing at all.

So Tools > `Replay action log...` on such a log started a run for a press the session had
refused, and none for a press the session had made.

Why: the entries had no line of their own. The wrapper of every menu's pick writes the
entry's command when nothing else was written; the netlist's own line counted as "something
written", a refusal did not, and a strip button has no wrapper.

## What it does now

Each of the four entries writes its own line, by the rule of the run key (issue 2125):

- the press started the simulator: the live line, `ase::ui::do_run <session>` (Netlist and
  Run, `N&>`) or `ase::ui::do_run_existing <session>` (Run, `>`), once. (At first it came
  after the netlist's own line; since the repair pass below that line is not written at
  these entries.)
- the press started nothing (a run under way, a campaign under way, a design that cannot be
  reached, a block with unsaved edits on the way, a run that could not start): the comment
  `# refused: ase::ui::do_run <session>` (or `... do_run_existing ...`), in the log file alone,
  so that the Command window's last line is still the refusal's sentence.

A replay of such a log starts the runs a session opened on a state view started and no
other: measured by giving the parts of a session's log again in a second xschem (rows R1 to
R3 of the suite). In a session started by Tools > `Launch ASE-L` no run is replayed: the
repair pass below.

The door's name typed alone in the Command window is written the same way (row T1).

**The box about a run under way** (issue 2200: Ctrl+W on a bench whose run is under way, File
> `Quit Xschem`, the main window's close button): `Stop it and close` now writes, for each run
of an ASE-L session that it stops, the line Simulation > `Stop` writes
(`ase::ui::do_stop <session>`), once, before whatever the close writes. A replay of a log in
which the run was started by one of the four entries above stops the run it started (row R4,
with a control: the same part without that line leaves the run under way).

**The strip's `!`** writes that same line, once, where it stopped a run (it wrote none: with
the strip's run buttons now in the log, a replay would have let a run go on to its end that
the session had stopped). Simulation > `Stop` had the line from the menu's wrapper and still
writes it once (rows L5 and L5b).

`ase::ui::run_entry_logged` (new) writes the line for `ase::ui::do_run`,
`ase::ui::do_run_existing` and `ase::ui::do_stop` through `ase::ui::run_line_logged` (new, the
one writer of a live line, of `# refused:` and of `# not replayed:`), which the run key
(`ase::ui::run_for_window`) and the box (`ase::ui::runquit_answer`) use too.

**13 December 2026 (issue 2257, the third repair pass and the last pass).** The run and
the stop of a session named `(unsaved)` are live lines now, written under a name of their
own: `ase::ui::unsaved_session_did <entry> <session>` (`<entry>`: `do_run`,
`do_run_existing`, `do_stop`). That line starts nothing and stops nothing by any road (a
replay, a `source`, typed by hand) and says one sentence where the comment `# not
replayed: ...` said nothing; an xschem of before does not know the name and stops its
replay there. Every other session keeps `ase::ui::do_run <session>` and its like, which
a replay holds at the door (it starts no simulation and stops none). A replay holds
Netlist > `Recreate` too (the user's answer of 13 December 2026): its live line given
again writes no netlist and says a sentence. Netlist > `Recreate` of a session named
`(unsaved)` is the comment still, its reason now `a log writes no netlist of a session
named (unsaved)` (rows U4, L10, L12, L0, R2 to R8 and R10 of the suite were turned: U4,
L10 and L12 hold the new name, R10 holds that no netlist is written).

## The repair pass (after the second reading)

The rule over it, ruled at the plan: a replayed log must never start, stop or overwrite a run
the session did not; where the log cannot say what the session ran, the line is a comment.
The second reader's measurements are in `/home/analog/gbs15/driver/verify13_WA1.md`.

1. **In a session started by Tools > `Launch ASE-L` the runs are not replayed.** Such a
   session is named `<library>/<cell>/(unsaved)`, and the state loaded into it (Session >
   `Load State`) is not a line of the log. Given again, `ase::ui::do_run <that>` ran the
   DEFAULT setup in the default folder and wrote six files over what stood there. Every entry
   of such a session that does its work (Netlist and Run, Run, the strip's buttons, the run
   key, a Stop that stops a run, the box's stop, Netlist > `Recreate`) now writes
   `# not replayed: <the line>: this session's setup is not in the log`, in the file alone.
   It stays so until the loaded state is itself a line of the log (a card of the third
   batch). A session opened on a state view keeps its live line. Rows U4, L10, R5.
2. **The netlist's own line is not written at an ASE-L entry** (Netlist and Run by the menu,
   the strip and the key; Netlist > `Recreate`). `xschem netlist <file>` holds a path and no
   design: given again with another sheet in front it wrote THAT sheet's netlist into the
   session's file, and a later run simulated it under the bench's name. The entry's own line
   makes the netlist from its own design: `ase::ui::do_run <session>`, and for Recreate
   `ase::ui::do_netlist_recreate <session>`, written where the netlist was made. A replayed
   Netlist and Run writes the netlist once. Rows L1, L8, L9, R2, R6.
3. **Simulation > `Stop` and the strip's `!` with nothing running** write
   `# refused: ase::ui::do_stop <session>` and no live line: given again after the run's own
   line, the live line stopped a run the session had let end. Rows L5b, L5c, R7.
4. **The run key's line names its session.** Where the key started the run its line is
   `ase::ui::do_run <session>`, the line of the entry that does what the key did; a refused
   press is still `# refused: ase::ui::run_for_current`. The key's own name holds no session
   and its work is done later: given again with another bench's tab in front it ran THAT
   bench, and a stop's line after it found nothing to stop. Rows LK, R8; the rows of the
   key's own suites that read the old line are turned (the receipt names them).
5. **A line that names no open session** (`ase::ui::do_run`, `ase::ui::do_run_existing`,
   `ase::ui::do_stop`) says `ase: no ASE-L session named <session> is open in this xschem;
   the line was not carried out.` and starts nothing; it said that the schematic could not
   be found in the libraries, or nothing. Row U3.

## The last pass (after the closing read)

The closing reader's measurements are in `/home/analog/gbs15/driver/verify13_WAc.md`; the
rule over the item stands, and adds: a replayed log never writes a netlist of another bench
into a session's file.

1. **A pick of the session window's own entry that lands inside the run key's work**, in a
   session named `(unsaved)`: the pick is the comment `# not replayed: ...` (the menu's
   wrapper wrote its live line there, and a replay ran the default setup). For a session on
   a state view that live line is right and stays (row L9 of `test_run_key_log_line_2125`).
   Rows L12, R9.
2. **A Netlist and Run that wrote its netlist and was then refused** (a refusal said when
   the deck is made: pole-zero under `klu`) leaves the line of what was done,
   `ase::ui::do_netlist_recreate <session>`, live, in the file alone (the refusal's sentence
   stays the Command window's last line), then the comment of the refused press. A replayed
   `Run` after it finds the netlist the session's `Run` found. By the menu, the strip and
   the run key. Rows L13, R10.
3. **`ase::ui::do_netlist_recreate` given a session that is not open** says the one sentence
   of point 5 of the repair pass, as the other three doors do. Row U3.
4. **A refused Netlist > `Recreate`** (a run under way, a campaign, a design that cannot be
   reached, a netlist that cannot be written) is `# refused: ase::ui::do_netlist_recreate
   <session>`: no live line, and a replay writes no netlist where the session wrote none.
   Rows L14, R11.
5. **The campaign's netlist and the export's netlist leave no bare line** (`xschem netlist
   <file>`): the campaign's named the session's file, and given again with another bench in
   front it put that bench's circuit there; the export's named a temp folder of its own, and
   a replay made that folder again. No line is made up for them. Rows L15, R12.
6. A netlist that cannot be made passes the engine's error on whole (its code and trace).

## Limits

- **The run key's refused presses are not changed**: their comment is
  `# refused: ase::ui::run_for_current` (issue 2125). A taken press names the session since
  the repair pass.
- **A log written before the repair pass replays as it did**: the netlist's live line still
  writes the netlist of the sheet in front into the file it names, the key's old line still
  runs the bench in front, a live stop's line after a run that ended still stops the
  replayed run.
- **A session found again by its name is not proved to be the one that ran**: a replay runs
  whatever setup stands under that state view's name in the xschem it is given to.
- **A typed line of several commands keeps its live line in an `(unsaved)` session too**
  (issue 2171's rule): given again, it presses its door. (A refused Netlist > `Recreate` is
  a comment since the last pass.)
- **A replay does not repeat a campaign or an export**: `Run Campaign`, `Re-run Point` and
  Tools > `Export for Optimizer…` have no line of their own in the log, and since the last
  pass their netlist leaves no bare line either. (The convergence aid makes no netlist at
  all: it reads the file. Find in design's netlist never reached the log.)
- **A call of `ase::netlist` typed in the Command window or made by a script** still leaves
  the netlist's own line, with the hazard of point 2 of the repair pass.
- **A session kept by Session > `Save State As` is still named `(unsaved)`** in this xschem:
  its lines stay comments until it is opened again on its state view (the safe side; a card
  of the third batch).
- **A state view that is really called `(unsaved)`** is taken for such a session: its lines
  are comments with a reason that is not true of it (the safe side: nothing is replayed).
- **With no display none of the sentences of these doors is printed** (older: the notice
  channel; a card of the third batch).
- **With two ASE-L windows on one design** the key's line names the session the key ran
  (the one used last).
- **The close's line after `Stop it and close` with two tabs** can close the other bench's tab
  at a replay (older; the line of a tab's close belongs to item R part 2 of this batch).
- **A typed line that holds more than the door** (`set x 1 ; ase::ui::do_run <session>`, a
  `source` of a file that calls the door, a proc that calls it) keeps the line the Command
  window writes for it, live and whole, as before: a typed line that did work first is never
  turned into a comment (issue 2171; row T2). Refused there, the line is still live, and a
  replay presses the door again.
- **A log written before this issue replays as it did**: its bare live lines press the door
  (row L0). A press made inside a replay writes no line into the session's own log.
- **`Run Campaign` and `Re-run Point` were not read or changed** (the card names the run
  entries of the session window).
- **A stop of the session's campaign** (Simulation > `Stop` while a campaign runs) is as
  before at both stop doors.
- **A replay does not wait for a run** (issue 2195): two taken presses in one log replay as
  one run and one refusal when the first run is still under way; the replay says how many.
- **The stop's line after a run the RUN KEY started** did not stop that run at a replay
  (the key's work was done after the replay's next lines): cured by point 4 of the repair
  pass for logs written from now on.
- **Only a run of an ASE-L session gets the stop's line at the box**: a run of the editor's
  own Simulate button and a run that no session window answers for are stopped by the box
  as before, with no line (they have no `Stop` entry whose line it could be).
- **The close of the one sheet of the main window writes no line** (older; issue 2200): after
  `Stop it and close` at Ctrl+W there, a replay stops the run and leaves the bench open.
- A press whose work ends by an error before its verdict: the menu's wrapper writes
  `# failed: <the entry's command>`, as before; the strip's buttons write nothing.

## Open

1. The word of the comment, `# refused:`, is the run key's (issue 2125, Open 1): still open
   there, and now used at four more doors.
2. The runs of a session started by `Launch ASE-L` are not replayed until the state it
   loads is a line of the log (a card of the third batch). The words of the comment,
   `# not replayed: ...: this session's setup is not in the log`, are ruled at the plan.
   (The former point, the run key's line before a stop's line, is answered and built:
   point 4 of the repair pass.)
