# test_replayed_quit_box_takes_keyboard_2227.tcl -- issue 2227: the box at a replayed quit
# line takes the keyboard itself.
#
# A session's log begins with the line that raises the Library Manager, and that window gives
# the keyboard to its list, once at the line and once more at the next idle moment
# (libmgr::raise_to_front, libmgr::refocus). The replay runs its lines with no idle moment
# between them, so the box `Ask Save` of the log's quit line came up with the keyboard in the
# Library Manager's list: y, n, Return and Escape went there and did nothing; the box took
# clicks only. Now every box `Ask Save` takes the keyboard itself, when it is on the screen
# and once more at the next idle moment, and gives it back as it goes (ask_save,
# ask_save_kbd_back; the repair pass took the first pass's condition away).
#
# A display only (the box is a window). The REAL box; `exit` is a stand-in that counts.
# A key is generated on the main window with the pointer's place and a time: Tk hands a
# generated key to the widget that holds the keyboard, as the server does with a typed one.
#   K1  the log's first line raises the Library Manager, the quit line asks: the keyboard is
#       in the box; `n` answers No: xschem ends once
#   K2  Escape answers Cancel: the replay stops, the door's sentence
#   K3  Return answers Yes: the sheet is saved, xschem ends once
#   K4  y answers Yes
#   K5  how the box takes the keyboard, at a Quit by hand and at the replayed quit line
#       alike: one or two plain `focus` calls, never -force
#   K7  every box (the repair pass): File > `Quit Xschem` by hand with the keyboard in the
#       Library Manager's list: the box has it, and gives it back to that list when gone
#   K9  another caller of the box (File > `Clear Schematic`): the same
#       (the box about a cell's own schematic: row T4 of the suite of issue 2196)
#   K6  two tabs with an edit each: both boxes of the quit line have the keyboard
# A box that a key did not answer within its bound is answered by a click on Cancel and the
# row says so (the way out of a box the row did not expect).
source [file join [file dirname [info script]] scratch.tcl]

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
    t_real_exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  t_real_exit 1
}
set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch replayed_quit_keyboard_2227]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
rename ::exit ::t_real_exit
proc ::exit {args} { incr ::EXITS ; return }
set ::EXITS 0

if {!$GUI} {
  puts "skip: K1 K2 K3 K4 K5 K6 K7 K9 K10 R1 R2 R3 R4 R5 R6 the keyboard at the box of a replayed quit line (no display: no box comes up)"
  t_finish
}

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TBTEXT "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/res} 300 0 0 0 {name=R2 value=2k}"
set OTHERTEXT "$head\nC {devices/res} 100 0 0 0 {name=R7 value=7k}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TB    [file join $scratch tb.sch]
set OTHER [file join $scratch other.sch]
# a session's log as it begins and ends: the Library Manager's line first, the quit line last
set LOGS [file join $scratch session.log]
wfile $LOGS "# xschem action log\nxschem library_manager\nxschem unselect_all\nxschem exit closewindow force\nset ::T_AFTER 1"

proc idx {nm} {
  set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
  }
  return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc saved_has {file nm} { return [regexp "name=$nm\\M" [rbin $file]] }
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
  xschem set_modify 0
  xschem clear force
  foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
  wfile $::TB $::TBTEXT ; wfile $::OTHER $::OTHERTEXT
  foreach f [list $::TB $::OTHER] { file mtime $f [expr {[clock seconds] - 100}] }
  set ::autosave_backup 1
  xschem load $::TB
  xschem unselect_all
  unset -nocomplain ::T_AFTER
}
catch {ciw_create} ; update
proc said_mark {} { set ::T_CIW0 [.ciw.l.t index end-1c] }
proc said {} {
  set out {}
  foreach l [split [.ciw.l.t get $::T_CIW0 end-1c] \n] { if {[string match {# replay*} $l]} { lappend out $l } }
  return $out
}
set SENT "# replay stopped at the quit line of {%s}: Quit was not carried out, xschem stays open; the lines before it have been applied"

# A key as a hand types it: at the pointer's place, with a time (a press with no time on it
# can read as a repeat of a held key: ask_save_key). Generated on the main window: Tk hands
# it to the widget that holds the keyboard.
set ::t_time 5000
proc t_key {k} {
  lassign [winfo pointerxy .] X Y
  incr ::t_time 700
  event generate . <KeyPress> -keysym $k -rootx $X -rooty $Y -time $::t_time
  incr ::t_time 60
  event generate . <KeyRelease> -keysym $k -rootx $X -rooty $Y -time $::t_time
}
# Every box `.dialog` that comes up: written down (its title, the widget that holds the
# keyboard, its toplevel), then the next key of ::KEYS is typed. A box still up 3 s after its
# key is answered by a click on Cancel (or No where there is no Cancel) and noted `clicked`.
set ::BOXES {} ; set ::KEYS {}
proc t_poll {t0} {
  if {[winfo exists .dialog] && [winfo ismapped .dialog] && [winfo exists .dialog.f1.b1]} {
    ## (a second box can be up before this poll has seen the first one gone: the box is known by its window's id)
    set id [winfo id .dialog]
    if {![info exists ::t_sight] || $::t_boxid ne $id} { set ::t_boxid $id ; set ::t_sight [clock milliseconds] ; set ::t_keyed 0 ; after 250 [list t_poll $t0] ; return }
    if {!$::t_keyed} {
      set ::t_keyed 1
      set f {} ; catch {set f [focus -displayof .]}
      set k [lindex $::KEYS 0] ; set ::KEYS [lrange $::KEYS 1 end]
      lappend ::BOXES [list [wm title .dialog] $f $k]
      if {$k ne {}} { t_key $k }
    } elseif {[clock milliseconds] - $::t_sight > 3000} {
      lset ::BOXES end [concat [lindex $::BOXES end] clicked]
      if {[winfo exists .dialog.f1.b2]} { .dialog.f1.b2 invoke } else { .dialog.f1.b3 invoke }
    }
  } else {
    unset -nocomplain ::t_sight
  }
  if {[clock milliseconds] - $t0 < 30000 && $::t_polling} { after 80 [list t_poll $t0] }
}
# a door pressed with the keys its boxes get: {what the door answered, the boxes, the ends}
proc press {keys script} {
  set ::BOXES {} ; set ::KEYS $keys ; set ::EXITS 0 ; set ::t_polling 1
  unset -nocomplain ::t_sight
  said_mark
  after 80 [list t_poll [clock milliseconds]]
  if {[catch {uplevel #0 $script} r]} { set r "RAISED:[string range $r 0 160]" }
  set ::t_polling 0
  catch {update}
  return [list $r $::BOXES $::EXITS]
}

if {[catch {

# the Library Manager is up, as it is after every start in the user's form
catch {xschem library_manager} ; update
set t0 [clock milliseconds]
while {![winfo exists .libmgr] || ![winfo ismapped .libmgr]} { update ; after 50 ; if {[clock milliseconds] - $t0 > 10000} break }
set LB .libmgr.pw.lib.lb
puts "say: the Library Manager is up: [expr {[winfo exists .libmgr] && [winfo ismapped .libmgr]}]; its list: [winfo exists $LB]; the screen [winfo screenwidth .]x[winfo screenheight .]"

fresh ; del R2
set r [press {n} [list replay_action_log_run $LOGS]]
check "K1 A SESSION'S LOG (its first line raises the Library Manager) given to the door over an unsaved edit: ONE box `Ask Save`, and the keyboard is IN THE BOX when it is up, not in the Library Manager's list; the key `n` answers No: xschem ends once, the saved file keeps the device the edit deleted (the boxes: title, the widget with the keyboard, the key typed; ends of xschem; R2 in the saved file)" \
  [list [lindex $r 1] [lindex $r 2] [saved_has $TB R2]] [list {{{Ask Save} .dialog n}} 1 1]

fresh ; del R2
set r [press {Escape} [list replay_action_log_run $LOGS]]
check "K2 Escape answers Cancel: the door answers 0 and says its sentence, xschem is not ended, the sheet keeps its edit and its mark, the file's next line did not run (the door's answer; the boxes; ends; R2 on the sheet; modified; the next line ran; the sentences)" \
  [list [lindex $r 0] [lindex $r 1] [lindex $r 2] [has R2] [xschem get modified] [info exists ::T_AFTER] [said]] \
  [list 0 {{{Ask Save} .dialog Escape}} 0 0 1 0 [list [format $SENT $LOGS]]]

set r [press {Return} [list replay_action_log_run $LOGS]]
check "K3 Return answers Yes: the sheet is saved with its edit, xschem ends once (the boxes; ends; R2 in the saved file; R1 in it)" \
  [list [lindex $r 1] [lindex $r 2] [saved_has $TB R2] [saved_has $TB R1]] [list {{{Ask Save} .dialog Return}} 1 0 1]

fresh ; del R1
set r [press {y} [list replay_action_log_run $LOGS]]
check "K4 the key `y` answers Yes: saved, xschem ends once (the boxes; ends; R1 in the saved file)" \
  [list [lindex $r 1] [lindex $r 2] [saved_has $TB R1]] [list {{{Ask Save} .dialog y}} 1 0]

# ONLY THE BOX AT A REPLAYED QUIT LINE: the `focus` calls made while a box is up, read
# through a recorder around the real command (the calls that GIVE the keyboard to the box;
# `focus -displayof` and `focus -lastfor` only ask where it is)
rename ::focus ::t_real_focus
proc ::focus {args} { if {[lindex $args end] eq {.dialog} && [lindex $args 0] ni {-displayof -lastfor}} { lappend ::FOCUSED $args } ; return [uplevel 1 [linsert $args 0 ::t_real_focus]] }
fresh ; del R2
catch {xschem library_manager} ; update
set ::FOCUSED {}
set r [press {{}} {quit_xschem}]
set by_hand $::FOCUSED
set ::FOCUSED {}
set r2 [press {{}} [list replay_action_log_run $LOGS]]
set at_line $::FOCUSED
rename ::focus {} ; rename ::t_real_focus ::focus
check "K5 HOW THE BOX TAKES THE KEYBOARD, at File > `Quit Xschem` by hand and at the replayed quit line alike: by `focus` without `-force`, when it is up and once more at the next idle moment, and no other call gives it the keyboard (the box of the Quit by hand: its title; `focus` calls on the box there: how many, at most two, each the plain call; the same at the replayed line)" \
  [list [lindex [lindex [lindex $r 1] 0] 0] [expr {[llength $by_hand] >= 1 && [llength $by_hand] <= 2}] [lsort -unique $by_hand] [expr {[llength $at_line] >= 1 && [llength $at_line] <= 2}] [lsort -unique $at_line]] [list {Ask Save} 1 .dialog 1 .dialog]

# EVERY BOX (the repair pass, ruling 4): the keyboard in the Library Manager's list, as it is
# after every start in the user's form, and a door of the hand asks its box
# WHERE THE KEYBOARD IS ONCE A BOX HAS GONE IS WAITED FOR WITH A BOUND, never read at once
# (rows K7 and K9): the window manager hands the keyboard back in its own time, and for a
# moment it is in NO window of this xschem (row K9 read that moment once, in a whole
# regression on a busy machine). A loop on `update` with a deadline, and ONLY THAT EMPTY
# READING IS WAITED THROUGH: the first widget of this xschem that holds the keyboard is the
# row's answer, the expected one or another (a keyboard that goes to the sheet first and
# comes back later is a detour a typed key would fall into: the row is red and names the
# widget). When the deadline is over with the keyboard still nowhere the row is red and
# says so.
proc kbd_now {} { return [focus -displayof .] }
proc kbd_back {row w {ms 3000}} {
  if {[info exists ::env(T_2227_READ_AT_ONCE)]} { return [kbd_now] }
  set t0 [clock milliseconds]
  while {1} {
    update
    set f [kbd_now]
    if {$f ne {}} { break }
    if {[clock milliseconds] - $t0 >= $ms} { break }
    after 50
  }
  if {$f ne $w} { puts "say: $row: after [expr {[clock milliseconds] - $t0}] ms the keyboard was in {$f}, not in {$w}" }
  return $f
}
## (the ways to see what the wait of rows K7 and K9 does, each an environment switch, off by
## default. T_2227_KBD_NOWHERE=<ms>: for <ms> after a row begins to look, the READING is the
## empty one (the moment the flake showed; it cannot be made on this display, so the row's
## own reading is stood in for): the rows wait through it, and are red when it outlasts the
## bound. T_2227_KBD_LATE=<ms>: the box does not give the keyboard back as it goes; the
## keyboard goes to the sheet and comes to where it was <ms> later: the rows are red and name
## the sheet. T_2227_READ_AT_ONCE=1 reads at once, as the rows did.)
if {[info exists ::env(T_2227_KBD_NOWHERE)]} {
  proc kbd_now {} {
    if {![info exists ::t_nowhere]} { set ::t_nowhere [clock milliseconds] }
    if {[clock milliseconds] - $::t_nowhere < $::env(T_2227_KBD_NOWHERE)} { return {} }
    return [focus -displayof .]
  }
  puts "say: T_2227_KBD_NOWHERE is set: rows K7 and K9 read the keyboard as nowhere for $::env(T_2227_KBD_NOWHERE) ms"
}
if {[info exists ::env(T_2227_KBD_LATE)]} {
  rename ::ask_save_kbd_back ::t_real_kbd_back
  proc ::ask_save_kbd_back {w was} {
    if {$w ne {.dialog}} { return }
    catch {focus -force .drw}
    set ::t_late [after $::env(T_2227_KBD_LATE) [list catch [list focus -force $was]]]
  }
  puts "say: T_2227_KBD_LATE is set: for rows K7 and K9 the keyboard comes back $::env(T_2227_KBD_LATE) ms after the box has gone[expr {[info exists ::env(T_2227_READ_AT_ONCE)] ? {; T_2227_READ_AT_ONCE is set: the rows read at once} : {}}]"
}
fresh ; del R2
catch {xschem library_manager} ; update
catch {focus -force $LB} ; update
set was [test_keyboard_where $LB]
set r [press {Escape} {quit_xschem}]
check "K7 EVERY BOX: File > `Quit Xschem` by hand with the keyboard in the Library Manager's list (nothing clicked since the start): the box has the keyboard, Escape answers Cancel, nothing ends, and when the box has gone the keyboard is back where it was, in the Library Manager's list (the widget with the keyboard before; the boxes; ends; the widget with the keyboard after)" \
  [list $was [lindex $r 1] [lindex $r 2] [kbd_back K7 $LB]] [list $LB {{{Ask Save} .dialog Escape}} 0 $LB]
unset -nocomplain ::t_nowhere
if {[info exists ::env(T_2227_KBD_LATE)]} { catch {after cancel $::t_late} }

catch {focus -force $LB} ; update
set r [press {Escape} {xschem clear schematic}]
set txt [lindex [lindex [lindex $r 1] 0] 0]
check "K9 EVERY BOX, another caller: File > `Clear Schematic` (`xschem clear schematic`) over the unsaved edit, the keyboard in the Library Manager's list: its box has the keyboard, Escape answers Cancel: the sheet keeps its edit and its mark, and the keyboard is back in the Library Manager's list (the boxes; R2 on the sheet; modified; the widget with the keyboard after)" \
  [list [lindex $r 1] [has R2] [xschem get modified] [kbd_back K9 $LB]] [list {{{Ask Save} .dialog Escape}} 0 1 $LB]
if {[info exists ::env(T_2227_KBD_LATE)]} { catch {after cancel $::t_late} ; rename ::ask_save_kbd_back {} ; rename ::t_real_kbd_back ::ask_save_kbd_back ; catch {focus -force $LB} ; update }

# ---- REAL KEYS (the last pass: ruling 1, rows R1 to R6; ruling 4, row K10) ----------------
# Keys made by the X server (real_keys.py, XTEST): they go where a hand's keys go. A key that
# Tk generates is handed to the widget Tk believes has the keyboard.
set RK [file join $here real_keys.py]
set REAL [expr {![catch {exec python3 $RK $::env(DISPLAY) probe} rkp] && [string match {real_keys: ok*} $rkp]}]
# RK0: the helper types only on an Xvfb of this machine. Real keys on any other server (the screen
# somebody works at, WSLg's own, a remote one) would land in that person's windows: it refuses before
# it loads a library or opens a display, whatever the suite was started on.
if {[catch {exec python3 -c {print(1)}}]} {
  puts "skip: RK0 the refusal of real_keys.py needs python3"
} else {
  set rk0 {}
  foreach d {127.0.0.1:99 :59999 {}} {
    lappend rk0 [list [catch {exec python3 $RK $d probe} o] [string match {real_keys: refused*} $o]]
  }
  check "RK0 real_keys.py refuses a display that is not an Xvfb of this machine before it opens anything: a display with a host, a number no Xvfb runs, an empty name" \
    $rk0 {{1 1} {1 1} {1 1}}
}
## (the way back of ruling 1, to see rows R1 to R6 red: the box takes the keyboard from a line of text too)
if {[info exists ::env(T_2227_BOX_TAKES_FROM_TEXT)]} { set ::ask_save_typing_classes {} ; puts "say: T_2227_BOX_TAKES_FROM_TEXT is set: the box takes the keyboard from a line of text too" }
if {!$REAL} {
  puts "skip: K10 R1 R2 R3 R4 R5 R6 rows typed with real keys need python3 and the X server's XTEST ($rkp)"
} else {
  bind T_Land <KeyPress> {lappend ::LANDED [list %W %K]}
  bindtags $LB [linsert [bindtags $LB] 0 T_Land]
  bindtags .ciw.c.e [linsert [bindtags .ciw.c.e] 0 T_Land]
  proc t_wait {ms} { set ::t_w 0 ; after $ms {set ::t_w 1} ; vwait ::t_w }
  # where the keyboard must be before a row types: asked for, then waited for with a bound
  proc t_kbd_at {w} {
    catch {wm deiconify [winfo toplevel $w]} ; catch {raise [winfo toplevel $w]}
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < 5000} {
      catch {focus -force $w} ; update ; t_wait 150
      if {[focus -displayof .] eq $w} { break }
    }
    return [focus -displayof .]
  }
  # the state a row reads while a box is (or is not) up: {the box is up, its title, the
  # Command window's line, R2 on the sheet, modified, the sheet, R2 in the saved file}
  proc t_state {} {
    set up [expr {[winfo exists .dialog] && [winfo ismapped .dialog]}]
    return [list $up [expr {$up ? [wm title .dialog] : {}}] [string trim [.ciw.c.e get 1.0 end-1c]] \
      [has R2] [xschem get modified] [file tail [xschem get schname]] [saved_has $::TB R2]]
  }
  # real keys typed by a hand that does not wait (the items of real_keys.py `run`), read
  # <ms> later; then the box, if one is up, is answered Cancel by its button
  proc t_hand {items ms {timer {}}} {
    set ::T_SEEN {} ; set ::LANDED {}
    .ciw.c.e delete 1.0 end
    exec python3 $::RK $::env(DISPLAY) run {*}$items &
    if {$timer ne {}} { after [lindex $timer 0] [lindex $timer 1] }
    after $ms { set ::T_SEEN [t_state] ; catch {bindtags .dialog [linsert [bindtags .dialog] 0 T_Land]} ; if {[winfo exists .dialog.f1.b2]} { catch {.dialog.f1.b2 invoke} } }
    vwait ::T_SEEN
    update ; t_wait 200
    .ciw.c.e delete 1.0 end
    return $::T_SEEN
  }
  proc t_slow {text ms} { set o {} ; foreach c [split $text {}] { lappend o w:$ms t:$c } ; return $o }

  # K10 (the closing reader's F7): the Library Manager's list holds the keyboard; a REAL key answers the box
  fresh ; del R2
  catch {xschem library_manager} ; update
  set was [t_kbd_at $LB]
  set ::LANDED {} ; set ::T_K10 {}
  after 1500 { set ::T_K10 [list [expr {[winfo exists .dialog] && [winfo ismapped .dialog]}] [focus -displayof .]] ; catch {bindtags .dialog [linsert [bindtags .dialog] 0 T_Land]} ; exec python3 $::RK $::env(DISPLAY) run k:Escape w:900 k:Shift_L & }
  set k10_ [after 6000 { if {[winfo exists .dialog.f1.b2]} { lappend ::T_K10 clicked ; catch {.dialog.f1.b2 invoke} } }]
  set ::EXITS 0
  catch {quit_xschem} ; update ; t_wait 1500
  after cancel $k10_    ;# (the way out of a box no key answered: not left for the next row's box)
  check "K10 A REAL KEY at a box asked with the keyboard in the Library Manager's list: File > `Quit Xschem` by hand, then the key Escape made by the X server: it LANDS IN THE BOX and answers Cancel (nothing ends, the edit stays), and the next real key lands in the Library Manager's list again (where the keyboard was; the box up and the widget with the keyboard before the key; where the two real keys landed; ends; R2 on the sheet; modified)" \
    [list $was $::T_K10 $::LANDED $::EXITS [has R2] [xschem get modified]] [list $LB {1 .dialog} [list {.dialog Escape} [list $LB Shift_L]] 0 0 1]

  # R1 to R5 (ruling 1): the keyboard is in the Command window's line; a line that asks, Return, and the hand types on
  set LINE {xschem clear schematic}
  foreach {row rest line what} [list \
      R1 [t_slow {xschem netlist} 90] {xschem netlist} {the hand types the next line, `xschem netlist`, 90 ms a key: EVERY LETTER IS IN THE LINE} \
      R2 {w:900 k:n} n {then the key `n`: it is in the line, it is not the answer No} \
      R3 {w:900 k:y} y {then the key `y`: it is in the line, it is not the answer Yes} \
      R4 {w:900 k:Return} {} {then the key Return: it is not the answer Yes} \
      R5 {w:900 k:Escape} {} {then the key Escape: the box is not answered by it}] {
    fresh ; del R2
    set at [t_kbd_at .ciw.c.e]
    set got [t_hand [concat [list t:$LINE k:Return] $rest] 3500]
    check "$row THE BOX DOES NOT TAKE THE KEYBOARD FROM A LINE A HAND TYPES INTO: the keyboard in the Command window's line, `$LINE` typed and Return (real keys), $what; the box `Ask Save` is up and unanswered, the unsaved edit is there, no file is written (where the keyboard was; then: the box is up, its title, the Command window's line, R2 on the sheet, modified, the sheet, R2 in the saved file)" \
      [list $at $got] [list .ciw.c.e [list 1 {Ask Save} $line 0 1 tb.sch 1]]
  }

  # R6: a line of a replayed file asks WHILE a line is being typed
  set LOGC [file join $scratch clear_line.log]
  wfile $LOGC "# xschem action log\nxschem clear schematic"
  fresh ; del R2
  set at [t_kbd_at .ciw.c.e]
  set got [t_hand {{t:xschem zo} w:2200 k:n} 4200 [list 900 [list catch [list replay_action_log_run $LOGC]]]]
  check "R6 a line of a REPLAYED FILE asks while a line is being typed: `xschem zo` typed in the Command window's line (real keys), a replayed file reaches `xschem clear schematic` (begun by a timer), then the key `n`: the line holds `xschem zon`, the box is up and unanswered, the unsaved edit is there (where the keyboard was; then: the box is up, its title, the line, R2 on the sheet, modified, the sheet, R2 in the saved file)" \
    [list $at $got] [list .ciw.c.e [list 1 {Ask Save} {xschem zon} 0 1 tb.sch 1]]
  catch {focus -force .drw} ; update
}

# TWO TABS, an edit in each: two boxes at the quit line, each with the keyboard
set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
fresh ; del R2
xschem new_schematic create {} $::OTHER ; update
del R7 ; update
xschem new_schematic switch .drw ; update
set r [press {n n} [list replay_action_log_run $LOGS]]
check "K6 two tabs with an edit each: the quit line asks two boxes, EACH has the keyboard, `n` answers each: xschem ends once (the boxes; ends)" \
  [list [lindex $r 1] [lindex $r 2]] [list {{{Ask Save} .dialog n} {{Ask Save} .dialog n}} 1]
fresh
if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }
catch { fresh }
catch { xschem set_modify 0 }
catch { destroy .libmgr }
t_finish
