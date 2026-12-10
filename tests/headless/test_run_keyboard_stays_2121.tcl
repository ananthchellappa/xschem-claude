## test_run_keyboard_stays_2121.tcl -- issue 2121: after a run key the keyboard stays where
## it was, at the start of the run and at its end.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_run_keyboard_stays_2121
##
## WHAT THE USER MET (look N of the tenth round). The run key (Ctrl+Alt+Shift+R) pressed
## on the sheet, the pointer left where it was. A press that has to MAKE the Simulation
## Log window (the first of a session, or after that window was closed): the window
## manager gives the new window the keyboard. And at the end of every run that plots the
## Waveforms window is brought forward and has the keyboard. The keys typed next for the
## sheet (Delete, f, q, the run key once more) did nothing.
##
## THE USER'S CHOICE (9 December 2026, the card's option `both`): "the keyboard goes back
## to where it was after the log window is made, and a finished run's plot leaves it
## where it was". Both windows come forward as before; only the keyboard stays.
##
## THE ROWS read what the NEXT KEY did (the run key once more is answered in the Command
## window; Ctrl-a selects in the sheet; a plain key lands in the window that had the
## keyboard), with Tk's own word for the keyboard's place (`focus -displayof`) beside it.
## Keys are typed as a hand types them: at the pointer's place, with a time. Tk hands a
## generated key to the widget that holds the keyboard, as the server does with a typed
## one. Which window a window manager gives the keyboard to is its own choice: the rows
## say which one was live (`say:` lines; the launcher's is openbox), and row W1 reads the
## window manager's own word (`_NET_ACTIVE_WINDOW`) where `xprop` is there.
##
## The simulator is stood in for: it holds for as long as the file `slowrun` is there,
## then writes a canned result with a transient, so the run plots; with the file
## `failrun` there it fails. No simulator is started.
##
## RED FIRST, on the code before the repair (this suite run with the source folder of that
## code as XSCHEM_SHAREDIR, at 1920x1080 and at 1366x768, the same rows at both): N1 (the
## watch took no window list), K1 (the first run key: the keyboard was on the Simulation
## Log window, the run key once more was not answered, Ctrl-a selected nothing), K3 (the
## end of a run that plots into a Waveforms window that is up: the keyboard on that
## window), K4 (the log window closed and made again), K15 (the log window minimized and
## put back), K5 (the session window minimized), K6 (a run from the session window's
## menu: the keyboard went to the log window, then to the Waveforms window), K7 (the
## keyboard on the Command window's line, on a form, when the run ends: it went to the
## Waveforms window), K13 (the pointer in no sheet), K8 (a run that fails, the log window
## made anew), K10 and K16 (the watch took no window list), K11 (a run that ends at
## once), K12 (two session windows), W1 (the window manager's active window). K11 and
## K16 were also seen red with a control copy of the repaired source in which a second
## call does not join the watch that goes on: after a run that ends at once the keyboard
## was not on the sheet, three times of three.
## K17 (a new log window put over the pointer, and the pointer then moved by one pixel),
## K18 (the window manager hands the keyboard over late, the pointer still or moved by
## one pixel), K20 (a second run key joins the watch: the pointer's place is the join's)
## and K22 (the runs of a bench's two session windows end together) are red before as
## well. K17, K18 and K20 were RED ON THE SECOND CUT too (that source folder kept): there
## a pointer that had moved at all and stood in the window left the keyboard on it.
## GUARDS, green before too: T1, K2 (the plot that MAKES the Waveforms window left the
## keyboard on the sheet before the repair as well, at both sizes; in the user's form the
## saved state brings that window up before the first run, so every plot there finds it
## up: rows K3 and after), K9 (a run that does not plot starts no watch: a
## window the user then puts the keyboard on keeps it), Z1.
## K14 (a click on the plot right after it came up keeps the keyboard there) is green
## before and was RED ON THE FIRST CUT of this issue (that source folder kept): the watch
## took the keyboard back from the window the user had gone to.
## K19 (a click on the plot with the pointer NOT moved keeps the keyboard there) is green
## before and was RED ON THE SECOND CUT: only a pointer that had moved counted there.
## K24 (a turn of the wheel on the log window's text is no click), K25 (a temperature
## typed into the Temp entry and not confirmed, then the strip's `N&>` and `>`) and K27
## (a text that entry refuses) were RED ON THE BUILD BEFORE THE LAST PASS (that source
## folder kept: the wheel counted as a click; the entry's text was taken after the deck
## was written). K23 (a left click on the log window's text keeps the keyboard there)
## and K26 (the typed figure, then the sheet clicked and the run key) are guards, green
## there too.
## Rows K* need windows, a pointer and a window manager: with no display, or on a display
## with no window manager (`AUDIT_WM=none`), the suite prints one `skip:` line for them
## that says which. K5 and K15 need a window manager that minimizes a window.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch runkbdstays2121]
catch {test_sim_registry_isolate}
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

if {[catch {

## ── THE STAND-IN SIMULATOR ────────────────────────────────────────────────────────
set BIN [file join $scratch bin]
file mkdir $BIN
set RAWF [file join $here data calc_fixture.raw]
set SLOWRUN [file join $scratch slowrun]
set FAILRUN [file join $scratch failrun]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in */bench_ase.spice)
  n=0
  while [ -f @SLOWRUN@ ] && [ $n -lt 1200 ]; do sleep 0.1; n=`expr $n + 1`; done
  if [ -f @FAILRUN@ ]; then echo RK2121-STUB-FAILED; exit 3; fi ;;
esac
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo RK2121-STUB-RAN
exit 0
}
t_wr [file join $BIN rksim] [string map [list @RAW@ $RAWF @SLOWRUN@ $SLOWRUN @FAILRUN@ $FAILRUN] $STUB] 0755
catch {ase::sim_register rk2121 [file join $BIN rksim]}
catch {ase::sim_select rk2121}

## ── THE BENCH: one source between the nets LP and 0; two states of it ─────────────
set glib [file join $scratch glib]
file mkdir [file join $glib bench schematic]
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
t_wr [file join $glib bench schematic bench.sch] "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=LP}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\n"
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
set NOBJ 3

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
  dict set st sim_entry {name rk2121}
  dict set st sweep {}
  dict set st variables {}
  dict set st outputs {{name lp expr lp plot 1 save 0}}
  dict set st measurements {}
  dict set st save_op_params 0
  ase::session_update $k $st
  return $k
}
set gkey [t_session ngspice_state1]
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { xschem load -gui $SCH ; update } else { xschem load $SCH }

## ── N1: nothing of it needs a display (both arms) ────────────────────────────────
set n1 [list [t_ans ase::ui::kbd_back {}] [t_ans ase::ui::kbd_back {} {} 0 0 [list {}]] \
             [t_ans set ::ase::ui::kbdback] [t_ans set ::ase::ui::plotfront]]
check "N1 the watch asked with no widget to give the keyboard back to (and, without a\
 display, with no window at all): it answers 0, no watch goes on, and no plot is noted\
 as having brought a window forward" $n1 {0 0 0 0}

## ── T1: the two doors are the only ones (both arms) ──────────────────────────────
## Which procs make the Simulation Log window, start a run in the session window and
## plot a finished run: a campaign and Re-run Point pass none of them (they make no
## Simulation Log window and plot nothing at their end), so the watch has no door there.
## A proc that starts to call one of them is a new door: it is named here, and gets the
## watch or a reason.
proc t_callers {name} {
  set o {}
  foreach p [lsort [concat [info procs ::ase::ui::*] [info procs ::ase::*] [info procs ::wviewer::*]]] {
    set b [regsub -all -line {;\s*#.*$} [regsub -all -line {^\s*#.*$} [info body $p] {}] {}]
    if {[regexp "(^|\[^:\[:alnum:\]_\])(::)?[string map {: \\:} $name]($|\[^\[:alnum:\]_\])" $b]} { lappend o $p }
  }
  return $o
}
check "T1 (WHEN THIS FAILS: a proc began to call one of the four; name it in this row's\
 list, and give the new door the watch, ase::ui::kbd_back, or a reason) the doors of the\
 two windows: the Simulation Log window is made by a run's start\
 and by Simulation > Log alone; a run's start is Netlist and Run's and Run's alone; the\
 plot of a finished run is asked by the run's end alone, and it alone asks for the plot\
 as a run's (the procs that call ase::ui::log_open; ase::ui::run_started;\
 ase::ui::auto_plot_idle; ase::ui::auto_plot)" \
  [list [t_callers ase::ui::log_open] [t_callers ase::ui::run_started] [t_callers ase::ui::auto_plot_idle] [t_callers ase::ui::auto_plot]] \
  [list {::ase::ui::run_started ::ase::ui::show_log} {::ase::ui::do_run ::ase::ui::do_run_existing} \
        {::ase::ui::run_finished} {::ase::ui::auto_plot_idle ::ase::ui::plot_outputs}]

## ── J1, J2: THE JOIN OF THE ELEVENTH ROUND (J_VIEW; both arms) ───────────────────
## J1: the closing reader's four points for the merge with items P and R, which change
## src/wave_viewer.tcl (R notes the strip worked on INSIDE the two procs): the two
## commands the watch traces exist under these names; the first argument of each is the
## plot's canvas; the canvas's bindings call them first, with %W; and nothing else calls
## them (they are called for a press of a button and for nothing else).
set jsb [info body ::wviewer::strip_bindings]
check "J1 (the merged viewer) the two procs the keyboard's watch sees a click on the plot by:\
 both exist; the first argument of each is the canvas (`W`); the canvas's <ButtonPress-1>\
 script begins with the call of wviewer::strip_drag_press with %W, and <ButtonPress-3>,\
 <ButtonRelease-3> and <Double-Button-3> each call wviewer::btn3_filter with %W; the\
 bindings and the watch's own seam are the only procs that name them" \
  [list [llength [info commands ::wviewer::strip_drag_press]] [llength [info commands ::wviewer::btn3_filter]] \
        [lindex [info args ::wviewer::strip_drag_press] 0] [lindex [info args ::wviewer::btn3_filter] 0] \
        [regexp {bind \$wp <ButtonPress-1> \{\s*if \{!\[wviewer::strip_drag_press %W %x %y %s\]\}} $jsb] \
        [regexp -all -line {^\s*bind \$wp <(?:ButtonPress-3|ButtonRelease-3|Double-Button-3)>\s+\{wviewer::btn3_filter %W } $jsb] \
        [t_callers wviewer::strip_drag_press] [t_callers wviewer::btn3_filter]] \
  [list 1 1 W W 1 3 {::ase::ui::kbd_click_seams ::wviewer::strip_bindings} {::ase::ui::kbd_click_seams ::wviewer::strip_bindings}]
## J2: items P (issues 2137 to 2140) and T (issue 2147) changed ase::ui::auto_plot around
## this item's two lines. The merged proc asks for the Waveforms window ONCE, notes right
## after that call that it was brought forward (so that ase::ui::auto_plot_idle starts the
## watch), and notes it nowhere else; T's two plots that are not made and P's plot with no
## row to draw return BEFORE that call (no window moved, no watch), P's step of a plot
## under Replace is read after it.
set jap [regsub -all -line {;\s*#.*$} [regsub -all -line {^\s*#.*$} [info body ::ase::ui::auto_plot] {}] {}]
set jcall {if {![wviewer::open $key]} { return }}
set jopen [string first $jcall $jap]
set jafter [string trim [string range $jap [expr {$jopen + [string length $jcall]}] end]]
check "J2 (the merged plot of a run) ase::ui::auto_plot asks for the Waveforms window once;\
 the two statements right after that call are `variable plotfront` and `set plotfront 1`,\
 and it is set nowhere else in the proc; the sentence of a run with no waveform, the rule\
 of a noise run and the mark of a plot with no row all stand BEFORE the call, the analysis\
 in view for the step of a plot under Replace is read AFTER it" \
  [list [regexp -all {wviewer::open \$key} $jap] [expr {$jopen >= 0}] [regexp {^variable plotfront\s*\n\s*set plotfront 1\s*\n} $jafter] \
        [regexp -all {set plotfront} $jap] \
        [expr {[string first {ase::ui::noplace_line} $jap] >= 0 && [string first {ase::ui::noplace_line} $jap] < $jopen}] \
        [expr {[string first {ase::ui::plot_shown} $jap] >= 0 && [string first {ase::ui::plot_shown} $jap] < $jopen}] \
        [expr {[string first {ase::ui::nowave_note $key 1} $jap] >= 0 && [string first {ase::ui::nowave_note $key 1} $jap] < $jopen}] \
        [expr {[string first {set was2140 {}} $jap] > $jopen}]] \
  {1 1 1 1 1 1 1 1}

if {!$HAVEX} {
  ## the run's own doors without a display: a run that starts and ends raises nothing
  set r [t_ans ase::ui::do_run $gkey]
  set ended [t_until {expr {[ase::ui::run_busy $::gkey] eq {}}} 60000]
  t_settle 300
  set raws [llength [glob -nocomplain -directory [file join $scratch run_ngspice_state1] *.raw]]
  check "N2 without a display Netlist and Run of the session starts and ends as before: no\
 error from the door, the run ended and wrote its result, no background error (the door\
 raised; the run ended; result files in the run directory; background errors)" \
    [list [string match RAISED:* $r] $ended [expr {$raws > 0}] [llength $::BG]] {0 1 1 0}
  puts "skip: K1 K2 K3 K4 K5 K6 K7 K8 K9 K10 K11 K12 K13 K14 K15 K16 K17 K18 K19 K20 K22 K23 K24 K25 K26 K27 W1 the keyboard, the Simulation Log and the Waveforms window on a display (no DISPLAY)"
} else {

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
## the X window the window manager calls active
proc t_wm_active {} {
  set id {}
  catch {set id [exec sh -c {xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | sed 's/.*# //'}]}
  return [string trim $id]
}
## 1 when that window is `top`'s: its own, its frame, or the window that carries its title
proc t_wm_active_is {top} {
  set id [t_wm_active]
  if {![string match 0x* $id]} { return ? }
  set want [wm frame $top]
  foreach w [list $want [winfo id $top]] { if {[expr {$w}] == [expr {$id}]} { return 1 } }
  ## the window manager names the client window Tk wraps the toplevel in
  set r 0
  catch {
    set nm [exec sh -c "xprop -id $id WM_NAME 2>/dev/null"]
    if {[regexp {= "(.*)"} $nm -> nm] && $nm eq [wm title $top]} { set r 1 }
  }
  return $r
}
set WM [t_wmname]
set WMENV {}
catch {set WMENV $::env(AUDIT_WM)}
puts "say: the screen is [winfo screenwidth .]x[winfo screenheight .]; the window manager live is {$WM} (AUDIT_WM {$WMENV}; the launcher's default is openbox)"

## the pointer put on the sheet, the sheet's window in front with the keyboard on the
## sheet: as the designer who presses a key on it has it
## (THE POINTER'S PLACE. Between the canvases of xschem the pointer decides which window a
## key acts on: a Waveforms window that is put on the screen under a pointer at rest gets
## the keys typed next, whichever window has the keyboard, before this issue and after it.
## So the pointer rests on a place of the sheet that the Waveforms window does not cover,
## once that window is there: t_free_spot. Row K2, where the window is made, reads what
## the pointer is over after the plot.)
set ::t_px 60 ; set ::t_py 60
## a place inside widget `w` that the Waveforms window does not cover (its frame included):
## {x y} in `w`, or {} when there is none
proc t_spot {w} {
  set W [winfo width $w] ; set H [winfo height $w]
  set v [t_viewer]
  foreach {fx fy} {0.05 0.08 0.95 0.08 0.05 0.92 0.95 0.92 0.5 0.08 0.05 0.5 0.95 0.5 0.5 0.92} {
    set x [expr {int($W * $fx)}] ; set y [expr {int($H * $fy)}]
    set X [expr {[winfo rootx $w] + $x}] ; set Y [expr {[winfo rooty $w] + $y}]
    if {$v ne {} && [winfo exists $v]
        && $X >= [winfo rootx $v] - 40 && $X <= [winfo rootx $v] + [winfo width $v] + 40
        && $Y >= [winfo rooty $v] - 60 && $Y <= [winfo rooty $v] + [winfo height $v] + 40} { continue }
    return [list $x $y]
  }
  return {}
}
proc t_free_spot {} {
  global cv
  set p [t_spot $cv]
  if {![llength $p]} { return 0 }
  lassign $p ::t_px ::t_py
  return 1
}
## a place of the sheet that window `w` covers where it stands (the middle of what it
## covers): {x y} on the canvas, or {} when it covers none of the sheet
proc t_under {w} {
  global cv
  if {$w eq {} || ![winfo exists $w]} { return {} }
  set ax [expr {max([winfo rootx $cv], [winfo rootx $w]) + 30}]
  set ay [expr {max([winfo rooty $cv], [winfo rooty $w]) + 30}]
  set bx [expr {min([winfo rootx $cv] + [winfo width $cv], [winfo rootx $w] + [winfo width $w]) - 30}]
  set by [expr {min([winfo rooty $cv] + [winfo height $cv], [winfo rooty $w] + [winfo height $w]) - 30}]
  if {$bx <= $ax || $by <= $ay} { return {} }
  return [list [expr {($ax + $bx) / 2 - [winfo rootx $cv]}] [expr {($ay + $by) / 2 - [winfo rooty $cv]}]]
}
## the pointer moved by ONE pixel, as a hand that leaves the mouse moves it
proc t_tremble {} {
  global cv
  lassign [winfo pointerxy .] X Y
  catch {event generate $cv <Motion> -warp 1 -x [expr {$X - [winfo rootx $cv] + 1}] -y [expr {$Y - [winfo rooty $cv]}]}
  update
}
proc t_geo {w} {
  if {$w eq {} || ![winfo exists $w]} { return - }
  return "[winfo width $w]x[winfo height $w]+[winfo rootx $w]+[winfo rooty $w]"
}
proc t_sheet_front {} {
  global cv main
  raise $main ; update
  catch {event generate $cv <Motion> -warp 1 -x $::t_px -y $::t_py} ; update
  catch {focus -force $cv} ; update
  t_until [list expr "\[focus -displayof $cv\] eq {$cv}"] 15000
  t_until [list expr "\[winfo containing {*}\[winfo pointerxy .\]\] eq {$cv}"] 5000
  return [list [expr {[focus -displayof $cv] eq $cv}] [expr {[winfo containing {*}[winfo pointerxy .]] eq $cv}]]
}
## a key as a hand types it: at the pointer's place, with a time
set ::t_time 1000
proc t_key {k {state 0}} {
  global cv
  lassign [winfo pointerxy .] X Y
  set x [expr {$X - [winfo rootx $cv]}] ; set y [expr {$Y - [winfo rooty $cv]}]
  incr ::t_time 400
  event generate $cv <KeyPress> -keysym $k -state $state -x $x -y $y -rootx $X -rooty $Y -time $::t_time
  update
  incr ::t_time 60
  event generate $cv <KeyRelease> -keysym $k -state $state -x $x -y $y -rootx $X -rooty $Y -time $::t_time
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
set BUSY {a simulation is already running for}
## the run key once more while a run is under way: 1 when the Command window answers it
proc t_again {} {
  global BUSY
  set ::t_c0 [t_count $BUSY]
  t_runkey
  return [t_until [list expr "\[t_count {$BUSY}\] > \$::t_c0"] 4000]
}
## Ctrl-a typed, then what the SHEET has selected (read in the sheet's own window)
proc t_ctrla {} {
  global cv
  t_key a 4
  t_settle 150
  catch {xschem new_schematic switch $cv}
  set n [xschem get lastsel]
  catch {xschem unselect_all}
  return $n
}
## a plain key that does nothing anywhere (the left Shift key): the toplevel it landed in
set ::t_got {}
bind all <KeyPress-Shift_L> {+lappend ::t_got %W}
proc t_lands {} {
  set ::t_got {}
  t_key Shift_L
  t_settle 100
  if {![llength $::t_got]} { return {} }
  return [winfo toplevel [lindex $::t_got 0]]
}
## the product's watch has ended (bounded); on code with no such watch, the time a window
## manager takes to hand the keyboard to a window that came up
proc t_watch_over {} {
  if {[info exists ::ase::ui::kbdwatch]} {
    t_settle 120
    t_until {expr {!$::ase::ui::kbdback}} 8000
    t_settle 250
  } else {
    t_settle 1800
  }
}
## how often the product's watch gave the keyboard back since this was last asked (told
## in the `say:` lines: the window manager's hand-overs, which no row counts)
set ::t_gmax 0
catch {trace add execution ::ase::ui::kbd_back leave {apply {{cmd code res op} {
  if {[string is integer -strict $res] && $res > $::t_gmax} { set ::t_gmax $res }
}}}}
proc t_gave {} { set g $::t_gmax ; set ::t_gmax 0 ; return $g }
proc t_kbd_top {} {
  set f {}
  catch {set f [focus -displayof .]}
  if {$f eq {}} { return {} }
  return [winfo toplevel $f]
}
proc t_on_sheet {} { global cv ; return [expr {[focus -displayof $cv] eq $cv}] }
proc t_running {} { return [expr {[ase::ui::run_busy $::gkey] ne {}}] }
proc t_viewer {} { return [wviewer::window_for $::gkey] }
## the run under way is let go and ends; its plot (when it plots) has been made
proc t_release {} {
  catch {file delete $::SLOWRUN}
  set e [t_until {expr {![t_running]}} 90000]
  catch {update idletasks} ; update
  return $e
}
## the held run ends and plots; the watch of that plot has started and is over
proc t_end {} {
  set e [t_release]
  t_until {expr {$::ase::ui::kbdback || ![info exists ::ase::ui::kbdwatch]}} 3000
  t_watch_over
  return $e
}
proc t_log_gone {} {
  global lw
  catch {destroy $lw} ; update
  t_until [list expr "!\[winfo exists $lw\]"] 3000
  return [expr {![winfo exists $lw]}]
}
proc t_status {} { return [$::gtop.status.stat cget -text] }
## 1 when window `a` is above window `b` (a window that is being put on the screen again
## is in no stacking order for a moment: asked with a bound)
proc t_above1 {a b} {
  if {[catch {wm stackorder $a isabove $b} r]} { return 0 }
  return $r
}
proc t_above {a b} {
  t_until [list t_above1 $a $b] 5000
  return [t_above1 $a $b]
}

## a window manager is there when it says its name (read with `xprop`), or when it
## minimizes a window that asks for it (with none, the request does nothing)
set HAVEWM [expr {$WM ne {}}]
if {!$HAVEWM} {
  catch {destroy .t2121wm}
  toplevel .t2121wm ; update
  t_until {winfo ismapped .t2121wm} 3000
  catch {wm iconify .t2121wm} ; update
  set HAVEWM [t_until {expr {[wm state .t2121wm] eq {iconic}}} 2000]
  catch {destroy .t2121wm} ; update
}
set front [t_sheet_front]
if {!$HAVEWM} {
  puts "skip: K1 K2 K3 K4 K5 K6 K7 K8 K9 K10 K11 K12 K13 K14 K15 K16 K17 K18 K19 K20 K22 K23 K24 K25 K26 K27 W1 no window manager on this display (AUDIT_WM {$WMENV}): which window gets the keyboard when a window comes up is a window manager's doing, and these rows need one (the launcher's default is openbox)"
} elseif {$front ne {1 1}} {
  puts "skip: K1 K2 K3 K4 K5 K6 K7 K8 K9 K10 K11 K12 K13 K14 K15 K16 K17 K18 K19 K20 K22 K23 K24 K25 K26 K27 W1 the sheet did not get the keyboard and the pointer on this display ($front)"
} else {

## ── K1: THE CARD'S FIRST HALF. The first run key of the session ───────────────────
t_wr $SLOWRUN held
set had [list [winfo exists $lw] [expr {[t_viewer] ne {}}]]
t_runkey
set live [t_until {t_running} 60000]
if {!$live} { error "fixture: the run key did not start the stand-in's run" }
set up [t_until [list expr "\[winfo exists $lw\] && \[winfo ismapped $lw\]"] 15000]
t_watch_over
set k1 [list $had $up [t_above $lw $main] [t_on_sheet] [expr {[t_lands] eq $main}] [t_again] [t_ctrla] [t_running]]
puts "say: K1 the first run key, {log window there before; Waveforms window there before} $had -> log window up $up, above the schematic window [lindex $k1 2], keyboard on the sheet [lindex $k1 3], a plain key lands in the schematic window [lindex $k1 4], the run key once more answered [lindex $k1 5], Ctrl-a selected [lindex $k1 6]; status {[t_status]}; given back [t_gave] time(s); window manager {$WM}"
check "K1 the first run key of a session, typed on the sheet with the pointer left there\
 (no Simulation Log window yet): the Simulation Log window comes up over the schematic\
 window as before, and the keyboard is on the sheet: a plain key lands in the schematic\
 window, the run key once more is answered in the Command window, Ctrl-a selects the\
 sheet's objects; the run goes on" \
  $k1 [list {0 0} 1 1 1 1 1 $NOBJ 1]

## ── K2: THE SECOND HALF. The run ends and plots (the Waveforms window is made) ────
t_sheet_front
set ended [t_release]
set vup [t_until {expr {[t_viewer] ne {} && [winfo ismapped [t_viewer]]}} 30000]
t_watch_over
set vtop [t_viewer]
if {$vtop eq {}} { error "fixture: the run did not plot: no Waveforms window (status {[t_status]})" }
set ntr 0
catch {foreach G [dict get [wviewer::layout_for $gkey] graphs] { incr ntr [llength [wviewer::dget $G traces {}]] }}
set ed2 [xschem get current_win_path]
set over2 {}
catch {set over2 [winfo containing {*}[winfo pointerxy .]]}
set kb2 [t_on_sheet]
if {$over2 eq "$vtop.drw"} {
  ## the new Waveforms window came up under the pointer: the keys typed next are that
  ## window's by the pointer's rule, as before; the keyboard's place is what is read
  set nx2 [list - - -]
  puts "say: K2 the Waveforms window came up UNDER the pointer on this screen: the next keys are that window's by the pointer's rule; the row reads the keyboard's place alone"
} else {
  set nx2 [list [expr {[t_lands] eq $main}] [t_ctrla] [expr {$ed2 eq $cv}]]
}
set k2 [list $ended $vup [expr {$ntr > 0}] [t_above $vtop $main] $kb2 $nx2]
puts "say: K2 the end of the run -> ended $ended, Waveforms window up $vup with $ntr trace(s), above the schematic window [lindex $k2 3], keyboard on the sheet $kb2, {a plain key lands in the schematic window; Ctrl-a selected; the editor on the sheet} $nx2 (the editor on $ed2, the pointer over $over2); status {[t_status]}; given back [t_gave] time(s); windows: schematic [t_geo $main], Waveforms [t_geo $vtop], log [t_geo $lw], session [t_geo $gtop], pointer [winfo pointerxy .]; window manager {$WM}"
check "K2 (a guard: green before the repair too, where the plot MAKES the Waveforms\
 window) that run ends and plots: the Waveforms window comes up over the schematic window\
 with the row's waveform, as before, and the keyboard is on the sheet: a plain key lands\
 in the schematic window and Ctrl-a selects the sheet's objects; the editor is on the\
 sheet (the pointer rests there, issue 2081)" \
  $k2 [list 1 1 1 1 1 [expr {$over2 eq "$vtop.drw" ? [list - - -] : [list 1 $NOBJ 1]}]]
## from here on the pointer rests where the Waveforms window does not come
if {![t_free_spot]} {
  catch {wm geometry $vtop 520x360+[expr {[winfo screenwidth .] - 560}]+[expr {[winfo screenheight .] - 440}]} ; update
  t_settle 400
  if {![t_free_spot]} { puts "say: no place of the sheet is clear of the Waveforms window on this screen (schematic [t_geo $main], Waveforms [t_geo $vtop])" }
}
puts "say: the pointer's place on the sheet from here on: canvas $::t_px,$::t_py"

## ── K3: a later press: both windows are up ────────────────────────────────────────
t_sheet_front
t_wr $SLOWRUN held
t_runkey
set live [t_until {t_running} 60000]
t_watch_over
set d3 [list $live [t_on_sheet] [t_again]]
t_sheet_front
set ended [t_end]
set k3 [list $d3 $ended [t_above $vtop $main] [t_on_sheet] [expr {[t_lands] eq $main}] [t_ctrla]]
puts "say: K3 a later press -> during {started; keyboard on the sheet; the key once more answered} $d3; after the end: Waveforms window above [lindex $k3 2], keyboard on the sheet [lindex $k3 3], a plain key in the schematic window [lindex $k3 4], Ctrl-a selected [lindex $k3 5]; given back [t_gave] time(s); window manager {$WM}"
check "K3 a later run key, the Simulation Log and the Waveforms window both up: during the\
 run the keyboard is on the sheet (as before) and the key once more is answered; at the\
 end the Waveforms window is put over the schematic window again and the keyboard is on\
 the sheet: a plain key lands in the schematic window, Ctrl-a selects" \
  $k3 [list {1 1 1} 1 1 1 1 $NOBJ]

## ── K4: the Simulation Log window closed by the user, then the key ────────────────
set gone [t_log_gone]
t_sheet_front
t_wr $SLOWRUN held
t_runkey
set live [t_until {t_running} 60000]
set up [t_until [list expr "\[winfo exists $lw\] && \[winfo ismapped $lw\]"] 15000]
t_watch_over
set k4 [list $gone $live $up [t_on_sheet] [t_again] [t_ctrla]]
check "K4 the Simulation Log window closed by the user, then the run key: the window is\
 made again and the keyboard is on the sheet: the key once more is answered, Ctrl-a\
 selects (the window was gone; the run started; the window is up; keyboard on the sheet;\
 answered; selected)" \
  $k4 [list 1 1 1 1 1 $NOBJ]
t_end

## ── K15: the Simulation Log window minimized by the user, then the key ────────────
## (a run's start puts it back on the screen: the same hand-over as a window made anew)
catch {wm iconify $lw} ; update
set min15 [t_until [list expr "\[winfo exists $lw\] && \[wm state $lw\] eq {iconic}"] 5000]
if {!$min15} {
  puts "skip: K15 this display has no window manager that minimizes a window (window manager {$WM})"
} else {
  t_sheet_front
  t_wr $SLOWRUN held
  t_runkey
  set live [t_until {t_running} 60000]
  set up [t_until [list expr "\[winfo exists $lw\] && \[winfo ismapped $lw\]"] 15000]
  t_watch_over
  set k15 [list $live $up [t_on_sheet] [t_again] [t_ctrla]]
  puts "say: K15 the log window minimized, the run key -> {started; the log window on the screen again; keyboard on the sheet; answered; selected} $k15; given back [t_gave] time(s); window manager {$WM}"
  check "K15 the Simulation Log window minimized by the user, then the run key: the window is\
 put back on the screen and the keyboard is on the sheet: the key once more is answered,\
 Ctrl-a selects" \
    $k15 [list 1 1 1 1 $NOBJ]
  t_end
}

## ── K5: the session window minimized ──────────────────────────────────────────────
t_log_gone
wm iconify $gtop ; update
set min [t_until [list expr "\[wm state $gtop\] eq {iconic}"] 5000]
if {!$min} {
  puts "skip: K5 this display has no window manager that minimizes a window (window manager {$WM})"
  wm deiconify $gtop ; update
} else {
  t_sheet_front
  t_wr $SLOWRUN held
  t_runkey
  set live [t_until {t_running} 60000]
  set up [t_until [list expr "\[winfo exists $lw\] && \[winfo ismapped $lw\]"] 15000]
  t_watch_over
  set d5 [list $live $up [t_on_sheet] [t_again] [t_ctrla]]
  set ended [t_end]
  set k5 [list $d5 $ended [t_on_sheet] [expr {[t_lands] eq $main}] [t_ctrla] [wm state $gtop]]
  puts "say: K5 the session window minimized -> during {started; log up; keyboard on the sheet; answered; selected} $d5; after the end keyboard on the sheet [lindex $k5 2], a plain key in the schematic window [lindex $k5 3], Ctrl-a selected [lindex $k5 4], session window [lindex $k5 5]; given back [t_gave] time(s) at most in one watch; window manager {$WM}"
  check "K5 the session window minimized and the Simulation Log window not there, the run\
 key: during the run and after its end the keyboard is on the sheet and the next keys are\
 taken; the session window stays minimized" \
    $k5 [list [list 1 1 1 1 $NOBJ] 1 1 1 $NOBJ iconic]
  wm deiconify $gtop ; update
  t_until [list winfo ismapped $gtop] 8000
}

## ── K6: a run started from the session window's menu ──────────────────────────────
## (Simulation > Netlist and Run, then Simulation > Run; the editor is on the sheet, so
## nothing is routed; the keyboard is in the session window, where the entry was pressed)
proc t_in {top} {
  raise $top ; update
  catch {focus -force $top} ; update
  t_until [list expr "\[t_kbd_top\] eq {$top}"] 15000
  return [expr {[t_kbd_top] eq $top}]
}
set k6 {}
foreach lbl [list [ase::ui::lbl_netlist_and_run] [ase::ui::lbl_run]] {
  t_log_gone
  t_sheet_front
  set in6 [t_in $gtop]
  t_wr $SLOWRUN held
  set idx {}
  catch {set idx [$gtop.mb.sim index $lbl]}
  if {$idx eq {}} { error "fixture: no entry Simulation > $lbl" }
  $gtop.mb.sim invoke $idx
  set live [t_until {t_running} 60000]
  set up [t_until [list expr "\[winfo exists $lw\] && \[winfo ismapped $lw\]"] 15000]
  t_watch_over
  set d6 [list $in6 $live $up [expr {[t_kbd_top] eq $gtop}] [expr {[t_lands] eq $gtop}]]
  set ended [t_end]
  lappend k6 [list $d6 $ended [t_above $vtop $main] [expr {[t_kbd_top] eq $gtop}] [expr {[t_lands] eq $gtop}]]
  puts "say: K6 Simulation > $lbl of the session window -> during {keyboard in the session window before; started; log up; keyboard in the session window; a plain key lands there} $d6; after the end: ended $ended, keyboard in the session window [lindex $k6 end 3], a plain key lands there [lindex $k6 end 4] (keyboard now in {[t_kbd_top]}); given back [t_gave] time(s) at most in one watch; window manager {$WM}"
}
check "K6 Simulation > Netlist and Run, then Simulation > Run, pressed in the session window\
 with the Simulation Log window not there: the log window is made and the keyboard stays\
 in the session window; at the end the Waveforms window comes forward and the keyboard is\
 still in the session window: a plain key lands there" \
  $k6 [lrepeat 2 [list {1 1 1 1 1} 1 1 1 1]]

## ── K7: the keyboard on the Command window's line, then on a form, when a run ends ─
set k7 {}
catch {ase::ui::campaign_dialog $gkey} ; update
set gw [ase::ui::camp_win $gkey]
if {$gw eq {}} { error "fixture: no Campaign form" }
t_until [list winfo ismapped $gw] 8000
foreach top [list .ciw $gw] {
  t_sheet_front
  t_wr $SLOWRUN held
  t_ans ase::ui::do_run $gkey
  set live [t_until {t_running} 60000]
  t_watch_over
  if {$top eq {.ciw}} { raise .ciw ; update ; catch {focus -force .ciw.c.e} ; update ; t_until {expr {[focus -displayof .] eq {.ciw.c.e}}} 15000 ; set in [expr {[focus -displayof .] eq {.ciw.c.e}}] } else { set in [t_in $top] }
  set ended [t_end]
  set landed [t_lands]
  set typed -
  if {$top eq {.ciw}} {
    ## a letter typed then is in the Command window's line
    set t0 [.ciw.c.e get 1.0 {end - 1 chars}]
    t_key z
    t_settle 100
    set typed [expr {[.ciw.c.e get 1.0 {end - 1 chars}] eq "${t0}z"}]
    catch {.ciw.c.e delete 1.0 end}
  }
  lappend k7 [list $live $in $ended [expr {[t_kbd_top] eq $top}] [expr {$landed eq $top}] $typed [t_above $vtop $main]]
}
catch {ase::ui::camp_cancel $gkey} ; update
puts "say: K7 the keyboard on the Command window's line, then in the Campaign form, when a run ends and plots -> {run started; keyboard there before the end; ended; keyboard still there; a plain key lands there; a letter is typed into the line; Waveforms window above the schematic window}: $k7; window manager {$WM}"
check "K7 the keyboard moved during the run to the Command window's line, and in a second\
 run to a form of the session (Run Campaign's): the run ends and plots, the Waveforms\
 window comes forward, and the keyboard is where it was: a letter typed is in the Command\
 window's line; a plain key lands in the form" \
  $k7 {{1 1 1 1 1 1 1} {1 1 1 1 1 - 1}}

## ── K13: the keyboard on the sheet, the pointer in no sheet when the run ends ──────
## (issue 2081 puts the editor on the sheet the pointer rests in; here it rests in none)
t_sheet_front
t_wr $SLOWRUN held
t_runkey
set live [t_until {t_running} 60000]
t_watch_over
raise $gtop ; update
set sp13 [t_spot $gtop]
if {![llength $sp13]} { set sp13 {40 40} ; puts "say: K13 no place of the session window is clear of the Waveforms window on this screen (session [t_geo $gtop], Waveforms [t_geo $vtop])" }
catch {event generate $gtop <Motion> -warp 1 -x [lindex $sp13 0] -y [lindex $sp13 1]} ; update
t_until [list expr "\[winfo toplevel \[winfo containing {*}\[winfo pointerxy .\]\]\] eq {$gtop}"] 4000
set at13 {}
catch {set at13 [winfo toplevel [winfo containing {*}[winfo pointerxy .]]]}
set kb13 [t_on_sheet]
set ended [t_end]
set ed13 [xschem get current_win_path]
set k13 [list $live [expr {$at13 eq $gtop}] $kb13 $ended [t_on_sheet] [expr {[t_lands] eq $main}] [t_ctrla]]
puts "say: K13 the pointer over the session window (nothing clicked), the keyboard on the sheet, the run ends and plots -> keyboard on the sheet [lindex $k13 4], a plain key lands in the schematic window [lindex $k13 5], Ctrl-a selected [lindex $k13 6]; the editor's window after the end, before any key: $ed13 (the sheet is $cv, the Waveforms window's canvas $vtop.drw); window manager {$WM}"
check "K13 the run key on the sheet, then the pointer taken over the session window with\
 nothing clicked; the run ends and plots: the keyboard is on the sheet, a plain key lands in\
 the schematic window and Ctrl-a selects the sheet's objects (the run started; the pointer\
 over the session window; the keyboard on the sheet before the end; ended; on the sheet\
 after; a plain key; selected)" \
  $k13 [list 1 1 1 1 1 1 $NOBJ]

## ── K14: the pointer taken into the Waveforms window and a click there, at once ────
## (while the watch of the plot still goes on: the user went there, the window keeps it)
t_sheet_front
t_wr $SLOWRUN held
t_runkey
set live [t_until {t_running} 60000]
t_watch_over
set ended [t_release]
set w14 [t_until {expr {$::ase::ui::kbdback}} 3000]
raise $vtop ; update
catch {event generate $vtop.drw <Motion> -warp 1 -x 80 -y 80} ; update
set at14 [t_until [list expr "\[winfo containing {*}\[winfo pointerxy .\]\] eq {$vtop.drw}"] 4000]
incr ::t_time 700
event generate $vtop.drw <ButtonPress-1> -x 80 -y 80 -time $::t_time ; update
incr ::t_time 90
event generate $vtop.drw <ButtonRelease-1> -x 80 -y 80 -state 256 -time $::t_time ; update
set on14 [expr {[info exists ::ase::ui::kbdwatch] ? $::ase::ui::kbdback : -1}]
t_watch_over
set k14 [list $live $ended $at14 [expr {[t_kbd_top] eq $vtop}] [expr {[t_lands] eq $vtop}]]
puts "say: K14 the run ends and plots, the pointer is taken into the Waveforms window and clicked there -> a watch was going on when the pointer went $w14, still at the click $on14; the keyboard in the Waveforms window [lindex $k14 3], a plain key lands there [lindex $k14 4]; window manager {$WM}"
check "K14 right after the plot of a finished run came forward, the pointer taken into the\
 Waveforms window and a click there: that window keeps the keyboard, and a plain key lands\
 in it (the run started; ended; the pointer in the Waveforms window; the keyboard there\
 after the watch; a plain key lands there)" \
  $k14 {1 1 1 1 1}
catch {xschem new_schematic switch $cv}

## ── K8: a run that fails ──────────────────────────────────────────────────────────
t_log_gone
t_sheet_front
t_wr $SLOWRUN held
t_wr $FAILRUN fail
t_runkey
set live [t_until {t_running} 60000]
set up [t_until [list expr "\[winfo exists $lw\] && \[winfo ismapped $lw\]"] 15000]
t_watch_over
set d8 [list $live $up [t_on_sheet] [t_again]]
set ended [t_release]
t_settle 400
set w8 [expr {[info exists ::ase::ui::kbdback] ? $::ase::ui::kbdback : 0}]
t_watch_over
set k8 [list $d8 $ended [string match *Error* [t_status]] $w8 [t_on_sheet] [t_ctrla]]
catch {file delete $FAILRUN}
puts "say: K8 a run that fails -> during {started; log up; keyboard on the sheet; answered} $d8; ended $ended, status {[t_status]}, a watch after its end $w8, keyboard on the sheet [lindex $k8 4], Ctrl-a selected [lindex $k8 5]; window manager {$WM}"
check "K8 a run that fails, the Simulation Log window made anew by its key: the keyboard is\
 on the sheet during the run and the key once more is answered; the run ends with\
 `Status: Error`, nothing is plotted and no watch is started; the keyboard is on the sheet\
 and Ctrl-a selects" \
  $k8 [list {1 1 1 1} 1 1 0 1 $NOBJ]

## ── K9: a run that does not plot starts no watch ──────────────────────────────────
## (Results > Auto Plot Outputs After Simulation switched off; right after the end the
## user puts the keyboard on the Waveforms window: it stays there)
t_sheet_front
t_ans ase::ui::set_plot_after_sim $gkey 0
t_wr $SLOWRUN held
t_runkey
set live [t_until {t_running} 60000]
t_watch_over
set ended [t_release]
t_settle 200
set w9 [expr {[info exists ::ase::ui::kbdback] ? $::ase::ui::kbdback : 0}]
set in9 [t_in $vtop]
t_settle 2200
set k9 [list $live $ended $w9 $in9 [expr {[t_kbd_top] eq $vtop}] [expr {[t_lands] eq $vtop}]]
t_ans ase::ui::set_plot_after_sim $gkey 1
check "K9 a finished run that does not plot (Results > Auto Plot Outputs After Simulation\
 off): no window is brought forward and no watch is started; the keyboard the user then\
 puts on the Waveforms window stays there (the run started; ended; a watch after the\
 end; the keyboard on the Waveforms window; still there two seconds later; a plain key\
 lands there)" \
  $k9 {1 1 0 1 1 1}

## ── K10: a box that comes up meanwhile keeps the keyboard ─────────────────────────
## (the watch itself, asked for the Simulation Log window as a run's start asks it: first
## a window it gives the keyboard back from, then a third window, which ends it)
t_sheet_front
catch {destroy .t2121box}
toplevel .t2121box
wm title .t2121box {a box that asks}
entry .t2121box.e ; pack .t2121box.e
update
t_until {winfo ismapped .t2121box} 8000
t_sheet_front
set g10 [t_ans ase::ui::kbd_back $cv {} 0 0 [list $lw]]
catch {focus -force $lw} ; update
set back10 [t_until [list expr "\[focus -displayof $cv\] eq {$cv}"] 4000]
catch {focus -force .t2121box.e} ; update
set in10 [t_until {expr {[focus -displayof .] eq {.t2121box.e}}} 15000]
t_watch_over
t_settle 400
set k10 [list $g10 $back10 $in10 [expr {[focus -displayof .] eq {.t2121box.e}}] [expr {[t_lands] eq {.t2121box}}] [expr {[info exists ::ase::ui::kbdback] ? $::ase::ui::kbdback : -1}]]
catch {destroy .t2121box} ; update
check "K10 the watch a run's start asks for the Simulation Log window: the keyboard put on\
 the log window is given back to the sheet; a box that then comes up and takes the keyboard\
 keeps it, and the watch ends there (the watch's answer; given back from the log window;\
 the box has the keyboard; still has it after the watch; a plain key lands in the box;\
 a watch still going on)" \
  $k10 {0 1 1 1 1 0}

## ── K16: one watch at a time: a second call while the keyboard is on its way ───────
## (the watch itself, as a run that ends at once meets it: the log window's watch goes
## on, the keyboard is on the log window and the watch has not looked yet, and the plot's
## call comes with the widget it found, the log window's. It joins the first watch: the
## keyboard found on the Waveforms window then goes back to the SHEET)
t_sheet_front
t_ans ase::ui::kbd_back $cv {} 0 0 [list $lw]
catch {focus -force $lw}
set f16 {}
catch {set f16 [focus]}
t_ans ase::ui::kbd_back $f16 {} 0 0 [list $vtop]
set w16 [expr {[info exists ::ase::ui::kbdwatch] ? [lrange $::ase::ui::kbdwatch 0 1] : {}}]
catch {focus -force $vtop} ; update
set back16 [t_until [list expr "\[focus -displayof $cv\] eq {$cv}"] 4000]
t_watch_over
set k16 [list [expr {$f16 ne {} && [winfo toplevel $f16] eq $lw}] [expr {[lindex $w16 0] eq $cv}] [lsort [lindex $w16 1]] $back16 [t_on_sheet] [t_ctrla]]
check "K16 a watch for the Simulation Log window goes on and the keyboard is on that window\
 when a second call comes for the Waveforms window: the second joins the first (its\
 widget is the sheet, its windows are both), and the keyboard found on the Waveforms window\
 goes back to the sheet, not to the log window (the caller found the keyboard on the log\
 window; the watch's widget is the sheet; its windows; given back to the sheet; on the\
 sheet after the watch; Ctrl-a selected)" \
  $k16 [list 1 1 [lsort [list $lw $vtop]] 1 1 $NOBJ]

## ── K17: the new log window comes up OVER the pointer, and the pointer moves by a pixel ─
## (the card's hard case on a small screen, and a hand that leaves the mouse for the
## chord: a window that came up under the pointer never keeps the keyboard by a move.
## Where the window manager puts a new window is its own choice and differs from arm to
## arm, so the row asks for the place itself: the new window is put over the pointer as
## soon as it is made, as the window manager does on a small screen)
set spot0 [list $::t_px $::t_py]
t_log_gone
t_sheet_front
lassign [winfo pointerxy .] X17 Y17
t_wr $SLOWRUN held
t_runkey
t_until [list winfo exists $lw] 15000
catch {wm geometry $lw +[expr {max(0, $X17 - 200)}]+[expr {max(0, $Y17 - 150)}]}
t_tremble
set live [t_until {t_running} 60000]
set up [t_until [list expr "\[winfo exists $lw\] && \[winfo ismapped $lw\]"] 15000]
t_watch_over
set over17 {}
catch {set over17 [winfo toplevel [winfo containing {*}[winfo pointerxy .]]]}
set d17 [list $live $up [expr {$over17 eq $lw}] [t_on_sheet] [t_again] [t_ctrla]]
set ended [t_end]
set k17 [list $d17 $ended [t_on_sheet]]
puts "say: K17 the run key, the new log window over the pointer and the pointer moved by one pixel as the window was made (log [t_geo $lw], pointer [winfo pointerxy .]) -> during {started; log up; the pointer over the log window; keyboard on the sheet; answered; selected} $d17; after the end: ended $ended, keyboard on the sheet [lindex $k17 2]; given back [t_gave] time(s) at most in one watch; window manager {$WM}"
check "K17 the new Simulation Log window comes up over the pointer, and the pointer moves by\
 ONE pixel as the window is made: the keyboard is on the sheet, the run key once more is\
 answered and Ctrl-a selects; after the end of the run the keyboard is on the sheet" \
  $k17 [list [list 1 1 1 1 1 $NOBJ] 1 1]

## ── K23, K24: a button pressed on the new log window's text inside the watch ─────────
## (the window put over the pointer as in K17; a press and a release of ONE button on its
## text, the pointer not moved, and the keyboard handed to the window once more, forced.
## A click with the left button keeps the keyboard there and the next plain key is the
## log window's. A turn of the wheel, button 4 here, is no click: the keyboard goes back
## and the next plain key reaches the window that had it)
proc t_logpress {b} {
  global lw SLOWRUN
  t_log_gone
  t_sheet_front
  lassign [winfo pointerxy .] X Y
  t_wr $SLOWRUN held
  t_runkey
  t_until [list winfo exists $lw] 15000
  catch {wm geometry $lw +[expr {max(0, $X - 200)}]+[expr {max(0, $Y - 150)}]}
  set live [t_until {t_running} 60000]
  set up [t_until [list expr "\[winfo exists $lw.t\] && \[winfo ismapped $lw.t\]"] 15000]
  set on $::ase::ui::kbdback
  lassign [winfo pointerxy .] X Y
  set x [expr {$X - [winfo rootx $lw.t]}] ; set y [expr {$Y - [winfo rooty $lw.t]}]
  incr ::t_time 400
  event generate $lw.t <ButtonPress-$b> -x $x -y $y -rootx $X -rooty $Y -time $::t_time ; update
  incr ::t_time 90
  event generate $lw.t <ButtonRelease-$b> -x $x -y $y -rootx $X -rooty $Y -time $::t_time ; update
  catch {focus -force $lw} ; update
  t_watch_over
  t_settle 200
  set d [list $live $up $on [t_kbd_top] [t_lands]]
  set ended [t_end]
  return [list $d $ended [t_kbd_top]]
}
set k23 [t_logpress 1]
puts "say: K23 the new log window over the pointer, the left button pressed on its text inside the watch, the keyboard handed to it once more -> during {started; log up; a watch going on; the keyboard's window; a plain key lands in} [lindex $k23 0]; ended [lindex $k23 1]; the keyboard's window after the end [lindex $k23 2]; window manager {$WM}"
check "K23 a click with the left button on the text of the Simulation Log window that came up\
 over the pointer, inside the watch: the log window keeps the keyboard and the next plain\
 key lands in it, during the run and after its end (during: started; log up; a watch going\
 on; the keyboard's window; the key's window. Ended. The keyboard's window after the end)" \
  $k23 [list [list 1 1 1 $lw $lw] 1 $lw]
set k24 [t_logpress 4]
puts "say: K24 the same with a turn of the wheel (button 4) -> during [lindex $k24 0]; ended [lindex $k24 1]; the keyboard's window after the end [lindex $k24 2]; given back [t_gave] time(s) at most in one watch"
check "K24 a turn of the wheel on the text of the Simulation Log window that came up over the\
 pointer is no click: the keyboard handed to that window goes back to the sheet, and the\
 next plain key reaches the schematic window, which had the keyboard (the same readings)" \
  $k24 [list [list 1 1 1 $main $main] 1 $main]

## ── K25 to K27: a temperature typed and not confirmed with Return, then a run ────────
## (the session window's `Temp` entry: one character typed after the 27, no Return, the
## Simulation Log window not there. The door that starts the run takes the entry's text
## first, by the entry's own rule: the deck and the session window say one figure from
## the start. The figure is read right after the button's release, before any event)
proc t_temp {} { return [ase::state_get [ase::session_state $::gkey] temperature 27] }
proc t_decktemp {} {
  set o {}
  foreach f [glob -nocomplain -directory [file join $::scratch run_ngspice_state1] *.spice] {
    set fd [open $f] ; set txt [read $fd] ; close $fd
    foreach l [split $txt \n] { if {[regexp -nocase {^\s*\.temp\s+(\S+)} $l -> v]} { lappend o $v } }
  }
  return [lsort -unique $o]
}
set NONUM {temperature must be numeric}
proc t_typed_then_run {ch how} {
  global gtop gkey SLOWRUN NONUM
  set te $gtop.tb.temp
  t_log_gone
  t_sheet_front
  raise $gtop ; update
  catch {focus -force $te} ; update
  t_until [list expr "\[focus -displayof .\] eq {$te}"] 8000
  $te icursor end
  incr ::t_time 400 ; event generate $te <KeyPress> -keysym $ch -time $::t_time ; update
  incr ::t_time 60 ; event generate $te <KeyRelease> -keysym $ch -time $::t_time ; update
  set r [list [$te get] [t_temp]]
  set n0 [t_count $NONUM]
  t_wr $SLOWRUN held
  if {$how eq {key}} {
    t_sheet_front
    t_runkey
  } else {
    set b $gtop.strip.$how
    event generate $b <Enter> ; update
    incr ::t_time 700 ; event generate $b <ButtonPress-1> -x 5 -y 5 -time $::t_time ; update
    incr ::t_time 90 ; event generate $b <ButtonRelease-1> -x 5 -y 5 -time $::t_time
  }
  lappend r [t_temp] [$te get] [expr {[t_count $NONUM] - $n0}]
  lappend r [t_until {t_running} 20000] [t_decktemp]
  lappend r [t_end] [t_temp] [$te get] [expr {[t_count $NONUM] - $n0}]
  $te delete 0 end ; $te insert 0 27 ; catch {ase::ui::temp_commit $gkey}
  return $r
}
set TROW {the entry as typed; the session's temperature then; RIGHT AFTER THE RUN WAS ASKED: the session's temperature; the entry; lines `temperature must be numeric`; the run started; the deck's .temp; the run ended; AFTER THE END: the session's temperature; the entry; those lines}
set k25 [list [t_typed_then_run 5 netrun] [t_typed_then_run 5 run]]
puts "say: K25 `5` typed after the 27 in the Temp entry, no Return, then the strip's button -> {$TROW} with `N&>` [lindex $k25 0]; with `>` [lindex $k25 1]"
check "K25 a temperature typed into the session window's Temp entry and not confirmed with\
 Return is taken when a run is started with the strip's buttons `N&>` and `>` (Netlist and\
 Run; Run), the Simulation Log window not there: the deck says .temp 275 and the session\
 window says 275 from the start ($TROW; for each button)" \
  $k25 {{275 27 275 275 0 1 275 1 275 275 0} {275 27 275 275 0 1 275 1 275 275 0}}
set k26 [t_typed_then_run 5 key]
puts "say: K26 the same, then a click on the sheet and the run key -> $k26"
check "K26 (a guard: the click on the sheet takes the keyboard out of the entry, which takes\
 its text there, before the key; the run key is not answered in the session window) the\
 same typed figure, then the sheet clicked and the run key: .temp 275 and 275 from the\
 start (the same readings)" \
  $k26 {275 27 275 275 0 1 275 1 275 275 0}
set k27 [t_typed_then_run q netrun]
puts "say: K27 `q` typed after the 27, no Return, then `N&>` -> $k27"
check "K27 a text the Temp entry's rule refuses (27q), typed and not confirmed, then `N&>`:\
 refused when the run is asked, with the entry's own line, once; the entry says 27 again\
 and the run is made at 27, which the deck and the session window both say (the same\
 readings)" \
  $k27 {27q 27 27 27 1 1 27 1 27 27 1}

## ── K18: a hand-over that comes LATE, the plot under the pointer ──────────────────
## (forced 0.4 s after the plot, as a slower window manager would make it: with the
## pointer still, and after it moved by one pixel. The plot is under the pointer, so
## the next keys are the plot's by the pointer's rule: the keyboard's place is read)
set uv [t_under $vtop]
if {![llength $uv]} {
  puts "skip: K18 K19 K20 the Waveforms window does not stand over the sheet on this screen (Waveforms [t_geo $vtop], schematic [t_geo $main])"
} else {
  set k18 {}
  foreach tremble {0 1} {
    lassign $uv ::t_px ::t_py
    t_sheet_front
    t_wr $SLOWRUN held
    t_runkey
    set live [t_until {t_running} 60000]
    t_watch_over
    set ended [t_release]
    t_until {expr {$::ase::ui::kbdback}} 3000
    t_settle 250
    if {$tremble} { t_tremble }
    t_settle 150
    catch {focus -force $vtop} ; update
    t_watch_over
    lappend k18 [list $live $ended [t_on_sheet]]
  }
  puts "say: K18 the pointer at rest where the plot comes up (canvas $uv), a hand-over of the keyboard to the Waveforms window 0.4 s after the plot -> {started; ended; keyboard on the sheet} with the pointer still [lindex $k18 0], after one pixel [lindex $k18 1]; given back [t_gave] time(s) at most in one watch; window manager {$WM}"
  check "K18 the plot comes up under the pointer and the keyboard is handed to the Waveforms\
 window once more 0.4 s later (a slower window manager, forced): it goes back to the sheet\
 with the pointer still, and with the pointer moved by one pixel before it" \
    $k18 {{1 1 1} {1 1 1}}

  ## ── K19: a click on the plot, the pointer not moved, keeps the keyboard there ───
  lassign $uv ::t_px ::t_py
  t_sheet_front
  t_wr $SLOWRUN held
  t_runkey
  set live [t_until {t_running} 60000]
  t_watch_over
  set ended [t_release]
  set w19 [t_until {expr {$::ase::ui::kbdback}} 3000]
  t_above $vtop $main
  t_settle 150
  lassign [winfo pointerxy .] X Y
  set over19 [winfo containing $X $Y]
  set cx [expr {$X - [winfo rootx $vtop.drw]}] ; set cy [expr {$Y - [winfo rooty $vtop.drw]}]
  incr ::t_time 700
  event generate $vtop.drw <ButtonPress-1> -x $cx -y $cy -rootx $X -rooty $Y -time $::t_time ; update
  incr ::t_time 90
  event generate $vtop.drw <ButtonRelease-1> -x $cx -y $cy -rootx $X -rooty $Y -state 256 -time $::t_time ; update
  t_watch_over
  t_settle 300
  set k19 [list $live $ended [expr {$over19 eq "$vtop.drw"}] [expr {[winfo pointerxy .] eq [list $X $Y]}] [expr {[t_kbd_top] eq $vtop}] [expr {[t_lands] eq $vtop}]]
  puts "say: K19 the plot comes up under the pointer, a press and a release on it with the pointer not moved (a watch going on $w19) -> {started; ended; the pointer over the plot; not moved; the keyboard in the Waveforms window after the watch; a plain key typed next lands there} $k19; window manager {$WM}"
  check "K19 the plot comes up under a pointer at rest and is clicked with the pointer not\
 moved: the Waveforms window keeps the keyboard and the next plain key is its own (the run\
 started; ended; the pointer over the plot; not moved; the keyboard there after the watch;\
 the key lands there)" \
    $k19 {1 1 1 1 1 1}
  catch {xschem new_schematic switch $cv}

  ## ── K20: a watch that is joined takes the pointer's place of the join ───────────
  ## (the watch itself: a run shorter than its start's watch, the pointer moved
  ## meanwhile to where the plot will come up and at rest there: the plot that comes up
  ## under it does not keep the keyboard)
  lassign $spot0 ::t_px ::t_py
  t_sheet_front
  t_ans ase::ui::kbd_back $cv {} 0 0 [list $lw]
  catch {event generate $cv <Motion> -warp 1 -x [lindex $uv 0] -y [lindex $uv 1]} ; update
  t_ans ase::ui::kbd_back $cv {} 0 0 [list $vtop]
  raise $vtop ; update
  t_until [list expr "\[winfo containing {*}\[winfo pointerxy .\]\] eq {$vtop.drw}"] 4000
  set over20 [winfo containing {*}[winfo pointerxy .]]
  catch {focus -force $vtop.drw} ; update
  set back20 [t_until [list expr "\[focus -displayof $cv\] eq {$cv}"] 4000]
  t_watch_over
  set k20 [list [expr {$over20 eq "$vtop.drw"}] $back20 [t_on_sheet]]
  check "K20 a watch for the Simulation Log window goes on, the pointer is moved to where the\
 plot will come up, and a second call joins for the Waveforms window: the plot that then\
 comes up under the pointer with the keyboard gives it back to the sheet (the pointer over\
 the plot; given back; on the sheet after the watch)" \
    $k20 {1 1 1}
}
lassign $spot0 ::t_px ::t_py

## ── K11: a run that ends at once: both windows come within one watch ──────────────
t_log_gone
set r11 {}
for {set i 0} {$i < 3} {incr i} {
  t_log_gone
  t_sheet_front
  catch {file delete $SLOWRUN}
  t_runkey
  t_until {expr {[winfo exists $lw]}} 30000
  t_until {expr {![t_running]}} 60000
  catch {update idletasks} ; update
  t_until {expr {$::ase::ui::kbdback || ![info exists ::ase::ui::kbdwatch]}} 1500
  t_watch_over
  lappend r11 [list [winfo exists $lw] [t_on_sheet] [expr {[t_lands] eq $main}] [t_ctrla]]
}
puts "say: K11 a run that ends at once, three presses, the log window closed before each -> {log window up; keyboard on the sheet; a plain key in the schematic window; Ctrl-a selected}: $r11; given back [t_gave] time(s) at most in one watch; window manager {$WM}"
check "K11 a run that ends at once (the Simulation Log window is made and the Waveforms\
 window comes forward within one watch), three presses: after each the keyboard is on\
 the sheet, a plain key lands in the schematic window and Ctrl-a selects" \
  $r11 [lrepeat 3 [list 1 1 1 $NOBJ]]

## ── K12: a second session window on the bench ─────────────────────────────────────
set gkey2 [t_session ngspice_state2]
ase::open_state glib bench ngspice_state2
update
set gtop2 [ase::ui::window_for $gkey2]
if {$gtop2 eq {} || ![winfo exists $gtop2]} { error "fixture: no second session window" }
catch {ase::ui::populate $gkey2} ; update
## the first session is the one used last again: the key goes to it
catch {ase::ui::touch $gkey}
t_log_gone
t_sheet_front
t_wr $SLOWRUN held
t_runkey
set live [t_until {t_running} 60000]
set up [t_until [list expr "\[winfo exists $lw\] && \[winfo ismapped $lw\]"] 15000]
t_watch_over
set d12 [list $live $up [t_on_sheet] [t_again]]
set ended [t_end]
set k12 [list $d12 $ended [t_on_sheet] [t_ctrla] [winfo exists $gtop2.logwin] [expr {[wviewer::window_for $gkey2] ne {}}] [$gtop2.status.stat cget -text]]
puts "say: K12 two session windows on the bench, the key runs the one used last -> during {started; log up; keyboard on the sheet; answered} $d12; after the end keyboard on the sheet [lindex $k12 2], Ctrl-a selected [lindex $k12 3]; the other session: a log window [lindex $k12 4], a Waveforms window [lindex $k12 5], status {[lindex $k12 6]}; window manager {$WM}"
check "K12 two session windows on the bench and the run key: the session used last runs;\
 the keyboard is on the sheet during the run and after its end, the next keys are taken;\
 the other session window gets no Simulation Log, no Waveforms window, and its status\
 word is as it was" \
  [lrange $k12 0 5] [list {1 1 1 1} 1 1 $NOBJ 0 0]

## ── K22: two runs that end close together (the bench's two session windows) ───────
## (both started from their session windows and held; let go at once: two Simulation Log
## windows were made and two plots come forward one after the other, the second
## session's Waveforms window made by its plot; the keyboard was on the sheet all along)
t_log_gone
catch {destroy $gtop2.logwin} ; update
t_sheet_front
t_wr $SLOWRUN held
t_ans ase::ui::do_run $gkey
t_ans ase::ui::do_run $gkey2
set live22 [t_until {expr {[ase::ui::run_busy $::gkey] ne {} && [ase::ui::run_busy $::gkey2] ne {}}} 60000]
t_until [list expr "\[winfo exists $lw\] && \[winfo exists $gtop2.logwin\]"] 15000
t_watch_over
set d22 [list $live22 [winfo exists $lw] [winfo exists $gtop2.logwin] [t_on_sheet] [expr {[t_lands] eq $main}]]
catch {file delete $SLOWRUN}
set ended22 [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [ase::ui::run_busy $::gkey2] eq {}}} 90000]
catch {update idletasks} ; update
t_until {expr {$::ase::ui::kbdback || ![info exists ::ase::ui::kbdwatch]}} 3000
t_until {expr {[wviewer::window_for $::gkey2] ne {}}} 20000
t_watch_over
set over22 {}
catch {set over22 [winfo containing {*}[winfo pointerxy .]]}
set kb22 [t_on_sheet]
set nx22 [expr {$over22 eq $cv ? [list [expr {[t_lands] eq $main}] [t_ctrla]] : [list - -]}]
set k22 [list $d22 $ended22 [expr {[wviewer::window_for $gkey2] ne {}}] $kb22 $nx22]
puts "say: K22 Netlist and Run of both session windows of the bench, held and let go at once -> during {both started; log 1; log 2; keyboard on the sheet; a plain key in the schematic window} $d22; after both ends: ended $ended22, the second Waveforms window there [lindex $k22 2], keyboard on the sheet $kb22, {a plain key in the schematic window; Ctrl-a selected} $nx22 (the pointer over $over22); statuses {[t_status]} {[$gtop2.status.stat cget -text]}; given back [t_gave] time(s) at most in one watch; window manager {$WM}"
check "K22 the two session windows of the bench each start a run (two Simulation Log\
 windows are made) and both runs end at once (two plots come forward, the second\
 session's Waveforms window made by its plot): the keyboard is on the sheet during the\
 runs and after their ends, and the next keys are the sheet's where no Waveforms window\
 came up over the pointer" \
  $k22 [list {1 1 1 1 1} 1 1 1 [expr {$over22 eq $cv ? [list 1 $NOBJ] : [list - -]}]]
catch {wviewer::close $gkey2} ; update
catch {ase::ui::touch $gkey}   ;# the first session is the one used last again: row W1 runs it

## ── W1: the window manager's own word ─────────────────────────────────────────────
t_sheet_front
t_settle 300
set a0 [t_wm_active_is $main]
if {$a0 ne {1}} {
  puts "skip: W1 the window manager's active window could not be read on this display (xprop, or a window manager that keeps no _NET_ACTIVE_WINDOW: {$WM}; read {$a0})"
} else {
  t_log_gone
  t_wr $SLOWRUN held
  t_runkey
  t_until {t_running} 60000
  t_until [list expr "\[winfo exists $lw\] && \[winfo ismapped $lw\]"] 15000
  t_watch_over
  t_until [list t_wm_active_is $main] 3000
  set a1 [t_wm_active_is $main]
  t_end
  t_until [list t_wm_active_is $main] 3000
  set a2 [t_wm_active_is $main]
  check "W1 the window manager's own word ($WM): its active window is the schematic window\
 after the Simulation Log window was made, and after the end of the run that plots" \
    [list $a1 $a2] {1 1}
}

catch {wviewer::close $gkey} ; update
catch {destroy $lw} ; update
catch {xschem new_schematic switch $cv} ; catch {xschem unselect_all} ; catch {xschem set_modify 0}
## the pointer is left in the screen's corner, over no sheet, for the suite that runs next
catch {event generate . <Motion> -warp 1 -x [expr {2 - [winfo rootx .]}] -y [expr {2 - [winfo rooty .]}]} ; catch {update}
check "Z1 no background error in the whole of it" [llength $::BG] 0

}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
