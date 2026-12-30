# 2437 - A lock file of a dead X server holds no display number

**STAMP:** `v1 claim=fixed tree=e66764bc5 stamped=2026-12-30 fix=taken open=1`

## What was seen

`test_home_isolation` failed eleven rows without a change of its own: its regressions got no private
display. A killed Xvfb leaves `/tmp/.X<n>-lock` behind. The private arm of `run_regression.tcl` takes a number
from 100 to 199 and passed over every number with such a file, whether its server lived or not; on
this machine the band was full of them. The same test stood in the two suites that take numbers of their own.

## The cure

A lock holds a number when it names a process that runs, or no process yet (it is being written).
A server started on the number of a dead lock takes the lock over itself. `t1_display_lock_held` in
`tests/test_utility.tcl`; the start-up check of the private arm does not take a dead lock for a lost
race; `lock_held` in `test_home_isolation` and `test_t1_display_arm`. No file is deleted by it.
`tests/headless/spawn_reaper.sh` already had this rule for its own numbers.

Row `DL2437` of `test_t1_display_arm`; the rows of section H of `test_home_isolation` are the end-to-end
proof on a machine whose band is full.

## Open

`xvfb-run -a` counts up past such files too. It has no upper bound, so nothing fails there; it only takes
higher numbers.
