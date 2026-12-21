## test_form_own_answer_2369.tcl -- issue 2369: a form that waits answers with what its own
## buttons gave, whatever another form wrote into the slot they share while it waited.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_form_own_answer_2369
##
## WHAT A DESIGNER MET. Four forms hold no grab and answer through one slot that every form
## writes (tctx::retval, tctx::rcode): the sheet's own property form (`q` with nothing
## selected), Properties > `Edit Header/License text`, a wire's property form (`q` on the
## wire) and Tools > `Insert text`. With one of them up, the `Sch` of a block in the
## Cellview window opened the editor of the block's subcircuit text, which writes its text
## into that slot. The form was then closed by its window, the editor left by Cancel: the
## sheet's own property was the block's subcircuit text, with no word, and the next netlist
## held the subcircuit twice. Or the form was left by its OK after an edit and the editor by
## its OK: the wire lost its name, the header and the sheet's property took the block's
## text, a text object with the block's text hung on the pointer. The stimuli editor's
## empty text and the preset of View > `Set snap value` went the same way. And the sheet's
## own property form, left by Cancel after a text was typed, kept the typed text. The
## sheet's context menu, where it is set to stay up, read a value another form had left as
## the entry that was picked.
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display,
## started under `timeout`, with a session log of its own and a copy of the fixture of its
## own. The forms are asked for where a designer asks for them, and the keys and clicks are
## real where the display takes them (tests/headless/real_keys.py); what was not real is
## named in the row's notes.
##
## For each form (S the sheet's property, H the header, W the wire's property, T the text):
##  a  the form up, another form writes the slot (the editor of a block opened and left by
##     Cancel; for the sheet's form also the stimuli editor, and `Set snap value`), the form
##     closed by its window: the data is as it was, the sheet is not edited, the netlist is
##     the netlist of before
##  b  an edit typed, the editor opened, the form left by its own OK, the editor by its OK:
##     the data is what was typed into the form
##  c  an edit typed and the form left by Cancel, by the key Escape, by its window's close,
##     nothing else open: the data is as it was
##  d  a control: an edit typed, OK, nothing else open: the data is what was typed
##  m  (the sheet's form) its Mode box set to another netlist type, the form closed by its
##     window: nothing is written into that type's attribute
##  e  nothing typed, another form opened and left, the key Escape: the form goes (the
##     sheet's, the header's and the text form; the wire's form takes Escape for Cancel)
##  g  (the sheet's form) after a box of the form put another text into it, the Mode box
##     or the Token box: the text the form was opened with typed, the key Escape: refused,
##     the typed text stays; nothing typed, another form opened and left, the key Escape:
##     the form goes
## What the session log holds is read in every row.
## X  the sheet's context menu where it stays up (close_ctxmenu_on_leave at 0): a value
##    another form left in the slot is not read as the entry that was picked; what the
##    menu's entries are, and one with a number picked while something is selected
## F  two forms of one window name, one waiting under the other: each answers with what
##    its own buttons gave
## N  (every arm) a call's own answer with no window at all, and the text a form shows
##    untouched, which the key Escape asks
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
set S [test_scratch form_own_answer_2369]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2369_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2369_WHY)] || $::env(A2369_WHY) eq {}} { return }
  set f [open $::env(A2369_WHY) a] ; puts $f $s ; close $f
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

# THE FIXTURE: a bench tb.sch with a wire, a property of its own (`.param keep=1`) and two
# blocks whose symbols carry their own subcircuit text, and its own library list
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
wfile [file join $FX tb.sch] "[string map [list "S {}" "S {.param keep=1}"] $head]\nN 0 50 100 50 {lab=w}\nC {colib/sa.sym} 300 0 0 0 {name=x1}\nC {colib/sb.sym} 300 200 0 0 {name=x2}"
set FXFILES {sa.sym sb.sym tb.sch}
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
  # (A2369_NOREAL=1 in the environment: no real click is tried)
  set ::REAL [expr {[rk_ok] && !([info exists ::env(A2369_NOREAL)] && $::env(A2369_NOREAL) ne {})}] ; set ::ptr_met [winfo pointerxy .]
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
  # THE FORMS OF THIS SUITE. How often a form's proc was asked for and how many of its calls
  # have not returned (a form that is gone does not say that its call is over: its wait can
  # lie under the wait of a form that was opened after it)
  set ::fm_open 0 ; set ::fm_calls 0 ; set ::n_il 0
  foreach p {text_line enter_text} {
    trace add execution $p enter {::apply {{args} { incr ::fm_open ; incr ::fm_calls }}}
    trace add execution $p leave {::apply {{cmd code args} { incr ::fm_open -1 ; if {$code != 0} { incr ::fm_raised } }}}
  }
  trace add execution input_line leave {::apply {{args} { incr ::n_il }}}
  set ::n_ctx 0 ; trace add execution context_menu enter {::apply {{args} { incr ::n_ctx }}}
  # THE RIGHT BUTTON'S OWN RELEASE HAS RETURNED. The engine asks for the sheet's menu inside
  # the call that takes that release, and does what the menu answered before the call
  # returns (a form it opens waits inside it). So once that call has left, nothing more
  # comes of the menu: "no form came" is read then, with no wait of a fixed length.
  set ::rc_left 0 ; set ::fm_raised 0
  trace add execution xschem leave {::apply {{cmd args} { if {[lindex $cmd 1] eq {callback} && [lindex $cmd 3] == 5 && [lindex $cmd 7] == 3} { incr ::rc_left } }}}
  # a form of this suite stands with its buttons on the screen (its proc is past the making
  # of its window)
  proc form_up {} {
    foreach b {.dialog.f1.b1 .dialog.buttons.ok} { if {[winfo exists $b] && [winfo ismapped $b]} { return 1 } }
    return 0
  }
  # WHAT EACH CHILD OF THE SHEET'S MENU IS: {one at least gives its number; those that act by
  # themselves, by their command's verb; the others, by name and the beginning of their
  # command}. An entry gives its number where its command writes it into the slot, closes the
  # menu and hands the number to the menu's call.
  proc menu_kinds {} {
    set numbered 0 ; set itself {} ; set other {}
    foreach b [winfo children .ctxmenu] {
      if {[catch {$b cget -command} c]} { lappend other [list [winfo name $b] no-command] ; continue }
      if {[regexp {^set tctx::retval [0-9]+; destroy \.ctxmenu ; form_own_take \.ctxmenu$} $c]} { incr numbered ; continue }
      if {[regexp {^xschem ([a-z_]+); destroy \.ctxmenu$} $c -> verb]} { lappend itself $verb ; continue }
      lappend other [list [winfo name $b] [string range $c 0 40]]
    }
    return [list [expr {$numbered > 0}] [lsort $itself] $other]
  }
  # the data the four forms write, on one line: {the sheet's own property; the header text;
  # the wire's property; {text objects, the words of the first}; the sheet is edited}
  proc flat {s} { return [string map [list \n {\n}] $s] }
  proc data {} {
    set t {} ; if {[xschem get texts] > 0} { catch {set t [flat [xschem getprop text 0 txt_ptr]]} }
    return [list [flat [xschem get schprop]] [flat [xschem get header_text]] [flat [xschem getprop wire 0]] [list [xschem get texts] $t] [xschem get modified]]
  }
  # the netlist of the sheet, made into this second xschem's own folder: {the lines that
  # open the subcircuit of block sa; a sum of the whole text}
  proc netl {} {
    set ::netlist_dir [file join $::d sim] ; file mkdir $::netlist_dir
    catch {xschem netlist -noalert} ; update
    set t {} ; catch {set t [rbin [file join $::d sim tb.spice]]}
    return [list [llength [regexp -all -inline -line {^\.subckt sa } $t]] [zlib crc32 $t]]
  }
  # THE SESSION LOG'S COMMANDS SINCE A PLACE IN IT, each on one line (a command can be several
  # lines long: they are gathered until the command is whole), with every number that
  # depends on the screen taken out; of the comments only a door that did nothing or failed
  proc lines_since {n0} {
    set f [open [xschem get actionlog_filename] r] ; seek $f $n0 ; set new [read $f] ; close $f
    set o {} ; set cur {}
    foreach l [split $new \n] {
      set cur [expr {$cur eq {} ? $l : "$cur\n$l"}]
      if {![info complete $cur]} continue
      set c [string trim $cur] ; set cur {}
      if {$c eq {}} continue
      if {[string index $c 0] eq {#} && ![string match {# declined*} $c] && ![string match {# failed*} $c]} continue
      lappend o [flat [cut [regsub -all -- {-?[0-9]+\.[0-9]+(e[-+]?[0-9]+)?} $c N]]]
    }
    return $o
  }
  # A CLICK ON THE SHEET AND A KEY THERE AS A HAND GIVES THEM: at a point of the sheet (its
  # own coordinates), on the drawing area; where no real click is to be had or the point is
  # covered, the engine's own events, and named
  proc sheet_xy {x y} { set z [xschem get zoom] ; return [list [expr {int(round(($x + [xschem get xorigin]) / $z))}] [expr {int(round(($y + [xschem get yorigin]) / $z))}]] }
  proc sheet_click {x y {how engine}} {
    lassign [sheet_xy $x $y] sx sy
    set rx [expr {[winfo rootx .drw] + $sx}] ; set ry [expr {[winfo rooty .drw] + $sy}]
    for {set i 0} {$i < 20 && [winfo containing $rx $ry] ne {.drw}} {incr i} { ::raise_child . ; update ; after 50 }
    if {$::REAL && [winfo containing $rx $ry] eq {.drw}} {
      # THE CLICK HAS LANDED WHEN THE SHEET HAS SEEN THE BUTTON GO UP. A window manager that
      # takes a press first (to give the window the keyboard) hands it on later; a key sent
      # meanwhile is then taken BEFORE the click, and a click on the sheet while a form stands
      # is the form's OK (the engine's own rule): the form that the key opened was closed by
      # the click that came before the key.
      if {{SheetWatch} ni [bindtags .drw]} { bindtags .drw [linsert [bindtags .drw] 0 SheetWatch] ; bind SheetWatch <ButtonRelease-1> {set ::sheet_up 1} }
      set ::sheet_up 0
      rk m:$rx,$ry w:150 b:1 w:150
      for {set i 0} {$i < 40 && !$::sheet_up} {incr i} { update ; after 50 }
      if {!$::sheet_up} { lappend ::notes [list a-real-click-the-sheet-did-not-see $x $y] }
      update ; return real
    }
    lappend ::notes [list no-real-click-on-the-sheet $x $y]
    if {$how eq {tk}} {
      event generate .drw <Motion> -x $sx -y $sy ; event generate .drw <ButtonPress> -button 1 -x $sx -y $sy
      event generate .drw <ButtonRelease> -button 1 -x $sx -y $sy -state 256 ; update
      return events
    }
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0 ; xschem callback .drw 5 $sx $sy 0 1 0 256 ; update
    return events
  }
  # (the key that opens a form does not come back before the form is left: the steps go on
  #  from inside its wait. `code` is the key's number for the engine's own event)
  proc sheet_key {x y keysym code} {
    lassign [sheet_xy $x $y] sx sy
    set n $::fm_calls
    if {$::REAL && [focus] ne {} && [winfo toplevel [focus]] eq {.}} {
      rk k:$keysym w:150
      for {set i 0} {$i < 20 && $::fm_calls == $n} {incr i} { update ; after 50 }
      if {$::fm_calls > $n} { return real }
    }
    lappend ::notes [list no-real-key-on-the-sheet $keysym]
    after 0 [list xschem callback .drw 2 $sx $sy $code 0 0 0]
    return events
  }
  # THE CONTEXT MENU OF THE SHEET, by a real click of the right button at a point of the
  # sheet (the menu's call does not come back before the menu is gone: the steps go on from
  # inside its wait); else the engine's own event, and named
  proc sheet_menu {x y} {
    lassign [sheet_xy $x $y] sx sy
    set rx [expr {[winfo rootx .drw] + $sx}] ; set ry [expr {[winfo rooty .drw] + $sy}]
    for {set i 0} {$i < 20 && [winfo containing $rx $ry] ne {.drw}} {incr i} { ::raise_child . ; update ; after 50 }
    set n $::n_ctx
    if {$::REAL && [winfo containing $rx $ry] eq {.drw}} {
      rk m:$rx,$ry w:150 b:3 w:150
      for {set i 0} {$i < 20 && $::n_ctx == $n} {incr i} { update ; after 50 }
      if {$::n_ctx > $n} { return real }
    }
    lappend ::notes [list no-real-right-click-on-the-sheet $x $y]
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 3 0 0
    after 0 [list xschem callback .drw 5 $sx $sy 0 3 0 1024]
    return events
  }
  # the four forms, each asked for where a designer asks for it
  proc open_form {form} {
    switch -- $form {
      sheet  { xschem unselect_all ; sheet_click 50 150 ; sheet_key 50 150 q 113 }
      wire   {
        sheet_click 50 50
        if {[xschem get lastsel] != 1} { lappend ::notes {the-wire-selected-by-the-engine's-own-events} ; xschem unselect_all ; xschem select wire 0 ; update }
        sheet_key 50 50 q 113
      }
      header { menu_pick prop {Edit Header/License text} }
      text   { menu_pick tools {Insert text} }
    }
  }
  # what a widget holds, and a text typed into it as a hand types it (a click into it, then
  # the keys; where the keys do not arrive it is put in by Tk, and named)
  proc wtext {w} { if {[winfo class $w] eq {Text}} { return [$w get 1.0 {end - 1 chars}] } ; return [$w get] }
  proc type_w {w text} {
    set t0 [wtext $w]
    press $w ; typed $text
    for {set i 0} {$i < 30 && [wtext $w] eq $t0} {incr i} { update ; after 50 }
    if {[wtext $w] eq $t0} { lappend ::notes [list no-real-keys-reached $w] ; $w insert end $text ; update }
    for {set i 0} {$i < 20 && [string first [string trim $text] [wtext $w]] < 0} {incr i} { update ; after 50 }
  }
  # THE FORM LEFT BY THE KEY Escape OR BY THE WINDOW MANAGER'S CLOSE: a click into the form
  # gives it the keyboard, then the real key (Alt+F4 for the close). Answers 1 where the form
  # still stands after it (a form of this tree refuses Escape over a text that was typed).
  # what the form shows is taken out by the key BackSpace and `text` typed in its place
  proc type_over {w text} {
    press $w
    if {$::REAL} { set n [string length [wtext $w]] ; for {set i 0} {$i < $n} {incr i} { key BackSpace } ; typed $text }
    for {set i 0} {$i < 30 && [wtext $w] ne $text} {incr i} { update ; after 50 }
    if {[wtext $w] ne $text} { lappend ::notes [list no-real-keys-reached $w] ; $w delete 1.0 end ; $w insert end $text ; update }
  }
  proc leave_form {inside how} {
    press $inside
    if {$::REAL && [focus] ne {} && [string match .dialog* [focus]]} {
      key [expr {$how eq {escape} ? {Escape} : {Alt_L+F4}}]
      for {set i 0} {$i < 12 && [winfo exists .dialog]} {incr i} { update ; after 50 }
    } else {
      lappend ::notes [list no-real-$how]
      if {$how eq {escape}} { event generate .dialog <Escape> } else { closew .dialog }
      update
    }
    if {$how eq {close} && [winfo exists .dialog]} { lappend ::notes [list no-real-close-reached] ; closew .dialog ; update }
    return [winfo exists .dialog]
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

## N (every arm): A CALL'S OWN ANSWER, WITH NO WINDOW. The three helpers the forms use: the
## call's own answer is the text the slot holds at its start with the code of a form that
## was left; a button of the form takes what the slot holds then; another writer's values
## meanwhile; the end puts the call's own answer back and forgets it.
set r [child n1 nogui {
set o {}
if {[info procs form_own_begin] eq {}} { rep [list own none] ; leave }
set tctx::retval at-the-start ; set tctx::rcode stale
set a [form_own_begin .nowindow]
set tctx::retval another-form ; set tctx::rcode ok
lappend o [form_own_end $a] [list $tctx::retval $tctx::rcode] [info exists $a]
set tctx::retval at-the-start ; set tctx::rcode {}
set a [form_own_begin .nowindow]
set tctx::retval beside ; set tctx::rcode {}
set b [form_own_begin .another]
set tctx::retval typed ; set tctx::rcode ok ; form_own_take .nowindow
set tctx::retval another-form ; set tctx::rcode {} ; form_own_take .another
form_own_end $a
lappend o [list $tctx::retval $tctx::rcode]
form_own_end $b
lappend o [list $tctx::retval $tctx::rcode]
form_own_take .nowindow
unset -nocomplain tctx::retval tctx::rcode
set c [form_own_begin .nowindow]
set tctx::retval 6 ; set e [catch {form_own_take .nowindow} m]
lappend o [list $e [expr {$e ? $m : [set $c]}]]
unset -nocomplain $c ; set tctx::retval {} ; set tctx::rcode {}
rep [list own {*}$o]
leave
}]
check "N1-2369 A CALL'S OWN ANSWER, WITH NO WINDOW: a call that was left answers the text of its start and the code of a form that was left, whatever was written meanwhile, and forgets its answer; a call whose button took an answer gives that one back, beside a call that began after it and whose button answered after it; where the slot's two values do not exist yet (a session in which no form has answered) a call begins and its button takes with no error ({status; {what the end answers; the slot after it; the answer is kept; the slot after the end of a call whose button took `typed`; after the end of the other call; {the take's status where the slot's values did not exist, the answer kept then}}})" \
  [list [lindex $r 0] [lrange [line_of $r own] 1 end]] \
  [list 0 [list {at-the-start {}} {at-the-start {}} 0 {typed ok} {another-form {}} {0 {6 {}}}]]
## THE TEXT A FORM SHOWS UNTOUCHED, WITH NO WINDOW: the call keeps it beside its answer, a
## box of the form moves it, and the key Escape asks whether the form's text is that text.
set r [child n2 nogui {
set o {}
if {[info procs form_own_shows] eq {}} { rep [list shows none] ; leave }
set tctx::retval opened ; set tctx::rcode {}
set a [form_own_begin .nowindow]
lappend o [form_own_untyped .nowindow opened] [form_own_untyped .nowindow edited]
set tctx::retval another-form
lappend o [form_own_untyped .nowindow opened] [form_own_untyped .nowindow another-form]
form_own_shows .nowindow by-a-box
lappend o [form_own_untyped .nowindow by-a-box] [form_own_untyped .nowindow opened] [form_own_untyped .nowindow another-form]
lappend o [form_own_end $a] [form_own_untyped .nowindow by-a-box]
set e [catch {form_own_shows .nowindow late} m] ; lappend o [list $e $m]
set tctx::retval {} ; set tctx::rcode {}
rep [list shows {*}$o]
leave
}]
check "N2-2369 THE TEXT A FORM SHOWS UNTOUCHED, WITH NO WINDOW: at the call's start it is the text the slot holds, and a text is untouched where it is that text and typed where it is another; after another form wrote the slot the text of the start is still untouched, and the text the other form wrote counts as typed; after a box of the form put a text into it that text is untouched, and the text of the start and the other form's text count as typed; the call's end answers the text of its start with the code of a form that was left, and after it nothing is untouched and a box's word is taken with no error ({status; {the text of the start is untouched, another text is; after another form's write: the text of the start is, the other form's text is; after a box's text: that text is, the text of the start is, the other form's text is; what the end answers; the box's text is untouched after the end; {the status of a box's word after the end, its message}}})" \
  [list [lindex $r 0] [lrange [line_of $r shows] 1 end]] \
  [list 0 [list 1 0 1 0 1 0 0 {opened {}} 0 {0 {}}]]

if {!$GUI} {
  puts "skip: the rows S, H, W and T of issue 2369 need a display (the forms are windows): run tests/headless/run_suites.sh test_form_own_answer_2369"
} elseif {[catch {
  ## `form` is the form under test, `row` what is done with it (a, b, c1 Cancel, c2 Escape,
  ## c3 the window's close, d, m the Mode box, e Escape with nothing typed after the other
  ## form was opened and left, em Escape with nothing typed after the Mode box was set;
  ## ga to ge: a box of the form set first, the Mode box in ga and gb, the Token box in gc,
  ## gd (by its event of a pick) and ge (by its event of a key); then in ga and gc the text
  ## the form was opened with typed and Escape, in gb, gd and ge nothing typed, the other
  ## form opened and left, and Escape),
  ## `other` the form that writes the slot meanwhile (editor, stimuli, snap, none).
  set fbody {
set ::form {@FORM@} ; set ::row {@ROW@} ; set ::other {@OTHER@}
xschem zoom_full ; update
# (the header's form is asked on a header that holds text: over an empty header a form that
#  took every empty text for untouched would leave by Escape too. The form of `Insert text`
#  has no such start: it makes a new text, and opens empty whatever the sheet holds)
if {$::form eq {header} && $::row eq {e}} { xschem set header_text {header kept} ; xschem set_modify 0 ; update }
set ::a0 [sheet_answers]
set ::nl0 [netl] ; set ::d0 [data]
# the undo steps the form asks for by the command, counted where the command is entered
set ::n_undo 0 ; trace add execution xschem enter {::apply {{cmd op} { if {[lindex $cmd 1] eq {push_undo}} { incr ::n_undo } }}}
set ::typed_done 0 ; set ::other_done 0 ; set ::other_left 0 ; set ::form_left 0 ; set ::extra {} ; set ::n0 [log_size] ; set ::lines {}
switch -- $::form {
  sheet - header { array set ::W {text .dialog.textinput ok .dialog.f1.b1 cancel .dialog.f1.b2} }
  wire           { array set ::W {text .dialog.other.e ok .dialog.buttons.ok cancel .dialog.buttons.cancel} }
  text           { array set ::W {text .dialog.f2.txt ok .dialog.buttons.ok cancel .dialog.buttons.cancel} }
}
set ::edit [dict get {sheet { byhand=1} header byhand wire byhand=1 text byhand} $::form]
set steps {}
if {$::other eq {editor}} {
  lappend steps {1} { ciw_type cellview }
  lappend steps {[winfo exists .cv] && [sch_button .cv sa] ne {} && [winfo ismapped [sch_button .cv sa]]} { wm geometry .cv +560+430 ; update }
}
lappend steps {1} { set ::n0 [log_size] ; open_form $::form }
lappend steps {[winfo exists $::W(ok)] && [winfo ismapped $::W(ok)] && [winfo ismapped $::W(text)]} {
  wm geometry .dialog +560+110 ; update
  if {$::row in {m em ga gb}} {
    # the form's Mode box set to another netlist type (by the box's own event, not by a click)
    .dialog.f1.r7 set {Verilog[V]} ; event generate .dialog.f1.r7 <<ComboboxSelected>> ; update
    lappend ::extra [list mode-box [.dialog.f1.r7 get] [wtext $::W(text)]]
  } elseif {$::row in {gc gd ge}} {
    # the form's Token box set to the last token it offers: by the box's own event of a
    # pick, in ge by its event of a key (the box has the keys then, as when a name is typed)
    set tk_ [lindex [.dialog.f1.r5 cget -values] end]
    if {$::row eq {ge}} {
      focus -force .dialog.f1.r5 ; update
      .dialog.f1.r5 set $tk_ ; event generate .dialog.f1.r5 <KeyRelease> -keysym p ; update
    } else {
      .dialog.f1.r5 set $tk_ ; event generate .dialog.f1.r5 <<ComboboxSelected>> ; update
    }
    lappend ::extra [list token-box [.dialog.f1.r5 cget -values] [.dialog.f1.r5 get] [wtext $::W(text)]]
  }
  if {$::row in {ga gc}} {
    # the text the form was opened with, typed by hand over what the box put there
    type_over $::W(text) [lindex $::d0 0]
    lappend ::extra [list typed-the-text-of-the-opening [expr {[wtext $::W(text)] eq [lindex $::d0 0]}]]
  } elseif {$::row ni {a e m em gb gd ge}} { type_w $::W(text) $::edit ; lappend ::extra [list typed [expr {[string first [string trim $::edit] [wtext $::W(text)]] >= 0}]] }
  set ::typed_done 1
}
switch -- $::other {
  editor {
    lappend steps {$::typed_done} { press [sch_button .cv sa] }
    lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} { wm geometry .editdata +700+330 ; update ; set ::other_done 1 }
  }
  stimuli {
    lappend steps {$::typed_done} { menu_pick simulation {Utile Stimuli Editor (GUI)} }
    lappend steps {[winfo exists .inutile.buttons.dismiss] && [winfo ismapped .inutile.buttons.dismiss]} { wm geometry .inutile +700+330 ; update ; set ::other_done 1 }
  }
  snap {
    lappend steps {$::typed_done} { set ::il0 $::n_il ; menu_pick view {Set snap value} }
    lappend steps {$::n_il > $::il0 || [asked snap 20]} { lappend ::extra [list snap-asked [expr {$::n_il - $::il0}] [llength [forms .dialog*]]] ; set ::other_done 1 }
  }
  none { lappend steps {$::typed_done} { set ::other_done 1 } }
}
if {$::row in {e gb gd ge}} {
  # the other form is left first: the form under test is the one on top again, with
  # nothing typed into it
  switch -- $::other {
    editor  { lappend steps {$::other_done} { press .editdata.buttons.cancel } ; lappend steps {![winfo exists .editdata] && $::ed_open == 0} { set ::other_left 1 } }
    stimuli { lappend steps {$::other_done} { press .inutile.buttons.dismiss } ; lappend steps {![winfo exists .inutile]} { set ::other_left 1 } }
  }
} else {
  lappend steps {$::other_done} { set ::other_left 1 }
}
lappend steps {$::other_left} {
  switch -- $::row {
    e - em - gb - gd - ge {
      # the key Escape with nothing typed: 1 where the form still stands after it (it is
      # left by its Cancel then)
      lappend ::extra [list escape-refused-with-nothing-typed [leave_form $::W(text) escape]]
      if {[winfo exists .dialog]} { press $::W(cancel) }
    }
    ga - gc {
      # the key Escape over the typed text: 1 and the text the form still holds where it
      # was refused (the form is left by its Cancel then)
      set st_ [leave_form $::W(text) escape]
      lappend ::extra [list escape-refused $st_ [expr {$st_ ? [wtext $::W(text)] : {}}]]
      if {$st_} { press $::W(cancel) }
    }
    a - c3 - m { leave_form $::W(text) close }
    b - d  { press $::W(ok) }
    c1     { press $::W(cancel) }
    c2     {
      if {[leave_form $::W(text) escape]} {
        # the key was refused over the typed text: the form stands. What the sheet holds
        # then, and the form left by its Cancel
        lappend ::extra [list escape-refused [expr {[data] eq $::d0}]]
        press $::W(cancel)
      }
    }
  }
  set ::form_left 1
}
switch -- [expr {$::row in {e gb gd ge} ? {none} : $::other}] {
  editor  { lappend steps {$::form_left && ![winfo exists .dialog]} { if {$::row eq {b}} { press .editdata.buttons.ok } else { press .editdata.buttons.cancel } } }
  stimuli { lappend steps {$::form_left && ![winfo exists .dialog]} { press .inutile.buttons.dismiss } }
  default { lappend steps {$::form_left && ![winfo exists .dialog]} { } }
}
lappend steps {![winfo exists .dialog] && ![winfo exists .editdata] && ![winfo exists .inutile] && $::ed_open == 0 && $::fm_open == 0} {
  # a text that hangs on the pointer is put down by a click on the sheet
  if {[lindex [lindex [data] 3] 0] > [lindex [lindex $::d0 3] 0]} { lappend ::extra [list a-text-hangs [lindex [lindex [data] 3] 1]] ; sheet_click 50 150 }
}
lappend steps {[asked settle 3]} {
  set ::lines [lines_since $::n0]
  sweep ; update
  set d1 [data] ; set nl1 [netl]
  if {[string match g* $::row]} { lappend ::extra [list undo-steps-asked $::n_undo] }
  if {$::row in {m em ga gb}} { lappend ::extra [list verilog-attribute [flat [xschem get schverilogprop]]] }
  rep [list row $::a0 $::d0 $d1 [list [expr {$nl1 eq $::nl0}] [lindex $::nl0 0] [lindex $nl1 0]] $::lines $::extra [sheet_answers] $::g]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}
  proc one {tag form row other} { return [child $tag gui [string map [list @FORM@ $form @ROW@ $row @OTHER@ $other] $::fbody]] }
  proc got {r} { return [list [lindex $r 0] [lrange [line_of $r row] 1 end]] }
  set WHAT "{status; {a click and Ctrl-a on the sheet before; the data before: {the sheet's own property; the header text; the wire's property; {text objects, the words of the first}; the sheet is edited}; the data after; {the netlist is the netlist of before; the subcircuit of block sa in it before, after}; the session log's lines since the form was asked for; what was met on the way; a click and Ctrl-a on the sheet after; what the steps met}}"
  # (the wire's name: the netlist made before the form is asked for names the net)
  set D0 [list {.param keep=1} {} lab=#net1 {0 {}} 0]
  # (what the Token box of the sheet's form offers over that property, the token the rows
  #  set it to, and the text the form shows then)
  set ::TOKBOX [list token-box {<ALL> .param keep} keep 1]
  set FORMS [list sheet S "THE SHEET'S OWN PROPERTY FORM (`q` with nothing selected)" header H "Properties > `Edit Header/License text`" wire W "A WIRE'S PROPERTY FORM (`q` on the wire)" text T "Tools > `Insert text`"]
  set ROWS [list \
    a1 editor  "THE FORM UP, the `Sch` of a block in the Cellview window pressed (the editor of the block's text opens), THE FORM CLOSED BY ITS WINDOW, the editor left by Cancel: the data is as it was, the sheet is not edited, the netlist is the netlist of before" \
    a2 stimuli "THE FORM UP, Simulation > `Utile Stimuli Editor (GUI)` picked, THE FORM CLOSED BY ITS WINDOW: the same" \
    a3 snap    "THE FORM UP, View > `Set snap value` picked (no second form comes), THE FORM CLOSED BY ITS WINDOW: the same" \
    b  editor  "AN EDIT TYPED, the editor of a block opened, THE FORM LEFT BY ITS OWN OK, the editor by its OK: the data is what was typed into the form" \
    c1 none    "AN EDIT TYPED, THE FORM LEFT BY ITS Cancel, nothing else open: the data is as it was" \
    c2 none    "AN EDIT TYPED, THE KEY Escape, nothing else open: the data is as it was" \
    c3 none    "AN EDIT TYPED, THE FORM CLOSED BY ITS WINDOW, nothing else open: the data is as it was" \
    d  none    "A CONTROL: AN EDIT TYPED, OK, nothing else open: the data is what was typed, and the session log holds the lines of that edit" \
    m  none    "THE FORM'S Mode BOX SET TO Verilog (by the box's own event), THE FORM CLOSED BY ITS WINDOW: the box shows the Verilog attribute (empty), and after the close that attribute is still empty, the sheet's property is as it was and the sheet is not edited" \
    e1 editor  "NOTHING TYPED, the editor of a block opened and left by its Cancel, THE KEY Escape: the form goes (the key was refused: the form asked the slot, which held the block's text, whether something was typed), and the data is as it was" \
    e2 stimuli "NOTHING TYPED, the stimuli editor opened and left, THE KEY Escape: the same" \
    e3 none    "A CONTROL: THE FORM'S Mode BOX SET TO Verilog (by the box's own event), NOTHING TYPED, THE KEY Escape: the form goes, as it did, and nothing is written" \
    g1 none    "THE FORM'S Mode BOX SET TO Verilog (by the box's own event: the form shows the empty Verilog attribute), THE TEXT THE FORM WAS OPENED WITH TYPED, THE KEY Escape: the key is refused over the typed text, which the form still holds, the form is left by its Cancel and nothing is written (the typed text was the text of the form's opening, was taken for untouched, and the key dropped it)" \
    g2 editor  "THE FORM'S Mode BOX SET TO Verilog, NOTHING TYPED, the editor of a block opened and left by its Cancel, THE KEY Escape: the form goes, nothing is written and the form asks for no undo step (the key was refused: the text the box had put into the form was in the slot alone, and the block's text was there by then)" \
    g3 none    "THE FORM'S Token BOX SET TO A TOKEN OF THE PROPERTY (by the box's own event of a pick: the form shows the token's value), the value taken out and THE TEXT THE FORM WAS OPENED WITH TYPED in its place, THE KEY Escape: refused, the form still holds the typed text, and nothing is written" \
    g4 editor  "THE FORM'S Token BOX SET by its event of a pick, NOTHING TYPED, the editor of a block opened and left by its Cancel, THE KEY Escape: the form goes, nothing is written" \
    g5 editor  "THE FORM'S Token BOX SET by its event of a key (as when a token's name is typed into the box), NOTHING TYPED, the editor of a block opened and left by its Cancel, THE KEY Escape: the form goes, nothing is written"]
# What each row is to find. `own`: what the form's own OK after the typed edit leaves (the
  # data, the netlist, the session log's lines, a click and Ctrl-a on the sheet after), as
  # measured on the tree before this issue with nothing else open; the sheet's form has
  # had lines of its own since issue 2372. `left`: the log's lines of a form that was asked
  # for and left: since issue 2373 the comment of a door that did nothing, where the form's
  # entry of the menu bar wrote its own command. A text put down has had its own line alone
  # since then (the pick that is back with the text in hand writes none).
  # (issue 2372: the sheet's form writes its undo point, the sheet's mark and the property)
  set ::SHEET_LINES [list {xschem push_undo} {xschem set_modify 1} {xschem set schprop {.param keep=1 byhand=1}}]
  proc exp_of {form row} {
    global D0
    array set OWN [list \
      sheet  [list [lreplace [lreplace $D0 0 0 {.param keep=1 byhand=1}] 4 4 1] {0 1 1} $::SHEET_LINES {1 3}] \
      header [list [lreplace [lreplace $D0 1 1 byhand] 4 4 1] {1 1 1} [list {xschem set header_text byhand}] {1 3}] \
      wire   [list [lreplace [lreplace $D0 2 2 {byhand=1\nlab="#net1"}] 4 4 1] {1 1 1} [list {xschem select_at N N -pick N} {xschem setprop wire 0 allprops {byhand=1\nlab="#net1"}}] {1 3}] \
      text   [list [lreplace [lreplace $D0 3 3 {1 byhand}] 4 4 1] {1 1 1} [list {xschem text 50 150 0 0 byhand {} N 1 selected}] {1 4}]]
    lassign $OWN($form) own nl lines ans
    set left [dict get [list sheet {} header [list {# declined: update_schematic_header}] wire {} text [list {# declined: xschem place_text}]] $form]
    set typed [list {typed 1}]
    switch -- $row {
      a1 { return [list {1 3} $D0 $D0 {1 1 1} $left {} {1 3} {}] }
      a2 { return [list {1 3} $D0 $D0 {1 1 1} [list {inutile [xschem get current_dirname]/stimuli.[file rootname [file tail [xschem get schname]]]}] {} {1 3} {}] }
      a3 { return [list {1 3} $D0 $D0 {1 1 1} [list {# declined: input_line "Enter snap value (float):" "xschem set cadsnap" $cadsnap}] {{snap-asked 1 1}} {1 3} {}] }
      b - d {
        set extra $typed ; if {$form eq {text}} { lappend extra {a-text-hangs byhand} }
        return [list {1 3} $D0 $own $nl $lines $extra $ans {}]
      }
      c1 - c3 { return [list {1 3} $D0 $D0 {1 1 1} $left $typed {1 3} {}] }
      m { return [list {1 3} $D0 $D0 {1 1 1} {} [list {mode-box {Verilog[V]} {}} {verilog-attribute {}}] {1 3} {}] }
      e1 {
        # (the header's form is asked on a header that holds text)
        set d $D0 ; if {$form eq {header}} { set d [lreplace $D0 1 1 {header kept}] }
        return [list {1 3} $d $d {1 1 1} $left [list {escape-refused-with-nothing-typed 0}] {1 3} {}]
      }
      g1 { return [list {1 3} $D0 $D0 {1 1 1} {} [list {mode-box {Verilog[V]} {}} {typed-the-text-of-the-opening 1} {escape-refused 1 {.param keep=1}} {undo-steps-asked 0} {verilog-attribute {}}] {1 3} {}] }
      g2 { return [list {1 3} $D0 $D0 {1 1 1} {} [list {mode-box {Verilog[V]} {}} {escape-refused-with-nothing-typed 0} {undo-steps-asked 0} {verilog-attribute {}}] {1 3} {}] }
      g3 { return [list {1 3} $D0 $D0 {1 1 1} {} [list $::TOKBOX {typed-the-text-of-the-opening 1} {escape-refused 1 {.param keep=1}} {undo-steps-asked 0}] {1 3} {}] }
      g4 - g5 { return [list {1 3} $D0 $D0 {1 1 1} {} [list $::TOKBOX {escape-refused-with-nothing-typed 0} {undo-steps-asked 0}] {1 3} {}] }
      e2 { return [list {1 3} $D0 $D0 {1 1 1} [list {inutile [xschem get current_dirname]/stimuli.[file rootname [file tail [xschem get schname]]]}] [list {escape-refused-with-nothing-typed 0}] {1 3} {}] }
      e3 { return [list {1 3} $D0 $D0 {1 1 1} {} [list {mode-box {Verilog[V]} {}} {escape-refused-with-nothing-typed 0} {verilog-attribute {}}] {1 3} {}] }
      c2 {
        # (the wire's form takes Escape for Cancel; the three others refuse it over a typed text)
        return [list {1 3} $D0 $D0 {1 1 1} $left [expr {$form eq {wire} ? $typed : [concat $typed [list {escape-refused 1}]]}] {1 3} {}]
      }
    }
  }
  # (A2369_ONLY in the environment: patterns of row names with commas between; only the rows
  #  that match one are run, and a `skip:` line says so, so that such a run is not read as
  #  a whole one)
  set ::only {} ; if {[info exists ::env(A2369_ONLY)]} { set ::only $::env(A2369_ONLY) }
  proc wanted {id} { if {$::only eq {}} { return 1 } ; foreach p [split $::only ,] { if {[string match $p $id]} { return 1 } } ; return 0 }
  if {$::only ne {}} { puts "skip: A2369_ONLY=$::only: the rows of the display that match none of these patterns were not run" }
  set ::R {}
  foreach {form F name} $FORMS {
    foreach {row other what} $ROWS {
      # (the stimuli editor, the one-value form and the Mode box: with the sheet's form only;
      #  the wire's form takes Escape for Cancel and asks nothing)
      if {$row in {a2 a3 m e2 e3 g1 g2 g3 g4 g5} && $form ne {sheet}} continue
      if {$row eq {e1} && $form eq {wire}} continue
      set id $F-2369-$row ; set tag [string tolower $F]$row
      if {![wanted $id]} continue
      set r [one $tag $form [dict get {a1 a a2 a a3 a b b c1 c1 c2 c2 c3 c3 d d m m e1 e e2 e e3 em g1 ga g2 gb g3 gc g4 gd g5 ge} $row] $other]
      lappend ::R $tag $r
      check "$id $name: $what ($WHAT)" [got $r] [list 0 [exp_of $form $row]]
    }
  }
  ## X: THE SHEET'S CONTEXT MENU WHERE IT STAYS UP (close_ctxmenu_on_leave at 0, not the
  ## default). The menu is put up by the right button, View > `Set snap value` is picked and
  ## its form answered by OK (its value is in the slot then). Row 1: on an empty place, and
  ## a click on the sheet closes the menu with no entry picked. Row 2: on the selected wire,
  ## and the entry `Rotate selection` is picked, an entry that acts by itself and writes no
  ## number into the slot. Row 3, a control: the entry `Insert text` is picked, and its form
  ## comes.
  set XWHAT "({status; {a click and Ctrl-a on the sheet before; the data before; the data after; the session log's lines since the menu was asked for; {the menu stands after the other form was answered, what the slot holds then}, {the forms that came after}; a click and Ctrl-a after (rows 2 and 3: Ctrl-a alone, the wire was turned away from the click's place and the form's call still stands); what the steps met}})"
  foreach {n tag before last name exp} [list \
    1 x1 { sheet_menu 200 150 } { sheet_click 50 150 tk } \
      "the menu up on an empty place, View > `Set snap value` picked and answered by OK, a click on the sheet: the menu goes with no entry picked and no form comes (the value the other form left in the slot was read as the entry `Edit attributes`, and the sheet's property form came up)" \
      [list {1 3} $D0 $D0 {{xschem set cadsnap 10}} [list {the-menu-stands 1 the-slot-holds 10} {a-form-came {}}] {1 3} {}] \
    2 x2 { sheet_click 50 50 ; sheet_menu 50 50 } { press .ctxmenu.b22 } \
      "the wire selected and the menu up on it, View > `Set snap value` picked and answered by OK, the entry `Rotate selection` picked: the wire is turned and no form comes (the value in the slot was read as the entry `Edit attributes` after the turn, and the wire's property form came up)" \
      [list {1 3} $D0 [lreplace $D0 end end 1] {{xschem select_at N N -pick N} {xschem set cadsnap 10} {xschem rotate N N}} [list {the-menu-stands 1 the-slot-holds 10} {a-form-came {}}] 3 {}] \
    3 x3 { sheet_menu 200 150 } { press .ctxmenu.b6 } \
      "a control: the menu up on an empty place, View > `Set snap value` picked and answered by OK, the entry `Insert text` picked: its form comes (an entry that is picked is still the menu's answer)" \
      [list {1 3} $D0 $D0 {{xschem set cadsnap 10}} [list {the-menu-stands 1 the-slot-holds 10} {a-form-came .dialog}] 3 {{closed-by-the-sweep .dialog}}] \
  ] {
    if {![wanted X-2369-$n]} continue
    set X [child $tag gui [string map [list @BEFORE@ $before @LAST@ $last] {
set ::close_ctxmenu_on_leave 0
xschem zoom_full ; update
set ::a0 [sheet_answers] ; set ::d0 [data] ; set ::extra {} ; set ::n0 [log_size] ; set ::il0 0
set steps {}
lappend steps {1} { set ::n0 [log_size] ; set ::rc0 $::rc_left ; @BEFORE@ }
lappend steps {[winfo exists .ctxmenu] && [winfo ismapped .ctxmenu]} { set ::il0 $::n_il ; menu_pick view {Set snap value} }
lappend steps {[winfo exists .dialog.f2.ok] && [grab current .dialog] eq {.dialog}} { press .dialog.f2.ok }
lappend steps {![winfo exists .dialog] && $::n_il > $::il0} {
  lappend ::extra [list the-menu-stands [winfo exists .ctxmenu] the-slot-holds $tctx::retval]
  @LAST@
}
# (a form that came stands with its buttons; no form came once the right button's own
#  release has returned: see ::rc_left)
lappend steps {[form_up] || $::rc_left > $::rc0 || [winfo exists .bgerrorDialog]} { lappend ::extra [list a-form-came [forms .dialog*]] }
lappend steps {1} {
  set ::lines [lines_since $::n0]
  if {[winfo exists .bgerrorDialog]} { set m ? ; catch {set m [.bgerrorDialog.msg cget -text]} ; lappend ::extra [list an-error-box [string range [string map [list \{ ( \} ) \\ /] [flat $m]] 0 160] [string range [string map [list \{ ( \} ) \\ /] [flat $::errorInfo]] 0 400]] }
  sweep ; update
  rep [list ctx $::a0 $::d0 [data] $::lines $::extra [sheet_answers] $::g]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}]]
    lappend ::R $tag $X
    set got_ [lrange [line_of $X ctx] 1 end]
    if {$n > 1 && [llength $got_] > 5} {
      lset got_ 5 [lindex $got_ 5 1]
      regsub -all {xschem rotate [-0-9.]+ [-0-9.]+} [lindex $got_ 3] {xschem rotate N N} l_ ; lset got_ 3 $l_
    }
    check "X-2369-$n THE SHEET'S CONTEXT MENU WHERE IT STAYS UP (close_ctxmenu_on_leave at 0): $name $XWHAT" \
      [list [lindex $X 0] $got_] [list 0 $exp]
  }
  ## X-4: WHAT THE MENU'S ENTRIES ARE, AND ONE WITH A NUMBER PICKED WHILE SOMETHING IS
  ## SELECTED. The menu is put up twice, on an empty place and on the selected wire; each
  ## time every child is read: it gives its number to the menu's call, or it is one of those
  ## that act by themselves (turn and flip), and a child that is neither is named (an entry
  ## added later and written otherwise would answer 0 and do nothing). Then `Delete
  ## selection` is picked on the selected wire: the wire is gone.
  if {[wanted X-2369-4]} {
    set X [child x4 gui {
set ::close_ctxmenu_on_leave 0
xschem zoom_full ; update
set ::a0 [sheet_answers] ; set ::extra {} ; set ::n0 [log_size] ; set ::rc0 0 ; set ::w0 {} ; set ::w1 {}
set steps {}
lappend steps {1} { set ::n0 [log_size] ; set ::rc0 $::rc_left ; sheet_menu 200 150 }
lappend steps {[winfo exists .ctxmenu] && [winfo ismapped .ctxmenu]} { lappend ::extra [list nothing-selected [menu_kinds]] ; sheet_click 50 150 tk }
lappend steps {![winfo exists .ctxmenu] && $::rc_left > $::rc0} { set ::w0 [list [xschem get wires] [xschem get modified]] ; set ::rc0 $::rc_left ; sheet_click 50 50 ; sheet_menu 50 50 }
lappend steps {[winfo exists .ctxmenu.b18] && [winfo ismapped .ctxmenu.b18]} { lappend ::extra [list the-wire-selected [xschem get lastsel] [menu_kinds]] ; press .ctxmenu.b18 }
lappend steps {[form_up] || $::rc_left > $::rc0 || [winfo exists .bgerrorDialog]} { set ::w1 [list [xschem get wires] [xschem get modified]] ; lappend ::extra [list a-form-came [forms .dialog*]] }
lappend steps {[llength $::w1]} {
  set ::lines [lines_since $::n0]
  if {[winfo exists .bgerrorDialog]} { set m ? ; catch {set m [.bgerrorDialog.msg cget -text]} ; lappend ::extra [list an-error-box [string range [string map [list \{ ( \} ) \\ /] [flat $m]] 0 160]] }
  sweep ; update
  rep [list ctx $::a0 $::w0 $::w1 $::lines $::extra [lindex [sheet_answers] 1] $::g]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}]
    lappend ::R x4 $X
    set VERBS {flip flip_in_place rotate rotate_in_place}
    check "X-2369-4 THE SHEET'S CONTEXT MENU, WHAT ITS ENTRIES ARE AND ONE WITH A NUMBER PICKED UNDER A SELECTION: put up on an empty place and on the selected wire, every child of the menu gives its number to the menu's call or is one of those that act by themselves, and `Delete selection` picked on the selected wire deletes it ({status; {a click and Ctrl-a on the sheet before; {wires, the sheet is edited} before the pick; the same after; the session log's lines since the first menu; {nothing selected: {an entry gives its number; the verbs of those that act by themselves; the children that are neither}}, {the wire selected: how many objects, the same three}, {the forms that came}; Ctrl-a after; what the steps met}})" \
      [list [lindex $X 0] [lrange [line_of $X ctx] 1 end]] \
      [list 0 [list {1 3} {1 0} {0 1} {{xschem select_at N N -pick N} {xschem delete}} [list {nothing-selected {1 {} {}}} [list the-wire-selected 1 [list 1 $VERBS {}]] {a-form-came {}}] 2 {}]]
  }
  ## F: TWO FORMS OF ONE WINDOW NAME. The sheet's own property form is up; the editor of a
  ## block is opened over it; the form is closed by its window (its call still waits under
  ## the editor); then the header form, whose window has the same name, is asked for, a text
  ## is typed and it is left by its OK (row 1) or by its Cancel (row 2); the editor is left
  ## by Cancel. Each call answers with what its own buttons gave: the header is taken by OK
  ## alone, and the sheet's property is as it was in both. Row 3: an edit is typed into the
  ## sheet's form and it is left by its own OK under the editor; the header form after it is
  ## left by Cancel: the sheet's property is what was typed into its form (the later form of
  ## the same window name did not take the first call's answer over). No form's proc ends
  ## with an error in any of the three.
  foreach {n first how name exp} [list \
    1 close ok     "the form closed by its window; THE HEADER FORM LEFT BY ITS OK: the header text is what was typed, the sheet's property is as it was" \
      [list {1 3} $D0 [lreplace [lreplace $D0 1 1 byhand] 4 4 1] {1 1 1} {{xschem set header_text byhand}} [list {typed-into-the-first 0} {the-first-form-still-waits 1} {typed 1} {forms-that-raised 0}] {1 3} {}] \
    2 close cancel "the form closed by its window; THE HEADER FORM LEFT BY ITS Cancel: the header text and the sheet's property are as they were, the sheet is not edited" \
      [list {1 3} $D0 $D0 {1 1 1} [list {# declined: update_schematic_header}] [list {typed-into-the-first 0} {the-first-form-still-waits 1} {typed 1} {forms-that-raised 0}] {1 3} {}] \
    3 ok    cancel "an edit typed into the form and the form left by ITS OWN OK; THE HEADER FORM LEFT BY ITS Cancel: the sheet's property is what was typed into its form, the header text is as it was" \
      [list {1 3} $D0 [lreplace [lreplace $D0 0 0 {.param keep=1 byhand=1}] 4 4 1] {0 1 1} [list {# declined: update_schematic_header} {xschem push_undo} {xschem set_modify 1} {xschem set schprop {.param keep=1 byhand=1}}] [list {typed-into-the-first 1} {the-first-form-still-waits 1} {typed 1} {forms-that-raised 0}] {1 3} {}] \
  ] {
    if {![wanted F-2369-$n]} continue
    set F [child f$n gui [string map [list @HOW@ $how @FIRST@ $first] {
xschem zoom_full ; update
set ::a0 [sheet_answers]
set ::nl0 [netl] ; set ::d0 [data]
set ::extra {} ; set ::n0 [log_size] ; set ::lines {} ; set ::a_up 0 ; set ::a_closed 0 ; set ::b_left 0 ; set ::c1 1000000
set steps {}
lappend steps {1} { ciw_type cellview }
lappend steps {[winfo exists .cv] && [sch_button .cv sa] ne {} && [winfo ismapped [sch_button .cv sa]]} { wm geometry .cv +560+430 ; update }
lappend steps {1} { set ::n0 [log_size] ; open_form sheet }
lappend steps {[winfo exists .dialog.f1.b1] && [winfo ismapped .dialog.f1.b1] && [winfo ismapped .dialog.textinput]} {
  wm geometry .dialog +560+110 ; update
  if {{@FIRST@} eq {ok}} { type_w .dialog.textinput { byhand=1} }
  lappend ::extra [list typed-into-the-first [expr {[string first byhand=1 [wtext .dialog.textinput]] >= 0}]]
  set ::a_up 1
}
lappend steps {$::a_up} { press [sch_button .cv sa] }
lappend steps {[winfo exists .editdata.buttons.cancel] && [winfo ismapped .editdata.buttons.cancel]} {
  wm geometry .editdata +700+330 ; update
  if {{@FIRST@} eq {ok}} { press .dialog.f1.b1 } else { leave_form .dialog.textinput close }
  set ::a_closed 1
}
lappend steps {$::a_closed && ![winfo exists .dialog]} { lappend ::extra [list the-first-form-still-waits $::fm_open] ; set ::c1 $::fm_calls ; open_form header }
lappend steps {$::fm_calls > $::c1 && [winfo exists .dialog.f1.b1] && [winfo ismapped .dialog.f1.b1] && [winfo ismapped .dialog.textinput]} {
  wm geometry .dialog +560+110 ; update
  type_w .dialog.textinput byhand ; lappend ::extra [list typed [expr {[string first byhand [wtext .dialog.textinput]] >= 0}]]
  if {{@HOW@} eq {ok}} { press .dialog.f1.b1 } else { press .dialog.f1.b2 }
  set ::b_left 1
}
lappend steps {$::b_left && ![winfo exists .dialog]} { press .editdata.buttons.cancel }
lappend steps {![winfo exists .dialog] && ![winfo exists .editdata] && $::ed_open == 0 && $::fm_open == 0} { set ::lines [lines_since $::n0] ; lappend ::extra [list forms-that-raised $::fm_raised] }
lappend steps {[asked settle 3]} {
  sweep ; update
  set d1 [data] ; set nl1 [netl]
  rep [list row $::a0 $::d0 $d1 [list [expr {$nl1 eq $::nl0}] [lindex $::nl0 0] [lindex $nl1 0]] $::lines $::extra [sheet_answers] $::g]
  rep [list real $::REAL $::notes]
  pointer_back
  leave
}
seq $steps
}]]
    lappend ::R f$n $F
    check "F-2369-$n TWO FORMS OF ONE WINDOW NAME (the sheet's property form up, the editor of a block opened over it, the form left while its call still waits under the editor; then Properties > `Edit Header/License text`, `byhand` typed): $name ($WHAT; met on the way: an edit was typed into the first form, how many forms' calls still waited when the header form was asked for, the header's edit was typed, how many forms' procs ended with an error)" \
      [got $F] [list 0 $exp]
  }
  if {[llength $::R] && [lindex [line_of [lindex $::R 1] real] 1] ne {1}} { puts "note: this display takes no real clicks (tests/headless/real_keys.py): the forms were driven by Tk's and the engine's own events" }
  foreach {tag r} $::R {
    if {[llength [lindex [line_of $r real] 2]]} { puts "note: $tag: [lindex [line_of $r real] 2] (not by a real key or click there)" }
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
    if {[rbin [file join $S $tag fx $f]] ne [rbin [file join $FX $f]]} { lappend left "$tag: $f is not what this suite wrote" }
  }
}
check "Z-2369 nothing is left behind: no undo folder of a second xschem, no autosave or stimuli file beside a fixture's sheets, and every second xschem's copy of the fixture is what this suite wrote" $left {}
if {!$::home_is_test} {
  puts "skip: H-2369 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "H-2369 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home; the pointer)" \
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
