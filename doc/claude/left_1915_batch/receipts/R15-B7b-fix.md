# R15-B7b: the session log's head names the program and the commit it was built from (issue 2391)

Built in a linked worktree cut at `88f7281c6`; the tree of before is `5f8a5ae89` (the same
sources). The records of the runs are kept outside the tree, with the batch's other records.
Issue file: `doc/claude/issues/2391-the-session-logs-head-names-the-program-and-the-commit-it-was-built-from.md`.
Suite: `tests/headless/test_log_head_names_program_and_commit_2391.tcl` (registered in `hcases`
and `dcases`).

Functions and procs changed or added: `snapshot_launch_line()`, `program_file()` (new),
`head_comment()` (new), `init_action_log()` (`src/util.c`); `xschem_build_commit()` (new,
`src/build_commit.c`); `print_version()` (`src/actions.c`); the `get` branch of `xschem()`
(`src/scheduler.c`: the word `build_commit`); the proc `about` (`src/xschem.tcl`). New files:
`src/build_commit.c`, `src/build_commit.sh`. Build: `src/Makefile.in` (the rule
`build_commit.o`, the list `SHARES`, the link line), the two project files under `XSchemWin/`.

This receipt describes the last state. Four commits carry the change: the first (the two lines,
the path, the word at a link), a second one after the first was read (the word also moves
with the run-time files; the folder's line; a script that only reads the checkout; Help >
`About XSCHEM`), a third after the second was read and a small fourth after the third was
read (below, "The third commit", "The fourth commit"). The
sections below say where the second changed the first.

## The third commit

- The generated `src/Makefile` names a shipped file on three lines (the line `SHARES`, its
  install line, its uninstall line): `grep -c <file> src/Makefile` answers 3 where it answered
  2. `xschem_subcommands.txt` is taken out of `SHARES` (a rule of that Makefile makes it) and
  the rule of `build_commit.o` names it by itself.
- A file of `SHARES` that is not there no longer stops the build with `No rule to make
  target`: a rule with no prerequisite, `$(SHARES):`, prints one line per such file (the file,
  and the cure `./configure`) and make goes on; until the file is back every make compiles
  `build_commit.c` and links, and `make -q` answers 1. `src/Makefile.in` writes the at-sign of
  that command through a name of its own (`/local/at`): a raw one in the printed text is the
  fence of a name there, and the first try cut the generated Makefile short.
- `head_comment()` and `snapshot_launch_line()` write the byte 0x1a as the four characters
  `\x1a`: Tcl's `source` ends a file at that byte, so a log whose head held one ran none of
  the session's lines when given again, and the door still answered that it had gone well.
- `src/build_commit.sh` asks git first with `GIT_DIR`, `GIT_WORK_TREE` and `GIT_INDEX_FILE`
  dropped, and with the environment as given only where the folder is tracked by no checkout.
  The word was `unknown` in two places that set them for a hook: the commit hooks of a linked
  worktree (`GIT_DIR` names the worktree's own folder under `.git/worktrees/`, no
  `GIT_WORK_TREE`) and a git started with `--git-dir=.git --work-tree=.` (`GIT_DIR=.git`,
  `GIT_WORK_TREE=.`); the hooks of an ordinary checkout get no `GIT_DIR`. Under a `GIT_DIR`
  naming another repository the word was that repository's commit.
- `init_action_log()` opens no log where the version option was given (`cli_opt_version`, set
  in `process_options()`): `xschem --version --logdir <folder>` made a log file there.
- Rows: F3 (a carriage return, through the door), X1 to X3 (the byte 0x1a), V4 (the version
  option beside `--logdir`), S10 to S14 (git's environment; the abbreviation's length is
  git's), B7 to B9 in a small build of their own with every time set (a run-time file, an
  object, the script, a file that is not there), A1 (Close viewable and whole, the wait's
  end told), R1 R2 F2 (the door's own answer). Every `make` and `git` call of the suite runs
  under `timeout`. `test_snprintf_fmt_1608` gains a stand-in for the new name.

## The fourth commit

- The command of the rule `$(SHARES):` looks first (`test -e`) and says its line only of a
  file that is not there: `make -B` ran it for every file of the list and said of all 64
  that they were not there. Row B10.
- `init_action_log()` skips the log for the version option ALONE: with `--script`,
  `--command`, `--tcl`, `--preinit` or a sheet's name beside it the session's log is written
  as it always was (the option does not end the program where it is read). Rows V4 (five
  ways that write no log), V5 (a script, a command).
- Rows: S10 names the two real places and holds three forms; S15 (`GIT_WORK_TREE`,
  `GIT_INDEX_FILE` naming wrong places); B0 reads the generated `src/Makefile`: no name of
  `SHARES` is the target of another rule, the rule's one command is silent and names its
  file and the cure, the install rule follows it.
- Words: `make install` compiles `build_commit.c` and links first where the word is to be
  made again; `make -t` with a shipped file missing makes an empty file of its name.

## What was asked

The user, 23 December: "For the Xschem.log, do we capture the path to the executable at start
of the log file and the version (commit hash)? Would it not be valuable? Add that to next
batch."

## "Today", read and measured first on the code before

- `init_action_log()` wrote three head lines: the title, `# launch:` (the command as typed, a
  line end in an argument written as `\n` so that the line stays one Tcl comment) and `# cwd:`.
- `xschem_executable` is `argv[0]` as typed when the head is written; the Tcl proc
  `get_file_path` that later "resolves" it only looks a bare name up on the PATH.
- The program held its version and the clock time of its build (`xschem get build_date`), no
  commit. `src/Makefile` (printed by scconfig from `src/Makefile.in`) had no rule that runs
  when nothing changed.
- The new suite, copied beside the records and run against the tree of before through that
  tree's launcher: every row of the two lines, of the three places and of the build's word is
  red there; the rows that hold are the controls (the first three head lines as they were; a
  log given again ends where its session ended; nothing left behind).

## What changed

**The two lines** (`init_action_log()`): after `# cwd:`, `# executable: <path>` and `# version:
<version> commit <word>`, each through `head_comment()`, which writes a line end as `\n` or `\r`
and puts a space after a last backslash: ONE Tcl comment whatever the text holds.

**The folder's line** (the second commit): `# cwd:` goes through `head_comment()` too. It was
written raw, and a start in a folder whose name holds a line end left the rest of the name on
a line of its own: measured on the first commit, the log given again set a variable and made a
file in the folder it was given in. A plain name gives the same bytes as before.

**The path** (`program_file()`): on Linux `readlink("/proc/self/exe")`; where that is not there,
`argv[0]` as started (kept by `snapshot_launch_line()`), a bare name looked up on the PATH, then
`realpath()`; on Windows `argv[0]` as started. `src/util.c` asks for POSIX of 2008 at its head,
the way `src/save.c` does: the build's own feature level declares neither `readlink()` nor
`realpath()` (the first make stopped there).

**The commit** (`src/build_commit.c`, `src/build_commit.sh`, the rule in `src/Makefile.in`):
`build_commit.o` is not in `OBJ`; it depends on `build_commit.c`, `build_commit.sh`, every
object of `OBJ` and (the second commit) every run-time file of the install list, which
`src/Makefile.in` now also prints as the make variable `SHARES` from the one list it holds
(a plain variable and a plain list of files: the file had no construct of one make alone and
has none now). The link names the object. So it is compiled again when another object was
compiled again or a Tcl file (or another file of that list) changed, with `-DXSCHEM_COMMIT`
set to the one word the script prints: the text given in `XSCHEM_COMMIT` (the environment or
the make command line, which make hands on to the command), else `git rev-parse --short HEAD`
with a `+` where `git status --porcelain --untracked-files=no -- .` in `src/` names a tracked
file, else `unknown` (no git, no checkout, or `src/xschem.h` not tracked where the folder
lies). The script asks git with `GIT_OPTIONAL_LOCKS=0`. The first commit asked `git diff
--quiet HEAD`, which WROTE git's index where a file's time had changed and its bytes had not,
also with that setting (measured); `git status` with the setting writes nothing. The script always ends with status 0 and lets only letters, digits and
`. _ + -` through, at most 40. `build_commit.c` reads no header and falls back to `unknown`
where no word is handed over: the CMake build (it globs `src/*.c`) and the two Windows project
files (the new file is listed in both) say `unknown`.

**The same from the program**: `print_version()` prints `Built from commit <word>` on a line of
its own after the version's; `xschem get build_commit` answers the word; Help > `About XSCHEM`
shows `Built from commit <word>` under the version (the second commit).

## Measured about the build

- `./configure` in the copy after the change of `src/Makefile.in`: `config.h` byte-identical to
  the one before; `src/Makefile` differs in the rule and the link line alone.
- `make -q -C src` answers 0 right after each build (the first whole build, each of the mutant
  builds, each of the measured builds below) and after the commit of this change (it touches
  `src/`; the files were built before they were committed). At that point the program still
  names the commit of before with its mark, and `build_commit.sh` asked by hand names the new
  commit with no mark: the word moves at the next link, not at the commit. The same question
  after the commit that carries this receipt (it touches no file under `src/`), and the word
  after `build_commit.o` is removed and made again, are in the builder's report.
- Two whole builds (every object compiled again) with the same word given and one clock given
  to the compiler (`SOURCE_DATE_EPOCH`): the same bytes. A third whole build with the same word
  and no clock given differs from them (the clock time of `xschem get build_date`).
- `build_commit.o` removed and made again with another word (one compile and the link): the
  program differs; removed and made again with the first word: the same bytes as before. This
  is how two trees with the same `src/` at two commits are compared byte for byte from now on
  (the issue file, "Comparing two builds").
- The suite's rows B1, B2 and B6 hold the same at every run: the tree's own rule run twice in
  the suite's folder with one word given (once on the make command line, once in the
  environment), the object and the linked program the same byte for byte, and make asked right
  after the build finds nothing to do.

## Rows, how each was seen red, and the mutants

On the tree of before: H1, H3, H4, P1 to P5, V1 to V3, S1 to S7 and B0 red (B1 to B6 a `skip:`
there: no rule to run); H2, R1, R2 and Z green. After: every row green on the three arms; L1
runs on the arm with a session log and is a `skip:` on the other two.

Mutants, each built and run alone, then the source put back and the suite green again:

| the mutant | red |
|---|---|
| the path as typed instead of resolved (`program_file()` gives `argv[0]`) | P1, P2, P3 |
| the commit line dropped (`init_action_log()` writes no version line) | H1, H3, P4, P5, V1, B3 |
| the version option not showing the commit (`print_version()`) | V2, B5 |
| (a trial, not a fault) the kernel's answer taken away, so that the road of a unix without `/proc/self/exe` runs | none: P1 to P3 name the real file by that road too |

## Other suites

- Every registered suite that holds the literals of the old head was read. The readers of a
  second xschem's whole log share one filter that steps over the three old head lines and then
  keeps only the lines that are no comment, or the comments of a line refused, declined or not
  run: the two new lines fall away there. Two of them keep EVERY comment line in their `all`
  mode (`test_a_replay_goes_on_where_its_session_went_on_2358`,
  `test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363`): their filter now names the
  two new lines with the head's others. No reader skips a fixed number of lines; `test_ciw`
  reads the first line alone.
- `test_snprintf_fmt_1608` links `src/util.c` alone: a stand-in for `xschem_build_commit()` in
  its link stubs.
- The runs, by arm, are in the builder's report beside the records.

## Decisions that are the user's

1. The word moves when C is compiled AND when a run-time file of the install list changed
   (the second commit; issue file, Open 1): after a Tcl edit `make -q -C src` answers 1 until
   a `make`. The first commit moved it at a link only.
2. The commit on a line of its own in the version option, the first line as it was (Open 2).
3. The mark looks at tracked files under `src/` alone (Open 3).
4. The name of the script's word: `xschem get build_commit`, beside `build_date`.
5. Windows and a unix without `/proc/self/exe` get what could be written without building
   there (the issue file says what); the CMake build and the Windows projects say `unknown`.

## Tip of the day

`log-head-names-program-and-commit`, a true statement under a new topic `Session log: its head`
(the topic `What the session log holds` is full).

## Met beside the item (not changed)

- (Cured by the second commit.) The folder's line `# cwd:` was written raw.
- The Windows project files do not list `src/vcd_read.c`, which `src/Makefile.in` compiles.
  To see it: `/usr/bin/grep -c vcd_read XSchemWin/*.vcxproj`.

## Files

`git show --stat` of this change's commit.
