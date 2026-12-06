# ASE-L de-clutter proof (P4 of doc/claude/specs/ase_l.md) — the batch
# acceptance gate. Drives the COMMITTED cell
# sky130A/xschem_libs/sky130_tests/test_nfet_final (schematic = circuit ONLY:
# M1 + symbolic Vds/Vgs sources + gnd + net labels; no corner, no
# simulator_commands, no .control) plus its committed ngspice_state1 state
# view end-to-end through the PUBLIC ase:: API only:
#   state_load -> cell_views -> netlist -> render_deck hook -> run -> wait ->
#   last_result, expecting Id ~ 409.68 uA (|Id*1e6 - 409.68| < 1.0).
# Checks:
#   F1/F2  committed state file loads; version/simulator/design as committed
#   F3     round-trip byte-stability (committed file is state_save-canonical)
#   F4     ngspice_state1 + schematic enumerated by cell_views
#   F5     de-clutter at source (the committed .sch carries no sim clutter)
#   F6     ase::netlist artifact + symbolic V1/V2 lines
#   F7     THE DE-CLUTTER PROOF: netlist artifact BEFORE any deck append has
#          no .control, no .lib, and ends at .end
#   F8     deck render expands $::SKYWATER_MODELS -> absolute model path, and
#          carries .param/.options/.save/.control op
#   F9/F10 real ngspice run (guarded on auto_execok): exit 0, log data rows,
#          Id within 1 uA of 409.68 uA  <- the acceptance gate
#   F10a   the sky130 op_annot descriptor is registered (non-vacuity guard for
#          everything below)
#   F11-F17 THE S4 ACCEPTANCE, END TO END: ase::netlist with save_op_params 1
#          primes the op-cards cache; render_deck carries op_annot::save_cards
#          into the deck VERBATIM; a real ngspice run writes a raw whose device
#          -parameter vectors are EXACTLY op_annot::vector of the emitted cards;
#          the node voltages SURVIVE in the same raw (invariant I2); and
#          op_annot::text M1 renders six REAL NUMBERS, none of them 0/nan/inf
#   F18/F19 the before-state control (gate off: zero cards, the raw's only
#          device vector is savecurrents' card-less id, gm/gds/vgs/vth/vds all
#          blank) and the discoverability nudge that fires while the gate is off
#   F20    invariant I4: the design buffer stays unmodified and the committed
#          .sch is byte-unchanged across the whole section
#
# The model path is resolved exactly like sky130A/cadence_style_rc does:
# the test sets ::SKYWATER_MODELS to <repo>/sky130A/models/libs.tech/combined
# and the STATE FILE stores the portable $::SKYWATER_MODELS/... form.
# Libraries come from a scratch library.defs pointing at the REAL committed
# trees (never the pre-batch-dirty workarea library.defs). The only state
# mutation is the rundir override into the scratch dir (hermetic run
# location through the public schema — no sim content is added anywhere).
#
# RUNS IN BOTH ARMS, with the SAME checks and the same verdict (issue 0698 --
# this suite used to pass headless and abort under X, and that asymmetry was
# carried in briefs as folklore instead of being fixed). Run from the repo ROOT:
#   headless:  ./src/xschem --nogui --pipe -q --nolog --script tests/headless/test_ase_final.tcl
#   display:   tests/headless/run_suites.sh test_ase_final
# Under X the design window is bound explicitly before the first ase::netlist
# (ase_design_window.tcl); headless, ase::netlist self-loads and that arm of the
# guard stays the thing under test. Nothing else differs between the two.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc check_true {name cond} { check $name [expr {$cond ? 1 : 0}] 1 }

# --- locations (cwd-independent) --------------------------------------------
set here    [file normalize [file dirname [info script]]]      ;# tests/headless
set repo    [file normalize [file join $here .. ..]]           ;# repo root
source [file join $here scratch.tcl]
source [file join $here ase_design_window.tcl]  ;# ase_bind_design_window (issue 0698)
set scratch [test_scratch ase_final]

## ISOLATION FROM WHOEVER'S ~/.xschem/ase_simulators IS LIVE (issue 1377).
test_sim_registry_isolate     ;# issue 1377: the registry below is OURS, not ~/.xschem's
## F18/F14/F15 pin FOLDED vector names; a registered `-casemode preserve` build
## makes the raw carry `i(@M.XM1...)` and reds all three. Before the fix this
## suite read 3 FAILED under the developer's HOME and ALL PASS under a HOME with
## no registry -- and ABORTED after 25 checks under a registry naming a program
## that is not there.
check "ISO1377 the suite runs against an empty simulator registry, not the one in ~/.xschem" \
  [test_sim_registry_state] {0 {} {} path}

set cellroot  [file join $repo sky130A xschem_libs sky130_tests test_nfet_final]
set statefile [file join $cellroot ngspice_state1 test_nfet_final.state]
set schfile   [file join $cellroot schematic test_nfet_final.sch]
set modelsdir [file join $repo sky130A models libs.tech combined]

# model resolution exactly as sky130A/cadence_style_rc sets it (decision D2)
set ::SKYWATER_MODELS $modelsdir

# --- scratch registry pointing at the REAL committed trees (decision D3) -----
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE sky130_tests [file join $repo sky130A xschem_libs sky130_tests]"
puts $f "DEFINE sky130_fd_pr [file join $repo sky130A xschem_libs sky130_fd_pr]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

if {[catch {

# --- F1/F2: the committed state file loads as committed ----------------------
set st [ase::state_load $statefile]
check "F1 state version is 1" [dict get $st version] 1
check "F1 state simulator is ngspice" [dict get $st simulator] ngspice
check "F2 state design is the schematic view" [dict get $st design] \
  {lib sky130_tests cell test_nfet_final view schematic}

# --- F3: committed file is state_save-canonical (round-trip byte-identity) ---
ase::state_save [file join $scratch roundtrip.state] $st
set f [open $statefile rb];                       set a [read $f]; close $f
set f [open [file join $scratch roundtrip.state] rb]; set b [read $f]; close $f
check_true "F3 committed state file round-trips byte-identical" [expr {$a eq $b}]

# --- F4: the view is a first-class citizen of cell_views ---------------------
set views [xschem cell_views sky130_tests test_nfet_final]
check_true "F4 cell_views lists ngspice_state1" \
  [expr {[lsearch -exact $views ngspice_state1] >= 0}]
check_true "F4 cell_views lists schematic" \
  [expr {[lsearch -exact $views schematic] >= 0}]

# --- F5: de-clutter at source (committed schematic bytes) --------------------
set f [open $schfile r]; set schtext [read $f]; close $f
check_true "F5 .sch has no simulator_commands" \
  [expr {![string match {*simulator_commands*} $schtext]}]
check_true "F5 .sch has no corner" [expr {![string match {*corner*} $schtext]}]
check_true "F5 .sch has no .control" [expr {![string match {*.control*} $schtext]}]

# --- F6: netlist through the public API (hermetic rundir, decision D7) -------
set rundir [file normalize [file join $scratch run]]
dict set st rundir $rundir
# --- 0698: the design window must be BOUND before the first ase::netlist -----
# ase::netlist (src/ase.tcl:866-874) self-loads the design ONLY when no display
# exists; under X it refuses with "design ... is not the current schematic" and
# this suite fell into its UNEXPECTED ERROR catch-all with most of its checks
# never reached. The guard is CORRECT -- it must never clobber an open GUI
# window -- so the wrong side is the suite, which never opens the design window
# the guard's GUI arm documents (Session > Design Window).
#
# THE BIND BELONGS ABOVE THIS ROW; this row is its postcondition. It must also
# stay AFTER the scratch library.defs block: bound earlier, the symbol resolves
# against the ambient registry and the XM1 row below fails instead -- a failure
# that looks nothing like this one.
#
# The path is resolved through `xschem cellview_path`, the SAME accessor
# ase::netlist compares against, so the row and the guard cannot disagree about
# which file "the design" is. Headless the expectation is vacuously true, and
# deliberately so: there the guard's own self-load arm is what must stay
# exercised, and an unconditional bind would silently stop exercising it.
ase_bind_design_window $st
set _d698 [dict get $st design]
set _v698 schematic
if {[dict exists $_d698 view] && [dict get $_d698 view] ne {}} { set _v698 [dict get $_d698 view] }
set _p698 [file normalize [xschem cellview_path \
             [dict get $_d698 lib]/[dict get $_d698 cell] $_v698]]
set _c698 [file normalize [xschem get schname]]
if {![info exists ::has_x] || $_c698 eq $_p698} {
  set _b698 bound
} else {
  set _b698 "UNBOUND (current=[file tail $_c698])"
}
check "F6 design window bound before the first netlist (0698)" $_b698 bound

set nl [ase::netlist $st]
check "F6 netlist path" $nl [file join $rundir test_nfet_final.spice]
check_true "F6 netlist file exists" [file isfile $nl]
set f [open $nl r]; set nltext [read $f]; close $f
check_true "F6 netlist contains XM1" [string match {*XM1*} $nltext]
check_true "F6 symbolic V1 D GND Vds line" \
  [regexp -line {^V1\s+D\s+GND\s+Vds\s*$} $nltext]
check_true "F6 symbolic V2 G GND Vgs line" \
  [regexp -line {^V2\s+G\s+GND\s+Vgs\s*$} $nltext]

# --- F7: THE DE-CLUTTER PROOF (netlist artifact BEFORE any deck append) ------
check_true "F7 netlist has no .control line" \
  [expr {![regexp -line {^\.control} $nltext]}]
check_true "F7 netlist has no .lib line" [expr {![regexp -line {^\.lib } $nltext]}]
check "F7 last non-blank netlist line is .end" \
  [string trim [lindex [split [string trimright $nltext "\n"] "\n"] end]] {.end}

# --- F8: deck render (public hook) expands the model path + carries the state
set render [ase::backend_hook ngspice render_deck]
set deck [$render $st $nltext]
check_true "F8 deck .lib has the EXPANDED absolute model path + tt" \
  [string match "*.lib [file join $modelsdir sky130.lib.spice] tt*" $deck]
check_true "F8 deck has no raw \$::SKYWATER_MODELS" \
  [expr {![string match {*$::SKYWATER_MODELS*} $deck]}]
check_true "F8 deck .param Vgs=1.8" [regexp -line {^\.param Vgs=1\.8$} $deck]
check_true "F8 deck .param Vds=1.0" [regexp -line {^\.param Vds=1\.0$} $deck]
check_true "F8 deck .options savecurrents" \
  [regexp -line {^\.options savecurrents$} $deck]
check_true "F8 deck .save -i(v1)" [string match {*.save -i(v1)*} $deck]
set cidx [string first "\n.control\n" $deck]
set oidx [string first "\nop\n" $deck]
set eidx [string first "\n.endc\n" $deck]
check_true "F8 op line inside the .control block" \
  [expr {$cidx >= 0 && $oidx > $cidx && $eidx > $oidx}]

# --- F9/F10: real ngspice run — THE ACCEPTANCE GATE (guarded) ----------------
if {[auto_execok ngspice] eq {}} {
  puts "SKIPPED: F9/F10 run leg (ngspice not found)"
} else {
  set id [ase::run $st]
  set ec [ase::wait $id]
  check "F9 ngspice exit code 0" $ec 0
  check_true "F9 ase deck file written" \
    [file isfile [file join $rundir test_nfet_final_ase.spice]]
  set logf [file join $rundir test_nfet_final_ase.log]
  set logtext {}
  if {[file isfile $logf]} { set f [open $logf r]; set logtext [read $f]; close $f }
  check_true "F9 log file written with data rows" \
    [expr {[file isfile $logf] && [string match {*No. of Data Rows*} $logtext]}]
  set res [ase::last_result]
  set idok 0
  if {[dict exists $res id]} {
    set v [dict get $res id]
    if {abs($v * 1e6 - 409.68) < 1.0} { set idok 1 }
  }
  check_true "F10 Id within 1 uA of 409.68 uA (expect 4.096837e-04)" $idok
  if {!$idok} { puts "  F10 last_result: $res" }
}

# ============================================================================
# F10a-F20: the OP save cards, END TO END, on a real ngspice run (plan step S4)
# ============================================================================
# doc/claude/specs/op_annotation.md S4 / issue 0617 -- the user's exact
# sequence: enable ONLY the OP analysis, Netlist-and-Run, press 6. Before S4 the
# rendered deck asked for nothing, so the raw held no device parameters and
# every `params` row rendered blank.
#
# ⚠ A ROW THAT ONLY ASSERTS `.save` LINES APPEAR IN A FILE IS NOT ENOUGH.
# Spec landmine 2/9: a card naming a device that does not exist fails SILENTLY
# -- under this deck's `.control … write … .endc` idiom, ngspice exits 0, writes
# the raw, prints nothing, and leaves a `dims=0` column of 0.0 under exactly the
# requested name. So these rows go all the way: run the real simulator, read the
# raw header back, and require op_annot::text to render REAL NUMBERS.
#
# ⚠ AND `.options savecurrents` IS A TRAP FOR THE NON-VACUITY CONTROL. This
# fixture's committed state carries it, and MEASURED on this tree it puts
# `i(@m.xm1.msky130_fd_pr__nfet_01v8[id])` in the raw with NO card present. So
# "device-parameter vectors > 0" passes card-less, and `op_annot::text M1`
# already renders `id` today. F18 pins that exact before-state, and F16/F17
# therefore assert on the FIVE rows savecurrents cannot supply -- gm gds vgs
# vth vds -- which are the rows the user reported blank.
#
# Descriptors are PDK data: sourcing sky130A/sky130_procs.tcl is what registers
# the nmos/pmos descriptors (guarded on op_annot::register at :317). Without it
# op_annot::save_cards returns {} at rc=0 with counts {0 0 0} and every row here
# would pass vacuously -- F10a is that non-vacuity guard.
source [file join $repo sky130A sky130_procs.tcl]
check_true "F10a sky130 nmos descriptor registered (non-vacuity guard)" \
  [expr {[op_annot::descriptor nmos] ne {}}]

# I4 witness: nothing in this section may write the schematic.
set f [open $schfile rb]; set f20_sch_before [read $f]; close $f
set f20_bak [file join $cellroot schematic test_nfet_final~.sch]
set f20_bak_before [file exists $f20_bak]

# the raw header's Variables: block, as a list of vector names
proc f_rawnames {raw} {
  if {![file exists $raw]} { return {} }
  set fh [open $raw rb]; set h [read $fh 4000000]; close $fh
  set cut [string first "Binary:" $h]
  if {$cut < 0} { set cut [string length $h] }
  set names {}; set invars 0
  foreach l [split [string range $h 0 $cut] "\n"] {
    if {[string match {Variables:*} $l]} { set invars 1; continue }
    if {[string match {Binary:*} $l]} { break }
    if {$invars && [regexp {^\s*\d+\s+(\S+)} $l -> nm]} { lappend names $nm }
  }
  return $names
}
# a DEVICE-PARAMETER vector is `…@…[…]…`; test that FIRST, because the voltage
# kind is `v(@m.…[vth])` and would otherwise be counted as a node voltage
proc f_devvecs {names} {
  set d {}
  foreach n $names {
    if {[string first {@} $n] >= 0 && [string first {[} $n] >= 0} { lappend d $n }
  }
  return [lsort $d]
}
## 0964: EVERY PLOT IN A MULTI-PLOT RESULTS FILE, EACH WITH ITS OWN VECTORS.
## f_rawnames above stops at the FIRST `Binary:` and therefore sees the FIRST
## plot only. That was harmless while the operating point was always written
## first; since issue 0964 made it run LAST on an op+tran bench it is not, and a
## row built on it would report the transient's vectors under the operating
## point's name. Walks each header, then steps over exactly that plot's block of
## numbers -- binary payload counted from No. Points x No. Variables x 8 (16 for
## complex), because a plot header can otherwise be spelled inside the numbers.
proc f_rawplots {raw} {
  if {[catch {open $raw rb} fh]} { return {} }
  fconfigure $fh -translation binary
  set data [read $fh] ; close $fh
  set out {} ; set pos 0 ; set len [string length $data]
  while {$pos < $len} {
    set name {} ; set np 0 ; set nv 0 ; set vars {} ; set invars 0
    set cplx 0 ; set mode none ; set binstart -1
    while {$pos < $len} {
      set nl [string first "\n" $data $pos]
      if {$nl < 0} { set nl $len }
      set line [string range $data $pos [expr {$nl - 1}]]
      set nxt [expr {$nl + 1}]
      if {[string match {Plotname:*} $line]} {
        set pos $nxt ; set name [string trim [string range $line 9 end]] ; continue
      }
      if {[string match {Flags:*} $line]} {
        set pos $nxt
        if {[string first complex $line] >= 0} { set cplx 1 }
        continue
      }
      if {[string match {No. Variables:*} $line]} {
        set pos $nxt ; set nv [string trim [string range $line 14 end]] ; continue
      }
      if {[string match {No. Points:*} $line]} {
        set pos $nxt ; set np [string trim [string range $line 11 end]] ; continue
      }
      if {[string match {Variables:*} $line]} { set pos $nxt ; set invars 1 ; continue }
      if {[string match {Binary:*} $line]} { set pos $nxt ; set mode bin ; set binstart $pos ; break }
      if {[string match {Values:*} $line]} { set pos $nxt ; set mode txt ; break }
      set pos $nxt
      if {$invars && [regexp {^\s*\d+\s+(\S+)} $line -> nm]} { lappend vars $nm }
    }
    if {$name eq {}} break
    lappend out [list $name $vars]
    if {$mode eq {bin}} {
      if {![string is integer -strict $np] || ![string is integer -strict $nv]} break
      set pos [expr {$binstart + $np * $nv * ($cplx ? 16 : 8)}]
    } elseif {$mode eq {txt}} {
      while {$pos < $len} {
        set nl [string first "\n" $data $pos]
        if {$nl < 0} { set nl $len }
        set line [string range $data $pos [expr {$nl - 1}]]
        if {[string match {Plotname:*} $line] || [string match {Title:*} $line]} { break }
        set pos [expr {$nl + 1}]
      }
    } else break
  }
  return $out
}
proc f_plotnames {raw} {
  set o {} ; foreach x [f_rawplots $raw] { lappend o [lindex $x 0] }
  return $o
}
proc f_plotvars {raw plot} {
  foreach x [f_rawplots $raw] { if {[lindex $x 0] eq $plot} { return [lindex $x 1] } }
  return {}
}
## The vectors that can ONLY have come from a device operating-point request.
## ⚠ NOT simply "has an @ and a [" -- this bench sets `.options savecurrents`,
## which puts a terminal current `@dev[id]` / `[is]` / `[ig]` / `[ib]` into
## EVERY plot, transient included, with nothing to do with this feature. `gm`,
## `gds` and `vth` are small-signal quantities savecurrents never produces, so
## they are the honest discriminator.
proc f_opdevvecs {names} {
  set d {}
  foreach n $names {
    foreach p {[gm] [gds] [vth]} {
      if {[string first $p $n] >= 0} { lappend d $n ; break }
    }
  }
  return [lsort $d]
}
proc f_nodevecs {names} {
  set v {}
  foreach n $names {
    if {[string first {@} $n] >= 0 && [string first {[} $n] >= 0} { continue }
    if {[string match {v(*} $n]} { lappend v $n }
  }
  return [lsort $v]
}
# `.save @…` cards in a deck / block, bare (no `.save ` prefix)
proc f_cards {text} {
  set c {}
  foreach l [split $text "\n"] {
    if {[regexp {^\.save\s+(@\S+)$} $l -> nm]} { lappend c $nm }
  }
  return [lsort $c]
}
# label -> rendered value, from op_annot::text's `lbl = value` rows
proc f_rows {txt} {
  set d [dict create]
  foreach l [split [string trimright $txt "\n"] "\n"] {
    if {[regexp {^(\S+)\s*=\s*(.*)$} $l -> lbl val]} {
      dict set d $lbl [string trim $val]
    }
  }
  return $d
}
# Every new-API call is catch-wrapped, so a tree without the seam reds the row
# that names it instead of aborting the suite at the first missing proc.
proc cx {script} {
  if {[catch {uplevel 1 $script} r]} { return "ERR: $r" }
  return $r
}
# THE R4 ASYMMETRY IS THE THING BEING TESTED: the card is written BARE
# (`@dev[p]`) and comes back from ngspice WRAPPED by the parameter's own type
# (`i(…)` / `v(…)` / bare). So the two expected sets are built from the SAME
# descriptor through the SAME one name builder -- invariant I1, two consumers.
set f_expect_vecs {}
set f_expect_vecs_bare {}
foreach row [dict get [op_annot::descriptor nmos] params] {
  lappend f_expect_vecs [op_annot::vector M1 [lindex $row 1] [lindex $row 2]]
  lappend f_expect_vecs_bare "[op_annot::devpath M1]\[[lindex $row 1]\]"
}
set f_expect_vecs [lsort $f_expect_vecs]
set f_expect_vecs_bare [lsort $f_expect_vecs_bare]

# --- F19: the gate is OFF by default, so it must be DISCOVERABLE -------------
# 0617's report-what-was-not-delivered channel at the emit end: one line, on
# exactly the configuration the user reported from (an `op` analysis enabled and
# the gate off). Gated on `op` so a tran/ac/digital user never sees it.
#
# ============================================================================
# ⚠ ISSUE 0636 RESHAPED THIS ROW, AND THE MEASUREMENT IS WHY
# ============================================================================
# `ase::netlist` fires this nudge on EVERY op netlist with no opt-out. Measured
# on this very cell: F6 netlists, F9's `ase::run` netlists again, and F19's own
# call is the THIRD -- three identical lines into the CIW pane and the action
# log, in ONE session, about ONE cell, for a feature the user may have decided
# not to use. The fix is a once-per-session latch keyed on the design cellview
# plus a `::ase_op_card_nudge` off switch beside the `::ase_eng_notation`
# precedent (ase.tcl:177), with `ase::op_cards_nudge_reset` as the test seam.
#
# That latch would make THIS row read 0, because it collects around the third
# netlist of the session. So F19 keeps its claim -- one netlist, one nudge --
# and takes the reset that makes the claim meaningful; F19b is the row the
# latch actually earns. F19 and F19e are GREEN BEFORE THE CHANGE (controls):
# `cx` keeps the not-yet-existing reset inert, and the `op`-analysis gate is
# already shipped.

## One netlist, with the CIW collector armed: -> how many nudges it produced.
## Restores ::ciw_echo on every exit path, including a raising ase::netlist.
proc f_nudges {state} {
  set ::f_echo {}
  if {[info commands ::f_saved_ciw_echo] eq {}} {
    if {[info commands ::ciw_echo] ne {}} { rename ::ciw_echo ::f_saved_ciw_echo }
    proc ::ciw_echo {msg {tag {}}} { lappend ::f_echo $msg }
  }
  set rc [catch {ase::netlist $state} e]
  if {[info commands ::f_saved_ciw_echo] ne {}} {
    catch {rename ::ciw_echo {}}
    rename ::f_saved_ciw_echo ::ciw_echo
  }
  if {$rc} { return "ERR: $e" }
  set n 0
  foreach m $::f_echo { if {[string match {*Outputs*Save All*} $m]} { incr n } }
  return $n
}

# ⚠ READ BEFORE ANYTHING TOUCHES IT. F19c sets this variable, so the default has
# to be sampled first or the row is asserting its own assignment. The `set_ne`
# idiom is F0's in test_ase_core: on by default, so nobody LOSES the nudge.
set f19d_default [expr {[info exists ::ase_op_card_nudge] ? $::ase_op_card_nudge : {NO-VAR}}]
check "F19d 0636 ::ase_op_card_nudge defaults to 1 at ase.tcl source time" \
  $f19d_default 1

## ⚠ 0927: `save_op_params` DEFAULTS ON as of 2026-08-29 (the user's call), so a
## state loaded from a committed .state file -- which says nothing about the key
## -- is a gate-ON state. Every "gate off" row in this file therefore has to
## SPELL THE OFF OUT. Without these lines the rows below keep their gate-off
## names while testing the gate-on path, which is the silent-inversion failure
## this suite exists to catch.
set f_offdir [file normalize [file join $scratch runoff]]
set stoff [ase::state_load $statefile]
dict set stoff rundir $f_offdir
dict set stoff save_op_params 0  ;# 0927: the gate defaults ON now -- OFF must be spelled out
cx {ase::op_cards_nudge_reset}
check "F19 gate off + op enabled nudges ONCE, naming Outputs > Save All" \
  [f_nudges $stoff] 1

# ⚠ THE ROW THE LATCH EARNS. Same cell, same session, no reset: silence. Today
# this reads 1 -- the third of the three lines the measurement above counted.
check "F19b 0636 a SECOND netlist of the same cell in the same session nudges 0 times" \
  [f_nudges $stoff] 0

# ⚠ AND AN OFF SWITCH, because a user who has decided not to use the feature
# should be able to stop being advertised at. Parked and restored: every row
# after this one expects the shipped default.
set f19c_had [info exists ::ase_op_card_nudge]
if {$f19c_had} { set f19c_val $::ase_op_card_nudge }
set ::ase_op_card_nudge 0
cx {ase::op_cards_nudge_reset}
set f19c_dir [file normalize [file join $scratch runoff_c]]
set st19c [ase::state_load $statefile]
dict set st19c rundir $f19c_dir
dict set st19c save_op_params 0  ;# 0927: the gate defaults ON now -- OFF must be spelled out
check "F19c 0636 ::ase_op_card_nudge 0 silences it even with the latch reset" \
  [f_nudges $st19c] 0
if {$f19c_had} { set ::ase_op_card_nudge $f19c_val } else { unset ::ase_op_card_nudge }

# ⚠ GREEN BEFORE AND AFTER -- the PRE-EXISTING gate must not be lost to the new
# one. A tran/ac/digital user never asked for device OP parameters and must
# never see this line, latch or no latch.
cx {ase::op_cards_nudge_reset}
set f19e_dir [file normalize [file join $scratch runoff_e]]
set st19e [ase::state_load $statefile]
dict set st19e rundir $f19e_dir
dict set st19e save_op_params 0  ;# 0927: the gate defaults ON now -- OFF must be spelled out
set f19e_an {}
foreach a [ase::state_get $st19e analyses] {
  if {[ase::state_get $a type] eq {op}} { dict set a enabled 0 }
  lappend f19e_an $a
}
dict set st19e analyses $f19e_an
check "F19e 0636 a state with `op` DISABLED still nudges 0 times (the shipped gate)" \
  [list [ase::op_analysis_enabled $st19e] [f_nudges $st19e]] {0 0}
cx {ase::op_cards_nudge_reset}

# ============================================================================
# F19f-F19m -- ISSUE 0648: THE NUDGE GOES SILENT ON THE RE-RUN THE USER MAKES
#                          AFTER ACTING ON IT
# ============================================================================
# The user's verbatim sequence, 2026-08-23, on sky130_test_ase/tb_bandgap:
# "No OP info is available with key 6 ... Then, I went to Outputs > Save and
# checked the 'Save device OP parameters'. I re-ran the sim and still don't get
# OP info." Re-measured at HEAD on that exact cell: run 1 (gate off) emitted the
# nudge, run 2 (gate STILL off, because the tick never committed) emitted
# NOTHING. `ase::op_nudged` (ase.tcl:534) is keyed on lib/cell/view ALONE, is
# taken at ase.tcl:561 and is released NOWHERE in src/ -- `grep -rn
# op_cards_nudge_reset src/` returns exactly one line, the proc definition, and
# its only callers anywhere are the four `cx` lines above. So the one message
# whose whole job is to report the gate being off is suppressed on precisely
# the run where the user has already tried to turn it on and needs to be told
# they failed.
#
# ⚠ THE ISSUE'S OWN FIRST SUGGESTION -- "key it on cellview AND gate state" --
# DOES NOT SATISFY ITS OWN ACCEPTANCE ROW. In the user's sequence the gate is
# OFF on BOTH runs, so (cell, off) is the same key twice and run 2 is still
# silent. The re-arm trigger has to be the user's ACT, not the gate's value:
# a save_op_params CHANGE seen by ase::session_update (F19g/F19i), and -- the
# GUI half, in test_ase_dialogs GE10f -- an opparams tick DISCARDED by the
# Save All dialog.
#
# F19h and F19m are the 0636 guard rails: the re-arm must fire on a CHANGE and
# on nothing else (session_update fires on every pane mutation), and it must
# not become a new writer of `save_op_params` -- OFF stays `{}`, never `0`, or
# the key lands in all 104 committed .state files.
#
# GREEN BEFORE THE CHANGE, and deliberately so (controls, not evidence):
# F19h (the latch is held today, so "does not re-arm" is trivially true),
# F19m (nothing writes the key today), F19k and F19l (the success line already
# exists at ase.tcl:660, landed in 44f52f9a -- issue 0648 section 3 is REFUTED;
# these two rows PIN it, they do not ask for it, and they are what SAB-F reds).

## One netlist with the CIW collector armed -> the RAW list of echoed messages.
## Same park/restore engine as f_nudges, which counts one pattern only; the
## success-line rows need the whole transcript to prove "exactly once".
proc f_echo_run {state} {
  set ::f_echo {}
  if {[info commands ::f_saved_ciw_echo] eq {}} {
    if {[info commands ::ciw_echo] ne {}} { rename ::ciw_echo ::f_saved_ciw_echo }
    proc ::ciw_echo {msg {tag {}}} { lappend ::f_echo $msg }
  }
  set rc [catch {ase::netlist $state} e]
  if {[info commands ::f_saved_ciw_echo] ne {}} {
    catch {rename ::ciw_echo {}}
    rename ::f_saved_ciw_echo ::ciw_echo
  }
  if {$rc} { return [list "ERR: $e"] }
  return $::f_echo
}
proc f_matches {msgs pat} {
  set h {}
  foreach m $msgs { if {[string match $pat $m]} { lappend h $m } }
  return $h
}

# --- F19f: ONE latch-key builder (invariant I1) ------------------------------
# ase.tcl:555-558 builds the key inline inside op_cards_nudge_ok, so the re-arm
# would have to rebuild it independently -- the exact two-builders shape I1
# forbids, and the drift would be SILENT (a re-arm that unsets a key nobody
# ever takes looks like a working fix and nudges nothing).
set f19f_design [ase::state_get $stoff design]
check "F19f 0648 op_cards_nudge_key returns the DESIGN cellview {lib cell view}" \
  [cx {ase::op_cards_nudge_key $stoff}] \
  [list [ase::state_get $f19f_design lib] [ase::state_get $f19f_design cell] \
        [ase::state_get $f19f_design view]]

# --- F19n: the latch is PER CELLVIEW, asserted BEHAVIOURALLY -----------------
# Verify-B's finding, 2026-08-23: under SAB-H (op_cards_nudge_key collapsed to
# {}) F19f went red but F19g and GE10f stayed GREEN, because the take and the
# re-arm share the one builder and a uniformly-wrong key is self-consistent.
# That is invariant I1 working -- and it means NO row observed the key's SCOPE.
# Nothing in either suite ever nudged two cellviews in one process, so a
# wrongly-scoped key would let cellview A's nudge permanently eat cellview B's:
# the exact class of user-visible silence 0648 was filed about, caught only by
# a return-value equality. This row makes it behavioural.
cx {ase::op_cards_nudge_reset}
set f19n_b $stoff
set f19n_d [ase::state_get $f19n_b design]
dict set f19n_d cell f19n_a_different_cell
dict set f19n_b design $f19n_d
check "F19n 0648 the latch is PER CELLVIEW: taking it for one cell does NOT\
 silence a DIFFERENT cell (take, hold, other cell still speaks)" \
  [list [cx {ase::op_cards_nudge_ok $stoff}] \
        [cx {ase::op_cards_nudge_ok $stoff}] \
        [cx {ase::op_cards_nudge_ok $f19n_b}]] \
  {1 0 1}

# --- F19g: THE USER'S SEQUENCE, HEADLESS -------------------------------------
# Session registry only -- nothing is written to the committed .state file (no
# session_save anywhere in this block; F3's byte-identity row is upstream of it
# and stays green).
cx {ase::op_cards_nudge_reset}
set f19g_key [ase::session_key f19 latch rearm]
ase::session_open $f19g_key $statefile
## 0927: the session starts gate-ON (the file says nothing about the key), so
## the OFF this row starts from is written FIRST -- and that write is itself a
## gate change, which re-arms the latch. Reset after it, not before, or the
## "take, hold, then speak again" sequence starts one turn ahead of itself.
set f19g_st [ase::session_state $f19g_key]
dict set f19g_st save_op_params 0
ase::session_update $f19g_key $f19g_st
cx {ase::op_cards_nudge_reset}
set f19g_st [ase::session_state $f19g_key]
set f19g_take [list [cx {ase::op_cards_nudge_ok $f19g_st}] \
                    [cx {ase::op_cards_nudge_ok $f19g_st}]]
dict set f19g_st save_op_params 1
ase::session_update $f19g_key $f19g_st
check "F19g 0648 THE ACCEPTANCE ROW: a session_update that turns save_op_params\
 ON RE-ARMS the nudge (take, hold, then speak again)" \
  [list $f19g_take [cx {ase::op_cards_nudge_ok [ase::session_state $f19g_key]}]] \
  {{1 0} 1}

# --- F19h: the 0636 noise guard ----------------------------------------------
# session_update is called by toggle_flag, the variables/outputs/analyses
# editors and the temperature field. An UNCONDITIONAL clear there re-creates
# exactly the three-identical-lines-per-session defect 0636 was filed about.
# (F19g's own check consumed the re-armed turn, so the latch is held again.)
set f19h_st [ase::session_state $f19g_key]
dict set f19h_st temperature 42
ase::session_update $f19g_key $f19h_st
check "F19h 0636 NOISE GUARD: a session_update that leaves save_op_params alone\
 does NOT re-arm" \
  [cx {ase::op_cards_nudge_ok [ase::session_state $f19g_key]}] 0

# --- F19i: the reverse edge ---------------------------------------------------
# Turning the gate back OFF is just as much "the user acted on this setting".
set f19i_st [ase::session_state $f19g_key]
dict set f19i_st save_op_params 0        ;# 0927: OFF is `0`, no longer `{}`
ase::session_update $f19g_key $f19i_st
check "F19i 0648 the reverse edge re-arms too: save_op_params 1 -> 0 through\
 session_update" \
  [cx {ase::op_cards_nudge_ok [ase::session_state $f19g_key]}] 1

# --- F19j: the change detector normalises exactly like the capture gate -------
# All three readers go through ase::op_gate_on, so the detector cannot drift
# from them. ⚠ 0927 FLIPPED EVERY ANSWER IN THIS ROW and that is the point of
# keeping it: `{}` is now ON, `0` is the only OFF, and `yes` is ON rather than
# the silent OFF issue 0637 was filed about.
#   {} -> 0   ON  -> OFF  : a change      {} -> 1   ON  -> ON   : no change
#   1  -> 1   no change    0  -> {}  OFF -> ON   : a change
#   yes-> {}  ON  -> ON   : no change    1  -> {}  ON  -> ON   : no change
check "F19j 0648/0927 op_cards_gate_changed normalises exactly like the capture\
 gate (empty is ON, only an explicit false is OFF)" \
  [list [cx {ase::op_cards_gate_changed {} 0}] \
        [cx {ase::op_cards_gate_changed {} 1}] \
        [cx {ase::op_cards_gate_changed 1 1}] \
        [cx {ase::op_cards_gate_changed 0 {}}] \
        [cx {ase::op_cards_gate_changed yes {}}] \
        [cx {ase::op_cards_gate_changed 1 {}}]] \
  {1 0 0 1 0 0}

# --- F19m: the re-arm never writes the state ----------------------------------
# The landmine that shapes the whole design: `save_op_params` is in
# ase::omit_if_empty, so whichever value is the DEFAULT has to be the empty one
# or the key lands in every .state a user saves and the 104 committed
# byte-identical fixtures redden. ⚠ 0927 SWAPPED WHICH VALUE THAT IS: the
# default (and so the omitted value) is now ON, and the explicit `0` F19i wrote
# is what serializes. Three terms: the state still carries EXACTLY what F19i
# wrote (the re-arm added nothing and removed nothing), that value serializes,
# and a state back at the default still omits the key entirely.
set f19m_st [ase::session_state $f19g_key]
check "F19m 0648/0927 the re-arm hook writes NOTHING into the state (it carries\
 exactly what F19i wrote, and a DEFAULT gate is still omitted)" \
  [list [cx {ase::state_get $f19m_st save_op_params <absent>}] \
        [expr {[regexp {save_op_params\s+0} \
           [ase::state_serialize $f19m_st]] ? 1 : 0}] \
        [expr {[string first save_op_params [ase::state_serialize \
           [dict replace $f19m_st save_op_params {}]]] >= 0 ? 1 : 0}]] \
  {0 1 0}
ase::session_close $f19g_key

# --- F19k/F19l: the success line, pinned (issue 0648 section 3 is REFUTED) ----
# 0648 says "There is NO message for cards actually emitted". There is, at
# ase.tcl:657-660, since commit 44f52f9a (2026-08-23 06:28) -- twelve hours
# before 0648 was committed at 7bc7b61c 18:27 -- and it had ZERO test coverage:
# `grep -rn "card(s) added" tests/` returned nothing. These two rows are that
# coverage. They are GREEN BEFORE THE CHANGE; SAB-F (op_cards_count returns 0)
# is what they exist to catch.
#
# ⚠ THE WORD IS `prepared`, NOT `added`, SINCE ISSUE 1354, AND THE CHANGE IS NOT
# COSMETIC. This line is printed at NETLIST time, before any deck exists; on
# shape d the deck it used to promise carries no `.save @dev[param]` card at
# all, and the user's own log said "468 device OP save card(s) added to the
# deck" over a rendered deck with zero `@` characters in it. Both rows below
# match the new word, so F19l stays the non-vacuity control it was written to
# be rather than passing because the string it looks for no longer exists.
cx {ase::op_cards_nudge_reset}
set f19k_dir [file normalize [file join $scratch runon_k]]
set st19k [ase::state_load $statefile]
dict set st19k rundir $f19k_dir
dict set st19k save_op_params 1
set f19k_msgs  [f_echo_run $st19k]
set f19k_hits  [f_matches $f19k_msgs {*device OP save card(s) prepared*}]
set f19k_n {}
if {[llength $f19k_hits] == 1} {
  regexp {(\d+) device OP save card\(s\) prepared} [lindex $f19k_hits 0] -> f19k_n
}
set f19k_text {}
catch {
  set fh [open [file join $f19k_dir test_nfet_final.spice] r]
  set f19k_text [read $fh]; close $fh
}
set f19k_cards [llength [f_cards [cx {ase::op_cards_for $f19k_text}]]]
check "F19k 0648 a gate-ON netlist SAYS how many device OP save cards it built,\
 exactly once, with the TRUE count" \
  [list [llength $f19k_hits] $f19k_n [expr {$f19k_cards > 0}]] \
  [list 1 $f19k_cards 1]

cx {ase::op_cards_nudge_reset}
set f19l_dir [file normalize [file join $scratch runoff_l]]
set st19l [ase::state_load $statefile]
dict set st19l rundir $f19l_dir
dict set st19l save_op_params 0  ;# 0927: the gate defaults ON now -- OFF must be spelled out
set f19l_msgs [f_echo_run $st19l]
check "F19l 0648 NON-VACUITY CONTROL: a gate-OFF netlist says nothing about\
 cards prepared" \
  [llength [f_matches $f19l_msgs {*card(s) prepared*}]] 0
cx {ase::op_cards_nudge_reset}

# ============================================================================
# F19o-F19s -- ISSUE 0650 / R-0653-d: THE NUDGE MUST CARRY AN EXECUTABLE REMEDY
# ============================================================================
# The shipped nudge ends in hardcoded prose:
#   "Tick Outputs > Save All > Save device OP parameters to annotate them"
# and R-0653-d req 2 forbids exactly that shape -- the LIVE menu label is
# `Save All…` (ase_window.tcl:502) and the LIVE checkbutton is
# `Save device OP parameters (gm, gds, vth, ...)` (:2879), so the shipped
# sentence already drops the ellipsis and the parenthetical. "A hardcoded path
# that drops the ellipsis or misses a cascade level is a wrong direction printed
# with authority, which is worse than printing none."
#
# The three requirements are ACCEPTANCE ITEMS, and each has a row here:
#   req 1  a test EXECUTES the printed command, never string-compares it  -> F19p
#          (the trap it exists for is ase_window.tcl:2912, "OFF IS `{}`, NEVER
#          `0`": a remedy printing `save_op_params 0` looks right and is wrong,
#          and only execution catches it)                                 -> F19q
#   req 2  the menu path is derived from / asserted against the LIVE menu -> W1t
#          in test_ase_window.tcl; F19o owns the shape (3 cascade segments)
#   req 3  the command invokes THE SAME PROC THE MENU INVOKES             -> F19r
#          (proved indirectly: the remedy must go through the three-blanket
#          writer, so it cannot have disturbed save_all_v / save_all_i; SAB-N6
#          is the discriminator -- neutralizing that one writer must redden the
#          existing Save All OK rows TOO, or the two paths were never the same
#          proc and req 3 is unmet)
#
# F19s pins that the nudge travels through the 0650 channel at all, so the
# statusbar/popup sinks proven in PS14-PS19 are reachable from THIS message and
# not only from a synthetic one.
#
# NOTE these rows need NO ngspice: netlisting alone emits the cards (measured,
# 6 on this cell), so they sit ABOVE the auto_execok guard where F11-F18 live.

## One field of the ::xschem::notify_last witness, with a SPEAKING placeholder
## when the witness (or the key) is absent.
proc f_nfield {k} {
  if {![info exists ::xschem::notify_last]} { return NO-notify_last }
  if {[catch {dict get $::xschem::notify_last $k} v]} { return NO-KEY-$k }
  return $v
}

## Every session key the REGISTRY actually holds, in registry (insertion)
## order. ⚠ ISSUE 0679 EXISTS BECAUSE NOTHING EVER READ THIS. The rows below
## take the key from HERE and never construct it: HEAD's F19o built the
## remedy's key with `ase::session_key {*}[ase::op_cards_nudge_key $stoff]`,
## i.e. the SAME builder the product used, so the round trip closed on itself
## and 67/67 stayed green while the shipped remedy named a key no session was
## ever under. A constructed key cannot observe a namespace drift; a registry
## read can.
proc f_regkeys {} {
  if {[catch {set ::ase::sessions} s]} { return {} }
  if {[catch {dict keys $s} k]} { return {} }
  return $k
}

## Run $script with ::ase::echo parked, and return the [list tag msg] pairs it
## emitted. Same park/restore engine as f_echo_run, one channel further in:
## the failure report 0679 asks for is an ase::echo, not a ciw_echo, and a row
## that watched only ciw_echo would call a mute writer "not silent".
proc f_aecho_spy {script} {
  set ::f_aecho {}
  if {[info commands ::f_saved_ase_echo] eq {}} {
    if {[info commands ::ase::echo] ne {}} { rename ::ase::echo ::f_saved_ase_echo }
    proc ::ase::echo {msg {tag {}}} { lappend ::f_aecho [list $tag $msg] ; return 1 }
  }
  catch {uplevel 1 $script}
  if {[info commands ::f_saved_ase_echo] ne {}} {
    catch {rename ::ase::echo {}}
    rename ::f_saved_ase_echo ::ase::echo
  }
  return $::f_aecho
}

# ============================================================================
# ⚠ ISSUE 0679 REWROTE THIS SETUP, AND THE REWRITE *IS* THE COVERAGE FIX
# ============================================================================
# The user's bench report, 2026-08-24, verbatim: "I did a run without 'Save
# device OP parameters' checked ... I get the required message in the CIW.
# However, when I entered the suggested command into the CIW (and get a 1 as
# result), if I go into the Menu : ASE-L > Outputs > Save All, I don't see that
# box checked". Measured on their cell: the session registers under the STATE
# view (`ase::open_state` -> `ase::session_key $lib $cell $view`, ase.tcl:2798,
# view = `ngspice_state1`) while the remedy was built from the DESIGN view
# (ase.tcl:714 -> op_cards_nudge_key, view = `schematic`). Two independent
# CONSTRUCTIONS of one key: invariant I1 one level up, and the drift was silent
# because the proc the remedy calls ends in a hardcoded `return 1`.
#
# HEAD's setup registered the session under the design-view key the PRODUCT
# built, so the printed command round-tripped and every row below it passed
# over a live defect. The session is now registered exactly the way the GUI
# registers it -- `ase::open_state <lib> <cell> <state view>` -- and the key is
# TAKEN FROM THE REGISTRY.
cx {ase::op_cards_nudge_reset}
catch {unset ::xschem::notify_last}
set f19o_before [f_regkeys]
cx {ase::open_state sky130_tests test_nfet_final ngspice_state1}
set f19o_key {}
foreach k [f_regkeys] {
  if {[lsearch -exact $f19o_before $k] < 0} { set f19o_key $k }
}
set f19o_dir [file normalize [file join $scratch runoff_o]]
set f19o_st [cx {ase::session_state $f19o_key}]
catch {dict set f19o_st rundir $f19o_dir
       dict set f19o_st save_op_params 0  ;# 0927: the gate defaults ON now -- OFF must be spelled out
       ase::session_update $f19o_key $f19o_st}
cx {ase::op_cards_nudge_reset}   ;# 0927: that OFF write re-armed the latch

# --- F19o1: THE NON-VACUITY CONTROL for every 0679 row below -----------------
# If these two ever coincided on this fixture, F19t/F19p/F19u would be asserting
# nothing at all. They are two different namespaces, and the row says so in
# golden text rather than by inequality alone.
set f19o_designkey [cx {ase::session_key {*}[ase::op_cards_nudge_key $stoff]}]
check "F19o1 0679 NON-VACUITY: the key the session is REGISTERED under (state\
 view) and the key the shipped remedy CONSTRUCTS (design view) are different\
 namespaces on this very fixture" \
  [list $f19o_key $f19o_designkey \
        [expr {$f19o_key ne $f19o_designkey ? 1 : 0}] \
        [expr {[lsearch -exact [f_regkeys] $f19o_designkey] >= 0 ? 1 : 0}]] \
  [list sky130_tests/test_nfet_final/ngspice_state1 \
        sky130_tests/test_nfet_final/schematic 1 0]

# --- F19o: the remedy is carried as FIELDS with the right SHAPE --------------
set f19o_n    [f_nudges [cx {ase::session_state $f19o_key}]]
set f19o_menu [f_nfield menu]
set f19o_cmd  [f_nfield command]
check "F19o 0653 R-0653-d the gate-off nudge carries a REMEDY: a 3-segment menu\
 path and a syntactically complete command, as DISTINCT fields" \
  [list $f19o_n \
        [expr {[info exists ::xschem::notify_last] ? 1 : 0}] \
        [llength [split $f19o_menu >]] \
        [expr {$f19o_cmd ne {} && ![string match {NO-*} $f19o_cmd] \
               && [info complete $f19o_cmd] ? 1 : 0}]] \
  {1 1 3 1}

# --- F19t: ISSUE 0679 DEFECT (a) -- THE KEY THE COMMAND NAMES ---------------
# THE ROW HEAD NEVER HAD. `ciw_exec` (src/ciw.tcl:598) runs `uplevel #0 $cmd`,
# so the printed command is an EXECUTABLE CONTRACT and its argument has to name
# something that exists. Measured at HEAD on the user's own bench:
#   REGISTERED: sky130_tests_ase/tb_bandgap/ngspice_state1
#   REMEDYKEY : sky130_tests_ase/tb_bandgap/schematic
# The key is read out of the PRINTED string and looked up in the REGISTRY -- it
# is never rebuilt with the product's own builder, which is precisely how this
# defect survived 67 green checks.
set f19t_k {}
catch {set f19t_k [lindex $f19o_cmd 1]}
check "F19t 0679 THE PRINTED REMEDY NAMES A KEY A SESSION IS ACTUALLY UNDER:\
 the command's argument is a member of the live session registry, and it is the\
 key ase::open_state registered" \
  [list [expr {[lsearch -exact [f_regkeys] $f19t_k] >= 0 ? 1 : 0}] \
        [expr {$f19t_k eq $f19o_key ? 1 : 0}] \
        $f19t_k] \
  [list 1 1 $f19o_key]

# --- F19p: R-0653-d REQ 1 -- EXECUTE the printed command --------------------
# `ciw_exec` (src/ciw.tcl:598) runs `uplevel #0 $cmd`, so THE PRINTED STRING IS
# THE CONTRACT and this row runs it exactly the way the CIW entry field would.
# It must not merely set a key: the acceptance is that the very next netlist of
# the very same cellview emits real cards.
# ⚠ 0679: the gate is now read back through the REGISTERED key, not through the
# key the remedy happened to name. That is the user's own acceptance -- they
# opened Outputs > Save All on THEIR session and found the box unticked.
set f19p_v0 [cx {ase::state_get [ase::session_state $f19o_key] save_all_v 0}]
set f19p_i0 [cx {ase::state_get [ase::session_state $f19o_key] save_all_i 0}]
set f19p_rc [catch {uplevel #0 $f19o_cmd} f19p_err]
set f19p_val $f19p_err                     ;# on rc 0 this IS the returned value
set f19p_gate [cx {ase::op_gate_on \
  [ase::state_get [ase::session_state $f19o_key] save_op_params {}]}]
set f19p_v1 [cx {ase::state_get [ase::session_state $f19o_key] save_all_v 0}]
set f19p_i1 [cx {ase::state_get [ase::session_state $f19o_key] save_all_i 0}]
set f19p_dir [file normalize [file join $scratch runon_p]]
set f19p_st [cx {ase::session_state $f19o_key}]
catch {dict set f19p_st rundir $f19p_dir}
set f19p_cards -1
if {![catch {ase::netlist $f19p_st} f19p_nl]} {
  set f19p_cards 0
  catch {
    set fh [open $f19p_nl r] ; set f19p_txt [read $fh] ; close $fh
    set f19p_cards [llength [f_cards [cx {ase::op_cards_for $f19p_txt}]]]
  }
}
check "F19p 0653 R-0653-d REQ 1: EXECUTING the printed command (never comparing\
 it) turns the gate on AND makes the next netlist of that cellview emit cards" \
  [list $f19p_rc $f19p_gate [expr {$f19p_cards > 0 ? 1 : 0}]] {0 1 1}
if {$f19p_rc} { puts "  F19p exec error: $f19p_err (command was {$f19o_cmd})" }

# --- F19p2: ISSUE 0679 DEFECT (b) -- THE WITNESS IS MEASURED, NOT MANUFACTURED
# The user read a `1` in the CIW and believed it. `ase::ui::save_all_apply`
# (src/ase_window.tcl:3200-3208) discards `ase::session_update`'s return and
# ends in a hardcoded `return 1`, so the 1 was manufactured. Measured at HEAD:
# update_rc 0, apply_rc 1. The oracle here is the honest proc's own answer for
# THE SAME KEY -- a value that cannot disagree with session_update is a value
# that cannot lie. (`session_update` with the session's own current state is a
# no-op write: the gate is unchanged, so 0648's re-arm does not fire.)
set f19p2_honest [cx {ase::session_update $f19t_k [ase::session_state $f19t_k]}]
check "F19p2 0679 the value the CIW prints for the remedy is the value\
 ase::session_update answers for that very key (measured, never fabricated)" \
  [list $f19p_val $f19p2_honest] {1 1}

# --- F19u: ISSUE 0679's THIRD SYMPTOM -- THE REMEDY ALSO ATE THE RE-ARM ------
# 0648's re-arm lives INSIDE ase::session_update (src/ase.tcl:2672-2684), BELOW
# its `if {![dict exists $sessions $key]} { return 0 }`. So a remedy aimed at a
# key nobody is under does not merely fail to set the gate -- it fails to give
# the cellview its turn back, and the tool never mentions the missing OP
# parameters again for that cellview in that session. Measured: run 1 nudges 1,
# the user is told `1`, run 2 nudges 0. This is not a third fix, it is a third
# acceptance row on the same one: the latch was TAKEN by F19o's netlist above,
# and only a remedy that really reached session_update hands it back.
check "F19u 0679/0648 THE SILENCE SYMPTOM: the executed remedy really reached\
 ase::session_update, so the cellview got its nudge turn back (the user is not\
 silently abandoned after following correct-looking advice)" \
  [cx {ase::op_cards_nudge_ok [ase::session_state $f19o_key]}] 1

# --- F19q: the `{}`-NEVER-`0` trap, on the SERIALIZED form -------------------
# ase_window.tcl:3204: `save_op_params` is in ase::omit_if_empty, so OFF must
# stay `{}`. A remedy (or a shared writer) that normalises OFF to a literal 0
# writes the key into every .state the user saves and reddens the 104 committed
# byte-identical fixtures (F3/G3/R4/V4/R2). ON must appear; OFF must vanish.
# ⚠ 0679 DECOUPLED THIS ROW ON PURPOSE. It is a CONTROL -- green before and
# after -- and HEAD's version reached its ON state only as a side effect of the
# remedy having worked. Once the remedy's key comes from the registry that side
# effect is exactly what is under test, and a control that reddens with its
# subject stops being a control. The ON write is now made HERE, through the same
# shared writer, so this row observes the serialization and nothing else.
set f19q_src [catch {ase::ui::save_all_apply $f19o_key $f19p_v1 $f19p_i1 1}]
set f19q_on [cx {ase::state_serialize [ase::session_state $f19o_key]}]
set f19q_orc [catch {ase::ui::save_all_apply $f19o_key $f19p_v1 $f19p_i1 0} f19q_err]
set f19q_off [cx {ase::state_serialize [ase::session_state $f19o_key]}]
## ⚠ 0927 REVERSED THIS ROW END TO END, and it is the row that proves the whole
## change landed on disk the right way round: ON is the empty value, so it
## VANISHES from the serialization (which is what leaves the 104 committed
## states byte-identical and is the entire reason existing benches get the
## feature for free); OFF is the literal `0`, the one thing a state file ever
## has to say about this key.
check "F19q 0648/0927 the shared writer keeps ON as `{}`: ON omits the key\
 entirely, OFF serializes `save_op_params 0`" \
  [list [expr {[string first save_op_params $f19q_on] >= 0 ? 1 : 0}] \
        $f19q_src $f19q_orc \
        [expr {[regexp {save_op_params\s+0} $f19q_off] ? 1 : 0}] \
        [cx {ase::state_get [ase::session_state $f19o_key] save_op_params {}}]] \
  {0 0 0 1 0}

# --- F19r: R-0653-d REQ 3 -- the remedy went through the MENU'S OWN writer ---
# "The command must invoke THE SAME PROC THE MENU INVOKES, not poke the state
# underneath it." The observable consequence: the Save All path writes all THREE
# blankets together, so a remedy that went through it left save_all_v and
# save_all_i exactly as it found them. Non-vacuous -- the gate value is in the
# same tuple, so a remedy that did nothing at all cannot pass this row.
check "F19r 0653 R-0653-d REQ 3: the executed remedy turned the gate ON and left\
 save_all_v / save_all_i untouched (it went through the three-blanket writer)" \
  [list $f19p_gate $f19p_v1 $f19p_i1] [list 1 $f19p_v0 $f19p_i0]

# ============================================================================
# F19v/F19w -- ISSUE 0679 DEFECT (b): THE SHARED WRITER MUST BE ABLE TO FAIL
# ============================================================================
# `ase::session_update`'s docstring is honest -- "Returns 1, or 0 for an unknown
# key" (src/ase.tcl:2667-2668) -- and `ase::ui::save_all_apply` throws that
# answer away. Fixing only the key would leave a proc that lies about the NEXT
# failure; fixing only the return would leave the user's exact command broken.
# Both halves are asserted, and each is neutralizable on its own (SAB-0679-A vs
# SAB-0679-B), so one lucky row cannot cover both.
set f19v_bogus [cx {ase::session_key f19v nosuch session}]
check "F19v 0679 THE FABRICATED WITNESS: the shared writer REPORTS failure for a\
 key no session is under -- and still reports success for one that is (both in\
 the same tuple, so a proc hardwired to 0 cannot pass either)" \
  [list [cx {ase::ui::save_all_apply $f19v_bogus 0 0 1}] \
        [cx {ase::ui::save_op_params_on $f19v_bogus}] \
        [cx {ase::ui::save_all_apply $f19o_key $f19p_v0 $f19p_i0 1}] \
        [cx {ase::ui::save_op_params_on $f19o_key}]] \
  {0 0 1 1}

# --- F19w: and the failure is not SILENT -------------------------------------
# `ciw_exec` echoes the return value as a bare result (src/ciw.tcl:602-605), so
# an honest `0` with no sentence is barely better than the lie for the user at
# the keyboard. ONE sentence (issue 0635's rule), tagged `error`, naming the key
# it could not find. SAB-0679-B2 is the discriminator: it keeps the honest
# return and drops the report, and this row is the only one that sees it.
set f19w_bad  [f_aecho_spy {ase::ui::save_all_apply $f19v_bogus 0 0 1}]
set f19w_good [f_aecho_spy {ase::ui::save_all_apply $f19o_key $f19p_v0 $f19p_i0 1}]
check "F19w 0679 THE FAILURE IS NOT SILENT: a failed apply says so exactly once,\
 tagged error, naming the key -- and a successful one says nothing" \
  [list [llength $f19w_bad] \
        [expr {[llength $f19w_bad] == 1 ? [lindex $f19w_bad 0 0] : {NO-ONE-LINE}}] \
        [expr {[llength $f19w_bad] == 1 && \
               [string first $f19v_bogus [lindex $f19w_bad 0 1]] >= 0 ? 1 : 0}] \
        [llength $f19w_good]] \
  {1 error 1 0}

# --- F19s: the nudge really travels through the 0650 channel ----------------
# Without this row PS14-PS19 prove the sinks work for a SYNTHETIC notice while
# the one message the user actually needed could still be on the old path.
# ⚠ 0679 MADE THE COMMAND TERM EXPLICIT. HEAD asserted only "non-empty", which
# a key nobody is under satisfies perfectly -- and which was green over the
# user's defect. The state netlisted here is a BARE one loaded from the file
# (its rundir differs, so it is not any session's live state); with EXACTLY ONE
# session registered on this design the notice must name THAT session's key.
# The registry contents are asserted in the same tuple so the row cannot pass
# by session-insertion-order accident.
cx {ase::op_cards_nudge_reset}
catch {unset ::xschem::notify_last}
set f19s_dir [file normalize [file join $scratch runoff_s]]
set f19s_st [ase::state_load $statefile]
dict set f19s_st rundir $f19s_dir
dict set f19s_st save_op_params 0  ;# 0927: the gate defaults ON now -- OFF must be spelled out
set f19s_n [f_nudges $f19s_st]
check "F19s 0650/0679 the gate-off nudge travels through xschem::notify and\
 names the ONE registered session on this design (its own record names it,\
 untagged, with a remedy that addresses something real)" \
  [list [f_regkeys] \
        $f19s_n \
        [expr {[string match {ASE: device operating-point parameters*} \
                 [f_nfield msg]] ? 1 : 0}] \
        [f_nfield tag] \
        [f_nfield command]] \
  [list [list $f19o_key] 1 1 {} [list ase::ui::save_op_params_on $f19o_key]]

# ============================================================================
# F19y/F19x/F19s2 -- 0679: THE LOOKUP, AND THE REFUSAL TO GUESS
# ============================================================================
# A reverse lookup can be AMBIGUOUS: more than one session can target one design
# cellview. Naming a plausible SIBLING session would repeat 0679's own class --
# advice that half-works -- so the resolution has to be exact where it can be
# and silent where it cannot. R-0653-d req 2's own sentence, "a wrong direction
# printed with authority is worse than printing none", is written about the menu
# path; `ciw_exec`'s `uplevel #0` makes it govern the COMMAND at least as hard.
cx {ase::session_close $f19o_key}

set f19y_a [cx {ase::session_key f19y sess a}]
set f19y_b [cx {ase::session_key f19y sess b}]
cx {ase::session_open $f19y_a $statefile}
cx {ase::session_open $f19y_b $statefile}
set f19y_sta [cx {ase::session_state $f19y_a}]
set f19y_stb [cx {ase::session_state $f19y_b}]
catch {dict set f19y_sta rundir [file normalize [file join $scratch runoff_ya]]
       dict set f19y_sta save_op_params 0  ;# 0927: the gate defaults ON now -- OFF must be spelled out
       ase::session_update $f19y_a $f19y_sta}
catch {dict set f19y_stb rundir [file normalize [file join $scratch runoff_yb]]
       dict set f19y_stb save_op_params 0
       ase::session_update $f19y_b $f19y_stb}

# --- F19y: THE DISAMBIGUATOR --------------------------------------------------
# Two sessions on the SAME design cellview; the state being netlisted is exactly
# the SECOND one's live state. First-match-by-design-cellview would name the
# FIRST and be wrong; SAB-0679-E (the exact-state route collapsed) is what this
# row exists to catch, and it is the only row that can see it.
cx {ase::op_cards_nudge_reset}
catch {unset ::xschem::notify_last}
set f19y_n [f_nudges [cx {ase::session_state $f19y_b}]]
check "F19y 0679 two sessions on ONE design: the notice names the session whose\
 live state is the one actually being netlisted, not the first-registered one" \
  [list [f_regkeys] $f19y_n [f_nfield command]] \
  [list [list $f19y_a $f19y_b] 1 [list ase::ui::save_op_params_on $f19y_b]]

# --- F19x: I1 on the LOOKUP ITSELF -------------------------------------------
# ONE lookup implementation, TWO consumers: Launch's `ase::session_for_design`
# (which must keep its first-match contract -- test_ase_launch L7:146, :186,
# :214, test_wave_modes:2163 and test_wave_sigbrowser_i12:760 all depend on it)
# and the remedy's design fallback. A second private loop inside the remedy is
# the exact two-builders shape this whole issue is about.
check "F19x 0679 I1 ONE lookup, TWO consumers: sessions_for_design returns EVERY\
 match in registry order and session_for_design is exactly its first element" \
  [list [cx {ase::sessions_for_design sky130_tests test_nfet_final schematic}] \
        [cx {ase::session_for_design sky130_tests test_nfet_final schematic}]] \
  [list [list $f19y_a $f19y_b] $f19y_a]

# --- F19s2: THE REFUSAL TO GUESS ---------------------------------------------
# Two arms, both of which HEAD fails identically: with the design AMBIGUOUS, and
# with NO session registered at all, `ase::session_key {*}[op_cards_nudge_key]`
# still yields a perfectly plausible, syntactically complete, executable command
# naming a key nobody is under. The menu path stays -- it is always true and it
# is what the user can act on -- and the command field goes away.
cx {ase::op_cards_nudge_reset}
catch {unset ::xschem::notify_last}
set f19s2_amb_dir [file normalize [file join $scratch runoff_s2a]]
set f19s2_amb [ase::state_load $statefile]
dict set f19s2_amb rundir $f19s2_amb_dir
dict set f19s2_amb save_op_params 0  ;# 0927: the gate defaults ON now -- OFF must be spelled out
set f19s2_amb_n [f_nudges $f19s2_amb]
set f19s2_amb_cmd  [f_nfield command]
set f19s2_amb_menu [f_nfield menu]

cx {ase::session_close $f19y_a}
cx {ase::session_close $f19y_b}
cx {ase::op_cards_nudge_reset}
catch {unset ::xschem::notify_last}
set f19s2_non_dir [file normalize [file join $scratch runoff_s2b]]
set f19s2_non [ase::state_load $statefile]
dict set f19s2_non rundir $f19s2_non_dir
dict set f19s2_non save_op_params 0  ;# 0927: the gate defaults ON now -- OFF must be spelled out
set f19s2_non_n [f_nudges $f19s2_non]
set f19s2_non_cmd  [f_nfield command]
set f19s2_non_menu [f_nfield menu]

check "F19s2 0679 THE REFUSAL TO GUESS: when no single session resolves --\
 ambiguous design, or no session at all -- the notice still carries the menu\
 path and carries NO command, rather than a plausible key nobody is under" \
  [list $f19s2_amb_n $f19s2_amb_cmd [llength [split $f19s2_amb_menu >]] \
        $f19s2_non_n $f19s2_non_cmd [llength [split $f19s2_non_menu >]] \
        [f_regkeys]] \
  [list 1 {} 3 1 {} 3 {}]

cx {ase::op_cards_nudge_reset}

# ============================================================================
# F20a/F20b -- 0691: ase::session_close's WITNESS THAT CANNOT FAIL
# ============================================================================
# ⚠ THESE ARE NOT SUB-ROWS OF F20. F20 (bottom of this file) is invariant I4,
# the design-buffer control; these two are the 0691 sweep's third arm, and they
# sit HERE because this is exactly where the F19 block's own session keys have
# just been torn down and the registry is empty again.
#
# `ase::session_close` (ase.tcl:2803-2807) is
#   if {[dict exists $sessions $key]} { dict unset sessions $key } ; return 1
# Measured at HEAD, headless, at the same commit as 0679's repaired twin:
#   F20A live=1 second=1 never=1
# It reports success for a key it never held, and for a second close of a key
# it already dropped. Inert TODAY -- its one production caller
# (ase_window.tcl:310, inside ase::ui::close, behind that proc's own
# `dict exists $wins` guard) discards the value and no test asserts it -- which
# is precisely what makes it cheap to fix and dangerous to leave: the next
# caller that reads it inherits the lie. Third instance of issue 0652's class
# in three days (0664, 0677, 0679).
set f20_key    {F20A-SWEEP-KEY}
set f20_before [f_regkeys]
cx {ase::session_open $f20_key $statefile}
set f20_live   [cx {ase::session_close $f20_key}]
set f20_second [cx {ase::session_close $f20_key}]
set f20_never  [cx {ase::session_close F20A-NEVER-REGISTERED}]
check "F20a 0691 ase::session_close is a MEASURED witness: 1 for a live key, 0\
 for a SECOND close of the same key, 0 for one it never held -- and the registry\
 is left exactly as this row found it (F18's BEFORE state is downstream)" \
  [list $f20_live $f20_second $f20_never [f_regkeys]] \
  [list 1 0 0 $f20_before]

# F20b: NON-VACUITY -- the honest close still really unregisters. The two
# registry terms are GREEN AT HEAD (the `dict unset` has always worked); the
# accessor term is the registration predicate the GUI layer has never had and
# which the 0691 fix adds beside session_path/session_state, so at HEAD it
# reads NO-PROC. Without this row the fix could be a lookup that forgot to
# unset.
set f20b_ex {NO-PROC}
catch {set f20b_ex [ase::session_exists $f20_key]}
check "F20b 0691 NON-VACUITY: after the honest close the key is really gone --\
 ase::session_exists says 0, session_state reads {} and the registry dict no\
 longer holds it" \
  [list $f20b_ex [cx {ase::session_state $f20_key}] \
        [expr {[dict exists $::ase::sessions $f20_key] ? 1 : 0}]] \
  {0 {} 0}

# --- F18: the BEFORE state, pinned exactly (the non-vacuity control) ---------
if {[auto_execok ngspice] eq {}} {
  puts "SKIPPED: F11-F18/F20 run legs (ngspice not found)"
} else {
  set idoff [ase::run $stoff]
  check "F18 gate off: ngspice exit code 0" [ase::wait $idoff] 0
  set f [open [file join $f_offdir test_nfet_final_ase.spice] r]
  set deckoff [read $f]; close $f
  check "F18 gate off: the deck asks for NO device parameters" \
    [llength [f_cards $deckoff]] 0
  set rawhook [ase::backend_hook ngspice raw_file]
  set rawoff [$rawhook $stoff]
  set namesoff [f_rawnames $rawoff]
  check_true "F18 gate off: the raw is still written" [file isfile $rawoff]
  # exactly ONE device-parameter vector, and it is savecurrents' card-less
  # `i(…[id])` -- this is why "device vectors > 0" is not a valid acceptance
  check "F18 gate off: the ONLY device vector is savecurrents' card-less id" \
    [f_devvecs $namesoff] \
    [list [op_annot::vector M1 id 0]]
  xschem annotate_op $rawoff 0 op
  set rowsoff [f_rows [op_annot::text M1]]
  set f18_blank {}
  foreach lbl {gm gds vgs vth vds} {
    if {[dict exists $rowsoff $lbl] && [dict get $rowsoff $lbl] ne {}} {
      lappend f18_blank $lbl
    }
  }
  check "F18 gate off: gm/gds/vgs/vth/vds all render BLANK (issue 0617)" \
    $f18_blank {}

  # --- F11: ase::netlist with the gate ON primes the op-cards cache ----------
  set f_ondir [file normalize [file join $scratch runon]]
  set ston [ase::state_load $statefile]
  dict set ston rundir $f_ondir
  dict set ston save_op_params 1
  set nlon [ase::netlist $ston]
  set f [open $nlon r]; set nlontext [read $f]; close $f
  set blk [cx {ase::op_cards_for $nlontext}]
  ## ⚠ THE SHAPE OF THE ASK IS THE USER'S SIMULATOR'S ANSWER, NOT A CONSTANT
  ## (issues 1363 / 1364). `ase::op_save_tier` reads the backend's capability
  ## probe: an ngspice whose `show` printer is sound answers `altshow_op_dump 1`
  ## and the deck takes SHAPE d -- two lines inside `.control`, naming no device
  ## anywhere, with the numbers arriving in a `.opinfo` sidecar. An ngspice
  ## without it takes shape c, one `.save @dev[param]` card per parameter per
  ## device. F11/F12/F14/F21 are about the MECHANISM and therefore have to ask
  ## which one ran; F16/F17 are about the END STATE -- six real numbers on the
  ## sheet -- and are asserted the same way on both, which is the whole point of
  ## having the shapes at all.
  ##
  ## MEASURED 2026-09-05: with the user's own registry (ngspice-ver50) this
  ## suite read `6 FAILED (74 passed)` and with a HOME carrying no
  ## `ase_simulators` it read `ALL PASS (80)` -- the same tree, the same commit,
  ## the same binary. A suite that reds because the user's simulator got better
  ## is a defect in the suite; a suite that pins only one shape cannot see the
  ## other one break.
  set f_tier [cx {dict get [ase::op_save_tier $ston] tier}]
  set f_rawhook [ase::backend_hook ngspice raw_file]
  set f_dumpon [::op_annot::opdump_path [$f_rawhook $ston]]
  check_true "F11 the run's deck shape is one this suite knows how to check" \
    [expr {[lsearch -exact {a b c d} $f_tier] >= 0}]
  set blines [split [string trimright $blk "\n"] "\n"]
  check "F11 the cache holds a block whose leader is the `.save all` dot-card" \
    [lindex $blines 0] {.save all}
  check "F11 the block carries one BARE card per descriptor param" \
    [f_cards $blk] $f_expect_vecs_bare

  # --- F12: nothing is lost, added, reordered or deduped on the way in ------
  set deckon [$render $ston $nlontext]
  # the card count rides along so the row cannot pass vacuously with BOTH sides
  # empty (which is exactly the pre-S4 state)
  ## ⚠ THE SECOND TERM IS THE NON-VACUITY HALF ON BOTH ARMS: the CACHE always
  ## holds the six cards, whichever shape the deck then takes, so a row whose
  ## both sides went empty (the pre-S4 state) cannot pass.
  if {$f_tier eq {d}} {
    check "F12 shape d: the deck names NO device and asks the blanket question\
 instead -- `set altshow` plus one redirect to the sidecar the reader derives\
 from the same one proc" \
      [list [f_cards $deckon] \
            [regexp -all -line {^set altshow$} $deckon] \
            [expr {[string first "show all > $f_dumpon" $deckon] >= 0 ? 1 : 0}] \
            [llength [f_cards $blk]]] \
      [list {} 1 1 [llength $f_expect_vecs_bare]]
  } else {
    check "F12 the deck's device cards are EXACTLY the block's device cards" \
      [list [f_cards $deckon] [llength [f_cards $blk]]] \
      [list [f_cards $blk] [llength $f_expect_vecs_bare]]
  }
  check "F12 the deck carries the block's `.save all` leader too (I2/R2)" \
    [regexp -all -line {^\.save all$} $deckon] 1

  # --- F13-F17: the real simulator, the real raw, the real numbers ----------
  set idon [ase::run $ston]
  check "F13 gate on: ngspice exit code 0" [ase::wait $idon] 0
  set rawon [$rawhook $ston]
  check_true "F13 gate on: the raw file EXISTS (spec R5)" [file isfile $rawon]
  set nameson [f_rawnames $rawon]
  set f [open [file join $f_ondir test_nfet_final_ase.spice] r]
  set deckfile [read $f]; close $f
  if {$f_tier eq {d}} {
    ## Shape d emits no card, so "did every card materialise" is the wrong
    ## question; the right one is whether the SIDECAR arrived and covers this
    ## device. The first term is F18's trap said as an assertion: the raw's ONLY
    ## device vector is savecurrents' card-less `i(@dev[id])`, which is exactly
    ## why "device vectors > 0" is not an acceptance anywhere in this file.
    set f14_dev {}
    catch {set f14_dev [string range [op_annot::devpath M1] 1 end]}
    set f14_covered 0
    if {$f14_dev ne {} && [file isfile $f_dumpon]} {
      if {[lsearch -exact [op_annot::opdump_devices $f_dumpon] $f14_dev] >= 0} {
        set f14_covered 1
      }
    }
    check "F14 shape d: the raw carries only savecurrents' card-less id, and\
 the run's device numbers arrive in the sidecar the deck redirected `show` into" \
      [list [f_devvecs $nameson] \
            [expr {[file isfile $f_dumpon] ? 1 : 0}] $f14_covered] \
      [list [list [op_annot::vector M1 id 0]] 1 1]
    check "F14 shape d: and the deck ngspice actually ran names no device\
 either -- row D1 of test_op_dump_altshow asserts that deliberately" \
      [list [f_cards $deckfile] [regexp -all -line {^set altshow$} $deckfile]] \
      [list {} 1]
  } else {
    check "F14 every emitted card materialised: the raw's device vectors are\
 EXACTLY op_annot::vector of the emitted cards" \
      [f_devvecs $nameson] $f_expect_vecs
    check "F14 the deck ngspice actually ran carries those cards" \
      [f_cards $deckfile] $f_expect_vecs_bare
  }
  # I2: the node voltages the pinexpr/annotation rows already had must SURVIVE.
  # They do only because the block carries its own `.save all` leader --
  # measured on this exact committed state (save_all_v 0): block WITH the leader
  # -> 5 node v(); block WITHOUT -> 0.
  check_true "F15 node voltages survive in the same raw (invariant I2)" \
    [expr {[lsearch -exact [f_nodevecs $nameson] {v(d)}] >= 0 &&
           [lsearch -exact [f_nodevecs $nameson] {v(g)}] >= 0}]
  ## ⚠ `xschem annotate_op` AND NOTHING ELSE, DELIBERATELY (issue 1364). This
  ## is the general-purpose verb -- the one 61 committed schematics' launcher
  ## buttons, both `Annotate Operating Point into schematic` menu items and
  ## every carried-across raw go through -- and it is NOT `op_annot::db_attach`.
  ## Until 1364 the blanket dump had exactly one caller, inside db_attach, so on
  ## shape d this line rendered `id` and left `gm gds vgs vth vds` BLANK: issue
  ## 0617 restored, on a run that exited 0 with a perfect raw and a clean log.
  ## Do not "fix" a future red here by routing this line through db_attach --
  ## that would hide the very door the user's own workflow uses.
  xschem annotate_op $rawon 0 op
  set rowson [f_rows [op_annot::text M1]]
  set f16_missing {}
  foreach lbl {id gm gds vgs vth vds} {
    set v {}
    if {[dict exists $rowson $lbl]} { set v [dict get $rowson $lbl] }
    if {![regexp {[0-9]} $v]} { lappend f16_missing $lbl }
  }
  check "F16 op_annot::text M1 renders a REAL NUMBER on all six rows\
 (issue 0617's end state)" $f16_missing {}
  # landmine 2: a wrong device name reads as a converged 0, not as a blank
  set f17_bad {}
  foreach lbl {id gm gds vgs vth vds} {
    set v {}
    if {[dict exists $rowson $lbl]} { set v [dict get $rowson $lbl] }
    if {$v eq {} || $v eq {0} || $v eq {0.0} ||
        [string match -nocase {*nan*} $v] || [string match -nocase {*inf*} $v]} {
      lappend f17_bad [list $lbl $v]
    }
  }
  check "F17 no rendered value is blank, 0, 0.0, nan or inf (landmine 2)" \
    $f17_bad {}

  # --- F21: ISSUE 0929 -- THE USER'S OWN CASE, END TO END --------------------
  # Reported 2026-08-29 on sky130_tests_ase/tb_bandgap with op AND tran both
  # enabled: the run exits 0, "468 device OP save card(s) added to the deck" is
  # echoed, and pressing `6` answers "No operating point results are loaded.
  # These are from a 'tran' run instead." One `write` after the last analysis
  # stored only the transient plot; the operating point was computed and thrown
  # away, so the 468 cards paid for nothing.
  #
  # Every F-row above this one runs an OP-ONLY state, which is why a whole suite
  # of green checks never saw it. This row is the two-analysis case: run it for
  # real, then ask the raw for each plot the way the product does --
  # `xschem raw read <file> op` is what the `6` path calls, and `... tran` is
  # what the waveform viewer calls. BOTH must succeed on ONE file.
  #
  # Term 4 is the one that makes it about the user's complaint rather than about
  # plot counting: the device OP vectors must be in the OPERATING-POINT plot,
  # which is the only place `6` can read them.
  set f21_dir [file normalize [file join $scratch runboth]]
  set f21_st [ase::state_load $statefile]
  dict set f21_st rundir $f21_dir
  set f21_an {}
  foreach a [ase::state_get $f21_st analyses] {
    if {[ase::state_get $a type] eq {tran}} {
      dict set a enabled 1 ; dict set a step 1n ; dict set a stop 100n
    }
    lappend f21_an $a
  }
  dict set f21_st analyses $f21_an
  dict set f21_st save_op_params 1
  ## ⚠ THE FIRST VERSION OF THIS ROW WAS VACUOUS, and the way it was vacuous is
  ## the same shape as the bug. `xschem raw read <file> op` does NOT report
  ## failure through its return code -- on a tran-only raw it prints
  ## `raw_read(): no useful data found` and returns 0 -- and it leaves the
  ## PREVIOUSLY loaded raw in place, so `xschem raw sim_type` answered `op` from
  ## F13-F17's load further up this file. Measured: the row passed on a tree with
  ## the fix reverted. So this version (a) clears the reader before every read,
  ## and (b) leads with a term read off the FILE, which no reader state can fake.
  proc f21_plots {raw} {
    if {[catch {open $raw rb} fh]} { return NO-FILE }
    fconfigure $fh -translation binary
    set head [read $fh 200000] ; close $fh
    set out {}
    foreach ln [split $head "\n"] {
      if {[regexp {^Plotname:\s*(.+?)\s*$} $ln -> nm]} { lappend out $nm }
    }
    return $out
  }
  set f21_id  [ase::run $f21_st]
  set f21_rc  [ase::wait $f21_id]
  set f21_raw [[ase::backend_hook ngspice raw_file] $f21_st]
  set f21_pl  [f21_plots $f21_raw]
  catch {xschem raw clear}
  catch {xschem raw read $f21_raw op}
  set f21_opst NO-READ ; catch {set f21_opst [xschem raw sim_type]}
  set f21_oppt -1      ; catch {set f21_oppt [xschem raw points]}
  catch {xschem raw clear}
  catch {xschem raw read $f21_raw tran}
  set f21_trst NO-READ ; catch {set f21_trst [xschem raw sim_type]}
  catch {xschem raw clear}
  ## 0964: PLOT-AWARE, AND THE ORDER IS NO LONGER OP-FIRST. Device
  ## operating-point requests used to sit at deck level, where a `.save`
  ## applies to EVERY analysis -- so the same numbers were also recorded at
  ## every time point of the transient, where nothing reads them (+74.9 MB and
  ## +4.08 s measured on the user's tb_bandgap). They now go inside `.control`
  ## immediately before an operating point that runs LAST, because ngspice's
  ## save list is sticky forward-only. So the transient is the FIRST plot in
  ## the file now, and this row grew a term: the operating point must still
  ## carry the device numbers, and the transient must no longer carry them.
  set f21_devs   [llength [f_opdevvecs [f_plotvars $f21_raw {Operating Point}]]]
  set f21_trdevs [llength [f_opdevvecs [f_plotvars $f21_raw {Transient Analysis}]]]
  ## ⚠ TIER-AWARE ON ONE TERM ONLY, AND THE SIDECAR TERM IS ITS MIRROR. Shape c
  ## puts the device numbers in the operating-point PLOT; shape d puts them in
  ## the `.opinfo` sidecar and the plot carries none. Both are correct runs, and
  ## the thing this row exists for -- the operating point survives beside the
  ## transient in ONE file, and the device numbers are not repeated at every
  ## timepoint -- is asserted identically on both. The sidecar term is what
  ## stops shape d's arm passing on a run that produced nothing at all.
  set f21_tier [cx {dict get [ase::op_save_tier $f21_st] tier}]
  set f21_side [expr {[file isfile [::op_annot::opdump_path $f21_raw]] ? 1 : 0}]
  check "F21 0929/0964 op+tran in ONE deck: the raw carries BOTH plots, `6`'s\
 reader finds the operating-point one, the device OP numbers are where this\
 deck shape puts them, and they are NOT repeated at every timepoint of the\
 transient" \
    [list $f21_rc $f21_pl $f21_opst $f21_oppt $f21_trst \
          [expr {$f21_devs > 0 ? 1 : 0}] $f21_trdevs $f21_side] \
    [list 0 {{Transient Analysis} {Operating Point}} op 1 tran \
          [expr {$f21_tier eq {d} ? 0 : 1}] 0 \
          [expr {$f21_tier eq {d} ? 1 : 0}]]
  if {$f21_pl ne {{Transient Analysis} {Operating Point}}} {
    puts "  F21 plots in $f21_raw: $f21_pl"
  }

  # --- F20: invariant I4 -- the overlay never modifies the schematic ---------
  check "F20 the design buffer is still unmodified" [xschem get modified] 0
  set f [open $schfile rb]; set f20_sch_after [read $f]; close $f
  check_true "F20 the committed .sch is byte-unchanged" \
    [expr {$f20_sch_before eq $f20_sch_after}]
  check "F20 no autosave backup appeared beside the committed cell" \
    [expr {$f20_bak_before || ![file exists $f20_bak]}] 1
}

} bigerr]} {
  puts "UNEXPECTED ERROR: $bigerr"
  incr fail
}

# --- verdict -----------------------------------------------------------------
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
