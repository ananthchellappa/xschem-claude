# test_quit_names_the_tab_2104.tcl -- issue 2104: with one bench open in two tabs, the
# question of a Quit says which tab it is about.
#
# The user's answer of 9 December 2026 (card `two-questions-of-one-quit-about-one-cell-in-two-
# tabs-read-the-same`, `name-tab`): "Name the tab in the question. The box then says which
# tab's bench it asks about."
#
#   N   on a display. One bench in two tabs, each with an edit of its own: File > Quit Xschem
#       asks twice, and each question carries, under its first sentence, one line with the
#       number of its tab as the title bar shows it while the box is up; a tab that is inside
#       a block is named with the sheet it shows. The first sentence, the paragraph of issue
#       2053 and the question itself are as they were. The line does not depend on the order
#       of the answers. Two spellings of one file (a linked folder) are one sheet. A window
#       of its own is named `window`.
#   K   what stays as it was: two tabs on two cells; a close (Ctrl-w) of a tab; one tab; two
#       new sheets that were never saved.
#   B   the real box `Ask Save` with the line is whole on the screen with its three buttons.
#   H   without a display one bench is not opened in two tabs (the box `Already open` cannot
#       be asked) and the question has no line; with an edit in another tab the Quit asks
#       nothing, closes nothing and raises its sentence (issue 2106).
#
# `Ask Save` is a stand-in that records its words (quit_road_lib.tcl). Rows read the FILES.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set scratch [test_scratch quit_names_the_tab_2104]
source [file join [file dirname [info script]] quit_road_lib.tcl]

# the number the engine gave a tab or window, and the line the question carries for it
proc num {w} { foreach e [xschem windows] { if {[lindex $e 0] eq $w} { return [lindex $e 5] } } ; return {} }
proc line_tab {n} { return "It is the sheet of tab \[$n\], the tab in front (the title bar has its number)." }
proc line_blk {n blk} { return "It is the sheet above \"$blk\" in tab \[$n\], the tab in front (the title bar has its number)." }
proc line_win {n} { return "It is the sheet of window \[$n\] (the title bar has its number)." }
set PLAIN {Schematic "tb.sch" has unsaved changes.}
set QQ {Save changes before quitting?}
# the bench opened in a second tab (the box `Already open` answered OK); the tab's path
proc tab2 {file} {
  set ::ANSWERS {ok ok ok}
  xschem new_schematic create {} $file ; update
  set ::ANSWERS {}
  return [xschem get current_win_path]
}
proc back1 {} { xschem new_schematic switch .drw ; catch {update} }
# the number in the main window's title bar while question n is up
proc title_now {n} { lappend ::TITLES [list $n [lindex [regexp -inline {\[[0-9]+\]} [wm title .]] 0]] }
proc note_title {n} { set ::DURING($n) [list title_now $n] }
proc clean_all {} {
  array unset ::DURING
  foreach w [xschem windows] { catch {xschem new_schematic switch [lindex $w 0] {} 0} ; catch {xschem set_modify 0} }
  fresh
}

if {[catch {

if {!$GUI} {
  puts "skip: N1 N2 N3 N4 N5 N6 N7 N8 K1 K2 K3 K4 B1 two tabs are asked about, and the title bar has a number, only with a display"
  group H {
    # without a display the box `Already open` cannot be asked: the bench is not opened a
    # second time, so no two tabs hold one sheet there, and the question has no line
    fresh
    set mk [catch {xschem new_schematic create {} $::TB} e]
    catch {del R1}
    set tabs [llength [xschem windows]]
    set r [press {cancel} {quit_xschem}]
    check "H1 without a display, the bench asked for in a second tab (it is not opened twice there: the box `Already open` cannot be asked), an edit, Quit (Cancel): ONE question with the words it always had, no line about a tab (raised at the second tab; tabs; what was asked; its words)" \
      [list $mk $tabs [kinds] [wholes]] [list 0 1 {save:tb.sch} [list "$PLAIN  $QQ"]]
    clean_all
    # two tabs on two cells, each with an edit: issue 2106's rule, the Quit asks nothing
    fresh ; del V1
    set mk [catch {xschem new_schematic create {} $::OTHER} e]
    catch {del R7}
    set r [press {cancel} {quit_xschem}]
    check "H2 without a display, two tabs on two cells, each edited, Quit: NOTHING is asked (the other tab cannot be asked about there, issue 2106), the Quit raises its sentence, both tabs stand, xschem does not end (the second tab made; what the Quit raised; what was asked; tabs; xschem ended)" \
      [list $mk $r [kinds] [llength [xschem windows]] $::EXITS] [list 0 {RAISED:Quit: unsaved changes in another tab or window (tb.sch), and without a display Quit cannot ask about them. Nothing was closed. Save them first, or end without saving: quit_xschem force} {} 2 0]
    clean_all
  }
} else {
  puts "skip: H1 H2 the rows of a session without a display"

set tab0 $::tabbed_interface
if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }

group N {
  # each tab on the bench, each with an edit of its own
  fresh ; del V1 ; update
  set t2 [tab2 $::TB]
  del R1 ; update
  back1
  set n1 [num .drw] ; set n2 [num $t2]
  set f0 [rbin $::TB] ; set b0 [baks]
  set ::TITLES {}
  note_title 1 ; note_title 2
  set r [press {no cancel} {quit_xschem}]
  check "N1 the bench in two tabs, each with an edit of its own, File > Quit Xschem (No, then Cancel): two questions; each has the first sentence it always had and, under it, the line with the number of ITS tab; the two numbers differ, and each is the number the title bar shows while that box is up" \
    [list [expr {$t2 ne {.drw} && $n1 ne $n2 && $n1 ne {} && $n2 ne {}}] [kinds] [firsts] [wholes] $::TITLES] \
    [list 1 {save:tb.sch save:tb.sch} [list $PLAIN $PLAIN] \
          [list "$PLAIN [line_tab $n1]  $QQ" "$PLAIN [line_tab $n2]  $QQ"] \
          [list [list 1 "\[$n1\]"] [list 2 "\[$n2\]"]]]
  set st {}
  foreach w [list .drw $t2] { xschem new_schematic switch $w ; update ; lappend st [list [at] [xschem get modified] [has V1] [has R1]] }
  back1
  check "N2 ...and after that Cancel nothing was closed, saved or dropped: both tabs stand with their own edit, the cell's file and the autosave file are as they were, xschem did not end" \
    [list $st [expr {[rbin $::TB] eq $f0}] [expr {[baks] eq $b0}] [lindex $r 1]] \
    [list [list {{0 tb.sch} 1 0 1} {{0 tb.sch} 1 1 0}] 1 1 0]

  # the order of the answers does not change the words: Yes for the first tab's bench saves
  # it at once, and the second question still names its tab
  set ::TITLES {}
  set r [press {yes cancel} {quit_xschem}]
  check "N3 the same Quit answered Yes for the first tab's bench (saved at once: V1 gone from the file, R1 there), then Cancel: the SECOND question still carries the line of its tab" \
    [list [kinds] [lindex [wholes] 1] [saved_has $::TB V1] [saved_has $::TB R1] [lindex $r 1]] \
    [list {save:tb.sch save:tb.sch} "$PLAIN [line_tab $n2]  $QQ" 0 1 0]
  clean_all

  # the first tab inside its block: what its tab shows is the block
  fresh ; del V1 ; down x1 ; update
  set t2 [tab2 $::TB]
  del R1 ; update
  back1
  set n1 [num .drw] ; set n2 [num $t2]
  set ::TITLES {}
  note_title 1 ; note_title 2
  set r [press {no cancel} {quit_xschem}]
  check "N4 the first tab INSIDE THE BLOCK (its bench edited above), the second tab on the bench with its own edit, Quit pressed in the block: the first question says that it is the sheet above \"blk.sch\" in its tab, the second names the second tab; the title bar has each number while its box is up" \
    [list [at] [kinds] [wholes] $::TITLES [lindex $r 1]] \
    [list {1 blk.sch} {save:tb.sch save:tb.sch} \
          [list "$PLAIN [line_blk $n1 blk.sch]  $QQ" "$PLAIN [line_tab $n2]  $QQ"] \
          [list [list 1 "\[$n1\]"] [list 2 "\[$n2\]"]] 0]
  clean_all

  # the paragraph of issue 2053 stays, after the line
  fresh ; del V1 ; update
  set t2 [tab2 $::TB]
  del R1 ; update
  back1
  set n1 [num .drw]
  file delete $::TB
  set r [press {cancel} {quit_xschem}]
  check "N5 the same two tabs with the bench's file gone from the disk: the first sentence, the line of the tab, then the paragraph of issue 2053 and the question, each as it was" \
    [list [kinds] [wholes]] \
    [list {save:tb.sch} [list "$PLAIN [line_tab $n1]  Its file is no longer on the disk: Yes writes it anew, No leaves nothing of this sheet.  $QQ"]]
  clean_all

  # two spellings of one file: the second tab through a linked folder
  fresh ; del V1 ; update
  set lnk [file join $scratch lnk]
  catch {file delete $lnk}
  set linked [expr {![catch {file link -symbolic $lnk $scratch}]}]
  if {!$linked} {
    puts "skip: N6 a linked folder could not be made in the scratch folder"
  } else {
    set t2 [tab2 [file join $lnk tb.sch]]
    del R1 ; update
    back1
    set n1 [num .drw] ; set n2 [num $t2]
    set r [press {no cancel} {quit_xschem}]
    check "N6 the bench under TWO SPELLINGS of its path (the second tab through a linked folder): the two questions name their tabs as with one spelling" \
      [list [expr {$t2 ne {.drw}}] [kinds] [wholes]] \
      [list 1 {save:tb.sch save:tb.sch} [list "$PLAIN [line_tab $n1]  $QQ" "$PLAIN [line_tab $n2]  $QQ"]]
    clean_all
    catch {file delete $lnk}
  }

  # the bench in a tab and in a window of its own
  fresh ; del V1 ; update
  set ::ANSWERS {ok ok ok}
  set mk [catch {xschem new_schematic create_window {} $::TB} e] ; update
  set ::ANSWERS {}
  set w2 [xschem get current_win_path]
  catch {del R1} ; update
  back1
  set n1 [num .drw] ; set n2 [num $w2]
  set r [press {no cancel} {quit_xschem}]
  check "N7 the bench in a tab and in a WINDOW OF ITS OWN, each edited: the first question names the tab, the second names the window by its number" \
    [list $mk [expr {$w2 ne {.drw}}] [kinds] [wholes]] \
    [list 0 1 {save:tb.sch save:tb.sch} [list "$PLAIN [line_tab $n1]  $QQ" "$PLAIN [line_win $n2]  $QQ"]]
  clean_all
}

group K {
  fresh ; del V1 ; update
  xschem new_schematic create {} $::OTHER ; update
  del R7 ; update
  back1
  set r [press {no cancel} {quit_xschem}]
  check "K1 two tabs on TWO CELLS, both edited, Quit: the two questions read as they always did (the cell's name tells the tab)" \
    [list [kinds] [wholes]] \
    [list {save:tb.sch save:other.sch} [list "$PLAIN  $QQ" "Schematic \"other.sch\" has unsaved changes.  $QQ"]]
  clean_all

  fresh ; del V1 ; update
  set t2 [tab2 $::TB]
  del R1 ; update
  set r [press {cancel} {close_schematic_window}]
  check "K2 the bench in two tabs, Ctrl-w in the second: the close's question reads as it always did (it is about the tab it was pressed in); Cancel leaves the tab" \
    [list [kinds] [wholes] [expr {[xschem get current_win_path] eq $t2}] [xschem get modified]] \
    [list {save:tb.sch} [list "$PLAIN  Save changes before closing?"] 1 1]
  clean_all

  fresh ; del V1 ; update
  set r [press {cancel} {quit_xschem}]
  check "K3 one tab, edited, Quit: the question reads as it always did" [list [kinds] [wholes]] [list {save:tb.sch} [list "$PLAIN  $QQ"]]
  clean_all

  # two new sheets that were never saved (xschem names them untitled.sch and untitled-1.sch):
  # two sheets, no file. The autosave is off for this row: an edit of an untitled sheet
  # would write its autosave file into the folder xschem was started in
  fresh
  set ::autosave_backup 0
  xschem clear force ; update
  set u1 [file tail [xschem get schname]]
  xschem set_modify 1
  xschem new_schematic create ; update
  set u2 [file tail [xschem get schname]]
  set t2 [xschem get current_win_path]
  xschem set_modify 1
  back1
  set r [press {no cancel} {quit_xschem}]
  set tabline 0
  foreach w [wholes] { if {[string match {*It is the sheet of*} $w]} { incr tabline } }
  check "K4 two tabs, each on a NEW SHEET THAT WAS NEVER SAVED, both marked edited, Quit: two questions, and neither carries the line (they are two sheets) (a second tab; the sheets' names; questions; questions with the line)" \
    [list [expr {$t2 ne {.drw}}] [list $u1 $u2] [llength [kinds]] $tabline] [list 1 {untitled.sch untitled-1.sch} 2 0]
  set ::autosave_backup 1
  clean_all
}

group U {
  # A TAB TWO LEVELS DOWN: a bench over a block over a block. The first tab edits the bench
  # and goes down one level; the second tab edits the bench and the middle block and goes
  # down two. The Quit is pressed in the second tab: its two questions say how far above
  # the sheet it shows each sheet is.
  set TB2 [file join $scratch tb2.sch] ; set MID [file join $scratch mid.sch]
  wfile [file join $scratch mid.sym] [rbin [file join $scratch blk.sym]]
  wfile $MID "$head\nC {devices/iopin} 100 -100 0 0 {name=p1 lab=A}\nC {devices/iopin} 100 100 0 0 {name=p2 lab=B}\nC {devices/res} 100 0 0 0 {name=R5 value=5k}\nC {colib/blk.sym} 400 0 0 0 {name=x1}"
  wfile $TB2 "$head\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/mid.sym} 500 0 0 0 {name=xm}"
  fresh ; xschem load $TB2 ; update
  del V1 ; down xm ; update
  set t2 [tab2 $TB2]
  del R1 ; down xm ; del R5 ; down x1 ; update
  set n2 [num $t2]
  set r [press {cancel} {quit_xschem}]
  set first [lindex [wholes] 0]
  xschem new_schematic switch $t2 ; catch {update}
  set r [press {no cancel} {quit_xschem}]
  check "N8 A TAB TWO LEVELS DOWN (bench, middle block, block; the bench and the middle block edited in it, another tab inside the middle block with its own edit of the bench), Quit pressed in it: its question about the middle block says `the sheet above \"blk.sch\"`, its question about the bench says `the sheet 2 levels above \"blk.sch\"`, each with the tab's number (where the tab is; the first question; the first two questions of the second Quit)" \
    [list [at] $first [lrange [wholes] 0 1]] \
    [list {2 blk.sch} "Schematic \"mid.sch\" has unsaved changes. It is the sheet above \"blk.sch\" in tab \[$n2\], the tab in front (the title bar has its number).  $QQ" \
          [list "Schematic \"mid.sch\" has unsaved changes. It is the sheet above \"blk.sch\" in tab \[$n2\], the tab in front (the title bar has its number).  $QQ" \
                "Schematic \"tb2.sch\" has unsaved changes. It is the sheet 2 levels above \"blk.sch\" in tab \[$n2\], the tab in front (the title bar has its number).  $QQ"]]
  puts "note: N8 every question of that second Quit: [wholes]"
  clean_all
  foreach f [list $TB2 $MID [file join $scratch mid.sym]] { file delete -force $f }
}

group B {
  fresh ; del V1 ; down x1 ; update
  set t2 [tab2 $::TB]
  del R1 ; update
  back1
  set n1 [num .drw]
  set ::t_box {}
  catch {unset ::t_sight}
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
      set ::t_box [list [wm title .dialog] [lindex [split [.dialog.l1 cget -text] \n] 1] $in \
        [.dialog.f1.b1 cget -text] [.dialog.f1.b2 cget -text] [.dialog.f1.b3 cget -text] \
        [expr {[winfo reqwidth .dialog.l1] <= [winfo width .dialog]}] \
        [expr {[winfo rooty .dialog.f1] >= [winfo rooty .dialog.l1] + [winfo reqheight .dialog.l1] - 1}]]
      puts "note: B1 the box is [winfo width .dialog]x[winfo height .dialog] on a screen of ${sw}x$sh"
      .dialog.f1.b2 invoke
      return
    }
    if {[clock milliseconds] - $t0 < 15000} { after 80 [list t_real_poll $t0] }
  }
  after 80 [list t_real_poll [clock milliseconds]]
  with_real_ask_save { set r [press {} {quit_xschem}] }
  check "B1 the real box for the first tab inside its block: `Ask Save`, its second line is the line of the tab, the text is not wider than the box and is whole above the buttons, the three buttons Yes, Cancel and No are whole on the screen; Cancel leaves the tab in its block and the edits" \
    [list $::t_box [at] [lindex $r 1]] \
    [list [list {Ask Save} [line_blk $n1 blk.sch] 1 Yes Cancel No 1 1] {1 blk.sch} 0]
  clean_all
}

if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
