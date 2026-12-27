## test_stimuli_save_named_file_2382.tcl -- issue 2382: the stimuli editor's Save writes
## the file whose name was given, and the window then stands for that file.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_stimuli_save_named_file_2382
##
## WHAT A DESIGNER MET. Simulation > `Utile Stimuli Editor (GUI)` opens a window on the
## sheet's stimuli file. Its `Save` asks `Filename`, shows the file's name and takes
## another. Whatever name was given, the file the window was opened with was written: the
## name `other.stimuli` given, `stimuli.tb` written, and no `other.stimuli` made. `Reload`
## asks the same question and read the first file whatever name was given. A name that
## cannot be written was not noticed at all (the first file was written).
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display,
## started under `timeout` in a folder of its own, with a copy of the fixture of its own.
## The menu's entry, the buttons and the keys are real ones where the display takes them
## (tests/headless/real_keys.py), else Tk's own, and each row names what was not real.
##
## S  `Save`, by the answer of the question: another name (Return, and the button OK); the
##    same name; the question left with no answer (its button Cancel, the key Escape, its
##    corner, and the slot it shows its name from written while it stands): nothing is
##    written; the name of a file that is there (one question first; its OK, its Cancel);
##    the name of a folder that is there (no question: the one sentence of a failed write);
##    a name in a folder that cannot be written, in a folder that is not there, no name; a
##    bare name (beside the window's file). After each: which file holds the text, the
##    first file, the next Save's name, the file `Translate` writes and translates, the
##    window's title
## L  `Reload`: another file's name, the same name, a file that is not there, the question
##    left with no answer (its Cancel, its corner, the key Escape: nothing is read), a
##    bare name
## N  (every arm) where no display is the window cannot be made, as before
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
set S [test_scratch stimuli_save_named_file_2382]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts -nonewline $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2382_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2382_WHY)] || $::env(A2382_WHY) eq {}} { return }
  set f [open $::env(A2382_WHY) a] ; puts $f $s ; close $f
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

# THE FIXTURE: a sheet tb.sch with a wire, its stimuli file, a second stimuli file that is
# there, and a folder that takes no new file
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
wfile [file join $FX tb.sch] "$head\nN 0 50 100 50 {lab=w}\n"
wfile [file join $FX stimuli.tb] "first\n"
wfile [file join $FX kept.stimuli] "kept\n"
set FXFILES {tb.sch stimuli.tb kept.stimuli}
set RC [file join $S rc] ; wfile $RC "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\n"

# A SECOND XSCHEM: `mode` gui (on this suite's display) or nogui (no display at all), with a
# copy of the fixture of its own in <folder>/fx; it works in <folder>. Answers {status,
# report lines}.
set ::children {}
proc child {tag mode body} {
  set dir [file join $::S $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already" }
  file mkdir $dir ; file mkdir [file join $dir home]
  lappend ::children $tag
  set fx [file join $dir fx] ; file mkdir $fx
  foreach f $::FXFILES { file copy [file join $::FX $f] [file join $fx $f] }
  file mkdir [file join $fx ro] ; file attributes [file join $fx ro] -permissions 0555
  set pre [string map [list @DIR@ $dir @FX@ $fx @RK@ [file join $::here real_keys.py] @S@ $::S] {
set d {@DIR@} ; set fx {@FX@} ; set RK {@RK@} ; set S {@S@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
# (a bare name given to the question is read against the folder xschem works in: this one)
cd $d
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc ::store_geom {args} {}
proc cut {s} { return [string map [list $::fx/ {<fx>/} $::d/ {<d>/} $::S/ {<s>/}] $s] }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc leave {} {
  catch { file attributes [file join $::fx ro] -permissions 0755 }
  catch { foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } } }
  catch { xschem set_modify 0 }
  exit 0
}
# the stimuli files of this xschem's folders that hold `word`, by name
proc holds {word} {
  set o {}
  foreach p [lsort [concat [glob -nocomplain -directory $::fx *] [glob -nocomplain -directory [file join $::fx ro] *] [glob -nocomplain -directory $::d *.stimuli]]] {
    if {![file isfile $p] || [file extension $p] eq {.sch}} continue
    if {[string first $word [rbin $p]] >= 0} { lappend o [cut $p] }
  }
  return $o
}
# the stimuli files that are there, by name
proc there {} {
  set o {}
  foreach p [lsort [concat [glob -nocomplain -directory $::fx *] [glob -nocomplain -directory [file join $::fx ro] *] [glob -nocomplain -directory $::d *.stimuli]]] {
    if {[file isfile $p] && [file extension $p] ne {.sch}} { lappend o [cut $p] }
  }
  return $o
}
if {[info commands winfo] ne {}} {
  proc ::ask_save {args} { return no }
  proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
  proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; return $r }
  # (A2382_NOREAL=1 in the environment: no real click and no real key is tried)
  set ::REAL [expr {[rk_ok] && !([info exists ::env(A2382_NOREAL)] && $::env(A2382_NOREAL) ne {})}] ; set ::ptr_met [winfo pointerxy .]
  rename ::raise ::raise_child ; proc ::raise {args} { ::raise_child {*}$args }
  # no translation is run here: what the button hands to it is kept
  set ::tr {} ; proc ::inutile_translate {f} { lappend ::tr $f } ; proc ::inutile_get_time {} {}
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
  # A LINE TYPED INTO THE EDITOR'S TEXT AS A HAND TYPES IT: a click into it, then the keys.
  # Where the keys do not arrive the line is put in by Tk, and named.
  proc type_into {w text} {
    set t0 [$w get 1.0 end]
    press $w ; if {$::REAL} { rk t:$text w:150 } ; update
    for {set i 0} {$i < 30 && [$w get 1.0 end] eq $t0} {incr i} { update ; after 50 }
    if {[$w get 1.0 end] eq $t0} { lappend ::notes [list no-real-keys-reached $w] ; $w insert end $text ; update }
  }
  # THE NAME OF THE QUESTION `Filename`, CHANGED AS A HAND CHANGES IT: a click into the line,
  # the key End, `back` times BackSpace (-1: the keys Ctrl-a and Ctrl-k, which empty the
  # line), the new letters. Where the line does not then read `want`: put there by Tk, and named.
  proc name_it {back text want} {
    set e .inutile_line.e1
    press $e
    if {$::REAL} {
      if {$back < 0} { set items [list k:Control_L+a k:Control_L+k] } else { set items [list k:End] ; for {set i 0} {$i < $back} {incr i} { lappend items k:BackSpace } }
      if {$text ne {}} { lappend items t:$text }
      rk {*}$items w:150 ; update
    }
    for {set i 0} {$i < 30 && [$e get] ne $want} {incr i} { update ; after 50 }
    if {[$e get] ne $want} { lappend ::notes [list no-real-keys-reached $e [cut [$e get]]] ; $e delete 0 end ; $e insert 0 $want ; update }
  }
  # THE QUESTION LEFT: by the key Return, by its button OK, by the window manager's close
  proc answer {how} {
    switch -- $how {
      ok     { press .inutile_line.b1 }
      return {
        if {$::REAL && [string match .inutile_line* [focus]]} { key Return ; for {set i 0} {$i < 30 && [winfo exists .inutile_line]} {incr i} { update ; after 50 } }
        if {[winfo exists .inutile_line]} { lappend ::notes [list no-real-return] ; event generate .inutile_line.e1 <Return> }
      }
      corner {
        if {$::REAL && [string match .inutile_line* [focus]]} { key Alt_L+F4 ; for {set i 0} {$i < 30 && [winfo exists .inutile_line]} {incr i} { update ; after 50 } }
        if {[winfo exists .inutile_line]} { lappend ::notes [list no-real-corner] ; closew .inutile_line }
      }
      cancel {
        # (where the question has no Cancel it is closed, and the row says so)
        if {[winfo exists .inutile_line.b2]} { press .inutile_line.b2 } else { lappend ::notes [list no-cancel-button] ; closew .inutile_line }
      }
      escape {
        if {$::REAL && [string match .inutile_line* [focus]]} { key Escape ; for {set i 0} {$i < 30 && [winfo exists .inutile_line]} {incr i} { update ; after 50 } }
        if {[winfo exists .inutile_line]} { lappend ::notes [list no-real-escape] ; event generate .inutile_line.e1 <Escape> ; update }
        if {[winfo exists .inutile_line]} { lappend ::notes [list escape-leaves-the-question] ; closew .inutile_line }
      }
    }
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
  # A BOX THAT STANDS: Tk's own error box or the stimuli editor's box. {} where none; else
  # its kind and its words, and its OK is pressed (::boxpress cancel: its Cancel, once). (The editor's box goes when its own wait
  # is given the turn again, which is after the step that pressed: the step after it waits
  # for the box to be gone.)
  proc boxw {} {
    foreach w {.bgerrorDialog .inutile.__tk__messagebox .__tk__messagebox} { if {[winfo exists $w] && [winfo ismapped $w]} { return $w } }
    return {}
  }
  proc boxsay {} {
    set w [boxw] ; if {$w eq {}} { return {} }
    set t {} ; catch {set t [$w.msg cget -text]}
    set kind [expr {$w eq {.bgerrorDialog} ? {error-box} : {box}}]
    # (the box and its OK inside the screen, and the box over the stimuli window where that stands)
    update
    foreach k [list $w $w.ok] {
      if {[winfo rootx $k] < 0 || [winfo rooty $k] < 0 || [winfo rootx $k] + [winfo width $k] > [winfo screenwidth .] || [winfo rooty $k] + [winfo height $k] > [winfo screenheight .]} { set kind $kind-off-the-screen }
    }
    if {$kind eq {box} && [winfo exists .inutile]} {
      set cx [expr {[winfo rootx $w] + [winfo width $w] / 2}] ; set cy [expr {[winfo rooty $w] + [winfo height $w] / 2}]
      if {$cx < [winfo rootx .inutile] || $cx > [winfo rootx .inutile] + [winfo width .inutile] || $cy < [winfo rooty .inutile] || $cy > [winfo rooty .inutile] + [winfo height .inutile]} { set kind box-not-over-the-stimuli-window }
    }
    set b ok ; if {[info exists ::boxpress] && [winfo exists $w.$::boxpress]} { set b $::boxpress } ; set ::boxpress ok
    press $w.$b
    return [list $kind [cut [string trim $t]]]
  }
  # what the Command window gained from line `from` on that begins with NOT
  proc ciw_mark {} { set n 1 ; catch {set n [lindex [split [.ciw.l.t index {end - 1 chars}] .] 0]} ; return $n }
  proc ciw_since {from} {
    set t {} ; catch {set t [.ciw.l.t get $from.0 end]} ; set o {}
    foreach l [split $t \n] { if {[string match {NOT *} $l]} { lappend o [cut $l] } }
    return $o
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
  proc standing {} { set o {} ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && [winfo class $w] ne {Menu} && [winfo ismapped $w]} { lappend o [list $w [string range [wm title $w] 0 40]] } } ; return $o }
  proc asked {name n} { return [expr {[incr ::asked_($name)] > $n}] }
  # whatever of this suite's forms still stands is closed, and named
  proc sweep {} {
    foreach w [winfo children .] {
      if {![winfo exists $w] || [winfo toplevel $w] ne $w || [winfo class $w] eq {Menu} || $w in $::tops0} continue
      lappend ::g [list closed-by-the-sweep $w] ; catch {destroy $w}
    }
  }
  catch {ciw_create} ; update
  set ::tops0 {} ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w} { lappend ::tops0 $w } }
}
xschem load [file join $fx tb.sch]
update
}]
  wfile [file join $dir child.tcl] "$pre\n$body\n"
  set cmd [list exec env]
  if {$mode eq {nogui}} { lappend cmd -u DISPLAY }
  lappend cmd HOME=[file join $dir home] timeout 150 [info nameofexecutable]
  if {$mode eq {nogui}} { lappend cmd --nogui }
  lappend cmd --pipe -q --norecent --rcfile $::RC
  file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir]
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  catch { file attributes [file join $fx ro] -permissions 0755 }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  why "== $tag ($mode): status $st\n   report: [join $rep "\n           "]\n   output: [string range [string trim [rbin [file join $dir out.txt]]] end-900 end]"
  return [list $st $rep]
}
# the report line of a child that begins with `key`
proc line_of {r key} { foreach l [lindex $r 1] { if {[lindex $l 0] eq $key} { return $l } } ; return {} }

## N (every arm): where no display is the stimuli window cannot be made, as before
set r [child n1 nogui {
set r1 [catch {inutile [file join $fx stimuli.tb]} e1]
rep [list nodisplay $r1 $e1 [info exists ::inutile_file]]
leave
}]
check "N1-2382 WHERE NO DISPLAY IS the stimuli editor raises at the making of its window, as before ({status; {raised; its words}})" \
  [list [lindex $r 0] [lrange [line_of $r nodisplay] 1 2]] [list 0 [list 1 {invalid command name "toplevel"}]]

if {!$GUI} {
  puts "skip: S-2382 and L-2382 need a display (the stimuli editor is a window, its buttons and its question are pressed and typed): run tests/headless/run_suites.sh test_stimuli_save_named_file_2382"
} elseif {[catch {
  ## S: `Save`. The editor is opened by its entry of the menu bar, the word `one` is typed
  ## into it and `Save` is pressed; the question is answered by `how`. Then the word `two`
  ## is typed, `Save` pressed again and the question left by Return as it comes; then the
  ## word `three` is typed and `Translate` pressed.
  set sbody {
set ::how {@HOW@}
xschem zoom_full ; update
set ::first0 [rbin [file join $::fx stimuli.tb]] ; set ::kept0 [rbin [file join $::fx kept.stimuli]]
# (fresh: the sheet has no stimuli file yet, as at the first use)
if {$::how eq {fresh}} { file delete [file join $::fx stimuli.tb] ; set ::first0 {} }
set ::o {} ; set ::fin 0 ; set ::stage 0 ; set ::c0 [ciw_mark] ; set ::boxb {}
set steps {}
lappend steps {1} { set ::picked [menu_pick simulation {Utile Stimuli Editor (GUI)}] }
lappend steps {[winfo exists .inutile.buttons.save] && [winfo ismapped .inutile.buttons.save]} {
  wm geometry .inutile +700+20 ; update ; set ::title0 [cut [wm title .inutile]]
  type_into .inutile.text one ; set ::stage 1
}
lappend steps {$::stage == 1} { press .inutile.buttons.save }
lappend steps {[winfo exists .inutile_line.e1] && [winfo ismapped .inutile_line.e1]} {
  set ::asked1 [cut [.inutile_line.e1 get]]
  switch -- $::how {
    new      { name_it 10 other.stimuli [file join $::fx other.stimuli] ; answer return }
    newok    { name_it 10 other.stimuli [file join $::fx other.stimuli] ; answer ok }
    same - fresh { answer return }
    sameok   { answer ok }
    gone     { closew .inutile ; update ; answer return }
    slot     { name_it 10 other.stimuli [file join $::fx other.stimuli] ; set tctx::retval [file join $::fx stray.stimuli] ; answer corner }
    corner   { name_it 10 other.stimuli [file join $::fx other.stimuli] ; answer corner }
    cancel   { name_it 10 other.stimuli [file join $::fx other.stimuli] ; answer cancel }
    escape   { name_it 10 other.stimuli [file join $::fx other.stimuli] ; answer escape }
    exists   { name_it 10 kept.stimuli [file join $::fx kept.stimuli] ; answer return }
    existscancel { name_it 10 kept.stimuli [file join $::fx kept.stimuli] ; set ::boxpress cancel ; answer return }
    folder   { name_it 10 ro [file join $::fx ro] ; answer return }
    readonly { name_it 10 ro/x.stimuli [file join $::fx ro x.stimuli] ; answer return }
    nodir    { name_it 10 nodir/x.stimuli [file join $::fx nodir x.stimuli] ; answer return }
    empty    { name_it -1 {} {} ; answer return }
    bare     { name_it -1 bare.stimuli bare.stimuli ; answer return }
  }
  set ::stage 2
}
lappend steps {$::stage == 2 && ![winfo exists .inutile_line] && ([boxw] ne {} || [asked box 8])} { set ::box [boxsay] ; set ::stage 3 }
lappend steps {$::stage == 3 && ([boxw] ne {} || $::box eq {} || [asked boxb 8])} { set ::boxb [boxsay] ; set ::stage 3.5 }
lappend steps {$::stage == 3.5 && [boxw] eq {}} {
  set ::after1 [list [holds one] [expr {[rbin [file join $::fx stimuli.tb]] eq $::first0}] [expr {[rbin [file join $::fx kept.stimuli]] eq $::kept0}] [there]]
  set ::said [ciw_since $::c0]
  if {$::how eq {gone}} {
    # the window went under its question: what was said, what is on the disk, and no more
    sweep ; update
    rep [list gone $::asked1 $::box $::after1 [winfo exists .inutile] $::g]
    rep [list said $::said]
    rep [list real $::REAL $::picked $::notes]
    pointer_back
    leave
  }
  set ::title1 [cut [wm title .inutile]]
  type_into .inutile.text two ; set ::stage 4
}
lappend steps {$::stage == 4} { press .inutile.buttons.save }
lappend steps {[winfo exists .inutile_line.e1] && [winfo ismapped .inutile_line.e1]} { set ::asked2 [cut [.inutile_line.e1 get]] ; answer return ; set ::stage 5 }
lappend steps {$::stage == 5 && ![winfo exists .inutile_line] && ([boxw] ne {} || [asked box2 5])} { set ::box2 [boxsay] ; set ::stage 6 }
lappend steps {$::stage == 6 && [boxw] eq {}} {
  set ::after2 [holds two]
  type_into .inutile.text three ; set ::stage 7
}
lappend steps {$::stage == 7} { press .inutile.buttons.translate }
lappend steps {[llength $::tr] || [boxw] ne {} || [asked tr 30]} { set ::box3 [boxsay] ; set ::after3 [list [cut $::tr] [holds three]] ; press .inutile.buttons.dismiss }
lappend steps {![winfo exists .inutile]} { set ::fin 1 }
lappend steps {$::fin} {
  sweep ; update
  rep [list save $::asked1 $::box $::after1 $::asked2 $::box2 $::after2 $::after3 $::box3 $::g]
  rep [list titles $::title0 $::title1]
  rep [list said $::said]
  rep [list second $::boxb]
  rep [list real $::REAL $::picked $::notes]
  pointer_back
  leave
}
seq $steps
}
  proc saved {tag how} { return [child $tag gui [string map [list @HOW@ $how] $::sbody]] }
  proc saved_got {r} { return [list [lindex $r 0] [lrange [line_of $r save] 1 end]] }
  set F {<fx>/stimuli.tb} ; set O {<fx>/other.stimuli} ; set K {<fx>/kept.stimuli}
  set ALL0 [list $K $F] ; set ALLO [list $K $O $F]
  set TITLE {%s - (IN)UTILE (Stefan Schippers, sschippe) - %s}
  set WHAT "{status; {the name the question shows; a box after it; after the first Save: {the files that hold the typed word `one`; the first file is byte for byte as it was; the file that was there is as it was; the stimuli files that are there}; the name the next Save's question shows; a box after it; the files that hold the word `two` after it is left by Return; `Translate`: {the file it hands to the translation; the files that hold the word `three`}; a box after it; what the steps met}}"
  foreach {id tag how what} {
    S1 s1 new   {ANOTHER NAME GIVEN, THE QUESTION LEFT BY THE KEY Return}
    S2 s2 newok {ANOTHER NAME GIVEN, THE QUESTION LEFT BY ITS BUTTON OK}
  } {
    set R($tag) [saved $tag $how]
    check "$id-2382 Save, $what: the file that was named holds the text and the file the window was opened with is byte for byte as it was (the first file was written and the named one never made); the next Save's question shows the new name and writes that file; `Translate` writes and translates that file ($WHAT)" \
      [saved_got $R($tag)] [list 0 [list $F {} [list [list $O] 1 1 $ALLO] $O {} [list $O] [list [list $O] [list $O]] {} {}]]
  }
  foreach {id tag how what} {
    S3 s3 same   {THE SAME NAME, THE QUESTION LEFT BY THE KEY Return AS IT COMES}
    S3b s3b fresh {A SHEET THAT HAS NO STIMULI FILE YET, THE QUESTION LEFT BY THE KEY Return AS IT COMES (the file is made)}
    S4 s4 sameok {THE SAME NAME, THE QUESTION LEFT BY ITS BUTTON OK AS IT COMES}
  } {
    set R($tag) [saved $tag $how]
    check "$id-2382 A CONTROL, AS BEFORE: Save, $what: the file the window stands for is written, no other file is made, and the next Save and `Translate` name it ($WHAT)" \
      [saved_got $R($tag)] [list 0 [list $F {} [list [list $F] 0 1 $ALL0] $F {} [list $F] [list [list $F] [list $F]] {} {}]]
  }
  ## THE QUESTION LEFT WITH NO ANSWER: by its button Cancel, by the key Escape, by its corner
  ## (a row whose question had no Cancel, or took no Escape, closed it instead and says so:
  ## that is not the button or the key, and the row is red for it)
  proc not_taken {r} { return [lsearch -all -inline -regexp [lindex [line_of $r real] 3] {no-cancel-button|escape-leaves-the-question}] }
  foreach {id tag how what} {
    S5 s5 corner {ANOTHER NAME TYPED AND THE QUESTION CLOSED BY ITS CORNER (the window manager's close)}
    S14 s14 slot {ANOTHER NAME TYPED, THE SLOT THE QUESTION SHOWS ITS NAME FROM WRITTEN WHILE IT STANDS (by script, as another form that is answered meanwhile writes it: the name of a file that is not there), THE QUESTION CLOSED BY ITS CORNER}
    S15 s15 cancel {ANOTHER NAME TYPED AND THE QUESTION LEFT BY ITS BUTTON Cancel}
    S16 s16 escape {ANOTHER NAME TYPED AND THE QUESTION LEFT BY THE KEY Escape}
  } {
    set R($tag) [saved $tag $how]
    check "$id-2382 Save, $what: NOTHING is written (the file the window stands for was written), no file is made, nothing is said, the window's title is as it was, and the next Save and `Translate` name the window's file ($WHAT; then the title after the question; the lines of the Command window that begin with NOT; where the question had no Cancel or took no Escape and was closed instead)" \
      [list {*}[saved_got $R($tag)] [lindex [line_of $R($tag) titles] 2] [lindex [line_of $R($tag) said] 1] [not_taken $R($tag)]] \
      [list 0 [list $F {} [list {} 1 1 $ALL0] $F {} [list $F] [list [list $F] [list $F]] {} {}] [format $TITLE stimuli.tb $F] {} {}]
  }
  set R(s6) [saved s6 exists]
  set OVER {Warning: file <fx>/kept.stimuli already exists. Overwrite?}
  check "S6-2382 Save, THE NAME OF ANOTHER FILE THAT IS THERE: ONE QUESTION FIRST, in a box over the stimuli window (the file was written over unasked); its OK pressed: that file is written and the file the window was opened with is byte for byte as it was; the window then stands for the named file, and its next Save asks no second time ($WHAT)" \
    [saved_got $R(s6)] [list 0 [list $F [list box $OVER] [list [list $K] 1 0 $ALL0] $K {} [list $K] [list [list $K] [list $K]] {} {}]]
  set R(s17) [saved s17 existscancel]
  check "S17-2382 Save, THE NAME OF ANOTHER FILE THAT IS THERE, THE QUESTION'S Cancel PRESSED: nothing is written, that file is byte for byte as it was (it was written over unasked), nothing more is said, the window's title is as it was, and the next Save and `Translate` name the window's file ($WHAT; then the title after the question; the lines of the Command window that begin with NOT)" \
    [list {*}[saved_got $R(s17)] [lindex [line_of $R(s17) titles] 2] [lindex [line_of $R(s17) said] 1]] \
    [list 0 [list $F [list box $OVER] [list {} 1 1 $ALL0] $F {} [list $F] [list [list $F] [list $F]] {} {}] [format $TITLE stimuli.tb $F] {}]
  set NOT {NOT saved: the stimuli file '%s' could not be written (%s). The window still stands for '<fx>/stimuli.tb'. Press Save again and give the name of a file that can be written.}
  set NONAME {NOT saved: no file name was given. The window still stands for '<fx>/stimuli.tb'. Press Save again and give a name.}
  foreach {id tag how what name reason} {
    S7 s7 readonly {A NAME IN A FOLDER THAT TAKES NO NEW FILE} <fx>/ro/x.stimuli {permission denied}
    S8 s8 nodir    {A NAME IN A FOLDER THAT IS NOT THERE} <fx>/nodir/x.stimuli {no such file or directory}
    S9 s9 empty    {NO NAME (the line emptied)} {} {}
  } {
    if {$how eq {readonly} && ![catch {exec id -u} uid] && $uid == 0} {
      puts "skip: $id-2382 needs a folder that takes no new file, and for root every folder takes one"
      continue
    }
    set R($tag) [saved $tag $how]
    set sent [expr {$name eq {} ? $NONAME : [format $NOT $name $reason]}]
    check "$id-2382 Save, $what: one sentence in a box over the stimuli window names the cure, no file is written or made (the first file was written and nothing was said), the window still stands for its file, and the next Save and `Translate` write that file ($WHAT)" \
      [saved_got $R($tag)] [list 0 [list $F [list box $sent] [list {} 1 1 $ALL0] $F {} [list $F] [list [list $F] [list $F]] {} {}]]
    check "$id-2382-c THE SAME SENTENCE IS IN THE COMMAND WINDOW, once (the lines there that begin with NOT)" [lindex [line_of $R($tag) said] 1] [list $sent]
  }
  set R(s18) [saved s18 folder]
  set sent [format $NOT <fx>/ro {illegal operation on a directory}]
  check "S18-2382 Save, THE NAME OF A FOLDER THAT IS THERE: ONE box, the sentence of a file that could not be written (the question `Overwrite?` came first, a question with no good answer, and that sentence after its OK), nothing is written or made, the window's title is as it was, and the next Save and `Translate` name the window's file ($WHAT; then a second box; the title after; the lines of the Command window that begin with NOT)" \
    [list {*}[saved_got $R(s18)] [lindex [line_of $R(s18) second] 1] [lindex [line_of $R(s18) titles] 2] [lindex [line_of $R(s18) said] 1]] \
    [list 0 [list $F [list box $sent] [list {} 1 1 $ALL0] $F {} [list $F] [list [list $F] [list $F]] {} {}] {} [format $TITLE stimuli.tb $F] [list $sent]]
  set R(s10) [saved s10 bare]
  set B {<fx>/bare.stimuli}
  check "S10-2382 Save, A BARE NAME (no folder): the file is made BESIDE THE FILE THE WINDOW STANDS FOR, the folder the question's own line shows (it was made in the folder xschem works in), the first file is byte for byte as it was, and the window stands for the new file by its whole path: the next Save shows it and `Translate` is handed it ($WHAT)" \
    [saved_got $R(s10)] [list 0 [list $F {} [list [list $B] 1 1 [list $B $K $F]] $B {} [list $B] [list [list $B] [list $B]] {} {}]]
  ## S12: THE WINDOW OPENED AGAIN. Save under another name, Dismiss, the entry picked again:
  ## the window stands for the sheet's own stimuli file again.
  set S12 [child s12 gui {
xschem zoom_full ; update
set ::fin 0 ; set ::stage 0 ; set ::o {}
set steps {}
lappend steps {1} { set ::picked [menu_pick simulation {Utile Stimuli Editor (GUI)}] }
lappend steps {[winfo exists .inutile.buttons.save] && [winfo ismapped .inutile.buttons.save]} { wm geometry .inutile +700+20 ; update ; press .inutile.buttons.save }
lappend steps {[winfo exists .inutile_line.e1] && [winfo ismapped .inutile_line.e1]} { name_it 10 other.stimuli [file join $::fx other.stimuli] ; answer return ; set ::stage 1 }
lappend steps {$::stage == 1 && ![winfo exists .inutile_line] && [asked w 3]} { lappend ::o [cut [wm title .inutile]] ; press .inutile.buttons.dismiss }
lappend steps {![winfo exists .inutile]} { set ::stage 2 ; menu_pick simulation {Utile Stimuli Editor (GUI)} }
lappend steps {$::stage == 2 && [winfo exists .inutile.buttons.save] && [winfo ismapped .inutile.buttons.save]} { wm geometry .inutile +700+20 ; update ; lappend ::o [cut [wm title .inutile]] ; set ::stage 3 ; press .inutile.buttons.save }
lappend steps {$::stage == 3 && [winfo exists .inutile_line.e1] && [winfo ismapped .inutile_line.e1]} { lappend ::o [cut [.inutile_line.e1 get]] ; answer corner ; set ::stage 4 }
lappend steps {$::stage == 4 && ![winfo exists .inutile_line] && [asked w2 3]} { press .inutile.buttons.dismiss }
lappend steps {![winfo exists .inutile]} { set ::fin 1 }
lappend steps {$::fin} {
  sweep ; update
  rep [list again {*}$::o [there] $::g]
  rep [list real $::REAL $::picked $::notes]
  pointer_back
  leave
}
seq $steps
}]
  check "S12-2382 THE WINDOW OPENED AGAIN (Save under another name, Dismiss, the entry of the menu bar picked again): the window stands for the sheet's own stimuli file again, in its title and in its next Save's question ({status; {the title after the Save; the title of the window opened again; the name its Save's question shows; the stimuli files that are there; what the steps met}})" \
    [list [lindex $S12 0] [lrange [line_of $S12 again] 1 end]] [list 0 [list [format $TITLE other.stimuli $O] [format $TITLE stimuli.tb $F] $F $ALLO {}]]

  ## S13: THE STIMULI WINDOW CLOSED WHILE ITS Save's QUESTION STANDS (the question holds the
  ## pointer and the keys, so the window is closed here as its corner closes it, by script),
  ## the question then left by Return.
  set S13 [saved s13 gone]
  check "S13-2382 THE STIMULI WINDOW CLOSED WHILE ITS Save's QUESTION STANDS, the question then left by Return: one sentence in a box and in the Command window, no error box, nothing is written ({status; {the name the question shows; the box; {the files that hold the typed word; the first file is byte for byte as it was; the file that was there is as it was; the stimuli files that are there}; the stimuli window stands; what the steps met}; the lines of the Command window that begin with NOT})" \
    [list [lindex $S13 0] [lrange [line_of $S13 gone] 1 end] [lindex [line_of $S13 said] 1]] \
    [list 0 [list $F [list box {NOT saved: the stimuli window was closed while its question stood, and its text went with it. Nothing was written.}] [list {} 1 1 $ALL0] 0 {}] [list {NOT saved: the stimuli window was closed while its question stood, and its text went with it. Nothing was written.}]]

  set got {} ; set exp {}
  foreach {tag now} [list s1 $O s2 $O s3 $F s4 $F s5 $F s6 $K s7 $F s8 $F s9 $F s10 {<fx>/bare.stimuli}] {
    if {![info exists R($tag)]} continue
    lappend got [list $tag {*}[lrange [line_of $R($tag) titles] 1 end]]
    lappend exp [list $tag [format $TITLE stimuli.tb $F] [format $TITLE [file tail $now] $now]]
  }
  check "S11-2382 THE WINDOW'S TITLE NAMES THE FILE THE WINDOW STANDS FOR, its last part first: the file it was opened with, then the file a Save was given (the title named no file) ({the row's second xschem; the title at the opening; the title after the first Save}, each)" $got $exp

  ## L: `Reload`. The editor is opened, the word `zzz` is typed, `Reload` is pressed and the
  ## question answered by `how`; then `Save` is pressed and its question read and closed.
  set lbody {
set ::how {@HOW@}
xschem zoom_full ; update
set ::first0 [rbin [file join $::fx stimuli.tb]] ; set ::kept0 [rbin [file join $::fx kept.stimuli]]
set ::fin 0 ; set ::stage 0 ; set ::c0 [ciw_mark]
set steps {}
lappend steps {1} { set ::picked [menu_pick simulation {Utile Stimuli Editor (GUI)}] }
lappend steps {[winfo exists .inutile.buttons.load] && [winfo ismapped .inutile.buttons.load]} {
  wm geometry .inutile +700+20 ; update
  type_into .inutile.text zzz ; set ::stage 1
}
lappend steps {$::stage == 1} { press .inutile.buttons.load }
lappend steps {[winfo exists .inutile_line.e1] && [winfo ismapped .inutile_line.e1]} {
  set ::asked1 [cut [.inutile_line.e1 get]]
  switch -- $::how {
    other   { name_it 10 kept.stimuli [file join $::fx kept.stimuli] ; answer return }
    same    { answer return }
    missing { name_it 10 nofile.stimuli [file join $::fx nofile.stimuli] ; answer return }
    cancel  { name_it 10 kept.stimuli [file join $::fx kept.stimuli] ; answer cancel }
    escape  { name_it 10 kept.stimuli [file join $::fx kept.stimuli] ; answer escape }
    corner  { name_it 10 kept.stimuli [file join $::fx kept.stimuli] ; answer corner }
    bare    { name_it -1 kept.stimuli kept.stimuli ; answer return }
  }
  set ::stage 2
}
lappend steps {$::stage == 2 && ![winfo exists .inutile_line] && ([boxw] ne {} || [asked box 8])} { set ::box [boxsay] ; set ::stage 3 }
lappend steps {$::stage == 3 && [boxw] eq {}} {
  set ::shows [string map [list \n |] [.inutile.text get 1.0 {end - 1 chars}]] ; set ::title1 [cut [wm title .inutile]] ; set ::said [ciw_since $::c0]
  set ::stage 4 ; press .inutile.buttons.save
}
lappend steps {$::stage == 4 && [winfo exists .inutile_line.e1] && [winfo ismapped .inutile_line.e1]} { set ::asked2 [cut [.inutile_line.e1 get]] ; answer corner ; set ::stage 5 }
lappend steps {$::stage == 5 && ![winfo exists .inutile_line] && ([boxw] ne {} || [asked box2 5])} { set ::box2 [boxsay] ; press .inutile.buttons.dismiss }
lappend steps {![winfo exists .inutile]} { set ::fin 1 }
lappend steps {$::fin} {
  sweep ; update
  rep [list load $::asked1 $::box $::shows $::asked2 [there] $::g]
  rep [list titles $::title1]
  rep [list said $::said]
  rep [list real $::REAL $::picked $::notes]
  pointer_back
  leave
}
seq $steps
}
  proc loaded {tag how} { return [child $tag gui [string map [list @HOW@ $how] $::lbody]] }
  proc loaded_got {r} { return [list [lindex $r 0] [lrange [line_of $r load] 1 end]] }
  set LWHAT "{status; {the name the question shows; a box after it; the text the window shows then; the name the next Save's question shows; the stimuli files that are there; what the steps met}}"
  set L1 [loaded l1 other]
  check "L1-2382 Reload, THE NAME OF ANOTHER FILE: the window shows that file's text (it showed the first file's again) and stands for it: the next Save's question shows its name ($LWHAT)" \
    [loaded_got $L1] [list 0 [list $F {} kept| $K $ALL0 {}]]
  set L2 [loaded l2 same]
  check "L2-2382 A CONTROL, AS BEFORE: Reload, THE SAME NAME: the window shows its file's text again (what was typed is gone) and stands for it ($LWHAT)" \
    [loaded_got $L2] [list 0 [list $F {} first| $F $ALL0 {}]]
  set L3 [loaded l3 missing]
  set LNOT {NOT loaded: the stimuli file '<fx>/nofile.stimuli' could not be read (no such file or directory). The text in the window is as it was, and the window still stands for '<fx>/stimuli.tb'. Press Reload again and give the name of a file that is there.}
  check "L3-2382 Reload, THE NAME OF A FILE THAT IS NOT THERE: one sentence in a box over the stimuli window, the text in the window is as it was with what was typed (the first file was read again and nothing was said), no file is made, and the window still stands for its file ($LWHAT)" \
    [loaded_got $L3] [list 0 [list $F [list box $LNOT] "first|zzz" $F $ALL0 {}]]
  check "L3-2382-c THE SAME SENTENCE IS IN THE COMMAND WINDOW, once" [lindex [line_of $L3 said] 1] [list $LNOT]
  foreach {id tag how what} {
    L5 l5 cancel {ITS BUTTON Cancel}
    L6 l6 corner {ITS CORNER (the window manager's close)}
    L8 l8 escape {THE KEY Escape}
  } {
    set LR($tag) [loaded $tag $how]
    check "$id-2382 Reload, ANOTHER FILE'S NAME TYPED AND THE QUESTION LEFT BY $what: NOTHING is read, the text in the window is as it was with what was typed (the window's file was read again and what was typed went), nothing is said, the title is as it was and the window stands for its file ($LWHAT; then the title; the lines of the Command window that begin with NOT; where the question had no Cancel or took no Escape and was closed instead)" \
      [list {*}[loaded_got $LR($tag)] [lindex [line_of $LR($tag) titles] 1] [lindex [line_of $LR($tag) said] 1] [not_taken $LR($tag)]] [list 0 [list $F {} "first|zzz" $F $ALL0 {}] [format $TITLE stimuli.tb $F] {} {}]
  }
  set LR(l7) [loaded l7 bare]
  check "L7-2382 Reload, A BARE NAME (no folder) OF A FILE THAT IS BESIDE THE WINDOW'S FILE: that file is read (the name was looked for in the folder xschem works in, and a box said that it could not be read) and the window stands for it by its whole path ($LWHAT)" \
    [loaded_got $LR(l7)] [list 0 [list $F {} kept| $K $ALL0 {}]]
  check "L4-2382 THE TITLE AFTER A Reload NAMES THE FILE THAT WAS READ ({another file's name; the same name; a file that is not there})" \
    [list [lindex [line_of $L1 titles] 1] [lindex [line_of $L2 titles] 1] [lindex [line_of $L3 titles] 1]] \
    [list [format $TITLE kept.stimuli $K] [format $TITLE stimuli.tb $F] [format $TITLE stimuli.tb $F]]

  set real1 [line_of $R(s1) real]
  if {[lindex $real1 1] ne {1}} { puts "note: this display takes no real clicks and keys (tests/headless/real_keys.py): the buttons were pressed and the names put in by Tk's own events" }
  set all {} ; foreach tag [lsort -dictionary [array names R]] { lappend all $tag $R($tag) }
  foreach {tag r} [concat $all [list s12 $S12 s13 $S13 l1 $L1 l2 $L2 l3 $L3 l5 $LR(l5) l6 $LR(l6) l7 $LR(l7) l8 $LR(l8)]] {
    set rl [line_of $r real]
    if {[lindex $rl 2] ne {real} || [llength [lindex $rl 3]]} { puts "note: $tag: the menu's entry by `[lindex $rl 2]`; [lindex $rl 3] (made by Tk's own events there)" }
  }
} err]} {
  check "the rows of the display ran to their end" $err {}
}

# nothing of this suite is left behind
set left {}
foreach tag $::children {
  foreach p [glob -nocomplain -directory [file join $S $tag tmp] *] { lappend left $p }
  foreach p [glob -nocomplain -directory [file join $S $tag fx] *.autosave* .*.autosave* *~.sch *~.sym] { lappend left $p }
  if {[rbin [file join $S $tag fx tb.sch]] ne [rbin [file join $FX tb.sch]]} { lappend left "$tag: tb.sch is not what this suite wrote" }
}
foreach p [glob -nocomplain -directory [test_startup_dir] *.stimuli] { lappend left $p }
check "Z-2382 nothing is left behind: no undo folder of a second xschem, no autosave file beside a fixture's sheet, every second xschem's sheet is what this suite wrote, and no stimuli file is in the folder this suite was started in" $left {}
if {!$::home_is_test} {
  puts "skip: H-2382 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "H-2382 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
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
