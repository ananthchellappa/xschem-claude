# tests/headless/test_sky130_well_diode_rs_2450.tcl -- the two well diodes beside the sky130
# p-diffusion and p-well resistors have the series resistance of the PDK's older library, 900,
# not 900e-12, so the current at the resistor's pins is right (issue 2450).
#
#   WD1  the two subcircuits of the combined library hold `rs = 900`
#   WD2  the middle of a divider of two equal resistors, 1.8 V across it, the body at 1.8 V,
#        within 1 mV of the value simulated without the diodes' fault, with the matrix solvers
#        this ngspice has: two p-well and two p-diffusion sizes (needs ngspice)
#   WD3  a transient with a p-channel and an n-channel 16 V transistor runs to its end at 8 ns;
#        with 900e-12 it stops before 4 ns, "Timestep too small" (needs ngspice)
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
if {![llength $sims]} { skip "WD2 WD3" "no ngspice on PATH" }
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
# a 5 V inverter drives the gate of a 16 V p-channel transistor on vh; a 16 V n-channel one
# passes its drain to a weak pull-down and a second 5 V inverter
set stall {
XMP1 b a vh vh sky130_fd_pr__pfet_g5v0d10v5 L=1 W=1 nf=1 ad=0.29 as=0.29 pd=2.58 ps=2.58 nrd=0.29 nrs=0.29 sa=0 sb=0 sd=0 mult=1
XMN1 b a vl vl sky130_fd_pr__nfet_g5v0d10v5 L=0.5 W=20 nf=1 ad=5.8 as=5.8 pd=40.58 ps=40.58 nrd=0.0145 nrs=0.0145 sa=0 sb=0 sd=0 mult=2 m=2
XMP2 c b vh vh sky130_fd_pr__pfet_g5v0d16v0 L=0.66 W=5 nf=1 ad=1.45 as=1.45 pd=10.58 ps=10.58 nrd=0.058 nrs=0.058 sa=0 sb=0 sd=0 mult=2 m=2
XMN2 c vdd d 0 sky130_fd_pr__nfet_g5v0d16v0 L=0.7 W=5 nf=1 ad=1.45 as=1.45 pd=10.58 ps=10.58 nrd=0.058 nrs=0.058 sa=0 sb=0 sd=0 mult=1
XMN3 d vdd 0 0 sky130_fd_pr__nfet_g5v0d10v5 L=4 W=1 nf=1 ad=0.29 as=0.29 pd=2.58 ps=2.58 nrd=0.29 nrs=0.29 sa=0 sb=0 sd=0 mult=1
XMP4 e d vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=1 W=1 nf=1 ad=0.29 as=0.29 pd=2.58 ps=2.58 nrd=0.29 nrs=0.29 sa=0 sb=0 sd=0 mult=1
XMN4 e d 0 0 sky130_fd_pr__nfet_g5v0d10v5 L=0.5 W=2 nf=1 ad=0.58 as=0.58 pd=4.58 ps=4.58 nrd=0.145 nrs=0.145 sa=0 sb=0 sd=0 mult=1
VH vh 0 4.15
VL vl 0 -0.77
VDD vdd 0 5
VA a vl pulse(0 4.9 2n 1n 1n 2n 20n)
.options gmin=1e-12
.tran 10p 8n 0 0.1n
}
# the time a transient of $stall came to, in ns
proc reached {prog solver} {
  global scr stall MODELS
  put $scr/stall.cir "* 16 V transistors\n.lib \"$MODELS/sky130.lib.spice\" tt\n$stall.options $solver\n.control\nset numdgt=8\nrun\nlet n = length(time) - 1\nprint time\[n\]\n.endc\n.end\n"
  set cmd [list $prog -b stall.cir]
  if {[auto_execok timeout] ne {}} { set cmd [concat {timeout 200} $cmd] }
  set was [pwd] ; cd $scr
  catch {exec {*}$cmd < /dev/null 2>@1} out
  cd $was
  set t {}
  regexp -line {^time\[n\] = (\S+)} $out -> t
  if {![string is double -strict $t]} { return "no time" }
  return [format %.3f [expr {$t * 1e9}]]
}
foreach {real prog} $sims {
  # an ngspice without KLU takes the word and solves with its own solver
  foreach solver {sparse klu} {
    set far {}
    foreach {cell w l want} $cases got [middles $prog [expr {$solver eq {klu} ? {klu} : {}}]] {
      if {![string is double -strict $got] || abs($got - $want) > 1e-3} { lappend far [list $cell $w $l $got] }
    }
    check "WD2 $real, $solver: the middle of four dividers, within 1 mV" $far {}
    check "WD3 $real, $solver: a transient with two 16 V transistors reaches its end, ns" [reached $prog $solver] 8.000
  }
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks, $nskip skipped)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
