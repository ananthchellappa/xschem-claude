# 1958 — The autosave file is written beside the old one and renamed

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=4`

One card of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user
on the evening of 2026-12-07 (`failed-autosave-write-says-nothing-at-the-edit`, option
`rename`) and built in its seventh round. Receipt:
`doc/claude/left_1915_batch/receipts/R7-W-fix.md`. Suite:
`tests/headless/test_autosave_written_beside_and_renamed_1958.tcl` (registered, both arms).

## What a user did and saw

Nothing on screen. Read in the code (issue 1952, Limits): every autosave write opened the
autosave file itself for writing, which emptied it first. A write that then failed (a disk that
fills, a quota) left a cut file where the last good copy stood, and that file is what a crash
recovery or the way back up reads.

## What it does now

The sheet is written to a part file beside the autosave file and only a whole file takes the
autosave file's name. A write that fails removes the part file and leaves the autosave file of
the last good write as it was. The write after an edit and the write at the way down are the
same function (`write_backup()`, `src/save.c`), so both do it.

- The part file is `.<cell>~.sch.<process number>.part` in the cell's folder (for `tb.sch`:
  `.tb~.sch.12345.part`): hidden, and ending in neither `.sch` nor `.sym`, so nothing that
  looks for a cell or for an autosave file takes it for one. It exists only during a write.
- **A part file whose process is gone is removed** (second pass). A process killed between the
  write and the rename leaves its part file beside the cell; the second reader made that kill
  and found the file listed by a file chooser with the filter `*` and by `git status`, and
  removed by nothing. It is never read. It is removed at the next good autosave write that
  makes the cell's autosave file this window's (the first edit of the next session), and
  whenever the cell's autosave file is removed (a save, a discard). A part file of a process
  that lives is left alone.
- **A read-only autosave file is not replaced.** A rename needs only the folder and would have
  replaced it without a word; the write answers "not written" before anything is written, as
  the open for writing did, and the way down's refusal of issue 1952 means what it meant.
- **A file that is not this window's is never renamed over.** The first write over a file this
  window did not write (a leftover the user did not take, another session's) is made in place,
  exactly as before; the file is this window's from then on and later writes go beside it.
- **A folder that takes no new file** (not writable) while the autosave file itself can be
  written: the write is made in place, as before, so what worked there keeps working.
- **A folder standing in the file's place**: the rename fails, the part file is removed, the
  write answers "not written".

## What was measured, and what was not

- Measured, from disk (the suite's rows, seen red on the code before): a second name given to
  the autosave file before the next edit still holds the last good bytes after that edit's
  write and after the way down's write, and the autosave file is a new, whole file; nothing is
  left beside the cell after a write, after a refused write and after a rename that failed.
- **A write that fails half way was not made** (it needs a disk that fills). What is measured is
  what makes the promise true: the last good file's bytes are never touched by the next write.
- **A leftover part file** was planted by hand under the number of a process that has ended and
  under the number of one that lives: neither is read as the cell or offered as its autosave
  file; the first is removed by the next good write, by a discard and by what a save does to
  the autosave file; the second stays; a name that is not exactly a part file of the cell is
  not touched (rows N1 to N6).

## Limits

- **The newest edit of a killed session can be only in its part file**, which is never read: the
  next start reads the autosave file, which holds the write before it (the second reader's
  kill: the autosave file held one edit, the part file two).
- The removal at a write is made when a window takes the autosave file as its own, not at every
  edit: a part file left while this window already holds the cell's autosave file goes at the
  save or the discard.
- The two in-place cases above (a file not this window's, a folder that takes no new file) can
  still leave a cut file when their write fails, as before.
- **An autosave file that is a symbolic link becomes a plain file at the second write**; before,
  the link's target was written (measured by the second reader, `p7_1958.tcl` case c).
- **The write costs more**: 1.7 to 2.9 ms an edit on a 244 KB sheet against 0.3 to 1.1 ms before
  (the second reader, 200 edits on a scratch copy of `0_examples_top.sch`, load 13 to 14).
- The file's mode after a write is the one a new file gets, not the old file's.
- Nothing is said at the edit whose write failed (the card's other option, not chosen).

## Open (the user's to decide)

1. **The part file is hidden from nothing but a `*.sch` filter** while its process lives, and is
   not named in the tree's ignore rules. The other choices: a name the file chooser's `*` does
   not list, or a line in the ignore rules.
2. **The first write over a file that is not this window's is made in place**, as the brief of
   this item asked ("never rename over an autosave file that is not this window's"). The other
   choice: write beside and rename there too.
3. **A folder that takes no new file**: written in place (built, so that an autosave that
   worked keeps working), or refused.
4. File > Save writes the saved file in place as it always did (issue 1952, Limits).
