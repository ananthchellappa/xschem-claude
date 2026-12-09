# test_quit_second_press_2051.tcl -- issue 2051: a Quit that is under way answers a second
# press with its own form.
#
# The user's answer of 8 December 2026: "A Quit that is under way answers a second press with
# its own form: a second press while a form of the first press is up brings that form to the
# front and asks nothing new."
#
# Every row needs a display (forms, the window manager's close request): the suite is
# registered on the display arm alone.
#
#   P   UNDER EACH FORM OF THE FIRST PRESS a second press (File > Quit Xschem, or the main
#       window's close button) asks nothing: under the form `Save State` (it holds no grab),
#       under the box `Save State?`, under the real box `Ask Save`. The form of the first
#       press is above the main window afterwards and holds the keyboard. The first press
#       then goes on as answered.
#   W   EVERY WAY OUT LETS THE GUARD GO, and Quit asks again from its first question
#       afterwards: Cancel at `Ask Save` (and the real box closed by its corner, row P5),
#       Cancel at `Save State?`, that box closed by its corner, Cancel in the form `Save
#       State`, the form closed by its corner, an error raised in the middle of the questions.
#   X   THE BOX OF A RUNNING SIMULATION comes to the front at a second press by itself, one
#       box, nothing asked. FAIL SAFE: a count left standing with no form on screen does not
#       stop a Quit.
#   J   THE JOIN WITH ISSUES 2035 AND 2078: two edited tabs, two real boxes `Ask Save` one
#       after the other: the key that answered the first, still held, is no answer to the
#       second; after Cancel no tab is left busy.
#
# `Ask Save` is a stand-in that records (quit_road_lib.tcl), the session's boxes are the real
# ones, answered by a poll. `exit` is a stand-in that counts.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch quit_second_press_2051]
source [file join [file dirname [info script]] quit_road_lib.tcl]

# the count of Quits under way (`none` on a code that has no such count)
proc guard {} { expr {[info exists ::quit_under_way] ? $::quit_under_way : {none}} }
# what stands where: is the form above the main window, and does a window of the form hold
# the keyboard. `want` is the answer waited for, with a bound (the window manager restacks
# in its own time).
proc t_front {form {want {}}} {
  set t0 [clock milliseconds]
  while 1 {
    catch {update}
    set above 0
    catch {set above [wm stackorder $form isabove .]}
    set f [focus -displayof .]
    set kb [expr {$f ne {} && [winfo exists $f] && [winfo toplevel $f] eq $form}]
    set got [list $above $kb]
    if {$want eq {} || $got eq $want || [clock milliseconds] - $t0 > 3000} { return $got }
    after 50
  }
}
# the second press, made as the user's hands: the main window is brought above the form first
# when `lower` says so (a form that is no transient of the main window)
proc t_second {form door {lower 1}} {
  set ::t_second ERROR
  catch {
    set before {}
    if {$lower} {
      catch {raise .} ; catch {focus -force .}
      set before [t_front $form {0 0}]
    }
    set n0 [llength $::ASKED] ; set s0 [llength $::t_words]
    catch {uplevel #0 $door}
    set ::t_second [list $before [expr {[llength $::ASKED] - $n0}] [expr {[llength $::t_words] - $s0}] \
                         [winfo exists $form] {*}[t_front $form {1 1}] [guard]]
  }
}

if {[catch {

if {!$GUI} {
  puts "skip: P1 P2 P3 P4 P5 W1 W2 W3 W4 W5 W6 W7 X1 X2 X3 J1 J2 the forms of Quit's road and the close button need a display"
} else {

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }

group P {
  # under the form `Save State`
  s_setup ; del V1 ; update
  set ::t_second {}
  s_quit {no cancel} {yes} {t_second $::t_top.saveas $CLOSE}
  check "P1 the bench edited and an unsaved session, File > Quit Xschem, No for the bench, Yes at `Save State?`; under the form `Save State` the close button is pressed: NOTHING is asked (no second `Ask Save`, no second `Save State?`), the form is there, above the main window, with the keyboard, and the Quit is still under way" \
    $::t_second {{0 0} 0 0 1 1 1 1}
  check "P2 then OK in the form: the first press goes on as answered: the state is saved, the bench was asked about once, xschem ends, the file is as it was (V1) and the autosave file is gone" \
    [list [kinds] [llength $::t_words] [ase::session_dirty $::t_k] $::EXITS [saved_has $GB V1] [gbaks] [guard]] \
    [list {save:bench.sch} 1 0 1 1 {} 0]

  s_setup ; del V1 ; update
  set ::t_second {}
  s_quit {no cancel} {yes} {t_second $::t_top.saveas quit_xschem} $CLOSE
  check "P3 the same with the close button pressed first and File > Quit Xschem second: nothing is asked, the form is in front with the keyboard; the first press then ends xschem as answered" \
    [list $::t_second [kinds] [llength $::t_words] $::EXITS] [list {{0 0} 0 0 1 1 1 1} {save:bench.sch} 1 1]

  # under the box `Save State?` (it holds the window, the close button still reaches xschem)
  s_setup ; del V1 ; update
  set ::t_second {}
  set ::t_atbox {t_second $::t_top.askclose $CLOSE 0}
  s_quit {no cancel} {cancel} {}
  check "P4 under the box `Save State?` of the first press the close button is pressed: nothing is asked, the box is there, in front, with the keyboard; Cancel in it then ends the Quit with the edit, its autosave file and the session as they were" \
    [list $::t_second [kinds] [llength $::t_words] [has V1] [xschem get modified] [gbaks] [ase::session_dirty $::t_k] $::EXITS [guard]] \
    [list {{} 0 0 1 1 1 1} {save:bench.sch} 1 0 1 bench~.sch 1 0 0]

  # under the real box `Ask Save`
  s_close_all ; fresh ; del V1 ; update
  set ::t_real {}
  proc t_real_poll {t0} {
    if {[winfo exists .dialog] && [winfo ismapped .dialog] && [winfo exists .dialog.f1.b2]} {
      if {![info exists ::t_sight]} { set ::t_sight 1 ; after 250 [list t_real_poll $t0] ; return }
      unset ::t_sight
      catch {raise .} ; catch {update}
      catch {uplevel #0 $::CLOSE} ; catch {update}
      set n 0 ; foreach w [winfo children .] { if {[winfo class $w] eq {Dialog}} { incr n } }
      set ::t_real [list $n [winfo exists .dialog] [wm stackorder .dialog isabove .] [grab current] [guard]]
      destroy .dialog
      return
    }
    if {[clock milliseconds] - $t0 < 15000} { after 80 [list t_real_poll $t0] }
  }
  after 80 [list t_real_poll [clock milliseconds]]
  with_real_ask_save { set r [press {} $CLOSE] }
  check "P5 under the real box `Ask Save` of the first press the close button is pressed again: one box, the same, above the main window, and it holds the window; the box closed by its corner leaves the edit, and the guard is let go" \
    [list $::t_real [has V1] [xschem get modified] [lindex $r 1] [guard]] [list {1 1 1 .dialog 1} 0 1 0 0]
}

group W {
  s_setup ; del V1 ; update
  set r [press {cancel} {quit_xschem}]
  set g1 [guard]
  set r2 [press {cancel} {quit_xschem}]
  check "W1 Cancel at `Ask Save`: the guard is let go, and Quit pressed again asks again from its first question" \
    [list $g1 [lindex $r 1] [kinds] [guard]] [list 0 0 {save:bench.sch} 0]

  s_quit {no} {cancel} {}
  set g1 [guard] ; set w1 [llength $::t_words]
  set r2 [press {cancel} {quit_xschem}]
  check "W2 Cancel at `Save State?`: the guard is let go, nothing is ended, and Quit pressed again asks again from its first question" \
    [list $g1 $w1 $::EXITS [kinds]] [list 0 1 0 {save:bench.sch}]

  s_quit {no} {corner} {}
  set g1 [guard] ; set w1 [llength $::t_words]
  set r2 [press {cancel} {quit_xschem}]
  check "W3 the box `Save State?` closed by its corner: the same" [list $g1 $w1 $::EXITS [kinds]] [list 0 1 0 {save:bench.sch}]

  s_quit {no} {yes} {} quit_xschem cancel
  set g1 [guard] ; set s1 $::t_seen
  set r2 [press {cancel} {quit_xschem}]
  check "W4 Yes at `Save State?`, then Cancel in the form `Save State`: the Quit ends with nothing closed, the session unsaved, the guard let go; Quit pressed again asks again from its first question" \
    [list $g1 [lindex $s1 end] [ase::session_dirty $::t_k] $::EXITS [kinds]] [list 0 formcancel 1 0 {save:bench.sch}]

  s_quit {no} {yes} {} quit_xschem corner
  set g1 [guard] ; set s1 $::t_seen
  set r2 [press {cancel} {quit_xschem}]
  check "W5 the form `Save State` closed by its corner: the same" \
    [list $g1 [lindex $s1 end] [ase::session_dirty $::t_k] $::EXITS [kinds]] [list 0 formcorner 1 0 {save:bench.sch}]

  set r [press {raise} {quit_xschem}]
  set g1 [guard]
  set r2 [press {cancel} {quit_xschem}]
  check "W6 an error raised in the middle of the questions: it reaches the caller as before, the guard is let go, and Quit pressed again asks again from its first question" \
    [list [string match RAISED:* $r] $g1 [kinds] [has V1] [xschem get modified]] [list 1 0 {save:bench.sch} 0 1]

  s_quit {no} {no} {} $CLOSE
  check "W7 and after all of these ways out the close button of the last window still ends xschem when its questions are answered (No for the bench, No at `Save State?`)" \
    [list [kinds] [llength $::t_words] $::EXITS [guard]] [list {save:bench.sch} 1 1 0]
  s_close_all
  one_window
}

group X {
  fresh
  r_setup
  set ::pid [t_run_start]
  set r [press {} {quit_xschem}]
  t_until {t_box}
  catch {raise .} ; catch {update}
  set r2 [press {} $CLOSE]
  catch {update}
  set n 0 ; foreach w [winfo children .] { if {$w eq {.aserunquit}} { incr n } }
  check "X1 a run of the Simulate button under way, File > Quit Xschem (the box `A simulation is running`), then the close button: one box, above the main window; nothing was asked, nothing ended, the run goes on" \
    [list [t_box] $n [wm stackorder .aserunquit isabove .] [kinds] [lindex $r2 1] [t_alive $::pid]] \
    [list 1 1 1 {} 0 1]
  catch {.aserunquit.btns.finish invoke} ; update
  t_run_end $::pid
  check "X2 `Let it finish`, and the suite's stand-in simulator ended: no box, no run left" \
    [list [t_box] [t_alive $::pid] [llength [simulate_runs_under_way]]] {0 0 0}
  r_restore

  fresh ; del V1 ; update
  set ::quit_under_way 1
  set r [press {cancel} {quit_xschem}]
  set ::quit_under_way 0
  check "X3 FAIL SAFE: a count left standing with no form of a Quit on the screen does not stop a Quit: the press asks as it always did" \
    [list [kinds] [lindex $r 1] [has V1]] [list {save:tb.sch} 0 0]
  fresh
}

# THE JOIN WITH ISSUES 2035 (the box takes a key as its answer only when pressed afresh) AND 2078
# (the box marks the window it is asked in): Quit with two edited tabs asks twice, one real box
# `Ask Save` after the other. The key that answered the first box, still held when the second
# comes up, is no answer to it; a second press of Quit under the second box asks nothing; and
# after Cancel no tab is left busy.
group J {
  fresh ; del V1 ; update
  xschem new_schematic create {} $::OTHER ; update
  del R7 ; update
  set ::t_two {}
  catch {unset ::t_sight}
  proc t_two_poll {t0 stage} {
    if {[winfo exists .dialog] && [winfo ismapped .dialog] && [winfo exists .dialog.f1.b3]} {
      if {![info exists ::t_sight]} { set ::t_sight 1 ; after 250 [list t_two_poll $t0 $stage] ; return }
      unset ::t_sight
      catch {focus -force .dialog} ; catch {update}
      set cell {} ; regexp {"([^"]*)"} [.dialog.l1 cget -text] -> cell
      if {$stage == 1} {
        # the first box: n pressed afresh answers No, and is not let go
        lappend ::t_two [list first $cell]
        event generate .dialog <KeyPress> -keysym n -time 5000 -state 0
        after 80 [list t_two_poll $t0 2]
        return
      }
      # the second box: the held key repeats (a release and a press at one time stamp)
      foreach t {5500 5540 5580 5620} {
        if {![winfo exists .dialog]} break
        event generate .dialog <KeyRelease> -keysym n -time $t -state 0
        if {![winfo exists .dialog]} break
        event generate .dialog <KeyPress> -keysym n -time $t -state 0
      }
      lappend ::t_two [list second $cell up=[winfo exists .dialog]]
      if {![winfo exists .dialog]} { return }   ;# the held key was taken as an answer: the rows say so
      # Quit pressed a second time under it
      catch {raise .} ; catch {update}
      catch {uplevel #0 quit_xschem} ; catch {update}
      set n 0 ; foreach w [winfo children .] { if {[winfo class $w] eq {Dialog}} { incr n } }
      lappend ::t_two [list again boxes=$n up=[winfo exists .dialog]]
      if {[winfo exists .dialog]} {
        # the key let go, then Escape pressed afresh: Cancel
        event generate .dialog <KeyRelease> -keysym n -time 5700 -state 0
        event generate .dialog <KeyPress> -keysym Escape -time 6000 -state 0
      }
      return
    }
    if {[clock milliseconds] - $t0 < 15000} { after 80 [list t_two_poll $t0 $stage] }
  }
  after 80 [list t_two_poll [clock milliseconds] 1]
  with_real_ask_save { set r [press {} {quit_xschem}] }
  set st {}
  foreach w [xschem windows] {
    catch {xschem new_schematic switch [lindex $w 0] {} 0}
    lappend st [list [file tail [xschem get schname]] mod=[xschem get modified] busy=[xschem get semaphore]]
  }
  check "J1 two tabs, both edited, File > Quit Xschem with the real box: the first question is answered No by n pressed afresh; THE SAME KEY, STILL HELD, IS NO ANSWER TO THE SECOND QUESTION (the box stays up); Quit pressed again under it asks nothing (one box)" \
    $::t_two [list {first other.sch} {second tb.sch up=1} {again boxes=1 up=1}]
  check "J2 ...Escape pressed afresh then cancels: xschem does not end, the guard is let go, both tabs stand with their edits, and NO TAB IS LEFT BUSY (each box's mark came off the tab that got it)" \
    [list [lindex $r 1] [guard] [lsort $st]] [list 0 0 {{other.sch mod=1 busy=0} {tb.sch mod=1 busy=0}}]
  foreach w [xschem windows] { catch {xschem new_schematic switch [lindex $w 0] {} 0} ; catch {xschem set_modify 0} }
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
