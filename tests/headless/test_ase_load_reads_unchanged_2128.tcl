# test_ase_load_reads_unchanged_2128.tcl -- issue 2128: an ASE-L session with no state name
# reads as unchanged right after Session > Load State; Quit asks `Save State?` only after a
# change made by hand (doc/claude/issues/2128-*.md; the card
# `quit-asks-save-state-for-a-state-that-was-only-loaded`, option `clean-after-load`).
#
# Run:  tests/headless/run_suites.sh [--nogui] test_ase_load_reads_unchanged_2128
#
#   J2128-M  both arms, the session itself:
#     M1  a session that Tools > Launch ASE-L opened, a state loaded into it: the content is
#         the file's and the session reads as unchanged
#     M2  a change after the load: changed; the change taken back: unchanged again
#     M3  a session with a state name of its own that loads another state's content reads as
#         changed, as before (its `*` is about its own file)
#     M4  a file that cannot be read: nothing is loaded, the session stays what it was
#     M5  a load that fails half way (the panes raise): the session is not marked unchanged
#     M6  the mark itself: an unknown session and a session with a file of its own answer 0
#   J2128-W  on a display, the windows and the real boxes:
#     W1  Launch ASE-L, Load State through the browser: the title has no `*` right after the
#         load (also a little later), and File > Quit Xschem asks no `Save State?`
#     W2  a change by hand after the load: the title ends in `*`, Quit asks once, in the
#         words of a session with no state name; Cancel keeps all
#     W3  the changed session loads another state through the browser: the box `Discard
#         unsaved edits of this session and load ...?` comes; OK loads, and the session
#         reads as unchanged
#     W4  the unchanged session loads another state: no box, the state is loaded
#     W5  Session > Close after a mere load closes with no question
#     W6  a second session window with a state name and a change of its own: Quit after the
#         load in the first asks about the second alone
#
# The boxes are the real ones, answered by a poll (quit_road_lib.tcl); `exit` is a stand-in
# that counts.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch load_reads_unchanged_2128]
source [file join [file dirname [info script]] quit_road_lib.tcl]

proc temp_of {key} { ase::state_get [ase::session_state $key] temperature {} }
# a state view of glib/bench on disk whose temperature is `t`: the view's name
proc state_on_disk {view t} {
  if {[xschem cellview_path glib/bench $view] eq {}} { library_new_view glib bench $view $view }
  set p [file normalize [xschem cellview_path glib/bench $view]]
  set st [ase::state_load $p]
  dict set st temperature $t
  dict set st design {lib glib cell bench view schematic}
  dict set st analyses {{type op enabled 1}}
  ase::state_save $p $st
  return $p
}
# the title of a session window, and whether the session reads as changed
proc title_of {key} { set top [ase::ui::window_for $key] ; update ; return [wm title $top] }
proc star {key} { return [string match {* \*} [title_of $key]] }

if {[catch {

group M {
  one_window ; xschem set_modify 0 ; xschem clear force
  wfile $::GB $::GSCH
  xschem load $::GB
  set PA [state_on_disk ngspice_state71 41]
  set PB [state_on_disk ngspice_state72 63]
  set K [ase::new_session glib bench schematic]
  set d0 [ase::session_dirty $K]
  set r [ase::ui::do_load_state_from $K $PA]
  check "J2128-M1 a session that Tools > Launch ASE-L opened (no state name, unchanged), a saved state loaded into it: the load answers 1, the session holds the file's content, and it reads as UNCHANGED (unchanged before; the load; the temperature of the file; changed after the load)" \
    [list $d0 $r [temp_of $K] [ase::session_dirty $K]] {0 1 41 0}
  set st1 [ase::session_state $K]
  s_temp $K 55
  set a [ase::session_dirty $K]
  ase::session_update $K $st1
  check "J2128-M2 a change made after the load (the temperature): the session reads as changed; the change taken back: unchanged again, against the state that was loaded" \
    [list $a [ase::session_dirty $K] [temp_of $K]] {1 0 41}
  # a session with a state name of its own (opened on its own state file)
  set KT [ase::session_key glib bench ngspice_state71]
  ase::session_open $KT $PA
  set t0 [ase::session_dirty $KT]
  set r3 [ase::ui::do_load_state_from $KT $PB]
  check "J2128-M3 a session WITH a state name of its own (opened on its own state file) that loads another state's content reads as changed, as before: its content is not what its own file holds (unchanged before; the load; the temperature of the other file; changed after)" \
    [list $t0 $r3 [temp_of $KT] [ase::session_dirty $KT]] {0 1 63 1}
  ase::session_close $KT
  # a file that cannot be read, into a session that was changed by hand
  s_temp $K 55
  set r4 [ase::ui::do_load_state_from $K [file join $scratch no-such.state]]
  check "J2128-M4 a state file that is not there, loaded into a session changed by hand: the load answers 0, the session holds its change and reads as changed" \
    [list $r4 [temp_of $K] [ase::session_dirty $K]] {0 55 1}
  # a load that fails half way: the panes raise after the state was taken
  rename ::ase::ui::populate ::ase::ui::populate_j2128
  proc ::ase::ui::populate {key} { error "the suite's stand-in for the panes raised" }
  set rc5 [catch {ase::ui::do_load_state_from $K $PB} e5]
  rename ::ase::ui::populate {} ; rename ::ase::ui::populate_j2128 ::ase::ui::populate
  check "J2128-M5 a load that fails half way (the state is taken, then the panes raise): the load raises and the session is NOT marked unchanged (raised; the temperature is the new file's; it reads as changed)" \
    [list $rc5 [temp_of $K] [ase::session_dirty $K]] {1 63 1}
  set KT [ase::session_key glib bench ngspice_state72]
  ase::session_open $KT $PB
  set m6 [list [catch {ase::session_loaded nolib/nocell/noview} r] $r [catch {ase::session_loaded $KT} r] $r [catch {ase::session_loaded $K} r] $r [ase::session_dirty $K]]
  check "J2128-M6 the mark (ase::session_loaded): 0 for a session that is not there and for a session with a state file of its own; 1 for the session with no state name, which then reads as unchanged" \
    $m6 {0 0 0 0 0 1 0}
  ase::session_close $KT ; ase::session_close $K
  xschem set_modify 0 ; xschem clear force
}

if {!$GUI} {
  puts "skip: J2128-W1 J2128-W2 J2128-W3 J2128-W4 J2128-W5 J2128-W6 the session window's title, the box `Save State?`, the Load State browser and its box (no display)"
} else {

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
set ::PLAINWORDS {which has no state name yet, has unsaved changes\.  Save changes before closing\?$}
# Session > Load State through its browser: the view picked and OK pressed. What came up:
# the words of the box that asks about unsaved edits, or {} when none came; with `answer`
# ok the box's OK is pressed.
proc browse_load {key view {answer ok}} {
  set top [ase::ui::window_for $key]
  ase::ui::load_state_dialog $key ; update
  set w $top.loadst
  if {![winfo exists $w]} { return NO-BROWSER }
  if {![ase::ui::lb_select_value $w.pw.view.lb $view]} { destroy $w ; return NO-SUCH-VIEW }
  $w.b.ok invoke ; update
  set words {}
  if {[winfo exists $top.confirm]} {
    set words [string map [list \n { }] [$top.confirm.msg cget -text]]
    if {$answer eq {ok}} { $top.confirm.btns.proceed invoke } else { $top.confirm.btns.cancel invoke }
    update
  }
  return $words
}
# a session as Tools > Launch ASE-L opens it on the bench in the window: its key
proc launched {} {
  s_close_all
  one_window ; xschem set_modify 0 ; xschem clear force
  wfile $::GB $::GSCH
  xschem load $::GB ; update
  set k [ase::launch_for_current] ; update
  set ::t_key(launched) $k
  set ::t_keys [list $k] ; set ::t_tops [list [ase::ui::window_for $k]]
  return $k
}

group W {
  set PA [state_on_disk ngspice_state71 41]
  set PB [state_on_disk ngspice_state72 63]
  set K [launched]
  set t0 [title_of $K]
  set b1 [browse_load $K ngspice_state71]
  set t1 [title_of $K]
  after 400 ; update
  set t1b [title_of $K]
  s_quit {} {} {}
  set q1 [list [llength $::t_words] $::EXITS]
  puts "note: W1 the title before the load: $t0 ; right after it: $t1"
  check "J2128-W1 Tools > Launch ASE-L, then Session > Load State through its browser (the view picked, OK): no box asks about unsaved edits, the state is loaded, and the session window's title has no `*` right after the load nor a little later (it still says that the session has no state name); File > Quit Xschem then asks NO `Save State?` and xschem ends (the title before; the box at the load; the temperature; the title ends in `*`; a little later; it says (unsaved); questions at Quit; xschem ended)" \
    [list [string match {* \*} $t0] $b1 [temp_of $K] [string match {* \*} $t1] [string match {* \*} $t1b] [string match {*(unsaved)*} $t1] {*}$q1] \
    {0 {} 41 0 0 1 0 1}
  # (Quit's stand-in for the end of xschem may have closed the session window: the same
  # session again, loaded, for the rows below)
  if {![ase::session_exists $K] || ![winfo exists [ase::ui::window_for $K]]} {
    set K [launched] ; browse_load $K ngspice_state71
  }

  # a change by hand, as the user makes it: the first analysis row's Enable clicked
  ase::ui::toggle_flag $K analyses 0 enabled ; update
  set t2 [title_of $K]
  s_quit {} {cancel} {}
  check "J2128-W2 a change made by hand after the load (the first analysis row's Enable): the title ends in `*`, and File > Quit Xschem asks `Save State?` ONCE, in the words of a session with no state name; Cancel: xschem is not ended, the window is there and the change is kept (the title ends in `*`; questions; its words; xschem ended; the window; still changed)" \
    [list [string match {* \*} $t2] [llength $::t_words] [regexp $::PLAINWORDS [lindex $::t_words 0]] $::EXITS [winfo exists [ase::ui::window_for $K]] [ase::session_dirty $K]] \
    {1 1 1 0 1 1}

  set b3 [browse_load $K ngspice_state72]
  check "J2128-W3 the session that WAS changed by hand loads another state through the browser: the box that asks to discard the unsaved edits comes, as before; OK there: the state is loaded and the session reads as unchanged, its title without `*` (the box's words; the temperature; changed; the title ends in `*`)" \
    [list [regexp {^Discard unsaved edits of this session and load glib/bench/ngspice_state72\?$} $b3] [temp_of $K] [ase::session_dirty $K] [star $K]] \
    {1 63 0 0}

  set b4 [browse_load $K ngspice_state71]
  check "J2128-W4 the session that was only loaded loads another state: NO box asks about unsaved edits (there are none), the state is loaded, the title has no `*` (the box; the temperature; the title ends in `*`)" \
    [list $b4 [temp_of $K] [star $K]] {{} 41 0}

  # Session > Close after a mere load: a poll answers a box if one comes
  set top [ase::ui::window_for $K]
  set ::t_seen {} ; set ::t_words {} ; set ::t_done 0 ; set ::STATEANS {cancel} ; incr ::t_gen
  after 80 [list t_form_poll $::t_gen [clock milliseconds]]
  set rc5 [catch {ase::ui::close_request $K} e5] ; update
  set ::t_done 1 ; set ::STATEANS {} ; incr ::t_gen
  check "J2128-W5 Session > Close (and the session window's own close button, the same road) after a mere load: the window closes with no `Save State?` (raised; questions; the window is gone; the session is gone)" \
    [list $rc5 [llength $::t_words] [winfo exists $top] [ase::session_exists $K]] {0 0 0 0}

  # a second session window, with a state name and a change of its own
  set K [launched]
  set KB [ase::session_key glib bench ngspice_state72]
  ase::session_open $KB $PB
  ase::open_state glib bench ngspice_state72 ; update
  set ::t_key(second) $KB
  lappend ::t_keys $KB ; lappend ::t_tops [ase::ui::window_for $KB]
  s_temp $KB 77
  set b6 [browse_load $K ngspice_state71]
  set stars [list [star $K] [star $KB]]
  s_quit {} {cancel} {}
  check "J2128-W6 a second session window on the same bench, with a state name and a change of its own; the first (no state name) loads a state: the first reads as unchanged and the second as changed, and File > Quit Xschem asks about the SECOND alone, by its name (the box at the load; the two titles end in `*`; questions; the question names the second's state; xschem ended)" \
    [list $b6 $stars [llength $::t_words] [string match {*ngspice_state72*} [lindex $::t_words 0]] $::EXITS] \
    {{} {0 1} 1 1 0}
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
