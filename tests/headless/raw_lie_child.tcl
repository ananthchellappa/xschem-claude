# raw_lie_child.tcl -- the CHILD process of group L of test_raw_noise_read_2146.tcl
# (issue 2146). NOT a suite (not named test_*.tcl): it prints no banner.
#
# One results file whose header holds a count that lies is read asking `noise`
# in an xschem of its own, so that a read that kills the process or never
# returns costs that one file and is a named outcome of the parent's row (the
# parent starts it under `timeout`). Then a good file is read: nothing of the
# refused read may stay in the reader.
#
# Driven by the environment, as the other child helpers of this folder are:
#   RL_FILE  the file with the lying count
#   RL_GOOD  a whole file
#   RL_OUT   where the answers are written: lines READ, SAID, GOOD, ALIVE
proc pcall {args} {
  if {[catch {uplevel 1 $args} r]} { return "ERR:$r" }
  return $r
}
set ::said {}
proc ciw_echo {line {tag {}}} { lappend ::said $line ; return }
proc now {} {
  set names [split [string trim [pcall xschem raw list]] "\n"]
  set vals {}
  foreach n $names { lappend vals [string trim [pcall xschem raw values $n -1]] }
  set a "[pcall xschem raw sim_type] ds=[pcall xschem raw datasets] pts=[pcall xschem raw points]"
  append a " cm=[pcall xschem raw casemode -header] names=<$names> values=<[join $vals { | }]>"
  return $a
}
set o [open $::env(RL_OUT) w]
catch {xschem raw clear}
set r [pcall xschem raw read $::env(RL_FILE) noise]
puts $o "READ [expr {$r eq {1} ? [now] : "refused($r)"}]"
puts $o "SAID [llength $::said]"
flush $o
catch {xschem raw clear}
set r [pcall xschem raw read $::env(RL_GOOD) noise]
puts $o "GOOD [expr {$r eq {1} ? [now] : "refused($r)"}]"
puts $o ALIVE
close $o
exit 0
