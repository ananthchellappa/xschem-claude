## test_replay_stays_in_the_window_its_lines_left_2380.tcl -- issue 2380: while a log is being
## given again, its next line acts in the window the log's own lines left current.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_replay_stays_in_the_window_its_lines_left_2380
##
## WHAT WAS MET. A line of a log names no window: it acts in the current one. With two
## schematic windows a line of the log brought a form up (the text's form, the image's
## chooser) under a pointer that rested over the OTHER window's sheet; the form closed, and
## the crossing event of that sheet waited. The lines of a log run back to back and read no
## events, so the lines right after the form still acted in the log's window; the first line
## that read the editor's events while its window was not busy (`delay`, `update`) carried
## the crossing out, the other window became the current one, and every line after it acted
## on the other sheet. A pointer that moved onto the other sheet while such a line waited,
## and a click there, did the same.
##
## U  every arm: the note of a window that events took the place from (replay_hold_taken),
##    which command is a line of a log (replay_hold_line), the two sentences of a line that
##    was not carried out (replay_hold_stop); a replay with one window, and one whose lines
##    change the tab on purpose, as before.
## S  the session log on, a REAL pointer: a session of two windows typed in the Command
##    window (a wire in each, the text's form, a line that waits, two wires), and that
##    session's own lines given again with the pointer resting over the other window.
## F  a REAL pointer, logs written in the form a session writes: the text's form and the
##    image's chooser closed with the pointer over the other window's sheet; the pointer
##    that comes onto the other sheet while a line waits; a click there; two windows crossed
##    in one wait.
## K  while the line waits the window the hand went to stays the hand's.
## C  a line of the log that names a window, and a procedure of the log that makes another
##    window current, still go where they say after the pointer moved.
## N  outside a replay nothing is held (the same lines given to `source`).
## E  the note ends with the replay.
## H  the session log gains no line of a window from the way back.
## G  the window that cannot be made current again: the current window is busy; the log's
##    window was closed meanwhile. The replay stops with one sentence, the other sheet is
##    as it was.
## W  a Waveforms window is the other window: the pointer comes onto it while a line waits.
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
set S [test_scratch replay_window_2380]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc ::store_geom {args} {}
proc have {p} { return [expr {[llength [info procs $p]] > 0}] }

# THE FIXTURE: three empty sheets in the suite's own folder, and the logs the rows give
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX ; file mkdir [file join $S logs]
foreach n {A B C} { set F$n [file join $FX sheet$n.sch] ; wfile [set F$n] $head }
proc mklog {name lines} { set p [file join $::S logs $name.log] ; wfile $p [join $lines \n] ; return $p }

proc cur {} { return [xschem get current_win_path] }
proc go {w} { if {[cur] ne $w} { xschem new_schematic switch $w } }
proc ctxs {} { set o {} ; foreach e [xschem windows] { lappend o [lindex $e 0] } ; return $o }
proc newest {before} {
  set o {}
  foreach e [xschem windows] { if {[lsearch -exact $before [lindex $e 0]] < 0} { set o [lindex $e 0] } }
  return $o
}
# the note the replay keeps (none on a build that has no such note)
proc mark {} { return [expr {[info exists ::replay_hold_mark] ? $::replay_hold_mark : {}}] }
# a sheet as the window holds it: its wires, the count of its texts
proc wires {w} {
  go $w
  set o {} ; set n [xschem get wires]
  for {set i 0} {$i < $n} {incr i} { catch {lappend o [lrange [xschem wire_coord $i] 0 3]} }
  return [lsort $o]
}
proc texts {w} { go $w ; return [xschem get texts] }
# a sheet as its FILE holds it after a save: the places of its wires
proc saved {w} {
  go $w ; catch {xschem save}
  set f [xschem get schname] ; set o {}
  if {[catch {open $f r} fd]} { return "cannot read $f" }
  foreach l [split [read $fd] \n] { if {[string match {N *} $l]} { lappend o [lrange $l 1 4] } }
  close $fd
  return [lsort $o]
}
# every open sheet empty again, in its window and in its file, nothing in hand
proc fresh {} {
  foreach w [ctxs] {
    go $w
    catch {xschem abort_operation}
    catch {xschem unselect_all} ; catch {xschem select_all} ; catch {xschem delete}
    catch {xschem set semaphore 0}
    catch {xschem set_modify 1} ; catch {xschem save} ; catch {xschem set_modify 0}
  }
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
check "U0-2380 THE THREE PROCEDURES OF THE RULE ARE THERE (the note, the test of a line, the sentence)" \
  [list [have replay_hold_taken] [have replay_hold_line] [have replay_hold_stop]] {1 1 1}

set u1 {no proc}
if {[have replay_hold_taken]} {
  set was $::replay_files_under_way
  set ::replay_hold_mark {}
  set a0 [replay_hold_taken 3 5 a.sch] ; set m0 [mark]
  set ::replay_files_under_way {{stand-in 1}}
  set a1 [replay_hold_taken 3 5 a.sch] ; set m1 [mark]
  set a2 [replay_hold_taken 5 7 b.sch] ; set m2 [mark]
  set a3 [replay_hold_taken 7 3 c.sch] ; set m3 [mark]
  set a4 [replay_hold_taken 4 6 d.sch] ; set m4 [mark]
  set a5 [replay_hold_taken 9 2 e.sch] ; set m5 [mark]
  set ::replay_files_under_way $was ; set ::replay_hold_mark {}
  set u1 [list $a0 $m0 $a1 $m1 $a2 $m2 $a3 $m3 $a4 $m4 $a5 $m5]
}
check "U1-2380 THE NOTE: with no log being given again an event that leaves another window current leaves no note; while one is, the note holds the window the events took the place from, the window they left it in and the first one's sheet; a second event that goes on from there moves the second window alone; events that end where they began leave no note; an event that starts from another window than the note's second begins a new note (the answer and the note, six times)" \
  $u1 [list 0 {} 1 {3 5 a.sch} 1 {3 7 a.sch} 0 {} 1 {4 6 d.sch} 1 {9 2 e.sch}]

set u2 {no proc}
if {[have replay_hold_line]} {
  set was $::replay_files_under_way
  set ::replay_hold_mark {}
  set l0 [replay_hold_line]
  set ::replay_hold_mark {3 5 a.sch}
  set l1 [replay_hold_line]
  set ::replay_files_under_way {{stand-in 1}}
  set l2 [replay_hold_line]
  set ::replay_hold_mark {}
  set l3 [replay_hold_line]
  set ::replay_files_under_way $was ; set ::replay_hold_mark {}
  set u2 [list $l0 $l1 $l2 $l3]
}
check "U2-2380 WHICH COMMAND IS A LINE OF A LOG: with no log being given again the answer is -1, with a note or with none; while one is being given and a note stands, a command of this suite's own file (no file of a replay) is no line of a log; with no note the answer is -1 again" \
  $u2 {-1 -1 0 -1}

set u3 {no proc}
if {[have replay_hold_stop]} {
  set ::replay_hold_mark {3 5 /w/sheetA.sch}
  set rg [catch {replay_hold_stop {xschem wire 0 0 10 0} gone /w/sheetB.sch} sg]
  set rb [catch {replay_hold_stop {xschem wire 0 0 10 0} busy /w/sheetB.sch} sb]
  set ::replay_hold_mark {}
  set rn [catch {replay_hold_stop {xschem wire 0 0 10 0} gone {}} sn]
  catch {update idletasks}
  set u3 [list $rg [string match {xschem wire 0 0 10 0: the line was not carried out. *(/w/sheetB.sch)*(/w/sheetA.sch) was closed*Nothing was changed by this line. Open that sheet again*by hand.} $sg] \
               $rb [string match {xschem wire 0 0 10 0: the line was not carried out. *(/w/sheetB.sch)*(/w/sheetA.sch) could not be made current again: a command is still under way*Nothing was changed by this line. End that command*by hand.} $sb] \
               $rn [string match {*(another window), and the window the log's lines were working in was closed*} $sn]]
}
check "U3-2380 THE SENTENCE OF A LINE THAT WAS NOT CARRIED OUT: it raises; it begins with the line; it names the window that is current and the sheet the log was working in; it says what was found (that window was closed; the current window is busy), that nothing was changed by the line, and what to do; a note with no sheet names no sheet" \
  $u3 {1 1 1 1 1 1}

set log [mklog u4 [list {xschem wire 0 -500 100 -500} {xschem text 300 -300 0 0 hello {} 0.4 1} {xschem wire 0 -600 100 -600}]]
set r [rp $log]
check "U4-2380 ONE WINDOW, AS BEFORE: a log of two wires and a text given again draws them, answers 1 and leaves no note" \
  [list $r [wires $WA] [texts $WA] [mark]] [list 1 {{0 -500 100 -500} {0 -600 100 -600}} 1 {}]
fresh

set b [ctxs]
set log [mklog u5 [list [list xschem new_schematic create {} $FC] {xschem wire 0 -500 100 -500} [list xschem new_schematic switch $WA $FA] {xschem wire 0 -600 100 -600}]]
set r [rp $log]
set WT [newest $b]
check "U5-2380 A LOG WHOSE LINES CHANGE THE TAB ON PURPOSE, AS BEFORE: the line that makes a tab draws its wire there, the tab's own line of the first sheet draws the next wire in the first sheet (the answer; a tab was made; the new tab's wires; the first sheet's)" \
  [list $r [expr {$WT ne {}}] [expr {$WT ne {} ? [wires $WT] : {}}] [wires $WA]] [list 1 1 {{0 -500 100 -500}} {{0 -600 100 -600}}]
fresh
if {$WT ne {}} { catch { go $WT ; xschem set_modify 0 ; xschem new_schematic destroy $WT {} } ; catch {update} }
go $WA

if {!$GUI} {
  puts "skip: S0-2380 S1-2380 F1-2380 to F5-2380 X1-2380 K1-2380 C1-2380 C2-2380 N1-2380 E1-2380 H1-2380 G1-2380 G2-2380 W1-2380 two schematic windows, a real pointer, the forms and the Command window (no display: there are no separate windows and no pointer)"
  t_finish
}

# ── the display: two schematic windows, the Command window, a real pointer ──
if {![winfo exists .ciw]} { catch {ciw_create} ; update }
set ptr0 [winfo pointerxy .]
set b [ctxs] ; xschem new_schematic create_window {} $FB ; update
set WB [newest $b]
set TB [winfo toplevel $WB]
proc lay {top geom} { wm geometry $top $geom ; update ; after 200 ; update }
lay . 820x300+20+0 ; lay $TB 820x300+20+400 ; lay .ciw 480x280+870+20
raise . ; raise $TB ; raise .ciw ; update ; after 200 ; update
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
# into a window's drawing area: that window is the current one then (a pointer that rests
# there already gets no crossing event: it leaves for the corner of the screen first)
proc into {cv} {
  lassign [centre $cv] x y
  if {[under] eq $cv} { warp_to [expr {[winfo screenwidth .] - 3}] [expr {[winfo screenheight .] - 3}] }
  warp_to $x $y ; walk_to [expr {$x + 30}] $y
}
# the pointer to the Command window's line, and a click there
proc to_line {} {
  lassign [centre .ciw.c.e] cx cy
  walk_to $cx $cy ; click_here .ciw.c.e
}
# A LINE TYPED IN THE COMMAND WINDOW: the text in its line, the keyboard there, Return
proc typed {text} {
  set e .ciw.c.e
  focus -force $e ; update
  $e delete 1.0 end ; $e insert end $text
  set h [llength $::ciw_history] ; set last [lindex $::ciw_history end]
  event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
  # (a key that did not arrive: the line is carried out by the proc the key runs)
  if {[string trim [$e get 1.0 end-1c]] eq $text && [llength $::ciw_history] == $h && $last ne $text
      && !([info exists ::ciw_exec_under_way] && $::ciw_exec_under_way)} { ciw_exec ; update }
}
# THE HAND AT A FORM OF A LINE: it waits for the text's form or the image's chooser, notes
# whether the form lies under the pointer, and leaves it with the pointer where it rests:
# the text's form by a key (Escape; with `ok` a text and Shift-Return), the chooser by its
# corner. Nothing reads the editor's events between the form's end and the line's.
set ::hand {}
proc hand_form {how {n 0}} {
  set w {}
  if {[winfo exists .dialog]} { set w .dialog }
  foreach t [winfo children .] { if {[winfo exists $t] && [winfo class $t] eq {TkFDialog} && [winfo ismapped $t]} { set w $t } }
  if {$w eq {}} {
    if {$n < 150} { after 100 [list hand_form $how [expr {$n + 1}]] } else { lappend ::hand {no form came} }
    return
  }
  update
  if {$w ne {.dialog}} {
    # the pointer moves a little on the other sheet while the chooser holds it
    lassign [winfo pointerxy .] px py ; warp_to [expr {$px + 12}] [expr {$py + 6}]
    lappend ::hand [list [winfo class $w] [cur]]
    uplevel #0 [wm protocol $w WM_DELETE_WINDOW]
    return
  }
  lappend ::hand [list [wm title .dialog] [string match .dialog* [under]] [cur]]
  focus -force .dialog.f2.txt ; update
  if {$how eq {ok}} {
    .dialog.f2.txt delete 1.0 end ; .dialog.f2.txt insert 1.0 hello
    event generate .dialog.f2.txt <KeyPress> -keysym Return -state 1
    if {[winfo exists .dialog]} { .dialog.buttons.ok invoke }
  } else {
    event generate .dialog.f2.txt <KeyPress> -keysym Escape
    if {[winfo exists .dialog]} { .dialog.buttons.cancel invoke }
  }
}
# the lines the Command window's pane gained since `from`
proc pane_end {} { return [lindex [split [.ciw.l.t index end-1c] .] 0] }
proc pane_since {from} { return [split [string trimright [.ciw.l.t get $from.0 end]] \n] }
proc stopped_line {from} { foreach l [pane_since $from] { if {[string match {# replay STOPPED in *} $l]} { return $l } } ; return {} }
# the short line where the designer looks: the status line of the current window, written at
# the second idle round after the door has ended
proc short_line {} { catch {update idletasks} ; catch {update idletasks} ; set s {} ; catch {set s [xschem get statusmsg]} ; return $s }
set SHORT {The replay stopped: its window could not be made current again; see the Command window}
set LOGF {} ; catch {set LOGF [xschem get actionlog_filename]}
set LOGON [expr {$LOGF ne {} && [file exists $LOGF]}]
proc log_size {} { catch {update idletasks} ; return [file size $::LOGF] }
proc log_since {n} {
  set fd [open $::LOGF r] ; fconfigure $fd -translation binary ; seek $fd $n ; set d [read $fd] ; close $fd
  return $d
}

set a1 {0 -500 100 -500} ; set a2 {0 -600 100 -600} ; set a3 {0 -700 100 -700}
set b0 {0 -400 100 -400}
set f1 $a1 ; set f2 $a2 ; set f3 $a3 ; set g0 $b0

# ── S: a session's own log ──
if {!$LOGON} {
  puts "skip: S0-2380 S1-2380 H1-2380 the session's own log given again, and what the log gains (the session log is off: run with --logdir)"
} else {
  fresh
  go $WA ; xschem set cadsnap 10
  set n0 [log_size]
  # the lower window first: the pointer onto its sheet, then to the Command window
  into $WB ; to_line ; set c1 [cur]
  typed {xschem wire 0 -400 100 -400}
  # the upper window: its sheet, the Command window to its right
  into $WA ; to_line ; set c2 [cur]
  typed {xschem wire 0 -500 100 -500}
  set ::hand {} ; after 300 [list hand_form esc]
  typed {xschem place_text}
  typed {delay 300}
  typed {xschem wire 0 -600 100 -600}
  typed {xschem wire 0 -700 100 -700}
  update
  set piece [log_since $n0]
  set sessA [saved $WA] ; set sessB [saved $WB]
  set lines {}
  foreach l [split $piece \n] { if {$l ne {} && ![string match {#*} $l]} { lappend lines $l } }
  check "S0-2380 THE SESSION: two windows, a wire typed with the lower one current, a wire typed with the upper one current, the text's form (left), a line that waits (delay), two wires: the log holds each window's own line before the first line carried out in it, the form's line and the line that waits, and the sheets hold what was typed for them (the window current at the first line, at the second; the form that came; the log's lines; the upper sheet's file, the lower one's)" \
    [list $c1 $c2 [lindex [lindex $::hand 0] 0] $lines $sessA $sessB] \
    [list $WB $WA {Enter text} [list "xschem new_schematic switch $WB $FB" {xschem wire 0 -400 100 -400} "xschem new_schematic switch $WA $FA" {xschem wire 0 -500 100 -500} {xschem place_text} {delay 300} {xschem wire 0 -600 100 -600} {xschem wire 0 -700 100 -700}] \
          [list $f1 $f2 $f3] [list $g0]]
  # those lines given again on the sheets as they were before, the pointer resting over the
  # lower window's sheet: the form comes up under it
  set log [file join $S logs session.log] ; set fd [open $log w] ; fconfigure $fd -translation binary ; puts -nonewline $fd $piece ; close $fd
  fresh
  into $WB
  set ::hand {} ; after 300 [list hand_form esc]
  set r [rp $log]
  check "S1-2380 THE SESSION'S OWN LINES GIVEN AGAIN, THE POINTER RESTING OVER THE OTHER WINDOW'S SHEET WHEN THE FORM CLOSES: each sheet ends as the session left it. The form of the replayed line comes up under the pointer, over the lower window's sheet, and is left; the line that waits reads that sheet's crossing event; the two wires after it are drawn in the upper sheet all the same (the answer; the form lay under the pointer and the upper window was current; the upper sheet's file, the lower one's)" \
    [list $r [lrange [lindex $::hand 0] 0 1] [expr {[lindex [lindex $::hand 0] 2] eq $WA}] [saved $WA] [saved $WB]] [list 1 {{Enter text} 1} 1 $sessA $sessB]
}

# ── F: logs written in the form a session writes ──
fresh
into $WB
set ::hand {} ; after 300 [list hand_form ok]
set log [mklog f1 [list [list xschem new_schematic switch $WA $FA] {xschem wire 0 -500 100 -500} {xschem place_text} {xschem abort_operation 1} {xschem text 300 -300 0 0 hello {} 0.4 1} {delay 300} {xschem wire 0 -600 100 -600} {xschem wire 0 -700 100 -700}]]
set r [rp $log]
check "F1-2380 THE TEXT'S FORM ANSWERED WITH THE POINTER OVER THE OTHER WINDOW'S SHEET: the lines after it are carried out in the log's window (a wire, the text's form answered with a text, the text put down by its own line, a line that waits, two wires: the answer; the form lay under the pointer; the log's sheet holds the three wires and the text, in the window and in its file; the other sheet holds nothing)" \
  [list $r [lrange [lindex $::hand 0] 0 1] [wires $WA] [texts $WA] [saved $WA] [wires $WB] [texts $WB]] [list 1 {{Enter text} 1} [list $a1 $a2 $a3] 1 [list $f1 $f2 $f3] {} 0]

fresh
into $WB
set ::hand {} ; after 300 [list hand_form esc]
set log [mklog f2 [list [list xschem new_schematic switch $WA $FA] {xschem wire 0 -500 100 -500} {xschem place_text} {delay 300} {xschem wire 0 -600 100 -600} {xschem wire 0 -700 100 -700}]]
set r [rp $log]
check "F2-2380 THE TEXT'S FORM LEFT WITH THE POINTER OVER THE OTHER WINDOW'S SHEET: the same (the answer; the log's sheet; the other sheet)" \
  [list $r [wires $WA] [wires $WB]] [list 1 [list $a1 $a2 $a3] {}]

fresh
into $WB
set ::hand {} ; after 300 [list hand_form leave]
set log [mklog f3 [list [list xschem new_schematic switch $WA $FA] {xschem wire 0 -500 100 -500} {xschem add_image} {delay 300} {xschem wire 0 -600 100 -600} {xschem wire 0 -700 100 -700}]]
set r [rp $log]
check "F3-2380 THE IMAGE'S CHOOSER LEFT WITH THE POINTER OVER THE OTHER WINDOW'S SHEET: the same (the answer; the chooser came and the log's window was current; the log's sheet; the other sheet)" \
  [list $r $::hand [wires $WA] [wires $WB]] [list 1 [list [list TkFDialog $WA]] [list $a1 $a2 $a3] {}]

set waits [list [list xschem new_schematic switch $WA $FA] {xschem wire 0 -500 100 -500} {delay 700} {xschem wire 0 -600 100 -600} {xschem wire 0 -700 100 -700}]
fresh
into $WA
set ::hand {} ; after 150 { into $::WB ; lappend ::hand [cur] }
set r [rp [mklog f4 $waits]]
check "F4-2380 THE POINTER COMES ONTO THE OTHER WINDOW'S SHEET WHILE A LINE WAITS: that window is the current one while the line waits, and the lines after it are carried out in the log's window (the answer; the window current after the pointer came; the log's sheet; the other sheet)" \
  [list $r $::hand [wires $WA] [wires $WB]] [list 1 [list $WB] [list $a1 $a2 $a3] {}]

fresh
into $WA
set ::hand {} ; after 150 { into $::WB ; walk_to [expr {[winfo rootx $::WB] + 14}] [expr {[winfo rooty $::WB] + 14}] ; click_here $::WB ; lappend ::hand [cur] }
set r [rp [mklog f5 $waits]]
check "F5-2380 A CLICK ON THE OTHER WINDOW'S SHEET WHILE A LINE WAITS: the same (the answer; the window current after the click; the log's sheet; the other sheet)" \
  [list $r $::hand [wires $WA] [wires $WB]] [list 1 [list $WB] [list $a1 $a2 $a3] {}]

# a third schematic window, to the right of the lower one
set b [ctxs] ; xschem new_schematic create_window {} $FC ; update
set WC [newest $b]
set TC [winfo toplevel $WC]
lay $TC 600x300+870+400 ; raise $TC ; update ; after 200 ; update
fresh
into $WA
set ::hand {} ; after 150 { into $::WB ; lappend ::hand [cur] ; into $::WC ; lappend ::hand [cur] }
set r [rp [mklog x1 $waits]]
check "X1-2380 TWO OTHER WINDOWS CROSSED IN ONE WAIT: the lines after it are carried out in the log's window, not in the first window the pointer crossed (the answer; the windows current on the pointer's way; the log's sheet; the second window's; the third's)" \
  [list $r $::hand [wires $WA] [wires $WB] [wires $WC]] [list 1 [list $WB $WC] [list $a1 $a2 $a3] {} {}]

# ── K: while the line waits ──
fresh
into $WA
set ::hand {} ; after 150 { into $::WB ; lappend ::hand [cur] [xschem get schname] ; xschem wire 0 -900 100 -900 ; lappend ::hand [cur] }
set r [rp [mklog k1 $waits]]
check "K1-2380 WHILE THE LINE WAITS THE WINDOW THE HAND WENT TO STAYS THE HAND'S: a command that is no line of the log (asked and carried out there while the line waits) acts in that window, and the log's lines after the wait in the log's (the answer; the window and the sheet asked while the line waits, the window after a wire drawn there; the log's sheet; the other sheet)" \
  [list $r $::hand [wires $WA] [wires $WB]] [list 1 [list $WB $FB $WB] [list $a1 $a2 $a3] [list {0 -900 100 -900}]]

# ── C: lines that change the window on purpose ──
fresh
into $WA
set ::hand {} ; after 150 { into $::WC ; lappend ::hand [cur] }
set log [mklog c1 [list [list xschem new_schematic switch $WA $FA] {xschem wire 0 -500 100 -500} {delay 700} [list xschem new_schematic switch $WB $FB] {xschem wire 0 -400 100 -400} [list xschem new_schematic switch $WA $FA] {xschem wire 0 -600 100 -600}]]
set r [rp $log]
check "C1-2380 A LINE THAT NAMES A WINDOW STILL GOES WHERE IT SAYS: after the pointer came onto a third window's sheet while a line waited, the window's own line of the second window is carried out, the wire after it is drawn there, and the next window's line goes back (the answer; the window current after the pointer came; the first sheet; the second; the third)" \
  [list $r $::hand [wires $WA] [wires $WB] [wires $WC]] [list 1 [list $WC] [list $a1 $a2] [list $b0] {}]

proc t2380_to {w} { xschem new_schematic switch $w }
fresh
into $WA
set ::hand {} ; after 150 { into $::WB ; lappend ::hand [cur] }
set log [mklog c2 [list [list xschem new_schematic switch $WA $FA] {xschem wire 0 -500 100 -500} {delay 700} [list t2380_to $WC] {xschem wire 0 -600 100 -600}]]
set r [rp $log]
check "C2-2380 A PROCEDURE OF THE LOG THAT MAKES A WINDOW CURRENT AFTER THE POINTER MOVED IS NOT UNDONE: the wire after it is drawn in the window the procedure went to (the answer; the window current after the pointer came; the first sheet; the second; the third)" \
  [list $r $::hand [wires $WA] [wires $WB] [wires $WC]] [list 1 [list $WB] [list $a1] {} [list $a2]]

# ── N: outside a replay ──
fresh
into $WA
set ::hand {} ; after 150 { into $::WB ; lappend ::hand [cur] }
set log [mklog n1 $waits]
set rc [catch {uplevel #0 [list source $log]} r]
check "N1-2380 OUTSIDE A REPLAY NOTHING IS HELD: the same lines given to `source` are carried out in the window the pointer made current, as ever, and no note is kept (no error; the window current after the pointer came; the first sheet; the second; the note)" \
  [list $rc $::hand [wires $WA] [wires $WB] [mark]] [list 0 [list $WB] [list $a1] [list $a2 $a3] {}]

# ── E: the note ends with the replay ──
fresh
into $WA
set ::hand {} ; after 150 { into $::WB ; lappend ::hand [cur] }
set r1 [rp [mklog e1 [list [list xschem new_schematic switch $WA $FA] {xschem wire 0 -500 100 -500} {delay 700}]]]
update ; after 100 ; update
set m1 [mark] ; set c1 [cur]
set r2 [rp [mklog e1b [list {xschem wire 0 -600 100 -600}]]]
check "E1-2380 THE NOTE ENDS WITH THE REPLAY: a log whose LAST line waits while the pointer comes onto the other sheet leaves no note; after it the pointer decides (the other window is current), and a second log given then is carried out there (the answers; the note; the window current after the first log; the first sheet; the second)" \
  [list $r1 $r2 $m1 $c1 [wires $WA] [wires $WB]] [list 1 1 {} $WB [list $a1] [list $a2]]

# ── H: the session log ──
if {$LOGON} {
  fresh
  into $WA
  set n0 [log_size]
  set ::hand {} ; after 150 { into $::WB ; lappend ::hand [cur] }
  set r [rp [mklog h1 $waits]]
  set got {}
  foreach l [split [log_since $n0] \n] { if {[string match {*new_schematic*} $l] || [string match {*xschem switch*} $l]} { lappend got $l } }
  check "H1-2380 THE WAY BACK WRITES NO LINE: the session log gains no line of a window while the replay goes back to its window (the answer; the window current after the pointer came; the log's sheet; the lines of a window the session log gained)" \
    [list $r $::hand [wires $WA] $got] [list 1 [list $WB] [list $a1 $a2 $a3] {}]
}

# ── G: the window that cannot be made current again ──
fresh
into $WA
set p0 [pane_end]
set ::hand {} ; after 150 { into $::WB ; xschem set semaphore 1 ; lappend ::hand [cur] [xschem get semaphore] }
set r [rp [mklog g2 $waits]]
set st [stopped_line $p0] ; set sl [short_line]
catch { go $WB } ; catch { xschem set semaphore 0 }
foreach w [ctxs] { catch { xschem new_schematic switch $w ; xschem set semaphore 0 } }
check "G2-2380 THE WINDOW THAT IS CURRENT IS BUSY AND LETS NOTHING GO: the replay stops at the first line after the wait with the sentence, in the Command window, and nothing is drawn on the other sheet (the answer; the window current and its mark while the line waits; the stop names the line, what was found and the cure; the short line; the log's sheet holds the wire of before the wait; the other sheet nothing)" \
  [list $r $::hand [string match "# replay STOPPED in *: xschem wire 0 -600 100 -600: the line was not carried out. While the replay waited, another window became the current one ($FB), and the window the log's lines were working in ($FA) could not be made current again: a command is still under way in the window that is current. Nothing was changed by this line. End that command, click on the sheet the log was working in, then give the lines from this one on by hand." $st] $sl [wires $WA] [wires $WB]] \
  [list 0 [list $WB 1] 1 $SHORT [list $a1] {}]

# the log works in the lower window; while its line waits the pointer comes onto the upper
# window's sheet and the lower window is closed by its corner (its sheet is saved: no box)
fresh
into $WB
set p0 [pane_end]
set ::hand {} ; after 150 { into $::WA ; lappend ::hand [cur] ; uplevel #0 [wm protocol $::TB WM_DELETE_WINDOW] ; update ; lappend ::hand [winfo exists $::TB] [cur] }
set log [mklog g1 [list [list xschem new_schematic switch $WB $FB] {xschem wire 0 -500 100 -500} {xschem save} {delay 900} {xschem wire 0 -600 100 -600} {xschem wire 0 -700 100 -700}]]
set r [rp $log]
set st [stopped_line $p0] ; set sl [short_line]
set fb {} ; catch { set fd [open $FB r] ; foreach l [split [read $fd] \n] { if {[string match {N *} $l]} { lappend fb [lrange $l 1 4] } } ; close $fd }
check "G1-2380 THE LOG'S WINDOW WAS CLOSED WHILE ITS LINE WAITED: the replay stops at the first line after the wait with the sentence, and nothing is drawn on the other sheet (the answer; the window current after the pointer came, the closed window gone, the window current after the close; the stop names the line, what was found and the cure; the short line; the other sheet in its window and in its file; the closed window's file holds the wire of before the wait)" \
  [list $r $::hand [string match "# replay STOPPED in *: xschem wire 0 -600 100 -600: the line was not carried out. While the replay waited, another window became the current one ($FA), and the window the log's lines were working in ($FB) was closed: this line would be carried out on another sheet. Nothing was changed by this line. Open that sheet again, click on it, then give the lines from this one on by hand." $st] $sl [wires $WA] [saved $WA] $fb] \
  [list 0 [list $WA 0 $WA] 1 $SHORT {} {} [list $f1]]

catch { go $WC ; xschem set_modify 0 ; xschem new_schematic destroy $WC {} } ; catch {update}
fresh

# ── W: a Waveforms window is the other window ──
# a session opened from a saved state of the library's own test cell (nothing is simulated),
# its window below the main window. A deadman names the step that stood and ends the suite.
set stf [file join [file normalize [file join $here .. ..]] sky130A xschem_libs sky130_tests test_nfet_final ngspice_state1 test_nfet_final.state]
if {![file exists $stf] || ![llength [info commands ::ase::state_load]] || ![llength [info commands ::wviewer::open]]} {
  puts "skip: W1-2380 a Waveforms window as the other window (the saved state of the library's test cell, or the session's commands, are not here)"
} else {
  set ::wstep {the start}
  set ::wdead [after 90000 {
    check "W1-2380 A WAVEFORMS WINDOW AS THE OTHER WINDOW: the row stood at the step `$::wstep` (grab: [grab current])" stood {}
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
    set vtop [wviewer::window_for $tok] ; set ::VD $vtop.drw
    set ::wstep {the windows are laid out}
    lay $vtop 820x330+20+400 ; raise . ; raise $vtop ; update ; after 300 ; update
    set ::wstep {the log is given again and the pointer comes onto the Waveforms window}
    into $WA
    set ::hand {} ; after 150 { into $::VD ; lappend ::hand [cur] }
    set r [rp [mklog w1 $waits]]
    set c1 [cur]
    set w1 [list $opened $r $::hand $c1 [wires $WA]]
  } err]} { set w1 "raised at the step `$::wstep`: $err" }
  after cancel $::wdead
  check "W1-2380 THE POINTER COMES ONTO A WAVEFORMS WINDOW WHILE A LINE WAITS (a session opened from a saved state, nothing simulated): the Waveforms window is the current one while the line waits, and the lines after it are carried out in the log's window, not on the Waveforms window's own context (the window came; the answer; the window current after the pointer came; the window current after the last line; the log's sheet)" \
    $w1 [list 1 1 [list $::VD] $WA [list $a1 $a2 $a3]]
}

# the suite leaves the pointer where it found it
catch { warp_to {*}$ptr0 }
t_finish
