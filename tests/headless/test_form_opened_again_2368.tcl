## test_form_opened_again_2368.tcl -- issue 2368: a form asked for again while its window
## stands is brought to the front, and nothing else happens.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_form_opened_again_2368
##
## WHAT A DESIGNER MET. The Cellview window (`cellview` typed at the prompt) shows a button
## `Sch` beside every block. For a block whose symbol carries its own subcircuit text
## (`spice_sym_def`) the button opens an editor on that text. Pressed again while the editor
## stood: an error box, and after the editor was closed the sheet answered no click for the
## rest of the session (Ctrl-a still acted). Pressed on ANOTHER such block and the editor
## then left by Cancel: the first block's symbol file was written with the other block's
## text. The same button of the Hierarchy window (`traversal`): the same. Simulation > `Utile
## Stimuli Editor (GUI)` picked again while its window stood: an error box, and the entry's
## command in the session log as a failed line whose second line was live. A window that
## had been minimized stayed minimized when it was asked for again. And the `Sch` of another
## block, pressed under the editor of the first, said nothing of the text the editor shows.
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display
## (or with none), started under `timeout`, with a session log of its own. The fixture is
## this suite's (a scratch folder). The buttons are pressed by real clicks where the display
## takes them (tests/headless/real_keys.py), else by Tk's own press and release.
##
## E  the Cellview window's `Sch`: once (a control), again on the same block, again on
##    another block; the Hierarchy window's `Sch` again; the editor asked for by a typed
##    line; and what is said: one sentence where another text was asked for, nothing where
##    the same text was; a second editor in one session; the same block asked for again
##    after a line was typed into its editor; the titles the Hierarchy window gives
## U  Simulation > `Utile Stimuli Editor (GUI)` picked again; the call that waits, asked
##    while the window stands
## M  a window that was minimized and is asked for again is brought back: the editor, the
##    stimuli window
## T  a line typed into the editor, the editor left by Cancel, by Escape, by its window's
##    close: nothing is saved
## V  the editor answers with its own text: another form answered while the editor stands
##    and the editor then left by Cancel, and by its window's close; the editor's OK after
##    an edit (a control); the library paths' form, which closes an editor that stands and
##    opens its own while the first call still waits
## N  (every arm) where no display is, neither form's first line raises an error of its
##    own; the busy mark there, as it stands
## H  this suite leaves the test home and the X pointer as it found them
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
set repo [file normalize [file join $here .. ..]]
set S [test_scratch form_opened_again_2368]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2368_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2368_WHY)] || $::env(A2368_WHY) eq {}} { return }
  set f [open $::env(A2368_WHY) a] ; puts $f $s ; close $f
}

## THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM. Every second xschem has a home of
## its own inside its own folder, and puts the pointer back where it met it. The listing is
## taken of a TEST home only; two top-level names are a whole regression's own (its display
## lane writes them while a suite runs) and are left out.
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
# subcircuit text, and its own library list (the wire is the file's: a sheet with an edit
# is asked about at the netlist the Cellview window makes)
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
# (a second sheet for the Hierarchy window's other title: a block whose symbol carries no
#  subcircuit text and whose instance carries its own)
wfile [file join $FX sc.sym] [string map [list "spice_sym_def=\".subckt sc A B\nRsc A B 1k\n.ends\"" {}] [symtext sc]]
wfile [file join $FX tc.sch] "$head\nN 0 50 100 50 {lab=w}\nC {colib/sc.sym} 300 0 0 0 {name=x7 schematic=own.sch spice_sym_def=\".subckt own A B\nRown A B 2k\n.ends\"}"
set FXFILES {sa.sym sb.sym tb.sch sc.sym tc.sch}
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
  # a copy of the fixture of its own: what one second xschem writes there the next does not meet
  set fx [file join $dir fx] ; file mkdir $fx
  foreach f $::FXFILES { file copy [file join $::FX $f] [file join $fx $f] }
  wfile [file join $fx library.defs] "DEFINE colib $fx"
  set pre [string map [list @DIR@ $dir @FX@ $fx @RK@ [file join $::here real_keys.py] @S@ $::S] {
set d {@DIR@} ; set fx {@FX@} ; set RK {@RK@} ; set S {@S@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc ::store_geom {args} {}
proc cut {s} { return [string map [list $::fx/ {<fx>/} $::d/ {<d>/} $::S/ {<s>/}] $s] }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc leave {} {
  catch { foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } } }
  catch { xschem set_modify 0 }
  exit 0
}
proc log_since {n0} {
  set o {}
  set f [open [xschem get actionlog_filename] r] ; seek $f $n0 ; set new [read $f] ; close $f
  foreach l [split $new \n] { if {[string trim $l] ne {} && [string index [string trim $l] 0] ne {#} || [string match {# declined*} [string trim $l]] || [string match {# failed*} [string trim $l]]} { lappend o [cut [string trim $l]] } }
  return $o
}
proc log_size {} { return [file size [xschem get actionlog_filename]] }
# the fixture's two symbol files, as they are on disk
proc symfiles {} { return [list [zlib crc32 [rbin [file join $::fx sa.sym]]] [zlib crc32 [rbin [file join $::fx sb.sym]]]] }
# {the two files are as they were at `f0`; the subcircuit each of them names}
proc symsay {f0} {
  set o {} ; foreach c {sa sb} { set n ? ; regexp {\.subckt (\w+)} [rbin [file join $::fx $c.sym]] -> n ; lappend o $n }
  return [list [expr {[symfiles] eq $f0}] $o]
}
if {[info commands winfo] ne {}} {
  proc ::ask_save {args} { return no }
  proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
  proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; return $r }
  # (A2368_NOREAL=1 in the environment: no real click is tried)
  set ::REAL [expr {[rk_ok] && !([info exists ::env(A2368_NOREAL)] && $::env(A2368_NOREAL) ne {})}] ; set ::ptr_met [winfo pointerxy .]
  # what a door asks to be brought to the front (this script's own raise goes past the list)
  set ::raised {} ; rename ::raise ::raise_child ; proc ::raise {args} { lappend ::raised $args ; ::raise_child {*}$args }
  # how often each form was asked for, and what a call made while its window stands does
  # with the keyboard: the calls of `focus` and `grab` made inside that call, and no other
  # (::ed_open: the calls of the editor that have not returned yet. A press is taken inside
  # this script's own `update`, so a window that is gone does not say that its call is over)
  set ::n_ed 0 ; set ::n_ut 0 ; set ::inside 0 ; set ::kb {} ; set ::ed_open 0
  trace add execution editdata enter {::apply {{args} { incr ::ed_open ; if {[incr ::n_ed] >= 2} { set ::inside 1 } }}}
  trace add execution editdata leave {::apply {{args} { incr ::ed_open -1 ; set ::inside 0 }}}
  trace add execution inutile enter {::apply {{args} { if {[incr ::n_ut] >= 2} { set ::inside 1 } }}}
  trace add execution inutile leave {::apply {{args} { set ::inside 0 }}}
  foreach c {focus grab} {
    rename ::$c ::${c}_child
    proc ::$c {args} [string map [list @C@ $c] { if {$::inside} { lappend ::kb [list @C@ {*}$args] } ; return [uplevel 1 [list ::@C@_child {*}$args]] }]
  }
  # A PRESS OF THE FIRST MOUSE BUTTON ON A WIDGET, as a hand makes it: the pointer to the
  # widget's middle, the button down and up. The widget is under that place first (a window
  # of this xschem that lies over it is put behind, as a hand moves a window aside). A real
  # click that does not reach the widget within its bound (a window of another program lies
  # there) is named in ::notes and made by Tk's own press and release.
  set ::notes {}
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
  # the pointer back where this xschem met it
  proc pointer_back {} { if {$::REAL} { rk m:[lindex $::ptr_met 0],[lindex $::ptr_met 1] w:80 ; update } }
  # a click on the sheet's wire and Ctrl-a, as the drawing area gets them: {objects the
  # click selected; objects the key selected}
  proc sheet_answers {} {
    set z [xschem get zoom] ; set sx [expr {int(round((50 + [xschem get xorigin]) / $z))}] ; set sy [expr {int(round((50 + [xschem get yorigin]) / $z))}]
    xschem unselect_all ; update
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0 ; xschem callback .drw 5 $sx $sy 0 1 0 256 ; update
    set c [xschem get lastsel]
    xschem unselect_all ; update
    xschem callback .drw 2 $sx $sy 97 0 0 4 ; update
    set k [xschem get lastsel]
    xschem unselect_all ; update
    return [list $c $k]
  }
  # a window closed as its corner closes it
  proc closew {w} { set h [wm protocol $w WM_DELETE_WINDOW] ; if {$h ne {}} { catch {uplevel #0 $h} } else { catch {destroy $w} } }
  # how often the sheet or a symbol was saved
  set ::n_save 0 ; trace add execution xschem enter {::apply {{cmd op} { if {[lindex $cmd 1] eq {save}} { incr ::n_save } }}}
  # the window manager that is live ({?} where none answers)
  proc wm_name {} {
    if {[catch {exec xprop -root _NET_SUPPORTING_WM_CHECK 2>/dev/null} r] || ![regexp {(0x[0-9a-fA-F]+)} $r -> id]} { return ? }
    if {[catch {exec xprop -id $id _NET_WM_NAME 2>/dev/null} r] || ![regexp {= "(.*)"} $r -> n]} { return ? }
    return $n
  }
  # real keys, to the widget that holds the keyboard: a chord, a text
  proc key {spec} { if {$::REAL} { rk k:$spec w:120 } ; update }
  proc typed {text} { if {$::REAL} { rk t:$text w:150 } ; update }
  # A LINE TYPED INTO A TEXT WIDGET AS A HAND TYPES IT: a click into it, then the keys. Where
  # the keys do not arrive (no real keys on this display) the line is put in by Tk, and named.
  proc type_into {w text} {
    set t0 [$w get 1.0 end]
    press $w ; typed $text
    for {set i 0} {$i < 30 && [$w get 1.0 end] eq $t0} {incr i} { update ; after 50 }
    if {[$w get 1.0 end] eq $t0} { lappend ::notes [list no-real-keys-reached $w] ; $w insert end $text ; update }
  }
  # A WINDOW LEFT BY THE KEY Escape AND BY THE WINDOW MANAGER'S CLOSE, as a hand does it: the
  # keyboard is in the window (a line was typed into it), a real Escape or Alt+F4. Where the
  # keyboard is elsewhere or the window still stands after that: by Tk's own event or the
  # window's own handler, and named.
  proc leave_by {top how} {
    if {$::REAL && [string match $top* [focus]]} {
      key [expr {$how eq {escape} ? {Escape} : {Alt_L+F4}}]
      for {set i 0} {$i < 30 && [winfo exists $top]} {incr i} { update ; after 50 }
    }
    if {![winfo exists $top]} { return }
    lappend ::notes [list no-real-$how $top]
    if {$how eq {escape}} { event generate $top <Escape> } else { closew $top }
  }
  # A PICK OF A MENU BAR'S ENTRY AS A HAND MAKES IT: a click on the bar's word, a click on
  # the entry of the menu that comes. Where the bar is covered, the menu does not come or
  # no real click is to be had: the entry's own invoke from a timer, and named.
  proc menubar_win {} {
    if {[winfo exists .#menubar]} { return .#menubar }
    foreach w [winfo children .] { if {[winfo class $w] eq {Menu} && ![catch {$w cget -type} t] && $t eq {menubar}} { return $w } }
    return {}
  }
  proc posted {name} {
    set c [list .#menubar.#menubar#$name .menubar.$name]
    set mb [menubar_win] ; if {$mb ne {}} { foreach w [winfo children $mb] { if {[string match *#$name $w]} { lappend c $w } } }
    foreach m $c { if {[winfo exists $m] && [winfo ismapped $m]} { return $m } }
    return {}
  }
  proc menu_pick {name label} {
    set mb [menubar_win] ; set i -1
    if {$::REAL && $mb ne {}} {
      set last [$mb index end]
      for {set k 0} {$k <= $last} {incr k} { if {![catch {$mb entrycget $k -menu} m] && [string match *$name $m]} { set i $k ; break } }
    }
    if {$i >= 0} {
      set x [expr {[winfo rootx $mb] + [$mb xposition $i] + 14}] ; set y [expr {[winfo rooty $mb] + [$mb yposition $i] + 9}]
      for {set k 0} {$k < 20 && [winfo containing $x $y] ne $mb} {incr k} { ::raise_child . ; update ; after 50 }
      if {[winfo containing $x $y] eq $mb} {
        rk m:$x,$y w:120 b:1 w:200 ; update
        for {set k 0} {$k < 20 && [posted $name] eq {}} {incr k} { update ; after 50 }
        set m [posted $name]
        if {$m ne {}} {
          set j [$m index $label]
          rk m:[expr {[winfo rootx $m] + 40}],[expr {[winfo rooty $m] + [$m yposition $j] + 9}] w:150 b:1 w:150 ; update
          for {set k 0} {$k < 20 && [posted $name] ne {}} {incr k} { update ; after 50 }
          if {[posted $name] eq {}} { return real }
        }
        rk k:Escape w:100 ; update
      }
    }
    lappend ::notes [list no-real-pick $name $label]
    after 0 [list .menubar.$name invoke [.menubar.$name index $label]]
    return invoke
  }
  # what the Command window gained from line `from` on of the editor's sentence, and the
  # status line of the sheet's window
  proc ciw_mark {} { set n 1 ; catch {set n [lindex [split [.ciw.l.t index {end - 1 chars}] .] 0]} ; return $n }
  proc ciw_since {from} {
    set t {} ; catch {set t [.ciw.l.t get $from.0 end]} ; set o {}
    foreach l [split $t \n] { if {[string match {The editor is still open on*} $l]} { lappend o $l } }
    return $o
  }
  proc sline {} { set t {} ; catch {set t [[xschem get top_path].statusbar.1 cget -text]} ; return $t }
  # what was said since a place in the Command window: {the sentence's lines there; the
  # status line's words where they are the short form, else nothing}
  proc said_since {c0} { set st [sline] ; if {![string match {Close the editor*} $st]} { set st {} } ; return [list [ciw_since $c0] $st] }
  # the windows of a form's name that stand
  proc forms {pat} { set o {} ; foreach w [winfo children .] { if {[string match $pat $w] && [winfo toplevel $w] eq $w} { lappend o $w } } ; return [lsort $o] }
  # Tk's own error box: its sentence ({} where none stands), answered by its OK
  proc errbox {} {
    foreach w [winfo children .] {
      if {[winfo toplevel $w] eq $w && [winfo class $w] ne {Menu} && $w ni $::tops0 && $w ni {.cv .trav .editdata .inutile .bgerrorDialog}} { lappend ::g [list a-window-nobody-expects $w] }
    }
    if {![winfo exists .bgerrorDialog]} { return {} }
    set t {} ; catch {set t [.bgerrorDialog.msg cget -text]}
    catch {.bgerrorDialog.ok invoke} ; update
    return [string range $t 0 90]
  }
  # the `Sch` button of a block's row in the Cellview or the Hierarchy window
  proc sch_button {top cell} {
    set q [list $top]
    while {[llength $q]} {
      set c [lindex $q 0] ; set q [lrange $q 1 end]
      foreach k [winfo children $c] {
        lappend q $k
        if {[winfo class $k] eq {Label} && [string match *$cell.sym [$k cget -text]]} {
          foreach b [winfo children [winfo parent $k]] { if {[winfo class $b] eq {Button} && [$b cget -text] eq {Sch}} { return $b } }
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
  # (the next step is armed before a step's body runs, so that the steps go on from inside a
  #  form's wait; a body that itself runs the event loop can therefore be overtaken by a
  #  next step whose condition already holds: the step that reports waits for the value the
  #  body before it leaves, `::after`, instead of taking the condition `1`)
  # STEPS, EACH TAKEN WHEN ITS CONDITION HOLDS (asked every tenth of a second, with a bound):
  # a press that opens a form waits inside its own handler, so the step after it is started
  # before the step's own body runs. A condition that never holds ends the run at its last
  # step, and is named in ::g.
  set ::g {}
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
  # (a child's steps as they are taken, in <its folder>/progress.txt; the windows that stand)
  proc prog {t} { set f [open [file join $::d progress.txt] a] ; puts $f $t ; close $f }
  proc standing {} { set o {} ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && [winfo class $w] ne {Menu} && [winfo ismapped $w]} { lappend o [list $w [string range [wm title $w] 0 40]] } } ; return $o }
  # true once the count has been asked `n` times (a bounded wait that is no deadline)
  proc asked {name n} { return [expr {[incr ::asked_($name)] > $n}] }
  # whatever of this suite's forms still stands is closed, and named
  proc sweep {} {
    if {[winfo exists .bgerrorDialog]} { lappend ::g [list closed-by-the-sweep .bgerrorDialog] ; catch {.bgerrorDialog.ok invoke} }
    foreach w [winfo children .] {
      if {![winfo exists $w] || [winfo toplevel $w] ne $w || [winfo class $w] eq {Menu} || $w in $::tops0 || $w eq {.bgerrorDialog}} continue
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

## N (every arm): where no display is, the first line of each form raises nothing of its own
set r [child n1 nogui {
set m0 [xschem get semaphore]
set r1 [catch {editdata abc} e1] ; set m1 [xschem get semaphore]
set r2 [catch {inutile [file join $d none.stimuli]} e2] ; set m2 [xschem get semaphore]
set r3 [catch {inutile [file join $d none.stimuli] wait} e3] ; set m3 [xschem get semaphore]
rep [list nodisplay $r1 $e1 $r2 $e2]
rep [list nodisplay_mark $m0 $m1 $m2 $r3 $m3]
leave
}]
check "N1-2368 WHERE NO DISPLAY IS each form raises as before, at the making of its window, and not at the question whether its window stands ({status; {the editor: raised, its words; the stimuli editor: raised, its words}})" \
  [list [lindex $r 0] [lrange [line_of $r nodisplay] 1 end]] \
  [list 0 [list 1 {invalid command name "toplevel"} 1 {invalid command name "toplevel"}]]
# (a limit as it stands, so that the sentence of the issue file that states it is read
#  against the tree: a call that takes the busy mark and then cannot make its window leaves
#  the mark. The row turns when that is cured, and the sentence is rewritten with it.)
check "N2-2368 WHERE NO DISPLAY IS, THE LIMIT AS IT STANDS: a call that takes the busy mark and cannot make its window leaves it; the stimuli editor asked without `wait` takes none ({the mark at the start; after `editdata abc`; after `inutile <file>`; `inutile <file> wait`: raised, the mark after})" \
  [lrange [line_of $r nodisplay_mark] 1 end] {0 1 1 1 2}

if {!$GUI} {
  puts "skip: E-2368 and U-2368 need a display (the forms are windows): run tests/headless/run_suites.sh test_form_opened_again_2368"
} elseif {[catch {
  ## E: the `Sch` button of a block's row. `opener` is the line typed at the prompt, `top` the
  ## window it brings, `again` the block whose button is pressed while the editor stands
  ## (`typed`: no button, the editor is asked for by a line typed in the Command window).
  set ebody {
set ::opener {@OPENER@} ; set ::top {@TOP@} ; set ::again {@AGAIN@} ; set ::control @CONTROL@
xschem zoom_full ; update
set ::a0 [sheet_answers] ; set ::m0 [xschem get semaphore] ; set ::f0 [symfiles]
set ::ctl {} ; set ::box {} ; set ::r {} ; set ::lines {} ; set ::after {} ; set ::said {}
set steps {}
lappend steps {1} { ciw_type $::opener }
lappend steps {[winfo exists $::top] && [sch_button $::top sa] ne {} && [winfo ismapped [sch_button $::top sa]]} { wm geometry $::top +10+10 ; update }
if {$::control} {
  # a control: ONE editor opened and left by its Cancel
  lappend steps {1} { press [sch_button $::top sa] }
  lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} { wm geometry .editdata +830+20 ; update ; press .editdata.buttons.cancel }
  lappend steps {![winfo exists .editdata] && $::n_ed == 1 && $::ed_open == 0} { set ::ctl [list [xschem get semaphore] [sheet_answers]] ; set ::n_ed 0 }
}
lappend steps {1} { set ::n0 [log_size] ; press [sch_button $::top sa] }
lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} {
  wm geometry .editdata +830+20 ; update
  set ::title0 [wm title .editdata] ; set ::text0 [.editdata.text get 1.0 {end - 1 chars}]
  set ::raised {} ; set ::kb {} ; set ::c0 [ciw_mark] ; catch {xschem statusmsg { }}
  if {$::again eq {typed}} { ciw_type {editdata abc} } else { press [sch_button $::top $::again] }
  set ::said [said_since $::c0]
}
# the second press has been taken; the error box, where one comes, is given a moment
lappend steps {$::n_ed >= 2 && ([winfo exists .bgerrorDialog] || [asked box 6])} { set ::box [errbox] }
lappend steps {![winfo exists .bgerrorDialog]} {
  set ::r [list [forms .editdata*] [lsearch -all -inline $::raised .editdata] $::kb [grab current] \
           [expr {[wm title .editdata] eq $::title0 && [.editdata.text get 1.0 {end - 1 chars}] eq $::text0}]]
  press .editdata.buttons.cancel
}
lappend steps {![winfo exists .editdata] && $::ed_open == 0} { set ::lines [log_since $::n0] ; set ::after [list [xschem get semaphore] [sheet_answers]] }
lappend steps {[llength $::after]} {
  sweep ; update
  rep [list door $::a0 $::m0 $::ctl $::box $::r $::after [symsay $::f0] $::lines $::said $::g]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}
  proc door {tag opener top again control} {
    return [child $tag gui [string map [list @OPENER@ $opener @TOP@ $top @AGAIN@ $again @CONTROL@ $control] $::ebody]]
  }
  proc door_got {r} { return [list [lindex $r 0] [lrange [line_of $r door] 1 end]] }
  set WHAT "{status; {a click and Ctrl-a on the sheet before; the busy mark before; the control: the mark and the sheet after ONE editor opened and left; the error box; {the editors that stand; brought to the front; what the second call did with the keyboard; a grab; the editor shows what it showed}; after the editor is left by its Cancel: {the mark; a click and Ctrl-a}; {the two symbol files are as they were; the subcircuit each names}; the lines the presses left in the session log; what was said at the second ask: {the sentence's lines in the Command window; the status line's words where they are its short form}; what the steps met}}"
  set E1 [door e1 cellview .cv sa 1]
  check "E-2368-1 THE CELLVIEW WINDOW'S `Sch` PRESSED AGAIN ON THE SAME BLOCK WHILE ITS EDITOR STANDS: no error box, the one editor stands as it was and is brought to the front, the call moves no keyboard and grabs nothing; after the editor is left the busy mark reads 0, a click selects the wire and Ctrl-a selects the three objects, as after one editor opened and left; no file is written, the presses leave no line in the log and nothing is said (the text asked for is the text the editor shows) ($WHAT)" \
    [door_got $E1] [list 0 [list {1 3} 0 {0 {1 3}} {} {.editdata .editdata {} {} 1} {0 {1 3}} {1 {sa sb}} {} {{} {}} {}]]
  set SENT {The editor is still open on `Symbol spice_sym_def attribute: colib/sa.sym` and shows that text, not the one asked for now: close it with OK or Cancel, then ask again.}
  set SHORT {Close the editor with OK or Cancel, then ask again: it is still open on `Symbol spice_sym_def attribute: colib/sa.sym`}
  set E2 [door e2 cellview .cv sb 0]
  check "E-2368-2 THE `Sch` OF ANOTHER BLOCK PRESSED WHILE THE EDITOR OF THE FIRST STANDS, THE EDITOR THEN LEFT BY ITS Cancel: the editor of the first block stands as it was, and neither block's symbol file is written (the first block's file took the other block's text); ONE sentence in the Command window says which editor is open and how to go on, its short form is in the status line, and the log holds no line of it ($WHAT)" \
    [door_got $E2] [list 0 [list {1 3} 0 {} {} {.editdata .editdata {} {} 1} {0 {1 3}} {1 {sa sb}} {} [list [list $SENT] $SHORT] {}]]
  set E3 [door e3 traversal .trav sa 0]
  check "E-2368-3 THE HIERARCHY WINDOW'S `Sch` PRESSED AGAIN WHILE ITS EDITOR STANDS: the same ($WHAT)" \
    [door_got $E3] [list 0 [list {1 3} 0 {} {} {.editdata .editdata {} {} 1} {0 {1 3}} {1 {sa sb}} {} {{} {}} {}]]
  set E4 [door e4 cellview .cv typed 0]
  check "E-2368-4 `editdata abc` TYPED IN THE COMMAND WINDOW WHILE THE EDITOR OF A BLOCK STANDS: the same, the typed line is written as the comment of a line that did nothing, and the sentence is said once (another text than the editor shows) ($WHAT)" \
    [door_got $E4] [list 0 [list {1 3} 0 {} {} {.editdata .editdata {} {} 1} {0 {1 3}} {1 {sa sb}} [list {# declined: editdata abc}] [list [list $SENT] $SHORT] {}]]

  ## E-5: A SECOND EDITOR IN ONE SESSION. The editor of block sa opened and left, the editor
  ## of block sb opened; the `Sch` of sb again (the text it shows: nothing is said), then
  ## the `Sch` of sa (another text: the sentence names the editor of sb).
  set E5 [child e5 gui {
xschem zoom_full ; update
# (::n1: the count of the editor's calls when the `Sch` was pressed; out of reach until a
#  step sets it, so that the step that waits for the next call cannot be taken before)
set ::a0 [sheet_answers] ; set ::f0 [symfiles] ; set ::o {} ; set ::after {} ; set ::n1 1000000
set steps {}
lappend steps {1} { ciw_type cellview }
lappend steps {[winfo exists .cv] && [sch_button .cv sa] ne {} && [winfo ismapped [sch_button .cv sa]]} { wm geometry .cv +10+10 ; update ; press [sch_button .cv sa] }
lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} { wm geometry .editdata +830+20 ; update ; lappend ::o [wm title .editdata] ; press .editdata.buttons.cancel }
lappend steps {![winfo exists .editdata] && $::ed_open == 0} { press [sch_button .cv sb] }
lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel] && $::n_ed == 2} {
  wm geometry .editdata +830+20 ; update ; lappend ::o [wm title .editdata]
  set ::c0 [ciw_mark] ; catch {xschem statusmsg { }} ; set ::n1 $::n_ed
  press [sch_button .cv sb]
}
lappend steps {$::n_ed > $::n1 && $::ed_open == 1} {
  lappend ::o [said_since $::c0]
  set ::c0 [ciw_mark] ; catch {xschem statusmsg { }} ; set ::n1 $::n_ed
  press [sch_button .cv sa]
}
lappend steps {$::n_ed > $::n1 && $::ed_open == 1} { lappend ::o [said_since $::c0] ; press .editdata.buttons.cancel }
lappend steps {![winfo exists .editdata] && $::ed_open == 0} { set ::after [list [xschem get semaphore] [sheet_answers]] }
lappend steps {[llength $::after]} {
  sweep ; update
  rep [list second {*}$::o $::after [symsay $::f0] $::g]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}]
  set SENTB [string map {colib/sa.sym colib/sb.sym} $SENT] ; set SHORTB [string map {colib/sa.sym colib/sb.sym} $SHORT]
  check "E-2368-5 A SECOND EDITOR IN ONE SESSION (the editor of block sa opened and left, the editor of block sb opened): the `Sch` of sb pressed again says nothing, the `Sch` of sa says the sentence once and names the editor of sb ({status; {the first editor's title; the second editor's title; what was said for the text it shows; what was said for the other text; after the editor is left: {the mark; a click and Ctrl-a}; {the symbol files are as they were; the subcircuit each holds}; what the steps met}})" \
    [list [lindex $E5 0] [lrange [line_of $E5 second] 1 end]] \
    [list 0 [list {Symbol spice_sym_def attribute: colib/sa.sym} {Symbol spice_sym_def attribute: colib/sb.sym} {{} {}} [list [list $SENTB] $SHORTB] {0 {1 3}} {1 {sa sb}} {}]]

  ## E-6: A LINE TYPED INTO THE EDITOR, THEN THE SAME BLOCK ASKED FOR AGAIN. The text asked
  ## for is the text the editor was given: nothing is said, and the typed line stays.
  set E6 [child e6 gui {
xschem zoom_full ; update
set ::a0 [sheet_answers] ; set ::f0 [symfiles] ; set ::o {} ; set ::after {} ; set ::n1 1000000 ; set ::typed_done 0 ; set ::n_save 0
set steps {}
lappend steps {1} { ciw_type cellview }
lappend steps {[winfo exists .cv] && [sch_button .cv sa] ne {} && [winfo ismapped [sch_button .cv sa]]} { wm geometry .cv +10+10 ; update ; press [sch_button .cv sa] }
lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} { wm geometry .editdata +830+20 ; update ; type_into .editdata.text {typed by hand} ; set ::typed_done 1 }
lappend steps {$::typed_done} {
  lappend ::o [regexp {typed by hand} [.editdata.text get 1.0 end]]
  set ::c0 [ciw_mark] ; catch {xschem statusmsg { }} ; set ::n1 $::n_ed
  press [sch_button .cv sa]
}
lappend steps {$::n_ed > $::n1 && $::ed_open == 1} { lappend ::o [said_since $::c0] [regexp {typed by hand} [.editdata.text get 1.0 end]] ; press .editdata.buttons.cancel }
lappend steps {![winfo exists .editdata] && $::ed_open == 0} { set ::after [list [xschem get semaphore] [sheet_answers]] }
lappend steps {[llength $::after]} {
  sweep ; update
  rep [list edited {*}$::o $::after [symsay $::f0] $::n_save $::g]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}]
  check "E-2368-6 A LINE TYPED INTO THE EDITOR OF A BLOCK, THE `Sch` OF THE SAME BLOCK PRESSED AGAIN: nothing is said (the text asked for is the text the editor was given), the typed line is still in the editor, and after Cancel nothing is saved ({status; {the line was typed; what was said; the line is still there; after the editor is left: {the mark; a click and Ctrl-a}; {the symbol files are as they were; the subcircuit each holds}; times anything was saved; what the steps met}})" \
    [list [lindex $E6 0] [lrange [line_of $E6 edited] 1 end]] \
    [list 0 [list 1 {{} {}} 1 {0 {1 3}} {1 {sa sb}} 0 {}]]

  ## E-7: THE TITLES THE HIERARCHY WINDOW GIVES THE EDITOR. Of a block whose symbol carries
  ## the text: the symbol. Of a block whose instance carries its own (the fixture's second
  ## sheet): the instance.
  set E7 [child e7 gui {
xschem zoom_full ; update
set ::o {} ; set ::phase 0
set steps {}
lappend steps {1} { ciw_type traversal }
lappend steps {[winfo exists .trav] && [sch_button .trav sa] ne {} && [winfo ismapped [sch_button .trav sa]]} { wm geometry .trav +10+10 ; update ; press [sch_button .trav sa] }
lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} { wm geometry .editdata +830+20 ; update ; lappend ::o [wm title .editdata] ; press .editdata.buttons.cancel }
lappend steps {![winfo exists .editdata] && $::ed_open == 0} { closew .trav ; update ; xschem load [file join $::fx tc.sch] ; xschem zoom_full ; update ; set ::phase 1 }
lappend steps {$::phase == 1 && ![winfo exists .trav]} { ciw_type traversal }
lappend steps {[winfo exists .trav] && [sch_button .trav sc] ne {} && [winfo ismapped [sch_button .trav sc]]} { wm geometry .trav +10+10 ; update ; press [sch_button .trav sc] }
lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel] && $::n_ed == 2} {
  wm geometry .editdata +830+20 ; update
  lappend ::o [wm title .editdata] [regexp {\.subckt own A B} [.editdata.text get 1.0 end]]
  press .editdata.buttons.cancel
}
lappend steps {![winfo exists .editdata] && $::ed_open == 0} { }
lappend steps {1} {
  sweep ; update
  rep [list titles {*}$::o $::g]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}]
  check "E-2368-7 THE TITLES THE HIERARCHY WINDOW GIVES THE EDITOR: for a block whose symbol carries the subcircuit text the title names the symbol, for a block whose instance carries its own the title names the instance and the editor shows the instance's text ({status; {the title for the symbol's text; the title for the instance's text; the editor shows the instance's text; what the steps met}})" \
    [list [lindex $E7 0] [lrange [line_of $E7 titles] 1 end]] \
    [list 0 [list {Symbol spice_sym_def attribute: colib/sa.sym} {Instance spice_sym_def attribute: x7} 1 {}]]

  ## U: Simulation > `Utile Stimuli Editor (GUI)` picked, and picked again while its window stands
  set U [child u1 gui {
xschem zoom_full ; update
set ::a0 [sheet_answers] ; set ::n0 [log_size] ; set ::box {} ; set ::r {} ; set ::lines {} ; set ::after {} ; set ::waits {}
set ::ui [.menubar.simulation index {Utile Stimuli Editor (GUI)}]
set steps {}
lappend steps {1} { after 0 [list .menubar.simulation invoke $::ui] }
lappend steps {[winfo exists .inutile.buttons.dismiss] && [winfo ismapped .inutile.buttons.dismiss]} {
  wm geometry .inutile +830+20 ; update
  set ::raised {} ; set ::kb {} ; set ::lines1 [log_since $::n0]
  after 0 [list .menubar.simulation invoke $::ui]
}
lappend steps {[llength [log_since $::n0]] > [llength $::lines1] && ([winfo exists .bgerrorDialog] || [asked box 6])} { set ::box [errbox] }
lappend steps {![winfo exists .bgerrorDialog]} {
  set ::r [list [forms .inutile*] [lsearch -all -inline $::raised .inutile] $::kb [grab current]]
  set ::lines [log_since $::n0]
  # the call that waits (no entry of the tree makes it), asked while the window stands
  set m0 [xschem get semaphore] ; set rcw [catch {inutile [file join $::fx stimuli.tb] wait} ew]
  set ::waits [list $m0 $rcw [xschem get semaphore] [forms .inutile*]]
  press .inutile.buttons.dismiss
}
lappend steps {![winfo exists .inutile]} { set ::after [list [xschem get semaphore] [sheet_answers]] }
lappend steps {[llength $::after]} {
  sweep ; update
  rep [list stimuli $::a0 $::box $::r $::after $::lines [llength [glob -nocomplain -directory $::fx stimuli*]] $::g]
  rep [list stimwait {*}$::waits]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}]
  set UCMD {inutile [xschem get current_dirname]/stimuli.[file rootname [file tail [xschem get schname]]]}
  check "U-2368-1 Simulation > `Utile Stimuli Editor (GUI)` PICKED AGAIN WHILE ITS WINDOW STANDS: no error box, the one window stands and is brought to the front, the call moves no keyboard and grabs nothing; the log holds the first pick's line and, for the second, the comment of a door that did nothing, and no live line after it; the sheet answers after the window is left by its Dismiss, and no stimuli file is made ({status; {a click and Ctrl-a on the sheet before; the error box; {the windows that stand; brought to the front; what the second call did with the keyboard; a grab}; after Dismiss: {the mark; a click and Ctrl-a}; the lines the session log gained; stimuli files beside the sheet; what the steps met}})" \
    [list [lindex $U 0] [lrange [line_of $U stimuli] 1 end]] \
    [list 0 [list {1 3} {} {.inutile .inutile {} {}} {0 {1 3}} [list $UCMD "# declined: $UCMD"] 0 {}]]
  check "U-2368-2 `inutile <file> wait` ASKED BY A SCRIPT WHILE THE STIMULI WINDOW STANDS (the call that takes the busy mark and waits; no entry of the tree makes it): the call returns at once, raises nothing, and the mark is as it was ({the mark before; raised; the mark after; the windows that stand})" \
    [lrange [line_of $U stimwait] 1 end] {0 0 0 .inutile}

  ## M: A WINDOW THAT WAS MINIMIZED AND IS ASKED FOR AGAIN IS BROUGHT BACK. The editor (the
  ## Cellview window's `Sch`, pressed again) and the stimuli window (its entry, picked again
  ## on the menu bar). The window is minimized as the window manager's own button asks it
  ## (`wm iconify`); the row needs a window manager, and its line names the one that is live.
  set mbody {
set ::which {@WHICH@} ; set ::w [expr {$::which eq {editor} ? {.editdata} : {.inutile}}]
xschem zoom_full ; update
set ::a0 [sheet_answers] ; set ::r {} ; set ::after {}
set steps {}
if {$::which eq {editor}} {
  lappend steps {1} { ciw_type cellview }
  lappend steps {[winfo exists .cv] && [sch_button .cv sa] ne {} && [winfo ismapped [sch_button .cv sa]]} { wm geometry .cv +10+10 ; update ; press [sch_button .cv sa] }
  lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} { wm geometry .editdata +830+20 ; update ; wm iconify .editdata }
} else {
  lappend steps {1} { menu_pick simulation {Utile Stimuli Editor (GUI)} }
  lappend steps {[winfo exists .inutile.buttons.dismiss] && [winfo ismapped .inutile.buttons.dismiss]} { wm geometry .inutile +830+20 ; update ; wm iconify .inutile }
}
lappend steps {[wm state $::w] eq {iconic} && ![winfo ismapped $::w]} {
  set ::state0 [wm state $::w] ; set ::raised {} ; set ::asks0 [expr {$::n_ed + $::n_ut}]
  if {$::which eq {editor}} { press [sch_button .cv sa] } else { menu_pick simulation {Utile Stimuli Editor (GUI)} }
}
lappend steps {($::n_ed + $::n_ut) > $::asks0 && (([wm state $::w] eq {normal} && [winfo ismapped $::w]) || [asked back 15])} {
  # (brought to the front: yes or no. How often is not this row's: a window that comes
  #  back on the screen may be raised once more by the tree's own helper for forms.)
  set ::r [list $::state0 [expr {$::n_ed + $::n_ut - $::asks0}] [wm state $::w] [winfo ismapped $::w] [expr {[lsearch -exact $::raised $::w] >= 0}]]
  # (this script's own, to go on where the window stayed minimized)
  if {[wm state $::w] ne {normal}} { wm deiconify $::w ; update }
}
lappend steps {[winfo ismapped $::w] && [asked settled 3]} { if {$::which eq {editor}} { press .editdata.buttons.cancel } else { press .inutile.buttons.dismiss } }
lappend steps {![winfo exists $::w] && $::ed_open == 0} { set ::after [list [xschem get semaphore] [sheet_answers]] }
lappend steps {[llength $::after]} {
  sweep ; update
  if {$::r eq {}} { rep [list nowm 1] }
  rep [list min $::a0 $::r $::after $::g]
  rep [list wm [wm_name]]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}
  proc minimized {tag which} { return [child $tag gui [string map [list @WHICH@ $which] $::mbody]] }
  set MWHAT "{status; {a click and Ctrl-a on the sheet before; {the window's state when it was asked for again; times its proc was asked then; its state after; it is on the screen; brought to the front}; after the window is left: {the mark; a click and Ctrl-a}; what the steps met}}"
  set M1 [minimized m1 editor] ; set M2 [minimized m2 stimuli]
  foreach {id r what} [list M-2368-1 $M1 "THE EDITOR, MINIMIZED, ASKED FOR AGAIN BY THE CELLVIEW WINDOW'S `Sch`" M-2368-2 $M2 "THE STIMULI WINDOW, MINIMIZED, ASKED FOR AGAIN BY ITS ENTRY OF THE MENU BAR"] {
    if {[line_of $r nowm] ne {}} {
      puts "skip: $id needs a window manager that minimizes a window (none did here: [lindex [line_of $r wm] 1]); run with AUDIT_WM=openbox"
      continue
    }
    check "$id $what (window manager: [lindex [line_of $r wm] 1]): the window is brought back, is on the screen and is brought to the front ($MWHAT)" \
      [list [lindex $r 0] [lrange [line_of $r min] 1 end]] [list 0 [list {1 3} {iconic 1 normal 1 1} {0 {1 3}} {}]]
  }

  ## V: THE EDITOR ANSWERS WITH ITS OWN TEXT. The Cellview window's `Sch` of block `sa` opens
  ## the editor; then, by `how`:
  ##   cancel  Symbol > `Set symbol width` is picked and answered 77, the editor left by Cancel
  ##   close   the same, the editor closed by its window
  ##   ok      a line is added to the editor's text, the editor left by OK
  ##   paths   the file chooser's `Edit library paths`, its `Show resulting XSCHEM_LIBRARY_PATH`
  ##           (it closes the editor that stands and opens its own), that editor left by Cancel
  ##   tcancel, tescape, tclose   a line is typed into the editor, the editor left by Cancel,
  ##           by the key Escape, by the window manager's close
  set vbody {
set ::how {@HOW@}
xschem zoom_full ; update
set ::a0 [sheet_answers] ; set ::m0 [xschem get semaphore]
set ::sa0 [rbin [file join $::fx sa.sym]] ; set ::sb0 [rbin [file join $::fx sb.sym]]
set ::said {} ; set ::after {} ; set ::n_save 0
set steps {}
lappend steps {1} { ciw_type cellview }
lappend steps {[winfo exists .cv] && [sch_button .cv sa] ne {} && [winfo ismapped [sch_button .cv sa]]} { wm geometry .cv +10+10 ; update }
lappend steps {1} { press [sch_button .cv sa] }
lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} {
  wm geometry .editdata +830+20 ; update
  switch -- $::how {
    cancel - close { after 0 [list .menubar.sym invoke [.menubar.sym index {Set symbol width}]] }
    ok             { .editdata.text insert end "\n* an edit" ; update }
    paths          { ciw_type file_chooser }
    tcancel - tescape - tclose { set ::typed_done 0 ; type_into .editdata.text {typed by hand} ; set ::typed_done 1 }
  }
}
switch -- $::how {
  cancel - close {
    lappend steps {[winfo exists .dialog.f2.ok] && [winfo ismapped .dialog.f2.ok]} {
      wm geometry .dialog +10+300 ; update
      .dialog.f1.e delete 0 end ; .dialog.f1.e insert 0 77 ; update
      press .dialog.f2.ok
    }
    lappend steps {![winfo exists .dialog] && $::symbol_width == 77} {
      lappend ::said [list width $::symbol_width]
      if {$::how eq {cancel}} { press .editdata.buttons.cancel } else { closew .editdata }
    }
  }
  ok { lappend steps {1} { press .editdata.buttons.ok } }
  tcancel - tescape - tclose {
    lappend steps {[info exists ::typed_done] && $::typed_done} {
      lappend ::said [list typed [regexp {typed by hand} [.editdata.text get 1.0 end]]]
      switch -- $::how {
        tcancel { press .editdata.buttons.cancel }
        tescape { leave_by .editdata escape }
        tclose  { leave_by .editdata close }
      }
    }
  }
  paths {
    lappend steps {[winfo exists .ins.top.editpaths] && [winfo ismapped .ins.top.editpaths]} { press .ins.top.editpaths }
    lappend steps {[winfo exists .editpaths.bottom.show] && [winfo ismapped .editpaths.bottom.show]} { wm geometry .editpaths +10+20 ; update ; press .editpaths.bottom.show }
    lappend steps {$::n_ed >= 2 && [winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel] && [wm title .editdata] eq {XSCHEM_LIBRARY_PATH}} {
      wm geometry .editdata +830+20 ; update
      lappend ::said [list [wm title .editdata] [string match {set XSCHEM_LIBRARY_PATH *} [.editdata.text get 1.0 {end - 1 chars}]] [llength [forms .editdata*]]]
      press .editdata.buttons.cancel
    }
    lappend steps {![winfo exists .editdata] && $::ed_open == 0} { press .editpaths.bottom.dismiss }
    lappend steps {![winfo exists .editpaths]} { lappend ::said [list the-paths-form-left 1] ; closew .ins }
  }
}
lappend steps {![winfo exists .editdata] && $::ed_open == 0} { set ::after [list [xschem get semaphore] [sheet_answers]] }
lappend steps {[llength $::after]} {
  sweep ; update
  set sa [rbin [file join $::fx sa.sym]]
  set held ? ; regexp {spice_sym_def=([^\n]*)} $sa -> held
  rep [list own $::a0 $::m0 $::said $::after [list [expr {$sa eq $::sa0}] $held [regexp {\* an edit} $sa] [expr {[rbin [file join $::fx sb.sym]] eq $::sb0}]] $::n_save $::g]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}
  proc own {tag how} { return [child $tag gui [string map [list @HOW@ $how] $::vbody]] }
  proc own_got {r} { return [list [lindex $r 0] [lrange [line_of $r own] 1 end]] }
  set VWHAT "{status; {a click and Ctrl-a on the sheet before; the busy mark before; what the other form did; after the editor's call is over: {the mark; a click and Ctrl-a}; {the block's symbol file is byte for byte as it was; the first line of the subcircuit text it holds; it holds the edit; the other block's file is as it was}; times anything was saved; what the steps met}}"
  set SAME [list 1 "\".subckt sa A B" 0 1] ; set EDITED [list 0 "\".subckt sa A B" 1 1]
  set V1 [own v1 cancel]
  check "V-2368-1 Symbol > `Set symbol width` ANSWERED 77 WHILE THE EDITOR OF A BLOCK STANDS, THE EDITOR THEN LEFT BY ITS Cancel: the width is set, the editor answers the text it was given, the block's symbol file is byte for byte as it was and nothing is saved ($VWHAT)" \
    [own_got $V1] [list 0 [list {1 3} 0 {{width 77}} {0 {1 3}} $SAME 0 {}]]
  set V2 [own v2 close]
  check "V-2368-2 THE SAME, THE EDITOR CLOSED BY ITS WINDOW: the same ($VWHAT)" \
    [own_got $V2] [list 0 [list {1 3} 0 {{width 77}} {0 {1 3}} $SAME 0 {}]]
  set V3 [own v3 ok]
  check "V-2368-3 A CONTROL: A LINE ADDED IN THE EDITOR, THE EDITOR LEFT BY ITS OK: the edit is in the block's symbol file, saved once, and the other block's file is as it was ($VWHAT)" \
    [own_got $V3] [list 0 [list {1 3} 0 {} {0 {1 3}} $EDITED 1 {}]]
  set V4 [own v4 paths]
  check "V-2368-4 THE LIBRARY PATHS' FORM UNDER A BLOCK'S EDITOR (the file chooser's `Edit library paths`, then `Show resulting XSCHEM_LIBRARY_PATH`, which closes the editor that stands and opens its own; that editor left by Cancel, the paths' form by Dismiss): one editor stands, it is the paths' own and shows the path's line; the first call answers the text it was given, the block's symbol file is byte for byte as it was and nothing is saved ($VWHAT; the other form: {the editor's title; it shows the path's line; editors that stand} and the paths' form left)" \
    [own_got $V4] [list 0 [list {1 3} 0 {{XSCHEM_LIBRARY_PATH 1 1} {the-paths-form-left 1}} {0 {1 3}} $SAME 0 {}]]
  foreach {id tag how what} {T-2368-1 t1 tcancel {ITS Cancel} T-2368-2 t2 tescape {THE KEY Escape} T-2368-3 t3 tclose {THE WINDOW MANAGER'S CLOSE}} {
    set T($tag) [own $tag $how]
    check "$id A LINE TYPED INTO THE EDITOR OF A BLOCK, THE EDITOR LEFT BY $what: the block's symbol file is byte for byte as it was and nothing is saved ($VWHAT; the other form: the line was typed)" \
      [own_got $T($tag)] [list 0 [list {1 3} 0 {{typed 1}} {0 {1 3}} $SAME 0 {}]]
  }
  if {[lindex [line_of $E1 real] 1] ne {1}} { puts "note: this display takes no real clicks (tests/headless/real_keys.py): the buttons were pressed by Tk's own press and release" }
  foreach {tag r} [list e1 $E1 e2 $E2 e3 $E3 e4 $E4 e5 $E5 e6 $E6 e7 $E7 u1 $U m1 $M1 m2 $M2 v1 $V1 v2 $V2 v3 $V3 v4 $V4 t1 $T(t1) t2 $T(t2) t3 $T(t3)] {
    if {[llength [lindex [line_of $r real] 2]]} { puts "note: $tag: [lindex [line_of $r real] 2] (pressed by Tk's own press and release there)" }
  }
} err]} {
  check "the rows of the display ran to their end" $err {}
}

# nothing of this suite is left behind
set left {}
foreach tag $::children {
  foreach p [glob -nocomplain -directory [file join $S $tag tmp] *] { lappend left $p }
  foreach p [glob -nocomplain -directory [file join $S $tag fx] *.autosave* .*.autosave* *~.sch *~.sym stimuli*] { lappend left $p }
  foreach f $FXFILES {
    if {$tag eq {v3} && $f eq {sa.sym}} continue   ;# the control's own edit, saved by its OK (row V-2368-3 reads the file)
    if {[rbin [file join $S $tag fx $f]] ne [rbin [file join $FX $f]]} { lappend left "$tag: $f is not what this suite wrote" }
  }
}
check "Z-2368 nothing is left behind: no undo folder of a second xschem, no autosave or stimuli file beside a fixture's sheets, and every second xschem's copy of the fixture is what this suite wrote (but the one symbol file the control's OK saved its edit into)" $left {}
if {!$::home_is_test} {
  puts "skip: H-2368 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "H-2368 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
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
