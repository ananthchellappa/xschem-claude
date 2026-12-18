## test_info_window_keeps_keyboard_in_sheet_2340.tcl -- issue 2340: the ERC's Info window
## comes up and the keyboard stays where it was.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_info_window_keeps_keyboard_in_sheet_2340
##
## WHAT THE USER MET. The key `n` (netlist) on a sheet with a loose wire: the ERC's Info
## window comes up, and the window manager gives the new window the keyboard. The next
## key typed for the sheet (`w`, `n`, Escape) did nothing there: Escape closed the Info
## window, a letter went nowhere or into the Info window's text.
##
## THE ROWS read what the NEXT KEY did on the sheet (the key `w` arms the wire tool), with
## Tk's own word for the keyboard's place beside it. A key is a real one where the X
## server can make it (real_keys.py, an Xvfb of this machine only), else one Tk hands to
## the widget that holds the keyboard. Which window gets the keyboard when a window is
## shown is the window manager's choice: every row K says which one was live, and the
## rows that need one print `skip:` where none is (with none the keyboard never left).
##
## N  no display: the door raises nothing and says the text in the log, as before.
## K  with a display: after the netlist of a sheet with a loose wire the Info window is
##    on the screen above the sheet's window and the keyboard is on the sheet: `w` arms
##    the wire tool and Escape ends it, the Info window still up; the same with the
##    keyboard on the Command window's line (it stays there, it is not put on the sheet);
##    a click in the Info window keeps the keyboard there, and its own keys work (copy,
##    Escape closes it); an Info window that is already up starts no watch.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc b_finish {} {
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
set ::autosave_backup 0

set work [test_scratch info2340]
set sheet [file join $work loose2340.sch]
set fd [open $sheet w]
puts $fd {v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
E {}
N 500 200 600 200 {lab=#net1}
C {devices/res.sym} 300 200 0 0 {name=R1 value=1k}
C {devices/lab_pin.sym} 300 170 0 0 {name=la0 lab=A}
C {devices/lab_pin.sym} 300 230 0 0 {name=lb0 lab=0}
C {devices/vsource.sym} 100 200 0 0 {name=V1 value=1}
C {devices/lab_pin.sym} 100 170 0 0 {name=l5 lab=A}
C {devices/lab_pin.sym} 100 230 0 0 {name=l6 lab=0}}
close $fd
set saved_netlist_dir $::netlist_dir
set ::netlist_dir $work
set saved_after $::show_infowindow_after_netlist
set ::show_infowindow_after_netlist onerror
xschem load $sheet

## ------------------------------------------------------------ N: every arm
check "N1 the netlist's door names the watch that keeps the keyboard where it was" \
  [expr {[string first {ase::ui::kbd_back} [info body show_infotext]] >= 0}] 1
if {![info exists ::has_x] || [info commands winfo] eq {}} {
  check "N2 no display: the netlist of a sheet with a loose wire raises nothing" \
    [catch {xschem netlist -erc} e] 0
  check "N3 no display: the door itself raises nothing" [catch {show_infotext 1}] 0
  puts "skip: K1 K2 K3 K4 K5 K6 K7 every row reads where the keyboard is on a display (no DISPLAY)"
  set ::netlist_dir $saved_netlist_dir
  set ::show_infowindow_after_netlist $saved_after
  b_finish
}

## --------------------------------------------------------- K: the keyboard (display)
proc t_wmname {} {
  set r {}
  catch {
    set id [exec sh -c {xprop -root _NET_SUPPORTING_WM_CHECK 2>/dev/null | sed 's/.*# //'}]
    set r [exec sh -c "xprop -id $id _NET_WM_NAME 2>/dev/null"]
    regexp {= "(.*)"} $r -> r
  }
  return $r
}
set WM [t_wmname]
set HAVEWM [expr {$WM ne {}}]
set WML [expr {$HAVEWM ? "window manager $WM" : {no window manager}}]
puts "say: the screen is [winfo screenwidth .]x[winfo screenheight .]; live: $WML (AUDIT_WM {[expr {[info exists ::env(AUDIT_WM)] ? $::env(AUDIT_WM) : {}}]})"
set RK [file join $here real_keys.py]
set REAL [expr {![catch {exec python3 $RK $::env(DISPLAY) probe} rkp] && [string match {real_keys: ok*} $rkp]}]
puts "say: keys are [expr {$REAL ? {real ones (the X server's)} : "Tk's (no real keys here: [string range $rkp 0 80])"}]"
proc t_until {script {bound_ms 6000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $bound_ms} {
    update
    if {[uplevel #0 $script]} { return 1 }
    after 30
  }
  return 0
}
## the watch's own timers: none left means it has ended
proc t_watch_idle {} {
  foreach id [after info] { if {[string first ase::ui::kbd_back [lindex [after info $id] 0]] >= 0} { return 0 } }
  return 1
}
proc t_kb {} { set f {} ; catch {set f [focus -displayof .]} ; return $f }
## a key as a hand types it: to the widget that holds the keyboard
proc t_key {sym} {
  if {$::REAL} {
    catch {exec python3 $::RK $::env(DISPLAY) run k:$sym w:120}
  } else {
    set f [t_kb]
    if {$f ne {}} { event generate $f <KeyPress-$sym> ; event generate $f <KeyRelease-$sym> }
  }
  update
}
## the wire tool is begun: a wire started at the pointer (the default keys), or the tool armed
## for its first click (the Cadence keys)
proc t_wire_tool {} { return [expr {([xschem get ui_state] & (1 | 65536)) != 0}] }
## the sheet's window in front, the keyboard on the sheet, the pointer on an empty place of it
proc t_on_sheet {} {
  raise . ; focus -force .drw
  event generate .drw <Motion> -warp 1 -x [expr {[winfo width .drw] / 2}] -y 20
  t_until {expr {[t_kb] eq {.drw}}} 4000
  update
}
proc t_info_down {} {
  if {[winfo exists .infotext]} { wm withdraw .infotext }
  set ::show_infowindow 0
  t_until {expr {![winfo exists .infotext] || ![winfo ismapped .infotext]}} 3000
}
## the netlist as the key `n` asks it; then the Info window on the screen and the watch at its end
proc t_netlist {} {
  xschem netlist -erc
  set up [t_until {expr {[winfo exists .infotext] && [winfo ismapped .infotext]}} 6000]
  t_until {t_watch_idle} 8000
  after 250 ; update
  return $up
}
wm deiconify . ; raise . ; update
catch {xschem zoom_full} ; update

t_info_down
t_on_sheet
set up [t_netlist]
set kb1 [t_kb]
t_key w
t_until {t_wire_tool} 1500
set armed [t_wire_tool]
t_key Escape
t_until {expr {![t_wire_tool]}} 1500
if {!$HAVEWM} {
  puts "skip: K1 K2 no window manager is live: nothing gives a new window the keyboard (it read `$kb1`, the wire tool armed: $armed)"
} else {
  check "K1 ($WML) after the netlist the Info window is up and the keyboard is on the sheet: `w` arms the wire tool" \
    [list $up $kb1 $armed] {1 .drw 1}
  check "K2 ($WML) Escape then ends the wire tool on the sheet, and the Info window is still on the screen, above the sheet's window" \
    [list [t_wire_tool] [winfo ismapped .infotext] \
          [expr {[lsearch -exact [wm stackorder .] .infotext] > [lsearch -exact [wm stackorder .] .]}]] {0 1 1}
}

## the keyboard on the Command window's line: it stays there
if {![winfo exists .ciw.c.e] || !$HAVEWM} {
  puts "skip: K3 [expr {$HAVEWM ? {no Command window in this session} : {no window manager is live}}]"
} else {
  t_info_down
  catch {wm deiconify .ciw} ; raise .ciw ; focus -force .ciw.c.e
  t_until {expr {[t_kb] eq {.ciw.c.e}}} 4000
  set up [t_netlist]
  check "K3 ($WML) the keyboard on the Command window's line when the netlist is asked: it stays there" \
    [list $up [t_kb]] {1 .ciw.c.e}
}

## the hand goes to the Info window: a click in it while the watch still looks
if {!$HAVEWM} {
  puts "skip: K4 no window manager is live"
} else {
  t_info_down
  t_on_sheet
  xschem netlist -erc
  t_until {expr {[winfo ismapped .infotext]}} 6000
  event generate .infotext.f1.text <ButtonPress-1> -x 20 -y 8
  event generate .infotext.f1.text <ButtonRelease-1> -x 20 -y 8
  focus -force .infotext.f1.text
  t_until {t_watch_idle} 8000
  after 250 ; update
  check "K4 ($WML) a click in the Info window while it comes up: the keyboard stays in it" \
    [t_kb] .infotext.f1.text
}
## its own keys there: copy, and Escape closes it
if {![winfo ismapped .infotext]} { t_info_down ; t_on_sheet ; t_netlist }
focus -force .infotext.f1.text
t_until {expr {[t_kb] eq {.infotext.f1.text}}} 4000
.infotext.f1.text tag add sel 1.0 1.5
set want [.infotext.f1.text get 1.0 1.5]
clipboard clear ; clipboard append none2340
t_key Control_L+c
if {!$REAL} { event generate .infotext.f1.text <<Copy>> ; update }
t_until {expr {![catch {clipboard get} c] && $c eq $::want}} 2000
set copied [expr {![catch {clipboard get} c] && $c eq $want}]
t_key Escape
t_until {expr {![winfo ismapped .infotext]}} 2000
check "K5 ($WML) with the keyboard in the Info window its own keys work: copy, and Escape closes it" \
  [list $copied [winfo ismapped .infotext] $::show_infowindow] {1 0 0}

## an Info window that is already on the screen: nothing is shown anew, no watch begins
t_on_sheet
set ::show_infowindow 1 ; wm deiconify .infotext
t_until {expr {[winfo ismapped .infotext]}} 4000
t_until {t_watch_idle} 8000
t_on_sheet
xschem netlist -erc
set began [expr {![t_watch_idle]}]
update
check "K6 ($WML) an Info window that is up already: the netlist begins no watch, the keyboard is on the sheet" \
  [list $began [t_kb]] {0 .drw}

## with no window manager the keyboard never leaves: said on every arm that has a display
t_info_down
t_on_sheet
set up [t_netlist]
check "K7 ($WML) the keyboard is on the sheet after the netlist" [list $up [t_kb]] {1 .drw}

t_info_down
set ::netlist_dir $saved_netlist_dir
set ::show_infowindow_after_netlist $saved_after
b_finish
