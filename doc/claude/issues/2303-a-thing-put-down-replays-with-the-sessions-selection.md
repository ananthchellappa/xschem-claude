# 2303 — A thing put down replays with the session's selection: the put-down's line of the session log ends with the word `selected`

**STAMP:** `v1 claim=partial tree=ee873322f stamped=2026-12-15 fix=partial open=4`

Item A of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
A look into five things about a press (14 December 2026) measured it; the user answered OK on
the page's card on 14 December. The option taken, word for word:

> Yes, in the next batch, the quiet way: the put-down's own line carries one more word, and
> given again it lets the selection go and selects what it made, as the paste's line already
> does; a keyed placement that is given up writes one line to the log's file only.

The item is built in three parts. **This file says what is built so far: the word at the
put-down.** The line of a placement that is given up, and the roads the look read and did
not drive, are under "Not built yet".

## What a user did and saw

Click V1, press `t`, type a text, put it down, press Delete: the text is deleted and V1
stays. Tools > `Replay action log...` on that session's log deleted V1 and kept the text.
Press `m` instead of Delete and click 60 to the right: the session moves the text, the
replay moved V1.

The log held two lines for it, `xschem select_at ...` and `xschem text 640 -260 0 0 hello {}
0.4 1`. A placement begun by its key lets the selection go and writes no line for that, and
the put-down's line, given again, made the thing and touched no selection: the replay ended
with V1 selected and the text not, the session with the text selected alone.

Measured on the code before, each case in the user's settings (the Cadence keys) and with
the stock keys and mouse, with V1 clicked first and with nothing selected, the lines given
again in the same xschem and in a fresh one (the rows W of the suite, red there):

| what was put down | begun by | the replay ended with |
|---|---|---|
| a text | the key `t`; `xschem place_text` typed | V1 (or nothing) selected, not the text |
| a symbol | Shift-I; `xschem place_symbol <file>` typed | V1 (or nothing), not the symbol |
| a net label | its key (Alt-Shift-L) | V1 (or nothing), not the label |
| a schematic pin | `xschem add_sch_pin -place` typed | V1 (or nothing), not the pin |
| a symbol pin, on a symbol sheet | `xschem add_symbol_pin -place`, typed or called | the object clicked before (or nothing), not the pin |

A paste was right all along: its line `xschem paste <dx> <dy>` lets the selection go and
selects what it placed.

## What it does now

**The put-down's line ends with one more word, `selected`.** The three lines a put-down
writes are now

    xschem text 640 -260 0 0 hello {} 0.4 1 selected
    xschem instance <symbol> 640 -260 0 0 {name=x2} selected
    xschem add_symbol_pin 640 -260 P9 in 0 1 selected

(a symbol, a net label and a schematic pin are all `xschem instance`). The log holds no line
more than before, and the Command window shows the same lines, each put-down's one word
longer.

**Given again, such a line makes the thing as it always did, then lets go what was selected
and selects what it made**: the text; the instance; the pin and its name. So the replay of
the session above ends with the text selected alone, and the Delete key, `m` with a click,
`u`, `u` and `U` after it end where they end in the session (rows W, in both profiles, in the
same xschem and in a fresh one).

In the user's form (the start line `./sky130A/run.sh` on a copy of the bench
`tb_bandgap.sch`, a copy of the user's settings, 1920x1080): V1 clicked, `t`, `note 2303`
typed into the text form and `OK`, the text put down. The log's two lines, given again in a
fresh xschem through Tools > `Replay action log...`, end with the text selected alone, and
the Delete key takes the text and keeps V1. The build of before, given its own two lines the
same way, ended with V1 selected, and the Delete key took V1.

The word is read wherever the command is given: in a replay, typed in the Command window,
from a script (rows S1, S5, S9; in a fresh xschem through the replay door's runner: rows F1,
F3, F5).

**What stays as it was:**

- The same commands without the word make the thing and leave the selection alone (rows S2,
  S6, S10), so a log written before the word replays as it did: `xschem select_at 0 0`
  followed by the old line ends with V1 selected and the thing made, as it always did (rows
  F2, F4, F6).
- `xschem instance ... <prop> <n>` with a number in the word's place (the form for placing
  many instances) is read as before (row S3).
- A word after `xschem text ...` that is not `selected` is not read, as before (row S6).
- A symbol that is refused (on a symbol sheet) is refused with the word too, and nothing is
  let go (row S11).
- **With something in hand or being drawn** (a copy on the pointer, a text or a symbol being
  placed, a wire or a shape begun, a move under way), the line with the word makes its thing
  and leaves the selection as it is: what is in hand stays in hand and Escape still gives it
  up (rows S7, S8). Letting the selection go there would leave the thing in hand on the sheet
  with no put-down (seen with the test taken out: a copy in hand stayed for good).

## Limits

- **A placement begun by a key and given up still has no line** (not built yet, below). With
  V1 clicked, `t` and Escape, the session ends with nothing selected and the replay with V1,
  as before.
- **Until that line is built, a put-down followed by a start that is then given up replays
  with the thing put down selected, where the session has nothing selected.** Measured on
  two forms that take the next thing in hand by themselves after a put-down: the instance
  form of the key `i` (it takes the same symbol in hand again after every put-down, until
  Escape) and the Add Pin form closed with names still waiting. Before the word the replay of
  those two ended as the session when nothing had been selected before the form; with the
  word alone it ends with the last thing put down selected, and the Delete key after it takes
  that thing in the replay alone. The give-up's line (below) is what closes it: the word must
  not be shipped without it.
- **Between a start by a key and its put-down** the replay still holds the selection of
  before; nothing between the two is a line of the log, so nothing reads it.
- **A log that holds the line of the instance form (`xschem create_instance`), given again
  in the xschem that wrote it,** opens that form, and the form takes the symbol it remembers
  in hand: the replay ends with a symbol on the pointer, and the lines of the put-downs make
  their symbols beside it (with something in hand they select nothing). Older, the same
  before this issue; not cured here. A fresh xschem with no display opens no form and ends
  with nothing in hand; one with a display opens the form, takes nothing in hand (it
  remembers no symbol) and leaves the form open at the replay's end.
- **An xschem of before this issue, given a log with the word:** `xschem text ... selected`
  and `xschem add_symbol_pin ... selected` do what they did (the word is not read: the thing
  is made, the selection stays). `xschem instance ... selected` is read as that xschem's
  form for many instances with the number 0: the symbol is placed and one undo step is made,
  the selection stays, and the command itself does not paint the symbol. Tools > `Replay
  action log...` redraws the sheet when it ends, so after a replay there the symbol is on
  screen; typed by hand it shows at the next redraw. (Measured on the build of before this
  issue, by the window's pixels before and after.)
- **A symbol that is put down together with something else** (a scope with its graph) has
  the comment line `# place symbol (instance not cleanly recordable)` as before, and no word.
- **A sheet that is read-only** refuses the three commands as before, with the word or
  without (read in the code: the refusal comes first; not driven).

## Not built yet (the other two parts of this issue)

1. **The give-up.** A placement begun by its key (a text, Shift-I, a net label key, a paste)
   and given up writes one line to the log's file alone, as issue 2278 built it for
   xschem's own deselects, so that the replay lets go what the session let go.
2. **The roads the look read and did not drive**: the context menu's entries, the Insert key,
   `xschem add_symbol_pin -place` and `xschem add_wire_label -place` through their forms;
   and the look's session of fifty gestures given again in a fresh xschem.

## Open (the user's to decide)

Built on the driver's recommendation where the card does not spell it out, under the user's
standing delegation, open for the user on the decisions page:

1. **The word is `selected`**, the last word of the line. Built. The other option: another
   spelling. In an older xschem the word of `xschem instance` is read as a number, so it must
   not begin with a digit other than 0.
2. **With something in hand the line with the word leaves the selection alone** (the thing
   is still made). Built. The other option: give up what is in hand first, as a paste's
   command does; that is a second behaviour for a typed line, and no replay needs it.

Not touched: issue 1620's open points 1, 3 and 4 (the lines of xschem's own deselects). No
line is added for a deselect.

## Suite

`tests/headless/test_put_down_selects_2303.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows S (the three commands by hand, every arm), F (lines written
by hand, given to a fresh xschem by the replay door's runner, every arm), W (the session's
own lines and their replay: with the session log, `tests/headless/run_suites.sh --logdir`,
and the display lane of the full regression). Row L of
`tests/headless/test_text_after_stretch_key_twice_2262.tcl` quotes the text's line and was
turned with it.
