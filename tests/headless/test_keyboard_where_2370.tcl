## File: tests/headless/test_keyboard_where_2370.tcl
## The rows of `test_keyboard_where` (tests/headless/scratch.tcl; issue 2370): how a row reads
## where the keyboard is when it expects it in one widget. The window manager hands the keyboard
## over in its own time; the helper waits for the widget a row expects, bounded, and answers
## where the keyboard IS at the end of the wait.
##
##   K0   WITHOUT A DISPLAY: the empty string, at once, no error
##   K1   the keyboard already there: the widget, at once, the event loop not entered
##   K2   the keyboard handed over LATE (a timer of the row gives it a while after the helper was
##        asked): waited for, and read at the widget
##   K3   the keyboard never comes: the answer is the widget that has it, not the one expected,
##        and it comes when the bound is over
##   K4   the keyboard with ANOTHER PROGRAM at the end of the wait: the empty string
##   K5   a wait that failed asked and gave nothing: the helper's own calls, the windows' order
##        and the keyboard's place
##   K6   a wait that failed left no timer of the helper's, and the suite watchdog still waits
##   K7   an empty name is an error
##   K8   the bound when none is given
##   H1   the test home and the X pointer as this suite found them
##
## The late hand-over is made by a timer INSIDE the row. Nothing here loads the machine.
## A row whose wait is meant to fail arms a rescue first (`kw_rescue`): well after the wait's
## bound the row itself gives the keyboard to the widget asked for, so that a helper with no
## bound of its own comes back, late and with that widget, and the row is red instead of
## standing until the driver's timeout. Each such row says whether its rescue ran.
##
## Run: tests/headless/run_suites.sh [--nogui|--logdir] test_keyboard_where_2370
source [file join [file dirname [info script]] scratch.tcl]

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}
set GUI [expr {[llength [info commands winfo]] > 0 && [info exists has_x]}]
set S [test_scratch kbdwhere2370]

## THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM (as the suites of issues 2358 and
## 2359 do it): this suite's own xschem keeps no window places, the pointer is never moved, the
## other program of row K4 writes no file. The listing is taken of a TEST home only (the
## harness's throwaway, or the folder a person named for it): a person's own home is not walked.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
  if {!$::home_is_test} { return {} }
  set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
      if {[file tail $p] in {. ..} || [string first $::S [file normalize $p]] == 0} continue
      set n [string range $p [expr {[string length $home] + 1}] end]
      if {[file type $p] eq {directory}} { lappend todo $p ; lappend o [list $n/ - -] ; continue }
      set h - ; catch { set f [open $p r] ; fconfigure $f -translation binary ; set h [format %08x [zlib crc32 [read $f]]] ; close $f }
      set z - ; catch {set z [file size $p]}
      lappend o [list $n $z $h]
    }
  }
  return [lsort $o]
}
proc home_diff {a b} {
  set o {}
  foreach e $a { set was([lindex $e 0]) $e }
  foreach e $b {
    set n [lindex $e 0]
    if {![info exists was($n)]} { lappend o [list + {*}$e] } elseif {$was($n) ne $e} { lappend o [list ~ {*}$e was {*}[lrange $was($n) 1 2]] }
    unset -nocomplain was($n)
  }
  foreach n [lsort [array names was]] { lappend o [list - $n] }
  return $o
}
proc pointer_at {} { set xy {} ; if {$::GUI} { catch {set xy [winfo pointerxy .]} } ; return $xy }
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]
proc ::store_geom {args} {}

proc kw_finish {} {
  global fail npass GUI
  if {!$::home_is_test} {
    puts "skip: H1 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
  } else {
    check "H1 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home; the pointer)" \
      [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
  }
  set floor [expr {$GUI ? 7 : 3}]
  if {$npass + $fail < $floor} {
    puts "FAIL: KFLOOR ran [expr {$npass + $fail}] checks, below the floor of $floor : FAIL"
    incr fail
  }
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

## whether the event loop was entered between kw_mark and kw_marked: a timer that is due at
## once runs at the first turn of the event loop and not before
proc kw_mark {} { set ::kw_ran 0 ; set ::kw_mark_id [after 0 {set ::kw_ran 1}] }
proc kw_marked {} { catch {after cancel $::kw_mark_id} ; return $::kw_ran }

# ---- both arms: the name, the bound ----------------------------------------------------------
check "K7 AN EMPTY NAME IS AN ERROR: the helper waits for the ONE widget a row expects; asked with no widget it raises and says so (raised; the sentence names the cure)" \
  [list [catch {test_keyboard_where {}} r] [string match {*name the widget the row expects*} $r]] {1 1}
check "K8 THE BOUND WHEN NONE IS GIVEN (the helper's second argument has a default; milliseconds)" \
  [list [info default test_keyboard_where bound_ms d] $d] {1 4000}

if {!$GUI} {
  # ---- the arm without a display ---------------------------------------------------------------
  kw_mark
  set t0 [clock milliseconds]
  set rc [catch {test_keyboard_where .kwa.e 20000} r]
  set dt [expr {[clock milliseconds] - $t0}]
  check "K0 WITHOUT A DISPLAY (`focus` is no command there) there is no keyboard to wait for: the helper answers the empty string, at once, with no error, whatever the bound (raised; the answer; the event loop was entered; it took under a second of a bound of twenty)" \
    [list $rc $r [kw_marked] [expr {$dt < 1000}]] {0 {} 0 1}
  puts "skip: K1 K2 K3 K4 K5 K6 the keyboard among windows (no display: no window, no window manager, no keyboard to hand over; row K0 is this arm's)"
  kw_finish
}
puts "skip: K0 the helper's answer where there is no display (this arm has one; the arm without a display runs it: tests/headless/run_suites.sh --nogui test_keyboard_where_2370)"

# ---- the rows' own tools (none of them is the helper) ------------------------------------------
proc kw_pause {ms} { set ::kw_p 0 ; after $ms {set ::kw_p 1} ; vwait ::kw_p }
# the keyboard put into a widget by the ROW (the helper never does that): asked for until it has
# been there at two looks a quarter of a second apart, bounded; 1 when it is there
proc kw_settle {w {ms 10000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {[focus -displayof .] ne $w} { catch {focus -force $w} ; update }
    if {[focus -displayof .] eq $w} { kw_pause 250 ; if {[focus -displayof .] eq $w} { return 1 } } else { kw_pause 100 }
  }
  return 0
}
# the late hand-over: the keyboard is asked for at <w> again and again until it is there, and no
# longer once the row has read (::kw_late_on)
proc kw_late {w n} {
  if {!$::kw_late_on} return
  catch {focus -force $w}
  if {[focus -displayof .] ne $w && $n > 0} { after 200 [list kw_late $w [expr {$n - 1}]] }
}
# the rescue of a row whose wait is meant to fail (the file's header)
set ::kw_rescued 0 ; set ::kw_resc {}
proc kw_rescue {w after_ms} { set ::kw_rescued 0 ; set ::kw_resc [after $after_ms [list kw_rescue_give $w 60]] }
proc kw_rescue_give {w n} {
  set ::kw_rescued 1
  catch {focus -force $w}
  if {[focus -displayof .] ne $w && $n > 0} { set ::kw_resc [after 200 [list kw_rescue_give $w [expr {$n - 1}]]] }
}
proc kw_rescue_off {} { catch {after cancel $::kw_resc} ; return $::kw_rescued }
# every call the HELPER makes of a command that could give the keyboard, restack a window or
# leave a timer, with what `after` answered; calls made by anything else pass unrecorded
set ::kw_spied {focus raise lower wm grab update after}
proc kw_spy_on {} {
  set ::kw_calls {} ; set ::kw_timers {}
  foreach c $::kw_spied {
    rename ::$c ::kw_real_$c
    proc ::$c {args} [string map [list @C@ $c] {
      set who {} ; catch {set who [lindex [info level -1] 0]}
      set mine [string match *test_keyboard_where $who]
      if {$mine} { lappend ::kw_calls [list @C@ {*}$args] }
      set rc [catch {uplevel 1 [list ::kw_real_@C@ {*}$args]} r o]
      if {$mine && {@C@} eq {after} && $rc == 0 && [string match after#* $r]} { lappend ::kw_timers $r }
      return -options $o $r
    }]
  }
}
proc kw_spy_off {} { foreach c $::kw_spied { rename ::$c {} ; rename ::kw_real_$c ::$c } }

# two small windows of the suite's own, away from the pointer (which is never moved: a window
# that comes or goes under it would hand the sheet an <Enter>, and the sheet takes the keyboard then)
lassign [winfo pointerxy .] px py
set bx [expr {$px < 700 ? 900 : 30}] ; set by [expr {$py < 380 ? 420 : 30}]
foreach {w dy} {.kwa 0 .kwb 110} {
  toplevel $w ; wm title $w "keyboard-where $w" ; entry $w.e ; pack $w.e -padx 8 -pady 8
  wm geometry $w +$bx+[expr {$by + $dy}]
}
update
set t0 [clock milliseconds]
while {!([winfo ismapped .kwa] && [winfo ismapped .kwb]) && [clock milliseconds] - $t0 < 10000} { kw_pause 50 }
puts "say: window manager [expr {[catch {exec timeout 5 xprop -root _NET_SUPPORTING_WM_CHECK 2>@1} r] ? {not read} : ([regexp {window id # (0x[0-9a-fA-F]+)} $r] ? {present} : {none})}]; the suite's two windows at +$bx+$by, the pointer at $px,$py"

# ---- K1: already there ---------------------------------------------------------------------
set there [kw_settle .kwa.e]
kw_mark
set t0 [clock milliseconds]
set a [test_keyboard_where .kwa.e]
set dt [expr {[clock milliseconds] - $t0}]
check "K1 THE KEYBOARD ALREADY IN THE WIDGET A ROW EXPECTS: the answer is that widget and it comes AT ONCE, the event loop is not entered (the row's own give put it there; the answer; the event loop was entered; it took under a second)" \
  [list $there $a [kw_marked] [expr {$dt < 1000}]] {1 .kwa.e 0 1}

# ---- K2: handed over late --------------------------------------------------------------------
set there [kw_settle .kwa.e]
set before [focus -displayof .]
set ::kw_late_on 1 ; after 600 {kw_late .kwb.e 60}
kw_mark
set a [test_keyboard_where .kwb.e 15000]
set ::kw_late_on 0
check "K2 THE KEYBOARD HANDED OVER LATE (it is in another window when the helper is asked; a timer of the row gives it to the widget a while later, as a slow window manager does): the helper waits and answers the widget (the row's own give; where the keyboard was when the helper was asked; the answer; the event loop was entered)" \
  [list $there $before $a [kw_marked]] {1 .kwa.e .kwb.e 1}

# ---- K3: never comes -------------------------------------------------------------------------
set there [kw_settle .kwa.e]
kw_rescue .kwb.e 4200
set t0 [clock milliseconds]
set a [test_keyboard_where .kwb.e 1200]
set dt [expr {[clock milliseconds] - $t0}]
set resc [kw_rescue_off]
check "K3 THE KEYBOARD NEVER COMES to the widget asked for (it stays in another window of xschem): the answer is the widget that HAS it, not the one expected, and it comes when the bound is over and not long after (the row's own give; the answer; the answer is where the keyboard is; a bound of 1200 ms: the wait took that and under 2500 ms more; the row's rescue ran)" \
  [list $there $a [expr {$a eq [focus -displayof .]}] [expr {$dt >= 1200 && $dt < 3700}] $resc] {1 .kwa.e 1 1 0}
if {$resc} { puts "why: K3 the helper came back only after the row's rescue gave the keyboard to the widget, [expr {$dt}] ms after it was asked: its own bound did not end the wait" }

# ---- K5, K6: a wait that failed asked and gave nothing, and left no timer ------------------------
raise .kwb ; update ; raise .kwa ; update
set there [kw_settle .kwa.e]
set so0 [wm stackorder .] ; set f0 [focus -displayof .]
kw_rescue .kwb.e 4200
kw_spy_on
set rc [catch {test_keyboard_where .kwb.e 800} a]
kw_spy_off
set resc [kw_rescue_off]
set so1 [wm stackorder .] ; set f1 [focus -displayof .]
set asked {} ; set made 0
foreach c $::kw_calls { if {[lindex $c 0] eq {after}} { incr made } elseif {[lsearch -exact $asked $c] < 0} { lappend asked $c } }
check "K5 A WAIT THAT FAILED ASKED AND GAVE NOTHING: of the commands that give the keyboard, restack a window or run the event loop by themselves (focus, raise, lower, wm, grab, update) the helper called one, the question where the keyboard is; the windows stand in the order they stood in and the keyboard is where it was (the row's own give; raised; the answer; those calls of the helper, each once; the windows' order is as before; the keyboard's place before; after; the row's rescue ran)" \
  [list $there $rc $a $asked [expr {$so1 eq $so0}] $f0 $f1 $resc] [list 1 0 .kwa.e [list {focus -displayof .}] 1 .kwa.e .kwa.e 0]
set left {} ; foreach id $::kw_timers { if {[lsearch -exact [after info] $id] >= 0} { lappend left $id } }
set wd 0 ; foreach id [after info] { if {[lindex [after info $id] 0] eq {::__wd_fire}} { set wd 1 } }
check "K6 A WAIT THAT FAILED LEFT NO TIMER OF THE HELPER'S, AND THE SUITE WATCHDOG STILL WAITS: the helper waits on timers of its own (it made some), none of them is waiting after it came back, and the watchdog's timer is where scratch.tcl put it (the helper made a timer; its timers still waiting; the watchdog's timer waits as its budget says)" \
  [list [expr {$made > 0}] $left [expr {$wd == ($::__wd_budget > 0)}]] {1 {} 1}

# ---- K4: the keyboard with another program -----------------------------------------------------
## ANOTHER PROGRAM on the same display: a `wish` of the row's own, in a window away from the
## pointer. It takes the keyboard when the row says and ends when its input closes, or at a
## deadline of its own.
set ::kw_oth {}
proc kw_other_up {} {
  set sh [auto_execok wish]
  if {$sh eq {}} { return {no wish on this machine} }
  set up [file join $::S other.up]
  set f [file join $::S other.tcl]
  set fd [open $f w]
  puts $fd [string map [list @GEO@ +$::bx+[expr {$::by + 220}]] {
    wm title . keyboard-where-other ; wm geometry . 160x60@GEO@
    after 120000 exit
    fileevent stdin readable { if {[gets stdin l] < 0} { exit } ; catch {eval $l} }
    update ; after 200 ; update
    close [open [lindex $argv 0] w]
  }]
  close $fd
  if {[catch {set ::kw_oth [open "|[list {*}$sh $f $up] >/dev/null 2>/dev/null" w]} e]} { set ::kw_oth {} ; return "the other program did not start: $e" }
  set t0 [clock milliseconds]
  while {![file exists $up] && [clock milliseconds] - $t0 < 10000} { kw_pause 100 }
  if {![file exists $up]} { return {the other program's window did not come within 10 s} }
  if {[catch {puts $::kw_oth {raise . ; focus -force . ; update} ; flush $::kw_oth} e]} { return "the other program could not be told to take the keyboard: $e" }
  set t0 [clock milliseconds]
  while {[focus -displayof .] ne {} && [clock milliseconds] - $t0 < 10000} { kw_pause 100 }
  kw_pause 300
  if {[focus -displayof .] ne {}} { return "the keyboard did not leave xschem within 10 s (it is in [focus -displayof .])" }
  return {}
}
proc kw_other_gone {} { catch {close $::kw_oth} ; set ::kw_oth {} }
set there [kw_settle .kwa.e]
set why [kw_other_up]
if {$why ne {}} {
  kw_other_gone
  puts "skip: K4 the keyboard with another program at the end of the wait ($why)"
} else {
  kw_rescue .kwa.e 4200
  set t0 [clock milliseconds]
  set a [test_keyboard_where .kwa.e 800]
  set dt [expr {[clock milliseconds] - $t0}]
  set resc [kw_rescue_off]
  set f1 [focus -displayof .]
  kw_other_gone
  check "K4 THE KEYBOARD WITH ANOTHER PROGRAM AT THE END OF THE WAIT (a window of a second program took it; no window of this xschem has it): the answer is the EMPTY STRING, not the widget expected and not the widget that had the keyboard last (the row's own give before the other program came; the answer; the keyboard's place after, as Tk says it; a bound of 800 ms: the wait took that and under 2500 ms more; the row's rescue ran)" \
    [list $there $a $f1 [expr {$dt >= 800 && $dt < 3300}] $resc] {1 {} {} 1 0}
}

catch {destroy .kwa} ; catch {destroy .kwb} ; update
kw_finish
