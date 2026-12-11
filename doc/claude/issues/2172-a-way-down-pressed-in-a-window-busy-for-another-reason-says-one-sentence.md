# 2172 — A way down pressed in a window that is busy for another reason says one sentence

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=6`

Item D of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`a-way-down-pressed-in-a-window-busy-for-another-reason-says-nothing` of the round's
decision page, answered by the user with `cure`. First written down as Open 1 of issue
2103 (its Limits, first point). Receipt:
`doc/claude/left_1915_batch/receipts/R12-D-fix.md`; probes and logs in
`/home/analog/gbs15/R12/D/`.

## What a user did and saw

Shift+B opens the dialog `Text input` and waits in it; the window is busy with that
command. With the dialog still up a way down is pressed: the key `e` or `i`, the context
menu's or the menu's `Push schematic` and `Push symbol`, or `xschem descend` typed in the
Command window.

Measured on the code before this issue (`/home/analog/gbs15/R12/D/logs/today_base.out`):
the keys did nothing and said nothing; the menu's entries and the typed lines did not go
down, said nothing, and left their live lines in the session log (`xschem descend
-fallback`, `xschem descend`, `xschem descend_symbol`), which a replay of the log, where
nothing waits, ran as a way down the session never made. Only a window held by a point of
a campaign had a sentence (issue 2103).

## What it does now

A way down pressed by a hand in a window that is busy for another reason is still not
entered (the answer is 0 and `xschem get descend_error` is `busy`, as before) and now says
why, by the rule of issue 2103:

- the status line, at every press:
  `Not going down: another command is under way in this window. Close its dialog or let it
  end, then go down again.`
- the Command window, once (and again only after a way down was next entered):
  `<Descend|Descend symbol>: not going down. Another command is under way in this window:
  close its dialog, or let it end, then go down again. Nothing was changed.`
- the session log: one comment of a door that was stopped, `# declined: xschem descend` or
  `# declined: xschem descend_symbol` (`door_stop_log()`), and no live line; a later press
  in the same stretch writes no line at all.

A window held by a point of a campaign keeps issue 2103's sentence; when the point has
ended and the window is still busy, this sentence is said.

In the user's form (the Cadence-style keys and menus) the way down is the Descend form:
Edit > `Push schematic` opens `Descend into <name>`, and its `OK` is the press. Before, that
press said `hi_descend: cannot descend into <name> (busy)` in the Command window and nothing
else. Now it says the sentence above, and with a display the raw line is no longer said
under it (`descend_refusal_said`, the rule of issue 1956; the same now under issue 2103's
sentence). When the window is free again and a way down is entered, the short form comes
off the status line if it still stands there (`descend_clear_error()`), so that the sheet
one level down does not read `Not going down`.

Where it is built: `descend_busy_other_say` (`src/xschem.tcl`) says the sentence;
`descend_busy_say()` in `src/actions.c` calls it when no campaign holds the window and
writes the comment; `descend_clear_error()` lets the whole sentence be said again after a
way down was entered. The arms of `descend` and `descend_symbol` in `src/scheduler.c` say
it only for the forms a hand's door uses: a walk of the hierarchy (`-stay`, `-own`, a
block by name with `-inst`, a sheet's number with a title word, `descend_symbol` with
`-inst`) goes through `descend_busy_say_walk()` and stays silent, since nobody pressed a
way down there.

## Limits

- Without a display the short form is only in `xschem get statusmsg` and the whole
  sentence goes to the Command window's stand-in, as for issue 2103.
- "Once" is per busy stretch that began after a way down was entered: a second stretch
  with no way down between says the short form in the status line only (row U4).
- The stock key `e` under ONE waiting dialog still opens the Descend form (older; Limits
  of issue 2110): the form's own doors then say their sentences.
- `hi_descend` in a window busy with TWO commands still says nothing for the target
  `current` (Open 1 of issue 2111, as the user left it).
- The line stays in the status line after the dialog is closed, until something else is
  said there or a way down is entered; it carries no cause mark, so item E's rule that
  takes a refusal's line down when its cause is gone (`statusmsg -refusal <cause>`) does
  not know it. The receipt's `## Join` names the one line to change (finding F1).
- The short form asks 799 pixels in the user's font; the status line's label was 874
  pixels wide at the user's saved window size (the main window 1307 wide): in a narrower
  window its end is cut. Issue 2103's short forms are shorter.
- Without a display the raw line `hi_descend: cannot descend into <name> (busy)` is still
  said (there it is all the Command window's stand-in gets from the form's road).

## Open (the user's to decide)

1. (confirm) Only a hand's door says the sentence; a walk of the hierarchy that meets a
   busy window stays silent. The alternative: every form of the command says it.
2. (confirm) A typed line that was refused is the comment `# declined: xschem descend`,
   written by the command; the Command window adds no line of its own.
3. The whole sentence comes again in the Command window only after a way down was next
   entered. The alternative: once per dialog (each new busy stretch).
4. Take the line down from the status line as soon as the window is free again (item E's
   rule), or leave it until something else is said or a way down is entered.
5. (build, a later batch) The Descend form's `OK` in a busy window writes `xschem
   unselect_all` into the log and the Command window at every press (older: before and
   after this issue alike; the second reader's runs `a_busy`, `b_busy`). Not built here.
6. **A look is owed**: driven off screen; the user's own eyes on their own screen have not
   seen it.

## Suite

`tests/headless/test_way_down_busy_other_reason_2172.tcl` (both registration lists): rows
U1 and U1b (three presses: the answer, the status line at each, the whole sentence once; the
sentence as a literal), U2 and U3 (the keys' own arms), U9 (the Descend form's `OK`, twice:
the sentence, and with a display no raw line under it), U4 (once, and again after a way down
was entered), U4b (the short form is off the status line after the way down that went down), U5 and U6 (a point of a campaign: issue 2103's sentence there, this one in a
window busy for its own reason), U7 (a window that is not busy), U8 (a walk's forms stay
silent), D1 to D5 and D9 (Shift+B's dialog waits: each door pressed twice), and with
`--logdir` L1 to L3 (the log after the menu's entry and the typed lines), L4 and L5 (a
click's line before the comment, and a replay of that part).
`tests/headless/test_way_down_while_a_point_runs_2103.tcl` rows U3 and U3b were turned: they
held "nothing is said, as before" for a window busy for another reason.
