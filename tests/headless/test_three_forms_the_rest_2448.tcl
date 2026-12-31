## Issue 2448: WHAT WAS LEFT OF THE THREE FORMS THAT PUT A THING IN HAND (Create Instance, Add
## Wire Label, Add Pin) after issues 2378, 2399 and 2430. The groups are the points of the
## issue's table: doc/claude/issues/2448-*.md
##
## Rows H on every arm, the rest where there is a display (with the pointer of that display).
## H  the engine alone: H4 a log given again with a symbol, a text, a pin or a paste in hand;
##    H5 a net label's line on a wire with no name; H6 a log that cannot be read; H7 two put-downs and the engine's own line.
## B  a move under way in one tab and a thing in hand in another: the move is still judged.
## A  the engine's own line `re-armed` where a window with a thing in hand is closed, and where
##    another window is pressed.
## R  a right button held, as the click that pays (R) or with nothing owed (Q), and a left click.
## W  a thing in hand in another window or tab when a log is given again.
## S  each form's line with another tab in front, with its own in front again, by a typed line
##    and by a click on the tab; clicked in the other tab.
## C  the pointer that comes in and goes on at once; an Escape at the place it came in at.
## D  the width of each form when its sheet is closed and while keys are typed then; its buttons.
## M  the Library Manager's Place symbol names the sheet.
## K  each form's own everyday way: a key, a name, two clicks, two things.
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
  foreach f {ciform addlabel addpin} { catch {destroy .$f} }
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
set S [test_scratch forms_2448]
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
# ------------------------------------------------------------------ H: on every arm
proc all_names {} { set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [xschem getprop instance $i name] } ; return $o }
proc fresh {} { catch {xschem abort_operation} ; xschem set_modify 0 ; xschem load $::FA ; xschem unselect_all }
## the box a text is typed in, answered at once
proc enter_text {args} { set ::tctx::retval hello ; set ::props {} ; return hello }
set LOG4 [file join $S given.log]
wfile $LOG4 "xschem instance tlib/dev 300 -100 0 0 {name=X1} selected\nxschem instance tlib/dev 300 -200 0 0 {name=X2} selected\nxschem unselect_all"
foreach {what cmd} {
  text   {xschem place_text hello}
  symbol {xschem place_symbol tlib/dev}
  pin    {xschem add_symbol_pin -place IN1 input}
  paste  {xschem select instance 0 ; xschem copy ; xschem unselect_all ; xschem paste}
} {
  fresh ; set at0 [xschem instance_coord 0]
  uplevel #0 $cmd
  uplevel #0 [list replay_action_log $LOG4]
  check "H4-$what a log given again with a $what in hand: the sheet the log makes, nothing in hand" \
    [list [all_names] [expr {[xschem get ui_state] & ~8}] [expr {[xschem instance_coord 0] eq $at0}] [xschem get rects 5] [xschem get texts]] [list {RA X1 X2} 0 1 0 0]
}
wfile [file join $FX bare.sch] "$head\nN 100 -100 200 -100 {}\nC {devices/res.sym} 100 -70 0 0 {name=RA value=1k}"
xschem set_modify 0 ; xschem load [file join $FX bare.sch]
xschem instance lab_pin.sym 150 -100 0 0 {name=l1 lab=n1} selected
check "H5 a net label's line on a wire with no name of its own: the wire holds the net's name, as after the click" [xschem getprop wire 0 lab] n1
xschem set_modify 0 ; xschem load [file join $FX bare.sch] ; set fe $::fluid_editing ; set ::fluid_editing 0
xschem instance lab_pin.sym 150 -100 0 0 {name=l1 lab=n1} selected ; set ::fluid_editing $fe
check "H5b the same with fluid_editing off" [xschem getprop wire 0 lab] n1
fresh ; xschem place_symbol tlib/dev
set rc [catch {uplevel #0 [list replay_action_log [file join $S no_such.log]]}]
check "H6 a log that cannot be read: the error, and the symbol is still in hand" [list $rc [expr {([xschem get ui_state] & 8192) != 0}]] {1 1}
fresh
set sc [file join $S two.tcl]
wfile $sc "set ::XSCHEM_LIBRARY_DEFS {$FX/library.defs}\nset ::fluid_editing 1\nxschem load {$FA}\nxschem place_symbol tlib/dev\nforeach {x y} {300 200 340 260} {\n  xschem callback .drw 6 \$x \$y 0 0 0 0 ; xschem callback .drw 4 \$x \$y 0 1 0 0 ; xschem callback .drw 5 \$x \$y 0 1 0 256\n  puts \"DROP \[xschem get instances\] \[xschem get ui_state\]\"\n  xschem abort_operation ; xschem place_symbol tlib/dev\n}\nxschem abort_operation ; exit 0"
set rc [catch {exec timeout 100 [info nameofexecutable] --nogui --pipe -q --nolog --script $sc < /dev/null 2>@1} out]
check "H7 two devices put down one after the other: both are there, and the engine says no line about itself" \
  [list [regexp -all {DROP } $out] [regexp {DROP 3} $out] [regexp -all {INVARIANT} $out]] {2 1 0}

if {!$GUI} {
  foreach r {B A R Q W S C D M K} { puts "skip: $r-2448 the rows with the forms (no display)" }
  t_finish
}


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
  foreach f {ciform addlabel addpin} { catch {destroy .$f} } ; set ::addlabel::name {} ; set ::addpin::name {} ; catch {update}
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
# ------------------------------------------------------------------ the three forms alike
proc context_menu {} { return 0 }
bind .drw <Key-j> {xschem add_wire_label; break}
bind .drw <Key-y> {addpin::open; break}
proc key_here {k} {
  set cv [under] ; focus -force $cv ; update
  set x [expr {[winfo pointerx .] - [winfo rootx $cv]}] ; set y [expr {[winfo pointery .] - [winfo rooty $cv]}]
  event generate $cv <KeyPress-$k> -x $x -y $y ; update ; event generate $cv <KeyRelease-$k> -x $x -y $y ; update
}
## the form $f asked in the drawing area under the pointer, and a name typed in it
proc ask {f} {
  if {$f eq {ciform}} { key_i ; type_fields ; return }
  key_here [dict get {addlabel j addpin y} $f]
  t_until [list winfo exists .$f] 3000 ; catch {wm geometry .$f +1250+500} ; update ; after 150 ; update
  retype $f {N1 N2 N3}
}
proc retype {f n} {
  if {$f eq {ciform}} { type_fields tlib $n symbol ; return }
  set ::${f}::name $n ; focus -force .$f.f.ename ; update
  event generate .$f.f.ename <KeyRelease-a> ; update ; after 60 ; update
}
proc line {f} { set s {} ; catch {set s [.$f.status cget -text]} ; return $s }
## what is in hand in the window or tab $w: a symbol to be placed, or a form's pin or label
proc held {w} { return [expr {([in_win $w {xschem get ui_state}] & 24576) != 0}] }
proc count {w} { return [in_win $w {expr {[xschem get instances] + [xschem get rects 5]}}] }
proc ev {type b {st 0}} {
  set cv [under] ; set x [expr {[winfo pointerx .] - [winfo rootx $cv]}] ; set y [expr {[winfo pointery .] - [winfo rooty $cv]}]
  incr ::t_clock 2000 ; event generate $cv <$type-$b> -x $x -y $y -state $st -time $::t_clock ; update ; after 50 ; update
}
proc rest {} { update ; after 100 ; update }
proc sheet_at {w x y} {
  set X [expr {int(($x + [xschem get xorigin]) / [xschem get zoom])}] ; set Y [expr {int(($y + [xschem get yorigin]) / [xschem get zoom])}]
  return [list [expr {[winfo rootx $w] + $X}] [expr {[winfo rooty $w] + $Y}]]
}
proc to_wire {} { xschem zoom_full ; update ; walk_to {*}[sheet_at $::WA 150 -100] }
set FORMS {ciform addlabel addpin}
set OTHER {not placing: *shows another sheet now)}

# ------------------------------------------------------------------ B: two tabs, one move
set BLK [file join $S blk_2448.sym]
set b "v {xschem version=3.4.6 file_version=1.2}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -130 -50 130 50 {}"
foreach {n x y} {A0 -150 -40 A1 -150 -20 A2 -150 0 A3 -150 20 A4 -150 40 Z 150 -40} {
  append b "\nB 5 [expr {$x-2.5}] [expr {$y-2.5}] [expr {$x+2.5}] [expr {$y+2.5}] {name=$n dir=inout}\nL 4 $x $y [expr {$x < 0 ? -130 : 130}] $y {}"
}
wfile $BLK $b
set ::fluid_trial_seconds 20
proc scr {x y} { return [list [expr {int(round(($x + [xschem get xorigin]) / [xschem get zoom]))}] [expr {int(round(($y + [xschem get yorigin]) / [xschem get zoom]))}]] }
proc cb {t x y {b 0} {k 0} {s 0}} { lassign [scr $x $y] X Y ; xschem callback .drw $t $X $Y $k $b 0 $s ; update idletasks }
proc pin_nets {} { set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [lsort [xschem instance_nodemap $i]] } ; return $o }
proc block_row {between} {
  t_reset 0
  xschem new_schematic create {} $::FC ; update ; set t2 [cur]
  xschem clear force ; xschem set_modify 0
  foreach y {300 320 340 260 280} { xschem wire 790 $y 850 $y }
  xschem instance $::BLK 1000 300 0 0 {name=b9}
  xschem instance devices/lab_pin 1150 260 2 0 {name=l96 lab=XZ}
  foreach y {300 320 340 260 280} { set i [expr {($y - 260) / 20}] ; xschem instance devices/lab_pin 790 $y 0 0 "name=l8$i lab=XL$i" }
  xschem unselect_all ; xschem zoom_full ; update
  cb 6 1000 300 ; cb 4 1000 300 1 ; cb 6 1000 310 0 0 256 ; cb 6 1000 320 0 0 256 ; cb 5 1000 320 1 0 256
  set n0 [pin_nets] ; set c0 [xschem instance_coord b9]
  xschem unselect_all
  xschem select instance b9 ; cb 6 1000 320 ; cb 2 1000 320 0 109 ; cb 6 1000 330
  set rides [expr {([xschem get ui_state] & 32) != 0}]
  if {$between} {
    xschem new_schematic switch $::WA ; update ; xschem place_symbol tlib/dev ; cb 6 200 -150 ; if {$between == 2} { cb 4 200 -150 1 ; cb 5 200 -150 1 0 256 }
    xschem new_schematic switch $t2 ; update
  }
  cb 6 1000 340 ; cb 4 1000 340 1 ; cb 5 1000 340 1 0 256
  set r [list $rides [expr {[pin_nets] eq $n0}] [expr {[xschem instance_coord b9] eq $c0}]]
  if {$between} { xschem new_schematic switch $::WA ; xschem abort_operation ; xschem new_schematic switch $t2 }
  xschem set_modify 0
  return $r
}
set was {}
foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants intuitive_interface persistent_command enable_stretch} {
  lappend was $v [set ::$v] ; set ::$v [expr {$v ne {enable_stretch}}]
}
set alone [block_row 0]
check "B1 a move that would put a block's pins on its neighbours' nets, nothing in another tab: refused" $alone {1 1 1}
check "B2 the same move with a symbol put in hand in another tab meanwhile: refused as well, every pin on its net" [block_row 1] $alone
check "B3 the same with that symbol put down there before the move goes on" [block_row 2] $alone

## a move in each of two tabs, taken in turns: what the move of the second tab does to its nets
proc turns {both} {
  t_reset 0
  set f [file join $::FX rich.sch]
  wfile $f "$::head\nN 100 -100 300 -100 {}\nN 200 -200 200 0 {}\nN 100 -300 300 -300 {lab=NETR}\nN 350 -350 350 0 {}\nN 300 -300 350 -300 {lab=NETR}\nC {devices/res.sym} 100 -70 0 0 {name=RR value=1k}\nC {devices/res.sym} 300 -70 0 0 {name=SR value=1k}\nC {devices/lab_pin.sym} 100 -300 0 0 {name=l9 lab=NETR}"
  xschem load $f ; xschem unselect_all ; xschem zoom_full
  xschem new_schematic create {} $::FC ; update ; set t2 [cur] ; xschem load $f ; xschem unselect_all ; xschem zoom_full
  xschem select instance SR ; cb 6 300 -70 ; cb 2 300 -70 0 109
  if {$both} { xschem new_schematic switch $::WA ; xschem select instance RR ; cb 6 100 -70 ; cb 2 100 -70 0 109 ; xschem new_schematic switch $t2 }
  cb 6 140 -250
  if {$both} { xschem new_schematic switch $::WA ; cb 6 190 -230 ; cb 4 190 -230 1 ; cb 5 190 -230 1 0 256 ; xschem new_schematic switch $t2 }
  cb 6 180 -290 ; cb 4 180 -290 1 ; cb 5 180 -290 1 0 256
  set w {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend w [xschem wire_coord $i] }
  set r [list [lrange [xschem instance_coord SR] 2 3] [expr {{NETR} in [xschem instance_nodemap RR]}] [lsort $w]]
  xschem set_modify 0 ; xschem new_schematic switch $::WA ; xschem set_modify 0
  return $r
}
set ::enable_stretch 1
set alone [turns 0] ; set both [turns 1]
check "B4 a resistor moved in one tab while another is moved in a second one, in turns: the wires are those of the move alone, and no pin of the other resistor came onto the net NETR" \
  [list [lrange $alone 0 1] [lrange $both 0 1] [expr {$both eq $alone}]] {{{180 -290} 0} {{180 -290} 0} 1}
foreach {v x} $was { set ::$v $x }

# ------------------------------------------------------------------ A: the engine's own line
t_reset ; into $WB ; ask ciform
trace_on
go $WB ; xschem set_modify 0 ; xschem new_schematic destroy $WB {} ; rest
catch {destroy .ciform} ; update ; into $WA
xschem zoom_full ; update ; lassign [xschem instance_coord 0] a a x y ; walk_to {*}[sheet_at $WA $x $y] ; click_here
check "A1 a window closed with a symbol in hand, then a click in the other: no gesture is found still armed" [list [trace_twice] [xschem get lastsel]] {0 1}
t_reset ; into $WA ; ask ciform ; into $WB ; trace_on
xschem zoom_full ; update ; lassign [xschem instance_coord 0] a a x y ; walk_to {*}[sheet_at $WB $x $y] ; click_here
check "A2 a click in a second window while the first has a symbol in hand: none, and the symbol is still in hand" [list [trace_twice] [xschem get lastsel] [held $WA]] {0 1 1}

# ------------------------------------------------------------------ R: two buttons
foreach f $FORMS {
  t_reset 0 ; into $WA ; ask $f ; to_wire
  xschem new_schematic create {} $FB ; update ; set t2 [cur] ; click_here
  xschem set_modify 0 ; xschem new_schematic destroy $t2 {} ; rest
  set n0 [count $WA]
  ev ButtonPress 3 ; set a [held $WA]
  ev ButtonPress 1 1024 ; ev ButtonRelease 1 1280 ; set n1 [count $WA]
  ev ButtonRelease 3 1024
  check "R-$f the right button held as the click that pays, a left click, the right one let go: one thing put down, the next in hand" \
    [list $a [expr {[count $WA] - $n1}] [held $WA] [expr {$n1 - $n0}]] {1 0 1 2}
}

# ------------------------------------------------------------------ Q: nothing owed
foreach f $FORMS { foreach {n evs} {
  Q1 {{ButtonPress 3 0} {ButtonPress 1 1024} {ButtonRelease 1 1280} {ButtonRelease 3 1024}}
  Q2 {{ButtonPress 1 0} {ButtonPress 3 256} {ButtonRelease 1 1280} {ButtonRelease 3 1024}}
} {
  t_reset 0 ; into $WA ; ask $f ; to_wire ; set n0 [count $WA]
  foreach e $evs { ev {*}$e }
  check "$n-$f the right button held beside a left click, nothing owed ([lindex $evs 0 1] pressed first): one thing put down, the next in hand" \
    [list [expr {[count $WA] - $n0}] [held $WA] [string match {placing *} [line $f]]] {1 1 1}
}}

# ------------------------------------------------------------------ W: another window or tab
foreach f $FORMS { foreach how {window tab} {
  t_reset [expr {$how eq {window}}] ; into $WA ; set n0 [count $WA] ; ask $f
  if {$how eq {tab}} { xschem new_schematic create {} $FB ; rest } else { into $WB ; go $WB }
  set o [cur] ; set lg [file join $S other.log]
  wfile $lg "xschem new_schematic switch $WA\nxschem instance tlib/dev2 300 -100 0 0 {name=Y7} selected\nxschem unselect_all"
  uplevel #0 [list replay_action_log $lg] ; rest
  check "W-$f-$how a log that goes to the $how where the form's thing is in hand, given in another one: what the log puts there and no more, nothing in hand, the form paused" \
    [list [expr {[count $WA] - $n0}] [held $WA] [string match {placement paused*} [line $f]] [expr {$o ne $WA}]] {1 0 1 1}
}}

# ------------------------------------------------------------------ S: the line and the tabs
foreach f $FORMS {
  t_reset 0 ; into $WA ; ask $f ; set l0 [line $f] ; set n0 [count $WA]
  xschem new_schematic create {} $FB ; rest ; set t2 [cur]
  set a [string match $OTHER [line $f]]
  tab_by_hand new_schematic switch $WA ; rest ; set b [list [line $f] [held $WA]]
  tab_by_hand new_schematic switch $t2 ; rest ; set c [string match $OTHER [line $f]]
  xschem new_schematic switch $WA ; rest ; set d [list [line $f] [held $WA]]
  check "S1-$f a new tab: the line says that another sheet is shown; its own tab again, by a click and by a typed line: it says `placing`, the thing in hand" \
    [list [string match {placing *} $l0] $a $b $c $d] [list 1 1 [list $l0 1] 1 [list $l0 1]]
  into $WA ; to_wire ; click_here ; set n1 [count $WA]
  check "S2-$f and the first click there puts it down, the next in hand" [list [expr {$n1 - $n0}] [held $WA]] {1 1}
  xschem new_schematic switch $t2 ; rest ; into $WA ; click_here
  xschem new_schematic switch $WA ; rest
  check "S3-$f clicked in the other tab, then its own tab by a typed line: the line no longer says that another sheet is shown" \
    [list [string match {*another sheet*} [line $f]] [string match {not placing: click once in this sheet or *} [line $f]]] {0 1}
}

# ------------------------------------------------------------------ C: the pointer comes in
## the form's place owes: a move rides in the second window while a field of the form is edited
proc owes {f new} {
  t_reset ; into $::WA ; ask $f ; into $::WB ; go $::WB
  xschem unselect_all ; xschem select instance 0 ; key_here m
  walk_to [expr {[winfo pointerx .] + 40}] [expr {[winfo pointery .] + 20}]
  retype $f $new
  key_esc_in $::WB
}
proc key_esc_in {w} { into $w ; key_esc }
## the pointer from below the window to its lower edge, and on to X, Y before anything is handled
proc hop_in {w X Y} {
  set x [expr {[winfo rootx $w] + 60}] ; set e [expr {[winfo rooty $w] + [winfo height $w]}]
  lassign [winfo pointerxy .] x0 y0 ; walk_to $x0 700 ; walk_to $x 700 ; rest
  foreach p [list [list $x [expr {$e - 3}]] [list $X $Y]] {
    lassign $p a b
    event generate . <Motion> -warp 1 -x [expr {$a - [winfo rootx .]}] -y [expr {$b - [winfo rooty .]}] ; update idletasks
  }
  rest
}
foreach {f new} {ciform dev2 addlabel {Q1 Q2} addpin {Q1 Q2}} {
  owes $f $new ; set n0 [in_win $WA {expr {[xschem get instances] + [xschem get rects 5]}}]
  go $WA ; xschem zoom_full ; update ; lassign [sheet_at $WA 150 -100] X Y ; go $WB
  hop_in $WA $X $Y ; set a [held $WA] ; set n1 [count $WA] ; click_here
  check "C1-$f the pointer comes in and is at rest at once: the thing is in hand, and the first click puts it down" [list $a [expr {[count $WA] - $n1}] [held $WA]] {1 1 1}
}
owes ciform dev2
go $WA ; xschem zoom_full ; update ; lassign [xschem instance_coord 0] a a x y ; lassign [sheet_at $WA $x $y] X Y ; go $WB
lassign [winfo pointerxy .] x0 y0 ; walk_to $x0 700 ; walk_to $X 700 ; warp_to $X $Y ; rest
set a [held $WA] ; key_esc ; set b [held $WA] ; click_here
check "C2 Escape at the very place the pointer came in at, then a click there: the click selects, it is not used up" [list $a $b [xschem get lastsel]] {1 0 1}

# ------------------------------------------------------------------ D: the width of a form
foreach f $FORMS {
  t_reset ; into $WB ; ask $f ; set w0 [winfo width .$f]
  go $WB ; xschem abort_operation ; xschem set_modify 0 ; xschem new_schematic destroy $WB {} ; rest ; rest
  set l [line $f] ; set w1 [winfo width .$f]
  check "D1-$f its window closed: the sentence is there and the form is no wider (from $w0 to $w1)" [list [string match {not placing: *is closed)} $l] [expr {$w1 <= $w0}]] {1 1}
  set ws {} ; foreach k {a b c d e f g h} { retype $f [string repeat $k 3] ; rest ; lappend ws [winfo width .$f] }
  check "D3-$f eight names typed then: the form keeps its width ($ws)" [llength [lsort -unique [concat $ws $w1]]] 1
  wm geometry .$f ${w0}x90 ; rest
  set b [winfo children .$f.b] ; set in 1
  foreach w $b { if {![winfo ismapped $w] || [winfo rooty $w] + [winfo height $w] > [winfo rooty .$f] + [winfo height .$f]} { set in 0 } }
  check "D2-$f dragged short: its buttons are in view" $in 1
}

# ------------------------------------------------------------------ M: the Library Manager
t_reset ; catch {library_manager} ; rest
if {[winfo exists .libmgr.status]} {
  rename ::libmgr::current_cell ::libmgr::current_cell_was
  proc ::libmgr::current_cell {} { return {tlib dev} }
  into $WB ; libmgr::place_symbol ; rest
  check "M1 Place symbol after the pointer crossed another window: the line names the sheet the symbol is in hand in" \
    [list [held $WB] [held $WA] [string match "placing tlib/dev in 'sheetB.sch'*" [.libmgr.status cget -text]]] {1 0 1}
  rename ::libmgr::current_cell {} ; rename ::libmgr::current_cell_was ::libmgr::current_cell
  destroy .libmgr
} else { puts "skip: M1-2448 the Library Manager did not open" }

# ------------------------------------------------------------------ K: the everyday way
foreach f $FORMS {
  t_reset 0 ; into $WA ; set n0 [count $WA] ; ask $f ; xschem zoom_full ; update
  foreach x {130 170} { walk_to {*}[sheet_at $WA $x -100] ; click_here }
  xschem abort_operation
  check "K-$f one key, a name, two clicks: two things on the sheet" [expr {[count $WA] - $n0}] 2
}
t_finish
