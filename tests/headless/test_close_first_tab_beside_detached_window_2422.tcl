# test_close_first_tab_beside_detached_window_2422.tcl -- issue 2422: the close of the main
# window's first tab leaves a tab that was detached into its own window where it is.
#
# The close took the first other sheet of the session into the main window and removed the
# place that sheet had. With a tab detached that place was a window of its own: the window
# went and its sheet came back as the main window's first tab. Now a tab of the main window
# is taken, whatever stands before it, and with no other tab left there the first tab is
# cleared where it stands, as the one tab of the session is: no window goes, and xschem
# does not end (swappable_tab, first_swappable_ctx(), src/xinit.c; the `exit` branch,
# src/scheduler.c; one_tab_stands and main_window_close, src/xschem.tcl).
#
# Every row is a SECOND XSCHEM with real windows, on this suite's display. A row reads the
# sheet of every place, the window ids of the separate windows and their places on the
# screen before and after the close, then draws a wire in the main window and in a separate
# window and reads that each went where it was drawn.
#   F W B T X   the doors: File > `Close schematic`, Ctrl-w, the main window's close button,
#               the tab menu's `Close tab`, a typed `xschem exit`
#     1  a.sch in front, b.sch detached (edited), c.sch the other tab
#     2  the same, two windows detached and c.sch between them
#     3  a.sch the only tab left, two windows detached (one edited)
#   F W B  a.sch edited too: 4 answered with the discard, 5 answered Cancel (another tab left),
#          6 and 7 the same with no other tab left
#   E1     `xschem exit closewindow` with windows detached and no other tab does not end xschem
#   E2     with the windows gone the close button ends xschem, as it did
#   B8     the close button with the detached window the current one
#   N1     a guard: no window detached, the next tab's sheet comes in front, as it did
#   P1     a window opened as a window (`load_new_window -window`) stays too
#   R      the session's log, given again, ends where the session ended (another tab left; none left)
source [file join [file dirname [info script]] scratch.tcl]
if {[catch {winfo exists .}]} { puts "RESULT: SKIP (needs Tk/X; real separate windows)"; flush stdout; exit 0 }

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set repo [file normalize [file join [file dirname [info script]] .. ..]]
set scratch [file normalize [test_scratch close_first_tab_2422]]
catch {test_sim_registry_isolate}
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

set FX [file join $scratch fx] ; file mkdir $FX
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
foreach n {a b c d} { wfile [file join $FX $n.sch] "$head\nN 0 0 100 0 {lab=$n}" }

set PRE {
set d {@DIR@} ; set fx {@FX@} ; set from {@FROM@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
# the boxes: the engine's question (a message box) and `save file?`, counted and answered
set ::mboxes 0 ; set ::manswer ok
catch {rename ::tk_messageBox ::tk_messageBox_child}
proc ::tk_messageBox {args} { incr ::mboxes ; return $::manswer }
set ::sboxes 0 ; set ::sanswer no
catch {rename ::ask_save ::ask_save_child}
proc ::ask_save {args} { incr ::sboxes ; return $::sanswer }
proc menu_pick {menu label} {
  set last [$menu index end]
  for {set k 0} {$k <= $last} {incr k} {
    if {![catch {$menu entrycget $k -label} l] && $l eq $label} { $menu invoke $k ; update ; return 1 }
  }
  error "no entry $label in $menu"
}
proc go {w} { xschem new_schematic switch $w ; update }
proc open_in_tab {n} { xschem load_new_window [file join $::fx $n.sch] ; update ; return [xschem get current_win_path] }
proc detach {w} { xschem new_schematic detach $w ; xschem log_action "xschem new_schematic detach $w" ; update }
proc shown {n} { set n [file tail $n] ; if {[string match untitled* $n]} { set n untitled } ; return $n }
# every place: its sheet, its wires, `*` where it holds an unsaved edit; the main window first
# (the place it shows, its tabs' buttons), then the separate windows by sheet
proc st {} {
  set cur [xschem get current_win_path] ; set main {} ; set wins {}
  foreach {w n} [xschem tab_list] {
    xschem new_schematic switch $w {} 0
    set e "[shown $n]:[xschem get wires][expr {[xschem get modified] ? {*} : {}}]"
    if {[xschem get top_path] ne {}} {
      if {![winfo exists $w] || [xschem get drawwindowid] != [winfo id $w]} { append e !dead }
      lappend wins $e
    } else {
      if {[xschem get drawwindowid] != [winfo id .drw]} { append e !dead }
      lappend main $e
    }
  }
  xschem new_schematic switch $cur {} 0
  set f [xschem get drw_front_win]
  foreach {w n} [xschem tab_list] { if {$w eq $f} { set f [shown $n] } }
  set nb 0 ; foreach b [winfo children .tabs] { if {[regexp {^\.tabs\.x\d+$} $b] && [winfo manager $b] ne {}} { incr nb } }
  return "front $f tabs [lsort $main] buttons $nb windows [lsort $wins] boxes $::mboxes/$::sboxes"
}
# the separate windows themselves: path, X id of the drawing area, size and place
proc wid {} {
  set o {}
  foreach t [lsort [winfo children .]] {
    if {[regexp {^\.x\d+$} $t] && [winfo exists $t.drw]} { lappend o [list $t [winfo id $t.drw] [wm geometry $t] [wm state $t]] }
  }
  return $o
}
proc door {k} {
  switch -- $k {
    F { menu_pick .menubar.file {Close schematic} }
    W { close_schematic_window }
    B { eval [wm protocol . WM_DELETE_WINDOW] }
    T { tab_ctx_cmd .tabs.x0 close }
    X { xschem exit }
  }
  update
}
# a line typed into the Command window, which the session log keeps (a line of this script it does not)
proc ciw_type {cmd} {
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
  set e .ciw.c.e ; set ::cli_opt_pipe 0
  catch {raise .ciw} ; focus -force $e ; update
  $e delete 1.0 end ; $e insert end $cmd
  set n [llength $::ciw_history]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  if {[llength $::ciw_history] == $n} { ciw_exec }
}
# one wire where the main window stands, one in a separate window
proc next_action {} {
  go [xschem get drw_front_win] ; xschem wire 0 200 100 200
  foreach {w n} [xschem tab_list] { if {[winfo exists [file rootname $w]] && $w ne {.drw}} { go $w ; xschem wire 0 300 100 300 ; break } }
  go [xschem get drw_front_win]
}
proc leave {} {
  foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
  catch { xschem new_schematic switch .drw }
  exit 0
}
xschem load [file join $fx a.sch] ; update
}
proc child {tag log body {from {}}} {
  set dir [file join $::scratch $tag]
  if {[file exists $dir]} { error "child: tag `$tag` used twice" }
  file mkdir $dir
  wfile [file join $dir child.tcl] "[string map [list @DIR@ $dir @FX@ $::FX @FROM@ $from] $::PRE]\n$body"
  set cmd [list exec timeout 60 [info nameofexecutable] --pipe -q]
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}

set MK(1) {
  set wb [open_in_tab b] ; xschem wire 0 100 100 100 ; open_in_tab c ; detach $wb ; go .drw
}
set MK(2) {
  set wb [open_in_tab b] ; xschem wire 0 100 100 100 ; open_in_tab c ; set wd [open_in_tab d] ; detach $wb ; detach $wd ; go .drw
}
set MK(3) {
  set wb [open_in_tab b] ; xschem wire 0 100 100 100 ; set wd [open_in_tab d] ; detach $wb ; detach $wd ; go .drw
}
set ACT {
  set w0 [wid] ; door @K@ ; rep [st] ; rep "same windows [expr {[wid] eq $w0 && [llength $w0] > 0}]" ; next_action ; rep [st] ; leave
}
proc row {name tag mk before door exp exp2} {
  set r [child $tag 0 "$::MK($mk)\n$before\n[string map [list @K@ $door] $::ACT]"]
  check $name $r [list 0 [list $exp {same windows 1} $exp2]]
}
foreach {k doorname} {F {File > Close schematic} W Ctrl-w B {the main window's close button} T {the tab menu's Close tab} X {a typed xschem exit}} {
  row "${k}1 $doorname, a tab detached: its window stays with its unsaved edit, the main window shows its other tab" ${k}1 1 {} $k \
    {front c.sch tabs c.sch:1 buttons 1 windows b.sch:2* boxes 0/0} \
    {front c.sch tabs c.sch:2* buttons 1 windows b.sch:3* boxes 0/0}
  row "${k}2 $doorname, two tabs detached: both windows stay" ${k}2 2 {} $k \
    {front c.sch tabs c.sch:1 buttons 1 windows b.sch:2* d.sch:1 boxes 0/0} \
    {front c.sch tabs c.sch:2* buttons 1 windows b.sch:3* d.sch:1 boxes 0/0}
  row "${k}3 $doorname, no other tab in the main window: an empty sheet there, both windows stay, xschem goes on" ${k}3 3 {} $k \
    {front untitled tabs untitled:0 buttons 1 windows b.sch:2* d.sch:1 boxes 0/0} \
    {front untitled tabs untitled:1* buttons 1 windows b.sch:3* d.sch:1 boxes 0/0}
}
set EDIT {xschem wire 0 400 100 400}
foreach {k box} {F 1/0 W 0/1 B 0/1} {
  row "${k}4 the closed tab is edited, the question answered with the discard: the window stays" ${k}4 1 $EDIT $k \
    "front c.sch tabs c.sch:1 buttons 1 windows b.sch:2* boxes $box" \
    "front c.sch tabs c.sch:2* buttons 1 windows b.sch:3* boxes $box"
  row "${k}5 answered Cancel: every sheet and window is as it was" ${k}5 1 "$EDIT ; set ::manswer cancel ; set ::sanswer {}" $k \
    "front a.sch tabs a.sch:2* c.sch:1 buttons 2 windows b.sch:2* boxes $box" \
    "front a.sch tabs a.sch:3* c.sch:1 buttons 2 windows b.sch:3* boxes $box"
  row "${k}6 no other tab, the discard answered: an empty sheet, both windows stay" ${k}6 3 $EDIT $k \
    "front untitled tabs untitled:0 buttons 1 windows b.sch:2* d.sch:1 boxes $box" \
    "front untitled tabs untitled:1* buttons 1 windows b.sch:3* d.sch:1 boxes $box"
  row "${k}7 no other tab, answered Cancel: every sheet and window is as it was" ${k}7 3 "$EDIT ; set ::manswer cancel ; set ::sanswer {}" $k \
    "front a.sch tabs a.sch:2* buttons 1 windows b.sch:2* d.sch:1 boxes $box" \
    "front a.sch tabs a.sch:3* buttons 1 windows b.sch:3* d.sch:1 boxes $box"
}

check "E1 xschem exit closewindow with windows of their own open and no other tab: the main window is cleared, xschem goes on" \
  [child E1 0 "$MK(3)\nset w0 \[wid\] ; xschem exit closewindow ; update ; rep \[st\] ; rep \"same windows \[expr {\[wid\] eq \$w0}\]\" ; xschem exit closewindow ; update ; rep \[llength \[wid\]\] ; leave"] \
  [list 0 [list {front untitled tabs untitled:0 buttons 1 windows b.sch:2* d.sch:1 boxes 0/0} {same windows 1} 2]]
check "E1b the close button on that empty main window says why it stays" \
  [child E1b 0 "$MK(3)\ndoor B ; rep \[string match {*other windows are open*Quit Xschem*} \[xschem get statusmsg\]\] ; leave"] {0 1}
check "E1c that sentence is whole in the status line of a main window 1110 pixels wide, with the Cadence settings (the size at the start on a screen of 1366x768)" \
  [child E1c 0 "source [list [file join [file dirname [file normalize [info script]]] .. .. src cadence_style_rc]]\nwm geometry . 1110x650\n$MK(3)\ndoor B ; set l .statusbar.1 ; rep \[list \[string match {*Quit Xschem.} \[\$l cget -text\]\] \[expr {\[font measure \[\$l cget -font\] \[\$l cget -text\]\] <= \[winfo width \$l\] ? {whole} : \[list \[font measure \[\$l cget -font\] \[\$l cget -text\]\] in \[winfo width \$l\]\]}\] \[winfo width .\]\] ; leave"] {0 {{1 whole 1110}}}
check "E2 the windows closed, the close button ends xschem" \
  [child E2 0 "$MK(3)\ngo \$wb ; xschem set_modify 0 ; xschem new_schematic destroy \$wb ; xschem new_schematic destroy \$wd ; update ; go .drw ; rep \[st\] ; door B ; rep {still here} ; leave"] \
  [list 0 [list {front a.sch tabs a.sch:1 buttons 1 windows  boxes 0/0}]]
check "B8 the close button pressed while the detached window is the current one: the main window's tab closes, the window is current again" \
  [child B8 0 "$MK(1)\ngo \$wb ; set w0 \[wid\] ; door B ; rep \[st\] ; rep \"same windows \[expr {\[wid\] eq \$w0}\] current \[expr {\[xschem get current_win_path\] eq \$wb}\]\" ; leave"] \
  [list 0 [list {front c.sch tabs c.sch:1 buttons 1 windows b.sch:2* boxes 0/0} {same windows 1 current 1}]]
check "N1 no window detached: the other tab's sheet comes in front" \
  [child N1 0 "open_in_tab b ; go .drw ; door F ; rep \[st\] ; leave"] \
  [list 0 [list {front b.sch tabs b.sch:1 buttons 1 windows  boxes 0/0}]]
check "P1 a sheet opened as a window of its own stays there too" \
  [child P1 0 "xschem load_new_window -window \[file join \$fx b.sch\] ; update ; go .drw ; set w0 \[wid\] ; door W ; rep \[st\] ; rep \"same windows \[expr {\[wid\] eq \$w0 && \[llength \$w0\] == 1}\]\" ; leave"] \
  [list 0 [list {front untitled tabs untitled:0 buttons 1 windows b.sch:1 boxes 0/0} {same windows 1}]]

# the log given again: the session's end and the replay's are the same reading
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0] }
set END "set c \[xschem get current_win_path\] ; rep \"\$c \[xschem get wires\] \[st\]\" ; leave"
set LOGMK {
  ciw_type "xschem load_new_window $fx/b.sch" ; set wb [xschem get current_win_path]
  @MORE@
  ciw_type "xschem new_schematic detach $wb" ; .tabs.x0 invoke ; update
}
foreach {k more what} {
  1 {ciw_type "xschem load_new_window $fx/c.sch"} {another tab left}
  2 {} {no other tab left}
} {
  foreach door {F B} {
    set s [child R$k$door 1 "[string map [list @MORE@ $more] $LOGMK]\ndoor $door ; ciw_type {xschem wire 0 200 100 200} ; ciw_type {xschem wire 0 210 100 210}\n$END"]
    set g [child R${k}${door}g 0 "xschem load \$fx/a.sch\nset r \[replay_action_log_run \$from\] ; if {\$r ne {1}} { rep \"door \$r\" }\n$END" [logfile R$k$door]]
    set want [lindex {{} {.drw 3 front c.sch tabs c.sch:3* buttons 1 windows b.sch:1} {.drw 2 front untitled tabs untitled:2* buttons 1 windows b.sch:1}} $k]
    check "R$k$door the session ($what, door $door) ends with its window open" [list [lindex $s 0] [regsub { boxes .*} [lindex $s 1 0] {}]] [list 0 $want]
    check "R$k${door}g its log given again ends there too" [list [lindex $g 0] [regsub { boxes .*} [lindex $g 1 end] {}]] [list 0 $want]
  }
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
