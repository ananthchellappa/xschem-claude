# 2117 — A copy on the pointer that `u` gives up is a comment in the session log, unless the paste's start is a line there

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=4`

Item F of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`copy-on-the-pointer-given-up-by-u-is-logged-as-an-undo-and-a-replay-takes-an-edit-back` of the
round's decision page, answered by the user on 2026-12-09 with `log-it-right` ("Write the
give-up of a pasted copy as the comment the other gestures get. A replay then ends on the
session's sheet. The cure has to tell a paste taken by its key from one given as a command").
First written down as defect card G9 of the tenth round and in issue 2045, Limits. The receipt
is `doc/claude/left_1915_batch/receipts/R11-F-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R11/F/`. Suite: `tests/headless/test_thing_in_hand_given_up_by_u_2117.tcl`
(registered, both lists; its rows read the session log and run with `--logdir`).

## What a user did and saw

A wire drawn (`w`, two clicks, Escape). A device clicked, Ctrl-c, Ctrl-v: its copy hangs on the
pointer. `u`: the copy is given up and the wire stays, as it should. The session itself was
right. Its log (the file named in the title of the Command window) had gained

    xschem wire 1000 -300 1100 -300
    xschem select_at 350 0
    xschem copy
    xschem undo

with no line for the paste, and the press of `u` as a plain undo. Tools > `Replay action
log...` on those lines took the wire back: three wires where the session has four.

Measured before the cure, the same happens for a text taken in hand by its key (`t`), for a
symbol (Shift-I, the Insert key), for the three entries of the right button's menu (`Insert
symbol`, `Insert text`, `Paste clipboard`), for the toolbar's buttons `Paste`, `Insert Text`
and `Insert Symbol`, and for a script that calls `xschem paste`,
`xschem place_text` or `xschem place_symbol` itself: none of them writes a line when the thing
comes in hand, and each `u` was written as `xschem undo`.

Asked in the Command window (`xschem paste` typed there) or picked in a menu of the menu bar
(Edit > `Paste`, Tools > `Insert text`), the thing has its line in the log; the replay then has the copy in hand at that line, and the
`xschem undo` that follows gives it up there too. That road replayed to the session's sheet
before, and still does.

## What it does now

The press of `u` that only gave up a thing in hand is written by asking one question: is the
start of that thing a line of this log?

- **It is not** (Ctrl-v; `t`; Shift-I; the right button's menu; the toolbar's buttons; a
  script's own command): the
  press is written as the comment the other gestures get,
  `# undo: what was begun is given up, no edit is taken back`. The log given again leaves the
  session's sheet: the wire stays.
- **It is** (typed in the Command window, picked in a menu of the menu bar, a key whose
  command is
  written to the log): the press stays `xschem undo`, and the replay gives the thing up at
  that line, as before.

In the user's form (the start line on `tb_bandgap`, a copy of the settings, off screen): a wire
by the keys, the block clicked, Ctrl-c, Ctrl-v, `u`. The log gained `xschem wire ...`,
`xschem select_at ...`, `xschem copy` and the comment; given again it leaves 12 wires, as the
session had.

A log written before this change replays as it did: its `xschem undo` is a plain undo.

## The cause

The `undo` arm of `run_core()` (`src/scheduler.c`) decided by the KIND of thing in hand: a move
or a copy taken by its key got the comment (issue 2045); a paste, a symbol, a text or a pin
kept `xschem undo`, on the reading that their start is always in the log. By the key it is not.

Now the log's own writers answer. `undo_gesture_note()` (`src/save.c`), which every thing that
comes in hand already calls, notes the start (`hand_start_note()`). The wrappers that write a
command's line do so right after the command returns, before any further event of the user:
so a line written by `log_action()` or `log_action_noecho()` (`src/util.c`) while the note is
fresh is the line of that start (`hand_start_line()`), and the first key, click or pointer
move that reaches `callback()` (`src/callback.c`) ends the fresh time (`hand_start_event()`).
The `undo` arm asks `hand_start_in_log()`.

## The repair pass (second reading, 10 December 2026)

- **The note is the window's.** The first cut kept one note for the whole program: a thing
  taken in hand in a second tab took it, and the first tab's `u` then wrote the comment for a
  paste whose start IS a line of the log; given again, that log ended with the copy on the
  pointer (the reading's road `TT1`; before this issue that replay was right). The two flags
  are now fields of the window's context (`hand_start_fresh`, `hand_start_logged`, beside
  `gest_undo_kind`): each tab and window answers for its own thing in hand (rows TT1, TT2).
- **A text that is a comment as a whole is never the start's line** (a `#=` report that the
  Waveforms window writes from a timer, a `# failed:` or `# declined:` line): with Ctrl-v and
  `u` pressed and the pointer not moved between them, such a line made the press `xschem undo`
  and the replay one edit short (rows Z3, Z6, Z7, Z8). The rule as built after the closing
  reading (`log_text_is_comment()` in `src/util.c`, asked by `log_action()` and
  `log_action_noecho()`): a text is NOT the start's line only when it has a line that starts
  with `#` (after blanks and tabs) and every other physical line of it is blank. Any text with
  one live line is the start's line. The first cut of this pass read the text's first
  character alone: two lines put into the Command window as one text, a comment and then
  `xschem paste`, were then not the paste's start, `u` wrote the comment, and the log given
  again ended with the copy on the pointer and one device more than the session (the closing
  reading's roads `COMMENT-first`, `REAL-comment-first`; rows C-comment-first and
  C-comment-first-key, red before the last pass).
- **A line typed in the Command window, or a menu's pick, begun AFTER the thing came in hand
  is its own line**: where they begin (`xschem log_action -reset`, before their command runs)
  the wait for the start's line is closed, as a key, a click and a pointer move close it. A
  `xschem paste` typed there still counts: its note comes during the command, its line after
  it (rows C-paste, C-text, C-symbol, C-menu unchanged; rows Z4, Z5 for the new cut).
- **The run key's late line is its own line too** (the join of the eleventh round with issue
  2125). The line of a press of the run key that started the run is written by the work the
  press left for the editor's next idle moment, not inside the press. With Ctrl-v typed
  between the press and that work, the pointer not moved, that live line was taken for the
  line of the copy's start: `u` wrote `xschem undo`, and the log given again took back the
  edit the session had kept. The work now closes the wait before it writes its line
  (`ase::ui::run_key_logged`: `xschem log_action -reset`). Row F2117-Z10, red before
  (`{1 1 0 1 0 0}`: `xschem undo` among the lines, the replay off the session's sheet).

## Limits

- **The selection.** Ctrl-v drops what was selected, and no line says so. After a paste by its
  keys is given up (by `u` or by Escape) the session has nothing selected, and the replay still
  has the device that `xschem select_at` selected. The sheets are the same. Older; Open 1.
- **`U` with a copy on the pointer** gives the copy up and is written as `xschem redo`, as
  before. In a replay that line makes a step again if one can be made again there. Older;
  Open 2.
- **Escape.** A thing asked in the Command window and then given up with Escape leaves its
  start in the log and no line for the Escape: the replay ends with the thing in hand. Older
  (the same for a typed `xschem wire gui`); Open 3. Since issue 2193 the Escape of a paste, a
  text, a symbol or a pin whose start is a line writes `xschem abort_operation 1`; a typed
  `xschem wire gui` given up with Escape is as it was.
- **A typed `xschem wire gui`, `xschem line gui` or a typed move, given up by `u`:** the start
  is a line of the log and the give-up is the comment of issue 2045, so the replay ends with
  the command still waiting. Not changed here; Open 4.
- **With the undo switched off, or when something else moved the undo list while the thing was
  in hand,** `u` does not give the thing up on its own (issues 1976, 1977): the press is a real
  undo and is written as one, as before.
- **A line written by code, with the pointer still.** A line that is not a comment and that
  some code writes to the log on its own (not a typed line, not a menu's pick, not a key or a
  click) between the thing coming in hand and the next event of the user is still taken for
  the start's line, and the press is written as `xschem undo`, as before this issue. The two
  writers the second reading found are closed (see "The repair pass" above). One more is
  known in this round, outside this item: the run key's line of the round's item G is written
  from an idle call, later than its press (the receipt's `## Join` says what the merged copy
  must run).
- **A text is read line by line, nothing cleverer.** A comment's line that ends with a
  backslash is not followed, so the line after it counts as live (the text is then the
  start's line: the behaviour before this round). A typed text of several lines that FAILS is
  written as `# failed: ` and the text: its second and later lines are live lines of the log
  (older), so that text counts too.
- **A text sent to the port** is evaluated and written to the log as one text by the socket's
  reader, through the same two writers: the same rule holds for it. By reading; not driven.
- **The word that closes the wait is `xschem log_action -reset`,** which every door that
  begins a command calls first (the Command window, the menus, the palette, the library
  browser's open, a line on the pipe or the port). The Waveforms window's report (a `#=`
  census written from a timer) calls it too. Should that timer fire in the instant between
  a typed command putting a thing in hand and that command's line being written, the line
  would not count and the press would be the comment (that replay ends with the thing in
  hand). A typed command does not run the event loop between the two; no road to it is
  known, none was measured.

## Open (the user's to decide)

1. Should the give-up of a paste by its keys also write what the paste did to the selection
   (one line that unselects)? It would make the replay's selection the session's. The open
   ruling about logging `xschem unselect_all` for internal callers is the same ground.
2. Should a `U` that only gave something up be a comment too?
3. Should an Escape that gives up a thing whose start is in the log write a line that gives it
   up in a replay? (Answered on 10 December 2026 with the card's `three`: built, issue 2193.)
4. Should a `u` that gives up a command typed in the Command window stay `xschem undo`, as it
   now does for a paste, a symbol and a text?
