# test_held_click_in_scope_close_tab_beside_viewer_2328.tcl -- issue 2328: two small things of
# the session log.
#
# 1. A CLICK'S LINE IS HELD until the next line of the log (it may be taken into the line of a
#    way down). Two places write the held line themselves: the end of xschem, and a way down
#    that finds its window busy. Inside a scope that keeps lines out of the log (`xschem
#    log_action -suppress push` ... `pop`: a replay, a command made of several) that write was
#    dropped with the scope's other lines, though the click was made before the scope: a script
#    that ran a replay whose file ends xschem, or a way down inside such a scope in a busy
#    window, left a log without the click, and the log given again ended otherwise (a Delete
#    after it took nothing). Now the held line is written whatever the scope's depth
#    (log_action_flush_pending(), src/util.c); nothing else of the scope is.
# 2. THE TAB MENU'S `Close tab` WITH A WAVEFORMS WINDOW'S PLACE IN FRONT went back to that
#    place after the close and wrote its line (`xschem new_schematic switch <the viewer's
#    place> ...`): the next line of a script acted in the viewer, and the log given again
#    stopped there. Now the main window's own place is in front after the close and no line
#    names the viewer's place (tab_ctx_cmd, src/xschem.tcl). A real tab in front before the
#    close is in front again with its line, as before.
#
# Every row is a SECOND XSCHEM (a fresh one) with a session log of its own.
#   Q1-Q3  a click, then xschem ends inside a scope (a replay's file that ends with a quit line,
#          with Tcl's exit; a bare scope and exit): the click's line is in the log
#   Q4     Q1's log given again: the block is selected, and Delete takes it
#   B1 B2  a click, a way down inside the door's own scope in a busy window, Delete: the log;
#          given again
#   B3 B4  the same with the scope written out
#   G1     a guard: a click made INSIDE a scope is not held and not written
#   G2     a guard: after that write the scope keeps lines out as before, and its depth is as it was
#   W1 W2  the wrapper of a press whose way down was refused inside a scope writes no line of
#          that way down: the log is the click alone; given again it ends on the bench
#   LG1 LG2 a click, a thing taken in hand (the selection let go), then the end inside a scope:
#          the click's line AND the line of the start that let the selection go; given again
#   S1 S2  (display) the same click and busy way down in a SEPARATE schematic window: the click's
#          line stands after that window's line (issue 2313) and before the Delete's; given again
#   T1-T3  (display) a Waveforms window beside the one tab, its place in front, `Close tab`, a
#          wire: the place in front, the log; given again without and with a viewer beside
#   T4     (display) a log of before, with the viewer's line, reads as it did
#   T5     (display) a guard: a second tab, a real tab in front: the way back and its line stay
#   T6 T7  (display) a second tab, the viewer's place in front: the log; given again
#   T8     (display) the one tab, edited, the close answered Cancel
#   T9     (display) a second tab that is not shown, edited, answered Cancel: the main window's
#          place is the tab it shows
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch held_click_close_tab_2328]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE: tb.sch (a resistor R1), t2.sch (R2), a bench tbb.sch with a block x1 (cell blk)
# at 500,0 and two resistors. The scratch folder is new and empty at every run.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $scratch fx] ; file mkdir $FX
wfile [file join $FX tb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}"
wfile [file join $FX t2.sch] "$head\nC {devices/res} 200 0 0 0 {name=R2 value=2k}"
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append SYM "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append SYM "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append SYM "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append SYM "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $FX blk.sym] $SYM
wfile [file join $FX blk.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $FX tbb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\nC {devices/res} 500 200 0 0 {name=xr value=1k}"
set f [open [file join $FX library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $FX"
close $f
# two files that end xschem, for a replay
wfile [file join $FX quit_force.log] "xschem exit closewindow force"
wfile [file join $FX quit_exit.log] "exit"

# A SECOND XSCHEM on <sheet> (a fresh one), on this suite's display where there is one, with a
# session log of its own in <folder>/logdir (<log> 1). Its undo folders are made under its own
# folder. Returns {status, report lines}. Every second xschem runs under `timeout`.
set ::children {}
proc child {tag log sheet body {from {}}} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @FROM@ $from @SHEET@ $sheet] {
set d {@DIR@}
set fx {@FX@}
set from {@FROM@}
set tb [file join $fx tb.sch]
set t2 [file join $fx t2.sch]
set tbb [file join $fx tbb.sch]
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
set ::DISP [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
# the boxes, each counted and answered by a stand-in: `Already open` (::answer), every other
# message box (::manswer: the close's question), `save file?` (::sanswer: yes, no, {} for Cancel)
set ::boxes 0 ; set ::answer cancel
catch {rename ::already_open_question {}}
proc ::already_open_question {args} { incr ::boxes ; return $::answer }
set ::mboxes 0 ; set ::manswer ok
catch {rename ::tk_messageBox ::tk_messageBox_child}
proc ::tk_messageBox {args} { incr ::mboxes ; return $::manswer }
set ::sboxes 0 ; set ::sanswer yes
catch {rename ::ask_save ::ask_save_child}
proc ::ask_save {args} { incr ::sboxes ; return $::sanswer }
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
# a click on the sheet's place x,y: a press and a release of button 1 handed to the engine's
# event entry where there is a display, the command a script has for it where there is none
proc click_at {x y} {
  if {$::DISP} {
    set w [xschem get current_win_path]
    set sx [expr {int(($x + [xschem get xorigin]) / [xschem get zoom])}]
    set sy [expr {int(($y + [xschem get yorigin]) / [xschem get zoom])}]
    xschem callback $w 4 $sx $sy 0 1 0 0 ; xschem callback $w 5 $sx $sy 0 1 0 256
    update
  } else {
    xschem select_at $x $y
  }
}
# the Delete key (with a display), the command it runs (without)
proc delete_key {} {
  if {$::DISP} { xschem callback [xschem get current_win_path] 2 50 50 65535 0 0 0 ; update } else { xschem delete }
}
# is the click's line still held (not in the log's file yet)
proc held {} {
  set f [open [xschem get actionlog_filename] r] ; set t [read $f] ; close $f
  return [expr {![regexp -line {^xschem select_at } $t]}]
}
proc selx {} { return [join [xschem selected_set] { }] }
proc devs {} { set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [xschem getprop instance $i name] } ; return [lsort $o] }
# where the session stands: the count of windows and tabs, the level, the place in front with
# its sheet, every place's sheet with its wires and its unsaved mark, the boxes asked
proc ends {} {
  set front [xschem get current_win_path] ; set o {}
  foreach {w n} [xschem tab_list] { xschem new_schematic switch $w ; lappend o "[file tail $n]:[xschem get wires]:[xschem get modified]" }
  xschem new_schematic switch $front
  return "places [llength [xschem windows]] level [xschem get currsch] front $front [file tail [xschem get schname]] sheets {$o} boxes $::boxes/$::mboxes/$::sboxes"
}
proc leave {} {
  foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
  if {!$::DISP} {
    foreach {w n} [xschem tab_list] { if {$w ne {.drw}} { catch { xschem new_schematic switch $w ; xschem new_schematic destroy $w } } }
  }
  catch { xschem new_schematic switch .drw }
  exit 0
}
xschem load [file join $fx @SHEET@]
if {$::DISP} { update }
xschem zoom_full
if {$::DISP} { update }
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec timeout 60 [info nameofexecutable]]
  if {!$::GUI} { lappend cmd --nogui }
  lappend cmd --pipe -q
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0] }
# a child's log: its live lines, and the comments of a line that did not run (the fixture's
# folder cut from them); a click's line with its place left out; an untitled sheet by its tail
proc loglines {tag} {
  set o {}
  set lf [logfile $tag]
  if {$lf eq {}} { return {no log} }
  foreach l [split [rbin $lf] \n] {
    set l [string map [list $::FX/ {} [file join $::scratch $tag]/ {}] $l]
    if {$l eq {} || [regexp {^# (xschem action log|launch:|cwd:)} $l]} continue
    if {[string match {xschem select_at *} $l]} { set l {xschem select_at <place>} }
    regsub -all {\S*/(untitled[^ /]*\.sch)} $l {\1} l
    if {[string index $l 0] ne {#} || [regexp {^(# failed:|# declined:|# not saved)} $l]} { lappend o $l }
  }
  return $o
}
proc session_end {r} { return [string map {{session } {}} [lindex [lindex $r 1] end]] }
set CLICK "click_at 500 0\nrep \"clicked: selected {\[selx\]} held \[held\] depth \[xschem get actionlog_suppress\]\"\n"
set CLICKED {clicked: selected {x1} held 1 depth 0}
set BUSY_END "rep \"after the door: level \[xschem get currsch\] selected {\[selx\]} depth \[xschem get actionlog_suppress\]\"\ndelete_key\nrep \"session devices {\[devs\]}\"\nleave"
# a log given again through the door in a fresh xschem, then one key further on: Delete
set AGAIN_DEL "set r \[replay_action_log_run \$from\]\nrep \"door \$r level \[xschem get currsch\] selected {\[selx\]}\"\ndelete_key\nrep \"devices {\[devs\]}\"\nleave"

if {[catch {
  # ── a click, then xschem ends inside a scope that keeps lines out ──
  foreach {n what door} [list \
      Q1 "a script runs a replay whose file ends with `xschem exit closewindow force`" "replay_action_log_run \[file join \$fx quit_force.log\]\n" \
      Q2 "a script runs a replay whose file ends with Tcl's `exit`" "replay_action_log_run \[file join \$fx quit_exit.log\]\n" \
      Q3 "a scope is entered and Tcl's `exit` is called" "xschem log_action -suppress push\nexit\n"] {
    set tag [string tolower $n]
    set r [child $tag 1 tbb.sch "$CLICK${door}rep {the door came back}\nleave"]
    check "L2328-$n THE SESSION: a click on the block, then $what: xschem ends, and the log holds THE CLICK'S LINE (it held no line: the write at the end was dropped with the scope's lines) (status; the report: what was selected, the line held; the log's lines)" \
      [list [lindex $r 0] [lindex $r 1] [loglines $tag]] [list 0 [list $CLICKED] [list {xschem select_at <place>}]]
  }
  set r2 [child q4 0 tbb.sch $AGAIN_DEL [logfile q1]]
  check "L2328-Q4 THAT LOG (Q1's) GIVEN AGAIN in a fresh xschem ends as the session ended, the block selected; and one key further on, Delete takes the block (status; the door's answer, the level, what is selected; the devices left)" \
    $r2 [list 0 [list {door 1 level 0 selected {x1}} {devices {R1 xr}}]]

  # ── a click, then a way down inside a scope in a busy window, then Delete ──
  foreach {n n2 what door} [list \
      B1 B2 "the way down the new-tab doors run (newwin_door_descend, its own scope)" "set rc \[catch {newwin_door_descend} e\]\n" \
      B3 B4 "`xschem descend` between `xschem log_action -suppress push` and `pop`" "xschem log_action -suppress push\nset rc \[catch {xschem descend} e\]\nxschem log_action -suppress pop\n"] {
    set tag [string tolower $n] ; set tag2 [string tolower $n2]
    set r [child $tag 1 tbb.sch "${CLICK}set mark \[xschem wait_mark\]\n${door}xschem wait_unmark \$mark\n$BUSY_END"]
    check "L2328-$n THE SESSION: a click on the block, the window busy with another command, $what, then Delete: the window stays on the bench, the block is deleted, and the log holds THE CLICK'S LINE before the Delete's (it held the Delete's alone) (status; the report; the log's lines)" \
      [list [lindex $r 0] [lindex $r 1] [loglines $tag]] \
      [list 0 [list $CLICKED {after the door: level 0 selected {x1} depth 0} {session devices {R1 xr}}] [list {xschem select_at <place>} {xschem delete}]]
    set r2 [child $tag2 0 tbb.sch $AGAIN_DEL [logfile $tag]]
    check "L2328-$n2 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: on the bench, the block deleted (the Delete took nothing and the block stayed); one Delete further on nothing more goes (status; the door's answer, the level, what is selected; the devices left)" \
      $r2 [list 0 [list {door 1 level 0 selected {}} {devices {R1 xr}}]]
  }

  # ── guards: what the scope keeps out stays out ──
  set r [child g1 1 tbb.sch "xschem log_action -suppress push\nclick_at 500 0\nrep \"clicked inside: selected {\[selx\]} held \[held\]\"\nset mark \[xschem wait_mark\]\nset rc \[catch {xschem descend} e\]\nxschem wait_unmark \$mark\nxschem log_action -suppress pop\n$BUSY_END"]
  check "L2328-G1 A GUARD, A CLICK MADE INSIDE THE SCOPE is the scope's own: it is not held and not written, at the busy way down or later; the Delete's line is (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines g1]] \
    [list 0 [list {clicked inside: selected {x1} held 1} {after the door: level 0 selected {x1} depth 0} {session devices {R1 xr}}] [list {xschem delete}]]
  set r [child g2 1 tbb.sch "${CLICK}set mark \[xschem wait_mark\]\nxschem log_action -suppress push\nxschem log_action -suppress push\nset rc \[catch {xschem descend} e\]\nrep \"inside: depth \[xschem get actionlog_suppress\] the click written \[expr {!\[held\]}\]\"\nxschem log_action {xschem wire 10 10 20 10}\nxschem log_action -suppress pop\nxschem log_action -suppress pop\nxschem wait_unmark \$mark\n$BUSY_END"]
  check "L2328-G2 A GUARD, A SCOPE INSIDE A SCOPE: the click's line is written at the busy way down, the depth is 2 right after it as before it, and a line given inside the scope after it is kept out as it always was (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines g2]] \
    [list 0 [list $CLICKED {inside: depth 2 the click written 1} {after the door: level 0 selected {x1} depth 0} {session devices {R1 xr}}] [list {xschem select_at <place>} {xschem delete}]]
  set r [child w1 1 tbb.sch "${CLICK}set mark \[xschem wait_mark\]\ncatch {menu_action_logged {newwin_door_descend}}\nxschem wait_unmark \$mark\nrep \"after the press: level \[xschem get currsch\] depth \[xschem get actionlog_suppress\]\"\nleave"]
  check "L2328-W1 THE WRAPPER OF A PRESS WHOSE WAY DOWN WAS REFUSED INSIDE A SCOPE WRITES NO LINE OF IT: a click on the block, the window busy, the way down the new-tab doors run given through the menu's wrapper: the log is the click's line alone, no live line of a way down that was not made (the wrapper's line stood there, and with the click before it the log given again went down) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines w1]] \
    [list 0 [list $CLICKED {after the press: level 0 depth 0}] [list {xschem select_at <place>}]]
  set r2 [child w2 0 tbb.sch $AGAIN_DEL [logfile w1]]
  check "L2328-W2 THAT LOG GIVEN AGAIN in a fresh xschem (a free window) ends as the session ended: on the bench, the block selected; one key further on, Delete takes the block (status; the door's answer, the level, what is selected; the devices left)" \
    $r2 [list 0 [list {door 1 level 0 selected {x1}} {devices {R1 xr}}]]

  # ── a click, a thing taken in hand, then the end inside a scope: both held lines are written ──
  set r [child lg1 1 tbb.sch "${CLICK}xschem place_symbol devices/res.sym\nrep \"after the start: selected {\[selx\]}\"\nreplay_action_log_run \[file join \$fx quit_force.log\]\nrep {the door came back}\nleave"]
  check "L2328-LG1 THE SESSION: a click on the block, a resistor taken in hand by a script (the selection is let go), then a replay whose file ends xschem: the log holds THE CLICK'S LINE AND THE LINE OF THE START THAT LET THE SELECTION GO (the click's line stood alone: the other was kept out with the scope's lines) (status; the report; the log's lines)" \
    [list [lindex $r 0] [lindex $r 1] [loglines lg1]] \
    [list 0 [list $CLICKED {after the start: selected {R2}}] [list {xschem select_at <place>} {xschem unselect_all 1 start}]]
  set r2 [child lg2 0 tbb.sch $AGAIN_DEL [logfile lg1]]
  check "L2328-LG2 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended, nothing selected; one key further on, Delete takes nothing and the block stays (it was selected, and Delete took it) (status; the door's answer, the level, what is selected; the devices left)" \
    $r2 [list 0 [list {door 1 level 0 selected {}} {devices {R1 x1 xr}}]]

  # ── the tab menu's `Close tab` with a Waveforms window's place in front ──
  if {!$GUI} {
    puts "skip: L2328-S1 L2328-S2 a separate schematic window, and L2328-T1 to L2328-T9 the tab menu's `Close tab` beside a Waveforms window, in a second xschem on the display (no display)"
  } else {
    # ── the same in a separate schematic window: the window's line is written when the click is held ──
    set SEP "ciw_type {xschem new_schematic create_window {}}\nupdate\nciw_type \"xschem load {\$tbb}\"\nupdate\nxschem zoom_full\nupdate\nciw_type {xschem new_schematic switch .drw}\nupdate\nciw_type {xschem wire 0 0 50 0}\nupdate\nxschem new_schematic switch .x1.drw\nupdate\n"
    set SEPEND "front \[xschem get current_win_path\] level \[xschem get currsch\] devices {\[devs\]} \[ends\]"
    set r [child s1 1 tb.sch "$SEP${CLICK}set mark \[xschem wait_mark\]\nset rc \[catch {newwin_door_descend} e\]\nxschem wait_unmark \$mark\ndelete_key\nrep \"session $SEPEND\"\nleave"]
    check "L2328-S1 THE SESSION, A SEPARATE SCHEMATIC WINDOW: a wire in the main window, then in the second window (brought in front by a switch that writes no line) a click on the block, the busy way down inside its scope, Delete: the log holds the second window's line, THE CLICK'S LINE, the Delete's (the click's line was missing between them) (status; the report's first line; the log's last four lines)" \
      [list [lindex $r 0] [lindex [lindex $r 1] 0] [lrange [loglines s1] end-3 end]] \
      [list 0 $CLICKED [list {xschem wire 0 0 50 0} {xschem new_schematic switch .x1.drw tbb.sch} {xschem select_at <place>} {xschem delete}]]
    set r2 [child s2 0 tb.sch "set r \[replay_action_log_run \$from\]\nrep \"door \$r $SEPEND\"\nleave" [logfile s1]]
    check "L2328-S2 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: the second window in front on its bench with the block deleted, the wire in the main window (status; the door's answer and its end against the session's; the block is gone from the window's sheet)" \
      [list [lindex $r2 0] [lindex [lindex $r2 1] end] [string match {*front .x1.drw level 0 devices {R1 xr} *} [session_end $r]]] [list 0 "door 1 [session_end $r]" 1]

    # the viewer's window of a saved state of the bench's cell, made in the fixture's library; then ITS place in front
    set VIEW "catch {library_new_view colib tb ngspice_state1 ngspice_state1}\nset vk \[ase::session_key colib tb ngspice_state1\]\nase::session_open \$vk \[file normalize \[xschem cellview_path colib/tb ngspice_state1\]\]\nwviewer::open \$vk\nupdate\nset vwin \[dict get \$::wviewer::windows \$vk win_path\]\nxschem new_schematic switch .drw\nupdate\n"
    set VFRONT "xschem new_schematic switch \$vwin\nupdate\nrep \"before: the place in front is the viewer's \[expr {\[xschem get current_win_path\] eq \$vwin && \[window_is_viewer \$vwin\]}\]\"\nset ::boxes 0\n"
    set AFTER "rep \"after the close: front \[xschem get current_win_path\] \[file tail \[xschem get schname\]\] the main window shows \[xschem get drw_front_win\]\"\n"
    set SESS "ciw_type {xschem wire 100 100 200 100}\nupdate\nrep \"session \[ends\]\"\nleave"
    set AGAIN "set r \[replay_action_log_run \$from\]\nrep \"door \$r \[ends\]\"\nleave"
    # a replay's end against its session's where the replay holds no viewer's window (the place
    # the tab bar lists last, an empty sheet; its own empty sheet is the first of that name)
    proc vend {s} { regsub { untitled\.sch:0:0\}} $s "\}" s ; return [string map {{places 2} {places 1} untitled-1.sch untitled.sch} $s] }

    set r [child t1 1 tb.sch "$VIEW${VFRONT}tab_ctx_cmd .tabs.x0 close\nupdate\n$AFTER$SESS"]
    check "L2328-T1 THE SESSION: a Waveforms window beside the one tab, ITS place in front, the tab menu's `Close tab`, a wire typed: THE MAIN WINDOW'S PLACE IS IN FRONT after the close, the wire is on its sheet, and the log holds the close's line and the wire's, NO LINE THAT NAMES THE VIEWER'S PLACE (the viewer's place stayed in front, its line was written, and the wire was refused there) (status; the report; the log's lines)" \
      [list [lindex $r 0] [lindex $r 1] [loglines t1]] \
      [list 0 [list {before: the place in front is the viewer's 1} {after the close: front .drw untitled-1.sch the main window shows .drw} {session places 2 level 0 front .drw untitled-1.sch sheets {untitled-1.sch:1:1 untitled.sch:0:0} boxes 0/0/0}] [list {xschem exit} {xschem wire 100 100 200 100}]]
    set r2 [child t2 0 tb.sch $AGAIN [logfile t1]]
    check "L2328-T2 THAT LOG GIVEN AGAIN in a fresh xschem (no viewer there) is not stopped and ends as the session ended: the sheet cleared, the wire on it (status; the door's answer and its end against the session's, the viewer's place apart)" \
      [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [vend [session_end $r]]"]
    set r2 [child t3 0 tb.sch "${VIEW}$AGAIN" [logfile t1]]
    check "L2328-T3 THAT LOG GIVEN AGAIN in a fresh xschem WITH a Waveforms window beside the tab ends as the session ended, place for place (status; the door's answer and its end against the session's)" \
      [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [session_end $r]"]
    set r [child t4 0 tb.sch "${VIEW}xschem new_schematic switch \$vwin\nset vsheet \[xschem get schname\]\nxschem new_schematic switch .drw\nupdate\nwfile \[file join \$d before.log\] \"xschem exit\\nxschem new_schematic switch \$vwin \$vsheet\\nxschem wire 100 100 200 100\"\nset r \[replay_action_log_run \[file join \$d before.log\]\]\nset isv \[expr {\[xschem get current_win_path\] eq \$vwin}\]\nxschem new_schematic switch .drw\nrep \"door \$r front is the viewer's \$isv wires on the main sheet \[xschem get wires\]\"\nleave"]
    check "L2328-T4 A LOG WRITTEN BEFORE, with the line that names the viewer's place, READS AS IT DID: the replay goes to that place, the wire is refused there and the replay stops (status; the report)" \
      $r [list 0 [list {door 0 front is the viewer's 1 wires on the main sheet 0}]]
    set TWO "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem new_schematic switch .drw}\n"
    set HEAD [list "xschem new_schematic create {} t2.sch" {xschem new_schematic switch .drw}]
    set r [child t5 1 tb.sch "$TWO${VIEW}set ::boxes 0\ntab_ctx_cmd .tabs.x1 close\nupdate\n$AFTER$SESS"]
    # Since issue 2358 a tab's line ends with the word `sheet` in an xschem where a Waveforms
    # window took a place (rows T5 and T6 have one beside the tabs): the lines these two rows
    # read carry it; what they pin, which lines are written and in what order, is as it was.
    check "L2328-T5 A GUARD, A SECOND TAB AND A REAL TAB IN FRONT (the bench's), a Waveforms window beside them, `Close tab` on the other tab: the bench's tab is in front again and ITS LINE IS WRITTEN after the close's, as before (status; the report's first line; where the session ends; the log's lines)" \
      [list [lindex $r 0] [lindex [lindex $r 1] 0] [session_end $r] [loglines t5]] \
      [list 0 {after the close: front .drw tb.sch the main window shows .drw} {places 2 level 0 front .drw tb.sch sheets {tb.sch:1:1 untitled.sch:0:0} boxes 0/0/0} [concat $HEAD [list {xschem new_schematic switch .x1.drw t2.sch sheet} {xschem new_schematic destroy .x1.drw} {xschem new_schematic switch .drw tb.sch sheet} {xschem wire 100 100 200 100}]]]
    set r [child t6 1 tb.sch "$TWO$VIEW${VFRONT}tab_ctx_cmd .tabs.x1 close\nupdate\n$AFTER$SESS"]
    check "L2328-T6 THE SESSION, A SECOND TAB, the viewer's place in front, `Close tab` on the tab that is not shown: the tab is closed, the main window's place (the bench's tab) is in front, the wire is on the bench, and the log holds the closed tab's line, the close's, the wire's and no line of the viewer's place (status; the report's lines after the close; the log's lines)" \
      [list [lindex $r 0] [lrange [lindex $r 1] 1 end] [loglines t6]] \
      [list 0 [list {after the close: front .drw tb.sch the main window shows .drw} {session places 2 level 0 front .drw tb.sch sheets {tb.sch:1:1 untitled.sch:0:0} boxes 0/0/0}] [concat $HEAD [list {xschem new_schematic switch .x1.drw t2.sch sheet} {xschem new_schematic destroy .x1.drw} {xschem wire 100 100 200 100}]]]
    set r2 [child t7 0 tb.sch $AGAIN [logfile t6]]
    check "L2328-T7 THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: one tab, the wire on the bench (status; the door's answer and its end against the session's, the viewer's place apart)" \
      [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 [vend [session_end $r]]"]
    set r [child t8 1 tb.sch "ciw_type {xschem wire 0 0 50 0}\n$VIEW${VFRONT}set ::manswer cancel\ntab_ctx_cmd .tabs.x0 close\nupdate\n$AFTER$SESS"]
    check "L2328-T8 THE SESSION, the one tab EDITED, the viewer's place in front, `Close tab` answered CANCEL: the sheet stays with its edit, the main window's place is in front, the later wire is on it, and the log holds the comment of a close given up and no line of the viewer's place (status; the report's lines after the close; the log's lines)" \
      [list [lindex $r 0] [lrange [lindex $r 1] 1 end] [loglines t8]] \
      [list 0 [list {after the close: front .drw tb.sch the main window shows .drw} {session places 2 level 0 front .drw tb.sch sheets {tb.sch:2:1 untitled.sch:0:0} boxes 0/1/0}] [list {xschem wire 0 0 50 0} {# declined: xschem exit} {xschem wire 100 100 200 100}]]
    set EDITED "ciw_type \"xschem new_schematic create {} \$t2\"\nciw_type {xschem wire 0 0 50 0}\nciw_type {xschem new_schematic switch .drw}\n"
    set r [child t9 1 tb.sch "$EDITED$VIEW${VFRONT}set ::manswer cancel\ntab_ctx_cmd .tabs.x1 close\nupdate\n$AFTER$SESS"]
    check "L2328-T9 THE SESSION, A SECOND TAB THAT IS NOT SHOWN, EDITED, the viewer's place in front, `Close tab` on it answered CANCEL: the tab stays with its edit; the place in front is THE TAB THE MAIN WINDOW SHOWS (the bench's), never the tab that was only looked at, and the later wire is on the bench (status; the report's lines after the close; the log's last two lines)" \
      [list [lindex $r 0] [lrange [lindex $r 1] 1 end] [lrange [loglines t9] end-1 end]] \
      [list 0 [list {after the close: front .drw tb.sch the main window shows .drw} {session places 3 level 0 front .drw tb.sch sheets {tb.sch:1:1 t2.sch:1:1 untitled.sch:0:0} boxes 0/1/0}] [list {xschem new_schematic switch .drw} {xschem wire 100 100 200 100}]]
  }
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
check "L2328-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
  [list $left [expr {[llength $::children] > 0}]] [list {} 1]

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
