# issue 1917 -- the Waveform Viewer's zooms: a right-button box let go with
# Shift or Alt down, one strip's Y step, a zoom step as an undo step.
#
#   tests/headless/run_suites.sh [--nogui] test_wave_zoom_steps_1917
#
# Three things (items 9, 10 and 11 of issue 1915):
#
#   ZB  a right-button box in the viewer zooms to the box as drawn whatever is
#       held when the button comes up. The engine reverses the window under
#       Shift and gives a release with Alt to the canvas; the viewer hands the
#       engine the release without the two (wviewer::btn3_filter).
#   ZY  one Y zoom step writes ONE strip's Y into the model and nothing else:
#       the other strips of the subwindow, and that strip's X, stay automatic
#       (wviewer::wheel_zoom, the `y` arm). The Y pan of the plain wheel too
#       (wviewer::wheel).
#   ZP, ZU  a zoom step made with the wheel or the zoom keys is a step of the
#       viewer's own undo and a line of the action log, and the steps of one
#       burst are one undo step (wviewer::zoom_step, wviewer::zoom_burst).
#   ZX  a step on X (the wheel's X zoom, its both-axes zoom, its X pan) leaves
#       every Y it does not zoom as the strip shows it and automatic where it
#       was (wviewer::view_x_step): the next run shows its waves whole. Band
#       ZN, with row ZY3, reads that after a result file is written again and
#       loaded as a run loads it (wviewer::attach_raw).
#
# ZP rows and ZA2 run on both arms: the door with its callees replaced by
# recorders, and the real clock of a burst read once.
# ZB, ZY, ZU, ZN and ZX rows drive the real viewer's canvas and need a display.
#
# NO ROW WAITS FOR THE CLOCK. A burst is told by wviewer::zoom_clock, and this
# suite puts a clock of its own in that proc's place and steps it by hand.
# Every wheel event is preceded by a Motion to its pixel, so no row reads what
# happens to be under the pointer.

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
set scratch [test_scratch wvzoom1917]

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
check "ZA0 the arm that ran is the arm that was asked for (arm=$::arm wanted-x=$::want_x have-x=$::have_x)" \
  [expr {$::want_x && !$::have_x ? {DISPLAY ARM ASKED, XSCHEM CAME UP WITHOUT ONE} : {ok}}] ok

# the clock of a burst is this suite's (see the header)
set ::zclock 1000000
if {[info commands wviewer::zoom_clock] ne {}} { rename wviewer::zoom_clock wviewer::__z_zoom_clock }
# ...but the REAL one is read once first. `zoom_gap` counts milliseconds, so
# the proc must answer milliseconds: answering seconds, every step made within
# eight minutes of the last would join its burst, and no row that steps the
# suite's own clock can see that. No wait and no margin: the answer lies
# between two readings of `clock milliseconds` taken around the call, on a
# machine of any speed. A clock in seconds is a thousand times below the
# first reading.
set zc0 [clock milliseconds]
set zc [pcall {wviewer::__z_zoom_clock}]
set zc1 [clock milliseconds]
check "ZA2 the real clock of a burst (wviewer::zoom_clock, before this suite puts its own in) answers milliseconds: a whole number between two readings of `clock milliseconds` taken around it (got $zc, between $zc0 and $zc1)" \
  [expr {[string is wideinteger -strict $zc] && $zc >= $zc0 && $zc <= $zc1}] 1
proc wviewer::zoom_clock {} { return $::zclock }
set zgap [expr {[info exists ::wviewer::zoom_gap] ? $::wviewer::zoom_gap : {}}]
check_true "ZA1 the longest rest inside a burst is a whole number of milliseconds above 0 (zoom_gap=$zgap)" \
  [expr {[string is integer -strict $zgap] && $zgap > 0}]
if {![string is integer -strict $zgap] || $zgap <= 0} { set zgap 500 }
# the clock put `ms` after the end of the last step
proc tick {ms} { incr ::zclock $ms }

if {[catch {

# ============================================================================
# ZP* -- both arms: the door, its callees replaced by recorders
# ============================================================================
set zp_stubbed {wheel_zoom capture_live_view_state view_take state_snapshot log_action
                strip_at_pixel graph_at_pointer graph_range}
foreach p $zp_stubbed { rename wviewer::$p wviewer::__zp_$p }
set ::zp_calls {}
set ::zp_changed 1
set ::zp_state S0
set ::zp_view {}
set ::zp_log {}
set ::zp_throw 0
proc wviewer::wheel_zoom {token dir gi {px {}} {py {}} {axis {}}} {
  lappend ::zp_calls [list zoom $dir $gi $px $py $axis]; return $::zp_changed
}
proc wviewer::capture_live_view_state {token} { return 1 }
proc wviewer::view_take {token} { return $::zp_view }
proc wviewer::state_snapshot {token} {
  if {$::zp_throw} { error "no snapshot today" }
  return [list $::zp_state 0]
}
proc wviewer::log_action {line} { lappend ::zp_log $line }
proc wviewer::strip_at_pixel {wp px py} { return 3 }
proc wviewer::graph_at_pointer {wp} { return 1 }
proc wviewer::graph_range {token gi} { return {0 10 0 100} }
set Z __z1917
dict set ::wviewer::windows $Z top .$Z
dict set ::wviewer::windows $Z win_path .$Z.drw
proc zdepth {} { wviewer::history_depth $::Z }
# one wheel event's worth through the viewer's own handler: what it called,
# what it logged, the two stacks after it
proc zwheel {dir mods args} {
  set ::zp_calls {}
  set ::zp_log {}
  set r [pcall [list wviewer::wheel $::Z .$::Z.drw $dir $mods {*}$args]]
  if {[string match ERR:* $r]} { return $r }
  return [list $::zp_calls $::zp_log [zdepth]]
}
proc zword {r} { lindex [lindex $r 1] 0 end }

check "ZP1 Ctrl-Shift-wheel: wheel_zoom's X arm as before, ONE undo point, ONE log line that is the door's own call" \
  [zwheel up ctrlshift 40 50] \
  [list {{zoom up 3 40 50 x}} [list [list wviewer::zoom_step $Z up 3 40 50 x new]] {1 0}]
tick 100
check "ZP2 a second step 100 ms after the first ended: no second point, the line says join" \
  [zwheel up altshift 40 50] \
  [list {{zoom up 3 40 50 y}} [list [list wviewer::zoom_step $Z up 3 40 50 y join]] {1 0}]
tick [expr {$zgap - 1}]
check "ZP3 a step one millisecond inside the gap still joins" \
  [list [zword [zwheel down ctrl 40 50]] [zdepth]] {join {1 0}}
tick $zgap
check "ZP3 a step exactly the gap after the last one is a new step" \
  [list [zword [zwheel down ctrl 40 50]] [zdepth]] {new {2 0}}
tick -5000
check "ZP4 a clock that went backwards: a new step, never a join" \
  [list [zword [zwheel up ctrl 40 50]] [zdepth]] {new {3 0}}
tick 10
set ::zp_state S1
pcall {wviewer::push_undo $Z}
set ::zp_state S2
check "ZP5 another undo point since the last step (teeth: depth 4): the next step inside the gap takes its own point" \
  [list [zword [zwheel up ctrl 40 50]] [zdepth]] {new {5 0}}
tick 10
set ::wviewer::redo_hist($Z) {R1}
check "ZP6 something waits to be redone: a step inside the gap is a new step, and it drops the redo side as every edit does" \
  [list [zword [zwheel up ctrl 40 50]] [zdepth]] {new {6 0}}

# a step that changed no window
tick 10
set ::zp_changed 0
set ::wviewer::redo_hist($Z) {R1 R2}
set before [list $::wviewer::undo_hist($Z) $::wviewer::redo_hist($Z)]
set ::zp_log {}
set r [pcall {wviewer::zoom_step $Z up 3 40 50 y new}]
check "ZP7 a step that changed no window: answers 0, no line, both stacks as they were (the redo side too)" \
  [list $r $::zp_log [expr {[list $::wviewer::undo_hist($Z) $::wviewer::redo_hist($Z)] eq $before}]] \
  {0 {} 1}
set ::zp_changed 1
set ::wviewer::redo_hist($Z) {}
check "ZP7 ...and the burst is as it was: the next step inside the gap still joins" \
  [list [zword [zwheel up ctrl 40 50]] [zdepth]] {join {6 0}}

# the history never stops a zoom
tick [expr {$zgap * 4}]
set ::zp_throw 1
set r [zwheel up ctrlshift 40 50]
set ::zp_throw 0
check "ZP8 no point can be taken (the snapshot throws): the zoom is made all the same, no error, no point" \
  [list [lindex $r 0] [lindex $r 2]] {{{zoom up 3 40 50 x}} {6 0}}

# the zoom keys and the View menu
tick [expr {$zgap * 4}]
set ::zp_calls {}; set ::zp_log {}
set r [pcall {wviewer::graph_zoom $Z in 2 7 8}]
check "ZP9 wviewer::graph_zoom (Z, Ctrl-z, View > Zoom In / Out): the same door, a point and a line" \
  [list $r $::zp_calls $::zp_log [zdepth]] \
  [list 1 {{zoom in 2 7 8 {}}} [list [list wviewer::zoom_step $Z in 2 7 8 {} new]] {7 0}]
tick 50
set ::zp_calls {}; set ::zp_log {}
pcall {wviewer::graph_zoom $Z out 2 7 8}
check "ZP9 ...and a second key 50 ms later joins the first (a held key is one step)" \
  [list $::zp_log [zdepth]] [list [list [list wviewer::zoom_step $Z out 2 7 8 {} join]] {7 0}]

# controls: the two pans take no point, as before. (Issue 2207: a pan that
# moves a window writes its own line; this stand-in viewer has no strip, so
# nothing moves and nothing is written. Row ZU9 below has the real viewer.)
tick [expr {$zgap * 4}]
check "ZP10 control, the plain wheel and Shift-wheel (the pans) where no window moves: no undo point, no line" \
  [list [lrange [zwheel up 0 40 50] 1 2] [lrange [zwheel up shift 40 50] 1 2]] {{{} {7 0}} {{} {7 0}}}

# the point carries what the engine alone knows
tick [expr {$zgap * 4}]
set ::zp_view [list [dict create tr {} cur {x1 0.2 x2 0.4 y1 0 y2 1 dataset -1} \
                                 left {x1 0 x2 1 y1 0 y2 1}] \
                    [dict create tr {} cur {x1 0 x2 1 y1 0 y2 1} left {x1 0 x2 1 y1 0 y2 1}]]
zwheel up ctrlshift 40 50
set top [lindex $::wviewer::undo_hist($Z) end]
set ::zp_view {}
check "ZP11 a strip the engine moved (a box zoom, a pan): the point holds its windows beside the model, the untouched strip's entry is empty" \
  [list [llength $top] [wviewer::dget [lindex $top 2 0] x1 {}] [wviewer::dget [lindex $top 2 0] x2 {}] \
        [dict exists [lindex $top 2 0] dataset] [lindex $top 2 1]] {3 0.2 0.4 0 {}}

check "ZP12 a window nobody knows: the door answers 0 and the burst word is new, no error" \
  [list [pcall {wviewer::zoom_step __nobody1917 up 0 1 1 x new}] [pcall {wviewer::zoom_burst __nobody1917}]] {0 new}
check "ZP12 a how-word that is neither: taken as a new step" \
  [list [pcall {wviewer::zoom_step $Z up 3 40 50 x sideways}] [lindex $::zp_log end end]] {1 new}

foreach p $zp_stubbed {
  rename wviewer::$p {}
  rename wviewer::__zp_$p wviewer::$p
}
dict unset ::wviewer::windows $Z
catch {unset ::wviewer::undo_hist($Z)}
catch {unset ::wviewer::redo_hist($Z)}
catch {unset ::wviewer::zoomstep($Z)}

# ============================================================================
# ZB* ZY* ZU* -- the real viewer (display arm)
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
  # every strip's window AS THE MODEL HOLDS IT: a blank end is an automatic one
  proc model {} {
    lmap G [lay] { lmap k {x1 x2 y1 y2} { wviewer::dget $G $k {} } }
  }
  proc xs {w} { lmap r $w { lrange $r 0 1 } }
  proc ys {w} { lmap r $w { lrange $r 2 3 } }
  proc depth {} { wviewer::history_depth $::tok }
  # every strip on one window THROUGH THE MODEL (fixed ranges); `auto` 1 leaves
  # every end blank instead (automatic ranges). No undo point either way.
  proc stage {{auto 0}} {
    set out {}
    foreach G [lay] {
      if {$auto} {
        foreach kk {x1 x2 y1 y2} { dict set G $kk {} }
      } else {
        foreach {kk vv} {x1 0 x2 1.0 y1 0.1 y2 2.6} { dict set G $kk $vv }
      }
      foreach {kk vv} {logx 0 logy 0} { dict set G $kk $vv }
      lappend out $G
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
  # an off-centre pixel INSIDE the plot box of strip gi
  proc inpix {gi} {
    lassign [box $gi] x1 y1 x2 y2
    return [list [expr {$x1 + int(($x2 - $x1) * 0.25)}] [expr {$y2 - int(($y2 - $y1) * 0.25)}]]
  }
  # the pixel left of the box at height py that the engine calls the Y margin
  proc ymargin_x {gi py} {
    lassign [box $gi] x1 y1 x2 y2 ux1 uy1 ux2 uy2
    for {set x [expr {$x1 - 2}]} {$x > $ux1} {incr x -1} {
      if {[pcall {xschem get graph_axis_at $gi $x $py}] eq {y}} { return $x }
    }
    return {}
  }
  proc near {a b tol} {
    if {![string is double -strict $a] || ![string is double -strict $b]} { return 0 }
    return [expr {abs($a - $b) <= $tol}]
  }
  proc span {w} { expr {[lindex $w 1] - [lindex $w 0]} }
  # are two `wins` answers the same windows, to nine digits (a window crosses
  # from the engine to the strip and back as decimal text)
  proc same_wins {a b} {
    if {[llength $a] != [llength $b]} { return 0 }
    foreach ra $a rb $b {
      foreach va $ra vb $rb {
        if {![string is double -strict $va] || ![string is double -strict $vb]} { return 0 }
        if {abs($va - $vb) > 1e-9 * (abs($va) + abs($vb)) + 1e-12} { return 0 }
      }
    }
    return 1
  }
  # the wheel: a Motion to the pixel first, then the chord
  proc wheel {mods dir px py} {
    set st [dict get {plain 0 shift 1 ctrl 4 cs 5 as 9} $mods]
    ev <Motion> -x $px -y $py
    ev [expr {$dir eq {up} ? {<ButtonPress-4>} : {<ButtonPress-5>}}] -x $px -y $py -state $st
    update
  }
  # a right-button box of 200 by 80 pixels from (px,py), up and to the right.
  # `press` is the state of the press, `mid` the modifiers held while it is
  # dragged, `rel` those held when the button comes up.
  proc b3box {px py rel {press 0} {mid 0}} {
    ev <Motion> -x $px -y $py -state 0
    ev <ButtonPress-3> -x $px -y $py -state $press
    ev <B3-Motion> -x [expr {$px + 60}] -y [expr {$py - 30}] -state [expr {1024 | $mid}]
    ev <B3-Motion> -x [expr {$px + 200}] -y [expr {$py - 80}] -state [expr {1024 | $mid}]
    ev <ButtonRelease-3> -x [expr {$px + 200}] -y [expr {$py - 80}] -state [expr {1024 | $rel}]
    ctx
    return [wins]
  }
  proc ordered {w} {
    foreach r $w {
      lassign $r a b c d
      if {!($a < $b) || !($c < $d)} { return 0 }
    }
    return 1
  }

  set ::z_bg {}
  set z_oldbg [interp bgerror {}]
  interp bgerror {} [list apply {{msg opts} { lappend ::z_bg $msg }}]

  # ---- does this display deliver Alt as Mod1 (state 8)? -----------------------
  toplevel .z1917alt
  wm geometry .z1917alt 80x60+0+0
  bind .z1917alt <Alt-ButtonPress-4> { set ::z_alt 1 }
  update
  set ::z_alt 0
  catch {event generate .z1917alt <ButtonPress-4> -x 5 -y 5 -state 8}
  update
  destroy .z1917alt
  set alt_ok $::z_alt
  if {!$alt_ok} {
    puts "skip: ZY1 ZU3 -- on this display Tk does not read modifier Mod1 (state 8) as Alt; the Alt-Shift-wheel rows cannot be driven"
  }

  set st [ase::state_load $statefile]
  dict set st rundir [file join $scratch run]
  set sstate [file join $scratch session.state]
  ase::state_save $sstate $st
  set tok [ase::session_key sky130_tests test_nfet_final ngspice_state1]
  set ::tok $tok
  ase::session_open $tok $sstate
  check "ZV0 wviewer::open returns 1" [pcall {wviewer::open $tok}] 1
  set vtop [wviewer::window_for $tok]
  set vdrw $vtop.drw
  set ::vdrw $vdrw
  if {![viewer_ready $vtop]} {
    check "ZV0 the viewer canvas mapped" 0 1
  } else {

  ctx
  pcall {xschem raw new z1917.raw dc vsweep 0 1.0 0.1}
  foreach v {a1 a2 b1} { pcall {xschem raw add $v "vsweep 1 +"} }
  wviewer::set_plot_mode single $tok
  wviewer::plot_signals $tok {a1}
  wviewer::add_graph $tok
  wviewer::set_target_strip 1 $tok
  wviewer::plot_signals $tok {a2}
  update
  check "ZV1 the fixture: two strips, one subwindow, every range automatic in the model" \
    [list [nstrips] [model]] {2 {{{} {} {} {}} {{} {} {} {}}}}

  # ==========================================================================
  # ZB -- a right-button box let go with Shift or Alt down (item 9)
  # ==========================================================================
  # what the engine is handed on a button-3 release, and on a motion with
  # button 3 down: the state word of every `xschem callback <canvas> 5 ...`
  # and `... 6 ...`
  set ::zb_rel {}
  set ::zb_mot {}
  set ::zb_prs {}
  proc zb_spy {cmd op} {
    if {[lindex $cmd 1] ne {callback}} { return }
    if {[lindex $cmd 3] == 5 && [lindex $cmd 7] == 3} {
      lappend ::zb_rel [lindex $cmd end]
    } elseif {[lindex $cmd 3] == 4 && [lindex $cmd 7] == 3} {
      lappend ::zb_prs [lindex $cmd end]
    } elseif {[lindex $cmd 3] == 6 && ([lindex $cmd end] & 1024)} {
      lappend ::zb_mot [lindex $cmd end]
    }
  }
  trace add execution xschem enter zb_spy

  stage
  lassign [inpix 1] bx by
  set wplain [b3box $bx $by 0]
  check "ZB0 the record of the press is gone once its release is handled" \
    [info exists ::wviewer::b3s0($vdrw)] 0
  check_true "ZB0 teeth: a plain box zooms X on both strips and Y on its own strip, smaller end first ($wplain)" \
    [expr {[ordered $wplain] && [lindex $wplain 0 0] > 0.05 && [lindex $wplain 0 1] < 0.95
           && [lrange [lindex $wplain 0] 0 1] eq [lrange [lindex $wplain 1] 0 1]
           && [lrange [lindex $wplain 0] 2 3] eq {0.1 2.6} && [lrange [lindex $wplain 1] 2 3] ne {0.1 2.6}}]
  foreach {tag rel} {Shift 1 Alt 8 Ctrl 4 Ctrl-Shift 5 Alt-Shift 9 Ctrl-Alt-Shift 13 Super 64 Super-Shift 65} {
    stage
    set ::zb_rel {}
    set w [b3box $bx $by $rel]
    check "ZB1 the box let go with $tag down: the windows of the plain box, on both strips" $w $wplain
    check "ZB1 ...$tag: the engine is handed that release with Shift, Alt and Super taken out and the button kept" \
      $::zb_rel [list [expr {(1024 | $rel) & ~73}]]
    # the user's next action: one Ctrl-Shift step in, then one out, at the box's corner
    tick [expr {$zgap * 4}]
    wheel cs up $bx $by
    set wz [wins]
    wheel cs down $bx $by
    check_true "ZB1 ...$tag: the next wheel step narrows X to 0.8 of the box and the step back gives the box again" \
      [expr {[near [span [lrange [lindex $wz 1] 0 1]] [expr {0.8 * [span [lrange [lindex $wplain 1] 0 1]]}] 1e-9]
             && [same_wins [wins] $wplain]}]
  }
  stage
  set ::zb_prs {}
  set ::zb_rel {}
  set w [b3box $bx $by 1 1 1]
  check "ZB2 Shift held from the press to the release: the box as drawn (the viewer has no reversed-axis gesture)" \
    $w $wplain
  # Shift with the right button is a chord of the engine's own on a PRESS, so
  # the press is not rewritten: only the release is
  check "ZB2 ...the engine is handed that PRESS with its Shift, as it came, and the release without it" \
    [list $::zb_prs $::zb_rel] [list 1 1024]
  foreach {tag m} {Alt 8 Alt-Shift 9 Super 64} {
    stage
    set ::zb_mot {}
    set w [b3box $bx $by $m 0 $m]
    check "ZB2 $tag pressed during the drag, the pointer moved with it down, and still down at the release: the box as drawn" \
      $w $wplain
    check "ZB2 ...$tag: the engine is handed the two motions without Alt and Super (Shift stays: it ends no box)" \
      $::zb_mot [lrepeat 2 [expr {(1024 | $m) & ~72}]]
  }
  check "ZB2 the two motion binds on the live canvas hand the motion to wviewer::btn3_motion and end in no break" \
    [list [bind $vdrw <Mod1-B3-Motion>] [bind $vdrw <Mod4-B3-Motion>]] \
    [list {wviewer::btn3_motion %W %T %x %y %s} {wviewer::btn3_motion %W %T %x %y %s}]

  # the box in the Y numbers (the engine's Y-only drag zoom) has the same swap
  stage
  set mx [ymargin_x 1 $by]
  if {$mx eq {}} {
    puts "skip: ZB3 -- the engine names no Y-margin pixel left of strip 1's plot box at y=$by"
  } else {
    set wym [b3box $mx $by 0]
    stage
    set wys [b3box $mx $by 1]
    check_true "ZB3 a right-button drag over the Y numbers, let go plain: a Y zoom of that strip alone ($wym)" \
      [expr {[ordered $wym] && [xs $wym] eq {{0 1.0} {0 1.0}} && [lrange [lindex $wym 1] 2 3] ne {0.1 2.6}}]
    check "ZB3 ...let go with Shift down: the same window, smaller end first" $wys $wym
  }

  # a press that carried Alt went to the canvas arms of the engine: its release
  # goes where the press went, with every bit
  stage
  set ::zb_rel {}
  set ::zb_mot {}
  set w [b3box $bx $by 8 8 8]
  check "ZB4 a box whose PRESS carried Alt: no zoom (as before), and the engine is handed the two motions and the release as they came" \
    [list [same_wins $w {{0 1.0 0.1 2.6} {0 1.0 0.1 2.6}}] $::zb_mot $::zb_rel] \
    [list 1 [lrepeat 2 [expr {1024 | 8}]] [list [expr {1024 | 8}]]]
  stage
  set ::zb_rel {}
  set ::zb_mot {}
  b3box $bx $by 65 64 64
  check "ZB4 a box whose PRESS carried Super: the motions and the release as they came" \
    [list $::zb_mot $::zb_rel] [list [lrepeat 2 [expr {1024 | 64}]] [list [expr {1024 | 65}]]]

  # control: the ENGINE's own arm, as a graph embedded in a schematic gets it
  # (no wviewer::btn3_filter in between), still reverses under Shift
  stage
  ctx
  ev <Motion> -x $bx -y $by -state 0
  xschem callback $vdrw 4 $bx $by 0 3 0 0
  xschem callback $vdrw 6 [expr {$bx + 200}] [expr {$by - 80}] 0 0 0 1024
  xschem callback $vdrw 5 [expr {$bx + 200}] [expr {$by - 80}] 0 3 0 1025
  update
  set weng [wins]
  check_true "ZB5 control: the engine handed a release with Shift itself writes the larger end first ($weng): the reversed-axis gesture is still the engine's" \
    [expr {[lindex $weng 1 0] > [lindex $weng 1 1] && [lindex $weng 1 2] > [lindex $weng 1 3]}]
  trace remove execution xschem enter zb_spy

  # a click with a modifier down posts no menu (the gate reads the state as it came)
  stage
  proc zb_menuspy {cmd op} { lappend ::zb_menu 1 }
  trace add execution wviewer::ctx_menu_post enter zb_menuspy
  set ::zb_menu {}
  ev <Motion> -x $bx -y $by -state 0
  ev <ButtonPress-3> -x $bx -y $by -state 0
  ev <ButtonRelease-3> -x $bx -y $by -state 1025
  set m_shift $::zb_menu
  ev <ButtonPress-3> -x $bx -y $by -state 0
  ev <ButtonRelease-3> -x $bx -y $by -state 1032
  set m_alt $::zb_menu
  trace remove execution wviewer::ctx_menu_post enter zb_menuspy
  check "ZB6 a right click let go with Shift or with Alt down still asks for no context menu, and zooms nothing" \
    [list $m_shift $m_alt [same_wins [wins] {{0 1.0 0.1 2.6} {0 1.0 0.1 2.6}}]] {{} {} 1}
  foreach p {axis_menu_unpost trace_menu_unpost strip_menu_unpost} { catch {wviewer::$p $tok} }

  # ==========================================================================
  # ZY -- one Y step is one strip's (item 10)
  # ==========================================================================
  set auto4 {{{} {} {} {}} {{} {} {} {}}}
  set auto4_3 {{{} {} {} {}} {{} {} {} {}} {{} {} {} {}}}
  proc zy_rows {tag m0 w0 m1 w1} {
    check "$tag teeth: both strips automatic before the step" $m0 $::auto4
    check "$tag strip 0 after one Y step on strip 1: still automatic on both axes in the model" \
      [lindex $m1 0] {{} {} {} {}}
    check "$tag strip 1: its X is still automatic in the model" [lrange [lindex $m1 1] 0 1] {{} {}}
    check_true "$tag strip 1: its Y is in the model, and it is the window the strip shows ([lrange [lindex $m1 1] 2 3])" \
      [expr {[near [lindex $m1 1 2] [lindex $w1 1 2] 1e-12] && [near [lindex $m1 1 3] [lindex $w1 1 3] 1e-12]}]
    check "$tag what strip 0 shows did not move, nor strip 1's X" \
      [list [lindex $w1 0] [lrange [lindex $w1 1] 0 1]] [list [lindex $w0 0] [lrange [lindex $w0 1] 0 1]]
    check_true "$tag strip 1's Y is 0.8 of what it showed" \
      [near [span [lrange [lindex $w1 1] 2 3]] [expr {0.8 * [span [lrange [lindex $w0 1] 2 3]]}] 1e-9]
  }
  if {$alt_ok} {
    stage 1
    set m0 [model]; set w0 [wins]
    lassign [inpix 1] px py
    tick [expr {$zgap * 4}]
    wheel as up $px $py
    zy_rows "ZY1 Alt-Shift-wheel in the plot," $m0 $w0 [model] [wins]
  }
  stage 1
  set m0 [model]; set w0 [wins]
  lassign [inpix 1] px py
  set mx [ymargin_x 1 $py]
  if {$mx eq {}} {
    puts "skip: ZY2 -- the engine names no Y-margin pixel left of strip 1's plot box at y=$py"
  } else {
    tick [expr {$zgap * 4}]
    wheel ctrl up $mx $py
    zy_rows "ZY2 Ctrl-wheel over the Y numbers," $m0 $w0 [model] [wins]
    # the user's next action: the same step again, and then one step back out
    tick [expr {$zgap * 4}]
    wheel ctrl up $mx $py
    set w2 [wins]; set m2 [model]
    check "ZY2 a second Y step: strip 0 automatic and unmoved still, strip 1's X automatic still" \
      [list [lindex $m2 0] [lrange [lindex $m2 1] 0 1] [lindex $w2 0]] [list {{} {} {} {}} {{} {}} [lindex $w0 0]]
  }

  # the Y pan (the plain wheel) writes Y alone too
  stage 1
  set m0 [model]; set w0 [wins]
  lassign [inpix 1] px py
  wheel plain up $px $py
  set m1 [model]; set w1 [wins]
  check "ZY5 one plain-wheel step (the Y pan) on strip 1 of two automatic strips: strip 0 automatic, strip 1's X automatic" \
    [list $m0 [lindex $m1 0] [lrange [lindex $m1 1] 0 1]] [list $auto4 {{} {} {} {}} {{} {}}]
  check_true "ZY5 ...strip 1's Y is in the model, moved up by a twentieth of what it showed, the same height" \
    [expr {[near [lindex $m1 1 2] [lindex $w1 1 2] 1e-12]
           && [near [expr {[lindex $w1 1 2] - [lindex $w0 1 2]}] [expr {0.05 * [span [lrange [lindex $w0 1] 2 3]]}] 1e-9]
           && [near [span [lrange [lindex $w1 1] 2 3]] [span [lrange [lindex $w0 1] 2 3]] 1e-9]}]
  check "ZY5 ...what strip 0 shows did not move, nor strip 1's X" \
    [list [lindex $w1 0] [lrange [lindex $w1 1] 0 1]] [list [lindex $w0 0] [lrange [lindex $w0 1] 0 1]]

  # (row ZY3, what a later result with a longer sweep shows after a Y step, is
  # in band ZN at the foot of this file: it loads its result as a run does)

  # a window the ENGINE moved on the other strip survives the Y step, twice
  stage 1
  lassign [inpix 0] qx qy
  set wbox [b3box $qx $qy 0]
  lassign [inpix 1] px py
  set mx [ymargin_x 1 $py]
  if {$mx ne {}} {
    tick [expr {$zgap * 4}]
    wheel ctrl up $mx $py
    set wa [wins]
    tick [expr {$zgap * 4}]
    wheel ctrl up $mx $py
    set wb2 [wins]
    check_true "ZY4 teeth: the box on strip 0 moved X on both strips and strip 0's Y, and the model held none of it ([lindex $wbox 0])" \
      [expr {[lindex $wbox 0 0] > 0.05 && [lrange [lindex $wbox 1] 0 1] eq [lrange [lindex $wbox 0] 0 1]}]
    check "ZY4 a box zoom on strip 0, then two Y steps on strip 1: strip 0 shows the box after each, and so does strip 1's X" \
      [list [lindex $wa 0] [lrange [lindex $wa 1] 0 1] [lindex $wb2 0] [lrange [lindex $wb2 1] 0 1]] \
      [list [lindex $wbox 0] [lrange [lindex $wbox 1] 0 1] [lindex $wbox 0] [lrange [lindex $wbox 1] 0 1]]
    check "ZY4 ...and strip 0 is still automatic in the model" [lindex [model] 0] {{} {} {} {}}
  } else {
    puts "skip: ZY4 -- the engine names no Y-margin pixel left of strip 1's plot box at y=$py"
  }

  # ==========================================================================
  # ZU -- a zoom step is an undo step and a log line (item 11)
  # ==========================================================================
  # the edit before the zooms: a third strip. `u` after a zoom must leave it.
  stage
  wviewer::clear_history $tok
  wviewer::add_graph $tok
  update
  stage
  lassign [inpix 1] px py
  set n0 [nstrips]
  set d0 [depth]
  set w0 [wins]
  check "ZU0 the fixture: three strips, one undo point (the strip added last), nothing to redo" \
    [list $n0 $d0] {3 {1 0}}

  set ::z_log {}
  proc z_logspy {cmd op} { lappend ::z_log [lindex $cmd 1] }
  trace add execution wviewer::log_action enter z_logspy

  # ---- one step, u, U ----
  tick [expr {$zgap * 4}]
  wheel cs up $px $py
  set w1 [wins]
  check_true "ZU1 teeth: one Ctrl-Shift step moved X" [expr {[xs $w1] ne [xs $w0]}]
  check "ZU1 one Ctrl-Shift-wheel step is one undo point" [depth] {2 0}
  pcall {wviewer::undo $tok}
  update
  check "ZU1 u after the step: the windows before it, the strip added before it still there, the point of that strip still to undo" \
    [list [nstrips] [same_wins [wins] $w0] [depth]] [list $n0 1 {1 1}]
  pcall {wviewer::redo $tok}
  update
  check "ZU1 U: the zoom again" [list [nstrips] [same_wins [wins] $w1] [depth]] [list $n0 1 {2 0}]

  # ---- a burst is one step ----
  stage
  wviewer::clear_history $tok
  tick [expr {$zgap * 4}]
  wheel cs up $px $py
  tick 60
  wheel cs up $px $py
  tick 60
  wheel cs up $px $py
  set w3 [wins]
  check_true "ZU2 teeth: three steps in narrowed X to 0.512 of the window" \
    [near [span [lrange [lindex $w3 1] 0 1]] 0.512 1e-9]
  check "ZU2 three wheel steps 60 ms apart: one undo point" [depth] {1 0}
  pcall {wviewer::undo $tok}
  update
  check "ZU2 u takes the whole burst back" [list [same_wins [wins] $w0] [depth]] {1 {0 1}}
  # the user's next action: a new zoom after the undo drops the redo side
  tick 10
  wheel cs up $px $py
  check "ZU2 a step right after u (inside the gap of the burst that was undone): a point of its own, nothing left to redo" \
    [list [same_wins [wins] $w1] [depth]] {1 {1 0}}

  # u and then U inside the gap: the burst ended at u, so the step after U is
  # a step of its own although the point U put back is again the newest
  stage
  wviewer::clear_history $tok
  tick [expr {$zgap * 4}]
  wheel cs up $px $py
  tick 10
  pcall {wviewer::undo $tok}
  pcall {wviewer::redo $tok}
  update
  tick 10
  wheel cs up $px $py
  check "ZU2 a step, u, U and a step, all inside the gap: two undo points (u and U end a burst)" [depth] {2 0}

  # ---- steps with a rest between them are steps of their own ----
  stage
  wviewer::clear_history $tok
  tick [expr {$zgap * 4}]
  wheel cs up $px $py
  set wa [wins]
  tick [expr {$zgap + 100}]
  wheel cs up $px $py
  check "ZU3 two steps with a rest longer than the gap between them: two undo points" [depth] {2 0}
  pcall {wviewer::undo $tok}
  update
  check "ZU3 u takes back the second alone" [list [same_wins [wins] $wa] [depth]] {1 {1 1}}

  # ---- the Y chord and Ctrl-wheel are steps too, and u gives automatic back ----
  stage 1
  wviewer::clear_history $tok
  set wauto [wins]
  lassign [inpix 1] ax ay
  if {$alt_ok} {
    tick [expr {$zgap * 4}]
    wheel as up $ax $ay
    check "ZU4 one Alt-Shift-wheel step on an automatic strip: one undo point, the Y in the model" \
      [list [depth] [expr {[lindex [model] 1 2] ne {}}]] {{1 0} 1}
    pcall {wviewer::undo $tok}
    update
    check "ZU4 u: the strip shows what it showed and its Y is automatic again in the model" \
      [list [same_wins [wins] $wauto] [model]] [list 1 $auto4_3]
  }
  tick [expr {$zgap * 4}]
  wheel ctrl up $ax $ay
  set wc [wins]
  check_true "ZU5 teeth: Ctrl-wheel in the plot zoomed both axes of strip 1" \
    [expr {[lrange [lindex $wc 1] 0 1] ne [lrange [lindex $wauto 1] 0 1] && [lrange [lindex $wc 1] 2 3] ne [lrange [lindex $wauto 1] 2 3]}]
  pcall {wviewer::undo $tok}
  update
  check "ZU5 Ctrl-wheel in the plot, then u: every strip shows what it showed, and every range is automatic again" \
    [list [same_wins [wins] $wauto] [model]] [list 1 $auto4_3]

  # ---- a window the engine alone knew comes back with u ----
  stage 1
  wviewer::clear_history $tok
  lassign [inpix 1] ax ay
  set wbox [b3box $ax $ay 0]
  tick [expr {$zgap * 4}]
  wheel cs up $ax $ay
  set wz [wins]
  check_true "ZU6 teeth: the box moved X, the wheel step after it moved X again" \
    [expr {[xs $wbox] ne [xs $wauto] && [xs $wz] ne [xs $wbox]}]
  pcall {wviewer::undo $tok}
  update
  check "ZU6 a box zoom, a wheel step, u: the box's windows are back (the point holds what the engine alone knew), the model automatic" \
    [list [same_wins [wins] $wbox] [model]] [list 1 $auto4_3]

  # ---- what the engine alone holds of a strip is in the point ----
  # a trace made bold by a click lives in the rect until the next fold; the
  # point folds first, as every undo point does, so u gives the bold trace back
  stage
  wviewer::clear_history $tok
  lassign [inpix 1] ax ay
  ctx
  # the viewer's buffer is read-only: the write goes through its own door
  pcall {wviewer::with_edit $tok { xschem setprop rect 2 1 hilight_wave 0 }}
  ctx
  set bold0 [list [pcall {xschem getprop rect 2 1 hilight_wave}] [wviewer::dget [lindex [lay] 1] hilight_wave {}]]
  tick [expr {$zgap * 4}]
  wheel cs up $ax $ay
  pcall {wviewer::undo $tok}
  update
  ctx
  check "ZU6 a trace made bold in the strip (teeth: the rect holds it, the model does not yet), a wheel step, u: the trace is still bold" \
    [list $bold0 [pcall {xschem getprop rect 2 1 hilight_wave}]] {{0 {}} 0}

  # ---- the log, and its replay ----
  stage
  wviewer::clear_history $tok
  lassign [inpix 1] px py
  set ::z_log {}
  tick [expr {$zgap * 4}]
  wheel cs up $px $py
  tick 40
  wheel cs up $px $py
  tick [expr {$zgap * 2}]
  wheel ctrl down $px $py
  tick [expr {$zgap * 2}]
  pcall {wviewer::graph_zoom $tok in 1 $px $py}
  update
  set wrun [wins]
  set drun [depth]
  set lines $::z_log
  check "ZU7 four zoom steps (two of one burst, a Ctrl-wheel, a zoom key): four lines, each the door's call with the step word" \
    $lines [list [list wviewer::zoom_step $tok up 1 $px $py x new] \
                 [list wviewer::zoom_step $tok up 1 $px $py x join] \
                 [list wviewer::zoom_step $tok down 1 $px $py {} new] \
                 [list wviewer::zoom_step $tok in 1 $px $py {} new]]
  check "ZU7 ...and three undo points" $drun {3 0}
  stage
  wviewer::clear_history $tok
  set rerr {}
  foreach l $lines { if {[catch {uplevel #0 $l} e]} { lappend rerr $e } }
  update
  check "ZU8 the logged lines run again from the same start, all in one instant: the same windows and the same undo points" \
    [list $rerr [same_wins [wins] $wrun] [depth]] [list {} 1 $drun]
  pcall {wviewer::undo $tok}
  pcall {wviewer::undo $tok}
  update
  check_true "ZU8 ...two u after the replay: the window after the burst of two (X at 0.64), as two u after the run would give" \
    [near [span [lrange [lindex [wins] 1] 0 1]] 0.64 1e-9]

  # ---- controls: what is NOT a step ----
  stage
  wviewer::clear_history $tok
  set ::z_log {}
  tick [expr {$zgap * 4}]
  wheel plain up $px $py
  wheel shift up $px $py
  ## issue 2207 turned this row: it held "and write no line". A pan is still
  ## no step of the undo; since that issue each pan that moves a window writes
  ## ONE line of its own (the Y pan `wviewer::apply_range ... pan`, the X pan
  ## `wviewer::pan_x`), and no line of a zoom
  check "ZU9 control: the plain wheel and Shift-wheel (the pans) take no undo point; each writes its own one line (issue 2207), none of them a zoom's" \
    [list [depth] [lmap l $::z_log {list [lindex $l 0] [lindex $l end]}]] {{0 0} {{wviewer::apply_range pan} {wviewer::pan_x 1}}}
  trace remove execution wviewer::log_action enter z_logspy

  # ==========================================================================
  # ZN -- what the NEXT RUN shows (rows ZN0, ZY3, ZX1 to ZX6)
  # ==========================================================================
  # An automatic Y that a gesture on another axis turned into a fixed range
  # shows nothing wrong until the next result arrives: the strip then stands in
  # the Y window of the run before it. So these rows load a next result, and
  # they load it as a run does: the result FILE is written again and handed to
  # wviewer::attach_raw, which tells new data from the same data again and
  # carries the view by that. A row says which of the two the load was.
  set ::zrawf [file join $scratch run z1917run.raw]
  file mkdir [file dirname $::zrawf]
  set ::zrun 0
  proc zsame {} {
    set rec [pcall {wviewer::attach_record $::tok}]
    if {[catch {dict get $rec same} s]} { return "NO RECORD OF THE ATTACH: $rec" }
    return $s
  }
  # one run: a dc sweep 0..top in 11 points, every signal gain * (sweep + 1).
  # NEW DATA to the viewer on a machine of any speed: wviewer::attach_stamp
  # reads the file's time and size, and every run's file is given a time of
  # its own. Answers {attach_raw's answer, that attach's own verdict "the same
  # data"}: {1 0} is a load that read new data.
  proc realrun {top {gain 1.0}} {
    incr ::zrun
    set n 11
    set b "Title: z1917 run $::zrun\nDate: Sat Dec  5 12:00:00 2026\nPlotname: DC transfer characteristic\nFlags: real\n"
    append b "No. Variables: 4\nNo. Points: $n\nVariables:\n\t0\tv-sweep\tvoltage\n\t1\ta1\tvoltage\n\t2\ta2\tvoltage\n\t3\tb1\tvoltage\nValues:\n"
    for {set i 0} {$i < $n} {incr i} {
      set x [expr {$i * $top / ($n - 1.0)}]
      set v [expr {$gain * ($x + 1.0)}]
      append b "$i\t$x\n\t$v\n\t$v\n\t$v\n\n"
    }
    set f [open $::zrawf w]; puts -nonewline $f $b; close $f
    file mtime $::zrawf [expr {1700000000 + 100 * $::zrun}]
    set r [pcall {wviewer::attach_raw $::tok $::zrawf dc}]
    update
    ctx
    return [list $r [zsame]]
  }
  # the load a plot sent from the schematic makes after that run: the same
  # file, not written again. {1 1} is a load that found the same data.
  proc sameload {} {
    set r [pcall {wviewer::attach_raw $::tok $::zrawf dc}]
    update
    ctx
    return [list $r [zsame]]
  }
  # the smallest and the largest sample of a run's wave inside the X window
  # x1..x2, from the numbers realrun wrote
  proc inwin {top gain x1 x2} {
    set lo {}; set hi {}
    for {set i 0} {$i < 11} {incr i} {
      set x [expr {$i * $top / 10.0}]
      if {$x < $x1 || $x > $x2} { continue }
      set v [expr {$gain * ($x + 1.0)}]
      if {$lo eq {} || $v < $lo} { set lo $v }
      if {$hi eq {} || $v > $hi} { set hi $v }
    }
    return [list $lo $hi]
  }
  # does a strip (`row`: the x1 x2 y1 y2 it shows) show the WHOLE of that run's
  # wave inside its X window: the Y window holds the smallest and the largest
  # sample there, and is not more than twice their distance high
  proc whole {row top gain} {
    lassign $row x1 x2 y1 y2
    foreach v $row { if {![string is double -strict $v]} { return 0 } }
    lassign [inwin $top $gain $x1 $x2] lo hi
    if {$lo eq {} || !($hi > $lo)} { return 0 }
    return [expr {$y1 <= $lo + 1e-9 && $y2 >= $hi - 1e-9 && ($y2 - $y1) <= 2.0 * ($hi - $lo) + 1e-9}]
  }
  proc ymodel {} { lmap r_ [model] { lrange $r_ 2 3 } }
  set yauto {{{} {}} {{} {}}}

  set r0 [realrun 1.0]
  wviewer::set_graphs $tok {}
  wviewer::regenerate $tok
  wviewer::plot_signals $tok {a1}
  wviewer::add_graph $tok
  wviewer::set_target_strip 1 $tok
  wviewer::plot_signals $tok {a2}
  update
  stage 1
  wviewer::clear_history $tok
  check "ZN0 the fixture on a result FILE: read as new data, two strips, every range automatic, both showing the sweep 0 to 1 and the wave 1 to 2" \
    [list $r0 [nstrips] [model] [same_wins [wins] {{0 1 1 2} {0 1 1 2}}]] [list {1 0} 2 $auto4 1]
  # the first run again, every range automatic, nothing to undo
  proc fresh {} { realrun 1.0; stage 1; wviewer::clear_history $::tok }

  # ---- a Y step, then the next run (item 10) ----
  fresh
  lassign [inpix 1] px py
  set mx [ymargin_x 1 $py]
  if {$mx ne {}} {
    tick [expr {$zgap * 4}]
    wheel ctrl up $mx $py
    set wy [wins]
    set r [realrun 2.0]
    set wl [wins]
    check "ZY3 one Y step on strip 1, then the next run with a sweep to 2 (read as new data): both strips show the whole sweep (X was nobody's to fix), strip 1 keeps the Y it was zoomed to, strip 0 shows the whole of the new wave" \
      [list $r [lmap r_ [xs $wl] { list [near [lindex $r_ 0] 0 1e-9] [near [lindex $r_ 1] 2.0 1e-9] }] \
            [lrange [lindex $wl 1] 2 3] [whole [lindex $wl 0] 2.0 1.0]] \
      [list {1 0} {{1 1} {1 1}} [lrange [lindex $wy 1] 2 3] 1]
  } else {
    puts "skip: ZY3 -- the engine names no Y-margin pixel left of strip 1's plot box at y=$py"
  }

  # ---- an X zoom step leaves an automatic Y automatic ----
  fresh
  lassign [inpix 1] px py
  set m0 [model]; set w0 [wins]
  tick [expr {$zgap * 4}]
  wheel cs up $px $py
  set m1 [model]; set w1 [wins]
  check_true "ZX1 teeth: two automatic strips, and one Ctrl-Shift-wheel step narrowed the X both show to 0.8 and wrote it into the model of both" \
    [expr {$m0 eq $auto4 && [near [span [lindex [xs $w1] 0]] 0.8 1e-9] && [near [span [lindex [xs $w1] 1]] 0.8 1e-9]
           && [near [lindex $m1 0 0] [lindex $w1 0 0] 1e-12] && [near [lindex $m1 1 1] [lindex $w1 1 1] 1e-12]}]
  check "ZX1 one X zoom step: the Y of both strips is still automatic in the model" [ymodel] $yauto
  check "ZX1 ...and the Y both strips show did not move" [ys $w1] [ys $w0]
  # the user's next action, one: a plot sent from the schematic. Nothing moves:
  # Y is not fitted again over the narrower X window
  lassign [inwin 1.0 1.0 [lindex $w1 0 0] [lindex $w1 0 1]] lo hi
  set r [sameload]
  check "ZX1 a Direct Plot's load after the step (the same data): every strip shows what it showed, Y is not fitted to the narrower X (teeth: the wave inside it runs from $lo to $hi only)" \
    [list $r [same_wins [wins] $w1] [expr {$lo > [lindex $w1 0 2] + 0.01 && $hi < [lindex $w1 0 3] - 0.01}]] {{1 1} 1 1}
  tick [expr {$zgap * 4}]
  wheel cs up $px $py
  set w2 [wins]
  set r [sameload]
  check "ZX1 a second X step and that load again: X narrower still (teeth), Y as shown still and automatic still" \
    [list $r [near [span [lindex [xs $w2] 1]] 0.64 1e-9] [ys $w2] [same_wins [wins] $w2] [ymodel]] \
    [list {1 1} 1 [ys $w0] 1 $yauto]
  # ...two: the next run, every signal twice as high. A strip left on the old
  # Y window (1 to 2) would show nothing of it
  set r [realrun 1.0 2.0]
  set wn [wins]
  check "ZX1 the next run, every signal twice as high (read as new data): both strips keep the X they were zoomed to and show the whole of the new wave inside it" \
    [list $r [same_wins [xs $wn] [xs $w2]] [whole [lindex $wn 0] 1.0 2.0] [whole [lindex $wn 1] 1.0 2.0]] {{1 0} 1 1 1}
  check "ZX1 ...and Y is automatic still" [ymodel] $yauto

  # ---- the X pan ----
  fresh
  lassign [inpix 1] px py
  set w0 [wins]
  wheel shift up $px $py
  set m1 [model]; set w1 [wins]
  check "ZX2 one Shift-wheel step (the X pan) on two automatic strips: X moved by a twentieth on both and is in the model, the Y of both is automatic still and shows what it showed" \
    [list [lmap r_ [xs $w1] { list [near [lindex $r_ 0] 0.05 1e-9] [near [lindex $r_ 1] 1.05 1e-9] }] \
          [expr {[lindex $m1 0 0] ne {} && [lindex $m1 1 0] ne {}}] [ymodel] [ys $w1]] \
    [list {{1 1} {1 1}} 1 $yauto [ys $w0]]
  set r [sameload]
  set ws [wins]
  set r2 [realrun 1.0 2.0]
  set wn [wins]
  check "ZX2 a Direct Plot's load after the pan: nothing moves. Then the next run with signals twice as high: the panned X stays and both strips show the whole of the new wave" \
    [list $r [same_wins $ws $w1] $r2 [same_wins [xs $wn] [xs $w1]] [whole [lindex $wn 0] 1.0 2.0] [whole [lindex $wn 1] 1.0 2.0]] \
    {{1 1} 1 {1 0} 1 1 1}

  # ---- the both-axes zoom: Y is the pointed strip's alone ----
  fresh
  lassign [inpix 1] px py
  set w0 [wins]
  tick [expr {$zgap * 4}]
  wheel ctrl up $px $py
  set m1 [model]; set w1 [wins]
  check "ZX3 one Ctrl-wheel step in the plot of strip 1 (X on both strips, Y on strip 1): strip 1's Y is in the model and moved (its own gesture), strip 0's Y is automatic still and shows what it showed" \
    [list [expr {[lindex $m1 1 2] ne {} && [lindex $m1 1 3] ne {}}] [expr {[lindex [ys $w1] 1] ne [lindex [ys $w0] 1]}] \
          [lrange [lindex $m1 0] 2 3] [lindex [ys $w1] 0]] \
    [list 1 1 {{} {}} [lindex [ys $w0] 0]]
  pcall {wviewer::undo $tok}
  update
  set wu [wins]; set mu [model]
  pcall {wviewer::redo $tok}
  update
  check "ZX3 u gives every range back as automatic, and U the step again: the windows of the step, strip 0's Y automatic still" \
    [list [same_wins $wu $w0] $mu [same_wins [wins] $w1] [lrange [lindex [model] 0] 2 3]] [list 1 $auto4 1 {{} {}}]
  set r [realrun 1.0 2.0]
  set wn [wins]
  check "ZX3 the next run with signals twice as high: strip 0 shows the whole of the new wave, strip 1 keeps the Y it was zoomed to" \
    [list $r [whole [lindex $wn 0] 1.0 2.0] [same_wins [list [lindex [ys $wn] 1]] [list [lindex [ys $w1] 1]]]] {{1 0} 1 1}

  # ---- control: a Y that was fixed before the step is fixed after it ----
  realrun 1.0
  stage
  wviewer::clear_history $tok
  lassign [inpix 1] px py
  tick [expr {$zgap * 4}]
  wheel cs up $px $py
  set ym [ymodel]
  set r [realrun 1.0 2.0]
  check "ZX5 control: a Y that was a fixed range before the X step (0.1 to 2.6 in the model) is that range after it, and after the next run" \
    [list $ym $r [ys [wins]]] {{{0.1 2.6} {0.1 2.6}} {1 0} {{0.1 2.6} {0.1 2.6}}}

  # ---- a Y the user dragged is still known as moved after an X step ----
  fresh
  lassign [inpix 1] px py
  set mx [ymargin_x 1 $py]
  if {$mx ne {}} {
    set wd [b3box $mx $py 0]
    tick [expr {$zgap * 4}]
    wheel cs up $px $py
    set w1 [wins]
    set ym [ymodel]
    set r [realrun 1.0 2.0]
    set wn [wins]
    check_true "ZX6 teeth: the right-button drag over the Y numbers of strip 1 moved its Y in the engine alone ([lindex [ys $wd] 1]), and the X step after it kept that Y on screen and wrote no Y into the model" \
      [expr {![same_wins [list [lindex [ys $wd] 1]] {{1 2}}] && [lindex [ys $w1] 1] eq [lindex [ys $wd] 1] && $ym eq $yauto}]
    check "ZX6 a Y the user dragged, an X step, the next run with signals twice as high: the dragged Y stays (it is still known as moved), strip 0 shows the whole of the new wave" \
      [list $r [same_wins [list [lindex [ys $wn] 1]] [list [lindex [ys $wd] 1]]] [whole [lindex $wn 0] 1.0 2.0]] {{1 0} 1 1}
  } else {
    puts "skip: ZX6 -- the engine names no Y-margin pixel left of strip 1's plot box at y=$py"
  }
  realrun 1.0
  stage
  wviewer::clear_history $tok
  lassign [inpix 1] px py

  # ---- a burst does not reach across a tab switch (the repairs after the
  # review pass): the point of a burst is in the history of the tab it was
  # made in
  tick [expr {$zgap * 4}]
  wheel cs up $px $py
  set d1 [depth]
  set zt1 [pcall {wviewer::tab_id $tok}]
  set zt2 [pcall {wviewer::new_tab $tok}]
  update
  ctx
  pcall {wviewer::select_tab $zt1 $tok}
  update
  ctx
  tick 60
  wheel cs up $px $py
  check "ZU12 a wheel step, another tab and back, a second step 60 ms after the first: two undo points (a tab switch ends a burst)" \
    [list [expr {$zt2 ne {} && $zt2 ne $zt1}] $d1 [depth]] {1 {1 0} {2 0}}
  pcall {wviewer::close_tab $zt2 $tok}
  update
  ctx
  wviewer::clear_history $tok

  # ---- the records go with the window ----
  tick [expr {$zgap * 4}]
  wheel cs up $px $py
  ev <ButtonPress-3> -x $px -y $py -state 0
  set had [list [info exists ::wviewer::zoomstep($tok)] [info exists ::wviewer::b3s0($vdrw)]]
  check "ZU10 no background error in the whole run" $::z_bg {}
  interp bgerror {} $z_oldbg
  catch {wviewer::close $tok}
  update
  check "ZU11 the burst's record and the record of a waiting right-button press: there before the viewer closes (teeth), gone with it" \
    [list $had [info exists ::wviewer::zoomstep($tok)] [info exists ::wviewer::b3s0($vdrw)]] {{1 1} 0 0}
  }
} else {
  puts "skip: ZB* ZY* ZU* ZN* ZX* -- the real viewer needs a display (rows ZV0, ZV1, ZB0 to ZB6, ZY1 to ZY5, ZU0 to ZU12, ZN0 and ZX1 to ZX6 did not run on this arm)"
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
