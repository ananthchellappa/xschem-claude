# 2414 — A suite's row cut the rest of the file instead of a function's body

**STAMP:** `v1 claim=fixed tree=9a40a155c stamped=2026-12-29 fix=taken open=0`

## What was seen

`tests/headless/test_sym_path_paren_1605.tcl` ended as `TIMEOUT` after 200 s under
`tests/headless/run_suites.sh` (on a join and on the landed tree, 2026-12-29) and passed in
the whole regression, whose bound for a case is 900 s. Nothing of the code under test was
at fault: the suite's own rows `SP6a` to `SP6c` took the time.

## Cause

The rows read the body of `sanitized_abs_sym_path()` out of `src/actions.c` with one
expression:

```text
const char \*sanitized_abs_sym_path\(const char \*s, const char \*ext\)\s*\{(.*?)\n\}
```

In a Tcl regular expression the preference of the FIRST quantifier holds for the whole
expression. The first is the greedy `\s*`, so `(.*?)` is greedy as well: the "body" was
everything from the function's brace to the LAST line of the file that is `}` alone. Two
things follow.

* **The rows did not measure the function.** `SP6b` (the branch calls `is_generator` with
  the null guard ahead of it) and `SP6c` (no copy of that predicate's expression) were
  asked of the rest of the file.
* **The match is quadratic in the text.** Measured on 2026-12-29 in plain `tclsh` on
  `src/actions.c` at the tree of the stamp: 293.6 s, and the body it cut was 506734
  characters of a file of 540649.

## What it does now

The body is cut by position: `string first` at the function's head, at its opening brace
(with nothing but blanks between the two, so that a declaration is passed over) and at
the first line after it that is `}` alone. `SP6a` asks that the body was found AND that it
is under 2000 characters. The same file, the same machine, the same day: 0.9 ms, a body
of 309 characters.

## Fenced

Rows `SP6a` to `SP6c` of `tests/headless/test_sym_path_paren_1605.tcl` (registered in
`tests/run_regression.tcl` before this issue). Seen red by a mutant of
`sanitized_abs_sym_path()` that asks an expression of its own instead of `is_generator(s)`:
`SP6b` and `SP6c` (and the behaviour rows `SP2`, `SP3`); with the old cut no mutant of the
function could redden `SP6c`. The lesson is in `doc/claude/TEST_LESSONS.md` (its entry
"One preference for a whole Tcl expression, and a body cut by position"); the judged red
is a line of `doc/claude/FLAKES.tsv`.
