## test_no_reload_over_unsaved_edits_2398.tcl -- issue 2398: no road of the Cellview window or
## of the Hierarchy window reads a sheet again from its file over its unsaved edits.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_no_reload_over_unsaved_edits_2398
##
## WHAT A DESIGNER MET. Three roads of these two windows change a file by loading it into the
## window, saving it and loading the sheet again from its file: the Cellview window's `Sch`
## of a block that carries its own subcircuit text, with an edit confirmed by OK; its
## `Update` with a block's schematic line changed; the Hierarchy window's `Upd` with a
## schematic's line changed. A wire drawn on the sheet and not saved was gone after each,
## with no word; the unsaved mark read 0, and `u` did not bring the wire back.
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display,
## started under `timeout`, with a copy of the fixture of its own. The buttons are pressed by
## real clicks and the letters typed by real keys where the display takes them
## (tests/headless/real_keys.py), else by Tk's own events, and each row names what was not.
##
## E  the Cellview window's `Sch` on a sheet with an unsaved wire: the editor for reading and
##    its sentence; with the autosave on; the wire drawn while the editor stands; one level down
## L  the Cellview window's `Update` with a block's line changed, on such a sheet; with the
##    lines of two blocks changed (one box, both lines as typed)
## U  the Hierarchy window's `Upd` with a block's line changed, on such a sheet; in the row
##    of a device that is no block, its line empty (the sentence names no typed line)
## T  `traversal 0` (every device a row): no box and no write for a device that is no
##    block, also for one that carries a schematic of its own
## C  the cure each sentence names, followed by hand: the sheet saved, the button again;
##    the editor's sentence from where it is read (under the standing editor the sheet
##    takes no key: its first step is Close)
## K  (controls) the three roads on a saved sheet change what they changed; `Upd` after a
##    block's line was emptied (nothing where the instance names no schematic of its own;
##    where it names one the name is taken away, as before)
## N  (every arm) where no display is the two windows cannot be made, as before; the question
##    the roads ask answers the engine's own mark
## Z  nothing is left behind; the test home and the X pointer as this suite found them
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set S [test_scratch no_reload_over_unsaved_edits_2398]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2398_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2398_WHY)] || $::env(A2398_WHY) eq {}} { return }
  set f [open $::env(A2398_WHY) a] ; puts $f $s ; close $f
}

## THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM (every second xschem has a home
## of its own and puts the pointer back; two top-level names are a whole regression's own)
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
  if {!$::home_is_test} { return {} }
  set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
      if {[file tail $p] in {. ..} || [string first $::S [file normalize $p]] == 0} continue
      if {$d eq $home && [file tail $p] in {lane.display t1_lane_spawn}} continue
      set n [string range $p [expr {[string length $home] + 1}] end]
      if {[file type $p] eq {directory}} { lappend todo $p ; lappend o [list $n/ - -] ; continue }
      set h - ; catch { set f [open $p r] ; fconfigure $f -translation binary ; set h [format %08x [zlib crc32 [read $f]]] ; close $f }
      set z - ; catch {set z [file size $p]}
      lappend o [list $n $z $h]
    }
  }
  return [lsort $o]
}
proc home_diff {a b} {
  set o {}
  foreach e $a { set was([lindex $e 0]) $e }
  foreach e $b {
    set n [lindex $e 0]
    if {![info exists was($n)]} { lappend o [list + {*}$e] } elseif {$was($n) ne $e} { lappend o [list ~ {*}$e was {*}[lrange $was($n) 1 2]] }
    unset -nocomplain was($n)
  }
  foreach n [lsort [array names was]] { lappend o [list - $n] }
  return $o
}
proc pointer_at {} { set xy {} ; if {$::GUI} { catch {set xy [winfo pointerxy .]} } ; return $xy }
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]
proc ::store_geom {args} {}

# THE FIXTURE: a bench tf.sch with a wire, a block sa whose symbol carries its own subcircuit
# text (the Cellview window's `Sch` opens an editor on it) and a block sd whose schematic is
# a file (sd.sch; sd2.sch is the other one a designer names in the block's line); a bench
# tg.sch whose block tf has the bench tf.sch as its schematic (so that tf.sch is one level
# down); a bench tp.sch with two devices that are no blocks; their library list
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
proc symtext {cell text} {
  set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
  append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"\n"
  if {$text} { append t "spice_sym_def=\".subckt $cell A B\nR$cell A B 1k\n.ends\"" }
  append t "}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
  append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
  append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
  return $t
}
wfile [file join $FX sa.sym] [symtext sa 1]
wfile [file join $FX sd.sym] [symtext sd 0]
wfile [file join $FX tf.sym] [symtext tf 0]
wfile [file join $FX sd.sch] "$head\nN 0 0 100 0 {lab=A}"
wfile [file join $FX sd2.sch] "$head\nN 0 0 100 0 {lab=A}\nN 0 40 100 40 {lab=B}"
wfile [file join $FX tf.sch] "$head\nN 0 50 100 50 {lab=w}\nC {colib/sa.sym} 300 0 0 0 {name=x1}\nC {colib/sd.sym} 300 200 0 0 {name=x4}"
wfile [file join $FX tg.sch] "$head\nN 0 50 100 50 {lab=v}\nC {colib/tf.sym} 300 0 0 0 {name=x8}"
# (a device that is no block, and a bench tp.sch that holds two of them beside the block sd)
wfile [file join $FX rp.sym] [string map [list type=subcircuit type=resistor] [symtext rp 0]]
wfile [file join $FX tp.sch] "$head\nN 0 50 100 50 {lab=w}\nC {colib/sd.sym} 300 200 0 0 {name=x4}\nC {colib/rp.sym} 300 0 0 0 {name=R1}\nC {colib/rp.sym} 500 0 0 0 {name=R2}"
# (a second block with a schematic file, and a bench tu.sch that holds both)
wfile [file join $FX sh.sym] [symtext sh 0]
wfile [file join $FX sh.sch] "$head\nN 0 0 100 0 {lab=A}"
wfile [file join $FX sh2.sch] "$head\nN 0 0 100 0 {lab=A}\nN 0 40 100 40 {lab=B}"
wfile [file join $FX tq.sch] "$head\nN 0 50 100 50 {lab=w}\nC {colib/sd.sym} 300 200 0 0 {name=x4}\nC {colib/rp.sym} 300 0 0 0 {name=R1 schematic=sd2.sch}"
wfile [file join $FX tu.sch] "$head\nN 0 50 100 50 {lab=w}\nC {colib/sd.sym} 300 200 0 0 {name=x4}\nC {colib/sh.sym} 300 0 0 0 {name=x5}"
set FXFILES {sa.sym sd.sym tf.sym sd.sch sd2.sch tf.sch tg.sch rp.sym tp.sch tq.sch sh.sym sh.sch sh2.sch tu.sch}
set RC [file join $S rc] ; wfile $RC "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0"

# A SECOND XSCHEM: `mode` gui (on this suite's display) or nogui (no display at all), with a
# session log of its own in <folder>/logdir and a copy of the fixture of its own in
# <folder>/fx. Answers {status, report lines}.
set ::children {}
proc child {tag mode body} {
  set dir [file join $::S $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already" }
  file mkdir $dir ; file mkdir [file join $dir home]
  lappend ::children $tag
  set fx [file join $dir fx] ; file mkdir $fx
  foreach f $::FXFILES { file copy [file join $::FX $f] [file join $fx $f] }
  wfile [file join $fx library.defs] "DEFINE colib $fx"
  set pre [string map [list @DIR@ $dir @FX@ $fx @RK@ [file join $::here real_keys.py] @S@ $::S] {
set d {@DIR@} ; set fx {@FX@} ; set RK {@RK@} ; set S {@S@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
cd $d
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc ::store_geom {args} {}
proc cut {s} { return [string map [list $::fx/ {<fx>/} $::d/ {<d>/} $::S/ {<s>/}] $s] }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc one {s} { return [string map [list \n |] $s] }
proc leave {} {
  catch { foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } } }
  catch { xschem set_modify 0 }
  exit 0
}
# what the window holds: {the symbol sa's own text; the schematic the symbol sd names; the
# schematic the instance x4 names; the unsaved mark; the wires; the sheet's name; the window's
# title shows the unsaved mark; the level}
proc mem {} {
  set a ? ; catch {set a [one [xschem getprop symbol colib/sa.sym spice_sym_def 2]]}
  set s ? ; catch {set s [cut [xschem getprop symbol colib/sd.sym schematic]]}
  set i ? ; catch {set i [cut [xschem getprop instance x4 schematic]]}
  set t {} ; catch {set t [wm title .]}
  return [list $a $s $i [xschem get modified] [xschem get wires] [file tail [xschem get schname]] [string match {*\**} $t] [xschem get currsch]]
}
# the fixture's files as they are on the disk: {the files that differ from the suite's own;
# the autosave files beside them; what the files now hold of the three roads' changes: the
# letters in sa.sym, the other schematic in sd.sym, the other schematic in tf.sch; the wires
# of tf.sch}
foreach f {sa.sym sd.sym tf.sym sd.sch sd2.sch tf.sch tg.sch rp.sym tp.sch tq.sch sh.sym sh.sch sh2.sch tu.sch} { set ::disk0($f) [rbin [file join $::fx $f]] }
proc disk {} {
  set o {}
  foreach f {sa.sym sd.sym tf.sym sd.sch sd2.sch tf.sch tg.sch rp.sym tp.sch tq.sch sh.sym sh.sch sh2.sch tu.sch} { if {[rbin [file join $::fx $f]] ne $::disk0($f)} { lappend o $f } }
  return [list $o [lsort [glob -nocomplain -tails -directory $::fx *~.sch *~.sym]] \
    [list [regexp typedbyhand [rbin [file join $::fx sa.sym]]] [regexp {schematic=[^\n]*sd2\.sch} [rbin [file join $::fx sd.sym]]] [regexp {schematic=[^\n]*sd2\.sch} [rbin [file join $::fx tf.sch]]]] \
    [regexp -all -line {^N } [rbin [file join $::fx tf.sch]]]]
}
if {[info commands winfo] ne {}} {
  proc ::ask_save {args} { return no }
  proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
  proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; return $r }
  # (A2398_NOREAL=1 in the environment: no real click and no real key is tried)
  set ::REAL [expr {[rk_ok] && !([info exists ::env(A2398_NOREAL)] && $::env(A2398_NOREAL) ne {})}] ; set ::ptr_met [winfo pointerxy .]
  rename ::raise ::raise_child ; proc ::raise {args} { ::raise_child {*}$args }
  # the calls of the editor that have not returned yet, how often it was asked for, and how
  # often anything was saved
  set ::n_ed 0 ; set ::ed_open 0 ; set ::n_save 0
  trace add execution editdata enter {::apply {{args} { incr ::ed_open ; incr ::n_ed }}}
  trace add execution editdata leave {::apply {{args} { incr ::ed_open -1 }}}
  trace add execution xschem enter {::apply {{cmd op} { if {[lindex $cmd 1] eq {save}} { incr ::n_save } }}}
  # A PRESS OF THE FIRST MOUSE BUTTON ON A WIDGET, as a hand makes it: the pointer to the
  # widget's middle, the button down and up. A real click that does not reach the widget
  # within its bound is named in ::notes and made by Tk's own press and release.
  set ::notes {} ; set ::g {}
  proc press {w} {
    update
    set x [expr {[winfo rootx $w] + [winfo width $w] / 2}] ; set y [expr {[winfo rooty $w] + [winfo height $w] / 2}]
    for {set i 0} {$i < 20 && [winfo containing $x $y] ne $w} {incr i} { ::raise_child [winfo toplevel $w] ; update ; after 50 }
    if {[winfo containing $x $y] ne $w} { lappend ::g [list not-under-the-pointer $w] }
    set ::landed 0 ; bind $w <ButtonRelease-1> {+set ::landed 1}
    if {$::REAL} {
      rk m:$x,$y w:80 b:1
      for {set i 0} {$i < 30 && !$::landed} {incr i} { update ; after 50 }
      if {$::landed} { return }
      lappend ::notes [list no-real-click-reached $w]
    }
    event generate $w <Enter> ; event generate $w <ButtonPress-1> -x 3 -y 3 ; event generate $w <ButtonRelease-1> -x 3 -y 3
  }
  proc pointer_back {} { if {$::REAL} { rk m:[lindex $::ptr_met 0],[lindex $::ptr_met 1] w:80 ; update } }
  proc closew {w} { set h [wm protocol $w WM_DELETE_WINDOW] ; if {$h ne {}} { catch {uplevel #0 $h} } else { catch {destroy $w} } }
  proc key {spec} { if {$::REAL} { rk k:$spec w:120 } ; update }
  # LETTERS TYPED INTO A TEXT AS A HAND TYPES THEM: a click into it, then the keys. Answers 1
  # when the text then holds them. Where the keys are not real ones the letters are offered
  # to the widget by Tk (`insert`, which a text that takes no typing refuses too), and named.
  proc type_at {w text} {
    press $w
    if {$::REAL} { rk t:$text w:150 } else { lappend ::notes [list no-real-keys $w] ; catch {$w insert end $text} }
    update
    for {set i 0} {$i < 12 && [string first $text [$w get 1.0 end]] < 0} {incr i} { update ; after 50 }
    return [expr {[string first $text [$w get 1.0 end]] >= 0}]
  }
  # A WINDOW LEFT BY THE KEY Escape AND BY THE WINDOW MANAGER'S CLOSE, as a hand does it: a
  # real Escape or Alt+F4 where the keyboard is in the window. Else, or where the window
  # still stands after that: by Tk's own event or the window's own handler, and named.
  proc leave_by {top how} {
    if {$::REAL && [string match $top* [focus]]} {
      key [expr {$how eq {escape} ? {Escape} : {Alt_L+F4}}]
      for {set i 0} {$i < 30 && [winfo exists $top]} {incr i} { update ; after 50 }
    }
    if {![winfo exists $top]} { return }
    lappend ::notes [list no-real-$how $top [focus]]
    if {$how eq {escape}} { event generate $top <Escape> } else { closew $top }
  }
  # what the Command window gained from line `from` on (the lines of a window that became
  # the one in front are the session's own and are left out), and the status line
  proc ciw_mark {} { set n 1 ; catch {set n [lindex [split [.ciw.l.t index {end - 1 chars}] .] 0]} ; return $n }
  proc ciw_since {from} {
    set t {} ; catch {set t [.ciw.l.t get $from.0 end]} ; set o {}
    foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {window * activated*} $l]} { lappend o [cut $l] } }
    return $o
  }
  proc sline {} { set t {} ; catch {set t [[xschem get top_path].statusbar.1 cget -text]} ; return $t }
  # the button `text` of a block's row in the Cellview or the Hierarchy window
  proc row_button {top cell text} {
    set q [list $top]
    while {[llength $q]} {
      set c [lindex $q 0] ; set q [lrange $q 1 end]
      foreach k [winfo children $c] {
        lappend q $k
        if {[winfo class $k] eq {Label} && [string match *$cell.sym [$k cget -text]]} {
          foreach b [winfo children [winfo parent $k]] { if {[winfo class $b] eq {Button} && [$b cget -text] eq $text} { return $b } }
        }
      }
    }
    return {}
  }
  # the line (the entry) of a block's row in the Cellview or the Hierarchy window
  proc row_entry {top cell} {
    set b [row_button $top $cell Sch] ; if {$b eq {}} { return {} }
    foreach k [winfo children [winfo parent $b]] { if {[winfo class $k] eq {Entry}} { return $k } }
    return {}
  }
  # THE OTHER SCHEMATIC TYPED INTO A BLOCK'S LINE AS A HAND TYPES IT: a click into the line,
  # End, four times Left, the figure 2 (sd.sch becomes sd2.sch). Answers the line as it reads.
  proc line_typed {e} {
    press $e
    if {$::REAL} { rk k:End k:Left k:Left k:Left k:Left t:2 w:150 } else { lappend ::notes [list no-real-keys $e] ; $e insert [expr {[$e index end] - 4}] 2 }
    update
    for {set i 0} {$i < 12 && ![string match *2.sch [$e get]]} {incr i} { update ; after 50 }
    return [$e get]
  }
  # A BLOCK'S LINE EMPTIED AS A HAND EMPTIES IT: a click into the line, Ctrl-a, Ctrl-k.
  proc line_emptied {e} {
    press $e
    if {$::REAL} { rk k:Control_L+a k:Control_L+k w:150 } else { lappend ::notes [list no-real-keys $e] ; $e delete 0 end }
    update
    for {set i 0} {$i < 12 && [$e get] ne {}} {incr i} { update ; after 50 }
    if {[$e get] ne {}} { lappend ::notes [list the-keys-did-not-empty $e] ; $e delete 0 end ; update }
    return [$e get]
  }
  # the pointer taken off a line (its balloon covers the line of the row below while the
  # pointer rests there): to the head of the window, and a moment for the balloon to go
  proc pointer_off {top} {
    if {$::REAL} { rk m:[expr {[winfo rootx $top.top.sym] + 20}],[expr {[winfo rooty $top.top.sym] + 8}] w:400 }
    update
  }
  # THE BOX THAT STANDS: {} when none; else {what it is; its sentence}, and its OK is pressed.
  # (A box of tk_messageBox goes when the wait inside it is given the turn again, which is
  # after the step that pressed: the step after it waits for the box to be gone.)
  proc boxw {} {
    foreach w {.bgerrorDialog .cv.__tk__messagebox .trav.__tk__messagebox .editdata.__tk__messagebox .__tk__messagebox} { if {[winfo exists $w] && [winfo ismapped $w]} { return $w } }
    return {}
  }
  proc boxsay {} {
    set w [boxw] ; if {$w eq {}} { return {} }
    set t {} ; catch {set t [$w.msg cget -text]}
    set kind [expr {$w eq {.bgerrorDialog} ? {error-box} : {box}}]
    update
    foreach k [list $w $w.ok] {
      if {[winfo rootx $k] < 0 || [winfo rooty $k] < 0 || [winfo rootx $k] + [winfo width $k] > [winfo screenwidth .] || [winfo rooty $k] + [winfo height $k] > [winfo screenheight .]} { set kind $kind-off-the-screen }
    }
    # (the box over the window whose button was pressed: its middle inside that window)
    set over [winfo parent $w]
    if {$kind eq {box} && $over ne {.}} {
      set cx [expr {[winfo rootx $w] + [winfo width $w] / 2}] ; set cy [expr {[winfo rooty $w] + [winfo height $w] / 2}]
      if {$cx < [winfo rootx $over] || $cx > [winfo rootx $over] + [winfo width $over] || $cy < [winfo rooty $over] || $cy > [winfo rooty $over] + [winfo height $over]} { set kind box-not-over-its-window }
    }
    if {$kind eq {box}} { set kind "box over $over" }
    press $w.ok
    return [list $kind [cut [string trim $t]]]
  }
  # a real click on an empty place of the sheet: fifteen dots inside the corner of the drawing
  # area, which must be the sheet's own on the screen (the main window in front first)
  proc sheet_empty_click {} {
    ::raise_child . ; update
    set X [expr {[winfo rootx .drw] + 15}] ; set Y [expr {[winfo rooty .drw] + 15}]
    for {set i 0} {$i < 20 && [winfo containing $X $Y] ne {.drw}} {incr i} { ::raise_child . ; update ; after 50 }
    if {[winfo containing $X $Y] ne {.drw}} { lappend ::g [list the-sheet-is-not-under-the-pointer $X $Y [winfo containing $X $Y] [wm geometry .]] }
    if {$::REAL} { rk m:$X,$Y w:150 b:1 w:250 } else { lappend ::notes no-real-click-on-the-sheet }
    update
  }
  # a line typed in the Command window, and Return
  proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e ; set ::cli_opt_pipe 0
    catch {::raise_child .ciw} ; focus -force $e ; update
    $e delete 1.0 end ; $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
    if {[llength $::ciw_history] == $n} { ciw_exec }
  }
  # THE EDITOR AS IT STANDS: {its title; it has an OK; the word on the button that leaves
  # it; whether its text takes typing; the sentence in it}
  proc editor_is {} {
    set s {} ; if {[winfo exists .editdata.reads]} { set s [.editdata.reads cget -text] }
    return [list [wm title .editdata] [winfo exists .editdata.buttons.ok] [.editdata.buttons.cancel cget -text] [.editdata.text cget -state] $s]
  }
  # THE SENTENCE AND THE BUTTONS IN VIEW: {the sentence is on the screen; it is whole (as
  # high as its lines ask); it lies inside its window and inside the screen; the button that
  # leaves the editor is on the screen, whole and inside its window}. {} where the editor
  # has no sentence.
  proc inside {w} {
    set t [winfo toplevel $w]
    set x [winfo rootx $w] ; set y [winfo rooty $w] ; set x2 [expr {$x + [winfo width $w]}] ; set y2 [expr {$y + [winfo height $w]}]
    set tx [winfo rootx $t] ; set ty [winfo rooty $t]
    return [expr {$x >= $tx && $y >= $ty && $x2 <= $tx + [winfo width $t] && $y2 <= $ty + [winfo height $t] && $x >= 0 && $y >= 0 && $x2 <= [winfo screenwidth .] && $y2 <= [winfo screenheight .]}]
  }
  proc in_view {} {
    if {![winfo exists .editdata.reads]} { return {} }
    set l .editdata.reads ; set b .editdata.buttons.cancel
    return [list [winfo ismapped $l] [expr {[winfo height $l] >= [winfo reqheight $l] && [winfo width $l] >= [winfo reqwidth $l]}] [inside $l] \
                 [expr {[winfo ismapped $b] && [winfo height $b] >= [winfo reqheight $b] && [winfo width $b] >= [winfo reqwidth $b] && [inside $b]}]]
  }
  # STEPS, EACH TAKEN WHEN ITS CONDITION HOLDS (asked every tenth of a second, with a bound):
  # a press that opens a form waits inside its own handler, so the step after it is started
  # before the step's own body runs. A condition that never holds ends the run at its last
  # step, and is named in ::g.
  proc seq {steps} { set ::steps $steps ; set ::si 0 ; set ::done 0 ; after 50 nextstep ; vwait ::done }
  proc nextstep {} {
    if {$::si >= [llength $::steps]} { set ::done 1 ; return }
    set cond [lindex $::steps $::si] ; set body [lindex $::steps [expr {$::si + 1}]] ; incr ::si 2
    waitfor $cond $body 120
  }
  proc waitfor {cond body tries} {
    if {[catch {uplevel #0 [list expr $cond]} ok]} { set ok 0 }
    set last [expr {$::si >= [llength $::steps]}]
    if {!$ok && $tries <= 0 && $last} { lappend ::g [list never [string range [string trim $cond] 0 70] [standing]] ; set ok 1 }
    if {$ok} {
      after 60 nextstep
      prog "step [expr {$::si / 2}]: [string range [string trim $body] 0 60]"
      if {[catch {uplevel #0 $body} e]} { lappend ::g [list a-step-raised [string range $e 0 100]] }
      return
    }
    if {$tries <= 0} {
      lappend ::g [list never [string range [string trim $cond] 0 70] [standing]] ; set ::si [expr {[llength $::steps] - 2}] ; after 60 nextstep
      return
    }
    after 100 [list waitfor $cond $body [expr {$tries - 1}]]
  }
  proc prog {t} { set f [open [file join $::d progress.txt] a] ; puts $f $t ; close $f }
  proc standing {} { set o [list [list keyboard-in [focus] busy-mark [xschem get semaphore]]] ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && [winfo class $w] ne {Menu} && [winfo ismapped $w]} { lappend o [list $w [string range [wm title $w] 0 40]] } } ; return $o }
  proc asked {name n} { return [expr {[incr ::asked_($name)] > $n}] }
  # whatever of this suite's forms still stands is closed, and named (but the two windows)
  proc sweep {} {
    foreach w [winfo children .] {
      if {![winfo exists $w] || [winfo toplevel $w] ne $w || [winfo class $w] eq {Menu} || $w in $::tops0} continue
      if {$w ni {.cv .trav}} { lappend ::g [list closed-by-the-sweep $w] }
      catch {destroy $w}
    }
  }
  catch {ciw_create} ; update
  set ::tops0 {} ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w} { lappend ::tops0 $w } }
}
xschem load [file join $fx tf.sch]
update
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec env]
  if {$mode eq {nogui}} { lappend cmd -u DISPLAY }
  lappend cmd HOME=[file join $dir home] timeout 150 [info nameofexecutable]
  if {$mode eq {nogui}} { lappend cmd --nogui }
  lappend cmd --pipe -q --norecent --rcfile $::RC
  file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir]
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  why "== $tag ($mode): status $st\n   report: [join $rep "\n           "]\n   output: [string range [string trim [rbin [file join $dir out.txt]]] end-900 end]"
  return [list $st $rep]
}
# the report line of a child that begins with `key`
proc line_of {r key} { foreach l [lindex $r 1] { if {[lindex $l 0] eq $key} { return $l } } ; return {} }

## N (every arm): where no display is the two windows raise at their making, as before; the
## question the three roads ask answers the engine's own mark
set r [child n1 nogui {
set r1 [catch {cellview} e1] ; set r2 [catch {traversal} e2]
set q0 ? ; catch {set q0 [sheet_unsaved_edits]}
xschem wire 0 150 100 150
set q1 ? ; catch {set q1 [sheet_unsaved_edits]}
rep [list nodisplay $r1 $e1 $r2 $e2 $q0 $q1 [xschem get modified]]
leave
}]
check "N1-2398 WHERE NO DISPLAY IS the Cellview window and the Hierarchy window raise at their making, as before; the question the three roads ask (sheet_unsaved_edits) answers 0 on a sheet as it was loaded and 1 after a wire is drawn, as the engine's own mark does ({status; {cellview: raised, its words; traversal: raised, its words; the question on the loaded sheet; after a wire; the engine's mark}})" \
  [list [lindex $r 0] [lrange [line_of $r nodisplay] 1 end]] \
  [list 0 [list 1 {invalid command name "toplevel"} 1 {invalid command name "toplevel"} 0 1 1]]

if {!$GUI} {
  puts "skip: E-2398, L-2398, U-2398, C-2398 and K-2398 need a display (the two windows, their buttons and lines, the editor and the box are windows): run tests/headless/run_suites.sh test_no_reload_over_unsaved_edits_2398"
} else {
if {[catch {
  ## ONE ROAD IN A SECOND XSCHEM. `road`: sch (the Cellview window's `Sch` of the block sa),
  ## late (the same; the wire is drawn while the editor stands), update (the Cellview window's
  ## `Update` after the line of the block sd was changed), upd (the Hierarchy window's `Upd`
  ## after the line of the block sd was changed). `edit`: wire (a wire is drawn on the sheet
  ## when the window stands and is not saved), before (the wire is drawn before the window is
  ## asked for), none. `auto`: the autosave on (1) or off (0). `pre`: done first of all.
  set rbody {
set ::road {@ROAD@} ; set ::edit {@EDIT@} ; set ::autosave_backup @AUTO@ ; set ::then {@THEN@}
@PRE@
xschem zoom_full ; update
set ::stage 0 ; set ::fin 0 ; set ::pressed 0 ; set ::box {} ; set ::is {} ; set ::typed {} ; set ::view {} ; set ::line0 {} ; set ::standing {}
set ::win [expr {$::road in {upd updempty updrow} ? {.trav} : {.cv}}]
if {$::edit eq {before}} { xschem wire 0 150 100 150 ; update }
set steps {}
lappend steps {1} { ciw_type [expr {$::road eq {updrow} ? {traversal 0} : $::road in {upd updempty} ? {traversal} : {cellview}}] }
lappend steps {[winfo exists $::win] && [row_button $::win sd Sch] ne {} && [winfo ismapped [row_button $::win sd Sch]]} {
  wm geometry $::win +10+10 ; update
  if {$::edit eq {wire}} { xschem wire 0 150 100 150 ; update }
  set ::m0 [mem] ; set ::d0 [disk] ; set ::c0 [ciw_mark] ; set ::n_save 0
  switch -- $::road {
    sch - late { press [row_button .cv sa Sch] }
    update { set ::line0 [line_typed [row_entry .cv sd]] ; press .cv.bottom.update }
    update2 { set ::line0 [list [line_typed [row_entry .cv sd]]] ; pointer_off .cv ; lappend ::line0 [line_typed [row_entry .cv sh]] ; pointer_off .cv ; press .cv.bottom.update }
    upd { set ::line0 [line_typed [row_entry .trav sd]] ; press [row_button .trav sd Upd] }
    updempty { set ::line0 [line_emptied [row_entry .trav sd]] ; press [row_button .trav sd Upd] }
    updrow { set ::line0 [[row_entry .trav rp] get] ; press [row_button .trav rp Upd] }
  }
  set ::pressed 1
}
if {$::road in {sch late}} {
  lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} {
    update ; after 150 ; update ; set ::view [in_view]
    wm geometry .editdata +[expr {max(0, min(830, [winfo screenwidth .] - [winfo width .editdata] - 30))}]+20 ; update
    set ::is [editor_is] ; set ::typed [type_at .editdata.text typedbyhand]
    if {$::road eq {late}} { xschem wire 0 150 100 150 ; update ; set ::m0 [mem] }
    # (the cure tried WITH THE EDITOR STANDING first, a control: a click on the sheet and
    #  Ctrl-s. The sheet's window is busy under the editor and takes no key: {the unsaved
    #  mark; the wires of the sheet's file} after it)
    if {$::then eq {cure}} { sheet_empty_click ; if {$::REAL} { rk k:Control_L+s w:400 } ; update ; set ::standing [list [xschem get modified] [lindex [disk] 3]] }
    set ::stage 1
  }
  lappend steps {$::stage == 1} { if {[winfo exists .editdata.buttons.ok]} { press .editdata.buttons.ok } else { press .editdata.buttons.cancel } ; set ::stage 2 }
}
# (the box of a road that was not taken comes while the press that asked for it still waits)
lappend steps {[boxw] ne {} || ($::pressed && ![winfo exists .editdata] && $::ed_open == 0)} { if {[boxw] ne {}} { set ::box [boxsay] } ; set ::stage 3 }
lappend steps {$::stage == 3 && [boxw] eq {} && $::pressed && ![winfo exists .editdata] && $::ed_open == 0 && [xschem get semaphore] == 0} {
  update ; set ::m1 [mem] ; set ::d1 [disk] ; set ::said [ciw_since $::c0] ; set ::saves $::n_save
  set ::line1 {} ; catch {set ::line1 [[row_entry $::win sd] get]}
  if {$::road eq {update2}} { catch {set ::line1 [list [[row_entry .cv sd] get] [[row_entry .cv sh] get]]} }
  set ::stands [winfo exists $::win]
  # (one level down: the sheet above, as the way up shows it: its name, its wires, its mark)
  set ::up {} ; catch { if {[xschem get currsch] > 0} { xschem go_back ; update ; set ::up [list [file tail [xschem get schname]] [xschem get wires] [xschem get modified]] } }
  set ::fin 1
}
if {$::then eq {cure}} {
  # THE CURE THE SENTENCE NAMES, FOLLOWED BY HAND: the sheet saved (a click on an empty place
  # of it, then Ctrl-s), then the same button again; the editor that comes takes the letters
  # and is left by its OK
  set ::is2 {} ; set ::typed2 {} ; set ::saved {}
  lappend steps {$::fin == 1} {
    sheet_empty_click ; lappend ::o2 [xschem get lastsel]
    set ::stage 10 ; if {$::REAL} { rk k:Control_L+s w:300 } else { xschem save } ; update
  }
  lappend steps {$::stage == 10 && ([xschem get modified] == 0 || [asked sv 40])} {
    update ; set ::saved [list [xschem get modified] [lindex [disk] 3]]
    set ::pressed 0 ; set ::n_save 0 ; set ::stage 11
    switch -- $::road {
      sch { press [row_button .cv sa Sch] }
      update { press .cv.bottom.update }
      upd { press [row_button .trav sd Upd] }
    }
    set ::pressed 1
  }
  if {$::road eq {sch}} {
    lappend steps {$::stage == 11 && [winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} {
      wm geometry .editdata +[expr {max(0, min(830, [winfo screenwidth .] - [winfo width .editdata] - 30))}]+20 ; update
      set ::is2 [editor_is] ; set ::typed2 [type_at .editdata.text typedbyhand] ; set ::stage 12
    }
    lappend steps {$::stage == 12} { if {[winfo exists .editdata.buttons.ok]} { press .editdata.buttons.ok } else { press .editdata.buttons.cancel } ; set ::stage 13 }
  }
  lappend steps {$::stage == [expr {$::road eq {sch} ? 13 : 11}] && $::pressed && [boxw] eq {} && ![winfo exists .editdata] && $::ed_open == 0 && [xschem get semaphore] == 0} {
    update ; set ::m2 [mem] ; set ::d2 [disk]
    rep [list cure $::saved $::is2 $::typed2 [list [lindex $::m2 4] [lindex $::d2 3]] [list [lindex $::m2 3] [lindex $::m2 6]] [lindex $::d2 2] [lindex $::d2 0] $::n_save [winfo exists $::win] $::standing]
    set ::fin 2
  }
}
if {$::then eq {empty}} {
  # THEN THE SAME LINE EMPTIED AND `Upd` AGAIN (the instance now names the other schematic):
  # {the line as emptied; as it reads after; the schematic the instance names; what the
  # files hold of the roads' changes; the saves; the Hierarchy window stands}
  lappend steps {$::fin == 1 && [winfo exists .trav] && [row_button .trav sd Upd] ne {} && [winfo ismapped [row_button .trav sd Upd]] && [xschem get semaphore] == 0} {
    set ::pressed 0 ; set ::n_save 0 ; set ::stage 20
    set ::line2 [line_emptied [row_entry .trav sd]] ; press [row_button .trav sd Upd] ; set ::pressed 1
  }
  lappend steps {$::stage == 20 && $::pressed && [boxw] eq {} && [xschem get semaphore] == 0 && [winfo exists .trav] && [row_button .trav sd Upd] ne {}} {
    update ; after 300 ; update ; set ::m2 [mem] ; set ::d2 [disk]
    set l ? ; catch {set l [[row_entry .trav sd] get]}
    rep [list emptied $::line2 [cut $l] [lindex $::m2 2] [lindex $::d2 2] $::n_save [winfo exists .trav]]
    set ::fin 2
  }
}
lappend steps {$::fin == [expr {$::then in {cure empty} ? 2 : 1}]} {
  # the key `u` of the sheet, as the engine takes it
  set ::u {} ; catch { xschem undo ; update ; set ::u [mem] }
  sweep ; update
  rep [list got $::is $::typed $::view $::box [list $::stands [cut $::line0] [cut $::line1]] \
        [list [lindex $::m0 4] [lindex $::m1 4] [lindex $::u 4]] [list [lindex $::m1 3] [lindex $::m1 6]] \
        [lrange $::m1 0 2] [list [lindex $::m1 5] [lindex $::m1 7]] $::d1 $::saves [lsearch -all -inline -glob $::said {NOT *}] $::g]
  rep [list mem $::m0 $::m1 $::u]
  rep [list said $::said]
  rep [list up $::up]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}
  proc road {tag road edit auto pre {then {}}} {
    return [child $tag gui [string map [list @ROAD@ $road @EDIT@ $edit @AUTO@ $auto @PRE@ $pre @THEN@ $then] $::rbody]]
  }
  proc got {r} { return [list [lindex $r 0] [lrange [line_of $r got] 1 end]] }
  set WHAT "{status; {the editor: {its title; it has an OK; the word on the button that leaves it; whether its text takes typing; the sentence in it}; letters typed into it are in its text; the sentence and the button in view: {on the screen; whole; inside its window and the screen; the button whole and inside}; the box: {what it is, over which window; its sentence}; {the window of the road still stands; the block's line as it was typed; as it reads after the road}; the wires: {before the press; after the road; after the key `u`}; {the unsaved mark; the title shows it}, after the road; in memory: {the symbol sa's text; the schematic the symbol sd names; the schematic the instance x4 names}; {the sheet in the window; its level}; on the disk: {the files that differ; the autosave files; {the letters in sa.sym; the other schematic in sd.sym; in tf.sch}; the wires of tf.sch}; times anything was saved; the lines the Command window gained that begin with NOT; what the steps met}}"
  set TXT {.subckt sa A B|Rsa A B 1k|.ends}
  set READS {Read only: the sheet tf.sch has unsaved edits. Close this window, save the sheet, then press Sch again to change this text.}
  set RO [list {Symbol spice_sym_def attribute: colib/sa.sym} 0 Close disabled $READS]
  set RW [list {Symbol spice_sym_def attribute: colib/sa.sym} 1 Cancel normal {}]
  set SAYL {NOT changed: the sheet tf.sch has unsaved edits; save it, then press Update again (the changed lines of the Cellview window are left as typed).}
  set SAYU {NOT changed: the sheet tf.sch has unsaved edits; save it, then press Upd again (the line of x4 is left as typed).}
  set SAYA {NOT changed: a sheet above tf.sch has unsaved edits, and Upd leaves the sheets above; go up and save, then press Upd again (the line of x4 is left as typed).}
  set SAYE {NOT saved: the sheet tf.sch got unsaved edits while the editor was open, and the text typed in the editor is not kept; save the sheet, then press Sch again.}
  set KEPT [list $TXT {} {}]
    set LINE <fx>/sd.sch ; set LINE2 <fx>/sd2.sch
  set E1 [road e1 sch wire 0 {}]
  check "E1-2398 THE CELLVIEW WINDOW'S `Sch` OF A BLOCK THAT CARRIES ITS OWN TEXT, ON A SHEET WITH A WIRE THAT IS NOT SAVED (drawn when the window stood): the editor comes for reading only (no OK, Close, a text that takes no typing) with ONE SENTENCE THAT NAMES THE CURE; the wire is there after it, the unsaved mark and the title agree, `u` takes the wire back, and nothing is written (an edit confirmed by OK was saved and the sheet read again from its file: the wire was gone, no word) ($WHAT)" \
    [got $E1] [list 0 [list $RO 0 {1 1 1 1} {} [list 1 {} $LINE] {2 2 1} {1 1} $KEPT {tf.sch 0} {{} {} {0 0 0} 1} 0 {} {}]]
  set E2 [road e2 sch before 1 {}]
  check "E2-2398 THE SAME WITH THE AUTOSAVE ON AND THE WIRE DRAWN BEFORE THE WINDOW WAS ASKED FOR ($WHAT)" \
    [got $E2] [list 0 [list $RO 0 {1 1 1 1} {} [list 1 {} $LINE] {2 2 1} {1 1} $KEPT {tf.sch 0} {{} tf~.sch {0 0 0} 1} 0 {} {}]]
  set E3 [road e3 late none 0 {}]
  check "E3-2398 THE WIRE DRAWN WHILE THE EDITOR STANDS (the sheet was saved when `Sch` was pressed: the editor has its OK), letters typed, OK: nothing is saved or read again, the wire is there, and ONE SENTENCE in a box over the Cellview window and in the Command window says so and names the cure ($WHAT)" \
    [got $E3] [list 0 [list $RW 1 {} [list {box over .cv} $SAYE] [list 1 {} $LINE] {2 2 1} {1 1} $KEPT {tf.sch 0} {{} {} {0 0 0} 1} 0 [list $SAYE] {}]]
  set E4 [road e4 sch wire 0 {xschem load [file join $::fx tg.sch] ; xschem select instance x8 ; xschem descend ; update}]
  check "E4-2398 ONE LEVEL DOWN (the window shows tf.sch as the schematic of the block x8 of tg.sch): the same, the sentence names the sheet in the window, and the window is still one level down ($WHAT)" \
    [got $E4] [list 0 [list $RO 0 {1 1 1 1} {} [list 1 {} $LINE] {2 2 1} {1 1} $KEPT {tf.sch 1} {{} {} {0 0 0} 1} 0 {} {}]]
  set L1 [road l1 update wire 0 {}]
  check "L1-2398 THE CELLVIEW WINDOW'S `Update` AFTER THE LINE OF A BLOCK WAS CHANGED TO ANOTHER SCHEMATIC, ON A SHEET WITH A WIRE THAT IS NOT SAVED: nothing is changed or written, the line is left as typed, the wire is there, and ONE SENTENCE in a box over the Cellview window and in the Command window says to save first (the symbol's file was written and the sheet read again from its file: the wire was gone, no word) ($WHAT)" \
    [got $L1] [list 0 [list {} {} {} [list {box over .cv} $SAYL] [list 1 $LINE2 $LINE2] {2 2 1} {1 1} $KEPT {tf.sch 0} {{} {} {0 0 0} 1} 0 [list $SAYL] {}]]
  set L2 [road l2 update before 1 {}]
  check "L2-2398 THE SAME WITH THE AUTOSAVE ON AND THE WIRE DRAWN BEFORE THE WINDOW WAS ASKED FOR ($WHAT)" \
    [got $L2] [list 0 [list {} {} {} [list {box over .cv} $SAYL] [list 1 $LINE2 $LINE2] {2 2 1} {1 1} $KEPT {tf.sch 0} {{} tf~.sch {0 0 0} 1} 0 [list $SAYL] {}]]
  set L3 [road l3 update2 wire 0 {xschem load [file join $::fx tu.sch]}]
  check "L3-2398 `Update` AFTER THE LINES OF TWO BLOCKS WERE CHANGED, ON A SHEET WITH A WIRE THAT IS NOT SAVED: ONE box and ONE line in the Command window, nothing is changed or written for either block, both lines are left as typed, the wire is there ($WHAT)" \
    [got $L3] [list 0 [list {} {} {} [list {box over .cv} [string map {tf.sch tu.sch} $SAYL]] [list 1 {<fx>/sd2.sch <fx>/sh2.sch} {<fx>/sd2.sch <fx>/sh2.sch}] {2 2 1} {1 1} {? {} {}} {tu.sch 0} {{} {} {0 0 0} 1} 0 [list [string map {tf.sch tu.sch} $SAYL]] {}]]
  set U1 [road u1 upd wire 0 {}]
  check "U1-2398 THE HIERARCHY WINDOW'S `Upd` AFTER THE LINE OF A BLOCK WAS CHANGED TO ANOTHER SCHEMATIC, ON A SHEET WITH A WIRE THAT IS NOT SAVED: nothing is changed or written, the Hierarchy window stands with the line as typed, the wire is there, and ONE SENTENCE in a box over the Hierarchy window and in the Command window says to save first (the sheet was read again from its file, changed and SAVED without the wire, no word) ($WHAT)" \
    [got $U1] [list 0 [list {} {} {} [list {box over .trav} $SAYU] [list 1 $LINE2 $LINE2] {2 2 1} {1 1} $KEPT {tf.sch 0} {{} {} {0 0 0} 1} 0 [list $SAYU] {}]]
  set U2 [road u2 upd before 1 {}]
  check "U2-2398 THE SAME WITH THE AUTOSAVE ON AND THE WIRE DRAWN BEFORE THE WINDOW WAS ASKED FOR ($WHAT)" \
    [got $U2] [list 0 [list {} {} {} [list {box over .trav} $SAYU] [list 1 $LINE2 $LINE2] {2 2 1} {1 1} $KEPT {tf.sch 0} {{} tf~.sch {0 0 0} 1} 0 [list $SAYU] {}]]
  # (issue 2432: a line that reads as the window made it applies nothing, so the sentence is
  # the one of the window that cannot be made again)
  set SAYU0 {The Hierarchy window is NOT made again: the sheet tq.sch has unsaved edits that no autosave file holds; save it, then press Upd again.}
  set U4 [road u4 updrow wire 0 {xschem load [file join $::fx tq.sch]}]
  check "U4-2398 `Upd` IN THE ROW OF A DEVICE THAT IS NO BLOCK AND CARRIES A SCHEMATIC OF ITS OWN (`traversal 0`; its line is empty, as the window made it), ON A SHEET WITH A WIRE THAT IS NOT SAVED: nothing is changed or written, and the sentence does not speak of a line that was typed (it ended `(the line of R1 is left as typed)`, in a row nobody typed in) ($WHAT)" \
    [got $U4] [list 0 [list {} {} {} [list {box over .trav} $SAYU0] [list 1 {} $LINE] {2 2 1} {1 1} {? {} {}} {tq.sch 0} {{} {} {0 0 0} 1} 0 {} {}]]
  set U3 [road u3 upd none 1 {xschem load [file join $::fx tg.sch] ; xschem wire 0 150 100 150 ; xschem select instance x8 ; xschem descend ; update}]
  check "U3-2398 ONE LEVEL DOWN, THE SHEET IN THE WINDOW SAVED AND THE SHEET ABOVE IT NOT (a wire drawn on tg.sch, then the way down into its block; the autosave on): the Hierarchy window's `Upd` after a line was changed changes nothing, the window is still one level down, and the way up shows the sheet above with its wire (`Upd` made the sheet in the window the top sheet and left the sheet above) ({$WHAT; the sheet above after the way up: {its name; its wires; its unsaved mark}})" \
    [list [got $U3] [lindex [line_of $U3 up] 1]] [list [list 0 [list {} {} {} [list {box over .trav} $SAYA] [list 1 $LINE2 $LINE2] {1 1 1} {0 0} $KEPT {tf.sch 1} {{} tg~.sch {0 0 0} 1} 0 [list $SAYA] {}]] {tg.sch 2 1}]
  set CWHAT "{status; {after the sentence, the sheet saved by Ctrl-s: {its unsaved mark; the wires of its file}; the editor that then comes: {its title; it has an OK; the word on the button that leaves it; whether its text takes typing; a sentence in it}; letters typed into it are in its text; the wires: {in the window; in the sheet's file}; {the unsaved mark; the title shows it}; the files hold: {the letters in sa.sym; the other schematic in sd.sym; in tf.sch}; the files that differ; times anything was saved after the second press; the window of the road stands; the same click and Ctrl-s tried while the editor still stood: {the unsaved mark; the wires of the sheet's file} after them}}"
  proc cure {r} { return [list [lindex $r 0] [lrange [line_of $r cure] 1 end]] }
  set C1 [road c1 sch wire 0 {} cure]
  check "C1-2398 THE CURE THE EDITOR'S SENTENCE NAMES, FOLLOWED BY HAND, ITS FIRST STEP FIRST (with the editor standing a click on the sheet and Ctrl-s save nothing: the sheet's window is busy under it, a control; then Close; a click on the sheet and Ctrl-s; `Sch` again; letters; OK): the editor now has its OK and takes the letters, they are in the symbol's file, and THE WIRE IS IN THE WINDOW AND IN THE SHEET'S FILE ($CWHAT)" \
    [cure $C1] [list 0 [list {0 2} $RW 1 {2 2} {0 0} {1 0 0} {sa.sym tf.sch} 1 1 {1 1}]]
  set C2 [road c2 update wire 0 {} cure]
  check "C2-2398 THE CURE THE `Update` SENTENCE NAMES, FOLLOWED BY HAND (the box's OK; a click on the sheet and Ctrl-s; `Update` again, the line still as typed): the symbol's file names the other schematic, and the wire is in the window and in the sheet's file ($CWHAT)" \
    [cure $C2] [list 0 [list {0 2} {} {} {2 2} {0 0} {0 1 0} {sd.sym tf.sch} 1 1 {}]]
  set C3 [road c3 upd wire 0 {} cure]
  check "C3-2398 THE CURE THE `Upd` SENTENCE NAMES, FOLLOWED BY HAND (the box's OK; a click on the sheet and Ctrl-s; `Upd` again, the line still as typed): the sheet's file names the other schematic for the instance AND HOLDS THE WIRE, as the window does ($CWHAT)" \
    [cure $C3] [list 0 [list {0 2} {} {} {2 2} {0 0} {0 0 1} tf.sch 1 1 {}]]
  ## T: `traversal 0` (every device a row). While the Hierarchy window is made, the proc of
  ## the `Upd` button is called for every row; the line of a device that is no block is empty.
  ## `edit`: before (a wire drawn and not saved before the window is asked for) or none.
  set tbody {
set ::edit {@EDIT@} ; set ::autosave_backup @AUTO@ ; set ::sheet {@SHEET@}
xschem load [file join $::fx $::sheet] ; xschem zoom_full ; update
if {$::edit eq {before}} { xschem wire 0 150 100 150 ; update }
set ::m0 [mem] ; set ::t0 [file mtime [file join $::fx $::sheet]] ; set ::c0 [ciw_mark] ; set ::n_save 0
set ::boxes {} ; set ::typedcmd 0 ; set ::fin 0
# (a write of the sheet's file within the same second would not show in its time stamp)
after 1100
# every box that comes while the window is made: its sentence, and its OK pressed
proc boxloop {} { if {[boxw] ne {}} { lappend ::boxes [boxsay] } ; if {!$::typedcmd && [llength $::boxes] < 12} { after 200 boxloop } }
set steps {}
lappend steps {1} { after 200 boxloop ; ciw_type {traversal 0} ; set ::typedcmd 1 }
lappend steps {$::typedcmd && [boxw] eq {} && [xschem get semaphore] == 0} {
  update ; set ::m1 [mem] ; set ::d1 [disk] ; set ::said [ciw_since $::c0] ; set ::saves $::n_save
  set ::rows 0 ; catch { foreach k [winfo children .trav.center.f.scrl] { if {[winfo class $k] eq {Frame}} { incr ::rows } } }
  set ::t1 [file mtime [file join $::fx $::sheet]] ; set ::stands [winfo exists .trav]
  # (the schematic the device R1 names, in the window and in the sheet's file)
  set ::attr [list ? ?] ; catch {set ::attr [list [xschem getprop instance R1 schematic] [regexp {name=R1 schematic=sd2\.sch} [rbin [file join $::fx $::sheet]]]]}
  set ::fin 1
}
lappend steps {$::fin} {
  set ::u {} ; catch { xschem undo ; update ; set ::u [mem] }
  sweep ; update
  rep [list trav [llength $::boxes] [lindex $::boxes 0] [list $::stands $::rows] [list [lindex $::m0 4] [lindex $::m1 4] [lindex $::u 4]] [list [lindex $::m1 3] [lindex $::m1 6]] [list [lindex $::d1 0] [expr {$::t1 == $::t0}]] $::saves [llength [lsearch -all -inline -glob $::said {NOT *}]] $::g]
  rep [list attr $::attr]
  rep [list mem $::m0 $::m1 $::u]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}
  proc trav0 {tag edit auto {sheet tp.sch}} { return [child $tag gui [string map [list @EDIT@ $edit @AUTO@ $auto @SHEET@ $sheet] $::tbody]] }
  proc tgot {r} { return [list [lindex $r 0] [lrange [line_of $r trav] 1 end]] }
  set TWHAT "{status; {the boxes that came while the window was made; the first one: {what it is; its sentence}; {the Hierarchy window stands; its rows}; the wires: {before; after; after the key `u`}; {the unsaved mark; the title shows it}; {the files that differ on the disk; the sheet's file has the time stamp it had}; times anything was saved; the lines the Command window gained that begin with NOT; what the steps met}}"
  set T1 [trav0 t1 before 1]
  check "T1-2398 `traversal 0` TYPED ON A SHEET WITH A WIRE THAT IS NOT SAVED AND TWO DEVICES THAT ARE NO BLOCKS (the autosave on): no box comes and no sentence is said (one box came for every such device, saying that `Upd` had not changed a line nobody typed), the window has a row for the block and for each device, the wire is there, `u` takes it back, nothing is written ($TWHAT)" \
    [tgot $T1] [list 0 [list 0 {} {1 3} {2 2 1} {1 1} {{} 1} 0 0 {}]]
  set T2 [trav0 t2 none 0]
  check "T2-2398 `traversal 0` TYPED ON A SAVED SHEET WITH TWO DEVICES THAT ARE NO BLOCKS: nothing is saved while the window is made, the sheet's file is byte for byte as it was with the time stamp it had (the walk loaded the sheet, set an empty schematic for each such device and saved the sheet: issue 0610) ($TWHAT)" \
    [tgot $T2] [list 0 [list 0 {} {1 3} {1 1 1} {0 0} {{} 1} 0 0 {}]]

  set T3 [trav0 t3 none 0 tq.sch]
  check "T3-2398 `traversal 0` TYPED ON A SAVED SHEET WHOSE DEVICE THAT IS NO BLOCK CARRIES A SCHEMATIC OF ITS OWN: nothing is saved while the window is made and the device keeps its schematic, in the window and in the sheet's file (the walk took it away and saved the sheet: the line of such a row is empty) ($TWHAT; then {the schematic the device names; the sheet's file holds it})" \
    [list {*}[tgot $T3] [lindex [line_of $T3 attr] 1]] [list 0 [list 0 {} {1 2} {1 1 1} {0 0} {{} 1} 0 0 {}] {sd2.sch 1}]

  set K1 [road k1 sch none 0 {}]
  check "K1-2398 A CONTROL, A SAVED SHEET: THE CELLVIEW WINDOW'S `Sch`, letters typed, OK: the editor has its OK and takes typing, the edit is in the symbol's file, saved once, and the sheet is as it was ($WHAT)" \
    [got $K1] [list 0 [list $RW 1 {} {} [list 1 {} $LINE] {1 1 1} {0 0} [list "${TXT}typedbyhand" {} {}] {tf.sch 0} {sa.sym {} {1 0 0} 1} 1 {} {}]]
  set K2 [road k2 update none 0 {}]
  check "K2-2398 A CONTROL, A SAVED SHEET: THE CELLVIEW WINDOW'S `Update` after a block's line was changed: the symbol's file names the other schematic, saved once, and the sheet is as it was ($WHAT)" \
    [got $K2] [list 0 [list {} {} {} {} [list 1 $LINE2 $LINE2] {1 1 1} {0 0} [list $TXT $LINE2 {}] {tf.sch 0} {sd.sym {} {0 1 0} 1} 1 {} {}]]
  set K3 [road k3 upd none 0 {}]
  check "K3-2398 A CONTROL, A SAVED SHEET: THE HIERARCHY WINDOW'S `Upd` after a block's line was changed: the sheet's file names the other schematic for the instance, saved once, and the Hierarchy window is made again ($WHAT)" \
    [got $K3] [list 0 [list {} {} {} {} [list 1 $LINE2 $LINE2] {1 1 1} {0 0} [list $TXT {} $LINE2] {tf.sch 0} {tf.sch {} {0 0 1} 1} 1 {} {}]]
  set K4 [road k4 updempty none 0 {}]
  check "K4-2398 A SAVED SHEET: THE HIERARCHY WINDOW'S `Upd` AFTER THE LINE OF A BLOCK WHOSE INSTANCE NAMES NO SCHEMATIC OF ITS OWN WAS EMPTIED: nothing is applied and nothing is written (the sheet's file was saved, with the same bytes), and the Hierarchy window is made again with the block's schematic in the line ($WHAT)" \
    [got $K4] [list 0 [list {} {} {} {} [list 1 {} $LINE] {1 1 1} {0 0} [list $TXT {} {}] {tf.sch 0} {{} {} {0 0 0} 1} 0 {} {}]]
  set K5 [road k5 upd none 0 {} empty]
  check "K5-2398 A CONTROL, A SAVED SHEET: `Upd` AFTER A BLOCK'S LINE WAS CHANGED TO ANOTHER SCHEMATIC, THEN THE SAME LINE EMPTIED AND `Upd` AGAIN: the instance names no schematic of its own any more, the line reads the symbol's schematic, the sheet's file no longer names the other schematic, saved once ({status; {the line as emptied; as it reads after; the schematic the instance names; on the disk: {the letters in sa.sym; the other schematic in sd.sym; in tf.sch}; times anything was saved by the second press; the Hierarchy window stands}})" \
    [list [lindex $K5 0] [lrange [line_of $K5 emptied] 1 end]] [list 0 [list {} $LINE {} {0 0 0} 1 1]]
  set ALL [list e1 $E1 e2 $E2 e3 $E3 e4 $E4 l1 $L1 l2 $L2 l3 $L3 u1 $U1 u2 $U2 u3 $U3 u4 $U4 t1 $T1 t2 $T2 t3 $T3 c1 $C1 c2 $C2 c3 $C3 k1 $K1 k2 $K2 k3 $K3 k4 $K4 k5 $K5]
  if {[lindex [line_of $E1 real] 1] ne {1}} { puts "note: this display takes no real clicks and keys (tests/headless/real_keys.py): the buttons were pressed and the letters offered by Tk's own events" }
  foreach {tag r} $ALL {
    if {[llength [lindex [line_of $r real] 2]]} { puts "note: $tag: [lindex [line_of $r real] 2] (made by Tk's own events there)" }
  }
} err]} {
  check "the rows of the display ran to their end" $err {}
}
}

# nothing of this suite is left behind
set left {}
foreach tag $::children {
  foreach p [glob -nocomplain -directory [file join $S $tag tmp] *] { lappend left $p }
}
check "Z-2398 nothing is left behind: no undo folder of a second xschem (its copy of the fixture, the autosave files beside it and its home go with this suite's own folder)" $left {}
if {!$::home_is_test} {
  puts "skip: Y-2398 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "Y-2398 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
}

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
