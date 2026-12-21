## test_image_put_down_gets_its_lines_2367.tcl -- issue 2367: an image that was put down gets
## lines in the session log that make it again.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_image_put_down_gets_its_lines_2367
##
## WHAT THE USER MET. Tools > `Insert JPG/PNG/SVG image`, a file chosen, the image put down by
## a click. The session log held the comment of a thing that cannot be recorded: the log
## given again had no image.
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display
## (or with none), under `timeout`. The file chooser is stood in for and counts how often it
## was asked. The image is this suite's own (one pixel), in its scratch folder.
##
## N  (every arm) the lines written by hand, given again without a display
## P  the image put down after the Tools menu's entry and after the Command palette's: the
##    commands the log gains, the image on the sheet; that log given again with a display
##    (the chooser left by Cancel, and answered) and with none
## S  a rectangle selected before the door: given again it keeps its layer
## G  a graph put down keeps the comment, and so does a screen grab (its picture is in no file)
## Q  an image whose file's name is data (a space, a `$`, brackets with a command, a brace
##    with no partner), put down on a sheet that holds an image already: the rectangle's line
##    is one command, word by word, at the last place of its layer's list; given again it
##    makes that rectangle and runs nothing
## M  a second thing selected beside the image at the put-down: the comment, no line
## B  a graph is put down before the image (it keeps the comment): the image's lines begin
##    with the reading of the place before its own; that log given again stops at the reading
##    with the session's layer current
## N2 to N5 (every arm) what a replay does at a place that is not there: `select` selects
##    nothing and the replay goes on; the image's `rect` line stops it and leaves the image's
##    layer current (a log written before the reading line); the reading line first stops it
##    before the layer is turned; with the place there the lines run to their end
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
set S [test_scratch image_put_down_2367]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2367_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2367_WHY)] || $::env(A2367_WHY) eq {}} { return }
  set f [open $::env(A2367_WHY) a] ; puts $f $s ; close $f
}

## THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM. Every second xschem has a home of
## its own inside its own folder, and this suite's own xschem keeps no window places. The
## listing is taken of a TEST home only; the top-level file `lane.display` is a whole
## regression's own (its display lane writes it while a suite runs) and is left out.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
  if {!$::home_is_test} { return {} }
  set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
      if {[file tail $p] in {. ..} || [string first $::S [file normalize $p]] == 0} continue
      if {$d eq $home && [file tail $p] eq {lane.display}} continue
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

# THE FIXTURE: an empty sheet and an image of one pixel
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
wfile [file join $FX img.sch] $head
set IMG [file join $FX dot.png]
set f [open $IMG w] ; fconfigure $f -translation binary
puts -nonewline $f [binary decode base64 {iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==}]
close $f
wfile [file join $FX library.defs] "DEFINE devices [file join $repo xschem_libs_newsym devices]"
proc fxfiles {} { set o {} ; foreach p [lsort [glob -nocomplain -directory $::FX *]] { lappend o [file tail $p] [expr {[file isfile $p] ? [rbin $p] : {not a file}}] } ; return $o }
set FX0 [fxfiles]
set RC [file join $S rc] ; wfile $RC "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0"

# A SECOND XSCHEM: `mode` gui (on this suite's display) or nogui (no display at all); `log` 1
# for a session log of its own in <folder>/logdir. Answers {status, report lines}.
set ::children {}
proc child {tag mode log body {from {}}} {
  set dir [file join $::S $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already" }
  file mkdir $dir ; file mkdir [file join $dir home]
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @FROM@ $from @S@ $::S] {
set d {@DIR@} ; set fx {@FX@} ; set from {@FROM@} ; set S {@S@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc ::store_geom {args} {}
set ::bgerrs {} ; proc bgerror {m} { lappend ::bgerrs [string range [string map [list \n { }] $m] 0 80] }
proc pause {ms} { set ::paused 0 ; after $ms {set ::paused 1} ; vwait ::paused }
proc cut {s} { return [string map [list $::fx/ {<fx>/} $::d/ {<d>/} $::S/ {<s>/} \n { | }] $s] }
# the file chooser, stood in for: it answers ::answer and counts how often it was asked
set ::asked 0 ; set ::answer {}
catch {rename ::tk_getOpenFile {}}
proc ::tk_getOpenFile {args} { incr ::asked ; return $::answer }
# the sheet's rectangles of a layer: for each its index, the two tokens that make it an image
# and whether it holds the image's data; what is selected, as {type layer index}
proc rects {c} {
  set o {}
  for {set i 0} {$i < [xschem get rects $c]} {incr i} {
    lappend o [list $i [xschem getprop rect $c $i flags] [cut [xschem getprop rect $c $i image]] [expr {[xschem getprop rect $c $i image_data] ne {}}]]
  }
  return $o
}
proc sel {} { set o {} ; foreach e [xschem objects -selected] { lappend o [list [dict get $e type] [dict get $e layer] [dict get $e index]] } ; return $o }
# the records of the image layer's rectangles as a save writes them (a scratch file of this
# xschem's own folder): the coordinates
proc saved {} {
  set p [file join $::d saved.sch] ; set o {}
  catch {xschem saveas $p schematic}
  catch { set f [open $p r] ; foreach l [split [read $f] \n] { if {[string match {B 2 *} $l]} { lappend o [lrange [split $l] 2 5] } } ; close $f }
  return $o
}
proc leave {} {
  catch { foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } } }
  catch { xschem set_modify 0 }
  exit 0
}
proc log_size {} { return [file size [xschem get actionlog_filename]] }
# what the log gained, command by command (a word that holds line ends makes one command of
# several lines)
proc cmds_since {n0} {
  set o {} ; set cur {}
  set f [open [xschem get actionlog_filename] r] ; seek $f $n0 ; set new [read $f] ; close $f
  foreach l [split $new \n] {
    if {$cur eq {} && [string trim $l] eq {}} continue
    append cur $l
    if {[info complete $cur]} { lappend o [cut [string trim $cur]] ; set cur {} } else { append cur \n }
  }
  if {$cur ne {}} { lappend o [cut $cur] }
  return $o
}
proc again {answer} {
  set ::answer $answer ; set ::asked 0
  set rc [catch {replay_action_log_run $::from} r] ; catch {update}
  # the image's rectangle is made with its draw off, and the picture's data is read at the
  # first redraw that SHOWS the image: the whole sheet is shown once
  catch {xschem zoom_full} ; catch {update} ; catch {pause 300}
  return [list $rc $::asked [rects 2] [sel] [xschem get rects 4] [xschem get rectcolor] [saved]]
}
if {[info commands winfo] ne {}} {
  catch {rename ::tk_messageBox ::tk_messageBox_child}
  proc ::tk_messageBox {args} { return ok }
  catch {rename ::ask_save ::ask_save_child}
  proc ::ask_save {args} { return no }
  proc scr {x y} {
    set xo [xschem get xorigin]; set yo [xschem get yorigin]; set zm [xschem get zoom]
    list [expr {int(round(($x+$xo)/$zm))}] [expr {int(round(($y+$yo)/$zm))}]
  }
  proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e ; set ::cli_opt_pipe 0
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end ; $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
    if {[llength $::ciw_history] == $n} { ciw_exec }
  }
  # the door: the entry of the menu bar, or the entry run from the Command palette
  proc door {door menu label} {
    switch -- $door {
      menu {
        set m .menubar.$menu ; set idx -1 ; set last [$m index end]
        for {set i 0} {$i <= $last} {incr i} { if {![catch {$m entrycget $i -label} l] && $l eq $label} { set idx $i } }
        $m invoke $idx
      }
      palette {
        set id {} ; foreach r $::action_table { if {[dict exists $r label] && [dict get $r label] eq $label} { set id [dict get $r id] } }
        command_palette . ; update
        set ::palette_query $label ; palette_refilter
        set at -1 ; set i 0
        foreach r $::palette_rows { if {[dict get $r id] eq $id} { set at $i ; break } ; incr i }
        if {$at < 0} { error "the palette does not list {$id}" }
        .cmd_palette.l selection clear 0 end ; .cmd_palette.l selection set $at ; .cmd_palette.l activate $at
        palette_run
      }
    }
    update
  }
  # the thing in hand is put down: the pointer goes to a place of the sheet, a click
  proc put_down {x y} {
    lassign [scr $x $y] sx sy
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; update
    xschem callback .drw 4 $sx $sy 0 1 0 0 ; update
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update ; pause 300
  }
  # one session: the door, the chooser answered with the image, the image put down
  proc session {door} {
    set ::answer [file join $::fx dot.png] ; set ::asked 0
    set n0 [log_size]
    set rc [catch {door $door tools {Insert JPG/PNG/SVG image}} e]
    catch {destroy .cmd_palette} ; update
    set inhand [expr {([xschem get ui_state] & 16384) != 0}]
    put_down 300 -400
    rep [list s $door $rc [string range $e 0 60] $inhand $::asked [cmds_since $n0] [rects 2] [sel] [xschem get rectcolor] $::bgerrs]
  }
  catch {ciw_create} ; update
}
xschem load [file join $fx img.sch]
catch {update}
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec env]
  if {$mode eq {nogui}} { lappend cmd -u DISPLAY }
  lappend cmd HOME=[file join $dir home] timeout 150 [info nameofexecutable]
  if {$mode eq {nogui}} { lappend cmd --nogui }
  lappend cmd --pipe -q --norecent --rcfile $::RC
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  why "== $tag ($mode): status $st\n   report: [join $rep "\n           "]\n   output: [string range [string trim [rbin [file join $dir out.txt]]] end-700 end]"
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::S $tag logdir] *] 0] }
proc line_of {r key} { foreach l [lindex $r 1] { if {[lindex $l 0] eq $key} { return $l } } ; return {} }

# the lines of an image that was put down at 200 -500 (its upper left corner), with the layer
# 4 current, as the first rectangle of the image layer
set PROPS "flags=image,unscaled\nalpha=0.8\nimage=\"$IMG\"\n"
set LINES [list {xschem unselect_all} {xschem set rectcolor 2} [list xschem rect 200 -500 201 -499 0 $PROPS 0] {xschem set rectcolor 4} {xschem select rect 2 0}]
set LINESC {{xschem unselect_all} {xschem set rectcolor 2} {xschem rect 200 -500 201 -499 0 {flags=image,unscaled | alpha=0.8 | image="<fx>/dot.png" | } 0} {xschem set rectcolor 4} {xschem select rect 2 0}}
set ONEIMG0 {{0 image,unscaled <fx>/dot.png 0}} ; set ONEIMG1 {{0 image,unscaled <fx>/dot.png 1}}
set AT {{200 -500 201 -499}}
set AGAIN "rep \[list again {*}\[again {}\]\]\nleave"

## N (every arm): the lines written by hand, given again without a display
set HANDLOG [file join $S hand.log] ; wfile $HANDLOG [join $LINES \n]
set r [child n1 nogui 0 $AGAIN $HANDLOG]
check "N1-2367 THE LINES OF AN IMAGE GIVEN AGAIN WHERE NO DISPLAY IS (written by hand): one rectangle of the image layer names the image's file at the place the lines say, it is the selection, and the layer that was current is current again ({status; {raised; times the chooser was asked; the image layer's rectangles; selected; rectangles of layer 4; the current layer; the coordinates}})" \
  [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 0 $ONEIMG0 {{rect 2 0}} 0 4 $AT]]

## N2 to N5 (every arm): a place that is not there, at a replay
set AGAIN2 "set rc \[catch {replay_action_log_run \$::from} r\] ; catch {update}\nrep \[list again \$rc \[xschem get rects 2\] \[sel\] \[xschem get rectcolor\] \[xschem get wires\]\]\nleave"
set g [file join $S hand2.log] ; wfile $g "xschem select rect 2 5\nxschem wire 0 -1700 100 -1700"
set r [child n2 nogui 0 $AGAIN2 $g]
check "N2-2367 `xschem select rect` AT A PLACE THAT IS NOT THERE, GIVEN AGAIN (written by hand, a wire after it): nothing is selected, nothing is said, and the replay goes on to the wire ({status; {raised; rectangles of the image layer; selected; the current layer; wires}})" \
  [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 0 {} 4 1]]
set g [file join $S hand3.log] ; wfile $g "[join [lreplace $LINES 2 2 [list xschem rect 200 -500 201 -499 1 $PROPS 0]] \n]\nxschem wire 0 -1700 100 -1700"
set r [child n3 nogui 0 $AGAIN2 $g]
check "N3-2367 THE IMAGE'S LINES AS A LOG WRITTEN BEFORE THE READING LINE HOLDS THEM, GIVEN AGAIN WHERE THE LAYER'S LIST IS SHORTER THAN IN THE SESSION (written by hand: the line names place 1 and the sheet holds no rectangle of that layer, as behind a graph or a screen grab, which keep the comment): the replay stops at the `rect` line, no later line is carried out, no rectangle is made, and the image's layer is left current ({status; {raised; rectangles of the image layer; selected; the current layer; wires}})" \
  [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 0 {} 2 0]]
# the lines of an image at place 1 as they are written now, a wire before them and one after
set WB {xschem wire 0 -1600 100 -1600} ; set WA {xschem wire 0 -1700 100 -1700}
set LINES1 [list {xschem unselect_all} {xschem getprop rect 2 0 flags} {xschem set rectcolor 2} [list xschem rect 300 -500 301 -499 1 $PROPS 0] {xschem set rectcolor 4} {xschem select rect 2 1}]
set g [file join $S hand4.log] ; wfile $g "$WB\n[join $LINES1 \n]\n$WA"
set r [child n4 nogui 0 $AGAIN2 $g]
check "N4-2367 THE SAME WITH THE READING LINE FIRST (written by hand: a wire, the reading of place 0, the image's lines for place 1, a wire; no rectangle of that layer on the sheet): the replay stops at the reading, BEFORE the layer is turned: the layer that was current is current, no rectangle is made, the wire before is drawn and the wire after is not ({status; {raised; rectangles of the image layer; selected; the current layer; wires}})" \
  [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 0 {} 4 1]]
set g [file join $S hand5.log] ; wfile $g "[join [lrange $LINES 1 3] \n]\n$WB\n[join $LINES1 \n]\n$WA"
set r [child n5 nogui 0 $AGAIN2 $g]
check "N5-2367 THE READING LINE FIRST AND THE PLACE THERE (written by hand: an image made first, then the same lines): the lines run to their end, the second image is made at its place and is the selection, the layer that was current is current, both wires are drawn ({status; {raised; rectangles of the image layer; selected; the current layer; wires}})" \
  [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 2 {{rect 2 1}} 4 2]]

if {!$GUI} {
  puts "skip: P-2367 S-2367 G-2367 Q-2367 B-2367 M-2367 an image put down by a hand in a second xschem on the display (no display: the menu, the palette and the pointer are the display's)"
} elseif {[catch {
  # what each door leaves before the image's lines: nothing. Since issue 2373 the menu's
  # pick, back with the image in hand, writes no line of its own (it wrote the entry's
  # command, and the put-down then gave that start up before its own lines)
  set BEFORE {menu {} palette {}}
  # how often the chooser is asked when that log is given again: never
  set ASKS {menu 0 palette 0}
  foreach d {menu palette} {
    set r [child s_$d gui 1 "session $d\nleave"]
    set l [line_of $r s]
    check "P-2367-$d AN IMAGE PUT DOWN (the door: $d): the log gains the lines that make it again, the image is on the sheet and is the selection ({status; raised; in hand after the door; times the chooser was asked; the commands gained; the image layer's rectangles; selected; the current layer; errors in the background})" \
      [list [lindex $r 0] [lindex $l 2] [lindex $l 4] [lindex $l 5] [lindex $l 6] [lindex $l 7] [lindex $l 8] [lindex $l 9] [lindex $l 10]] \
      [list 0 0 1 1 [concat [dict get $BEFORE $d] $LINESC] $ONEIMG1 {{rect 2 0}} 4 {}]
    set g [file join $S again_$d.log] ; wfile $g [rbin [logfile s_$d]]
    set r [child rd_$d gui 0 $AGAIN $g]
    check "P-2367-$d-again THAT SESSION'S LOG GIVEN AGAIN WITH A DISPLAY (a chooser that comes is left by Cancel): one image at the session's place, selected ({status; {raised; times the chooser was asked; the image layer's rectangles; selected; rectangles of layer 4; the current layer; the coordinates}})" \
      [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 [dict get $ASKS $d] $ONEIMG1 {{rect 2 0}} 0 4 $AT]]
    set r [child rn_$d nogui 0 $AGAIN $g]
    check "P-2367-$d-nodisplay THE SAME LOG GIVEN AGAIN WHERE NO DISPLAY IS: one image at the session's place, selected ({status; {raised; the image layer's rectangles; selected; rectangles of layer 4; the current layer; the coordinates}})" \
      [list [lindex $r 0] [lreplace [lrange [line_of $r again] 1 end] 1 1]] [list 0 [list 0 $ONEIMG0 {{rect 2 0}} 0 4 $AT]]
  }
  set r [child rd_menu_file gui 0 "rep \[list again {*}\[again \[file join \$fx dot.png\]\]\]\nleave" [file join $S again_menu.log]]
  check "P-2367-menu-answered THE MENU SESSION'S LOG GIVEN AGAIN WITH AN ANSWER AT HAND FOR A CHOOSER: no chooser comes (the log holds no line that opens one) and the lines make the one image ({status; {raised; times the chooser was asked; the image layer's rectangles; selected; rectangles of layer 4; the current layer; the coordinates}})" \
    [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 0 $ONEIMG1 {{rect 2 0}} 0 4 $AT]]

  ## S: a rectangle of layer 4 is the selection when the door is taken
  set r [child sel gui 1 {
ciw_type {xschem rect 0 0 50 50} ; update
ciw_type {xschem select rect 4 0} ; update
rep [list before [sel] [xschem get rects 4]]
session palette
leave
}]
  set g [file join $S again_sel.log] ; wfile $g [rbin [logfile sel]]
  set r2 [child rd_sel gui 0 $AGAIN $g]
  check "S-2367 A RECTANGLE WAS THE SELECTION WHEN THE DOOR WAS TAKEN: the session let it go, and the log given again leaves it on its layer and selects the image alone ({the session: status, selected before, selected after; given again: status, {raised; times asked; the image layer's rectangles; selected; rectangles of layer 4; the current layer; the coordinates}})" \
    [list [lindex $r 0] [lindex [line_of $r before] 1] [lindex [line_of $r s] 8] [lindex $r2 0] [lrange [line_of $r2 again] 1 end]] \
    [list 0 {{rect 4 0}} {{rect 2 0}} 0 [list 0 0 $ONEIMG1 {{rect 2 0}} 1 4 $AT]]

  ## G: a graph comes through the same arm and keeps the comment
  set r [child graph gui 1 {
set n0 [log_size]
catch {xschem add_graph} ; update
set inhand [expr {([xschem get ui_state] & 16384) != 0}]
put_down 300 -400
rep [list g $inhand [lsearch -all -inline -glob [cmds_since $n0] {#*}] [llength [lsearch -all -inline -glob [cmds_since $n0] {xschem rect *}]] [xschem get rects 2]]
leave
}]
  check "G-2367 A GRAPH PUT DOWN keeps the comment of a thing that is not recorded and gets no line of a rectangle ({status; in hand after the door; the comments gained; lines of a rectangle; rectangles of the graph's layer})" \
    [list [lindex $r 0] [lrange [line_of $r g] 1 end]] [list 0 [list 1 {{# place symbol pin (pin not cleanly recordable)}} 0 1]]

  ## G2: a screen grab comes through the same arm; its picture is in no file. The grab reads
  ## the real pointer, which is warped between the events and put back where it stood.
  set r [child grab gui 1 {
lassign [winfo pointerxy .] px py
set n0 [log_size]
catch {xschem grabscreen}
event generate .drw <Motion> -warp 1 -x 200 -y 200 ; update ; after 150 ; update
xschem callback .drw 4 200 200 0 1 0 0 ; update
event generate .drw <Motion> -warp 1 -x 320 -y 290 ; update ; after 150 ; update
xschem callback .drw 6 320 290 0 0 0 256 ; update
xschem callback .drw 5 320 290 0 1 0 256 ; update
set inhand [expr {([xschem get ui_state] & 16384) != 0}]
put_down 300 -400
set c [cmds_since $n0]
rep [list g $inhand [lsearch -all -inline -glob $c {#*}] [llength [lsearch -all -inline -glob $c {xschem rect *}]] [llength [rects 2]] [lindex [rects 2] 0 1] [lindex [rects 2] 0 2]]
event generate . <Motion> -warp 1 -x [expr {$px - [winfo rootx .]}] -y [expr {$py - [winfo rooty .]}] ; update
leave
}]
  check "G2-2367 A SCREEN GRAB PUT DOWN, whose picture is in no file, keeps the comment and gets no line of a rectangle ({status; in hand after the grab; the comments gained; lines of a rectangle; rectangles of the image layer; its flags; its file})" \
    [list [lindex $r 0] [lrange [line_of $r g] 1 end]] [list 0 [list 1 {{# place symbol pin (pin not cleanly recordable)}} 0 1 image,unscaled {}]]

  ## Q: the file's name is data; the sheet holds an image already
  set QD [file join $S {im g $PWN [set ::PWN 1]}] ; file mkdir $QD
  set QIMG [file join $QD "un\{bal.png"] ; file copy $IMG $QIMG
  set QPROPS [string map [list $S/ <s>/ \n { | }] "flags=image,unscaled\nalpha=0.8\nimage=\"$QIMG\"\n"]
  set QPRE {
# the one command of the log's new text that makes a rectangle, read as a list: {its words;
# the place it names; its attributes}
proc rectline {n0} {
  set f [open [xschem get actionlog_filename] r] ; seek $f $n0 ; set new [read $f] ; close $f
  set cur {} ; set o {none}
  foreach l [split $new \n] {
    if {$cur eq {} && [string trim $l] eq {}} continue
    append cur $l
    if {![info complete $cur]} { append cur \n ; continue }
    if {[string match {xschem rect *} $cur] && ![catch {llength $cur} n]} { set o [list $n [lindex $cur 6] [cut [lindex $cur 7]]] }
    set cur {}
  }
  return $o
}
# the commands of the log's new text in their order, each by its second word (a comment is
# left out), and the commands among them that read a rectangle's place
proc order {n0} {
  set f [open [xschem get actionlog_filename] r] ; seek $f $n0 ; set new [read $f] ; close $f
  set cur {} ; set o {} ; set rd {}
  foreach l [split $new \n] {
    if {$cur eq {} && [string trim $l] eq {}} continue
    append cur $l
    if {![info complete $cur]} { append cur \n ; continue }
    if {[string index [string trim $cur] 0] ne {#} && ![catch {lindex $cur 1} w]} { lappend o $w }
    if {[string match {xschem getprop *} $cur]} { lappend rd [string trim $cur] }
    set cur {}
  }
  return [list $o $rd]
}
}
  set ORDER1 {{unselect_all getprop set rect set select} {{xschem getprop rect 2 0 flags}}}
  set r [child q_name gui 1 "$QPRE\nsession palette\nset ::answer [list $QIMG] ; set ::asked 0\nset n0 \[log_size\]\ndoor palette tools {Insert JPG/PNG/SVG image} ; catch {destroy .cmd_palette} ; update\nput_down 600 -400\nrep \[list q \[rectline \$n0\] \[order \$n0\] \[xschem get rects 2\] \[sel\] \[xschem get rectcolor\] \[info exists ::PWN\] \$::bgerrs\]\nleave"]
  check "Q-2367-1 AN IMAGE WHOSE FILE'S NAME IS DATA (a space, a `\$`, brackets with a command, a brace with no partner), PUT DOWN ON A SHEET THAT HOLDS AN IMAGE ALREADY: the rectangle's line is one command of nine words whose attributes name the file, it names the LAST place of its layer's list, the lines begin with the reading of the place before it (after the selection is let go and before the layer is turned), the image is the selection, and nothing of the name ran ({status; {words; the place; the attributes}; {the commands in their order; the reading}; rectangles of the image layer; selected; the current layer; the name's command ran; errors in the background})" \
    [list [lindex $r 0] [lrange [line_of $r q] 1 end]] [list 0 [list [list 9 1 $QPROPS] $ORDER1 2 {{rect 2 1}} 4 0 {}]]
  set g [file join $S again_q.log] ; wfile $g [rbin [logfile q_name]]
  set r [child qn_name nogui 0 "set rc \[catch {replay_action_log_run \$::from} r\] ; catch {update}\nset o {} ; for {set i 0} {\$i < \[xschem get rects 2\]} {incr i} { lappend o \[cut \[xschem getprop rect 2 \$i image\]\] }\nrep \[list again \$rc \$o \[sel\] \[xschem get rectcolor\] \[info exists ::PWN\]\]\nleave" $g]
  check "Q-2367-2 THAT LOG GIVEN AGAIN WHERE NO DISPLAY IS: the two rectangles name the two files, the second is the selection, the layer that was current is current, nothing of the name ran ({status; {raised; the files the rectangles name; selected; the current layer; the name's command ran}})" \
    [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 [list <fx>/dot.png [string map [list $S/ <s>/] $QIMG]] {{rect 2 1}} 4 0]]

  ## B: a graph is put down before the image; it keeps the comment, so that log given again
  ## has no rectangle of the image's layer when it comes to the image
  set r [child b_graph gui 1 "$QPRE\ncatch {xschem add_graph} ; update\nput_down 300 -400\nset ::answer \[file join \$::fx dot.png\] ; set ::asked 0\nset n0 \[log_size\]\ndoor palette tools {Insert JPG/PNG/SVG image} ; catch {destroy .cmd_palette} ; update\nput_down 600 -400\nset o \[order \$n0\]\nciw_type {xschem wire 0 -1700 100 -1700} ; update\nrep \[list b \$o \[xschem get rects 2\] \[sel\] \[xschem get rectcolor\] \[xschem get wires\] \$::bgerrs\]\nleave"]
  check "B-2367-1 AN IMAGE PUT DOWN AFTER A GRAPH (the graph is the first rectangle of the image's layer, the image the second), then a wire: the image's lines begin with the reading of the graph's place, written before the layer is turned ({status; {the commands in their order; the reading}; rectangles of the image layer; selected; the current layer; wires; errors in the background})" \
    [list [lindex $r 0] [lrange [line_of $r b] 1 end]] [list 0 [list $ORDER1 2 {{rect 2 1}} 4 1 {}]]
  set g [file join $S again_b.log] ; wfile $g [rbin [logfile b_graph]]
  set r [child bn_graph nogui 0 $AGAIN2 $g]
  check "B-2367-2 THAT LOG GIVEN AGAIN WHERE NO DISPLAY IS (the graph kept the comment, so no rectangle of that layer is there): the replay stops at the reading, the layer that was current in the session is current, no rectangle is made and the wire after the image is not drawn ({status; {raised; rectangles of the image layer; selected; the current layer; wires}})" \
    [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 0 {} 4 0]]

  ## M: a second thing is selected beside the image when it is put down
  set r [child two gui 1 {
ciw_type {xschem rect 0 0 50 50} ; update
set ::answer [file join $::fx dot.png] ; set ::asked 0
door palette tools {Insert JPG/PNG/SVG image} ; catch {destroy .cmd_palette} ; update
set inhand [expr {([xschem get ui_state] & 16384) != 0}]
xschem select rect 4 0 ; update
set before [sel]
set n0 [log_size]
put_down 300 -400
set c [cmds_since $n0]
rep [list m $inhand $before [lsearch -all -inline -glob $c {#*}] [llength [lsearch -all -inline -glob $c {xschem rect *}]] [llength [lsearch -all -inline -glob $c {xschem select rect *}]] [sel]]
leave
}]
  check "M-2367 A SECOND THING SELECTED BESIDE THE IMAGE AT THE PUT-DOWN (a rectangle of layer 4, selected by script while the image is in hand): the lines of an image are written for an image that is the ONE selection only; this put-down keeps the comment of a thing that is not recorded ({status; in hand after the door; selected at the put-down; the comments gained; lines of a rectangle; lines that select a rectangle; selected after})" \
    [list [lindex $r 0] [lrange [line_of $r m] 1 end]] [list 0 [list 1 {{rect 2 0} {rect 4 0}} {{# place symbol pin (pin not cleanly recordable)}} 0 0 {{rect 2 0} {rect 4 0}}]]
} err]} {
  check "the rows of the display ran to their end" $err {}
}

# nothing of this suite is left behind
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $S $tag tmp] *] { lappend left $p } }
foreach p [glob -nocomplain -directory $FX *.autosave* .*.autosave* *~.sch] { lappend left $p }
if {[fxfiles] ne $FX0} { lappend left {the fixture's files are not what this suite wrote} }
check "Z-2367 nothing is left behind: no undo folder of a second xschem, no autosave file beside the fixture's sheet, and the fixture's files (the image among them) are what this suite wrote" $left {}
if {!$::home_is_test} {
  puts "skip: H-2367 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "H-2367 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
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
