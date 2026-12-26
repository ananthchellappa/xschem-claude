## test_typed_line_echo_names_its_sheet_2379.tcl -- issue 2379: with a second window open, the
## echo of a line typed in the Command window ends with the sheet the line STARTS on, and a
## line that has moved the place itself is followed by the sheet it ENDED on.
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
##    a second window, with two sheets of one file name, with a Waveforms window, with two
##    Waveforms windows of one cell (two states; two titles that read the same), with one
##    file in two windows, with two tabs, with a tab detached to a window of its own; and
##    where the echo asks for them.
## K  every arm: one level down in a window, the words name the sheet of that level.
## E  the words of where a line ended and the place they are compared by (every arm); the
##    colour the pane gives that tag (a display); its place among the lines the session log
##    shows in the pane (the session log on).
## C  with a display, one window (alone; again after a second window was closed; with two
##    tabs): the echo is the typed line and nothing more.
## P  a REAL pointer on the display, two windows: a click in the lower window, the pointer
##    up across the upper window's sheet to the Command window; the other road, round the
##    upper window; a line that makes the other window current; a line that fails; a line
##    refused while another is under way.
## S  two windows on sheets of one file name: the echo says the window's number, the number
##    the window's title bar shows; the twin's window closed by a line typed with the other
##    twin current moves nothing.
## L  with the session log on: the log holds the line as it was typed, and the lines the
##    log gained, given again, act where the session's line acted.
## G  a line of several commands that moves the place itself and then acts (a load, a way
##    down, a way up, a switch, each with a netlist or a question after it; a typed load
##    alone; a line that moves and then fails; a line that saves the sheet under another
##    name; a line that closes its own window): the echo
##    ends with the sheet the line started on, the netlist made says where it acted, and
##    after the line's answer one more tag names the sheet the line ended on.
## T  a tab detached to a window of its own.
## W  a real Waveforms window (a session opened from a saved state, nothing simulated): the
##    echo names it by the word Waveforms and its cell.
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

# THE FIXTURE: five sheets of one resistor each, a second sheetB.sch in a folder of its
# own, and a sheet that holds one block with a sheet of its own (a way down), all in the
# suite's own folder; the netlists the rows make go to a folder there too
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir [file join $FX other]
foreach n {A B C D E} {
  wfile [file join $FX sheet$n.sch] "$head\nN 100 -100 200 -100 {lab=NET$n}\nC {devices/res.sym} 100 -70 0 0 {name=R$n value=1k}\nC {devices/lab_pin.sym} 100 -40 0 0 {name=p1 lab=GND$n}\nC {devices/lab_pin.sym} 200 -100 0 1 {name=p2 lab=NET$n}"
  set F$n [file join $FX sheet$n.sch]
}
set FB2 [file join $FX other sheetB.sch]
wfile $FB2 "$head\nC {devices/res.sym} 100 -70 0 0 {name=RB2 value=2k}"
file mkdir [file join $FX hier]
set FT [file join $FX hier top2379.sch] ; set FK [file join $FX hier blk2379.sch] ; set SK [file join $FX hier blk2379.sym]
wfile $SK "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\nL 4 -40 0 -20 0 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}"
wfile $FK "$head\nC {devices/iopin.sym} 0 0 0 0 {name=p1 lab=A}\nC {devices/res.sym} 100 -70 0 0 {name=RBLK value=7k}\nC {devices/lab_pin.sym} 100 -100 0 0 {name=l1 lab=A}\nC {devices/lab_pin.sym} 100 -40 0 0 {name=l2 lab=A}"
wfile $FT "$head\nC {$SK} 0 0 0 0 {name=x1}\nC {devices/lab_pin.sym} -40 0 0 0 {name=l1 lab=TOPNET}"
set SIM [file join $S sim] ; file mkdir $SIM
set ::netlist_dir $SIM ; set ::local_netlist_dir 0
proc made {} { set o {} ; foreach f [lsort [glob -nocomplain -directory $::SIM *]] { lappend o [file tail $f] } ; return $o }
proc clear_made {} { foreach f [glob -nocomplain -directory $::SIM *] { file delete $f } }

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
# the tag of where a line ended, asked now
proc tgt_end {} {
  if {![have ciw_line_target]} { return {no proc} }
  if {[catch {ciw_line_target end} w]} { return "raised: $w" }
  return $w
}
# the place a typed line is compared by
proc place {} { if {![have ciw_line_place]} { return {no proc} } ; return [ciw_line_place] }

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
  set h5 [list [string match {Waveforms cell2379 (*)} $title] [tgt $WD] [tgt $WB]]
  # a second Waveforms window of the same cell (the second window marked as one too): of
  # another state first, then of a state of the same name in another library, so that the
  # two title bars read the same
  set tb {} ; foreach e [xschem windows] { if {[lindex $e 0] eq $WB} { set tb [lindex $e 1] } }
  go $WB ; xschem set wave_viewer 1
  set tok2 lib2379/cell2379/other2379
  dict set ::wviewer::windows $tok2 [dict create top $tb win_path $WB]
  set h9 [list [wviewer::title_for $tok] [wviewer::title_for $tok2] [tgt $WD] [tgt $WB]]
  go $WD ; lappend h9 [tgt_end]
  dict unset ::wviewer::windows $tok2
  set tok3 other2379/cell2379/view2379
  dict set ::wviewer::windows $tok3 [dict create top $tb win_path $WB]
  set h10 [list [expr {[wviewer::title_for $tok] eq [wviewer::title_for $tok3]}] [tgt $WD] [tgt $WB]]
  dict unset ::wviewer::windows $tok3
  go $WB ; xschem set wave_viewer 0
  # the mark taken off: the same window is a schematic window on a sheet of that name again
  dict unset ::wviewer::windows $tok
  go $WD ; xschem set wave_viewer 0
  lappend h5 [tgt $WB]
} err]} { set h5 "raised: $err" }
catch {dict unset ::wviewer::windows lib2379/cell2379/view2379}
catch {dict unset ::wviewer::windows lib2379/cell2379/other2379}
catch {dict unset ::wviewer::windows other2379/cell2379/view2379}
catch { go $WD ; xschem set wave_viewer 0 }
catch { go $WB ; xschem set wave_viewer 0 }
check "H5-2379 A WAVEFORMS WINDOW (the third window marked as one): current, it is named by the word Waveforms and its cell, without the state's name its title bar adds; the sheet its context keeps, which nobody sees, is no twin, so the second window's sheet is named alone; with the marks off the two sheets are twins again and the number comes back" \
  $h5 [list 1 {   [Waveforms cell2379]} {   [sheetB.sch]} "   \[window $nB, sheetB.sch\]"]
if {![info exists h9]} { set h9 $h5 } ; if {![info exists h10]} { set h10 $h5 }
check "H9-2379 TWO WAVEFORMS WINDOWS OF ONE CELL, OF TWO STATES: each is named by its title bar's own words, the state's name and all, which a designer reads on the window; the tag of where a line ended says the same words (the two titles; the words with the one current, with the other; the tag of the end with the first current)" \
  $h9 [list {Waveforms cell2379 (view2379)} {Waveforms cell2379 (other2379)} {   [Waveforms cell2379 (view2379)]} {   [Waveforms cell2379 (other2379)]} {   [-> Waveforms cell2379 (view2379)]}]
check "H10-2379 TWO WAVEFORMS WINDOWS WHOSE TITLE BARS READ THE SAME (one cell and one state's name in two libraries): the titles tell nothing apart, so the window's number stands before the short words (the titles are equal; the words with the one current, with the other)" \
  $h10 [list 1 "   \[window $nD, Waveforms cell2379\]" "   \[window $nB, Waveforms cell2379\]"]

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
set pe {} ; catch { go $WE ; set pe [place] }
go $WB ; set pb [place]
check "H6-2379 THE SAME FILE IN TWO WINDOWS (a second view of the second window's file): each view is told apart by its window's number, and the two are two places, though file and level are the same (a third window was made; the second view current; the first; the places differ)" \
  [list [expr {$WE ne {} && $nE ne {} && $nE ne $nB}] [tgt $WE] [tgt $WB] [expr {$pe ne $pb}]] [list 1 "   \[window $nE, sheetB.sch\]" "   \[window $nB, sheetB.sch\]" 1]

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

# ── K: one level down ──
# a window of its own on the sheet that holds one block: the way down into the block, the
# way up again
set b [ctxs] ; xschem new_schematic create_window {} $FT ; catch {update}
set WT [newest $b]
go $WT
set k0 [list [xschem get currsch] [tgt]]
xschem unselect_all ; xschem select instance x1 ; xschem descend ; catch {update}
set k1 [list [cur] [xschem get currsch] [file tail [xschem get schname]] [tgt]]
set e2 [tgt_end] ; set p2 [place]
xschem go_back ; catch {update}
set k2 [list [xschem get currsch] [tgt]]
check "K1-2379 ONE LEVEL DOWN IN A WINDOW: the words name the sheet of the level the window is at, the block's sheet after the way down and the upper sheet again after the way up (at the top; one level down: the window, the level, its sheet, the words; up again)" \
  [list $k0 $k1 $k2] [list [list 0 {   [top2379.sch]}] [list $WT 1 blk2379.sch {   [blk2379.sch]}] [list 0 {   [top2379.sch]}]]

# ── E: where a line ended ──
set p1 [place] ; set e1 [tgt_end]
go $WA ; set p0 [place] ; set e0 [tgt_end]
go $WT ; set p3 [place]
check "E1-2379 THE TAG OF WHERE A LINE ENDED, AND THE PLACE IT IS COMPARED BY: the tag names the current place as the echo's words do, with an arrow before the name; the place is another one in another window and at another level of one window, and the same one again after the way down and up (the tag in the main window, in the window of the block's upper sheet, one level down; the places differ: two windows, two levels; the same after down and up)" \
  [list $e0 $e1 $e2 [expr {$p0 ne $p1}] [expr {$p1 ne $p2}] [expr {$p3 eq $p1}]] [list {   [-> sheetA.sch]} {   [-> top2379.sch]} {   [-> blk2379.sch]} 1 1 1]
close_win $WT
go $WA

# where the echo asks: before the line is evaluated, and for the echo alone
set body {} ; catch {set body [info body ciw_exec]}
set i [string first {[ciw_line_target]} $body] ; set j [string first {uplevel #0 $cmd} $body]
check "H8-2379 THE ECHO ASKS BEFORE THE LINE IS CARRIED OUT: in the proc that carries a typed line out, the words are asked before the line is evaluated, so a line that makes another window current is named by the window it started in" \
  [list [expr {$i >= 0}] [expr {$j > $i}]] {1 1}

if {!$GUI} {
  puts "skip: C1-2379 to W1-2379, E2-2379 E3-2379 the echo in the Command window, a real pointer, the session log (no display: there is no Command window and no pointer)"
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
  set ::t_rest $rest ; set ::t_from $n
  return [list $echo [lindex $rest 0]]
}
# AFTER A TYPED LINE: the pane's tag (its colour) on the echo and on each tag of an end
set ::t_from 1
proc colours {} {
  set o {}
  set last [lindex [split [.ciw.l.t index end-1c] .] 0]
  for {set i $::t_from} {$i <= $last} {incr i} {
    set l [.ciw.l.t get $i.0 "$i.0 lineend"]
    if {[string match {> *} $l] || [string match {   \[-> *\]} $l]} { lappend o [.ciw.l.t tag names $i.4] }
  }
  return $o
}
# AFTER A TYPED LINE: the tags of where the line ended that the pane gained (an arrow and a
# name in brackets after three spaces), and the line that stands before the first of them
set ::t_rest {}
proc ended {} {
  set tags {} ; set before {} ; set i 0
  foreach l $::t_rest {
    if {[string match {   \[-> *\]} $l]} {
      if {![llength $tags]} { set before [lindex $::t_rest [expr {$i - 1}]] }
      lappend tags $l
    }
    incr i
  }
  return [list $tags $before]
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
check "P2-2379 THE ROAD ROUND THE UPPER WINDOW (to the right of both windows, then up to the Command window): the lower window stays current, the line acts on ITS sheet and the echo ends with its name; the line moved nowhere, so no tag of an end follows" \
  [list $mid [cur] $r [lindex [ended] 0]] [list $WB $WB [list [list {> xschem get schname   [sheetB.sch]}] $FB] {}]

into $WB ; to_line
set r [typed "xschem new_schematic switch $WA"]
check "P3-2379 A LINE THAT MAKES THE OTHER WINDOW CURRENT, TYPED WITH THE LOWER WINDOW CURRENT: the echo ends with the sheet of the window the line STARTED in; the other window is current after it, and one tag after the line names the sheet it ENDED on" \
  [list [lindex $r 0] [cur] [lindex [ended] 0]] [list [list "> xschem new_schematic switch $WA   \[sheetB.sch\]"] $WA [list {   [-> sheetA.sch]}]]
check "E3-2379 THE TAG OF THE END IS IN THE ECHO'S COLOUR: after that line the pane holds the echo and the tag of the end, both in the colour of a typed line, which is not the colour of an answer (the pane's tag on the echo and on the tag of the end; the two colours differ)" \
  [list [colours] [expr {[.ciw.l.t tag cget input -foreground] ne [.ciw.l.t tag cget result -foreground]}]] [list {input input} 1]

into $WB ; to_line
set r [typed {nosuch_2379 7}]
check "P4-2379 A LINE THAT FAILS: its echo ends with the sheet as any line's, its error follows as it did, the line's own history holds the line as it was typed, and no tag of an end follows a line that moved nowhere" \
  [list $r [lindex $::ciw_history end] [lindex [ended] 0]] [list [list [list {> nosuch_2379 7   [sheetB.sch]}] {invalid command name "nosuch_2379"}] {nosuch_2379 7} {}]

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
# the twin's window is closed by a line typed with the other twin current: the words of the
# lower window change (the number goes), the place does not
into $WB ; to_line
set r [typed "xschem new_schematic destroy $WD {}"] ; update ; after 200 ; update
check "S3-2379 THE TWIN'S WINDOW CLOSED BY A LINE TYPED WITH THE OTHER TWIN CURRENT: the echo ends with the number and the name; the lower window stays current and its words are the name alone after the line, yet no tag of an end follows, the place being the same (the echo; the window current after; the twin's window is there; the words now; the tags of an end)" \
  [list [lindex $r 0] [cur] [winfo exists $TD] [tgt] [lindex [ended] 0]] [list [list "> xschem new_schematic destroy $WD {}   \[window $nB, sheetB.sch\]"] $WB 0 {   [sheetB.sch]} {}]
if {[lsearch -exact [ctxs] $WD] >= 0} { close_win $WD } ; update
into $WB ; to_line
check "S2-2379 THE TWIN'S WINDOW CLOSED: the lower window's sheet is named alone again" \
  [list [tops] [typed {xschem get schname}]] [list 2 [list [list {> xschem get schname   [sheetB.sch]}] $FB]]

# ── L: the session log ──
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
if {$LOG eq {}} {
  puts "skip: L1-2379 L2-2379 L3-2379 E2-2379 the session log's line of a typed line, those lines given again, a line that moves, the tag of the end among the log's lines in the pane (no session log on this arm: run with --logdir)"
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
  # a line that moves the place: the tag of its end is the pane's alone
  set MOVE "set ::l2379 moved ; xschem new_schematic switch $WA"
  into $WB ; to_line
  set n [logsize]
  set r [typed $MOVE]
  set got [logsince $n]
  check "L3-2379 A LINE THAT MOVES THE PLACE, THE SESSION LOG ON: the pane gains the tag of where the line ended; no line the log gained and no line of the history holds such a tag, and the history's last line is the line as it was typed (the echo; the tags; such tags in the log's lines; in the history; its last line)" \
    [list [lindex $r 0] [lindex [ended] 0] [regexp -all -- {\[->} [join $got \n]] [lsearch -glob $::ciw_history {*\[->*}] [lindex $::ciw_history end]] \
    [list [list "> $MOVE   \[sheetB.sch\]"] [list {   [-> sheetA.sch]}] 0 -1 $MOVE]
  # a typed load after work in the other window: the log writes its own line of the window
  # when the line is logged, and the pane shows it; the tag of the end stands after it
  proc lograw {n} { flush stdout ; set fd [open $::LOG r] ; seek $fd $n ; set t [read $fd] ; close $fd ; return $t }
  into .drw ; to_line ; typed {set ::l2379 0}
  into $WB ; to_line
  set n [logsize] ; set b [ctxs]
  set r [typed "xschem load $FC"]
  set raw [lograw $n]
  set WN [newest $b]
  check "E2-2379 THE TAG OF THE END IS THE PANE'S LAST LINE, THE SESSION LOG ON: a typed load with the lower window current, the line before it typed with the upper one: the log writes its own lines of the lower window and of the new tab when the load is logged and the pane shows them after the answer; the tag of where the line ended stands after them, last; the log's file gained what it always gained (the echo; the lines the pane gained after it; the text the log's file gained, its line ends shown as //)" \
    [list [lindex $r 0] $::t_rest [string map [list \n { // }] $raw]] \
    [list [list "> xschem load -gui $FC   \[sheetB.sch\]"] \
          [list $FC "xschem new_schematic switch $WB $FB sheet" "xschem new_schematic made $WN" {   [-> sheetC.sch]}] \
          "xschem new_schematic switch $WB $FB sheet // xschem load -gui $FC // xschem new_schematic made $WN // #= $FC // "]
  if {$WN ne {}} { close_win $WN } ; update
  go $WA
}

# ── G: a line that moves the place itself and then acts ──
# (two windows: the main one on sheetA above, the second on sheetB below; a typed load
# brings its sheet up as a tab of the main window, tabs being on)
foreach w [ctxs] { go $w ; set ::netlist_dir $SIM ; set ::local_netlist_dir 0 }
go $WA
into $WB ; to_line ; clear_made
set b [ctxs]
set r [typed "xschem load $FE; xschem netlist"]
set WN [newest $b]
check "G1-2379 A LOAD AND THEN A NETLIST IN ONE LINE, TYPED WITH THE LOWER WINDOW CURRENT: the echo ends with the sheet the line STARTED on; the one netlist made is the loaded sheet's; after the line's answer one tag names the sheet the line ENDED on (the echo; the netlists made; the tags of the end and the line before them; the sheet current after)" \
  [list [lindex $r 0] [made] [ended] [file tail [xschem get schname]]] \
  [list [list "> xschem load -gui $FE; xschem netlist   \[sheetB.sch\]"] sheetE.spice [list [list {   [-> sheetE.sch]}] 0] sheetE.sch]
if {$WN ne {}} { close_win $WN } ; update
go $WA

into $WB ; to_line
set b [ctxs]
set r [typed "xschem load $FD"]
set WN [newest $b]
set tn {} ; foreach e [xschem windows] { if {[lindex $e 0] eq $WN} { set tn [lindex $e 1] } }
check "G2-2379 A TYPED LOAD ALONE, THE LOWER WINDOW CURRENT, TABS ON: the sheet comes up as a tab of the MAIN window; the echo ends with the sheet the line started on and the tag after it names the loaded sheet (the echo; the tags of the end; the window the new sheet is in; it is current)" \
  [list [lindex $r 0] [lindex [ended] 0] $tn [expr {$WN ne {} && [cur] eq $WN}]] [list [list "> xschem load -gui $FD   \[sheetB.sch\]"] [list {   [-> sheetD.sch]}] . 1]
if {$WN ne {}} { close_win $WN } ; update
go $WA

# a third window on the sheet that holds one block, to the right of the second
set b [ctxs] ; xschem new_schematic create_window {} $FT ; update
set WT [newest $b] ; set TT [winfo toplevel $WT]
lay $TT 480x300+870+400 ; raise $TT ; update ; after 200 ; update
go $WT ; set ::netlist_dir $SIM ; set ::local_netlist_dir 0
into $WT ; to_line ; clear_made
set r [typed {xschem select instance x1; xschem descend; xschem netlist}]
check "G3-2379 A WAY DOWN AND THEN A NETLIST IN ONE LINE, TYPED WITH THE UPPER SHEET'S WINDOW CURRENT: the echo ends with the upper sheet, the one netlist made is the block's, and the tag after the line's answer names the block's sheet (the echo; the netlists made; the tags of the end and the line before them; the window current after)" \
  [list [lindex $r 0] [made] [ended] [cur]] \
  [list [list {> xschem select instance x1; xschem descend; xschem netlist   [top2379.sch]}] blk2379.spice [list [list {   [-> blk2379.sch]}] 0] $WT]

set r [typed {xschem get schname}]
check "G4-2379 THE NEXT LINE, ONE LEVEL DOWN, MOVES NOWHERE: its echo ends with the sheet of the level the window is at, and no tag of an end follows" \
  [list $r [lindex [ended] 0]] [list [list [list {> xschem get schname   [blk2379.sch]}] $FK] {}]

set r [typed {xschem go_back; xschem get schname}]
check "G5-2379 A WAY UP AND THEN A QUESTION IN ONE LINE: the echo ends with the block's sheet, where the line started; the answer is the upper sheet's, and the tag after it names the upper sheet" \
  [list $r [ended]] [list [list [list {> xschem go_back; xschem get schname   [blk2379.sch]}] $FT] [list [list {   [-> top2379.sch]}] $FT]]

# a line that gives the sheet another file name (a file in the suite's own folder): the
# file is part of the place
set FZ [file join $FX hier top2379_as.sch]
set r [typed "xschem saveas $FZ schematic"]
check "G10-2379 A LINE THAT SAVES THE SHEET UNDER ANOTHER NAME: the echo ends with the name the sheet had when the line started, and the tag after the line names the new one (the echo; the tags of the end; the file is there; the window's sheet after)" \
  [list [lindex $r 0] [lindex [ended] 0] [file exists $FZ] [file tail [xschem get schname]]] \
  [list [list "> xschem saveas $FZ schematic   \[top2379.sch\]"] [list {   [-> top2379_as.sch]}] 1 top2379_as.sch]

# a line that closes its own window, two others left: the tag names the sheet of the
# window that is current after it, and the pane it is written in is the Command window's
into $WT ; to_line
set ::g6err {} ; catch {rename ::bgerror ::bgerror_2379} ; proc ::bgerror {m} { lappend ::g6err $m }
set r [typed "xschem new_schematic destroy $WT {}"] ; update ; after 200 ; update
set after_ [cur]
check "G6-2379 A LINE THAT CLOSES ITS OWN WINDOW, TWO OTHERS LEFT: the echo ends with the sheet of the window the line started in; that window is gone, the main window is current after the line and one tag names ITS sheet (the echo; the window is there; the window current after; the tags of the end; errors in the background)" \
  [list [lindex $r 0] [winfo exists $TT] $after_ [lindex [ended] 0] $::g6err] \
  [list [list "> xschem new_schematic destroy $WT {}   \[top2379_as.sch\]"] 0 $WA [list {   [-> sheetA.sch]}] {}]
catch {rename ::bgerror {}} ; catch {rename ::bgerror_2379 ::bgerror}
if {[lsearch -exact [ctxs] $WT] >= 0} { close_win $WT } ; update
go $WA

into .drw ; to_line ; clear_made
set r [typed "xschem new_schematic switch $WB; xschem netlist"]
check "G7-2379 A SWITCH TO THE OTHER WINDOW AND THEN A NETLIST IN ONE LINE, TYPED WITH THE UPPER WINDOW CURRENT: the echo ends with the upper window's sheet, the one netlist made is the lower window's sheet's, and the tag after the line's answer names that sheet (the echo; the netlists made; the tags of the end and the line before them; the window current after)" \
  [list [lindex $r 0] [made] [ended] [cur]] \
  [list [list "> xschem new_schematic switch $WB; xschem netlist   \[sheetA.sch\]"] sheetB.spice [list [list {   [-> sheetB.sch]}] 0] $WB]

into .drw ; to_line
set GONE "xschem new_schematic switch $WB; nosuch_2379 8"
set r [typed $GONE]
check "G8-2379 A LINE THAT MOVES THE PLACE AND THEN FAILS: its error follows the echo as any error does, the tag of where the line ended follows the error, and the line's own history holds the line as it was typed" \
  [list $r [ended] [lindex $::ciw_history end]] \
  [list [list [list "> $GONE   \[sheetA.sch\]"] {invalid command name "nosuch_2379"}] [list [list {   [-> sheetB.sch]}] {invalid command name "nosuch_2379"}] $GONE]

# ── C again, T: one window, tabs, a detached tab ──
# the second window is closed by a line typed with it current: ONE window is left
into $WB ; to_line
set r [typed "xschem new_schematic destroy $WB {}"] ; update ; after 200 ; update
check "G9-2379 A LINE THAT CLOSES ITS OWN WINDOW, THE MAIN WINDOW ALONE LEFT: the echo ends with the closed window's sheet, and the tag after the line names the main window's sheet, though one window is left (the echo; windows left; the window is there; the tags of the end)" \
  [list [lindex $r 0] [tops] [winfo exists $TB] [lindex [ended] 0]] [list [list "> xschem new_schematic destroy $WB {}   \[sheetB.sch\]"] 1 0 [list {   [-> sheetA.sch]}]]
if {[lsearch -exact [ctxs] $WB] >= 0} { close_win $WB } ; update
go $WA
into .drw ; to_line
set c2a [typed {xschem get instances}]
set b [ctxs] ; xschem new_schematic create {} $FC ; update
set WC [newest $b]
into .drw ; to_line ; set c2b [list [cur] [typed {xschem get schname}]]
go $WA ; update
into .drw ; to_line ; set c2c [list [cur] [typed {xschem get schname}]]
# a line that puts the other tab in front: the place moves, and nothing says so
set r [typed "xschem new_schematic switch $WC"]
set c2d [list [lindex $r 0] [lindex [ended] 0] [cur]]
go $WA ; update
check "C2-2379 ONE WINDOW AGAIN AFTER THE SECOND WAS CLOSED, THEN TWO TABS IN IT: the echo is the line and nothing more, and a line that puts the other tab in front gets no tag at either end (one tab; the second tab in front; the first tab in front; the line that changes the tab: its echo, the tags of an end, the tab in front after)" \
  [list [tops] $c2a $c2b $c2c $c2d] [list 1 [list [list {> xschem get instances}] 3] [list $WC [list [list {> xschem get schname}] $FC]] [list $WA [list [list {> xschem get schname}] $FA]] [list [list "> xschem new_schematic switch $WC"] {} $WC]]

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
    set ::wstep {a line typed with the main window current makes the Waveforms window current}
    set rc [typed "xschem new_schematic switch $vdrw"]
    set w1 [list $opened [tops] [expr {$c0 eq $vdrw}] [string match {Waveforms test_nfet_final (*)} $title] $ra $c1 $rb [lindex $rc 0] [lindex [ended] 0]]
  } err]} { set w1 "raised at the step `$::wstep`: $err" }
  after cancel $::wdead
  check "W1-2379 A REAL WAVEFORMS WINDOW BESIDE THE MAIN WINDOW (a session opened from a saved state, nothing simulated): a line typed with the Waveforms window current acts on its context, and the echo ends with the word Waveforms and the cell, without the state's name the title bar adds; one typed with the main window current ends with the main window's sheet; a line that makes the Waveforms window current is followed by a tag that names it the same way" \
    $w1 [list 1 2 1 1 [list [list {> xschem get instances   [Waveforms test_nfet_final]}] 0] $WA [list [list {> xschem get schname   [sheetA.sch]}] $FA] [list "> xschem new_schematic switch $vdrw   \[sheetA.sch\]"] [list {   [-> Waveforms test_nfet_final]}]]
}

t_finish
