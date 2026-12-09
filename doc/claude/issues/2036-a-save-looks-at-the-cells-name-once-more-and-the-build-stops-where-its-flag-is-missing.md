# 2036 — A save looks at the cell's name once more after the file is put in place, and the build stops where its flag is missing

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=3`

Item C of the tenth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page, answered by the user on 2026-12-08
(`link-swapped-in-at-the-last-instant-of-a-save-and-the-save-is-called-good`, option `look`;
`build-on-another-unix-two-feature-level-lines-without-effect-and-a-silent-fallback`, option
`loud`; both from issue 1990's Limits). The receipt is
`doc/claude/left_1915_batch/receipts/R10-C-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/C/`.

## What a user did and saw

**A save called good while the sheet was in no file.** A save writes a hidden file beside the
cell and then renames it into the cell's place (issue 1974); before the rename it checks that
the hidden name still is the file it made (issue 1990). In a folder that others can write, a
link put under the hidden name in the instant between that check and the rename was renamed
into place: the cell was then a link to a file elsewhere, the file the editor had written was
gone, `xschem save` answered 1 and the `*` went. The sheet was in the window only, unmarked.
The card's own measurement (30 seconds of swapping, the cell became a link 3 times) stands;
seen again here on a build that makes the swap at that moment and does not look: the answer 1,
no `*`, the cell a link, the autosave file removed.

**A build that could not refuse a link went on without a word.** `src/save.c` kept a fallback
for a unix whose headers do not declare the flag that refuses to follow a link: the flag then
had the value 0 and an autosave file written in place would be opened through a link. And two
older lines at the head of `src/xschem.h` asked for the feature level of POSIX 2001 under
conditions that were never true, because they stood before the build's settings are read.

## What it does now

**The save looks at the cell's name once more, after the file is put in place.** The name must
lead to the file this save made, told by what the open file was (its device and file number),
not by a path. When it does not (a link stands there, another file, or nothing):

- the save answers 0 (`xschem save` and `xschem saveas`, issue 1993), and a door that asked
  and was answered `Yes` stops, as for any save that did not happen;
- the title keeps its `*`, the autosave file stays, a `Save as` leaves the window under its
  old name;
- nothing is removed and nothing is written: what stands under the name is another writer's;
- one alert says so, and the Command window holds it too:

  > 'tb.sch' was NOT saved: right after its new file was put in place, that name in its folder (/path/to/lib) did not lead to it any more. Another program or person put a link or another file there, or took the name away; nothing there was touched. The unsaved edits are still in the window, and the title keeps its *.
  >
  > To keep them: File > Save as, and give another name.

The cure was followed right after the alert: File > `Save as` under another name writes the
sheet with its edit, the `*` goes, and the link and the file it leads to are as they were.

A cell that is the user's own link is saved through it as before (the look follows the link to
the file that was written), and so is a file with a second name (written in place: nothing was
put in place).

**The build stops where the flag is missing.** The fallback is gone: where `<fcntl.h>` does
not declare `O_NOFOLLOW` at the level `src/save.c` asks for at its head, the compiler stops at
an `#error` that says why and what to do. The two older lines are out of `src/xschem.h`: the
calls they were written for are declared through the build's own setting (`_XOPEN_SOURCE` in
`config.h`), as they always were. The build of this machine is unchanged: built from clean
before and after, the compiler's warnings are the same six.

## How it is built

- `save_name_holds_it()` and `save_not_in_place_alert()` (save.c), called by
  `save_schematic()` after `beside_close()` answered that the file is in place;
  `save_not_in_place_words` and `save_not_in_place_alert` (xschem.tcl) hold the words.
- Only the save asks. The autosave write, Make schematic from symbol and the schematic made
  from a selection are as they were.
- The `#error` stands in the unix part of `save.c`, where the fallback stood.

## Limits

- **A second File > `Save` after the alert** is asked `Has been changed since opening. Save
  anyway?`; its `Yes` writes through the link, into the file the link leads to (a cell that is
  a link is followed: issue 1974's rule). The alert therefore names `Save as` with another
  name, not Save.
- A swap made after the look is not seen, as a file replaced right after any save is not: a
  folder that others can write is not protected against its other writers.
- **The checks' door stands in the product:** the Tcl variable `::save_last_look_for_test` is
  read at the look and nothing is done with it; a suite's read trace swaps the name at that
  call. Nothing in the product sets it (as issue 1990's `::part_file_full_for_test`).
- On a file system whose file numbers are not steady from one call to the next the look would
  refuse every save (issue 1990 has the same limit for its own look). Not driven.
- **No other unix was built.** The stop was seen here by compiling a copy of `save.c` that asks
  for the 2001 level: the compiler stops at the `#error` first. The same copy of the file
  before this change raised nothing about the flag.
- A build that names another feature level on the compiler's command line sees the name
  defined twice in `save.c`, as before (issue 1990, Limits); the file's own level wins.
- **Windows was not built here.** The look and the stop are inside the unix part of the code.

## Open (the user's to decide)

1. The checks' door (Limits). The alternative: no row makes the swap at that moment, and the
   look is covered by reading only.
2. The two older lines were taken out, not moved to where they would take effect: moved, they
   would lower the feature level of every file from the build's own and name the level twice
   in `save.c`.
3. After the alert a second File > `Save` can still write through the link, behind the
   question `Save anyway?`. The alternative: that save is refused for as long as the name is
   not the window's file.

## Suite

`tests/headless/test_save_looks_at_the_name_once_more_2036.tcl` (both registration lists).
Rows L: the name swapped for a link, for another file, taken away; the alert; the cure
followed; a door answered `Yes`; a `Save as`; a cell that is the user's own link; a file with a
second name; the autosave write. Rows B: the source holds no fallback for the flag and stops
there instead, in the unix part; `xschem.h` asks for no feature level; `save.c` asks for its
own before any header.
