# tests/headless/test_ase_global_options_2283.tcl -- ISSUE 2283: THE `Global` TAB OF
# ASE-L's Simulation > `Options...`.
#
# WHAT THE USER ASKED FOR. A tab that shows the important options controlling the
# simulator's accuracy with their current values. Where nothing was input the field
# shows the simulator's default in "suggestion text" style (grey italics): the field
# is editable, and its tool-tip says that the value is the default.
#
# WHAT THIS FILE HOLDS
#   C   the core: the tab's table, the check of an input, the one writer into the
#       state's `options` list, what `OK` writes                       (every arm)
#   D   the defaults ASKED from each executable that is present: the stock one and
#       the user's own build (a `skip:` line where one is absent)       (every arm)
#   K   the deck: a line for an input, no line and the same bytes for no input,
#       over every state file the tree holds                            (every arm)
#   U   the form itself: the two looks of a field, the tool-tip, OK, Cancel, the
#       refusal, both tabs on one store, the buttons at 1366x768        (a display)
#   L   the session log given again in a fresh xschem                  (--logdir)
#
# Armed spelling: tests/headless/run_suites.sh [--nogui|--logdir] test_ase_global_options_2283

set fail 0; set npass 0
# every line of the suite, and to the file T2283_OUT names too when it is set (the
# launcher shows only the red lines and the `skip:` lines of a run)
proc say {line} {
  puts $line
  if {[info exists ::env(T2283_OUT)] && $::env(T2283_OUT) ne {}} {
    catch {set fd [open $::env(T2283_OUT) a] ; puts $fd $line ; close $fd}
  }
}
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { say "ok:   $name"; incr npass } \
  else { say "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc check_true {name got} { check $name [expr {$got ? 1 : 0}] 1 }

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch gopt2283]
set ::autosave_backup 0

proc s_ans {cmd args} {
  if {![llength [info commands $cmd]]} { return NOPROC }
  set rc [catch {uplevel #0 [linsert $args 0 $cmd]} r]
  if {$rc} { return "RAISED:$r" }
  return $r
}
# a row whose script is run at the top level: a raise is that row's red (its first
# line is shown), never the red of the section the row stands in
proc rcheck {name script exp} {
  set rc [catch {uplevel #0 $script} r]
  if {$rc} { set r "RAISED:[lindex [split $r "\n"] 0]" }
  check $name $r $exp
}
proc s_state {opts} {
  set st [ase::state_default]
  dict set st options $opts
  return $st
}
proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks; update } }
# wait, with a bound, until `script` answers true; says what stood when it gave up
proc wait_for {script {ms 4000}} {
  set t0 [clock milliseconds]
  while {1} {
    update
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    if {[clock milliseconds] - $t0 > $ms} { return 0 }
    after 20
  }
}

# The registry is cleared in memory (as issue 1441's suite does): the tester's own
# saved entry can carry words of its own. `ase::sim_clear` writes no file.
catch {ase::sim_clear}
set SIM ngspice
set NAMES {reltol abstol vntol chgtol trtol gmin method maxord itl1 itl4 gminsteps srcsteps}

# ============================================================================
# SECTION C -- THE CORE
# ============================================================================
if {[catch {

check {C1 the tab's table lists its options in the order shown} \
  [dict keys [ase::global_options $SIM]] $NAMES

check {C2 every row says its type, its unit, one line of meaning and a documented default} \
  [s_ans apply {{} {
     set bad {}
     dict for {n row} [ase::global_options ngspice] {
       foreach k {type unit help default} { if {![dict exists $row $k]} { lappend bad [list $n $k] } }
       if {[dict exists $row type] && [dict get $row type] ni {real integer word}} { lappend bad [list $n type] }
       if {[dict exists $row help] && [string length [dict get $row help]] < 12} { lappend bad [list $n help] }
       if {[dict exists $row default] && [ase::global_option_check ngspice $n [dict get $row default]] ne {}} {
         lappend bad [list $n default]
       }
     }
     return $bad }}] {}

check {C3 every option of the tab is one the simulator's own option table describes, with the same documented default} \
  [s_ans apply {{} {
     set bad {}
     dict for {n row} [ase::global_options ngspice] {
       if {[ase::sim_option_entry ngspice $n] eq {}} { lappend bad [list $n missing] ; continue }
       set a [ase::opt_default ngspice $n] ; set b [dict get $row default]
       if {[string is double -strict $a] && [string is double -strict $b]} {
         if {$a != $b} { lappend bad [list $n $a $b] }
       } elseif {$a ne $b} { lappend bad [list $n $a $b] }
     }
     return $bad }}] {}

check {C4 a simulator that describes no such table gets none, and its defaults are not asked} \
  [list [ase::global_options no_such_simulator] \
        [dict get [ase::opt_default_for no_such_simulator reltol] source]] {{} none}

## what a field takes
check {C5 a real takes a number, with a scale suffix too} \
  [s_ans apply {{} {
     set bad {}
     foreach v {1e-4 0.001 .5 5. 100u 1meg 2E-3 +3 { 1e-6 } 10p} {
       if {[ase::global_option_check ngspice reltol $v] ne {}} { lappend bad $v }
     }
     return $bad }}] {}
check {C6 and refuses what is no number, with one sentence that names the option and the input} \
  [s_ans apply {{} {
     set out {}
     foreach v {abc 1e 1..2 {{x}} 1e-4x --1} { lappend out [ase::global_option_check ngspice reltol $v] }
     return $out }}] \
  [list {ase: reltol takes a number (for example 1e-4), not 'abc'} \
        {ase: reltol takes a number (for example 1e-4), not '1e'} \
        {ase: reltol takes a number (for example 1e-4), not '1..2'} \
        {ase: reltol takes a number (for example 1e-4), not '{x}'} \
        {ase: reltol takes a number (for example 1e-4), not '1e-4x'} \
        {ase: reltol takes a number (for example 1e-4), not '--1'}]
check {C7 an integer takes a whole number and refuses the rest} \
  [list [ase::global_option_check $SIM itl1 200] [ase::global_option_check $SIM itl1 0] \
        [ase::global_option_check $SIM itl1 1.5] [ase::global_option_check $SIM itl4 -3]] \
  [list {} {} {ase: itl1 takes a whole number (for example 200), not '1.5'} \
        {ase: itl4 takes a whole number (for example 200), not '-3'}]
check {C8 a word takes the words the option takes, in any case, and refuses another} \
  [list [ase::global_option_check $SIM method gear] [ase::global_option_check $SIM method TRAP] \
        [ase::global_option_check $SIM method euler]] \
  [list {} {} {ase: method takes one of the words trap, gear, trapezoidal, not 'euler'}]
check {C9 nothing input is always taken: it means "not set"} \
  [list [ase::global_option_check $SIM reltol {}] [ase::global_option_check $SIM method {  }]] {{} {}}

## the one writer
set ST0 [s_state {{name units value degrees} {name reltol value 5e-4 analysis tran}}]
check {C10 an option is added as one global row, after the rows that were there} \
  [ase::state_get [ase::state_option_set $ST0 reltol 1e-4] options] \
  {{name units value degrees} {name reltol value 5e-4 analysis tran} {name reltol value 1e-4}}
check {C11 set again it is changed in place: no second row} \
  [ase::state_get [ase::state_option_set [ase::state_option_set $ST0 reltol 1e-4] reltol 1e-5] options] \
  {{name units value degrees} {name reltol value 5e-4 analysis tran} {name reltol value 1e-5}}
check {C12 emptied it is taken out, and the row kept for one analysis stays} \
  [ase::state_get [ase::state_option_set [ase::state_option_set $ST0 reltol 1e-4] reltol {}] options] \
  {{name units value degrees} {name reltol value 5e-4 analysis tran}}
check {C13 a state that holds no such row and is given nothing is the SAME state, byte for byte} \
  [expr {[ase::state_serialize [ase::state_option_set $ST0 gmin {}]] eq [ase::state_serialize $ST0]}] 1
check {C14 the global row is read whatever the case of its name; the row of one analysis is not read} \
  [list [ase::state_option_global [s_state {{name RELTOL value 2e-4}}] reltol] \
        [ase::state_option_global $ST0 reltol] \
        [ase::state_option_global [s_state {{name gmin value 1e-11} {name gmin value 1e-10}}] gmin]] \
  {2e-4 {} 1e-10}
check {C15 a row typed in capitals on the sheet is the row that is changed, not doubled} \
  [ase::state_get [ase::state_option_set [s_state {{name RELTOL value 2e-4}}] reltol 1e-5] options] \
  {{name RELTOL value 1e-5}}

## what OK writes
check {C16 fields that say what the state holds write nothing} \
  [ase::global_option_changes $SIM [s_state {{name reltol value 1e-4}}] {reltol 1e-4 gmin {} method {}}] {}
check {C17 a changed field and an emptied field are written, in the table's order} \
  [ase::global_option_changes $SIM [s_state {{name reltol value 1e-4} {name gmin value 1e-10}}] \
     {gmin {} reltol 1e-5 method gear}] {reltol 1e-5 gmin {} method gear}
check {C18 a changed field the option does not take raises with the one sentence} \
  [s_ans ase::global_option_changes $SIM [s_state {}] {reltol abc}] \
  {RAISED:ase: reltol takes a number (for example 1e-4), not 'abc'}
check {C19 a value the sheet stored that this check would refuse stays as it is when its field is not changed} \
  [ase::global_option_changes $SIM [s_state {{name reltol value {{myreltol}}}}] {reltol {{myreltol}} gmin {}}] {}

## the scriptable door, where no window is
check {C20 the door answers {} for a session that is not open and raises nothing} \
  [s_ans ase::ui::set_sim_option no/such/session reltol 1e-4] {}

## the door on a session that has no window (every arm; without a display it is the only door)
set NWP [file join $scratch nowin.state]
ase::state_save $NWP [s_state {{name units value degrees}}]
set NWK gopt2283/nowin/state
ase::session_open $NWK $NWP
check {C20b the door sets an option of a session that has no window, changes it, and takes it out again} \
  [list [ase::ui::set_sim_option $NWK reltol 1e-4] [ase::state_get [ase::session_state $NWK] options] \
        [ase::ui::set_sim_option $NWK reltol 1e-5] [ase::state_get [ase::session_state $NWK] options] \
        [ase::session_dirty $NWK] \
        [ase::ui::set_sim_option $NWK reltol {}] [ase::state_get [ase::session_state $NWK] options] \
        [ase::session_dirty $NWK]] \
  [list 1e-4 {{name units value degrees} {name reltol value 1e-4}} \
        1e-5 {{name units value degrees} {name reltol value 1e-5}} 1 \
        {} {{name units value degrees}} 0]
catch {dict unset ::ase::sessions $NWK}

## the schema half names no simulator's word (the rule of issue 1441's row HK1)
check {C21 not one of the core procs of this item spells an option or a simulator} \
  [s_ans apply {{} {
     set bad {}
     foreach p {ase::global_options ase::opt_defaults_asked ase::opt_defaults_at ase::opt_default_for
                ase::opt_startup_for_run ase::opt_netlist_sets
                ase::global_option_check ase::state_option_global ase::state_option_set
                ase::global_option_changes} {
       if {![llength [info commands ::$p]]} { lappend bad "$p MISSING" ; continue }
       set b {}
       foreach l [split [info body ::$p] "\n"] { if {![regexp {^\s*#} $l]} { append b [string tolower $l] "\n" } }
       foreach lit {reltol trtol gmin itl ngspice .options .control xspice} {
         if {[string first $lit $b] >= 0} { lappend bad [list $p $lit] }
       }
     }
     return $bad }}] {}

} cerr]} { check {C0 section C ran to the end} "RAISED:$cerr" {} }

# ============================================================================
# SECTION D -- THE DEFAULTS, ASKED FROM EACH EXECUTABLE THAT IS PRESENT
# ============================================================================
if {[catch {

## where netlists go and whether the simulation folder is there, BEFORE the first ask of
## this suite (row D10 reads them again after the last)
set nd0 [expr {[info exists ::netlist_dir] ? $::netlist_dir : {<unset>}}]
set sd [file join $::USER_CONF_DIR simulations] ; set sd0 [file exists $sd]
set ::cap_starts 0
rename ::ase::cap_run ::ase::cap_run_2283
proc ::ase::cap_run {args} { incr ::cap_starts ; return [uplevel 1 [linsert $args 0 ::ase::cap_run_2283]] }

set EXES [list stock /usr/bin/ngspice own [file join [test_real_home] .local bin ngspice]]
foreach {tag exe} $EXES {
  if {![file executable $exe] || [file isdirectory $exe]} {
    say "skip: D-$tag 1..6 -- no executable $exe, so its defaults were not asked"
    continue
  }
  ase::opt_defaults_forget
  set n0 $::cap_starts
  set t0 [clock milliseconds]
  set a [ase::opt_defaults_at $SIM $exe {}]
  set ms [expr {[clock milliseconds] - $t0}]
  say "note: D-$tag asked $exe in $ms ms: [dict get $a values]"
  check "D-$tag 1 the executable answers, with one start" \
    [list [dict get $a known] [dict get $a exe] [expr {$::cap_starts - $n0}]] [list 1 $exe 1]
  check "D-$tag 2 and its listing gives EVERY option of the tab" \
    [lsort [dict keys [dict get $a values]]] [lsort $NAMES]
  check "D-$tag 3 each answer is in the form its field takes" \
    [s_ans apply {{a} {
       set bad {}
       dict for {n v} [dict get $a values] {
         if {[ase::global_option_check ngspice $n $v] ne {}} { lappend bad [list $n $v] }
       }
       return $bad }} $a] {}
  check "D-$tag 4 the documented defaults of the table are what this executable answers" \
    [s_ans apply {{a} {
       set bad {}
       dict for {n row} [ase::global_options ngspice] {
         if {![dict exists [dict get $a values] $n]} { lappend bad [list $n unasked] ; continue }
         set v [dict get [dict get $a values] $n] ; set d [dict get $row default]
         if {[string is double -strict $v] && [string is double -strict $d]} {
           if {$v != $d} { lappend bad [list $n asked $v documented $d] }
         } elseif {$v ne $d} { lappend bad [list $n asked $v documented $d] }
       }
       return $bad }} $a] {}
  set n1 $::cap_starts
  set b [ase::opt_defaults_at $SIM $exe {}]
  check "D-$tag 5 asked again, the kept answer is given and the executable is not started" \
    [list [expr {$b eq $a}] [expr {$::cap_starts - $n1}]] {1 0}
  check "D-$tag 6 a default that the circuit or the simulator changes is shown with its rule, never as the bare figure" \
    [s_ans apply {{a} {
       set out {}
       foreach n {trtol itl4 reltol} {
         set d [ase::opt_default_for ngspice $n $a]
         lappend out [list [dict get $d source] [dict get $d shown] [expr {[dict get $d rule] ne {}}]]
       }
       return $out }} $a] \
    {{asked {7 (1 with a code model)} 1} {asked {10 (runs as 100)} 1} {asked 0.001 0}}
}

## a program that prints no listing, and one that does not answer
set stub [file join $scratch silent_sim]
set f [open $stub w] ; puts $f "#!/bin/sh\necho no listing here\nexit 0" ; close $f
file attributes $stub -permissions 0755
ase::opt_defaults_forget
set a [ase::opt_defaults_at $SIM $stub {}]
check {D7 a program that prints no listing is "not asked": the documented default is given, and it says so} \
  [list [dict get $a known] [dict get [ase::opt_default_for $SIM reltol $a] source] \
        [dict get [ase::opt_default_for $SIM reltol $a] value]] {0 documented 1e-3}
set n0 $::cap_starts
ase::opt_defaults_at $SIM $stub {}
## (turned by the repair of issue 2283's ask: an answer nobody got WAS asked again at every
## opening of the form, two seconds each for a program that does not answer)
check {D8 and an ask that got no answer is kept as such: the next ask does not start the program again} \
  [expr {$::cap_starts - $n0}] 0
set f [open $stub w] ; puts $f "#!/bin/sh\necho no listing here at all\nexit 0" ; close $f
file mtime $stub [expr {[file mtime $stub] + 5}]
set n0 $::cap_starts
ase::opt_defaults_at $SIM $stub {}
check {D8b until the program's file moves: then it is asked again} \
  [expr {$::cap_starts - $n0}] 1

set slow [file join $scratch slow_sim]
set f [open $slow w] ; puts $f "#!/bin/sh\nsleep 30\nexit 0" ; close $f
file attributes $slow -permissions 0755
if {![llength [ase::cap_timeout_cmd]]} {
  say "skip: D9 -- no `timeout` program on this machine, so a simulator that does not answer is not cut off"
} else {
  set t0 [clock milliseconds]
  set a [ase::opt_defaults_at $SIM $slow {}]
  set ms [expr {[clock milliseconds] - $t0}]
  say "note: D9 a program that sleeps 30 s was given up after $ms ms"
  check {D9 a program that does not answer is given up within the form's wait, and the documented default is given} \
    [list [dict get $a known] [expr {$ms < 6000}] [dict get [ase::opt_default_for $SIM itl1 $a] source]] \
    {0 1 documented}
}

if {[llength [ase::cap_timeout_cmd]]} {
  set n0 $::cap_starts
  set t0 [clock milliseconds]
  set a [ase::opt_defaults_at $SIM $slow {}]
  say "note: D9b asked again, the program that sleeps cost [expr {[clock milliseconds] - $t0}] ms"
  check {D9b a program that did not answer is not started again in the session: the next ask says at once that it could not be asked} \
    [list [dict get $a known] [expr {$::cap_starts - $n0}]] {0 0}
}

## the question is asked in a folder of its own, not in the simulation folder
set tb [expr {[info exists ::env(TMPDIR)] && $::env(TMPDIR) ne {} && [file isdirectory $::env(TMPDIR)] ? $::env(TMPDIR) : $::XSCHEM_TMP_DIR}]
ase::opt_defaults_forget
set n0 $::cap_starts
ase::opt_defaults_at $SIM $stub {}
check {D10 asking a default starts the program once, makes no simulation folder, moves no netlist folder and leaves no folder of its own} \
  [list [expr {$::cap_starts - $n0}] [expr {[info exists ::netlist_dir] ? $::netlist_dir : {<unset>}}] [file exists $sd] \
        [llength [glob -nocomplain -directory $tb xschem_optdef_[pid]_*]]] [list 1 $nd0 $sd0 0]
say "note: D10 the netlist folder is {$nd0}; the simulation folder $sd [expr {$sd0 ? {was there} : {was not there}}] before the first ask; the question's folder was made under $tb"
if {$sd0} { say "skip: D10 (its simulation-folder part) -- $sd was there before the first ask, so its making could not be seen" }

rename ::ase::cap_run {}
rename ::ase::cap_run_2283 ::ase::cap_run
ase::opt_defaults_forget

} derr]} { check {D0 section D ran to the end} "RAISED:$derr" {} }

# ============================================================================
# SECTION K -- THE DECK
# ============================================================================
if {[catch {

set NL "* t\nr1 a 0 1k\nv1 a 0 1\n.end\n"
## a state shaped like the emitter's own callers; nothing is run
set KDIR [file join $scratch rdeck] ; file mkdir $KDIR
set st0 [dict create design [dict create lib L cell c1 view schematic] \
          simulator ngspice rundir $KDIR options {} \
          analyses {{type op enabled 1}} outputs {} temperature 27]
set deck0 [ase::backend::ngspice::render_deck $st0 $NL]
set st1 [ase::state_option_set [ase::state_option_set $st0 reltol 1e-4] method gear]
set deck1 [ase::backend::ngspice::render_deck $st1 $NL]
proc deck_has {deck line} {
  set n 0
  foreach l [split $deck "\n"] { if {[string trim $l] eq $line} { incr n } }
  return $n
}
check {K1 an input is one line of the deck, spelled by the one speller of options} \
  [list [deck_has $deck1 [ase::opt_line $SIM reltol 1e-4]] [deck_has $deck1 [ase::opt_line $SIM method gear]] \
        [ase::opt_line $SIM reltol 1e-4]] {1 1 {.options reltol=1e-4}}
check {K2 and those lines are not in the deck of the state with nothing input} \
  [list [deck_has $deck0 [ase::opt_line $SIM reltol 1e-4]] [regexp -nocase {reltol|method} $deck0]] {0 0}
set st2 [ase::state_option_set [ase::state_option_set $st1 reltol {}] method {}]
check {K3 emptied again, the deck is byte for byte the deck of before} \
  [expr {[ase::backend::ngspice::render_deck $st2 $NL] eq $deck0}] 1

## every state file the tree holds: what the form loads and `OK` then writes
set c [test_corpus_files $repo {*.state}]
test_corpus_note $c {state files}
set nfiles 0 ; set nrows 0 ; set bad {}
foreach p [dict get $c files] {
  if {[catch {ase::state_load $p} st]} { continue }
  incr nfiles
  set fields [dict create]
  foreach n $NAMES {
    set v [string trim [ase::state_option_global $st $n]]
    if {$v ne {}} { incr nrows }
    dict set fields $n $v
  }
  if {[catch {ase::global_option_changes $SIM $st $fields} ch] || $ch ne {}} { lappend bad [list $p $ch] ; continue }
  set after $st
  foreach n $NAMES { set after [ase::state_option_set $after $n [dict get $fields $n]] }
  if {[ase::state_serialize $after] ne [ase::state_serialize $st]} { lappend bad [list $p serialize] ; continue }
  if {[ase::opt_deck_plan $SIM $after] ne [ase::opt_deck_plan $SIM $st]} { lappend bad [list $p plan] }
}
say "note: K4 read $nfiles state files of the tree; $nrows fields of the tab hold a stored value in them"
check_true {K4a the tree's state files were read (the row below counts something)} [expr {$nfiles > 0}]
check {K4 opened in the form and given back with OK untouched, every state of the tree keeps its options, its file and its deck lines} \
  $bad {}

} kerr]} { check {K0 section K ran to the end} "RAISED:$kerr" {} }


# ============================================================================
# SECTION R -- WHAT A FIELD SHOWS AGAINST WHAT A REAL RUN USES (every arm)
# One row per way an option can be set from outside the form. Each row sets the
# case up in a run folder and a home of its own, reads what the form shows for
# the twelve options with nothing input (a session with no window: the form's
# own proc, ase::ui::gopt_default), then STARTS THE SIMULATOR on the deck ASE-L
# renders for that state, in that run folder, as a run does, and reads the
# `option` listing at the end of the run. On each executable that is present.
# ============================================================================
set R_INIT "set num_threads=2\noption reltol=1e-5\noption method=gear\noption gmin=1e-10\noption itl1=300\n"
set R_PLAIN "set num_threads=2\n"
set R_NL "* r bench\nv1 in 0 pulse(0 1 1n 1n 1n 20n 50n)\nr1 in out 1k\nc1 out 0 1p\n"
set R_HOME0 $::env(HOME)
catch {set ::ase::sim_autosave 0}
# THE BENCH OF THESE ROWS IS A REAL CELL OF A LIBRARY OF THE SCRATCH (the last pass): the form
# reads a netlist only when its first line names the session's own schematic, as xschem writes it
set R_KEEP {}
foreach v {XSCHEM_LIBRARY_DEFS library_registry_defs_only XSCHEM_LIBRARY_PATH} {
  lappend R_KEEP $v [expr {[info exists ::$v] ? [list [set ::$v]] : {}}]
}
file mkdir [file join $scratch rL c1 schematic]
set R_SCH [file join $scratch rL c1 schematic c1.sch]
set f [open $R_SCH w] ; puts -nonewline $f "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n" ; close $f
set f [open [file join $scratch r_library.defs] w] ; puts $f "DEFINE L [file join $scratch rL]" ; close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch r_library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set R_SCH [file normalize [xschem cellview_path L/c1 schematic]]
## the schematic is older than every netlist these rows write
file mtime $R_SCH [expr {[clock seconds] - 3600}]
# the netlist of the case written anew: `mine` 1 as xschem writes it from this bench's sheet
proc r_netlist {body {mine 1}} {
  set f [open [file join $::R_RD c1.spice] w]
  puts -nonewline $f "** sch_path: [expr {$mine ? $::R_SCH : {/another/library/c1/schematic/c1.sch}}]\n$::R_NL$body.end\n"
  close $f
  ## each text has a time of its own, whatever second it is written in (the reader of the
  ## netlist keeps a text against the file's size and time)
  file mtime [file join $::R_RD c1.spice] [expr {[clock seconds] + [incr ::R_TICK]}]
}
set ::R_TICK 0
proc r_tip {key name} {
  set t [string map [list $::R_RD RUN [file join [file dirname $::R_RD] home] HOME $::R_EXE EXE] [ase::ui::gopt_tip_text $key $name]]
  ## issue 2322: with an executable that itself states a rule for the option (it answers
  ## `--features`), the tip holds one more line, `EXE states for <name>: <its sentence>.`.
  ## That line is taken out here, so that the rows of this section, which count the tip's
  ## lines, read the same lines on an executable with the switch and on one without;
  ## tests/headless/test_ase_global_unit_rule_2322.tcl holds the line itself.
  set out {}
  foreach l [split $t "\n"] {
    if {[string match "EXE states for $name: *" $l]} { continue }
    lappend out $l
  }
  return [join $out "\n"]
}
# the value of a listing or of a field in ONE spelling: 1e-05 and 1e-5 are one figure
proc r_norm {n v} {
  set w {} ; catch {set w [ase::backend::ngspice::option_default_word $n $v]}
  return [expr {$w eq {} ? [string tolower $v] : $w}]
}
# set one case up; answers the session key
proc r_case {tag exe regargs hometext rdtext nlopts stopts} {
  set d [file join $::scratch r1 $tag] ; set h [file join $d home] ; set rd [file join $d run]
  file mkdir $h $rd
  foreach {dir txt} [list $h $hometext $rd $rdtext] {
    if {$txt ne {}} { set f [open [file join $dir .spiceinit] w] ; puts -nonewline $f $txt ; close $f }
  }
  set ::R_RD $rd
  r_netlist $nlopts
  set ::env(HOME) $h
  catch {ase::sim_clear}
  ase::sim_register ngspice $exe {*}$regargs
  catch {ase::opt_defaults_forget}
  set st [dict create design [dict create lib L cell c1 view schematic] simulator ngspice rundir $rd \
            options $stopts analyses {{type op enabled 1} {type tran enabled 1 step 1n stop 100n}} \
            outputs {} temperature 27]
  set p [file join $d s.state] ; ase::state_save $p $st
  set key r1/$tag/state
  catch {dict unset ::ase::sessions $key}
  ase::session_open $key $p
  set ::R_RD $rd
  return $key
}
# what the form shows with nothing input, name by name (and with an input: the input)
proc r_fields {key} {
  array unset ::ase::ui::gopt $key,*
  if {[llength [info commands ::ase::ui::gopt_ask]]} {
    ase::ui::gopt_ask $key
  } else {
    set ::ase::ui::gopt($key,asked) [ase::opt_defaults_asked ngspice]
  }
  set out {}
  foreach n $::NAMES {
    set d [ase::ui::gopt_default $key $n]
    set v [expr {[dict exists $d runs] ? [dict get $d runs] : [dict get $d value]}]
    set in [string trim [ase::state_option_global [ase::session_state $key] $n]]
    if {$in ne {}} { set v $in }
    lappend out $n [r_norm $n $v]
  }
  return $out
}
# what a real run of the session's state uses, read from the listing at its end
proc r_run {exe key} {
  set st [ase::session_state $key] ; set rd $::R_RD
  set f [open [file join $rd c1.spice] r] ; set nl [read $f] ; close $f
  set deck [ase::backend::ngspice::render_deck $st $nl]
  set at [string last "\n.endc" $deck]
  set deck "[string range $deck 0 $at]echo R-LISTING-BEGIN\noption\necho R-LISTING-END\n[string range $deck [expr {$at + 1}] end]"
  set f [open [file join $rd c1_r.sp] w] ; puts -nonewline $f $deck ; close $f
  ase::predeck_deliver ngspice $st [ase::predeck_plan ngspice $st]
  set cmd [list $exe -b]
  foreach a [ase::run_safe_args [dict get [ase::sim_status ngspice] args]] { lappend cmd $a }
  if {[ase::sim_nospiceinit ngspice]} { lappend cmd -n }
  set save [pwd] ; cd $rd
  set rc [catch {exec timeout 120 {*}$cmd c1_r.sp < /dev/null 2>@1} out]
  cd $save
  set a [string last R-LISTING-BEGIN $out] ; set b [string last R-LISTING-END $out]
  if {$a < 0 || $b < $a} { return "NO-LISTING rc=$rc [string range $out end-200 end]" }
  set eff [ase::effective_parse_task [string range $out $a $b]]
  set res {}
  foreach n $::NAMES {
    set lbl $n
    catch {set lbl [dict get $::ase::backend::ngspice::effective_labels $n]}
    lappend res $n [expr {[dict exists $eff $lbl] ? [r_norm $n [dict get $eff $lbl]] : {?}}]
  }
  return $res
}
# a figure with a scale suffix as a number (2u is 2e-6); {} for what is no figure
proc r_num {v} {
  if {![regexp -nocase {^([-+]?(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:e[-+]?[0-9]+)?)(t|g|meg|k|mil|m|u|n|p|f|a)?$} $v -> m s]} { return {} }
  set k [dict get {{} 1 t 1e12 g 1e9 meg 1e6 k 1e3 mil 25.4e-6 m 1e-3 u 1e-6 n 1e-9 p 1e-12 f 1e-15 a 1e-18} [string tolower $s]]
  return [expr {$m * $k}]
}
# the names whose field differs from the run, with both figures: {} when the form is true
proc r_diff {fields run} {
  if {[llength $run] != [llength $fields]} { return [list run $run] }
  set bad {}
  foreach {n v} $fields {
    set r [dict get $run $n]
    set a [r_num $v] ; set b [r_num $r]
    if {$a ne {} && $b ne {}} {
      if {abs($a - $b) > 1e-9 * abs($b)} { lappend bad [list $n field $v run $r] }
    } elseif {$v ne $r} { lappend bad [list $n field $v run $r] }
  }
  return $bad
}
set R_OWN [list ps_ports_and_pins 1]
foreach {tag exe} [list stock /usr/bin/ngspice own [file join [test_real_home] .local bin ngspice]] {
  if {![file executable $exe] || [file isdirectory $exe]} {
    say "skip: R-$tag 1..22 -- no executable $exe, so no run of it was compared with the fields"
    continue
  }
  set ::R_EXE $exe ; set ::R_TAG $tag
  rcheck "R-$tag 1 the sheet's own text sets three options: the fields show what the run uses" {
    set k [r_case $::R_TAG-c $::R_EXE {} $::R_PLAIN {} ".options reltol=1e-5 method=gear itl4=40\n" {}]
    set f [r_fields $k]
    list [r_diff $f [r_run $::R_EXE $k]] [dict get $f reltol] [dict get $f method] [dict get $f itl4]
  } {{} 1e-5 gear 40}
  rcheck "R-$tag 2 a start-up file in the run folder sets four options: the fields show what the run uses" {
    set k [r_case $::R_TAG-b2 $::R_EXE {} $::R_PLAIN $::R_INIT {} {}]
    set f [r_fields $k]
    list [r_diff $f [r_run $::R_EXE $k]] [dict get $f reltol] [dict get $f method] [dict get $f gmin] [dict get $f itl1]
  } {{} 1e-5 gear 1e-10 300}
  rcheck "R-$tag 3 the home's start-up file sets them and the run folder holds a start-up file of its own: the run reads the run folder's, and so do the fields" {
    set k [r_case $::R_TAG-b3 $::R_EXE {} $::R_INIT $::R_PLAIN {} {}]
    set f [r_fields $k]
    list [r_diff $f [r_run $::R_EXE $k]] [dict get $f reltol] [dict get $f method] [dict get $f gmin] [dict get $f itl1]
  } {{} 0.001 trap 1e-12 100}
  rcheck "R-$tag 4 the simulator's entry skips start-up files and the home's file sets them: the run reads none, and so do the fields" {
    set k [r_case $::R_TAG-n $::R_EXE {-nospiceinit 1} $::R_INIT {} {} {}]
    set f [r_fields $k]
    list [ase::sim_nospiceinit ngspice] [r_diff $f [r_run $::R_EXE $k]] [dict get $f reltol] [dict get $f method]
  } {1 {} 0.001 trap}
  rcheck "R-$tag 5 the home's start-up file alone sets them: the fields show what the run uses, and the tip names the file and the simulator's own default" {
    set k [r_case $::R_TAG-b1 $::R_EXE {} $::R_INIT {} {} {}]
    set f [r_fields $k]
    set tip [lindex [split [ase::ui::gopt_tip_text $k reltol] "\n"] 0]
    set tip2 [lindex [split [ase::ui::gopt_tip_text $k reltol] "\n"] 1]
    list [r_diff $f [r_run $::R_EXE $k]] [dict get $f reltol] \
      [string map [list [file join $::scratch r1 $::R_TAG-b1 home] HOME $::R_EXE EXE] $tip] [string map [list $::R_EXE EXE] $tip2] \
      [lindex [split [ase::ui::gopt_tip_text $k abstol] "\n"] 0]
  } [list {} 1e-5 {EXE, started as a run of this session starts it, answers reltol 1e-5: the start-up file HOME/.spiceinit sets it, and a run of this session reads that file.} \
          {ngspice's own default is 0.001 (asked from EXE).} "This is the default of abstol: 1e-12 (asked from $exe)."]
  rcheck "R-$tag 6 ASE-L writes a start-up file of its own for this bench (it copies the home's): the fields show what the run uses" {
    set k [r_case $::R_TAG-own $::R_EXE {} $::R_INIT {} {} [list [dict create name [lindex $::R_OWN 0] value [lindex $::R_OWN 1]]]]
    set f [r_fields $k]
    set run [r_run $::R_EXE $k]
    set fh [open [file join $::R_RD .spiceinit] r] ; set first [gets $fh] ; close $fh
    list [r_diff $f $run] [dict get $f reltol] [dict get $f gmin] [string match {\* ASE-L pre-deck settings*} $first]
  } {{} 1e-5 1e-10 1}
  rcheck "R-$tag 7 the sheet's text and the home's start-up file both set reltol: the sheet's line is what the run uses and what the field shows" {
    set k [r_case $::R_TAG-cb1 $::R_EXE {} $::R_INIT {} ".OPTIONS RELTOL = 2e-5\n+ vntol=2u\n.subckt s1 a b\nr1 a b 1k\n.options abstol=5p\n.ends\n" {}]
    set f [r_fields $k]
    list [r_diff $f [r_run $::R_EXE $k]] [dict get $f reltol] [dict get $f vntol] [dict get $f abstol] [dict get $f gmin]
  } {{} 2e-5 2u 1e-12 1e-10}
  rcheck "R-$tag 8 a value input in the form AND the sheet's text: the run uses the input (the later of the two lines, as the tip says)" {
    set k [r_case $::R_TAG-in $::R_EXE {} $::R_PLAIN {} ".options reltol=1e-5 method=gear\n" {{name reltol value 1e-4}}]
    set f [r_fields $k]
    set run [r_run $::R_EXE $k]
    set st [ase::session_state $k] ; dict set st options {} ; ase::session_update $k $st
    set tip [split [ase::ui::gopt_tip_text $k reltol] "\n"]
    list [r_diff $f $run] [dict get $run reltol] [dict get $run method] \
      [string map [list [file join $::scratch r1 $::R_TAG-in run] RUN] [lindex $tip 0]] [string trim [lindex $tip 1]] [lindex $tip 2]
  } [list {} 0.0001 gear {The schematic's own text sets reltol to 1e-5, in the netlist RUN/c1.spice:} \
          {.options reltol=1e-5 method=gear} \
          {Nothing is input here. A value input here is written into the simulation deck after that line; of two such lines the simulator takes the later.}]
  rcheck "R-$tag 9 no ask starts the simulator in the run folder, writes there, or moves where netlists go" {
    set nd0 [expr {[info exists ::netlist_dir] ? $::netlist_dir : {<unset>}}]
    set k [r_case $::R_TAG-quiet $::R_EXE {} $::R_INIT $::R_INIT {} {}]
    set before [lsort [glob -nocomplain -directory $::R_RD -types {f d hidden} *]]
    lappend before {*}[lsort [glob -nocomplain -directory $::R_RD *]]
    set m0 [file mtime $::R_RD]
    r_fields $k
    set after [lsort [glob -nocomplain -directory $::R_RD -types {f d hidden} *]]
    lappend after {*}[lsort [glob -nocomplain -directory $::R_RD *]]
    list [expr {$after eq $before}] [expr {[file mtime $::R_RD] == $m0}] \
         [expr {[expr {[info exists ::netlist_dir] ? $::netlist_dir : {<unset>}}] eq $nd0}] [expr {[llength $before] > 0}]
  } {1 1 1 1}
  rcheck "R-$tag 9b a bench that names no run directory: a start-up file in the folder where netlists go is read and that folder is not moved; with netlists in the schematic's own folder it is not looked at" {
    set k [r_case $::R_TAG-nord $::R_EXE {} {} $::R_INIT {} {}]
    set st [ase::session_state $k] ; dict set st rundir {} ; ase::session_update $k $st
    set keep {}
    foreach v {netlist_dir local_netlist_dir} { lappend keep $v [expr {[info exists ::$v] ? [list [set ::$v]] : {}}] }
    set ::netlist_dir $::R_RD ; set ::local_netlist_dir 0
    set f [r_fields $k]
    set moved [expr {$::netlist_dir ne $::R_RD}]
    set ::local_netlist_dir 1
    set g [r_fields $k]
    foreach {v was} $keep { if {[llength $was]} { set ::$v [lindex $was 0] } else { unset -nocomplain ::$v } }
    list [expr {[r_num [dict get $f reltol]] == 1e-5}] [dict get $f method] $moved [expr {[r_num [dict get $g reltol]] == 1e-3}] [dict get $g method]
  } {1 gear 0 1 trap}

  rcheck "R-$tag 10 a global row and a row for the operating point of one option: the transient after it runs with the GLOBAL figure" {
    set k [r_case $::R_TAG-scoped $::R_EXE {} $::R_PLAIN {} {} {{name reltol value 1e-4} {name reltol value 1e-6 analysis op}}]
    set run [r_run $::R_EXE $k]
    dict get $run reltol
  } 0.0001

  ## THE LAST PASS (rulings L1, L2, L7): the form reads only THIS bench's current netlist, and
  ## the tip claims no more than was read
  rcheck "R-$tag 11 another cell of the same name wrote the netlist: its text is not read, the field shows what the run of THIS bench uses, the tip's last line says why" {
    set k [r_case $::R_TAG-other $::R_EXE {} $::R_PLAIN {} {} {}]
    r_netlist ".options method=gear reltol=1e-5\n" 0
    set f [r_fields $k]
    set tip [split [r_tip $k method] "\n"]
    r_netlist {}
    list [dict get $f method] [dict get $f reltol] [r_diff $f [r_run $::R_EXE $k]] [lindex $tip 0] [lindex $tip end]
  } [list trap 0.001 {} {This is the default of method: trap (asked from EXE).} \
          {The schematic's own text was not read: the netlist RUN/c1.spice is not this bench's (its first line names /another/library/c1/schematic/c1.sch). An .options line of this bench's schematic is used instead of this figure.}]
  rcheck "R-$tag 11b the schematic file of the session's design cannot be found: the netlist on disk is not read, and the tip's last line says that it cannot be told to be this bench's" {
    set k [r_case $::R_TAG-nodesign $::R_EXE {} $::R_PLAIN {} ".options reltol=1e-5\n" {}]
    set st [ase::session_state $k] ; dict set st design lib NoSuchLibrary ; ase::session_update $k $st
    set f [r_fields $k]
    list [ase::ui::design_path $k] [dict get $f reltol] [lindex [split [r_tip $k reltol] "\n"] end]
  } [list {} 0.001 {The schematic's own text was not read: the schematic file of this bench was not found, so the netlist RUN/c1.spice cannot be told to be this bench's. An .options line of the schematic is used instead of this figure.}]
  rcheck "R-$tag 11c netlists go into the schematic's own folder and the bench names no run directory: the tip's last line says that the folder is not looked in" {
    set k [r_case $::R_TAG-local $::R_EXE {} $::R_PLAIN {} ".options reltol=1e-5\n" {}]
    set st [ase::session_state $k] ; dict set st rundir {} ; ase::session_update $k $st
    set keep {}
    foreach v {netlist_dir local_netlist_dir} { lappend keep $v [expr {[info exists ::$v] ? [list [set ::$v]] : {}}] }
    set ::netlist_dir $::R_RD ; set ::local_netlist_dir 1
    set rc [catch { set f [r_fields $k] ; set last [lindex [split [r_tip $k reltol] "\n"] end] } e]
    foreach {v was} $keep { if {[llength $was]} { set ::$v [lindex $was 0] } else { unset -nocomplain ::$v } }
    list $rc [dict get $f reltol] $last
  } [list 0 0.001 {The schematic's own text was not read: netlists go into the schematic's own folder (local_netlist_dir), which this form does not look in. An .options line of the schematic is used instead of this figure.}]
  rcheck "R-$tag 12 the sheet was saved after its netlist was written: the netlist's text is not read and the tip says so; written anew, the field shows what the run then uses" {
    set k [r_case $::R_TAG-stale $::R_EXE {} $::R_PLAIN {} ".options reltol=1e-5\n" {}]
    set nl [file join $::R_RD c1.spice] ; set m0 [file mtime $::R_SCH]
    file mtime $::R_SCH [expr {[file mtime $nl] + 5}]
    set stale [ase::ui::netlist_stale $k]
    set f [r_fields $k]
    set tip [split [r_tip $k reltol] "\n"]
    r_netlist ".options reltol=3e-5\n"
    file mtime $::R_SCH $m0
    set g [r_fields $k]
    list $stale [dict get $f reltol] [lindex $tip 0] [lindex $tip end] [dict get $g reltol] [r_diff $g [r_run $::R_EXE $k]]
  } [list 1 0.001 {This is the default of reltol: 0.001 (asked from EXE).} \
          {The schematic's own text was not read: the netlist RUN/c1.spice may be older than the schematic (the schematic was saved or changed after the netlist was written). An .options line of the schematic is used instead of this figure.} \
          3e-5 {}]
  rcheck "R-$tag 13 an option line in a .control block of the netlist beside its .options line: the tip quotes both lines and claims no figure of a run (the run uses the command line's), with a value input too" {
    set k [r_case $::R_TAG-both $::R_EXE {} $::R_PLAIN {} ".options reltol=1e-5\n.control\noption reltol=7e-5\n.endc\n" {}]
    r_fields $k
    set tip [r_tip $k reltol]
    set run [r_run $::R_EXE $k]
    set st [ase::session_state $k] ; dict set st options {{name reltol value 1e-4}} ; ase::session_update $k $st
    set runin [r_run $::R_EXE $k]
    set st [ase::session_state $k] ; dict set st options {} ; ase::session_update $k $st
    list [dict get $run reltol] [dict get $runin reltol] [string match {*A run uses*} $tip] [string match {*the run*uses*} $tip] \
         [lrange [split $tip "\n"] 0 1] [lrange [split $tip "\n"] 4 6]
  } [list 7e-5 7e-5 0 0 [list {The schematic's own text sets reltol to 1e-5, in the netlist RUN/c1.spice:} {    .options reltol=1e-5}] \
          [list {A .control block of the netlist RUN/c1.spice names reltol:} {    option reltol=7e-5} \
                {The figure an analysis runs with depends on where that line stands among the analyses.}]]
  rcheck "R-$tag 13b an option line in a .control block alone: the field shows the default, and the tip quotes the line instead of a figure of the run" {
    set k [r_case $::R_TAG-ctl $::R_EXE {} $::R_PLAIN {} ".control\noption reltol=1e-5 method=gear\n.endc\n" {}]
    set f [r_fields $k]
    set run [r_run $::R_EXE $k]
    list [dict get $f reltol] [dict get $run reltol] [lrange [split [r_tip $k method] "\n"] 0 4]
  } [list 0.001 1e-5 [list {This is the default of method: trap (asked from EXE).} \
          {Nothing is input here, and nothing is written into the simulation deck for it.} \
          {A .control block of the netlist RUN/c1.spice names method:} {    option reltol=1e-5 method=gear} \
          {The figure an analysis runs with depends on where that line stands among the analyses.}]]
  rcheck "R-$tag 14 a row for one analysis and a start-up file that sets the option: the tip says what the executable answered and that the row exists, not what a run uses (the transient ran at the table's figure)" {
    set k [r_case $::R_TAG-scopedhome $::R_EXE {} $::R_INIT {} {} {{name reltol value 1e-6 analysis op}}]
    r_fields $k
    set tip [split [string map [list [file join $::scratch r1 $::R_TAG-scopedhome home] HOME] [r_tip $k reltol]] "\n"]
    list [dict get [r_run $::R_EXE $k] reltol] [string match {*A run uses*} [join $tip]] [lindex $tip 0] [lindex $tip end]
  } [list 0.001 0 {EXE, started as a run of this session starts it, answers reltol 1e-5: the start-up file HOME/.spiceinit sets it, and a run of this session reads that file.} \
          {On the tab `All options` reltol is also set for one analysis: op 1e-6.}]
  rcheck "R-$tag 15 a spice.rc in the run folder sets two options and the home's start-up file two others: the run reads the run folder's file alone, and so do the fields" {
    set k [r_case $::R_TAG-rc $::R_EXE {} "option gmin=1e-10\noption itl1=300\n" {} {} {}]
    set fh [open [file join $::R_RD spice.rc] w] ; puts $fh "option reltol=1e-5\noption method=gear" ; close $fh
    set f [r_fields $k]
    list [r_diff $f [r_run $::R_EXE $k]] [dict get $f reltol] [dict get $f method] [dict get $f gmin] [dict get $f itl1] \
         [lindex [split [r_tip $k reltol] "\n"] 0]
  } [list {} 1e-5 gear 1e-12 100 {EXE, started as a run of this session starts it, answers reltol 1e-5: the start-up file RUN/spice.rc sets it, and a run of this session reads that file.}]
  rcheck "R-$tag 16 the netlist includes a file that sets an option: the file is not read, and the tip of a default ends with the line that says so (a .lib line is not counted)" {
    set k [r_case $::R_TAG-inc $::R_EXE {} $::R_PLAIN {} ".include x.inc\n" {}]
    set fh [open [file join $::R_RD x.inc] w] ; puts $fh ".options reltol=1e-5" ; close $fh
    set f [r_fields $k]
    set run [r_run $::R_EXE $k]
    set last [lindex [split [r_tip $k reltol] "\n"] end]
    set fh [open [file join $::R_RD m.lib] w] ; puts $fh ".lib tt\n.endl" ; close $fh
    r_netlist ".lib m.lib tt\n"
    list [dict get $f reltol] [dict get $run reltol] $last [lindex [split [r_tip $k reltol] "\n"] end]
  } [list 0.001 1e-5 {An included file was not read (.include x.inc): what it sets is not shown here.} \
          {Nothing is input here, and nothing is written into the simulation deck for it.}]
  rcheck "R-$tag 17 the sheet's line sets an option by a parameter: the field shows the text, and the tip calls it the text it is" {
    set k [r_case $::R_TAG-param $::R_EXE {} $::R_PLAIN {} ".param rt=1e-5\n.options reltol={rt}\n" {}]
    r_fields $k
    list [dict get [ase::ui::gopt_default $k reltol] shown] [lindex [split [r_tip $k reltol] "\n"] 0] [dict get [r_run $::R_EXE $k] reltol]
  } [list "{rt}" {The schematic's own text sets reltol by the text {rt} (not a figure: what it comes to is the simulator's to work out), in the netlist RUN/c1.spice:} 1e-5]
  rcheck "R-$tag 18 where ASE-L writes the run folder's start-up file itself, the tip says so" {
    set k [r_case $::R_TAG-ours $::R_EXE {} $::R_INIT {} {} [list [dict create name [lindex $::R_OWN 0] value [lindex $::R_OWN 1]]]]
    set f [r_fields $k]
    list [r_diff $f [r_run $::R_EXE $k]] [string map [list [file join $::scratch r1 $::R_TAG-ours home] HOME] [lindex [split [r_tip $k reltol] "\n"] 0]]
  } [list {} {EXE, started as a run of this session starts it, answers reltol 1e-5: the start-up file RUN/.spiceinit sets it, and a run of this session reads that file. ASE-L writes that file itself at each run: a copy of the user's own start-up file, where there is one, and then the START-UP FILE options of this state.}]
  ## THE FINAL PASS (rulings M1, M4): the reader's two cases, the netlist with no first line, the
  ## file written again in the same second
  rcheck "R-$tag 20 the home's start-up file sets reltol and the netlist may be older than the sheet, whose text now sets another figure: the tip says what the executable answered, never what a run uses (the run of the sheet netlisted anew used the sheet's figure)" {
    set k [r_case $::R_TAG-stalesu $::R_EXE {} $::R_INIT {} {} {}]
    set nl [file join $::R_RD c1.spice] ; set m0 [file mtime $::R_SCH]
    file mtime $::R_SCH [expr {[file mtime $nl] + 5}]
    r_fields $k
    set tip [split [r_tip $k reltol] "\n"]
    r_netlist ".options reltol=3e-5\n"
    file mtime $::R_SCH $m0
    list [regexp -nocase {run\s+uses} [join $tip]] [lindex $tip 0] [string match {*may be older than the schematic*} [lindex $tip end]] [dict get [r_run $::R_EXE $k] reltol]
  } [list 0 {EXE, started as a run of this session starts it, answers reltol 1e-5: the start-up file HOME/.spiceinit sets it, and a run of this session reads that file.} 1 3e-5]
  rcheck "R-$tag 21 the same start-up file and a netlist that includes a file which sets reltol: the tip says what the executable answered, never what a run uses (the run used the included file's figure)" {
    set k [r_case $::R_TAG-incsu $::R_EXE {} $::R_INIT {} ".include x.inc\n" {}]
    set fh [open [file join $::R_RD x.inc] w] ; puts $fh ".options reltol=3e-5" ; close $fh
    r_fields $k
    set tip [split [r_tip $k reltol] "\n"]
    list [regexp -nocase {run\s+uses} [join $tip]] [lindex $tip 0] [lindex $tip end] [dict get [r_run $::R_EXE $k] reltol]
  } [list 0 {EXE, started as a run of this session starts it, answers reltol 1e-5: the start-up file HOME/.spiceinit sets it, and a run of this session reads that file.} \
          {An included file was not read (.include x.inc): what it sets is not shown here.} 3e-5]
  rcheck "R-$tag 11d a netlist whose first line names no schematic: its text is not read, and the tip's last line says that and no more (such a netlist may be this bench's own)" {
    set k [r_case $::R_TAG-noline $::R_EXE {} $::R_PLAIN {} {} {}]
    set fh [open [file join $::R_RD c1.spice] w] ; puts -nonewline $fh "$::R_NL.options reltol=1e-5\n.end\n" ; close $fh
    set f [r_fields $k]
    set last [lindex [split [r_tip $k reltol] "\n"] end]
    list [dict get $f reltol] $last [string match {*is not this bench's*} $last]
  } [list 0.001 {The netlist RUN/c1.spice was not read: its first line names no schematic. An .options line of this bench's schematic is used instead of this figure.} 0]
  rcheck "R-$tag 22 the netlist written again with the same size and the same time: the tip quotes the line that is in the file now (a text read from a file written a moment ago is not kept as the file's); a file whose time is well past keeps the text read first" {
    set k [r_case $::R_TAG-young $::R_EXE {} $::R_PLAIN {} ".options reltol=1e-3\n" {}]
    set nl [file join $::R_RD c1.spice] ; set t [file mtime $nl]
    r_fields $k
    set a [string trim [lindex [split [r_tip $k reltol] "\n"] 1]]
    r_netlist ".options reltol=1e-5\n" ; file mtime $nl $t
    set same [expr {[file mtime $nl] == $t}]
    set b [string trim [lindex [split [r_tip $k reltol] "\n"] 1]]
    set old [expr {[clock seconds] - 100}]
    r_netlist ".options reltol=2e-3\n" ; file mtime $nl $old
    set c [string trim [lindex [split [r_tip $k reltol] "\n"] 1]]
    r_netlist ".options reltol=4e-3\n" ; file mtime $nl $old
    list $a $same $b $c [string trim [lindex [split [r_tip $k reltol] "\n"] 1]]
  } {{.options reltol=1e-3} 1 {.options reltol=1e-5} {.options reltol=2e-3} {.options reltol=2e-3}}
  rcheck "R-$tag 19 the netlist is parsed once for the twelve fields and a tip, not once for each" {
    set k [r_case $::R_TAG-once $::R_EXE {} $::R_PLAIN {} ".options reltol=1e-5\n" {}]
    set ::r_parses 0
    rename ::ase::opt_netlist_sets ::ase::opt_netlist_sets_r
    proc ::ase::opt_netlist_sets {args} { incr ::r_parses ; return [uplevel 1 [linsert $args 0 ::ase::opt_netlist_sets_r]] }
    set rc [catch { set f [r_fields $k] ; r_tip $k reltol ; r_tip $k gmin } e]
    rename ::ase::opt_netlist_sets {} ; rename ::ase::opt_netlist_sets_r ::ase::opt_netlist_sets
    list $rc $::r_parses [dict get $f reltol]
  } {0 1 1e-5}
}
set ::env(HOME) $R_HOME0
foreach {v was} $R_KEEP { if {[llength $was]} { set ::$v [lindex $was 0] } else { unset -nocomplain ::$v } }
catch {ase::sim_clear}
catch {ase::opt_defaults_forget}

# ============================================================================
# SECTION S -- THE DOOR, THE CHECK AND THE DECK BESIDE THE FIRST ROAD (every arm)
# ============================================================================
## what the Command window is told, by a stand-in that says nothing itself
set ::said {}
rename ::ase::echo ::ase::echo_2283
proc ::ase::echo {msg {tag {}}} { lappend ::said [list $msg $tag] ; return 1 }
proc said_since {n} { return [lrange $::said $n end] }
## what is written to standard error while a row runs (a refusal, where no display is): a
## transformation on the channel itself keeps the bytes and lets none through
set ::errgot {}
proc errcap {cmd handle args} {
  switch -exact -- $cmd {
    initialize { return {initialize finalize write} }
    write      { append ::errgot [lindex $args 0] ; return {} }
  }
  return
}
set SK s2283/door/state
catch {dict unset ::ase::sessions $SK}
ase::state_save [file join $scratch door.state] [s_state {{name units value degrees}}]
ase::session_open $SK [file join $scratch door.state]
proc sopts {} { return [ase::state_get [ase::session_state $::SK] options] }
proc sset {rows} { set st [ase::session_state $::SK] ; dict set st options $rows ; ase::session_update $::SK $st }

## the deck after the block of an analysis that set an option for itself
proc s_deck_lines {rows} {
  set st [dict create design [dict create lib L cell c1 view schematic] simulator ngspice \
            rundir [file join $::scratch sdeck] options $rows \
            analyses {{type op enabled 1} {type tran enabled 1 step 1n stop 100n}} outputs {} temperature 27]
  file mkdir [file join $::scratch sdeck]
  set out {}
  foreach l [split [ase::backend::ngspice::render_deck $st "* t\nr1 a 0 1k\nv1 a 0 1\n.end\n"] "\n"] {
    set l [string trim $l]
    if {[regexp {^(\.options? reltol|option reltol|op$|tran )} $l]} { lappend out $l }
  }
  return $out
}
rcheck {S1 after the block of an analysis that set an option, the deck puts it back to the GLOBAL row's value where the state holds one} {
  s_deck_lines {{name reltol value 1e-4} {name reltol value 1e-6 analysis op}}
} {{.options reltol=1e-4} {option reltol=1e-6} op {option reltol=1e-4} {tran 1n 100n}}
rcheck {S2 and to the option table's figure where it holds none, as before} {
  s_deck_lines {{name reltol value 1e-6 analysis op}}
} {{option reltol=1e-6} op {option reltol=1e-3} {tran 1n 100n}}

## the door refuses what the form refuses
rcheck {S3 an unknown session: one sentence, nothing raised, {} answered} {
  set n [llength $::said]
  list [ase::ui::set_sim_option no/such/session reltol 1e-4] [said_since $n]
} {{} {{{ase: no ASE-L session is open under 'no/such/session'; the option was not set.} error}}}
rcheck {S4 a name that is no plain word: one sentence, nothing written, the session not changed; a plain word outside the simulator's table is taken, as the list takes it} {
  set n [llength $::said] ; set d0 [ase::session_dirty $::SK]
  set a [list [ase::ui::set_sim_option $::SK {no such} 5] [ase::ui::set_sim_option $::SK {1; exit} 5] [ase::ui::set_sim_option $::SK {} 5] [sopts] \
       [expr {[ase::session_dirty $::SK] == $d0}] [llength [said_since $n]] [lindex [said_since $n] 0 0]]
  lappend a [ase::ui::set_sim_option $::SK myfork_opt 5] [sopts]
  ase::ui::set_sim_option $::SK myfork_opt {}
  set a
} {{} {} {} {{name units value degrees}} 1 3 {ase: an option's name is one word of letters, digits and underscores, not 'no such'; nothing was set.} 5 {{name units value degrees} {name myfork_opt value 5}}}
rcheck {S5 a value the field of the option does not take: one sentence each, nothing written} {
  set n [llength $::said] ; set out {}
  foreach v {banana {1; exit} -1e-3 0 1e400} { lappend out [ase::ui::set_sim_option $::SK reltol $v] }
  lappend out [ase::ui::set_sim_option $::SK maxord 7] [ase::ui::set_sim_option $::SK METHOD euler]
  list $out [sopts] [llength [said_since $n]] [lindex [said_since $n] 0 0] [lindex [said_since $n] 5 0]
} [list {{} {} {} {} {} {} {}} {{name units value degrees}} 7 \
        {ase: reltol takes a number (for example 1e-4), not 'banana'; nothing was set.} \
        {ase: maxord takes a whole number from 1 to 6, not '7'; nothing was set.}]
rcheck {S6 what the door took and a run takes is still taken: a name in capitals, an option outside the tab with any value, a row of an unknown name taken out} {
  set n [llength $::said]
  set a [ase::ui::set_sim_option $::SK RELTOL 2e-4]
  set b [ase::ui::set_sim_option $::SK xmu 0.4]
  sset [linsert [sopts] end {name myopt value 3}]
  set c [ase::ui::set_sim_option $::SK myopt {}]
  list $a $b $c [sopts] [said_since $n]
} {2e-4 0.4 {} {{name units value degrees} {name RELTOL value 2e-4} {name xmu value 0.4}} {}}

## the door's words for the list: a row added, a row edited, a row taken out
rcheck {S7 a row added as the list's editor stores it: for one analysis, and a flag with an empty value} {
  sset {{name reltol value 1e-4}}
  list [ase::ui::set_sim_option $::SK reltol 1e-6 add analysis tran] [ase::ui::set_sim_option $::SK klu {} add] [sopts]
} {1e-6 {} {{name reltol value 1e-4} {name reltol value 1e-6 analysis tran} {name klu value {}}}}
rcheck {S8 the row at one place edited: its value, its name, its other keys kept; the other row of the name is not touched} {
  list [ase::ui::set_sim_option $::SK reltol 1e-7 row 1 reltol] [ase::ui::set_sim_option $::SK vntol 2u row 2 klu] [sopts]
} {1e-7 2u {{name reltol value 1e-4} {name reltol value 1e-7 analysis tran} {name vntol value 2u}}}
rcheck {S9 a place that holds another name than the line says, or no row: one sentence, nothing written} {
  set n [llength $::said] ; set before [sopts]
  list [ase::ui::set_sim_option $::SK gmin 1e-10 row 0 gmin] [ase::ui::set_sim_option $::SK reltol {} delete 2] \
       [ase::ui::set_sim_option $::SK reltol {} delete 9] [ase::ui::set_sim_option $::SK reltol 1 sideways] \
       [expr {[sopts] eq $before}] [llength [said_since $n]] [lindex [said_since $n] 0 0]
} {{} {} {} {} 1 4 {ase: the options of this session hold no row 'gmin' at place 0 (the list changed since); nothing was written.}}
rcheck {S10 a row taken out by its place and name; the three-word line still means the GLOBAL row} {
  list [ase::ui::set_sim_option $::SK reltol {} delete 1] [sopts] \
       [ase::ui::set_sim_option $::SK reltol 3e-4] [ase::ui::set_sim_option $::SK vntol {}] [sopts]
} {{} {{name reltol value 1e-4} {name vntol value 2u}} 3e-4 {} {{name reltol value 3e-4}}}

## the check: what is no setting, and what a run takes (measured on both executables)
rcheck {S11 method takes trapezoidal too, in any case} {
  list [ase::global_option_check ngspice method trapezoidal] [ase::global_option_check ngspice method TRAPEZOIDAL] \
       [ase::global_option_check ngspice method Trapezoidal]
} {{} {} {}}
rcheck {S12 a figure that is no setting is refused, with the sentence that says what the option takes} {
  set out {}
  foreach {n v} {reltol 0 reltol -1e-3 reltol 1e400 abstol -1 vntol -1u trtol 0 trtol -1 maxord 0 maxord 7} {
    lappend out [ase::global_option_check ngspice $n $v]
  }
  set out
} [list {ase: reltol takes a number above 0, not '0'} {ase: reltol takes a number above 0, not '-1e-3'} \
        {ase: reltol takes a number (for example 1e-4), not '1e400'} {ase: abstol takes a number of 0 or more, not '-1'} \
        {ase: vntol takes a number of 0 or more, not '-1u'} {ase: trtol takes a number above 0, not '0'} \
        {ase: trtol takes a number above 0, not '-1'} {ase: maxord takes a whole number from 1 to 6, not '0'} \
        {ase: maxord takes a whole number from 1 to 6, not '7'}]
rcheck {S13 and nothing a run takes and uses is refused: zero for abstol, vntol, chgtol and gmin, the ends of maxord, zero for the limits and the steppings} {
  set bad {}
  foreach {n v} {abstol 0 vntol 0 chgtol 0 gmin 0 gmin -1e-12 maxord 1 maxord 6 itl1 0 itl4 0 gminsteps 0 srcsteps 0 reltol 1e-9 trtol 0.5} {
    if {[ase::global_option_check ngspice $n $v] ne {}} { lappend bad [list $n $v] }
  }
  set bad
} {}

## the tip where no executable is there to ask
rcheck {S14 with no simulator found the tip is a whole sentence} {
  array unset ::ase::ui::gopt $::SK,*
  set ::ase::ui::gopt($::SK,asked) [dict create known 0 exe {} values {}]
  lindex [split [ase::ui::gopt_tip_text $::SK reltol] "\n"] 0
} {This is the default of reltol: 1e-3, ngspice's documented default (no ngspice executable was found to ask).}
rcheck {S15 an executable that answered, with a listing that lacks one option: the tip says that, not that it could not be asked} {
  array unset ::ase::ui::gopt $::SK,*
  set ::ase::ui::gopt($::SK,asked) [dict create known 1 exe /x/sim values {abstol 1e-12}]
  lindex [split [ase::ui::gopt_tip_text $::SK reltol] "\n"] 0
} {This is the default of reltol: 1e-3, ngspice's documented default (the listing of /x/sim does not give this option).}
## THE LAST PASS: one rule for the door, the list's editor and the check (ruling L6)
rcheck {S16 the door's words for the list refuse what the three-word line refuses: a name that is no plain word, and for an option of the tab a value its field does not take} {
  sset {{name reltol value 1e-4}}
  set n [llength $::said]
  list [ase::ui::set_sim_option $::SK {a b} 1 add] [ase::ui::set_sim_option $::SK reltol 0 add] [ase::ui::set_sim_option $::SK reltol 0 add analysis tran] \
       [ase::ui::set_sim_option $::SK reltol banana row 0 reltol] [ase::ui::set_sim_option $::SK {x y} 1e-5 row 0 reltol] [sopts] [llength [said_since $n]] \
       [lindex [said_since $n] 1 0]
} {{} {} {} {} {} {{name reltol value 1e-4}} 5 {ase: reltol takes a number above 0, not '0'; nothing was set.}}
rcheck {S17 the check reads a figure one way: a leading zero is no octal number, 1e300 is a number, an integer with leading zeros is its figure} {
  set out {}
  foreach {n v} {reltol 09 trtol 08 reltol 08e-4 reltol 1e300 maxord 0000000002 itl1 0300 maxord 08 reltol 1e400} {
    lappend out [expr {[ase::global_option_check ngspice $n $v] eq {}}]
  }
  set out
} {1 1 1 1 1 1 0 0}
rcheck {S18 of two rows of one name the edit goes into the row that was picked or nowhere: the door's proof holds the value the row had} {
  sset {{name gmin value 1e-11} {name gmin value 1e-10}}
  set n [llength $::said]
  list [ase::ui::set_sim_option $::SK gmin 5e-11 row 1 gmin 1e-11] [sopts] [lindex [said_since $n] 0 0] \
       [ase::ui::set_sim_option $::SK gmin 5e-11 row 0 gmin 1e-11] [sopts] [ase::ui::set_sim_option $::SK gmin 6e-11 row 1 gmin] [sopts]
} {{} {{name gmin value 1e-11} {name gmin value 1e-10}} {ase: the options of this session hold no row 'gmin' at place 1 (the list changed since); nothing was written.} 5e-11 {{name gmin value 5e-11} {name gmin value 1e-10}} 6e-11 {{name gmin value 5e-11} {name gmin value 6e-11}}}
rcheck {S19 the one rule is one proc: what the list's editor asks is what the door asks} {
  set out {}
  foreach {n v} {reltol 0 {a b} 1 myfork_opt 3 reltol 1e-4 klu {}} {
    lappend out [expr {[ase::ui::simopt_row_check $::SK $n $v] eq [ase::opt_row_refusal ngspice $n $v]}] [expr {[ase::opt_row_refusal ngspice $n $v] eq {}}]
  }
  set out
} {1 0 1 0 1 1 1 1 1 1}
## THE FINAL PASS (ruling M2): the list goes on taking an expression for one of the twelve
rcheck {S21 the door's words for the list take a value in braces or in quotes for an option of the tab, as before the item; a bare word that is no figure and a lone brace are still refused} {
  sset {{name reltol value 1e-4}}
  set n [llength $::said]
  list [ase::ui::set_sim_option $::SK reltol "{rt}" add analysis tran] [ase::ui::set_sim_option $::SK abstol 'at*2' add] \
       [ase::ui::set_sim_option $::SK reltol "{2*rt}" row 0 reltol 1e-4] [ase::ui::set_sim_option $::SK reltol banana add] \
       [ase::ui::set_sim_option $::SK reltol [format %c 123] add] [sopts] [llength [said_since $n]] [lindex [said_since $n] 0 0]
} [list "{rt}" 'at*2' "{2*rt}" {} {} [list [dict create name reltol value "{2*rt}"] [dict create name reltol value "{rt}" analysis tran] [dict create name abstol value 'at*2']] \
        2 {ase: reltol takes a number (for example 1e-4), not 'banana'; nothing was set.}]
rcheck {S22 the `Global` tab's own line and its check take a figure only, as they did; the list's check takes the expression and refuses the bare word} {
  sset {}
  set n [llength $::said]
  list [ase::ui::set_sim_option $::SK reltol "{rt}"] [sopts] [lindex [said_since $n] 0 0] \
       [expr {[ase::global_option_check ngspice reltol "{rt}"] ne {}}] [ase::ui::simopt_row_check $::SK reltol "{rt}"] \
       [ase::ui::simopt_row_check $::SK reltol banana] [expr {[ase::opt_row_refusal ngspice reltol "{rt}"] ne {}}]
} [list {} {} {ase: reltol takes a number (for example 1e-4), not '{rt}'; nothing was set.} 1 {} {ase: reltol takes a number (for example 1e-4), not 'banana'} 1]
rcheck {S23 the deck holds such a row as the text it is} {
  lindex [s_deck_lines [list [dict create name reltol value "{rt}"]]] 0
} {.options reltol={rt}}
## THE FINAL PASS (ruling M1): NO SENTENCE OF THE FORM SAYS WHAT A RUN USES. The tip's own proc
## is run over every answer its reader can give (which executable was asked and how, a start-up
## file, ASE-L's own, the sheet's text as a figure and as an expression, a command line, an
## included file, each reason the netlist was not read, an input or none, a row for one analysis)
rcheck {T1 no sentence the form can say holds the words `run uses`: every tip its proc makes over the answers of its reader, and both lines over the fields} {
  rename ::ase::ui::gopt_default ::ase::ui::gopt_default_t1
  rename ::ase::ui::gopt_value ::ase::ui::gopt_value_t1
  proc ::ase::ui::gopt_default {key name} { return $::T1_D }
  proc ::ase::ui::gopt_value {key name} { return $::T1_IN }
  set tips [dict create] ; set n 0
  set rc [catch {
    foreach per {{} {{name reltol value 1e-6 analysis op}}} {
      sset $per
      foreach {src unasked exe answered} {asked 0 /x/sim 1  startup 0 /x/sim 1  run 0 /x/sim 1  documented 1 {} 0  documented 0 {} 0
                                          documented 0 /x/sim 1  documented 0 /x/sim 0  none 0 {} 0} {
        foreach ours {0 1} {
          foreach sheet [list {} [list 1e-5 {.options reltol=1e-5} /r/c1.spice] [list "{rt}" {.options reltol={rt}} /r/c1.spice]] {
            foreach ctl {{} {{option reltol=7e-5}}} {
              foreach inc {{} {{.include a.inc} {.include b.inc}}} {
                foreach {why names} {{} {} none {} other {} other /o/c1.sch nodesign {} stale {} local {}} {
                  foreach ::T1_IN {{} 1e-4} {
                    set ::T1_D [dict create value 1e-5 exe $exe own 0.001 from /h/.spiceinit source $src ours $ours \
                      unasked $unasked answered $answered sheetread [expr {$why eq {}}] sheetwhy $why sheetfile /r/c1.spice \
                      sheetnames $names ctl $ctl inc $inc sheet $sheet runs 1e-5 short {} rule {A rule of the simulator.} shown 1e-5]
                    dict set tips [ase::ui::gopt_tip_text $::SK reltol] 1 ; incr n
                  }
                }
              }
            }
          }
        }
      }
    }
  } e]
  rename ::ase::ui::gopt_default {} ; rename ::ase::ui::gopt_default_t1 ::ase::ui::gopt_default
  rename ::ase::ui::gopt_value {} ; rename ::ase::ui::gopt_value_t1 ::ase::ui::gopt_value
  sset {}
  set bad 0 ; set neutral 0
  foreach t [dict keys $tips] {
    if {[regexp -nocase {runs?\s+(then\s+)?uses?\M} $t]} { incr bad }
    if {[string match {*/x/sim, started as a run of this session starts it, answers*} $t]} { incr neutral }
  }
  set hints [list [ase::ui::gopt_hint $::SK]]
  rename ::ase::ui::gopt_names ::ase::ui::gopt_names_t1
  proc ::ase::ui::gopt_names {key} { return {} }
  lappend hints [ase::ui::gopt_hint $::SK]
  rename ::ase::ui::gopt_names {} ; rename ::ase::ui::gopt_names_t1 ::ase::ui::gopt_names
  list [expr {$rc ? $e : 0}] [expr {$n > 1000}] [expr {[dict size $tips] > 100}] $bad [expr {$neutral > 0}] \
       [regexp -nocase {runs?\s+(then\s+)?uses?\M} [join $hints]] [expr {[lindex $hints 0] ne [lindex $hints 1]}]
} {0 1 1 0 1 0 1}
## with no display the refusal is said on standard error (ruling L5)
if {![info exists ::has_x]} {
  rcheck {S20 with no display each refusal of the door is one line on standard error, in the words the Command window gets, and {} is answered} {
    sset {{name reltol value 1e-4}}
    set n [llength $::said] ; set ::errgot {}
    chan push stderr errcap
    set rc [catch {
      list [ase::ui::set_sim_option $::SK reltol 0] [ase::ui::set_sim_option $::SK {no such} 5] [ase::ui::set_sim_option no/such/key reltol 1e-4] \
           [ase::ui::set_sim_option $::SK reltol 2e-4]
    } a]
    chan pop stderr
    set c {} ; foreach r [said_since $n] { lappend c [lindex $r 0] }
    set lines [split [string trimright $::errgot "\n"] "\n"]
    list $a $lines [expr {$lines eq $c}] [sopts]
  } {{{} {} {} 2e-4} {{ase: reltol takes a number above 0, not '0'; nothing was set.} {ase: an option's name is one word of letters, digits and underscores, not 'no such'; nothing was set.} {ase: no ASE-L session is open under 'no/such/key'; the option was not set.}} 1 {{name reltol value 2e-4}}}
} else {
  say "skip: S20 -- this arm has a display: the door's refusal goes to the Command window (the row runs with --nogui)"
}
array unset ::ase::ui::gopt $SK,*
catch {dict unset ::ase::sessions $SK}
rename ::ase::echo {}
rename ::ase::echo_2283 ::ase::echo

# ============================================================================
# SECTION U -- THE FORM (needs an X connection)
# ============================================================================
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  say "skip: U1..U41 L1..L3 VA0..VA15 VB1..VB5 VC1 VC2 VD1..VD7 VE1 VF1..VF4 VG1..VG5 -- the form needs a display (this arm has none)"
} else {
if {[catch {

## a background error of a gesture is a red row, not a box nobody answers
set ::bgerrs {}
set oldbg [interp bgerror {}]
interp bgerror {} [list apply {{msg opts} { lappend ::bgerrs $msg }}]

set sch_text "v {xschem version=3.4.8 file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
file mkdir [file join $scratch aselib gopt_ui schematic]
set f [open [file join $scratch aselib gopt_ui schematic gopt_ui.sch] w]
puts -nonewline $f $sch_text
close $f
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE aselib [file join $scratch aselib]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
library_new_view aselib gopt_ui ngspice_state1 ngspice_state1
set ukey [ase::session_key aselib gopt_ui ngspice_state1]
check_true {U1 the fixture bench opens} [ase::open_state aselib gopt_ui ngspice_state1]
settle
set top [ase::ui::window_for $ukey]
set W $top.simopt
set PAL [ase::palette]
proc opts {} { return [ase::state_get [ase::session_state $::ukey] options] }
## the sentence of a load, where the code under test says it: on the line both tabs share, or
## (the code before the last pass, which had no such line) under the fields of `Global`
proc said_line {} { return [expr {[winfo exists $::W.said] ? [$::W.said cget -text] : [$::W.gl.msg cget -text]}] }
proc setopts {rows} { set st [ase::session_state $::ukey] ; dict set st options $rows ; ase::session_update $::ukey $st ; settle }
proc open_form {} { catch {destroy $::W} ; $::top.mb.sim invoke "Options…" ; settle }
# issue 2322: with an executable that itself states a rule for an option (it answers
# `--features`), the tip holds one more line, `<executable> states for <name>: <its sentence>.`.
# `tip_less` is the tip without that line, for the rows that count the tip's lines on whatever
# ngspice the machine has; tests/headless/test_ase_global_unit_rule_2322.tcl holds the line.
proc tip_less {name} {
  set out {}
  foreach l [split [ase::ui::gopt_tip_text $::ukey $name] "\n"] {
    if {[string match "* states for $name: *" $l] && ![string match {The * analysis *} $l]} { continue }
    lappend out $l
  }
  return [join $out "\n"]
}
proc E {n} { return $::W.gl.e_$n }
# the look of a field: {what it shows, grey or ink, italic or roman, read-only or normal, the input}
proc look {n} {
  set e [E $n]
  set fg [$e cget -foreground]
  set col [expr {$fg eq [dict get $::PAL disabledfg] ? {grey} : ($fg eq [dict get $::PAL fieldfg] ? {ink} : $fg)}]
  return [list [$e get] $col [font actual [$e cget -font] -slant] [$e cget -state] [ase::ui::gopt_value $::ukey $n]]
}
proc keys_into {e keys} {
  focus -force $e
  if {![wait_for [list expr "\[focus\] eq {$e}"] 3000]} { say "note: the keyboard did not reach $e (it is at [focus])" }
  foreach k $keys {
    event generate $e <KeyPress-$k> ; update
    if {![winfo exists $e]} { break }     ;# Return or Escape closed the form
    event generate $e <KeyRelease-$k> ; update
  }
}
proc shown {n} { return [dict get [ase::ui::gopt_default $::ukey $n] shown] }
# the same with no netlist looked at: the default of the executable, with its rule
proc shown_plain {n} { return [dict get [ase::opt_default_for ngspice $n $::ase::ui::gopt($::ukey,asked)] shown] }

setopts {}
set ser0 [ase::state_serialize [ase::session_state $ukey]]
open_form
check_true {U2 Simulation > Options opens the form at the path it had} [winfo exists $W]
check {U3 the first tab is `Global`, the second holds what the form was; `Global` is in front} \
  [list [$W.tabs.g cget -text] [$W.tabs.a cget -text] [winfo ismapped $W.gl] [winfo ismapped $W.sheet] \
        [winfo ismapped $W.tv]] {Global {All options} 1 0 0}
check {U4 one row per option of the table, in its order, each with its name, a field and a line of meaning} \
  [s_ans apply {{} {
     set out {} ; set last 0 ; set bad {}
     foreach n $::NAMES {
       foreach p [list $::W.gl.l_$n $::W.gl.e_$n $::W.gl.d_$n] { if {![winfo exists $p]} { lappend bad $p } }
       set r [dict get [grid info $::W.gl.e_$n] -row]
       if {$r <= $last} { lappend bad [list $n row $r] }
       set last $r
       if {[string length [$::W.gl.d_$n cget -text]] < 12} { lappend bad [list $n help] }
     }
     return $bad }}] {}
check {U5 a unit is said beside the name where the value has one} \
  [list [$W.gl.l_abstol cget -text] [$W.gl.l_reltol cget -text] [$W.gl.l_gmin cget -text]] \
  {{abstol (A)} reltol {gmin (S)}}
check {U6 the form has OK and Cancel} \
  [list [$W.btns.proceed cget -text] [$W.btns.close cget -text]] {OK Cancel}

## the suggestion look
set asked [ase::opt_defaults_asked $SIM]
say "note: U the executable in force is [dict get $asked exe] (known [dict get $asked known])"
check {U7 with nothing input a field shows the default: grey, italic, read-only to the editing keys, and it is no input} \
  [list [look reltol] [look method]] \
  [list [list [shown reltol] grey italic readonly {}] [list [shown method] grey italic readonly {}]]
check {U8 what it shows is the answer of the ONE proc that knows defaults} \
  [s_ans apply {{} {
     set bad {}
     foreach n $::NAMES {
       set d [ase::opt_default_for ngspice $n]
       if {[[E $n] get] ne [dict get $d shown] || [dict get $d shown] eq {}} { lappend bad [list $n [[E $n] get] [dict get $d shown]] }
     }
     return $bad }}] {}
check {U9 trtol and itl4 show their rule in the field, not a bare figure} \
  [list [regexp {\(1 with a code model\)$} [[E trtol] get]] [regexp {\(runs as 100\)$} [[E itl4] get]]] {1 1}

## the typed look
keys_into [E reltol] {1 e minus 4}
check {U10 the first key starts from an empty field, and what is typed shows in the entry's own colour and font} \
  [look reltol] {1e-4 ink roman normal 1e-4}
keys_into [E reltol] {BackSpace BackSpace BackSpace BackSpace}
check {U11 emptied again, the field shows the default again, in the suggestion look} \
  [look reltol] [list [shown reltol] grey italic readonly {}]
keys_into [E reltol] {BackSpace Delete}
check {U12 an editing key on a field that shows the default changes nothing of it} \
  [look reltol] [list [shown reltol] grey italic readonly {}]
event generate [E gmin] <Button-1> -x 6 -y 6 ; settle
check {U13 a click on a field that shows the default starts from an empty field} \
  [look gmin] {{} ink roman normal {}}
clipboard clear ; clipboard append 2e-3
event generate [E maxord] <<Paste>> ; settle
check {U13b a paste into a field that shows the default starts from an empty field too} \
  [look maxord] {2e-3 ink roman normal 2e-3}
keys_into [E maxord] {BackSpace BackSpace BackSpace BackSpace}
focus -force [E reltol] ; wait_for [list expr "\[focus\] eq {[E reltol]}"] 3000
check {U14 and left with nothing typed it shows the default again} \
  [look gmin] [list [shown gmin] grey italic readonly {}]

## the colour walk every state change ends in
keys_into [E vntol] {2 e minus 6}
ase::ui::apply_theme $top ; settle
check {U15 the colour walk of the window leaves a default grey and italic, and an input as it was} \
  [list [look reltol] [look vntol]] \
  [list [list [shown reltol] grey italic readonly {}] {2e-6 ink roman normal 2e-6}]

## the tool-tip
## (the fixture bench has no netlist on disk: the tip of a field with nothing input ends
## with the line that says so; the rows of section R read a tip with a netlist at hand)
set NOSHEET "\nThe schematic's own text was not read (no netlist of this bench is on disk): an .options line there is used instead of this figure."
set EXE [dict get $asked exe]
if {[dict get $asked known]} {
  check {U16 over a default the tip says that it is the default and where the figure comes from} \
    [tip_less reltol] \
    "This is the default of reltol: [dict get [ase::opt_default_for $SIM reltol] value] (asked from $EXE).\nNothing is input here, and nothing is written into the simulation deck for it.$NOSHEET"
  check {U17 over an input it says that it was set here, and the default} \
    [ase::ui::gopt_tip_text $ukey vntol] \
    "vntol is set here to 2e-6. Its default is [dict get [ase::opt_default_for $SIM vntol] value] (asked from $EXE).\nEmpty the field to go back to the default."
  set u18 [lindex [split [ase::ui::gopt_tip_text $ukey trtol] "\n"] 2]
  check {U18 a default with a rule says the rule on a line of its own: the adapter's sentence, or, with an executable that states a rule itself (issue 2322), that executable's own} \
    [expr {$u18 eq {With an XSPICE code model (an A device) in the circuit ngspice runs trtol as 1, also for a value above 1 set here.}
           || [string match "$EXE states for trtol: *runs as 1 in a circuit that holds a code model*." $u18]}] 1
} else {
  say "skip: U16 U17 U18 -- no simulator in force could be asked (looked for [expr {$EXE eq {} ? {ngspice on the PATH} : $EXE}]), so the tip of an asked default was not read"
}
setopts {{name reltol value 5e-4 analysis tran}}
check {U18b a row the sheet keeps for one analysis is not the field's (it shows the default), and the tip names it} \
  [list [lindex [look reltol] 1] [lindex [split [ase::ui::gopt_tip_text $ukey reltol] "\n"] end-1]] \
  [list grey {On the tab `All options` reltol is also set for one analysis: tran 5e-4.}]
setopts {}
event generate [E abstol] <Motion> -x 8 -y 8 -warp 1 ; settle
set tipok [wait_for [list winfo exists [E abstol].balloon.txt] 4000]
set tiptxt {} ; catch {set tiptxt [[E abstol].balloon.txt cget -text]}
check {U19 hovering on the field brings the tip up, with those words} \
  [list $tipok [string map [list "\n" { }] $tiptxt]] \
  [list 1 [string map [list "\n" { }] [ase::ui::tip_wrapped [E abstol] [ase::ui::gopt_tip_text $ukey abstol]]]]
event generate $W.gl.hint <Motion> -x 4 -y 4 -warp 1 ; settle
catch {ase::ui::tip_cancel [E abstol]}

## the refusal
keys_into [E vntol] {BackSpace BackSpace BackSpace BackSpace}
keys_into [E chgtol] {a b c}
set before [opts]
keys_into [E chgtol] {Return}
check {U20 a value that is no number is refused: the form stays, the sentence stands under the fields, nothing is written} \
  [list [winfo exists $W] [$W.gl.msg cget -text] [opts] [winfo ismapped $W.gl.msg]] \
  [list 1 {ase: chgtol takes a number (for example 1e-4), not 'abc'} $before 1]
check_true {U21 and the keyboard is in the field that was refused} \
  [wait_for [list expr "\[focus\] eq {[E chgtol]}"] 3000]
keys_into [E chgtol] {BackSpace}
check {U21b the next key in a field takes the sentence down (the refused input was selected: one BackSpace empties it)} \
  [list [$W.gl.msg cget -text] [look chgtol]] [list {} [list [shown chgtol] grey italic readonly {}]]

## OK
set LOGF {} ; catch {set LOGF [xschem get actionlog_filename]}
set haslog [expr {$LOGF ne {} && [file exists $LOGF]}]
proc logpos {} { return [expr {$::haslog ? [file size $::LOGF] : 0}] }
proc logsince {n} {
  if {!$::haslog} { return {} }
  set fd [open $::LOGF r] ; seek $fd $n ; set t [read $fd] ; close $fd
  set out {}
  foreach l [split $t "\n"] { if {[string match {ase::ui::set_sim_option *} $l]} { lappend out $l } }
  return $out
}
set n0 [logpos]
keys_into [E reltol] {1 e minus 4}
keys_into [E method] {g e a r}
$W.btns.proceed invoke ; settle
check {U22 OK writes what was input into the one `options` list and closes the form} \
  [list [winfo exists $W] [opts]] {0 {{name reltol value 1e-4} {name method value gear}}}
if {$haslog} {
  check {U23 and writes one line of the session log for each option it changed} \
    [logsince $n0] [list [list ase::ui::set_sim_option $ukey reltol 1e-4] [list ase::ui::set_sim_option $ukey method gear]]
} else {
  say "skip: U23 U27 U33 L1 L2 L3 -- the session log is off on this arm (run with --logdir)"
}
check {U24 the deck the next run renders holds the two lines} \
  [s_ans apply {{} {
     set d [ase::backend::ngspice::render_deck [ase::session_state $::ukey] "* t\nr1 a 0 1k\nv1 a 0 1\n.end\n"]
     set n {}
     foreach want {{.options reltol=1e-4} {.options method=gear}} {
       set k 0 ; foreach l [split $d "\n"] { if {[string trim $l] eq $want} { incr k } } ; lappend n $k
     }
     return $n }}] {1 1}

## both tabs, one store
open_form
check {U25 opened again, an option that is set shows as an input and the others as defaults} \
  [list [look reltol] [look method] [lindex [look gmin] 1]] \
  {{1e-4 ink roman normal 1e-4} {gear ink roman normal gear} grey}
ase::ui::gopt_tab $ukey all ; settle
check {U26 the second tab shows the same two options as rows of the sheet} \
  [s_ans apply {{} {
     set out {}
     foreach id [$::W.tv children {}] { lappend out [lrange [$::W.tv item $id -values] 0 1] }
     return [list [winfo ismapped $::W.tv] [winfo ismapped $::W.gl] $out] }}] {1 0 {{reltol 1e-4} {method gear}}}
## an option set on the sheet, through its own row editor
set n0 [logpos]
set ed [ase::ui::listdlg_editor $ukey simopt -1] ; settle
$ed.name insert 0 gmin ; $ed.value insert 0 1e-10
ase::ui::listdlg_ok $ukey simopt ; settle
ase::ui::gopt_tab $ukey global ; settle
check {U27a an option set on the sheet shows in its field of the Global tab, as an input} \
  [look gmin] {1e-10 ink roman normal 1e-10}
## and a row deleted on the sheet
$W.tv selection set [lindex [$W.tv children {}] 1]
ase::ui::listdlg_delete $ukey simopt ; settle
check {U28 a row deleted on the sheet shows as the default in its field} \
  [list [look method] [opts]] \
  [list [list [shown method] grey italic readonly {}] {{name reltol value 1e-4} {name gmin value 1e-10}}]

## emptied + OK takes the option out; a field not touched is not written
keys_into [E gmin] {BackSpace BackSpace BackSpace BackSpace BackSpace}
set n0 [logpos]
keys_into [E gmin] {Return}
check {U29 a field emptied and given with Return (which is OK) takes the option out of the store; the others stay} \
  [list [winfo exists $W] [opts]] {0 {{name reltol value 1e-4}}}
if {$haslog} {
  check {U27 the log holds the one line of what was taken out, and none for the field that was not touched} \
    [logsince $n0] [list [list ase::ui::set_sim_option $ukey gmin {}]]
}

## Cancel and Escape
open_form
keys_into [E reltol] {BackSpace BackSpace BackSpace BackSpace 5 e minus 5}
keys_into [E itl1] {3 0 0}
set n0 [logpos]
$W.btns.close invoke ; settle
check {U30 Cancel closes the form and writes nothing of what was input} \
  [list [winfo exists $W] [opts]] {0 {{name reltol value 1e-4}}}
open_form
keys_into [E itl1] {3 0 0}
keys_into [E itl1] {Escape}
check {U31 Escape is Cancel} [list [winfo exists $W] [opts]] {0 {{name reltol value 1e-4}}}
if {$haslog} { check {U33 and neither wrote a line into the session log} [logsince $n0] {} }

## nothing input, OK: nothing is written anywhere
setopts {}
open_form
set n0 [logpos]
$W.btns.proceed invoke ; settle
check {U32 opened and given back with OK untouched, the state is byte for byte the state of before} \
  [list [winfo exists $W] [expr {[ase::state_serialize [ase::session_state $ukey]] eq $ser0}] [logsince $n0]] {0 1 {}}

## a value the store got by another road while a field holds an input
open_form
keys_into [E gmin] {1 e minus 9}
ase::ui::set_sim_option $ukey reltol 3e-4 ; settle
event generate $W <FocusIn> ; settle
check {U34 a value the store got meanwhile shows in its field; the input the user is typing stays} \
  [list [lindex [look reltol] 0] [lindex [look gmin] 0]] {3e-4 1e-9}
$W.btns.proceed invoke ; settle
check {U35 OK writes the field the user changed and leaves the other as the store has it} \
  [opts] {{name reltol value 3e-4} {name gmin value 1e-9}}

## a state's round trip: no new key, the one list
ase::session_save $ukey
check {U35b saved and read back from its file, the state holds the options as the form wrote them, under the key it always had} \
  [list [ase::state_get [ase::state_load [ase::session_path $ukey]] options] \
        [expr {[lsort [dict keys [ase::state_load [ase::session_path $ukey]]]] eq [lsort [dict keys [ase::session_state $ukey]]]}]] \
  {{{name reltol value 3e-4} {name gmin value 1e-9}} 1}

## the executable cannot be asked: the documented default, and the tip says so
setopts {}
rename ::ase::opt_defaults_asked ::ase::opt_defaults_asked_2283
proc ::ase::opt_defaults_asked {sim args} { return [dict create known 0 exe /no/such/sim values {}] }
open_form
check {U36 where the executable cannot be asked the field shows the documented default} \
  [look abstol] {1e-12 grey italic readonly {}}
check {U37 and the tip says that it is the documented default and that the executable could not be asked} \
  [ase::ui::gopt_tip_text $ukey abstol] \
  "This is the default of abstol: 1e-12, ngspice's documented default (/no/such/sim could not be asked).\nNothing is input here, and nothing is written into the simulation deck for it.$NOSHEET"
catch {destroy $W}
rename ::ase::opt_defaults_asked {}
rename ::ase::opt_defaults_asked_2283 ::ase::opt_defaults_asked

## the keyboard's way through the fields
open_form
check {U38 Tab goes from each field to the next one of the table} \
  [s_ans apply {{} {
     set bad {}
     for {set i 0} {$i < [llength $::NAMES] - 1} {incr i} {
       set a [E [lindex $::NAMES $i]] ; set b [E [lindex $::NAMES [expr {$i + 1}]]]
       if {[tk_focusNext $a] ne $b} { lappend bad [list $a [tk_focusNext $a]] }
     }
     return $bad }}] {}

## the buttons stay in view: as the form comes up, and dragged short
update idletasks
set sh [winfo screenheight $W] ; set sw [winfo screenwidth $W]
proc in_view {b} {
  set w $::W
  set y1 [expr {[winfo rooty $b] + [winfo height $b]}]
  set x1 [expr {[winfo rootx $b] + [winfo width $b]}]
  return [expr {[winfo viewable $b] && [winfo rooty $b] >= 0 && $y1 <= [winfo screenheight $w]
                && [winfo rootx $b] >= 0 && $x1 <= [winfo screenwidth $w]
                && $y1 <= [winfo rooty $w] + [winfo height $w]}]
}
say "note: U39 the screen is ${sw}x${sh}; the form is [winfo width $W]x[winfo height $W] at [winfo rootx $W],[winfo rooty $W]; OK ends at y [expr {[winfo rooty $W.btns.proceed] + [winfo height $W.btns.proceed]}]"
check {U39 OK and Cancel are in view as the form comes up, on either tab} \
  [list [in_view $W.btns.proceed] [in_view $W.btns.close] \
        [expr {[ase::ui::gopt_tab $ukey all] ne {} && [settle] eq {} && [in_view $W.btns.proceed] && [in_view $W.btns.close]}]] {1 1 1}
ase::ui::gopt_tab $ukey global ; settle
wm geometry $W [winfo width $W]x180 ; settle
wait_for [list expr "\[winfo height $W\] <= 200"] 3000
check {U40 dragged short, the form cuts its rows and keeps OK and Cancel in view} \
  [list [expr {[winfo height $W] <= 200}] [in_view $W.btns.proceed] [in_view $W.btns.close]] {1 1 1}
wm geometry $W {} ; settle

## the form opened from an analysis form's button
catch {destroy $W}
ase::ui::sim_options_dialog $ukey tran ; settle
check {U41 opened for one analysis the form comes up on the sheet, filtered as before} \
  [list [winfo ismapped $W.tv] [winfo ismapped $W.gl] [$W.bar.scope get]] {1 0 tran}
catch {destroy $W}

# ----------------------------------------------------------------------------
# SECTION L -- THE SESSION LOG, GIVEN AGAIN IN A FRESH XSCHEM
# ----------------------------------------------------------------------------
if {$haslog} {
  setopts {}
  ase::session_save $ukey
  catch {xschem log_action {# s2283 mark L}} ; set nL [file size $LOGF]
  open_form
  keys_into [E reltol] {2 e minus 4}
  keys_into [E method] {g e a r}
  keys_into [E itl4] {5 0}
  $W.btns.proceed invoke ; settle
  open_form
  keys_into [E method] {BackSpace BackSpace BackSpace BackSpace}
  keys_into [E trtol] {x}
  keys_into [E trtol] {Return}          ;# refused: no line
  keys_into [E trtol] {BackSpace}
  $W.btns.proceed invoke ; settle
  open_form
  keys_into [E gmin] {1 e minus 9}
  $W.btns.close invoke ; settle          ;# given up: no line
  ## the list's road: a row for one analysis added and edited, a flag row added and taken out
  ## (a raise on this road is the red of rows L1 and L1b, not the end of the section)
  if {[catch {
    ase::ui::sim_options_dialog $ukey tran ; settle
    set ed [ase::ui::listdlg_editor $ukey simopt -1] ; settle
    $ed.name insert 0 reltol ; $ed.value insert 0 1e-6
    ase::ui::listdlg_ok $ukey simopt ; settle
    set ed [ase::ui::listdlg_editor $ukey simopt 2] ; settle
    $ed.value delete 0 end ; $ed.value insert 0 1e-7
    ase::ui::listdlg_ok $ukey simopt ; settle
    open_form ; ase::ui::gopt_tab $ukey all ; settle
    set ed [ase::ui::listdlg_editor $ukey simopt -1] ; settle
    $ed.name insert 0 klu
    ase::ui::listdlg_ok $ukey simopt ; settle
    $W.tv selection set 3
    ase::ui::listdlg_delete $ukey simopt ; settle
  } lerr]} { say "note: L the list's road raised: [lindex [split $lerr "\n"] 0]" }
  catch {destroy $W}
  set ses [opts]
  check {L1 the session ends with what was given with OK and what the list wrote, and nothing of what was refused or given up} \
    $ses {{name reltol value 2e-4} {name itl4 value 50} {name reltol value 1e-7 analysis tran}}
  check {L1b the list's part of the road is four lines of the log} \
    [lrange [logsince $nL] end-3 end] \
    [list [list ase::ui::set_sim_option $ukey reltol 1e-6 add analysis tran] [list ase::ui::set_sim_option $ukey reltol 1e-7 row 2 reltol 1e-6] \
          [list ase::ui::set_sim_option $ukey klu {} add] [list ase::ui::set_sim_option $ukey klu {} delete 3]]
  set fd [open $LOGF r] ; seek $fd $nL ; set road [read $fd] ; close $fd
  set dir [file join $scratch replay] ; file mkdir $dir
  set fd [open [file join $dir road.log] w] ; puts $fd "# xschem action log" ; puts -nonewline $fd $road ; close $fd
  set fd [open [file join $dir child.tcl] w]
  puts $fd [string map [list @DEFS@ [file join $scratch library.defs] @LOG@ [file join $dir road.log] \
                             @REP@ [file join $dir report.txt] @KEY@ $ukey] {
set ::autosave_backup 0
set no_recent_files 1
set ::XSCHEM_LIBRARY_DEFS {@DEFS@}
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
catch {ase::sim_clear}
set o [ase::open_state aselib gopt_ui ngspice_state1]
set before [ase::state_get [ase::session_state {@KEY@}] options]
set r {} ; set rc [catch {set r [replay_action_log_run {@LOG@}]} e]
set after [ase::state_get [ase::session_state {@KEY@}] options]
set fd [open {@REP@} w] ; puts $fd [list $o $before $rc $after] ; close $fd
exit 0
}]
  close $fd
  set cst 0
  if {[catch {exec timeout 120 [info nameofexecutable] --pipe -q --nolog --script [file join $dir child.tcl] \
                >& [file join $dir out.txt] < /dev/null}]} {
    set cst [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}]
  }
  set rep {} ; catch {set fd [open [file join $dir report.txt] r] ; set rep [string trim [read $fd]] ; close $fd}
  say "note: L2 the road's lines: [llength [logsince $nL]] set_sim_option lines; the fresh xschem ended with status $cst and reported {$rep}"
  check {L2 the fresh xschem starts from the saved state (no option) and ends its replay} \
    [list $cst [lindex $rep 0] [lindex $rep 1] [lindex $rep 2]] {0 1 {} 0}
  check {L3 the session log given again in a fresh xschem ends with the options the session ended with} \
    [lindex $rep 3] $ses
}

# ----------------------------------------------------------------------------
# SECTION V -- THE FORM, THE STATES BESIDE THE FIRST ROAD (a display)
# Each row is run by `rcheck`: a raise is that row's red, not the section's.
# ----------------------------------------------------------------------------
catch {destroy $W}
## V-A: A WHOLE STATE COMES INTO THE SESSION WHILE THE FORM HOLDS AN INPUT. The state of a
## second view of the cell is loaded by the worker of every road of Session > `Load State`.
rcheck {VA0 the fixture has a second state view, holding reltol 1e-6 and method gear} {
  library_new_view aselib gopt_ui ngspice_state2 ngspice_state2
  set ::P2 [xschem cellview_path aselib/gopt_ui ngspice_state2]
  set st [ase::session_state $::ukey]
  dict set st options {{name reltol value 1e-6} {name method value gear}}
  ase::state_save $::P2 $st
  ase::state_get [ase::state_load $::P2] options
} {{name reltol value 1e-6} {name method value gear}}
rcheck {VA1 a state loaded under the form drops what was typed for the state before: every field shows the loaded state} {
  setopts {{name vntol value 2e-6}}
  ase::session_save $::ukey
  open_form
  keys_into [E reltol] {5 e minus 3}
  keys_into [E gmin] {1 e minus 1 0}
  set ::VA_n0 [logpos]
  set rc [ase::ui::do_load_state_from $::ukey $::P2] ; settle
  list $rc [winfo exists $::W] [look reltol] [look method] [lindex [look gmin] 1] [lindex [look vntol] 1] [ase::ui::gopt_value $::ukey gmin]
} {1 1 {1e-6 ink roman normal 1e-6} {gear ink roman normal gear} grey grey {}}
rcheck {VA2 and one sentence on the line both tabs share, in view above the buttons, names the options whose input went} {
  list [$::W.said cget -text] [winfo ismapped $::W.said] [expr {[winfo rooty $::W.said] + [winfo height $::W.said] <= [winfo rooty $::W.btns]}] [$::W.gl.msg cget -text]
} {{A state was loaded into this session: what was typed here and not given with OK was dropped (reltol, gmin). The fields show the state that was loaded.} 1 1 {}}
rcheck {VA3 OK right after the load writes nothing: the session holds the state the user asked for} {
  if {[winfo exists $::W]} { $::W.btns.proceed invoke } ; settle
  list [winfo exists $::W] [opts] [logsince $::VA_n0]
} {0 {{name reltol value 1e-6} {name method value gear}} {}}
rcheck {VA4 an input typed AFTER the load is what OK writes, and nothing else} {
  ase::ui::revert_state $::ukey ; settle
  open_form
  keys_into [E gmin] {1 e minus 1 0}
  ase::ui::do_load_state_from $::ukey $::P2 ; settle
  keys_into [E itl1] {3 0 0}
  set said [list [said_line]]
  set n0 [logpos]
  $::W.btns.proceed invoke ; settle
  list $said [opts] [expr {$::haslog ? [logsince $n0] : {nolog}}]
} [list {{}} {{name reltol value 1e-6} {name method value gear} {name itl1 value 300}} \
        [expr {$haslog ? [list [list ase::ui::set_sim_option $ukey itl1 300]] : {nolog}}]]
rcheck {VA5 a load with nothing typed says nothing, and the fields show the loaded state} {
  ase::ui::revert_state $::ukey ; settle
  open_form
  ase::ui::do_load_state_from $::ukey $::P2 ; settle
  list [said_line] [lindex [look reltol] 0] [lindex [look vntol] 1]
} {{} 1e-6 grey}
rcheck {VA6 the two scripting doors that put the session's saved state back drop a typed input too, and say so} {
  set out {}
  foreach door {ase::ui::revert_state ase::ui::load_state} {
    keys_into [E abstol] {1 e minus 9}
    $door $::ukey ; settle
    lappend out [list [lindex [look abstol] 1] [lindex [look vntol] 0] [string match {*was dropped (abstol)*} [said_line]]]
    ase::ui::do_load_state_from $::ukey $::P2 ; settle
  }
  set out
} {{grey 2e-6 1} {grey 2e-6 1}}
rcheck {VA7 a change of ONE option by another road still keeps the other fields' input (no state was loaded)} {
  keys_into [E gmin] {1 e minus 9}
  ase::ui::set_sim_option $::ukey chgtol 2e-14 ; settle
  event generate $::W <FocusIn> ; settle
  list [lindex [look gmin] 0] [lindex [look chgtol] 0] [said_line]
} {1e-9 2e-14 {}}
rcheck {VA10 a state loaded under the form asks the executable again, as a run of the LOADED state starts it} {
  ase::ui::revert_state $::ukey ; settle
  open_form
  set ::va_asks {}
  rename ::ase::opt_defaults_asked ::ase::opt_defaults_asked_va
  proc ::ase::opt_defaults_asked {sim args} {
    lappend ::va_asks [expr {[llength $args] ? [ase::state_get [lindex $args 0] options] : {no state}}]
    return [uplevel 1 [linsert $args 0 ::ase::opt_defaults_asked_va $sim]]
  }
  set rc [catch {ase::ui::do_load_state_from $::ukey $::P2 ; settle} e]
  rename ::ase::opt_defaults_asked {}
  rename ::ase::opt_defaults_asked_va ::ase::opt_defaults_asked
  list $rc $::va_asks
} {0 {{{name reltol value 1e-6} {name method value gear}}}}
rcheck {VA9 the list on the other tab shows the rows of the loaded state, and a row editor that was up for the state before is gone} {
  ase::ui::revert_state $::ukey ; settle
  ase::ui::gopt_tab $::ukey all ; settle
  set ed [ase::ui::listdlg_editor $::ukey simopt 0] ; settle
  $ed.value delete 0 end ; $ed.value insert 0 9e-6
  ase::ui::do_load_state_from $::ukey $::P2 ; settle
  set rows {}
  foreach id [$::W.tv children {}] { lappend rows [lrange [$::W.tv item $id -values] 0 1] }
  set gone [expr {![winfo exists $ed]}]
  ase::ui::listdlg_ok $::ukey simopt ; settle
  list $rows $gone [opts] [string match {*was dropped (the row being edited on the list)*} [said_line]]
} {{{reltol 1e-6} {method gear}} 1 {{name reltol value 1e-6} {name method value gear}} 1}
## THE LAST PASS (rulings L3, L4)
rcheck {VA11 a value typed on `Global`, the tab `All options` brought in front, a state loaded: the sentence is in view on that tab too} {
  ase::ui::revert_state $::ukey ; settle
  open_form
  keys_into [E reltol] {5 e minus 3}
  ase::ui::gopt_tab $::ukey all ; settle
  ase::ui::do_load_state_from $::ukey $::P2 ; settle
  list [winfo ismapped $::W.sheet] [winfo ismapped $::W.said] [string match {*was dropped (reltol)*} [$::W.said cget -text]] \
       [expr {[winfo rooty $::W.said] + [winfo height $::W.said] <= [winfo rooty $::W.btns]}]
} {1 1 1 1}
rcheck {VA12 a row editor of the list that is up with nothing typed in it, and one closed by its corner: a load says nothing, and no row is spoken of} {
  set out {}
  ase::ui::revert_state $::ukey ; settle
  open_form ; ase::ui::gopt_tab $::ukey all ; settle
  set ed [ase::ui::listdlg_editor $::ukey simopt 0] ; settle
  ase::ui::do_load_state_from $::ukey $::P2 ; settle
  lappend out [winfo exists $ed] [$::W.said cget -text]
  ase::ui::revert_state $::ukey ; settle
  set ed [ase::ui::listdlg_editor $::ukey simopt -1] ; settle
  destroy $ed ; settle
  ase::ui::gopt_tab $::ukey global ; settle
  ase::ui::do_load_state_from $::ukey $::P2 ; settle
  lappend out [$::W.said cget -text] [info exists ::ase::ui::dlg($::ukey,simopt)]
} {0 {} {} 0}
rcheck {VA13 the state view opened again (the Library Manager's opener) after its file changed on disk: what was typed is dropped, the sentence says so, OK writes nothing of it} {
  ase::ui::revert_state $::ukey ; settle
  open_form
  keys_into [E reltol] {5 e minus 3}
  keys_into [E itl1] {2 5 0}
  set st [ase::session_state $::ukey] ; dict set st options {{name abstol value 5e-13}}
  ase::state_save [ase::session_path $::ukey] $st
  set n0 [logpos]
  set rc [ase::open_state aselib gopt_ui ngspice_state1] ; settle
  set said [$::W.said cget -text] ; set seen [winfo ismapped $::W.said]
  set looks [list [lindex [look reltol] 1] [lindex [look itl1] 1] [lindex [look abstol] 0]]
  $::W.btns.proceed invoke ; settle
  list $rc $said $seen $looks [opts] [expr {$::haslog ? [logsince $n0] : {}}]
} {1 {A state was loaded into this session: what was typed here and not given with OK was dropped (reltol, itl1). The fields show the state that was loaded.} 1 {grey grey 5e-13} {{name abstol value 5e-13}} {}}
rcheck {VA14 the same opener with the file as it was: nothing is dropped and nothing is said} {
  open_form
  keys_into [E reltol] {5 e minus 3}
  set rc [ase::open_state aselib gopt_ui ngspice_state1] ; settle
  list $rc [lindex [look reltol] 0] [said_line]
} {1 5e-3 {}}
## THE FINAL PASS (ruling M4, F4)
rcheck {VA15 an editor opened from a row of the catalogue that is not set (the product puts the name in), nothing typed, a state loaded: nothing is said; with a value typed it is} {
  ase::ui::revert_state $::ukey ; settle
  open_form ; ase::ui::gopt_tab $::ukey all ; settle
  set out {}
  foreach typed {0 1} {
    set ::ase::ui::optsheet($::ukey,showall) 1 ; ase::ui::optsheet_fill $::ukey ; settle
    set ids {}
    foreach g [$::W.tv children {}] { foreach id [concat [list $g] [$::W.tv children $g]] { if {[string match opt:* $id]} { lappend ids $id } } }
    $::W.tv selection set [list [lindex $ids 0]]
    ase::ui::optsheet_pick $::ukey ; settle
    set ed $::top.[dict get $::ase::ui::listdlg simopt ed]
    lappend out [expr {[winfo exists $ed] && [$ed.name get] ne {}}]
    if {$typed} { $ed.value insert 0 7 }
    ase::ui::do_load_state_from $::ukey $::P2 ; settle
    lappend out [winfo exists $ed] [string match {*the row being edited on the list*} [$::W.said cget -text]]
  }
  set ::ase::ui::optsheet($::ukey,showall) 0
  set out
} {1 0 0 1 0 1}
catch {destroy $W}
rcheck {VA8 the session's saved state is put back for the rows that follow} {
  setopts {} ; ase::session_save $::ukey ; opts
} {}

## V-B: A STATE WITH TWO ROWS OF ONE OPTION. The list's fill gave both rows one id and
## raised; the form did not open.
rcheck {VB1 the form opens for a state that holds a global row and a row for one analysis of one option} {
  setopts {{name reltol value 1e-4} {name reltol value 1e-6 analysis tran}}
  open_form
  list [winfo exists $::W] [winfo ismapped $::W.gl] [look reltol] $::bgerrs
} {1 1 {1e-4 ink roman normal 1e-4} {}}
rcheck {VB2 the tip of the field names the row of the analysis, on the state that sentence is for, with the form up} {
  list [winfo ismapped [E reltol]] [lindex [split [tip_less reltol] "\n"] 2]
} {1 {On the tab `All options` reltol is also set for one analysis: tran 1e-6.}}
rcheck {VB3 the list shows one row per stored row, each with its own value and its own place in the deck} {
  ase::ui::gopt_tab $::ukey all ; settle
  set out {}
  foreach id [$::W.tv children {}] {
    lappend out [list $id {*}[lrange [$::W.tv item $id -values] 0 1] [lindex [$::W.tv item $id -values] 3]]
  }
  set out
} {{0 reltol 1e-4 DECK} {1 reltol 1e-6 {TRAN BLOCK}}}
rcheck {VB4 the row of the analysis is taken out by the list's Delete, and the global row stays} {
  $::W.tv selection set 1
  ase::ui::listdlg_delete $::ukey simopt ; settle
  opts
} {{name reltol value 1e-4}}
rcheck {VB5 the form opens for two global rows of one option; the list shows both, the field the last (the one the simulator reads last)} {
  setopts {{name gmin value 1e-11} {name gmin value 1e-10}}
  open_form
  ase::ui::gopt_tab $::ukey all ; settle
  set rows {}
  foreach id [$::W.tv children {}] { lappend rows [list $id {*}[lrange [$::W.tv item $id -values] 0 1]] }
  ase::ui::gopt_tab $::ukey global ; settle
  list [winfo exists $::W] [lindex [look gmin] 0] $rows
} {1 1e-10 {{0 gmin 1e-11} {1 gmin 1e-10}}}
catch {destroy $W}

## V-C: WHEN THE SIMULATOR IS ASKED. A stand-in that sleeps is the simulator of the session;
## every start of it is counted.
if {![llength [ase::cap_timeout_cmd]]} {
  say "skip: VC1 VC2 -- no `timeout` program on this machine, so a simulator that does not answer is not cut off"
} else {
  setopts {}
  set vslow [file join $scratch vslow_sim]
  set f [open $vslow w] ; puts $f "#!/bin/sh\nsleep 30\nexit 0" ; close $f
  file attributes $vslow -permissions 0755
  catch {set ::ase::sim_autosave 0}
  catch {ase::sim_clear}
  catch {ase::sim_register ngspice $vslow}
  catch {ase::opt_defaults_forget}
  set ::vstarts 0
  ## the decks are counted here; the question an executable can be asked about itself (issue
  ## 2332) is counted apart, by the product's own counter where it has one: this form asks none
  proc vquestions {} { expr {[info exists ::ase::sim_features_starts] ? $::ase::sim_features_starts : 0} }
  set ::vq0 [vquestions]
  rename ::ase::cap_run ::ase::cap_run_2283v
  proc ::ase::cap_run {args} { incr ::vstarts ; return [uplevel 1 [linsert $args 0 ::ase::cap_run_2283v]] }
  rcheck {VC1 opened from an analysis form (the list in front) the form starts no simulator; the tab Global coming in front asks it, once, by its deck and by no other question} {
    ase::ui::sim_options_dialog $::ukey tran ; settle
    set a $::vstarts
    $::W.tabs.g invoke ; settle
    set b $::vstarts
    $::W.tabs.a invoke ; settle ; $::W.tabs.g invoke ; settle
    list $a $b $::vstarts [winfo ismapped $::W.gl] [expr {[vquestions] - $::vq0}]
  } {0 1 1 1 0}
  rcheck {VC2 a simulator that did not answer is not asked again at the next opening, by a deck or by any other question, and the tip says that it could not be asked} {
    catch {destroy $::W}
    open_form
    list $::vstarts [expr {[vquestions] - $::vq0}] [look abstol] \
      [string map [list $::vslow SIM] [lindex [split [ase::ui::gopt_tip_text $::ukey abstol] "\n"] 0]]
  } {1 0 {1e-12 grey italic readonly {}} {This is the default of abstol: 1e-12, ngspice's documented default (SIM could not be asked).}}
  catch {destroy $W}
  rename ::ase::cap_run {}
  rename ::ase::cap_run_2283v ::ase::cap_run
  catch {ase::sim_clear}
  catch {ase::opt_defaults_forget}
}

## V-D: THE LIST'S ROW EDITOR AND ITS DELETE WRITE THROUGH THE DOOR
rcheck {VD1 a row added by the list's editor, a flag row, a row edited and a row taken out are written as the editor always stored them} {
  setopts {} ; open_form ; ase::ui::gopt_tab $::ukey all ; settle
  set ::VD_n0 [logpos]
  set ed [ase::ui::listdlg_editor $::ukey simopt -1] ; settle
  $ed.name insert 0 gmin ; $ed.value insert 0 1e-10
  ase::ui::listdlg_ok $::ukey simopt ; settle
  set ed [ase::ui::listdlg_editor $::ukey simopt -1] ; settle
  $ed.name insert 0 klu
  ase::ui::listdlg_ok $::ukey simopt ; settle
  set ed [ase::ui::listdlg_editor $::ukey simopt 0] ; settle
  $ed.value delete 0 end ; $ed.value insert 0 2e-10
  ase::ui::listdlg_ok $::ukey simopt ; settle
  set o1 [opts]
  $::W.tv selection set 1
  ase::ui::listdlg_delete $::ukey simopt ; settle
  set ::VD_lines [logsince $::VD_n0]
  list $o1 [opts]
} {{{name gmin value 2e-10} {name klu value {}}} {{name gmin value 2e-10}}}
rcheck {VD1b a row deleted under an open row editor: its OK finds another row at that place, writes nothing and says so} {
  setopts {{name gmin value 1e-10} {name vntol value 2u} {name itl1 value 300}}
  open_form ; ase::ui::gopt_tab $::ukey all ; settle
  set ed [ase::ui::listdlg_editor $::ukey simopt 1] ; settle
  $ed.value delete 0 end ; $ed.value insert 0 5u
  $::W.tv selection set 0
  ase::ui::listdlg_delete $::ukey simopt ; settle
  set ::vsaid {}
  rename ::ase::echo ::ase::echo_2283d
  proc ::ase::echo {msg {tag {}}} { lappend ::vsaid $msg ; return }
  catch {ase::ui::listdlg_ok $::ukey simopt} ; settle
  rename ::ase::echo {} ; rename ::ase::echo_2283d ::ase::echo
  list [opts] $::vsaid
} {{{name vntol value 2u} {name itl1 value 300}} {{ase: the options of this session hold no row 'vntol' at place 1 (the list changed since); nothing was written.}}}
if {[llength [info commands ::ase::echo_2283d]]} { catch {rename ::ase::echo {}} ; rename ::ase::echo_2283d ::ase::echo }
if {$haslog} {
  rcheck {VD2 and each is one line of the session log, in the door's words} {
    set ::VD_lines
  } [list [list ase::ui::set_sim_option $ukey gmin 1e-10 add] [list ase::ui::set_sim_option $ukey klu {} add] \
          [list ase::ui::set_sim_option $ukey gmin 2e-10 row 0 gmin 1e-10] [list ase::ui::set_sim_option $ukey klu {} delete 1]]
} else {
  say "skip: VD2 VD4 -- the session log is off on this arm (run with --logdir)"
}
rcheck {VD3 a row added from one analysis's form is stored for that analysis} {
  catch {destroy $::W}
  setopts {{name reltol value 1e-4}}
  ase::ui::sim_options_dialog $::ukey tran ; settle
  set ::VD_n1 [logpos]
  set ed [ase::ui::listdlg_editor $::ukey simopt -1] ; settle
  $ed.name insert 0 reltol ; $ed.value insert 0 1e-6
  ase::ui::listdlg_ok $::ukey simopt ; settle
  opts
} {{name reltol value 1e-4} {name reltol value 1e-6 analysis tran}}
if {$haslog} {
  rcheck {VD4 and its line carries the word for the analysis} {
    logsince $::VD_n1
  } [list [list ase::ui::set_sim_option $ukey reltol 1e-6 add analysis tran]]
}
catch {destroy $W}

## THE LAST PASS (rulings L6, L7)
rcheck {VD5 the list's editor refuses what the door refuses, with its sentence, and stays up with what was typed} {
  setopts {{name gmin value 1e-10}} ; open_form ; ase::ui::gopt_tab $::ukey all ; settle
  set ::vsaid {}
  rename ::ase::echo ::ase::echo_2283d
  proc ::ase::echo {msg {tag {}}} { lappend ::vsaid $msg ; return 1 }
  set out {}
  set rc [catch {
    set ed [ase::ui::listdlg_editor $::ukey simopt -1] ; settle
    $ed.name insert 0 reltol ; $ed.value insert 0 0
    ase::ui::listdlg_ok $::ukey simopt ; settle
    lappend out [winfo exists $ed] [$ed.value get]
    $ed.name delete 0 end ; $ed.name insert 0 {my opt} ; $ed.value delete 0 end ; $ed.value insert 0 3
    ase::ui::listdlg_ok $::ukey simopt ; settle
    lappend out [winfo exists $ed]
    $ed.name delete 0 end ; $ed.name insert 0 myfork_opt
    ase::ui::listdlg_ok $::ukey simopt ; settle
    lappend out [winfo exists $ed]
  } e]
  rename ::ase::echo {} ; rename ::ase::echo_2283d ::ase::echo
  list $rc $out [opts] $::vsaid
} {0 {1 0 1 0} {{name gmin value 1e-10} {name myfork_opt value 3}} {{ase: reltol takes a number above 0, not '0'; nothing was set.} {ase: an option's name is one word of letters, digits and underscores, not 'my opt'; nothing was set.}}}
if {[llength [info commands ::ase::echo_2283d]]} { catch {rename ::ase::echo {}} ; rename ::ase::echo_2283d ::ase::echo }
rcheck {VD6 `Show all` ticked, a row that is not set picked, Delete: nothing is raised and nothing is written; with a set row beside it, that row goes} {
  setopts {{name gmin value 1e-10} {name vntol value 2u}} ; open_form ; ase::ui::gopt_tab $::ukey all ; settle
  set ::ase::ui::optsheet($::ukey,showall) 1 ; ase::ui::optsheet_fill $::ukey ; settle
  set ids {}
  foreach g [$::W.tv children {}] { foreach id [concat [list $g] [$::W.tv children $g]] { if {[string match opt:* $id]} { lappend ids $id } } }
  set unset [lindex $ids 0]
  $::W.tv selection set [list $unset]
  set rc1 [catch {ase::ui::listdlg_delete $::ukey simopt} e1] ; settle
  set o1 [opts]
  set ::ase::ui::optsheet($::ukey,showall) 1 ; ase::ui::optsheet_fill $::ukey ; settle
  $::W.tv selection set [list $unset 1]
  set rc2 [catch {ase::ui::listdlg_delete $::ukey simopt} e2] ; settle
  set ::ase::ui::optsheet($::ukey,showall) 0
  list [string match opt:* $unset] $rc1 $o1 $rc2 [opts]
} {1 0 {{name gmin value 1e-10} {name vntol value 2u}} 0 {{name gmin value 1e-10}}}
## THE FINAL PASS (ruling M2)
rcheck {VD7 the list's editor stores an expression for one of the twelve, as before the item, and refuses a bare word; the `Global` field shows the row as the text it is, and OK with nothing changed there writes nothing} {
  setopts {{name gmin value 1e-10}} ; open_form ; ase::ui::gopt_tab $::ukey all ; settle
  set out {}
  set ed [ase::ui::listdlg_editor $::ukey simopt -1] ; settle
  $ed.name insert 0 reltol ; $ed.value insert 0 "{rt}"
  ase::ui::listdlg_ok $::ukey simopt ; settle
  lappend out [winfo exists $ed] [opts]
  set ed [ase::ui::listdlg_editor $::ukey simopt -1] ; settle
  $ed.name insert 0 abstol ; $ed.value insert 0 banana
  ase::ui::listdlg_ok $::ukey simopt ; settle
  lappend out [winfo exists $ed]
  catch {ase::ui::listdlg_editor_cancel $::ukey simopt}
  ase::ui::gopt_tab $::ukey global ; settle
  lappend out [look reltol]
  set n0 [logpos]
  $::W.btns.proceed invoke ; settle
  lappend out [winfo exists $::W] [opts] [logsince $n0]
} [list 0 [list {name gmin value 1e-10} [dict create name reltol value "{rt}"]] 1 [list "{rt}" ink roman normal "{rt}"] \
        0 [list {name gmin value 1e-10} [dict create name reltol value "{rt}"]] {}]
catch {destroy $W}

## V-E: THE LIST'S DETAIL LINE IS AS IT WAS. Its wording is among the sentences of issue 1441
## that wait for the user's word, so this item does not reword it (issue 2283, Open 5).
rcheck {VE1 the detail line of a changed row reads as it did before this item} {
  setopts {{name reltol value 1e-4} {name xmu value 0.4}}
  open_form ; ase::ui::gopt_tab $::ukey all ; settle
  set out {}
  foreach id {0 1} {
    $::W.tv selection set $id ; ase::ui::optsheet_detail $::ukey ; update
    lappend out [string trim [lindex [split [string map [list {  |  } \u0001] [$::W.detail cget -text]] \u0001] end]]
  }
  set out
} [list "CHANGED from the default [ase::opt_default ngspice reltol]" "CHANGED from the default [ase::opt_default ngspice xmu]"]
catch {destroy $W}

## V-F: THE SCHEMATIC'S OWN TEXT, ON SCREEN
rcheck {VF1 with a netlist of the bench on disk whose own text sets an option, the field shows that figure in the suggestion look and the tip quotes the line} {
  set ::VF_rd [file join $::scratch vf_run] ; file mkdir $::VF_rd
  set st [ase::session_state $::ukey] ; dict set st rundir $::VF_rd ; dict set st options {} ; ase::session_update $::ukey $st
  set f [open [file join $::VF_rd gopt_ui.spice] w] ; puts $f "** sch_path: [ase::ui::design_path $::ukey]\n* n\nr1 a 0 1k\n.options reltol=1e-5 itl4=40\n.end" ; close $f
  open_form
  list [look reltol] [look itl4] [lindex [look vntol] 1] [lindex [split [ase::ui::gopt_tip_text $::ukey reltol] "\n"] 1]
} {{1e-5 grey italic readonly {}} {{40 (runs as 100)} grey italic readonly {}} grey {    .options reltol=1e-5 itl4=40}}
rcheck {VF1b a value typed over the sheet's figure: the tip says that it is written after the schematic's line, and claims no figure of a run} {
  keys_into [E reltol] {1 e minus 4}
  set tip [split [ase::ui::gopt_tip_text $::ukey reltol] "\n"]
  keys_into [E reltol] {BackSpace BackSpace BackSpace BackSpace}
  list [string map [list $::VF_rd RUN] [lindex $tip 0]] [lindex $tip 1] \
       [string match {Of two such lines the simulator takes the later. Empty the field to go back to the schematic's text. The default of reltol is *} [lindex $tip 2]] \
       [string match {*run uses*} [join $tip]] [look reltol]
} {{reltol is set here to 1e-4: it is written into the simulation deck after the schematic's own line, which sets reltol to 1e-5 (in the netlist RUN/gopt_ui.spice):} {    .options reltol=1e-5 itl4=40} 1 0 {1e-5 grey italic readonly {}}}
rcheck {VF2 the netlist written anew with another figure: the field follows when the form gets the keyboard; OK with nothing typed writes nothing} {
  set f [open [file join $::VF_rd gopt_ui.spice] w] ; puts $f "** sch_path: [ase::ui::design_path $::ukey]\n* n2\nr1 a 0 1k\nr2 a 0 1k\n.options reltol=2e-5\n.end" ; close $f
  file mtime [file join $::VF_rd gopt_ui.spice] [expr {[clock seconds] + 3}]
  event generate $::W <FocusIn> ; settle
  set shown [list [lindex [look reltol] 0] [lindex [look itl4] 0]]
  $::W.btns.proceed invoke ; settle
  list $shown [opts]
} [list [list 2e-5 [shown_plain itl4]] {}]
rcheck {VF4 the line over the fields does not call every grey figure a default} {
  open_form
  set h [$::W.gl.hint cget -text]
  catch {destroy $::W}
  list [string match {*is a default*} $h] [string match {*the simulator's default, or what a start-up file or the schematic's own text sets*} $h]
} {0 1}
rcheck {VF3 the run folder is given back for the rows that follow} {
  set st [ase::session_state $::ukey] ; dict set st rundir {} ; dict set st options {} ; ase::session_update $::ukey $st
  ase::session_save $::ukey ; opts
} {}

## V-G: THE FINAL PASS (ruling M3): ONE SIZE FOR BOTH TABS, AND THE BUTTONS IN VIEW WITH NO WINDOW
## MANAGER'S HELP. A window manager moves a form that grows back onto the screen; with none
## (AUDIT_WM=none) the form stays where it is, so these rows then put the form's foot at the
## screen's lower edge, where a window manager had put it, and read where `OK` ends after each step.
proc vg_size {} { return [list [winfo width $::W] [winfo height $::W]] }
proc ok_seen {} {
  set b $::W.btns.proceed ; set foot [expr {[winfo rooty $b] + [winfo height $b]}]
  return [expr {[winfo viewable $b] && $foot <= [winfo screenheight $::W] && $foot <= [winfo rooty $::W] + [winfo height $::W]}]
}
rcheck {VG1 the form has one size: the same on `Global`, on `All options` and back on `Global`, no larger than the screen, OK in view} {
  ase::ui::revert_state $::ukey ; settle
  open_form
  set s0 [vg_size]
  ase::ui::gopt_tab $::ukey all ; settle
  set s1 [vg_size]
  ase::ui::gopt_tab $::ukey global ; settle
  list [expr {$s1 eq $s0}] [expr {[vg_size] eq $s0}] \
       [expr {[lindex $s0 0] <= [winfo screenwidth $::W] && [lindex $s0 1] <= [winfo screenheight $::W]}] [ok_seen]
} {1 1 1 1}
## no window manager holds the form where it stands at the place it was given: a manager puts a
## frame with a title bar round it, and the form's own corner is then not the frame's
set ::VG_nowm 0
if {[winfo exists $W] && [regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry $W] -> gx gy]} {
  set ::VG_nowm [expr {$gx == [winfo rootx $W] && $gy == [winfo rooty $W]}]
}
if {[winfo exists $W]} {
  say "note: VG2..VG4 [expr {$::VG_nowm ? {no window manager holds the form: its foot is put at the lower edge of the screen} : {a window manager holds the form: it is read where the manager put it}}]; the screen is [winfo screenwidth $W]x[winfo screenheight $W], the form [winfo width $W]x[winfo height $W]"
}
rcheck {VG2 after each switch of the tab the lower edge of OK is inside the screen} {
  if {$::VG_nowm} { wm geometry $::W +0+[expr {[winfo screenheight $::W] - [winfo height $::W]}] ; settle }
  set out [list [ok_seen]]
  foreach t {all global all global} { ase::ui::gopt_tab $::ukey $t ; settle ; lappend out [ok_seen] }
  set out
} {1 1 1 1 1}
rcheck {VG3 a load's sentence on `Global`: the form keeps its size, the sentence is in view above the buttons, the lower edge of OK is inside the screen} {
  set s0 [vg_size]
  keys_into [E reltol] {5 e minus 3}
  keys_into [E gmin] {1 e minus 1 0}
  ase::ui::do_load_state_from $::ukey $::P2 ; settle
  list [string match {*was dropped (reltol, gmin)*} [$::W.said cget -text]] [expr {[vg_size] eq $s0}] [ok_seen] \
       [expr {[winfo viewable $::W.said] && [winfo rooty $::W.said] + [winfo height $::W.said] <= [winfo rooty $::W.btns]}]
} {1 1 1 1}
rcheck {VG4 the same with `All options` in front while the sentence stands, and after a second load, which says nothing} {
  set s0 [vg_size]
  ase::ui::gopt_tab $::ukey all ; settle
  set a [list [expr {[$::W.said cget -text] ne {}}] [expr {[vg_size] eq $s0}] [ok_seen] \
              [expr {[winfo viewable $::W.said] && [winfo rooty $::W.said] + [winfo height $::W.said] <= [winfo rooty $::W.btns]}]]
  ase::ui::do_load_state_from $::ukey $::P2 ; settle
  lappend a [$::W.said cget -text] [expr {[vg_size] eq $s0}] [ok_seen]
} {1 1 1 1 {} 1 1}
catch {destroy $W}
rcheck {VG5 the session's saved state is put back} {
  ase::ui::revert_state $::ukey ; settle ; opts
} {}

catch {destroy $W}
update
check {U42 no gesture of this section raised a background error (Return and Escape close the form their key was pressed in)} \
  $::bgerrs {}
catch {interp bgerror {} $oldbg}
catch {ase::ui::close $ukey}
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
