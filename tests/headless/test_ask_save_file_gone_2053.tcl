# test_ask_save_file_gone_2053.tcl -- issue 2053: `Ask Save` for a sheet whose file is no
# longer on the disk says so, and that No leaves nothing of the sheet.
#
# The user's answer of 8 December 2026: "The question says that the file is gone: `Ask Save`
# for such a sheet says that its file is no longer on the disk and that `No` leaves nothing
# of the sheet."
#
#   G   both arms. `xschem get file_gone` names a sheet whose file was on the disk when the
#       window read it and is not there now, and no other: not a sheet whose file is there, not
#       a new sheet that never had a file, not a sheet opened under a name with no file. The
#       question of Quit, of Ctrl-w and, for a sheet above the one on screen, of a Quit from
#       inside a block, carries the paragraph for such a sheet and for no other. Yes writes
#       the file anew; No leaves neither file nor autosave file (what the sentence says);
#       Cancel leaves all as it was. A file that is there in a folder that cannot be
#       searched is not told to be gone.
#   B   on a display: the real box `Ask Save` with the paragraph is whole on the screen with
#       its three buttons.
#
# `Ask Save` is a stand-in that records its words (quit_road_lib.tcl). Rows read the FILES.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch ask_save_file_gone_2053]
source [file join [file dirname [info script]] quit_road_lib.tcl]

set GONE {Its file is no longer on the disk: Yes writes it anew, No leaves nothing of this sheet.}
proc says {text} { expr {[string first $::GONE $text] >= 0} }

if {[catch {

group G {
  fresh
  set g0 [xschem get file_gone]
  del V1
  set g1 [xschem get file_gone]
  file delete $::TB
  set g2 [xschem get file_gone]
  check "G1 `xschem get file_gone`: empty for a sheet whose file is on the disk, edited or not; it names the level of the sheet on screen once the file has gone" \
    [list $g0 $g1 $g2] [list {} {} 0]

  set b0 [baks]
  set r [press {cancel} {quit_xschem}]
  check "G2 the bench edited, its file gone from the disk, File > Quit Xschem: `Ask Save` says that the file is no longer on the disk, that Yes writes it anew and that No leaves nothing of the sheet, between the first sentence and the question; Cancel: the sheet keeps its edit and its mark, its autosave file is as it was, xschem is not ended" \
    [list [kinds] [wholes] [has V1] [xschem get modified] [expr {[baks] eq $b0}] [llength $b0] [ended $r]] \
    [list {save:tb.sch} [list "Schematic \"tb.sch\" has unsaved changes.  $GONE  Save changes before quitting?"] 0 1 1 2 $END0]

  set r [press {cancel} {close_schematic_window}]
  check "G3 the same sheet at Ctrl-w: the same paragraph, with the close's own question" \
    [list [kinds] [wholes] [has V1] [xschem get modified]] \
    [list {save:tb.sch} [list "Schematic \"tb.sch\" has unsaved changes.  $GONE  Save changes before closing?"] 0 1]

  set r [press {yes} {quit_xschem}]
  check "G4 Yes there: the file is written anew and holds the edit (no V1, R1 there), no autosave file is left" \
    [list [kinds] [file exists $::TB] [expr {[file exists $::TB] && ![saved_has $::TB V1] && [saved_has $::TB R1]}] [baks] [ended $r]] \
    [list {save:tb.sch} 1 1 {} $END1]

  fresh ; del V1 ; file delete $::TB
  set r [press {no} {quit_xschem}]
  check "G5 No there, as the box says: neither the file nor an autosave file is left" \
    [list [kinds] [says [lindex [wholes] 0]] [file exists $::TB] [baks] [ended $r]] [list {save:tb.sch} 1 0 {} $END1]

  fresh ; del V1 ; down x1 ; del R1
  file delete $::TB
  set g [xschem get file_gone]
  set r [press {no cancel} {quit_xschem}]
  check "G6 inside the edited block with the bench edited above, the BENCH's file gone: the level of the bench is named; the question about the block reads as ever, the question about the bench carries the paragraph; Cancel: the window is in the block, both autosave files are there" \
    [list $g [kinds] [says [lindex [wholes] 0]] [says [lindex [wholes] 1]] [at] [llength [baks]]] \
    [list 0 {save:blk.sch save:tb.sch} 0 1 {1 blk.sch} 4]

  fresh ; del V1 ; down x1 ; del R1
  file delete $::BLK
  set g [xschem get file_gone]
  set r [press {cancel} {quit_xschem}]
  check "G7 the same with the BLOCK's file gone: the level of the block is named and its question carries the paragraph" \
    [list $g [kinds] [says [lindex [wholes] 0]]] [list 1 {save:blk.sch} 1]

  fresh
  xschem set_modify 0 ; xschem clear force
  set ::autosave_backup 0
  xschem instance {devices/res} 0 0 0 0 {name=R55 value=1}
  set g [xschem get file_gone]
  set r [press {cancel} {quit_xschem}]
  check "G8 a new sheet that never had a file, edited: it is not named, and its question reads as ever (nothing says a file is gone)" \
    [list $g [xschem get modified] [llength [kinds]] [says [lindex [wholes] 0]]] [list {} 1 1 0]
  xschem set_modify 0 ; xschem clear force
  set ::autosave_backup 1

  fresh
  set newcell [file join $scratch brandnew.sch]
  file delete $newcell
  xschem set_modify 0
  xschem load $newcell
  set ::autosave_backup 0
  xschem instance {devices/res} 0 0 0 0 {name=R56 value=1}
  set g [xschem get file_gone]
  set r [press {cancel} {quit_xschem}]
  check "G9 a sheet opened under a name that has no file (a new cell), edited: not named, the question reads as ever" \
    [list [file tail [xschem get schname]] $g [xschem get modified] [says [lindex [wholes] 0]]] [list brandnew.sch {} 1 0]
  xschem set_modify 0 ; xschem clear force
  set ::autosave_backup 1

  fresh ; del V1
  xschem save
  file delete $::TB
  del R1
  set g [xschem get file_gone]
  set r [press {cancel} {quit_xschem}]
  check "G10 a sheet this window saved, whose file went afterwards, then edited again: named, and the question carries the paragraph" \
    [list $g [says [lindex [wholes] 0]]] [list 0 1]

  # the file is THERE and its folder cannot be searched: nothing says the file is gone
  if {![catch {exec id -u} uid] && $uid eq {0}} {
    puts "skip: G11 a folder closed to a search stops nothing for the user root"
  } else {
    set sub [file join $scratch closed] ; file mkdir $sub
    set SUBF [file join $sub tbc.sch] ; wfile $SUBF $::OTHERTEXT
    xschem set_modify 0 ; xschem clear force
    set ::autosave_backup 0
    xschem load $SUBF
    del R7
    file attributes $sub -permissions 0000
    set g [xschem get file_gone]
    set r [press {cancel} {quit_xschem}]
    file attributes $sub -permissions 0755
    check "G11 an edited sheet whose FOLDER is closed to a search while its file is still there: the sheet is not named (only a file that is gone is), and its question reads as ever; Cancel keeps the edit, and the file is there" \
      [list $g [llength [kinds]] [says [lindex [wholes] 0]] [file exists $SUBF] [has R7] [xschem get modified]] [list {} 1 0 1 0 1]
    xschem set_modify 0 ; xschem clear force
    set ::autosave_backup 1
  }
  fresh
}

if {!$GUI} {
  puts "skip: B1 the real box `Ask Save` (no display)"
} else {
group B {
  fresh ; del V1 ; update ; file delete $::TB
  set ::t_box {}
  proc t_real_poll {t0} {
    if {[winfo exists .dialog] && [winfo ismapped .dialog] && [winfo exists .dialog.f1.b3]} {
      if {![info exists ::t_sight]} { set ::t_sight 1 ; after 250 [list t_real_poll $t0] ; return }
      unset ::t_sight
      update idletasks
      set sw [winfo screenwidth .dialog] ; set sh [winfo screenheight .dialog]
      set in 1
      foreach b {.dialog.f1.b1 .dialog.f1.b2 .dialog.f1.b3} {
        set x [winfo rootx $b] ; set y [winfo rooty $b]
        if {$x < 0 || $y < 0 || $x + [winfo width $b] > $sw || $y + [winfo height $b] > $sh} { set in 0 }
      }
      set ::t_box [list [wm title .dialog] [says [.dialog.l1 cget -text]] $in \
        [.dialog.f1.b1 cget -text] [.dialog.f1.b2 cget -text] [.dialog.f1.b3 cget -text] \
        [expr {[winfo reqwidth .dialog.l1] <= [winfo width .dialog]}]]
      .dialog.f1.b2 invoke
      return
    }
    if {[clock milliseconds] - $t0 < 15000} { after 80 [list t_real_poll $t0] }
  }
  after 80 [list t_real_poll [clock milliseconds]]
  with_real_ask_save { set r [press {} {quit_xschem}] }
  check "B1 the real box for such a sheet: `Ask Save`, its text carries the paragraph and is not wider than the box, the three buttons Yes, Cancel and No are whole on the screen; Cancel leaves the edit" \
    [list $::t_box [has V1] [xschem get modified] [lindex $r 1]] [list {{Ask Save} 1 1 Yes Cancel No 1} 0 1 0]
  fresh
}
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
