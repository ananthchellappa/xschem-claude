# tests/headless/test_ase_tran_infotimes_2354.tcl -- ISSUE 2354: THE DEVICES'
# OPERATING POINTS AT CHOSEN TIMES OF A TRANSIENT (`infotimes`), IN ASE-L.
#
# WHAT WAS ASKED. An ngspice of the fork's ver_55 keeps every device's
# operating point at the times of a list on the tran line (`infotimes=[t1 t2
# ...]`, the word of Cadence's transient options). ASE-L is to offer it the
# way ADE-L does: a field of the transient's options, and after the run an
# entry `Transient Operating Points` in Results > Annotate with a choice among
# the times.
#
# WHAT IS BUILT. The transient's form of Analyses > `Choose…` has, under the
# dynamic parameter, one entry `Operating points at times (infotimes)` and a
# line under it that says what the form read. The word stands behind the tran
# line's own words. The deck writes the simulator's second plot into a file of
# its own beside the results file (`<cell>_ase.infotimes`), at every checkpoint
# of a long transient and at the end. Results > Annotate has a fourth entry,
# `Transient Operating Points`: it asks which of the times the run reached
# (with one, nothing is asked) and puts that time's values on the schematic
# the way `Operating Point info` puts the operating point's, with the time as
# the first row of every device's block. The field is offered only by an
# executable that states `capability.tran-infotimes` at a level of 1 or more.
#
# WHAT THIS FILE HOLDS
#   F   the registry, and what the form reads                         (every arm)
#   D   the deck: the line, the lines that keep the second plot, the
#       checkpoint loop, the writer's own check                       (every arm)
#   N   not offered: refused before anything is written; a state that
#       carries times keeps them                                      (every arm)
#   O   the states of before                                          (every arm)
#   K   the file: its place, its reader, the file of one point made
#       from a row, what a run deletes, what Results > Save copies    (every arm)
#   A   the entry: values of two times on a sheet, one level down,
#       the time seen, what unticks it, every refusal                 (every arm)
#   P   real runs on an ngspice that has the feature: the numbers on
#       the sheet against the simulator's own, a run in checkpointed
#       pieces, a run that Stop ended, a time outside the run         (every arm)
#   S   the stock ngspice                                             (every arm)
#   U   the form, the Analyses list, the menu and the list of times  (a display)
#   R   (inside U) the doors at which the sheet's numbers are asked for: the end
#       of a run that failed or was stopped, Load State, the run of a second
#       session window on the same run directory or on one of its own, and
#       the annotation keys (`6`, `Alt-6`) after a door that was passed with
#       annotation switched off                                      (a display)
#
# Armed spelling: tests/headless/run_suites.sh [--nogui|--logdir] test_ase_tran_infotimes_2354
#
# SEEN RED. The receipt (doc/claude/left_1915_batch/receipts/R12-OPT-fix.md)
# says for each row how it was seen red.
#
# This suite saves no schematic of the tree: its sheets are files it writes
# into its own scratch folder.

set fail 0; set npass 0
proc say {line} {
  puts $line
  if {[info exists ::env(T2354_OUT)] && $::env(T2354_OUT) ne {}} {
    catch {set fd [open $::env(T2354_OUT) a] ; puts $fd $line ; close $fd}
  }
}
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { say "ok:   $name"; incr npass } \
  else { say "FAIL: $name -> {[string range $got 0 1400]} (exp {[string range $exp 0 1400]}) : FAIL"; incr fail }
}
proc check_true {name got} { check $name [expr {$got ? 1 : 0}] 1 }

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch tinf2354]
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
# two lists of numbers that are the same numbers (to a part in 1e9)
proc nums {got exp} {
  if {[llength $got] != [llength $exp]} { return "NOT:$got" }
  foreach a $got b $exp {
    if {![string is double -strict $a] || ![string is double -strict $b]} { return "NOT:$got" }
    if {$a != $b && abs($a - $b) > 1e-9 * (abs($a) > abs($b) ? abs($a) : abs($b))} { return "NOT:$got" }
  }
  return same
}
proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks; update } }
# wait, with a bound, until `script` answers true: 1 when it did
proc until {script {ms 30000}} {
  set dl [expr {[clock milliseconds] + $ms}]
  while {[clock milliseconds] < $dl} {
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    update
    after 40
  }
  return 0
}

# ---- stand-in executables ---------------------------------------------------
# A shell script in this suite's scratch folder. Asked with `--features` as its
# last word it prints `answer`; with no answer it ends with status 1 and
# prints nothing, as an ngspice without the switch. Started any other way it
# ends with status 1 (a run of it fails at once and writes nothing).
proc fake {name {answer {}}} {
  set p [file join $::scratch $name]
  set f [open $p w]
  puts $f "#!/bin/sh"
  puts $f "last=; for w in \"\$@\"; do last=\$w; done"
  puts $f "if \[ \"\$last\" = \"--features\" \]; then"
  puts $f "  echo f >> '$p.starts'"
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
set ::usen 0
proc use {exe} {
  catch {ase::sim_clear}
  catch {ase::sim_caps_clear}
  incr ::usen
  ase::sim_register tinf2354_$::usen $exe -nospiceinit 1
  ase::sim_select tinf2354_$::usen
  return tinf2354_$::usen
}

# an answer in the executable's own form that states the feature (and the
# schedule of a temperature, for the line that carries both)
set ANS [join [list format=1 version=77 capability.accuracy=1 capability.tran-temp=1 \
  capability.tran-infotimes=1 \
  option.accuracy.type=word option.accuracy.words=conservative,moderate,liberal \
  option.accuracy.default=moderate analysis.tran=1] "\n"]\n
# one that has the switch and does not state the feature
set ANS_NOCAP [join [list format=1 version=70 capability.accuracy=1 capability.tran-temp=1 option.reltol.type=real] "\n"]\n
# one that states a bound on the words of its tran line
set ANS_L12 "${ANS}limit.tran-words=12\n"

# the real executables: the stock one, and one that states the feature (asked
# HERE, by this suite's own start of it)
set STOCK /usr/bin/ngspice
if {[info exists ::env(T2354_STOCK)] && $::env(T2354_STOCK) ne {}} { set STOCK $::env(T2354_STOCK) }
set HASSTOCK [expr {[file executable $STOCK] && ![file isdirectory $STOCK]}]
set STAGED [file join [test_real_home] dev ngspice-ver_55 build-ver_55 stage bin ngspice]
# T2354_NGSPICE names another build to look at first; `none` looks at no build
set CANDS {}
set tn {}
if {[info exists ::env(T2354_NGSPICE)]} { set tn $::env(T2354_NGSPICE) }
if {$tn ne {none}} {
  if {$tn ne {}} { lappend CANDS $tn }
  lappend CANDS $STAGED
}
proc exe_states {exe {cap tran-infotimes}} {
  if {[auto_execok timeout] eq {}} { return 0 }
  if {[catch {exec timeout -k 2 10 $exe -b -n --features < /dev/null 2> /dev/null} out]} { return 0 }
  return [regexp -line "^capability\\.$cap=0*\[1-9\]\[0-9\]*\$" $out]
}
set TEXE {}
foreach c $CANDS {
  if {![file executable $c] || [file isdirectory $c]} { continue }
  if {[exe_states $c]} { set TEXE $c ; break }
}
set STOCKPLAIN [expr {$HASSTOCK && ![exe_states $STOCK]}]
say "note: stock ngspice [expr {$HASSTOCK ? $STOCK : {(none)}}][expr {$HASSTOCK && !$STOCKPLAIN ? { (it states the feature)} : {}}]; an ngspice that states capability.tran-infotimes at a level of 1 or more: [expr {$TEXE ne {} ? $TEXE : {(none)}}]"
# one simulator run of a deck of this suite, by hand: {status output}
proc sim_run {exe deck} {
  set rc [catch {exec timeout -k 5 120 $exe -b $deck < /dev/null 2>@1} out]
  return [list $rc $out]
}

# ---- the bench ---------------------------------------------------------------
# A pulse into a resistor, a capacitor and a diode to ground, and the same
# diode once more inside a subcircuit: the diodes' currents follow the pulse,
# so their values at two times of the run differ.
set NL "* infotimes bench 2354
v1 in 0 pulse(0 1 1n 1n 1n 6n 40n)
r1 in out 1k
c1 out 0 1p
d1 out 0 dmod
x1 out 0 zzsub
.subckt zzsub a b
d2 a mid dmod
r2 mid b 2k
.ends
.model dmod d
.end
"
set OPROW {type op enabled 1}
proc tran {{it {}} args} {
  set r [dict create type tran enabled 1 step 0.1n stop 20n]
  if {$it ne {}} { dict set r infotimes $it }
  foreach {k v} $args { dict set r $k $v }
  return $r
}
proc bench {tag rows {opts {}}} {
  set st [ase::state_default]
  dict set st design [dict create lib zzlib cell tinf view schematic]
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
# the lines of a deck's command block
proc ctl_lines {deck} {
  set out {} ; set in 0
  foreach l [split $deck "\n"] {
    if {$l eq {.control}} { set in 1 ; continue }
    if {$l eq {.endc}} { set in 0 }
    if {$in} { lappend out $l }
  }
  return $out
}
proc tran_lines {deck} {
  set out {}
  foreach l [ctl_lines $deck] { if {[regexp {^\s*(op$|tran )} $l]} { lappend out [string trim $l] } }
  return $out
}
set CAP {Operating points at times (infotimes)}
# the cure a refusal of a word names: of a word that is no number, and of a comma
set CURE_NUM {type each time as a number (5n, 1.5e-6); a design variable is not read here}
set CURE_COMMA {separate the times with spaces, and write a decimal point, not a comma}

# a file of kept operating points in the simulator's own shape (binary, real),
# written by this suite: `rows` is a list of rows, each a list of numbers with
# the time first
proc mkinfo {path vars rows {plot {Infotimes Snapshot}}} {
  set b "Title: * infotimes bench 2354\nDate: Fri Dec 18 10:05:15  2026\nCommand: ngspice-55, Build of a fixture\n"
  append b "Plotname: $plot\nFlags: real\nNo. Variables: [expr {[llength $vars] + 1}]\nNo. Points: [llength $rows]\nVariables:\n"
  append b "\t0\ttime\ttime\n"
  set i 0
  foreach v $vars { append b "\t[incr i]\t[lindex $v 0]\t[lindex $v 1]\n" }
  append b "Binary:\n"
  foreach r $rows { append b [binary format d* $r] }
  return [spit $path $b]
}
set FVARS {{{@d1[gd]} admittance} {{i(@d1[id])} current} {{@d.x1.d2[gd]} admittance} {{i(@d.x1.d2[id])} current} {v(in) voltage} {v(out) voltage} {i(v1) current}}
set FROWS {{2e-9 1.5e-2 3.5e-4 2.5e-3 1.25e-4 1.0 0.62 -7.5e-4}
           {5e-9 1.4e-2 3.4e-4 2.4e-3 1.20e-4 1.0 0.61 -7.4e-4}
           {1.2e-8 2.0e-12 4.0e-15 3.0e-12 6.0e-15 0.0 0.003 -3.0e-6}}
# a results file of the same bench: its transient and an operating point whose
# numbers are none of the kept ones
proc mkraw {path} {
  set b "Title: * infotimes bench 2354\nDate: Fri Dec 18 10:05:15  2026\n"
  append b "Plotname: Transient Analysis\nFlags: real\nNo. Variables: 2\nNo. Points: 2\nVariables:\n\t0\ttime\ttime\n\t1\tv(out)\tvoltage\nBinary:\n"
  append b [binary format d* {0.0 0.0 2e-8 0.003}]
  append b "Title: * infotimes bench 2354\nDate: Fri Dec 18 10:05:15  2026\n"
  append b "Plotname: Operating Point\nFlags: real\nNo. Variables: 5\nNo. Points: 1\nVariables:\n"
  append b "\t0\t@d1\[gd\]\tadmittance\n\t1\ti(@d1\[id\])\tcurrent\n\t2\t@d.x1.d2\[gd\]\tadmittance\n\t3\ti(@d.x1.d2\[id\])\tcurrent\n\t4\tv(out)\tvoltage\n"
  append b "Binary:\n"
  append b [binary format d* {7.0e-3 7.7e-5 8.0e-3 8.8e-5 0.5}]
  return [spit $path $b]
}

# ============================================================================
# SECTION F -- THE REGISTRY, AND WHAT THE FORM READS (every arm)
# ============================================================================
check {F1 the registry is whole with the field in it, and the transient names its field of times, the feature that offers it, the word of the line and the two fields the line reads} \
  [list [s_ans ase::analysis_schema_errors $SIM] [s_ans ase::itimes_field $SIM tran] [s_ans ase::itimes_field $SIM op]] \
  [list {} {field infotimes feature capability.tran-infotimes word infotimes stop stop uic uic} {}]
check {F2 the field's label keeps the word of Cadence's form in view, and the adapter spells the word of the line} \
  [list [s_ans ase::field_caption $SIM tran infotimes] [s_ans ase::backend::ngspice::tran_infotimes infotimes {2n 5n}] \
        [s_ans ase::itimes_spentby $SIM tran]] \
  [list $CAP {infotimes=[2n 5n]} tran_infotimes]
proc says {it args} { return [s_ans ase::itimes_says $::SIM [tran $it {*}$args]] }
set tab {}
foreach {it exp} [list \
    {} {} \
    {   } {} \
    {2n 5n 12n} {3 times: 2n, 5n and 12n} \
    {[2n 5n 12n]} {3 times: 2n, 5n and 12n} \
    {5n} {1 time: 5n} \
    {2n 5n 12n 30n} "4 times: 2n, 5n, 12n and 30n. 1 of them is outside the run (below 0, or later than 'Stop time (s)') and is dropped by the simulator: 30n" \
    {-1n 5n 30n} "3 times: -1n, 5n and 30n. 2 of them are outside the run (below 0, or later than 'Stop time (s)') and are dropped by the simulator: -1n and 30n" \
    {30n 40n} "2 times: 30n and 40n. 2 of them are outside the run (below 0, or later than 'Stop time (s)') and are dropped by the simulator: 30n and 40n. No operating point is kept" \
    {0 20n} {2 times: 0 and 20n} \
    {2n abc} "cannot read 'abc' as a number for '$CAP': $CURE_NUM" \
    {2n,5n} "cannot read '2n,5n' as a number for '$CAP': $CURE_COMMA" \
    {5n tstop} "cannot read 'tstop' as a number for '$CAP': $CURE_NUM" \
    {1,5n} "cannot read '1,5n' as a number for '$CAP': $CURE_COMMA" \
    {5n 5n 12n} {2 times: 5n and 12n} \
    {5n 5e-9 12n 1.2e-8} {2 times: 5n and 12n} \
    {[]} {infotimes has no values: it takes the times at which the values of the devices are kept} \
    {1e999} {infotimes has a time that is not finite: inf s}] {
  set got [says $it]
  if {$got ne $exp} { lappend tab [list $it $got] }
}
check {F3 what the form reads of a list, spelling by spelling: how many times and which; a time named twice, in one spelling or in two, once; those the run will not reach where the stop time is a plain number; the first reason for which a list cannot be read, and with a word that is no number or holds a comma the cure} $tab {}
check {F4 a time of 0 is dropped under initial conditions, and the line says so with the field's own name; a stop time that is no plain number is not judged} \
  [list [says {0 5n} uic 1] [says {5n 30n} stop tstop]] \
  [list "2 times: 0 and 5n. 1 of them is outside the run (below 0, or later than 'Stop time (s)', or 0 with 'Use initial conditions') and is dropped by the simulator: 0" \
        {2 times: 5n and 30n}]
set f12 [dict create known 1 later 0 format 1 lines {capability.tran-infotimes 1 limit.tran-words 12}]
check {F5 an executable that states a bound on the words of its tran line: a list that fits is read, one that does not is refused with the number that fits} \
  [list [s_ans ase::itimes_says $SIM [tran {1n 2n 3n 4n 5n 6n 7n 8n 9n 10n}] $f12] \
        [s_ans ase::itimes_says $SIM [tran {1n 2n 3n 4n 5n 6n 7n 8n 9n 10n 11n}] $f12]] \
  [list {10 times: 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, …} \
        {infotimes has too many times, 11: at most 10 fit on the line of this analysis (the simulator takes at most 12 words behind tran)}]
check {F6 a row with no list, or an empty one, has nothing on: no offence, and no row of the bench counts} \
  [list [s_ans ase::itimes_on $SIM [tran]] [s_ans ase::itimes_on $SIM [tran {  }]] [s_ans ase::itimes_on $SIM [tran {2n}]] \
        [s_ans ase::analysis_emit_check $SIM [tran]] \
        [s_ans ase::itimes_rows $SIM [bench f6 [list $OPROW [tran] [tran 2n] [dict replace [tran 3n] enabled 0]]]]] \
  {0 0 1 {} 2}
check {F7 a list that cannot be read is an offence of the row at every door that checks a row, in the field's own name} \
  [s_ans ase::analysis_emit_check $SIM [tran {2n abc}]] \
  [list [list schedule infotimes "cannot read 'abc' as a number for '$CAP': $CURE_NUM"]]

# ============================================================================
# SECTION D -- THE DECK (every arm)
# ============================================================================
set fcap [fake d_cap $ANS]
use $fcap
set std [bench d1 [list [tran {2n 5n 12n}]]]
set dk [deck_of $std]
check {D1 the word stands behind the tran line's own words, each time as it was typed; square brackets typed round the list give the same line} \
  [list [tran_lines $dk] [tran_lines [deck_of [bench d1b [list [tran {[2n 5n 12n]}]]]]]] \
  [list {{tran 0.1n 20n infotimes=[2n 5n 12n]}} {{tran 0.1n 20n infotimes=[2n 5n 12n]}}]
check {D2 with initial conditions and with a schedule of the temperature on the same line: the line's own words first, then the schedule's, then the times} \
  [list [tran_lines [deck_of [bench d2 [list [tran {2n 5n} uic 1]]]]] \
        [tran_lines [deck_of [bench d2b [list [tran {2n 5n} dynparam 1 param_vec {0 27 10n 127}]]]]]] \
  [list {{tran 0.1n 20n 0 uic infotimes=[2n 5n]}} {{tran 0.1n 20n param=temp param_vec=[0 27 10n 127] infotimes=[2n 5n]}}]
set kf [file join $scratch d1 tinf_ase.infotimes]
set keep {}
foreach l [ctl_lines $dk] {
  if {[regexp {infotimes_plot|\.infotimes|^\s*(un)?set appendwrite|aseit} $l]} { lappend keep $l }
  if {$l eq {end} && [lindex $keep end] eq {  set appendwrite} && [llength $keep] > 2} { lappend keep $l }
}
check {D3 the lines that keep the second plot: where the simulator made one it is written whole into a file of its own beside the results file, by a name beside it and then a move, with appending off for that write and on again after it; the results file is not named in them} \
  $keep \
  [list {set appendwrite} \
        {if $?infotimes_plot} {  unset appendwrite} \
        "  write $kf.tmp {\$infotimes_plot}.all" "  shell mv -f $kf.tmp $kf" \
        {  set appendwrite} {end}]
set dsp [deck_of [bench {d 3b} [list [tran {2n 5n 12n}]]]]
set ksp [file join $scratch {d 3b} tinf_ase.infotimes]
set keepsp {}
foreach l [ctl_lines $dsp] { if {[regexp {aseit|infotimes_plot} $l]} { lappend keepsp [string trim $l] } }
check {D3b a run directory with a space in its name: the two names are handed to the simulator as words of its own, and no line holds the bare path} \
  [list [lsearch -all -inline -glob $keepsp {*infotimes_plot*}] [regexp -all {aseitt|aseitf} [join $keepsp "\n"]] \
        [llength [lsearch -all -glob $keepsp "write $ksp*"]] [llength [lsearch -all -glob $keepsp "shell mv -f $ksp*"]]] \
  [list [list {if $?infotimes_plot} [lindex [lsearch -all -inline -glob $keepsp {write *}] 0]] \
        [regexp -all {aseitt|aseitf} [join $keepsp "\n"]] 0 0]
say "note: D3b the lines for a run directory with a space in its name: $keepsp"
set dk0 [deck_of [bench d4 [list [tran]]]]
check {D4 a transient with no list: nothing of this is in its deck, which is the deck of a row whose field was emptied} \
  [list [regexp -all {infotimes|aseit} [join [ctl_lines $dk0] "\n"]] [expr {$dk0 eq [deck_of [bench d4 [list [tran {  }]]]]}] [tran_lines $dk0]] \
  {0 1 {{tran 0.1n 20n}}}
# a transient long enough for the checkpoint loop
set LONG [dict create type tran enabled 1 step 1n stop 110u infotimes {10u 60u 105u}]
set dkl [deck_of [bench d5 [list $LONG]]]
set loop {} ; set in 0
foreach l [ctl_lines $dkl] {
  if {[regexp {^\s*while } $l]} { set in 1 }
  if {$in} { lappend loop [string trim $l] }
  if {$in && [regexp {^\s*end$} $l] && [llength $loop] > 3 && ![regexp {^\s} $l]} { set in 0 }
}
set li [lsearch -regexp $loop {^shell mv -f .*ckpt}]
check {D5 a transient in checkpointed pieces: inside the loop, behind the checkpoint's own write and move and in front of the line that turns appending on again, the second plot is written and moved into place where there is one} \
  [list [expr {$li >= 0}] [lrange $loop [expr {$li + 1}] [expr {$li + 5}]] [tran_lines $dkl]] \
  [list 1 [list {if $?infotimes_plot} "write [file join $scratch d5 tinf_ase.infotimes.tmp] {\$infotimes_plot}.all" "shell mv -f [file join $scratch d5 tinf_ase.infotimes.tmp] [file join $scratch d5 tinf_ase.infotimes]" {end} {set appendwrite}] \
        {{tran 1n 110u infotimes=[10u 60u 105u]}}]
set dkl0 [deck_of [bench d5 [list [dict remove $LONG infotimes]]]]
set same 1
foreach a [split $dkl "\n"] {
  if {[regexp {infotimes|aseit} $a]} { continue }
  if {[regexp {^\s*(if \$\?infotimes_plot|end|unset appendwrite|set appendwrite)$} $a]} { continue }
  if {[string first "\n$a\n" "\n$dkl0\n"] < 0} { set same 0 }
}
check {D6 the checkpointed deck with a list holds every line of the same deck without one, plus the write of the kept points: a fence by inclusion and by the count of lines (what the loop's own lines are is held by the suites of the checkpoints, and by the real run of row P9)} \
  [list $same [expr {[llength [split $dkl "\n"]] - [llength [split $dkl0 "\n"]]}]] {1 10}
check {D7 two transients with a list each: each line carries its own times} \
  [tran_lines [deck_of [bench d7 [list [tran {2n}] [tran {5n 12n} stop 30n]]]]] \
  {{tran 0.1n 20n infotimes=[2n]} {tran 0.1n 30n infotimes=[5n 12n]}}
# one file per run: the later transient that names times removes the file of
# the earlier one before it runs, so the file is the later one's or none
set d7c [ctl_lines [deck_of [bench d7 [list [tran {2n}] [tran {5n 12n} stop 30n]]]]]
set d7f [file join $::scratch d7 tinf_ase.infotimes]
set i1 [lsearch -exact $d7c {tran 0.1n 20n infotimes=[2n]}]
set i2 [lsearch -exact $d7c {tran 0.1n 30n infotimes=[5n 12n]}]
set irm [lsearch -all -exact $d7c "shell rm -f $d7f"]
check {D7b and the second one removes the kept points of the first before it runs: one line that removes the file, between the two analyses; a deck with one such transient has no such line, and a transient with no list behind one with a list removes nothing} \
  [list [expr {$i1 >= 0 && $i2 > $i1}] [llength $irm] [expr {[lindex $irm 0] > $i1 && [lindex $irm 0] < $i2}] \
        [regexp -all {shell rm -f [^\n]*infotimes} [join [ctl_lines [deck_of [bench d7b [list [tran {2n}]]]]] "\n"]] \
        [regexp -all {shell rm -f [^\n]*infotimes} [join [ctl_lines [deck_of [bench d7c [list [tran {2n}] [tran {} stop 30n]]]]] "\n"]]] \
  {1 1 1 0 0}
check {D7c a time named twice goes onto the line once, in its first spelling} \
  [tran_lines [deck_of [bench d7d [list [tran {5n 5e-9 12n 12n}]]]]] {{tran 0.1n 20n infotimes=[5n 12n]}}
set fno [dict create known 1 later 0 format 1 lines {capability.accuracy 1}]
check {D8 the place that writes the word checks it itself: under an answer that does not state the feature, and for a list that does not read, it raises and writes no line} \
  [list [s_ans ase::itimes_words $SIM $std [tran {2n 5n}] $fno] \
        [s_ans ase::itimes_words $SIM $std [tran {2n abc}] [dict create known 1 later 0 format 1 lines {capability.tran-infotimes 1}]] \
        [s_ans ase::itimes_words $SIM $std [tran] $fno]] \
  [list "RAISED:ase: the tran analysis keeps the devices' operating points at times of the run ($CAP), and no answer of the simulator states capability.tran-infotimes, so no line can be written for it" \
        "RAISED:ase: the tran analysis cannot read 'abc' as a number for '$CAP': $CURE_NUM, so no line can be written for it" {}]

# ============================================================================
# SECTION N -- NOT OFFERED (every arm)
# ============================================================================
if {[catch {
proc refused_run {tag exe rows} {
  use $exe
  set st [bench $tag $rows]
  set rd [ase::rundir $st]
  file mkdir $rd
  set nlf [spit [file join $rd tinf.spice] $::NL]
  set rc [catch {ase::run_deck $st $nlf} err]
  return [list $rc [lindex [split $err "\n"] 0] [lsort [glob -nocomplain -tails -directory $rd *]]]
}
set fnocap [fake n_nocap $ANS_NOCAP]
set fnone [fake n_none]
proc why_nocap {who} {
  return "$who says what it has and does not state capability.tran-infotimes as a level of 1 or more (it states no such line), so this is not offered with it. Choose a build that states it in Setup > Simulators…"
}
set rn1 [refused_run n1 $fnocap [list [tran {2n 5n}]]]
check {N1 an executable that says what it has and does not state the feature: the run is refused before anything is written, in a sentence that names both cures (another build, or the field emptied)} \
  $rn1 \
  [list 1 "ase: the tran analysis (tran1) keeps the devices' operating points at times of the run ($CAP): [why_nocap $fnocap], or empty '$CAP'" {tinf.spice}]
check {N1b the sentence for the window says that nothing ran and where to cure it} \
  [regexp "^Not run: the tran analysis \\(tran1\\) keeps the devices' operating points at times of the run .*, or empty '.*'\\. Nothing was written or started.* Correct it in Analyses > Choose…\$" \
     [s_ans ase::preflight_kept_why [lindex $rn1 1] run 0]] 1
set cst [bench n1c [list [tran {2n 5n}]]]
dict set cst sweep [dict create enabled 1 axes [list [dict create kind temp values {27 50}]]]
check {N1c a campaign on that bench is refused with the conclusion first and the same clause, which ends with its cures, behind it} \
  [lsearch -all -inline -index 0 [s_ans ase::campaign_refusals $SIM $cst] noanalysis] \
  [list [list noanalysis refuse "no point would run: the tran analysis (tran1) keeps the devices' operating points at times of the run ($CAP): [why_nocap $fnocap], or empty '$CAP'" {}]]
set rn2 [refused_run n2 $fnone [list [tran {2n 5n}]]]
check {N2 an executable without the switch: refused the same way, before anything is written} \
  [list [lindex $rn2 0] [string match "ase: the tran analysis (tran1) keeps the devices' operating points at times of the run ($CAP): $fnone gives no readable answer when asked what it has*, or empty '$CAP'" [lindex $rn2 1]] [lindex $rn2 2]] \
  {1 1 tinf.spice}
use $fnocap
check {N3 the deck's own writer refuses it too, and renders nothing} \
  [string match "RAISED:ase: the tran analysis (tran1) keeps the devices' operating points at times of the run ($CAP): *; nothing was rendered" [deck_of [bench n3 [list [tran {2n 5n}]]]]] 1
set stn [bench n4 [list $OPROW [tran {2n 5n 12n}]]]
set txt [ase::state_serialize $stn]
ase::state_save [file join $scratch n4.state] $stn
check {N4 a state that carries times keeps them whatever the executable: written and read back, the row holds its list} \
  [list [regexp {infotimes} $txt] [dget [lindex [ase::state_get [s_ans ase::state_load [file join $scratch n4.state]] analyses] 1] infotimes]] \
  {1 {2n 5n 12n}}
check {N5 the cure the sentence names: with the field emptied the same bench renders its deck on that executable, with the plain line} \
  [tran_lines [deck_of [bench n5 [list [tran {  }]]]]] {{tran 0.1n 20n}}
} serr]} { say "FAIL: section N raised -> {[lindex [split $serr "\n"] 0]} : FAIL" ; catch {say "      [string range $::errorInfo 0 700]"} ; incr fail }

# ============================================================================
# SECTION O -- THE STATES OF BEFORE (every arm)
# ============================================================================
if {[catch {
use $fcap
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
    if {[dict exists $r infotimes]} { set had 1 }
  }
  if {$had} { lappend withkey [file tail $f] }
  ## what a save of the loaded state writes names the field only where the file did
  if {[regexp -all {infotimes} [ase::state_serialize $st]] != [regexp -all {infotimes} [slurp $f]]} { lappend gained [file tail $f] }
  if {[llength [s_ans ase::itimes_rows $SIM $st]]} { lappend asks [file tail $f] }
}
say "note: O1 read $nfiles state files with $nrows analysis rows"
check {O1 the states of before were read: at least one file, at least one row} \
  [list [expr {$nfiles > 0}] [expr {$nrows > 0}]] {1 1}
check {O2 none of them holds the field, none asks a run's door for the executable on its account, and a save of none of them gains it} \
  [list $withkey $asks $gained] {{} {} {}}
} serr]} { say "FAIL: section O raised -> {[lindex [split $serr "\n"] 0]} : FAIL" ; incr fail }

# ============================================================================
# SECTION K -- THE FILE (every arm)
# ============================================================================
if {[catch {
set stk [bench k1 [list [tran {2n 5n 12n}]]]
set rdk [ase::rundir $stk]
file mkdir $rdk
check {K1 the file is beside the results file, under the bench's name; the name the deck writes first is beside it; neither ends in the results file's extension} \
  [list [s_ans ase::itimes_path $stk] [s_ans ase::itimes_tmp_path $stk] \
        [s_ans ase::itimes_op_path [file join $rdk tinf_ase.infotimes]] \
        [s_ans ase::itimes_op_is [file join $rdk tinf_ase.infotimes.op]] [s_ans ase::itimes_op_is [file join $rdk tinf_ase.raw]]] \
  [list [file join $rdk tinf_ase.infotimes] [file join $rdk tinf_ase.infotimes.tmp] [file join $rdk tinf_ase.infotimes.op] 1 0]
set kfile [mkinfo [file join $rdk tinf_ase.infotimes] $FVARS $FROWS]
spit [file join $rdk tinf_ase.raw] {}
set sc [s_ans ase::itimes_scan $kfile 1]
check {K2 the reader gives the times the file holds, the variables under their own names and types, and one row's numbers as they are in the file} \
  [list [s_ans ase::itimes_times $kfile] [llength [dget $sc vars]] [lindex [dget $sc vars] 1] [nums [dget $sc row] [lrange [lindex $FROWS 1] 1 end]] \
        [s_ans ase::itimes_file_of [file join $rdk tinf_ase.raw]] [s_ans ase::itimes_file_of [file join $rdk other_ase.raw]]] \
  [list {2e-9 5e-9 1.2e-8} 7 {{i(@d1[id])} current} same $kfile {}]
set cut [spit [file join $scratch cut.infotimes] [string range [slurp $kfile] 0 end-9]]
set other [mkinfo [file join $scratch other.infotimes] $FVARS $FROWS {Transient Analysis}]
check {K3 a file whose bytes are fewer than its header counts (a write cut short), a file that holds another plot, no file and a folder give no time} \
  [list [s_ans ase::itimes_times $cut] [s_ans ase::itimes_times $other] [s_ans ase::itimes_times [file join $scratch nofile]] [s_ans ase::itimes_times $scratch]] \
  {{} {} {} {}}
check {K4 the times are said as the form writes them, and a time is found among the kept ones as a number} \
  [list [s_ans ase::itimes_fmt 2e-9] [s_ans ase::itimes_fmt 1.2000000000000002e-8] [s_ans ase::itimes_fmt 1.5e-6] [s_ans ase::itimes_fmt 0.002] [s_ans ase::itimes_fmt 0] [s_ans ase::itimes_fmt 3] \
        [s_ans ase::itimes_index {2e-9 5e-9 1.2000000000000002e-8} 1.2e-8] [s_ans ase::itimes_index {2e-9 5e-9} 1.2e-8]] \
  {2n 12n 1.5u 2m 0 3 2 -1}
set opf [file join $rdk tinf_ase.infotimes.op]
set tw [s_ans ase::itimes_op_write $kfile 2 $opf]
check {K5 the file of one point made from a row: one plot `Operating Point` of one point, every variable of the row but the time under its own name with the row's own number; nothing is left beside it} \
  [list $tw [s_ans ase::cap_raw_plots $opf] [dget [lindex [s_ans ase::raw_scalars $opf] 0 1] {i(@d1[id])}] \
        [lsort [glob -nocomplain -tails -directory $rdk *]]] \
  [list 1.2e-8 [list [list {Operating Point} 1 {{@d1[gd]} {i(@d1[id])} {@d.x1.d2[gd]} {i(@d.x1.d2[id])} v(in) v(out) i(v1)}]] 4e-15 \
        {tinf_ase.infotimes tinf_ase.infotimes.op tinf_ase.raw}]
set rof [file join $scratch ro]
file mkdir $rof
file attributes $rof -permissions 0555
set k6 [s_ans ase::itimes_op_write $kfile 0 [file join $rof x.infotimes.op]]
file attributes $rof -permissions 0755
check {K6 a row the file does not hold, and a folder that takes no file: each is a raise with a plain reason, and nothing is left behind} \
  [list [s_ans ase::itimes_op_write $kfile 3 $opf] [string match {RAISED:*permission denied*} $k6] [glob -nocomplain -directory $rof *]] \
  [list {RAISED:tinf_ase.infotimes holds no such time} [expr {[file writable /proc/version] ? [string match {RAISED:*permission denied*} $k6] : 1}] {}]
set art [s_ans ase::saved_artifacts $stk]
set copied {}
foreach e [dget $art copy] { lappend copied [lindex $e 1] }
check {K7 Results > Save copies the file with the result it belongs to, and not the file of one point made for the schematic} \
  [list [expr {{tinf_ase.infotimes} in $copied}] [expr {{tinf_ase.infotimes.op} in $copied}]] {1 0}
use $fcap
spit [file join $rdk tinf_ase.infotimes.tmp] x
set nlk [spit [file join $rdk tinf.spice] $NL]
set rck [catch {ase::wait [ase::run_deck [bench k1 [list [tran]]] $nlk]} ek]
check {K8 a run deletes the file of the run before it, the name beside it and the file of one point, before it starts its simulator: a transient with no list leaves none of them} \
  [list $rck [file exists $kfile] [file exists $kfile.tmp] [file exists $opf]] {0 0 0 0}
} serr]} { say "FAIL: section K raised -> {[lindex [split $serr "\n"] 0]} : FAIL" ; catch {say "      [string range $::errorInfo 0 700]"} ; incr fail }

# ============================================================================
# SECTION A -- THE ENTRY (every arm; the kept points are a file this suite wrote)
# ============================================================================
if {[catch {
set ::t_echo {}
rename ::ase::echo ::ase::t_echo_real
proc ::ase::echo {args} { lappend ::t_echo [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return }
proc echoed {script} {
  set ::t_echo {}
  set r [uplevel #0 $script]
  return $r
}
proc said {pat} {
  set o {}
  foreach l $::t_echo { if {[string match $pat $l]} { lappend o $l } }
  return $o
}
# the sheets: a symbol of a type of this suite, placed once on the top sheet
# and once inside a block of it
set lib [file join $scratch aselib]
file mkdir [file join $lib tinf schematic] [file join $scratch flat]
spit [file join $scratch flat zzdio.sym] "v {xschem version=3.4.8 file_version=1.3}
G {}
K {type=zztinfdio
format=\"@name @pinlist @model\"
template=\"name=D1 model=dmod\"}
V {}
S {}
E {}
L 4 -10 -10 10 -10 {}
L 4 10 -10 10 10 {}
L 4 10 10 -10 10 {}
L 4 -10 10 -10 -10 {}
"
spit [file join $scratch flat zzsub.sym] "v {xschem version=3.4.8 file_version=1.3}
G {}
K {type=subcircuit
format=\"@name @pinlist @symname\"
template=\"name=x1\"}
V {}
S {}
E {}
L 4 -20 -20 20 -20 {}
L 4 20 -20 20 20 {}
L 4 20 20 -20 20 {}
L 4 -20 20 -20 -20 {}
"
spit [file join $scratch flat zzsub.sch] "v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {[file join $scratch flat zzdio.sym]} 0 0 0 0 {name=D2}
"
set SCH [spit [file join $lib tinf schematic tinf.sch] "v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
C {[file join $scratch flat zzdio.sym]} 0 0 0 0 {name=D1}
C {[file join $scratch flat zzsub.sym]} 200 0 0 0 {name=x1}
"]
spit [file join $scratch library.defs] "DEFINE aselib $lib\n"
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
proc tinf_dev {instname model path pfx} {
  set n [string tolower $instname]
  if {$path eq {}} { return "@$n" }
  return "@d.${path}$n"
}
catch {op_annot::register zztinfdio [list devproc tinf_dev params {{id id 0} {gd gd 1}}]}
# what the sheet paints for one instance, as one line
proc block {{inst D1}} {
  set r {}
  catch {set r [::op_annot::text $inst]}
  set r [string map [list "\n" { | }] [string trim $r]]
  regsub -all { +} $r { } r
  return $r
}
proc mask {} { set m -1 ; catch {set m [xschem get annot_show]} ; return $m }
set AOK 1
if {[catch {
  library_new_view aselib tinf ngspice_state1 ngspice_state1
  set spath [xschem cellview_path aselib/tinf ngspice_state1]
  if {$spath eq {}} { error "the state view did not resolve" }
  set K [ase::session_key aselib tinf ngspice_state1]
  ase::session_open $K [file normalize $spath]
  xschem load $SCH
  catch {xschem set annot_show 0}
} fixerr]} {
  set AOK 0
  say "FAIL: A0 the fixture of section A -> {$fixerr} : FAIL" ; incr fail
}
# the session's bench in a run directory of its own, with a list of times
proc sess {tag rows} {
  set st [ase::session_state $::K]
  dict set st rundir [file join $::scratch $tag]
  dict set st simulator ngspice
  dict set st analyses $rows
  dict set st sweep {}
  ase::session_update $::K $st
  file mkdir [file join $::scratch $tag]
  return [ase::session_state $::K]
}
proc show {t} { return [echoed [list ase::ui::annot_top_show $::K $t]] }
set UP {ase: the schematic shows the transient's operating points at %s (Transient Operating Points, one of %d %s the run kept). Untick the entry for the run's operating point.}
# what is said of a result that kept no operating point of its transient: where
# nothing says what its run named (both cures), and where its run named no time
set FORMQ "the transient's form (Analyses > Choose…, tran, '$CAP')"
set NONE_HEAD {the result in view kept no operating points of its transient}
set NONE_BOTH "$NONE_HEAD. Where its run named no times, name them in $FORMQ and run again (the stop time, named there as a time, keeps the final point); where it named times, let the run go on past the first of them, or name an earlier one."
set NONE_NAME "$NONE_HEAD. Name the times in $FORMQ and run again; the stop time, named there as a time, keeps the final point."
set NONE_DROPS {the simulator drops a time below 0 or later than the stop time, and 0 with initial conditions}
if {$AOK} {
set sta [sess a1 [list $OPROW [tran {2n 5n 12n}]]]
set rda [ase::rundir $sta]
set AF [mkinfo [file join $rda tinf_ase.infotimes] $FVARS $FROWS]
mkraw [file join $rda tinf_ase.raw]
check {A1 the fixture: the session's result in view names the file of kept points beside its results file, and it holds three times; nothing is on the sheet} \
  [list [s_ans ase::ui::annot_top_src $K] [s_ans ase::itimes_times [s_ans ase::ui::annot_top_src $K]] [mask] [block] [s_ans ase::ui::annot_top_is $K]] \
  [list $AF {2e-9 5e-9 1.2e-8} 0 {id = | gd =} 0]
set r2 [show 2e-9]
set b2 [block]
set v2 [s_ans xschem raw value {i(@d1[id])} -1]
check {A2 the values of the first kept time go on the sheet: the device's block begins with the time and holds that time's numbers; `Operating Point info` is on; the session says which time is up, in the sentence, behind `State:` and to whoever asks} \
  [list $r2 $b2 $v2 [expr {[mask] & 1}] [said {ase: the schematic shows*}] [s_ans ase::ui::annot_top_time $K] [s_ans ase::ui::annot_top_suffix $K] \
        [file tail [s_ans xschem raw rawfile]]] \
  [list 1 {time = 2n | id = 350u | gd = 15m} 0.00035 1 [list [format $UP 2n 3 times]] 2n { — sheet: transient at 2n} tinf_ase.infotimes.op]
set r12 [show 1.2e-8]
set b12 [block]
check {A3 another kept time: the block shows that time and its numbers, which are not the first time's} \
  [list $r12 $b12 [expr {$b12 ne $b2}] [s_ans ase::ui::annot_top_time $K]] \
  [list 1 {time = 12n | id = 4f | gd = 2p} 1 12n]
set r5 [show 5n]
set b5n [block]
set rx [show soon]
check {A3b the door takes a time as the form writes it (5n) as well as in seconds; a word that is no time is refused with the times the result holds, and the sheet keeps what it showed} \
  [list $r5 $b5n $rx [said {ase: Transient Operating Points*}] [block]] \
  [list 1 {time = 5n | id = 340u | gd = 14m} 0 \
        [list {ase: Transient Operating Points: the result in view holds no operating points at soon. It holds them at 2n, 5n and 12n: pick the entry again and choose one of those.}] \
        {time = 5n | id = 340u | gd = 14m}]
show 1.2e-8
catch {xschem unselect_all}
catch {xschem select instance x1}
catch {xschem descend}
set bsub [block D2]
set where [xschem get sch_path]
catch {xschem go_back}
check {A4 one level down, in the block: the device there shows the same time and its own numbers of that time} \
  [list $where $bsub] [list .x1. {time = 12n | id = 6f | gd = 3p}]
set before [lsort [glob -nocomplain -tails -directory $rda *]]
set r9 [show 9e-9]
check {A5 a time the result does not hold is refused in one sentence that names the times it holds, and the sheet keeps what it showed} \
  [list $r9 [said {ase: Transient Operating Points*}] [block] [s_ans ase::ui::annot_top_time $K]] \
  [list 0 [list {ase: Transient Operating Points: the result in view holds no operating points at 9n. It holds them at 2n, 5n and 12n: pick the entry again and choose one of those.}] \
        {time = 12n | id = 4f | gd = 2p} 12n]
# the results are written again with other numbers at the same times
set FROWS2 {{2e-9 1.5e-2 9.9e-4 2.5e-3 1.25e-4 1.0 0.62 -7.5e-4}
            {5e-9 1.4e-2 3.4e-4 2.4e-3 1.20e-4 1.0 0.61 -7.4e-4}
            {1.2e-8 2.0e-12 5.0e-15 3.0e-12 6.0e-15 0.0 0.003 -3.0e-6}}
after 1100
mkinfo $AF $FVARS $FROWS2
set stale [block]
catch {ase::ui::annot_ensure_loaded $K}
check {A6 the file of kept points is written again (a run has ended) while the entry is ticked: at the next question about the sheet's numbers the values are made again from it, at the same time} \
  [list $stale [block] [s_ans ase::ui::annot_top_time $K]] \
  [list {time = 12n | id = 4f | gd = 2p} {time = 12n | id = 5f | gd = 2p} 12n]
# a run that reached only the first two times
after 1100
mkinfo $AF $FVARS [lrange $FROWS2 0 1]
echoed [list catch [list ase::ui::annot_ensure_loaded $K]]
check {A7 a result that did not keep the chosen time: the entry goes off with one sentence, and the sheet shows the run's operating point, with no row of a time} \
  [list [said {ase: Transient Operating Points at*}] [s_ans ase::ui::annot_top_is $K] [block] [file tail [s_ans xschem raw rawfile]]] \
  [list [list {ase: Transient Operating Points at 12n went off the schematic: the result in view did not keep that time.}] 0 \
        {id = 77u | gd = 7m} tinf_ase.raw]
show 5e-9
set b5 [block]
set ::ase::ui::annot($K,top) 0
set opf8 [file normalize [file join $rda tinf_ase.infotimes.op]]
set cap8a [info exists ::op_annot::tcaption($opf8)]
echoed [list ase::ui::annot_top_picked $K]
check {A8 the entry unticked: the run's operating point is back under `Operating Point info`, which stays on; no row of a time, nothing behind `State:`; one sentence says that the values went off and why} \
  [list $b5 [block] [expr {[mask] & 1}] [s_ans ase::ui::annot_top_suffix $K] [s_ans ase::ui::annot_top_is $K] [said {ase: Transient Operating Points*}]] \
  [list {time = 5n | id = 340u | gd = 14m} {id = 77u | gd = 7m} 1 {} 0 \
        [list {ase: Transient Operating Points at 5n went off the schematic: the entry was unticked.}]]
set ::ase::ui::annot($K,top) 0
echoed [list ase::ui::annot_top_picked $K]
check {A8b the caption of the file goes with the tick (the file itself stays in the run directory until the next run), and an entry unticked once more says nothing} \
  [list $cap8a [info exists ::op_annot::tcaption($opf8)] [file exists $opf8] [said {ase: Transient Operating Points*}]] {1 0 1 {}}
mkinfo $AF $FVARS [lrange $FROWS2 0 0]
set ::ase::ui::annot($K,top) 1
set r1 [echoed [list ase::ui::annot_top_picked $K]]
check {A9 a result that kept one time: the entry asks nothing and puts that time up} \
  [list $r1 [block] [said {ase: the schematic shows*}]] \
  [list 1 {time = 2n | id = 990u | gd = 15m} [list [format $UP 2n 1 time]]]
set ::ase::ui::annot($K,top) 0
ase::ui::annot_top_picked $K
if {[s_ans ase::ui::window_for $K] eq {} || [string match RAISED:* [s_ans ase::ui::window_for $K]]} {
  mkinfo $AF $FVARS $FROWS2
  set ::ase::ui::annot($K,top) 1
  set rq [echoed [list ase::ui::annot_top_picked $K]]
  check {A9b the entry itself with several kept times in a session that has no window: nothing can be asked, and one sentence names the times and the door that takes one} \
    [list $rq [said {ase: Transient Operating Points*}] [s_ans ase::ui::annot_top_is $K]] \
    [list 0 [list "ase: Transient Operating Points: the result in view holds operating points at 2n, 5n and 12n, and this session has no window to ask in which of them is wanted. Name one: ase::ui::annot_top_show $K <seconds>."] 0]
}
file delete $AF
set ::ase::ui::annot($K,top) 1
set r0 [echoed [list ase::ui::annot_top_picked $K]]
check {A10 the entry pressed for a result that kept no operating point of its transient, where nothing beside the result says what its run named: one sentence that names both cures, no tick, and the sheet shows the run's operating point} \
  [list $r0 [said {ase: Transient Operating Points*}] [s_ans ase::ui::annot_top_is $K] [block]] \
  [list 0 [list "ase: Transient Operating Points: $NONE_BOTH"] \
        0 {id = 77u | gd = 7m}]
# a saved result: the values are the saved one's, the file of one point is the session's
mkinfo $AF $FVARS $FROWS
set sv [s_ans ase::saved_save $K kept1 {} {} 0]
set sroot [file join $rda saved]
set sdir [lindex [glob -nocomplain -directory $sroot -types d */*/*] 0]
if {$sdir eq {}} { set sdir [lindex [glob -nocomplain -directory $sroot -types d *] 0] }
mkinfo $AF $FVARS $FROWS2
catch {ase::result_sel_note $K [file join $sdir tinf_ase.raw]}
set tree0 [lsort [glob -nocomplain -tails -directory $sdir *]]
set rs [show 2e-9]
check {A11 a saved result in view: the kept points are the saved result's own (not the live run's), and the file of one point is made in the session's run directory, never in the saved folder} \
  [list [expr {$sdir ne {}}] [expr {{tinf_ase.infotimes} in $tree0}] [s_ans ase::ui::annot_top_src $K] $rs [block] \
        [expr {[lsort [glob -nocomplain -tails -directory $sdir *]] eq $tree0}] [file exists [file join $rda tinf_ase.infotimes.op]]] \
  [list 1 1 [file join $sdir tinf_ase.infotimes] 1 {time = 2n | id = 350u | gd = 15m} 1 1]
catch {ase::result_sel_forget $K}
catch {ase::ui::annot_ensure_loaded $K 1}
check {A12 back on the live run: the values at the same time are made again from the live run's file} \
  [list [s_ans ase::ui::annot_top_src $K] [block]] [list $AF {time = 2n | id = 990u | gd = 15m}]
# the design is not the sheet in the window
set ::ase::ui::annot($K,top) 0
ase::ui::annot_top_picked $K
xschem load [file join $scratch flat zzsub.sch]
set rn [show 2e-9]
xschem load $SCH
check {A13 the session's design is in no window: refused in one sentence that names the cure} \
  [list $rn [said {ase: Transient Operating Points*}]] \
  [list 0 [list {ase: Transient Operating Points: this session's design window is not open, or the editor could not go to it now, so nothing was put on a schematic. Open it with Session > Design Window and pick the entry again.}]]
# the deck is written again and no run of it has kept points: an earlier run's are not used
show 2e-9
set dkf [s_ans ase::deck_file [ase::session_state $K]]
spit $dkf "* a deck written after the kept points\n.end\n"
file mtime $dkf [expr {[file mtime $AF] + 5}]
echoed [list catch [list ase::ui::annot_ensure_loaded $K]]
set off1 [said {ase: Transient Operating Points at*}]
set rst [show 2e-9]
check {A13b kept points of an earlier run than the deck now on disk: the values that were up go off with one sentence, and the entry refuses them with the sentence the results file of such a run gets, which names the cure} \
  [list $off1 [s_ans ase::ui::annot_top_is $K] $rst [said {ase: Transient Operating Points*}] [string match {time =*} [block]]] \
  [list [list {ase: Transient Operating Points at 2n went off the schematic: its kept points are from an earlier run than the circuit now on screen.}] 0 0 \
        [list {ase: Transient Operating Points: tinf_ase.infotimes is from an earlier run than the circuit now on screen, so it was not used. Run the simulation again first.}] 0]
file delete $dkf
# a run directory that takes no file
show 2e-9
file attributes $rda -permissions 0555
set rw [show 5e-9]
file attributes $rda -permissions 0755
if {[file writable /proc/version]} {
  say "skip: A14 -- this run writes where it has no permission (the folder that takes no file cannot be made): the refusal of a run directory that cannot be written was not tried"
} else {
  check {A14 the run directory cannot be written: refused in one sentence that names the cure; the tick goes and the sheet shows the run's operating point, never the values of the time before under no name} \
    [list $rw [string match {ase: Transient Operating Points: the values could not be put on the schematic (*permission denied*). Check that the run directory (Setup > Run Directory…) can be written, and pick the entry again.} [lindex [said {ase: Transient Operating Points*}] 0]] \
          [s_ans ase::ui::annot_top_is $K] [block]] \
    [list 0 1 0 {id = 77u | gd = 7m}]
}
# the time over a block is asked for by a proc of its own beside the one that
# paints (which asks the window nothing new: row D9 of
# test_op_param_store_1245 counts its questions)
set rp [show 12e-9]
set h3 [list [catch {op_annot::_tcaption_here} r] $r [string match {time = 12n*} [block]]]
set cap0 [array get ::op_annot::tcaption]
array unset ::op_annot::tcaption
array set ::op_annot::tcaption {}
set h1 [list [catch {op_annot::_tcaption_here} r] $r [string match {time =*} [block]]]
set ::op_annot::tcaption(/no/such/folder/of_no_run.raw) 9n
set h2 [list [catch {op_annot::_tcaption_here} r] $r [string match {time =*} [block]]]
array unset ::op_annot::tcaption
array set ::op_annot::tcaption $cap0
check {A15 the time over a block is asked for by a proc of its own, which cannot raise: for the file this window paints from it answers the time; with no file of a kept time recorded it answers nothing and no block has the row; and with one recorded that this window does not paint from, the same} \
  [list $rp $h3 $h1 $h2] {1 {0 12n 1} {0 {} 0} {0 {} 0}}
# THE TICK AND THE WORDS BEHIND `State:` ARE ONE ANSWER, and it is "the values
# are on the sheet": not while the design's mask shows nothing of an operating
# point, and not while the design's window shows another sheet
show 12e-9
set sh1 [list [s_ans ase::ui::annot_top_shown $K] [s_ans ase::ui::annot_top_suffix $K]]
set m0 [mask]
catch {xschem set annot_show 0}
set sh2 [list [s_ans ase::ui::annot_top_shown $K] [s_ans ase::ui::annot_top_suffix $K] [s_ans ase::ui::annot_top_is $K]]
catch {xschem set annot_show 2}
set sh3 [list [s_ans ase::ui::annot_top_shown $K] [s_ans ase::ui::annot_top_suffix $K]]
catch {xschem set annot_show $m0}
xschem load [file join $scratch flat zzsub.sch]
set sh4 [list [s_ans ase::ui::annot_top_shown $K] [s_ans ase::ui::annot_top_suffix $K]]
xschem load $SCH
catch {xschem set annot_show $m0}
catch {ase::ui::annot_ensure_loaded $K}
set sh5 [list [s_ans ase::ui::annot_top_shown $K] [s_ans ase::ui::annot_top_suffix $K] [string match {time = 12n*} [block]]]
check {A16 the tick and the words behind `State:` are one answer, "the values are on the sheet": on with the values up; off while the design's mask shows nothing of an operating point (the record of the time stands); on again with the node voltages alone; off while the design's window shows another sheet; on again with the design back and its values} \
  [list $sh1 $sh2 $sh3 $sh4 $sh5] \
  [list {1 { — sheet: transient at 12n}} {0 {} 1} {1 { — sheet: transient at 12n}} {0 {}} {1 { — sheet: transient at 12n} 1}]
# a file of one point that is not this session's doing is on the window: the
# question about the sheet's numbers takes it off
set ::ase::ui::annot($K,top) 0
echoed [list ase::ui::annot_top_picked $K]
set fop [file join $scratch foreign_ase.infotimes.op]
set fw [s_ans ase::itimes_op_write $AF 0 $fop]
set fa [s_ans op_annot::db_attach $fop {}]
set f1 [list [s_ans ase::itimes_op_is [file normalize $fop]] [file tail [s_ans xschem raw rawfile]]]
set fh [s_ans ase::ui::annot_top_here $K]
catch {ase::ui::annot_ensure_loaded $K}
check {A17 a file of one kept time that this session did not put on the window (no tick of it stands): the question about the sheet's numbers answers that it is to go, and the run's operating point is on the sheet after it} \
  [list [lindex $fa 0] $f1 $fh [file tail [s_ans xschem raw rawfile]] [block]] \
  [list 1 {1 foreign_ase.infotimes.op} drop tinf_ase.raw {id = 77u | gd = 7m}]
# another session on the same design puts its own values up: one window, one
# result, and the session that loses its values says so
if {[catch {
  if {![file isdirectory [file join $lib tinf ngspice_state2]]} { library_new_view aselib tinf ngspice_state2 ngspice_state1 }
  set K2 [ase::session_key aselib tinf ngspice_state2]
  ase::session_open $K2 [file normalize [xschem cellview_path aselib/tinf ngspice_state2]]
  set s2 [ase::session_state $K2]
  dict set s2 rundir $rda ; dict set s2 simulator ngspice ; dict set s2 analyses [list $OPROW [tran {2n 5n 12n}]] ; dict set s2 sweep {}
  ase::session_update $K2 $s2
} k2err]} { set K2 {} ; say "note: A18 the second session did not come up: $k2err" }
show 2e-9
set ::t_echo {}
set r18 [s_ans ase::ui::annot_top_show $K2 5e-9]
check {A18 a second session on the same design puts the values of its own time on the window while this one's are up: this session's tick and its words behind `State:` go, it says once that another window did it, and the sheet shows the other session's time} \
  [list $r18 [s_ans ase::ui::annot_top_is $K] [s_ans ase::ui::annot_top_suffix $K] [s_ans ase::ui::annot_top_is $K2] \
        [said {ase: Transient Operating Points at*}] [string match {time = 5n*} [block]]] \
  [list 1 0 {} 1 [list {ase: Transient Operating Points at 2n went off the schematic: another ASE-L window put its own values on that schematic.}] 1]
catch {ase::ui::annot_top_off $K2}
catch {ase::session_close $K2}
# what is said after a run that did not finish, and after a point of a campaign
set st19 [bench a19 [list [tran {2n 5n}]]]
file mkdir [ase::rundir $st19]
set f19 [s_ans ase::itimes_path $st19]
mkinfo $f19 $FVARS [lrange $FROWS 0 0]
set k19 "the transient kept its devices' operating points at 1 of the 2 times named in '$CAP' (2n)"
set door19 {Results > Annotate > Transient Operating Points puts them on the schematic.}
set r19 [list [s_ans ase::itimes_report $SIM $st19 {} {}] [s_ans ase::itimes_report $SIM $st19 {} failed] [s_ans ase::itimes_report $SIM $st19 {} stopped]]
file delete $f19
lappend r19 [s_ans ase::itimes_report $SIM $st19 {} failed] [s_ans ase::itimes_report $SIM $st19 {} stopped] [s_ans ase::itimes_report $SIM $st19 {} {}]
check {A19 what is said after the run says how the run ended where it did not finish: the points were kept before it failed, or before it was stopped; and with none kept, that a run that fails or is stopped keeps what its last checkpoint wrote} \
  $r19 \
  [list [list "$k19. $door19"] [list "$k19 before it failed. $door19"] [list "$k19 before it was stopped. $door19"] \
        [list "the transient kept no operating point of its devices: the run failed before any of the 2 times named in '$CAP' was written (a run that fails keeps what its last checkpoint wrote, and a run too short for checkpoints nothing)."] \
        [list "the transient kept no operating point of its devices: the run was stopped before any of the 2 times named in '$CAP' was written (a run that is stopped keeps what its last checkpoint wrote)."] \
        [list "the transient kept no operating point of its devices: the run reached none of the 2 times named in '$CAP' (a time outside the run)."]]
# every named time outside the transient, and the run did not finish
set st19o [bench a19o [list [tran {30n 40n}]]]
set st19v [bench a19v [list [tran {30n 40n} stop tend]]]
set st19w [bench a19w [list [tran {30n}]]]
set SIMW {Warning: infotimes: 2 of 2 times are outside the run and are dropped, the first of them 3e-08 s}
set OUT2 "the transient kept no operating point of its devices: all 2 times named in '$CAP' lie outside the transient, so there was no operating point to keep before the run"
check {A19b every named time lies behind the stop time and the run did not finish (a later analysis failed, a Stop): the sentence says that the times lie outside the transient, not that the run failed or was stopped before them; with one time named, in the singular; a run that finished says what it said} \
  [list [s_ans ase::itimes_report $SIM $st19o {} failed] [s_ans ase::itimes_report $SIM $st19o {} stopped] \
        [s_ans ase::itimes_report $SIM $st19w {} failed] [s_ans ase::itimes_report $SIM $st19o {} {}]] \
  [list [list "$OUT2 failed."] [list "$OUT2 was stopped."] \
        [list "the transient kept no operating point of its devices: the time named in '$CAP' lies outside the transient, so there was no operating point to keep before the run failed."] \
        [list "the transient kept no operating point of its devices: the run reached none of the 2 times named in '$CAP' (a time outside the run)."]]
check {A19c where the row cannot tell (its stop time is no plain number) the simulator's own line decides: all of the times dropped is the same sentence; some of them dropped, or no line, is the sentence of a run that failed before its times} \
  [list [lindex [s_ans ase::itimes_report $SIM $st19v "$SIMW\n" failed] end] \
        [string match {*the run failed before any of the 2 times named in*} [lindex [s_ans ase::itimes_report $SIM $st19v "Warning: infotimes: 1 of 2 times are outside the run and are dropped, the first of them 4e-08 s\n" failed] end]] \
        [string match {*the run failed before any of the 2 times named in*} [lindex [s_ans ase::itimes_report $SIM $st19v {} failed] end]]] \
  [list "$OUT2 failed." 1 1]
set st19t [bench a19t [list [tran {30n 40n} stop tend] [tran {35n 45n} stop tend]]]
set st19t1 [bench a19t1 [list [tran {30n 40n} stop tend enabled 0] [tran {35n 45n} stop tend]]]
set row19t [lindex [dict get $st19t analyses] 1]
check {A19d with two enabled analyses that name times the simulator's line may be the other one's: it is not taken, and the sentence is the one of a run that failed before its times; with the first of the two disabled the same line is taken} \
  [list [s_ans ase::itimes_all_outside $SIM $st19t $row19t "$SIMW\n"] \
        [string match {*the run failed before any of the 2 times named in*} [lindex [s_ans ase::itimes_report $SIM $st19t "$SIMW\n" failed] end]] \
        [s_ans ase::itimes_all_outside $SIM $st19t1 $row19t "$SIMW\n"]] {0 1 1}
set st20 $st19
dict set st20 sweep [dict create point {1} index 0]
mkinfo $f19 $FVARS [lrange $FROWS 0 0]
check {A20 after a point of a campaign the sentence names the point's folder, where the points are, and not the entry of Results > Annotate, which reads a plain run's points} \
  [s_ans ase::itimes_report $SIM $st20 {} {}] \
  [list "$k19. They are in this point's folder ([file dirname $f19]); Results > Annotate reads the points of a plain run only."]
# a bench of a transient alone: its results hold no operating point
set ::ase::ui::annot($K,top) 0
catch {ase::ui::annot_top_picked $K}
catch {xschem set annot_show 0}
catch {xschem raw clear}
set st21 [sess a21 [list [tran {2n 5n 12n}]]]
set rd21 [ase::rundir $st21]
mkinfo [file join $rd21 tinf_ase.infotimes] $FVARS $FROWS
set b21raw "Title: * infotimes bench 2354\nDate: Fri Dec 18 10:05:15  2026\n"
append b21raw "Plotname: Transient Analysis\nFlags: real\nNo. Variables: 2\nNo. Points: 2\nVariables:\n\t0\ttime\ttime\n\t1\tv(out)\tvoltage\nBinary:\n"
append b21raw [binary format d* {0.0 0.0 2e-8 0.003}]
spit [file join $rd21 tinf_ase.raw] $b21raw
show 5e-9
set b21 [list [block] [expr {[mask] & 1}]]
set ::ase::ui::annot($K,top) 0
echoed [list ase::ui::annot_top_picked $K]
set s21 [list [llength [said {ase: could not put the results from*}]] [said {ase: Transient Operating Points*}] [string match {time =*} [block]]]
# the designer unticks `Operating Point info` and ticks it on that result
set ::ase::ui::annot($K,op) 0
catch {ase::ui::annot_apply $K op}
set ::ase::ui::annot($K,op) 1
echoed [list ase::ui::annot_apply $K op]
set s21b [llength [said {ase: could not put the results from*holds no operating point*}]]
check {A21 on a bench of a transient alone the entry's show switches `Operating Point info` on to put the kept time up; the entry picked again unticks with ONE sentence, which says that the result holds no operating point to show in its place, and no error about a results file the designer did not ask to be read; the designer who then ticks `Operating Point info` on that result hears that sentence as before} \
  [list $b21 $s21 $s21b] \
  [list [list {time = 5n | id = 340u | gd = 14m} 1] \
        [list 0 [list {ase: Transient Operating Points at 5n went off the schematic: the entry was unticked, and the result in view holds no operating point to show in its place.}] 0] 1]
set ::ase::ui::annot($K,top) 0
catch {ase::ui::annot_top_picked $K}
catch {xschem set annot_show 0}
catch {xschem raw clear}
# ---- a result that kept nothing: the cure fits what the result holds of its own run ----
# The state a run was made from is written beside its deck, and its log ends
# with a line that says how the run ended. This suite writes both: `rows` is
# what the run named, `foot` its log's last line ({} for a log with none),
# `now` the rows of the form after the run. -> what the entry picked says.
proc none_says {tag rows foot now} {
  set st [sess $tag $rows]
  set rd [ase::rundir $st]
  spit [file join $rd tinf_ase.runstate] [ase::state_serialize $st]
  set lg "a log of this suite\n"
  if {$foot ne {}} { append lg "\n=== $foot after 0.50 s ===\n" }
  spit [file join $rd tinf_ase.log] $lg
  sess $tag $now
  set ::ase::ui::annot($::K,top) 1
  echoed [list ase::ui::annot_top_picked $::K]
  return [lindex [said {ase: Transient Operating Points*}] 0]
}
set LONG [dict create type tran enabled 1 step 1n stop 2m infotimes {1.99m 1.5m}]
set STOP22 "ase: Transient Operating Points: $NONE_HEAD: its run was stopped before the first of the 2 times it named, 1.5m, was written. Run again and let the run go on past 1.5m (a run that is stopped keeps what its last checkpoint wrote), or name an earlier time in $FORMQ first."
set n22 [none_says a22 [list $LONG] stopped [list [tran]]]
set n22b [none_says a22b [list [tran {12n}]] {exit 1} [list [tran {12n}]]]
set n22c [none_says a22c [list $LONG] {} [list $LONG]]
check {A22 a result whose run named times and was stopped before the first of them was written (the earliest, whatever the order typed): the entry does not say to name the times; it says to let the run go on past that time or to name an earlier one, of the result's own run and not of the form's row, which was emptied since; a run that failed says so and names its log; a log with no closing line where no run is under way (an xschem that ended during the run) says that the run did not end, and to run again} \
  [list $n22 $n22b $n22c] \
  [list $STOP22 \
        "ase: Transient Operating Points: $NONE_HEAD: its run failed before the time it named, 12n, was written. Run again and let the run go on past 12n (the Simulation Log says why it failed), or name an earlier time in $FORMQ first." \
        "ase: Transient Operating Points: $NONE_HEAD: its run did not end before the first of the 2 times it named, 1.5m, was written. Run again and let the run go on past 1.5m, or name an earlier time in $FORMQ first."]
set n23 [none_says a23 [list [tran {30n 40n}]] {exit 1} [list [tran {30n 40n}]]]
set n23b [none_says a23b [list [tran {30n 40n} stop tend]] {exit 0} [list [tran]]]
set n23c [none_says a23c [list [tran]] {exit 0} [list [tran {5n}]]]
check {A23 a result whose run named times that all lie behind its stop time: the cure is to name times within the run, however the run ended; a run that ended well and kept none of its times says the same cure; a result whose run named no time is told to name them, though the form's row names one since} \
  [list $n23 $n23b $n23c] \
  [list "ase: Transient Operating Points: $NONE_HEAD: all 2 times its run named lie outside the transient ($NONE_DROPS). Name times within the run in $FORMQ and run again; the stop time, named there as a time, keeps the final point." \
        "ase: Transient Operating Points: $NONE_HEAD: its run ended without keeping any of the 2 times it named ($NONE_DROPS). Name times within the run in $FORMQ and run again; the stop time, named there as a time, keeps the final point." \
        "ase: Transient Operating Points: $NONE_NAME"]
# a saved result that is selected says its own run's, not the last run's
none_says a22 [list $LONG] stopped [list [tran]]
set rd22 [ase::rundir [ase::session_state $K]]
# (a stopped run in pieces leaves its last checkpoint and no results file: Save takes such a run)
spit [file join $rd22 tinf_ase.raw.ckpt] "a checkpoint of this suite\n"
set sv22 [s_ans ase::saved_save $K none22 {} {} 0]
set sd22 [lindex [glob -nocomplain -directory [file join $rd22 saved] -types d */*/*] 0]
if {$sd22 eq {}} { set sd22 [lindex [glob -nocomplain -directory [file join $rd22 saved] -types d *] 0] }
set st22 [ase::session_state $K]
dict set st22 analyses [list [tran]]
spit [file join $rd22 tinf_ase.runstate] [ase::state_serialize $st22]
spit [file join $rd22 tinf_ase.log] "a log of this suite\n\n=== exit 0 after 0.50 s ===\n"
set ::ase::ui::annot($K,top) 1
echoed [list ase::ui::annot_top_picked $K]
set n24live [lindex [said {ase: Transient Operating Points*}] 0]
catch {ase::result_sel_note $K [file join $sd22 tinf_ase.raw]}
set ::ase::ui::annot($K,top) 1
echoed [list ase::ui::annot_top_picked $K]
set n24 [lindex [said {ase: Transient Operating Points*}] 0]
catch {ase::result_sel_forget $K}
set it24 NONE
catch {set it24 [dict get [lindex [dict get [ase::saved_runstate_view $sd22] analyses] 0] infotimes]}
check {A24 a saved result that is selected: Save copied the state its run was made from and its log, and the entry says that run's cure (stopped before 1.5m), where the last run in the run directory, which named no time, is told to name them} \
  [list [expr {$sd22 ne {}}] $it24 $n24live $n24] \
  [list 1 {1.99m 1.5m} "ase: Transient Operating Points: $NONE_NAME" $STOP22]
# the entry going off over such a result says what the entry picked for it says
set st25 [sess a25 [list $OPROW [tran {2n 5n 12n}]]]
set rd25 [ase::rundir $st25]
set f25 [mkinfo [file join $rd25 tinf_ase.infotimes] $FVARS $FROWS]
mkraw [file join $rd25 tinf_ase.raw]
catch {xschem raw clear}
show 2e-9
set b25 [block]
set st25o [sess a25 [list $OPROW [tran {30n 40n}]]]
spit [file join $rd25 tinf_ase.runstate] [ase::state_serialize $st25o]
spit [file join $rd25 tinf_ase.log] "a log of this suite\n\n=== exit 0 after 0.50 s ===\n"
file delete $f25
echoed [list catch [list ase::ui::annot_ensure_loaded $K]]
set off25 [lindex [said {ase: Transient Operating Points at*}] 0]
set ::ase::ui::annot($K,top) 1
echoed [list ase::ui::annot_top_picked $K]
set pick25 [lindex [said {ase: Transient Operating Points*}] 0]
set tail25 "$NONE_HEAD: all 2 times its run named lie outside the transient ($NONE_DROPS). Name times within the run in $FORMQ and run again; the stop time, named there as a time, keeps the final point."
check {A25 the entry is ticked and the result in view becomes one that kept nothing (a run whose times all lie behind its stop time): the entry goes off with that result's reason and cure, the same words that the entry picked for that result says} \
  [list $b25 $off25 $pick25 [s_ans ase::ui::annot_top_is $K]] \
  [list {time = 2n | id = 350u | gd = 15m} "ase: Transient Operating Points at 2n went off the schematic: $tail25" "ase: Transient Operating Points: $tail25" 0]
# ---- a session with no session window: the end of its run asks the sheet's question ----
# stand-ins that state the feature: one that fails at once as a run, one that sleeps
set FXF [fake tinf_a26f $ANS]
set FXS [file join $scratch tinf_a26s]
spit $FXS "#!/bin/sh\nlast=; for w in \"\$@\"; do last=\$w; done\nif \[ \"\$last\" = \"--features\" \]; then cat '[spit $FXS.answer $ANS]'; exit 0; fi\nexec sleep 30\n"
file attributes $FXS -permissions 0755
# the run before: its results, its kept points and its netlist, written by this suite
proc a26_fresh {} {
  global K FVARS FROWS NL OPROW
  set st [sess a26 [list $OPROW [tran {2n 5n 12n}]]]
  set rd [ase::rundir $st]
  spit [file join $rd tinf.spice] $NL
  mkraw [file join $rd tinf_ase.raw]
  mkinfo [file join $rd tinf_ase.infotimes] $FVARS $FROWS
  foreach f {tinf_ase.spice tinf_ase.runstate tinf_ase.log} { catch {file delete [file join $rd $f]} }
  catch {ase::ui::annot_goto_design $K}
  catch {xschem raw clear} ; catch {xschem set annot_show 0}
  set ::ase::ui::annot($K,top) 0 ; catch {ase::ui::annot_top_forget $K}
  return $st
}
proc a26_sheet {} {
  catch {ase::ui::annot_goto_design $::K}
  set a NONE ; catch {set a [file tail [xschem raw rawfile]]}
  return [list [block] $a [s_ans ase::ui::annot_top_is $::K]]
}
# a run of the session by a script: `stop` 1 stops it when it is under way
proc a26_run {st exe {stop 0}} {
  use $exe
  set ::t_echo {}
  set gone 1
  if {[catch {
    set id [ase::run_deck $st [file join [ase::rundir $st] tinf.spice]]
    if {$stop} {
      after 400 ; update
      catch {ase::ui::do_stop $::K}
      set gone [until [list expr "!\[info exists ::execute(pipe,$id)\]"] 30000]
    } else {
      ase::wait $id
    }
  } e]} { return "RAISED:[lindex [split $e "\n"] 0]" }
  settle 12
  return $gone
}
set NOW26 {ase: Transient Operating Points at 5n went off the schematic: no result is in view now.}
set got26 {} ; set exp26 {}
foreach {exe stop} [list $FXF 0 $FXS 1] {
  set st26 [a26_fresh]
  show 5e-9
  set b26 [a26_sheet]
  set d26 [a26_run $st26 $exe $stop]
  lappend got26 [list [s_ans ase::ui::window_for $K] $b26 $d26 [a26_sheet] [said {ase: Transient Operating Points at*}]]
  lappend exp26 [list {} [list {time = 5n | id = 340u | gd = 14m} tinf_ase.infotimes.op 1] 1 [list {id = | gd =} NONE 0] [list $NOW26]]
}
check {A26 a session with no session window, the values of a kept time on the sheet under their tick, and a run of the session by a script that fails, and one that Stop ends: when the event loop has turned, the values of the run before, which the run deleted, are off the sheet with the tick, and the entry says once why, as where a session window's run ends} \
  $got26 $exp26
set st26 [a26_fresh]
set ::ase::ui::annot($K,op) 1
catch {ase::ui::annot_apply $K op}
set b26b [a26_sheet]
set d26b [a26_run $st26 $FXF]
check {A26b the same with `Operating Point info` switched on by the script: the numbers of the run before are off the sheet after a run of the session that fails} \
  [list $b26b $d26b [a26_sheet]] [list [list {id = 77u | gd = 7m} tinf_ase.raw 0] 1 [list {id = | gd =} NONE 0]]
set ::ase::ui::annot($K,op) 0
catch {ase::ui::annot_apply $K op}
set st26 [a26_fresh]
show 5e-9
set raw26 [file join [ase::rundir $st26] tinf_ase.raw]
set c26 [list [s_ans ase::ui::annot_run_ended $raw26 [list ase::ui::run_finished $K]] \
              [s_ans ase::ui::annot_run_ended [file join $scratch a26_elsewhere tinf_ase.raw]] \
              [s_ans ase::ui::annot_run_ended $raw26]]
settle 12
check {A26c who is asked at a run's end: not the session whose own callback ends the run (it asks there, once), and not a session whose run writes another results file; the session with no window that holds a record is, and with its result unchanged its values stay under their tick} \
  [list $c26 [a26_sheet]] [list {0 0 1} [list {time = 5n | id = 340u | gd = 14m} tinf_ase.infotimes.op 1]]
# the question of a run's end is still waiting (the event loop did not turn) when the next run starts
set st26 [a26_fresh]
show 5e-9
catch {ase::ui::annot_run_ended $raw26}
use $FXS
set ::t_echo {}
set id26 NORUN
catch {set id26 [ase::run_deck $st26 [file join [ase::rundir $st26] tinf.spice]]}
after 400 ; update ; settle 6
set mid26 [list [a26_sheet] [said {ase: Transient Operating Points at*}]]
catch {ase::ui::do_stop $K}
set gone26 [until [list expr "!\[info exists ::execute(pipe,$id26)\]"] 30000]
settle 12
check {A26d a question of an earlier run's end that is still waiting when the session's next run is under way (a script that did not turn the event loop between two runs) is not asked then: the values stay under their tick while the run goes on, and go at its end with the one sentence} \
  [list $mid26 $gone26 [a26_sheet] [said {ase: Transient Operating Points at*}]] \
  [list [list [list {time = 5n | id = 340u | gd = 14m} tinf_ase.infotimes.op 1] {}] 1 [list {id = | gd =} NONE 0] [list $NOW26]]
# a run that is under way and has written none of its times yet; then stopped
set st27 [sess a27 [list $LONG]]
spit [file join [ase::rundir $st27] tinf.spice] $NL
use $FXS
set id27 NORUN
catch {set id27 [ase::run_deck $st27 [file join [ase::rundir $st27] tinf.spice]]}
after 300 ; update
set ::ase::ui::annot($K,top) 1
echoed [list ase::ui::annot_top_picked $K]
set n27 [lindex [said {ase: Transient Operating Points*}] 0]
catch {ase::ui::do_stop $K}
set gone27 [until [list expr "!\[info exists ::execute(pipe,$id27)\]"] 30000]
settle 12
set ::ase::ui::annot($K,top) 1
echoed [list ase::ui::annot_top_picked $K]
set n27b [lindex [said {ase: Transient Operating Points*}] 0]
check {A27 the entry picked while a run of the session is under way that has written none of its times: the time is not written yet, and the cure is to let the run go on and pick the entry again; picked after Stop ended that run: it was stopped before that time} \
  [list $n27 $gone27 $n27b] \
  [list "ase: Transient Operating Points: $NONE_HEAD: its run has not written the first of the 2 times it named, 1.5m. Let the run go on past 1.5m and pick the entry again (the times are written at a checkpoint and at the transient's end), or name an earlier time in $FORMQ and run again." \
        1 $STOP22]
# a saved result whose log has no closing line, in view while a run of the session is under way
set rd28 [ase::rundir $st27]
spit [file join $rd28 tinf_ase.raw.ckpt] "a checkpoint of this suite\n"
catch {ase::saved_save $K none28 {} {} 0}
set sd28 [lindex [glob -nocomplain -directory [file join $rd28 saved] -types d */*/*] 0]
if {$sd28 eq {}} { set sd28 [lindex [glob -nocomplain -directory [file join $rd28 saved] -types d *] 0] }
catch {spit [file join $sd28 tinf_ase.log] "a log of this suite\n"}
set id28 NORUN
catch {set id28 [ase::run_deck $st27 [file join $rd28 tinf.spice]]}
after 300 ; update
set fly28 [expr {[ase::run_in_flight [ase::run_lock_key [ase::session_state $K]]] ne {}}]
catch {ase::result_sel_note $K [file join $sd28 tinf_ase.raw]}
set ::ase::ui::annot($K,top) 1
echoed [list ase::ui::annot_top_picked $K]
set n28 [lindex [said {ase: Transient Operating Points*}] 0]
catch {ase::result_sel_forget $K}
catch {ase::ui::do_stop $K}
set gone28 [until [list expr "!\[info exists ::execute(pipe,$id28)\]"] 30000]
settle 12
check {A28 a saved result whose run did not end (its log has no closing line), selected while a run of the session is under way: the entry speaks of the saved result's run, which did not end, and does not tell the designer to let the run that is under way go on} \
  [list [expr {$sd28 ne {}}] $fly28 $n28 $gone28] \
  [list 1 1 "ase: Transient Operating Points: $NONE_HEAD: its run did not end before the first of the 2 times it named, 1.5m, was written. Run again and let the run go on past 1.5m, or name an earlier time in $FORMQ first." 1]
set ::ase::ui::annot($K,top) 0
catch {ase::ui::annot_top_picked $K}
catch {xschem set annot_show 0}
catch {xschem raw clear}
}
} serr]} { say "FAIL: section A raised -> {[lindex [split $serr "\n"] 0]} : FAIL" ; catch {say "      [string range $::errorInfo 0 700]"} ; incr fail }

# ============================================================================
# SECTION P -- REAL RUNS ON AN NGSPICE THAT HAS THE FEATURE (every arm)
# ============================================================================
if {[catch {
# the simulator's own numbers: the deck ASE-L wrote, copied into another
# folder with one line more that prints the vectors of the second plot
proc own_numbers {deck rd vecs} {
  set d2 "$rd.own"
  file mkdir $d2
  set t [string map [list $rd $d2] [slurp $deck]]
  set pr "echo TINFOWN\nprint"
  foreach v $vecs { append pr " {\$infotimes_plot}.$v" }
  if {![regsub {\nif \$\?infotimes_plot\n} $t "\n$pr\necho TINFEND\nif \$?infotimes_plot\n" t]} { return NOPLACE }
  set r [sim_run $::TEXE [spit [file join $d2 own.spice] $t]]
  set out {} ; set in 0
  foreach l [split [lindex $r 1] "\n"] {
    if {[string trim $l] eq {TINFOWN}} { set in 1 ; continue }
    if {[string trim $l] eq {TINFEND}} { set in 0 }
    if {$in && [regexp {^\s*[0-9]+\s+\S+} $l]} { lappend out [lrange [regexp -all -inline {\S+} $l] 1 end] }
  }
  return $out
}
proc near {a b {tol 2e-6}} {
  if {![string is double -strict $a] || ![string is double -strict $b]} { return 0 }
  if {$a == $b} { return 1 }
  return [expr {abs($a - $b) <= $tol * (abs($a) > abs($b) ? abs($a) : abs($b))}]
}
proc run_sess {tag rows {wait 1}} {
  set st [sess $tag $rows]
  set rd [ase::rundir $st]
  set nlf [spit [file join $rd tinf.spice] $::NL]
  set ::t_echo {}
  set rc NORUN
  if {[catch {
    set id [ase::run_deck $st $nlf]
    if {$wait} { set rc [ase::wait $id] } else { set rc $id }
  } e]} { set rc "RAISED:[lindex [split $e "\n"] 0]" }
  return [dict create rc $rc rd $rd st $st log [slurp [file join $rd tinf_ase.log]]]
}
set PROWS {P1 P2 P3 P4 P5 P6 P7 P8 P8b P8c P8d P9 P10 P11}
if {$TEXE eq {}} {
  say "skip: [join $PROWS { }] -- no ngspice that states capability.tran-infotimes at a level of 1 or more is at [join $CANDS {, }] (T2354_NGSPICE names another): no real run was made; what the deck holds is section D, the entry over a file of this suite's section A"
} elseif {!$AOK} {
  say "skip: [join $PROWS { }] -- the fixture of section A did not come up"
} else {
use $TEXE
xschem load $SCH
catch {xschem set annot_show 0}
set R [run_sess p1 [list [tran {2n 5n 12n 30n}]]]
set rd [dict get $R rd]
set pf [file join $rd tinf_ase.infotimes]
set plots {}
foreach p [s_ans ase::cap_raw_plots [file join $rd tinf_ase.raw]] { lappend plots [lindex $p 0] }
check {P1 a run with four times of which one lies behind the stop time: it ends well; the file of kept points is beside the results file and holds the three times the run reached; the results file holds the transient alone, and nothing else is left beside them of this} \
  [list [dict get $R rc] [nums [s_ans ase::itimes_times $pf] {2e-9 5e-9 1.2e-8}] $plots \
        [lsort [glob -nocomplain -tails -directory $rd *infotimes*]] \
        [regexp -all -line {^Run: infotimes 3 of 3 times} [dict get $R log]]] \
  [list 0 same {{Transient Analysis}} tinf_ase.infotimes 1]
check {P2 after the run the designer is told the simulator's own warning about the time outside the run, as the simulator wrote it, and at how many of the named times the points were kept and where they are put on the schematic} \
  [list [said {ase: the simulator says*}] [said {ase: the transient kept*}]] \
  [list [list {ase: the simulator says: Warning: infotimes: 1 of 4 times are outside the run and are dropped, the first of them 3e-08 s}] \
        [list "ase: the transient kept its devices' operating points at 3 of the 4 times named in '$CAP' (2n, 5n and 12n). Results > Annotate > Transient Operating Points puts them on the schematic."]]
set own [own_numbers [file join $rd tinf_ase.spice] $rd {@d1[id] @d1[gd] @d.x1.d2[id]}]
say "note: P3 the simulator's own print of the second plot (time, @d1\[id\], @d1\[gd\], @d.x1.d2\[id\]): $own"
show 2e-9
set ba [block] ; set va [s_ans xschem raw value {i(@d1[id])} -1] ; set ga [s_ans xschem raw value {@d1[gd]} -1]
show 1.2e-8
set bb [block] ; set vb [s_ans xschem raw value {i(@d1[id])} -1] ; set gb [s_ans xschem raw value {@d1[gd]} -1]
set oa [lindex $own 0] ; set ob [lindex $own 2]
check {P3 the values on the sheet at two times of one run: the two blocks DIFFER, each begins with its time, and each number is the one the simulator itself prints for that time} \
  [list [llength $own] [near [lindex $oa 0] 2e-9] [near [lindex $ob 0] 1.2e-8] \
        [near $va [lindex $oa 1]] [near $ga [lindex $oa 2]] [near $vb [lindex $ob 1]] [near $gb [lindex $ob 2]] \
        [expr {$ba ne $bb}] [expr {![near $va $vb 0.5]}] \
        [expr {$ba eq "time = 2n | id = [op_annot::eng_or_blank [lindex $oa 1]] | gd = [op_annot::eng_or_blank [lindex $oa 2]]"}] \
        [expr {$bb eq "time = 12n | id = [op_annot::eng_or_blank [lindex $ob 1]] | gd = [op_annot::eng_or_blank [lindex $ob 2]]"}]] \
  {3 1 1 1 1 1 1 1 1 1 1}
say "note: P3 the block of D1 at 2n: {$ba}; at 12n: {$bb}"
catch {xschem unselect_all}
catch {xschem select instance x1}
catch {xschem descend}
set bs [block D2] ; set vs [s_ans xschem raw value {i(@d.x1.d2[id])} -1]
catch {xschem go_back}
check {P4 one level down: the device inside the block shows the same time and the number the simulator prints for it there} \
  [list [near $vs [lindex $ob 3]] [string match {time = 12n | id = * | gd = *} $bs]] {1 1}
# the same bench run again with no list, the entry still ticked
set R5 [run_sess p1 [list [tran]]]
catch {ase::ui::annot_ensure_loaded $K}
check {P5 the bench is run again with the field emptied while the entry is ticked: the run deletes the kept points of the run before it; the entry goes off with one sentence, which names the cure of a run that named no time, and nothing of a time stays on the sheet; nothing is said about kept points} \
  [list [dict get $R5 rc] [glob -nocomplain -tails -directory $rd *infotimes*] [s_ans ase::ui::annot_top_is $K] \
        [said {ase: Transient Operating Points at*}] [said {ase: the transient kept*}] [string match {time =*} [block]]] \
  [list 0 {} 0 [list "ase: Transient Operating Points at 12n went off the schematic: $NONE_NAME"] {} 0]
# with initial conditions, a time of 0 among the list; and a schedule of the temperature on the line
set R6 [run_sess p6 [list [tran {0 5n} uic 1]]]
check {P6 with initial conditions a time of 0 is dropped by the simulator, which says so; the other time is kept} \
  [list [dict get $R6 rc] [nums [s_ans ase::itimes_times [file join [dict get $R6 rd] tinf_ase.infotimes]] 5e-9] [said {ase: the simulator says*}]] \
  [list 0 same [list {ase: the simulator says: Warning: infotimes: 1 of 2 times are outside the run and are dropped, the first of them 0 s}]]
if {![exe_states $TEXE tran-temp]} {
  say "skip: P7 -- $TEXE does not state capability.tran-temp: the line that carries a schedule of the temperature and the times was not run"
} else {
  set R7 [run_sess p7 [list [tran {2n 12n} dynparam 1 param_vec {0 27 10n 127}]]]
  check {P7 a schedule of the temperature and the times on one line: the run ends well and keeps both times} \
    [list [dict get $R7 rc] [nums [s_ans ase::itimes_times [file join [dict get $R7 rd] tinf_ase.infotimes]] {2e-9 1.2e-8}]] {0 same}
}
set R8 [run_sess p8 [list [tran {30n 40n}]]]
check {P8 every time behind the stop time: the run ends well and keeps no file; the designer is told the simulator's warning and that nothing was kept; the entry then names the cure} \
  [list [dict get $R8 rc] [file exists [file join [dict get $R8 rd] tinf_ase.infotimes]] [said {ase: the simulator says*}] [said {ase: the transient kept*}]] \
  [list 0 0 [list {ase: the simulator says: Warning: infotimes: 2 of 2 times are outside the run and are dropped, the first of them 3e-08 s}] \
        [list "ase: the transient kept no operating point of its devices: the run reached none of the 2 times named in '$CAP' (a time outside the run)."]]
# every time behind the stop time, and an analysis that the deck writes behind the transient fails
set R8d [run_sess p8d [list [tran {30n 40n}] {type tf enabled 1 out v(out) insrc vnone}]]
set o8d {}
foreach l [split [slurp [file join [dict get $R8d rd] tinf_ase.spice]] "\n"] { if {[regexp {^\s*(tran|tf)\M} $l -> w]} { lappend o8d $w } }
set ::ase::ui::annot($K,top) 1
set said8d [list [said {ase: the simulator says*}] [said {ase: the transient kept*}]]
echoed [list ase::ui::annot_top_picked $K]
check {P8d every time behind the stop time, and a later analysis of the bench fails (a transfer function from a source that is not there, which the deck writes behind the transient): the run fails; the designer is told the simulator's warning and that the times lie outside the transient, not that the run failed before them; the entry then says to name times within the run} \
  [list $o8d [expr {[dict get $R8d rc] != 0}] $said8d [said {ase: Transient Operating Points*}]] \
  [list {tran tf} 1 [list [list {ase: the simulator says: Warning: infotimes: 2 of 2 times are outside the run and are dropped, the first of them 3e-08 s}] \
        [list "ase: the transient kept no operating point of its devices: all 2 times named in '$CAP' lie outside the transient, so there was no operating point to keep before the run failed."]] \
        [list "ase: Transient Operating Points: $NONE_HEAD: all 2 times its run named lie outside the transient ($NONE_DROPS). Name times within the run in $FORMQ and run again; the stop time, named there as a time, keeps the final point."]]
# two transients of one bench that name times: the file is the later one's, or none
set R8b [run_sess p8b [list [tran {2n 5n}] [tran {40n 50n} stop 30n]]]
check {P8b two transients that name times, the later one's all behind its stop time: the later one removes the kept points of the earlier one before it runs, so no file is left, and the sentence counts against the later one's list} \
  [list [dict get $R8b rc] [file exists [file join [dict get $R8b rd] tinf_ase.infotimes]] [said {ase: the transient kept*}]] \
  [list 0 0 [list "ase: the transient kept no operating point of its devices: the run reached none of the 2 times named in '$CAP' (a time outside the run)."]]
set R8c [run_sess p8c [list [tran {2n 5n}] [tran {12n 12n} stop 30n]]]
check {P8c and where the later one keeps a time, named twice: the file holds that one time, once, and the sentence counts one of one} \
  [list [dict get $R8c rc] [nums [s_ans ase::itimes_times [file join [dict get $R8c rd] tinf_ase.infotimes]] 1.2e-8] [said {ase: the transient kept*}]] \
  [list 0 same [list "ase: the transient kept its devices' operating points at 1 of the 1 time named in '$CAP' (12n). Results > Annotate > Transient Operating Points puts them on the schematic."]]
# a transient in checkpointed pieces
set LROW [dict create type tran enabled 1 step 1n stop 110u infotimes {10u 60u 105u}]
set R9 [run_sess p9 [list $LROW]]
set rd9 [dict get $R9 rd]
set ckn [regexp -all -line {^\s*while } [slurp [file join $rd9 tinf_ase.spice]]]
check {P9 a transient long enough for checkpoints: its deck has the loop, the run ends well, and the kept points are those of all three times; the results file holds the transient alone} \
  [list $ckn [dict get $R9 rc] [nums [s_ans ase::itimes_times [file join $rd9 tinf_ase.infotimes]] {1e-5 6e-5 1.05e-4}] \
        [llength [s_ans ase::cap_raw_plots [file join $rd9 tinf_ase.raw]]] [file exists [file join $rd9 tinf_ase.infotimes.tmp]]] \
  {1 0 same 1 0}
# a run that Stop ends: a transient long enough for several checkpoints,
# stopped when the first named time is on disk (the file is written at a
# checkpoint), with a second named time near the end of the run
set SROW [dict create type tran enabled 1 step 1n stop 2m infotimes {100u 1.99m}]
set R10 [run_sess p10 [list $SROW] 0]
set rd10 [dict get $R10 rd]
set sf [file join $rd10 tinf_ase.infotimes]
set id10 [dict get $R10 rc]
set got1 [until [list expr "\[llength \[ase::itimes_times {$sf}\]\] >= 1"] 60000]
set ::t_echo {}
catch {ase::ui::do_stop $K}
set gone [until [list expr "!\[info exists ::execute(pipe,$id10)\]"] 60000]
set kept [s_ans ase::itimes_times $sf]
set stopped [llength [said {ase: simulation stopped*}]]
if {!$got1 || !$gone || !$stopped || [llength $kept] != 1} {
  say "skip: P10 P11 -- the long transient [expr {!$got1 ? {wrote no checkpoint within 60 s} : (!$gone ? {did not end within 60 s of its Stop} : {had ended before its Stop landed})}] on this machine (run id $id10, kept [llength $kept] of 2 times): a run that Stop ended between its two named times was not made"
} else {
  check {P10 a long transient that Stop ended after its first named time: the file written at a checkpoint holds the time the run reached and not the one it did not; the designer is told what was kept} \
    [list $gone [nums $kept 1e-4] [said {ase: the transient kept*}]] \
    [list 1 same [list "ase: the transient kept its devices' operating points at 1 of the 2 times named in '$CAP' (100u) before it was stopped. Results > Annotate > Transient Operating Points puts them on the schematic."]]
  set ::ase::ui::annot($K,top) 1
  set rp [echoed [list ase::ui::annot_top_picked $K]]
  set r39 [show 0.00199]
  check {P11 of that run the entry offers the time it reached (one time: nothing is asked) and puts its values up; the time the run did not reach is refused with the one it holds} \
    [list $rp [string match {time = 100u | id = * | gd = *} [block]] $r39 [said {ase: Transient Operating Points*}]] \
    [list 1 1 0 [list {ase: Transient Operating Points: the result in view holds no operating points at 1.99m. It holds them at 100u: pick the entry again and choose one of those.}]]
}
set ::ase::ui::annot($K,top) 0
catch {ase::ui::annot_top_picked $K}
catch {xschem set annot_show 0}
catch {xschem raw clear}
}
} serr]} { say "FAIL: section P raised -> {[lindex [split $serr "\n"] 0]} : FAIL" ; catch {say "      [string range $::errorInfo 0 700]"} ; incr fail }

# ============================================================================
# SECTION S -- THE STOCK NGSPICE (every arm)
# ============================================================================
if {[catch {
if {!$HASSTOCK} {
  say "skip: S1 S2 -- no stock ngspice at $STOCK (T2354_STOCK names another): what a simulator without the feature is refused with is section N, on a stand-in"
} elseif {!$STOCKPLAIN} {
  say "skip: S1 S2 -- the ngspice at $STOCK states capability.tran-infotimes: it is no simulator without the feature"
} else {
  set rs1 [refused_run s1 $STOCK [list [tran {2n 5n}]]]
  check {S1 the stock ngspice with a state that carries times: the run is refused before anything is written, in the sentence that names both cures} \
    [list [lindex $rs1 0] [string match "ase: the tran analysis (tran1) keeps the devices' operating points at times of the run ($CAP): $STOCK *, or empty '$CAP'" [lindex $rs1 1]] [lindex $rs1 2]] \
    {1 1 tinf.spice}
  set sts [bench s2 [list [tran {  }]]]
  set rds [ase::rundir $sts]
  file mkdir $rds
  set rc2 [catch {ase::wait [ase::run_deck $sts [spit [file join $rds tinf.spice] $NL]]} e2]
  check {S2 the cure: with the field emptied the stock ngspice runs the same bench, and nothing of kept points is left} \
    [list $rc2 $e2 [glob -nocomplain -tails -directory $rds *infotimes*]] {0 0 {}}
  # what the stock ngspice does with the word, by hand: a note, held by no row
  set hd [file join $scratch s_hand]
  file mkdir $hd
  set hr [sim_run $STOCK [spit [file join $hd h.cir] "[string map [list "\n.end\n" "\n"] $NL].control\ntran 0.1n 20n infotimes=\[2n 5n\]\n.endc\n.end\n"]]
  say "note: S the stock ngspice given the word by hand: status [lindex $hr 0]; it says: [lindex [regexp -inline -line {^.*(?:[Ee]rror|unknown).*$} [lindex $hr 1]] 0]"
}
} serr]} { say "FAIL: section S raised -> {[lindex [split $serr "\n"] 0]} : FAIL" ; catch {say "      [string range $::errorInfo 0 700]"} ; incr fail }

# ============================================================================
# SECTION U -- THE FORM, THE ANALYSES LIST, THE MENU AND THE QUESTION (a display)
# ============================================================================
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  say "skip: U1..U27c R1..R20 -- no display on this arm: the transient form, the Analyses list, the Annotate menu, the list of the kept times and the session windows whose runs end are not made (what the form reads is section F, what the entry does section A)"
} elseif {!$AOK} {
  say "skip: U1..U27c R1..R20 -- the fixture of section A did not come up"
} else {
if {[catch {
set ::bgerrs {}
set oldbg [interp bgerror {}]
interp bgerror {} [list apply {{msg opts} { lappend ::bgerrs $msg }}]
use $fcap
catch {ase::opt_defaults_forget}
catch {ase::session_close $K}
check_true {U1 the fixture bench opens} [ase::open_state aselib tinf ngspice_state1]
settle
set top [ase::ui::window_for $K]
set W $top.chana
set F $W.form
proc set_rows {rows} {
  set st [ase::session_state $::K]
  dict set st analyses $rows
  ase::session_update $::K $st
  ase::ui::populate $::K
  settle
}
proc tran_row {} {
  foreach r [ase::state_get [ase::session_state $::K] analyses] {
    if {[ase::state_get $r type] eq {tran}} { return $r }
  }
  return {}
}
proc open_tran {} {
  catch {destroy $::W}
  ase::ui::choose_analyses $::K tran
  settle
}
proc ana_line {} {
  set tv $::top.body.ana.tv
  foreach it [$tv children {}] {
    if {[lindex [$tv item $it -values] 1] eq {tran}} { return [lindex [$tv item $it -values] 3] }
  }
  return NOROW
}
proc type_in {w text} {
  $w delete 0 end
  $w insert 0 $text
  uplevel #0 [bind $w <KeyRelease>]
  settle 2
}
proc fsaid {} { return [expr {[winfo exists $::F.itimessay] ? [$::F.itimessay cget -text] : {NO LINE}}] }
proc dstatus {} { return [expr {[winfo exists $::W.status] ? [$::W.status cget -text] : {NO STATUS LINE}}] }
set HINT {Times of the run, for example 1u 1.5u 2u: the simulator keeps every device's operating point at each. After the run: Results > Annotate > Transient Operating Points.}
sess u1 [list $OPROW [tran]]
ase::ui::populate $K
settle
open_tran
set rowof {}
foreach n {accuracy dynparam infotimes itimessay} {
  lappend rowof [expr {[winfo exists $F.$n] && [grid info $F.$n] ne {} ? [dict get [grid info $F.$n] -row] : -1}]
}
check {U2 the transient's form has the field under the accuracy and the dynamic parameter, as an entry that can be typed into, with the label that keeps the word of Cadence's form; under it one line says what it is for, with an example and the door the values are seen at} \
  [list [expr {[winfo exists $F.linfotimes] ? [$F.linfotimes cget -text] : {NO LABEL}}] \
        [expr {[winfo exists $F.infotimes] ? [list [winfo class $F.infotimes] [$F.infotimes cget -state]] : {}}] \
        [expr {[lindex $rowof 0] >= 0 && [lindex $rowof 0] < [lindex $rowof 1] && [lindex $rowof 1] < [lindex $rowof 2] && [lindex $rowof 2] < [lindex $rowof 3]}] \
        [fsaid] [winfo exists $F.whyinfotimes]] \
  [list "$CAP:" {Entry normal} 1 $HINT 0]
set fh [winfo reqheight $W] ; set sh [winfo screenheight $W]
set by [expr {[winfo exists $W.btns] ? [winfo rooty $W.btns] + [winfo height $W.btns] : -1}]
say "note: U2b the transient's form asks for $fh of the screen's $sh pixels of height; its row of buttons ends at $by"
check {U2b the form with the field in it keeps its buttons on the screen} [expr {$by > 0 && $by <= $sh}] 1
set ey [expr {[winfo exists $F.itimessay] ? [winfo rooty $F.itimessay] + [winfo height $F.itimessay] : -1}]
set bt [expr {[winfo exists $W.btns] ? [winfo rooty $W.btns] : -1}]
check {U2c and the field with the line under it is in view above them: the line ends above the row of buttons, inside the form} \
  [list [expr {$ey > 0 && $bt > 0 && $ey <= $bt}] [expr {[winfo ismapped $F.infotimes] && [winfo ismapped $F.itimessay]}]] {1 1}
# with the rows of the dynamic parameter in the form too (its box ticked)
if {[winfo exists $F.dynparam]} { $F.dynparam invoke }
settle
update
set by2 [expr {[winfo exists $W.btns] ? [winfo rooty $W.btns] + [winfo height $W.btns] : -1}]
set ey2 [expr {[winfo exists $F.itimessay] ? [winfo rooty $F.itimessay] + [winfo height $F.itimessay] : -1}]
set bt2 [expr {[winfo exists $W.btns] ? [winfo rooty $W.btns] : -1}]
say "note: U2d with Dynamic Parameter ticked the form asks for [winfo reqheight $W] of the screen's $sh pixels of height; its row of buttons ends at $by2"
check {U2d with the rows of the dynamic parameter in the form as well, the buttons are on the screen and the field with its line is in view above them} \
  [list [expr {$by2 > 0 && $by2 <= $sh}] [expr {$ey2 > 0 && $bt2 > 0 && $ey2 <= $bt2}]] {1 1}
if {[winfo exists $F.dynparam]} { $F.dynparam invoke }
settle
type_in $F.infotimes {2n 5n 12n}
set s1 [fsaid]
type_in $F.infotimes {2n 5n 12n 30n}
set s2 [fsaid]
type_in $F.infotimes {2n abc}
set s3 [fsaid]
type_in $F.infotimes {2n 5n 12n 30n}
type_in $F.stop 40n
set s4 [fsaid]
type_in $F.stop 20n
check {U3 the line follows what is typed: three times; a fourth behind the stop time is named as dropped before any run; a word that is no number is the reason; and the line follows the stop time's entry too} \
  [list $s1 $s2 $s3 $s4] \
  [list {3 times: 2n, 5n and 12n} \
        "4 times: 2n, 5n, 12n and 30n. 1 of them is outside the run (below 0, or later than 'Stop time (s)') and is dropped by the simulator: 30n" \
        "cannot read 'abc' as a number for '$CAP': $CURE_NUM" {4 times: 2n, 5n, 12n and 30n}]
type_in $F.infotimes {2n abc}
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
check {U4 OK with a list that cannot be read: refused, the form stays, its status line says the reason, and the row is as it was} \
  [list [winfo exists $W] [string match "*cannot read 'abc' as a number for '$CAP'*" [dstatus]] [dget [tran_row] infotimes]] \
  {1 1 NOKEY:infotimes}
type_in $F.infotimes {2n 5n 12n}
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
check {U5 OK with three times: the row holds them as typed, and the Analyses list shows them behind the row's line} \
  [list [winfo exists $W] [dget [tran_row] infotimes] [ana_line]] \
  [list 0 {2n 5n 12n} {tran 0.1n 20n  + infotimes (3 times)}]
set dk [s_ans ase::backend::ngspice::render_deck [ase::session_state $K] $NL]
check {U6 and the deck of the session carries the word} [tran_lines $dk] {op {tran 0.1n 20n infotimes=[2n 5n 12n]}}
# an executable that does not have the feature
use $fnocap
catch {ase::opt_defaults_forget}
open_tran
check {U7 with an executable that does not state the feature and a row that carries times: the entry holds them and can be emptied (the cure), and a line under it says why it is not offered, in the sentence of the other greyed parts} \
  [list [expr {[winfo exists $F.infotimes] ? [list [$F.infotimes get] [$F.infotimes cget -state]] : {}}] \
        [expr {[winfo exists $F.whyinfotimes] ? [$F.whyinfotimes cget -text] : {NO LINE}}]] \
  [list {{2n 5n 12n} normal} "$CAP: [why_nocap $fnocap]."]
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
check {U8 OK on that form with the times left in it: refused with the sentence that names both cures, and the form stays} \
  [list [winfo exists $W] [string match "*keeps the devices' operating points at times of the run ($CAP): *, or empty '$CAP'*" [dstatus]]] {1 1}
type_in $F.infotimes {}
uplevel #0 [bind $F.infotimes <FocusOut>]
settle
set st9 [expr {[winfo exists $F.infotimes] ? [$F.infotimes cget -state] : {}}]
if {[winfo exists $W.btns.proceed]} { $W.btns.proceed invoke }
settle
check {U9 emptied: the entry is greyed when the keyboard leaves it, OK is taken, and the row holds no list} \
  [list $st9 [winfo exists $W] [dget [tran_row] infotimes] [ana_line]] {disabled 0 NOKEY:infotimes {tran 0.1n 20n}}
open_tran
check {U10 the form opened on a row with no list, with that executable: the entry is greyed and says why} \
  [list [expr {[winfo exists $F.infotimes] ? [$F.infotimes cget -state] : {}}] \
        [expr {[winfo exists $F.whyinfotimes] ? [$F.whyinfotimes cget -text] : {NO LINE}}] [fsaid]] \
  [list disabled "$CAP: [why_nocap $fnocap]." $HINT]
catch {destroy $W}
use $fcap
# the menu and the question
set M $top.mb.results.annotate
set labels {}
if {[winfo exists $M]} {
  for {set i 0} {$i <= [$M index end]} {incr i} { if {[$M type $i] ne {separator} && [$M type $i] ne {tearoff}} { lappend labels [$M entrycget $i -label] } }
}
check {U11 Results > Annotate has the entry as its fourth, under the three that were there, with the label of Cadence's form} \
  $labels {{Operating Point info} {DC Node Voltages} {Transient Node Voltages (at cursor)} {Transient Operating Points}}
set sta [sess a1 [list $OPROW [tran {2n 5n 12n}]]]
mkinfo $AF $FVARS $FROWS
mkraw [file join $rda tinf_ase.raw]
xschem load $SCH
catch {xschem set annot_show 0}
ase::ui::populate $K
settle
catch {ase::ui::annot_menu_sync $K}
check {U12 with results in view the entry can be pressed and is not ticked} \
  [list [$M entrycget {Transient Operating Points} -state] $::ase::ui::annot($K,top)] {normal 0}
$M invoke {Transient Operating Points}
settle
set Q $top.topq
set lb $Q.f.lb
check {U13 pressed with three kept times: a small form asks which, the times in a list as the form writes them, the last one chosen; nothing is on the sheet yet and the entry is not ticked} \
  [list [winfo exists $Q] [expr {[winfo exists $lb] ? [$lb get 0 end] : {}}] [expr {[winfo exists $lb] ? [$lb curselection] : {}}] \
        [wm title $Q] [block] $::ase::ui::annot($K,top)] \
  [list 1 {2n 5n 12n} 2 {Transient Operating Points} {id = | gd =} 0]
set fits [expr {[winfo exists $Q] && [winfo reqheight $Q] <= [winfo screenheight $Q] - 80 && [winfo reqwidth $Q] <= [winfo screenwidth $Q]}]
check {U13b the question fits the screen with its buttons} $fits 1
if {[winfo exists $lb]} { $lb selection clear 0 end ; $lb selection set 0 ; $lb activate 0 }
if {[winfo exists $Q.btns.proceed]} { $Q.btns.proceed invoke }
settle
catch {ase::ui::annot_menu_sync $K}
set stl [expr {[winfo exists $top.status.state] ? [$top.status.state cget -text] : {NO STATE SEGMENT}}]
check {U14 the first time chosen and OK: the question is gone, the values of that time are on the sheet under their time, the entry is ticked, and the session window's status bar names the time behind its state} \
  [list [winfo exists $Q] [block] $::ase::ui::annot($K,top) [string match {* — sheet: transient at 2n} $stl]] \
  [list 0 {time = 2n | id = 350u | gd = 15m} 1 1]
$M invoke {Transient Operating Points}
settle
catch {ase::ui::annot_menu_sync $K}
set stl2 [expr {[winfo exists $top.status.state] ? [$top.status.state cget -text] : {NO STATE SEGMENT}}]
check {U15 the ticked entry pressed again: unticked with no question, the run's operating point is on the sheet, and the status bar names no time} \
  [list [winfo exists $Q] [block] $::ase::ui::annot($K,top) [regexp {sheet: transient} $stl2] [string match {State: *} $stl2]] [list 0 {id = 77u | gd = 7m} 0 0 1]
$M invoke {Transient Operating Points}
settle
if {[winfo exists $Q]} { event generate $Q <Escape> ; settle }
if {[winfo exists $Q]} { catch {ase::ui::annot_top_ask_cancel $K} ; settle ; set esc 0 } else { set esc 1 }
catch {ase::ui::annot_menu_sync $K}
check {U16 the question left by Escape: it is gone, nothing changed on the sheet and the entry is not ticked} \
  [list $esc [winfo exists $Q] [block] $::ase::ui::annot($K,top)] [list 1 0 {id = 77u | gd = 7m} 0]
# a result that kept nothing, through the menu: the sentence is seen in the window
file delete $AF
$M invoke {Transient Operating Points}
settle
catch {ase::ui::annot_menu_sync $K}
check {U18 the entry pressed for a result that kept nothing: no question; the sentence that names the cure stands over the session window's status bar; the entry is not ticked} \
  [list [winfo exists $Q] [s_ans ase::ui::status_why_up $K] $::ase::ui::annot($K,top)] \
  [list 0 "ase: Transient Operating Points: $NONE_BOTH" 0]
mkinfo $AF $FVARS [lrange $FROWS 0 0]
$M invoke {Transient Operating Points}
settle
catch {ase::ui::annot_menu_sync $K}
check {U19 pressed again for a result that kept one time: nothing is asked, the values are up, the entry is ticked, and the sentence of the refusal before it is gone from the window} \
  [list [winfo exists $Q] [block] $::ase::ui::annot($K,top) [s_ans ase::ui::status_why_up $K]] \
  [list 0 {time = 2n | id = 350u | gd = 15m} 1 {}]
# ---- the list's three buttons: OK, Apply, Cancel -------------------------------
# a press as the pointer makes it (the button's own bindings), not `invoke`
proc press {b} {
  if {![winfo exists $b]} { return 0 }
  update idletasks
  event generate $b <Enter>
  event generate $b <ButtonPress-1> -x 4 -y 4
  event generate $b <ButtonRelease-1> -x 4 -y 4
  settle
  return 1
}
proc pick_lb {i} {
  if {![winfo exists $::lb]} { return }
  $::lb selection clear 0 end ; $::lb selection set $i ; $::lb activate $i
}
proc sbar {} { return [expr {[winfo exists $::top.status.state] ? [$::top.status.state cget -text] : {NO STATE SEGMENT}}] }
# what the session log holds behind a mark, on an arm that writes one
set LOGF {}
catch {set LOGF [xschem get actionlog_filename]}
proc logtail {from} {
  if {$::LOGF eq {} || ![file readable $::LOGF]} { return NOLOG }
  return [string range [slurp $::LOGF] $from end]
}
proc loglen {} { return [expr {$::LOGF ne {} && [file readable $::LOGF] ? [string length [slurp $::LOGF]] : 0}] }
$M invoke {Transient Operating Points}
settle
mkinfo $AF $FVARS $FROWS
catch {ase::ui::annot_menu_sync $K}
set l19 [loglen]
$M invoke {Transient Operating Points}
settle
set lt19 [logtail $l19]
set btns {} ; set inview 1
foreach b {proceed apply cancel} {
  set bw $Q.btns.$b
  if {![winfo exists $bw]} { lappend btns "NO $b" ; set inview 0 ; continue }
  lappend btns [$bw cget -text]
  if {![winfo ismapped $bw] || [winfo rootx $bw] < 0 || [winfo rooty $bw] < 0
      || [winfo rootx $bw] + [winfo width $bw] > [winfo screenwidth $bw]
      || [winfo rooty $bw] + [winfo height $bw] > [winfo screenheight $bw]} { set inview 0 }
}
set order [expr {[winfo exists $Q.btns.apply] && [winfo rootx $Q.btns.proceed] < [winfo rootx $Q.btns.apply] && [winfo rootx $Q.btns.apply] < [winfo rootx $Q.btns.cancel]}]
say "note: U20 the list of the kept times is [expr {[winfo exists $Q] ? "[winfo width $Q]x[winfo height $Q] at [winfo rootx $Q],[winfo rooty $Q]" : {not up}}] on a screen of [winfo screenwidth .]x[winfo screenheight .]"
check {U20 the list of the kept times has the three buttons of Cadence's form, OK, Apply and Cancel, in that order from the left, and all three are on the screen} \
  [list [winfo exists $Q] $btns $order $inview] [list 1 {OK Apply Cancel} 1 1]
if {$lt19 eq {NOLOG}} {
  say "skip: U20b -- this arm writes no session log: what the list's opening writes into it was not read"
} else {
  set n19 {0 0}
  foreach l [split $lt19 "\n"] {
    if {[string trim $l] eq "set ::ase::ui::annot($K,top) 0"} { lset n19 0 [expr {[lindex $n19 0] + 1}] }
    if {[string match {*annot_top_picked*} $l]} { lset n19 1 [expr {[lindex $n19 1] + 1}] }
  }
  check {U20b the list's opening writes into the session log the line of the entry's tick alone, which given again changes nothing, and not the entry's call, which given again would open the list} \
    $n19 {1 0}
}
pick_lb 1
set l0 [loglen]
catch {focus $Q.btns.apply}
update
press $Q.btns.apply
set f21 [expr {[winfo exists $Q] ? [focus -lastfor $Q] : {NO LIST}}]
catch {ase::ui::annot_menu_sync $K}
check {U21c Apply pressed with the keyboard on the button: the keyboard is back in the list, so that the arrow keys step on from the applied time} \
  $f21 $lb
check {U21 a time chosen and Apply pressed: its values are on the sheet under their time, the entry is ticked, the status bar names the time, and the list stays up with that time chosen} \
  [list [winfo exists $Q] [expr {[winfo exists $lb] ? [$lb curselection] : {}}] [block] $::ase::ui::annot($K,top) [string match {* — sheet: transient at 5n} [sbar]]] \
  [list 1 1 {time = 5n | id = 340u | gd = 14m} 1 1]
set lt [logtail $l0]
if {$lt eq {NOLOG}} {
  say "skip: U21b -- this arm writes no session log: the line that Apply writes into it was not read"
} else {
  check {U21b and the session log holds the call that put that time up, with the time as the form writes it, so that the line given again does what was done} \
    [regexp -all -line "^ase::ui::annot_top_show [list $K] 5n\$" $lt] 1
}
pick_lb 2
press $Q.btns.apply
set b22 [block]
press $Q.btns.cancel
catch {ase::ui::annot_menu_sync $K}
check {U22 stepped to the next time with Apply, then Cancel pressed: the list is gone and what Apply put up stays, with its tick} \
  [list $b22 [winfo exists $Q] [block] $::ase::ui::annot($K,top) [string match {* — sheet: transient at 12n} [sbar]]] \
  [list {time = 12n | id = 4f | gd = 2p} 0 {time = 12n | id = 4f | gd = 2p} 1 1]
# the entry picked while ticked unticks, and a list that is up goes with the tick
$M invoke {Transient Operating Points}
settle
$M invoke {Transient Operating Points}
settle
pick_lb 0
press $Q.btns.apply
set up24 [list [winfo exists $Q] $::ase::ui::annot($K,top)]
set ::t_echo {}
catch {ase::ui::annot_menu_sync $K}
$M invoke {Transient Operating Points}
settle
catch {ase::ui::annot_menu_sync $K}
check {U23 with the list left up after Apply, the ticked entry picked in the menu: unticked, the list goes with the tick, the run's operating point is back, and one sentence says so} \
  [list $up24 [winfo exists $Q] [block] $::ase::ui::annot($K,top) [said {ase: Transient Operating Points at*}]] \
  [list {1 1} 0 {id = 77u | gd = 7m} 0 [list {ase: Transient Operating Points at 2n went off the schematic: the entry was unticked.}]]
# a list left up over a newer result: Apply is refused with the times the result holds, and the list goes
$M invoke {Transient Operating Points}
settle
pick_lb 2
mkinfo $AF $FVARS [lrange $FROWS 0 0]
set ::t_echo {}
press $Q.btns.apply
catch {ase::ui::annot_menu_sync $K}
check {U24 a list left up over a newer result that does not hold the chosen time: Apply is refused in the sentence that names the times the result holds, the list is closed, and nothing of the time is on the sheet} \
  [list [winfo exists $Q] [said {ase: Transient Operating Points*}] [string match {time =*} [block]] $::ase::ui::annot($K,top)] \
  [list 0 [list {ase: Transient Operating Points: the result in view holds no operating points at 12n. It holds them at 2n: pick the entry again and choose one of those.}] 0 0]
mkinfo $AF $FVARS $FROWS
catch {ase::ui::entry_done $K}
$M invoke {Transient Operating Points}
settle
pick_lb 1
press $Q.btns.proceed
catch {ase::ui::annot_menu_sync $K}
check {U25 OK by a press: the list is gone and the chosen time is up} \
  [list [winfo exists $Q] [block] $::ase::ui::annot($K,top)] [list 0 {time = 5n | id = 340u | gd = 14m} 1]
# ---- the status bar follows the sheet ------------------------------------------
catch {ase::ui::annot_goto_design $K}
catch {xschem set annot_show 0}
set s26a [regexp {sheet: transient} [sbar]]
uplevel #0 [$M cget -postcommand]
set s26b [list [regexp {sheet: transient} [sbar]] $::ase::ui::annot($K,top)]
catch {xschem set annot_show 1}
event generate $top <FocusIn>
settle
set s26c [regexp {sheet: transient at 5n} [sbar]]
uplevel #0 [$M cget -postcommand]
check {U26 a key of the schematic takes the values off the sheet (its mask shows nothing of an operating point): when the Annotate menu is next posted the status bar names no time and the entry is not ticked; the values back, the status bar names the time again when the session window gets the keyboard, and the entry is ticked} \
  [list $s26a $s26b $s26c $::ase::ui::annot($K,top)] {1 {0 0} 1 1}
# ---- an executable with no answer at all: one line under the field ---------------
set fnone [fake tinf_none {}]
use $fnone
set_rows [list $OPROW [tran {2n 5n}]]
open_tran
update
set wl {}
foreach f {accuracy dynparam infotimes} { lappend wl [expr {[winfo exists $F.why$f] ? [$F.why$f cget -text] : "NO LINE under $f"}] }
set above {}
catch {set above [s_ans ase::field_caption $SIM tran dynparam]}
set ey3 [expr {[winfo exists $F.itimessay] ? [winfo rooty $F.itimessay] + [winfo height $F.itimessay] : -1}]
set bt3 [expr {[winfo exists $W.btns] ? [winfo rooty $W.btns] : -1}]
set hy3 [expr {[winfo exists $F.whyinfotimes] && [winfo exists $F.whydynparam] ? [expr {[winfo reqheight $F.whyinfotimes] < [winfo reqheight $F.whydynparam]}] : -1}]
say "note: U27 with an executable that answers nothing the form asks for [winfo reqheight $W] of the screen's [winfo screenheight $W] pixels of height; the line that reads the times back ends at $ey3, the row of buttons begins at $bt3: [expr {$ey3 > 0 && $bt3 > 0 && $ey3 <= $bt3 && [winfo ismapped $F.itimessay] ? {in view} : {NOT in view without a scroll}}]"
check {U27 with an executable that offers none of the three: the reason stands under the fields above, whole, and under the field of the times ONE line names the field above that says it; the line is lower than the reason it points at, and the times the row carries are read back under it} \
  [list [lindex $wl 2] $hy3 [fsaid]] \
  [list "$CAP: not offered by this simulator either, for the reason given above under '$above'." 1 {2 times: 2n and 5n}]
set tip [s_ans ase::ui::chana_itimes_tip_text $K tran]
check {U27b the tool-tip of the field: it names the field with Cadence's word, gives the example, says what is kept and which entry puts it on the schematic, and with this executable the reason} \
  [list [string match "$CAP (the field infotimes of Cadence's transient options): *" $tip] [regexp {1u 1\.5u 2u} $tip] \
        [regexp {keeps every node, every branch and every value of every device} $tip] \
        [regexp {infotimes=\[…\]} $tip] [regexp {Results > Annotate > Transient Operating Points\.} $tip] \
        [expr {[string first "\n$CAP: " $tip] > 0}]] \
  {1 1 1 1 1 1}
catch {destroy $W}
# the same with the stock ngspice itself, where it is there: what is in view
if {!$HASSTOCK || !$STOCKPLAIN} {
  say "skip: U27c -- no stock ngspice without the feature at $STOCK: the form over it was not measured (row U27 holds the line over a stand-in that answers nothing)"
} else {
  use $STOCK
  set_rows [list $OPROW [tran {2n 5n}]]
  open_tran
  update
  set ey4 [expr {[winfo exists $F.itimessay] ? [winfo rooty $F.itimessay] + [winfo height $F.itimessay] : -1}]
  set bt4 [expr {[winfo exists $W.btns] ? [winfo rooty $W.btns] : -1}]
  set by4 [expr {[winfo exists $W.btns] ? [winfo rooty $W.btns] + [winfo height $W.btns] : -1}]
  say "note: U27c with the stock ngspice the form is [winfo width $W]x[winfo height $W] (it asks for [winfo reqheight $W]) on a screen [winfo screenheight $W] high; the line that reads the times back ends at $ey4, the row of buttons begins at $bt4 and ends at $by4"
  check {U27c with the stock ngspice and a row that carries times: the entry holds them, the line under the field's one line of reason reads them back, and that line is in view above the row of buttons, which is on the screen} \
    [list [expr {[winfo exists $F.infotimes] ? [$F.infotimes get] : {}}] [fsaid] \
          [string match "$CAP: not offered by this simulator either, for the reason given above under '*'." [expr {[winfo exists $F.whyinfotimes] ? [$F.whyinfotimes cget -text] : {}}]] \
          [expr {$ey4 > 0 && $bt4 > 0 && $ey4 <= $bt4 && [winfo ismapped $F.itimessay]}] [expr {$by4 > 0 && $by4 <= [winfo screenheight $W]}]] \
    {{2n 5n} {2 times: 2n and 5n} 1 1 1}
  catch {destroy $W}
}
# ---- the doors at which the sheet's numbers are asked for --------------------------
# an executable that states the feature and, started as a run, does what its `.do` file says
proc fake2 {name answer} {
  set p [file join $::scratch $name]
  spit $p "#!/bin/sh\nlast=; for w in \"\$@\"; do last=\$w; done\nif \[ \"\$last\" = \"--features\" \]; then cat '[spit $p.answer $answer]'; exit 0; fi\nif \[ -f '$p.do' \]; then . '$p.do'; fi\nexit 1\n"
  file attributes $p -permissions 0755
  return $p
}
set FX [fake2 tinf_fx2 $ANS]
use $FX
# a second results file of the bench: other numbers of the operating point; and a file that keeps 5n alone
proc mkraw2 {path} {
  set b "Title: * infotimes bench 2354\nDate: Fri Dec 18 10:05:15  2026\n"
  append b "Plotname: Operating Point\nFlags: real\nNo. Variables: 5\nNo. Points: 1\nVariables:\n"
  append b "\t0\t@d1\[gd\]\tadmittance\n\t1\ti(@d1\[id\])\tcurrent\n\t2\t@d.x1.d2\[gd\]\tadmittance\n\t3\ti(@d.x1.d2\[id\])\tcurrent\n\t4\tv(out)\tvoltage\n"
  append b "Binary:\n"
  append b [binary format d* {9.0e-3 9.9e-5 8.0e-3 8.8e-5 0.5}]
  return [spit $path $b]
}
set NEWRAW [mkraw2 [file join $scratch new.raw]]
set NEWINF [mkinfo [file join $scratch new.infotimes] $FVARS [lrange $FROWS 1 1]]
set RD [file join $scratch r1]
# the run before: its results and its kept points in the run directory, the netlist beside them,
# `Operating Point info` ticked; with `top`, the values of 2n up
proc fresh {{top 0}} {
  global RD K FVARS FROWS NL OPROW
  sess r1 [list $OPROW [tran {2n 5n 12n}]]
  spit [file join $RD tinf.spice] $NL
  mkraw [file join $RD tinf_ase.raw]
  mkinfo [file join $RD tinf_ase.infotimes] $FVARS $FROWS
  catch {file delete [file join $RD tinf_ase.spice]}
  catch {ase::ui::annot_goto_design $K}
  catch {xschem raw clear}
  set ::ase::ui::annot($K,top) 0 ; catch {ase::ui::annot_top_forget $K}
  set ::ase::ui::annot($K,op) 1 ; ase::ui::annot_apply $K op
  catch {ase::ui::annot_ensure_loaded $K 1}
  if {$top} { ase::ui::annot_top_show $K 2e-9 }
  settle
  set ::t_echo {}
}
# what the sheet shows of the session: the block, the file on the window, the tick's answer and the status bar's time
proc sheet {} {
  catch {ase::ui::annot_goto_design $::K}
  set a NONE ; catch {set a [file tail [xschem raw rawfile]]}
  return [list [block] $a [s_ans ase::ui::annot_top_shown $::K] [regexp {sheet: transient} [sbar]]]
}
proc wentoff {} { return [said {ase: Transient Operating Points at*}] }
# a run of session `k` through its window's Run of the netlist that is there; `do` is what the executable does
proc runx {k do {stop 0}} {
  if {$do eq {}} { catch {file delete $::FX.do} } else { spit $::FX.do $do }
  catch {ase::ui::do_run_existing $k}
  if {$stop} { after 700 ; update ; catch {ase::ui::do_stop $k} }
  set done [until [list expr "\[ase::ui::run_busy {$k}\] eq {}"] 30000]
  settle 25
  return $done
}
set BLANK {id = | gd =}
set NOW {ase: Transient Operating Points at 2n went off the schematic: no result is in view now.}
foreach {row how do stop} {R1 {a run that fails} {} 0 R2 {a run that Stop ends} "exec sleep 30\n" 1} {
  fresh
  set b0 [sheet]
  set d1 [runx $K $do $stop]
  set s1 [sheet]
  fresh 1
  set b1 [sheet]
  set d2 [runx $K $do $stop]
  set s2 [sheet] ; set w2 [wentoff]
  catch {ase::ui::annot_refresh_idle $K} ; settle
  check "$row with `Operating Point info` ticked, $how: the numbers of the run before, which the run deleted, are off the sheet when the run has ended" \
    [list $d1 $b0 $s1] [list 1 [list {id = 77u | gd = 7m} tinf_ase.raw 0 0] [list $BLANK NONE 0 0]]
  check "${row}b with `Transient Operating Points` ticked, $how: the values of the kept time of the run before are off the sheet, the tick and the status bar's time with them, and the entry says once why" \
    [list $d2 $b1 $s2 $w2 [wentoff]] [list 1 [list {time = 2n | id = 350u | gd = 15m} tinf_ase.infotimes.op 1 1] [list $BLANK NONE 0 0] [list $NOW] [list $NOW]]
}
# Session > Load State of a state with another run directory and no result
file mkdir [file join $scratch r_other]
foreach {tag kt} {R3 0 R3b 1} {
  fresh $kt
  set st2 [ase::session_state $K] ; dict set st2 rundir [file join $scratch r_other]
  ase::state_save [file join $scratch r_other.state] $st2
  set ld [s_ans ase::ui::do_load_state_from $K [file join $scratch r_other.state]]
  settle 15
  if {!$kt} {
    check {R3 with `Operating Point info` ticked, Session > Load State of a state with another run directory and no result: the numbers of the state before are off the sheet} \
      [list $ld [file tail [ase::rundir [ase::session_state $K]]] [sheet]] [list 1 r_other [list $BLANK NONE 0 0]]
  } else {
    check {R3b with `Transient Operating Points` ticked, the same Load State: the values of the kept time are off the sheet with the tick and the status bar's time, and the entry says once why} \
      [list $ld [sheet] [wentoff]] [list 1 [list $BLANK NONE 0 0] [list $NOW]]
  }
}
# a second session window on the same run directory
set K2 {}
if {[catch {
  if {![file isdirectory [file join $lib tinf ngspice_state2]]} { library_new_view aselib tinf ngspice_state2 ngspice_state1 }
  ase::open_state aselib tinf ngspice_state2
  settle
  set K2 [ase::session_key aselib tinf ngspice_state2]
} k2err]} { set K2 {} }
proc peer_on {} {
  global K2 RD OPROW
  set s2 [ase::session_state $K2]
  dict set s2 rundir $RD ; dict set s2 simulator ngspice ; dict set s2 analyses [list $OPROW [tran {5n}]] ; dict set s2 sweep {}
  ase::session_update $K2 $s2
}
if {$K2 eq {} || [ase::ui::window_for $K2] eq {}} {
  say "FAIL: R4 the second session window did not come up -> {$k2err} : FAIL" ; incr fail
} else {
  set GOOD "cp '$NEWRAW' '[file join $RD tinf_ase.raw]'\ncp '$NEWINF' '[file join $RD tinf_ase.infotimes]'\nexit 0\n"
  fresh ; peer_on
  set p4 [s_ans ase::ui::annot_peers $K2]
  set d4 [runx $K2 $GOOD]
  set s4 [sheet]
  fresh 1 ; peer_on
  set d4b [runx $K2 $GOOD]
  set s4b [sheet] ; set w4b [wentoff]
  check {R4 with `Operating Point info` ticked in the first window, the run of a second session window on the same run directory ends well: the second window names the first as a reader of its results file, and the sheet shows the numbers of the new run} \
    [list $p4 $d4 $s4] [list [list $K] 1 [list {id = 99u | gd = 9m} tinf_ase.raw 0 0]]
  check {R4b with `Transient Operating Points` ticked in the first window at a time the new run did not keep: its values go, with its tick and its status bar's time, the first window says once why, and the sheet shows the new run's operating point} \
    [list $d4b $s4b $w4b] [list 1 [list {id = 99u | gd = 9m} tinf_ase.raw 0 0] \
      [list {ase: Transient Operating Points at 2n went off the schematic: the result in view did not keep that time.}]]
  fresh ; peer_on
  set d5 [runx $K2 {}]
  set s5 [sheet]
  fresh 1 ; peer_on
  set d5b [runx $K2 {}]
  set s5b [sheet] ; set w5b [wentoff]
  check {R5 with `Operating Point info` ticked in the first window, the second window's run fails: the numbers of the run before are off the sheet} \
    [list $d5 $s5] [list 1 [list $BLANK NONE 0 0]]
  check {R5b with `Transient Operating Points` ticked in the first window, the second window's run fails: the values go with the tick and the status bar's time, and the first window says once that no result is in view} \
    [list $d5b $s5b $w5b] [list 1 [list $BLANK NONE 0 0] [list $NOW]]
  # the second session window on a run directory of its own
  proc peer_own {} {
    global K2 scratch OPROW NL
    set d [file join $scratch r2]
    file mkdir $d
    spit [file join $d tinf.spice] $NL
    set s2 [ase::session_state $K2]
    dict set s2 rundir $d ; dict set s2 simulator ngspice ; dict set s2 analyses [list $OPROW [tran {5n}]] ; dict set s2 sweep {}
    ase::session_update $K2 $s2
    return $d
  }
  set BUMP {ase: Transient Operating Points at 2n went off the schematic: another ASE-L window put its own values on that schematic.}
  fresh 1 ; set RD2 [peer_own]
  set d10 [runx $K2 {}]
  set s10 [sheet] ; set w10 [wentoff]
  fresh 1 ; peer_own
  set d10b [runx $K2 "cp '$NEWRAW' '[file join $RD2 tinf_ase.raw]'\nexit 0\n"]
  set s10b [sheet] ; set w10b [wentoff]
  check {R10 two session windows on one design window, each with a run directory of its own, the first's kept time up, the second's run fails: the second has nothing to put, so the kept time stays on the sheet with its tick and its status bar's time, and nothing is said} \
    [list $d10 $s10 $w10] [list 1 [list {time = 2n | id = 350u | gd = 15m} tinf_ase.infotimes.op 1 1] {}]
  check {R10b the same, the second's run ends well: its operating point is on the sheet, the first window's tick and its status bar's time go, and the first window says once that another window put its own values there} \
    [list $d10b $s10b $w10b] [list 1 [list {id = 99u | gd = 9m} tinf_ase.raw 0 0] [list $BUMP]]
  # one run directory, the second's run is stopped: with the first's time kept anew, and with nothing kept
  fresh ; peer_on
  ase::ui::annot_top_show $K 5e-9 ; settle ; set ::t_echo {}
  set d11 [runx $K2 "cp '$NEWINF' '[file join $RD tinf_ase.infotimes]'\nexec sleep 30\n" 1]
  set s11 [sheet] ; set w11 [wentoff]
  fresh 1 ; peer_on
  set d11b [runx $K2 "exec sleep 30\n" 1]
  set s11b [sheet] ; set w11b [wentoff]
  check {R11 two session windows on one run directory, the first's kept time up, the second's run is stopped after it kept that time: the values are made again from what the run left, the tick stays, and nothing is said of another window} \
    [list $d11 $s11 $w11] [list 1 [list {time = 5n | id = 340u | gd = 14m} tinf_ase.infotimes.op 1 1] {}]
  check {R11b the same, stopped before it kept any time: the first window's values go with its tick, and it says once its own reason, not that another window put values there} \
    [list $d11b $s11b $w11b] [list 1 [list $BLANK NONE 0 0] [list $NOW]]
  # the second window puts its own time up, then is closed with its values up
  fresh 1 ; peer_on
  mkinfo [file join $RD tinf_ase.infotimes] $FVARS $FROWS
  set r6 [s_ans ase::ui::annot_top_show $K2 5e-9]
  settle
  set s6 [list [s_ans ase::ui::annot_top_shown $K] [regexp {sheet: transient} [sbar]] [s_ans ase::ui::annot_top_shown $K2] [wentoff]]
  check {R6 the second window puts the values of its own time on the schematic while the first window's are up: the first window's tick and its status bar's time go, it says once that another window did it, and the second window's tick is on} \
    [list $r6 $s6] [list 1 [list 0 0 1 [list {ase: Transient Operating Points at 2n went off the schematic: another ASE-L window put its own values on that schematic.}]]]
  catch {ase::ui::close $K2}
  settle
  catch {ase::ui::annot_goto_design $K}
  check {R7 the second window is closed with its values up: its record of the time goes with the window, and the values stay on the sheet under their time until something asks} \
    [list [dict exists $::ase::ui::topview $K2] [string match {time = 5n*} [block]]] {0 1}
}
# a transient that Stop ended left kept points and no results file
fresh
file delete [file join $RD tinf_ase.raw]
uplevel #0 [$M cget -postcommand]
set st8 {}
foreach e {{Operating Point info} {DC Node Voltages} {Transient Node Voltages (at cursor)} {Transient Operating Points}} { lappend st8 [$M entrycget $e -state] }
check {R8 where a run left kept points and no results file (a transient that Stop ended), the entry of the kept points can be pressed while the three that read the results file are greyed} \
  $st8 {disabled disabled disabled normal}
# the question is never asked where nothing of an operating point is shown
fresh
catch {xschem set annot_show 0}
set d9 [runx $K {}]
check {R9 with nothing of an operating point shown on the schematic, a run that fails takes nothing off and attaches nothing: the question is asked only where something of this session's is shown} \
  [list $d9 [lindex [sheet] 1]] {1 tinf_ase.raw}
# ---- the annotation keys after a door that was passed with annotation switched off -----
# `6` and `Alt-6` (cadence::annot_mode), loaded the way the session window loads them
catch {ase::ui::annot_tran_helper}
# one press: the mask, what the sheet shows, the held status line, and what was said of values taken off
proc key6 {mode} {
  catch {ase::ui::annot_goto_design $::K}
  set ::t_echo {}
  catch {cadence::annot_mode $mode}
  settle
  set m [mask]
  set sm {} ; catch {set sm [xschem get statusmsg]}
  return [list $m [sheet] $sm [said {*The values that were here were taken off*}]]
}
proc keys_off {} {
  catch {ase::ui::annot_goto_design $::K}
  catch {cadence::annot_mode none}
  settle
}
set SHOWS(op) {Showing device operating-point values on the schematic.}
set SHOWS(opvolt) {Showing DC node voltages on the schematic.}
set GONE(run) { The values that were here were taken off: they are from an earlier run, and this state has no results now (a failed or stopped run leaves none). Run the simulation again.}
set GONE(state) { The values that were here were taken off: they are from another run directory, and the state loaded now has no results in its own. Run it, or load its results.}
# what the status line holds of them: the short form
set SHORT(run) {Values of an earlier run taken off. Run the simulation again.}
set SHORT(state) {Values of another run directory taken off. Run it, or load results.}
foreach {row how why} {
  R12 {a run that fails} run
  R13 {a run that Stop ends} run
  R14 {Session > Load State of a state with another run directory and no result} state
} {
  foreach kt {0 1} {
    set got {} ; set exp {}
    foreach mode {op opvolt} {
      fresh $kt
      keys_off
      switch -- $row {
        R12 { runx $K {} }
        R13 { runx $K "exec sleep 30\n" 1 }
        R14 {
          set st2 [ase::session_state $K] ; dict set st2 rundir [file join $scratch r_other]
          ase::state_save [file join $scratch r_other.state] $st2
          s_ans ase::ui::do_load_state_from $K [file join $scratch r_other.state]
          settle 15
        }
      }
      set at [lindex [sheet] 1]
      set k1 [key6 $mode]
      set k2 [key6 $mode]
      lappend got [list $at $k1 [lindex $k2 1] [lindex $k2 3]]
      set msg "$SHOWS($mode)$GONE($why)"
      lappend exp [list [expr {$kt ? {tinf_ase.infotimes.op} : {tinf_ase.raw}}] \
        [list [expr {$mode eq {op} ? 1 : 2}] [list $BLANK NONE 0 0] $SHORT($why) [list $msg]] [list $BLANK NONE 0 0] {}]
    }
    if {!$kt} {
      check "$row annotation switched off with `Operating Point info` up, then $how (the run's end owes nothing to a sheet that shows nothing: the file stays on the window), then the key `6`, and the same with `Alt-6`: the numbers of before do not come back, the file is taken off, one sentence names the cure (whole where the session's sentences are read, in its short form on the status line), and the key pressed again shows nothing" \
        $got $exp
    } else {
      check "${row}b the same with the values of a kept time up before annotation went off: they do not come back, the entry's tick and the status bar's time are off, and the one sentence names the cure" \
        $got $exp
    }
  }
}
# a database from anywhere else is shown as before
fresh
keys_off
runx $K {}
set ELSE [mkraw [file join $scratch elsewhere.raw]]
catch {ase::ui::annot_goto_design $K}
catch {xschem annotate_op $ELSE}
set k15 [key6 op]
check {R15 a database loaded by hand from anywhere else, with the session holding no result after a failed run: the key shows its numbers as before and takes nothing off} \
  [list [lindex $k15 0] [lrange [lindex $k15 1] 0 1] [lindex $k15 2] [lindex $k15 3]] \
  [list 1 [list {id = 77u | gd = 7m} elsewhere.raw] "$SHOWS(op) These results were already loaded." {}]
# the session's record of its file goes when the session takes the file off
fresh
set st2 [ase::session_state $K] ; dict set st2 rundir [file join $scratch r_other]
ase::state_save [file join $scratch r_other.state] $st2
s_ans ase::ui::do_load_state_from $K [file join $scratch r_other.state]
settle 15
set b16 [lrange [sheet] 0 1]
catch {ase::ui::annot_goto_design $K}
catch {xschem annotate_op [file join $RD tinf_ase.raw]}
catch {ase::ui::annot_view_idle $K}
settle 12
set s16 [lrange [sheet] 0 1]
set k16 [key6 op]
check {R16 after the session took its own file off the window (a state loaded with no result), a file of the same path loaded by hand is a database from elsewhere: the question asked again leaves it, and the key shows it} \
  [list $b16 $s16 [lrange [lindex $k16 1] 0 1] [lindex $k16 3]] \
  [list [list $BLANK NONE] [list {id = 77u | gd = 7m} tinf_ase.raw] [list {id = 77u | gd = 7m} tinf_ase.raw] {}]
# the session's file put on the window by the key, with no tick of the menu
fresh
keys_off
catch {xschem raw clear}
catch {ase::ui::annot_put_note $K {}}
set k17 [key6 op]
set d17 [runx $K {}]
set s17 [lrange [sheet] 0 1]
check {R17 the key `6` puts the session's results on the sheet (no entry of the menu was ticked), then a run fails with annotation on: the numbers of the run before are off the sheet, as where the menu's entry put them there} \
  [list [lrange [lindex $k17 1] 0 1] $d17 $s17] [list [list {id = 77u | gd = 7m} tinf_ase.raw] 1 [list $BLANK NONE]]
# another result in view: the key shows that one
fresh
file mkdir [file join $scratch r_has]
mkraw2 [file join $scratch r_has tinf_ase.raw]
spit [file join $scratch r_has tinf.spice] $NL
set st3 [ase::session_state $K] ; dict set st3 rundir [file join $scratch r_has]
ase::state_save [file join $scratch r_has.state] $st3
keys_off
s_ans ase::ui::do_load_state_from $K [file join $scratch r_has.state]
settle 15
set k18 [key6 op]
fresh 1
keys_off
set d18 [runx $K "cp '$NEWRAW' '[file join $RD tinf_ase.raw]'\ncp '$NEWINF' '[file join $RD tinf_ase.infotimes]'\nexit 0\n"]
set k18b [key6 op]
check {R18 annotation switched off, then a state loaded that has results in another run directory, then the key `6`: the sheet shows that state's numbers, not those of the state before; and with a kept time up, a run that ends well and kept another time: the key shows the new run's operating point and the entry's tick is off} \
  [list [lrange [lindex $k18 1] 0 1] $d18 [lindex $k18b 1]] \
  [list [list {id = 99u | gd = 9m} tinf_ase.raw] 1 [list {id = 99u | gd = 9m} tinf_ase.raw 0 0]]
# a kept time ticked, annotation off, a run that keeps the time anew (and one that keeps another), then the key
fresh
ase::ui::annot_top_show $K 5e-9 ; settle
keys_off
set d19 [runx $K "cp '$NEWRAW' '[file join $RD tinf_ase.raw]'\ncp '$NEWINF' '[file join $RD tinf_ase.infotimes]'\nexit 0\n"]
set k19 [key6 op]
set w19 [wentoff]
fresh 1
keys_off
runx $K "cp '$NEWRAW' '[file join $RD tinf_ase.raw]'\ncp '$NEWINF' '[file join $RD tinf_ase.infotimes]'\nexit 0\n"
key6 op
set w19b [wentoff]
check {R19 a kept time ticked, annotation switched off, a run that ends well and keeps that time anew, then the key `6`: the new run's operating point is shown, the tick is off, and the entry says once why and what brings the time of the new run up; where the new run kept another time, it says that} \
  [list $d19 [lindex $k19 1] $w19 $w19b] \
  [list 1 [list {id = 99u | gd = 9m} tinf_ase.raw 0 0] \
    [list {ase: Transient Operating Points at 5n went off the schematic: a newer result is in view; tick the entry again to see that time of the new run.}] \
    [list {ase: Transient Operating Points at 2n went off the schematic: the result in view did not keep that time.}]]
# ---- a run on a session window's results file that the window's own callback does not end ----
# every question about the sheet's numbers at a run's end goes through one proc: who was asked, and how often
set ::t_asks {}
proc ::t_ask {cmd op} { lappend ::t_asks [lindex $cmd 1] }
trace add execution ::ase::ui::annot_refresh_after_run enter ::t_ask
proc asks {k} { return [llength [lsearch -all -exact $::t_asks $k]] }
# a run of session `k` started by a script, the stand-in failing at once: the status its wait answers
proc scriptrun {k} {
  catch {file delete $::FX.do}
  set ::t_asks {} ; set ::t_echo {}
  set r NORUN
  catch {set r [ase::wait [ase::run_deck [ase::session_state $k] [file join $::RD tinf.spice]]]}
  settle 25
  return $r
}
set UP2 [list {time = 2n | id = 350u | gd = 15m} tinf_ase.infotimes.op 1 1]
fresh 1
set b21 [sheet]
set r21 [scriptrun $K]
check {R21 the session window shows a kept time's values and a run of that session that a script starts (not the window's own door) fails: the values, the tick and the status bar's time go off, the entry says once why, and the session was asked once} \
  [list $b21 $r21 [sheet] [wentoff] [asks $K]] [list $UP2 1 [list $BLANK NONE 0 0] [list $NOW] 1]
set K3 {}
catch {
  if {![file isdirectory [file join $lib tinf ngspice_state3]]} { library_new_view aselib tinf ngspice_state3 ngspice_state1 }
  set K3 [ase::session_key aselib tinf ngspice_state3]
  ase::session_open $K3 [file normalize [xschem cellview_path aselib/tinf ngspice_state3]]
}
fresh 1
catch {
  set s3 [ase::session_state $K3]
  dict set s3 rundir $RD ; dict set s3 simulator ngspice ; dict set s3 analyses [list $OPROW [tran {5n}]] ; dict set s3 sweep {}
  ase::session_update $K3 $s3
}
set b22 [sheet]
set r22 [scriptrun $K3]
check {R22 the same window, and a second session with no window on the same results file whose run by a script fails: the window's values, tick and status bar's time go off, it says once why and was asked once; the session that ran holds nothing on a sheet and was not asked} \
  [list [s_ans ase::ui::window_for $K3] $b22 $r22 [sheet] [wentoff] [asks $K] [asks $K3]] \
  [list {} $UP2 1 [list $BLANK NONE 0 0] [list $NOW] 1 0]
catch {ase::session_close $K3}
set K2 {}
catch {
  ase::open_state aselib tinf ngspice_state2
  settle
  set K2 [ase::session_key aselib tinf ngspice_state2]
}
if {$K2 eq {} || [ase::ui::window_for $K2] eq {}} {
  say "FAIL: R23 the second session window did not come up : FAIL" ; incr fail
} else {
  fresh 1 ; peer_on
  set ::t_asks {}
  set d23 [runx $K2 "exec sleep 30\n" 1]
  check {R23 two session windows on one results file, the first's kept time up, the second runs through its own door and is stopped: the first is asked once (by the second's own end of run, and not a second time for the results file) and says its one sentence once; the second is asked once} \
    [list $d23 [sheet] [wentoff] [asks $K] [asks $K2]] [list 1 [list $BLANK NONE 0 0] [list $NOW] 1 1]
  # three sessions on one results file: one with no window put the file's numbers on the sheet, then the
  # first window shows a kept time over them, then the second window runs through its own door and keeps none
  fresh ; peer_on
  catch {
    ase::session_open $K3 [file normalize [xschem cellview_path aselib/tinf ngspice_state3]]
    set s3 [ase::session_state $K3]
    dict set s3 rundir $RD ; dict set s3 simulator ngspice ; dict set s3 analyses [list $OPROW [tran {5n}]] ; dict set s3 sweep {}
    ase::session_update $K3 $s3
  }
  set ::ase::ui::annot($K3,op) 1
  catch {ase::ui::annot_goto_design $K3}
  catch {xschem raw clear}
  catch {ase::ui::annot_ensure_loaded $K3 1}
  catch {ase::ui::annot_goto_design $K}
  catch {ase::ui::annot_top_show $K 2e-9}
  settle
  set h25 {} ; catch {dict for {w rec} $::ase::ui::annot_put { lappend h25 [lindex $rec 0] }}
  set b25 [sheet]
  set ::t_asks {} ; set ::t_echo {}
  set d25 [runx $K2 "cp '$NEWRAW' '[file join $RD tinf_ase.raw]'\nexit 0\n"]
  check {R25 three sessions on one results file: a session with no window holds the note of the file's numbers, the first window shows a kept time, the second runs through its own door and keeps none: the first window's values go with its own reason (the result in view kept none), not with another window's numbers put first, and each session was asked once} \
    [list [expr {$K3 ne {} && $h25 eq [list $K3]}] $b25 $d25 [llength [wentoff]] \
          [string match {ase: Transient Operating Points at 2n went off the schematic: the result in view kept no operating points of its transient*} [lindex [wentoff] 0]] \
          [asks $K] [asks $K2] [asks $K3]] \
    [list 1 $UP2 1 1 1 1 1 1]
  catch {unset ::ase::ui::annot($K3,op)}
  catch {ase::session_close $K3}
  catch {ase::ui::close $K2}
  settle
}
set ALLINF [mkinfo [file join $scratch all.infotimes] $FVARS $FROWS]
fresh 1
set ::t_asks {}
set d24 [runx $K "cp '$NEWRAW' '[file join $RD tinf_ase.raw]'\ncp '$ALLINF' '[file join $RD tinf_ase.infotimes]'\nexit 0\n"]
check {R24 the window's own run that ends well and keeps the time anew: the values are made again under their tick, nothing is said, and the session was asked once, by its own end of run} \
  [list $d24 [sheet] [wentoff] [asks $K]] [list 1 $UP2 {} 1]
catch {trace remove execution ::ase::ui::annot_refresh_after_run enter ::t_ask}
# the short forms against the status line's label, at the size the schematic window has where no place is
# remembered for it. A place remembered in the home (the file `geometry` of the configuration folder, by the
# sheet's name) can be of any size, and in the regression's display lane the home is one for every suite: the
# window then comes up at what an earlier suite left. So the row asks for the window's own size first, waits
# for it (bounded), measures, and gives the window its place back.
set sl .statusbar.1
if {![winfo exists $sl]} {
  say "FAIL: R20 the schematic window's status line label is not there : FAIL" ; incr fail
} else {
  set g20 [wm geometry .]
  wm geometry . {}
  for {set i20 0} {$i20 < 60} {incr i20} {
    update
    if {[winfo width .] == [winfo reqwidth .]} break
    after 50
  }
  settle
  set sf [$sl cget -font]
  proc sl_room {} { return [expr {[winfo width $::sl] - 2 * ([$::sl cget -bd] + [$::sl cget -padx] + [$::sl cget -highlightthickness])}] }
  update
  set room0 [sl_room] ; set lw0 [winfo width $sl]
  set o20 {}
  foreach w {run state} { lappend o20 [expr {$room0 - [font measure $sf $SHORT($w)] >= 20}] }
  set whole [font measure $sf "$SHOWS(op)$GONE(run)"]
  check "R20 the short forms of the key's two sentences fit the status line's label of the schematic window at the size it has where no place is remembered for it, each with 20 px or more to spare, where the whole sentence does not fit (here, on a screen of [winfo screenwidth .]x[winfo screenheight .]: the window is [winfo width .] px wide and the label $lw0 px, [expr {$lw0 - $room0}] px of it its own border; the short forms are [font measure $sf $SHORT(run)] px and [font measure $sf $SHORT(state)] px, the whole sentence $whole px)" \
    [list $o20 [expr {$whole > $room0}]] {{1 1} 1}
  catch {wm geometry . $g20} ; settle
}
catch {xschem raw clear}
catch {xschem set annot_show 0}
check {U17 nothing raised in the background while the form, the menu and the question were driven} $::bgerrs {}
interp bgerror {} $oldbg
catch {ase::ui::close $K}
} uerr]} {
  say "FAIL: U the display section raised -> {[lindex [split $uerr "\n"] 0]} : FAIL" ; incr fail
  catch {say "      $::errorInfo"}
}
}

catch {rename ::ase::echo {} ; rename ::ase::t_echo_real ::ase::echo}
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
