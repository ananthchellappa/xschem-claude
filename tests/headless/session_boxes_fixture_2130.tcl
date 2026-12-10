## session_boxes_fixture_2130.tcl -- the bench, the session window and the boxes of a
## session, for the suites of issues 2130, 2131 and 2132 (the fixture the suite of
## issue 2069 builds for itself, as procs). It starts no xschem: a suite sources
## scratch.tcl, sets `suite_tag`, sources this file, and calls `sb_setup` (both arms)
## and, with a display, `sb_window`.
##   sb_setup   a stand-in simulator, a bench `glib/bench` with the state view
##              `ngspice_state1`, its session `gkey`, the folder of saved results ROOT
##   sb_window  the session window `gtop`, the box's path `bx`, SW SH, HAVEWM
##   t_mk <name>          a saved result on the disk
##   t_ask <name> ...     Results > Delete…: the rows selected, `Delete` pressed
##   t_where <over> ?ytol? {centred on `over`, inside the screen, above it, the button
##                        that holds the keyboard (`proceed` is OK, `cancel` is Cancel)}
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
set scratch [test_scratch $suite_tag]
catch {test_sim_registry_isolate}
set no_recent_files 1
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
proc sb_setup {} { uplevel #0 {
## ── A SIMULATOR THAT STANDS IN (it writes the canned results file the deck asks for) ──
set BIN [file join $scratch bin]
file mkdir $BIN
set RAWF [t_wr [file join $scratch stub.raw] "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(in)\tvoltage\nValues:\n 0\t1.000000e+00\n\n"]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo SBOX-STUB-RAN
exit 0
}
t_wr [file join $BIN rbsim] [string map [list @RAW@ $RAWF] $STUB] 0755
catch {ase::sim_register sboxsim [file join $BIN rbsim]}
catch {ase::sim_select sboxsim}

## ── THE BENCH ─────────────────────────────────────────────────────────────────────
set glib [file join $scratch glib]
file mkdir [file join $glib bench schematic]
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
t_wr [file join $glib bench schematic bench.sch] "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\n"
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

library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
set GRUN [file join $scratch grun]
file mkdir $GRUN
set st [ase::session_state $gkey]
dict set st rundir $GRUN
dict set st analyses {{type op enabled 1}}
dict set st sim_entry {name sboxsim}
dict set st sweep {}
dict set st variables {}
dict set st outputs {}
dict set st measurements {}
ase::session_update $gkey $st
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { xschem load -gui $SCH ; update } else { xschem load $SCH }

set ROOT [ase::saved_root $gkey]
if {$ROOT eq {}} { error "fixture: no folder of saved results" }
file mkdir $ROOT
## a saved result as Results > Save… leaves it: a folder with its description and a file
set ::t_saved 1000
proc t_mk {name} {
  global ROOT gkey
  set d [file join $ROOT $name]
  file mkdir $d
  set m [dict create format 1 folder $name name $name comment {} exit 0 stopped 0 \
           saved [incr ::t_saved] ran [incr ::t_saved] viewtype {} types {} state_source run]
  lassign [ase::saved_design [ase::session_state $gkey]] lib cell view
  dict set m cell $cell
  dict set m design [list $lib $cell $view]
  t_wr [file join $d result.meta] $m
  t_wr [file join $d bench_ase.log] "a log\n"
  return $d
}
}}
proc sb_window {} { uplevel #0 {
ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
set WM {}
catch {set WM $::env(AUDIT_WM)}
set SW [winfo screenwidth .] ; set SH [winfo screenheight .]
puts "say: the screen is ${SW}x$SH; AUDIT_WM is {$WM} (the launcher's default is openbox)"
## is a window manager live? (one minimizes a window; with none the window stays)
proc t_wm {} {
  toplevel .t_wm ; wm geometry .t_wm 80x40+5+5 ; update
  t_until {winfo ismapped .t_wm} 5000
  wm iconify .t_wm ; update
  set ok [t_until {expr {![winfo ismapped .t_wm]}} 3000]
  destroy .t_wm ; update
  return $ok
}
set HAVEWM [t_wm]
puts "say: a window manager is live on this display: $HAVEWM"
set bx $gtop.confirm
}}
## Results > `Delete…` up: the dialog `dw`, its list `tv`
proc sb_rdel {} { uplevel #0 {
  ase::ui::rdel_dialog $gkey ; update
  set dw [ase::ui::rdel_win $gkey]
  t_until [list winfo ismapped $dw] 8000
  set tv $dw.saved.list.tv
}}
proc t_row {name} {
  global tv gkey
  foreach id [$tv children {}] {
    if {[info exists ::ase::ui::dlg($gkey,rselmap,rdel-saved,$id)] && \
        [ase::state_get $::ase::ui::dlg($gkey,rselmap,rdel-saved,$id) name] eq $name} { return $id }
  }
  return {}
}
## the rows of these names selected and `Delete` pressed, as the button; the box is
## waited for; 1 when it is on the screen
proc t_ask {args} {
  global tv dw bx
  catch {destroy $bx} ; update
  set ids {}
  foreach n $args { lappend ids [t_row $n] }
  $tv selection set $ids ; update
  $dw.btns.delete invoke
  t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000
  update
  if {![winfo exists $bx]} { return 0 }
  t_settled $bx
  return [winfo ismapped $bx]
}
## the window manager has had its say when the place stands still (read twice the same)
proc t_still {w} {
  set g "[winfo rootx $w],[winfo rooty $w]"
  if {$g eq $::t_g0} { return 1 }
  set ::t_g0 $g
  return 0
}
proc t_settled {w} { set ::t_g0 {} ; return [t_until [list t_still $w] 3000] }
## the button of the box that holds the keyboard (`proceed` is OK), {} when the keyboard
## is not in the box
proc t_kb {} {
  global bx
  set kb {}
  catch {set kb [focus -displayof $bx]}
  if {![string match $bx.btns.* $kb]} { return {} }
  return [lindex [split $kb .] end]
}
## where the box is against the window `over`, as a designer sees it: {centred on it
## (its middle within 12 pixels of the other's across, and within `ytol` down), whole
## inside the screen with its frame, above it, the button that holds the keyboard}
proc t_where {over {ytol 12}} {
  global bx SW SH
  update
  set bxm [expr {[winfo rootx $bx] + [winfo width $bx] / 2}]
  set bym [expr {[winfo rooty $bx] + [winfo height $bx] / 2}]
  set oxm [expr {[winfo rootx $over] + [winfo width $over] / 2}]
  set oym [expr {[winfo rooty $over] + [winfo height $over] / 2}]
  set cen [expr {abs($bxm - $oxm) <= 12 && abs($bym - $oym) <= $ytol}]
  return [list $cen [t_inside] [wm stackorder $bx isabove $over] [t_kb]]
}
## 1 when the box is whole inside the screen with its frame (its outer corner is `wm
## geometry`'s; the same border at the right and below as at the left) and its two
## buttons are whole inside the box
proc t_inside {} {
  global bx SW SH
  set gx -1 ; set gy -1
  scan [wm geometry $bx] "%dx%d+%d+%d" gw gh gx gy
  set fx [expr {[winfo rootx $bx] - $gx}]
  set ins [expr {$gx >= 0 && $gy >= 0 && $fx >= 0
    && [winfo rootx $bx] + [winfo width $bx] + $fx <= $SW
    && [winfo rooty $bx] + [winfo height $bx] + $fx <= $SH}]
  foreach b [list $bx.btns.proceed $bx.btns.cancel] {
    if {[winfo rootx $b] < [winfo rootx $bx] || [winfo rooty $b] < [winfo rooty $bx]
        || [winfo rootx $b] + [winfo width $b] > [winfo rootx $bx] + [winfo width $bx]
        || [winfo rooty $b] + [winfo height $b] > [winfo rooty $bx] + [winfo height $bx]} { set ins 0 }
  }
  return $ins
}
proc t_geo {w} { return "[winfo width $w]x[winfo height $w]+[winfo rootx $w]+[winfo rooty $w]" }
proc t_there {name} { global ROOT ; return [file isdirectory [file join $ROOT $name]] }
## a window dragged to a place, and waited for
proc t_drag {w gx gy} {
  wm geometry $w +$gx+$gy ; update
  t_until [list expr "abs(\[winfo x $w\] - ($gx)) < 40"] 5000
  set ::t_g0 {} ; t_until [list t_still $w] 3000
}
## the box holds the keyboard (a window manager gives it to a new box); 1 when it does
proc t_box_has_kb {} {
  global bx
  return [t_until [list expr "\[t_kb\] ne {}"] 4000]
}
## a key typed where the keyboard is; {} when the keyboard is not in the box
proc t_key {key} {
  global bx
  if {![winfo exists $bx]} { return {} }
  set kb {}
  catch {set kb [focus -displayof $bx]}
  if {![string match $bx* $kb]} { return {} }
  event generate $kb <Key-$key> ; update
  return $kb
}
proc t_box_gone {} { global bx ; return [t_until [list expr "!\[winfo exists $bx\]"] 3000] }
## a bounded pause in which events run
proc t_wait {ms} { set t0 [clock milliseconds] ; while {[clock milliseconds] - $t0 < $ms} { after 20 ; catch {update} } }
## the pointer put at a place of the screen, and a click there, on whatever window is
## on the screen at that place (the window clicked, {} for none)
set ::t_time 100000
proc t_clickat {rx ry} {
  set w [winfo containing $rx $ry]
  if {$w eq {}} { return {} }
  set x [expr {$rx - [winfo rootx $w]}] ; set y [expr {$ry - [winfo rooty $w]}]
  event generate $w <Motion> -x $x -y $y -warp 1 ; update
  event generate $w <Enter> -x $x -y $y
  event generate $w <ButtonPress-1> -x $x -y $y -rootx $rx -rooty $ry -time [incr ::t_time 300]
  event generate $w <ButtonRelease-1> -x $x -y $y -rootx $rx -rooty $ry -time [incr ::t_time 60]
  return $w
}
## the pointer put at a place of the screen and nothing pressed; 1 when it is there
proc t_point {rx ry} {
  event generate . <Motion> -warp 1 -x [expr {$rx - [winfo rootx .]}] -y [expr {$ry - [winfo rooty .]}] ; update
  return [t_until [list expr "\[winfo pointerxy .\] eq {$rx $ry}"] 3000]
}
## what is on the screen at the box's `OK`, its middle and its `Cancel`: `box` where it
## is the box's own, else the window that lies there
proc t_onscreen {} {
  global bx
  set o {}
  foreach b [list $bx.btns.proceed $bx $bx.btns.cancel] {
    set u [winfo containing [expr {[winfo rootx $b] + [winfo width $b] / 2}] [expr {[winfo rooty $b] + [winfo height $b] / 2}]]
    lappend o [expr {[string match $bx* $u] ? {box} : $u}]
  }
  return $o
}
