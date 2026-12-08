# 1984 — ASE-L: `Run` with no netlist says why over the status bar, a refused run no longer stands under the notice of an older netlist, and `Delete` again works after a delete that failed

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=5`

Item R of the eighth round of the batch `doc/claude/left_1915_batch/`: three cards of the batch's
decision page, answered by the user late on 2026-12-07
(`run-with-no-netlist-says-why-in-the-command-window-alone`, option `bar`;
`op-cards-notice-over-a-refusal-that-wrote-no-netlist`, option `repair`;
`delete-again-after-a-failed-delete-answers-nothing-selected`, option `keep`), built, read by a
second reader (`/home/analog/gbs15/driver/verify8_R.md`) and repaired in a second and a third
pass on 2026-12-08. Receipt: `doc/claude/left_1915_batch/receipts/R8-R-fix.md`. Suite:
`tests/headless/test_ase_run_says_no_netlist_1984.tcl`.

The rule of the item: a press that starts nothing says ONE sentence of its own over the status
bar of the session window, with its cure, and an older notice does not stand under it.

## 1. Simulation > `Run` with no netlist in the run directory

**What a designer did and saw.** Simulation > `Run` in an ASE-L session window whose run
directory holds no netlist (a second session window with a run directory of its own; a netlist
file removed by hand): `Status: Error` on red and nothing else in that window. The reason,
`ase: no netlist artifact: … (run Simulation > Netlist > Recreate first)`, was in the Command
window alone, which can lie under the schematic window.

**What it does now.** `Status: Error`, and the sentence stands on the line over the status bar of
the window the entry was pressed in, and in the Command window once:

> ase: no netlist to run: …/bench.spice is not there, and Run simulates the netlist on disk
> without writing one. Press Simulation > Netlist and Run, or Simulation > Netlist > Recreate and
> then Run.

Both cures were followed as written, right after the refusal. Netlist > `Recreate`: the sentence
goes, the bar shows again what it showed before the refusal (the green `Ready` of the last run;
after a run that FAILED, that run's red `Error`), the netlist is there, and `Run` then runs.
`Netlist and Run`: the netlist is written and the run goes to the green `Ready`, the line gone.
In a second session window the sentence names that window's run directory and the first
window's bar is untouched.

`Run Campaign`, `Re-run Point` and the run key on the sheet write the netlist themselves, so
they never meet this refusal (pressed by the second reader).

## 2. A run refused before any netlist, and the notice of an older netlist

**What a designer did and saw.** A bench edited with the autosave off and netlisted: the netlist
is written without its device OP save cards and the notice says so over the status bar
(`ASE: no device OP save cards were added … The netlist was written, without the cards …`,
issue 1938). Then, from inside a block, with the bench above edited and the autosave off,
`Netlist and Run` is refused before any netlist is written. The refusal's sentence was in the
Command window alone, and under the red `Error` stood the notice of the earlier netlist: "The
netlist was written", over a press that wrote none.

**What it does now.** The refused press says its own sentence over the status bar, with its
cure, as it says it in the Command window:

> ase: 'bench.sch', a sheet above this one, has unsaved edits and the autosave backup is off.
> Netlisting the design from here goes up through that sheet and comes back down, and ASE-L makes
> that trip only with the autosave on. Switch the autosave on again, then press this again (type:
> set autosave_backup 1 in the Command window). Nothing was changed: the edits are in that
> sheet's autosave file, and your own way up reads them from it.

The notice does not stand while that sentence does (a notice never takes a refusal's place).
The notice is kept by sheet: it stands for as long as the sheet's last netlist was written
without its cards, and the next netlist of the sheet that has them ends it. So when an entry
then works and the refusal's sentence goes (Netlist > `Display`), the notice comes back, with
the word the bar showed before the refusal. The cure as written (the autosave on, `Netlist and
Run` again, still in the block) runs to the green `Ready` with no line, and the way up shows
the bench with its edit, not saved.

**The same for every run that started nothing.** Every refusal of `Netlist and Run` and `Run`
that was not one of the kinds cured earlier (a run under way, a row the run's check kept, the
run directory) showed `Status: Error` with the reason in the Command window alone. They all
put a sentence over the status bar now, and the session window comes in front of the sheet for
it, also when the run key was pressed in the schematic window (the keyboard stays on the
sheet). Measured for a simulator that cannot be started, whose sentence names its cure.

## 3. A run refused for an output's name

**What a designer did and saw.** An output asks for something the netlist on disk does not
have: a net renamed on the sheet since that netlist, or a netlist of another circuit in the run
directory. `Run`: `Status: Error` on red; over the status bar the offer `Apply Corrections` when
there was something to correct automatically, and NOTHING when there was not. The reason, about
a dozen lines, was in the Command window twice. With the notice of an earlier netlist standing,
that notice stood under the red `Error`.

**What it does now.** One short sentence over the status bar: which output, what the netlist on
disk does not have, and the cure that can be pressed. As printed at the user's start line
(`tb_bandgap`, 1366x768; two or three text lines, in view):

> ase: the run was not started: the output 'v(vbg2)' asks for voltage 'vbg2', which the netlist
> on disk does not have. The sheet is newer than that netlist: press Simulation > Netlist and
> Run. The full reason is in the Command window.

(a net renamed on the sheet after the netlist was written, the output asking for the new name;
`Netlist and Run` then runs). When the session does not know the sheet to be newer, `Netlist
and Run` is named first, with the two cases a user knows it by, and the correction of the
name second:

> ase: the run was not started: the output 'v(vbg)' asks for voltage 'vbg', which the netlist on
> disk does not have. Press Simulation > Netlist and Run if the sheet changed since that netlist
> or the netlist is not this sheet's; else correct that name in the Outputs pane (Edit… on the
> row). The full reason is in the Command window.

The session knows the sheet to be newer when the bench or a block was edited after a netlist
ASE-L wrote from the sheet with nothing unsaved, or when the saved sheet's file is newer than
the netlist's. It cannot know it for a sheet edited again while it was already unsaved (a net
renamed, `Netlist and Run`, the name put back, `Run`): there the first cure named is the right
one, and it runs. With several outputs the sentence counts them and names the first (`14
outputs ask for something the netlist on disk does not have (the first: '-i(v2)' asks for
current 'v2')`). For names in an include file it reads `1 .nodeset/.ic name in the include file
names something the netlist on disk does not have. … else change it in the file (Setup >
Include Files…).` Three text lines at the session window's width, in view.

When a correction can be made automatically the offer `Apply Corrections` stands under the
sentence, next to the status bar, with its own words and its two buttons, as before; the
sentence does not speak of it. `Dismiss`: the offer goes and the sentence stays (it is still
true). `Apply Corrections` (for include files: after its question, `OK`): the names are
rewritten, the offer and the sentence go, and the status reads `Ready` again; `Run` then runs.
The long reason is in the Command window once. An older notice does not stand under this
refusal either.

## 4. `Delete` again after a delete that failed

**What a designer did and saw.** Results > `Delete…` on a saved result whose folder cannot be
written says `Delete failed: … make that folder writable, then press Delete again.` Followed as
written, `Delete` answered `Nothing selected.`: the list had been filled anew and the row's
selection was gone.

**What it does now.** Of the results that were asked, those still in the list stay selected
after the delete, whatever the kind of failure. The folder made writable and `Delete` pressed,
with no click in the list: `Deleted 1 saved result.` Of two asked with one deleted and one not,
only the one that is still there is selected; a row that was not asked is not. After a delete
that worked nothing is selected: `Delete` once more answers `Nothing selected.`, asks nothing
and removes nothing.

## 5. The session window minimized when a line comes

A line over the status bar that came while the session window was minimized (the run key's
refusal, pressed in the schematic window) made the window taller by the line; brought back, it
stood higher than the user had put it, and stayed there when the line went. The window now
holds its size while minimized too: it comes back at the place and the size it had (measured
at the user's start line, 1366x768: `1047x546+317+162` before, with the line, and after it).

## Limits

- Except for section 3, the sentence over the status bar is the Command window's sentence,
  word for word. A refusal that names no cure there names none over the bar either.
- The notice of a netlist written without its cards is kept by sheet (issue 1938), not by
  netlist file: see Open 3.
- A failed delete that takes the result off the list (`It is off the list now …`, `the files of
  … are gone …`) leaves nothing to select: its sentence says to remove the folder by hand.
- The rows about the session window and the Delete dialog need a display; with none the suite
  prints one `skip:` line for them.

## Open

1. The sentence of a simulator that is not there is said twice in the Command window (before
   this issue too); over the status bar it stands once.
2. With the session window minimized, the run key's refusal shows nothing on the screen (the
   window stays minimized, the Command window stays under the sheet): whether a refusal may
   bring a minimized window back is the user's to say.
3. The notice `… The netlist was written, without the cards …` still stands after the netlist
   file was removed by hand, and it shows in a second session window on the same bench whose
   run directory holds no netlist (measured; so before this issue). A cure keeps the reason by
   netlist file. Not built here.
4. After `Apply Corrections` the status word comes back (`Ready`) on the resting colour, not
   on the green of the last good run: the press writes the bench, and a write of the bench
   takes the colour off, as everywhere.
5. The sentence for names in include files gives a count and no name; the names are in the
   Command window and in the offer's question.
