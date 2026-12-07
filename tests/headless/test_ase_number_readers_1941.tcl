# test_ase_number_readers_1941.tcl -- issue 1941: the numbers of a Monte Carlo
# distribution and the co-simulation supply read their digits as decimal, with
# the reader the forms use since issue 1931; the Tran form refuses a negative
# stop time before a deck is written.
#
# The user's answers of 2026-12-06 (late evening): "Both read their digits as
# decimal, as the forms now do" (the card: `010` is 8 in a distribution, `08`
# is not taken by the supply) and "The form refuses a negative stop time" (with
# a sentence of its own in the form's status line, the field named, before a
# deck is written).
#
#   MD  a distribution of a campaign axis: ase::mc_draw, read through the
#       campaign (ase::campaign_axis_values, ase::campaign_refusals: the
#       sentence the axis form shows). Zeros in front, the sample count, what is
#       refused, and the samples of the build before for every spec that has no
#       zero in front (a campaign saved before this issue draws what it drew).
#   CS  the co-simulation's digital supply: ase::cosim_supply, the cards the
#       default bridges carry, the sentence for a supply that was given and
#       passed over, and what the simulator on PATH reads for the text.
#   TR  the Tran form's gate, ase::analysis_emit_check: a stop time and a time
#       step must be above zero, a maximum step not negative, a start time
#       before the stop time; what stays taken; the run's gate and the two
#       doors behind it (ase::run_deck, the export for an optimizer) before a
#       deck; the committed states; the
#       simulator on PATH for every card (`skip:` with no ngspice on PATH).
#   TF  on a display: the Tran form (the sentence in its status line, its
#       width, OK in view, the state, the next OK with the cure, Enable off);
#       the session window at the run's doors for a state that holds a refused
#       row (the sentence over the status bar, said once in the Command
#       window, no deck); the Samples field of the Campaign Axis form.
#       `skip:` without a display.
#
# Runs on both arms. NO ROW WAITS A FIXED TIME: the form rows poll with a bound.
set ::autosave_backup 0
set fail 0
set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc check_true {name cond} { check $name [expr {$cond ? 1 : 0}] 1 }
proc pcall {script} {
  if {[catch {uplevel 1 $script} r]} { return "ERR:$r" }
  return $r
}

set no_recent_files 1
set here    [file normalize [file dirname [info script]]]
set repo    [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch asenum1941]

# the session's notices, as the user reads them in the log: {tag line} each
set ::said {}
if {[info commands ::ciw_echo] ne {}} { rename ::ciw_echo ::ciw_echo_orig_1941 }
proc ::ciw_echo {line {tag {}}} { lappend ::said [list $tag $line] }
proc said_like {pat} {
  set o {}
  foreach e $::said { if {[string match $pat [lindex $e 1]]} { lappend o [lindex $e 1] } }
  return $o
}

if {[catch {

set sim [pcall {ase::default_simulator}]

# ============================================================================
# MD* -- a Monte Carlo distribution
# ============================================================================
# three samples of `spec` (a list of key and value) with seed 1, or ERR:...
proc draw {args} { pcall {ase::mc_draw [dict create {*}$args] 3 1} }
check "MD1 a mean typed with zeros in front is decimal: 010 and 0010 draw what a mean of 10 draws, and 08 what a mean of 8 draws (010 drew around 8 with no word, and 08 was 'no number')" \
  [list [expr {[draw dist normal mean 010 sigma 1] eq [draw dist normal mean 10 sigma 1]}] \
        [expr {[draw dist normal mean 0010 sigma 1] eq [draw dist normal mean 10 sigma 1]}] \
        [expr {[draw dist normal mean 08 sigma 1] eq [draw dist normal mean 8 sigma 1]}] \
        [draw dist normal mean 010 sigma 1]] \
  {1 1 1 {8.6258 10.5942 7.62177}}
check "MD2 ...the same for every number of every distribution: sigma, min, max, nom and delta" \
  [list [expr {[draw dist normal mean 10 sigma 08] eq [draw dist normal mean 10 sigma 8]}] \
        [expr {[draw dist uniform min 010 max 12] eq [draw dist uniform min 10 max 12]}] \
        [expr {[draw dist uniform min 08 max 012] eq [draw dist uniform min 8 max 12]}] \
        [expr {[draw dist bounded nom 010 delta 1] eq [draw dist bounded nom 10 delta 1]}] \
        [expr {[draw dist bounded nom 100 delta 010] eq [draw dist bounded nom 100 delta 10]}] \
        [draw dist bounded nom 08 delta 01] [draw dist uniform min 010 max 12]] \
  {1 1 1 1 1 {7 9 9} {10.767 11.0388 11.6619}}
check "MD3 the sample count is decimal too: 010 gives ten samples and 08 eight (010 gave eight, 08 was refused); a count of 0, a minus, a point or another base is no count" \
  [lmap n {3 03 010 08 +3 { 3 } 0 00 -3 3.0 0x10 0o17 abc {}} {
     set r [pcall {ase::mc_draw [dict create dist uniform min 0 max 1] $n 1}]
     expr {[string match ERR:* $r] ? $r : [llength $r]}
   }] \
  [list 3 3 10 8 3 3 {*}[lrepeat 8 {ERR:ase: a distribution needs a positive sample count}]]
# the axis as the Campaign form stores it, and what the campaign says about it
proc axis_says {args} {
  set st [ase::state_default]
  dict set st sweep [dict create enabled 1 seed 1 \
    axes [list [dict create kind temp draw [dict create {*}$args]]]]
  set o {}
  foreach r [pcall {ase::campaign_refusals $::sim $st}] {
    if {[lindex $r 0] in {baddraw novalues}} { lappend o [lindex $r 2] }
  }
  set p [pcall {ase::campaign_points $st}]
  return [list [expr {[string match ERR:* $p] ? {-} : [llength $p]}] $o]
}
check "MD4 through the campaign, as the axis form reads it: a draw of 010 samples around a mean of 010 is a campaign of ten points with no refusal" \
  [axis_says dist normal mean 010 sigma 01 n 010] {10 {}}
check "MD5 ...and what the forms refuse is refused here, in the sentence the axis form shows: a spelling of another base (0x10 drew around 16, 0b11 around 3), inf and 1e400 (they drew 'inf inf inf'), nan, a suffix, a word" \
  [lmap v {0x10 0o17 0b11 inf nan 1e400 10k abc} { axis_says dist normal mean $v sigma 1 n 3 }] \
  [lrepeat 8 {- {{axis 'temp' cannot be sampled: distribution 'normal' needs a number for 'mean'}}}]
check "MD6 a campaign saved before this issue draws what it drew: the samples of the build before (seed 1, three samples) for every spec with no zero in front, a point at either end, an exponent, a sign and blanks around the number among them" \
  [list [draw dist normal mean 10 sigma 1] [draw dist normal mean 10.0 sigma 1] [draw dist normal mean 1e1 sigma 1] \
        [draw dist normal mean +10 sigma 1] [draw dist normal mean { 10 } sigma 1] [draw dist normal mean 5. sigma 1] \
        [draw dist normal mean .5 sigma 1] [draw dist normal mean 08.5 sigma 1] [draw dist normal mean 10 sigma 0.08] \
        [draw dist normal mean -10 sigma 1] [draw dist uniform min 8 max 12] [draw dist bounded nom 10 delta 1]] \
  [list {8.6258 10.5942 7.62177} {8.6258 10.5942 7.62177} {8.6258 10.5942 7.62177} \
        {8.6258 10.5942 7.62177} {8.6258 10.5942 7.62177} {3.6258 5.59425 2.62177} \
        {-0.874203 1.09425 -1.87823} {7.1258 9.09425 6.12177} {9.89006 10.0475 9.80974} \
        {-11.3742 -9.40575 -12.3782} {9.53401 10.0777 11.3239} {9 11 11}]
# a state with a draw axis, written to a file and read back, as a saved campaign is
set mst [ase::state_default]
dict set mst design {lib aselib cell num1941 view schematic}
dict set mst sweep [dict create enabled 1 seed 7 axes [list \
  [dict create kind temp draw [dict create dist normal mean 27 sigma 5 n 4]] \
  [dict create kind var name vdd draw [dict create dist uniform min 1.7 max 1.9 n 2]]]]
set mfile [file join $scratch saved.state]
check "MD7 ...and a saved state with two draw axes, read back from its file, has the points of the build before (seed 7: four temperatures around 27, two supplies between 1.7 and 1.9)" \
  [pcall {ase::state_save $mfile $mst ; ase::campaign_points [ase::state_load $mfile]}] \
  {{24.1398 1.82749} {24.1398 1.87883} {27.1597 1.82749} {27.1597 1.87883} {25.1672 1.82749} {25.1672 1.87883} {30.9988 1.82749} {30.9988 1.87883}}

# ============================================================================
# CS* -- the co-simulation's supply
# ============================================================================
proc cst {vs {vars {}}} {
  set c {}
  if {$vs ne {-}} { set c [dict create vsupply $vs] }
  return [dict create cosim $c variables $vars]
}
check "CS1 a supply typed 08 is taken, as typed (it was passed over and the default 1.8 answered with no word), and so are 010, 08.5 and a design variable VDD of 08" \
  [list [pcall {ase::cosim_supply [cst 08]}] [pcall {ase::cosim_supply [cst 010]}] [pcall {ase::cosim_supply [cst 08.5]}] \
        [pcall {ase::cosim_supply [cst - {{name VDD value 08}}]}] [pcall {ase::cosim_supply [cst 3.3]}] [pcall {ase::cosim_supply [cst -]}]] \
  {08 010 08.5 08 3.3 1.8}
set br [pcall {ase::cosim_default_bridges [cst 08]}]
check "CS2 ...and the default bridges carry that text, as a form's value goes to the deck: the thresholds are written from 08 and the high level is 08" \
  [list [regexp {in_low = '0\.9 \* 08 / 2'} [lindex $br 0]] [regexp {in_high = '1\.1 \* 08 / 2'} [lindex $br 0]] \
        [regexp {out_high = 08 } [lindex $br 1]]] {1 1 1}
check "CS3 what the forms refuse is not a supply: 0x10, inf, nan and 1e400 (they went into the model cards as text) are passed over, and the next source answers: a design variable named VDD, else 1.8" \
  [list [lmap v {0x10 inf nan 1e400 3.3V abc} { pcall {ase::cosim_supply [cst $v]} }] \
        [pcall {ase::cosim_supply [cst 0x10 {{name vdd value 5}}]}] [pcall {ase::cosim_supply [cst - {{name VDD value 0x10}}]}]] \
  {{1.8 1.8 1.8 1.8 1.8 1.8} 5 1.8}
check "CS4 ...with a sentence that names the text, where it stands (the state file's line, which no form edits, or the design variable), the supply the bridges get and a cure the user can follow in a form (Variables > Edit...); no sentence for a supply that is taken or for a state that gives none" \
  [list [pcall {ase::cosim_supply_note [cst 0x10 {{name vdd value 5}}]}] \
        [pcall {ase::cosim_supply_note [cst - {{name VDD value 3.3V}}]}] \
        [pcall {ase::cosim_supply_note [cst 08]}] [pcall {ase::cosim_supply_note [cst -]}] \
        [pcall {ase::cosim_supply_note [cst - {{name VDD value 3.3}}]}] [pcall {ase::cosim_supply_note [cst 1.8 {{name VDD value abc}}]}]] \
  [list "ASE: the co-simulation supply '0x10' cannot be read as a number, so the default bridge models use 5 V. It is the `vsupply` of the line `cosim` in this bench's .state file, which no form edits: write a plain number such as 3.3 there, or take `vsupply` out and give the bench a design variable named VDD (Variables > Edit\u2026)." \
        "ASE: the design variable VDD holds '3.3V', which cannot be read as a plain number, so the default bridge models of the co-simulation use 1.8 V. Give VDD a plain number such as 3.3 (Variables > Edit\u2026)." \
        {} {} {} {}]
# through the deck: a netlist with one co-simulation model, rendered twice
set render [pcall {ase::backend_hook $sim render_deck}]
set cnl "* issue 1941\nvdd vdd 0 dc 1.8\na1 \[ a \] \[ q \] counter\nr1 a 0 1k\n.model counter d_cosim simulation=\"./counter.so\" delay=0\n.GLOBAL GND\n.end\n"
proc cdeck {vs} {
  set st [ase::state_default]
  dict set st design {lib aselib cell num1941 view schematic}
  dict set st rundir $::scratch
  dict set st analyses {{type op enabled 0} {type dc enabled 0} {type ac enabled 0} {type tran enabled 1 step 1n stop 1u}}
  dict set st cosim [dict create vsupply $vs build never trace 0 attach 0]
  if {[catch {$::render $st $::cnl} d]} { return "ERR:$d" }
  set o {}
  foreach l [split $d \n] { if {[regexp {out_high = (\S+)} $l -> h]} { lappend o $h } }
  return $o
}
set ::said {}
set d1 [cdeck 08] ; set s1 [llength [said_like {*co-simulation supply*}]]
set d2 [cdeck 0x10] ; set d3 [cdeck 0x10]
check "CS5 the deck of a co-simulation: with a supply of 08 the bridge's high level is 08 and nothing is said; with 0x10 it is the default 1.8, and the session's log says the sentence once for the two decks rendered" \
  [list $d1 $s1 $d2 $d3 [said_like {*co-simulation supply*}]] \
  [list 08 0 1.8 1.8 [list "ASE: the co-simulation supply '0x10' cannot be read as a number, so the default bridge models use 1.8 V. It is the `vsupply` of the line `cosim` in this bench's .state file, which no form edits: write a plain number such as 3.3 there, or take `vsupply` out and give the bench a design variable named VDD (Variables > Edit\u2026)."]]

set ng [auto_execok ngspice]
set to [auto_execok timeout]
# run a deck on the simulator on PATH: its output, bounded
proc ngrun {name text} {
  set deck [file join $::scratch $name.cir]
  set f [open $deck w] ; puts $f $text ; close $f
  set o {}
  catch {exec {*}$::to 120 {*}$::ng -b $deck </dev/null 2>@1} o
  return $o
}
if {$ng eq {} || $to eq {}} {
  puts "skip: CS6 -- no ngspice (or no timeout) on PATH: what the simulator reads for a supply of 08 in a bridge's expression is not read back"
} else {
  set o [ngrun sup "* issue 1941: the supply as the bridges carry it\nv1 n1 0 dc 08\nr1 n1 0 1k\nv2 n2 0 dc '0.9 * 08 / 2'\nr2 n2 0 1k\n.control\nop\nprint v(n1) v(n2)\n.endc\n.end"]
  set a {} ; set b {}
  regexp {v\(n1\) = (\S+)} $o -> a ; regexp {v\(n2\) = (\S+)} $o -> b
  check "CS6 the simulator on PATH reads the text as ASE-L does: 08 is 8 and '0.9 * 08 / 2' is 3.6" \
    [list [expr {[string is double -strict $a] ? [format %.6g $a] : "NO VALUE: [string range $o end-200 end]"}] \
          [expr {[string is double -strict $b] ? [format %.6g $b] : {NO VALUE}}]] {8 3.6}
}

# ============================================================================
# TR* -- the Tran form's gate
# ============================================================================
# the form's status line for a tran row with these fields, one sentence per
# offence; {} when the row is taken
proc tgate {args} {
  set row [dict create type tran enabled 1 step 10n stop 10u {*}$args]
  set o {}
  foreach off [pcall {ase::analysis_emit_check $::sim $row}] {
    lappend o [dict get [ase::analysis_refusal_frames tran [lindex $off 2]] status]
  }
  return $o
}
check "TR1 a negative stop time is refused, in a sentence of its own that names the field and what it must be (-007.50u was taken, stored and written to the deck as `tran 10n -007.50u`)" \
  [list [tgate stop -007.50u] [tgate stop -1]] \
  [list [list "This tran analysis needs 'Stop time (s)' to be above 0, and '-007.50u' is not."] \
        [list "This tran analysis needs 'Stop time (s)' to be above 0, and '-1' is not."]]
check "TR2 ...and so are its siblings the simulator stops on: a stop time of zero, a time step of zero, a negative time step" \
  [list [tgate stop 0] [tgate stop 0.0u] [tgate step 0] [tgate step -10n]] \
  [list [list "This tran analysis needs 'Stop time (s)' to be above 0, and '0' is not."] \
        [list "This tran analysis needs 'Stop time (s)' to be above 0, and '0.0u' is not."] \
        [list "This tran analysis needs 'Time step (s)' to be above 0, and '0' is not."] \
        [list "This tran analysis needs 'Time step (s)' to be above 0, and '-10n' is not."]]
check "TR3 a negative maximum time step is refused (the run ended with 'Timestep too small'); a maximum step of zero is taken, as the simulator takes it for none" \
  [list [tgate tmax -1n] [tgate tmax 0]] \
  [list [list "This tran analysis needs 'Maximum time step (s)' to be at least 0."] {}]
check "TR4 a start time at or after the stop time is refused; one before it is taken, and so is a negative one (the simulator starts at zero for it)" \
  [list [tgate tstart 20u] [tgate tstart 10u] [tgate tstart 010u] [tgate tstart 5u] [tgate tstart 0] [tgate tstart -1u]] \
  [list [list "This tran analysis needs 'Start time (s)' to be before 'Stop time (s)'."] \
        [list "This tran analysis needs 'Start time (s)' to be before 'Stop time (s)'."] \
        [list "This tran analysis needs 'Start time (s)' to be before 'Stop time (s)'."] {} {} {}]
check "TR4 ...and the start and the stop are compared as decimals: 0.3u and 300n are one number in either order (as doubles they differ in the last place: Start 0.3u with Stop 300n was taken, and the simulator does not end on that card), and so are 1e-6 and 1u, 1000n and 1u; a start one part in a thousand below the stop is taken" \
  [list [tgate stop 300n tstart 0.3u] [tgate stop 0.3u tstart 300n] [tgate stop 1u tstart 1e-6] [tgate stop 1000n tstart 1u] \
        [tgate stop 300n tstart 299.7n] [lmap {a b} {3e-7 2.9999999999999997e-7 1 2 2 1 0 -0.0} { pcall {ase::si_cmp $a $b} }]] \
  [list [list "This tran analysis needs 'Start time (s)' to be before 'Stop time (s)'."] \
        [list "This tran analysis needs 'Start time (s)' to be before 'Stop time (s)'."] \
        [list "This tran analysis needs 'Start time (s)' to be before 'Stop time (s)'."] \
        [list "This tran analysis needs 'Start time (s)' to be before 'Stop time (s)'."] {} {0 -1 1 0}]
check "TR5 every offence of a row is said, each for its own field, and a stop time that is no number keeps the form's sentence for it (the start time is then not judged against it)" \
  [list [tgate step 0 stop -1 tstart 3 tmax -2] [tgate stop abc tstart 5u]] \
  [list [list "This tran analysis needs 'Time step (s)' to be above 0, and '0' is not." \
              "This tran analysis needs 'Stop time (s)' to be above 0, and '-1' is not." \
              "This tran analysis needs 'Start time (s)' to be before 'Stop time (s)'." \
              "This tran analysis needs 'Maximum time step (s)' to be at least 0."] \
        [list "This tran analysis cannot read 'abc' as a number for 'Stop time (s)'."]]
check "TR6 what is taken stays taken: the smallest values, a step above the stop time, a maximum step above the stop time, suffixes and zeros in front; and a sweep of another analysis that goes down (a dc stop of -1.8 with a step of -0.01) is no offence" \
  [list [tgate] [tgate stop 1e-15 step 1e-18] [tgate step 20u] [tgate tmax 20u] [tgate stop 010u step 01n] \
        [pcall {ase::analysis_emit_check $sim {type dc enabled 1 source v1 start 0 stop -1.8 step -0.01}}]] \
  {{} {} {} {} {} {}}

# before a deck is written: the run's own gate, and the renderer
set tnl "* issue 1941\nv1 a 0 dc 1\nr1 a 0 1k\n.GLOBAL GND\n.end\n"
proc tstate {args} {
  set st [ase::state_default]
  dict set st design {lib aselib cell num1941 view schematic}
  dict set st rundir $::scratch
  dict set st analyses [list {type op enabled 0} {type dc enabled 0} {type ac enabled 0} \
    [dict create type tran enabled 1 step 10n stop 10u {*}$args]]
  return $st
}
set ::said {}
set pg [pcall {ase::preflight_gate [tstate stop -5u] $tnl}]
check "TR7 a state that holds a negative stop time (a file written by hand, or before this issue) is refused by the run's gate before a deck is written, and the session's log says the sentence" \
  [list [lindex $pg 0] [said_like {*Stop time*}]] \
  [list emit_incomplete [list "ase: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not"]]
set ::said {}
set pg [pcall {ase::preflight_gate [tstate] $tnl}]
set rd [pcall {$render [tstate] $tnl}]
check "TR7 ...while the same state with a stop time of 10u passes that gate with no word, and its deck carries the card `tran 10n 10u`" \
  [list [lindex $pg 0] [said_like {*Stop time*}] [regexp -line {^tran 10n 10u$} $rd]] {{} {} 1}

# the run's door itself: ase::run_deck on a state in a run directory of its own.
# {raised, the first line of what it raised, the files of the run directory}
proc trun_door {tag stop} {
  set rd [file join $::scratch door_$tag]
  file delete -force $rd ; file mkdir $rd
  set nf [file join $rd bench.spice]
  set f [open $nf w] ; puts -nonewline $f $::tnl ; close $f
  set st [tstate stop $stop]
  dict set st rundir $rd
  set rc [catch {ase::run_deck $st $nf} r]
  return [list $rc [lindex [split $r \n] 0] [lsort [lmap x [glob -nocomplain -directory $rd *] {file tail $x}]]]
}
set ::said {}
check "TR7 ...and the run stops there: Netlist and Run's door (ase::run_deck) raises with the sentence and leaves the run directory as it was, with no deck in it (it said 'Nothing was generated: no deck, no raw, no log', then wrote the deck and started the simulator)" \
  [trun_door neg -5u] \
  [list 1 "ase: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not" bench.spice]
# what the door keeps: the bounds of the Tran form, and nothing else
proc door {row} { lmap o [pcall {ase::analysis_door_offences $::sim $row}] { lindex $o 0 } }
check "TR7 ...the door keeps exactly the bounds of the Tran form: a stop time or a step at or below zero, a negative maximum step, a start at or after the stop; no other offence of any row is one of them" \
  [list [door {type tran enabled 1 step 10n stop -5u}] [door {type tran enabled 1 step 0 stop 5u}] \
        [door {type tran enabled 1 step 10n stop 5u tmax -1n}] [door {type tran enabled 1 step 10n stop 5u tstart 5u}] \
        [door {type tran enabled 1 step 10n stop abc}] [door {type tran enabled 1 step 10n}] [door {type tran enabled 1 step 10n stop 10s}] \
        [door {type noise enabled 1 out v(a) insrc v1 sweep dec points 0 start 1 stop 1k}] \
        [door {type sens enabled 1 out v(a) mode ac sweep dec points 0 start 1k stop 10k}] \
        [door {type noise enabled 1 out v(a) insrc v1 sweep dec points 10 start 1k stop 10k contributors 1 ptssum 0}]] \
  {notabove notabove notbelow notbefore {} {} {} {} {} {}}
# every other offence: the gate's answer, handed back, so the run goes on as it did
proc handed_back {rows} {
  set st [tstate]
  dict set st analyses [concat [list {type op enabled 0}] $rows]
  set g [pcall {ase::preflight_gate $st $::tnl}]
  return [list [lindex $g 0] [expr {[pcall {ase::preflight_kept $st $g}] eq $g}]]
}
check "TR7 ...an offence that is no such bound is handed back as the gate answered it, so that run goes on as it did before this issue: a stop time of 10s (no number to the forms' reader, a time to the simulator: the user's to decide, issue 1941 Open 1), and every older lower bound, which the forms still refuse: a noise or sens sweep of 0 points and a noise report every 0 points (the simulator RUNS the last two to a result: stopping them here was a defect of this issue's first cut)" \
  [list [handed_back {{type tran enabled 1 step 10n stop 10s}}] \
        [handed_back {{type noise enabled 1 out v(a) insrc v1 sweep dec points 0 start 1 stop 1k}}] \
        [handed_back {{type sens enabled 1 out v(a) mode ac sweep dec points 0 start 1k stop 10k}}] \
        [handed_back {{type noise enabled 1 out v(a) insrc v1 sweep dec points 10 start 1k stop 10k contributors 1 ptssum 0}}]] \
  {{emit_incomplete 1} {emit_incomplete 1} {emit_incomplete 1} {emit_incomplete 1}}
check "TR7 ...and the forms' own answer for those older bounds is what it was (they refuse at OK)" \
  [list [lmap o [pcall {ase::analysis_emit_check $sim {type sens enabled 1 out v(a) mode ac sweep dec points 0 start 1k stop 10k}}] { lindex $o 0 }] \
        [lmap o [pcall {ase::analysis_emit_check $sim {type noise enabled 1 out v(a) insrc v1 sweep dec points 10 start 1k stop 10k contributors 1 ptssum 0}}] { lindex $o 0 }]] \
  {belowmin belowmin}
# what the window puts in view for what the door raised, and for any other text
set kraise [pcall {ase::preflight_kept [tstate stop -5u] [ase::preflight_gate [tstate stop -5u] $tnl]}]
check "TR7 ...the sentence for the window the user pressed in says what is wrong, that nothing ran so what is shown is the last run's, and where to cure it; any other failure of a run gets none" \
  [list [pcall {ase::preflight_kept_why [string range $kraise 4 end]}] [pcall {ase::preflight_kept_why "Export failed: [string range $kraise 4 end]"}] \
        [pcall {ase::preflight_kept_why {ase: something else}}] [pcall {ase::preflight_kept_why {}}]] \
  [list "Not run: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not. Nothing was written or started, so the log, the plots and the values shown are still those of the last run. Correct it in Analyses > Choose\u2026" \
        "Not run: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not. Nothing was written or started, so the log, the plots and the values shown are still those of the last run. Correct it in Analyses > Choose\u2026" {} {}]
check "TR7 ...with words true at each door: the export's door says Not exported and nothing about a run, and a bench that was never run is not told of a last run" \
  [list [pcall {ase::preflight_kept_why [string range $kraise 4 end] export}] [pcall {ase::preflight_kept_why [string range $kraise 4 end] run 0}]] \
  [list "Not exported: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not. Nothing was written. Correct it in Analyses > Choose\u2026" \
        "Not run: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not. Nothing was written or started. Correct it in Analyses > Choose\u2026"]
# a state file that holds such a row still loads
set lfile [file join $scratch holds.state]
check "TR7 ...a state file that holds such a row still loads, with the row as written: it is refused at the run's door, not at Load State" \
  [pcall {ase::state_save $lfile [tstate stop -5u] ; lindex [ase::state_get [ase::state_load $lfile] analyses] end}] \
  {type tran enabled 1 step 10n stop -5u}
# a campaign on such a bench: refused once, before anything is written
set cst [tstate stop -5u]
set crd [file join $scratch camp] ; file delete -force $crd ; file mkdir $crd
dict set cst rundir $crd
dict set cst sweep [dict create enabled 1 axes [list [dict create kind temp values {27 50}]]]
set cref {}
foreach r [pcall {ase::campaign_refusals $sim $cst}] { if {[string match {*Stop time*} [lindex $r 2]]} { lappend cref $r } }
set ::said {}
set crun [pcall {ase::campaign_run $sim $cst $tnl}]
check "TR7 ...a campaign on such a bench is refused once, by the campaign's own checks, before anything is written (it walked every point, wrote campaign/deck.spice with the card and said three sentences a point): the refusal with its cure, the runner's answer, the run directory left empty, and no sentence of a point" \
  [list $cref [pcall {dict get $crun status}] [pcall {dict get $crun ran}] [glob -nocomplain -directory $crd *] [said_like {*did not start*}]] \
  [list [list [list noanalysis refuse "the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not, so no point would run" "correct it in Analyses > Choose\u2026"]] refused 0 {} {}]
dict set cst analyses [list {type op enabled 0} {type dc enabled 0} {type ac enabled 0} {type tran enabled 1 step 10n stop 10u}]
# the draw, counted: the campaign's checks and an axis's count ask no sample
set ::ndraw 0
rename ::ase::mc_draw ::ase::mc_draw_1941
proc ::ase::mc_draw {args} { incr ::ndraw ; return [::ase::mc_draw_1941 {*}$args] }
proc camp_says {n} {
  set st $::cst
  dict set st sweep [dict create enabled 1 seed 1 axes [list [dict create kind temp draw [dict create dist normal mean 27 sigma 1 n $n]]]]
  return [lmap r [pcall {ase::campaign_refusals $::sim $st}] { lindex $r 2 }]
}
set cs1 [camp_says 1000000] ; set cs2 [camp_says [ase::campaign_max_points]] ; set cs3 [camp_says 0x10]
check "MD8 the campaign's checks answer by arithmetic and draw nothing: a million samples are refused for the campaign's ceiling without one sample drawn (the Campaign Axis form asks these checks at every key, and each key drew the whole sample), a count at the ceiling is taken, a count that is none is refused in the draw's own sentence" \
  [list $cs1 $cs2 $cs3 $::ndraw] \
  [list [list "this campaign has 1000000 points, and ASE-L runs at most [ase::campaign_max_points]"] {} \
        [list "axis 'temp' cannot be sampled: a distribution needs a positive sample count"] 0]
check "MD8 ...and an axis's count is what the length of its sample was: a list, a draw of 010 samples, no values; a draw that cannot be made raises the draw's own sentence" \
  [list [lmap ax [list {kind temp values {27 50 85}} {kind temp draw {dist uniform min 0 max 1 n 010}} {kind temp}] {
           list [pcall {ase::campaign_axis_count $ax}] [llength [pcall {ase::campaign_axis_values $ax 1 0}]] }] \
        [pcall {ase::campaign_axis_count {kind temp draw {dist normal mean 0x10 sigma 1 n 3}}}]] \
  [list {{3 3} {10 10} {0 0}} "ERR:ase: distribution 'normal' needs a number for 'mean'"]
rename ::ase::mc_draw {} ; rename ::ase::mc_draw_1941 ::ase::mc_draw
check "TR7 ...while the campaign's checks say nothing of the kind for the same bench with a stop time of 10u" \
  [lsearch -all -inline -glob [lmap r [pcall {ase::campaign_refusals $sim $cst}] { lindex $r 2 }] {*analysis*}] {}
proc texport {stop} {
  set rc [catch {ase::optexport_compose [tstate stop $stop] $::tnl [file join $::scratch sentinel]} r]
  return [list $rc [expr {$rc ? [lindex [split $r \n] 0] : {}}]]
}
check "TR7 ...and Export for Optimizer, which composes its deck through the same gate, stops on it too (it said the sentence and composed the deck); a stop time of 10u is composed as before" \
  [list [texport -5u] [texport 10u]] \
  [list [list 1 "ase: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not"] {0 {}}]

# the committed states: none of them is refused by a bound of this issue
set corp [test_corpus_files $repo *.state]
test_corpus_note $corp "the committed .state corpus"
set nfile 0 ; set hit {} ; set hiten {}
foreach f [dict get $corp files] {
  if {[catch {ase::state_load $f} st]} { continue }
  incr nfile
  foreach row [ase::state_get $st analyses] {
    foreach off [pcall {ase::analysis_emit_check $sim $row}] {
      if {[lindex $off 0] in {notabove notbefore} \
          || ([lindex $off 0] eq {belowmin} && [ase::state_get $row type] eq {tran})} {
        lappend hit "[file tail $f]: [lindex $off 2]"
      }
      if {[ase::state_get $row enabled 0] eq {1}} { lappend hiten "[file tail $f]: [lindex $off 2]" }
    }
  }
}
check "TR8 no analysis row of a committed .state file is refused by a bound of this issue, and no enabled row of one has any offence at all, so the run's door stops none of them" \
  [list [expr {$nfile > 0}] $hit $hiten] {1 {} {}}

if {$ng eq {} || $to eq {}} {
  puts "skip: TR9 -- no ngspice (or no timeout) on PATH: the cards the form refuses are not run on the simulator"
} else {
  # the card ASE-L writes for the row, run; `stopped` when the simulator gave
  # no time axis, else the number of time points > 1
  proc trun {name args} {
    set row [dict create type tran enabled 1 step 10n stop 10u {*}$args]
    set card {}
    foreach c [pcall {ase::analysis_cards $::sim $row}] {
      if {[regexp -nocase {^\s*\.?tran\s} [lindex $c 1]]} { set card [string trim [lindex $c 1]] }
    }
    set o [ngrun $name "* issue 1941: $card\nv1 a 0 dc 1 pulse(0 1 1u 10n 10n 2u 5u)\nr1 a b 1k\nc1 b 0 1n\n.control\n$card\nlet n = length(time)\nprint n\n.endc\n.end"]
    set n {}
    if {![regexp {n = (\S+)} $o -> n] || ![string is double -strict $n] || $n < 2} { return [list $card stopped] }
    return [list $card ran]
  }
  check "TR9 the simulator on PATH agrees with the form: every card the form refuses now gives no transient there (a stop time or a step that is zero or negative, a negative maximum step, a start time at or after the stop time)..." \
    [list [trun negstop stop -7.5u] [trun zerostop stop 0] [trun zerostep step 0] [trun negstep step -10n] \
          [trun negtmax tstart 0 tmax -1n] [trun startafter tstart 20u] [trun starteq tstart 10u]] \
    [list {{tran 10n -7.5u} stopped} {{tran 10n 0} stopped} {{tran 0 10u} stopped} {{tran -10n 10u} stopped} \
          {{tran 10n 10u 0 -1n} stopped} {{tran 10n 10u 20u} stopped} {{tran 10n 10u 10u} stopped}]
  check "TR9 ...and every card the form still takes runs there: a maximum step of zero, a negative start time, a step above the stop time" \
    [list [trun good] [trun zerotmax tstart 0 tmax 0] [trun negstart tstart -1u] [trun stepover step 20u]] \
    {{{tran 10n 10u} ran} {{tran 10n 10u 0 0} ran} {{tran 10n 10u -1u} ran} {{tran 20u 10u} ran}}
}

# ============================================================================
# TF* -- the Tran form on a display
# ============================================================================
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: TF1 TF2 TF3 TF4 TF5 TF6 TF7 TF8 TF9 TF10 TF11 TF12 TF13 TF14 every row reads a dialog or the session window on a display (no DISPLAY)"
} else {
  # until the dialog has stood still for a while, bounded
  proc f_wait {top} {
    update
    set last {} ; set same 0
    for {set i 0} {$i < 200 && $same < 10} {incr i} {
      after 20 ; update
      if {![winfo exists $top]} { return }
      set now [list [wm geometry $top] [winfo reqheight $top]]
      if {$now eq $last} { incr same } else { set same 0 ; set last $now }
    }
  }
  proc f_mapped {top} {
    for {set i 0} {$i < 250 && ![winfo ismapped $top]} {incr i} { after 20 ; update }
    f_wait $top
  }
  # 1 when `w` is the window found at its own centre
  proc f_seen {w} {
    if {![winfo exists $w] || ![winfo ismapped $w]} { return 0 }
    set x [expr {[winfo rootx $w] + [winfo width $w] / 2}]
    set y [expr {[winfo rooty $w] + [winfo height $w] / 2}]
    return [expr {[winfo containing $x $y] eq $w}]
  }
  set GSCH "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nC {devices/vsource} 600 -300 0 0 {name=V1 value=1}\n"
  file mkdir [file join $scratch glib bench schematic]
  set f [::open [file join $scratch glib bench schematic bench.sch] w]
  puts -nonewline $f $GSCH
  ::close $f
  set f [::open [file join $scratch library.defs] w]
  puts $f "DEFINE glib [file join $scratch glib]"
  puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
  ::close $f
  set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
  set ::library_registry_defs_only 1
  set ::XSCHEM_LIBRARY_PATH {}
  library_new_view glib bench ngspice_state1 ngspice_state1
  set gpath [xschem cellview_path glib/bench ngspice_state1]
  if {$gpath eq {}} { error "fixture: state view did not resolve" }
  set gkey [ase::session_key glib bench ngspice_state1]
  ase::session_open $gkey [file normalize $gpath]
  set GRUN [file join $scratch run]
  file mkdir $GRUN
  set gst [ase::session_state $gkey]
  dict set gst rundir $GRUN
  dict set gst analyses {{type op enabled 1} {type tran enabled 1 step 1u stop 2m}}
  ase::session_update $gkey $gst
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  # the stop time the session holds for its tran row
  proc f_stop {} {
    foreach r [ase::state_get [ase::session_state $::gkey] analyses] {
      if {[ase::state_get $r type] eq {tran}} { return [ase::state_get $r stop] }
    }
    return {}
  }
  # type `v` as the stop time and press OK: {dialog up, width, status line, OK in view}
  proc f_ok {cw v} {
    if {![winfo exists $cw]} { return {0 {} {} 0} }
    $cw.form.stop delete 0 end
    $cw.form.stop insert 0 $v
    $cw.btns.proceed invoke
    f_wait $cw
    if {![winfo exists $cw]} { return {0 {} {} 0} }
    return [list 1 [winfo width $cw] [$cw.status cget -text] [f_seen $cw.btns.proceed]]
  }
  catch {ase::ui::chana_cancel $gkey}
  ase::ui::choose_analyses $gkey tran
  set cw $gtop.chana
  f_mapped $cw
  lassign [f_ok $cw 0x100000000000] up0 w0 s0 ok0
  lassign [f_ok $cw -007.50u] up1 w1 s1 ok1
  check "TF1 Choose Analyses on tran, a stop time of -007.50u, OK: the dialog stays up, its status line says the sentence of its own with the field named, OK is in view, and the session still holds the stop time it had" \
    [list $up1 $s1 $ok1 [f_stop]] \
    [list 1 "This tran analysis needs 'Stop time (s)' to be above 0, and '-007.50u' is not." 1 2m]
  check_true "TF2 ...and the dialog is no wider with it than with the form's sentence for a text of that length that is no number (since issue 1949 the status line wraps and the form keeps its width): $w1 against $w0" \
    [expr {[string is integer -strict $w1] && [string is integer -strict $w0] && $w1 <= $w0 + 24}]
  lassign [f_ok $cw 0] up2 w2 s2 ok2
  check "TF3 a stop time of 0 is refused there in the same way" \
    [list $up2 $s2 $ok2 [f_stop]] \
    [list 1 "This tran analysis needs 'Stop time (s)' to be above 0, and '0' is not." 1 2m]
  lassign [f_ok $cw 5u] up3 w3 s3 ok3
  check "TF4 the cure the sentence names, followed: a stop time above zero (5u) and OK again: the dialog closes and the session holds 5u" \
    [list $up3 [f_stop]] {0 5u}
  catch {ase::ui::chana_cancel $gkey}

  # TF5: the same form with Enable off
  ase::ui::choose_analyses $gkey tran
  f_mapped $cw
  set ::ase::ui::dlg($gkey,anen) 0
  lassign [f_ok $cw -5u] up5 w5 s5 ok5
  set st5 [f_stop]
  lassign [f_ok $cw 10s] up5b w5b s5b ok5b
  check "TF5 the Tran form with Enable off: a stop time of -5u is refused in the same sentence and nothing is stored (it was stored, and the Enable box of the Analyses pane then switched the row on with no check); a text the form refuses only for a row that is on (10s) is still taken with Enable off, as before" \
    [list $up5 $s5 $ok5 $st5 $up5b [f_stop]] \
    [list 1 "This tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not." 1 5u 0 10s]
  catch {ase::ui::chana_cancel $gkey}
  # what a row that is switched off may still keep: everything but a Tran bound
  set kept5 {}
  foreach v {tstop {{tstop}} {}} {
    ase::ui::choose_analyses $gkey tran
    f_mapped $cw
    set ::ase::ui::dlg($gkey,anen) 0
    lassign [f_ok $cw $v] upk wk sk okk
    lappend kept5 [list $upk [f_stop]]
    catch {ase::ui::chana_cancel $gkey}
  }
  check "TF5 ...and a row that is switched off still keeps what the form refuses only for a row that is on: a variable's name, a braced text, an empty stop time (the form closes and the row holds each, as before)" \
    $kept5 {{0 tstop} {0 {{tstop}}} {0 {}}}

  # TF6: a state that already holds such a row (a file written by hand or before
  # this issue), and the run's doors of the session window
  proc f_hold {stop} {
    set st [ase::session_state $::gkey]
    dict set st analyses [list {type op enabled 0} [dict create type tran enabled 1 step 1u stop $stop]]
    ase::session_update $::gkey $st
    catch {ase::ui::populate $::gkey}
    update
  }
  # what the session window shows: {status, the sentence over the status bar,
  # that sentence mapped inside the window, decks in the run directory}
  proc f_shows {} {
    update
    set w $::gtop.why
    set in 0
    if {[winfo exists $w] && [winfo ismapped $w]} {
      set in [expr {[winfo rooty $w] >= [winfo rooty $::gtop] \
        && [winfo rooty $w] + [winfo height $w] <= [winfo rooty $::gtop] + [winfo height $::gtop]}]
    }
    return [list [$::gtop.status.stat cget -text] [ase::ui::status_why_text $::gkey] $in \
              [glob -nocomplain -directory $::GRUN -tails *_ase.spice]]
  }
  set WHY "Not run: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not. Nothing was written or started, so the log, the plots and the values shown are still those of the last run. Correct it in Analyses > Choose\u2026"
  # the same for a bench that has no run yet (this fixture's, until TF7 leaves a deck as a run would)
  set WHY0 "Not run: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not. Nothing was written or started. Correct it in Analyses > Choose\u2026"
  f_hold -5u
  set ::said {}
  $gtop.mb.sim invoke {Netlist and Run}
  set sh6 [f_shows]
  check "TF6 a state that holds a stop time of -5u, Simulation > Netlist and Run, on a bench that has no run yet: the status is red, the sentence stands over the status bar inside the session window (it was in the Command window alone, under the other windows) and speaks of no last run, no deck is written, and the Command window has the gate's line once (it had it twice)" \
    [list $sh6 [llength [said_like {ase: the tran analysis needs*}]] [llength [said_like {*Nothing was generated*}]]] \
    [list [list {Status: Error} $WHY0 1 {}] 1 1]
  ase::ui::set_status $gkey ok
  # a deck in the run directory, as a run before would have left it
  set df7 [ase::deck_file [ase::session_state $gkey]]
  set f [open $df7 w] ; puts $f "* the deck of the run before" ; close $f
  set ::said {}
  set r7 [pcall {ase::ui::do_run_existing $gkey}]
  set sh7 [f_shows]
  set f [open $df7] ; set d7 [string trim [read $f]] ; close $f
  check "TF7 ...the same at Simulation > Run (the door of a run on the netlist there is), on a bench that has a deck of a run before: red, the sentence in view with the words about the last run's values, that deck as it was, said once" \
    [list $sh7 $d7 [llength [said_like {ase: the tran analysis needs*}]]] \
    [list [list {Status: Error} $WHY 1 [list [file tail $df7]]] {* the deck of the run before} 1]
  f_hold 5u
  ase::ui::set_status $gkey ok
  check "TF7 ...and the sentence is gone with the next change of the status" [ase::ui::status_why_text $gkey] {}

  # TF9: the sentence comes down when the cause is corrected in the form
  f_hold -5u
  ase::ui::set_status $gkey ok
  set before9 [$gtop.status.stat cget -text]
  $gtop.mb.sim invoke {Netlist and Run}
  set sh9a [lrange [f_shows] 0 1]
  ase::ui::choose_analyses $gkey tran
  f_mapped $cw
  lassign [f_ok $cw 5u] up9 w9 s9 ok9
  check "TF9 a refused press, then the cause corrected in the form (Analyses > Choose..., a stop time of 5u, OK): the sentence comes down and the status says what it said before the refusal" \
    [list $sh9a $up9 [f_stop] [lrange [f_shows] 0 1]] \
    [list [list {Status: Error} $WHY] 0 5u [list $before9 {}]]
  # TF10: the export's door: refused, then good
  set ::xdir [file join $scratch export1941]
  file delete -force $::xdir
  rename ::tk_chooseDirectory ::tk_chooseDirectory_1941
  proc ::tk_chooseDirectory {args} { return $::xdir }
  f_hold -5u
  ase::ui::set_status $gkey ok
  set before10 [$gtop.status.stat cget -text]
  pcall {ase::ui::optexport $gkey}
  set sh10a [list [lrange [f_shows] 0 2] [file isdirectory $::xdir]]
  f_hold 5u
  set r10 [pcall {ase::ui::optexport $gkey}]
  set sh10b [lrange [f_shows] 0 1]
  set made10 [expr {[file isdirectory $::xdir] && [llength [glob -nocomplain -directory $::xdir *.spice]] > 0}]
  rename ::tk_chooseDirectory {} ; rename ::tk_chooseDirectory_1941 ::tk_chooseDirectory
  check "TF10 Tools > Export for Optimizer on a state that holds -5u: no folder, red, and the sentence of the export's door (Not exported, nothing about a run) over the status bar" \
    $sh10a [list [list {Status: Error} "Not exported: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not. Nothing was written. Correct it in Analyses > Choose\u2026" 1] 0]
  # TF11: two bad Tran rows, one cured in the form
  set st11 [ase::session_state $gkey]
  dict set st11 analyses [list {type op enabled 0} {type tran enabled 1 step 1u stop -5u} {type tran enabled 1 step 1u stop -3u}]
  ase::session_update $gkey $st11
  catch {ase::ui::populate $gkey}
  ase::ui::set_status $gkey ok
  $gtop.mb.sim invoke {Netlist and Run}
  set sh11a [lrange [f_shows] 0 1]
  ase::ui::choose_analyses $gkey tran
  f_mapped $cw
  lassign [f_ok $cw 5u] up11 w11 s11 ok11
  set sh11b [lrange [f_shows] 0 2]
  set stops11 [lmap r [ase::state_get [ase::session_state $gkey] analyses] { ase::state_get $r stop }]
  check "TF11 two Tran rows that each hold a negative stop time (a state written by hand), a refused press, then ONE cured in the form: the line stays, red, and is written again from what remains (it still named the cured -5u); it does not come down while an offence is left" \
    [list $sh11a $up11 $stops11 $sh11b] \
    [list [list {Status: Error} [string map [list "'-5u' is not." "'-5u' is not; the tran analysis needs 'Stop time (s)' to be above 0, and '-3u' is not."] $WHY]] \
          0 {{} 5u -3u} [list {Status: Error} [string map {-5u -3u} $WHY] 1]]
  f_hold 5u
  ase::ui::set_status $gkey ok
  if {!$made10} {
    puts "skip: TF10b the export of this fixture's bench did not write a folder for a good state either ($r10), so the good export after a refused one is not read here"
  } else {
    check "TF10 ...the state corrected by hand and the export pressed again: the folder is written, and the refusal's sentence and its red status come down (they stood over the good export until the next run)" \
      $sh10b [list $before10 {}]
  }

  # TF12 (the join of the fifth round, issue 1941 Open 17): the line another door
  # left over the status bar, a kept refusal said over it, the cause corrected:
  # the lift gives the older line back with the word and the colour
  set OLD12 "ase: the sentence another door left over the status bar, with its cure"
  # the colour OK of the form leaves on a bar that another door made red, with
  # no refused run in play (the form's write of the bench takes the colour off)
  f_hold 5u
  ase::ui::set_status $gkey ok
  ase::ui::door_refused $gkey $OLD12
  update
  ase::ui::choose_analyses $gkey tran
  f_mapped $cw
  f_ok $cw 5u
  set bg12 [list [lrange [f_shows] 0 1] [$gtop.status.stat cget -background]]
  f_hold -5u
  ase::ui::set_status $gkey ok
  ase::ui::door_refused $gkey $OLD12
  set sh12a [lrange [f_shows] 0 1]
  $gtop.mb.sim invoke {Netlist and Run}
  set sh12b [lrange [f_shows] 0 1]
  ase::ui::choose_analyses $gkey tran
  f_mapped $cw
  lassign [f_ok $cw 5u] up12 w12 s12 ok12
  set sh12c [list [lrange [f_shows] 0 2] [$gtop.status.stat cget -background]]
  check "TF12 another door's sentence stands over the status bar (red), a run is refused over it for a stop time of -5u, the stop time is corrected in the form: the refusal's sentence comes down and the older sentence is back in view under the red Error it explained (the status read Error with no sentence)" \
    [list $sh12a $sh12b $up12 $sh12c] \
    [list [list {Status: Error} $OLD12] [list {Status: Error} $WHY] 0 [list [list {Status: Error} $OLD12 1] [lindex $bg12 1]]]
  check "TF12 ...which is what OK of the form leaves of that sentence when no run was refused over it (the control of the row above)" \
    [lindex $bg12 0] [list {Status: Error} $OLD12]
  ase::ui::set_status $gkey ok
  check "TF12 ...and the next change of the status takes it down with the rest: nothing is kept past a run" \
    [list [ase::ui::status_why_text $gkey] [info exists ::ase::ui::keptwhy($gkey)]] {{} 0}
  if {!$made10} {
    puts "skip: TF12b the export of this fixture's bench did not write a folder for a good state ($r10), so the older line under a refused export is not read here"
  } else {
    rename ::tk_chooseDirectory ::tk_chooseDirectory_1941
    proc ::tk_chooseDirectory {args} { return $::xdir }
    f_hold -5u
    ase::ui::set_status $gkey ok
    ase::ui::door_refused $gkey $OLD12
    update
    pcall {ase::ui::optexport $gkey}
    set sh12d [lrange [f_shows] 0 1]
    f_hold 5u
    pcall {ase::ui::optexport $gkey}
    set sh12e [lrange [f_shows] 0 2]
    # ...and over a sentence of the export's own family (issue 1940): the good
    # export lifts that one too, back to what stood before both
    ase::ui::set_status $gkey ok
    set before12 [$gtop.status.stat cget -text]
    f_hold -5u
    ase::ui::entry_refused $gkey $OLD12
    update
    pcall {ase::ui::optexport $gkey}
    set sh12f [lrange [f_shows] 0 1]
    f_hold 5u
    pcall {ase::ui::optexport $gkey}
    set sh12g [lrange [f_shows] 0 1]
    rename ::tk_chooseDirectory {} ; rename ::tk_chooseDirectory_1941 ::tk_chooseDirectory
    check "TF12 ...the same at the export's door: another door's sentence, Tools > Export for Optimizer refused over it for -5u, the state corrected and the export pressed again: the folder is written and the older sentence is back under its Error (a good export left Error with no sentence)" \
      [list $sh12d $sh12e] \
      [list [list {Status: Error} "Not exported: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not. Nothing was written. Correct it in Analyses > Choose\u2026"] [list {Status: Error} $OLD12 1]]
    check "TF12 ...and when the older sentence was one of the export's own family (issue 1940), the good export lifts it as well: the bar reads what it read before both" \
      [list [lindex $sh12f 0] $sh12g] [list {Status: Error} [list $before12 {}]]
  }
  ase::ui::set_status $gkey ok

  # TF13 (the join of the fifth round, second pass): a refused run, a Find that
  # fails over it, the stop time corrected in the form, an entry that then works
  if {!$made10} {
    puts "skip: TF13 the export of this fixture's bench did not write a folder for a good state ($r10), so the entry that then works is not read here"
  } else {
    rename ::tk_chooseDirectory ::tk_chooseDirectory_1941
    proc ::tk_chooseDirectory {args} { return $::xdir }
    f_hold -5u
    ase::ui::set_status $gkey ok
    set before13 [$gtop.status.stat cget -text]
    $gtop.mb.sim invoke {Netlist and Run}
    set sh13a [lrange [f_shows] 0 1]
    pcall {ase::ui::var_find $gkey 0 no_such_variable_1941}
    set sh13b [lrange [f_shows] 0 1]
    ase::ui::choose_analyses $gkey tran
    f_mapped $cw
    lassign [f_ok $cw 5u] up13 w13 s13 ok13
    set sh13c [lrange [f_shows] 0 1]
    pcall {ase::ui::optexport $gkey}
    set sh13d [lrange [f_shows] 0 1]
    rename ::tk_chooseDirectory {} ; rename ::tk_chooseDirectory_1941 ::tk_chooseDirectory
    check "TF13 a run refused for a stop time of -5u, a Find in design that fails over it (its own sentence), the stop time corrected in the form (Find's sentence still stands), then an export that works: the bar reads what it read before the refused run and no sentence (the refusal's sentence came back, over a row that was good)" \
      [list $sh13a [expr {[lindex $sh13b 1] ne {} && [lindex $sh13b 1] ne $WHY}] $up13 [expr {[lindex $sh13c 1] eq [lindex $sh13b 1]}] $sh13d] \
      [list [list {Status: Error} $WHY] 1 0 1 [list $before13 {}]]
  }
  # TF14 (the join of the fifth round, second pass): the sentence `Re-run Point`
  # says for the Tran row goes when the row is good, also with every analysis
  # unticked (the campaign's check then makes another refusal on the same token)
  f_hold -5u
  ase::ui::set_status $gkey ok
  set before14 [$gtop.status.stat cget -text]
  # (the campaign's checks answer for a bench that has a campaign: one axis)
  set st14s [ase::session_state $gkey]
  dict set st14s sweep [dict create enabled 1 axes [list [dict create kind temp values {27 50}]]]
  ase::session_update $gkey $st14s
  set r14 {}
  foreach r [pcall {ase::campaign_refusals [ase::ui::camp_sim $gkey] [ase::campaign_ticked [ase::session_state $gkey]]}] {
    if {[lindex $r 0] eq {noanalysis} && [string match {*'-5u' is not*} [lindex $r 2]]} { set r14 $r ; break }
  }
  if {$r14 eq {}} {
    puts "skip: TF14 the campaign's checks of this fixture's bench did not make the stop time's refusal ([string range [pcall {ase::campaign_refusals [ase::ui::camp_sim $gkey] [ase::campaign_ticked [ase::session_state $gkey]]}] 0 300])"
  } else {
    set MSG14 [ase::ui::camp_refusal_text $r14]
    ase::ui::campres_refused $gkey $MSG14 check noanalysis
    set sh14a [lrange [f_shows] 0 1]
    f_hold -5u
    catch {ase::ui::campres_lift $gkey}
    set sh14b [lrange [f_shows] 0 1]
    set st14 [ase::session_state $gkey]
    dict set st14 analyses [list {type op enabled 0} {type tran enabled 0 step 1u stop 5u}]
    ase::session_update $gkey $st14
    catch {ase::ui::populate $gkey}
    update
    catch {ase::ui::campres_lift $gkey}
    set sh14c [lrange [f_shows] 0 1]
    check "TF14 the stop time's refusal as Re-run Point says it, another write of the bench with the stop time still -5u: it stays; the stop time corrected AND every analysis unticked: it goes and the bar reads what it read before (it stayed: the token it shares with 'no analysis is enabled' was still refused)" \
      [list $sh14a $sh14b $sh14c] \
      [list [list {Status: Error} $MSG14] [list {Status: Error} $MSG14] [list $before14 {}]]
  }
  f_hold 5u
  ase::session_update $gkey [dict remove [ase::session_state $gkey] sweep]
  ase::ui::set_status $gkey ok

  # TF8: the Samples field of the Campaign Axis form
  catch {ase::ui::campaign_dialog $gkey}
  update
  catch {ase::ui::camp_axis_editor $gkey -1}
  set ax [ase::ui::camp_axis_win $gkey]
  if {$ax eq {}} {
    puts "skip: TF8 the Campaign Axis form did not open on this bench"
  } else {
    f_mapped $ax
    foreach l [$ax.kind cget -values] {
      if {[ase::ui::camp_kind_of_label $gkey $l] eq {temp}} { $ax.kind set $l ; event generate $ax.kind <<ComboboxSelected>> }
    }
    $ax.src.rdraw invoke
    $ax.src.d.dist set normal ; event generate $ax.src.d.dist <<ComboboxSelected>>
    update
    $ax.src.p.emean delete 0 end ; $ax.src.p.emean insert 0 27
    $ax.src.p.esigma delete 0 end ; $ax.src.p.esigma insert 0 1
    # type `v` into the Samples field as the keyboard does, a key at a time
    proc f_samples {ax v} {
      set e $ax.src.d.n
      raise $ax ; focus -force $e
      for {set i 0} {$i < 100 && [focus] ne $e} {incr i} { after 20 ; update }
      if {[focus] ne $e} { return NOFOCUS }
      $e delete 0 end
      foreach ch [split $v {}] {
        event generate $e <KeyPress> -keysym $ch ; update
        event generate $e <KeyRelease> -keysym $ch ; update
      }
      return [list [$e get] [$ax.note cget -text]]
    }
    set n1 [f_samples $ax 0x10]
    set n2 [f_samples $ax 010]
    if {$n1 eq {NOFOCUS} || $n2 eq {NOFOCUS}} {
      puts "skip: TF8 the keyboard did not reach the Samples field on this display (focus [focus])"
    } else {
      check "TF8 the note of the Campaign Axis form follows the Samples field as it is typed: 0x10 shows the refusal at once (the note kept the count of before until OK), and 010 typed after it shows ten points (the refusal stayed until a key in another field)" \
        [list $n1 $n2] \
        [list [list 0x10 "axis 'temp' cannot be sampled: a distribution needs a positive sample count"] [list 010 "[ase::ui::lbl_camp_c_points]: 10"]]
      set ::ndraw 0
      rename ::ase::mc_draw ::ase::mc_draw_1941
      proc ::ase::mc_draw {args} { incr ::ndraw ; return [::ase::mc_draw_1941 {*}$args] }
      set n3 [f_samples $ax 1000000]
      set n4 [f_samples $ax [ase::campaign_max_points]]
      set nd $::ndraw
      rename ::ase::mc_draw {} ; rename ::ase::mc_draw_1941 ::ase::mc_draw
      check "TF8 ...and the note never draws to answer: 1000000 typed a key at a time says the campaign's ceiling, a count at the ceiling says its points, and not one sample was drawn for any key (each key drew the whole sample: seconds at the seventh digit)" \
        [list $n3 $n4 $nd] \
        [list [list 1000000 "this campaign has 1000000 points, and ASE-L runs at most [ase::campaign_max_points]"] \
              [list [ase::campaign_max_points] "[ase::ui::lbl_camp_c_points]: [ase::campaign_max_points]"] 0]
    }
    catch {ase::ui::camp_axis_cancel $gkey}
  }
  catch {ase::ui::camp_cancel $gkey}
}

} err]} {
  puts "FAIL: the suite stopped on an error: $err : FAIL"
  puts $::errorInfo
  incr fail
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}
