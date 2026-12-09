# test_simulate_stop_line_2054.tcl -- issue 2054: a run of the Simulate button that `Stop it
# and close` ended gets one line in the Command window that names the door.
#
# The user's answer of 8 December 2026: "A run of the Simulate button that is stopped there
# gets one line in the Command window that names the door. In the words of the Simulation
# Log's line, with the sheet's name; the action log gets it with the Command window."
#
#   W   both arms: THE WORDS. The line is the Simulation Log's line (issue 2014) without its
#       marks, behind the name the box gives the run; one for each door. It is said for a
#       run this box stopped that has ended, not for one that ended well by itself, not for
#       one that has not ended.
#   L   on a display, a stand-in simulator behind the Simulate button: the close button of
#       the last window and File > Quit Xschem, `Stop it and close`: one line, with the
#       sheet's name and the door, in the Command window before the next question; it is
#       there after Cancel at `Ask Save` and after Cancel at `Save State?`. `Let it finish`
#       and the button's own stop say nothing. With the action log on the line is in its
#       file.
#
# What the Command window was told is recorded by a stand-in for ciw_echo that hands the line
# on (quit_road_lib.tcl). `exit` is a stand-in that counts.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch simulate_stop_line_2054]
source [file join [file dirname [info script]] quit_road_lib.tcl]

set LCLOSE {Simulation of “tb” (started with the Simulate button) stopped: this run was ended with Stop it and close, at the close button.}
set LQUIT  {Simulation of “tb” (started with the Simulate button) stopped: this run was ended with Stop it and close, at File > Quit Xschem.}
proc told {line} { set n 0 ; foreach l $::CIW { if {$l eq $line} { incr n } } ; return $n }
proc rtext {p} { set f [open $p r] ; fconfigure $f -encoding utf-8 ; set t [read $f] ; close $f ; return $t }
proc count_in {needle hay} { set n 0 ; set i 0 ; while {[set i [string first $needle $hay $i]] >= 0} { incr n ; incr i } ; return $n }
proc told_stop {} { set n 0 ; foreach l $::CIW { if {[string first {Stop it and close} $l] >= 0} { incr n } } ; return $n }

if {[catch {

group W {
  check "W1 the line for each door: the words of the Simulation Log's last line, behind the name the box gives the run" \
    [list [ase::ui::lbl_button_run_stopped tb close] [ase::ui::lbl_button_run_stopped tb quit] \
       [expr {[string first [string trim [string map {=== {}} [ase::ui::lbl_run_stopped_log close]]] $LCLOSE] > 0}]] \
    [list $LCLOSE $LQUIT 1]
  check "W2 a run whose tab was closed while it ran has no sheet to name" \
    [ase::ui::lbl_button_run_stopped {} close] \
    {A simulation started with the Simulate button stopped: this run was ended with Stop it and close, at the close button.}
  set ::CIW {}
  set ::execute(exitcode,990001) 0
  set ::execute(exitcode,990002) 1
  set ::execute(exitcode,990003) 1 ; set ::execute(pipe,990003) none
  set ::ase::ui::runquit(button) [list {990001 one close} {990002 two close} {990003 three close}]
  set n [ase::ui::runquit_say_stopped]
  unset ::execute(pipe,990003)
  foreach i {990001 990002 990003} { unset ::execute(exitcode,$i) }
  check "W3 of three runs the box stopped, the line is said for the one that has ended and was ended (not for the one that ended well by itself, not for the one that has not ended), once; the note is used up" \
    [list $n [told [ase::ui::lbl_button_run_stopped two close]] [told_stop] $::ase::ui::runquit(button)] [list 1 1 1 {}]
}

if {!$GUI} {
  puts "skip: L1 L2 L3 L4 L5 the box `A simulation is running` and the Simulate button's run (no display)"
} else {

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }

group L {
  fresh ; r_setup
  del V1 ; update
  set ::pid [t_run_start]
  set r [press {} $CLOSE] ; t_until {t_box}
  set ::CIW {} ; set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS {cancel} ; set ::t_at {}
  set ::DURING(1) {set ::t_at [told $::LCLOSE]}
  catch {.aserunquit.btns.close invoke}
  t_until {expr {[llength $::ASKED] > 0}}
  update ; set ::ANSWERS {}
  check "L1 a run of the Simulate button under way and the sheet edited, the close button of the last window, `Stop it and close`: the simulator is ended, and ONE line in the Command window names the sheet and the door; it was there when the next question (`Ask Save`) came up, and it is there after Cancel at that question, with xschem open and the edit kept" \
    [list [t_alive $::pid] [told $LCLOSE] [told_stop] $::t_at [kinds] [has V1] [xschem get modified] $::EXITS [llength [simulate_runs_under_way]]] \
    [list 0 1 1 1 {save:tb.sch} 0 1 0 0]

  set log {} ; catch {set log [xschem get actionlog_filename]}
  if {$log eq {}} {
    puts "skip: L2 the line in the action log's file (this run keeps no action log; run with tests/headless/run_suites.sh --logdir)"
  } else {
    set t0 [clock milliseconds] ; set inlog 0
    while {!$inlog && [clock milliseconds] - $t0 < 5000} {
      set inlog [count_in $LCLOSE [rtext $log]]
      if {!$inlog} { update ; after 100 }
    }
    check "L2 with the action log on, the same line is in its file, once" $inlog 1
  }

  fresh ; del V1 ; update
  set ::pid [t_run_start]
  set r [press {} {quit_xschem}] ; t_until {t_box}
  set ::CIW {} ; set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS {cancel}
  catch {.aserunquit.btns.close invoke}
  t_until {expr {[llength $::ASKED] > 0}}
  update ; set ::ANSWERS {}
  check "L3 the same at File > Quit Xschem: the line names that door" \
    [list [t_alive $::pid] [told $LQUIT] [told_stop] [kinds] $::EXITS] [list 0 1 1 {save:tb.sch} 0]

  fresh
  set ::pid [t_run_start]
  set r [press {} $CLOSE] ; t_until {t_box}
  set ::CIW {}
  catch {.aserunquit.btns.finish invoke} ; update
  set a [told_stop]
  t_run_end $::pid
  update
  check "L4 `Let it finish`, and then the run stopped by the Simulate button's own second press: no such line, the box did not stop that run" \
    [list $a [told_stop] [t_alive $::pid] [llength [simulate_runs_under_way]]] {0 0 0 0}

  # an unsaved ASE-L session and no edit on the sheet: the next question is `Save State?`
  s_setup
  set ::pid [t_run_start]
  set r [press {} $CLOSE] ; t_until {t_box}
  set ::CIW {} ; set ::EXITS 0
  set ::t_seen {} ; set ::t_words {} ; set ::t_done 0 ; set ::STATEANS {cancel}
  set ::t_atbox {set ::t_at [told_stop]} ; set ::t_at {}
  catch {unset ::t_sight}
  incr ::t_gen ; after 80 [list t_form_poll $::t_gen [clock milliseconds]]
  catch {.aserunquit.btns.close invoke}
  t_until {expr {[llength $::t_words] > 0}}
  update ; set ::t_done 1 ; incr ::t_gen ; set ::STATEANS {}
  set line {Simulation of “bench” (started with the Simulate button) stopped: this run was ended with Stop it and close, at the close button.}
  check "L5 an ASE-L session with unsaved changes, a run of the Simulate button, the close button, `Stop it and close`, then Cancel at `Save State?`: xschem stays open with the run stopped, and the Command window holds the one line that says what stopped it (it was there when `Save State?` came up)" \
    [list [t_alive $::pid] [told $line] [told_stop] $::t_at [llength $::t_words] $::EXITS [winfo exists $::t_top] [llength [simulate_runs_under_way]]] \
    [list 0 1 1 1 1 0 1 0]
  s_close_all
  r_restore
  fresh
}

if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
