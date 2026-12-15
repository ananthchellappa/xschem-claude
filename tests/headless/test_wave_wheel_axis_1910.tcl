# tests/headless/test_wave_wheel_axis_1910.tcl -- issue 1910: one-axis zoom in
# the Waveform Viewer with the pointer anywhere in a strip.
#
#   Ctrl-Shift-wheel   X only, every strip of the pointed subwindow: what
#                      Ctrl-wheel does in the X axis margin
#   Alt-Shift-wheel    Y only, the strip under the pointer: what Ctrl-wheel does
#                      in the Y axis margin
#   wheel, Shift-wheel, Ctrl-wheel   what they were
#
# WHAT IS ASSERTED
#   WAP*  both arms. The dispatch of wviewer::wheel with its three callees
#         replaced by recorders (which callee each `mods` reaches, with which
#         strip and which axis); the nine sequences in wviewer::strip_bindings'
#         own text; the no-window guard; the strip generator writes no digital
#         token (the premise of writing y1/y2 on the Y arm).
#   WA*   display arm, the real viewer, Tk wheel events on its canvas in both
#         spellings (<ButtonPress-4/5> and <MouseWheel>). Each row reads the
#         strips' rect tokens AFTER the event.
#   WK*   display arm. The plot box holds still under the two chords on a dc
#         and an ac sweep (the row under the X numbers is the name's, never the
#         window's: graph_sweep0_fits), and the Y number that yields to `time`.
#   WL*   display arm. Lock and NumLock in the state; the event stops at the
#         canvas (a listener on every later bindtag).
#   WR*   display arm. A button-1 drag let go with Shift or Alt down ends
#         (wviewer::strip_release_modified), read after the NEXT plain
#         click-drag; a click whose press was swallowed stays swallowed.
#
# PROBE PLACEMENT: every anchored row fires at a pixel a quarter of the way
# along the axis it zooms. At the centre an anchored zoom and a zoom about the
# centre give the same two numbers (see the block above az_xmargin in
# test_wave_axis_zoom.tcl).
#
# THE TOLERANCE of the "same value under the pointer" rows is one thousandth of
# a pixel, in data units: (window span / plot box pixels) / 1000. A window
# crosses C -> Tcl -> rect token as decimal text, so byte equality is not owed;
# a wrong anchor moves the value by a share of the window, hundreds of pixels
# at these probe points, and a rounding of the text by far less than this.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc check_true {name cond} { check $name [expr {$cond ? 1 : 0}] 1 }
proc pcall {script} {
  if {[catch {uplevel 1 $script} r]} { return "ERR:$r" }
  return $r
}

set no_recent_files 1
set here    [file normalize [file dirname [info script]]]
set repo    [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch wvwheel1910]

set cellroot  [file join $repo sky130A xschem_libs sky130_tests test_nfet_final]
set statefile [file join $cellroot ngspice_state1 test_nfet_final.state]
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE sky130_tests [file join $repo sky130A xschem_libs sky130_tests]"
puts $f "DEFINE sky130_fd_pr [file join $repo sky130A xschem_libs sky130_fd_pr]"
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set ::arm display
if {[catch {set fd [open /proc/self/cmdline rb]; set cl [read $fd]; close $fd}]} { set cl {} }
if {[string first "--nogui" [string map {\x00 { }} $cl]] >= 0} { set ::arm nogui }
set ::want_x [expr {$::arm eq {display} && [info exists ::env(DISPLAY)] && $::env(DISPLAY) ne {}}]
set ::have_x [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
check "WAA0 the arm that ran is the arm that was asked for (arm=$::arm wanted-x=$::want_x have-x=$::have_x)" \
  [expr {$::want_x && !$::have_x ? {DISPLAY ARM ASKED, XSCHEM CAME UP WITHOUT ONE} : {ok}}] ok

if {[catch {

# ============================================================================
# WAP* -- both arms
# ============================================================================

# ---- the dispatch, with the callees replaced by recorders ------------------
set ::wa_calls {}
set ::wa_strip 3
set wa_stubbed {wheel_zoom pan_x apply_range strip_at_pixel graph_at_pointer graph_range}
foreach p $wa_stubbed {
  rename wviewer::$p wviewer::__wa_$p
}
proc wviewer::wheel_zoom {token dir gi {px {}} {py {}} {axis {}}} {
  lappend ::wa_calls [list zoom $dir $gi $px $py $axis]; return 1
}
proc wviewer::pan_x {token dir {gi {}}} { lappend ::wa_calls [list panx $dir $gi]; return 1 }
proc wviewer::apply_range {token gi x1 x2 y1 y2 {how typed}} { lappend ::wa_calls [list range $gi $x1 $x2 $y1 $y2 $how]; return 1 }
proc wviewer::strip_at_pixel {wp px py} { return $::wa_strip }
proc wviewer::graph_at_pointer {wp} { return 1 }
proc wviewer::graph_range {token gi} { return {0 10 0 100} }
dict set ::wviewer::windows __wa1910 top .__wa1910
dict set ::wviewer::windows __wa1910 win_path .__wa1910.drw
proc wa_wheel {dir mods args} {
  set ::wa_calls {}
  set r [pcall [list wviewer::wheel __wa1910 .__wa1910.drw $dir $mods {*}$args]]
  if {[string match ERR:* $r]} { return $r }
  return $::wa_calls
}
check "WAP1 ctrlshift: the X arm of wheel_zoom, the strip of the EVENT's pixel, the pixel passed on" \
  [wa_wheel up ctrlshift 40 50] {{zoom up 3 40 50 x}}
check "WAP1 ctrlshift down" [wa_wheel down ctrlshift 40 50] {{zoom down 3 40 50 x}}
check "WAP2 altshift: the Y arm of wheel_zoom, the strip of the EVENT's pixel" \
  [wa_wheel up altshift 40 50] {{zoom up 3 40 50 y}}
check "WAP2 altshift down" [wa_wheel down altshift 40 50] {{zoom down 3 40 50 y}}
set ::wa_strip -1
check "WAP3 a pixel in no strip: the strip the pointer mirror names, as Ctrl-wheel" \
  [list [wa_wheel up ctrlshift 40 50] [wa_wheel up altshift 40 50]] \
  {{{zoom up 1 40 50 x}} {{zoom up 1 40 50 y}}}
set ::wa_strip 3
check "WAP3 no pixel given: the pointer mirror's strip, and no anchor" \
  [list [wa_wheel up ctrlshift] [wa_wheel up altshift]] \
  {{{zoom up 1 {} {} x}} {{zoom up 1 {} {} y}}}
# since issue 1917 the Y pan hands apply_range no X: it writes Y alone. And it
# says it is the pan (the repairs after the review of issue 1922): the window
# the strip shows, moved, is handed on as it comes, where two ends typed or
# scripted are put in order
# issue 2273: the three older notches take the strip of the EVENT's pixel too
# (the pointer mirror is told a place by every event, also by a FocusIn or an
# Expose, which carry none: a notch after one acted for the first strip)
check "WAP4 control, plain wheel: a Y pan by 5% (apply_range, as the pan) of the strip of the EVENT's pixel, no zoom" \
  [list [wa_wheel up 0 40 50] [wa_wheel down 0 40 50]] \
  {{{range 3 {} {} 5.0 105.0 pan}} {{range 3 {} {} -5.0 95.0 pan}}}
check "WAP4 control, shift: pan_x on the subwindow of the strip of the EVENT's pixel, no zoom" \
  [list [wa_wheel up shift 40 50] [wa_wheel down shift 40 50]] {{{panx up 3}} {{panx down 3}}}
check "WAP4 control, ctrl: wheel_zoom with NO axis on a window that answers no margin, the strip of the EVENT's pixel" \
  [list [wa_wheel up ctrl 40 50] [wa_wheel down ctrl 40 50]] \
  {{{zoom up 3 40 50 {}}} {{zoom down 3 40 50 {}}}}
set ::wa_strip -1
check "WAP4 control, a pixel in no strip: the three older notches take the strip the pointer mirror names" \
  [list [wa_wheel up 0 40 50] [wa_wheel up shift 40 50] [wa_wheel up ctrl 40 50]] \
  {{{range 1 {} {} 5.0 105.0 pan}} {{panx up 1}} {{zoom up 1 40 50 {}}}}
set ::wa_strip 3
check "WAP5 an unknown window: nothing is called, no error" \
  [list [pcall {set ::wa_calls {}; wviewer::wheel __nosuch .x up ctrlshift 4 5}] \
        [pcall {wviewer::wheel __nosuch .x up altshift 4 5}] $::wa_calls] {{} {} {}}
catch {dict unset ::wviewer::windows __wa1910}
foreach p $wa_stubbed {
  rename wviewer::$p {}
  rename wviewer::__wa_$p wviewer::$p
}
check "WAP5 the recorders are gone (the product procs are back)" \
  [lsort [info procs ::wviewer::__wa_*]] {}

# ---- the binds, in strip_bindings' own text --------------------------------
set sbody [pcall {info body wviewer::strip_bindings}]
proc wa_bound {body seq} {
  foreach ln [split $body \n] {
    set t [string trim $ln]
    if {[string index $t 0] eq "#"} { continue }
    if {[string match "bind \$wp $seq *" $t]} {
      return [string trim [regsub -all {\s+} [string range $t [string length "bind \$wp $seq "] end] { }]]
    }
  }
  return {}
}
check "WAP6 Ctrl-Shift, wheel as buttons: the ctrlshift arm, and break" \
  [list [wa_bound $sbody <Control-Shift-Button-4>] [wa_bound $sbody <Control-Shift-Button-5>]] \
  {{{wviewer::wheel_bind %W up ctrlshift %x %y; break}} {{wviewer::wheel_bind %W down ctrlshift %x %y; break}}}
check "WAP6 Alt-Shift, wheel as buttons: the altshift arm, and break" \
  [list [wa_bound $sbody <Alt-Shift-Button-4>] [wa_bound $sbody <Alt-Shift-Button-5>]] \
  {{{wviewer::wheel_bind %W up altshift %x %y; break}} {{wviewer::wheel_bind %W down altshift %x %y; break}}}
check "WAP7 the <MouseWheel> spelling of both chords" \
  [list [wa_bound $sbody <Control-Shift-MouseWheel>] [wa_bound $sbody <Alt-Shift-MouseWheel>]] \
  [list {{wviewer::wheel_bind %W [expr {%D > 0 ? "up" : "down"}] ctrlshift %x %y; break}} \
        {{wviewer::wheel_bind %W [expr {%D > 0 ? "up" : "down"}] altshift %x %y; break}}]
check "WAP8 Ctrl-Alt-Shift names both axes: bound to nothing, in both spellings" \
  [list [wa_bound $sbody <Control-Alt-Shift-Button-4>] [wa_bound $sbody <Control-Alt-Shift-Button-5>] \
        [wa_bound $sbody <Control-Alt-Shift-MouseWheel>]] {{{break}} {{break}} {{break}}}
check "WAP9 controls: the three older chords keep their binds" \
  [list [wa_bound $sbody <Button-4>] [wa_bound $sbody <Shift-Button-4>] [wa_bound $sbody <Control-Button-4>]] \
  {{{wviewer::wheel_bind %W up 0 %x %y; break}} {{wviewer::wheel_bind %W up shift %x %y; break}} {{wviewer::wheel_bind %W up ctrl %x %y; break}}}

# ---- no strip of the viewer is a digital one -------------------------------
# wheel_zoom's Y arm writes the engine's window to y1/y2. On a strip with
# digital=1 the engine answers in ypos1/ypos2 (graph_axis_window, src/draw.c),
# so the day the generator writes that token this row turns red and the Y arm
# owes the other pair.
set g1910 [dict create traces [list [dict create expr a name a vec a color 4]] \
             logx 0 logy 0 x1 0 x2 1 y1 0 y2 1]
check "WAP10 wviewer::graph_props writes no digital token" \
  [regexp {(^|\n)digital=} [pcall {wviewer::graph_props $g1910 0 1}]] 0

# ============================================================================
# WA* -- the real viewer (display arm)
# ============================================================================
if {$::have_x && [winfo exists .drw]} {
  proc viewer_ready {top} {
    for {set i 0} {$i < 300} {incr i} {
      update
      if {[winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
      after 20
    }
    return 0
  }
  set ::evt 0
  proc ev {seq args} {
    set ::evt [expr {$::evt + 1000}]
    eval [list event generate $::vdrw $seq -time $::evt] $args
    update
  }
  # a CONFIRMED switch to the viewer's context (ax_ctx of test_wave_axis_zoom)
  proc ctx {} {
    for {set i 0} {$i < 100} {incr i} {
      catch {xschem new_schematic switch $::vdrw}
      if {[pcall {xschem get current_win_path}] eq $::vdrw} { return 1 }
      catch {update}
      after 20
    }
    puts "  ctx: the context never settled on $::vdrw"
    return 0
  }
  proc lay {} { dict get [wviewer::layout_for $::tok] graphs }
  proc nstrips {} { llength [lay] }
  # every strip's drawn window, {x1 x2 y1 y2} each, off the rects
  proc wins {} {
    ctx
    set o {}
    for {set i 0} {$i < [nstrips]} {incr i} {
      set row {}
      foreach t {x1 x2 y1 y2} { lappend row [xschem getprop rect 2 $i $t] }
      lappend o $row
    }
    return $o
  }
  proc xs {w} { lmap r $w { lrange $r 0 1 } }
  proc ys {w} { lmap r $w { lrange $r 2 3 } }
  # put every strip on a known window THROUGH THE MODEL; `per` gives strip k
  # its own keys on top.
  # THE Y WINDOW STARTS OFF A GRID NUMBER (0.1, not 0). When these rows were
  # written a Y number arriving on the box's bottom edge could open the second
  # row under the plot box and change the box's HEIGHT under a zoom step; rows
  # WA7 and WA19 assert the box stood still, so their anchor rows measure the
  # anchor. The engine no longer does that (graph_sweep0_fits; rows WK* below
  # drive windows that DO put a number on the edge).
  proc stage {{x1 0} {x2 1.0} {y1 0.1} {y2 2.6} {per {}}} {
    set out {}
    set k 0
    foreach G [lay] {
      foreach {kk vv} [list x1 $x1 x2 $x2 y1 $y1 y2 $y2 logx 0 logy 0] { dict set G $kk $vv }
      if {[dict exists $per $k]} { foreach {kk vv} [dict get $per $k] { dict set G $kk $vv } }
      lappend out $G
      incr k
    }
    wviewer::set_graphs $::tok $out
    wviewer::regenerate $::tok
    update
    ctx
  }
  # the plot box of strip gi in canvas pixels, by asking the engine
  proc box {gi} {
    ctx
    set b {}
    foreach v [lindex [wviewer::strip_bands_px $::vdrw] $gi] { lappend b [expr {int($v)}] }
    if {[llength $b] != 4} { return {} }
    lassign $b ux1 uy1 ux2 uy2
    set sx {}; set sy {}
    for {set y [expr {$uy1 + 4}]} {$y <= $uy2} {incr y 4} {
      for {set x [expr {$ux1 + 4}]} {$x <= $ux2} {incr x 4} {
        if {[xschem get graph_plotbox_at $gi $x $y]} { set sx $x; set sy $y; break }
      }
      if {$sx ne {}} break
    }
    if {$sx eq {}} { return {} }
    set x1 $sx
    while {$x1 > $ux1 - 5 && [xschem get graph_plotbox_at $gi [expr {$x1 - 1}] $sy]} { incr x1 -1 }
    set x2 $sx
    while {$x2 < $ux2 + 5 && [xschem get graph_plotbox_at $gi [expr {$x2 + 1}] $sy]} { incr x2 }
    set cx [expr {($x1 + $x2) / 2}]
    set y1 $sy
    while {$y1 > $uy1 - 5 && [xschem get graph_plotbox_at $gi $cx [expr {$y1 - 1}]]} { incr y1 -1 }
    set y2 $sy
    while {$y2 < $uy2 + 5 && [xschem get graph_plotbox_at $gi $cx [expr {$y2 + 1}]]} { incr y2 }
    return [list $x1 $y1 $x2 $y2 $ux1 $uy1 $ux2 $uy2]
  }
  # an off-centre pixel INSIDE the plot box of strip gi: a quarter along X from
  # the left, a quarter up from the bottom
  proc inpix {gi} {
    lassign [box $gi] x1 y1 x2 y2
    return [list [expr {$x1 + int(($x2 - $x1) * 0.25)}] [expr {$y2 - int(($y2 - $y1) * 0.25)}]]
  }
  # the pixel below (px) that the engine calls the X margin, or {}
  proc xmargin_y {gi px} {
    lassign [box $gi] x1 y1 x2 y2 ux1 uy1 ux2 uy2
    for {set y [expr {$y2 + 2}]} {$y < $uy2} {incr y} {
      if {[pcall {xschem get graph_axis_at $gi $px $y}] eq {x}} { return $y }
    }
    return {}
  }
  # the pixel left of the box at height py that the engine calls the Y margin
  proc ymargin_x {gi py} {
    lassign [box $gi] x1 y1 x2 y2 ux1 uy1 ux2 uy2
    for {set x [expr {$x1 - 2}]} {$x > $ux1} {incr x -1} {
      if {[pcall {xschem get graph_axis_at $gi $x $py}] eq {y}} { return $x }
    }
    return {}
  }
  proc coord {gi px py} { ctx; return [pcall {xschem graph_coord $gi $px $py}] }
  # is value a within `tol` of b
  proc near {a b tol} {
    if {![string is double -strict $a] || ![string is double -strict $b]} { return 0 }
    return [expr {abs($a - $b) <= $tol}]
  }
  # one thousandth of a pixel of strip gi along `axis`, in data units, for the
  # window `w` = {lo hi}
  proc mpx {gi axis w} {
    lassign [box $gi] x1 y1 x2 y2
    set n [expr {$axis eq {x} ? $x2 - $x1 : $y2 - $y1}]
    return [expr {abs([lindex $w 1] - [lindex $w 0]) / double($n) / 1000.0}]
  }
  # the wheel. `mods` names the chord, `sp` the spelling, `motion` 0 leaves the
  # pointer mirror where the last Motion put it
  proc wheel {mods dir px py {sp button} {motion 1}} {
    set st [dict get {plain 0 shift 1 ctrl 4 cs 5 as 9 cas 13} $mods]
    if {$motion} { ev <Motion> -x $px -y $py }
    if {$sp eq {button}} {
      ev [expr {$dir eq {up} ? {<ButtonPress-4>} : {<ButtonPress-5>}}] -x $px -y $py -state $st
    } else {
      ev <MouseWheel> -delta [expr {$dir eq {up} ? 120 : -120}] -x $px -y $py -state $st
    }
    update
  }
  proc scaled {w f} { expr {([lindex $w 1] - [lindex $w 0]) * $f} }
  proc span {w} { expr {[lindex $w 1] - [lindex $w 0]} }

  set ::wa_bg {}
  set wa_oldbg [interp bgerror {}]
  interp bgerror {} [list apply {{msg opts} { lappend ::wa_bg $msg }}]

  # ---- does this display deliver Alt as Mod1 (state 8)? -----------------------
  toplevel .wa1910alt
  wm geometry .wa1910alt 80x60+0+0
  bind .wa1910alt <Alt-ButtonPress-4> { set ::wa_alt 1 }
  update
  set ::wa_alt 0
  catch {event generate .wa1910alt <ButtonPress-4> -x 5 -y 5 -state 8}
  update
  destroy .wa1910alt
  set alt_ok $::wa_alt
  if {!$alt_ok} {
    puts "skip: WA Alt rows -- on this display Tk does not read modifier Mod1 (state 8) as Alt; the Alt-Shift rows cannot be driven"
  }

  set st [ase::state_load $statefile]
  dict set st rundir [file join $scratch run]
  set sstate [file join $scratch session.state]
  ase::state_save $sstate $st
  set tok [ase::session_key sky130_tests test_nfet_final ngspice_state1]
  set ::tok $tok
  ase::session_open $tok $sstate
  check "WA0 wviewer::open returns 1" [pcall {wviewer::open $tok}] 1
  set vtop [wviewer::window_for $tok]
  set vdrw $vtop.drw
  set ::vdrw $vdrw
  if {![viewer_ready $vtop]} {
    check "WA0 the viewer canvas mapped" 0 1
  } else {

  # ---- WA1: a viewer with no results and one empty strip ---------------------
  # The empty strip has a window of its own, and the wheel zooms it: Ctrl-wheel
  # did before this issue. Each chord must do there what it does on a strip
  # with traces: one axis of what Ctrl-wheel does at that pixel, the other
  # axis untouched. `wa1_back` puts the model the viewer opened with back, so
  # row WA3 below still starts from strips nobody zoomed.
  set w0 [wins]
  set lay0 [lay]
  proc wa1_back {lay0} {
    wviewer::set_graphs $::tok $lay0
    wviewer::regenerate $::tok
    update
    ctx
  }
  proc wa1_near {a b} {
    foreach v $a e $b {
      if {![string is double -strict $v] || ![string is double -strict $e]} { return 0 }
      if {abs($v - $e) > 1e-9 * (abs($e) + 1e-30)} { return 0 }
    }
    return 1
  }
  # an off-centre pixel of the strip's band (the engine answers no plot box for
  # a strip with no trace, so `inpix` has nothing to scan)
  lassign [lindex [wviewer::strip_bands_px $vdrw] 0] e1 e2 e3 e4
  set epx [expr {int($e1 + ($e3 - $e1) * 0.35)}]; set epy [expr {int($e4 - ($e4 - $e2) * 0.35)}]
  wheel ctrl up $epx $epy
  set wc [wins]
  wa1_back $lay0
  check_true "WA1 teeth: Ctrl-wheel zooms the empty strip's window on both axes ($w0 -> $wc), and the model put back gives the window back" \
    [expr {[llength $w0] == 1 && [xs $wc] ne [xs $w0] && [ys $wc] ne [ys $w0] && [wins] eq $w0}]
  wheel cs up $epx $epy
  set w1 [wins]
  check "WA1 Ctrl-Shift-wheel on the empty strip: the X window Ctrl-wheel gives at that pixel, Y as it was" \
    [list [wa1_near [lindex [xs $w1] 0] [lindex [xs $wc] 0]] [expr {[ys $w1] eq [ys $w0]}]] {1 1}
  wa1_back $lay0
  if {$alt_ok} {
    wheel as up $epx $epy
    set w1 [wins]
    check "WA1 Alt-Shift-wheel on the empty strip: the Y window Ctrl-wheel gives at that pixel, X as it was" \
      [list [wa1_near [lindex [ys $w1] 0] [lindex [ys $wc] 0]] [expr {[xs $w1] eq [xs $w0]}]] {1 1}
    wa1_back $lay0
    wheel cas up $epx $epy
    check "WA1 Ctrl-Alt-Shift-wheel on the empty strip: the window as it was" [wins] $w0
    wa1_back $lay0
  }
  check "WA1 an empty strip: the chords leave one strip and raise nothing" \
    [list [nstrips] $::wa_bg] {1 {}}

  ctx
  pcall {xschem raw new wa1910.raw dc vsweep 0 1.0 0.1}
  foreach v {a1 a2 b1} { pcall {xschem raw add $v "vsweep 1 +"} }
  wviewer::set_plot_mode single $tok
  wviewer::plot_signals $tok {a1}
  wviewer::add_graph $tok
  wviewer::set_target_strip 1 $tok
  wviewer::plot_signals $tok {a2}
  update
  check "WA2 the fixture: two strips, one subwindow" [nstrips] 2

  # ---- WA3: a strip nobody zoomed yet (its model window is empty) -------------
  set auto_model [lmap G [lay] { list [wviewer::dget $G x1 {}] [wviewer::dget $G y1 {}] }]
  set wb [wins]
  lassign [inpix 1] px py
  set qb [coord 1 $px $py]
  wheel cs up $px $py
  set wa [wins]
  check "WA3 Ctrl-Shift-wheel on never-zoomed strips (model windows $auto_model): X shrinks to 0.8 on both" \
    [lmap b $wb a $wa { near [span [lrange $a 0 1]] [scaled [lrange $b 0 1] 0.8] [mpx 1 x [lrange $b 0 1]] }] {1 1}
  check "WA3 ...and each strip keeps the Y it showed" [ys $wa] [ys $wb]
  check_true "WA3 ...and the X under the pointer is where it was" \
    [near [lindex [coord 1 $px $py] 0] [lindex $qb 0] [mpx 1 x [lrange [lindex $wa 1] 0 1]]]

  # ---- WA4: Ctrl-Shift-wheel in the plot == Ctrl-wheel in the X margin --------
  stage
  lassign [inpix 1] px py
  set my [xmargin_y 1 $px]
  check_true "WA4 probe: an X-margin pixel under x=$px (y=$my), and the plot pixel is off centre and in the box" \
    [expr {$my ne {} && [pcall {xschem get graph_plotbox_at 1 $px $py}] == 1 && [pcall {xschem get graph_axis_at 1 $px $py}] eq {}}]
  set weng [pcall {xschem get graph_axis_wheel_map 1 x $px in}]
  check_true "WA4 the engine answers a window for a pixel INSIDE the plot box ($weng)" \
    [expr {[llength $weng] == 2 && [near [span $weng] 0.8 1e-9]}]
  wheel ctrl up $px $my
  set wref [wins]
  check_true "WA4 teeth: the margin gesture is a one-axis zoom here (X moved, Y did not)" \
    [expr {[xs $wref] ne {{0 1.0} {0 1.0}} && [ys $wref] eq {{0.1 2.6} {0.1 2.6}}}]
  stage
  set qb [coord 1 $px $py]
  wheel cs up $px $py
  set wcs [wins]
  check "WA4 Ctrl-Shift-wheel up in the plot area gives every strip the window Ctrl-wheel gives in the X margin" \
    $wcs $wref
  check "WA4 ...which is the engine's own answer for that pixel" \
    [lmap v [lrange [lindex $wcs 1] 0 1] e $weng { near $v $e 1e-9 }] {1 1}
  check "WA4 ...Y of every strip is byte for byte what it was (the Ctrl zoom did not run)" \
    [ys $wcs] {{0.1 2.6} {0.1 2.6}}
  check_true "WA4 ...the window is narrower, not slid (the Shift pan did not run)" \
    [expr {[near [span [lrange [lindex $wcs 0] 0 1]] 0.8 1e-9] && [near [span [lrange [lindex $wcs 1] 0 1]] 0.8 1e-9]}]
  check_true "WA4 ...anchored: the X under the pointer is the same before and after ([lindex $qb 0])" \
    [near [lindex [coord 1 $px $py] 0] [lindex $qb 0] [mpx 1 x {0 0.8}]]
  check_true "WA4 teeth: the anchor is off centre, so a zoom about the centre would differ" \
    [expr {abs([lindex $wcs 1 0] - 0.1) > 0.01}]
  wheel cs down $px $py
  set wback [wins]
  check "WA5 Ctrl-Shift-wheel down gives the window back (one in, one out)" \
    [lmap r $wback { list [near [lindex $r 0] 0 1e-9] [near [lindex $r 1] 1.0 1e-9] [lrange $r 2 3] }] \
    {{1 1 {0.1 2.6}} {1 1 {0.1 2.6}}}
  stage
  wheel ctrl down $px $my
  set wrefo [wins]
  stage
  wheel cs down $px $py
  check "WA5 Ctrl-Shift-wheel down in the plot area == Ctrl-wheel down in the X margin" [wins] $wrefo

  # ---- WA6: the <MouseWheel> spelling of Ctrl-Shift ---------------------------
  stage
  wheel cs up $px $py mousewheel
  check "WA6 <Control-Shift-MouseWheel> +delta == the button spelling" [wins] $wref
  stage
  wheel cs down $px $py mousewheel
  check "WA6 <Control-Shift-MouseWheel> -delta == the button spelling" [wins] $wrefo

  # ---- WA7: Alt-Shift-wheel in the plot == Ctrl-wheel in the Y margin ---------
  if {$alt_ok} {
    stage
    lassign [inpix 1] px py
    set mx {}
    foreach fr {0.25 0.3 0.2 0.35 0.15 0.7 0.75} {
      lassign [box 1] bx1 by1 bx2 by2
      set py [expr {$by2 - int(($by2 - $by1) * $fr)}]
      set mx [ymargin_x 1 $py]
      if {$mx ne {}} break
    }
    check_true "WA7 probe: a Y-margin pixel at y=$py (x=$mx), the plot pixel off centre and in the box" \
      [expr {$mx ne {} && [pcall {xschem get graph_plotbox_at 1 $px $py}] == 1}]
    set weng [pcall {xschem get graph_axis_wheel_map 1 y $py in}]
    check_true "WA7 the engine answers a Y window for a pixel INSIDE the plot box ($weng)" \
      [expr {[llength $weng] == 2 && [near [span $weng] 2.0 1e-9]}]
    wheel ctrl up $mx $py
    set yref [wins]
    check_true "WA7 teeth: the margin gesture moved Y of strip 1 alone" \
      [expr {[xs $yref] eq {{0 1.0} {0 1.0}} && [lindex [ys $yref] 0] eq {0.1 2.6} && [lindex [ys $yref] 1] ne {0.1 2.6}}]
    stage
    set qb [coord 1 $px $py]
    set boxb [lrange [box 1] 0 3]
    wheel as up $px $py
    set was [wins]
    check "WA7 Alt-Shift-wheel up in the plot area gives the window Ctrl-wheel gives in the Y margin" $was $yref
    check "WA7 teeth: the plot box stood still over the gesture" [lrange [box 1] 0 3] $boxb
    check "WA7 ...which is the engine's own answer for that pixel" \
      [lmap v [lrange [lindex $was 1] 2 3] e $weng { near $v $e 1e-9 }] {1 1}
    check "WA7 ...X of every strip is byte for byte what it was (no Shift pan, no Ctrl zoom)" \
      [xs $was] {{0 1.0} {0 1.0}}
    check "WA7 ...the other strip's Y is byte for byte what it was" [lindex [ys $was] 0] {0.1 2.6}
    check_true "WA7 ...anchored: the Y under the pointer is the same before and after ([lindex $qb 1])" \
      [near [lindex [coord 1 $px $py] 1] [lindex $qb 1] [mpx 1 y {0 2.0}]]
    check_true "WA7 teeth: the anchor is off centre" [expr {abs([lindex $was 1 2] - 0.35) > 0.02}]
    wheel as down $px $py
    check "WA8 Alt-Shift-wheel down gives the window back" \
      [lmap r [wins] { list [lrange $r 0 1] [near [lindex $r 2] 0.1 1e-9] [near [lindex $r 3] 2.6 1e-9] }] \
      {{{0 1.0} 1 1} {{0 1.0} 1 1}}
    stage
    wheel ctrl down $mx $py
    set yrefo [wins]
    stage
    wheel as down $px $py
    check "WA8 Alt-Shift-wheel down in the plot area == Ctrl-wheel down in the Y margin" [wins] $yrefo
    stage
    wheel as up $px $py mousewheel
    check "WA9 <Alt-Shift-MouseWheel> +delta == the button spelling" [wins] $yref
    stage
    wheel as down $px $py mousewheel
    check "WA9 <Alt-Shift-MouseWheel> -delta == the button spelling" [wins] $yrefo

    # the strip is the one under the EVENT, with the pointer mirror left on
    # another strip (no Motion before the wheel)
    stage
    lassign [inpix 0] p0x p0y
    ev <Motion> -x $p0x -y $p0y
    wheel as up $px $py button 0
    set wst [wins]
    check "WA10 Alt-Shift-wheel with the pointer mirror on strip 0: strip 1 (under the event) zooms, strip 0 does not" \
      [list [lindex [ys $wst] 0] [expr {[lindex [ys $wst] 1] ne {0.1 2.6}}] [xs $wst]] {{0.1 2.6} 1 {{0 1.0} {0 1.0}}}
    # in the margins the chord is the same gesture
    stage
    wheel as up $mx $py
    check "WA11 Alt-Shift-wheel in the Y margin itself: the same Y window" [wins] $yref
  }
  stage
  lassign [inpix 1] px py
  set my [xmargin_y 1 $px]
  wheel cs up $px $my
  check "WA11 Ctrl-Shift-wheel in the X margin itself: the same X window" [wins] $wref
  stage
  lassign [inpix 0] p0x p0y
  ev <Motion> -x $p0x -y $p0y
  wheel cs up $px $py button 0
  check "WA10 Ctrl-Shift-wheel with the pointer mirror on strip 0: the same X window" [wins] $wref

  # ---- WA12: Ctrl-Alt-Shift-wheel does nothing --------------------------------
  stage
  set wb [wins]
  wheel cas up $px $py
  wheel cas down $px $py
  wheel cas up $px $py mousewheel
  wheel cas down $px $py mousewheel
  check "WA12 Ctrl-Alt-Shift-wheel, both spellings, both ways: every window byte for byte" [wins] $wb

  # ---- WA13: the three older gestures, in both spellings ----------------------
  foreach sp {button mousewheel} {
    stage
    wheel plain up $px $py $sp
    check "WA13 ($sp) wheel: the pointed strip's Y pans up 5% of its span, nothing else moves" \
      [lmap r [wins] { list [lrange $r 0 1] [near [lindex $r 2] 0.225 1e-9] [near [lindex $r 3] 2.725 1e-9] }] \
      {{{0 1.0} 0 0} {{0 1.0} 1 1}}
    stage
    wheel shift up $px $py $sp
    check "WA13 ($sp) Shift-wheel: every strip's X pans 5% of its span, Y untouched" \
      [lmap r [wins] { list [near [lindex $r 0] 0.05 1e-9] [near [lindex $r 1] 1.05 1e-9] [lrange $r 2 3] }] \
      {{1 1 {0.1 2.6}} {1 1 {0.1 2.6}}}
    stage
    set qb [coord 1 $px $py]
    wheel ctrl up $px $py $sp
    set wz [wins]
    check "WA13 ($sp) Ctrl-wheel in the plot area: X to 0.8 on every strip, Y to 0.8 on the pointed strip alone" \
      [lmap r $wz { list [near [span [lrange $r 0 1]] 0.8 1e-9] [near [span [lrange $r 2 3]] 2.0 1e-9] }] \
      {{1 0} {1 1}}
    check "WA13 ($sp) ...the other strip's Y byte for byte" [lindex [ys $wz] 0] {0.1 2.6}
    set qa [coord 1 $px $py]
    check_true "WA13 ($sp) ...anchored on both axes" \
      [expr {[near [lindex $qa 0] [lindex $qb 0] [mpx 1 x {0 0.8}]] && [near [lindex $qa 1] [lindex $qb 1] [mpx 1 y {0 2.0}]]}]
  }

  # ---- WA14: logarithmic axes ---------------------------------------------------
  stage -2 0 -0.9 1.1 {0 {logx 1 logy 1} 1 {logx 1 logy 1}}
  lassign [inpix 1] px py
  set wb [wins]
  set qb [coord 1 $px $py]
  wheel cs up $px $py
  set wl [wins]
  check "WA14 log X: the window (log space) shrinks to 0.8 on every strip, Y byte for byte" \
    [lmap r $wl { list [near [span [lrange $r 0 1]] 1.6 1e-9] [lrange $r 2 3] }] {{1 {-0.9 1.1}} {1 {-0.9 1.1}}}
  check_true "WA14 ...anchored: the X under the pointer is the same before and after ([lindex $qb 0])" \
    [near [lindex [coord 1 $px $py] 0] [lindex $qb 0] [expr {abs([lindex $qb 0]) * 1e-3 + 1e-12}]]
  check "WA14 ...and the strips are still logarithmic" \
    [lmap i {0 1} { list [xschem getprop rect 2 $i logx] [xschem getprop rect 2 $i logy] }] {{1 1} {1 1}}
  if {$alt_ok} {
    stage -2 0 -0.9 1.1 {0 {logx 1 logy 1} 1 {logx 1 logy 1}}
    set qb [coord 1 $px $py]
    wheel as up $px $py
    set wl [wins]
    check "WA15 log Y: the window (log space) shrinks to 0.8 on the pointed strip alone, X byte for byte" \
      [lmap r $wl { list [lrange $r 0 1] [near [span [lrange $r 2 3]] 1.6 1e-9] }] {{{-2 0} 0} {{-2 0} 1}}
    check_true "WA15 ...anchored: the Y under the pointer is the same before and after ([lindex $qb 1])" \
      [near [lindex [coord 1 $px $py] 1] [lindex $qb 1] [expr {abs([lindex $qb 1]) * 1e-3 + 1e-12}]]
  }

  # ---- WA16: the X axis shared, and not ---------------------------------------
  stage 0 1.0 0.1 2.6 {1 {x2 2.0}}
  lassign [inpix 1] px py
  set q0 [coord 0 $px [lindex [inpix 0] 1]]
  set q1 [coord 1 $px $py]
  wheel cs up $px $py
  set wsp [wins]
  check "WA16 X not shared, strips on different windows (0..1 and 0..2): each shrinks to 0.8 of its own" \
    [lmap r $wsp s {0.8 1.6} { near [span [lrange $r 0 1]] $s 1e-9 }] {1 1}
  check_true "WA16 ...and each is anchored in its own window at the pointer's pixel" \
    [expr {[near [lindex [coord 0 $px [lindex [inpix 0] 1]] 0] [lindex $q0 0] [mpx 0 x {0 0.8}]]
           && [near [lindex [coord 1 $px $py] 0] [lindex $q1 0] [mpx 1 x {0 1.6}]]}]
  stage
  set ::wviewer::sharedx($tok) 1
  wviewer::sharedx_toggle $tok
  update
  stage
  check "WA17 the fixture: the X axis is shared" [wviewer::dget [wviewer::layout_for $tok] sharedx 0] 1
  lassign [inpix 1] px py
  set qb [coord 1 $px $py]
  wheel cs up $px $py
  set wsh [wins]
  check "WA17 X shared: every strip gets the one zoomed window" \
    [list [near [span [lrange [lindex $wsh 0] 0 1]] 0.8 1e-9] \
          [expr {[lrange [lindex $wsh 0] 0 1] eq [lrange [lindex $wsh 1] 0 1]}] [ys $wsh]] {1 1 {{0.1 2.6} {0.1 2.6}}}
  check_true "WA17 ...anchored" [near [lindex [coord 1 $px $py] 0] [lindex $qb 0] [mpx 1 x {0 0.8}]]
  if {$alt_ok} {
    stage
    wheel as up $px $py
    set wsh [wins]
    check "WA17 X shared: Alt-Shift-wheel moves the pointed strip's Y alone" \
      [list [xs $wsh] [lindex [ys $wsh] 0] [near [span [lrange [lindex $wsh 1] 2 3]] 2.0 1e-9]] \
      {{{0 1.0} {0 1.0}} {0.1 2.6} 1}
  }
  set ::wviewer::sharedx($tok) 0
  wviewer::sharedx_toggle $tok
  update

  # ---- WA18: two subwindows ------------------------------------------------------
  wviewer::new_subwin $tok
  wviewer::plot_signals $tok {b1}
  update
  stage
  check "WA18 the fixture: two subwindows, strips 0 and 1 in the first, strip 2 in the second" \
    [lmap g [lay] { wviewer::dget $g sw - }] {1 1 2}
  lassign [inpix 0] px py
  wheel cs up $px $py
  set w2 [wins]
  check "WA18 Ctrl-Shift-wheel in subwindow 1: its two strips zoom X together, subwindow 2 is byte for byte" \
    [list [near [span [lrange [lindex $w2 0] 0 1]] 0.8 1e-9] \
          [expr {[lrange [lindex $w2 0] 0 1] eq [lrange [lindex $w2 1] 0 1]}] [lindex $w2 2]] {1 1 {0 1.0 0.1 2.6}}
  stage
  lassign [inpix 2] px py
  set qb [coord 2 $px $py]
  wheel cs up $px $py
  set w2 [wins]
  check "WA18 Ctrl-Shift-wheel in subwindow 2: its strip zooms X, subwindow 1 is byte for byte" \
    [list [lrange $w2 0 1] [near [span [lrange [lindex $w2 2] 0 1]] 0.8 1e-9] [lrange [lindex $w2 2] 2 3]] \
    {{{0 1.0 0.1 2.6} {0 1.0 0.1 2.6}} 1 {0.1 2.6}}
  check_true "WA18 ...anchored" [near [lindex [coord 2 $px $py] 0] [lindex $qb 0] [mpx 2 x {0 0.8}]]
  stage
  lassign [inpix 0] p0x p0y
  ev <Motion> -x $p0x -y $p0y
  wheel cs up $px $py button 0
  set w2 [wins]
  check "WA18 Ctrl-Shift-wheel in subwindow 2 with the pointer mirror left on subwindow 1: subwindow 2 zooms, subwindow 1 is byte for byte" \
    [list [lrange $w2 0 1] [near [span [lrange [lindex $w2 2] 0 1]] 0.8 1e-9]] \
    {{{0 1.0 0.1 2.6} {0 1.0 0.1 2.6}} 1}
  if {$alt_ok} {
    stage
    set qb [coord 2 $px $py]
    set boxb [lrange [box 2] 0 3]
    wheel as up $px $py
    set w2 [wins]
    check "WA19 teeth: the plot box stood still over the gesture" [lrange [box 2] 0 3] $boxb
    check "WA19 Alt-Shift-wheel in subwindow 2: its strip's Y alone" \
      [list [lrange $w2 0 1] [lrange [lindex $w2 2] 0 1] [near [span [lrange [lindex $w2 2] 2 3]] 2.0 1e-9]] \
      {{{0 1.0 0.1 2.6} {0 1.0 0.1 2.6}} {0 1.0} 1}
    check_true "WA19 ...anchored" [near [lindex [coord 2 $px $py] 1] [lindex $qb 1] [mpx 2 y {0 2.0}]]
  }

  # ============================================================================
  # WK* -- THE PLOT BOX HOLDS STILL UNDER A ONE-AXIS ZOOM
  # The row under the X numbers (the second bottom row, setup_graph_data) is
  # part of the plot box's height. graph_sweep0_fits (src/draw.c) decides it
  # from the sweep's NAME and the text size alone: `vsweep` and `frequency`
  # have it for good, `time` never has it. While the decision read the X and Y
  # windows the row came and went with a zoom step, and with it the value
  # under the pointer (a Y zoom), the way back (in, then out) and the picture's
  # height under an X zoom.
  # Two instruments: graph_text_metrics (the box and the row the layout chose)
  # and graph_drawn (what the last draw drew, test_wave_subwindows' SWL rows).
  # The fixture is two analog waves on a dc, an ac and a transient sweep: the
  # dc and ac strips are where the row used to flicker, the transient is the
  # short name.
  # TOLERANCE: a hundredth of a pixel of the window the step ended on. A box
  # that changes height moves the value by pixels; decimal text by far less.
  # ============================================================================
  proc wk_m {gi} { ctx; return [pcall {xschem get graph_text_metrics $gi}] }
  proc wk_get {m k} {
    if {[catch {dict get $m $k} v]} { return "NOKEY:$k" }
    return $v
  }
  proc wk_box {gi} {
    set m [wk_m $gi]
    return [lmap k {box_x1 box_y1 box_x2 box_y2 sweep_row} { wk_get $m $k }]
  }
  proc wk_rows {} { lmap gi {0 1} { wk_get [wk_m $gi] sweep_row } }
  proc wk_d {gi} { ctx; return [pcall {xschem get graph_drawn $gi}] }
  proc wk_redraw {} { ctx; xschem redraw; update; after 50; update }
  proc wk_fixture {kind} {
    ctx
    pcall {wviewer::clear_all $::tok}
    update
    ctx
    switch -- $kind {
      tran { pcall {xschem raw new wk1910tran.raw tran time 0 1e-6 1e-9}; set sw time; set k1 3e7; set k2 5e7 }
      dc   { pcall {xschem raw new wk1910dc.raw dc vsweep 0 1.8 0.01}; set sw vsweep; set k1 9; set k2 15 }
      ac   { pcall {xschem raw new wk1910ac.raw ac frequency 0 1e6 1e3}; set sw frequency; set k1 3e-5; set k2 5e-5 }
    }
    pcall {xschem raw add vout "$sw $k1 * sin() 0.6 * 0.9 +"}
    pcall {xschem raw add iout "$sw $k2 * cos() 2e-5 * 3e-5 +"}
    wviewer::set_plot_mode single $::tok
    wviewer::plot_signals $::tok {vout}
    wviewer::add_graph $::tok
    wviewer::set_target_strip 1 $::tok
    wviewer::plot_signals $::tok {iout}
    update
    return [wins]
  }
  # every strip on the window list w, the log tokens as the viewer set them
  proc wk_stage_to {w} {
    set out {}
    set k 0
    foreach G [lay] {
      lassign [lindex $w $k] a b c d
      foreach {kk vv} [list x1 $a x2 $b y1 $c y2 $d] { dict set G $kk $vv }
      lappend out $G
      incr k
    }
    wviewer::set_graphs $::tok $out
    wviewer::regenerate $::tok
    update
    ctx
  }
  # chord `mods` on strip gi from the windows w0: five pointer places along the
  # zoomed axis, nin steps in and nin out at each. Answers
  # {steps box-changed own-axis-moved other-axis-moved places-not-back}
  proc wk_walk {mods gi w0 {nin 4}} {
    set axis [expr {$mods eq {as} ? {y} : {x}}]
    set nsteps 0; set nbox 0; set nown 0; set noth 0; set nback 0
    foreach fr {0.075 0.275 0.475 0.675 0.875} {
      wk_stage_to $w0
      lassign [box $gi] bx1 by1 bx2 by2
      if {$axis eq {y}} {
        set px [expr {$bx1 + int(($bx2 - $bx1) * 0.4)}]
        set py [expr {$by2 - int(($by2 - $by1) * $fr)}]
      } else {
        set px [expr {$bx1 + int(($bx2 - $bx1) * $fr)}]
        set py [expr {$by2 - int(($by2 - $by1) * 0.4)}]
      }
      set b0 [wk_box $gi]
      foreach dir [concat [lrepeat $nin up] [lrepeat $nin down]] {
        set qb [coord $gi $px $py]
        wheel $mods $dir $px $py
        set qa [coord $gi $px $py]
        set win [lindex [wins] $gi]
        incr nsteps
        if {[wk_box $gi] ne $b0} { incr nbox }
        set tx [expr {abs([lindex $win 1] - [lindex $win 0]) / double($bx2 - $bx1) / 100.0}]
        set ty [expr {abs([lindex $win 3] - [lindex $win 2]) / double($by2 - $by1) / 100.0}]
        set okx [near [lindex $qa 0] [lindex $qb 0] $tx]
        set oky [near [lindex $qa 1] [lindex $qb 1] $ty]
        if {$axis eq {y}} {
          if {!$oky} { incr nown }
          if {!$okx} { incr noth }
        } else {
          if {!$okx} { incr nown }
          if {!$oky} { incr noth }
        }
      }
      set win [lindex [wins] $gi]
      set s [lindex $w0 $gi]
      set tx [expr {abs([lindex $s 1] - [lindex $s 0]) / double($bx2 - $bx1) / 100.0}]
      set ty [expr {abs([lindex $s 3] - [lindex $s 2]) / double($by2 - $by1) / 100.0}]
      if {![near [lindex $win 0] [lindex $s 0] $tx] || ![near [lindex $win 1] [lindex $s 1] $tx] ||
          ![near [lindex $win 2] [lindex $s 2] $ty] || ![near [lindex $win 3] [lindex $s 3] $ty]} { incr nback }
    }
    return [list $nsteps $nbox $nown $noth $nback]
  }
  set wk_pt0 [wviewer::font_shown $tok]
  set wk_rowsgot {}
  foreach kind {tran dc ac} {
    set wk0 [wk_fixture $kind]
    check "WK0 the $kind fixture: two strips, one subwindow, each on a window of its own" \
      [list [nstrips] [expr {[lindex $wk0 0] ne [lindex $wk0 1]}]] {2 1}
    foreach pt {10 18} {
      pcall {wviewer::set_text_size $pt $tok}
      wk_redraw
      lappend wk_rowsgot [list $kind $pt [wk_rows]]
    }
    pcall {wviewer::set_text_size $wk_pt0 $tok}
    wk_redraw
    if {$kind eq {tran}} {
      # ---- WK4: a wide Y number on the bottom edge yields to the name ----------
      # `time` stands on the X-number row. A Y window whose lowest line is the
      # box's bottom edge and whose numbers are six characters wide brings the
      # number onto the name: the number is not drawn (R4 of draw_graph_grid),
      # the name is, and no row is reserved for the pair.
      wk_stage_to [list [lindex $wk0 0] [lreplace [lindex $wk0 1] 2 3 0 2.5]]
      wk_redraw
      set dn [wk_d 1]
      set yb [wk_get $dn ylab_bottom_y]
      check "WK4 teeth: a short number (0) on the bottom edge of a transient strip is drawn, beside the name" \
        [list [llength [lsearch -all -inline -exact [lmap b [wk_get $dn ylab] { expr {[lindex $b 1] < $yb && $yb < [lindex $b 3]} }] 1]] \
              [wk_get $dn n_sweep] [wk_get [wk_m 1] sweep_row]] {1 1 0}
      wk_stage_to [list [lindex $wk0 0] [lreplace [lindex $wk0 1] 2 3 1234.5 1235.0]]
      wk_redraw
      set dw [wk_d 1]
      set yb [wk_get $dw ylab_bottom_y]
      set yt [wk_get $dw ylab_top_y]
      check_true "WK4 teeth: the lowest Y line of the wide window is the box's bottom edge (line $yb, box [wk_get $dw box])" \
        [expr {[string is double -strict $yb] && abs($yb - [lindex [wk_get $dw box] 3]) < 1.0}]
      check "WK4 a wide number on the bottom edge of a transient strip: no row is reserved, the number on the bottom line is not drawn, the name is" \
        [list [wk_get [wk_m 1] sweep_row] \
              [llength [lsearch -all -inline -exact [lmap b [wk_get $dw ylab] { expr {[lindex $b 1] < $yb && $yb < [lindex $b 3]} }] 1]] \
              [wk_get $dw n_sweep]] {0 0 1}
      set wk_nm [lindex [wk_get $dw sweep] 0]
      check "WK4 ...the other numbers are drawn (one on the top line, the same count as the short window less the one that yielded), none on the name" \
        [list [llength [lsearch -all -inline -exact [lmap b [wk_get $dw ylab] { expr {[lindex $b 1] < $yt && $yt < [lindex $b 3]} }] 1]] \
              [expr {[wk_get $dw n_ylab] == [wk_get $dn n_ylab] - 1}] \
              [llength [lsearch -all -inline -exact [lmap b [wk_get $dw ylab] {
                 expr {[lindex $b 0] < [lindex $wk_nm 2] && [lindex $wk_nm 0] < [lindex $b 2] &&
                       [lindex $b 1] < [lindex $wk_nm 3] && [lindex $wk_nm 1] < [lindex $b 3]} }] 1]]] {1 1 0}
      continue
    }
    foreach mods {as cs} {
      if {$mods eq {as} && !$alt_ok} { continue }
      foreach gi {0 1} {
        lassign [wk_walk $mods $gi $wk0] ns nb no nt nk
        set what [expr {$mods eq {as} ? {Alt-Shift-wheel (Y)} : {Ctrl-Shift-wheel (X)}}]
        check "WK2 $kind sweep, $what, strip $gi, five pointer places, four steps in and four out: the plot box and its row are the same after every step" \
          [list $ns $nb] {40 0}
        check "WK2 ...the value under the pointer moved on no step, neither on the zoomed axis nor on the other one" \
          [list $no $nt] {0 0}
        check "WK2 ...and in-then-out came back to the starting window at every place" $nk 0
      }
    }
  }
  check "WK1 the row under the X numbers is the name's: a transient strip (time) never has it, a dc (vsweep) and an ac (frequency) strip have it, at 10 and at 18 pt" \
    $wk_rowsgot {{tran 10 {0 0}} {tran 18 {0 0}} {dc 10 {1 1}} {dc 18 {1 1}} {ac 10 {1 1}} {ac 18 {1 1}}}

  # the two-strip fixture of WA2 again, in one subwindow, for the rows below
  ctx
  pcall {wviewer::clear_all $tok}
  update
  ctx
  pcall {xschem raw new wa1910r.raw dc vsweep 0 1.0 0.1}
  foreach v {a1 a2} { pcall {xschem raw add $v "vsweep 1 +"} }
  wviewer::set_plot_mode single $tok
  wviewer::plot_signals $tok {a1}
  wviewer::add_graph $tok
  wviewer::set_target_strip 1 $tok
  wviewer::plot_signals $tok {a2}
  update
  stage
  check "WL0 the fixture: two strips, one subwindow, on the staged window" \
    [list [nstrips] [wins]] {2 {{0 1.0 0.1 2.6} {0 1.0 0.1 2.6}}}

  # ---- WL1: Lock and NumLock in the state --------------------------------------
  # A real keyboard has NumLock on (Mod2, bit 16) and may have Caps Lock on
  # (bit 2). Tk matches a bind when the event carries MORE modifiers than the
  # bind names, so each chord must give the window it gives without them.
  proc wl_raw {st dir px py sp} {
    ev <Motion> -x $px -y $py
    if {$sp eq {button}} {
      ev [expr {$dir eq {up} ? {<ButtonPress-4>} : {<ButtonPress-5>}}] -x $px -y $py -state $st
    } else {
      ev <MouseWheel> -delta [expr {$dir eq {up} ? 120 : -120}] -x $px -y $py -state $st
    }
    update
  }
  lassign [inpix 1] px py
  foreach {mods st what} {cs 5 Ctrl-Shift as 9 Alt-Shift cas 13 Ctrl-Alt-Shift} {
    if {$mods ne {cs} && !$alt_ok} { continue }
    set bad {}
    set moved 0
    foreach sp {button mousewheel} {
      foreach dir {up down} {
        stage
        wl_raw $st $dir $px $py $sp
        set wbare [wins]
        if {$wbare ne {{0 1.0 0.1 2.6} {0 1.0 0.1 2.6}}} { incr moved }
        foreach extra {2 16 18} {
          stage
          wl_raw [expr {$st | $extra}] $dir $px $py $sp
          if {[wins] ne $wbare} { lappend bad "$sp $dir +$extra: [wins]" }
        }
      }
    }
    check "WL1 $what-wheel with Lock (2), NumLock (16) and both in the state, both spellings, both directions: the windows of the bare chord (bare chord moved a window in $moved of 4)" \
      [list $bad [expr {$mods eq {cas} ? $moved == 0 : $moved == 4}]] {{} 1}
  }

  # ---- WL2: the event stops at the canvas ---------------------------------------
  # Each of the nine binds ends in `break`. Without it the wheel event goes on
  # along the canvas's bindtags, to the tags after the canvas's own (the
  # viewer's key class, the toplevel, `all`). No bind there takes a wheel event
  # today, so a missing `break` shows nowhere in the windows; the day one does
  # (the toplevel's generic <Button> forward of other windows is one), the
  # chord would run twice. A listener on every later tag hears what gets past.
  set wl_tags [bindtags $vdrw]
  set wl_later [lrange $wl_tags [expr {[lsearch -exact $wl_tags $vdrw] + 1}] end]
  set ::wl_heard {}
  set wl_old {}
  foreach t $wl_later {
    foreach s {<Button> <MouseWheel> <<Wa1910Teeth>>} {
      lappend wl_old $t $s [bind $t $s]
      bind $t $s "+lappend ::wl_heard [list $t]"
    }
  }
  event generate $vdrw <<Wa1910Teeth>>
  update
  check "WL2 teeth: the canvas has tags after its own, and a listener on each hears an event the canvas does not stop" \
    [list [expr {[llength $wl_later] >= 2}] $::wl_heard] [list 1 $wl_later]
  set ::wl_heard {}
  foreach {mods st} {cs 5 as 9 cas 13} {
    if {$mods ne {cs} && !$alt_ok} { continue }
    foreach sp {button mousewheel} { foreach dir {up down} { stage; wl_raw $st $dir $px $py $sp } }
  }
  check "WL2 the nine binds of the two chords and of Ctrl-Alt-Shift stop the event at the canvas: no later tag hears a wheel event, in either spelling or direction" \
    $::wl_heard {}
  foreach {t s b} $wl_old { bind $t $s $b }
  stage

  # ============================================================================
  # WR* -- A DRAG LET GO WITH SHIFT OR ALT DOWN ENDS
  # Both chords hold Shift (one holds Alt), so the key is down when a user who
  # turned the wheel during a button-1 drag lets the button go. The viewer
  # swallows Shift+B1 and Alt+B1 (issue 0149: the schematic's rubber band, copy
  # drag and unselect have no meaning on a graph); wviewer::strip_release_modified
  # ends a drag a PLAIN press began and still swallows the rest.
  # Every row reads after the user's NEXT action: a plain click-drag elsewhere.
  # ============================================================================
  proc wr_active {} {
    expr {[info exists ::wviewer::drag_active($::tok)] && $::wviewer::drag_active($::tok) ? 1 : 0}
  }
  set wr_states {plain 256 Shift 257 Alt 264 Ctrl 260 Ctrl-Shift 261 Alt-Shift 265 Ctrl-Alt 268 Ctrl-Alt-Shift 269}
  # -- WR1: cursor A dragged
  set ::wviewer::cva($tok) 1
  pcall {wviewer::cursor_toggle $tok 1}
  update
  lassign [box 1] bx1 by1 bx2 by2
  set wr_py [expr {($by1 + $by2) / 2}]
  set wr_got {}
  foreach {tag rel} $wr_states {
    if {($rel & 8) && !$alt_ok} { continue }
    stage
    ctx
    xschem set cursor1_x 0.5
    xschem redraw
    update
    lassign [box 1] bx1 by1 bx2 by2
    set best {}; set bd 1e30
    for {set x $bx1} {$x <= $bx2} {incr x} {
      set dd [expr {abs([lindex [coord 1 $x $wr_py] 0] - 0.5)}]
      if {$dd < $bd} { set bd $dd; set best $x }
    }
    ev <Motion> -x $best -y $wr_py -state 0
    ev <ButtonPress-1> -x $best -y $wr_py -state 0
    set g0 [wviewer::cursor_grabbed $vdrw]
    ev <B1-Motion> -x [expr {$best + 40}] -y $wr_py -state 256
    ctx
    set c1 [xschem get cursor1_x]
    ev <ButtonRelease-1> -x [expr {$best + 40}] -y $wr_py -state $rel
    set g1 [wviewer::cursor_grabbed $vdrw]
    # the keys go up, the pointer moves away, a plain click-drag far from the cursor
    ev <Motion> -x [expr {$best + 250}] -y $wr_py -state 0
    ev <ButtonPress-1> -x [expr {$best + 250}] -y $wr_py -state 0
    ev <B1-Motion> -x [expr {$best + 290}] -y $wr_py -state 256
    ctx
    set c3 [xschem get cursor1_x]
    ev <ButtonRelease-1> -x [expr {$best + 290}] -y $wr_py -state 256
    lappend wr_got [list $tag grabbed-at-press $g0 the-drag-moved-it [expr {abs($c1 - 0.5) > 0.01}] \
                      grabbed-after-release $g1 moved-by-the-next-click-drag [expr {abs($c3 - $c1) > 1e-9}]]
  }
  set wr_exp {}
  foreach {tag rel} $wr_states {
    if {($rel & 8) && !$alt_ok} { continue }
    lappend wr_exp [list $tag grabbed-at-press 1 the-drag-moved-it 1 grabbed-after-release 0 moved-by-the-next-click-drag 0]
  }
  check "WR1 cursor A dragged 40 px and the button let go with each modifier set down: the cursor is free, and the next plain click-drag 210 px away does not move it" \
    $wr_got $wr_exp
  set ::wviewer::cva($tok) 0
  pcall {wviewer::cursor_toggle $tok 1}
  update

  # -- WR2: a strip dragged by its handle onto the other
  set wr_got {}
  foreach {tag rel} $wr_states {
    if {($rel & 8) && !$alt_ok} { continue }
    stage 0 1.0 0.1 2.6 {0 {y2 3.6}}
    lassign [lindex [wviewer::strip_bands_px $vdrw] 1] ux1 uy1 ux2 uy2
    set h {}
    for {set y [expr {int($uy1) + 2}]} {$y < $uy2 && $h eq {}} {incr y 4} {
      for {set x [expr {int($ux1)}]} {$x < $ux2} {incr x 2} {
        if {[pcall {wviewer::strip_handle_at_pixel $vdrw $x $y}] == 1} { set h [list $x $y]; break }
      }
    }
    lassign $h hx hy
    lassign [lindex [wviewer::strip_bands_px $vdrw] 0] vx1 vy1 vx2 vy2
    set ty [expr {int(($vy1 + $vy2) / 2) - 40}]
    set y0 [lmap r [wins] { lindex $r 3 }]
    ev <ButtonPress-1> -x $hx -y $hy -state 0
    foreach yy [list [expr {$hy - 10}] [expr {$hy - 60}] $ty] { ev <B1-Motion> -x $hx -y $yy -state 256 }
    set a0 [wr_active]
    ev <ButtonRelease-1> -x $hx -y $ty -state $rel
    set a1 [wr_active]
    set y1 [lmap r [wins] { lindex $r 3 }]
    # the next action: a plain click in the upper strip's plot area
    ev <Motion> -x [expr {$hx - 300}] -y $ty -state 0
    lassign [inpix 0] qx qy
    ev <ButtonPress-1> -x $qx -y $qy -state 0
    ev <ButtonRelease-1> -x $qx -y $qy -state 256
    set y2 [lmap r [wins] { lindex $r 3 }]
    lappend wr_got [list $tag before $y0 dragging $a0 after-the-release $y1 still-dragging $a1 after-the-next-click $y2 [wr_active]]
  }
  set wr_exp {}
  foreach {tag rel} $wr_states {
    if {($rel & 8) && !$alt_ok} { continue }
    lappend wr_exp [list $tag before {3.6 2.6} dragging 1 after-the-release {2.6 3.6} still-dragging 0 after-the-next-click {2.6 3.6} 0]
  }
  check "WR2 the lower strip dragged by its handle onto the upper one and let go with each modifier set down: the strips changed places at the release, and the next plain click changes nothing" \
    $wr_got $wr_exp

  # -- WR3 (a control: it held before): the middle-button pan
  set wr_got {}
  foreach {tag rel} {plain 512 Shift 513 Alt 520 Ctrl-Shift 517 Alt-Shift 521} {
    if {($rel & 8) && !$alt_ok} { continue }
    stage
    lassign [inpix 1] qx qy
    ev <ButtonPress-2> -x $qx -y $qy -state 0
    ev <B2-Motion> -x [expr {$qx + 40}] -y $qy -state 512
    set wp1 [wins]
    ev <ButtonRelease-2> -x [expr {$qx + 40}] -y $qy -state $rel
    ev <Motion> -x [expr {$qx + 120}] -y $qy -state 0
    lappend wr_got [list $tag panned [expr {$wp1 ne {{0 1.0 0.1 2.6} {0 1.0 0.1 2.6}}}] moved-after-the-release [expr {[wins] ne $wp1}]]
  }
  set wr_exp {}
  foreach {tag rel} {plain 512 Shift 513 Alt 520 Ctrl-Shift 517 Alt-Shift 521} {
    if {($rel & 8) && !$alt_ok} { continue }
    lappend wr_exp [list $tag panned 1 moved-after-the-release 0]
  }
  check "WR3 a middle-button pan let go with each modifier set down: the pan is over, a plain motion after it moves no window" \
    $wr_got $wr_exp

  # -- WR4: what issue 0149 keeps away stays away
  # A Shift or Alt PRESS is swallowed, so its release has no press to answer.
  # Sent on to the engine alone it would be measured against the click anchor of
  # the last plain press, and a release near that pixel is the no-travel click
  # that toggles a trace bold. The plain click below sets that anchor ON the
  # trace; the modified click on the same pixel must then change nothing and
  # must never reach the release seam.
  stage
  lassign [box 1] bx1 by1 bx2 by2
  set tx [expr {($bx1 + $bx2) / 2}]
  set tpy {}; set bd 1e30
  for {set y $by1} {$y <= $by2} {incr y} {
    lassign [coord 1 $tx $y] cx cy
    set dd [expr {abs($cy - ($cx + 1.0))}]
    if {$dd < $bd} { set bd $dd; set tpy $y }
  }
  ctx
  set hl0 [pcall {xschem getprop rect 2 1 hilight_wave}]
  ev <Motion> -x $tx -y $tpy -state 0
  ev <ButtonPress-1> -x $tx -y $tpy -state 0
  ev <ButtonRelease-1> -x $tx -y $tpy -state 256
  ctx
  set hl1 [pcall {xschem getprop rect 2 1 hilight_wave}]
  check_true "WR4 teeth: a plain click on the trace of strip 1 toggles it bold (hilight_wave {$hl0} -> {$hl1}), so the engine holds a click anchor on that pixel" \
    [expr {$hl1 ne $hl0}]
  set ::wr_rel 0
  trace add execution wviewer::strip_drag_release enter {apply {{args} { incr ::wr_rel }}}
  set wr_got {}
  foreach {tag pst rst} {Shift 1 257 Alt 8 264 Ctrl-Shift 5 261 Alt-Shift 9 265} {
    if {($pst & 8) && !$alt_ok} { continue }
    set ::wr_rel 0
    set wb [wins]
    ev <ButtonPress-1> -x $tx -y $tpy -state $pst
    ev <ButtonRelease-1> -x $tx -y $tpy -state $rst
    ctx
    lappend wr_got [list $tag release-seam-calls $::wr_rel bold-changed [expr {[pcall {xschem getprop rect 2 1 hilight_wave}] ne $hl1}] \
                      windows-changed [expr {[wins] ne $wb}]]
  }
  set ::wr_rel 0
  ev <ButtonPress-1> -x $tx -y [expr {$tpy > $by1 + 60 ? $tpy - 50 : $tpy + 50}] -state 0
  ev <ButtonRelease-1> -x $tx -y [expr {$tpy > $by1 + 60 ? $tpy - 50 : $tpy + 50}] -state 257
  trace remove execution wviewer::strip_drag_release enter {apply {{args} { incr ::wr_rel }}}
  set wr_exp {}
  foreach {tag pst rst} {Shift 1 257 Alt 8 264 Ctrl-Shift 5 261 Alt-Shift 9 265} {
    if {($pst & 8) && !$alt_ok} { continue }
    lappend wr_exp [list $tag release-seam-calls 0 bold-changed 0 windows-changed 0]
  }
  check "WR4 a click whose PRESS carried Shift or Alt, on the pixel of the last plain click on a trace: its release is swallowed (it never reaches the release seam), the trace keeps its weight, no window moves" \
    $wr_got $wr_exp
  check "WR4 teeth: a plain press let go with Shift down does reach the release seam, once" $::wr_rel 1
  ctx
  pcall {xschem setprop rect 2 1 hilight_wave -1}

  # ---- WA20: the binds on the live canvas, and nothing was raised -----------------
  check "WA20 the canvas carries the six chords as buttons" \
    [lmap s {<Control-Shift-Button-4> <Control-Shift-Button-5> <Alt-Shift-Button-4> <Alt-Shift-Button-5>
             <Control-Alt-Shift-Button-4> <Control-Alt-Shift-Button-5>} \
       { expr {[string trim [bind $vdrw $s]] ne {}} }] {1 1 1 1 1 1}
  check "WA20 ...and the three as <MouseWheel>" \
    [lmap s {<Control-Shift-MouseWheel> <Alt-Shift-MouseWheel> <Control-Alt-Shift-MouseWheel>} \
       { expr {[string trim [bind $vdrw $s]] ne {}} }] {1 1 1}
  update
  check "WA21 no background error over the whole run" $::wa_bg {}
  }
  interp bgerror {} $wa_oldbg
  # WR5: the record of a waiting press is keyed by the canvas, so it must go
  # with the window (wviewer::forget), like every other array of the viewer
  catch {
    stage
    lassign [inpix 0] qx qy
    ev <ButtonPress-1> -x $qx -y $qy -state 0
  }
  set wr_waiting [info exists ::wviewer::b1_down($vdrw)]
  catch {wviewer::close $tok}
  update
  check "WR5 a press that still waits for its release when the viewer closes: its record is there before (teeth) and gone with the window" \
    [list $wr_waiting [info exists ::wviewer::b1_down($vdrw)]] {1 0}
} else {
  puts "skip: WA* WK* WL* WR* -- the real viewer needs a display (rows WA0 to WA21, WK0 to WK4, WL0 to WL2 and WR1 to WR5 did not run on this arm)"
}

} bigerr]} {
  puts "UNEXPECTED ERROR: $bigerr"
  puts $::errorInfo
  incr fail
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}
