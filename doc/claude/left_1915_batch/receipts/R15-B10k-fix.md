# R15-B10k — issue 2386: no hook of wire with a free end is left after a block is dragged together with a wire drawn from a pin that carries a net label

Records outside the tree: `/home/analog/gbs15/R15/B10/k/` (probes `probe*.tcl`, what the tree
before answered `m_before*.txt`, traces `trace_before_*.txt`, the mutants `mut/`, the runs `fam/`,
`s_*.out`, `before_*.out`). The longer account: `/home/analog/gbs15/driver/build15_B10k.md`.

## Functions and files changed or added

- **No function of the program is changed or added.** `make -q -C src` answers 0 before and after.
- `tests/headless/test_no_hook_left_after_a_drag_2386.tcl` (new), registered in both lists of
  `tests/run_regression.tcl` directly after the suite of issue 2397.
- Papers: `doc/claude/issues/2386-…md`, `NUMBERING.md` (one line), `doc/claude/WIRING.md` (a
  paragraph in section 7 item 24 after the one of issue 2397; entry 22 of section 11),
  `doc/claude/TEST_LESSONS.md` (a section after the one of issue 2397).

## What a designer saw, and why

A block with fed pins on one side and a net label directly on a pin of the other side; a wire
drawn from that pin to a free end; the block clicked, the wire Shift-clicked, the block dragged
two pitches of its pins across the wire. Beside the pin's old place stood a hook of three short
wires, its end on the place the label had left free; the nets were right and one `u` took it back.

The press ties the moving pin to the label under it by a wire of no length. The drag is kept as
the rigid route; `fluid_reroute_body_crossing_feeds()` takes that short wire for the pin's feed
(the drawn wire, carried whole, reads as a run the user left free) and `fluid_manh_route()` lays
it in three pieces round the first snap step of the drawn wire. Until then nothing is wrong: the
label still stands where it stood and the pieces are its feed. The label ride runs afterwards and
takes the label to the pin; the pieces were left. With the ride off (`label_ride` 0) the same drag
ends with the label on its old place, the three pieces, and no free end.

## What was measured before anything was written

The tree before (`5c4b0a0c4`, which holds issue 2397), a real pointer and real keys on a display of
its own (1920x1080, openbox), the settings of the Cadence key file, a block of my own with five fed
pins and the label on a sixth; and once more on a copy of the bench the hook was first seen on.

| case | the tree before |
|---|---|
| the road (40 down); the same in hand; by the key `m`; by the session log's line | no hook: one wire at the pin, the only free end the drawn wire's own, nets and netlist as before, `u` gives the sheet back |
| 10, 20, 200 down; 40 and 200 along the wire; 40 against it; three slanted drags | no new free end |
| a wire label for the pin label | no new free end |
| nothing on the block's other pins | no new free end |
| a second block that is not picked, with its own label and wire; and its wire picked too | untouched; no new free end |
| the label on a pin of a block that is not picked, the wire to a pin of the block that is | the label stays, a corner joins it, no free end |
| a turn in the drag; a flip in the drag | made, no new free end; refused (a short), sheet as it was (made with nothing on the other pins) |
| the wire not picked; no label; no drawn wire | as before: no new free end (with no drawn wire the label stays on three pieces) |
| the bench itself, a copy: the click, the Shift-click, the drag of the first sighting | one wire at the pin, no new free end |
| **the refusal off (`fluid_enforce_invariants` 0)**: the road, 20 down, nothing on the other pins, in hand, the bench | **the hook, to the coordinate of the first sighting** |

So with the refusal on every case was cured already, by issue 2397's first change
(`label_ride_drop_tails()`, commit `33c3e563a`); the trace of the road ends in its lines
(`labeltail: wire=… taken out, its end at (…) was free`, twice, then the tidy). With the refusal
off the hook is left by that issue's own rule (commit `402bf1883`: nothing is taken out there).
That rule was to stay, so nothing is built for it; row `H2386-C6` holds it as it is.

One thing of the fixture: with the five feeds written into the sheet from the top pin down the
road is REFUSED on the tree before (a pin would leave its net) and nothing can be seen; in the
order of the bench (third, fourth, fifth, first, second) the rigid route is kept.

## Rows, and how each was seen red

The suite is green on the tree before and on this one, as it must be where nothing is changed.
Each row was seen red by a change of issue 2397's cure in `src/move.c`, built in the copy with a
serial `make`, the suite run, the source put back and compared with the copy kept aside
(`cmp`, `git diff --quiet -- src`, the object removed, a serial `make`, `make -q -C src` 0):

| change of `label_ride_drop_tails()` / `label_ride_capture()` | red rows |
|---|---|
| the function returns at once | `P1` `P2` `R1` `R2` `S1` `S2` `S3` `S4` `S6` `C2` `C4`; `P1` then reads the hook as first seen |
| the walk stops at any place where the START had copper (`fluid_start_endpoint_at()` taken out of the stop) | `P1` `R1` `R2` `S1` `S2` `S4` `C2` |
| the rule "nothing with the refusal off" taken out | `C6` alone |
| the guard for a wire the user picked and the move carried whole taken out | none: in `C3` the wire's id from before the press stops the walk first; issue 2397's rows `F2397-C2`, `B2393-O7` hold the guard |
| that guard and the test of the id from before the press, both taken out | `C3` alone |
| the mark as narrow as issue 2397's first change made it | none: the road and its neighbours need only what `33c3e563a` built |

Green under every one of them: `P3`, `R3` (the netlist, `u`, the saved sheet: the hook never
changed a net), `S5`, `C1`, `C5`, `L1`, `E1`. They say what must stay; they are not counted as
the fence.

## The runs

Each start alone, through the guard and the copy's lock, on a display of its own; no start
waited at the guard, none timed out.

- The new suite, this copy: `--nogui` ALL PASS (16 checks), display ALL PASS (19), `--logdir`
  ALL PASS (20). Without a display rows `P1` to `P3` and `L1` print `skip:`; with a display and no
  session log `L1` does.
- The same file started in the tree before: 16, 19, 20, ALL PASS.
- In a test home that already held the files of another suite (the suite of issue 2352 run there
  first on the display): 16, 19, 20, ALL PASS; and again on the display and with `--logdir` after
  that home's window geometry was made narrow (700x520): 19, 20, ALL PASS.
- The family in this copy, three arms each, all green: the suites of issues 2397, 2352, 2393,
  2394, 2396, 2326, 2355, 2304, 2385, `test_label_ride`, `test_label_ride_net_1831`,
  `test_cadence_drag` (display only: it skips itself with `--nogui`). Figures in the report.
- `test_startup_quiz`, `test_selflog_grep_guard`, `test_home_isolation`, `test_issue_stamp`,
  `test_registered_banner_1626`, `test_no_untitled_litter`, three arms each, after the papers and
  the registration: all green.
- No whole regression was run.

## Decisions that are the designer's (also the issue's Open list)

1. **With the refusal off the hook is still left.** Curing it means narrowing issue 2397's rule
   "nothing is taken out with the refusal off"; that issue measured what a walk did there (a wire
   cut back onto another pin, dragged by the next move). Not built.
2. **A drag of the block 40 down and 40 back leaves a wire of one snap step from a fed pin into
   the block's body, one end free**, with or without the label and the drawn wire. Nets kept.
   Not about a label; the cause was not looked for.
3. **With the label on the pin and no drawn wire, the same there and back also leaves a wire of
   one snap step at the label.**

## Met beside the item, not changed

- A turn or a flip of the block and its wire IN PLACE (the key with both picked, no drag) takes
  no wire along: the feeds' ends are left free and the nets change. `doc/claude/WIRING.md`
  section 11 entry 8 has the in-place turn as an open risk of the hold; this is the key with
  nothing in hand.
- While the block is in hand the labels at the far ends of its feeds stand off their places, on
  the slanted wires of the rigid route.
- 20 down and 20 back gives no free end, and not the loaded sheet either (one feed keeps a jog).

## The tip of the day

None: nothing a designer sees is new with this number. What they see changed with issue 2397.

## Join

- `tests/run_regression.tcl`: one line in each list, directly after
  `"headless/test_label_on_fed_pin_leaves_no_loose_end_2397"`.
- `doc/claude/issues/NUMBERING.md`: one line directly after the line of 2385; the pointer line
  is as it was.
- `doc/claude/TEST_LESSONS.md`: a section directly before `## 5.`, after the one of issue 2397.
- `doc/claude/WIRING.md`: a paragraph in section 7 item 24 directly after the sentence that names
  the suite of issue 2397; entry 22 of section 11 directly after entry 21.
- The suite reads a click's line of the session log by its first words and takes any words after
  ` -pick` (row `L1`): with issue 2385 the wire's click ends in ` -wire <d>`.
- The suite is held by `label_ride_drop_tails()` as it stands. A change of that function's stops
  (the place where a wire of the START ended; the rule for the refusal off) is read against rows
  `R1` and `C6`.
