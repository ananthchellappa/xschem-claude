# tests/headless/test_ase_tran_temp_schedule_2334.tcl -- ISSUE 2334: A
# TEMPERATURE THAT CHANGES DURING A TRANSIENT ANALYSIS, AS THE `Dynamic
# Parameter` PART OF ASE-L'S TRANSIENT FORM.
#
# WHAT THE USER ASKED. An ngspice of the fork's ver_55 can change the ambient
# temperature during a transient, in the words of Spectre's dynamic parameters
# (`param=temp param_vec=[t1 v1 ...] param_step=h` on the tran line); the form
# of the transient analysis is to offer it as Cadence's form does.
#
# WHAT IS BUILT. The transient's form of Analyses > `Choose…` has, under the
# accuracy, a box `Dynamic Parameter`; ticked, it shows the parameter's name
# (`temp`), one entry for the pairs of a time and a temperature, one for the
# update step, and a line that reads back what the form understood, as the
# simulator says it, or the first reason for which the schedule cannot be read,
# in the simulator's own words. Unticked nothing is written; ticked, the words
# stand behind the `tran` line's own words. The box is offered only by an
# executable that states `capability.tran-temp` at a level of 1 or more when
# asked what it has; with any other the box is greyed and says why, and a
# bench with a ticked box is refused at every door that writes or shows a
# deck, in the reason's own sentence, before anything is written.
#
# WHAT THIS FILE HOLDS
#   F   the registry, and what the form reads: the table of reasons,
#       the most pairs a line can hold by what the executable says of
#       itself, and the spellings of a number                         (every arm)
#   S   unticked writes nothing, into the row or into the deck        (every arm)
#   D   the deck's line, the writer's own check, the longest line,
#       and two transients told apart by their handles                (every arm)
#   N   not offered: refused before anything is written (what an
#       ngspice without the feature does with the words is a note)    (every arm)
#   C   a campaign whose axes hold the temperature: one note          (every arm)
#   Q   the executable is asked once, and not at all without a
#       schedule                                                      (every arm)
#   O   the states of before                                          (every arm)
#   R   the form's reasons, and its reading of a number, against the
#       simulator's own                                               (every arm)
#   P   that it acts: real runs on an ngspice that has the feature    (every arm)
#   U   the form and the Analyses list                                (a display)
#
# Armed spelling: tests/headless/run_suites.sh [--nogui|--logdir] test_ase_tran_temp_schedule_2334
#
# SEEN RED. The receipt (doc/claude/left_1915_batch/receipts/R15-Y3-fix.md)
# says for each row how it was seen red: on the two Tcl files of the commit
# before as a share folder, or by one proc of this issue changed.

set fail 0; set npass 0
proc say {line} {
  puts $line
  if {[info exists ::env(T2334_OUT)] && $::env(T2334_OUT) ne {}} {
    catch {set fd [open $::env(T2334_OUT) a] ; puts $fd $line ; close $fd}
  }
}
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { say "ok:   $name"; incr npass } \
  else { say "FAIL: $name -> {[string range $got 0 900]} (exp {[string range $exp 0 900]}) : FAIL"; incr fail }
}
proc check_true {name got} { check $name [expr {$got ? 1 : 0}] 1 }

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch tsch2334]
set ::autosave_backup 0
set SIM ngspice

# a call that cannot raise out of a row: a proc that is not there, or a raise,
# is the row's answer
proc s_ans {cmd args} {
  if {![llength [info commands $cmd]]} { return NOPROC }
  set rc [catch {uplevel #0 [linsert $args 0 $cmd]} r]
  if {$rc} { return "RAISED:[lindex [split $r "\n"] 0]" }
  return $r
}
proc dget {d args} {
  if {[catch {dict get $d {*}$args} v]} { return "NOKEY:[lindex $args end]" }
  return $v
}
proc slurp {p} {
  if {![file exists $p]} { return {} }
  set f [open $p r] ; fconfigure $f -translation binary ; set t [read $f] ; close $f
  return $t
}
proc spit {p text} {
  set f [open $p w] ; fconfigure $f -translation binary ; puts -nonewline $f $text ; close $f
  return $p
}
proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks; update } }

# ---- stand-in executables ---------------------------------------------------
# A shell script in this suite's scratch folder. Asked with `--features` as its
# last word it notes the start beside itself and prints `answer` (a file); with
# no answer file it ends with status 1 and prints nothing, as an ngspice
# without the switch. Started any other way it ends with status 1.
# `exec sleep 30` as `first` makes one that never answers in time.
proc late_once {name} {
  set m [file join $::scratch $name.mark]
  return "if \[ ! -e '$m' \]; then : > '$m'; exec sleep 30; fi"
}
proc fake {name {answer {}} {first {}}} {
  set p [file join $::scratch $name]
  set f [open $p w]
  puts $f "#!/bin/sh"
  puts $f "last=; for w in \"\$@\"; do last=\$w; done"
  puts $f "if \[ \"\$last\" = \"--features\" \]; then"
  puts $f "  echo f >> '$p.starts'"
  if {$first ne {}} { puts $f "  $first" }
  if {$answer ne {}} {
    puts $f "  cat '[spit $p.answer $answer]'"
    puts $f "  exit 0"
  } else {
    puts $f "  exit 1"
  }
  puts $f "fi"
  puts $f "echo d >> '$p.starts'"
  puts $f "exit 1"
  close $f
  file attributes $p -permissions 0755
  return $p
}
proc starts {p} { return [regexp -all -line {^f$} [slurp $p.starts]] }
set ::usen 0
proc use {exe} {
  catch {ase::sim_clear}
  incr ::usen
  ase::sim_register tsch2334_$::usen $exe -nospiceinit 1
  ase::sim_select tsch2334_$::usen
  return tsch2334_$::usen
}
# how often an executable was started to be asked, as core counts it
proc nstarts {} {
  if {![info exists ::ase::sim_features_starts]} { return NOCOUNT }
  return $::ase::sim_features_starts
}

# an answer in the executable's own form that states the feature
set ANS [join [list format=1 version=77 capability.accuracy=1 capability.tran-temp=1 \
  option.accuracy.type=word option.accuracy.words=conservative,moderate,liberal \
  option.accuracy.default=moderate analysis.tran=1] "\n"]\n
# one that has the switch and does not state the feature
set ANS_NOCAP [join [list format=1 version=70 capability.accuracy=1 option.reltol.type=real] "\n"]\n
# one that states the feature at a higher level
set ANS_LVL2 [string map {capability.tran-temp=1 capability.tran-temp=2} $ANS]
# one that says its tran line has no bound on its words, and one that states a number
set ANS_NONE "${ANS}limit.command-words=1000\nlimit.tran-words=none\n"
set ANS_L40 "${ANS}limit.tran-words=40\n"

# the real executables: the stock one, and one that states the feature (asked
# HERE, by this suite's own start of it, not through the code under test)
set STOCK /usr/bin/ngspice
if {[info exists ::env(T2334_STOCK)] && $::env(T2334_STOCK) ne {}} { set STOCK $::env(T2334_STOCK) }
set HASSTOCK [expr {[file executable $STOCK] && ![file isdirectory $STOCK]}]
set STAGED [file join [test_real_home] dev ngspice-ver_55 build-ver_55 stage bin ngspice]
# T2334_NGSPICE names another build to look at first; `none` looks at no build
# (a machine that has only the stock ngspice: sections R and P then say `skip:`)
set CANDS {}
set tn {}
if {[info exists ::env(T2334_NGSPICE)]} { set tn $::env(T2334_NGSPICE) }
if {$tn ne {none}} {
  if {$tn ne {}} { lappend CANDS $tn }
  lappend CANDS $STAGED
}
set LOOKED [expr {[llength $CANDS] ? [join $CANDS {, }] : {no build: T2334_NGSPICE is none}}]
proc exe_states_schedule {exe} {
  if {[auto_execok timeout] eq {}} { return 0 }
  if {[catch {exec timeout -k 2 10 $exe -b -n --features < /dev/null 2> /dev/null} out]} { return 0 }
  ## a level of 1 or more, read as digits (a later build states a higher one)
  return [regexp -line {^capability\.tran-temp=0*[1-9][0-9]*$} $out]
}
set TEXE {}
foreach c $CANDS {
  if {![file executable $c] || [file isdirectory $c]} { continue }
  if {[exe_states_schedule $c]} { set TEXE $c ; break }
}
# the executable of the rows for "not offered": the stock one where it is
# there and does not state the feature, else a stand-in without the switch
set STOCKPLAIN [expr {$HASSTOCK && ![exe_states_schedule $STOCK]}]
say "note: stock ngspice [expr {$HASSTOCK ? $STOCK : {(none)}}][expr {$HASSTOCK && !$STOCKPLAIN ? { (it states the feature)} : {}}]; an ngspice that states capability.tran-temp at a level of 1 or more: [expr {$TEXE ne {} ? $TEXE : {(none)}}]"
# one simulator run of a deck of this suite, by hand: {status output}
proc sim_run {exe deck} {
  set rc [catch {exec timeout -k 5 120 $exe -b $deck < /dev/null 2>@1} out]
  return [list $rc $out]
}

# ---- benches ----------------------------------------------------------------
# a resistor with a temperature coefficient under a current source: the node
# is 1 V at the nominal temperature and rises by a thousandth per degree
set NL "* schedule bench 2334\ni1 0 n 1m\nr1 n 0 1k tc1=1m\n.end\n"
set OPROW {type op enabled 1}
proc tran {{pv {}} {ps {}} {on 1} {en 1}} {
  set r [dict create type tran enabled $en step 10u stop 2m]
  if {$on} { dict set r dynparam 1 }
  if {$pv ne {}} { dict set r param_vec $pv }
  if {$ps ne {}} { dict set r param_step $ps }
  return $r
}
proc bench {tag rows {opts {}}} {
  set st [ase::state_default]
  dict set st design [dict create lib zzlib cell tsch view schematic]
  dict set st rundir [file join $::scratch $tag]
  dict set st simulator ngspice
  dict set st options $opts
  dict set st analyses $rows
  return $st
}
proc deck_of {st {nl {}}} {
  if {$nl eq {}} { set nl $::NL }
  return [s_ans ase::backend::ngspice::render_deck $st $nl]
}
# the analysis lines of a deck's command block
proc tran_lines {deck} {
  set out {} ; set in 0
  foreach l [split $deck "\n"] {
    if {$l eq {.control}} { set in 1 ; continue }
    if {$l eq {.endc}} { set in 0 }
    if {$in && [regexp {^(op$|tran )} $l]} { lappend out $l }
  }
  return $out
}
set P3 {0 27 1m 27 1.2m 125}
set WORDS3 {param=temp param_vec=[0 27 1m 27 1.2m 125]}

# ============================================================================
# SECTION F -- THE REGISTRY, AND WHAT THE FORM READS
# ============================================================================
if {[catch {
check {F1 the registry of analyses is whole with the three fields, and the part is declared: the box, the pairs, the step, the feature's line and the one parameter} \
  [list [s_ans ase::analysis_schema_errors $SIM] [s_ans ase::tsched_fields $SIM tran] [s_ans ase::tsched_fields $SIM ac]] \
  [list {} {gate dynparam feature capability.tran-temp param temp tstep step pairs param_vec step param_step} {}]
proc says {pv {ps {}}} { return [s_ans ase::tsched_says $::SIM [tran $pv $ps]] }
check {F2 a schedule that reads is read back as the simulator says it: three pairs with no step, the same in square brackets with a step, one pair, a step of 0} \
  [list [says $P3] [says "\[$P3\]" 20u] [says {1m 50}] [says {0 27 1m 50} 0]] \
  [list {3 pairs, lowest 27 and highest 125 degrees C, a step at the time of each} \
        {3 pairs, lowest 27 and highest 125 degrees C, on the line between them, updated every 2e-05 s} \
        {1 pair, lowest 50 and highest 50 degrees C, a step at the time of each} \
        {2 pairs, lowest 27 and highest 50 degrees C, a step at the time of each}]
# THE TABLE OF REASONS: a typed line, and the form's words (section R holds
# each of them against the simulator's own)
set REASONS {
  F3  {0 27 1m}            {}      {param_vec has an odd number of values, 3: it takes pairs of a time and a temperature}
  F4  {0 27 1m 50 1m 60}   {}      {param_vec has times that are not rising: 0.001 s stands behind 0.001 s}
  F5  {-1m 27 1m 50}       {}      {param_vec has a time below 0, -0.001 s}
  F6  {0 27 1m -273.15}    {}      {param_vec has a temperature of -273.15 degrees C, which is not above -273.15}
  F7  {0 27 1m 50}         -1u     {param_step is a negative step, -1e-06 s}
  F8  {0 27 1m 1e999}      {}      {param_vec has a value that is not finite: 0.001 s, inf degrees C}
  F9  {}                   {}      {param_vec has no values: it takes pairs of a time and a temperature}
  F10 {0 27 1m 50}         1e999   {param_step is not finite, inf s}
  F11 {0 27 1m}            -1u     {param_vec has an odd number of values, 3: it takes pairs of a time and a temperature}
  F12 {0 -300 0 50}        {}      {param_vec has a temperature of -300 degrees C, which is not above -273.15}
  F13 {-1 1e999 1m 50}     {}      {param_vec has a value that is not finite: -1 s, inf degrees C}
  F14 {0 27 2m 50 1m -300} {}      {param_vec has times that are not rising: 0.001 s stands behind 0.002 s}
}
foreach {id pv ps why} $REASONS {
  set row [tran $pv $ps]
  set fld [expr {[string match param_step* $why] ? {param_step} : {param_vec}}]
  set cap [expr {$fld eq {param_step} ? {Update step (s)} : {Parameter vector}}]
  check "$id the typed line {$pv} with the step {$ps}: the line under the entries is the simulator's own first reason, and the form's check names the field with it" \
    [list [says $pv $ps] [s_ans ase::tsched_read_offences $SIM $row]] \
    [list $why [list [list schedule $fld "cannot read the schedule of '$cap': $why"]]]
}
check {F15 a text that is no number (a word, a design variable's name, a braced expression) is refused in the sentence the form has for any text that is no number, as the transient's other fields refuse one} \
  [list [says {0 27 abc 50}] [says {0 27 1m {tnom+5}}] [says {0 27 1m 50} hstep] \
        [lindex [lindex [s_ans ase::analysis_emit_check $SIM [dict create type tran enabled 1 step tstep stop 2m]] 0] 2]] \
  [list {cannot read 'abc' as a number for 'Parameter vector'} {cannot read '{tnom+5}' as a number for 'Parameter vector'} \
        {cannot read 'hstep' as a number for 'Update step (s)'} {cannot read 'tstep' as a number for 'Time step (s)'}]
check {F16 a number takes the simulator's scale factors and the letters behind one, as every other field of the form reads it} \
  [list [says {0 27 1ms 50 1.5MEG 60}] [says {1e-3 27.5 2e-3 -40}]] \
  [list {3 pairs, lowest 27 and highest 60 degrees C, a step at the time of each} \
        {2 pairs, lowest -40 and highest 27.5 degrees C, a step at the time of each}]
check {F17 an update step below the transient's own time step is read, and one sentence warns of what it costs; it is no offence} \
  [list [says {0 27 1m 50} 1n] [s_ans ase::tsched_read_offences $SIM [tran {0 27 1m 50} 1n]] [regexp {below the time step} [says {0 27 1m 50} 10u]]] \
  [list {2 pairs, lowest 27 and highest 50 degrees C, on the line between them, updated every 1e-09 s. The update step is below the time step (1e-05 s): every update is a timepoint, so the updates make the timepoints of this run} {} 0]
check {F18 with the box unticked nothing is read: no line, and no offence for pairs that could not be read} \
  [list [s_ans ase::tsched_says $SIM [tran {0 27 1m} -1u 0]] [s_ans ase::analysis_emit_check $SIM [tran {0 27 1m} -1u 0]]] {{} {}}
check {F19 a box that holds neither on nor off (a state written by hand) is refused in the form's words for such a box} \
  [s_ans ase::analysis_emit_check $SIM [dict create type tran enabled 1 step 10u stop 2m dynparam yes param_vec $P3]] \
  {{schedule dynparam {'Dynamic Parameter' must be on or off}}}
check {F20 the run's door keeps the offence of a schedule that cannot be read, for a row alone and for a row that is switched off} \
  [list [s_ans ase::analysis_door_offences $SIM [tran {0 27 1m}]] \
        [llength [s_ans ase::analysis_door_offences $SIM [tran {0 27 1m} {} 1 0]]] \
        [s_ans ase::analysis_door_offences $SIM [tran $P3 20u]]] \
  [list {{schedule param_vec {cannot read the schedule of 'Parameter vector': param_vec has an odd number of values, 3: it takes pairs of a time and a temperature}}} 1 {}]
# THE LENGTH OF THE LINE. The adapter answers the most words an executable
# takes behind `tran` from what that executable says of itself. `FC` is the
# answer of one that states the schedule and says nothing of the length of a
# line: the careful bound. The rows that hold that bound stand on such an
# answer and on a stand-in executable that gives it (in force and asked from
# here on, for the checks that read what is kept), never on a real build:
# what a real build says of its own line is rows F24 to F26, D18, D19 and P12.
# What a line of this bench holds behind `tran`: the transient's own values,
# the parameter's word, two words a pair, and the step's word where there is
# one; `fit` is the most pairs that leaves room for.
proc ans {args} {
  return [dict create known 1 later 0 format 1 lines [concat {capability.tran-temp 1} $args]]
}
proc cwm {args} { return [s_ans ase::backend::ngspice::command_words_max {*}$args] }
proc saysf {f pv {ps {}}} { return [s_ans ase::tsched_says $::SIM [tran $pv $ps] $f] }
set FC [ans]
use [fake f_cap $ANS]
ase::sim_caps_clear
set fkept [s_ans ase::sim_features $SIM]
set WMAX [cwm $FC]
set WM [expr {[string is integer -strict $WMAX] ? $WMAX : 0}]
proc fit {own {stepword 0} {most {}}} {
  if {$most eq {}} { set most $::WM }
  return [expr {($most - $own - 1 - $stepword) / 2}]
}
proc many {n} {
  set o {}
  for {set i 0} {$i < $n} {incr i} { lappend o [expr {$i * 4}]u [expr {27 + $i % 50}] }
  return [join $o]
}
proc toomany {n fit {most {}}} {
  if {$most eq {}} { set most $::WM }
  return "param_vec has too many pairs, $n: at most $fit fit on the line of this analysis (the simulator takes at most $most words behind tran)"
}
set LONG {tstart 1u tmax 5u uic 1}
set N0 [fit 2] ; set N1 [fit 2 1] ; set N5 [fit 5]
say "note: F21 for an executable that says nothing of the length of its line the adapter's bound is {$WMAX} words behind tran; pairs that fit behind `tran 10u 2m`: $N0, with an update step $N1; behind a start time, a largest step and uic: $N5"
check {F21 for an executable that states the schedule and says nothing of the length of its line the adapter names the careful bound, and the most pairs that fit under it are read as any schedule is: with no step, with one, and behind a start time, a largest step and uic; the form's check and the run's door have nothing against them} \
  [list [list [string is integer -strict $WMAX] [dget $fkept known] [cwm $fkept]] [saysf $FC [many $N0]] [saysf $FC [many $N1] 20u] \
        [s_ans ase::tsched_says $SIM [dict merge [tran [many $N5]] $LONG] $FC] \
        [s_ans ase::analysis_emit_check $SIM [tran [many $N1] 20u]] [s_ans ase::analysis_door_offences $SIM [tran [many $N1] 20u]]] \
  [list [list 1 1 $WMAX] "$N0 pairs, lowest 27 and highest 76 degrees C, a step at the time of each" \
        "$N1 pairs, lowest 27 and highest 76 degrees C, on the line between them, updated every 2e-05 s" \
        "$N5 pairs, lowest 27 and highest 76 degrees C, a step at the time of each" {} {}]
set M0 [expr {$N0 + 1}] ; set M1 [expr {$N1 + 1}] ; set M5 [expr {$N5 + 1}]
check {F22 one pair more than fits: the line under the entries gives one more reason, with the number that fits on the line of this analysis first and the simulator's bound behind it; the form's check names the field with it and the run's door keeps it} \
  [list [saysf $FC [many $M0]] [saysf $FC [many $M1] 20u] [s_ans ase::tsched_says $SIM [dict merge [tran [many $M5]] $LONG] $FC] \
        [s_ans ase::analysis_emit_check $SIM [tran [many $M1] 20u]] [s_ans ase::analysis_door_offences $SIM [tran [many $M1] 20u]]] \
  [list [toomany $M0 $N0] [toomany $M1 $N1] [toomany $M5 $N5] \
        [list [list schedule param_vec "cannot read the schedule of 'Parameter vector': [toomany $M1 $N1]"]] \
        [list [list schedule param_vec "cannot read the schedule of 'Parameter vector': [toomany $M1 $N1]"]]]
check {F23 the length is the last reason: a line that is too long and holds an odd number of values is refused for the odd number, as the simulator would refuse it} \
  [saysf $FC "[many $M0] 3m"] "param_vec has an odd number of values, [expr {2 * $M0 + 1}]: it takes pairs of a time and a temperature"
# THE BOUND IS THE EXECUTABLE'S OWN
check {F24 the adapter answers the bound from what the executable says of its tran line: no such line, the careful bound; the word none, no bound; a whole number above 0, that number; and anything else behind the word (a line of noughts, a sign, a word, a fraction, an empty value, another spelling of none) as no such line} \
  [list [cwm $FC] [cwm [ans limit.tran-words none]] [cwm [ans limit.tran-words 40]] [cwm [ans limit.tran-words 0040]] \
        [cwm [ans limit.tran-words 0]] [cwm [ans limit.tran-words -5]] [cwm [ans limit.tran-words lots]] [cwm [ans limit.tran-words 1e3]] \
        [cwm [ans limit.tran-words {}]] [cwm [ans limit.tran-words NONE]] [cwm [ans limit.command-words 40]]] \
  [list $WMAX {} 40 40 $WMAX $WMAX $WMAX $WMAX $WMAX $WMAX $WMAX]
# THE CAREFUL BOUND IS SAID ONLY OF AN EXECUTABLE KNOWN TO STATE THE SCHEDULE
set NOSCHED [dict create known 1 later 0 format 1 lines {capability.accuracy 1}]
set LQ [many 600]
set RQ {600 pairs, lowest 27 and highest 76 degrees C, a step at the time of each}
check {F28 of an executable that is not known to state the schedule the adapter names no bound: an answer without the schedule, no program found, no answer in time, nothing asked, an empty answer, no answer at all; a number such an answer states is still that number} \
  [list [cwm $NOSCHED] [cwm {known 0 why noexe}] [cwm {known 0 why deadline}] [cwm {known 0 why notasked}] [cwm {}] [cwm] \
        [cwm [dict create known 1 later 0 format 1 lines {capability.accuracy 1 limit.tran-words 40}]]] \
  [list {} {} {} {} {} {} 40]
check {F29 six hundred pairs under such an answer: the line reads them and the check has no offence, where the same pairs under an answer that states the schedule and no length are refused for the length} \
  [list [saysf {known 0 why deadline} $LQ] [saysf {known 0 why notasked} $LQ] [saysf $NOSCHED $LQ] \
        [s_ans ase::tsched_read_offences $SIM [tran $LQ] {} {} {known 0 why deadline}] [saysf $FC $LQ]] \
  [list $RQ $RQ $RQ {} [toomany 600 $N0]]
set F40 [ans limit.tran-words 40]
set K0 [fit 2 0 40] ; set K1 [expr {$K0 + 1}]
check {F25 with an executable that states a number the pairs that fit under it are read, and one pair more is refused in the sentence that names that number} \
  [list [saysf $F40 [many $K0]] [saysf $F40 [many $K1]] [s_ans ase::tsched_read_offences $SIM [tran [many $K1]] {} {} $F40]] \
  [list "$K0 pairs, lowest 27 and highest [expr {26 + $K0}] degrees C, a step at the time of each" [toomany $K1 $K0 40] \
        [list [list schedule param_vec "cannot read the schedule of 'Parameter vector': [toomany $K1 $K0 40]"]]]
set FN [ans limit.tran-words none]
check {F26 with an executable that says its tran line has no bound nothing is refused by its length: one pair more than the careful bound allows, and twelve hundred pairs, are read, and are no offence} \
  [list [saysf $FN [many $M0]] [saysf $FN [many $M1] 20u] [saysf $FN [many 1200]] [s_ans ase::tsched_read_offences $SIM [tran [many 1200]] {} {} $FN]] \
  [list "$M0 pairs, lowest 27 and highest 76 degrees C, a step at the time of each" \
        "$M1 pairs, lowest 27 and highest 76 degrees C, on the line between them, updated every 2e-05 s" \
        {1200 pairs, lowest 27 and highest 76 degrees C, a step at the time of each} {}]
# THE SPELLINGS OF A NUMBER: what the form reads of each, as a temperature (the
# value as the read-back line prints it; `-` for one the form refuses; `inf`
# for one that has the form of a number and not the size). Section R holds the
# same table against the simulator.
set SPELL {
  -40 -40  +85 85  1e3 1000  1e-3 0.001  2.5k 2500  1ms 0.001  .5 0.5  1E3 1000  1meg 1e+06  1MEG 1e+06
  1mil 2.54e-05  1t 1e+12  1g 1e+09  1a 1e-18  1f 1e-15  1e3k 1e+06  1e+3 1000  +.5 0.5  1e999 inf
  1d3 -  1x -  27degC -  1e -  1e+ -  1d-3 -  0x55 -  1..2 -  abc -  4k7 -  1e5.2 -  . -  85. -  85C -  5. -
  1.e3 -  1D3 -  1ex -  1dx -  1d -  1u5 -  27c -  --1 -  +-1 -  1_000 -  0,27 -  5u-40 -  1k5 -  1e3e -
  1m3 -  1E -  1D -  1e- -
}
# the form's line for a list whose one temperature is spelled `s`
proc spell_line {s v} {
  if {$v eq {-}} { return "cannot read '$s' as a number for 'Parameter vector'" }
  if {$v eq {inf}} { return "param_vec has a value that is not finite: 0 s, inf degrees C" }
  return "1 pair, lowest $v and highest $v degrees C, a step at the time of each"
}
set swrong {} ; set sp_read 0 ; set sp_ref 0
foreach {s v} $SPELL {
  if {$v eq {-}} { incr sp_ref } else { incr sp_read }
  set got [says "0 $s"]
  if {$got ne [spell_line $s $v]} { lappend swrong $s $got }
}
say "note: F27 of [expr {$sp_read + $sp_ref}] spellings the form reads $sp_read as a number and refuses $sp_ref"
check {F27 the spellings of a number: the form reads each one of the table as the table says, or refuses it in the sentence it has for a text that is no number} \
  [list [expr {$sp_read > 0 && $sp_ref > 0}] $swrong] {1 {}}
} ferr]} { check {F0 section F ran to the end} "RAISED:$ferr" {} }

# ============================================================================
# SECTION S -- UNTICKED WRITES NOTHING
# ============================================================================
if {[catch {
check {S1 what the form stores: an unticked box, an empty entry and an empty step write no key; a ticked box and what was typed do} \
  [list [s_ans ase::ui::form_is_absent $SIM tran dynparam 0] [s_ans ase::ui::form_is_absent $SIM tran param_vec {}] \
        [s_ans ase::ui::form_is_absent $SIM tran param_step {}] [s_ans ase::ui::form_is_absent $SIM tran dynparam 1] \
        [s_ans ase::ui::form_is_absent $SIM tran param_vec $P3] [s_ans ase::ui::form_is_absent $SIM tran param_step 20u]] \
  {1 1 1 0 0 0}
set plain [dict create type tran enabled 1 step 10u stop 2m]
check {S2 a transient stored before the part has no offence, no schedule and its line} \
  [list [s_ans ase::analysis_emit_check $SIM $plain] [s_ans ase::tsched_on $SIM $plain] [s_ans ase::analysis_line $SIM $plain] \
        [s_ans ase::tsched_words $SIM {} $plain {known 0 why noexe}]] \
  {{} 0 {tran 10u 2m} {}}
} serr]} { check {S0 section S ran to the end} "RAISED:$serr" {} }

# ============================================================================
# SECTION D -- THE DECK'S LINE, AND THE WRITER'S OWN CHECK
# ============================================================================
if {[catch {
set fd1 [fake d_cap $ANS]
use $fd1
ase::sim_caps_clear
check {D1 a ticked box with three pairs: the words stand behind the tran line's own words, and the operating point's line is as it was} \
  [tran_lines [deck_of [bench d1 [list $OPROW [tran $P3]]]]] [list op "tran 10u 2m $WORDS3"]
check {D2 an update step above 0 is written behind the pairs; 0 and an empty step write no such word} \
  [list [tran_lines [deck_of [bench d2 [list [tran $P3 20u]]]]] [tran_lines [deck_of [bench d2 [list [tran $P3 0]]]]] \
        [tran_lines [deck_of [bench d2 [list [tran $P3 {}]]]]]] \
  [list [list "tran 10u 2m $WORDS3 param_step=20u"] [list "tran 10u 2m $WORDS3"] [list "tran 10u 2m $WORDS3"]]
check {D3 the words stand behind the start time, the largest step and uic} \
  [tran_lines [deck_of [bench d3 [list [dict merge [tran $P3 20u] {tstart 1u tmax 5u uic 1}]]]]] \
  [list "tran 10u 2m 1u 5u uic $WORDS3 param_step=20u"]
check {D4 pairs typed in square brackets, with blanks of any kind between them, are written once in brackets with one blank between two numbers} \
  [tran_lines [deck_of [bench d4 [list [tran "  \[ 0   27\t1m 27  1.2m 125 \] "]]]]] [list "tran 10u 2m $WORDS3"]
set dk_plain [deck_of [bench d5 [list $OPROW [dict create type tran enabled 1 step 10u stop 2m]]]]
set dk_kept  [deck_of [bench d5 [list $OPROW [tran $P3 20u 0]]]]
check {D5 an unticked box with pairs and a step still stored: the deck is, byte for byte, the deck of the transient that never had the part} \
  [list [expr {$dk_plain eq $dk_kept}] [string match *.control* $dk_plain] [regexp param $dk_kept]] {1 1 0}
check {D6 two transients of one bench, one with a schedule: each has its own line} \
  [tran_lines [deck_of [bench d6 [list [tran $P3] [dict create type tran enabled 1 step 1u stop 1m]]]]] \
  [list "tran 10u 2m $WORDS3" {tran 1u 1m}]
# the place that writes the words checks them itself
set fa [s_ans ase::sim_features $SIM]
proc words_of {row f} { return [s_ans ase::tsched_words $::SIM {} $row $f] }
check {D7 the writer raises where no answer of the executable states the feature, whatever the reason, and writes the words under an answer that states it} \
  [list [string match {RAISED:ase: the tran analysis changes temp during the run (Dynamic Parameter), and no answer of the simulator states capability.tran-temp, so no line can be written for it} [words_of [tran $P3] {known 0 why noexe}]] \
        [string match RAISED:* [words_of [tran $P3] {known 0 why notasked}]] \
        [string match RAISED:* [words_of [tran $P3] [dict create known 1 later 0 format 1 lines {capability.accuracy 2}]]] \
        [words_of [tran $P3] $fa]] \
  [list 1 1 1 $WORDS3]
set evil {}
foreach w [list {$(touch x)} {`id`} {0;quit} {1m,} {27"} {&} {|} {param_step=1} {1e5e5} {0x10} {1 2} "1\n.end" {$temp} {27)} {+} {.} {--1}] {
  set r [words_of [tran [list 0 27 1m $w]] $fa]
  if {![string match RAISED:* $r]} { lappend evil $w $r }
}
check {D8 a token that is no number in the simulator's own spelling never reaches a line: each text of a list a state file could hold raises} $evil {}
check {D9 a number that is not finite, in the pairs or as the step, raises too} \
  [list [string match RAISED:* [words_of [tran {0 27 1m 1e999}] $fa]] [string match RAISED:* [words_of [tran {0 27 1m 50} -1e999] $fa]]] {1 1}
rename ase::tsched_refusals ase::tsched_refusals_kept_2334
proc ase::tsched_refusals {args} { return {} }
set e10 [deck_of [bench d10 [list [tran {0 27 1m}]]]]
set e10b [deck_of [bench d10 [list [tran {0 27 1m $(id)}]]]]
rename ase::tsched_refusals {} ; rename ase::tsched_refusals_kept_2334 ase::tsched_refusals
check {D10 with the deck's own check taken away the writer's raise is the deck's refusal: no deck comes back, with the words or without them} \
  [list $e10 [string match {RAISED:ase: the tran analysis cannot read '$(id)' as a number for 'Parameter vector', so no line can be written for it; nothing was rendered} $e10b]] \
  [list {RAISED:ase: the tran analysis cannot read the schedule of 'Parameter vector': param_vec has an odd number of values, 3: it takes pairs of a time and a temperature, so no line can be written for it; nothing was rendered} 1]
check {D11 the deck itself refuses a schedule that cannot be read, in the sentence of the form} \
  [deck_of [bench d11 [list [tran {0 27 1m}]]]] \
  {RAISED:ase: the tran analysis (tran1) cannot read the schedule of 'Parameter vector': param_vec has an odd number of values, 3: it takes pairs of a time and a temperature; nothing was rendered}
# the longest line
set lfit [lindex [tran_lines [deck_of [bench d13 [list [tran [many $N1] 20u]]]]] 0]
set nw [expr {[llength [split $lfit]] - 1}]
check {D13 the most pairs that fit: the deck's line holds the words counted for it behind tran, within the adapter's bound, and one pair more would pass it} \
  [list [string match {tran 10u 2m param=temp param_vec=\[0u 27 4u 28 *\] param_step=20u} $lfit] \
        [expr {$nw == 4 + 2 * $N1}] [expr {$WM > 0 && $nw <= $WM}] [expr {$nw + 2 > $WM}]] {1 1 1 1}
check {D14 one pair more: no deck comes back, from the deck's own check, which names the transient by its handle, and from the writer alone} \
  [list [deck_of [bench d14 [list [tran [many $M1] 20u]]]] [words_of [tran [many $M1] 20u] $fa]] \
  [list "RAISED:ase: the tran analysis (tran1) cannot read the schedule of 'Parameter vector': [toomany $M1 $N1]; nothing was rendered" \
        "RAISED:ase: the tran analysis cannot read the schedule of 'Parameter vector': [toomany $M1 $N1], so no line can be written for it"]
set stl [bench d15 [list $OPROW [tran [many $M1] 20u]]]
set rdl [ase::rundir $stl]
file mkdir $rdl
set nll [spit [file join $rdl tsch.spice] $NL]
set befl [lsort [glob -nocomplain -tails -directory $rdl *]]
set rcl [catch {ase::run_deck $stl $nll} errl]
check {D15 one pair more at Run: refused at the run's door in that sentence, nothing is written into the run folder and the executable is not started to run} \
  [list $rcl [expr {[string first "the tran analysis (tran1) cannot read the schedule of 'Parameter vector': [toomany $M1 $N1]" $errl] >= 0}] \
        [lsort [glob -nocomplain -tails -directory $rdl *]] [regexp -all -line {^d$} [slurp $fd1.starts]]] \
  [list 1 1 $befl 0]
# two transients of one bench, told apart
set ODD {param_vec has an odd number of values, 3: it takes pairs of a time and a temperature}
set st2 [bench d16 [list $OPROW [tran $P3] [tran {0 27 1m}]]]
set rows2 [ase::state_get $st2 analyses]
check {D16 two transients of one bench, the second with a schedule that cannot be read: the form's check, the run's door and the deck's own refusal name it by its handle, and none has a sentence for the first} \
  [list [s_ans ase::analysis_emit_check $SIM [lindex $rows2 2] $st2 2] \
        [s_ans ase::analysis_emit_check $SIM [lindex $rows2 1] $st2 1] \
        [s_ans ase::door_refusal_clauses $st2] [deck_of $st2]] \
  [list [list [list schedule param_vec "(tran2) cannot read the schedule of 'Parameter vector': $ODD"]] {} \
        [list "the tran analysis (tran2) cannot read the schedule of 'Parameter vector': $ODD"] \
        "RAISED:ase: the tran analysis (tran2) cannot read the schedule of 'Parameter vector': $ODD; nothing was rendered"]
check {D17 a text that is no number and a box that holds neither on nor off are named by the handle too, where the bench is given; without a bench the sentence is the one of before} \
  [list [s_ans ase::analysis_emit_check $SIM [tran {0 27 abc 50}] [bench d17 [list $OPROW [tran {0 27 abc 50}]]] 1] \
        [s_ans ase::analysis_emit_check $SIM [dict create type tran enabled 1 step 10u stop 2m dynparam yes] [bench d17 [list [dict create type tran enabled 1 step 10u stop 2m dynparam yes]]] 0] \
        [s_ans ase::analysis_emit_check $SIM [tran {0 27 abc 50}]]] \
  [list {{schedule param_vec {(tran1) cannot read 'abc' as a number for 'Parameter vector'}}} \
        {{schedule dynparam {(tran1) 'Dynamic Parameter' must be on or off}}} \
        {{schedule param_vec {cannot read 'abc' as a number for 'Parameter vector'}}}]
use [fake d_lvl2 $ANS_LVL2]
ase::sim_caps_clear
check {D12 an executable that states the feature at a higher level is served the same line} \
  [tran_lines [deck_of [bench d12 [list [tran $P3]]]]] [list "tran 10u 2m $WORDS3"]
# the bound is the executable's own
set fdn [fake d_none $ANS_NONE]
use $fdn
ase::sim_caps_clear
set stn [bench d18 [list $OPROW [tran [many $M1] 20u]]]
set lnone [lindex [tran_lines [deck_of $stn]] end]
set rdn [ase::rundir $stn]
file mkdir $rdn
set rcn [catch {ase::run_deck $stn [spit [file join $rdn tsch.spice] $NL]} errn]
catch {ase::wait $errn}
check {D18 an executable that says its tran line has no bound: one pair more than the careful bound allows gives a deck with every pair on its line; the form's check and the run's door have nothing against the bench, and Run starts the executable} \
  [list [expr {[llength [split $lnone]] - 1 == 4 + 2 * $M1}] [s_ans ase::analysis_emit_check $SIM [tran [many $M1] 20u] $stn 1] \
        [s_ans ase::door_refusal_clauses $stn] $rcn [expr {[regexp -all -line {^d$} [slurp $fdn.starts]] > 0}]] \
  {1 {} {} 0 1}
use [fake d_l40 $ANS_L40]
ase::sim_caps_clear
set l40 [lindex [tran_lines [deck_of [bench d19 [list $OPROW [tran [many $K0]]]]]] end]
set st40 [bench d19b [list $OPROW [tran [many $K1]]]]
check {D19 an executable that states a number: the pairs that fit under it give a deck, within that number of words; one pair more and no deck comes back, the form's check and the run's door refuse it, each in the sentence that names the number} \
  [list [expr {[llength [split $l40]] - 1}] [deck_of $st40] [s_ans ase::analysis_emit_check $SIM [tran [many $K1]] $st40 1] \
        [s_ans ase::door_refusal_clauses $st40]] \
  [list [expr {3 + 2 * $K0}] "RAISED:ase: the tran analysis (tran1) cannot read the schedule of 'Parameter vector': [toomany $K1 $K0 40]; nothing was rendered" \
        [list [list schedule param_vec "(tran1) cannot read the schedule of 'Parameter vector': [toomany $K1 $K0 40]"]] \
        [list "the tran analysis (tran1) cannot read the schedule of 'Parameter vector': [toomany $K1 $K0 40]"]]
# a bench whose own choice of a simulator is another than the one in force
catch {ase::sim_clear}
ase::sim_register tsch2334_own [fake d_own $ANS_L40] -nospiceinit 1
ase::sim_register tsch2334_ses [fake d_ses $ANS_NONE] -nospiceinit 1
ase::sim_caps_clear
ase::sim_select tsch2334_own
set kown [dget [s_ans ase::sim_features $SIM] known]
ase::sim_select tsch2334_ses
set kses [dget [s_ans ase::sim_features $SIM] known]
set sto [ase::sim_choice_set [bench d20 [list $OPROW [tran [many $K1]]]] entry tsch2334_own]
set d20a [list [s_ans ase::analysis_emit_check $SIM [tran [many $K1]] $sto 1] [says [many $K1]] [s_ans ase::sim_selected]]
ase::sim_select tsch2334_own
set sts2 [ase::sim_choice_set [bench d20 [list $OPROW [tran [many $K1]]]] entry tsch2334_ses]
set d20b [list [s_ans ase::analysis_emit_check $SIM [tran [many $K1]] $sts2 1] [says [many $K1]] [s_ans ase::sim_selected]]
set R19 "$K1 pairs, lowest 27 and highest [expr {26 + $K1}] degrees C, a step at the time of each"
check {D20 a bench whose own simulator is another than the one in force, both asked: the form's check of that bench judges the length with the answer of the bench's own simulator, the line read with no bench with the answer of the one in force, and the one in force is still in force; the same with the two changed over} \
  [list [list $kown $kses] $d20a $d20b] \
  [list {1 1} [list [list [list schedule param_vec "(tran1) cannot read the schedule of 'Parameter vector': [toomany $K1 $K0 40]"]] $R19 tsch2334_ses] \
        [list {} [toomany $K1 $K0 40] tsch2334_own]]
} derr]} { check {D0 section D ran to the end} "RAISED:$derr" {} }

# ============================================================================
# SECTION N -- NOT OFFERED: THE RUN IS REFUSED BEFORE ANYTHING IS WRITTEN
# ============================================================================
if {[catch {
set NOEXE [expr {$STOCKPLAIN ? $STOCK : [fake n_noswitch]}]
say "note: section N runs on $NOEXE"
use $NOEXE
ase::sim_caps_clear
set st [bench n1 [list $OPROW [tran $P3 20u]]]
set rd [ase::rundir $st]
file mkdir $rd
set nlf [spit [file join $rd tsch.spice] $NL]
spit [file join $rd older.txt] "a file of an earlier run\n"
set before [lsort [glob -nocomplain -tails -directory $rd *]]
set n0 [nstarts]
set ::echoed {}
proc echo_note {cmd op} { lappend ::echoed [lindex $cmd 1] }
trace add execution ::ase::echo enter echo_note
set rc [catch {ase::run_deck $st $nlf} err]
set ech1 $::echoed
set after [lsort [glob -nocomplain -tails -directory $rd *]]
set line [lindex [lsearch -all -inline -glob [split $err "\n"] {ase: the tran analysis*}] 0]
set whyw [s_ans ase::preflight_kept_why $err run 0]
set NOSW "the tran analysis (tran1) changes temp during the run (Dynamic Parameter): $NOEXE gives no readable answer when asked what it has (an older build has no switch for that), so this is not offered with it. Choose a newer build of the simulator in Setup > Simulators…, or press Detect in its entry there to ask this file again, or untick Dynamic Parameter"
check {N1 a bench with a schedule on an executable without the feature is refused: one sentence names the transient, the executable's file, the reason in its own words with its cure, and the second cure} \
  [list $rc $line] [list 1 "ase: $NOSW"]
check {N1b the raise is that one sentence, and so is what the Command window gets: the gate's older line about a run that "would have started and produced nothing" is said in neither place} \
  [list [llength [split $err "\n"]] [regexp {produced nothing} $err] \
        [llength [lsearch -all -glob $ech1 {ase: the tran analysis*changes temp during the run*}]] \
        [llength [lsearch -all -glob $ech1 {*produced nothing*}]]] {1 0 1 0}
set ::echoed {}
set rcb [catch {ase::run_deck [bench n1c [list $OPROW [tran {0 27 1m} 20u]]] $nlf} errb]
set echc $::echoed
trace remove execution ::ase::echo enter echo_note
check {N1c a schedule that cannot be read is refused at the run's door too, beside it, with the older line as for a bound of the form: the simulator would end the run on that line} \
  [list $rcb [regexp {changes temp during the run} $errb] [regexp {cannot read the schedule of 'Parameter vector': param_vec has an odd number of values, 3} $errb] \
        [regexp {so the run would have started and produced nothing for it} $errb] \
        [llength [lsearch -all -glob $echc {*so the run would have started and produced nothing for it*}]]] {1 1 1 1 1}
set cst $st
dict set cst sweep [dict create enabled 1 axes [list [dict create kind temp values {27 50}]]]
check {N1d a campaign on the bench is refused with the conclusion first and the clause, which ends with its cure, behind it} \
  [lsearch -all -inline -index 0 [s_ans ase::campaign_refusals $SIM $cst] noanalysis] \
  [list [list noanalysis refuse "no point would run: $NOSW" {}]]
check {N2 nothing was written or started: the run folder holds what it held, the older file as it was, and the executable was asked once} \
  [list [expr {$before eq $after}] $after [slurp [file join $rd older.txt]] [expr {[nstarts] - $n0}]] \
  [list 1 {older.txt tsch.spice} "a file of an earlier run\n" 1]
check {N3 the sentence for the window says that nothing ran and where to cure it} \
  [regexp {^Not run: the tran analysis \(tran1\) changes temp during the run \(Dynamic Parameter\): .*, or untick Dynamic Parameter\. Nothing was written or started.* Correct it in Analyses > Choose…$} \
     $whyw] 1
set n1 [nstarts]
set rc2 [catch {ase::run_deck $st $nlf} err2]
check {N4 a second press is refused the same way and starts nothing: what the program said is kept} \
  [list $rc2 [expr {[nstarts] - $n1}] [expr {$err2 eq $err}]] {1 0 1}
check {N5 the deck itself refuses too, for a caller that reaches it past the door} \
  [expr {[deck_of $st] eq "RAISED:ase: $NOSW; nothing was rendered"}] 1
set stu [bench n6 [list $OPROW [tran $P3 20u 0]]]
check {N6 the cure the sentence names: with the box unticked the same bench has no offence and its deck is written, with no word of the schedule} \
  [list [s_ans ase::door_refusal_clauses $stu] [regexp param_vec [deck_of $stu]] [string match *.control* [deck_of $stu]]] {{} 0 1}
set b7 [bench n7 [list $OPROW [tran $P3 20u 1 0]]]
check {N7 a transient that is switched off is not held against the bench: the door has no sentence for it, and it is no row the executable is asked for} \
  [list [s_ans ase::door_refusal_clauses $b7] [s_ans ase::tsched_rows $SIM $b7]] {{} {}}
# an executable that has the switch and does not state the feature
set fnc [fake n_nocapline $ANS_NOCAP]
use $fnc
ase::sim_caps_clear
check {N8 an executable that says what it has and does not state the feature: refused in that reason's own sentence} \
  [deck_of [bench n8 [list [tran $P3]]]] \
  "RAISED:ase: the tran analysis (tran1) changes temp during the run (Dynamic Parameter): $fnc says what it has and does not state capability.tran-temp as a level of 1 or more (it states no such line), so this is not offered with it. Choose a build that states it in Setup > Simulators…, or untick Dynamic Parameter; nothing was rendered"

# no simulator found: no entry, and no ngspice on the PATH
catch {ase::sim_clear}
set savedpath $::env(PATH)
set ebin [file join $scratch emptybin]
file mkdir $ebin
foreach t {sh cat timeout sleep env} {
  set pp [lindex [auto_execok $t] 0]
  if {$pp ne {}} { catch {file link -symbolic [file join $ebin $t] $pp} }
}
set ::env(PATH) $ebin
## (what auto_execok remembers is let go, and nothing else: `auto_reset` would
## also take away Tk's own procs, which the keys of section U need)
array unset ::auto_execs
set nx [catch {
  set stx [bench n9 [list $OPROW [tran $P3]]]
  set rdx [ase::rundir $stx]
  file mkdir $rdx
  set nlx [spit [file join $rdx tsch.spice] $NL]
  set bx [lsort [glob -nocomplain -tails -directory $rdx *]]
  set dcl [s_ans ase::door_refusal_clauses $stx]
  set rcx [catch {ase::run_deck $stx $nlx} errx]
  set ax [lsort [glob -nocomplain -tails -directory $rdx *]]
  set dkx [deck_of $stx]
  set edx [file join $scratch export_n9]
  set exx [s_ans ase::optexport $stx $edx [dict create netlist_text $NL]]
  set nfx [llength [glob -nocomplain -directory $edx *]]
  set stp [bench n10 [list $OPROW [tran {} {} 0]]]
  set plain9 [list [s_ans ase::door_refusal_clauses $stp] [regexp param_vec [deck_of $stp]] [string match *.control* [deck_of $stp]]]
} nxe]
set ::env(PATH) $savedpath
array unset ::auto_execs
if {$nx} { error $nxe }
set NOEX "the tran analysis (tran1) changes temp during the run (Dynamic Parameter): No simulator program was found, so this is not offered. Choose one in Setup > Simulators…, or untick Dynamic Parameter"
check {N9 no simulator found: the door refuses in that reason's own sentence with both cures, Run raises that one sentence and the run folder holds what it held, the deck is not shown and the export writes no file} \
  [list $dcl [list $rcx $errx] [expr {$bx eq $ax}] $ax [expr {$dkx eq "RAISED:ase: $NOEX; nothing was rendered"}] [regexp {^RAISED:.*changes temp during the run \(Dynamic Parameter\): No simulator program was found} $exx] $nfx] \
  [list [list $NOEX] [list 1 "ase: $NOEX"] 1 tsch.spice 1 1 0]
check {N10 a bench without a schedule is held by none of it there: no sentence at the door, its deck rendered, no word of a schedule} $plain9 {{} 0 1}
# the editor chosen as simulator
use [info nameofexecutable]
ase::sim_caps_clear
set edp [dget [s_ans ase::sim_features $SIM] exe]
check {N11 with the editor chosen as simulator the door says the editor's own sentence} \
  [s_ans ase::door_refusal_clauses [bench n11 [list $OPROW [tran $P3]]]] \
  [list "the tran analysis (tran1) changes temp during the run (Dynamic Parameter): $edp is xschem itself, not a simulator, so it was not asked what it has and this is not offered with it. Point the entry at a simulator program in Setup > Simulators…, or untick Dynamic Parameter"]
# no program to bound the question with
set fnt [fake n_nocap $ANS]
use $fnt
ase::sim_caps_clear
rename ::ase::cap_timeout_cmd ::ase::cap_timeout_cmd_2334
proc ::ase::cap_timeout_cmd {} { return {} }
set ncx [catch {
  set stc [bench n12 [list $OPROW [tran $P3]]]
  set dnc [s_ans ase::door_refusal_clauses $stc]
  set enc [deck_of $stc]
} ncxe]
rename ::ase::cap_timeout_cmd {} ; rename ::ase::cap_timeout_cmd_2334 ::ase::cap_timeout_cmd
if {$ncx} { error $ncxe }
set NOCAP "the tran analysis (tran1) changes temp during the run (Dynamic Parameter): $fnt cannot be asked what it has on this machine yet: there is no timeout program to end a question that gets no answer, so this is not offered for now. Install timeout (GNU coreutils), then open this form again to ask it, or untick Dynamic Parameter"
check {N12 with no program to bound the question the executable is not started, and the door and the deck refuse in that reason's sentence} \
  [list $dnc [expr {$enc eq "RAISED:ase: $NOCAP; nothing was rendered"}] [starts $fnt]] [list [list $NOCAP] 1 0]
# the program gives no answer in time
set fslow [fake n_slow $ANS {exec sleep 30}]
use $fslow
ase::sim_caps_clear
update
set sts [bench n13 [list $OPROW [tran $P3]]]
set rds [ase::rundir $sts]
file mkdir $rds
set nls [spit [file join $rds tsch.spice] $NL]
set bs [lsort [glob -nocomplain -tails -directory $rds *]]
set s0 [starts $fslow]
set rcs [catch {ase::run_deck $sts $nls} errs]
set MOM "the tran analysis (tran1) changes temp during the run (Dynamic Parameter), and $fslow did not say what it has this time (no answer in time)"
check {N13 an executable that gives no answer in time: the door asks a second time by itself, once, then refuses in the moment's own words with one cure, to press Run again; nothing was written} \
  [list $rcs $errs [expr {[starts $fslow] - $s0}] [expr {$bs eq [lsort [glob -nocomplain -tails -directory $rds *]]}]] \
  [list 1 "ase: $MOM: press Run again" 2 1]
check {N14 the window's sentence for it sends nobody to a form: it ends with that nothing was written or started} \
  [s_ans ase::preflight_kept_why $errs run 0] "Not run: $MOM: press Run again. Nothing was written or started."
update
set s1 [starts $fslow]
check {N15 the deck's own refusal for it says to do it again, after two asks of its own} \
  [list [deck_of $sts] [expr {[starts $fslow] - $s1}]] [list "RAISED:ase: $MOM: do it again; nothing was rendered" 2]
update
set edm [file join $scratch export_n16]
set exm [s_ans ase::optexport $sts $edm [dict create netlist_text $NL]]
set cm $sts
dict set cm sweep [dict create enabled 1 axes [list [dict create kind temp values {27 50}]]]
set crm [lsearch -all -inline -index 0 [s_ans ase::campaign_refusals $SIM $cm] noanalysis]
check {N16 every door that is not Run says to do it again: Export for Optimizer, which writes no file, and a campaign's start} \
  [list $exm [llength [glob -nocomplain -directory $edm *]] $crm] \
  [list "RAISED:ase: $MOM: do it again" 0 [list [list noanalysis refuse "no point would run: $MOM: do it again" {}]]]
update
# a schedule past the careful bound, and nothing kept about that executable
set stq [bench n19 [list $OPROW [tran $LQ]]]
set rdq [ase::rundir $stq]
file mkdir $rdq
set nlq [spit [file join $rdq tsch.spice] $NL]
set bq [lsort [glob -nocomplain -tails -directory $rdq *]]
set s2 [starts $fslow]
set quiet [list [says $LQ] [s_ans ase::analysis_emit_check $SIM [tran $LQ] $stq 1] [expr {[starts $fslow] - $s2}]]
set rcq [catch {ase::run_deck $stq $nlq} errq]
set NOWORD {RAISED:ase: the tran analysis changes temp during the run (Dynamic Parameter), and no answer of the simulator states capability.tran-temp, so no line can be written for it}
check {N19 six hundred pairs and an executable of which nothing is kept: the line a form shows and the form's check read the pairs, say nothing of a length and start nothing; the run's door says its one reason, that there was no answer in time, and writes nothing; the deck's door renders nothing; the place that writes the words raises under every answer that does not state the schedule} \
  [list $quiet [list $rcq $errq [expr {$bq eq [lsort [glob -nocomplain -tails -directory $rdq *]]}]] [deck_of $stq] \
        [words_of [tran $LQ] {known 0 why deadline}] [words_of [tran $LQ] {known 0 why notasked}] [words_of [tran $LQ] {}]] \
  [list [list $RQ {} 0] [list 1 "ase: $MOM: press Run again" 1] "RAISED:ase: $MOM: do it again; nothing was rendered" \
        $NOWORD $NOWORD $NOWORD]
update
# the same schedule, and an executable that is late once and answers when asked again
set flq [fake n_late_long $ANS [late_once n_late_long]]
use $flq
ase::sim_caps_clear
update
set stll [bench n20 [list $OPROW [tran $LQ]]]
set s0 [starts $flq]
set bef [says $LQ]
set dll [deck_of $stll]
check {N20 the same pairs and an executable that is late once: before a door asks, nothing is said of a length; the deck's door asks twice, judges the length with the answer it got, in the sentence of the careful bound, and renders nothing; the line a form shows then says the same} \
  [list $bef [expr {[starts $flq] - $s0}] $dll [says $LQ]] \
  [list $RQ 2 "RAISED:ase: the tran analysis (tran1) cannot read the schedule of 'Parameter vector': [toomany 600 $N0]; nothing was rendered" [toomany 600 $N0]]
update
# late once, in time when asked again
set flate [fake n_late $ANS [late_once n_late]]
use $flate
ase::sim_caps_clear
update
set stl [bench n17 [list $OPROW [tran $P3]]]
set s0 [starts $flate]
set dkl [deck_of $stl]
check {N17 an executable that is late once and answers when asked again: two starts, nothing is held against the schedule, and the deck has the words} \
  [list [expr {[starts $flate] - $s0}] [s_ans ase::door_refusal_clauses $stl] [tran_lines $dkl]] \
  [list 2 {} [list op "tran 10u 2m $WORDS3"]]
use $NOEXE
ase::sim_caps_clear
# what an ngspice without the feature does with the words: it is why the run
# is refused. Said as notes and held by no row: what another package's program
# does is not this tree's to keep green.
if {!$STOCKPLAIN} {
  say "note: N18 no stock ngspice at $STOCK that does not state capability.tran-temp: what an ngspice without the feature does with the words was not measured here"
} else {
  proc stock_end {tag words} {
    set d [file join $::scratch stock_$tag.cir]
    spit $d "* stock $tag\ni1 0 n 1m\nr1 n 0 1k tc1=1m\n.control\ntran 10u 2m $words\nprint length(time) v(n)\[length(time)-1\]\n.endc\n.end\n"
    lassign [sim_run $::STOCK $d] rc out
    set n {} ; set v {}
    regexp -line {^length\(time\) = (\S+)} $out -> n
    regexp -line {^v\(n\)\[length\(time\)-1\] = (\S+)} $out -> v
    return [list $rc $n $v [regexp -all -nocase {schedule|param} $out] [regexp -nocase {unknown parameter} $out]]
  }
  set s0 [stock_end plain uic]
  set s1 [stock_end sched "uic $WORDS3 param_step=20u"]
  set s2 [stock_end nouic "$WORDS3 param_step=20u"]
  ## each list: status, time points, the node at the end, lines that name the
  ## schedule or a parameter, 1 where it says `unknown parameter`
  say "note: N18 $STOCK, the line behind uic: without the words {$s0}, with them {$s1}. Measured here: [expr {[lindex $s0 0] == 0 && [lindex $s1 0] == 0 && [lindex $s1 3] == 0 && [lindex $s0 1] ne {} && [lrange $s0 1 2] eq [lrange $s1 1 2] ? {it takes the words, ends with status 0, says not one word about them and gives the run of the line without them, at one temperature} : {it does something else with the words than it did when this suite was written}}]"
  say "note: N18b $STOCK, the same words with no uic: {$s2}. Measured here: [expr {[lindex $s2 4] == 1 && [lindex $s2 1] eq {} ? {it says that it does not know a word of the line, and runs no transient} : {it does something else with the words than it did when this suite was written}}]"
}
} nerr]} { check {N0 section N ran to the end} "RAISED:$nerr" {} }

# ============================================================================
# SECTION C -- A CAMPAIGN WHOSE AXES HOLD THE TEMPERATURE
# ============================================================================
if {[catch {
use [fake c_cap $ANS]
ase::sim_caps_clear
proc camp {rows axes} {
  set st [bench c1 $rows]
  dict set st sweep [dict create enabled 1 axes $axes]
  return $st
}
# the campaign's notes that speak of a schedule
proc cnotes {st} {
  set out {}
  set all [s_ans ase::campaign_notes $::SIM $st]
  if {[string match RAISED:* $all] || $all eq {NOPROC}} { return $all }
  foreach n $all { if {[string match {*schedule of the temperature*} $n]} { lappend out $n } }
  return $out
}
set TAX [list [dict create kind temp values {27 50}]]
set VAX [list [dict create kind var name vdd values {1.6 1.8}]]
proc cnote {t0 how} {
  return "campaign: (tran1) has a schedule of the temperature (Dynamic Parameter), which sets the temperature of that analysis from its first pair's time on ($t0), the same at every point: $how; every other analysis of a point runs at the point's temperature"
}
set c_tick [camp [list $OPROW [tran $P3 20u]] $TAX]
set c_plain [camp [list $OPROW [tran $P3 20u 0]] $TAX]
check {C1 a campaign whose axes hold the temperature, on a bench whose transient has a schedule: one note, the last, says that the schedule sets that transient's temperature from its first pair's time on at every point; with a first pair later than 0 the points differ in it before that time, with a first pair at 0 not at all} \
  [list [cnotes [camp [list $OPROW [tran {1m 27 1.2m 125}]] $TAX]] [cnotes $c_tick] \
        [lindex [s_ans ase::campaign_notes $SIM $c_tick] end]] \
  [list [list [cnote 1m {the points differ in it only before that time}]] [list [cnote 0 {the points do not differ in it at all}]] \
        [cnote 0 {the points do not differ in it at all}]]
check {C2 no such note without a ticked box, for a transient that is switched off, with no axis of the temperature, or with no campaign; and the notes of before are what they were} \
  [list [cnotes $c_plain] [cnotes [camp [list $OPROW [tran $P3 {} 1 0]] $TAX]] [cnotes [camp [list $OPROW [tran $P3]] $VAX]] \
        [cnotes [bench c2 [list $OPROW [tran $P3]]]] \
        [expr {[lrange [s_ans ase::campaign_notes $SIM $c_tick] 0 end-1] eq [s_ans ase::campaign_notes $SIM $c_plain]}]] \
  {{} {} {} {} 1}
check {C3 it is a note and no refusal: the campaign with the ticked box is refused for nothing the one without is not} \
  [list [expr {[s_ans ase::campaign_refusals $SIM $c_tick] eq [s_ans ase::campaign_refusals $SIM $c_plain]}] \
        [lsearch -index 0 [s_ans ase::campaign_refusals $SIM $c_tick] noanalysis]] {1 -1}
} cerr]} { check {C0 section C ran to the end} "RAISED:$cerr" {} }

# ============================================================================
# SECTION Q -- THE EXECUTABLE IS ASKED ONCE, AND NOT AT ALL WITHOUT A SCHEDULE
# ============================================================================
if {[catch {
set fq [fake q_cap $ANS]
use $fq
ase::sim_caps_clear
set plain [bench q1 [list $OPROW [tran {} {} 0]]]
deck_of $plain
s_ans ase::door_refusal_clauses $plain
s_ans ase::analysis_emit_check $SIM [tran {} {} 0] $plain 1
set kept [bench q1b [list $OPROW [tran $P3 20u 0]]]
deck_of $kept
check {Q1 a bench with no schedule, and one whose box is unticked over stored pairs: the deck, the door and the check start no program} [starts $fq] 0
set sch [bench q2 [list $OPROW [tran $P3]]]
s_ans ase::analysis_emit_check $SIM [tran $P3] $sch 1
s_ans ase::door_refusal_clauses $sch
check {Q2 the check of a row and the door's clauses read what is kept: with a schedule and nothing asked yet they start nothing, and hold nothing against the row} \
  [list [starts $fq] [s_ans ase::door_refusal_clauses $sch]] {0 {}}
deck_of $sch
check {Q3 the deck of a bench with a schedule asks the executable, once} [starts $fq] 1
deck_of $sch ; deck_of $sch
s_ans ase::preset_answer_run $SIM $sch
check {Q4 and never again while its file is the same: three more decks and a run's door start nothing} [starts $fq] 1
set off [bench q5 [list $OPROW [tran $P3 {} 1 0]]]
set fq2 [fake q_cap2 $ANS]
use $fq2
ase::sim_caps_clear
deck_of $off
check {Q5 a schedule of a transient that is switched off asks for nothing} [starts $fq2] 0
} qerr]} { check {Q0 section Q ran to the end} "RAISED:$qerr" {} }

# ============================================================================
# SECTION O -- THE STATES OF BEFORE
# ============================================================================
if {[catch {
set fo [fake o_cap $ANS]
use $fo
ase::sim_caps_clear
set C [test_corpus_files $repo *.state]
test_corpus_note $C "the committed .state corpus"
set nfiles 0 ; set nrows 0 ; set withkey {} ; set gained {} ; set asks {}
foreach f [dict get $C files] {
  if {[file pathtype $f] ne {absolute}} { set f [file join $repo $f] }
  if {![file isfile $f]} { continue }
  if {[catch {ase::state_load $f} st]} { continue }
  incr nfiles
  set had 0
  foreach r [ase::state_get $st analyses] {
    incr nrows
    foreach k {dynparam param_vec param_step} { if {[dict exists $r $k]} { set had 1 } }
  }
  if {$had} { lappend withkey [file tail $f] }
  ## what a save of the loaded state writes names the part only where the file did
  if {[regexp -all {dynparam|param_vec|param_step} [ase::state_serialize $st]] \
        != [regexp -all {dynparam|param_vec|param_step} [slurp $f]]} { lappend gained [file tail $f] }
  if {[llength [s_ans ase::tsched_rows $SIM $st]]} { lappend asks [file tail $f] }
}
say "note: O1 read $nfiles state files with $nrows analysis rows"
check {O1 the states of before were read: at least one file, at least one row} \
  [list [expr {$nfiles > 0}] [expr {$nrows > 0}]] {1 1}
check {O2 none of them holds a key of the part, none asks a run's door for the executable, a save of none of them gains one, and reading them all started no program} \
  [list $withkey $asks $gained [starts $fo]] {{} {} {} 0}
} oerr]} { check {O0 section O ran to the end} "RAISED:$oerr" {} }

# ============================================================================
# SECTION R -- THE FORM'S REASONS AGAINST THE SIMULATOR'S OWN WORDS
# ============================================================================
if {$TEXE eq {}} {
  say "skip: R1..R3 -- no ngspice that states capability.tran-temp at a level of 1 or more (looked at: $LOOKED): the form's reasons were not held against the simulator's own"
} else {
if {[catch {
# the simulator's reason for a card with these words: the line of its output
# that begins with the word it blames
proc sim_reason {tag pv ps} {
  set d [file join $::scratch reason_$tag.cir]
  set card ".tran 10u 2m param=temp param_vec=\[$pv\]"
  if {$ps ne {}} { append card " param_step=$ps" }
  spit $d "* reason $tag\ni1 0 n 1m\nr1 n 0 1k tc1=1m\n$card\n.print tran v(n)\n.end\n"
  lassign [sim_run $::TEXE $d] rc out
  set why {}
  regexp -line {^(param_(?:vec|step) [^\n]*)$} $out -> why
  return [list $rc $why]
}
set differ {} ; set nreason 0
foreach {id pv ps why} $REASONS {
  lassign [sim_reason $id $pv $ps] rc simwhy
  incr nreason
  if {$rc == 0 || $simwhy ne [says $pv $ps]} { lappend differ $id [list $rc $simwhy] }
}
say "note: R1 held $nreason typed lines against $TEXE"
check {R1 every typed line of the table: the simulator ends its run on it, and its reason is, word for word, the one the form gives} \
  [list [expr {$nreason > 0}] $differ] {1 {}}
# a schedule that reads: the simulator's own line when the analysis begins
proc sim_note {tag pv ps} {
  set d [file join $::scratch note_$tag.cir]
  set card ".tran 10u 2m param=temp param_vec=\[$pv\]"
  if {$ps ne {}} { append card " param_step=$ps" }
  spit $d "* note $tag\ni1 0 n 1m\nr1 n 0 1k tc1=1m\n$card\n.print tran v(n)\n.end\n"
  lassign [sim_run $::TEXE $d] rc out
  set note {}
  regexp -line {^Note: schedule of the temperature: ([^\n]*)$} $out -> note
  return [list $rc $note]
}
set same 0 ; set ran 0 ; set shown {}
foreach {tag pv ps} [list a $P3 {} b $P3 20u c {1m 50} {} d {0 27 1ms 50 1.5m 60} 0 e {0.3u 27 300n 50} {}] {
  lassign [sim_note $tag $pv $ps] rc note
  if {$rc == 0 && $note ne {}} { incr ran }
  if {$note eq [says $pv $ps]} { incr same } else { lappend shown $tag $note [says $pv $ps] }
}
say "note: R2 of five schedules that read, the form's line is the simulator's own for $same (the simulator's words are its build's; where they differ: {$shown})"
check {R2 five schedules the form reads (three pairs, with a step, one pair, letters behind a scale factor, two times one figure apart): the simulator runs each and says its line that begins `Note: schedule of the temperature`} \
  $ran 5
# THE SPELLINGS OF A NUMBER, AGAINST THE SIMULATOR: each one of the table on a
# tran line of a command block (the road ASE-L writes), as a temperature (one
# pair: a list that reads is run and the simulator says its line), as a time
# (twice in a list: a number is refused for times that do not rise, with its
# value) and as the update step (behind three values: a number is refused for
# the odd count, a text that is none for itself). The simulator's errors come
# with the line they blame, in small letters; its line about a schedule that
# reads comes before the mark that follows the line.
set d [file join $scratch spell.cir]
set txt "* spellings of a number\ni1 0 n 1m\nr1 n 0 1k tc1=1m\n.control\n"
set k 0 ; array unset ::SL
foreach {s v} $SPELL {
  incr k
  ## (a stop time of its own for each spelling: two spellings that differ
  ## only in the size of their letters are then two lines)
  set stop "[expr {100 + $k}]u"
  set lt "tran 10u $stop param=temp param_vec=\[0 $s\]"
  set ltm "tran 10u $stop param=temp param_vec=\[$s 27 $s 50\]"
  set lst "tran 10u $stop param=temp param_vec=\[0 27 50u\] param_step=$s"
  append txt "$lt\necho @@ $k\n$ltm\n$lst\n"
  set ::SL([string tolower $lt]) [list $k temp]
  set ::SL([string tolower $ltm]) [list $k time]
  set ::SL([string tolower $lst]) [list $k step]
}
append txt ".endc\n.end\n"
spit $d $txt
lassign [sim_run $TEXE $d] src sout
array unset ::SA
set note {} ; set err {}
foreach l [split [string map [list \r \n] $sout] \n] {
  if {[regexp {^Note: schedule of the temperature: (.*)$} $l -> n]} { set note $n ; continue }
  if {[regexp {^@@ ([0-9]+)$} $l -> i]} { if {$note ne {}} { set ::SA($i,temp) [list reads $note] } ; set note {} ; continue }
  if {[regexp {^Error: *(.*)$} $l -> e]} { set err $e ; continue }
  if {[regexp {^in +\.(tran .*)$} $l -> tl] && $err ne {}} {
    set tl [string trim $tl]
    if {[info exists ::SL($tl)]} { lassign $::SL($tl) i w ; set ::SA($i,$w) [list error $err] }
    set err {}
  }
}
proc sim_said {i w} { return [expr {[info exists ::SA($i,$w)] ? $::SA($i,$w) : {nothing}}] }
set k 0 ; set passbad {} ; set stricter {} ; set both 0 ; set same 0
foreach {s v} $SPELL {
  incr k
  set st [sim_said $k temp] ; set sm [sim_said $k time] ; set ss [sim_said $k step]
  set simno [expr {[string match {*value that is no number*} [lindex $st 1]] || [string match {*value that is no number*} [lindex $sm 1]]
                   || [string match {*value that is no number*} [lindex $ss 1]]}]
  if {$v eq {-}} {
    if {$simno} { incr both } else { lappend stricter $s }
    continue
  }
  ## the form reads it: the simulator must read it, and as the same number
  set ft [says "0 $s"] ; set fm [says "$s 27 $s 50"]
  if {$simno || [lindex $st 1] ne $ft || [lindex $sm 1] ne $fm || [lindex $ss 0] ne {error} \
      || ![string match {param_vec has an odd number of values, 3:*} [lindex $ss 1]]} {
    lappend passbad $s [list $st $sm $ss]
  } else { incr same }
}
say "note: R3 on $TEXE: of the spellings the form reads, $same are read by the simulator as the same number as a temperature and as a time, and as a number as the update step (this deck shows a number or none there, not which number); of those the form refuses, the simulator calls $both no number too, and [llength $stricter] it calls so in none of the three places (the form is the stricter there: [join $stricter { }])"
check {R3 the spellings of a number against the simulator: every one the form reads is read by the simulator as the same number as a temperature and as a time, and as the update step as a number or none (which number, this deck does not show); none that the form passes is called no number by it} \
  [list [expr {$same > 0}] $passbad] {1 {}}
} rerr]} { check {R0 section R ran to the end} "RAISED:$rerr" {} }
}

# ============================================================================
# SECTION P -- THAT IT ACTS: REAL RUNS THROUGH ASE-L
# ============================================================================
# the transient of a rawfile ASE-L wrote: {time-list node-list}, from the block
# `Transient Analysis` (binary, real: one row of doubles per point)
proc raw_tran {path node {nth 0}} {
  set d [slurp $path]
  set a -1
  for {set k 0} {$k <= $nth} {incr k} {
    set a [string first "Plotname: Transient Analysis" $d [expr {$a + 1}]]
    if {$a < 0} { return {} }
  }
  set h [string range $d $a end]
  if {![regexp {No\. Variables:\s*([0-9]+)} $h -> nv] || ![regexp {No\. Points:\s*([0-9]+)} $h -> np]} { return {} }
  set b [string first "Binary:\n" $h]
  if {$b < 0} { return {} }
  set head [string range $h 0 $b]
  set it -1 ; set in -1
  foreach l [split $head "\n"] {
    if {[regexp {^\s+([0-9]+)\s+(\S+)\s+\S+} $l -> i name]} {
      if {[string equal -nocase $name time]} { set it $i }
      if {[string equal -nocase $name $node]} { set in $i }
    }
  }
  if {$it < 0 || $in < 0} { return {} }
  binary scan [string range $h [expr {$b + 8}] [expr {$b + 8 + $nv * $np * 8 - 1}]] d* vals
  if {[llength $vals] != $nv * $np} { return {} }
  set ts {} ; set vs {}
  for {set k 0} {$k < $np} {incr k} {
    lappend ts [lindex $vals [expr {$k * $nv + $it}]]
    lappend vs [lindex $vals [expr {$k * $nv + $in}]]
  }
  return [list $ts $vs]
}
# the node's value at the last timepoint at or before `t`
proc at {tv t} {
  lassign $tv ts vs
  set v {}
  foreach x $ts y $vs { if {$x <= $t} { set v $y } }
  return $v
}
proc real_run {tag rows} {
  set st [bench $tag $rows]
  set rd [ase::rundir $st]
  file mkdir $rd
  set nlf [spit [file join $rd tsch.spice] $::NL]
  set rc NORUN
  if {[catch {set rc [ase::wait [ase::run_deck $st $nlf]]} e]} { set rc "RAISED:[lindex [split $e "\n"] 0]" }
  set log {}
  foreach f [glob -nocomplain -directory $rd *_ase.log] { append log [slurp $f] }
  set raw [lindex [glob -nocomplain -directory $rd *.raw] 0]
  set tv {}
  if {$raw ne {}} { set tv [raw_tran $raw v(n)] }
  return [dict create rc $rc notes [regexp -all -inline -line {^Note: schedule of the temperature[^\n]*$} $log] tv $tv \
            errs [regexp -all -inline -line {^[^\n]*(?:[Ee]rror|refused)[^\n]*$} $log] log $log]
}
proc near {a b tol} { return [expr {$a ne {} && $b ne {} && abs($a - $b) <= $tol}] }
if {$TEXE eq {}} {
  say "skip: P1..P12 -- no ngspice that states capability.tran-temp at a level of 1 or more (looked at: $LOOKED): the real runs with a schedule were not made"
} else {
if {[catch {
use $TEXE
ase::sim_caps_clear
# a moment's refusal (a loaded machine) is not the executable's answer: asked again, with a bound
for {set i 0} {$i < 5} {incr i} {
  set fa [s_ans ase::sim_features $SIM]
  if {[dget $fa known] eq {1}} { break }
  say "note: P the executable did not answer at try [expr {$i + 1}] ([dget $fa why]); asked again"
  update ; after 300
}
# no schedule; a step to 127 degrees at 1 ms; the line from 27 at 1 ms to 127
# at 2 ms, updated every 100 us
set RA [real_run p_none [list $OPROW [tran {} {} 0]]]
set RB [real_run p_step [list $OPROW [tran {1m 127}]]]
set RC [real_run p_line [list $OPROW [tran {0 27 1m 27 2m 127} 100u]]]
set RD [real_run p_hold [list $OPROW [tran {0 27 1m 27 2m 127}]]]
proc pts {r} { return [llength [lindex [dict get $r tv] 0]] }
say "note: P1 on $TEXE (figures of that build and of this bench, held by no row): time points none [pts $RA], step [pts $RB], line [pts $RC], hold [pts $RD]; the node at 0.5 ms / 1.55 ms / the end: none [at [dict get $RA tv] 0.5e-3] [at [dict get $RA tv] 1.55e-3] [at [dict get $RA tv] 1]; step [at [dict get $RB tv] 0.5e-3] [at [dict get $RB tv] 1.55e-3] [at [dict get $RB tv] 1]; line [at [dict get $RC tv] 0.5e-3] [at [dict get $RC tv] 1.55e-3] [at [dict get $RC tv] 1]; hold [at [dict get $RD tv] 1.55e-3] [at [dict get $RD tv] 1]"
check {P1 the four runs end well and each gave a transient to read} \
  [list [dict get $RA rc] [dict get $RB rc] [dict get $RC rc] [dict get $RD rc] \
        [expr {[pts $RA] > 0 && [pts $RB] > 0 && [pts $RC] > 0 && [pts $RD] > 0}]] {0 0 0 0 1}
check {P2 the run's log has the simulator's own line about the schedule for each of the three runs with one, once, and none for the run without} \
  [list [llength [dict get $RA notes]] [llength [dict get $RB notes]] [llength [dict get $RC notes]] [llength [dict get $RD notes]]] {0 1 1 1}
set a_end [at [dict get $RA tv] 1]
check {P3 a step to 127 degrees at 1 ms: before it the node is where the run without a schedule has it, behind it a tenth higher, as the resistor's coefficient of a thousandth per degree over 100 degrees says} \
  [list [near [at [dict get $RB tv] 0.5e-3] [at [dict get $RA tv] 0.5e-3] 1e-9] \
        [near [expr {[at [dict get $RB tv] 1.55e-3] / $a_end}] 1.1 1e-6] \
        [near [expr {[at [dict get $RB tv] 1] / $a_end}] 1.1 1e-6]] {1 1 1}
set c155 [expr {[at [dict get $RC tv] 1.55e-3] / $a_end}]
check {P4 with an update step the node follows the line between the pairs: at 1.55 ms it stands where the line's value of the last update puts it (77 degrees at 1.5 ms: a twentieth higher), while the same pairs without a step still hold the first value there} \
  [list [near $c155 1.05 1e-6] [near [expr {[at [dict get $RD tv] 1.55e-3] / $a_end}] 1.0 1e-9]] {1 1}
check {P5 before the first change the three runs with a schedule are the run without one} \
  [list [near [at [dict get $RC tv] 0.5e-3] [at [dict get $RA tv] 0.5e-3] 1e-9] [near [at [dict get $RD tv] 0.5e-3] [at [dict get $RA tv] 0.5e-3] 1e-9]] {1 1}
# a schedule the simulator itself refuses is not written: the form's door stands first
set RX [catch {ase::run_deck [bench p_bad [list $OPROW [tran {0 27 1m}]]] [spit [file join $scratch p_bad.spice] $NL]} ex]
check {P6 on the build that has the feature a schedule that cannot be read is refused at the run's door, in the simulator's own reason, before it is asked to run} \
  [list $RX [regexp {param_vec has an odd number of values, 3: it takes pairs of a time and a temperature} $ex]] {1 1}
# the longest lines the careful bound allows, through ASE-L: the simulator takes them
set RF [real_run p_fit [list $OPROW [tran [many $N1] 20u]]]
set RG [real_run p_fit0 [list $OPROW [tran [many $N0]]]]
set RH [real_run p_fit5 [list $OPROW [dict merge [tran [many $N5]] $LONG]]]
say "note: P11 on $TEXE: $N1 pairs with an update step ([expr {4 + 2 * $N1}] words behind tran): status [dict get $RF rc], time points [pts $RF]; $N0 pairs with none ([expr {3 + 2 * $N0}] words): status [dict get $RG rc], time points [pts $RG]; $N5 pairs behind a start time, a largest step and uic ([expr {6 + 2 * $N5}] words): status [dict get $RH rc], time points [pts $RH]"
check {P11 the most pairs the careful bound allows are taken by the simulator through ASE-L, with an update step, without one, and behind a start time, a largest step and uic: each run ends well and gives a transient to read, and its log has the simulator's own line about a schedule of that many pairs and no word of too many arguments} \
  [list [dict get $RF rc] [expr {[pts $RF] > 0}] [regexp "schedule of the temperature: $N1 pairs" [lindex [dict get $RF notes] 0]] [regexp {too many args} [dict get $RF log]] \
        [dict get $RG rc] [expr {[pts $RG] > 0}] [regexp "schedule of the temperature: $N0 pairs" [lindex [dict get $RG notes] 0]] [regexp {too many args} [dict get $RG log]] \
        [dict get $RH rc] [expr {[pts $RH] > 0}] [regexp "schedule of the temperature: $N5 pairs" [lindex [dict get $RH notes] 0]] [regexp {too many args} [dict get $RH log]]] \
  {0 1 1 0 0 1 1 0 0 1 1 0}
# what this executable says of its own tran line, and a schedule past the careful bound
set tw [dget [s_ans ase::feature_get $fa limit.tran-words] value]
say "note: P12 $TEXE says of the words of its tran line: $tw (the adapter's bound for it: [cwm $fa])"
if {$tw ne {none}} {
  say "skip: P12 -- $TEXE does not say that its tran line has no bound (limit.tran-words=none), so a schedule past the careful bound was not run on it"
} else {
  set stm [bench p_more [list $OPROW [tran [many $M1] 20u]]]
  set lm [lindex [tran_lines [deck_of $stm]] end]
  set RM [real_run p_more [list $OPROW [tran [many $M1] 20u]]]
  say "note: P12 $M1 pairs with an update step ([expr {4 + 2 * $M1}] words behind tran): status [dict get $RM rc], time points [pts $RM]"
  check {P12 on an executable that says its tran line has no bound, one pair more than the careful bound allows passes the form, a deck comes back with every pair on its line, and the transient runs through ASE-L: the run ends well, gives a transient to read, and its log has the simulator's own line about a schedule of that many pairs} \
    [list [s_ans ase::tsched_says $SIM [tran [many $M1] 20u] $fa] [s_ans ase::analysis_emit_check $SIM [tran [many $M1] 20u] $stm 1] \
          [expr {[llength [split $lm]] - 1 == 4 + 2 * $M1}] [dict get $RM rc] [expr {[pts $RM] > 0}] \
          [regexp "schedule of the temperature: $M1 pairs" [lindex [dict get $RM notes] 0]]] \
    [list "$M1 pairs, lowest 27 and highest 76 degrees C, on the line between them, updated every 2e-05 s" {} 1 0 1 1]
}
# the bench's own temperature and a schedule that starts later
set stt [bench p_temp [list $OPROW [tran {1m 127}]]]
dict set stt temperature 77
set rdt [ase::rundir $stt]
file mkdir $rdt
set rct [catch {ase::wait [ase::run_deck $stt [spit [file join $rdt tsch.spice] $NL]]} et]
set tvt [raw_tran [lindex [glob -nocomplain -directory $rdt *.raw] 0] v(n)]
say "note: P7 a bench at 77 degrees with a step to 127 at 1 ms: rc $rct $et; the node at 0.5 ms [at $tvt 0.5e-3], at the end [at $tvt 1] (without a schedule at 27 degrees: $a_end)"
check {P7 before the first pair the circuit has the bench's own temperature (77 degrees: a twentieth above the run at 27), and behind the pair the schedule's} \
  [list $rct [near [expr {[at $tvt 0.5e-3] / $a_end}] 1.05 1e-6] [near [expr {[at $tvt 1] / $a_end}] 1.1 1e-6]] {0 1 1}
# two transients of one bench, the first with a schedule
set st2 [bench p_two [list [tran {1m 127}] [dict create type tran enabled 1 step 10u stop 1m]]]
set rd2 [ase::rundir $st2]
file mkdir $rd2
set rc2 [catch {ase::wait [ase::run_deck $st2 [spit [file join $rd2 tsch.spice] $NL]]} e2]
set raw2 [lindex [glob -nocomplain -directory $rd2 *.raw] 0]
set tv2a [raw_tran $raw2 v(n) 0]
set tv2b [raw_tran $raw2 v(n) 1]
say "note: P8 two transients, the first with a step to 127 at 1 ms: rc $rc2 $e2; the first ends at [at $tv2a 1], the second starts at [at $tv2b 0] and ends at [at $tv2b 1]"
check {P8 behind a transient with a schedule the circuit has its own temperature again: a second transient of the same run, with no schedule, is from its first point to its last the run without one} \
  [list $rc2 [near [expr {[at $tv2a 1] / $a_end}] 1.1 1e-6] [near [at $tv2b 0] $a_end 1e-9] [near [at $tv2b 1] $a_end 1e-9]] {0 1 1 1}
# a dc sweep of the temperature in the same run, in front of the transient
set st3 [bench p_dct [list {type dc enabled 1 source temp start 0 stop 100 step 50} [tran {1m 127}]]]
set rd3 [ase::rundir $st3]
file mkdir $rd3
set rc3 [catch {ase::wait [ase::run_deck $st3 [spit [file join $rd3 tsch.spice] $NL]]} e3]
set tv3 [raw_tran [lindex [glob -nocomplain -directory $rd3 *.raw] 0] v(n)]
say "note: P9 a dc sweep of the temperature to 100 degrees in front of the transient: rc $rc3 $e3; the transient's node at 0.5 ms [at $tv3 0.5e-3], at the end [at $tv3 1] (the run without a schedule: $a_end)"
check {P9 behind a dc sweep of the temperature the transient starts at the bench's own temperature, and the schedule's value holds behind its pair} \
  [list $rc3 [near [at $tv3 0.5e-3] $a_end 1e-9] [near [expr {[at $tv3 1] / $a_end}] 1.1 1e-6]] {0 1 1}
# the simulator's own refusal: a circuit with a numerical device of CIDER takes
# no schedule (its paper, section 5). ASE-L does nothing of its own there; the
# run ends as failed and the simulator's sentence is in the run's log.
set NLC "* cider bench 2334\ni1 0 n 1m\nd1 n 0 m_pn area=100\n.model m_pn numd level=1\n+ options defa=1p\n+ x.mesh loc=0.0 n=1\n+ x.mesh loc=1.3 n=201\n+ domain num=1 material=1\n+ material num=1 silicon\n+ mobility mat=1 concmod=sg fieldmod=sg\n+ doping gauss p.type conc=1e20 x.l=0.0 x.h=0.0 char.l=0.100\n+ doping unif n.type conc=1e16 x.l=0.0 x.h=1.3\n+ doping gauss n.type conc=5e19 x.l=1.3 x.h=1.3 char.l=0.100\n+ models bgn aval srh auger conctau concmob fieldmob\n+ method ac=direct\n.end\n"
# one run of that circuit: {the run's status, how many result files, its log}
proc cider_run {tag row} {
  set st [bench $tag [list $row]]
  set rd [ase::rundir $st]
  file mkdir $rd
  set rc NORUN
  if {[catch {set rc [ase::wait [ase::run_deck $st [spit [file join $rd tsch.spice] $::NLC]]]} e]} { set rc "RAISED:[lindex [split $e "\n"] 0]" }
  set log {}
  foreach f [glob -nocomplain -directory $rd *_ase.log] { append log [slurp $f] }
  return [list $rc [llength [glob -nocomplain -directory $rd *.raw]] $log]
}
lassign [cider_run p_cider0 [dict create type tran enabled 1 step 1n stop 10n]] c0rc c0raw c0log
if {$c0rc ne {0} || !$c0raw} {
  say "skip: P10 -- $TEXE did not run a numerical diode of CIDER without a schedule (status $c0rc, result files $c0raw): the simulator's own refusal of a schedule was not driven"
} else {
  lassign [cider_run p_cider1 [dict create type tran enabled 1 step 1n stop 10n dynparam 1 param_vec {5n 85}]] c1rc c1raw c1log
  check {P10 the simulator's own refusal reaches the person: a circuit with a numerical device of CIDER runs without a schedule; with one the run ends as failed, no result is written, and the run's log holds the simulator's sentence that the schedule is refused} \
    [list $c1rc $c1raw [regexp -line {^Error: the schedule of the temperature is refused} $c1log]] {1 0 1}
}
} perr]} { check {P0 section P ran to the end} "RAISED:$perr" {} }
}

# ============================================================================
# SECTION U -- THE FORM AND THE ANALYSES LIST (a display)
# ============================================================================
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  say "skip: U1..U25 -- no display on this arm: the transient form and the Analyses list are not made (what the form reads is section F, what is stored section S)"
} else {
if {[catch {
set ::bgerrs {}
set oldbg [interp bgerror {}]
interp bgerror {} [list apply {{msg opts} { lappend ::bgerrs $msg }}]
set sch_text "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
file mkdir [file join $scratch aselib tsch_ui schematic]
spit [file join $scratch aselib tsch_ui schematic tsch_ui.sch] $sch_text
spit [file join $scratch library.defs] "DEFINE aselib [file join $scratch aselib]\n"
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set uf [fake u_cap $ANS]
use $uf
ase::sim_caps_clear
ase::opt_defaults_forget
library_new_view aselib tsch_ui ngspice_state1 ngspice_state1
set ukey [ase::session_key aselib tsch_ui ngspice_state1]
check_true {U1 the fixture bench opens} [ase::open_state aselib tsch_ui ngspice_state1]
settle
set top [ase::ui::window_for $ukey]
set W $top.chana
set F $W.form
proc set_rows {rows} {
  set st [ase::session_state $::ukey]
  dict set st analyses $rows
  ase::session_update $::ukey $st
  ase::ui::populate $::ukey
  settle
}
proc tran_row {} {
  foreach r [ase::state_get [ase::session_state $::ukey] analyses] {
    if {[ase::state_get $r type] eq {tran}} { return $r }
  }
  return {}
}
proc open_tran {} {
  catch {destroy $::W}
  ase::ui::choose_analyses $::ukey tran
  settle
}
proc ana_line {} {
  set tv $::top.body.ana.tv
  foreach it [$tv children {}] {
    if {[lindex [$tv item $it -values] 1] eq {tran}} { return [lindex [$tv item $it -values] 3] }
  }
  return NOROW
}
# 1 when the widget is there and in the form's grid
proc gridded {w} { return [expr {[winfo exists $w] && [grid info $w] ne {} ? 1 : 0}] }
proc part_grid {} {
  set out {}
  foreach x {ldynparam dynparam lschedname schedname lparam_vec param_vec lparam_step param_step schedsay} {
    lappend out [gridded $::F.$x]
  }
  return $out
}
# the entry holds `text`, and what a released key runs for that entry has run
# (a key a script sends goes to the window that holds the keyboard; row U6b
# sends real key events where the entry can be given the keyboard)
proc type_in {w text} {
  $w delete 0 end
  $w insert 0 $text
  uplevel #0 [bind $w <KeyRelease>]
  settle 2
}
proc said {} { return [expr {[winfo exists $::F.schedsay] ? [$::F.schedsay cget -text] : {NO LINE}}] }
proc dstatus {} { return [expr {[winfo exists $::W.status] ? [$::W.status cget -text] : {NO STATUS LINE}}] }
set_rows [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u}]
set before_txt [ase::state_serialize [ase::session_state $ukey]]
set s0 [starts $uf]
open_tran
check {U2 the transient form has the box Dynamic Parameter under the accuracy, to be ticked and not ticked; its name row, its two entries and its read-back line are not in the form} \
  [list [expr {[winfo exists $F.ldynparam] ? [$F.ldynparam cget -text] : {NO BOX}}] \
        [expr {[winfo exists $F.dynparam] ? [$F.dynparam cget -state] : {}}] [s_ans ase::ui::form_get $ukey dynparam] [part_grid] \
        [expr {[winfo exists $F.dynparam] && [winfo exists $F.accuracy] && [dict get [grid info $F.dynparam] -row] > [dict get [grid info $F.accuracy] -row]}]] \
  {{Dynamic Parameter:} normal 0 {1 1 0 0 0 0 0 0 0} 1}
check {U3 the opening asked the executable once} [expr {[starts $uf] - $s0}] 1
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
check {U4 OK on the untouched form writes nothing: the state is, byte for byte, what it was, and the Analyses list shows the line it showed} \
  [list [expr {[ase::state_serialize [ase::session_state $ukey]] eq $before_txt}] [ana_line]] {1 {tran 1n 10u}}
open_tran
if {[winfo exists $F.dynparam]} { $F.dynparam invoke }
settle
check {U5 ticked: the parameter's name is shown as temp, not as an entry; the pairs and the update step each have one entry; the line under them says what is read of the empty entry} \
  [list [part_grid] [expr {[winfo exists $F.schedname] ? [list [winfo class $F.schedname] [$F.schedname cget -text]] : {}}] \
        [expr {[winfo exists $F.lschedname] ? [$F.lschedname cget -text] : {}}] \
        [expr {[winfo exists $F.lparam_vec] ? [$F.lparam_vec cget -text] : {}}] [expr {[winfo exists $F.lparam_step] ? [$F.lparam_step cget -text] : {}}] \
        [expr {[winfo exists $F.param_vec] ? [winfo class $F.param_vec] : {}}] [expr {[winfo exists $F.param_step] ? [winfo class $F.param_step] : {}}] [said]] \
  [list {1 1 1 1 1 1 1 1 1} {Label temp} {Parameter name:} {Parameter vector:} {Update step (s):} Entry Entry \
        {param_vec has no values: it takes pairs of a time and a temperature}]
type_in $F.param_vec "\[$P3\]"
set say1 [said]
type_in $F.param_step 20u
set say2 [said]
type_in $F.param_vec {0 27 1m}
set say3 [said]
check {U6 the line follows what is typed: three pairs in brackets, then a step, then a line with an odd number of values, each as the simulator says it} \
  [list $say1 $say2 $say3] \
  [list {3 pairs, lowest 27 and highest 125 degrees C, a step at the time of each} \
        {3 pairs, lowest 27 and highest 125 degrees C, on the line between them, updated every 2e-05 s} \
        {param_vec has an odd number of values, 3: it takes pairs of a time and a temperature}]
# keys sent as events, into an entry that holds the keyboard
$F.param_vec delete 0 end
focus -force $F.param_vec
set dl [expr {[clock milliseconds] + 5000}]
while {[focus] ne "$F.param_vec" && [clock milliseconds] < $dl} { update ; after 50 }
settle
if {[focus] ne "$F.param_vec"} {
  say "skip: U6b -- the pairs' entry was not given the keyboard within 5 s (it is with [focus]): keys sent as events were not tried"
} else {
  foreach k {0 space 2 7 space 5 space 9 0} {
    event generate $F.param_vec <KeyPress> -keysym $k
    event generate $F.param_vec <KeyRelease> -keysym $k
  }
  settle 2
  check {U6b keys sent to the entry that holds the keyboard: what they typed is in the entry, and the line under it read it at the last key} \
    [list [$F.param_vec get] [said]] \
    [list {0 27 5 90} {2 pairs, lowest 27 and highest 90 degrees C, on the line between them, updated every 2e-05 s}]
}
type_in $F.param_vec {0 27 1m}
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
check {U7 OK with a schedule that cannot be read: the form stays, its status line says the first reason and names the field, the keyboard is in that entry and nothing was stored} \
  [list [winfo exists $W] [dstatus] [expr {[winfo exists $W] && [focus -lastfor $W] eq "$F.param_vec"}] [expr {[ase::state_serialize [ase::session_state $ukey]] eq $before_txt}]] \
  [list 1 {This tran analysis (tran1) cannot read the schedule of 'Parameter vector': param_vec has an odd number of values, 3: it takes pairs of a time and a temperature.} 1 1]
type_in $F.param_vec "\[$P3\]"
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
check {U8 with the pairs made right OK closes the form; the box, the pairs as typed and the step are stored with the transient's row, and the Analyses list says behind the transient's line that a schedule is on} \
  [list [winfo exists $W] [dget [tran_row] dynparam] [dget [tran_row] param_vec] [dget [tran_row] param_step] [ana_line]] \
  [list 0 1 "\[$P3\]" 20u {tran 1n 10u  + param=temp (3 pairs)}]
check {U9 the deck of the bench has the words behind the transient's line} \
  [lindex [tran_lines [deck_of [ase::session_state $ukey]]] end] "tran 1n 10u $WORDS3 param_step=20u"
set s1 [starts $uf]
open_tran
check {U10 the form opened again shows the box ticked, the name, what was typed and the read-back line, and started no program} \
  [list [s_ans ase::ui::form_get $ukey dynparam] [part_grid] [s_ans ase::ui::form_get $ukey param_vec] [s_ans ase::ui::form_get $ukey param_step] [said] [expr {[starts $uf] - $s1}]] \
  [list 1 {1 1 1 1 1 1 1 1 1} "\[$P3\]" 20u {3 pairs, lowest 27 and highest 125 degrees C, on the line between them, updated every 2e-05 s} 0]
set tipg [s_ans ase::ui::chana_sched_tip_text $ukey tran gate]
set tipp [s_ans ase::ui::chana_sched_tip_text $ukey tran pairs]
set tips [s_ans ase::ui::chana_sched_tip_text $ukey tran step]
check {U11 the tool-tips: the box's says what holds before the first pair, by the names the session window and the Campaign form show for the run's temperature, and after the analysis; it has no word of the options or of a corner; the pairs' says how they are typed, the step's in one sentence what an update costs; each is bound to its label and its widget} \
  [list [regexp {Before the first pair the circuit has the run's temperature \(Simulation temperature, the entry beside °C in the session window, or the point's value of a campaign's Temperature axis\), and after the analysis it has that temperature again\.} $tipg] \
        [regexp {option|corner|its own temperature} "$tipg $tipp"] \
        [regexp {as they are written on the line: 0 27 1m 27 1\.2m 125 \(square brackets round them are taken too\)} $tipp] \
        [regexp {Every update is a timepoint of the run and updates every device, so a small step costs run time, and a step below the time step makes the timepoints\.} $tips] \
        [expr {[bind $F.ldynparam <Motion>] ne {} && [bind $F.dynparam <Motion>] ne {} && [bind $F.param_vec <Motion>] ne {} && [bind $F.lparam_step <Motion>] ne {}}]] {1 0 1 1 1}
# forty pairs: the entry scrolls, the form does not grow
set w3 [winfo reqwidth $W] ; set h3 [winfo reqheight $W]
set p40 {}
for {set i 0} {$i < 40} {incr i} { append p40 "[expr {$i * 25}]u [expr {27 + $i}] " }
type_in $F.param_vec [string trim $p40]
settle
check {U12 forty pairs typed into the entry: the form asks for the width and the height it asked for with three, the line reads forty pairs, and OK and Cancel are inside the form's window} \
  [list [expr {[winfo reqwidth $W] == $w3}] [expr {[winfo reqheight $W] == $h3}] [said] \
        [expr {[winfo rooty $W.btns] + [winfo height $W.btns] <= [winfo rooty $W] + [winfo height $W]}]] \
  [list 1 1 {40 pairs, lowest 27 and highest 66 degrees C, on the line between them, updated every 2e-05 s} 1]
# one pair more than the line can hold, then the most that fit
type_in $F.param_vec [many $M1]
set sayl [said]
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
set okl [list [winfo exists $W] [dstatus]]
## (a form that OK closed is opened again, so that this row is the one that says so)
if {![winfo exists $F.param_vec]} { open_tran }
type_in $F.param_vec [many $N1]
check {U12b one pair more than the line can hold, typed into the entry: the line under it says how many fit, OK leaves the form open with that sentence, which names the transient, and nothing is stored; with the most that fit the line reads them} \
  [list $sayl $okl [said] [dget [tran_row] param_vec]] \
  [list [toomany $M1 $N1] [list 1 "This tran analysis (tran1) cannot read the schedule of 'Parameter vector': [toomany $M1 $N1]."] \
        "$N1 pairs, lowest 27 and highest 76 degrees C, on the line between them, updated every 2e-05 s" "\[$P3\]"]
type_in $F.param_vec "\[$P3\]"
if {[winfo exists $F.dynparam]} { $F.dynparam invoke }
settle
set g13 [part_grid]
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
check {U13 unticked and OK: the rows of the part leave the form; the box's key is gone and what was typed stays in the row; the Analyses list and the deck are those of a transient with no schedule} \
  [list $g13 [dict exists [tran_row] dynparam] [dget [tran_row] param_vec] [dget [tran_row] param_step] [ana_line] \
        [lindex [tran_lines [deck_of [ase::session_state $ukey]]] end]] \
  [list {1 1 0 0 0 0 0 0 0} 0 "\[$P3\]" 20u {tran 1n 10u} {tran 1n 10u}]
open_tran
if {[winfo exists $F.dynparam]} { $F.dynparam invoke }
settle
check {U14 ticked again in a new opening: what was typed before is in the entries} \
  [list [s_ans ase::ui::form_get $ukey param_vec] [s_ans ase::ui::form_get $ukey param_step] [said]] \
  [list "\[$P3\]" 20u {3 pairs, lowest 27 and highest 125 degrees C, on the line between them, updated every 2e-05 s}]
if {[winfo exists $W.btns.cancel]} { $W.btns.cancel invoke }
settle

## an executable that does not have the feature
set un [expr {$STOCKPLAIN ? $STOCK : [fake u_noswitch]}]
use $un
ase::sim_caps_clear
set_rows [list {type op enabled 1} {type tran enabled 1 step 1n stop 10u}]
open_tran
set WHY "$un gives no readable answer when asked what it has (an older build has no switch for that), so this is not offered with it. Choose a newer build of the simulator in Setup > Simulators…, or press Detect in its entry there to ask this file again."
check {U15 not offered: the box is there, greyed and unticked, one line under it says why in the sentence of the case, and the box's tool-tip ends with it} \
  [list [expr {[winfo exists $F.dynparam] ? [$F.dynparam cget -state] : {NO BOX}}] [s_ans ase::ui::form_get $ukey dynparam] \
        [expr {[winfo exists $F.whydynparam] ? [$F.whydynparam cget -text] : {NO LINE}}] \
        [string match "*\nDynamic Parameter: $WHY" [s_ans ase::ui::chana_sched_tip_text $ukey tran gate]] [part_grid]] \
  [list disabled 0 "Dynamic Parameter: $WHY" 1 {1 1 0 0 0 0 0 0 0}]
if {[winfo exists $W.btns.cancel]} { $W.btns.cancel invoke }
settle
## a state saved with a schedule, opened with that executable
set_rows [list {type op enabled 1} [list type tran enabled 1 step 1n stop 10u dynparam 1 param_vec $P3]]
set kept_txt [ase::state_serialize [ase::session_state $ukey]]
open_tran
set st16 [list [expr {[winfo exists $F.dynparam] ? [$F.dynparam cget -state] : {NO BOX}}] [s_ans ase::ui::form_get $ukey dynparam] [said]]
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
check {U16 a stored schedule with that executable: the box is shown ticked and can be unticked, the line reads the pairs; OK is refused in the door's sentence with both cures, the form stays and the state is as it was} \
  [list $st16 [winfo exists $W] [dstatus] [expr {[ase::state_serialize [ase::session_state $ukey]] eq $kept_txt}]] \
  [list {normal 1 {3 pairs, lowest 27 and highest 125 degrees C, a step at the time of each}} 1 \
        "This tran analysis (tran1) changes temp during the run (Dynamic Parameter): [string range $WHY 0 end-1], or untick Dynamic Parameter." 1]
if {[winfo exists $F.dynparam]} { $F.dynparam invoke }
settle
set st17 [expr {[winfo exists $F.dynparam] ? [$F.dynparam cget -state] : {NO BOX}}]
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
check {U17 the second cure followed there: unticked, the box is greyed again; OK closes the form, the box's key is gone and the pairs stay} \
  [list $st17 [winfo exists $W] [dict exists [tran_row] dynparam] [dget [tran_row] param_vec]] [list disabled 0 0 $P3]

## asked once per opening, where the answer is not kept
set usl [fake u_slow $ANS {exec sleep 30}]
use $usl
ase::sim_caps_clear
update
set_rows [list {type op enabled 1} [list type tran enabled 1 step 1n stop 10u dynparam 1 param_vec $P3]]
set q0 [starts $usl]
open_tran
set q1 [expr {[starts $usl] - $q0}]
set q0 [starts $usl]
set qst [list [expr {[winfo exists $F.dynparam] ? [$F.dynparam cget -state] : {NO BOX}}] \
              [regexp {did not say what it has this time \(no answer in time\), so this is not offered for now} [expr {[winfo exists $F.whydynparam] ? [$F.whydynparam cget -text] : {}}]]]
$F.advbtn invoke ; settle
$F.advbtn invoke ; settle
$W.types.ac invoke ; settle
$W.types.tran invoke ; settle
type_in $F.param_vec {0 27 2m 60}
type_in $F.param_step 1u
for {set i 0} {$i < 5} {incr i} { ase::ui::chana_sched_tip_text $ukey tran gate ; settle 2 }
for {set i 0} {$i < 3} {incr i} { ase::ui::populate $ukey ; settle 2 }
$W.btns.proceed invoke
settle
check {U18 an executable whose answer is not kept: the opening is one start; Advanced twice, another analysis and back, typing into both entries, five tool tips, three fillings of the Analyses list and OK are none; the stored box can be unticked, the line says "for now", and OK is accepted} \
  [list $q1 [expr {[starts $usl] - $q0}] $qst [winfo exists $W] [dget [tran_row] param_vec]] \
  {1 0 {normal 1} 0 {0 27 2m 60}}
## a schedule past the careful bound with that executable: nothing is kept about it
set_rows [list {type op enabled 1} [list type tran enabled 1 step 1n stop 10u dynparam 1 param_vec $P3]]
set q0 [starts $usl]
open_tran
set q1 [expr {[starts $usl] - $q0}]
set q0 [starts $usl]
type_in $F.param_vec $LQ
set sq [said]
$W.btns.proceed invoke
settle
check {U25 six hundred pairs and an executable whose answer is not kept: the line under the entry reads them and says nothing of a length, OK closes the form and stores every pair, and neither starts a program} \
  [list $q1 $sq [winfo exists $W] [llength [dget [tran_row] param_vec]] [expr {[starts $usl] - $q0}]] [list 1 $RQ 0 1200 0]
## what the executable says of its own tran line, in the form
use [fake u_none $ANS_NONE]
ase::sim_caps_clear
update
set_rows [list {type op enabled 1} [list type tran enabled 1 step 1n stop 10u dynparam 1 param_vec $P3]]
open_tran
type_in $F.param_vec [many $M0]
set sn [said]
$W.btns.proceed invoke
settle
check {U20 with an executable that says its tran line has no bound, one pair more than the careful bound allows is read in the form, and OK closes it and stores every pair} \
  [list $sn [winfo exists $W] [llength [dget [tran_row] param_vec]]] \
  [list "$M0 pairs, lowest 27 and highest 76 degrees C, a step at the time of each" 0 [expr {2 * $M0}]]
use [fake u_l40 $ANS_L40]
ase::sim_caps_clear
update
set_rows [list {type op enabled 1} [list type tran enabled 1 step 1n stop 10u dynparam 1 param_vec $P3]]
open_tran
type_in $F.param_vec [many $K1]
set s40 [said]
$W.btns.proceed invoke
settle
set ok40 [list [winfo exists $W] [dstatus]]
if {![winfo exists $F.param_vec]} { open_tran }
type_in $F.param_vec [many $K0]
check {U21 with an executable that states a number, one pair more than fits under it is refused in the form, under the entry and at OK, in the sentence that names that number; the pairs that fit are read} \
  [list $s40 $ok40 [said] [dget [tran_row] param_vec]] \
  [list [toomany $K1 $K0 40] [list 1 "This tran analysis (tran1) cannot read the schedule of 'Parameter vector': [toomany $K1 $K0 40]."] \
        "$K0 pairs, lowest 27 and highest [expr {26 + $K0}] degrees C, a step at the time of each" $P3]
## every spelling of the table typed into the entry, as a temperature
set twrong {}
foreach {s v} $SPELL {
  type_in $F.param_vec "0 $s"
  if {[said] ne [spell_line $s $v]} { lappend twrong $s [said] }
}
check {U22 the spellings of a number typed into the entry: the line under it reads each one, or refuses it, as the table says} $twrong {}
## the simulator is changed while the form is open: the line under the entry
## asks what OK asks, the answer kept about the executable in force now
set ul2 [fake u_l40b $ANS_L40]
set un2 [fake u_none2 $ANS_NONE]
use $ul2
ase::sim_caps_clear
update
set_rows [list {type op enabled 1} [list type tran enabled 1 step 1n stop 10u dynparam 1 param_vec $P3]]
open_tran
type_in $F.param_vec [many $K1]
set a0 [said]
use $un2
set akept [dget [s_ans ase::sim_features $SIM] known]
set q0 [starts $un2]
type_in $F.param_vec [many $K1]
set a1 [list [said] [expr {[starts $un2] - $q0}]]
$W.btns.proceed invoke
settle
check {U23 the simulator is changed while the form is open, to one that says its tran line has no bound and has been asked: at the next key the line under the entry reads the pairs it refused for their number before, as OK does, which closes the form and stores them; the key starts no program} \
  [list $a0 $akept $a1 [winfo exists $W] [llength [dget [tran_row] param_vec]]] \
  [list [toomany $K1 $K0 40] 1 [list $R19 0] 0 [expr {2 * $K1}]]
set_rows [list {type op enabled 1} [list type tran enabled 1 step 1n stop 10u dynparam 1 param_vec $P3]]
open_tran
type_in $F.param_vec [many $K1]
set b0 [said]
use $ul2
set bkept [dget [s_ans ase::sim_features $SIM] known]
type_in $F.param_vec [many $K1]
set b1 [said]
$W.btns.proceed invoke
settle
check {U24 and changed the other way, to one that states a number: at the next key the line refuses the pairs it read before, in the sentence OK refuses them with, and the form stays with the row as it was} \
  [list $b0 $bkept $b1 [winfo exists $W] [dstatus] [dget [tran_row] param_vec]] \
  [list $R19 1 [toomany $K1 $K0 40] 1 "This tran analysis (tran1) cannot read the schedule of 'Parameter vector': [toomany $K1 $K0 40]." $P3]
catch {destroy $W}
check {U19 no gesture of this section raised a background error} $::bgerrs {}
catch {interp bgerror {} $oldbg}
catch {ase::ui::close $ukey}
catch {ase::sim_clear}
update
} uerr]} { check {U0 section U ran to the end} "RAISED:$uerr" {} }
}

if {$fail} {
  say "RESULT: $fail FAILED ($npass passed)"
} else {
  puts "OVERALL: ok ($npass checks)"
  say "RESULT: ALL PASS ($npass checks)"
}
flush stdout
catch {xschem set modified 0}
exit [expr {$fail ? 1 : 0}]
