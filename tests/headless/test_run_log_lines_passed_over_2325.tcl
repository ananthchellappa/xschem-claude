## Issue 2325 -- a line of the simulator's run log is never quoted as the reason of a failure.
##
## The newest build of the ngspice fork prints a run log in batch mode: lines that begin
## `Run: `, before the deck is read (one holds the command line and one the working folder),
## around each analysis and at exit. Two places of xschem quote ONE line of what the simulator
## printed, and could quote a line of that log:
##
##   * the OP Analyzer's reason (`opa::_gist`): the first line that looks like an error, else
##     the first line. On a resident ngspice run in batch mode (the fifo way) the first answer
##     opens with the log's lines, so the reason was `Run: version ...`; and a log line whose
##     path holds a word such as `error` (a cell named error_amp) was taken for the error.
##   * the first error line of a failed run (`run_error_line` of the ngspice backend, said by
##     `ase::run_first_error`): an error line that ends in a colon is joined to the next line
##     that is not empty, and the log's line of an analysis' end stands right after the
##     analysis' error text.
##
## Both now pass over a line that begins `Run: `: each says what it says with the log off.
##
## RED FIRST, on the Tcl before the repair (this suite run with the two procs as they were): A1 A2
## (the join took the log's line), B1 B2 B3 B4 (the reason was a line of the log), of the
## real runs C4 (the first answer of a resident ngspice behind the wrapper), and D1 (what the
## Command window is told after a run of ASE-L that failed). The other rows are guards: what
## was said before is said still, with the log's lines there or not. Of the guards A6 and B7
## hold the letters of the match (a line that begins `run: ` or `RUN: ` is not a line of the
## log): red with the match made blind to capitals at both places, in memory.
##
## The rows C need a real ngspice on the search path, `bash`, and for the resident ngspice
## `stdbuf` and `mkfifo`; where one is missing each such row prints a `skip:` line that names
## it. They run through a wrapper this suite writes into its scratch folder: it prints run
## log lines in front of whatever ngspice is found, so no row expects that program to print
## them, or not to. The rows D run a stand-in simulator of this suite's own, registered for
## this session only.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_run_log_lines_passed_over_2325

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc skip {name why} { puts "skip: $name -- $why" }
proc t_finish {} {
  global fail npass
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch runlog2325]
catch {test_sim_registry_isolate}
set no_recent_files 1
if {[info commands ::opa::new] eq {}} {
  source [file join $repo src opserver.tcl]
  source [file join $repo src opa.tcl]
}

proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
## `text` without the lines of a run log, and how many it held.
proc t_nolog {text} {
  set out {}
  foreach l [split $text \n] { if {![string match {Run: *} $l]} { lappend out $l } }
  return [join $out \n]
}
proc t_nlog {text} {
  set n 0
  foreach l [split $text \n] { if {[string match {Run: *} $l]} { incr n } }
  return $n
}
## The first error line of a failed run, with the log's lines and without them.
proc t_err {log {rc 1}} {
  return [list [t_ans ase::run_first_error ngspice $log $rc] \
               [t_ans ase::run_first_error ngspice [t_nolog $log] $rc]]
}
## The OP Analyzer's reason for an answer, with the log's lines in the reply and without.
proc t_gist {reply {stderr {}}} {
  return [list [t_ans opa::_gist [dict create stderr $stderr reply $reply]] \
               [t_ans opa::_gist [dict create stderr $stderr reply [t_nolog $reply]]]]
}

## The lines the log has before the deck is read. The working folder and the command line
## hold a cell named as an analog designer names one: the word `error` is in both.
set PRE [join {
  {Run: version ngspice-55, built Sun Dec 13 2026, features KLU OSDI XSPICE CIDER OpenMP}
  {Run: exe /opt/sim/bin/ngspice}
  {Run: host box, cpus 4, load 0.10 0.10 0.10, memory 8.0 GB, available 6.0 GB}
  {Run: start 2026-12-16 10:00:00, pid 4242, cwd /home/u/work/error_amp/simulation}
  {Run: cmd /opt/sim/bin/ngspice -b /home/u/work/error_amp/simulation/tb_ase.spice}
} \n]
set HEAD "$PRE\n\nNote: No compatibility mode selected!\n\n\nCircuit: a bench\n\n"
set BEGIN "Doing analysis at TEMP = 27.000000 and TNOM = 27.000000\n\nUsing SPARSE 1.3 as Direct Linear Solver\nRun: begin tran, temp 27, tnom 27, reltol 1e-03, abstol 1e-12, vntol 1e-06, gmin 1e-12, solver sparse, threads 2\nRun: + accuracy moderate, method trap, trtol 7, chgtol 1e-14, maxstep 2e-10\n"
set ENDRUN "Run: end run, elapsed 0.002 s, cpu 0.002 s, peak 16.1 MB\n"

if {[catch {

## ------------------------------------------------ A: the first error line of a failed run
set a1 "${HEAD}${BEGIN}Error: the code model of a1 stopped the analysis:\n\nRun: end tran, accepted 3, rejected 0, iterations 9, elapsed 0.000 s, cpu 0.000 s\ntran simulation(s) aborted\n$ENDRUN"
check {A1 an error line that ends in a colon, the log's line of the analysis' end right after it: the line is joined to the next line that is not of the log, as it is with the log off} \
  [t_err $a1] [lrepeat 2 {Error: the code model of a1 stopped the analysis: tran simulation(s) aborted}]
set a2 "${HEAD}${BEGIN}Error: the bias check of this bench failed:\n\nRun: end tran, accepted 3, rejected 0, iterations 9, elapsed 0.000 s, cpu 0.000 s\n$ENDRUN"
check {A2 the same with nothing but the log's lines after it: the error line is said alone} \
  [t_err $a2] [lrepeat 2 {Error: the bias check of this bench failed:}]
set a3 {}
foreach {body exp} [list \
  "Error on line 4 or its substitute:\n  m1 b a 0 0 nomodel w=1u l=1u\ncould not find a valid modelname\n    Simulation interrupted due to error!\n" \
    {Error on line 4 or its substitute: m1 b a 0 0 nomodel w=1u l=1u} \
  "${BEGIN}doAnalyses: tf: no node named 'nonode': no card connects anything to it\n\nRun: end tf, iterations 0, elapsed 0.000 s, cpu 0.000 s\ntf simulation(s) aborted\n" \
    {doAnalyses: tf: no node named 'nonode': no card connects anything to it} \
  "Error in netlist line no. 4, new internal line no. 3:\nUndefined parameter \[undefinedp\]\n\nERROR: fatal error in ngspice, exit(1)\n" \
    {Error in netlist line no. 4, new internal line no. 3: Undefined parameter [undefinedp]} \
  "Netlist line no. 3:\nUndefined parameter \[undefinedp\]\nNetlist line no. 3:\nCannot compute substitute\n\nERROR: fatal error in ngspice, exit(1)\n" \
    {Netlist line no. 3: Undefined parameter [undefinedp]}] {
  lappend a3 [expr {[t_err "${HEAD}${body}$ENDRUN"] eq [lrepeat 2 $exp]}]
}
check {A3 the error texts of the simulator itself, each with the log's lines round it: every one is said as with the log off} \
  $a3 {1 1 1 1}
check {A4 a run that ended well says no error line, and a run that was killed and left only the log's lines says none} \
  [list [t_err $a1 0] [t_err "${HEAD}${BEGIN}" 137]] [list {{} {}} {{} {}}]
check {A5 only a line that BEGINS with the log's word is passed over: a next line that holds it further in is joined as before} \
  [t_err "${HEAD}Error: the table could not be read:\n\nsee Run: 3 of the table\n$ENDRUN"] \
  [lrepeat 2 {Error: the table could not be read: see Run: 3 of the table}]
check {A6 the log's word is matched in the letters the simulator prints it in: a next line that begins with the word in small letters, or all in capitals, is joined as before} \
  [list [t_err "${HEAD}Error: the check failed:\n\nrun: 3 of the sweep gave v(out) below 0.4\n$ENDRUN"] \
        [t_err "${HEAD}Error: the check failed:\n\nRUN: 3 of the sweep gave v(out) below 0.4\n$ENDRUN"]] \
  [list [lrepeat 2 {Error: the check failed: run: 3 of the sweep gave v(out) below 0.4}] \
        [lrepeat 2 {Error: the check failed: RUN: 3 of the sweep gave v(out) below 0.4}]]

## ------------------------------------------------ B: the OP Analyzer's reason
check {B1 the first answer of a resident ngspice run in batch mode opens with the log's lines: the reason is the first line that is not of the log} \
  [t_gist "${HEAD}hello\n"] [lrepeat 2 {Note: No compatibility mode selected!}]
check {B2 no line of the answer looks like an error and the log names a folder with the word error in it: that line is not taken for the error} \
  [t_gist "$PRE\nDoing analysis at TEMP = 27.000000 and TNOM = 27.000000\n\nRun: begin op, temp 27, tnom 27\n\nNo. of Data Rows : 1\nRun: end op, iterations 3, elapsed 0.000 s, cpu 0.000 s\n@m1\[gm\] = 1.0e-03\n"] \
  [lrepeat 2 {Doing analysis at TEMP = 27.000000 and TNOM = 27.000000}]
check {B3 the simulator's own error line stands after the log's lines: it is the reason} \
  [t_gist "${HEAD}Error: no such device or model name m9\n"] [lrepeat 2 {Error: no such device or model name m9}]
check {B4 an answer that holds nothing but the log's lines gives no reason} \
  [t_gist "$PRE\n$ENDRUN"] {{} {}}
check {B5 an answer with no line of a log reads as before: the first line that looks like an error (the standard error first), else the first line, cut to its length} \
  [list [t_ans opa::_gist [dict create stderr "Warning: a\nError: no such vector\n" reply "abc\n"]] \
        [t_ans opa::_gist [dict create stderr {} reply "\n\nfirst line\nsecond\n"]] \
        [string length [t_ans opa::_gist [dict create stderr {} reply "[string repeat x 400]\n"]]] \
        [t_ans opa::_gist [dict create stderr {} reply {}]]] \
  [list {Error: no such vector} {first line} 161 {}]
check {B6 only a line that BEGINS with the log's word is passed over: a line that holds it further in, or after blanks, is read as before} \
  [list [t_ans opa::_gist [dict create stderr {} reply "ok\nRerun: the load failed\n"]] \
        [t_ans opa::_gist [dict create stderr {} reply "ok\n   Run: 3 of the table failed\n"]]] \
  [list {Rerun: the load failed} {Run: 3 of the table failed}]
check {B7 the same letters at the OP Analyzer's reason: a line that begins with the word in small letters, or all in capitals, is read as before, as the line that looks like an error and as the first line} \
  [list [t_ans opa::_gist [dict create stderr {} reply "ok\nrun: 3 of the sweep failed\n"]] \
        [t_ans opa::_gist [dict create stderr {} reply "RUN: the first line of an answer\nsecond\n"]]] \
  [list {run: 3 of the sweep failed} {RUN: the first line of an answer}]

## ------------------------------------------------ C: real runs, the log printed by a wrapper
set exe {}
catch {
  set s [ase::sim_status ngspice]
  if {[dict get $s ok]} { set exe [dict get $s exe] }
}
if {$exe eq {}} { set exe [lindex [auto_execok ngspice] 0] }
if {$exe ne {}} { set exe [lindex [auto_execok $exe] 0] }
set crows {C1 C2 C3 C4 C5 C6}
set cwhy {}
if {$exe eq {} || ![file executable $exe]} {
  set cwhy "needs a real ngspice: none is registered for ASE-L and none is on the search path"
} elseif {![file executable /bin/bash]} {
  set cwhy "needs /bin/bash for the wrapper that prints the run log"
} elseif {[auto_execok sh] eq {}} {
  set cwhy "needs sh"
}
if {$cwhy ne {}} {
  foreach r $crows { skip $r $cwhy }
} else {
  ## The wrapper: in batch mode it prints the log's lines before the deck (one holds the
  ## command line), after the line that opens an analysis and after the line that closes
  ## one, and at exit. The real program takes the wrapper's place as a process, so its exit
  ## status and a signal are its own, and its standard error is not touched.
  set wdir [file join $scratch wrapbin]
  file mkdir $wdir
  set wrap [file join $wdir ngspice]
  set f [open $wrap w]
  puts $f {#!/bin/bash
real=$RUN_LOG_WRAPPER_REAL
batch=
for a in "$@"; do [ "$a" = "-b" ] && batch=1; done
[ -n "$batch" ] || exec "$real" "$@"
printf 'Run: version ngspice behind a run log wrapper, features none\n'
printf 'Run: exe %s\n' "$real"
printf 'Run: host wrapper, cpus 1, load 0.00 0.00 0.00, memory 1.0 GB, available 1.0 GB\n'
printf 'Run: start 2026-01-01 00:00:00, pid %s, cwd %s\n' "$$" "$PWD"
printf 'Run: cmd %s\n' "$real $*"
exec "$real" "$@" > >(
  while IFS= read -r l || [ -n "$l" ]; do
    printf '%s\n' "$l"
    case $l in
      'Doing analysis at TEMP'*)
        printf 'Run: begin analysis, temp 27, tnom 27, reltol 1e-03, abstol 1e-12, vntol 1e-06, gmin 1e-12, solver sparse, threads 1\n' ;;
      'No. of Data Rows'*)
        printf 'Run: end analysis, accepted 0, rejected 0, iterations 0, elapsed 0.000 s, cpu 0.000 s\n' ;;
    esac
  done
  printf 'Run: end run, elapsed 0.000 s, cpu 0.000 s, peak 1.0 MB\n'
)}
  close $f
  file attributes $wrap -permissions 0755
  set ::env(RUN_LOG_WRAPPER_REAL) $exe

  ## One batch run in the scratch folder, the two streams folded as a run of ASE-L folds
  ## them. Returns {exit status, text}.
  proc t_batch {prog deck} {
    set cmd [list sh -c {cd "$1" || exit 97; shift; unset DISPLAY; exec "$@"} runlog2325 $::scratch]
    if {[auto_execok timeout] ne {}} { lappend cmd timeout 120 }
    lappend cmd $prog -b $deck < /dev/null 2>@1
    set rc 0
    if {[catch {exec {*}$cmd} out opt]} {
      set rc ?
      set ec [dict get $opt -errorcode]
      if {[lindex $ec 0] eq {CHILDSTATUS}} { set rc [lindex $ec 2] }
    }
    return [list $rc $out]
  }
  set f [open [file join $scratch nomodel.cir] w]
  puts $f "a device whose model is not there\nv1 a 0 1\nr1 a b 1k\nm1 b a 0 0 nomodel w=1u l=1u\n.op\n.end"
  close $f
  set f [open [file join $scratch ends_well.cir] w]
  puts $f "a run that ends well\nv1 a 0 1\nr1 a b 1k\nc1 b 0 1n\n.control\nop\nprint v(b)\nquit\n.endc\n.end"
  close $f

  lassign [t_batch $wrap nomodel.cir] rc1 log1
  lassign [t_batch $exe nomodel.cir] rc1d log1d
  puts "note: C1 the failed run behind the wrapper: exit $rc1, [t_nlog $log1] lines of the log; the program by itself: exit $rc1d, [t_nlog $log1d] lines of the log"
  set e1 [t_err $log1 $rc1]
  check {C1 a run that fails, behind the wrapper: the log's lines are in what it printed, the run failed, and its first error line is the simulator's own, the same as with those lines taken out and the same as the program says by itself} \
    [list [expr {[t_nlog $log1] >= 6}] [expr {$rc1 ni {0 ?}}] [expr {[lindex $e1 0] ne {}}] \
          [string match {Run: *} [lindex $e1 0]] [expr {[lindex $e1 0] eq [lindex $e1 1]}] \
          [expr {[lindex $e1 0] eq [lindex [t_err $log1d $rc1d] 1]}]] \
    {1 1 1 0 1 1}
  lassign [t_batch $wrap ends_well.cir] rc2 log2
  puts "note: C2 the run that ends well behind the wrapper: exit $rc2, [t_nlog $log2] lines of the log"
  check {C2 a run that ends well, behind the wrapper: a line of the log after the analysis' opening line and one after its closing line, one at exit, and no error line is said} \
    [list $rc2 [expr {[t_nlog $log2] >= 8}] [regexp {(^|\n)Run: begin analysis} $log2] \
          [regexp {(^|\n)Run: end analysis} $log2] [regexp {(^|\n)Run: end run} $log2] [t_err $log2 $rc2]] \
    {0 1 1 1 1 {{} {}}}

  if {[auto_execok stdbuf] eq {} || [auto_execok mkfifo] eq {}} {
    foreach r {C3 C4 C5 C6} { skip $r "needs stdbuf and mkfifo for a resident ngspice run in batch mode" }
  } else {
    ## A resident ngspice in batch mode (the fifo way), behind the wrapper: what it prints
    ## before the deck is read stands at the head of the first answer.
    set h {}
    set started [catch {set h [opserver::start -exe $wrap -dir [file join $scratch srv] -transport fifo]} serr]
    check {C3 a resident ngspice starts behind the wrapper, in batch mode} [list $started [expr {$h ne {}}]] {0 1}
    if {$h eq {}} {
      puts "note: C3 the start said: $serr"
      foreach r {C4 C5 C6} { skip $r "the resident ngspice did not start behind the wrapper" }
    } else {
      set a [opserver::call $h {echo hello} 60000]
      set rep [dict get $a reply]
      set g [t_ans opa::_gist $a]
      puts "note: C4 the first answer holds [t_nlog $rep] lines of the log; the reason read from it: $g"
      check {C4 the first answer holds the log's lines and what was asked for; the reason read from it is no line of the log, and is the one read with those lines taken out} \
        [list [dict get $a ok] [expr {[t_nlog $rep] >= 5}] [regexp {(^|\n)hello(\n|$)} $rep] \
              [string match {Run: *} $g] [expr {$g ne {}}] \
              [expr {$g eq [t_ans opa::_gist [dict create stderr [dict get $a stderr] reply [t_nolog $rep]]]}]] \
        {1 1 1 0 1 1}
      set a [opserver::call $h "op\nprint v(1)" 60000]
      set rep [dict get $a reply]
      set g [t_ans opa::_gist $a]
      puts "note: C5 the answer of an operating point holds [t_nlog $rep] lines of the log; its values: [opserver::parse_print $rep]"
      check {C5 an operating point behind the wrapper: the log's lines stand round the analysis, the value asked for is read, and the reason is no line of the log} \
        [list [dict get $a ok] [expr {[t_nlog $rep] >= 2}] [dict exists [opserver::parse_print $rep] v(1)] \
              [string match {Run: *} $g] \
              [expr {$g eq [t_ans opa::_gist [dict create stderr [dict get $a stderr] reply [t_nolog $rep]]]}]] \
        {1 1 1 0 1}
      set a [opserver::call $h {print @m9[gm]} 60000]
      set g [t_ans opa::_gist $a]
      check {C6 a device that is not there: the reason is the simulator's own error line} \
        [list [dict get $a ok] [regexp -nocase {no such device} $g] [string match {Run: *} $g]] {1 1 0}
      opserver::stop $h
    }
  }
  unset -nocomplain ::env(RUN_LOG_WRAPPER_REAL)
}

## ------------------------------------------------ D: what the Command window is told after a failed run
## A stand-in simulator. For ASE-L's own deck it prints what the newest build prints round an
## analysis that stops over a line that ends in a colon (the log's lines included) and ends
## with status 1; for any other deck (what ASE-L asks a simulator before a run) it prints
## nothing and ends well.
if {[auto_execok sh] eq {}} {
  foreach r {D1 D2} { skip $r "needs sh for the stand-in simulator" }
} else {
  set dbin [file join $scratch bin]
  file mkdir $dbin
  set canned [file join $scratch canned.log]
  set f [open $canned w] ; puts -nonewline $f $a1 ; close $f
  set stub [file join $dbin runlogsim]
  set f [open $stub w]
  puts $f [string map [list @CANNED@ $canned] {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
case "$deck" in *_ase.spice) cat '@CANNED@'; exit 1 ;; esac
exit 0}]
  close $f
  file attributes $stub -permissions 0755
  catch {ase::sim_register runlog2325 $stub}
  catch {ase::sim_select runlog2325}
  set ddir [file join $scratch d_bench]
  file mkdir $ddir
  set st [ase::state_default]
  dict set st design [dict create cell div lib $ddir]
  dict set st rundir $ddir
  dict set st simulator ngspice
  dict set st sim_entry {name runlog2325}
  dict set st save_all_v 1
  dict set st analyses {{type tran enabled 1 step 1u stop 10u}}
  dict set st outputs {{expr v(out) plot 1 save 1}}
  set nlf [file join $ddir div.spice]
  set f [open $nlf w] ; puts $f "* divider\nv1 in 0 dc 1\nr1 in out 1k\nr2 out 0 1k\n.end" ; close $f
  set ::t_said {}
  rename ::ase::echo ::ase::t_echo_real
  proc ::ase::echo {msg {tag {}}} {
    lappend ::t_said $msg
    set r 0
    catch {set r [::ase::t_echo_real $msg $tag]}
    return $r
  }
  set rc NORUN
  if {[catch {set rc [ase::wait [ase::run_deck $st $nlf]]} e]} { set rc "RAISED:$e" }
  rename ::ase::echo {} ; rename ::ase::t_echo_real ::ase::echo
  set first {}
  foreach m $::t_said { if {[string match {*first error line*} $m]} { lappend first $m } }
  check {D1 a run of ASE-L that failed, its simulator printing the log's line of the analysis' end right after an error line that ends in a colon: the Command window is told the error line with the next line that is not of the log} \
    [list $rc $first] \
    [list 1 [list {ase: the simulator's first error line: Error: the code model of a1 stopped the analysis: tran simulation(s) aborted}]]
  set kept {}
  catch { set f [open [file join $ddir div_ase.log]] ; set kept [read $f] ; close $f }
  puts "note: D2 the run's log file holds [t_nlog $kept] lines of the log; the stand-in printed [t_nlog $a1]"
  check {D2 the run's log file holds every line of the log the simulator printed: nothing is taken out of the log itself} \
    [list [expr {[t_nlog $kept] > 0}] [expr {[t_nlog $kept] == [t_nlog $a1]}]] {1 1}
  catch {ase::sim_unregister runlog2325}
}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
