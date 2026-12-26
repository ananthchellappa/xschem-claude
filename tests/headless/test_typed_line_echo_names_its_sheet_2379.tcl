## test_typed_line_echo_names_its_sheet_2379.tcl -- issue 2379: with a second window open, the
## echo of a line typed in the Command window ends with the sheet the line is carried out on.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_typed_line_echo_names_its_sheet_2379
##
## WHAT WAS MET. A line typed in the Command window acts on the current window, and the
## current window is the one whose drawing area the pointer went into last. With two
## schematic windows a designer worked in the lower one, the pointer crossed the upper one's
## sheet on its way to the Command window, and the line typed there (a netlist, a save) acted
## on the upper sheet. The echo of the line said nothing of it.
##
## H  every arm: the words the echo ends with (ciw_line_target), asked with one window, with
##    a second window, with two sheets of one file name, with a Waveforms window, with one
##    file in two windows, with two tabs, with a tab detached to a window of its own; and
##    where the echo asks for them.
## C  with a display, one window (alone; again after a second window was closed; with two
##    tabs): the echo is the typed line and nothing more.
## P  a REAL pointer on the display, two windows: a click in the lower window, the pointer
##    up across the upper window's sheet to the Command window; the other road, round the
##    upper window; a line that makes the other window current; a line that fails; a line
##    refused while another is under way.
## S  two windows on sheets of one file name: the echo says the window's number, the number
##    the window's title bar shows.
## L  with the session log on: the log holds the line as it was typed, and the lines the
##    log gained, given again, act where the session's line acted.
## T  a tab detached to a window of its own.
## W  a real Waveforms window (a session opened from a saved state, nothing simulated): the
##    echo names it as its title bar does.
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
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set S [test_scratch typed_echo_2379]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc ::store_geom {args} {}
proc have {p} { return [expr {[llength [info procs $p]] > 0}] }

# THE FIXTURE: three sheets of one resistor each, and a second sheetB.sch in a folder of
# its own, all in the suite's own folder
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir [file join $FX other]
foreach n {A B C} {
  wfile [file join $FX sheet$n.sch] "$head\nN 100 -100 200 -100 {lab=NET$n}\nC {devices/res.sym} 100 -70 0 0 {name=R$n value=1k}\nC {devices/lab_pin.sym} 100 -40 0 0 {name=p1 lab=GND$n}\nC {devices/lab_pin.sym} 200 -100 0 1 {name=p2 lab=NET$n}"
  set F$n [file join $FX sheet$n.sch]
}
set FB2 [file join $FX other sheetB.sch]
wfile $FB2 "$head\nC {devices/res.sym} 100 -70 0 0 {name=RB2 value=2k}"

proc cur {} { return [xschem get current_win_path] }
proc go {w} { if {[cur] ne $w} { xschem new_schematic switch $w } }
# the windows the editor's sheets are in (the toplevel of each row of `xschem windows`)
proc tops {} {
  set o {}
  foreach e [xschem windows] { if {[lsearch -exact $o [lindex $e 1]] < 0} { lappend o [lindex $e 1] } }
  return [llength $o]
}
# the row of `xschem windows` that was not there in `before`: its context
proc newest {before} {
  set o {}
  foreach e [xschem windows] { if {[lsearch -exact $before [lindex $e 0]] < 0} { set o [lindex $e 0] } }
  return $o
}
proc ctxs {} { set o {} ; foreach e [xschem windows] { lappend o [lindex $e 0] } ; return $o }
proc number_of {w} { set n {} ; foreach e [xschem windows] { if {[lindex $e 0] eq $w} { set n [lindex $e 5] } } ; return $n }
proc name_of {w} { set n {} ; foreach e [xschem windows] { if {[lindex $e 0] eq $w} { set n [file tail [lindex $e 4]] } } ; return $n }
proc close_win {w} { catch { go $w ; xschem new_schematic destroy $w {} } ; catch {update} }
# the words the echo of a typed line would end with, the window `w` current
proc tgt {{w {}}} {
  if {![have ciw_line_target]} { return {no proc} }
  if {$w ne {}} { go $w }
  return [ciw_line_target]
}

if {![info exists ::tabbed_interface] || !$::tabbed_interface} { set ::tabbed_interface 1 ; catch {setup_tabbed_interface} ; catch {update} }
xschem load $FA
catch {update}
set WA [cur]

# ── H: every arm, the words the echo ends with ──
check "H1-2379 ONE WINDOW ALONE: the echo of a typed line ends with nothing (windows that hold a sheet; the words)" \
  [list [tops] [tgt]] [list 1 {}]

set b [ctxs] ; xschem new_schematic create {} $FC ; catch {update}
set WC [newest $b]
check "H2-2379 ONE WINDOW, TWO TABS: the words are empty whichever tab is in front (windows; the second tab in front; the first)" \
  [list [tops] [tgt $WC] [tgt $WA]] [list 1 {} {}]

set b [ctxs] ; xschem new_schematic create_window {} $FB ; catch {update}
set WB [newest $b]
check "H3-2379 A SECOND SCHEMATIC WINDOW OPEN: the words name the sheet in front in the window that is current, a file name in brackets after three spaces (the second window current; the main window with its first tab in front; with its second tab in front)" \
  [list [tops] [tgt $WB] [tgt $WA] [tgt $WC]] [list 2 {   [sheetB.sch]} {   [sheetA.sch]} {   [sheetC.sch]}]

set b [ctxs] ; xschem new_schematic create_window {} $FB2 ; catch {update}
set WD [newest $b]
set nB [number_of $WB] ; set nD [number_of $WD]
check "H4-2379 TWO WINDOWS ON SHEETS OF ONE FILE NAME (sheetB.sch of two folders): each is told apart by its window's number before the name; the sheet with a name of its own keeps the name alone" \
  [list [expr {$nB ne {} && $nD ne {} && $nB ne $nD}] [tgt $WD] [tgt $WB] [tgt $WA]] \
  [list 1 "   \[window $nD, sheetB.sch\]" "   \[window $nB, sheetB.sch\]" {   [sheetA.sch]}]

# the third window made a Waveforms window to the editor (the mark of its context and the
# viewer's own record, as wviewer::open leaves them; no session is opened and nothing is
# simulated): the sheet its context keeps is one nobody sees
set h5 {no viewer here}
if {[catch {
  set tv {} ; foreach e [xschem windows] { if {[lindex $e 0] eq $WD} { set tv [lindex $e 1] } }
  set tok lib2379/cell2379/view2379
  go $WD ; xschem set wave_viewer 1
  dict set ::wviewer::windows $tok [dict create top $tv win_path $WD]
  set title [wviewer::title_for $tok]
  set h5 [list [string match {Waveforms *} $title] [expr {[tgt $WD] eq "   \[$title\]"}] [tgt $WB]]
  # the mark taken off: the same window is a schematic window on a sheet of that name again
  dict unset ::wviewer::windows $tok
  go $WD ; xschem set wave_viewer 0
  lappend h5 [tgt $WB]
} err]} { set h5 "raised: $err" }
catch {dict unset ::wviewer::windows lib2379/cell2379/view2379}
catch { go $WD ; xschem set wave_viewer 0 }
check "H5-2379 A WAVEFORMS WINDOW (the third window marked as one): current, it is named as its title names it; the sheet its context keeps, which nobody sees, is no twin, so the second window's sheet is named alone; with the mark off the two are twins again and the number comes back" \
  $h5 [list 1 1 {   [sheetB.sch]} "   \[window $nB, sheetB.sch\]"]

# the SAME file in two windows: a second view of the second window's file, in a window of
# its own, beside the two sheets of that name
# (on a display the box `Already open` asks before an open file gets a second view: a stand-in
# answers OK, as a hand would)
catch {rename ::already_open_question ::already_open_question_2379}
proc ::already_open_question {args} { return ok }
set b [ctxs] ; catch { xschem load_new_window -window $FB } ; catch {update}
catch {rename ::already_open_question {}} ; catch {rename ::already_open_question_2379 ::already_open_question}
set WE [newest $b]
set nE [number_of $WE]
check "H6-2379 THE SAME FILE IN TWO WINDOWS (a second view of the second window's file): each view is told apart by its window's number (a third window was made; the second view current; the first)" \
  [list [expr {$WE ne {} && $nE ne {} && $nE ne $nB}] [tgt $WE] [tgt $WB]] [list 1 "   \[window $nE, sheetB.sch\]" "   \[window $nB, sheetB.sch\]"]

# (without a display the editor closes no window: the rows of a window that was closed are
# the display's, C2 and S2 below)
catch {close_win $WE} ; close_win $WD ; close_win $WB
catch { xschem new_schematic detach $WC ; catch {update} }
set detached 0 ; foreach e [xschem windows] { if {[lindex $e 0] eq $WC && [lindex $e 1] ne {.}} { set detached 1 } }
if {!$detached} {
  puts "skip: H7-2379 a tab detached to a window of its own (the tab was not detached here)"
} else {
  check "H7-2379 A TAB DETACHED TO A WINDOW OF ITS OWN: the line can go to another window than the main one, and the words name the sheet of the window that is current" \
    [list [tgt $WC] [tgt $WA]] [list {   [sheetC.sch]} {   [sheetA.sch]}]
}
close_win $WC
go $WA

# where the echo asks: before the line is evaluated, and for the echo alone
set body {} ; catch {set body [info body ciw_exec]}
set i [string first {[ciw_line_target]} $body] ; set j [string first {uplevel #0 $cmd} $body]
check "H8-2379 THE ECHO ASKS BEFORE THE LINE IS CARRIED OUT: in the proc that carries a typed line out, the words are asked before the line is evaluated, so a line that makes another window current is named by the window it started in" \
  [list [expr {$i >= 0}] [expr {$j > $i}]] {1 1}

if {!$GUI} {
  puts "skip: C1-2379 to W1-2379 the echo in the Command window, a real pointer, the session log (no display: there is no Command window and no pointer)"
  t_finish
}

# ── the display ──
if {![winfo exists .ciw]} { catch {ciw_create} ; update }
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
proc under {} { return [winfo containing {*}[winfo pointerxy .]] }
proc centre {w} { return [list [expr {[winfo rootx $w] + [winfo width $w]/2}] [expr {[winfo rooty $w] + [winfo height $w]/2}]] }
# a press and a release where the pointer rests
proc click_here {w} {
  set x [expr {[winfo pointerx .] - [winfo rootx $w]}] ; set y [expr {[winfo pointery .] - [winfo rooty $w]}]
  event generate $w <ButtonPress-1> -x $x -y $y ; update
  event generate $w <ButtonRelease-1> -x $x -y $y ; update ; after 60 ; update
}
# into a window's drawing area: that window is the current one then (a pointer that rests
# there already gets no Enter: it leaves for the corner of the screen first)
proc into {cv} {
  lassign [centre $cv] x y
  if {[under] eq $cv} { warp_to [expr {[winfo screenwidth .] - 3}] [expr {[winfo screenheight .] - 3}] }
  warp_to $x $y ; walk_to [expr {$x + 30}] $y
}
# work in a window: the pointer into its drawing area and a click on an empty corner of it
proc work_in {cv} {
  into $cv
  walk_to [expr {[winfo rootx $cv] + 14}] [expr {[winfo rooty $cv] + 14}]
  click_here $cv
  lassign [centre $cv] x y ; walk_to [expr {$x + 30}] $y
}
proc lay {top geom} { wm geometry $top $geom ; update ; after 200 ; update }
# the pointer to the Command window's line, and a click there
proc to_line {} {
  lassign [centre .ciw.c.e] cx cy
  walk_to $cx $cy ; click_here .ciw.c.e
}
# A LINE TYPED IN THE COMMAND WINDOW: the text in its line, the keyboard there, Return. The
# answer: the lines the pane gained that are an echo (`> ...`), and the line that follows the
# echo (the line's result or its error; with the session log on, the lines the log shows
# there come after it). The pane's own lines of a window made active are left out.
proc typed {text} {
  set e .ciw.c.e
  focus -force $e ; update
  $e delete 1.0 end ; $e insert end $text
  set n [lindex [split [.ciw.l.t index end-1c] .] 0]
  set h [llength $::ciw_history] ; set last [lindex $::ciw_history end]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  # (a key that did not arrive: the line is carried out by the proc the key runs)
  if {[string trim [$e get 1.0 end-1c]] eq $text && [llength $::ciw_history] == $h && $last ne $text
      && !([info exists ::ciw_exec_under_way] && $::ciw_exec_under_way)
      && !([info exists ::tclcmd_eval_under_way] && $::tclcmd_eval_under_way)} { ciw_exec ; update }
  set echo {} ; set rest {}
  foreach l [split [string trimright [.ciw.l.t get $n.0 end]] \n] {
    if {[string match {window * activated: *} $l]} { continue }
    if {[string match {> *} $l]} { lappend echo $l } else { lappend rest $l }
  }
  return [list $echo [lindex $rest 0]]
}

# ── C: one window ──
lay . 820x300+20+0 ; lay .ciw 480x280+870+20
raise . ; raise .ciw ; update
into .drw ; to_line
check "C1-2379 ONE WINDOW ALONE (the windows of the rows above are closed): the echo of a typed line is the line and nothing more, and the line acts on the one sheet (sheets the editor holds; the echo and the line's answer)" \
  [list [llength [xschem windows]] [typed {xschem get schname}]] [list 1 [list [list {> xschem get schname}] $FA]]

# ── the second window: A above, B below, the Command window to the right of A ──
set b [ctxs] ; xschem new_schematic create_window {} $FB ; update
set WB [newest $b]
set TB [winfo toplevel $WB]
lay . 820x300+20+0 ; lay $TB 820x300+20+400 ; lay .ciw 480x280+870+20
raise . ; raise $TB ; raise .ciw ; update ; after 200 ; update
into .drw ; set p0a [list [under] [cur]]
into $WB ; set p0b [list [under] [cur]]
check "P0-2379 THE POINTER'S OWN ROAD: in a window's drawing area that window is the current one (the main window above, then the second window below it)" \
  [list $p0a $p0b] [list [list .drw $WA] [list $WB $WB]]

# the road: work in B, straight up across A's drawing area, then to the Command window
work_in $WB ; set worked [cur]
lassign [centre .drw] ax ay
walk_to [lindex [winfo pointerxy .] 0] $ay ; set crossed [list [under] [cur]]
to_line ; set at [list [under] [cur]]
set r [typed {xschem get schname}]
check "P1-2379 WORK IN THE LOWER WINDOW, THE POINTER UP ACROSS THE UPPER WINDOW'S SHEET TO THE COMMAND WINDOW, A LINE TYPED THERE: the line acts on the UPPER window's sheet, and its echo ends with that sheet's name (current after the click below; under the pointer and current on the upper sheet; at the line; the echo and the line's answer)" \
  [list $worked $crossed $at $r] [list $WB [list .drw $WA] [list .ciw.c.e $WA] [list [list {> xschem get schname   [sheetA.sch]}] $FA]]

# the other road: from B's drawing area to the right, past the upper window, then up
work_in $WB
lassign [centre .ciw.c.e] cx cy
walk_to $cx [lindex [winfo pointerxy .] 1] ; set mid [cur]
walk_to $cx $cy ; click_here .ciw.c.e
set r [typed {xschem get schname}]
check "P2-2379 THE ROAD ROUND THE UPPER WINDOW (to the right of both windows, then up to the Command window): the lower window stays current, the line acts on ITS sheet and the echo ends with its name" \
  [list $mid [cur] $r] [list $WB $WB [list [list {> xschem get schname   [sheetB.sch]}] $FB]]

into $WB ; to_line
set r [typed "xschem new_schematic switch $WA"]
check "P3-2379 A LINE THAT MAKES THE OTHER WINDOW CURRENT, TYPED WITH THE LOWER WINDOW CURRENT: the echo ends with the sheet of the window the line STARTED in; the other window is current after it" \
  [list [lindex $r 0] [cur]] [list [list "> xschem new_schematic switch $WA   \[sheetB.sch\]"] $WA]

into $WB ; to_line
set r [typed {nosuch_2379 7}]
check "P4-2379 A LINE THAT FAILS: its echo ends with the sheet as any line's, its error follows as it did, and the line's own history holds the line as it was typed" \
  [list $r [lindex $::ciw_history end]] [list [list [list {> nosuch_2379 7   [sheetB.sch]}] {invalid command name "nosuch_2379"}] {nosuch_2379 7}]

into $WB ; to_line
set ::ciw_exec_under_way 1
set r [typed {set ::p5_2379 1}]
set left [string trim [.ciw.c.e get 1.0 end-1c]]
set ::ciw_exec_under_way 0
.ciw.c.e delete 1.0 end
# the same while a text of Tools > Execute TCL command is under way
set t0 [expr {[info exists ::tclcmd_eval_under_way] ? $::tclcmd_eval_under_way : 0}]
set ::tclcmd_eval_under_way 1
set r2 [typed {set ::p5_2379 2}]
set left2 [string trim [.ciw.c.e get 1.0 end-1c]]
set ::tclcmd_eval_under_way $t0
.ciw.c.e delete 1.0 end
check "P5-2379 A LINE ENTERED WHILE ANOTHER IS UNDER WAY, OR WHILE A TEXT OF Tools > Execute TCL command IS, IS REFUSED AS IT WAS: no echo, the one sentence, the text still in the line, nothing carried out" \
  [list [lindex $r 0] [string match {A command is still under way*This line was not carried out.} [lindex $r 1]] $left \
        [lindex $r2 0] [string match {A text of Tools > Execute TCL command is still under way*it was not carried out.} [lindex $r2 1]] $left2 [info exists ::p5_2379]] \
  [list {} 1 {set ::p5_2379 1} {} 1 {set ::p5_2379 2} 0]

# ── S: two windows on sheets of one file name ──
set b [ctxs] ; xschem new_schematic create_window {} $FB2 ; update
set WD [newest $b]
set TD [winfo toplevel $WD]
lay $TD 480x300+870+400 ; raise $TD ; update ; after 200 ; update
set nB [number_of $WB] ; set nD [number_of $WD]
into $WD ; to_line ; set r1 [typed {xschem get schname}]
into $WB ; to_line ; set r2 [typed {xschem get schname}]
into .drw ; to_line ; set r3 [typed {xschem get schname}]
check "S1-2379 TWO WINDOWS SHOW A SHEET `sheetB.sch` (of two folders): the echo of a line typed with either current says the window's number before the name, the number that window's title bar shows in brackets; the upper window's sheet, of a name of its own, keeps the name alone" \
  [list $r1 $r2 $r3 [string match "*\\\[$nD\\\]*sheetB.sch*" [wm title $TD]] [string match "*\\\[$nB\\\]*sheetB.sch*" [wm title $TB]]] \
  [list [list [list "> xschem get schname   \[window $nD, sheetB.sch\]"] $FB2] [list [list "> xschem get schname   \[window $nB, sheetB.sch\]"] $FB] [list [list {> xschem get schname   [sheetA.sch]}] $FA] 1 1]
close_win $WD ; update
into $WB ; to_line
check "S2-2379 THE TWIN'S WINDOW CLOSED: the lower window's sheet is named alone again" \
  [list [tops] [typed {xschem get schname}]] [list 2 [list [list {> xschem get schname   [sheetB.sch]}] $FB]]

# ── L: the session log ──
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
if {$LOG eq {}} {
  puts "skip: L1-2379 L2-2379 the session log's line of a typed line, and those lines given again (no session log on this arm: run with --logdir)"
} else {
  proc logsize {} { flush stdout ; return [file size $::LOG] }
  proc logsince {n} {
    set fd [open $::LOG r] ; seek $fd $n ; set t {}
    foreach l [split [string trimright [read $fd]] \n] { set l [string trim $l] ; if {$l ne {} && [string index $l 0] ne {#}} { lappend t $l } }
    close $fd ; return $t
  }
  set LINE {set ::l2379 [file tail [xschem get schname]]}
  # (a line typed with the upper window current first: the log's last line of work is there)
  into .drw ; to_line ; typed {set ::l2379 0}
  into $WB ; to_line
  set n [logsize] ; set ::l2379 {}
  set r [typed $LINE]
  set got [logsince $n]
  check "L1-2379 THE SESSION LOG HOLDS THE LINE AS IT WAS TYPED: typed with the lower window current after a line of the upper window, the echo ends with the lower window's sheet; the log gained that window's own line and then the typed line itself, and no line of it holds a bracketed sheet name (the echo; what the line did; lines gained; the first names the lower window; the last; such names in them)" \
    [list [lindex $r 0] $::l2379 [llength $got] [string match "xschem new_schematic switch $WB *sheetB.sch*" [lindex $got 0]] [lindex $got end] [regexp -all {\[sheet[ABC]\.sch\]} [join $got \n]]] \
    [list [list "> $LINE   \[sheetB.sch\]"] sheetB.sch 2 1 $LINE 0]
  # the lines the log gained, given again from a file with the upper window current
  set rf [file join $S again_2379.log]
  wfile $rf [join $got \n]
  into .drw ; set c0 [cur] ; set ::l2379 {}
  set rc [catch {replay_action_log_run $rf} a] ; update
  check "L2-2379 THOSE LINES GIVEN AGAIN (a file of the lines the log gained, replayed with the upper window current): the replay ends without an error and the line acts on the sheet the session's line acted on" \
    [list $c0 $rc $::l2379] [list $WA 0 sheetB.sch]
}

# ── C again, T: one window, tabs, a detached tab ──
close_win $WB ; update
go $WA
into .drw ; to_line
set c2a [typed {xschem get instances}]
set b [ctxs] ; xschem new_schematic create {} $FC ; update
set WC [newest $b]
into .drw ; to_line ; set c2b [list [cur] [typed {xschem get schname}]]
go $WA ; update
into .drw ; to_line ; set c2c [list [cur] [typed {xschem get schname}]]
check "C2-2379 ONE WINDOW AGAIN AFTER THE SECOND WAS CLOSED, THEN TWO TABS IN IT: the echo is the line and nothing more (one tab; the second tab in front; the first tab in front)" \
  [list [tops] $c2a $c2b $c2c] [list 1 [list [list {> xschem get instances}] 3] [list $WC [list [list {> xschem get schname}] $FC]] [list $WA [list [list {> xschem get schname}] $FA]]]

xschem new_schematic detach $WC ; update ; after 300 ; update
set TC {.} ; catch {set TC [winfo toplevel $WC]}
catch {lay $TC 820x300+20+400} ; catch {raise $TC} ; update
if {$TC eq {.} || [tops] < 2} {
  check "T1-2379 A TAB DETACHED TO A WINDOW OF ITS OWN: the tab was detached" [list $TC [tops]] {a window of its own}
} else {
  into $WC ; to_line ; set t1 [typed {xschem get schname}]
  into .drw ; to_line ; set t2 [typed {xschem get schname}]
  check "T1-2379 A TAB DETACHED TO A WINDOW OF ITS OWN: a line typed with the detached sheet's window current ends with its name, one typed with the main window current with the main window's sheet" \
    [list $t1 $t2] [list [list [list {> xschem get schname   [sheetC.sch]}] $FC] [list [list {> xschem get schname   [sheetA.sch]}] $FA]]
}
close_win $WC ; update
go $WA

# ── W: a real Waveforms window ──
# a session opened from a saved state of the library's own test cell (nothing is simulated),
# its window below the main window. A deadman names the step that stood and ends the suite.
set stf [file join $repo sky130A xschem_libs sky130_tests test_nfet_final ngspice_state1 test_nfet_final.state]
if {![file exists $stf] || ![llength [info commands ::ase::state_load]] || ![llength [info commands ::wviewer::open]]} {
  puts "skip: W1-2379 a real Waveforms window (the saved state of the library's test cell, or the session's commands, are not here)"
} else {
  set ::wstep {the start}
  set ::wdead [after 90000 {
    check "W1-2379 A REAL WAVEFORMS WINDOW: the row stood at the step `$::wstep` (grab: [grab current])" stood {}
    t_finish
  }]
  set w1 {}
  if {[catch {
    set ::wstep {the saved state is read}
    set st [ase::state_load $stf]
    dict set st rundir [file join $S wrun]
    set ::wstep {the state is written for the session}
    ase::state_save [file join $S session.state] $st
    set tok [ase::session_key sky130_tests test_nfet_final ngspice_state1]
    set ::wstep {the session is opened}
    ase::session_open $tok [file join $S session.state]
    go $WA
    set ::wstep {the Waveforms window is opened}
    set opened [wviewer::open $tok] ; update
    set vtop [wviewer::window_for $tok] ; set vdrw $vtop.drw
    set ::wstep {the windows are laid out}
    lay . 820x300+20+0 ; lay $vtop 820x330+20+400 ; lay .ciw 480x280+870+20
    raise . ; raise $vtop ; raise .ciw ; update ; after 300 ; update
    set title [wm title $vtop]
    set ::wstep {a line is typed with the Waveforms window current}
    into $vdrw ; set c0 [cur] ; to_line
    set ra [typed {xschem get instances}]
    set ::wstep {a line is typed with the main window current}
    into .drw ; set c1 [cur] ; to_line
    set rb [typed {xschem get schname}]
    set w1 [list $opened [tops] [expr {$c0 eq $vdrw}] [string match {Waveforms *} $title] [expr {$ra eq [list [list "> xschem get instances   \[$title\]"] 0]}] $c1 $rb]
  } err]} { set w1 "raised at the step `$::wstep`: $err" }
  after cancel $::wdead
  check "W1-2379 A REAL WAVEFORMS WINDOW BESIDE THE MAIN WINDOW (a session opened from a saved state, nothing simulated): a line typed with the Waveforms window current acts on its context, and the echo ends with the window's title; one typed with the main window current ends with the main window's sheet" \
    $w1 [list 1 2 1 1 1 $WA [list [list {> xschem get schname   [sheetA.sch]}] $FA]]
}

t_finish
