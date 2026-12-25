# 2391 — The session log's head names the program that wrote it and the commit that program was built from

**STAMP:** `v1 claim=fixed tree=88f7281c6 stamped=2026-12-24 fix=taken open=3`

A session log found later now says which xschem wrote it: two comment lines after the folder's
line name the real file the program ran from and the version with the commit recorded when the
program was built. `xschem --version` and Help > `About XSCHEM` show the same commit, and a
script reads it with `xschem get build_commit`. Suite: `tests/headless/test_log_head_names_program_and_commit_2391.tcl`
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
written as they were, but for a folder's name that holds a line end, below):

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
carriage return as `\r`), the byte 0x1a as the four characters `\x1a`, and a path that ends in
a backslash gets a space after it, so that nothing of a path runs and no line after it is lost
when the log is given again. (The byte 0x1a is where Tcl's `source` ends a file: with a raw one
in the head, the log given again ran none of the session's lines and the replay still said it
had gone well.) Where nothing is known the line says `unknown`.

- On another unix with no `/proc/self/exe`: the name as the program was started, a bare name
  looked up on the entries of the PATH, then resolved by `realpath()`. An empty PATH entry is
  not tried (a shell takes it for the folder it stands in), and with no PATH nothing is looked
  up: the line then holds the bare name as it was started.
- On Windows: the name as the program was started, not resolved.

**The folder's line** (`# cwd:`) is written the same way now. It was written raw: started in a
folder whose name holds a line end, the log's third line ended there and the rest of the name
stood on a line of its own, where it RAN as a command when the log was given again. Now the
line end is written as `\n` inside the one comment, a carriage return as `\r`, the byte 0x1a
as `\x1a`. A folder's name with none of these and no backslash at its end gives the same line
as before. **The launch line** (`# launch:`) writes the byte 0x1a as `\x1a` too; it was raw
there, and a program path or an argument typed with it ended the replay at the head.

**The version line** holds the version and, after the word `commit`, ONE word recorded when the
program was built:

| the word | when |
|---|---|
| `88f7281c6` | the abbreviated commit of the git checkout the program was built in; its length is git's own (`git rev-parse --short`, the setting `core.abbrev`) |
| `88f7281c6+` | the same, where tracked files under `src/` differed from that commit at the build |
| a text of the builder's | given at the build in `XSCHEM_COMMIT` (below) |
| `unknown` | the source was no git checkout, git was not there, or the build hands no word over |

**When the word moves.** The word is taken by `src/build_commit.sh` when `src/Makefile` makes
`build_commit.o`. That object is made again whenever another object of the program was
compiled again, and whenever a run-time file that `make install` ships from `src/` changed:
the Tcl files, the awk scripts, the key and menu tables, the help texts (the install list of
`src/Makefile.in`; the rule reads that list, there is no second one). So after a pull or an
edit that changes only Tcl, `make` compiles `build_commit.c` alone, links, and the program
names the commit it now runs from; with an edit that is not committed the word carries the
`+`. A make that finds nothing to do takes no word and runs nothing: `make -q -C src` answers
0 on a built tree. The cost: after an edit of a Tcl file `make -q -C src` answers 1 until a
`make` is run (the program itself is as it was; the suites need no make for a Tcl edit).
A commit that changes no file under `src/` leaves the older commit in the program, and source
changes that were built before they were committed leave `<the commit before>+` in it. To
take the word anew without any change: remove `src/build_commit.o` and run `make`.

The generated `src/Makefile` therefore names a shipped file on three lines (the line `SHARES`,
its install line, its uninstall line): `grep -c <file> src/Makefile` answers 3 where it
answered 2. `xschem_subcommands.txt` is not in `SHARES`: a rule of that Makefile makes it, and
the rule of `build_commit.o` names it by itself.

**A shipped file that is not there** (a `src/Makefile` generated for another commit's list: a
checkout of an older commit in a built tree, a landing that removed or renamed a shipped file
with no `./configure` after it) does not stop the build. For each such file make prints one
line, `xschem: src/<file> is in the install list of the generated src/Makefile and is not
there: run ./configure again, or put the file back (the build goes on without it)`, and goes
on. Until the file is back or `./configure` ran, every `make` prints the line, compiles
`build_commit.c` and links, and `make -q -C src` answers 1. The command looks before it
speaks: a make told to make everything again (`make -B`) runs it for every file of the list,
and it says nothing of a file that is there.

The script only reads the checkout: it asks git with `GIT_OPTIONAL_LOCKS=0` and through `git
status`, which then takes no lock and does not write git's index (a `git diff` would write it
where a file's time changed and its bytes did not). With a lock file of another git command
standing in the checkout the word still comes out and the lock file stands.

git is asked first with `GIT_DIR`, `GIT_WORK_TREE` and `GIT_INDEX_FILE` dropped from the
script's environment, so that it finds the checkout from the folder. Two places set them
for a build that a hook starts: the commit hooks of a linked worktree get `GIT_DIR` naming
the worktree's own folder under `.git/worktrees/` and no `GIT_WORK_TREE`; a git started with
`--git-dir=.git --work-tree=.` hands its hooks `GIT_DIR=.git` and `GIT_WORK_TREE=.`, right
only at the checkout's top. In both the word was `unknown`. (The hooks of a commit, a
checkout, a merge and a pull in an ordinary checkout get no `GIT_DIR`; the word was right
there already.) A `GIT_DIR` that names another repository gave that repository's commit. Only where the
folder is tracked by no checkout is git asked with the environment as it was given: a source
folder whose repository is kept elsewhere and named by `GIT_DIR` takes that repository's word.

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
Help > `About XSCHEM` shows `Built from commit <word>` on a line under the version.
`xschem --version` (and `-v`) with `--logdir <folder>` beside it answers and opens no log
there, and makes no folder: a question for the version alone is no session. (It made a log
file in that folder before.) The version option does not end the program where it is read:
with something given to run after it (`--script`, `--command`, `--tcl`, `--preinit`, a
sheet's name) it is a session like any other and its log is written, as before.

**The other builds.** The CMake build compiles every `src/*.c`, so it compiles
`build_commit.c` and hands it no word: `unknown`. The two Windows project files under
`XSchemWin/` name the new file and hand it no word: `unknown`.

## Limits

1. **The word is the commit of the last make that found something of the program changed, not
   of the checkout as it is now.** After a pull or an edit of a C file or of a run-time file of
   the install list, the word is the older one until `make` is run. After a commit that changes
   no file under `src/` (papers, tests, library symbols) no make has anything to do and the
   program names the older commit. The symbols under `src/systemlib/` and the files of `utils/`
   are installed by folder and are not in the list: a change of only those moves no word.
2. **The mark looks at tracked files under `src/` only**, at the moment `build_commit.o` is
   made: a changed paper, test or library symbol sets no mark; a file that is not tracked sets
   none; a change made after that sets none until the next make that has something to do.
3. **A source folder that lies inside another git checkout** (an unpacked archive inside a
   packager's repository) says `unknown` unless that repository tracks `src/xschem.h` at this
   place; if it does, the word is that repository's commit.
4. **The executable line is read once, at the start**, when the log is opened. A program file
   replaced or removed while the session runs keeps the plain name it had in the head; the
   file at that path may by then be another build. The version line beside it is the word of
   the program that wrote the log.
5. **Windows and unix without `/proc/self/exe`** get what the list above says; neither was
   built or run here.
6. The path and the folder are written in the bytes the system gives. The launch line is
   written as before but for the byte 0x1a. The lines of the session AFTER the head are
   written as before: only the head was looked at for the bytes that end a line or a file.
7. An installed program names the word of its build; `build_commit.sh` is not installed.
8. A log written before this change has three head lines; it is read and given again as before
   (the head is comments; nothing reads the new lines back).
9. **A shipped file that is not there** costs a compile of `build_commit.c` and a link at
   every `make` until it is back or `./configure` ran (above). `make install` then says the
   line, compiles `build_commit.c` and links before it stops at that file's own install line,
   as it stopped before. (So does any `make install` where the word is to be made again, after
   an edit of a shipped file with no `make` between: it compiles and links first, as the
   person who installs.)
   A file put back with the time it had (moved back, where a checkout writes it anew) is older
   than `build_commit.o`: no make has anything to do, and the word keeps the `+` of the make
   that ran without the file.
   The one line is said for the files of `SHARES` only, not for `xschem_subcommands.txt`
   (make makes that one) and not for the files installed by folder.
10. **The script drops three names of git's environment** (`GIT_DIR`, `GIT_WORK_TREE`,
    `GIT_INDEX_FILE`) for its first question and no other. A folder that no checkout tracks,
    with `GIT_DIR` naming a repository that tracks a file `xschem.h` at its top, takes that
    repository's commit: there the environment is all that says where the folder belongs.
11. `xschem --version --nolog --logdir <folder>` ends as before with the words that the two
    options exclude each other, after it printed the version.
12. `make -t` (touch in place of make) with a shipped file missing makes an EMPTY file of its
    name, as it does for any target that has a rule; `make -q` then answers 0.

## Open

1. **The word also moves when only a run-time file under `src/` changed** (built so: a pull of
   Tcl alone followed by `make` otherwise left the older commit in the program and in every
   log's head, and nothing said so). Its cost: `make -q -C src` answers 1 after an edit of a
   Tcl file until a `make` is run, so a check that asks "is the tree built" says no there. The
   other way: the word moves only when C is compiled; `make -q` then stays 0 after a Tcl edit
   and the program names an older commit than the Tcl it runs.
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
- **F1, F2**: started IN a folder whose name holds a line end and a command after it: the
  folder's line is one comment; the log given again sets nothing and makes no file. (H2 holds
  the folder's line of a plain name byte for byte.) **F3**: the same with a carriage return,
  proved by the log given again through the door (for `eval` a carriage return is no line
  end; for the door's `source` it is one).
- **X1 to X3**: the byte 0x1a in the executable's line alone (the real file in such a folder,
  started through a link of a plain name), in the folder's name, in the program's path as
  typed: the line holds the four characters, the log holds no such byte, and given again
  through the door the session's line runs.
- **V1 to V5**: the version line equals what the script reads and what the version option
  prints; the first line of the version option is as it was; the word's alphabet; the version
  option alone with `--logdir` beside it opens no log and makes no folder (five ways to give
  it, the one with `--nolog` ending as it did); with a script or a command to run after it,
  the session's log is written.
- **S1 to S7**: the word `build_commit.sh` prints: in this tree; where there is no tracked
  source; with no git on the PATH; given from outside; in a checkout of the row's own with
  nothing changed, a tracked file changed outside the folder, a file that is not tracked, a
  tracked file changed in the folder. **S8, S9**: git's index is the same file after the
  script where a tracked file's time changed and its bytes did not; with a lock file standing
  the word comes out and the lock file stands. **S10 to S13**: under `GIT_DIR=.git` with
  `GIT_WORK_TREE=.`, under `GIT_DIR=.git` alone and under `GIT_DIR` naming the checkout's own
  git folder by its full path (the two places above); under a `GIT_DIR` that names another
  repository; under both names set to this checkout; in a folder no checkout tracks with
  `GIT_DIR` naming a repository. **S15**: with `GIT_WORK_TREE` naming another folder and with
  `GIT_INDEX_FILE` naming another repository's index. **S14**: with `core.abbrev` 5 in the
  row's checkout the word is git's five characters.
- **B0 to B6**: the rule of `src/Makefile`, word for word, run in the suite's own folder over
  the tree's objects and run-time files with a text given (on the make command line; in the
  environment): the rule names the objects, the script and the list, each by its own word;
  no name of the list is the target of another rule of the generated `src/Makefile`; the
  rule for a missing file has one silent command that names its file and the cure, and the
  install rule follows it (the generated file is whole); the same bytes twice; the text in the log's head, in the script's answer, in the version
  option; asked right after the build, make finds nothing to do.
- **B7 to B9**: the same rule in a small build of the rows' own (two objects, two run-time
  files; every file's time is set, no row waits for a clock): after a run-time file changed,
  after an object was written again, after the script changed, make compiles `build_commit.c`
  alone and links, and then has nothing to do; with a run-time file gone, make ends well,
  says ONE line that names the file and the cure, makes the word, and asks for a make until
  the file is back. **B10**: `make -B` says that line of no file that is there, and once for
  a file that is gone.
- **A1** (the display): Help > `About XSCHEM` shows the commit under the version; its Close
  button comes into view within the row's wait, is as large as it asks to be and inside the
  screen, and the dialog's lower edge is on the screen.
- **R1, R2**: a log given again in a fresh xschem through the door (the door's own answer is
  read, and the sheet) ends where its session ended; nothing of a folder's name runs. **L1**:
  the suite's own session log (the arm with a session log).

Readers of the head in other suites: the two that keep every comment line of a log
(`test_a_replay_goes_on_where_its_session_went_on_2358`,
`test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363`) leave the two new lines out
with the head's other lines. `test_snprintf_fmt_1608` links `src/util.c` alone and has a
stand-in for `xschem_build_commit()`.

## Related

- `doc/claude/specs/action_logging.md`, section 1: the head's lines.
- `init_action_log()`, `program_file()`, `head_comment()`, `snapshot_launch_line()` (`src/util.c`);
  the name `cli_opt_version` (`src/options.c`); `xschem_build_commit()`
  (`src/build_commit.c`); `src/build_commit.sh`; the rule `build_commit.o` and the list
  `SHARES` in `src/Makefile.in`; `print_version()` (`src/actions.c`); the word `build_commit`
  of `xschem get` (`src/scheduler.c`); the proc `about` (`src/xschem.tcl`).
