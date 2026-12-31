## test_label_and_pin_forms_in_the_window_they_were_opened_from_2399.tcl -- issue 2399: the Add
## Wire Label form and the Add Pin form put their label or pin in hand in the tab or window they
## were opened from, not in whatever window the pointer crossed on its way to the form.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_label_and_pin_forms_in_the_window_they_were_opened_from_2399
##
## WHAT WAS MET. Each form is a window of its own, and every arming (a key typed in the name
## field, a drop that arms the next name) called its `-place` command for whatever window was
## current. Opened from one window by the key, the pointer crossing another window's sheet on
## its way to the form: the label was in hand in that other window, none followed the pointer
## back in the window of the key, the first click there put nothing down, and a name could be
## taken off the form's list though nothing was placed. In a window of its own a form armed no
## next name after a drop, and Escape typed in that window's sheet left the form up.
##
## Every group of rows runs once for each form: the rows of Add Wire Label end in `w`, the rows
## of Add Pin in `p`.
## N  one window, as before: the form's words, the drop on the wire and the next name, the
##    list run out, F3, Escape; the same with `persistent_command` off.
## A  two windows, a REAL pointer: the key in the main window, the pointer across the other
##    window to the form, two names typed, back, two clicks. Escape typed in the form. The
##    files after a Save. The form's `Close`.
## B  the form opened in the other window and used there: the next name after a drop, Escape
##    typed in its sheet; the form opened again from another window moves there; a click in a
##    window the form was not opened from is no drop of its label.
## R  nothing armed, one sentence in the form: the window of the key closed; another tab in
##    front of it; a command under way in the window in front; in the window of the key; a move
##    in hand in the window in front. The way out each sentence names, and the pointer back
##    in the form's own sheet: the name is in hand again without a key or a click.
## D  a name the form had in hand BEFORE such a sentence: given up, and the name the field
##    says now armed, the moment the pointer is back in the form's window; the form closed in
##    that moment; a move of the designer's own in the form's window is left alone. D4: the
##    label form and a Create Instance form up at once.
## X  the form's tab made a window of its own with a name in hand; the form's sheet closed by
##    the main window's close button.
## Q  the form's tab in front again with the pointer at rest in the sheet (the tab in front
##    closed by its key; a typed switch): the first press puts nothing down, the next click
##    puts down the name the field says.
## E  Escape typed in the form's field leaves a move that rides in another window in hand.
## M  the label form's debt and a PIN's preview in hand in its window: the pin stays in hand.
## K  a KEY typed in the sheet while a form owes there (its tab in front again, the pointer at
##    rest): the Insert key and a symbol of the designer's own; Escape; the form's own key; a
##    key that is only a modifier.
## G  the press that pays is used up whole: the right button as that press; button 1 with the
##    pointer moved while it is down.
## J  an Enter of the pointer coming in (generated) and a press at the same place with no
##    motion between; the same with one motion between.
## H  a real hand (real keys, a real pointer): the form by its key, the tab bar's ` + `, one
##    click in the new tab, Ctrl-W with the pointer at rest, the left button held and let go.
## T  tabs in one window: opened in a tab and used in that tab, as before; tabs and a window.
## V  the Add Pin form asked in a symbol sheet while the other window shows a schematic.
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
  catch {destroy .addlabel} ; catch {destroy .addpin}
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
set S [test_scratch forms_2399]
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

# THE FIXTURE, in the suite's own folder: sheets of one resistor and one wire each
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx]
# (a library of one cell, for the row where a Create Instance form is up beside the label form)
wfile [file join $FX tlib dev symbol dev.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=X1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=P dir=inout}"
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
## 1 where a label or a pin of a form is in hand in the tab or window $w
proc hand {w} { return [expr {([in_win $w {xschem get ui_state}] & 16384) != 0}] }
proc names {w} { return [in_win $w { set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [xschem getprop instance $i name] } ; set o }] }
## the names on the sheet of the tab or window $w, in their order: those put down, and after
## them the one in hand
proc labs {w} { return [in_win $w { set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { set l [xschem getprop instance $i lab] ; if {$l ne {}} { lappend o $l } } ; set o }] }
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
set r0w [catch {xschem add_wire_label} e0]
set r0p [catch {xschem add_symbol_pin} e0]
if {!$GUI} {
  check "N0-2399 WITHOUT A DISPLAY the forms are not opened and nothing is raised, as before (raised: Add Wire Label, Add Pin; a label or pin in hand)" \
    [list $r0w $r0p [expr {([xschem get ui_state] & 16384) != 0}]] {0 0 0}
  puts "skip: N1w-2399 to V1p-2399 the two forms, two windows, a real pointer, tabs, the refusals, the session log, a symbol sheet (no display: each form is a window)"
  t_finish
}
catch {destroy .addlabel} ; catch {destroy .addpin} ; update
check "N0-2399 `xschem add_wire_label` and `xschem add_symbol_pin` raise nothing (each form came up and is closed again)" \
  [list $r0w $r0p [winfo exists .addlabel] [winfo exists .addpin]] {0 0 0 0}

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
## the pointer, already in the drawing area $cv of the tab or window $w, onto the point ($x, $y)
## of its sheet; answers where the engine has the pointer then
proc onto {w cv x y} {
  lassign [in_win $w {list [xschem get xorigin] [xschem get yorigin] [xschem get zoom]}] xo yo z
  set X [expr {[winfo rootx $cv] + int(round(($x + $xo) / $z))}]
  set Y [expr {[winfo rooty $cv] + int(round(($y + $yo) / $z))}]
  if {[under] ne $cv} { lassign [centre $cv] cx cy ; warp_to $cx $cy }
  walk_to $X $Y ; update ; after 60 ; update
  return [in_win $w {list [xschem get mousex_snap] [xschem get mousey_snap]}]
}
## a press and a release of button 1 where the pointer is, on the drawing area under it. Each
## click carries a time of its own, two seconds after the click before (clicks with no time on
## them count as a double click at any pace)
set ::t_clock 100000
proc click_here {} {
  set cv [under]
  set x [expr {[winfo pointerx .] - [winfo rootx $cv]}] ; set y [expr {[winfo pointery .] - [winfo rooty $cv]}]
  incr ::t_clock 2000
  event generate $cv <ButtonPress-1> -x $x -y $y -time $::t_clock ; update
  event generate $cv <ButtonRelease-1> -x $x -y $y -time [expr {$::t_clock + 60}] ; update ; after 100 ; update
}
## a key typed in the drawing area under the pointer
proc key {k} {
  set cv [under]
  focus -force $cv ; update
  set x [expr {[winfo pointerx .] - [winfo rootx $cv]}] ; set y [expr {[winfo pointery .] - [winfo rooty $cv]}]
  event generate $cv <KeyPress-$k> -x $x -y $y ; update
  event generate $cv <KeyRelease-$k> -x $x -y $y ; update ; after 60 ; update
}
## the form's own key typed in the drawing area under the pointer
proc key_form {} {
  key $::K
  t_until {winfo exists $::FORM} 3000
  catch {wm geometry $::FORM +1250+200} ; update ; after 150 ; update
}
## the pointer onto the form: straight (`how` direct), across the drawing area `how`, or round
## under the windows (`how` round)
proc to_form {how} {
  lassign [centre $::FORM] fx fy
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
## the names typed into the form: the field's value, and a key released in it
proc typed {text} {
  set ::${::NS}::name $text
  focus -force $::FORM.f.ename ; update
  event generate $::FORM.f.ename <KeyRelease-a> ; update ; after 60 ; update
}
proc says {} { set s {} ; catch {set s [$::FORM.status cget -text]} ; return $s }
proc field {} { return [set ::${::NS}::name] }
## the form's line of a name in hand: in the window in front, or (with `in`) in the sheet named
proc line {name more {in {}}} {
  if {$::NS eq {addlabel}} {
    if {$in eq {}} { return "placing '$name'$more -- click ON a wire or pin to drop; Esc finishes" }
    return "placing '$name'$more in '$in' -- click ON a wire or pin there to drop; Esc finishes"
  }
  if {$in eq {}} { return "placing '$name' (inout)$more -- click to place; Ctrl+MMB cycles type; Esc finishes" }
  return "placing '$name' (inout)$more in '$in' -- click there to place; Ctrl+MMB cycles type; Esc finishes"
}
set Q { (+1 queued)}
proc all_placed {} {
  return [expr {$::NS eq {addlabel} ? {all labels placed -- type more names, or Esc/Close to finish} : {all pins placed -- type more names, or Esc/Close to finish}}]
}
## THE STATE A GROUP OF ROWS BEGINS WITH, whatever the rows before left: no form, nothing in
## hand, every tab and window but the main one closed unasked, the main window on sheetA, and
## (with `two`) a window of its own made anew on sheetB in the middle of the screen; every
## sheet whole in its window
proc t_reset {{two 1}} {
  catch {destroy .addlabel} ; catch {destroy .addpin} ; catch {update}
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
  xschem zoom_full ; update
  set ::WB {} ; set ::TB {}
  if {$two} {
    xschem new_schematic create_window {} $::FB ; update
    foreach w [ctxs] { if {$w ne $::WA} { set ::WB $w } }
    set ::TB [winfo toplevel $::WB]
    lay $::TB 560x500+600+60 ; raise $::TB ; update ; after 200 ; update
    in_win $::WB {xschem zoom_full} ; update
  }
  catch {xschem statusmsg {}}
}
## how many times a command made another tab or window current while `script` ran
proc t_switch_seen {cmd op} { if {[lindex $cmd 1] eq {new_schematic} && [lindex $cmd 2] eq {switch}} { incr ::t_sw } }
proc t_switches {script} {
  set ::t_sw 0
  trace add execution xschem enter t_switch_seen
  catch {uplevel #0 $script}
  trace remove execution xschem enter t_switch_seen
  return $::t_sw
}
## the lines the session log got since the mark, the comments left out
set LOG {}
catch {set LOG [xschem get actionlog_filename]}
proc log_mark {} { set ::lm [string length [rfile $::LOG]] }
proc log_new {} {
  set o {}
  foreach l [split [string range [rfile $::LOG] $::lm end] \n] { if {$l ne {} && [string index $l 0] ne {#}} { lappend o $l } }
  return $o
}
## the key the menu shows for an entry of the Symbol menu is set (and answered as it was)
proc menu_key {label {to {}}} {
  set m .menubar.sym
  set was {}
  for {set i 0} {$i <= [$m index end]} {incr i} {
    if {[$m type $i] eq {command} && [$m entrycget $i -label] eq $label} {
      set was [$m entrycget $i -accelerator]
      $m entryconfigure $i -accelerator $to
    }
  }
  return $was
}

## THE STATE of the rows K: the form owes in its tab (its first name still in hand there, the
## name changed meanwhile), that tab is in front again by a typed switch, the pointer at rest
## on the wire. 0 where the tabs are off.
proc t_debt_at_rest {} {
  t_reset 0
  go $::WA
  xschem new_schematic create {} $::FC ; update
  set ::WC [cur]
  if {$::WC eq $::WA || ![is_tab $::WC]} { return 0 }
  xschem zoom_full ; update
  go $::WA ; update
  into .drw
  key_form
  to_form direct
  typed "n1 n2"
  go $::WC ; update
  xschem select_all ; xschem move_objects start 100 -70
  typed "zz n2"
  xschem abort_operation ; xschem unselect_all ; xschem set_modify 0
  onto $::WC .drw 150 -100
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
## an Enter of the pointer coming in, generated on the drawing area under the pointer, where it is
proc t_enter_here {} {
  set cv [under]
  event generate $cv <Enter> -x [expr {[winfo pointerx .] - [winfo rootx $cv]}] -y [expr {[winfo pointery .] - [winfo rooty $cv]}] ; update
}

foreach {T K FORM NS DEV AGAIN MENU WHAT} {
  w l .addlabel addlabel l {press l} {Add Wire Label}   {ADD WIRE LABEL}
  p p .addpin   addpin   p {press p} {Place symbol pin} {ADD PIN}
} {
  set D12 "RA ${DEV}1 ${DEV}2"
  set GONE   "not placing: $AGAIN in the sheet you mean (the sheet this form was opened from is closed)"
  set OTHER  "not placing: $AGAIN in the sheet you mean (the window this form was opened from shows another sheet now)"
  set INHAND "not placing: put down what is in hand in the window in front, or press Esc there, then $AGAIN in the sheet you mean"
  set HELD   "not placing: let the command under way in the window this form was opened from end, then $AGAIN there"
  set BUSY   "not placing: let the command under way in the window in front end, then $AGAIN in the sheet you mean"
  set PAUSED "placement paused -- press $K or edit the name to go on"

  # ── N: one window, as before ──
  set one {}
  foreach pc {1 0} {
    set ::persistent_command $pc
    t_reset 0
    if {$pc} { trace_on }
    into $WA
    key_form
    set c0 [cur]
    to_form direct
    typed "n1 n2"
    set s1 [says] ; set h1 [hand $WA] ; set e1 [field]
    set p1 [onto $WA .drw 150 -100]
    click_here
    set a1 [list [names $WA] [hand $WA] [field] [says] [sits_at $WA ${DEV}1 150 -100]]
    onto $WA .drw 180 -100
    click_here
    set a2 [list [names $WA] [hand $WA] [field] [says] [sits_at $WA ${DEV}2 180 -100]]
    click_here
    set a3 [list [names $WA] [hand $WA] [winfo exists $FORM]]
    lappend one [list $c0 $s1 $h1 $e1 $p1 $a1 $a2 $a3]
    if {$pc} {
      to_form direct
      typed "n3"
      onto $WA .drw 160 -100
      key F3
      set f1 [list [hand $WA] [winfo exists $FORM] [names $WA]]
      key Escape
      set f2 [list [winfo exists $FORM] [hand $WA] [names $WA]]
      click_here
      set f3 [hand $WA]
      set tw [trace_twice]
    }
  }
  check "N1$T-2399 $WHAT, ONE WINDOW, AS BEFORE: the key in the sheet, two names typed: the first is in hand there and the form says its line; one click on the wire puts it down where the pointer is, the form's list is one name shorter and the next name is in hand; a second click puts that one down and the form says that all are placed; a third click arms nothing (the form's window; its line; in hand; the list; the pointer; after one click: devices, in hand, the list, the line, put down at the pointer; after two; after three: devices, in hand, the form)" \
    [lindex $one 0] [list $WA [line n1 $Q] 1 {n1 n2} {150 -100} [list $D12 1 n2 [line n2 {}] 1] [list $D12 0 {} [all_placed] 1] [list $D12 0 1]]
  check "N2$T-2399 $WHAT, ONE WINDOW, AS BEFORE: with a name in hand, F3 typed in the sheet changes nothing (this form is the command's own form), and Escape typed in the sheet ends the placing and closes the form; what was put down stays, the one in hand is gone, and a click afterwards arms nothing (after F3: in hand, the form, devices; after Escape: the form, in hand, devices; in hand after a click)" \
    [list $f1 $f2 $f3] [list [list 1 1 "$D12 ${DEV}3"] [list 0 0 $D12] 0]
  check "N3$T-2399 $WHAT, ONE WINDOW, AS BEFORE: with `persistent_command` off every answer of row N1 is the same" [expr {[lindex $one 1] eq [lindex $one 0]}] 1
  check "N4$T-2399 no engine line of a gesture armed twice in these rows" $tw 0
  set ::persistent_command 1

  # ── A: two windows, a real pointer ──
  t_reset
  trace_on
  into $WA
  set c0 [cur]
  key_form
  to_form $WB
  set u1 [under] ; set c1 [cur]
  typed "n1 n2"
  set s1 [says] ; set c2 [cur]
  set h1 [list [hand $WA] [hand $WB]]
  check "A1$T-2399 $WHAT, A REAL POINTER: the key in the main window, the pointer across the other window's sheet to the form (that window is the current one then), two names typed: the first is in hand in the window of the KEY and none in the window that was crossed; the form's line names the sheet it waits in; the window in front is the current one again and holds nothing new (current at the key; the form up; under the pointer on the way; current then; the line; current after; in hand in the window of the key, in the other; the other's devices)" \
    [list $c0 [winfo exists $FORM] [expr {[winfo toplevel $u1] eq $FORM}] $c1 $s1 $c2 $h1 [names $WB]] \
    [list $WA 1 1 $WB [line n1 $Q sheetA.sch] $WB {1 0} RB]
  back_into $WA
  set c3 [cur]
  onto $WA .drw 150 -100
  click_here
  set g1 [list [names $WA] [names $WB] [list [hand $WA] [hand $WB]] [field] [says] [sits_at $WA ${DEV}1 150 -100]]
  onto $WA .drw 180 -100
  click_here
  set g2 [list [names $WA] [names $WB] [list [hand $WA] [hand $WB]] [field] [says]]
  check "A2$T-2399 $WHAT, THE POINTER BACK IN THE WINDOW OF THE KEY, TWO CLICKS on its wire: the first name is put down there, where the pointer is, and the second is in hand there; the second click puts that one down and the form says that all are placed; the other window holds nothing new and nothing in hand (current; after one click: devices of the window of the key, of the other, in hand, the list, the line, put down at the pointer; after two)" \
    [list $c3 $g1 $g2] [list $WA [list $D12 RB {1 0} n2 [line n2 {}] 1] [list $D12 RB {0 0} {} [all_placed]]]
  check "A3$T-2399 the engine wrote no line of a gesture armed while another one was still armed" [trace_twice] 0

  # Escape typed in the FORM after the pointer crossed the other window again
  trace_on
  lassign [centre $WB] bx by
  lassign [winfo pointerxy .] x0 y0
  walk_to $x0 700 ; walk_to $bx 700 ; walk_to $bx $by
  to_form direct
  typed "n3"
  set h0 [list [cur] [hand $WA] [hand $WB]]
  focus -force $FORM.f.ename ; update
  event generate $FORM.f.ename <KeyPress-Escape> ; update ; after 100 ; update
  check "A4$T-2399 $WHAT, ESCAPE TYPED IN THE FORM, the other window crossed on the way: the form closes and the name it had in hand in the window of the key is given up; nothing is in hand anywhere and what was put down stays (before: current, in hand in the window of the key, in the other; the form; in hand; devices)" \
    [list $h0 [winfo exists $FORM] [list [hand $WA] [hand $WB]] [names $WA] [names $WB]] [list [list $WB 1 0] 0 {0 0} $D12 RB]
  set wasB [rfile $FB]
  go $WA ; xschem save ; go $WB ; xschem save
  # (the devices of the first file but its own resistor)
  set newA -1 ; foreach l [split [rfile $FA] \n] { if {[string match "C \{*" $l]} { incr newA } }
  check "A5$T-2399 $WHAT, THE FILES AFTER A SAVE of both sheets: the sheet of the key holds the two that were put down, and the other sheet's file is what it was, byte for byte (new devices in the first file; the second file unchanged; an engine line of a gesture armed twice)" \
    [list $newA [expr {[rfile $FB] eq $wasB}] [trace_twice]] {2 1 0}

  # the form's `Close` button with a name in hand in the window of the key
  t_reset
  into $WA
  key_form
  to_form $WB
  typed "n1"
  set h0 [list [cur] [hand $WA] [hand $WB]]
  catch {$FORM.b.close invoke} ; update
  check "A8$T-2399 $WHAT, THE FORM'S `Close` BUTTON, the other window crossed on the way: the form goes and the name it had in hand in the window of the key is given up; nothing is in hand anywhere and the window in front is still the current one (before: current, in hand in the window of the key, in the other; after: the form, current, in hand, devices of the window of the key)" \
    [list $h0 [winfo exists $FORM] [cur] [list [hand $WA] [hand $WB]] [names $WA]] [list [list $WB 1 0] 0 $WB {0 0} RA]

  # ── B: the form opened in the other window and used there ──
  t_reset
  trace_on
  set esc0 [bind $WB <Key-Escape>]
  into $WB
  key_form
  set c0 [cur]
  to_form direct
  typed "n1 n2"
  set s1 [says] ; set h1 [list [hand $WA] [hand $WB]]
  onto $WB $WB 150 -100
  click_here
  set n1 [list [names $WB] [hand $WB] [field] [says]]
  onto $WB $WB 180 -100
  click_here
  check "B1$T-2399 $WHAT, OPENED IN A WINDOW OF ITS OWN AND USED THERE: the first name is in hand in that window, the form says its line; one click puts it down, THE FORM'S LIST IS ONE NAME SHORTER AND THE NEXT NAME IS IN HAND, as in the main window, and a second click puts that one down too; the main window holds nothing new and nothing in hand (the form's window; its line; in hand main, other; after one click: devices, in hand, the list, the line; after two; the main window's devices; in hand there)" \
    [list $c0 $s1 $h1 $n1 [list [names $WB] [hand $WB] [field] [says]] [names $WA] [hand $WA]] \
    [list $WB [line n1 $Q] {0 1} [list "RB ${DEV}1 ${DEV}2" 1 n2 [line n2 {}]] [list "RB ${DEV}1 ${DEV}2" 0 {} [all_placed]] RA 0]
  to_form direct
  typed "n3"
  onto $WB $WB 160 -100
  set h0 [hand $WB]
  key Escape
  set e1 [list [winfo exists $FORM] [hand $WB] [names $WB]]
  click_here
  check "B2$T-2399 $WHAT, ESCAPE TYPED IN THAT WINDOW'S SHEET with a name in hand ends the placing and closes the form, as in the main window; a click afterwards arms nothing, and the sheet's Escape is what it was before the form (in hand before; the form, in hand, devices; in hand after a click; the binding as before; an engine line of a gesture armed twice)" \
    [list $h0 $e1 [hand $WB] [expr {[bind $WB <Key-Escape>] eq $esc0}] [trace_twice]] [list 1 [list 0 0 "RB ${DEV}1 ${DEV}2"] 0 1 0]

  t_reset
  trace_on
  into $WA
  key_form
  to_form round
  typed "n1 n2"
  set h0 [list [hand $WA] [hand $WB]]
  back_into $WB
  key_form
  set c1 [cur]
  set h1 [list [hand $WA] [hand $WB]] ; set s1 [says]
  onto $WB $WB 150 -100
  click_here
  set n1 [list [names $WA] [names $WB]] ; set h2 [list [hand $WA] [hand $WB]]
  back_into $WA
  click_here
  check "B3$T-2399 $WHAT, THE FORM OPENED AGAIN FROM ANOTHER WINDOW MOVES THERE (the way out every sentence names): opened from the main window, then the key in the other window: what the form held in hand in the main window is given up and the name is in hand in the window of the second key; a click there puts it down and arms the next; a click in the main window then puts nothing down and arms nothing (in hand after the first key; current at the second; in hand after it; the line; devices after a click; in hand; the main window after a click there; an engine line of a gesture armed twice)" \
    [list $h0 $c1 $h1 $s1 $n1 $h2 [list [names $WA] [hand $WA]] [trace_twice]] [list {1 0} $WB {0 1} [line n1 $Q] [list RA "RB ${DEV}1 ${DEV}2"] {0 1} {RA 0} 0]

  t_reset
  into $WB
  key_form
  to_form direct
  typed "n1 n2"
  set h0 [list [hand $WA] [hand $WB]] ; set s0 [says]
  back_into $WA
  onto $WA .drw 150 -100
  set sw [t_switches click_here]
  set h1 [list [hand $WA] [hand $WB] [names $WA] [field] [expr {[says] eq $s0}] $sw]
  back_into $WB
  onto $WB $WB 150 -100
  click_here
  check "B4$T-2399 $WHAT, A CLICK IN A WINDOW THE FORM WAS NOT OPENED FROM IS NO DROP OF ITS NAME: the form opened in the other window, a name in hand there: a click on the main window's wire puts nothing down, takes no name off the form's list, leaves the form's line as it was, and the form's window is not made current for it, not even for a moment; the name is still in hand in the form's window, and a click on that window's wire then puts it down and arms the next (in hand main, other; after a click in the main window: in hand, its devices, the list, the line as before, windows made current by a command during the click; after a click in the form's window: its devices, in hand, the list, the main window's devices)" \
    [list $h0 $h1 [list [names $WB] [hand $WB] [field] [names $WA]]] [list {0 1} [list 0 1 RA {n1 n2} 1 0] [list "RB ${DEV}1 ${DEV}2" 1 n2 RA]]

  # ── R: nothing armed, one sentence ──
  t_reset
  into $WB
  key_form
  to_form direct
  typed "n1"
  set h0 [list [hand $WA] [hand $WB]]
  catch { go $WB ; xschem abort_operation ; xschem set_modify 0 ; xschem new_schematic destroy $WB {} ; update }
  set gone [expr {$WB ni [ctxs]}]
  into $WA
  to_form round
  typed "n1 n2"
  set r1 [list [says] [hand $WA] [set ::${NS}::armed]]
  back_into $WA
  onto $WA .drw 150 -100
  click_here
  set r2 [list [says] [hand $WA] [names $WA] [field]]
  key_form
  set r3 [list [says] [hand $WA]]
  check "R1$T-2399 $WHAT, THE WINDOW OF THE KEY IS CLOSED while the form is up: names typed arm nothing in the window that is left, and the form says one sentence that names the way out; a click in the window that is left puts nothing down and takes no name off the list; the way out (the key in the sheet that is meant) arms there (in hand before; the window closed; the sentence, in hand, armed; after a click: the sentence, in hand, devices, the list; after the key: the line, in hand)" \
    [list $h0 $gone $r1 $r2 $r3] [list {0 1} 1 [list $GONE 0 0] [list $GONE 0 RA {n1 n2}] [list [line n1 $Q] 1]]
  # the sentence where the menu shows no key for the form: the menu's entry is named
  t_reset
  into $WB
  key_form
  catch { go $WB ; xschem abort_operation ; xschem set_modify 0 ; xschem new_schematic destroy $WB {} ; update }
  set mk [menu_key $MENU {}]
  go $WA
  typed "n1"
  set s0 [says]
  menu_key $MENU $mk
  check "R6$T-2399 $WHAT, THE WAY OUT IS NAMED AS IT CAN BE TAKEN: where the menu shows no key for the form, the sentence names the menu's entry" \
    $s0 "not placing: use Symbol > $MENU in the sheet you mean (the sheet this form was opened from is closed)"

  t_reset 0
  go $WA
  xschem new_schematic create {} $FC ; update
  set WC [cur]
  if {$WC eq $WA || ![is_tab $WC]} {
    puts "skip: R2$T-2399 R7$T-2399 S1$T-2399 T1$T-2399 T2$T-2399 another tab in front of the tab of the key; the form opened in a tab and used there; a tab of the main window and a window of its own (the tabs are off here)"
  } else {
    xschem zoom_full ; update
    go $WA ; update
    into .drw
    key_form
    to_form direct
    typed "n1 n2"
    set h0 [list [hand $WA] [hand $WC]]
    go $WC ; update
    set q1 [tab_queue LIST]
    trace_on
    into .drw
    click_here
    set qa [tab_queue LIST] ; set ca [cur] ; set fa [front]
    set r1 [list [says] [hand $WA] [hand $WC] [names $WC] $ca $fa [expr {$qa eq $q1}] [field]]
    to_form direct
    typed "n1 n2"
    set ca [cur] ; set fa [front]
    set r2 [list [says] [hand $WA] [hand $WC] $ca $fa]
    go $WA ; update
    into .drw
    set rb [list [says] [hand $WA] [hand $WC] [field]]
    go $WC ; update
    into .drw
    click_here
    set rc [list [says] [hand $WA] [hand $WC] [names $WC]]
    # and the way out the sentence names: the key in the tab that is meant
    key_form
    set r3 [list [says] [hand $WA] [hand $WC]]
    check "R2$T-2399 $WHAT, ANOTHER TAB IN FRONT OF THE TAB OF THE KEY: a click in the tab that is in front puts nothing down there and takes no name off the list, the name the form left in hand in the tab of the key is given up, and the form says one sentence; the tab in front stays in front and current and the order of the tabs is as it was; names typed say the same; THE TAB OF THE KEY IN FRONT AGAIN and the pointer in the sheet: the name is in hand there without a key or a click; the other tab in front again and a click there: the sentence; and the way out the sentence names (the key in the tab that is meant) makes that tab the form's: the name is in hand in the tab of the second key (in hand before; after a click in the other tab: the sentence, in hand, its devices, current, in front, the order, the list; after the names; the tab of the key in front again: the line, in hand, the list; the other tab and a click: the sentence, in hand, its devices; after the key: the line, in hand first tab, this tab; an engine line of a gesture armed twice)" \
      [list $h0 $r1 $r2 $rb $rc $r3 [trace_twice]] \
      [list {1 0} [list $OTHER 0 0 RC $WC $WC 1 {n1 n2}] [list $OTHER 0 0 $WC $WC] [list [line n1 $Q] 1 0 {n1 n2}] [list $OTHER 0 0 RC] [list [line n1 $Q] 0 1] 0]
    catch {destroy $FORM} ; update
    go $WC ; xschem abort_operation ; xschem set_modify 0 ; xschem load $FC ; update ; xschem zoom_full ; update
    go $WA ; xschem abort_operation ; xschem set_modify 0 ; xschem load $FA ; update ; xschem zoom_full ; update

    # Escape typed in the tab in front while the form holds a name in hand in the tab of the key
    go $WA ; update
    into .drw
    key_form
    to_form direct
    typed "n1"
    set h0 [list [hand $WA] [hand $WC]]
    go $WC ; update
    into .drw
    key Escape
    set ca [cur] ; set fa [front]
    check "R7$T-2399 $WHAT, ESCAPE TYPED IN ANOTHER TAB while the form holds a name in hand in the tab of the key: the form closes, as before, and the name in the tab that is not in front is given up; the tab in front stays in front and current (in hand before; the form; current; in front; in hand after)" \
      [list $h0 [winfo exists $FORM] $ca $fa [list [hand $WA] [hand $WC]]] [list {1 0} 0 $WC $WC {0 0}]
    catch {destroy $FORM} ; update
    go $WA ; xschem abort_operation ; xschem set_modify 0 ; xschem load $FA ; update ; xschem zoom_full ; update

    # the tab of the key brought in front again by its tab button while the pointer rests in the sheet
    into .drw
    key_form
    to_form direct
    typed "n1 n2"
    go $WC ; update
    into .drw
    click_here
    set t0 [list [says] [hand $WA]]
    tab_by_hand new_schematic switch $WA ; update ; after 200 ; update
    check "R8$T-2399 $WHAT, THE TAB OF THE KEY BROUGHT IN FRONT AGAIN BY ITS TAB BUTTON while the pointer rests in the sheet (no pointer comes in): the name is in hand there again all the same, without a key or a click (the other tab in front after a click: the sentence, in hand; the tab of the key in front again: current, the line, in hand, the list)" \
      [list $t0 [list [cur] [says] [hand $WA] [field]]] [list [list $OTHER 0] [list $WA [line n1 $Q] 1 {n1 n2}]]
    catch {destroy $FORM} ; update
    go $WA ; xschem abort_operation ; xschem set_modify 0 ; xschem load $FA ; update

    # the first tab closed while the form of the second tab is up: the sheet of the key is given
    # the first tab's name, and the form finds it by its number
    go $WC ; update
    into .drw
    key_form
    set n0 {} ; catch {set n0 [set ::${NS}::place]}
    go $WA ; update
    xschem set_modify 0
    close_schematic_entry ; update
    set left {} ; foreach e [xschem windows] { lappend left [list [lindex $e 0] [file tail [lindex $e 4]] [expr {[lindex $e 5] eq $n0}]] }
    to_form direct
    typed "n1"
    set s1 [list [says] [sheet] [expr {([xschem get ui_state] & 16384) != 0}]]
    catch {destroy $FORM} ; update
    check "S1$T-2399 $WHAT, THE FIRST TAB CLOSED WHILE THE FORM OF THE SECOND TAB IS UP (File > Close schematic in the first tab): the sheet of the key is the one that is left, under the first tab's name and with the number the form noted; a name typed is in hand in it (what is left: name, sheet, the noted number; the line, the sheet, in hand)" \
      [list $left $s1] [list [list [list $WA sheetC.sch 1]] [list [line n1 {}] sheetC.sch 1]]
    xschem abort_operation ; xschem set_modify 0 ; xschem load $FA ; update ; xschem zoom_full ; update
    xschem new_schematic create {} $FC ; update
    set WC [cur]
    xschem zoom_full ; update

    # tabs in one window: opened in a tab and used in that tab
    go $WC ; update
    into .drw
    key_form
    set c0 [cur]
    to_form direct
    typed "n1 n2"
    set s1 [says] ; set h1 [list [hand $WA] [hand $WC]]
    onto $WC .drw 150 -100
    click_here
    check "T1$T-2399 $WHAT, TABS IN ONE WINDOW, AS BEFORE: the key in the tab in front, two names typed, one click on the wire: the first name is put down in that tab and the next is in hand there; the other tab holds nothing new and nothing in hand (the form's tab; its line; in hand first tab, this tab; devices; in hand; the list; the first tab's)" \
      [list $c0 $s1 $h1 [names $WC] [list [hand $WA] [hand $WC]] [field] [names $WA]] [list $WC [line n1 $Q] {0 1} "RC ${DEV}1 ${DEV}2" {0 1} n2 RA]
    key Escape
    catch {destroy $FORM} ; update
    go $WC ; xschem abort_operation ; xschem set_modify 0 ; xschem load $FC ; update ; xschem zoom_full ; update

    # the user's way: tabs in the main window AND a window of its own beside it
    xschem new_schematic create_window {} $FB ; update
    set WB {} ; foreach w [ctxs] { if {$w ni [list $WA $WC]} { set WB $w } }
    set TB [winfo toplevel $WB]
    lay $TB 560x500+600+60 ; raise $TB ; update ; after 200 ; update
    in_win $WB {xschem zoom_full} ; update
    go $WC ; update
    trace_on
    into .drw
    key_form
    set c0 [cur]
    to_form $WB
    set c1 [cur]
    typed "n1 n2"
    set s1 [says] ; set c2 [cur] ; set f2 [front]
    set h1 [list [hand $WA] [hand $WC] [hand $WB]]
    back_into .drw
    onto $WC .drw 150 -100
    click_here
    check "T2$T-2399 $WHAT, TABS IN THE MAIN WINDOW AND A WINDOW OF ITS OWN BESIDE IT: the key in the second tab, the pointer across the other window to the form, two names typed: the first is in hand in the tab of the key, which is still the tab in front; one click there puts it down and arms the next; the first tab and the other window hold nothing new and nothing in hand (the tab of the key; current on the way; the line; current after; in front; in hand first tab, tab of the key, other window; after the click: devices of the three; in hand; an engine line of a gesture armed twice)" \
      [list $c0 $c1 $s1 $c2 $f2 $h1 [list [names $WA] [names $WC] [names $WB]] [list [hand $WA] [hand $WC] [hand $WB]] [trace_twice]] \
      [list $WC $WB [line n1 $Q sheetC.sch] $WB $WC {0 1 0} [list RA "RC ${DEV}1 ${DEV}2" RB] {0 1 0} 0]
  }

  t_reset
  into $WA
  key_form
  to_form $WB
  set c0 [cur]
  xschem set semaphore 1
  typed "n1 n2"
  set s1 [says] ; set c1 [cur] ; set m1 [xschem get semaphore]
  xschem set semaphore 0
  set h1 [list [hand $WA] [hand $WB]]
  back_into $WA
  set b1 [list [says] [hand $WA]]
  key_form
  check "R3$T-2399 $WHAT, A COMMAND UNDER WAY IN THE WINDOW IN FRONT (it cannot be left): nothing is armed anywhere, the form says one sentence, and the window in front stays current and as busy as it was; the command ended, THE POINTER BACK IN THE SHEET OF THE KEY: the name is in hand there without a key or a click and the form says its line; the way out as it is written (the key there) leaves it so (current; the sentence; current after; its count; in hand; the pointer back: the line, in hand; after the key: the line and in hand)" \
    [list $c0 $s1 $c1 $m1 $h1 $b1 [list [says] [hand $WA] [hand $WB]]] [list $WB $BUSY $WB 1 {0 0} [list [line n1 $Q] 1] [list [line n1 $Q] 1 0]]

  t_reset
  into $WA
  key_form
  go $WA
  xschem set semaphore 1
  xschem new_schematic create_window {} $FD ; update
  set WD [cur]
  typed "n1 n2"
  set s1 [says] ; set c1 [cur] ; set m1 [xschem get semaphore $WA]
  go $WA ; xschem set semaphore 0
  go $WD
  set h1 [list [hand $WA] [hand $WD]]
  catch { go $WD ; xschem abort_operation ; xschem set_modify 0 ; xschem new_schematic destroy $WD {} ; update }
  into $WA
  set b1 [list [says] [hand $WA]]
  key_form
  check "R4$T-2399 $WHAT, A COMMAND UNDER WAY IN THE WINDOW OF THE KEY while another window is current (a window was made meanwhile): the window of the key is not gone to, nothing is armed, one sentence; the new window stays current and the window of the key as busy as it was; the command ended, THE POINTER BACK IN THE SHEET OF THE KEY: the name is in hand there without a key or a click; the way out as it is written (the key there) leaves it so (a new window; the sentence; current; the count of the window of the key; in hand; the pointer back: the line, in hand; after the key: the line and in hand)" \
    [list [expr {$WD ni [list $WA $WB]}] $s1 [expr {$c1 eq $WD}] $m1 $h1 $b1 [list [says] [hand $WA]]] [list 1 $HELD 1 1 {0 0} [list [line n1 $Q] 1] [list [line n1 $Q] 1]]

  t_reset
  trace_on
  into $WA
  key_form
  go $WB
  xschem select_all
  xschem move_objects start 100 -70
  set u0 [expr {([xschem get ui_state] & 32) != 0}]
  typed "n1 n2"
  set s1 [says] ; set u1 [expr {([xschem get ui_state] & 32) != 0}] ; set c1 [cur]
  xschem abort_operation
  set h1 [list [hand $WA] [hand $WB]]
  back_into $WA
  set b1 [list [says] [hand $WA]]
  key_form
  check "R5$T-2399 $WHAT, A MOVE IN HAND IN THE WINDOW IN FRONT (the engine keeps one record of a gesture under way for the whole program): nothing is armed in the window of the key, the move is still in hand, one sentence; the move given up there, THE POINTER BACK IN THE SHEET OF THE KEY: the name is in hand there without a key or a click; the way out as it is written (the key there) leaves it so; no engine line of a gesture armed twice (a move in hand; the sentence; still in hand; current; a name in hand; the pointer back: the line, in hand; after the key: the line and in hand; the engine's line)" \
    [list $u0 $s1 $u1 $c1 $h1 $b1 [list [says] [hand $WA] [hand $WB]] [trace_twice]] [list 1 $INHAND 1 $WB {0 0} [list [line n1 $Q] 1] [list [line n1 $Q] 1 0] 0]

  # ── D: a name the form had in hand before a sentence ──
  ## the form asked in the main window, two names typed and the first in hand there; then the
  ## pointer in the other window and a move in hand there
  proc t_armed_then_move {} {
    t_reset
    into $::WA
    key_form
    to_form round
    typed "n1 n2"
    back_into $::WB
    set ::t_h0 [list [hand $::WA] [hand $::WB]]
    xschem select_all
    xschem move_objects start 100 -70
    lappend ::t_h0 [expr {([xschem get ui_state] & 32) != 0}]
  }
  t_armed_then_move
  to_form direct
  typed "zz n2"
  set d1 [list [says] [cur]]
  xschem abort_operation
  set d1 [linsert $d1 1 [hand $WA] [labs $WA]]
  back_into $WA
  set d2 [list [cur] [says] [hand $WA] [labs $WA] [field]]
  onto $WA .drw 150 -100
  click_here
  check "D1$T-2399 $WHAT, A NAME IN HAND BEFORE A SENTENCE: the form has its first name in hand in the window of the key; a move is in hand in the window in front and the first name is changed in the form: the sentence, and the name of before is still in hand in the window of the key (it cannot be gone to); the move given up, THE POINTER BACK IN THE WINDOW OF THE KEY: the name of before is given up and the name the field says now is in hand, without a click or a key, and the form says its line; one click on the wire puts down the name the field says, the list is one name shorter and the next name is in hand (before: in hand in the window of the key, in the other, a move there; after the field: the sentence, in hand, the names on the sheet, current; the pointer back: current, the line, in hand, the names on the sheet, the list; after one click: the names on the sheet, the list, in hand)" \
    [list $t_h0 $d1 $d2 [list [labs $WA] [field] [hand $WA]]] \
    [list {1 0 1} [list $INHAND 1 n1 $WB] [list $WA [line zz $Q] 1 zz {zz n2}] [list {zz n2} n2 1]]

  t_armed_then_move
  to_form direct
  $FORM.b.close invoke ; update
  set c1 [winfo exists $FORM]
  xschem abort_operation
  lappend c1 [hand $WA] [hand $WB]
  back_into $WA
  set c2 [list [cur] [hand $WA] [labs $WA]]
  onto $WA .drw 150 -100
  click_here
  check "D2$T-2399 $WHAT, THE FORM CLOSED IN THAT MOMENT (its `Close` button, a move in hand in the window in front): the form goes and its name is still in hand in the window of the key; the pointer back there: the name is given up, and a click on the wire puts nothing down (the form, in hand in the window of the key, in the other; the pointer back: current, in hand, the names on the sheet; after a click: the names on the sheet, in hand)" \
    [list $c1 $c2 [list [labs $WA] [hand $WA]]] [list {0 1 0} [list $WA 0 {}] {{} 0}]

  t_armed_then_move
  to_form direct
  typed "zz n2"
  xschem abort_operation
  # (meanwhile, by a script, in the window of the key: the name given up and a move of the designer's own taken in hand)
  in_win $WA { xschem abort_operation ; xschem select_all ; xschem move_objects start 100 -70 }
  set m0 [expr {([in_win $WA {xschem get ui_state}] & 32) != 0}]
  back_into $WA
  set m1 [list [expr {([xschem get ui_state] & 32) != 0}] [hand $WA] [labs $WA] [says] [field]]
  check "D3$T-2399 $WHAT, A MOVE OF THE DESIGNER'S OWN in the window of the key is not the form's to give up: the pointer back there, the move is still in hand, nothing is armed over it, the form's line says that the placing is paused and how to go on, and the list is whole (a move in hand there; the pointer back: the move in hand, a name in hand, the names on the sheet, the line, the list)" \
    [list $m0 $m1] [list 1 [list 1 0 {} $PAUSED {zz n2}]]
  in_win $WA {xschem abort_operation}

  # ── X: the form's tab made a window of its own; the form's sheet closed ──
  t_reset 0
  go $WA
  xschem new_schematic create {} $FC ; update
  set WC [cur]
  if {$WC eq $WA || ![is_tab $WC]} {
    puts "skip: X1$T-2399 the form's tab made a window of its own with a name in hand (the tabs are off here)"
  } else {
    xschem zoom_full ; update
    into .drw
    key_form
    to_form direct
    typed "n1 n2 n3"
    set h0 [hand $WC]
    set np [set ::${NS}::place]
    catch {xschem new_schematic detach $WC} ; update ; after 400 ; update
    # (the sheet is found again by its number: its name is another one now)
    foreach e [xschem windows] { if {[lindex $e 5] eq $np} { set WC [lindex $e 0] } }
    set t0 [is_tab $WC]
    lay [winfo toplevel $WC] 560x500+600+60 ; raise [winfo toplevel $WC] ; update ; after 200 ; update
    in_win $WC {xschem zoom_full} ; update
    onto $WC $WC 150 -100
    click_here
    set x1 [list [labs $WC] [field] [hand $WC]]
    onto $WC $WC 180 -100
    click_here
    check "X1$T-2399 $WHAT, THE FORM'S TAB MADE A WINDOW OF ITS OWN with a name in hand, no key typed in the form: the name is still in hand there; one click on the wire puts it down, the list is one name shorter and the next name is in hand; a second click the same, and no name is put down twice (in hand before; a tab after; after one click: the names on the sheet, the list, in hand; after two)" \
      [list $h0 $t0 $x1 [list [labs $WC] [field] [hand $WC]]] [list 1 0 [list {n1 n2} {n2 n3} 1] [list {n1 n2 n3} n3 1]]
  }

  t_reset
  into $WA
  key_form
  to_form $WB
  typed "n1"
  set s0 [list [cur] [says]]
  foreach w [ctxs] { in_win $w {xschem set_modify 0} }
  uplevel #0 [wm protocol . WM_DELETE_WINDOW] ; update ; after 300 ; update
  check "X2$T-2399 $WHAT, THE FORM'S SHEET CLOSED BY THE MAIN WINDOW'S CLOSE BUTTON while another window is current: the form stays and says at once that its window is closed, with no key and no click (before: current, the line; after: the form, its line)" \
    [list $s0 [winfo exists $FORM] [says]] [list [list $WB [line n1 {} sheetA.sch]] 1 $GONE]
  catch {destroy $FORM} ; update
  set WA .drw   ;# issue 2422: the main window is cleared and stays; the other window stays too
  # (a window closed with a thing in hand leaves the engine's one record of a gesture under way
  # open: older than this issue. A move taken and given up closes it for the rows that follow.)
  xschem select_all ; xschem move_objects start 0 0 ; xschem abort_operation ; xschem unselect_all

  # ── Q: the form's tab in front again with the pointer at rest in the sheet ──
  foreach {tag door} {Q1 close Q2 typed} {
    t_reset 0
    go $WA
    xschem new_schematic create {} $FC ; update
    set WC [cur]
    if {$WC eq $WA || ![is_tab $WC]} {
      puts "skip: $tag$T-2399 the form's tab in front again with the pointer at rest (the tabs are off here)"
      continue
    }
    xschem zoom_full ; update
    go $WA ; update
    into .drw
    key_form
    to_form direct
    typed "n1 n2"
    go $WC ; update
    # (a move taken in the tab in front with no click: nothing gives up what the form left in its own tab)
    xschem select_all ; xschem move_objects start 100 -70
    typed "zz n2"
    set q0 [list [says] [dict size $::formplace::owed]]
    xschem abort_operation ; xschem unselect_all ; xschem set_modify 0
    onto $WC .drw 150 -100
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
      check "W1$T-2399 $WHAT, THE FORM'S TAB IN FRONT AGAIN BY THE TAB BEFORE IT CLOSED, BEFORE ANYTHING HAS PAID: the form's line no longer gives the reason that its window shows another sheet (it shows the form's sheet again): it says what a hand does now (the sentence before the tab was closed; the line after)" \
        [list [lindex $q0 0] [says]] [list $OTHER "not placing: click once in this sheet or $AGAIN"]
    }
    set q1 [list [cur] [hand $WA] [labs $WA]]
    click_here
    set q2 [list [labs $WA] [field] [hand $WA] [says]]
    click_here
    check "$tag$T-2399 $WHAT, THE FORM'S TAB IN FRONT AGAIN WITH THE POINTER AT REST IN THE SHEET ([expr {$door eq {close} ? {the tab in front closed by its key, Ctrl-w} : {a typed switch to the form's tab}}]; the form's name of before still in hand in its tab, the name changed meanwhile): the FIRST PRESS on the wire puts nothing down: the name of before is given up and the name the field says now is in hand, and the form says its line; the NEXT click puts that name down and the list is one name shorter (the sentence, a debt; before the press: current, in hand, the names on the sheet; after the first click: the names on the sheet, the list, in hand, the line; after the second: the names on the sheet, the list, in hand)" \
      [list $q0 $q1 $q2 [list [labs $WA] [field] [hand $WA]]] \
      [list [list $OTHER 1] [list $WA 1 n1] [list zz {zz n2} 1 [line zz $Q]] [list {zz n2} n2 1]]
    catch {destroy $FORM} ; update
  }

  # ── E: Escape typed in the form's field ──
  t_armed_then_move
  to_form direct
  focus -force $FORM.f.ename ; update
  event generate $FORM.f.ename <KeyPress-Escape> ; update ; after 100 ; update
  set e1 [list [winfo exists $FORM] [cur] [expr {([xschem get ui_state] & 32) != 0}]]
  xschem abort_operation
  back_into $WA
  check "E1$T-2399 $WHAT, ESCAPE TYPED IN THE FORM'S FIELD while a move of the designer's own rides in the window in front: the form closes and the move is still in hand there; the form's name is given up when the pointer is back in the window of the key (the form, current, the move in hand; in hand in the window of the key after the pointer's return)" \
    [list $e1 [hand $WA]] [list [list 0 $WB 1] 0]

  # ── K: a key typed in the sheet while the form owes there ──
  if {![t_debt_at_rest]} {
    puts "skip: K1$T-2399 to K4$T-2399 G1$T-2399 G2$T-2399 J1$T-2399 J2$T-2399 a key typed in the sheet, the press that pays used up whole, and a press where the pointer's door armed, while the form owes there (the tabs are off here)"
  } else {
    rename ::load_file_dialog ::t_load_file_dialog_2399
    proc ::load_file_dialog {args} { return $::SYM3 }
    set k0 [list [dict size $::formplace::owed] [hand $WA] [labs $WA]]
    t_key Insert
    set k1 [list [names $WA] [labs $WA] [says] [dict size $::formplace::owed]]
    click_here
    rename ::load_file_dialog {} ; rename ::t_load_file_dialog_2399 ::load_file_dialog
    check "K1$T-2399 $WHAT, THE INSERT KEY TYPED IN THE SHEET WHILE THE FORM OWES THERE (the pointer at rest; a symbol of the designer's own chosen): the key pays: the form's name of before is given up, nothing of the form's is armed and its line says that the placing is paused; the key goes on, the designer's symbol is alone in hand, and the next click puts IT down; the list is whole (before: a debt, in hand, the names on the sheet; after the key: devices, the names on the sheet, the line, debts; after a click: devices, the names on the sheet, the list, a name in hand)" \
      [list $k0 $k1 [list [names $WA] [labs $WA] [field] [hand $WA]]] [list [list 1 1 n1] [list {RA Z1} {} $PAUSED 0] [list {RA Z1} {} {zz n2} 0]]

    t_debt_at_rest
    t_key Escape
    check "K2$T-2399 $WHAT, ESCAPE TYPED IN THE SHEET WHILE THE FORM OWES THERE: the form closes, nothing is in hand, and nothing is owed any more (the form, in hand, the names on the sheet, debts)" \
      [list [winfo exists $FORM] [hand $WA] [labs $WA] [dict size $::formplace::owed]] {0 0 {} 0}

    t_debt_at_rest
    key_form
    set k1 [list [says] [hand $WA] [labs $WA] [field] [dict size $::formplace::owed]]
    click_here
    check "K3$T-2399 $WHAT, THE FORM'S OWN KEY TYPED IN THE SHEET WHILE THE FORM OWES THERE: the key pays and goes on: the form arms the name its field says now, nothing is owed any more, and one click on the wire puts that name down (after the key: the line, in hand, the names on the sheet, the list, debts; after a click: the names on the sheet, the list)" \
      [list $k1 [list [labs $WA] [field]]] [list [list [line zz $Q] 1 zz {zz n2} 0] [list {zz n2} n2]]

    t_debt_at_rest
    t_key Shift_L
    check "K4$T-2399 $WHAT, A KEY THAT IS ONLY A MODIFIER (Shift) pays nothing: the debt stands, the form's name of before is still in hand and its line says how to go on (issue 2448) (debts, in hand, the names on the sheet, the line)" \
      [list [dict size $::formplace::owed] [hand $WA] [labs $WA] [says]] [list 1 1 n1 "not placing: click once in this sheet or $AGAIN"]
    catch {destroy $FORM} ; update

    # ── G: the press that pays is used up whole ──
    t_debt_at_rest
    after 600 {catch {destroy .ctxmenu}}
    t_press 3 ; set g0 [winfo exists .ctxmenu] ; t_release 3 ; update ; after 700 ; update
    set g1 [list [hand $WA] [labs $WA] [says] [field] $g0]
    click_here
    check "G1$T-2399 $WHAT, THE RIGHT BUTTON AS THE PRESS THAT PAYS (the form owes in its tab, that tab in front again, the pointer at rest): the click is used up whole: no menu comes and its release puts nothing down; the name the field says now is in hand, and the next click puts it down (after the right click: in hand, the names on the sheet, the line, the list, a menu; after a click: the names on the sheet, the list)" \
      [list $g1 [list [labs $WA] [field]]] [list [list 1 zz [line zz $Q] {zz n2} 0] [list {zz n2} n2]]
    catch {destroy $FORM} ; update

    t_debt_at_rest
    t_press 1 ; t_drag 80 60 ; t_release 1
    set g1 [list [hand $WA] [labs $WA] [says] [field]]
    onto $WA .drw 150 -100 ; click_here
    check "G2$T-2399 $WHAT, BUTTON 1 AS THE PRESS THAT PAYS, THE POINTER MOVED WHILE IT IS DOWN: the click is used up whole: nothing is left in the sheet, nothing is dragged and no rectangle begins; the name the field says now is in hand after the release, and the next click puts it down (after the release: in hand, the names on the sheet, the line, the list; after a click: the names on the sheet, the list)" \
      [list $g1 [list [labs $WA] [field]]] [list [list 1 zz [line zz $Q] {zz n2}] [list {zz n2} n2]]
    catch {destroy $FORM} ; update

    # ── J: the pointer's door armed, and a press at the same place with no motion between ──
    ## The Enter is GENERATED, and that is right here: no display of ours sends an Enter of the
    ## mode NotifyNormal just before a press (a window manager's grab sends one of a grab mode,
    ## rows H). On a display that did, the form would arm unseen and the same press put it down.
    t_debt_at_rest
    t_enter_here
    set j0 [list [hand $WA] [labs $WA] [says] [field] [dict size $::formplace::owed]]
    click_here
    set j1 [list [hand $WA] [labs $WA] [field]]
    click_here
    check "J1$T-2399 $WHAT, AN ENTER OF THE POINTER COMING IN (the form owes, its tab in front again, the pointer at rest on the wire) AND A PRESS AT THE SAME PLACE WITH NO MOTION BETWEEN: the door arms the name the field says; the press is used up: no name put down, the name still in hand, the list whole; the next click puts it down (after the Enter: in hand, the names on the sheet, the line, the list, debts; after the click: in hand, the names on the sheet, the list; after the next click: the names on the sheet, the list)" \
      [list $j0 $j1 [list [labs $WA] [field]]] [list [list 1 zz [line zz $Q] {zz n2} 0] [list 1 zz {zz n2}] [list {zz n2} n2]]
    catch {destroy $FORM} ; update

    t_debt_at_rest
    t_enter_here
    lassign [winfo pointerxy .] px py ; warp_to [expr {$px + 3}] $py ; update
    click_here
    check "J2$T-2399 $WHAT, THE SAME WITH ONE MOTION BETWEEN THE ENTER AND THE PRESS (a control): the press puts the name down and the next one is in hand, as it always did (the names on the sheet, the list)" \
      [list [labs $WA] [field]] [list {zz n2} n2]
    catch {destroy $FORM} ; update
  }

  # ── H: a real hand ──
  if {![t_rk_ok]} {
    puts "skip: H1$T-2399 $WHAT, a real hand: the form's tab in front again by Ctrl-W, the pointer at rest, the left button held and let go (no real keys on this display)"
  } elseif {![winfo exists .tabs.add]} {
    puts "skip: H1$T-2399 $WHAT, a real hand: the form's tab in front again by Ctrl-W, the pointer at rest, the left button held and let go (the tabs are off here)"
  } else {
    t_reset 0
    go $WA ; update
    # the place of the screen where the wire of the sheet lies in tab ONE
    lassign [in_win $WA {list [xschem get xorigin] [xschem get yorigin] [xschem get zoom]}] xo yo z
    set HX [expr {[winfo rootx .drw] + int(round((150 + $xo) / $z))}] ; set HY [expr {[winfo rooty .drw] + int(round((-100 + $yo) / $z))}]
    t_at $HX $HY
    t_rk k:$K w:300 ; t_until [list expr "\[winfo exists $FORM\] && \[winfo ismapped $FORM\]"] 4000 ; t_settle 10
    t_ptr $FORM.f.ename ; t_rk bd:1 w:60 bu:1 w:250 ; t_settle
    typed "n1 n2" ; t_settle 6
    set h0 [list [hand $WA] [labs $WA] [says]]
    t_ptr .tabs.add ; t_rk bd:1 w:60 bu:1 w:250 ; t_settle 15
    t_at $HX $HY ; after 300 ; t_settle 4 ; t_rk bd:1 w:60 bu:1 w:250 ; t_settle
    set h1 [list [llength [ctxs]] [says]]
    t_rk k:Control_L+w w:300 ; t_settle 20 ; after 1500 ; t_settle 10
    set h2 [list [llength [ctxs]] [hand $WA] [labs $WA] [says] [dict size $::formplace::owed]]
    t_rk bd:1 w:300 ; t_settle 10
    set h3 [list [hand $WA] [labs $WA] [xschem get modified] [says]]
    t_rk bu:1 w:300 ; t_settle 10 ; after 400 ; t_settle 4
    set h4 [list [hand $WA] [labs $WA] [field]]
    t_rk w:200 bd:1 w:80 bu:1 w:300 ; t_settle 8 ; after 300 ; t_settle 2
    set h5 [list [hand $WA] [labs $WA] [field]]
    check "H1$T-2399 $WHAT, A REAL HAND: the form by its key in the tab, two names typed, the tab bar's ` + `, one click in the new tab's sheet (the form says that its window shows another sheet), Ctrl-W with the pointer at rest on the wire (the form's line then says to click once in this sheet or press its key); THE LEFT BUTTON PRESSED AND HELD puts nothing down: the first name is in hand, the sheet is not changed; let go: the same; the next click puts it down (armed: in hand, the names on the sheet, the line; the new tab: tabs, the line; after Ctrl-W: tabs, in hand, the names on the sheet, the line, debts; the button held: in hand, the names on the sheet, the sheet changed, the line; let go: in hand, the names on the sheet, the list; a second click: the same three)" \
      [list $h0 $h1 $h2 $h3 $h4 $h5] [list [list 1 n1 [line n1 $Q]] [list 2 $OTHER] [list 1 0 {} "not placing: click once in this sheet or $AGAIN" 1] [list 1 n1 0 [line n1 $Q]] [list 1 n1 {n1 n2}] [list 1 {n1 n2} n2]]
    t_rk k:Escape w:200 ; t_settle 8
    catch {destroy $FORM} ; update
  }

  # ── L: the session log ──
  t_reset
  if {$LOG eq {} || ![file exists $LOG]} {
    puts "skip: L1$T-2399 the lines of a placement in the session log are the same whether the pointer crossed another window or not (no session log: run with --logdir)"
  } else {
    set got {}
    foreach how {round cross} {
      t_reset
      into $WA
      log_mark
      key_form
      if {$how eq {cross}} { to_form $WB } else { to_form round }
      set c1 [cur]
      typed "n1"
      back_into $WA
      onto $WA .drw 150 -100
      click_here
      key Escape
      lappend got [list [expr {$c1 eq ($how eq {cross} ? $WB : $WA)}] [names $WA] [log_new]]
    }
    lassign $got g1 g2
    set named 0 ; foreach l [lindex $g2 2] { if {[string match {*n1*} $l]} { incr named } }
    check "L1$T-2399 $WHAT, THE SESSION LOG: the key in the main window, a name typed, one click on the wire there, Escape: the lines are the same whether the pointer went round the other window or across it, and a line names what was put down (the window crossed was current on the way: round 0, across 1; the devices; the same lines; a line with the name)" \
      [list [lindex $g1 0] [lindex $g2 0] [lindex $g1 1] [lindex $g2 1] [expr {[lindex $g1 2] eq [lindex $g2 2]}] [expr {$named >= 1}]] [list 1 1 "RA ${DEV}1" "RA ${DEV}1" 1 1]
  }
}

# ── M: the label form's debt and a pin's preview ──
set K l ; set FORM .addlabel ; set NS addlabel
t_armed_then_move
to_form direct
typed "zz n2"
xschem abort_operation
# (meanwhile, by a script, in the window of the key: the label given up and a PIN's preview put in hand)
in_win $WA { xschem abort_operation ; set ::pin_new_name q1 ; set ::pin_new_dir inout ; set ::pin_new_overbar 0 ; xschem add_sch_pin -place }
set m0 [in_win $WA {list [expr {([xschem get ui_state] & 16384) != 0}] [xschem get wirelabel_preview]}]
back_into $WA
check "M1-2399 THE LABEL FORM'S DEBT AND A PIN'S PREVIEW in hand in its window: the pin is not the label form's to give up: the pointer back there, the pin is still in hand, no label is armed over it, and the label form says that the placing is paused (a preview in hand, a label's; the pointer back: in hand, a label's, the names on the sheet, the line, the list)" \
  [list $m0 [list [hand $WA] [xschem get wirelabel_preview] [labs $WA] [says] [field]]] \
  [list {1 0} [list 1 0 q1 "placement paused -- press l or edit the name to go on" {zz n2}]]
in_win $WA {xschem abort_operation}
catch {destroy .addlabel} ; update

# ── D4: two forms up at once ──
set K l ; set FORM .addlabel ; set NS addlabel
t_reset
bind .drw <Key-i> {xschem create_instance; break}
bind $WB <Key-i> {xschem create_instance; break}
into $WA
key_form
to_form round
typed "n1 n2 n3"
back_into $WA
onto $WA .drw 150 -100
click_here
set p0 [list [labs $WA] [field] [hand $WA]]
back_into $WB
key i
t_until {winfo exists .ciform} 3000
catch {wm geometry .ciform +1250+520} ; update ; after 150 ; update
set ::ciform::lib tlib ; set ::ciform::cell dev ; set ::ciform::view symbol ; set ::ciform::instname {}
focus -force .ciform.f.ecell ; update
event generate .ciform.f.ecell <KeyRelease-a> ; update ; after 60 ; update
set p1 [expr {([xschem get ui_state] & 8192) != 0}]
typed "n2 n3 n4"
typed "zz n3 n4"
set p2 [list [says] [cur]]
back_into $WA
set p3 [list [cur] [says] [hand $WA] [labs $WA] [field]]
onto $WA .drw 180 -100
click_here
set p4 [list [labs $WA] [field] [hand $WA] [expr {([in_win $WB {xschem get ui_state}] & 8192) != 0}]]
check "D4-2399 TWO FORMS UP AT ONCE (Add Wire Label asked in the main window, Create Instance asked in the other one, which then always holds a symbol in hand): a click in the main window puts the first name down and the next is in hand there; the name in hand is then changed in the label form while the other window is in front: the sentence; THE POINTER BACK IN THE MAIN WINDOW: the name the field says now is in hand; one click puts that name down and the list is one name shorter, so no name is put down that the field does not say and none twice; the symbol of the other form is still in hand in its window (after the first click: the names on the sheet, the list, in hand; a symbol in hand in the other window; the sentence, current; the pointer back: current, the line, in hand, the names on the sheet, the list; after a click: the names on the sheet, the list, in hand, the symbol in hand in the other window)" \
  [list $p0 $p1 $p2 $p3 $p4] \
  [list [list {n1 n2} {n2 n3} 1] 1 [list "not placing: put down what is in hand in the window in front, or press Esc there, then press l in the sheet you mean" $WB] \
    [list $WA "placing 'zz' (+2 queued) -- click ON a wire or pin to drop; Esc finishes" 1 {n1 zz} {zz n3 n4}] [list {n1 zz n3} {n3 n4} 1 1]]
catch {destroy .ciform} ; catch {destroy .addlabel} ; update
bind .drw <Key-i> {}

# ── V: the Add Pin form asked in a SYMBOL sheet, the other window showing a schematic ──
set K p ; set FORM .addpin ; set NS addpin
t_reset
set FSYM [file join $FX cell.sym]
wfile $FSYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=X1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 -20 40 -20 {}\nL 4 -40 20 40 20 {}"
go $WA ; xschem load $FSYM ; update ; xschem zoom_full ; update
trace_on
into $WA
key_form
to_form $WB
set c1 [cur]
typed "q1"
set v1 [list $c1 [hand $WA] [hand $WB] [in_win $WA {xschem get rects 5}] [names $WB] [says]]
back_into $WA
click_here
check "V1p-2399 ADD PIN ASKED IN A SYMBOL SHEET, the pointer across a window that shows a schematic: the pin in hand is a pin of the SYMBOL, in the window of the key (the view that picks the kind of pin is that window's), and the schematic gets no pin device; one click in the symbol sheet puts the pin down (current on the way, in hand in the window of the key, in the other, pins of the symbol, the schematic's devices, the line; after the click: pins, in hand, the schematic's devices, the line; an engine line of a gesture armed twice)" \
  [list $v1 [list [in_win $WA {xschem get rects 5}] [hand $WA] [hand $WB] [names $WB] [says]] [trace_twice]] \
  [list [list $WB 1 0 1 RB [line q1 {} cell.sym]] [list 1 0 0 RB [all_placed]] 0]
catch {destroy .addpin} ; update
go $WA ; xschem abort_operation ; xschem set_modify 0

t_reset 0
t_finish
