# tests/headless/test_sky130_diode_rs_2457.tcl -- the diodes of the combined sky130 library have
# the series resistance of the PDK's older library (900, 981 or 600), not 1e-12 of it, so a node
# with resistance at a diode's anode reads right (issue 2457; the two well diodes: issue 2450).
#
#   RS1  the series resistance written in the library for each of the 13 diodes
#   RS2  no diode of the file has a resistance above 0 with the factor 1e-12
#   RS3  two 100k resistors from 1.8 V, the anode of a reverse biased diode at the middle: 0.9 V
#        within 1 mV, each of the 13, with both matrix solvers (needs ngspice)
#   RS4  pfet_20v0 on 10 V with 100k to ground: the drain within 5 mV of its value with the right
#        resistance, where it read above its own supply (needs ngspice)
# Run: tests/headless/run_suites.sh --nogui test_sky130_diode_rs_2457
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]

set fail 0 ; set npass 0 ; set nskip 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}
proc skip {names why} { global nskip ; incr nskip ; puts "skip: $names -- $why" }
proc put {f text} { set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }

set repo [file normalize [file join $here .. ..]]
set scr [test_scratch diode_rs_2457]
set MODELS [file join $repo sky130A models libs.tech combined]

set diodes {
  model__parasitic__diode_ps2dn__extended_drain 900
  model__parasitic__diode_ps2dn                 900
  model__parasitic__diode_pw2dn_defet           900
  diode_pw2nd_05v5_defet                        981
  diode_pw2nd_05v5_lvt                          981
  diode_pw2nd_05v5_nvt                          600
  diode_pw2nd_05v5                              981
  diode_pw2nd_11v0                              981
  photodiode                                    900
  diode_pd2nw_05v5_hvt                          600
  diode_pd2nw_05v5_lvt                          600
  diode_pd2nw_05v5                              600
  diode_pd2nw_11v0                              600
}
set fd [open [file join $MODELS continuous models_diodes.spice]] ; set lib [read $fd] ; close $fd
foreach {d want} $diodes {
  set rs {}
  # the name is followed by a blank: \M alone takes diode_ps2dn for its __extended_drain form too
  if {[regexp -nocase -indices "\\n\\.subckt +sky130_fd_pr__$d " $lib at]} {
    set at [lindex $at 0]
    set body [string range $lib $at [string first "\n.ends" $lib $at]]
    # `rs = {rs_int}` names the subcircuit's own parameter, whose value is the one to read
    foreach {- v} [regexp -all -inline -nocase -line {^(?:\+|\.param) *rs(?:_int)? *= *(.*?) *$} $body] {
      if {![string match -nocase *rs_int* $v]} { lappend rs $v }
    }
  }
  check "RS1 the series resistance of $d" $rs $want
}
set left {}
foreach line [split $lib \n] {
  if {[string match {[*]*} $line]} continue
  if {[regexp -nocase {\mrs(_int)? *= *\{? *([0-9.]+) *\* *1e-12} $line - - v] && $v != 0} { lappend left $line }
}
check "RS2 no series resistance above 0 has the factor 1e-12" $left {}

set sims {}
foreach s [list [lindex [auto_execok ngspice] 0] /usr/bin/ngspice] {
  if {$s eq {} || ![file executable $s]} continue
  set real [file normalize $s]
  catch { set real [exec readlink -f $s] }
  if {![dict exists $sims $real]} { dict set sims $real $s }
}
if {![llength $sims]} { skip "RS3 RS4" "no ngspice on PATH" }
put $scr/.spiceinit "set num_threads=2\n"

proc simulate {prog text} {
  global scr
  put $scr/deck.cir $text
  set cmd [list $prog -b deck.cir]
  if {[auto_execok timeout] ne {}} { set cmd [concat {timeout 200} $cmd] }
  set was [pwd] ; cd $scr
  catch {exec {*}$cmd < /dev/null 2>@1} out
  cd $was
  return $out
}
proc volt {out node} {
  set v {}
  regexp -line "^v\\($node\\) = (\\S+)" $out -> v
  return $v
}
proc near {got want tol} { expr {[string is double -strict $got] && abs($got - $want) <= $tol} }

foreach {real prog} $sims {
  # an ngspice without KLU takes the word and solves with its own solver
  foreach solver {sparse klu} {
    set t "* sky130 diodes beside resistors\n.lib \"$MODELS/sky130.lib.spice\" tt\n.temp 27\n.options $solver\nVd vdd 0 1.8\nVh vh 0 10\nVg g 0 8.9\n"
    append t "XP d g vh vh sky130_fd_pr__pfet_20v0 w=60 l=0.5\nRP d 0 100k\n"
    set i 0
    foreach {d -} $diodes {
      incr i
      append t "RA$i vdd m$i 100k\nRB$i m$i 0 100k\nXD$i m$i vdd sky130_fd_pr__$d area=100 perim=40\n"
    }
    append t ".control\nset numdgt=8\nop\nprint v(d)\n"
    for {set k 1} {$k <= $i} {incr k} { append t "print v(m$k)\n" }
    append t ".endc\n.end\n"
    set out [simulate $prog $t]
    set far {} ; set k 0
    foreach {d -} $diodes {
      incr k
      set v [volt $out m$k]
      if {![near $v 0.9 1e-3]} { lappend far [list $d $v] }
    }
    check "RS3 $real, $solver: the middle of a divider with each diode, within 1 mV" $far {}
    set v [volt $out d]
    check "RS4 $real, $solver: the drain of pfet_20v0 with 100k, within 5 mV of 1.1447 (got $v)" [near $v 1.1447 5e-3] 1
  }
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks, $nskip skipped)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
