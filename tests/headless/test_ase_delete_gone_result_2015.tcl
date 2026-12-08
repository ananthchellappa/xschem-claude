## Issue 2015 -- Results > `Delete…` of a saved result that is not there any more.
##
## A result that another ASE-L session window (or a shell) had removed after the Delete
## dialog's list was filled was answered `<name> exists and is not a saved result.`: it
## does not exist. It now says that the result is already gone. The row goes from the
## list and nothing is selected, as before. A folder that IS there and is no saved result
## (its description is missing) keeps the sentence it had.
##
## The rows C* ask as the Delete dialog asks (the last argument 1: the names come from
## a list filled earlier); C10 asks as a script does.
##
## THE CORNERS (rows C7 to C11, W3), red on the code that had one sentence for every name
## that is not listed (this suite run with a copy of that source folder): a name asked
## twice in one delete was said as
## gone after that very delete had removed it (C7); an empty name and a name with a
## path in it were said as gone (C8); with a folder of a like name beside (`<name>-2`)
## a result that is gone kept the old sentence (C9); a script's name that never was a
## saved result was said as removed "after this list was filled" (C10); and with the
## folder of the saved results unreadable the delete raised (C11, W3).
##
## RED FIRST, on the code before the repair (this suite run with the binary of the
## unrepaired tree): C1 C3 C4 C6 (the old sentence for a result that is gone), W1 (the
## dialog's line). C2 C5 W2 are guards: the folder that is there keeps the old sentence,
## before and after. The rows W* need the session window and the Delete dialog: with no
## display the suite prints one `skip:` line for them.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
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
set scratch [test_scratch delgone2015]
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

## ── THE BENCH ──────────────────────────────────────────────────────────────────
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
ase::session_update $gkey $st
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
if {$HAVEX} { xschem load -gui $SCH ; update } else { xschem load $SCH }

set ROOT [ase::saved_root $gkey]
if {$ROOT eq {}} { error "fixture: no folder of saved results" }
file mkdir $ROOT
## a saved result as Results > Save… leaves it: a folder with its description and a file
set ::t_saved 1000
proc t_mk {name {folder {}}} {
  global ROOT gkey
  if {$folder eq {}} { set folder $name }
  set d [file join $ROOT $folder]
  file mkdir $d
  set m [dict create format 1 folder $folder name $name comment {} exit 0 stopped 0 \
           saved [incr ::t_saved] ran [incr ::t_saved] viewtype {} types {} state_source run]
  lassign [ase::saved_design [ase::session_state $gkey]] lib cell view
  dict set m cell $cell
  dict set m design [list $lib $cell $view]
  t_wr [file join $d result.meta] $m
  t_wr [file join $d bench_ase.log] "a log\n"
  return $d
}
proc t_names {} {
  set out {}
  foreach r [ase::saved_list $::gkey] { lappend out [ase::state_get $r name] }
  return [lsort $out]
}
proc t_gone {name} {
  return "$name is already gone: it was removed somewhere else after this list was filled, and nothing was deleted now."
}
proc t_notsaved {name} { return "$name exists and is not a saved result." }
## the delete asked as the Delete dialog asks it (the names come from its list); on
## code whose delete does not take that argument, asked as that code's dialog did
proc t_del {names} {
  if {[llength [info args ::ase::saved_delete]] >= 4} { return [t_ans ase::saved_delete $::gkey $names {} 1] }
  return [t_ans ase::saved_delete $::gkey $names]
}

## ── C1: a result that was removed elsewhere ─────────────────────────────────────
t_mk first ; t_mk second ; t_mk third
set c0 [t_names]
file delete -force [file join $ROOT second]
set r [t_del {second}]
puts "say: Delete of a result that is gone (core) -> [ase::state_get $r msg]"
check "C1 a delete of a saved result whose folder was removed elsewhere says that it is\
 already gone; nothing is deleted and the other results are as they were" \
  [list $c0 [ase::state_get $r msg] [ase::state_get $r ok] [ase::state_get $r deleted] [t_names] \
     [lsort [glob -nocomplain -tails -directory $ROOT *]]] \
  [list {first second third} [t_gone second] 0 {} {first third} {first third}]

## ── C2: a folder that IS there and is no saved result keeps the old sentence ─────
file delete [file join $ROOT third result.meta]
set r [t_del {third}]
check "C2 a folder that is there and is no saved result (its description is missing)\
 keeps the sentence it had, and the folder and what it holds are not touched" \
  [list [ase::state_get $r msg] [ase::state_get $r ok] [file exists [file join $ROOT third bench_ase.log]]] \
  [list [t_notsaved third] 0 1]
file delete -force [file join $ROOT third]

## ── C3: another result's folder of a like name is not taken for it ───────────────
t_mk {x y} x_y ; t_mk x_y x_y-2
file delete -force [file join $ROOT x_y]
set r [t_del [list {x y}]]
check "C3 the result `x y` is gone and another result, `x_y`, has a folder of a like\
 name: `x y` is said as gone, and `x_y` is still listed with its folder" \
  [list [ase::state_get $r msg] [t_names] [file isdirectory [file join $ROOT x_y-2]]] \
  [list [t_gone {x y}] {first x_y} 1]

## ── C4: two asked, one there and one gone ───────────────────────────────────────
t_mk fourth
file delete -force [file join $ROOT fourth]
set r [t_del {first fourth}]
check "C4 two results asked, one there and one gone: the one is deleted and the other\
 is said as gone, in one line" \
  [list [ase::state_get $r msg] [ase::state_get $r deleted] [t_names]] \
  [list "Deleted 1 saved result. [t_gone fourth]" first x_y]

## ── C5: a file of that name is there ─────────────────────────────────────────────
t_wr [file join $ROOT fifth] "not a folder\n"
set r [t_del {fifth}]
check "C5 a file of that name is there: the old sentence, and the file is not touched" \
  [list [ase::state_get $r msg] [file isfile [file join $ROOT fifth]]] [list [t_notsaved fifth] 1]
file delete [file join $ROOT fifth]

## ── C6: the whole folder of the saved results is gone ───────────────────────────
t_mk sixth
file delete -force $ROOT
set r [t_del {sixth}]
check "C6 the folder of the saved results itself was removed: gone, and nothing is made" \
  [list [ase::state_get $r msg] [file exists $ROOT]] [list [t_gone sixth] 0]
file mkdir $ROOT

## ── C7: a name asked twice in one delete ────────────────────────────────────────
t_mk first ; t_mk keep
set r [t_del {first first}]
check "C7 a result asked twice in one delete: it is deleted, and the second asking says\
 nothing (it is not said as removed somewhere else)" \
  [list [ase::state_get $r msg] [ase::state_get $r deleted] [ase::state_get $r refused] [t_names]] \
  [list {Deleted 1 saved result.} first {} keep]

## ── C8: no name of a saved result ───────────────────────────────────────────────
proc t_bad {name} { return "'$name' is no name of a saved result (a name has 1 to 64 characters and no / or \\): nothing was deleted." }
set r8a [t_del [list {}]]
set r8b [t_del [list ../x]]
set r8c [t_del [list ../keep]]
puts "say: no name -> [ase::state_get $r8b msg]"
check "C8 an empty name and a name with a path in it are refused as no name of a saved\
 result (not said as gone), and nothing is deleted, also not a result one level up" \
  [list [ase::state_get $r8a msg] [ase::state_get $r8b msg] [ase::state_get $r8c msg] [t_names]] \
  [list [t_bad {}] [t_bad ../x] [t_bad ../keep] keep]

## ── C9: gone, with a folder of a like name beside ───────────────────────────────
t_mk seventh
file delete -force [file join $ROOT seventh]
file mkdir [file join $ROOT seventh-2]
set r [t_del {seventh}]
check "C9 the result is gone and a plain folder of a like name (`seventh-2`) stands\
 beside: it is said as gone, and that folder is not touched" \
  [list [ase::state_get $r msg] [file isdirectory [file join $ROOT seventh-2]]] [list [t_gone seventh] 1]
file delete -force [file join $ROOT seventh-2]

## ── C10: a script's name ────────────────────────────────────────────────────────
t_mk eighth
file delete -force [file join $ROOT eighth]
set r10a [t_ans ase::saved_delete $gkey {neversaved}]
set r10b [t_ans ase::saved_delete $gkey {eighth}]
puts "say: a script's name -> [ase::state_get $r10a msg]"
check "C10 asked by a script, which has no list: a name that never was a saved result,\
 and one that was removed, are answered that no saved result has that name (not that\
 it was removed after a list was filled)" \
  [list [ase::state_get $r10a msg] [ase::state_get $r10b msg] [ase::state_get $r10a ok]] \
  [list {No saved result is named neversaved: nothing was deleted.} {No saved result is named eighth: nothing was deleted.} 0]

## ── C11: the folder of the saved results cannot be read ─────────────────────────
proc t_unread {root} { return "Delete failed: the folder of the saved results, $root, cannot be read: make that folder readable, then press Delete again." }
t_mk ninth
file attributes $ROOT -permissions 0000
set canread [file readable $ROOT]
set r [t_del {ninth}]
file attributes $ROOT -permissions 0755
if {$canread} {
  puts "skip: C11 this user reads a folder of mode 000 (root)"
} else {
  puts "say: an unreadable folder -> $r"
  set c11 [list [expr {![string match RAISED:* $r]}] [t_ans ase::state_get $r msg] [t_ans ase::state_get $r ok] \
    [file isdirectory [file join $ROOT ninth]]]
  ## the cure as written: the folder readable again, the delete again
  set r [t_del {ninth}]
  lappend c11 [ase::state_get $r msg] [file exists [file join $ROOT ninth]]
  check "C11 the folder of the saved results cannot be read: the delete answers one\
 sentence that names the folder and the cure (it raised), and removes nothing; the\
 folder made readable and the delete again: deleted" \
    $c11 [list 1 [t_unread $ROOT] 0 1 {Deleted 1 saved result.} 0]
}
catch {ase::saved_delete $gkey {keep ninth}}

if {!$HAVEX} {
  puts "skip: W1 W2 W3 the Delete dialog's line, list and selection on a display (no DISPLAY)"
} else {

ase::open_state glib bench ngspice_state1
update
set gtop [ase::ui::window_for $gkey]
if {$gtop eq {} || ![winfo exists $gtop]} { error "fixture: no session window" }
t_mk first ; t_mk second ; t_mk third ; t_mk fourth
ase::ui::rdel_dialog $gkey
update
set dw [ase::ui::rdel_win $gkey]
t_until [list winfo ismapped $dw] 8000
set tv $dw.saved.list.tv
proc t_row {name} {
  global tv gkey
  foreach id [$tv children {}] {
    if {[info exists ::ase::ui::dlg($gkey,rselmap,rdel-saved,$id)] && \
        [ase::state_get $::ase::ui::dlg($gkey,rselmap,rdel-saved,$id) name] eq $name} { return $id }
  }
  return {}
}
## Delete and OK, as the buttons: answers the dialog's line
proc t_delete {} {
  global dw gtop
  $dw.btns.delete invoke
  update
  if {[winfo exists $gtop.confirm]} { $gtop.confirm.btns.proceed invoke ; update }
  return [$dw.status cget -text]
}
## the dialog's line and its buttons as a designer sees them: inside the dialog
proc t_inview {} {
  global dw
  update
  set out {}
  foreach w [list $dw.status $dw.btns.delete $dw.btns.close] {
    set x0 [expr {[winfo rootx $w] - [winfo rootx $dw]}]
    set y0 [expr {[winfo rooty $w] - [winfo rooty $dw]}]
    lappend out [expr {[winfo ismapped $w] && $x0 >= 0 && $y0 >= 0
      && $x0 + [winfo width $w] <= [winfo width $dw] && $y0 + [winfo height $w] <= [winfo height $dw]
      && [winfo rooty $dw] + [winfo height $dw] <= [winfo screenheight .] ? 1 : 0}]
  }
  return $out
}
## W1: the row is in the dialog's list and selected; the result is removed as another
## session window's Delete removes it; then Delete and OK here
$tv selection set [list [t_row fourth]]
update
set n0 [llength [$tv children {}]]
set r [ase::saved_delete $gkey {fourth}]
set m [t_delete]
puts "say: the Delete dialog, a result removed elsewhere -> $m"
set w1 [list $n0 [ase::state_get $r ok] $m [llength [$tv children {}]] [ase::ui::rdel_names $gkey] \
  [expr {[t_row fourth] eq {}}] [t_inview]]
$dw.btns.delete invoke ; update
lappend w1 [winfo exists $gtop.confirm] [$dw.status cget -text]
catch {destroy $gtop.confirm}
check "W1 Results > Delete… with a row selected that was removed elsewhere meanwhile;\
 Delete, OK: the line says the result is already gone, in view over the buttons; the\
 row is off the list and nothing is selected; Delete once more: `Nothing selected.`" \
  $w1 [list 4 1 [t_gone fourth] 3 {} 1 {1 1 1} 0 {Nothing selected.}]

## W2: the folder is there and its description is not
$tv selection set [list [t_row third]]
update
file delete [file join $ROOT third result.meta]
set m [t_delete]
check "W2 the same with a folder that is there and is no saved result any more: the\
 sentence it had; the row is off the list, nothing is selected, the folder is there" \
  [list $m [llength [$tv children {}]] [ase::ui::rdel_names $gkey] [file isdirectory [file join $ROOT third]]] \
  [list [t_notsaved third] 2 {} 1]
## W3: the folder of the saved results unreadable when Delete is pressed
file delete -force [file join $ROOT third]
$tv selection set [list [t_row first]]
update
file attributes $ROOT -permissions 0000
if {[file readable $ROOT]} {
  file attributes $ROOT -permissions 0755
  puts "skip: W3 this user reads a folder of mode 000 (root)"
} else {
  set m [t_delete]
  file attributes $ROOT -permissions 0755
  set w3 [list $m [t_inview] [ase::ui::rdel_names $gkey] [file isdirectory [file join $ROOT first]]]
  ## the cure as written, right after: the folder readable, Delete again, no click in the list
  lappend w3 [t_delete] [file exists [file join $ROOT first]] [ase::ui::rdel_names $gkey]
  check "W3 the folder of the saved results unreadable, Delete, OK: the line says so with\
 the cure, in view over the buttons, the row stays selected and nothing is removed;\
 the folder made readable and Delete again, with no click: deleted" \
    $w3 [list [t_unread $ROOT] {1 1 1} first 1 {Deleted 1 saved result.} 0 {}]
}
catch {ase::ui::rdel_close $gkey}
catch {ase::ui::close $gkey}

}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
