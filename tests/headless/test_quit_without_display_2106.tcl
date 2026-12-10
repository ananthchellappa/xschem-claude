# test_quit_without_display_2106.tcl -- issue 2106: Quit in a session without a display no
# longer raises `invalid command name "winfo"`.
#
# The user's answer of 9 December 2026 (card `quit-with-two-tabs-and-no-display-raises-
# invalid-command-name-winfo`, `fix`): "Repair it."
#
# Before: quit_xschem (File > Quit Xschem; a script's `quit_xschem`) asked a window of Tk
# (`winfo exists .ins`) after its questions were answered and the other tabs were closed, and
# before it ended xschem. Without a display there is no `winfo`: the Quit raised there and
# xschem did not end. One tab is enough; with two the second was closed already.
#
#   W   without a display (the rows the cure is for): Quit with one tab, the questions
#       answered by a stand-in: nothing is raised and xschem ends; Yes saved, No dropped,
#       Cancel leaves all. With an edit in ANOTHER tab or window the Quit asks nothing,
#       closes nothing and RAISES one sentence that names the sheets and the cure (W5); a
#       name that stands for two sheets says so (W8). With a move in hand in the tab the
#       Quit is called in, that refused Quit gives nothing up (W9: the join with issue 2113).
#   R   the same through the REAL end, in a child xschem without a display: the edit in the
#       main sheet and the Quit in the other context, and the other way round, each with
#       the autosave on and off: a `catch` gets rc 1 and the sentence, the process is up
#       after the Quit, the edit is on its sheet, the files are as before; then the command
#       the sentence names ends it.
#   D   on a display: the same Quits end as they did, both tabs asked about.
#
# `Ask Save` and `exit` are stand-ins that record (quit_road_lib.tcl). Rows read the FILES.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch quit_without_display_2106]
source [file join [file dirname [info script]] quit_road_lib.tcl]

proc sentence {cell} { return "Quit: unsaved changes in another tab or window ($cell), and without a display Quit cannot ask about them. Nothing was closed. Save them first, or end without saving: quit_xschem force" }
proc raised {r} { expr {[string match RAISED:* $r] ? [string range $r 0 60] : {}} }
proc clean_all {} {
  foreach w [xschem windows] { catch {xschem new_schematic switch [lindex $w 0] {} 0} ; catch {xschem set_modify 0} }
  fresh
}

if {[catch {

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; if {$GUI} { setup_tabbed_interface ; update } }
set arm [expr {$GUI ? {D} : {W}}]
set where [expr {$GUI ? {on a display} : {WITHOUT A DISPLAY}}]

group Q {
  fresh ; del V1
  set r [press {no} {quit_xschem}]
  check "${arm}1 $where, one tab, the bench edited, File > Quit Xschem, No: NOTHING IS RAISED and xschem ends; the bench was asked about once; the file is as it was and no autosave file is left (raised; what was asked; xschem ended; V1 in the file; autosave files)" \
    [list [raised $r] [kinds] $::EXITS [saved_has $::TB V1] [baks]] [list {} {save:tb.sch} 1 1 {}]
  clean_all

  fresh ; del V1
  set r [press {yes} {quit_xschem}]
  check "${arm}2 the same, Yes: nothing is raised, the bench is saved without V1 and xschem ends (raised; what was asked; xschem ended; V1 in the file; R1 in the file; autosave files)" \
    [list [raised $r] [kinds] $::EXITS [saved_has $::TB V1] [saved_has $::TB R1] [baks]] [list {} {save:tb.sch} 1 0 1 {}]
  clean_all

  fresh ; del V1
  set b0 [baks]
  set r [press {cancel} {quit_xschem}]
  check "${arm}3 the same, Cancel: nothing is raised, xschem does not end, the edit and its autosave file are as they were (raised; xschem ended; `*`; V1 on the sheet; the autosave files as they were; one there)" \
    [list [raised $r] $::EXITS [xschem get modified] [has V1] [expr {[baks] eq $b0}] [expr {[llength $b0] > 0}]] [list {} 0 1 0 1 1]
  clean_all

  fresh
  set r [press {} {quit_xschem}]
  check "${arm}4 one tab with nothing unsaved, Quit: nothing is asked, nothing is raised, xschem ends (raised; what was asked; xschem ended)" \
    [list [raised $r] [kinds] $::EXITS] [list {} {} 1]
  clean_all
}

group C {
  # the two ways out the tip names for a sheet with unsaved edits where nothing can be asked
  fresh ; del V1
  set sv [catch {xschem save} e]
  set r [press {} {quit_xschem}]
  check "${arm}6 $where, the bench edited, `xschem save`, then Quit: nothing is asked, nothing is raised, xschem ends, the file holds the edit (the save raised; raised; what was asked; xschem ended; V1 in the file)" \
    [list $sv [raised $r] [kinds] $::EXITS [saved_has $::TB V1]] [list 0 {} {} 1 0]
  clean_all

  fresh ; del V1
  set r [press {} {xschem exit closewindow force}]
  check "${arm}7 $where, the bench edited, `xschem exit closewindow force`: nothing is asked, nothing is raised, xschem ends, the file is as it was (raised; what was asked; xschem ended; V1 in the file)" \
    [list [raised $r] [kinds] $::EXITS [saved_has $::TB V1]] [list {} {} 1 1]
  clean_all
}

group T {
  # two tabs: the bench edited in the first, another cell edited in the second; Quit is
  # pressed in the second
  fresh ; del V1
  set mk [catch {xschem new_schematic create {} $::OTHER} e]
  if {$GUI} { update }
  set t2 [xschem get current_win_path]
  del R7
  set tbb [file join $scratch tb~.sch]
  set b1 [expr {[file exists $tbb] ? [rbin $tbb] : {nofile}}]
  set r [press {no no} {quit_xschem}]
  set left [expr {[file exists $tbb] ? [expr {[rbin $tbb] eq $b1}] : {gone}}]
  if {$GUI} {
    check "D5 on a display, two tabs, each with an edit, Quit pressed in the second, No and No: both are asked about, the second first; xschem ends; the files are as they were and no autosave file is left (the second tab made; raised; what was asked; xschem ended; V1 and R7 in the files; autosave files)" \
      [list [expr {!$mk && $t2 ne {.drw}}] [raised $r] [kinds] $::EXITS [saved_has $::TB V1] [saved_has $::OTHER R7] [baks]] \
      [list 1 {} {save:other.sch save:tb.sch} 1 1 1 {}]
  } else {
    check "W5 WITHOUT A DISPLAY, two tabs, each with an edit, Quit called in the second: NOTHING is asked, nothing is closed, xschem does not end, and the Quit RAISES the sentence that names the first tab's sheet and the cure; both files are as they were, the first tab's autosave file has the bytes it had (the second tab made; what the Quit raised; what was asked; tabs; xschem ended; V1 and R7 in the files; the autosave file the same)" \
      [list [expr {!$mk && $t2 ne {.drw}}] $r [kinds] [llength [xschem windows]] $::EXITS [saved_has $::TB V1] [saved_has $::OTHER R7] $left] \
      [list 1 "RAISED:[sentence tb.sch]" {} 2 0 1 1 1]
  }
  clean_all
}

# THE JOIN OF ISSUES 2106 AND 2113 (the eleventh round's join J_HAND; quit_xschem,
# src/xschem.tcl): the refused Quit of W5 with a MOVE IN HAND in the tab the Quit is called
# in. The refusal returns before Quit's questions (quit_ask_all, hierarchy_ask), where issue
# 2113's give-up stands: a Quit that asks nothing and closes nothing gives nothing up. The
# block is still on the pointer, no sentence of a give-up is said, and Escape then puts it
# back as it always did.
group M {
  if {$GUI} {
    puts "skip: W9 the row of a move in hand at the refused Quit runs on the arm without a display"
  } else {
    fresh ; del V1
    set mk [catch {xschem new_schematic create {} $::OTHER} e]
    set t2 [xschem get current_win_path]
    del R7
    xschem unselect_all ; xschem select instance [idx R9]
    set at0 [lrange [xschem instance_coord R9] 2 3]
    xschem callback $t2 2 400 300 109 0 0 0
    xschem callback $t2 6 430 320 0 0 0 0 ; xschem callback $t2 6 460 340 0 0 0 0
    set was [expr {([xschem get ui_state] & 32) != 0}]
    set ::CIW {}
    set r [press {} {quit_xschem}]
    set still [expr {([xschem get ui_state] & 32) != 0}]
    set told [llength [lsearch -all -glob $::CIW {*given up*}]]
    set line [string match {*given up*} [xschem get statusmsg]]
    xschem callback $t2 2 460 340 65307 0 0 0
    set then [list [expr {([xschem get ui_state] & 96) != 0}] [expr {[lrange [xschem instance_coord R9] 2 3] eq $at0}] [has R7] [xschem get modified]]
    check "W9 (the join of issues 2106 and 2113) WITHOUT A DISPLAY, two tabs, each with an edit, A MOVE IN HAND in the second (R9 on the pointer), Quit called there: the Quit RAISES its sentence, asks nothing and closes nothing, and GIVES NOTHING UP: the move is still in hand, no sentence of a give-up is said; Escape then puts R9 back in its place, and the tab's own edit is as it was (the second tab made; a move was in hand; what the Quit raised; what was asked; the move still in hand; sentences of a give-up in the Command window, in the status line; tabs; xschem ended; after Escape: {in hand, R9 in its place, R7 on the sheet, the mark})" \
      [list [expr {!$mk && $t2 ne {.drw}}] $was $r [kinds] $still $told $line [llength [xschem windows]] $::EXITS $then] \
      [list 1 1 "RAISED:[sentence tb.sch]" {} 1 0 0 2 0 {0 1 0 1}]
    xschem unselect_all
    clean_all
  }
}

group N {
  if {$GUI} {
    puts "skip: W8 the row of the sentence's names runs on the arm without a display"
  } else {
    # two sheets of ONE NAME in two folders, each edited in a tab of its own; the Quit in a third
    set sub [file join $scratch sub] ; file mkdir $sub
    wfile [file join $sub tb.sch] $::OTHERTEXT
    fresh ; del V1
    set mk1 [catch {xschem new_schematic create {} [file join $sub tb.sch]} e]
    del R7
    set mk2 [catch {xschem new_schematic create {} $::OTHER} e]
    set r [press {} {quit_xschem}]
    check "W8 WITHOUT A DISPLAY, two sheets of one name in two folders (tb.sch and sub/tb.sch), each edited in a tab of its own, the Quit called in a third tab: the sentence says that the name stands for two sheets; nothing is asked, three tabs stand (the two tabs made; what the Quit raised; what was asked; tabs; xschem ended)" \
      [list [list $mk1 $mk2] $r [kinds] [llength [xschem windows]] $::EXITS] \
      [list {0 0} "RAISED:[sentence {tb.sch (2 sheets)}]" {} 3 0]
    clean_all
    file delete -force $sub
  }
}

# THE REAL END, in a child xschem without a display (nothing is a stand-in there): two
# contexts, ONE unsaved edit, the Quit called in the context that has none.
#   main:  the edit in the main sheet (V1 off tb.sch), the Quit in the other context
#   other: the edit in the other context (R7 off other.sch), the Quit in the main one
# The child writes what it sees to a report; a line that is not there was not reached (the
# process had ended). After the Quit it runs `cmd`. Returns {the report's lines, the
# lines `Quit: ...` on the child's terminal, the files in its folder after it ended}.
proc child_quit {orient autos cmd} {
  set dir [file join $::scratch child_${orient}_$autos] ; file delete -force $dir ; file mkdir $dir
  set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
  wfile [file join $dir tb.sch] "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/res} 200 0 0 0 {name=R1 value=1k}"
  wfile [file join $dir other.sch] "$head\nC {devices/res} 100 0 0 0 {name=R7 value=7k}\nC {devices/res} 300 0 0 0 {name=R9 value=9k}"
  set body {
set d {@DIR@}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc idx {nm} { set n [xschem get instances] ; for {set i 0} {$i < $n} {incr i} { if {![catch {xschem getprop instance $i name} g] && $g eq $nm} { return $i } } ; return -1 }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc names {} { lsort [glob -nocomplain -directory $::d -tails *.sch] }
proc snap {} { set o {} ; foreach f [names] { set h [open [file join $::d $f] r] ; fconfigure $h -translation binary ; lappend o $f [read $h] ; close $h } ; return $o }
set ::autosave_backup @AUTOS@ ; set no_recent_files 1 ; set ::tabbed_interface 1 ; set ::descend_readonly 0
xschem load [file join $d tb.sch]
if {"@ORIENT@" eq "main"} { del V1 }
xschem new_schematic create {} [file join $d other.sch]
set t2 [xschem get current_win_path]
if {"@ORIENT@" eq "other"} { del R7 ; xschem new_schematic switch .drw }
set here [xschem get current_win_path]
set s0 [snap]
rep "BEFORE files={[names]} windows=[llength [xschem windows]]"
set rc [catch {quit_xschem} r]
if {"@ORIENT@" eq "main"} { xschem new_schematic switch .drw ; set on [list [xschem get modified] [expr {[idx V1] >= 0}]] } else { xschem new_schematic switch $t2 ; set on [list [xschem get modified] [expr {[idx R7] >= 0}]] }
xschem new_schematic switch $here
rep "AFTER rc=$rc r={$r} windows=[llength [xschem windows]] edit={$on} same=[expr {[snap] eq $s0}]"
set rc [catch {@CMD@} r]
rep "STILLUP rc=$rc windows=[llength [xschem windows]]"
exit 0
}
  wfile [file join $dir child.tcl] [string map [list @DIR@ $dir @ORIENT@ $orient @AUTOS@ $autos @CMD@ $cmd] $body]
  catch {exec timeout 90 [info nameofexecutable] --nogui --pipe -q --nolog --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null}
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  set said {} ; catch { foreach ln [split [rbin [file join $dir out.txt]] \n] { if {[string match {Quit: *} $ln]} { lappend said $ln } } }
  return [list $rep $said [lsort [glob -nocomplain -directory $dir -tails *.sch]]]
}
group R {
  if {$GUI} {
    puts "skip: R1 R2 R3 R4 the rows of a child xschem without a display run on the arm without one"
  } else {
    foreach {row orient autos cell bak} {R1 main 1 tb.sch tb~.sch  R2 main 0 tb.sch {}  R3 other 1 other.sch other~.sch  R4 other 0 other.sch {}} {
      set before [lsort [concat {other.sch tb.sch} $bak]]
      lassign [child_quit $orient $autos {quit_xschem force}] rep said files
      check "$row THE REAL END, no display, two contexts, [expr {$orient eq {main} ? {the edit in the MAIN sheet and the Quit called in the other context} : {the edit in the OTHER context and the Quit called in the main one}}], the autosave [expr {$autos ? {ON} : {OFF}}]: the Quit RAISES (a `catch` gets rc 1 and the sentence, which names the sheet and the cure), the process is UP, both contexts stand, the edit is on its sheet with its mark, every file is byte for byte as before the Quit; the error is the saying: nothing else is written on the child's terminal. Then the command it names, `quit_xschem force`, ENDS xschem (no line after it) and the saved files are as they were (the report's lines; lines on the terminal; the files after the end)" \
        [list $rep $said $files] \
        [list [list "BEFORE files={$before} windows=2" "AFTER rc=1 r={[sentence $cell]} windows=2 edit={1 0} same=1"] {} $before]
    }
    # measured, and pinned: what `xschem exit closewindow force` does in the same state (it
    # is NOT the command the sentence names)
    foreach {row orient cell bak} {R5 main tb.sch tb~.sch  R6 other other.sch other~.sch} {
      lassign [child_quit $orient 1 {xschem exit closewindow force}] rep said files
      puts "note: $row after the refused Quit, `xschem exit closewindow force` in the context the Quit was called in ($orient): report={[lrange $rep 2 end]} files after={$files}"
    }
  }
}

if {!$tab0} { set ::tabbed_interface 0 ; if {$GUI} { setup_tabbed_interface ; update } }

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
