# 2193 — Escape of a thing whose start is a line of the session log writes the line that gives it up

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=3`

Item RB of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `four-older-places-where-the-session-log-does-not-replay-a-thing-in-hand-as-the-
session-had-it`, answered by the user on 2026-12-10 with `three` ("Repair three: Escape of a
thing whose start is a line writes a line that gives it up"). First written down in issue
2117, Limits and Open 3. The receipt is `doc/claude/left_1915_batch/receipts/R12-RB-fix.md`;
the probes and their logs are in `/home/analog/gbs15/R13/RB/`. Suite:
`tests/headless/test_escape_gives_up_a_started_line_2193.tcl` (registered, both lists; most of
its rows read the session log and run with `--logdir`).

## What a user did and saw

A device clicked, Ctrl-c; `xschem paste` typed in the Command window: the copy hangs on the
pointer. Escape: the copy is gone. The session log held

    xschem select_at 350 0
    xschem copy
    xschem paste

and nothing for the Escape. Tools > `Replay action log...` on those lines ended with the copy
still on the pointer; the next click put it down, one device more than the session had. The
same for `xschem place_text`, for `xschem place_symbol <cell>` typed there, and for Edit >
`Paste`.

## What it does now

An Escape that gives up a thing whose start is a line of the log writes

    xschem abort_operation 1

after it. The log's lines given again take the thing in hand at its line and give it up at
this one: the replay ends where the session ended, with nothing on the pointer. The line
takes the ONE thing in hand: with `xschem wire 2000 2000 2100 2000 ; xschem paste` typed as
one line (or a file of those two lines run by a typed `source`), the wire stays and the copy
goes, in the session and in the replay. The `1` keeps the selection as it is, which is what
Escape did there.

The rule is the one `u` has had since issue 2117: whether the start of the thing in hand is a
line of the log is asked of the log's own writers (`hand_start_in_log()`, src/save.c), for a
paste, a text, a symbol and a pin being placed (`xschem add_sch_pin -place` typed there). A
thing taken by its key (Ctrl-v, `t`, Shift-I) or by a script's command has no line for its
start, and its Escape writes none, as before: that replay has nothing in hand. The line is
written once: a second Escape, and an Escape with nothing in hand, write nothing. `u` on such
a thing writes `xschem undo` as before, and no second line.

What Escape DOES is unchanged: only the line is added (`escape_terminal()`,
src/callback.c).

**A competing command gives the thing up with the same line** (item U of the second batch;
before, a limit of this issue: measured by the second reader of item RB). With a copy, a
text or a symbol asked in the Command window in hand, the key of another command drops it:
`w` says `Wire: pending paste abandoned` (or `pending placement abandoned`), and so do a
line, a rectangle, a polygon, a text, an arc, a circle, a snap wire, a zoom box, a netlist,
a symbol, a net label, a second paste and the other commands that come through the two gates
(`leave_merge_for()`, `leave_placement_for()`, src/callback.c). The gates wrote nothing, and
the log given again ended with the thing still on the pointer. Now a gate that gives up a
thing whose start is a line writes `xschem abort_operation 1` too, once, before the command
that asked goes on; the Delete key with such a copy in hand (`paste_in_hand_given_up()`)
does the same. A command that is itself a line of the log (`xschem place_text` typed with a
typed copy in hand) is still written, after the gate's line. A thing taken by its key writes
none here either. `u` and `U` come through the same gates and keep their own line (`xschem
undo`, `xschem redo`), which gives the thing up in a replay by itself: for them the gates
write nothing (the `undo` arm of `run_core()`, src/scheduler.c).

**A click made just before the line was typed** (the repair pass; the second reader's F1). A
click's `xschem select_at` waits for the next line of the log, and the Command window's
writer did not write it first: with V1 clicked and then `xschem paste` typed, the log held
`xschem paste` and THEN the click. Given again, the click ran with the copy in hand, its
unselect put the copy down on the sheet, and the line that gives the copy up found nothing:
one device more than the session, with no word (the same for a text, a symbol and a pin;
and V1 clicked, `xschem move_objects 100 0` typed, moved nothing in the replay). Now the
writer of a typed line writes the held click first (`log_action_noecho()`, src/util.c). The
typed line is still written after its command ran (a line that fails is its `# failed:`
comment, row H-failed), and a `descend` typed there still takes the click into its own line
(`tests/headless/test_descend_log_absorb.tcl`). One case is not written first: a typed
`xschem select_at x y` holds its own line, and a held line that IS the line the writer is
about to write is dropped, so the typed line stands once (the last pass; rows L4 and L4b of
`tests/headless/test_log_pickup_and_clicks_2225.tcl`). The Command window's pane shows the
click's line AFTER the typed line; the log has it before.

## Limits

- **The Escape key** (and the Escape that a placement form hands on), the gates of the
  competing commands and Delete with a copy in hand write the line. A thing given up by a
  door that replaces the sheet, or by a refused Escape in a window that is busy (a form up:
  the thing stays in hand, no line; row Z7), is as it was.
- **Doors that give a thing in hand up and still write no line** (found by a grep of every
  caller of `abort_operation()`, `abort_placement_preview()` and `abort_pending_merge()`;
  none was driven for this issue): a placement form that is closed while its thing is in hand
  (`ciform::abort_if_placing`, `addpin::abort_if_placing`, `addlabel::abort_if_placing` and
  the Cancel of the file dialogs run `xschem abort_operation` themselves, and a command a
  form runs is no line of the log); the entry `Abort command` of the right-button menu;
  a copy taken from another xschem whose selection is cleared there. Where the start of such
  a thing is a typed line, the replay ends with it on the pointer.
- **Delete with a text or a symbol in hand** is no give-up at all (older, measured for this
  issue's turn; the second reading measured it further): the thing goes, its bits stay up
  (`ui_state` 1056 for a text, 8224 for a symbol, nothing selected, nothing on the pointer)
  until the next Escape OR the next click, and that click is lost: it clears the bits and
  selects nothing. The log holds `xschem delete`; given again it ends as the session does
  after that Escape. Not cured here (a card of the driver's).
- **A typed `xschem wire gui`, `xschem line gui` or a typed move given up with Escape** still
  leaves its start in the log and no line for the Escape: the replay ends with the command
  waiting. These are not "things in hand" of the rule above; the card's fourth thing (the same
  with `u`) is not built either.
- **The other three things of the card are not built**: the selection after a paste by its
  keys is given up (the line that lets a selection go: issue 2117, Open 1, and issue 1620);
  Shift-u with a copy on the pointer (`xschem redo`); `xschem wire gui` typed, then `u`.
- **A log written before this issue** has no such line and is run as it was: it ends with the
  copy on the pointer (row O1).
- **`xschem abort_operation 1` met by a replay that has nothing in hand** takes nothing away
  and keeps the selection (row O3).

## Open (the user's to decide)

1. The first thing of the card (the line that lets a selection go) waits for the ruling of
   issue 1620, the user's by name.
2. The second and the fourth thing of the card (Shift-u with a copy on the pointer; a typed
   `xschem wire gui` given up by `u` or by Escape) are filed and not built: the user chose
   `three`.
3. A text or a symbol asked in the Command window and then PUT DOWN with a click is in the
   log twice: the typed start (`xschem place_text`, `xschem place_symbol <cell>`) and the line
   of the drop (`xschem text ...`, `xschem instance ...`). Measured: a replay of such a log
   ends with one text or one device more than the session and a second one on the pointer. A
   paste asked there and put down replays right (`xschem paste`, then `xschem paste <dx>
   <dy>`). Older; not on this card. Options: leave it; or the drop of a thing whose start is a
   line writes the line that puts the thing in hand down (the same rule as this issue's).

## Suite

`tests/headless/test_escape_gives_up_a_started_line_2193.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows E (typed: a paste, a text, a symbol, a pin; `escape_deselects`
on; what is done after the Escape; Edit > `Paste`; one line of two commands; a typed
`source`), K (taken by its key: no line), Z (three Escapes, `u`, put down, nothing in hand,
two things in a row, a wire, a busy window), H (a click held before the typed line: a
paste, a text, a symbol, a pin, a typed move, a line that fails), T (two tabs: each Escape
answers for its own tab's thing in hand), O (a log of before; the line with nothing in hand),
U2193-C (a competing command: a typed copy, text and symbol against `w`, Shift-L, `r`,
Shift-P, the Arc, Circle, Snap wire and Zoom box commands; the key `t`; Delete; a typed
command; a thing taken by its key; `u` and `U`), each read at the end of the log given
again. Rows O run on every arm; the others read the session log and run with `--logdir`.
