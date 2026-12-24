# 2391 — The session log's head names the program that wrote it and the commit that program was built from

**STAMP:** `v1 claim=fixed tree=88f7281c6 stamped=2026-12-24 fix=taken open=3`

A session log found later now says which xschem wrote it: two comment lines after the folder's
line name the real file the program ran from and the version with the commit recorded when the
program was built. `xschem --version` prints the same commit, and a script reads it with
`xschem get build_commit`. Suite: `tests/headless/test_log_head_names_program_and_commit_2391.tcl`
(registered, both lists).

## What was asked

The user's words: "For the Xschem.log, do we capture the path to the executable at start of the
log file and the version (commit hash)? Would it not be valuable? Add that to next batch."

The head held a title line, the command as it was typed (`# launch:`) and the folder (`# cwd:`).
The command as typed hides the file: `xschem` typed bare is whatever the PATH finds, a link and
a relative path name something else than the file that runs. The program knew its version
(`XSCHEM_VERSION`) and the clock time of its build (`xschem get build_date`), and no commit.

## What it does now

**The head.** Five comment lines, in this order (the last two are new; the first three are
written as they were):

    # xschem action log
    # launch: xschem --logdir logs bench.sch
    # cwd: /home/designer/work
    # executable: /opt/xschem/bin/xschem
    # version: 3.4.8RC commit 88f7281c6+

**The executable line** holds the real file the program runs from. On Linux it is the kernel's
own answer (the link `/proc/self/exe`), so a start through a symbolic link, by a bare name found
on the PATH or by a relative path all give the same full path of the file itself. Everything
after `# executable: ` up to the line's end is the path. The line stays ONE Tcl comment whatever
the path holds: a line end inside a folder's name is written as the two characters `\n` (a
carriage return as `\r`), and a path that ends in a backslash gets a space after it, so that
nothing of a path runs and no line after it is lost when the log is given again. Where nothing
is known the line says `unknown`.

- On another unix with no `/proc/self/exe`: the name as the program was started, a bare name
  looked up on the PATH the way a shell does, then resolved by `realpath()`.
- On Windows: the name as the program was started, not resolved.

**The version line** holds the version and, after the word `commit`, ONE word recorded when the
program was built:

| the word | when |
|---|---|
| `88f7281c6` | the abbreviated commit of the git checkout the program was built in |
| `88f7281c6+` | the same, where tracked files under `src/` differed from that commit at the build |
| a text of the builder's | given at the build in `XSCHEM_COMMIT` (below) |
| `unknown` | the source was no git checkout, git was not there, or the build hands no word over |

**When the word moves.** The word is taken by `src/build_commit.sh` when `src/Makefile` makes
`build_commit.o`, and that object is made again whenever another object of the program was
compiled again: so the word is the one of the last make that compiled something and linked the
program. A make that finds nothing to do takes no word and runs nothing (`make -q -C src`
answers 0 on a built tree, as before). So a commit that changes only papers, tests or Tcl files
leaves the older commit in the program; and source changes that were built before they were
committed leave `<the commit before>+` in it. To take the word anew without compiling anything
else: remove `src/build_commit.o` and run `make`.

**A word given from outside.** `XSCHEM_COMMIT=<text> make` (the environment) or `make
XSCHEM_COMMIT=<text>` (the make command line) puts that text in place of what git says: for a
packager, and for builds that must come out the same byte for byte. Only letters, digits and
`. _ + -` are kept (any other character becomes `_`), and no more than 40 characters. An empty
text counts as not given.

**Comparing two builds.** Two programs built from the same `src/` at two commits now differ in
the bytes of the word (and in the linker's build id). To compare them byte for byte, give both
the same word: in each tree remove `src/build_commit.o` and run `make -C src
XSCHEM_COMMIT=<one text>` (only `build_commit.c` is compiled, and the program is linked), then
`cmp` the two programs; afterwards remove `src/build_commit.o` and run `make -C src` once more to
put git's word back. The clock time of the build is in the program as before
(`xschem get build_date`): two builds that both compile `scheduler.c` differ in it unless the
compiler is given one clock (`SOURCE_DATE_EPOCH`).

**The same from the program.**

    $ xschem --version
    XSCHEM V3.4.8RC
    Built from commit 88f7281c6+
    Copyright (C) 1998-2024 Stefan Schippers

The first line is as it was (a script that reads it finds what it found). In a script:
`xschem get version` answers `3.4.8RC` as before, `xschem get build_commit` answers the word.

**The other builds.** The CMake build compiles every `src/*.c`, so it compiles
`build_commit.c` and hands it no word: `unknown`. The two Windows project files under
`XSchemWin/` name the new file and hand it no word: `unknown`.

## Limits

1. **The word is the commit of the last link, not of the checkout as it is now.** After a
   commit, a checkout or a pull that changes no C file the program is not linked again and names
   the commit of its last link. The Tcl files beside the program (`src/xschem.tcl` and the
   others) are read at every start: after a change of only those the program runs the new Tcl
   and still names the older commit.
2. **The mark looks at tracked files under `src/` only**, at the moment of the link: a changed
   paper, test or library symbol sets no mark; a file that is not tracked sets none; a change
   made after the link sets none until the next link.
3. **A source folder that lies inside another git checkout** (an unpacked archive inside a
   packager's repository) says `unknown` unless that repository tracks `src/xschem.h` at this
   place; if it does, the word is that repository's commit.
4. **The executable line is read once, at the start.** A program file replaced or removed while
   the session runs keeps the name it had (on Linux a removed file is named with ` (deleted)`
   after it, the kernel's own words).
5. **Windows and unix without `/proc/self/exe`** get what the list above says; neither was
   built or run here.
6. The path and the folder are written in the bytes the system gives, like the folder's line
   above them; the folder's line and the launch line are written as before (a line end in the
   FOLDER's name is not escaped there: not changed here).
7. Help > `About XSCHEM` shows the version as before, without the commit.
8. A log written before this change has three head lines; it is read and given again as before
   (the head is comments; nothing reads the new lines back).

## Open

1. **Should the word also move when only a Tcl file under `src/` changed?** Today it moves when
   C is compiled (Limit 1). One more dependency in the rule would make `make` take the word anew
   after a change of a Tcl file; then `make -q -C src` answers 1 after such a change until a
   make is run. Not built: the checks that ask "is the tree built" would say no after every Tcl
   edit.
2. **The place of the commit in the version option**: a line of its own after the version's
   (`Built from commit <word>`), the first line unchanged. The other way: on the first line.
3. **The mark's reach**: tracked files under `src/` (what the program is compiled from and
   reads at its start). The other way: every tracked file of the checkout.

## Rows

`tests/headless/test_log_head_names_program_and_commit_2391.tcl`. Every row about a log is a
second xschem with a session log of its own; no row holds a commit, only the form of the word.

- **H1 to H4**: the head's lines in their order; the first three as they were; the two new
  lines each one comment (given to a fresh interpreter the head runs nothing and the command
  after it runs); the executable line names the real file.
- **P1 to P3**: started through a symbolic link, by a bare name on a PATH of the row's own, by
  a relative path: the real file. **P4, P5**: the file in a folder whose name holds a space and
  a brace; in a folder whose name holds a line end and under a name that ends in a backslash.
- **V1 to V3**: the version line equals what the script reads and what the version option
  prints; the first line of the version option is as it was; the word's alphabet.
- **S1 to S7**: the word `build_commit.sh` prints: in this tree; where there is no tracked
  source; with no git on the PATH; given from outside; in a checkout of the row's own with
  nothing changed, a tracked file changed outside the folder, a file that is not tracked, a
  tracked file changed in the folder.
- **B0 to B6**: the rule of `src/Makefile`, word for word, run in the suite's own folder over
  the tree's objects with a text given (on the make command line; in the environment): the
  same bytes twice; the text in the log's head, in the script's answer, in the version option;
  asked right after the build, make finds nothing to do.
- **R1, R2**: a log given again in a fresh xschem ends where its session ended; nothing of a
  folder's name runs. **L1**: the suite's own session log (the arm with a session log).

Readers of the head in other suites: the two that keep every comment line of a log
(`test_a_replay_goes_on_where_its_session_went_on_2358`,
`test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363`) leave the two new lines out
with the head's other lines. `test_snprintf_fmt_1608` links `src/util.c` alone and has a
stand-in for `xschem_build_commit()`.

## Related

- `doc/claude/specs/action_logging.md`, section 1: the head's lines.
- `init_action_log()`, `program_file()`, `head_comment()` (`src/util.c`); `xschem_build_commit()`
  (`src/build_commit.c`); `src/build_commit.sh`; the rule `build_commit.o` in `src/Makefile.in`;
  `print_version()` (`src/actions.c`); the word `build_commit` of `xschem get`
  (`src/scheduler.c`).
