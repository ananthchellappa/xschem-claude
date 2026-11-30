# Calculator phase 0 — the skeleton and its dividers.
# Spec doc/claude/specs/calculator.md §4; plan doc/claude/calculator_batch/PLAN.md
# steps 0.1-0.10.
#
#   S1   calc::open builds .calc; a second call raises rather than duplicating
#        (spec R101)
#   S2   the menubar carries exactly the six reference cascades, every entry
#        disabled (phase 0 owns layout, not behaviour)
#   S3   the pane tree exists with the right classes and orientations
#   S4   every pane is a managed child of its panedwindow, with the -minsize
#        the plan specifies (landmine D3: a pane with no minsize collapses to
#        zero and cannot be dragged back)
#   S5   -stretch is applied where the plan says, when Tk supports it
#   S6   four sashes exist and report coordinates
#   S7   the status bar is NOT inside the panes — a status line that moved when
#        a sash dragged would be a bug
#   S8   a sash drag is captured by save_layout and reproduced by
#        restore_layout (the round trip that makes the layout persist)
#   S9   landmine D4: a saved coordinate that no longer fits the current window
#        is SKIPPED, not clamped — otherwise one small-screen session silently
#        rewrites the layout for every later one
#   S10  calc::close tears the window down and leaves nothing behind
#   S11  first-open sash proportions (not Tk's even split)
#   S12  landmine D6, forced deterministically rather than hoped for
#
# Phase 1a (item 1) adds:
#   S13  calc::color — the palette accessor.  Every role resolves, none to the
#        empty string, and each one equals the SIGNAL BROWSER's own definition
#        (ase::palette, or the startup option database for disabledfg) rather
#        than a copy of it.  Resolving the palette must also be a PURE READ:
#        it must not create ASE's fonts or change any other window's combobox.
#        Spec R113 as amended by RULING-1.
#   S14  the chrome actually wears it: toplevel, the five labelframes (panel
#        background + accent title), the panedwindows and the status bar — and
#        none of them is still the stock grey the user rejected
#   S15  the Results Dir row (W03-W05): the normative path .calc.res packed
#        INTO .calc.pw.sel and mapped, the readonly path entry, the
#        no-raw-loaded wording, the disabled Browse stub, the collapse toggle
#   S16  the status area (W32-W34) and calc::status's contract (R506-R509):
#        readonly + initially empty, prepend, the 50-entry cap dropping the
#        OLDEST, empty string clears without recording, no window is a silent
#        no-op, recall re-displays without re-recording
#
# Phase 1b (item 2) adds, and restates three phase-1a checks whose subject the
# filled panes changed (each marked ⚠ RESTATED where it stands):
#   S17  the 22-button selector grid (W06-W07, spec §5): the exact two rows in
#        three visual groups, the eight rendered-and-disabled ids (§1.2), their
#        tooltips, and that they cannot be armed by invoke OR by a click (R202)
#   S18  the mode strip (W08-W14): pick scope on ::calc::pickscope initially
#        off, Clip initially ON, the plot/evaluate/table buttons and the
#        destination combobox's three values
#   S19  the buffer (W15) and its toolbar (W16-W22): typing works, undo/redo
#        are created disabled, and no button touches the buffer or the stack
#   S20  the Stack (W23-W25): the labelframe, the listbox and the four side
#        buttons — all inert, all speaking
#   S21  what a cget cannot see: the FIRST-OPEN layout (every widget gets at
#        least the size it asked for; the buffer draws all four of its lines)
#        and the toplevel's own declared minimum (all 22 selectors still on
#        screen at it, and a window saved too small is corrected on reopen)
#
# Phase 1d (item 4) adds, and restates one phase-1a/1b check whose subject the
# last two filled panes removed (⚠ RESTATED, in place):
#   S22  the keypad (W29-W31): the twelve operator keys the crew ruled under
#        RULING-2 and NO digit key, the four user buttons, all inert and all
#        speaking, and the -minsize this item was sent to re-judge
#   S23  the function browser (W26-W28): the category combobox, the canvas
#        list in six column-major columns with a scrollbar that really scrolls,
#        the greyed N-route/out-of-scope entries (RULING-3), per-entry hover
#        help that does NOT flood the history, and repopulation on a switch
#   S24  the catalogue (R413, one table): arity, categories, the §3.2 token set
#        written out from the SPEC, every emitted token lexable, the audited
#        defects D1/D2/D3/D6, and no duplicate names
#
# Item 13 (the phase-1 eyeball punch-list) adds:
#   S25  the wheel scrolls under the POINTER, not only over a scrollbar: every
#        widget of all three scrollable regions is bound (the house walk,
#        xschem.tcl:1589, comboboxes excluded), each aimed at its own target
#        with Tk's own step; the gestures fire over a CHILD that is not the
#        target and has no wheel class binding of its own; direction, the
#        Shift horizontal axis, the <MouseWheel> arm, and that each binding
#        `break`s so one notch is not scrolled twice
#   S26  the Results Dir row answers about the result the USER is looking at:
#        a waveform viewer's context through the 0173 loan, with a refused
#        ticket skipped and the loan given back, and the label SAYS whose it
#        is. R705: nothing cached.
#        ⚠ RESTATED by results batch item 10 — it used to pin `self -> viewer
#        -> ase -> none`; the `self` arm was removed by the user (U6) and the
#        `ase` arm's derived-path source by crew ruling R502a, and the borrowed
#        read now asks `results::current` rather than `xschem raw rawfile`.
#        The reasons are at the head of the block itself.
#
# Results batch item 10 (doc/claude/results_batch/PLAN.md §1) adds, and restates
# three legs of S15 and one of S18 in place:
#   S27  the Results Dir row PICKS: ONE resolution feeds both the row and
#        Evaluate (U3/T-I), Evaluate with no result refuses in the ruled words
#        and does not offer to launch ASE-L (U7), a REFUSED loan is reported as
#        refused rather than as "no results" (T-J), the read is a loan that is
#        given back and the Calculator selects nothing (U8), and `Browse` is
#        permanently inert with the reason in the code (U9)
#
# Needs a DISPLAY (Tk widgets). Under Xvfb set GUI_GATE=0. Standalone:
#   ./src/xschem --pipe -q --nolog --script tests/headless/test_calc_skeleton.tcl

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc check_true {name cond} { check $name [expr {$cond ? 1 : 0}] 1 }

if {![info exists ::has_x] || [info commands winfo] eq {}} {
    puts "calc skeleton legs skipped (no DISPLAY)"
    puts "RESULT: ALL PASS (0 checks)"
    flush stdout
    exit 0
}

# --- THE SUITE'S OWN STALL BOUND (issue 1403) --------------------------------
# ⚠ THE GAP THIS CLOSES IS THE BARE SPELLING, NOT A DRIVER.  `run_suites.sh`
# wraps every arm in `timeout` and `t1_timeout` puts one on each of T1's four
# `exec` sites, so a run under either driver is already bounded.  The command a
# developer actually types,
#     ./src/xschem --pipe -q --nolog --script tests/headless/test_calc_skeleton.tcl
# is wrapped by nothing at all, and a suite that is wedged and a suite that is
# slow emit byte-identical output -- none.  Sourcing scratch.tcl arms `__wd_fire`
# (`XSCHEM_SUITE_WATCHDOG_MS`; 0 disables), which prints one line naming this
# file and the last output it saw, on BOTH streams, and leaves through the
# wrapped `exit` with 124 -- the code `run_suites.sh` already classifies as
# TIMEOUT and `t1_why` already scores as a counted FAIL saying TIMED OUT.  A
# stall therefore becomes a NAMED OUTCOME in every reader that already exists.
#
# ⚠ IT BOUNDS A `vwait`/`tkwait` HANG AND NOTHING ELSE.  A Tcl `after` timer
# fires only when the interpreter reaches the event loop, so a blocking `exec`
# and a busy Tcl loop are NOT caught; row W13 of test_suite_watchdog_1403.tcl
# pins that limitation by measurement, and for those two shapes the answer is
# still an external bound.  MEASURED against a copy of this file with a hang
# injected at this very point: a `vwait` on a variable nothing sets, and a real
# `grab set` + `tkwait window` modal, both leave through the watchdog with its
# line on both streams and no death marker; the busy loop and the blocking
# `exec` both had to be killed from outside, and the external signal took
# xschem's emergency-save path.  So this is a FLOOR under the unwrapped case,
# not a substitute for `run_suites.sh`.
#
# ⚠ WHY IT MATTERS FOR THIS FILE: the `tkwait` shape is what a modal argument
# dialog is, and this is one of the three suites that drive the Calculator's
# real widgets.  The bound goes in BEFORE such a dialog exists, because the
# first run that hangs is the one that costs a night.
#
# ⚠ AFTER THE NO-X GATE AND NOT BEFORE -- where test_calc_plot.tcl puts the same
# line.  Nothing above the gate can hang, so placing it here leaves the headless
# arm byte-identical and keeps scratch.tcl's `note:` line off it.  Nothing else
# scratch.tcl offers is taken: `test_scratch` is never called, so no directory
# is created, and `test_sim_registry_isolate` is opt-in.
source [file join [file dirname [info script]] scratch.tcl]
## The rc clause of a destination sentence names the rc FILE this launch read
## (::cli_opt_script, exported by C from --script -- this suite's own path
## under every driver). Pinned empty so those rows read `xschemrc`;
## test_ase_persist RC7/RC8 and test_calc_plot PL6 fence the named-file arm.
set ::cli_opt_script {}

if {[catch {

# ⚠ BEFORE THE CALCULATOR IS EVER OPENED, and before anything in this file has
# called ase::theme.  These two values are the baseline for S13's purity checks
# and they can only be taken here: ase::theme's side effects are one-way and
# permanent — it creates AseLabelFont/AseEntryFont/AseMonoFont and does a global
# `option add *TCombobox*Listbox.font AseEntryFont` (ase_window.tcl:159-171)
# which changes the dropdown font of EVERY ttk::combobox in xschem (33 call
# sites), including ones that already exist, because a popdown listbox is built
# lazily.  Reading a COLOUR must not do that, so calc::color goes through the
# side-effect-free ase::palette.  Taking the baseline after S1 would measure the
# leak as if it were the normal state.
# ⚠ .calccbprobe.cb's popdown is deliberately NOT materialised here.  The
# option database is consulted when the popdown LISTBOX is created, which ttk
# does lazily on the first post — so a combobox that already existed when the
# leak happened still flips.  Materialising it now would freeze its font and
# make S13's check on it vacuous.  .calccbprobe.ref is the throwaway that
# supplies the stock value.
proc cbfont {w} {
    if {[catch {[ttk::combobox::PopdownWindow $w].f.l cget -font} r]} { return "ERR:$r" }
    return $r
}
toplevel .calccbprobe
ttk::combobox .calccbprobe.cb  -values {aaa bbb}
ttk::combobox .calccbprobe.ref -values {aaa bbb}
set stock_cbfont [cbfont .calccbprobe.ref]
set ase_font_at_start [expr {[lsearch -exact [font names] AseEntryFont] >= 0}]

# --- S1 open / raise-or-open -------------------------------------------------
check "S1 open returns .calc"      [calc::open] .calc
update idletasks
check_true "S1 toplevel exists"    [winfo exists .calc]
check "S1 class"                   [winfo class .calc] Toplevel
check "S1 title"                   [wm title .calc] {xschem Calculator}
# R101: a second open must raise the existing window, not build a second one
set before [llength [winfo children .]]
check "S1 second open is raise"    [calc::open] .calc
check "S1 no duplicate toplevel"   [llength [winfo children .]] $before

# --- S2 menubar --------------------------------------------------------------
check_true "S2 menubar exists"     [winfo exists .calc.mbar]
check "S2 menu attached"           [.calc cget -menu] .calc.mbar
set labels {}
for {set i 0} {$i <= [.calc.mbar index end]} {incr i} {
    if {[.calc.mbar type $i] eq {cascade}} {
        lappend labels [.calc.mbar entrycget $i -label]
    }
}
check "S2 six cascades" $labels {File Tools View Options Constants Help}
set enabled 0
foreach sub {file tools view options constants help} {
    for {set i 0} {$i <= [.calc.mbar.$sub index end]} {incr i} {
        if {[.calc.mbar.$sub type $i] ne {separator}
            && [.calc.mbar.$sub entrycget $i -state] ne {disabled}} { incr enabled }
    }
}
check "S2 every entry disabled" $enabled 0

# --- S3 pane tree ------------------------------------------------------------
foreach {path cls} {
    .calc.pw          Panedwindow
    .calc.pw.sel      Labelframe
    .calc.pw.buf      Labelframe
    .calc.pw.stk      Labelframe
    .calc.pw.bot      Panedwindow
    .calc.pw.bot.fn   Labelframe
    .calc.pw.bot.pad  Labelframe
} {
    check "S3 $path class" [expr {[winfo exists $path] ? [winfo class $path] : {MISSING}}] $cls
}
check "S3 outer orient" [.calc.pw     cget -orient] vertical
check "S3 inner orient" [.calc.pw.bot cget -orient] horizontal

# --- S4 panes are managed, with their minsizes -------------------------------
check "S4 outer panes" [.calc.pw panes] \
    {.calc.pw.sel .calc.pw.buf .calc.pw.stk .calc.pw.bot}
check "S4 inner panes" [.calc.pw.bot panes] {.calc.pw.bot.fn .calc.pw.bot.pad}
# ⚠ .calc.pw.bot's number is 158, NOT phase 0's 140, and this is the second
# sanctioned amendment to a frozen phase-0 minsize (the first was the keypad
# pane, re-judged by item 4 and unchanged at 140). Filling the bottom pair took
# .calc.pw.bot's REQUESTED height from 67 to 158 while its -minsize stayed at
# the placeholder-era 140, so dragging the bottom sash to its own legal floor
# gave the pane 140 and clipped `user 3`/`user 4` by 3 px — a pane whose stated
# minimum hides a control, which is the exact thing landmine D3's -minsize
# exists to prevent. calc::apply_pane_minsize now raises the two panes item 4
# filled to what their contents request; 140 remains the FLOOR in build_panes
# and nothing can lower a minimum below it. The number below is the derived
# value at the shipped font — S22's leg carries the font-independent form
# (-minsize >= the pane's own requested size), which is what actually pins the
# rule.
foreach {pw pane min} {
    .calc.pw     .calc.pw.sel      120
    .calc.pw     .calc.pw.buf       70
    .calc.pw     .calc.pw.stk       80
    .calc.pw     .calc.pw.bot      158
    .calc.pw.bot .calc.pw.bot.fn   250
    .calc.pw.bot .calc.pw.bot.pad  140
} {
    check "S4 $pane -minsize" [$pw panecget $pane -minsize] $min
}

# --- S5 -stretch, where Tk has it -------------------------------------------
if {![catch {.calc.pw panecget .calc.pw.sel -stretch}]} {
    foreach {pw pane want} {
        .calc.pw     .calc.pw.sel     never
        .calc.pw     .calc.pw.buf     always
        .calc.pw     .calc.pw.stk     always
        .calc.pw     .calc.pw.bot     always
        .calc.pw.bot .calc.pw.bot.fn  always
        .calc.pw.bot .calc.pw.bot.pad never
    } {
        check "S5 $pane -stretch" [$pw panecget $pane -stretch] $want
    }
} else {
    puts "note: Tk without panedwindow -stretch; S5 skipped"
}

# --- S6 four sashes ----------------------------------------------------------
set nsash 0
foreach {pw n} {.calc.pw 3 .calc.pw.bot 1} {
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {$pw sash coord $i} c] && [llength $c] == 2} { incr nsash }
    }
}
check "S6 four sashes report coords" $nsash 4

# --- S7 the status bar is outside the panes ---------------------------------
check_true "S7 status exists"      [winfo exists .calc.status]
check "S7 status parent"           [winfo parent .calc.status] .calc
check_true "S7 status not a pane" \
    [expr {[lsearch -exact [.calc.pw panes] .calc.status] < 0}]

# --- S8 sash drag round trip -------------------------------------------------
# Make the window big enough that a moved sash is inside the D4 guard band.
wm geometry .calc 700x800
update idletasks
set c0 [.calc.pw sash coord 0]
set y0 [lindex $c0 1]
set target [expr {$y0 + 30}]
eval .calc.pw sash mark 0 $c0
eval .calc.pw sash dragto 0 [list [lindex $c0 0] $target]
update idletasks
set moved [lindex [.calc.pw sash coord 0] 1]
check_true "S8 sash actually moved" [expr {$moved != $y0}]
calc::save_layout
check "S8 save_layout captured it" $calc::sash(.calc.pw,0) $moved
# put it back, then restore and confirm the saved value returns
eval .calc.pw sash mark 0 [.calc.pw sash coord 0]
eval .calc.pw sash dragto 0 [list [lindex $c0 0] $y0]
update idletasks
check_true "S8 sash reset"          [expr {[lindex [.calc.pw sash coord 0] 1] == $y0}]
calc::restore_layout
update idletasks
check "S8 restore_layout reproduced it" [lindex [.calc.pw sash coord 0] 1] $moved

# --- S9 landmine D4: an unfittable saved value is skipped, not clamped -------
# Poison the saved coordinate with a value from an imaginary tall window. A
# clamping restore would silently rewrite the layout; the contract is to leave
# Tk's own distribution alone for that sash.
set keep $calc::sash(.calc.pw,0)
set calc::sash(.calc.pw,0) 100000
set before_y [lindex [.calc.pw sash coord 0] 1]
calc::restore_layout
update idletasks
check "S9 oversize saved sash ignored" [lindex [.calc.pw sash coord 0] 1] $before_y
set calc::sash(.calc.pw,0) -5
calc::restore_layout
update idletasks
check "S9 negative saved sash ignored" [lindex [.calc.pw sash coord 0] 1] $before_y
set calc::sash(.calc.pw,0) $keep

# --- S10 close ---------------------------------------------------------------
calc::close
update idletasks
check_true "S10 toplevel gone"   [expr {![winfo exists .calc]}]
check_true "S10 reopens cleanly" [expr {[calc::open] eq {.calc}}]

# --- S11 first-open proportions ---------------------------------------------
# With nothing saved, the panes must open in the reference proportions, not
# Tk's even split. Clearing the saved array is what a first-ever open looks
# like from restore_layout's point of view.
wm geometry .calc 700x800
update idletasks
array unset ::calc::sash
calc::restore_layout
update idletasks
set H [winfo height .calc.pw]
set y0 [lindex [.calc.pw sash coord 0] 1]
check_true "S11 default sash0 near 21% of $H" [expr {abs($y0 - 0.21 * $H) < 14}]
set y2 [lindex [.calc.pw sash coord 2] 1]
check_true "S11 default sash2 near 64% of $H" [expr {abs($y2 - 0.64 * $H) < 14}]
set W  [winfo width .calc.pw.bot]
set x0 [lindex [.calc.pw.bot sash coord 0] 0]
check_true "S11 default bot sash near 78% of $W" [expr {abs($x0 - 0.78 * $W) < 14}]
# and an even split would have failed those, so assert the negative too
check_true "S11 not an even split" [expr {abs($y0 - $H / 4.0) > 20}]

# --- S12 landmine D6, forced rather than hoped for ---------------------------
# The clobber needs a save_layout to run INSIDE a restore. Who delivers that
# depends entirely on the display: on :0 the window manager's Configure traffic
# does it (measured: save_layout is entered twice per restore_layout), while
# under Xvfb it is zero — with or without openbox, because openbox reparents and
# honours iconify but does not generate WSLg's extra asynchronous Configures.
# So the environment cannot be trusted to produce the race, and a guard that is
# only exercised on one developer's display is not covered at all.
#
# Force it instead: wrap the restore body so a real save_layout attempt lands
# while calc::restoring is set — precisely what a mid-restore Configure does —
# and assert the restore still applies the value it was asked to apply.
wm geometry .calc 700x800
update idletasks
set c0     [.calc.pw sash coord 0]
set y0     [lindex $c0 1]
set target [expr {$y0 + 30}]
eval .calc.pw sash mark 0 $c0
eval .calc.pw sash dragto 0 [list [lindex $c0 0] $target]
update idletasks
calc::save_layout
set saved $::calc::sash(.calc.pw,0)
check_true "S12 fixture: sash moved and captured" [expr {$saved != $y0}]
# put the sash back, so a restore that does nothing is visibly distinguishable
eval .calc.pw sash mark 0 [.calc.pw sash coord 0]
eval .calc.pw sash dragto 0 [list [lindex $c0 0] $y0]
update idletasks

rename calc::restore_layout_body calc::_s12_orig_body
proc calc::restore_layout_body {} {
    calc::save_layout          ;# the mid-restore <Configure>, made deterministic
    calc::_s12_orig_body
}
set s12err [catch {calc::restore_layout} s12msg]
rename calc::restore_layout_body {}
rename calc::_s12_orig_body calc::restore_layout_body
update idletasks
check "S12 restore survived a mid-restore save (no error)" $s12err 0
check "S12 mid-restore save did not clobber" [lindex [.calc.pw sash coord 0] 1] $saved

calc::close

# =============================================================================
# PHASE 1a
# =============================================================================

# error-guarded call: a sabotage that makes the code under test THROW would
# otherwise hit the outer catch and delete every remaining check
proc pcall {args} { if {[catch {uplevel 1 $args} r]} { return "ERR:$r" } ; return $r }

# ⚠⚠ WHAT THE TOOL SAID IS NO LONGER WHAT THE WIDGET HOLDS, AND SEVERAL ROWS
# BELOW USED TO READ THE WIDGET FOR BOTH.  `.calc.status.msg` is an Entry with a
# finite width and no way of saying so, so `calc::status` now writes
# `calc::status_fit` of its sentence -- middle-elided, with a marker -- and keeps
# the sentence AS COMPOSED in the history (R509), which is also what it returns.
# So a row asserting WHICH sentence was said reads the history through this proc;
# a row asserting what the user SEES reads the widget; and band S28/8 is the one
# place that asserts the two agree through `calc::status_fit`, over a derived
# population.  Before the budget existed the widget was both, which is why the
# repaired rows used to read it -- and why each of them now carries a `spoke` leg
# as well, so a gesture that said NOTHING cannot pass on a stale history entry.
proc s_said {} {
    set h [pcall calc::status_history]
    if {[string match ERR:* $h]} { return $h }
    return [lindex $h 0]
}
# `fitted` / `RAW` / `SILENT`: the widget holds the fitted form of what was said,
# and it is not empty.
proc s_shows {} {
    set w [pcall .calc.status.msg get]
    if {$w eq {}} { return SILENT }
    if {$w ne [pcall calc::status_fit [s_said]]} { return RAW }
    return fitted
}

# ⚠ A TK BUTTON UNDER THE POINTER READS BACK `active`, NOT `normal` — FIXER
# ROUND, results batch item 10 (2026-08-20). `-state active` is Tk's HOVER
# state (set by the class <Enter> binding), not a widget-state defect, and on
# the dev display :99 the pointer stays wherever the PREVIOUS suite left it. A
# reviewer measured it deterministically 3/3: after
# `run_suites.sh test_results_dialog test_waves_gate test_results_select
# test_wave_viewer` the pointer sat at (1309,463) and `S17 exactly the 7 RF ids
# and mp are disabled` reported `{var=active}`; warping the pointer to (6,340)
# and re-running the SAME unmodified file gave ALL PASS. It reds at HEAD too
# (with `{vt=active}`), so it is not this item's edit — but a check whose
# PASS/FAIL depends on where the mouse happens to sit is not evidence, and it
# is not on the batch's known-flake list.
#
# So every sweep that asks "is this button enabled?" asks it through here.
# `disabled` is unaffected (Tk never makes a disabled widget active), so the
# only thing collapsed is the enabled/hovered distinction — which no check in
# this file is about.
# a dict read that cannot ABORT the file. `dict get` on a key the code under
# test never wrote THROWS, which would hit the outer catch and delete every
# remaining check — so the reviewer's own sabotage recipe for the slot-identity
# legs ("make the key not exist") would have been unreadable. It must red the
# check that asked for the key, and nothing else.
proc dg {d k} { if {[catch {dict get $d $k} v]} { return NO-SUCH-KEY } ; return $v }

proc btnstate {w} {
    set st [pcall $w cget -state]
    if {$st eq {active}} { return normal }
    return $st
}

# --- S13 the palette accessor (spec R113 / RULING-1) -------------------------
# .calc does not exist here (S12 closed it), which is deliberate: the palette
# must resolve without a window, and R508's no-window no-op is testable now.
check_true "S13 no window open" [expr {![winfo exists .calc]}]

# The purity baseline was taken at the top of this file, before S1 opened the
# Calculator for the first time — see the note there.  S1-S12 have since opened
# and closed the window twelve times over, which is precisely the exposure this
# guards: one open must not have imposed ASE's fonts on the application.
check_true "S13 no ASE font existed before the Calculator was opened" \
    [expr {!$ase_font_at_start}]
check_true "S13 opening the Calculator created no ASE font" \
    [expr {[lsearch -exact [font names] AseEntryFont] < 0}]

set roles [pcall calc::color_roles]
check "S13 roles" $roles {window panel header field accent fieldfg selectbg selectfg disabledfg}
set empties {}
foreach r $roles {
    set v [pcall calc::color $r]
    if {$v eq {} || [string match ERR:* $v]} { lappend empties $r }
}
check "S13 every role resolves non-empty" $empties {}
# a typo must not silently paint a widget stock grey
check_true "S13 unknown role errors, a known one does not" \
    [expr {![string match ERR:* [pcall calc::color panel]]
           && [string match ERR:* [pcall calc::color nosuchrole]]}]

# Resolving the whole palette must also have created nothing and changed
# nothing outside this window — for a combobox that existed before the
# Calculator did, and for one created after it.
check_true "S13 the stock dropdown font was readable at baseline" \
    [expr {$stock_cbfont ne {} && ![string match ERR:* $stock_cbfont]}]
check "S13 a combobox that predates the Calculator keeps its dropdown font" \
    [cbfont .calccbprobe.cb] $stock_cbfont
pcall ttk::combobox .calccbprobe.cb2 -values {aaa bbb}
check "S13 a combobox created after it keeps the stock dropdown font" \
    [cbfont .calccbprobe.cb2] $stock_cbfont

# Each role is READ BACK from the signal browser's own definition. These are
# not "the same literal" checks: if ase::palette moves, both sides move
# together and these stay green; if calc::color ever hardcodes a value, they go
# red the moment the browser changes. (RULING-1: reuse the variables.)
#
# ⚠ ase::palette, NOT ase::theme, and NOT `ttk::style lookup Ase.Treeview ...`.
# `lookup` falls through the style name chain to ttk's ROOT style when the
# named style does not set the option, so the three roles that used it were
# reading the ambient ttk theme and `ttk::style lookup NoSuchStyle.Treeview
# -foreground` returned the very same value — a check comparing the two sides
# could not tell the browser's palette from a style that does not exist. The
# "not the ambient ttk default" checks below are the positive control for that.
check "S13 window  = ase::palette panel"  [pcall calc::color window] [pcall ase::palette panel]
check "S13 panel   = ase::palette panel"  [pcall calc::color panel]  [pcall ase::palette panel]
check "S13 header  = ase::palette header" [pcall calc::color header] [pcall ase::palette header]
check "S13 field   = ase::palette table"  [pcall calc::color field]  [pcall ase::palette table]
check "S13 accent  = ase::palette accent" [pcall calc::color accent] [pcall ase::palette accent]
check "S13 fieldfg  = ase::palette fieldfg"  [pcall calc::color fieldfg]  [pcall ase::palette fieldfg]
check "S13 selectbg = ase::palette selectbg" [pcall calc::color selectbg] [pcall ase::palette selectbg]
check "S13 selectfg = ase::palette selectfg" [pcall calc::color selectfg] [pcall ase::palette selectfg]
check "S13 disabledfg = option db disabledForeground" [pcall calc::color disabledfg] \
    [option get . disabledForeground DisabledForeground]

# A role must come from a source that EXISTS. Every role above is read through
# one script; break the source and the role must throw, not quietly substitute
# a plausible literal that renders like the real thing and then never tracks the
# palette again. (The old code had a fallback column for exactly these nine.)
# ⚠ Value equality cannot pin the SOURCE, and it is worth being explicit about
# why. ase::palette's selectbg is the same #4a6984 that ttk's stock Treeview
# map supplies, so re-pointing that role at
# `ttk::style lookup NoSuchBrowser.Treeview -background selected` — a style name
# that does not exist — yields the identical value and every value check above
# stays green (measured: ALL PASS). That is not a hypothetical: it is how the
# three tree-derived roles were written before this suite grew this check, and
# it meant "comes from the signal browser" was untested for a third of the
# palette. So pin the source text: the browser's palette for eight roles, the
# startup option database for disabledfg, and nothing else — no literal, no
# style lookup, no second palette.
set badsrc {}
set srcs [pcall calc::color_sources]
foreach {role src} $srcs {
    if {$role eq {disabledfg}} {
        if {$src ne {option get . disabledForeground DisabledForeground}} {
            lappend badsrc $role
        }
    } elseif {![regexp {^ase::palette [a-z]+$} $src]} {
        lappend badsrc $role
    }
}
check "S13 every role reads the browser's palette, and nothing else" $badsrc {}
check "S13 every role has a source" [lsort [dict keys $srcs]] [lsort $roles]

set defaulted {}
if {[catch {rename ::ase::palette ::calc_test_real_palette}]} {
    set defaulted NO-ase::palette-TO-REMOVE
} else {
    foreach r $roles {
        if {![string match ERR:* [pcall calc::color $r]]} { lappend defaulted $r }
    }
    catch {rename ::calc_test_real_palette ::ase::palette}
}
check "S13 a role with no source throws, it does not default" $defaulted {}
check "S13 the palette resolves again once the source is back" \
    [pcall calc::color accent] [pcall ase::palette accent]

# The accent is the browser's dark red and NOT a literal typed here: assert it
# is what ase::palette says, and separately that it is not the stock foreground.
check_true "S13 accent is the browser's red, not the stock foreground" \
    [expr {[pcall calc::color accent] eq [pcall ase::palette accent]
           && [pcall calc::color accent] ne [option get . foreground Foreground]}]
# ...and the three roles that used to fall through to ttk's own Treeview
# defaults are now the browser's, i.e. ase::theme APPLIES them to Ase.Treeview.
# Without this the browser is not the source, only the name of one.
pcall ase::theme
proc mapval {style opt state} {
    set m [pcall ttk::style map $style $opt]
    if {[string match ERR:* $m] || [llength $m] % 2} { return MAP-UNREADABLE }
    if {![dict exists $m $state]} { return NO-SUCH-STATE }
    return [dict get $m $state]
}
check "S13 the browser applies fieldfg to its own tree style" \
    [pcall ttk::style configure Ase.Treeview -foreground] [pcall ase::palette fieldfg]
check "S13 the browser applies selectbg to its own tree style" \
    [mapval Ase.Treeview -background selected] [pcall ase::palette selectbg]
check "S13 the browser applies selectfg to its own tree style" \
    [mapval Ase.Treeview -foreground selected] [pcall ase::palette selectfg]
# ...and the `disabled` half of that map survived being declared (ttk::style map
# REPLACES a style's map, it does not merge into it), so browser trees still
# grey out. Note `dict get` on an absent key THROWS, so a naive
# `... ne {}` reads the error string as "present" and passes — mapval names it.
check "S13 the tree style kept its disabled foreground" \
    [mapval Ase.Treeview -foreground disabled] \
    [pcall ase::palette disabledfg]
check "S13 the tree style kept its disabled background" \
    [mapval Ase.Treeview -background disabled] \
    [pcall ase::palette disabledbg]

# The point of RULING-1 was that phase 0 was default grey. Pin the departure:
# a freshly built labelframe with no palette is the grey the user rejected, and
# the panel role must not be it.
labelframe .calcstockprobe
set stockbg [.calcstockprobe cget -background]
set stockfg [.calcstockprobe cget -foreground]
destroy .calcstockprobe
check_true "S13 panel is the browser's, and differs from stock grey" \
    [expr {[pcall calc::color panel] eq [pcall ase::theme panel]
           && [pcall calc::color panel] ne $stockbg}]
check_true "S13 field is the browser's, and differs from stock grey" \
    [expr {[pcall calc::color field] eq [pcall ase::theme table]
           && [pcall calc::color field] ne $stockbg}]

# R508, before any window exists at all
check "S13 status with no window is a no-op" [pcall calc::status {before the window}] {}
check "S13 no window records nothing"        [pcall calc::status_history] {}
# R508 also names `--nogui`, where the `winfo` COMMAND does not exist at all.
# This suite always runs under Tk, so that branch is never entered by accident;
# force it. (Measured: deleting the guard left the suite ALL PASS.)
set nogui_ret NO-winfo-TO-REMOVE ; set nogui_hist NO-winfo-TO-REMOVE
if {![catch {rename ::winfo ::calc_test_real_winfo}]} {
    set nogui_ret  [pcall calc::status {a line with no Tk at all}]
    set nogui_hist [pcall calc::status_history]
    catch {rename ::calc_test_real_winfo ::winfo}
}
check "S13 no winfo command is a silent no-op" $nogui_ret  {}
check "S13 no winfo command records nothing"   $nogui_hist {}

# --- S14 the chrome wears the palette ---------------------------------------
# The roles are resolved ONCE, through pcall, into locals: a sabotage that
# makes calc::color throw would otherwise take the outer catch and silently
# delete every check below it (the wvbs_common.tcl:84 rule).
foreach r [list window panel header field fieldfg accent disabledfg \
                selectbg selectfg] {
    set c_$r [pcall calc::color $r]
}
check "S14 open returns .calc" [calc::open] .calc
update idletasks
check "S14 toplevel background" [pcall .calc cget -background] $c_window
foreach lf {.calc.pw.sel .calc.pw.buf .calc.pw.stk .calc.pw.bot.fn .calc.pw.bot.pad} {
    check "S14 $lf background" [pcall $lf cget -background] $c_panel
    # the "coloured accent on panel headers" of the reference screenshot: a
    # labelframe's title text, coloured the way ase::ui::apply_theme colours a
    # Labelframe (ase_window.tcl:195-197)
    check "S14 $lf title accent" [pcall $lf cget -foreground] $c_accent
    check_true "S14 $lf is not stock grey" \
        [expr {[pcall $lf cget -background] ne $stockbg
               && [pcall $lf cget -foreground] ne $stockfg}]
}
# ...and the hint INSIDE it, in every pane THAT STILL HAS ONE. Sampling one
# pane let four panes revert to a literal with the suite green.
#
# ⚠ RESTATED by item 2 (phase 1b), and again by item 4 (phase 1d) — and the
# subject is now GONE, which is why the two per-pane colour checks went with it
# rather than being renumbered around. A placeholder hint is what a pane shows
# INSTEAD of its contents; item 2 filled Selectors, Buffer and Stack, item 4
# filled Functions and Keypad, so no pane has one left and `calc::placeholder`
# itself is deleted. What survives is the half that still has teeth: NO pane may
# carry a hint, which is what stops "filled" from meaning "drawn on top of the
# old placeholder" — the muted-colour checks could only ever have covered a
# widget the window no longer builds.
set leftover {}
foreach lf {.calc.pw.sel .calc.pw.buf .calc.pw.stk .calc.pw.bot.fn .calc.pw.bot.pad} {
    if {[winfo exists $lf.hint]} { lappend leftover $lf }
}
check "S14 a filled pane keeps no placeholder hint" $leftover {}
check "S14 the placeholder proc is gone with its last caller" \
    [expr {[llength [info procs ::calc::placeholder]] ? {STILL-THERE} : {gone}}] gone
# ⚠ ...and every pane still SAYS what it is. Nothing asserted the pane
# captions, so filling a pane could take its title with it — the mirror image
# of the "no second title" check S20 adds for .calc.pw.stk, and measured: with
# `calc::panelframe .calc.pw.sel {}` / `.calc.pw.buf {}` the suite stayed ALL
# PASS with two panes silently uncaptioned. .calc.pw.stk's empty title is the
# crew's item-2 ruling and is pinned here from the positive side too.
set panetitles {}
foreach lf {.calc.pw.sel .calc.pw.buf .calc.pw.stk .calc.pw.bot.fn .calc.pw.bot.pad} {
    lappend panetitles [pcall $lf cget -text]
}
check "S14 the five panes carry their captions" $panetitles \
    {Selectors Buffer {} Functions Keypad}
check "S14 outer panedwindow background" [pcall .calc.pw     cget -background] $c_panel
check "S14 inner panedwindow background" [pcall .calc.pw.bot cget -background] $c_panel
check "S14 status bar background"        [pcall .calc.status cget -background] $c_panel

# The MENUBAR, which had no coverage at all: it can revert to stock grey80 —
# the "visible seam" the code comment says it exists to prevent — with every
# other check green. And a background from the palette with a foreground from
# the startup option database is a legibility BUG, not a half-fix: under
# dark_gui_colorscheme the option database says white, which is invisible on
# this window's light bar. Both halves, on the bar and on all six cascades.
check "S14 menubar background"        [pcall .calc.mbar cget -background] $c_panel
check "S14 menubar foreground"        [pcall .calc.mbar cget -foreground] $c_fieldfg
check "S14 menubar active background" [pcall .calc.mbar cget -activebackground] $c_header
check "S14 menubar active foreground" [pcall .calc.mbar cget -activeforeground] $c_fieldfg
check_true "S14 menubar is not stock grey" \
    [expr {[pcall .calc.mbar cget -background] ne $stockbg}]
set mbadbg {}; set mbadfg {}
foreach sub {file tools view options constants help} {
    if {[pcall .calc.mbar.$sub cget -background] ne $c_panel} { lappend mbadbg $sub }
    if {[pcall .calc.mbar.$sub cget -foreground] ne $c_fieldfg} { lappend mbadfg $sub }
    if {[pcall .calc.mbar.$sub cget -activeforeground] ne $c_fieldfg} { lappend mbadfg $sub! }
}
check "S14 every cascade takes the panel background" $mbadbg {}
check "S14 every cascade takes a palette foreground" $mbadfg {}

# --- S15 the Results Dir row (W03-W05) ---------------------------------------
check "S15 .calc.res class" \
    [expr {[winfo exists .calc.res] ? [winfo class .calc.res] : {MISSING}}] Frame
# W03's path is normative: a CHILD of .calc, not of the pane it is drawn in
check "S15 .calc.res parent is .calc" [pcall winfo parent .calc.res] .calc
# ...and plan 1.1 puts it inside the Selectors pane, above where the selector
# grid lands in item 2. pack -in does both; the ORDER is the assertion.
# ⚠ RESTATED by item 2: the selector grid and the mode strip have landed, so
# the pane's slaves are the three rows of the reference in reading order and
# the placeholder hint is gone. The assertion is unchanged in kind — the
# Results Dir row is still FIRST — and it is now also what pins the grid above
# the mode strip.
check "S15 packed into the Selectors pane, first" \
    [pcall pack slaves .calc.pw.sel] {.calc.res .calc.sel .calc.mode}
# mapped at all: catches "never packed"
check_true "S15 row is mapped" \
    [expr {[winfo exists .calc.res] && [winfo ismapped .calc.res]}]
# ⚠ ...and `winfo ismapped` is ALL that check does. It returns 1 for a widget
# that is mapped and completely OBSCURED, so it cannot see the landmine it was
# once advertised to guard: a widget packed into a non-parent maps BEHIND its
# siblings unless it was created after them, and changing `raise .calc.res` to
# `lower .calc.res` made the whole Results Dir row invisible behind .calc.pw
# with the suite at ALL PASS (measured, 144 checks). These two see it.
#
# `winfo children` is documented as bottom-to-top STACKING order, so the row
# must come after the panedwindow it is drawn on top of.
set kids [pcall winfo children .calc]
check_true "S15 row stacks above the panedwindow" \
    [expr {[lsearch -exact $kids .calc.res] > [lsearch -exact $kids .calc.pw]
           && [lsearch -exact $kids .calc.res] >= 0}]
# ...and the pixel-level version of the same thing: whatever is drawn at the
# row's own centre must BE the row. (Returns .calc.pw.sel when it is lowered.)
update
set resat NO-ROW
catch {
    set rescx [expr {[winfo rootx .calc.res] + [winfo width  .calc.res] / 2}]
    set rescy [expr {[winfo rooty .calc.res] + [winfo height .calc.res] / 2}]
    set resat [winfo containing $rescx $rescy]
}
check_true "S15 row is the topmost widget at its own centre" \
    [expr {$resat eq {.calc.res} || [string match {.calc.res.*} $resat]}]
# ⚠ RESTATED by item 2: the thing the row must sit above used to be the pane's
# placeholder hint and is now the selector grid that replaced it.
check_true "S15 row sits at the top of the pane" \
    [expr {[winfo exists .calc.res] && [winfo exists .calc.sel]
           && [winfo rooty .calc.res] < [winfo rooty .calc.sel]}]

foreach {path cls} {
    .calc.res.tog    Button
    .calc.res.lab    Label
    .calc.res.path   Entry
    .calc.res.browse Button
} {
    check "S15 $path class" \
        [expr {[winfo exists $path] ? [winfo class $path] : {MISSING}}] $cls
}
check "S15 label text"       [pcall .calc.res.lab cget -text] {Results Dir:}
check "S15 path is readonly" [pcall .calc.res.path cget -state] readonly
check "S15 path field colour" [pcall .calc.res.path cget -readonlybackground] $c_field
check "S15 row background"    [pcall .calc.res cget -background] $c_panel
# ...and the row's OWN CHILDREN, which had no coverage: all three could revert
# to stock grey80 controls inside an #f2f2f2 row with the suite green.
check "S15 toggle background"        [pcall .calc.res.tog cget -background] $c_panel
check "S15 toggle wears the accent"  [pcall .calc.res.tog cget -foreground] $c_accent
check "S15 toggle keeps it on hover" [pcall .calc.res.tog cget -activeforeground] $c_accent
check "S15 toggle hover background"  [pcall .calc.res.tog cget -activebackground] $c_header
check "S15 label background"         [pcall .calc.res.lab cget -background] $c_panel
check "S15 label foreground"         [pcall .calc.res.lab cget -foreground] $c_fieldfg
check "S15 Browse background"        [pcall .calc.res.browse cget -background] $c_panel
check "S15 Browse disabled text is the muted role" \
    [pcall .calc.res.browse cget -disabledforeground] $c_disabledfg
check "S15 Browse has a palette foreground for when it is enabled" \
    [pcall .calc.res.browse cget -foreground] $c_fieldfg
# ⚠ "not $stockbg" is true of an error string too, so a missing widget would
# pass this. Collect what each one actually reports and demand a real colour.
set rowbgs {}
foreach w {.calc.res.tog .calc.res.lab .calc.res.browse} {
    set b [pcall $w cget -background]
    if {$b eq $stockbg || $b eq {} || [string match ERR:* $b]} { lappend rowbgs $w=$b }
}
check "S15 no control in the row is still stock grey" $rowbgs {}
# W05's Browse is a later item: present, so the row has its final shape, and
# disabled, so it cannot be pressed
check "S15 Browse stub disabled" [pcall .calc.res.browse cget -state] disabled

# no raw loaded: the entry must SAY so, not sit empty and not throw
check "S15 entry says no raw is loaded" [pcall .calc.res.path get] {(no raw file loaded)}
check_true "S15 entry reads as a sentence, not empty" \
    [expr {[set t [pcall .calc.res.path get]] ne {}
           && ![string match ERR:* $t] && [string match {*no raw*} $t]}]

# ⚠⚠ RESTATED, RESULTS BATCH ITEM 10 (U6) — SAME SUBJECT, OPPOSITE EXPECTATION.
# These legs used to shim `xschem raw rawfile` and assert the row showed the
# path: they pinned the `self` arm. The user removed that arm ENTIRELY on
# 2026-08-18 (doc/claude/specs/results_selection.md §17 decision 6, U6): the
# Calculator reads the ASE-L session's result and nothing else, and must never
# evaluate against a raw that a legacy path — the Waves menu, a graph rect's
# `autoload=`, `raw_read_from_attr` — dropped into a SCHEMATIC window's context.
# `calc::results_path`, which was that arm's reader, went with it.
#
# The subject is unchanged (what the row says while a raw IS loaded in THIS
# context) and the expectation is now the opposite, so the leg carries its own
# positive evidence in the same assertion: the shim really answers, and the row
# still refuses to use it. A `results_source` that quietly kept the self arm
# reds this, and so does one that lost the ability to see a raw at all.
check "S15 the self-arm reader is gone (U6)" [pcall info procs ::calc::results_path] {}
set shimerr [catch {
    rename ::xschem ::calc_test_real_xschem
    proc ::xschem {args} {
        if {[lrange $args 0 1] eq {raw rawfile}} { return {/tmp/calc test/sim.raw} }
        return [uplevel 1 [linsert $args 0 ::calc_test_real_xschem]]
    }
    calc::results_refresh
} shimmsg]
set shown [pcall .calc.res.path get]
set shimlive [pcall xschem raw rawfile]
set shimsrc [pcall calc::results_source]
catch {rename ::xschem {}}
catch {rename ::calc_test_real_xschem ::xschem}
check "S15 shim installed cleanly"       $shimerr 0
check "S15 a raw in THIS window's context is not what the row names (U6)" \
    [list $shimlive $shown $shimsrc] \
    {{/tmp/calc test/sim.raw} {(no raw file loaded)} {none {} {} {} {}}}
# the shim WAS live (it answered) and is gone again: with no raw loaded the
# real command throws (scheduler.c:10462) while other verbs still answer
check_true "S15 shim was live and is now gone" \
    [expr {$shimlive eq {/tmp/calc test/sim.raw}
           && ![string match ERR:* [pcall xschem get current_win_path]]
           && [string match ERR:* [pcall xschem raw rawfile]]}]
pcall calc::results_refresh
check "S15 refresh back to no-raw wording" [pcall .calc.res.path get] {(no raw file loaded)}

# the collapse toggle is layout, so it works now
check "S15 collapse hides all but the toggle" [pcall calc::res_toggle] 1
check "S15 collapsed slaves" [pcall pack slaves .calc.res] {.calc.res.tog}
check "S15 collapsed toggle relabelled" [pcall .calc.res.tog cget -text] {>}
check "S15 expand restores the row" [pcall calc::res_toggle] 0
check "S15 expanded slaves" [pcall pack slaves .calc.res] \
    {.calc.res.tog .calc.res.lab .calc.res.browse .calc.res.path}
check "S15 expanded toggle relabelled back" [pcall .calc.res.tog cget -text] {v}

# --- S16 the status area and calc::status's contract (R506-R509) -------------
# a fresh window starts silent (R508: the history belongs to the window)
check "S16 msg class"     [expr {[winfo exists .calc.status.msg] ? [winfo class .calc.status.msg] : {MISSING}}] Entry
check "S16 msg readonly"  [pcall .calc.status.msg cget -state] readonly
check "S16 hist class"    [expr {[winfo exists .calc.status.hist] ? [winfo class .calc.status.hist] : {MISSING}}] TCombobox
check "S16 hist readonly" [pcall .calc.status.hist cget -state] readonly
check "S16 field colour"  [pcall .calc.status.msg cget -readonlybackground] $c_field
# the collapse toggle above wrote two lines; clear them so the contract legs
# start from a known state, the way a fresh window does
set ::calc::statushist {}
pcall calc::status {}
check "S16 msg starts empty"  [pcall .calc.status.msg get] {}
check "S16 history starts empty" [pcall calc::status_history] {}

check "S16 status returns what it wrote" [pcall calc::status {first line}] {first line}
check "S16 msg shows it"      [pcall .calc.status.msg get] {first line}
check "S16 history has it"    [pcall calc::status_history] [list {first line}]
pcall calc::status {second line}
# R509: NEWEST FIRST. The order is the whole point of a history dropdown.
check "S16 newest first"      [pcall calc::status_history] {{second line} {first line}}
check "S16 dropdown reveals the history" [pcall .calc.status.hist cget -values] \
    {{second line} {first line}}

# W34 says the dropdown REVEALS the messages, and `cget -values` is the
# widget's DATA, not what the dropdown shows. ttk sizes the popdown to the
# combobox's own pixel width and this combobox is deliberately 2 characters
# wide, so with no -postoffset the popdown was 35 px and revealed `Buf`, `Plo`,
# `Eva`. Post it for real and measure the list.
pcall calc::status {Evaluate: expected a number, got the empty string}
pcall calc::status {Plot: no raw file loaded}
set longest {}
foreach v [pcall .calc.status.hist cget -values] {
    if {[string length $v] > [string length $longest]} { set longest $v }
}
set pdw 0; set pdlb {}
set posterr [catch {
    set pd [ttk::combobox::PopdownWindow .calc.status.hist]
    ttk::combobox::Post .calc.status.hist
    update idletasks
    set pdlb $pd.f.l
    set pdw [winfo width $pdlb]
} postmsg]
set needpx [expr {$posterr ? 0 : [font measure [$pdlb cget -font] $longest]}]
catch {ttk::combobox::Unpost .calc.status.hist}
update idletasks
set histpx 0
catch {set histpx [winfo width .calc.status.hist]}
check "S16 the dropdown posts" $posterr 0
check_true "S16 the dropdown is wider than the button that opens it" \
    [expr {$histpx > 0 && $pdw > 4 * $histpx}]
check_true "S16 the dropdown is wide enough to read the longest message" \
    [expr {$needpx > 0 && $pdw >= $needpx}]
# ...and put the history back where the contract legs below expect to find it
set ::calc::statushist [list {second line} {first line}]
pcall .calc.status.hist configure -values $::calc::statushist
# R507: the empty string clears and records nothing
check "S16 empty string returns {}" [pcall calc::status {}] {}
check "S16 empty string cleared the field" [pcall .calc.status.msg get] {}
check "S16 empty string recorded nothing"  [llength [pcall calc::status_history]] 2
# R509: consecutive duplicates are KEPT (two identical lines mean it happened
# twice; ciw_history dedupes because it recalls commands, this does not)
pcall calc::status {twice}
pcall calc::status {twice}
check "S16 duplicates are kept" [lrange [pcall calc::status_history] 0 1] {twice twice}

# R509: the cap is 50 and the OLDEST goes
set ::calc::statushist {}
for {set i 1} {$i <= 60} {incr i} { pcall calc::status "m$i" }
check "S16 capped at 50"        [llength [pcall calc::status_history]] 50
check "S16 newest kept"         [lindex [pcall calc::status_history] 0] m60
check "S16 oldest dropped"      [lindex [pcall calc::status_history] end] m11
check "S16 dropdown capped too" [llength [pcall .calc.status.hist cget -values]] 50

# W34 recall: re-display, do NOT re-record.
# ⚠ The length is NOT the assertion: re-recording at the cap pushes the tail
# out and leaves the length at 50, so a length check stays green over exactly
# the bug it is aimed at (measured — sabotage 8). Compare the whole list.
#
# ⚠ AND the snapshot must be REAL. Comparing [calc::status_history] against a
# $histbefore that is also [calc::status_history] passes vacuously when the proc
# does not exist — both sides become the same "ERR:invalid command name" string
# — which is exactly how this check passed against HEAD's calculator.tcl with
# the whole feature absent. The positive control below fails in that case, and
# the comparison substitutes a value that cannot match.
set histbefore [pcall calc::status_history]
check_true "S16 the pre-recall snapshot is a real 50-entry history" \
    [expr {![string match ERR:* $histbefore] && [llength $histbefore] == 50
           && [lindex $histbefore 0] eq {m60}}]
pcall .calc.status.hist set m20
pcall event generate .calc.status.hist <<ComboboxSelected>>
update idletasks
check "S16 recall re-displays"        [pcall .calc.status.msg get] m20
check "S16 recall recorded nothing" \
    [expr {[string match ERR:* $histbefore] ? {NO-SNAPSHOT-TO-COMPARE}
                                            : [pcall calc::status_history]}] \
    $histbefore
check "S16 recall cleared the button" [pcall .calc.status.hist get] {}

# R508: after the window goes, a status call is a silent no-op, not an error
calc::close
update idletasks
check "S16 status after close is a no-op" [pcall calc::status {gone}] {}
check "S16 close cleared the history"     [pcall calc::status_history] {}
check "S16 reopened window starts silent" [expr {[calc::open] eq {.calc}
    && [pcall .calc.status.msg get] eq {} && [pcall calc::status_history] eq {}}] 1
calc::close

# =============================================================================
# PHASE 1b (item 2) — the selector grid, the mode strip, the buffer + toolbar
# and the Stack.  All of it REAL BUT INERT: the assertions are path, class,
# initial state, and that pressing a control changes nothing except the status
# line (R506 — silence is a bug, and it has to be true of the inert window
# too).
#
#   S17  W06-W07: the 22-button selector grid — the exact two rows of spec §5
#        in three visual groups, the 8 that are rendered-and-disabled (§1.2),
#        their tooltips, and that they CANNOT be armed (R202)
#   S18  W08-W14: the mode strip — pick scope, Clip defaulting ON, the plot /
#        evaluate / table buttons and the destination combobox
#   S19  W15-W22: the buffer (typing works, because a text widget is not a
#        behaviour) and its toolbar, undo/redo created disabled
#   S20  W23-W25: the Stack labelframe, its listbox and the four side buttons
# =============================================================================

# a namespace variable read that cannot ABORT the file. `$::calc::foo` on a
# variable the build never created throws, the outer catch swallows the rest of
# the suite, and a sabotage that deletes a seed then looks like one failure
# instead of the twenty it caused (measured against HEAD: the file died at the
# first such read with 14 of the new checks reported and the other ~95 never
# run).
proc nsval {v} {
    if {[catch {uplevel #0 [list set $v]} r]} { return NO-SUCH-VARIABLE }
    return $r
}

check "S17 open returns .calc" [calc::open] .calc
update idletasks

# ⚠ THE INERT-PURITY SNAPSHOT, TAKEN BEFORE ANYTHING IS PRESSED.
# "EVERYTHING IN THIS ITEM IS INERT ... no button may act on it yet" was
# covered for the ten toolbar buttons only: S19 takes its own snapshot AFTER a
# `.calc.buf delete 1.0 end`, so any selector, pick-scope radio, Clip, Plot,
# Eval, Table or the destination combobox could write into the buffer and all
# checks stayed green (measured: `calc::sel_click` gaining a
# `.calc.buf insert end "v($id) "` left the suite at ALL PASS). Snapshot here,
# compare at the end of S18, with a positive control so an absent buffer cannot
# make the comparison vacuous (the S16 recall lesson).
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {S17 INERT SENTINEL}
set inertbuf [pcall .calc.buf get 1.0 end]
set inertstk [pcall .calc.stk.list size]

# --- S17 the 22-button selector grid (W06-W07, spec §5) ----------------------
# The two rows are written out HERE as literals rather than read back from
# calc::sel_rows: a test that asks the implementation what the layout is
# asserts nothing about the layout. This is the ASCII in
# viva_calculator_explained.md §4 region C, which is the same set spec §5
# tabulates. (ref/viva_xl_calculator.png is the XL tool and shows a different
# set — `os`, `ot`, no `data` in that row. Colour reference only.)
set selrow1 {vt vf vdc vs op var vn sp vswr hp zm}
set selrow2 {it if idc is opt mp vn2 zp yp gd data}
set selall  [concat $selrow1 $selrow2]

check "S17 .calc.sel class" \
    [expr {[winfo exists .calc.sel] ? [winfo class .calc.sel] : {MISSING}}] Frame
check "S17 .calc.sel parent is .calc" [pcall winfo parent .calc.sel] .calc
check_true "S17 grid is mapped" \
    [expr {[winfo exists .calc.sel] && [winfo ismapped .calc.sel]}]
# ...and the stacking guard the Results Dir row paid for: a widget packed into
# a non-parent maps BEHIND its siblings unless it is raised, and `ismapped`
# returns 1 for a widget that is completely obscured.
set kids [pcall winfo children .calc]
check_true "S17 grid stacks above the panedwindow" \
    [expr {[lsearch -exact $kids .calc.sel] > [lsearch -exact $kids .calc.pw]
           && [lsearch -exact $kids .calc.sel] >= 0}]
update
set selat NO-GRID
catch {
    set selcx [expr {[winfo rootx .calc.sel] + [winfo width  .calc.sel] / 2}]
    set selcy [expr {[winfo rooty .calc.sel] + [winfo height .calc.sel] / 2}]
    set selat [winfo containing $selcx $selcy]
}
check_true "S17 grid is the topmost widget at its own centre" \
    [expr {$selat eq {.calc.sel} || [string match {.calc.sel.*} $selat]}]

# every id exists, is a radiobutton, shares the ONE radio variable, and carries
# its own id as its value (a shared -variable with a duplicated -value is a
# grid where two buttons light at once)
set badcls {}; set badvar {}; set badval {}; set badtext {}
foreach id $selall {
    set w .calc.sel.$id
    # ⚠ a MISSING widget is recorded in ALL FOUR lists, not skipped: skipping
    # it leaves the other three empty, and "every -value is its own id" then
    # passes over a grid that does not exist (measured — it did).
    if {![winfo exists $w]} {
        foreach l {badcls badvar badval badtext} { lappend $l $id=MISSING }
        continue
    }
    if {[winfo class $w] ne {Radiobutton}} { lappend badcls $id=[winfo class $w] }
    if {[pcall $w cget -variable] ne {::calc::selmode}} {
        lappend badvar $id=[pcall $w cget -variable]
    }
    if {[pcall $w cget -value] ne $id} { lappend badval $id=[pcall $w cget -value] }
    if {[pcall $w cget -text]  ne $id} { lappend badtext $id=[pcall $w cget -text] }
}
check "S17 all 22 exist and are radiobuttons" $badcls {}
check "S17 all 22 share ::calc::selmode"      $badvar {}
check "S17 each -value is its own id"         $badval {}
check "S17 each is labelled with its id"      $badtext {}
set nrb 0
foreach w [pcall winfo children .calc.sel] {
    if {[pcall winfo class $w] eq {Radiobutton}} { incr nrb }
}
check "S17 the grid holds exactly 22 radiobuttons, no strays" $nrb 22

# the LAYOUT: which row each id is on, and their left-to-right order in it.
# Read back from the geometry manager, not from the source table.
proc selpos {id} {
    set gi [pcall grid info .calc.sel.$id]
    if {[string match ERR:* $gi] || ![dict exists $gi -row]} { return {} }
    return [list [dict get $gi -row] [dict get $gi -column]]
}
array unset ::byrow ; array set ::byrow {0 {} 1 {}}
set unplaced {}
foreach id $selall {
    set p [selpos $id]
    if {$p eq {}} { lappend unplaced $id ; continue }
    foreach {r c} $p break
    if {$r != 0 && $r != 1} { lappend unplaced $id=row$r ; continue }
    lappend ::byrow($r) [list $c $id]
}
check "S17 every selector is placed in row 0 or row 1" $unplaced {}
proc rowids {r} {
    set out {}
    foreach e [lsort -integer -index 0 $::byrow($r)] { lappend out [lindex $e 1] }
    return $out
}
check "S17 row 1 is the voltage row, left to right" [rowids 0] $selrow1
check "S17 row 2 is the current row, left to right" [rowids 1] $selrow2

# three visual groups of 4 / 3 / 4. A group boundary is a COLUMN GAP: the
# reference draws the RF block, the op/var/vn block and the v-vs-i block apart,
# and 22 evenly-spaced buttons would read as one undifferentiated strip.
proc selcol {id} {
    set p [selpos $id]
    if {$p eq {}} { return -999 }   ;# absent: reportable, never an abort
    return [lindex $p 1]
}
set nogap {}
foreach {lastof firstof} {vs op  vn sp  is opt  vn2 zp} {
    if {[selcol $firstof] - [selcol $lastof] < 2} { lappend nogap $lastof/$firstof }
}
check "S17 the three groups are separated by a spacer column" $nogap {}
# ...and the spacer is VISIBLE, not just empty: the reference rules a hairline
# between groups. A gap of zero pixels is a gap nobody can see.
#
# ⚠ AND IT MUST CONTRAST WITH WHAT IT SITS ON. exists + ismapped + width>=1
# says nothing about visibility: painting the hairline `[calc::color panel]`,
# i.e. the grid frame's own background, leaves NO visible group separation at
# all — the one thing this check's name claims — and the suite stayed ALL PASS
# (measured). The two sabotages that used to redden it both deleted the `grid`
# call, which tests mapping, not visibility.
set badsep {}
foreach s {.calc.sel.sep1 .calc.sel.sep2} {
    if {![winfo exists $s] || ![winfo ismapped $s] || [winfo width $s] < 1} {
        lappend badsep $s
        continue
    }
    set sbg [pcall $s cget -background]
    if {$sbg eq $c_panel || $sbg eq {} || [string match ERR:* $sbg]} {
        lappend badsep $s=$sbg
    }
}
check "S17 both group separators are drawn" $badsep {}

# spec §1.2: seven RF ids and `mp` are RENDERED AND DISABLED — rendering them
# is information, and removing them would change the shape of the grid, which
# is the tool's identity
set want_disabled {sp zp yp hp vswr zm gd mp}
set badstate {}
foreach id $selall {
    set st [btnstate .calc.sel.$id]
    set want [expr {[lsearch -exact $want_disabled $id] >= 0 ? {disabled} : {normal}}]
    if {$st ne $want} { lappend badstate $id=$st }
}
check "S17 exactly the 7 RF ids and mp are disabled" $badstate {}
# ...and the table the implementation disables FROM is the spec's eight, so a
# ninth id cannot be quietly retired into it
check "S17 the disabled table is the spec's eight, no more" \
    [lsort [pcall dict keys [pcall calc::sel_disabled]]] [lsort $want_disabled]

# R202: a disabled selector CANNOT BE ARMED. This is worth more than the
# -state check above, because it is the behaviour -state is there to buy.
# Arm a real one first, so "unchanged" is distinguishable from "cleared".
check "S17 nothing is armed at first open" [nsval ::calc::selmode] {}
pcall .calc.sel.vt invoke
check "S17 an enabled selector arms" [nsval ::calc::selmode] vt
# ⚠⚠ THIS ROW MOVED WHEN PLAN PHASE 6 LANDED, AND IT IS READ OFF THE HISTORY
# RATHER THAN OFF THE WIDGET.  `vt` is now a VOLTAGE selector and arms the real
# net pick (R208), so with no result loaded it refuses with `calc::no_result_advice`
# -- U7's RULED sentence, which is 106 characters against a status room of 80, so
# `.calc.status.msg` holds the ELIDED text and a comparison against the widget
# could only ever be a comparison against today's elision.  (The overflow is
# pre-existing issue 0517 and is not fixed here.)  `calc::status_history` is the
# reader that is not the widget, and the comparand is that proc's OWN return value
# so the two cannot drift.
check "S17 arming says so (R506), and for a VOLTAGE selector what it says is the ruled no-result refusal -- read off the history and not off the widget, because that sentence is longer than the status room and the widget holds the elided form" \
    [list [lindex [pcall calc::status_history] 0] [pcall calc::pick_running]] \
    [list [pcall calc::no_result_advice] 0]
set armed {}
foreach id $want_disabled {
    pcall .calc.sel.$id invoke
    if {[nsval ::calc::selmode] ne {vt}} { lappend armed $id=[nsval ::calc::selmode] }
}
check "S17 invoking a disabled selector arms nothing" $armed {}
# ...and the same through a real pointer gesture, because `invoke` is not what
# a user does. Tk's Button class bindings return early on a disabled widget,
# but the widget still RECEIVES the events, which is what makes R202's
# explanatory line deliverable at all.
pcall calc::status {}
pcall event generate .calc.sel.sp <Enter> -x 3 -y 3
pcall event generate .calc.sel.sp <Button-1> -x 3 -y 3
pcall event generate .calc.sel.sp <ButtonRelease-1> -x 3 -y 3
pcall event generate .calc.sel.sp <Leave>
update idletasks
check "S17 clicking a disabled selector still arms nothing" [nsval ::calc::selmode] vt
check "S17 clicking a disabled selector explains why (R202)" \
    [pcall .calc.status.msg get] \
    {selector sp is not available: no S-parameter analysis in ngspice}

# ⚠ EVERY ENABLED SELECTOR, not just vt. Only `.calc.sel.vt` was ever invoked,
# so the CROSS-CUTTING rule ("every inert control's -command must route through
# calc::status ... so that R506 is already true of the inert window") was
# unverified for the other thirteen: silencing all but vt left the suite at ALL
# PASS (measured). Each one must arm ITSELF and name itself and its phase.
# ⚠⚠ THE SENTENCE IS NOW TWO SENTENCES, BECAUSE THE FOURTEEN ARE TWO GROUPS.
# PLAN phase 6 gave the four VOLTAGE ids a real pick and R208e the four CURRENT
# ids (together `calc::pick_ids`), which with no result loaded refuse with the
# ruled no-result advice; the other six still name themselves and their phase,
# byte for byte as before.  BOTH counts
# are asserted positively and neither list is kept here -- the split is derived
# from `calc::pick_ids` -- because this row's own history records that silencing
# all but `vt` once left the suite at ALL PASS, so a group that quietly emptied
# would be invisible without a count.
set selsilent {}
set selunarmed {}
set selpick {}
set selinert {}
set pickids [pcall calc::pick_ids]
foreach id $selall {
    if {[lsearch -exact $want_disabled $id] >= 0} continue
    pcall calc::status {}
    pcall .calc.sel.$id invoke
    if {[nsval ::calc::selmode] ne $id} { lappend selunarmed $id=[nsval ::calc::selmode] }
    set said [lindex [pcall calc::status_history] 0]
    if {[lsearch -exact $pickids $id] >= 0} {
        lappend selpick $id
        if {$said ne [pcall calc::no_result_advice]} { lappend selsilent $id=$said }
    } else {
        lappend selinert $id
        if {$said ne "selector $id: signal picking: not implemented (phase 6)"} {
            lappend selsilent $id=$said
        }
    }
}
check "S17 every enabled selector arms itself" $selunarmed {}
check "S17 every enabled selector SAYS something, and which sentence it says is decided by whether it is one of the eight pick ids (R208's four voltage ids and R208e's four current ids): those eight refuse with the ruled no-result advice because nothing is loaded in this suite, the other six still name themselves and their phase.  Read off the history, since the first of those sentences is longer than the status room" \
    $selsilent {}
check "S17 ...and BOTH groups are non-empty, with the split DERIVED from `calc::pick_ids` rather than listed here -- this row's own history is that silencing all but `vt` once left the suite at ALL PASS, so a group that quietly emptied would be invisible without a count" \
    [list [llength $selpick] [llength $selinert] [lsort $selpick]] \
    [list 8 6 [lsort $pickids]]
check "S17 ...and not one of those fourteen presses left a canvas pick mode ARMED, which it must not: this suite loads no result, so every pick arm refuses before it can seize -- and a residual seize would poison every later row in this file" \
    [list [pcall calc::pick_running] [pcall calc::pick_id]] {0 {}}
pcall .calc.sel.vt invoke

# ⚠ THE UNARMED LOOK. Tk's DEFAULT -tristatevalue is the EMPTY STRING, and {}
# is exactly what ::calc::selmode holds when nothing is armed — so at first
# open every one of the 22 selectors rendered in Tk's MIXED look, a panel-grey
# disc with a grey dot in it, instead of the empty white `field` disc the code
# picked -selectcolor for. MEASURED by scanline across .calc.sel.vt's
# indicator: selmode {} gave a (242,242,242) disc + a (127,127,127) dot, while
# a non-matching non-empty value gave the flat (255,255,255) disc and `vt` gave
# white + a BLACK dot. The window shipped looking as though every selector were
# half-armed, with "S17 nothing is armed at first open" green — that check
# reads the VARIABLE, and the defect is in the rendering.
# The invariant that fixes it: no value ::calc::selmode can legitimately hold —
# {} or any of the 22 ids — may equal the widget's -tristatevalue.
set tristate_clash {}
foreach id $selall {
    set tv [pcall .calc.sel.$id cget -tristatevalue]
    if {[string match ERR:* $tv]} { lappend tristate_clash $id=NO-TRISTATE ; continue }
    foreach legit [concat [list {}] $selall] {
        if {$tv eq $legit} { lappend tristate_clash $id=clashes-with-{$legit} ; break }
    }
}
check "S17 no legitimate selmode value renders as Tk's tristate" $tristate_clash {}

# the tooltip spec §1.2 asks for, on every one of the eight. `balloon` bakes
# its string into the <Enter> binding at attach time (xschem.tcl:12729), which
# is how the tree's other suites assert a tooltip.
set notip {}
foreach {id why} [pcall calc::sel_disabled] {
    set b [pcall bind .calc.sel.$id <Enter>]
    if {[string match ERR:* $b] || ![string match "*$why*" $b]} { lappend notip $id }
}
check "S17 every disabled selector carries its reason as a tooltip" $notip {}
check_true "S17 the RF reason and the mp reason are the spec's two, and differ" \
    [expr {[string match {*no S-parameter analysis in ngspice*} \
                [pcall bind .calc.sel.vswr <Enter>]]
           && [string match {*needs a model-database reader*} \
                [pcall bind .calc.sel.mp <Enter>]]}]
# an ENABLED selector must not claim to be unavailable
check "S17 an enabled selector has no refusal tooltip" \
    [pcall bind .calc.sel.vt <Enter>] {}

# colours, on all 22 at once — sampling one let 21 revert with the suite green
set badcolor {}
foreach id $selall {
    set w .calc.sel.$id
    if {[pcall $w cget -background] ne $c_panel}        { lappend badcolor $id-bg }
    if {[pcall $w cget -foreground] ne $c_fieldfg}      { lappend badcolor $id-fg }
    if {[pcall $w cget -disabledforeground] ne $c_disabledfg} { lappend badcolor $id-dis }
    if {[pcall $w cget -selectcolor] ne $c_field}       { lappend badcolor $id-sel }
}
check "S17 every selector wears the palette" $badcolor {}
# ⚠ -selectcolor is the indicator's FIELD colour, not its "lit" colour, and
# the difference is not academic. MEASURED on this Tk (scanline across the
# indicator of .calc.sel.vt at 3 states): unarmed-and-another-armed = a disc
# filled flat with -selectcolor; ARMED = the same disc with a BLACK dot in it;
# nothing armed at all = the tristate look, a background-coloured disc with a
# grey dot. So -selectcolor selectbg painted every unarmed selector as a solid
# dark-blue blob and the armed one as the same blob with a dot — 22 buttons
# that all read as "on". The palette role that means "the white inside a
# field" is `field`, which is also what xschem's own option database says for
# every other radiobutton in the tree (*selectColor white, xschem.tcl:15738).
check_true "S17 the indicator field is not the panel it sits on" \
    [expr {$c_field ne $c_panel}]

# --- S18 the mode strip (W08-W14, spec §6) -----------------------------------
check "S18 .calc.mode class" \
    [expr {[winfo exists .calc.mode] ? [winfo class .calc.mode] : {MISSING}}] Frame
check "S18 .calc.mode parent is .calc" [pcall winfo parent .calc.mode] .calc
check_true "S18 strip sits below the grid" \
    [expr {[winfo exists .calc.mode] && [winfo exists .calc.sel]
           && [winfo rooty .calc.mode] > [winfo rooty .calc.sel]}]

foreach {path cls} {
    .calc.mode.off    Radiobutton
    .calc.mode.family Radiobutton
    .calc.mode.wave   Radiobutton
    .calc.mode.clip   Checkbutton
    .calc.mode.plot   Button
    .calc.mode.eval   Button
    .calc.mode.dest   TCombobox
    .calc.mode.table  Button
} {
    check "S18 $path class" \
        [expr {[winfo exists $path] ? [winfo class $path] : {MISSING}}] $cls
}
# W09: one variable, initial `off` (spec §6: pick from the schematic canvas)
set badscope {}
foreach {id val} {off off family family wave wave} {
    if {[pcall .calc.mode.$id cget -variable] ne {::calc::pickscope}} {
        lappend badscope $id-var
    }
    if {[pcall .calc.mode.$id cget -value] ne $val} { lappend badscope $id-val }
}
check "S18 the three scopes share ::calc::pickscope with their own values" $badscope {}
check "S18 pick scope starts off" [nsval ::calc::pickscope] off
check "S18 the scope labels are the spec's" \
    [list [pcall .calc.mode.off cget -text] [pcall .calc.mode.family cget -text] \
          [pcall .calc.mode.wave cget -text]] {Off Family Wave}
# ⚠ ...and the three are actually PRESSED. Nothing in the suite ever invoked
# them or ever set ::calc::pickscope to family or wave, so `-command {}` on all
# three left the suite at ALL PASS (measured) — the cross-cutting R506 rule was
# unverified for the whole pick-scope group. Each must move the variable to its
# own value AND say so.
set scopesilent {}
set scopestuck {}
foreach {id label} {family Family wave Wave off Off} {
    pcall calc::status {}
    pcall .calc.mode.$id invoke
    if {[nsval ::calc::pickscope] ne $id} { lappend scopestuck $id=[nsval ::calc::pickscope] }
    if {[pcall .calc.status.msg get] ne "pick scope $label: not implemented (phase 6)"} {
        lappend scopesilent $id=[pcall .calc.status.msg get]
    }
}
check "S18 each pick scope selects itself" $scopestuck {}
check "S18 each pick scope names itself and its phase (R506)" $scopesilent {}
check "S18 the sweep left the scope back at off" [nsval ::calc::pickscope] off

# W10: Clip INITIAL 1. The variable AND the widget's own on-value, because a
# checkbutton whose -onvalue is not what the variable holds renders unchecked
# while the variable says 1.
check "S18 clip variable"  [pcall .calc.mode.clip cget -variable] {::calc::clip}
check "S18 clip starts ON" [nsval ::calc::clip] 1
check "S18 clip on-value matches the initial value" [pcall .calc.mode.clip cget -onvalue] 1
check "S18 clip text"      [pcall .calc.mode.clip cget -text] {Clip}
# ...and it is a live checkbutton that SAYS what it did, and nothing else
pcall .calc.mode.clip invoke
check "S18 clip toggles"   [nsval ::calc::clip] 0
check "S18 clip toggle speaks" [pcall .calc.status.msg get] \
    {Clip: not implemented (phase 6)}
pcall .calc.mode.clip invoke
check "S18 clip toggles back" [nsval ::calc::clip] 1

# W13: the destination combobox. Exactly these three values, initial Append.
check "S18 dest values"   [pcall .calc.mode.dest cget -values] {Append Replace {New Strip} {New SubWin} {New Tab}}
check "S18 dest initial"  [pcall .calc.mode.dest get] {Append}
check "S18 dest readonly" [pcall .calc.mode.dest cget -state] readonly
# the house companion: a readonly ttk::combobox does not type-to-cycle by
# itself (recon/widgets.md §1d, xschem.tcl:10946)
check_true "S18 dest binds combo_letter_cycle" \
    [string match {*combo_letter_cycle*} [pcall bind .calc.mode.dest <Key>]]
# ⚠ and it must NOT wear the status bar's style: Calc.TCombobox carries a
# -postoffset that drags its popdown ~460 px to the LEFT, which is right for a
# 2-character button at the right edge of the window and would fling this
# 10-character combobox's list off the window.
check "S18 dest does not borrow the status history's offset style" \
    [pcall .calc.mode.dest cget -style] {Calc.Field.TCombobox}
# ...and the style it does wear is a real one (it paints the field), which is
# what stops this pair from passing over a combobox that does not exist
check "S18 dest style is real, and carries no popdown offset" \
    [list [pcall ttk::style configure Calc.Field.TCombobox -fieldbackground] \
          [pcall ttk::style configure Calc.Field.TCombobox -postoffset]] \
    [list $c_field {}]
check_true "S18 the status history style does have one (control)" \
    [expr {[llength [pcall ttk::style configure Calc.TCombobox -postoffset]] == 4}]
# ⚠ AND THE STYLE OPTION IS NOT WHAT PAINTS A READONLY COMBOBOX. Both
# comboboxes in this window are -state readonly (that is what a chooser is),
# and in this theme the readonly field comes from the style's STATE MAP:
# `ttk::style configure Calc.Field.TCombobox -fieldbackground` reported #ffffff
# while the widget rendered the stock #d9d9d9 (sampled from the live window:
# (217,217,217), against .calc.status.msg — a plain Entry in the same role —
# at (255,255,255)). The two checks above read the style OPTION and could not
# see it. Assert the map, for both styles, on the state the widgets are in.
proc stmap {style opt state} {
    set m [pcall ttk::style map $style $opt]
    if {[string match ERR:* $m] || [llength $m] % 2} { return MAP-UNREADABLE }
    if {![dict exists $m $state]} { return NO-SUCH-STATE }
    return [dict get $m $state]
}
set badmap {}
foreach st {Calc.TCombobox Calc.Field.TCombobox} {
    if {[stmap $st -fieldbackground readonly] ne $c_field}   { lappend badmap $st-field }
    if {[stmap $st -foreground      readonly] ne $c_fieldfg} { lappend badmap $st-fg }
}
check "S18 the readonly field colour is MAPPED, not just configured" $badmap {}
# ...and the widgets really are in that state, or the map above paints nothing
check "S18 both comboboxes are the state the map covers" \
    [list [pcall .calc.mode.dest cget -state] [pcall .calc.status.hist cget -state]] \
    {readonly readonly}
pcall .calc.mode.dest set {Replace}
pcall event generate .calc.mode.dest <<ComboboxSelected>>
update idletasks
# WARN RESTATED TWICE.  PLAN 3.3 made `calc::dest_changed` push the label at a
# viewer-side destination and say "(applied when a waveform viewer is open)"
# with no viewer.  The user ruling of 2026-10-16 made W13 the Calculator's OWN
# setting (the viewer has none), so with or without a viewer it stores the
# pick and says the same plain sentence.  Nothing in this file opens a viewer;
# band PL6 of tests/headless/test_calc_plot.tcl measures the store.
check "S18 choosing a destination says so, with no viewer open, and remembers it" \
    [list [pcall .calc.status.msg get] [pcall set ::calc_plot_dest]] \
    {{Plot destination: Replace (xschemrc: set calc_plot_dest replace).} Replace}
pcall .calc.mode.dest set {Append}
set ::calc_plot_dest {}

# the three action buttons are INERT, and each names itself and its phase.
#
# ⚠ RESTATED FOR `eval` ONLY, results batch item 10 (U7). Evaluate is no longer
# plain-inert: it resolves the session's result FIRST, and with none loaded it
# refuses in the ruled words instead of naming a phase. That is the point of the
# ruling — "not implemented (phase 3)" is true and useless to a user who has no
# results, and the sentence that replaces it names the gesture that fixes it.
# Plot and Table are deliberately untouched: U7 names Evaluate, and gating the
# other two would be scope creep.
#
# ⚠ AND THE REST OF THAT SENTENCE IS GONE BECAUSE IT WENT FALSE.  It said "the
# phase-3 stub is still what a press WITH a result reaches — S27 drives that
# arm", which was true until calculator_batch PLAN 3.2 built Evaluate: a press
# with a result now runs the engine and reports a scalar, `calc::inert` is on no
# Eval path, and S27 was RESTATED to assert the engine step rather than the
# stub.  This is the FOURTH live copy of that one sentence to be found -- the
# other three were two comments in src/calculator.tcl and CW13's in
# test_calc_widgets.tcl -- which is why the stage that found it went looking
# with a grep rather than from memory.  Two more remain in the SPECS and are
# recorded in doc/claude/calculator_batch/receipts/C2-evaluate-blockers.md.
# The row below is what makes this comment checkable: it asserts the refusal
# only, and S27 asserts what a press WITH a result does.
# WARN RESTATED AGAIN BY calculator_batch PLAN 3.3, AND THE SPLIT MOVED.  It was
# `eval` alone that refused in U7's words; Plot now resolves the session's
# result through the SAME `calc::require_result` and refuses in the SAME ruled
# sentence, so the U7 arm covers two of the three buttons and `table` is the
# only one left naming a phase.  That is not scope creep into U7's ruling: the
# ruling is about what a control says when there is nothing to work against, and
# Plot acquired that question the moment it stopped being a stub.
foreach {id label phase} {plot Plot 3 eval Eval 3 table Table 10} {
    check "S18 $id text" [pcall .calc.mode.$id cget -text] $label
    check "S18 $id enabled" [btnstate .calc.mode.$id] normal
    pcall calc::status {} 0
    pcall .calc.mode.$id invoke
    if {$id eq {eval} || $id eq {plot}} {
        check "S18 $id with no result refuses and names the next action (U7) -- the ruled words read off the HISTORY, which holds the sentence as composed, with the widget asserted to be `calc::status_fit` of it and not empty: the status entry has a budget now and elides what does not fit, so the widget alone can no longer carry a literal" \
            [list [s_said] [s_shows]] \
            [list "No simulation results are loaded. Run a simulation, or pick an existing one with ASE-L \u25b8 Results \u25b8 Select." fitted]
    } else {
        check "S18 $id is inert and says so" [pcall .calc.status.msg get] \
            "$label: not implemented (phase $phase)"
    }
}

# --- S17/S18 inert purity: nothing pressed above touched the work surfaces ---
# Everything from the top of S17 to here has been invoked: all 22 selectors,
# the three pick scopes, Clip twice, Plot, Eval, Table and the destination
# combobox. NONE of them may write to the buffer or the stack. Compare against
# the snapshot taken before the first press, with a positive control so an
# absent buffer cannot pass the comparison vacuously.
check_true "S17/S18 the pre-press snapshot is real text" \
    [expr {![string match ERR:* $inertbuf]
           && [string match {*INERT SENTINEL*} $inertbuf]
           && [string is integer -strict $inertstk]}]
check "S17/S18 no selector or mode control touched the buffer" \
    [expr {[string match ERR:* $inertbuf] ? {NO-SNAPSHOT-TO-COMPARE}
                                          : [pcall .calc.buf get 1.0 end]}] $inertbuf
check "S17/S18 no selector or mode control touched the stack" \
    [expr {[string is integer -strict $inertstk] ? [pcall .calc.stk.list size]
                                                 : {NO-SNAPSHOT-TO-COMPARE}}] $inertstk

# --- S19 the buffer and its toolbar (W15-W22) --------------------------------
check "S19 .calc.buf class" \
    [expr {[winfo exists .calc.buf] ? [winfo class .calc.buf] : {MISSING}}] Text
check "S19 buffer height"   [pcall .calc.buf cget -height] 4
check "S19 buffer undo on"  [pcall .calc.buf cget -undo] 1
check "S19 buffer editable" [pcall .calc.buf cget -state] normal
check "S19 buffer field colour"   [pcall .calc.buf cget -background] $c_field
check "S19 buffer text colour"    [pcall .calc.buf cget -foreground] $c_fieldfg
check "S19 buffer caret is visible on the field" \
    [pcall .calc.buf cget -insertbackground] $c_fieldfg
# ⚠ BOTH MAPPED, and the buffer above. `winfo exists` is not enough and
# neither is the slaves list: pack fills the cavity in PACKING order, so a
# `-fill both -expand 1` buffer packed before the fixed-height toolbar takes
# all of it and the toolbar is never mapped at all — measured at 660x700, the
# entire button row was off-screen with every widget check green. The packing
# order is therefore deliberately the reverse of the visual order.
check "S19 the Buffer pane packs the toolbar first, so it gets its height" \
    [pcall pack slaves .calc.pw.buf] {.calc.btb .calc.buf}
check_true "S19 buffer AND toolbar are both mapped, buffer above" \
    [expr {[winfo exists .calc.buf] && [winfo exists .calc.btb]
           && [winfo ismapped .calc.buf] && [winfo ismapped .calc.btb]
           && [winfo rooty .calc.buf] < [winfo rooty .calc.btb]}]

# "typing into the buffer must work" — a text widget accepting text is the
# widget working, not a behaviour this phase wires. Asserted through the widget
# API rather than a synthesised <Key>: bare `event generate` key delivery is a
# known ~1-in-5 flake in this tree, and a flaky check is not evidence.
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {v(out) v(in) / db20()}
check "S19 the buffer holds what was typed into it" \
    [string trim [pcall .calc.buf get 1.0 end]] {v(out) v(in) / db20()}
pcall .calc.buf edit undo
check_true "S19 -undo 1 is live (Tk's own edit stack)" \
    [expr {[string trim [pcall .calc.buf get 1.0 end]] eq {}}]
pcall .calc.buf insert end {v(out) v(in) / db20()}

check "S19 .calc.btb class" \
    [expr {[winfo exists .calc.btb] ? [winfo class .calc.btb] : {MISSING}}] Frame
set btb {enter Enter pop Pop swap Swap roll Roll clrbuf ClrBuf clrstk ClrStk
         mplus M+ me ME undo Undo redo Redo}
set badbtb {}
foreach {id label} $btb {
    set w .calc.btb.$id
    if {![winfo exists $w]} { lappend badbtb $id=MISSING ; continue }
    if {[winfo class $w] ne {Button}} { lappend badbtb $id=[winfo class $w] }
    if {[pcall $w cget -text] ne $label} { lappend badbtb $id=[pcall $w cget -text] }
}
check "S19 all ten toolbar buttons, with the spec's labels" $badbtb {}
set btborder {}
foreach {id label} $btb { lappend btborder .calc.btb.$id }
# ⚠ THE FONT BUTTON IS APPENDED HERE AND IS NOT IN `$btb`, DELIBERATELY, BECAUSE
# $btb IS THE SPEC'S TEN AND `fsz` IS NOT ONE OF THEM.  It is packed `-side
# right`, so `pack slaves` reports it LAST however many spec buttons there are,
# and its absence from $btb is what keeps the label sweep above (and S19's
# "all ten", and the disabled sweep below) statements about the spec's buttons
# only -- `fsz` is the one button in this strip that actually works, so sweeping
# it for inertness or for a spec label would be measuring the wrong thing.
lappend btborder .calc.btb.fsz
check "S19 toolbar order is the spec's ten left to right, with the font button last" \
    [pcall pack slaves .calc.btb] $btborder
# non-vacuity: the two sets really are disjoint, so the append above cannot
# quietly become a no-op if `fsz` is ever added to the spec table.
check "S19 ...and the font button is not one of the spec's ten" \
    [lsearch -exact $btb fsz] -1
# W22: undo/redo are created DISABLED (R505 — their history is empty, and the
# history they will cover spans the buffer AND the stack, which is phase 2/4)
check "S19 undo starts disabled" [pcall .calc.btb.undo cget -state] disabled
check "S19 redo starts disabled" [pcall .calc.btb.redo cget -state] disabled
set badenabled {}
foreach {id label} $btb {
    if {$id in {undo redo}} continue
    if {[btnstate .calc.btb.$id] ne {normal}} { lappend badenabled $id }
}
check "S19 the other eight are pressable" $badenabled {}

# ⚠ RESTATED BY PHASE 2 (PLAN 2.3), IN PLACE. This band used to read "NO
# BUTTON MAY ACT ON THE BUFFER YET, and every one of them must still speak", and
# `ClrBuf` is now one of the three toolbar buttons that DOES act on it — the
# other two are undo/redo, which this band never presses. Both halves of the old
# claim are kept and narrowed rather than deleted: every button must still
# SPEAK (R506, and ClrBuf now says what it did instead of naming a phase), and
# every button that is still INERT must still leave the buffer and the stack
# alone. What ClrBuf, Undo, Redo and the operator keys now DO is
# tests/headless/test_calc_buffer.tcl's subject; this file keeps the inventory
# and the geometry.
set bufbefore [pcall .calc.buf get 1.0 end]
# id -> the status line the press must produce. A button whose phase has not
# landed names that phase; a landed one says what it did.
array set btbsays {}
foreach {id label} $btb { set btbsays($id) "$label: not implemented*" }
set btbsays(clrbuf) {buffer cleared}
# PLAN 4.1 / R502-R504: three more phases landed, so three more buttons say what
# they did instead of naming a phase.  Globbed, because each sentence carries a
# live depth -- and compared against `calc::stk_msg`'s OWN output below rather
# than re-spelt here, which is the discipline the `meas_msg` rows adopted after a
# re-spelt sentence drifted from the product's.
set btbsays(enter)  {Pushed to the stack*}
set btbsays(pop)    {Popped the top of the stack into the buffer*}
# ⚠ `noclear` AND NOT `cleared`, BY CONSTRUCTION OF THE SWEEP ITSELF: `enter`
# pushes one and `pop` takes it straight back off, so by the time the loop
# reaches `clrstk` the stack is genuinely empty and R506's "silence is a bug"
# arm for that case is the CORRECT sentence.  Measured, not assumed -- the first
# spelling of this line expected `Cleared the stack*` and reddened, which is the
# sweep order telling the truth about itself.  A press order that gave ClrStk
# something to clear would change this expectation.
set btbsays(clrstk) {Nothing to clear: the stack is already empty.*}
# the ids this band no longer presses for purity, because their phase landed
set btblive {clrbuf enter pop clrstk}
# ⚠ THE THREE STACK BUTTONS REALLY MOVE THE STACK NOW, so the old row saying
# "no toolbar button touched the stack -- not even the landed ones" would pass
# VACUOUSLY: Enter pushes one and Pop takes it straight back off, so the final
# size is 0 either way and a build where neither did anything would look
# identical.  The trajectory is recorded per press instead and asserted
# positively below.
set stkwatch {enter pop clrstk}
set stktrace {}
set silent {}
set npressed 0
foreach {id label} $btb {
    if {$id in {undo redo}} continue
    pcall calc::status {}
    pcall .calc.btb.$id invoke
    incr npressed
    if {$id in $stkwatch} { lappend stktrace $id=[pcall .calc.stk.list size] }
    if {![string match $btbsays($id) [pcall .calc.status.msg get]]} {
        lappend silent $id=[pcall .calc.status.msg get]
    }
    # a landed button really did edit the buffer; put the snapshot back so the
    # purity comparison below is about the buttons that are still inert
    if {$id in $btblive} {
        pcall .calc.buf delete 1.0 end
        pcall .calc.buf insert end [string trimright $bufbefore \n]
        pcall .calc.buf edit reset
        pcall calc::buf_sync
    }
}
# ⚠ the press COUNT rides along: an empty sweep has an empty offender list, so
# "every button speaks" would be green over a toolbar with no buttons.
check "S19 every toolbar button speaks: a phase that has not landed names itself, a landed one says what it did" \
    [list $npressed $silent] {8 {}}
# ⚠ the snapshot must be REAL: with no buffer widget both sides are the same
# "ERR:bad window path name" string and the comparison passes over the very
# absence it is aimed at (the S16 recall lesson). Positive control, then a
# value that cannot match when it fails.
check_true "S19 the pre-press buffer snapshot is real text" \
    [expr {![string match ERR:* $bufbefore] && [string match {*v(out)*} $bufbefore]}]
check "S19 no STILL-INERT toolbar button touched the buffer" \
    [expr {[string match ERR:* $bufbefore] ? {NO-SNAPSHOT-TO-COMPARE}
                                           : [pcall .calc.buf get 1.0 end]}] $bufbefore
# ⚠ RESTATED FOR PLAN 4.1, and the restatement is the point: the three landed
# buttons MUST touch the stack, and the two that cancel each other out mean the
# end state cannot witness it.  Leg 1 is the per-press trajectory -- Enter takes
# it to one, Pop back to none, ClrStk leaves it there -- and leg 2 is that
# everything else left it alone, which is the claim the old row owned.
check "S19 the three LANDED stack buttons each moved the stack, and no other toolbar button touched it" \
    [list $stktrace [pcall .calc.stk.list size]] {{enter=1 pop=0 clrstk=0} 0}
# ...and the sentences the sweep globbed are the product's own, compared by
# IDENTITY against `calc::stk_msg` rather than re-spelt, so a reworded sentence
# moves both sides together and a DELETED one reddens here.
check "S19 ...and the three sentences the sweep matched are `calc::stk_msg`'s own strings, including the `noclear` arm the sweep order actually reaches" \
    [list [pcall calc::stk_msg pushed 1] [pcall calc::stk_msg popped 0] \
          [pcall calc::stk_msg noclear] [pcall calc::stk_msg cleared 1]] \
    [list {Pushed to the stack (1 deep).} {Popped the top of the stack into the buffer (0 left).} \
          {Nothing to clear: the stack is already empty.} {Cleared the stack (1 entries).}]
# ⚠ RESTATED: a disabled button does not fire at all — but the sweep above has
# now edited the buffer, so undo is no longer disabled by the time we get here
# and the old spelling of this row measured a NORMAL button. Put the history
# back to empty first (which is what makes them disabled, R505's buffer half),
# then press. The claim is unchanged; its precondition now has to be arranged.
pcall .calc.buf edit reset
pcall calc::buf_sync
check "S19 fixture: an empty edit history disables undo/redo again (R505)" \
    [list [pcall .calc.btb.undo cget -state] [pcall .calc.btb.redo cget -state]] \
    {disabled disabled}
pcall calc::status {S19 sentinel}
pcall .calc.btb.undo invoke
pcall .calc.btb.redo invoke
check "S19 disabled undo/redo do not fire" \
    [list [winfo exists .calc.btb.undo] [winfo exists .calc.btb.redo] \
          [pcall .calc.status.msg get]] {1 1 {S19 sentinel}}
pcall .calc.buf delete 1.0 end
pcall .calc.buf edit reset
pcall calc::buf_sync

# --- S20 the Stack (W23-W25) -------------------------------------------------
check "S20 .calc.stk class" \
    [expr {[winfo exists .calc.stk] ? [winfo class .calc.stk] : {MISSING}}] Labelframe
check "S20 titled Stack"           [pcall .calc.stk cget -text] {Stack}
check "S20 .calc.stk parent is .calc" [pcall winfo parent .calc.stk] .calc
check "S20 drawn in the Stack pane" [pcall pack slaves .calc.pw.stk] {.calc.stk}
# ⚠ ...and the word is drawn ONCE. Phase 0 titled the PANE `Stack`; spec W23
# puts a labelframe titled `Stack` inside it. Two nested boxes both captioned
# Stack is a defect no colour or class check can see. (Crew ruling, item 2:
# the spec's widget keeps the title, the pane loses it.)
check "S20 the pane holding it carries no second title" \
    [pcall .calc.pw.stk cget -text] {}
check "S20 the pane is still a labelframe wearing the accent" \
    [list [pcall winfo class .calc.pw.stk] [pcall .calc.pw.stk cget -foreground]] \
    [list Labelframe $c_accent]

check "S20 .calc.stk.list class" \
    [expr {[winfo exists .calc.stk.list] ? [winfo class .calc.stk.list] : {MISSING}}] Listbox
check "S20 the stack starts empty" [pcall .calc.stk.list size] 0
check "S20 list field colour"   [pcall .calc.stk.list cget -background] $c_field
check "S20 list text colour"    [pcall .calc.stk.list cget -foreground] $c_fieldfg
check "S20 list selection colours" \
    [list [pcall .calc.stk.list cget -selectbackground] \
          [pcall .calc.stk.list cget -selectforeground]] [list $c_selectbg $c_selectfg]
# ⚠ the scrollbar beside it, which had no coverage at all (`grep 'stk\.sb'`:
# no hits) and was the ONE widget this item added with no palette on it: stock
# grey80 with a #b3b3b3 trough, sampled from the live window at (204,204,204)
# against a (242,242,242) panel. The cross-cutting rule is that every colour
# comes from calc::color; "not stock" is asserted as well as "is the palette",
# because an error string is also "not stock".
check "S20 .calc.stk.sb class" \
    [expr {[winfo exists .calc.stk.sb] ? [winfo class .calc.stk.sb] : {MISSING}}] Scrollbar
check "S20 the scrollbar wears the palette" \
    [list [pcall .calc.stk.sb cget -background] \
          [pcall .calc.stk.sb cget -troughcolor] \
          [pcall .calc.stk.sb cget -activebackground]] \
    [list $c_panel $c_header $c_header]
# ⚠ "not stock" is true of an error string too, so demand a REAL colour first
set sbbad {}
foreach opt {-background -troughcolor} {
    set v [pcall .calc.stk.sb cget $opt]
    if {$v eq {} || [string match ERR:* $v] || $v eq $stockbg || $v eq {#b3b3b3}} {
        lappend sbbad $opt=$v
    }
}
check "S20 the scrollbar is not still stock grey" $sbbad {}
check "S20 the scrollbar actually drives the listbox" \
    [pcall .calc.stk.sb cget -command] {.calc.stk.list yview}
set badstk {}
foreach {id label} {push Push pop Pop del Del recall Recall} {
    set w .calc.stk.$id
    if {![winfo exists $w]} { lappend badstk $id=MISSING ; continue }
    if {[winfo class $w] ne {Button}} { lappend badstk $id=[winfo class $w] }
    if {[pcall $w cget -text] ne $label} { lappend badstk $id=[pcall $w cget -text] }
    if {[btnstate $w] ne {normal}} { lappend badstk $id=[btnstate $w] }
}
check "S20 the four side buttons, with the spec's labels" $badstk {}
# ...and they are ONE COLUMN, not two groups. The obvious way to make the
# listbox fill the pane is to weight the last button's grid row, and that
# stretches the row: measured, `Recall` sat 60 px under `Del` with a gap
# between them, which reads as a separate button. The stretch belongs to an
# empty row below them.
set stkgap 0
set stkh [expr {[winfo exists .calc.stk.push] ? [winfo height .calc.stk.push] : 0}]
set stky {}
foreach id {push pop del recall} {
    if {[winfo exists .calc.stk.$id]} { lappend stky [winfo rooty .calc.stk.$id] }
}
foreach a [lrange $stky 0 end-1] b [lrange $stky 1 end] {
    if {$b - $a > $stkgap} { set stkgap [expr {$b - $a}] }
}
check_true "S20 the four side buttons are one contiguous column" \
    [expr {$stkh > 0 && [llength $stky] == 4 && $stkgap <= $stkh + 6}]
set stksilent {}
foreach {id label} {push Push pop Pop del Del recall Recall} {
    pcall calc::status {}
    pcall .calc.stk.$id invoke
    if {![string match "Stack $label: not implemented*" [pcall .calc.status.msg get]]} {
        lappend stksilent $id=[pcall .calc.status.msg get]
    }
}
check "S20 every side button names itself and its phase" $stksilent {}
check "S20 no side button pushed anything" [pcall .calc.stk.list size] 0

# --- S17-S20 fixture teardown: the initial state is a property of the BUILD --
# Everything above pressed things. Reopen and re-read the four initial values,
# so `Clip starts ON` cannot be an artefact of the order the checks ran in.
calc::close
update idletasks
check "S17 reopen returns .calc" [calc::open] .calc
update idletasks
check "S17 a fresh window arms no selector"  [nsval ::calc::selmode] {}
check "S18 a fresh window scopes to off"     [nsval ::calc::pickscope] off
check "S18 a fresh window has Clip ON"       [nsval ::calc::clip] 1
check "S18 a fresh window destination is Append" [pcall .calc.mode.dest get] {Append}
check "S19 a fresh window has an empty buffer" \
    [string trim [pcall .calc.buf get 1.0 end]] {}
check "S19 a fresh window has undo/redo disabled" \
    [list [pcall .calc.btb.undo cget -state] [pcall .calc.btb.redo cget -state]] \
    {disabled disabled}
check "S20 a fresh window has an empty stack" [pcall .calc.stk.list size] 0

# --- S21 the FIRST-OPEN layout, and the toplevel's own declared minimum ------
# Every check above reads a cget or a variable, and a cget cannot see a widget
# that is on screen at a fraction of the size it asked for. Two defects lived
# behind 299 such checks:
#
#   * the buffer — spec W15, `height 4`, the tool's primary work surface — was
#     given 29 px of the 72 it requests, so it drew one full line and a sliced
#     second one. `.calc.buf cget -height` was 4 throughout; `bbox 3.0` and
#     `bbox 4.0` were EMPTY. The knob is calc::pw_list's first-open fractions.
#   * the 22-button grid needs 614 px, and the toplevel's own declared minimum
#     let the window shrink to 548 px of usable width, so `zm` and `data` — and
#     `data` is an ENABLED selector — were entirely off screen while
#     `winfo ismapped` still returned 1. It survived a close/reopen, because
#     save_layout persists the geometry.
#
# ⚠ THIS BLOCK NEEDS A TRUE FIRST OPEN. Everything above has resized the window
# to 700x800 and calc::geom persists across a close, so the plain teardown
# reopen is NOT the layout a new user gets — it is a roomier one, in which the
# buffer defect does not reproduce. Clear the persisted layout as well as the
# sash array; that is exactly what a first-ever open looks like.
calc::close
update idletasks
array unset ::calc::sash
set ::calc::geom {}
check "S21 first open returns .calc" [calc::open] .calc
update idletasks
raise .calc
update

# the buffer, in RENDERED lines rather than in its -height option
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end "l1\nl2\nl3\nl4"
update idletasks
check_true "S21 fixture: the buffer really holds four lines" \
    [expr {[pcall .calc.buf bbox 1.0] ne {} && ![string match ERR:* [pcall .calc.buf bbox 1.0]]
           && [string trim [pcall .calc.buf get 1.0 end]] eq "l1\nl2\nl3\nl4"}]
set unseen {}
foreach i {1 2 3 4} {
    set bb [pcall .calc.buf bbox $i.0]
    if {$bb eq {} || [string match ERR:* $bb]} { lappend unseen $i }
}
check "S21 the buffer shows all four of its lines at first open (W15)" $unseen {}
pcall .calc.buf delete 1.0 end

# ...and the general form of the same defect: no pane may hand its contents
# less than they ask for at first open. `winfo reqheight` is what the widget
# asked for; `winfo height` is what it got.
set squeezed {}
foreach w {.calc.sel .calc.mode .calc.buf .calc.btb .calc.stk} {
    set got [pcall winfo height $w] ; set want [pcall winfo reqheight $w]
    if {[string match ERR:* $got] || [string match ERR:* $want] || $got < $want} {
        lappend squeezed $w=$got/$want
    }
}
check "S21 no pane's contents are squeezed below their requested height" $squeezed {}
set narrow {}
foreach w {.calc.res .calc.sel .calc.mode .calc.btb} {
    set got [pcall winfo width $w] ; set want [pcall winfo reqwidth $w]
    if {[string match ERR:* $got] || [string match ERR:* $want] || $got < $want} {
        lappend narrow $w=$got/$want
    }
}
check "S21 no row is narrower than it asked to be at first open" $narrow {}

# THE DECLARED MINIMUM. The two axes are pinned separately: the number, and
# what is actually reachable at it.
set mins [pcall wm minsize .calc]
check_true "S21 the declared minimum is wide enough for the selector pane" \
    [expr {[llength $mins] == 2
           && [lindex $mins 0] >= [pcall winfo reqwidth .calc.pw.sel]}]
# and it is DERIVED, not a constant that the next wider grid outgrows
check_true "S21 the minimum tracks the grid, it is not a guessed constant" \
    [expr {[lindex $mins 0] >= [lindex [pcall calc::min_floor] 0]
           && [lindex $mins 0] >= [pcall winfo reqwidth .calc.sel]}]

# shrink to the minimum — and past it, which the wm must refuse
wm geometry .calc [format {%dx%d} [lindex $mins 0] [lindex $mins 1]]
update idletasks ; update
wm geometry .calc 400x400
update idletasks ; raise .calc ; update
# ⚠ compared against what the CONTENTS need, not against the number the window
# reports: a minimum that has been set to 1x1 reports 1x1 and then "the window
# is at least its minimum" is true of a window that has clipped everything.
check_true "S21 the window cannot be shrunk to where the grid would clip" \
    [expr {[winfo width .calc]  >= [pcall winfo reqwidth .calc.pw.sel]
           && [winfo height .calc] >= [lindex [pcall calc::min_floor] 1]}]
# ⚠ `winfo ismapped` returns 1 for a widget that is entirely off the window,
# which is why it cannot guard this. `winfo containing` at the widget's own
# centre returns the EMPTY STRING when nothing of it is on screen — that is
# what zm and data returned at 560x620.
set offscreen {}
foreach id $selall {
    set w .calc.sel.$id
    if {![winfo exists $w]} { lappend offscreen $id=MISSING ; continue }
    set cx [expr {[winfo rootx $w] + [winfo width  $w] / 2}]
    set cy [expr {[winfo rooty $w] + [winfo height $w] / 2}]
    set at [pcall winfo containing $cx $cy]
    if {$at ne $w} { lappend offscreen $id=($at) }
}
check "S21 all 22 selectors are on screen at the declared minimum" $offscreen {}
# ⚠ pcall + a sentinel, not a bare `winfo`: a missing .calc.sel makes a bare
# call THROW, the outer catch swallows every remaining check, and the file
# reports one failure instead of the several it caused (measured against
# HEAD's calculator.tcl: `UNEXPECTED ERROR: bad window path name ".calc.sel"`
# with two checks never run).
proc gridfit {} {
    set got  [pcall winfo width    .calc.sel]
    set want [pcall winfo reqwidth .calc.sel]
    if {![string is integer -strict $got] || ![string is integer -strict $want]} {
        return NO-GRID
    }
    return [expr {$got >= $want ? {fits} : "clipped($got/$want)"}]
}
check "S21 the grid is not clipped at the declared minimum" [gridfit] fits

# ...and the clip must not be able to come back through the persisted geometry:
# a saved-too-small window is corrected on the next open, not replayed.
calc::close
update idletasks
check "S21 reopen after a shrink returns .calc" [calc::open] .calc
update idletasks ; raise .calc ; update
check "S21 a reopened window is not clipped either" \
    [list [gridfit] [expr {[winfo width .calc] >= [lindex [pcall wm minsize .calc] 0]}]] \
    {fits 1}

# =============================================================================
# PHASE 1d (item 4) — the keypad (W29-W31, RULING-2) and the function browser
# (W26-W28) over the one catalogue table (R413).  Still INERT: a key press and
# a function click report through calc::status and insert nothing (insertion is
# plan phase 2 / phase 5).
#
#   S22  W29-W31: the keypad — the twelve OPERATOR keys the crew ruled and NO
#        digit key, the four user buttons, all inert and all speaking, and the
#        one -minsize item 4 was sent to re-judge
#   S23  W26-W28: the function browser — the category combobox, the canvas
#        list, the two scrollbars, per-entry colour/hover/click, and that
#        switching category really repopulates
#   S24  THE CATALOGUE, which is the most testable thing in the item and the
#        cheapest place to catch drift: arity, categories, the §3.2 token set
#        read back from the spec rather than from the implementation, every
#        emitted RPN token lexable, the disabled set, and no duplicate names
# =============================================================================

# a true first open again — S21 shrank the window and calc::geom persists
calc::close
update idletasks
array unset ::calc::sash
set ::calc::geom {}
check "S22 first open returns .calc" [calc::open] .calc
update idletasks
raise .calc
update

# --- S22 the keypad (W29-W31) ------------------------------------------------
# ⚠ THE KEY SET IS WRITTEN OUT HERE AS A LITERAL, not read back from
# calc::pad_keys: a test that asks the implementation what the layout is
# asserts nothing about the layout. This is RULING-2 (no digits) plus the
# crew's phase-1d ruling on the set, now in spec §4 W30 — the twelve OPERATOR
# tokens plot_raw_custom_data() lexes, four to a row.
# ⚠ ELEVEN of them are binary; `?` is the engine's ternary COND (save.c:2361,
# dispatched at save.c:2531-2536 under `stackptr2 > 2`, three operands). R510's
# two-operand button rule does not describe it and phase 4 owes it its own; the
# catalogue row and spec §4 W30 both say so, and S24 asserts they agree.
set padkeys {+ - * / ** ? == != > < >= <=}

check "S22 .calc.pad class" \
    [expr {[winfo exists .calc.pad] ? [winfo class .calc.pad] : {MISSING}}] Frame
check "S22 .calc.pad parent is .calc" [pcall winfo parent .calc.pad] .calc
check "S22 drawn in the Keypad pane" [pcall pack slaves .calc.pw.bot.pad] {.calc.pad}
# the stacking guard every `pack -in` row in this window has paid for: a widget
# packed into a non-parent maps BEHIND its siblings unless it is raised, and
# `ismapped` returns 1 for a widget that is completely obscured
set kids [pcall winfo children .calc]
check_true "S22 keypad stacks above the panedwindow" \
    [expr {[lsearch -exact $kids .calc.pad] > [lsearch -exact $kids .calc.pw]
           && [lsearch -exact $kids .calc.pad] >= 0}]
set padat NO-PAD
catch {
    set padcx [expr {[winfo rootx .calc.pad] + [winfo width  .calc.pad] / 2}]
    set padcy [expr {[winfo rooty .calc.pad] + [winfo height .calc.pad] / 2}]
    set padat [winfo containing $padcx $padcy]
}
check_true "S22 keypad is the topmost widget at its own centre" \
    [expr {$padat eq {.calc.pad} || [string match {.calc.pad.*} $padat]}]

# W30: .calc.pad.k<n>, n from 1, in reading order, one per token
set badkey {}
set n 1
foreach tok $padkeys {
    set w .calc.pad.k$n
    if {![winfo exists $w]} { lappend badkey k$n=MISSING ; incr n ; continue }
    if {[winfo class $w] ne {Button}}   { lappend badkey k$n=[winfo class $w] }
    if {[pcall $w cget -text] ne $tok}  { lappend badkey k$n=[pcall $w cget -text] }
    if {[btnstate $w] ne {normal}} { lappend badkey k$n=[btnstate $w] }
    incr n
}
check "S22 the twelve operator keys, in order, all pressable" $badkey {}
# ⚠ RULING-2's WHOLE POINT, asserted from the negative side: NO DIGIT KEY, and
# no thirteenth key either. A pad that grew a `7` back would pass every check
# above (it asserts k1..k12 only), so count the buttons and read every label.
set padbuttons {}
foreach w [pcall winfo children .calc.pad] {
    if {[pcall winfo class $w] eq {Button}} { lappend padbuttons $w }
}
check "S22 the pad holds exactly 12 keys + 4 user buttons, no strays" \
    [llength $padbuttons] 16
set digitkey {}
foreach w $padbuttons {
    set t [pcall $w cget -text]
    if {[string is double -strict $t] || $t eq {.} || $t eq {±}} {
        lappend digitkey $w=$t
    }
}
# ⚠ the COUNT rides along in every "nothing bad is present" check in this
# section. With no keypad at all the loops above are empty and every such check
# passes over the feature's total absence — measured against HEAD's
# calculator.tcl, where five of them did exactly that.
check "S22 no digit, decimal point or sign key (RULING-2)" \
    [list [llength $padbuttons] $digitkey] {16 {}}
check "S22 there is no k13, and there is a k12" \
    [list [winfo exists .calc.pad.k12] [winfo exists .calc.pad.k13]] {1 0}
# ...and every key emits a token the ENGINE really lexes. A key whose label is
# not in §3.2 is not a shortcut, it is a whole-expression -1 three phases later
# (§3.1). The 52 tokens are written out in S24 from the spec.
check "S22 the key set is the ruled twelve" [pcall calc::pad_keys] $padkeys

# W31: four user buttons, spec's labels
set baduser {}
foreach i {1 2 3 4} {
    set w .calc.pad.u$i
    if {![winfo exists $w]} { lappend baduser u$i=MISSING ; continue }
    if {[winfo class $w] ne {Button}} { lappend baduser u$i=[winfo class $w] }
    if {[pcall $w cget -text] ne "user $i"} { lappend baduser u$i=[pcall $w cget -text] }
}
check "S22 the four user buttons, with the spec's labels" $baduser {}
check "S22 there is no u5, and there is a u4" \
    [list [winfo exists .calc.pad.u4] [winfo exists .calc.pad.u5]] {1 0}

# the palette, on all sixteen at once — sampling one let fifteen revert
set padcolor {}
foreach w $padbuttons {
    if {[pcall $w cget -background] ne $c_panel}   { lappend padcolor $w-bg }
    if {[pcall $w cget -foreground] ne $c_fieldfg} { lappend padcolor $w-fg }
    if {[pcall $w cget -activebackground] ne $c_header} { lappend padcolor $w-abg }
}
check "S22 every key wears the palette" [list [llength $padbuttons] $padcolor] {16 {}}
check "S22 the pad frame wears the panel colour" \
    [pcall .calc.pad cget -background] $c_panel

# ⚠ RESTATED BY PHASE 2 (PLAN 2.2), IN PLACE. This band used to assert the
# keypad was INERT: "every key names itself and the phase that will implement
# it", and "no key touched the buffer". Phase 2 IS that phase, so the twelve
# operator keys now insert their token at the caret and say so; WHAT they insert
# and WHERE is tests/headless/test_calc_buffer.tcl's subject (CB1), not this
# file's. Two halves of the old claim survive here and are what this file still
# owns: every key must SPEAK (R506), and NO key may touch the STACK -- the stack
# composition R510 asks of a binary operator button is PLAN 4.3, not this phase,
# so a key that pushed a stack entry today would be phase 4 leaking in early.
# The four USER buttons are phase 9 and are still inert, buffer included.
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {S22 INERT SENTINEL}
pcall .calc.buf edit reset
set padbuf [pcall .calc.buf get 1.0 end]
set padstk [pcall .calc.stk.list size]
set padsilent {}
set padpressed 0
set n 1
foreach tok $padkeys {
    pcall calc::status {}
    if {![string match ERR:* [pcall .calc.pad.k$n invoke]]} { incr padpressed }
    if {[pcall .calc.status.msg get] ne "operator $tok inserted"} {
        lappend padsilent k$n=[pcall .calc.status.msg get]
    }
    incr n
}
check "S22 every operator key names itself and what it did (R506)" $padsilent {}
# the keys edited the buffer, which is now their job; put the sentinel back so
# the user buttons' purity check below is about the USER BUTTONS
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {S22 INERT SENTINEL}
pcall .calc.buf edit reset
pcall calc::buf_sync
set userbuf [pcall .calc.buf get 1.0 end]
set usersilent {}
foreach i {1 2 3 4} {
    pcall calc::status {}
    if {![string match ERR:* [pcall .calc.pad.u$i invoke]]} { incr padpressed }
    if {[pcall .calc.status.msg get] ne "user $i: not implemented (phase 9)"} {
        lappend usersilent u$i=[pcall .calc.status.msg get]
    }
}
check "S22 every user button names itself and its phase (R506)" $usersilent {}
check_true "S22 the pre-press snapshot is real text" \
    [expr {![string match ERR:* $padbuf] && [string match {*INERT SENTINEL*} $padbuf]
           && [string is integer -strict $padstk]}]
# ⚠ the press COUNT is part of the purity assertion: "nothing was pressed" and
# "everything was pressed and touched nothing" are the same green otherwise.
check "S22 the four user buttons touched the buffer not at all (phase 9)" \
    [list $padpressed \
          [expr {[string match ERR:* $userbuf] ? {NO-SNAPSHOT-TO-COMPARE}
                                              : [pcall .calc.buf get 1.0 end]}]] \
    [list 16 $userbuf]
check "S22 NO key and no user button touched the stack -- R510 is PLAN 4.3" \
    [list $padpressed \
          [expr {[string is integer -strict $padstk] ? [pcall .calc.stk.list size]
                                                     : {NO-SNAPSHOT-TO-COMPARE}}]] \
    [list 16 $padstk]
pcall .calc.buf delete 1.0 end
pcall .calc.buf edit reset
pcall calc::buf_sync

# THE ONE -minsize ITEM 4 WAS SENT TO RE-JUDGE (phase-0 receipt: "the keypad
# pane sits at its 140px minimum, against ~115px in the reference — phase 1 puts
# real buttons there and that is when the number should be judged").
# S4 still pins the NUMBER, which did not change. This pins the JUDGEMENT: it
# must be at least what the pane's contents ask for, so a keypad that grows
# carries the minimum with it instead of clipping — spec §4.2 rule 1's rule,
# applied to a pane. (Measured: -minsize 128 let the first-open sash give the
# pane 138 and the keypad rendered 2 px narrower than it asked for.)
set padmin [pcall .calc.pw.bot panecget .calc.pw.bot.pad -minsize]
set padreq [pcall winfo reqwidth .calc.pw.bot.pad]
# ⚠ "the pane holds the keypad" is part of the assertion. An EMPTY pane requests
# almost nothing and any minimum covers it, which is how this passed against a
# tree with no keypad in it at all (measured).
check "S22 the keypad pane's minimum covers what it holds" \
    [list [pcall pack slaves .calc.pw.bot.pad] \
          [expr {[string is integer -strict $padmin] && [string is integer -strict $padreq]
                 && $padreq > 0 && $padmin >= $padreq}]] \
    {.calc.pad 1}
# ...and at first open it really got it: a cget cannot see a clipped keypad
proc padfit {} {
    set got  [pcall winfo width    .calc.pad]
    set want [pcall winfo reqwidth .calc.pad]
    if {![string is integer -strict $got] || ![string is integer -strict $want]} {
        return NO-KEYPAD
    }
    return [expr {$got >= $want ? {fits} : "clipped($got/$want)"}]
}
check "S22 the keypad is not squeezed at first open" [padfit] fits
# ...and the SAME RULE ON THE PANE THAT HOLDS IT, vertically. Item 4 re-judged
# the pad pane's WIDTH and left the height minimum of `.calc.pw.bot` at phase
# 0's 140 while filling it took its request from 67 to 158: dragging the bottom
# sash to its own legal floor then gave the pane 140 and clipped `user 3` and
# `user 4` by 3 px. A minimum that hides a control is not a minimum.
set botmin [pcall .calc.pw panecget .calc.pw.bot -minsize]
set botreq [pcall winfo reqheight .calc.pw.bot]
check "S22 the bottom pane's minimum covers what it holds, vertically too" \
    [list [pcall winfo children .calc.pw.bot] \
          [expr {[string is integer -strict $botmin] && [string is integer -strict $botreq]
                 && $botreq > 100 && $botmin >= $botreq}]] \
    {{.calc.pw.bot.fn .calc.pw.bot.pad} 1}
# ...and it is not vacuous: DRAG the sash to the floor and read the pixels. A
# cget cannot see a clipped user button (the S21 lesson, applied to a drag).
# ⚠ EVERY number is proved to BE a number before it reaches `expr`, and every
# widget is proved to exist. A bare `winfo rooty .calc.pad` against a tree with
# no keypad throws, the outer catch swallows the rest of the FILE, and S23/S24
# never run at all — which is the same trap this file's other geometry loops
# already record, arriving here through a proc instead of a loop.
proc botdrag_overflow {} {
    if {![winfo exists .calc.pw] || ![winfo exists .calc.pad]} { return NO-KEYPAD }
    set co [pcall .calc.pw sash coord 2]
    if {[llength $co] != 2} { return NO-SASH }
    foreach {sx sy} $co break
    if {![string is integer -strict $sx] || ![string is integer -strict $sy]} {
        return NO-SASH
    }
    set h [pcall winfo height .calc.pw]
    if {![string is integer -strict $h]} { return NO-PW }
    pcall .calc.pw sash place 2 $sx $h
    update idletasks
    set over {}
    set padbot [expr {[winfo rooty .calc.pad] + [winfo height .calc.pad]}]
    foreach u {u1 u2 u3 u4} {
        set w .calc.pad.$u
        if {![winfo exists $w]} { lappend over $u=MISSING ; continue }
        set wb [expr {[winfo rooty $w] + [winfo height $w]}]
        if {$wb > $padbot} { lappend over $u=[expr {$wb - $padbot}] }
    }
    # put it back where the first-open layout had it
    pcall .calc.pw sash place 2 $sx $sy
    update idletasks
    return $over
}
check "S22 the user buttons survive a drag to the bottom pane's own minimum" \
    [botdrag_overflow] {}
# every key on screen, by pixels, not by ismapped
set padoff {}
foreach w $padbuttons {
    set cx [expr {[winfo rootx $w] + [winfo width  $w] / 2}]
    set cy [expr {[winfo rooty $w] + [winfo height $w] / 2}]
    if {[pcall winfo containing $cx $cy] ne $w} { lappend padoff $w }
}
check "S22 all sixteen keypad buttons are on screen at first open" \
    [list [llength $padbuttons] $padoff] {16 {}}

# --- S23 the function browser (W26-W28) --------------------------------------
check "S23 .calc.fn class" \
    [expr {[winfo exists .calc.fn] ? [winfo class .calc.fn] : {MISSING}}] Frame
check "S23 .calc.fn parent is .calc" [pcall winfo parent .calc.fn] .calc
check "S23 drawn in the Functions pane" [pcall pack slaves .calc.pw.bot.fn] {.calc.fn}
# THE SAME STACKING GUARD THE KEYPAD CARRIES, on the item's larger payload.
# `.calc.fn` is `pack -in` a non-parent exactly as `.calc.pad` is, so it maps
# BEHIND its siblings unless it was created after them or raised — and
# `winfo ismapped` returns 1 for a browser that is wholly obscured. Measured:
# appending `lower .calc.fn` to calc::build_panes left all checks green while
# `winfo containing` at both .calc.fn's centre and .calc.fn.list's centre
# returned `.calc.pw.bot.fn`, i.e. the empty pane in front of the 56 names.
set kids [pcall winfo children .calc]
check_true "S23 the function browser stacks above the panedwindow" \
    [expr {[lsearch -exact $kids .calc.fn] > [lsearch -exact $kids .calc.pw]
           && [lsearch -exact $kids .calc.fn] >= 0}]
set fnat NO-FN
catch {
    set fncx [expr {[winfo rootx .calc.fn] + [winfo width  .calc.fn] / 2}]
    set fncy [expr {[winfo rooty .calc.fn] + [winfo height .calc.fn] / 2}]
    set fnat [winfo containing $fncx $fncy]
}
check_true "S23 the function browser is the topmost widget at its own centre" \
    [expr {$fnat eq {.calc.fn} || [string match {.calc.fn.*} $fnat]}]
# ...and the LIST itself, not just the frame: the frame could be on top with the
# canvas the thing that is covered.
set fnlat NO-LIST
catch {
    set flx [expr {[winfo rootx .calc.fn.list] + [winfo width  .calc.fn.list] / 2}]
    set fly [expr {[winfo rooty .calc.fn.list] + [winfo height .calc.fn.list] / 2}]
    set fnlat [winfo containing $flx $fly]
}
check "S23 the function LIST is the topmost widget at its own centre" \
    $fnlat {.calc.fn.list}
check "S23 .calc.fn.cat class" \
    [expr {[winfo exists .calc.fn.cat] ? [winfo class .calc.fn.cat] : {MISSING}}] TCombobox
check "S23 .calc.fn.list class" \
    [expr {[winfo exists .calc.fn.list] ? [winfo class .calc.fn.list] : {MISSING}}] Canvas

# W27: §7.1's categories verbatim, initial `Special Functions`. Written out as
# a literal from the spec, not read back from calc::fn_categories.
set fncats {{Special Functions} Arithmetic Trigonometric Exponential Complex
            Sequence Constants All}
check "S23 the category values are §7.1's, in order" \
    [pcall .calc.fn.cat cget -values] $fncats
check "S23 the initial category is Special Functions" \
    [pcall .calc.fn.cat get] {Special Functions}
check "S23 the category chooser is readonly" [pcall .calc.fn.cat cget -state] readonly
check_true "S23 the chooser binds combo_letter_cycle" \
    [string match {*combo_letter_cycle*} [pcall bind .calc.fn.cat <Key>]]
# ⚠ not the status history's style: Calc.TCombobox carries a -postoffset that
# drags its popdown ~460 px left, which is right for a 2-character button at the
# window's right edge and wrong for this one.
check "S23 the chooser does not borrow the status history's offset style" \
    [pcall .calc.fn.cat cget -style] {Calc.Field.TCombobox}

# the list is painted from the palette, and the two scrollbars with it
check "S23 the list wears the field colour" \
    [pcall .calc.fn.list cget -background] $c_field
set fnsb {}
foreach {sb cmd} {.calc.fn.hsb {.calc.fn.list xview} .calc.fn.vsb {.calc.fn.list yview}} {
    if {![winfo exists $sb]} { lappend fnsb $sb=MISSING ; continue }
    if {[pcall winfo class $sb] ne {Scrollbar}} { lappend fnsb $sb=[pcall winfo class $sb] }
    if {[pcall $sb cget -command] ne $cmd} { lappend fnsb $sb=[pcall $sb cget -command] }
    if {[pcall $sb cget -background] ne $c_panel} { lappend fnsb $sb-bg }
    if {[pcall $sb cget -troughcolor] ne $c_header} { lappend fnsb $sb-trough }
}
check "S23 both scrollbars exist, drive the list and wear the palette" $fnsb {}
check "S23 the horizontal scrollbar is the horizontal one" \
    [pcall .calc.fn.hsb cget -orient] horizontal
# ⚠ THE WIRE BACK, which the scrollbar->list direction above does not cover.
# Delete the canvas's two -*scrollcommand options and the bars are dead
# decoration: no thumb, `get` stuck at `0 0 0 0` forever, dragging one still
# scrolls (that is the -command above) but neither ever reports where the view
# IS. Measured: with the two lines deleted the whole suite stayed green.
check "S23 the list reports its view back to both scrollbars" \
    [list [pcall .calc.fn.list cget -xscrollcommand] \
          [pcall .calc.fn.list cget -yscrollcommand]] \
    {{.calc.fn.hsb set} {.calc.fn.vsb set}}

# W28 "horizontally scrollable" is a CLAIM ABOUT PIXELS: an h-scrollbar over a
# scrollregion no wider than the canvas is pure decoration (the measured trap
# recon/widgets.md §4d records for the browser's treeview). Assert the list is
# really wider than its window at the default size.
set sr [pcall .calc.fn.list cget -scrollregion]
# ⚠ every number here is proved to BE a number first. `pcall` returns
# "ERR:invalid command name .calc.fn.list", which is a four-element list whose
# third element compares greater than a width that is also an error string — so
# both of these passed against a tree with no function browser in it (measured).
proc srnum {sr i} {
    if {[llength $sr] != 4} { return {} }
    set v [lindex $sr $i]
    if {![string is double -strict $v]} { return {} }
    return $v
}
check_true "S23 the scrollregion is a real four-tuple" \
    [expr {[srnum $sr 2] ne {} && [srnum $sr 3] ne {}
           && [srnum $sr 2] > 0 && [srnum $sr 3] > 0}]
check_true "S23 the six columns are wider than the visible list, so the h-scrollbar scrolls" \
    [expr {[srnum $sr 2] ne {} && [string is integer -strict [pcall winfo width .calc.fn.list]]
           && [srnum $sr 2] > [pcall winfo width .calc.fn.list]}]
# ⚠ READ IT OFF THE SCROLLBAR, not off the canvas. The check is named for what
# the h-scrollbar shows, and `.calc.fn.list xview` is the canvas's own opinion —
# true even when the bar was never wired to hear it. `.calc.fn.hsb get` is a
# two-element float pair ONLY if the canvas really called `.calc.fn.hsb set`;
# an unwired scrollbar returns the four zeros `0 0 0 0` of an unset old-style
# bar. Same for the vertical one, which R112 makes load-bearing here.
set hsbv [pcall .calc.fn.hsb get]
set vsbv [pcall .calc.fn.vsb get]
proc sbpartial {v} {
    if {[llength $v] != 2} { return 0 }
    foreach e $v { if {![string is double -strict $e]} { return 0 } }
    return [expr {[lindex $v 0] >= 0.0 && [lindex $v 1] < 1.0
                  && [lindex $v 1] > [lindex $v 0]}]
}
check_true "S23 the horizontal scrollbar reports a partial view" [sbpartial $hsbv]
check_true "S23 the vertical scrollbar reports a partial view too (R112)" \
    [sbpartial $vsbv]

# every entry of the default category is on the canvas, ONE item each.
# ⚠ the ERR string is flattened to the empty list HERE, once: without it the
# geometry loops below feed "ERR:invalid" to `expr` as a float and the whole
# file dies in the outer catch with S24 never run (measured against HEAD).
set fnitems [pcall .calc.fn.list find withtag fnentry]
if {[string match ERR:* $fnitems]} { set fnitems {} }
set fnnames {}
foreach id $fnitems { lappend fnnames [pcall .calc.fn.list itemcget $id -text] }
check "S23 the default category renders all 69 of its entries" [llength $fnitems] 69
check "S23 ...and they are the catalogue's names, alphabetically" \
    [list [llength $fnnames] $fnnames] [list 69 [lsort -dictionary $fnnames]]
set catnames {}
foreach row [pcall calc::fn_entries {Special Functions}] { lappend catnames [lindex $row 0] }
check "S23 the rendered names are exactly the table's for that category" \
    [lsort -dictionary $fnnames] [lsort -dictionary $catnames]

# COLUMN-MAJOR, six columns: the reference's layout, and the thing that makes
# the horizontal scrollbar the right one. Read the geometry back off the canvas.
set xs {}
foreach id $fnitems {
    set x [lindex [pcall .calc.fn.list coords $id] 0]
    if {[lsearch -exact $xs $x] < 0} { lappend xs $x }
}
check "S23 the entries are laid out in six columns" [llength $xs] 6
# ...and DOWN each column, not across: the first six names alphabetically must
# NOT be the first row. (An across-the-row layout puts them side by side.)
set firstcol {}
set x0 [lindex [lsort -real $xs] 0]
foreach id $fnitems {
    if {[lindex [pcall .calc.fn.list coords $id] 0] == $x0} {
        lappend firstcol [list [lindex [pcall .calc.fn.list coords $id] 1] \
                               [pcall .calc.fn.list itemcget $id -text]]
    }
}
set firstcolnames {}
foreach e [lsort -real -index 0 $firstcol] { lappend firstcolnames [lindex $e 1] }
check "S23 the first column holds the first names, top to bottom (column-major)" \
    [list [llength $firstcolnames] $firstcolnames] \
    [list 12 [lrange [lsort -dictionary $catnames] 0 \
                     [expr {[llength $firstcolnames] - 1}]]]

# RULING-3: every N-route and every out-of-scope entry is RENDERED AND GREYED.
# The names are written out here from the ledger + §7.2, not read back.
set deadnames {dft psd convolve spectrum spectralPower harmonic harmonicFreq thd
               dftbb psdbb evmQAM evmQpsk pzbode pzfilter}
set badgrey {}
foreach id $fnitems {
    set nm [pcall .calc.fn.list itemcget $id -text]
    set fg [pcall .calc.fn.list itemcget $id -fill]
    set want [expr {[lsearch -exact $deadnames $nm] >= 0 ? $c_disabledfg : $c_fieldfg}]
    if {$fg ne $want} { lappend badgrey $nm=$fg }
}
check "S23 exactly the N-route and out-of-scope entries are greyed (RULING-3)" \
    [list [llength $fnitems] $badgrey] [list 69 {}]
check_true "S23 the greyed colour is not the live one (or the check above is vacuous)" \
    [expr {$c_disabledfg ne $c_fieldfg}]
check "S23 all fourteen greyed entries are RENDERED, not removed" \
    [llength [lsearch -all -inline -exact $fnnames dft]] 1
# ⚠ AND THE GREYING IS DERIVED FROM THE TABLE — the check above compares the
# render against a literal name list from the ledger, which is the right
# SPEC-side check and says nothing about WHERE the renderer got it. R413's "one
# table, not two" is a claim about the coupling: measured, replacing
# fn_fill's `lsearch $dead $route` with a hardcoded list of the fourteen names
# (literally the second table R413 forbids) left every check green. So assert
# the render against the ROUTE FIELD of the row, entry by entry.
set badcouple {}
foreach id $fnitems {
    set nm  [pcall .calc.fn.list itemcget $id -text]
    set fg  [pcall .calc.fn.list itemcget $id -fill]
    set row [pcall calc::fn_row $nm]
    if {[llength $row] != 6} { lappend badcouple $nm=NO-ROW ; continue }
    set deadrt [expr {[lsearch -exact [pcall calc::fn_dead_routes] [lindex $row 2]] >= 0}]
    set want [expr {$deadrt ? $c_disabledfg : $c_fieldfg}]
    if {$fg ne $want} { lappend badcouple $nm=route[lindex $row 2]/$fg }
}
check "S23 the greying is read off the table's route field, not a second list" \
    [list [llength $fnitems] $badcouple] [list 69 {}]
# ...and the coupling check above only sees a DIVERGENCE, so MAKE one: move the
# dead-route set at runtime and repaint. If fn_fill reads the table, every
# T-route special greys out with it; if it carries its own list of names,
# nothing moves. This is the check that a hardcoded second list cannot pass even
# when its contents happen to agree with the table today.
set greybefore 0
foreach id $fnitems {
    if {[pcall .calc.fn.list itemcget $id -fill] eq $c_disabledfg} { incr greybefore }
}
set greyafter 0
set greynames {}
# ⚠ guarded: against a tree with no browser these renames throw and the outer
# catch takes the rest of the FILE with them, S24 included.
if {[llength [info procs ::calc::fn_dead_routes]] == 1} {
    rename ::calc::fn_dead_routes ::calc::fn_dead_routes_SAVED
    proc ::calc::fn_dead_routes {} { return {N X T} }
    pcall calc::fn_fill
    update idletasks
    foreach id [pcall .calc.fn.list find withtag fnentry] {
        if {[pcall .calc.fn.list itemcget $id -fill] eq $c_disabledfg} {
            incr greyafter
            lappend greynames [pcall .calc.fn.list itemcget $id -text]
        }
    }
    rename ::calc::fn_dead_routes {}
    rename ::calc::fn_dead_routes_SAVED ::calc::fn_dead_routes
    pcall calc::fn_fill
    update idletasks
}
set greyrestored 0
foreach id [pcall .calc.fn.list find withtag fnentry] {
    if {[pcall .calc.fn.list itemcget $id -fill] eq $c_disabledfg} { incr greyrestored }
}
# 14 dead by N/X; +34 T-route specials (56 = 4 P + 4 C + 34 T + 8 N + 6 X) = 48
check "S23 moving the dead-route set repaints the greying (the table IS the source)" \
    [list $greybefore $greyafter $greyrestored \
          [expr {[lsearch -exact $greynames clip] >= 0}]] \
    {14 60 14 1}
# ⚠ two fn_fill calls have happened, so every canvas item id above is stale.
# Re-read them, or the per-entry binding and gesture legs below address items
# that no longer exist and pass over the wreckage.
set fnitems [pcall .calc.fn.list find withtag fnentry]
if {[string match ERR:* $fnitems]} { set fnitems {} }
set fnnames {}
foreach id $fnitems { lappend fnnames [pcall .calc.fn.list itemcget $id -text] }
check "S23 the repaint left the same 69 entries behind" \
    [list [llength $fnitems] [lsort -dictionary $fnnames]] \
    [list 69 [lsort -dictionary $catnames]]
# ...and the refusal a click gives comes from the SAME field, for every dead
# entry the browser drew — not from a per-name string beside the renderer.
set badrefuse {}
set nrefused 0
foreach id $fnitems {
    set nm  [pcall .calc.fn.list itemcget $id -text]
    set row [pcall calc::fn_row $nm]
    if {[llength $row] != 6} continue
    set why [pcall calc::fn_reason [lindex $row 2]]
    if {$why eq {}} continue
    incr nrefused
    pcall calc::status {}
    pcall calc::fn_click $nm
    if {[pcall .calc.status.msg get] ne "function $nm is not available: $why"} {
        lappend badrefuse $nm=[pcall .calc.status.msg get]
    }
}
# ⚠ the COUNT rides along: with nothing greyed the loop body never runs and an
# empty `badrefuse` would be the same green.
check "S23 every greyed entry refuses with its own route's reason" \
    [list $nrefused $badrefuse] {14 {}}
pcall calc::status {}

# per-ENTRY bindings, which is why this is a canvas and not a treeview (whose
# tags are per ROW) — assert the binding is attached to the item's own tag and
# carries its own name
proc fntag {id} {
    foreach t [pcall .calc.fn.list gettags $id] {
        if {[string match fn* $t] && $t ne {fnentry}} { return $t }
    }
    return {}
}
set badbind {}
foreach id $fnitems {
    set nm [pcall .calc.fn.list itemcget $id -text]
    set tg [fntag $id]
    if {$tg eq {}} { lappend badbind $nm=NO-TAG ; continue }
    foreach {ev want} [list <Button-1> "calc::fn_click $nm" \
                            <Enter>    "calc::fn_hover $nm"] {
        if {[pcall .calc.fn.list bind $tg $ev] ne $want} {
            lappend badbind $nm$ev=[pcall .calc.fn.list bind $tg $ev]
        }
    }
}
check "S23 every entry carries its own click and hover binding" \
    [list [llength $fnitems] $badbind] [list 69 {}]

# R413: hover writes THE TABLE'S help for that entry — and does not record it.
# ⚠ The no-record half is the crew's phase-1d amendment to R507 and it has
# teeth: 56 tooltips would evict the 50-entry history the user goes to to
# re-read what the tool told them.
pcall calc::status {}
set ::calc::statushist {}
pcall calc::status {a real event happened}
set histbeforehover [pcall calc::status_history]
pcall calc::fn_hover average
check "S23 hovering an entry shows its one-line help (R413)" \
    [pcall .calc.status.msg get] {Mean value of the wave over the X range}
check "S23 the help comes from the table, not a second one" \
    [pcall .calc.status.msg get] [lindex [pcall calc::fn_row average] 5]
# ⚠ the SHOWN line rides along, or "nothing was recorded" is also true of a
# hover that never happened (measured against HEAD, where it passed).
check "S23 hovering records nothing in the history" \
    [list [pcall .calc.status.msg get] [pcall calc::status_history]] \
    [list {Mean value of the wave over the X range} $histbeforehover]
check_true "S23 the pre-hover history snapshot is real" \
    [expr {[llength $histbeforehover] == 1}]
# ⚠ A <Leave> ON A DIFFERENT ENTRY MUST NOT RETIRE THIS ONE'S LINE. The guard
# is per entry — that is what the `name` argument of calc::fn_unhover is for —
# and the canvas really does deliver a <Leave> for the entry you came from after
# the <Enter> of the one you are on. Guarding on the shared `fnhelp` alone made
# the argument dead code and let entry B's <Leave> wipe entry A's help.
check "S23 hovering B does not let A's <Leave> wipe B's line" \
    [list [pcall calc::fn_unhover dft] [pcall .calc.status.msg get]] \
    [list {} {Mean value of the wave over the X range}]
pcall calc::fn_unhover average
check "S23 leaving retires the help line" [pcall .calc.status.msg get] {}
# ...and a <Leave> must not wipe a line somebody else wrote in between
set hovok [pcall calc::fn_hover average]
pcall calc::status {something else entirely}
pcall calc::fn_unhover average
check "S23 leaving does not wipe a message written after the hover" \
    [list $hovok [pcall .calc.status.msg get]] \
    [list {Mean value of the wave over the X range} {something else entirely}]

# A click on a LIVE entry INSERTS the table's own token (R410 / PLAN 5.1); a
# greyed one refuses and says WHY (RULING-3).
#
# ⚠⚠ THESE ROWS USED TO ASSERT THAT A LIVE CLICK DID NOTHING, which was the
# phase-5 stub's behaviour and not a requirement.  They are REPLACED rather than
# deleted, and the anti-vacuity discipline they carried is replaced too, now
# pointing the other way: the old pair rode a click COUNT because "nothing was
# clicked" and "everything was clicked and touched nothing" are the same green,
# and the new pair rides a PER-CLICK RECORD because "every click moved the
# buffer" and "no click moved it" are the same green against a single
# after-the-fact comparison.
#
# ⚠ THE CARET IS PLACED EXPLICITLY.  `calc::buf_insert_token` inserts AT THE
# CARET -- its own comment records that `insert end` is the trap, because
# appending passes the obvious test and silently builds the wrong expression
# every other time -- so a row that does not say where the caret is is not
# measuring R410's append, it is measuring wherever the previous row left it.
#
# ⚠ EVERY EXPECTED TOKEN BELOW IS READ OFF `calc::fn_row`, never re-typed here:
# R413's "one table, not two" is exactly the defect a test spelling `avg()` out
# again would re-introduce one level up, and for most catalogue rows the NAME
# and the TOKEN differ.
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {S23 CLICK SENTINEL}
pcall .calc.buf mark set insert end-1c
pcall .calc.buf edit reset
set fnbuf [pcall .calc.buf get 1.0 end]
set fnclicked 0
set fnmoved {}
foreach nm {average dft pzbode} {
    set fnbefore [pcall .calc.buf get 1.0 end]
    if {![string match ERR:* [pcall calc::fn_click $nm]]} { incr fnclicked }
    set fnafter [pcall .calc.buf get 1.0 end]
    if {$fnafter eq $fnbefore} { lappend fnmoved $nm=SAME } else { lappend fnmoved $nm=MOVED }
}
# ⚠⚠ THE FIXTURE BELOW IS "THE USER TYPED, THEN CLICKED", AND THE OBVIOUS
# FIXTURE IS VACUOUS -- MEASURED, NOT REASONED.  The first draft of the undo row
# did `edit reset` immediately BEFORE the click, which empties Tk's undo stack,
# so a single insert is one step with or without `calc::buf_insert_token`'s
# `edit separator` bracketing: with BOTH separators deleted this suite still
# reported ALL PASS and only test_calc_buffer's CB2 reddened.  That is issue
# 1643's trap -- a fixture making a row green on broken code -- and the fix is to
# drive the boundary the bracketing actually buys: Tk's `-autoseparators` breaks
# a step only when the edit MODE changes, and two inserts are the same mode, so
# without the separator the user's typing and the clicked token COLLAPSE INTO ONE
# undo item and a single Undo throws the typing away as well.  Measured both
# ways at this site: with the bracketing, one undo leaves the typed text and a
# second removes it; without, one undo removes both and there is nothing left.
# ⚠ So the `edit reset` goes BEFORE the typing, never between the typing and the
# click, and the SECOND undo is a required leg rather than a tidy-up -- it is
# what tells "one step" from "collapsed into one".
set fnavgtok [lindex [pcall calc::fn_row average] 4]
pcall .calc.buf delete 1.0 end
pcall .calc.buf edit reset
pcall .calc.buf insert end {S23 TYPED SENTINEL}
pcall .calc.buf mark set insert end-1c
set fnsnap [pcall .calc.buf get 1.0 end]
pcall calc::status {}
set fnins [pcall calc::fn_click average]
check "S23 clicking a live P-route entry INSERTS its own catalogue row's `insert` token at the caret, whitespace-separated (R410) -- the token read off `calc::fn_row` rather than re-typed here, so a dispatch that inserted the NAME a user looks up instead of the string the engine lexes reddens" \
    [pcall .calc.buf get 1.0 end-1c] "S23 TYPED SENTINEL $fnavgtok"
check "S23 ...and the line it writes names BOTH the function and the token it inserted, and is what the click RETURNS (R506) -- both halves, because for most catalogue rows the two differ and a sentence carrying one of them loses the half the user needs to check that the right string landed" \
    [list [pcall .calc.status.msg get] $fnins] \
    [list "function average: inserted $fnavgtok" "function average: inserted $fnavgtok"]
set fnundo1 [pcall .calc.buf edit undo]
set fnafter1 [pcall .calc.buf get 1.0 end]
set fnundo2 NO-SECOND-STEP
if {![catch {.calc.buf edit undo}]} {
    if {[pcall .calc.buf get 1.0 end-1c] eq {}} {
        set fnundo2 TYPING-WAS-ITS-OWN-STEP
    } else {
        set fnundo2 SECOND-STEP-LEFT([pcall .calc.buf get 1.0 end-1c])
    }
}
check "S23 R421 ONE undo after a click that followed the user's OWN TYPING puts the typed expression back BYTE-FOR-BYTE, and the typing is STILL THERE to be undone by a second step -- which is the leg that tells one undoable insert from an insert that collapsed into the typing, and the half that passed with `calc::buf_insert_token`'s `edit separator` bracketing deleted until this fixture stopped resetting the history between the two" \
    [list $fnundo1 $fnafter1 $fnundo2] \
    [list {} $fnsnap TYPING-WAS-ITS-OWN-STEP]
# ⚠ THE OTHER SEPARATOR NEEDS ITS OWN SEQUENCE, and the row above cannot see it.
# The LEADING one keeps the click out of the user's typing; the TRAILING one
# keeps the NEXT edit out of the click.  Measured 2026-10-04 at this site: with
# the trailing separator deleted, this suite AND test_calc_buffer were both
# ALL PASS, so the leg below is the only reader of it -- and with it present, one
# undo after further typing removes only the typing and leaves the token.
pcall .calc.buf delete 1.0 end
pcall .calc.buf edit reset
pcall .calc.buf insert end {S23 TYPED SENTINEL}
pcall .calc.buf mark set insert end-1c
pcall calc::fn_click average
set fnmid [pcall .calc.buf get 1.0 end]
pcall .calc.buf insert insert { MORE}
set fnundo3 [pcall .calc.buf edit undo]
check "S23 R421 ...and the click's step is CLOSED as well as opened: typing further text after it and undoing once removes only that text and leaves the inserted token standing, which is a DIFFERENT sequence from the row above and the only one either separator's trailing half is visible in" \
    [list $fnundo3 [pcall .calc.buf get 1.0 end]] [list {} $fnmid]
check_true "S23 fixture: that sequence really had a token in the buffer to leave standing" \
    [expr {[string match "*$fnavgtok*" $fnmid] && [string match {*TYPED SENTINEL*} $fnmid]}]
pcall calc::status {}
pcall calc::fn_click dft
check "S23 clicking an N-route entry explains why it cannot be used" \
    [pcall .calc.status.msg get] \
    {function dft is not available: needs a C opcode not in v1}
pcall calc::status {}
pcall calc::fn_click pzbode
check "S23 clicking an out-of-scope entry explains why too" \
    [pcall .calc.status.msg get] {function pzbode is not available: out of scope in v1}
check_true "S23 the pre-click buffer snapshot is real text" \
    [expr {![string match ERR:* $fnbuf] && [string match {*CLICK SENTINEL*} $fnbuf]}]
# ⚠ the record is PER CLICK and the count rides along, for the reason the block
# comment above gives: three names, one live and two greyed, and the row says
# which of the three moved the buffer rather than comparing one snapshot once.
check "S23 exactly the LIVE click moved the buffer and both greyed ones left it alone, recorded per click as the loop went rather than by one comparison afterwards -- and the click count rides along, so neither an empty sweep nor a sweep where everything moved reads as this green" \
    [list $fnclicked $fnmoved] {3 {average=MOVED dft=SAME pzbode=SAME}}
check "S23 no function click touched the stack" \
    [list $fnclicked [pcall .calc.stk.list size]] {3 0}
# ⚠ EVERY ROW THE DECISION SENDS TO `insert`, CLICKED FOR REAL.  Band MT13 of
# tests/headless/test_calc_measure.tcl derives on the COUNTED arm that every
# catalogue row reaches a live arm; this is the only place the ACT is performed
# for all of them, and it is where a name carrying parentheses or an operator
# character shows up -- `"$name("` is an ARRAY REFERENCE in Tcl, so a sentence
# composed one character differently raises on `abs()` and on `pi()` while
# passing on `average`.  The population is derived from the catalogue and the
# decision, never listed, and its size rides along because a sweep that selected
# nothing would report the same empty failure list.
# ⚠ THE BUFFER IS SEEDED RATHER THAN EMPTIED BEFORE EACH CLICK, and that is
# measured rather than tidy: against an EMPTY buffer `calc::token_sep` adds no
# separator, so the token and `calc::buf_insert_token`'s return value are the
# same string and a sentence reporting the WRONG one of the two passes.  With a
# seed the separated form differs from the token, so this sweep reads the
# sentence for every name in the population instead of only for `average`.
set fnsweepbad {} ; set fnsweepn 0
foreach fnrow [pcall calc::catalogue] {
    set fnnm [lindex $fnrow 0]
    set fnact [pcall calc::fn_action $fnnm]
    if {[lindex $fnact 0] ne {insert}} continue
    incr fnsweepn
    pcall .calc.buf delete 1.0 end
    pcall .calc.buf insert end {S23 SW}
    pcall .calc.buf mark set insert end-1c
    pcall .calc.buf edit reset
    pcall calc::status {}
    if {[catch {calc::fn_click $fnnm} fnr]} { lappend fnsweepbad $fnnm=RAISED:$fnr ; continue }
    set fnsaid [pcall .calc.status.msg get]
    if {$fnsaid ne "function $fnnm: inserted [lindex $fnact 1]"} {
        lappend fnsweepbad $fnnm=SAID($fnsaid)
    }
    if {[pcall .calc.buf get 1.0 end-1c] ne "S23 SW [lindex $fnact 1]"} {
        lappend fnsweepbad $fnnm=BUF([pcall .calc.buf get 1.0 end-1c])
    }
}
check "S23 every catalogue row the decision sends to `insert` is clicked FOR REAL against a SEEDED buffer, and each one appends exactly its own token after the seed and reports exactly that token -- the population derived from the catalogue and the decision rather than listed, with its size riding along, and the only place names carrying parentheses or operator characters are exercised at all" \
    [list $fnsweepn $fnsweepbad] {61 {}}
pcall .calc.buf delete 1.0 end
pcall .calc.buf edit reset
pcall calc::status {}
# ⚠ THE DISPATCHER'S `inert` ARM, WHICH NO CATALOGUE ROW REACHES.  Band MT13 of
# tests/headless/test_calc_measure.tcl is what DERIVES that nothing does -- so
# this is the only place the arm is ever executed, and without it
# `calc::inert`'s phase-5 promise could rot into a silent no-op for a future
# live row carrying no token.  `calc::fn_action` is shadowed to force the act and
# GIVEN BACK, which the row asserts rather than assumes.
set fninertsaid NO-SHADOW
if {[info commands ::calc::fn_action] ne {} && [info commands ::s23_keep_action] eq {}} {
    rename ::calc::fn_action ::s23_keep_action
    proc ::calc::fn_action {name} { return {inert} }
    pcall calc::status {}
    pcall calc::fn_click average
    set fninertsaid [pcall .calc.status.msg get]
    catch {rename ::calc::fn_action {}}
    catch {rename ::s23_keep_action ::calc::fn_action}
}
check "S23 the dispatcher's `inert` arm still makes `calc::inert`'s phase-5 promise when the decision asks for it, driven by shadowing `calc::fn_action` because MT13's census derives that no catalogue row reaches it -- and the shadow is handed back, measured by asking the real decision for a real name afterwards" \
    [list $fninertsaid [llength [info commands ::s23_keep_action]] \
          [pcall calc::fn_action average]] \
    [list {function average: not implemented (phase 5)} 0 \
          [list insert $fnavgtok]]
pcall .calc.buf delete 1.0 end
pcall .calc.buf edit reset
pcall calc::buf_sync

# ...and the wiring really reaches the handler from a real pointer gesture, not
# only from a direct call. A canvas dispatches item bindings off its own
# current-item tracking, so the <Motion> is not optional.
# The entry clicked is the first one of the list whose decision is INSERT,
# found by asking `calc::fn_action` and not by position: the head of the alphabet is
# whatever the catalogue's newest verb made it (since issue 1787 a measurement,
# `around`, which asks for a result first and inserts nothing).
set clickable [lindex $fnitems 0]
set cname [pcall .calc.fn.list itemcget $clickable -text]
foreach s23it $fnitems {
    set s23nm [pcall .calc.fn.list itemcget $s23it -text]
    if {[lindex [pcall calc::fn_action $s23nm] 0] eq {insert}} {
        set clickable $s23it
        set cname $s23nm
        break
    }
}
set bb [pcall .calc.fn.list bbox $clickable]
set gestured NO-GESTURE
set gesturedbuf NO-GESTURE
# ⚠ all four numeric, not just four elements: `ERR:invalid command name
# ".calc.fn.list"` IS a four-element list, and feeding it to expr took the whole
# file down in the outer catch with S24 never run (measured against HEAD).
set bbok 1
foreach v $bb { if {![string is double -strict $v]} { set bbok 0 } }
if {[llength $bb] == 4 && $bbok} {
    set gx [expr {int(([lindex $bb 0] + [lindex $bb 2]) / 2 - [.calc.fn.list canvasx 0])}]
    set gy [expr {int(([lindex $bb 1] + [lindex $bb 3]) / 2 - [.calc.fn.list canvasy 0])}]
    pcall calc::status {}
    pcall event generate .calc.fn.list <Motion> -x $gx -y $gy
    pcall event generate .calc.fn.list <Button-1> -x $gx -y $gy
    pcall event generate .calc.fn.list <ButtonRelease-1> -x $gx -y $gy
    update idletasks
    set gestured [pcall .calc.status.msg get]
    set gesturedbuf [pcall .calc.buf get 1.0 end-1c]
}
# ⚠ THE BUFFER RIDES ALONG WITH THE SENTENCE, because the whole of the ACT is
# display-only: a status line is written by `calc::status` and could be reached
# by a dispatch that said the right thing and inserted nothing, which is the
# shape stage J1's producer shipped one stage earlier in this batch.  The token
# is read off the table for the entry the gesture really landed on.
check "S23 a real pointer gesture on an entry reaches its handler AND its act: the status line names the entry's own token and the token is really in the buffer, both read off `calc::fn_row` for whichever name the canvas's current-item tracking resolved" \
    [list $gestured $gesturedbuf] \
    [list "function $cname: inserted [lindex [pcall calc::fn_row $cname] 4]" \
          [lindex [pcall calc::fn_row $cname] 4]]
pcall .calc.buf delete 1.0 end
pcall .calc.buf edit reset
pcall calc::buf_sync

# switching category REPOPULATES (plan 1.6's "done when")
pcall .calc.fn.cat set {Constants}
pcall event generate .calc.fn.cat <<ComboboxSelected>>
update idletasks
set constnames {}
foreach id [pcall .calc.fn.list find withtag fnentry] {
    lappend constnames [pcall .calc.fn.list itemcget $id -text]
}
check "S23 switching category repopulates the list" \
    [lsort -dictionary $constnames] {e() k() pi() q()}
check "S23 the category switch says what it did (R506)" \
    [pcall .calc.status.msg get] {functions: Constants (4 entries)}
pcall .calc.fn.cat set {All}
pcall event generate .calc.fn.cat <<ComboboxSelected>>
update idletasks
check "S23 the All category shows every row of the table" \
    [list [llength [pcall .calc.fn.list find withtag fnentry]] \
          [llength [pcall calc::catalogue]]] {121 121}

# A REPOPULATE MUST ALSO RESET THE VIEW. A canvas keeps its xview/yview across
# a `delete all`; only the scrollregion changes. Measured before the fix:
# scroll `All` to its far corner — which is exactly what dragging .calc.fn.hsb
# does, its -command IS `.calc.fn.list xview` — then switch to Special
# Functions, and 28 of the 56 entries were off-screen with the whole
# alphabetical head (`average`, `bandwidth`, `clip`, `compare`) above the top
# edge. Both axes, and BOTH must be scrolled first or the small categories
# clamp the view to 0 by themselves and the check proves nothing.
pcall .calc.fn.list xview moveto 1.0
pcall .calc.fn.list yview moveto 1.0
update idletasks
set scrolledaway [list [lindex [pcall .calc.fn.list xview] 0] \
                       [lindex [pcall .calc.fn.list yview] 0]]
check_true "S23 fixture: the list really was scrolled off its origin first" \
    [expr {[string is double -strict [lindex $scrolledaway 0]]
           && [string is double -strict [lindex $scrolledaway 1]]
           && [lindex $scrolledaway 0] > 0.1 && [lindex $scrolledaway 1] > 0.1}]
pcall .calc.fn.cat set {Special Functions}
pcall event generate .calc.fn.cat <<ComboboxSelected>>
update idletasks
check "S23 switching category scrolls the new list back to its top-left" \
    [list [lindex [pcall .calc.fn.list xview] 0] [lindex [pcall .calc.fn.list yview] 0]] \
    {0.0 0.0}
# ...and it is the ENTRIES that came back on screen, not just two numbers: every
# one of the 56 must be inside the visible window after the switch.
# ⚠ every number proved numeric before `expr` sees it: `ERR:invalid command
# name ".calc.fn.list"` is a list too, and feeding it to expr takes the whole
# FILE down in the outer catch with S24 never run (the trap this file records
# twice already).
set offview {}
set vw [pcall winfo width  .calc.fn.list]
set vh [pcall winfo height .calc.fn.list]
set ox [pcall .calc.fn.list canvasx 0]
set oy [pcall .calc.fn.list canvasy 0]
set nseen 0
set viewok [expr {[string is integer -strict $vw] && [string is integer -strict $vh]
                  && [string is double -strict $ox] && [string is double -strict $oy]}]
foreach id [pcall .calc.fn.list find withtag fnentry] {
    set bb [pcall .calc.fn.list bbox $id]
    set bbok $viewok
    if {[llength $bb] != 4} { set bbok 0 }
    if {$bbok} { foreach v $bb { if {![string is double -strict $v]} { set bbok 0 } } }
    if {!$bbok} { lappend offview NO-BBOX ; continue }
    incr nseen
    set x0 [expr {[lindex $bb 0] - $ox}]
    set y0 [expr {[lindex $bb 1] - $oy}]
    set x1 [expr {[lindex $bb 2] - $ox}]
    set y1 [expr {[lindex $bb 3] - $oy}]
    if {$x0 < 0 || $y0 < 0 || $x1 > $vw || $y1 > $vh} {
        lappend offview [pcall .calc.fn.list itemcget $id -text]
    }
}
# ⚠ NOT asserted empty: at the default size the six columns are deliberately
# wider than the pane (that is what the h-scrollbar is FOR), so some entries are
# legitimately off to the right. What must be true is that the head of the
# alphabet is back — before the fix `average` itself was above the top edge.
check "S23 ...and the head of the alphabet is on screen again" \
    [list $nseen [lsearch -exact $offview average] [lsearch -exact $offview bandwidth] \
          [lsearch -exact $offview clip]] {69 -1 -1 -1}

# --- S24 the catalogue table (R413's "one table, not two") -------------------
# ⚠ THE SPEC'S §3.2 TOKEN LIST, WRITTEN OUT HERE. This is the whole point of
# the section: a wrong `insert` string is a silent -1 from the engine three
# phases from now (§3.1 — one unknown token poisons the WHOLE expression), and
# it is undebuggable there. 52 tokens, copied from the spec's §3.2 table, which
# recon/catalogue_primitives.tclpart verified equals the 52 `strcmp(n, "…")`
# arms in plot_raw_custom_data() (src/save.c:2414-2497) set-difference empty in
# both directions.
set tok32 {+ - * / ** == != > < >= <= ?
           sin() cos() tan() asin() acos() atan()
           sinh() cosh() tanh() asinh() acosh() atanh()
           exp() ln() log10() db20()
           abs() sgn() sqrt()
           re() im() cph()
           integ() deriv() deriv0() deriv2() deriv20()
           avg() ravg() max() min()
           prev() del() idx()
           dup() exch()
           pi() k() e() q()}
check "S24 fixture: the spec's §3.2 lists 52 tokens" [llength $tok32] 52

set rows [pcall calc::catalogue]
check_true "S24 the catalogue is a real, non-empty list" \
    [expr {![string match ERR:* $rows] && [llength $rows] > 100}]
# every row is a well-formed list of the FIXED arity, with no empty field where
# the schema does not allow one
check "S24 the schema is the six ruled fields" [pcall calc::fn_fields] \
    {name category route returns insert help}
set badrow {}
foreach row $rows {
    if {[catch {llength $row} L] || $L != 6} { lappend badrow [lindex $row 0]=arity$L ; continue }
    foreach {name category route returns insert help} $row break
    if {$name eq {}}     { lappend badrow (blank-name) }
    if {$category eq {}} { lappend badrow $name=no-category }
    if {[lsearch -exact {P C T N X} $route] < 0} { lappend badrow $name=route$route }
    # ⚠ WIDENED BY EXACTLY ONE TERM FOR R419, 2026-10-02, and the vocabulary is
    # CLOSED: a `returns` outside this list is a counted failure here.  The user
    # ruled that `cross` with `nth = 0` answers *"just a list of crossing times
    # like cadence does"*, so a LIST result and a WAVE result now go to two
    # different destinations and the field must be able to spell them apart --
    # `scalar/list` for `cross`, `scalar/wave` for `dutyCycle`, `frequency` and
    # `freq`, whose "many" case genuinely carries a Y.  `intersect` keeps
    # `scalar/wave` on purpose: it has no proc yet and respelling it would drag
    # its user-visible help text, which is a ruling and not an inference.  The
    # same five words are enumerated in three places in src/calculator.tcl
    # (`calc::fn_fields`' schema comment and `calc::catalogue`'s own, twice) and
    # in spec §7.2ab's R416 note, so widening is a four-site edit.
    if {[lsearch -exact {scalar wave bool scalar/wave scalar/list} $returns] < 0} {
        lappend badrow $name=returns$returns
    }
    if {[string trim $help] eq {}} { lappend badrow $name=no-help }
}
check "S24 every row is a well-formed six-field row" $badrow {}

# EVERY §7.1 CATEGORY IS NON-EMPTY, including the synthetic All. A category
# that renders empty is the D1 defect, and D1 was one string away from shipping.
# ⚠ asserted as the COUNTS, not as "none of them is zero": with no catalogue at
# all `pcall calc::fn_entries` returns a four-word error string whose length is
# 4, so the emptiness form passed against a tree with no catalogue in it
# (measured). The numbers are §7.2's 56 specials and §3.2's 52 primitives split
# over six categories.
set catcounts {}
foreach cat $fncats { lappend catcounts [llength [pcall calc::fn_entries $cat]] }
check "S24 every §7.1 category has entries, in the spec's numbers" \
    $catcounts {69 26 12 4 3 3 4 121}
check "S24 the DEFAULT category is the one that must not be empty (D1)" \
    [llength [pcall calc::fn_entries {Special Functions}]] 69
# ...and no row carries a category that is not one of the eight (`All` being
# synthetic, no row may carry it either)
set badcat {}
foreach row $rows {
    set cat [lindex $row 1]
    if {[lsearch -exact $fncats $cat] < 0 || $cat eq {All}} { lappend badcat [lindex $row 0]=$cat }
}
check "S24 every row's category is a §7.1 value, and never the synthetic All" $badcat {}
check "S24 All is the union, not a category" \
    [list [llength [pcall calc::fn_entries All]] [llength $rows]] {121 121}

# NO TWO ROWS SHARE A NAME WITHIN A CATEGORY (and in fact not across the table:
# calc::fn_row looks a name up globally, so a global duplicate would silently
# shadow one of them)
array unset ::seen ; array set ::seen {}
set dupes {}
foreach row $rows {
    set key [lindex $row 1]/[lindex $row 0]
    if {[info exists ::seen($key)]} { lappend dupes $key }
    set ::seen($key) 1
}
check "S24 no two rows share a name within a category" \
    [list [llength $rows] $dupes] {121 {}}
array unset ::seen ; array set ::seen {}
set gdupes {}
foreach row $rows {
    set nm [lindex $row 0]
    if {[info exists ::seen($nm)]} { lappend gdupes $nm }
    set ::seen($nm) 1
}
check "S24 no name is duplicated across the whole table either" \
    [list [llength $rows] $gdupes] {121 {}}

# THE PRIMITIVES ARE §3.2, EXACTLY: one entry per token, inserting the token
# verbatim (§7.1: "everything in §3.2 is exposed through the non-Special
# categories, one entry per token, inserting the token verbatim")
set primnames {}
set badprim {}
foreach row $rows {
    if {[lindex $row 1] eq {Special Functions}} continue
    foreach {name category route returns insert help} $row break
    lappend primnames $name
    if {$route ne {P}}   { lappend badprim $name=route$route }
    if {$insert ne $name} { lappend badprim $name=inserts($insert) }
}
check "S24 the non-Special categories are exactly the §3.2 token set" \
    [lsort $primnames] [lsort $tok32]
check "S24 every primitive is route P and inserts itself verbatim" $badprim {}

# ⚠ `?` IS THE ODD ONE OUT AND ITS ROW MUST SAY SO. Eleven of the twelve keypad
# tokens are binary; `?` is the engine's COND (`#define COND 49`, src/save.c:2361)
# dispatched at src/save.c:2531-2536 inside `if(stackptr2 > 2) { /* 3 argument
# operators */ }` as `stack2[p-3] = stack2[p-2] ? stack2[p-3] : stack2[p-1];
# stackptr2 -= 2;` — THREE operands consumed. Phase 1d's first cut of spec §4
# W30 called the whole set "the twelve binary tokens" and grounded the ruling in
# R510's two-operand button semantics, which would have had phase 4 pop two
# entries: the guard is then false, COND never fires, and the expression
# silently yields an operand instead of a conditional. The table always got it
# right; this pins the table so the two cannot drift apart again.
set qrow [pcall calc::fn_row ?]
check "S24 the `?` row is on the keypad, in Arithmetic, emitting the bare token" \
    [list [expr {[lsearch -exact $padkeys ?] >= 0}] [lindex $qrow 1] [lindex $qrow 4]] \
    {1 Arithmetic ?}
check_true "S24 ...and its help states THREE operands, not two (COND, save.c:2361)" \
    [expr {[string match {*cond*} [lindex $qrow 5]]
           && [llength [lindex $qrow 5]] > 3
           && [string first {X cond Y} [lindex $qrow 5]] == 0}]

# EVERY EMITTED RPN STRING IS LEXABLE. This is the check that pays for itself:
# every whitespace-separated token of every `insert` must be either one of the
# 52 the engine knows or a number strtod/atof_spice can eat — anything else is
# §3.1's whole-expression -1, arriving phases later with no trace of its source.
set badtok {}
set nemit 0
foreach row $rows {
    foreach {name category route returns insert help} $row break
    if {$insert eq {}} continue
    incr nemit
    foreach t $insert {
        if {[lsearch -exact $tok32 $t] >= 0} continue
        if {[string is double -strict $t]} continue
        lappend badtok $name:$t
    }
}
# the count of rows that actually emitted something rides along, or a table
# that emits nothing at all passes this (measured against HEAD)
check "S24 every emitted token is one the engine lexes, or a number" \
    [list $nemit $badtok] {61 {}}
# ...and L3: a composed expression must CONTAIN WHITESPACE, or callers do not
# treat it as an expression at all (strpbrk(express, " \n\t"))
set badcomp {}
set ncomp 0
foreach row $rows {
    if {[lindex $row 2] ne {C}} continue
    incr ncomp
    if {[llength [lindex $row 4]] < 2} { lappend badcomp [lindex $row 0] }
}
check "S24 every C-route composition is more than one token (L3)" \
    [list $ncomp $badcomp] {5 {}}
# a route that cannot emit yet must emit NOTHING, rather than something wrong
set badempty {}
foreach row $rows {
    foreach {name category route returns insert help} $row break
    if {[lsearch -exact {T N X} $route] >= 0 && $insert ne {}} {
        lappend badempty $name=($insert)
    }
    if {[lsearch -exact {P C} $route] >= 0 && $insert eq {}} {
        lappend badempty $name=EMPTY
    }
}
check "S24 P and C rows emit, T/N/X rows emit nothing" \
    [list [llength $rows] $badempty] {121 {}}

# THE THREE AUDITED DEFECTS, each pinned by the row it was found in
# (recon/catalogue_defects.md D1-D3, D6).
check "S24 D1: the special rows carry the combobox's own category string" \
    [lindex [pcall calc::fn_row average] 1] {Special Functions}
check "S24 D2: lshift is a T route and emits nothing (the del() recipe reads out of bounds)" \
    [list [lindex [pcall calc::fn_row lshift] 2] [lindex [pcall calc::fn_row lshift] 4]] \
    {T {}}
check "S24 D3: integ and iinteg are no longer byte-identical rows" \
    [list [lindex [pcall calc::fn_row integ] 3] [lindex [pcall calc::fn_row iinteg] 3]] \
    {scalar wave}
check_true "S24 D3: ...and it is the returns field that separates them" \
    [expr {[pcall calc::fn_row integ] ne [pcall calc::fn_row iinteg]
           && [lindex [pcall calc::fn_row integ] 4] eq [lindex [pcall calc::fn_row iinteg] 4]}]
check "S24 D6: groupDelay carries the degrees-per-Hz conversion" \
    [lindex [pcall calc::fn_row groupDelay] 4] {cph() deriv() -360 /}

# ⚠ ALL FOUR C-ROUTE COMPOSITIONS, PINNED BY LITERAL. Everything above this
# asserts SHAPE — lexable tokens, more than one token, route C — and shape is
# not semantics: measured, rewriting `rms` to `dup() + avg() ln()`, `dBm` to
# `log10() 20 * 30 -` and `rmsNoise` to `dup() / integ() abs()` kept every one
# of those checks green while rms became a logarithm of a doubled cumulative
# mean and dBm lost both its factor of 10 and its +30. A wrong composition is
# not a crash, it is a plausible number three phases from now, and only the
# literal catches it. Each with the arithmetic it stands on:
#   rms       dup() *      -> x^2      avg()   -> mean(x^2)   sqrt()
#   rmsNoise  dup() *      -> x^2      integ() -> ∫x^2 df     sqrt()
#   dBm       log10() 10 * -> dB(W)    30 +    -> dBm
#   groupDelay cph() deriv() -> dφ/df in degrees/Hz, / -360 -> -dφ/dω in seconds
#   phaseDegUnwrapped  dup() -180 == 360 * + -> a first point of -180 lifted to +180   cph() -> unwrap
foreach {nm want} {
    rms        {dup() * avg() sqrt()}
    rmsNoise   {dup() * integ() sqrt()}
    dBm        {log10() 10 * 30 +}
    groupDelay {cph() deriv() -360 /}
    phaseDegUnwrapped {dup() -180 == 360 * + cph()}
} {
    check "S24 the C-route composition for $nm is exactly the ruled RPN" \
        [lindex [pcall calc::fn_row $nm] 4] $want
}
# ...and those four ARE the whole C-route set, or the block above pins a subset
set crows {}
foreach row $rows { if {[lindex $row 2] eq {C}} { lappend crows [lindex $row 0] } }
check "S24 ...and those are every C-route row there is" \
    [lsort $crows] {dBm groupDelay phaseDegUnwrapped rms rmsNoise}

# RULING-3: the disabled set is exactly the N routes and the out-of-scope rows,
# and it is what the browser greys.
set deadrows {}
foreach row $rows {
    if {[lsearch -exact [pcall calc::fn_dead_routes] [lindex $row 2]] >= 0} {
        lappend deadrows [lindex $row 0]
    }
}
check "S24 the disabled set is the ledger's N routes plus the out-of-scope rows" \
    [lsort $deadrows] [lsort $deadnames]
check "S24 a live route has no refusal reason, a dead one does" \
    [list [pcall calc::fn_reason P] [pcall calc::fn_reason T] \
          [expr {[pcall calc::fn_reason N] ne {}}] [expr {[pcall calc::fn_reason X] ne {}}]] \
    {{} {} 1 1}
# every help line fits the status area it is written to (R413 + the item's
# "if the help does not fit the status line, shorten the help in the table")
set longhelp {}
foreach row $rows {
    if {[string length [lindex $row 5]] > 72} {
        lappend longhelp [lindex $row 0]=[string length [lindex $row 5]]
    }
}
check "S24 every help line is short enough for the status entry" \
    [list [llength $rows] $longhelp] {121 {}}
# ⚠ AND THE STRING fn_click ACTUALLY COMPOSES, which is the one that overflowed.
# The bound above covers the table's `help` field; the refusal a greyed entry
# gives is `function <name> is not available: <reason>` and is built at click
# time from two other fields, so nothing bounded it. Measured on the shipped
# 656x680 window: `.calc.status.msg` is 613 px wide in TkTextFont and the old
# N-route reason made the spectralPower line 94 characters / 666 px, of which 85
# rendered — the line ended "...no N-route function sh". RULING-3's whole point
# is that a greyed entry carries information; a sentence cut mid-word does not.
#
# ⚠ THIS IS NO LONGER THE ONLY BOUND, and a reader who thinks it is will fence
# the wrong thing.  Since the status line gained a budget, `calc::status` writes
# `calc::status_fit` of every sentence -- middle-elided, with a marker -- so the
# general claim "nothing reaches the entry over its width" belongs to band MT20
# of tests/headless/test_calc_measure.tcl (every `calc::*_msg` arm, derived) and
# to band S28/8 below (the same population against the real widget).  The two
# character bounds here stay because they are about the TABLE: a `help` field or
# a `fn_reason` that needs eliding is a row somebody should shorten, not a
# sentence the fitter should rescue.
set longrefusal {}
set nrefusals 0
foreach row $rows {
    set why [pcall calc::fn_reason [lindex $row 2]]
    if {$why eq {}} continue
    incr nrefusals
    set line "function [lindex $row 0] is not available: $why"
    if {[string length $line] > 72} {
        lappend longrefusal [lindex $row 0]=[string length $line]
    }
}
check "S24 every refusal line fn_click composes fits the status entry too" \
    [list $nrefusals $longrefusal] {14 {}}

# --- S22-S24 teardown: the initial state is a property of the BUILD ----------
calc::close
update idletasks
check "S22 reopen returns .calc" [calc::open] .calc
update idletasks
check "S23 a fresh window opens on Special Functions" \
    [pcall .calc.fn.cat get] {Special Functions}
check "S23 a fresh window renders that category" \
    [llength [pcall .calc.fn.list find withtag fnentry]] 69
check "S22 a fresh window still has no digit key" \
    [list [winfo exists .calc.pad.k12] [winfo exists .calc.pad.k13]] {1 0}

# --- S25 mouse-wheel scrolling under the pointer (item 13, Part A) ------------
# The user's words, from the phase-1 eyeball pass: "should not require mouse
# pointer to be over the scrollbar to scroll. Must get vertical scroll with
# mouse scrollwheel if pointer is over the area that needs scrolling to make
# content visible".
#
# ⚠ A WHEEL CHECK IS EASY TO WRITE VACUOUSLY. `event generate <the widget that
# already scrolls> <Button-5>` proves nothing about the pointer being over a
# CHILD of the region — and two of the three regions here already scrolled over
# their own list, through Tk's Listbox/Text CLASS bindings, before this item
# existed. So every functional leg below fires over a widget that is NOT the
# scroll target and has NO wheel class binding of its own (a Button), except
# the function browser's, whose target is a canvas — and Canvas has no wheel
# class binding at all, which is asserted here as the fingerprint of the defect.
check "S25 fixture: Tk's Canvas class has NO wheel binding of its own" \
    [list [bind Canvas <Button-4>] [bind Canvas <Button-5>] [bind Canvas <MouseWheel>]] \
    {{} {} {}}
check_true "S25 fixture: Listbox and Text DO have one (so only a non-list child proves ours)" \
    [expr {[bind Listbox <Button-4>] ne {} && [bind Text <Button-4>] ne {}}]

# ⚠ THIS SECTION MUST NOT CALL calc::wheel_bind_all, and the first draft did —
# to read its per-region counts. That one line made every check below GREEN WITH
# THE BUILD'S OWN CALL DELETED (measured: sabotage A1, 483/483), because the
# test was installing the feature it was about to test. The counts are therefore
# MEASURED off the widgets instead: what the BUILD left behind is the subject.
proc s25_bound {w} {
    if {![winfo exists $w]} { return 0 }
    set n [expr {[bind $w <Button-4>] ne {} ? 1 : 0}]
    foreach c [winfo children $w] { incr n [s25_bound $c] }
    return $n
}
# ⚠ THE PANE HOLDER COUNTS. `.calc.fn`/`.calc.stk`/`.calc.buf` are children of
# `.calc` and are packed into the labelframes with `-in`, so the holder is NOT
# an ancestor in the widget tree and a walk rooted at the content frame cannot
# reach it. The holder is what draws the pane's title strip and the padding
# around the scrolling content — a measured 25.2% / 16.0% / 10.8% of the three
# panes' visible area — so it is bound as a root of its own region, and counted
# here as one widget each.
check "S25 the BUILD bound every widget of all three regions, holder included" \
    [list fn [expr {[pcall s25_bound .calc.pw.bot.fn] + [pcall s25_bound .calc.fn]}] \
          stk [expr {[pcall s25_bound .calc.pw.stk] + [pcall s25_bound .calc.stk]}] \
          buf [expr {[pcall s25_bound .calc.pw.buf] + [pcall s25_bound .calc.buf] \
                     + [pcall s25_bound .calc.btb]}]] \
    {fn 5 stk 8 buf 14}
check "S25 ...and the holder really is the pane title strip, not an ancestor" \
    [list [pcall winfo class .calc.pw.buf] [pcall winfo children .calc.pw.buf] \
          [pcall winfo parent .calc.buf]] \
    {Labelframe {} .calc}
# the six sequences, on a widget that is NOT the scroll target
foreach seq {<Button-4> <Button-5> <Shift-Button-4> <Shift-Button-5>
             <MouseWheel> <Shift-MouseWheel>} {
    check_true "S25 $seq bound on .calc.stk.push (a child, not the listbox)" \
        [expr {[pcall bind .calc.stk.push $seq] ne {}}]
}
# ...and it aims at the region's own target, with the region's own step
check "S25 the child's binding scrolls the STACK LIST, 5 units (Tk's own listbox step)" \
    [pcall bind .calc.stk.push <Button-4>] \
    {calc::wheel_scroll .calc.stk.list y -1 5 units; break}
check "S25 the buffer toolbar's binding scrolls the BUFFER, 50 pixels (Tk's own text step)" \
    [pcall bind .calc.btb.enter <Button-4>] \
    {calc::wheel_scroll .calc.buf y -1 50 pixels; break}
# ⚠ 3 canvas units, NOT property_form.tcl's 1 — the crew's item-13 ruling
# (R112a), and a measured number rather than a taste. This walk binds the
# scrollbars too and every binding `break`s, so it REPLACES Tk's Scrollbar class
# binding `tk::ScrollByUnits %W v 5`; at 1 unit the one place the wheel already
# worked became 3x slower (measured on :99: 0.0735294 per notch against Tk's
# 0.2205882), and the canvas region would have been the slowest in the window by
# a factor of four. 3 units restored the scrollbar's pre-item step only while
# the list was too short to tell 3 units from 5: both stopped at its end.  With
# one more row they parted (issue 1760), so the vertical step is Tk's own 5 and
# the horizontal one, which Tk's Scrollbar binding does not have, stays 3.  The
# check that guards the FEEL, not just the text, is below.
check "S25 the function browser's vertical step is Tk's own 5 canvas units (R112a as corrected by issue 1760), its horizontal one 3" \
    [list [pcall bind .calc.fn.vsb <Button-4>] [pcall bind .calc.fn.list <Shift-Button-5>]] \
    [list {calc::wheel_scroll .calc.fn.list y -1 5 units; break} \
          {calc::wheel_scroll .calc.fn.list x 1 3 units; break}]
# the house exclusion (xschem.tcl:1589, and test_nh_editor_flush_scroll.tcl W2):
# a ttk::combobox keeps its own wheel, and the walk does not descend into one
check "S25 no wheel binding on the category combobox (its dropdown keeps its own)" \
    [pcall bind .calc.fn.cat <Button-4>] {}
check "S25 nor on the plot-destination or status-history comboboxes" \
    [list [pcall bind .calc.mode.dest <Button-4>] \
          [pcall bind .calc.status.hist <Button-4>]] {{} {}}
# ...and the history dropdown (W34) still scrolls, which is WHY it needs nothing
# from us: its popdown holds a real Listbox and Tk's class binding scrolls it.
# The popdown is a CHILD of the combobox and is built lazily, which is the other
# half of the exclusion — a walk that descended into a combobox would bind this
# listbox to scroll the FUNCTION list while the user scrolls this dropdown.
# ⚠ NOT a scroll gesture: the popdown listbox is EMPTY until the combobox is
# POSTED (measured — `size` 0 and `yview` {0.0 1.0} with 50 values on the
# combobox), and posting takes a grab, which is not worth risking in the last
# section of a 480-check file for a leg whose subject is Tk's own binding. What
# is asserted is what this file is responsible for: that the popdown carries the
# Listbox class tag (whose wheel binding the S25 fixture leg above proved
# exists) and NOT one of ours.
set pop [pcall ttk::combobox::PopdownWindow .calc.status.hist]
check "S25 the history popdown is a child of the combobox, and holds a Listbox" \
    [list [expr {$pop eq {.calc.status.hist.popdown}}] [pcall winfo class $pop.f.l]] \
    {1 Listbox}
check_true "S25 ...whose bindtags carry Listbox, so Tk's wheel binding reaches it" \
    [expr {[lsearch -exact [pcall bindtags $pop.f.l] Listbox] >= 0}]
check "S25 ...and it scrolls ITSELF, not the function browser" \
    [pcall bind $pop.f.l <Button-4>] {}

# --- and now the gesture itself, over a child, at real coordinates ------------
# ⚠ SETTLE, DON'T HOPE. The first draft of these legs did one `update idletasks`
# before the gesture and one `update` after, and went red once in seven runs on
# a byte-identical tree — the whole gesture cluster at once, always reporting
# "it did not move". The gesture-test rule in this tree (CLAUDE.md, and S12's
# own forced race) says drive the full sequence and make the race deterministic
# rather than let the environment supply it: the pane relayout that follows
# S24's teardown and the fixture inserts lands on an `after idle`, and if it
# lands between the `moveto 0` and the read, the view it recomputes is 0 again
# and the notch is invisible. So: pump to quiescence BEFORE measuring, and after
# the notch wait a BOUNDED time for the view to actually move. A view that never
# moves still fails — it just takes 200 ms to say so instead of 0.
proc s25_settle {} {
    for {set i 0} {$i < 5} {incr i} { update idletasks ; update ; after 5 }
    update idletasks ; update
}
# wait (bounded) for $tgt's $axis view to leave $from; returns where it ended up
proc s25_await {tgt axis from} {
    for {set i 0} {$i < 20} {incr i} {
        update idletasks ; update
        set now [lindex [$tgt ${axis}view] 0]
        if {$now != $from} { return $now }
        after 10
    }
    return [lindex [$tgt ${axis}view] 0]
}

# FIXTURE: content that really overflows. A view that cannot move cannot show
# that the wheel moved it.
for {set i 0} {$i < 40} {incr i} {
    .calc.stk.list insert end "stack entry $i [string repeat wide 20]"
}
for {set i 0} {$i < 40} {incr i} {
    .calc.buf insert end "line $i [string repeat x 60]\n"
}
s25_settle
check_true "S25 fixture: all three regions really do overflow their viewports" \
    [expr {[lindex [pcall .calc.fn.list yview] 1]  < 1.0
        && [lindex [pcall .calc.fn.list xview] 1]  < 1.0
        && [lindex [pcall .calc.stk.list yview] 1] < 1.0
        && [lindex [pcall .calc.stk.list xview] 1] < 1.0
        && [lindex [pcall .calc.buf yview] 1]      < 1.0}]

# helper: fire a wheel event ON A GIVEN WIDGET at a coordinate inside it, and
# report how far the region's target moved.
proc s25_wheel {w seq tgt axis} {
    s25_settle
    catch {$tgt ${axis}view moveto 0}
    s25_settle
    set before [lindex [$tgt ${axis}view] 0]
    set x [expr {[winfo width  $w] / 2}]
    set y [expr {[winfo height $w] / 2}]
    catch {event generate $w $seq -x $x -y $y}
    return [list $before [s25_await $tgt $axis $before]]
}

# THE HEADLINE: the pointer is over a BUTTON in the Stack region — not the
# listbox, not the scrollbar — and the list scrolls.
set r [pcall s25_wheel .calc.stk.push <Button-5> .calc.stk.list y]
check_true "S25 wheel over a Stack BUTTON scrolls the stack list down" \
    [expr {[lindex $r 0] == 0.0 && [lindex $r 1] > 0.0}]
set r [pcall s25_wheel .calc.stk.del <Shift-Button-5> .calc.stk.list x]
check_true "S25 Shift-wheel over a Stack button scrolls it sideways (house horizontal modifier)" \
    [expr {[lindex $r 0] == 0.0 && [lindex $r 1] > 0.0}]
# ...and the same for the buffer, over its TOOLBAR
set r [pcall s25_wheel .calc.btb.enter <Button-5> .calc.buf y]
check_true "S25 wheel over the buffer TOOLBAR scrolls the buffer" \
    [expr {[lindex $r 0] == 0.0 && [lindex $r 1] > 0.0}]
# ...and the function browser, whose canvas had no wheel of any kind before
set r [pcall s25_wheel .calc.fn.list <Button-5> .calc.fn.list y]
check_true "S25 wheel over the function list scrolls it vertically (R112)" \
    [expr {[lindex $r 0] == 0.0 && [lindex $r 1] > 0.0}]
set r [pcall s25_wheel .calc.fn.list <Shift-Button-5> .calc.fn.list x]
check_true "S25 Shift-wheel over the function list scrolls it horizontally (W28)" \
    [expr {[lindex $r 0] == 0.0 && [lindex $r 1] > 0.0}]
set r [pcall s25_wheel .calc.fn.hsb <Button-5> .calc.fn.list y]
check_true "S25 ...and over its horizontal scrollbar too (which Tk's own binding no-ops)" \
    [expr {[lindex $r 0] == 0.0 && [lindex $r 1] > 0.0}]
# ...and over the PANE TITLE STRIP, which is a slice of the pane the user sees
# and which a walk rooted at the content frame never reaches (the content frame
# is a child of .calc, packed in with -in).
set r [pcall s25_wheel .calc.pw.buf <Button-5> .calc.buf y]
check_true "S25 wheel over the BUFFER PANE's title strip scrolls the buffer" \
    [expr {[lindex $r 0] == 0.0 && [lindex $r 1] > 0.0}]
set r [pcall s25_wheel .calc.pw.bot.fn <Button-5> .calc.fn.list y]
check_true "S25 ...and over the FUNCTIONS pane's title strip" \
    [expr {[lindex $r 0] == 0.0 && [lindex $r 1] > 0.0}]
set r [pcall s25_wheel .calc.pw.stk <Button-5> .calc.stk.list y]
check_true "S25 ...and over the STACK pane's title strip" \
    [expr {[lindex $r 0] == 0.0 && [lindex $r 1] > 0.0}]

# THE FEEL, not just the binding text (item 13 review): one notch over the
# function browser's scrollbar must move it exactly as far as Tk's own Scrollbar
# class binding moved it BEFORE this walk bound over the top of it. At the
# house canvas step of 1 unit it was three times slower — the one place the
# wheel already worked, made worse. This is the check that reddens if anyone
# "restores" that step.
catch {.calc.fn.list yview moveto 0}
pcall s25_settle
catch {event generate .calc.fn.vsb <Button-5> -x 3 -y 30}
set fn_wheel [pcall s25_await .calc.fn.list y 0.0]
catch {.calc.fn.list yview moveto 0}
pcall s25_settle
pcall tk::ScrollByUnits .calc.fn.vsb v 5
pcall s25_settle
check "S25 one notch over the fn scrollbar is still Tk's own pre-item step" \
    $fn_wheel [lindex [pcall .calc.fn.list yview] 0]

# DIRECTION, the house/Tk convention: Button-4 is toward the start of the
# content. Scrolled down first, so "back to 0" is a real movement and not the
# clamp it would be from the top.
catch {.calc.stk.list yview moveto 0.5}
pcall s25_settle
set d0 [lindex [pcall .calc.stk.list yview] 0]
catch {event generate .calc.stk.push <Button-4> -x 5 -y 5}
set d1 [pcall s25_await .calc.stk.list y $d0]
check_true "S25 Button-4 scrolls UP (toward the start), Button-5 down" \
    [expr {$d0 > 0.0 && $d1 < $d0}]

# <MouseWheel>'s signed %D maps the same way (Windows/macOS, Tcl > 8.7)
catch {.calc.buf yview moveto 0.5}
pcall s25_settle
set m0 [lindex [pcall .calc.buf yview] 0]
catch {event generate .calc.btb.pop <MouseWheel> -delta 120 -x 5 -y 5}
set m1 [pcall s25_await .calc.buf y $m0]
catch {event generate .calc.btb.pop <MouseWheel> -delta -120 -x 5 -y 5}
set m2 [pcall s25_await .calc.buf y $m1]
check_true "S25 <MouseWheel> +%D scrolls up and -%D scrolls down, from the same child" \
    [expr {$m0 > 0.0 && $m1 < $m0 && $m2 > $m1}]

# ⚠ <Shift-MouseWheel> IS THE ONE THE FIRST DRAFT LEFT AS AN EXISTENCE CHECK,
# and it could therefore be pointed at the wrong AXIS with the sign REVERSED
# and stay green (measured: 487/487). It is the Windows/macOS half of W28's
# horizontal contract, so it gets the same two-direction gesture the vertical
# <MouseWheel> gets — over a Stack BUTTON, and asserting the list's XVIEW.
catch {.calc.stk.list xview moveto 0.5}
pcall s25_settle
set h0 [lindex [pcall .calc.stk.list xview] 0]
catch {event generate .calc.stk.push <Shift-MouseWheel> -delta 120 -x 5 -y 5}
set h1 [pcall s25_await .calc.stk.list x $h0]
catch {event generate .calc.stk.push <Shift-MouseWheel> -delta -120 -x 5 -y 5}
set h2 [pcall s25_await .calc.stk.list x $h1]
check_true "S25 <Shift-MouseWheel> moves the X axis, +%D left and -%D right" \
    [expr {$h0 > 0.0 && $h1 < $h0 && $h2 > $h1}]

# ⚠ EVERY BINDING `break`s, and this is what proves it. .calc.buf is a Text, so
# Tk's OWN class binding would also fire without the break and the wheel would
# scroll TWICE per notch — a defect no "did it move?" check can see. One notch
# must move the buffer exactly as far as one manual scroll of the same step.
catch {.calc.buf yview moveto 0}
pcall s25_settle
catch {event generate .calc.buf <Button-5> -x 5 -y 5}
set viawheel [pcall s25_await .calc.buf y 0.0]
catch {.calc.buf yview moveto 0}
catch {.calc.buf yview scroll 50 pixels}
pcall s25_settle
check "S25 one notch over the buffer scrolls it ONCE, not once per bindtag" \
    $viawheel [lindex [pcall .calc.buf yview] 0]

# re-running the walk is safe (nhse re-runs it after every rebuild): `bind`
# REPLACES, so nothing is doubled and no widget is bound twice. Deliberately the
# LAST leg of S25, after everything above has judged the build's own call.
#
# ⚠ COUNTS ALONE DO NOT ASSERT IDEMPOTENCE, which is what this check is named
# for. A walk that APPENDED (`bind $w $seq "+..."`) re-reports the identical
# counts and stays green on the return value — measured, 487/487 — while the
# binding script really does grow on each pass; nothing user-visible happens
# only because Tk's `break` aborts the appended copy, i.e. the check would be
# passing for a reason it does not test. So the BINDING TEXT is compared against
# the same literal used before the re-run, and the one-notch-moves-once
# measurement is repeated after it.
set bind_lit {calc::wheel_scroll .calc.stk.list y -1 5 units; break}
set bind_before [pcall bind .calc.stk.push <Button-4>]
set wcounts [pcall calc::wheel_bind_all]
check "S25 the walk reports what it bound, and re-running it changes nothing" \
    [list $wcounts [pcall s25_bound .calc.fn] [pcall s25_bound .calc.stk]] \
    {{fn 5 stk 8 buf 14} 4 7}
check "S25 ...the binding SCRIPT is byte-identical after the re-walk (bind replaces, never appends)" \
    [list $bind_before [pcall bind .calc.stk.push <Button-4>]] \
    [list $bind_lit $bind_lit]
catch {.calc.buf yview moveto 0}
pcall s25_settle
catch {event generate .calc.buf <Button-5> -x 5 -y 5}
check "S25 ...and one notch still moves the buffer exactly once after it" \
    [pcall s25_await .calc.buf y 0.0] $viawheel

# the fixture leaves nothing behind: the buffer and the stack are phase-2/4's
.calc.buf delete 1.0 end
.calc.stk.list delete 0 end
update idletasks
check "S25 fixture cleaned up" \
    [list [pcall .calc.stk.list size] [string trim [pcall .calc.buf get 1.0 end]]] {0 {}}

# --- S26 Results Dir against the SESSION'S result (item 13 Part C, RESTATED by
#     results batch item 10) --------------------------------------------------
#
# ⚠⚠ RESTATED, NOT DELETED, AND THE EXPECTATION GENUINELY CHANGED. As shipped,
# S26 pinned `calc::results_source`'s resolution as **self -> viewer -> ase ->
# none**, with the first arm reading `xschem raw rawfile` in THIS window's
# context. Two of those three arms are gone by ruling, and the third answers a
# different question:
#
#   * the `self` arm was removed ENTIRELY by the user on 2026-08-18 (U6,
#     doc/claude/specs/results_selection.md §17 decision 6). The Calculator
#     reads the ASE-L session's result and nothing else; it must never evaluate
#     against a raw a legacy path dropped into a schematic window's context.
#   * the `ase` arm's `ase::last_rawfile` derivation went with it (CREW RULING
#     R502a, spec §7.1a). It names a FILE ON DISK, not a selection, and under
#     U3 the row must name what Evaluate READS. `ase` survives as a PROVENANCE
#     — the borrowed context belongs to a live session — not as a path source.
#   * the borrowed read now asks `results::current` (R305) instead of
#     `xschem raw rawfile`. The two differ exactly where it matters: `raw
#     rawfile` names the current database even when it is a VCD or a table (L8)
#     and even when its stamp no longer resolves against the hierarchy stack
#     (F4), and naming one of those in a row that PICKS is how the Calculator
#     ends up evaluating against a database no signal name resolves in.
#
# ⚠ FIVE ELEMENTS, NOT THREE (fixer round). `calc::results_source` answers
# `{origin path detail type idx}`: a result is a SLOT, not a file, and the two
# trailing terms are what let `calc::require_result` hand phase 3 an analysis
# rather than a filename (U11 / R407c clause 1 / landmines L6, L10). Every
# expectation below carries them, which is why they read `... good_tok tran 0`
# and `{none {} {} {} {}}`.
#
# What did NOT change, and is asserted below exactly as before: the ACTIVE
# viewer answers first, a REFUSED loan is skipped rather than read as "that
# viewer has none", the loan is taken with borrow=1 and given back, the label
# says WHOSE the path is, the tooltip really reaches the widget, nothing is
# cached (R705), and the row re-resolves on expand and not on collapse.
#
# The shims sit one layer lower than they did: `results::current` is shimmed
# rather than `xschem raw rawfile`, because that is the reader item 10 put in
# calc::ctx_result. `calc::session_result`'s real loop (`src/calculator.tcl:924`)
# still runs against a fake registry and a fake 0173 loan bracket, so the ticket
# bail, the ordering and the give-back are all still exercised.
# (⚠ FIXER ROUND: this paragraph named `calc::viewer_raw`, the proc item 10
# DELETED — landmine L9's exact class, in text written fresh in the item. The
# subject is `calc::session_result`; S15 asserts its sibling reader is gone.)
check "S26 with nothing anywhere it is still the phase-1a wording" \
    [pcall calc::results_source] {none {} {} {} {}}
check "S26 ...and the label is untouched in that case" \
    [pcall .calc.res.lab cget -text] {Results Dir:}

set ::s26_log {}
set ::s26_inctx 0
# what a BORROWED context answers, and what THIS one answers. Two variables on
# purpose: U6's whole content is that the second is never used.
set ::s26_cur [dict create idx 0 path /tmp/s26/from_viewer.raw type tran cur 1 \
                   label {from_viewer.raw (tran)}]
set ::s26_here {}
# which token the loan is currently standing in, and which tokens answer "no
# result selected here" — the pair that lets the walk be driven past a context
# it CAN enter but that holds nothing.
set ::s26_tok {}
set ::s26_noresult {}
set ::s26_shimerr [catch {
    rename ::results::current ::calc_s26_current
    proc ::results::current {} {
        if {$::s26_inctx} {
            if {[lsearch -exact $::s26_noresult $::s26_tok] >= 0} { return {} }
            return $::s26_cur
        }
        return $::s26_here
    }
    rename ::wviewer::enter_ctx ::calc_s26_enter
    rename ::wviewer::leave_ctx ::calc_s26_leave
    proc ::wviewer::enter_ctx {token {borrow 0}} {
        lappend ::s26_log "enter $token borrow=$borrow"
        # a REFUSED loan is not an answer about that viewer (issues 0313/0314)
        if {$token eq {refused_tok}} { return {0 {}} }
        set ::s26_inctx 1
        set ::s26_tok $token
        return {1 .somewhere}
    }
    proc ::wviewer::leave_ctx {token ticket} {
        lappend ::s26_log "leave $token"
        set ::s26_inctx 0
        return 1
    }
    set ::s26_savedwin $::wviewer::windows
    set ::s26_savedsess $::ase::sessions
    set ::wviewer::windows [dict create \
        refused_tok [dict create win_path .nosuch1 top .nosuch1] \
        good_tok    [dict create win_path .nosuch2 top .nosuch2]]
    set ::ase::sessions [dict create]
} s26msg]
check "S26 shims installed cleanly" $::s26_shimerr 0

set src [pcall calc::results_source]
check "S26 the borrowed context's SELECTED RESULT is what the row reports" \
    $src {viewer /tmp/s26/from_viewer.raw good_tok tran 0}
check "S26 a REFUSED loan is skipped, not read as 'that viewer has none'" \
    [lsearch -exact $::s26_log {enter refused_tok borrow=1}] 0
check "S26 the loan is taken with borrow=1 (issue 0314: a menu open holds the semaphore)" \
    [lsearch -exact $::s26_log {enter good_tok borrow=1}] 1
check "S26 ...and given back (issue 0173: a switch clobbers the viewer's title)" \
    [lsearch -exact $::s26_log {leave good_tok}] 2
check "S26 no leave for the refused token — there was nothing to give back" \
    [lsearch -exact $::s26_log {leave refused_tok}] -1

pcall calc::results_refresh
check "S26 the entry shows the borrowed path in full" \
    [pcall .calc.res.path get] {/tmp/s26/from_viewer.raw}
check "S26 ...and the label SAYS whose it is (a path with no provenance is worse)" \
    [pcall .calc.res.lab cget -text] {Results Dir (waveform viewer):}
check_true "S26 the tooltip names the source and the path" \
    [expr {[string match {*waveform viewer*} \
              [set tip [pcall calc::results_tip viewer /tmp/s26/from_viewer.raw good_tok]]]
           && [string match {*/tmp/s26/from_viewer.raw*} $tip]}]
# ⚠ THE WIDGET, NOT THE FORMATTER (item 13 review). The leg above calls the pure
# formatter with arguments the TEST supplies, so the whole `balloon` attach can
# be deleted from calc::results_publish and it stays green — measured, 487/487,
# with the row carrying no tooltip in any state. `balloon` bakes its text into
# the <Enter> script it binds (xschem.tcl's balloon), so the BINDING is the
# evidence that the provenance actually reached the user.
set tipbind [pcall bind .calc.res.path <Enter>]
check_true "S26 ...and the ROW really carries it: balloon attached, naming source and path" \
    [expr {[string match {*waveform viewer*} $tipbind]
           && [string match {*/tmp/s26/from_viewer.raw*} $tipbind]}]

# ⚠⚠ RESTATED — this leg used to read *"a session with no results is skipped,
# not reported as empty"* and drove `calc::ase_raw`, which R502a deleted. The
# same rule now lives one layer down and is worth more there: a context the walk
# CAN enter but which holds no selected result is skipped and the NEXT token is
# asked. Without the second leg the first is satisfied by a walk that never
# entered the empty one at all.
set ::s26_log {}
set ::wviewer::windows [dict create empty_tok [dict create win_path .nosuch3] \
                                    good_tok  [dict create win_path .nosuch2]]
set ::s26_noresult {empty_tok}
check "S26 a context with no selected result is skipped, and the next is asked" \
    [pcall calc::results_source] {viewer /tmp/s26/from_viewer.raw good_tok tran 0}
check_true "S26 ...and the empty one really WAS entered and given back" \
    [expr {[lsearch -exact $::s26_log {enter empty_tok borrow=1}] >= 0
           && [lsearch -exact $::s26_log {leave empty_tok}] >= 0}]
set ::s26_noresult {}
set ::wviewer::windows [dict create \
    refused_tok [dict create win_path .nosuch1 top .nosuch1] \
    good_tok    [dict create win_path .nosuch2 top .nosuch2]]

# ⚠ THE ACTIVE VIEWER ANSWERS FIRST, not whichever the registry happens to list
# first — that is the whole premise of Part C (two viewers open, the user is
# looking at ONE of them), and calc::viewer_tokens' current-token block can be
# deleted with the rest of S26 still green unless the shim registry has more
# than one answering token AND a current one that is not first.
set ::s26_savedwin2 $::wviewer::windows
set ::wviewer::windows [dict create good_tok {} good2_tok {}]
set ::s26_curtok {}
set ::s26_hadcur [expr {[info commands ::wviewer::current_token] ne {}}]
if {$::s26_hadcur} { rename ::wviewer::current_token ::calc_s26_curtok }
proc ::wviewer::current_token {} { return $::s26_curtok }
check "S26 with no ACTIVE viewer, the registry order decides" \
    [lindex [pcall calc::results_source] 2] good_tok
set ::s26_curtok good2_tok
check "S26 ...but the ACTIVE viewer outranks it (viewer_tokens puts it first)" \
    [lindex [pcall calc::results_source] 2] good2_tok

# ⚠ NEW, item 10: THE PROVENANCE IS THE SESSION WHEN THE TOKEN IS ONE. The
# viewer token IS the ASE-L session key — ase_window.tcl attaches with
# `wviewer::attach_raw $key ...` — so "whose result is this" is a lookup, not a
# guess, and U6's answer ("the ASE-L session's") is what the label then says.
set ::ase::sessions [dict create good2_tok [dict create path /tmp/s26/s.ase]]
set asesrc [pcall calc::results_source]
pcall calc::results_refresh
check "S26 a token that IS a live ASE-L session key reports as one" \
    $asesrc {ase /tmp/s26/from_viewer.raw good2_tok tran 0}
check "S26 ...and the label names ASE-L, not the viewer" \
    [pcall .calc.res.lab cget -text] {Results Dir (ASE-L session):}

# ⚠⚠ THE NEGATIVE CONTROL FOR THAT LOOKUP — FIXER ROUND, results batch item 10.
# R503b says `ase` is a LOOKUP ("the viewer token IS the session key"), not the
# question "is ANY ASE-L session open?". Without a case where a session EXISTS
# and the answering token is NOT one of its keys, a `calc::token_origin` that
# ignored its argument entirely stays fully green: a reviewer replaced the
# `dict exists $::ase::sessions $tok` with `[dict size $::ase::sessions] > 0`
# and the whole suite passed, while a plain waveform viewer holding the
# selection was reported `ase` and labelled `Results Dir (ASE-L session):`.
# Same world as the leg above, ONE key changed.
set ::ase::sessions [dict create some_other_sess [dict create path /tmp/s26/o.ase]]
set plainsrc [pcall calc::results_source]
pcall calc::results_refresh
check "S26 a token that is NOT a session key stays 'viewer', with a session open" \
    $plainsrc {viewer /tmp/s26/from_viewer.raw good2_tok tran 0}
check "S26 ...and the label still names the waveform viewer" \
    [pcall .calc.res.lab cget -text] {Results Dir (waveform viewer):}
set ::ase::sessions [dict create]
catch {rename ::wviewer::current_token {}}
if {$::s26_hadcur} { catch {rename ::calc_s26_curtok ::wviewer::current_token} }
catch {set ::wviewer::windows $::s26_savedwin2}

# ⚠⚠ RESTATED — THIS LEG USED TO READ "a raw in THIS context outranks the
# viewer's". U6 reverses it: THIS window's own context is not consulted AT ALL.
# The positive term is in the same assertion, because "the row says none" is
# also what a broken resolver says: `results::current` really does answer here,
# and the row still refuses to name it.
set ::wviewer::windows [dict create]
set ::s26_here [dict create idx 0 path /tmp/s26/from_self.raw type tran cur 1 \
                    label {from_self.raw (tran)}]
pcall calc::results_refresh
check "S26 a result in THIS window's own context is NOT consulted (U6)" \
    [list [dict get [pcall results::current] path] [pcall calc::results_source] \
          [pcall .calc.res.path get]] \
    {/tmp/s26/from_self.raw {none {} {} {} {}} {(no raw file loaded)}}
set ::s26_here {}

# ⚠ NEW, item 10 — T-J: A REFUSED BORROW IS REPORTED AS REFUSED, NEVER AS "no
# results". Both sentences are legitimate answers this window gives, which is
# exactly why they may not collapse into one: "no results are loaded" is a fact
# about the user's simulations, and a busy window is not.
set ::wviewer::windows [dict create refused_tok [dict create win_path .nosuch1]]
set refsrc [pcall calc::results_source]
pcall calc::results_refresh
check "S26 the only loan refused: the ORIGIN is the refusal, not 'none'" \
    $refsrc {refused {} refused_tok {} {}}
check "S26 ...and the row says so in its own words, not the no-raw ones" \
    [pcall .calc.res.path get] {(results unavailable: the session's context is busy)}
check "S26 ...and the label marks it unavailable" \
    [pcall .calc.res.lab cget -text] {Results Dir (unavailable):}
check_true "S26 ...the tooltip is the refusal, and it DENIES the wrong reading" \
    [expr {[set rt [pcall bind .calc.res.path <Enter>]] ne {}
           && [string match {*refused context switch*} $rt]
           && [string match {*not an empty result list*} $rt]
           && ![string match {*No simulation results are loaded*} $rt]}]
check_true "S26 ...and the two sentences are genuinely different strings" \
    [expr {[pcall calc::busy_msg] ne [pcall calc::no_result_msg]}]

# ⚠ NEW, item 10 — CREW RULING R502a: A DERIVED PATH IS NOT AN ANSWER. The old
# `ase` arm returned `ase::last_rawfile` — the run directory's raw, gated on the
# file existing. Under U3 the row names what Evaluate READS, and Evaluate cannot
# read a file nothing has loaded; offering it would re-open R503's contradiction
# one arm to the left. The positive term: the derivation really does answer.
set ::wviewer::windows [dict create]
set ::s26_lastraw_had [expr {[info commands ::ase::last_rawfile] ne {}}]
if {$::s26_lastraw_had} { rename ::ase::last_rawfile ::calc_s26_lastraw }
proc ::ase::last_rawfile {key} { return /tmp/s26/derived.raw }
set ::ase::sessions [dict create sess_b [dict create path /tmp/s26/b.ase]]
check "S26 a DERIVED session path is not a selection and is not reported (R502a)" \
    [list [pcall ase::last_rawfile sess_b] [pcall calc::results_source]] \
    {/tmp/s26/derived.raw {none {} {} {} {}}}
catch {rename ::ase::last_rawfile {}}
if {$::s26_lastraw_had} { catch {rename ::calc_s26_lastraw ::ase::last_rawfile} }
set ::ase::sessions [dict create]

# ⚠ THE "ON DEMAND" HALF, AND WHY THE WORLD MUST CHANGE IN THE MIDDLE OF IT.
# The first draft collapsed the row, expanded it, and asserted the entry still
# read `(no raw file loaded)` — the value the test itself had put there two
# lines earlier. It could not distinguish a re-resolve from a leftover, and it
# stayed green with the `catch {calc::results_refresh}` in calc::res_toggle's
# expand arm deleted (measured: 487/487) — i.e. the entire on-demand half of the
# W05/R705 ruling had zero coverage. So: collapse, CHANGE THE WORLD while it is
# collapsed, and expand. A replay and a re-resolve now differ.
# ORDER MATTERS: the world changes BEFORE the collapse, so the collapse leg
# proves the collapse arm does NOT refresh (it would otherwise pick the new
# value up and make the expand leg indistinguishable from a leftover again),
# and the expand leg proves the expand arm DOES.
pcall calc::results_refresh
check "S26 the row starts this leg with no result" \
    [pcall .calc.res.path get] {(no raw file loaded)}
set ::s26_cur [dict create idx 0 path /tmp/s26/on_demand.raw type tran cur 1 \
                   label {on_demand.raw (tran)}]
set ::wviewer::windows [dict create good_tok [dict create win_path .nosuch2]]
pcall calc::res_toggle
check "S26 ...collapsing does NOT refresh: the row still holds the OLD string" \
    [pcall .calc.res.path get] {(no raw file loaded)}
pcall calc::res_toggle
check "S26 re-expanding the row re-resolves it (on demand, never remembered)" \
    [pcall .calc.res.path get] {/tmp/s26/on_demand.raw}
check "S26 ...and the re-resolve reached the label too" \
    [pcall .calc.res.lab cget -text] {Results Dir (waveform viewer):}

# =============================================================================
# S27 — RESULTS BATCH ITEM 10: THE ROW PICKS, AND EVALUATE READS WHAT IT NAMES.
#
# Four user rulings and one invariant, all of them about WHICH DATABASE the
# Calculator works against — never about what it computes, which is
# calculator_batch phase 3's and is deliberately absent here.
#
#   U3   the Results Dir row PICKS: what it NAMES is what Evaluate READS
#   U7   Evaluate with no result refuses and names the next action
#   U8   a Calculator read does not drag the waveform viewer with it
#   U9   `Browse` stays disabled, and the stub carries the REASON
#   T-I  the row and `results::current` agree
#   T-J  a refused borrow is reported AS REFUSED (S26 above, plus Evaluate here)
#
# The shims from S26 are still installed: `good_tok` answers with
# `/tmp/s26/on_demand.raw`.
# =============================================================================

# --- U3 / T-I: ONE resolution feeds the row AND the decision ------------------
# The strongest form of "the row names what Evaluate reads" is not two equal
# strings — two resolutions can agree by luck — it is that there is only ONE
# resolution. `calc::require_result` resolves once, publishes the row from that
# measurement and then answers, so a world that changes between the two cannot
# put a different path in the row from the one the decision used.
set ::s27_calls 0
rename ::calc::results_source ::calc_s27_src
proc ::calc::results_source {} {
    incr ::s27_calls
    return [::calc_s27_src]
}
set ::s27_calls 0
set g [pcall calc::require_result]
# T-I is asked WHERE THE READ HAPPENS. `results::current` reads whatever context
# is current, and this window's own is not consulted at all (U6) — so the third
# term stands inside the borrowed context, which is where `calc::ctx_result`
# asks it. Asking it out here would measure the arm the ruling removed.
set ::s26_inctx 1
set cur_in_viewer [pcall results::current]
set ::s26_inctx 0
check "S27 T-I the row and results::current name the same database" \
    [list [pcall .calc.res.path get] [dict get $g path] \
          [dict get $cur_in_viewer path]] \
    {/tmp/s26/on_demand.raw /tmp/s26/on_demand.raw /tmp/s26/on_demand.raw}
# ⚠ FIXER ROUND — A RESULT IS NOT A PATH. T-I compared only `path`, so the gate
# could identify a database BY FILE and the leg could not see it (measured: the
# first draft's dict had no `type` key at all).
check "S27 T-I ...and the same SLOT, not just the same file (type and idx)" \
    [list [dg $g type] [dg $g idx] \
          [dg $cur_in_viewer type] [dg $cur_in_viewer idx]] \
    {tran 0 tran 0}
check "S27 U3 the row is published from the SAME resolution the decision used" \
    $::s27_calls 1
check "S27 ...and it says a result IS available" [dict get $g ok] 1
check "S27 ...naming the provenance it came from" [dict get $g origin] viewer
rename ::calc::results_source {}
rename ::calc_s27_src ::calc::results_source

# --- U3, the other direction: change the selection, the row and the decision
# move TOGETHER. This is what "changing the row changes what Evaluate reads"
# means for a row the user cannot type into (U9): the session's selection is the
# only input, and both read it live.
set ::s26_cur [dict create idx 1 path /tmp/s26/second_run.raw type tran cur 1 \
                   label {second_run.raw (tran)}]
set g2 [pcall calc::require_result]
check "S27 U3 a new session selection moves the row and the decision together" \
    [list [pcall .calc.res.path get] [dict get $g2 path]] \
    {/tmp/s26/second_run.raw /tmp/s26/second_run.raw}

# --- ONE FILE, TWO ANALYSES, TWO SLOTS (fixer round) -------------------------
# U11: one run is one result and analyses are dimensions INSIDE it, but the
# ENGINE's identity key is `(rawfile, sim_type)` and it stores one slot per
# analysis — so a two-plot `multi.raw` is two rows of `results::list`, and
# R407c clause (1) rules that a by-path lookup selects "the WRONG ANALYSIS OF
# THE RIGHT FILE" (pinned SEL372 on that exact fixture; L6/L10 say the same
# from the engine's side). The gate's answer must therefore name the SLOT. The
# ROW is right to stay identical across the pair: W05 is a path entry.
set ::s26_cur [dict create idx 0 path /tmp/s26/multi.raw type dc cur 1 \
                   label {multi.raw (dc)}]
set gdc [pcall calc::require_result]
set rowdc [pcall .calc.res.path get]
set ::s26_cur [dict create idx 1 path /tmp/s26/multi.raw type tran cur 1 \
                   label {multi.raw (tran)}]
set gtr [pcall calc::require_result]
check "S27 U11 the same FILE as two analyses gives two answers, not one" \
    [list [dg $gdc path] [dg $gdc type] [dg $gdc idx] \
          [dg $gtr path] [dg $gtr type] [dg $gtr idx]] \
    {/tmp/s26/multi.raw dc 0 /tmp/s26/multi.raw tran 1}
check "S27 ...and the ROW names the file, so it is identical for both (W05)" \
    [list $rowdc [pcall .calc.res.path get]] \
    {/tmp/s26/multi.raw /tmp/s26/multi.raw}
# back to the world the rest of S27 expects
set ::s26_cur [dict create idx 1 path /tmp/s26/second_run.raw type tran cur 1 \
                   label {second_run.raw (tran)}]
pcall calc::results_refresh
check "S27 the multi-analysis fixture is put back" \
    [pcall .calc.res.path get] {/tmp/s26/second_run.raw}

# --- Evaluate WITH a result now COMPUTES (RESTATED, calculator_batch PLAN 3.2)
# ⚠ THIS ROW USED TO BE A SCOPE FENCE AND IS RESTATED RATHER THAN DELETED.  Its
# old form asserted `Eval: not implemented (phase 3)` -- correct while results
# batch item 10 settled WHICH DATABASE Evaluate reads and deliberately did not
# build the computation.  PLAN phase 3 built it, so the stub is gone and what
# this band can still assert is the ORDER item 10 actually owns: the database is
# resolved FIRST, and only then is there a question of what to compute.
#
# With a result and an EMPTY buffer the answer names the buffer -- which is
# itself the proof that the resolution succeeded, because the no-result arm
# (U7's ruled sentence, asserted below) would have spoken instead.
pcall calc::status {} 0
pcall .calc.buf delete 1.0 end
pcall calc::buf_sync
pcall .calc.mode.eval invoke
check "S27 Evaluate WITH a result gets PAST the gate and names the empty buffer, not a phase" \
    [pcall .calc.status.msg get] {Nothing to evaluate: the buffer is empty.}
# ...and with something IN the buffer it reaches the engine step INSIDE the
# loan: the loan is taken and given back, and the refusal is about the data in
# that context rather than about the buffer.  This fixture's viewer holds no
# loaded raw, so "no simulation data" is the right answer and the loan log is
# the evidence that the engine step ran where the gate said to run it.
set ::s26_log {}
pcall calc::status {} 0
# R208d (2026-10-12): Eval refuses an unqualified v(), so the expression is
# R208c's `vt()` -- whose bracket finds no data in this viewer and answers the
# same no-data sentence, inside the same second loan.
pcall .calc.buf insert end {vt(ramp) 2 /}
pcall calc::buf_sync
pcall .calc.mode.eval invoke
# ⚠ THE LOANS ARE COUNTED, NOT MERELY LOOKED FOR, and that is the whole row.
# `calc::require_result` takes one loan of its own to resolve the selection, so
# a press that evaluated in THIS window's context -- the arm U6 removed -- would
# still leave one `enter`/`leave` pair in the log and a "look for one" row would
# pass over it.  Measured: with `calc::eval_click` rewired to call
# `calc::eval_rpn` directly instead of `calc::eval_in_token`, the first wording
# of this row was GREEN on all three calculator suites.  TWO pairs: the gate's,
# then Evaluate's.
check "S27 ...and with an expression it runs the engine step inside a SECOND borrowed context, not this window's" \
    [list [pcall .calc.status.msg get] \
          [llength [lsearch -all -exact $::s26_log {enter good_tok borrow=1}]] \
          [llength [lsearch -all -exact $::s26_log {leave good_tok}]]] \
    {{Evaluate: that result has no simulation data loaded.} 2 2}
check "S27 ...and the gate hands phase 3 the TOKEN as well as the slot, or there is no context to read in" \
    [dict get [pcall calc::require_result] token] good_tok
pcall .calc.buf delete 1.0 end
pcall .calc.buf edit reset
pcall calc::buf_sync
pcall calc::status {} 0

# --- U8: the read is a LOAN, and the viewer is not dragged along -------------
set ::s26_log {}
set winbefore [pcall xschem get current_win_path]
pcall calc::require_result
set winafter [pcall xschem get current_win_path]
check "S27 U8 every loan taken is given back (the viewer keeps its context)" \
    [list [llength [lsearch -all -exact $::s26_log {enter good_tok borrow=1}]] \
          [llength [lsearch -all -exact $::s26_log {leave good_tok}]]] {1 1}
check "S27 U8 ...and this window did not move" [list $winbefore $winafter] \
    [list $winbefore $winbefore]
check_true "S27 U8 ...the window path was really readable (not two empty strings)" \
    [expr {$winbefore ne {} && ![string match ERR:* $winbefore]}]

# --- U7: with NO result, Evaluate refuses in the ruled words ------------------
set ::wviewer::windows [dict create]
pcall calc::status {} 0
pcall .calc.mode.eval invoke
check "S27 U7 Evaluate with no result refuses in the ruled words -- the literal pinned against the HISTORY, which holds the sentence as composed, with the widget asserted to be `calc::status_fit` of it and not empty" \
    [list [s_said] [s_shows]] \
    [list "No simulation results are loaded. Run a simulation, or pick an existing one with ASE-L \u25b8 Results \u25b8 Select." fitted]
check_true "S27 U7 ...it names the command, and does NOT offer to launch ASE-L" \
    [expr {[string match {*Results*Select*} [set m [pcall calc::no_result_msg]]]
           && [string match {*Run a simulation*} $m]
           && ![string match {*[Ll]aunch*} $m] && ![string match {*[Oo]pen ASE*} $m]}]
check "S27 U7 ...and the gate says why it refused" \
    [list [dict get [set gr [pcall calc::require_result]] ok] [dict get $gr origin]] {0 none}

# --- R503f (FIXER ROUND): U7's sentence is never said to a user who has
#     ALREADY done what it asks -----------------------------------------------
# THE COLLISION, between two items of this same batch. R407a (item 7, spec
# §6.1) gives the `Results ▸ Select…` dialog a `here` arm: with no waveform
# viewer the session selects into the CURRENT context — ruled in deliberately,
# because "evaluate against last night's raw" happens BEFORE a run, which is
# exactly when no viewer exists. U6 says the Calculator does not read that
# context. A reviewer drove it with NO repo edit: the row read
# `(no raw file loaded)` and Evaluate answered "pick an existing one with
# ASE-L ▸ Results ▸ Select" — the gesture just performed successfully.
#
# The GAP is filed as issue 0516 and is deliberately NOT closed here: U6 is a
# USER ruling that says "removed entirely, not demoted", and an arm that reads
# this window's context — however conditioned — is the demotion it forbids.
# What IS closed is the advice. The test is STRUCTURAL (is there a live session
# with no viewer window?), reads no database, and hands Evaluate nothing: the
# refusal stands, it is only accurate now.
set ::ase::sessions [dict create sess_noview [dict create path /tmp/s26/nv.ase]]
set ::wviewer::windows [dict create]
# ⚠ AND THIS IS ISSUE 0516'S STATE EXACTLY: a result really IS selected in THIS
# window's context — that is what the `here` arm leaves behind — and U6 says the
# Calculator does not read it. The leg below carries both halves in one
# assertion, so it reds if the gate ever starts answering from here.
set ::s26_here [dict create idx 0 path /tmp/s26/here_arm.raw type tran cur 1 \
                    label {here_arm.raw (tran)}]
pcall calc::status {} 0
pcall .calc.mode.eval invoke
set nvmsg [s_said]
check "S27 R503f a session with NO viewer is told the obstacle, not 'pick one'" \
    [list $nvmsg [s_shows]] [list [pcall calc::no_viewer_msg] fitted]
check_true "S27 R503f ...and that sentence is not U7's, and does not re-ask the gesture" \
    [expr {[string match {*no waveform viewer*} $nvmsg]
           && [string match {*open the session's waveforms*} $nvmsg]
           && $nvmsg ne [pcall calc::no_result_msg]}]
check_true "S27 R503f ...the ROW's balloon gives the same advice as Evaluate" \
    [string match {*no waveform viewer*} [pcall bind .calc.res.path <Enter>]]
check "S27 R503f Evaluate still REFUSES — nothing is adopted from this window (U6)" \
    [list [dict get [pcall results::current] path] \
          [dg [set gnv [pcall calc::require_result]] ok] \
          [dg $gnv origin] [dg $gnv path]] {/tmp/s26/here_arm.raw 0 none {}}
set ::s26_here {}
# THE DISCRIMINATING POSITIVE CONTROL: the same session, now WITH a viewer whose
# context holds no result, gets U7's ruled sentence back. Without it, "always
# say the obstacle" would pass.
set ::wviewer::windows [dict create sess_noview [dict create win_path .nosuch9 top .]]
set ::s26_noresult {sess_noview}
pcall calc::status {} 0
pcall .calc.mode.eval invoke
check "S27 R503f ...and a session that HAS a viewer gets U7's ruled sentence" \
    [list [s_said] [s_shows]] [list [pcall calc::no_result_msg] fitted]
set ::s26_noresult {}
set ::wviewer::windows [dict create]
set ::ase::sessions [dict create]

# --- T-J again, at Evaluate: a refused borrow is not "no results" ------------
set ::wviewer::windows [dict create refused_tok [dict create win_path .nosuch1]]
pcall calc::status {} 0
pcall .calc.mode.eval invoke
set evalmsg [s_said]
check "S27 T-J ...and the widget shows the fitted form of that same sentence" [s_shows] fitted
check_true "S27 T-J Evaluate reports a REFUSED loan as refused, not as 'no results'" \
    [expr {[string match {*refused context switch*} $evalmsg]
           && [string match {*not an empty result list*} $evalmsg]
           && ![string match {*No simulation results are loaded*} $evalmsg]}]
check "S27 T-J ...and the gate carries the refusal as its own origin" \
    [dict get [pcall calc::require_result] origin] refused

# --- U9: Browse is DISABLED and it is not "not implemented" -------------------
check "S27 U9 Browse is still disabled" [pcall .calc.res.browse cget -state] disabled
check "S27 U9 ...the path entry is still readonly (nothing here edits it)" \
    [pcall .calc.res.path cget -state] readonly
check "S27 U9 ...and its command is the ruled stub" \
    [pcall .calc.res.browse cget -command] calc::browse_inert
check_true "S27 U9 the stub's sentence gives the REASON and points at the door" \
    [expr {[string match {*ASE-L*Results*Select*} [set b [pcall calc::browse_inert]]]
           && [string match {*consumes*} $b]
           && ![string match {*not implemented*} $b]}]
# ⚠ ANTI-VACUITY: a disabled button is only inert if Tk really refuses the
# press. `invoke` on a disabled button is a no-op, so the status line must not
# move — and the positive control is that the SAME gesture on an enabled button
# does move it.
pcall calc::status {} 0
pcall .calc.res.browse invoke
set afterbrowse [pcall .calc.status.msg get]
pcall .calc.mode.table invoke
check "S27 U9 a press on the disabled Browse says nothing (and Table proves the gesture works)" \
    [list $afterbrowse [pcall .calc.status.msg get]] \
    {{} {Table: not implemented (phase 10)}}

# --- U8 / R303, by grep: the Calculator SELECTS nothing ----------------------
# It consumes the session's selection and never makes one, so `results::select`
# — the one gesture that moves the engine — must not appear in calculator.tcl at
# all. Comment-stripped, because item 2's SEL82 and item 8 both met a check that
# a COMMENT satisfied.
set calcsrc {}
set s27_calcfile [file normalize \
    [file join [file dirname [info script]] .. .. src calculator.tcl]]
if {![catch {open $s27_calcfile r} fh]} {
    set calcsrc [read $fh] ; close $fh
}
set calccode {}
foreach ln [split $calcsrc "\n"] {
    if {[regexp {^\s*#} $ln]} continue
    regsub {;\s*#.*$} $ln {} ln
    append calccode $ln "\n"
}
check_true "S27 the source really was read (positive control)" \
    [expr {[string length $calccode] > 20000 && [string match {*proc calc::eval_click*} $calccode]}]
check "S27 U8 the Calculator never calls results::select" \
    [llength [lsearch -all -regexp [split $calccode "\n"] {results::select}]] 0
check "S27 U6 and the self-arm reader is gone from the source too" \
    [llength [lsearch -all -regexp [split $calccode "\n"] {raw rawfile}]] 0

# --- the row is a MAPPED widget carrying this, not just a variable -----------
set ::wviewer::windows [dict create good_tok [dict create win_path .nosuch2]]
pcall calc::results_refresh
update idletasks
check "S27 the picked path is in a MAPPED row, not just in a variable" \
    [list [pcall winfo ismapped .calc.res.path] [pcall winfo manager .calc.res.path] \
          [pcall .calc.res.path get]] \
    {1 pack /tmp/s26/second_run.raw}

# --- R705: nothing is cached. Take every shim away and the next query answers
#     from the world as it now is.
catch {rename ::results::current {}}
catch {rename ::calc_s26_current ::results::current}
catch {rename ::wviewer::enter_ctx {}}
catch {rename ::calc_s26_enter ::wviewer::enter_ctx}
catch {rename ::wviewer::leave_ctx {}}
catch {rename ::calc_s26_leave ::wviewer::leave_ctx}
catch {set ::wviewer::windows $::s26_savedwin}
catch {set ::ase::sessions $::s26_savedsess}
check_true "S27 shims are gone again (the real procs answer)" \
    [expr {[info commands ::calc_s26_current] eq {}
           && [pcall results::current] eq {}
           && ![string match ERR:* [pcall xschem get current_win_path]]}]
check "S27 R705: nothing was cached — the answer is live" \
    [pcall calc::results_source] {none {} {} {} {}}
pcall calc::results_refresh
check "S27 ...so the row is back to the no-result wording and the plain label" \
    [list [pcall .calc.res.path get] [pcall .calc.res.lab cget -text]] \
    {{(no raw file loaded)} {Results Dir:}}
check_true "S27 ...and the balloon reverted with it (the widget, not the formatter)" \
    [string match {*No simulation results are loaded*} [pcall bind .calc.res.path <Enter>]]

# --- A FIRST OPEN PUBLISHES THE ROW (fixer round) ----------------------------
# `calc::build_res` ends with `calc::results_refresh`, and its own comment flags
# that call as load-bearing — "do not delete it as an unlisted extra:
# `calc::open`'s raise arm does not run when there is nothing to raise". It had
# ZERO coverage: a reviewer deleted the line and the suite stayed ALL PASS,
# while a user's first Calculator open showed an EMPTY Results Dir entry and no
# tooltip at all — exactly the "an empty readonly entry and a broken one look
# identical" state W05's wording exists to prevent. Nothing could see it because
# S1's "second open is raise" calls `calc::open` twice and the RAISE arm
# refreshes before any later leg reads the row. So: close, clear the variable
# the entry is bound to, and open ONCE.
pcall calc::close
set ::calc::respath {}
check "S27 the row's variable really was cleared first (control)" \
    [nsval ::calc::respath] {}
pcall calc::open
update idletasks
check "S27 a FIRST open publishes the row — build_res's own refresh ran" \
    [list [pcall .calc.res.path get] [pcall .calc.res.lab cget -text]] \
    {{(no raw file loaded)} {Results Dir:}}
check_true "S27 ...and the balloon was attached on that first build too" \
    [string match {*No simulation results are loaded*} [pcall bind .calc.res.path <Enter>]]

# --- S28 the ARGUMENT DIALOG and the route-T click (R412 / R421, PLAN 5.4) ----
#
# Contract doc/claude/calculator_batch/CLICK_CONTRACT.md sections 8 and 9.
# Sibling tests/headless/test_calc_measure.tcl band MT11 owns `calc::fn_argspec`
#         -- the keys, order, labels, kinds, requiredness and defaults -- because
#         that proc needs NO Tk and so gates on BOTH arms.  Nothing about the
#         specification is re-measured here; this band drives the DIALOG.
# Sibling tests/headless/test_calc_widgets.tcl band CW14 owns the dialog's
#         widget INVENTORY -- one field per key, the transport, the pre-fill, the
#         WM-close path and the keyboard bindings -- built WITHOUT the modal
#         wrapper, which is why that band needs no poll.
#
# ⚠⚠ WRITTEN RED-FIRST, BEFORE ANY OF IT EXISTED.  `src/calculator.tcl` had zero
# `grab`, zero `tkwait` and zero `vwait`, and its only `toplevel` was `.calc`.
# Every row below failed when it was written; the transcript is in the receipt.
#
# ⚠ THIS BAND IS DISPLAY-ONLY AND THEREFORE GATE-ONLY.  This suite is a `dcases`
# entry ALONE and prints `RESULT: ALL PASS (0 checks)` under `--nogui`, so a
# headless number says nothing at all about any row here.  The armed spelling is
# `tests/headless/run_suites.sh test_calc_skeleton`.
#
# THE CONTRACT THIS BAND IS THE SPECIFICATION OF.  CLICK_CONTRACT section 8
# settles the PARENT (`rdw::scope_dialog`, with its build / done / wrapper split
# and its result PRE-SET TO CANCEL BEFORE THE BUILD) and leaves the names and
# the transport to the implementer; a red-first row cannot drive a dialog nobody
# has named, so this band chooses, following the parent's own vocabulary:
#
#   calc::arg_dialog <name>        -> a dict of key -> value, or {} for CANCEL
#   calc::arg_dialog_build <name>  -> builds and returns `.calc.arg`
#   calc::arg_dialog_done <w> <how>   `how` is `ok` or `cancel`
#   .calc.arg                      the child toplevel (transient for `.calc`)
#   .calc.arg.btns.ok  .calc.arg.btns.cancel
#   ::calc::argval(<key>)          one element per field, which is what the
#                                  field widgets are bound to and what a test
#                                  sets -- so no row here depends on a field
#                                  being an entry rather than a combobox
#
# THE IMPLEMENTATION STAGE MAY OVERRULE ANY OF THAT; what it may not do is leave
# the two disagreeing silently.  Everything here reaches the product through
# `ad_*`, so a different choice is an edit to those and not to the rows.
#
# ⚠⚠ WHY ROUTE T IS FREE AND WHAT MUST NOT BE TOUCHED TO KEEP IT SO.  There are
# twelve `fn_click` sites in `tests/` and NOT ONE clicks a route-T verb: ten name
# a verb literally (`average`, `dft`, `pzbode` -- routes P, N and X), one
# iterates the literal list `{average dft pzbode}`, and the dangerous-looking one
# iterates every entry the browser drew and would click all 34 T verbs EXCEPT
# that it `continue`s when `calc::fn_reason` answers empty -- which it does for
# T.  So the one-line change someone would reach for to fix the false message
# below, giving route T a reason, would make that loop assert the "is not
# available" phrasing over four verbs that ARE available.  The truthful sentence
# belongs in a route-T branch of `calc::fn_click`, which that loop never reaches,
# and band MT11 of the sibling suite gates `fn_reason T` staying empty on the
# COUNTED arm so a careless fix cannot wait for a display.
#
# ⚠ AND THE FOUR ROWS ABOVE IN THIS FILE THAT ASSERT THE PHASE-5 SENTENCE DRIVE
# ROUTE-P `average`, INCLUDING THE ONE THAT REACHES IT INDIRECTLY through
# `[.calc.fn.list itemcget [lindex $fnitems 0] -text]` -- which resolves to
# `average` because `fn_fill` lays out item `i = col*nrow + r` and the
# dictionary-sorted head of Special Functions is `average`.  Wiring route T
# therefore reddens none of them.  Wiring 5.1, route P's token insertion, would
# redden six, and is a separate decision with a real cost attached.
#
# ⚠⚠ THE FIRST TRAP IS A HANG AND NOT A FAILURE: `event generate` IS SYNCHRONOUS
# (`-when now` is the default).  A `Button-1` delivered to a T-route entry
# ENTERS `fn_click` -> `arg_dialog` -> `tkwait`, and THE NEXT LINE OF THIS SUITE
# NEVER RUNS.  Band S23's existing gesture band is Motion / Button-1 /
# ButtonRelease-1 on three consecutive lines; aimed at one of these verbs it
# would block on line two.  So every row here ARMS THE POLL BEFORE THE
# `event generate`, and the suite's own `XSCHEM_SUITE_WATCHDOG_MS` deadman -- the
# `source scratch.tcl` near the top of this file -- is the floor under a poll
# that somehow never fires.
#
# ⚠ HOLES, DECLARED RATHER THAN PAPERED OVER.  Each is something this band does
# NOT measure, said plainly so nobody reads a green run as covering it.
#
#  SH1 THE MEASUREMENT IS STUBBED ON THE OK PATH and the result path is not.
#      R421's operand source is the buffer and a real answer would need a loaded
#      raw and an open viewer; what this band measures is the SURFACE -- where
#      the number goes, what the status line says, what ONE undo does, and which
#      proc the click reached.  Whether the NUMBER is right is
#      tests/headless/test_calc_cross.tcl's and test_calc_measure.tcl's subject,
#      on the counted arm.
#  SH2 ONLY `cross` IS DRIVEN THROUGH THE OK PATH.  The other three are driven
#      through Cancel, through the result gate and through the empty-buffer
#      refusal, but no row presses OK on `riseTime`, `delay` or `dutyCycle` --
#      each would need its own recorder with its own derived formals.  The
#      STATIC half of the composition is covered on the counted arm instead:
#      band MT11 derives every key against the formals of both the measurement
#      proc and the surface proc for all four.  What stays open is `delay`'s
#      two-operand case, where signal A comes from the buffer and signal B is
#      typed -- band CW14 fences the PRE-FILL of both, nothing fences the call.
#  SH3 EVERY SENTENCE THIS GESTURE PUTS ON SCREEN IS UNRATIFIED.  The provenance
#      line, the route-T fall-through line and the empty-buffer refusal are the
#      assistant's words; the `rule` debt
#      `calc_argdialog_field_labels_and_delay_second_signal` covers the field
#      labels and `delay`'s second signal, and CLICK_CONTRACT section 5 files the
#      click message separately.  So the rows assert CONTAINMENT and MOVEMENT,
#      never a string -- except where a sentence is already ruled, which is
#      `calc::require_result`'s refusal, compared by IDENTITY in S28/6.
#  SH4 FOUR `look` DEBTS REMAIN AND NONE OF THEM IS FENCEABLE HERE: the dialog's
#      appearance on the real screen, that R421's provenance line fits the status
#      bar without eliding, tab order and the feel of Return/Escape, and that the
#      modal does not open behind `.calc`.  The LAST of those has its structural
#      half mechanised -- band CW14 asserts `wm transient` -- and the other three
#      need eyes.
#  SH5 THE `rpn` FIELD'S "NEVER PARSED" HALF (R401) IS UNFENCED.  A row can show
#      that a malformed `real` does not reach the verb; there is nothing
#      observable that distinguishes a dialog which left an RPN field alone from
#      one that parsed it and happened to accept it.
#  SH6 THE SHAPE-VALIDATION ROW DRIVES ONE FIELD OF ONE KIND -- a `real` given
#      text.  A non-integer `int` and a non-member `enum` are the same mechanism
#      and are not separately driven; MT11 fences that the KINDS are declared,
#      not that each is enforced.
#  SH7 SUB-BAND S28/7's VIEWER HAND-OFF IS RECORDED, NOT DRIVEN, and its six
#      buffer captures are green against a tree carrying unit J1 alone.  That is
#      stated rather than hidden: J1's own receipt declared those three claims as
#      unobservable on the counted arm and nothing in this tree has ever run
#      them, so S28/7 is the FIRST thing to measure them -- but the RED in it is
#      the hand-off leg, which answers `NOPROC` until unit J1b exists.  The
#      hand-off is stubbed because this suite has no loaded raw at all
#      (`calc::require_result` is itself a fixture here), so the recorder's `db`
#      is a fixture string and a live hand-off would chase a database that does
#      not exist.  That a trace really appears against its own X is band PL10 of
#      tests/headless/test_calc_plot.tcl, which has a real viewer window, and it
#      is gate-only for the same reason this band is.
#
# ⚠ THE DRIVER IS A POLL AND NEVER A DELAY, and the three load-bearing
# properties are measured in `test_rdw_keys_1245.tcl` rather than argued here:
# the condition is `[winfo exists $w]` AND `[grab current] eq $w` -- NAMING the
# window, because a bare `ne {}` was defeated by one unrelated grab elsewhere in
# the program; the give-up needs a poll COUNT and a WALL-CLOCK deadline, because
# `after 5` is a floor and a 900-poll give-up was timed at 6.0-6.5 s under load,
# PAST the 5 s deadman it was believed to sit inside; and BOTH TIMERS ARE
# CANCELLED AT THE END OF EVERY ROW, or row N's deadman destroys row N+1's
# dialog.  Rows S28/A and S28/B drive the two losing shapes.

check "S28 open returns .calc" [calc::open] .calc
update idletasks

# ⚠⚠ EACH SUB-BAND BELOW RUNS INSIDE ITS OWN CATCH, AND IN THIS FILE THAT IS NOT
# OPTIONAL.  Every other band here sits at FILE SCOPE, so a raise anywhere in it
# is caught by the whole-file `catch … bigerr` at the bottom, which prints ONE
# `UNEXPECTED ERROR:` and DELETES EVERY ROW BEHIND IT — issue 1616's incident, in
# which a band written to expose one defect hid 340 unrelated ones.  MEASURED
# while writing this band: one `expr` with a bareword in it (`$x ? GOT-A-MODAL :
# NO-MODAL`) aborted the file at S28/1 and the eleven sub-bands after it,
# including every hygiene row, were never run and reported nothing at all.  So
# this band borrows the sibling suites' `group` shape — a counted FAIL naming the
# band, and the bands after it still run.
proc s28band {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: band $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

proc ad_buf {} {
    if {![winfo exists .calc.buf]} { return MISSING }
    return [pcall .calc.buf get 1.0 end-1c]
}
proc ad_spec {name} {
    if {[info commands ::calc::fn_argspec] eq {}} { return {} }
    if {[catch {::calc::fn_argspec $name} r]} { return {} }
    if {[catch {llength $r}]} { return {} }
    return $r
}
proc ad_keys {name} {
    set out {}
    foreach row [ad_spec $name] { if {![catch {lindex $row 0} k]} { lappend out $k } }
    return $out
}
# the four verbs this stage makes reachable, DERIVED: a route-T catalogue row
# with a proc of its own.  Never a written-out list.
proc ad_verbs {} {
    set out {}
    foreach row [pcall calc::catalogue] {
        if {[catch {lindex $row 2} rt]} continue
        if {$rt ne {T}} continue
        set nm [lindex $row 0]
        if {[info commands ::calc::$nm] ne {}} { lappend out $nm }
    }
    return [lsort $out]
}
proc ad_tnoproc {} {
    set out {}
    foreach row [pcall calc::catalogue] {
        if {[catch {lindex $row 2} rt]} continue
        if {$rt ne {T}} continue
        set nm [lindex $row 0]
        if {[info commands ::calc::$nm] eq {}} { lappend out $nm }
    }
    return [lsort $out]
}

# --- THE RESULT GATE, STUBBED FOR THE WHOLE BAND ------------------------------
# WARN THE GATE COMES BEFORE THE DIALOG, AND THAT IS A DECISION THIS BAND MAKES
# AND MEASURES.  CLICK_CONTRACT section 3 gives the result path as
# `calc::eval_click`'s shape exactly -- `calc::require_result` gate ->
# `calc::rpn_of_buffer` -> measure -- and says nothing about where the DIALOG
# sits in that order.  Asking the user to fill in four fields and THEN telling
# them no simulation result is loaded is a form filled for nothing, so the gate
# runs first and row S28/6 below is the fence for it, driven with the gate's own
# refusal rather than with a stub.
#
# WARN SO EVERY ROW THAT NEEDS A DIALOG TO OPEN MUST SUPPLY A RESULT, and this
# suite has none: `calc::results_source` is already a band-S27 fixture answering
# from `::s26_cur`, which is empty by now, so the real gate refuses.  The stub
# below is the smallest thing that gets past it, and it is REMOVED before S28/6
# with a control row saying so.  `rename`, never `proc`.
set ad_rrstub 0
if {[info commands ::calc::require_result] ne {}
    && [info commands ::ad_keep_rr] eq {}} {
    rename ::calc::require_result ::ad_keep_rr
    proc ::calc::require_result {} {
        return [list ok 1 origin viewer path /tmp/s28/fake.raw type tran idx 0 \
                     token {s28tok} msg {}]
    }
    set ad_rrstub 1
}
check "S28 fixture: the result gate is stubbed to answer `ok`, because this suite has no loaded result and the gate runs BEFORE the dialog -- so without this every dialog row below would be measuring a refusal" \
    [list $ad_rrstub [dg [pcall calc::require_result] ok]] {1 1}
# ⚠ AND THE LOAN IS SHIMMED FOR THE STUB'S TOKEN, because Eval's measurement
# arm now runs the verb INSIDE the result's own context (`calc::meas_in_token`,
# calculator feedback batch item 1) and `s28tok` names no viewer, so the real
# `wviewer::enter_ctx` refuses it.  The shim GRANTS the loan for `s28tok` alone
# without switching anything, records the bracket, and delegates every other
# token to the real door; the measurement recorder reads `::AD_INLOAN`, so a
# row below can assert the verb ran INSIDE the bracket and not merely near it.
# Removed beside the result-gate stub in S28/6.  `rename`, never `proc`.
set ::AD_LOAN {} ; set ::AD_INLOAN 0 ; set ::AD_RECLOAN NOTCALLED
set ad_loanstub 0
if {[info commands ::wviewer::enter_ctx] ne {}
    && [info commands ::ad_keep_enter] eq {}} {
    rename ::wviewer::enter_ctx ::ad_keep_enter
    rename ::wviewer::leave_ctx ::ad_keep_leave
    proc ::wviewer::enter_ctx {token {borrow 0}} {
        if {$token ne {s28tok}} { return [::ad_keep_enter $token $borrow] }
        lappend ::AD_LOAN "enter borrow=$borrow"
        set ::AD_INLOAN 1
        return {1 {}}
    }
    proc ::wviewer::leave_ctx {token ticket} {
        if {$token ne {s28tok}} { return [::ad_keep_leave $token $ticket] }
        lappend ::AD_LOAN leave
        set ::AD_INLOAN 0
        return 1
    }
    set ad_loanstub 1
}

# --- THE MODAL DRIVER ---------------------------------------------------------
set ::AD_POLL_ID {} ; set ::AD_DEADMAN {} ; set ::AD_POLLS 0
set ::AD_GAVEUP 0   ; set ::AD_RAN 0 ; set ::AD_DEADLINE 0
## ⚠ ARMING DISARMS FIRST, AND THAT IS NOT TIDINESS.  Blanking the handles while
## the chain keeps running means `ad_disarm` can no longer reach it, and a poll
## is a SELF-RE-ARMING chain that lives seconds -- i.e. across rows -- so it will
## press OK on whatever dialog a later row has up.  That is a stronger form of
## the very flake the poll replaces, introduced by the fix for it
## (test_rdw_keys_1245.tcl row SD9).
proc ad_arm {script {budget 900} {deadman 5000}} {
    ad_disarm
    set ::AD_POLLS 0 ; set ::AD_GAVEUP 0 ; set ::AD_RAN 0
    set ::AD_DEADLINE [expr {[clock milliseconds] + $deadman - 500}]
    set ::AD_POLL_ID {}
    set ::AD_DEADMAN [after $deadman {catch {destroy .calc.arg}}]
    ad_poll_modal $script $budget
    return {}
}
proc ad_poll_modal {script budget} {
    set ::AD_POLL_ID {}
    incr ::AD_POLLS
    ## ⚠ THE GRAB MUST BE THIS DIALOG'S.  A bare `grab current` answers for EVERY
    ## grab the application holds on any display, so `ne {}` is satisfied by one
    ## unrelated grab and the poll then fires during the build's own `update`,
    ## with the keyboard still wherever it was -- which is exactly the losing
    ## shape row S28/B exists to forbid.
    if {[winfo exists .calc.arg] && [grab current] eq {.calc.arg}} {
        set ::AD_RAN 1
        uplevel #0 $script
        return
    }
    if {$::AD_POLLS >= $budget || [clock milliseconds] >= $::AD_DEADLINE} {
        set ::AD_GAVEUP 1 ; return
    }
    set ::AD_POLL_ID [after 5 [list ad_poll_modal $script $budget]]
}
proc ad_disarm {} {
    if {$::AD_POLL_ID ne {}} { catch {after cancel $::AD_POLL_ID} }
    if {$::AD_DEADMAN ne {}} { catch {after cancel $::AD_DEADMAN} }
    set ::AD_POLL_ID {} ; set ::AD_DEADMAN {} ; set ::AD_DEADLINE 0
    return {}
}
## The two sabotage fixtures delay the REAL build by spinning the EVENT LOOP,
## which is what display contention does on a loaded box; a busy-wait would prove
## nothing, because no timer can fire while Tcl is not in the event loop.
## `rename`, never `proc`, so a stub cannot shadow the thing it replaces.
proc ad_spin {ms} {
    set ::AD_SPIN 0
    after $ms {set ::AD_SPIN 1}
    vwait ::AD_SPIN
    return {}
}
proc ad_slow_install {when ms} {
    set ::AD_SLOW_WHEN $when ; set ::AD_SLOW_MS $ms
    if {[info commands ::calc::arg_dialog_build] eq {}} { return NOBUILDPROC }
    if {![llength [info commands ::calc::ad_real_build]]} {
        if {[catch {rename ::calc::arg_dialog_build ::calc::ad_real_build} e]} { return "ERR:$e" }
    }
    proc ::calc::arg_dialog_build {args} {
        if {$::AD_SLOW_WHEN eq {before}} { ad_spin $::AD_SLOW_MS }
        set w [uplevel 1 [linsert $args 0 ::calc::ad_real_build]]
        if {$::AD_SLOW_WHEN eq {after}} { ad_spin $::AD_SLOW_MS }
        return $w
    }
    return INSTALLED
}
proc ad_slow_none {} {
    set ::AD_SLOW_WHEN none
    if {[info commands ::calc::arg_dialog_build] eq {}} { return NOBUILDPROC }
    if {![llength [info commands ::calc::ad_real_build]]} {
        if {[catch {rename ::calc::arg_dialog_build ::calc::ad_real_build} e]} { return "ERR:$e" }
    }
    proc ::calc::arg_dialog_build {args} { return NO-DIALOG-EVER-BUILT }
    return INSTALLED
}
proc ad_slow_remove {} {
    set ::AD_SLOW_WHEN none
    if {![llength [info commands ::calc::ad_real_build]]} { return NOBUILDPROC }
    catch {rename ::calc::arg_dialog_build {}}
    if {[catch {rename ::calc::ad_real_build ::calc::arg_dialog_build} e]} { return "ERR:$e" }
    return [llength [info commands ::calc::arg_dialog_build]]
}

# --- R421a: THE SECOND GESTURE -----------------------------------------------
# ⚠ THE MEASUREMENT MOVED ONE PRESS LATER AND THE ROWS MOVED WITH IT.  R421a
# (the user, 2026-10-08) supersedes R421: OK now COMPOSES a comma-separated call
# into the buffer and measures nothing, and the Eval press on that call is what
# invokes the verb, routes the answer through `calc::fn_sink` and writes the
# provenance.  Every row in S28/4 and S28/7 that used to assert a number, a
# provenance sentence, a destination hand-off or a viewer raise AT OK now
# asserts it after this press, and the OK press gets its own claim: the composed
# text, read back through the product's own splitter.
#
# `invoke` and not a synthesized `<Button-1>`, which is band S27's own idiom at
# six sites in this file: `calc::eval_click` is the button's `-command` and
# `invoke` returns its result, which is `calc::status`'s return and therefore the
# sentence AS COMPOSED -- the second witness S28/4's return-value leg already
# rides on.  DECLARED: `invoke` exercises the `-command` and not the binding; the
# binding is band S23's and CW13's subject and no row here claims it.  There is
# no modal on this path, so unlike the OK press it cannot hang and needs no poll.
proc ad_eval {} { return [pcall .calc.mode.eval invoke] }

# A composed call read back through `calc::meas_split`, as `{verb arglist}`.
# ⚠ EVERY REFUSAL ANSWERS A NON-EMPTY SENTINEL, never `{}`: `{}` is what
# `meas_split` legitimately answers for a plain RPN expression, so a row
# comparing against `{}` could not tell "it is not a call" from "the proc is not
# there" from "it raised" -- and a comparison between two failures is the vacuous
# row this file's own band S29 fixture leg exists to catch.
proc ad_split {s} {
    if {[info commands ::calc::meas_split] eq {}} { return NOSPLITPROC }
    set m [pcall calc::meas_split $s]
    if {[string match ERR:* $m]} { return $m }
    if {$m eq {}} { return NOTACALL }
    set v [pcall dict get $m verb]
    set a [pcall dict get $m args]
    if {[string match ERR:* $v] || [string match ERR:* $a]} { return "NOKEYS:$m" }
    return [list $v $a]
}

# --- S28/0  the fall-through: 30 T verbs have no handler and must say so ------
s28band S28/0 {
# ⚠ CLICK_CONTRACT section 3: "There are 34 T rows and only 4 have procs; a
# blanket route-T branch strands 30 verbs with no handler."  The set is DERIVED
# from the catalogue and the namespace, never written out, and BOTH counts ride
# along -- a sweep over an empty population is green while measuring nothing,
# which this batch has now caught five times.
pcall calc::status {}
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {S28 INERT SENTINEL}
pcall .calc.buf edit reset
set ad_fallbuf [ad_buf]
set ad_fallstk [pcall .calc.stk.list size]
set ad_fallbad {} ; set ad_nfall 0
foreach nm [ad_tnoproc] {
    incr ad_nfall
    pcall calc::status {}
    ad_arm {} 20 300
    pcall calc::fn_click $nm
    update
    ad_disarm
    if {[winfo exists .calc.arg]} { lappend ad_fallbad $nm=OPENED-A-DIALOG }
    if {[pcall .calc.status.msg get] eq {}} { lappend ad_fallbad $nm=SILENT }
    if {[ad_buf] ne $ad_fallbuf} { lappend ad_fallbad $nm=TOUCHED-BUFFER }
    if {[pcall .calc.stk.list size] != $ad_fallstk} { lappend ad_fallbad $nm=TOUCHED-STACK }
}
check "S28 every route-T verb with NO proc falls through legibly: each one speaks, none opens a dialog, and none touches the buffer or the Stack -- the set and the sweep count are both DERIVED from the catalogue and the namespace, so a blanket route-T branch that stranded them would redden here" \
    [list $ad_nfall [llength [ad_verbs]] $ad_fallbad] {21 25 {}}
check_true "S28 fixture: the pre-sweep buffer snapshot is real text" \
    [expr {![string match ERR:* $ad_fallbuf]
           && [string match {*INERT SENTINEL*} $ad_fallbuf]}]
}

# --- S28/1  the four BUILT verbs are never told they do not exist -------------
s28band S28/1 {
# ⚠ CLICK_CONTRACT section 5: today a click on `cross` prints `function cross:
# not implemented (phase 5)` and `cross` IS implemented, with 187 gating checks,
# as are the other three with 135.  The sentence is true about the CLICK and
# false about the FUNCTION: four built-and-gated verbs currently tell the user
# they do not exist.  The replacement WORDING is user-visible and unratified, so
# this row fences only that the `calc::inert` composition is gone -- it is the
# one claim that can be made without choosing words for the user.
set ad_liebad {} ; set ad_nlie 0
foreach nm [ad_verbs] {
    incr ad_nlie
    pcall calc::status {}
    ad_arm {catch {.calc.arg.btns.cancel invoke}} 900 2500
    pcall calc::fn_click $nm
    update
    ad_disarm
    catch {destroy .calc.arg}
    set said [pcall .calc.status.msg get]
    if {[string match {*not implemented*} $said]} {
        lappend ad_liebad $nm=STILL-SAYS-NOT-IMPLEMENTED
    }
    if {[string match {*is not available*} $said]} { lappend ad_liebad $nm=SAYS-UNAVAILABLE }
}
check "S28 no verb that IS built is told it is not: no member of the derived clickable set gets `calc::inert`'s phase-5 sentence and none gets `fn_reason`'s \"is not available\" one -- the replacement wording is unratified and deliberately NOT asserted here, so this row says only that the false sentence is gone" \
    [list $ad_nlie $ad_liebad] {25 {}}
}

# --- S28/2  a REAL pointer gesture on a T entry opens a REAL modal ------------
s28band S28/2 {
# ⚠ THE POINTER IS PARKED SOMEWHERE NEUTRAL FIRST (the issue 1269 lesson in row
# SD1): a focus-dependent read inherits the pointer position, and parking it on
# the very window whose state is asserted is the same bug wearing a fix.
# ⚠ AND THE POLL IS ARMED BEFORE THE `event generate`, WHICH IS THE WHOLE POINT
# OF THIS ROW: the Button-1 enters `fn_click` -> `tkwait` synchronously, so a
# driver armed on the line AFTER it would never be armed at all.
# R208d (2026-10-12): a measurement's click refuses a buffer that reads an
# unqualified name BEFORE the dialog -- and S28/0's sentinel is three bare
# words -- so the gesture is made over a text that reads none.
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {time 3 -}
pcall .calc.fn.cat set {Special Functions}
pcall event generate .calc.fn.cat <<ComboboxSelected>>
update idletasks
set ad_target {}
foreach id [pcall .calc.fn.list find withtag fnentry] {
    if {[pcall .calc.fn.list itemcget $id -text] eq {cross}} { set ad_target $id ; break }
}
set ad_bb [pcall .calc.fn.list bbox $ad_target]
# â  EVERY NUMBER PROVED NUMERIC BEFORE `expr` SEES IT, and the llength is
# taken through `catch`: `ERR:invalid command name ".calc.fn.list"` IS a
# four-element list, and feeding one to `expr` has taken this whole FILE down in
# the outer catch twice already, with the bands behind it never run.
set ad_bbok 1
if {[catch {llength $ad_bb} ad_bbl]} { set ad_bbok 0 ; set ad_bb {} ; set ad_bbl 0 }
if {$ad_bbl != 4} { set ad_bbok 0 }
foreach v $ad_bb { if {![string is double -strict $v]} { set ad_bbok 0 } }
set ::AD_SEEN 0 ; set ::AD_GRABW {} ; set ::AD_GRABKIND {} ; set ::AD_FOCUS UNSET
set ad_gestured NO-GESTURE
if {$ad_bbok} {
    set gx [expr {int(([lindex $ad_bb 0] + [lindex $ad_bb 2]) / 2 - [.calc.fn.list canvasx 0])}]
    set gy [expr {int(([lindex $ad_bb 1] + [lindex $ad_bb 3]) / 2 - [.calc.fn.list canvasy 0])}]
    pcall event generate .calc <Motion> -x 5 -y 5
    update
    pcall calc::status {}
    ad_arm {
        catch {set ::AD_SEEN [expr {[winfo exists .calc.arg] ? 1 : 0}]}
        catch {set ::AD_GRABW [grab current]}
        catch {set ::AD_GRABKIND [grab status .calc.arg]}
        catch {set ::AD_FOCUS [focus]}
        catch {.calc.arg.btns.cancel invoke}
    }
    pcall event generate .calc.fn.list <Motion> -x $gx -y $gy
    pcall event generate .calc.fn.list <Button-1> -x $gx -y $gy
    pcall event generate .calc.fn.list <ButtonRelease-1> -x $gx -y $gy
    update
    ad_disarm
    catch {destroy .calc.arg}
    set ad_gestured [expr {$::AD_SEEN ? {GOT-A-MODAL} : {NO-MODAL}}]
}
check "S28 a REAL Motion + Button-1 on the `cross` entry reaches `fn_click` and really OPENS the modal, which holds a LOCAL grab (never `-global`: a global grab would freeze the GUI gate's Pause/Stop panel, a separate `wish` process, on a run against the user's own screen) and really holds the keyboard -- and the poll was armed BEFORE the synchronous `event generate`, or this row could not have returned at all" \
    [list [expr {$ad_bbok ? 1 : 0}] $ad_gestured $::AD_GRABW $::AD_GRABKIND \
          [expr {$::AD_FOCUS eq {.calc.arg} || [string match {.calc.arg.*} $::AD_FOCUS] ? 1 : 0}] \
          $::AD_RAN $::AD_GAVEUP \
          [expr {[winfo exists .calc.arg] ? 1 : 0}] [grab current]] \
    [list 1 GOT-A-MODAL .calc.arg local 1 1 0 0 {}]
}

# --- S28/3  R412 CANCEL LEAVES THE BUFFER BYTE-IDENTICAL ---------------------
s28band S28/3 {
# ⚠ S23's existing `INERT SENTINEL` IDIOM IS NOT SUFFICIENT HERE, and that is
# why this row exists rather than an extension of that one.  It captures the
# text, a count and a realness leg, and checks NONE of `edit modified`, the undo
# stack or the status history -- which are exactly the three that a dialog which
# TOUCHED the buffer and then undid itself moves while leaving the text
# byte-identical.  `calc::buf_insert_token` emits `edit separator`, so that
# shape is one line of code away.
# ⚠ `edit canundo` IS TK 8.6 ONLY and is deliberately not used: `edit modified`
# is 8.4+, and the UNDO WITNESS below is what actually measures the stack -- one
# `edit undo` after a Cancel must leave the buffer STILL equal to the capture,
# which a touch-then-undo fails because its undo pops the dialog's own edit.
# ⚠ AND THE COUNT RIDES ALONG (`ad_ncancel`): "no dialog opened" and "four opened
# and touched nothing" are otherwise the same green.
pcall calc::status {}
pcall .calc.buf delete 1.0 end
# R208d (2026-10-12): the Calculator refuses an unqualified v() at Eval AND at
# a measurement's click, so the S28 bands' buffers read the sweep scale alone
# (`time 3 -`, `time 3 - 2 *`, `time 3 /`): a text with no unqualified signal
# and no analysis qualifier, so the press neither refuses nor brackets an
# analysis, and the verbs here are recorders that never read it.  They were
# `v(out) v(in) -`-shaped before; nothing in these rows measured the signals.
pcall .calc.buf insert end {time 3 - 2 *}
pcall .calc.buf edit reset
pcall .calc.buf edit modified 0
pcall calc::buf_sync
set ad_c_text [ad_buf]
set ad_c_mod  [pcall .calc.buf edit modified]
set ad_c_hist [pcall calc::status_history]
set ad_c_msg  [pcall .calc.status.msg get]
set ad_c_stk  [pcall .calc.stk.list size]
set ad_cbad {} ; set ad_ncancel 0 ; set ad_nundo 0
foreach nm [ad_verbs] {
    ad_arm {catch {.calc.arg.btns.cancel invoke}} 900 2500
    set ans [pcall calc::fn_click $nm]
    update
    set ran $::AD_RAN
    ad_disarm
    if {[winfo exists .calc.arg]} { lappend ad_cbad $nm=DIALOG-LEFT-BEHIND }
    catch {destroy .calc.arg}
    if {!$ran} { lappend ad_cbad $nm=NO-DIALOG-TO-CANCEL ; continue }
    incr ad_ncancel
    if {[ad_buf] ne $ad_c_text}                      { lappend ad_cbad $nm=TEXT }
    if {[pcall .calc.buf edit modified] ne $ad_c_mod} { lappend ad_cbad $nm=MODIFIED }
    if {[pcall calc::status_history] ne $ad_c_hist}   { lappend ad_cbad $nm=HISTORY }
    if {[pcall .calc.status.msg get] ne $ad_c_msg}    { lappend ad_cbad $nm=STATUSLINE }
    if {[pcall .calc.stk.list size] != $ad_c_stk}     { lappend ad_cbad $nm=STACK }
    # THE UNDO WITNESS.  One undo must leave the buffer STILL equal to the
    # capture; a dialog that inserted and undid itself passes every leg above
    # and fails this one, because its undo has already been spent.
    pcall calc::buf_undo
    incr ad_nundo
    if {[ad_buf] ne $ad_c_text} { lappend ad_cbad $nm=UNDO-MOVED-IT }
    pcall calc::buf_redo
    if {[ad_buf] ne $ad_c_text} { lappend ad_cbad $nm=REDO-MOVED-IT }
    # â  THE FOUR MOVING CAPTURES ARE RE-TAKEN HERE, and the fifth is NOT.
    # The undo witness above is itself an edit: `calc::buf_undo` moves
    # `edit modified` and writes a status line, so carrying the first capture
    # forward would redden verb two for the WITNESS's doing and not the dialog's.
    # The TEXT is deliberately not re-taken -- it is the thing under test and is
    # compared against the original capture for every verb.
    pcall .calc.buf edit modified 0
    pcall calc::status {}
    set ad_c_mod  [pcall .calc.buf edit modified]
    set ad_c_hist [pcall calc::status_history]
    set ad_c_msg  [pcall .calc.status.msg get]
    set ad_c_stk  [pcall .calc.stk.list size]
}
check "S28 R412 Cancel leaves the buffer BYTE-IDENTICAL, measured on FIVE captures and not one: the text, `edit modified` (8.4+, never `edit canundo`), the status history, the status line and the Stack size -- PLUS the undo witness, because a dialog that touched the buffer and undid itself is byte-identical while having spent an undo; the cancelled count and the undo count both ride along, so \"no dialog opened\" and \"four opened and touched nothing\" are different greens" \
    [list $ad_ncancel $ad_nundo $ad_cbad] {25 25 {}}
check_true "S28 fixture: the pre-Cancel capture is a real, non-trivial expression and the history was non-empty" \
    [expr {$ad_c_text eq {time 3 - 2 *}
           && [string is boolean -strict $ad_c_mod]}]
}

# --- S28/4  R421 OK: the NUMBER, the PROVENANCE, and ONE undo ----------------
s28band S28/4 {
# ⚠ THREE PARTS, NONE OF THEM OPTIONAL, and part three is the one that will rot
# silently: a later change to the insertion path could leave the number right and
# the undo history subtly wrong, and nothing else in the tree would notice.
#
# ⚠ THE MEASUREMENT IS STUBBED AND THE RESULT PATH IS NOT.  R421's own operand
# source is `calc::rpn_of_buffer`, and reaching a real answer would need a loaded
# raw and an open viewer; what this band is about is the SURFACE -- where the
# number goes, what the status line says, and what one undo does.  So
# `calc::require_result` is made to answer `ok` and `calc::cross_scalar` is
# replaced by a RECORDER returning a known number, which also lets the row assert
# WHAT the click passed.  `calc::cross` is replaced by a COUNTER at the same time,
# because CLICK_CONTRACT section 3 requires the click to call the `_scalar`
# surface wrapper and not the raw proc -- the raw one answers `nth = 0` with
# success and a LIST and has no deferral, so a click that reached it would turn
# `nth 0` into a list arriving where R404 wants a number.
# `rename`, never `proc`, and restored on the way out with a control row saying so.
set ::AD_REC {} ; set ::AD_RAWCALLS 0
set ::AD_VALUE 0.0001234
# ⚠⚠ THE TWO STUBS CARRY THE REAL PROCS' OWN FORMAL NAMES, DERIVED WITH
# `info args`, AND A `{args}` STUB WOULD HAVE MEASURED THE FIXTURE INSTEAD OF
# THE PRODUCT.  MEASURED while proving this band can pass: a conforming
# reference composes the call BY KEY -- walking `info args` of the surface proc
# and taking each formal's value out of the dialog's answer -- so a stub declared
# `{args}` makes `info args` answer the single word `args`, no formal matches a
# key, and the reference correctly calls the stub with NOTHING.  The row then
# reads an empty argument list and reds against CORRECT code.  A test that
# replaces a proc must keep the part of its interface the caller reads.
# ⚠ AND EVERY FORMAL GETS A SENTINEL DEFAULT, so the recorder can report the
# arguments ACTUALLY PASSED rather than the formals it happens to have: without
# it a trailing `dataset` would be recorded at its own default and the row could
# not tell a call of four arguments from a call of five.
set ad_stubbed 0
if {[info commands ::calc::cross_scalar] ne {} \
        && [info commands ::calc::cross] ne {}} {
    set ad_cs_formals {}
    foreach ad_f [info args ::calc::cross_scalar] {
        lappend ad_cs_formals [list $ad_f AD-NOT-GIVEN]
    }
    set ad_cx_formals {}
    foreach ad_f [info args ::calc::cross] {
        lappend ad_cx_formals [list $ad_f AD-NOT-GIVEN]
    }
    rename ::calc::cross_scalar ::ad_keep_cs
    rename ::calc::cross ::ad_keep_cross
    proc ::calc::cross_scalar $ad_cs_formals {
        set ::AD_REC {}
        set ::AD_RECLOAN $::AD_INLOAN
        foreach f [info args ::calc::cross_scalar] {
            set v [set $f]
            if {$v eq {AD-NOT-GIVEN}} break
            lappend ::AD_REC $v
        }
        return [list ok 1 absent 0 value $::AD_VALUE dataset 0 dest {} msg {}]
    }
    proc ::calc::cross $ad_cx_formals {
        incr ::AD_RAWCALLS
        set pass {}
        foreach f [info args ::calc::cross] {
            set v [set $f]
            if {$v eq {AD-NOT-GIVEN}} break
            lappend pass $v
        }
        return [uplevel 1 [linsert $pass 0 ::ad_keep_cross]]
    }
    set ad_stubbed 1
}
pcall calc::status {}
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {time 3 -}
pcall .calc.buf edit reset
pcall .calc.buf edit modified 0
pcall calc::buf_sync
set ad_expr0 [ad_buf]
set ::AD_RAWCALLS 0 ; set ::AD_REC {}
set ad_okran 0
## ⚠ THE PRE-PRESS HISTORY ENTRY, because `calc::status {}` CLEARS THE WIDGET
## AND NOT THE HISTORY.  `s_said` reads the newest history entry, so a gesture
## that said nothing at all would pass a `spoke` leg on whatever band S27 left
## behind.  The rows below therefore assert that the newest entry MOVED, which is
## the same discipline the repaired S27 rows carry.
set ad_said0 [s_said]
ad_arm {
    catch {set ::calc::argval(level) 0.375}
    catch {set ::calc::argval(nth) 3}
    catch {set ::calc::argval(edge) falling}
    catch {.calc.arg.btns.ok invoke}
}
set ad_clickans [pcall calc::fn_click cross]
update
set ad_okran $::AD_RAN
ad_disarm
catch {destroy .calc.arg}
## ⚠ R421a: TWO GESTURES, AND THE CAPTURES ARE TAKEN BETWEEN THEM.  OK leaves
## a COMPOSED CALL and an invitation to evaluate it; the Eval press leaves the
## NUMBER and the provenance.  The recorder's log is read TWICE for the same
## reason -- `$ad_recok` is what the surface wrapper was handed by OK, which must
## be NOTHING, and `$::AD_REC` after the press is what Eval handed it.  Those two
## legs sit in ONE row below so neither can be vacuous: a recorder nothing ever
## reached would fail the second while passing the first.
set ad_built [ad_buf]
set ad_said [s_said]
set ad_shows [s_shows]
set ad_recok $::AD_REC
set ad_rawok $::AD_RAWCALLS
set ::AD_LOAN {} ; set ::AD_RECLOAN NOTCALLED
set ad_evalans [ad_eval]
set ad_loanlog $::AD_LOAN
set ad_recloan $::AD_RECLOAN
update
set ad_num [ad_buf]
set ad_prov [pcall .calc.status.msg get]
set ad_prov_said [s_said]
set ad_prov_shows [s_shows]
# ⚠ THE CLICK'S OWN RETURN RIDES ALONG, AND IT IS NOT DECORATION.  MEASURED
# while proving this band can pass: a conforming reference composed R421's
# provenance sentence as a double-quoted `"$name(...)"`, which in Tcl is an ARRAY
# ELEMENT reference -- `can't read "name(...)": variable isn't array` -- so the
# number reached the buffer, the status line kept the PREVIOUS sentence, and the
# click RAISED into `pcall`.  Without this leg the row above would have been the
# only witness and would have blamed the sentence rather than the raise.
check "S28 R421a part 1 -- OK COMPOSES A CALL INTO THE BUFFER AND MEASURES NOTHING: the buffer holds `cross(...)` on one line, and the four values the user typed come back out of the product's own `calc::meas_split` IN ORDER with the buffer's own RPN first.  THE ROUND TRIP IS THE CLAIM AND NOT THE SPELLING -- the separator and the paren shape are the product's and are never re-spelt here, so a ruling on the composed form reddens nothing -- and the click RETURNS rather than raising on the way" \
    [list $ad_stubbed $ad_okran \
          [expr {[string match ERR:* $ad_clickans] ? 0 : 1}] \
          [expr {[string match {cross(*)} $ad_built] ? 1 : 0}] \
          [expr {[string first "\n" $ad_built] < 0 ? {oneline} : {MULTILINE}}] \
          [ad_split $ad_built]] \
    [list 1 1 1 1 oneline [list cross [list {time 3 -} 0.375 3 falling]]]
check "S28 R421a part 1b -- THE EVAL PRESS ON THAT COMPOSED CALL IS WHAT MEASURES: the number REPLACES the call in the buffer as a bare literal (R404: \"a literal number\", where further arithmetic can use it), not as a sentence and not as an opaque handle, and the press RETURNS rather than raising.  This is R421's own part 1, retargeted onto the gesture the user now makes; what it replaced is asserted above rather than assumed, so the pair cannot both pass on a buffer nothing wrote" \
    [list $ad_stubbed \
          [expr {[string match ERR:* $ad_evalans] ? 0 : 1}] \
          [expr {$ad_evalans eq {} ? {SILENT} : {spoke}}] \
          [expr {[string is double -strict $ad_num] ? 1 : 0}] \
          [expr {[string is double -strict $ad_num]
                 && abs($ad_num - $::AD_VALUE) <= 1e-6 * abs($::AD_VALUE) ? 1 : 0}] \
          [expr {[regexp {^[-+0-9.eE]+$} $ad_num] ? 1 : 0}]] \
    {1 1 spoke 1 1 1}
# ⚠ NEW (R421a).  THE INVITATION IS PART OF THE GESTURE, NOT DECORATION.  OK
# no longer answers the user's question -- it hands back an expression and asks
# for a second press -- so a silent OK would look exactly like a broken verb.
# The WORDS are unratified (hole SH3) and are NOT asserted: what is asserted is
# that a sentence was written, that it is the one the product's own builder
# composes (by identity, never re-spelt here), that the widget holds
# `calc::status_fit` of it and is not empty, and that the newest HISTORY entry
# MOVED -- which is what stops this passing on a stale entry S27 left behind.
check "S28 R421a ...and OK SAYS SO: the compose press writes a sentence, it is `calc::meas_msg built`'s own string compared by IDENTITY rather than re-spelt, the widget shows the fitted form of it, R509 recorded it, and it NAMES THE VERB -- so a user who pressed OK and got an expression is told why, and an OK that silently rewrote their buffer reddens here" \
    [list $ad_stubbed \
          [expr {$ad_said eq {} ? {SILENT} : {spoke}}] \
          [expr {$ad_said ne $ad_said0 ? {moved} : {STALE}}] \
          [expr {$ad_said eq [pcall calc::meas_msg built cross] ? {identical} : "said:$ad_said"}] \
          $ad_shows \
          [expr {[string match {*cross*} $ad_said] ? 1 : 0}]] \
    {1 spoke moved identical fitted 1}
check "S28 R421a the EVAL PRESS calls the SURFACE wrapper `calc::cross_scalar` -- with the buffer's own RPN first and then the dialog's three values in the wrapper's formal order -- and NEVER the raw `calc::cross`, which answers `nth = 0` with success and a list and has no deferral.  ⚠ AND THE OK PRESS CALLED NEITHER OF THEM, which is the whole of R421a.  The empty recorder log at OK is NOT a vacuous leg: the SAME recorder in the SAME row is asserted NON-EMPTY one gesture later, so the two legs cannot both pass against a recorder nothing ever reached" \
    [list $ad_stubbed $ad_recok $ad_rawok $::AD_REC $::AD_RAWCALLS] \
    [list 1 {} 0 [list {time 3 -} 0.375 3 falling] 0]
check "S28 item 1 (calculator feedback batch) -- THE EVAL PRESS RAN THE VERB INSIDE THE RESULT'S OWN CONTEXT: one loan taken with the issue-0314 borrow, released after, and the surface wrapper was reached WHILE it was held.  Before this the verb ran in whatever context was current, so after a selector pick -- which leaves the DESIGN window current -- every measurement answered 'no simulation data loaded'; band PG14 of test_calc_pick.tcl drives that end to end" \
    [list $ad_loanstub $ad_loanlog $ad_recloan] \
    [list 1 [list {enter borrow=1} leave] 1]
check "S28 R421a part 2 -- THE EVAL PRESS writes the provenance sentence, which names the VERB, the EXPRESSION it was measured from, the ARGUMENTS it was measured with and the NUMBER: R404's \"comment of provenance\" made concrete, one gesture later than R421 put it.  The wording is unratified (SH3) so what is asserted is CONTAINMENT; the leg that it DIFFERS from the sentence OK left behind is what catches a wiring that measured at OK after all, and the `fitted` leg is what stops a sentence reaching the history and not the widget" \
    [list $ad_stubbed \
          [expr {[string match {*cross*} $ad_prov] ? 1 : 0}] \
          [expr {[string match "*$ad_expr0*" $ad_prov] ? 1 : 0}] \
          [expr {[string match {*0.375*} $ad_prov] ? 1 : 0}] \
          [expr {[string match {*falling*} $ad_prov] ? 1 : 0}] \
          [expr {[string match "*$ad_num*" $ad_prov] ? 1 : 0}] \
          $ad_prov_shows \
          [expr {$ad_prov_said ne $ad_said ? {differ} : {SAME}}]] \
    {1 1 1 1 1 1 fitted differ}
# ⚠ ONE undo, not two.  `calc::buf_insert_token` already emits
# `.calc.buf edit separator`, so the mechanism exists; what R421 adds is that the
# SEPARATOR PLACEMENT must make ONE undo put the user's expression back.  The
# second leg is what distinguishes one from two: after the single undo the buffer
# is the expression, and after a redo it is the number again.
pcall calc::buf_undo
set ad_undone1 [ad_buf]
pcall calc::buf_undo
set ad_undone2 [ad_buf]
set ad_canredo [pcall calc::buf_can redo]
pcall calc::buf_redo
set ad_redone1 [ad_buf]
pcall calc::buf_redo
set ad_redone2 [ad_buf]
check "S28 R421a part 3 -- ONE `edit undo` PER GESTURE, AND THERE ARE NOW TWO GESTURES: the first undo takes the number back to the COMPOSED CALL and the second takes that back to the user's own expression, with two redos walking it forward again.  BOTH separator pairs are fenced by this one row -- `calc::buf_set_expr`'s at OK and `calc::buf_set_number`'s at Eval -- and either of them left to Tk's autoseparators splits or collapses a step and reddens here.  THIS IS THE PART THAT WILL ROT SILENTLY: a later change to EITHER insertion path could leave the number right and the history subtly wrong, and nothing else in the tree would notice.  The composed text is re-asserted as a comparand rather than trusted, so neither undo leg can compare two failures" \
    [list $ad_stubbed \
          [expr {[string match {cross(*)} $ad_built] ? 1 : 0}] \
          $ad_undone1 $ad_undone2 \
          [expr {$ad_canredo ? {recoverable} : {LOST}}] \
          $ad_redone1 \
          [expr {[string is double -strict $ad_redone2]
                 && abs($ad_redone2 - $::AD_VALUE) <= 1e-6 * abs($::AD_VALUE) ? 1 : 0}]] \
    [list 1 1 $ad_built {time 3 -} recoverable $ad_built 1]
# ...and the sentence really MOVES with the arguments, which is what stops the
# containment legs above being satisfied by a fixed string that happens to carry
# the right substrings.
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {time 3 -}
pcall .calc.buf edit reset
set ::AD_REC {}
ad_arm {
    catch {set ::calc::argval(level) 0.625}
    catch {set ::calc::argval(nth) 1}
    catch {set ::calc::argval(edge) rising}
    catch {.calc.arg.btns.ok invoke}
}
set ad_clickans2 [pcall calc::fn_click cross]
update
set ad_okran2 $::AD_RAN
ad_disarm
catch {destroy .calc.arg}
set ad_built2 [ad_buf]
set ad_evalans2 [ad_eval]
update
set ad_prov2 [pcall .calc.status.msg get]
check "S28 R421a ...and BOTH ARTIFACTS really MOVE with what the user typed: a second measurement at a different level and the other edge COMPOSES a different call -- which splits back to its own three values and not the first measurement's -- and then EVALUATES to a different provenance sentence, each carrying its own edge word and not the other's.  So neither the composed text above nor the containment legs above can be satisfied by a fixed string, and the two artifacts are shown to move INDEPENDENTLY rather than one being read off the other" \
    [list $ad_stubbed $ad_okran2 \
          [expr {[string match ERR:* $ad_clickans2] ? 0 : 1}] \
          [expr {[string match ERR:* $ad_evalans2] ? 0 : 1}] \
          [ad_split $ad_built2] \
          [expr {$ad_built2 ne $ad_built ? {differ} : {SAME}}] \
          $::AD_REC \
          [expr {$ad_prov2 ne $ad_prov ? {differ} : {SAME}}] \
          [expr {[string match {*rising*} $ad_prov2] ? 1 : 0}] \
          [expr {[string match {*falling*} $ad_prov2] ? 1 : 0}]] \
    [list 1 1 1 1 [list cross [list {time 3 -} 0.625 1 rising]] differ \
          [list {time 3 -} 0.625 1 rising] differ 1 0]
# ⚠ NEW (R421a).  THE BUFFER IS NOW A VALIDATOR SURFACE AND NOTHING FENCED
# IT.  The dialog's fields are validated by `calc::arg_bad`/`calc::arg_trouble`,
# which the row below drives; but a composed call sits in an EDITABLE Text
# widget, so a wrong arity and a malformed value can now reach
# `calc::meas_eval` without ever passing through a form.  `calc::meas_vals` and
# `calc::meas_trouble` are that door's validator and these rows are its only
# behavioural fence.  In each case the Eval press must REFUSE in a sentence,
# must NOT reach the surface wrapper, and must LEAVE THE USER'S TEXT ALONE -- a
# refusal that cleared the buffer would destroy an expression they had just
# typed by hand, which is strictly worse than the refusal it replaced.
#
# ⚠ AND THE THIRD IS THE REGRESSION FENCE FOR EVERY EXISTING USER: a plain
# RPN expression must still fall through `calc::meas_split` to the ENGINE.  That
# is the one thing R421a could break for a gesture nobody asked to change, and
# `meas_split`'s own declared limit -- catalogue and syntax, never the loaded
# database -- is what makes it worth a row rather than an argument.
#
# `s_said` is captured BEFORE each press, because `calc::status {}` clears the
# widget and NOT the history: without that leg a press that said nothing passes
# on whatever the previous row left behind.
proc ad_evalrefuse {txt} {
    pcall .calc.buf delete 1.0 end
    pcall .calc.buf insert end $txt
    pcall .calc.buf edit reset
    pcall .calc.buf edit modified 0
    pcall calc::buf_sync
    set h0 [s_said]
    set ::AD_REC {} ; set ::AD_RAWCALLS 0
    set ans [ad_eval]
    update
    return [list ans $ans buf [ad_buf] rec $::AD_REC raw $::AD_RAWCALLS \
                said [s_said] shows [s_shows] \
                spoke [expr {[s_said] ne $h0 ? {spoke} : {SILENT}}]]
}
set ad_r_arity [ad_evalrefuse {cross(time 3 -, 0.375)}]
set ad_r_field [ad_evalrefuse {cross(time 3 -, not-a-number, 3, falling)}]
set ad_r_plain [ad_evalrefuse {time 3 -}]
check "S28 R421a NEW -- a call whose ARITY does not match the verb's formals is refused AT THE EVAL PRESS: a sentence is written, the surface wrapper is NOT reached, the raw proc is not reached either, and the text the user typed is left BYTE-IDENTICAL.  The sentence is compared by IDENTITY against `calc::meas_msg arity`'s own string with the count DERIVED from `calc::meas_formals`, so no arity is written out here and a verb gaining a formal moves the row with it" \
    [list $ad_stubbed [dg $ad_r_arity buf] [dg $ad_r_arity rec] [dg $ad_r_arity raw] \
          [expr {[string match ERR:* [dg $ad_r_arity ans]] ? 0 : 1}] \
          [dg $ad_r_arity spoke] [dg $ad_r_arity shows] \
          [expr {[dg $ad_r_arity said] eq \
                     [pcall calc::meas_msg arity cross \
                          [llength [pcall calc::meas_formals cross]]] ?
                 {identical} : "said:[dg $ad_r_arity said]"}]] \
    [list 1 {cross(time 3 -, 0.375)} {} 0 1 spoke fitted identical]
check "S28 R421a NEW -- a MALFORMED VALUE typed into a composed call is refused at the Eval press through the SAME predicate the dialog uses (`calc::arg_field_bad`), so a value typed into the buffer is held to the rule a value typed into the form is held to: a sentence is written, the surface wrapper is NOT reached, and the user's text does not move.  The WORDS are unratified (SH3): what is asserted is that the refusal is NON-EMPTY, names the verb, and is a DIFFERENT sentence from the arity refusal above" \
    [list $ad_stubbed [dg $ad_r_field buf] [dg $ad_r_field rec] [dg $ad_r_field raw] \
          [expr {[string match ERR:* [dg $ad_r_field ans]] ? 0 : 1}] \
          [dg $ad_r_field spoke] [dg $ad_r_field shows] \
          [expr {[string match {*cross*} [dg $ad_r_field said]] ? 1 : 0}] \
          [expr {[dg $ad_r_field said] ne [dg $ad_r_arity said] ? {differ} : {SAME}}]] \
    [list 1 {cross(time 3 -, not-a-number, 3, falling)} {} 0 1 spoke fitted 1 differ]
check "S28 R421a NEW -- A PLAIN RPN EXPRESSION STILL FALLS THROUGH TO THE ENGINE, which is the one thing R421a could have broken for a gesture nobody asked to change: `calc::meas_split` answers that this is NOT a call, the measurement layer is not reached (no surface wrapper, no raw proc), the buffer is NOT replaced by a number, and the Eval press still says something about the data.  The DECISION leg and the ACT legs are both carried, because a press that silently did nothing would satisfy either one alone" \
    [list $ad_stubbed [ad_split {time 3 -}] [dg $ad_r_plain buf] \
          [dg $ad_r_plain rec] [dg $ad_r_plain raw] \
          [expr {[string is double -strict [dg $ad_r_plain buf]] ? {NUMBER} : {expression}}] \
          [expr {[string match ERR:* [dg $ad_r_plain ans]] ? 0 : 1}] \
          [dg $ad_r_plain spoke] \
          [expr {[string match {*=*} [dg $ad_r_plain said]] ? {PROVENANCE} : {notprovenance}}]] \
    [list 1 NOTACALL {time 3 -} {} 0 expression 1 spoke notprovenance]
# ⚠ SHAPE VALIDATION, FENCED WITHOUT CHOOSING A SENTENCE FOR THE USER.
# CLICK_CONTRACT section 8: "the dialog validates SHAPE ONLY" -- `real` is a
# finite double, `int` is `string is integer -strict`, `enum` is membership, and
# an RPN field is non-empty text that is NEVER PARSED (R401).  What the dialog
# SAYS about a malformed field, and whether it stays up or closes, are both
# unratified, so neither is asserted.  What IS asserted is the only thing that
# matters for correctness: a malformed field must not be COMPOSED INTO THE CALL,
# and the buffer must not move.
# ⚠ THE DEADMAN IS SHORT HERE ON PURPOSE.  If the dialog refuses and STAYS UP,
# `fn_click` is still inside `tkwait` and this row would wait for the deadman; a
# 1500 ms one makes that cost a second and a half instead of five, and the
# pre-set-to-cancel slot then answers Cancel, which is the correct outcome for a
# window the user never got an answer out of.
set ::AD_REC {}
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {time 3 -}
pcall .calc.buf edit reset
set ad_badexpr [ad_buf]
ad_arm {
    catch {set ::calc::argval(level) {not-a-number}}
    catch {set ::calc::argval(nth) 1}
    catch {set ::calc::argval(edge) rising}
    catch {.calc.arg.btns.ok invoke}
} 900 1500
set ad_badans [pcall calc::fn_click cross]
update
set ad_badran $::AD_RAN
ad_disarm
catch {destroy .calc.arg}
check "S28 R412 a malformed field is never COMPOSED INTO THE CALL: with the level set to text that is not a finite double, OK does not reach the measurement proc and the buffer does not move.  What the dialog SAYS, and whether it stays up or closes, are unratified and deliberately NOT asserted -- only that no measurement happened on a value the verb would have had to refuse for it" \
    [list $ad_stubbed $ad_badran $::AD_REC [ad_buf] \
          [expr {[string match ERR:* $ad_badans] ? 0 : 1}]] \
    [list 1 1 {} $ad_badexpr 1]
if {$ad_stubbed} {
    catch {rename ::calc::cross_scalar {}}
    catch {rename ::calc::cross {}}
    catch {rename ::ad_keep_cs ::calc::cross_scalar}
    catch {rename ::ad_keep_cross ::calc::cross}
}
check "S28 CONTROL: the measurement stubs are off again and the real procs are back, so nothing below this point is measuring a fixture (the result gate stays stubbed until S28/6, which removes it deliberately)" \
    [list [expr {[info commands ::calc::cross_scalar] ne {} ? 1 : 0}] \
          [expr {[info commands ::calc::cross] ne {} ? 1 : 0}] \
          [llength [info commands ::ad_keep_cs]] \
          [llength [info commands ::ad_keep_cross]]] \
    {1 1 0 0}
}

# --- S28/7  R421 ON A WAVE ANSWER: the buffer is LEFT ALONE -----------------
s28band S28/7 {
# ⚠⚠ THIS SUB-BAND IS DISPLAY-ONLY AND THEREFORE GATE-ONLY, AND THAT IS NOT A
# PREFERENCE.  `calc::fn_measure` and `calc::buf_set_number` BOTH return early
# on `calc::has_win .calc.buf`, so under `--nogui` both are no-ops and this
# whole suite reports `RESULT: ALL PASS (0 checks)`.  A headless number says
# NOTHING about any row below.  The armed spelling is
# `tests/headless/run_suites.sh test_calc_skeleton`, and the gate's display arm
# is the first and only thing that runs it.
#
# WARN WHAT UNIT J1 LEFT UNFENCED, which is why this band exists at all.  J1
# shipped the shape router (`calc::fn_sink`) and the destination arm of the
# click, and its own receipt declared THREE claims it could not observe: that
# the RPN buffer is really left untouched when the answer is a wave, that the
# destination sentence really reaches `.calc.status.msg`, and that R421's undo
# is really unmoved.  Hole H12 of tests/headless/test_calc_wave_dest.tcl names
# the same three.  Nothing in this tree has ever run them.
#
# ⚠ AND R421's UNDO CLAIM INVERTS FOR A WAVE, which is the one thing a reader is
# most likely to get backwards.  S28/4's claim is *"ONE undo restores the
# expression"*, because a scalar answer PASTES a number and that paste is one
# undo step.  A wave answer pastes NOTHING, so there is no step to collapse and
# "one undo restores" would be asserting the wrong thing: the correct assertion
# is that the undo STATE IS UNCHANGED across the click -- the text, `edit
# modified`, and `calc::buf_can undo`/`redo` -- which is S28/3's Cancel idiom and
# not S28/4's one-undo idiom.  Both already exist in this band and the wave arm
# wants the first.
#
# ⚠ THE HINTS AS WELL AS THE HISTORY, and this is a trap for the implementation
# rather than a remark.  `calc::buf_can` reads the real `edit canundo` stack when
# `calc::edit_can_probe` is true and falls back to `::calc::fbundo`/`fbredo`
# otherwise, and those two are set by `calc::buf_note_edit`.  A hand-off that
# ended with a "refresh the buttons" line would reach `buf_note_edit` and claim
# *"an undo is available, no redo"* after changing nothing -- the user's undo
# HINTS moving while their undo HISTORY stood still, which is INVISIBLE on
# Tk 8.6 where `buf_can` reads the stack.  So both variables are captured.
#
# ⚠ TWO PRODUCT PROCS ARE RENAMED ASIDE AND THE SECOND ONE IS THE RED.
#  (a) `calc::dutyCycle_scalar` -> a RECORDER answering a wave.  `calc::arg_surface`
#      is literally *"if `::calc::<name>_scalar` exists, return it"*, so the
#      surface the click reaches is the wrapper and NOT `calc::dutyCycle`; a stub
#      of the verb would be bypassed.  The recorder carries the real proc's
#      FORMALS, derived with `info args`, each given a sentinel default -- S28/4's
#      own comment records what an `args` stub costs: `info args` answers one
#      word, no formal matches a dialog key, `calc::arg_values` composes NOTHING
#      and the row reds against correct code.
#  (b) `calc::wave_in_token` -> a RECORDER capturing what the click handed the
#      viewer.  THIS PROC DOES NOT EXIST ON A TREE CARRYING J1 ALONE, so the
#      install leg answers `NOPROC` and every row below is RED naming it.  It is
#      stubbed rather than driven because this suite has NO loaded raw at all
#      (`calc::require_result` is itself a fixture here), so the recorder's `db`
#      is a fixture string and a live hand-off would chase a database that does
#      not exist.  The viewer half's BEHAVIOUR -- a trace appearing against its
#      own X -- is band PL10 of tests/headless/test_calc_plot.tcl, which has a
#      real window.
#
# ⚠ AND BAND CW14 OF test_calc_widgets.tcl IS NOT A HOME FOR ANY OF THIS, which
# is recorded here because two receipts and this stage's own brief say it is.
# CW14's declared hole WH2 says it in its own words: *"NOTHING HERE DRIVES THE
# MODAL. No `grab`, no `tkwait`, no Cancel, no OK"* -- it builds through
# `calc::arg_dialog_build` and never `calc::arg_dialog`, which is exactly why it
# cannot hang and exactly why it cannot see a click, a buffer edit, an undo or a
# status sentence.  J1b adds no widget and no `-command`, so CW13's control
# sweep and CW14's inventory both hold unchanged and neither owes a new row.
set ::WV_REC {} ; set ::WV_HAND {}
set ::WV_DB  __s28_dest_fixture
set ::WV_SERIES {0.25 0.5 0.75}
set ::WV_SWEEP  {0.001 0.002 0.003}
set wv_stubbed 0
set wv_dc_formals {}
set wv_formals0 {}
if {[info commands ::calc::dutyCycle_scalar] ne {}
        && [info commands ::wv_keep_dc] eq {}} {
    set wv_formals0 [info args ::calc::dutyCycle_scalar]
    foreach wv_f $wv_formals0 {
        lappend wv_dc_formals [list $wv_f WV-NOT-GIVEN]
    }
    rename ::calc::dutyCycle_scalar ::wv_keep_dc
    proc ::calc::dutyCycle_scalar $wv_dc_formals {
        set ::WV_REC {}
        foreach f [info args ::calc::dutyCycle_scalar] {
            set v [set $f]
            if {$v eq {WV-NOT-GIVEN}} break
            lappend ::WV_REC $v
        }
        return [list ok 1 absent 0 shape wave value $::WV_SERIES sweep $::WV_SWEEP \
                     db $::WV_DB type table xname calcx yname calcy \
                     n [llength $::WV_SERIES] dataset 0 dest {} msg {}]
    }
    set wv_stubbed 1
}
# the hand-off recorder.  `NOPROC` here is unit J1b's red.
set wv_handstub NOPROC
if {[info commands ::calc::wave_in_token] ne {}
        && [info commands ::wv_keep_hand] eq {}} {
    rename ::calc::wave_in_token ::wv_keep_hand
    proc ::calc::wave_in_token {args} {
        set ::WV_HAND $args
        return [list ok 1 msg {}]
    }
    set wv_handstub ok
}
# ⚠⚠ R421a MOVED THE CAPTURES ONE GESTURE LATER, AND THAT IS THE WHOLE EDIT TO
# THIS SUB-BAND.  OK now WRITES the buffer -- it composes the call there, which
# is the ruling -- so *"the buffer is left alone"* can no longer be a claim about
# the OK press, and taking the captures before it would assert the OPPOSITE of
# the product.  They are therefore taken with the COMPOSED CALL already in the
# buffer and compared across the EVAL PRESS, which is where a wave answer now
# arrives.  The claim's strength is unchanged; its subject moved.
#
# ⚠⚠ AND THE UNDO WITNESS GETS STRONGER RATHER THAN WEAKER.  Before R421a the
# capture was taken on an EMPTY undo stack, so the witness was *"one undo cannot
# move the buffer off the capture"*.  There is now exactly ONE step on the stack
# -- OK's compose -- so the witness is *"one undo lands on the USER's own
# expression"*, which is false the moment the Eval press pushes a step of its own
# whether or not it also pops it: a paste that stayed moves the TEXT, a
# paste-and-undo leaves the text identical and moves `canredo`, and a paste whose
# step the undo swallowed leaves the first undo on the COMPOSED CALL instead.
#
# ⚠⚠ AND THE FALLBACK HINTS NEED A COUNTER NOW, BECAUSE THE CAPTURE IS NO
# LONGER ZERO.  Before R421a the captures were taken on a buffer nothing had
# written, so `::calc::fbundo`/`fbredo` read 0/0 and a hand-off that "refreshed
# the buttons" moved them.  OK's compose writes the buffer first, so those two
# already hold EXACTLY what a spurious refresh would write and the comparison
# went blind.  The claim is kept by counting the calls instead:
# `calc::buf_note_edit` is renamed to a DELEGATING counter, so the real proc
# still runs for the undo witness while the Eval press's own count is readable.
# The hint capture is KEPT as well, because it still catches a refresh that
# writes something different.  `rename`, never `proc`, installed AFTER the OK
# press so it measures Eval alone, and restored with a control row saying so.
pcall calc::status {}
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {time 3 /}
pcall .calc.buf edit reset
pcall .calc.buf edit modified 0
pcall calc::buf_sync
set wv_user0 [ad_buf]
set wv_said0 [s_said]
set ::WV_HAND {} ; set ::WV_REC {}
ad_arm {
    catch {set ::calc::argval(level) 0.5}
    catch {.calc.arg.btns.ok invoke}
}
set wv_okans [pcall calc::fn_click dutyCycle]
update
set wv_ran $::AD_RAN
ad_disarm
catch {destroy .calc.arg}
# what the OK press alone did: a composed call, the surface wrapper NOT called,
# nothing handed to the viewer.
set wv_built [ad_buf]
set wv_recok $::WV_REC
set wv_handok $::WV_HAND
# the `buf_note_edit` counter, installed between the two presses.
set ::WV_NOTE 0
set wv_notestub 0
if {[info commands ::calc::buf_note_edit] ne {}
        && [info commands ::wv_keep_note] eq {}} {
    rename ::calc::buf_note_edit ::wv_keep_note
    proc ::calc::buf_note_edit {args} {
        incr ::WV_NOTE
        return [uplevel 1 [linsert $args 0 ::wv_keep_note]]
    }
    set wv_notestub 1
}
# the six captures, taken the way S28/3 takes them -- nothing below should move.
set wv_text0 [ad_buf]
set wv_mod0  [pcall .calc.buf edit modified]
set wv_undo0 [pcall calc::buf_can undo]
set wv_redo0 [pcall calc::buf_can redo]
set wv_stk0  [pcall .calc.stk.list size]
set wv_fb0   [list [pcall set ::calc::fbundo] [pcall set ::calc::fbredo]]
set wv_hist0 [pcall calc::status_history]
set ::WV_NOTE 0
set wv_ans [ad_eval]
update
set wv_notewave $::WV_NOTE
set wv_said [pcall .calc.status.msg get]
set wv_moved {}
if {[ad_buf] ne $wv_text0}                      { lappend wv_moved TEXT }
if {[pcall .calc.buf edit modified] ne $wv_mod0} { lappend wv_moved MODIFIED }
if {[pcall calc::buf_can undo] ne $wv_undo0}     { lappend wv_moved CANUNDO }
if {[pcall calc::buf_can redo] ne $wv_redo0}     { lappend wv_moved CANREDO }
if {[pcall .calc.stk.list size] != $wv_stk0}     { lappend wv_moved STACK }
if {[list [pcall set ::calc::fbundo] [pcall set ::calc::fbredo]] ne $wv_fb0} {
    lappend wv_moved UNDO-HINTS
}
# ...and the undo WITNESS, which is the leg that separates "nothing was pasted"
# from "something was pasted and undone": with no new step on the stack, ONE
# `calc::buf_undo` lands on the user's OWN expression and the redo after it puts
# the composed call back.
pcall calc::buf_undo
set wv_undone [ad_buf]
pcall calc::buf_redo
set wv_redone [ad_buf]
check "S28/7 R421a on a WAVE answer the EVAL PRESS LEAVES THE RPN BUFFER ALONE and so does its UNDO STATE -- measured on SIX captures and not one: the text, `edit modified`, `calc::buf_can undo` and `redo`, the Stack size, and the two Tk-8.4 fallback hints, PLUS a delegating COUNTER on `calc::buf_note_edit`, which is the leg that replaces the hint comparison now that OK's compose has already written exactly the values a spurious refresh would write.  ⚠ THE CAPTURES SIT BETWEEN THE TWO PRESSES, because OK now composes INTO the buffer: the claim is about the press that measures, not the press that asks.  ⚠ AND THE UNDO CLAIM IS STILL THE OPPOSITE OF S28/4's -- nothing was pasted, so the assertion is that one undo lands on the USER's own expression, which is false the moment Eval pushed a step of its own whether or not it also popped it.  DISPLAY-ONLY: a --nogui run of this suite reports zero checks" \
    [list $wv_stubbed $wv_handstub $wv_notestub $wv_ran \
          [expr {[string match ERR:* $wv_okans] ? 0 : 1}] \
          [expr {[string match ERR:* $wv_ans] ? 0 : 1}] \
          [ad_split $wv_built] \
          $wv_moved \
          [expr {$wv_notewave == 0 ? {quiet} : "noted:$wv_notewave"}] \
          [expr {$wv_undone eq $wv_user0 ? 1 : 0}] \
          [expr {$wv_redone eq $wv_built ? 1 : 0}]] \
    [list 1 ok 1 1 1 1 \
          [list dutyCycle [list {time 3 /} 0.5 0 0 start]] {} quiet 1 1]
check "S28/7 R421a ...and the DESTINATION SENTENCE really reaches `.calc.status.msg` AT THE EVAL PRESS -- asserted through TWO independent witnesses, because a press that composed the sentence and raised on the way out leaves the field holding the PREVIOUS sentence, which is exactly what S28/4's return-value leg was added for: the press's own return value is the sentence, the widget's `get` is the same string, and it names the verb and the database the answer carried.  ⚠ AND IT IS NOT THE SENTENCE OK LEFT BEHIND, which is the leg that catches a wiring that handed the wave to the viewer at OK after all.  The WORDS are not asserted -- all of this stage's sentences are unratified and carry an open rule debt -- so what is asserted is the agreement, the containment and the movement" \
    [list $wv_stubbed $wv_handstub \
          [expr {[string match ERR:* $wv_ans] ? 0 : 1}] \
          [expr {$wv_said eq $wv_ans ? {agree} : {DIFFER}}] \
          [expr {[string match {*dutyCycle*} $wv_said] ? 1 : 0}] \
          [expr {[string match "*$::WV_DB*" $wv_said] ? 1 : 0}] \
          [expr {[pcall calc::status_history] ne $wv_hist0 ? {recorded} : {NOTRECORDED}}] \
          [expr {$wv_ans ne $wv_okans ? {differ} : {SAME}}] \
          [expr {[string match "*$::WV_DB*" $wv_okans] ? {OKNAMEDDB} : {okquiet}}]] \
    [list 1 ok 1 agree 1 1 recorded differ okquiet]
check "S28/7 R421a the EVAL PRESS HANDED THE ANSWER TO THE VIEWER, with the destination the verb named and the token the result gate named -- the half unit J1 deliberately did not do, which is why `wviewer::plot_sweeps_arm` still had zero callers and the user had to find the database in the Results picker and plot it by hand.  ⚠ AND THE OK PRESS HANDED IT NOTHING, which is R421a: a composing press that also plotted would be the gesture the user retracted.  That leg is not vacuous -- the same recorder in the same row is asserted CALLED one gesture later -- and it answers a WORD rather than the empty string, so `never called` and `called with nothing` are different greens.  The hand-off is RECORDED rather than driven here because this suite has no loaded raw at all; that a trace really appears against its own X is band PL10 of test_calc_plot.tcl, which has a real window, and it is gate-only too" \
    [list $wv_stubbed $wv_handstub \
          [expr {[llength $wv_handok] == 0 ? {untouched} : "handed:$wv_handok"}] \
          [expr {[llength $::WV_HAND] >= 2 ? {called} : "args:$::WV_HAND"}] \
          [expr {[llength $::WV_HAND] >= 1 ? [lindex $::WV_HAND 0] : {NOTCALLED}}] \
          [expr {[llength $::WV_HAND] >= 2 ?
                 [pcall dict get [lindex $::WV_HAND 1] db] : {NOTCALLED}}]] \
    [list 1 ok untouched called s28tok $::WV_DB]
check "S28/7 R421a ...and the SURFACE WRAPPER is what the EVAL PRESS reached, with the buffer's own RPN first and the dialog's values in the wrapper's formal order -- `calc::arg_surface` is literally if `::calc::<name>_scalar` exists return it, so a recorder on `calc::dutyCycle` would have been bypassed and the row would have measured nothing -- the default CYCLE really is the all-cycles zero that makes the answer a wave in the first place, and the call carries the verb's FULL arity, DERIVED from `calc::meas_formals` rather than counted out here, so the round trip through the composed text dropped no argument.  ⚠ AND THE OK PRESS REACHED IT NOT AT ALL" \
    [list $wv_stubbed \
          [expr {[llength $wv_recok] == 0 ? {untouched} : "called:$wv_recok"}] \
          [lrange $::WV_REC 0 1] \
          [expr {[lindex $::WV_REC 2] eq {0} ? {allcycles} : "cycle:[lindex $::WV_REC 2]"}] \
          [expr {[llength $::WV_REC] ==
                 [llength [pcall calc::meas_formals dutyCycle]] ?
                 {full-arity} : "arity:[llength $::WV_REC]"}]] \
    [list 1 untouched [list {time 3 /} 0.5] allcycles full-arity]
# THE CONTROL, and it is what separates "the wave arm did nothing" from "the
# surface is broken for every answer": with the SAME recorder installed but
# answering a SCALAR, the click must still paste a number and ONE undo must still
# put the expression back.  Without this leg a click that silently did nothing at
# all would pass every row above.
set ::WV_SCALARVAL 0.0004321
rename ::calc::dutyCycle_scalar ::wv_wave_rec
proc ::calc::dutyCycle_scalar $wv_dc_formals {
    set ::WV_REC {}
    foreach f [info args ::calc::dutyCycle_scalar] {
        set v [set $f]
        if {$v eq {WV-NOT-GIVEN}} break
        lappend ::WV_REC $v
    }
    return [list ok 1 absent 0 value $::WV_SCALARVAL dataset 0 dest {} msg {}]
}
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {time 3 /}
pcall .calc.buf edit reset
pcall .calc.buf edit modified 0
set wv_text1 [ad_buf]
set ::WV_HAND {}
ad_arm {
    catch {set ::calc::argval(level) 0.5}
    catch {.calc.arg.btns.ok invoke}
}
set wv_ans2 [pcall calc::fn_click dutyCycle]
update
set wv_ran2 $::AD_RAN
ad_disarm
catch {destroy .calc.arg}
set wv_built2 [ad_buf]
set ::WV_NOTE 0
set wv_evalans2 [ad_eval]
update
set wv_notescalar $::WV_NOTE
set wv_num [ad_buf]
pcall calc::buf_undo
set wv_back1 [ad_buf]
pcall calc::buf_undo
set wv_back2 [ad_buf]
check "S28/7 the CONTROL: with the same recorder answering a SCALAR the SAME TWO GESTURES still compose and then PASTE the number, and ONE undo PER GESTURE still walks it back -- the number to the composed call, the call to the user's expression -- while the viewer is NOT handed anything.  So a gesture pair that had silently done nothing at all would pass every row above and fails here, and the wave arm is a branch rather than a break.  ⚠ AND THIS IS ALSO THE `buf_note_edit` COUNTER'S POSITIVE CONTROL: the wave row asserts ZERO calls across its Eval press, which would be satisfied by a counter nothing could ever reach, and this path MUST reach it" \
    [list $wv_ran2 [expr {[string match ERR:* $wv_ans2] ? 0 : 1}] \
          [expr {[string match ERR:* $wv_evalans2] ? 0 : 1}] \
          [ad_split $wv_built2] \
          [expr {[string is double -strict $wv_num] ? 1 : 0}] \
          [expr {[string is double -strict $wv_num]
                 && abs($wv_num - $::WV_SCALARVAL)
                    <= 1e-6 * abs($::WV_SCALARVAL) ? 1 : 0}] \
          [expr {$wv_back1 eq $wv_built2 ? 1 : 0}] $wv_back2 \
          [expr {[llength $::WV_HAND] == 0 ? {untouched} : "handed:$::WV_HAND"}] \
          [expr {$wv_notescalar >= 1 ? {noted} : {NOTNOTED}}] \
          [expr {$wv_text1 eq {time 3 /} ? 1 : 0}]] \
    [list 1 1 1 [list dutyCycle [list {time 3 /} 0.5 0 0 start]] 1 1 \
          1 {time 3 /} untouched noted 1]
catch {rename ::calc::dutyCycle_scalar {}}
catch {rename ::wv_wave_rec ::calc::dutyCycle_scalar}
if {$wv_stubbed} {
    catch {rename ::calc::dutyCycle_scalar {}}
    catch {rename ::wv_keep_dc ::calc::dutyCycle_scalar}
}
if {$wv_handstub eq {ok}} {
    catch {rename ::calc::wave_in_token {}}
    catch {rename ::wv_keep_hand ::calc::wave_in_token}
}
if {$wv_notestub} {
    catch {rename ::calc::buf_note_edit {}}
    catch {rename ::wv_keep_note ::calc::buf_note_edit}
}
check "S28/7 CONTROL: all THREE renames are undone and the real procs are back with the formals they had on the way in -- captured before the rename rather than written down -- so nothing below this point is measuring a recorder.  `calc::buf_note_edit` is the third, added with R421a's counter, and it matters more than the other two: every undo hint in the rest of this file goes through it" \
    [list [expr {[info commands ::calc::dutyCycle_scalar] ne {} ? 1 : 0}] \
          [llength [info commands ::wv_keep_dc]] \
          [llength [info commands ::wv_wave_rec]] \
          [llength [info commands ::wv_keep_hand]] \
          [expr {[info commands ::calc::buf_note_edit] ne {} ? 1 : 0}] \
          [llength [info commands ::wv_keep_note]] \
          [pcall info args ::calc::dutyCycle_scalar]] \
    [list 1 0 0 0 1 0 $wv_formals0]
}

# --- S28/5  Escape is Cancel, through the real keyboard ----------------------
s28band S28/5 {
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {time 3 -}
pcall .calc.buf edit reset
set ad_esc_text [ad_buf]
ad_arm {catch {event generate .calc.arg <Key-Escape> -when now}}
set ad_escans [pcall calc::fn_click cross]
update
set ad_escran $::AD_RAN
ad_disarm
catch {destroy .calc.arg}
check "S28 Escape on the argument dialog is CANCEL through the real keyboard -- the dialog goes away, no grab and no window are left, and the buffer is untouched; the poll waits for the GRAB before it types, because Tk delivers a key event to the DISPLAY's focus window rather than to the window the event names, so a driver that waited on `winfo exists` alone would send this Escape somewhere else entirely" \
    [list $ad_escran [ad_buf] \
          [expr {[winfo exists .calc.arg] ? 1 : 0}] [grab current]] \
    [list 1 {time 3 -} 0 {}]
}

# --- S28/A  SABOTAGE: the driver fires BEFORE the toplevel exists ------------
s28band S28/A {
# ⚠ THE FIRST OF THE TWO LOSING SHAPES.  With the build delayed past the fixed
# delay a bet would have used, a `after <n>`-style driver fires with no window at
# all: every `catch` inside it hits nothing, the deadman cancels the dialog
# seconds later, and the row reports a PLAUSIBLE all-zeros tuple.  A POLL waits.
set ad_sabA [ad_slow_install before 300]
set ::AD_SAW_A 0
ad_arm {
    catch {set ::AD_SAW_A [expr {[winfo exists .calc.arg] ? 1 : 0}]}
    catch {.calc.arg.btns.cancel invoke}
}
set ad_tA [clock milliseconds]
pcall calc::fn_click cross
update
set ad_dtA [expr {[clock milliseconds] - $ad_tA}]
ad_disarm
catch {destroy .calc.arg}
set ad_remA [ad_slow_remove]
check "S28/A SABOTAGE the driver must not fire before the toplevel exists: with the build delayed 300 ms by spinning the EVENT LOOP -- which is what display contention does, and which a busy-wait could not reproduce because no timer fires while Tcl is outside the event loop -- the poll still lands on a real window and presses Cancel, in well under the deadman.  Under a fixed delay this row reads a plausible all-zeros tuple and burns the full deadman" \
    [list $ad_sabA $::AD_SAW_A $::AD_RAN $::AD_GAVEUP \
          [expr {$ad_dtA >= 250 ? 1 : 0}] [expr {$ad_dtA < 3000 ? 1 : 0}] \
          [expr {[winfo exists .calc.arg] ? 1 : 0}] [grab current] $ad_remA] \
    [list INSTALLED 1 1 0 1 1 0 {} 1]
}

# --- S28/B  SABOTAGE: the window is there and the GRAB is not ----------------
s28band S28/B {
# ⚠⚠ THIS IS THE ONE THAT SHIPS THE BUG, and it is the reason the poll's
# condition names the window instead of testing `grab current ne {}`.  The delay
# sits between the build and the wrapper's own `grab set`, so the toplevel EXISTS
# throughout -- a `winfo exists`-only poll fires HERE, with the keyboard still on
# whatever had it, and Tk then redirects the keystroke to the DISPLAY's focus
# window rather than to the window the event names.  A foreign grab is held on
# `.calc` across the whole row as well, so `[grab current] ne {}` is satisfied
# too and only `eq {.calc.arg}` waits for the real thing.
set ad_sabB [ad_slow_install after 200]
catch {grab set .calc}
set ::AD_GRABB UNSET ; set ::AD_FOCUSB UNSET
ad_arm {
    catch {set ::AD_GRABB [grab current]}
    catch {set ::AD_FOCUSB [focus]}
    catch {.calc.arg.btns.cancel invoke}
}
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {time 3 -}
pcall .calc.buf edit reset
pcall calc::fn_click cross
update
set ad_ranB $::AD_RAN
ad_disarm
catch {grab release .calc}
catch {destroy .calc.arg}
set ad_remB [ad_slow_remove]
check "S28/B SABOTAGE a grab held ANYWHERE ELSE is not this dialog's grab: with `.calc` holding one and the build delayed past the wrapper's own `grab set`, the poll still waits for `.calc.arg` to own the grab AND the keyboard before it presses anything -- under a bare `grab current` tested merely for non-emptiness the driver runs with the window present and the grab absent, which is the shape that PASSES a `winfo exists`-only poll and ships the bug" \
    [list $ad_sabB $ad_ranB $::AD_GRABB \
          [expr {$::AD_FOCUSB eq {.calc.arg} || [string match {.calc.arg.*} $::AD_FOCUSB] ? 1 : 0}] \
          [ad_buf] [expr {[winfo exists .calc.arg] ? 1 : 0}] [grab current] $ad_remB] \
    [list INSTALLED 1 .calc.arg 1 {time 3 -} 0 {} 1]
}

# --- S28/C  the poll can fail, but it cannot lie or linger -------------------
s28band S28/C {
# ⚠ TWO LEGS, ONE FIXTURE EACH.  (a) No dialog is ever CONSTRUCTED, so the
# wrapper's own `winfo exists` guard must answer Cancel at once: the poll gives
# up on its BUDGET and its script must never have run.  (b) A real dialog is
# built and NOBODY drives it -- `tkwait` is entered for real and only the deadman
# can end it, which is issue 0803's property asserted under the poll rather than
# assumed.  A short deadman is passed so the leg costs a third of a second.
# ⚠ `ad_spin` AND NOT `after <n>`: a bare `after ms` BLOCKS and enters no event
# loop, so the poll's own timers cannot fire during it and the budget is never
# spent.  Measured on the parent suite: the give-up leg read 0 that way.
set ad_noneC [ad_slow_none]
ad_arm {catch {.calc.arg.btns.ok invoke}} 10
pcall calc::fn_click cross
update
ad_spin 120
update
set ad_ranC $::AD_RAN ; set ad_gaveC $::AD_GAVEUP
ad_disarm
set ad_remC [ad_slow_remove]
ad_arm {} 900 400
set ad_tD [clock milliseconds]
pcall calc::fn_click cross
update
set ad_dtD [expr {[clock milliseconds] - $ad_tD}]
ad_disarm
catch {destroy .calc.arg}
check "S28/C the poll can fail but it cannot lie or linger: with no dialog ever CONSTRUCTED the driver script never runs and the poll gives up on its own budget instead of re-arming forever into the next row; and with a real dialog built and NOBODY driving it the deadman still ends it, `tkwait` returns, and no grab and no window are left behind" \
    [list $ad_noneC $ad_ranC $ad_gaveC $ad_remC \
          [expr {$ad_dtD >= 300 ? 1 : 0}] [expr {$ad_dtD < 2500 ? 1 : 0}] \
          [expr {[winfo exists .calc.arg] ? 1 : 0}] [grab current] \
          $::AD_POLL_ID $::AD_DEADMAN] \
    [list INSTALLED 0 1 1 1 1 0 {} {} {}]
}

# --- S28/6  THE GATE RUNS FIRST: no result, no form to fill ------------------
s28band S28/6 {
# WARN THE STUB COMES OFF HERE, ON PURPOSE, and the refusal is compared BY
# IDENTITY against what `calc::require_result` itself answers rather than against
# a sentence written out here -- U7's words are ruled verbatim and belong to
# `calc::no_result_msg`, and re-spelling one of them in a test is how two
# wordings for one fact get shipped.
# WARN AND THE EMPTY-BUFFER CASE RIDES ALONG.  A T verb measures the buffer's
# expression, so an empty buffer has nothing to measure and a dialog opened over
# it is four fields filled for nothing -- the same objection as the no-result
# case one line up.  The SENTENCE for it is unratified and deliberately not
# asserted; what is asserted is that something is said and no dialog opens.
if {$ad_rrstub} {
    catch {rename ::calc::require_result {}}
    catch {rename ::ad_keep_rr ::calc::require_result}
}
if {$ad_loanstub} {
    catch {rename ::wviewer::enter_ctx {}}
    catch {rename ::wviewer::leave_ctx {}}
    catch {rename ::ad_keep_enter ::wviewer::enter_ctx}
    catch {rename ::ad_keep_leave ::wviewer::leave_ctx}
}
check "S28/6 CONTROL: the loan shim is off again with the result-gate stub, and the real door is back" \
    [list [llength [info commands ::ad_keep_enter]] [llength [info commands ::ad_keep_leave]] \
          [pcall ::wviewer::enter_ctx s28tok]] \
    {0 0 {0 {}}}
set ad_gate [pcall calc::require_result]
set ad_gatemsg [dg $ad_gate msg]
pcall .calc.buf delete 1.0 end
pcall .calc.buf insert end {time 3 -}
pcall .calc.buf edit reset
set ad_gatebad {} ; set ad_ngate 0
foreach nm [ad_verbs] {
    incr ad_ngate
    pcall calc::status {}
    ad_arm {} 20 300
    pcall calc::fn_click $nm
    update
    ad_disarm
    if {[winfo exists .calc.arg]} { lappend ad_gatebad $nm=OPENED-A-DIALOG }
    catch {destroy .calc.arg}
    set ad_gsaid [s_said]
    if {$ad_gsaid ne $ad_gatemsg} { lappend ad_gatebad $nm=SAID($ad_gsaid) }
    if {[s_shows] ne {fitted}} { lappend ad_gatebad $nm=[s_shows] }
}
check "S28/6 the RESULT GATE runs BEFORE the dialog: with no simulation result loaded a route-T click refuses in `calc::require_result`'s OWN words -- compared by IDENTITY, never re-spelled here -- and never opens a form the user would have filled for nothing" \
    [list [expr {[info commands ::ad_keep_rr] eq {} ? 1 : 0}] \
          [dg $ad_gate ok] [expr {$ad_gatemsg ne {} ? 1 : 0}] \
          $ad_ngate $ad_gatebad] \
    {1 0 1 25 {}}
# ...and the same for an EMPTY buffer, with the gate back to answering `ok`.
set ad_rr2 0
if {[info commands ::calc::require_result] ne {} && [info commands ::ad_keep_rr] eq {}} {
    rename ::calc::require_result ::ad_keep_rr
    proc ::calc::require_result {} {
        return [list ok 1 origin viewer path /tmp/s28/fake.raw type tran idx 0 \
                     token {s28tok} msg {}]
    }
    set ad_rr2 1
}
pcall .calc.buf delete 1.0 end
pcall .calc.buf edit reset
pcall calc::buf_sync
set ad_emptybad {} ; set ad_nempty 0
foreach nm [ad_verbs] {
    incr ad_nempty
    pcall calc::status {}
    ad_arm {} 20 300
    pcall calc::fn_click $nm
    update
    ad_disarm
    if {[winfo exists .calc.arg]} { lappend ad_emptybad $nm=OPENED-A-DIALOG }
    catch {destroy .calc.arg}
    if {[pcall .calc.status.msg get] eq {}} { lappend ad_emptybad $nm=SILENT }
    if {[ad_buf] ne {}} { lappend ad_emptybad $nm=TOUCHED-BUFFER }
}
if {$ad_rr2} {
    catch {rename ::calc::require_result {}}
    catch {rename ::ad_keep_rr ::calc::require_result}
}
check "S28/6 ...and an EMPTY buffer is refused before the dialog too: a T verb measures the buffer's expression, so there is nothing to measure and nothing to ask about.  The sentence is unratified and NOT asserted; what is asserted is that one was written, that no form opened, and that the buffer stayed empty" \
    [list $ad_nempty $ad_emptybad \
          [expr {[info commands ::ad_keep_rr] eq {} ? 1 : 0}]] \
    {25 {} 1}
}

# --- S28/8  THE STATUS LINE'S BUDGET, AGAINST THE REAL ENTRY ------------------
# The pixel half of band MT20 of tests/headless/test_calc_measure.tcl, which is
# `hcases` and therefore measures the elision ALGORITHM on a character fallback.
# Only a display arm can measure the thing a user actually meets: a real `Entry`,
# a real width, and the font their Tk resolved.  Three claims live here and
# nowhere else.
#
#  (a) THE ROOM IS THE LIVE WIDGET'S.  `calc::status_room` must answer the `px`
#      unit here and its number must be read off `winfo width`, not cached and
#      not a constant -- otherwise every fit on a resized window is wrong.
#  (b) EVERY SENTENCE THE TREE CAN COMPOSE FITS, measured with `font measure`
#      against the entry's own font, over a population DERIVED from the
#      namespace: each `calc::*_msg` builder's own `switch` patterns, plus one
#      provenance line per member of the derived clickable set.
#  (c) THE CHARACTER FALLBACK NEVER CLAIMS MORE ROOM THAN THERE IS.  This is
#      what keeps `calc::status_chars` from being a number nothing re-checks: no
#      member of that population that is short enough for the fallback may
#      overflow the real entry.  Raising the fallback reddens this row on a real
#      sentence instead of quietly letting one through.
#
# ⚠ A PIXEL WIDTH IS ENVIRONMENT DEPENDENT -- font, DPI, window size, the user's
# Tk -- so no figure below reaches an expectation.  Every width claim answers a
# WORD (`fits` / `over`), and the numbers appear only inside a failure detail,
# where they are what a reader needs.  What (c) asserts is therefore not "80
# characters is 613 pixels" but the IMPLICATION, re-measured on whatever
# environment the run happens on.
#
# ⚠ THIS BAND WAS CONFIRMED BY A BUILT SABOTAGE RATHER THAN BY ARGUMENT:
# `calc::status_fit` shadowed to the identity -- which is the tree exactly as it
# was before this stage -- reddens (b) and the invariant row below, and
# `calc::status_chars` raised past the measured bound reddens (c).  The receipt
# carries both transcripts.
s28band S28/8 {
proc s88_arms {nm} {
    if {[info procs ::calc::$nm] eq {}} { return "NOPROC:calc::$nm" }
    set out {}
    foreach ln [split [info body ::calc::$nm] "\n"] {
        if {[regexp {^[ \t]*([a-zA-Z_][a-zA-Z0-9_]*)[ \t]+\{[ \t]*return} $ln -> k]} {
            lappend out $k
        }
    }
    return $out
}
proc s88_builders {} {
    set out {}
    foreach p [lsort [pcall info procs ::calc::*_msg]] { lappend out [namespace tail $p] }
    return $out
}
proc s88_clickable {} {
    set out {}
    foreach row [pcall calc::catalogue] {
        if {[lindex $row 2] ne {T}} continue
        set nm [lindex $row 0]
        if {[info commands ::calc::$nm] eq {}} continue
        if {[llength [pcall calc::fn_argspec $nm]] == 0} continue
        lappend out $nm
    }
    return [lsort $out]
}
# one provenance line per clickable verb, composed through the product's own
# proc over values built the way `calc::arg_values` builds them.
proc s88_prov {nm num} {
    set sp [pcall calc::arg_surface $nm]
    if {[string match ERR:* $sp]} { return $sp }
    set have [list rpn {v(sq)}]
    foreach row [pcall calc::fn_argspec $nm] {
        set d [lindex $row 4]
        if {$d eq {}} { set d 0 }
        lappend have [lindex $row 0] $d
    }
    set v {}
    foreach f [pcall info args ::calc::$sp] {
        if {![dict exists $have $f]} break
        lappend v $f [dict get $have $f]
    }
    return [pcall calc::arg_provenance $nm $v $num]
}
# the whole derived population: every builder arm's sentence, the zero-argument
# ruled ones, every provenance line, and every hand-off composition.
proc s88_population {} {
    set out {}
    foreach nm [s88_builders] {
        set a [s88_arms $nm]
        if {[string match NOPROC:* $a]} { lappend out $a ; continue }
        if {[llength $a] == 0} {
            set s [pcall calc::$nm]
            if {$s ne {}} { lappend out $s }
            continue
        }
        foreach k $a {
            set s [pcall calc::$nm $k settlingTime groupDelay]
            if {$s ne {}} { lappend out $s }
        }
    }
    foreach nm [s88_clickable] { lappend out [s88_prov $nm 4999.999999999956] }
    foreach p {wave_in_token wave_show} {
        set b [pcall info body ::calc::$p]
        if {[string match ERR:* $b]} continue
        foreach {all k} [regexp -all -inline \
                             {calc::cross_msg[ \t]+([a-zA-Z_][a-zA-Z0-9_]*)} $b] {
            lappend out [pcall calc::handoff_sentence settlingTime __calc_dest7 0 \
                             [pcall calc::cross_msg $k __calc_dest7 x]]
        }
    }
    return $out
}
set s88_room [pcall calc::status_room]
set s88_w [pcall winfo width .calc.status.msg]
set s88_f TkTextFont
catch {set s88_f [.calc.status.msg cget -font]}
# the entry's OWN font, passed in rather than reached for, so this helper cannot
# measure a different font from the one the widget renders with.
proc s88_px {f s} {
    set n -1
    catch {set n [font measure $f $s]}
    return $n
}
set s88_roomn -1
if {[llength $s88_room] == 2 && [string is integer -strict [lindex $s88_room 1]]} {
    set s88_roomn [lindex $s88_room 1]
}
check "S28/8 (a) the room is the LIVE widget's and not a cached number or a constant: with a real entry mapped `calc::status_room` answers the PIXEL unit, its figure is read off `winfo width` rather than from the character fallback, and it leaves a small allowance for the entry's own border -- so a fit on a resized window uses the width the window has now" \
    [list [expr {[llength $s88_room] == 2 ? [lindex $s88_room 0] : "SHAPE:$s88_room"}] \
          [expr {[string is integer -strict $s88_w] && $s88_w > 100 ? 1 : "width:$s88_w"}] \
          [expr {$s88_roomn > 0 && $s88_roomn < $s88_w
                 && ($s88_w - $s88_roomn) <= 8 ? {tracks-width} : "room:$s88_roomn/$s88_w"}] \
          [expr {$s88_roomn != [pcall calc::status_chars] ? {not-the-fallback} : {FALLBACK}}]] \
    {px 1 tracks-width not-the-fallback}
set s88_pop [s88_population]
set s88_bad {} ; set s88_over 0 ; set s88_short 0 ; set s88_unsafe {}
foreach s $s88_pop {
    if {[string match NOPROC:* $s] || [string match ERR:* $s]} { lappend s88_bad $s ; continue }
    set px [s88_px $s88_f $s]
    if {$px < 0} { lappend s88_bad "NOMEASURE:[string range $s 0 30]" ; continue }
    if {$px > $s88_roomn} { incr s88_over }
    if {[string length $s] <= [pcall calc::status_chars]} {
        incr s88_short
        if {$px > $s88_roomn} { lappend s88_unsafe "[string length $s]ch/${px}px" }
    }
    set f [pcall calc::status_fit $s]
    set fpx [s88_px $s88_f $f]
    if {$fpx > $s88_roomn} { lappend s88_bad "STILL-OVER:${fpx}/$s88_roomn:[string range $s 0 30]" }
}
check "S28/8 (b) EVERY sentence the tree can compose fits the REAL entry once `calc::status_fit` has seen it, measured with `font measure` against the widget's own font over a population DERIVED from the namespace -- every `calc::*_msg` builder's own switch patterns, the ruled zero-argument sentences, one provenance line per member of the derived clickable set, and one composed hand-off refusal per kind `calc::wave_in_token` and `calc::wave_show` can build.  Band MT20 can only measure this against a character fallback" \
    $s88_bad {}
check "S28/8 (b) ...and the sweep is NOT VACUOUS: the population clears a floor, a NON-EMPTY part of it is over the real room BEFORE fitting, and the builder and clickable sets the population is derived from are both non-empty -- so an empty offender list above cannot be an empty sweep" \
    [list [expr {[llength $s88_pop] >= 80 ? {atleast80} : "only:[llength $s88_pop]"}] \
          [expr {$s88_over > 0 ? {someover} : {NONEOVER}}] \
          [expr {[llength [s88_builders]] >= 4 ? 1 : 0}] \
          [expr {[llength [s88_clickable]] >= 4 ? 1 : 0}]] \
    {atleast80 someover 1 1}
check "S28/8 (c) the character fallback NEVER CLAIMS MORE ROOM THAN THERE IS, which is what stops `calc::status_chars` being a number nothing re-checks: no member of that population short enough for the fallback overflows the real entry, measured in pixels in this run.  Raising the fallback reddens this row on a real sentence; the count of members that are short enough rides along so the implication cannot hold over an empty set" \
    [list $s88_unsafe [expr {$s88_short >= 40 ? {atleast40} : "only:$s88_short"}]] \
    {{} atleast40}
# --- the invariant the elision introduces, stated once and asserted here -----
# The WIDGET holds the fitted text; the RETURN VALUE and the HISTORY hold the
# sentence as composed.  That is what keeps every caller that does
# `return [calc::status ...]` -- and every row comparing one of those returns by
# identity, `calc::browse_inert`'s S27 row among them -- reading the full string,
# while R509's history combobox can still re-display the whole of it.
set s88_long {}
foreach s $s88_pop {
    if {[string match NOPROC:* $s] || [string match ERR:* $s]} continue
    if {[string length $s] > [string length $s88_long]} { set s88_long $s }
}
pcall calc::status {}
set s88_hist0 [pcall calc::status_history]
set s88_ret [pcall calc::status $s88_long]
set s88_shown [pcall .calc.status.msg get]
set s88_hist1 [pcall calc::status_history]
check "S28/8 the elision's own invariant, which no row stated before: the WIDGET holds `calc::status_fit` of the sentence -- shorter, carrying the marker, still opening on its own first words -- while the RETURN VALUE and the HISTORY's newest entry hold the sentence AS COMPOSED.  That is what keeps a caller's `return [calc::status ...]` and R509's re-display reading the whole text, and it is the leg a shadowed `status_fit` reddens.  The history leg is a PREPEND and a CAP rather than a length delta, because R509's 50-entry cap is already reached by this point in the file and a `+1` leg was RED on correct code for that reason" \
    [list [expr {$s88_ret eq $s88_long ? {return-whole} : {RETURN-CUT}}] \
          [expr {[lindex $s88_hist1 0] eq $s88_long ? {history-whole} : {HISTORY-CUT}}] \
          [expr {$s88_shown eq [pcall calc::status_fit $s88_long] ? {widget-fitted} : {WIDGET-RAW}}] \
          [expr {[string length $s88_shown] < [string length $s88_long] ? {shorter} : {NOTSHORTER}}] \
          [expr {[string first [pcall calc::status_marker] $s88_shown] >= 0 ? {marked} : {UNMARKED}}] \
          [expr {[string first [string range $s88_long 0 11] $s88_shown] == 0 ? {opens} : {LOSTHEAD}}] \
          [expr {[lindex $s88_hist1 1] eq [lindex $s88_hist0 0] ? {prepended} : {NOTPREPENDED}}] \
          [expr {[llength $s88_hist1] <= [pcall set ::calc::histmax] ? {capped} : {UNCAPPED}}]] \
    {return-whole history-whole widget-fitted shorter marked opens prepended capped}
# ...and R421's ANSWER really arriving whole in the widget, which is the finding
# this band exists for: the line the user reads must END on the complete number.
set s88_num 4999.999999999956
set s88_cut {}
foreach nm [s88_clickable] {
    set s [s88_prov $nm $s88_num]
    if {[string match NOPROC:* $s] || [string match ERR:* $s]} { lappend s88_cut "$nm:$s" ; continue }
    pcall calc::status $s
    set shown [pcall .calc.status.msg get]
    if {![string match "* = $s88_num" $shown]} { lappend s88_cut "$nm:WIDGET-CUT" }
    if {[s88_px $s88_f $shown] > $s88_roomn} { lappend s88_cut "$nm:OVER" }
}
check "S28/8 R421 the measured ANSWER reaches the REAL entry whole, for every member of the derived clickable set: the text the widget holds ends on the complete number and measures inside the room.  Measured on the shipped window before this stage, `frequency` rendered `= 49` for that same answer -- a hundredfold-wrong figure with no marker and nothing to say it was a prefix, which is the finding this band closes" \
    $s88_cut {}
pcall calc::status {}
catch {rename ::s88_arms {}}
catch {rename ::s88_builders {}}
catch {rename ::s88_clickable {}}
catch {rename ::s88_prov {}}
catch {rename ::s88_population {}}
catch {rename ::s88_px {}}
}

# --- S28/D  the grab is LOCAL, structurally as well as behaviourally ---------
s28band S28/D {
# ⚠ CLICK_CONTRACT section 9(d): the tree's only global grabs are the print and
# screen-capture paths.  A global grab from the Calculator would freeze the GUI
# gate's Pause/Stop panel -- a separate `wish` process -- on a run against the
# user's real screen, DISABLING THEIR EMERGENCY CONTROL.  `xvfb_arm.sh` forces
# `GUI_GATE=0` so the standard arms are unaffected; the real screen is not.
# ⚠ THE ABSENCE LEG ALONE WOULD BE VACUOUS -- no `::calc::` proc names `grab` at
# all today -- so the PRESENCE of a local `grab set` rides along, which is the
# leg that is red before the dialog exists.  A fence keyed to the absence of a
# wrong shape dies quietly when something else removes the shape.
set ad_global {} ; set ad_localgrab {} ; set ad_nproc 0
foreach p [info procs ::calc::*] {
    incr ad_nproc
    set b [pcall info body $p]
    if {[string match ERR:* $b]} continue
    if {[regexp {grab[ \t]+set[ \t]+-global} $b] || [regexp {grab[ \t]+-global} $b]} {
        lappend ad_global $p
    }
    if {[regexp {grab[ \t]+set[ \t]} $b]} { lappend ad_localgrab $p }
}
check "S28/D the dialog's grab is LOCAL and nothing in the `calc` namespace ever takes a GLOBAL one -- which would freeze the GUI gate's Pause/Stop panel, a separate `wish` process, on a run against the user's own screen.  The PRESENCE of a local `grab set` rides along, because an absence-only row is vacuous while no proc mentions `grab` at all" \
    [list [expr {$ad_nproc > 50 ? 1 : 0}] $ad_global \
          [expr {[llength $ad_localgrab] > 0 ? 1 : 0}]] \
    {1 {} 1}
}

# --- S28/E  R508: no window, no dialog, no noise -----------------------------
s28band S28/E {
# ⚠ CLICK_CONTRACT section 9(e): `full_audit.sh` reaches all three Calculator
# suites through its `test_*.tcl` glob and none is in `nogui_tests`, so a dialog
# that opens without a window guard costs `AUDIT_TIMEOUT` 300 s plus a crash row
# on EVERY full audit run.  This row is DECLARED PARTLY VACUOUS TODAY: with no
# route-T branch at all, `fn_click` already falls through to `calc::inert` ->
# `calc::status` -> `calc::has_win` and returns cleanly, so it passes on the red
# run.  It is a real fence for the implementation and is named as such.
set ad_nsbefore [llength [info vars ::calc::*]]
calc::close
update idletasks
set ad_closedbad {}
foreach nm [ad_verbs] {
    if {[catch {calc::fn_click $nm} r]} { lappend ad_closedbad $nm=RAISED:$r ; continue }
    if {$r ne {}} { lappend ad_closedbad $nm=SAID:$r }
    if {[winfo exists .calc.arg]} { lappend ad_closedbad $nm=OPENED-A-DIALOG }
}
check "S28/E R508 with no window a route-T click is a silent no-op that RETURNS -- it opens no dialog, enters no `tkwait` and raises nothing.  DECLARED PARTLY VACUOUS on the red run, where `fn_click` reaches `calc::has_win` through `calc::inert` anyway: it is a fence for the implementation, and `full_audit.sh` is the reader it protects, since it globs all three Calculator suites and none is in `nogui_tests`" \
    [list [llength [ad_verbs]] $ad_closedbad [expr {[winfo exists .calc.arg] ? 1 : 0}] \
          [grab current]] \
    {25 {} 0 {}}
}

# --- S28/Z  HYGIENE ----------------------------------------------------------
s28band S28/Z {
check "S28 reopen returns .calc" [calc::open] .calc
update idletasks
pcall .calc.buf delete 1.0 end
pcall .calc.buf edit reset
pcall calc::buf_sync
pcall calc::status {}
check "S28 HYGIENE this band leaves nothing behind: no dialog, no grab, no delayed build wrapper, no stub, and both of its timers disarmed" \
    [list [expr {[winfo exists .calc.arg] ? 1 : 0}] [grab current] \
          [llength [info commands ::calc::ad_real_build]] \
          [llength [info commands ::ad_keep_cs]] \
          $::AD_POLL_ID $::AD_DEADMAN \
          [expr {[llength [info vars ::calc::*]] >= $ad_nsbefore ? 1 : 0}]] \
    {0 {} 0 0 {} {} 1}
}


calc::close
catch {destroy .calccbprobe}

} bigerr]} {
    puts "UNEXPECTED ERROR: $bigerr"
    incr fail
}

## ⚠⚠ THE `OVERALL: ok` SENTINEL IS WHAT T1 CAN SCORE, AND WITHOUT IT THIS SUITE
## COULD NOT BE REGISTERED AT ALL (issue 1626). `banner_complete` in
## tests/banner_rule.tcl — the ONLY Tcl reader of the completion-banner rule, and
## the one tests/run_regression.tcl sources — is
## `^OVERALL: ok([ \t]+\([^)]*\))?[ \t]*$`, and that file's own header says it
## "implements no `RESULT: ALL PASS` spelling at all". So registered WITHOUT this
## line, this suite WOULD HAVE BEEN scored
## `HARNESS: … did not complete cleanly (exit=0, OVERALL_ok=0, died=0)`
## with every one of its own checks PASSING.
## ⚠ THAT IS A CONDITIONAL, AND AN EARLIER REVISION OF THIS COMMENT STATED IT IN
## THE INDICATIVE PAST ("was scored"), WHICH WAS FALSE. Before issue 1626 this
## suite was in NEITHER `hcases` NOR `dcases` -- `/usr/bin/grep -n 'calc'
## tests/run_regression.tcl` returned nothing -- so no T1 run ever scored it at
## all, and the figure above is DERIVED by running `regression_case_failed` over a
## captured log, not observed in a verdict. Issue 1615's `809c03d1` gate, by
## contrast, was a REAL red at `counted_failures=1`; the two are not the same kind
## of fact and the earlier wording equated them. The sibling suite
## test_calc_widgets.tcl worded it conditionally and correctly all along. (No count is
## quoted here on purpose: this suite's check total moves with the phase and with
## the arm — its `--nogui` arm runs none at all — and CLAUDE.md's rule is that
## either a row asserts a count, where it is re-measured every run, or the
## sentence drops it. The arm-by-arm figures as of issue 1626 are in
## doc/claude/calculator_batch/receipts/A-register-1626.md, which is dated.)
## `tests/headless/run_suites.sh` and `tests/headless/full_audit.sh` carry their
## own EREs which DO accept `RESULT: ALL PASS`, which is why every standalone and
## audit run of this suite had always looked fine: the two readers that could see
## it are the two that are not the gate.
##
## ⚠ ADDITIVE, AND `RESULT:` MUST BE THE LAST `RESULT:` LINE — WHICH IS NOT THE
## SAME CLAIM AS "AFTER THE BANNER", and an earlier revision of this comment got
## that wrong. `summarize_all` in run_regression.tcl publishes a case's LAST
## `^RESULT:` line into the verdict and run_suites.sh does `grep -E '^RESULT' |
## tail -1`. Both are order-INDEPENDENT: printing `RESULT:` *before* the banner
## was measured and all three readers stayed green, correctly, because
## `banner_complete` is `regexp -line` over the whole captured body. So
## reordering these two lines costs nothing and nothing in the tree catches it.
## What DOES cost something is a SECOND `RESULT:` line after this one: the
## published check count silently becomes whatever the last one says, with
## `counted_failures` and `skips` both still 0 and no reader reddening. The
## measurement was taken on this batch's sibling suite and is NOT repeated here:
## it is that suite's own moving check total, and quoting it would be the defect
## the parenthesis above refuses. Issue 1627's own file carries it, dated. That
## is issue **1627**,
## which is OPEN and unfenced, and the way it arrives is a suite with more than
## one exit path printing a verdict on more than one of them. This suite has two
## exit paths today (here and the no-DISPLAY gate near the top of the file) and
## the Calculator's later phases add more, so a new exit path must print its
## verdict instead of this one, never as well. The precedent for the ordering is
## `wvbs_finish` in tests/headless/wvbs_common.tcl, whose own comment says the
## same thing.
##
## ⚠ ONLY THIS PATH CLAIMS COMPLETION. The no-DISPLAY arm near the top of this
## file exits early printing `RESULT: ALL PASS (0 checks)` and deliberately gets
## NO banner: it ran nothing, and a path that announced completion when nothing
## ran would be a worse defect than the one 1626 names. The consequence is
## intended — an `hcases` entry for this suite would be scored a HARNESS failure,
## loudly, which is the correct answer for a case that measures nothing. It is a
## `dcases` entry and nothing else.
# =============================================================================
# BAND S29 -- THE FONT SIZE CONTROL, WHERE THE FONTS ARE REAL.
#
# The user asked for the control on 2026-10-06, after the same one landed in the
# Results Display Window.  Band CF of tests/headless/test_calc_measure.tcl owns
# every DECISION (the band, the admission test, the role assignment, the sash
# arithmetic) on the counted arm, where there is no `font` command at all.  What
# is left -- and it is the half that matters to the user -- can only be measured
# where fonts exist, which is here.
#
# WARN THIS BAND IS LAST IN THE FILE ON PURPOSE.  This suite has no `group` and
# no abandoned-band guard, so a raise anywhere reaches the file-level catch and
# deletes every row BELOW it from the verdict while reporting one failure.  At
# the foot of the file there is nothing below it to lose.  Every Tk call here
# goes through `pcall`, and nothing reaches `expr` without an integer test --
# an `ERR:` string in an `expr` is how a band takes out its own successors.
#
# WARN AND IT RESTORES THE SHIPPED STATE AT ITS END (row S29q).  Every row above
# this band measures a window at the stock font; a leaked size would redden S4
# or the sentence-fitting rows on the NEXT run instead of here, which is the
# shape that sends a reader to debug the wrong thing.
# =============================================================================
proc s29_int {v} { return [expr {[string is integer -strict $v] ? 1 : 0}] }
# every pane's -minsize, as a flat list, read through pcall so a missing pane
# cannot raise out of the band
proc s29_mins {} {
    set out {}
    foreach {pw pane dim floor} [pcall calc::pane_floors] {
        lappend out [pcall $pw panecget $pane -minsize]
    }
    return $out
}
# every sash coordinate of both panedwindows
proc s29_sashes {} {
    set out {}
    foreach ent [pcall calc::pw_list] {
        set pw [lindex $ent 0]
        set n [lindex $ent 2]
        for {set i 0} {$i < $n} {incr i} { lappend out [pcall $pw sash coord $i] }
    }
    return $out
}
# the WHOLE spelling of a stock font, not just its size
proc s29_spell {} {
    set out {}
    foreach {role pair} [pcall calc::font_roles] {
        lappend out [lindex $pair 1] [pcall font actual [lindex $pair 1]]
    }
    return $out
}

# ⚠ THE FILE CLOSES THE WINDOW AT THE END OF BAND S28, so this band opens it
# again before measuring anything.  Without this the snapshots below are all
# error sentinels, every comparison compares two failures, and the band passes
# while measuring nothing -- which is exactly what happened when it was first
# written, and is why the fixture row under S29i exists.
check "S29 fixture: the band reopened the window, because the band above this one closes it and a snapshot taken with no window is a list of error sentinels that compares equal to itself" \
    [pcall calc::open] .calc
pcall update idletasks

set s29_base [pcall calc::font_size]
set s29_geom [pcall wm geometry .calc]
set s29_min0 [pcall wm minsize .calc]
set s29_pmin0 [s29_mins]
set s29_sash0 [s29_sashes]
set s29_spell0 [s29_spell]
set s29_room0 [pcall calc::status_room]

# --- S29i: THE WHOLE DIFF IS A NO-OP AT THE SHIPPED FONT --------------------
# Written first, because it is the property that makes everything else safe at
# the font the gate itself runs on.
pcall calc::relayout
pcall update idletasks
check "S29i the geometry re-derivation is a NO-OP at the shipped font, byte for byte: geometry, published minimum, every pane minimum and every sash coordinate identical to a fresh open -- this is the property that makes the whole font control safe at the font this gate runs on, so it is the first row of the band" \
    [list [pcall wm geometry .calc] [pcall wm minsize .calc] [s29_mins] [s29_sashes]] \
    [list $s29_geom $s29_min0 $s29_pmin0 $s29_sash0]
check "S29i fixture: the snapshot it compares against is real rather than a list of error sentinels, so the row above cannot pass by comparing two failures" \
    [list [s29_int [lindex $s29_min0 0]] [s29_int [lindex $s29_min0 1]] \
          [llength $s29_pmin0] [llength $s29_sash0]] \
    {1 1 6 4}

# --- S29a: the four private fonts are real, distinct, and not stock ---------
set s29_names [pcall font names]
set s29_miss {} ; set s29_privs {}
foreach {role pair} [pcall calc::font_roles] {
    set p [lindex $pair 0]
    lappend s29_privs $p
    if {[lsearch -exact $s29_names $p] < 0} { lappend s29_miss $p }
}
check "S29a all four private fonts exist as real members of the font name list and are pairwise distinct, so each role can be moved without moving another -- derived over the role table rather than listed here" \
    [list $s29_miss [llength [lsort -unique $s29_privs]]] {{} 4}

# --- S29b: THE SHARED FONTS NEVER MOVE -------------------------------------
# The fence the whole design exists for.  Compared over the WHOLE font actual
# description -- family, size, weight, slant, underline, overstrike -- because a
# size-only comparison would miss a family or weight change.
set s29_outside .s29probe
catch {destroy $s29_outside}
pcall label $s29_outside -text {probe}
set s29_outf0 [pcall $s29_outside cget -font]
set s29_outh0 [pcall winfo reqheight $s29_outside]
set s29_fn0 [lsort [pcall font names]]
pcall calc::font_step 1
pcall update idletasks
check "S29b NOT ONE SHARED Tk FONT MOVED across a real font step, compared over the whole font description rather than its size alone, so a family or weight change could not slip past -- this is the fence the entire private-font design exists for and the one a single-line implementation would fail" \
    [s29_spell] $s29_spell0
check "S29b and the collateral proof a window-local control has to earn: a label created OUTSIDE this window keeps its own font and its own requested height across the step, which is what separates a private font from a global one" \
    [list [pcall $s29_outside cget -font] [pcall winfo reqheight $s29_outside]] \
    [list $s29_outf0 $s29_outh0]
# ⚠ ASKED AS A DELTA, NOT AS AN ABSOLUTE.  Other bands in this file build other
# windows, so an Ase* font may already exist in the process by the time this one
# runs -- measured, it does.  The claim this band can honestly make is that the
# STEP created no font at all, which is also the stronger one.
check "S29b and the step itself created no new named font whatsoever, asked as a delta over the name list rather than as an absolute absence -- other bands in this file build other windows, so an ASE font may already exist in the process, and what this band can honestly claim is that stepping the size added nothing" \
    [expr {[lsort [pcall font names]] eq $s29_fn0 ? 1 : 0}] 1

# --- S29c: A -font CENSUS OF THE WHOLE WINDOW ------------------------------
# The tree has no such census today: test_calc_widgets' option walk filters on
# colour options, so -font is excluded from it.
# ⚠ IT MUST REFUSE TO WALK AN ERROR STRING.  `pcall` answers `ERR:<message>` on
# failure, and a `foreach` over that iterates the WORDS of the message and
# recurses on each -- which does not terminate.  Measured: the first version of
# this proc died with `too many nested evaluations (infinite loop?)` and took
# the rest of the file with it.
proc s29_census {w acc} {
    upvar 1 $acc a
    if {[pcall winfo exists $w] ne {1}} { return }
    set f [pcall $w cget -font]
    if {![string match {ERR:*} $f] && $f ne {}} {
        dict incr a TOTAL
        if {[string match {Tk*Font} $f]} { dict lappend a OFFENDERS $w=$f }
    }
    set kids [pcall winfo children $w]
    if {[string match {ERR:*} $kids]} { return }
    foreach c $kids { s29_census $c a }
}
set s29_acc [dict create TOTAL 0 OFFENDERS {}]
s29_census .calc s29_acc
check "S29c a census of EVERY widget in the window that carries a font option finds not one still resolving to a shared Tk font, with the population size riding so an empty offender list cannot come from an empty walk -- the tree has no such census today, because the existing option walk filters on colour options and excludes the font one" \
    [list [expr {[dict get $s29_acc TOTAL] > 40}] [dict get $s29_acc OFFENDERS]] {1 {}}

# --- S29g: THE SWEEP. The row the feature lives or dies on -----------------
# Over EVERY size in the band, derived from the accessor and never listed.
foreach {s29_lo s29_hi} [pcall calc::font_limits] break
set s29_clip {} ; set s29_nsizes 0 ; set s29_grew 0
set s29_minw0 [lindex $s29_min0 0]
for {set s $s29_lo} {$s <= $s29_hi} {incr s} {
    if {[pcall calc::set_font_size $s] ne {1}} { lappend s29_clip "size$s=REFUSED" ; continue }
    incr s29_nsizes
    pcall update idletasks
    # no control narrower or shorter than it asked to be
    foreach w {.calc.pad .calc.sel .calc.btb .calc.mode .calc.res .calc.btb.fsz} {
        if {[pcall winfo exists $w] ne {1}} continue
        set rw [pcall winfo reqwidth $w] ; set gw [pcall winfo width $w]
        if {[s29_int $rw] && [s29_int $gw] && $gw < $rw} { lappend s29_clip "$s:$w w$gw<$rw" }
    }
    # no pane squeezed below what its contents need
    foreach {pw pane dim floor} [pcall calc::pane_floors] {
        if {[pcall winfo exists $pane] ne {1}} continue
        set ax [expr {$dim eq {reqheight} ? {h} : {w}}]
        set need [pcall calc::pane_need $pane $ax]
        set got [expr {$ax eq {h} ? [pcall winfo height $pane] : [pcall winfo width $pane]}]
        if {[s29_int $need] && [s29_int $got] && $got < $need} { lappend s29_clip "$s:$pane $got<$need" }
    }
    # the published minimum must cover what the contents need
    set mn [pcall wm minsize .calc]
    set nd [pcall calc::win_need]
    if {[s29_int [lindex $mn 1]] && [s29_int [lindex $nd 1]] && [lindex $mn 1] < [lindex $nd 1]} {
        lappend s29_clip "$s:minsize [lindex $mn 1]<[lindex $nd 1]"
    }
    if {[s29_int [lindex $mn 1]] && [lindex $mn 1] > [lindex $s29_min0 1]} { set s29_grew 1 }
}
check "S29g ACROSS EVERY SIZE IN THE BAND, derived from the accessor and never listed here, no control is narrower than it asked to be, no pane is squeezed below what its contents need, and the published minimum always covers the pane tree -- this is the row the control lives or dies on, and if a size ever fails it the band narrows until it passes rather than this row being weakened" \
    [list $s29_nsizes $s29_clip] [list [expr {$s29_hi - $s29_lo + 1}] {}]
check "S29h and the sweep is NOT VACUOUS: at the top of the band the published minimum really grew beyond the shipped one, so the row above swept a window that changed rather than one that ignored every step" \
    $s29_grew 1

# --- S29j: NO DRIFT, BOTH DIRECTIONS --------------------------------------
# One step at a time must land where one jump lands, and a round trip must
# return exactly -- the two shapes a readback-derived placement gets wrong.
pcall calc::set_font_size $s29_base
pcall update idletasks
for {set s [expr {$s29_base + 1}]} {$s <= $s29_hi} {incr s} { pcall calc::set_font_size $s }
pcall update idletasks
set s29_stepwise [list [pcall wm geometry .calc] [pcall wm minsize .calc] [s29_mins] [s29_sashes]]
pcall calc::set_font_size $s29_base
pcall update idletasks
pcall calc::set_font_size $s29_hi
pcall update idletasks
check "S29j stepping one unit at a time from the shipped size to the top of the band lands on byte-identical sashes, pane minimums and geometry to a single jump to the same size -- the drift shape a placement derived from a readback has, and the shape a sash moved by a relative drag instead of an absolute place would fail" \
    [list [pcall wm geometry .calc] [pcall wm minsize .calc] [s29_mins] [s29_sashes]] \
    $s29_stepwise
pcall calc::set_font_size $s29_base
pcall update idletasks
# ⚠ THE CLAIM IS ABOUT THE MINIMUMS, NOT ABOUT THE WINDOW'S OWN SIZE, and the
# difference is deliberate.  Stepping down lowers every minimum so the user CAN
# shrink the window again, but it does not shrink the window for them: a control
# that resized a window the user is looking at, in a direction they did not ask
# for, is worse than leaving the extra room.  So the sash coordinates stay where
# the larger font put them -- they are proportional to a window that is still
# large -- and what must come back exactly is every constraint.
check "S29j and a round trip to the top of the band and back lowers every minimum to exactly where it started, all six pane minimums and the published minimum -- this is the row that fences the one-way ratchet, where a minimum raised at a larger font stays raised and leaves the window holding a floor from a size the user has left, unable to shrink and unable to forget" \
    [list [pcall wm minsize .calc] [s29_mins]] \
    [list $s29_min0 $s29_pmin0]
check "S29j and the window itself is NOT shrunk back, which is the deliberate other half: lowering the minimum lets the user shrink it, while shrinking it for them would resize a window they are looking at in a direction they never asked for" \
    [expr {[lindex [pcall wm minsize .calc] 1] <= [lindex $s29_min0 1] ? 1 : 0}] 1

# --- S29k: THE TWO CLICK ARMS, pressed rather than read ------------------
# CLAUDE.md records two fences found reading weaker than they looked because
# they asserted a handler STRING instead of pressing the control.
pcall calc::set_font_size 12
set s29_m0 [pcall calc::font_size]
# ⚠⚠ THE WHOLE GESTURE, OR IT DOES NOT FIRE.  Measured, in three steps: a Tk
# button runs its command on RELEASE and not on press, so <Button-1> alone left
# the model at 12; and press-plus-release STILL left it at 12 without a
# preceding <Enter> and explicit coordinates, because the Button class bindings
# track which window the pointer entered and refuse a release that did not
# begin on the widget.  So this is Enter, press, release -- the real gesture --
# and a <Leave> afterwards, which also cancels the tooltip timer the Enter
# armed so the band leaves nothing pending behind it.
pcall event generate .calc.btb.fsz <Enter> -x 5 -y 5
pcall event generate .calc.btb.fsz <Button-1> -x 5 -y 5
pcall event generate .calc.btb.fsz <ButtonRelease-1> -x 5 -y 5
pcall update
set s29_m1 [pcall calc::font_size]
pcall event generate .calc.btb.fsz <Control-Button-1> -x 5 -y 5
pcall update
set s29_m2 [pcall calc::font_size]
pcall event generate .calc.btb.fsz <Leave>
pcall update
check "S29k the two gestures are PRESSED rather than read off a command string: a plain click raises the model by exactly one and a Control click lowers it by exactly one, so exactly one arm fires per gesture and the Control arm is not also running the plain one" \
    [list $s29_m0 $s29_m1 $s29_m2] {12 13 12}

# --- S29l: the limits speak, and an accepted step speaks too ------------
pcall calc::set_font_size $s29_lo
pcall calc::status {}
set s29_r1 [pcall calc::font_step -1]
set s29_s1 [pcall nsval ::calc::statusmsg]
pcall calc::set_font_size $s29_hi
pcall calc::status {}
set s29_r2 [pcall calc::font_step 1]
set s29_s2 [pcall nsval ::calc::statusmsg]
check "S29l a step past either end is refused and SAYS SO, with both sentences built from the band accessor rather than from a literal, so moving the band moves the words with it" \
    [list $s29_r1 $s29_s1 $s29_r2 $s29_s2] \
    [list 0 "Font size: already the smallest ($s29_lo)." 0 "Font size: already the largest ($s29_hi)."]
pcall calc::set_font_size 12
pcall calc::status {}
pcall calc::font_step 1
check "S29l and an ACCEPTED step speaks as well, because nothing else in this window reports the current size and the one user who cannot read the glyphs is the one this control is for -- silence here would be the bug the window-wide rule names" \
    [pcall nsval ::calc::statusmsg] {Font size: 13.}

# --- S29m: the tooltip is the tree's own, armed once -------------------
set s29_ent [pcall bind .calc.btb.fsz <Enter>]
check "S29m the hover tooltip is the tree's own shared mechanism rather than a second one invented here, asserted by the binding naming the shared painter, and the button really carries an Enter binding to arm it" \
    [list [expr {$s29_ent ne {}}] [string match {*balloon*} $s29_ent]] {1 1}

# --- S29o: the function browser follows, scrollregion and items together --
set s29_fnf [pcall calc::fn_font]
check "S29o the browser font accessor answers a font NAME and not a whole font description, which is the shape a caller passing it to a canvas item needs -- a twelve element description would be accepted by the canvas and silently ignored" \
    [list [llength $s29_fnf] [expr {$s29_fnf ne {}}]] {1 1}

# --- S29q: THE BAND RESTORES THE SHIPPED STATE ------------------------
# Last row.  Non-restoration is itself a failure: a leaked size reddens a row in
# another band on the next run instead of here.
pcall calc::set_font_size $s29_base
# ⚠ THE GEOMETRY GOES BACK EXPLICITLY.  Lowering the font lowers the minimums
# but deliberately does not shrink the window (see S29j), and `calc::status_room`
# is measured in PIXELS off the live status entry -- so a band that left the
# window wide would hand the next band a room of 1089 px where the rest of the
# file measures 609, and the failure would surface there instead of here.
pcall wm geometry .calc $s29_geom
pcall update idletasks
catch {destroy $s29_outside}
check "S29q the band restored every piece of shipped state it moved -- the model, all six pane minimums, the published minimum, the status room and all four shared font spellings -- because a size leaked out of this band reddens a row in another band on the next run instead of reddening here, which sends a reader to debug the wrong subject" \
    [list [pcall calc::font_size] [s29_mins] [pcall wm minsize .calc] \
          [pcall calc::status_room] [s29_spell]] \
    [list $s29_base $s29_pmin0 $s29_min0 $s29_room0 $s29_spell0]
# ...and the window goes back to the state the band found it in: closed.
pcall calc::close

# ===========================================================================
# S30 — THE ARGUMENT DIALOG SAYS WHY IT REFUSED, IN THE DIALOG
# ===========================================================================
# ⚠⚠ THE USER'S OWN REPORT, 2026-10-07: *"When I enter values and press OK,
# nothing happens."*  They were right, and the cause was not the verb.
# `calc::arg_dialog_done`'s refusal arm wrote to `.calc.status.msg` -- a widget on
# `.calc` -- while `.calc.arg` holds a LOCAL `grab set` and `focus -force`, so the
# refusal was delivered behind a modal the user could not see past.  All thirteen
# verbs that open a dialog, not just the one they were using.
#
# ⚠ THE PURE HALF IS FENCED ON THE COUNTED ARM by band AD of
# tests/headless/test_calc_measure.tcl -- the validator, the composer, the
# optional-field fill and four built sabotages.  THIS band is the half only a
# display can see: that the sentence actually RENDERS in the dialog, and that the
# dialog STAYS UP so the user can fix the field.
#
# ⚠ A BAND AT THE FOOT OF A FILE MUST OPEN WHAT THE BAND ABOVE CLOSED.  S29 ends
# with `calc::close`, so every snapshot here would otherwise be an `ERR:` sentinel
# comparing equal to itself -- a row passing VACUOUSLY, which is this file's own
# recorded trap.  The fixture row below is what catches it.
#
# ⚠ THE DIALOG IS BUILT DIRECTLY, not through `calc::fn_measure`: the builder owns
# no grab and no `vwait` (that is `calc::arg_dialog`'s), so the whole gesture runs
# synchronously and needs neither a loaded result nor the `ad_arm` poll harness.
# ⚠ `if {[catch {...}]}` AND NOT `group`: THIS FILE HAS NO `group` PROC AT ALL.
# The first version of this band used one -- the idiom every other calculator
# suite has -- and `invalid command name "group"` raised at FILE SCOPE, outside
# the big catch that closes above band S29, killing the process before the
# epilogue.  The verdict then read `NORESULT ... exit 0 -- binary never reported`,
# which looks like a broken harness and not like a test defect.
if {[catch {
    check "S30 fixture: the window was REOPENED, so this band is not comparing two error sentinels -- band S29 above ends with `calc::close`" \
        [list [pcall calc::open] [pcall calc::has_win .calc.buf]] {.calc 1}
    update idletasks
    set w [pcall calc::arg_dialog_build settlingTime]
    check "S30 fixture: the real dialog was built and carries its own message slot, which is the widget that did not exist before this fix" \
        [list $w [expr {[winfo exists .calc.arg] ? 1 : 0}] \
              [expr {[winfo exists .calc.arg.msg] ? 1 : 0}] \
              [pcall .calc.arg.msg cget -text]] \
        {.calc.arg 1 1 {}}
    # ⚠ THE REQUIRED FIELDS AND THEIR LABELS ARE DERIVED FROM THE SPEC, not named
    # here.  The first version of this band hard-coded `Final value`, `Tolerance`
    # and `Start time`, and when the verb's own form changed -- `Final (value or
    # time)`, `Tolerance %`, plus a new required `Initial` -- two legs reddened for
    # a label edit rather than for a behaviour change.  A row about "every required
    # field is named" should get its field list from the same place the dialog does.
    set s30req {}
    foreach row [pcall calc::fn_argspec settlingTime] {
        if {[lindex $row 3] eq {1}} { lappend s30req [lindex $row 1] }
        if {[lindex $row 3] eq {1}} { set ::calc::argval([lindex $row 0]) {} }
    }
    pcall .calc.arg.btns.ok invoke
    update idletasks
    set msg [pcall .calc.arg.msg cget -text]
    set s30miss {}
    foreach lbl $s30req { if {[string first $lbl $msg] < 0} { lappend s30miss $lbl } }
    check "S30 pressing OK with EVERY required field blank SAYS SO IN THE DIALOG, naming all of them at once -- and the dialog STAYS UP, which is the whole point: a refusal the user cannot see and a refusal that closes the form are both the same thing from their chair, namely nothing happening" \
        [list [expr {[winfo exists .calc.arg] ? 1 : 0}] $s30miss \
              [expr {[llength $s30req] >= 3 ? {atleast3} : "only:[llength $s30req]"}] \
              [expr {$msg eq [pcall calc::arg_say [pcall calc::arg_trouble [pcall calc::fn_argspec settlingTime]]] ? {same} : {DIFFERENT}}]] \
        {1 {} atleast3 same}
    check "S30 ...and it is ALSO on the status line, which is the durable record `calc::status_history` keeps once the dialog is gone -- the dialog's slot is where it is read, the history is where it survives" \
        [expr {[lindex [pcall calc::status_history] 0] eq $msg ? {recorded} : [lindex [pcall calc::status_history] 0]}] recorded
    # ...now fill them and watch the slot clear rather than keep a stale refusal
    # ...now fill EVERY required field, again derived, and watch the form close
    foreach row [pcall calc::fn_argspec settlingTime] {
        if {[lindex $row 3] ne {1}} continue
        set ::calc::argval([lindex $row 0]) \
            [expr {[lindex $row 2] eq {int} ? 0 : 1}]
    }
    set ::calc::argval(initial) 0
    pcall .calc.arg.btns.ok invoke
    update idletasks
    check "S30 a GOOD OK clears the refusal and closes the form, so a stale sentence cannot greet the next field the user fixes -- and the answer carries one entry per spec row, which is what `calc::arg_values` needs to reach every formal" \
        [list [expr {[winfo exists .calc.arg] ? 1 : 0}] [nsval ::calc::argmsg] \
              [expr {[llength [nsval ::calc::arg_result]] \
                     == 2 * [llength [pcall calc::fn_argspec settlingTime]] ? {paired} \
                     : [llength [nsval ::calc::arg_result]]}]] {0 {} paired}
    # ⚠ AND A REOPENED DIALOG OPENS CLEAN, which is why `calc::arg_dialog_build`
    # clears the variable rather than leaving the last refusal in it.
    set ::calc::argmsg {a stale refusal from last time}
    pcall calc::arg_dialog_build settlingTime
    check "S30 a REOPENED dialog opens with an empty message slot rather than last time's refusal" \
        [list [pcall .calc.arg.msg cget -text] [nsval ::calc::argmsg]] {{} {}}
    pcall calc::arg_dialog_done .calc.arg cancel
    check "S30 Cancel still leaves no dialog and no result, unchanged by any of this" \
        [list [expr {[winfo exists .calc.arg] ? 1 : 0}] [nsval ::calc::arg_result]] {0 {}}
    pcall calc::close
} s30err]} {
    puts "FAIL: band S30 ABORTED -> $s30err : FAIL"
    puts $::errorInfo
    incr fail
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
