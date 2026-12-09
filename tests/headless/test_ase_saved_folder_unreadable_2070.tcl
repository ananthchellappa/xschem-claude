## Issue 2070 -- a folder of saved results that cannot be read gets a sentence.
##
## With the folder of the saved results unreadable (its mode took the read right away),
## Results > `Delete…` and Results > `Save…` raised `couldn't read directory "…":
## permission denied` out of the menu entry: the toolkit's own error box came up over
## a dialog that was built in part. Results > `Select…` opened with an empty Saved
## list (not even `Last run`) and said nothing. Each of the three dialogs now opens
## whole and says one sentence that names the folder and the cure; nothing is listed
## from such a folder, nothing is written into it, and the cure followed as written
## brings the list (or the save) back.
##
## RED FIRST, on the code before the repair (this suite run with a copy of that source
## folder, XSCHEM_SHAREDIR): C1 (no such proc), C2 (the name offered raised), C3 (the
## save said the system's words), C4 (the rows raised), W1 W1b (the Delete entry
## raised), W2 (Select: no `Last run`, no sentence), W3 (the Save entry raised). C5 is
## a guard (a readable folder lists and saves as before).
## The rows W* need windows: with no display the suite prints one `skip:` line. A user
## who reads a folder of mode 000 (root) gets one `skip:` line for everything.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  catch {file attributes $::ROOT -permissions 0755}
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch savedunread2070]
catch {test_sim_registry_isolate}
set no_recent_files 1

proc t_ans {args} {
  if {[catch {uplevel #0 $args} r]} { return "RAISED:$r" }
  return $r
}
proc t_wr {path text {perm 0644}} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  file attributes $path -permissions $perm
  return $path
}
## wait, with a bound, until `script` answers true (no fixed sleep is a deadline)
proc t_until {script {ms 20000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20 ; catch {update}
  }
  return 0
}

if {[catch {

## ── A SIMULATOR THAT STANDS IN (it writes the canned results file the deck asks for) ──
set BIN [file join $scratch bin]
file mkdir $BIN
set RAWF [t_wr [file join $scratch stub.raw] "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(in)\tvoltage\nValues:\n 0\t1.000000e+00\n\n"]
set STUB {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
echo SU2070-STUB-RAN
exit 0
}
t_wr [file join $BIN susim] [string map [list @RAW@ $RAWF] $STUB] 0755
catch {ase::sim_register su2070 [file join $BIN susim]}
catch {ase::sim_select su2070}

## ── THE BENCH ─────────────────────────────────────────────────────────────────────
set glib [file join $scratch glib]
file mkdir [file join $glib bench schematic]
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
t_wr [file join $glib bench schematic bench.sch] "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\n"
set f [::open [file join $scratch library.defs] w]
puts $f "DEFINE glib $glib"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
::close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set SHARED [file join $scratch shared]
file mkdir $SHARED
set ::netlist_dir $SHARED
set SCH [file join $glib bench schematic bench.sch]

library_new_view glib bench ngspice_state1 ngspice_state1
set gpath [xschem cellview_path glib/bench ngspice_state1]
if {$gpath eq {}} { error "fixture: state view did not resolve" }
set gkey [ase::session_key glib bench ngspice_state1]
ase::session_open $gkey [file normalize $gpath]
set GRUN [file join $scratch grun]
file mkdir $GRUN
set st [ase::session_state $gkey]
dict set st rundir $GRUN
dict set st analyses {{type op enabled 1}}
dict set st sim_entry {name su2070}
dict set st sweep {}
dict set st variables {}
dict set st outputs {}
dict set st measurements {}
ase::session_update $gkey $st
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { xschem load -gui $SCH ; update } else { xschem load $SCH }

set ROOT [ase::saved_root $gkey]
if {$ROOT eq {}} { error "fixture: no folder of saved results" }
file mkdir $ROOT
## a run of the stand-in gives the session a result to save, and two are saved
set id [t_ans ase::run [ase::session_state $gkey]]
catch {ase::wait $id}
t_until {expr {[ase::run_in_flight [ase::run_lock_key [ase::session_state $::gkey]]] eq {}}} 60000
set s1 [ase::saved_save $gkey first {}]
set s2 [ase::saved_save $gkey second {}]
puts "say: the run -> $id; two saves -> {[ase::state_get $s1 msg]} {[ase::state_get $s2 msg]}"
if {![ase::state_get $s1 ok 0] || ![ase::state_get $s2 ok 0]} { error "fixture: the result could not be saved" }
proc t_lock {} { file attributes $::ROOT -permissions 0000 }
proc t_open {} { file attributes $::ROOT -permissions 0755 }
proc t_names {} {
  set o {}
  foreach d [glob -nocomplain -types d -directory $::ROOT *] { lappend o [file tail $d] }
  return [lsort $o]
}
set S_LIST "The folder of the saved results, $ROOT, cannot be read, so its saved results are not listed: make that folder readable, then choose Results > %s again."
set S_SAVE "The folder of the saved results, $ROOT, cannot be read, so nothing can be saved there: make that folder readable, or name another Directory, then press OK."

t_lock
if {[file readable $ROOT]} {
  t_open
  puts "skip: C1 C2 C3 C4 C5 W1 W1b W2 W3 this user reads a folder of mode 000 (root)"
} else {

## ── C1 to C4: the engine and the rows of the lists (both arms) ────────────────────
set c1 [list [t_ans ase::saved_unreadable $gkey] [t_ans ase::saved_unreadable no-such-session]]
t_open
lappend c1 [t_ans ase::saved_unreadable $gkey] [t_ans ase::saved_unreadable $gkey [file join $scratch nowhere]]
t_lock
check "C1 the folder of the saved results that is there and cannot be read is named;\
 no session, a readable folder and a folder that is not there answer nothing" \
  $c1 [list $ROOT {} {} {}]

set n [t_ans ase::saved_default_name $gkey]
check "C2 the name Results > Save… offers is made without a listing of that folder: no\
 raise, a name" [list [string match RAISED:* $n] [expr {[string length $n] > 0}]] {0 1}

set r [t_ans ase::saved_save $gkey third {}]
t_open
set c3 [list [ase::state_get $r ok] [ase::state_get $r how] [ase::state_get $r msg] [t_names]]
t_lock
check "C3 a save into that folder is refused with one sentence that names the folder\
 and the cure, and nothing is written" $c3 [list 0 refused $S_SAVE {first second}]

set r1 [t_ans ase::ui::rsel_saved_rows $gkey {} 1]
set r0 [t_ans ase::ui::rsel_saved_rows $gkey {} 0]
set k1 {}
catch {foreach r $r1 { lappend k1 [ase::state_get $r kind] }}
check "C4 the rows of the Saved lists on such a folder: `Last run` alone for Select,\
 none for Delete, and no raise" [list [string match RAISED:* $r1] $k1 $r0] {0 lastrun {}}

if {!$HAVEX} {
  puts "skip: W1 W1b W2 W3 the three Results dialogs on a display (no DISPLAY)"
} else {

ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
set SW [winfo screenwidth .] ; set SH [winfo screenheight .]
set WM {}
catch {set WM $::env(AUDIT_WM)}
puts "say: the screen is ${SW}x$SH; AUDIT_WM is {$WM} (the launcher's default is openbox)"
## a background error would be the toolkit's own box: noted instead, and counted
set ::t_bg {}
proc bgerror {msg} { lappend ::t_bg $msg }
## an entry of the Results menu, pressed as the menu presses it
proc t_menu {label} {
  global gtop
  set r [t_ans $gtop.mb.results invoke [$gtop.mb.results index $label]]
  update
  return $r
}
## the line and the buttons of a dialog as a designer sees them: mapped, inside the
## dialog, and the dialog inside the screen; and the dialog no wider than the screen's half
proc t_inview {dw args} {
  global SW SH
  update
  set out {}
  foreach w $args {
    set x0 [expr {[winfo rootx $w] - [winfo rootx $dw]}]
    set y0 [expr {[winfo rooty $w] - [winfo rooty $dw]}]
    lappend out [expr {[winfo ismapped $w] && $x0 >= 0 && $y0 >= 0
      && $x0 + [winfo width $w] <= [winfo width $dw] && $y0 + [winfo height $w] <= [winfo height $dw]
      && [winfo rooty $dw] + [winfo height $dw] <= $SH && [winfo rootx $dw] + [winfo width $dw] <= $SW ? 1 : 0}]
  }
  lappend out [expr {[winfo width $dw] <= $SW / 2 + 120}]
  return $out
}
proc t_geo {w} { return "[winfo width $w]x[winfo height $w]+[winfo rootx $w]+[winfo rooty $w]" }
proc t_rows {tv} { return [llength [$tv children {}]] }

## ── W1: Results > Delete… on the unreadable folder ────────────────────────────────
set m [t_menu [ase::ui::lbl_rdel_menu]]
set dw [ase::ui::rdel_win $gkey]
set w1 [list [string match RAISED:* $m] [expr {$dw ne {}}]]
if {$dw ne {}} {
  t_until [list winfo ismapped $dw] 8000
  ## (the sentence comes when the line is on the screen: waited for, with a bound)
  t_until [list expr "\[$dw.status cget -text\] ne {}"] 5000
  set tv $dw.saved.list.tv
  puts "say: Delete… on the unreadable folder -> the dialog [t_geo $dw], rows [t_rows $tv], line {[$dw.status cget -text]}"
  lappend w1 [t_rows $tv] [$dw.status cget -text] [t_inview $dw $dw.status $dw.btns.delete $dw.btns.close] [llength $::t_bg]
  ## `Delete` with nothing to select: no box, and the reason stays in view
  $dw.btns.delete invoke ; update
  lappend w1 [winfo exists $gtop.confirm] [$dw.status cget -text]
  ## the cure as written: the folder readable, Results > Delete… again
  t_open
  t_menu [ase::ui::lbl_rdel_menu]
  lappend w1 [t_rows $tv] [$dw.status cget -text]
}
check "W1 Results > Delete… with the folder of the saved results unreadable: no raise\
 and no box of the toolkit; the dialog is up with an empty list and one sentence that\
 names the folder and the cure, the line and the buttons in view; `Delete` asks\
 nothing and the sentence stays; the folder made readable and Results > Delete… again:\
 the two results are listed and the sentence is gone" \
  $w1 [list 0 1 0 [format $S_LIST [ase::ui::lbl_rdel_menu]] {1 1 1 1} 0 0 [format $S_LIST [ase::ui::lbl_rdel_menu]] 2 {}]

## ── W1b: the folder made unreadable under a dialog that lists it ──────────────────
set w1b {}
if {$dw ne {}} {
  t_lock
  set m [t_menu [ase::ui::lbl_rdel_menu]]
  lappend w1b [string match RAISED:* $m] [t_rows $tv] [$dw.status cget -text] \
    [t_inview $dw $dw.status $dw.btns.delete $dw.btns.close]
  t_open
  t_menu [ase::ui::lbl_rdel_menu]
  lappend w1b [t_rows $tv] [$dw.status cget -text] [t_names]
  t_lock
}
check "W1b the folder made unreadable while the dialog lists it, and Results > Delete…\
 again: the list is empty, the sentence stands in view with the buttons; readable\
 again and the entry again: the list is back, the line empty, both results there" \
  $w1b [list 0 0 [format $S_LIST [ase::ui::lbl_rdel_menu]] {1 1 1 1} 2 {} {first second}]
catch {ase::ui::rdel_close $gkey} ; update

## ── W2: Results > Select… ─────────────────────────────────────────────────────────
t_lock
set m [t_menu [ase::ui::lbl_rsel_menu]]
set sw $gtop.rsel
set w2 [list [string match RAISED:* $m] [winfo exists $sw]]
if {[winfo exists $sw]} {
  t_until [list winfo ismapped $sw] 8000
  t_until [list expr "\[$sw.status cget -text\] ne {}"] 5000
  set stv $sw.saved.list.tv
  set first {}
  catch {set first [lindex [$stv item [lindex [$stv children {}] 0] -values] 1]}
  puts "say: Select… on the unreadable folder -> the dialog [t_geo $sw], Saved rows [t_rows $stv] (first {$first}), line {[$sw.status cget -text]}"
  lappend w2 [t_rows $stv] $first [$sw.status cget -text] [t_inview $sw $sw.status $sw.btns.select $sw.btns.close] [llength $::t_bg]
  t_open
  t_menu [ase::ui::lbl_rsel_menu]
  set line [$sw.status cget -text]
  lappend w2 [t_rows $stv] [expr {$line ne {} && ![string match {*cannot be read*} $line]}]
}
check "W2 Results > Select… on that folder: the Saved list shows `Last run` alone and\
 the line says the sentence, in view with the buttons; readable again and Results >\
 Select… again: `Last run` and the two results, and the line says what it says of the\
 result in view" \
  $w2 [list 0 1 1 [ase::ui::lbl_rsel_lastrun] [format $S_LIST [ase::ui::lbl_rsel_menu]] {1 1 1 1} 0 3 1]
catch {ase::ui::rsel_close $gkey} ; update

## ── W3: Results > Save… ───────────────────────────────────────────────────────────
t_lock
set m [t_menu [ase::ui::lbl_rsave_menu]]
set vw [ase::ui::rsave_win $gkey]
set w3 [list [string match RAISED:* $m] [expr {$vw ne {}}]]
if {$vw ne {} && [winfo exists $vw.btns.proceed]} {
  t_until [list winfo ismapped $vw] 8000
  puts "say: Save… on the unreadable folder -> the dialog [t_geo $vw], line {[$vw.status cget -text]}"
  lappend w3 [$vw.status cget -text] [t_inview $vw $vw.status $vw.btns.proceed $vw.btns.cancel] [llength $::t_bg]
  $vw.name delete 0 end ; $vw.name insert 0 third ; update
  $vw.btns.proceed invoke ; update
  lappend w3 [winfo exists $vw] [expr {[winfo exists $vw] ? [$vw.status cget -text] : {}}]
  t_open
  lappend w3 [t_names]
  ## the cure as written, right after: the folder readable, OK again
  if {[winfo exists $vw]} { $vw.btns.proceed invoke ; update }
  lappend w3 [winfo exists $vw] [t_names]
} else {
  t_open
}
check "W3 Results > Save… on that folder: no raise and no box of the toolkit; the dialog\
 is whole and its line says the sentence, in view with the buttons; OK: the same\
 sentence, the dialog stays and nothing is written; the folder made readable and OK\
 again: saved, and the dialog closes" \
  $w3 [list 0 1 $S_SAVE {1 1 1 1} 0 1 $S_SAVE {first second} 0 {first second third}]
catch {ase::ui::rsave_close $gkey} ; update
t_lock

}
## ── C5: a readable folder lists and saves as before (a guard, both arms) ──────────
t_open
set r [t_ans ase::saved_save $gkey fourth {}]
set k {}
foreach row [t_ans ase::ui::rsel_saved_rows $gkey {} 0] { lappend k [ase::state_get $row name] }
check "C5 readable again: a save is taken and the rows list every result" \
  [list [ase::state_get $r ok] [expr {[lsort $k] eq [t_names]}] [expr {{fourth} in $k}]] {1 1 1}

}
catch {ase::ui::close $gkey}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
