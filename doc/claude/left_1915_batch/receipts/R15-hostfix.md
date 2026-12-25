# R15 hostfix: a hand-over patch from the private tree (no fused multiply-add; two suites that failed on another Linux host)

Measured on 24 December 2026, in the copy that also holds issues 2390 and 2391, before their whole regression.

## What was taken

Two commits, taken with `git am` at the user's request, with no conflict:

1. **build**: the compiler flag `-ffp-contract=off` where the compiler takes it, so that `a*b+c` stays two rounded
   operations on every CPU target. `scconfig/src/default/find_cc.c` (the flag list of `find_cc_argstd()`) detects
   it, `hook_detect_target()` in `scconfig/hooks.c` appends it to the compiler flags, and `CMakeLists.txt` sets it
   for GNU and Clang.
2. **tests**: the link farm of `test_home_isolation_sh` asks for a link as well as for a file, and the child runs of
   row `TD11` of `test_t1_display_arm` get a folder of their own, removed at cleanup.

The hand-over note's reason: a compiler that targets a CPU with fused multiply-add by default fuses the two
operations into one, and values and the end of a computed sweep then move by a rounding; on such a target two
suites each failed one check. The hand-over carries no issue file and no issue number; this receipt and the ledger
are its record here.

**The flag reaches a build only through `./configure`**: a tree that takes these commits needs `./configure` and a
clean build (`make -C src clean`, then `make`).

## What was measured here

- `./configure` detects the flag (its line `Checking for cc args for std ffp-contract_off...  -ffp-contract=off`)
  and the generated compiler flags hold it. In a clean build every compile line carries it; the two link lines do
  not.
- The build's warnings and the program's size are those of the build before the flag.
- **On this machine's default target the flag changes no machine code.** The disassembly (`objdump -dr`) of every
  object was hashed before and after. One object differed, `scheduler.o`: it compiles the build's date and time
  into a function's local array, so its code moves with the clock. Compiled three times with the clock pinned
  (`SOURCE_DATE_EPOCH`), it has one disassembly with and without the flag, and another an hour later.
- On the build with the flag: `test_home_isolation`, `test_home_isolation_sh`, `test_t1_display_arm`,
  `test_ps_valid_1350`, `test_calc_eval_text` and `test_wave_pan_line_axes_form_2207` pass off screen, the last
  one on the display too, beside the suites of issues 2390 and 2391 on their three arms.

## What was not measured here

- A target with fused multiply-add (the hand-over note measured `-march=x86-64-v3`: the instructions are there
  without the flag and gone with it, and the two suites go from one failed check each to green).
- The CMake build.
