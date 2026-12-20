# 2343 — A compare whose file cannot be opened is given up with one sentence

**STAMP:** `v1 claim=fixed tree=2f2021efd stamped=2026-12-17 fix=taken open=3`

Found on 17 December 2026 while an `Aborted` exit, met after a sweep of the menus, was narrowed
down (item U, fourth batch of the twelfth round of `doc/claude/left_1915_batch/`); older than
that item and not on its ground. The choice to cure it there is the driver's, under the user's
standing words of 11 December 2026 ("keep following your recommendation on any decision
point"); the user can overrule it. Receipt: `doc/claude/left_1915_batch/receipts/R15-U-fix.md`
(its sections "Issue 2343" and "Last small pass"); probes and logs:
`/home/analog/gbs15/R15/U/reh/` (`sc/c1.tcl` to `sc/c4.tcl`). Suite:
`tests/headless/test_compare_with_no_file_gives_up_2343.tcl` (registered, both lists).

## What a user did and saw

A bench is open; the ` + ` of the tab row makes a new tab (`untitled.sch`, never saved); a wire is
drawn there. Highlight > `Set schematic to compare and compare with`, and Cancel in the chooser.
Measured on the code before (openbox, 1366x768):

| step | what came |
|---|---|
| Cancel in the chooser | the box `Unable to open file: <start folder>/untitled.sch` |
| OK in that box | the same box again; answered OK nine times, it still came (the probe then switched the compare off) |
| while the box is up | the sheet the editor holds is the compare's empty one (no wire, not marked unsaved), not the tab's |
| with the box up, the close button of the window's frame, `No` at `Ask Save` | the tab closes and XSCHEM ends, exit status 1; an unsaved wire in the first tab is never asked about |

Why: with no file chosen a sheet is compared with its own file, and this sheet has none.
`compare_schematics()` makes a scratch context that draws into the same window and loads the
file inside it; the load raised its box there, with the compare still switched on, so every
redraw compared again. A tab closed while the box stood left the function to come back into a
window that was gone.

The same came by a name that is not a plain file. Measured on the code before with a
generator's name that is not there (`<folder>/no_generator_here.tcl(1)`, given by `xschem
compare_schematics <name>` and the tick): the same box at every redraw (8 answered, then the
probe switched the compare off); Ctrl-w asked nothing and closed nothing while it stood; the
frame's close button and `No` ended XSCHEM by a fault; an `exit` given while the box stood came
from inside the compare.

## What it does now

Inside `compare_schematics()` the load of the file to compare with raises no box, and that load
is the test for every kind of name: a file, a generator's name, a name of the web. Where it
reads nothing:

- **Nothing is compared and no box comes.** The scratch context is freed and the window's own
  is put back (with its netlist format), the compare is switched off (`compare_sch` 0, the tick
  of Highlight > `Compare schematics` is off), no file stays set, and nothing is drawn or
  selected: the sheet in the window stays the tab's own, with its wire and its unsaved mark.
- **One sentence says why**, whole in the Command window, short in the status line: `Compare
  schematics: nothing is compared, because the file <file> cannot be opened. Choose a file that
  is there (Highlight > Set schematic to compare and compare with), or save this sheet first to
  compare it with its saved file.` and `Choose a file that is there, or save this sheet first:
  nothing is compared (Compare schematics)`.
- **Every press that gives up says it, and the tick never shows a compare that is not made.**
  The menu's entry switches the compare on only where the command's answer is not -1 (its
  command is `if {[xschem compare_schematics] >= 0} {set compare_sch 1}`, in the menu and in
  the palette's table `src/actions.csv`), so the tick is off as soon as a give-up comes back
  and one press says one sentence. A press of the tick on a sheet with no file switches it off
  again and says the sentence, each time, in the tab and window it is made in.
- **The answer of `xschem compare_schematics [<file>]` is -1** where nothing could be opened.
- **A compare that is made leaves the window's netlist format as it was.** The scratch context
  sets the Tcl word `netlist_type` to `spice`, and before this a window whose format was Verilog
  read `spice` after every compare; the function now puts the window's own word back at its
  end too (row V1).

Every door comes through that one function, so each is given up the same way: the entry with
the chooser cancelled; the tick of `Compare schematics` on a sheet with no file and no file set;
a name given that cannot be opened (`xschem compare_schematics <name>`, `xschem set
sch_to_compare <name>` and the tick, the start line's `--diff <name>`); a tab with no file
brought in front while the compare is on. Driven: the entry, the tick, a file named, a
generator's name, `--diff <file>`; `xschem set sch_to_compare` and a name of the web were read.

Measured after the change with a real pointer (openbox): the entry, Cancel in the chooser: no
box, the short sentence in the status line, the compare off; a wire is drawn at once; the
frame's close button asks `Ask Save` about `untitled.sch`, `No` closes that tab and XSCHEM
lives; the button again asks about the first tab's unsaved wire, Cancel leaves it; `u` acts on
that sheet. The same road with a generator's name that is not there, given by a typed line and
the tick: the answer -1, no box, the same end. The start line with `--diff <a file that is not
there>`: no box, the same short sentence.

## Limits

- **A saved sheet, the chooser cancelled, is compared with its saved file, as before** (the
  compare stays on and shows what was changed since the save): row C5.
- **A box for a file that IS there.** By reading, one box can still come inside a compare:
  `Symbol recursively instantiating symbol: max depth reached, skipping` (a sheet whose symbol
  holds itself); it does not wait for an answer. A symbol that is not found raises no box.
  Measured on the code before this issue and on its first cut (17 December 2026), with a sheet
  of each kind as the file to compare with: a tab closed there by the frame's button or by
  Ctrl-w closes, and XSCHEM lives. Nothing was built for it, and it was not measured again
  after the load became the test.
- **The chooser itself is up before the compare begins.** A tab closed under it, then Cancel:
  the compare lands on the tab that is left, as before (measured on the same two).
- **A generator's file that is there is run**, and what it prints is the sheet to compare
  with, as before: one that prints nothing is compared as an empty sheet.
- **A file that is there and is no schematic** (a text file, an empty file) is compared as an
  empty sheet, as before: the answer is 1, every object of the sheet is marked as a difference,
  and nothing is said. The load answers that it read nothing only for an empty name or a file
  that cannot be opened.
- **A give-up forgets the file that was set.** No file stays set after it, so a compare file
  chosen earlier is gone too, and the next press of the tick on a saved sheet compares that
  sheet with its own saved file. Before, the name that could not be opened stayed set and its
  box came at every redraw.
- **A name of the web** is fetched by the load first, as before; where nothing comes the
  compare is given up as above. Read, not driven.
- **`compare_sch` is one switch for every tab**: a give-up on one tab switches the compare off
  for all of them.
- **The answer -1 is new**: before, a file that was not there answered 1 or 0 (the sheet against
  an empty one) after its box.
- **The session log.** A pick of the entry that gives up leaves the entry's own line; given
  again it opens the chooser again, as the entry's line did before (row L1 cancels it in both).
  A pick that compares leaves the entry's line alone, with no file in it (measured on 17
  December 2026; older: the file is asked inside `compare_schematics()`): given again it
  opens the chooser, and the session's compare is made again only if the same file is chosen
  there. The palette's row leaves no line, as before (issue 2327, row `K2327-P3`).
  (20 December 2026, issue 2364: a pick that gives up now leaves the comment `# declined:
  compare_schematics_ask` and no live line, a pick that compares leaves `xschem
  compare_schematics <file>` and `set compare_sch 1`, and the palette's row leaves the same
  lines.)
- **Highlight > `Swap compare schematics` with no file set does nothing and says nothing**
  (older; after a give-up no file is set, so a swap then is that press). With a file set that
  has gone since (measured on the first cut): the load's own box, then the sentence of the
  give-up, the tick off, the sheet in front unchanged. Kept for the next batch (Open 3).
- Not driven: a run with no window manager; the user's own Windows X server.

## Open

1. **A cancelled chooser on a saved sheet still compares** (with the sheet's saved file, the
   upstream meaning of "no file given"). The other option: a cancelled chooser never switches a
   compare on. To change: the branch `f == NULL` of `compare_schematics()`.
2. **The answer -1.** The other option: 0, as "no difference found" (a script could not tell a
   compare that was not made). To change: the `return -1` of the give-up.
3. **`Swap compare schematics` with no file set is silent** (the Limit above). The other
   option: it says in the status line that no file to compare with is set. Not built: older,
   and not on the road of this issue.
