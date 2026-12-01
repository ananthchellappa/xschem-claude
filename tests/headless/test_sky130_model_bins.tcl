# tests/headless/test_sky130_model_bins.tcl -- how the simulator treats a MOSFET size at the
# edges of the sky130 model bins (issue 1788). The geometry limits
# (sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_limits.txt) measure the two ends of a
# width differently -- every finger at least the minimum, the WHOLE width at most the top
# bin -- and this is the behaviour that rule rests on:
#
#   MB1  sizes on the outer edges of the bins simulate: the widest and longest, the
#        narrowest and shortest
#   MB2  a whole width above the top bin stops the run although each of its fingers is
#        legal: ngspice picks the bin on the whole width
#   MB3  fingers below the minimum inside a legal whole width run without a word, far off
#        the current the same width in one finger gives: the model is evaluated outside
#        its data, and nothing but the limits says so
#
# These rows hold the simulator's behaviour, not a change of this tree: they pass in a tree
# without the limits too, and go red the day ngspice or the library bins another way.
# The decks include the bundled model library and run the `ngspice` on PATH; without one
# every row is a skip. Run: tests/headless/run_suites.sh --nogui test_sky130_model_bins

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
  flush stdout
}
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
set repo [file normalize [file join $here .. ..]]
set scr [test_scratch sky130_bins]
set LIBFILE [file join $repo sky130A models libs.tech combined sky130.lib.spice]

# one deck: the devices <devs> ({name W L nf} each) between 1 V sources; answers
# {exit status, {name current ...}, the simulator's output}
proc run_deck {tag devs} {
  global scr LIBFILE
  set d "* $tag\n.lib $LIBFILE tt\nVg g 0 1\n"
  set prints {}
  foreach dev $devs {
    lassign $dev n w l nf
    append d "V$n d$n 0 1\n"
    append d "X$n d$n g 0 0 sky130_fd_pr__nfet_01v8 L=$l W=$w nf=$nf ad=0 as=0 pd=0 ps=0 nrd=0 nrs=0 sa=0 sb=0 sd=0 mult=1 m=1\n"
    lappend prints "print -i(V$n)"
  }
  append d ".control\nop\n[join $prints \n]\n.endc\n.end\n"
  set f [file join $scr $tag.sp]
  set fd [open $f w] ; puts -nonewline $fd $d ; close $fd
  set rc [catch {exec timeout 150 ngspice -b $f 2>@1} out]
  set cur {}
  foreach dev $devs {
    set n [string tolower [lindex $dev 0]]
    if {[regexp -nocase -line "^-i\\(v$n\\) = (\\S+)" $out -> v]} { lappend cur [lindex $dev 0] $v }
  }
  return [list $rc $cur $out]
}

if {[auto_execok ngspice] eq {}} {
  puts "skip: MB1, MB2, MB3 -- no ngspice on PATH: the decks are not run"
} else {
  lassign [run_deck edges {{A 1010 20.2 1} {B 0.42 0.15 1} {C 1.2 0.15 4} {D 1.2 0.15 1}}] rc cur out
  set a [expr {[dict exists $cur A] ? [dict get $cur A] : 0}]
  set b [expr {[dict exists $cur B] ? [dict get $cur B] : 0}]
  set c [expr {[dict exists $cur C] ? [dict get $cur C] : 0}]
  set d [expr {[dict exists $cur D] ? [dict get $cur D] : 0}]
  check {MB1 the bins' outer edges simulate: W=1010 L=20.2 and W=0.42 L=0.15 both carry a current} \
    [list [regexp {valid modelname} $out] [expr {$a > 1e-7}] [expr {$b > 1e-7}]] {0 1 1}
  check {MB3 W=1.2 in four fingers (0.3 each, below the minimum) runs, at less than a tenth of the current of W=1.2 in one finger} \
    [list [expr {$c > 0}] [expr {$d > 1e-6}] [expr {$c < 0.1 * $d}]] {1 1 1}
  lassign [run_deck above {{E 2000 0.15 4}}] rc cur out
  check {MB2 W=2000 in four fingers (500 each, legal) stops the run: no bin holds the whole width} \
    [list [expr {$rc != 0}] [regexp {could not find a valid modelname} $out] $cur] {1 1 {}}
}

puts "npass=$npass fail=$fail"
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: FAIL ($fail of [expr {$npass + $fail}])" }
puts [expr {$fail == 0 ? "RESULT: ALL PASS" : "RESULT: $fail FAILED"}]
flush stdout
exit [expr {$fail != 0}]
