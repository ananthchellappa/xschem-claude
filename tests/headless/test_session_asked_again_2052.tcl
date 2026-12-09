# test_session_asked_again_2052.tcl -- issue 2052: an ASE-L session that changed after its
# `No` at `Save State?` is asked about a second time by the same Quit.
#
# The user's answer of 8 December 2026: "Ask again about a session that changed after its
# `No`. As for a sheet: what the session is at its `No` is noted, and one that changed since
# is asked about a second time with `Save State?`."
#
#   N   both arms: WHAT TELLS THAT A SESSION CHANGED. With no note a No does not stand; a
#       note stands while the session's state is what it was, not after a change, and again
#       after the change is taken back.
#   S   on a display, the real boxes: two sessions with unsaved changes. Quit: No for the
#       first, Yes for the second; under the second's form `Save State` (it holds no grab)
#       the FIRST session is changed, then OK in the form. The first session is asked about a
#       second time and its box says that it changed; Cancel there keeps all, No drops, Yes
#       saves. With nothing changed, or a change taken back, it is asked about once. The same
#       at the close button of the last window. Outside a Quit the box reads as ever.
#
# The sessions' boxes are the real ones, answered by a poll (quit_road_lib.tcl). `exit` is a
# stand-in that counts.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch session_asked_again_2052]
source [file join [file dirname [info script]] quit_road_lib.tcl]

set AGAIN {has changed since you answered No for it\.  Save changes before closing\?$}
set PLAIN {has unsaved changes\.  Save changes before closing\?$}
proc temp_of {key} { ase::state_get [ase::session_state $key] temperature {} }

if {[catch {

group N {
  one_window ; xschem set_modify 0 ; xschem clear force
  wfile $::GB $::GSCH
  xschem load $::GB
  library_new_view glib bench ngspice_state90 ngspice_state90
  set key [ase::session_key glib bench ngspice_state90]
  ase::session_open $key [file normalize [xschem cellview_path glib/bench ngspice_state90]]
  set st0 [ase::session_state $key]
  s_temp $key 41
  set a [ase::ui::askclose_no_stands $key]
  dict set ::ase::ui::askclose_no $key [ase::ui::askclose_mark $key]
  set b [ase::ui::askclose_no_stands $key]
  s_temp $key 55
  set c [ase::ui::askclose_no_stands $key]
  s_temp $key 41
  set d [ase::ui::askclose_no_stands $key]
  check "N1 what tells that a session changed after its No: with nothing noted a No does not stand; once the session's state is noted the No stands; after a change of the session it does not; with the change taken back it stands again" \
    [list $a $b $c $d [ase::session_dirty $key]] {0 1 0 1 1}
  ase::session_update $key $st0
  dict unset ::ase::ui::askclose_no $key
  xschem set_modify 0 ; xschem clear force
}

if {!$GUI} {
  puts "skip: S1 S2 S3 S4 S5 S6 S7 the box `Save State?` and the form `Save State` (no display)"
} else {

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }

group S {
  s_setup 2
  lassign $::t_keys kA kB
  lassign $::t_tops topA topB
  set ::kA $kA
  s_quit {} {no yes cancel} {s_temp $::kA 55}
  puts "note: the second question about the first session reads: [lindex $::t_words 2]"
  check "S1 two sessions with unsaved changes, File > Quit Xschem: No for the first, Yes for the second; under the second's form `Save State` the first session is changed (its temperature), then OK in the form: the second is saved and the FIRST is asked about a SECOND time, its box saying that it changed since its No; Cancel there: xschem is not ended, both session windows are there, the first holds its change and reads unsaved" \
    [list [llength $::t_words] [regexp $PLAIN [lindex $::t_words 0]] [regexp $AGAIN [lindex $::t_words 2]] \
       [expr {[string first [lindex [split $kA /] 2] [lindex $::t_words 2]] >= 0}] \
       $::EXITS [winfo exists $topA] [winfo exists $topB] [temp_of $kA] [ase::session_dirty $kA] [ase::session_dirty $kB]] \
    [list 3 1 1 1 0 1 1 55 1 0]
  check "S2 after that Quit the session's own box reads as ever: nothing says it changed" \
    [list [expr {[info exists ::ase::ui::askclose_again] ? $::ase::ui::askclose_again : {none}}] [regexp $PLAIN [string map [list \n { }] [ase::ui::askclose_words $kA]]]] [list {} 1]

  s_setup 2
  lassign $::t_keys kA kB ; set ::kA $kA
  s_quit {} {no yes no} {s_temp $::kA 55}
  check "S3 the same, No at the second question: three questions in all, xschem ends" \
    [list [llength $::t_words] [regexp $AGAIN [lindex $::t_words 2]] $::EXITS] [list 3 1 1]

  s_setup 2
  lassign $::t_keys kA kB ; set ::kA $kA
  s_quit {} {no yes yes} {s_temp $::kA 55}
  check "S4 the same, Yes at the second question and OK in the first session's own form: its state is saved with the change, xschem ends" \
    [list [llength $::t_words] [regexp $AGAIN [lindex $::t_words 2]] [temp_of $kA] [ase::session_dirty $kA] $::EXITS] [list 3 1 55 0 1]

  s_setup 2
  lassign $::t_keys kA kB
  s_quit {} {no yes cancel} {}
  check "S5 nothing changed under the form: the first session is asked about ONCE, its No stands, xschem ends" \
    [list [llength $::t_words] $::EXITS] [list 2 1]

  s_setup 2
  lassign $::t_keys kA kB ; set ::kA $kA ; set ::stA [ase::session_state $kA]
  s_quit {} {no yes cancel} {s_temp $::kA 55 ; ase::session_update $::kA $::stA}
  check "S6 a change under the form that is taken back again: the session is what its No was given for, and it is asked about once" \
    [list [llength $::t_words] $::EXITS] [list 2 1]

  s_setup 2
  lassign $::t_keys kA kB ; set ::kA $kA
  s_quit {} {no yes cancel} {s_temp $::kA 55} $CLOSE
  check "S7 the same as S1 at the close button of the last window (it takes Quit's road): the first session is asked about a second time, its box saying that it changed; Cancel keeps all" \
    [list [llength $::t_words] [regexp $AGAIN [lindex $::t_words 2]] $::EXITS [temp_of $kA] [ase::session_dirty $kA]] [list 3 1 0 55 1]
  s_close_all
  one_window
}

if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
