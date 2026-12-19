# tests/headless/test_ase_checkpoint_loop_under_interp_2356.tcl -- ISSUE 2356: A
# LONG TRANSIENT RUN IN PIECES IS RUN WHOLE UNDER THE OPTION `interp`.
#
# ASE-L runs a transient of many points in pieces: a `stop after N` pauses it
# at each checkpoint, the plot is written to a checkpoint file, the next stop
# is armed and the transient is resumed. Under the option `interp` the stock
# ngspice keeps a row only on the print step; a step of the simulator between
# two rows leaves the row count where it was, and the stop of the checkpoint,
# which fires whenever the count IS its number, fires again. The loop read
# that pause (fewer rows than the next checkpoint) as the end of the transient
# and left it there: a bench with edges of 10 ps every microsecond and
# `tran 1n 250u` gave the rows of its first fifth. The loop now goes on from a
# pause that brought no new row while the transient is short of its stop time,
# for a simulator that does not state its features; the deck for one that does
# is what it was.
#
# WHAT THIS FILE HOLDS
#   D   the lines of the deck                                       (every arm)
#   R   four benches under the option and their twin without it, run by
#       ASE-L on each simulator of this machine: the stock ngspice and the one
#       of the user's link                                          (every arm)
#   G   a transient the simulator gives up right behind a checkpoint, with and
#       without an analysis card of its own in the netlist; pauses that are
#       not to go on from; a loop that gives up going on, and what is said of
#       it                                                          (every arm)
#   U   a transient that ENDS on the row of a checkpoint (`uic` under the
#       option: no row at time 0), with and without an analysis card of its
#       own in the netlist, on each simulator                       (every arm)
#   W   the same through the session window: the measure a designer reads
#                                                                   (a display)
#   N   the analysis BEHIND a transient that ended on the row of a checkpoint:
#       two long transients, a long and a short one, the bench without the
#       pulse, three rows                                           (every arm)
#   P   the same where the whole transient is ONE piece (a maximum step a
#       fifth of the print step): the stop of the first piece           (every arm)
#   I   the loop with the file of the devices' operating points at times of
#       the run (issue 2354), on a simulator that states that part: a transient
#       that ended on the row of a checkpoint, and one that did not (every arm)
#
# THE BENCH is this file's own netlist, run as ASE-L's `Run` runs a netlist
# that is on disk: a sine behind an RC low-pass and a comparator; `cards` adds
# a pulse source with edges of 10 ps every microsecond.
#
# Armed spelling: tests/headless/run_suites.sh [--nogui|--logdir] test_ase_checkpoint_loop_under_interp_2356
#
# SEEN RED: the receipt doc/claude/left_1915_batch/receipts/R15-H6-fix.md names
# the rows that were red on the code before the issue.

set fail 0; set npass 0
proc say {line} {
  puts $line
  if {[info exists ::env(T2356_OUT)] && $::env(T2356_OUT) ne {}} {
    catch {set fd [open $::env(T2356_OUT) a] ; puts $fd $line ; close $fd}
  }
}
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { say "ok:   $name"; incr npass } \
  else { say "FAIL: $name -> {[string range $got 0 900]} (exp {[string range $exp 0 900]}) : FAIL"; incr fail }
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch ckloop2356]
set ::autosave_backup 0
set SIM ngspice

proc s_ans {cmd args} {
  if {![llength [info commands $cmd]]} { return NOPROC }
  set rc [catch {uplevel #0 [linsert $args 0 $cmd]} r]
  if {$rc} { return "RAISED:[lindex [split $r "\n"] 0]" }
  return $r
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

# ---- the bench ---------------------------------------------------------------
# `low` is what the source `V1` falls to at 100 us: 2 changes nothing, 0 leaves
# the comparator with no stable answer (the simulator gives the transient up
# there). `cards`: further lines of the netlist.
proc bench_netlist {low {cards {}}} {
  return "** sch_path: /fixture/ckb.sch\n**.subckt ckb\nV1 in 0 pwl(0 2 100u 2 100.001u $low)\nB1 out 0 V = (v(in) - 0.5*v(out)) > 0 ? 1 : -1\nR1 out 0 1k\nV2 s 0 sin(0 1 100k)\nR2 s a 1k\nC1 a 0 1n\n$cards**.ends\n.end\n"
}
set PULSE "V3 p 0 pulse(0 1 0 10p 10p 0.49u 1u)\nR3 p 0 1k\n"
# the same pulse half a nanosecond before every whole microsecond: an edge
# between the last two rows of a transient that ends on a whole microsecond
set LATE "V3 p 0 pulse(0 1 0.9995u 10p 10p 0.49u 1u)\nR3 p 0 1k\n"
set INTERP {options {{name interp value 1}}}
set TRAN {type tran enabled 1 step 1n stop 250u}
proc bench_state {rundir {rows {}} {more {}}} {
  if {![llength $rows]} { set rows [list $::TRAN] }
  set st [dict create design [dict create lib L cell ckb view schematic] simulator $::SIM rundir $rundir \
            analyses $rows outputs {{expr v(a) save 1 plot 0} {expr v(out) save 1 plot 0}} \
            measurements {} models {} includes {} options {} temperature 27]
  foreach {k v} $more { dict set st $k $v }
  return $st
}

# ---- the simulators of this machine -------------------------------------------
set STOCK /usr/bin/ngspice
if {[info exists ::env(T2356_STOCK)] && $::env(T2356_STOCK) ne {}} { set STOCK $::env(T2356_STOCK) }
set LINK [file join [test_real_home] .local bin ngspice]
if {[info exists ::env(T2356_LINK)] && $::env(T2356_LINK) ne {}} { set LINK $::env(T2356_LINK) }
proc usable {p} { return [expr {[file executable $p] && ![file isdirectory $p]}] }
set SIMS {}
if {[usable $STOCK]} { lappend SIMS stock $STOCK } else { say "skip: R-stock G-stock U-stock W-stock -- no stock ngspice at $STOCK" }
if {[usable $LINK] && [file normalize $LINK] ne [file normalize $STOCK]} { lappend SIMS link $LINK } \
else { say "skip: R-link U-link W-link -- no second ngspice at $LINK" }
# a build that states no features and is no stock one (an older build of the
# user's ngspice), where T2356_NOFEAT names it: sections R and U run on it too
set SIMSU $SIMS
if {[info exists ::env(T2356_NOFEAT)] && [usable $::env(T2356_NOFEAT)]} { lappend SIMSU nofeat $::env(T2356_NOFEAT) } \
else { say "skip: R-nofeat U-nofeat -- no third ngspice named by T2356_NOFEAT (a build that states no features and is no stock one)" }
proc use_sim {tag exe} {
  catch {ase::sim_clear}
  ase::sim_register ck2356_$tag $exe
  ase::sim_select ck2356_$tag
}
# does the executable of `tag` state its features? (the loop goes on only in a
# deck for one that states none)
proc states_features {tag exe} {
  use_sim $tag $exe
  set f [s_ans ase::preset_answer_for [ase::sim_choice_set [bench_state [file join $::scratch deck]] entry ck2356_$tag] 1]
  return [expr {![catch {dict get $f known} k] && $k eq {1}}]
}
# the deck ASE-L writes for the bench on the simulator `tag`
proc deck_of {tag rows {more {}} {nl {}}} {
  set rd [file join $::scratch deck] ; file mkdir $rd
  if {$nl eq {}} { set nl [bench_netlist 2] }
  set st [ase::sim_choice_set [bench_state $rd $rows $more] entry ck2356_$tag]
  return [s_ans ::ase::backend::ngspice::render_deck $st $nl]
}
# the lines of a deck from the line `from` up to the next line `to`, trimmed,
# both ends left out
proc between {deck from to} {
  set out {} ; set on 0
  foreach l [split $deck "\n"] {
    set t [string trim $l]
    if {$on && $t eq $to} { break }
    if {$on} { lappend out $t }
    if {!$on && $t eq $from} { set on 1 }
  }
  return $out
}
# the lines of the exit of the first loop of pieces of a deck, as they are
# written (from the loop's `  else` up to its `  end`, both left out)
proc exit_of {deck} {
  set L [split $deck "\n"]
  set a [lsearch -exact $L {  else}]
  if {$a < 0} { return NOEXIT }
  set b [lsearch -start $a -exact $L {  end}]
  return [lrange $L [expr {$a + 1}] [expr {$b - 1}]]
}
# how many lines of a deck hold one of the words the loop that goes on needs
proc words_in {deck} {
  set n 0
  foreach l [split $deck "\n"] {
    if {[regexp {ckat|ckidle|ckplot|\$\?interp|sim_status = 7} $l]} { incr n }
  }
  return $n
}
# the exit as the writer must give it for a stop time `end` and a bound `max`
proc want_exit {end max} {
  return [list \
    {    if $?interp} \
    "      if (length(time) = ckat) & (time\[length(time) - 1\] < $end) & (ckidle < $max)" \
    {        let ckidle = ckidle + 1} \
    {        set sim_status = 7} \
    {        resume} \
    {        if $sim_status = 7} \
    {          set sim_status = 0} \
    {        else} \
    {          setplot $ckplot} \
    {          set sim_status = 0} \
    {          let ckdone = 1} \
    {        end} \
    {      else} \
    {        let ckdone = 1} \
    {      end} \
    {    else} \
    {      let ckdone = 1} \
    {    end}]
}

# ============================================================================
# SECTION D -- THE LINES OF THE DECK
# ============================================================================
set MAX [s_ans ase::ckpt_idle_max]
check {B1 the loop may go on from a pause with no new row a whole number of times, more than one simulator step per row ever needs in a bench that can be run} \
  [expr {[string is integer -strict $MAX] && $MAX >= 10000}] 1
if {![usable $STOCK]} {
  say "skip: D1..D8 -- the deck rows need a simulator that states no features (no stock ngspice at $STOCK)"
} elseif {[states_features stock $STOCK]} {
  say "skip: D1..D8 -- the ngspice at $STOCK states its features: it is no stock one, and the loop of its decks does not go on"
} else {
if {[catch {
use_sim stock $STOCK
set dk [deck_of stock [list $TRAN]]
set L [split $dk "\n"]
check {D1 the exit of the loop of pieces, for a simulator that states no features: it goes on (one more `resume`) only with the variable `interp` set, the rows of the last checkpoint, a last time short of the stop time and fewer such pauses than the bound; every other branch ends the loop} \
  [exit_of $dk] [want_exit 0.00024999999975 $MAX]
set iw [lsearch -exact $L {while ckdone = 0}]
set ia [lsearch -exact $L {tran 1n 250u}]
check {D2 what the exit reads is noted where it is true: the plot's name behind the analysis line and in front of the loop, the rows at a checkpoint as the first line of the checkpoint's own lines} \
  [list [expr {$ia >= 0 && $ia < [lsearch -exact $L {set ckplot = $curplot}] && [lsearch -exact $L {set ckplot = $curplot}] < $iw}] \
        [lindex $L [expr {$iw + 1}]] [lindex $L [expr {$iw + 2}]] [lindex $L [expr {$iw + 3}]]] \
  [list 1 {  if length(time) >= $cktgt & time[length(time) - 1] < 0.00024999999975} {    let ckat = length(time)} {    unset appendwrite}]
set first [lsearch -regexp $L {^(op|tran|ac|dc)( |$)}]
check {D3 the two counters are made before the first analysis, where the loop's three are made, and set again for the analysis that is run in pieces} \
  [list [lsearch -all -exact $L {let ckat = 0}] [lsearch -all -exact $L {let ckidle = 0}]] \
  [list [list [expr {[lsearch -exact $L {let ckdone = 0}] + 1}] [expr {[lindex [lsearch -all -exact $L {let ckdone = 0}] 1] + 1}]] \
        [list [expr {[lsearch -exact $L {let ckdone = 0}] + 2}] [expr {[lindex [lsearch -all -exact $L {let ckdone = 0}] 1] + 2}]]]
check {D3b and the first of each stands above the first analysis line of the deck} \
  [expr {$first > 0 && [lsearch -exact $L {let ckidle = 0}] < $first}] 1
check {D4 a transient below the floor of points is not run in pieces, and its deck holds none of the words of the loop that goes on} \
  [list [regexp -all {while ckdone = 0} [deck_of stock [list {type tran enabled 1 step 1n stop 20u}]]] \
        [words_in [deck_of stock [list {type tran enabled 1 step 1n stop 20u}]]]] {0 0}
set dk2 [deck_of stock [list $TRAN {type tran enabled 1 step 10n stop 2.5m}]]
set ends {} ; foreach {- e} [regexp -all -inline {\(time\[length\(time\) - 1\] < (\S+)\) &} $dk2] { lappend ends $e }
check {D5 two long transients in one run: each loop goes on up to its own stop time, less one part in 1e9, and each sets the two counters again} \
  [list $ends [llength [lsearch -all -exact [split $dk2 "\n"] {let ckidle = 0}]] [llength [lsearch -all -exact [split $dk2 "\n"] {set ckplot = $curplot}]]] \
  {{0.00024999999975 0.0024999999975} 3 2}
set guard0 [lindex [s_ans ::ase::backend::ngspice::sim_status_guard] 0]
set tail [between $dk {delete all} $guard0]
set ie [lsearch -exact $tail {let ckend = time[length(time) - 1]}]
check {D6 the line of a transient that fell short carries a third word where the loop gave up going on, and that is the true branch of a comparison with the same bound: a count that cannot be read gives the line of two words} \
  [lrange $tail [expr {$ie + 1}] [expr {$ie + 5}]] \
  [list "if ckidle >= $MAX" {echo ASE-TRAN-SHORT $&ckend 0.00025 interp} {else} {echo ASE-TRAN-SHORT $&ckend 0.00025} {end}]
check {D7 asked for a row whose stop time is no number, or for a plan that is not counted in time, the writer of the exit gives no line and raises nothing} \
  [list [s_ans ::ase::backend::ngspice::ckpt_goes_on {type tran enabled 1 step 1n stop abc} {vector time step 5}] \
        [s_ans ::ase::backend::ngspice::ckpt_goes_on $TRAN {vector frequency step 5}] \
        [s_ans ::ase::backend::ngspice::ckpt_goes_on $TRAN {}]] {{} {} {}}
rename ::ase::ckpt_idle_max ::ase::ckpt_idle_max_2356
proc ::ase::ckpt_idle_max {} { return 7 }
set dk7 [deck_of stock [list $TRAN]]
rename ::ase::ckpt_idle_max {} ; rename ::ase::ckpt_idle_max_2356 ::ase::ckpt_idle_max
check {D8 the bound of the exit and the bound of the third word are one figure: a lower one moves both lines} \
  [list [regexp -all {\(ckidle < 7\)$} [lindex [exit_of $dk7] 1]] [llength [lsearch -all -regexp [split $dk7 "\n"] {^\s*if ckidle >= 7$}]]] {1 1}
set ex [exit_of $dk]
check {D10 the exit asks the simulator for its own variable `interp` before anything else: its one `resume` stands inside that question, and the other branch of the question is the exit of before} \
  [list [lindex $ex 0] [lrange $ex end-2 end] [lsearch -all -regexp $ex {^\s*resume$}]] \
  [list {    if $?interp} [list {    else} {      let ckdone = 1} {    end}] 4]
check {D11 a checkpoint is taken, and the transient resumed behind it, only while the last time is short of the stop time: the loop's question asks for the rows and for the time in one line, so a transient that ended on the row of a checkpoint goes to the exit; two long transients each ask for their own stop time} \
  [list [lsearch -all -inline -regexp $L {^  if length\(}] [lsearch -all -inline -regexp [split $dk2 "\n"] {^  if length\(}] \
        [llength [lsearch -all -regexp $L {^\s*resume$}]]] \
  [list [list {  if length(time) >= $cktgt & time[length(time) - 1] < 0.00024999999975}] \
        [list {  if length(time) >= $cktgt & time[length(time) - 1] < 0.00024999999975} {  if length(time) >= $cktgt & time[length(time) - 1] < 0.0024999999975}] 2]
set arm [lrange $L [expr {[lsearch -exact $L {    set cktgt = $&cknext}] + 1}] [expr {[lsearch -exact $L {    resume}] - 1}]]
check {D13 for a simulator that states no features the stop of the next piece is armed, under the option, only where more than a piece of rows is still to come (the time left in print steps, half a row of allowance), and as before without the option; the stop of the first piece is armed in front of the analysis line as before} \
  [list $arm [lsearch -all -inline -regexp $L {^stop after}]] \
  [list [list {    if $?interp} {      if ckstep + 0.5 < (0.00025 - time[length(time) - 1]) / 1e-09} {        stop after $cktgt} {      end} {    else} {      stop after $cktgt} {    end}] \
        [list {stop after $cktgt}]]
set TMX {type tran enabled 1 step 1n stop 250u tmax 0.2n uic 1}
set L1 [split [deck_of stock [list $TMX]] "\n"]
set a1 [lsearch -glob $L1 {echo ASE-CKPT-ARMED *}]
check {D15 the stop of the first piece, in front of the analysis line, has the same rule for a simulator that states no features: under the option it is armed only where the whole transient, from its start time to its stop time in print steps, has more rows than a piece, and without the option by the line of before, written as it was} \
  [list [lrange $L1 [expr {$a1 + 1}] [expr {$a1 + 8}]] \
        [s_ans ::ase::backend::ngspice::ckpt_arm_first {type tran enabled 1 step 1n stop 250u tstart 50u} {vector time step 5}] \
        [s_ans ::ase::backend::ngspice::ckpt_arm_first {type tran enabled 1 step abc stop 250u} {vector time step 5}] \
        [s_ans ::ase::backend::ngspice::ckpt_arm_first {type tran enabled 1 step 1n stop 250u tstart abc} {vector time step 5}] \
        [s_ans ::ase::backend::ngspice::ckpt_arm_first $TMX {vector frequency step 5}]] \
  [list [list {if $?interp} {  if ckstep + 0.5 < 250000} {    stop after $cktgt} {  end} {else} {stop after $cktgt} {end} {tran 1n 250u 0 0.2n uic}] \
        [list {if $?interp} {  if ckstep + 0.5 < 200000} {    stop after $cktgt} {  end} {else} {stop after $cktgt} {end}] \
        [list {stop after $cktgt}] [list {stop after $cktgt}] [list {stop after $cktgt}]]
check {D14 asked for a row whose print step is no number, the writer arms the next stop with the one line of before} \
  [list [s_ans ::ase::backend::ngspice::ckpt_arm_next {type tran enabled 1 step abc stop 250u} {vector time step 5}] \
        [s_ans ::ase::backend::ngspice::ckpt_arm_next {type tran enabled 1 step 1n stop abc} {vector time step 5}]] \
  [list [list {    stop after $cktgt}] [list {    stop after $cktgt}]]
check {D12 asked for a row whose stop time is no number, or for a plan that is not counted in time, the writer gives no second test: the loop's question is the one of before} \
  [list [s_ans ::ase::backend::ngspice::ckpt_not_ended {type tran enabled 1 step 1n stop abc} {vector time step 5}] \
        [s_ans ::ase::backend::ngspice::ckpt_not_ended $TRAN {vector frequency step 5}] \
        [s_ans ::ase::backend::ngspice::ckpt_not_ended $TRAN {vector time step 5}]] \
  [list {} {} { & time[length(time) - 1] < 0.00024999999975}]
} derr]} { check {D0 section D ran to the end} "RAISED:$derr" {} }
}
if {![usable $LINK] || ![states_features link $LINK]} {
  say "skip: D9 -- no ngspice that states its features at $LINK"
} else {
  use_sim link $LINK
  set dkl [deck_of link [list $TRAN] $INTERP]
  check {D9 for an executable that states its features the transient is run in pieces, the exit of its loop is the one line of before, and the deck holds none of the words of the loop that goes on} \
    [list [regexp -all {while ckdone = 0} $dkl] [exit_of $dkl] [words_in $dkl] [regexp -all {ASE-TRAN-SHORT} $dkl]] \
    [list 1 [list {    let ckdone = 1}] 0 0]
  check {D9b and its loop asks the same question as every other deck's: the rows of the checkpoint and a last time short of the stop time} \
    [lsearch -all -inline -regexp [split $dkl "\n"] {^  if length\(}] \
    [list {  if length(time) >= $cktgt & time[length(time) - 1] < 0.00024999999975}]
  check {D9c and it arms every stop with the one line of before: in front of the analysis line and behind each checkpoint} \
    [lsearch -all -inline -regexp [split $dkl "\n"] {stop after}] \
    [list {stop after $cktgt} {    stop after $cktgt}]
}

# ============================================================================
# SECTION R -- THE BENCHES UNDER THE OPTION AND THEIR TWIN, RUN BY ASE-L
# ============================================================================
set ::said {}
rename ::ase::echo ::ase::echo_2356
proc ::ase::echo {args} { lappend ::said [lindex $args 0] ; return [uplevel 1 [linsert $args 0 ::ase::echo_2356]] }
# T2356_RUNROOT=<a folder>: the run folders are made there and stay after the
# suite (the decks, the logs and the results files of each run, to look at)
set RUNROOT $scratch
if {[info exists ::env(T2356_RUNROOT)] && [file isdirectory $::env(T2356_RUNROOT)]} { set RUNROOT $::env(T2356_RUNROOT) }
proc rundir_for {tag name nl} {
  set rd [file join $::RUNROOT run_${tag}_$name] ; file mkdir $rd
  spit [file join $rd ckb.spice] $nl
  ## the simulator of this run keeps to two threads
  spit [file join $rd .spiceinit] "set num_threads=2\n"
  return $rd
}
# the last value of the first quantity (the time) of a results file of one
# plot of real numbers, written binary: {} where the file is not that
proc last_time {raw} {
  set t [slurp $raw]
  set at [string first "Binary:\n" $t]
  set nv {} ; regexp -line {^No\. Variables:\s*([0-9]+)} $t -> nv
  set np {} ; regexp -line {^No\. Points:\s*([0-9]+)} $t -> np
  if {$at < 0 || $nv eq {} || $np eq {} || $np < 1} { return {} }
  set data [string range $t [expr {$at + 8}] end]
  if {[string length $data] != $nv * $np * 8} { return {} }
  binary scan [string range $data [expr {($np - 1) * $nv * 8}] [expr {($np - 1) * $nv * 8 + 7}]] d v
  return $v
}
# what a run left: {exit status} {RUN-FAILED lines in the log} {the marker of a
# finished run} {checkpoints done} {the verdict of ase::run_completed}
# {points of the one plot of the results file} {the last time in it}
# {points of the one plot of the checkpoint file} {pauses at a stop in the log}
# {runs a `resume` started} {the name of the one plot of the results file}
proc left_by {st} {
  set log [slurp [::ase::backend::ngspice::log_file $st]]
  set ex NOFOOTER ; regexp {=== exit (-?[0-9]+) after} $log -> ex
  set raw [::ase::backend::ngspice::raw_file $st]
  set rp {} ; set lt {} ; set pn {}
  if {[file isfile $raw]} {
    set p [s_ans ase::cap_raw_plots $raw]
    if {[llength $p] == 1} { set rp [lindex [lindex $p 0] 1] ; set lt [last_time $raw] ; set pn [lindex [lindex $p 0] 0] } else { set rp "PLOTS:[llength $p]" }
  }
  set ck [s_ans ase::ckpt_path $st]
  set cp {}
  if {[file isfile $ck]} {
    set p [s_ans ase::cap_raw_plots $ck]
    if {[llength $p] == 1} { set cp [lindex [lindex $p 0] 1] } else { set cp "PLOTS:[llength $p]" }
  }
  return [list $ex [regexp -all -line {^RUN-FAILED$} $log] [regexp -all -line {^ASE-RUN-COMPLETE$} $log] \
            [regexp -all -line {^ASE-CKPT-DONE } $log] [s_ans ase::run_completed $::SIM $st $log] $rp $lt $cp \
            [regexp -all {condition met: stop} $log] [regexp -all {Note: run starting} $log] $pn]
}
# the deck's own line of a transient that fell short: {time reached, time
# asked, the third word where the line carries one}
proc short_said {st} {
  set a {} ; set b {} ; set c {}
  regexp -line {^ASE-TRAN-SHORT (\S+) (\S+)(?: (\S+))?$} [slurp [::ase::backend::ngspice::log_file $st]] -> a b c
  return [list $a $b $c]
}
# one run of the bench by ASE-L's own Run of a netlist on disk
proc run_case {tag exe name nl {rows {}} {more {}}} {
  set rd [rundir_for $tag $name $nl]
  use_sim $tag $exe
  set st [ase::sim_choice_set [bench_state $rd $rows $more] entry ck2356_$tag]
  set ::said {}
  set id [ase::run_existing $st]
  ase::wait $id
  for {set i 0} {$i < 200 && ![regexp {=== exit (-?[0-9]+) after} [slurp [::ase::backend::ngspice::log_file $st]]]} {incr i} { update ; after 50 }
  update
  return [list $st [left_by $st] $::said]
}
proc reason_of {said} {
  foreach s $said { if {[string match {ase: the simulator's first error line: *} $s]} { return [string range $s 39 end] } }
  return {}
}
proc salvage_of {said} {
  set out {}
  foreach s $said { if {[string match {ase: salvage -- *} $s]} { lappend out [string range $s 16 end] } }
  return $out
}
proc near {x v} { return [expr {[string is double -strict $x] && abs($x - $v) <= 1e-9 * abs($v)}] }

if {[catch {
foreach {tag exe} $SIMSU {
  set n {}
  foreach {id what nl rows stop points} [list \
      1 {a pulse with edges of 10 ps every microsecond, `tran 1n 250u`} [bench_netlist 2 $PULSE] [list $TRAN] 250e-6 250001 \
      2 {the same pulse, `tran 10n 2.5m`} [bench_netlist 2 $PULSE] [list {type tran enabled 1 step 10n stop 2.5m}] 2.5e-3 250001 \
      3 {no pulse, `tran 1n 250u` with a maximum step of half the print step} [bench_netlist 2] [list {type tran enabled 1 step 1n stop 250u tmax 0.5n}] 250e-6 250001 \
      6 {the pulse half a nanosecond before every whole microsecond, `tran 1n 100u`: the last checkpoint is one row before the end, with an edge between the two} [bench_netlist 2 $LATE] [list {type tran enabled 1 step 1n stop 100u}] 100e-6 100001] {
    lassign [run_case $tag $exe b$id $nl $rows $INTERP] st got said
    say "note: R-$tag-$id $what, under the option, on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker [lindex $got 2], checkpoints [lindex $got 3], verdict [lindex $got 4], points {[lindex $got 5]}, last time {[lindex $got 6]}, checkpoint file {[lindex $got 7]}, pauses at a stop [lindex $got 8], the deck's line {[short_said $st]}"
    check "R-$tag-$id $what, under the option `interp`, on the $tag ngspice: a finished run, every row of the transient in the results file (one for each print step and the first), the last of them at the stop time, no checkpoint file left, nothing said of a failure" \
      [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [lindex $got 5] [near [lindex $got 6] $stop] [lindex $got 7] \
            [salvage_of $said] [reason_of $said]] \
      [list 0 0 1 complete $points 1 {} {} {}]
    lappend n [expr {[lindex $got 8] - [lindex $got 3]}]
  }
  if {[states_features $tag $exe]} {
    check "R-$tag-4 the $tag ngspice states its features, its loop is the loop of before: in none of the four runs a pause came without a checkpoint" $n {0 0 0 0}
  } else {
    check "R-$tag-4 on the $tag ngspice each of the four runs did pause with no new row (more pauses at a stop than checkpoints): the loop went on from each" \
      [lmap x $n {expr {$x >= 1}}] {1 1 1 1}
  }
  lassign [run_case $tag $exe twin [bench_netlist 2 $PULSE] [list $TRAN]] st got said
  say "note: R-$tag-5 the twin without the option on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker [lindex $got 2], checkpoints [lindex $got 3], verdict [lindex $got 4], points {[lindex $got 5]}, last time {[lindex $got 6]}, pauses at a stop [lindex $got 8]"
  check "R-$tag-5 the twin without the option (the pulse, `tran 1n 250u`) on the $tag ngspice: a finished run with the rows of the simulator's own steps, the last at the stop time, and as many pauses as checkpoints" \
    [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [expr {[lindex $got 5] > 250001}] [near [lindex $got 6] 250e-6] \
          [lindex $got 7] [expr {[lindex $got 8] - [lindex $got 3]}]] \
    {0 0 1 complete 1 1 {} 0}
}
} rerr]} { check {R0 section R ran to the end} "RAISED:$rerr" {} }

# ============================================================================
# SECTION G -- A TRANSIENT THAT IS NOT PAUSED IS NOT RESUMED TWICE; A LOOP THAT
# GIVES UP
# ============================================================================
# `tran 1n 500.007u` is run in pieces of 100001 rows, so the first checkpoint
# is the row at 100 us: the last row before the source falls and the simulator
# gives the transient up, between two rows. The transient then has the rows of
# the checkpoint and is not paused. A `resume` of the stock ngspice with no
# run in progress starts a run of the netlist's own analysis cards.
if {[catch {
foreach {tag exe} $SIMS {
  if {[states_features $tag $exe]} {
    say "skip: G-$tag-1 G-$tag-2 G-$tag-3 G-$tag-4 G-$tag-5 G-$tag-6 -- the ngspice at $exe states its features: the loop of its decks does not go on"
    continue
  }
  set GROW {type tran enabled 1 step 1n stop 500.007u}
  foreach {id what cards} [list 1 {no analysis card in the netlist} {} 2 {a card `.tran 1n 3u` in the netlist} ".tran 1n 3u\n"] {
    lassign [run_case $tag $exe g$id [bench_netlist 0 $cards] [list $GROW] $INTERP] st got said
    lassign [short_said $st] r a w
    say "note: G-$tag-$id the transient given up right behind its first checkpoint, $what, on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker [lindex $got 2], checkpoints [lindex $got 3], verdict [lindex $got 4], results file {[lindex $got 5]}, checkpoint file {[lindex $got 7]}, pauses at a stop [lindex $got 8], runs started by a resume [lindex $got 9], the deck's line {$r $a $w}, reason {[reason_of $said]}"
    check "G-$tag-$id a transient the simulator gives up between two rows right behind a checkpoint, $what: one `resume` at most reaches it (the run it starts is seen and the loop ends), the run reads failed, the checkpoint file holds the transient's own rows, the deck's line says where it ended with no third word, and the simulator's reason is quoted" \
      [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [lindex $got 5] [lindex $got 3] [lindex $got 7] \
            [lindex $got 9] [near $r 100e-6] $a $w [string match {*Timestep too small*} [reason_of $said]]] \
      {1 1 0 aborted {} 1 100001 1 1 0.000500007 {} 1}
  }
  # a pause that brought new rows is not one to go on from, whatever the option
  # says: the bench's own `stop`, and a transient given up with rows gained
  lassign [run_case $tag $exe g5 [bench_netlist 2] [list {type tran enabled 1 step 1n stop 250u x {{stop when v(a) gt 0.8}}}] $INTERP] st got said
  say "note: G-$tag-5 a bench that ends its transient by its own `stop`, under the option, on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker [lindex $got 2], verdict [lindex $got 4], points {[lindex $got 5]}, pauses at a stop [lindex $got 8], runs started by a resume [lindex $got 9]"
  check "G-$tag-5 a bench that ends its transient by a `stop` of its own, under the option: the loop does not go on from that pause; a finished run whose plot ends where the bench's `stop` was met, long before the first checkpoint" \
    [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [expr {[string is integer -strict [lindex $got 5]] && [lindex $got 5] >= 500 && [lindex $got 5] <= 20000}] \
          [lindex $got 8] [lindex $got 9]] \
    {0 0 1 complete 1 1 0}
  lassign [run_case $tag $exe g6 [bench_netlist 0] [list {type tran enabled 1 step 1n stop 200u}] $INTERP] st got said
  lassign [short_said $st] r a w
  say "note: G-$tag-6 the transient given up after its second checkpoint with rows gained, under the option, on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], verdict [lindex $got 4], checkpoints [lindex $got 3], checkpoint file {[lindex $got 7]}, runs started by a resume [lindex $got 9], the deck's line {$r $a $w}"
  check "G-$tag-6 a transient the simulator gives up with rows gained since its last checkpoint, under the option: no `resume` reaches it; the run reads failed with every row kept and the reason quoted" \
    [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [lindex $got 5] [expr {[lindex $got 3] >= 2}] \
          [expr {[string is integer -strict [lindex $got 7]] && [lindex $got 7] > 100000}] [lindex $got 9] $a $w [string match {*Timestep too small*} [reason_of $said]]] \
    {1 1 0 aborted {} 1 1 0 0.0002 {} 1}
  # a loop that gives up going on: the bound lowered to one such pause
  rename ::ase::ckpt_idle_max ::ase::ckpt_idle_max_2356
  proc ::ase::ckpt_idle_max {} { return 1 }
  set rc [catch {run_case $tag $exe g3 [bench_netlist 2 $PULSE] [list $TRAN] $INTERP} res]
  rename ::ase::ckpt_idle_max {} ; rename ::ase::ckpt_idle_max_2356 ::ase::ckpt_idle_max
  if {$rc} { error $res }
  lassign $res st got said
  lassign [short_said $st] r a w
  set done {} ; foreach {- done} [regexp -all -inline -line {^ASE-CKPT-DONE ([0-9]+)} [slurp [::ase::backend::ngspice::log_file $st]]] {}
  say "note: G-$tag-3 the pulse bench with the bound at one pause on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker [lindex $got 2], verdict [lindex $got 4], results file {[lindex $got 5]}, checkpoint file {[lindex $got 7]}, last checkpoint {$done}, the deck's line {$r $a $w}, salvage {[salvage_of $said]}"
  check "G-$tag-3 a loop that may go on from one such pause only and meets a second: the run reads failed, the checkpoint file holds every row the plot had, and the deck's line says where the transient ended, what it was asked for and the third word" \
    [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [lindex $got 5] \
          [expr {$done ne {} && [lindex $got 7] eq $done}] [expr {[string is double -strict $r] && $r > 1e-6 && $r < 240e-6}] $a $w] \
    {1 1 0 aborted {} 1 1 0.00025 interp}
  check "G-$tag-4 the line about it says where the transient ended, that the simulator gave no reason, where every point is kept, that the option is set and what to do; it does not name the cure for a bench's own `stop`, and no reason line is quoted" \
    [list [salvage_of $said] [reason_of $said]] \
    [list [list "this run failed: its transient ended at [s_ans ase::ckpt_time_text $r] of the 250 us it was asked to run to, and the simulator gave no reason. Every point computed is kept: the 'Transient Analysis' plot at [lindex $got 7] points, in ckb_ase.raw.ckpt. The option 'interp' is set: with it this ngspice pauses again and again at a checkpoint without a new point, and ASE-L gave up going on. Take the option out and run again."] {}]
}
} gerr]} { check {G0 section G ran to the end} "RAISED:$gerr" {} }

# ============================================================================
# SECTION U -- A TRANSIENT THAT ENDED ON THE ROW OF A CHECKPOINT IS NOT RESUMED
# ============================================================================
# With `uic` the plot has no row at time 0, so under the option a transient of
# 250,000 print steps has 250,000 rows and its LAST row is the row of the fifth
# checkpoint: the transient has ended there and is not paused. A `resume` with
# no run in progress starts a run of the netlist's own analysis cards, and the
# plot of that run would be what is written as the result.
set UIC {type tran enabled 1 step 1n stop 250u uic 1}
if {[catch {
foreach {tag exe} $SIMSU {
  foreach {id what nl} [list \
      1 {no analysis card in the netlist} [bench_netlist 2 $PULSE] \
      2 {a card `.tran 1n 3u` in the netlist} [bench_netlist 2 "$PULSE.tran 1n 3u\n"] \
      3 {a card `.op` in the netlist} [bench_netlist 2 "$PULSE.op\n"] \
      4 {the bench without the pulse, a card `.tran 1n 3u` in the netlist} [bench_netlist 2 ".tran 1n 3u\n"]] {
    lassign [run_case $tag $exe u$id $nl [list $UIC] $INTERP] st got said
    say "note: U-$tag-$id `tran 1n 250u uic` under the option, $what, on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker [lindex $got 2], checkpoints [lindex $got 3], verdict [lindex $got 4], the one plot {[lindex $got 10]} of {[lindex $got 5]} points, last time {[lindex $got 6]}, checkpoint file {[lindex $got 7]}, runs started by a resume [lindex $got 9]"
    check "U-$tag-$id a transient with `uic` under the option, which ends on the row of its last checkpoint, $what, on the $tag ngspice: a finished run; no `resume` reaches it, so no run of the netlist's own is started; the results file holds the transient the bench asked for, its 250,000 rows, the last at the stop time" \
      [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [lindex $got 10] [lindex $got 5] [near [lindex $got 6] 250e-6] [lindex $got 7] [lindex $got 9]] \
      {0 0 1 complete {Transient Analysis} 250000 1 {} 0}
  }
}
} uerr]} { check {U0 section U ran to the end} "RAISED:$uerr" {} }

# ============================================================================
# SECTION N -- THE ANALYSIS BEHIND A TRANSIENT THAT ENDED ON A CHECKPOINT'S ROW
# ============================================================================
# A stop that the last row of a transient meets leaves a pause asked for, and a
# simulator that states no features takes it at the first point of the NEXT
# analysis: that analysis had one row in a run that read finished. The first
# transient of each bench here is `tran 1n 250u uic` under the option (250,000
# rows, the last on the row of its fifth checkpoint); what stands behind it
# must be whole.
proc plots_of {st} {
  set raw [::ase::backend::ngspice::raw_file $st]
  if {![file isfile $raw]} { return NOFILE }
  set out {}
  foreach p [s_ans ase::cap_raw_plots $raw] { lappend out [list [lindex $p 0] [lindex $p 1]] }
  return $out
}
if {[catch {
foreach {tag exe} $SIMSU {
  foreach {id what nl rows want} [list \
      1 {two long transients, `tran 1n 250u uic` and `tran 1n 300u`} [bench_netlist 2 $PULSE] \
        [list $UIC {type tran enabled 1 step 1n stop 300u}] {{{Transient Analysis} 250000} {{Transient Analysis} 300001}} \
      2 {a long and a short transient, `tran 1n 250u uic` and `tran 1n 20u`} [bench_netlist 2 $PULSE] \
        [list $UIC {type tran enabled 1 step 1n stop 20u}] {{{Transient Analysis} 250000} {{Transient Analysis} 20001}} \
      3 {the two long transients on the bench without the pulse} [bench_netlist 2] \
        [list $UIC {type tran enabled 1 step 1n stop 300u}] {{{Transient Analysis} 250000} {{Transient Analysis} 300001}} \
      4 {three transients, `tran 1n 250u uic`, `tran 1n 20u` and `tran 1n 30u`} [bench_netlist 2 $PULSE] \
        [list $UIC {type tran enabled 1 step 1n stop 20u} {type tran enabled 1 step 1n stop 30u}] \
        {{{Transient Analysis} 250000} {{Transient Analysis} 20001} {{Transient Analysis} 30001}}] {
    lassign [run_case $tag $exe n$id $nl $rows $INTERP] st got said
    set pl [plots_of $st]
    say "note: N-$tag-$id $what, under the option, on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker [lindex $got 2], verdict [lindex $got 4], the plots of the results file {$pl}, runs started by a resume [lindex $got 9]"
    check "N-$tag-$id $what, under the option, on the $tag ngspice: a finished run, and every transient of it is whole in the results file, the one behind the transient that ended on the row of a checkpoint too" \
      [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] $pl [lindex $got 9]] \
      [list 0 0 1 complete $want 0]
  }
}
} nerr]} { check {N0 section N ran to the end} "RAISED:$nerr" {} }

# ============================================================================
# SECTION P -- THE STOP OF THE FIRST PIECE, WHERE THE WHOLE TRANSIENT IS ONE PIECE
# ============================================================================
# The estimate of points is taken from the maximum step where one is given.
# With a maximum step a fifth of the print step the piece is as long as the
# whole transient under the option, and with `uic` the last row has the count
# of the first stop. What stands behind such a transient must be whole.
set TMX {type tran enabled 1 step 1n stop 250u tmax 0.2n uic 1}
set SHORT {type tran enabled 1 step 1n stop 20u}
if {[catch {
foreach {tag exe} $SIMSU {
  foreach {id what nl rows more want} [list \
      1 {`tran 1n 250u 0 0.2n uic`, then `tran 1n 20u`, under the option} [bench_netlist 2 $PULSE] [list $TMX $SHORT] $INTERP \
        {{{Transient Analysis} 250000} {{Transient Analysis} 20001}} \
      2 {`tran 1n 250u 0 0.2n uic`, then `tran 1n 300u`, under the option} [bench_netlist 2 $PULSE] \
        [list $TMX {type tran enabled 1 step 1n stop 300u}] $INTERP {{{Transient Analysis} 250000} {{Transient Analysis} 300001}} \
      3 {the first of these on the bench without the pulse} [bench_netlist 2] [list $TMX $SHORT] $INTERP \
        {{{Transient Analysis} 250000} {{Transient Analysis} 20001}} \
      4 {`tran 10n 2.5m 0 2n uic`, then `tran 1n 20u`, under the option} [bench_netlist 2 $PULSE] \
        [list {type tran enabled 1 step 10n stop 2.5m tmax 2n uic 1} $SHORT] $INTERP {{{Transient Analysis} 250000} {{Transient Analysis} 20001}} \
      5 {the first bench with a card `.op` of the netlist's own and no second transient} [bench_netlist 2 "$PULSE.op\n"] [list $TMX] $INTERP \
        {{{Transient Analysis} 250000}} \
      6 {`tran 1n 250u 0 0.2n` without `uic`, then `tran 1n 20u`, under the option} [bench_netlist 2 $PULSE] \
        [list {type tran enabled 1 step 1n stop 250u tmax 0.2n} $SHORT] $INTERP {{{Transient Analysis} 250001} {{Transient Analysis} 20001}}] {
    lassign [run_case $tag $exe p$id $nl $rows $more] st got said
    set pl [plots_of $st]
    say "note: P-$tag-$id $what, on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker [lindex $got 2], checkpoints [lindex $got 3], verdict [lindex $got 4], the plots of the results file {$pl}, runs started by a resume [lindex $got 9]"
    check "P-$tag-$id $what, on the $tag ngspice: a finished run at exit 0, and every transient of it is whole in the results file" \
      [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] $pl [lindex $got 9]] \
      [list 0 0 1 complete $want 0]
  }
}
} perr]} { check {P0 section P ran to the end} "RAISED:$perr" {} }

# ============================================================================
# SECTION I -- THE LOOP AND THE FILE OF OPERATING POINTS AT TIMES OF THE RUN
# ============================================================================
# A transient that keeps its devices' operating points at times of the run
# (issue 2354) writes the file of them at each checkpoint, behind the
# checkpoint's own file, and once more behind the loop. A transient that ended
# on the row of a checkpoint takes no checkpoint there (section U), so the
# times it reached behind the checkpoint before are in the file only by the
# block behind the loop.
proc states_cap {exe cap} {
  if {[auto_execok timeout] eq {}} { return 0 }
  if {[catch {exec timeout -k 2 10 $exe -b -n --features < /dev/null 2> /dev/null} out]} { return 0 }
  return [regexp -line "^capability\\.$cap=0*\[1-9\]\[0-9\]*\$" $out]
}
proc times_are {got want} {
  if {[llength $got] != [llength $want]} { return "DIFFER:$got" }
  foreach g $got w $want {
    if {![string is double -strict $g] || abs($g - $w) > 1e-5 * abs($w)} { return "DIFFER:$got" }
  }
  return same
}
if {[catch {
foreach {tag exe} $SIMS {
  if {![states_cap $exe tran-infotimes]} {
    say "skip: I-$tag-1 I-$tag-2 -- the ngspice at $exe does not state capability.tran-infotimes: no deck is written for a transient that names such times (issue 2354's suite holds that)"
    continue
  }
  foreach {id what row points} [list \
      1 {`tran 1n 250u uic`, which ends on the row of its last checkpoint} {type tran enabled 1 step 1n stop 250u uic 1 infotimes {10u 130u 249u}} 250000 \
      2 {`tran 1n 250u`, whose last row is one behind its last checkpoint} {type tran enabled 1 step 1n stop 250u infotimes {10u 130u 249u}} 250001] {
    lassign [run_case $tag $exe i$id [bench_netlist 2 $PULSE] [list $row] $INTERP] st got said
    set f [s_ans ase::itimes_path $st]
    set kept {} ; catch {set kept [ase::itimes_times $f]}
    say "note: I-$tag-$id $what, with three times named and the option, on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker [lindex $got 2], checkpoints [lindex $got 3], verdict [lindex $got 4], the one plot {[lindex $got 10]} of {[lindex $got 5]} points, last time {[lindex $got 6]}, runs started by a resume [lindex $got 9]; the file of kept points holds the times {$kept}"
    check "I-$tag-$id the pulse bench under the option, $what, with the times 10u 130u 249u named for its devices' operating points, on the $tag ngspice: a finished run with every row, no run started by a `resume`, and the file of kept points holds all three times, the last of them behind the last checkpoint that was taken" \
      [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [lindex $got 10] [lindex $got 5] [near [lindex $got 6] 250e-6] [lindex $got 9] \
            [times_are $kept {1e-5 1.3e-4 2.49e-4}] [file exists $f.tmp]] \
      [list 0 0 1 complete {Transient Analysis} $points 1 0 same 0]
  }
}
} ierr]} { check {I0 section I ran to the end} "RAISED:$ierr" {} }

# ============================================================================
# SECTION W -- THE SAME THROUGH THE SESSION WINDOW (a display)
# ============================================================================
# The bench's measure is the largest v(a) of the transient: about 0.86 over
# the 250 us the bench asks for, about 0.42 over the 3 us of the netlist's own
# card.
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  say "skip: W-stock W-link -- no display on this arm: no session window is made (what the run leaves is section U)"
} elseif {![llength $SIMS]} {
  say "skip: W-stock W-link -- no ngspice on this machine to run the bench"
} else {
if {[catch {
set ::bgerrs {}
set oldbg [interp bgerror {}]
interp bgerror {} [list apply {{msg opts} { lappend ::bgerrs $msg }}]
file mkdir [file join $scratch aselib ckb schematic]
spit [file join $scratch aselib ckb schematic ckb.sch] "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
spit [file join $scratch library.defs] "DEFINE aselib [file join $scratch aselib]\n"
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
library_new_view aselib ckb ngspice_state1 ngspice_state1
set ukey [ase::session_key aselib ckb ngspice_state1]
check {W1 the fixture bench opens} [ase::open_state aselib ckb ngspice_state1] 1
update
set top [ase::ui::window_for $ukey]
catch {wm geometry $top 900x560}
update
foreach {tag exe} $SIMS {
  use_sim $tag $exe
  set rd [rundir_for w$tag uic [bench_netlist 2 "$PULSE.tran 1n 3u\n"]]
  set st [ase::session_state $ukey]
  dict set st design {lib aselib cell ckb view schematic}
  dict set st rundir $rd
  dict set st analyses [list $UIC]
  dict set st outputs {{expr v(a) save 1 plot 0} {expr v(out) save 1 plot 0}}
  dict set st measurements {{name amax analysis tran kind max target v(a)}}
  dict set st options {{name interp value 1}}
  set st [ase::sim_choice_set $st entry ck2356_$tag]
  ase::session_update $ukey $st
  ase::ui::populate $ukey
  update
  # Simulation > Run (the netlist on disk), waited for with a bound
  set ::said {}
  $top.mb.sim invoke {Run}
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < 60000} {
    update
    if {[ase::ui::run_busy $ukey] eq {} && [$top.status.stat cget -text] ne {Status: Running} \
        && [ase::session_getattr $ukey run_id {}] eq {}} { break }
    after 50
  }
  update ; after 200 ; update
  set stat [$top.status.stat cget -text]
  set got [left_by [ase::session_state $ukey]]
  set mv {} ; regexp {amax = (\S+)} [join [s_ans ase::meas_report $SIM [ase::session_state $ukey]] "\n"] -> mv
  set tabv [lindex [lindex [s_ans ase::ui::meas_tab_rows $ukey] 0] 2]
  say "note: W-$tag the `uic` bench with a card `.tran 1n 3u` in the window on $exe: `$stat` on [$top.status.stat cget -background]; the one plot {[lindex $got 10]} of {[lindex $got 5]} points; amax by the report {$mv}, in the Measures tab `$tabv`; runs started by a resume [lindex $got 9]"
  check "W-$tag-2 the bench with `uic`, the option and a card `.tran 1n 3u` of the netlist's own, run by Simulation > `Run` on the $tag ngspice: `Status: Ready`, the results file holds the bench's transient, and the measure a designer reads is that transient's (the largest v(a) of 250 us), not the card's" \
    [list $stat [lindex $got 10] [lindex $got 5] [expr {[string is double -strict $mv] && $mv > 0.85 && $mv < 0.87}] \
          [expr {[string is double -strict $tabv] && $tabv > 0.85 && $tabv < 0.87}]] \
    [list {Status: Ready} {Transient Analysis} 250000 1 1]
}
check {W9 no gesture of this section raised a background error} $::bgerrs {}
catch {interp bgerror {} $oldbg}
catch {ase::ui::close $ukey}
update
} werr]} { check {W0 section W ran to the end} "RAISED:$werr" {} }
}

catch {rename ::ase::echo {} ; rename ::ase::echo_2356 ::ase::echo}
catch {ase::sim_clear}

if {$fail} {
  say "RESULT: $fail FAILED ($npass passed)"
} else {
  puts "OVERALL: ok ($npass checks)"
  say "RESULT: ALL PASS ($npass checks)"
}
flush stdout
catch {xschem set modified 0}
exit [expr {$fail ? 1 : 0}]
