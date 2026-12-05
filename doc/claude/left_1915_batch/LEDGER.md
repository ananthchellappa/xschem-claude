# Ledger — the repairs of issue 1915 (batch of 2026-12-05)

The driver's record: what was handed off, what came back, what the driver did itself.
Times are read from `date`.

## Before the crews

- 2026-12-05, morning: the user answered the 27 cards of the page for issues 1907 to 1915
  and wrote "answers submitted". The answers are recorded in the issue files (commit
  `63d9e547f`). Issue 1915: "Repair all fourteen"; items 2 and 12 are left by the user's
  rulings on their own cards.
- 12:20: the command `ngspice` is the user's own build since 11:56 (`ngspice-46+`; the
  distribution's 45.2 is still `/usr/bin/ngspice`). The machine has 20 cores, a load
  average of 17 to 31 from other sessions and no idle CPU.
- 12:22: baseline, a full regression of the untouched tree (`63d9e547f`) in
  `/home/analog/gopw`, pid 2356596, set to low priority (nice 15, idle I/O class) at the
  user's word. Base build copy `/home/analog/gb15` made before it started.
- Issue numbers 1916 to 1919 minted for the four stages (both checks of CLAUDE.md run over
  the three clones on this machine).
