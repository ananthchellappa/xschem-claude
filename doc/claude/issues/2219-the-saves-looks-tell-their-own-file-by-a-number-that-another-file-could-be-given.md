# 2219 — The save's looks told "the file I wrote" by a number that another file could be given

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=3`

Item Z of the twelfth round of the batch `doc/claude/left_1915_batch/`: a repair of the tenth
round's own work (issue 2036) and of the look it sits on (issue 1990), found by a whole
regression of 10 December 2026. No card: nothing a designer sees changes, except in the case
below, which ended wrong. The receipt is `doc/claude/left_1915_batch/receipts/R12-Z-fix.md`;
the probes and logs are in `/home/analog/gbs15/R12/Z/`.

## What a user did and saw

A save writes a hidden file beside the cell, looks whether the hidden name still is the file it
made (issue 1990), renames it into the cell's place, and looks at the cell's name once more
(issue 2036). Both looks asked the same thing of the name: is this the file I made, told by the
file's device and its file number, which were noted when the hidden file was made.

The editor had closed the file before either look. A file's number belongs to it only while a
name or an open program holds the file: the moment another program deletes the name, the
number is free, and the next file made in that folder can be given it.

- **After the rename.** Another program replaced the cell file, by delete and create, in the
  instant after the save had put it in place. Its file could be given the number of the file
  the editor had written. The look then said "it is the file": `xschem save` answered 1, the
  `*` went, the autosave file was removed, and the sheet with its edits was in no file.
- **Before the rename.** The same swap at the hidden name: another program's file, with the
  freed number, was renamed into the cell's place as the editor's own. The save answered 1
  and the cell held that program's file.
- **The autosave write** asks the first look too: the autosave file (`cell~.sch`) then held
  another program's file, and the window took it for its own.

Which number the disk hands out depends on what else is free. Usually the old cell file's
number, freed by the rename, is lower and is given first: the swapped-in file differs and the
look sees it. When any other program has just made a file in the folder, that lower number is
gone and the swapped-in file gets the written file's number. That is how the gate met it: row
`L4` of `tests/headless/test_save_looks_at_the_name_once_more_2036.tcl` was red once in a
whole regression whose other lane wrote scratch files nearby, and green alone.

Pathological for a designer (it needs another program that replaces the cell at that instant),
but the data ended wrong with no word.

## What it does now

The editor keeps the file it made open, by a second descriptor taken when the hidden file is
made, until the last look that needs it is done. While it is open the file's number cannot be
given to any other file, so device and number tell the truth again:

- another file put under the cell's name after the rename is seen whatever number the disk
  would have handed out: the save answers 0, the `*`, the autosave file and the window's name
  stay, and the alert of issue 2036 says so (`save_not_in_place_alert`): "'tb.sch' was NOT
  saved: right after its new file was put in place, that name in its folder (...) did not lead
  to it any more. Another program or person put a link or another file there, or took the name
  away; nothing there was touched. The unsaved edits are still in the window, and the title
  keeps its *." and "To keep them: File > Save as, and give another name." Nothing is removed
  or written;
- another file put under the hidden name before the rename is not renamed into the cell's
  place: it is taken away as issue 1990 rules, the save answers 0 with the alert of a write
  that failed (Limits has its words), the `*` stays, and the cell is byte for byte as it was.
  File > Save pressed again right after saves the sheet (followed: the answer 1, the edit in
  the file);
- the autosave write: the autosave file stays the one of the last good write.

No new sentence, no door asks more or less, a save that worked before works as before.

## How it is built

In `src/save.c`: `Part_id` (the identity of the made file) carries the second descriptor;
`part_open_new()` takes it with the identity, before the suites' stand-in for a full disk can
turn the first descriptor elsewhere, and marks it not to be handed to a program the editor
starts. `part_id_done()` gives it back. `beside_close()` gives it back on every road (a write
that failed, a hidden name that is not ours, bytes that go in place, a rename that worked)
unless its caller looks once more (`Beside_write.look`, set by `save_schematic()` alone),
which then gives it back right after `save_name_holds_it()`. A rename that is refused while
the descriptor is open gives it back and is tried once more before anything goes in place. `write_backup()` gives it back
right after `part_is_ours()`. Before bytes are put in place (`part_bytes_in_place()`) the
descriptor is always given back first: a removed hidden file returns its room to a full disk
only when nothing holds it open (issue 1974's rule).

The other places in `src/save.c` that compare a device and a file number were read and are
left as they are; the receipt lists each with the reason it is sound.

## Limits

- **Where no second descriptor can be had** (the process is at its limit of open files) the
  looks go by device and number alone, as they did before this issue. Not driven.
- A swap made after the last look is not seen, as a file replaced right after any save is not
  (issue 2036's limit stands).
- Between the first look and the read-back of a hidden file whose bytes go in place (a file
  with a second name, another user's file, a rename that is refused) the descriptor is already
  given back, for the room on a full disk: that instant is as it was before this issue.
- **The alert at the look before the rename names a cause that is not the cause.** It is the
  alert of a write that failed with no error from the system (`save_write_failed_alert`), as
  issue 1990 left it for a link under the hidden name: "'tb.sch' was NOT saved: the new file
  could not be written in full. The disk of its folder (...) is full, or a quota stops the
  write. The file on the disk is the one of the last good save. The unsaved edits are still
  in the window, and the title keeps its *." and "To keep them, free some space there and
  save again (File > Save), or save the sheet in a folder that has room: File > Save as, and
  choose another Library in the form." The disk is not full: another program replaced the
  hidden file. What it says of the file and the edits is true, and the cure it names first
  works. Not changed here (Open 3).
- **A file system that will not rename a file that is open.** The hidden file is open while
  it is renamed. A rename that is refused then is tried once more with the file let go
  (`beside_close()`), so such a file system renames as it did before this issue, and the look
  after the rename goes by device and number alone there. A real file system of that kind was
  not met and not tried (nothing was written on a Windows drive): the second try is driven by
  row `Z2219-6`, which closes the folder to writing for the first try only.
- **A second checks' door stands in the product:** the Tcl variable `::part_last_look_for_test`
  is read at the look before the rename, and once more between the two tries of a rename that
  was refused, and nothing is done with it; a suite's read trace swaps the hidden name, or
  closes and opens the folder, at those calls (as issue 2036's `::save_last_look_for_test`).
  Nothing in the product sets it.
- The rows that force the bad order need a disk that hands a freed number to the next file
  made in the folder, and no other writer that takes it at that instant; they prove it first
  on files of their own and print `skip:` where the proof does not hold. The rows that read
  which files the process holds open need `/proc/self/fd`; elsewhere they print `skip:`.
- Windows was not built here; the looks are inside the unix part of the code and answer 1
  there, as before.

## Open (the user's to decide)

1. The second checks' door (Limits). It is what lets a row swap the hidden file at the look
   before the rename; the alternative is no forced row for that look, which is then covered by
   the row of the look after the rename and by reading. Issue 2036's Open 1 asks the same of
   the first door.
2. Where no second descriptor can be had the save goes on with the older, weaker look. The
   alternative: such a save is refused with the alert of a write that failed, and the designer
   cannot save until files are closed.

3. The sentence at the look before the rename (Limits) names a full disk or a quota. The
   alternative: there the save says the sentence of issue 2036 (another program or person put
   something under the name), or one of its own. Older than this issue (issue 1990's refusal
   says the same); a new sentence is the user's.

## Suite

`tests/headless/test_save_looks_at_the_name_once_more_2036.tcl`, rows `Z2219-1` to `Z2219-6`
and row `L4`: the bad order forced at each of the three looks, each row proving first on a
file nobody holds that this disk hands the number over; the made file held open at each look;
every road of a save, of the autosave write and of Make schematic from symbol leaves no file
of the folder open; a rename refused once is tried again with the file let go, and the cell
is then the file that was written, not a file written over in place. Every line of the cure taken out alone turns a row red (the receipt has
the table).
