# tests/headless/test_ase_checkpointed_tran_that_fails_2353.tcl -- ISSUE 2353: A
# LONG TRANSIENT THAT FAILS AFTER A CHECKPOINT IS A FAILED RUN.
#
# ASE-L runs a transient of many points in pieces (a checkpoint after each
# piece, so that Simulation > `Stop` keeps what was computed). A piece that the
# simulator gives up (`Timestep too small`) ends the loop of pieces as a
# finished transient does: short of the next checkpoint. A simulator that says
# nothing of it in `$sim_status` behind a `resume` then passed the deck's guard,
# the short transient was written into the results file, the run ended with
# status 0 and the window showed it as a finished run. For such a simulator
# (one that does not state its features) the deck compares the time the
# transient reached with the time it was asked to run to, behind the loop, and
# ends such a run as a failed one before anything is written. A bench that can
# end its transient by its own word (the option `autostop`, a `stop` line, in
# the bench, its netlist or a file they include) has no such test and reads as
# it always did. Where the test ends a run it first writes the plot as it
# stands to the checkpoint file and says where the transient ended; where the
# simulator gave no reason, the line about it names the cure.
#
# WHAT THIS FILE HOLDS
#   D   the lines of the deck                                       (every arm)
#   R   the failing bench and its good twin, run by ASE-L on each simulator
#       of this machine: the stock ngspice and the one of the user's link
#                                                                   (every arm)
#   F   a bench that ends its transient itself, on each simulator   (every arm)
#   K   what the test keeps and says where it ends a run            (every arm)
#   S   what is said of what a failed run kept, and what a stopped one says
#                                                                   (every arm)
#   W   what the session window says after each                     (a display)
#
# THE BENCH is this file's own netlist, run as ASE-L's `Run` runs a netlist
# that is on disk: a source that falls at 100 us into a comparator with no
# stable answer, behind an RC low-pass. `tran 1n 200u` is run in pieces; the
# fault comes after the second checkpoint. The twin's source does not fall.
#
# Armed spelling: tests/headless/run_suites.sh [--nogui|--logdir] test_ase_checkpointed_tran_that_fails_2353
#
# SEEN RED: the receipt doc/claude/left_1915_batch/receipts/R15-H-fix.md names
# the rows that were red on the code before the issue and before its repair.

set fail 0; set npass 0
proc say {line} {
  puts $line
  if {[info exists ::env(T2353_OUT)] && $::env(T2353_OUT) ne {}} {
    catch {set fd [open $::env(T2353_OUT) a] ; puts $fd $line ; close $fd}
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
set scratch [test_scratch ckfail2353]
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
# `low` is what the source falls to at 100 us: 0 leaves the comparator with no
# stable answer (the simulator gives the transient up there), 2 changes nothing.
# `cards`: further lines of the netlist (a measure card, an option, a block of
# commands)
proc bench_netlist {low {cards {}}} {
  return "** sch_path: /fixture/ckb.sch\n**.subckt ckb\nV1 in 0 pwl(0 2 100u 2 100.001u $low)\nB1 out 0 V = (v(in) - 0.5*v(out)) > 0 ? 1 : -1\nR1 out 0 1k\nV2 s 0 sin(0 1 100k)\nR2 s a 1k\nC1 a 0 1n\n$cards**.ends\n.end\n"
}
set TRAN {type tran enabled 1 step 1n stop 200u}
# a measure card that is fulfilled at the first rise of v(a) through 0.5
set MEAS ".meas tran tcross when v(a)=0.5 rise=1\n"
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
if {[info exists ::env(T2353_STOCK)] && $::env(T2353_STOCK) ne {}} { set STOCK $::env(T2353_STOCK) }
set LINK [file join [test_real_home] .local bin ngspice]
if {[info exists ::env(T2353_LINK)] && $::env(T2353_LINK) ne {}} { set LINK $::env(T2353_LINK) }
proc usable {p} { return [expr {[file executable $p] && ![file isdirectory $p]}] }
set SIMS {}
if {[usable $STOCK]} { lappend SIMS stock $STOCK } else { say "skip: R-stock F-stock S-stock W-stock -- no stock ngspice at $STOCK" }
if {[usable $LINK] && [file normalize $LINK] ne [file normalize $STOCK]} { lappend SIMS link $LINK } \
else { say "skip: R-link F-link S-link W-link -- no second ngspice at $LINK" }
proc use_sim {tag exe} {
  catch {ase::sim_clear}
  ase::sim_register ck2353_$tag $exe
  ase::sim_select ck2353_$tag
}
# does the executable of `tag` state its features? (the deck's end test is for
# one that states none)
proc states_features {tag exe} {
  use_sim $tag $exe
  set f [s_ans ase::preset_answer_for [ase::sim_choice_set [bench_state [file join $::scratch deck]] entry ck2353_$tag] 1]
  return [expr {![catch {dict get $f known} k] && $k eq {1}}]
}
# the deck ASE-L writes for the bench on the simulator `tag`
proc deck_of {tag rows {more {}} {nl {}}} {
  set rd [file join $::scratch deck] ; file mkdir $rd
  if {$nl eq {}} { set nl [bench_netlist 0] }
  set st [ase::sim_choice_set [bench_state $rd $rows $more] entry ck2353_$tag]
  return [s_ans ::ase::backend::ngspice::render_deck $st $nl]
}
# the lines of a deck between two of its lines, trimmed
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
# {the loops of pieces of a deck} {its end tests}
proc loops_tests {deck} { return [list [regexp -all {while ckdone = 0} $deck] [regexp -all {if time\[} $deck]] }

# ============================================================================
# SECTION D -- THE LINES OF THE DECK
# ============================================================================
# The end test is for a simulator that does not state its features: the deck
# rows are rendered for the stock ngspice.
if {![usable $STOCK]} {
  say "skip: D1..D17 D20..D26 -- the deck rows need a simulator that states no features (no stock ngspice at $STOCK)"
} elseif {[states_features stock $STOCK]} {
  say "skip: D1..D17 D20..D26 -- the ngspice at $STOCK states its features: it is no stock one, and its decks carry no end test"
} else {
if {[catch {
use_sim stock $STOCK
set dk [deck_of stock [list $TRAN]]
set guard0 [lindex [s_ans ::ase::backend::ngspice::sim_status_guard] 0]
set tail [between $dk {delete all} $guard0]
# the loop's own two lines for a checkpoint, and the same two in the end test
set wr [lsearch -all -inline -regexp [split $dk "\n"] {^\s*write \S*ckpt\S*$}]
set mv [lsearch -all -inline -regexp [split $dk "\n"] {^\s*shell mv -f }]
check {D1 behind the loop of pieces and its `delete all`, above the guard: where the option `autostop` is off, the deck compares the last time the transient reached with the time it was asked to run to; where it fell short it writes the plot as it stands to the checkpoint file by the loop's own two lines, says the time reached and the time asked, and ends the run as the guard does} \
  [list [llength $tail] [lindex $tail 0] [string match {if time\[length(time) - 1\] < *} [lindex $tail 1]] [lrange $tail 2 3] \
        [list [llength $wr] [llength [lsort -unique [lmap l $wr {string trim $l}]]] [expr {[lindex $tail 4] eq [string trim [lindex $wr 0]]}]] \
        [list [llength $mv] [llength [lsort -unique [lmap l $mv {string trim $l}]]] [expr {[lindex $tail 5] eq [string trim [lindex $mv 0]]}]] \
        [lrange $tail 6 end]] \
  [list 13 {if $?autostop = 0} 1 {{unset appendwrite} remzerovec} {2 1 1} {2 1 1} \
        [list {set appendwrite} {let ckend = time[length(time) - 1]} {echo ASE-TRAN-SHORT $&ckend 0.0002} {echo RUN-FAILED} {quit 1} end end]]
set lim {} ; regexp {< (\S+)$} [lindex $tail 1] -> lim
check {D2 the time it compares with is a plain number: the end of the row (200u) less one and a half of its step (1n)} \
  [list [string is double -strict $lim] [expr {[string is double -strict $lim] && abs($lim - (200e-6 - 1.5e-9)) < 1e-15}]] {1 1}
set small [deck_of stock [list {type tran enabled 1 step 1n stop 50u}]]
check {D3 a transient below the floor of points is not run in pieces and carries no such test} \
  [list [loops_tests $small] [regexp -all {echo RUN-FAILED} $small]] {{0 0} 1}
set two [deck_of stock [list $TRAN {type tran enabled 1 step 1n stop 400u}]]
check {D4 two long transients in one run: each has its own test, with its own end} \
  [lmap l [split $two "\n"] { if {![regexp {^if time\[length\(time\) - 1\] < (\S+)$} [string trim $l] -> x]} { continue } ; expr {$x > 199.99e-6 && $x < 200e-6 ? {first} : ($x > 399.99e-6 && $x < 400e-6 ? {second} : {other})} }] \
  {first second}
set op [deck_of stock [list {type op enabled 1} $TRAN]]
check {D5 the operating point of the same run carries the guard alone} \
  [list [regexp -all {if time\[} $op] [regexp -all {echo RUN-FAILED} $op]] {1 3}
# the time compared with, of the one end test of a deck
proc limit_of {deck} {
  set out {}
  foreach l [split $deck "\n"] { if {[regexp {^if time\[length\(time\) - 1\] < (\S+)$} [string trim $l] -> x]} { lappend out $x } }
  return $out
}
proc near {x v} { return [expr {[string is double -strict $x] && abs($x - $v) < 1e-15}] }
check {D9 a row whose points come from its maximum step (step 150u, maximum step 1n, stop 200u): the margin is one and a half of the maximum step} \
  [lmap x [limit_of [deck_of stock [list {type tran enabled 1 step 150u stop 200u tmax 1n}]]] { near $x [expr {200e-6 - 1.5e-9}] }] {1}
check {D10 a row that starts late has its test at its own end} \
  [lmap x [limit_of [deck_of stock [list {type tran enabled 1 step 1n stop 300u tstart 100u}]]] { near $x [expr {300e-6 - 1.5e-9}] }] {1}
check {D11 `tran 10u 110u` with a maximum step of 1n: the margin is of the smaller of the two, not of the print step} \
  [lmap x [limit_of [deck_of stock [list {type tran enabled 1 step 10u stop 110u tmax 1n}]]] { near $x [expr {110e-6 - 1.5e-9}] }] {1}
check {D12 and a maximum step larger than the print step leaves the margin with the print step} \
  [lmap x [limit_of [deck_of stock [list {type tran enabled 1 step 1n stop 2m tmax 10n}]]] { near $x [expr {2e-3 - 1.5e-9}] }] {1}

# a bench that can end its transient by its own word: the loop, no end test
check {D13 a `stop` line among the row's own lines, among the pre-commands or in a block of commands of the netlist: the transient is run in pieces and the deck carries no end test} \
  [list [loops_tests [deck_of stock [list {type tran enabled 1 step 1n stop 200u x {{stop when v(a) gt 0.8}}}]]] \
        [loops_tests [deck_of stock [list $TRAN] {pre_commands {{cmd {stop when time gt 60u}}}}]] \
        [loops_tests [deck_of stock [list $TRAN] {pre_commands {{  Stop when time gt 60u}}}]] \
        [loops_tests [deck_of stock [list $TRAN] {} [bench_netlist 0 ".control\nstop when time gt 60u\n.endc\n"]]]] \
  {{1 0} {1 0} {1 0} {1 0}}
check {D14 a line that only holds the word further on is no such line: the end test stays} \
  [list [loops_tests [deck_of stock [list $TRAN] {pre_commands {{cmd {echo stop when ready}}}}]] \
        [loops_tests [deck_of stock [list $TRAN] {pre_commands {{cmd {stopwatch}}}}]]] {{1 1} {1 1}}
check {D15 the option `autostop` as a row of the bench's options, on a line of the netlist, or set by a pre-command: the transient is run in pieces and the deck carries no end test} \
  [list [loops_tests [deck_of stock [list $TRAN] {options {{name autostop value 1}}}]] \
        [loops_tests [deck_of stock [list $TRAN] {} [bench_netlist 0 ".OPTIONS reltol=1e-4 AutoStop\n$MEAS"]]] \
        [loops_tests [deck_of stock [list $TRAN] {pre_commands {{cmd {set autostop}}}}]] \
        [loops_tests [deck_of stock [list $TRAN] {pre_commands {{cmd {option autostop}}}}]]] \
  {{1 0} {1 0} {1 0} {1 0}}
check {D16 a longer word that begins like it is not the option: the end test stays} \
  [list [loops_tests [deck_of stock [list $TRAN] {pre_commands {{cmd {echo autostopped}}}}]] \
        [loops_tests [deck_of stock [list $TRAN] {} [bench_netlist 0 "Rautostop_load a 0 1meg\n"]]]] {{1 1} {1 1}}
set plan {n 4 step 40000 points 200000 vector time}
check {D17 asked for a row whose stop time is no number, the writer of the test gives no line and raises nothing (no such row is run in pieces)} \
  [s_ans ::ase::backend::ngspice::ckpt_end_test {type tran enabled 1 step 1n stop tstop} $plan \
     [ase::sim_choice_set [bench_state [file join $scratch deck]] entry ck2353_stock] [bench_netlist 0] {} {}] {}

# the files the netlist includes and the bench's own include files are read
# too, as far as the product's walk of included files reads them
set drd [file join $scratch deck] ; file mkdir $drd
spit [file join $drd blk.inc] "* commands of the bench\n.control\nstop when v(a) gt 0.8\n.endc\n"
spit [file join $drd opt.inc] "* options of the bench\n.options reltol=1e-4 autostop\n"
spit [file join $drd l3.inc] ".include blk.inc\n"
spit [file join $drd l2.inc] ".include l3.inc\n"
spit [file join $drd l1.inc] ".include l2.inc\n"
spit [file join $drd dev.inc] "* autostopped is no option\nstop a 0 in 0 swm\n.model swm sw\n"
spit [file join $drd seed.inc] ".option seed=9\n"
spit [file join $drd seedctl.inc] ".control\nsetseed 5\n.endc\n"
check {D20 a `stop` line in a block of commands of a file the netlist includes, the option `autostop` in such a file, either in a file of the bench's own include list, and a file one or two includes further down: the transient is run in pieces and the deck carries no end test} \
  [list [loops_tests [deck_of stock [list $TRAN] {} [bench_netlist 0 ".include blk.inc\n"]]] \
        [loops_tests [deck_of stock [list $TRAN] {} [bench_netlist 0 ".include opt.inc\n"]]] \
        [loops_tests [deck_of stock [list $TRAN] [list includes [list [list file [file join $drd blk.inc]]]]]] \
        [loops_tests [deck_of stock [list $TRAN] [list includes [list [file join $drd opt.inc]]]]] \
        [loops_tests [deck_of stock [list $TRAN] {} [bench_netlist 0 ".include \"l3.inc\"\n"]]] \
        [loops_tests [deck_of stock [list $TRAN] {} [bench_netlist 0 ".inc l2.inc\n"]]]] \
  {{1 0} {1 0} {1 0} {1 0} {1 0} {1 0}}
check {D21 a file the walk does not read (one include deeper than it goes; one that is not there) and a file with a device of that name and a longer word: the end test stays} \
  [list [loops_tests [deck_of stock [list $TRAN] {} [bench_netlist 0 ".include l1.inc\n"]]] \
        [loops_tests [deck_of stock [list $TRAN] {} [bench_netlist 0 ".include nosuch.inc\n"]]] \
        [loops_tests [deck_of stock [list $TRAN] {} [bench_netlist 0 ".include dev.inc\n"]]]] \
  {{1 1} {1 1} {1 1}}
check {D22 the judge of one line: `stop` first in a line of a block of commands, the word `autostop` anywhere; not a device line that begins with `stop`, not the deck's own question about the option} \
  [lmap {k l} {control {  Stop when v(a) gt 0.8} card {stop a 0 in 0 swm} control {echo stop} card {.options AUTOSTOP} control {set autostop} card {if $?autostop = 0} card {Rautostop_load a 0 1}} {
     s_ans ::ase::backend::ngspice::ckpt_own_end_line $k $l }] \
  {1 0 0 1 1 0 0}
# the option `interp` in the bench is said on the deck's line of a transient
# that fell short: a third word
proc short_line {deck} {
  foreach l [split $deck "\n"] { if {[string match {echo ASE-TRAN-SHORT *} [string trim $l]]} { return [string trim $l] } }
  return {}
}
spit [file join $drd iopt.inc] "* options of the bench\n.options reltol=1e-4\n+ interp\n"
set W2 {echo ASE-TRAN-SHORT $&ckend 0.0002}
set W3 {echo ASE-TRAN-SHORT $&ckend 0.0002 interp}
check {D24 the option `interp` as a row of the bench's options, on a card of the netlist, set by a pre-command (`option interp`, `set interp`) or on a card of an included file: the deck's line of a transient that fell short carries the word} \
  [list [short_line [deck_of stock [list $TRAN] {options {{name interp value 1}}}]] \
        [short_line [deck_of stock [list $TRAN] {} [bench_netlist 0 ".OPTIONS reltol=1e-4 InterP\n"]]] \
        [short_line [deck_of stock [list $TRAN] {pre_commands {{cmd {option interp}}}}]] \
        [short_line [deck_of stock [list $TRAN] {pre_commands {{cmd {set interp}}}}]] \
        [short_line [deck_of stock [list $TRAN] {} [bench_netlist 0 ".include iopt.inc\n"]]]] \
  [list $W3 $W3 $W3 $W3 $W3]
check {D25 no option, the option with a value (`interp=0`, `interp=1`: the simulator does not take either for the option), a node of that name, a comment, a longer word, a command that only says the word, a run folder of that name: the line carries two words} \
  [list [short_line [deck_of stock [list $TRAN]]] \
        [short_line [deck_of stock [list $TRAN] {} [bench_netlist 0 ".options interp=0\n"]]] \
        [short_line [deck_of stock [list $TRAN] {} [bench_netlist 0 ".options interp=1\n"]]] \
        [short_line [deck_of stock [list $TRAN] {} [bench_netlist 0 "R9 interp 0 1k\n* .options interp\nRinterp_load a 0 1meg\n"]]] \
        [short_line [deck_of stock [list $TRAN] {pre_commands {{cmd {echo interp}} {cmd {set interpolate}}}}]] \
        [short_line [s_ans ::ase::backend::ngspice::render_deck [ase::sim_choice_set [bench_state [file join $scratch interp]] entry ck2353_stock] [bench_netlist 0]]]] \
  [list $W2 $W2 $W2 $W2 $W2 $W2]
check {D26 the judge of one line for that option: an option card or a command `option` or `set` with the bare word; not the word with a value, not another line} \
  [lmap l {{.options interp} {.OPTION Interp reltol=1e-4} {  option interp} {set interp} {.options interp=0} {.options interp = 1} {set interp=1} {.options nointerp} {* .options interp} {R9 interp 0 1k} {write /a/interp/b.raw} {echo interp}} {
     s_ans ::ase::backend::ngspice::ckpt_interp_line card $l }] \
  {1 1 1 1 0 0 0 0 0 0 0 0}
check {D23 the seed card of a netlist is found as before by the same walk (no judge given): in the netlist, in an included file, not in a block of commands of an included file} \
  [list [dict get [s_ans ase::run_seed_scan ngspice "* t\n.options seed=7\n.end\n" [list $drd]] card] \
        [dict get [s_ans ase::run_seed_scan ngspice "* t\n.include seed.inc\n.end\n" [list $drd]] card] \
        [dict get [s_ans ase::run_seed_scan ngspice "* t\n.include seedctl.inc\n.include blk.inc\n.end\n" [list $drd]] card]] \
  [list {.options seed=7} {.option seed=9} {}]

# the reason quoted for a failed run: the simulator's line for a checkpoint is
# passed over, the line behind it is the reason
set gave {doAnalyses: TRAN:  Timestep too small; time = 0.000100001, timestep = 1.25e-22: cause unrecorded.}
set lg "Doing analysis at TEMP = 27.000000 and TNOM = 27.000000\n\ndoAnalyses: pause requested\ntran simulation interrupted\nASE-CKPT-DONE 40000\ndoAnalyses: pause requested\ntran simulation interrupted\nASE-CKPT-DONE 80000\n$gave\n\ntran simulation(s) aborted\nRUN-FAILED\n"
check {D6 the reason read from the output of a failed run in pieces is the line that says why the piece was given up, not the line the simulator prints at each checkpoint} \
  [s_ans ::ase::backend::ngspice::run_error_line $lg 1] $gave
check {D7 an output that holds the checkpoint's line and no error has no reason to quote} \
  [s_ans ::ase::backend::ngspice::run_error_line "doAnalyses: pause requested\ntran simulation interrupted\nRUN-FAILED\n" 1] {}
check {D8 and a line of that kind behind the checkpoint's line is the reason, whatever it says} \
  [s_ans ::ase::backend::ngspice::run_error_line "doAnalyses: pause requested\ndoAnalyses: iteration limit reached\n" 1] {doAnalyses: iteration limit reached}
} derr]} { check {D0 section D ran to the end} "RAISED:$derr" {} }
}
# an executable that states its features is its own judge: no end test
if {![usable $LINK] || [file normalize $LINK] eq [file normalize $STOCK]} {
  say "skip: D18 D19 -- no second ngspice at $LINK"
} elseif {![states_features link $LINK]} {
  say "skip: D18 D19 -- the ngspice at $LINK does not state its features: its decks carry the end test (rows D1 to D17 are its rows)"
} else {
  use_sim link $LINK
  check {D18 for an executable that states its features the transient is run in pieces and the deck carries no end test: its own guard is the judge} \
    [loops_tests [deck_of link [list $TRAN]]] {1 0}
  check {D19 and two long transients of such a deck carry none either} \
    [loops_tests [deck_of link [list $TRAN {type tran enabled 1 step 1n stop 400u}]]] {2 0}
}

# ============================================================================
# SECTION R -- THE FAILING BENCH AND ITS TWIN, RUN BY ASE-L
# ============================================================================
set ::said {}
rename ::ase::echo ::ase::echo_2353
proc ::ase::echo {args} { lappend ::said [lindex $args 0] ; return [uplevel 1 [linsert $args 0 ::ase::echo_2353]] }
# T2353_RUNROOT=<a folder>: the run folders are made there and stay after the
# suite (the decks, the logs and the results files of each run, to look at)
set RUNROOT $scratch
if {[info exists ::env(T2353_RUNROOT)] && [file isdirectory $::env(T2353_RUNROOT)]} { set RUNROOT $::env(T2353_RUNROOT) }
# `init`: further lines of the start-up file of the run folder; `files`:
# further files of the folder, as {name text ...}
proc rundir_for {tag name nl {init {}} {files {}}} {
  set rd [file join $::RUNROOT run_${tag}_$name] ; file mkdir $rd
  spit [file join $rd ckb.spice] $nl
  ## the simulator of this run keeps to two threads
  spit [file join $rd .spiceinit] "set num_threads=2\n$init"
  foreach {fn text} $files { spit [file join $rd $fn] $text }
  return $rd
}
# what a run left: {exit status} {RUN-FAILED lines in the log} {the marker of a
# finished run} {checkpoints done} {the verdict of ase::run_completed}
# {plots of the results file} {plots of the checkpoint file}
proc left_by {st} {
  set log [slurp [::ase::backend::ngspice::log_file $st]]
  set ex NOFOOTER ; regexp {=== exit (-?[0-9]+) after} $log -> ex
  set raw [::ase::backend::ngspice::raw_file $st]
  set rp {} ; if {[file isfile $raw]} { set rp [s_ans ase::cap_raw_plots $raw] }
  set ck [s_ans ase::ckpt_path $st]
  set cp {} ; if {[file isfile $ck]} { set cp [s_ans ase::cap_raw_plots $ck] }
  return [list $ex [regexp -all -line {^RUN-FAILED$} $log] [regexp -all -line {^ASE-RUN-COMPLETE$} $log] \
            [regexp -all -line {^ASE-CKPT-DONE } $log] [s_ans ase::run_completed $::SIM $st $log] $rp $cp]
}
# the rows the simulator says a transient it gave up had computed, {} for none
proc rows_said {st} {
  set n {} ; regexp -line {^No\. of Data Rows : ([0-9]+)} [slurp [::ase::backend::ngspice::log_file $st]] -> n
  return $n
}
# the deck's own line of a transient that fell short: {time reached, time
# asked, the third word where the line carries one}
proc short_said {st} {
  set a {} ; set b {} ; set c {}
  regexp -line {^ASE-TRAN-SHORT (\S+) (\S+)(?: (\S+))?$} [slurp [::ase::backend::ngspice::log_file $st]] -> a b c
  return [list $a $b $c]
}
# the points of the one plot of a checkpoint file, {} for none
proc ckpt_points {got} { return [expr {[llength [lindex $got 6]] == 1 ? [lindex [lindex [lindex $got 6] 0] 1] : {}}] }
# one run of the bench by ASE-L's own Run of a netlist on disk: `name` its
# folder, `nl` its netlist, `rows` its analyses, `more` further keys of its
# state, `init` further lines of the folder's start-up file, `files` further
# files of the folder
proc run_case {tag exe name nl {rows {}} {more {}} {init {}} {files {}}} {
  set rd [rundir_for $tag $name $nl $init $files]
  use_sim $tag $exe
  set st [ase::sim_choice_set [bench_state $rd $rows $more] entry ck2353_$tag]
  set ::said {}
  set id [ase::run_existing $st]
  ase::wait $id
  for {set i 0} {$i < 200 && ![regexp {=== exit (-?[0-9]+) after} [slurp [::ase::backend::ngspice::log_file $st]]]} {incr i} { update ; after 50 }
  update
  return [list $st [left_by $st] $::said]
}
proc run_bench {tag exe low} { return [run_case $tag $exe $low [bench_netlist $low]] }
proc reason_of {said} {
  foreach s $said { if {[string match {ase: the simulator's first error line: *} $s]} { return [string range $s 39 end] } }
  return {}
}
proc salvage_of {said} {
  set out {}
  foreach s $said { if {[string match {ase: salvage -- *} $s]} { lappend out [string range $s 16 end] } }
  return $out
}
# the points of the one plot of a results file, {} for none or more than one
proc points_of {plots} { return [expr {[llength $plots] == 1 ? [lindex [lindex $plots 0] 1] : {}}] }

if {[catch {
foreach {tag exe} $SIMS {
  lassign [run_bench $tag $exe 0] st got said
  set FAILED($tag) [list $st $got $said]
  say "note: R-$tag the failing bench on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker of a finished run [lindex $got 2], checkpoints [lindex $got 3], verdict [lindex $got 4], results file {[lindex $got 5]}, checkpoint file {[lindex $got 6]}"
  foreach s $said { say "note: R-$tag said: [string range $s 0 300]" }
  check "R-$tag-1 the failing bench on the $tag ngspice ($exe): the run ends with status 1 and `RUN-FAILED`, without the marker of a finished run, and no transient is written into the results file" \
    [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [lindex $got 5]] {1 1 0 aborted {}}
  check "R-$tag-2 it had passed a checkpoint before it failed, and the checkpoint file keeps that part of the transient" \
    [list [expr {[lindex $got 3] >= 1}] [expr {[llength [lindex $got 6]] == 1 && [lindex [lindex [lindex $got 6] 0] 1] >= 40000}]] {1 1}
  check "R-$tag-3 the reason said for the failed run is the simulator's own line about the time step, not the pause of a checkpoint" \
    [list [string match {*Timestep too small*} [reason_of $said]] [string match {*pause requested*} [reason_of $said]] \
          [llength [lsearch -all -glob $said {ase: the simulator's first error line: *}]]] {1 0 1}
  # every point the transient computed is kept where the deck's own test ends
  # the run (it writes the plot first); a simulator that states its features
  # ends the run by its guard, with the last checkpoint in the file
  if {[states_features $tag $exe]} {
    say "skip: R-$tag-7 -- the ngspice at $exe states its features: its deck carries no end test, the guard ends the run and the checkpoint file holds the last checkpoint ([ckpt_points $got] points)"
  } else {
    check "R-$tag-7 the checkpoint file of the failing bench holds every row the simulator computed, not the last checkpoint's, and the deck said where the transient ended and what it was asked for" \
      [list [expr {[rows_said $st] ne {} && [rows_said $st] > 80000}] [expr {[ckpt_points $got] eq [rows_said $st]}] \
            [expr {[string is double -strict [lindex [short_said $st] 0]] && [lindex [short_said $st] 0] > 99e-6 && [lindex [short_said $st] 0] < 101e-6}] \
            [lindex [short_said $st] 1]] \
      {1 1 1 0.0002}
  }
  lassign [run_bench $tag $exe 2] st2 got2 said2
  say "note: R-$tag the good twin on $exe left: exit [lindex $got2 0], RUN-FAILED [lindex $got2 1], the marker [lindex $got2 2], checkpoints [lindex $got2 3], verdict [lindex $got2 4], results file {[lindex $got2 5]}, checkpoint file {[lindex $got2 6]}"
  check "R-$tag-4 the good twin (the source does not fall) on the $tag ngspice: status 0, the marker of a finished run, the whole transient in the results file, no checkpoint file left, no reason said" \
    [list [lindex $got2 0] [lindex $got2 1] [lindex $got2 2] [lindex $got2 4] \
          [expr {[llength [lindex $got2 5]] == 1 && [lindex [lindex [lindex $got2 5] 0] 1] >= 200000}] [lindex $got2 6] [reason_of $said2]] \
    {0 0 1 complete 1 {} {}}
  # a fault in the last tenth of a run whose points come from its maximum step
  lassign [run_case $tag $exe late [bench_netlist 0] [list {type tran enabled 1 step 10u stop 110u tmax 1n}]] st3 got3 said3
  say "note: R-$tag `tran 10u 110u` with a maximum step of 1n, the fault at 100u, on $exe left: exit [lindex $got3 0], RUN-FAILED [lindex $got3 1], the marker [lindex $got3 2], verdict [lindex $got3 4], results file {[lindex $got3 5]}"
  check "R-$tag-5 a transient whose points come from its maximum step (`tran 10u 110u`, maximum step 1n) and that is given up one print step before its end is a failed run too" \
    [list [lindex $got3 0] [lindex $got3 1] [lindex $got3 2] [lindex $got3 4] [lindex $got3 5] [string match {*Timestep too small*} [reason_of $said3]]] \
    {1 1 0 aborted {} 1}
  # a finished run whose rows are put on the print step, with a stop time that
  # is no multiple of the step: it ends on its stop time and is a finished run
  lassign [run_case $tag $exe interp [bench_netlist 2] [list {type tran enabled 1 step 0.7n stop 100u}] {options {{name interp value 1}}}] st5 got5 said5
  say "note: R-$tag the twin under `.options interp`, `tran 0.7n 100u`, on $exe left: exit [lindex $got5 0], RUN-FAILED [lindex $got5 1], the marker [lindex $got5 2], verdict [lindex $got5 4], points {[points_of [lindex $got5 5]]}"
  check "R-$tag-6 the twin with its rows on the print step (`.options interp`) and a stop time that is no multiple of the step is a finished run" \
    [list [lindex $got5 0] [lindex $got5 1] [lindex $got5 2] [lindex $got5 4] [expr {[points_of [lindex $got5 5]] >= 100000}]] {0 0 1 complete 1}
  # a good transient under the option `interp` whose own steps are finer than
  # the print step at a checkpoint (a pulse with 10 ps edges every 1 us): on an
  # ngspice whose deck carries the test, the loop of pieces takes its first
  # checkpoint for the end. The run reads failed, keeps every row, and the
  # line about it names the option and its cure, not the cure for a bench's
  # own `stop`. On a build that states its features the run is whole.
  lassign [run_case $tag $exe pulse [bench_netlist 2 "V3 p 0 pulse(0 1 0 10p 10p 0.49u 1u)\nR3 p 0 1k\n"] \
             [list {type tran enabled 1 step 1n stop 250u}] {options {{name interp value 1}}}] st8 got8 said8
  set done8 {} ; foreach {- done8} [regexp -all -inline -line {^ASE-CKPT-DONE ([0-9]+)} [slurp [::ase::backend::ngspice::log_file $st8]]] {}
  say "note: R-$tag a pulse under `.options interp`, `tran 1n 250u`, on $exe left: exit [lindex $got8 0], RUN-FAILED [lindex $got8 1], the marker [lindex $got8 2], verdict [lindex $got8 4], results file points {[points_of [lindex $got8 5]]}, checkpoint file points {[ckpt_points $got8]}, last checkpoint {$done8}, the deck's line {[short_said $st8]}, salvage {[salvage_of $said8]}"
  if {[states_features $tag $exe]} {
    check "R-$tag-8 a pulse under the option `interp` on the $tag ngspice, whose deck carries no end test: a finished run with the whole transient" \
      [list [lindex $got8 0] [lindex $got8 1] [lindex $got8 2] [lindex $got8 4] [expr {[points_of [lindex $got8 5]] >= 250000}] [salvage_of $said8] [reason_of $said8]] \
      {0 0 1 complete 1 {} {}}
  } else {
    lassign [short_said $st8] r8 a8 w8
    check "R-$tag-8 a pulse under the option `interp` on the $tag ngspice, whose loop of pieces ends at a checkpoint: the run reads failed, the checkpoint file holds every row the plot had (the checkpoint's count), and the deck's line says where it ended, what it was asked for and the option" \
      [list [lindex $got8 0] [lindex $got8 1] [lindex $got8 2] [lindex $got8 4] [lindex $got8 5] \
            [expr {$done8 ne {} && [ckpt_points $got8] eq $done8}] \
            [expr {[string is double -strict $r8] && $r8 > 1e-6 && $r8 < 240e-6}] $a8 $w8] \
      {1 1 0 aborted {} 1 1 0.00025 interp}
    check "R-$tag-9 the line about it says where the transient ended, that the simulator gave no reason, where every point is kept, and that the bench sets the option `interp` and what to do; it does not name the cure for a bench's own `stop`, and no reason line is quoted" \
      [list [salvage_of $said8] [reason_of $said8]] \
      [list [list "this run failed: its transient ended at [s_ans ase::ckpt_time_text $r8] of the 250 us it was asked to run to, and the simulator gave no reason. Every point computed is kept: the 'Transient Analysis' plot at [ckpt_points $got8] points, in ckb_ase.raw.ckpt. The bench sets the option 'interp', with which this ngspice can end a transient that is run in pieces at a checkpoint: take the option out and run again."] {}]
  }
}
} rerr]} { check {R0 section R ran to the end} "RAISED:$rerr" {} }

# ============================================================================
# SECTION F -- A BENCH THAT ENDS ITS TRANSIENT ITSELF IS A FINISHED RUN
# ============================================================================
# The transient of each of these ends long before its stop time, by the
# bench's own word. Each is a finished run: status 0, the marker, the plot in
# the results file with the points the bench asked for, nothing said of a
# failure. `lo` and `hi` bound the points of the plot.
if {[catch {
set STOPV {type tran enabled 1 step 1n stop 200u x {{stop when v(a) gt 0.8}}}
foreach {tag exe} $SIMS {
  set STOPBLK "* commands of the bench\n.control\nstop when v(a) gt 0.8\n.endc\n"
  foreach {id what nl rows more init files lo hi} [list \
      1 {the option `autostop` as a row of the bench's options, with a measure card that is fulfilled early} \
        [bench_netlist 2 $MEAS] {} {options {{name autostop value 1}}} {} {} 500 20000 \
      2 {`.options autostop` on a line of the netlist, with the measure card} \
        [bench_netlist 2 ".options autostop\n$MEAS"] {} {} {} {} 500 20000 \
      3 {a pre-command `option autostop`, with the measure card} \
        [bench_netlist 2 $MEAS] {} {pre_commands {{cmd {option autostop}}}} {} {} 500 20000 \
      4 {`set autostop` in the start-up file of the run folder, which ASE-L does not read, with the measure card} \
        [bench_netlist 2 $MEAS] {} {} "set autostop\n" {} 500 20000 \
      5 {`.options autostop` with no measure card at all (the simulator says the option is ignored and ends the transient at once)} \
        [bench_netlist 2 ".options autostop\n"] {} {} {} {} 1 200100 \
      6 {a `stop when v(a) gt 0.8` among the row's own lines} \
        [bench_netlist 2] [list $STOPV] {} {} {} 500 20000 \
      7 {a pre-command `stop when time gt 60u`} \
        [bench_netlist 2] {} {pre_commands {{cmd {stop when time gt 60u}}}} {} {} 60000 60100 \
      8 {a `stop when time gt 60u` in a block of commands of the netlist} \
        [bench_netlist 2 ".control\nstop when time gt 60u\n.endc\n"] {} {} {} {} 60000 60100 \
      9 {a file the netlist includes that holds a block of commands with `stop when v(a) gt 0.8`} \
        [bench_netlist 2 ".include stopblk.inc\n"] {} {} {} [list stopblk.inc $STOPBLK] 500 20000 \
      10 {a file the netlist includes with `.options autostop`, and no measure card anywhere} \
        [bench_netlist 2 ".include opts.inc\n"] {} {} {} [list opts.inc "* options of the bench\n.options autostop\n"] 1 200100 \
      11 {a file of the bench's own include list that holds the block of commands with the `stop`} \
        [bench_netlist 2] {} [list includes [list [list file [file join $RUNROOT run_${tag}_f11 own.inc]]]] {} [list own.inc $STOPBLK] 500 20000 \
      12 {the block of commands with the `stop` two includes down from the netlist} \
        [bench_netlist 2 ".include a.inc\n"] {} {} {} [list a.inc ".include b.inc\n" b.inc $STOPBLK] 500 20000] {
    lassign [run_case $tag $exe f$id $nl $rows $more $init $files] st got said
    set n [points_of [lindex $got 5]]
    set FPTS($tag,$id) $n
    say "note: F-$tag-$id on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker [lindex $got 2], checkpoints [lindex $got 3], verdict [lindex $got 4], points {$n}, said of a failure {[lsearch -all -inline -glob $said {*fail*}]}, salvage {[salvage_of $said]}"
    check "F-$tag-$id $what, on the $tag ngspice: a finished run with the plot the bench asked for" \
      [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] \
            [expr {[string is integer -strict $n] && $n >= $lo && $n <= $hi}] [reason_of $said] [salvage_of $said]] \
      {0 0 1 complete 1 {} {}}
  }
}
} ferr]} { check {F0 section F ran to the end} "RAISED:$ferr" {} }

# ============================================================================
# SECTION K -- WHERE THE TEST ENDS A RUN IT KEEPS EVERY POINT AND SAYS THE CURE
# ============================================================================
# A `stop` behind an alias is a word no reading of the bench sees. On a
# simulator whose deck carries the end test such a run reads failed; it must
# lose nothing and say what to do. On one that states its features the deck
# has no test and the run is the finished run it always was.
set CURE " If the bench ends its transient itself by a line ASE-L does not read, write that line (a 'stop', or the option 'autostop') into the bench's pre-commands or its netlist: the run is then not judged by its end time."
if {[catch {
foreach {tag exe} $SIMS {
  lassign [run_case $tag $exe alias [bench_netlist 2] {} {pre_commands {{cmd {alias halt stop}} {cmd {halt when v(a) gt 0.8}}}}] st got said
  set KEPT($tag) [list $st $got $said]
  say "note: K-$tag a `stop` behind an alias on $exe left: exit [lindex $got 0], RUN-FAILED [lindex $got 1], the marker [lindex $got 2], verdict [lindex $got 4], results file {[lindex $got 5]}, checkpoint file {[lindex $got 6]}, the deck's line {[short_said $st]}"
  foreach l $said { say "note: K-$tag said: [string range $l 0 460]" }
  if {[states_features $tag $exe]} {
    check "K-$tag-1 a `stop` behind an alias on the $tag ngspice, whose deck carries no end test: the finished run it always was, with the points of the same line written as a `stop`" \
      [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [expr {[points_of [lindex $got 5]] eq $FPTS($tag,6)}] [salvage_of $said] [reason_of $said]] \
      {0 0 1 complete 1 {} {}}
  } else {
    check "K-$tag-1 a `stop` behind an alias on the $tag ngspice, which no reading of the bench sees: the run reads failed, and the checkpoint file holds every point the transient computed (as many as the same line written as a `stop` leaves in the results file)" \
      [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [lindex $got 5] [expr {[ckpt_points $got] ne {} && [ckpt_points $got] eq $FPTS($tag,6)}]] \
      {1 1 0 aborted {} 1}
    lassign [short_said $st] kr ka
    check "K-$tag-2 the line about it says where the transient ended and what it was asked for, that the simulator gave no reason, where every point is kept, and the cure; no reason line is quoted" \
      [list [salvage_of $said] [reason_of $said]] \
      [list [list "this run failed: its transient ended at [s_ans ase::ckpt_time_text $kr] of the 200 us it was asked to run to, and the simulator gave no reason. Every point computed is kept: the 'Transient Analysis' plot at [ckpt_points $got] points, in ckb_ase.raw.ckpt.$CURE"] {}]
    check "K-$tag-3 and the time it names is the time the `stop` fired (v(a) above 0.8: between 2 us and 4 us)" \
      [list [expr {[string is double -strict $kr] && $kr > 2e-6 && $kr < 4e-6}] $ka] {1 0.0002}
  }
}
} kerr]} { check {K0 section K ran to the end} "RAISED:$kerr" {} }
check {K4 a time as the sentence says it: six figures at most and the unit; a text that is no number as it stands} \
  [lmap v {0.000100001 2.71028E-06 0.0002 1 0.0025 5e-10 3e-13 0 2e-16 abc} { s_ans ase::ckpt_time_text $v }] \
  [list {100.001 us} {2.71028 us} {200 us} {1 s} {2.5 ms} {500 ps} {300 fs} {0 s} {0.2 fs} abc]

# ============================================================================
# SECTION S -- WHAT IS SAID OF WHAT A FAILED RUN KEPT; A STOPPED RUN'S WORDS
# ============================================================================
if {[catch {
# `n`: the points of the checkpoint file
proc stopped_kept {n} {
  return "this run was stopped: the analyses that finished are in the\
 results file, and the 'Transient Analysis' plot the simulator was still filling was kept at\
 $n points of an estimated 200000, in ckb_ase.raw.ckpt."
}
set STOPPED_NONE "this run was stopped before its first checkpoint, so the\
 analysis that was running kept nothing. The analyses that had already finished\
 are in the results file."
foreach {tag exe} $SIMS {
  lassign $FAILED($tag) st got said
  # where the deck's own test ended the run (a simulator that states no
  # features) the line says where the transient ended; where the simulator's
  # guard ended it, what the last checkpoint held
  set bytest [expr {![states_features $tag $exe]}]
  if {$bytest} {
    set want "this run failed: its transient ended at [s_ans ase::ckpt_time_text [lindex [short_said $st] 0]] of the 200 us it was asked to run to. Every point computed is kept: the 'Transient Analysis' plot at [ckpt_points $got] points, in ckb_ase.raw.ckpt."
  } else {
    set want "this run failed: the 'Transient Analysis' plot the simulator was filling was kept at 80000 points of an estimated 200000, in ckb_ase.raw.ckpt."
  }
  check "S-$tag-1 after the failing bench on the $tag ngspice the line about what was kept says that the run failed, how much of the transient was kept and where, and names no results file (none was written); the simulator's reason is quoted beside it, and no cure is named" \
    [list [salvage_of $said] [string match {*Timestep too small*} [reason_of $said]] [string match {*If the bench ends*} [join $said]]] \
    [list [list $want] 1 0]
  # the same folder as a run that was STOPPED there left it: the log without the
  # deck's lines of a failed run
  set log [slurp [::ase::backend::ngspice::log_file $st]]
  regsub -all -line {^(RUN-FAILED|ASE-TRAN-SHORT [^\n]*)\n} $log {} stoplog
  set ::said {}
  check "S-$tag-2 the words of a run that was stopped behind a checkpoint are what they were, to the letter" \
    [list [s_ans ase::ckpt_report $SIM $st $stoplog] [salvage_of $::said]] \
    [list [list [stopped_kept [ckpt_points $got]]] [list [stopped_kept [ckpt_points $got]]]]
  # an operating point in front of the failing transient: its plot is in the
  # results file when the transient fails
  lassign [run_case $tag $exe opfail [bench_netlist 0] [list {type op enabled 1} $TRAN]] st4 got4 said4
  say "note: S-$tag an operating point and the failing transient on $exe left: exit [lindex $got4 0], results file {[lindex $got4 5]}, salvage {[salvage_of $said4]}"
  if {$bytest} {
    set want4 "this run failed: its transient ended at [s_ans ase::ckpt_time_text [lindex [short_said $st4] 0]] of the 200 us it was asked to run to. Every point computed is kept: the 'Transient Analysis' plot at [ckpt_points $got4] points, in ckb_ase.raw.ckpt. The analyses that finished before it are in the results file."
  } else {
    set want4 "this run failed: the analyses that finished are in the results file, and the 'Transient Analysis' plot the simulator was filling was kept at 80000 points of an estimated 200000, in ckb_ase.raw.ckpt."
  }
  check "S-$tag-3 with an operating point in front, which is in the results file when the transient fails, the line names the results file" \
    [list [lindex $got4 0] [llength [lindex $got4 5]] [salvage_of $said4]] \
    [list 1 1 [list $want4]]
}
# a run in pieces that failed before its first checkpoint, and one that was
# stopped there: a folder with no checkpoint file and no results file
set rd0 [file join $RUNROOT run_none] ; file mkdir $rd0
set st0 [bench_state $rd0]
set ::said {}
check {S4 a run in pieces that failed before its first checkpoint: the line says that it failed and that nothing of the transient was kept, and names no results file} \
  [s_ans ase::ckpt_report $SIM $st0 "doAnalyses: TRAN:  Timestep too small\nRUN-FAILED\n"] \
  [list "this run failed before its first checkpoint, so the analysis that was running kept nothing."]
check {S5 a run that was stopped before its first checkpoint says what it said, to the letter} \
  [s_ans ase::ckpt_report $SIM $st0 "Doing analysis at TEMP = 27.000000\n"] [list $STOPPED_NONE]
# the two shapes of the line where the deck's own test ended the run, from an
# output alone (a folder with no checkpoint file): the simulator gave no
# reason, and it gave one
check {S6 the deck's test ended the run and the simulator gave no reason: the line says where the transient ended, that no reason was given, and the cure} \
  [s_ans ase::ckpt_report $SIM $st0 "Doing analysis at TEMP = 27.000000\nASE-TRAN-SHORT 2.71028E-06 0.0002\nRUN-FAILED\n"] \
  [list "this run failed: its transient ended at 2.71028 us of the 200 us it was asked to run to, and the simulator gave no reason.$CURE"]
check {S7 the deck's test ended the run and the simulator said why: the line says where the transient ended and names no cure (the reason is quoted beside it)} \
  [s_ans ase::ckpt_report $SIM $st0 "doAnalyses: pause requested\ndoAnalyses: TRAN:  Timestep too small; time = 0.000100001, timestep = 1.25e-21: trouble with node \"out\"\nASE-TRAN-SHORT 0.000100001 0.0002\nRUN-FAILED\n"] \
  [list "this run failed: its transient ended at 100.001 us of the 200 us it was asked to run to."]
set INTERP " The bench sets the option 'interp', with which this ngspice can end a transient that is run in pieces at a checkpoint: take the option out and run again."
check {S9 the deck's line with the word `interp` and no reason from the simulator: the third shape, with the cure for that option and not the one for a bench's own `stop`; with a reason: the reason's shape, no cure; with another third word: the shape of a line with two} \
  [list [s_ans ase::ckpt_report $SIM $st0 "Doing analysis at TEMP = 27.000000\nASE-TRAN-SHORT 4.9999E-05 0.00025 interp\nRUN-FAILED\n"] \
        [s_ans ase::ckpt_report $SIM $st0 "doAnalyses: TRAN:  Timestep too small; time = 0.000100001, timestep = 1.25e-21: trouble with node \"out\"\nASE-TRAN-SHORT 0.000100001 0.0002 interp\nRUN-FAILED\n"] \
        [s_ans ase::ckpt_report $SIM $st0 "Doing analysis at TEMP = 27.000000\nASE-TRAN-SHORT 2.71028E-06 0.0002 other\nRUN-FAILED\n"]] \
  [list [list "this run failed: its transient ended at 49.999 us of the 250 us it was asked to run to, and the simulator gave no reason.$INTERP"] \
        [list "this run failed: its transient ended at 100.001 us of the 200 us it was asked to run to."] \
        [list "this run failed: its transient ended at 2.71028 us of the 200 us it was asked to run to, and the simulator gave no reason.$CURE"]]
check {S8 a line of that name with one number, or the name inside a longer line, is no such line: the words of a failed run before its first checkpoint} \
  [list [s_ans ase::ckpt_report $SIM $st0 "ASE-TRAN-SHORT  0.0002\nRUN-FAILED\n"] \
        [s_ans ase::ckpt_report $SIM $st0 "echo ASE-TRAN-SHORT 1 2\nRUN-FAILED\n"]] \
  [list [list "this run failed before its first checkpoint, so the analysis that was running kept nothing."] \
        [list "this run failed before its first checkpoint, so the analysis that was running kept nothing."]]
} serr]} { check {S0 section S ran to the end} "RAISED:$serr" {} }

# ============================================================================
# SECTION W -- WHAT THE SESSION WINDOW SAYS (a display)
# ============================================================================
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  say "skip: W-stock W-link -- no display on this arm: no session window is made (what the run leaves is section R)"
} elseif {![llength $SIMS]} {
  say "skip: W-stock W-link -- no ngspice on this machine to run the bench"
} else {
if {[catch {
set ::bgerrs {}
set oldbg [interp bgerror {}]
interp bgerror {} [list apply {{msg opts} { lappend ::bgerrs $msg }}]
set sch_text "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
file mkdir [file join $scratch aselib ckb schematic]
spit [file join $scratch aselib ckb schematic ckb.sch] $sch_text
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
# the bench in the window: its run folder (`name`, else `low`), the row of the
# transient, a measure, and the bench's pre-commands (`pre`, none else)
proc win_bench {tag low {name {}} {pre {}}} {
  if {$name eq {}} { set name $low }
  set rd [rundir_for w${tag} $name [bench_netlist $low]]
  set st [ase::session_state $::ukey]
  dict set st design {lib aselib cell ckb view schematic}
  dict set st rundir $rd
  dict set st analyses [list $::TRAN]
  dict set st outputs {{expr v(a) save 1 plot 0} {expr v(out) save 1 plot 0}}
  dict set st measurements {{name amax analysis tran kind max target v(a)}}
  dict set st pre_commands $pre
  set st [ase::sim_choice_set $st entry ck2353_$tag]
  ase::session_update $::ukey $st
  ase::ui::populate $::ukey
  update
  return $rd
}
# Simulation > Run (the netlist on disk), waited for with a bound; then what the
# window shows: the status word, its colour, the lines the Simulation Log holds
# that say how the run ended, what the Command window was told
proc win_run {} {
  set ::said {}
  $::top.mb.sim invoke {Run}
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < 60000} {
    update
    if {[ase::ui::run_busy $::ukey] eq {} && [$::top.status.stat cget -text] ne {Status: Running} \
        && [ase::session_getattr $::ukey run_id {}] eq {}} { break }
    after 50
  }
  update ; after 200 ; update
  set logt {} ; catch {set logt [$::top.logwin.t get 1.0 end]}
  return [list [$::top.status.stat cget -text] [$::top.status.stat cget -background] $logt $::said]
}
foreach {tag exe} $SIMS {
  use_sim $tag $exe
  set rd [win_bench $tag 0]
  lassign [win_run] stat bg logt said
  set st [ase::session_state $ukey]
  set got [left_by $st]
  say "note: W-$tag the failing bench in the window on $exe: `$stat` on $bg; left: exit [lindex $got 0], results file {[lindex $got 5]}, checkpoint file {[lindex $got 6]}"
  foreach s $said { say "note: W-$tag said: [string range $s 0 300]" }
  foreach l [split $logt "\n"] { if {[regexp {RUN-FAILED|ASE-RUN-COMPLETE|^===|Timestep|aborted|Measure|amax|ASE-L} $l]} { say "note: W-$tag log: [string range $l 0 200]" } }
  check "W-$tag-1 the failing bench run from the window on the $tag ngspice: `Status: Error`, the Command window is told that the simulation failed and the simulator's own line about the time step, and the Simulation Log holds `RUN-FAILED`" \
    [list $stat [llength [lsearch -all -glob $said {ase: simulation failed (exit 1); log: *}]] \
          [string match {*Timestep too small*} [reason_of $said]] [regexp -all -line {^RUN-FAILED$} $logt]] \
    [list {Status: Error} 1 1 1]
  check "W-$tag-2 and nothing of the failed transient is offered as a result: no plot of it in the results file, no value of the measure" \
    [list [lindex $got 5] [regexp -all {amax = } [join [s_ans ase::meas_report $SIM $st] "\n"]] \
          [llength [lsearch -all -glob $said {*amax = *}]]] {{} 0 0}
  # the Measurements form after the failed run: its Value cell
  set cell NOFORM
  catch {
    $top.mb.outputs invoke [ase::ui::lbl_measurements_menu]
    update
    set cell [lindex [$top.meas.rows item 0 -values] 4]
    ase::ui::meas_cancel $ukey
    update
  }
  set tabv [lindex [lindex [s_ans ase::ui::meas_tab_rows $ukey] 0] 2]
  say "note: W-$tag after the failed run the Measures tab shows for amax: `$tabv`; the Measurements form: `$cell`"
  check "W-$tag-4 after the failed run the measure's Value says that the run failed in the Measures tab, and neither the tab nor the form of Outputs > `Measurements…` says that its condition may never occur" \
    [list $tabv [expr {$cell ne {NOFORM}}] [string match {*may never occur*} $cell] [string match {*may never occur*} $tabv]] \
    [list {Run failed (exit 1); see the log} 1 0 0]
  set rd2 [win_bench $tag 2]
  lassign [win_run] stat2 bg2 logt2 said2
  set got2 [left_by [ase::session_state $ukey]]
  say "note: W-$tag the good twin in the window on $exe: `$stat2` on $bg2; left: exit [lindex $got2 0], results file {[lindex $got2 5]}"
  check "W-$tag-3 the good twin run from the window: `Status: Ready`, the whole transient in the results file, nothing said of a failure" \
    [list $stat2 [expr {[llength [lindex $got2 5]] == 1 && [lindex [lindex [lindex $got2 5] 0] 1] >= 200000}] \
          [llength [lsearch -all -glob $said2 {ase: simulation failed*}]] [reason_of $said2]] \
    [list {Status: Ready} 1 0 {}]
  # a `stop` behind an alias, which no reading of the bench sees
  set rd3 [win_bench $tag 2 alias {{cmd {alias halt stop}} {cmd {halt when v(a) gt 0.8}}}]
  lassign [win_run] stat3 bg3 logt3 said3
  set got3 [left_by [ase::session_state $ukey]]
  say "note: W-$tag a `stop` behind an alias in the window on $exe: `$stat3` on $bg3; left: exit [lindex $got3 0], results file {[lindex $got3 5]}, checkpoint file {[lindex $got3 6]}"
  foreach l $said3 { say "note: W-$tag said: [string range $l 0 460]" }
  if {[states_features $tag $exe]} {
    check "W-$tag-5 a `stop` behind an alias run from the window on the $tag ngspice, whose deck carries no end test: `Status: Ready`, the plot in the results file, nothing said of a failure" \
      [list $stat3 [llength [lindex $got3 5]] [llength [lsearch -all -glob $said3 {ase: simulation failed*}]] [salvage_of $said3]] \
      [list {Status: Ready} 1 0 {}]
  } else {
    check "W-$tag-5 a `stop` behind an alias run from the window on the $tag ngspice: `Status: Error`, and the Command window is told once where the transient ended, that the simulator gave no reason, where every point is kept, and the cure; no reason line is quoted" \
      [list $stat3 [llength [lsearch -all -glob $said3 "ase: salvage -- this run failed: its transient ended at * us of the 200 us it was asked to run to, and the simulator gave no reason. Every point computed is kept: the 'Transient Analysis' plot at [ckpt_points $got3] points, in ckb_ase.raw.ckpt.$CURE"]] \
            [reason_of $said3] [llength [lsearch -all -glob $said3 {ase: simulation failed (exit 1); log: *}]]] \
      [list {Status: Error} 1 {} 1]
  }
  win_bench $tag 2
}
check {W9 no gesture of this section raised a background error} $::bgerrs {}
catch {interp bgerror {} $oldbg}
catch {ase::ui::close $ukey}
update
} werr]} { check {W0 section W ran to the end} "RAISED:$werr" {} }
}
catch {rename ::ase::echo {} ; rename ::ase::echo_2353 ::ase::echo}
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
