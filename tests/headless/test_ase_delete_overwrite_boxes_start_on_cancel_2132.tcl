## Issue 2132 -- the boxes `Delete …?` and `<name> exists. Overwrite?` of the Results
## dialogs start with the keyboard on `Cancel`.
##
## Both came up with the keyboard on `OK`: Return right after `Delete` deleted, and in
## Results > `Save…` Return in `Save As` (the form's own way to submit) and Return once
## more wrote over the saved result. They now start on `Cancel`, as the overwrite box
## of Session > `Save State` does: Return cancels, and `OK` is one click away, or one
## Tab and the space bar. (Since issue 2186 Return with the keyboard on `OK` presses it.)
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_delete_overwrite_boxes_start_on_cancel_2132
##
##   K2132-G1  with no session window nothing is asked and nothing raises (both arms)
##   K2132-C1  Results > Delete…, a row, `Delete`, Return: the keyboard was on `Cancel`,
##             the box goes, the result is on the disk and on the list
##   K2132-C2  Results > Save…, a name that exists typed in `Save As`, Return, Return:
##             the keyboard was on `Cancel`, nothing is written over, the dialog stays
##   K2132-C3  `OK` is one Tab and the space bar away: the result is deleted; and a
##             click on `OK` writes over (the disk)
##   K2132-C4  the keyboard taken to `OK` with Tab, Return: it deletes (issue 2186: Return
##             answers the button that holds the keyboard; it cancelled before)
##   K2132-C6  the keyboard left in `Save As` while the box is up (a window manager that
##             gives a new box no keyboard), Return there: the question is asked again
##             and nothing is written over
##   K2132-C5  the third box of the family, `Discard unsaved edits of this session and
##             load …?` of Session > `Load State`, starts on `Cancel` too (issue 2186)
## RED FIRST on the code before the repair (this suite with a copy of that source
## folder as XSCHEM_SHAREDIR): C1 C2 (the result deleted, the result written over), C3
## (Tab went to `Cancel`), C4 (the keyboard started on `OK` and Tab took it off). G1, C5
## and C6 are guards, green before and after.
## The rows C* need windows and a window manager that gives a new box the keyboard:
## without them each prints a `skip:` line.

source [file join [file dirname [info script]] scratch.tcl]
set suite_tag boxcancel2132
source [file join [file dirname [info script]] session_boxes_fixture_2130.tcl]

if {[catch {
sb_setup

check "K2132-G1 for a session with no window the box is not made, and the safe start of a\
 box that is not there answers nothing and raises nothing" \
  [list [t_ans ase::ui::confirm $gkey {Delete Results} {Delete first?} {set ::t_never 1} .nosuchdialog] \
        [t_ans ase::ui::confirm_safe_default {}] [info exists ::t_never]] {{} {} 0}
## the keyboard taken from `Cancel` to `OK` with Tab, as a designer does
proc t_to_ok {} {
  global bx
  t_key Tab
  if {[t_until {expr {[t_kb] eq {proceed}}} 2000]} { return tab }
  puts "say: Tab did not bring the keyboard to `OK` (it is on {[t_kb]}): given by hand"
  catch {focus -force $bx.btns.proceed} ; update
  t_until {expr {[t_kb] eq {proceed}}} 3000
  return forced
}

if {!$HAVEX} {
  puts "skip: K2132-C1 K2132-C2 K2132-C3 K2132-C4 K2132-C5 K2132-C6 the boxes of the Results dialogs on a display (no DISPLAY)"
} else {
sb_window
foreach n {first second third fourth} { t_mk $n }
sb_rdel
t_ask first
set HAVEKB [t_box_has_kb]
catch {destroy $bx} ; update
if {!$HAVEWM || !$HAVEKB} {
  puts "skip: K2132-C1 K2132-C2 K2132-C3 K2132-C4 K2132-C5 K2132-C6 no window manager on this display gives a new box the keyboard (window manager live: $HAVEWM; the box got the keyboard: $HAVEKB)"
} else {

## ── C1: `Delete`, Return ──────────────────────────────────────────────────────────
set up [t_ask first]
t_box_has_kb
set kb [t_kb]
set typed [expr {[t_key Return] ne {}}]
set c1 [list $up $kb $typed [t_box_gone] [t_there first] [expr {[t_row first] ne {}}] [$dw.status cget -text]]
catch {destroy $bx} ; update
check "K2132-C1 Results > Delete…, a row, `Delete`, Return: the box came up with the keyboard\
 on `Cancel`; after Return it is gone and NOTHING is deleted: the result is on the disk\
 and on the list, and the dialog says nothing" $c1 {1 cancel 1 1 1 1 {}}

## ── C4: Tab, Return ───────────────────────────────────────────────────────────────
set up [t_ask third]
t_box_has_kb
set how [t_to_ok]
set kb [list $how [t_kb]]
t_key Return
set c4 [list $up $kb [t_box_gone] [t_there third] [$dw.status cget -text]]
catch {destroy $bx} ; update

## ── C3 (the Delete half): one Tab, the space bar ──────────────────────────────────
set up [t_ask second]
t_box_has_kb
set how [t_to_ok]
set kb [list $how [t_kb]]
t_key space
t_box_gone
set c3 [list $up $kb [t_there second] [$dw.status cget -text]]
catch {destroy $bx} ; update
ase::ui::rdel_close $gkey ; update

## ── C2: Results > Save…, Return, Return ───────────────────────────────────────────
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
set kb [t_kb]
set typed [expr {[t_key Return] ne {}}]
set c2 [list [ase::state_get $s1 ok] $up $q $kb $typed [t_box_gone] [file exists [file join $ROOT keep MARK]] \
          [expr {[ase::ui::rsave_win $gkey] ne {}}]]
catch {destroy $bx} ; update
check "K2132-C2 Results > Save…, a name that exists typed in `Save As`, Return, Return once\
 more: the box `keep exists. Overwrite?` came up with the keyboard on `Cancel`; after the\
 second Return it is gone and nothing is written over (the saved result's own file is on\
 the disk); the Save dialog stays" $c2 {1 1 {keep exists. Overwrite?} cancel 1 1 1 1}

## ── C3 (the Save half): a click on `OK` writes over ───────────────────────────────
set up [t_sask keep]
if {[winfo exists $bx]} { $bx.btns.proceed invoke ; update }
t_until [list expr "\[ase::ui::rsave_win $gkey\] eq {}"] 5000
lappend c3 $up [file exists [file join $ROOT keep MARK]] [file isdirectory [file join $ROOT keep]]
catch {destroy $bx} ; catch {ase::ui::rsave_close $gkey} ; update
check "K2132-C3 `OK` is one Tab and the space bar away: Results > Delete…, a row, `Delete`,\
 Tab (the keyboard is on `OK`), the space bar: the result is deleted and the dialog says\
 so; and a click on `OK` in `keep exists. Overwrite?` writes over the saved result (its\
 old file is gone, the result is there)" $c3 {1 {tab proceed} 0 {Deleted 1 saved result.} 1 0 1}
## (issue 2186, the user's choice of 10 December 2026: Return answers the button that
## holds the keyboard. This row pinned the rule that choice replaces, "in a box that
## starts on `Cancel`, Return cancels wherever the keyboard is", expected
## {1 {tab proceed} 1 1 {}}: the result stayed.)
check "K2132-C4 Results > Delete…, a row, `Delete`, Tab (the keyboard is on `OK`), Return: the\
 box goes and the result IS deleted (it is gone from the disk, the dialog says so):\
 Return answers the button that holds the keyboard (issue 2186)" \
  $c4 {1 {tab proceed} 1 0 {Deleted 1 saved result.}}

## ── C6: the keyboard left in `Save As` while the box is up (a guard) ──────────────
t_wr [file join $ROOT keep MARK] x
set up [t_sask keep]
set sw [ase::ui::rsave_win $gkey]
catch {focus -force $sw.name} ; update
set there [t_until [list expr "\[focus -displayof $sw\] eq {$sw.name}"] 5000]
event generate $sw.name <Key-Return> ; update
set again [t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 5000]
set c6 [list $up $there $again [expr {[winfo exists $bx] ? [$bx.msg cget -text] : {no box}}] \
          [file exists [file join $ROOT keep MARK]] [expr {[ase::ui::rsave_win $gkey] ne {}}]]
catch {destroy $bx} ; catch {ase::ui::rsave_close $gkey} ; update
check "K2132-C6 the box `keep exists. Overwrite?` up and the keyboard back in `Save As` (as\
 under a window manager that gives a new box no keyboard), Return there: the question is\
 asked again, nothing is written over, the Save dialog stays" \
  $c6 {1 1 1 {keep exists. Overwrite?} 1 1}

## ── C5: the box of Session > Load State (a guard) ─────────────────────────────────
set st [ase::session_state $gkey]
dict set st results_dir [file join $scratch rp5dir]
ase::session_update $gkey $st
ase::ui::load_state_dialog $gkey ; update
set lw $gtop.loadst
t_until [list winfo ismapped $lw] 8000
set lb $lw.pw.view.lb
$lb selection clear 0 end ; $lb selection set [lsearch -exact [$lb get 0 end] ngspice_state1] ; update
ase::ui::load_state_ok $gkey
set up [t_until [list expr "\[winfo exists $bx\] && \[winfo ismapped $bx\]"] 8000] ; update
t_box_has_kb
set c5 [list [ase::session_dirty $gkey] $up [t_kb]]
catch {$bx.btns.cancel invoke} ; update
lappend c5 [ase::session_dirty $gkey]
## (issue 2186: the third box starts on `Cancel` too; this row read `proceed` while it
## was left as it was)
check "K2132-C5 Session > Load State on a session with unsaved edits, a state chosen, OK: its\
 box comes up with the keyboard on `Cancel`, as the two Results boxes (issue 2186);\
 `Cancel` discards nothing" $c5 {1 1 cancel 1}
}
}
catch {ase::ui::close $gkey}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
