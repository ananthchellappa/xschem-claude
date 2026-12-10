# test_tab_close_under_quit_form_2105.tcl -- issue 2105: under a form of a Quit the doors onto
# a tab's close answer with that form.
#
# The user's answer of 9 December 2026 (card `under-a-quits-form-ctrl-w-still-closes-a-tab-
# and-the-quit-then-asks-again-and-does-not-end`, `guard`): "Ctrl-w and the other doors onto
# a tab's close answer a Quit under way with the Quit's form. As the main window's close
# button now does."
#
# Every row needs a display (the forms of Quit's road): registered on the display arm alone.
#
#   F   UNDER THE FORM `Save State` (it holds no grab; the editor is free): Ctrl-w, File >
#       `Close schematic`, the tab menu's `Close tab` (on the tab in front and on the other
#       tab) and the close button with another tab open close nothing, switch nothing and ask
#       nothing; the form is in front with the keyboard. OK in the form: the Quit ends as it
#       was answered, the bench asked about once.
#       F6, with the session log on: a door that was answered with the form writes no line.
#       F7, a sibling door: the close button of a SEPARATE window that holds a schematic.
#       F8, a Waveform Viewer's window is no such window: its close button closes it.
#       F9, Ctrl-w through the key's own arm of the engine (`xschem callback`).
#       F10, a move in hand when the doors are pressed: none gives it up (the join with
#       issue 2113); F11, the move still in hand at OK: the Quit's look again gives it up.
#   O   UNDER `Overwrite State` of that form: the same.
#   A   UNDER THE REAL BOX `Ask Save` of the Quit: the same, for a script that presses them
#       (a hand cannot: the box holds the window).
#   X   WITH NO QUIT UNDER WAY each door closes its tab as before; a count left standing with
#       no form of a Quit on the screen does not stop them (issue 2051's fail safe).
#   J   THE JOIN OF THE ELEVENTH ROUND: the entries of one tab's menu on the merged
#       tab_ctx_cmd (items C, E and Y).
#
# `Ask Save` is a stand-in that records (quit_road_lib.tcl), the session's boxes are the real
# ones, answered by a poll. `exit` is a stand-in that counts.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch tab_close_under_quit_form_2105]
source [file join [file dirname [info script]] quit_road_lib.tcl]

proc guard {} { expr {[info exists ::quit_under_way] ? $::quit_under_way : {none}} }
# is the form above the main window, and does a window of the form hold the keyboard; `want`
# is waited for with a bound (the window manager restacks in its own time)
proc t_front {form {want {}} {over .}} {
  set t0 [clock milliseconds]
  while 1 {
    catch {update}
    set above 0
    catch {set above [wm stackorder $form isabove $over]}
    set f [focus -displayof .]
    set kb [expr {$f ne {} && [winfo exists $f] && [winfo toplevel $f] eq $form}]
    set got [list $above $kb]
    if {$want eq {} || $got eq $want || [clock milliseconds] - $t0 > 3000} { return $got }
    after 50
  }
}
# the button of the tab row for the tab `w`
proc tabbut {w} {
  set tb {}
  foreach b [winfo children .tabs] { if {![catch {$b cget -command} c] && [lindex $c 3] eq $w} { set tb $b } }
  return $tb
}
# the doors, as scripts. `front` is the tab in front when the door is pressed
set DOORS [dict create \
  ctrlw   {close_schematic_window} \
  menu    {.menubar.file invoke {Close schematic}} \
  tabmenu {tab_ctx_cmd [tabbut [xschem get current_win_path]] close} \
  tabmenu_other {tab_ctx_cmd [tabbut .drw] close} \
  button  {uplevel #0 [wm protocol . WM_DELETE_WINDOW]}]
set NAMES [dict create ctrlw {Ctrl-w} menu {File > `Close schematic`} tabmenu {the tab menu's `Close tab` on the tab in front} \
  tabmenu_other {the tab menu's `Close tab` on the other tab, the one with the edit} button {the close button, another tab open}]
# a door pressed while `form` is up, as the user's hands (the main window brought above the
# form first): {questions asked, `Save State?` boxes, tabs closed, the same tab current, the
# form there, above the main window, with the keyboard, the Quit under way}
proc t_door {form door} {
  lappend ::t_door ERROR
  catch {
    catch {raise .} ; catch {focus -force .}
    t_front $form {0 0}
    set n0 [llength $::ASKED] ; set s0 [llength $::t_words]
    set tabs0 [xschem get ntabs] ; set cur0 [xschem get current_win_path]
    catch {uplevel #0 [dict get $::DOORS $door]} ; catch {update}
    lset ::t_door end [list [expr {[llength $::ASKED] - $n0}] [expr {[llength $::t_words] - $s0}] \
       [expr {$tabs0 - [xschem get ntabs]}] [expr {[xschem get current_win_path] eq $cur0}] \
       [winfo exists $form] {*}[t_front $form {1 1}] [guard]]
  }
}
# the poll of the session's boxes: as quit_road_lib's, with the form's View typed (::c_view:
# an existing state of another name, so that OK asks `Overwrite State`) and a script run once
# while that confirmation is up (::c_atconfirm)
set ::c_view {} ; set ::c_atconfirm {} ; set ::c_okd 0
proc c_form_poll {gen t0} {
  if {$gen != $::t_gen} return
  foreach top $::t_tops {
    foreach b [list $top.askclose $top.confirm $top.saveas] {
      if {![winfo exists $b] || ![winfo ismapped $b]} continue
      if {![info exists ::t_sight] || $::t_sight ne $b} { set ::t_sight $b ; after 200 [list c_form_poll $gen $t0] ; return }
      unset ::t_sight
      switch -glob -- $b {
        *.askclose {
          lappend ::t_seen state?
          lappend ::t_words [string map [list \n { }] [$b.msg cget -text]]
          set a cancel
          if {[llength $::STATEANS]} { set a [lindex $::STATEANS 0] ; set ::STATEANS [lrange $::STATEANS 1 end] }
          $b.btns.$a invoke
        }
        *.confirm {
          lappend ::t_seen "confirm:[wm title $b]"
          if {$::c_atconfirm ne {}} { set s $::c_atconfirm ; set ::c_atconfirm {} ; uplevel #0 $s ; catch {update} }
          if {[winfo exists $b]} { $b.btns.proceed invoke }
        }
        *.saveas {
          if {!$::t_edited} {
            set ::t_edited 1
            lappend ::t_seen "form:grab=[grab current]"
            uplevel #0 $::t_under ; catch {update}
          }
          if {[winfo exists $b] && !$::c_okd} {
            set ::c_okd 1
            if {$::c_view ne {}} { $b.view delete 0 end ; $b.view insert 0 $::c_view }
            lappend ::t_seen ok
            foreach k $::t_keys t $::t_tops { if {$t eq $top} { ase::ui::save_state_ok $k } }
          }
        }
      }
      after 80 [list c_form_poll $gen $t0]
      return
    }
  }
  if {[clock milliseconds] - $t0 < 25000 && !$::t_done} { after 80 [list c_form_poll $gen $t0] }
}
# File > Quit Xschem with the answers for `Ask Save` (the stand-in) and `Save State?`; `under`
# is run once under the form `Save State`
proc c_quit {answers stateans under {view {}} {atconfirm {}}} {
  set ::t_seen {} ; set ::t_words {} ; set ::t_edited 0 ; set ::t_done 0 ; set ::t_under $under
  set ::STATEANS $stateans ; set ::c_view $view ; set ::c_atconfirm $atconfirm ; set ::c_okd 0
  set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS $answers ; set ::t_door {}
  catch {unset ::t_sight}
  incr ::t_gen
  after 80 [list c_form_poll $::t_gen [clock milliseconds]]
  set rc [catch {uplevel #0 quit_xschem} r] ; catch {update}
  set ::t_done 1 ; set ::ANSWERS {} ; set ::STATEANS {}
  incr ::t_gen
  return [expr {$rc == 1 ? "RAISED:$r" : {}}]
}
# the card's state: the bench edited (V1 deleted) with an unsaved session, a second tab in front
proc c_setup {} {
  s_setup ; del V1 ; update
  xschem new_schematic create {} $::OTHER ; update
  return [xschem get current_win_path]
}
set REFUSED {0 0 0 1 1 1 1 1}
# the session log's lines that are no comment (the viewer's window reports are comments)
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
proc loglines {} {
  if {$::LOG eq {}} { return {} }
  set f [open $::LOG r] ; set d [read $f] ; close $f
  set o {}
  foreach ln [split [string trimright $d \n] \n] { if {![string match {#*} $ln]} { lappend o $ln } }
  return $o
}
proc t_doors_log {form} {
  set n0 [llength [loglines]]
  foreach d {ctrlw menu tabmenu tabmenu_other} { t_door $form $d }
  set ::t_logged [lrange [loglines] $n0 end]
}

if {[catch {

if {!$GUI} {
  puts "skip: F1 F2 F3 F4 F5 F6 F7 F8 F8b F9 F10 F11 O1 A1 X1 X2 J1 the forms of Quit's road and the tab row need a display"
} else {

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }

group F {
  foreach {row door} {F1 ctrlw F2 menu F3 tabmenu F4 tabmenu_other F5 button} {
    set t2 [c_setup]
    set r [c_quit {no cancel cancel} {yes} [list t_door $::t_top.saveas $door]]
    check "$row the bench edited and an unsaved session, a second tab in front, File > Quit Xschem, No for the bench, Yes at `Save State?`; under the form `Save State`: [dict get $NAMES $door]: NOTHING is asked, no tab is closed and none is switched to; the form is there, above the main window, with the keyboard, and the Quit is still under way. OK in the form then: the Quit goes on as answered: the bench was asked about ONCE, the state is saved, xschem ends ({questions, `Save State?` boxes, tabs closed, the same tab current, the form there, above, the keyboard, the Quit under way}; a second tab was made; raised; what was asked; the session unsaved; xschem ended; the guard)" \
      [list $::t_door [expr {$t2 ne {.drw}}] $r [kinds] [ase::session_dirty $::t_k] $::EXITS [guard]] \
      [list [list $REFUSED] 1 {} {save:bench.sch} 0 1 0]
    xschem set_modify 0
    s_close_all ; one_window
  }
}

# a Waveform Viewer's window is no schematic window: its close button is NOT held
proc viewer_door {form vtop vwin} {
  lappend ::t_door ERROR
  catch {
    set a0 [llength $::ASKED]
    catch {raise $vtop} ; catch {focus -force $vtop}
    t_front $form {0 0} $vtop
    set scr [wm protocol $vtop WM_DELETE_WINDOW]
    catch {uplevel #0 $scr} ; catch {update}
    set left 0 ; foreach w [xschem windows] { if {[lindex $w 0] eq $vwin} { set left 1 } }
    lset ::t_door end [list [expr {[llength $::ASKED] - $a0}] [winfo exists $vtop] $left [winfo exists $form] [guard]]
  }
}
group V {
  s_setup ; del V1 ; update
  set opened 0 ; if {[catch {set opened [wviewer::open $::t_k]} e]} { puts "note: F8 the viewer did not open: $e" } ; update
  set vtop {} ; set vwin {}
  catch { set vtop [dict get $::wviewer::windows $::t_k top] ; set vwin [dict get $::wviewer::windows $::t_k win_path] }
  set isv noproc ; catch { set isv [list [window_is_viewer $vwin] [window_is_viewer .drw]] }
  xschem new_schematic switch .drw ; update
  set r [c_quit {no cancel cancel} {yes} [list viewer_door $::t_top.saveas $vtop $vwin]]
  check "F8 A WAVEFORM VIEWER'S WINDOW IS NOT HELD: the bench edited, an unsaved session with its Waveform Viewer window open, File > Quit Xschem in the main window, No for the bench, Yes at `Save State?`; under the form `Save State` the viewer's close button: the viewer CLOSES as it always did (nothing asked, its toplevel and its context gone), the form stays, the Quit still under way. OK in the form then: the bench was asked about ONCE, xschem ends (the viewer opened in a window of its own; {questions, the toplevel there, its context there, the form there, the Quit under way}; raised; what was asked; xschem ended; the guard)" \
    [list [list $opened [expr {$vtop ne {} && $vtop ne {.}}]] $::t_door $r [kinds] $::EXITS [guard]] \
    [list {1 1} [list {0 0 0 1 1}] {} {save:bench.sch} 1 0]
  check "F8b window_is_viewer knows the viewer's window and not the main window's sheet (the viewer's window; .drw)" $isv {1 0}
  xschem set_modify 0
  s_close_all ; one_window
}

# the fifth door, a sibling with the same cause: the close button of a SEPARATE window (its own
# toplevel; a second schematic window, a detached tab, a Waveform Viewer's window)
proc sep_door {form} {
  lappend ::t_door ERROR
  catch {
    set w [xschem get current_win_path] ; set top [winfo toplevel $w]
    catch {raise $top} ; catch {focus -force $top}
    t_front $form {0 0} $top
    set n0 [llength [xschem windows]] ; set a0 [llength $::ASKED]
    catch {uplevel #0 [wm protocol $top WM_DELETE_WINDOW]} ; catch {update}
    lset ::t_door end [list [expr {[llength $::ASKED] - $a0}] [expr {$n0 - [llength [xschem windows]]}] \
       [winfo exists $w] [winfo exists $form] {*}[t_front $form {1 1} $top] [guard]]
  }
}
group S {
  s_setup ; del V1 ; update
  xschem new_schematic create_window {} $::OTHER ; update
  set w2 [xschem get current_win_path]
  set own [expr {$w2 ne {.drw} && [winfo toplevel $w2] ne {.}}]
  set r [c_quit {no cancel cancel} {yes} [list sep_door $::t_top.saveas]]
  check "F7 THE CLOSE BUTTON OF A SEPARATE WINDOW: the bench edited and an unsaved session, a second sheet in a window of its own, File > Quit Xschem there, No for the bench, Yes at `Save State?`; under the form `Save State` that window's close button: nothing is asked, the window stays, the form is there, above that window, with the keyboard, the Quit still under way. OK in the form then: the bench was asked about ONCE, xschem ends ({questions, windows closed, the window there, the form there, above, the keyboard, the Quit under way}; a window of its own was made; raised; what was asked; xschem ended; the guard)" \
    [list $::t_door $own $r [kinds] $::EXITS [guard]] \
    [list [list {0 0 1 1 1 1 1}] 1 {} {save:bench.sch} 1 0]
  xschem set_modify 0
  s_close_all ; one_window
}

# Ctrl-w through the key's OWN arm of the engine (the canvas binding hands the key on as
# `xschem callback <win> 2 x y 119 0 0 4`): under the form it closes nothing; after the Quit
# is over the same key closes its tab
group Y {
  dict set ::DOORS key {xschem callback [xschem get current_win_path] 2 100 100 119 0 0 4}
  set t2 [c_setup]
  set r [c_quit {no cancel cancel} {yes} [list t_door $::t_top.saveas key]]
  set under $::t_door ; set ended $::EXITS
  xschem set_modify 0
  s_close_all ; one_window
  fresh
  xschem new_schematic create {} $::OTHER ; update
  set n0 [xschem get ntabs]
  catch {xschem callback [xschem get current_win_path] 2 100 100 119 0 0 4} ; catch {update}
  check "F9 CTRL-W BY THE KEY'S OWN ARM OF THE ENGINE (`xschem callback <win> 2 x y 119 0 0 4`): under the form `Save State` of a Quit it asks nothing, closes no tab and switches to none, the form in front with the keyboard; the Quit then ends as answered. After that Quit the same key closes its tab ({questions, `Save State?` boxes, tabs closed, the same tab current, the form there, above, the keyboard, the Quit under way}; raised; xschem ended; tabs closed by the key after the Quit; the tab left)" \
    [list $under $r $ended [expr {$n0 - [xschem get ntabs]}] [xschem get current_win_path]] \
    [list [list $REFUSED] {} 1 1 .drw]
  xschem set_modify 0
  s_close_all ; one_window
}

group L {
  if {$LOG eq {}} {
    puts "skip: F6 the session log is not open on this run (it runs with --logdir)"
  } else {
    set t2 [c_setup]
    set ::t_logged ?
    set r [c_quit {no cancel cancel} {yes} [list t_doors_log $::t_top.saveas]]
    check "F6 THE SESSION LOG ON: under the form `Save State` the four doors are pressed one after the other: each is answered with the form, and the log gains NO line for a close that did not happen; the Quit then ends as answered (the four doors; the log's new lines; raised; what was asked; xschem ended)" \
      [list $::t_door $::t_logged $r [kinds] $::EXITS] \
      [list [list $REFUSED $REFUSED $REFUSED $REFUSED] {} {} {save:bench.sch} 1]
    xschem set_modify 0
    s_close_all ; one_window
    # measured, not judged: with no Quit under way, the line the log gets for File > `Close
    # schematic` whose box is answered Cancel (the same on the code before: `xschem exit`)
    fresh
    xschem new_schematic create {} $::OTHER ; update
    del R7 ; update
    set n0 [llength [loglines]]
    set ::ASKED {} ; set ::ANSWERS {cancel}
    catch {.menubar.file invoke {Close schematic}} ; catch {update}
    puts "note: F6 the log's lines for File > Close schematic answered Cancel at its box: {[lrange [loglines] $n0 end]} (boxes: [kinds])"
    xschem set_modify 0
    fresh
  }
}

# THE JOIN OF ISSUES 2105 AND 2113 (the eleventh round's join J_HAND; close_schematic_entry,
# close_schematic_window, the `close` arm of tab_ctx_cmd, main_window_close, src/xschem.tcl):
# A MOVE IN HAND when a door onto a tab's close is pressed under the form `Save State`. Each
# door asks issue 2105's rule BEFORE issue 2113's give-up: a press that is answered with the
# Quit's form closes nothing and gives nothing up. The block is still on the pointer, no
# sentence of a give-up is said, and the session log gains no line.
proc j_move_doors {form {esc 1}} {
  dict set ::DOORS quit {quit_xschem}
  set w [xschem get current_win_path]
  xschem unselect_all ; xschem select instance [idx R9]
  set at0 [lrange [xschem instance_coord R9] 2 3]
  xschem callback $w 2 400 300 109 0 0 0
  xschem callback $w 6 430 320 0 0 0 0 ; xschem callback $w 6 460 340 0 0 0 0 ; catch {update}
  set ::j_was [expr {([xschem get ui_state] & 32) != 0}]
  set ::CIW {} ; set ::j_still {}
  set n0 [llength [loglines]]
  foreach d {menu tabmenu ctrlw button quit} {
    t_door $form $d
    lappend ::j_still [expr {([xschem get ui_state] & 32) != 0}]
  }
  set ::j_logged [expr {$::LOG eq {} ? {} : [lrange [loglines] $n0 end]}]
  set ::j_told [list [llength [lsearch -all -glob $::CIW {*given up*}]] [string match {*given up*} [xschem get statusmsg]]]
  # Escape then puts the block back, as it always did, and the Quit goes on (F10); or the
  # block stays on the pointer and OK is pressed in the form (F11)
  if {$esc} { xschem callback $w 2 460 340 65307 0 0 0 ; catch {update} }
  set ::j_then [list [expr {([xschem get ui_state] & 96) != 0}] [expr {[lrange [xschem instance_coord R9] 2 3] eq $at0}] [xschem get modified]]
  if {$esc} { xschem unselect_all }
  set ::CIW {}
}
group J {
  set t2 [c_setup]
  set ::j_was ? ; set ::j_still ? ; set ::j_told ? ; set ::j_then ? ; set ::j_logged ?
  set r [c_quit {no cancel cancel} {yes} [list j_move_doors $::t_top.saveas]]
  check "F10 (the join of issues 2105 and 2113) the Quit of F1 waiting at the form `Save State`, A MOVE IN HAND in the tab in front (R9 on the pointer), then File > `Close schematic`, the tab menu's `Close tab`, Ctrl-w, the close button and File > Quit Xschem a second time, one after the other: each is answered with the form and closes nothing, and NONE GIVES THE MOVE UP: it is still in hand after each, no sentence of a give-up is said, the session log gains no line; Escape then puts R9 back and leaves no mark; OK in the form: the Quit ends as answered (a move was in hand; the five doors; still in hand after each; {sentences of a give-up in the Command window, in the status line}; the log's new lines; after Escape: {in hand, R9 in its place, the mark}; raised; what was asked; xschem ended; the guard)" \
    [list $::j_was $::t_door $::j_still $::j_told $::j_logged $::j_then $r [kinds] $::EXITS [guard]] \
    [list 1 [list $REFUSED $REFUSED $REFUSED $REFUSED $REFUSED] {1 1 1 1 1} {0 0} {} {0 1 0} {} {save:bench.sch} 1 0]
  xschem set_modify 0
  s_close_all ; one_window

  # the same with the block left on the pointer when OK is pressed in the form: the Quit looks
  # again at every tab (quit_ask_all), and that look gives the move up as the first one would
  # have (hierarchy_ask): nothing was edited in that tab, so nothing more is asked
  set t2 [c_setup]
  set ::j_was ? ; set ::j_still ? ; set ::j_told ? ; set ::j_then ? ; set ::j_logged ?
  set r [c_quit {no cancel cancel} {yes} [list j_move_doors $::t_top.saveas 0]]
  check "F11 the same, the block LEFT ON THE POINTER, OK in the form: the Quit's look again gives the move up, the sentence once, and asks nothing more (the tab holds no edit): the Quit ends as answered (a move was in hand; still in hand after each door; before OK: {in hand, the mark}; the sentence after OK; raised; what was asked; xschem ended; the guard)" \
    [list $::j_was $::j_still [list [lindex $::j_then 0] [lindex $::j_then 2]] [llength [lsearch -all -exact $::CIW {Move given up, as Escape does}]] $r [kinds] $::EXITS [guard]] \
    [list 1 {1 1 1 1 1} {1 0} 1 {} {save:bench.sch} 1 0]
  xschem set_modify 0
  s_close_all ; one_window
}

group O {
  # a state of another name is there: OK on that name in the form asks `Overwrite State`.
  # First the same Quit with no door pressed: what it ends with is what the Quit "would have"
  set t2 [c_setup]
  set spare spare_state$::t_n
  library_new_view glib bench $spare ngspice_state1
  set r [c_quit {no cancel cancel} {yes cancel} {} $spare {}]
  set end0 [list $r [kinds] [llength $::t_words] $::EXITS [guard]]
  puts "note: O0 the Quit with `Overwrite State` answered OK and no door pressed ends with: $end0 (raised; what was asked; `Save State?` boxes; xschem ended; the guard); seen: $::t_seen"
  xschem set_modify 0
  s_close_all ; one_window

  set t2 [c_setup]
  set spare spare_state$::t_n
  library_new_view glib bench $spare ngspice_state1
  set r [c_quit {no cancel cancel} {yes cancel} {} $spare \
           {t_door $::t_top.confirm ctrlw ; t_door $::t_top.confirm menu ; t_door $::t_top.confirm tabmenu}]
  check "O1 the same Quit, the form's View typed as a state that is there, OK: under `Overwrite State` Ctrl-w, File > `Close schematic` and the tab menu's `Close tab` are pressed one after the other: each asks nothing and closes nothing, the confirmation is in front with the keyboard; OK there: the Quit goes on exactly as the same Quit does with no door pressed ({the box's title}; the three doors; {raised, what was asked, `Save State?` boxes, xschem ended, the guard} as without a door)" \
    [list [lsearch -all -inline -glob $::t_seen confirm:*] $::t_door [expr {[list $r [kinds] [llength $::t_words] $::EXITS [guard]] eq $end0}]] \
    [list {{confirm:Overwrite State}} [list $REFUSED $REFUSED $REFUSED] 1]
  xschem set_modify 0
  s_close_all ; one_window
}

group A {
  s_close_all ; fresh ; del V1 ; update
  xschem new_schematic create {} $::OTHER ; update
  set t2 [xschem get current_win_path]
  set ::t_real {}
  catch {unset ::t_sight}
  proc t_real_poll {t0} {
    if {[winfo exists .dialog] && [winfo ismapped .dialog] && [winfo exists .dialog.f1.b2]} {
      if {![info exists ::t_sight]} { set ::t_sight 1 ; after 250 [list t_real_poll $t0] ; return }
      unset ::t_sight
      set tabs0 [xschem get ntabs] ; set n0 [llength $::ASKED]
      foreach door {ctrlw menu tabmenu_other} {
        catch {raise .} ; catch {update}
        catch {uplevel #0 [dict get $::DOORS $door]} ; catch {update}
      }
      catch {uplevel #0 [list tab_ctx_cmd [tabbut $::t_other] close]} ; catch {update}
      set n 0 ; foreach w [winfo children .] { if {[winfo class $w] eq {Dialog}} { incr n } }
      set ::t_real [list [expr {[llength $::ASKED] - $n0}] [expr {$tabs0 - [xschem get ntabs]}] $n [winfo exists .dialog] \
                         [wm stackorder .dialog isabove .] [grab current] [guard]]
      destroy .dialog
      return
    }
    if {[clock milliseconds] - $t0 < 15000} { after 80 [list t_real_poll $t0] }
  }
  set ::t_other $t2
  after 80 [list t_real_poll [clock milliseconds]]
  with_real_ask_save { set r [press {} {quit_xschem}] }
  set st {}
  foreach w [list .drw $t2] { catch {xschem new_schematic switch $w {} 0} ; lappend st [list [file tail [xschem get schname]] [xschem get modified]] }
  check "A1 two tabs, the first edited, File > Quit Xschem pressed in the second: under the REAL box `Ask Save` a script presses Ctrl-w, File > `Close schematic`, the tab menu's `Close tab` on the edited tab and on the clean one: no box of another door comes, no tab is closed, one box, the same, above the main window, and it holds the window; the box closed by its corner leaves both tabs and the edit ({questions of other doors, tabs closed, boxes on screen, the box there, above, the grab, the Quit under way}; the tabs: {sheet, `*`}; xschem ended; the guard)" \
    [list $::t_real $st [lindex $r 1] [guard]] \
    [list {0 0 1 1 1 .dialog 1} {{tb.sch 1} {other.sch 0}} 0 0]
  foreach w [xschem windows] { catch {xschem new_schematic switch [lindex $w 0] {} 0} ; catch {xschem set_modify 0} }
  fresh
}

group X {
  set out {}
  foreach door {ctrlw menu tabmenu} {
    fresh
    xschem new_schematic create {} $::OTHER ; update
    set n1 [xschem get ntabs]
    set ::ASKED {} ; set ::ANSWERS {}
    catch {uplevel #0 [dict get $DOORS $door]} ; catch {update}
    lappend out [list [expr {$n1 - [xschem get ntabs]}] [llength $::ASKED] [xschem get current_win_path]]
  }
  check "X1 WITH NO QUIT UNDER WAY each door closes its tab as before: a second tab with nothing unsaved, Ctrl-w, File > `Close schematic`, the tab menu's `Close tab`: the tab is closed with no question and the first tab is in front (for each door: tabs closed, questions, the tab in front)" \
    $out [list {1 0 .drw} {1 0 .drw} {1 0 .drw}]

  set out {}
  foreach door {ctrlw menu tabmenu} {
    fresh
    xschem new_schematic create {} $::OTHER ; update
    set n1 [xschem get ntabs]
    set ::quit_under_way 1
    catch {uplevel #0 [dict get $DOORS $door]} ; catch {update}
    set ::quit_under_way 0
    lappend out [expr {$n1 - [xschem get ntabs]}]
  }
  check "X2 FAIL SAFE: a count left standing with no form of a Quit on the screen does not stop a tab's close: each door closes its tab" $out {1 1 1}
  fresh
}

# THE JOIN OF THE ELEVENTH ROUND (items C, E and Y on tab_ctx_cmd, src/xschem.tcl). Three
# items changed that one proc: C its arm `close` (this issue's guard, the arm's first line),
# E the same arm (issue 2113: a move under way is given up before the engine's box, after
# the guard), Y the arms `term`, `simterm` and `netlist` (issues 2159, 2160: no terminal
# program is said in the door's own words, the working folder is put back). The row presses
# the entries of ONE tab's menu one after the other and reads each item's rule. It fences
# what stands on the merged proc (R11-JOIN-JT.md says how it was seen red).
group J {
  proc j_under_way {} { expr {([xschem get ui_state] & (32 | 64)) != 0} }
  proc j_scr {x y} { list [expr {int(($x + [xschem get xorigin]) / [xschem get zoom])}] [expr {int(($y + [xschem get yorigin]) / [xschem get zoom])}] }
  # a move of R1 by the key m: the block follows the pointer
  proc j_move {} {
    xschem unselect_all ; xschem select instance [idx R1]
    lassign [j_scr 200 0] sx sy
    xschem callback .drw 6 $sx $sy 0 0 0 0
    xschem callback .drw 2 $sx $sy 109 0 0 0
    lassign [j_scr 240 30] sx sy
    xschem callback .drw 6 $sx $sy 0 0 0 0
    catch {update}
  }
  fresh
  xschem new_schematic create {} $::OTHER ; update
  set t2 [xschem get current_win_path]
  xschem new_schematic switch .drw ; update
  set b [tabbut .drw]
  # item Y: the tab's two terminal entries with a terminal program that is not there
  set term0 $::terminal ; set pwd0 [pwd]
  set ::terminal jt_no_such_terminal_program
  set y {}
  foreach arm {term simterm} {
    set ::ASKED {} ; set ::ANSWERS {}
    set rc [catch {tab_ctx_cmd $b $arm} r] ; catch {update}
    lappend y [list $rc $::ASKED [expr {[pwd] eq $pwd0}] [llength [xschem windows]]]
  }
  set ::terminal $term0
  # item C before item E: a Quit under way with a form up (a window that holds the grab, as
  # `Ask Save` does), and a move under way in the tab whose `Close tab` is pressed
  del V1 ; catch {update}
  j_move
  set mv [j_under_way]
  toplevel .jtq ; wm title .jtq {a form of a Quit} ; label .jtq.l -text {a form of a Quit} ; pack .jtq.l
  for {set k 0} {$k < 40 && ![winfo viewable .jtq]} {incr k} { update ; after 50 }
  grab set .jtq
  set ::quit_under_way 1
  catch {xschem statusmsg { }}
  set ::ASKED {} ; set ::ANSWERS {} ; set n0 [llength [xschem windows]]
  set rc [catch {tab_ctx_cmd $b close} r] ; catch {update}
  set c [list $rc $::ASKED [expr {$n0 - [llength [xschem windows]]}] [j_under_way] [string match {*given up*} [xschem get statusmsg]] \
              [xschem get current_win_path] [expr {[pwd] eq $pwd0}] [winfo exists .jtq]]
  set ::quit_under_way 0
  catch {grab release .jtq} ; destroy .jtq ; catch {update}
  # item E: with no Quit under way the same entry gives the move up before the engine's box
  catch {xschem statusmsg { }}
  set ::ASKED {} ; set ::ANSWERS {cancel} ; set n0 [llength [xschem windows]]
  set rc [catch {tab_ctx_cmd $b close} r] ; catch {update}
  set e [list $rc $::ASKED [expr {$n0 - [llength [xschem windows]]}] [j_under_way] [xschem get statusmsg] \
              [xschem get current_win_path] [has R1] [has V1] [xschem get modified]]
  check "J1 THE JOIN (items C, E, Y): THE ENTRIES OF ONE TAB'S MENU ON THE MERGED tab_ctx_cmd. `Open circuit dir. term.` and `Open sim. dir. term.` with a terminal program that is not there: one box each in the door's own words, the working folder as it was, no tab closed (Y). An edit, A MOVE UNDER WAY, A QUIT UNDER WAY WITH A FORM UP, `Close tab`: nothing asked, nothing closed, THE MOVE STILL UNDER WAY and no sentence of a give-up: the guard comes before the give-up (C). THE QUIT GONE, `Close tab`, Cancel: the move is given up BEFORE the engine's one box, with its sentence, and the tab stays with the edit made before the move (E) (the two terminal entries: {raised, boxes, the folder as it was, tabs}; the move under way; under the Quit: {raised, boxes, tabs closed, the move under way, a give-up said, the tab in front, the folder as it was, the form there}; with no Quit: {raised, boxes, tabs closed, the move under way, the status line, the tab in front, R1, V1, `*`})" \
    [list $y $mv $c $e] \
    [list [list {0 {{box {Open circuit dir. term. started nothing}}} 1 2} {0 {{box {Open sim. dir. term. started nothing}}} 1 2}] 1 \
          {0 {} 0 1 0 .drw 1 1} {0 {{box tb.sch}} 0 0 {Move given up, as Escape does} .drw 1 0 1}]
  xschem unselect_all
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
