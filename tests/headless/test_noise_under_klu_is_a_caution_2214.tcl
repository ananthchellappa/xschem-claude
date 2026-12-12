# Issue 2214 (item WA of the twelfth round, second batch; the card `caution`): A NOISE
# ANALYSIS UNDER THE KLU SOLVER IS A CAUTION, NOT A REFUSAL.
#
# What a designer saw: with `klu` ticked in Simulation > Options... and a noise analysis
# ticked, Netlist and Run was refused before the simulator started (`ase: the noise
# analysis cannot run: ngspice does not support noise analysis under the KLU solver`).
# That is true of stock ngspice 45.2 and not of a newer build, which runs the analysis
# under KLU with the figures it gives under sparse (the look the issue's file names).
# Now the check (the arm `noise_klu` of ase::needs_eval) answers a caution: the run goes
# on with one line in the Command window that is true of both simulators; where the
# simulator refuses, the run fails with the simulator's own sentence.
# Pole-zero under KLU is refused by both simulators: that check stays a refusal.
#
#   WA2214-K1  the check's answer for a noise row with `klu` among the bench's options: a
#              caution with its sentence and its fix; with `klu` 0 or absent: nothing;
#              pole-zero with `klu`: still a refusal
#   WA2214-K2  a run of a bench with noise ticked and `klu` ticked (the stand-in
#              simulator): the run starts, its deck holds the option and the noise line,
#              the caution is said once, the old refusal is not said
#   WA2214-K4  what the Choose Analyses form says of the noise row after that run: the
#              caution, with the sentence and its fix
#   WA2214-K3  the same bench with pole-zero ticked too: the run is refused before the
#              simulator starts, as before, with the pole-zero sentence
#
# Both arms; no row needs the session log.
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_noise_under_klu_is_a_caution_2214
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH noiseklu2214
source [file join $here run_doors_fixture_2122.tcl]

if {[catch {

set WHY {stock ngspice 45.2 refuses a noise analysis under the KLU solver; ASE-L does not hold the run back for it}
set FIX {if the run fails at the noise analysis, select the `sparse` solver}
set NOISE {type noise enabled 1 out v(out) insrc V1 sweep dec points 4 start 1k stop 100k}
set PZ {type pz enabled 1 inp lp inn 0 outp out outn 0}

## ── WA2214-K1: the check's answer ─────────────────────────────────────────────────────
## A netlist of three devices (a source that carries `ac`, a divider of two resistors), as
## the checks read it: nothing here depends on the bench of the fixture.
set NL "** test\nV1 lp 0 1 ac 1\nR1 lp out 1k\nR2 out 0 1k\n.end\n"
proc t_pc {analyses opts} {
  set st [ase::state_default]
  dict set st analyses $analyses
  dict set st options $opts
  return [ase::analysis_precheck ngspice $st [ase::netlist_facts $::NL]]
}
## the rows of one check id in a precheck's answer for an analysis
proc t_rows {pc ty id} {
  set o {}
  if {![dict exists $pc $ty]} { return $o }
  foreach r [dict get $pc $ty] { if {[lindex $r 0] eq $id} { lappend o [lrange $r 1 3] } }
  return $o
}
set pk  [t_pc [list $NOISE] {{name klu value 1}}]
set pk0 [t_pc [list $NOISE] {{name klu value 0}}]
set pn  [t_pc [list $NOISE] {}]
set pz  [t_pc [list $PZ] {{name klu value 1}}]
set zr [t_rows $pz pz pz_klu]
check "WA2214-K1 the check of a noise analysis with `klu` among the bench's options answers\
 a caution, with a sentence that names stock ngspice and a fix that names the `sparse`\
 solver; with `klu` 0 and with no `klu` it answers nothing; the check of a pole-zero\
 analysis with `klu` still answers a refusal (the noise check with klu; with klu 0; with\
 no klu; the pole-zero check's verdict; rows of it)" \
  [list [t_rows $pk noise noise_klu] [t_rows $pk0 noise noise_klu] [t_rows $pn noise noise_klu] \
        [lindex [lindex $zr 0] 0] [llength $zr]] \
  [list [list [list caution $WHY $FIX]] {} {} fatal 1]

## ── WA2214-K2, K3: a run ──────────────────────────────────────────────────────────────
## The fixture's bench with a source that carries `ac` and a divider (a file of this
## suite's scratch folder), noise ticked alone, `klu` ticked.
t_wr $SCH "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=\"1 ac 1\"}\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=LP}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\nC {devices/lab_pin} 100 -30 0 0 {name=l3 lab=LP}\nC {devices/lab_pin} 100 30 0 0 {name=l4 lab=OUT}\nC {devices/res} 200 0 0 0 {name=R2 value=1k}\nC {devices/lab_pin} 200 -30 0 0 {name=l5 lab=OUT}\nC {devices/lab_pin} 200 30 0 0 {name=l6 lab=0}\n"
if {$HAVEX} { t_windows ; catch {xschem new_schematic switch $cv} }
xschem load $SCH
proc t_bench {analyses} {
  set st [ase::session_state $::gkey]
  dict set st analyses $analyses
  dict set st options {{name klu value 1}}
  dict set st outputs {}
  ase::session_update $::gkey $st
}
t_bench [list $NOISE]
t_said_on
set t0 [t_tally]
set r [t_ans ase::ui::do_run $gkey]
set started [t_until {expr {[lindex [t_tally] 1] - [lindex $::t0 1] >= 1}} 30000]
t_until {expr {![t_running]}} 60000 ; t_settle 500
if {$HAVEX} { t_until {expr {!$::ase::ui::kbdback}} 8000 ; t_settle 500 }
set deck [t_rd [file join $RUND bench_ase.spice]]
set k2 [list [string match RAISED:* $r] $started [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] \
             [regexp -all -line -nocase {^\.options\s+klu\s*$} $deck] [regexp -all -line -nocase {^\s*noise\s+v\(out\)\s+v1\s} $deck] \
             [t_said_n "ase: the noise analysis: $WHY. Fix: $FIX"] [t_said_n {*cannot run*}] \
             [t_said_n {*does not support noise analysis under the KLU solver*}]]
puts "say: WA2214-K2 said about noise: [lsearch -all -inline -glob $::T_SAID {*noise*}]"
check "WA2214-K2 Netlist and Run of a bench with a noise analysis ticked and `klu` among\
 its options: the run is not refused; the simulator is handed one deck, which holds the\
 option and the noise line; the caution is said once, in the words that are true of both\
 simulators, and no refusal is said (the door raised; the simulator was started; decks;\
 `.options klu` lines in the deck; noise lines in it; the caution's line; lines that say\
 `cannot run`; the old refusal's words)" $k2 {0 1 1 1 1 1 0 0}

## ── WA2214-K4: what the Choose Analyses form says of the noise row ────────────────────
## The form's line for a row is ase::precheck_banner's answer, worded by
## ase::precheck_banner_text (the form's own two procs; no window is needed to ask them).
set bn [t_ans ase::precheck_banner ngspice [ase::session_state $gkey] noise $NOISE]
set bstate {} ; catch {set bstate [dict get $bn state]}
set btext [t_ans ase::precheck_banner_text $bn]
puts "say: WA2214-K4 the form's line: $btext"
check "WA2214-K4 after that run the Choose Analyses form's line for the noise row is a\
 caution, not a refusal, and holds the sentence and its fix (the line's state; it holds\
 the sentence and the fix; it holds the old refusal's words)" \
  [list $bstate [expr {[string first "$WHY. Fix: $FIX" $btext] >= 0}] \
        [string match {*does not support noise analysis under the KLU solver*} $btext]] {caution 1 0}

t_bench [list $NOISE $PZ]
set ::T_SAID {}
set t0 [t_tally]
if {$HAVEX} { catch {xschem new_schematic switch $cv} }
set r [t_ans ase::ui::do_run $gkey]
t_settle 800
t_until {expr {![t_running]}} 60000
set k3 [list [string match RAISED:* $r] [expr {[lindex [t_tally] 1] - [lindex $t0 1]}] \
             [expr {[t_said_n {ase: the pz analysis cannot run: *KLU*}] >= 1}] [t_said_n {*the noise analysis cannot run*}]]
puts "say: WA2214-K3 said: [lsearch -all -inline -glob $::T_SAID {*cannot run*}]"
check "WA2214-K3 the same bench with a pole-zero analysis ticked too: the run is refused\
 before the simulator starts, as before, for the pole-zero analysis and not for the\
 noise one (the door raised; decks the simulator was handed; the pole-zero refusal is\
 said; lines that refuse the noise analysis)" $k3 {0 0 1 0}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  catch {puts $::errorInfo}
  incr fail
}
catch {file delete $SLOWRUN}
if {[llength $::BG]} { puts "FAIL: background errors: $::BG : FAIL" ; incr fail }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
