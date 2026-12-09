# 2091 — A block whose definition is left out of the netlist for a stray brace in its symbol's format is said

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=3`

Item X of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`block-symbol-with-a-stray-brace-in-its-format-loses-the-blocks-definition`, option `say`;
first written down by the look of the ninth round, finding F3, and in issue 2012's Limits).
The receipt is `doc/claude/left_1915_batch/receipts/R10-X-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/X/`. This file describes the last state.

## What a user did and saw

A block (a symbol of type `subcircuit`) whose `format` is worked out by a script
(`format="tcleval(@name @pinlist @symname m=@m})"`) and holds a curly brace without its
partner. The SPICE netlist of a sheet that places the block held no `.subckt` line, no body
and no `.ends` for it, and the Spectre netlist no `subckt`. With a stray CLOSING brace nothing
was said at all: the instance line was there (`x1 A B blk_close m=`), and the simulator
stopped with `Error: unknown subckt: x1 a b blk_close m={}`, which names the instance line,
not the symbol. With a stray OPENING brace the instance line was missing too, and issue
1989's sentence said that; the definition's absence was not said.

Why: `spice_block_netlist` and `spectre_block_netlist` write nothing for a symbol whose
`format` reads empty, which is how a symbol that is not netlisted is told. A `tcleval(` text
with a brace that has no partner cannot be handed to Tcl (`tcl_hook2`), so it reads empty too.

## What it does now

- **In the netlist**, where the definition would stand, a comment names the block and its
  symbol (SPICE; Spectre has it with `//`):
  `* NOT IN THIS NETLIST: the definition of block blk_close, symbol t/blk_close. The format of the symbol cannot be worked out: a brace in it has no partner`
  The comment holds no brace and no quote, as issue 1989's. The instance lines are written as
  before.
- **At the netlist, ONE sentence** (the netlist's one sentence of issue 1989), in the Command
  window in its error colour and on the terminal, also without a display:
  `The netlist of top_close.sch lacks the definition of block blk_close: the format of its symbol, t/blk_close, cannot be worked out, a brace in it has no partner. Look for a stray { or } in the format attribute of that symbol (go down into the symbol from the block, correct it, save it and come back up), then netlist again. A comment in the netlist marks the place; the simulator does not get the definition of the block.`
  and a short form on the schematic window's status line:
  `The netlist lacks block blk_close: stray { or } in its format (see the Command window)`
  (kept short: with a name of twelve letters it is in view whole in the status line of the
  window that opens on a 1366x768 screen).
- **Only when a line of the netlist names the block.** A block whose instances are all
  switched off (`spice_ignore=true`, `spectre_ignore=true` in a Spectre netlist) is used by no
  line of the netlist and lacks nothing the simulator asks for: no comment, no sentence, the
  file answers nothing. A block that is switched off in one place and live in another is said
  once; when its definition's place comes before the live line, the comment stands before
  that line. What a line named is kept by the cell's name, so it holds after any edit of the
  sheet (a device deleted, the delete undone) and for a block one level down.
- **Several such blocks: one sentence with the count**:
  `The netlist of top_two.sch lacks the definitions of 2 blocks: blk_close (symbol t/blk_close), blk_close2 (symbol t/blk_close2). The format of each symbol cannot be worked out: a brace in it has no partner. ...`
  Beyond three the list ends with `and 2 others`.
- **Together with a device whose line is missing** (the stray opening brace: the instance line
  cannot be worked out either): still one message; the device's sentence in full, then the
  block in a few words, and the status line names the device:
  `The netlist of top_open.sch lacks x1 on top_open.sch: its netlist line cannot be worked out, a brace in it has no partner. Look for a stray { or } in an attribute of x1 (...) or in its symbol's format, then netlist again. A comment in the netlist marks the place; the simulator does not get the device. Also: the netlist lacks the definition of block blk_open (a stray { or } in the format of its symbol t/blk_open); a comment in the netlist marks each.`
- **A block inside a block** is named with its symbol's path in the library (library and
  cell: `symbol t/blk_close`), in the one sentence of the top sheet's netlist. A block's
  definition is written once, wherever the block is placed, so the symbol is the one thing
  to name.
- **The same doors.** The comment travels with the netlist's file, and every door of issue
  1989 that asks the file says it: over the ASE-L status bar and in the Simulation Log at
  `Netlist and Run`, `Run` of an earlier netlist, `Re-run Point` and the run key (the whole
  sentence, with the file's name), at the end of a run in the schematic window's status line
  (issue 2011), and in the three one-line forms:
  `campaign: the netlist lacks the definition of block blk_close (a stray { or } in the format of its symbol t/blk_close), and every point is run with it as it is (the Command window and the netlist's comments say why). Correct that (save what you change): Run Campaign writes the netlist anew`
  `The netlist lacks the definition of block blk_close (a stray { or } in the format of its symbol t/blk_close): these points were run with it as it is.`
  `the netlist lacks the definition of block blk_close (a stray { or } in the format of its symbol t/blk_close): the exported circuit is as that netlist (the Command window and the netlist's comments say why). Correct that (save what you change) and export again.`
  A tool's own netlist (`netlist -keep_symbols` or `-internal`) holds the comment and says
  nothing, as for a device.
- **Following the cure.** By the way the sentence words, in the suite: down into the symbol
  from the block, the symbol's file written there with the format corrected, back up, ONE
  netlist: the definition and the instance line are in the netlist, no comment, nothing
  said, and the short form is off the status line. The sheet reads its symbols again on the
  way back up. In the user's start (the receipt): the symbol's file corrected as a save from
  ANOTHER tab does, then `Netlist and Run`: the definition is back and the line over the
  status bar is down at once, but the instance line is still worked out from the copy of the
  symbol the sheet holds, and the run after that one is right (`Status: Ready` on green,
  `v(b) = 5.000000e-01`).
- **A netlist that is right is byte for byte what it was.** A format that works out to
  nothing on purpose (`tcleval([list])`), a block symbol with no `format`, and a block that
  is left out on purpose (`default_schematic=ignore`, whatever its format reads) still leave
  the block out in silence.

## The other netlist formats

- **Verilog and VHDL** write a block's `module` / `entity` from its pins, not from the
  format: the definition is whole there, no comment, no sentence.
- **tEDAx** works nothing out.

## Limits

- **The definition is not written from the format as typed** (the card's other option). The
  simulator still stops with `unknown subckt` where the stray closing brace leaves the
  instance line in; what is new is the reason, at the netlist and at the run.
- **With every block in a file of its own (`split_files`)** the sentence is said and no
  comment is written (the block's file is not open at that point), so the doors that ask a
  file do not say it.
- **A block named only inside a block that no line uses** is still said: the good block's
  definition is written though its one instance is switched off, a line in it names the
  block with the stray brace, and the simulator runs that netlist (it never reads the
  unused definition).
- **Two cells of one name in two libraries** are one name to the netlister, which writes one
  definition for it: a live line of either marks the name, and the block is said with the
  symbol whose format failed.
- **In a flat netlist** the comment is not in the file (the flattener keeps nothing of what
  stands between the definitions): the sentence is said at the netlist, without the clause
  about the comment, and the doors that run a flat netlist do not repeat it. The comments of
  issues 1989 and 2092 stand inside a sheet's part and are kept.
- **The correction a designer is likely to make first, deleting the stray brace, can leave
  the instance line cut** (`x1 A B inv_c w=`): when the corrected format ends a token right
  before `)` or `}` (`... w=@w)`), that token comes out empty, nothing is said and the
  simulator stops. That is an older fault with a card of its own
  (`instance-line-without-the-blocks-name-when-the-format-closes-right-after-symname`, a
  look of this round), not built here. A blank before the parenthesis (`w=@w )`) cures it.
- **One comment per device** (issue 2092's and 1989's kinds): a variable that is not set and
  feeds thousands of devices gives thousands of comments in the netlist's file; the sentence
  is one.
- **A pin whose label's script fails** is said as an attribute of a device (issue 2092),
  though its own line is a comment for the simulator.
- **With two or more blocks after a missing device** the `Also:` part gives their count and
  no names (`the definitions of 2 blocks`); the comments in the netlist name them.
- **A format whose script FAILS** (a variable that is not set, a command that is not there)
  does not lose the definition: the header falls back to the text as typed
  (`print_spice_subckt_nodes`), and the instance line, which comes out as `?`, is said by
  issue 2012. Where the whole line comes from a command that is not there the definition
  loses its pins (`.subckt blk_proc symname]`); no instance line uses it, since that line is
  `?` and said. Left as it is.
- **A block symbol whose template holds `model=`** is defined under that name in a netlist;
  the comment and the sentence name the block by its cell and its symbol.
- **The symbol is named as the sheets name it** (library and cell, `t/blk_close`), not by its
  file's whole path, and the sheets that place the block are not listed.
- **The netlist of the current level** (Shift-N) writes no definitions: nothing is said there.
  Its file says what it is (issue 2094: one comment under the title line) and holds no
  comment of this issue; `Run` of it names the key, and the whole netlist that
  `Netlist and Run` then writes says this sentence (the join of the two items: row `JXY-J4`
  of `tests/headless/test_one_level_netlist_says_it_2094.tcl`).
- **A block whose `format` is `tcleval(@name @pinlist @symname)`** (the closing parenthesis
  right after `@symname`) gives an instance line without the block's name: another card,
  being looked into, not touched here.
- **The cause of that line and of the cut instance line above is one, found by look L of this
  round** (`/home/analog/gbs15/driver/look10_L.md`, findings F2 and F3): in a format
  `tcleval(... @token)` whose last token runs into the wrapper's closing parenthesis, the
  parenthesis is read as the last letter of the token's name, the token is then unknown and
  the line is netlisted without it. Tcl succeeds, so this issue says nothing there (for a
  source's `@value` the simulator runs on 0 V and ends well). An open card on the user's
  page, not built.
- **A symbol corrected and saved from another tab or another xschem** is read again by the
  sheet's next netlist, not before it: that netlist holds the definition (from the saved
  symbol) and an instance line still worked out from the sheet's own copy of the symbol; the
  netlist after it is right. Older, and so for any change of a symbol made elsewhere; the
  sentence therefore words the way that works at once (down into the symbol and back up).
- A netlist written before this change holds no comment for such a block: its `Run` is
  silent about it until the netlist is written again.

## Open (the user's to decide)

1. **The block is named by its cell and its symbol's path in the library**, once, however
   deep it is placed. The other way: the path of instances of the first place that uses it.
2. **The three one-line forms say `every point is run with it as it is`**: with the stray
   closing brace every point fails in the simulator (`unknown subckt`), with the opening one
   every point runs without the block. The other way: two wordings, by reading the instance
   lines of the netlist.
3. **The sentence names the way and not the keys** (`go down into the symbol from the block,
   correct it, save it and come back up`): the keys differ between the two key profiles.
   The other way: name the keys of the profile in use.
