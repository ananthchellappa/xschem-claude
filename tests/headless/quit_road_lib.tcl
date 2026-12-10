# quit_road_lib.tcl -- the fixture the suites of issues 2050 to 2054 share (Quit's road and the
# main window's close button). Not a suite: it is sourced by each of them after scratch.tcl,
# with `scratch` set to the suite's own scratch folder. It starts nothing.
#
# What it gives: check / group / t_finish; a small bench `tb` (V1, R1, x1 of `blk`), `blk`
# (R1), `other` (R7, R9), `third` (R8) in the scratch folder; stand-ins that record for `Ask
# Save` (ask_save), the engine's older box (tk_messageBox), an alert (alert_) and the end of
# xschem (exit); a bench with ASE-L sessions that have unsaved changes; a poll that answers the
# real `Save State?` box and the real form `Save State`; a stand-in simulator for the editor's
# own Simulate button. Every wait is a poll with a bound.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc group {name script} {
  if {[catch {uplevel 1 $script} e] == 1} {
    puts "FAIL: group $name ABORTED -> $e : FAIL"
    puts $::errorInfo
    incr ::fail
  }
}
proc t_finish {} {
  global fail npass
  catch { rename ::exit {} ; rename ::t_real_exit ::exit }
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE, in the scratch folder
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch blk.sym] $t
set BLKTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
set OTHERTEXT "$head
C {devices/res} 100 0 0 0 {name=R7 value=7k}
C {devices/res} 300 0 0 0 {name=R9 value=9k}"
set THIRDTEXT "$head
C {devices/res} 100 0 0 0 {name=R8 value=8k}"
set TBTEXT "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 -30 0 0 {name=l3 lab=IN}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=la1 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=lb1 lab=0}"
set GSCH {v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
N 400 -300 500 -300 {lab=A}
C {devices/vsource} 600 -300 0 0 {name=V1 value=1}
C {devices/gnd} 510 -270 0 0 {name=GND1 lab=GND}
C {devices/lab_wire} 450 -330 0 0 {name=lA lab=A}
}
file mkdir [file join $scratch glib bench schematic]
set GB [file join $scratch glib bench schematic bench.sch]
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE glib [file join $scratch glib]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 0
set TB    [file join $scratch tb.sch]
set BLK   [file join $scratch blk.sch]
set OTHER [file join $scratch other.sch]
set THIRD [file join $scratch third.sch]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
  set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
  }
  return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
# the autosave files beside the cells, each with its size: what a Cancel must leave
proc baks {{dir {}}} {
  if {$dir eq {}} { set dir $::scratch }
  set out {}
  foreach f [lsort [glob -nocomplain -directory $dir -tails *~*]] {
    lappend out $f [file size [file join $dir $f]]
  }
  return $out
}
proc gbaks {} { set o {} ; foreach {f s} [baks [file dirname $::GB]] { lappend o $f } ; return $o }
proc saved_has {file nm} { return [regexp "name=$nm\\M" [rbin $file]] }
proc tabs {} { set o {} ; foreach w [xschem windows] { lappend o [file tail [lindex $w 4]] } ; return [lsort $o] }
proc one_window {} {
  foreach w [xschem windows] {
    set p [lindex $w 0]
    if {$p eq {.drw}} continue
    catch {xschem new_schematic switch $p {} 0}
    catch {xschem set_modify 0}
    catch {xschem new_schematic destroy $p {} 0}
  }
  catch {xschem new_schematic switch .drw {} 0}
}
proc fresh {} {
  one_window
  set guard 0
  while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
  xschem set_modify 0
  xschem clear force
  foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
  wfile $::TB $::TBTEXT ; wfile $::BLK $::BLKTEXT ; wfile $::OTHER $::OTHERTEXT ; wfile $::THIRD $::THIRDTEXT
  foreach f [list $::TB $::BLK $::OTHER $::THIRD] { file mtime $f [expr {[clock seconds] - 100}] }
  set ::autosave_backup 1
  set ::descend_readonly 0
  xschem load $::TB
  xschem unselect_all
  return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc down {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem descend ; xschem unselect_all ; return [at] }

# THE STAND-INS that record. Each question takes the next of ::ANSWERS; with none left: Cancel.
# `Ask Save` records {save cell level sheet first-sentence whole-text}; an answer `raise` makes
# it raise an error (an error in the middle of a Quit); ::DURING(n) is a script run while
# question number n is up.
set ::ASKED {} ; set ::ANSWERS {} ; set ::EXITS 0
proc t_next {} {
  if {![llength $::ANSWERS]} { return {} }
  set a [lindex $::ANSWERS 0] ; set ::ANSWERS [lrange $::ANSWERS 1 end]
  return $a
}
rename ::ask_save ::t_real_ask_save
proc ::t_standin_ask_save {{ask {save file?}} {cancel 1}} {
  set cell {} ; regexp {"([^"]*)"} $ask -> cell
  lappend ::ASKED [list save $cell [lindex [at] 0] [file tail [xschem get schname]] [lindex [split $ask \n] 0] $ask]
  set n [llength $::ASKED]
  if {[info exists ::DURING($n)]} { set s $::DURING($n) ; unset ::DURING($n) ; uplevel #0 $s }
  set a [t_next]
  if {$a eq {raise}} { error "the suite's stand-in for Ask Save raised" }
  return [expr {$a eq {cancel} ? {} : $a}]
}
proc ::ask_save {args} { return [::t_standin_ask_save {*}$args] }
# the real `Ask Save` for the time of a script
proc with_real_ask_save {script} {
  rename ::ask_save ::t_held_ask_save ; rename ::t_real_ask_save ::ask_save
  set rc [catch {uplevel 1 $script} r opts]
  rename ::ask_save ::t_real_ask_save ; rename ::t_held_ask_save ::ask_save
  return -options $opts $r
}
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::t_real_box }
proc ::tk_messageBox {args} {
  set m {} ; catch { set m [dict get $args -message] }
  lappend ::ASKED [list box [lindex [split $m :] 0]]
  set a [t_next]
  # the older box has OK and Cancel only: a No stands for its OK
  return [expr {$a eq {no} || $a eq {yes} || $a eq {ok} ? {ok} : {cancel}}]
}
rename ::exit ::t_real_exit
proc ::exit {args} { incr ::EXITS ; return }
set ::ALERTS {}
if {[llength [info commands ::alert_]]} { rename ::alert_ ::t_real_alert }
proc ::alert_ {args} { lappend ::ALERTS [string map [list \n { }] [lindex $args 0]] ; return }
# a door pressed with the answers its questions get: {what was asked, how often xschem ended}
proc press {answers script} {
  set ::ASKED {} ; set ::ANSWERS $answers ; set ::EXITS 0
  if {[catch {uplevel #0 $script} r]} { set ::ANSWERS {} ; return "RAISED:$r" }
  catch {update}
  set ::ANSWERS {}
  return [list $::ASKED $::EXITS]
}
# how often xschem ended. The suites of issues 2050 to 2054 read the end of xschem on a display
# only: without one quit_xschem's teardown asked Tk for a window and raised, until issue 2106
# (tests/headless/test_quit_without_display_2106.tcl reads the end there).
set END1 [expr {$GUI ? 1 : {no-display}}]
set END0 [expr {$GUI ? 0 : {no-display}}]
proc ended {r} { if {!$::GUI} { return no-display } ; return [lindex $r 1] }
proc kinds {} { set o {} ; foreach a $::ASKED { lappend o [lindex $a 0]:[lindex $a 1] } ; return $o }
proc firsts {} { set o {} ; foreach a $::ASKED { lappend o [lindex $a 4] } ; return $o }
proc wholes {} { set o {} ; foreach a $::ASKED { lappend o [string map [list \n { }] [lindex $a 5]] } ; return $o }

# the close button of the main window, pressed: the script of its delete request
set CLOSE {uplevel #0 [wm protocol . WM_DELETE_WINDOW]}

# what the Command window was told (the stand-in ends with `return`)
set ::CIW {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::t_real_ciw_echo }
proc ::ciw_echo {line {tag {}}} { lappend ::CIW $line ; catch {::t_real_ciw_echo $line $tag} ; return }

# ── THE BENCH WITH ASE-L SESSIONS THAT HAVE UNSAVED CHANGES (on a display) ───────────────
# s_setup n: the bench `glib/bench` in the one window, and n sessions on it, each unsaved; their
# keys in ::t_keys and their windows in ::t_tops, in the order Quit asks about them
set ::t_n 0 ; set ::t_keys {} ; set ::t_tops {} ; array set ::t_key {}
proc s_close_all {} {
  foreach k [array names ::t_key] { catch {ase::ui::close $::t_key($k)} }
  array unset ::t_key
  set ::t_keys {} ; set ::t_tops {}
  catch {update}
}
proc s_setup {{n 1}} {
  s_close_all
  one_window ; xschem set_modify 0 ; xschem clear force
  foreach f [glob -nocomplain -directory [file dirname $::GB] *~*] { file delete -force $f }
  foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
  wfile $::GB $::GSCH ; wfile $::OTHER $::OTHERTEXT
  xschem load $::GB ; update
  for {set i 0} {$i < $n} {incr i} {
    incr ::t_n
    set view ngspice_state$::t_n
    library_new_view glib bench $view $view
    set key [ase::session_key glib bench $view]
    ase::session_open $key [file normalize [xschem cellview_path glib/bench $view]]
    ase::open_state glib bench $view
    update
    set st [ase::session_state $key]
    dict set st rundir [file join $::scratch run_$view] ; dict set st analyses {{type op enabled 1}}
    ase::session_update $key $st
    set ::t_key($view) $key
    lappend ::t_keys $key ; lappend ::t_tops [ase::ui::window_for $key]
  }
  set ::t_k [lindex $::t_keys end] ; set ::t_top [lindex $::t_tops end]
  return $::t_keys
}
proc s_temp {key v} { set st [ase::session_state $key] ; dict set st temperature $v ; ase::session_update $key $st }
# THE POLL that answers the real boxes of the sessions. `Save State?` takes the next of
# ::STATEANS (yes, no, cancel; none left: cancel) and its words are recorded in ::t_words. Under
# the form `Save State` (it holds no grab) the script ::t_under is run once, as the user's
# hands; then OK in the form, unless ::t_formans says cancel or corner. ::t_atbox is a script
# run once while the first `Save State?` box is up, before it is answered.
set ::STATEANS {} ; set ::t_words {} ; set ::t_seen {} ; set ::t_under {} ; set ::t_atbox {}
set ::t_edited 0 ; set ::t_done 1 ; set ::t_busy 0 ; set ::t_formans ok
proc t_form_poll {gen t0} {
  if {$gen != $::t_gen} return
  foreach top $::t_tops {
    foreach b [list $top.askclose $top.saveas $top.confirm] {
      if {![winfo exists $b] || ![winfo ismapped $b]} continue
      if {![info exists ::t_sight] || $::t_sight ne $b} { set ::t_sight $b ; after 200 [list t_form_poll $gen $t0] ; return }
      unset ::t_sight
      switch -glob -- $b {
        *.askclose {
          if {$::t_atbox ne {}} { set s $::t_atbox ; set ::t_atbox {} ; uplevel #0 $s ; catch {update} }
          if {![winfo exists $b]} { break }
          lappend ::t_seen state?
          lappend ::t_words [string map [list \n { }] [$b.msg cget -text]]
          set a cancel
          if {[llength $::STATEANS]} { set a [lindex $::STATEANS 0] ; set ::STATEANS [lrange $::STATEANS 1 end] }
          if {$a eq {corner}} { destroy $b } else { $b.btns.$a invoke }
        }
        *.saveas {
          if {!$::t_edited} {
            set ::t_edited 1
            lappend ::t_seen "form:grab=[grab current]"
            uplevel #0 $::t_under ; catch {update}
          }
          if {$::t_busy} { break }
          if {![winfo exists $b]} { break }
          switch -- $::t_formans {
            cancel { lappend ::t_seen formcancel ; $b.btns.cancel invoke }
            corner { lappend ::t_seen formcorner ; destroy $b }
            default {
              lappend ::t_seen ok
              foreach k $::t_keys t $::t_tops { if {$t eq $top} { ase::ui::save_state_ok $k } }
            }
          }
        }
        *.confirm { lappend ::t_seen confirm ; $b.btns.proceed invoke }
      }
      after 80 [list t_form_poll $gen $t0]
      return
    }
  }
  if {[clock milliseconds] - $t0 < 25000 && !$::t_done} { after 80 [list t_form_poll $gen $t0] }
}
set ::t_gen 0
# a door pressed with the answers for `Ask Save` (the stand-in) and for `Save State?` (the real
# box), and what the hands do under the form
proc s_quit {answers stateans under {door quit_xschem} {formans ok}} {
  set ::t_seen {} ; set ::t_words {} ; set ::t_edited 0 ; set ::t_done 0 ; set ::t_under $under
  set ::t_formans $formans ; set ::STATEANS $stateans
  set ::ASKED {} ; set ::EXITS 0 ; set ::ANSWERS $answers
  catch {unset ::t_sight}
  incr ::t_gen
  after 80 [list t_form_poll $::t_gen [clock milliseconds]]
  set rc [catch {uplevel #0 $door} r] ; catch {update}
  set ::t_done 1 ; set ::ANSWERS {} ; set ::STATEANS {} ; set ::t_atbox {}
  incr ::t_gen
  return [expr {$rc == 1 ? "RAISED:$r" : {}}]
}

# ── A STAND-IN SIMULATOR FOR THE EDITOR'S OWN Simulate BUTTON (on a display) ─────────────
# it writes its process number, prints a line five times a second and writes a file at its end
proc r_setup {} {
  set ::PIDF [file join $::scratch simpid] ; set ::DONE [file join $::scratch edsim.done]
  set stub [file join $::scratch edsim.sh]
  wfile $stub "#!/bin/sh\necho \$\$ > \$1\nn=0\nwhile \[ \$n -lt 150 \]; do echo tick \$n; sleep 0.2; n=`expr \$n + 1`; done\necho done > \$2"
  file attributes $stub -permissions 0755
  set_sim_defaults
  set ::t_sim0 [array get ::sim spice,*]
  set ::sim(spice,default) 0
  set ::sim(spice,0,cmd) "$stub $::PIDF $::DONE"
  set ::sim(spice,0,fg) 0 ; set ::sim(spice,0,st) 0
  catch {xschem set netlist_type spice}
}
proc r_restore {} { catch {array set ::sim $::t_sim0} }
proc t_alive {pid} { expr {![catch {exec kill -0 $pid}]} }
proc t_until {script} {
  set t0 [clock milliseconds]
  while {![uplevel #0 $script] && [clock milliseconds] - $t0 < 15000} { update ; after 50 }
  return [uplevel #0 $script]
}
# the Simulate button, pressed; the process number the stand-in simulator wrote
proc t_run_start {} {
  file delete $::PIDF $::DONE
  simulate_from_button
  set t0 [clock milliseconds]
  while {![file exists $::PIDF] && [clock milliseconds] - $t0 < 15000} { update ; after 50 }
  while {[file exists $::PIDF] && [file size $::PIDF] == 0 && [clock milliseconds] - $t0 < 15000} { update ; after 50 }
  return [string trim [rbin $::PIDF]]
}
# the run of the current window ended as the Simulate button ends it, and waited for
proc t_run_end {pid} {
  foreach v [info vars ::tctx::*_simulate_id] { catch {kill_running_cmds [set $v] -15} }
  t_until [list expr "!\[t_alive $pid\]"]
  t_until {expr {![llength [simulate_runs_under_way]]}}
}
proc t_box {} { expr {[winfo exists .aserunquit] && [winfo ismapped .aserunquit]} }
proc t_box_words {} { string map [list \n { }] [.aserunquit.msg cget -text] }
