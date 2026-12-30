# tests/headless/test_sky130_poly_res_text_2419.tcl -- the resistance the sky130 poly
# resistors print beside themselves is the one the simulator gives (issue 2419).
#
# The figure stands for: the combined model library (sky130A/models/libs.tech/combined),
# corner tt, 27 C, 1 uA through one segment, body at the lower end, times ns, over mult.
#
#   PR1  the twelve symbols of the two families are there (another one beside them is not
#        this suite's)
#   PR2  the printed value against values simulated when the constants were derived, each
#        symbol at two lengths, the custom-size ones at three sizes: within 0.1 %
#        (needs no simulator)
#   PR3  a custom-size resistor whose W or L is a parameter's name prints `R=?`, not its
#        formula; a sized one prints a figure
#   PR4  the form's R row gives the figure of the sheet
#   PR5  the printed value against a simulation made now, of the line the netlist writes:
#        each symbol as placed, at four lengths, with ns=3 and mult=2, and at sizes
#        typed as a quotient or a sum; the custom-size ones at the five widths of the
#        process and three between, and at such widths: within 0.1 %
#        (0.6 % for the xhigh family on a simulator that leaves the temperature coefficient
#        of a resistor with an expression out, as the stock ngspice 45 does)
#                                                       (needs ngspice)
#   PR6  each resistor symbol of the library (a glob: the generic and p-well ones too): a
#        quotient or a sum typed as L or W prints what the plain number prints
#   PR7  the twelve: a size that gives no positive resistance prints `R=?`, not a figure
# The 0.1 % is twice what the text's four figures can round away.
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_sky130_poly_res_text_2419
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
set scr [test_scratch poly_res_text_2419]
set LIB [file join $repo sky130A xschem_libs sky130_fd_pr]
proc symf {cell} { return [file join $::LIB $cell symbol $cell.sym] }

set cells {} ; set gone {}
foreach fam {res_high_po res_xhigh_po} {
  foreach w {{} _0p35 _0p69 _1p41 _2p85 _5p73} {
    lappend cells $fam$w
    if {![file isfile [symf $fam$w]]} { lappend gone $fam$w }
  }
}
set cells [lsort $cells]
check {PR1 five fixed widths and one custom-size symbol in each of the two families} $gone {}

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

# ---- PR2: {cell W L ohm}: ngspice 55, tt, 27 C, 1 uA
set far {} ; set n 0 ; set seen {}
foreach {cell w l r} {
  res_high_po_0p35 {} 2 2953.2  res_high_po_0p35 {} 20 20862.2
  res_high_po_0p69 {} 2 1467.65  res_high_po_0p69 {} 20 9945.21
  res_high_po_1p41 {} 2 738.506  res_high_po_1p41 {} 20 4884.03
  res_high_po_2p85 {} 2 371.027  res_high_po_2p85 {} 20 2421.24
  res_high_po_5p73 {} 2 186.042  res_high_po_5p73 {} 20 1205.6
  res_high_po 0.35 2 2953.2  res_high_po 2.85 20 2421.24  res_high_po 0.5 10 7377.31 
  res_xhigh_po_0p35 {} 2 14468.3  res_xhigh_po_0p35 {} 20 146580
  res_xhigh_po_0p69 {} 2 6276.2  res_xhigh_po_0p69 {} 20 62778.6
  res_xhigh_po_1p41 {} 2 2988.69  res_xhigh_po_1p41 {} 20 29445.5
  res_xhigh_po_2p85 {} 2 1471.87  res_xhigh_po_2p85 {} 20 14293.1
  res_xhigh_po_5p73 {} 2 733.816  res_xhigh_po_5p73 {} 20 7047.27
  res_xhigh_po 0.35 2 14468.3  res_xhigh_po 2.85 20 14293.1  res_xhigh_po 0.5 10 46081.1 
} {
  incr n ; dict set seen $cell 1
  xschem clear force schematic
  xschem instance [symf $cell] 0 0 0 0 [props R1 $cell $w $l]
  set t [shown R1 $cell]
  if {[off [ohms $t] $r] > 1e-3} { lappend far [list $cell $w $l $t $r] }
}
check "PR2 the printed value at $n sizes, every symbol among them, is within 0.1 % of the value simulated there" \
  [list [lsort [dict keys $seen]] $far] [list $cells {}]

# ---- PR3, PR4
set got {}
foreach cell {res_high_po res_xhigh_po} {
  foreach {w l} {wr 10 1.41 lr 1.41 10} {
    xschem clear force schematic
    xschem instance [symf $cell] 0 0 0 0 [props R1 $cell $w $l]
    set t [shown R1 $cell]
    lappend got [expr {[ohms $t] ne {} ? {a figure} : $t}]
  }
}
check {PR3 a custom-size resistor with a parameter's name as W, as L, and one with two numbers} \
  $got {R=? R=? {a figure} R=? R=? {a figure}}
set odd {}
foreach cell $cells {
  set w [expr {[regexp {po$} $cell] ? 0.69 : {}}]
  xschem clear force schematic
  xschem instance [symf $cell] 0 0 0 0 [props R1 $cell $w 12.5 {mult=2 ns=3}]
  set ::symbol [symf $cell]
  set f [sky130_res::total_r [dict create W 0.69 L 12.5 mult 2 ns 3]]
  if {"R=$f" ne [shown R1 $cell] || [ohms R=$f] eq {}} { lappend odd [list $cell $f [shown R1 $cell]] }
}
check {PR4 the property form's R row and the sheet's text give one figure, for each symbol} $odd {}

# ---- PR6: a size typed as a quotient or a sum
set all [lsort [lmap f [glob -nocomplain [file join $LIB res_* symbol res_*.sym]] {file rootname [file tail $f]}]]
proc text_of {cell w l} {
  xschem clear force schematic
  xschem instance [symf $cell] 0 0 0 0 [props R1 $cell $w $l]
  return [shown R1 $cell]
}
set odd {} ; set n 0
foreach cell $all {
  set has_w [regexp -line {^W=} [get [symf $cell]]]
  set w0 [expr {$has_w ? 2 : {}}]
  set list [list $w0 5/2 $w0 2.5  $w0 1/2 $w0 0.5  $w0 5+5 $w0 10  $w0 1.5+1 $w0 2.5]
  if {$has_w} { lappend list 5/2 10 2.5 10  1/2 10 0.5 10  1+1 10 2 10  0.2+0.3 10 0.5 10  5+5 10 10 10 }
  foreach {w l wn ln} $list {
    incr n
    set t [text_of $cell $w $l]
    if {[ohms $t] eq {} || $t ne [text_of $cell $wn $ln]} { lappend odd [list $cell $w $l $t] }
  }
}
# four sizes a symbol, five more for one with a W of its own; a new symbol is counted too
check "PR6 $n sizes typed as a quotient or a sum, on [llength $all] resistor symbols: each prints what its plain number prints" \
  [list [expr {$n >= 4 * [llength $all] && [llength $all] >= [llength $cells] + 10}] [llength $odd] [lrange $odd 0 4]] {1 0 {}}

# ---- PR7
set odd {}
foreach {cell w l} {res_high_po 0 10  res_high_po -1 10  res_high_po 1 -5  res_xhigh_po 0 10  res_xhigh_po 1 -5
    res_high_po 1 10u  res_xhigh_po_0p35 {} 0} { if {[set t [text_of $cell $w $l]] ne {R=?}} { lappend odd [list $cell $w $l $t] } }
foreach cell $cells {
  if {[regexp {po$} $cell]} continue
  if {[set t [text_of $cell {} -5]] ne {R=?}} { lappend odd [list $cell -5 $t] }
}
check {PR7 a zero or negative size that gives no positive resistance prints R=? on each of the twelve, and so does 10u on a custom-size one} $odd {}

# ---- PR5: one sheet with all of them, netlisted; the netlist's own lines are simulated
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
  xschem instance $lab [expr {$x - 20}] 0 0 0 "name=lc$k lab=0"
  lappend devs $k $cell
}
foreach cell $cells {
  if {[regexp {po$} $cell]} { set ws {0.35 0.42 0.5 0.69 1 1.41 2.85 5.73} } else { set ws {{}} }
  place $cell {} {} {}                       ;# as it is placed from the library
  foreach w $ws {
    foreach l {0.5 2 10 50} { place $cell $w $l {mult=1 ns=1} }
    place $cell $w 5 {mult=2 ns=3}
  }
  set w [expr {[regexp {po$} $cell] ? 2 : {}}]
  foreach l {5/2 1/2 5+5} { place $cell $w $l {mult=1 ns=1} }
  if {$w ne {}} { foreach w {5/2 1/2 0.2+0.3} { place $cell $w 10 {mult=1 ns=1} } }
}
set print [dict create]
foreach {i cell} $devs { dict set print $i [shown R$i $cell] }
set ::netlist_dir $scr
xschem set netlist_type spice
xschem set netlist_name poly.spice
xschem netlist -noalert
set net [get $scr/poly.spice]
regsub -nocase {\n\.end\s*$} $net "\n" net
set lines [regexp -all -line {^XR\S+ .* sky130_fd_pr__res_x?high_po} $net]

set sims {}
foreach s [list [lindex [auto_execok ngspice] 0] /usr/bin/ngspice] {
  if {$s eq {} || ![file executable $s]} continue
  set real [file normalize $s]
  catch { set real [exec readlink -f $s] }
  if {![dict exists $sims $real]} { dict set sims $real $s }
}
if {![llength $sims]} { skip PR5 "no ngspice on PATH" }
put $scr/.spiceinit "set num_threads=2\n"
# the resistance of each device at a temperature: a dict device number -> ohm
proc run_at {prog temp} {
  global scr net repo devs
  set t "* the printed resistance of the sky130 poly resistors\n.lib \"$repo/sky130A/models/libs.tech/combined/sky130.lib.spice\" tt\n.temp $temp\n$net\n"
  foreach {i cell} $devs { append t "Iq$i 0 n$i 1u\n" }
  append t ".control\nop\n"
  foreach {i cell} $devs { append t "print v(n$i)\n" }
  append t ".endc\n.end\n"
  put $scr/poly.cir $t
  set cmd [list $prog -b poly.cir]
  if {[auto_execok timeout] ne {}} { set cmd [concat {timeout 200} $cmd] }
  set was [pwd] ; cd $scr
  catch {exec {*}$cmd < /dev/null 2>@1} out
  cd $was
  set r [dict create]
  foreach {- i v} [regexp -all -inline -line {^v\(n(\d+)\) = (\S+)} $out] { dict set r $i [expr {$v / 1e-6}] }
  return $r
}
foreach {real prog} $sims {
  set r [run_at $prog 27]
  set r25 [run_at $prog 25]
  # does this simulator take the xhigh body's temperature coefficient? (0.4 % over 2 C)
  set tc 0
  foreach {i cell} $devs {
    if {$cell eq {res_xhigh_po_0p35} && [dict exists $r $i] && [dict exists $r25 $i]} {
      if {abs([dict get $r25 $i] / [dict get $r $i] - 1.0) > 3e-3} { set tc 1 } ; break
    }
  }
  set far {} ; set n 0
  foreach {i cell} $devs {
    if {![dict exists $r $i]} { lappend far [list $i $cell {not simulated}] ; continue }
    incr n
    set lim [expr {!$tc && [string match res_xhigh* $cell] ? 6e-3 : 1e-3}]
    if {[off [ohms [dict get $print $i]] [dict get $r $i]] > $lim} {
      lappend far [list $cell [dict get $print $i] [dict get $r $i]]
    }
  }
  check "PR5 $real: the printed value of $n resistors against their simulation, within 0.1 %[expr {$tc ? {} : { (xhigh 0.6 %: this simulator leaves out its temperature coefficient)}}]" \
    [list $n [expr {$lines >= $n}] [llength $far] [lrange $far 0 3]] [list [expr {[llength $devs] / 2}] 1 0 {}]
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks, $nskip skipped)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
