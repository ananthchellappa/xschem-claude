# tests/headless/test_sky130_generic_res_text_2444.tcl -- the resistance the sky130 generic
# (metal, local interconnect, diffusion, 48 ohm poly) and p-well resistors print beside
# themselves is the one of the combined model library (issue 2444). The twelve precision
# poly resistors are test_sky130_poly_res_text_2419's.
#
# The figure stands for: sky130A/models/libs.tech/combined, corner tt, 27 C, 1 mV across one
# segment, the body at its lower end, times ns, over mult.
#
#   GR1  the ten symbols are there
#   GR2  the printed value against values simulated when the constants were derived, three
#        sizes a symbol, a smallest one among them: within 0.1 % (needs no simulator)
#   GR3  a parameter's name, `10u`, zero and a negative number as W or L print `R=?`
#   GR4  the form's R row gives the figure of the sheet; ns=3 mult=2 prints 1.5 times one
#        segment
#   GR5  the printed value against a simulation made now, of the line the netlist writes:
#        as placed, at three widths and three lengths, typed as a quotient or a sum (in
#        braces on the plain resistor lines), and with ns=3 mult=2: within 0.1 % (needs ngspice)
#        The p-diffusion and the p-well resistor are read by the current of the resistor
#        inside their subcircuit, one segment at a time: the well diodes beside it have a
#        series resistance so small that the current at the pins loses its digits
#        (issue 2444, Two simulators). An ngspice that gives no such current is a red row.
# The 0.1 % is twice what the text's four figures can round away.
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_sky130_generic_res_text_2444
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}

set fail 0 ; set npass 0 ; set nskip 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}
proc skip {names why} { global nskip ; incr nskip ; puts "skip: $names -- $why" }
proc put {f text} { set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { if {[catch {set fd [open $f] ; set t [read $fd] ; close $fd}]} { return {} } ; return $t }

set repo [file normalize [file join $here .. ..]]
if {[catch {uplevel #0 [list source [file join $repo sky130A/sky130_procs.tcl]]} e]} {
  puts "note: sourcing sky130_procs.tcl: $e"
}
set scr [test_scratch generic_res_text_2444]
set LIB [file join $repo sky130A xschem_libs sky130_fd_pr]
proc symf {cell} { return [file join $::LIB $cell symbol $cell.sym] }

set cells {} ; set gone {}
foreach c {generic_l1 generic_m1 generic_m2 generic_m3 generic_m4 generic_m5 generic_nd generic_pd generic_po iso_pw} {
  lappend cells res_$c
  if {![file isfile [symf res_$c]]} { lappend gone res_$c }
}
check {GR1 the ten symbols are in the library} $gone {}

# the R= text of a symbol, as the sheet evaluates it
proc r_raw {cell} {
  if {![regexp -line {^T \{(tcleval\(R=.*)\} [-0-9.]+ [-0-9.]+ [0-9] } [get [symf $cell]] -> t]} { return {} }
  return [string map [list "\\\{" "\{" "\\\}" "\}"] $t]
}
proc shown {inst cell} { return [xschem translate $inst [r_raw $cell]] }
# `R=26.99k` as a number of ohms; {} for a text that is no figure
proc ohms {t} {
  if {![regexp {^R=([-0-9.]+)([TGMkmu]?)$} $t -> n u]} { return {} }
  return [expr {$n * [dict get {T 1e12 G 1e9 M 1e6 k 1e3 {} 1.0 m 1e-3 u 1e-6} $u]}]
}
proc off {got want} { expr {$got eq {} ? 1e9 : abs($got / double($want) - 1.0)} }
proc props {name cell w l {rest {mult=1 ns=1}}} {
  return "name=$name [expr {$w eq {} ? {} : "W=$w "}]L=$l model=$cell spiceprefix=X $rest"
}

proc text_of {cell w l {rest {mult=1 ns=1}}} {
  xschem clear force schematic
  xschem instance [symf $cell] 0 0 0 0 [props R1 $cell $w $l $rest]
  return [shown R1 $cell]
}

# ---- GR2: {cell W L ohm}: ngspice 55 (the stock 45.2 gives the same figures), tt, 27 C, 1 mV
set far {} ; set n 0 ; set seen {}
foreach {cell w l r} {
  res_generic_l1 0.17 0.17 11.1818  res_generic_l1 1 5 60.472  res_generic_l1 5 20 49.0333
  res_generic_m1 0.14 0.14 0.171881  res_generic_m1 1 5 0.645161  res_generic_m1 5 20 0.499899
  res_generic_m2 0.14 0.14 0.171881  res_generic_m2 1 5 0.645161  res_generic_m2 5 20 0.499899
  res_generic_m3 0.3 0.3 0.0501818  res_generic_m3 1 5 0.235897  res_generic_m3 5 20 0.184925
  res_generic_m4 0.3 0.3 0.0501818  res_generic_m4 1 5 0.235897  res_generic_m4 5 20 0.184925
  res_generic_m5 1.6 1.6 0.0291391  res_generic_m5 1 5 0.151099  res_generic_m5 5 20 0.112016
  res_generic_nd 0.42 2.1 576.659  res_generic_nd 1 5 589.971  res_generic_nd 5 20 478.374
  res_generic_pd 0.42 2.1 975.708  res_generic_pd 1 5 981.076  res_generic_pd 5 20 787.37
  res_generic_po 0.33 1.65 290.255  res_generic_po 1 5 255.297  res_generic_po 5 20 194.984
  res_iso_pw 2.65 26.5 38498.7  res_iso_pw 2.65 100 143223  res_iso_pw 2.65 265 378318
} {
  incr n ; dict set seen $cell 1
  set t [text_of $cell $w $l]
  if {[off [ohms $t] $r] > 1e-3} { lappend far [list $cell $w $l $t $r] }
}
check "GR2 the printed value at $n sizes, every symbol among them, is within 0.1 % of the value simulated there" \
  [list [lsort [dict keys $seen]] $far] [list $cells {}]

# ---- GR3
set odd {} ; set n 0
foreach cell $cells {
  foreach {w l} {wr 10  3 lr  10u 10  3 10u  0 10  3 0  -1 10  3 -5  -3 -5  0 0} {
    incr n
    if {[set t [text_of $cell $w $l]] ne {R=?}} { lappend odd [list $cell $w $l $t] }
  }
  if {[ohms [set t [text_of $cell 3 10]]] eq {}} { lappend odd [list $cell 3 10 $t] }
}
check "GR3 $n sizes that are no positive numbers print R=?, and each symbol prints a figure at W=3 L=10" \
  [list [llength $odd] [lrange $odd 0 4]] {0 {}}

# ---- GR4
set odd {}
foreach cell $cells {
  set t [text_of $cell 2.65 40 {mult=2 ns=3}]
  set ::symbol [symf $cell]
  set f [sky130_res::total_r [dict create W 2.65 L 40 mult 2 ns 3]]
  set one [ohms [text_of $cell 2.65 40]]
  if {"R=$f" ne $t || $one eq {} || [off [ohms $t] [expr {1.5 * $one}]] > 1e-3} { lappend odd [list $cell $f $t $one] }
}
check {GR4 the property form's R row and the sheet's text give one figure, 1.5 times one segment at ns=3 mult=2} $odd {}

# ---- GR6: a sum or a quotient typed for the count, on every resistor symbol of the library
set odd {} ; set n 0
foreach f [lsort [glob $repo/sky130A/xschem_libs/sky130_fd_pr/res_*/symbol/res_*.sym]] {
  set cell [file rootname [file tail $f]] ; incr n
  foreach {typed plain} {{mult=4/2 ns=1} {mult=2 ns=1}  {mult=1+1 ns=1} {mult=2 ns=1}  {mult=1 ns=1+1} {mult=1 ns=2}} {
    set a [text_of $cell 3 10 $typed] ; set b [text_of $cell 3 10 $plain]
    if {$a ne $b || [ohms $a] eq {}} { lappend odd [list $cell $typed $a $b] }
  }
}
check "GR6 a sum or a quotient typed for mult or ns prints what its plain number prints, on all $n resistor symbols" \
  [list [expr {$n >= [llength $cells] + 12}] $odd] {1 {}}

# ---- GR5: one sheet with all of them, netlisted; the netlist's own lines are simulated
xschem clear force schematic
set lab [file join $repo xschem_libs_newsym devices lab_pin symbol lab_pin.sym]
set devs {} ; set k 0
proc place {cell w l rest} {
  global devs k lab
  incr k ; set x [expr {200 * $k}]
  if {$l eq {}} { xschem instance [symf $cell] $x 0 0 0 "name=R$k" } \
  else { xschem instance [symf $cell] $x 0 0 0 [props R$k $cell $w $l $rest] }
  xschem instance $lab $x -30 0 0 "name=la$k lab=n$k"
  xschem instance $lab $x 30 0 0 "name=lb$k lab=0"
  if {[regexp {_(nd|pd|pw)$} $cell]} { xschem instance $lab [expr {$x - 20}] 0 0 0 "name=lc$k lab=0" }
  lappend devs $k $cell
}
# read inside the subcircuit: these two
proc inside {cell} { return [regexp {_(pd|pw)$} $cell] }
foreach cell $cells {
  place $cell {} {} {}                       ;# as it is placed from the library
  # the smallest width the limits table allows
  set w0 [dict get {res_generic_l1 0.17 res_generic_m1 0.14 res_generic_m2 0.14 res_generic_m3 0.3
    res_generic_m4 0.3 res_generic_m5 1.6 res_generic_nd 0.42 res_generic_pd 0.42 res_generic_po 0.33
    res_iso_pw 2.65} $cell]
  foreach w [list $w0 [expr {2 * $w0}] 10] {
    foreach l {2.1 26.5 100} { place $cell $w $l {mult=1 ns=1} }
  }
  if {![inside $cell]} { place $cell 2 5 {mult=2 ns=3} }
  # a metal or local interconnect resistor is a plain line, and ngspice takes a quotient there
  # in braces only
  if {[regexp {_[lm][1-5]$} $cell]} { set list {2 \{5/2\}  2 \{5+5\}  \{5/2\} 10  \{1+1\} 10} } \
  else { set list {2 5/2  2 5+5  5/2 10  1+1 10} }
  foreach {w l} $list { place $cell $w $l {mult=1 ns=1} }
}
set print [dict create]
foreach {i cell} $devs { dict set print $i [shown R$i $cell] }
set ::netlist_dir $scr
xschem set netlist_type spice
xschem set netlist_name generic.spice
xschem netlist -noalert
set net [get $scr/generic.spice]
regsub -nocase {\n\.end\s*$} $net "\n" net
set lines [regexp -all -line {^X?R\S+ .* sky130_fd_pr__res_(generic|iso)_} $net]

set sims {}
foreach s [list [lindex [auto_execok ngspice] 0] /usr/bin/ngspice] {
  if {$s eq {} || ![file executable $s]} continue
  set real [file normalize $s]
  catch { set real [exec readlink -f $s] }
  if {![dict exists $sims $real]} { dict set sims $real $s }
}
if {![llength $sims]} { skip GR5 "no ngspice on PATH" }
put $scr/.spiceinit "set num_threads=2\n"
# the resistance of each device: a dict device number -> ohm
proc run_at {prog temp} {
  global scr net repo devs
  set t "* the printed resistance of the sky130 generic and p-well resistors\n.lib \"$repo/sky130A/models/libs.tech/combined/sky130.lib.spice\" tt\n.temp $temp\n$net\n"
  foreach {i cell} $devs { append t "Vq$i n$i 0 1m\n" }
  append t ".control\nset numdgt=10\nop\n"
  foreach {i cell} $devs {
    append t "echo dev $i\n"
    switch -glob $cell {
      *_pd    { append t "print @r.xr$i.r0\[i\]\n" }
      *_pw    { append t "print @b.xr$i.brsky130_fd_pr__res_iso_pw\[i\]\n" }
      default { append t "print i(vq$i)\n" }
    }
  }
  append t ".endc\n.end\n"
  put $scr/generic.cir $t
  set cmd [list $prog -b generic.cir]
  if {[auto_execok timeout] ne {}} { set cmd [concat {timeout 150} $cmd] }
  set was [pwd] ; cd $scr
  catch {exec {*}$cmd < /dev/null 2>@1} out
  cd $was
  set r [dict create]
  foreach {- i v} [regexp -all -inline -line {^dev (\d+)\s*\n\S+ = (\S+)} $out] {
    if {[string is double -strict $v] && $v != 0} { dict set r $i [expr {abs(1e-3 / $v)}] }
  }
  return $r
}
foreach {real prog} $sims {
  set r [run_at $prog 27]
  set far {} ; set n 0
  foreach {i cell} $devs {
    if {![dict exists $r $i]} { lappend far [list $i $cell {not simulated}] ; continue }
    incr n
    if {[off [ohms [dict get $print $i]] [dict get $r $i]] > 1e-3} {
      lappend far [list $cell [dict get $print $i] [dict get $r $i]]
    }
  }
  check "GR5 $real: the printed value of $n resistors against their simulation, within 0.1 %" \
    [list $n [expr {$lines >= $n}] [llength $far] [lrange $far 0 3]] [list [expr {[llength $devs] / 2}] 1 0 {}]
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks, $nskip skipped)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
