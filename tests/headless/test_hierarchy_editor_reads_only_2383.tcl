## test_hierarchy_editor_reads_only_2383.tcl -- issue 2383: the editor that the Hierarchy
## window's `Sch` opens is for reading only, and says where the text is edited.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_hierarchy_editor_reads_only_2383
##
## WHAT A DESIGNER MET. The Hierarchy window (`traversal` typed at the prompt) shows a button
## `Sch` beside every block. For a block that carries its own subcircuit text
## (`spice_sym_def`, on the symbol or on the instance) the button opens an editor on that
## text, with OK and Cancel. A line typed into it and confirmed by OK was dropped: the file
## byte for byte as it was, nothing in memory, nothing said. (The Cellview window's `Sch`
## opens the same editor, and its OK saves the edit into the symbol file.)
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display,
## started under `timeout`, with a copy of the fixture of its own. The buttons are pressed by
## real clicks and the letters typed by real keys where the display takes them
## (tests/headless/real_keys.py), else by Tk's own events, and each row names what was not.
##
## H  the Hierarchy window's `Sch`: the symbol's own text, the instance's own text; the
##    editor left by its button, by the key Escape, by its corner; an unsaved edit on the
##    sheet; the editor asked for another text while it stands; the window dragged short;
##    `Copy to clipboard`; a block that carries both texts; a block one level down
## R  the roads the sentences name, followed by hand: the symbol's own form (also with the
##    editor left standing: the symbol's tab takes keys under it), the instance's (also
##    with the editor standing first: the sheet takes no key under it; then Close)
## C  (controls) the Cellview window's editor and the editor of a typed line take an edit
## N  (every arm) where no display is the editor cannot be made, as before, also when it is
##    asked for reading only; (a control) which text the netlist holds of a block that
##    carries both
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
set S [test_scratch hierarchy_editor_reads_only_2383]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2383_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2383_WHY)] || $::env(A2383_WHY) eq {}} { return }
  set f [open $::env(A2383_WHY) a] ; puts $f $s ; close $f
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

# THE FIXTURE: a bench tb.sch with a wire and two blocks whose symbols carry their own
# subcircuit text; a bench tc.sch with a block whose symbol carries none and whose
# instance carries its own; a bench te.sch with a block whose symbol carries a text and
# whose instance carries its own beside it; a bench td.sch with the block tc, whose
# schematic is tc.sch (so that the block x7 is one level down); their library list
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
proc symtext {cell} {
  set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
  append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"\n"
  append t "spice_sym_def=\".subckt $cell A B\nR$cell A B 1k\n.ends\"}\n"
  append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
  append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
  append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
  return $t
}
wfile [file join $FX sa.sym] [symtext sa]
wfile [file join $FX sb.sym] [symtext sb]
wfile [file join $FX tb.sch] "$head\nN 0 50 100 50 {lab=w}\nC {colib/sa.sym} 300 0 0 0 {name=x1}\nC {colib/sb.sym} 300 200 0 0 {name=x2}"
wfile [file join $FX sc.sym] [string map [list "spice_sym_def=\".subckt sc A B\nRsc A B 1k\n.ends\"" {}] [symtext sc]]
wfile [file join $FX tc.sch] "$head\nN 0 50 100 50 {lab=w}\nC {colib/sc.sym} 300 0 0 0 {name=x7 schematic=own.sch spice_sym_def=\".subckt own A B\nRown A B 2k\n.ends\"}"
wfile [file join $FX te.sch] "$head\nN 0 50 100 50 {lab=w}\nC {colib/sa.sym} 300 0 0 0 {name=x9 spice_sym_def=\".subckt mine A B\nRmine A B 3k\n.ends\"}"
wfile [file join $FX tc.sym] [string map [list "spice_sym_def=\".subckt tc A B\nRtc A B 1k\n.ends\"" {}] [symtext tc]]
wfile [file join $FX td.sch] "$head\nN 0 50 100 50 {lab=w}\nC {colib/tc.sym} 300 0 0 0 {name=x3}"
set FXFILES {sa.sym sb.sym tb.sch sc.sym tc.sch te.sch tc.sym td.sch}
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
# what the sheet in the window holds: {the symbol sa's own text; the instance x7's own text;
# the unsaved mark; the wires; the window's title}
proc mem {} {
  set a ? ; catch {set a [one [xschem getprop symbol colib/sa.sym spice_sym_def 2]]}
  set i ? ; catch {set i [one [xschem getprop instance x7 spice_sym_def]]}
  return [list $a $i [xschem get modified] [xschem get wires] [cut [wm title .]]]
}
# the fixture's files as they are on the disk, and the autosave files beside them
foreach f {sa.sym sb.sym tb.sch sc.sym tc.sch te.sch tc.sym td.sch} { set ::disk0($f) [rbin [file join $::fx $f]] }
proc disk {} {
  set o {}
  foreach f {sa.sym sb.sym tb.sch sc.sym tc.sch te.sch tc.sym td.sch} { if {[rbin [file join $::fx $f]] ne $::disk0($f)} { lappend o $f } }
  return [list $o [lsort [glob -nocomplain -tails -directory $::fx *~.sch *~.sym]]]
}
if {[info commands winfo] ne {}} {
  proc ::ask_save {args} { return no }
  proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
  proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; return $r }
  # (A2383_NOREAL=1 in the environment: no real click and no real key is tried)
  set ::REAL [expr {[rk_ok] && !([info exists ::env(A2383_NOREAL)] && $::env(A2383_NOREAL) ne {})}] ; set ::ptr_met [winfo pointerxy .]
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
xschem load [file join $fx tb.sch]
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

## N (every arm): where no display is the editor raises at the making of its window, as before
set r [child n1 nogui {
set m0 [xschem get semaphore]
set r1 [catch {editdata abc} e1]
set r2 [catch {editdata abc {a title} none 1 {a sentence}} e2]
rep [list nodisplay $r1 $e1 $r2 $e2]
leave
}]
check "N1-2383 WHERE NO DISPLAY IS the editor raises at the making of its window, as before, also when it is asked for reading only ({status; {the editor: raised, its words; the editor for reading only: raised, its words}})" \
  [list [lindex $r 0] [lrange [line_of $r nodisplay] 1 end]] \
  [list 0 [list 1 {invalid command name "toplevel"} 1 {invalid command name "toplevel"}]]

## N2 (every arm), a control: which text the netlist takes of a block whose instance and
## whose symbol both carry one
set r [child n2 nogui {
xschem load [file join $fx te.sch]
set ::netlist_dir [file join $d nl] ; file mkdir $::netlist_dir
set rc [catch {xschem set netlist_type spice ; xschem netlist} e]
set nl {} ; foreach f [glob -nocomplain -directory $::netlist_dir *] { append nl [rbin $f] }
rep [list netlist $rc [expr {[string first {Rmine A B 3k} $nl] >= 0}] [expr {[string first {Rsa A B 1k} $nl] >= 0}] [xschem get modified]]
leave
}]
check "N2-2383 A CONTROL: THE NETLIST OF A BLOCK WHOSE SYMBOL AND WHOSE INSTANCE BOTH CARRY A SUBCIRCUIT TEXT holds the symbol's and not the instance's: the text the `Sch` of such a block shows (row H8) ({status; {the netlist's own status; it holds the instance's text; it holds the symbol's; the sheet's unsaved mark after it}})" \
  [list [lindex $r 0] [lrange [line_of $r netlist] 1 end]] [list 0 {0 0 1 0}]

set SYMSAYS {Read only: this window saves no edit. To change the text: Sym in the block's row, then q (Properties > Edit) in the symbol's window with nothing selected; change spice_sym_def there and save the symbol.}
set INSTSAYS {Read only: this window saves no edit. To change the text: Close this window first; then on the sheet tc.sch select the instance x7 and press q (Properties > Edit); change spice_sym_def there and save the sheet.}

if {!$GUI} {
  puts "skip: H-2383, R-2383 and C-2383 need a display (the editor is a window, its buttons are pressed and letters are typed into it): run tests/headless/run_suites.sh test_hierarchy_editor_reads_only_2383"
} elseif {[catch {
  ## H: the Hierarchy window's `Sch` of the block `cell` on the sheet `sheet`. Letters are
  ## typed into the editor, the window is dragged short and back, and the editor is left by
  ## `how` (close: its button; escape; corner). `pre` is done on the sheet when the
  ## Hierarchy window stands (an edit that is not saved). `other`: a block whose `Sch` is
  ## pressed while the editor stands ({}: none).
  set hbody {
set ::sheet {@SHEET@} ; set ::cell {@CELL@} ; set ::how {@HOW@} ; set ::other {@OTHER@}
if {$::sheet ne {tb.sch}} { xschem load [file join $::fx $::sheet] }
xschem zoom_full ; update
set ::stage 0 ; set ::fin 0 ; set ::said2 {}
set steps {}
lappend steps {1} { ciw_type traversal }
lappend steps {[winfo exists .trav] && [row_button .trav $::cell Sch] ne {} && [winfo ismapped [row_button .trav $::cell Sch]]} {
  wm geometry .trav +10+10 ; update
  @PRE@
  update ; set ::m0 [mem] ; set ::d0 [disk]
  press [row_button .trav $::cell Sch]
}
lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} {
  # in view where the window manager put the editor; then the editor goes beside the
  # Hierarchy window, as far right as this screen has room for it
  update ; after 150 ; update ; set ::view1 [in_view]
  wm geometry .editdata +[expr {max(0, min(830, [winfo screenwidth .] - [winfo width .editdata] - 30))}]+20 ; update ; set ::c0 [ciw_mark] ; set ::n_save 0
  set ::is [editor_is]
  set ::typed [type_at .editdata.text typedbyhand]
  # `Copy to clipboard`, pressed: what the clipboard then holds
  set ::clip {} ; catch { clipboard clear ; clipboard append nothing-copied ; press .editdata.buttons.copy ; update ; set ::clip [one [clipboard get]] }
  # dragged short: four lines of text, thirty letters wide
  set ::g0 [wm geometry .editdata] ; wm geometry .editdata 30x4 ; update ; after 150 ; update
  set ::view2 [in_view]
  wm geometry .editdata $::g0 ; update
  if {$::other ne {}} {
    catch {xschem statusmsg { }} ; set c1 [ciw_mark]
    press [row_button .trav $::other Sch] ; update
    set st [sline] ; if {![string match {Close the editor*} $st]} { set st {} }
    set ::said2 [list [ciw_since $c1] $st [wm title .editdata]]
  }
  set ::stage 1
}
lappend steps {$::stage == 1} {
  switch -- $::how {
    close  { press .editdata.buttons.cancel }
    escape { leave_by .editdata escape }
    corner { leave_by .editdata close }
  }
}
lappend steps {![winfo exists .editdata] && $::ed_open == 0} { set ::m1 [mem] ; set ::d1 [disk] ; set ::said [ciw_since $::c0] ; set ::saves $::n_save ; set ::fin 1 }
lappend steps {$::fin} {
  # the key `u` of the sheet, as the engine takes it
  set ::u {} ; catch { xschem undo ; update ; set ::u [mem] }
  sweep ; update
  rep [list hier $::is $::typed [list $::view1 $::view2] [expr {$::m1 eq $::m0}] $::d1 $::saves [expr {$::other eq {} ? $::said : {}}] $::g]
  rep [list other $::said2]
  rep [list copy $::clip]
  rep [list was $::m0 now $::m1 after-u $::u]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}
  proc hier {tag sheet cell how other pre} {
    return [child $tag gui [string map [list @SHEET@ $sheet @CELL@ $cell @HOW@ $how @OTHER@ $other @PRE@ $pre] $::hbody]]
  }
  proc hier_got {r} { return [list [lindex $r 0] [lrange [line_of $r hier] 1 end]] }
  set HWHAT "{status; {the editor: {its title; it has an OK; the word on the button that leaves it; whether its text takes typing; the sentence in it}; letters typed into it by a click and keys are in its text; the sentence and the buttons in view, as the editor comes and dragged short: {the sentence is on the screen; whole; inside its window and the screen; the button that leaves the editor whole and inside}, each; after the editor is left: the sheet in memory is as it was (the symbol's text, the instance's text, the unsaved mark, the wires, the title); the files that differ on the disk and the autosave files; times anything was saved; what the Command window gained; what the steps met}}"
  set SYMIS [list {Symbol spice_sym_def attribute: colib/sa.sym} 0 Close disabled $SYMSAYS]
  set INSTIS [list {Instance spice_sym_def attribute: x7} 0 Close disabled $INSTSAYS]
  set VIEW {{1 1 1 1} {1 1 1 1}}
  set H1 [hier h1 tb.sch sa close {} {}]
  check "H1-2383 THE HIERARCHY WINDOW'S `Sch` OF A BLOCK WHOSE SYMBOL CARRIES ITS OWN SUBCIRCUIT TEXT, letters typed into the editor, the editor left by its button: the editor is for reading only (no OK, the button that leaves it says Close, the text takes no typing: an edit was typed, confirmed by OK and dropped with no word), ONE SENTENCE IN IT NAMES WHERE THE TEXT IS EDITED, in view also when the window is dragged short; nothing is changed, saved or said ($HWHAT)" \
    [hier_got $H1] [list 0 [list $SYMIS 0 $VIEW 1 {{} {}} 0 {} {}]]
  set H2 [hier h2 tc.sch sc close {} {}]
  check "H2-2383 THE SAME FOR A BLOCK WHOSE INSTANCE CARRIES ITS OWN TEXT: the sentence names the instance and its sheet ($HWHAT)" \
    [hier_got $H2] [list 0 [list $INSTIS 0 $VIEW 1 {{} {}} 0 {} {}]]
  set H3 [hier h3 tb.sch sa escape {} {}]
  check "H3-2383 THE EDITOR LEFT BY THE KEY Escape: the same ($HWHAT)" \
    [hier_got $H3] [list 0 [list $SYMIS 0 $VIEW 1 {{} {}} 0 {} {}]]
  set H4 [hier h4 tb.sch sa corner {} {}]
  check "H4-2383 THE EDITOR LEFT BY ITS CORNER (the window manager's close): the same ($HWHAT)" \
    [hier_got $H4] [list 0 [list $SYMIS 0 $VIEW 1 {{} {}} 0 {} {}]]
  set H5 [hier h5 tb.sch sa close {} {xschem wire 0 150 100 150}]
  check "H5-2383 A WIRE DRAWN ON THE SHEET AND NOT SAVED WHILE THE HIERARCHY WINDOW STANDS, then the `Sch`, the letters, the editor left: the wire and the unsaved mark are as they were, and nothing is written ($HWHAT)" \
    [hier_got $H5] [list 0 [list $SYMIS 0 $VIEW 1 {{} {}} 0 {} {}]]
  check "H5-2383-u THEN THE KEY `u` TAKES BACK THE WIRE, the designer's own last step, and nothing else ({the sheet before the `Sch`: the symbol's text, the instance's text, the unsaved mark, the wires; after `u`})" \
    [list [lrange [lindex [line_of $H5 was] 1] 0 3] [lrange [lindex [line_of $H5 was] 5] 0 3]] \
    [list [list {.subckt sa A B|Rsa A B 1k|.ends} ? 1 2] [list {.subckt sa A B|Rsa A B 1k|.ends} ? 1 1]]
  set H6 [hier h6 tb.sch sa close sb {}]
  set SENT {The editor is still open on `Symbol spice_sym_def attribute: colib/sa.sym` and shows that text, not the one asked for now: close it with Close, then ask again.}
  set SHORT {Close the editor with Close, then ask again: it is still open on `Symbol spice_sym_def attribute: colib/sa.sym`}
  check "H6-2383 THE `Sch` OF ANOTHER BLOCK PRESSED WHILE THE EDITOR FOR READING STANDS: the editor of the first block stands, and the sentence of the editor asked for another text names the button this editor has ({the sentence's lines in the Command window; the status line's words; the editor's title})" \
    [lindex [line_of $H6 other] 1] [list [list $SENT] $SHORT {Symbol spice_sym_def attribute: colib/sa.sym}]
  check "H7-2383 `Copy to clipboard` OF THE EDITOR FOR READING, pressed after the letters were typed: the clipboard holds the block's text as the button showed it, and none of the letters ({the clipboard: for the symbol's text; for the instance's own})" \
    [list [lindex [line_of $H1 copy] 1] [lindex [line_of $H2 copy] 1]] [list {.subckt sa A B|Rsa A B 1k|.ends} {.subckt own A B|Rown A B 2k|.ends}]
  set H8 [hier h8 te.sch sa close {} {}]
  check "H8-2383 A BLOCK WHOSE SYMBOL AND WHOSE INSTANCE BOTH CARRY A TEXT: the `Sch` shows the symbol's, the one its netlist holds (row N2), and the sentence names the symbol's road ({{status; $HWHAT}; the clipboard after `Copy to clipboard`})" \
    [list [hier_got $H8] [lindex [line_of $H8 copy] 1]] [list [list 0 [list $SYMIS 0 $VIEW 1 {{} {}} 0 {} {}]] {.subckt sa A B|Rsa A B 1k|.ends}]
  set H9 [hier h9 td.sch sc close {} {}]
  check "H9-2383 A BLOCK ONE LEVEL DOWN WHOSE INSTANCE CARRIES ITS OWN TEXT (the window shows td.sch, the instance x7 is on tc.sch, the schematic of the block x3): the sentence names the sheet the instance is on ({{status; $HWHAT}; the sheet in the window, by its title})" \
    [list [hier_got $H9] [string match {*td.sch*} [lindex [line_of $H9 was] 1 4]] [string match {*tc.sch*} [lindex [line_of $H9 was] 1 4]]] [list [list 0 [list $INSTIS 0 $VIEW 1 {{} {}} 0 {} {}]] 1 0]

  ## R: THE ROADS THE TWO SENTENCES NAME, FOLLOWED BY HAND (controls: they were there before).
  ## symbol: `Sym` in the block's row, a click on an empty place of the symbol's sheet, the
  ## key q, letters typed into the form's text before the last quote of the subcircuit text,
  ## OK, then Ctrl-s. instance: a click on the instance, the key q, letters typed at the end
  ## of the form's line `spice_sym_def`, OK.
  set rbody {
set ::how {@HOW@}
# the place of the sheet (sheet coordinates) on the screen
proc sheet_xy {x y} {
  # (the drawing area of a tab is the main window's own: a tab's path names no window)
  set z [xschem get zoom] ; set c [xschem get current_win_path] ; if {![winfo exists $c]} { set c .drw }
  return [list [expr {[winfo rootx $c] + int(round(($x + [xschem get xorigin]) / $z))}] [expr {[winfo rooty $c] + int(round(($y + [xschem get yorigin]) / $z))}]]
}
# a real click on a place of the sheet (the main window in front first, as a hand's click brings it)
proc screen_click {X Y} {
  ::raise_child . ; update
  # (the place must be the sheet's own on the screen: a place outside the drawing area, or
  #  one under a window of another program, takes the click and the keys after it elsewhere)
  for {set i 0} {$i < 20 && [winfo containing $X $Y] ne {.drw}} {incr i} { ::raise_child . ; update ; after 50 }
  if {[winfo containing $X $Y] ne {.drw}} { lappend ::g [list the-sheet-is-not-under-the-pointer $X $Y [winfo containing $X $Y] [wm geometry .]] }
  if {$::REAL} { rk m:$X,$Y w:150 b:1 w:250 } else { lappend ::notes no-real-click-on-the-sheet }
  update
}
proc sheet_click {x y} { screen_click {*}[sheet_xy $x $y] }
# a real click on an empty place of the sheet: fifteen dots inside the corner of the drawing
# area (the whole view of a sheet leaves a margin there; the row reads that nothing got selected)
proc sheet_empty_click {} { update ; screen_click [expr {[winfo rootx .drw] + 15}] [expr {[winfo rooty .drw] + 15}] }
# the line of the instance's form that holds an attribute: its entry
proc form_line {name} {
  set q [list .dialog]
  while {[llength $q]} {
    set c [lindex $q 0] ; set q [lrange $q 1 end]
    foreach k [winfo children $c] {
      lappend q $k
      if {[winfo class $k] eq {Label} && [$k cget -text] eq $name && [regexp {^(.*)\.l([0-9]+)$} $k -> head n] && [winfo exists $head.e$n]} { return $head.e$n }
    }
  }
  return {}
}
if {$::how in {instance standing}} { xschem load [file join $::fx tc.sch] }
xschem zoom_full ; update
set ::stage 0 ; set ::o {} ; set ::fin 0 ; set ::edstands 0
set steps {}
if {$::how in {symbol symstanding}} {
  lappend steps {1} { ciw_type traversal }
  if {$::how eq {symstanding}} {
    # THE EDITOR STANDING FIRST, AND LEFT STANDING: the Hierarchy window's `Sch` of the block
    # whose symbol carries the text; the sentence in it names the road that follows
    lappend steps {[winfo exists .trav] && [row_button .trav sa Sch] ne {} && [winfo ismapped [row_button .trav sa Sch]]} { wm geometry .trav +10+600 ; update ; press [row_button .trav sa Sch] }
    lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} {
      wm geometry .editdata +[expr {max(0, min(830, [winfo screenwidth .] - [winfo width .editdata] - 30))}]+20 ; update ; set ::edstands 1
    }
  }
  lappend steps {($::how ne {symstanding} || $::edstands) && [winfo exists .trav] && [row_button .trav sa Sym] ne {} && [winfo ismapped [row_button .trav sa Sym]]} { wm geometry .trav +10+600 ; update ; set ::symup 0 ; press [row_button .trav sa Sym] ; set ::symup 1 }
  # (the symbol's tab is there when the press is over and the engine is at rest: a step is
  #  started before the body of the step before it runs, so one taken as soon as the tab's
  #  name reads sa.sym can come while the press of `Sym` is still under way)
  lappend steps {$::symup && [string match *sa.sym [xschem get schname]] && [xschem get semaphore] == 0} {
    update ; sheet_empty_click ; lappend ::o [xschem get lastsel]
    set ::stage 1 ; if {$::REAL} { rk k:q w:300 } else { after 0 {xschem edit_prop} } ; update
  }
  lappend steps {$::stage == 1 && [winfo exists .dialog.textinput] && [winfo ismapped .dialog.textinput]} {
    lappend ::o [wm title .dialog] [regexp {spice_sym_def=} [.dialog.textinput get 1.0 end]]
    press .dialog.textinput
    if {$::REAL} { rk k:Control_L+End k:Left t:XYZ w:150 } else { .dialog.textinput insert {end - 2 chars} XYZ }
    update ; for {set i 0} {$i < 12 && ![regexp {\.endsXYZ"} [.dialog.textinput get 1.0 end]]} {incr i} { update ; after 50 }
    lappend ::o [regexp {\.endsXYZ"} [.dialog.textinput get 1.0 end]]
    press .dialog.f1.b1 ; set ::stage 2
  }
  # (the form's OK returns before the key's own command has gone on and taken the text: that
  #  command is over when the busy mark it took reads 0 again)
  lappend steps {$::stage == 2 && ![winfo exists .dialog] && [xschem get semaphore] == 0} {
    update ; lappend ::o [regexp {\.endsXYZ"} [xschem get schsymbolprop]] [xschem get modified] [regexp XYZ [rbin [file join $::fx sa.sym]]]
    sheet_empty_click
    set ::stage 3 ; if {$::REAL} { rk k:Control_L+s w:300 } else { xschem save } ; update
  }
  lappend steps {$::stage == 3 && ([regexp XYZ [rbin [file join $::fx sa.sym]]] || [asked sv 30])} {
    lappend ::o [regexp {\.endsXYZ"} [rbin [file join $::fx sa.sym]]] [xschem get modified]
    if {$::how eq {symstanding}} {
      # (the editor for reading still stands, as it came: {it is there; it has an OK; its text's state}; then its Close)
      set st ? ; catch {set st [.editdata.text cget -state]}
      lappend ::o [list [winfo exists .editdata] [winfo exists .editdata.buttons.ok] $st]
      set ::stage 4 ; catch {press .editdata.buttons.cancel}
    } else { set ::fin 1 }
  }
  if {$::how eq {symstanding}} { lappend steps {$::stage == 4 && ![winfo exists .editdata]} { set ::fin 1 } }
} else {
  if {$::how eq {standing}} {
    # THE EDITOR STANDING FIRST: the Hierarchy window's `Sch` of the block, and under the
    # editor that comes a click on the instance and the key q (the sheet's window is busy
    # under the editor: nothing is selected and no form comes); then its Close
    lappend steps {1} { ciw_type traversal }
    lappend steps {[winfo exists .trav] && [row_button .trav sc Sch] ne {} && [winfo ismapped [row_button .trav sc Sch]]} { wm geometry .trav +10+600 ; update ; press [row_button .trav sc Sch] }
    lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} {
      wm geometry .editdata +[expr {max(0, min(830, [winfo screenwidth .] - [winfo width .editdata] - 30))}]+20 ; update
      sheet_click 300 -10 ; lappend ::o [xschem get lastsel]
      if {$::REAL} { rk k:q w:400 } ; update
      lappend ::o [winfo exists .dialog]
      press .editdata.buttons.cancel ; set ::stage 0.5
    }
  }
  lappend steps [expr {$::how eq {standing} ? {$::stage == 0.5 && ![winfo exists .editdata] && $::ed_open == 0 && [xschem get semaphore] == 0} : {1}}] {
    sheet_click 300 -10 ; lappend ::o [xschem get lastsel]
    set ::stage 1 ; if {$::REAL} { rk k:q w:300 } else { after 0 {xschem edit_prop} } ; update
  }
  lappend steps {$::stage == 1 && [winfo exists .dialog] && [form_line spice_sym_def] ne {} && [winfo ismapped [form_line spice_sym_def]]} {
    set e [form_line spice_sym_def]
    lappend ::o [wm title .dialog] [regexp {\.subckt own} [$e get]]
    press $e
    if {$::REAL} { rk k:End t:XYZ w:150 } else { $e insert end XYZ }
    update ; for {set i 0} {$i < 12 && ![regexp {XYZ$} [$e get]]} {incr i} { update ; after 50 }
    lappend ::o [regexp {XYZ$} [$e get]]
    press .dialog.fb.ok ; set ::stage 2
  }
  lappend steps {$::stage == 2 && ![winfo exists .dialog]} {
    update ; lappend ::o [regexp {\.endsXYZ$} [xschem getprop instance x7 spice_sym_def]] [xschem get modified] [lindex [disk] 0] ; set ::fin 1
  }
}
lappend steps {$::fin} {
  sweep ; update
  rep [list road $::o $::g]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}
  set R1 [child r1 gui [string map [list @HOW@ symbol] $rbody]]
  check "R1-2383 THE ROAD THE SYMBOL'S SENTENCE NAMES, FOLLOWED BY HAND (`Sym` in the block's row; a click on an empty place of the symbol's sheet and the key q; letters typed into the form's `spice_sym_def`; OK; Ctrl-s): the form comes and holds the text, the edit is in the symbol after OK and in its file after the save ({status; {{objects selected after the click; the form's title; it holds spice_sym_def; the letters are in the form; in the symbol after OK; the unsaved mark then; the file holds them before the save; the file holds them after Ctrl-s; the unsaved mark then}; what the steps met}})" \
    [list [lindex $R1 0] [lrange [line_of $R1 road] 1 end]] [list 0 [list {0 {Text input} 1 1 1 1 0 1 0} {}]]
  set R4 [child r4 gui [string map [list @HOW@ symstanding] $rbody]]
  check "R4-2383 THE SYMBOL'S SENTENCE FOLLOWED WITH THE EDITOR STANDING (the Hierarchy window's `Sch` of the block: the editor for reading comes and is left standing; then `Sym` in the block's row, a click on an empty place of the symbol's sheet and the key q, letters, OK, Ctrl-s): every step works under the standing editor (the symbol's tab is not busy), the symbol's file is written, and the editor still stands as it came ({status; {{objects selected after the click; the form's title; it holds spice_sym_def; the letters are in the form; in the symbol after OK; the unsaved mark then; the file holds them before the save; the file holds them after Ctrl-s; the unsaved mark then; the editor: {it is there; it has an OK; whether its text takes typing}}; what the steps met}})" \
    [list [lindex $R4 0] [lrange [line_of $R4 road] 1 end]] [list 0 [list {0 {Text input} 1 1 1 1 0 1 0 {1 0 disabled}} {}]]
  set R3 [child r3 gui [string map [list @HOW@ standing] $rbody]]
  check "R3-2383 THE INSTANCE'S SENTENCE FOLLOWED WITH THE EDITOR STANDING FIRST (the Hierarchy window's `Sch` of the block; under the editor a click on the instance and the key q: nothing is selected and no form comes, the sheet's window is busy, a control; then Close, the first step the sentence names; the click and q again): the form comes with the line `spice_sym_def`, and the edit is in the instance ({status; {{objects selected and a form there, with the editor standing; objects selected after Close and the click; the form's title; its line holds the text; the letters are in the line; in the instance after OK; the unsaved mark; the files that differ on the disk}; what the steps met}})" \
    [list [lindex $R3 0] [lrange [line_of $R3 road] 1 end]] [list 0 [list {0 0 1 {Edit Properties} 1 1 1 1 {}} {}]]
  set R2 [child r2 gui [string map [list @HOW@ instance] $rbody]]
  check "R2-2383 THE ROAD THE INSTANCE'S SENTENCE NAMES, FOLLOWED BY HAND (a click on the instance and the key q; letters typed at the end of the form's line `spice_sym_def`; OK): the form comes with that line, and the edit is in the instance and marks the sheet unsaved; no file is written ({status; {{objects selected after the click; the form's title; its line holds the text; the letters are in the line; in the instance after OK; the unsaved mark; the files that differ on the disk}; what the steps met}})" \
    [list [lindex $R2 0] [lrange [line_of $R2 road] 1 end]] [list 0 [list {1 {Edit Properties} 1 1 1 1 {}} {}]]

  ## C: CONTROLS. The Cellview window's editor (`how` cellview) and the editor of a line typed
  ## in the Command window (`how` typed) take an edit as they did.
  set cbody {
set ::how {@HOW@}
xschem zoom_full ; update
set ::stage 0 ; set ::fin 0
set steps {}
if {$::how eq {cellview}} {
  lappend steps {1} { ciw_type cellview }
  lappend steps {[winfo exists .cv] && [row_button .cv sa Sch] ne {} && [winfo ismapped [row_button .cv sa Sch]]} { wm geometry .cv +10+10 ; update ; set ::n_save 0 ; press [row_button .cv sa Sch] }
} else {
  lappend steps {1} { set ::n_save 0 ; ciw_type {editdata abc} }
}
lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} {
  wm geometry .editdata +830+20 ; update
  set ::is [editor_is] ; set ::typed [type_at .editdata.text typedbyhand] ; set ::stage 1
}
lappend steps {$::stage == 1} { if {[winfo exists .editdata.buttons.ok]} { press .editdata.buttons.ok } else { press .editdata.buttons.cancel } }
lappend steps {![winfo exists .editdata] && $::ed_open == 0} { set ::fin 1 }
lappend steps {$::fin} {
  sweep ; update
  rep [list ctl $::is $::typed [regexp typedbyhand [rbin [file join $::fx sa.sym]]] $::n_save [lindex [disk] 0] $::g]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}
  set CWHAT "{status; {the editor: {its title; it has an OK; the word on the button that leaves it; whether its text takes typing; a sentence in it}; letters typed into it are in its text; the block's symbol file holds them after OK; times anything was saved; the files that differ on the disk; what the steps met}}"
  set C1 [child c1 gui [string map [list @HOW@ cellview] $cbody]]
  check "C1-2383 A CONTROL: THE CELLVIEW WINDOW'S `Sch` opens the editor as it did (OK and Cancel, a text that takes typing, no sentence), and letters typed into it and confirmed by OK are saved into the block's symbol file, once ($CWHAT)" \
    [list [lindex $C1 0] [lrange [line_of $C1 ctl] 1 end]] \
    [list 0 [list [list {Symbol spice_sym_def attribute: colib/sa.sym} 1 Cancel normal {}] 1 1 1 sa.sym {}]]
  set C2 [child c2 gui [string map [list @HOW@ typed] $cbody]]
  check "C2-2383 A CONTROL: `editdata abc` TYPED IN THE COMMAND WINDOW opens the editor as it did, and it takes typing ($CWHAT)" \
    [list [lindex $C2 0] [lrange [line_of $C2 ctl] 1 end]] \
    [list 0 [list [list {Edit data} 1 Cancel normal {}] 1 0 0 {} {}]]

  if {[lindex [line_of $H1 real] 1] ne {1}} { puts "note: this display takes no real clicks and keys (tests/headless/real_keys.py): the buttons were pressed and the letters offered by Tk's own events" }
  foreach {tag r} [list h1 $H1 h2 $H2 h3 $H3 h4 $H4 h5 $H5 h6 $H6 h8 $H8 h9 $H9 r1 $R1 r2 $R2 r3 $R3 c1 $C1 c2 $C2] {
    if {[llength [lindex [line_of $r real] 2]]} { puts "note: $tag: [lindex [line_of $r real] 2] (made by Tk's own events there)" }
  }
} err]} {
  check "the rows of the display ran to their end" $err {}
}

# nothing of this suite is left behind
set left {}
foreach tag $::children {
  foreach p [glob -nocomplain -directory [file join $S $tag tmp] *] { lappend left $p }
  foreach p [glob -nocomplain -directory [file join $S $tag fx] *.autosave* .*.autosave* *~.sch *~.sym] { lappend left $p }
  foreach f $FXFILES {
    if {$tag in {c1 r1 r4} && $f eq {sa.sym}} continue   ;# a control's own edit, saved by its OK or by its Save (the row reads the file)
    if {[rbin [file join $S $tag fx $f]] ne [rbin [file join $FX $f]]} { lappend left "$tag: $f is not what this suite wrote" }
  }
}
check "Z-2383 nothing is left behind: no undo folder of a second xschem, no autosave file beside a fixture's sheets, and every second xschem's copy of the fixture is what this suite wrote (but the symbol file a control saved its edit into)" $left {}
if {!$::home_is_test} {
  puts "skip: Y-2383 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "Y-2383 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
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
