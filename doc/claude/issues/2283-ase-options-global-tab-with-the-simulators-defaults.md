# 2283 — ASE-L, Simulation > Options: a `Global` tab with the accuracy options, each showing the simulator's default until a value is input

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=6`

One item the user added on 13 December 2026 to the third batch of the twelfth round of the batch
`doc/claude/left_1915_batch/` (their words are in `/home/analog/gbs15/R14/NEW_ITEMS.md`, item N2).
The receipt is `doc/claude/left_1915_batch/receipts/R14-N2-fix.md`; the research is
`doc/claude/code_analysis/ngspice_accuracy_options_2283.md`; the probes, logs and pictures are in
`/home/analog/gbs15/R14/N2/` and, for the repair pass, `/home/analog/gbs15/R14/N2p1/`. The suite is `tests/headless/test_ase_global_options_2283.tcl`.

## What the user asked for

"There should be a tab for "Global" options where user can see the current values for the
important options controlling simulator accuracy. If nothing was input, then the values should
show up in "suggestion text" style - the field is editable but the value is visible in a
"suggestive" style. Hover on field should give a tool-tip saying it's the default value."

## What the form was

Simulation > `Options…` of the ASE-L window opened ONE sheet, titled `Simulation Options`: a
`Find:` box, a table of the options this bench has set (with `Show all`, every option the
simulator has, in groups), a line about the selected row, a `Deck preview`, and one button,
`Close`. An option was set by `Add…` or a double click on its row, in a small form of two fields
(`Name:`, `Value:`) with `OK` and `Cancel`; that `OK` wrote the row at once. A designer who
wanted to see what `reltol` the simulator runs with had to tick `Show all`, find the row and
read "the default" in the line under the table, a figure copied from ngspice's source and never
asked from the executable in use. Nothing showed the handful of options that decide accuracy
together.

## What it is now

The form has two tabs (the buttons at its top left, of the kind the Outputs pane has):

* **`Global`**, in front when the form opens. Twelve rows: `reltol`, `abstol (A)`, `vntol (V)`,
  `chgtol (C)`, `trtol`, `gmin (S)`, `method`, `maxord`, `itl1`, `itl4`, `gminsteps`,
  `srcsteps`; each with a field and one line of meaning.
* **`All options`**: the sheet the form was, whole, with every gesture it had.

**A field with nothing input shows, in grey italics, what the form could read for that option.**
That is the default of the simulator that will run, asked from the executable itself, unless
something the form reads sets the option; then it is that figure:

* an `.option` / `.options` line of the schematic's own text, read in the netlist of the bench
  that is on disk (the file the `Deck preview` of the other tab reads), and only when that
  netlist is THIS bench's (its first line names the session's schematic) and is not older than
  the sheet (`ase::ui::netlist_stale`). Else the text is not read and the tip's last line says
  why (the last pass, ruling L1);
* a start-up file the run reads: the `.spiceinit` in the run folder (the user's own, or the one
  ASE-L writes there for a START-UP FILE option of the bench), else a `spice.rc` of the run
  folder, else the user's own in the home folder; none where the simulator's entry is set to
  skip start-up files.

No sentence of the form says which figure a simulation ends up with (the final pass, ruling M1):
the form does not read everything the simulator reads (an included file, a netlist older than the
sheet, a `.control` line, a row for one analysis). A figure the executable itself answered when
started as a run starts it is called that: `<the executable>, started as a run of this session
starts it, answers <name> <figure>`, with the start-up file named where it sets the figure. What
was read in the netlist is called what the schematic's own text sets.

The executable is asked when the tab `Global` first comes in front (one or two short starts;
none when the answer for that executable and that start-up text is already kept in the
session). The field is editable: a click, a paste or the first printable key empties it and
what is typed shows in the entry's own colour and upright font; a field emptied again shows
the grey figure again. The editing keys do nothing to a grey figure, so it cannot be
half-edited into an input.

**Hover on a field** and its tool-tip says what the figure is and where it comes from (as the
product prints it on this machine, for the user's build). Over a default:

    This is the default of reltol: 0.001 (asked from /home/analog/.local/bin/ngspice).
    Nothing is input here, and nothing is written into the simulation deck for it.

over an input:

    reltol is set here to 1e-4. Its default is 0.001 (asked from /home/analog/.local/bin/ngspice).
    Empty the field to go back to the default.

where the schematic's own text sets the option (the line is quoted from the netlist):

    The schematic's own text sets reltol to 1e-5, in the netlist <run folder>/<cell>.spice:
        .options reltol=1e-5 method=gear
    Nothing is input here. A value input here is written into the simulation deck after that line; of two such lines the simulator takes the later.
    The default of reltol is 0.001 (asked from <the executable>).

where a start-up file sets it:

    <the executable>, started as a run of this session starts it, answers reltol 1e-5: the start-up file <home>/.spiceinit sets it, and a run of this session reads that file.
    ngspice's own default is 0.001 (asked from <the executable>).
    Nothing is input here, and nothing is written into the simulation deck for it.

Where no netlist of the bench is on disk, the tip of a field with nothing input ends with
`The schematic's own text was not read (no netlist of this bench is on disk): an .options line there is used instead of this figure.`
Where the netlist on disk is another cell's, or may be older than the schematic, the last line
says that instead and names the file; where a `.control` block of the netlist names the option
the tip quotes that line and says `The figure an analysis runs with depends on where that line
stands among the analyses.`; where the netlist includes a file (a `.lib` line apart) the tip of
a field with nothing input ends with `An included file was not read (<the line>): what it sets
is not shown here.` Every sentence a tip can say is listed in the receipt's section `## The
final pass`; row T1 of the suite reads every one of them for the words the form does not say.

Which of two lines the simulator takes was measured on the stock ngspice 45.2 and on the user's build,
with decks ASE-L rendered, and both agree: a value input in the form wins over the sheet's own
line (ASE-L writes its line after the netlist's text, and the later line wins); the sheet's line
wins over a start-up file; a start-up file in the run folder is read INSTEAD of the one in the
home folder, never beside it. Rows `R-stock 1` to `10` and `R-own 1` to `10` of the suite set
each case up, read the fields, start a real run and compare the two.

Where the executable cannot be asked (none found, no answer within 2 seconds, no listing), the
field shows ngspice's documented default and the tip says so:
`This is the default of abstol: 1e-12, ngspice's documented default (<the executable> could not be asked).`
or, with no executable at all, `… (no ngspice executable was found to ask).`, or, where it
answered and its listing lacks that one option, `… (the listing of <the executable> does not give this option).`
A simulator that did not answer is not started again in the session until its file or its
words change.

**Two defaults are not what runs, and the field says so instead of showing a bare figure**
(both measured on the stock ngspice 45.2 and on the user's build):

* `trtol` shows `7 (1 with a code model)`; its tip adds
  `With an XSPICE code model (an A device) in the circuit ngspice runs trtol as 1, also for a value above 1 set here.`
* `itl4` shows `10 (runs as 100)`; its tip adds `ngspice runs an iteration limit below 100 as 100.`

**`OK` and `Cancel`** stand at the foot of the form, for both tabs. `OK` writes what was input
on the `Global` tab and closes the form; Return in a field is `OK`. `Cancel` (the button that
was `Close`), Escape and the window's corner close the form and write nothing of it. A value the
option does not take is refused by `OK` with one sentence under the fields and in the Command
window, the form stays, the keyboard goes to that field, and nothing is written:

    ase: abstol takes a number (for example 1e-4), not 'abc'
    ase: itl1 takes a whole number (for example 200), not '1.5'
    ase: method takes one of the words trap, gear, trapezoidal, not 'euler'
    ase: reltol takes a number above 0, not '0'
    ase: abstol takes a number of 0 or more, not '-1'
    ase: maxord takes a whole number from 1 to 6, not '7'

The last three refuse a figure that is no setting, each measured on both executables: a
`reltol` of 0 runs to a green end with a wrong waveform and a negative one fails; a negative
`abstol` or `vntol` fails the operating point (zero runs as the default does and is taken); a
`trtol` of 0 or less fails; `maxord` below 1 runs as 1 and above 6 as 6. A figure too large to
be a number (`1e400`) is no number. `chgtol` and `gmin` take zero and a negative figure: a run
takes both and ends as the default does.

**One store.** An option of the tab is a row of the same `options` list the sheet on the second
tab reads and writes: set on either tab, it shows on both (as an input in its field, as a row
of the sheet, as a line of the `Deck preview`). **Nothing input is nothing written:** an option
with no row has no line in the deck; a state saved before this item loads and runs as before;
the form opened and given back with `OK` untouched changes neither the state nor the session
log. Every state file the tree holds is run through that by row K4 of the suite, and the decks
of all of them are the same bytes with and without this item.

**A state loaded while the form is up.** The form is not modal. When Session > `Load State`
brings another state into the session (or a script puts the saved state back), what was typed
in the form for the state before and not given with `OK` is dropped, every field and the list
on the other tab show the state that was loaded, and one sentence on a line both tabs share,
above the buttons, names what went (it is there only when something was dropped; the state view
opened again from the Library Manager after its file changed on disk is such a load too):

    A state was loaded into this session: what was typed here and not given with OK was dropped (reltol, gmin). The fields show the state that was loaded.

`OK` after it writes only what is typed after the load. A change of ONE option by another road
(a script, the other tab) still keeps what is being typed in the other fields.

**The list on `All options`.** A state that holds two rows of one option (a global row and a
row for one analysis; two global rows) opens: the list shows one row per stored row, each with
its own value and its own place in the deck. Its row editor's `OK` and its Delete write through
the same door as the `Global` tab. A row that is no longer at its place when the editor's `OK`
or Delete arrives (the list changed meanwhile) is not written:
`ase: the options of this session hold no row 'vntol' at place 1 (the list changed since); nothing was written.`

**After the block of an analysis.** Where an option is set for ONE analysis and the state also
holds a global row of it, the deck puts the option back to the GLOBAL value after that
analysis (it was put back to the option table's figure, so the analyses after it ran with
ngspice's default instead of what the user set for the whole run: measured, a transient after
such an operating point ran at `reltol` 0.001 with a global `1e-4`). With no global row the
line is the option table's figure, as before.

**The session log.** Each change of the `options` list is one line:

    ase::ui::set_sim_option <session> <option> <value>                 the Global tab (an empty value takes the option out)
    ase::ui::set_sim_option <session> <option> <value> add             a row added on the list
    ase::ui::set_sim_option <session> <option> <value> add analysis tran   ... from one analysis's form
    ase::ui::set_sim_option <session> <option> <value> row <n> <was> <wasvalue>   the row at place <n>, named <was> and holding <wasvalue>, edited
    ase::ui::set_sim_option <session> <option> {} delete <n>           the row at place <n> taken out

A refused `OK`, `Cancel` and Escape write none. The log given again in a fresh xschem ends with
the options the session ended with (rows L1 to L3, in two processes). ONE rule holds for
every row that is written, in the `Global` tab's `OK`, in the list's row editor and in every
form of the line above (`ase::opt_row_refusal`; the last pass, ruling L6): the name is one
plain word (letters, digits, underscore), in ngspice's table or not, and for an option of the
tab the value is one its field takes; a row of the list (its row editor, `add`, `row`) may also
hold an expression in braces or in quotes, as before this item (the final pass, ruling M2), which
the `Global` tab's own line and its `OK` do not take. A refusal is one sentence in the Command window, and on
standard error where there is no display, with nothing written
(`ase: an option's name is one word of letters, digits and underscores, not 'no such'; nothing was set.`);
in the list's row editor the editor stays up with what was typed. So a row the list wrote is
given again by a replay.

## How a default is known

`ase::opt_default_for` is the one proc that answers "the default of option X for the executable
in force" and says where the figure comes from; `ase::backend::ngspice::global_options` is the
one table of the tab's options (name, type, unit, one line of meaning, the documented default,
the bounds that were measured). The executable is asked through the listing its `option`
command prints after an operating point of a two-element circuit
(`ase::backend::ngspice::option_defaults`), in a folder of its own under the temporary folder:
the simulation folder is neither made, entered, written nor moved by the form.

The ask is made as a run of the session's state is made (`ase::backend::ngspice::option_startup`
says which start-up file such a run reads): the run folder's `.spiceinit` is read through a copy
in the ask's own folder; the text ASE-L would write there for the bench is the same text
(`predeck_text`, the one body the writer uses too); the word `-n` is added for an entry that
skips start-up files. Where a run reads a start-up file, the executable is asked once more with
none, and that second answer is "the simulator's own default". The program asked is the one a
run of THIS session starts, the session's own choice of a simulator
(`ase::opt_defaults_of_session`, since 18 December 2026, built with issue 2322): as first built
it was the program in force for the whole process, which with two session windows was the
other session's when that one had picked last, with that entry's start-up rule. The schematic's own lines are
read by `ase::backend::ngspice::netlist_options` from the netlist the list's preview reads
(`ase::ui::optsheet_netlist_read`). The research note has what was measured on which
executable, why these twelve, and what ngspice could give to make the table unnecessary.

## Limits

What the field still cannot see (it then shows the default, or the start-up file's figure):

* an `.options` line in a file the netlist INCLUDES: the file is not opened. For an `.include`
  the tip of a field with nothing input ends with the line that says so; a `.lib` line (a
  model library) is not counted and nothing is said of it;
* an `option` or `set` command inside a `.control` block of the schematic's own text: no
  figure is worked out from it. The tip quotes the line and says that the figure an analysis
  runs with depends on where it stands;
* a schematic changed since its netlist was written: the netlist is then not read and the tip
  says so. What the detector cannot see (`ase::ui::netlist_stale`: a sheet of the hierarchy
  that no window shows, an unsaved change in a window that is not the current one) is not
  seen here either;
* a netlist whose first line does not name the session's schematic is not read, also where it
  IS this bench's but was written through another path to the same file (a link), or by a tool
  that writes no such line;
* the run folder of a bench that names no run directory while `local_netlist_dir` is set (it
  is the schematic's own folder, and cannot be known without moving where netlists go):
  neither its netlist nor its start-up file is looked at;
* two cells of one name in two libraries whose netlists go to the same folder: the netlist on
  disk is the one written last; where that is the other cell's it is not read, and the tip
  says so;
* what a system-wide start-up file of the ngspice installation does to the two asks was not
  measured (a `spice.rc` of the run folder is read as the folder's `.spiceinit` is: measured
  on both executables, `N2l1/rc_out.txt`);
* a row kept for ONE analysis: the field shows the global row or the default, and its tip
  names the row of the analysis;

Other limits:

* The answer of the executable is kept for the session per executable, its words and the
  start-up text a run reads. A simulator changed in Setup while the form is up shows in the
  next opening. The tip names the executable that was asked.
* An executable that does not answer costs the 2 seconds once in a session for each start-up
  text a run reads (the kept "no answer" is filed under the executable, its words and that
  text: when a start-up file comes into the run folder it is waited for once more); where the machine
  has no `timeout` program the wait has no end but the program's own.
* Where the program's own default cannot be asked apart (it answers as a run starts it and not
  with `-n`), the tip says that a run reads the start-up file and that the own default is not
  known apart.
* A field of the `Global` tab takes a number (with a scale suffix: `100u`, `1meg`), a whole
  number, or one of the option's words. A parameter or an expression (a text in braces or in
  quotes, as `{rt}`) can still be stored on the list of `All options`; it shows in its `Global`
  field as it is and is neither checked nor rewritten unless the field is changed. A bare word
  that is no figure (`banana`) is refused on the list too.
* After the block of an analysis the option goes back to the global ROW's value or to the
  option table's figure, never to what the schematic's own text or a start-up file set. And
  where the analysis is the last of the deck, the line that puts the option back changes
  nothing that runs (the simulator takes a value when an analysis starts).
* `Cancel` does not take back a row that the sheet's own row editor wrote: that row was written
  at its own `OK`, as before this item.
* The form has one size for both tabs, set when it opens (`ase::ui::gopt_one_size`): the larger
  of what the two pages ask for, and no taller than the screen less a margin (the room a title
  bar and a panel take is not known to it). On a screen shorter than that page, and while the
  shared line holds a long sentence of a load, the page in front is cut above that line; the
  buttons stay. The form does not follow a later change of what its pages ask for.
* The list's row editor says its refusals (a value the option does not take, a name that is no
  plain word) only in the Command window, which can lie under the form; where the row changed
  under the editor, the door's refusal closes the editor and what was typed there is gone.
* The netlist's text is kept against the file's size and its time in whole seconds. A text read
  from a file written within the last two seconds is read again at the next look; a file written
  again with the same size and then given its old time by hand keeps the text read first.
* An edit of a row on the list is written where the row at its place still has the name AND
  the value the editor opened with; else nothing is written and one sentence says so. Of two
  rows that hold the same name and the same value the edit goes into the one at the place.
* The sentence of a load stays on the form until a key or a click in a field of `Global`, the
  next load, or the form's end.
* Dragged shorter than its rows, the form cuts the rows above the buttons; it does not scroll.
* The meaning of `gminsteps` and `srcsteps` above 1, and the override `xtrtol`, are read in the
  source of the user's build, not measured.

## Open

1. **`OK` and `Cancel`, or each field written at once.** The form had one button, `Close`, and
   every row was written at its own editor's `OK`. Built: `OK` and `Cancel` for the `Global`
   tab, as the item's brief asks. The other way: a field written when the keyboard leaves it,
   and the one button `Close`.
2. **What a field of a circuit-dependent default shows.** Built: the figure with its rule in
   brackets (`7 (1 with a code model)`). The other way: read the netlist for an `A` device and
   show `1` or `7`.
3. **A sentence in the Command window too when a load drops what was typed.** Built: the
   sentence stands on a line both tabs of the form share, above the buttons. The other way: the
   Command window as well (the Waveforms window can cover the form after a load).
4. **`gmin` and `chgtol` of zero or below.** Built: taken, because a run on both executables takes
   them and ends as the default does. The other way: refuse them as figures that are no setting.
5. **The line under the list calls the option table's figure "the default"**
   (`CHANGED from the default 1e-3`, `SET to this simulator's own default`), while `Global`
   shows the executable's own answer. Not changed: the wording of that line is among the
   sentences of issue 1441 that still wait for the user's word (the open ruling `1441`). The
   other way: `CHANGED from the documented default 1e-3`, and the executable's own figure for an
   option of the `Global` tab.
6. **More options on the tab** (`xmu`, `itl2`, `pivrel`, `pivtol`, `rshunt`, `cshunt`): each is
   one row of the table; `rshunt` and `cshunt` need a way to show a default that is "none".
