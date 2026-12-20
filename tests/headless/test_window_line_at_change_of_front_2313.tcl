# test_window_line_at_change_of_front_2313.tcl -- issue 2313: with separate windows, work in
# another window than the one the session log has in front is preceded by that window's own
# line, the line a click on a tab writes.
#
# With a separate schematic window open (the tabs off; with the tabs on a window made as
# Ctrl-n makes it, or a tab detached to a window) the window in front follows the pointer onto
# a canvas, the keyboard focus (with `mouse_follows_focus` off), a key typed in another
# window, a menu posted in another window, a script's switch and the product's own switches;
# none of them writes a line, so the lines after it were carried out, when the log was given
# again, in the window the replay had in front, and a save there wrote that window's file.
# The log's writers now put `xschem new_schematic switch <window> <file>` right before the
# next line of work, where the schematic window in front is not the one the log has in front
# (log_front_due(), src/util.c). A window that only came in front gets no line. A line
# belongs to the window its command began in: the line of a door that made a window, and the
# own line of a replay run inside the session, are written after another window came in
# front, and the window they began in is the one that gets its line.
#
# Every row is a SECOND XSCHEM (a fresh one) with a session log of its own, on this suite's
# display; without a display the rows print a `skip:` line (the doors are a pointer's, a
# keyboard's and a menu's). Each road is a pair: `a` the session (its report and its log's
# lines), `b` that log given again in a fresh xschem on the files as they were before the
# session (its report, and the wires in each file on the disk).
#   O2313-E  the pointer itself, into the main window's canvas (`c`: a log of before this
#            issue, without the window's line, is read as it was)
#   O2313-X  an Enter through a separate window's canvas
#   O2313-H  the line is held: a window only crossed gets none (`H1`), work in the same window
#            again gets no second one (`H2`), a session of three windows by turns (`H3`)
#   O2313-S1 a script's switch, then work
#   O2313-V  a Waveforms window: one that the product opened is in front and the hand goes
#            back (`VA`; `VD` with the tabs on and a window made as Ctrl-n makes it; `VB`
#            after work in two other windows), one closed while it is in front (`VC`), one
#            that held a place before the second schematic window was made (`VS`: the replay
#            stops at that window's line)
#   O2313-TD a line belongs to the window its command began in: a typed door that reads its
#            window and makes one (`xschem schematic_in_new_window`; `TY`: `xschem
#            symbol_in_new_window`), typed for a window the log does not have in front
#   O2313-RI a replay run inside the session, which leaves another window in front: its own
#            line is a line of the window it began in
#   O2313-ST a session that begins with two schematic windows: the first line of work has its
#            window's line (`SD`: that first line is a typed door that reads its window;
#            `SS`: it is the line the status bar's snap entry writes as the pointer leaves it)
#   O2313-WT clicks and keys of two windows by turns carried out INSIDE another command (a
#            stand-in for a wait; a guard), one level down in one of them meanwhile
#   O2313-F  the keyboard focus, with `mouse_follows_focus` off
#   O2313-K  a key typed in another window, the pointer on no canvas (`KC`: under the Cadence
#            key set, a key that set binds on the canvas itself)
#   O2313-M  a menu of another window posted (`MK`: an entry of it picked by keys)
#   O2313-C  the close of the window in front: after a hand's Enter, and after a script's switch
#   O2313-N  the close button of a window that is not in front (a guard: no line more; `NU`:
#            that window one level down)
#   O2313-U  a window one level down closed after a script's switch: its line before the way up
#   O2313-W  the window's line is no command's own line: the word to a wrapper
#   O2313-Q  one key further: a click on a device there, Delete, undo, redo
#   O2313-QF the key `q` and its form answered OK in the window a hand brought in front
#   O2313-Y  a copy carried into another window and given up there with `u`
#   O2313-P  once before the work: a script's switch, an Enter into the window in front, an
#            Expose through another window, a travel through a third window and back
#   O2313-QT a Quit with three windows: the questions in their order, each wire in its file
#   O2313-T  the tabs on: the lines as they were
#   O2313-D  the tabs on and one tab detached to a window (`DC`: two detached, one closed
#            while it is in front)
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
set scratch [test_scratch window_line_at_change_of_front_2313]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE of a pair, in the pair's own folder: tb.sch (a resistor R1), t2.sch (R2), t3.sch
# (R3), a bench tbb.sch with a block x1 (cell blk). `fixture` writes every file as it was
# (over what a session left); nothing is deleted. The scratch folder is new at every run.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append SYM "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append SYM "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append SYM "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append SYM "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
proc fixture {pair} {
  set fx [file join $::scratch $pair files] ; file mkdir $fx
  wfile [file join $fx tb.sch] "$::head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}"
  wfile [file join $fx t2.sch] "$::head\nC {devices/res} 200 0 0 0 {name=R2 value=2k}"
  wfile [file join $fx t3.sch] "$::head\nC {devices/res} 200 0 0 0 {name=R3 value=3k}"
  wfile [file join $fx blk.sym] $::SYM
  wfile [file join $fx blk.sch] "$::head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
  wfile [file join $fx tbb.sch] "$::head\nC {devices/res} 200 0 0 0 {name=R4 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}"
  set f [open [file join $fx library.defs] w]
  puts $f "DEFINE devices [file join $::repo xschem_libs_newsym devices]"
  puts $f "DEFINE colib $fx"
  close $f
  return $fx
}
# the wires and the devices in each file of a pair's folder, as the disk holds them
proc disk {pair} {
  set o {}
  foreach n {tb t2 t3 tbb blk} {
    set t [rbin [file join $::scratch $pair files $n.sch]]
    lappend o $n:[regexp -all -line {^N } $t]:[regexp -all -line {^C } $t]
  }
  return $o
}

# A SECOND XSCHEM on the pair's tb.sch (a fresh one), on this suite's display. <tabs>: 1 the
# tabs on, 0 separate windows (its own settings file says so, as a designer's does). <log>:
# 1 it writes a session log into <folder>/logdir (the replays too: a log given again runs in
# an xschem that writes its own). Its undo folders are made under its own
# folder. Returns {status, report lines}. Every second xschem runs under `timeout`.
set ::children {}
proc child {pair tag tabs log body {from {}}} {
  set dir [file join $::scratch $pair $tag]
  if {[file exists $dir]} { error "child: the folder of `$pair/$tag` is there already (a tag is used once in a run; nothing is deleted here)" }
  file mkdir $dir
  lappend ::children $pair/$tag
  set fx [file join $::scratch $pair files]
  wfile [file join $dir rc] "set XSCHEM_LIBRARY_DEFS {[file join $fx library.defs]}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset tabbed_interface $tabs"
  set pre [string map [list @DIR@ $dir @FX@ $fx @FROM@ $from] {
set d {@DIR@}
set fx {@FX@}
# a sheet never saved is named after the folder xschem was started in: this one's own
cd $d
set from {@FROM@}
set tb [file join $fx tb.sch]
set t2 [file join $fx t2.sch]
set t3 [file join $fx t3.sch]
set tbb [file join $fx tbb.sch]
set no_recent_files 1 ; set ::autosave_backup 0
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
# the boxes, each answered by a stand-in: `Already open`, every other message box, `save
# file?`; the Load form answered with ::formfile
catch {rename ::already_open_question {}}
proc ::already_open_question {args} { return cancel }
catch {rename ::tk_messageBox ::tk_messageBox_child}
proc ::tk_messageBox {args} { return ok }
catch {rename ::ask_save ::ask_save_child}
proc ::ask_save {args} { return yes }
set ::formfile {}
catch {rename ::load_file_dialog ::load_file_dialog_child}
proc ::load_file_dialog {args} { return $::formfile }
# a pick in a menu, by the entry's label: 1 where the entry was found
proc menu_pick {menu label} {
  set last [$menu index end]
  for {set k 0} {$k <= $last} {incr k} {
    if {![catch {$menu entrycget $k -label} l] && $l eq $label} { $menu invoke $k ; update ; return 1 }
  }
  return 0
}
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
# the real pointer, put where no window of this xschem is (the screen's lower right corner)
proc park {} {
  event generate . <Motion> -warp 1 -x [expr {[winfo screenwidth .] - 3 - [winfo rootx .]}] -y [expr {[winfo screenheight .] - 3 - [winfo rooty .]}]
  update ; update
}
# the widget under the real pointer ({} over no window of ours)
proc under {} { return [winfo containing [winfo pointerx .] [winfo pointery .]] }
# the windows side by side, the Command window under them, and the pointer parked
proc place {} {
  park
  set x 0
  foreach t {. .x1 .x2} { if {[winfo exists $t]} { wm geometry $t 600x420+$x+0 ; incr x 630 } }
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} }
  catch {wm geometry .ciw 700x300+0+560}
  update ; park ; update
}
proc front {} { return [xschem get current_win_path] }
# the window in front, waited for with a bound: 1 where it came
proc wait_front {w} {
  for {set i 0} {$i < 150} {incr i} { update ; if {[front] eq $w} { return 1 } ; after 20 }
  return 0
}
# THE HAND'S DOORS, each through the widget's own binding
# the real pointer into canvas $c: the server's own Enter
proc into {c} {
  raise [winfo toplevel $c] ; update
  event generate $c <Motion> -warp 1 -x 250 -y 200 ; update ; update
  return [wait_front [shows $c]]
}
# the context a canvas shows: the main canvas shows the tab in front
proc shows {c} { if {$c eq {.drw}} { return [xschem get drw_front_win] } ; return $c }
# an Enter sent to canvas $c
proc enter {c} { event generate $c <Enter> -x 250 -y 200 -when now ; update }
# the keyboard focus coming to the window of canvas $c
proc focusin {c} { event generate [winfo toplevel $c] <FocusIn> -when now ; update }
# a key (a bare Shift, or the one named) typed in canvas $c, the keyboard there
proc key_in {c {sym Shift_L}} {
  focus -force $c ; update
  event generate $c <KeyPress> -keysym $sym -when now ; event generate $c <KeyRelease> -keysym $sym -when now ; update
}
# a menu of the window of canvas $c posted and taken down again
proc menu_post {c} {
  set top [winfo toplevel $c] ; if {$top eq {.}} { set top {} }
  set m $top.menubar.file
  $m post [expr {[winfo rootx $c] + 5}] [expr {[winfo rooty $c] + 5}] ; update
  $m unpost ; update
}
# an entry of menu $m picked by keys: the menu posted (its window comes in front), the Down key
# until the entry named is the active one, Return: the label that was active at the Return
proc menu_keys {m label} {
  $m post [expr {[winfo rootx .] + 40}] [expr {[winfo rooty .] + 40}] ; update
  focus -force $m ; update
  set a {}
  for {set k 0} {$k < 12} {incr k} {
    event generate $m <KeyPress> -keysym Down -when now ; event generate $m <KeyRelease> -keysym Down -when now ; update
    set a {} ; catch {set a [$m entrycget active -label]}
    if {$a eq $label} break
  }
  event generate $m <KeyPress> -keysym Return -when now ; event generate $m <KeyRelease> -keysym Return -when now ; update
  catch {$m unpost} ; update
  return $a
}
# where the session stands: the window in front with its sheet and its level; every schematic
# window's sheet with its wires, its devices, the names selected there and its unsaved mark
# (a Waveforms window is left out: a fresh xschem has none)
proc ends {} {
  set front [front] ; set o {}
  foreach {w n} [xschem tab_list] {
    xschem new_schematic switch $w
    if {[xschem get wave_viewer]} continue
    set sel {} ; catch {set sel [xschem selected_set]}
    lappend o "[file tail $n]:[xschem get wires]:[xschem get instances]:{$sel}:[xschem get modified]"
  }
  xschem new_schematic switch $front
  return "places [llength $o] front $front [file tail [xschem get schname]] level [xschem get currsch] sheets {$o}"
}
# a REAL Waveforms window, of a saved state of the bench's cell, opened as the product opens
# it (it is left in front): its place
proc vopen {} {
  catch {library_new_view colib tb ngspice_state1 ngspice_state1}
  set vk [ase::session_key colib tb ngspice_state1]
  ase::session_open $vk [file normalize [xschem cellview_path colib/tb ngspice_state1]]
  wviewer::open $vk
  update
  return [dict get $::wviewer::windows $vk win_path]
}
# the window in front made a stand-in for a Waveforms window: the mark of its context and the
# viewer's own record
proc standin {} {
  set w [front]
  xschem set wave_viewer 1
  dict set ::wviewer::windows o2313 [dict create win_path $w]
  return $w
}
# every window is let go without a question at the end, the first in front, so that this
# xschem takes every undo folder it made with it
proc leave {} {
  foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
  catch { xschem new_schematic switch .drw }
  exit 0
}
# two more sheets by File > `Open in new window`, then the windows put in their places
proc open2 {} {
  foreach f [list $::t2 $::t3] { set ::formfile $f ; menu_pick .menubar.file {Open in new window} ; update }
  set ::formfile {}
  place
  rep "open: [front] under {[under]}"
}
catch {wm geometry . 600x420+0+0} ; update
park
xschem load [file join $fx tb.sch]
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec timeout 90 [info nameofexecutable] --pipe -q --rcfile [file join $dir rc]]
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
proc logfile {pair tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $pair $tag logdir] *] 0] }
# a child's log: its live lines and the comments of a line that did not run (the pair's
# folder cut from them); the answers' comments are left out
proc loglines {pair tag} {
  set o {}
  set lf [logfile $pair $tag]
  if {$lf eq {}} { return {no log} }
  foreach l [split [rbin $lf] \n] {
    set l [string map [list [file join $::scratch $pair files]/ {} [file join $::scratch $pair $tag]/ {}] $l]
    if {$l eq {} || [regexp {^# (xschem action log|launch:|cwd:)} $l]} continue
    if {[string index $l 0] ne {#} || [regexp {^(# failed:|# declined:|# not saved)} $l]} { lappend o $l }
  }
  return $o
}
# the session's lines typed last: a wire where the session stands, a save, its report, its end
set SESS "ciw_type {xschem wire 100 100 200 100}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\]\"\nleave"
# a log given again through the door in a fresh xschem: the door's answer, where it stands
set AGAIN "set r \[replay_action_log_run \$from\]\nupdate\nrep \"door \$r \[ends\]\"\nleave"
proc last {r} { return [lindex [lindex $r 1] end] }

# A ROAD, as a pair of rows. <tabs> the mode of both xschems; <road> the session's steps after
# its sheets are open; <lines> the log's lines; <end> where the session stands (and where the
# replay must stand); <files> the files on the disk after either.
proc road {n tabs what road lines end files} {
  set pair [string tolower $n]
  fixture $pair
  set r [child $pair a $tabs 1 "$road\n$::SESS"]
  check "O2313-${n}a THE SESSION: $what, then a wire and a save typed in the Command window: the wire and the save are that window's, and the log holds the window's own line before them (status; the report's last line; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [last $r] [loglines $pair a] [disk $pair]] \
    [list 0 "session $end" $lines $files]
  set lf [logfile $pair a]
  fixture $pair
  set r2 [child $pair b $tabs 1 $::AGAIN $lf]
  check "O2313-${n}b THAT LOG GIVEN AGAIN in a fresh xschem on the files as they were is not stopped and ends as the session ended: the same window in front, the same sheets, the same file written (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk $pair]] \
    [list 0 [list "door 1 $end"] $files]
  return [list $r $r2]
}

if {[catch {
if {!$GUI} {
  puts "skip: O2313-E to O2313-D the doors of a pointer, a keyboard and a menu in a second xschem on the display (no display)"
} else {
  set OPEN {xschem load_new_window {t2.sch}} ; set OPEN3 {xschem load_new_window {t3.sch}}
  set W {xschem wire 100 100 200 100} ; set S {xschem save}
  set clean {tb:0:1 t2:0:1 t3:0:1 tbb:0:2 blk:0:1}
  set tbw {tb:1:1 t2:0:1 t3:0:1 tbb:0:2 blk:0:1}
  set t2w {tb:0:1 t2:1:1 t3:0:1 tbb:0:2 blk:0:1}
  set t3w {tb:0:1 t2:0:1 t3:1:1 tbb:0:2 blk:0:1}
  set SW0 {xschem new_schematic switch .drw tb.sch}
  set SW1 {xschem new_schematic switch .x1.drw t2.sch}
  set SW2 {xschem new_schematic switch .x2.drw t3.sch}
  # since issue 2358, in an xschem where a Waveforms window took a place, a window's line ends
  # with the word `sheet` (the file before it is the sheet the window showed: a replay
  # proves the window's name by it); rows `V` read these
  set SW0S "$SW0 sheet"
  set SW1S "$SW1 sheet"

  # ── the pointer itself: from the window made last into the main window's canvas ──
  road E 0 {three separate windows (the one made last in front), THE POINTER MOVED INTO THE MAIN WINDOW'S CANVAS} \
    "open2\nrep \"into \[into .drw\] \[front\]\"" \
    [list $OPEN $OPEN3 $SW0 $W $S] \
    {places 3 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:0:1:{}:0 t3.sch:0:1:{}:0}} $tbw

  # ── a log written before this issue (the same session's lines without the window's line) ──
  set older [file join $scratch e older.log]
  wfile $older [join [list "# xschem action log" "xschem load_new_window {[file join $scratch e files t2.sch]}" "xschem load_new_window {[file join $scratch e files t3.sch]}" $W $S] \n]
  fixture e
  set r2 [child e c 0 1 $::AGAIN $older]
  check "O2313-Ec A LOG OF BEFORE THIS ISSUE IS READ AS IT WAS: the same session's lines without the window's line, given again, are carried out in the window the replay has in front (the one made last), as they were before, and nothing stops (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk e]] \
    [list 0 [list {door 1 places 3 front .x2.drw t3.sch level 0 sheets {tb.sch:0:1:{}:0 t2.sch:0:1:{}:0 t3.sch:1:1:{}:0}}] $t3w]

  # ── an Enter through a separate window's canvas ──
  road X 0 {three separate windows, AN ENTER THROUGH THE SECOND WINDOW'S CANVAS} \
    "open2\nenter .x1.drw\nrep \"enter \[front\]\"" \
    [list $OPEN $OPEN3 $SW1 $W $S] \
    {places 3 front .x1.drw t2.sch level 0 sheets {tb.sch:0:1:{}:0 t2.sch:1:1:{}:0 t3.sch:0:1:{}:0}} $t2w

  # ── the line is written right before the next line of work, not at the change ──
  road H1 0 {three separate windows, an Enter through the second window's canvas and then one through the main canvas: THE SECOND WINDOW IS ONLY CROSSED and gets no line} \
    "open2\nenter .x1.drw\nenter .drw\nrep \"crossed \[front\]\"" \
    [list $OPEN $OPEN3 $SW0 $W $S] \
    {places 3 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:0:1:{}:0 t3.sch:0:1:{}:0}} $tbw
  road H2 0 {three separate windows, a wire in the second window, a travel through the other two and back, a second wire there (ONE LINE BEFORE THE FIRST WIRE, NONE BEFORE THE SECOND), then the main window} \
    "open2\nenter .x1.drw\nciw_type {xschem wire 0 300 100 300}\nenter .drw\nenter .x2.drw\nenter .x1.drw\nciw_type {xschem wire 0 400 100 400}\nenter .drw\nrep \"travel \[front\]\"" \
    [list $OPEN $OPEN3 $SW1 {xschem wire 0 300 100 300} {xschem wire 0 400 100 400} $SW0 $W $S] \
    {places 3 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:2:1:{}:1 t3.sch:0:1:{}:0}} $tbw
  # a session of three windows: work in each by turns, the pointer crossing the others on its way
  fixture h3
  set r [child h3 a 0 1 "open2\nfor {set k 0} {\$k < 3} {incr k} {\n  set a \[expr {\$k * 20}\] ; set b \[expr {\$k * 20 + 10}\]\n  enter .drw ; ciw_type \"xschem wire \$a 300 \$b 300\"\n  enter .x1.drw ; enter .x2.drw ; ciw_type \"xschem wire \$a 300 \$b 300\"\n  enter .x1.drw ; ciw_type \"xschem wire \$a 300 \$b 300\" ; ciw_type \"xschem wire \$a 400 \$b 400\"\n  enter .drw ; enter .x2.drw ; enter .x1.drw\n}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\]\"\nleave"]
  set hl [loglines h3 a]
  set hw [llength [lsearch -all -glob $hl {xschem new_schematic switch *}]]
  set h3end {places 3 front .x1.drw t2.sch level 0 sheets {tb.sch:3:1:{}:1 t2.sch:6:1:{}:0 t3.sch:3:1:{}:1}}
  set h3disk {tb:0:1 t2:6:1 t3:0:1 tbb:0:2 blk:0:1}
  check "O2313-H3a A SESSION OF THREE WINDOWS, three rounds: a wire in the main window, one in the third (the second crossed on the way), two in the second, then a travel through all three with no work; a save at the end: THE LOG HOLDS AS MANY WINDOW'S LINES AS THE WINDOW OF THE WORK CHANGED, nine, among its thirteen lines of work (status; the report's last line; the window's lines; the other lines after the two that open the windows; the files on the disk)" \
    [list [lindex $r 0] [last $r] $hw [expr {[llength $hl] - $hw - 2}] [disk h3]] [list 0 "session $h3end" 9 13 $h3disk]
  set lf [logfile h3 a]
  fixture h3
  set r2 [child h3 b 0 1 $::AGAIN $lf]
  check "O2313-H3b THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: each sheet with its own wires, the one file written (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk h3]] [list 0 [list "door 1 $h3end"] $h3disk]

  # ── a window that a script, or the product itself, brought in front: the line stands before the work there ──
  road S1 0 {three separate windows, THE SECOND BROUGHT IN FRONT BY A SCRIPT'S SWITCH (which writes no line)} \
    "open2\nxschem new_schematic switch .x1.drw\nupdate\nrep \"script \[front\]\"" \
    [list $OPEN $OPEN3 $SW1 $W $S] \
    {places 3 front .x1.drw t2.sch level 0 sheets {tb.sch:0:1:{}:0 t2.sch:1:1:{}:0 t3.sch:0:1:{}:0}} $t2w
  # a real Waveforms window that the product opened is in front, the hand goes back into the main canvas
  set VA "set ::formfile \$t2\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\nplace\nciw_type {xschem wire 0 100 100 100}\nset v \[vopen\]\nrep \"viewer \[expr {\[front\] eq \$v}\] \[xschem get wave_viewer\]\"\nenter .drw\nrep \"main \[front\]\"\nciw_type {xschem wire 300 300 400 300}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\]\"\nleave"
  fixture va
  set r [child va a 0 1 $VA]
  set vaend {places 2 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:1:1:{}:1}}
  set vadisk {tb:1:1 t2:0:1 t3:0:1 tbb:0:2 blk:0:1}
  check "O2313-VAa A WAVEFORMS WINDOW CAME IN FRONT BY THE PRODUCT, THE HAND GOES BACK INTO THE MAIN CANVAS, THE SESSION: a second sheet in a new window by the File menu and a wire there, the product opens a real Waveforms window (it is in front), an Enter through the main canvas, a wire, a save: the main window's line stands before that wire, and no line names the Waveforms window's place (status; the report; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [lindex $r 1] [loglines va a] [disk va]] \
    [list 0 [list {viewer 1 1} {main .drw} "session $vaend"] [list $OPEN {xschem wire 0 100 100 100} $SW0S {xschem wire 300 300 400 300} $S] $vadisk]
  set lf [logfile va a]
  fixture va
  set r2 [child va b 0 1 $::AGAIN $lf]
  check "O2313-VAb THAT LOG GIVEN AGAIN in a fresh xschem (which holds no Waveforms window) ends as the session ended: each sheet with its own wire, the bench's file written (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk va]] [list 0 [list "door 1 $vaend"] $vadisk]
  # the same with the tabs on and a window made as Ctrl-n makes it
  set VD "ciw_type {xschem new_schematic create_window {}}\nupdate\nplace\nciw_type \"xschem load {\$t2}\"\nciw_type {xschem wire 0 100 100 100}\nrep \"window \[front\] top {\[xschem get top_path\]}\"\nset v \[vopen\]\nrep \"viewer \[expr {\[front\] eq \$v}\] \[xschem get wave_viewer\]\"\nenter .drw\nrep \"main \[front\]\"\nciw_type {xschem wire 300 300 400 300}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\]\"\nleave"
  fixture vd
  set r [child vd a 1 1 $VD]
  check "O2313-VDa THE SAME WITH THE TABS ON AND A WINDOW MADE AS Ctrl-n MAKES IT, THE SESSION: `xschem new_schematic create_window {}` typed, a sheet loaded there and a wire, the product opens a real Waveforms window, an Enter through the main canvas, a wire, a save: the main window's line stands before that wire (status; the report; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [lindex $r 1] [loglines vd a] [disk vd]] \
    [list 0 [list {window .x1.drw top {.x1}} {viewer 1 1} {main .drw} "session $vaend"] [list {xschem new_schematic create_window {}} {xschem load {t2.sch}} {xschem wire 0 100 100 100} $SW0S {xschem wire 300 300 400 300} $S] $vadisk]
  set lf [logfile vd a]
  fixture vd
  set r2 [child vd b 1 1 $::AGAIN $lf]
  check "O2313-VDb THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk vd]] [list 0 [list "door 1 $vaend"] $vadisk]
  # a Waveforms window took a place BEFORE the second schematic window was made: that window's
  # name is one further than a fresh xschem gives it. The log says which name the window got
  # (issue 2363: `xschem new_schematic made <name>` after the door's line), and the replay
  # carries the window's lines to the window it made at that line
  set VS "set v \[vopen\]\nrep \"viewer \[expr {\[front\] eq \$v}\] \$v\"\nenter .drw\nrep \"main \[front\]\"\nset ::formfile \$t2\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\nplace\nrep \"window \[front\]\"\nciw_type {xschem wire 0 100 100 100}\nenter .drw\nciw_type {xschem wire 300 300 400 300}\nciw_type {xschem save}\nenter .x2.drw\nciw_type {xschem wire 0 200 100 200}\nupdate\nrep \"session \[ends\]\"\nleave"
  fixture vs
  set r [child vs a 0 1 $VS]
  check "O2313-VSa A WAVEFORMS WINDOW HELD A PLACE BEFORE THE SECOND SCHEMATIC WINDOW WAS MADE, THE SESSION: the product opens a real Waveforms window, the hand goes back into the main canvas, a second sheet in a new window by the File menu and a wire there, a wire and a save in the main window, a wire in the second window again: that window's line names the place after the Waveforms window's, and the door's line is followed by the name the window got (issue 2363) (status; the report; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [lindex $r 1] [loglines vs a] [disk vs]] \
    [list 0 [list {viewer 1 .x1.drw} {main .drw} {window .x2.drw} {session places 2 front .x2.drw t2.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:2:1:{}:1}}] [list $OPEN {xschem new_schematic made .x2.drw} {xschem wire 0 100 100 100} $SW0S {xschem wire 300 300 400 300} $S {xschem new_schematic switch .x2.drw t2.sch sheet} {xschem wire 0 200 100 200}] $vadisk]
  set lf [logfile vs a]
  fixture vs
  set r2 [child vs b 0 1 $::AGAIN $lf]
  check "O2313-VSb THAT LOG GIVEN AGAIN in a fresh xschem, which holds no Waveforms window, GOES ON TO ITS END AS THE SESSION DID: the second window's lines are carried to the window the replay made at the door's line, which has another name here (issue 2363; before it, the replay stopped at the second window's line and the wire after it was drawn nowhere); no other file is written (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk vs]] [list 0 [list {door 1 places 2 front .x1.drw t2.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:2:1:{}:1}}] $vadisk]
  # ── a line belongs to the window its command began in ──
  # a typed door that READS the window it is used in and makes a window, used in a window the
  # log does not have in front: its line is written after the new window is in front
  set SWB {xschem new_schematic switch .x1.drw tbb.sch}
  foreach {n door what} {TD schematic_in_new_window {the block's sheet} TY symbol_in_new_window {the block's symbol}} {
    set pair [string tolower $n]
    if {$n eq {TD}} {
      set tdend {places 4 front .x3.drw blk.sch level 0 sheets {tb.sch:1:1:{}:1 tbb.sch:0:2:{{x1}}:0 t3.sch:0:1:{}:0 blk.sch:1:1:{}:0}}
      set tdshown {door .x3.drw blk.sch} ; set tdmore [list {xschem wire 0 200 100 200} $S] ; set tddisk {tb:0:1 t2:0:1 t3:0:1 tbb:0:2 blk:1:1}
    } else {
      set tdend {places 4 front .x3.drw blk.sym level 0 sheets {tb.sch:1:1:{}:1 tbb.sch:0:2:{{x1}}:0 t3.sch:0:1:{}:0 blk.sym:0:0:{}:0}}
      set tdshown {door .x3.drw blk.sym} ; set tdmore {} ; set tddisk $clean
    }
    set body "set ::formfile \$tbb\nmenu_pick .menubar.file {Open in new window}\nset ::formfile \$t3\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\nplace\nenter .x1.drw\nciw_type {xschem select instance x1}\nenter .drw\nciw_type {xschem wire 100 100 200 100}\nenter .x1.drw\nrep \"back \[front\] {\[xschem selected_set\]}\"\nciw_type {xschem $door}\nupdate\nrep \"door \[front\] \[file tail \[xschem get schname\]\]\""
    if {$n eq {TD}} { append body "\nciw_type {xschem wire 0 200 100 200}\nciw_type {xschem save}\nupdate" }
    append body "\nrep \"session \[ends\]\"\nleave"
    fixture $pair
    set r [child $pair a 0 1 $body]
    check "O2313-${n}a A TYPED DOOR THAT READS ITS WINDOW IS A LINE OF THE WINDOW IT WAS TYPED FOR, THE SESSION: a bench with a block in the second window and a third window, the block selected in the second by a typed line, a wire in the main window, an Enter through the second window's canvas (no work), `xschem $door` typed (it opens $what in a fourth window)[expr {$n eq {TD} ? {, a wire and a save there} : {}}]: the second window's line stands before the door's line (status; the report; the log's lines; the files on the disk)" \
      [list [lindex $r 0] [lindex $r 1] [loglines $pair a] [disk $pair]] \
      [list 0 [list {back .x1.drw {{x1}}} $tdshown "session $tdend"] [concat [list {xschem load_new_window {tbb.sch}} $OPEN3 $SWB {xschem select instance x1} $SW0 $W $SWB "xschem $door"] $tdmore] $tddisk]
    set lf [logfile $pair a]
    fixture $pair
    set r2 [child $pair b 0 1 $::AGAIN $lf]
    check "O2313-${n}b THAT LOG GIVEN AGAIN in a fresh xschem carries the door out in the second window, as the session did, and ends as the session ended[expr {$n eq {TD} ? {: the wire in the block's sheet, that file written, the bench's file not} : {: four places, the block's symbol in front}}] (status; the report; the files on the disk)" \
      [list [lindex $r2 0] [lindex $r2 1] [disk $pair]] [list 0 [list "door 1 $tdend"] $tddisk]
  }
  # a replay run INSIDE the session: a file whose first line names no window and whose later
  # line goes to another window; then work in the window the replay began in
  set RI "set ::formfile \$t2\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\nplace\nset inner \[file join \$d inner.log\]\nset fh \[open \$inner w\]\nputs \$fh \"xschem wire 500 500 600 500\\nxschem new_schematic switch .x1.drw\\nxschem wire 500 400 600 400\"\nclose \$fh\nenter .drw\nciw_type {xschem wire 100 100 200 100}\nciw_type \"replay_action_log_run {\$inner}\"\nupdate\nrep \"replayed \[front\]\"\nenter .drw\nciw_type {xschem wire 300 300 400 300}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\]\"\nleave"
  set riend {places 2 front .drw tb.sch level 0 sheets {tb.sch:3:1:{}:0 t2.sch:1:1:{}:1}}
  set ridisk {tb:3:1 t2:0:1 t3:0:1 tbb:0:2 blk:0:1}
  fixture ri
  set r [child ri a 0 1 $RI]
  check "O2313-RIa A REPLAY RUN INSIDE THE SESSION IS A LINE OF THE WINDOW IT BEGAN IN, THE SESSION: a second sheet in a second window, a wire in the main window, `replay_action_log_run <file>` typed (the file: a wire, a switch to the second window, a wire; it ends with the second window in front), an Enter through the main canvas, a wire and a save: no line of the second window stands before the replay's own line, and the main window's line stands before the work after it (status; the report; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [lindex $r 1] [loglines ri a] [disk ri]] \
    [list 0 [list {replayed .x1.drw} "session $riend"] [list $OPEN $SW0 $W {replay_action_log_run inner.log 92 42b21bab} $SW0 {xschem wire 300 300 400 300} $S] $ridisk]
  set lf [logfile ri a]
  fixture ri
  set r2 [child ri b 0 1 $::AGAIN $lf]
  check "O2313-RIb THAT LOG GIVEN AGAIN in a fresh xschem runs the file from the main window, as the session did, and ends as the session ended: the bench with its three wires, written; the second sheet with its one (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk ri]] [list 0 [list "door 1 $riend"] $ridisk]
  # a session that BEGINS with two schematic windows, the second opened at the start by a
  # script that writes no line and left in front; the first work is in the main window
  set START "xschem new_schematic create {} \$t2\nupdate\nplace\nrep \"start \[front\]\""
  set stend {places 2 front .x1.drw t2.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:1:1:{}:0}}
  set stdisk {tb:1:1 t2:1:1 t3:0:1 tbb:0:2 blk:0:1}
  fixture st
  set r [child st a 0 1 "$START\nenter .drw\nciw_type {xschem wire 100 100 200 100}\nciw_type {xschem save}\nenter .x1.drw\nciw_type {xschem wire 0 100 100 100}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\]\"\nleave"]
  check "O2313-STa A SESSION THAT BEGINS WITH TWO SCHEMATIC WINDOWS, THE SESSION: the second window is opened at the start by a script that writes no line and is in front, an Enter through the main canvas, a wire and a save, an Enter through the second window's canvas, a wire and a save: the first line of work has its window's line (status; the report; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [lindex $r 1] [loglines st a] [disk st]] \
    [list 0 [list {start .x1.drw} "session $stend"] [list $SW0 $W $S $SW1 {xschem wire 0 100 100 100} $S] $stdisk]
  set lf [logfile st a]
  fixture st
  set r2 [child st b 0 1 "$START\n$::AGAIN" $lf]
  check "O2313-STb THAT LOG GIVEN AGAIN in an xschem started the same way ends as the session ended: each sheet with its own wire, each file written (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk st]] [list 0 [list {start .x1.drw} "door 1 $stend"] $stdisk]
  # the same start with the bench that holds the block in the second window, the block
  # selected there by the start, the main window left in front: the session's FIRST line is a
  # typed door that reads its window, typed for the second window
  set START2 "xschem new_schematic create {} \$tbb\nupdate\nplace\nxschem select instance x1\nxschem new_schematic switch .drw\nupdate\nrep \"start \[front\]\""
  set sdend {places 3 front .x2.drw blk.sch level 0 sheets {tb.sch:0:1:{}:0 tbb.sch:0:2:{{x1}}:0 blk.sch:1:1:{}:0}}
  set sddisk {tb:0:1 t2:0:1 t3:0:1 tbb:0:2 blk:1:1}
  fixture sd
  set r [child sd a 0 1 "$START2\nenter .x1.drw\nrep \"back \[front\] {\[xschem selected_set\]}\"\nciw_type {xschem schematic_in_new_window}\nupdate\nrep \"door \[front\] \[file tail \[xschem get schname\]\]\"\nciw_type {xschem wire 0 200 100 200}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\]\"\nleave"]
  check "O2313-SDa THE FIRST LINE OF A SESSION THAT BEGINS WITH TWO SCHEMATIC WINDOWS IS A TYPED DOOR THAT READS ITS WINDOW, THE SESSION: the start opens the bench with the block in the second window, selects the block there and leaves the main window in front, all with no line; an Enter through the second window's canvas, `xschem schematic_in_new_window` typed (the block's sheet in a third window), a wire and a save there: the second window's line is the log's first line (status; the report; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [lindex $r 1] [loglines sd a] [disk sd]] \
    [list 0 [list {start .drw} {back .x1.drw {{x1}}} {door .x2.drw blk.sch} "session $sdend"] [list $SWB {xschem schematic_in_new_window} {xschem wire 0 200 100 200} $S] $sddisk]
  set lf [logfile sd a]
  fixture sd
  set r2 [child sd b 0 1 "$START2\n$::AGAIN" $lf]
  check "O2313-SDb THAT LOG GIVEN AGAIN in an xschem started the same way carries the door out in the second window and ends as the session ended: the wire in the block's sheet, that file written, the bench's file not (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk sd]] [list 0 [list {start .drw} "door 1 $sdend"] $sddisk]
  # the same start as rows ST, and the session's FIRST live line is the one the status bar's
  # snap entry writes as the pointer leaves it (no typed line, no menu, no key or button of a
  # drawing area before it): the windows of the start are known at the Enter that brought the
  # main window in front
  set SNAP "event generate .statusbar.3 <Enter> -when now\nupdate\nevent generate .statusbar.3 <Leave> -when now\nupdate"
  fixture ss
  set r [child ss a 0 1 "$START\nenter .drw\nrep \"main \[front\]\"\n$SNAP\nrep \"snap \[front\]\"\nciw_type {xschem wire 100 100 200 100}\nciw_type {xschem save}\nenter .x1.drw\nciw_type {xschem wire 0 100 100 100}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\]\"\nleave"]
  check "O2313-SSa THE FIRST LIVE LINE OF A SESSION THAT BEGINS WITH TWO SCHEMATIC WINDOWS IS THE STATUS BAR'S SNAP ENTRY'S, THE SESSION: the second window is opened at the start by a script that writes no line and is in front, an Enter through the main canvas, the pointer onto the main window's snap entry and off it (the entry's own Leave binding writes its line), a wire and a save typed, an Enter through the second window's canvas, a wire and a save: the main window's line stands before the entry's line (status; the report; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [lindex $r 1] [loglines ss a] [disk ss]] \
    [list 0 [list {start .x1.drw} {main .drw} {snap .drw} "session $stend"] [list $SW0 {xschem set cadsnap 10} $W $S $SW1 {xschem wire 0 100 100 100} $S] $stdisk]
  set lf [logfile ss a]
  fixture ss
  set r2 [child ss b 0 1 "$START\n$::AGAIN" $lf]
  check "O2313-SSb THAT LOG GIVEN AGAIN in an xschem started the same way ends as the session ended: each sheet with its own wire, each file written (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk ss]] [list 0 [list {start .x1.drw} "door 1 $stend"] $stdisk]
  # the hand worked in the main window before; a door opened a third sheet and work was typed there; then the Waveforms window; then the hand back in the main canvas
  set VB "set ::formfile \$t2\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\nplace\nenter .drw\nciw_type {xschem wire 100 100 200 100}\nset ::formfile \$t3\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\nplace\nciw_type {xschem wire 0 100 100 100}\nset v \[vopen\]\nrep \"viewer \[expr {\[front\] eq \$v}\] \[xschem get wave_viewer\]\"\nenter .drw\nrep \"main \[front\]\"\nciw_type {xschem wire 300 300 400 300}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\]\"\nleave"
  fixture vb
  set r [child vb a 0 1 $VB]
  set vbend {places 3 front .drw tb.sch level 0 sheets {tb.sch:2:1:{}:0 t2.sch:0:1:{}:0 t3.sch:1:1:{}:1}}
  set vbdisk {tb:2:1 t2:0:1 t3:0:1 tbb:0:2 blk:0:1}
  check "O2313-VBa THE HAND WORKED IN THE MAIN WINDOW, A DOOR OPENED A THIRD SHEET AND WORK WAS TYPED THERE, A WAVEFORMS WINDOW CAME IN FRONT, THE HAND GOES BACK INTO THE MAIN CANVAS, THE SESSION: the main window's line stands before each of its two wires' turns (status; the report; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [lindex $r 1] [loglines vb a] [disk vb]] \
    [list 0 [list {viewer 1 1} {main .drw} "session $vbend"] [list $OPEN $SW0 $W $OPEN3 {xschem wire 0 100 100 100} $SW0S {xschem wire 300 300 400 300} $S] $vbdisk]
  set lf [logfile vb a]
  fixture vb
  set r2 [child vb b 0 1 $::AGAIN $lf]
  check "O2313-VBb THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: the bench with its two wires, written; the third sheet with its one (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk vb]] [list 0 [list "door 1 $vbend"] $vbdisk]
  # a Waveforms window (a stand-in) closed while it is in front: the main window comes in front by the product's rule.
  # Turned by issue 2358: the close of a Waveforms window is the viewer's own line (`wviewer::close
  # <its name>`), written where the engine closes such a window, whatever road closed it: this
  # stand-in (a schematic window with the viewer's mark and record, closed through the engine
  # alone) leaves that line; given again, the log's own line opens that sheet as a schematic
  # window, the viewer's line is passed and nothing closes it. A real Waveforms window is
  # opened by no line of the log (issue 2358's suite drives its roads). What these rows keep: no
  # window's line stands where the close was, and the work after it has the main window's line.
  set vcwhat {three separate windows, the third STANDING IN FOR A WAVEFORMS WINDOW (the mark of its context, the viewer's own record), a wire and a save in the second, an Enter into the Waveforms window and ITS CLOSE BUTTON (the main window comes in front by the product's rule): the close's line has no window's line before it, the work after it has the main window's}
  set vcend {places 2 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:1:1:{}:0}}
  set vcfiles {tb:1:1 t2:1:1 t3:0:1 tbb:0:2 blk:0:1}
  fixture vc
  set r [child vc a 0 1 "open2\nrep \"standin \[standin\] \[xschem get wave_viewer\]\"\nenter .x1.drw\nciw_type {xschem wire 0 100 100 100}\nciw_type {xschem save}\nenter .x2.drw\nrep \"viewer \[front\]\"\nuplevel #0 \[wm protocol .x2 WM_DELETE_WINDOW\]\nupdate\nrep \"closed \[front\]\"\n$::SESS"]
  check "O2313-VCa THE SESSION: $vcwhat, then a wire and a save typed in the Command window: the wire and the save are that window's, and the log holds the window's own line before them (status; the report's last line; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [last $r] [loglines vc a] [disk vc]] \
    [list 0 "session $vcend" [list $OPEN $OPEN3 $SW1S {xschem wire 0 100 100 100} $S {wviewer::close o2313} $SW0S $W $S] $vcfiles]
  set lf [logfile vc a]
  fixture vc
  set r2 [child vc b 0 1 $::AGAIN $lf]
  check "O2313-VCb THE STAND-IN'S OWN CASE (its sheet is opened by a line of the log, which no real Waveforms window is: no replay of a real session ends this way): that log given again in a fresh xschem is not stopped, the same window in front, the same wires in the same sheets, the same file written; the stand-in's sheet, a schematic window there, stays open (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk vc]] \
    [list 0 [list {door 1 places 3 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:1:1:{}:0 t3.sch:0:1:{}:0}}] $vcfiles]

  # ── the window's line is no command's own: a wrapper that asks after it is told that nothing logged itself ──
  set KW "proc at {c x y} { set z \[xschem get zoom\] ; return \[list \[expr {int(round((\$x + \[xschem get xorigin\]) / \$z))}\] \[expr {int(round((\$y + \[xschem get yorigin\]) / \$z))}\]\] }\n"
  append KW "proc click {c x y} { lassign \[at \$c \$x \$y\] sx sy ; event generate \$c <ButtonPress-1> -x \$sx -y \$sy -when now ; event generate \$c <ButtonRelease-1> -x \$sx -y \$sy -when now ; update }\n"
  fixture w
  set r [child w a 0 1 "${KW}open2\nxschem new_schematic switch .x1.drw\nupdate\nxschem log_action -reset\nclick .x1.drw 200 0\nrep \"word \[xschem log_action -emitted\] selected {\[xschem selected_set\]}\"\n$::SESS"]
  set wl [lmap l [loglines w a] {expr {[string match {xschem select_at *} $l] ? {xschem select_at} : $l}}]
  set wend {places 3 front .x1.drw t2.sch level 0 sheets {tb.sch:0:1:{}:0 t2.sch:1:1:{}:0 t3.sch:0:1:{}:0}}
  check "O2313-Wa THE WINDOW'S LINE IS NO COMMAND'S OWN: a script's switch to the second window, a wrapper begins (`xschem log_action -reset`), a click on that window's device (the window's line is written, the click's line is held), the wrapper asks (`-emitted`): 0, nothing logged itself (status; the report from the wrapper's question on; the log's lines, the click's place left out; the files on the disk)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 end] $wl [disk w]] \
    [list 0 [list {word 0 selected {{R2}}} "session $wend"] [list $OPEN $OPEN3 $SW1 {xschem select_at} $W $S] $t2w]
  set lf [logfile w a]
  fixture w
  set r2 [child w b 0 1 $::AGAIN $lf]
  check "O2313-Wb THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk w]] [list 0 [list "door 1 $wend"] $t2w]

  # ── the keyboard focus, where the focus and not the pointer says which window is in front ──
  road F 0 {three separate windows, `mouse_follows_focus` off, THE KEYBOARD FOCUS COMES TO THE SECOND WINDOW} \
    "open2\nset ::mouse_follows_focus 0\nfocusin .x1.drw\nrep \"focus \[front\]\"" \
    [list $OPEN $OPEN3 $SW1 $W $S] \
    {places 3 front .x1.drw t2.sch level 0 sheets {tb.sch:0:1:{}:0 t2.sch:1:1:{}:0 t3.sch:0:1:{}:0}} $t2w

  # ── a key typed in another window, the pointer on no canvas ──
  road K 0 {three separate windows, the pointer on no canvas, A KEY (`u`, the undo key) TYPED IN THE SECOND WINDOW: the window's line stands before the key's own} \
    "open2\nkey_in .x1.drw u\nrep \"key \[front\]\"" \
    [list $OPEN $OPEN3 $SW1 {xschem undo} $W $S] \
    {places 3 front .x1.drw t2.sch level 0 sheets {tb.sch:0:1:{}:0 t2.sch:1:1:{}:0 t3.sch:0:1:{}:0}} $t2w

  # ── the same under the Cadence key set, with a key that set binds on the canvas itself ──
  road KC 0 {the Cadence key set (`src/cadence_style_rc`), three separate windows, the pointer on no canvas, THE KEY `0` (which that set binds on the canvas itself: unhighlight all) TYPED IN THE SECOND WINDOW: the window's line stands before the key's own} \
    "source {[file join $repo src cadence_style_rc]}\nupdate\nopen2\nkey_in .x1.drw 0\nrep \"key \[front\]\"" \
    [list $OPEN $OPEN3 $SW1 {xschem unhilight_all} $W $S] \
    {places 3 front .x1.drw t2.sch level 0 sheets {tb.sch:0:1:{}:0 t2.sch:1:1:{}:0 t3.sch:0:1:{}:0}} $t2w

  # ── a menu of another window posted ──
  road M 0 {three separate windows, THE MAIN WINDOW'S File MENU POSTED (and taken down)} \
    "open2\nmenu_post .drw\nrep \"menu \[front\]\"" \
    [list $OPEN $OPEN3 $SW0 $W $S] \
    {places 3 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:0:1:{}:0 t3.sch:0:1:{}:0}} $tbw

  # ── an entry of another window's menu picked by keys ──
  road MK 0 {three separate windows, a wire in the second and one in the main window, then THE SECOND WINDOW'S Edit MENU POSTED AND ITS ENTRY `Undo` PICKED BY KEYS (Down, Return) while the main window is in front: the second window's wire is taken back, and the second window's line stands before the undo's} \
    "open2\nenter .x1.drw\nciw_type {xschem wire 0 300 100 300}\nenter .drw\nciw_type {xschem wire 0 300 100 300}\nrep \"picked {\[menu_keys .x1.menubar.edit Undo\]} \[front\]\"" \
    [list $OPEN $OPEN3 $SW1 {xschem wire 0 300 100 300} $SW0 {xschem wire 0 300 100 300} $SW1 {xschem undo} $W $S] \
    {places 3 front .x1.drw t2.sch level 0 sheets {tb.sch:1:1:{}:1 t2.sch:1:1:{}:0 t3.sch:0:1:{}:0}} $t2w

  # ── the close of the window in front ──
  set CLOSE "rep \"close \[menu_pick .x1.menubar.file {Close schematic}\] \[front\]\""
  road C 0 {three separate windows, an Enter through the second window's canvas and File > `Close schematic` there (the main window is in front after it)} \
    "open2\nenter .x1.drw\n$CLOSE" \
    [list $OPEN $OPEN3 $SW1 {xschem new_schematic destroy .x1.drw} $W $S] \
    {places 2 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t3.sch:0:1:{}:0}} $tbw
  road CS 0 {three separate windows, THE SECOND WINDOW BROUGHT IN FRONT BY A SCRIPT'S SWITCH (which writes no line) and File > `Close schematic` there} \
    "open2\nxschem new_schematic switch .x1.drw\nupdate\n$CLOSE" \
    [list $OPEN $OPEN3 $SW1 {xschem new_schematic destroy .x1.drw} $W $S] \
    {places 2 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t3.sch:0:1:{}:0}} $tbw

  # ── a guard: the close button of a window that is not in front ──
  road N 0 {three separate windows (the third in front), THE CLOSE BUTTON OF THE SECOND WINDOW, which is not in front: the third stays in front and no window's line is written} \
    "open2\nuplevel #0 \[wm protocol .x1 WM_DELETE_WINDOW\]\nupdate\nrep \"closed \[front\]\"" \
    [list $OPEN $OPEN3 {xschem new_schematic destroy .x1.drw} $W $S] \
    {places 2 front .x2.drw t3.sch level 0 sheets {tb.sch:0:1:{}:0 t3.sch:1:1:{}:0}} $t3w

  # ── a guard: the close button of a window one level down that is not in front ──
  road NU 0 {three separate windows, the second one level down in a block of its bench, the third made last and in front, THE CLOSE BUTTON OF THE SECOND WINDOW, which is not in front: the third stays in front, and the log holds the close alone (no way up, no window's line)} \
    "set ::formfile \$tbb\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\nciw_type {xschem descend -inst x1}\nrep \"down \[front\] \[xschem get currsch\]\"\nset ::formfile \$t3\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nplace\nrep \"open: \[front\] under {\[under\]}\"\nuplevel #0 \[wm protocol .x1 WM_DELETE_WINDOW\]\nupdate\nrep \"closed \[front\]\"" \
    [list {xschem load_new_window {tbb.sch}} {xschem descend -inst x1} $OPEN3 {xschem new_schematic destroy .x1.drw} $W $S] \
    {places 2 front .x2.drw t3.sch level 0 sheets {tb.sch:0:1:{}:0 t3.sch:1:1:{}:0}} $t3w

  # ── a window one level down, closed after a script's switch: its line stands before the way up ──
  road U 0 {three separate windows, the second one level down in a block of its bench, the third made last, THE SECOND BROUGHT IN FRONT BY A SCRIPT'S SWITCH and closed with the close key's command (a way up, then the close)} \
    "set ::formfile \$tbb\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\nciw_type {xschem descend -inst x1}\nrep \"down \[front\] \[xschem get currsch\]\"\nset ::formfile \$t3\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nplace\nrep \"open: \[front\] under {\[under\]}\"\nxschem new_schematic switch .x1.drw\nupdate\nclose_schematic_window key\nupdate\nrep \"closed \[front\]\"" \
    [list {xschem load_new_window {tbb.sch}} {xschem descend -inst x1} $OPEN3 {xschem new_schematic switch .x1.drw blk.sch} {xschem go_back 0} {xschem new_schematic destroy .x1.drw} $W $S] \
    {places 2 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t3.sch:0:1:{}:0}} $tbw

  # ── one key further in the window the hand brought in front: a click on its device, Delete, undo, redo ──
  set KEYS "proc at {c x y} { set z \[xschem get zoom\] ; return \[list \[expr {int(round((\$x + \[xschem get xorigin\]) / \$z))}\] \[expr {int(round((\$y + \[xschem get yorigin\]) / \$z))}\]\] }\n"
  append KEYS "proc click {c x y} { lassign \[at \$c \$x \$y\] sx sy ; event generate \$c <ButtonPress-1> -x \$sx -y \$sy -when now ; event generate \$c <ButtonRelease-1> -x \$sx -y \$sy -when now ; update }\n"
  append KEYS "proc key {c sym {st 0}} { lassign \[at \$c 200 0\] sx sy ; xschem callback \$c 2 \$sx \$sy \$sym 0 0 \$st ; xschem callback \$c 3 \$sx \$sy \$sym 0 0 \$st ; update }\n"
  append KEYS "proc devs {} { set o {} ; set f \[front\] ; foreach {w n} \[xschem tab_list\] { xschem new_schematic switch \$w ; lappend o \[file tail \$n\]:\[xschem get instances\]:{\[xschem selected_set\]} } ; xschem new_schematic switch \$f ; return \$o }\n"
  fixture q
  set r [child q a 0 1 "${KEYS}open2\nenter .x1.drw\nclick .x1.drw 200 0\nrep \"click \[devs\]\"\nkey .x1.drw 65535\nrep \"delete \[devs\]\"\nkey .x1.drw 117\nrep \"undo \[devs\]\"\nkey .x1.drw 85 1\nrep \"redo \[devs\]\"\n$::SESS"]
  set ql [lmap l [loglines q a] {expr {[string match {xschem select_at *} $l] ? {xschem select_at} : $l}}]
  set qend {places 3 front .x1.drw t2.sch level 0 sheets {tb.sch:0:1:{}:0 t2.sch:1:0:{}:0 t3.sch:0:1:{}:0}}
  set qdisk {tb:0:1 t2:1:0 t3:0:1 tbb:0:2 blk:0:1}
  check "O2313-Qa ONE KEY FURTHER, THE SESSION: an Enter through the second window's canvas, a click on its device (R2 is what is selected, in that window alone), the Delete key (R2 is gone, the other windows' devices are there), `u` (R2 is back), the redo key (gone again), a wire and a save: the log holds the window's line before the click's (status; the report from the click on; the log's lines, the click's place left out; the files on the disk)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 end] $ql [disk q]] \
    [list 0 [list {click tb.sch:1:{} t2.sch:1:{{R2}} t3.sch:1:{}} {delete tb.sch:1:{} t2.sch:0:{} t3.sch:1:{}} {undo tb.sch:1:{} t2.sch:1:{} t3.sch:1:{}} {redo tb.sch:1:{} t2.sch:0:{} t3.sch:1:{}} "session $qend"] \
      [list $OPEN $OPEN3 $SW1 {xschem select_at} {xschem delete} {xschem undo} {xschem redo} $W $S] $qdisk]
  set lf [logfile q a]
  fixture q
  set r2 [child q b 0 1 $::AGAIN $lf]
  check "O2313-Qb THAT LOG GIVEN AGAIN in a fresh xschem deletes the SECOND window's device and no other, and ends as the session ended (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk q]] [list 0 [list "door 1 $qend"] $qdisk]

  # ── a command that waits while the hand works in another window ──
  # a command that WAITS in an event loop of its own (`xschem simulate`, begun in the second
  # window; the simulator's wait is stood in for) while the hand works in both windows by
  # turns, by clicks and keys alone: it goes one level down in the second window meanwhile,
  # so that window's later line must name the sheet it shows then, not the one it showed
  # when the waiting command began. A guard of the note alone: the stand-in puts up no mark
  # of a wait, and with the product's own foreground wait the hand's clicks and keys in
  # another window are not carried out
  set WTSIM "catch {rename ::simulate {}}\nproc ::simulate {args} { catch {inside_the_wait} }\nset ::netlist_dir \[file join \$d sim\]\n"
  set WT "${KEYS}${WTSIM}set ::formfile \$tbb\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\nplace\nenter .x1.drw\nciw_type {xschem select instance x1}\nrep \"begin \[front\] {\[xschem selected_set\]}\"\nproc inside_the_wait {} {\n enter .drw ; click .drw 200 0 ; rep \"main \[front\] {\[xschem selected_set\]}\"\n enter .x1.drw ; key .x1.drw 101 ; rep \"down \[front\] \[file tail \[xschem get schname\]\] \[xschem get currsch\]\"\n enter .drw ; key .drw 65535 ; rep \"main \[front\] \[xschem get instances\]\"\n enter .x1.drw ; click .x1.drw 100 0 ; rep \"block \[front\] {\[xschem selected_set\]}\" ; key .x1.drw 65535 ; rep \"block \[xschem get instances\]\"\n}\nxschem simulate\nupdate\nrep \"after \[front\]\"\nrep \"session \[ends\]\"\nleave"
  set wtend {places 2 front .x1.drw blk.sch level 1 sheets {tb.sch:0:0:{}:1 blk.sch:0:0:{}:1}}
  set wtdisk $clean
  fixture wt
  set r [child wt a 0 1 $WT]
  set wl [lmap l [loglines wt a] {expr {[string match {xschem select_at *} $l] ? {xschem select_at} : $l}}]
  check "O2313-WTa THE HAND WORKS IN TWO WINDOWS WHILE A COMMAND WAITS, THE SESSION: a bench with a block in the second window, the block selected there by a typed line, `xschem simulate` there (the simulator's wait stood in for), and inside its wait: a click on the main window's device, the key `e` in the second window (one level down, into the block), the Delete key in the main window, a click on the block's device and the Delete key in the second window: each window's line names the sheet the window shows as the click or the key arrives, the second window's last one the block's sheet (status; the report; the log's lines, the clicks' places left out; the files on the disk)" \
    [list [lindex $r 0] [lindex $r 1] $wl [disk wt]] \
    [list 0 [list {begin .x1.drw {{x1}}} {main .drw {{R1}}} {down .x1.drw blk.sch 1} {main .drw 0} {block .x1.drw {{R1}}} {block 0} {after .x1.drw} "session $wtend"] [list {xschem load_new_window {tbb.sch}} {xschem select instance x1} $SW0 {xschem select_at} $SWB {xschem descend -inst x1} $SW0 {xschem delete} {xschem new_schematic switch .x1.drw blk.sch} {xschem select_at} {xschem delete}] $wtdisk]
  set lf [logfile wt a]
  fixture wt
  set r2 [child wt b 0 1 "${WTSIM}$::AGAIN" $lf]
  check "O2313-WTb THAT LOG GIVEN AGAIN in a fresh xschem does not stop at the second window's last line and ends as the session ended: one level down in the second window, the block's sheet without its device, the main window's sheet without its own; no file written (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk wt]] [list 0 [list "door 1 $wtend"] $wtdisk]

  # ── the key `q` in the window the hand brought in front: its form answered OK ──
  # (the form is stood in for: it answers `tag=XQ`, OK; a wire, whose form is the one-line one)
  set QF "proc qform {c} { rename ::text_line ::text_line_real_ ; proc ::text_line {args} { set ::tctx::retval {tag=XQ} ; set ::tctx::rcode {OK} ; return {} } ; set rc \[catch { key \$c 113 } e\] ; rename ::text_line {} ; rename ::text_line_real_ ::text_line ; return \$rc }\n"
  append QF "proc tags {} { set o {} ; set f \[front\] ; foreach {w n} \[xschem tab_list\] { xschem new_schematic switch \$w ; set t {} ; for {set i 0} {\$i < \[xschem get wires\]} {incr i} { lappend t \[xschem getprop wire \$i tag\] } ; lappend o \[file tail \$n\]:\$t } ; xschem new_schematic switch \$f ; return \$o }\n"
  proc tagged {pair} { set o {} ; foreach n {tb t2 t3} { lappend o $n:[regexp -all {tag=XQ} [rbin [file join $::scratch $pair files $n.sch]]] } ; return $o }
  fixture qf
  set r [child qf a 0 1 "${KEYS}${QF}open2\nenter .x1.drw\nciw_type {xschem wire 0 300 100 300}\nxschem zoom_full\nupdate\nclick .x1.drw 50 300\nrep \"click \[xschem get lastsel\]\"\nrep \"q \[qform .x1.drw\] \[tags\]\"\n$::SESS"]
  set ql [lmap l [loglines qf a] {expr {[string match {xschem select_at *} $l] ? {xschem select_at} : $l}}]
  set qfend {places 3 front .x1.drw t2.sch level 0 sheets {tb.sch:0:1:{}:0 t2.sch:2:1:{}:0 t3.sch:0:1:{}:0}}
  set qfdisk {tb:0:1 t2:2:1 t3:0:1 tbb:0:2 blk:0:1}
  check "O2313-QFa THE KEY `q`, THE SESSION: an Enter through the second window's canvas, a wire typed there, a click on that wire (one object is selected), the key `q` and its form answered OK with `tag=XQ` (the wire of that window has the tag, no other sheet has a wire), a wire and a save: the log holds the window's line before the first wire's (status; the report from the click on; the log's lines, the click's place left out; the files on the disk; the files that hold the tag)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 end] $ql [disk qf] [tagged qf]] \
    [list 0 [list {click 1} {q 0 tb.sch: t2.sch:XQ t3.sch:} "session $qfend"] \
      [list $OPEN $OPEN3 $SW1 {xschem wire 0 300 100 300} {xschem select_at} {xschem setprop wire 0 allprops tag=XQ} $W $S] $qfdisk {tb:0 t2:1 t3:0}]
  set lf [logfile qf a]
  fixture qf
  set r2 [child qf b 0 1 "${KEYS}${QF}set r \[replay_action_log_run \$from\]\nupdate\nrep \"door \$r \[ends\] \[tags\]\"\nleave" $lf]
  check "O2313-QFb THAT LOG GIVEN AGAIN in a fresh xschem writes the tag on the SECOND window's wire and on no other sheet, and ends as the session ended (status; the report; the files on the disk; the files that hold the tag)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk qf] [tagged qf]] [list 0 [list "door 1 $qfend tb.sch: {t2.sch:XQ {}} t3.sch:"] $qfdisk {tb:0 t2:1 t3:0}]

  # ── a copy carried from one window into another, and given up there with `u` ──
  fixture y
  set r [child y a 0 1 "${KEYS}ciw_type {xschem wire 0 300 100 300}\nopen2\nenter .x1.drw\nclick .x1.drw 200 0\nkey .x1.drw 99\nrep \"copy \[front\] \[expr {\[xschem get ui_state\] & 64}\]\"\nevent generate .x1.drw <Leave> -when now\nupdate\nenter .drw\nrep \"carried \[front\] \[devs\]\"\nlassign \[at .drw 300 100\] sx sy\nevent generate .drw <Motion> -x \$sx -y \$sy -when now\nupdate\nkey .drw 117\nrep \"given up \[front\] \[devs\]\"\n$::SESS"]
  set yl [lmap l [loglines y a] {expr {[string match {xschem select_at *} $l] ? {xschem select_at} : $l}}]
  set yend {places 3 front .drw tb.sch level 0 sheets {tb.sch:2:1:{}:0 t2.sch:0:1:{{R2}}:0 t3.sch:0:1:{}:0}}
  set ydisk {tb:2:1 t2:0:1 t3:0:1 tbb:0:2 blk:0:1}
  check "O2313-Ya A COPY CARRIED INTO ANOTHER WINDOW AND GIVEN UP THERE, THE SESSION: a wire in the main window, an Enter through the second window's canvas, a click on its device, the copy key, the pointer out of that window and into the main canvas (the copy is in hand there), `u` (the copy is given up; the main window's wire stays), a wire and a save: each window's line is in the log, and the main window's line is NOT taken for the line of the copy's start (the `u` writes no live `xschem undo`) (status; the report from the copy on; the log's lines, the click's place left out; the files on the disk)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 end] $yl [disk y]] \
    [list 0 [list {copy .x1.drw 64} {carried .drw tb.sch:2:{{R2}} t2.sch:1:{{R2}} t3.sch:1:{}} {given up .drw tb.sch:1:{} t2.sch:1:{{R2}} t3.sch:1:{}} "session $yend"] \
      [list {xschem wire 0 300 100 300} $OPEN $OPEN3 $SW1 {xschem select_at} $SW0 $W $S] $ydisk]
  set lf [logfile y a]
  fixture y
  set r2 [child y b 0 1 $::AGAIN $lf]
  check "O2313-Yb THAT LOG GIVEN AGAIN in a fresh xschem keeps the main window's first wire, as the session did, and ends as the session ended (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk y]] [list 0 [list "door 1 $yend"] $ydisk]

  # ── once before the work, none for a visit, none for a window that holds no sheet ──
  fixture p
  set r [child p a 0 1 "open2\nxschem new_schematic switch .x1.drw\nupdate\nrep \"script \[front\]\"\nenter .x1.drw\nevent generate .x2.drw <Expose> -when now\nupdate\nrep \"expose \[front\]\"\nciw_type {xschem wire 100 100 200 100}\ndict set ::wviewer::windows o2313 \[dict create win_path .x2.drw\]\nenter .x2.drw\nrep \"viewer \[front\]\"\nenter .x1.drw\nrep \"back \[front\]\"\nciw_type {xschem wire 100 200 200 200}\nenter .x2.drw\nenter .drw\nrep \"main \[front\]\"\nciw_type {xschem wire 100 300 200 300}\ndict unset ::wviewer::windows o2313\nrep \"session \[ends\]\"\nleave"]
  check "O2313-P ONCE BEFORE THE WORK: a script's switch to the second window, an Enter into the window in front, an Expose through another window (a visit) and a wire: the second window's line, once, before the wire; the pointer into the third window and back to the second and a wire: no line; through the third to the MAIN window and a wire: the main window's line (status; the report from the script's switch on; the log's lines)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 end] [loglines p a]] \
    [list 0 [list {script .x1.drw} {expose .x1.drw} {viewer .x2.drw} {back .x1.drw} {main .drw} {session places 3 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:1 t2.sch:2:1:{}:1 t3.sch:0:1:{}:0}}] \
      [list $OPEN $OPEN3 $SW1 $W {xschem wire 100 200 200 200} $SW0 {xschem wire 100 300 200 300}]]

  # ── a Quit with several windows ──
  set QT "catch {rename ::ask_save {}}\nproc ::ask_save {args} { rep \"asked \[front\] \[file tail \[xschem get schname\]\]\" ; return yes }\nopen2\nenter .x1.drw\nciw_type {xschem wire 0 300 100 300}\nenter .drw\nciw_type {xschem wire 0 400 100 400}\nenter .x2.drw\nrep \"quit from \[front\]\"\nmenu_pick .x2.menubar.file {Quit Xschem}\nrep \"the Quit came back \[front\]\"\nleave"
  fixture qt
  set r [child qt a 0 1 $QT]
  set qtdisk {tb:1:1 t2:1:1 t3:0:1 tbb:0:2 blk:0:1}
  check "O2313-QTa A QUIT WITH THREE WINDOWS, THE SESSION: a wire in the second window, one in the main window, the pointer into the third (no work there), File > `Quit Xschem` in the third window's menu, each question answered Yes: the questions come in the order they came before this issue, each window's wire is saved into its own file, and the log's lines are these (status; the report from the Quit on; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 1 end] [loglines qt a] [disk qt]] \
    [list 0 [list {quit from .x2.drw} {asked .drw tb.sch} {asked .x1.drw t2.sch}] \
      [list $OPEN $OPEN3 $SW1 {xschem wire 0 300 100 300} $SW0 {xschem wire 0 400 100 400} $SW0 $S $SW1 $S {xschem exit closewindow force}] $qtdisk]
  set lf [logfile qt a]
  fixture qt
  set r2 [child qt b 0 1 $::AGAIN $lf]
  check "O2313-QTb THAT LOG GIVEN AGAIN in a fresh xschem ends that xschem as the session ended, with each wire saved into its own file (status; the report: none, the Quit's line ends the xschem; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk qt]] [list 0 {} $qtdisk]

  # ── the tabs on: the lines as they were ──
  fixture t
  set r [child t a 1 1 "open2\nrep \"tabs \[lsort \[winfo children .tabs\]\]\"\n.tabs.x1 invoke\nupdate\nenter .drw\nfocusin .drw\nkey_in .drw\nmenu_post .drw\nrep \"hand \[front\]\"\nciw_type {xschem wire 100 200 200 200}\n.tabs.x0 invoke\nupdate\nxschem new_schematic switch .x2.drw\nupdate\nrep \"close \[menu_pick .menubar.file {Close schematic}\] \[front\]\"\n$::SESS"]
  check "O2313-T THE TABS ON, THE LINES AS THEY WERE: three tabs, a click on the second tab, then the doors of this issue on the main canvas (an Enter, the keyboard focus, a key, the File menu posted), a wire, a click on the first tab, a script's switch to the third and File > `Close schematic`, a wire and a save: every line is a line the tabs wrote before this issue, and no door of this issue adds one (status; the report from the hand's doors on; the log's lines)" \
    [list [lindex $r 0] [lrange [lindex $r 1] 2 end] [loglines t a]] \
    [list 0 [list {hand .x1.drw} {close 1 .drw} {session places 2 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:1:1:{}:1}}] \
      [list $OPEN $OPEN3 $SW1 {xschem wire 100 200 200 200} $SW0 $SW2 {xschem new_schematic destroy .x2.drw} $W $S]]

  # ── the tabs on and one tab detached to a window ──
  fixture d
  set r [child d a 1 1 "set ::formfile \$t2\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\ntab_ctx_cmd .tabs.x1 detach\nupdate\nplace\nrep \"detached \[front\] top {\[xschem get top_path\]} under {\[under\]}\"\nxschem new_schematic switch .drw\nupdate\nenter .x1.drw\nrep \"enter \[front\]\"\nciw_type {xschem wire 100 200 200 200}\nciw_type {xschem save}\nenter .drw\nrep \"main \[front\]\"\n$::SESS"]
  set dend {places 2 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t2.sch:1:1:{}:0}}
  set ddisk {tb:1:1 t2:1:1 t3:0:1 tbb:0:2 blk:0:1}
  check "O2313-Da THE TABS ON AND ONE TAB DETACHED TO A WINDOW, THE SESSION: an Enter through the detached window's canvas, a wire and a save there, an Enter through the main canvas, a wire and a save: each save is its own window's; the log holds no line before the work in the detached window (the log has it in front since its detach) and the main window's line before the work there (status; the report's last line; the log's lines; the files on the disk)" \
    [list [lindex $r 0] [last $r] [loglines d a] [disk d]] \
    [list 0 "session $dend" [list $OPEN {xschem new_schematic detach .x1.drw} {xschem wire 100 200 200 200} $S $SW0 $W $S] $ddisk]
  set lf [logfile d a]
  fixture d
  set r2 [child d b 1 1 $::AGAIN $lf]
  check "O2313-Db THAT LOG GIVEN AGAIN in a fresh xschem ends as the session ended: each sheet with its own wire, each file written once (status; the report; the files on the disk)" \
    [list [lindex $r2 0] [lindex $r2 1] [disk d]] [list 0 [list "door 1 $dend"] $ddisk]

  # ── the tabs on, the detached window closed while it is in front ──
  # the door that opens the third sheet is used in the main window while the log has the
  # detached window in front: the main window's line stands before the door's own
  road DC 1 {the tabs on and two tabs detached to windows (the second by the File menu's door after an Enter through the main canvas: the main window's line stands before that door's line), a script's switch to the first detached window and File > `Close schematic` there (the main window is in front after it)} \
    "set ::formfile \$t2\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\ntab_ctx_cmd .tabs.x1 detach\nupdate\nplace\nenter .drw\nset ::formfile \$t3\nmenu_pick .menubar.file {Open in new window}\nset ::formfile {}\nupdate\ntab_ctx_cmd .tabs.x2 detach\nupdate\nplace\nrep \"detached \[front\]\"\nxschem new_schematic switch .x1.drw\nupdate\n$CLOSE" \
    [list $OPEN {xschem new_schematic detach .x1.drw} $SW0 $OPEN3 {xschem new_schematic detach .x2.drw} $SW1 {xschem new_schematic destroy .x1.drw} $W $S] \
    {places 2 front .drw tb.sch level 0 sheets {tb.sch:1:1:{}:0 t3.sch:0:1:{}:0}} $tbw
}
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::scratch $tag tmp] *] { lappend left $tag/[file tail $p] } }
if {!$GUI && ![llength $::children]} {
  puts "skip: O2313-Z no second xschem was started (no display)"
} else {
  check "O2313-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
    [list $left [expr {[llength $::children] > 0}]] [list {} 1]
}

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
