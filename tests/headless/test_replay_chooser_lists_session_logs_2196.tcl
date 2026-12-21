# test_replay_chooser_lists_session_logs_2196.tcl -- issue 2196: two small things met on the
# way of a replayed log.
#
# ONE. The chooser of Tools > `Replay action log...` opened with the file type `Action logs
# (*.log)`. A session's log is `Xschem.log` or, when that name is taken, `Xschem.log.<n>`:
# of a folder's session logs only the first was listed; the others had to be typed, or `All
# files` picked. The file type now holds `.log` and `.log.*` (replay_action_log_filetypes,
# read by replay_action_log_dialog).
# TWO. The question about a cell's own schematic (`Do you want to open this cell's own
# schematic instead?`, get_sch_from_sym() in src/actions.c) came in a box whose title bar read
# `Ask Save`, though nothing is saved there. The box now has a title of its own for the
# length of that question (::ask_save_title, read by ask_save); every other box of ask_save
# is still `Ask Save`.
#
#   F1  both arms: the patterns of the file type `Action logs`, turned as Tk's chooser turns
#       them, name every session log of a folder and nothing else of it
#   F2  a display: the REAL chooser, opened by the door on a folder of session logs: the
#       filter it shows and the files it lists (asked of Tk's own list maker), then Cancel
#   F3  a display: `All files` is still the second file type
#   T1  a display: the REAL box of the question about a cell's own schematic: its title,
#       its two buttons; answered No, nothing was opened
#   T2  a display: the box of a Quit over an unsaved edit is still `Ask Save`; the caller's
#       title is not left behind
#   T3  both arms: a stand-in for ask_save with the two arguments it always had is still
#       called with two (the title is not a third argument)
#
# Every wait is a poll with a bound. Nothing of the tree is written.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name replay_chooser_2196
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
catch {test_sim_registry_isolate}

set OWN_TITLE {Open the cell's own schematic?}
# the session logs of a folder, as the action log names them (src/util.c), and two files
# that are no log
set LOGDIR [file join $scratch logs]
file mkdir $LOGDIR
set SESSION {Xschem.log}
for {set i 1} {$i <= 9} {incr i} { lappend SESSION Xschem.log.$i }
lappend SESSION Xschem.log.38
foreach f [concat $SESSION {notes.txt bench.sch}] { wfile [file join $LOGDIR $f] "# xschem action log" }

# the glob patterns Tk's chooser makes of one file type's extensions (::tk::FDGetFileTypes:
# a leading `.` becomes `*.`; anything else is a pattern as it stands)
proc t_patterns {exts} {
  set out {}
  foreach e $exts { regsub {^[.]} $e {*.} e ; lappend out $e }
  return $out
}
proc t_listed {dir patterns} {
  set out {}
  foreach f [lsort -dictionary [glob -nocomplain -tails -directory $dir -type f -- {*}$patterns]] { lappend out $f }
  return [lsort -dictionary -unique $out]
}

if {[catch {

group F {
  # the file types the door hands its chooser, read at a stand-in for the chooser that is
  # given up at once (so the row reads the door itself, on any code)
  set had [llength [info commands ::tk_getOpenFile]]
  if {$had} { rename ::tk_getOpenFile ::t_real_chooser0 }
  set ::t_ft {}
  proc ::tk_getOpenFile {args} { catch {set ::t_ft [dict get $args -filetypes]} ; return {} }
  catch {replay_action_log_dialog}
  rename ::tk_getOpenFile {}
  if {$had} { rename ::t_real_chooser0 ::tk_getOpenFile }
  set types $::t_ft
  set first [lindex $types 0]
  set listed [t_listed $LOGDIR [t_patterns [lindex $first 1]]]
  puts "say: F1 the file type {[lindex $first 0]} holds {[lindex $first 1]}; of [llength [glob -nocomplain -tails -directory $LOGDIR *]] files in the folder it lists [llength $listed]"
  check "F1 the first file type of the door's chooser is `Action logs`, and its patterns, turned as Tk's chooser turns them, list EVERY session log of a folder (Xschem.log, Xschem.log.1 to .9, Xschem.log.38) and neither of the two files that are no log (the type's name; how many are listed; the list is the session logs; a file that is no log is listed)" \
    [list [lindex $first 0] [llength $listed] [expr {$listed eq [lsort -dictionary $SESSION]}] [expr {[lsearch -exact $listed notes.txt] >= 0}]] \
    [list {Action logs} [llength $SESSION] 1 0]
  check "F3 `All files` is still the chooser's second file type" [lindex $types 1] {{All files} *}

  if {!$GUI} {
    puts "skip: F2 the real chooser, its filter and its list (no display: the chooser is a window)"
  } else {
    # THE REAL CHOOSER, opened by the door; a poll waits for its file list, reads the filter
    # it shows and asks Tk's own list maker what it lists, then presses Cancel
    set ::INITIALLOGDIR $LOGDIR
    set ::t_ch {}
    proc t_ch_poll {t0} {
      set w .__tk_filedialog
      if {[winfo exists $w] && [winfo ismapped $w]} {
        upvar #0 ::tk::dialog::file::__tk_filedialog data
        if {[info exists data(filter)] && [info exists data(cancelBtn)] && [winfo exists $data(cancelBtn)]} {
          if {![info exists ::t_ch_seen]} { set ::t_ch_seen 1 ; after 300 [list t_ch_poll $t0] ; return }
          unset ::t_ch_seen
          set shown {}
          catch {set shown [$data(typeMenuBtn) cget -text]}
          set files {}
          catch {
            set old [pwd] ; cd $data(selectPath)
            set files [::tk::dialog::file::GlobFiltered [pwd] {f b c l p s}]
            cd $old
          }
          set ::t_ch [list [wm title $w] $shown $data(filter) $files [file tail $data(selectPath)]]
          $data(cancelBtn) invoke
          return
        }
      }
      if {[clock milliseconds] - $t0 < 20000} { after 100 [list t_ch_poll $t0] } else { set ::t_ch timeout }
    }
    after 100 [list t_ch_poll [clock milliseconds]]
    set r {}
    set rc [catch {replay_action_log_dialog} r]
    update
    puts "say: F2 the chooser: title, file type shown, filter, folder: {[lindex $::t_ch 0]} {[lindex $::t_ch 1]} {[lindex $::t_ch 2]} {[lindex $::t_ch 4]}; files listed: [llength [lindex $::t_ch 3]]"
    check "F2 THE REAL CHOOSER of Tools > `Replay action log...`, opened by the door on a folder of session logs: its title, the file type it shows, and the files it lists (asked of Tk's own list maker with the chooser's filter): every session log of the folder and no other file; Cancel: the door answers 0 and raises nothing (raised; the answer; the title; the type shown; how many listed; the list is the session logs)" \
      [list $rc $r [lindex $::t_ch 0] [lindex $::t_ch 1] [llength [lindex $::t_ch 3]] [expr {[lindex $::t_ch 3] eq [lsort -dictionary $SESSION]}]] \
      [list 0 0 {Replay action log} {Action logs (*.log,*.log.*)} [llength $SESSION] 1]
  }
}

group T {
  # a stand-in with the two arguments ask_save always had (most suites of the tree have one)
  set ::t_args {}
  rename ::ask_save ::t_real_ask_save
  proc ::ask_save {{ask {save file?}} {cancel 1}} { lappend ::t_args [list [string match {*own schematic instead?*} $ask] $cancel [expr {[info exists ::ask_save_title] ? $::ask_save_title : {unset}}]] ; return no }
  fresh
  xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
  xschem unselect_all ; xschem select instance [idx x9]
  set rc [catch {xschem descend -fallback} r]
  rename ::ask_save {} ; rename ::t_real_ask_save ::ask_save
  if {$GUI} {
    check "T3 a stand-in for ask_save with the two arguments it always had is called with two at the question about a cell's own schematic: nothing is raised, it sees the question, `0` for the buttons, and the title the caller gave; No leaves the window on the bench; the title is not left behind (raised; what the stand-in saw; where the window is; the title after)" \
      [list $rc $::t_args [at] [expr {[info exists ::ask_save_title] && $::ask_save_title ne {} ? $::ask_save_title : {none}}]] \
      [list 0 [list [list 1 0 $OWN_TITLE]] {0 tb.sch} none]
  } else {
    check "T3 without a display nobody is asked at a way down whose `schematic` attribute names a file that is not there (the stand-in for ask_save is not called), as before; nothing is raised and no title is left behind (raised; calls of the stand-in; the title after)" \
      [list $rc $::t_args [expr {[info exists ::ask_save_title] && $::ask_save_title ne {} ? $::ask_save_title : {none}}]] \
      [list 0 {} none]
  }
  xschem set_modify 0

  if {!$GUI} {
    puts "skip: T1 T2 T4 the real box, its title and its keyboard (no display: no box comes up)"
  } else {
    # every box `.dialog` that comes up is written down (title, buttons) and answered
    set ::t_boxes {}
    proc t_box_poll {button t0} {
      if {[winfo exists .dialog] && [winfo ismapped .dialog] && [winfo exists .dialog.f1.b1]} {
        if {![info exists ::t_sight]} { set ::t_sight 1 ; after 150 [list t_box_poll $button $t0] ; return }
        unset ::t_sight
        set btns {} ; foreach b {b1 b2 b3} { catch {lappend btns [.dialog.f1.$b cget -text]} }
        lappend ::t_boxes [list [wm title .dialog] $btns [string match {*own schematic instead?*} [.dialog.l1 cget -text]]]
        catch {.dialog.f1.$button invoke}
        return
      }
      if {[clock milliseconds] - $t0 < 15000} { after 60 [list t_box_poll $button $t0] }
    }
    fresh
    xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
    xschem unselect_all ; xschem select instance [idx x9]
    after 60 [list t_box_poll b3 [clock milliseconds]]
    set rc [catch {xschem descend -fallback} r]
    update
    check "T1 THE REAL BOX of the question about a cell's own schematic: its title bar reads `$OWN_TITLE`, not `Ask Save`; Yes and No; answered No: nothing was opened, the window is on the bench (raised; the boxes: title, buttons, the question is in the box; where the window is)" \
      [list $rc $::t_boxes [at]] [list 0 [list [list $OWN_TITLE {Yes No} 1]] {0 tb.sch}]

    # the box of a Quit over an unsaved edit is still `Ask Save`
    set ::t_boxes {}
    rename ::exit ::t_real_exit
    proc ::exit {args} { incr ::t_exits ; return }
    set ::t_exits 0
    after 60 [list t_box_poll b2 [clock milliseconds]]
    set rc [catch {quit_xschem} r]
    update
    rename ::exit {} ; rename ::t_real_exit ::exit
    check "T2 the box of File > `Quit Xschem` over the unsaved edit, right after: still `Ask Save`, with Yes, Cancel and No; Cancel ends nothing; the caller's title of the box before is not left behind (the boxes: title, buttons, the own-schematic question is in the box; ends of xschem; the title variable)" \
      [list $::t_boxes $::t_exits [expr {[info exists ::ask_save_title] && $::ask_save_title ne {} ? $::ask_save_title : {none}}]] \
      [list [list [list {Ask Save} {Yes Cancel No} 0]] 0 none]
    xschem set_modify 0

    # T4 (issue 2227, every box): this box takes the keyboard too, and gives it back
    catch {xschem library_manager} ; update
    set t0 [clock milliseconds]
    while {![winfo exists .libmgr.pw.lib.lb] || ![winfo ismapped .libmgr]} { update ; after 50 ; if {[clock milliseconds] - $t0 > 10000} break }
    fresh
    xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
    xschem unselect_all ; xschem select instance [idx x9]
    catch {focus -force .libmgr.pw.lib.lb} ; update
    set was [test_keyboard_where .libmgr.pw.lib.lb]
    set ::t_kb {} ; set ::t_kb_after {}
    proc t_kb_poll {t0} {
      if {[winfo exists .dialog] && [winfo ismapped .dialog] && [winfo exists .dialog.f1.b1]} {
        if {![info exists ::t_sight]} { set ::t_sight 1 ; after 250 [list t_kb_poll $t0] ; return }
        unset ::t_sight
        lappend ::t_kb [list [wm title .dialog] [focus -displayof .]]
        lassign [winfo pointerxy .] X Y
        event generate . <KeyPress> -keysym n -rootx $X -rooty $Y -time 9000
        event generate . <KeyRelease> -keysym n -rootx $X -rooty $Y -time 9060
        set ::t_kb_after [after 1500 { if {[winfo exists .dialog]} { lappend ::t_kb clicked ; catch {.dialog.f1.b3 invoke} } }]
        return
      }
      if {[clock milliseconds] - $t0 < 15000} { after 60 [list t_kb_poll $t0] }
    }
    after 60 [list t_kb_poll [clock milliseconds]]
    set rc [catch {xschem descend -fallback} r]
    catch {after cancel $::t_kb_after}
    update
    set kb_after [test_keyboard_first .libmgr.pw.lib.lb]
    check "T4 EVERY BOX (issue 2227): the question about a cell's own schematic asked with the keyboard in the Library Manager's list: its box has the keyboard, the key `n` answers No (the window stays on the bench), and when the box has gone the keyboard is back in the Library Manager's list (raised; the widget with the keyboard before; the boxes: title, the widget with the keyboard; where the window is; the widget with the keyboard after)" \
      [list $rc $was $::t_kb [at] $kb_after] [list 0 .libmgr.pw.lib.lb [list [list $OWN_TITLE .dialog]] {0 tb.sch} .libmgr.pw.lib.lb]
    catch {destroy .libmgr}
    xschem set_modify 0
  }
}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

catch { fresh }
catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
