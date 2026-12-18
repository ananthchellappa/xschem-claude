# 2332 — ASE-L asks an ngspice executable what it has: `ngspice --features` first, the probe decks as before

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-16 fix=taken open=3`

One item of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(item Y1). The receipt is `doc/claude/left_1915_batch/receipts/R15-Y1-fix.md`; the probes and
logs are in `/home/analog/gbs15/R15/Y/`. The suite is
`tests/headless/test_ase_features_switch_2332.tcl`.

## What the user asked

On 15 December 2026, word for word: "How does ASE-L currently discover things about a particular
ngspice executable (newer versions support more features, and we'd like to offer access to those
through the GUI)? Is there a "manifest" that can be maintained in the installation directory, or
is there a standard that is followed to enable ASE-L to "query" a simulator and obtain the
necessary info?" The two features they named (the temperature schedule of a transient, the
accuracy preset) are other items; this one is the question itself. The answer was ruled by the
driver (card 619 of the live page; the user: "proceed with your recommendation"), and narrowed
by the driver after a second reading (the tab `Global`, below).

## What it was

ASE-L had no manifest and compared no version number, and that stays. The first time an
executable was needed, the adapter ran small decks through it and read what they did
(`ase::backend::ngspice::capabilities`); the answer was kept for the session by the file's path,
date and size (`ase::cap_stamp`). Nothing told ASE-L about a feature that only a newer build
has, short of a new deck for each.

## What it is now

**The executable is asked itself, first.** An ngspice that has the switch `--features` prints
what it has as `key=value` lines (its format and version, what was compiled in,
`capability.*`, `analysis.*`, `device.*`, and each option with its type, default, unit and
words) and reads no deck. ASE-L starts it once as

    <executable> -b <the entry's own words> -n --features

with the null device as its standard input, in an empty scratch folder under the temporary
folder, and reads its standard output (`ase::sim_features_at`, `ase::features_run`, the
adapter's `features`, `features_argv` and `features_parse`). The entry's own words go along
without the ones that direct output or redirect (`sim_probe_safe_args`, as the other probes do).

**The decks run as before, on every executable.** They measure what a run does, and the
switch states none of that. Measured on the stock ngspice 45.2, on an earlier build of the fork
and on the build that has the switch: the decks' answer is key for key what it was. What the
executable answered about itself is kept in one place of its own and is no key of the decks'
answer.

**What is believed.** Only an answer that came inside the deadline (2 seconds), from a program
that ended by itself with status 0, whose whole output is the grammar of the simulator's own
paper: a first line `format=<n>` (digits, no sign, no leading zero), every line `key=value`
with a key of letters, digits, `.`, `_`, `-`, printable ASCII, a value that does not end in a
blank, no key twice, a newline at the end. A carriage return and a line feed together end a
line; a carriage return alone is refused. Anything else reads as "no switch". A later format
number: the number is read and nothing else, because that paper raises it when a key changes
its meaning. A value is kept as the text it is; it is never evaluated.

**One reader, one gate, one sentence.** `ase::feature_get <answer> <key>` says what is known
about one line (`measured 1 value <v>`, or `measured 0` with the reason);
`ase::feature_is <answer> <key>` is true only for a line that was measured and is a level of 1
or more (a capability's value is a number that goes up when what a program relies on changes:
`2` offers what `1` offers; `ase::feature_level <answer> <key>` gives the number, 0 where the
gate is false; the value is read as digits and never handed to an evaluator; issue 2333);
`ase::feature_why_not <answer> <key>` is the one sentence for a designer where the gate is
false. The answer for the simulator in force is `ase::sim_features <simulator>`. A form asks
once and reads every key from that one answer, for example `capability.accuracy` or
`capability.tran-temp`; no version number is compared anywhere. No form reads a capability
line yet: the two features named above are the next items.

The sentences of `ase::feature_why_not`, each starting with the executable's file where
there is one:

- no answer of the grammar (the stock ngspice, an earlier build):
  `<file> gives no readable answer when asked what it has (an older build has no switch for
  that), so this is not offered with it. Choose a newer build of the simulator in Setup >
  Simulators…, or press Detect in its entry there to ask this file again.`
  (`Detect` lets a kept "gave no answer" go and asks the file once more; an answer of
  `format=0` reads as no answer too.)
- it answers and does not list the capability, or states it as no level of 1 or more (`0`, an
  empty value, a sign, a fraction, letters):
  `<file> says what it has and does not state capability.accuracy as a level of 1 or more (it
  states no such line), so this is not offered with it. Choose a build that states it in Setup >
  Simulators….`
- a later format:
  `<file> says what it has in a format this xschem does not know (format 3), so this is not
  offered with it. Use a newer xschem with this build, or choose another build in Setup >
  Simulators….`
- no answer this time:
  `<file> did not say what it has this time (no answer in time), so this is not offered for
  now. Open this form again to ask it once more.`
  The parenthesis names what the moment did: `no answer in time`; `an answer too long`;
  `it could not be started`; `its answer could not be read`; `no temporary folder could be
  made to ask it in`; `it has not been asked yet` (what is kept was read before anybody
  asked).
- the machine has no `timeout` program (not kept: the next question looks for it again):
  `<file> cannot be asked what it has on this machine yet: there is no timeout program to end
  a question that gets no answer, so this is not offered for now. Install timeout (GNU
  coreutils), then open this form again to ask it.`
- the entry points at xschem itself (also when that entry is the one CHOSEN as the simulator:
  `ase::sim_features` then answers this reason and not "no program was found"; issue 2333):
  `<file> is xschem itself, not a simulator, so it was not asked what it has and this is not
  offered with it. Point the entry at a simulator program in Setup > Simulators….`
- a simulator the adapter has no way to ask:
  `<file> cannot be asked what it has: ASE-L has no way to ask this kind of simulator, so this
  is not offered with it.`
- no program was found:
  `No simulator program was found, so this is not offered. Choose one in Setup > Simulators….`

**What the program said is kept; what the moment did is not.** A believed answer, and a
refusal that is the program's own doing (a status, a first line that is not the format's, a
line that is not of the grammar), are kept by the program and the words it is started with,
against the file's path, date and size: the same file is asked once in a session however many
forms open, and a file rebuilt in place is asked again. A reason of the moment (no answer in
time, output past the bound, a start that failed) is NOT kept: the executable is asked again
the next time the answer is needed, so a program that was slow once is believed then. Inside
one press of a button nothing waits twice for a slow program: the moment's reason is held
until the event loop turns again. The decks keep no refusal at all, as before.

**The tab `Global` is what it was before this issue.** Its figure is what a RUN uses, found by
the deck that is started as a run is, so an installation's `spinit` and your `.spiceinit` are
in it. What the executable STATES as an option's default reads no start-up file, so it is not
shown in the figure's place, the deck is not skipped, and the tips are those of before.
Measured with a stand-in installation whose `spinit` sets `reltol=1e-5` and `method=gear`: the
tab shows `1e-5` and `gear`, as a run uses them. The stated defaults, words and rules stay
readable through `ase::feature_get` for later work; this issue shows them nowhere.

**What a person sees.** In Setup > `Simulators…`, `Edit…`, after `Detect`, the line under the
case-mode line ends, for an executable with the switch, with one more sentence:
`It was asked what it has and answered itself (it states version 55).` For an answer in a
later format: `It can be asked what it has, but answers in a format this version of ASE-L does
not know (format 3), so nothing was read from that answer.` An executable without the switch
gets no such sentence. After a `Detect` at which the program did not answer for a reason of
the moment the line ends: `It did not say what it has this time (no answer in time); press
Detect to ask it once more.` The run log says nothing new. A measurement that has no folder
for its probe decks does not put the question at all.

## Measured (16 December 2026)

The bare switch, the switch behind `-b` and behind `-n -b`, each with no display and with a
private display, the standard input the null device, in an empty folder
(`/home/analog/gbs15/R15/Y/ask_*.txt`):

| executable | has the switch | standard output | status | time | files left, windows |
| --- | --- | --- | --- | --- | --- |
| stock ngspice 45.2 (`/usr/bin/ngspice`) | no | nothing; `unrecognized option '--features'` on the standard error | 1 | 13 to 35 ms | none, none |
| the user's link (a build of the fork's ver_54) | no | nothing; the same line | 1 | 14 to 15 ms | none, none |
| the staged build of ver_55 | yes | 298 lines, the same bytes in all three forms | 0 | 11 to 13 ms | none, none |

The tab `Global` in the user's form (the start line, a copy of the settings, 1366x768), on the
link, on the ver_55 build and on stock: the twelve fields and their twelve tips are, line for
line, those of the code before this issue, and so are the starts made for the form
(`/home/analog/gbs15/R15/Y/rp/look_r.txt` against the second reader's record of the code
before).

A program whose first start takes longer than the deadline and that answers at once
afterwards (`/home/analog/gbs15/R15/Y/rp/slow_r.txt`): the first `Detect` shows the line
without the sentence; `Detect` pressed again asks again and the sentence is there; the tab
shows `0.001 (asked from <file>)`, as before this issue.

Two bench states of the tree, loaded and rendered before and after: the fields of the tab, the
stored options and the deck are the same bytes (the name of the run's folder apart).

## Limits

- A machine with no `timeout` program (Windows): the executable is not asked the switch at all,
  because an ask with no deadline is not made. The decks decide, as before.
- The simulator's paper says a Windows build with its own window has no standard output of this
  kind; that was not tried.
- A program that does not answer inside 2 seconds is asked again the next time the answer is
  needed: by `Detect` in the row editor, by a form that reads the answer, by a measurement of
  the decks. Each such ask can wait 2 seconds again while the program stays slow. The row
  editor's line reads only what is kept when a field is left; it asks when `Detect` is pressed.
- A program whose child process keeps the standard output open is waited for until that child
  ends, past the deadline. The decks have the same trait (the pipe is read to its end).
- Behind a wrapper script the stamp (path, date, size) is the wrapper's: an executable rebuilt
  behind it is not asked again until Setup > `Simulators…` is used or the session ends. Through
  a symbolic link the date and size are the target's. The decks' store has the same trait.
- A capability's number is a level: `2` or more is offered as `1` is (above). The simulator
  raises a number when what a program relies on has changed; what MORE a higher number means
  is known here only where an item reads it (issue 2333 reads level 2 of
  `capability.accuracy`).
- A value is printable ASCII or the whole answer is not believed; so is an answer in which a
  key stands twice.
- Two entries of one executable with different words are asked once each, as the decks are.
- The switch loads no code model and no OSDI file, so the device families those add are not in
  its `device.*` lines; nothing reads those lines yet.

## Open

1. **The executable's own rule lines.** It states, for some options, a line `option.<name>.rule`
   (for example for `itl4`: "a value below 100 runs as 100"). The tab still shows the two rules
   ASE-L holds itself. Showing the executable's sentence is not built.
   **Built since, by issue 2322**: the field's tool tip on the tab `Global` quotes the
   executable's own sentence, and the row's label carries the unit it states.
2. **The tab `All options`** still shows the catalogue ASE-L holds. Taking its types, words and
   defaults from the executable is not built.
3. **`analysis.*` and `device.*`** are read and not used: which analyses the form offers still
   comes from the probe deck.
4. **The run log** says nothing about the switch. The one sentence is in Setup >
   `Simulators…` only.
