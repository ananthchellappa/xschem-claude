# test_stopped_form_line_sentence_2255.tcl -- issue 2255: the third sentence of a stopped
# property-form line is shorter.
#
# A line `xschem apply_properties ...` of a session log that says neither `-of` nor `-at` (a log
# written before issue 2228, a line written by hand) stops a replay in three cases (issue
# 2168), each with its own sentence. The third (the device under the line's number has a name
# that is neither the line's old name nor its new one, and no device of the old name is on the
# sheet) was the long one. It now says the same four things in fewer words: the number, the
# name it has here, the name the line has, and that the replay cannot tell (the
# `apply_properties` branch of the dispatcher, src/scheduler.c). The other two are as they were.
#
#   S1  the third sentence, word for word, with a device of a short name
#   S2  with names of eight letters it is at most 300 characters without the door's beginning
#   S3  a device that has no name under the number
#   S4  guards: the first and the second sentence are as they were, word for word
#   S5  the stopped line changed nothing; the door answers 0; the door's second line is its own
# The door is called by this suite's script and its two lines are read through a stand-in
# for the Command window's writer, so every row runs on every arm.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch stopped_form_line_sentence_2255]
catch {test_sim_registry_isolate}

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TB [file join $scratch tb.sch]
set TBTEXT "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/res} 300 0 0 0 {name=XAMPLIF9 value=1k}\nC {devices/res} 500 0 0 0 {value=1k}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set LINES [file join $scratch lines.log]
proc fresh {} {
  xschem set_modify 0
  xschem clear force
  wfile $::TB $::TBTEXT
  xschem load $::TB
  xschem unselect_all
}
proc id {nm} { return [xschem instance_id $nm] }
# give <lines> to the door; returns {its answer, what it said in the Command window}
proc door {lines} {
  wfile $::LINES [join $lines \n]
  set ::said {}
  set had [llength [info procs ::ciw_echo]]
  if {$had} { rename ::ciw_echo ::ciw_echo_2255 }
  proc ::ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
  set c [catch {replay_action_log_run $::LINES} r]
  rename ::ciw_echo {}
  if {$had} { rename ::ciw_echo_2255 ::ciw_echo }
  return [list $r $::said]
}
set HEAD "# replay STOPPED in {$LINES}: "
set TAIL ". The numbers are those of the session that wrote the log: replay it in an xschem started the same way"
set SECOND "# (lines before the failing one have already been applied; undo is per line)"

if {[catch {

fresh
set n1 [id R1]
# the line was written for a device named R7; the sheet has R1 under that number, no R7
set r [door [list [list xschem apply_properties current $n1 {name=R8 value=2k} {name=R7 value=1k} 1]]]
check "S2255-1 THE THIRD SENTENCE, word for word: the device under the line's number has a name that is neither the line's old name nor its new one, and no device of the old name is on the sheet: the sentence names the number, the name it has here, the name the line has, that the replay cannot tell whether it is the same device, that the line changed nothing and that the replay stopped; then the way out (it began `the instance of this line (R7, number ...): the device this sheet has under that number is named R1, and the replay cannot tell whether ...`)" \
  [lindex [lindex $r 1] 0] \
  "${HEAD}xschem apply_properties: instance $n1 is named R1 here and R7 in this line, and the replay cannot tell if it is the same device; the line changed nothing and the replay stopped here$TAIL"
check "S2255-5 the stopped line changed nothing (the device keeps its name and its value, the sheet is not modified), the door answers 0, and its second line is the door's own" \
  [list [lindex $r 0] [xschem getprop instance R1 value] [xschem get modified] [lindex [lindex $r 1] 1]] [list 0 1k 0 $SECOND]

fresh
set n9 [id XAMPLIF9]
set r [door [list [list xschem apply_properties current $n9 {name=XAMPLIF8 value=2k} {name=XAMPLIF7 value=1k} 1]]]
set t [string range [lindex [lindex $r 1] 0] [string length $HEAD] end]
check "S2255-2 with names of EIGHT letters on both sides the sentence, without the door's own beginning, has at most 300 characters (it had more with names of two letters) (it names both names; it is at most 300 characters long)" \
  [list [string match "xschem apply_properties: instance $n9 is named XAMPLIF9 here and XAMPLIF7 in this line, *" $t] [expr {[string length $t] > 0 && [string length $t] <= 300}]] {1 1}

fresh
# the third device of the sheet has no name: its number is read from the sheet
set n0 {}
for {set i 0} {$i < [xschem get instances]} {incr i} {
  if {[xschem getprop instance $i name] eq {}} { set n0 [xschem instance_id $i] }
}
set r [door [list [list xschem apply_properties current $n0 {name=R8 value=2k} {name=R7 value=1k} 1]]]
check "S2255-3 the device under the line's number has NO name: the sentence says so and names the line's name" \
  [lindex [lindex $r 1] 0] \
  "${HEAD}xschem apply_properties: instance $n0 has no name here and is named R7 in this line, and the replay cannot tell if it is the same device; the line changed nothing and the replay stopped here$TAIL"

# guards: the other two sentences
fresh
set r1 [door [list [list xschem apply_properties current 999999 {name=R1 value=2k} {name=R1 value=1k} 1]]]
fresh
set nb [id XAMPLIF9]
set na [id R1]
set r2 [door [list [list xschem apply_properties current $nb {name=XAMPLIF9 value=9k} {name=R1 value=1k} 1]]]
check "S2255-4 guards: the first sentence (the number is no instance of the sheet) and the second (the line's own device stands under another number) are as they were, word for word" \
  [list [lindex [lindex $r1 1] 0] [lindex [lindex $r2 1] 0]] \
  [list "${HEAD}xschem apply_properties: the instance of this line (R1, number 999999) is not on this sheet under that number; the line changed nothing$TAIL" \
        "${HEAD}xschem apply_properties: the instance of this line (R1, number $nb) stands under number $na in this sheet, and the device under number $nb is named XAMPLIF9; the line changed nothing and the replay stopped here$TAIL"]
fresh

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }
catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
