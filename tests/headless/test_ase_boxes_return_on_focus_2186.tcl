## Issue 2186 -- the box `Discard unsaved edits of this session and load …?` starts with
## the keyboard on `Cancel`, and in the boxes that start on `Cancel` Return answers the
## button that holds the keyboard.
##
## The box of Session > `Load State` came up with the keyboard on `OK`: one Return right
## after the browser's `OK` dropped the session's unsaved edits. It now starts on
## `Cancel`, as the overwrite box of Session > `Save State` and the two Results boxes
## (issue 2132). And in those four boxes Return cancelled wherever the keyboard was,
## also after Tab had taken it to `OK`: Return now presses the button that holds the
## keyboard; the first Return, where the box starts, still cancels
## (doc/claude/issues/2186-*.md; the cards `the-box-discard-unsaved-edits-and-load-
## starts-on-ok-and-one-return-drops-the-sessions-edits`, `cancel`, and `return-with-the-
## keyboard-on-ok-after-a-tab-cancels-in-the-boxes-that-start-on-cancel`, `ok-on-ok`).
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_boxes_return_on_focus_2186
##
##   J2186-G1  with no session window nothing is asked and nothing raises; the safe start
##             of a box that is not there answers nothing (both arms)
##   J2186-L1  Load State on a session with unsaved edits, a state chosen, OK: the box comes
##             up with the keyboard on `Cancel`; Return: the box goes, the edits are there
##   J2186-L2  the same box, Tab (the keyboard is on `OK`), Return: the state is loaded
##   J2186-L3  the same box: Tab and Tab again (back on `Cancel`), Return: nothing is
##             loaded; Escape with the keyboard on `OK`: nothing is loaded; a click on `OK`
##             loads
##   J2186-D1  Results > Delete…, a row, `Delete`: Return cancels (the result is there);
##             asked again, Tab, Return: it is deleted and the dialog says so
##   J2186-R1  Results > Save…, a name that exists, Return, then Tab, Return in the box:
##             the saved result is written over
##   J2186-S1  Session > Save State over another state: Return in the box writes nothing;
##             asked again, Tab, Return: that state's file is written
## RED FIRST on the code before the repair (this suite with a copy of that source folder
## as XSCHEM_SHAREDIR): L1 (the keyboard on `OK`; Return loaded the state and the edit
## was gone), L2 (Tab went to `Cancel`), L3, D1, R1, S1 (Return on `OK` cancelled). G1
## is a guard, green before and after.
## The rows need windows and a window manager that gives a new box the keyboard: without
## them one `skip:` line names them.

source [file join [file dirname [info script]] scratch.tcl]
set suite_tag boxreturn2186
source [file join [file dirname [info script]] session_boxes_fixture_2130.tcl]

if {[catch {
sb_setup
library_new_view glib bench ngspice_state2 ngspice_state2
set P2 [xschem cellview_path glib/bench ngspice_state2]
if {$P2 eq {}} { error "fixture: the second state view did not resolve" }
proc t_bytes {p} { set f [::open $p rb] ; set d [read $f] ; ::close $f ; return $d }

check "J2186-G1 for a session with no window: OK of Load State asks nothing and raises nothing,\
 the box is not made, and the safe start of a box that is not there answers nothing" \
  [list [t_ans ase::ui::load_state_ok $gkey] \
        [t_ans ase::ui::confirm $gkey {Load State} {Discard?} {set ::t_never 1} .nosuchwindow] \
        [t_ans ase::ui::confirm_safe_default {}] [info exists ::t_never]] {{} {} {} 0}

if {!$HAVEX} {
  puts "skip: J2186-L1 J2186-L2 J2186-L3 J2186-D1 J2186-R1 J2186-S1 the four boxes on a display (no DISPLAY)"
} else {
sb_window
set RD [file join $scratch rp6dir]
## the session given an unsaved edit (another folder for its saved results)
proc t_edit {} {
  global gkey RD
  set st [ase::session_state $gkey]
  dict set st results_dir $RD
  ase::session_update $gkey $st
  return [ase::session_dirty $gkey]
}
proc t_edited {} { global gkey RD ; return [expr {[ase::state_get [ase::session_state $gkey] results_dir] eq $RD}] }
## Session > Load State: the browser, the session's own state chosen, its OK; 1 when the
## box is on the screen and stands still
proc t_lask {} {
  global gkey gtop bx
  catch {destroy $bx} ; update
  ase::ui::load_state_dialog $gkey ; update
  set lw $gtop.loadst
  t_until [list winfo ismapped $lw] 8000
  set lb $lw.pw.view.lb
  $lb selection clear 0 end ; $lb selection set [lsearch -exact [$lb get 0 end] ngspice_state1] ; update
  ase::ui::load_state_ok $gkey
  set up [t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000] ; update
  if {$up} { t_settled $bx }
  return $up
}
## the keyboard taken to the other button with Tab, as a designer does; the button that
## holds it then ({} when Tab did not move it within the bound)
proc t_tab {to} {
  t_key Tab
  if {[t_until [list expr "\[t_kb\] eq {$to}"] 3000]} { return $to }
  return "not-$to:[t_kb]"
}
## a throwaway box of the same making, to learn whether this display's window manager
## gives a new box the keyboard
foreach n {first second} { t_mk $n }
sb_rdel
t_ask first
set HAVEKB [t_box_has_kb]
catch {destroy $bx} ; update
if {!$HAVEWM || !$HAVEKB} {
  puts "skip: J2186-L1 J2186-L2 J2186-L3 J2186-D1 J2186-R1 J2186-S1 no window manager on this display gives a new box the keyboard (window manager live: $HAVEWM; the box got the keyboard: $HAVEKB)"
} else {

## ── D1: Results > Delete… ─────────────────────────────────────────────────────────
set up [t_ask first]
t_box_has_kb
set kb [t_kb]
t_key Return
set d1 [list $up $kb [t_box_gone] [t_there first]]
set up [t_ask first]
t_box_has_kb
lappend d1 $up [t_tab proceed]
t_key Return
lappend d1 [t_box_gone] [t_there first] [t_there second] [$dw.status cget -text]
catch {destroy $bx} ; update
ase::ui::rdel_close $gkey ; update
check "J2186-D1 Results > Delete…, a row, `Delete`: the keyboard is on `Cancel` and Return deletes\
 nothing; asked again, Tab (on `OK`), Return: the result is deleted, the other one is not,\
 and the dialog says so (the box up; the keyboard; gone; the result there; the box up; the\
 keyboard after Tab; gone; the result there; the other there; the dialog's line)" \
  $d1 {1 cancel 1 1 1 proceed 1 0 1 {Deleted 1 saved result.}}

## ── R1: Results > Save… over a saved result ───────────────────────────────────────
t_ans ase::ui::do_run $gkey
t_until {expr {[ase::ui::run_busy $::gkey] ne {}}} 30000
set ended [t_until {expr {[ase::ui::run_busy $::gkey] eq {} && [$::gtop.status.stat cget -text] ne {Status: Running}}} 90000]
update
set s1 [ase::saved_save $gkey keep {}]
puts "say: the run ended $ended, status {[$gtop.status.stat cget -text]}; a first save -> ok [ase::state_get $s1 ok] {[ase::state_get $s1 msg]}"
t_wr [file join $ROOT keep MARK] x
## the name typed in `Save As` and Return typed there; 1 when the box is up
proc t_sask {name} {
  global gkey bx
  catch {destroy $bx} ; update
  ase::ui::rsave_dialog $gkey ; update
  set sw [ase::ui::rsave_win $gkey]
  t_until [list winfo ismapped $sw] 8000
  $sw.name delete 0 end ; $sw.name insert 0 $name ; update
  catch {focus -force $sw.name} ; update
  t_until [list expr "\[focus -displayof $sw\] eq {$sw.name}"] 5000
  event generate $sw.name <Key-Return> ; update
  return [t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000]
}
set up [t_sask keep]
t_box_has_kb
set q [expr {[winfo exists $bx] ? [$bx.msg cget -text] : {no box}}]
set kb [list [t_kb] [t_tab proceed]]
t_key Return
t_box_gone
t_until [list expr "\[ase::ui::rsave_win $gkey\] eq {}"] 5000
set r1 [list [ase::state_get $s1 ok] $up $q $kb [winfo exists $bx] [file exists [file join $ROOT keep MARK]] [file isdirectory [file join $ROOT keep]]]
catch {destroy $bx} ; catch {ase::ui::rsave_close $gkey} ; update
check "J2186-R1 Results > Save…, a name that exists typed in `Save As`, Return: the box `keep\
 exists. Overwrite?` is up with the keyboard on `Cancel`; Tab (on `OK`), Return: the saved\
 result is written over (its old file is gone, the result is there) (the first save; the\
 box up; its question; the keyboard at the start and after Tab; the box left; the old file;\
 the result's folder)" $r1 {1 1 {keep exists. Overwrite?} {cancel proceed} 0 0 1}

## (the rows of Load State come after the rows that need the fixture's own state: a state
## that is loaded takes the place of what the fixture set in the session)
## ── L1: the box starts on `Cancel`; Return ────────────────────────────────────────
set d0 [t_edit]
set up [t_lask]
t_box_has_kb
set q [expr {[winfo exists $bx] ? [string map [list "\n" { }] [$bx.msg cget -text]] : {no box}}]
set kb [t_kb]
set typed [expr {[t_key Return] ne {}}]
set l1 [list $d0 $up [string match {Discard unsaved edits of this session and load *[?]} $q] $kb $typed [t_box_gone] [t_edited] [ase::session_dirty $gkey]]
catch {destroy $bx} ; update
check "J2186-L1 Session > Load State on a session with unsaved edits, a state chosen, OK: the box\
 `Discard unsaved edits of this session and load …?` comes up with the keyboard on `Cancel`;\
 Return: the box goes and NOTHING is loaded: the unsaved edit is still there (the session\
 edited; the box up; its question; the keyboard; Return typed; the box gone; the edit there;\
 the session still edited)" $l1 {1 1 1 cancel 1 1 1 1}

## ── L2: Tab, Return ───────────────────────────────────────────────────────────────
t_edit
set up [t_lask]
t_box_has_kb
set kb [t_tab proceed]
t_key Return
set l2 [list $up $kb [t_box_gone] [t_edited]]
catch {destroy $bx} ; update
check "J2186-L2 the same box, Tab (the keyboard is on `OK`), Return: the box goes and the state\
 is loaded (the unsaved edit is gone): Return answers the button that holds the keyboard\
 (the box up; the keyboard after Tab; the box gone; the edit there)" $l2 {1 proceed 1 0}

## ── L3: back on `Cancel`; Escape; a click ─────────────────────────────────────────
t_edit
set up [t_lask]
t_box_has_kb
set kb [list [t_tab proceed] [t_tab cancel]]
t_key Return
set l3 [list $up $kb [t_box_gone] [t_edited]]
set up [t_lask]
t_box_has_kb
lappend l3 [t_tab proceed]
t_key Escape
lappend l3 [t_box_gone] [t_edited]
set up [t_lask]
if {[winfo exists $bx]} { $bx.btns.proceed invoke ; update }
lappend l3 $up [t_box_gone] [t_edited]
catch {destroy $bx} ; update
check "J2186-L3 the same box: Tab and Tab again (the keyboard is back on `Cancel`), Return: nothing\
 is loaded; asked again, Tab (on `OK`), Escape: nothing is loaded; asked again, a click on\
 `OK`: the state is loaded (the box up; the keyboard after each Tab; gone; the edit there;\
 the keyboard after Tab; gone; the edit there; the box up; gone; the edit there)" \
  $l3 {1 {proceed cancel} 1 1 proceed 1 1 1 1 0}

## ── S1: Session > Save State over another state ───────────────────────────────────
## Session > Save State, the view typed, OK; 1 when the box is on the screen
proc t_ssask {view} {
  global gkey gtop bx
  catch {destroy $bx} ; update
  if {![winfo exists $gtop.saveas]} { ase::ui::save_state_dialog $gkey ; update }
  set sw $gtop.saveas
  t_until [list winfo ismapped $sw] 8000
  $sw.view delete 0 end ; $sw.view insert 0 $view ; update
  $sw.btns.proceed invoke
  set up [t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000] ; update
  if {$up} { t_settled $bx }
  return $up
}
t_edit
set b0 [t_bytes $P2]
set sw $gtop.saveas
set up [t_ssask ngspice_state2]
t_box_has_kb
set kb [t_kb]
t_key Return
set s1r [list $up $kb [t_box_gone] [expr {[t_bytes $P2] eq $b0}] [winfo exists $sw]]
set up [t_ssask ngspice_state2]
t_box_has_kb
lappend s1r $up [t_tab proceed]
t_key Return
t_box_gone
t_until [list expr "!\[winfo exists $sw\]"] 5000
lappend s1r [expr {[t_bytes $P2] ne $b0}] [winfo exists $sw]
catch {destroy $bx} ; catch {destroy $sw} ; update
check "J2186-S1 Session > Save State, the name of another state typed, OK: the overwrite box has\
 the keyboard on `Cancel` and Return writes nothing (that state's file is byte for byte what\
 it was, the dialog stays); asked again, Tab (on `OK`), Return: the state is written over\
 that file and the dialog closes (the box up; the keyboard; gone; the file unchanged; the\
 dialog up; the box up; the keyboard after Tab; the file changed; the dialog up)" \
  $s1r {1 cancel 1 1 1 1 proceed 1 0}
}
}
catch {ase::ui::close $gkey}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
