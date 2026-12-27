## test_load_notice_keeps_its_window_2400.tcl -- issue 2400: a load that shows its notice goes on
## in the window it began in, not in the one the pointer went over while the notice stood.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_load_notice_keeps_its_window_2400
##
## WHAT WAS MET. Two schematic windows. A new window is made for a sheet that cannot be opened
## (a line of a session log given again after the sheet was moved; a typed line). The box
## `Unable to open file` comes up with no grab. On its way to OK the pointer goes over the first
## window's sheet: that window became the current one, and after OK the load went on there:
## the first window's drawing was cleared and its unsaved mark taken off, with no word. The
## next edit and a save then wrote the nearly empty sheet over the file. The same for every
## box of `alert_` (a notice, a Yes/No question): what the caller did after the answer was
## done to the window the pointer had gone to.
## NOW the window a load's notice is for, and the window any box of `alert_` is waited for in,
## is busy while the box stands: a busy window is not left.
##
## ROWS
## U0 the wait of a box is there. U1 one window, no pointer: a new tab for a sheet that cannot
##    be opened leaves the first sheet as it was (every arm; a control).
## W1 two windows, a real pointer onto the first window's sheet and a click there while the
##    notice stands: the new window stays the current one, the first window keeps every wire
##    and its unsaved mark. W1b the designer's next action there (a click, a wire, a save):
##    the file holds every wire. W2 the same through a log given again: the first window is
##    whole and the log's later lines are drawn in the new window. W4 a crossing that already
##    waits when the load begins (read by the load's own `update`).
## A1 a notice of `alert_` that is waited for: its caller goes on in the window it asked in;
##    A2 a Yes/No question; A3 a box nobody waits for leaves no count (a control); A4 a
##    window that is busy already is not marked a second time.
## W5 the close button of the window a load's notice is for, pressed while the notice
##    stands: the window is not closed from under its load.
## P1 the tab row's ` + ` pressed while a load's notice stands, then the pointer onto the other
##    sheet, then OK: no tab is made, one sentence names the notice, every window is whole;
##    P1b the next wire and save there, and the ` + ` with no notice; P2 the same with tabs
##    alone and a click on the first tab; P4 that click alone: the tab does not come in
##    front and the status line says why; P3 a script's `create_window` under the notice.
## L1 the load goes on in its own window when another one is current at the notice's end
##    (the refusal of a new tab taken out for the row).
## K1 a press and a key in a window that lies over the notice's box: the box comes up and
##    the status line says to answer the notice; motions add nothing. K2 a notice from a
##    timer while a move rides the pointer: the move stays in hand, the line says why.
## T1 tabs alone, the notice of a load for a NEW tab: the line stands after a press, after
##    motions and after a key. M1 the tab menu's entry that opens the other view, refused
##    under a notice, leaves the tab in front its netlist type. E1 a wait that raises
##    leaves no notice standing: the ` + ` makes its tab.
## C1 a sheet that CAN be opened, the pointer on the other sheet meanwhile; C3 tabs alone,
##    the pointer onto the sheet while the notice stands; C4 no window is left busy or
##    inside a walk (controls).
## G1 the load's own window is gone when its notice closes: nothing more is done, one
##    sentence says so, the window that is left is whole.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
  flush stdout
}
proc t_finish {} {
  global fail npass
  catch { destroy .alert }
  catch { foreach e [xschem windows] { catch { xschem new_schematic switch [lindex $e 0] ; xschem set semaphore 0 ; xschem set_modify 0 } } }
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
  } else {
    puts "RESULT: $fail FAILED ($npass passed)"
  }
  flush stdout
  exit [expr {$fail == 0 ? 0 : 1}]
}
set no_recent_files 1
set ::autosave_backup 0
set S [test_scratch load_notice_2400]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc ::store_geom {args} {}
proc have {p} { return [expr {[llength [info procs $p]] > 0}] }

# THE FIXTURE: three sheets in the suite's own folder, each with one wire in its file
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX ; file mkdir [file join $S logs]
foreach n {A B C} { set F$n [file join $FX sheet$n.sch] ; wfile [set F$n] "$head\nN 100 -100 200 -100 {lab=keep}" }
proc nof {k} { return [file join $::FX no_such_$k.sch] }
# how many notices stand (none before this issue's count was there)
proc standing {} { return [expr {[info exists ::notice_stands] ? $::notice_stands : 0}] }

proc cur {} { return [xschem get current_win_path] }
proc go {w} { if {[cur] ne $w} { xschem new_schematic switch $w } }
proc ctxs {} { set o {} ; foreach e [xschem windows] { lappend o [lindex $e 0] } ; return $o }
proc newest {before} {
  set o {}
  foreach e [xschem windows] { if {[lsearch -exact $before [lindex $e 0]] < 0} { set o [lindex $e 0] } }
  return $o
}
# a window's sheet as the window holds it: the count of its wires, its unsaved mark, its name
proc held {w} {
  if {$w eq {} || [lsearch -exact [ctxs] $w] < 0} { return {no window} }
  go $w
  return [list [xschem get wires] [xschem get modified] [file tail [xschem get schname]]]
}
# a file as the disk holds it: the count of its wires
proc onfile {f} {
  if {[catch {open $f r} fd]} { return "cannot read $f" }
  set n [regexp -all -line {^N } [read $fd]] ; close $fd
  return $n
}
# every window's count (0: not busy), read in the window itself; the current window is put back
proc counts {} { set c [cur] ; set o {} ; foreach w [ctxs] { catch {go $w} ; lappend o [xschem get semaphore] } ; catch {go $c} ; return $o }
proc closew {w} { catch { go $w ; xschem set_modify 0 ; xschem new_schematic destroy $w {} } ; catch {update} }
# a box of alert_ closed by its own button, with no pointer (a row with one window)
proc box_ok {{n 0}} {
  if {[info commands winfo] ne {} && [winfo exists .alert.b1]} { after 100 { catch {.alert.b1 invoke} } ; return }
  if {$n < 60} { after 100 [list box_ok [expr {$n + 1}]] }
}
# a log given again through the door's runner; its answer, or what it raised
proc rp {log} {
  set rc [catch {replay_action_log_run $log} r]
  return [expr {$rc ? "raised: $r" : $r}]
}

if {![info exists ::tabbed_interface] || !$::tabbed_interface} { set ::tabbed_interface 1 ; catch {setup_tabbed_interface} ; catch {update} }
xschem load $FA
catch {update}
set WA [cur]

# ── U: every arm ──
check "U0-2400 THE WAIT OF A BOX THAT MARKS ITS WINDOW IS THERE" [have alert_wait] 1

xschem wire 0 -200 100 -200 ; xschem wire 0 -210 100 -210
box_ok
set b [ctxs] ; catch { xschem new_schematic create {} [nof u1] } ; catch {update}
set WT [newest $b]
check "U1-2400 ONE WINDOW, NO POINTER: a new tab for a sheet that cannot be opened is empty and named after it, and the first sheet is as it was (the first sheet's wires, mark and name; the new tab's; no window is left busy; no notice is left standing)" \
  [list [held $WA] [held $WT] [counts] [standing]] [list {3 1 sheetA.sch} {0 0 no_such_u1.sch} {0 0} 0]
closew $WT ; go $WA

if {!$GUI} {
  puts "skip: W1-2400 W1b-2400 W2-2400 W4-2400 A1-2400 A2-2400 A3-2400 A4-2400 C1-2400 C3-2400 W5-2400 P1-2400 P1b-2400 P2-2400 P4-2400 P3-2400 L1-2400 K1-2400 K2-2400 T1-2400 M1-2400 E1-2400 C4-2400 G1-2400 two schematic windows, a real pointer and a box that is waited for: there is no display"
  t_finish
}

# ── the display: a second schematic window, a real pointer ──
set ptr0 [winfo pointerxy .]
set b [ctxs] ; xschem new_schematic create_window {} $FB ; update
set WB [newest $b]
set TB [winfo toplevel $WB]
proc lay {top geom} { wm geometry $top $geom ; update ; after 200 ; update }
lay . 820x300+20+0 ; lay $TB 820x300+20+420
raise . ; raise $TB ; update ; after 200 ; update
proc warp_to {X Y} {
  event generate . <Motion> -warp 1 -x [expr {$X - [winfo rootx .]}] -y [expr {$Y - [winfo rooty .]}]
  update
}
# a straight road in steps, as a hand moves it
proc walk_to {X Y} {
  lassign [winfo pointerxy .] x0 y0
  set n [expr {int(max(abs($X-$x0), abs($Y-$y0)) / 40) + 1}]
  for {set i 1} {$i <= $n} {incr i} { warp_to [expr {$x0 + ($X-$x0)*$i/$n}] [expr {$y0 + ($Y-$y0)*$i/$n}] }
  update ; after 40 ; update
}
proc under {} { set w {} ; catch {set w [winfo containing {*}[winfo pointerxy .]]} ; return $w }
proc centre {w} { return [list [expr {[winfo rootx $w] + [winfo width $w]/2}] [expr {[winfo rooty $w] + [winfo height $w]/2}]] }
proc click_here {w} {
  set x [expr {[winfo pointerx .] - [winfo rootx $w]}] ; set y [expr {[winfo pointery .] - [winfo rooty $w]}]
  event generate $w <ButtonPress-1> -x $x -y $y ; update
  event generate $w <ButtonRelease-1> -x $x -y $y ; update ; after 60 ; update
}
proc corner {} { warp_to [expr {[winfo screenwidth .] - 3}] [expr {[winfo screenheight .] - 3}] }
# into a window's drawing area (a pointer that rests there already leaves for the corner first).
# Each visit ends at a point of its own: two clicks made here on one point are a double click
# to Tk, whatever time lies between them, and a double click on an empty sheet opens a form.
set ::visit 0
proc into {cv} {
  lassign [centre $cv] x y
  if {[under] eq $cv} { corner }
  set ::visit [expr {($::visit + 1) % 9}]
  warp_to $x $y ; walk_to [expr {$x + 30 + 16 * $::visit}] $y
}
# THE HAND AT A BOX OF alert_, from a timer inside the wait of the box: once the box is in
# view, what is current and the count of that window; the pointer onto the sheet `cv` and
# what is current then; a click there and what is current then; then the box's own button.
# With no `cv` the pointer is left where it is.
proc hand_box {cv {btn .alert.b1} {n 0}} {
  if {[winfo exists $btn] && [winfo viewable $btn]} {
    set ::h(cur0) [cur] ; set ::h(sem) [xschem get semaphore]
    if {$cv ne {}} { into $cv }
    set ::h(cur1) [cur] ; set ::h(under) [under]
    if {$cv ne {}} { click_here $cv }
    set ::h(cur2) [cur]
    after 100 [list catch [list $btn invoke]]
    return
  }
  if {$n < 100} { after 100 [list hand_box $cv $btn [expr {$n + 1}]] } else { set ::h(cur1) {no box came} ; catch {destroy .alert} }
}
proc hand {args} { array unset ::h ; array set ::h {cur0 {} sem {} cur1 {} under {} cur2 {}} ; after 200 [list hand_box {*}$args] }
proc is {a b} { return [expr {$a ne {} && $a eq $b}] }
# how many windows are inside a walk (a load's notice makes its window one while it stands)
proc walks {} { set r ? ; catch {set r [xschem get walk_hold]} ; return $r }

# W1: the first window B holds three wires that are not saved; from B a new window is made for
# a sheet that cannot be opened; the pointer onto B's sheet and a click there while the notice stands
go $WB ; foreach y {-300 -310 -320} { xschem wire 0 $y 100 $y } ; update
corner
hand $WB
set b [ctxs] ; catch { xschem new_schematic create_window {} [nof w1] } ; update
set WN [newest $b]
check "W1-2400 A NEW WINDOW FOR A SHEET THAT CANNOT BE OPENED, THE POINTER ONTO THE FIRST WINDOW'S SHEET AND A CLICK THERE WHILE THE NOTICE STANDS: the new window stays the current one, and the first window keeps every wire and its unsaved mark (the pointer was on the first window's sheet; the new window current with the pointer there; after the click; the window's count was up; the first window's wires, mark, name; the new window's; no window is inside a walk when the notice has closed)" \
  [list [is $::h(under) $WB] [is $::h(cur1) $WN] [is $::h(cur2) $WN] [expr {$::h(sem) >= 1}] [held $WB] [held $WN] [walks]] [list 1 1 1 1 {4 1 sheetB.sch} {0 0 no_such_w1.sch} 0]
# the designer's next action in the first window: a click, one more wire, a save
corner ; into $WB ; click_here $WB
set c1 [cur]
catch { xschem wire 0 -330 100 -330 } ; catch { xschem save } ; update
check "W1b-2400 THE DESIGNER'S NEXT ACTION IN THE FIRST WINDOW (a click, one more wire, a save): the file holds every wire, nothing empty is written over it (the first window current after the click; its wires; the wires of its file)" \
  [list [is $c1 $WB] [lindex [held $WB] 0] [onfile $FB]] [list 1 5 5]
closew $WN ; go $WB

# W2: the same through a log given again
set log [file join $S logs w2.log]
wfile $log [join [list "xschem new_schematic switch $WB $FB" "xschem wire 0 -400 100 -400" "xschem new_schematic create_window {} [nof w2]" "xschem wire 0 -410 100 -410" "xschem wire 0 -420 100 -420"] \n]
set n0 [lindex [held $WB] 0]
corner
hand $WB
set b [ctxs]
set r [rp $log] ; update
set WN [newest $b]
check "W2-2400 THE SAME THROUGH A LOG GIVEN AGAIN: the first window is whole, and the log's lines after the one that made the window are drawn in the new window (the door's answer; the new window current with the pointer on the first sheet; the first window's wires, one more than before the log, and its mark; the new window's wires)" \
  [list $r [is $::h(cur1) $WN] [lrange [held $WB] 0 1] [lindex [held $WN] 0]] [list 1 1 [list [expr {$n0 + 1}] 1] 2]
closew $WN ; go $WB ; catch { xschem save } ; update

# W4: a crossing that already waits when the load begins: the pointer goes onto B's sheet and
# nothing reads the event before the line that makes the window (its own `update` reads it)
go $WB ; xschem wire 0 -500 100 -500 ; update
set preB [lrange [held $WB] 0 1] ; set preA [lrange [held $WA] 0 1]
go $WA ; corner
lassign [centre $WB] bx by
event generate . <Motion> -warp 1 -x [expr {$bx - [winfo rootx .]}] -y [expr {$by - [winfo rooty .]}]
hand {}
set b [ctxs] ; catch { xschem new_schematic create_window {} [nof w4] } ; update
set WN [newest $b]
check "W4-2400 A CROSSING THAT ALREADY WAITS WHEN THE LOAD BEGINS (the pointer went onto the other window's sheet, the load's own reading of events carries it out): that window keeps every wire and its unsaved mark, the new window is the one that is empty (the other window's wires and mark as before the row; the main window's; the new window's)" \
  [list [expr {[lrange [held $WB] 0 1] eq $preB}] [lindex $preB 1] [expr {[lrange [held $WA] 0 1] eq $preA}] [held $WN]] [list 1 1 1 {0 0 no_such_w4.sch}]
closew $WN ; go $WA

# A1: a notice of alert_ that is waited for, asked in the main window, the pointer onto B's sheet
corner
hand $WB
alert_ {a notice in the middle of an operation}
set c1 [cur]
check "A1-2400 A NOTICE OF alert_ THAT IS WAITED FOR: what follows it is done in the window it was asked in (the pointer was on the other window's sheet; the asking window current then, after a click there, and when the notice has closed; its count was up)" \
  [list [is $::h(under) $WB] [is $::h(cur1) $WA] [is $::h(cur2) $WA] [is $c1 $WA] [expr {$::h(sem) >= 1}]] [list 1 1 1 1 1]
go $WA
# A2: a Yes/No question
corner
hand $WB .alert.b1
set ans [alert_ {a question in the middle of an operation} {} 0 1]
set c1 [cur]
check "A2-2400 A YES/NO QUESTION OF alert_: the answer is Yes's, and what follows it is done in the window it was asked in (the answer; the asking window current with the pointer on the other sheet; when the question has closed)" \
  [list $ans [is $::h(cur1) $WA] [is $c1 $WA]] [list 1 1 1]
go $WA
# A3: a box nobody waits for
corner
alert_ {a notice nobody waits for} {} 1
set a3 [list [winfo exists .alert] [counts]]
catch { destroy .alert } ; update
check "A3-2400 A BOX NOBODY WAITS FOR LEAVES NO WINDOW BUSY (the box is up when alert_ has come back; every window's count)" $a3 [list 1 {0 0}]

# A4: a window that is busy already is not marked a second time
go $WA ; corner
set tok [xschem wait_mark]
hand {}
alert_ {a notice inside a command that holds its window}
set a4 [list $::h(sem) [xschem get semaphore]]
catch { xschem wait_unmark $tok }
check "A4-2400 A WINDOW THAT IS BUSY ALREADY IS NOT MARKED A SECOND TIME (the window's count with the notice up; when the notice has closed; when the command's own mark is off)" \
  [list {*}$a4 [xschem get semaphore]] [list 1 1 0]

# C1: a sheet that CAN be opened, the pointer onto the other window's sheet before the line
set preB [lrange [held $WB] 0 1] ; set preA [lrange [held $WA] 0 1]
go $WA ; corner
event generate . <Motion> -warp 1 -x [expr {$bx - [winfo rootx .]}] -y [expr {$by - [winfo rooty .]}]
set b [ctxs] ; catch { xschem new_schematic create_window {} $FC } ; update
set WN [newest $b]
check "C1-2400 A SHEET THAT CAN BE OPENED, THE POINTER ON THE OTHER WINDOW'S SHEET MEANWHILE, AS BEFORE: the new window shows its file, the other windows are as they were (the new window's wires, mark, name; the other window's wires and mark as before the row; the main window's)" \
  [list [held $WN] [expr {[lrange [held $WB] 0 1] eq $preB}] [expr {[lrange [held $WA] 0 1] eq $preA}]] [list {1 0 sheetC.sch} 1 1]
closew $WN ; go $WA

# C3: tabs alone: a new TAB for a sheet that cannot be opened, the pointer onto the sheet
set preA [lrange [held $WA] 0 1]
corner
hand .drw
set b [ctxs] ; catch { xschem new_schematic create {} [nof c3] } ; update
set WT [newest $b]
check "C3-2400 TABS ALONE, AS BEFORE: a new tab for a sheet that cannot be opened, the pointer onto the sheet while the notice stands: the first tab is as it was, the new tab is empty (the new tab current with the pointer on the sheet; the first tab's wires and mark as before the row; the new tab's)" \
  [list [is $::h(cur1) $WT] [expr {[lrange [held $WA] 0 1] eq $preA}] [held $WT]] [list 1 1 {0 0 no_such_c3.sch}]
closew $WT ; go $WA

# W5: the close button of the window a load's notice is for, pressed while the notice stands.
# The hand is a timer inside the notice's wait: the line the close button runs, then OK.
proc hand_close {{n 0}} {
  if {[winfo exists .alert.b1] && [winfo viewable .alert.b1]} {
    set wn [newest $::b5]
    catch { xschem new_schematic destroy $wn {} } ; catch {update}
    set ::h(there) [expr {$wn ne {} && [lsearch -exact [ctxs] $wn] >= 0}]
    after 100 [list catch [list .alert.b1 invoke]]
    return
  }
  if {$n < 100} { after 100 [list hand_close [expr {$n + 1}]] } else { set ::h(there) {no box came} ; catch {destroy .alert} }
}
set preB [lrange [held $WB] 0 1] ; set preA [lrange [held $WA] 0 1]
go $WB ; corner
array unset ::h ; set ::h(there) {}
set ::b5 [ctxs]
after 200 hand_close
catch { xschem new_schematic create_window {} [nof w5] } ; update
set WN [newest $::b5]
check "W5-2400 THE CLOSE BUTTON OF THE WINDOW A LOAD'S NOTICE IS FOR, PRESSED WHILE THE NOTICE STANDS: the window is not closed from under its load; after OK it is the empty one and the other windows are as they were (the window still there after the press; the new window's sheet; the other window's wires and mark as before the row; the main window's)" \
  [list $::h(there) [held $WN] [expr {[lrange [held $WB] 0 1] eq $preB}] [expr {[lrange [held $WA] 0 1] eq $preA}]] [list 1 {0 0 no_such_w5.sch} 1 1]
closew $WN ; go $WA

# ── while a notice stands: no new tab or window, and a key or a press says what to do ──
proc said {words} { set t {} ; catch {set t [.ciw.l.t get 1.0 end]} ; return [expr {[string first $words $t] >= 0}] }
proc line_of {w} { set top [winfo toplevel $w] ; set r {} ; catch {set r [[expr {$top eq {.} ? {} : $top}].statusbar.1 cget -text]} ; return [string trim $r] }
# the hand at a notice: a script carried out from a timer inside the notice's wait, then OK
proc hand_do {script {n 0}} {
  if {[winfo exists .alert.b1] && [winfo viewable .alert.b1]} {
    set ::h(rc) [catch {uplevel #0 $script} ::h(res)]
    after 100 [list catch [list .alert.b1 invoke]]
    return
  }
  if {$n < 100} { after 100 [list hand_do $script [expr {$n + 1}]] } else { set ::h(res) {no box came} ; catch {destroy .alert} }
}
proc hand2 {script} { array unset ::h ; array set ::h {rc {} res {} n0 {} n1 {} said {} line {} top {} ui {} ends {}} ; after 200 [list hand_do $script] }
set NOTE {Answer the notice first}
# the Command window, where a refusal's whole sentence is said; out of the way of the pointer
if {![winfo exists .ciw]} { catch {ciw_create} ; update }
catch { wm geometry .ciw +1000+760 ; lower .ciw } ; update

# P1: the tab row's ` + ` pressed while the load's notice stands, then the pointer onto the
# other window's sheet, then OK
go $WB ; xschem wire 0 -600 100 -600 ; update
set preB [lrange [held $WB] 0 1] ; set preA [lrange [held $WA] 0 1]
go $WB ; corner
hand2 { set ::h(n0) [llength [ctxs]] ; .tabs.add invoke ; update ; set ::h(n1) [llength [ctxs]] ; set ::h(said) [said $::NOTE] ; into $::WB }
set b [ctxs] ; catch { xschem new_schematic create_window {} [nof p1] } ; update
set WN {} ; foreach e [ctxs] { if {[lsearch -exact $b $e] < 0 && [lindex [held $e] 2] eq {no_such_p1.sch}} { set WN $e } }
check "P1-2400 THE TAB ROW'S + PRESSED WHILE A LOAD'S NOTICE STANDS, THEN THE POINTER ONTO THE OTHER WINDOW'S SHEET, THEN OK: no tab is made and one sentence names the notice; every window is whole, none is busy, none is inside a walk (no tab came of the press; the sentence was said; the other window's wires and mark as before; the main window's; the load's window; every window's count; the walks)" \
  [list [expr {$::h(n1) == $::h(n0)}] $::h(said) [expr {[lrange [held $WB] 0 1] eq $preB}] [expr {[lrange [held $WA] 0 1] eq $preA}] [held $WN] [lsort -unique [counts]] [walks]] [list 1 1 1 1 {0 0 no_such_p1.sch} 0 0]
# the designer's next action in the other window, and the ` + ` when no notice stands
corner ; into $WB ; click_here $WB
catch { xschem wire 0 -610 100 -610 } ; catch { xschem save } ; update
set nb [llength [ctxs]] ; go $WA ; .tabs.add invoke ; update ; set na [llength [ctxs]]
check "P1b-2400 THE DESIGNER'S NEXT WIRE AND SAVE THERE WRITE WHAT THEY SHOULD, AND WITH NO NOTICE THE + MAKES ITS TAB AS BEFORE (the wires of the other window's file, one more than the window held before the notice; a tab came of the press)" \
  [list [expr {[onfile $FB] == [lindex $preB 0] + 1}] [expr {$na == $nb + 1}]] [list 1 1]
foreach e [ctxs] { if {$e ni [list $WA $WB]} { closew $e } } ; go $WA

# P2: tabs alone: a new tab for a sheet that cannot be opened; the ` + `, then a click on the
# first tab, then OK
set preA [lrange [held $WA] 0 1]
go $WA ; corner
hand2 { set ::h(n0) [llength [ctxs]] ; .tabs.add invoke ; update ; set ::h(n1) [llength [ctxs]] ; .tabs.x0 invoke ; update ; set ::h(line) [line_of .drw] }
catch { xschem new_schematic create {} [nof p2] } ; update
check "P2-2400 TABS ALONE: THE + AND THEN A CLICK ON THE FIRST TAB WHILE THE NOTICE OF A NEW TAB STANDS, THEN OK: no tab is made, the first tab does not come in front and its sheet is whole (no tab came of the press; the status line names the notice; the first tab's wires and mark as before; every count; the walks)" \
  [list [expr {$::h(n1) == $::h(n0)}] [string match "$NOTE*" $::h(line)] [expr {[lrange [held $WA] 0 1] eq $preA}] [lsort -unique [counts]] [walks]] [list 1 1 1 0 0]
foreach e [ctxs] { if {$e ni [list $WA $WB]} { closew $e } } ; go $WA

# P4: tabs alone: ONE click on the first tab's button while the notice of a new tab stands
set preA [lrange [held $WA] 0 1]
go $WA ; corner
hand2 { set ::h(top) [cur] ; .tabs.x0 invoke ; update ; set ::h(n1) [cur] ; set ::h(line) [line_of .drw] }
catch { xschem new_schematic create {} [nof p4] } ; update
check "P4-2400 TABS ALONE: ONE CLICK ON THE FIRST TAB WHILE THE NOTICE OF A NEW TAB STANDS, THEN OK: the first tab does not come in front, the status line says to answer the notice, and its sheet is whole (the new tab still current after the click; the line; the first tab's wires and mark as before; every count; the walks)" \
  [list [is $::h(n1) $::h(top)] [string match "$NOTE*" $::h(line)] [expr {[lrange [held $WA] 0 1] eq $preA}] [lsort -unique [counts]] [walks]] [list 1 1 1 0 0]
foreach e [ctxs] { if {$e ni [list $WA $WB]} { closew $e } } ; go $WA

# P3: a script's `create_window` while the load's notice stands
set preB [lrange [held $WB] 0 1] ; set preA [lrange [held $WA] 0 1]
go $WB ; corner
hand2 { set ::h(n0) [llength [ctxs]] ; catch { xschem new_schematic create_window {} $::FC } ; update ; set ::h(n1) [llength [ctxs]] }
catch { xschem new_schematic create_window {} [nof p3] } ; update
check "P3-2400 A SCRIPT'S create_window WHILE A LOAD'S NOTICE STANDS: no window is made, and after OK every window is whole (no window came of the line; the other window's wires and mark as before; the main window's; every count)" \
  [list [expr {$::h(n1) == $::h(n0)}] [expr {[lrange [held $WB] 0 1] eq $preB}] [expr {[lrange [held $WA] 0 1] eq $preA}] [lsort -unique [counts]]] [list 1 1 1 0]
foreach e [ctxs] { if {$e ni [list $WA $WB]} { closew $e } } ; go $WA

# L1: THE LOAD ITSELF goes on in its own window only. The refusal of a new tab is taken out
# for this row (a door nobody knows yet): the ` + ` makes its tab under the notice, the
# pointer goes onto the other window's sheet, then OK
catch { rename notice_refuses_new notice_refuses_new_kept }
proc notice_refuses_new {} { return 0 }
set preB [lrange [held $WB] 0 1] ; set preA [lrange [held $WA] 0 1]
go $WB ; corner
hand2 { .tabs.add invoke ; update ; into $::WB }
set b [ctxs] ; catch { xschem new_schematic create_window {} [nof l1] } ; update
set c1 [cur] ; set WN {} ; foreach e [ctxs] { if {[lsearch -exact $b $e] < 0 && [lindex [held $e] 2] eq {no_such_l1.sch}} { set WN $e } }
check "L1-2400 ANOTHER WINDOW IS CURRENT WHEN A LOAD'S NOTICE CLOSES (a tab made under the notice, the pointer onto the other window's sheet): the load goes on in its own window, which is current again and the empty one; every other window is whole, none is busy, none inside a walk (the load's window current after it; its sheet; the other window's wires and mark as before; the main window's; every count; the walks)" \
  [list [is $c1 $WN] [held $WN] [expr {[lrange [held $WB] 0 1] eq $preB}] [expr {[lrange [held $WA] 0 1] eq $preA}] [lsort -unique [counts]] [walks]] [list 1 {0 0 no_such_l1.sch} 1 1 0 0]
rename notice_refuses_new {} ; catch { rename notice_refuses_new_kept notice_refuses_new }
foreach e [ctxs] { if {$e ni [list $WA $WB]} { closew $e } } ; go $WA

# K1: the other window lies over the notice's box; a press and a key on its sheet, then motions
set preB [lrange [held $WB] 0 1]
go $WB ; corner
hand2 {
  wm geometry $::TB 820x400+100+200 ; raise $::TB ; update ; after 200 ; update
  set ::h(n0) [wm stackorder .alert isabove $::TB]
  into $::WB ; click_here $::WB ; update ; after 200 ; update
  set ::h(n1) [wm stackorder .alert isabove $::TB] ; set ::h(line) [line_of $::WB]
  xschem callback $::WB 2 [expr {[winfo width $::WB]/2 + 60}] [expr {[winfo height $::WB]/2}] 119 0 0 0 ; update
  set ::h(ui) [xschem get ui_state]
  set e0 [.ciw.l.t index end]
  for {set i 0} {$i < 12} {incr i} { event generate $::WB <Motion> -x [expr {200 + 5 * $i}] -y 120 ; update }
  set ::h(ends) [list [expr {[.ciw.l.t index end] eq $e0}] [expr {[line_of $::WB] eq $::h(line)}]]
}
catch { xschem new_schematic create_window {} [nof k1] } ; update
check "K1-2400 THE OTHER WINDOW LIES OVER THE BOX OF A LOAD'S NOTICE; A PRESS AND A KEY ON ITS SHEET: the box comes up over it and that window's status line says to answer the notice, with the notice's first line; the key starts nothing; motions add no line anywhere; the line comes down with the notice (the box was under the window; it is above after the press; the line; no wire begun by the key; the Command window and the line as they were after the motions; the line when the notice has closed; the window's wires and mark as before)" \
  [list $::h(n0) $::h(n1) [string match "$NOTE: Unable to open file:*no_such_k1.sch*" $::h(line)] [expr {$::h(ui) & 1}] $::h(ends) [string match "$NOTE*" [line_of $WB]] [expr {[lrange [held $WB] 0 1] eq $preB}]] [list 0 1 1 0 {1 1} 0 1]
lay $TB 820x300+20+420
foreach e [ctxs] { if {$e ni [list $WA $WB]} { closew $e } } ; go $WA

# K2: a notice raised from a timer while a move rides the pointer in a window
go $WB ; xschem unselect_all ; xschem select_all ; update
corner ; into $WB
xschem callback $WB 2 [expr {[winfo width $WB]/2 + 30}] [expr {[winfo height $WB]/2}] 109 0 0 0 ; update
set u0 [xschem get ui_state]
hand2 { click_here $::WB ; update ; set ::h(ui) [xschem get ui_state] ; set ::h(line) [line_of $::WB] }
set ::k2 {} ; after 100 { set ::k2 [catch { alert_ {the run ended} }] }
vwait ::k2
check "K2-2400 A NOTICE RAISED FROM A TIMER WHILE A MOVE RIDES THE POINTER IN A WINDOW; A PRESS THERE: the move stays in hand and that window's status line says why nothing answers; the line comes down with the notice (a move was in hand; it is in hand after the press; the line; the line when the notice has closed)" \
  [list [expr {($u0 & 32) != 0}] [expr {($::h(ui) & 32) != 0}] [string match "$NOTE: the run ended*" $::h(line)] [string match "$NOTE*" [line_of $WB]]] [list 1 1 1 0]
catch { xschem abort_operation } ; catch { xschem unselect_all } ; update ; go $WA

# T1: tabs alone, the notice of a load for a NEW tab: a press on the sheet, motions, a key,
# motions. The tab in view is not the current one there: the line must outlast the readout.
proc notes {ls} { set o {} ; foreach l $ls { lappend o [string match "$::NOTE*" $l] } ; return $o }
set preA [lrange [held $WA] 0 1]
go $WA ; corner
hand2 {
  into .drw ; click_here .drw ; update
  set l0 [line_of .drw]
  for {set i 0} {$i < 6} {incr i} { event generate .drw <Motion> -x [expr {300 + 9 * $i}] -y 120 ; update }
  set l1 [line_of .drw]
  xschem callback .drw 2 330 120 119 0 0 0 ; update
  set l2 [line_of .drw]
  for {set i 0} {$i < 6} {incr i} { event generate .drw <Motion> -x [expr {360 + 9 * $i}] -y 130 ; update }
  set ::h(line) [list $l0 $l1 $l2 [line_of .drw]]
}
catch { xschem new_schematic create {} [nof t1] } ; update
check "T1-2400 TABS ALONE, THE NOTICE OF A LOAD FOR A NEW TAB; A PRESS ON THE SHEET, MOTIONS, A KEY, MOTIONS: the status line says to answer the notice after each, and the line comes down with the notice (the line after the press, after the motions, after the key, after more motions; the line when the notice has closed; the first tab's wires and mark as before)" \
  [list [notes $::h(line)] [string match "$NOTE*" [line_of .drw]] [expr {[lrange [held $WA] 0 1] eq $preA}]] [list {1 1 1 1} 0 1]
foreach e [ctxs] { if {$e ni [list $WA $WB]} { closew $e } } ; go $WA

# M1: the tab menu's entry that opens the cell's other view in a new tab, while a notice stands.
# The sheet in front is given a netlist type of its own first (a sheet with no device reads as a symbol).
wfile [file join $FX sheetA.sym] "$head\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nL 4 -20 0 20 0 {}"
go $WA ; catch { xschem set netlist_type spice } ; update
set t0 [xschem get netlist_type]
hand2 { set ::h(n0) [llength [ctxs]] ; catch { tab_ctx_cmd .tabs.x0 [list open [file join $::FX sheetA.sym] schematic] } ; update ; set ::h(n1) [llength [ctxs]] ; set ::h(top) [xschem get netlist_type] }
set ::m1 {} ; after 100 { set ::m1 [catch { alert_ {a notice while the tab menu is used} }] }
vwait ::m1
check "M1-2400 THE TAB MENU'S ENTRY THAT OPENS THE OTHER VIEW IN A NEW TAB, WHILE A NOTICE STANDS: no tab is made and the tab in front keeps its own netlist type (the type was not a symbol's before; no tab came of the entry; the type under the notice as before; the type when the notice has closed)" \
  [list [expr {$t0 ne {symbol}}] [expr {$::h(n1) == $::h(n0)}] [expr {$::h(top) eq $t0}] [expr {[xschem get netlist_type] eq $t0}]] [list 1 1 1 1]
foreach e [ctxs] { if {$e ni [list $WA $WB]} { closew $e } } ; go $WA

# E1: a wait of a box that raises: the box goes before it is in view
catch { destroy .alert } ; toplevel .alert ; wm withdraw .alert
after 60 { catch { destroy .alert } }
set rc [catch { alert_wait visibility .alert {a box that goes before it is in view} } r]
set nb [llength [ctxs]] ; go $WA ; .tabs.add invoke ; update ; set na [llength [ctxs]]
check "E1-2400 A WAIT OF A BOX THAT RAISES (the box goes before it is in view): no notice is left standing, no window is left busy, and the + makes its tab (the wait raised; the notices; every count; a tab came of the press)" \
  [list $rc [standing] [lsort -unique [counts]] [expr {$na == $nb + 1}]] [list 1 0 0 1]
foreach e [ctxs] { if {$e ni [list $WA $WB]} { closew $e } } ; go $WA

check "C4-2400 NO WINDOW IS LEFT BUSY OR INSIDE A WALK AND NO NOTICE IS LEFT STANDING AFTER ALL OF IT (every window's count; the walks; the notices)" [list [counts] [walks] [standing]] [list {0 0} 0 0]

# G1: the load's own window is gone when its notice closes: a script closes every window but
# the main one while the notice stands (the last row: the second window goes with it)
go $WA ; xschem wire 0 -700 100 -700 ; update
set preA [lrange [held $WA] 0 1]
go $WB ; corner
hand2 { catch { xschem new_schematic destroy_all 1 } ; update ; set ::h(n1) [llength [ctxs]] }
catch { xschem new_schematic create_window {} [nof g1] } ; update
check "G1-2400 THE WINDOW A LOAD'S NOTICE IS FOR IS GONE WHEN THE NOTICE CLOSES (a script closed every window but the main one under it): the load does nothing more and says so; the window that is left is whole (one window is left; its wires and mark as before; the sentence names the file and that nothing was loaded; its count; the walks)" \
  [list $::h(n1) [expr {[lrange [held $WA] 0 1] eq $preA}] [said "nothing was loaded from [nof g1]"] [counts] [walks]] [list 1 1 1 0 0]
catch { warp_to {*}$ptr0 }
t_finish
