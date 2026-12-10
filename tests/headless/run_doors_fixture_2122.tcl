# The fixture of the suites of issues 2122 to 2125 (not a suite: it is sourced by
#   test_run_from_session_keeps_windows_2122.tcl   a run started in the ASE-L window
#   test_ciw_names_waveforms_window_2123.tcl       the line `window N activated:`
#   test_run_key_answers_busy_2124.tcl             the run key on a busy editor
#   test_run_key_log_line_2125.tcl                 the run key's line in the session log
# after each has set ::T_SCRATCH, its scratch folder's name, and sourced scratch.tcl).
#
# What it makes: a bench of one source (library `glib`, cell `bench`), one ASE-L
# session on it (state view ngspice_state1) with a stand-in simulator that can be
# HELD (while the file $SLOWRUN exists a run of the bench, or a point of a campaign,
# does not end) and that notes every deck it is handed in $TALLY; and the helpers
# the rows share. `t_windows` puts up the session window, the Command window and
# the schematic window (a display only).

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
## (each suite prints its own banner at its end: the fence over the registered suites,
## test_registered_banner_1626, reads the suite's own text for it)
set scratch [test_scratch $::T_SCRATCH]
set no_recent_files 1
set ::autosave_backup 0
set ::BG {}
proc ::bgerror {msg} { lappend ::BG $msg ; puts "BGERROR: $msg" }

proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
proc t_wr {path text {perm 0644}} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  file attributes $path -permissions $perm
  return $path
}
proc t_rd {path} {
  if {![file isfile $path]} { return {} }
  set f [::open $path r] ; set t [read $f] ; ::close $f
  return $t
}
## wait, with a bound, until `script` answers true (no fixed sleep is a deadline)
proc t_until {script {ms 20000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20 ; catch {update}
  }
  return 0
}
proc t_settle {ms} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} { catch {update} ; after 20 }
}

## ── THE STAND-IN SIMULATOR ────────────────────────────────────────────────────────
set BIN [file join $scratch bin]
file mkdir $BIN
set RAWF [file join $here data calc_fixture.raw]
set SLOWRUN [file join $scratch slowrun]
set TALLY [file join $scratch tally]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in *_ase.spice)
  echo "$deck" >> @TALLY@
  n=0
  while [ -f @SLOWRUN@ ] && [ $n -lt 900 ]; do sleep 0.1; n=`expr $n + 1`; done ;;
esac
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo G2122-STUB-RAN
exit 0
}
t_wr [file join $BIN g2sim] [string map [list @RAW@ $RAWF @SLOWRUN@ $SLOWRUN @TALLY@ $TALLY] $STUB] 0755
catch {ase::sim_register g2122 [file join $BIN g2sim]}
catch {ase::sim_select g2122}
## the decks the simulator was handed: {points of a campaign; ordinary runs of the bench}
proc t_tally {} {
  set p 0 ; set o 0
  foreach l [split [string trim [t_rd $::TALLY]] "\n"] {
    if {$l eq {}} { continue }
    if {[string match {*shard-*} $l]} { incr p } else { incr o }
  }
  return [list $p $o]
}
proc t_hold {} { t_wr $::SLOWRUN held }

## ── THE BENCH: one source between the nets LP and 0; one state of it ──────────────
set glib [file join $scratch glib]
file mkdir [file join $glib bench schematic]
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
t_wr [file join $glib bench schematic bench.sch] "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=LP}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\n"
## a second sheet, of no session (a window that stands on it is not on the bench)
file mkdir [file join $glib other schematic]
t_wr [file join $glib other schematic other.sch] "$head\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=X}\n"
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib $glib"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED
set SCH [file join $glib bench schematic bench.sch]
set OTHER [file join $glib other schematic other.sch]

proc t_session {view} {
  global scratch
  library_new_view glib bench $view ngspice_state1
  set p [xschem cellview_path glib/bench $view]
  if {$p eq {}} { error "fixture: state view $view did not resolve" }
  set k [ase::session_key glib bench $view]
  ase::session_open $k [file normalize $p]
  set rd [file join $scratch run_$view]
  file mkdir $rd
  set st [ase::session_state $k]
  dict set st rundir $rd
  dict set st analyses {{type op enabled 1} {type tran enabled 1 stop 10m step 100u}}
  dict set st sim_entry {name g2122}
  dict set st sweep {}
  dict set st variables {}
  dict set st outputs {{name lp expr lp plot 1 save 0}}
  dict set st measurements {}
  dict set st save_op_params 0
  ase::session_update $k $st
  return $k
}
set gkey [t_session ngspice_state1]
set RUND [file join $scratch run_ngspice_state1]
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { xschem load -gui $SCH ; update } else { xschem load $SCH }

proc t_running {} { return [expr {[ase::ui::run_busy $::gkey] ne {}}] }
## the run under way is let go and ends
proc t_release {} {
  catch {file delete $::SLOWRUN}
  set e [t_until {expr {![t_running]}} 90000]
  catch {update idletasks} ; catch {update}
  return $e
}
## what was said through ase::echo since `t_said_on` (a stand-in that passes each line on)
proc t_said_on {} {
  set ::T_SAID {}
  if {[llength [info commands ::ase::t_echo_real]]} { return }
  rename ::ase::echo ::ase::t_echo_real
  proc ::ase::echo {args} { lappend ::T_SAID [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ::ase::t_echo_real]} ; return 1 }
}
proc t_said_n {pat} {
  set n 0
  foreach l $::T_SAID { if {[string match $pat $l]} { incr n } }
  return $n
}
## the run key as the editor gets it: a KeyPress of `R` with Shift, Ctrl and Alt down
proc t_callkey {{win {}}} {
  if {$win eq {}} { set win [xschem get current_win_path] }
  xschem callback $win 2 400 300 82 0 0 13
}

## ── A DISPLAY ─────────────────────────────────────────────────────────────────────
## the window manager that is live, by its own word (the launcher's default is openbox)
proc t_wmname {} {
  set r {}
  catch {
    set id [exec sh -c {xprop -root _NET_SUPPORTING_WM_CHECK 2>/dev/null | sed 's/.*# //'}]
    set r [exec sh -c "xprop -id $id _NET_WM_NAME 2>/dev/null"]
    regexp {= "(.*)"} $r -> r
  }
  return $r
}
## the session window, the Command window and the schematic window, as a designer has
## them after Tools > Launch ASE-L: sets gtop, cv (the sheet's canvas), main, lw
proc t_windows {} {
  global gkey gtop cv main lw WM WMENV HAVEWM
  ase::open_state glib bench ngspice_state1
  update
  set gtop [ase::ui::window_for $gkey]
  if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
  catch {ase::ui::populate $gkey} ; catch {ase::ui::set_status $gkey idle} ; update
  if {![winfo exists .ciw.l.t]} { catch {ciw_create} }
  update
  if {![winfo exists .ciw]} { error "fixture: no Command window" }
  catch {wm deiconify .ciw} ; update
  t_until {winfo ismapped .ciw} 8000
  catch {ase::ui::design_window $gkey} ; update
  set cv [xschem get current_win_path]
  set main [winfo toplevel $cv]
  set lw $gtop.logwin
  set WM [t_wmname]
  set WMENV {}
  catch {set WMENV $::env(AUDIT_WM)}
  puts "say: the screen is [winfo screenwidth .]x[winfo screenheight .]; the window manager live is {$WM} (AUDIT_WM {$WMENV}; the launcher's default is openbox)"
  set HAVEWM [expr {$WM ne {}}]
  bind all <KeyPress-Shift_L> {+lappend ::t_got %W}
}
set ::t_px 60 ; set ::t_py 60
proc t_viewer {} { return [wviewer::window_for $::gkey] }
## the canvas of the session's Waveforms window (the editor's window path of it), or {}
proc t_viewer_cv {} {
  set r {}
  catch {set r [dict get $::wviewer::windows $::gkey win_path]}
  return $r
}
## a key as a hand types it: at the pointer's place, with a time. Tk hands a generated
## key to the widget that holds the keyboard, as the server does with a typed one.
set ::t_time 1000
proc t_key {k {state 0} {w {}}} {
  global cv
  if {$w eq {}} { set w $cv }
  lassign [winfo pointerxy .] X Y
  set x [expr {$X - [winfo rootx $w]}] ; set y [expr {$Y - [winfo rooty $w]}]
  incr ::t_time 400
  event generate $w <KeyPress> -keysym $k -state $state -x $x -y $y -rootx $X -rooty $Y -time $::t_time
  update
  incr ::t_time 60
  event generate $w <KeyRelease> -keysym $k -state $state -x $x -y $y -rootx $X -rooty $Y -time $::t_time
  update
}
## Ctrl+Alt+Shift+R
proc t_runkey {} { t_key R 13 }
## how many lines of the Command window hold `what`
proc t_count {what} {
  set n 0
  foreach l [split [.ciw.l.t get 1.0 end] "\n"] { if {[string first $what $l] >= 0} { incr n } }
  return $n
}
## a plain key that does nothing anywhere (the left Shift key), typed with the keyboard
## where it is: the toplevel it landed in
set ::t_got {}
proc t_lands {{w {}}} {
  set ::t_got {}
  t_key Shift_L 0 $w
  t_settle 100
  if {![llength $::t_got]} { return {} }
  return [winfo toplevel [lindex $::t_got 0]]
}
## the product's watch of issue 2121 has ended (bounded)
proc t_watch_over {} {
  if {[info exists ::ase::ui::kbdwatch]} {
    t_settle 120
    t_until {expr {!$::ase::ui::kbdback}} 8000
    t_settle 250
  } else {
    t_settle 1800
  }
}
## the toplevel of the widget of this program that holds the keyboard ({}: none)
proc t_kbd_top {} {
  set f {}
  catch {set f [focus -displayof .]}
  if {$f eq {}} { return {} }
  return [winfo toplevel $f]
}
proc t_on_sheet {} { global cv ; return [expr {[focus -displayof $cv] eq $cv}] }
proc t_status {} { return [$::gtop.status.stat cget -text] }
## 1 when window `a` is above window `b` (asked with a bound: a window that is being put
## on the screen again is in no stacking order for a moment)
proc t_above1 {a b} {
  if {[catch {wm stackorder $a isabove $b} r]} { return 0 }
  return $r
}
proc t_above {a b} {
  t_until [list t_above1 $a $b] 3000
  return [t_above1 $a $b]
}
## the pointer put on the sheet, the sheet's window in front with the keyboard on the sheet
proc t_sheet_front {} {
  global cv main
  raise $main ; update
  catch {event generate $cv <Motion> -warp 1 -x $::t_px -y $::t_py} ; update
  catch {focus -force $cv} ; update
  t_until [list expr "\[focus -displayof $cv\] eq {$cv}"] 15000
  return [expr {[focus -displayof $cv] eq $cv}]
}
