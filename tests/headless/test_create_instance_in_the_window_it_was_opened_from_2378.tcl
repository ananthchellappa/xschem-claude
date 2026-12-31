## test_create_instance_in_the_window_it_was_opened_from_2378.tcl -- issue 2378: the Create
## Instance form puts the symbol in hand in the tab or window it was opened from, not in
## whatever window the pointer crossed on its way to the form.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_create_instance_in_the_window_it_was_opened_from_2378
##
## WHAT WAS MET. The form is a window of its own, and every arming called `xschem place_symbol`
## for whatever window was current. Opened from one window by the key, the pointer crossing
## another window's sheet on its way to the form: the symbol was in hand in that other window,
## none followed the pointer back in the window of the key, the first click there dropped
## nothing, and afterwards each sheet held a symbol in hand. Escape typed in the form gave up
## one of them. In a window of its own the form armed no next symbol after a drop, and Escape
## typed in that window's sheet left the form up.
##
## N  one window, as before: the form's words, the drop and the next symbol, Escape; a sheet
##    loaded into the window and a way down in it with the form up.
## A  two windows, a REAL pointer: the key in the main window, the pointer across the other
##    window to the form, the fields typed, back, one click. The files after a Save. Escape
##    typed in the form. The recursion test reads the stack of the window of the key.
## B  the form opened in the other window and used there: the next symbol after a drop, Escape
##    typed in its sheet; the form opened again from another window moves there.
## R  nothing armed, one sentence in the form: the window of the key closed; another tab in
##    front of it; a command under way in the window in front; in the window of the key; a move
##    in hand in the window in front. The way out each sentence names, and the pointer back
##    in the form's own sheet: the symbol is in hand again without a key or a click.
## D  a symbol the form had in hand BEFORE such a sentence: given up, and the cell the fields
##    name now armed, the moment the pointer is back in the form's window; the form closed in
##    that moment; a move of the designer's own in the form's window is left alone.
## X  the form's tab made a window of its own with a symbol in hand; the form's sheet closed
##    by the main window's close button; a visit whose script raises.
## P  a press on the window's toolbar while the form owes there: the form's symbol of before
##    is given up before the command begins, and a symbol of the designer's own stays in hand
##    at the pointer's return; a press that is refused pays nothing.
## Q  the form's tab in front again with the pointer at rest in the sheet (the tab in front
##    closed by its key; a typed switch): the first press puts nothing down, the next click
##    puts down what the fields say.
## E  Escape typed in the form's field leaves a move that rides in another window in hand.
## K  a KEY typed in the sheet while the form owes there (its tab in front again, the pointer
##    at rest): the Insert key and a symbol of the designer's own; Escape; the form's own key;
##    a key that is only a modifier.
## G  the press that pays is used up whole: the right button as that press.
## J  an Enter of the pointer coming in (generated) and a press at the same place with no
##    motion between; the same with one motion between.
## H  a real hand (real keys, a real pointer): the form by its key, the tab bar's ` + `, one
##    click in the new tab, Ctrl-W with the pointer at rest, the left button held and let go.
## T  tabs in one window: opened in a tab and used in that tab, as before.
## L  with the session log on: the lines of a placement are the same whether the pointer
##    crossed another window or not.
##
## Every wait is a poll with a bound. No sheet outside the suite's own scratch folder is saved.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
  flush stdout
}
proc t_finish {} {
  global fail npass
  catch {xschem fluid_trace stop}
  catch {destroy .ciform}
  catch { foreach e [xschem windows] { catch { xschem new_schematic switch [lindex $e 0] ; xschem set semaphore 0 ; xschem abort_operation ; xschem set_modify 0 } } }
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
  } else {
    puts "RESULT: $fail FAILED ($npass passed)"
  }
  flush stdout
  exit [expr {$fail == 0 ? 0 : 1}]
}
set no_recent_files 1
set ::autosave_backup 0
set S [test_scratch ciform_2378]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { file mkdir [file dirname $p] ; set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
proc ::store_geom {args} {}
proc t_until {script {ms 8000}} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    catch {update}
    if {![catch {uplevel #0 $script} r] && $r} { return 1 }
    after 20
  }
  return 0
}

# THE FIXTURE, in the suite's own folder: a library with one cell (a symbol and a schematic),
# and sheets of one resistor each
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx]
wfile [file join $FX tlib dev symbol dev.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=X1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=P dir=inout}"
wfile [file join $FX tlib dev schematic dev.sch] "$head\nC {devices/iopin.sym} 0 0 0 0 {name=p1 lab=P}"
set FDEV [file join $FX tlib dev schematic dev.sch]
wfile [file join $FX tlib dev2 symbol dev2.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=Y1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=P dir=inout}"
wfile [file join $FX tlib dev3 symbol dev3.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=Z1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=P dir=inout}"
set SYM3 [file join $FX tlib dev3 symbol dev3.sym]
wfile [file join $FX library.defs] "DEFINE tlib [file join $FX tlib]"
set ::XSCHEM_LIBRARY_DEFS [file join $FX library.defs]
proc t_sheets {} {
  foreach n {A B C D} {
    wfile [file join $::FX sheet$n.sch] "$::head\nN 100 -100 200 -100 {lab=NET$n}\nC {devices/res.sym} 100 -70 0 0 {name=R$n value=1k}"
    set ::F$n [file join $::FX sheet$n.sch]
  }
}
t_sheets
proc cur {} { return [xschem get current_win_path] }
proc front {} { return [xschem get drw_front_win] }
proc sheet {} { return [file tail [xschem get schname]] }
proc ctxs {} { set o {} ; foreach e [xschem windows] { lappend o [lindex $e 0] } ; return $o }
proc is_tab {w} { foreach e [xschem windows] { if {[lindex $e 0] eq $w} { return [expr {[lindex $e 1] eq {.}}] } } ; return 0 }
## something of the tab or window $w is read by a visit; the caller's window is current again
## (a tab is left the way the tab menu leaves one it only looked at)
proc in_win {w script} {
  set c [cur]
  set q {} ; catch {set q $::tctx::tab_queue}
  if {$c ne $w} { xschem new_schematic switch $w {} 0 }
  set rc [catch {uplevel #0 $script} r]
  if {$c ne $w} { if {[is_tab $c]} { xschem new_schematic switch $c } else { xschem new_schematic switch $c {} 0 } }
  catch {set ::tctx::tab_queue $q}
  if {$rc} { return "ERR $r" }
  return $r
}
## 1 where the device $name of the tab or window $w sits at the place ($x, $y) of the sheet
proc sits_at {w name x y} {
  set c [in_win $w [list xschem instance_coord $name]]
  return [expr {![catch {expr {abs([lindex $c 2] - $x) < 1e-6 && abs([lindex $c 3] - $y) < 1e-6}} r] && $r}]
}
## 1 where a symbol to be placed is in hand in the tab or window $w
proc hand {w} { return [expr {([in_win $w {xschem get ui_state}] & 8192) != 0}] }
proc names {w} { return [in_win $w { set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [xschem getprop instance $i name] } ; set o }] }
proc says {} { set s {} ; catch {set s [.ciform.status cget -text]} ; return $s }
set PLACING "placing tlib/dev (symbol) — click the canvas to place; Esc to finish"
## the fields of the form typed: the values, and a key released in the Cell field
proc type_fields {{l tlib} {c dev} {v symbol}} {
  set ::ciform::lib $l ; set ::ciform::cell $c ; set ::ciform::view $v ; set ::ciform::instname {}
  focus -force .ciform.f.ecell ; update
  event generate .ciform.f.ecell <KeyRelease-a> ; update ; after 60 ; update
}
## the engine's line of a gesture armed while another one was still armed, counted in its trace
proc trace_on {} { set ::TR [file join $::S fltrace_[clock milliseconds].log] ; xschem fluid_trace start $::TR }
proc trace_twice {} {
  catch {xschem fluid_trace stop}
  set n 0
  catch { foreach l [split [rfile $::TR] \n] { if {[string match {*leaked-armed*} $l]} { incr n } } }
  return $n
}

xschem load $FA ; catch {update}
set WA [cur]

# ── every arm ──
set r0 [catch {xschem create_instance} e0]
if {!$GUI} {
  check "N0-2378 WITHOUT A DISPLAY the form is not opened and nothing is raised, as before (raised; a symbol in hand)" \
    [list $r0 [expr {([xschem get ui_state] & 8192) != 0}]] {0 0}
  puts "skip: N1-2378 to L1-2378 the form, two windows, a real pointer, tabs, the refusals, the session log (no display: the form is a window)"
  t_finish
}
catch {destroy .ciform} ; update
check "N0-2378 `xschem create_instance` raises nothing (the form came up and is closed again)" [list $r0 [winfo exists .ciform]] {0 0}

# the settings of the user's form that these gestures read (src/cadence_style_rc): the key `i`
# opens the form, and a command stays on until Escape. Bound BEFORE a second window is made:
# a new canvas takes the keys the main canvas has.
set ::persistent_command 1
bind .drw <Key-i> {xschem create_instance; break}
if {![winfo exists .ciw]} { catch {ciw_create} ; update }
proc lay {top geo} { catch {wm geometry $top $geo} ; update ; after 150 ; update }
proc warp_to {X Y} {
  event generate . <Motion> -warp 1 -x [expr {$X - [winfo rootx .]}] -y [expr {$Y - [winfo rooty .]}]
  update
}
proc walk_to {X Y} {
  lassign [winfo pointerxy .] x0 y0
  set n [expr {int(max(abs($X-$x0), abs($Y-$y0)) / 30) + 1}]
  for {set i 1} {$i <= $n} {incr i} { warp_to [expr {$x0 + ($X-$x0)*$i/$n}] [expr {$y0 + ($Y-$y0)*$i/$n}] }
  update ; after 40 ; update
}
proc under {} { return [winfo containing {*}[winfo pointerxy .]] }
proc centre {w} { return [list [expr {[winfo rootx $w] + [winfo width $w]/2}] [expr {[winfo rooty $w] + [winfo height $w]/2}]] }
## the pointer into a drawing area, as a hand moves it: the window it shows is current then
proc into {cv {dx 0} {dy 0}} {
  catch {if {[winfo exists .infotext] && [winfo ismapped .infotext]} { wm withdraw .infotext ; update }}
  lassign [centre $cv] x y
  if {[under] eq $cv} { warp_to [expr {[winfo screenwidth .] - 3}] [expr {[winfo screenheight .] - 3}] }
  warp_to $x $y ; walk_to [expr {$x + 30 + $dx}] [expr {$y + $dy}]
  t_until [list expr "\[winfo containing {*}\[winfo pointerxy .\]\] eq {$cv}"] 3000
}
## a press and a release of button 1 where the pointer is, on the drawing area under it. Each
## click carries a time of its own, two seconds after the click before: clicks with no time
## on them count as a double click at any pace, and a double click on nothing opens the
## sheet's own property form, which waits
set ::t_clock 100000
proc click_here {} {
  set cv [under]
  set x [expr {[winfo pointerx .] - [winfo rootx $cv]}] ; set y [expr {[winfo pointery .] - [winfo rooty $cv]}]
  incr ::t_clock 2000
  event generate $cv <ButtonPress-1> -x $x -y $y -time $::t_clock ; update
  event generate $cv <ButtonRelease-1> -x $x -y $y -time [expr {$::t_clock + 60}] ; update ; after 100 ; update
}
## the key `i` typed in the drawing area under the pointer
proc key_i {} {
  set cv [under]
  focus -force $cv ; update
  set x [expr {[winfo pointerx .] - [winfo rootx $cv]}] ; set y [expr {[winfo pointery .] - [winfo rooty $cv]}]
  event generate $cv <KeyPress-i> -x $x -y $y ; update
  event generate $cv <KeyRelease-i> -x $x -y $y ; update
  t_until {winfo exists .ciform} 3000
  catch {wm geometry .ciform +1250+200} ; update ; after 150 ; update
}
## Escape typed in the drawing area under the pointer
proc key_esc {} {
  set cv [under]
  focus -force $cv ; update
  set x [expr {[winfo pointerx .] - [winfo rootx $cv]}] ; set y [expr {[winfo pointery .] - [winfo rooty $cv]}]
  event generate $cv <KeyPress-Escape> -x $x -y $y ; update
  event generate $cv <KeyRelease-Escape> -x $x -y $y ; update ; after 60 ; update
}
## the pointer onto the form: straight (`how` direct), across the drawing area `how`, or round
## under the windows (`how` round)
proc to_form {how} {
  lassign [centre .ciform] fx fy
  if {$how eq {round}} {
    lassign [winfo pointerxy .] x0 y0
    walk_to $x0 700 ; walk_to $fx 700
  } elseif {$how ne {direct}} {
    lassign [centre $how] bx by
    walk_to $bx $by
  }
  walk_to $fx $fy
}
## the pointer back into the drawing area $cv round under the windows, never across another one
proc back_into {cv {dx 40} {dy 20}} {
  lassign [centre $cv] x y
  lassign [winfo pointerxy .] x0 y0
  walk_to $x0 700 ; walk_to $x 700 ; walk_to $x $y ; walk_to [expr {$x + $dx}] [expr {$y + $dy}]
  t_until [list expr "\[winfo containing {*}\[winfo pointerxy .\]\] eq {$cv}"] 3000
}
proc go {w} { if {[cur] ne $w} { xschem new_schematic switch $w } ; catch {update} }
## THE STATE A GROUP OF ROWS BEGINS WITH, whatever the rows before left: no form, nothing in
## hand, every tab and window but the main one closed unasked, the main window on sheetA, and
## (with `two`) a window of its own made anew on sheetB in the middle of the screen
proc t_reset {{two 1}} {
  catch {destroy .ciform} ; catch {update}
  # (the form keeps its fields from one opening to the next: a group begins with none typed)
  foreach v {lib cell view instname} { set ::ciform::$v {} }
  foreach w [ctxs] { catch { xschem new_schematic switch $w ; xschem set semaphore 0 ; xschem abort_operation ; xschem set_modify 0 } }
  catch {xschem new_schematic switch $::WA}
  foreach w [ctxs] {
    if {$w eq $::WA} { continue }
    catch { xschem new_schematic switch $w ; xschem set_modify 0 ; xschem new_schematic destroy $w {} ; update }
  }
  catch { xschem new_schematic switch $::WA ; xschem set_modify 0 }
  t_sheets
  xschem load $::FA ; catch {update}
  lay . 560x500+0+60 ; raise .
  set ::WB {} ; set ::TB {}
  if {$two} {
    xschem new_schematic create_window {} $::FB ; update
    foreach w [ctxs] { if {$w ne $::WA} { set ::WB $w } }
    set ::TB [winfo toplevel $::WB]
    lay $::TB 560x500+600+60 ; raise $::TB ; update ; after 200 ; update
  }
  catch {xschem statusmsg {}}
}

# ── N: one window, as before ──
t_reset 0
trace_on
into $WA
key_i
set c0 [cur]
to_form direct
type_fields
set s1 [says] ; set h1 [hand $WA]
into $WA 20 10
set mx [xschem get mousex_snap] ; set my [xschem get mousey_snap]
click_here
set n1 [names $WA] ; set h2 [hand $WA]
check "N1-2378 ONE WINDOW, AS BEFORE: the key in the sheet, the fields typed: the symbol is in hand there and the form says its line; one click puts it down where the pointer is and the next one is in hand (the form's window; its line; in hand; after the click the devices; in hand again; put down at the pointer)" \
  [list $c0 $s1 $h1 $n1 $h2 [sits_at $WA X1 $mx $my]] [list $WA $PLACING 1 {RA X1 X2} 1 1]
key_esc
check "N2-2378 ONE WINDOW, AS BEFORE: Escape typed in the sheet ends the placing and closes the form; the device that was put down stays, the one in hand is gone, and a click afterwards arms nothing (the form; in hand; devices; after a click)" \
  [list [winfo exists .ciform] [hand $WA] [names $WA] [expr {[click_here] eq {} ? [hand $WA] : {}}]] {0 0 {RA X1} 0}
## undo until nothing changes, then redo until nothing changes, in the tab or window $w: the
## devices after each step
proc undo_walk {w} {
  set o {}
  foreach how {undo redo} {
    set was [names $w]
    for {set i 0} {$i < 6} {incr i} {
      in_win $w [list xschem $how]
      set now [names $w]
      if {$now eq $was} break
      lappend o $now ; set was $now
    }
    lappend o |
  }
  return $o
}
set UNDO1 [undo_walk $WA]
check "N2b-2378 ONE WINDOW, AS BEFORE: undo until nothing changes and redo until nothing changes walk one step each way: the device that was put down goes and comes back" $UNDO1 {RA | {RA X1} |}
xschem set_modify 0 ; xschem load $FA ; update

into $WA
key_i
type_fields
xschem abort_operation
xschem set_modify 0 ; xschem load $FC ; update
type_fields
set l1 [list [says] [hand $WA] [names $WA]]
xschem abort_operation ; xschem set_modify 0
xschem load $FDEV ; update
type_fields
set l2 [list [string match {*recursion*} [says]] [hand $WA]]
check "N3-2378 ONE WINDOW, AS BEFORE: another sheet loaded into the window while the form is up is still the form's window: the symbol comes into hand in the sheet the window shows now, and the recursion test reads that sheet (after a load: the line, in hand, devices; the cell's own schematic loaded: refused as a recursion, nothing in hand)" \
  [list $l1 $l2] [list [list $PLACING 1 {RC X1}] {1 0}]
check "N4-2378 no engine line of a gesture armed twice in these rows" [trace_twice] 0
catch {destroy .ciform} ; update
xschem set_modify 0 ; xschem load $FA ; update

# ── A: two windows, a real pointer ──
t_reset
trace_on
into $WA
set c0 [cur]
key_i
to_form $WB
set u1 [under] ; set c1 [cur]
type_fields
set s1 [says] ; set c2 [cur]
set h1 [list [hand $WA] [hand $WB]]
check "A1-2378 A REAL POINTER: the key `i` in the main window, the pointer across the other window's sheet to the form (that window is the current one then), the fields typed: the symbol is in hand in the window of the KEY and none in the window that was crossed; the form's line names the sheet it waits in; the window in front is the current one again (current at the key; the form up; under the pointer on the way; current then; the line; current after; in hand in the window of the key, in the other)" \
  [list $c0 [winfo exists .ciform] [expr {[winfo toplevel $u1] eq {.ciform}}] $c1 $s1 $c2 $h1] \
  [list $WA 1 1 $WB "placing tlib/dev (symbol) in 'sheetA.sch' — click its canvas to place; Esc to finish" $WB {1 0}]
back_into $WA
set c3 [cur]
set mx [xschem get mousex_snap] ; set my [xschem get mousey_snap]
click_here
check "A2-2378 THE POINTER BACK IN THE WINDOW OF THE KEY, ONE CLICK: the symbol is put down there, where the pointer is, and the next one is in hand there; the other window holds nothing new and nothing in hand (current; devices of the window of the key; of the other; in hand; put down at the pointer)" \
  [list $c3 [names $WA] [names $WB] [list [hand $WA] [hand $WB]] [sits_at $WA X1 $mx $my]] \
  [list $WA {RA X1 X2} RB {1 0} 1]
check "A3-2378 the engine wrote no line of a gesture armed while another one was still armed" [trace_twice] 0

# Escape typed in the FORM after the pointer crossed the other window again
trace_on
lassign [centre $WB] bx by
lassign [winfo pointerxy .] x0 y0
walk_to $x0 700 ; walk_to $bx 700 ; walk_to $bx $by
to_form direct
set c4 [cur]
focus -force .ciform.f.elib ; update
event generate .ciform.f.elib <KeyPress-Escape> ; update ; after 100 ; update
check "A4-2378 ESCAPE TYPED IN THE FORM, the other window crossed on the way: the form closes and the symbol it had in hand in the window of the key is given up; nothing is in hand anywhere and the device that was put down stays (current at the key; the form; in hand; devices)" \
  [list $c4 [winfo exists .ciform] [list [hand $WA] [hand $WB]] [names $WA] [names $WB]] [list $WB 0 {0 0} {RA X1} RB]
set u1 [undo_walk $WA] ; set u2 [undo_walk $WB]
check "A4b-2378 ONE KEY FURTHER ON: undo and redo in the window of the key walk the same steps as with one window (the device that was put down goes and comes back), and the other window has no step to walk" \
  [list [expr {$u1 eq $UNDO1}] $u1 $u2] [list 1 {RA | {RA X1} |} {| |}]
set wasB [rfile $FB]
go $WA ; xschem save ; go $WB ; xschem save
# (the devices of the first file but its own resistor)
set newA -1 ; foreach l [split [rfile $FA] \n] { if {[string match "C \{*" $l]} { incr newA } }
check "A5-2378 THE FILES AFTER A SAVE of both sheets: the sheet of the key holds the one device that was put down, and the other sheet's file is what it was, byte for byte (devices of the form's cell in the first file; the second file unchanged; an engine line of a gesture armed twice)" \
  [list $newA [expr {[rfile $FB] eq $wasB}] [trace_twice]] {1 1 0}

# the form's own button for the older symbol dialog (the dialog is stood in for: it answers the
# symbol's file at once)
t_reset
trace_on
set SYMF [file join $FX tlib dev symbol dev.sym]
rename ::load_file_dialog ::t_load_file_dialog_2378
proc ::load_file_dialog {args} { set ::t_lfd_cur [xschem get current_win_path] ; return $::SYMF }
into $WA
key_i
to_form $WB
set c1 [cur]
set ::t_lfd_cur {}
catch {.ciform.b.legacy invoke} lr ; update
set g1 [list $c1 $lr $::t_lfd_cur [cur] [hand $WA] [hand $WB]]
rename ::load_file_dialog {} ; rename ::t_load_file_dialog_2378 ::load_file_dialog
check "A7-2378 THE FORM'S `Legacy Xschem` BUTTON, the other window crossed on the way: the older dialog asks for the window of the key, the symbol it answers is in hand there and none in the window that was crossed, and that window is the current one again (current at the press; raised; the window the dialog asked in; current after; in hand in the window of the key, in the other; an engine line of a gesture armed twice)" \
  [list $g1 [trace_twice]] [list [list $WB {} $WA $WB 1 0] 0]

# the form's `Close` button with a symbol in hand in the window of the key
t_reset
into $WA
key_i
to_form $WB
type_fields
set h0 [list [cur] [hand $WA] [hand $WB]]
catch {.ciform.b.close invoke} ; update
check "A8-2378 THE FORM'S `Close` BUTTON, the other window crossed on the way: the form goes and the symbol it had in hand in the window of the key is given up; nothing is in hand anywhere and the window in front is still the current one (before: current, in hand in the window of the key, in the other; after: the form, current, in hand)" \
  [list $h0 [winfo exists .ciform] [cur] [list [hand $WA] [hand $WB]]] [list [list $WB 1 0] 0 $WB {0 0}]

# the recursion test reads the stack of the window of the key
t_reset
go $WA ; xschem load $FDEV ; update
into $WA
key_i
to_form $WB
type_fields
set k1 [list [cur] [string match {*recursion*} [says]] [hand $WA] [hand $WB]]
catch {destroy .ciform} ; update
go $WA ; xschem set_modify 0 ; xschem load $FA ; update
go $WB ; xschem set_modify 0 ; xschem load $FDEV ; update
into $WA
key_i
to_form $WB
type_fields
set k2 [list [cur] [string match {placing*} [says]] [hand $WA] [hand $WB]]
check "A6-2378 THE RECURSION TEST READS THE WINDOW OF THE KEY: the key in a window that shows the cell's own schematic, the other window crossed: refused as a recursion, nothing in hand anywhere; the key in a window that shows another sheet while the window that is crossed shows the cell's own schematic: the symbol is in hand in the window of the key (current, the form's line, in hand in the window of the key, in the other: each case)" \
  [list $k1 $k2] [list [list $WB 1 0 0] [list $WB 1 1 0]]

# ── B: the form opened in the other window and used there ──
t_reset
trace_on
set esc0 [bind $WB <Key-Escape>]
into $WB
key_i
set c0 [cur]
to_form direct
type_fields
set s1 [says] ; set h1 [list [hand $WA] [hand $WB]]
into $WB 20 10
click_here
set n1 [names $WB] ; set h2 [hand $WB]
into $WB -60 -40
click_here
check "B1-2378 OPENED IN A WINDOW OF ITS OWN AND USED THERE: the symbol is in hand in that window, the form says its line; one click puts it down AND THE NEXT ONE IS IN HAND, as in the main window, and a second click puts that one down too; the main window holds nothing new and nothing in hand (the form's window; its line; in hand main, other; devices after one click; in hand again; devices after two; the main window's; in hand there)" \
  [list $c0 $s1 $h1 $n1 $h2 [names $WB] [names $WA] [hand $WA]] [list $WB $PLACING {0 1} {RB X1 X2} 1 {RB X1 X2 X3} RA 0]
key_esc
set e1 [list [winfo exists .ciform] [hand $WB] [names $WB]]
click_here
check "B2-2378 ESCAPE TYPED IN THAT WINDOW'S SHEET ends the placing and closes the form, as in the main window; a click afterwards arms nothing, and the sheet's Escape is what it was before the form (the form; in hand; devices; in hand after a click; the binding as before; an engine line of a gesture armed twice)" \
  [list $e1 [hand $WB] [expr {[bind $WB <Key-Escape>] eq $esc0}] [trace_twice]] [list {0 0 {RB X1 X2}} 0 1 0]

t_reset
trace_on
into $WA
key_i
to_form round
type_fields
set h0 [list [hand $WA] [hand $WB]]
back_into $WB
key_i
set c1 [cur]
set h1 [list [hand $WA] [hand $WB]] ; set s1 [says]
click_here
set n1 [list [names $WA] [names $WB]] ; set h2 [list [hand $WA] [hand $WB]]
back_into $WA
click_here
check "B3-2378 THE FORM OPENED AGAIN FROM ANOTHER WINDOW MOVES THERE (the way out every sentence names): opened from the main window, then the key in the other window: what the form held in hand in the main window is given up and the symbol is in hand in the window of the second key; a click there puts it down and arms the next; a click in the main window then puts nothing down and arms nothing (in hand after the first key; current at the second; in hand after it; the line; devices after a click; in hand; the main window after a click there; an engine line of a gesture armed twice)" \
  [list $h0 $c1 $h1 $s1 $n1 $h2 [list [names $WA] [hand $WA]] [trace_twice]] [list {1 0} $WB {0 1} $PLACING {RA {RB X1 X2}} {0 1} {RA 0} 0]

t_reset
into $WB
key_i
to_form direct
type_fields
set h0 [list [hand $WA] [hand $WB]]
# (the symbol in hand is given up by another road than the form's, as a key that starts another
# command gives it up: the form still means to place)
in_win $WB {xschem abort_operation}
back_into $WA
click_here
set h1 [list [hand $WA] [hand $WB] [names $WA]]
back_into $WB
click_here
check "B4-2378 A CLICK IN A WINDOW THE FORM WAS NOT OPENED FROM IS NO DROP OF ITS SYMBOL: the form opened in the other window, the symbol in hand there given up by another road: a click in the main window arms nothing anywhere; the next click in the form's window arms the symbol again, as in the main window before (in hand main, other; after a click in the main window: in hand, its devices; after a click in the form's window: in hand)" \
  [list $h0 $h1 [list [hand $WA] [hand $WB]]] [list {0 1} {0 0 RA} {0 1}]

# ── R: nothing armed, one sentence ──
t_reset
into $WB
key_i
to_form direct
type_fields
set h0 [list [hand $WA] [hand $WB]]
catch { go $WB ; xschem abort_operation ; xschem set_modify 0 ; xschem new_schematic destroy $WB {} ; update }
set gone [expr {$WB ni [ctxs]}]
into $WA
to_form round
type_fields
set r1 [list [says] [hand $WA] $::ciform::armed]
back_into $WA
click_here
set r2 [list [says] [hand $WA] [names $WA]]
key_i
set r3 [list [says] [hand $WA]]
check "R1-2378 THE WINDOW OF THE KEY IS CLOSED while the form is up: the fields typed arm nothing in the window that is left, and the form says one sentence that names the way out; a click in the window that is left arms nothing and says it again; the way out (the key in the sheet that is meant) arms there (in hand before; the window closed; the sentence, in hand, armed; after a click; after the key)" \
  [list $h0 $gone $r1 $r2 $r3] \
  [list {0 1} 1 [list "not placing: press i in the sheet you mean (the sheet this form was opened from is closed)" 0 0] \
        [list "not placing: press i in the sheet you mean (the sheet this form was opened from is closed)" 0 RA] [list $PLACING 1]]

t_reset 0
go $WA
xschem new_schematic create {} $FC ; update
set WC [cur]
if {$WC eq $WA || ![is_tab $WC]} {
  puts "skip: R2-2378 R7-2378 S1-2378 T1-2378 T2-2378 another tab in front of the tab of the key; the form opened in a tab and used there; a tab of the main window and a window of its own (the tabs are off here)"
} else {
  go $WA ; update
  into .drw
  key_i
  to_form direct
  type_fields
  set h0 [list [hand $WA] [hand $WC]]
  set q0 [tab_queue LIST]
  go $WC ; update
  set q1 [tab_queue LIST]
  trace_on
  into .drw
  click_here
  set qa [tab_queue LIST] ; set ca [cur] ; set fa [front]
  set r1 [list [says] [hand $WA] [hand $WC] [names $WC] $ca $fa [expr {$qa eq $q1}]]
  to_form direct
  type_fields
  set ca [cur] ; set fa [front]
  set r2 [list [says] [hand $WA] [hand $WC] $ca $fa]
  go $WA ; update
  into .drw
  click_here
  set r3 [list [says] [hand $WA] [hand $WC] [names $WA]]
  # and the way out the sentence names: the key in the tab that is meant
  go $WC ; update
  into .drw
  click_here
  set r4 [says]
  key_i
  set r5 [list $r4 [says] [hand $WA] [hand $WC]]
  set OTHER "not placing: press i in the sheet you mean (the window this form was opened from shows another sheet now)"
  check "R2-2378 ANOTHER TAB IN FRONT OF THE TAB OF THE KEY: a click in the tab that is in front arms nothing there, the symbol the form left in hand in the tab of the key is given up, and the form says one sentence; the tab in front stays in front and current and the order of the tabs is as it was; the fields typed say the same; back in the tab of the key the symbol is in hand again when the pointer comes into the sheet, without a click or a key, and one click puts it down; and the way out the sentence names (the key in the tab that is meant) makes that tab the form's: what the form held in the first tab is given up and the symbol is in hand in the tab of the second key (in hand before; after a click in the other tab: the sentence, in hand, its devices, current, in front, the order; after the fields; back in the tab of the key after a click; the other tab in front again and a click: the sentence, then the key: the line, in hand first tab, this tab; an engine line of a gesture armed twice)" \
    [list $h0 $r1 $r2 $r3 $r5 [trace_twice]] \
    [list {1 0} [list $OTHER 0 0 RC $WC $WC 1] [list $OTHER 0 0 $WC $WC] [list $PLACING 1 0 {RA X1 X2}] [list $OTHER $PLACING 0 1] 0]
  catch {destroy .ciform} ; update
  go $WC ; xschem abort_operation ; xschem set_modify 0 ; xschem load $FC ; update
  go $WA ; xschem abort_operation ; xschem set_modify 0 ; xschem load $FA ; update
  foreach v {lib cell view instname} { set ::ciform::$v {} }

  # Escape typed in the tab in front while the form holds a symbol in hand in the tab of the key
  go $WA ; update
  into .drw
  key_i
  to_form direct
  type_fields
  set h0 [list [hand $WA] [hand $WC]]
  go $WC ; update
  into .drw
  key_esc
  set ca [cur] ; set fa [front]
  check "R7-2378 ESCAPE TYPED IN ANOTHER TAB while the form holds a symbol in hand in the tab of the key: the form closes, as before, and the symbol in the tab that is not in front is given up; the tab in front stays in front and current (in hand before; the form; current; in front; in hand after)" \
    [list $h0 [winfo exists .ciform] $ca $fa [list [hand $WA] [hand $WC]]] [list {1 0} 0 $WC $WC {0 0}]
  go $WA ; xschem abort_operation ; xschem set_modify 0 ; xschem load $FA ; update

  # the tab of the key brought in front again by its tab button while the pointer rests in the sheet
  into .drw
  key_i
  to_form direct
  type_fields
  go $WC ; update
  into .drw
  click_here
  set t0 [list [says] [hand $WA]]
  tab_by_hand new_schematic switch $WA ; update ; after 200 ; update
  check "R8-2378 THE TAB OF THE KEY BROUGHT IN FRONT AGAIN BY ITS TAB BUTTON while the pointer rests in the sheet (no pointer comes in): the symbol is in hand there again all the same, without a key or a click (the other tab in front after a click: the sentence, in hand; the tab of the key in front again: current, the line, in hand)" \
    [list $t0 [list [cur] [says] [hand $WA]]] [list [list $OTHER 0] [list $WA $PLACING 1]]
  catch {destroy .ciform} ; update
  go $WA ; xschem abort_operation ; xschem set_modify 0 ; xschem load $FA ; update

  # the first tab closed while the form of the second tab is up: the sheet of the key is given
  # the first tab's name, and the form finds it by its number
  go $WC ; update
  into .drw
  key_i
  set n0 {} ; catch {set n0 $::ciform::place}
  go $WA ; update
  xschem set_modify 0
  close_schematic_entry ; update
  set left {} ; foreach e [xschem windows] { lappend left [list [lindex $e 0] [file tail [lindex $e 4]] [expr {[lindex $e 5] eq $n0}]] }
  to_form direct
  type_fields
  set s1 [list [says] [sheet] [expr {([xschem get ui_state] & 8192) != 0}]]
  catch {destroy .ciform} ; update
  check "S1-2378 THE FIRST TAB CLOSED WHILE THE FORM OF THE SECOND TAB IS UP (File > Close schematic in the first tab): the sheet of the key is the one that is left, under the first tab's name and with the number the form noted; the fields typed arm the symbol in it (what is left: name, sheet, the noted number; the line, the sheet, in hand)" \
    [list $left $s1] [list [list [list $WA sheetC.sch 1]] [list $PLACING sheetC.sch 1]]
  xschem abort_operation ; xschem set_modify 0 ; xschem load $FA ; update
  foreach v {lib cell view instname} { set ::ciform::$v {} }
  xschem new_schematic create {} $FC ; update
  set WC [cur]

  # tabs in one window: opened in a tab and used in that tab
  go $WC ; update
  into .drw
  key_i
  set c0 [cur]
  to_form direct
  type_fields
  set s1 [says] ; set h1 [list [hand $WA] [hand $WC]]
  into .drw 20 10
  click_here
  check "T1-2378 TABS IN ONE WINDOW, AS BEFORE: the key in the tab in front, the fields typed, one click: the symbol is put down in that tab and the next one is in hand there; the other tab holds nothing new and nothing in hand (the form's tab; its line; in hand first tab, this tab; devices; in hand; the first tab's)" \
    [list $c0 $s1 $h1 [names $WC] [list [hand $WA] [hand $WC]] [names $WA]] [list $WC $PLACING {0 1} {RC X1 X2} {0 1} RA]
  key_esc
  catch {destroy .ciform} ; update
  go $WC ; xschem abort_operation ; xschem set_modify 0 ; xschem load $FC ; update

  # the user's way: tabs in the main window AND a window of its own beside it
  foreach v {lib cell view instname} { set ::ciform::$v {} }
  xschem new_schematic create_window {} $FB ; update
  set WB {} ; foreach w [ctxs] { if {$w ni [list $WA $WC]} { set WB $w } }
  set TB [winfo toplevel $WB]
  lay $TB 560x500+600+60 ; raise $TB ; update ; after 200 ; update
  go $WC ; update
  trace_on
  into .drw
  key_i
  set c0 [cur]
  to_form $WB
  set c1 [cur]
  type_fields
  set s1 [says] ; set c2 [cur] ; set f2 [front]
  set h1 [list [hand $WA] [hand $WC] [hand $WB]]
  back_into .drw
  click_here
  check "T2-2378 TABS IN THE MAIN WINDOW AND A WINDOW OF ITS OWN BESIDE IT: the key in the second tab, the pointer across the other window to the form, the fields typed: the symbol is in hand in the tab of the key, which is still the tab in front; one click there puts it down and arms the next; the first tab and the other window hold nothing new and nothing in hand (the tab of the key; current on the way; the line; current after; in front; in hand first tab, tab of the key, other window; after the click: devices of the three; in hand; an engine line of a gesture armed twice)" \
    [list $c0 $c1 $s1 $c2 $f2 $h1 [list [names $WA] [names $WC] [names $WB]] [list [hand $WA] [hand $WC] [hand $WB]] [trace_twice]] \
    [list $WC $WB "placing tlib/dev (symbol) in 'sheetC.sch' — click its canvas to place; Esc to finish" $WB $WC {0 1 0} {RA {RC X1 X2} RB} {0 1 0} 0]
}

t_reset
into $WA
key_i
to_form $WB
set c0 [cur]
xschem set semaphore 1
type_fields
set s1 [says] ; set c1 [cur] ; set m1 [xschem get semaphore]
xschem set semaphore 0
set h1 [list [hand $WA] [hand $WB]]
back_into $WA
set b1 [list [says] [hand $WA]]
key_i
check "R3-2378 A COMMAND UNDER WAY IN THE WINDOW IN FRONT (it cannot be left): nothing is armed anywhere, the form says one sentence, and the window in front stays current and as busy as it was; the command ended, THE POINTER BACK IN THE SHEET OF THE KEY: the symbol is in hand there without a key or a click and the form says its line; the way out as it is written (the key there) leaves it so (current; the sentence; current after; its count; in hand; the pointer back: the line, in hand; after the key: the line and in hand)" \
  [list $c0 $s1 $c1 $m1 $h1 $b1 [list [says] [hand $WA] [hand $WB]]] \
  [list $WB "not placing: let the command under way in the window in front end, then press i in the sheet you mean" $WB 1 {0 0} [list $PLACING 1] [list $PLACING 1 0]]

t_reset
into $WA
key_i
go $WA
xschem set semaphore 1
xschem new_schematic create_window {} $FD ; update
set WD [cur]
type_fields
set s1 [says] ; set c1 [cur] ; set m1 [xschem get semaphore $WA]
go $WA ; xschem set semaphore 0
go $WD
set h1 [list [hand $WA] [hand $WD]]
catch { go $WD ; xschem set_modify 0 ; xschem new_schematic destroy $WD {} ; update }
into $WA
set b1 [list [says] [hand $WA]]
key_i
check "R4-2378 A COMMAND UNDER WAY IN THE WINDOW OF THE KEY while another window is current (a window was made meanwhile): the window of the key is not gone to, nothing is armed, one sentence; the new window stays current and the window of the key as busy as it was; the command ended, THE POINTER BACK IN THE SHEET OF THE KEY: the symbol is in hand there without a key or a click; the way out as it is written (the key there) leaves it so (a new window; the sentence; current; the count of the window of the key; in hand; the pointer back: the line, in hand; after the key: the line and in hand)" \
  [list [expr {$WD ni [list $WA $WB]}] $s1 [expr {$c1 eq $WD}] $m1 $h1 $b1 [list [says] [hand $WA]]] \
  [list 1 "not placing: let the command under way in the window this form was opened from end, then press i there" 1 1 {0 0} [list $PLACING 1] [list $PLACING 1]]

t_reset
trace_on
into $WA
key_i
go $WB
xschem select_all
xschem move_objects start 100 -70
set u0 [expr {([xschem get ui_state] & 32) != 0}]
type_fields
set s1 [says] ; set u1 [expr {([xschem get ui_state] & 32) != 0}] ; set c1 [cur]
xschem abort_operation
set h1 [list [hand $WA] [hand $WB]]
back_into $WA
set b1 [list [says] [hand $WA]]
key_i
check "R5-2378 A MOVE IN HAND IN THE WINDOW IN FRONT (the engine keeps one record of a gesture under way for the whole program): nothing is armed in the window of the key, the move is still in hand, one sentence; the move given up there, THE POINTER BACK IN THE SHEET OF THE KEY: the symbol is in hand there without a key or a click; the way out as it is written (the key there) leaves it so; no engine line of a gesture armed twice (a move in hand; the sentence; still in hand; current; a symbol in hand; the pointer back: the line, in hand; after the key: the line and in hand; the engine's line)" \
  [list $u0 $s1 $u1 $c1 $h1 $b1 [list [says] [hand $WA] [hand $WB]] [trace_twice]] \
  [list 1 "not placing: put down what is in hand in the window in front, or press Esc there, then press i in the sheet you mean" 1 $WB {0 0} [list $PLACING 1] [list $PLACING 1 0] 0]

# the sentence where the key `i` is not the form's (the stock keys): the menu's entry is named
t_reset
into $WB
key_i
catch { go $WB ; xschem abort_operation ; xschem set_modify 0 ; xschem new_schematic destroy $WB {} ; update }
set ki [bind .drw <Key-i>]
bind .drw <Key-i> {}
go $WA
type_fields
set s1 [says]
bind .drw <Key-i> $ki
check "R6-2378 THE WAY OUT IS NAMED AS IT CAN BE TAKEN: where the key `i` does not open the form (the stock keys), the sentence names the menu's entry" \
  $s1 "not placing: use Edit > Create Instance in the sheet you mean (the sheet this form was opened from is closed)"

# ── D: a symbol the form had in hand before a sentence ──
set INHAND "not placing: put down what is in hand in the window in front, or press Esc there, then press i in the sheet you mean"
set PLACING2 "placing tlib/dev2 (symbol) — click the canvas to place; Esc to finish"
## the form asked in the main window and a symbol of `dev` in hand there; then the pointer in
## the other window and a move in hand there
proc t_armed_then_move {} {
  t_reset
  into $::WA
  key_i
  to_form round
  type_fields
  back_into $::WB
  set ::t_h0 [list [hand $::WA] [hand $::WB]]
  xschem select_all
  xschem move_objects start 100 -70
  lappend ::t_h0 [expr {([xschem get ui_state] & 32) != 0}]
}
t_armed_then_move
set h0 $t_h0
to_form direct
type_fields tlib dev2 symbol
set d1 [list [says] [cur]]
xschem abort_operation
set d1 [linsert $d1 1 [hand $WA] [names $WA]]
back_into $WA
set d2 [list [cur] [says] [hand $WA] [names $WA]]
click_here
check "D1-2378 A SYMBOL IN HAND BEFORE A SENTENCE: the form has a symbol in hand in the window of the key; a move is in hand in the window in front and the Cell field is changed: the sentence, and the symbol of before is still in hand in the window of the key (it cannot be gone to); the move given up, THE POINTER BACK IN THE WINDOW OF THE KEY: the symbol of before is given up and the cell the fields name now is in hand, without a click or a key, and the form says its line; one click puts down a device of the cell the fields name (before: in hand in the window of the key, in the other, a move there; after the field: the sentence, in hand, devices, current; the pointer back: current, the line, in hand, devices; after one click: devices, in hand)" \
  [list $h0 $d1 $d2 [list [names $WA] [hand $WA]]] \
  [list {1 0 1} [list $INHAND 1 {RA X1} $WB] [list $WA $PLACING2 1 {RA Y1}] [list {RA Y1 Y2} 1]]

t_armed_then_move
to_form direct
.ciform.b.close invoke ; update
set c1 [winfo exists .ciform]
xschem abort_operation
lappend c1 [hand $WA] [hand $WB]
back_into $WA
set c2 [list [cur] [hand $WA] [names $WA]]
click_here
check "D2-2378 THE FORM CLOSED IN THAT MOMENT (its `Close` button, a move in hand in the window in front): the form goes and its symbol is still in hand in the window of the key; the pointer back there: the symbol is given up, and a click puts nothing down (the form, in hand in the window of the key, in the other; the pointer back: current, in hand, devices; after a click: devices, in hand)" \
  [list $c1 $c2 [list [names $WA] [hand $WA]]] [list {0 1 0} [list $WA 0 RA] {RA 0}]

t_armed_then_move
to_form direct
type_fields tlib dev2 symbol
xschem abort_operation
# (meanwhile, by a script, in the window of the key: the symbol given up and a move of the designer's own taken in hand)
in_win $WA { xschem abort_operation ; xschem select_all ; xschem move_objects start 100 -70 }
set m0 [expr {([in_win $WA {xschem get ui_state}] & 32) != 0}]
back_into $WA
set m1 [list [expr {([xschem get ui_state] & 32) != 0}] [hand $WA] [names $WA] [says]]
set PAUSED "placement paused -- press i or edit the cell to go on"
check "D3-2378 A MOVE OF THE DESIGNER'S OWN in the window of the key is not the form's to give up: the pointer back there, the move is still in hand, nothing is armed over it, and the form's line says that the placing is paused and how to go on (a move in hand there; the pointer back: the move in hand, a symbol in hand, devices, the line)" \
  [list $m0 $m1] [list 1 [list 1 0 RA $PAUSED]]
in_win $WA {xschem abort_operation}

# ── X: the form's tab made a window of its own; the form's sheet closed; a visit that raises ──
t_reset 0
go $WA
xschem new_schematic create {} $FC ; update
set WC [cur]
if {$WC eq $WA || ![is_tab $WC]} {
  puts "skip: X1-2378 the form's tab made a window of its own with a symbol in hand (the tabs are off here)"
} else {
  into .drw
  key_i
  to_form direct
  type_fields
  set h0 [hand $WC]
  set np $::ciform::place
  catch {xschem new_schematic detach $WC} ; update ; after 400 ; update
  # (the sheet is found again by its number: its name is another one now)
  foreach e [xschem windows] { if {[lindex $e 5] eq $np} { set WC [lindex $e 0] } }
  set t0 [is_tab $WC]
  lay [winfo toplevel $WC] 560x500+600+60 ; raise [winfo toplevel $WC] ; update ; after 200 ; update
  into $WC 20 10
  click_here
  set x1 [list [names $WC] [hand $WC]]
  into $WC -60 -40
  click_here
  check "X1-2378 THE FORM'S TAB MADE A WINDOW OF ITS OWN with a symbol in hand, no key typed in the form: the symbol is still in hand there; one click puts it down and the next is in hand, a second click the same, as in any window (in hand before; a tab after; after one click: devices, in hand; after two)" \
    [list $h0 $t0 $x1 [list [names $WC] [hand $WC]]] [list 1 0 [list {RC X1 X2} 1] [list {RC X1 X2 X3} 1]]
}

t_reset
into $WA
key_i
to_form $WB
type_fields
set s0 [list [cur] [says]]
foreach w [ctxs] { in_win $w {xschem set_modify 0} }
uplevel #0 [wm protocol . WM_DELETE_WINDOW] ; update ; after 300 ; update
check "X2-2378 THE FORM'S SHEET CLOSED BY THE MAIN WINDOW'S CLOSE BUTTON while another window is current: the form stays and says at once that its window is closed, with no key and no click (before: current, the line; after: the form, its line)" \
  [list $s0 [winfo exists .ciform] [says]] \
  [list [list $WB "placing tlib/dev (symbol) in 'sheetA.sch' — click its canvas to place; Esc to finish"] 1 "not placing: press i in the sheet you mean (the sheet this form was opened from is closed)"]
catch {destroy .ciform} ; update
set WA .drw   ;# issue 2422: the main window is cleared and stays; the other window stays too
# (a window closed with a thing in hand leaves the engine's one record of a gesture under way
# open: older than this issue. A move taken and given up closes it for the rows that follow.)
xschem select_all ; xschem move_objects start 0 0 ; xschem abort_operation ; xschem unselect_all

t_reset
into $WB
set q0 {} ; catch {set q0 $::tctx::tab_queue}
set rc [catch {formplace::visit $WA {error boom}} e]
set q1 {} ; catch {set q1 $::tctx::tab_queue}
check "X3-2378 A VISIT WHOSE SCRIPT RAISES takes the way back all the same: the error comes out, and the window that was current is current again (raised, its word, current, the order of the tabs as it was)" \
  [list $rc $e [cur] [expr {$q0 eq $q1}]] [list 1 boom $WB 1]

# ── P: a press on the window's toolbar while the form owes there ──
rename ::load_file_dialog ::t_load_file_dialog_2378
proc ::load_file_dialog {args} { return $::SYM3 }
## the toolbar's `Insert Symbol` of the main window is pressed (the button's own command; the
## symbol dialog is stood in for and answers the third cell)
proc t_bar_insert {} {
  if {[winfo exists .toolbar.bToolInsertSymbol]} { .toolbar.bToolInsertSymbol invoke } else { bar_press_own {} {Insert Symbol} {xschem place_symbol} }
  update
}
t_armed_then_move
to_form direct
type_fields tlib dev2 symbol
xschem abort_operation
set o0 [dict size $::formplace::owed]
t_bar_insert
set p1 [list [cur] [hand $WA] [names $WA] [says]]
back_into $WA
set p2 [list [hand $WA] [names $WA]]
click_here
check "P1-2378 A PRESS ON THE WINDOW'S TOOLBAR WHILE THE FORM OWES THERE (the form's symbol of before still in hand in the window of the key, the pointer on the form; the toolbar's `Insert Symbol` of that window, a symbol of the designer's own chosen): the form's symbol of before is given up before the command begins, nothing of the form's is armed under it and the form's line says that the placing is paused and how to go on; the designer's symbol is alone in hand, stays in hand when the pointer comes into the sheet, and one click puts it down; the form, whose line says that its placing is paused, arms nothing at that click (a debt before; after the press: current, in hand, devices, the line; the pointer in the sheet: in hand, devices; after a click: devices, in hand)" \
  [list $o0 $p1 $p2 [list [names $WA] [hand $WA]]] [list 1 [list $WA 1 {RA Z1} $PAUSED] [list 1 {RA Z1}] [list {RA Z1} 0]]

t_armed_then_move
to_form direct
type_fields tlib dev2 symbol
xschem abort_operation
xschem set semaphore 1
set r [bar_press_window {} {Insert Symbol}]
set c [cur]
xschem set semaphore 0
check "P2-2378 A PRESS ON THAT TOOLBAR WHILE THE WINDOW IN FRONT IS IN THE MIDDLE OF A COMMAND is refused, as before, and pays nothing: the window in front stays current, the debt stands, and the form's symbol of before is still in hand in the window of the key (the press went on; current; debts; in hand; devices)" \
  [list $r $c [dict size $::formplace::owed] [hand $WA] [names $WA]] [list 0 $WB 1 1 {RA X1}]
rename ::load_file_dialog {} ; rename ::t_load_file_dialog_2378 ::load_file_dialog

# ── Q: the form's tab in front again with the pointer at rest in the sheet ──
foreach {tag door} {Q1 close Q2 typed} {
  t_reset 0
  go $WA
  xschem new_schematic create {} $FC ; update
  set WC [cur]
  if {$WC eq $WA || ![is_tab $WC]} {
    puts "skip: $tag-2378 the form's tab in front again with the pointer at rest (the tabs are off here)"
    continue
  }
  go $WA ; update
  into .drw
  key_i
  to_form direct
  type_fields
  go $WC ; update
  # (a move taken in the tab in front with no click: nothing gives up what the form left in its own tab)
  xschem select_all ; xschem move_objects start 100 -70
  type_fields tlib dev2 symbol
  set q0 [list [says] [dict size $::formplace::owed]]
  xschem abort_operation ; xschem unselect_all ; xschem set_modify 0
  into .drw
  if {$door eq {close}} {
    focus -force .drw ; update
    event generate .drw <KeyPress-w> -state 4 -x 300 -y 200 ; update
    event generate .drw <KeyRelease-w> -state 4 -x 300 -y 200 ; update
  } else {
    xschem new_schematic switch $WA ; update
  }
  after 300 ; update
  ## W1: what the form's line says in that moment (the tab before it closed, nothing has paid yet)
  if {$door eq {close}} {
    check "W1-2378 THE FORM'S TAB IN FRONT AGAIN BY THE TAB BEFORE IT CLOSED, BEFORE ANYTHING HAS PAID: the form's line no longer gives the reason that its window shows another sheet (it shows the form's sheet again): it says what a hand does now (the sentence before the tab was closed; the line after)" \
      [list [lindex $q0 0] [says]] [list "not placing: press i in the sheet you mean (the window this form was opened from shows another sheet now)" "not placing: click once in this sheet or press i"]
  }
  set q1 [list [cur] [hand $WA] [names $WA]]
  click_here
  set q2 [list [names $WA] [hand $WA] [says]]
  click_here
  check "$tag-2378 THE FORM'S TAB IN FRONT AGAIN WITH THE POINTER AT REST IN THE SHEET ([expr {$door eq {close} ? {the tab in front closed by its key, Ctrl-w} : {a typed switch to the form's tab}}]; the form's symbol of before still in hand in its tab, the Cell changed meanwhile): the FIRST PRESS in the sheet puts nothing down: the symbol of before is given up and the cell the fields name now is in hand, and the form says its line; the NEXT click puts down a device of the cell the fields name (the sentence, a debt; before the press: current, in hand, devices; after the first click: devices, in hand, the line; after the second: devices, in hand)" \
    [list $q0 $q1 $q2 [list [names $WA] [hand $WA]]] \
    [list [list "not placing: press i in the sheet you mean (the window this form was opened from shows another sheet now)" 1] [list $WA 1 {RA X1}] [list {RA Y1} 1 $PLACING2] [list {RA Y1 Y2} 1]]
  catch {destroy .ciform} ; update
}

# ── E: Escape typed in the form's field ──
t_armed_then_move
to_form direct
focus -force .ciform.f.ecell ; update
event generate .ciform.f.ecell <KeyPress-Escape> ; update ; after 100 ; update
set e1 [list [winfo exists .ciform] [cur] [expr {([xschem get ui_state] & 32) != 0}]]
xschem abort_operation
back_into $WA
check "E1-2378 ESCAPE TYPED IN THE FORM'S FIELD while a move of the designer's own rides in the window in front: the form closes and the move is still in hand there; the form's symbol is given up when the pointer is back in the window of the key (the form, current, the move in hand; in hand in the window of the key after the pointer's return)" \
  [list $e1 [hand $WA]] [list [list 0 $WB 1] 0]

# ── K: a key typed in the sheet while the form owes there ──
## THE STATE: the form owes in its tab (its symbol of before still in hand there, the Cell
## changed meanwhile), that tab is in front again by a typed switch, the pointer at rest in
## the sheet. 0 where the tabs are off.
proc t_debt_at_rest {} {
  t_reset 0
  go $::WA
  xschem new_schematic create {} $::FC ; update
  set ::WC [cur]
  if {$::WC eq $::WA || ![is_tab $::WC]} { return 0 }
  go $::WA ; update
  into .drw
  key_i
  to_form direct
  type_fields
  go $::WC ; update
  xschem select_all ; xschem move_objects start 100 -70
  type_fields tlib dev2 symbol
  xschem abort_operation ; xschem unselect_all ; xschem set_modify 0
  into .drw
  xschem new_schematic switch $::WA ; update ; after 200 ; update
  return 1
}
## a key typed in the drawing area under the pointer (its release only where the area is still there)
proc t_key {k} {
  set cv [under] ; focus -force $cv ; update
  event generate $cv <KeyPress-$k> -x 300 -y 200 ; update
  catch {event generate $cv <KeyRelease-$k> -x 300 -y 200} ; update ; after 100 ; update
}
## a button pressed, released, and the pointer moved with button 1 down, in the drawing area
## under the pointer (the motion carries the button's state and moves the real pointer)
proc t_press {b} {
  set cv [under] ; set x [expr {[winfo pointerx .] - [winfo rootx $cv]}] ; set y [expr {[winfo pointery .] - [winfo rooty $cv]}]
  incr ::t_clock 2000
  event generate $cv <ButtonPress-$b> -x $x -y $y -time $::t_clock ; update ; after 60 ; update
}
proc t_release {b} {
  set cv [under] ; set x [expr {[winfo pointerx .] - [winfo rootx $cv]}] ; set y [expr {[winfo pointery .] - [winfo rooty $cv]}]
  event generate $cv <ButtonRelease-$b> -x $x -y $y -state [expr {128 << $b}] -time [expr {$::t_clock + 300}] ; update ; after 100 ; update
}
proc t_drag {dx dy} {
  set cv [under]
  for {set i 1} {$i <= 6} {incr i} {
    set X [expr {[winfo pointerx .] + $dx / 6}] ; set Y [expr {[winfo pointery .] + $dy / 6}]
    event generate $cv <Motion> -x [expr {$X - [winfo rootx $cv]}] -y [expr {$Y - [winfo rooty $cv]}] -state 256 -warp 1 ; update
  }
  after 60 ; update
}
set OTHERS "not placing: press i in the sheet you mean (the window this form was opened from shows another sheet now)"
if {![t_debt_at_rest]} {
  puts "skip: K1-2378 to K4-2378 G1-2378 J1-2378 J2-2378 a key typed in the sheet, the right button as the press that pays, and a press where the pointer's door armed, while the form owes there (the tabs are off here)"
} else {
  rename ::load_file_dialog ::t_load_file_dialog_2378
  proc ::load_file_dialog {args} { return $::SYM3 }
  set k0 [list [dict size $::formplace::owed] [hand $WA] [names $WA]]
  t_key Insert
  set k1 [list [names $WA] [says] [dict size $::formplace::owed]]
  click_here
  rename ::load_file_dialog {} ; rename ::t_load_file_dialog_2378 ::load_file_dialog
  check "K1-2378 THE INSERT KEY TYPED IN THE SHEET WHILE THE FORM OWES THERE (the pointer at rest; a symbol of the designer's own chosen): the key pays: the form's symbol of before is given up, nothing of the form's is armed and its line says that the placing is paused; the key goes on, the designer's symbol is alone in hand, and the next click puts IT down and arms nothing (before: a debt, in hand, devices; after the key: devices, the line, debts; after a click: devices, in hand)" \
    [list $k0 $k1 [list [names $WA] [hand $WA]]] [list [list 1 1 {RA X1}] [list {RA Z1} $PAUSED 0] [list {RA Z1} 0]]

  t_debt_at_rest
  t_key Escape
  check "K2-2378 ESCAPE TYPED IN THE SHEET WHILE THE FORM OWES THERE: the form closes, nothing is in hand, and nothing is owed any more (the form, in hand, devices, debts)" \
    [list [winfo exists .ciform] [hand $WA] [names $WA] [dict size $::formplace::owed]] {0 0 RA 0}

  t_debt_at_rest
  key_i
  set k1 [list [says] [hand $WA] [names $WA] [dict size $::formplace::owed]]
  click_here
  check "K3-2378 THE FORM'S OWN KEY TYPED IN THE SHEET WHILE THE FORM OWES THERE: the key pays and goes on: the form arms the cell its fields name now, nothing is owed any more, and one click puts down a device of that cell (after the key: the line, in hand, devices, debts; after a click: devices)" \
    [list $k1 [names $WA]] [list [list $PLACING2 1 {RA Y1} 0] {RA Y1 Y2}]

  t_debt_at_rest
  t_key Shift_L
  check "K4-2378 A KEY THAT IS ONLY A MODIFIER (Shift) pays nothing: the debt stands, the form's symbol of before is still in hand and its line says how to go on (issue 2448) (debts, in hand, devices, the line)" \
    [list [dict size $::formplace::owed] [hand $WA] [names $WA] [says]] [list 1 1 {RA X1} "not placing: click once in this sheet or press i"]
  catch {destroy .ciform} ; update

  # ── G: the press that pays is used up whole ──
  t_debt_at_rest
  after 600 {catch {destroy .ctxmenu}}
  t_press 3 ; set g0 [winfo exists .ctxmenu] ; t_release 3 ; update ; after 700 ; update
  set g1 [list [names $WA] [hand $WA] [says] $g0]
  click_here
  check "G1-2378 THE RIGHT BUTTON AS THE PRESS THAT PAYS (the form owes in its tab, that tab in front again, the pointer at rest): the click is used up whole: no menu comes and its release puts nothing down; the cell the fields name now is in hand, and the next click puts it down (after the right click: devices, in hand, the line, a menu; after a click: devices)" \
    [list $g1 [names $WA]] [list [list {RA Y1} 1 $PLACING2 0] {RA Y1 Y2}]
  catch {destroy .ciform} ; update

  # ── J: the pointer's door armed, and a press at the same place with no motion between ──
  ## The Enter is GENERATED, and that is right here: no display of ours sends an Enter of the
  ## mode NotifyNormal just before a press (a window manager's grab sends one of a grab mode,
  ## rows H). On a display that did, the form would arm unseen and the same press put it down.
  proc t_enter_here {} {
    set cv [under]
    event generate $cv <Enter> -x [expr {[winfo pointerx .] - [winfo rootx $cv]}] -y [expr {[winfo pointery .] - [winfo rooty $cv]}] ; update
  }
  t_debt_at_rest
  t_enter_here
  set j0 [list [names $WA] [hand $WA] [says] [dict size $::formplace::owed]]
  click_here
  set j1 [list [names $WA] [hand $WA]]
  click_here
  check "J1-2378 AN ENTER OF THE POINTER COMING IN (the form owes, its tab in front again, the pointer at rest) AND A PRESS AT THE SAME PLACE WITH NO MOTION BETWEEN: the door arms the cell of the fields; the press is used up: no device more, the cell still in hand; the next click puts it down (after the Enter: devices, in hand, the line, debts; after the click: devices, in hand; after the next click: devices)" \
    [list $j0 $j1 [names $WA]] [list [list {RA Y1} 1 $PLACING2 0] [list {RA Y1} 1] {RA Y1 Y2}]
  catch {destroy .ciform} ; update

  t_debt_at_rest
  t_enter_here
  lassign [winfo pointerxy .] px py ; warp_to [expr {$px + 3}] $py ; update
  click_here
  check "J2-2378 THE SAME WITH ONE MOTION BETWEEN THE ENTER AND THE PRESS (a control): the press puts the device down and the next one is in hand, as it always did (devices, in hand)" \
    [list [names $WA] [hand $WA]] [list {RA Y1 Y2} 1]
  catch {destroy .ciform} ; update
}

# ── H: a real hand ──
## A REAL HAND (tests/headless/real_keys.py): keys and the pointer's button as the X server
## makes them. A window manager's grab at a real press sends the drawing area a Leave and an
## Enter just BEFORE the press, which an `event generate` never does.
set RK [file join [file dirname [info script]] real_keys.py]
proc t_rk_ok {} { return [expr {[info exists ::env(DISPLAY)] && ![catch {exec python3 $::RK $::env(DISPLAY) probe} p] && [string match {real_keys: ok*} $p]}] }
proc t_settle {{n 8}} { for {set i 0} {$i < $n} {incr i} { catch {update} ; after 30 } }
proc t_rk {args} {
  set ::rk_done 0 ; set ::rk_out {}
  set fd [open "|[concat [list python3 $::RK $::env(DISPLAY) run] $args] 2>@1" r]
  fconfigure $fd -blocking 0
  fileevent $fd readable [list apply {{fd} { append ::rk_out [read $fd] ; if {[eof $fd]} { catch {close $fd} ; set ::rk_done 1 } }} $fd]
  set t [after 20000 {set ::rk_done 2}]
  vwait ::rk_done ; after cancel $t
  update ; after 120 ; update
  return [expr {$::rk_done == 1 && [string match {real_keys: ran*} [string trim $::rk_out]]}]
}
## the real pointer onto a place of the screen, and onto the middle of a widget
proc t_at {x y} { t_rk m:[expr {$x + 5}],[expr {$y + 5}] m:$x,$y w:150 ; t_settle 4 }
proc t_ptr {w} { t_at {*}[centre $w] }
if {![t_rk_ok]} {
  puts "skip: H1-2378 H2-2378 a real hand: the form's tab in front again by Ctrl-W, the pointer at rest, the left button held and let go (no real keys on this display)"
} elseif {![winfo exists .tabs.add]} {
  puts "skip: H1-2378 H2-2378 a real hand: the form's tab in front again by Ctrl-W, the pointer at rest, the left button held and let go (the tabs are off here)"
} else {
  t_reset 0
  go $WA ; update
  t_ptr .drw
  t_rk k:i w:300 ; t_until {expr {[winfo exists .ciform] && [winfo ismapped .ciform]}} 4000 ; t_settle 10
  t_ptr .ciform.f.ecell ; t_rk bd:1 w:60 bu:1 w:250 ; t_settle
  type_fields ; t_settle 6
  set h0 [list [hand $WA] [names $WA]]
  t_ptr .tabs.add ; t_rk bd:1 w:60 bu:1 w:250 ; t_settle 15
  t_ptr .drw ; after 300 ; t_settle 4 ; t_rk bd:1 w:60 bu:1 w:250 ; t_settle
  set h1 [list [llength [ctxs]] [says]]
  t_rk k:Control_L+w w:300 ; t_settle 20 ; after 1500 ; t_settle 10
  set h2 [list [llength [ctxs]] [hand $WA] [names $WA] [says] [dict size $::formplace::owed]]
  t_rk bd:1 w:300 ; t_settle 10
  set h3 [list [expr {[xschem get instances] - [hand $WA]}] [hand $WA] [xschem get modified] [says]]
  t_rk bu:1 w:300 ; t_settle 10 ; after 400 ; t_settle 4
  set h4 [list [expr {[xschem get instances] - [hand $WA]}] [hand $WA] [names $WA]]
  t_rk w:200 bd:1 w:80 bu:1 w:300 ; t_settle 8 ; after 300 ; t_settle 2
  set h5 [list [expr {[xschem get instances] - [hand $WA]}] [hand $WA] [names $WA]]
  check "H1-2378 A REAL HAND: the form by its key in the tab, the cell typed, the tab bar's ` + `, one click in the new tab's sheet (the form says that its window shows another sheet), Ctrl-W with the pointer at rest (the form's line then says to click once in this sheet or press its key); THE LEFT BUTTON PRESSED AND HELD puts nothing down: the cell of the fields is in hand, the sheet is not changed; let go: the same; the next click puts it down (armed: in hand, devices; the new tab: tabs, the line; after Ctrl-W: tabs, in hand, devices, the line, debts; the button held: devices that stand, in hand, the sheet changed, the line; let go: devices that stand, in hand, devices; a second click: the same three)" \
    [list $h0 $h1 $h2 $h3 $h4 $h5] [list [list 1 {RA X1}] [list 2 $OTHERS] [list 1 0 RA "not placing: click once in this sheet or press i" 1] [list 1 1 0 $PLACING] [list 1 1 {RA X1}] [list 2 1 {RA X1 X2}]]
  t_rk k:Escape w:200 ; t_settle 8
  catch {destroy .ciform} ; update

  ## THE FORM'S SECOND ROAD (the release of a click in its sheet arms after a sentence,
  ## ciform::after_drop). While a debt stands the press of that click pays first and is used
  ## up with its release, so no road of a hand comes to it: the row takes the debt away.
  t_reset 0
  go $WA ; update
  t_ptr .drw
  t_rk k:i w:300 ; t_until {expr {[winfo exists .ciform] && [winfo ismapped .ciform]}} 4000 ; t_settle 10
  t_ptr .ciform.f.ecell ; t_rk bd:1 w:60 bu:1 w:250 ; t_settle
  type_fields ; t_settle 6
  t_ptr .tabs.add ; t_rk bd:1 w:60 bu:1 w:250 ; t_settle 15
  t_ptr .drw ; after 300 ; t_settle 4 ; t_rk bd:1 w:60 bu:1 w:250 ; t_settle
  t_rk k:Control_L+w w:300 ; t_settle 20 ; after 1500 ; t_settle 10
  set ::formplace::owed {}
  set s0 [list [hand $WA] [names $WA] $::ciform::refused]
  t_rk bd:1 w:300 ; t_settle 10
  set s1 [list [expr {[xschem get instances] - [hand $WA]}] [hand $WA] [xschem get modified]]
  t_rk bu:1 w:300 ; t_settle 10 ; after 400 ; t_settle 4
  set s2 [list [expr {[xschem get instances] - [hand $WA]}] [hand $WA] [names $WA] [says]]
  t_rk w:200 bd:1 w:80 bu:1 w:300 ; t_settle 8 ; after 300 ; t_settle 2
  set s3 [list [expr {[xschem get instances] - [hand $WA]}] [hand $WA] [names $WA]]
  check "H2-2378 A REAL HAND, THE FORM'S SECOND ROAD (the same steps; the debt taken away by the row, the sentence standing): the left button pressed and held puts nothing down and nothing is in hand; let go: the cell of the fields is in hand; the next click puts it down (before: in hand, devices, the form's mark of a refusal; the button held: devices that stand, in hand, the sheet changed; let go: devices that stand, in hand, devices, the line; a second click: devices that stand, in hand, devices)" \
    [list $s0 $s1 $s2 $s3] [list [list 0 RA 1] [list 1 0 0] [list 1 1 {RA X1} $PLACING] [list 2 1 {RA X1 X2}]]
  t_rk k:Escape w:200 ; t_settle 8
  catch {destroy .ciform} ; update
}

# ── L: the session log ──
t_reset
set LOG {}
catch {set LOG [xschem get actionlog_filename]}
if {$LOG eq {} || ![file exists $LOG]} {
  puts "skip: L1-2378 the lines of a placement in the session log are the same whether the pointer crossed another window or not (no session log: run with --logdir)"
} else {
  ## the lines the session log got since the mark, the comments left out
  proc log_mark {} { set ::lm [string length [rfile $::LOG]] }
  proc log_new {} {
    set o {}
    foreach l [split [string range [rfile $::LOG] $::lm end] \n] { if {$l ne {} && [string index $l 0] ne {#}} { lappend o $l } }
    return $o
  }
  set got {}
  foreach how {round cross} {
    t_reset
    into $WA
    log_mark
    key_i
    if {$how eq {cross}} { to_form $WB } else { to_form round }
    set c1 [cur]
    type_fields
    back_into $WA
    click_here
    key_esc
    lappend got [list [expr {$c1 eq ($how eq {cross} ? $WB : $WA)}] [names $WA] [log_new]]
  }
  lassign $got g1 g2
  set inst 0 ; foreach l [lindex $g2 2] { if {[string match {xschem instance *} $l]} { incr inst } }
  check "L1-2378 THE SESSION LOG: the key in the main window, the fields typed, one click there, Escape: the lines are the same whether the pointer went round the other window or across it, and one of them is the line of the device that was put down (the window crossed was current on the way: round 0, across 1; the devices; the same lines; lines of a device)" \
    [list [lindex $g1 0] [lindex $g2 0] [lindex $g1 1] [lindex $g2 1] [expr {[lindex $g1 2] eq [lindex $g2 2]}] $inst] {1 1 {RA X1} {RA X1} 1 1}
}

t_reset 0
t_finish
