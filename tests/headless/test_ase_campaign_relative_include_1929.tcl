# tests/headless/test_ase_campaign_relative_include_1929.tcl -- ISSUE 1929: A
# NETLIST THAT INCLUDES A FILE BY A RELATIVE NAME, AT THE POINTS OF A CAMPAIGN.
#
# ============================================================================
# WHAT WENT WRONG
# ============================================================================
# An ordinary run starts the simulator inside the bench's run directory, so a
# line such as `.include par.cir` finds the file there. A campaign gives every
# point a folder of its own and starts the simulator inside it; the line is
# copied as written, the file is one level and a `campaign` folder above, and
# the simulator stopped with exit 1 before it simulated anything. Every point
# of every such bench failed, and nothing ASE-L said named the file: the
# Command window held `simulation finished (exit 1), log: <path>` under two
# lines about a seed that "did not reach" a simulator that had read nothing.
#
# The user's ruling (6 December 2026): the point's simulator is told where the
# bench's run directory is; the netlist is not rewritten and the point still
# runs in its own folder. A run that fails quotes the simulator's first error
# line above the line that names the log.
#
# ============================================================================
# THE ROWS
# ============================================================================
#   A   the hook, with no simulator: which directory a point is told about,
#       how the ngspice adapter says it, what a session that set the variable
#       itself gets, a directory name with a blank, an adapter with no such
#       notion, and that the session's own environment is put back
#   E   which line of a failed run's output is quoted: texts the two
#       simulators wrote (kept in this file as they wrote them), a run that
#       ended well, a process that was killed, the length bound, and outputs
#       in which no line is an error line (E5, E6: nothing is quoted, and a
#       note is never taken for the complaint under it)
#   S   the two lines about the seed: not said for a run that failed before
#       either read-back channel spoke; said for a failed run whose channels
#       spoke and for a run that ended well
#   R   real runs (need `ngspice` on PATH): every relative spelling at two
#       points, the state's Includes and Models rows, where a point's outputs
#       are, the bench folder's listing before and after, a file of the same
#       name in a point's folder, the session's own variable, what the
#       Command window is told for a file that is not there (an ordinary run
#       and a point), the log's header, a corner axis over a relative Models
#       row with one point run again, and a seed card in an included file
#       against the campaign's own note
#   O   the sibling in the OP Analyzer, whose simulator runs in a scratch
#       folder: a relative Models or Includes row of the state is named in
#       full in the lone device's deck (O1, no simulator), and the device is
#       then solved (O2, needs the simulator and the tree's sky130 models)
#   G   the same through the Campaign form and the Campaign Results window
#       (need a display and the simulator), and a run stopped with Stop (G4)
#
# Row A9 reads the line of a point's log header back through a shell; row R8
# reads the session's variable before the suite itself touches it again; row
# R13 is a run its own control lines end with `quit 3`.
#
# Every R row passes with either simulator first on PATH; the banner line says
# which one it was.
#
# WHAT THIS FILE DOES NOT MEASURE: `load`, `codemodel` and `pre_osdi` (they do
# not consult the variable: the adapter's comment has the measurement), a
# start-up file in the bench's run directory, and no simulator but ngspice.
#
# Run: tests/headless/run_suites.sh [--nogui] test_ase_campaign_relative_include_1929
#      env "PATH=/usr/bin:/bin:$PATH" tests/headless/run_suites.sh --nogui test_ase_campaign_relative_include_1929
#      (the second puts the distribution's simulator first)

set fail 0 ; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL" ; incr fail }
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
source [file join $here sim_kind.tcl]
set scratch [test_scratch relinc1929]
set ::autosave_backup 0
## The simulator is the one on PATH, not an entry of whoever's registry.
test_sim_registry_isolate

## An absent proc answers NOPROC and a raise answers RAISED:<text>, so neither
## can satisfy a row that expects an empty answer.
proc q_ans {cmd args} {
  if {![llength [info commands $cmd]]} { return NOPROC }
  if {[catch {uplevel #0 [list $cmd {*}$args]} r]} { return "RAISED:$r" }
  return $r
}
proc q_slurp {path} {
  if {![file isfile $path]} { return {} }
  set fd [::open $path r] ; set t [read $fd] ; ::close $fd
  return $t
}
proc q_write {path text} {
  file mkdir [file dirname $path]
  set fd [::open $path w] ; puts -nonewline $fd $text ; ::close $fd
}
proc q_finish {} {
  global fail npass
  catch {xschem raw clear}
  catch {ase::sim_caps_clear}
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}
## What the Command window is told, in order: the product's own channel is
## kept (so the lines also go where they always went) and each is written down.
set ::Q_SAID {}
rename ::ase::echo ::ase::q_echo_real
proc ::ase::echo {msg {tag {}}} {
  lappend ::Q_SAID $msg
  set r 0
  catch {set r [::ase::q_echo_real $msg $tag]}
  return $r
}
## The session's own value of the variable, as this suite found it (nobody is
## expected to have one; a session that does is honoured by every row).
set Q_VAR NGSPICE_INPUT_DIR
set Q_MINE {}
if {[info exists ::env($Q_VAR)]} { set Q_MINE [string trim $::env($Q_VAR)] }
proc q_env_now {} {
  if {[info exists ::env($::Q_VAR)]} { return [list set $::env($::Q_VAR)] }
  return unset
}
set Q_ENV0 [q_env_now]

proc q_state {dir {sweep {}}} {
  set st [ase::state_default]
  dict set st design [dict create cell div lib $dir]
  dict set st rundir $dir
  dict set st simulator ngspice
  dict set st save_all_v 1
  dict set st analyses {{type tran enabled 1 step 1u stop 10u}}
  dict set st outputs {{expr v(out) plot 1 save 1}}
  dict set st measurements {{name vmax analysis tran kind max target v(out)}}
  if {$sweep ne {}} { dict set st sweep $sweep }
  return $st
}
set Q_AX {{kind temp values {27 50}}}
set Q_SW [dict create enabled 1 axes $Q_AX]

# ============================================================================
# A. THE HOOK
# ============================================================================
set a_dir [file join $scratch a_bench]
file mkdir $a_dir
set a_st [q_state $a_dir $Q_SW]
set a_pt [q_ans ase::campaign_shard_state ngspice $a_st 1]
check {A1 the bench a point belongs to is read back from the point's own state: the run directory of the campaign's bench, and nothing for a state that is not a point} \
  [list [q_ans ase::campaign_bench_dir $a_pt] [q_ans ase::campaign_bench_dir $a_st] \
        [expr {[q_ans ase::state_get $a_pt rundir] eq [file join $a_dir campaign shard-0002]}]] \
  [list [file normalize $a_dir] {} 1]
check {A2 the directories a run's simulator is told to search after its own: none for an ordinary run, the bench's run directory for a point} \
  [list [q_ans ase::run_input_dirs $a_st] [q_ans ase::run_input_dirs $a_pt]] \
  [list {} [list [file normalize $a_dir]]]
set a_want [string trim "[file normalize $a_dir] $Q_MINE"]
check {A3 how the ngspice adapter says it: one environment variable for the point's process, holding the bench's run directory; an ordinary run gets no variable at all} \
  [list [q_ans ase::run_env ngspice $a_st] [q_ans ase::run_env ngspice $a_pt]] \
  [list {} [list $Q_VAR $a_want]]
## A4: a session that set the variable itself
set ::env($Q_VAR) /some/where/of/mine
set a4 [q_ans ase::run_env ngspice $a_pt]
set a4b [q_env_now]
if {[lindex $Q_ENV0 0] eq {set}} { set ::env($Q_VAR) [lindex $Q_ENV0 1] } else { unset -nocomplain ::env($Q_VAR) }
check {A4 a session that set the variable itself keeps its value: the point's process gets the bench's run directory first and the session's own value after it, and asking changes nothing in the session} \
  [list $a4 $a4b] \
  [list [list $Q_VAR "[file normalize $a_dir] /some/where/of/mine"] {set /some/where/of/mine}]
## A5: names the simulator's own reader would split or expand
set a5_blank [file join $scratch {a b} bench]
set a5_dollar [file join $scratch {a$b} bench]
set a5 {}
foreach d [list $a5_blank $a5_dollar] {
  set st [q_state $d $Q_SW]
  dict set st rundir [file join $d campaign shard-0001]
  dict set st sweep [dict replace $Q_SW point {27} index 0]
  set e [q_ans ase::run_env ngspice $st]
  if {$Q_MINE ne {} && [llength $e] == 2} {
    set e [list [lindex $e 0] [string trim [string range [lindex $e 1] 0 end-[string length $Q_MINE]]]]
  }
  lappend a5 $e
}
check {A5 a run directory with a blank in its path is written inside single quotes (measured: the simulator then takes it as one directory); one with a dollar sign, which no quoting carries, gets no variable} \
  $a5 [list [list $Q_VAR "'[file normalize $a5_blank]'"] {}]
## A6: an adapter with no such notion
catch {
  ase::register_backend q1929sim [dict create \
    render_deck ::ase::backend::ngspice::render_deck run_cmd ::ase::backend::ngspice::run_cmd \
    log_file ::ase::backend::ngspice::log_file result_probe ::ase::backend::ngspice::result_probe \
    raw_file ::ase::backend::ngspice::raw_file]
}
check {A6 a simulator whose adapter has no such hook gets nothing: no variable for a point, and no error line quoted for a failed run} \
  [list [q_ans ase::run_env q1929sim $a_pt] [q_ans ase::run_first_error q1929sim "Error: x\n" 1]] \
  [list {} {}]
## A7: the bracket around the start of the child
set a7_before [q_env_now]
set ::env(Q1929_KEPT) old
set a7_saved [q_ans ase::run_env_set [dict create $Q_VAR /x/y Q1929_KEPT new Q1929_FRESH 1]]
set a7_mid [list [q_env_now] $::env(Q1929_KEPT) [info exists ::env(Q1929_FRESH)]]
q_ans ase::run_env_restore $a7_saved
set a7_after [list [q_env_now] [expr {[info exists ::env(Q1929_KEPT)] ? $::env(Q1929_KEPT) : {GONE}}] [info exists ::env(Q1929_FRESH)]]
unset -nocomplain ::env(Q1929_KEPT) ::env(Q1929_FRESH)
check {A7 the variables are in the environment only while the child is started: set, then put back as they were (a value the session had comes back, a variable it did not have is gone)} \
  [list $a7_mid $a7_after] \
  [list [list {set /x/y} new 1] [list $a7_before old 0]]
set a9 {}
foreach v [list /a/b "'/a b/bench' /u/d" "/a/b /u/it's mine"] {
  set t [q_ans ase::run_env_text [dict create $Q_VAR $v]]
  set back NOSH
  catch {set back [exec sh -c "$t; printf %s \"\$$Q_VAR\""]}
  lappend a9 [expr {$back eq $v}]
}
lappend a9 [q_ans ase::run_env_text [dict create $Q_VAR /a/b]]
check {A9 the line a point's log header carries is one a shell reads back unchanged: a plain directory stays as it is, a value with a blank (a quoted run directory, the session's own value after ours) and one with a quote of its own come back whole when the line is put in front of a command} \
  $a9 [list 1 1 1 "$Q_VAR=/a/b"]
check {A8 the seed note's reader looks where the point's simulator looks: the point's folder first, the bench's run directory second} \
  [lrange [q_ans ase::run_seed_dirs $a_pt] 0 1] \
  [list [file join $a_dir campaign shard-0002] [file normalize $a_dir]]

## O1: the OP Analyzer's reading of a state's rows
if {[info commands ::opa::new] eq {}} {
  catch {source [file join $repo src opserver.tcl]}
  catch {source [file join $repo src opa.tcl]}
}
set o_st [q_state $a_dir]
## A bench with no run directory of its own runs in the session's netlist
## directory: the row sets one, asks, and puts back what was there.
set o_had [info exists ::netlist_dir]
if {$o_had} { set o_keep $::netlist_dir }
set o_lnd 0
if {[info exists ::local_netlist_dir]} { set o_lnd $::local_netlist_dir }
set ::local_netlist_dir 0
set ::netlist_dir [file join $scratch o_netlist_dir]
set o_nd [q_ans opa::_bench_file [dict remove $o_st rundir] lb.cir]
set o_made [file exists [file join $scratch o_netlist_dir]]
if {$o_had} { set ::netlist_dir $o_keep } else { unset -nocomplain ::netlist_dir }
set ::local_netlist_dir $o_lnd
check {O1 the OP Analyzer reads a relative path of a state's Models or Includes row as the bench's own simulator does: against the bench's run directory, or, for a bench with none of its own, against the session's netlist directory (which asking does not create); a full path stays as written} \
  [list [q_ans opa::_bench_file $o_st lb.cir] [q_ans opa::_bench_file $o_st sub/x.cir] \
        [q_ans opa::_bench_file $o_st /full/lb.cir] $o_nd $o_made] \
  [list [file join [file normalize $a_dir] lb.cir] [file join [file normalize $a_dir] sub/x.cir] /full/lb.cir \
        [file join $scratch o_netlist_dir lb.cir] 0]

# ============================================================================
# E. WHICH LINE OF A FAILED RUN'S OUTPUT IS QUOTED
# ============================================================================
## The texts are the two simulators' own (2026-12-06), each cut after the lines
## that matter.
set E_NOINC "Error: Could not find include file par.cir\n    While reading /x/campaign/shard-0001/div_ase.spice\nERROR: fatal error in ngspice, exit(1)\n"
set E_NOLIB "Error: Could not find library file nosuch.lib\nERROR, library file nosuch.lib not found\n\nERROR: fatal error in ngspice, exit(1)\n"
set E_NOSECT "ERROR, library file lb.cir, section definition zz not found\n\nERROR: fatal error in ngspice, exit(1)\n"
set E_PARAM46 "Error in netlist line no. 4, new internal line no. 3:\n\nUndefined parameter \[undefinedp\]\nError in netlist line no. 4, new internal line no. 3:\n\nCannot compute substitute\n\nERROR: fatal error in ngspice, exit(1)\n"
set E_PARAM45 "Netlist line no. 3:\nUndefined parameter \[undefinedp\]\nNetlist line no. 3:\nCannot compute substitute\n\nERROR: fatal error in ngspice, exit(1)\n\nNote: Compatibility modes selected: hs a\n"
set E_MODEL "warning, can't find model 'nosuchmodel' from line\n    m1 out in 0 0 nosuchmodel w=1u l=1u\n\nNote: Compatibility modes selected: hs a\n\n\nCircuit: * nomodel\n\nError on line 3 or its substitute:\n  m1 out in 0 0 nosuchmodel w=1u l=1u\ncould not find a valid modelname\n    Simulation interrupted due to error!\n"
set E_TSTEP "\nNote: Compatibility modes selected: hs a\n\nCircuit: * ts\n\ndoAnalyses: TRAN:  Timestep too small; time = 6.1e-08, timestep = 1.25e-21: trouble with node \"vcc#branch\"\n\nrun simulation(s) aborted\nError: no such vector v(out)\n"
set E_KILLED "\nNote: Compatibility modes selected: hs a\n\n\nCircuit: * slow\n\nDoing analysis at TEMP = 27.000000 and TNOM = 27.000000\n\nUsing KLU as Direct Linear Solver\n"
set E_WARN "Warning from checkvalid: vector nosuchnode is not available or has zero length.\n\nNote: Compatibility modes selected: hs a\n\nCircuit: * warn\n\nNo. of Data Rows : 1\n"
set E_CMFILE "ERROR: fatal error in ngspice, exit(1)\n\nNote: Compatibility modes selected: hs a\n\nCircuit: * t\n\nReducing trtol to 1 for xspice 'A' devices\nDoing analysis at TEMP = 27.000000 and TNOM = 27.000000\n\nUsing KLU as Direct Linear Solver\nInstance: a1   Message: cannot open file wave.txt\n"
set e_got {}
foreach t [list $E_NOINC $E_NOLIB $E_NOSECT $E_PARAM46 $E_PARAM45 $E_MODEL $E_TSTEP $E_CMFILE] {
  lappend e_got [q_ans ase::run_first_error ngspice $t 1]
}
check {E1 the line quoted for a run that failed, on eight outputs the simulators wrote: a missing include, a missing library file, a missing section, an undefined parameter (the user's build, then 45.2, which writes no such word), a model that is not there, a transient that stopped, a code model whose data file is not there} \
  $e_got [list \
    {Error: Could not find include file par.cir} \
    {Error: Could not find library file nosuch.lib} \
    {ERROR, library file lb.cir, section definition zz not found} \
    {Error in netlist line no. 4, new internal line no. 3: Undefined parameter [undefinedp]} \
    {Netlist line no. 3: Undefined parameter [undefinedp]} \
    {Error on line 3 or its substitute: m1 out in 0 0 nosuchmodel w=1u l=1u} \
    {doAnalyses: TRAN: Timestep too small; time = 6.1e-08, timestep = 1.25e-21: trouble with node "vcc#branch"} \
    {Instance: a1 Message: cannot open file wave.txt}]
check {E2 no line is quoted for a process that was killed (it wrote none), for a run that ended well with a warning in its output, for a run that ended well whatever its output holds, or when the simulator's closing line is all there is} \
  [list [q_ans ase::run_first_error ngspice $E_KILLED 137] [q_ans ase::run_first_error ngspice $E_WARN 0] \
        [q_ans ase::run_first_error ngspice $E_NOINC 0] \
        [q_ans ase::run_first_error ngspice "ERROR: fatal error in ngspice, exit(1)\n\nNote: Compatibility modes selected: hs a\n" 1]] \
  [list {} {} {} {}]
## E5 (the close pass): an output in which no line is an error line by the
## adapter's rule. Each is given with and without the simulator's closing line.
set E_CLOSE "\nERROR: fatal error in ngspice, exit(1)\n"
set e5 {}
foreach t [list "Note: Compatibility modes selected: hs a\n\nCircuit: * t\n" \
                "Warning: an error was avoided here\nNo. of Data Rows : 1\n" \
                "error = 5.000000e-01\nv(error) = 5.000000e-01\n" \
                "Index   time            error\n0\t0.000000e+00\t5.000000e-01\n" \
                {}] {
  lappend e5 [q_ans ase::run_first_error ngspice $t 1] [q_ans ase::run_first_error ngspice "$t$E_CLOSE" 3]
}
check {E5 a run that ended with a non-zero exit and whose output holds no error line (a note, a warning that holds the word error, a print of a net named error, a table of printed rows, nothing at all; each with and without the simulator's closing line): nothing is quoted} \
  [lsort -unique $e5] {{}}
check {E6 a note first and the complaint after it: the note is not what is quoted (45.2 names an undefined parameter by its netlist line)} \
  [q_ans ase::run_first_error ngspice "Note: Compatibility modes selected: hs a\n\nNetlist line no. 3:\nUndefined parameter \[undefinedp\]\n$E_CLOSE" 1] \
  {Netlist line no. 3: Undefined parameter [undefinedp]}
set e3 [q_ans ase::run_first_error ngspice "Error: [string repeat {abcdefghi } 60]\n" 1]
check {E3 the quoted line is one line of bounded length: a longer one is cut and ends in an ellipsis} \
  [list [expr {[string length $e3] <= [q_ans ase::run_error_max]}] [string index $e3 end] [string range $e3 0 16] [regexp {\n} $e3]] \
  [list 1 "…" {Error: abcdefghi } 0]
check {E4 the sentence the Command window is given: the simulator's line, and for a file not found by a relative name where such a name is looked for and the two ways out (the run directory; for a point of a campaign the bench's run directory); a file named in full, a line with no cure known, and an adapter with no such hook get the line alone} \
  [list [q_ans ase::lbl_run_first_error {Error: Could not find include file par.cir}] \
        [q_ans ase::lbl_run_first_error {Error: x} [q_ans ase::run_error_hint ngspice {Error: Could not find include file par.cir} $a_st]] \
        [q_ans ase::run_error_hint ngspice {Error: Could not find library file sub/lb.cir} $a_pt] \
        [q_ans ase::run_error_hint ngspice {Error: Could not find include file /full/par.cir} $a_st] \
        [q_ans ase::run_error_hint ngspice {Error: no such vector v(out)} $a_st] \
        [q_ans ase::run_error_hint q1929sim {Error: Could not find include file par.cir} $a_st]] \
  [list {ase: the simulator's first error line: Error: Could not find include file par.cir} \
        "ase: the simulator's first error line: Error: x -- a file named by a relative path is looked for in [file normalize $a_dir]: put it there, or write its full path" \
        "a file named by a relative path is looked for in [file normalize $a_dir]: put it there, or write its full path" \
        {} {} {}]

# ============================================================================
# S. THE TWO LINES ABOUT THE SEED
# ============================================================================
## ase::run_done is driven as the completion of a run would drive it: the
## output and the exit code of "the last process", a state whose options hold
## one row, no callback.
proc s_done {tag data exitcode} {
  global scratch
  set dir [file join $scratch s_$tag]
  file mkdir $dir
  set st [q_state $dir]
  dict set st options {{name reltol value 1e-4}}
  set ::execute(data,last) $data
  set ::execute(exitcode,last) $exitcode
  set ::Q_SAID {}
  set lf [file join $dir div_ase.log]
  set r [q_ans ase::run_done $lf $st {} {}]
  set n 0
  foreach m $::Q_SAID { if {[regexp {did not reach|neither read-back channel} $m]} { incr n } }
  return [list $n [lindex $::Q_SAID end] [lindex $::Q_SAID end-1]]
}
set S_DUMP "ASE-EFFECTIVE-BEGIN\ntemp = 27\nASE-EFFECTIVE-END\n"
set s1 [s_done early $E_NOINC 1]
check {S1 a run that failed before either read-back channel spoke (a file the simulator could not find): nothing is said about an option that did not reach the simulator; the last two lines are the simulator's own error line and the line that names the log} \
  [list [lindex $s1 0] [lindex $s1 2] [string match {ase: simulation finished (exit 1), log: *div_ase.log} [lindex $s1 1]]] \
  [list 0 "ase: the simulator's first error line: Error: Could not find include file par.cir -- a file named by a relative path is looked for in [file join $scratch s_early]: put it there, or write its full path" 1]
set s2 [s_done late "${S_DUMP}Error: no such vector v(out)\n" 1]
check {S2 a run that failed AFTER the read-back spoke is still told that its option did not reach the simulator (two lines, as before), and the error line is quoted too} \
  [list [lindex $s2 0] [lindex $s2 2]] \
  [list 2 {ase: the simulator's first error line: Error: no such vector v(out)}]
set s3 [s_done well "Note: Compatibility modes selected: hs a\n" 0]
check {S3 a run that ended well with no read-back in its output is told as before (two lines), and no error line is quoted} \
  [list [lindex $s3 0] [regexp {first error line} [join $::Q_SAID "\n"]]] \
  [list 2 0]
check {S4 whether a channel spoke: the opening marker on a line of its own in the output, or the variables file beside the deck; not a marker inside another line} \
  [list [q_ans ase::effective_spoke [q_state [file join $scratch s_early]] $E_NOINC] \
        [q_ans ase::effective_spoke [q_state [file join $scratch s_early]] $S_DUMP] \
        [q_ans ase::effective_spoke [q_state [file join $scratch s_early]] "echo ASE-EFFECTIVE-BEGIN: no such command\n"]] \
  [list 0 1 0]

# ============================================================================
# R. REAL RUNS
# ============================================================================
if {[sim_kind_bin] eq {}} {
  puts "skip: R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 O2 G1 G2 G3 G4 a campaign over a netlist with a relative include, on real runs: need ngspice on PATH"
  q_finish
}
puts "MEASURE simulator=[sim_kind_banner] ($Q_VAR in this session: $Q_ENV0)"

proc r_files {dir} {
  set P ".param rtop=1k\n"
  q_write [file join $dir par.cir] "* par\n$P"
  q_write [file join $dir sub spar.cir] "* spar\n$P"
  q_write [file join [file dirname $dir] up_[file tail $dir].cir] "* up\n$P"
  q_write [file join $dir {my dir} {in c.cir}] "* blanks\n$P"
  q_write [file join $dir lb.cir] "* lb\n.lib tt\n$P.endl\n.lib ff\n.param rtop=3k\n.endl\n"
  q_write [file join $dir sub outer.cir] "* outer\n.include inner.cir\n"
  q_write [file join $dir sub inner.cir] "* inner\n$P"
  q_write [file join $dir sub outer2.cir] "* outer2\n.include inner2.cir\n"
  q_write [file join $dir inner2.cir] "* inner2\n$P"
  q_write [file join $dir sub div.cir] "* subfile\n.include spar.cir\n.subckt div a b c\nr1 a b {rtop}\nr2 b c 1k\n.ends\n"
}
## Every regular file under `dir` but the campaign's own folder: name, size and
## modification time. The bench's run directory must read the same before and
## after a campaign.
proc r_listing {dir {rel {}}} {
  set out {}
  foreach f [lsort [glob -nocomplain -tails -directory [file join $dir $rel] * .*]] {
    if {$f in {. ..}} { continue }
    set r [expr {$rel eq {} ? $f : [file join $rel $f]}]
    if {$r eq {campaign}} { continue }
    set p [file join $dir $r]
    if {[file isdirectory $p]} { lappend out {*}[r_listing $dir $r] ; continue }
    lappend out "$r:[file size $p]:[file mtime $p]"
  }
  return $out
}
## One bench: an ordinary run, then a campaign of two points. Answers a dict.
proc r_bench {tag pre body {sinc {}} {smod {}} {precamp {}} {sweep {}}} {
  global scratch Q_SW
  if {$sweep eq {}} { set sweep $Q_SW }
  set dir [file join $scratch r_$tag]
  file delete -force $dir ; file mkdir $dir ; r_files $dir
  set map [list @DIR@ $dir @TAG@ r_$tag]
  set nl "* divider $tag\n[string map $map $pre]\nv1 in 0 dc 1\n$body.end\n"
  set out [dict create dir $dir]
  foreach {which sweep} [list ord {} camp $sweep] {
    set st [q_state $dir $sweep]
    if {$sinc ne {}} { dict set st includes [list [string map $map $sinc]] }
    if {$smod ne {}} { dict set st models [list [string map $map $smod]] }
    if {$which eq {ord}} {
      set nlf [file join $dir div.spice]
      q_write $nlf $nl
      set ::Q_SAID {}
      set rc NORUN
      if {[catch {set rc [ase::wait [ase::run_deck $st $nlf]]} e]} { set rc "RAISED:$e" }
      dict set out ord $rc
      dict set out ordsaid $::Q_SAID
      dict set out before [r_listing $dir]
      continue
    }
    if {$precamp ne {}} { uplevel #0 $precamp [list $dir] }
    set ::Q_SAID {}
    set r {}
    if {[catch {set r [ase::campaign_run ngspice $st $nl]} e]} { set r "RAISED:$e" }
    dict set out status $r
    catch {dict set out status [dict get $r status]}
    set ex {} ; set vm {}
    catch {
      set rows [ase::campaign_index_read $st]
      set ei [lsearch -exact [lindex $rows 0] exit]
      set vi [lsearch -exact [lindex $rows 0] vmax]
      foreach row [lrange $rows 1 end] {
        lappend ex [lindex $row $ei]
        set v [lindex $row $vi]
        if {[string is double -strict $v]} { set v [format %.3g $v] }
        lappend vm $v
      }
    }
    dict set out exits $ex
    dict set out vals $vm
    dict set out campsaid $::Q_SAID
    dict set out after [r_listing $dir]
    dict set out st $st
    dict set out nl $nl
  }
  return $out
}
set DIV "r1 in out {rtop}\nr2 out 0 1k\n"
set R_CASES {}
lappend R_CASES [list bare    {.include par.cir} $DIV {} {}]
lappend R_CASES [list dot     {.include ./par.cir} $DIV {} {}]
lappend R_CASES [list sub     {.include sub/spar.cir} $DIV {} {}]
lappend R_CASES [list up      {.include ../up_@TAG@.cir} $DIV {} {}]
lappend R_CASES [list blanks  {.include "my dir/in c.cir"} $DIV {} {}]
lappend R_CASES [list sq      {.include 'par.cir'} $DIV {} {}]
lappend R_CASES [list inc     {.inc par.cir} $DIV {} {}]
lappend R_CASES [list lib     {.lib lb.cir tt} $DIV {} {}]
lappend R_CASES [list nested  {.include sub/outer.cir} $DIV {} {}]
lappend R_CASES [list nestabs2 {.include @DIR@/sub/outer2.cir} $DIV {} {}]
lappend R_CASES [list subfile {.include sub/div.cir} "x1 in out 0 div\n" {} {}]
lappend R_CASES [list stinc   {* none} $DIV {par.cir} {}]
lappend R_CASES [list stmod   {* none} $DIV {} {file lb.cir section tt}]
lappend R_CASES [list full    {.include @DIR@/par.cir} $DIV {} {}]
set r1_got {} ; set r1_exp {} ; set r2_same {}
foreach c $R_CASES {
  lassign $c tag pre body sinc smod
  set b [r_bench $tag $pre $body $sinc $smod]
  lappend r1_got [list $tag [dict get $b ord] [dict get $b exits] [dict get $b vals]]
  lappend r1_exp [list $tag 0 {0 0} {0.5 0.5}]
  lappend r2_same [expr {[dict get $b before] eq [dict get $b after] && [llength [dict get $b before]] > 5}]
  set R_B($tag) $b
}
check {R1 every relative spelling at the two points of a campaign: a bare name, ./name, sub/name, ../name, a quoted name with blanks, single quotes, .inc, .lib with a section, an include inside an included file (beside it, and only in the bench's folder under a file named in full), a subcircuit file that includes its own parameter file, a relative Includes row and a relative Models row of the state, and a full path (which ran before too); the ordinary run exits 0, both points exit 0 and measure what the ordinary run measures} \
  $r1_got $r1_exp
check {R2 the bench's run directory holds the same files, of the same size and time, before and after each of those campaigns (the campaign's own folder apart)} \
  [lsort -unique $r2_same] {1}

## R3: where a point's files are, and what its process was started with
set R3_PRE ".include par.cir\n.control\necho Q1929ENV=\$$Q_VAR\necho point-was-here > mine.txt\n.endc"
## The variable as the run's own process had it: one of the netlist's control
## lines echoes it, and it alone, into the log (the simulator answers `$NAME`
## from its environment; measured on both). One answer per run: the value, or
## an empty one with the simulator's `no such variable` beside it.
proc r3_env {log} {
  set t [q_slurp $log]
  set out {}
  foreach {- v} [regexp -all -inline -line {^Q1929ENV=(.*)$} $t] { lappend out $v }
  lappend out [regexp -all "$::Q_VAR: no such variable" $t]
  return $out
}
set b [r_bench out $R3_PRE $DIV]
set r3_dir [dict get $b dir]
set r3 [list [dict get $b ord] [dict get $b exits]]
set r3_pts {}
foreach i {1 2} {
  set sd [file join $r3_dir campaign shard-000$i]
  set have {}
  foreach f {div.spice div_ase.spice div_ase.log div_ase.raw div_ase.meas mine.txt} {
    if {[file isfile [file join $sd $f]]} { lappend have $f }
  }
  lappend r3_pts [list $have [r3_env [file join $sd div_ase.log]] [file exists [file join $sd par.cir]]]
}
set r3_want [string trim "[file normalize $r3_dir] $Q_MINE"]
set r3_pt [list {div.spice div_ase.spice div_ase.log div_ase.raw div_ase.meas mine.txt} [list $r3_want 0] 0]
check {R3 a point's files are in the point's folder: its netlist, deck, log, results file, measurements, and a file its own control lines write by a relative name; its simulator's environment held the variable with the bench's run directory; the included file was not copied there} \
  [list $r3 $r3_pts] [list {0 {0 0}} [list $r3_pt $r3_pt]]
check {R4 the ordinary run of that bench had the variable as the session has it (with none set: the simulator says there is no such variable), and the campaign changed none of the bench's files (the ordinary run's own mine.txt among them)} \
  [list [r3_env [file join $r3_dir div_ase.log]] \
        [expr {[dict get $b before] eq [dict get $b after]}] \
        [expr {[lsearch -glob [dict get $b before] mine.txt:*] >= 0}]] \
  [list [list $Q_MINE [expr {$Q_MINE eq {} ? 1 : 0}]] 1 1]
set r5_ord [q_slurp [file join $r3_dir div_ase.log]]
set r5_pt [q_slurp [file join $r3_dir campaign shard-0001 div_ase.log]]
check {R5 the header of a point's log says what the process was started with beyond the session's environment (what a re-run of the point by hand must set); the ordinary run's header has no such line} \
  [list [regexp -all -line {^env       : } $r5_ord] [regexp -inline -line {^env       : .*$} $r5_pt]] \
  [list 0 [list "env       : $Q_VAR=$r3_want"]]

## R6: the same name in a point's folder and in the bench's
proc r6_pre {dir} { q_write [file join $dir campaign shard-0002 par.cir] "* the point's own\n.param rtop=3k\n" }
set b [r_bench own {.include par.cir} $DIV {} {} r6_pre]
check {R6 a file of the same name in a point's folder and in the bench's run directory: the point takes its own (point 2 holds one with another value; point 1 reads the bench's)} \
  [list [dict get $b exits] [dict get $b vals]] [list {0 0} {0.5 0.25}]

## R8 is read HERE: every campaign above ran its points with the variable set,
## and this suite has not touched the variable since band A. A start that left
## it behind shows now.
set r8_now [q_env_now]
## R7: a session that set the variable itself
set r7_u [file join $scratch r_mine_dir]
q_write [file join $r7_u upar.cir] "* of the session's own directory\n.param rbot=1k\n"
set ::env($Q_VAR) $r7_u
set b [r_bench mine ".include par.cir\n.include upar.cir" "r1 in out {rtop}\nr2 out 0 {rbot}\n"]
set r7_after [q_env_now]
if {[lindex $Q_ENV0 0] eq {set}} { set ::env($Q_VAR) [lindex $Q_ENV0 1] } else { unset -nocomplain ::env($Q_VAR) }
check {R7 a session that set the variable itself to a directory of its own: a netlist that includes one file from the bench's run directory and one from that directory runs as an ordinary run and at both points, and the session's value is what it was afterwards} \
  [list [dict get $b ord] [dict get $b exits] [dict get $b vals] $r7_after] \
  [list 0 {0 0} {0.5 0.5} [list set $r7_u]]
check {R8 after the campaigns of rows R1 to R6, whose points were started with the variable, the session's own environment is as this suite found it (read before row R7 sets and restores a value of its own)} \
  $r8_now $Q_ENV0

## R9: a file that is not there
proc r9_tail {said} {
  ## the last two lines said about each run that finished: `{above finish}`
  set out {}
  for {set i 0} {$i < [llength $said]} {incr i} {
    set m [lindex $said $i]
    if {[string match {ase: simulation finished (exit *} $m]} {
      regsub {log: .*$} $m {log: <log>} m
      lappend out [list [lindex $said [expr {$i - 1}]] $m]
    }
  }
  return $out
}
proc r9_misled {said} {
  set n 0
  foreach m $said { if {[regexp {did not reach|neither read-back channel} $m]} { incr n } }
  return $n
}
set b [r_bench gone {.include nosuch.cir} $DIV]
set R9_LINE "ase: the simulator's first error line: Error: Could not find include file nosuch.cir -- a file named by a relative path is looked for in [dict get $b dir]: put it there, or write its full path"
set R9_FIN {ase: simulation finished (exit 1), log: <log>}
check {R9 an ordinary run whose netlist includes a file that is not there: the Command window's last two lines are the simulator's own error line, which names the file, with where a relative name is looked for (the run directory) and the two ways out, and the line that names the log; nothing is said about a seed that did not reach the simulator} \
  [list [dict get $b ord] [r9_tail [dict get $b ordsaid]] [r9_misled [dict get $b ordsaid]]] \
  [list 1 [list [list $R9_LINE $R9_FIN]] 0]
## ISSUE 1939 (the user's ruling of 6 December 2026: "The line once per campaign,
## with the count"): the points of a campaign that fail for one reason say the
## line once, above the first point's finish line, and the campaign closes with
## one line that counts them. This row and G2 held the line once per point.
## The lines about a failure in the order they were said: the quoted line
## itself, each finish line with its words (the log's path as `<log>`, as
## r9_tail gives it), the closing line itself.
proc r10_lines {said} {
  set out {}
  foreach m $said {
    if {[string match {ase: simulation finished (exit *} $m]} {
      regsub {log: .*$} $m {log: <log>} m
      lappend out $m
    } elseif {[string match {ase: the simulator's first error line*} $m]
              || [string match {ase: * failed with the same first error line*} $m]} { lappend out $m }
  }
  return $out
}
proc r10_closing {line} {
  return [string map [list {ase: the simulator's first error line: } \
    {ase: 2 of the campaign's 2 points failed with the same first error line (shard-0001 to shard-0002): }] $line]
}
check {R10 the same at the points of a campaign: both points exit 1; the simulator's error line is said once, above the first point's finish line, naming the bench's run directory (not the point's folder) as the place for the file; the second point says its finish line alone; a closing line counts the two points and quotes the line with what to do; nothing is said about the seed} \
  [list [dict get $b exits] [r10_lines [dict get $b campsaid]] [r9_misled [dict get $b campsaid]]] \
  [list {1 1} [list $R9_LINE $R9_FIN $R9_FIN [r10_closing $R9_LINE]] 0]

## R13 (the close pass): a run the user's own control lines end with a code
set b [r_bench quit3 ".include par.cir\n.control\nquit 3\n.endc" $DIV]
proc r13_first {said} { return [regexp -all {first error line} [join $said "\n"]] }
check {R13 a run that its own control lines end with quit 3: the exit code is 3, as an ordinary run and at both points; the finish line stands alone (no line is quoted as the simulator's first error line) and nothing is said about the seed} \
  [list [dict get $b ord] [dict get $b exits] \
        [lindex [r9_tail [dict get $b ordsaid]] 0 1] [r13_first [dict get $b ordsaid]] [r9_misled [dict get $b ordsaid]] \
        [r13_first [dict get $b campsaid]] [r9_misled [dict get $b campsaid]]] \
  [list 3 {3 3} {ase: simulation finished (exit 3), log: <log>} 0 0 0 0]

## R12: the other axes run through the same points
set b [r_bench corner {* none} $DIV {} {file lb.cir section tt} {} \
         [dict create enabled 1 axes {{kind corner index 0 values {tt ff}}}]]
set r12 [list [dict get $b ord] [dict get $b exits] [dict get $b vals]]
set r12_again [q_ans ase::campaign_rerun ngspice [dict get $b st] [dict get $b nl] 1]
catch {set r12_again [dict get $r12_again exit]}
check {R12 a corner axis over a relative Models row of the state (the section changes from point to point, the file is in the bench's run directory): both points run and each measures its own section; one point run again on its own (Re-run Point) runs too} \
  [list $r12 $r12_again] [list {0 {0 0} {0.5 0.25}} 0]

## R11: a seed card in an included file, against the campaign's own note
proc r11_pre {dir} { q_write [file join $dir seedcard.cir] "* the bench's seed\n.option seed=42\n" }
proc r11_bench {tag pre} {
  global scratch Q_SW
  set dir [file join $scratch r_$tag]
  file delete -force $dir ; file mkdir $dir
  r11_pre $dir
  set nl "* seed $tag\n$pre\n.param rv=agauss(1000,100,1)\nv1 in 0 dc 1\nr1 in out {rv}\nr2 out 0 1k\n.end\n"
  set st [q_state $dir [dict create enabled 1 axes {{kind temp values {27 27}}}]]
  set said [q_ans ase::campaign_notes ngspice $st $nl]
  set r [q_ans ase::campaign_run ngspice $st $nl]
  set ex {} ; set vm {}
  catch {
    set rows [ase::campaign_index_read $st]
    set ei [lsearch -exact [lindex $rows 0] exit]
    set vi [lsearch -exact [lindex $rows 0] vmax]
    foreach row [lrange $rows 1 end] { lappend ex [lindex $row $ei] ; lappend vm [lindex $row $vi] }
  }
  set cards {}
  foreach sd [lsort [glob -nocomplain -type d [file join $dir campaign shard-*]]] {
    lappend cards [regexp -all -inline -nocase -line {^\.options? seed=\S+} [q_slurp [file join $sd div_ase.spice]]]
  }
  set note {}
  foreach s $said { if {[string match {campaign: this campaign has no seed*} $s]} { set note $s } }
  return [dict create exits $ex vals $vm cards $cards note $note]
}
set r11_inc [r11_bench seedinc {.include seedcard.cir}]
set r11_own [r11_bench seedown {.option seed=42}]
puts "MEASURE R11 simulator=[sim_kind_banner] seed card in an included file: [dict get $r11_inc vals] ; the same card on the sheet: [dict get $r11_own vals]"
check {R11 a bench whose included file carries the seed card: the campaign's note says the netlist sets the seed in that file and that every point draws the same; the points read the file (both exit 0), their decks carry no seed of ASE-L's, both draw the same value, and it is the value a bench with that card on the sheet itself draws} \
  [list [dict get $r11_inc exits] [dict get $r11_inc cards] \
        [string match {*the netlist itself sets seed to 42 in seedcard.cir, a file it includes, which every point's deck carries: what follows the seed is drawn the same at every point and on every run*} [dict get $r11_inc note]] \
        [expr {[llength [dict get $r11_inc vals]] == 2 && [string is double -strict [lindex [dict get $r11_inc vals] 0]]
               && [lindex [dict get $r11_inc vals] 0] eq [lindex [dict get $r11_inc vals] 1]}] \
        [expr {[dict get $r11_inc vals] eq [dict get $r11_own vals]}]] \
  [list {0 0} {{} {}} 1 1 1]

# ============================================================================
# O. THE OP ANALYZER
# ============================================================================
set O_C [file join $repo sky130A models libs.tech combined]
if {![file exists [file join $O_C continuous models_fet sky130_fd_pr__nfet_01v8.spice]]
    || [auto_execok stdbuf] eq {} || [auto_execok mkfifo] eq {}} {
  puts "skip: O2 the OP Analyzer on a bench whose Models row is a relative path: needs the sky130 models of the tree and the programs stdbuf and mkfifo"
} else {
  set o_rd [file join $scratch o_bench]
  file mkdir $o_rd
  set o_lib {}
  foreach sec {tt ss} {
    append o_lib ".lib $sec\n"
    foreach p {MC_MM_SWITCH=0 MC_PR_SWITCH=0 corner_factor=1 process_mc_factor=1 mismatch_factor=1} { append o_lib ".param $p\n" }
    foreach inc [list continuous/parameters_fet_$sec.spice continuous/parameters_res_nom.spice \
                     continuous/parameters_cap_nom.spice continuous/models_global.spice \
                     continuous/models_fet/sky130_fd_pr__nfet_01v8.spice corners/$sec.spice] {
      append o_lib ".include [file join $O_C $inc]\n"
    }
    append o_lib ".endl\n"
  }
  q_write [file join $o_rd nfet_two_corners.lib.spice] $o_lib
  q_write [file join $o_rd extra.cir] "* a parameter of the bench\n.param zz_bench_extra=1\n"
  q_write [file join $o_rd start.cir] "* start values of the bench\n.nodeset v(out)=0.9\n"
  set o2 RAISED
  catch {
    set ::opa::solve_timeout_ms 60000
    set o_st [q_state $o_rd]
    dict set o_st models {{file nfet_two_corners.lib.spice section tt}}
    dict set o_st includes {extra.cir start.cir}
    set o_su [opa::run_setup $o_st]
    set o_lf {}
    foreach h [dict get $o_su head] { regexp {^\.lib\s+(\S+)} $h -> o_lf }
    set o_T [opa::tokenize_format "@spiceprefix@name @pinlist sky130_fd_pr__@model L=@L W=@W\n+ nf=@nf mult=@mult m=@mult"]
    set o_id [opa::new [dict create inst M1 cell sky130_fd_pr/nfet_01v8 type nmos sgn 1 \
      model sky130_fd_pr__nfet_01v8 devpath m.xm1.msky130_fd_pr__nfet_01v8 \
      knobs {{W len 1} {L len 0.15} {nf count 1} {mult count 1}} kv [dict get $o_T kv] props {} \
      head [dict get $o_su head] pre {} temp 27 exe [dict get $o_su exe] args [dict get $o_su args] \
      dir [file join $scratch o_scratch] corner tt bias {vgs 0.9 vds 0.9 vbs 0} sim {} simnote {no simulation} \
      limits {W {0.42 1010 nf} L {0.15 20.2 {}}} grid 0.005 imax_per_w 2e-3 toplist {id gm gds vgs vth vds}]]
    opa::connect $o_id
    set o_state [opa::wait $o_id]
    set o_idv 0
    catch {set o_idv [dict get [opa::outputs $o_id] id]}
    catch {opa::destroy $o_id}
    set o2 [list [lrange [dict get $o_su head] 0 1] [dict get $o_su left] [opa::_lib_sections $o_lf] \
                 $o_state [expr {[string is double -strict $o_idv] && $o_idv > 1e-6}]]
  } o_err
  if {$o2 eq {RAISED}} { set o2 "RAISED:$o_err" }
  check {O2 the OP Analyzer on a bench whose Models row and Includes rows are relative paths, the files in the bench's run directory: the lone device's deck names the model file and the parameter file in full, the file that only sets start values is left out, the corners of the model file are read, and the device is solved (a drain current is reported)} \
    $o2 [list [list ".include [file join $o_rd extra.cir]" ".lib [file join $o_rd nfet_two_corners.lib.spice] tt"] \
              [list [file join $o_rd start.cir]] {tt ss} ready 1]
}

# ============================================================================
# G. THROUGH THE CAMPAIGN FORM
# ============================================================================
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  puts "skip: G1 G2 G3 G4 the Campaign form, the Campaign Results window, the form's own Run and its Stop over a sheet with a relative include need a display"
  q_finish
}
set g_lib [file join $scratch glib]
q_write [file join $g_lib bench schematic bench.sch] {v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=in}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 200 0 0 0 {name=R1 value='rtop'}
C {devices/lab_pin} 200 -30 0 0 {name=l3 lab=in}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=out}
C {devices/res} 400 0 0 0 {name=R2 value=1k}
C {devices/lab_pin} 400 -30 0 0 {name=l5 lab=out}
C {devices/lab_pin} 400 30 0 0 {name=l6 lab=0}
C {devices/code_shown} 600 0 0 0 {name=INC only_toplevel=false value=".include par.cir"}
}
q_write [file join $scratch g_library.defs] "DEFINE glib $g_lib\nDEFINE devices [file join $repo xschem_libs_newsym devices]\n"
set ::XSCHEM_LIBRARY_DEFS [file join $scratch g_library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set g_run [file join $scratch g_run]
proc g_rows {tv} {
  set out {}
  foreach id [$tv children {}] { lappend out [lrange [$tv item $id -values] 0 2] }
  return $out
}
set g1 RAISED ; set g2 RAISED ; set g3 RAISED ; set g4 RAISED
catch {
  library_new_view glib bench ngspice_state1 ngspice_state1
  set g_path [xschem cellview_path glib/bench ngspice_state1]
  set g_key [ase::session_key glib bench ngspice_state1]
  ase::session_open $g_key [file normalize $g_path]
  set g_st [ase::session_state $g_key]
  dict set g_st rundir $g_run
  dict set g_st simulator ngspice
  dict set g_st analyses {{type tran enabled 1 step 1u stop 10u}}
  dict set g_st outputs {{expr v(out) plot 1 save 1}}
  dict set g_st measurements {{name vmax analysis tran kind max target v(out)}}
  dict set g_st sweep [dict create enabled 1 axes {{kind temp values {27 50}}}]
  ase::session_update $g_key $g_st
  q_write [file join $g_run par.cir] "* par\n.param rtop=1k\n"
  ase::open_state glib bench ngspice_state1
  update
  set g_top [ase::ui::window_for $g_key]
  $g_top.mb.sim invoke [ase::ui::lbl_camp_menu]
  update
  set g_w $g_top.camp
  ## G1: the file is in the run directory
  set ::Q_SAID {}
  $g_w.btns2.run invoke
  update
  set g_prog [$g_w.btns2.prog cget -text]
  ase::ui::campaign_results $g_key
  update
  set g_vals {}
  foreach id [$g_top.campres.tv children {}] {
    set v [lindex [$g_top.campres.tv item $id -values] end]
    if {[string is double -strict $v]} { set v [format %.3g $v] }
    lappend g_vals $v
  }
  set g1 [list $g_prog [g_rows $g_top.campres.tv] $g_vals [regexp -all {first error line} [join $::Q_SAID "\n"]]]
  catch {destroy $g_top.campres}
  ## G2: the file is taken away, and the campaign is run again
  file delete [file join $g_run par.cir]
  set ::Q_SAID {}
  $g_w.btns2.run invoke
  update
  set g_prog2 [$g_w.btns2.prog cget -text]
  ase::ui::campaign_results $g_key
  update
  set g2 [list $g_prog2 [g_rows $g_top.campres.tv] [r10_lines $::Q_SAID] [r9_misled $::Q_SAID]]
  catch {destroy $g_top.campres}
  ## G3: the ordinary run of that sheet from the form's own menu, the file
  ## still away. The form says its own failure sentence in place of the finish
  ## line; the wait is for that sentence, with a bound.
  set ::Q_SAID {}
  $g_top.mb.sim invoke [ase::ui::lbl_netlist_and_run]
  set g_i -1
  for {set n 0} {$n < 1200 && $g_i < 0} {incr n} {
    update
    set g_i [lsearch -glob $::Q_SAID {ase: simulation failed (exit *}]
    if {$g_i < 0} { after 100 }
  }
  set g_fail [lindex $::Q_SAID $g_i]
  regsub {log: .*$} $g_fail {log: <log>} g_fail
  set g3 [list [lindex $::Q_SAID [expr {$g_i - 1}]] $g_fail [r9_misled $::Q_SAID]]
  ## G4 (the close pass): a run the user stops. The file is back, the transient
  ## is made long (in memory), Netlist and Run, then Stop from the same menu as
  ## soon as the run is in flight. Every wait is for a state, with a bound.
  q_write [file join $g_run par.cir] "* par\n.param rtop=1k\n"
  set g_st [ase::session_state $g_key]
  dict set g_st analyses {{type tran enabled 1 step 1n stop 100}}
  dict set g_st sweep [dict create enabled 0 axes {{kind temp values {27 50}}}]
  ase::session_update $g_key $g_st
  set ::Q_SAID {}
  $g_top.mb.sim invoke [ase::ui::lbl_netlist_and_run]
  set g_id {}
  for {set n 0} {$n < 600 && $g_id eq {}} {incr n} {
    update
    set g_id [ase::session_getattr $g_key run_id {}]
    if {$g_id ne {} && ![info exists ::execute(pipe,$g_id)]} { set g_id {} }
    if {$g_id eq {}} { after 100 }
  }
  set g_started [expr {$g_id ne {}}]
  $g_top.mb.sim invoke [ase::ui::lbl_stop]
  set g_i -1
  for {set n 0} {$n < 1200 && $g_i < 0} {incr n} {
    update
    ## issue 1964: a single run that Stop ended says `simulation stopped`, as a
    ## campaign's point does (it said `simulation finished (exit 1)` before)
    set g_i [lsearch -glob $::Q_SAID {ase: simulation stopped, log: *}]
    if {$g_i < 0} { after 100 }
  }
  puts "MEASURE G4 what the Command window is told when a run is stopped: [lrange $::Q_SAID end-3 end]"
  set g4 [list $g_started [expr {$g_i >= 0}] [r13_first $::Q_SAID] [r9_misled $::Q_SAID] \
               [expr {[regexp -all {simulation failed} [join $::Q_SAID "\n"]] + [regexp -all {simulation finished \(exit [1-9]} [join $::Q_SAID "\n"]]}]]
  xschem set modified 0
} g_err
if {$g1 eq {RAISED} || $g2 eq {RAISED} || $g3 eq {RAISED} || $g4 eq {RAISED}} { puts "note: band G raised: $g_err" }
catch {xschem set modified 0}
catch {destroy $g_top.campres} ; catch {destroy $g_w} ; catch {destroy $g_top}
catch {update}
check {G1 the Campaign form's Run on a sheet whose code block says .include par.cir, the file in the bench's run directory: the progress line ends with both points run and none failed, the Results rows show exit 0 and the measured value at each point, and no error line is said} \
  $g1 [list "2 of 2 done — 2 ran, 0 failed" {{shard-0001 27 0} {shard-0002 50 0}} {0.5 0.5} 0]
set G_LINE "ase: the simulator's first error line: Error: Could not find include file par.cir -- a file named by a relative path is looked for in $g_run: put it there, or write its full path"
check {G2 the file taken away and Run pressed again: the progress line says both points failed, the Results rows show exit 1, and the Command window names the missing file once, just above the line that names the first point's log, and closes with one line that counts the two points (issue 1939); nothing is said about the seed} \
  $g2 [list "2 of 2 done — 0 ran, 2 failed" {{shard-0001 27 1} {shard-0002 50 1}} \
        [list $G_LINE $R9_FIN $R9_FIN [r10_closing $G_LINE]] 0]
check {G3 Netlist and Run from the form's menu on that sheet, the file still away: the Command window names the missing file just above the form's own sentence that the simulation failed, and nothing is said about the seed} \
  $g3 [list $G_LINE {ase: simulation failed (exit 1); log: <log>} 0]
check {G4 a run stopped with Stop from the form's menu while it is in flight: the line that says it was stopped and names the log is said (issue 1964), no line is quoted as the simulator's first error line, nothing is said about the seed, and the run is not called failed} \
  $g4 {1 1 0 0 0}

q_finish
