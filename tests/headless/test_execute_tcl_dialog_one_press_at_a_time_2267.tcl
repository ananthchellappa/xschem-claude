# test_execute_tcl_dialog_one_press_at_a_time_2267.tcl -- issue 2267: Tools > `Execute TCL
# command` evaluates one text at a time and stays up while one is under way.
#
# A text evaluated in the dialog can raise a box that waits (`xschem clear schematic` over an
# unsaved edit: `save file?`); the keyboard stays in the dialog's text (issue 2227's rule). A
# second Shift+Return there entered tclcmd_ok_button again, and when the first call came back
# Tcl's `puts` was deleted for the rest of the session; Escape closed the dialog under the box
# and Tk's error box followed. Now the second press evaluates nothing and says one sentence in
# the dialog, `Close`, the corner and the menu's entry leave the dialog up, and Escape is the
# box's (tclcmd_under_way, tclcmd_say, tclcmd_close, tclcmd_escape, tclcmd_ok_button, tclcmd).
#
# A display only (the dialog and the boxes are windows). The REAL dialog and the REAL boxes.
# Keys are generated on the main window with the pointer's place and a time: Tk hands a
# generated key to the widget that holds the keyboard. Row K1 types the road with keys made
# by the X server (real_keys.py).
#   D1  the road: a second Shift+Return while `save file?` waits; then Cancel; then u and U
#   D2  the next press in the dialog evaluates, and a file its script writes holds its text
#   D3  a script of the session writes a file with `puts` afterwards
#   D5  Escape while the box waits: the box is answered Cancel, the dialog stays
#   D1b the card's own example: `xschem load <file>` typed by a person; a second press, Escape
#   D5b Escape at a two-button box `Ask Save` that has no Escape of its own: both stay
#   D6  a box without a grab (a question of alert_): `Evaluate`, `Close`, the corner, the
#       menu's entry again, Escape in the dialog's text, a line in the Command window
#   D6b Escape at a question of alert_ (it has the keyboard): No, the dialog stays (control)
#   D7  nothing under way: every door of the dialog as before the issue (controls)
#   D8  a line of the Command window under way at a box, the dialog's `Evaluate` meanwhile
#   P0  the command port alone: a second line while the first waits by itself (both arms)
#   P1 P2 P3  the port and the dialog, one inside the other (port under dialog, dialog under
#       port, port under port): `puts` whole, both answered, and the user's next actions
#   C1 C2 C3  a line of the Command window entered while both doors of each of the three wait
#   F1  another form named .dialog (Search) is open: Escape in the dialog leaves it alone
#   N1 N2  a text that waits by itself, no box up: Close, the corner and Escape close; a
#       second text is refused in a dialog opened anew; the text's end with the dialog gone
#   N3  a text that destroys the dialog itself: its end is safe
#   T1  a box of Tk's own: the corner and Close leave the dialog up
#   Q1 Q2  the menu's entry while a text is under way: the dialog above the main window, the
#       box above the dialog
#   L1  the session's log: the refused presses write no line (needs the session log)
#   K1  the road typed with real keys: Shift+Return, Shift+Return, Escape
#   K2 K3  Escape typed BEFORE the box has come (a text that works first, Escape 0.6 s behind
#       Shift+Return; the keys in one burst): the box is not destroyed under its own wait, the
#       window's busy count is as before and Delete on the sheet deletes
#   W1 W2  a box `Ask Save` destroyed under its own wait (the wait of wm_fix too): answered as
#       Cancel, the busy count as before, Delete on the sheet deletes
#   N4  a refused text is kept: the window's corner does not lose it
#   E1  a text that ends with an error after its dialog was closed: one line in the Command window
#   Q3  the menu's entry with NO box up: the dialog has the keyboard, the next key is not the sheet's
# A box that no step answered within its bound is answered by a click on Cancel (or No) and
# the row says `clicked`. The suite writes its lines with the command scratch.tcl keeps as the
# real `puts`: the fault of the issue takes `puts` away, and the rows must still be read.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc say {line} { ::__wd_real_puts stdout $line ; flush stdout }
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { say "ok:   $name"; incr npass } \
  else { say "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  catch {interp bgerror {} $::T_BG_OLD}
  if {$fail == 0} {
    ## The banner of a green run goes out through `puts` itself (row RB2 of
    ## test_registered_banner_1626 reads a registered suite's text for it). A green run has
    ## `puts` whole (every row reads it); `heal` makes sure of it.
    catch {heal}
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  say "RESULT: $fail FAILED ($npass passed)"
  exit 1
}
set ::autosave_backup 0
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch execute_tcl_dialog_2267]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set ::T_BG_OLD [interp bgerror {}]

proc wfile {p body} { set f [open $p w]; ::__wd_real_puts $f $body; close $f }
proc fread {p} {
  if {![file exists $p]} { return nofile }
  set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t
}
# an error raised inside a binding is a background error, and Tk's box for it (`Application
# Error`) holds the grab and blocks the suite: it is written down instead
proc ::t_bgerr {msg opts} { lappend ::T_BGERR [string range $msg 0 90] }
set ::T_BGERR {}
interp bgerror {} ::t_bgerr

# `puts` as it stands: {the command is there, the command the dialog keeps aside while a text
# is under way is there, `puts` is the one this suite started with}
## is a text of the dialog's under way? (-1 on a code that has no such question: the code
## before issue 2267, where the rows that ask are red and the suite still runs to its end)
proc t_under {} {
  if {![llength [info commands ::tclcmd_under_way]]} { return -1 }
  return [tclcmd_under_way]
}
proc puts_state {} {
  return [list [llength [info commands ::puts]] [llength [info commands ::tcl::puts]] \
    [expr {[llength [info procs ::puts]] && [string match *__wd_real_puts* [info body ::puts]] ? 1 : 0}]]
}
# after a row that found `puts` gone or left aside: put back, so that the rows after it run
proc heal {} {
  set s [puts_state]
  if {$s eq {1 0 1}} { return }
  catch {rename ::tcl::puts {}}
  catch {rename ::puts {}}
  proc ::puts {args} { eval [linsert $args 0 ::__wd_real_puts] }
  say "say: `puts` was left as {$s} (there, kept aside, the suite's own): put back by the suite for the rows that follow"
}


# ---- the command port (xschem_getdata): a line written to it by a socket of this process ----
# a wait that runs the event loop, each with a variable of its own (a wait inside a wait)
set ::t_w2n 0
proc t_wait2 {ms} { set v ::t_w2_[incr ::t_w2n] ; set $v 0 ; after $ms [list set $v 1] ; vwait $v ; unset $v }
proc port_send {line} {
  set c [socket 127.0.0.1 $::PORT] ; fconfigure $c -blocking 0 -buffering line
  ::__wd_real_puts $c $line ; flush $c
  return $c
}
# the answer on a client's socket, waited for with a bound: {the answer, 1 when xschem closed the socket}
proc port_answer {c {ms 8000}} {
  set got {} ; set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {[catch {append got [read $c]}]} { break }
    if {[eof $c]} { catch {close $c} ; return [list [string trim $got] 1] }
    t_wait2 50
  }
  catch {close $c}
  return [list [string trim $got] 0]
}
set F2 [file join $scratch written_by_a_script.txt]
# a script of the session that writes a file with `puts`: {the catch code, the file's size}
proc script_writes {} {
  catch {file delete -force $::F2}
  set rc [catch {uplevel #0 {set f [open $::F2 w] ; puts $f hello ; close $f}}]
  return [list $rc [expr {[file exists $::F2] ? [file size $::F2] : -1}]]
}

# ---- P0: two lines on the command port, the first one waiting, no box (both arms) -------
# The first line waits by itself (`vwait`); the second arrives meanwhile and lets it go on.
set ::PORT 0 ; catch {set ::PORT [setup_tcp_xschem 0]}
unset -nocomplain ::T_P0_in ::T_P0_go ; set ::T_P0_first - ; set ::P0_c2 {} ; set ::T_BGERR {}
proc p0_second {k} {
  if {![info exists ::T_P0_in]} { if {$k < 100} { after 50 [list p0_second [incr k]] } else { set ::T_P0_go gaveup } ; return }
  set ::P0_c2 [port_send {puts second_line_of_the_port ; set ::T_P0_go 1}]
}
if {$::PORT == 0} {
  check "P0 the command port could be opened (setup_tcp_xschem 0 answers a port)" $::PORT {a port}
} else {
  after 50 [list p0_second 0]
  set c1 [port_send {set ::T_P0_in 1 ; vwait ::T_P0_go ; set ::T_P0_first first_line_done}]
  set a1 [port_answer $c1 12000]
  set a2 {no second line} ; if {$::P0_c2 ne {}} { set a2 [port_answer $::P0_c2] }
  catch {update}
  check "P0 PORT UNDER PORT, NO BOX (needs no display): a first line on the command port waits by itself, a second line arrives meanwhile, is carried out and answered, and lets the first go on: the first line is answered too and its socket closed, no background error, `puts` is the command it was and nothing is kept aside, and a script of the session then writes a file with `puts`, of the right size (the first line's answer, closed by xschem; the second's; what the first line set; background errors; `puts`: there, kept aside, the suite's own; the script's catch code, its file's size)" \
    [list $a1 $a2 $::T_P0_first $::T_BGERR [puts_state] [script_writes]] \
    [list {first_line_done 1} {1 1} first_line_done {} {1 0 1} {0 6}]
  heal
}

if {!$GUI} {
  say "skip: D1 D2 D3 D5 D1b D5b D6 D6b D7a D7b D8 P1 P2 P3 C1 C2 C3 F1 N1 N2 N3 T1 Q1 Q2 L1 K1 K2 K3 W1 W2 N4 E1 Q3 the Execute TCL dialog under a box (no display: no dialog and no box come up)"
  t_finish
}

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TBTEXT "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/res} 300 0 0 0 {name=R2 value=2k}"
set f [open [file join $scratch library.defs] w]
::__wd_real_puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TB [file join $scratch tb.sch]
set OTHER [file join $scratch other.sch]
set OTHERTEXT "$head\nC {devices/res} 100 0 0 0 {name=R7 value=7k}"
set F1 [file join $scratch written_from_the_dialog.txt]

proc idx {nm} {
  set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
  }
  return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc fresh {} {
  xschem set_modify 0
  xschem clear force
  wfile $::TB $::TBTEXT
  set ::autosave_backup 0
  xschem load $::TB
  xschem unselect_all
}
set ::t_time 5000
proc t_key {k {state 0}} {
  lassign [winfo pointerxy .] X Y
  incr ::t_time 700
  event generate . <KeyPress> -keysym $k -state $state -rootx $X -rooty $Y -time $::t_time
  incr ::t_time 60
  event generate . <KeyRelease> -keysym $k -state $state -rootx $X -rooty $Y -time $::t_time
}
proc t_wait {ms} { set ::t_w 0 ; after $ms {set ::t_w 1} ; vwait ::t_w }
# where the keyboard is before a row presses: asked for, then waited for (bounded)
proc kbd_at {w} {
  catch {wm deiconify [winfo toplevel $w]} ; catch {raise [winfo toplevel $w]}
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < 5000} {
    catch {focus -force $w} ; update
    if {[focus -displayof .] eq $w} { break }
    t_wait 150
  }
  return [focus -displayof .]
}
# the dialog: up (opened by the product's own command where it is not), its text, its pane
proc d_up {} { return [expr {[winfo exists .tclcmd] && [winfo ismapped .tclcmd] ? 1 : 0}] }
proc d_open {} {
  if {![winfo exists .tclcmd]} { catch {tclcmd} }
  for {set k 0} {$k < 100 && ![d_up]} {incr k} { update ; after 50 }
  return [d_up]
}
proc d_type {text} {
  d_open
  .tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 $text ; .tclcmd.t.t mark set insert end
  .tclcmd.r.r delete 1.0 end   ;# the pane of the row before (the dialog's own `Clear Results`)
}
proc d_text {} { if {![winfo exists .tclcmd.t.t]} { return - } ; return [.tclcmd.t.t get 1.0 end-1c] }
proc d_pane {} {
  if {![winfo exists .tclcmd.r.r]} { return - }
  set o {}
  foreach l [split [.tclcmd.r.r get 1.0 end-1c] \n] { if {$l ne {}} { lappend o $l } }
  return $o
}
set UNDER "A command of this dialog is still under way (a box may be waiting for its answer): answer it first."
proc d_said {what} {
  set n 0
  if {[d_pane] ne {-}} { foreach l [d_pane] { if {$l eq "$::UNDER $what"} { incr n } } }
  return $n
}
# the box that is up: the box `Ask Save` (.dialog) or a question of alert_ (.alert)
proc box_w {} {
  if {[winfo exists .dialog] && [winfo ismapped .dialog] && [winfo exists .dialog.f1.b1]} { return .dialog }
  if {[winfo exists .alert] && [winfo ismapped .alert] && [winfo exists .alert.b1]} { return .alert }
  if {[winfo exists .__tk__messagebox] && [winfo ismapped .__tk__messagebox]} { return .__tk__messagebox }
  return {}
}
proc box_click {what} {
  set b [box_w]
  if {$b eq {}} { return 0 }
  if {$b eq {.dialog}} { set w .dialog.f1.[dict get {Yes b1 Cancel b2 No b3} $what] } elseif {$b eq {.alert}} { set w .alert.[dict get {Yes b1 Cancel b2 No b2} $what] } else { set w $b.[string tolower $what] }
  if {![winfo exists $w]} { return 0 }
  $w invoke
  return 1
}
# the keyboard inside the box that is up, waited for with a bound: 1 when it is there
proc box_kbd {} {
  set b [box_w] ; set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < 3000} {
    set f [focus -displayof .]
    if {$b ne {} && $f ne {} && [string match $b* $f]} { return 1 }
    t_wait 100
  }
  return 0
}
# what a row reads while a box stands and afterwards: {the dialog is up, a box is up, the
# dialog's text, how often the pane says the sentence of a second press, how often the
# sentence of a close}
proc snap {} {
  return [list [d_up] [expr {[box_w] ne {} ? 1 : 0}] [d_text] [d_said {Nothing was evaluated.}] [d_said {The dialog stays open.}]]
}
proc menu_pick {top label} {
  set n [.menubar index end]
  for {set i 0} {$i <= $n} {incr i} {
    if {[.menubar type $i] ne {cascade} || [.menubar entrycget $i -label] ne $top} continue
    set m [.menubar entrycget $i -menu] ; catch {uplevel #0 [$m cget -postcommand]}
    set k [$m index end]
    for {set j 0} {$j <= $k} {incr j} {
      if {[$m type $j] eq {command} && [$m entrycget $j -label] eq $label} { return [$m invoke $j] }
    }
  }
  return no-entry
}
# One step of a hand while a box stands: snap (written down), press (Shift+Return as keys),
# button (`Evaluate`), esc (the key Escape), close (`Close`), corner (the window's corner),
# again (the menu's entry), kbd:<widget> (a click's effect: the keyboard there), kbdbox (the
# keyboard waited for in the box, with a bound: 1 when it came),
# click:<Yes|Cancel|No> (the box's button), ciw:<line> (a line and Return in the Command
# window), dlg:<text> (the dialog opened, the text, `Evaluate`), flags (written down: whether
# a text of the dialog is under way, whether a line of the Command window is).
proc two_flags {} {
  return [list [tclcmd_under_way] [expr {[info exists ::ciw_exec_under_way] && $::ciw_exec_under_way ? 1 : 0}]]
}
proc t_step {s} {
  if {![regexp {^([a-z]+)(?::(.*))?$} $s -> how what]} { error "no step: $s" }
  switch -- $how {
    snap   { lappend ::SNAPS [snap] }
    press  { t_key Return 1 }
    button { .tclcmd.b.ok invoke }
    esc    { box_past ; t_key Escape }
    close  { .tclcmd.b.close invoke }
    corner { set c [wm protocol .tclcmd WM_DELETE_WINDOW] ; if {$c ne {}} { uplevel #0 $c } else { destroy .tclcmd } }
    again  { lappend ::SNAPS [list again [menu_pick Tools {Execute TCL command}]] }
    kbd    { lappend ::SNAPS [list kbd [kbd_at $what]] }
    kbdbox { lappend ::SNAPS [list kbdbox [box_kbd]] }
    click  { box_click $what }
    ciw    { .ciw.c.e delete 1.0 end ; .ciw.c.e insert end $what ; uplevel #0 ciw_exec }
    dlg    { d_type $what ; .tclcmd.b.ok invoke }
    port   { lappend ::SNAPS [list port [port_answer [port_send $what]]] }
    flags  { lappend ::SNAPS [list flags {*}[two_flags]] }
    nestciw {
      unset -nocomplain ::T_in ::T_inner
      after 50 [list nest_go 0]
      if {$what eq {dialog}} {
        d_type {set ::T_in 1 ; vwait ::T_inner ; puts inner_ran} ; .tclcmd.b.ok invoke
        lappend ::SNAPS [list inner [d_pane]]
      } else {
        lappend ::SNAPS [list inner [port_answer [port_send {set ::T_in 1 ; vwait ::T_inner ; set ::T_done inner_ran}] 12000]]
      }
    }
    form   { lappend ::SNAPS [list form [winfo exists .dialog.val.e] [expr {[winfo exists .dialog.val.e] ? [.dialog.val.e get] : {-}}]] }
    under  { catch {raise .} ; lappend ::SNAPS [list under [t_until {[wm stackorder .tclcmd isbelow .]}]] }
    above  { set ::t_b [box_w] ; lappend ::SNAPS [list above [t_until {[wm stackorder .tclcmd isabove .]}] [t_until {[wm stackorder $::t_b isabove .tclcmd]}]] }
    rsecond { set ::t_n0 [d_said {Nothing was evaluated.}] ; exec python3 $::RK $::env(DISPLAY) run k:Shift_L+Return ; lappend ::SNAPS [list rsecond [t_until {[d_said {Nothing was evaluated.}] > $::t_n0} 15000]] }
    rescape { box_past ; exec python3 $::RK $::env(DISPLAY) run k:Escape ; lappend ::SNAPS [list rescape [t_until {[box_w] eq {}} 15000]] }
    default { error "no step: $s" }
  }
}
# A hand that waits for the box `Ask Save` and then types: the box is past its own wait when
# it holds the pointer (ask_save takes it in the line after that wait). Waited for with a
# bound; a box of another kind is not waited for.
proc box_past {} {
  if {[box_w] ne {.dialog}} { return - }
  return [t_until {![winfo exists .dialog] || [grab current .] eq {.dialog}} 15000]
}
# the window's busy count left up by a row is lowered, so that the rows after it run
proc sem_back {row} {
  set n [xschem get semaphore]
  if {$n > 0} { say "say: $row the window's busy count was left at $n: lowered by the suite for the rows that follow" ; xschem set semaphore 0 }
}
# the user's next action on the sheet: R1 selected, the key Delete with the keyboard on the
# sheet (a real key where the X server makes them): 1 when R1 went
proc sheet_delete {} {
  kbd_at .drw
  xschem unselect_all ; xschem select instance [idx R1]
  if {$::REAL} { exec python3 $::RK $::env(DISPLAY) run k:Delete } else { t_key Delete }
  return [t_until {![has R1]} 4000]
}
# a condition waited for with a bound (the event loop runs meanwhile): 1 when it came true
proc t_until {cond {ms 5000}} {
  set t0 [clock milliseconds]
  while {1} {
    if {![catch {uplevel #0 [list expr $cond]} r] && $r} { return 1 }
    if {[clock milliseconds] - $t0 >= $ms} { return 0 }
    t_wait2 80
  }
}
# the Command window's pane: its last line
# (the line that says which window became active, `window <n> activated: <name>`, is written
#  when the window manager hands the keyboard over, and on a loaded machine that can be after
#  the row's own line: it is no line of what a row did, and is left out here)
proc ciw_last {} {
  if {![winfo exists .ciw.l.t]} { return - }
  set own {}
  foreach l [split [string trim [.ciw.l.t get 1.0 end]] \n] { if {![regexp {^window [0-9]+ activated: } $l]} { lappend own $l } }
  return [lindex [split [string trim [join $own \n]] \n] end]
}
# a line entered in the Command window while an inner door's text waits by itself, and then
# that text let go (step nestciw): {ciw, the pane's last line, the Command window's own kept
# command is still there, the two flags right after the line was entered}
proc nest_go {k} {
  if {![info exists ::T_in]} { if {$k < 100} { after 50 [list nest_go [incr k]] } else { set ::T_inner gaveup } ; return }
  catch { .ciw.c.e delete 1.0 end ; .ciw.c.e insert end {puts ciw_inside_the_two} ; uplevel #0 ciw_exec }
  lappend ::SNAPS [list ciw [ciw_last] [llength [info commands ::ciw_saved_puts]] {*}[two_flags]]
  set ::T_inner 1
}
# the user's NEXT actions once a row's doors have ended: {the bytes of a file the dialog's
# next text writes with `puts`, the pane's last line; the last line of the Command window
# after a line `puts ciw_says_hello`; a script of the session that writes a file with `puts`:
# its catch code, the file's size; `info commands ::puts` is not empty; background errors}
proc next_actions {} {
  catch {file delete -force $::F1}
  set ::T_BGERR {}
  catch { d_type "set f \[open {$::F1} w\] ; puts \$f hello ; close \$f ; puts shown" ; .tclcmd.b.ok invoke }
  set a [list [fread $::F1] [lindex [d_pane] end]]
  catch { .ciw.c.e delete 1.0 end ; .ciw.c.e insert end {puts ciw_says_hello} ; uplevel #0 ciw_exec }
  return [list $a [ciw_last] [script_writes] [expr {[llength [info commands ::puts]] ? 1 : 0}] $::T_BGERR]
}
set NEXT [list [list "hello\n" shown] ciw_says_hello {0 6} 1 {}]
proc titles {} { set o {} ; foreach b $::BOXES { lappend o [lindex $b 0] } ; return $o }
# Every box that comes up is written down {its title, and for the box `Ask Save` the widget
# that holds the keyboard: a question of alert_ takes the keyboard itself, in its own time};
# the FIRST one gets the row's steps, in order. A round that is still inside a step (a step
# runs the event loop) keeps the next round out. A box still up 4 s after its steps is
# answered by a click on Cancel (or No) and noted `clicked`.
set ::BOXES {} ; set ::SNAPS {} ; set ::STEPS {} ; set ::t_polling 0 ; set ::t_in 0
proc t_poll {t0} {
  if {!$::t_in} {
    set b [box_w]
    if {$b eq {}} {
      unset -nocomplain ::t_sight
    } else {
      set id [winfo id $b]
      if {![info exists ::t_sight] || $::t_boxid ne $id} {
        set ::t_boxid $id ; set ::t_sight [clock milliseconds] ; set ::t_done 0
      } elseif {!$::t_done && [clock milliseconds] - $::t_sight >= 250} {
        set ::t_done 1 ; set ::t_in 1
        set f {} ; catch {set f [focus -displayof .]}
        if {$b eq {.dialog}} { lappend ::BOXES [list [wm title $b] $f] } else { lappend ::BOXES [list [wm title $b]] }
        set steps $::STEPS ; set ::STEPS {}
        foreach s $steps { if {[catch {t_step $s} e]} { lappend ::SNAPS "STEP RAISED: $s: [string range $e 0 80]" } }
        set ::t_in 0
        set ::t_sight [clock milliseconds]
      } elseif {$::t_done && [clock milliseconds] - $::t_sight > 4000} {
        lset ::BOXES end [concat [lindex $::BOXES end] clicked]
        set ::t_sight [clock milliseconds]
        if {![box_click Cancel]} { box_click No }
      }
    }
  }
  if {[clock milliseconds] - $t0 < 40000 && $::t_polling} { after 80 [list t_poll $t0] }
}
proc drive {steps script} {
  set ::BOXES {} ; set ::SNAPS {} ; set ::STEPS $steps ; set ::T_BGERR {} ; set ::t_polling 1 ; set ::t_in 0
  unset -nocomplain ::t_sight
  after 80 [list t_poll [clock milliseconds]]
  if {[catch {uplevel #0 $script} r]} { set r "RAISED:[string range $r 0 160]" }
  set ::t_polling 0
  catch {update}
  return $r
}

set RK [file join $here real_keys.py]
if {[catch {

catch {ciw_create} ; update
say "say: the screen [winfo screenwidth .]x[winfo screenheight .]"
set LINE {xschem clear schematic}

# ---- D1: the road ---------------------------------------------------------------------
fresh ; del R2
d_type $LINE
set was [kbd_at .tclcmd.t.t]
drive {snap press snap click:Cancel} {t_key Return 1}
set after1 [snap] ; set bg1 $::T_BGERR ; set p1 [puts_state] ; set boxes1 $::BOXES ; set snaps1 $::SNAPS
set sheet1 [list [has R2] [xschem get modified]]
catch {xschem undo} ; set u1 [has R2] ; catch {xschem redo} ; set u2 [has R2]
check "D1 THE ROAD: an unsaved edit, `$LINE` in the Execute TCL dialog, Shift+Return: the box `Ask Save` comes and the keyboard stays in the dialog's text; A SECOND Shift+Return WHILE THE BOX WAITS evaluates nothing: the box stands, the text is as typed, the dialog's pane says the one sentence; then a click on Cancel: no background error (Tk makes its `Application Error` box of one), `puts` is the command it was and nothing is kept aside, the edit and its mark stay, and `u` and `U` take the edit back and make it again (the keyboard before; the boxes: title, the widget with the keyboard; before and after the second press: the dialog up, a box up, the dialog's text, the sentence of a second press said, the sentence of a close said; background errors; `puts`: there, kept aside, the suite's own; R2 on the sheet, modified; the dialog afterwards; R2 after u, after U)" \
  [list $was $boxes1 $snaps1 $bg1 $p1 $sheet1 $after1 $u1 $u2] \
  [list .tclcmd.t.t {{{Ask Save} .tclcmd.t.t}} [list [list 1 1 $LINE 0 0] [list 1 1 $LINE 1 0]] {} {1 0 1} {0 1} [list 1 0 $LINE 1 0] 1 0]

# ---- D2, D3: `puts` afterwards --------------------------------------------------------
catch {file delete -force $F1 $F2}
if {[catch {
  d_type "set f \[open {$F1} w\] ; puts \$f hello ; close \$f ; puts shown"
  kbd_at .tclcmd.t.t
  drive {} {t_key Return 1}
} e]} { say "say: D2 could not press: $e" }
check "D2 THE NEXT PRESS, the box answered: the dialog evaluates again, a file its text writes with `puts` holds its line and the text's own `puts` is shown in the pane (the file's bytes; the pane's last line; background errors)" \
  [list [fread $F1] [lindex [d_pane] end] $::T_BGERR] [list "hello\n" shown {}]
set rc [catch {set f [open $F2 w] ; puts $f hello ; close $f} e2]
check "D3 A SCRIPT OF THE SESSION that writes a file with `puts` after that road: the file holds its line (the catch code; the file's bytes)" \
  [list $rc [fread $F2]] [list 0 "hello\n"]
heal

# ---- D5: Escape while the box waits ---------------------------------------------------
fresh ; del R2
d_type $LINE
kbd_at .tclcmd.t.t
drive {esc snap} {t_key Return 1}
check "D5 ESCAPE WHILE THE BOX WAITS (the keyboard is in the dialog's text): the box is answered Cancel and goes, THE DIALOG STAYS UP with its text, nothing is said of a close, no background error, the edit and its mark stay, `puts` is whole (the boxes; after the Escape: the dialog up, a box up, the text, the two sentences; background errors; the dialog up at the end; R2 on the sheet; modified; `puts`)" \
  [list $::BOXES $::SNAPS $::T_BGERR [d_up] [has R2] [xschem get modified] [puts_state]] \
  [list {{{Ask Save} .tclcmd.t.t}} [list [list 1 0 $LINE 0 0]] {} 1 0 1 {1 0 1}]
heal

# ---- D1b: the card's own example, `xschem load` typed by a person ----------------------
# (a session started with --pipe, as a suite's is, is not asked at a typed load: the row
# stands as a hand for its own length)
fresh ; del R2
wfile $OTHER $OTHERTEXT
set pipe0 $::cli_opt_pipe ; set ::cli_opt_pipe 0
set LOADLINE "xschem load {$OTHER}"
d_type $LOADLINE
kbd_at .tclcmd.t.t
drive {press snap esc snap} {t_key Return 1}
set ::cli_opt_pipe $pipe0
check "D1b THE CARD'S EXAMPLE, `xschem load <file>` typed in the dialog by a person over an unsaved edit: the box `Ask Save` comes; a second Shift+Return says the sentence and evaluates nothing; Escape answers the box Cancel: the sheet in the window is still the edited one, with its edit and its mark, the dialog is up, no background error, `puts` is whole (the boxes; after the second press and after the Escape: the dialog up, a box up, the text, the two sentences; the sheet; R2 on it; modified; background errors; `puts`)" \
  [list $::BOXES $::SNAPS [file tail [xschem get schname]] [has R2] [xschem get modified] $::T_BGERR [puts_state]] \
  [list {{{Ask Save} .tclcmd.t.t}} [list [list 1 1 $LOADLINE 1 0] [list 1 0 $LOADLINE 1 0]] tb.sch 0 1 {} {1 0 1}]
heal

# ---- D5b: a box `Ask Save` with two buttons and no Escape of its own -------------------
fresh
set ::T_A3 -
d_type {set ::T_A3 [ask_save {Two buttons?} 0]}
kbd_at .tclcmd.t.t
drive {esc snap click:No} {t_key Return 1}
check "D5b ESCAPE WHILE A TWO-BUTTON BOX `Ask Save` WAITS (Yes and No; that box has no Escape of its own): the box is not answered by it, the dialog stays up and says the sentence of a close; then a click on No (the boxes; after the Escape: the dialog up, a box up, the text, the two sentences; the answer the text got; background errors; `puts`)" \
  [list $::BOXES $::SNAPS $::T_A3 $::T_BGERR [puts_state]] \
  [list {{{Ask Save} .tclcmd.t.t}} [list [list 1 1 {set ::T_A3 [ask_save {Two buttons?} 0]} 0 1]] no {} {1 0 1}]
heal

# ---- D6: a box without a grab ---------------------------------------------------------
fresh
set Q {set ::T_ANS [alert_ {Go on?} {} 0 1]}
set ::T_ANS - ; unset -nocomplain ::T_CIW_RAN
catch {destroy .tclcmd}
d_type $Q
kbd_at .tclcmd.t.t
set id0 [winfo id .tclcmd]
drive {snap button snap close snap corner snap again snap kbd:.tclcmd.t.t esc snap {ciw:set ::T_CIW_RAN 1} flags snap click:No} {t_key Return 1}
set id1 gone ; if {[winfo exists .tclcmd]} { set id1 [winfo id .tclcmd] }
check "D6 A BOX WITHOUT A GRAB (a Yes/No question of alert_ asked by the dialog's text) and every door of the dialog pressed while it waits: `Evaluate` evaluates nothing and says its sentence; `Close`, the window's corner, Tools > `Execute TCL command` picked again and Escape in the dialog's text each leave THE SAME dialog up and say the other sentence; a line entered in the Command window meanwhile is NOT carried out (issue 2372: the dialog's text is under way; rows C1 and C2 read the sentence) and leaves the dialog's flag up and the Command window's down; then No: the question's answer is in the pane, no background error, `puts` is whole (the boxes; step by step: the dialog up, a box up, the text, the sentence of a second press, the sentence of a close; the dialog is the same window; the question's answer; the Command window's line ran; the pane's last line; background errors; `puts`)" \
  [list $::BOXES $::SNAPS [expr {$id0 eq $id1}] $::T_ANS [info exists ::T_CIW_RAN] [lindex [d_pane] end] $::T_BGERR [puts_state]] \
  [list Alert [list [list 1 1 $Q 0 0] [list 1 1 $Q 1 0] [list 1 1 $Q 1 1] [list 1 1 $Q 1 2] {again {}} [list 1 1 $Q 1 3] {kbd .tclcmd.t.t} [list 1 1 $Q 1 4] {flags 1 0} [list 1 1 $Q 1 4]] 1 0 0 0 {} {1 0 1}]
heal
catch {destroy .alert}

# ---- D6b: Escape at a question of alert_, which takes the keyboard itself -------------
set ::T_ANS -
d_type $Q
kbd_at .tclcmd.t.t
drive {kbdbox esc snap} {t_key Return 1}
check "D6b ESCAPE AT A QUESTION OF alert_ asked by the dialog's text (that box takes the keyboard itself): Escape answers it No, as always, and the dialog stays up and says nothing (the boxes; the keyboard came into the box; after the Escape: the dialog up, a box up, the text, the two sentences; the question's answer; background errors; `puts`)" \
  [list $::BOXES $::SNAPS $::T_ANS $::T_BGERR [puts_state]] \
  [list Alert [list {kbdbox 1} [list 1 0 $Q 0 0]] 0 {} {1 0 1}]
heal
catch {destroy .alert}

# ---- D7: nothing under way: as before the issue (controls) ----------------------------
catch {destroy .tclcmd}
set ::tclcmd_txt {}
d_type {expr {6*7}}
kbd_at .tclcmd.t.t
drive {} {t_key Return 1}
drive {} {t_key Return 1}
set two [d_pane]
d_type {error boom}
drive {} {.tclcmd.b.ok invoke}
set err [lindex [d_pane] end]
d_type {expr {1+1}}
drive {} {.tclcmd.b.ok invoke}
check "D7a NOTHING UNDER WAY: two presses one after the other evaluate twice and say no sentence; a text that ends in an error shows the error, and the press after it evaluates (the pane after two presses of `expr {6*7}`; after `error boom`; after `expr {1+1}`; the two sentences said)" \
  [list $two $err [lindex [d_pane] end] [d_said {Nothing was evaluated.}] [d_said {The dialog stays open.}]] [list {42 42} boom 2 0 0]
.tclcmd.b.close invoke ; update
set c1 [list [d_up] $::tclcmd_txt]
d_open
set kept [d_text]
kbd_at .tclcmd.t.t
.tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 {typed and escaped}
t_key Escape ; update
set c2 [list [d_up] $::tclcmd_txt]
d_open
.tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 {typed and closed by the corner}
set c [wm protocol .tclcmd WM_DELETE_WINDOW] ; if {$c ne {}} { uplevel #0 $c } else { destroy .tclcmd } ; update
set c3 [list [d_up] $::tclcmd_txt]
d_open
.tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 {a marker}
menu_pick Tools {Execute TCL command} ; update ; d_open
set c4 [list [d_up] [d_text]]
check "D7b NOTHING UNDER WAY: `Close` closes and keeps the text for the next opening; Escape does the same; the window's corner closes and keeps the text of the Close before it; the menu's entry picked again makes the dialog anew with the kept text (after Close: the dialog up, the kept text; the text at the next opening; after Escape; after the corner; after the entry again: the dialog up, its text)" \
  [list $c1 $kept $c2 $c3 $c4] [list {0 {expr {1+1}}} {expr {1+1}} {0 {typed and escaped}} {0 {typed and escaped}} {1 {typed and escaped}}]
catch {destroy .tclcmd}

# ---- D8: the Command window's line under way, the dialog's Evaluate meanwhile ---------
# (issue 2372: each of the two typed doors refuses a press while the other is under way; the
# sentence of each, as its own pane shows it)
set SAY_OTHER_D {A line of the Command window is still under way: let it end, or answer or close the form it waits at, then press Evaluate again; nothing was evaluated.}
set SAY_OTHER_C {A text of Tools > Execute TCL command is still under way: let it end, or answer or close the form it waits at, then enter this line again; it was not carried out.}
set ::T_A2 -
drive {{dlg:expr {6*7}} flags snap click:No} {.ciw.c.e delete 1.0 end ; .ciw.c.e insert end {set ::T_A2 [alert_ {Go on?} {} 0 1]} ; uplevel #0 ciw_exec}
check "D8 A LINE OF THE COMMAND WINDOW UNDER WAY at a question of alert_, and the dialog's `Evaluate` pressed meanwhile: the dialog's text is NOT evaluated (issue 2372: the two typed doors take one press at a time between them) and the dialog says so in one sentence that names the way out; the press leaves the Command window's flag up and raises none of the dialog's; the line then gets its answer, and when it has ended both flags are down, `puts` is whole and nothing is kept aside (the boxes; the dialog's pane; the two flags right after the press; the answer the line got; the two flags at the end; `puts`; the Command window's own kept command; background errors)" \
  [list $::BOXES [d_pane] [lsearch -inline -index 0 $::SNAPS flags] $::T_A2 [two_flags] [puts_state] [llength [info commands ::ciw_saved_puts]] $::T_BGERR] \
  [list Alert [list $SAY_OTHER_D] {flags 0 1} 0 {0 0} {1 0 1} 0 {}]
heal
catch {destroy .alert} ; catch {destroy .tclcmd}

# ---- P1 P2 P3: the command port and the dialog, one door inside the other -------------
# (the port is the door `--tcp_port` and xschem_listen_port open; a client of this process
# writes its lines)
fresh ; del R2
set OUT1 {puts outer_before ; xschem clear schematic ; puts outer_after}
d_type $OUT1 ; kbd_at .tclcmd.t.t
drive {{port:puts port_line_under_the_dialog ; set ::T_P1 1} snap click:Cancel} {t_key Return 1}
set got [list [titles] $::SNAPS [d_pane] $::T_BGERR [puts_state] [has R2] [xschem get modified]]
check "P1 PORT UNDER DIALOG: the dialog's text prints a line and waits at `save file?`; ONE line arrives on the command port meanwhile: it is carried out, answered and its socket closed; then Cancel: no background error, `puts` is the command it was and nothing is kept aside, the dialog's pane holds what its own text printed before the box AND after it (the port's line emptied nothing and added nothing), the edit and its mark stay; THE NEXT ACTIONS: the dialog evaluates and its file holds its line, a line in the Command window prints, a script writes a file of the right size, `info commands ::puts` is not empty (the boxes; the port's answer and closed, then the dialog up, a box up, the text, the two sentences; the pane; background errors; `puts`; R2 on the sheet; modified; the next actions)" \
  [concat $got [list [next_actions]]] \
  [list {{Ask Save}} [list {port {1 1}} [list 1 1 $OUT1 0 0]] {outer_before outer_after} {} {1 0 1} 0 1 $NEXT]
heal

fresh
set ::T_OUT - ; unset -nocomplain ::T_P4 ; set ::P_a -
catch {destroy .tclcmd} ; d_open
set IN2 {puts dialog_under_the_port ; set ::T_P4 1}
drive [list dlg:$IN2 snap click:No] {set ::P_a [port_answer [port_send {set ::T_OUT [alert_ {Go on?} {} 0 1]}] 15000]}
set got [list [titles] $::SNAPS [d_pane] $::P_a $::T_OUT $::T_BGERR [puts_state]]
check "P2 DIALOG UNDER PORT: a line of the command port waits at a question of alert_ (no box of `Ask Save`: that one holds the pointer); the dialog's `Evaluate` meanwhile evaluates its text and shows what it printed; then No: the port's line is answered and its socket closed, no background error, `puts` whole; the next actions as in P1 (the boxes; the dialog up, a box up, the text, the two sentences; the pane; the port's answer and closed; the question's answer; background errors; `puts`; the next actions)" \
  [concat $got [list [next_actions]]] \
  [list Alert [list [list 1 1 $IN2 0 0]] {dialog_under_the_port 1} {0 1} 0 {} {1 0 1} $NEXT]
heal ; catch {destroy .alert}

fresh ; del R2
unset -nocomplain ::T_P2 ; set ::T_OUT - ; set ::P_a -
kbd_at .drw
drive {{port:puts port_second_line ; set ::T_P2 1} click:Cancel} {set ::P_a [port_answer [port_send {xschem clear schematic ; set ::T_OUT first_line_done}] 15000]}
set got [list [titles] $::SNAPS $::P_a $::T_OUT $::T_BGERR [puts_state] [has R2] [xschem get modified]]
check "P3 PORT UNDER PORT: a first line of the command port waits at `save file?`; a second line arrives meanwhile, is carried out, answered and its socket closed; then Cancel: THE FIRST LINE IS ANSWERED TOO and its socket closed, no background error, `puts` whole, the edit and its mark stay; the next actions as in P1 (the boxes; the second line's answer and closed; the first line's; what the first line set after its box; background errors; `puts`; R2 on the sheet; modified; the next actions)" \
  [concat $got [list [next_actions]]] \
  [list {{Ask Save}} {{port {1 1}}} {first_line_done 1} first_line_done {} {1 0 1} 0 1 $NEXT]
heal

# ---- C1 C2 C3: the Command window's own pair under each of the three ------------------
# the inner door's text waits by itself; a line is entered in the Command window while both
# doors wait; then the inner text is let go, then the outer door's box is answered
fresh
set ::T_OUT - ; set ::P_a -
catch {destroy .tclcmd} ; d_open
drive {nestciw:dialog click:No} {set ::P_a [port_answer [port_send {set ::T_OUT [alert_ {Go on?} {} 0 1]}] 20000]}
check "C1 A LINE OF THE COMMAND WINDOW, DIALOG UNDER PORT: the port's line waits at a question, the dialog's text waits by itself, a line `puts ...` entered in the Command window meanwhile is NOT carried out (issue 2372: a text of the dialog is under way) and the Command window says so in one sentence that names the way out; it keeps no command aside; the dialog's text then ends and shows its own line, the port's line is answered and closed, `puts` whole, nothing kept aside by either (the boxes; the Command window's last line and its kept command, then the dialog's pane; the port's answer and closed; background errors; `puts`; the Command window's kept command; the next actions)" \
  [list [titles] $::SNAPS $::P_a $::T_BGERR [puts_state] [llength [info commands ::ciw_saved_puts]] [next_actions]] \
  [list Alert [list [list ciw $SAY_OTHER_C 0 1 0] {inner inner_ran}] {0 1} {} {1 0 1} 0 $NEXT]
heal ; catch {destroy .alert}

fresh
set ::T_OUT -
set OUT2 {puts outer_before ; set ::T_OUT [alert_ {Go on?} {} 0 1] ; puts outer_after}
d_type $OUT2 ; kbd_at .tclcmd.t.t
drive {nestciw:port click:No} {t_key Return 1}
check "C2 A LINE OF THE COMMAND WINDOW, PORT UNDER DIALOG: the dialog's text waits at a question, a line of the port waits by itself, a line entered in the Command window meanwhile is NOT carried out (issue 2372: the dialog's text is under way) and the Command window says so; the port's line then ends, is answered and closed; then No: the dialog's pane holds what its own text printed before the question and after it, `puts` whole (the boxes; the Command window's last line and its kept command, then the port's answer and closed; the dialog's pane; background errors; `puts`; the Command window's kept command; the next actions)" \
  [list [titles] $::SNAPS [d_pane] $::T_BGERR [puts_state] [llength [info commands ::ciw_saved_puts]] [next_actions]] \
  [list Alert [list [list ciw $SAY_OTHER_C 0 1 0] {inner {inner_ran 1}}] {outer_before outer_after} {} {1 0 1} 0 $NEXT]
heal ; catch {destroy .alert}

fresh
set ::T_OUT - ; set ::P_a -
drive {nestciw:port click:No} {set ::P_a [port_answer [port_send {set ::T_OUT [alert_ {Go on?} {} 0 1]}] 20000]}
check "C3 A LINE OF THE COMMAND WINDOW, PORT UNDER PORT: a first line of the port waits at a question, a second waits by itself, a line entered in the Command window meanwhile prints there; the second line then ends, is answered and closed; then No: the first is answered and closed, `puts` whole (the boxes; the Command window's last line and its kept command, then the second line's answer and closed; the first line's; background errors; `puts`; the Command window's kept command; the next actions)" \
  [list [titles] $::SNAPS $::P_a $::T_BGERR [puts_state] [llength [info commands ::ciw_saved_puts]] [next_actions]] \
  [list Alert {{ciw ciw_inside_the_two 0 0 0} {inner {inner_ran 1}}} {0 1} {} {1 0 1} 0 $NEXT]
heal ; catch {destroy .alert}

# ---- F1: another window named .dialog (the Search form) is up; Escape in the dialog ----
proc f_go {k} {
  if {![winfo exists .dialog.val.e]} { if {$k < 100} { after 100 [list f_go [incr k]] } else { set ::F_R {the Search form did not come} } ; return }
  if {[catch {
    .dialog.val.e delete 0 end ; .dialog.val.e insert 0 {typed in the form}
    set ::T_ANS -
    catch {destroy .tclcmd}
    d_type $::Q ; kbd_at .tclcmd.t.t
    drive {kbd:.tclcmd.t.t esc form snap click:No} {t_key Return 1}
    set ::F_R [list $::BOXES $::SNAPS $::T_ANS $::T_BGERR [puts_state]]
  } e]} { set ::F_R "RAISED: [string range $e 0 160]" }
  catch {.dialog.but.cancel invoke}
}
fresh
set ::F_R -
after 100 [list f_go 0]
catch {property_search}
check "F1 ANOTHER FORM NAMED `.dialog` IS OPEN (the Search form, a pattern typed into its field), the dialog's text waits at a question of alert_, the keyboard is clicked back into the dialog's text and Escape is typed there: THE FORM STAYS, with what was typed in it (Escape is handed to a box `Ask Save` and to no other window); the dialog stays up and says the sentence of a close; the question stays; then No (the boxes; the keyboard in the dialog's text, then the form is up and its field, then the dialog up, a box up, the text, the two sentences; the question's answer; background errors; `puts`)" \
  $::F_R [list Alert [list {kbd .tclcmd.t.t} {form 1 {typed in the form}} [list 1 1 $Q 0 1]] 0 {} {1 0 1}]
heal ; catch {destroy .alert} ; catch {destroy .dialog}

# ---- N1 N2: a text that waits by itself (no box up): every way out of the dialog -------
set RUNNING "A command of this dialog is still running: it has to end before the next one is evaluated."
set NT {set ::T_n_in 1 ; puts printed_before_the_wait ; vwait ::T_never ; puts printed_at_the_end}
proc n_go {k how} {
  if {![info exists ::T_n_in]} { if {$k < 100} { after 50 [list n_go [incr k] $how] } else { set ::N_STEPS {the text did not start} ; set ::T_never gaveup } ; return }
  if {[catch {
    set o {}
    .tclcmd.b.close invoke ; update
    lappend o [list close [d_up]]
    menu_pick Tools {Execute TCL command} ; update ; d_open
    lappend o [list again [d_up] [d_text]]
    if {$how eq {all}} {
      .tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 {set ::T_second 1}
      .tclcmd.b.ok invoke
      lappend o [list second [info exists ::T_second] [d_pane]]
      t_step corner ; update
      lappend o [list corner [d_up]]
      d_open ; kbd_at .tclcmd.t.t ; t_key Escape ; update
      lappend o [list escape [d_up]]
    }
    set ::N_STEPS $o
  } e]} { set ::N_STEPS "RAISED: [string range $e 0 160]" }
  set ::T_never 1
}
fresh
unset -nocomplain ::T_n_in ::T_never ::T_second ; set ::N_STEPS -
catch {destroy .tclcmd}
d_type $NT ; kbd_at .tclcmd.t.t
set ::T_BGERR {}
after 50 [list n_go 0 all]
t_key Return 1
catch {update}
set got [list $::N_STEPS [d_up] $::T_BGERR [puts_state] [t_under]]
check "N1 A TEXT THAT WAITS BY ITSELF, NO BOX UP (`vwait`), and every way out of the dialog while it waits: `Close` CLOSES the dialog; Tools > `Execute TCL command` brings a dialog with the kept text; a second text entered there is NOT evaluated and the pane says that the first is still running (one text at a time, also in a dialog opened anew; the sentence names no box); the window's corner closes; Escape in the text closes; then the first text comes back with the dialog gone: no background error, `puts` whole, nothing under way; the next actions: the dialog evaluates, the Command window prints, a script writes its file (after Close: the dialog up; after the entry: up, its text; the second text ran, the pane; after the corner; after Escape; the dialog up at the end; background errors; `puts`; a text under way; the next actions)" \
  [concat $got [list [next_actions]]] \
  [list [list {close 0} [list again 1 $NT] [list second 0 [list "$RUNNING Nothing was evaluated."]] {corner 0} {escape 0}] 0 {} {1 0 1} 0 $NEXT]
heal

unset -nocomplain ::T_n_in ::T_never ; set ::N_STEPS -
catch {destroy .tclcmd}
d_type $NT ; kbd_at .tclcmd.t.t
set ::T_BGERR {}
after 50 [list n_go 0 anew]
t_key Return 1
catch {update}
check "N2 THE SAME TEXT, the dialog closed with `Close` and opened again by the menu's entry while it waits, and the text then comes back: what it printed, before the wait and after it, is shown in the pane of the dialog that is up, no background error, `puts` whole (after Close: the dialog up; after the entry: up, its text; the pane at the end; background errors; `puts`)" \
  [list $::N_STEPS [d_pane] $::T_BGERR [puts_state]] \
  [list [list {close 0} [list again 1 $NT]] {printed_before_the_wait printed_at_the_end} {} {1 0 1}]
heal

# ---- N3: a text that destroys the dialog itself ----------------------------------------
catch {destroy .tclcmd}
d_type {puts before ; destroy .tclcmd ; puts after}
kbd_at .tclcmd.t.t
set ::T_BGERR {}
catch {t_key Return 1} ; catch {update}
check "N3 A TEXT THAT DESTROYS THE DIALOG ITSELF (`destroy .tclcmd`): its end is safe for the dialog that is gone: no background error (Tk makes its `Application Error` box of one), `puts` whole; the next actions (the dialog up; background errors; `puts`; the next actions)" \
  [list [d_up] $::T_BGERR [puts_state] [next_actions]] [list 0 {} {1 0 1} $NEXT]
heal

# ---- T1: a box of Tk's own (it holds the pointer): the dialog stays up ------------------
set TKQ {set ::T_TK [tk_messageBox -message {Go on?} -type yesno]}
set ::T_TK -
catch {destroy .tclcmd}
d_type $TKQ ; kbd_at .tclcmd.t.t
drive {corner snap close snap click:No} {t_key Return 1}
check "T1 A BOX OF Tk'S OWN (tk_messageBox, Yes and No; it holds the pointer) asked by the dialog's text: the window's corner and `Close` leave the dialog up and say the sentence of a close each; then No (the boxes: its title; after the corner and after Close: the dialog up, a box up, the text, the two sentences; the answer; background errors; `puts`)" \
  [list [llength $::BOXES] $::SNAPS $::T_TK $::T_BGERR [puts_state]] \
  [list 1 [list [list 1 1 $TKQ 0 1] [list 1 1 $TKQ 0 2]] no {} {1 0 1}]
heal ; catch {destroy .__tk__messagebox}

# ---- Q1 Q2: the menu's entry while a text is under way brings the dialog into view ------
foreach {row text answer what} [list \
    Q1 $Q No {a question of alert_ (no grab)} \
    Q2 {xschem clear schematic} Cancel {the box `Ask Save` (it holds the pointer, so a hand cannot pick the entry then: here it is invoked)}] {
  fresh ; del R2 ; set ::T_ANS -
  catch {destroy .tclcmd}
  d_type $text ; kbd_at .tclcmd.t.t
  set id0 [winfo id .tclcmd]
  drive [list under again above snap click:$answer] {t_key Return 1}
  set id1 gone ; if {[winfo exists .tclcmd]} { set id1 [winfo id .tclcmd] }
  check "$row Tools > `Execute TCL command` PICKED WHILE A TEXT IS UNDER WAY, the dialog UNDER the main window (the main window brought in front first), at $what, on a screen of [winfo screenwidth .]x[winfo screenheight .]: the SAME dialog comes above the main window and the box that waits is above the dialog; the pane says the sentence of a close (the dialog was under the main window; the entry's answer; the dialog is above the main window, the box is above the dialog; the dialog up, a box up, the text, the two sentences; the same window; background errors; `puts`)" \
    [list $::SNAPS [expr {$id0 eq $id1}] $::T_BGERR [puts_state]] \
    [list [list {under 1} {again {}} {above 1 1} [list 1 1 $text 0 1]] 1 {} {1 0 1}]
  heal ; catch {destroy .alert}
}

# ---- L1: the session's log ------------------------------------------------------------
# the lines the session's log gains while a script runs (a mark line before and after, so
# that a line held back for the next one is written; the marks are left out)
proc log_gained {script} {
  set fn [xschem get actionlog_filename]
  xschem log_action {# mark of the suite of issue 2267}
  set n0 [string length [fread $fn]]
  uplevel #0 $script
  xschem log_action {# mark of the suite of issue 2267}
  set out {}
  foreach l [split [string range [fread $fn] $n0 end] \n] { if {$l ne {} && $l ne {# mark of the suite of issue 2267}} { lappend out $l } }
  return $out
}
set LOGFN [xschem get actionlog_filename]
if {$LOGFN eq {} || ![file exists $LOGFN]} {
  say "skip: L1 the lines the road writes into the session's log (no session log on this arm: run with --logdir)"
} else {
  fresh ; del R2 ; d_type $LINE ; kbd_at .tclcmd.t.t
  set one [log_gained {drive {click:Cancel} {t_key Return 1}}]
  fresh ; del R2 ; d_type $LINE ; kbd_at .tclcmd.t.t
  set two [log_gained {drive {press press esc} {t_key Return 1}}]
  say "say: L1 the lines of one press and Cancel: {$one}"
  check "L1 THE SESSION'S LOG: the road with two more presses refused while the box waits and the box answered by Escape writes the same lines as one press answered Cancel by a click: a refused press writes no line (the lines of the road with the refused presses; background errors)" \
    [list $two $::T_BGERR] [list $one {}]
  heal
}

# ---- K1: the road with real keys ------------------------------------------------------
set REAL [expr {![catch {exec python3 $RK $::env(DISPLAY) probe} rkp] && [string match {real_keys: ok*} $rkp]}]
if {!$REAL} {
  say "skip: K1 the road typed with real keys needs python3 and the X server's XTEST ($rkp)"
} else {
  fresh ; del R2
  d_type $LINE
  set was [kbd_at .tclcmd.t.t]
  set ::T_K1 {}
  set ::BOXES {} ; set ::SNAPS {} ; set ::STEPS {} ; set ::T_BGERR {} ; set ::t_polling 1 ; set ::t_in 0
  unset -nocomplain ::t_sight
  after 80 [list t_poll [clock milliseconds]]
  ## No fixed time: the first key is sent, and the box it raises gets the other two as its
  ## steps (each a real key, and what it does is waited for with a bound before the next);
  ## the end of the road (one box came and went) is waited for with a bound too.
  set ::STEPS {rsecond snap rescape snap}
  exec python3 $RK $::env(DISPLAY) run k:Shift_L+Return &
  set k1_end [t_until {[llength $::BOXES] && [box_w] eq {} && !$::t_in && [t_under] == 0} 40000]
  set ::T_K1 [snap]
  set ::t_polling 0 ; catch {update}
  check "K1 THE ROAD WITH REAL KEYS (made by the X server): Shift+Return, then Shift+Return again while the box waits, then Escape: one box came and the keyboard was in the dialog's text, the second press said its sentence once, Escape answered the box, the dialog is up with its text, no background error, the edit and its mark stay, `puts` is whole (the keyboard before; the boxes; the second press said its sentence, then the dialog up, a box up, the text, the two sentences; Escape took the box away, then the same; the road ended; at the end; background errors; R2 on the sheet; modified; `puts`)" \
    [list $was $::BOXES $::SNAPS $k1_end $::T_K1 $::T_BGERR [has R2] [xschem get modified] [puts_state]] \
    [list .tclcmd.t.t {{{Ask Save} .tclcmd.t.t}} [list {rsecond 1} [list 1 1 $LINE 1 0] {rescape 1} [list 1 0 $LINE 1 0]] 1 [list 1 0 $LINE 1 0] {} 0 1 {1 0 1}]
  heal
}

# ---- K2 K3: Escape typed BEFORE the box has come (real keys; the order is forced) --------
# K2: the text works before it asks (k_hold: 1.5 s without the event loop, and then until the
# keys have ALL been typed: the sender leaves a mark when it is done), so that the Escape typed
# 0.6 s behind Shift+Return waits in the queue when the box is asked and is the first thing
# the box's own wait reads. K3: the keys in one burst, sent while this script holds xschem's
# loop: both wait in the queue, the Escape right behind the Return that asks the box.
set ::K_MARK [file join $scratch k_keys_typed]
proc k_hold {} {
  after 1500
  set t0 [clock milliseconds]
  while {![file exists $::K_MARK] && [clock milliseconds] - $t0 < 20000} { after 50 }
  set ::K_HELD [file exists $::K_MARK]
}
if {!$REAL} {
  say "skip: K2 K3 Q3 an Escape typed before the box has come, and the key typed after the menu's entry, need real keys ($rkp)"
} else {
  foreach {row text} {K2 {k_hold ; xschem clear schematic} K3 {set ::K_HELD 1 ; xschem clear schematic}} {
    fresh ; del R2
    catch {destroy .tclcmd}
    d_type $text
    set was [kbd_at .tclcmd.t.t]
    file delete -force $::K_MARK ; set ::K_HELD -
    set s0 [xschem get semaphore]
    set ::BOXES {} ; set ::SNAPS {} ; set ::T_BGERR {} ; set ::t_polling 1 ; set ::t_in 0
    unset -nocomplain ::t_sight
    after 80 [list t_poll [clock milliseconds]]
    set ::STEPS {snap rescape snap}
    if {$row eq {K2}} {
      exec sh -c {python3 "$1" "$2" run k:Shift_L+Return w:600 k:Escape ; : > "$3"} sh $RK $::env(DISPLAY) $::K_MARK &
      set k_end [t_until {$::K_HELD ne {-} && [t_under] <= 0 && [box_w] eq {} && !$::t_in} 60000]
    } else {
      exec python3 $RK $::env(DISPLAY) run k:Shift_L+Return k:Escape
      set k_end [t_until {$::K_HELD ne {-} && [t_under] <= 0 && [box_w] eq {} && !$::t_in} 40000]
    }
    set ::t_polling 0 ; catch {update}
    set s1 [xschem get semaphore]
    set k_snap [snap] ; set k_bg $::T_BGERR ; set k_boxes $::BOXES ; set k_snaps $::SNAPS
    set k_sheet [list [has R2] [xschem get modified]]
    set k_del [sheet_delete]
    check "$row ESCAPE TYPED BEFORE THE BOX HAS COME, real keys ([expr {$row eq {K2} ? {a text that works for a second and a half before it asks, Shift+Return, Escape 0.6 s later: the Escape waits in the queue when the box is asked} : {Shift+Return and Escape in one burst}}]): the box is NOT destroyed under its own wait: it comes and waits, the dialog says the sentence of a close once; a hand that then waits for the box and types Escape is answered Cancel; the window's busy count is as before, and THE NEXT ACTION ON THE SHEET, R1 selected and the key Delete, deletes R1 (the keyboard before; the keys were all typed before the text asked; the boxes; at the box: the dialog up, a box up, the text, the two sentences; Escape took the box away, then the same; the road ended; at the end; the busy count's change; background errors; R2 on the sheet, modified; Delete took R1; `puts`)" \
      [list $was $::K_HELD $k_boxes $k_snaps $k_end $k_snap [expr {$s1 - $s0}] $k_bg $k_sheet $k_del [puts_state]] \
      [list .tclcmd.t.t 1 {{{Ask Save} .tclcmd.t.t}} [list [list 1 1 $text 0 1] {rescape 1} [list 1 0 $text 0 1]] 1 [list 1 0 $text 0 1] 0 {} {0 1} 1 {1 0 1}]
    sem_back $row ; heal ; catch {destroy .dialog}
  }

  # ---- Q3: the menu's entry while a text waits by itself, NO box up: the keyboard --------
  proc q3_go {k} {
    if {![info exists ::T_n_in]} { if {$k < 100} { after 50 [list q3_go [incr k]] } else { set ::Q3_R {the text did not start} ; set ::T_never gaveup } ; return }
    if {[catch {
      set o {}
      lappend o [list sheet [kbd_at .drw]]
      lappend o [list under [t_until {[wm stackorder .tclcmd isbelow .]}]]
      set id0 [winfo id .tclcmd]
      menu_pick Tools {Execute TCL command}
      lappend o [list above [t_until {[wm stackorder .tclcmd isabove .]}]]
      lappend o [list kbd [t_until {[focus -displayof .] eq {.tclcmd}} 5000] [focus -displayof .]]
      lappend o [list same [expr {[winfo exists .tclcmd] && [winfo id .tclcmd] eq $id0}] [d_text] [d_pane]]
      xschem unselect_all ; xschem select instance [idx R1]
      exec python3 $::RK $::env(DISPLAY) run k:Delete k:Escape
      lappend o [list keys [t_until {![d_up]} 5000] [has R1]]
      set ::Q3_R $o
    } e]} { set ::Q3_R "RAISED: [string range $e 0 160]" }
    xschem unselect_all
    set ::T_never 1
  }
  fresh
  unset -nocomplain ::T_n_in ::T_never ; set ::Q3_R -
  catch {destroy .tclcmd}
  d_type $NT ; kbd_at .tclcmd.t.t
  set ::T_BGERR {}
  after 50 [list q3_go 0]
  t_key Return 1
  catch {update}
  check "Q3 Tools > `Execute TCL command` PICKED WHILE A TEXT WAITS BY ITSELF, NO BOX UP, the keyboard on the sheet and the dialog under the main window: the SAME dialog comes above the main window AND HAS THE KEYBOARD, as the dialog made anew has at every other pick; nothing is said; THE KEYS TYPED NEXT (real keys: Delete with R1 selected on the sheet, then Escape) are not the sheet's: R1 stays, and Escape closes the dialog (the keyboard on the sheet; the dialog under the main window; above it after the entry; the keyboard came to the dialog, where it is; the same window, its text, its pane; Escape closed the dialog, R1 on the sheet; background errors; `puts`; a text under way)" \
    [list $::Q3_R $::T_BGERR [puts_state] [t_under]] \
    [list [list {sheet .drw} {under 1} {above 1} {kbd 1 .tclcmd} [list same 1 $NT {}] {keys 1 1}] {} {1 0 1} 0]
  heal ; catch {destroy .dialog}
}

# ---- W1 W2: a box `Ask Save` destroyed under its own wait ------------------------------
# (by a script, at the first idle moment after the box was asked: before the box has passed
# its wait; W2 with wm_fix on, where the box waits a first time before it is filled)
foreach {row fix} {W1 0 W2 1} {
  fresh ; set ::T_BGERR {}
  set fix0 $::wm_fix ; set ::wm_fix $fix
  set s0 [xschem get semaphore]
  after idle {catch {destroy .dialog}}
  set rc [catch {ask_save {A question of the suite?}} ans]
  set ::wm_fix $fix0
  set s1 [xschem get semaphore]
  set g {} ; catch {set g [grab current .]}
  set w_del [sheet_delete]
  check "$row A BOX `Ask Save` DESTROYED UNDER ITS OWN WAIT ([expr {$fix ? {wm_fix on: under its first wait, before it is filled} : {wm_fix off}}]; destroyed by a script at the first idle moment after it was asked): ask_save raises nothing and answers as Cancel does, the window's busy count is as before, nobody holds the pointer, and THE NEXT ACTION ON THE SHEET, R1 selected and the key Delete, deletes R1 (the catch code, the answer; the busy count's change; the box is there; the pointer's holder; background errors; Delete took R1)" \
    [list $rc $ans [expr {$s1 - $s0}] [winfo exists .dialog] $g $::T_BGERR $w_del] \
    [list 0 {} 0 0 {} {} 1]
  sem_back $row ; catch {destroy .dialog} ; catch {grab release .dialog}
}

# ---- N4: a refused text is kept: the corner does not lose it ---------------------------
proc n4_go {k} {
  if {![info exists ::T_n_in]} { if {$k < 100} { after 50 [list n4_go [incr k]] } else { set ::N_STEPS {the text did not start} ; set ::T_never gaveup } ; return }
  if {[catch {
    set o {}
    .tclcmd.b.close invoke ; update
    menu_pick Tools {Execute TCL command} ; update ; d_open
    .tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 {puts a_refused_text}
    .tclcmd.b.ok invoke
    lappend o [list refused [expr {[lindex [d_pane] end] eq "$::RUNNING Nothing was evaluated."}] [d_text]]
    t_step corner ; update
    lappend o [list corner [d_up]]
    menu_pick Tools {Execute TCL command} ; update ; d_open
    lappend o [list again [d_up] [d_text]]
    set ::N_STEPS $o
  } e]} { set ::N_STEPS "RAISED: [string range $e 0 160]" }
  set ::T_never 1
}
fresh
unset -nocomplain ::T_n_in ::T_never ; set ::N_STEPS -
catch {destroy .tclcmd}
d_type $NT ; kbd_at .tclcmd.t.t
set ::T_BGERR {}
after 50 [list n4_go 0]
t_key Return 1
catch {update}
check "N4 A REFUSED TEXT IS KEPT: a text waits by itself, `Close`, the menu's entry (the dialog anew), `puts a_refused_text` typed there and `Evaluate`: refused with the sentence; THE WINDOW'S CORNER closes the dialog; the menu's entry again: the dialog shows the text that was refused, not the first one (the press was refused, the field; after the corner: the dialog up; after the entry: up, its text; background errors; `puts`)" \
  [list $::N_STEPS $::T_BGERR [puts_state]] \
  [list [list {refused 1 {puts a_refused_text}} {corner 0} {again 1 {puts a_refused_text}}] {} {1 0 1}]
heal

# ---- E1: a text that ends with an error after its dialog was closed --------------------
set ESAID "A text of Tools > Execute TCL command ended with an error after its dialog was closed:"
proc e_said {} {
  if {![winfo exists .ciw.l.t]} { return - }
  set o {}
  foreach l [split [.ciw.l.t get 1.0 end] \n] { if {[string first $::ESAID $l] == 0} { lappend o [string trim [string range $l [string length $::ESAID] end]] } }
  return $o
}
proc e_go {k again} {
  if {![info exists ::T_n_in]} { if {$k < 100} { after 50 [list e_go [incr k] $again] } else { set ::E_UP {the text did not start} ; set ::T_never gaveup } ; return }
  catch {
    .tclcmd.b.close invoke ; update ; set ::E_UP [d_up]
    if {$again} { menu_pick Tools {Execute TCL command} ; update ; d_open ; lappend ::E_UP [d_up] }
  }
  set ::T_never 1
}
set e_got {}
foreach {again word} {0 boom_with_no_dialog_up 1 boom_with_a_dialog_up} {
  unset -nocomplain ::T_n_in ::T_never ; set ::E_UP -
  catch {destroy .tclcmd}
  d_type "set ::T_n_in 1 ; puts printed_first ; vwait ::T_never ; error \"$word\\nits second line\""
  kbd_at .tclcmd.t.t
  set ::T_BGERR {}
  after 50 [list e_go 0 $again]
  t_key Return 1
  catch {update}
  lappend e_got [list $::E_UP [d_up] [e_said] [expr {[lsearch -exact [d_pane] $word] >= 0}] $::T_BGERR [puts_state] [t_under]]
}
check "E1 A TEXT THAT ENDS WITH AN ERROR AFTER ITS DIALOG WAS CLOSED (`Close` while it waits by itself) and with no dialog up at its end: ONE line in the Command window says that a text of Tools > Execute TCL command ended with an error after its dialog was closed, and the error's first line; no background error, `puts` whole. THE SAME with the dialog opened again before the text ends: the error is in the dialog's pane and the Command window gains no line (per round: the dialog up after Close (and after the entry); up at the end; the lines of the Command window that say it; the dialog's pane has the error's first line; background errors; `puts`; a text under way)" \
  $e_got \
  [list [list 0 0 {boom_with_no_dialog_up} 0 {} {1 0 1} 0] [list {0 1} 1 {boom_with_no_dialog_up} 1 {} {1 0 1} 0]]
heal

} e]} { say "FAIL: suite ABORTED -> $e : FAIL" ; say $::errorInfo ; incr fail }
catch { heal }
catch { destroy .tclcmd }
catch { destroy .alert }
catch { xschem set_modify 0 }
t_finish
