# issue 1971 -- the Waveform Viewer: five answers of the user of the evening of
# 2026-12-07 (the seventh round of the batch of issue 1915, item V).
#
#   tests/headless/run_suites.sh [--nogui] test_wave_axis_undo_and_follow_1971
#
#   "The menu's choice is an undo step too."            (Linear/Log of the axis menu)
#   "A word in the status line at a press that shows nothing. The count of
#    presses stays as it is."                           (`u` and `U`)
#   "The strip drops its unit when a trace of another unit lands on it. As
#    after a plot."                                     (a drag, a move, a paste)
#   "Only a Y range you typed comes back. A stored window is left out, so the
#    curves stay fitted."                               (`u` of a run's step)
#   "A strip the run does not fill takes the axis of the analysis in view.
#    Unless you had set its kind yourself."
#
#   DU  both arms: a trace that lands on a strip holding traces of another
#       unit, on the model (wviewer::move_trace_in_graphs, wviewer::land_born,
#       wviewer::paste_traces_in_graphs); the older rules as a log gives them.
#   YT  both arms: the mark of a typed Y range (wviewer::ytyped_mark,
#       wviewer::ytyped_is) and the step of a run (wviewer::replace_step_kind).
#   FO  both arms: the strips a run's plot did not fill (wviewer::strips_follow).
#   SN  both arms: the sentence and the status line's text (wviewer::step_word,
#       wviewer::status_noted, wviewer::seen_same).
#   AM  display: Linear/Log chosen in the axis menu, `u` and `U` as keys.
#   SL  display: the status line after a press that shows nothing, after one
#       that shows something, after the pointer moves, after the next edit.
#   UD  display: a trace dragged and a trace pasted onto a strip of another
#       unit: what the strips show, `u` and `U`; the trace dragged back (UD5).
#   YD  display: a zoomed Y a fold stored, then a run's plot and `u`; a typed Y.
#   FD  display: wviewer::run_follow on the real viewer; the door that calls it.
#   WK  display: `u` until nothing changes and `U` until nothing changes over
#       the axis menu, a typed range and a drag: the hand list.
#
# THIS SUITE IS A FILE: a command of the viewer without the word kind2 is one
# read from a file here and runs the older way (wviewer::born_rule).
#
# NO ROW WAITS: a key is sent only after Tk says the plot holds the keyboard
# (key_focus), and every "run" is a result file written before it is read.
set ::autosave_backup 0

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {script} {
  if {[catch {uplevel 1 $script} r]} { return "ERR:$r" }
  return $r
}

set no_recent_files 1
set here    [file normalize [file dirname [info script]]]
set repo    [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch wvundo1971]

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
check "AA0 the arm that ran is the arm that was asked for (arm=$::arm wanted-x=$::want_x have-x=$::have_x)" \
  [expr {$::want_x && !$::have_x ? {DISPLAY ARM ASKED, XSCHEM CAME UP WITHOUT ONE} : {ok}}] ok

if {[catch {

proc T {nm} { dict create expr $nm name $nm vec $nm color 4 }
proc S {args} { dict merge {traces {} logx 0 logy 0 x1 {} x2 {} y1 {} y2 {}} $args }
proc kv {g} { lmap k {logx logy x1 x2 y1 y2 yunit} { wviewer::dget $g $k - } }
proc kvs {gs} { if {[string match ERR:* $gs]} { return $gs } ; lmap g $gs { kv $g } }
proc names {gs} { lmap g $gs { lmap t [wviewer::dget $g traces {}] { dict get $t expr } } }
proc yu {gs} { if {[string match ERR:* $gs]} { return $gs } ; lmap g $gs { wviewer::dget $g yunit - } }

# ============================================================================
# TK: a trace that lands on an empty strip, on the model

set bode  [S traces [list [T a] [T b]] logx 1 x1 3 x2 6 y1 -1 y2 5 yunit dB]
set phase [S traces [list [T p]] logx 1 x1 3 x2 6 y1 -180 y2 0 yunit deg]
set mixed [S traces [list [T {ph(q)}] [T m]] logx 1 x1 3 x2 6]
set volts [S traces [list [T v1]] x1 0 x2 1 y1 0 y2 2]
set amps  [S traces [list [T {i(v1)}]] x1 0 x2 1 y1 0 y2 1e-3]
set digi  [S traces [list [T d0]] digital 1]
proc dgk {d k} { if {[catch {dict get $d $k} r]} { return $d } ; return $r }
proc land {gs from ti to kind} {
  pcall {wviewer::move_trace_in_graphs $gs $from $ti $to [wviewer::land_born $kind [lindex $gs $to]]}
}
# ============================================================================
# DU: a trace of another unit lands on a strip that holds traces
# ============================================================================
set r [land [list $phase $bode] 0 0 1 2]
check "DU1 the card: a phase trace (its strip reads in deg) moved onto the strip in dB that holds two traces, under the rule of the drag: the strip drops its unit and keeps its ticks and its windows (before: it read in dB)" \
  [list [names $r] [kvs $r]] {{{} {a b p}} {{1 0 3 6 -180 0 -} {1 0 3 6 -1 5 -}}}
set r [land [list $bode $phase] 0 1 1 2]
check "DU2 ...the other way round: a dB trace moved onto the strip that holds a phase trace: that strip drops deg; the strip it leaves keeps dB (it still holds a trace)" \
  [list [names $r] [yu $r]] {{a {p b}} {dB -}}
set r [land [list $bode [dict replace $bode traces [list [T c]]]] 0 1 1 2]
check "DU3 a trace moved onto a strip of ITS OWN unit: the unit stays" [yu $r] {dB dB}
check "DU4 a trace of a strip of mixed traces (that strip has no unit): its own unit decides: a phase trace onto the deg strip leaves deg, the other trace of that strip drops it" \
  [list [yu [land [list $mixed $phase] 0 0 1 2]] [yu [land [list $mixed $phase] 0 1 1 2]]] {{- deg} {- -}}
check "DU5 strips without a unit (volts, amperes, a digital trace): nothing to drop, the strip a trace lands on keeps its ticks and windows" \
  [list [kvs [land [list $amps $volts] 0 0 1 2]] [kvs [land [list $volts $digi] 0 0 1 2]]] \
  {{{0 0 0 1 0 1e-3 -} {0 0 0 1 0 2 -}} {{0 0 0 1 0 2 -} {0 0 {} {} {} {} -}}}
check "DU6 a volt trace onto the strip in dB: the strip drops dB (a mixed strip has no single unit, as after a plot: wviewer::axis_apply)" \
  [yu [land [list $volts $bode] 0 0 1 2]] {- -}
check "DU7 A LOG WRITTEN BEFORE: the command without the word, read from a file (rule 0), and with the word kind (rule 1) leave the unit of the strip as it was" \
  [list [yu [land [list $phase $bode] 0 0 1 0]] [yu [land [list $phase $bode] 0 0 1 1]]] {{- dB} {- dB}}
set r [pcall {wviewer::move_traces_in_graphs [list $bode $phase [S x1 0 x2 9 y1 0 y2 9]] {{0 0} {1 0}} 2 2}]
check "DU8 several traces moved together onto an empty strip nobody set: the strip takes the unit of the first (dB) and drops it when the second, of another unit, lands" \
  [list [names $r] [yu $r]] {{b {} {a p}} {dB - -}}
proc pst {D kinds} { kv [lindex [pcall {wviewer::paste_traces_in_graphs [list $::bode $D] [list [list [T a]]] {1} {{{}}} $kinds}] 1] }
check "DU9 a paste: a trace copied from the dB strip and pasted onto the strip that holds a phase trace: that strip drops deg and keeps its ticks and windows (before: it read in deg)" \
  [pst $phase {{logx 1 yunit dB}}] {1 0 3 6 -180 0 -}
check "DU10 ...a paste onto a strip of the same unit keeps it; the line of a log written before issue 1945 (no kinds) pastes as it did: the unit stays" \
  [list [pst $bode {{logx 1 yunit dB}}] [pst $phase {}]] {{1 0 3 6 -1 5 dB} {1 0 3 6 -180 0 deg}}

# ============================================================================
# YT: only a Y range the user typed comes back with the step of a run
# ============================================================================
set tran [S traces [list [T out] [T minus]] auto 1 own 1]
set now  [dict replace $tran logx 1]
set sto  [dict replace $tran x1 0 x2 1e-7 y1 0.9 y2 0.92]
set typ  [pcall {wviewer::ytyped_mark [dict replace $tran y1 1 y2 100]}]
proc rs {A B} { kv [lindex [lindex [pcall {wviewer::replace_step_kind [list [list $A] 0 {} replace] [list $B] ac}] 0] 0] }
check "YT1 the mark: a strip whose Y the user typed holds the two ends typed; made automatic again it holds none; a range stored since (other numbers) is not the typed one; the typed numbers in another spelling (a fold writes the window the strip shows) are" \
  [list [dgk $typ ytyped] [pcall {wviewer::ytyped_is $typ}] [dict exists [pcall {wviewer::ytyped_mark [dict replace $typ y1 {} y2 {}]}] ytyped] \
        [pcall {wviewer::ytyped_is [dict replace $typ y1 0.9 y2 0.92]}] [pcall {wviewer::ytyped_is $sto}] \
        [pcall {wviewer::ytyped_is [dict replace $typ y1 1.0 y2 1e2]}]] {{1 100} 1 0 0 0 1}
check "YT2 the card: the step of a run whose strip STORED the Y window it showed (Add Graph, Delete Empty Strips: nobody typed it), the same traces on screen fitted: u leaves the Y automatic, so the curves stay fitted (before: 0.9 .. 0.92 came back under them)" \
  [rs $sto $now] {1 0 {} {} {} {} -}
check "YT3 ...a Y range the user TYPED comes back with that step, as before" \
  [rs $typ $now] {1 0 {} {} 1 100 -}
check "YT4 ...a strip of the step that comes back with OTHER traces than the strip on screen: its stored Y is left out (fitted), its typed Y comes back" \
  [list [rs $sto [dict replace $now traces [list [T out]]]] [rs $typ [dict replace $now traces [list [T out]]]]] \
  {{1 0 {} {} {} {} -} {1 0 {} {} 1 100 -}}
check "YT5 a step that is not a run's (no mark of wviewer::owned_clear) comes back as it is, its stored Y included" \
  [kv [lindex [lindex [pcall {wviewer::replace_step_kind [list [list $sto] 0] [list $now] ac}] 0] 0]] {0 0 0 1e-7 0.9 0.92 -}

# ============================================================================
# FO: a strip the run does not fill takes the axis of the analysis in view
# ============================================================================
proc fo {gs filled st} {
  set r [pcall {wviewer::strips_follow $gs $filled $st}]
  if {[string match ERR:* $r]} { return $r }
  list [lmap g [lindex $r 0] { list [wviewer::dget $g logx -] [wviewer::dget $g x1 -] [wviewer::dget $g x2 -] [wviewer::dget $g xkindby -] }] [lindex $r 1]
}
set run1 [S traces [list [T out] [T minus]] logx 1 x1 0 x2 12 auto 1 own 1]
set calc [S traces [list [T {out 2 *}]] x1 1 x2 1e12 y1 0 y2 3]
## (item V of the tenth round, issue 2084: the row said "its Y stays" and held
## `0 3`. The Y window was one the strip STORED and nobody typed, over the
## analysis before; the user's answer of 2026-12-08 gives the Y window of a
## zoom up with its X where a strip follows, and keeps a Y range that was
## typed: both are stated here.)
set calct [wviewer::ytyped_mark $calc]
check "FO1 the card: after the first AC run the run's strip is logarithmic; a strip beside it that holds a Calculator trace and that the run did not fill takes Log X and the X window of the run's strip (before: linear, 1 .. 1e+12); a Y window it stored and nobody typed is given up with the X it had (issue 2084), a Y range the user typed stays" \
  [list [fo [list $run1 $calc] {0} ac] [lrange [kv [lindex [lindex [pcall {wviewer::strips_follow [list $run1 $calc] {0} ac}] 0] 1]] 4 5] \
        [lrange [kv [lindex [lindex [pcall {wviewer::strips_follow [list $run1 $calct] {0} ac}] 0] 1]] 4 5]] \
  {{{{1 0 12 -} {1 0 12 -}} 1} {{} {}} {0 3}}
check "FO2 ...a strip whose kind the user set keeps it; an empty strip is left; a strip of the plot's own kind already is left" \
  [list [fo [list $run1 [dict replace $calc xkindby user]] {0} ac] [fo [list $run1 [S x1 1 x2 9]] {0} ac] [fo [list $run1 [dict replace $calc logx 1 x1 2 x2 5]] {0} ac]] \
  {{{{1 0 12 -} {0 1 1e12 user}} {}} {{{1 0 12 -} {0 1 9 -}} {}} {{{1 0 12 -} {1 2 5 -}} {}}}
set sub2 [S traces [list [T out]] sw 2 auto 1 own 1]
set old1 [S traces [list [T out] [T minus]] logx 1 x1 0 x2 12 sw 1]
check "FO3 the card's second picture: a second subwindow is the run's target and a transient run fills it; the strip of the first subwindow, logarithmic from the AC run, turns linear with an automatic X (no strip of that kind in its own subwindow to take a window from)" \
  [fo [list $old1 $sub2] {1} tran] {{{0 {} {} -} {0 {} {} -}} 0}
set kept [S traces [list [dict replace [T out] rawfile /r/x.raw@held1 sim_type tran]] x1 0 x2 1e-7]
set both [S traces [list [T out] [dict replace [T out] rawfile /r/x.raw@held1 sim_type tran]] x1 0 x2 1e-7]
check "FO4 TWO ANALYSES IN VIEW: a strip of traces kept on the transient run before stays linear under an AC result (its analysis is its own); a strip that holds traces of both analyses is left as it is" \
  [list [fo [list $run1 $kept] {0} ac] [fo [list $run1 $both] {0} ac]] \
  {{{{1 0 12 -} {0 0 1e-7 -}} {}} {{{1 0 12 -} {0 0 1e-7 -}} {}}}
check "FO5 a trace drawn against its own X (a Calculator wave) has no frequency on X: its strip stays linear under an AC result; with no analysis known nothing changes" \
  [list [fo [list $run1 [S traces [list [dict replace [T w] sweep ww]] x1 0 x2 5]] {0} ac] [fo [list $run1 $calc] {0} {}]] \
  {{{{1 0 12 -} {0 0 5 -}} {}} {{{1 0 12 -} {0 1 1e12 -}} {}}}

# ============================================================================
# SN: the sentence, the status line, what counts as "shows nothing"
# ============================================================================
check "SN1 the sentences of a press that shows nothing" \
  [list [pcall {wviewer::step_word undo run 2}] [pcall {wviewer::step_word undo run 0}] [pcall {wviewer::step_word undo step 1}] \
        [pcall {wviewer::step_word redo step 1}] [pcall {wviewer::step_word redo step 0}] [pcall {wviewer::step_word undo none 0}] [pcall {wviewer::step_word redo none 0}]] \
  [list "press u again: plot step, no change" \
        "no more to undo: plot step, no change" \
        "press u again: that step, no change" \
        "press U again: that step, no change" \
        "no more to redo: that step, no change" \
        "u: nothing to undo" "U: nothing to redo"]
check "SN1 ...ONE STEP HAS ONE NAME (the second reader's L1): the step of a plot is the plot step when u takes it, when U gives it again and when there is no more; every sentence begins with what to press, or with there being no more, and is short enough for the pointer's readout behind it" \
  [list [pcall {wviewer::step_word redo run 1}] [pcall {wviewer::step_word redo run 0}] \
        [lmap w {{undo run 1} {undo run 0} {undo step 1} {redo run 0} {undo none 0}} { expr {[string length [pcall {wviewer::step_word {*}$w}]] <= 38} }]] \
  [list "press U again: plot step, no change" "no more to redo: plot step, no change" {1 1 1 1 1}]
# the second pass (the reader's M2): a strip reads in the unit of its traces
set dbt [T {a db20()}]
set pht [T {ph(q)}]
set mix2 [S traces [list $dbt $pht] logx 1 x1 3 x2 6 y1 -1 y2 5]
set r1 [land [list $mix2 [S logx 1]] 0 1 1 2]
check "SN4 the reader's M2 on the model: the strip in dB holds a magnitude and a phase trace (no unit, the card); the phase trace moved back onto its emptied strip: before the units are settled neither strip has a unit" \
  [list [names $r1] [yu $r1]] {{{{a db20()}} ph(q)} {- -}}
check "SN4 ...settled (wviewer::units_settle, what the move does under the rule of the drag when the data in view is an AC result): the strip left with traces of one unit takes that unit back, and the strip the trace went back to reads in the trace's unit" \
  [list [yu [pcall {wviewer::units_settle $r1 {0 1} ac}]] [yu [pcall {wviewer::units_settle $r1 {0 1} tran}]] [yu [pcall {wviewer::units_settle $r1 {0 1} {}}]] [yu [pcall {wviewer::units_settle $r1 {1} ac}]]] \
  {{dB deg} {- -} {- -} {- deg}}
check "SN4 ...it never takes a unit off and never labels a mixed strip, an empty strip, or a strip of traces without a unit; a trace kept on a transient run has no unit under an AC result" \
  [list [yu [pcall {wviewer::units_settle [list $bode $mix2 [S] $volts] {0 1 2 3} ac}]] \
        [pcall {wviewer::traces_unit [list $dbt [dict replace $dbt rawfile /r/x.raw@held1 sim_type tran]] ac}] \
        [pcall {wviewer::traces_unit [list [dict replace $pht rawfile /r/y.raw sim_type ac]] tran}]] \
  {{dB - - -} {} deg}
check "SN2 the word stands behind the plot mode and before the pointer's readout; no word, the line as it was" \
  [list [pcall {wviewer::status_noted [wviewer::status_text single {} {}] {u: nothing to undo}}] \
        [pcall {wviewer::status_noted [wviewer::status_text multi 1 2] {u: nothing to undo}}] \
        [pcall {wviewer::status_noted [wviewer::status_text single 1 2] {}}]] \
  [list "Plot: single    u: nothing to undo" "Plot: multi    u: nothing to undo[string range [wviewer::status_text multi 1 2] 11 end]" [wviewer::status_text single 1 2]]
# the closing pass (the reader's B): the same rule where a trace is DELETED
# and where a strip is SPLIT
set del1 [lindex [pcall {wviewer::delete_in_graphs [list $mix2 $phase] {} [dict create 0 {1}]}] 0]
check "SN5 a strip in which a delete leaves traces of one unit: the strips a command changed are settled (wviewer::units_settle_changed): the strip left with the magnitude reads in dB under an AC result; a strip the command did not touch is left as it is, also one without a unit; nothing under another analysis" \
  [list [names $del1] [yu $del1] [yu [pcall {wviewer::units_settle_changed [list $mix2 $phase] $del1 ac}]] \
        [yu [pcall {wviewer::units_settle_changed [list $mix2 [S traces [list $dbt]]] [list [dict replace $mix2 traces [list $dbt]] [S traces [list $dbt]]] ac}]] \
        [yu [pcall {wviewer::units_settle_changed [list $mix2 $phase] $del1 tran}]]] \
  {{{{a db20()}} p} {- deg} {dB deg} {dB -} {- deg}}
set spl1 [pcall {wviewer::split_graph_in_graphs [list [dict replace $mix2 traces [list $dbt [T {b db20()}] $pht]]] 0 -1 0 2}]
check "SN5 ...Split Strip of a strip of two magnitudes and a phase (no unit): the strips the split made have none; settled, each reads in the unit of its trace" \
  [list [names $spl1] [yu $spl1] [yu [pcall {wviewer::units_settle_changed [list [dict replace $mix2 traces [list $dbt [T {b db20()}] $pht]]] $spl1 ac}]]] \
  {{{{a db20()}} {{b db20()}} ph(q)} {- - -} {dB dB deg}}

set v1 [list [dict create cur {x1 0 x2 1 y1 0 y2 2}]]
set v2 [list [dict create cur {x1 0 x2 1 y1 0 y2 3}]]
check "SN3 one picture: the same strips on the same windows, whatever ranges and marks the model stores; another window, another scale, another trace or another number of strips is another picture" \
  [list [pcall {wviewer::seen_same [wviewer::seen_of [list $sto] $v1] [wviewer::seen_of [list [dict replace $tran xkindby user]] $v1]}] \
        [pcall {wviewer::seen_same [wviewer::seen_of [list $tran] $v1] [wviewer::seen_of [list $tran] $v2]}] \
        [pcall {wviewer::seen_same [wviewer::seen_of [list $tran] $v1] [wviewer::seen_of [list $now] $v1]}] \
        [pcall {wviewer::seen_same [wviewer::seen_of [list $tran] $v1] [wviewer::seen_of [list [dict replace $tran traces [list [T out]]]] $v1]}] \
        [pcall {wviewer::seen_same [wviewer::seen_of [list $tran] $v1] [wviewer::seen_of [list $tran $tran] [concat $v1 $v1]]}] \
        [pcall {wviewer::seen_same {} {}}]] {1 0 0 0 0 0}


# ============================================================================
# the real viewer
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
  # Tk hands a generated key to the window that has the focus: give the plot
  # the focus and wait until Tk says it has it
  proc key_focus {} {
    for {set i 0} {$i < 200} {incr i} {
      catch {focus -force $::vdrw}
      update
      if {[focus -displayof $::vdrw] eq $::vdrw} { return 1 }
      after 50
    }
    puts "  key_focus: the keyboard focus never settled on $::vdrw"
    return 0
  }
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
  # what every strip SHOWS: the four texts of its rect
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
  proc xs {{w {}}} { if {$w eq {}} { set w [wins] } ; lmap r $w { lrange $r 0 1 } }
  proc model {} { lmap G [lay] { lmap k {x1 x2 y1 y2} { wviewer::dget $G $k {} } } }
  proc logs {} { lmap G [lay] { list [wviewer::dget $G logx 0] [wviewer::dget $G logy 0] } }
  proc trs {} { names [lay] }
  proc depth {} { wviewer::history_depth $::tok }
  # what a designer sees of the strips: how many, which traces, which axis
  # kind, and the window each shows
  proc seen {} { list [trs] [logs] [wins] }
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
    return [list $x1 $y1 $x2 $y2]
  }
  proc inpix {gi} {
    lassign [box $gi] x1 y1 x2 y2
    return [list [expr {$x1 + int(($x2 - $x1) * 0.25)}] [expr {$y2 - int(($y2 - $y1) * 0.25)}]]
  }
  proc same_wins {a b} {
    if {[llength $a] != [llength $b] || ![llength $a]} { return 0 }
    foreach ra $a rb $b {
      if {[llength $ra] != [llength $rb]} { return 0 }
      foreach va $ra vb $rb {
        if {![string is double -strict $va] || ![string is double -strict $vb]} { return 0 }
        if {abs($va - $vb) > 1e-9 * (abs($va) + abs($vb)) + 1e-12} { return 0 }
      }
    }
    return 1
  }
  # a right-button box in strip gi, from a quarter in to `dx` right and `dy` up
  proc b3box {gi {dx 200} {dy 40}} {
    lassign [inpix $gi] px py
    ev <Motion> -x $px -y $py -state 0
    ev <ButtonPress-3> -x $px -y $py -state 0
    ev <B3-Motion> -x [expr {$px + $dx / 3}] -y [expr {$py - $dy / 3}] -state 1024
    ev <B3-Motion> -x [expr {$px + $dx}] -y [expr {$py - $dy}] -state 1024
    ev <ButtonRelease-3> -x [expr {$px + $dx}] -y [expr {$py - $dy}] -state 1024
    ctx
    return [wins]
  }
  # one step of the wheel with Control held, the pointer in strip gi
  proc cwheel {gi} {
    lassign [inpix $gi] px py
    ev <Motion> -x $px -y $py
    ev <ButtonPress-4> -x $px -y $py -state 4
    update
    ctx
  }
  # the keys of the viewer's undo and redo, sent to the plot as a hand sends
  # them: the pointer over strip 0, the keyboard on the plot
  proc keyu {} {
    lassign [inpix 0] px py
    if {![key_focus]} { return NOFOCUS }
    ev <Motion> -x $px -y $py -state 0
    ev <KeyPress-u> -x $px -y $py
    ev <KeyRelease-u> -x $px -y $py
    ctx
    return ok
  }
  proc keyU {} {
    lassign [inpix 0] px py
    if {![key_focus]} { return NOFOCUS }
    ev <Motion> -x $px -y $py -state 1
    ev <KeyPress-U> -x $px -y $py -state 1
    ev <KeyRelease-U> -x $px -y $py -state 1
    ctx
    return ok
  }
  # `u` (or `U`) pressed UNTIL NOTHING CHANGES: what the strips showed after
  # every press that changed something (a bound of twenty presses)
  proc walk {key} {
    set out {}
    for {set i 0} {$i < 20} {incr i} {
      set b [list [seen] [depth]]
      if {[$key] ne {ok}} { lappend out NOFOCUS ; break }
      if {[list [seen] [depth]] eq $b} { break }
      lappend out [seen]
    }
    return $out
  }
  # Graph > Axes... opened on strip gi, `fields` typed into it (logx / logy
  # set the tick), and OK pressed (`how` ok) or the dialog left open (open)
  proc axes {gi fields {how ok}} {
    set aw [pcall {wviewer::axes_dialog $::tok}]
    update
    if {![winfo exists $aw]} { return "NO DIALOG: $aw" }
    if {[$aw.graph get] ne $gi} {
      $aw.graph set $gi
      event generate $aw.graph <<ComboboxSelected>>
      update
    }
    set ::ax_loaded [lmap en {x1 x2 y1 y2} { $aw.$en get }]
    foreach {en v} $fields {
      if {$en in {logx logy}} {
        set ::wviewer::axl($::tok,[string index $en 3]) $v
      } else {
        $aw.$en delete 0 end
        $aw.$en insert 0 $v
      }
    }
    update
    if {$how eq {ok}} { $aw.btns.proceed invoke }
    update
    ctx
    return $aw
  }
  proc axread {gi} {
    axes $gi {} open
    set f $::ax_loaded
    pcall {wviewer::axes_cancel $::tok}
    update
    ctx
    return $f
  }
  proc shx {v} {
    set ::wviewer::sharedx($::tok) $v
    pcall {wviewer::sharedx_toggle $::tok}
    update
    ctx
  }
  # the entry `label` of menu `m`, invoked as a click on it invokes it
  proc minvoke {m label} {
    if {![winfo exists $m]} { return "NO MENU $m" }
    set n [$m index end]
    for {set i 0} {$i <= $n} {incr i} {
      if {[$m type $i] in {separator tearoff}} { continue }
      if {[$m entrycget $i -label] eq $label} {
        if {[$m entrycget $i -state] eq {disabled}} { return "DISABLED '$label'" }
        $m invoke $i
        update
        ctx
        return ok
      }
    }
    return "NO ENTRY '$label' in $m"
  }

  # the command of the entry `label` of menu `m`
  proc mcommand {m label} {
    if {![winfo exists $m]} { return "NO MENU $m" }
    set n [$m index end]
    for {set i 0} {$i <= $n} {incr i} {
      if {[$m type $i] in {separator tearoff}} { continue }
      if {[$m entrycget $i -label] eq $label} { return [$m entrycget $i -command] }
    }
    return "NO ENTRY '$label' in $m"
  }
  set ::a_log {}
  proc a_logspy {cmd args} { lappend ::a_log [lindex $cmd 1] }
  trace add execution wviewer::log_action enter a_logspy
  set ::a_said {}
  proc a_sayspy {cmd args} { lappend ::a_said [lindex $cmd 1] }
  trace add execution wviewer::echo enter a_sayspy
  # the lines of the commands this issue is about, as the session log gets them
  proc slines {} {
    lmap l $::a_log { expr {[lindex $l 0] in {wviewer::split_strip wviewer::move_trace_to_new_strip wviewer::move_trace wviewer::axes_apply} ? $l : [continue]} }
  }
  set ::a_bg {}
  set a_oldbg [interp bgerror {} ]
  interp bgerror {} [list apply {{msg opts} { lappend ::a_bg $msg }}]

  # ---- the viewer of an ASE-L session ---------------------------------------
  set st [ase::state_load $statefile]
  dict set st rundir [file join $scratch run]
  set sstate [file join $scratch session.state]
  ase::state_save $sstate $st
  set tok [ase::session_key sky130_tests test_nfet_final ngspice_state1]
  ase::session_open $tok $sstate
  set opened [pcall {wviewer::open $tok}]
  set ::vtop [wviewer::window_for $tok]
  set ::vdrw $::vtop.drw
  check "SD0 the viewer of the session opens and its canvas is mapped" \
    [list $opened [viewer_ready $::vtop]] {1 1}
  ctx

  set ::arawf [file join $scratch run s1945run.raw]
  file mkdir [file dirname $::arawf]
  set ::arun 0
  # one run: a sweep of 1 to 1e6, two points a decade, signals 1 to 13
  proc wrrun {} {
    incr ::arun
    set n 13
    set b "Title: s1945 run $::arun\nDate: Sun Dec  6 12:00:00 2026\nPlotname: DC transfer characteristic\nFlags: real\n"
    append b "No. Variables: 4\nNo. Points: $n\nVariables:\n\t0\tv-sweep\tvoltage\n\t1\ta1\tvoltage\n\t2\ta2\tvoltage\n\t3\tb1\tvoltage\nValues:\n"
    for {set i 0} {$i < $n} {incr i} {
      set x [expr {pow(10.0, $i * 0.5)}]
      set v [expr {$i + 1.0}]
      append b "$i\t$x\n\t$v\n\t$v\n\t$v\n\n"
    }
    set f [open $::arawf w]; puts -nonewline $f $b; close $f
    file mtime $::arawf [expr {1700000000 + 100 * $::arun}]
  }
  # ONE strip with the three signals, linear and automatic, Shared X off, no
  # history; `lg` 1: Log X ticked for it through the dialog
  proc one3 {{lg 0}} {
    catch {wviewer::axes_cancel $::tok}
    wrrun
    set r [pcall {wviewer::attach_raw $::tok $::arawf dc}]
    update
    ctx
    shx 0
    wviewer::set_graphs $::tok {}
    wviewer::regenerate $::tok
    wviewer::set_plot_mode single $::tok
    wviewer::plot_signals $::tok {a1 a2 b1}
    update
    set out {}
    foreach G [lay] {
      foreach kk {x1 x2 y1 y2} { dict set G $kk {} }
      foreach {kk vv} {logx 0 logy 0} { dict set G $kk $vv }
      lappend out $G
    }
    wviewer::set_graphs $::tok $out
    wviewer::regenerate $::tok
    update
    ctx
    if {$lg} { axes 0 {logx 1} }
    wviewer::set_target_strip 0 $::tok
    wviewer::clear_history $::tok
    set ::a_log {}
    set ::a_said {}
    return $r
  }
  proc walk2 {key} {
    set out {}
    for {set i 0} {$i < 20} {incr i} {
      set b [list [seen] [units] [depth]]
      if {[$key] ne {ok}} { lappend out NOFOCUS ; break }
      if {[list [seen] [units] [depth]] eq $b} { break }
      lappend out [list [seen] [units]]
    }
    return $out
  }
  # the unit each strip SHOWS: the token of its rect, which the engine writes
  # behind every Y number
  proc units {} {
    ctx
    set o {}
    for {set i 0} {$i < [nstrips]} {incr i} { lappend o [xschem getprop rect 2 $i yunit] }
    return $o
  }
  # keys of strip gi set in the model and drawn (the fixture's own hand: what
  # an AC plot of a phase or a dB trace leaves on a strip)
  proc setk {gi args} {
    set gs [lay]
    set G [lindex $gs $gi]
    foreach {k v} $args { dict set G $k $v }
    wviewer::set_graphs $::tok [lreplace $gs $gi $gi $G]
    wviewer::regenerate $::tok
    update
    ctx
  }
  # a pixel in the middle of the band of strip gi
  proc midpix {gi} {
    ctx
    lassign [lindex [wviewer::strip_bands_px $::vdrw] $gi] ux1 uy1 ux2 uy2
    return [list [expr {int(($ux1 + $ux2) / 2)}] [expr {int(($uy1 + $uy2) / 2)}]]
  }
  # THE DRAG, by its three handlers: the press on trace `ni` of strip gi, the
  # pointer moved into strip `to` with the button held, the release
  proc drag {gi ni to} {
    lassign [midpix $gi] px py
    lassign [midpix $to] qx qy
    set a [pcall {wviewer::trace_drag_arm $::vdrw $::tok $gi $px $py $ni}]
    pcall {wviewer::trace_drag_motion $::vdrw [expr {$px + 4}] [expr {$py + 14}] 0x100}
    pcall {wviewer::trace_drag_motion $::vdrw $qx $qy 0x100}
    set r [pcall {wviewer::trace_drag_drop $::vdrw}]
    update
    ctx
    return [list $a $r]
  }
  # a new run on ANOTHER sweep: 0 to `top`, linear, eleven points
  proc newrun {top} {
    incr ::arun
    set n 11
    set b "Title: s1945 run $::arun\nDate: Mon Dec  7 09:00:00 2026\nPlotname: DC transfer characteristic\nFlags: real\n"
    append b "No. Variables: 4\nNo. Points: $n\nVariables:\n\t0\tv-sweep\tvoltage\n\t1\ta1\tvoltage\n\t2\ta2\tvoltage\n\t3\tb1\tvoltage\nValues:\n"
    for {set i 0} {$i < $n} {incr i} {
      set x [expr {$i * $top / ($n - 1.0)}]
      set v [expr {$x + 1.0}]
      append b "$i\t$x\n\t$v\n\t$v\n\t$v\n\n"
    }
    set f [open $::arawf w]; puts -nonewline $f $b; close $f
    file mtime $::arawf [expr {1700000000 + 100 * $::arun}]
    set r [pcall {wviewer::attach_raw $::tok $::arawf dc}]
    update
    ctx
    return $r
  }
  proc stored {} { lmap G [lay] { lmap k {x1 x2 y1 y2} { expr {[wviewer::dget $G $k {}] eq {} ? {a} : {F}} } } }
  proc ys {{w {}}} { if {$w eq {}} { set w [wins] } ; lmap r $w { lrange $r 2 3 } }
  proc sline {} { $::vtop.wvstatus.l cget -text }
  # the word on the status line: what stands behind the plot mode
  proc word {} { set t [sline] ; regsub {^Plot: \S+ *} $t {} t ; regsub {\s*x: \S+\s+y: \S+$} $t {} t ; return $t }
  # Linear/Log of the axis menu of strip gi: the menu built as a right click
  # on the axis builds it, and its entry invoked
  proc axmenu {gi axis label} {
    set m [pcall {wviewer::axis_menu_build $::tok $gi $axis}]
    if {![winfo exists $m]} { return "NO MENU: $m" }
    return [minvoke $m $label]
  }
  proc runplot {names lg} {
    set trs {}
    set c 4
    foreach nm $names { lappend trs [dict create expr $nm name $nm vec $nm color $c byase 1] ; incr c }
    set G [dict merge [wviewer::empty_graph] [dict create traces $trs logx $lg auto 1 own 1]]
    wviewer::set_graphs $::tok [list $G]
    wviewer::regenerate $::tok
    update
    ctx
  }
  proc pick {ni} {
    ctx
    pcall {wviewer::with_edit $::tok [list xschem setprop -fast rect 2 0 hilight_wave $ni]}
  }
  # two strips as an AC plot of two magnitudes and a phase leaves them: a1 and
  # a2 in dB, b1 in deg, both logarithmic
  proc two_units {} {
    one3 0
    set G [lindex [lay] 0]
    set trs [dict get $G traces]
    wviewer::set_graphs $::tok [list [dict replace $G traces [lrange $trs 0 1] logx 1 yunit dB] \
                                     [dict replace $G traces [lrange $trs 2 2] logx 1 yunit deg]]
    wviewer::regenerate $::tok
    update
    ctx
    wviewer::clear_history $::tok
    set ::a_log {}
  }

  # --------------------------------------------------------------------------
  # AM: Linear/Log of the axis menu is an undo step
  # --------------------------------------------------------------------------
  one3 0
  set P0 [seen]
  set r [axmenu 0 x {Log X}]
  set P1 [seen]
  set d1 [depth]
  set k [keyu]
  set P2 [seen]
  set k2 [keyU]
  check "AM1 the card: Log X chosen in the axis menu of a linear strip is ONE undo step: u gives the linear axis and the window it showed back, U the logarithmic one (before: no step, and u did not take the choice back)" \
    [list $r [lindex $P1 1] $d1 $k [expr {$P2 eq $P0}] $k2 [expr {[seen] eq $P1}] [depth]] {ok {{1 0}} {1 0} ok 1 ok 1 {1 0}}
  set l [lmap x $::a_log { expr {[lindex $x 0] eq {wviewer::set_axis_scale} ? $x : [continue]} }]
  check "AM2 ...the choice is a line of the session's log (a log given again counts the steps the session had)" \
    $l [list [list wviewer::set_axis_scale $tok 0 x 1]]
  one3 0
  set w0 [b3box 0]
  set P0 [seen]
  set r [axmenu 0 y {Log Y}]
  set P1 [seen]
  set k [keyu]
  check "AM3 Log Y chosen in the menu of the Y axis of a strip zoomed with a box: u gives the linear Y back AND the box as it was shown; a second u takes the box" \
    [list $r [lindex $P1 1] $k [expr {[lindex [seen] 1] eq {{0 0}}}] [same_wins [wins] $w0] [depth]] {ok {{0 1}} ok 1 1 {1 1}}
  one3 1
  wviewer::clear_history $tok
  set r [axmenu 0 x {Linear X}]
  set r2 [axmenu 0 x {Linear X}]
  check "AM4 Linear X chosen on a logarithmic strip is a step; the scale the strip has already, chosen again, is none" \
    [list $r [logs] [depth]] {ok {{0 0}} {1 0}}

  # --------------------------------------------------------------------------
  # SL: a press of u or U that shows nothing says so in the status line
  # --------------------------------------------------------------------------
  one3 0
  runplot {a1 a2} 0
  wviewer::clear_history $tok
  pcall {wviewer::owned_clear $tok}
  runplot {a1 a2} 0
  set B [seen]
  set s0 [word]
  set k [keyu]
  set s1 [word]
  check "SL1 the card: a run's plot that put the same traces back, then u: the picture is the one before the press, the step is taken as it always was, and the viewer's status line says so (before: nothing was said)" \
    [list $s0 $k [expr {[seen] eq $B}] [depth] $s1] \
    [list {} ok 1 {0 1} "no more to undo: plot step, no change"]
  set lw [list [winfo reqwidth $::vtop.wvstatus.l] [winfo width $::vtop.wvstatus.l]]
  check "SL2 ...the whole sentence is in view: the label asks for no more width than it has" \
    [expr {[lindex $lw 0] <= [lindex $lw 1]}] 1
  lassign [inpix 0] px py
  ev <Motion> -x [expr {$px + 9}] -y $py -state 0
  ev <Motion> -x [expr {$px + 30}] -y [expr {$py - 5}] -state 0
  check "SL3 ...the word stands while the pointer moves over the plot" \
    [word] "no more to undo: plot step, no change"
  set k [keyu]
  set s2 [word]
  check "SL4 ...a press of u with nothing at all to take says so too" [list $k $s2] {ok {u: nothing to undo}}
  set k [keyU]
  set s3 [word]
  keyU
  set s4 [word]
  check "SL5 ...U gives the step back, which shows nothing either, and says so UNDER THE SAME NAME (the plot step); U with nothing to take says so" \
    [list $k $s3 $s4] {ok {no more to redo: plot step, no change} {U: nothing to redo}}
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  check "SL6 ...the next edit (Graph > Add Graph) takes the word off" [word] {}
  set k [keyu]
  check "SL7 A PRESS THAT SHOWS SOMETHING SAYS NOTHING: u takes the added strip away" [list $k [nstrips] [word]] {ok 1 {}}
  keyu ; keyu
  set s5 [word]
  axes 0 {logx 1}
  set s6 [word]
  set k [keyu]
  check "SL8 ...a word that stands goes at the next edit (a tick in Graph > Axes...), and u of that edit, which shows the linear axis again, says nothing" \
    [list [expr {$s5 ne {}}] $s6 $k [logs] [word]] {1 {} ok {{0 0}} {}}
  one3 0
  runplot {a1 a2} 0
  wviewer::clear_history $tok
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  set L0 [lay]
  pcall {wviewer::owned_clear $tok}
  wviewer::set_graphs $tok $L0
  wviewer::regenerate $tok
  update ; ctx
  set d [depth]
  set k1 [keyu] ; set w1 [word] ; set n1 [nstrips]
  set k2 [keyu] ; set w2 [word] ; set n2 [nstrips]
  check "SL9 THE CURE THE SENTENCE NAMES, followed: Graph > Add Graph, then a run's plot of the same traces: u says that it took the run's step and to press u again; that second u takes the added strip away, and the word goes" \
    [list $d $k1 $w1 $n1 $k2 $w2 $n2] [list {2 0} ok "press u again: plot step, no change" 2 ok {} 1]
  # ---- the second pass (the reader's M1, L1, L2): the line WITH THE POINTER ON
  # THE PLOT, in a viewer 683 pixels wide (what a 1366 pixel screen opens) and
  # in one of 500
  proc vwidth {w} {
    wm geometry $::vtop ${w}x700
    for {set i 0} {$i < 300} {incr i} {
      update
      if {abs([winfo width $::vtop] - $w) <= 2} { break }
      after 20
    }
    ctx
    return [expr {abs([winfo width $::vtop] - $w) <= 2}]
  }
  proc lfit {} { expr {[winfo reqwidth $::vtop.wvstatus.l] <= [winfo width $::vtop.wvstatus.l]} }
  # the pointer moved over the plot of strip 0, and the line then
  proc onplot {} {
    lassign [inpix 0] px py
    ev <Motion> -x [expr {$px + 11}] -y $py -state 0
    ev <Motion> -x [expr {$px + 23}] -y [expr {$py - 3}] -state 0
    return [sline]
  }
  proc hasrd {t} { regexp {x: \S+ +y: \S+$} $t }
  # the step of a plot of the same traces with an edit before it, taken by u
  proc plotstep_u {} {
    one3 0
    runplot {a1 a2} 0
    wviewer::clear_history $::tok
    minvoke $::vtop.wvmenubar.graph {Add Graph}
    set L0 [lay]
    pcall {wviewer::owned_clear $::tok}
    wviewer::set_graphs $::tok $L0
    wviewer::regenerate $::tok
    update ; ctx
  }
  set g0 [wm geometry $::vtop]
  plotstep_u
  set w683 [vwidth 683]
  set k [keyu]
  set t1 [onplot]
  check "SL10 the reader's M1: a viewer 683 pixels wide, u of a plot step, THE POINTER ON THE PLOT: the line holds the sentence whole, the cure first, AND the pointer's readout behind it, and asks for no more width than it has" \
    [list $w683 $k [string match "Plot: * press u again: plot step, no change *" $t1] [hasrd $t1] [lfit]] {1 ok 1 1 1}
  set k [keyU]
  set t2 [onplot]
  set k2 [keyu]
  set t3 [onplot]
  check "SL11 ...U of that step and u of it once more name it the same way (the reader's L1), each with the readout beside it" \
    [list $k [string match "Plot: * no more to redo: plot step, no change *" $t2] [hasrd $t2] $k2 [string match "Plot: * press u again: plot step, no change *" $t3] [hasrd $t3] [lfit]] {ok 1 1 ok 1 1 1}
  plotstep_u
  set w500 [vwidth 500]
  set k [keyu]
  set t4 [onplot]
  ev <Motion> -x 2 -y 2 -state 0
  set t5 [sline]
  check "SL12 ...a viewer 500 pixels wide: with the pointer on the plot the readout is on the line and nothing is cut (the sentence gives way where the two do not fit); with the pointer off the plot the sentence stands whole, the cure in view" \
    [list $w500 $k [hasrd $t4] [expr {[string first {press u again} $t4] < 0 || [string match "* press u again: plot step, no change *" $t4]}] \
          [regexp {^Plot: \S+ +press u again: plot step, no change$} $t5]] {1 ok 1 1 1}
  check "SL12 ...and the label asked for no more width than it had, both times" \
    [list [expr {[font measure [$::vtop.wvstatus.l cget -font] $t4] <= [winfo width $::vtop.wvstatus.l]}] [lfit]] {1 1}
  keyu ; keyu ; keyu
  set t6 [onplot]
  check "SL13 ...nothing to undo, said at 500 pixels with the pointer on the plot: the readout is there and nothing is cut" \
    [list [hasrd $t6] [lfit]] {1 1}
  wm geometry $::vtop $g0
  update ; ctx

  # --------------------------------------------------------------------------
  # UD: a trace of another unit lands on a strip that holds traces
  # --------------------------------------------------------------------------
  two_units
  set u0 [units]
  set dr [drag 1 0 0]
  set u1 [units]
  set t1 [trs]
  set k [keyu]
  set u2 [units]
  keyU
  check "UD1 the card: the phase trace DRAGGED onto the strip in dB: that strip shows no unit behind its numbers (before: dB); u gives both strips their units back, U takes the unit off again" \
    [list $u0 [lindex $dr 1] $t1 $u1 $k $u2 [units]] {{dB deg} 2 {{a1 a2 b1} {}} {{} {}} ok {dB deg} {{} {}}}
  check "UD2 ...the strip keeps its Log X and the window it showed" \
    [list [lindex [logs] 0] [depth]] {{1 0} {1 0}}
  two_units
  pick 0
  set nc [pcall {wviewer::copy_traces $tok}]
  wviewer::set_target_strip 1 $tok
  set np [pcall {wviewer::paste_traces $tok}]
  update ; ctx
  set u1 [units]
  set k [keyu]
  check "UD3 a dB trace COPIED and PASTED onto the strip that holds the phase trace: that strip shows no unit (before: deg); u gives deg back" \
    [list [lindex [trs] 1] $u1 $k [units]] {b1 {dB {}} ok {dB deg}}
  two_units
  set rs [pcall {wviewer::move_trace 1 0 0 $tok}]
  update ; ctx
  check "UD4 A LOG WRITTEN BEFORE: the command of a move without its last word, read from a file, runs as it did: the strip keeps dB" \
    [list $rs [units]] {2 {dB {}}}

  # the second pass (the second reader's M2), A POINTER DRAG on the real viewer:
  # the phase trace dragged onto the dB strip and dragged back. The fixture's
  # data is a DC sweep, where no trace has a unit, so the two things an AC
  # plot would give are stood in for the length of the row: the traces carry
  # the expressions of two magnitudes and a phase (drawn from the same
  # vectors), and the analysis in view answers `ac`. Everything else is the
  # product's: the drag's three handlers, the move, the unit behind the
  # numbers of each strip's rect, the keys.
  two_units
  set gs [lay]
  set ta [lmap t [dict get [lindex $gs 0] traces] { dict replace $t expr "db20([dict get $t vec])" }]
  set tb [lmap t [dict get [lindex $gs 1] traces] { dict replace $t expr "ph([dict get $t vec])" }]
  wviewer::set_graphs $tok [list [dict replace [lindex $gs 0] traces $ta] [dict replace [lindex $gs 1] traces $tb]]
  wviewer::regenerate $tok
  update ; ctx
  wviewer::clear_history $tok
  rename ::wviewer::trace_simtype ::wviewer::trace_simtype_1971
  proc ::wviewer::trace_simtype {trdb} {
    if {$trdb ne {}} { return [::wviewer::trace_simtype_1971 $trdb] }
    return ac
  }
  set u0 [units]
  set d1 [drag 1 0 0]
  set u1 [units]
  set d2 [drag 0 2 1]
  set u2 [units]
  set n2 [lmap t [trs] { llength $t }]
  set k [keyu]
  set u3 [units]
  keyu
  set u4 [units]
  rename ::wviewer::trace_simtype {}
  rename ::wviewer::trace_simtype_1971 ::wviewer::trace_simtype
  check "UD5 the second reader's M2 by a pointer drag: the phase trace dragged onto the strip in dB (no unit there: the card) and DRAGGED BACK onto its emptied strip: the magnitudes read in dB again and the phase in deg (both strips stayed without a unit); u gives the mixed strip back without a unit, a second u the two strips as they began" \
    [list $u0 [lindex $d1 1] $u1 [lindex $d2 1] $u2 $n2 $k $u3 $u4 [depth]] {{dB deg} 2 {{} {}} 0 {dB deg} {2 1} ok {{} {}} {dB deg} {0 2}}

  # the closing pass (the reader's B): the foreign trace leaves by its menu's
  # Delete Trace, and the mixed strip is split by Graph > Split Strip. The
  # same stand-ins as row UD5, for the same reason.
  proc ac_units {} {
    two_units
    set gs [lay]
    set ta [lmap t [dict get [lindex $gs 0] traces] { dict replace $t expr "db20([dict get $t vec])" }]
    set tb [lmap t [dict get [lindex $gs 1] traces] { dict replace $t expr "ph([dict get $t vec])" }]
    wviewer::set_graphs $::tok [list [dict replace [lindex $gs 0] traces $ta] [dict replace [lindex $gs 1] traces $tb]]
    wviewer::regenerate $::tok
    update ; ctx
    wviewer::clear_history $::tok
    catch {rename ::wviewer::trace_simtype ::wviewer::trace_simtype_1971}
    proc ::wviewer::trace_simtype {trdb} {
      if {$trdb ne {}} { return [::wviewer::trace_simtype_1971 $trdb] }
      return ac
    }
  }
  proc ac_units_end {} {
    rename ::wviewer::trace_simtype {}
    rename ::wviewer::trace_simtype_1971 ::wviewer::trace_simtype
  }
  # the unit each strip that holds traces shows, with how many traces it holds
  proc tunits {} { set o {} ; foreach t [trs] u [units] { if {[llength $t]} { lappend o [list [llength $t] $u] } } ; return $o }
  ac_units
  drag 1 0 0
  set u1 [tunits]
  set m [pcall {wviewer::trace_menu_build $tok 0 2}]
  set r [minvoke $m {Delete Trace}]
  set u2 [tunits]
  set k [keyu]
  set u3 [tunits]
  keyU
  set u4 [tunits]
  ac_units_end
  check "UD6 the closing pass: the phase trace on the dB strip (no unit: the card), then ITS MENU > Delete Trace: the two magnitudes read in dB again (they stayed without a unit); u brings the phase trace back and the strip is without a unit, U deletes it again: dB; one step" \
    [list $u1 $r $u2 $k $u3 $u4 [depth]] {{{3 {}}} ok {{2 dB}} ok {{3 {}}} {{2 dB}} {2 0}}
  ac_units
  drag 1 0 0
  wviewer::set_target_strip 0 $tok
  set d0 [depth]
  set r [minvoke $::vtop.wvmenubar.graph {Split Strip}]
  set u2 [tunits]
  set k [keyu]
  set u3 [tunits]
  keyU
  set u4 [tunits]
  ac_units_end
  check "UD7 ...the mixed strip split with Graph > Split Strip: each magnitude on a strip in dB, the phase on a strip in deg (three strips without a unit); u gives the mixed strip back, U the three strips; one step" \
    [list $r $u2 $k $u3 $u4 [expr {[lindex [depth] 0] - [lindex $d0 0]}]] {ok {{1 dB} {1 dB} {1 deg}} ok {{3 {}}} {{1 dB} {1 dB} {1 deg}} 1}

  # --------------------------------------------------------------------------
  # YD: only a typed Y comes back with the step of a run
  # --------------------------------------------------------------------------
  one3 0
  runplot {a1 a2} 0
  set wz [b3box 0]
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  # (issue 2221, its repair pass: Delete Empty Strips no longer writes the
  # windows on screen into the strips that stay; a strip moved still does,
  # issue 1945's Limits, so the empty strip is moved first to make the state
  # this row is about)
  pcall {wviewer::move_strip 1 0 $tok}
  update ; ctx
  set rd [pcall {wviewer::delete_empty_strips $tok}]
  update ; ctx
  set st0 [stored]
  wviewer::clear_history $tok
  pcall {wviewer::owned_clear $tok}
  runplot {a1 a2} 1
  set Y0 [ys]
  set k [keyu]
  check "YD1 the card: a Y window nobody typed (a box zoom that Add Graph, the empty strip moved to the first place and Delete Empty Strips left STORED in the strip: a move writes the windows on screen into the strips), then a run's plot that puts the same traces back fitted and with Log X (the first AC run), then u: the curves stay fitted (before: the stored Y window came back under them)" \
    [list $rd $st0 [expr {![same_wins [lrange [lindex $wz 0] 2 3] [lindex $Y0 0]]}] $k [same_wins [ys] $Y0] [lrange [lindex [stored] 0] 2 3]] {1 {{F F F F}} 1 ok 1 {a a}}
  check "YD2 ...and that press, which showed nothing, said so" [word] "no more to undo: plot step, no change"
  one3 0
  runplot {a1 a2} 0
  wviewer::clear_history $tok
  axes 0 {y1 0.5 y2 1.5}
  set mk [wviewer::dget [lindex [lay] 0] ytyped -]
  pcall {wviewer::owned_clear $tok}
  runplot {a1 a2} 0
  set k [keyu]
  set yt [lindex [ys] 0]
  check "YD3 a Y range TYPED in Graph > Axes... (the strip carries the mark), a run's plot that fits the traces, u: the typed range is back, and that press says nothing" \
    [list $mk $k [same_wins [list $yt] {{0.5 1.5}}] [word]] {{0.5 1.5} ok 1 {}}
  # the second pass (the reader's M4): the command that takes a range as text
  one3 0
  runplot {a1 a2} 0
  wviewer::clear_history $tok
  set r [pcall {wviewer::apply_range $tok 0 {} {} 0.5 1.5}]
  update ; ctx
  set mk [wviewer::dget [lindex [lay] 0] ytyped -]
  pcall {wviewer::owned_clear $tok}
  runplot {a1 a2} 1
  set k [keyu]
  check "YD4 a Y range GIVEN WITH THE COMMAND wviewer::apply_range is typed too (the strip carries the mark): a run's plot that fits the traces, u: the range is back" \
    [list $r $mk $k [same_wins [list [lindex [ys] 0]] {{0.5 1.5}}]] {1 {0.5 1.5} ok 1}

  # --------------------------------------------------------------------------
  # FD: a strip the run's plot does not fill
  # --------------------------------------------------------------------------
  # the fixture's data is a DC sweep: the plot's own kind is LINEAR, so the
  # strip left on the other analysis' axis is a logarithmic one here
  proc left_log {} {
    one3 0
    set G [lindex [lay] 0]
    set trs [dict get $G traces]
    wviewer::set_graphs $::tok [list [dict replace $G traces [lrange $trs 0 1] auto 1 own 1] \
                                     [dict replace $G traces [lrange $trs 2 2] logx 1]]
    wviewer::regenerate $::tok
    update
    ctx
    wviewer::clear_history $::tok
  }
  left_log
  set l0 [logs]
  set X0 [xs]
  set n [pcall {wviewer::run_follow $tok {0}}]
  update ; ctx
  set X1 [xs]
  check "FD1 the card: a strip the run's plot did not fill stands on the other analysis' X axis (logarithmic over a linear sweep); after the run's plot it takes the axis of the analysis in view and shows the X window of the run's strip (before: it stayed logarithmic)" \
    [list $l0 $n [logs] [same_wins [list [lindex $X1 1]] [list [lindex $X1 0]]] [same_wins [list [lindex $X1 0]] [list [lindex $X0 0]]] [depth]] \
    {{{0 0} {1 0}} 1 {{0 0} {0 0}} 1 1 {0 0}}
  left_log
  axes 1 {logx 0}
  axes 1 {logx 1}
  wviewer::clear_history $tok
  set n [pcall {wviewer::run_follow $tok {0}}]
  update ; ctx
  check "FD2 ...a strip whose Log X the USER ticked (Graph > Axes...) keeps it" \
    [list [wviewer::dget [lindex [lay] 1] xkindby -] $n [logs]] {user 0 {{0 0} {1 0}}}
  check "FD3 the door: ASE-L's plot hands the strips it filled to wviewer::run_follow once its rows are in, at the plot of a finished run AND at the plot button's (the ruling on the second reader's M3 b: the call stands at the end of ase::ui::auto_plot under no condition)" \
    [list [regexp {\n  catch \{wviewer::run_follow \$key \$gis\}\s*$} [info body ase::ui::auto_plot]] \
          [regexp {\$run[^\n]*run_follow} [info body ase::ui::auto_plot]]] {1 0}
  # the second pass (the reader's M3 a): the plot lands in ANOTHER TAB
  left_log
  set t0 [pcall {wviewer::tab_id $tok}]
  pcall {wviewer::new_tab $tok}
  update ; ctx
  set n [pcall {wviewer::run_follow $tok {}}]
  set r [pcall {wviewer::select_tab $t0 $tok}]
  update ; ctx
  set X1 [xs]
  check "FD4 a new tab is the plot's target: back in the first tab the strip the plot did not fill has taken the axis of the analysis in view and shows the X window of the strip beside it (it stayed logarithmic there: the card's picture, one tab away)" \
    [list $n [trs] [logs] [same_wins [list [lindex $X1 1]] [list [lindex $X1 0]]]] {1 {{a1 a2} b1} {{0 0} {0 0}} 1}
  left_log
  axes 1 {logx 0}
  axes 1 {logx 1}
  pcall {wviewer::new_tab $tok}
  update ; ctx
  set n [pcall {wviewer::run_follow $tok {}}]
  pcall {wviewer::select_tab $t0 $tok}
  update ; ctx
  check "FD5 ...a strip of that tab whose Log X the user ticked keeps it" [list $n [logs]] {0 {{0 0} {1 0}}}
  catch {wviewer::close_tab [wviewer::tab_id $tok] $tok}

  # --------------------------------------------------------------------------
  # WK: u until nothing changes, U until nothing changes: the hand list
  # --------------------------------------------------------------------------
  two_units
  set S0 [list [seen] [units]]
  axmenu 0 x {Linear X}
  set S1 [list [seen] [units]]
  axes 0 {y1 2 y2 9}
  set S2 [list [seen] [units]]
  drag 1 0 0
  set S3 [list [seen] [units]]
  set wu [walk2 keyu]
  set wU [walk2 keyU]
  check "WK1 the axis menu (Linear X), a typed Y range, a drag of the phase trace onto the dB strip: u pressed until nothing changes walks back the drag, the range and the menu's choice, one press each, and U walks them forward" \
    [list [expr {$wu eq [list $S2 $S1 $S0]}] [expr {$wU eq [list $S1 $S2 $S3]}] [llength $wu] [llength $wU] [depth]] {1 1 3 3 {3 0}}
  check "WK2 ...no press of that walk that showed something left a word on the status line, and the last press of each walk (nothing to take) said so" \
    [word] {U: nothing to redo}
  check "WK3 nothing was raised in the background while the rows ran" $::a_bg {}

  pcall {wviewer::close $tok}
  catch {ase::session_close $tok}
  update
} else {
  puts "skip: AM* SL* UD* YD* FD* WK* -- no display: the rows drive the real viewer, its menus, a drag and the keys u and U (run_suites.sh test_wave_axis_undo_and_follow_1971 without --nogui)"
}

} err]} {
  puts "FAIL: the suite stopped on an error: $err : FAIL"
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
