# test_no_save_over_an_unread_change_2453.tcl -- issue 2453 (doc/claude/issues/2453-*.md): no save
# writes over a change on the disk that the tab has not read, without asking; a tab with no
# unsaved edit reads what another tab saved by itself.
#
#   NS2453-T*  the tab with no unsaved edit (sheet_take_saved(), src/save.c)
#   NS2453-U*  `u` back past that read, on both undo engines
#   NS2453-Q*  the question and its three answers
#   NS2453-P*  another program: within the second of the read; a new time on the same bytes
#   NS2453-E*  the everyday case asks nothing
#   NS2453-S*  a script: no box, one line, nothing written
#   NS2453-L*  the session log (needs --logdir)
#
# "As a hand": see test_save_asks_after_another_tabs_save_2096.tcl; an event a hand brings is
# `xschem callback` inside `hand`. The bench tb.sch holds R1, RD, V1 and x1 (blk).
source [file join [file dirname [info script]] scratch.tcl]
set suite_name unread2453
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }
set BLK [file join $scratch blk.sch] ; set BLK0 [rbin $BLK]
wfile [file join $scratch blk2.sch] [string trimright $BLK0 \n]

proc upd {} { if {$::GUI} { update } }
proc cur {} { xschem get current_win_path }
proc to {w} { xschem new_schematic switch $w ; upd }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc disk {nm {f {}}} { return [regexp "name=$nm\\M" [rbin [expr {$f eq {} ? $::TB : $f}]]] }
set ::asked {} ; set ::answers {}
rename ::ask_save ::ask_save_2453
proc ::ask_save {{ask {save file?}} {cancel 1}} {
  lappend ::asked [expr {[string match {*Has been changed since opening*} $ask] ? {old} : [string match {Another tab or window*} $ask] ? {new} : {unsaved}}]
  set a [lindex $::answers 0] ; set ::answers [lrange $::answers 1 end]
  return $a
}
# (`Already open` at the second tab)
foreach b {alert_ tk_messageBox} { if {[info commands $b] ne {}} { rename $b ${b}_2453 ; proc $b {args} { return ok } } }
set ::ciw {}
if {[info commands ciw_echo] ne {}} { rename ciw_echo ciw_echo_2453 }
proc ciw_echo {args} { lappend ::ciw [lindex $args 0] ; return }
set ::BG {}
proc ::bgerror {msg} { lappend ::BG $msg }
proc hand {body} {
  set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
  set ::cli_opt_pipe 0
  set m [typed_mark_on]
  set c [catch {uplevel #0 $body} r]
  typed_mark_off $m
  if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
  if {$c} { return "RAISED: [string range $r 0 200]" }
  return $r
}
proc press {answers body} { set ::asked {} ; set ::answers $answers ; set ::ciw {} ; set r [hand $body] ; upd ; return $::asked }
# the pointer moves over the sheet in front; Ctrl-s
proc move {} { return [press {} {xschem callback [xschem get current_win_path] 6 200 200 0 0 0 0}] }
proc ctrls {answers} { return [press $answers {xschem callback [xschem get current_win_path] 2 200 200 115 0 0 4}] }
proc told {} { return [llength [lsearch -all -glob $::ciw {*was saved in another tab or window: this one shows it*}]] }
proc sheet {} { return [list [at] R1=[has R1] RD=[has RD] mark=[xschem get modified]] }
proc view {} { return [list [xschem get xorigin] [xschem get yorigin] [xschem get zoom]] }
proc reset {} {
  foreach {w name} [xschem tab_list] {
    if {$w eq {.drw}} continue
    if {[catch {xschem new_schematic switch $w}] || [cur] ne $w} continue
    while {[xschem get currsch] > 0} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0 ; catch {xschem new_schematic destroy $w {}} ; upd
  }
  catch {xschem new_schematic switch .drw} ; upd
  while {[xschem get currsch] > 0} { xschem set_modify 0 ; xschem go_back 0 }
  xschem set_modify 0 ; xschem clear force
  wfile $::TB [string trimright $::TB0 \n] ; wfile $::BLK [string trimright $::BLK0 \n]
  foreach f [list $::TB $::BLK] { file mtime $f [expr {[clock seconds] - 100}] }
  fresh ; set ::T0 [file mtime $::TB]
}
# the bench in two tabs; the second one, w1, in front
proc two {} { reset ; xschem new_schematic create {} $::TB ; upd ; set ::w1 [cur] }
# tab 1 deletes RD and saves; back in tab 2 (no event yet)
proc other_saves {} { to .drw ; del RD ; xschem save ; to $::w1 }
# another program takes RD out of the file, which gets the time `t`
proc program {t} {
  regsub {C \{devices/res\} 350[^\n]*\n} [rbin $::TB] {} b
  wfile $::TB [string trimright $b \n] ; file mtime $::TB $t
}
proc walk {w} { set r $w ; foreach k [winfo children $w] { set r [concat $r [walk $k]] } ; return $r }
# the Hierarchy window of the sheet in front: `v` typed in the row of x1, `Upd`
proc press_upd {v} {
  catch {destroy .trav} ; uplevel #0 {traversal} ; update
  foreach f [walk .trav] {
    if {![winfo exists $f] || [winfo class $f] ne {Frame}} continue
    set e {} ; set b {} ; set hit 0
    foreach k [winfo children $f] {
      switch -- [winfo class $k] {
        Label { if {[string match {*x1*} [$k cget -text]]} { set hit 1 } }
        Entry { set e $k }
        Button { if {[$k cget -text] eq {Upd}} { set b $k } }
      }
    }
    if {$hit && $e ne {} && $b ne {}} { $e delete 0 end ; $e insert 0 $v ; $b invoke ; update ; break }
  }
  catch {destroy .trav} ; update
}

if {!$GUI} {
  puts "skip: NS2453-T NS2453-U NS2453-Q NS2453-P NS2453-E NS2453-L a tab is asked, and reads its file again by itself, only with a display (the display arm runs them)"
} else {

group T {
  two ; xschem zoom_box -300 -300 700 300 ; set v0 [view] ; other_saves
  set s0 [sheet] ; set a [move]
  check "NS2453-T1 A TAB WITH NO UNSAVED EDIT, THE OTHER TAB SAVED THE BENCH WITHOUT RD: at the pointer's first move over it the sheet has no RD, no `*`, nothing asked, one line said, the view as it was" \
    [list $s0 $a [sheet] [told] [expr {[view] eq $v0}]] [list {{0 tb.sch} R1=1 RD=1 mark=0} {} {{0 tb.sch} R1=1 RD=0 mark=0} 1 1]
  set a [move] ; del R1 ; set b [ctrls {}]
  check "NS2453-T2 ...said once; an edit made there and Ctrl-s: nothing asked, the file holds both changes" \
    [list $a [told] $b [disk R1] [disk RD]] {{} 0 {} 0 0}

  two ; to .drw ; press_upd colib/blk2.sch ; set up [regexp {schematic=} [rbin $TB]] ; to $w1 ; move ; del R1 ; set b [ctrls {}]
  check "NS2453-T3 `Upd` OF THE HIERARCHY WINDOW IN ONE TAB, then an edit and Ctrl-s in the other: the line `Upd` wrote is still in the file, with the edit, and nothing was asked" \
    [list $up $b [regexp {schematic=} [rbin $TB]] [disk R1]] {1 {} 1 0}

  # one level down in tab 2; the block saved in a tab of its own
  two ; down x1 ; set s0 [sheet] ; to .drw ; xschem load $BLK ; del R1 ; xschem save ; to $w1 ; move ; set s1 [sheet]
  xschem go_back 0 ; upd
  check "NS2453-T4 ONE LEVEL DOWN: the block is read again in its place, and the way up leads to the bench" \
    [list $s0 $s1 [sheet]] {{{1 blk.sch} R1=1 RD=0 mark=0} {{1 blk.sch} R1=0 RD=0 mark=0} {{0 tb.sch} R1=1 RD=1 mark=0}}

  two ; to .drw ; del RD ; xschem save ; set ::ciw {}
  hand {xschem new_schematic switch $::w1 ; update}
  check "NS2453-T5 A CLICK ON THE TAB alone (no pointer over the sheet): the sheet is read again" [list [sheet] [told]] {{{0 tb.sch} R1=1 RD=0 mark=0} 1}

  two ; xschem unselect_all ; xschem select instance [idx R1] ; other_saves ; move ; set s1 [list [sheet] [xschem get lastsel]]
  xschem unselect_all ; move
  check "NS2453-T6 WITH A DEVICE SELECTED the sheet waits, with no `*`; read again once nothing is selected" \
    [list $s1 [sheet]] {{{{0 tb.sch} R1=1 RD=1 mark=0} 1} {{0 tb.sch} R1=1 RD=0 mark=0}}

  two ; to .drw ; del RD ; xschem save ; file mtime $TB [expr {[file mtime $TB] + 5}] ; hand {xschem new_schematic switch $::w1}
  # (event 12: a part of the window is uncovered; 5: a button comes up)
  press {} {xschem callback $::w1 12 0 0 0 50 50 0} ; press {} {xschem callback $::w1 5 200 200 0 1 0 0} ; set m [xschem get modified] ; move
  check "NS2453-T6b an uncovered window or a button coming up puts no `*` on such a sheet; the next move reads it" [list $m [sheet]] {0 {{0 tb.sch} R1=1 RD=0 mark=0}}

  two ; xschem set readonly 1 ; other_saves ; move
  check "NS2453-T7 a read-only sheet is read again too, and stays read-only" [list [sheet] [xschem get readonly]] {{{0 tb.sch} R1=1 RD=0 mark=0} 1}

  two ; xschem unselect_all ; xschem hilight_netname IN ; set h0 [lsort [xschem list_hilights { } all]]
  other_saves ; move
  check "NS2453-T8 the highlights stay" [list [expr {[llength $h0] > 0}] [expr {[lsort [xschem list_hilights { } all]] eq $h0}] [has RD]] {1 1 0}

  two ; to .drw ; xschem set_modify 1 ; xschem save ; to $w1 ; set u0 [xschem get modified] ; move
  check "NS2453-T9 the other tab saved the very same sheet: nothing said, no `*`" [list [told] [xschem get modified]] {0 0}

  # after the other tab's save the file gets the marks of a merge; then the first half of a file
  set got {}
  foreach what {merge half} {
    two ; other_saves ; set b [string trimright [rbin $TB] \n]
    if {$what eq {merge}} { append b "\n<<<<<<< HEAD\nC {devices/res} 900 0 0 0 {name=R8 value=8}\n=======\n>>>>>>> other" } else { set b [string range $b 0 [expr {[string first "name=V1" $b] - 20}]] }
    wfile $TB $b ; move ; set s1 [sheet] ; set t1 [told] ; set b1 [rbin $TB] ; del R1 ; set a [ctrls no]
    lappend got $s1 $t1 [has V1] $a [expr {[rbin $TB] eq $b1}]
  }
  check "NS2453-T10 ANOTHER PROGRAM WROTE THE FILE AFTER THE OTHER TAB'S SAVE (the marks of a merge; a file written half): the tab does not take it, it gets its `*` as at any program's change, and its save asks" \
    $got {{{0 tb.sch} R1=1 RD=1 mark=1} 0 1 new 1 {{0 tb.sch} R1=1 RD=1 mark=1} 0 1 new 1}

  # three graphs; the properties form of the second is open while the other tab deletes the first
  reset ; set b [string trimright [rbin $TB] \n]
  foreach {nm y} {aa -400 bb -250 cc -100} { append b "\nB 2 600 $y 800 [expr {$y+100}] {flags=graph\ny1=0\ny2=1\nx1=0\nx2=1\ndivx=5\ndivy=5\nsubdivx=1\nsubdivy=1\nnode=\"$nm\"\ncolor=\"4\"\ndataset=-1}" }
  wfile $TB $b ; file mtime $TB [expr {[clock seconds] - 50}] ; xschem load $TB ; xschem new_schematic create {} $TB ; upd ; set w1 [cur]
  hand {graph_edit_properties 1} ; upd ; to .drw ; xschem unselect_all ; xschem select rect 2 0 ; xschem delete ; xschem save ; to $w1 ; move
  .graphdialog.center.right.rawentry insert 0 FOR_BB ; hand {graph_set_raw_props} ; upd
  set o {} ; for {set i 0} {$i < [xschem get rects 2]} {incr i} { lappend o [xschem getprop rect 2 $i node]=[xschem getprop rect 2 $i rawfile] }
  destroy .graphdialog
  check "NS2453-T11 THE PROPERTIES FORM OF A GRAPH IS OPEN: the sheet is not read again under it, and what it sets goes to its own graph" $o {aa= bb=FOR_BB cc=}

  two ; set fs [list [dict create sev error text {one} inst {1 2}]] ; chksave::report $fs one ; upd ; other_saves ; move ; set s1 [sheet]
  chksave::report [list [dict create sev error text {two} net IN]] two ; upd ; move ; set s2 [sheet] ; destroy .chksave ; upd
  check "NS2453-T12 THE REPORT OF CHECK AND SAVE that names devices by their number holds the read back; one that names a net does not" \
    [list $s1 $s2] {{{0 tb.sch} R1=1 RD=1 mark=0} {{0 tb.sch} R1=1 RD=0 mark=0}}
}

group U {
  foreach eng {disk memory} {
    two ; xschem undo_type $eng ; to .drw ; xschem undo_type $eng ; other_saves ; move
    xschem undo ; set s1 [sheet] ; set a [ctrls no] ; set d1 [disk RD]
    xschem redo ; set s2 [sheet] ; set b [ctrls {}] ; set d2 [disk RD]
    check "NS2453-U1 $eng: `u` AFTER THE READ brings the sheet as it was, with its `*`, and its save ASKS (Cancel: the file is as the other tab saved it); redone, the save asks nothing" \
      [list $s1 $a $d1 $s2 $b $d2] {{{0 tb.sch} R1=1 RD=1 mark=1} new 0 {{0 tb.sch} R1=1 RD=0 mark=1} {} 0}
    two ; xschem undo_type $eng ; other_saves ; move ; xschem undo ; del V1 ; del R1 ; set a [ctrls no]
    check "NS2453-U2 $eng: edits made on the sheet `u` brought back: the save still asks" [list $a [disk RD]] {new 0}
    two ; xschem undo_type $eng ; other_saves ; move ; down x1 ; xschem go_back 0 ; upd ; xschem undo ; set s1 [sheet] ; set a [ctrls no]
    check "NS2453-U3 $eng: the same after a way down and up between" [list $s1 $a [disk RD]] {{{0 tb.sch} R1=1 RD=1 mark=1} new 0}
    two ; xschem undo_type $eng ; other_saves ; move ; del V1 ; set b [ctrls {}] ; xschem undo ; set c [ctrls {}] ; set v [disk V1] ; xschem undo ; set s1 [sheet] ; set a [ctrls no]
    check "NS2453-U4 $eng: read again, an edit, Ctrl-s, then `u` TWICE: the first step back saves unasked, the second is older than the other tab's save and its save asks" \
      [list $b $c $v $s1 $a [disk RD]] {{} {} 1 {{0 tb.sch} R1=1 RD=1 mark=1} new 0}
    two ; xschem undo_type $eng ; del R1 ; other_saves ; ctrls reload ; set n [llength [lsearch -all -glob $::ciw {*was read again from disk: the unsaved edits here are dropped, u brings them back.}]] ; set s1 [sheet]
    xschem undo ; set s2 [sheet] ; set a [ctrls no] ; set d [list [disk R1] [disk RD]] ; xschem redo ; set b [ctrls {}]
    check "NS2453-U5 $eng: `u` AFTER `Reload from disk` brings the dropped edit back, as the line said, and its save asks; redone, the save asks nothing" \
      [list $n $s1 $s2 $a $d [sheet] $b] {1 {{0 tb.sch} R1=1 RD=0 mark=0} {{0 tb.sch} R1=0 RD=1 mark=1} new {1 0} {{0 tb.sch} R1=1 RD=0 mark=0} {}}
    reset ; xschem undo_type $eng ; del R1 ; program [expr {$T0 + 40}] ; ctrls reload ; xschem undo ; set a [ctrls no]
    check "NS2453-U6 $eng: the same where another program wrote the file: the older question comes" [list [sheet] $a [disk RD]] {{{0 tb.sch} R1=0 RD=1 mark=1} old 0}
    # three reads: RD, V1 and R1 deleted and saved one after another in the other tab
    two ; xschem undo_type $eng ; foreach nm {RD V1 R1} { to .drw ; del $nm ; xschem save ; to $w1 ; move }
    set got {} ; foreach ans {yes yes no} { xschem undo ; lappend got [ctrls $ans] [disk RD][disk V1][disk R1] }
    check "NS2453-U7 $eng: THREE READS ON THE LIST; `u` past the newest and `Save anyway`, `u` past the next and `Save anyway`, `u` past the oldest: every one of the three saves asks" \
      $got {new 001 new 011 new 011}
    two ; xschem undo_type $eng ; other_saves ; move ; xschem undo ; xschem wire 0 900 100 900 ; xschem undo ; set a [ctrls no]
    check "NS2453-U8 $eng: `u` past a read, an edit there, and that edit undone: the save asks" [list [sheet] $a] {{{0 tb.sch} R1=1 RD=1 mark=1} new}
    # a tab that waits to be read (a device is selected) is read by the walk of the Hierarchy window
    two ; xschem undo_type $eng ; xschem wire 0 900 100 900 ; ctrls {} ; to .drw ; xschem reload ; xschem setprop instance RD value 77k ; xschem save
    to $w1 ; xschem select instance [idx V1] ; move ; set v0 [xschem getprop instance RD value]
    catch {destroy .trav} ; uplevel #0 {traversal} ; update ; catch {destroy .trav} ; update ; set v1 [xschem getprop instance RD value]
    xschem unselect_all ; move ; xschem undo ; set v2 [xschem getprop instance RD value] ; set a [ctrls no]
    check "NS2453-U9 $eng: THE HIERARCHY WINDOW OPENED OVER A TAB THAT WAITS TO BE READ reads its file; `u` then brings a sheet without the other tab's change, and its save asks" \
      [list $v0 $v1 $v2 $a [regexp 77k [rbin $TB]]] {9k 77k 9k new 1}
    # everyday: nobody else saved, or what was saved is read
    set got {}
    foreach other {0 1} {
      two ; xschem undo_type $eng ; if {$other} { other_saves ; move }
      xschem wire 0 900 100 900 ; lappend got {*}[ctrls {}] ; xschem wire 0 920 100 920 ; lappend got {*}[ctrls {}]
      foreach look {{down x1 ; xschem go_back 0 ; upd} {catch {xschem netlist -noalert}} {uplevel #0 {traversal} ; update ; destroy .trav ; update}} {
        eval $look ; lappend got {*}[move] ; xschem undo ; lappend got {*}[ctrls {}] ; xschem redo ; lappend got {*}[ctrls {}]
      }
    }
    check "NS2453-U10 $eng: a way down and up, a netlist and the Hierarchy window between saves, `u` and redo after each: nothing is asked" [list $got [xschem get modified]] {{} 0}
    reset ; xschem undo_type disk
  }
}

group Q {
  two ; del R1 ; other_saves ; set m [move] ; set s1 [sheet] ; set a [ctrls no]
  check "NS2453-Q1 A TAB WITH AN UNSAVED EDIT is left as it is; Ctrl-s asks once; Cancel: the file is as the other tab saved it, the edit and its `*` stay" \
    [list $m $s1 $a [sheet] [disk R1] [disk RD]] {{} {{0 tb.sch} R1=0 RD=1 mark=1} new {{0 tb.sch} R1=0 RD=1 mark=1} 1 0}
  set a [ctrls reload]
  check "NS2453-Q2 `Reload from disk`: nothing written, the sheet is the file's, no `*`, the autosave file is gone" \
    [list $a [sheet] [disk R1] [disk RD] [file exists $TBB]] {new {{0 tb.sch} R1=1 RD=0 mark=0} 1 0 0}
  two ; del R1 ; other_saves ; set a [ctrls yes] ; del V1 ; set b [ctrls {}]
  check "NS2453-Q3 `Save anyway`: this tab's sheet is written; its next save asks nothing" [list $a $b [disk R1] [disk RD] [disk V1]] {new {} 0 1 0}
  two ; del R1 ; other_saves ; set n [llength [xschem tab_list]] ; set a [press {yes reload} {close_schematic_window}]
  check "NS2453-Q4 Ctrl-w, Yes, `Reload from disk`: the tab stays, with the file's sheet" [list $a [expr {[llength [xschem tab_list]] == $n}] [sheet]] {{unsaved new} 1 {{0 tb.sch} R1=1 RD=0 mark=0}}
  two ; del R1 ; other_saves ; set a [press reload {check_and_save}] ; set m [xschem get statusmsg] ; catch {destroy .chksave}
  check "NS2453-Q5 CHECK AND SAVE, `Reload from disk`: the status line says NOT saved and that the file was read again" [list $a [sheet] $m] \
    {new {{0 tb.sch} R1=1 RD=0 mark=0} {Check and Save: NOT saved: read again from disk}}
  reset ; set tabbed_interface 0 ; hand {xschem new_schematic create_window {} $::TB} ; upd ; set w [cur]
  check "NS2453-Q6 in a window of its own both questions say `this window's sheet`" \
    [list [expr {$w ne {.drw}}] [regexp -all {this window's sheet} [save_file_changed_words $TB]] [regexp {this tab's} [save_file_changed_words $TB]] [regexp -all {this window's sheet} [save_saved_elsewhere_words $TB]]] {1 2 0 2}
  set tabbed_interface 1
  # the box itself: which button looks chosen, and the key r
  proc boxed {key} {
    set ::seen {} ; set ::left 200
    proc ::poll {key} {
      if {[incr ::left -1] < 0} { catch {destroy .dialog} ; return }
      if {![winfo exists .dialog.f1.b4] || ![winfo viewable .dialog]} { after 50 [list ::poll $key] ; return }
      foreach c {b1 b4 b3} { lappend ::seen [.dialog.f1.$c cget -default] }
      event generate .dialog <$key> ; if {[winfo exists .dialog]} { after 300 {catch {destroy .dialog}} }
    }
    after 50 [list ::poll $key] ; rename ::ask_save ::ask_save_standin ; rename ::ask_save_2453 ::ask_save
    set r [hand {set ::ask_save_changed_file 1 ; set ::ask_save_return_is_no 1 ; set ::ask_save_escape_is_no 1 ; set r [ask_save words 0] ; set ::ask_save_changed_file 0 ; set ::ask_save_return_is_no 0 ; set ::ask_save_escape_is_no 0 ; set r}]
    rename ::ask_save ::ask_save_2453 ; rename ::ask_save_standin ::ask_save ; after cancel [list ::poll $key]
    return [list $r $::seen]
  }
  reset
  check "NS2453-Q7 THE BOX: Cancel alone has the ring, and no other button a frame that is wider; Return answers no, the key r is Reload from disk, y is Save anyway" \
    [list [boxed Return] [lindex [boxed r] 0] [lindex [boxed y] 0]] {{no {disabled disabled active}} reload yes}
}

group P {
  reset ; del R1 ; program $T0 ; set a [ctrls no]
  check "NS2453-P1 ANOTHER PROGRAM WROTE THE FILE WITHIN THE SECOND IN WHICH IT WAS READ (the same time in whole seconds): Ctrl-s asks, and Cancel leaves the other program's file" \
    [list $a [disk R1] [disk RD]] {old 1 0}
  set a [ctrls reload]
  check "NS2453-P2 ...`Reload from disk` there" [list $a [sheet]] {old {{0 tb.sch} R1=1 RD=0 mark=0}}
  reset ; file mtime $TB [expr {$T0 + 40}] ; move ; set m [xschem get modified] ; del R1 ; set a [ctrls {}]
  check "NS2453-P3 A NEW TIME ON THE SAME BYTES (touched, copied back, a server's clock) is no change: no `*`, nothing asked, the edit is saved" [list $m $a [disk R1]] {0 {} 0}
}

group E {
  reset ; set asked {} ; set n 0
  for {set i 0} {$i < 20} {incr i} {
    xschem wire 0 [expr {900 + 20 * $i}] 100 [expr {900 + 20 * $i}] ; set a [move]
    if {$i % 5 == 1} { catch {xschem netlist -noalert} }
    if {$i % 5 == 2} { down x1 ; xschem go_back 0 ; upd }
    if {$i % 5 == 3} { file mtime $TB [file mtime $TB] } ;# a disk that keeps whole seconds only
    set asked [concat $asked $a [ctrls {}]] ; incr n [expr {[xschem get modified] eq {0}}]
  }
  check "NS2453-E1 THE EVERYDAY CASE: one tab, 20 edits with the autosave on, a netlist, a way down and up and a file time cut to whole seconds between them: 20 saves, no question, every wire in the file" \
    [list $n $asked [regexp -all -line {^N 0 [0-9]+ 100 } [rbin $TB]]] {20 {} 20}
}
}

group S {
  reset ; del R1 ; program [expr {$T0 + 40}] ; set ::asked {} ; set ::save_file_changed_said {}
  set r [xschem save]
  check "NS2453-S1 A SCRIPT'S SAVE OVER A FILE THAT CHANGED: no box, nothing written, one line, the answer 0; the edit and its `*` stay" \
    [list $r $::asked [disk R1] [disk RD] [has R1] [xschem get modified] [string match {xschem save: NOT saved: 'tb.sch' has changed on the disk*} $::save_file_changed_said]] {0 {} 1 0 0 1 1}
  set r [xschem save anyway]
  check "NS2453-S1b ...`xschem save anyway` writes it, and answers 1" [list $r [disk R1] [disk RD] [xschem get modified]] {1 0 1 0}
  reset ; del R1 ; file mtime $TB [expr {$T0 + 40}]
  check "NS2453-S5 a file that was touched or copied back with the bytes the tab had read is no change: a script's save writes" [list [xschem save] [disk R1]] {1 0}
  if {$GUI} {
    reset ; del R1 ; program [expr {$T0 + 40}] ; ctrls reload ; xschem undo ; set r [xschem save]
    check "NS2453-S6 after `Reload from disk` over ANOTHER PROGRAM's change and `u`: the line of the refused save says the disk, not another tab" \
      [list $r [string match {xschem save: NOT saved: 'tb.sch' has changed on the disk*} $::save_file_changed_said]] {0 1}
  }
  if {!$GUI} { puts "skip: NS2453-S6 NS2453-S2 NS2453-S3 NS2453-S4 two tabs need a display (the display arm runs them)" } else {
  two ; del R1 ; other_saves ; file mtime $TB $T0 ; set ::asked {} ; set ::save_file_changed_said {} ; set r [xschem save]
  check "NS2453-S2 A SCRIPT'S SAVE OVER ANOTHER TAB'S SAVE OF THE SAME SECOND is refused as at any pace: nothing written, one line that names the other tab, the answer 0; `xschem save anyway` writes" \
    [list $r $::asked [disk R1] [disk RD] [string match {xschem save: NOT saved: 'tb.sch' was saved in another tab*} $::save_file_changed_said] [xschem save anyway] [disk R1] [disk RD]] {0 {} 1 0 1 1 0 1}
  two ; to .drw ; xschem set_modify 1 ; xschem save ; to $w1 ; del R1
  check "NS2453-S2b the other tab saved the very sheet this one had read: a script's save writes" [list [xschem save] [disk R1]] {1 0}
  foreach eng {disk memory} {
    two ; xschem undo_type $eng ; other_saves ; move ; xschem undo ; set ::save_file_changed_said {} ; set r [xschem save]
    check "NS2453-S4 $eng: A SCRIPT'S SAVE AFTER `u` BACK PAST THE READ is refused with one line" \
      [list $r [disk RD] [string match {xschem save: NOT saved:*} $::save_file_changed_said] [has RD]] {0 0 1 1}
    reset ; xschem undo_type disk
  }
  two ; other_saves ; catch {xschem callback [cur] 6 200 200 0 0 0 0}
  check "NS2453-S3 in a session driven by a script a sheet is not read again under it" [has RD] 1
  }
}

if {$GUI} {
  group L {
    set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
    if {$LOG eq {}} {
      puts "skip: NS2453-L1 NS2453-L2 the session log is not open on this run (they run with --logdir)"
    } else {
      proc lines {} { set f [open $::LOG] ; set d [read $f] ; close $f ; set o {} ; foreach l [split [string trimright $d \n] \n] { if {![string match {#=*} $l]} { lappend o $l } } ; return $o }
      two ; del R1 ; other_saves ; set n [llength [lines]] ; ctrls reload ; set new [lrange [lines] $n end] ; set s [sheet]
      two ; del R1 ; other_saves ; set rec [file join $scratch rec.log] ; wfile $rec [join $new \n]
      set rc [catch {replay_action_log $rec} e] ; upd
      check "NS2453-L1 `Reload from disk` at Ctrl-s is the line `xschem reload keep_undo` in the session log, and no save; given again it ends on the same sheet" \
        [list [lsearch -exact $new {xschem reload keep_undo}] [lsearch -glob $new {*xschem save*}] $rc [expr {[sheet] eq $s}]] {0 -1 0 1}
      two ; other_saves ; set n [llength [lines]] ; move ; set new [lrange [lines] $n end] ; set s [sheet]
      two ; other_saves ; set s0 [sheet] ; wfile $rec [join $new \n] ; set rc [catch {replay_action_log $rec} e] ; upd
      check "NS2453-L2 a sheet read again by itself is one line of the log, and the log given again reads it again (a script does not by itself)" \
        [list $new $s0 $rc [expr {[sheet] eq $s}]] {{{xschem backup take_saved now}} {{0 tb.sch} R1=1 RD=1 mark=0} 0 1}
      two ; del R1 ; other_saves ; set n [llength [lines]] ; ctrls yes ; set new [lrange [lines] $n end] ; set b [rbin $TB]
      two ; del R1 ; other_saves ; file mtime $TB [expr {[file mtime $TB] + 9}] ; wfile $rec [join $new \n] ; set rc [catch {replay_action_log $rec} e] ; upd
      check "NS2453-L3 `Save anyway` is the line `xschem save anyway`, and the log given again writes the same file, at any pace" \
        [list [llength [lsearch -all -exact $new {xschem save anyway}]] [lsearch -exact $new {xschem save}] $rc [expr {[rbin $TB] eq $b}]] {1 -1 0 1}
    }
  }
  check "NS2453-Z no background error" $::BG {}
}
reset
finish
