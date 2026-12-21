# Issue 2240: THE REPLAY DOOR ASKS ONCE WHEN THE SESSION HOLDS UNSAVED WORK, WHERE A PERSON
# GAVE THE DOOR. The issue file quotes the question and its answer. Measured before: a
# replayed `xschem load {file}` took an unsaved sheet with no box. The door is Tools >
# `Replay action log...` (replay_action_log_dialog, then replay_action_log_run with the file)
# and the older command replay_action_log; the question is replay_unsaved_ask, asked only
# where replay_door_by_hand says a person gave the door (src/xschem.tcl): the menu's entry,
# and a line typed by hand in the Command window whose command is the door. The box is
# `ask_save` with Yes and No.
#
# Rows (the ones about the box need a display; a row that expects NO box runs with the same
# watcher as the others, so a box that came wrongly is answered, written down and red):
#   S1..S6    never asked in a script: `source`, the older command and the door's command
#             called by a script and by a proc, a file given to `source` that calls the door
#   N1        without a display the door is not asked and replays as before
#   S7 S8 S9  never asked, typed: `source <a file that calls the door>`, a designer's proc
#             that calls the door, `source <the log>`
#   S10 S11   never asked: a timer's call of the door while a line of a person (typed in
#             the Command window, given in the Execute TCL dialog) waits in `vwait`
#   A1..A4    the menu's entry over one unsaved edit: ONE box, its title, words and buttons;
#             `n`, Return, Escape and a click on No carry out nothing, the one sentence
#   A5        the case of the issue: a replayed `xschem load {file}`, No keeps the sheet
#   A6        Yes replays as before: the saved sheet byte for byte as after `source`
#   T1 T2     the door's command TYPED in the Command window asks; No (and its dialog typed)
#   A7 A8     the older command typed asks too (No; Yes)
#   P1 P2     the command palette's entry asks as the menu's entry does (No; Yes)
#   X1 X2     the Execute TCL dialog: the door's command, the older command and the door's
#             dialog given there ask as the menu's entry does (No; Yes) (issue 2294)
#   A9 A10    a file given to the door by a line of a file is not asked about again
#   A11       nothing unsaved: no box
#   A12       a file that cannot be read: no box, the door's own sentence
#   A13 A14   two tabs name both sheets; four name three `and 1 more`
#   A17       the box closed by its corner answers No
#   A18       a second WINDOW holds the unsaved work, the window in front is saved: asked
#   A19       a sheet never saved: asked, and named
#   C1        with the keyboard in the Command window's line the box leaves it there: it is
#             answered by a click (the rule of every box of ask_save)
#   W1 W2     ONE LINE AT A TIME (found at the rehearsal of the look cards): while a typed
#             line is under way, a second Return in the Command window's line carries out
#             nothing, leaves its text in the line and says one sentence; the same when the
#             first line ends in an error; the next Return is carried out as ever
#   W3 W4     the road itself: the box up with the keyboard in the line, `y` and Return typed
#             there, then No: no background error (Tk makes its `Application Error` box of
#             one), the door's one sentence and no other; W4: the session's log too
#   C2 W5     the rows' own reading: the keyboard handed over late is waited for, and one that
#             does not come is read where it is; the line that says which window became
#             active is in the Command window and is no line of a row
#   E1        the Edit Properties form up: the question cannot be asked, the replay is not
#             started and the sentence names the form
#   E2        a second press of the menu's entry while the first one's question stands: not
#             started, and the sentence says to answer the question that is up
#   A15       the keyboard after the box is where it was (the Library Manager's list)
#   A16       after Yes a replayed `xschem exit force` over that work is still refused
#   K1        a REAL Return (the X server's key) lands in the box and answers No
#   L1 L2 L3  the session's log after No: the comment of a door given up, never a live
#             line (the door's command typed; the older command typed; the menu's entry)
#   H1..H5    a typed line that HOLDS MORE than the door: where it asks (a wire and the door,
#             the door and a wire, `set r [door]`) No makes the WHOLE line a comment and one
#             more sentence says so; that part of the log replayed in a FRESH xschem (a
#             second process under its own timeout) draws nothing of the refused file.
#             `source <macro>` and a designer's proc typed are not asked and stay live lines
#   P3        the palette's entry, No: the log holds the comment the menu's entry leaves;
#             that part of the log replayed in a fresh xschem carries out nothing
# A box that no answer closed within its bound is answered by a click on No and the row
# says `clicked`.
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
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}
set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch replay_asks_once_2240]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
# the sheets: {file, the device a row deletes there}
set SHEETS {}
foreach {nm dev} {tb R2 other R7 third R8 fourth R9} {
  set S($nm) [file join $scratch $nm.sch]
  set TXT($nm) "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/res} 300 0 0 0 {name=$dev value=2k}"
  lappend SHEETS $nm $dev
}
set TB $S(tb)
# the files given to the door
set LOGW [file join $scratch wire.log]
wfile $LOGW "# xschem action log\nxschem wire 100 100 200 100\nset ::T_AFTER 1"
set LOGL [file join $scratch load.log]
wfile $LOGL "# xschem action log\nxschem load {$S(other)}\nset ::T_AFTER 1"
set LOGO [file join $scratch outer_door.log]
# (issue 2294: a door's line inside a file that is being replayed names the log the session
# replayed with the record of its bytes; a line without the record stops the replay)
wfile $LOGO "# xschem action log\nxschem wire 300 300 400 300\n[replay_door_line $LOGW [replay_log_record $LOGW]]\nset ::T_OUTER 1"
set LOGO2 [file join $scratch outer_older.log]
wfile $LOGO2 "# xschem action log\nxschem wire 300 300 400 300\nreplay_action_log {$LOGW}\nset ::T_OUTER 1"
set LOGX [file join $scratch exit_force.log]
wfile $LOGX "# xschem action log\nxschem unselect_all\nxschem exit force\nset ::T_AFTER 1"
set GONE [file join $scratch not_there.log]

proc idx {nm} {
  set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
  }
  return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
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
  foreach f [glob -nocomplain -directory $::scratch *~*] { file delete $f }
  foreach {nm dev} $::SHEETS { wfile $::S($nm) $::TXT($nm) ; file mtime $::S($nm) [expr {[clock seconds] - 100}] }
  set ::autosave_backup 1
  xschem load $::TB
  xschem unselect_all
  unset -nocomplain ::T_AFTER ::T_OUTER
}
# the sheet in front: {its file, modified, wires, the edit's device is there, the file's last line ran, the outer file's last line ran}
proc st {} { list [file tail [xschem get schname]] [xschem get modified] [xschem get wires] [has R2] [info exists ::T_AFTER] [info exists ::T_OUTER] }
proc said_mark {} { if {$::GUI && [winfo exists .ciw.l.t]} { set ::T_CIW0 [.ciw.l.t index end-1c] } }
proc said {} {
  if {!($::GUI && [winfo exists .ciw.l.t])} { return {} }
  set out {}
  foreach l [split [.ciw.l.t get $::T_CIW0 end-1c] \n] { if {[string match {# replay*} $l] || [string match {# the typed line*} $l]} { lappend out $l } }
  return $out
}
proc words {names} { return "This session holds unsaved work ($names). A replayed log can load other sheets over it. Replay here anyway?" }
set NOT "# replay of {%s} not started: this session holds unsaved work. Save it, or start a fresh xschem, and replay again."
set FORMUP "# replay of {%s} not started: this session holds unsaved work, and the question could not be asked while %s is up. Close it and replay again."
set AGAIN "# replay of {%s} not started: answer the question that is already up."
set MORE "# the typed line held more than the replay: the whole line is in the session's log as a comment, so a replay of that log repeats nothing of it."

# every call of ask_save is counted (the real one runs after the count)
set ::ASKS 0
rename ::ask_save ::t_counted_ask_save
proc ::ask_save {args} { incr ::ASKS ; return [uplevel 1 [linsert $args 0 ::t_counted_ask_save]] }

# A key as a hand types it, generated on the main window: Tk hands it to the widget that
# holds the keyboard (a press with no time on it can read as a repeat of a held key)
set ::t_time 5000
proc t_key {k} {
  lassign [winfo pointerxy .] X Y
  incr ::t_time 700
  event generate . <KeyPress> -keysym $k -rootx $X -rooty $Y -time $::t_time
  incr ::t_time 60
  event generate . <KeyRelease> -keysym $k -rootx $X -rooty $Y -time $::t_time
}
set RK [file join $here real_keys.py]
set REAL 0 ; set rkp {no display}
if {$GUI} {
  set REAL [expr {![catch {exec python3 $RK $::env(DISPLAY) probe} rkp] && [string match {real_keys: ok*} $rkp]}]
  bind T_Land <KeyPress> {lappend ::LANDED [list %W %K]}
}
# Every box `.dialog` that comes up is written down: {its title, its words, its buttons, the
# button with the default ring, the widget that holds the keyboard, the answer it got}, then
# it gets the next answer of ::ANS: key:<keysym> (a generated key), click:<Yes|No>, corner
# (closed as the window manager's corner closes it), again (the menu's entry picked a second
# time while the box stands, then a click on No), real:<keysym> (a key made by the X
# server), line:<letters> (the letters and Return as generated keys while the keyboard is in
# the Command window's line; the box then gets the next answer too). A box still up 4 s later is answered by a click on No and noted. A form that a
# row itself put up (::T_FORM, its title) is not a box.
set ::BOXES {} ; set ::ANS {} ; set ::T_FORM {} ; set ::t_polling 0
proc t_poll {t0} {
  if {[winfo exists .dialog] && [winfo ismapped .dialog] && [winfo exists .dialog.f1.b1]
      && ($::T_FORM eq {} || [wm title .dialog] ne $::T_FORM)} {
    set id [winfo id .dialog]
    if {![info exists ::t_sight] || $::t_boxid ne $id} { set ::t_boxid $id ; set ::t_sight [clock milliseconds] ; set ::t_keyed 0 ; after 250 [list t_poll $t0] ; return }
    if {!$::t_keyed} {
      set ::t_keyed 1
      set f {} ; catch {set f [focus -displayof .]}
      set a [lindex $::ANS 0] ; set ::ANS [lrange $::ANS 1 end]
      set btn {} ; set ring {}
      foreach {b nm} {b1 Yes b2 Cancel b3 No} {
        if {![winfo exists .dialog.f1.$b]} continue
        lappend btn $nm ; if {[.dialog.f1.$b cget -default] eq {active}} { lappend ring $nm }
      }
      set w {} ; catch {set w [.dialog.l1 cget -text]}
      lappend ::BOXES [list [wm title .dialog] $w $btn $ring $f $a]
      lassign [split $a :] how what
      switch -- $how {
        key    { t_key $what }
        click  { .dialog.f1.[dict get {Yes b1 No b3} $what] invoke }
        corner { set c [wm protocol .dialog WM_DELETE_WINDOW] ; if {$c ne {}} { uplevel #0 $c } else { destroy .dialog } }
        again  { set ::T_AGAIN [list [catch {menu_pick Tools {Replay action log...}} rr] $rr] ; .dialog.f1.b3 invoke }
        real   { catch {bindtags .dialog [linsert [bindtags .dialog] 0 T_Land]} ; exec python3 $::RK $::env(DISPLAY) run k:$what & }
        line   { foreach k [split $what {}] { t_key $k } ; t_key Return ; set ::T_LINE_THEN [.ciw.c.e get 1.0 end-1c] ; set ::t_keyed 0 }
      }
    } elseif {[clock milliseconds] - $::t_sight > 4000} {
      lset ::BOXES end [concat [lindex $::BOXES end] clicked]
      if {[winfo exists .dialog.f1.b2]} { .dialog.f1.b2 invoke } else { .dialog.f1.b3 invoke }
    }
  } else {
    unset -nocomplain ::t_sight
  }
  if {[clock milliseconds] - $t0 < 30000 && $::t_polling} { after 80 [list t_poll $t0] }
}
# a script run with the answers its boxes get: {what it answered, the boxes that came up}.
# Without a display there is no box and nothing to watch: the script runs as it is.
proc press {answers script} {
  set ::BOXES {} ; set ::ANS $answers ; set ::ASKS 0
  if {$::GUI} {
    set ::t_polling 1
    unset -nocomplain ::t_sight
    said_mark
    after 80 [list t_poll [clock milliseconds]]
  }
  if {[catch {uplevel #0 $script} r]} { set r "RAISED:[string range $r 0 160]" }
  set ::t_polling 0
  if {$::GUI} { catch {update} }
  return [list $r $::BOXES]
}
# THE MENU'S ENTRY, picked as a hand picks it (the entry's own invoke, through the wrapper of
# every menu pick); the chooser is stood in for and answers the file. What the entry's
# command answered comes back: the door's 1 or 0.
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
set ::CHOSEN {} ; set ::CHOOSERS 0
if {$GUI} {
  rename ::tk_getOpenFile ::t_real_getOpenFile
  proc ::tk_getOpenFile {args} { incr ::CHOOSERS ; return $::CHOSEN }
}
proc mdoor {answers file} {
  set ::CHOSEN $file
  return [press $answers [list menu_pick Tools {Replay action log...}]]
}
# THE COMMAND PALETTE's entry of the door, picked as a hand picks it: the palette opened, the
# query put into its line, the entry highlighted, then the palette's own runner (what Return
# there calls). The runner hands nothing back: `picked` or `no-entry`.
proc t_palette {} {
  command_palette ; update
  set ::palette_query {Replay action log} ; palette_refilter ; update
  set i -1 ; set k 0
  foreach row $::palette_rows { if {[dict get $row command] eq {replay_action_log_dialog}} { set i $k ; break } ; incr k }
  if {$i < 0} { catch {destroy .cmd_palette} ; return no-entry }
  .cmd_palette.l selection clear 0 end ; .cmd_palette.l selection set $i ; .cmd_palette.l activate $i
  palette_run
  return picked
}
proc pdoor {answers file} { set ::CHOSEN $file ; return [press $answers t_palette] }
# THE EXECUTE TCL DIALOG: the line put into its text, then its button's own command; the
# catch code of that command comes back
proc t_tclcmd {line} {
  if {[catch {tclcmd} r] || ![winfo exists .tclcmd.t.t]} { return no-dialog }
  .tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 $line
  set rc [catch {tclcmd_ok_button} r]
  catch {destroy .tclcmd}
  return $rc
}
proc xdoor {answers line} { return [press $answers [list t_tclcmd $line]] }
# the boxes without the widget that holds the keyboard (where a row's own dialog decides it)
proc nofocus {boxes} { set o {} ; foreach b $boxes { lappend o [lreplace $b 4 4] } ; return $o }
proc box1nf {names ans} { return [list [list {Replay action log} [words $names] {Yes No} No $ans]] }
# the door's box raised from the Execute TCL dialog: the box holds the keyboard while it is up, as at the menu's door
proc box1x {names ans} { return [list [list {Replay action log} [words $names] {Yes No} No .dialog $ans]] }
# a line typed in the Command window (the line put into its entry, then its Return's command)
proc typed {answers line} {
  return [press $answers [list t_typed $line]]
}
proc t_typed {line} {
  .ciw.c.e delete 1.0 end ; .ciw.c.e insert end $line
  uplevel #0 ciw_exec
  return {}
}
# where the keyboard is before a row presses the door: asked for, then waited for (bounded)
proc kbd_at {w} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < 5000} {
    catch {focus -force $w} ; update
    if {[focus -displayof .] eq $w} { break }
    set ::t_w 0 ; after 150 {set ::t_w 1} ; vwait ::t_w
  }
  return [focus -displayof .]
}
# where the keyboard is once it has settled: while the window manager hands it over after a
# box it is for a moment in no window of xschem, and on a loaded machine it can be in another
# window of xschem first. Given the widget a row expects, the wait goes on until the keyboard
# is there (bounded by ::T_KBD_MS); what comes back is where the keyboard IS at the end, so a
# keyboard that stays elsewhere is read as elsewhere.
set ::T_KBD_MS 4000
proc kbd_now {{want {}}} {
  set t0 [clock milliseconds]
  set bound [expr {$want eq {} ? 2000 : $::T_KBD_MS}]
  while {[clock milliseconds] - $t0 < $bound} {
    set f [focus -displayof .]
    if {$f ne {} && ($want eq {} || $f eq $want)} { break }
    set ::t_w 0 ; after 100 {set ::t_w 1} ; vwait ::t_w
  }
  return [focus -displayof .]
}
# every window of this xschem: {its sheet, modified, wires}, sorted; the first window is in front after it
proc win_states {} {
  set o {}
  foreach w [xschem windows] {
    catch {xschem new_schematic switch [lindex $w 0]}
    lappend o [list [file tail [xschem get schname]] [xschem get modified] [xschem get wires]]
  }
  catch {xschem new_schematic switch .drw}
  return [lsort $o]
}
proc box1 {names ans} { return [list [list {Replay action log} [words $names] {Yes No} No .dialog $ans]] }
set MACRO [file join $scratch macro_calls_door.tcl]
wfile $MACRO "replay_action_log_run {$LOGW}"
proc ::t_my_replay {f} { return [replay_action_log $f] }
proc ::t_my_door {f} { return [replay_action_log_run $f] }
# ---- one line at a time (rows W) ----------------------------------------------------------
set UNDERWAY "A command is still under way (a box may be waiting for its answer): answer it first. This line was not carried out."
# every line the Command window gained since said_mark; how often it says the sentence of a
# second Return, and the tags (the colour) of that sentence
# (the line that says which window became active, `window <n> activated: <name>`, is written
#  when the window manager hands the keyboard over, and on a loaded machine that can be after
#  a row's mark: it is no line of what a row did, and is left out here)
proc pane {} {
  if {!($::GUI && [winfo exists .ciw.l.t])} { return {} }
  set out {}
  foreach l [split [.ciw.l.t get $::T_CIW0 end-1c] \n] { if {$l ne {} && ![regexp {^window [0-9]+ activated: } $l]} { lappend out $l } }
  return $out
}
proc w_count {} { set n 0 ; foreach l [pane] { if {$l eq $::UNDERWAY} { incr n } } ; return $n }
proc w_colour {} {
  set i [.ciw.l.t search -exact -- $::UNDERWAY $::T_CIW0 end]
  if {$i eq {}} { return {not said} }
  return [.ciw.l.t tag names $i]
}
# `puts` as it stands: {the command kept aside while a line is under way, 1 when `puts` is the
# Command window's stand-in for it}
proc w_puts {} { return [list [info commands ::ciw_saved_puts] [expr {[llength [info procs ::puts]] && [string match *ciw_capture_puts* [info body ::puts]]}]] }
# A LINE OF THE TEST'S THAT IS UNDER WAY puts a second text into the Command window's line and
# calls its Return's command, as a second Return does while the first line waits. Written
# down: {the catch code and the answer of that Return, the text in the line after it, the
# second text was evaluated, the history's last line}. Then the first line comes back, or
# ends in an error.
proc ::t_w_second {text err} {
  .ciw.c.e delete 1.0 end ; .ciw.c.e insert end $text
  set rc [catch {uplevel #0 ciw_exec} r]
  set ::T_W2ND [list $rc $r [.ciw.c.e get 1.0 end-1c] [info exists ::T_W_RAN] [lindex $::ciw_history end]]
  if {$err} { error {the first line's own error} }
  return first-came-back
}
# an error raised inside a binding is a background error, and Tk's box for it (`Application
# Error`) holds the grab and blocks the suite: it is written down instead, for the road's time
proc ::t_bgerr {msg opts} { lappend ::T_BGERR $msg }
# THE ROAD OF THE REHEARSAL: unsaved work, the keyboard in the Command window's line, the
# door's command typed there; while the box stands `y` and Return are typed (they land in the
# line), then a click on No. {the widget with the keyboard before; the boxes: the one box,
# written down at each of its two answers; the text in the line right after the second
# Return; the background errors; the sheet ...; the door's sentences; how often the sentence
# of a second Return is said; its colour; the text in the line afterwards; the history's last
# line; `puts`}
proc w_road {} {
  fresh ; del R2
  catch {wm deiconify .ciw} ; catch {raise .ciw} ; update
  set was [kbd_at .ciw.c.e]
  set ::T_BGERR {} ; unset -nocomplain ::T_LINE_THEN
  set old [interp bgerror {}] ; interp bgerror {} ::t_bgerr
  set ::T_W_L0 -1
  if {[info exists ::LOGFN] && $::LOGFN ne {} && [file exists $::LOGFN]} { set ::T_W_L0 [string length [rbin $::LOGFN]] }
  set r [typed {line:y click:No} "replay_action_log_run $::LOGW"]
  catch {update}   ;# a background error is handed over when the event loop is idle
  interp bgerror {} $old
  set got [list $was [lindex $r 1] [expr {[info exists ::T_LINE_THEN] ? $::T_LINE_THEN : {-}}] $::T_BGERR [st] [said] [w_count] [w_colour] \
                [.ciw.c.e get 1.0 end-1c] [lindex $::ciw_history end] [w_puts]]
  .ciw.c.e delete 1.0 end
  return $got
}
proc w_road_exp {} {
  set b [list {Replay action log} [words tb.sch] {Yes No} No .ciw.c.e]
  return [list .ciw.c.e [list [concat $b line:y] [concat $b click:No]] y {} {tb.sch 1 0 0 0 0} [list [format $::NOT $::LOGW]] 1 error \
               y "replay_action_log_run $::LOGW" {{} 0}]
}

if {[catch {

if {$GUI} { catch {ciw_create} ; update ; kbd_at .drw }
# ---- never asked in a script (both arms): a box that came is answered No and shows -------
foreach {row what script exp} [list \
  S1 {`source <file>`}                                                        [list source $LOGW]                 1 \
  S2 {the older command `replay_action_log <file>` CALLED BY A SCRIPT}       [list replay_action_log $LOGW]      1 \
  S3 {the older command called by A PROC of the designer's own}              [list t_my_replay $LOGW]            1 \
  S4 {THE DOOR'S COMMAND `replay_action_log_run <file>` CALLED BY A SCRIPT}  [list replay_action_log_run $LOGW]  1 \
  S5 {the door's command called by A PROC of the designer's own}             [list t_my_door $LOGW]              1 \
  S6 {A FILE GIVEN TO `source` whose line is the door's command}             [list source $MACRO]                1] {
  fresh ; del R2
  set r [press {click:No} $script]
  check "$row $what over an unsaved edit: NOT ASKED, the file runs as written, as before the issue (what the call answered; the boxes that came up; calls of ask_save; the sheet, modified, wires, R2, the last line ran, -)" \
    [list [lindex $r 0] [lindex $r 1] $::ASKS [st]] [list $exp {} 0 {tb.sch 1 1 0 1 0}]
}

if {!$GUI} {
  fresh ; del R2 ; set ::ASKS 0
  set r [replay_action_log_run $LOGW]
  check "N1 WITHOUT A DISPLAY the door is not asked and replays as before (the door's answer; calls of ask_save; the sheet, modified, wires, R2, the last line ran, -)" \
    [list $r $::ASKS [st]] [list 1 0 {tb.sch 1 1 0 1 0}]
  puts "skip: S7 S8 S9 S10 S11 A1 A2 A3 A4 A5 A6 T1 T2 A7 A8 P1 P2 X1 A9 A10 A11 A12 A13 A14 A17 A18 A19 C1 C2 W1 W2 W3 W5 E1 E2 A15 A16 K1 L1 L2 L3 W4 H1 H2 H3 H4 H5 P3 the door given by the menu's entry or by a typed line (no display: no menu, no Command window, no box; the door replays as before, row N1)"
} else {

# ---- never asked, TYPED: a file given to `source`, a designer's proc ----------------------
foreach {row what line} [list \
  S7 {`source <a file whose line is the door's command>` TYPED in the Command window} "source $MACRO" \
  S8 {a designer's proc that calls the door, TYPED}                                    "t_my_door $LOGW" \
  S9 {`source <the log>` TYPED}                                                        "source $LOGW"] {
  fresh ; del R2 ; kbd_at .drw
  set r [typed {click:No} $line]
  check "$row $what over an unsaved edit: NOT ASKED (the line's command is not the door), the file runs as written (the boxes that came up; calls of ask_save; the sheet, modified, wires, R2, the last line ran, -)" \
    [list [lindex $r 1] $::ASKS [st]] [list {} 0 {tb.sch 1 1 0 1 0}]
}

# ---- never asked: a timer's call while a hand's line waits (the mark of a hand is still set)
foreach {row what how} {
  S10 {a line typed in the Command window} typed
  S11 {a line given in the Execute TCL dialog} xdoor
} {
  fresh ; del R2 ; kbd_at .drw
  set ::t_go 0 ; unset -nocomplain ::T_TIMER
  set t_a [after 300 "set ::T_TIMER \[replay_action_log_run {$LOGW}\] ; set ::t_go 1"]
  set t_b [after 6000 {set ::t_go 1}]
  set r [$how {click:No} "vwait ::t_go"]
  after cancel $t_a ; after cancel $t_b
  check "$row A TIMER'S CALL of the door while $what waits in `vwait` (the mark of a typed line is still set then): NOT ASKED, it is a script's call; the file runs as written (the door's answer to the timer; the boxes; calls of ask_save; the sheet ...)" \
    [list [expr {[info exists ::T_TIMER] ? $::T_TIMER : {-}}] [lindex $r 1] $::ASKS [st]] [list 1 {} 0 {tb.sch 1 1 0 1 0}]
}

# ---- the menu's entry over ONE unsaved edit: the box, and No in its four forms -----------
foreach {row ans what} {
  A1 key:n      {the key `n`}
  A2 key:Return {Return}
  A3 key:Escape {Escape}
  A4 click:No   {a click on `No`}
} {
  fresh ; del R2 ; kbd_at .drw
  set c0 $::CHOOSERS
  set r [mdoor [list $ans] $LOGW]
  check "$row Tools > `Replay action log...` and a file, over an unsaved edit: ONE box titled `Replay action log`, its words name the sheet, buttons Yes and No with the ring on No, the keyboard in the box; $what answers No: the door answers 0, NOTHING of the file is carried out (no wire, its last line did not run, the edit and its mark stay) and the Command window says the one sentence (the chooser asked once; the door's answer; the boxes: title, words, buttons, ring, the widget with the keyboard, the answer; the sheet, modified, wires, R2, the last line ran, -; the sentences)" \
    [list [expr {$::CHOOSERS - $c0}] [lindex $r 0] [lindex $r 1] [st] [said]] \
    [list 1 0 [box1 tb.sch $ans] {tb.sch 1 0 0 0 0} [list [format $NOT $LOGW]]]
}

fresh ; del R2 ; kbd_at .drw
set baks0 [lsort [glob -nocomplain -directory $scratch -tails *~*]]
set r [mdoor {key:Escape} $LOGL]
check "A5 THE CASE OF THE ISSUE: a replayed `xschem load {file}` over an unsaved sheet: the box comes first; Escape: the sheet in front is still the edited bench, its edit, its mark and its autosave copy as they were, the other sheet is not loaded (the door's answer; the boxes; the sheet ...; the autosave copies as before; the sentences)" \
  [list [lindex $r 0] [lindex $r 1] [st] [expr {[lsort [glob -nocomplain -directory $scratch -tails *~*]] eq $baks0}] [said]] \
  [list 0 [box1 tb.sch key:Escape] {tb.sch 1 0 0 0 0} 1 [list [format $NOT $LOGL]]]

# ---- Yes: the replay as before, the saved sheet byte for byte ----------------------------
fresh ; del R2
catch {uplevel #0 [list source $LOGW]}
catch {xschem save} ; set bytes_source [rbin $TB]
fresh ; del R2 ; kbd_at .drw
set r [mdoor {key:y} $LOGW]
set st_yes [st] ; set said_yes [said]
catch {xschem save} ; set bytes_door [rbin $TB]
## (for a comparison across two codes: the same line of two runs' outputs)
puts "say: A6 the sheet saved after the door's replay: [string length $bytes_door] bytes, crc32 [zlib crc32 $bytes_door]; after `source`: [string length $bytes_source] bytes, crc32 [zlib crc32 $bytes_source]"
check "A6 YES (the key `y`): the replay runs as before, line for line: the door answers 1 and says its own sentence, the wire is drawn, the file's last line ran, and the sheet then saved is BYTE FOR BYTE the sheet saved after `source` of the same file over the same edit (the door's answer; the boxes; the sheet ...; the sentences; the saved bytes equal; the saved file holds the wire)" \
  [list [lindex $r 0] [lindex $r 1] $st_yes $said_yes [expr {$bytes_door eq $bytes_source}] [regexp -line {^N 100 100 200 100} $bytes_door]] \
  [list 1 [box1 tb.sch key:y] {tb.sch 1 1 0 1 0} [list "# replayed action log {$LOGW}"] 1 1]

# ---- typed in the Command window: the door's command, the older command ------------------
fresh ; del R2 ; kbd_at .drw
set r [typed {click:No} "replay_action_log_run $LOGW"]
check "T1 THE DOOR'S COMMAND TYPED in the Command window (`replay_action_log_run <file>`) asks as the menu's entry does; No: nothing carried out, the one sentence and no other (the boxes; the sheet ...; the sentences)" \
  [list [lindex $r 1] [st] [said]] [list [box1 tb.sch click:No] {tb.sch 1 0 0 0 0} [list [format $NOT $LOGW]]]
fresh ; del R2 ; kbd_at .drw
set ::CHOSEN $LOGW ; set c0 $::CHOOSERS
set r [typed {click:No} "replay_action_log_dialog"]
check "T2 THE DOOR'S OWN DIALOG TYPED in the Command window (`replay_action_log_dialog`, its chooser answered with the file) is the door typed by hand: asked; No: nothing carried out, the one sentence and no other (the chooser asked once; the boxes; the sheet ...; the sentences)" \
  [list [expr {$::CHOOSERS - $c0}] [lindex $r 1] [st] [said]] [list 1 [box1 tb.sch click:No] {tb.sch 1 0 0 0 0} [list [format $NOT $LOGW]]]
fresh ; del R2 ; kbd_at .drw
set r [typed {click:No} "replay_action_log $LOGW"]
check "A7 THE OLDER COMMAND TYPED in the Command window (`replay_action_log <file>`) asks too; No: nothing carried out, the one sentence (the boxes; the sheet ...; the sentences)" \
  [list [lindex $r 1] [st] [said]] [list [box1 tb.sch click:No] {tb.sch 1 0 0 0 0} [list [format $NOT $LOGW]]]
set r [typed {click:Yes} "replay_action_log $LOGW"]
check "A8 the same typed line, Yes: the file runs as before (the boxes; the sheet ...; the sentences: the older command says none)" \
  [list [lindex $r 1] [st] [said]] [list [box1 tb.sch click:Yes] {tb.sch 1 1 0 1 0} {}]

# ---- the command palette's entry asks, and so does the Execute TCL dialog ------------------
fresh ; del R2 ; kbd_at .drw
set c0 $::CHOOSERS
set r [pdoor {click:No} $LOGW]
check "P1 THE COMMAND PALETTE's entry `Replay action log...` asks as the menu's entry does; No: nothing carried out, the one sentence (the entry picked; the chooser asked once; the boxes: title, words, buttons, ring, the answer; the sheet ...; the sentences)" \
  [list [lindex $r 0] [expr {$::CHOOSERS - $c0}] [nofocus [lindex $r 1]] [st] [said]] \
  [list picked 1 [box1nf tb.sch click:No] {tb.sch 1 0 0 0 0} [list [format $NOT $LOGW]]]
set r [pdoor {click:Yes} $LOGW]
check "P2 the palette's entry, Yes: the replay runs as before (the entry picked; the boxes; the sheet ...; the sentences)" \
  [list [lindex $r 0] [nofocus [lindex $r 1]] [st] [said]] \
  [list picked [box1nf tb.sch click:Yes] {tb.sch 1 1 0 1 0} [list "# replayed action log {$LOGW}"]]
set x_got {}
foreach line [list "replay_action_log_run $LOGW" "replay_action_log $LOGW" "replay_action_log_dialog"] {
  fresh ; del R2 ; kbd_at .drw ; set ::CHOSEN $LOGW
  set r [xdoor {click:No} $line]
  lappend x_got [list [lindex $line 0] [lindex $r 0] [lindex $r 1] $::ASKS [st]]
}
check "X1 THE EXECUTE TCL DIALOG (issue 2240, Open 4 (a); issue 2294): the door's command, the older command and the door's dialog given there over an unsaved edit ASK THE DOOR'S ONE QUESTION as the menu's entry does; No: nothing of the file is carried out (they ran the file with no question) (for each: the command; the catch code of the dialog's button; the boxes: title, words, buttons, ring, where the keyboard is while the box stands (the dialog's text), the answer; calls of ask_save; the sheet, modified, wires, R2, the last line ran, -)" \
  $x_got [list [list replay_action_log_run 0 [box1x tb.sch click:No] 1 {tb.sch 1 0 0 0 0}] [list replay_action_log 0 [box1x tb.sch click:No] 1 {tb.sch 1 0 0 0 0}] [list replay_action_log_dialog 0 [box1x tb.sch click:No] 1 {tb.sch 1 0 0 0 0}]]
fresh ; del R2 ; kbd_at .drw
set r [xdoor {click:Yes} "replay_action_log_run $LOGW"]
check "X2 the Execute TCL dialog, Yes: the replay runs as before (the catch code of the dialog's button; the boxes, with the keyboard's place; calls of ask_save; the sheet ...)" \
  [list [lindex $r 0] [lindex $r 1] $::ASKS [st]] [list 0 [box1x tb.sch click:Yes] 1 {tb.sch 1 1 0 1 0}]
fresh ; del R2 ; kbd_at .drw
set XSENT "# replay of {%s} stopped at its line 3, `xschem exit force`: the line was not carried out, because {%s} held unsaved work before the replay began and the line would discard it with no question; nothing is closed, the lines before it have been applied"
set nm_x [xschem get schname]
set r [xdoor {click:Yes} "replay_action_log $LOGX"]
check "X3 THE OLDER COMMAND GIVEN IN THE EXECUTE TCL DIALOG, Yes, meets `xschem exit force` over the work that was unsaved before the replay: REFUSED as at the menu's door: the sheet keeps its edit, the file's next line is not carried out, the one sentence of that refusal (the line dropped the sheet and its autosave file there) (the catch code of the dialog's button; the boxes; the sheet ...; the sentences)" \
  [list [lindex $r 0] [lindex $r 1] [st] [said]] [list 0 [box1x tb.sch click:Yes] {tb.sch 1 0 0 0 0} [list [format $XSENT $LOGX $nm_x]]]

# ---- a file given to the door by a line of a file: not asked about again -----------------
fresh ; del R2 ; kbd_at .drw
set r [mdoor {key:y click:No} $LOGO]
check "A9 A FILE GIVEN TO THE DOOR BY A LINE OF A FILE (`replay_action_log_run {file}` inside the file the menu's entry replays): asked ONCE, at the outermost replay; Yes: both files run (the door's answer; the boxes: one; the sheet, modified, wires 2, R2, the inner file's last line ran, the outer file's last line ran)" \
  [list [lindex $r 0] [lindex $r 1] [st]] [list 1 [box1 tb.sch key:y] {tb.sch 1 2 0 1 1}]
fresh ; del R2 ; kbd_at .drw
set r [mdoor {key:y click:No} $LOGO2]
check "A10 the same with the older command as the line of the file (`replay_action_log {file}`): asked once (the door's answer; the boxes: one; the sheet ...)" \
  [list [lindex $r 0] [lindex $r 1] [st]] [list 1 [box1 tb.sch key:y] {tb.sch 1 2 0 1 1}]

# ---- nothing unsaved; a file that cannot be read -----------------------------------------
fresh ; kbd_at .drw
set r [mdoor {click:No} $LOGW]
check "A11 NOTHING UNSAVED in the session: no box, the menu's entry replays as before (the door's answer; the boxes; the sheet: R2 is there; the sentences)" \
  [list [lindex $r 0] [lindex $r 1] [st] [said]] [list 1 {} {tb.sch 1 1 1 1 0} [list "# replayed action log {$LOGW}"]]
fresh ; del R2 ; kbd_at .drw
set r [mdoor {click:No} $GONE]
check "A12 a file that CANNOT BE READ, over an unsaved edit: no box, the door's own sentence, as before (the door's answer; the boxes; the sentences)" \
  [list [lindex $r 0] [lindex $r 1] [said]] [list 0 {} [list "# replay: cannot read action log {$GONE}"]]

# ---- two tabs, four tabs -----------------------------------------------------------------
set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
fresh ; del R2
xschem new_schematic create {} $S(other) ; update ; del R7 ; update
xschem new_schematic switch .drw ; update ; kbd_at .drw
set r [mdoor {key:Return} $LOGW]
check "A13 TWO TABS with unsaved work: the box names BOTH sheets, the one in front first (the door's answer; the boxes; the sentences)" \
  [list [lindex $r 0] [lindex $r 1] [said]] [list 0 [box1 {tb.sch, other.sch} key:Return] [list [format $NOT $LOGW]]]
xschem new_schematic create {} $S(third) ; update ; del R8 ; update
xschem new_schematic create {} $S(fourth) ; update ; del R9 ; update
xschem new_schematic switch .drw ; update ; kbd_at .drw
set r [mdoor {key:Escape} $LOGW]
check "A14 FOUR TABS with unsaved work: the box names three and says `and 1 more` (the door's answer; the boxes)" \
  [list [lindex $r 0] [lindex $r 1]] [list 0 [box1 {tb.sch, other.sch, third.sch and 1 more} key:Escape]]
fresh

# ---- the corner; a second window; a sheet never saved ------------------------------------
fresh ; del R2 ; kbd_at .drw
set r [mdoor {corner} $LOGW]
check "A17 THE BOX CLOSED BY ITS CORNER answers No: the door answers 0, nothing carried out, the one sentence (the door's answer; the boxes; the sheet ...; the sentences)" \
  [list [lindex $r 0] [lindex $r 1] [st] [said]] [list 0 [box1 tb.sch corner] {tb.sch 1 0 0 0 0} [list [format $NOT $LOGW]]]

set ::tabbed_interface 0 ; setup_tabbed_interface ; update
fresh
xschem new_schematic create {} $S(other) ; update ; del R7 ; update
set wins [llength [xschem windows]]
xschem new_schematic switch .drw ; update ; kbd_at .drw
set front [file tail [xschem get schname]]
set r [mdoor {key:n} $LOGW]
check "A18 A SECOND WINDOW (not a tab) holds the unsaved work and the window in front is saved: asked all the same, the box names the other window's sheet; No: nothing carried out in either window (windows of this xschem; the sheet in front when the entry is picked; the door's answer; the boxes; the file's last line ran; every window's sheet, modified, wires; the sentences)" \
  [list $wins $front [lindex $r 0] [lindex $r 1] [info exists ::T_AFTER] [win_states] [said]] \
  [list 2 tb.sch 0 [box1 other.sch key:n] 0 {{other.sch 1 0} {tb.sch 0 0}} [list [format $NOT $LOGW]]]
fresh
set ::tabbed_interface $tab0 ; setup_tabbed_interface ; update

fresh
xschem set_modify 0 ; xschem clear force ; xschem wire 0 0 100 0 ; xschem unselect_all ; update
set un [file tail [xschem get schname]]
kbd_at .drw
set r [mdoor {key:Escape} $LOGW]
check "A19 A SHEET NEVER SAVED that holds a wire: asked, the box names it; No: nothing carried out (the sheet's name is untitled*.sch; the door's answer; the boxes; modified; wires; the file's last line ran; the sentences)" \
  [list [string match {untitled*.sch} $un] [lindex $r 0] [lindex $r 1] [xschem get modified] [xschem get wires] [info exists ::T_AFTER] [said]] \
  [list 1 0 [box1 $un key:Escape] 1 1 0 [list [format $NOT $LOGW]]]

# ---- the keyboard in the Command window's line: the box leaves it there ------------------
fresh ; del R2
catch {wm deiconify .ciw} ; catch {raise .ciw} ; update
set was [kbd_at .ciw.c.e]
set r [typed {click:No} "replay_action_log_run $LOGW"]
check "C1 WITH THE KEYBOARD IN THE COMMAND WINDOW'S LINE (where a typed line leaves it) the box does not take it, as no box of ask_save takes it from a line of text: it is answered by a click; No: nothing carried out, and the keyboard is still in the line (the widget with the keyboard before; the boxes: the keyboard is in the line while the box is up; the widget with the keyboard after; the sheet ...; the sentences)" \
  [list $was [lindex $r 1] [kbd_now $was] [st] [said]] \
  [list .ciw.c.e [list [list {Replay action log} [words tb.sch] {Yes No} No .ciw.c.e click:No]] .ciw.c.e {tb.sch 1 0 0 0 0} [list [format $NOT $LOGW]]]

# (the reading itself: a keyboard handed over late is waited for; a keyboard that does not
#  come is read where it is, and only after the bound)
#  (the late hand-over asks again until the keyboard is there, and no longer once the row has
#   read it: ::T_LATE)
proc t_kbd_late {w n} { if {!$::T_LATE} return ; catch {focus -force $w} ; if {[focus -displayof .] ne $w && $n > 0} { after 200 [list t_kbd_late $w [expr {$n - 1}]] } }
kbd_at .drw
set ::T_LATE 1 ; after 600 {t_kbd_late .ciw.c.e 12}
set c2a [kbd_now .ciw.c.e]
set ::T_LATE 0
#  (asked for at a widget that never gets the keyboard, so that the row does not hang on
#   where the window manager leaves it)
set ::T_KBD_MS 1200 ; set t0 [clock milliseconds] ; set c2b [kbd_now .t_never] ; set c2t [expr {[clock milliseconds] - $t0 >= 1200}] ; set ::T_KBD_MS 4000
check "C2 THE ROWS' OWN READING OF THE KEYBOARD: handed to the Command window's line a while after it was asked for, it is read there; asked for at a widget that never gets it, the answer is the widget that has it, and only after the wait's bound (read after the late hand-over; the answer is the widget with the keyboard; the bound was waited)" \
  [list $c2a [expr {$c2b eq [focus -displayof .] && $c2b ne {.t_never}}] $c2t] [list .ciw.c.e 1 1]

# ---- one line at a time: a second Return while a typed line is under way ------------------
foreach {row err what first_says} {
  W1 0 {COMES BACK}        first-came-back
  W2 1 {ENDS IN AN ERROR}  {the first line's own error}
} {
  fresh ; kbd_at .drw
  unset -nocomplain ::T_W_RAN ::T_W2ND
  set line1 "t_w_second {set ::T_W_RAN 1} $err"
  set r [typed {} $line1]
  set got [list [lindex $r 1] [expr {[info exists ::T_W2ND] ? $::T_W2ND : {-}}] [pane] [w_colour] [w_puts] [lindex $::ciw_history end] [.ciw.c.e get 1.0 end-1c]]
  ## the next Return, on the text that was left in the line
  said_mark
  set rc [catch {uplevel #0 ciw_exec} e] ; catch {update}
  lappend got $rc [pane] [expr {[info exists ::T_W_RAN] ? $::T_W_RAN : {-}}] [.ciw.c.e get 1.0 end-1c] [lindex $::ciw_history end] [w_puts]
  .ciw.c.e delete 1.0 end
  check "$row ONE LINE AT A TIME: a typed line that is under way and $what, and A SECOND RETURN in the Command window's line meanwhile: the second Return raises no error, carries out NOTHING, its text STAYS IN THE LINE and is not in the history, and the Command window says the one sentence once, in the colour of an error, between the first line and what it answered; afterwards `puts` is the real command; THE NEXT RETURN on the text left in the line is carried out as ever (the boxes: none; the second Return: catch code, answer, the text in the line, evaluated, the history's last line; the Command window's lines; the sentence's colour; `puts`: the command kept aside, 1 when it is the Command window's stand-in; the history's last line; the text in the line; the next Return: catch code, the Command window's lines, the value it set, the text in the line, the history's last line, `puts`)" \
    $got \
    [list {} [list 0 {} {set ::T_W_RAN 1} 0 $line1] [list "> $line1" $UNDERWAY $first_says] error {{} 0} $line1 {set ::T_W_RAN 1} \
          0 [list {> set ::T_W_RAN 1} 1] 1 {} {set ::T_W_RAN 1} {{} 0}]
}
check "W3 THE ROAD OF THE REHEARSAL: unsaved work, the keyboard in the Command window's line, the door's command typed there; WHILE THE BOX STANDS `y` AND RETURN ARE TYPED (they land in the line), then a click on No: NO BACKGROUND ERROR (Tk makes its `Application Error` box of one), the `y` is still in the line and not in the history, the sentence of a second Return is said once, the door says its one sentence and NOT that the typed line held more than the replay, nothing is carried out (the widget with the keyboard before; the one box at each of its two answers; the text in the line right after the second Return; the background errors; the sheet ...; the door's sentences; the sentence of a second Return: how often, its colour; the text in the line; the history's last line; `puts`)" \
  [w_road] [w_road_exp]

# (the reading itself: the line that says which window became active, written after a row's
#  mark, is in the Command window and is no line of the row)
said_mark
set law [expr {[info exists ::last_active_window] ? [list $::last_active_window] : {}}]
notify_window_active 99 t_late
if {[llength $law]} { set ::last_active_window [lindex $law 0] } else { unset -nocomplain ::last_active_window }
check "W5 THE ROWS' OWN READING OF THE COMMAND WINDOW: the line that says which window became active (the window manager hands the keyboard over when it will), written after a row's mark, is in the Command window and is not among the row's lines (the line is in the window; the row's lines)" \
  [list [expr {[string first {window 99 activated: t_late} [.ciw.l.t get $::T_CIW0 end-1c]] >= 0}] [pane]] [list 1 {}]

# ---- a form up: the question cannot be asked ----------------------------------------------
fresh ; del R2 ; kbd_at .drw
xschem select instance [idx R1] ; update
set ::T_FORM {Edit Properties}
unset -nocomplain ::T_E1 ::T_E1done
set e_a [after 1500 { set ::T_E1 [list [winfo exists .dialog] [expr {[winfo exists .dialog] ? [wm title .dialog] : {-}}] [mdoor {click:No} $::LOGW] [st] [said]] ; set ::T_E1done 1 }]
set e_b [after 9000 { if {![info exists ::T_E1done]} { set ::T_E1done 0 } ; catch {slickprop::cancel} ; catch {destroy .dialog} }]
## the key `q` on the selected device, as the engine's key handler takes it (the form floats)
catch {xschem callback .drw 2 300 300 113 0 0 0} ; update
if {![info exists ::T_E1done]} { vwait ::T_E1done }
after cancel $e_a ; after cancel $e_b
catch {slickprop::cancel} ; catch {destroy .dialog} ; update
set ::T_FORM {}
check "E1 THE EDIT PROPERTIES FORM UP (the key `q` on a device) and unsaved work: the box cannot come up beside the form; the menu's entry does NOT start the replay, and the sentence says why and names the form (the form is up; its title; the door's answer and the boxes: none; the sheet ...; the sentences)" \
  [expr {[info exists ::T_E1] ? $::T_E1 : {the door was not pressed}}] \
  [list 1 {Edit Properties} [list 0 {}] {tb.sch 1 0 0 0 0} [list [format $FORMUP $LOGW {Edit Properties}]]]

# ---- a second press while the first one's question stands ---------------------------------
fresh ; del R2 ; kbd_at .drw
unset -nocomplain ::T_AGAIN
set r [mdoor {again} $LOGW]
check "E2 A SECOND PRESS of the menu's entry WHILE ITS OWN QUESTION STANDS: no second box; the second press is not started and its sentence says to answer the question that is up, not to close a form; then No at the box: nothing carried out (the first press's answer; the boxes: one; the second press: its catch code and the door's answer; the sheet ...; the sentences: the second press's, then the first one's)" \
  [list [lindex $r 0] [lindex $r 1] [expr {[info exists ::T_AGAIN] ? $::T_AGAIN : {-}}] [st] [said]] \
  [list 0 [box1 tb.sch again] {0 0} {tb.sch 1 0 0 0 0} [list [format $AGAIN $LOGW] [format $NOT $LOGW]]]

# ---- the keyboard after the box ----------------------------------------------------------
catch {xschem library_manager} ; update
set t0 [clock milliseconds]
while {![winfo exists .libmgr] || ![winfo ismapped .libmgr]} { update ; after 50 ; if {[clock milliseconds] - $t0 > 10000} break }
set LB .libmgr.pw.lib.lb
fresh ; del R2
set was [kbd_at $LB]
set r [mdoor {key:Escape} $LOGW]
check "A15 THE KEYBOARD AFTER THE BOX IS WHERE IT WAS: asked with the keyboard in the Library Manager's list (as after every start in the user's form), the box has the keyboard, Escape answers No, and then the keyboard is in the Library Manager's list again (the widget with the keyboard before; the boxes; the widget with the keyboard after)" \
  [list $was [lindex $r 1] [kbd_now $was]] [list $LB [box1 tb.sch key:Escape] $LB]

# ---- after Yes the refusal of a replayed `xschem exit force` stands -----------------------
fresh ; del R2 ; kbd_at .drw
set nm [xschem get schname]
set r [mdoor {key:y} $LOGX]
set XSENT "# replay of {%s} stopped at its line 3, `xschem exit force`: the line was not carried out, because {%s} held unsaved work before the replay began and the line would discard it with no question; nothing is closed, the lines before it have been applied"
check "A16 AFTER YES a replayed `xschem exit force` over the work that was unsaved before the replay is STILL REFUSED: the sheet keeps its edit, the one sentence of that refusal (the door's answer; the boxes; the sheet ...; the sentences)" \
  [list [lindex $r 0] [lindex $r 1] [st] [said]] [list 0 [box1 tb.sch key:y] {tb.sch 1 0 0 0 0} [list [format $XSENT $LOGX $nm]]]

# ---- a real key --------------------------------------------------------------------------
if {!$REAL} {
  puts "skip: K1 a real Return at the box needs python3 and the X server's XTEST ($rkp)"
} else {
  bindtags $LB [linsert [bindtags $LB] 0 T_Land]
  fresh ; del R2
  set was [kbd_at $LB]
  set ::LANDED {}
  set r [mdoor {real:Return} $LOGW]
  set ::t_w 0 ; after 400 {set ::t_w 1} ; vwait ::t_w
  catch {exec python3 $RK $::env(DISPLAY) run k:Shift_L}
  set ::t_w 0 ; after 600 {set ::t_w 1} ; vwait ::t_w
  check "K1 A REAL Return (made by the X server) at the box, the keyboard in the Library Manager's list before: it LANDS IN THE BOX and answers No (nothing carried out), and the next real key lands in the Library Manager's list (the widget with the keyboard before; the door's answer; the boxes; where the two real keys landed; the sheet ...)" \
    [list $was [lindex $r 0] [lindex $r 1] $::LANDED [st]] \
    [list $LB 0 [box1 tb.sch real:Return] [list {.dialog Return} [list $LB Shift_L]] {tb.sch 1 0 0 0 0}]
}
catch {destroy .libmgr}

# ---- the session's log after No -----------------------------------------------------------
set LOGFN {} ; catch {set LOGFN [xschem get actionlog_filename]}
if {$LOGFN eq {} || ![file exists $LOGFN]} {
  puts "skip: L1 L2 L3 W4 H1 H2 H3 H4 H5 P3 what the session's log holds after No needs the session log (run with --logdir)"
} else {
  # the lines the log gained: live lines, and the comments of a line that did not run
  proc gained {l0} {
    set lines {}
    foreach l [split [string range [rbin $::LOGFN] $l0 end] \n] {
      if {$l ne {} && ([string index $l 0] ne {#} || [regexp {^(# failed:|# declined:|#= )} $l])} { lappend lines $l }
    }
    return $lines
  }
  fresh ; del R2 ; kbd_at .drw
  set l0 [string length [rbin $LOGFN]]
  set r [typed {click:No} "replay_action_log_run $LOGW"]
  check "L1 THE SESSION'S LOG AFTER No, the door's command typed in the Command window: the typed line is the COMMENT of a door given up, never a live line; its answer 0 follows as a comment (the boxes; the lines the log gained)" \
    [list [lindex $r 1] [gained $l0]] [list [box1 tb.sch click:No] [list "# declined: replay_action_log_run $LOGW" "#= 0"]]
  set l0 [string length [rbin $LOGFN]]
  set r [typed {click:No} "replay_action_log $LOGW"]
  check "L2 the same for the older command typed: the comment, and the command came back empty (the boxes; the lines the log gained)" \
    [list [lindex $r 1] [gained $l0]] [list [box1 tb.sch click:No] [list "# declined: replay_action_log $LOGW"]]
  set l0 [string length [rbin $LOGFN]]
  set r [mdoor {click:No} $LOGW]
  check "L3 Tools > `Replay action log...`, the chooser answered with the file, No: the log holds the comment of the menu's entry, never its live line (the door's answer; the boxes; the sheet ...; the sentences; the lines the log gained)" \
    [list [lindex $r 0] [lindex $r 1] [st] [said] [gained $l0]] \
    [list 0 [box1 tb.sch click:No] {tb.sch 1 0 0 0 0} [list [format $NOT $LOGW]] [list "# declined: replay_action_log_dialog"]]

  # ---- the road of the rehearsal, the session's log ---------------------------------------
  set r [w_road]
  check "W4 THE ROAD OF THE REHEARSAL (row W3: `y` and Return typed in the Command window's line while the box stands, then No), THE SESSION'S LOG: the typed door is the comment of a door given up ONCE, with its answer 0; the `y` is no line of the log (all of row W3; the lines the log gained)" \
    [list $r [gained $::T_W_L0]] [list [w_road_exp] [list "# declined: replay_action_log_run $LOGW" "#= 0"]]

  # ---- a typed line that holds more than the door ----------------------------------------
  # The part of the log a line gained, given to the door in a FRESH xschem: a second process
  # under its own timeout, over a clean copy of the bench, by a script's call (no question).
  # {its own word: the catch code, the door's answer, its wires; the wire lines of the sheet
  # it saved}
  set CHILD [file join $scratch child_replays.tcl]
  wfile $CHILD {
set ::autosave_backup 0 ; set no_recent_files 1
set ::XSCHEM_LIBRARY_DEFS $::env(T2240_DEFS) ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
xschem load $::env(T2240_SHEET)
set rc [catch {replay_action_log_run $::env(T2240_SLICE)} r]
catch {xschem save}
set f [open $::env(T2240_OUT) w] ; puts $f [list $rc $r [xschem get wires]] ; close $f
exit 0
}
  proc child_replays {row slice} {
    set sheet [file join $::scratch child_$row.sch] ; set out [file join $::scratch child_$row.out]
    wfile $sheet $::TXT(tb)
    set ::env(T2240_DEFS) [file join $::scratch library.defs] ; set ::env(T2240_SHEET) $sheet
    set ::env(T2240_SLICE) $slice ; set ::env(T2240_OUT) $out
    set crc [catch {exec timeout 60 [info nameofexecutable] --nogui --pipe -q --nolog --script $::CHILD 2>@1} cout]
    if {![file exists $out]} { return [list NO-ANSWER $crc [string range $cout end-200 end]] }
    set wires {}
    foreach l [split [rbin $sheet] \n] { if {[string match {N *} $l]} { lappend wires [lrange $l 0 4] } }
    return [list [string trim [rbin $out]] $wires]
  }
  # the lines of a part of the log that a replay carries out, and the comments of a line given up
  proc cmds {tail} {
    set o {}
    foreach l [split $tail \n] { if {$l ne {} && ([string index $l 0] ne {#} || [regexp {^# (failed|declined):} $l])} { lappend o $l } }
    return $o
  }
  foreach {row line asks stx what} [list \
    H1 "xschem wire 0 80 100 80 ; replay_action_log_run $LOGW"  1 {tb.sch 1 1 0 0 0} {a wire, then the door} \
    H2 "replay_action_log_run $LOGW ; xschem wire 0 90 100 90"  1 {tb.sch 1 1 0 0 0} {the door, then a wire} \
    H3 "source $MACRO"                                          0 {tb.sch 1 1 0 1 0} {`source <a file whose line is the door's command>`} \
    H4 "set r \[replay_action_log_run $LOGW\]"                  1 {tb.sch 1 0 0 0 0} {`set r [the door's command]`} \
    H5 "t_my_door $LOGW"                                        0 {tb.sch 1 1 0 1 0} {a designer's proc that calls the door}] {
    fresh ; del R2 ; kbd_at .drw
    set l0 [string length [rbin $LOGFN]]
    set r [typed {click:No} $line]
    set got_st [st] ; set got_said [said]
    set tail [string range [rbin $LOGFN] $l0 end]
    if {$asks} {
      set slice [file join $scratch slice_$row.log] ; wfile $slice $tail
      check "$row A TYPED LINE THAT HOLDS MORE THAN THE DOOR ($what), No: asked once; the file is not started; the WHOLE typed line is in the session's log as a comment, never a live line, and one more sentence says so; that part of the log replayed in a FRESH xschem draws nothing: no wire of the refused file, and none of the line's own (the boxes; the sheet of this session: modified, wires, R2, the file's last line ran; the sentences; the log's lines; the fresh xschem: catch code, the door's answer, wires, then the wire lines of the sheet it saved)" \
        [list [lindex $r 1] $got_st $got_said [cmds $tail] [child_replays $row $slice]] \
        [list [box1 tb.sch click:No] $stx [list [format $NOT $LOGW] $MORE] [list "# declined: $line"] [list {0 1 0} {}]]
    } else {
      check "$row a typed line whose command is NOT the door ($what): not asked, the file runs as written and the line is a live line of the log, as before the issue (the boxes; the sheet ...; the sentences; the log's lines)" \
        [list [lindex $r 1] $got_st $got_said [cmds $tail]] \
        [list {} $stx [list "# replayed action log {$LOGW}"] [list $line]]
    }
  }

  # ---- the palette's entry: the log after No ----------------------------------------------
  fresh ; del R2 ; kbd_at .drw
  set l0 [string length [rbin $LOGFN]]
  set r [pdoor {click:No} $LOGW]
  set tail [string range [rbin $LOGFN] $l0 end]
  set slice [file join $scratch slice_P3.log] ; wfile $slice $tail
  check "P3 THE PALETTE's entry, No, the session's log: the comment the menu's entry leaves and no live line; that part of the log replayed in a FRESH xschem carries out nothing of the refused file (the boxes; the log's lines; the fresh xschem: catch code, the door's answer, wires, then the wire lines of the sheet it saved)" \
    [list [nofocus [lindex $r 1]] [cmds $tail] [child_replays P3 $slice]] \
    [list [box1nf tb.sch click:No] [list "# declined: replay_action_log_dialog"] [list {0 1 0} {}]]
}

}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }
catch { set ::T_FORM {} ; set ::tabbed_interface $tab0 }
catch { fresh }
catch { xschem set_modify 0 }
t_finish
