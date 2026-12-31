# tests/headless/test_sky130_well_diode_rs_2450.tcl -- the two well diodes beside the sky130
# p-diffusion and p-well resistors have the series resistance of the PDK's older library, 900,
# not 900e-12, so the current at the resistor's pins is right (issue 2450).
#
#   WD1  the two subcircuits of the combined library hold `rs = 900`
#   WD2  the middle of a divider of two equal resistors, 1.8 V across it, the body at 1.8 V,
#        within 1 mV of the value simulated without the diodes' fault, with the matrix solvers
#        this ngspice has: two p-well and two p-diffusion sizes (needs ngspice)
# Run: tests/headless/run_suites.sh --nogui test_sky130_well_diode_rs_2450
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
set scr [test_scratch well_diode_rs_2450]
set MODELS [file join $repo sky130A models libs.tech combined]

set fd [open [file join $MODELS continuous models_diodes.spice]] ; set lib [read $fd] ; close $fd
foreach d {pw2dn pd2nw} {
  set name sky130_fd_pr__model__parasitic__diode_$d
  set rs {}
  if {[regexp -nocase -indices "\\n\\.subckt +$name\\M" $lib at]} {
    set at [lindex $at 0]
    set body [string range $lib $at [string first "\n.ends" $lib $at]]
    foreach {- v} [regexp -all -inline -nocase -line {^\+ *rs *= *(.*?) *$} $body] { lappend rs $v }
  }
  check "WD1 the series resistance of diode_$d" $rs 900
}

set sims {}
foreach s [list [lindex [auto_execok ngspice] 0] /usr/bin/ngspice] {
  if {$s eq {} || ![file executable $s]} continue
  set real [file normalize $s]
  catch { set real [exec readlink -f $s] }
  if {![dict exists $sims $real]} { dict set sims $real $s }
}
if {![llength $sims]} { skip WD2 "no ngspice on PATH" }
put $scr/.spiceinit "set num_threads=2\n"

# {cell W L volt}
set cases {
  res_iso_pw     2.65 26.5 0.9118
  res_iso_pw     2.65 265  0.9118
  res_generic_pd 0.42 10   0.9000
  res_generic_pd 2    100  0.9000
}
# the middle of each divider: {volt volt ...}, {} for one that was not simulated
proc middles {prog solver} {
  global scr cases MODELS
  set r {}
  set i 0
  set t "* dividers of sky130 resistors with well diodes\n.lib \"$MODELS/sky130.lib.spice\" tt\n.temp 27\n.options reltol=1e-5 $solver\n"
  foreach {cell w l v} $cases {
    incr i
    append t "V$i a$i 0 1.8\nXA$i a$i m$i a$i sky130_fd_pr__$cell W=$w L=$l\nXB$i m$i 0 a$i sky130_fd_pr__$cell W=$w L=$l\n"
  }
  append t ".control\nset numdgt=8\nop\n"
  for {set k 1} {$k <= $i} {incr k} { append t "print v(m$k)\n" }
  append t ".endc\n.end\n"
  put $scr/div.cir $t
  set cmd [list $prog -b div.cir]
  if {[auto_execok timeout] ne {}} { set cmd [concat {timeout 200} $cmd] }
  set was [pwd] ; cd $scr
  catch {exec {*}$cmd < /dev/null 2>@1} out
  cd $was
  for {set k 1} {$k <= $i} {incr k} {
    set v {}
    regexp -line "^v\\(m$k\\) = (\\S+)" $out -> v
    lappend r $v
  }
  return $r
}
foreach {real prog} $sims {
  # an ngspice without KLU takes the word and solves with its own solver
  foreach solver {sparse klu} {
    set far {}
    foreach {cell w l want} $cases got [middles $prog [expr {$solver eq {klu} ? {klu} : {}}]] {
      if {![string is double -strict $got] || abs($got - $want) > 1e-3} { lappend far [list $cell $w $l $got] }
    }
    check "WD2 $real, $solver: the middle of four dividers, within 1 mV" $far {}
  }
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks, $nskip skipped)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
