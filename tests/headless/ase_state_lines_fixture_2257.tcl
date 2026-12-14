# The fixture of the suites of issues 2257 and 2258 (not a suite: it is sourced by
#   test_ase_load_and_rundir_write_answer_2257.tcl   Load State and Run Directory in the log
#   test_ase_kept_state_named_in_log_2258.tcl        a launched session kept by Save State
# and by the second xschem each of them starts, after run_doors_fixture_2122.tcl, whose
# bench, stand-in simulator and helpers it uses).
#
# What it adds: a state of the bench on disk with a run directory of its own (s_state), a
# session as Tools > `Launch ASE-L` makes it (s_launch: the fixture's own session on a
# state view is closed first, because a launch raises a session that is already on the
# design), a spy on what is handed to `xschem log_action` (s_spy_on, s_spied), and the
# presses of the two dialogs and of the Save State form in the session window.

## a state of the bench on disk: the path of its file
proc s_state {view rd {temp 27}} {
  if {[xschem cellview_path glib/bench $view] eq {}} { library_new_view glib bench $view ngspice_state1 }
  set p [file normalize [xschem cellview_path glib/bench $view]]
  set st [ase::state_load $p]
  dict set st design {lib glib cell bench view schematic}
  dict set st rundir $rd
  dict set st temperature $temp
  dict set st analyses {{type op enabled 1} {type tran enabled 1 stop 10m step 100u}}
  dict set st sim_entry {name g2122}
  dict set st sweep {}
  dict set st variables {}
  dict set st outputs {{name lp expr lp plot 1 save 0}}
  dict set st measurements {}
  dict set st save_op_params 0
  ase::state_save $p $st
  return $p
}
## every session goes (its window too), asked nothing
proc s_close_all {} {
  foreach k [dict keys $::ase::sessions] {
    catch {dict set ::ase::sessions $k saved [ase::session_state $k]}
    catch {ase::ui::close $k}
    catch {ase::session_close $k}
  }
  catch {update}
}
## a session as Tools > Launch ASE-L makes it for the bench in the schematic window: sets
## ukey and, with a display, utop (its window)
proc s_launch {} {
  global ukey utop HAVEX cv
  s_close_all
  if {$HAVEX && [info exists cv]} { catch {xschem new_schematic switch $cv} ; update }
  set ukey [ase::launch_for_current]
  set utop {}
  if {$HAVEX} {
    update
    set utop [ase::ui::window_for $ukey]
    catch {ase::ui::set_status $ukey idle} ; update
  }
  return $ukey
}
## the Command window and the sheet's canvas (a display only): sets cv
proc s_windows {} {
  global cv
  if {![winfo exists .ciw.l.t]} { catch {ciw_create} }
  update
  catch {wm deiconify .ciw} ; update
  t_until {winfo ismapped .ciw} 8000
  set cv [xschem get current_win_path]
}

## ── the spy: what is handed to `xschem log_action` ────────────────────────────────────
proc s_spy_on {} {
  set ::S_LA {}
  if {[llength [info commands ::s_real_xschem]]} { return }
  rename ::xschem ::s_real_xschem
  proc ::xschem {args} {
    if {[lindex $args 0] eq {log_action}} { lappend ::S_LA [lrange $args 1 end] }
    return [uplevel 1 [linsert $args 0 ::s_real_xschem]]
  }
}
proc s_spy_off {} {
  if {![llength [info commands ::s_real_xschem]]} { return }
  rename ::xschem {} ; rename ::s_real_xschem ::xschem
}
## live:<line> for a line of ASE-L written live, comment:<text> for a `# not replayed:` or
## `# refused:` comment (written to the file alone), nothing for the word that tells a
## menu's wrapper to add no line; everything else that is handed over is left out
proc s_spied {} {
  set o {}
  foreach a $::S_LA {
    if {[llength $a] == 1 && [string match {ase::*} [lindex $a 0]]} { lappend o live:[lindex $a 0] }
    if {[llength $a] == 2 && [lindex $a 0] eq {-noecho} &&
        ([string match {# refused: ase::*} [lindex $a 1]] || [string match {# not replayed: ase::*} [lindex $a 1]])} {
      lappend o comment:[lindex $a 1]
    }
    if {$a eq {-nothing}} { lappend o nothing }
  }
  set ::S_LA {}
  return $o
}
## what the one writer of a run line writes for a run of the launched session that started
proc s_runline {} {
  s_spied
  ase::ui::run_line_logged 1 [list ase::ui::do_run $::ukey] $::ukey
  return [s_spied]
}
## the LIVE line of a run entry (`door`: do_run, do_run_existing, do_stop) of a session after
## its press did its work (issue 2257, the last pass): `ase::ui::<door> <session>`, and for a
## session named `(unsaved)` the line of a name that starts and stops nothing by any road,
## `ase::ui::unsaved_session_did <door> <session>`
proc s_unsaved {key} { return [expr {[lindex [split $key /] end] eq {(unsaved)}}] }
proc s_runv {key {door do_run}} {
  if {[s_unsaved $key]} { return [list ase::ui::unsaved_session_did $door $key] }
  return [list ase::ui::$door $key]
}
proc s_temp {key t} {
  set st [ase::session_state $key]
  dict set st temperature $t
  ase::session_update $key $st
}
proc s_bytes {path} {
  if {![file isfile $path]} { return GONE }
  set f [::open $path r] ; fconfigure $f -translation binary ; set t [::read $f] ; ::close $f
  return $t
}

## ── the presses, in the launched session's window (a display only) ────────────────────
proc s_menu {menu label} {
  global utop cv
  catch {xschem new_schematic switch $cv} ; update
  set r [t_ans $utop.mb.$menu invoke [$utop.mb.$menu index $label]]
  catch {update}
  return $r
}
## Session > Load State: the browser's window
proc s_pick_load {} { s_menu session {Load State} ; return $::utop.loadst }
## a state view chosen in the browser that is up: 1 when it is listed
proc s_choose_view {view} {
  set lb $::utop.loadst.pw.view.lb
  set i [lsearch -exact [$lb get 0 end] $view]
  if {$i < 0} { return 0 }
  $lb selection clear 0 end ; $lb selection set $i ; update
  return 1
}
## Setup > Run Directory…: the dialog's window
proc s_pick_rundir {} { s_menu setup [ase::ui::lbl_run_dir_menu] ; return $::utop.rundir }
proc s_type_rundir {path} {
  set e $::utop.rundir.path
  $e delete 0 end ; $e insert 0 $path ; update
}
## Session > Save State: the form's window; a view's name typed into it
proc s_pick_save {} { s_menu session {Save State} ; return $::utop.saveas }
proc s_type_view {view} {
  set e $::utop.saveas.view
  $e delete 0 end ; $e insert 0 $view ; update
}
## a poll, with a bound, that types a view into the Save State form once it is up and
## presses its OK (for a form that waits inside another command); it acts once
proc s_form_poll {view n} {
  set w $::utop.saveas
  if {[winfo exists $w]} { s_type_view $view ; catch {$w.btns.proceed invoke} ; return }
  if {$n > 0} { after 200 [list s_form_poll $view [expr {$n - 1}]] }
}
proc s_press {w} { set r [t_ans $w invoke] ; catch {update} ; return $r }
## Simulation > Netlist and Run of the launched session, and its run awaited to its end
proc s_urunning {} { return [expr {[ase::ui::run_busy $::ukey] ne {}}] }
proc s_run {} {
  ## (the stand-in simulator is held until the run is seen under way, then let go)
  t_hold
  set r [s_menu sim [ase::ui::lbl_netlist_and_run]]
  set live [t_until {s_urunning} 30000]
  catch {file delete $::SLOWRUN}
  t_until {expr {![s_urunning]}} 90000 ; t_settle 500
  catch {t_until {expr {!$::ase::ui::kbdback}} 8000} ; t_settle 1500
  catch {xschem new_schematic switch $::cv} ; catch {update}
  return [list [string match RAISED:* $r] $live]
}
## a line typed in the Command window and entered (as the suite of issue 2194 types one)
proc s_type {cmd} {
  set e .ciw.c.e
  set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
  set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end
  $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return
  event generate $e <KeyRelease> -keysym Return
  update
  if {[llength $::ciw_history] == $n} { ciw_exec }
  if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
}
## the lines of `text` that a replay runs, and the comments of a press that was refused or
## is not replayed, in order
proc s_part {text} {
  set o {}
  foreach l [split [string trim $text] \n] {
    if {$l eq {}} { continue }
    if {[string match {#*} $l] && ![string match {# refused:*} $l] && ![string match {# not replayed:*} $l]} { continue }
    lappend o $l
  }
  return $o
}
