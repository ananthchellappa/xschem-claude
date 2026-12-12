# Calculator — build reference and test contract

**Status:** SPEC / PLAN. No code yet.
**Owner branch:** fluid-editing
**Audience:** Claude Code, in a future session, asked to *build* the xschem Calculator —
a work-alike of Cadence's "Virtuoso Visualization & Analysis L Calculator".

**Read first:** `doc/claude/code_analysis/viva_calculator_explained.md` — the human
explainer. It carries the mental model (this is an *expression builder*, not a pocket
calculator) that the requirements below assume without restating.

**Read also, before writing any code:**
- `doc/claude/code_analysis/waveform_subsystem_reference.md` — the graph/`Raw`/`node=`
  map. The Calculator is a *client* of that subsystem, and every landmine in it applies.
- `doc/claude/specs/ase_l.md` — the simulation cockpit whose outputs list is the
  Calculator's real destination.
- `doc/claude/code_analysis/signal_browser_reference.md` — the sibling panel; the
  Calculator's `data` button and the browser select from the same inventory.

**Line numbers below are as of 2026-08-13 and will drift. Grep the symbol.**

---

## 0. The single most important fact

**Most of the engine already exists.** Do not write an expression evaluator.

| What you need | Where it already is |
|---|---|
| RPN expression evaluator over waveform data, ~54 ops | `plot_raw_custom_data()`, `src/save.c:2381` |
| Expression → new named vector in the loaded raw | `raw_add_vector()`, `src/save.c:1186`; verb `xschem raw add <name> <expr> [sweep_idx]`, `src/scheduler.c` ~`9983` |
| Plotting an RPN expression as a trace | `wviewer::add_trace {token gi rpn ...}`, `src/wave_viewer.tcl:3750` — the parameter is *literally named* `rpn` |
| Plot destination, per call | `wviewer::plot_signals token exprs ?colors? ?destover?` (`destover` = the destination code; the viewer keeps no setting of its own since 2026-10-16) |
| Per-trace database + dataset syntax | `node_token_split()`, `src/draw.c` ~`3320` |
| Vector inventory, values, index, datasets, points | `xschem raw index|values|datasets|points|info` |

What does **not** exist: the window, the stack, the signal-pick grid, the function browser,
the memories, and the measurement layer (`bandwidth`, `riseTime`, `delay`, …).

---

## 1. Scope

### 1.1 In scope (v1)

- A Tk toplevel reproducing the ViVA L Calculator layout (§4).
- Buffer + stack, RPN and algebraic modes.
- Signal picking from the schematic and from the waveform viewer.
- Function browser over a catalogue (§7).
- Plot / evaluate / print-to-table actions targeting the existing viewer.
- Memories and four user buttons, persisted.
- Export of the buffer into an ASE-L output row.

### 1.2 Out of scope (v1) — state this in the UI, don't hide it

- **RF analyses.** `sp` `zp` `yp` `hp` `vswr` `zm` `gd` describe S-parameter/HB analyses
  ngspice does not run. **Render the buttons, disable them, tooltip "no S-parameter
  analysis in ngspice".** Removing them changes the tool's identity; disabling them is
  information.
- `mp` (model parameter) — needs a model-database reader. Disabled, same treatment.
- Matrix category.
- Families across corners/Monte Carlo — v1 handles the *single-raw multi-dataset* family
  only (`raw->datasets > 1`), not a set of separate raw files.

### 1.3 Non-goals, permanently

- Not a data store. The buffer holds a formula; the numbers stay in `xctx->raw`.
- No second expression evaluator. Anything not expressible in the existing RPN gets
  implemented as a **new opcode in `plot_raw_custom_data()`** or as a **Tcl measurement
  proc that consumes evaluated samples** (§7.3) — never as a parallel parser.

---

## 2. Placement and naming

| Thing | Decision |
|---|---|
| Implementation language | **Pure Tcl**, `src/calculator.tcl`, namespace `calc`. C only if a new RPN opcode is genuinely required (§7.3). |
| Toplevel path | `.calc` (single instance; see R101) |
| Launch | `Tools > Calculator` in the CIW and in the waveform viewer; verb `calculator` in Tcl; action-registry entry `calculator_open` so it is remappable |
| Verb surface | Tcl procs `calc::*` only. **No new C `xschem` subcommand in v1** — everything routes through existing `xschem raw ...`. |
| State file | `~/.xschem/calculator.state` (Tcl dict, one `key value` per line), same shape as ASE-L's state file |

Follow `src/library_manager.tcl` / `src/ase.tcl` for megawidget and namespace idiom. Do
**not** invent a new widget framework.

---

## 3. The existing RPN language — the exact contract

Source of truth: `plot_raw_custom_data()`, `src/save.c:2381`. Reproduced here because the
catalogue in §7 must be expressed in it.

### 3.1 Lexing

- Tokens are separated by **space, tab, newline, carriage return, form feed or vertical tab**
  (`my_strtok_r(ntok_ptr, " \t\n\r\f\v", ...)`; the last three since issue 2163, so that the
  engine cuts a text where the viewer's check `wviewer::rpn_split` and `calc::rpn_tokens` do).
- Function tokens carry **literal trailing parentheses**: `abs()`, not `abs`.
- A token that parses as a number via `strtod` becomes a constant, converted with
  `atof_spice()` — **SPICE engineering suffixes work**: `1u`, `2k`, `3meg`.
  **Since issue 2163 only when the WHOLE token is a number** (`rpn_number()` in `src/save.c`):
  what `strtod` takes, then nothing or a unit (a scale and a unit: `2ms`, `10pF`, `1V/s`,
  `50Ω`, `100%`; a unit holds only ASCII letters, `%`, the degree sign, the ohm sign and the
  Greek capital omega, and `/` after its first character). A
  token that only BEGINS with a number (`2*v(out)`, `1k5`, `1_0`, `3/4`) is a name like any other; it
  was read as its leading number, the rest dropped. The table of what reads as what is in
  `doc/claude/issues/2163-*.md`.
- Any other token is looked up with `get_raw_index()` as a **vector name**.
- **Unknown vector ⇒ the whole evaluation returns `-1` and the scratch column is not
  touched.** Callers must treat `-1` as "no data", never as "plot whatever is there".
- ⚠ **That `-1` is the C function's and NO Tcl CALLER CAN SEE IT.** `raw_add_vector()`
  **discards** `plot_raw_custom_data()`'s return value, so `xschem raw add <name> <expr>`
  answers **1** for a rejected expression exactly as for a good one, leaves the vector
  behind, and it reads back as 101 **defined zeros** — indistinguishable at the Tcl surface
  from an expression that legitimately evaluates to zero. Measured; re-measured every run by
  band CE5 of `tests/headless/test_calc_engine.tcl`. The two sentences above are true **of
  the engine** and this clause exists because a §7.3 T-route implementer reading them with
  R401 will otherwise reach for a `-1` that cannot arrive. What a T route does instead is
  run `calc::rpn_bad_token` **before** the engine (R607's one site) and refuse naming the
  token; see `CROSS_CONTRACT.md` D11.

### 3.2 Operators (complete)

| Class | Tokens |
|---|---|
| Arithmetic | `+` `-` `*` `/` `**` |
| Comparison (yield 1.0/0.0) | `==` `!=` `>` `<` `>=` `<=` |
| Conditional | `?` — stack `X cond Y ?` ⇒ `X` if `cond` non-zero else `Y` |
| Trig | `sin()` `cos()` `tan()` `asin()` `acos()` `atan()` |
| Hyperbolic | `sinh()` `cosh()` `tanh()` `asinh()` `acosh()` `atanh()` |
| Exp/log | `exp()` `ln()` `log10()` `db20()` |
| Basic | `abs()` `sgn()` `sqrt()` |
| Complex | `re()` `im()` `cph()` (continuous phase — unwrapped by removing ±360° wraps, so consecutive points never jump by more than 180°) |
| Calculus | `integ()` `deriv()` `deriv0()` `deriv2()` `deriv20()` |
| Statistics | `avg()` `ravg()` (running average) |
| Clipping | `max()` (clips from BELOW: a floor at the arg) `min()` (clips from ABOVE: a ceiling at the arg) |
| Sequence | `prev()` (previous point) `del()` (delay by X-axis distance, **≥ 0 only**) `idx()` (point index) |
| Stack | `dup()` `exch()` |
| Constants | `pi()` `k()` (Boltzmann) `e()` `q()` (electron charge) |

`deriv0()`/`deriv20()` differentiate against the **first** sweep variable regardless of the
graph's `sweep_idx`; `deriv2()`/`deriv20()` are 3-point. `integ()`, `deriv*()`, `prev()`
and `del()` each **widen the evaluation window backwards** (they decrement `first`), so a
clipped range silently reads one or two points before its start. Any measurement built on
them must not assume the window is exactly what it asked for.

**`del()` takes a non-negative delay and nothing else** (issue **0325**, fixed 2026-08-15 by
batch item 12). Its search is a forward walk from the previous match, so it can only ever
delay — there is no negative-argument left shift, and asking for one used to walk the search
index one element past both the sweep column and `ravg_store()`'s scratch array, from a
`stack1[i].prevp` that had never been initialised. A negative (or NaN) delay is now **rejected
exactly like an unresolvable vector name in §3.1**: `plot_raw_custom_data()` returns `-1` for
the whole expression, and because a constant argument is seen at the first evaluated point the
destination column is not written at all. Emit `lshift` as a T route (§7.2), never as a
`del()` with a negative argument. Test: `tests/headless/test_del_negative_arg.tcl`.

**`ravg()` takes a window that is not negative** (issue **2164**): a negative (or NaN) window
is rejected in the same way, in the arm `RAVG`, and its walk has `del()`'s bound. A window of
0 is left as it was.

**"Not written" is a safety property only because the column is guaranteed to be defined.**
A rejected expression written to a vector name that does not exist yet still creates the
vector — `raw_add_vector()` has registered it before the evaluator ever runs, and the column
it hands over is the previous scratch column, which nothing had zeroed. Since issue 0325 that
column is zeroed *before* the expression is evaluated into it, so a rejected expression yields
a defined all-zero trace rather than a plottable, Tcl-readable window onto uninitialised heap.
This matters to any generated expression, because the Calculator's plot/eval routes name a
**new** destination vector (`wviewer::add_trace` → `xschem raw add <auto name> <rpn>`), which
is precisely the case. A caller that wants to distinguish "rejected" from "all zero" must read
the `-1` return, not the column.

**Two rows of that table were corrected against the C on 2026-08-15** (phase 1d, from
`recon/catalogue_defects.md` D4/D5), because §3.2 is the stated source for the function
catalogue's help text and a wrong gloss propagates into 108 rows:

- `max()`/`min()` were glossed the wrong way round. `MAX` returns the **greater** operand
  (`src/save.c`, `case MAX` inside `plot_raw_custom_data()`) and `MIN` the lesser, so `max()`
  raises a wave to a **floor** and `min()` caps it at a **ceiling**. The old text said the opposite.
- `cph()` unwraps by **360**: `result = ph - 360*floor((ph - prev_ph)/360 + 0.5)`
  (`case CPH`, same function). "No ±180 jumps" was the same fact seen from the output side and
  read as a claim about ±180 wraps; both halves are now stated.

⚠ **Both bullets carried line numbers until 2026-10-02 and both had rotted by ~2100 lines** —
`case MAX` was cited at `~:2629` and is at **4751**; `case CPH` at `~:2799` and is at **4921**. The
coordinates are deleted rather than corrected, per this tree's rule that code is cited **by symbol,
because coordinates rot and identity holds**: a line number that cannot be avoided needs the commit
it was measured at, and neither of these had one. Found by the `test_calc_measure` stage while
checking its own citations, which use the symbol and needed no change.

`/` is worth knowing too, and its catalogue help says so: with a zero divisor `case DIVIS`
(~`:2577`) yields **0** when the dividend is also zero and otherwise `y[p-1]` — the
previous point of the *destination* column, which at `p == first` is whatever the last
evaluation left there (L2).

### 3.3 Limits and landmines — every one of these has bitten the graph code

| # | Landmine |
|---|---|
| L1 | `STACKMAX` is 2000 (200 before issue 2043, which writes a sum of AC signals out by its parts); overflow is caught at `STACKMAX-2` and returns `-1`. Guard your generated expressions. |
| L2 | **The result lands in a single shared scratch column**, `raw->values[raw->nvars]`. It is overwritten by the *next* evaluation. `get_raw_value()` on an expression trace returns whatever was evaluated last (`src/draw.c:5885`, `:8235`). **Re-evaluate immediately before reading.** |
| L3 | Callers detect "this token is an expression" with `if(strpbrk(express, " \n\t"))` — i.e. **a token counts as an expression only if it contains whitespace**. A single-token formula (`2`, or a bare vector name) is not treated as one. Emit expressions with spaces; never rely on a lone token. |
| L4 | `raw_add_vector()` **reallocs `raw->values`, `raw->names`, `raw->cursor_b_val`**. Any cached pointer into those arrays dangles afterwards (see the note at `src/save.c:1335`). Never hold a `SPICE_DATA *` across an add. |
| L5 | A `node=` entry is `[alias;]<vec-or-RPN> [ '%' [<dataset-digits>] [<rawfile> [<sim_type>]] ]` and there is **exactly one parser**, `node_token_split()`. Issue 0305 exists because six functions hand-rolled it. If the Calculator ever walks `node=`, it becomes caller number nine — **never parser number two**. |
| L6 | `?` and the comparison ops make it easy to write expressions whose value jumps discontinuously; `deriv()` over them produces garbage spikes. Not a bug to fix — a documentation duty for the function help text. |

---

## 4. Window layout — the widget inventory

The layout mirrors the reference screenshot. **This table is a test fixture**: R1xx assert
existence, class, and initial state of each row.

Widget paths are normative — tests address widgets by path.

⚠ **Several of these are children of `.calc` that are *drawn* inside a pane.** `.calc.res`,
`.calc.sel`, `.calc.mode`, `.calc.buf`, `.calc.btb` and `.calc.stk` are all children of the
toplevel (this table says so, and it is normative), and they are managed by
`pack -in .calc.pw.<pane>`, which pack allows for any descendant of the widget's parent.
The consequence to know before editing: such a widget maps **behind** its siblings unless it
is created after them and raised, and `winfo ismapped` returns 1 for a widget that is mapped
and wholly obscured — so the guard has to be stacking order or `winfo containing`, never
`ismapped` alone.

| Id | Path (under `.calc`) | Class | Contents / initial state |
|---|---|---|---|
| W01 | `.calc` | toplevel | title `xschem Calculator` |
| W02 | `.calc.mbar` | menu | cascades: File, Tools, View, Options, Constants, Help |
| W03 | `.calc.res` | frame | collapsible; collapse toggle `.calc.res.tog` |
| W04 | `.calc.res.lab` | label | `Results Dir:` — **plus the provenance**: `Results Dir (waveform viewer):` / `Results Dir (ASE-L session):` / `Results Dir (unavailable):`. **⚠ Since results batch item 10 the provenance is ALWAYS somebody else's** — this window's own context is not consulted at all (U6) — and the fourth form is the refused-loan one, which is not the same thing as "nothing loaded" (T-J). See W05. |
| W05 | `.calc.res.path` | entry | full path of the **selected result**; **readonly, permanently** — `Browse` is inert by ruling and nothing in this window edits the row (U9, `doc/claude/specs/results_selection.md` R502/R502b). **⚠⚠ THE ROW PICKS, AND THIS ROW'S RESOLUTION ORDER WAS REPLACED BY RESULTS BATCH ITEM 10 (2026-08-20).** What follows the next sentence is the item-13 history, kept because it is why the row reaches across windows at all; **the order it describes is superseded**. THE ORDER NOW: the ASE-L session's result and nothing else — for each waveform-viewer token (the active one first), take the 0173 loan and ask `results::current` (R305) in that context; the first answer wins, its provenance is `ase` when the token is a live ASE-L session key and `viewer` otherwise; a **refused** loan is skipped but remembered, and if the walk ends with nothing it is reported as `refused`, never as "no results" (T-J); otherwise `none`. **Three arms of the old order are gone**: `self` (`xschem raw rawfile` in THIS window's context) removed entirely by the user (U6) — the Calculator must never evaluate against a raw a legacy path dropped into a schematic window; the `ase::last_rawfile` derivation removed by crew ruling R502a — a file on disk is not a selection, and under U3 the row must name what Evaluate READS; and `xschem raw rawfile` as the reader, replaced by `results::current` (R503d) because the raw verb names a VCD, a table or a loaded-but-blind database as happily as a result. **What the row names is what Evaluate reads** (R503/U3): `calc::require_result` resolves once, publishes this row from that measurement and only then decides, and with no result Evaluate refuses in U7's words. **⚠ Resolved from the raw the USER is looking at, not only from this window's context. Ruled by the crew 2026-08-15 (item 13).** The report: the Calculator was opened from the schematic editor while an ASE-L session had a state loaded and waveforms on screen, and the row read `(no raw file loaded)` — true of `xschem raw rawfile` in the editor's context and useless, because there *was* a raw and the user was looking at it. The order is `calc::results_source`: **self** (`xschem raw rawfile` in the current context) → **viewer** (a waveform viewer's context, the active token first then registry order) → **ase** (`ase::last_rawfile` of a live session, which already answers `{}` unless the file exists) → **none** (the phase-1a wording, unchanged). **A borrowed path MUST say whose it is** — a path with no provenance is worse than no path, because it reads as the current context's and is silently somebody else's; the short form is on W04's label, the long form (which viewer token / which session key) is the `balloon` tooltip on the entry. Two mechanics are load-bearing: the viewer read goes through `wviewer::enter_ctx`/`leave_ctx` with `borrow 1` — a bare `new_schematic switch` clobbers the viewer's title (issue 0173) and an unborrowed switch is refused 100% of the time from a menu callback, which holds `callback()`'s semaphore (issue 0314) — and a **refused** ticket is *skipped*, never read as "that viewer has no raw" (issues 0313/0314). **R705 binds**: this is a live query, never a cached or persisted value, and it has **three** callers — `calc::build_res`, at the end of building the row, which is the only one that runs on a **first** open and is therefore the one that delivers the reported fix; `calc::open`'s raise arm, for a later open onto a world that has moved; and the row's own **expand**, whose whole meaning is "show me that path again". Do not delete the build-time call as an unlisted extra: the raise arm does not run when there is nothing to raise. **⚠ FOUR callers since item 10, not three**: those three plus `calc::require_result` — Evaluate itself — which is what makes U3's *"the row names what Evaluate reads"* true at the moment it matters rather than merely most of the time. **⚠ THE ROW NAMES THE FILE; THE GATE NAMES THE SLOT** (fixer round, `results_selection.md` R503g): this entry stays a path — one file read as two analyses is one *result* (U11) — while `calc::require_result` also answers `type` and `idx`, because a by-path lookup would hand phase 3 the wrong analysis of the right file (R407c clause 1, landmines L6/L10). **⚠ AND ONE STATE IS KNOWN-BROKEN AND FILED**: a result selected through `Results ▸ Select…`'s `here` arm (no waveform viewer for the session) lands in this window's context, which U6 says the Calculator does not read — issue **0516**. The refusal names the obstacle instead of re-asking for the gesture (`results_selection.md` R503f). |
| W06 | `.calc.sel` | frame | the 22-button radio grid |
| W07 | `.calc.sel.<id>` | radiobutton | one per §5 row; variable `calc::selmode`, **empty = nothing armed**. ⚠ Each carries a `-tristatevalue` that no legitimate `calc::selmode` value can hold: Tk's default tristate value is the EMPTY STRING, which is exactly the "nothing armed" value, so without it all 22 render in Tk's mixed look (a panel-grey disc with a grey dot) at first open — the window ships looking as though every selector were half-armed. Ruled by the crew, 2026-08-15 (phase 1b fix round): `{}` stays the normative unarmed value, the sentinel moves. **Restated by the crew, 2026-08-15 (phase 1e), because a driver brief asked the inventory sweep to assert that `calc::selmode` "is initialised (never the empty string)" and that reads against this row**: two different things are being asked for and only one of them is `{}`-shaped. What must never be the empty string is the **`-tristatevalue`**; what must be `{}` at first open is **`calc::selmode` itself**. "Initialised" is the third fact and it is neither — it means the variable is **seeded before the first radiobutton is created**, because a `-variable` that does not exist yet is created by the widget at its off value, and no check can then tell "deliberately unarmed" from "happened to be empty" (`wave_viewer.tcl:8051-8082` records the same rule for the browser's checkbuttons). `test_calc_widgets` CW3 asserts all three separately. |
| W08 | `.calc.mode` | frame | mode strip |
| W09 | `.calc.mode.off/.family/.wave` | radiobutton | variable `calc::pickscope`, initial `off` |
| W10 | `.calc.mode.clip` | checkbutton | variable `calc::clip`, **initial 1** |
| W11 | `.calc.mode.plot` | button | plot buffer; label **`Plot`** |
| W12 | `.calc.mode.eval` | button | evaluate buffer; label **`Eval`**. **⚠ Gated since results batch item 10 (U7):** with no result selected it refuses with *"No simulation results are loaded. Run a simulation, or pick an existing one with ASE-L ▸ Results ▸ Select."* and does **not** offer to launch ASE-L; with a refused context loan it says that instead (T-J); with a result it falls through to the phase-3 stub, because item 10 settled WHICH database Evaluate reads and none of WHAT it computes. `Plot` and `Table` are deliberately ungated — the ruling names Evaluate. |
| W13 | `.calc.mode.dest` | combobox | values `[wviewer::dest_labels]` (`Append Replace {New Strip} {New SubWin} {New Tab}`, the viewer's own list, read at build time), initial the remembered choice (`calc::w13_saved`, `Append` when none) — the Calculator's own setting (R601) |
| W14 | `.calc.mode.table` | button | show as table; label **`Table`** |
| W15 | `.calc.buf` | text | **the buffer**; height 4, editable, `-undo 1`. ⚠ "height 4" is a **rendered** requirement, not just a `-height` option: the pane that holds it must give it at least its requested height at first open (§4.2). Phase 1b shipped `-height 4` in a pane that allotted 29 px of the 72 requested, so the tool's primary work surface drew one and a half lines with `cget -height` reporting 4. |
| W16 | `.calc.btb` | frame | buffer toolbar |
| W17 | `.calc.btb.enter` | button | push buffer → stack |
| W18 | `.calc.btb.pop` | button | text `Pop` |
| W19 | `.calc.btb.swap` `.roll` `.clrbuf` `.clrstk` | button | stack/buffer edits |
| W20 | `.calc.btb.mplus` | button | text `M+` |
| W21 | `.calc.btb.me` | button | text `ME` |
| W22 | `.calc.btb.undo` `.redo` | button | initial state `disabled` |
| W23 | `.calc.stk` | labelframe | text `Stack`. **The pane that holds it, `.calc.pw.stk`, carries NO title of its own** — phase 0 had titled that pane `Stack` too, and the two nested boxes drew the word twice. Ruled by the crew, 2026-08-15 (phase 1b): the spec's widget keeps the caption, the pane keeps only its frame. |
| W24 | `.calc.stk.list` | listbox | top of stack = index 0; scrolled by `.calc.stk.sb`, which takes the palette like every other widget here (R113) |
| W25 | `.calc.stk.push/.pop/.del/.recall` | button | the four side buttons |
| W26 | `.calc.fn` | frame | function browser |
| W27 | `.calc.fn.cat` | combobox | §7 categories; initial `Special Functions` |
| W28 | `.calc.fn.list` | multi-column list | horizontally scrollable. **Fixed by phase 1d as a `canvas`**, one text item per entry, laid out column-major in `calc::fn_cols` (6) columns of per-column width, with `.calc.fn.hsb` under it and `.calc.fn.vsb` beside it. The alternatives were *rejected*, not skipped, and against this tree: `ttk::treeview` has no cell selection in Tk 8.6 and its tags are per **row**, so a disabled `dft` could not be greyed without greying the five names beside it (RULING-3 needs exactly that); side-by-side listboxes each own their own selection **and their own `xview`**, so the one horizontal scrollbar this row requires could not scroll the grid; a `text` widget yields character-range selection. This is the same enumeration, from the same constraints, that the signal browser records at `src/wave_viewer.tcl:9429-9436`. The vertical scrollbar is not decoration: 56 entries in 6 columns are 10 rows deep and the pane is ~8 rows tall at first open — R112 says the browser is what *scrolls*, not what disappears. |
| W29 | `.calc.pad` | frame | keypad |
| W30 | `.calc.pad.k<n>` | button | **operators only — no digit keys.** Digits are typed into the buffer. **Amended 2026-08-15 by RULING-2** (`doc/claude/calculator_batch/LEDGER.md`), which supersedes both the old `7 8 9 / 4 5 6 * 1 2 3 - 0 ± . +` reading of this row and the 4×4 digit pad in the reference screenshot. **RULING-2 fixed the principle and left the SET to the crew; ruled by the crew 2026-08-15 (phase 1d), the set is the twelve operator tokens `+ - * / ** ? == != > < >= <=` — eleven binary tokens plus the ternary `?`, which R510 does not describe** — `calc::pad_keys`, laid out four to a row, `k1`..`k12` in reading order. Rationale, in the order it decides things: (1) every key emits a token `plot_raw_custom_data()` really lexes (`src/save.c:2414-2425`); a key emitting anything else is not a shortcut but a trap, since §3.1 makes one unknown token return `-1` for the *whole* expression, surfacing phases later as an unexplained failure. (2) A key is not the same as typing the character — which is why keys survive RULING-2 and digits do not: R510/R511 give a binary-operator **button** stack semantics (consume the top two stack entries, push `<second> <top> <op>` as one entry) and no keystroke does that, while a digit has no second meaning and a digit key would only be a slower keyboard. **⚠ That rule covers eleven of the twelve. `?` is NOT binary** — it is the engine's `COND` (`#define COND 49`, `src/save.c:2361`), dispatched at `src/save.c:2531-2536` inside `if(stackptr2 > 2) { /* 3 argument operators */ }` as `stack2[p-3] = stack2[p-2] ? stack2[p-3] : stack2[p-1]; stackptr2 -= 2;`, consuming **three** stack entries (§3.2 classes it as the conditional, and the phase-1d catalogue row says the same). **Phase 4 (ledger item 10) therefore owes `?` its own three-operand rule** and must not read R510 as its contract for this key: a `?` button consumes the top **three** stack entries and pushes `<third> <second> <top> ?`. Emitting `<second> <top> ?` leaves `stackptr2 == 2` at the token, the `stackptr2 > 2` guard is false, `COND` never fires, and the expression silently yields an operand instead of a conditional. That `?` falls outside R510 is a reason to write the rule, not a reason to drop the key: it is a token the engine lexes and it has a button semantics no keystroke supplies. (3) **`±` and `.` are dropped.** Neither is in §3.2; both belong to typing a numeric literal, the job RULING-2 hands to the keyboard. `.` is not even lexable alone — `strtod(".")` fails, so §3.1 looks it up as a *vector name* and the expression returns `-1`. A negative literal is typed `-3`; a negated expression is `-1 *`, which the pad's own `*` composes. (4) The unary functions stay in the function browser, one catalogue entry each (§7.1); duplicating twenty of them here would be the second table R413 forbids, in widget form. |
| W31 | `.calc.pad.u1..u4` | button | `user 1`..`user 4`, a 2×2 block under the keys |
| W32 | `.calc.status` | frame | status line + history dropdown |
| W33 | `.calc.status.msg` | entry/label | readonly, initial empty |
| W34 | `.calc.status.hist` | combobox button | reveals the last 50 messages |

### 4.1 Appearance rules

- **R110** Panels W03, W06, W08, W23, W26 are individually collapsible from the **View**
  menu; collapse state persists across sessions.
- **R111** The window is resizable. The buffer (W15), the stack (W24) **and the function
  browser (W26–W28)** take the extra vertical space; the selector grid, mode strip and
  status bar keep natural height, and **the keypad keeps its natural *width* and its keys
  their natural *height*** — its frame shares the bottom pane's growth (see below).
  **The function browser was added to that list by the crew, 2026-08-15 (phase 1e).** The
  original sentence named *widgets* and was written before the pane tree existed; growth is
  a property of *panes*, and the mapping is what the build actually carries:
  `.calc.pw.sel` `-stretch never` (the Results Dir row, the selector grid and the mode
  strip — exactly what R111 says keeps its natural height), `.calc.pw.buf` and
  `.calc.pw.stk` `always`, `.calc.pw.bot.pad` `never` **in the axis its own pane splits on**
  (the keypad keeps its natural *width*), and `.calc.status` packed outside the panes
  altogether so no sash can move it. The one row the original sentence did not mention at
  all is the function browser, and `.calc.pw.bot -stretch always` is what feeds it —
  which is **R112's** requirement, not a contradiction of it: a browser pinned to its
  natural height would leave 56 entries ten rows deep in an eight-row box no matter how
  large the user made the window, and R112 says the browser is what *scrolls*, not what
  is permanently too small to read. Pinned by `test_calc_widgets` (CW11).
  **The keypad clause was finished by the crew, 2026-08-15 (phase 1e fix round), because
  the sentence above still claimed the keypad "keeps natural height" and the build does not
  do it — and no check covered the clause, so the spec asserted something nothing could
  see.** Measured on `:99`: at first open `.calc.pad` is **198 px** tall against a
  `reqheight` of **115**, and at `900x1000` it is **345 px** against the same unchanged
  `reqheight`, while `.calc.pad.k1` stays **21 px** throughout. The growth arrives through
  the very clause that feeds the browser — `.calc.pw.bot -stretch always` grows the whole
  bottom pane, and `.calc.pad` is packed `-expand 1 -fill both` inside its half of it — so
  refusing it would mean pinning `.calc.pw.bot`, i.e. taking the browser's growth away
  again. **The ruling: only the keypad's WIDTH and its KEYS' height are pinned; the frame
  around the keys grows and the extra is empty pane.** Whether that empty band should be
  filled, or the split changed so it is not there, is a LAYOUT question and phase 0's
  fractions are frozen — it stays recorded as item 4's open look debt (`owed.sh`, "the
  ~180 px of empty pane under `user 3`/`user 4`"), not fixed by rewording a rule.
  Pinned by `test_calc_widgets` CW11 (`the keypad's FRAME grows with the bottom pane`,
  `...while the KEYS keep their natural height`, and a fixture leg that proves the window
  really grew).
- **R112** Minimum size must keep every control reachable — if the layout cannot honour
  that, the function browser is what scrolls, not what disappears.
  **R112 is about pixels, and it is enforced by derivation, not by a constant** (§4.2).
- **R112a** **Every scrollable region scrolls under the pointer, not only over its
  scrollbar.** Ruled by the crew 2026-08-15 (item 13) from the user's phase-1 eyeball
  pass: *"should not require mouse pointer to be over the scrollbar to scroll. Must get
  vertical scroll with mouse scrollwheel if pointer is over the area that needs scrolling
  to make content visible."* The three regions are the function browser (`.calc.fn`), the
  Stack (`.calc.stk`) and the buffer (`.calc.buf` + its toolbar `.calc.btb`).
  - The mechanism is the house one, `nhse_bind_wheel_tree` (`src/xschem.tcl:1589`),
    written from the same feedback about the same defect: **walk the region's widget tree
    and bind every widget**, because Tk delivers a wheel event to the widget under the
    pointer and runs only *that* widget's bindtags — it does not walk up the tree, so a
    bare `bind` on the scrolled canvas misses every sibling and child. `calc::wheel_areas`
    is the table; `calc::wheel_bind_all` runs once, after everything is packed.
  - **The pane holder is a root of its region too** (added by the item-13 review). The
    three content frames are children of `.calc` and are packed *into* their labelframes
    with `-in`, because §4's widget paths are normative — so `winfo children .calc.pw.buf`
    is **empty** and a walk rooted at the content frame can never reach the holder. What
    the holder draws is the pane's title strip and the padding around the scrolling
    content: measured on `:99` at the default 656x680, **25.2%** of the Buffer pane's
    visible area, **16.0%** of the Functions pane's, **10.8%** of the Stack's. That is
    the user's own complaint in miniature, and it was inconsistent as well — `.calc.stk`
    is a Labelframe and *was* bound, only because it happened to be a walk root. Roots:
    `.calc.pw.bot.fn` + `.calc.fn`; `.calc.pw.stk` + `.calc.stk`;
    `.calc.pw.buf` + `.calc.buf` + `.calc.btb`.
  - **ttk comboboxes are excluded** from the walk and it does not descend into one: a
    combobox owns the wheel (`ttk::combobox::Scroll` steps the value) and its popdown is
    a *child* widget, so binding it would break both gestures. Same exclusion, same
    reason, as the house walk's.
  - Steps and direction are **Tk's own class values**, so no region's feel changes:
    5 units for a listbox, 50 pixels for a text; `Button-4`/`%D > 0` scroll toward the start of the
    content; **Shift is the horizontal axis** (`wave_viewer.tcl:16586`), which W28's
    horizontally scrolling function list needs. X11's `Button-4`/`Button-5` and
    Windows/macOS's `<MouseWheel>` are both bound.
  - **The canvas step is 3 units, not `property_form.tcl`'s 1** (ruled by the item-13
    review, and a measured number rather than a taste). The canvas leaves
    `-yscrollincrement` at 0, so a unit is one tenth of the visible height. At 1 unit
    the function browser would have been the slowest region in the window by a factor
    of four — 10% of a viewport per notch against the Stack's ~38% and the buffer's
    ~50% — in a dialog where the wheel is now meant to feel the same wherever the
    pointer is; and, because the walk binds the scrollbars too and every binding
    `break`s, it **replaced** `Scrollbar`'s own class binding and made the one place the
    wheel already worked **3x slower**. Measured on `:99`, one notch over `.calc.fn.vsb`:
    Tk's class binding `0.2205882…`, ours at 1 unit `0.0735294…`, ours at 3 units
    `0.2205882…`. ~~3 units is the number that leaves the scrollbar exactly as it was
    before the item, to the last digit.~~ **Corrected by issue 1760: the vertical step is
    5 units, Tk's own.** The three figures above were equal because that list could
    scroll less than three units in all, so 3, 4 and 5 units each stopped at its end.
    Six more catalogue entries gave the list one more row, and one notch over
    `.calc.fn.vsb` then read `0.2870…` for Tk's class binding and `0.2108…` for ours at
    3 units. With 5 units the two are the same command, so they agree whatever the list
    holds. The horizontal step stays 3 units (Tk has no class binding to match there).
    Do not "restore the house 1 unit" without also
    excluding `Scrollbar` widgets from the walk — and that is the wrong trade, because
    Tk's Scrollbar binding is `v`-only, so a plain wheel over a **horizontal** scrollbar
    does nothing at all and a wheel-dead strip comes back under the function list.
  - Every binding **`break`s**. `Listbox`, `Text` and `Scrollbar` already carry wheel
    class bindings, and without the break one notch would scroll twice.
- **R113** **Colours come from the signal browser's palette, through one accessor.**
  The browser's palette is `ase::palette <role>` (`src/ase_window.tcl:151`) — the
  USER-LOCKED values `panel #f2f2f2`, `table #ffffff`, `header #e8e8e8`,
  `accent #8b0000`, `fieldfg #000000`, `selectbg #4a6984`, `selectfg #ffffff`,
  `disabledbg #d9d9d9`, `disabledfg #a3a3a3` — which `ase::theme`
  (`src/ase_window.tcl:190`) applies to the shared `Ase.*` ttk styles and
  `ase::ui::apply_theme` (`:236`) walks a browser window with, from
  `wviewer::browser_build` (`src/wave_viewer.tcl:8224`) and ~30 other browser sites.
  The Calculator surfaces the same values as `calc::color <role>`
  (`src/calculator.tcl`), which **reads that same dict** for eight of its nine
  roles — `window`/`panel`/`header`/`field`/`accent`/`fieldfg`/`selectbg`/`selectfg`.
  The ninth, `disabledfg`, is deliberately **not** a browser colour: greyed-out
  text follows xschem's own tree-wide convention, the startup option database's
  `*disabledForeground` (`src/xschem.tcl:15731`, `grey50`, set for both colour
  schemes). `calc::color_sources` is the one place the mapping lives.
  No literal colour is written in `src/calculator.tcl`, **and there are no fallback
  defaults**: a role whose source does not resolve throws, because a colour that
  silently defaults renders plausibly, cannot be told from a deliberate one by any
  `cget` check, and then never tracks the palette again.
  ⚠ `calc::color` reads `ase::palette`, **never `ase::theme`**. `ase::theme` is not
  a reader: it creates ASE's three named fonts and does a process-global
  `option add *TCombobox*Listbox.font AseEntryFont`, which changes the dropdown
  font of every `ttk::combobox` in the application — including ones that already
  exist, since a popdown listbox is built lazily. Opening this window must not
  restyle the Graph dialog, Preferences or the Library Manager. For the same
  reason the status history combobox uses a Calculator-local `Calc.TCombobox`
  style rather than the browser's `Ase.TCombobox`.
  ⚠ And **not `ttk::style lookup Ase.Treeview ...`** either. `lookup` walks the
  style name chain and falls through to ttk's root style when the named style
  does not set the option, so `ttk::style lookup NoSuchStyle.Treeview -foreground`
  returns the same value as the real one and no value comparison can tell the two
  apart. `fieldfg`/`selectbg`/`selectfg` were read that way in the first cut of
  phase 1a and were therefore coming from the ambient ttk theme, not from the
  browser; `ase::theme` now declares them on `Ase.Treeview` so the browser's own
  widgets and this window are painted from one definition.
  Still binding: **do not invent a second palette, and do not hardcode a Cadence
  red** — the dark-red accent on panel headers is `[calc::color accent]`, i.e. the
  value the signal browser already uses, never the literal `#8b0000`.
  Every widget that takes a palette **background** takes a palette **foreground**
  with it, hover states included. A background from the palette over a foreground
  from the startup option database is a legibility bug, not a half-fix: under
  `dark_gui_colorscheme` the option database says `*foreground white`
  (`src/xschem.tcl:15745`), which is invisible on this window's light panels.
  Fonts stay stock: nothing in the tree themes fonts for a new dialog, and ASE's named fonts are
  ASE's. **⚠ AMENDED 2026-10-06 BY R114 BELOW, AND THE AMENDMENT IS NARROW.** The window no
  longer renders in the shared `Tk*` fonts: it renders in four private copies of them, which are
  byte-for-byte identical to the originals until the user asks otherwise. What this sentence
  forbids is unchanged — this window still imposes no theme's fonts on anything, and still
  refuses `ase::theme` for the process-global reason given above, which is the same reason R114
  uses private copies rather than configuring the shared fonts. (⚠ The recon document this
  sentence used to cite,
  `doc/claude/calculator_batch/recon/theming.md` §3, **was never committed** — `git log --all`
  on `doc/claude/calculator_batch/recon/` is empty, so the citation was dangling from the day it
  was written. The claim itself is re-checkable in the tree and is kept on that basis; the
  pointer is removed rather than left resolving to nothing. `src/calculator.tcl` carries a second
  dangling `recon/` citation. See `doc/claude/calculator_batch/LEDGER.md`.)
  **Amended 2026-08-15 by RULING-1** (`doc/claude/calculator_batch/LEDGER.md`). The
  original text ("follow existing xschem dialog theming (`src/resources.tcl`); do
  not hand-set colors") was wrong twice: `resources.tcl` contains no theming at all,
  only base64 icons (recon/theming.md §1), and "do not hand-set colors" was read as
  "leave everything default grey" — which is what phase 0 shipped and what the user
  rejected. The prohibition survives as *one palette, not two*; it is no longer a
  prohibition on colouring.
- **R113a — a readonly ttk::combobox is painted by the style's STATE MAP, not by
  `ttk::style configure`.** Both comboboxes here are `-state readonly` (that is what a
  chooser is), and in this tree's ttk theme `configure ... -fieldbackground` does not
  reach that state: the widgets rendered the stock `#d9d9d9` while the style option
  cheerfully reported `#ffffff`, and the checks that read the style option were green
  about a colour that was not on screen. Every Calc.* combobox style therefore carries
  `ttk::style map <style> -fieldbackground {readonly <field>} -foreground {readonly
  <fieldfg>}`, and the check that covers it reads the **map**, not the option.
  Ruled by the crew, 2026-08-15 (phase 1b fix round).

- **R114 — the user sets the window's font size, and the window's own geometry follows it.**
  Asked for by the user on 2026-10-06 (*"I'd like that for the Calculator too - an easy way for
  user to bump up font and therefore readability"*), after the same control landed in the Results
  Display Window under issue 1368. The gesture is **RDW's, to the word**, because the user meets
  it in both windows: an `aA` button at the right end of the buffer toolbar, a hover tooltip
  reading *click to increase font one unit. Ctrl+click to decrease font one unit* (compared
  against `rdw::_font_tip`'s own return value, not a copy of its text), plain click +1,
  Ctrl+click −1.
  - **Four PRIVATE named fonts, never the shared `Tk*` ones** — `CalcUiFont`, `CalcFieldFont`,
    `CalcMonoFont`, `CalcMenuFont`, one per role, each a copy of its stock base taken through
    `font configure` (not `font actual`, which converts a pixel spelling to points behind the
    user's back). Configuring a shared font would resize the attribute editor, the symbol
    property editor, the text-input dialog, editpaths, the graph dialog and the notify popup in
    one click, with nothing on screen saying so; `src/rdw.tcl`'s header enumerates them and names
    *this window's buffer* among the casualties of making that mistake there.
  - **The model is the stored integer `::calc_font_size`, never read back off a font.**
  - **The band is `calc::font_limits` = `{6 20}`, and out-of-band sizes are REFUSED, not
    clamped.** 6 is RDW's floor. The ceiling is a **screen-margin** limit rather than a clipping
    one: nothing in this window clips up to 22, but *this* window's published `wm minsize` grows
    with its font where RDW's is pixel-constant — measured on 1920x1080, 680 px tall at sizes
    6–12 and 935 at 20 — and a minimum taller than the display is a window the user can
    neither shrink nor forget. 21 and 22 are reachable and are the **user's** to ask for;
    unratified under rule debt 1368 with RDW's own band.
  - **`calc::set_font_size` is transactional against the real screen** as well as the band, since
    the band cannot know what display the user has: on a 1366x768 screen the derived minimum
    exceeds the display from about size 16, and `calc::save_layout` persists the geometry.
  - **The sashes are re-derived, not left where they were.** `calc::sash_chain` is pure
    arithmetic — each sash far enough past the one above it to give that pane its request,
    never so far as to starve the panes below it, `calc::pw_list`'s shipped fractions used as
    **floors** so the shipped first-open layout stands wherever it already fits, and every
    coordinate inside landmine D4's grabbable window. The two sash measurements it needs
    (`gap` 8 and `lead` 1 on this Tk) are taken from the **live widget**: `-sashwidth` is 5 and
    using it leaves a 3 px residual per sash, while conflating the gap with the lead shorts
    **every** pane by one pixel.
  - **The pane minimums follow the contents and come back down.** `calc::pane_floors` states
    phase 0's six numbers once; `calc::apply_pane_minsize` recomputes its raise from those floors
    on every step rather than from the live value, which would be a one-way ratchet.
  - **Session-local, like RDW.** `set_ne calc_font_size 0` in `src/xschem.tcl` lets an
    `~/.xschem/xschemrc` pick the starting size. Persisting a user's choice across restarts is a
    new capability for the whole `ciw`/`rdw`/`ase`/`calc` cluster and is not this rule.
  - **Declared, not fixed:** the eight disabled selectors' tooltips stay small (`balloon_show`
    hard-codes `-font fixed` and has 35+ call sites tree-wide); `calc::popdown_extra`'s 460 px is
    a fixed widening, so a larger font shows fewer characters per history entry; `calc::fn_fill`
    resets the browser's scroll position, so a step scrolls it home; and `calc::status_chars`
    stays at 80 — a font-aware width was **built and measured** and it drops the fallback to
    50, which reddens `test_calc_skeleton`'s sentence-fitting row through that row's own
    non-vacuity leg at the shipped font, before any font change at all.
  - **Fenced by** band `CF` of `tests/headless/test_calc_measure.tcl` (every decision, on the
    counted arm, where there is no `font` command at all) and band `S29` of
    `tests/headless/test_calc_skeleton.tcl` (every pixel, on the display arm).

### 4.2 First-open size, and the toplevel minimum

**Ruled by the crew, 2026-08-15 (phase 1b fix round).** Phase 0 chose
`wm minsize .calc 560 620` and the first-open sash fractions `{0.21 0.36 0.64}` against
**empty placeholder panes**, where any split looks plausible. Phase 1b then put real
controls in, and two defects followed that no `cget`-level check could see and that 299
green checks did not:

- the selector grid needs **614 px**, but at the declared minimum the window gave it
  **548**, so `zm` and `data` — and `data` is an ENABLED selector — were entirely off
  screen while `winfo ismapped` still returned 1. Because `save_layout` persists the
  geometry, a window a user had once shrunk stayed unusable across close/reopen.
- the buffer (W15) asks for **72 px** and was allotted **29**, i.e. one and a half of
  its four lines; `bbox 3.0` and `bbox 4.0` were both empty.

The rules that replace those constants:

1. **The minimum width is DERIVED, every time the window is built:**
   `wm minsize` width = `max(floor, [winfo reqwidth .calc.pw.sel])`, applied *after*
   `restore_layout` so a geometry saved while clipped is corrected upward rather than
   replayed. A grid that grows — a longer id, a bigger font, a later item's row —
   carries the minimum with it. This is R112 made mechanical.
2. **The first-open fractions must give every pane at least its requested height.**
   `{0.21 0.42 0.645}` with a height floor of **680** does that, with ≥ 9 px of margin
   on each of the four panes; the surplus goes to `.calc.pw.bot`, the pane item 4 still
   has to fill. The arithmetic is written out at `calc::pw_list`.
3. **The checks that hold these are pixel checks, not option checks** — `winfo height`
   against `winfo reqheight`, `.calc.buf bbox 4.0`, and `winfo containing` at each
   selector's own centre at the declared minimum (`test_calc_skeleton` S21). A
   `cget -height` check cannot see any of it.

Any later item that adds a widget to a pane re-measures. The phase-0 freeze on the
layout means *do not redecorate*; it never meant *ship a control off the window*.

---

## 5. The signal-selection grid

`calc::selmode` holds one of these ids. Selecting one arms a pick (§6).

⚠ **The `Emits into buffer` column is what made the four voltage selectors look alike, and
it is not the whole of what distinguishes them — the `ngspice / xschem source` column is.**
They used to emit `v(<net>)` as *text* alike, with the database that name is resolved in
as the only difference (**R208a**). Reading this table as "all four do the same thing" is
the defect the user reported on 2026-10-07. **Since R208c (2026-10-11) the analysis is in
the text**: each voltage selector emits its own analysis-qualified token, which reads that
analysis of the current result's raw file whatever analysis is current.

| id | row | Label | ngspice / xschem source | Emits into buffer | v1 |
|---|---|---|---|---|---|
| `vt` | 1 | vt | tran raw, node voltage | `vt(<net>)` (R208c) | ✔ |
| `it` | 2 | it | tran raw, a device terminal's current or a source's branch current | a pin: `it(<the raw's name of the terminal>)` (R208f); a source: `it(<src>)` (R208c; picked since R208e) | ✔ |
| `vf` | 1 | vf | ac raw, node voltage (complex) | `vf(<net>)` (R208c) | ✔ |
| `if` | 2 | if | ac raw, terminal current | `if(<dev>)`, as `it` | ✔ |
| `vdc` | 1 | vdc | op raw / `.op` values | `vdc(<net>)` (R208c) | ✔ |
| `idc` | 2 | idc | op raw, terminal current | `idc(<dev>)`, as `it` | ✔ |
| `vs` | 1 | vs | dc-sweep raw, node voltage | `vs(<net>)` (R208c) | ✔ |
| `is` | 2 | is | dc-sweep raw, terminal current | `is(<dev>)`, as `it` | ✔ |
| `op` | 1 | op | device op parameter, one value | `@<dev>[<param>]` | ✔ |
| `opt` | 2 | opt | device op parameter vs time | `@<dev>[<param>]` from tran raw | ✔ |
| `var` | 1 | var | ASE-L design variable | the variable's **numeric value** | ✔ |
| `mp` | 2 | mp | model parameter | — | ✘ disabled |
| `vn` | 1 | vn | noise raw, V/√Hz | `onoise_spectrum` / per-device contribution | ✔ |
| `vn2` | 2 | vn2 | noise power density, V²/Hz | `<vn-expr> dup() *` | ✔ |
| `sp` `zp` `yp` `hp` `vswr` `gd` `zm` | both | RF block | S/Z/Y/H params, VSWR, group delay, port impedance | — | ✘ disabled |
| `data` | 2 | data | **pick by name** from the signal-browser inventory | the chosen vector name | ✔ |

### 5.1 Rules

- **R201** Exactly one selector is active at a time (radio semantics). Re-clicking the
  active one **disarms** it and returns `calc::selmode` to empty.
- **R202** A disabled selector (§1.2) cannot be armed; clicking it writes an explanatory
  line to the status area and leaves `calc::selmode` unchanged.
  ⚠ That line cannot come from the widget's `-command`: Tk's `invoke` and the `Button`
  class bindings both return early on a `-state disabled` widget, so a disabled control's
  `-command` never fires at all. It is delivered by an explicit `<Button-1>` binding
  (`calc::sel_refuse`, phase 1b) — X still delivers events to a disabled widget — which
  also cannot arm anything, because it never touches `calc::selmode`. The tooltip §1.2
  asks for carries the same sentence, through `balloon` (`src/xschem.tcl:12729`), the
  tree's one tooltip mechanism.
- **R203** Voltage selectors pick a **net**; current selectors pick an **instance
  terminal**. The two use different pick modes and different hit tests.
  ⚠ **Amended by R208e (2026-10-12) and R208f (issue 1724)**: the current selectors pick a
  **device pin**, for that terminal's current (R208f), or a **voltage source or ammeter
  instance by its body**, for its branch current (R208e). A voltage selector must refuse a
  terminal-only click, and a current selector a click that is on neither, with a status
  message — not silently.
  The classification is `calc::pick_classify {hit net at}`, a **pure** function of three
  values already measured at the click site, so every refusal is drivable with no
  schematic and no canvas:
  `xschem object_at` at the **un-snapped** point, `ase::ui::sod_net_at` at the same point,
  and `xschem net_at` at the **snapped** point. It answers one of `net`, `terminal`,
  `body`, `unnamed`, `nothing`.
  ⚠ `unnamed` is a **fifth** class and it exists because the fourth sentence was wrong. A
  wire whose net does not resolve is a real case, not a degenerate one: `xschem
  net_name_at` answers the empty string for a wire the **active netlist type** skips
  (`spice_ignore` / `lvs_ignore`, `netlist.c` `skip_wire`), and issue 0160's locked wire
  reaches the same place. Folded into `body`, the refusal read *"that wire is not a net"* —
  about a wire — which is the kind of plausible-wrong sentence that sends a user to look
  for the defect in their own schematic. It takes the *no name* sentence instead, the same
  one an empty token earns, because it is the same user-facing fact.
  ⚠ The two pairs are not interchangeable and the split is measured, not stylistic. Issue
  1303 swept 23725 points on `xschem_library/examples/cmos_inv.sch`: **6.4 % of
  grid-snapped reads miss the object entirely and 0.5 % resolve to a different one**,
  silently — so the pair that decides what gets inserted is the un-snapped one, with no
  fallback to the grid pair, because that fallback *is* the defect. `xschem net_at` is a
  **bit-exact** on-copper predicate (measured on an `nmos4`'s `g` pin: 1 at offset 0, 0 at
  offset 0.0001), so it is asked at the snapped pair where it can answer at all, and all
  it can do is turn `body` into `terminal` — i.e. choose between two refusals. No
  insertion and no outcome turns on it.
  ⚠ **The un-snapped pair a real click reads is the one its own press has just written**
  (issue 1724, 2026-11-19): the press's script hands the press's position to the engine
  before `calc::pick_click` runs, because the engine also takes that pair from the
  canvas's `<Configure>` events (issue 1659). R307 has the measurement.
- **R204** The emitted name is exactly what `xschem raw index <name>` resolves. **Before
  inserting, the Calculator verifies the name resolves in the current raw**; if it does
  not, it inserts nothing and reports which name failed. (This is the guard against L3/§3.1
  producing a whole-expression `-1` three steps later, where it is undebuggable.)
  The ladder is `calc::pick_lookup`, and its order is forced by what each verb does with
  nothing loaded: **`xschem raw loaded` answers `-1` silently while `xschem raw index` and
  `xschem raw list` both *raise* `No raw file loaded`** (measured), so `raw loaded >= 0`
  is asked first and every later rung is caught anyway.
  ⚠ **The verification runs inside the viewer's own context, not the design window's.**
  The raw belongs to the waveform viewer, so `xschem raw index` raises in the design
  window. The name is therefore composed in the **design** context — where `resolved_net`
  and the hierarchy live — and resolved in the **viewer's**, across
  `wviewer::enter_ctx`/`leave_ctx` (`calc::pick_in_token`, which is
  `calc::eval_in_token`'s own bracket). A **refused** ticket is reported as *busy* and
  never as "that name does not resolve": from outside the loan the two are
  indistinguishable, and guessing the second blames the user's click for the viewer's lock.
- **R205** `vn2` is emitted as an expression (`<expr> dup() *`), not as a distinct vector.
  It therefore always contains whitespace, satisfying L3.
- **R206** `var` inserts the variable's **value**, not its name — the RPN evaluator has no
  variable namespace. The status area states the substitution that was made.
- **R207** Hierarchical names use the current `.raw`'s own convention. Do not construct
  them from `xctx->sch_path`; read them back from the raw inventory. (Case handling in
  particular: ngspice lower-cases device-card strings silently — see the mixed-signal
  cosim notes.)
  Implemented as two commands and not one: `xschem raw index <cand>` for the index, then
  `lindex [split [string trim [xschem raw list]] "\n"] <idx>` for **the raw's own
  spelling**, which is what gets inserted. The hierarchical half comes from `xschem
  resolved_net` through `ase::ui::sod_qualify`; this file assembles no name out of
  `sch_path`.
  ⚠ **The read-back is what makes R207 enforceable, and the measurement is the reason.**
  `xschem raw index` is **case-insensitive and also accepts a bare net name**: on the
  committed tran fixture `index(v(sq))`, `index(V(SQ))`, `index(SQ)` and `index(sq)` all
  answer **9**. So the index check alone can *never* see a case error, and the byte
  identity of the inventory read-back against the candidate is the whole fence.
  ⚠ And it is sound on an **AC** database too, which had to be measured because `vf` is an
  AC selector: `read_dataset` stores four doubles per AC variable and doubles
  `raw->nvars`, and `xschem raw list` prints `raw->names[i]` for all `nvars` while `raw
  index` indexes the same array — so the two agree. Same fixture read as `ac`: 40 rows,
  `index(v(sq))` 36 → `v(sq)`, `index(ph(sq))` 37 → `ph(sq)`, `index(frequency)` 0. Read
  as `tran`: 10 rows, `index(v(sq))` 9 → `v(sq)`, `index(time)` 0, **`index(v(time))`
  −1** — which is why no "skip the sweep column" guard is needed or wanted: the `v(...)`
  wrap already makes the sweep column unreachable, and a guard on `idx >= 1` would falsely
  refuse a legitimate index-0 column.
  A read-back carrying whitespace is **refused rather than inserted**: §3.1's lexer splits
  on `" \t\n"`, so such a name cannot be evaluated and inserting it would move the
  failure three steps downstream, which is exactly what R204 exists to prevent.
- **R208** A net pick is a **mode** (one-shot on success since R208b), and the buffer gets the **evaluable** name
  while the status line gets the **Cadence** path. Both halves are the user's ruling
  (2026-10-07).
  Cadence's own spelling, `vt("/hier/path/to/net")`, is SKILL syntax that this tree's RPN
  engine cannot lex (§3.1 splits on whitespace; `calc::rpn_bad_token` answers *unknown
  token* for it), so taking it literally would need a translation layer in front of the
  evaluator. What ships instead puts the recognisable half in front of the user beside the
  half the engine resolves:

  ```
  buffer:  an_expression+ vt(x1.i2.net)
  status:  selector vt: vt(x1.i2.net) (transient) from /X1/I2/net
  ```

  The single space is **forced, not chosen**: `calc::token_sep` inserts it because the
  lexer would otherwise read `an_expression+v(sq)` as one unknown token (measured).
  **The pick raises AND focuses the schematic**, which is the user's own correction
  (2026-10-07: *"focus is not raising. Really, what I meant was raise and focus - the way
  we do for other things like the library manager"*). It calls
  `ase::ui::design_window` in its **default** `always` mode, which routes through
  `raise_activate_toplevel` — withdraw, deiconify, raise, then `xschem activate_window` —
  byte-for-byte what `libmgr::raise_to_front` does, plus the `after idle` refocus that
  proc also has, because the re-map hands the keyboard to the **toplevel** after the canvas
  has already been focused.
  ⚠ **An earlier revision passed `ifhidden` and that was the defect.** Its predicate is
  `winfo ismapped`, which is **true of a window merely covered by the Calculator**, so it
  took the cheap arm — a bare `raise`, inert on a server advertising no window-manager
  protocol. The name is a misnomer: it means *if unmapped*, not *if not visible*. The fix
  belongs in the Calculator and **not** in `ase::ui::design_window`, which has six callers;
  the two others passing `ifhidden` gate on a **context** test rather than on visibility,
  where a re-map is issue 0616's reported defect.
  ⚠ **And because the schematic now deliberately covers the Calculator, every per-click
  sentence is written to the design window's own status slot as well** — through
  `pick(prompt)`, so the 80 ms pump keeps it up against C's `update_statusbar()` blanking
  the slot, *and* directly, so the user reads it in the same frame as their click.
  ⚠ **Superseded by R208b**: the mode used to stay armed after a successful pick. Its
  other exits are `Escape` (R306), a re-click on the armed
  selector (R201), a click on another selector, the design window going away, a
  navigation that takes the design out of that window's hierarchy stack, closing the
  Calculator, and ASE-L's Select On Design being entered (both R307). A miss — empty canvas, a device body, a terminal, an unresolvable
  name, a wire with no resolvable name — refuses **with a sentence** and leaves the mode
  live, because a mode that ended on a mis-click would be unusable.
- **R208b** **A pick that resolves a net is ONE-SHOT** — the user's correction of R208's
  sticky mode, 2026-10-08 (`doc/claude/calc_feedback_batch/BATCH.md` item 9): *"Clicking
  on one of the Selectors (such as vt or vf) is a one-time thing. User is not expected to
  click on multiple nets in the schematic. so, ESC should not be required to exit that
  "mode"."* The name is inserted, the success sentence is written to both status
  channels, and the mode ends **on the release of that same click**: `::calc::selmode`
  clears, the five seized slots are handed back byte-identically, and the design window's
  slot keeps the success sentence in its neutral state until C next blanks it. The end
  waits for the release, not the press, because the press never reached C — handing the
  slots back mid-click would let a held drift reach C as a rubber band (`select_rect`
  START + `unselect_all`), which clears the user's selection (row PG4's drift drive).
  A **miss** still refuses with its sentence and **leaves the mode armed** — the
  assistant's choice, recorded as owed rule `calc_r208b_miss_stays_armed`. An ESC
  between the resolving press and its release ends the mode as `picked`, not
  `cancelled`, since the name is already in the buffer. The RDW's pick
  (`rdw::pick_*`) shares no code with this one and is unchanged.
  ⚠ **Superseded by R208e (2026-10-12)** for the current ids: they are armed now, on a
  source pick. The paragraph below is the record of the scope before it.
  ⚠ **v1 scope is the four voltage ids** (`vt` `vf` `vdc` `vs`), which §5's table gives
  one emission. The current ids pick a terminal (R203), §5 gives them `@<dev>[<term>]`,
  and the tree's only zoom-scaled pin hit test (`find_closest_pin`, `findnet.c`) has **no
  Tcl door** — so that is a separate unit needing a new read-only `scheduler.c` verb, and
  the other ten ids keep naming themselves and their phase.
  ⚠ **A bus refuses and names the bits.** The buffer takes one name and the resolver
  answers a comma-joined multi-bit string the engine will not evaluate; a bit-chooser
  dialog opening inside a modal pick is worse. Declared v1 limit.
- **R208a** **There IS an analysis gate, and it is the user's own correction of R208.**
  ⚠ **Amended by R208c (2026-10-11)**: the gate now asks whether the current result's raw
  file *holds* the selector's analysis, not whether that analysis is the current one, and
  the "at most ONE selector can arm" consequence below no longer holds. The refusal
  sentence is now *"selector vf: this result has no AC analysis"*.
  Their words, 2026-10-07: *"vt and vf both put `v(netname)` in the calculator buffer. We
  need different functions because vt and vf are different things."*
  ⚠ **R208 as first written said the opposite** — *"No analysis gate … a row asserts the
  four ids behave identically"* — reasoned from ADE-L being a floor and from `v(<net>)`
  resolving in every analysis. That reasoning was wrong about the thing that matters, and
  the measurement says so: on the committed fixture the one buffer text `v(lp)` answers
  **0.99830244** read as `tran`, **0.4472136** read as `ac` and **0** read as `op`, and
  `calc::pick_lookup` approves it in all three — because `xschem raw index` is a name
  lookup in whatever database happens to be loaded. On an `op` read `v(sq)` is even index
  0. So nothing in the buffer, the status line or the refusal vocabulary could say which of
  those numbers the user was looking at. **R204's inventory check is measured not to
  discriminate**, which is exactly what the superseded clause leaned on.
  Each voltage selector names one analysis — `vt` transient, `vf` AC, `vdc` operating
  point, `vs` DC sweep (§5's table, read as what it always said) — and arming one against
  a result of another analysis **refuses, naming both**: *"selector vf: needs an AC result;
  this one is transient"*. A successful pick's sentence names the analysis it read, in the
  **head** of the line, so a long path cannot push it off.
  ⚠ **Why a gate and not a tag in the buffer text.** A spelling like `v(bg)@ac` cannot
  resolve as the tree stands: `ase::attach_dbs` **drops every analog slot but the one just
  read**, so the Calculator sees exactly one analysis at a time, and a tag would need it to
  re-read a database on demand — which falsifies `calc::eval_in_token`'s header, fights
  that invariant, and would be undone by the next run's attach. That is a change to ASE-L's
  attach policy, not a Calculator change. The gate is right under every spelling, so it
  ships first; Cadence's own `VT("/net")` notation is its own unit.
  ⚠⚠ **SUPERSEDED BY R208c — kept as the record of why it was once true. A CONSEQUENCE
  WORTH STATING PLAINLY: at most ONE of the four voltage selectors can arm against any
  given result.** The Calculator holds one database at a time, so on a
  transient result `vt` arms and `vf`/`vdc`/`vs` all refuse — by design, and with a sentence
  that says which analysis is loaded, so the user knows to pick a different result rather
  than wondering why a button did nothing. This is why the "press another selector" path
  now means *end the live pick, then judge the new id*: the release must happen before the
  judgement, or a refusal would leave the previous selector's seize on the canvas.
  ⚠ **`vdc` is mapped to `op` alone.** `src/save.c` stores a multi-point "Operating
  Point" plot read as `op` under sim type `dc`. ⚠ **SUPERSEDED BY R208c:** this paragraph
  used to say nobody had measured that case; bands AT10 and AT14 of
  `test_calc_analysis_tokens` now measure it every run, on a multi-point-op file built from
  the committed fixture — `vdc` reads it, and `vs` is refused there because presence comes
  from the file's `Plotname:` records, not the stored type. Accepting `dc` for `vdc` would make a DC-sweep raw answer with its **last sweep
  point**, a plausible wrong number; refusing it costs a sentence that names what is
  loaded, which the user can act on and report. Preferring the legible refusal over the
  plausible-wrong number is the recoverable direction, and widening the table is one line.
  ⚠ The gate is asked in `calc::pick_decide`, which already has the id and already carries
  the loaded database's `type` from `calc::require_result` — so it costs no new query, and
  `calc::pick_name` and `calc::pick_lookup` keep signatures that **cannot** discriminate
  (band PK1 pins them). The analysis words shown to the user are one map
  (`calc::analysis_words`), so the refusal and the success sentence cannot disagree, and
  they are the user's words rather than the simulator's: *transient*, *AC*, *operating
  point*, *DC sweep*.
  ⚠ An earlier spelling of PK1's row drove all four ids through `calc::pick_name` and
  compared the answers — which agree **by construction**, because `$id` appeared in the
  loop and in nothing the loop called. It was vacuous and is recorded here because the
  shape recurs: a sweep over a parameter the subject cannot see measures nothing.

- **R208c** **Analysis-qualified signals: `vt(net)`, `vf(net)`, `vdc(net)`, `vs(net)`, and the
  currents `it()`, `if()`, `idc()`, `is()`.**
  The user's ruling, 2026-10-11: *"A simulation could have both AC and TRAN simulations.
  The vt or vf need to intelligently pick FROM the loaded results."* (following their
  2026-10-07 *"vt and vf both put v(netname) in the calculator buffer. We need different
  functions because vt and vf are different things."*). One ASE-L run writes one raw file
  with one plot per analysis (issue 0929), and U11 rules that run is ONE result whose
  analyses are dimensions inside it — so a token naming an analysis reads a sibling plot of
  the result the session already selected, which U6 (no `self` arm: never resolve a result
  out of the Calculator's own context) does not forbid.
  - **The tokens.** `vt` → `tran`, `vf` → `ac`, `vdc` → `op`, `vs` → `dc`, the table being
    `calc::pick_analyses`. Bare or with Cadence quotes (`vf("lp")`); an uppercase id is
    accepted too.
  - **The current tokens (2026-10-12).** `it(name)`, `if(name)`, `idc(name)` and `is(name)`
    are the same four analyses for a current: each reads `i(name)` from its own analysis of
    the current result's raw file, exactly as the voltage token reads `v(net)` — same
    bracket (`calc::aq_run`), same guard (`calc::aq_guard`), same mixed refusal (*"Cannot
    evaluate: it() and vf() read different analyses"*), same case rule (`IT(v1)` and
    `Idc("v1")` are accepted). `calc::aq_analyses` is the eight-entry table the evaluator
    reads, and since R208e it IS `calc::pick_analyses`: the current selectors are armed
    (a source by R208e, a device pin by R208f). `calc::aq_strip`
    rewrites a current token to `i(name)` for the engine and the save list
    (`ase::output_signal`, `calc::eval_text_signals`), and the infix translator reads all
    eight as signals (`calc::ix_wrappers`). The user's ruling that prompted them: *"in
    Cadence ADE, there is no such thing as v(signal_name). It always has to be VT, VF,
    etc."* Band AT16 of `test_calc_analysis_tokens`. A leading-slash Cadence path (`vt("/lp")`) is not a token and stays refused
    naming the text (§3.1, row Q6).
  - **The selectors** insert the qualified token, spelled with the selected analysis's own
    column name read back inside that analysis (`calc::pick_lookup_in`), and the success
    sentence names the analysis: *"selector vf: vf(lp) (AC) from /lp"*. A selector arms
    when the result's raw file holds its analysis — asked always, through
    `calc::aq_present`, even when the stored type equals the selector's analysis (band
    AT14: `vs` does not arm on a `dc`-stored multi-point operating point) — presence is read live from the file's
    own `Plotname:` records (`calc::raw_analyses`, which reads each record with `calc::analysis_of_plot`, through `ase::cap_raw_plots`, which seeks
    past every binary payload) — and refuses only when the run wrote none: *"selector vs:
    this result has no DC sweep analysis"*.
  - **Evaluation** (Eval, measurement verbs through Eval): the press decides the analysis
    once (`calc::aq_plan`). None: unchanged. Two different ones: refused, *"Cannot
    evaluate: vt() and vf() read different analyses"*. One: inside the viewer's context
    loan, `calc::aq_run` snapshots the current slot, enters `(rawfile, analysis)` with
    `xschem raw read` (which switches to a registered slot or reads it on demand, and never
    runs `update_op()`), evaluates with the qualified tokens rewritten to `v(...)`, restores
    the exact slot, clears any slot it added (and restores again, issue 1636), and compares
    the whole `xschem raw info` text with the snapshot — a mismatch is a refusal (band AT11).
    `xschem raw info` is byte-identical before and after, with ONE exception that is the
    press's own answer: a verb answering a WAVE (`riseTime`/`slewRate` with nth 0, the
    `dutyCycle`/`frequency` series) registers a `__calc_destN table` destination inside
    the bracket, and that slot is KEPT, appended after the user's slots, and handed to the
    viewer. Before 2026-10-11's repair the bracket counted it as a leak, refused the press
    with a false *"could not return to the AC analysis"* and left the destination behind
    (band AT13, and PG15w through the real press). The exemption is by name and type
    only; any other slot a command leaves is still refused. The slot a read added is found
    by the registry DIFF (a read appends) and cleared BY INDEX, never re-matched by type:
    a multi-point `Operating Point` plot read as `op` is stored as sim type `dc`, and a
    type match both failed the press and left one stray `<file> dc` slot per press (band
    AT10). While the bracket runs, `calc::aq_guard` accepts the analysis the bracket
    entered (`calc::aq_active`) rather than the stored type. `xschem raw clear` now
    repaints the design window's Waves menu cue from the slot it leaves current, so a
    bracket no longer greys it under a loaded database (band AT12, display arm; declared
    limit: with the user's slot other than slot 0 the cue describes slot 0, a state ASE-L
    never reaches). A run with no such analysis: *"Cannot evaluate: this
    result has no AC analysis"*.
  - **Plot** draws in the database the viewer shows and never switches it: a token for that
    analysis is plotted as the plain name; any other is refused, *"Cannot plot vf(): the
    waveform viewer shows transient"* — never plotted from the wrong column. A token whose
    analysis equals the shown database's stored type is still asked `calc::aq_guard`'s
    presence check, so `vs(lp)` on a `dc`-stored multi-point operating point is refused
    with Eval's own *"Cannot evaluate: this result has no DC sweep analysis"* (band AT14).
  - **The guard.** A qualified token is never evaluated against another analysis whoever
    calls: `calc::aq_guard` is asked inside `calc::eval_rpn`, every measurement verb's
    invocation and `calc::plot_rpn`, so a door that forgets the bracket refuses (*"Cannot
    evaluate vf(): the loaded analysis is transient"*) instead of serving a wrong number.
  - Every refusal goes through `calc::status` (which tees the CIW); the buffer and the stack
    keep what was typed.
  - ⚠ ~~**DECLARED LIMIT: only qualified tokens are analysis-checked.** A plain `v(net)` still
    reads whatever analysis is current, exactly as before R208c; inside an expression that
    carries a qualifier it is read in that qualifier's analysis, because one expression is
    evaluated in one database.~~ **SUPERSEDED BY R208d (2026-10-12) at every door the user
    types into**: a plain `v(net)` is now refused there. The engine below the doors
    (`calc::eval_rpn`, the verbs) still reads a plain name in the current database, which is
    what the doors hand it after `calc::aq_strip`.
  - **Every qualified token is seen**, adjacent ones included (`vf(lp)vt(lp)` is refused
    with the mixed sentence), and a refusal naming a token names it **as typed**:
    `vf(nosuch)` is refused naming `'vf(nosuch)'`, not the `v(nosuch)` it is rewritten to
    for the engine (`calc::aq_name_back`, in Eval, Plot and the verbs' door; band AT15).
  - ⚠ An on-demand read costs one parse of that plot per press; nothing is cached (R705).
    An already-registered sibling slot bound to another schematic is re-bound to the
    viewer's by the enter verb — the same re-binding `raw select` does for a run's
    analyses (R301a).
  - ⚠ A multi-point operating point SHOWN in the viewer is stored as `dc`, so Plot of
    `vdc(...)` against it is refused naming the DC sweep (declared; the stored type is the
    only one `xschem raw info` reports).
  - **Presence is asked even when the stored type matches.** For the same reason, `vs(...)`
    with that `dc`-stored operating point current is refused, *"Cannot evaluate: this
    result has no DC sweep analysis"*, by `calc::aq_run` and by `calc::aq_guard` alike,
    because the file's own `Plotname:` records hold no DC sweep (band AT14). A file whose
    records cannot be read at all evaluates in place as before R208c.
  - Fences: `tests/headless/test_calc_analysis_tokens.tcl` (counted arm: bands AT1–AT11,
    AT13–AT16; display arm: band AT12; registered in both lists), rows PK1 of
    `test_calc_selector_names`, PG3/PG4/PG8/PG13/PG14 and bands PG15/PG15w of
    `test_calc_pick` (display arm: the real presses through the real loan).

- **R208e** **The current selectors `it`/`if`/`idc`/`is` pick a voltage source or ammeter.**
  The driver's decision (2026-10-12), open to the user's overruling: a click **anywhere on
  the body** of an instance whose `cell::type` is `vsource` or `ammeter` inserts
  `it(<inst>)` (or `if`/`idc`/`is`), exactly as ASE-L's Select-On-Design maps such a click
  to `i(<inst>)`. The rule is **one proc**, `ase::ui::sod_source_at {hit}`, called by both
  `ase::ui::sod_click` and the Calculator's click (through `calc::pick_imeasure`, R208f),
  so the two gestures cannot disagree about
  which devices have a current to pick. Everything else mirrors the voltage selectors:
  the same arm (raise and focus the design, five seized slots, the prompt on the design
  window's slot), the same analysis gate (`calc::pick_analyses` now holds all eight ids and
  `calc::aq_analyses` IS that table), R204's verify-then-insert read-back (the raw spells a
  branch current `i(vsq)`, so the token is `it(vsq)`), one-shot on success (R208b), a
  miss refusing with a sentence and leaving the mode armed, ESC, and the Cadence path on
  the status line (`selector it: it(vsq) (transient) from /Vsq`). The hierarchical name is
  `ase::ui::sod_qualify current`'s branch-prefix rule (`i(v.x1.v1)`).
  - Sentences: R208f reworded the four this requirement gave the current selectors (arm,
    prompt, empty canvas, a click on something with no current) and lists them.
  - **The limit this requirement declared is closed by R208f**: a device **terminal**'s
    current is picked by a click on its pin.
  - Code: `calc::pick_kind`, `calc::pick_iclassify` (pure), `calc::pick_iname`,
    `ase::ui::sod_source_at`. Fences: band PK12 of
    `tests/headless/test_calc_selector_names.tcl` (decision, `hcases`) and band PG18 of
    `tests/headless/test_calc_pick.tcl` (gesture, `dcases`).
- **R208f** **The current selectors pick a device pin: that terminal's current** (issue
  1724, the sibling of ASE-L's Select On Design learning the same click). With `it`, `if`,
  `idc` or `is` armed, a click on an instance pin inserts the current into that terminal,
  when the loaded result holds its vector.
  - **One pin rule and one naming rule, ASE-L's.** Which pin is under the cursor is
    `ase::ui::sod_terminal_at <session> <x> <y>` at the **un-snapped** cursor: the pin
    radius plus its 10-unit bound, a click on a wire off the pin's own square is the wire,
    and where two devices share a point the device on the cursor's side wins (ase_l.md, the
    terminal-current rules). Whether that terminal may be named, and what the simulator
    calls its current, is `ase::ui::sod_terminal_resolve <session> <pin>`. The Calculator
    calls both — and the source rule — from one proc, `calc::pick_imeasure`, and re-spells
    neither. The session is the one the pick was armed for; a result with no ASE-L session
    never arms (`nodesign`), so a click always has one.
  - **Order, as in Select On Design:** a device pin first, then the source rule. The pin of
    a voltage source is its terminal; its body is its branch current.
  - **The Calculator writes no deck and cannot add a probe.** So:
    - a terminal the result **holds** is inserted (verify-then-insert, R204);
    - a terminal it does **not** hold inserts nothing and says where to ask for it:
      *"selector it: i(M1:d) is not in this result; ASE-L Outputs: To Be Plotted, rerun"*.
      The sentence names the path after which the same click resolves. The Calculator
      reads the database the session's viewer has LOADED (`calc::require_result`), and a
      finished run loads its results there only when it plots a row
      (`ase::ui::auto_plot`). A pin picked under Outputs > To Be Plotted > Select On
      Design is saved AND plotted, so that run is seen here; one picked under To Be Saved
      is in the results file and not yet in the loaded database. **Measured** on a real
      session with real runs: after a To Be Saved pick and a rerun the same click still
      said the sentence; Results > Direct Plot then ESC, or the `~` button with a
      Plot-ticked row, made it resolve; doing nothing, `~` with no Plot-ticked row, Tools >
      Waveform Viewer, the viewer's Location bar on the same file and Results > Select of
      the same file did not. Followed literally (To Be Plotted, Select On Design, the
      pin, rerun), the click then inserted `it(ra.n1)`, also for a pin that was already
      saved, whose row gains Plot. The whole menu path does not fit the status line's
      room, so the sentence stops at the cascade that holds Select On Design. ⚠ Declared:
      in a session with only an operating point, with the viewer on the op slot, nothing
      that was tried reloads it and the path does not complete; and a selector whose
      analysis is not the one the viewer shows reads the results file anew at each click
      (`calc::aq_run`), so only the selector of the shown analysis can be stale;
    - **on the pin of a voltage source or an ammeter**, a terminal the result does not
      hold — or one the naming rule refuses — falls back to the source's own branch
      current, as a click on its body (Direct Plot does the same). If the result holds
      neither, the refusal is the source's (*"… i(Vam) is not in this result; nothing
      inserted"*) and nothing is said about a sign.
      **The sign.** A source's branch current is the current into its FIRST node:
      `i(v1)` equals `i(v1:n1)` and is the negative of `i(v1:n2)` (measured, ase_l.md
      R-OUT17). On the first node the stand-in is the pin's own number and nothing
      more is said. On the source's SECOND node it has the opposite sign, and the click
      says so before its last sentence: *"selector it: V1 pin m: inserted the source's
      current, the negative of this pin's"* (arm `srcneg`). Once that pin is probed the
      same click inserts `it(v1.n2)`, of the opposite sign, and says nothing. On a pin
      that is NEITHER of the first two nodes the stand-in says nothing about that pin at
      all: the current into a controlling node of a controlled source is zero, and a pin
      the netlist line does not carry is no node of the element. There the click says
      *"selector it: E1 pin cp: inserted the source's current, which is not this pin's"*
      (arm `srcother`; the controlling pins of the stock `vsource_pwl.sym`, a pin of
      `filesource.sym`). Which node the pin is comes from ASE-L's rule,
      `ase::ui::sod_term_pin_place`, the one Direct Plot's stand-in asks, so the two
      gestures cannot disagree: the position in the naming rule's own token when it ends
      in `:n<position>`, else the pin's place on the instance's netlist line.
      `calc::pick_iplace {term res}` asks it and answers `first`, `second` or `other`.
      Without that rule it asks the older one, `ase::ui::sod_term_first_pin`, which knows
      the first pin from the rest. A rule that raises, or a word that is none of the
      three, leaves the pin taken for the first, and no sign is said. A click on the
      source's BODY carries no pin and says nothing.
  - **What is inserted.** The candidate is `i(<path>:<terminal>)` with the token's case
    kept; the name inserted is the raw's own, read back from `xschem raw list` (R207), with
    the selector's id. The reader stores every `:` of a vector name as `.`, so a click on
    `R9`'s first pin inserts `it(r9.n1)` and the terminal `x1.xm1:d` inserts
    `it(x1.xm1.d)`. Typed by hand, the file's colon spelling (`it(x1.xm1:d)`) reads the
    same column. ⚠ **Declared limit:** ASE-L spells the same vector with the colon in an
    Outputs row, and only that spelling gets a `.probe` card (`ase::probe_split`): the
    Calculator's inserted token is for the Calculator (a row of band PK13 measures both
    predicates' answers).
  - **Refused, with a sentence, the mode left armed:** a pin that is several vectors (a bus
    instance or a bus pin), listing them — *"selector it: Rbus[1]:n1, Rbus[0]:n1 is a bus;
    pick one bit"* — because the buffer takes one token per click and a pick has no bit
    dialog; a pin the naming rule refuses, with that rule's reason — *"selector it: cannot
    name the current of M1 pin d: flat netlisting renames every device; use an ammeter in
    series"*; a click with no current to pick — *"selector it: no current there; click a
    device pin, voltage source or ammeter"*; empty canvas — *"selector it: nothing there;
    click a device pin, voltage source or ammeter"*.
  - **Said before the click's last sentence**, into the status history and the CIW: the
    other device pins on the same point (*"selector it: that point is also Rb pin P; the
    click took Ra pin M"*) and the naming rule's caution (a subcircuit port named from the
    symbol's pin for want of a `.subckt` header that names the port). When the source's
    current stood in and was inserted, the shared point is said in the stand-in's own
    words (*"selector it: that point is also R7 pin P; the click took the current of
    V1"*), then the sign note above; the caution is not. A pin test that raises is said
    the same way and the click is read as one off any pin.
  - **Sentences of the arm:** *"selector it: click a device pin, voltage source or ammeter;
    ESC cancels"*, and on the design window *"Calculator it: click a device pin, voltage
    source or ammeter; ESC cancels"*. The success sentence names the analysis and the
    instance's path with the pin as the symbol spells it: *"selector it: it(r9.n1)
    (transient) from /R9:P"*.
  - **The prompt names the pin.** While `it`, `if`, `idc` or `is` is armed and the pointer
    is on a device pin, the design window's prompt ends with that pin, by the rule the
    click itself uses: *"Calculator it: click a device pin, voltage source or ammeter;
    ESC cancels — pin R9:P"*. After a miss the slot shows the miss sentence followed by
    the same words; the status line and the history get the sentence alone.
    `calc::pick_hover` asks `ase::ui::sod_terminal_at` at the un-snapped pointer for the
    armed session, behind the click's own `calc::pick_base` test and only on the pick's
    canvas, never raises, and keeps its answer with the pointer, the zoom, the window,
    the sheet and its instance and wire counts; `calc::pick_hover_text` is its words.
    `calc::pick_pump` and `calc::pick_echo`, the two writers of that slot, both append
    it. A voltage selector's prompt names no pin. The editor's hover outline does not say
    this: while the pick waits it is on the object under the crosshair (on a pin with a wire
    ending on it the wire) and shows no pin's box (issue 2223), and the click takes
    the terminal by this mode's own rule. Select On Design's prompt says the same for its own mode, with
    *"(terminal current)"* behind the pin, which is left out here because every click
    under a current selector is a current.
  - Unchanged: one-shot on success (R208b), a miss leaves the mode armed, ESC, the analysis
    gate, the context loan for the lookup (R204), and the voltage selectors, which still
    refuse a device terminal.
  - Code: `calc::pick_imeasure` (what the cursor is on), `calc::pick_iplan` (pure: a
    refusal, or the candidates in order; the stand-in step records the pin it stands in
    for, which node of the source it is (the key `place`, from `calc::pick_iplace`), and
    the pins that share its point),
    `calc::pick_iresolve` (the lookups), `calc::pick_inotes`, `calc::pick_hover`,
    `calc::pick_hover_text`, and arms `noterm`, `absent`, `also`, `caution`, `srcneg`,
    `srcother`, `pinerr` of `calc::pick_msg`. `absent` and `srcneg` fill the status line's
    room exactly at the shortest selector id; with a longer id and pin name the line elides the
    note, and the history and the CIW hold it whole, as for `also` and `caution`. Fences:
    bands PK13 and PK14 of `tests/headless/test_calc_selector_names.tcl` (decision,
    `hcases`; the committed results `tests/headless/data/probe_1724_tran.raw` and
    `probe_1724_op.raw`) and bands PG19 and PG22 of `tests/headless/test_calc_pick.tcl`
    (real clicks and real pointer motion, `dcases`). The path the `absent` sentence names
    needs a simulator and was followed on a bench; no registered row runs it. The
    shared-point note of a stand-in is fenced on the counted arm only.
- **R208d** **An unqualified signal names no analysis, and the Calculator refuses it.** The
  user, 2026-10-12: *"in Cadence ADE, there is no such thing as v(signal_name). It always has to
  be VT, VF, etc. VT is a waveform. value(VT("blahblah") time_point) is a number that ADE-L can
  display in output pane. For a waveform, it just says "wave". So, to keep it simple, we'll
  worry about the waveform viewer later. For now, in ASE-L, v(something) will be
  meaningless."* — and, correcting a first scope that kept the Calculator window out of it:
  *"I said waveform viewer ok. How would it be ok for Calculator?"*
  - **What is refused.** A text the Calculator evaluates that reads `v(...)`, `i(...)` (any
    case, quoted or not) or a bare node name with no analysis of its own. The sentence names
    the first such read **as typed** and offers the qualified spellings for the analyses the
    result really holds (from its file's own `Plotname:` records), in the selectors' order:
    *"Cannot evaluate: v(out) names no analysis; write vt(out), vf(out) or vdc(out)"*; for a
    current, *"…write idc(V1) or is(V1)"*; all four when the analyses cannot be read.
  - **Where.** R609's evaluator when its analysis argument is empty (ASE-L Outputs
    expressions); and in the Calculator window **Eval** (plain RPN and a measurement call),
    **Plot** (*"Cannot plot: …"*) and a **measurement's click** in the function browser,
    which refuses before its dialog opens (*"Cannot measure: …"*). Each refusal goes
    through `calc::status` (CIW tee); the buffer keeps what was typed and the stack is not
    pushed. The stack gestures move text and evaluate nothing, so they are not doors. The
    **voltage selectors already insert qualified tokens** (R208c), and since R208e so do
    the current selectors (`it(<src>)` and its three siblings).
  - **What is not refused:** qualified tokens; the sweep scale (`time`, `frequency`); a device
    parameter `@m1[gm]` (no Calculator spelling exists — Cadence writes `OP("inst" "param")`;
    declared, read as before); a wrapped raw name other than `v()`/`i()` (`ph(lp)`, which
    exists only in an AC plot); a measurement call's number and enum arguments; and a caller
    of `calc::eval_text` that names the analysis in its third argument.
  - **The waveform viewer's own graph expressions keep plain `v()`**: that is not this door.
    Plot rewrites the buffer's qualified tokens to the raw's own names (`calc::aq_strip`)
    before it hands them to the viewer, so a trace records `v(lp)` for a typed `vf(lp)`.
  - **Declared limit:** a bare name is offered the VOLTAGE spellings — the Calculator cannot
    tell a node from another bare vector (`Transfer_function`, `onoise_total`) without a
    database, so such a vector inside an expression is refused too; a plain ASE-L Outputs
    row naming it alone is a signal row and is unaffected.
  - **2026-10-13 (ase_l.md R-OUT7):** in ASE-L a plain `v(x)`/`i(x)` row is a **save** (the
    Saves tab: no value, analysis-agnostic) and a qualified fetch (`vt(x)`) is a **measure**;
    R208d's migration of the committed benches' bare single-signal rows was put back as
    saves (1284 rows).
  - Code: `calc::uq_first` (the decision, pure), `calc::uq_say` / `calc::uq_offer` (the
    sentence), `calc::uq_qualify` (ASE-L's plain signal rows, ase_l.md R-OUT4), arms
    `unqual`/`unqualplot`/`unqualmeas` of `calc::aq_msg`. Fences: band AT17 of
    `test_calc_analysis_tokens` (counted), ET16 and the restated ET2/ET4 of
    `test_calc_eval_text`, OE16 of `test_ase_outputs_eval`, PG16 of `test_calc_pick`
    (display arm: the real presses).

---

## 6. Pick scope: Off / Family / Wave, and Clip

| `calc::pickscope` | Behaviour |
|---|---|
| `off` | pick from the **schematic** canvas |
| `family` | pick from the schematic, but the result covers **all datasets** of the raw, not the current one |
| `wave` | pick an **existing trace** in the waveform viewer; its `rpn` string is pulled into the buffer verbatim |

- **R301** In `wave` scope, the schematic canvas is not armed at all, and the pick uses the
  viewer's existing trace hit-test (`graph_trace_at` / `find_closest_wave`). Do not add a
  second hit-test.
- **R302** In `wave` scope the inserted text is the trace's stored expression, **including
  any `%<dataset> <rawfile>` suffix**, obtained through `node_token_split()` (L5).
- **R303** `family` scope emits the expression **without** a `%<dataset>` restriction;
  `off` scope emits it **with** the current dataset when `raw->datasets > 1`.
  ⚠ **CORRECTION, MEASURED: `%<dataset>` does not exist on the engine path the Calculator
  evaluates through, so R302/R303 cannot be implemented by appending it.** `xschem raw
  index {v(sq) %0}` answers **−1**, and `xschem raw index v(div)%0` likewise: the suffix
  belongs to `node_token_split()` on the trace / `node=` path (L5) and not to the
  inventory lookup the RPN engine resolves names through. The dataset is instead
  `calc::eval_rpn`'s own **argument**, and the per-dataset reader is `xschem raw values
  <name> <dataset>`. So `off` scope's "with the current dataset" is a property of the
  **evaluation**, not of the inserted text — which is also why the `off`-scope pick that
  ships inserts a bare name. The control that chooses the dataset is the `Family` scope
  (W9/W10), still unbuilt.
  ⚠ Until `family` and `wave` ARE built, a non-`off` scope **refuses to arm** rather than
  silently arming the schematic canvas: the mode strip's own `-command` already says the
  scope is not implemented, and R301 says the canvas is not armed in `wave` scope at all.
  Tk writes a radiobutton's `-variable` **before** firing `-command`, so `calc::pickscope`
  really does move when the user clicks `Wave`, and `calc::pick_decide` asks it.
- **R304** `Clip` on ⇒ evaluation and measurement are restricted to the X range currently
  displayed by the target graph. `Clip` off ⇒ the full X range of the raw.
- **R305** `Clip` affects **evaluation only**. It never rewrites the buffer text. Two
  evaluations of the same buffer with `Clip` toggled must produce different numbers and an
  identical buffer.
- **R306** Arming a pick must be cancellable with `Escape`, leaving the buffer untouched
  and `calc::selmode` empty.
- **R307** A pick is a **modal gesture**. Register it with the command-mode contract, and
  do not let a pick survive a window close.
  ⚠ **CORRECTION: the "open_pdk modal-gesture exclusion" is the wrong mechanism and this
  rule used to name it.** That exclusion is `op_annot::_assert_idle`, which reads C's
  `ui_state` against masks **25600** (a pending symbol/text placement) and **256** (a
  pending paste) to stop a netlist walk tearing either down (issue 0263). A pick is a
  **pure-Tcl canvas seize** and sets neither bit, so registration buys no coverage there —
  and needs none: the pick creates no placement and no paste, which is the only thing that
  exclusion protects against.
  What the pick *does* register with is **`cmdmode`** (`src/cmdmode.tcl`, issue 0201):
  `cmdmode::register calc_pick calc::pick_suspend calc::pick_resume calc::pick_held`, at
  source time, guarded on `info commands ::cmdmode::register`. That is the contract a
  **descend mid-pick** needs — suspend releases the canvas and keeps the record, resume
  re-latches on the canvas actually landed on (ruling D2), and suspended still counts as
  running (issue 1308).
  ⚠ **The name a resume is handed is a window CONTEXT, not always a widget** (issue 1724,
  2026-11-19). `cmdmode::resume_all` and `cmdmode::rehome` hand `calc::pick_resume` the
  context a descend or a return landed on, and with the tabbed interface a schematic in a
  tab other than the first has a name no widget has. `calc::pick_resume` therefore
  resolves it to the canvas that shows it first (`calc::pick_canvas {{ctx {}}}`, which
  takes the context as an optional argument and reads the current one without it); a
  name that resolves to nothing still falls back to the canvas the pick was on.
  **Measured before it**, with the profile's real return (`cadence::return_one_level`,
  Ctrl-E) from a block's own window to a parent in the second tab: the pick stayed armed
  on the window the user had just left, and a click on the parent's sheet was no pick at
  all. `rdw::pick_resume` and `rdw::pick_start` do the same through `rdw::_pick_canvas`,
  so the Results Display Window's keys 1 to 3 with nothing selected arm its mode in such
  a tab, where they did nothing and said nothing (the tab half of issue 1387). Fences: a
  row of band PK15 (stand-ins for `calc::has_win` and `xschem windows`) and row XP8 of
  `tests/headless/test_rdw_keys_1245.tcl` (a real second tab). Declared: the Calculator's
  half has no display row with real tabs; it was driven once by a scratch probe.
  ⚠ **The fourth argument is what the pick HOLDS** (issue 1724, 2026-11-19).
  `calc::pick_held` answers, from the record alone and with no Tk, one group `canvas
  sequence script predecessor` for each seized slot: the script the pick bound
  (`pick(own)`, written by `calc::_pick_seize` and kept up to date by `calc::pick_done`
  for the release slot) and the script the slot held before. It is empty with no pick
  armed and while one is suspended. `clone_canvas_bindings` (`src/xschem.tcl`) copies the
  main canvas's bindings onto every new canvas and asks `cmdmode::pristine` for each
  script first, which steps down through these lists. So a window made while a pick is
  armed by a door that does not suspend the modes (`xschem new_schematic create_window`,
  which the Cadence-style profile's Ctrl-N runs) carries the editor's bindings and none of
  the pick's, and clicks there select, during the pick and after it. **Measured before
  it**: the new canvas carried the pick's press, release and held-motion scripts, no click
  there selected, and the pick's end handed back only the canvas the pick was on.
  `rdw::pick_held` does the same for the Results Display Window's mode. The sequences are
  declared as the seize spells them (`<ButtonPress-1>`); `clone_canvas_bindings` hands
  `cmdmode::pristine` Tk's own spelling of both sides. Fences: band PK15 of
  `tests/headless/test_calc_selector_names.tcl` (the list's shape, on the counted arm) and
  band PG25 of `tests/headless/test_calc_pick.tcl` (a real new window while a pick is
  armed); rows K21, XP5 and XP6 for the Results Display Window's.
  ⚠ **"Do not survive a window close" needs TWO doors, because `calc::close` is only the
  `WM_DELETE_WINDOW` handler.** `destroy .calc` cannot remove the pick's bindings: they
  live on the design window's `.drw`, which is not a descendant of `.calc`. So `calc::build`
  also binds `<Destroy>` — with a `%W` guard, because `<Destroy>` fires once for every
  descendant. Issue 1305 measured the shape this prevents in the RDW: a permanently seized
  canvas, unrecoverable inside the session, in which every click dumps into a dead mode and
  nothing can be selected again.
  ⚠ And the **design** window closing is a third exit with no hook available at all — there
  is no `<Destroy>` on `.drw` that survives its own teardown order and no C hook for "a
  schematic window closed". `calc::pick_pump` answers it by checking `winfo exists` on the
  seized canvas every 80 ms, which it is already running to keep the prompt up against C's
  `update_statusbar()` blanking `.statusbar.10`.
  ⚠ **ONE CLICK MODE ON THE CANVAS AT A TIME, with ASE-L's Select On Design** (issue 1724,
  2026-11-19). Select On Design (Outputs > To Be Saved or To Be Plotted > Select On
  Design, From Design…, Results > Direct Plot) seizes the same canvas slots, and each of
  the two keeps ONE set of predecessors. Stacked and ended out of order they left the
  canvas on a dead script: a schematic window that took no left click, with nothing
  saying why (**measured**, issue 0202 has the sequences; the Calculator's own `absent`
  sentence used to send an armed user into that stack). So:
  - `calc::pick_arm`, once it has decided to arm and before it raises the design window,
    ends a live Select On Design the way its own ESC ends it (`calc::pick_end_sod`, through
    `ase::ui::sod_end`, under `catch`): the outputs it queued stay queued, its ellipses go,
    a Direct Plot plots what it had queued. A selector that refuses to arm leaves that
    mode up;
  - `ase::ui::select_on_design` ends a live pick of this window as its first act
    (`calc::pick_end cancel`: *"selector it: pick cancelled"*).

  The Results Display Window's own pick mode (`rdw::pick_start`) is NOT ended by either:
  it nests, by its own rulings (ESC is its only exit, keys 1 to 4 are always live).
  **Measured**: ended last-entered first, every such stack leaves the canvas free; ended
  out of order, three of four leave it seized and the fourth leaves a Calculator pick
  recorded as armed with no binding (issue 0202). Each of those states can be left from
  inside the session: a canvas left on the Calculator's dead scripts is freed by arming
  any selector and pressing ESC, and one left on the Results Display Window's by that
  window's key and ESC, since `rdw::_pick_seize` no longer keeps its own scripts as the
  predecessors (`rdw::pick_own_script`; issue 0202 has the sequences measured again).
  That is how it stood after the third repair of issue 1724. **Since its closing pass
  and its last build no door of the product that was found reaches any of those four
  states**: see below (that mode on top of the mode that is ended, the Calculator's own
  doors, and the pick on top of that mode when it is ended first).
  ⚠ **WHEN THAT MODE SITS ON TOP OF THE MODE THAT IS ENDED, IT TAKES THE CANVAS AGAIN**
  (issue 1724, the fourth repair). The two doors above end the mode UNDERNEATH the
  Results window's mode, and the ended mode's release writes the editor's scripts over
  that mode's live ones. So `calc::pick_end_sod` runs `catch {rdw::pick_reseat}` after
  `ase::ui::sod_end`, and `ase::ui::select_on_design` after each mode it ends.
  `rdw::pick_reseat` seizes again only when its mode is recorded up, is not paused, its
  canvas is a live widget and the press slot holds neither one of its own scripts nor
  the script of another mode that is up (`rdw::_pick_overlaid`, which asks
  `cmdmode::pristine`); otherwise it does nothing. The Results window's mode stays up,
  the new mode stacks on it, and one ESC for each unwinds them. **Measured before it**,
  with real events: Select On Design, key 1 with nothing selected, then a selector (and
  the mirror, and Select On Design entered twice) left the Results window's mode recorded
  as up with nothing bound. The last test of the proc was found by a fourth order:
  the Results window's key FIRST, then Select On Design twice, ended with Select On
  Design's dead scripts on the canvas when the proc seized over a mode that was up.
  Fences: band PG27 of `tests/headless/test_calc_pick.tcl` (the three orders and that
  control) and row XP7 of `tests/headless/test_rdw_keys_1245.tcl`.
  ⚠ **THE CALCULATOR'S OWN DOORS ASK TOO** (issue 1724, the closing pass after the fourth
  repair; until then this was declared, measured and not built). Every end of a pick
  goes through `calc::pick_end`: the armed selector pressed again (`disarm`), another
  selector pressed (`switch`), the Calculator window closed or destroyed (`close`),
  Select On Design entered (`cancel`). Directly after its release that proc runs `if {$r}
  { catch {rdw::pick_reseat} }`: when a pick was really released, the Results window's
  mode is asked to take the canvas again. **Measured before it**, with a selector armed
  and the Results window's key pressed on top of it: pressing another selector, the same
  one again, or closing the Calculator window left that mode recorded as up with nothing
  bound, its sentence on the status bar, clicks selecting, its key arming nothing; and
  after the armed selector had been pressed again, no further selector press or key
  press freed it. **Measured after it**, the same orders, real presses and real ESC, one
  process each: that mode holds the canvas, one ESC ends it, and the canvas is the
  editor's. With the line taken out in memory the three rows below go red.
  ⚠ **A consequence, declared: the keyboard goes to the schematic.** Taking the canvas
  again takes the keyboard too (`rdw::_pick_seize` forces the focus onto the canvas,
  where that mode's ESC is bound). **Measured**: with the buffer focused, the armed
  selector pressed again under that mode moves the focus from `.calc.buf` to the design
  canvas. Keys typed next go to the schematic until the buffer is clicked. Whether the
  keyboard should stay in the Calculator there is the user's to rule on.
  ⚠ **Not fenced:** the `if {$r}` condition. With the call made every time the suites
  still pass, because `rdw::pick_reseat`'s own tests absorb it.
  ⚠ **Observed, older than this work, not judged:** a selector the loaded result cannot
  serve (`vf` on a result with no ac analysis), pressed while another is armed, ends the
  armed pick, refuses to arm and stays lit in the grid with no pick running; the canvas
  is free. That is `calc::sel_click`'s own rule (Tk's write stands on a refusal).
  Fences: three rows of band PG27 of `tests/headless/test_calc_pick.tcl` (a selector,
  the key, another selector; the same selector again; the Calculator window closed by
  the script its close button runs).
  ⚠ **THE OTHER WAY ROUND, THE PICK TAKES THE CANVAS AGAIN** (issue 1724, its last build;
  until then this was the one order left, with three recoveries documented for it). With
  a selector armed OVER the Results window's mode, that mode can be ended first: Escape
  pressed in the Results window runs `rdw::pick_end` while the canvas's own Escape is
  the pick's. Its release writes the editor's scripts over the pick's live ones.
  **Measured before it**: the pick stayed armed in the grid with nothing bound, its
  prompt on the design window, through four ESC on the canvas; pressing that selector
  again then handed the Results window's dead scripts back to the canvas. Now
  `rdw::pick_end`, once its record is gone and when its release released a mode, runs
  `catch {::calc::pick_reseat}` (and `catch {::ase::ui::sod_reseat}` for Select On
  Design in the same place). `calc::pick_reseat` seizes again through
  `calc::_pick_seize` only when a pick is armed, is not suspended, its canvas is a live
  widget, and the press slot holds neither one of the pick's own scripts
  (`calc::pick_own_script`) nor the script of another mode that is up
  (`calc::pick_overlaid`, which asks `cmdmode::pristine`); in every other state it does
  nothing. The predecessors on record are then the editor's, the selector stays lit,
  the prompt and its one timer stay, and one ESC ends the pick on an unseized canvas. A
  pick whose click has resolved and that is waiting for its release gets its end put
  back on the release slot (`calc::pick_done`), so the release still ends the one-shot
  pick. **Measured after it**, real presses and real ESC, one process an order: the
  key, a selector, that mode ended, one ESC: no mode recorded, the canvas the editor's,
  a click selects.
  ⚠ **The same consequence: the keyboard goes to the schematic.** The seize focuses the
  canvas, as every seize of the pick does. With the keyboard in the Calculator's buffer
  when the Results window's mode is ended, it is on the canvas afterwards; so is it
  after the real Escape in the Results window's text pane (driven with Select On Design
  on top, row E6 of `tests/headless/test_rdw_keys_1245.tcl`). The user's to rule on,
  with the paragraph above.
  ⚠ **Not driven:** the Results window's real Escape key with a pick on top. The rows end
  that mode by `rdw::pick_end`, the command the key runs.
  Fences: rows of band PG27 (the mode ended first under a pick; the same with a
  resolved click; the same under Select On Design; the end that released no mode asking
  the pick nothing; the states in which `calc::pick_reseat` does nothing, with
  `cmdmode`'s reader taken away among them). Band PG26, which used to drive the stranded
  state through the doors, is one row now, with the Results window's scripts written
  onto the canvas by hand.
  ⚠ **ONE SENTENCE ON THE DESIGN WINDOW'S SLOT WHILE TWO MODES ARE STACKED** (issue 1724,
  its last build). `calc::pick_pump` re-asserts the pick's prompt every 80 ms, and the
  Results window's mode keeps its own sentence on the same slot with a timer of its
  own. **Measured before**: with the two stacked, in either order, the slot showed the
  two sentences in turn, changing many times a second. Now `calc::pick_pump` writes
  only while `calc::pick_covered` answers 0: no other mode that is up holds the press
  slot of the pick's canvas over it. The pump keeps running, and keeps watching for
  the design window going away, so the prompt is back within one tick of the mode on
  top ending. `rdw::_hint_sync` and `ase::ui::sod_prompt_pump` have the same guard.
  Where the question cannot be asked (a canvas that is no widget, no `cmdmode`), and
  for the editor's script or a script no mode declares in the slot, the pump writes as
  before. **Measured after**: one sentence, the top mode's; after one ESC the lower
  mode's alone. A selector armed over the Results window's mode shows a blank for an
  instant before its prompt, as a selector armed alone does. Fence: band PG28 (the four
  stacks of two that mode makes with Select On Design and with `vt`; the slot sampled
  with no event sent, then both writers run once by hand, because the sampling alone
  did not always catch a missing guard). Declared: the tooltip the Results window's
  mode arms on the slot keeps that mode's sentence while it is underneath.
  ⚠ **Across a descend a stack keeps its order** (`cmdmode::release_order`, issue 0202):
  the top is released first and put back last, so a pick with the Results window's mode
  on top comes up where the descend lands as it was, and both canvases end free. Fence:
  a row of band PG27 (a selector, the key, a descend in the same window, ESC, ESC, a
  click that selects), which goes red with the release order of before the fourth
  repair put back.
  ⚠ **THE SEIZE HOLDS FIVE SLOTS: the press, the release, Escape, the held motion and the
  double click** (`calc::_pick_seize`, handed back by `calc::pick_release`). Tk gives the
  second press of a double click to the most specific binding, and the editor binds the
  double click on every design canvas (`set_bindings`). **Measured before the fifth slot**
  with real events: with a pick armed and a miss, the second press reached the editor,
  which opened its property dialog and selected the object (stock bindings) or ran
  connected-select (Cadence-style profile), against "a pick must not change the selection"
  (issue 0204). Now both presses of a double click are the pick's: a miss is answered
  twice and nothing reaches the editor. The slot's predecessor is the editor's own script
  and is handed back verbatim; a seize that finds no record for it falls back to that
  script (`calc::pick_dbl_editor`), not to nothing, which would take the editor's double
  click away from that window. The RDW's seize holds the slot too and SWALLOWS the second
  press (`rdw::_pick_seize`): the first press has already dumped the device, and its
  layout events overwrite the un-snapped mouse pair (issue 1659), so a second dump was
  measured to be resolved at a point nobody clicked.
  ⚠ **THE PRESS HANDS ITS OWN POSITION TO THE ENGINE BEFORE THE CLICK IS RESOLVED** (issue
  1724, 2026-11-19). The click reads the engine's un-snapped pointer pair (R203), and the
  engine writes that pair for every event it is handed. The editor binds `<Configure>` on
  every design canvas, and that event carries the canvas's position inside its window,
  not a pointer position; one of those between the last pointer motion and the press, and
  the click was resolved at a point nobody clicked. **Measured** with a real motion onto
  an object, the canvas's own `<Configure>` generated with its real geometry, then a press
  with no motion: a voltage selector on a wire answered *"nothing under the click"* and
  stayed armed, a current selector on a pin answered *"nothing there"*, and the Results
  Display Window's mode answered *"no device under the click"*. So the script bound on the
  press, and on the double click, is `xschem callback %W 6 %x %y 0 0 0 %s; calc::pick_click;
  break`: the press's own pixel goes to the engine as a pointer motion first.
  `rdw::_pick_seize` binds the same in front of `rdw::pick_click` on its press; its
  double-click slot stays `break`. `calc::pick_click` and `rdw::pick_click` keep their
  signatures and their scripted default (no coordinates: the engine's pair). Fences: band
  PG24 of `tests/headless/test_calc_pick.tcl` (a pin, both presses of a double click, a
  wire) and rows XP0 to XP2 of `tests/headless/test_rdw_keys_1245.tcl`; the scripts' text
  on the counted arm in band PK15 and row K19.
  ⚠ **Declared limit: the second press AFTER a pick that resolved.** That pick is one-shot
  and ended on the first release (R208b), so by the second press the canvas is the
  editor's again: in the stock bindings the property dialog of the wire or device under
  the cursor opens and the object is selected; under the Cadence-style profile
  connected-select runs there. Curing it needs a time window after the mode has ended,
  which is a trade-off for the user and is not built.
  Fences: bands PG20 (the two modes ending each other), PG21 and PG23 (the double click
  and the latched predecessor) of `tests/headless/test_calc_pick.tcl`, band PK14 and row
  PK10 of `tests/headless/test_calc_selector_names.tcl`; band PG26 (the Results Display
  Window's scripts on a canvas no mode holds, written there by hand, and the recovery by
  that window's key and ESC; since the last build of issue 1724 the mode ended first
  under a pick is rows of band PG27); for the RDW, rows B0d, V3b,
  XP3 and XP4 of `tests/headless/test_rdw_keys_1245.tcl` and row K20 of
  `tests/headless/test_rdw_window_1245.tcl` (`tests/run_regression.tcl` says whether those
  two suites are in a gate list).

---

## 7. The function catalogue

### 7.1 Categories (`.calc.fn.cat` values)

`Special Functions` (default) · `Arithmetic` · `Trigonometric` · `Exponential` ·
`Complex` · `Sequence` · `Constants` · `All`

Everything in §3.2 is exposed through the non-Special categories, one entry per token,
inserting the token verbatim.

**Ruled by the crew, 2026-08-15 (phase 1d), building the catalogue:**

- **The category string in the table is the combobox value, verbatim.** The special rows
  were authored as `Special`, which is not one of the eight above, so the *default*
  category would have rendered an empty list. Fixed in the data (`recon/catalogue_defects.md`
  D1); a filter that trims or prefix-matches a category name is a filter that will one day
  match two.
- **`All` is synthetic.** No row carries it; it means every row of every category.
  `calc::fn_entries` is the one place that knows.
- **Entries render alphabetically** (`lsort -dictionary`, i.e. case-insensitively), not in
  table order. The table's order is §7.2's — grouped by kin, which is the right order to
  *read the spec* in and the wrong one to *look a name up* in, and looking a name up is the
  whole job of a 56-entry browser. The reference tool sorts the same way
  (`ref/viva_xl_calculator.png`: `aaSP`, `abs_jitter`, `analog2Digital`, `average`, … down
  the first column, with `dBm` between `d2a` and `delay`).
- **The row schema is six fields** — `{name category route returns insert help}` — and it is
  the single source R413 demands, for the list contents, for the greyed entries, and for the
  hover help. `returns` was added because without it `integ` (scalar, the area) and `iinteg`
  (wave, the running integral) were byte-identical rows (D3).

### 7.2 Special Functions — the catalogue

The reference tool shows these 54 with more off-screen. Column `Route` says how it is
built: **P** = already a primitive in §3.2, **C** = composed of primitives by the
Calculator, **T** = a Tcl measurement proc over evaluated samples, **N** = needs a new C
opcode, **✘** = out of scope v1.

| Function | Returns | Meaning | Route |
|---|---|---|---|
| `average` | scalar | mean over X range | P (`avg()`) |
| `rms` | scalar | root-mean-square | C (`dup() * avg() sqrt()`) |
| `stddev` | scalar | standard deviation | T |
| `integ` | scalar | area under curve | P |
| `iinteg` | wave | running integral | P (`integ()` as a wave read) |
| `deriv` | wave | slope | P |
| `clip` | wave | restrict X range | T (window arg, not an opcode) |
| `flip` | wave | mirror along X | T |
| `lshift` | wave | shift along X | **T** (was "C (`del()` with negative arg) or T"; that recipe is now a *rejected* expression — issue 0325, see below) |
| `sample` | wave | values at chosen X | T |
| `root` | scalar | X where curve = 0 | T (`cross` at level 0) |
| `cross` | scalar/list | X at Nth threshold crossing (`nth` reads from either end — §7.2aa); `nth = 0` answers a **plain list** of crossing times, R419 | T — **the primitive most timing verbs use** |
| `intersect` | scalar/wave | where two curves meet | T |
| `compare` | bool | curves agree within tol | T |
| `dBm` | wave | power in dBm | C |
| `peak` | wave | peak locations/values | T |
| `histo` | wave | histogram | T |
| `riseTime` | scalar/wave | low%→high% transition time (one per edge for `nth` 0) | T (on `cross`) |
| `slewRate` | scalar/wave | dV/dt of a transition (one per transition for `nth` 0) | T (on `cross`) |
| `delay` | scalar | edge-to-edge between two signals | T (on `cross`) |
| `settlingTime` | scalar | time to stay inside a band | T (on `cross`) |
| `overshoot` | scalar | % past final value | T, **own engine door — NOT on `cross`** (an extremum is not a crossing; see R418c) |
| `value` | scalar | the wave's value at an X point, interpolated (R422) | T, **own engine door** — refuses an X outside the sweep |
| `valueWhen` | scalar | the wave's value at the Nth crossing of a trigger wave (R425) | T (on `cross`, the wave read through the shared series door) |
| `integBetween` | scalar | area under the wave between two X values, the wave interpolated at both (R424) | T (the shared series door) |
| `ymax` / `ymin` | scalar | largest / smallest Y of the wave, over all of it or between two X values (R426) | T (the shared series door) |
| `xmax` / `xmin` | scalar | the X where the wave is largest / smallest (R426) | T (the shared series door) |
| `strobe` | wave | the wave's value at the same phase of every period: N samples from a first X, one period apart (R428) | T (the shared series door) |
| `strobe_pp` / `strobe_mean` | scalar | the spread (largest minus smallest) and the mean of those samples (R428) | T (the shared series door) |
| `winavg` | wave | the wave's average over each of N windows in a row, the wave interpolated at every window's ends (R429) | T (the shared series door) |
| `around` | wave | the wave close around one X point, such as a clock edge, against the distance from it (R430) | T (the shared series door) |
| `dutyCycle` | scalar/wave | high fraction of a period — one value per cycle (§7.2ab) | T (on `cross`) |
| `frequency` / `freq` | scalar/wave | frequency from crossings (one per period for `cycle` 0) | T (on `cross`) |
| `period_jitter` / `freq_jitter` | scalar | period/frequency spread | T |
| `eyeDiagram` | wave | fold over a bit period | T |
| `bandwidth` | scalar | X where response drops N dB | T |
| `gainBwProd` | scalar | gain × bandwidth | T |
| `gainMargin` / `phaseMargin` | scalar | loop stability margins | T |
| `groupDelay` | wave | −dφ/dω | C — **`cph() deriv() -360 /`** (was "`cph() deriv()`, negated" — see below) |
| `phaseDegUnwrapped` | wave | unwrapped phase in degrees (ADE's verb) | C — **`dup() -180 == 360 * + cph()`** on a `ph()` column; infix `phaseDegUnwrapped(vf(out))`; see below |
| `dft` | wave | discrete Fourier transform | **N** |
| `psd` | wave | power spectral density | **N** |
| `spectrum` / `spectralPower` | wave/scalar | spectrum, power in it | N (on `dft`) |
| `harmonic` / `harmonicFreq` | scalar | Nth harmonic and its frequency | T (on `dft`) |
| `fourEval` | wave | evaluate a Fourier series | T |
| `rmsNoise` | scalar | integrated noise over band | C (`dup() * integ() sqrt()`) |
| `phaseNoise` | wave | noise as phase | T |
| `convolve` | wave | convolution | N |
| `dnl` | wave | differential nonlinearity | T |
| `compression` / `compressionVRI` | scalar | 1 dB compression point | T |
| `ipn` / `ipnVRI` | scalar | intercept point | T |
| `thd` | scalar | total harmonic distortion | T (on `dft`) |
| `dftbb` / `psdbb` | wave | baseband (I/Q) variants | ✘ |
| `evmQAM` / `evmQpsk` | scalar | error vector magnitude | ✘ |
| `pzbode` / `pzfilter` | wave | pole/zero handling | ✘ (ngspice `pz` output not modelled) |
| `getAsciiWave` | wave | load a curve from a text file | T (via `xschem raw table_read`) |

**Implementation order is exactly: P, then C, then T-on-`cross`, then the rest.** `cross`
alone unlocks `riseTime` `slewRate` `delay` `dutyCycle` `frequency` and `settlingTime` —
most of the timing verbs a designer reaches for, from one well-tested primitive.
⚠ **`overshoot` was in that list and does NOT belong in it**, which the implementation
measured: an extremum is not a crossing, the RPN engine's `max()`/`min()` are two-operand
elementwise clamps, no running min/max opcode exists and `xschem raw` has no min/max
accessor — so it owns its own engine door. R418c.

### 7.2aa `cross` argument semantics, and why a negative selector is NOT the `del()` case

`cross(<wave> <level> <nth> <edge>)` returns the **X** value where the expression crosses
`level`. `edge` is `rising`, `falling` or `either`. **Supplied by the user 2026-10-01**, who
uses the reference tool professionally; this is behaviour to match, not a design choice of ours.

- **R414** `nth` is an **ordinal selector over the crossings in the chosen direction**, and it
  reads from **both ends**: positive counts forward from the start of the X range (`1` = first),
  **negative counts back from the end (`-1` = last, `-2` = second-to-last)**, and `0` means
  *every* crossing. Zero is not a special case bolted on — once both signs are ordinals from
  opposite ends, `0` is the only integer left over, which is why it carries "all".
- **R414a** The count is **within the selected direction**, never overall: `-1` with `rising`
  is the last *rising* crossing even if a falling one came after it. This follows from positive
  `nth` and must not be re-decided per sign.
- **R414b** Out of range is **no value, on both ends and symmetrically** — `-5` and `+5` over
  three crossings both yield "no crossing", reported the way §7.3's T route reports an absent
  measurement. It is not an error and not zero. Every verb layered on `cross` propagates it.
- **R414c ⚠ A negative `nth` cannot be answered by the forward scan a positive one uses.**
  To know which crossing was *last* you must reach the end of the X range, so the obvious
  implementation — walk forward counting until the count matches — serves only half the API and
  silently walks the whole sweep for the other half. Scan **from `last` down towards `first`**
  when `nth` is negative. Both signs then early-exit, from opposite ends; neither traverses a
  million-point transient to answer about an edge near the end of it.
- **R414d** The X value is **interpolated between the two straddling samples**, never snapped to
  a sample. `graph_marker_sample()` and `graph_marker_anchor_at()` in `src/draw.c` already resolve
  an interpolated position between samples for the markers — same arithmetic, different consumer,
  and `graph_marker_anchor_at`'s own comment records that snapping to the sample was the
  pre-issue-0193 behaviour. Do not reintroduce it here.
- **R414e** `cross` has **no hysteresis**, matching the reference tool: a noisy signal recrosses
  a level many times and every recrossing counts. The seven verbs built on it inherit that, so it
  is a documentation duty in their help text (compare landmine L6) and not a defect to fix.

⚠ **This does NOT contradict the `del()` ruling at §3.2, and the difference is the whole point.**
Issue 0325 made `del()` **reject** a negative argument; `cross` must **accept** one. The rule
behind both is not "negatives are refused" — it is that `del()`'s argument is a **magnitude**, a
distance along X, for which "negative" names a *different operation* (a left shift, routed to `T`
as `lshift`) rather than an extreme of the same one; whereas `cross`'s `nth` is an **ordinal**,
and an ordered set has two ends. A later reader tempted to make the two "consistent" would break
`-1`, which is among the most-used forms there is, because settling time, the final edge of a
burst and the last crossing before steady state are all naturally expressed from the end. Getting
it the other way costs two passes: ask for `0`, count the list, then re-measure by index.

### 7.2ab The timing verbs on `cross` — `riseTime`, `delay`, `dutyCycle`

PLAN row 7.3. **Both rulings below came from the user**, 2026-10-02, asked one at a time; both
*simplified* the implementation. Build notes and the driver's own decisions are in
`doc/claude/calculator_batch/TIMING_CONTRACT.md`.

- **R415** `riseTime`'s reference levels are **SUPPLIED, never derived**. There is no
  waveform-derived default — no min/max search, no first/last-sample rule, no settled-value
  estimator — and the thresholds are percentages **of that supplied swing**. **Omitting the swing is
  a REFUSAL**, which is R414b's disposition split applied here: a malformed request is refused, a
  well-formed one with no answer reports absent. ⚠ This removed what would have been the verb's most
  delicate part, picking 100% off a ringing edge, and the engine could not have helped anyway:
  `min()`/`max()` are two-argument clamps and `avg()` is a running mean, so a percent-of-own-swing
  verb would have had to evaluate into its own column and scan in Tcl.
- **R416** `dutyCycle` returns a **WAVE, one value per cycle** — not the first period, not the mean.
  Its default therefore depends on a destination that can hold a wave whose X axis is not the loaded
  sweep; **see R419–R421 and `doc/claude/calculator_batch/DESTINATION_CONTRACT.md`**. v1 shipped the
  proc complete (the full per-cycle series, and a named cycle giving a scalar end to end) with the
  **UI surface deferred behind the same sentence `cross` uses for `nth = 0`**.
  ⚠ **This ruling was first written with a false clause and a wrong count, and both are corrected
  here rather than quietly dropped.** It said the default *"depends on the waveform destination that
  R414's `nth = 0` is already waiting on"* and that *"three verbs behind one missing piece"* made that
  destination the critical path. R419 refutes the first — `nth = 0` is a **list** and never wanted a
  waveform — and the count is wrong twice over: there are **two** destinations, with **three** verbs
  behind the waveform one (`dutyCycle`'s default, **`delay` with `nth = 0` on either side**, and
  `frequency`) and **one** behind the list one. The verb originally dropped was `delay`; the real set
  was established by enumerating every `listdefer` call site mechanically, which is the only method
  that has been right about this number.
  ⚠ **§7.2's table row for `dutyCycle` said `scalar` and was FALSE from the moment R416 was
  written**, three sections below it in this same file; corrected to `scalar/wave` by the 7.3
  implementation, which is also the spelling `calc::catalogue` carries, because `returns` has a
  closed vocabulary fenced by row S24 of `tests/headless/test_calc_skeleton.tcl` — now
  `scalar` / `wave` / `bool` / `scalar/wave` / **`scalar/list`**, widened by one term for R419.
  ⚠ **`frequency` / `freq` SHIPPED with that destination wired**, so the set this correction
  enumerated is now just `calc::delay`: `calc::dutyCycle_scalar`'s default cycle,
  `calc::riseTime_scalar`'s and `calc::slewRate_scalar`'s `nth` 0 and `calc::frequency_scalar`'s
  default cycle all answer a registered destination, and band WD9 of
  `tests/headless/test_calc_wave_dest.tcl` derives both sides of that partition every run. The two catalogue names
  are **two real procs** that forward every argument, because `calc::arg_surface` resolves a click
  through `info procs ::calc::<name>_scalar` and a name with no proc of its own composes nothing. Its
  `cycle` argument is `dutyCycle`'s word for the same thing and **0 means every period**, which
  dissolves rather than answers the question of which average to take: the mean of the reciprocals and
  the reciprocal of the mean are different numbers, and `period_jitter` / `freq_jitter` are catalogued
  separately for the spread. Its `edge` offers **{rising falling} only** — a period runs between two
  crossings of the same edge, so `either` would answer alternating half-periods — which is a
  deliberate divergence from `cross`'s own three-member list.
  ⚠ **`riseTime` carries `scalar/wave` as of stage J unit J2**, and this sentence used to say it stayed
  `scalar`: `nth` 0 names one rise time per rising edge, which is a wave with its own X axis, exactly
  R416's shape read across to a transition, while a named occurrence is still one number.  The term was
  already in the vocabulary above, so nothing widened.  `delay` stays `scalar` — it answers one number,
  R417's negative one included — and its own `nth` 0 **defers**, which is a disposition and not a
  `returns` value.
- **R417** (driver, from the ADE-L floor) `delay` takes a full edge specification **per side** —
  level, direction and occurrence each — and **returns a negative answer** when the second edge
  precedes the first, rather than refusing. ADE-L permits it, so refusing would be a restriction
  ADE-L does not have.
- **R418** (driver, from shipped text) `dutyCycle` reports a **fraction**, never a percent, because
  the shipped catalogue help already promises *"Fraction of a period the signal spends high"*.
  Returning `30` against that sentence would make user-visible prose false.
- **R418b** (**superseded by the user, 2026-10-07; their ruling and the driver's retracted
  reasoning are both below**) `settlingTime` takes **four required fields** — an **initial** value, a
  **final** value, a tolerance **as a percent of the step**, and a **start reference** — and the answer
  is the LAST crossing of either band edge, which must be an **entry**, minus that reference. The band
  is `final ± (tol/100)·|final − initial|`.
  Each of the initial and final references is **either a number or a time on the waveform**, chosen by
  its own `enum` field; a `time` reference reads the y there by **interpolation**
  (`calc::y_at` → `calc::series_of` → `calc::sample_at`), because nearest-sample snapping is 4 % out
  on the committed fixture's own ramp — three orders above any tolerance anyone would type.
  ⚠ **The user's words**: *"For final value, there should be an option to specify the time value at
  which the y-value of the waveform is used as final value. Tolerance is not clear if that means % or
  absolute, etc. It should always be % percent."* Asked **percent of what**, they chose the **step**
  over the final value, because the final-value reading collapses to no band when the final value is
  zero — which is every differential output settling to 0 V — and accepted the extra field it needs.
  ⚠ **What this rule used to say, and why it was wrong.** *"The tolerance is absolute rather than a
  percentage because 'percent' has two live readings, of the final value and of the step, and the
  second needs a fourth number."* That reasoning identified the real ambiguity and then resolved it by
  avoiding the question instead of asking it; the user is the authority on what the field means and
  answered in one line. The field is now labelled **`Tolerance %`**, which is the other half of their
  complaint — it was the only `real` field of its kind in the whole table carrying no unit in its
  label, against four that carry `%`, two that carry `(dB)` and one that carries `deg`.
  ⚠ **AND THE DISAGREEMENT THIS RULE PREDICTED IS NOW REAL, so it is filed rather than left to be
  discovered**: `ase::meas_templates`' `ts` template in `src/ase.tcl` still computes
  `vlo = final − tol` / `vhi = final + tol`, i.e. an **absolute** band, and this rule's own warning was
  that *"two settling times in one tree disagreeing about that would read as a bug."* It still is.
  Issue **1658** carries it with the evidence; whether ASE-L's deck-level template follows the
  Calculator is a second question about a surface the user did not mention, and it is theirs.
  ⚠ Nothing is inferred from the trace **unless the user asks for it by choosing `time`**: inferring
  the final value *silently* is the settled-value estimator R415 removed from `riseTime`, and that
  removal stands — what is new is an explicit control, not an inference.
  ⚠ **The initial value is REQUIRED and defaulting it to the trace's value at `start` was built and
  reverted.** It is physically the right reading and would have spared the user a field, but resolving
  it means **reading the database**, which moves a database read into the request-validation stage —
  and row MT16/H asserts in its own words that *"every REQUEST refusal happens before anything reaches
  the database"*. Rows MT21/B, MT28/E and MT28/F all caught it immediately: a request-stage drive with
  no raw loaded answered *"the expression has no value at the time '0'"* instead of naming the field
  that was wrong. That is a masked refusal, and the measured kind.
  It stays `scalar` and has **no `nth`**: *"and stay"* names the last event by
  definition, so there is no occurrence to select, no list case and no destination.
  A malformed request is **refused** (a blank or non-finite field, a tolerance that is not greater
  than zero — a band of zero width has nothing to stay inside — and **a zero step**, where the initial
  and final values are equal and a percent of the step is likewise no band at all); a well-formed request this sweep has
  no answer for is an **absence** in R414b's sense, with three kinds: the trace crosses neither band
  edge, the last crossing is an exit so the trace ran away, and the settling instant precedes the start
  reference. ⚠ *"Inside the band for the whole sweep"* and *"never reached the band"* are
  **indistinguishable** from a pure delegate and share one kind, whose sentence names both readings
  rather than guessing one; telling them apart needs a sample read and therefore an engine door of the
  verb's own.
- **R418c** (driver, from R415 and T3, 2026-10-04) `overshoot` answers
  `100*(extremum − final)/(final − initial)` and takes **two required references plus a dataset**.
  They are the two **ends of the step** the excursion is a percentage of, so `final − initial` IS
  the denominator and `sign(final − initial)` IS the direction — a rising step looks for a MAXIMUM
  and a falling one for a MINIMUM, and in both cases a wave that passes its final value answers a
  **positive** percent. Hence **no `edge` argument**: an explicit one would be a second and
  contradictory way to say the same thing, and whichever won would make one of the two reference
  fields silently dead. **No `nth`**: there is exactly one extremum per (column, dataset,
  direction), so there is no occurrence to select. It reports a **percent** and not a fraction,
  because the shipped catalogue help already promises *"Percent by which the wave passes its final
  value"* — R418's rule applied in the other direction. A wave that **never passes** its final
  value answers a **negative** percent, never zero and never an absolute value: T3's ruling read
  across, and the one thing a designer wants when a settling spec fails is how far short it fell.
  A malformed request is **refused** (a blank or non-finite reference, and an equal pair — a zero
  step leaves nothing for the excursion to be a percentage of); the single **absence** is a dataset
  in which no sample of the expression is a finite number.
  ⚠ **AND A FOURTH REFUSAL, WHICH IS R607 ARRIVING HERE RATHER THAN A NEW RULING.** This is the one
  verb in the family that divides by a quantity the user supplies outright, so every reference can
  be perfectly finite and the ANSWER still not be: measured, `overshoot v(lp) 0 5e-324` answered
  `ok 1 value Inf`, which R607 forbids and which `calc::fn_sink` caught a layer later as `badvalue`
  — a shrug where a true statement about the request was available, which is word for word what the
  equal-pair refusal exists to prevent, arriving by the one route the `== 0.0` test cannot see.
  **The line is drawn at REPRESENTABILITY and nowhere else**: the step at which the quotient stops
  being a number depends on the excursion this database happens to have and is
  `|100*(extremum − final)| / DBL_MAX`, so the test is the computed answer's own finiteness through
  `calc::eval_finite` and there is no threshold constant anywhere. A **big finite** percent is
  therefore KEPT — `0` to `1e-300` really is passed by `9.99e+301` percent and a one-ULP step at 1.0
  really is undershot by `-3.99e+14` percent — because refusing a legitimately computable number is
  the defect this rule already rules against twice above. Bands MT21/C and MT21/D of
  `tests/headless/test_calc_measure.tcl` assert both sides of that line from a derivation, MT21/D by
  re-deriving the boundary from the double format and from the column's own extremum and requiring
  the verb to flip a decade either side of it, which an invented constant fails.
  ⚠ **The sweep is REQUIRED although the answer never uses it**, which is a disposition and not a
  necessity: this quantity has no X in it and would compute on the operating-point plot. It refuses
  there because an overshoot is a statement about a TRANSITION, because a user clicking four verbs
  of this family on one database must not get three refusals and one number, and because a refusal
  can be relaxed later while a shipped number cannot be withdrawn. Band MT17/L of
  `tests/headless/test_calc_measure.tcl` carries the fact that an answer really was available, so
  the choice is visible.
  ⚠ **The extremum is over the WHOLE requested dataset**, because R304's Clip is unwired: on a
  sweep with several transitions the answer is the worst excursion in the run, and a
  pre-transition glitch above the final value is reported as overshoot. Declared, not guessed at.
- ⚠ **`riseTime`, `delay`, `dutyCycle`, `slewRate`, `frequency` and `settlingTime` are PURE
  DELEGATES on `cross`**, which is a measured decision and not a stylistic
  one. The scan costs **27×** a column read (296 ms against 10.3 ms on 100 000 points), so an
  evaluate-once helper saves ~20 ms of ~300 — and six of ten candidate sharing shapes **redden row
  SR5** of `test_calc_scratch_reuse`, whose trap is a verb reading a named vector it did not create.

### 7.2ac Where a non-scalar answer goes — R419–R421

Decided 2026-10-02. Full reasoning and measurements:
`doc/claude/calculator_batch/DESTINATION_CONTRACT.md` and `CLICK_CONTRACT.md`.

- **R419** (**the user**, asked directly) `cross` with `nth = 0` answers a **plain list of crossing
  times**: *"just a list of crossing times like cadence does."* No Y axis is invented — not the
  threshold level, not the ordinal, not the sample index — and the surface that holds it is a list,
  not a plot. Offered three shapes (a list, dots plotted on the threshold line, crossing-number
  against time), the user chose the plain one and named the reference tool as the reason. ⚠ **This
  REFUTES a claim this spec previously carried as fact** — that the reference tool returns a waveform
  here. That claim originated as an unasked parenthetical in `CROSS_CONTRACT.md` D8, propagated into
  this file and into two source comments, and inflated the dependency that was being used to choose
  what to build next. **An unverified claim about the reference tool must never be written down as a
  fact**, however parenthetical: prose is the one artefact nothing re-runs.
  ⚠ `intersect` has the same shape and is **deliberately not respelled**: it has no proc yet (PLAN
  7.6), and respelling it would drag its user-visible help text, *"Where two curves meet: scalar or
  wave"*. One `rule` debt, raised when `intersect` is built.
- **R420** (**the user**) `dutyCycle`'s X axis is an **argument with a default**, not a fixed choice:
  *"Make it an option to the function. Default can be time the cycle started. Other choices you gave
  can be supported with non default values to this argument."* So the default X is **the time each
  cycle started**, with the cycle number and the cycle midpoint reachable by a non-default value, and
  `frequency` inherits the same argument. ⚠ The driver had framed three legitimate X axes as a
  pick-one; **the parameter should have been proposed rather than the question asked.** When every
  candidate answer is a legitimate thing a user might want to see, the question is not which one — it
  is what the default should be.
- **R421** (**the user**) When a measurement verb is invoked from the catalogue, **the measured number
  replaces the buffer and the expression it came from stays recoverable.** Three parts, none optional:
  the number lands in the buffer as a literal per R404; the expression it was measured from is spelled
  out on the status line, which is what R404's *"comment of provenance"* means concretely; and **one**
  undo restores the expression. ⚠ This fills a hole in R412, which specifies only what **Cancel**
  does — nothing in any ruling said what **OK** does, nor where the verb's operand comes from, and
  since the only precedent (`calc::eval_click` → `calc::rpn_of_buffer`) reads the buffer, the buffer
  was both the question and the answer's destination.

- **R421a** (**the user**, 2026-10-08) **SUPERSEDES R421.** OK **builds the expression**; **Eval**
  evaluates it. The argument dialog's OK composes a call of the verb over the expression that was in
  the buffer when the verb was invoked, and **puts that call text in the buffer** — it measures
  nothing. Pressing **Eval** on a buffer holding such a call evaluates it and **replaces the buffer
  with the value**. The user's words: *"instead of giving me the expression :
  cross(_expr_that_was_in_buffer_when_cross_invoked LEVEL EDGE_NUM) it directly prints the value in
  the buffer"* and *"the cross expression should show up in the Calculator buffer and, if the user
  presses the Eval button, the expression should be evaluated (and expression pushed onto top of
  stack!) and value used to replace buffer expression"*.
  - **R421's reasoning is retracted but kept above**, per house practice, because it was ratified and
    its hole-filling argument about R412 still reads as sound — what it got wrong was the *gesture*,
    not the analysis. A reader meeting R421 alone must not implement it.
  - **R404 is narrowed by this ruling, not repealed.** A scalar still lands in the buffer "as a
    literal number with a comment of provenance in the status area" — but at **Eval**, not at the
    catalogue click. The provenance sentence and the one-step undo are both unchanged and still
    required; only what triggers them moved.
  - **R603's "It does not modify the buffer" is narrowed to NON-measurement expressions.** Eval on a
    plain RPN expression still leaves the buffer alone. ⚠ **Whether a plain RPN Eval should also
    replace the buffer and push is NOT ruled** — the user's instruction was about a composed
    measurement call, and extending it to every expression would change a gesture they did not ask
    about. Open; raise it with the stack's own ruling rather than guessing.
  - ⚠ **The composed form is comma-separated, and that is forced rather than chosen.** The engine's
    lexer splits on `" \t\n"` only and treats parentheses as ordinary name characters, so
    `cross(v(lp) 0.5 1)` lexes as `cross(v(lp)` / `0.5` / `1)` — and the trailing `1)` **passes the
    gate as a number** by the strtod prefix test (as it stood then; since issue 2163 a `1)` is
    refused as no number). Whitespace therefore cannot delimit the arguments,
    because argument 1 is itself a whitespace-separated RPN expression of unknown length. Splitting
    from the right by the verb's arity was built and **rejected**: `delay`, `gainMargin` and
    `phaseMargin` each carry **two** `rpn` operands and no arity count can find the boundary between
    them. A top-level comma can, for every verb, and it is what Cadence shows.
  - ⚠ **The fence is the routing order, NOT the engine's gate.** `calc::eval_click` routes a
    recognised call to the measurement layer **before** `calc::rpn_bad_token` sees it. The gate's
    accept set is the raw file's own inventory — `v(lp)` passes because the literal string `v(lp)`
    *is* a column name, not by any `v(`-rule — so a database carrying a column spelled like a verb
    would flip its refusal to an accept. Measured both ways; do not rely on it.
  - **Declared limit:** `calc::meas_split` consults the catalogue and the syntax, never the loaded
    database. A raw column literally spelled `cross(v(lp), 0.5, 1, rising)` would be taken as a call.
    Checking the inventory there would need a viewer context loan Eval has not taken yet, and
    half-checking it outside the loan would ask the wrong database.

- **R422** (**the user**, 2026-10-12) **`value(wave, x)` — the wave's value at one point of its
  sweep.** The user: *"value(VT("blahblah") time_point) is a number that ADE-L can display in output
  pane. For a waveform, it just says "wave"."* So `value` is the way an ASE-L Outputs row, or the
  Calculator buffer, turns a transient, AC or DC-sweep wave into ONE number:
  `value(vt(out), 1u)`, `value(vf(out), 1k)*2`.
  - **The answer** is linear interpolation between the two samples that bracket `x` on the
    analysis's sweep, and a sample's own value at its own X. The sweep is read by name from the
    sim type (`time`, `frequency`) and, for a DC sweep, as the raw's first column. Dataset 0 unless
    the proc is called with one (the call form has ADE's two arguments, so the dialog asks for the
    X point alone).
  - **Refused, with a sentence:** an X outside the sweep, either side (*"Value: X 2 is outside the
    sweep (0 to 0.01)."*) — never clamped to an end point and never extrapolated, either of which
    would be a plausible wrong number; an X that is not a finite number; an operating point or any
    one-sample analysis (*"Value: that result has no sweep to read an X point on (sim_type op)."*);
    no finite sample at X.
  - **Where it works:** a catalogue entry (Special Functions, route T, returns scalar), so the
    function browser opens its dialog and OK composes `value(<buffer>, <x>)` (R421a); Eval
    evaluates a buffer holding the call; R609/R610 read it in an Outputs row as a call or as an
    infix operand. Its wave argument is a save-list read (`calc::eval_text_signals`).
  - Code: `calc::value_at` (pure: samples in, one answer out) and `calc::value` (the engine door,
    R402's temporary column). Fences: band ET15 of `test_calc_eval_text`; the derived bands of
    `test_calc_measure` (MT11, MT13, MT21, MT28 — the open half: dimensionless on both arms),
    `test_calc_skeleton` (S23/S24/S28) and `test_calc_widgets` (CW14) carry it as a clickable verb.
  - **Amended by issue 1760:** an X within a billionth of the sweep's span of either end is that
    end (`calc::span_snap`). A linearized transient ends an ulp short of its stop time, so
    `value(w, 10m)` was refused as outside a sweep whose end the user had just named. Anything
    farther out is refused as before.

- **R423** (issue 1760, from a designer's hand-off of 2026-11-21) **A NUMBER argument of a
  measurement may hold a measurement.** `value(vt(a1), cross(vt(en), 0.6, 1, falling))` reads a
  node at the instant a comparator trips. Before this the nested call was accepted inside a wave
  argument and refused in a number argument (*"X point must be a finite number"*), so the instant
  had to be read off one row and typed into the next.
  - **What a number argument may hold:** a number, read first and by the same reader as before
    (`calc::num_read`), so every text that was a number is handled as it was; or an expression
    that answers one number and holds at least one measurement call: the call alone, or
    arithmetic over numbers and calls (`cross(...) + 80n`), in R610's language. Nesting goes
    eight calls deep.
  - **What it may not hold:** a signal, the sweep, a running function (one number is not a
    wave), or arithmetic with no measurement in it (`+3u`, `2*1u`). These keep the sentence they
    always had, *"<field> must be a finite number (<text>)."*
  - **Refusals from inside** name the outer verb and the field: *"value: X point: cross takes 4
    arguments."* before any read; *"value: X point: Cross: there is no 1st falling crossing of
    that level in this sweep."* after one. A nested call that answers a waveform or a list is
    refused the same way.
  - **Every door:** the argument dialog's field (R412a's line shows the refusal), a call typed
    in the buffer and evaluated with Eval, an ASE-L Outputs row (R609), and a call that is an
    operand of an expression. The nested call is measured in the same database as the call
    around it, inside that call's own bracket (`calc::nest_resolve` at the head of
    `calc::aq_arg_invoke`). R208d's refusal of a signal with no analysis and ASE-L's save list
    both read the nested calls' signals (`calc::nest_calls`).
  - **Declared limit:** a measurement inside a measurement's WAVE argument is still refused
    (`calc::ix_msg nestarg`).
  - Fence: band EVA of `test_calc_event_verbs_1760`; band PG14E of `test_calc_pick` (the window's
    Eval press); row SR5 of `test_calc_scratch_reuse` (the engine step it uses is inside a bracket).

- **R424** (issue 1760) **`integBetween(wave, from, to)` — the area under the wave between two X
  values, the wave interpolated at both** (ngspice's `INTEG ... FROM TO`). The catalogue had
  `integ` over the whole sweep and nothing with limits, and the gated form
  `integ(w*(time>t0)*(time<t1))` is a different thing: the gate drops samples, so the interval
  that straddles each limit is counted as a triangle from zero. On the hand-off's bench that
  form answered 4.77e-14 C where ngspice's `INTEG` gave 9.38e-14 C. `integ` is unchanged.
  - Refused: a limit that is not a number, `from` not below `to`, a limit outside the sweep (R422's
    rule and its rounding hair), an analysis with no sweep, a sweep that turns back on itself.
  - A DC sweep is read against its first column, as `value` reads it, in either direction.
  - A fourth argument names the dataset; a call may leave it out (R427).

- **R425** (issue 1760) **`valueWhen(wave, trigger, level, edge, nth)` — the wave's value at the
  Nth crossing of a trigger wave** (ngspice's `FIND ... WHEN`). It is `cross` on the trigger and
  `value`'s interpolation on the wave, so it answers the same number as
  `value(wave, cross(trigger, level, nth, edge))`. `cross`'s refusals and its absence come back as
  `cross` built them. `nth` 0 (every crossing) is refused: the value is read at one. The wave
  comes from the buffer and the trigger from the dialog. A sixth argument names the dataset.

- **R426** (issue 1760) **`ymax(wave)`, `ymin(wave)`, `xmax(wave)`, `xmin(wave)` — the largest and
  smallest value of a wave and the X where each occurs** (ngspice's `MAX`/`MIN` and their
  `at=`). Two more arguments give a window, `ymax(wave, from, to)`; either may be left out or
  left empty for that end of the sweep.
  - **The window's own limits count**, with the wave's interpolated value there, beside the
    samples inside. Between two samples the wave is a straight line, so its extremum over a
    window is at a sample or at a limit. ngspice reads the samples only; the two differ when
    the wave is still climbing at a limit that falls between samples.
  - Among equal values the first one met wins. A sample that is not a finite number is passed
    over; a window holding none is an absence.
  - Refused: a limit that is not a number, `from` above `to`, a limit outside the sweep, an
    analysis with no sweep.

- **R427** (issue 1760) **A typed call may leave out a trailing argument only where
  `calc::meas_typed_defaults` names it:** the dataset of `integBetween` and `valueWhen` (0), the
  window of the four extremum verbs (blank). Each one left out takes the value given there. Every other verb keeps its one
  arity, so a short `cross(...)` is still refused (R421a's composed form: *"a short call would
  otherwise reach the verb with a default the user never saw"*). The refusal names the range:
  *"ymax takes 1 to 3 arguments."* A field whose spec default is blank (the two window limits)
  may be left blank in the dialog and written as an empty argument, `ymax(w, , 3m)`.
  - Fence for R424 to R427: bands EVB to EVE of `test_calc_event_verbs_1760`; the derived bands of
    `test_calc_measure` (MT10's fifth class, MT11, MT13, MT21, MT28).

- **R428** (issue 1787, from a designer's hand-off of 2026-11-28) **`strobe(wave, first, period, n)`
  — the wave's value at the same phase of every period.** A chopped or switched circuit repeats
  every clock period, and what is read off it is the settled value late in each phase, period
  after period. The answer is a wave of `n` samples, the k-th read at X `first + k*period` and
  plotted against that X. **`strobe_pp(...)`** and **`strobe_mean(...)`** take the same arguments
  and answer one number, the largest sample minus the smallest and the samples' mean, so an
  ASE-L Outputs row can show how far the settled value still moves and where it sits.
  - **Each sample is `value`'s** (R422): the wave's own sample at its own X, else the straight
    line between the two samples around it. `strobe(w, t0, T, n)` answers what
    `value(w, t0 + k*T)` answers, to the last digit, whichever way the sweep runs. Where the
    file holds one X twice (a step at a breakpoint) both read the file's first sample there.
  - **The first sample's X is the user's, and it is where the wave has settled:** part of the
    way into a phase, clear of both clock edges. A sample taken at a whole number of periods
    lands on an edge and reads the edge; the hand-off lost two rows to that. For a clock that
    switches every 2 us, `100.5u`, not `100u` and not `102u`. It may be a measurement (R423):
    `cross(vt(clk), 0.9, 1, rising) + 1u`.
  - **`n` may be left out, or left blank:** every sample from the first to the end of the sweep.
  - Refused: a sample outside the sweep, named by its number and its X (R422's rule: never
    clamped to the sweep's end; ONE sample a rounding hair past the end is the end, a second
    is outside); a period that is not above zero, or too small for the sweep's X to tell two
    samples apart; a count that is not a whole number of 1 or more; more points than
    `calc::grid_max` (a typed count is refused with that count; a blank one is told it comes
    to more than the most, and what to give instead); a sweep that turns back on itself. A sample whose value
    is not a finite number is an absence naming its X; a sweep whose own X holds such a value
    is not read.
  - A DC sweep is read against its first column, in either direction.

- **R429** (issue 1787) **`winavg(wave, from, width, n, xaxis)` — the wave's average over each of
  `n` windows in a row**, the k-th from `from + k*width` to `from + (k+1)*width`. The answer is a
  wave of `n` averages: plotted, it shows a slow tail under a ripple that one window's average
  hides.
  - **Each window is `integBetween`'s** (R424): the area under the wave with the wave interpolated
    at both ends of the window, over the window's width. `winavg` answers what
    `integBetween(w, a, b)/(b - a)` answers, to the last digit, whichever way the sweep runs.
    A sum of value times step is a different thing: on a node that spikes at every clock edge
    it is biased, which is what the hand-off's own script measured against the simulator.
  - **The X axis is an argument with a default** (R420): `start`, where each window begins;
    `mid`, its middle; `number`, its ordinal from 1.
  - **`n` may be left out, or left blank:** every WHOLE window from the first to the end of the
    sweep. A part of a window at the end is not a window.
  - Refused: a window that reaches outside the sweep, named by its number; a width that is not
    above zero, or too small for the sweep's X to tell a window's two ends apart; a count that
    is not a whole number of 1 or more; an X axis that is none of the three; more windows than
    `calc::grid_max`.
  - **Against the simulator's own AVG.** The area is the trapezoid's, which is the area under
    the wave as it is drawn and what `integBetween` gives. An ngspice whose
    AVG applies Simpson's rule where its samples are evenly spaced differs from it in the low
    digits over such a stretch; the measurement is in the issue file. The user ruled on
    2026-12-02 that `winavg` and `integBetween` keep the trapezoid.

- **R430** (issue 1787) **`around(wave, centre, span, step, xaxis)` — the wave from `span` before X
  `centre` to `span` after it**, which is where a clock edge's injection step and spikes are.
  - **With no step** it is every sample the wave has in that window, both ends counted, and its
    interpolated value at an end that is not a sample, so a spike that sits between the points
    of a grid is in the answer. Where the file holds one X twice (a step at a breakpoint) both
    samples are in it, at the window's ends as in its middle: a window that starts on a step
    starts with the step. An end a rounding hair from a sample is that sample, the nearest
    one where two lie closer together than the hair.
    **With a step** it is a point every `step`, counted from the centre.
  - **The X axis** is `offset` (the default), the distance from the centre, so two edges can be
    compared on one X (R432 keeps them in one subwindow); or `time`, the sweep's own X.
  - It is a view and not a number: the centre must be inside the sweep (refused otherwise), and
    a window that sticks out of the sweep is cut at the sweep's end, at either end. Refused
    besides: a span or a step that is not above zero, an X axis that is neither word, more
    points than `calc::grid_max` (the points of the answer, counted after the cut, in both
    forms; each form's sentence names its own cure).
  - The centre may be a measurement (R423): `around(vt(lo), cross(vt(clk), 0.9, 3, rising), 200n)`.

- **R431** (issue 1787) **What a typed call of these may leave out** (R427's table,
  `calc::meas_typed_defaults`): the count of the three strobe verbs; the count and the X axis of
  `winavg`; the step and the X axis of `around`. *"winavg takes 3 to 5 arguments."* The dialog's
  composed call leaves out a trailing argument that says nothing: a blank one, as before, and now
  also a CHOICE still at the value a short call takes (`calc::meas_unsaid`), so an untouched
  dialog gives `winavg(w, 0, 4u)` and not `winavg(w, 0, 4u, , start)`. A number at that value is
  still written (`integBetween(w, 1m, 2m, 0)`). A typed call reads a choice the same way: one
  written blank is the choice left out (`winavg(w, 0, 2m, 3, )`). A number written blank is
  what it was: taken where the table's value for it is blank (a count, a step, a window
  limit), refused where it is not (`integBetween`'s dataset).
  - **In an ASE-L Outputs row** `strobe_pp` and `strobe_mean` are numbers; `strobe`, `winavg` and
    `around` answer a wave, which the Outputs pane does not plot (R609's declared limit). One
    window as a number is `integBetween(w, a, b)/(b - a)`.
  - Fence for R428 to R431: `tests/headless/test_calc_strobe_1787.tcl`; the derived bands of
    `test_calc_measure` (MT10's fifth class, MT11, MT13, MT21, MT28), band WD9 of
    `test_calc_wave_dest`, bands S23, S24 and S28 of `test_calc_skeleton`, band CW14 of
    `test_calc_widgets`.

- **R432** (issue 1787) **Where a measured wave lands, and what the two buttons say of one.**
  - **A strip, or a subwindow.** The viewer draws the measured waves of one subwindow over one
    X window, the union of theirs. A measured wave on the sweep's own X (a strobe, a window
    average against the window's start or middle, `around` against `time`, a per-cycle wave
    against the cycle's start) goes under the target strip as a strip of its own and becomes
    the target: R421's hand-off, unchanged. A wave that declares an X of its own (`ownx
    <kind>` beside `shape wave`: `offset`, `around`'s distance from its centre; `number`,
    `winavg`'s window number and the cycle number of `dutyCycle` and `frequency`, R420's
    second axis) is kept apart from them, because among waves on another X each is a sliver
    of the other. **The first wave of a kind gets a subwindow; the next of that kind joins it
    there as one more strip**, so two edges are compared on one X. The strip the user's plots
    were landing on stays the target throughout, so the next wave on the sweep's X does not
    follow it into the side view. The Calculator remembers where a kind is by the waves it
    drew; when the user has removed them all, the next wave of that kind gets a new
    subwindow.
  - **Plot.** Plot on a call the catalogue says answers a wave: *"Cannot plot: strobe() answers
    a wave of its own; press Eval to draw it."* It used to say such a call answers a number.
    A verb that answers a number or a wave by its arguments (`dutyCycle`, `frequency`,
    `riseTime`, `slewRate`) is told neither: *"... is a measurement; press Eval for its
    number, or for the wave it answers."* A call that answers a number is told so as before.
    A verb that always answers a wave, anywhere inside arithmetic, is told what Eval tells it.
  - **Declared limits.** An own-X wave drawn into a viewer with nothing on it leaves the first
    subwindow empty beside it until something is plotted there. The first wave of a kind
    opens a subwindow, which the viewer records as one step of its undo, where the
    Calculator's other presses record none: one `u` after it takes the subwindow and what was
    drawn since (redo brings it back).
  - **A refused operand leaves nothing.** A wave verb used as an operand, or in a number
    argument, is refused (*"... gives a waveform here, so it cannot be part of an
    expression"*); the destination that was built before that could be known is dropped with
    the refusal (`calc::et_sub_map`). It used to stay in the viewer's registry, listed by the
    signal browser and drawn by nothing.
  - Fence: band PL10S of `tests/headless/test_calc_plot.tcl` (the real buttons, on a display);
    rows STF1c and STF1d of `test_calc_strobe_1787`.

### 7.2a Three corrections this table needed before it could build a catalogue

Ruled by the crew, 2026-08-15 (phase 1d), from `recon/catalogue_defects.md`. The catalogue
in `calc::catalogue` (`src/calculator.tcl`) is the shipped form of this table, so a wrong
`Route` here becomes a wrong RPN string in the buffer three phases later, where §3.1 turns
it into a silent `-1` for the whole expression.

- **`lshift` is a T route, and the recipe this table used to prescribe is unimplementable.**
  "`del()` with a negative arg" cannot work: the `DEL` arm (`src/save.c:2586`) compares
  `fabs(x[p] - x[...]) <= tmp`, so a negative `tmp` never matches and the forward search runs
  past `last`. **Confirmed under valgrind and fixed by batch item 12 — issue 0325**, and it
  was worse than the finding claimed: the walk read `x[last+1]` *and* `arr[i][last+1]`, one
  element past both the sweep column and the `my_calloc(_ALLOC_ID_, last + 1, sizeof(double))`
  at `src/save.c:2297`, starting from a `stack1[i].prevp` that no arm had ever initialised.
  Nothing was written out of bounds. It was an **out-of-bounds read in shipped C**, reachable
  from any `node=` expression a user types, and not a Calculator bug.
  **What a negative `del()` does now:** the whole evaluation is rejected the way §3.1 rejects
  an unresolvable vector name — `plot_raw_custom_data()` returns `-1`, and with a constant
  argument the destination column is not touched (and, when the destination is a vector the
  call has just created, it holds the zeros `raw_add_vector()` put there — see §3.2). So the
  old recipe is not merely a wrong answer, it is *no* answer: a `lshift` built on it would
  plot a flat zero trace, not a shifted one. The catalogue
  emits nothing for `lshift` until a T-route proc exists. (The authored row also emitted a
  bare `del()`, which is a *right* shift — the opposite of its own help.)
  A positive `del()` is untouched by the fix, pinned by `DN2`/`DN7`/`DN10` of
  `tests/headless/test_del_negative_arg.tcl`.
- **`phaseDegUnwrapped` is `cph()` with its first point anchored** (added 2026-11-11). ADE:
  "Calculates the unwrapped phase in degrees of a waveform and returns a waveform." The
  first point is put at its principal value in (−180, 180]: a raw `ph()` column's `atan2`
  can be exactly −180, and `dup() -180 == 360 * +` lifts that one value to +180. (The recipe
  stays short because a click reports it on the status line, which elides to the window's
  width; a two-sided fold was cut mid-token there.) Each later point is `cph()`'s, i.e. the branch nearest the point
  before, which a whole-turn shift of the input does not change. So it gives the same
  numbers as `ph(w) cph()` except when the first point is exactly −180. There is still one
  unwrap rule, with `cph()`'s limit: a true step of more than 180° between adjacent points
  unwraps the wrong way. A real signal's phase column holds 0 or ±180: one that keeps its
  sign reads a constant 0 or 180, while a sign change is a step of exactly 180°, which
  `cph()`'s `floor(… + 0.5)` always settles downward (0 → −180, 180 → 0).
  - **Postfix** (the catalogue row): the operand is the **phase column**, `ph(out)` in an ac
    database, as for `groupDelay`, because this language has no complex type.
  - **Infix** (Outputs, Eval): ADE's own spelling, **`phaseDegUnwrapped(vf(out))`**, or
    `if(name)` for a current. The translator (`calc::ix_phase_call`) reads the signal's
    phase column (`v(out)` → `ph(out)`, `i(x)` → `ph(i(x))`). ADE's `-w` negates the
    complex wave, so **`phaseDegUnwrapped(-vf(out))`** reads `ph(out) 180 + dup() 180 > 360 * -`
    — the phase plus 180, folded back into (−180, 180] — never the phase numbers times −1. Any other argument is refused with a sentence saying what to
    write: an expression (`vf(a)/vf(b)`, `2*vf(out)`), whose phase the engine cannot form,
    takes one AC signal; `vt()`, `vdc()`, `vs()` and a plain `v()` name `vf()`. A plain
    `v()` is refused, not read, because R208d's analysis check reads the translated postfix,
    where the signal has already become its phase column.
  Fence: `tests/headless/test_calc_phase_unwrapped.tcl`.
- **`groupDelay` needed the units conversion the old recipe left out.** `cph()` is in
  **degrees** and `deriv()` differentiates against the sweep variable, which for an AC raw
  is **Hz, not ω**, so `cph() deriv()` negated is degrees per hertz — short of −dφ/dω by
  π/90. With φ in radians and ω = 2πf, −dφ/dω = −(dφ_deg/df)/360, which is exactly
  `cph() deriv() -360 /` in this evaluator's operand order (`X Y /` is X/Y).
- **The five T-route verbs that stand on `dft` carry route `N` in the catalogue.** §7.2
  marks `harmonic`, `harmonicFreq`, `thd` as "T (on `dft`)" and `spectrum`/`spectralPower`
  as "N (on `dft`)"; with `dft` absent (§12.2 / RULING-3) there is no T to write, so the
  route the *Calculator* would have to build is the N one. Encoding it in the route keeps
  the table the single source for the disabled state, which is what RULING-3 asks for; each
  row's help says which missing opcode it stands on, so the information is not lost.
  The greyed set is therefore exactly: `dft` `psd` `convolve` `spectrum` `spectralPower`
  `harmonic` `harmonicFreq` `thd` (route N) and `dftbb` `psdbb` `evmQAM` `evmQpsk` `pzbode`
  `pzfilter` (route `X`, this table's `✘`).

### 7.3 The T route — how a Tcl measurement is allowed to work

- **R401** A T-route function **must not** parse the expression. It calls
  `xschem raw add __calc_tmp <rpn>` (or evaluates into the scratch column) and then reads
  samples with `xschem raw values`. It operates on numbers, never on text.
- **R402** Any temporary vector it creates is named `__calc_tmp<N>` and is **deleted with
  `xschem raw del` before the proc returns**, on every exit path including error. See
  `doc/claude/code_analysis/scratch-dir-leak-discipline` for why this is a rule and not a
  preference.
- **R403** Because of L4, a T-route proc must re-fetch anything derived from the raw after
  any `raw add`/`raw del`.
- **R404** A T-route function that returns a scalar puts the scalar in the buffer as a
  **literal number with a comment of provenance in the status area**, not as an opaque
  handle. The buffer must stay a string that the existing evaluator can eat.
- **R405** New C opcodes (N route) are added **only** to `plot_raw_custom_data()`, with a
  `#define` in the existing block, a token string, and an entry in this table. Adding one
  obliges you to update §3.2 here and the graph docs.

### 7.4 Function insertion semantics

- **R410** Clicking a function in RPN mode **appends** its token to the buffer, preceded by
  a space.
- **R411** Clicking a function in algebraic mode **wraps** the current buffer:
  `abs(<buffer>)`. If the buffer is empty it inserts `abs()` with the caret between the
  parens.
- **R412a** **A refused OK reports *in the dialog*.** `.calc.arg` holds a **local**
  `grab set` and `focus -force`, so a sentence written to `.calc.status.msg` — a widget on
  `.calc` — is delivered behind a modal the user cannot see past. The user's own report,
  2026-10-07: *"When I enter values and press OK, nothing happens."* They were right, and
  the cause was not the verb; it affected **all thirteen** verbs that open a dialog.
  The dialog carries its own message slot (`.calc.arg.msg`, `::calc::argmsg`), cleared on
  every open so a stale refusal cannot greet the next field the user fixes, and the
  sentence is written **there and to the status line** — the slot is where it is read, the
  history is where it survives the dialog's destruction.
  ⚠ **Every** malformed field is named at once, not the first. Discovering three blank
  required fields used to cost three OK presses, each one invisible.
  ⚠ **An optional field left blank is filled with its default, not refused.** Measured
  before this rule existed: clearing `riseTime`'s `pctlo` — declared optional with a
  default of 10 — answered *"Low threshold % must be a finite number ()."*, so no `real`
  field in the whole table could be left blank and `optional` meant nothing. The fill is
  written back into the dialog's own transport, so the user **sees** the number that will
  be used. A **required** field left blank is still refused.
  ⚠ Not through `xschem::notify` and not through `alert_`: the local grab would leave a
  popup undismissable, and `alert_` is not re-entrant (it builds a fixed `.alert` and
  blocks in `tkwait` with its own `grab set` commented out). This tree has ruled on that
  twice — R505g and `src/ciw.tcl`'s own comment.
  ⚠ ~~**SI suffixes are NOT accepted**~~ — superseded by **R412b**.
- **R412b** **Engineering notation is accepted in every `real` argument** (the user,
  2026-10-08, calc_feedback_batch item 4: *"100u for 100e-6 ... We need to support
  engineering notation as well!"*). One predicate, `calc::arg_field_bad`, judges every
  measurement argument from both doors — the dialog's OK and Eval on a composed call typed
  in the buffer — so every argument dialog gains it at once. The reader is
  `calc::num_read`: ngspice's alphabet (`f p n u m k meg g t a mil`, case-insensitive,
  letters may follow a factor as in `100us`), Calculator-local rather than
  `ase::si_parse` because the verb must get the **same double** the scientific spelling
  gives — the factor is folded into the exponent as text (`100u` → `100e-6`), never
  multiplied. The buffer, the stack and the provenance sentence keep what the user typed;
  only the verb is handed the scientific text (`calc::meas_numeric`).
  ⚠ **A bare uppercase `M` is refused** with its own sentence naming `m` and `meg`:
  ngspice reads `1M` as milli silently, and a user who typed it meant mega. That choice is
  the assistant's and is owed to the user as rule `calc_eng_capital_M`.
  Fence: `tests/headless/test_calc_engnum.tcl` (both lists).
- **R412** A function needing extra arguments (`riseTime`, `cross`, `bandwidth`, `clip`, …)
  opens a small argument dialog **before** touching the buffer. Cancel leaves the buffer
  byte-identical.
- **R413** Every catalogue entry has one-line help shown in the status area on hover,
  sourced from the same table that builds the list — one table, not two.

---

## 8. Buffer and stack semantics

### 8.1 Common

- **R501** The buffer is free text. Anything a user types is legal until evaluated; the
  Calculator never rejects keystrokes.
- **R502** `Enter` (W17) pushes the buffer to the top of the stack and clears the buffer.
  Pushing an empty buffer is a no-op with a status message.
- **R503** `Pop` (W18) removes the top stack item and puts it in the buffer, **replacing**
  the buffer contents. If the buffer was non-empty, the discarded text goes to the undo
  history.
- **BUILT 2026-10-08 (PLAN 4.1): R502, R503, R504 and R506's stack half.** The model is
  `calc::stk_get`/`stk_set`/`stk_push`/`stk_pop`/`stk_clear`/`stk_depth`/`stk_render`, top of stack at
  index 0, cap `calc::stk_max` = 200 with the oldest dropped and said; the gestures are
  `calc::stk_enter` (W17), `calc::stk_popped` (W18) and `calc::stk_cleared` (ClrStk), and R421a's Eval
  press pushes the composed call before the number replaces it.
  - ⚠ **`.calc.stk.push`, `.calc.stk.pop`, `.calc.stk.del`, `.calc.stk.recall`, `Swap` and `Roll` are
    STILL INERT, deliberately, and this is the open ruling.** R502/R503 govern the BUFFER TOOLBAR's
    `Enter` and `Pop`; **W25 says only "the four side buttons"** and nothing in this tree — spec,
    ledger, issue, or `doc/claude/code_analysis/viva_calculator_explained.md`, which records just the
    four verb names *"push, pop, delete and recall"* — says what **Del** and **Recall** do, whether
    they act on the listbox SELECTION or on index 0, or whether the side pair differs from the toolbar
    pair at all. `Swap`/`Roll` have only W19's *"reorder stack items"*. **Ask the user; do not infer
    it from the verb names.** Band `S20` of `test_calc_skeleton` holds them inert meanwhile.
  - ⚠ **R505's joined history is NOT built** (PLAN 4.4). What is built is the half R503 names
    explicitly: a Pop over a non-empty buffer puts the discarded text in the undo history, via
    `calc::buf_set_expr`'s paired separators. Undo after a Pop restores the buffer; it does **not**
    put the entry back on the stack. Declared, not hidden.
  - ⚠ **A `*_msg` builder's signature is `{kind {a {}} {b {}}}` and that is a contract.**
    `calc::stk_msg` was first written with two formals and every one of its seven sentences went
    unreachable: band `MT20/B` and band `S28/8` both derive the builder population from
    `info procs ::calc::*_msg` and call each with THREE arguments. Taking fewer puts a sentence beyond
    the only instrument that checks it fits the status line. Same family as the one-physical-line
    `pattern { return` shape those sweeps also require.
- **R504** The stack is unbounded in the model but capped at 200 entries in the UI
  (`calc::stk_max`); pushing at the cap drops the oldest and says so. (The cap was chosen
  to match the engine's `STACKMAX` of the time. The engine's own bound on the tokens of one
  expression is another number since issue 2043: `calc::rpn_maxtokens`, read from the C by
  band CE13 of `test_calc_engine`.)
- **R505** Undo/redo (W22) cover buffer edits **and** stack operations, as one history.
  They are disabled exactly when their history is empty.
- **R506** Every operation that changes the buffer or the stack updates the status area
  with what happened. Silence is a bug.

#### `calc::status` — the contract every later phase calls (W32–W34)

Ruled by the crew, 2026-08-15, phase 1a. R506 obliges every operation to speak, so
this proc is on the path of nearly every action in the tool; the three questions
below are the ones a caller cannot answer for itself and so must not have to.

- **R507** `calc::status ?msg? ?record?` writes `msg` into `.calc.status.msg` and
  **prepends** it to the history behind `.calc.status.hist`. The **empty string clears the
  message field and records nothing** — a blank history row is not information, and clearing
  is how a transient message is retired. `calc::status` returns the message it wrote.
  **`record` defaults to 1 and exists for exactly one caller** (ruled by the crew,
  2026-08-15, phase 1d): R413's hover help passes 0, so the line is shown and **not**
  recorded. Help text is a legend, not an event — dragging the pointer across the function
  list crosses fifty entries in a second, and recording them would spend R509's whole
  50-entry cap on tooltips for functions the user never clicked, evicting the messages the
  history exists to let them re-read. Everything that actually *happens* still records,
  which is what R506 asks for.
- **R507a** (calc_feedback_batch items 2+3, 2026-10-08) Every line `calc::status`
  **records** is also copied to the CIW pane and to the action log file as
  `Calculator: <msg>`, through `calc::ciw_say` — xschem::notify's own first two sinks
  (`::ciw_echo`, `::xschem::notify_log`), called by name, never notify's statusbar
  fallback, and never moving the focus. Hover help (`record 0`) is not copied. Because
  every refusal speaks through `calc::status`, every refusal reaches the CIW by
  construction. Copying successes too is unratified (owed rule `calc_ciw_tee_scope`).
  Fenced by `tests/headless/test_calc_refusal_ciw.tcl` (dcases).
- **R508** With no window — `.calc` not built, already closed, or `--nogui` where
  `winfo` does not exist — it is a **silent no-op that returns cleanly**, and records
  nothing. Rationale: it is called from stubs, from teardown paths and from headless
  tests, and a status line that throws would take its caller down with it (the
  `ciw_echo` precedent, `src/ciw.tcl:120-127`). The history is a property of the
  window: a closed-and-reopened Calculator starts with an empty one, matching R705's
  "nothing stale is resurrected".
- **R509** The history holds **50 entries, newest first**. At the cap the **oldest
  (last) entry drops**. Consecutive duplicates are **kept** — unlike `::ciw_history`
  (`src/ciw.tcl:161-174`), which dedupes because it recalls *commands*; two identical
  status lines mean the operation genuinely happened twice, and hiding the second
  would be the silence R506 forbids. Selecting an entry from `.calc.status.hist`
  re-displays it in `.calc.status.msg` and does **not** re-record it.
- **R509a** W34 says the dropdown **reveals** the messages, and that is a rendering
  requirement, not a data one. ttk sizes a combobox popdown to the combobox's own
  pixel width, and W34 is deliberately a two-character *button* rather than a field,
  so with no correction the list is ~35 px wide and shows `Buf`, `Plo`, `Eva`. The
  Calculator-local `Calc.TCombobox` style therefore carries a `-postoffset` that
  shifts the popdown left and widens it (`calc::popdown_extra`), leaving the button
  small and the list readable. A check that only asserts `cget -values` tests the
  widget's data, not what the user sees; the suite posts the dropdown and measures
  the listbox against the longest message.

  ⚠ **This clause was `R510` until 2026-09-30 and collided with §8.2's `R510`**, which is
  the binary-operator stack rule — two unrelated requirements under one number, so a grep
  for `R510` answered twice and `PLAN.md` step 4.3's *"RPN operator composition (R510–R512)"*
  pointed at a combobox popdown. It moved rather than §8.2's because the collision was
  measured and only one side had live citations: §8.2's `R510` is cited seven times in
  `src/calculator.tcl`, `tests/headless/test_calc_skeleton.tcl` and `PLAN.md`, and this one
  **nowhere outside `receipts/01-phase1a*.md`** — a dated record, left unedited. `a` rather
  than a fresh number because it is a rendering clause of R509's history, which is what it
  was always doing in the `R507–R510` run those receipts name.

- **R509b** `.calc.status.msg` has a **finite width and no way of saying so**, and a sentence
  wider than it used to stop mid-token: no ellipsis, no scrollbar, `xview` at 0.0, nothing to
  say there was more. `calc::status` therefore writes `calc::status_fit` of its message —
  **elided from the MIDDLE, with `...` where text was dropped** — while the **return value and
  the history hold the sentence as composed**, so R509's dropdown still reveals all of it and a
  caller's `return [calc::status …]` still carries the whole string.

  Middle elision rather than tail truncation, because the tail is where the `(<detail>)` clause
  sits that says *which* value was rejected, and the head is where the instruction is. The room
  is read off `winfo width` every time, so a wider window elides less.

  ⚠ **R404/R421's PROVENANCE LINE IS FITTED SEPARATELY, by `calc::prov_fit`, and the ANSWER IS
  NEVER WHAT GETS DROPPED.** R421 part 2 puts the measured value last, so on the shipped window
  a verb with enough arguments pushed the answer off the end: `frequency` rendered `= 49` for an
  answer of `4999.999999999956` — a readable, plausible, hundredfold-wrong figure. What is elided
  is the **argument list, inside the parentheses**, which is the part the user has just typed into
  the dialog and can recover; the verb's name and the value always survive.

  ⚠ **UNRATIFIED, AND ONE QUESTION IS THE USER'S.** Putting the value FIRST would make truncation
  harmless for every present and future verb and is strictly safer, but R421 part 2 ratified
  value-last. That ordering question is recorded in
  `doc/claude/calculator_batch/CLICK_CONTRACT.md`'s ratification section with the measurement
  behind it; the elision itself is engineering. Fenced by band MT20 of
  `tests/headless/test_calc_measure.tcl` (the algorithm, counted arm) and band S28/8 of
  `tests/headless/test_calc_skeleton.tcl` (the real widget, display arm).

### 8.2 RPN mode (`calc::notation` = `rpn`, the default)

- **R510** A binary operator button (`+ - * /`) consumes **the top two stack entries** and
  pushes `<second> <top> <op>` as one entry. If fewer than two are available, it consumes
  the buffer as the second operand.
- **R511** With stack `[b, a]` (top first) and the buffer empty, pressing `+` yields stack
  `[a b +]`. Trace this exact case in a test — the operand order is the classic bug.
- **R512** A unary function applies to the buffer if non-empty, else to the top of stack.
- **R513** The emitted string is **directly evaluable** by `plot_raw_custom_data()` with no
  transformation. This is the whole reason RPN is the default.

### 8.3 Algebraic mode (`calc::notation` = `alg`)

- **R520** The buffer holds infix text: `db20(v(out) / v(in))`.
- **R521** On evaluate/plot, the buffer is **translated to RPN** by `calc::alg2rpn`, and the
  RPN string is what reaches the engine. The user-visible buffer is not rewritten.
- **R522** `calc::alg2rpn` is a pure function: same input, same output, no globals. It is
  the single most testable unit in the feature — see §11.
- **R523** Precedence: `**` > unary `-` > `* /` > `+ -` > comparisons > `?`. Parentheses
  override. Right-associative `**`, left-associative everything else.
- **R524** A translation failure names the offending token and column, and **aborts the
  action**. It never falls back to sending the infix string to the engine.
- **R525** Switching notation mode does **not** rewrite the buffer or the stack. It changes
  how new button presses compose. State this in the Options menu entry.

---

## 9. Actions: plot, evaluate, table, export

- **R601** **Plot** sends the buffer to `wviewer::plot_signals <token> {<rpn>} {} <code>`;
  the destination comes from W13, which offers exactly the viewer's destination codes
  (`wviewer::dest_labels`: `Append` / `Replace` / `New Strip` / `New SubWin` / `New Tab`),
  and is passed per call; the landing policy is the viewer's and is not reimplemented.
  **W13 is the Calculator's OWN setting** (user ruling 2026-10-16, a Cadence fact: *"My
  memory says calculator has its own setting. But ViVA doesn't."*). Choosing it says
  `Plot destination: <label> (<rc>: set calc_plot_dest <code>).` (`<rc>` = `xschem::rc_name`:
  the `--script` rc's name, e.g. `cadence_style_rc`, else `xschemrc`) -- in the status line
  and, through `calc::ciw_say`, as ONE CIW line, so the user knows what to put in the rc
  (user ruling 2026-10-16, issue 1663) -- and stores the label in `::calc_plot_dest`
  (`set_ne` in `xschem.tcl`, like `calc_font_size`), so a Calculator closed and rebuilt in
  the same session shows it again (`calc::w13_saved`, which prints nothing); an rc may
  preset it (`append`, `replace`, `newstrip`, `newsubwin`, `newtab`, labels and any case;
  empty = Append; anything else = Append with ONE CIW warning per bad value). Band PL6 of
  `test_calc_plot`. It does not move the
  viewer (which has no setting) or ASE-L's status-bar drop-down, and neither of those
  moves it. The on-disk store R704 names is not built; the destination joins it when it
  is. (This retired the 2026-10-15 design in which W13 mirrored a per-window viewer
  destination: `calc::w13_sync`, `calc::w13_bind`, `calc::viewer_dest`,
  `calc::plot_dest_follow`, and the "applied when a waveform viewer is open" sentence.)
  Band PL5i of `test_calc_plot` asserts the independence.
- **R602** Plot with no viewer open opens one (the ASE-L viewer), then plots.
- **R602a** **A successful plot brings the viewer forward and hands the keyboard straight
  back.** The user's words, 2026-10-07: *"When Plot button takes an action and Waveform
  Viewer has been updated, it should be raised (but not focused)."*
  ⚠ **"Raised but not focused" is not available as such on their server**, and they have
  been told so. It advertises no window-manager protocol, so a polite `raise` is inert and
  the only thing that lifts a mapped window is `raise_toplevel`'s withdraw/deiconify
  **re-map** — which the system treats as an activation. What ships is therefore *lift,
  then give the keyboard back*: `raise_toplevel` (**never**
  `raise_activate_toplevel`, whose extra `xschem activate_window` is exactly the half that
  takes the keyboard and was split out so a raise-without-focus caller could avoid it),
  then `after idle` back to the Calculator's **buffer**, because that is where the user is
  typing.
  ⚠ On **success only**, and **after** the `enter_ctx`/`leave_ctx` bracket has closed: the
  raise ends in a deferred `after 150 _remap_verify`, and a deferred callback firing inside
  somebody else's context loan would re-map a window from a context about to be swapped
  back underneath it.
  ⚠ Through `wviewer::window_for` and **never** `wviewer::open` — Plot must find a viewer,
  never create one, which is what row PL8 of `tests/headless/test_calc_plot.tcl` asserts.
  ⚠ The same rule applies to a **measured wave** reaching a viewer strip
  (`calc::fn_measure`'s destination arm). That was not in the user's report and is the same
  defect: an answer produced where it cannot be seen.
- **R603** **Evaluate** produces a scalar, written to the status area **and** left
  selectable/copyable. It does not modify the buffer.
  **⚠ WHICH DATABASE it produces it FROM was settled by results batch item 10
  (2026-08-20), and this section never named one — that silence was the gap.**
  It is the session's selected result, resolved live through `results::current`
  (`doc/claude/specs/results_selection.md` R305/R503d) by
  `calc::require_result`, which is also what the Results Dir row names (U3: the
  row PICKS). **With no result Evaluate REFUSES and names the next action** —
  *"No simulation results are loaded. Run a simulation, or pick an existing one
  with ASE-L ▸ Results ▸ Select."* (U7) — and a **refused** context loan is
  reported as refused rather than as "no results" (T-J). The computation itself
  is still this phase's.
  **⚠ `calc::require_result` HANDS THIS PHASE A SLOT, NOT A FILENAME.** Its dict
  carries `type` and `idx` beside `path` (`results_selection.md` **R503g**),
  because one `.raw` read as two analyses is TWO registry slots and one result
  (U11) — reach the engine by path alone and you get the wrong analysis of the
  right file (R407c clause 1, landmines L6/L10). Use `idx`, or `path` **with**
  `type`; never `path` on its own.
  **⚠ ONE STATE IS KNOWN-BROKEN AND FILED**: a result selected while the ASE-L
  session has no waveform viewer lands in the host window's context, which U6
  closes — issue **0516**. Evaluate refuses there, naming the obstacle rather
  than re-asking for the gesture (R503f).
  ⚠ **NARROWED BY R421a (§7.2ac, the user, 2026-10-08): "does not modify the buffer" now holds
  for NON-measurement expressions only.** Eval on a buffer holding a composed measurement call
  (`cross(v(out) v(in) -, 0.375, 3, falling)`) evaluates it and replaces the buffer with the
  value, because that is the gesture R421a moved here from the catalogue click. Eval on a plain
  RPN expression is unchanged. Whether the plain case should behave the same way is **open** and
  is recorded at R421a, not here.
- **R604** Evaluate on a wave-valued expression reports the value at the **current cursor**
  if one exists, else at the last point, and **says which** in the message. A scalar answer --
  one that does not vary along the sweep, or any answer of a one-point database such as an
  operating point -- names no point (R610's parity note, 2026-10-12).
- **R605** Evaluate must call the engine **immediately before reading** the scratch column
  (L2), in the same Tcl command, with nothing in between that could evaluate anything else.
- **R606** **Table** shows X/Y pairs of the evaluated expression in a scrollable dialog,
  honouring `Clip`.
- **R607** Any action whose expression fails to evaluate (`-1` from the engine) reports
  **which token failed to resolve**, by re-testing each vector-looking token with
  `xschem raw index`. A bare "expression error" is not acceptable — this is the single
  worst failure mode of the Cadence original.
- **R608** **Export to ASE-L** adds the buffer as a row in the current ASE-L session's
  outputs list, with a user-supplied name. Round-trip: the row can be sent back to the
  buffer. ⚠ **Amended 2026-10-11:** the row carries the buffer's text as an Outputs
  **expression** that ASE-L evaluates AFTER the run from the run's results file, through
  R609 — it is **never** written into the netlist. The user: *"Why would expressions in
  the outputs pane of ASE-L go to the netlist? They are computations made using the
  result of the simulation! They should not influence the input to the simulator."* The
  only netlist effect is that the signals the expression reads are saved (ase_l.md
  R-OUT3). The button itself is still not built (PLAN row 10.4). ⚠ **Amended 2026-10-13
  (ase_l.md R-OUT7, R-OUT10):** the Outputs pane is two tabs, Measures and Saves, and the
  exported row lands in the tab its text names (`ase::output_tab`): a Calculator buffer is
  an expression or a qualified fetch, so it lands in **Measures**; a plain `v(x)`/`i(x)` would
  be a save, and the Calculator refuses an unqualified signal anyway (R208d). When built, the
  button must route through `ase::output_admit measures`, the editor's own door.
- **R609** **The pure evaluator.** `calc::eval_text <text> <rawpath> <analysis>
  ?dataset?` (and `calc::eval_texts`, the same for a list against one file, one read
  per analysis) answers `{ok 1 kind scalar value V}`, `{ok 1 kind wave value <last
  point> points N}` or `{ok 0 msg <sentence>}`. It needs **no** Calculator window,
  buffer, stack, status line, Tk or waveform viewer, and works under `--nogui`. It reads
  `<rawpath>` itself with `xschem raw read <path> <analysis>` (path AND type), evaluates,
  clears every slot the read or a wave-valued verb added (by index, highest first),
  restores the user's slot by name and type, and compares the whole `xschem raw info`
  text with its snapshot — a mismatch is a refusal, never a silent difference.
  **It always reads the file on disk.** `xschem raw read` of a path and type the
  registry already holds SWITCHES to that slot instead of reading (`extra_rawfile()` in
  `src/save.c`), and OP annotation or the Calculator can leave such a slot holding an
  earlier run's results under a file a re-run has overwritten. So when any slot names
  the path, `calc::et_alias` reads through a private alias of the file (a symbolic
  link, else a copy, in `calc::et_tmpdir`, deleted afterwards), the user's slot is never
  touched, and an alias that cannot be made is a refusal (`calc::et_msg alias`), never a
  read of the stale slot. Rows: ET11 of `test_calc_eval_text`, OE8 of
  `test_ase_outputs_eval`. It accepts plain RPN, **infix (R610)**, quoted forms, `vt()`/`vf()`/`vdc()`/`vs()` (R208c) and measurement
  calls (`cross(...)`, `bandwidth(...)`, ...), checked by `calc::meas_prepare` — the
  same check the Eval press uses (`calc::meas_eval`) — all decided with no database by
  `calc::et_check`. **An unqualified `v()`/`i()`/bare node is refused when `<analysis>` is
  empty (R208d, 2026-10-12)**, with the sentence offering the qualified spellings this file
  holds. **Analysis:** a qualifier's own; else `<analysis>`; else
  (`calc::et_default`, fix round 2026-10-11) plain text reads the operating point when
  the file has one, and otherwise — and always for a text carrying a measurement call —
  the file's **one** analysis besides the operating point. **When the file holds two or
  more besides the operating point and the text carries no qualifier, it is refused**:
  *"Cannot evaluate: this result has TRAN and AC; write vt(...) or vf(...)"*
  (`calc::et_ambiguous`). It used to pick the first silently, and an unqualified
  `cross(v(out),0.1,1,falling)` on an op+AC+tran bench answered an AC frequency
  (7.642227e+05). Rows: ET2 of `test_calc_eval_text`. Plain RPN is read at the **last
  point, never a viewer cursor** (`calc::eval_rpn`'s `usecursor` 0); `kind wave` means
  the answer varies along a multi-point analysis (a signal operand, or a running
  function such as `integ()`), and its value is not the answer; an expression of
  numbers and measurement results alone is a `scalar`. Declared limits: `<dataset>`
  reaches plain RPN only (a verb takes its dataset from its own arguments); a
  wave-valued verb's wave is discarded. **The Calculator window's Eval press does not
  route through R609 and keeps its own rule:** it reads the selected result's own slot
  at the cursor, a plain `v()` follows the analysis that result is showing, it hands
  waves to the viewer, and it reads infix through the same translator (R610, 2026-10-12); it
  shares R609's measurement-argument check. ⚠ Amended by R208d: its "plain `v()` follows the
  analysis that result is showing" is gone — Eval refuses an unqualified name. Suite:
  `tests/headless/test_calc_eval_text.tcl`. `calc::eval_text_signals` answers the
  vectors a text reads, for ASE-L's save list — and **nothing** for a text
  `calc::et_check` refuses (a postfix stack fault, an unknown function, a short
  measurement call), so no save card is made from a text that will never be evaluated.
- **R610** **Infix — ADE-L's expression language** (fix round 2026-10-11; ADE-L is the
  floor). `calc::eval_text` reads normal algebra by translating it to the engine's own
  postfix — a real tokenizer (`calc::ix_lex`) and a precedence-climbing parser
  (`calc::ix_expr`); the engine then evaluates the postfix exactly as if it had been
  typed. Accepted: `+ - * /`; `^` and `**` (power, right-associative, binding tighter
  than unary minus: `-2^2` is −4); the six comparisons; unary `-`/`+`; parentheses;
  numbers with `calc::num_read`'s engineering suffixes (`100u`, `1meg`; a bare `M`
  refused as everywhere else); signal operands `v(..)`/`i(..)` in any case
  (`I(Vr)`), R208c's `vt()`/`vf()`/`vdc()`/`vs()`, and bare raw names (`Vcc`, `@m1[gm]`),
  which the engine resolves case-insensitively; function calls (`calc::ix_fns`): every
  one-value engine function by its own name (`sqrt`, `abs`, `exp`, `ln`, `log10`, the
  trigonometric and hyperbolic ones, `min`/`max` of two, `integ`, `avg`, `deriv`, ...,
  derived from `calc::rpn_opstack`), plus six ADE/ngspice names mapped where the mapping
  is exact — `db`/`db20` = 20·log10 of the magnitude (`abs() db20()`), `db10` =
  10·log10 of it, `log` = natural log (SKILL's), `mag` = `abs()`, `pow(a,b)` = `a b **`;
  an unknown function or a wrong argument count is refused with a sentence
  (`calc::ix_msg`). **A `+` or a `-` at an AC signal adds the signals themselves**
  (issue 2043, 2026-12-09): `vf(net)` and `if(dev)` are taken with their phase column,
  the real and the imaginary parts are added or subtracted (`re()`, `im()`), and the
  figure is the magnitude of the result; a number has no imaginary part; `*`, `/`, `**`
  and a sign keep their figure and carry the angle; `ph(x)` and `phaseDegUnwrapped(x)`
  of such an expression are the angle of its parts (the engine's `atan2d()`). A text
  with no `+` or `-` at an AC signal translates as before, and a postfix text is not
  translated (`calc::ix_cx_join`; `tests/headless/test_ac_real_difference_2043.tcl`).
  **A measurement call may be an operand** (`bandwidth(vf(out),3,
  magnitude,low,0)*2`): it is measured first, in the same analysis, and its number
  replaces it; one answering a waveform there is refused, and so is a measurement inside
  a measurement's argument. A measurement call's expression arguments may themselves be
  infix (`cross(vt(a)-vt(b), 0.5, 1, rising)`). **Infix or RPN** is decided by
  `calc::ix_route` alone: several space-separated tokens forming a complete postfix
  expression are RPN, unchanged; a text that does not lex as infix is RPN, except one
  token starting with a digit or `.`, refused as not a number; one that parses as infix
  is infix; one of SEVERAL space-separated tokens that fails because two values sit side
  by side is RPN; a single token with no operator character whose fault is not a
  number's is RPN (`a<3>`); anything else is refused naming the fault. So `2(v(a)+1)`,
  `10k(v(a))`, `1..2*v(a)` and a whole text `2M` are refused with a sentence — handed to
  the engine (which reads a digit-led token with `atof`) they answered `2`, `10000`, `1`
  and `0.002` silently (verifier, 2026-10-11; row ET12 `MALFORMED`). A postfix expression of two or more tokens always puts two values
  side by side, which infix never does, so no text is both — every committed RPN text
  evaluates byte-identically. Rows: ET12 (routing, values, refusals,
  nesting) and ET9 of `test_calc_eval_text`; OE13 of `test_ase_outputs_eval` proves the
  nine committed ngspice-infix bench rows equal the former `print` path on the registry
  ngspice. **The Calculator window's buffer reads it too (2026-10-12):** Eval and Plot hand
  the buffer to `calc::buf_route` — `calc::ix_route`, then `calc::et_check` for an infix
  text, the Outputs path exactly — so `vt(lp)*2` answers what `vt(lp) 2 *` answers, a
  measurement operand is measured inside Eval's own loan (`calc::eval_subs_in_token`), and
  a text the translator reads as postfix is handed on byte-identical (R607's count and
  named-token refusals unchanged). Plot refuses a measurement call or operand as *"Cannot
  plot: cross() answers a number, not a waveform."* and says the translator's refusals in
  its own verb. No refusal quotes a rewritten spelling: an unknown `vt(nosuch)*2` is named
  as `vt(nosuch)`. Rows ET17 (counted) and PG17 of `test_calc_pick` (the presses).
  **And the window refuses what Outputs refuses (2026-10-12):** an Eval whose answer is a
  SCALAR — one that does not vary along the sweep, or any answer of a one-point database —
  and that divided by zero or took `ln`/`log10`/`db` of a value <= 0 is refused with
  Outputs' own sentences (*"Cannot evaluate: division by zero"*, *"Cannot evaluate: log of
  zero or a negative value"*), where it used to answer DIVIS's 0 or the −700 log floor. A
  wave (`vt(lp)/0`) is not refused. One proc decides "scalar" for both doors
  (`calc::et_scalar`, asked by `calc::et_scalar_dom` and `calc::et_one`); the window's
  engine step is `calc::eval_win`. A scalar answer -- one that does not vary along the sweep
  (`2*3`, `value(vt(lp),1m)*2`) or any answer of a one-point database (`idc(vd)` at an
  operating point) -- is reported as `= <n>` with no *"(at the last point)"* (R604's suffix
  names a point, and a scalar was read at none; the one-point case by the same decision,
  2026-10-12). Rows AT18 of `test_calc_analysis_tokens` (counted) and PG17 (the presses).
  **Declared limits:** `?` (the conditional) has no infix form;
  Cadence slash paths (`/net`) stay refused (Q6). OE13's population is
  derived without the router and carries a `FLOOR: 9` ratchet, so a routing change that
  stopped reading the committed rows as infix reddens it.
  **No text raises** (third fix round, 2026-10-11, verifier at `a21d2cd2`): an Outputs
  row is read for the save list before the run, so a raise stopped the simulator for a
  row the user had not ticked. A number with redundant leading zeros reads as
  **decimal** — `09` is nine and `010` ten, never Tcl's octal (which raised on `09` and
  read `010` as 8) — in `calc::num_read`, `calc::eval_finite` and an integer measurement
  argument (`calc::int_read`); nesting deeper than `calc::ix_maxdepth` (100) is refused
  with a sentence instead of raising Tcl's "too many nested evaluations"; and
  `calc::et_check` turns anything else that raises into a refusal naming it. Five
  print-path parity shapes: a space between a function or signal name and its
  parenthesis is the call (`sqrt (v(a))`, `cross (vt(a),...)`); a measurement name in
  another case is refused naming the right spelling (`Cross` → *write 'cross'*; SKILL is
  case-sensitive); the sweep scale alone (`time`, `frequency`) is a wave, not its last
  point; and an ngspice device-current parameter typed bare (`@r1[i]`), which the raw
  spells `i(@r1[i])`, is read through that spelling when the raw does not know the bare
  one — the save list keeps the bare `.save @r1[i]`. Since issue 2209 the Calculator
  window's `Eval` reads it so too, alone and inside a measurement (`calc::eval_win`,
  `calc::aq_arg_invoke`; `test_calc_device_param_window_2209`), and an answer over such a
  name says which analysis it was read from (`calc::at_read`: `(transient, at the last point)`,
  `(operating point)`; in front of a measurement's sentence), because the window reads the
  analysis in view and a plain row the operating point. Row ET13 of `test_calc_eval_text`;
  OE14 of `test_ase_outputs_eval` (an unticked `v(out)*09` or 400-deep text beside a
  ticked `v(out)` renders the deck and passes the pre-flight).
  **A scalar that divided by zero or took a log of a value ≤ 0 is refused** (2026-10-12,
  measured on the bundled `tb_ft_test_2` bench, whose `db(i(vd)/i(vg))` is 0/0 at the
  operating point: the old `print` path refused it and showed no value, while the
  engine's DIVIS rule answers 0 for x/0 (issue 1628) and `mylog10()`'s floor made
  `db(0)` −700, so the Value cell showed a confident −700). `calc::eval_text` asks the
  engine itself (`calc::et_domain`): the postfix is split into the self-contained
  sub-expressions its stack builds, and every divisor (`/`'s top operand) and every
  argument of `ln()`, `log10()` and `db20()` is evaluated alone at the answer's point;
  a zero divisor answers *Cannot evaluate: division by zero* and a log argument ≤ 0
  *Cannot evaluate: log of zero or a negative value*, the first fault in postfix order
  winning (so `db(0/0)` names the division). Infix and RPN alike, a nested
  measurement's number included. A check inside a branch of `?` applies only when the
  condition picks that branch. **Scope is the SCALAR answer**: a wave is never refused
  for a zero at some of its points (`db(vt(lp))` on a transient starting at 0 stays a
  wave), and the C engine's DIVIS and `mylog10()` are unchanged — the Calculator window
  and the waveforms keep them. Band ET14 of `test_calc_eval_text`; OE15 of
  `test_ase_outputs_eval` (the Value cell reads the sentence).

---

## 10. Memories, user buttons, persistence

- **R701** `M+` stores the buffer into the next free memory slot; `ME` opens the memory
  list for recall, rename and delete.
- **R702** Memories are named. An unnamed store gets `mem<N>`.
- **R703** `user 1`..`user 4` each hold one expression and one label. Right-click (or a
  modifier-click, matching existing xschem idiom) opens the bind dialog.
- **R704** Memories, user buttons, notation mode, `Clip`, plot destination and panel
  collapse states persist in `~/.xschem/calculator.state`, written atomically (temp +
  rename) and read defensively — a corrupt or missing file yields defaults and a status
  message, never a stack trace.
- **R705** Nothing about the *current raw* is persisted. Reopening the Calculator against a
  different simulation must not resurrect stale vector names as if valid.
  **⚠ STILL TRUE AFTER results batch item 10, and results_selection.md R603
  says why it is not a loophole:** that batch persists the **session's**
  selection in `viewer.rawfile`, and R705 binds the **Calculator**. The
  Calculator remembers nothing — every read is a live `results::current` through
  the 0173 loan, at the four moments the answer can have changed (first open,
  a later open's raise arm, the row's expand, and Evaluate).

---

## 11. Test plan

Tests live in `tests/headless/` and follow the existing conventions
(`tests/test_utility.tcl` resolves the binary; `gold/` baselines exist there, unlike
`create_save`/`open_close`/`netlisting`).

### 11.1 Headless — no DISPLAY needed

These are the bulk, and they are where the value is. Run as
`./src/xschem --nogui --pipe -q --script tests/headless/<t>.tcl`.

| Test file | Covers | Notes |
|---|---|---|
| `test_calc_alg2rpn.tcl` | R521–R524 | **Table-driven.** ~60 infix→RPN pairs incl. precedence, associativity of `**`, unary minus, nested calls, and 15 malformed inputs that must fail with a named token. Pure function, no raw file needed. |
| `test_calc_rpn_emit.tcl` | R510–R513 | Stack/buffer state machine. Assert operand order (R511) explicitly. |
| `test_calc_stack.tcl` | R501–R506 | push/pop/swap/roll/clear/undo, incl. the 200-entry cap. |
| `test_calc_engine.tcl` | §3, L1–L4 | Evaluate known expressions against a **committed tiny `.raw`** fixture with hand-computed answers. Include: unknown vector ⇒ error path; more tokens than `calc::rpn_maxtokens` ⇒ error; SPICE suffix `1u`; `X cond Y ?` truth table. |
| `test_calc_scratch_reuse.tcl` | L2 / R605 | Evaluate A, evaluate B, read — assert you get B. Then interleave a plot between evaluate and read and assert the guard catches it. **This test exists because the bug is invisible without it.** |
| `test_calc_tmpvec_leak.tcl` | R402 | Run every T-route function, then assert `xschem raw info` shows no `__calc_tmp*`. Include a forced-error path. |
| `test_calc_measure.tcl` | §7.2 T route | Golden values for `cross` `riseTime` `delay` `dutyCycle` `bandwidth` `rms` `average` on the fixture raw. |
| `test_calc_selector_names.tcl` | R204, R207 | Every enabled selector against the fixture: emitted name must resolve via `xschem raw index`. |
| `test_calc_state_io.tcl` | R704 | Write, read back, assert identity; then corrupt the file and assert defaults + message, no error. |

### 11.2 Fixture

Commit a small deterministic `.raw` under `tests/headless/data/calc_fixture.raw` with:
- a tran dataset with a clean square wave and a ramp (exact crossing times computable),
- an ac dataset with a known single-pole response (exact −3 dB point),
- **more than one dataset**, so `family` and `%<n>` paths are exercised,
- at least one op-parameter vector (`@m1[gm]`-style name) to test R203/R207 naming.

Generate it once with ngspice, commit it, and **document the generating deck next to it**.
Do not regenerate it in the test — a fixture that regenerates is a fixture that drifts.

### 11.3 GUI — needs the gate

Under a real `$DISPLAY` these must run via `tests/headless/run_suites.sh` or
`gated_xschem.sh`, **never a bare loop** (see `doc/claude/specs/gui_test_gate.md`).
Press `Allow 30m` once before the batch.

| Test | Covers |
|---|---|
| `test_calc_widgets.tcl` | R101–R113: every W-row exists, has the right class and initial state. **Landed 2026-08-15 (phase 1e), 244 checks in bands CW1–CW13.** Three boundaries are deliberate and a later item must not blur them. (1) It is an *inventory*, not a geometry suite: `test_calc_skeleton` S11/S19/S21/S22 owns pixels, sash fractions and the derived minimum, and this file measures geometry only where a spec row is itself a rendered requirement (W15's four lines) or where a rule has no other oracle (R112's derivation, R111's amended keypad clause). (2) **R113 is proved by moving the source, not by comparing two colours.** A check that reads `.calc.sel cget -background` and compares it to `ase::palette panel` is equally green for a hardcoded `#f2f2f2`; CW12 shims `ase::palette`, rebuilds the window and asserts the widgets followed it, then restores and asserts they came back. A literal-equality colour check is vacuous evidence for R113 and must not be counted as coverage of it. **And that proof is a WALK, not a table** (crew, phase 1e fix round): the first draft named 22 widgets and one colour option each, and the window carries **91 widgets and 580 colour options, 326 of them palette-fed** — so 73 widgets and every `-active*`/`-highlight*`/`-disabled*`/`-select*`/`-insert*` option sat outside the proof and a widget divorced from the accessor kept the file green. CW12 now walks the live window (every widget × every option whose name ends in background/foreground/colour) and the source scan anchors on that same option-name **suffix** rather than on a list of six option names — an allow-list of option names cannot see `-activebackground`, which is 16 of the file's palette-fed sites. (3) **`winfo exists` + class + `cget` is not evidence a control is on screen.** A widget built and never handed to a geometry manager passes all three and is invisible to the user; CW2 therefore asserts `winfo manager` and `winfo ismapped` for every W-row and pins the slave list of every container the spec gives rows to. |
| `test_calc_pick.tcl` | R201–R206, R301–R307: full Tk event sequence for arm → click canvas → buffer text. **Replay the whole sequence** (press/motion/release), per the gesture-test lesson — a synthesised click alone does not reach the handler |
| `test_calc_plot.tcl` | R601–R606 against a live viewer |

### 11.4 What cannot be tested and must be eyeballed

Per `doc/claude/code_analysis/pixel-deliverables-need-eyeball`: layout proportions,
collapse behaviour, the disabled-RF-button appearance, and whether the function list is
actually readable at default size. Budget one eyeball pass and write the receipt.

### 11.5 Sabotage checks

For each of the following, break it deliberately and confirm a test goes red. A green
suite over untouched code proves nothing.

1. Reverse the operand order in R511.
2. Remove the re-evaluate in R605.
3. Delete one `raw del` in a T-route error path (R402).
4. Make R607 report a generic error instead of the failing token.
5. Let `Clip` rewrite the buffer (violating R305).

---

## 12. Open decisions for the driver

Do not guess these; they change the shape of the work.

1. **Toplevel or panel?** Cadence uses a separate toplevel. The signal browser learned the
   hard way that "frame inside the viewer" and "toplevel" are different features with
   different costs. Spec above assumes **toplevel**.
   **RULED 2026-08-13 by the build: toplevel.** Phase 0 shipped `.calc` as a toplevel
   (commit `99a2edfd`).
2. **Does v1 ship any N-route function** (`dft`, `psd`, `convolve`)? Each is real C work in
   `save.c`. Spec above assumes **no** — `dft` and everything above it deferred to v2. If
   `dft` is wanted, it is the single highest-value N addition and unlocks `thd`,
   `harmonic`, `spectrum`.
   **RULED 2026-08-15: no.** v1 is pure Tcl. Every N-route entry (`dft`, `psd`,
   `spectrum`, `spectralPower`, `convolve`, and the T-route verbs that stand on `dft` —
   `harmonic`, `harmonicFreq`, `thd`) is **rendered in the function browser and disabled**,
   with the same treatment as the RF selectors (§1.2): the entry is information, its
   absence would not be.
3. **Algebraic mode in v1, or RPN only?** RPN alone is far cheaper (the engine already
   speaks it) but is the unfamiliar half for a new user. `alg2rpn` is ~150 lines of Tcl and
   the most testable unit in the feature. Spec above assumes **both**.
   **RULED 2026-08-15: both.** RPN stays the default and the only thing that reaches the
   engine; `calc::alg2rpn` translates on the way in (phase 8, R521–R525).
4. **Where do measurements land long-term** — ASE-L outputs rows, or new named vectors via
   `xschem raw add`? R608 assumes ASE-L rows. The two are not exclusive.
5. **`user 1..4` scope** — per-user (`~/.xschem`) or per-project? Spec assumes per-user.

---

## 13. Deliberate deviations from Cadence

Record these so a future session does not "fix" them back.

| Cadence | Here | Why |
|---|---|---|
| Results Dir = a PSF directory | a `.raw` **file** path | ngspice writes one file, not a directory |
| Emits OCEAN (`VT("/out")`) | emits xschem RPN (`v(out)`) | the evaluator already exists and speaks RPN; two syntaxes would mean two parsers |
| RF selectors live | RF selectors disabled | ngspice has no S-parameter analysis; the layout is kept because the grid's shape is the tool's identity |
| Errors say "expression error" | errors name the failing token (R607) | the original's worst failure mode |
| Stack is central in RPN mode only | same | inherited deliberately, not by accident |
