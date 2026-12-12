# issue 1945 -- the Waveform Viewer: a trace onto an empty strip, an emptied
# strip, and two older defects of `u`.
#
#   tests/headless/run_suites.sh [--nogui] test_wave_empty_strip_and_undo_1945
#
# Three answers of the user of the morning of 2026-12-07 (cards
# `trace-onto-existing-empty-strip`, `emptied-strip-keeps-y-unit` and
# `wave-viewer-older-undo`; issue 1942, Open 1, 13, 10 and 11):
#
#   "An empty strip nobody set anything on takes the kind of the trace that
#    lands on it. The rule Split Strip now uses: a strip you set keeps its own."
#   "A strip that is emptied drops its Y unit."
#   "Repair both." (the first `u` after an AC run turned the Bode plot linear;
#    after `u` of a split a strip that was automatic stored the window it
#    showed, and the next run on another sweep was not fitted)
#
#   TK  both arms: a trace that lands on an empty strip, on the model
#       (wviewer::move_trace_in_graphs, wviewer::move_traces_in_graphs,
#       wviewer::land_born).
#   CL  both arms: a strip a move or a delete leaves empty drops its Y unit
#       (wviewer::strip_emptied, wviewer::delete_in_graphs).
#   UN  both arms: the step of a run's own plot that put the same traces back
#       (wviewer::replace_step_kind, strip by strip), the mark of a Log X the
#       user set (wviewer::xkind_user).
#   TD  display: the real viewer: a trace dragged onto a strip Graph > Add
#       Graph put there; onto one with a tick set; the command read from a file
#       without the word; the emptied strip's unit and Split Strip after it;
#       `u` and `U` as keys until nothing changes.
#   TU  display: Split Strip, a drag, a delete, then `u`, then a new run on
#       another sweep: the strip is fitted; a box zoom comes back with `u`.
#   TR  display: wviewer::owned_clear (the door of a run's own plot) and the
#       same traces put back: `u` leaves the axis kind the plot set, and gives
#       back a Log X the user had set.
#   PS  both arms: a paste onto an empty strip, on the model.
#   TA  display: TR1 and TR5 through real runs of ASE-L (a transient and two AC
#       analyses of tb_ft_test_2 on the registry ngspice; a lowercase skip
#       line where that simulator is not installed).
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
set scratch [test_scratch wvempty1945]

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
# ============================================================================
set bode [S traces [list [T a] [T b] [T c]] logx 1 x1 3 x2 6 y1 -1 y2 5 yunit dB]
set added [S x1 0 x2 9 y1 0 y2 9]
check "TK1 land_born, what a trace that lands on a strip that EXISTED does to it under the rule of the menus (2): an empty strip nobody has set an axis of takes the kind (1); an empty strip with Log X or Log Y ticked keeps its ticks and takes the unit alone (2); a strip that holds a trace drops its unit for a trace of another unit (3, issue 1971) and nothing else; under the older rules (0, 1) nothing, whatever the strip" \
  [list [lmap g [list [S] $added [S logx 1] [S logy 1] [S traces [list [T k]]] notadict] { pcall {wviewer::land_born 2 $g} }] \
        [lmap k {0 1 {} x} { pcall {wviewer::land_born $k [S]} }]] \
  {{1 1 2 2 3 0} {0 0 0 0}}
check "TK2 the card: a trace of a Bode strip (Log X, dB, the powers 3 to 6) moved onto an empty strip nobody set anything on: the strip takes Log X, the unit and the X window of the strip the trace leaves, its Y is fitted, Log Y is not taken" \
  [kvs [pcall {wviewer::move_trace_in_graphs [list $bode $added] 0 1 1 [wviewer::land_born 2 $added]}]] \
  {{1 0 3 6 -1 5 dB} {1 0 3 6 {} {} dB}}
check "TK3 ...a strip you set keeps its own: Log Y ticked on the empty strip: it stays linear in X and logarithmic in Y, fitted, and reads in the unit of the trace (a unit is the trace's); Log X ticked on an empty strip under a trace of a LINEAR strip: it stays logarithmic" \
  [list [kv [lindex [pcall {wviewer::move_trace_in_graphs [list $bode [S logy 1 x1 0 x2 9]] 0 1 1 [wviewer::land_born 2 [S logy 1]]}] 1]] \
        [kv [lindex [pcall {wviewer::move_trace_in_graphs [list [S traces [list [T a] [T b]] x1 2 x2 3] [S logx 1]] 0 1 1 [wviewer::land_born 2 [S logx 1]]}] 1]]] \
  {{0 1 {} {} {} {} dB} {1 0 {} {} {} {} -}}
check "TK4 ...without the rule (a line of a log written before): the empty strip keeps its linear X and gets no unit, as it did" \
  [kv [lindex [pcall {wviewer::move_trace_in_graphs [list $bode $added] 0 1 1}] 1]] {0 0 {} {} {} {} -}
set tk5 [pcall {wviewer::move_traces_in_graphs [list $bode $added] {{0 1} {0 2}} 1 2}]
check "TK5 several traces dragged together (move_traces_in_graphs with the rule, its last argument 2): the empty strip takes the kind once, with the first trace, and holds both; without the rule it stays linear" \
  [list [names $tk5] [kvs $tk5] [kv [lindex [pcall {wviewer::move_traces_in_graphs [list $bode $added] {{0 1} {0 2}} 1}] 1]]] \
  {{a {b c}} {{1 0 3 6 -1 5 dB} {1 0 3 6 {} {} dB}} {0 0 {} {} {} {} -}}
check "TK6 a strip that already holds a trace keeps its kind and its windows under the rule too" \
  [kv [lindex [pcall {wviewer::move_trace_in_graphs [list $bode [S traces [list [T k]] x1 0 x2 9 y1 0 y2 9]] 0 1 1 [wviewer::land_born 2 [S traces [list [T k]]]]}] 1]] {0 0 0 9 0 9 -}
check "TK8 an empty strip of ANOTHER subwindow nobody set anything on takes the kind too and is fitted in X (another subwindow is another axis)" \
  [kv [lindex [pcall {wviewer::move_trace_in_graphs [list [dict replace $bode sw 1] [dict replace $added sw 2]] 0 1 1 [wviewer::land_born 2 $added]}] 1]] {1 0 {} {} {} {} dB}
check "TK9 an empty strip that still holds the unit of traces that left it (a state saved before this issue) and has Log X ticked, under a trace of the Bode strip: it reads in dB, not in the unit it held; under a trace of a strip without a unit: in none" \
  [list [kv [lindex [pcall {wviewer::move_trace_in_graphs [list $bode [S logx 1 yunit deg]] 0 1 1 [wviewer::land_born 2 [S logx 1 yunit deg]]}] 1]] \
        [kv [lindex [pcall {wviewer::move_trace_in_graphs [list [S traces [list [T a] [T b]] logx 1 x1 3 x2 6] [S logx 1 yunit deg]] 0 1 1 [wviewer::land_born 2 [S logx 1 yunit deg]]}] 1]]] \
  {{1 0 3 6 {} {} dB} {1 0 3 6 {} {} -}}
check "TK7 the sentence for a last word that is not the mark names the word to write and says nothing was changed" \
  [pcall {wviewer::land_why wviewer::move_trace linear}] \
  "wviewer: wviewer::move_trace: 'linear' is not a word of this command; write kind2 there for an empty strip that takes the axis kind of the strip the trace comes from, or leave the word out. Nothing was changed."

# ============================================================================
# CL: a strip that is emptied drops its Y unit
# ============================================================================
set phase [S traces [list [T p]] logx 1 x1 3 x2 6 y1 -180 y2 0 yunit deg]
check "CL1 the last trace of a strip in deg moved away: the strip it leaves has no unit (before, it kept deg and the next trace to land read in it); under the older rule too; a strip that keeps a trace keeps its unit" \
  [list [yu [pcall {wviewer::move_trace_in_graphs [list $phase [S traces [list [T k]]]] 0 0 1}]] \
        [yu [pcall {wviewer::move_trace_in_graphs [list $bode $added] 0 1 1}]]] \
  {{- -} {dB -}}
check "CL2 the traces of a strip deleted (delete_in_graphs): the strip left empty has no unit; one that keeps a trace keeps it" \
  [list [yu [lindex [pcall {wviewer::delete_in_graphs [list $phase $bode] {} {0 {0} 1 {1}}}] 0]]] {{- dB}}
check "CL3 strip_emptied: an empty strip with a unit loses it and nothing else; a strip with a trace, an empty strip without a unit and what is no strip are handed back as they are" \
  [list [pcall {wviewer::strip_emptied [S logx 1 yunit deg x1 3]}] [pcall {wviewer::strip_emptied $phase}] [pcall {wviewer::strip_emptied [S]}] [pcall {wviewer::strip_emptied notadict}] \
        [yu [pcall {wviewer::strips_emptied [list [S yunit dB] $phase]}]]] \
  [list [S logx 1 x1 3] $phase [S] notadict {- deg}]
check "CL4 the card's steps on the model: the phase strip emptied, then Split Strip of the Bode strip under the rule of the menus uses it: the trace on it reads in dB (before: deg)" \
  [yu [pcall {wviewer::split_graph_in_graphs [list $bode [lindex [lindex [wviewer::delete_in_graphs [list $bode $phase] {} {1 {0}}] 0] 1]] 0 -1 0 2}]] \
  {dB dB dB}

# ============================================================================
# UN: the step of a run's own plot that put the same traces back
# ============================================================================
set tran [S traces [list [T out] [T minus]] auto 1 own 1]
check "UN2 replace_step_kind, the step u puts back: a step marked by the door of a run's own plot that holds the same plot comes back with the strips on screen (their Log X); an unmarked step that holds the same strips (an edit of an axis) as it is; a marked step with other traces as it is" \
  [list [pcall {wviewer::replace_step_kind [list [list $tran] 0 {} replace] [list [dict replace $tran logx 1]]}] \
        [pcall {wviewer::replace_step_kind [list [list $tran] 0] [list [dict replace $tran logx 1]]}] \
        [pcall {wviewer::replace_step_kind [list [list $tran] 0 {} replace] [list [dict replace $tran traces [list [T out]]]]}]] \
  [list [list [list [dict replace $tran logx 1]] 0 {} replace] [list [list $tran] 0] [list [list $tran] 0 {} replace]]
# THE THIRD PASS (the reader's second look, S2 and S3): strip by strip
# (issue 1971: the Y range is one the user TYPED, so it carries the mark; a
# window the strip merely stored is left out of the step, rows YT of
# test_wave_axis_undo_and_follow_1971)
set stp [dict replace $tran x1 0 x2 1e-7 y1 0.5 y2 1.5 ytyped {0.5 1.5}]
set bod [dict replace $tran logx 1 yunit dB]
check "UN5 the step of a run's plot comes back STRIP BY STRIP: a strip with the same traces, no mark of the user and another kind than on screen keeps the kind and the X window on screen (a typed Y range and a stored X window of the transient: Log X stays, the X is the screen's, the Y range comes back) and reads in the unit on screen; beside it in the same step a strip the user marked keeps its own kind and window; a strip whose traces differ and whose kind is the plot's own for the data in view comes back as it is; in a step with fewer strips than the screen each strip is judged against the strip in its place" \
  [list [kvs [lindex [pcall {wviewer::replace_step_kind [list [list $stp [dict replace $stp xkindby user]] 0 {} replace] [list $bod $bod]}] 0]] \
        [kvs [lindex [pcall {wviewer::replace_step_kind [list [list [dict replace $stp traces [list [T out]]]] 0 {} replace] [list $bod]}] 0]] \
        [kvs [lindex [pcall {wviewer::replace_step_kind [list [list $stp] 0 {} replace] [list $bod $bod]}] 0]]] \
  {{{1 0 {} {} 0.5 1.5 dB} {0 0 0 1e-7 0.5 1.5 dB}} {{0 0 0 1e-7 0.5 1.5 -}} {{1 0 {} {} 0.5 1.5 dB}}}
check "UN5 ...a strip of the SAME kind as on screen comes back with its own windows, as it always did" \
  [kvs [lindex [pcall {wviewer::replace_step_kind [list [list [dict replace $stp logx 1]] 0 {} replace] [list $bod]}] 0]] {{1 0 0 1e-7 0.5 1.5 dB}}
# THE FOURTH PASS (the reader's T1): a strip that comes back with OTHER traces
set two [dict replace $tran x1 0 x2 1e-7]
set one [dict replace $two traces [list [T out]]]
set bz  [dict replace $tran traces [list [T out]] logx 1 x1 3 x2 6]
check "UN6 no strip is left on the other analysis' X axis: (a) the step holds a linear strip of two traces on the transient's window, the screen (an AC result) one trace on Log X zoomed to the powers 3 to 6: the strip comes back with its two traces on Log X and that window; (b) the step holds a split (two linear strips), the screen one logarithmic strip and an empty one: both come back logarithmic on the screen's window; a strip of the step where the screen has none too; the Y of each as the step holds it" \
  [list [kvs [lindex [pcall {wviewer::replace_step_kind [list [list [dict replace $two y1 0.5 y2 1.5 ytyped {0.5 1.5}]] 0 {} replace] [list $bz] ac}] 0]] \
        [kvs [lindex [pcall {wviewer::replace_step_kind [list [list $one [dict replace $one traces [list [T minus]]]] 0 {} replace] [list [dict replace $tran logx 1] [S]] ac}] 0]] \
        [kvs [lindex [pcall {wviewer::replace_step_kind [list [list $one $one] 0 {} replace] [list $bz] ac}] 0]]] \
  {{{1 0 3 6 0.5 1.5 -}} {{1 0 {} {} {} {} -} {1 0 {} {} {} {} -}} {{1 0 3 6 {} {} -} {1 0 3 6 {} {} -}}}
check "UN6 ...the other way round (the step a Bode strip of two traces, the screen a transient of one): linear, on the automatic X when no strip on screen has a typed one; a strip whose kind the USER set keeps it; an empty strip of the step and a strip whose kind is the plot's own already come back as they are (their own windows); a step that is no run's as it is" \
  [list [kvs [lindex [pcall {wviewer::replace_step_kind [list [list [dict replace $tran logx 1 x1 3 x2 6]] 0 {} replace] [list $one] tran}] 0]] \
        [kvs [lindex [pcall {wviewer::replace_step_kind [list [list [dict replace $two xkindby user]] 0 {} replace] [list $bz] ac}] 0]] \
        [kvs [lindex [pcall {wviewer::replace_step_kind [list [list [S logx 1 x1 3 x2 6] $two] 0 {} replace] [list $one $one] tran}] 0]] \
        [kvs [lindex [pcall {wviewer::replace_step_kind [list [list $two] 0] [list $bz] ac}] 0]]] \
  {{{0 0 0 1e-7 {} {} -}} {{0 0 0 1e-7 {} {} -}} {{1 0 3 6 {} {} -} {0 0 0 1e-7 {} {} -}} {{0 0 0 1e-7 {} {} -}}}

# THE CLOSING PASS (the reader's F1): two subwindows
set n1 [dict replace $bz sw 1 x1 3 x2 5]
set n2 [dict replace $tran logx 1 sw 2]
set w1 [dict replace $two sw 1]
set w2a [dict replace $one sw 2]
set w2b [dict replace $one traces [list [T minus]] sw 2]
check "UN7 two subwindows: on screen subwindow 1 holds a Log X strip zoomed to the powers 3 to 5, subwindow 2 a Log X strip on the whole range; the step brings back a strip with other traces in subwindow 1 and a split in subwindow 2: the strip of subwindow 1 takes 3 to 5, the two strips of subwindow 2 the automatic X of their OWN subwindow (the fourth pass gave them subwindow 1's 3 to 5); a strip of a subwindow that has no strip of the plot's kind on screen is automatic too" \
  [list [kvs [lindex [pcall {wviewer::replace_step_kind [list [list $w1 $w2a $w2b] 0 {} replace] [list $n1 $n2] ac}] 0]] \
        [kvs [lindex [pcall {wviewer::replace_step_kind [list [list $w1 $w2a] 0 {} replace] [list $n1] ac}] 0]]] \
  {{{1 0 3 5 {} {} -} {1 0 {} {} {} {} -} {1 0 {} {} {} {} -}} {{1 0 3 5 {} {} -} {1 0 {} {} {} {} -}}}

# (the repair pass after the second reader)
set usr [dict replace $tran xkindby user]
check "UN3 a Log X the USER set and a run's plot overwrote comes back with the step (the reader's M1): the marked step of a run whose strip carries the user's mark and another kind than the strip on screen is put back as it is, and so is one with the mark and the same kind as on screen" \
  [list [pcall {wviewer::replace_step_kind [list [list $usr] 0 {} replace] [list [dict replace $tran logx 1]]}] \
        [pcall {wviewer::replace_step_kind [list [list $usr] 0 {} replace] [list $tran]}]] \
  [list [list [list $usr] 0 {} replace] [list [list $usr] 0 {} replace]]
set mk {xkindby user}
check "UN4 the mark stands only for a kind that DIFFERS from the plot's own for what the strip shows (the reader's S1): xkind_user, given the analysis in view: Log X on a strip of an AC result is the plot's own (no mark), Log X off there is the user's (mark); on a transient the other way round; a trace with an X of its own on an AC result is plotted linear, so Log X there is the user's; an empty strip: Log X ticked is the user's, unticked not; a kind set BACK to the plot's own takes a mark off" \
  [lmap {g st} [list [S traces [list [T a]] logx 1] ac  [S traces [list [T a]]] ac  [S traces [list [T a]] logx 1] tran  [S traces [list [T a]]] tran \
                     [S traces [list [dict replace [T a] sweep b]] logx 1] ac  [S logx 1] ac  [S] ac  [dict replace [S traces [list [T a]]] {*}$mk] tran] { wviewer::dget [pcall {wviewer::xkind_user $g $st}] xkindby - }] \
  {- user user - user user - -}
check "UN4 ...a plot's axis rule that CHANGES Log X on a strip it fills takes the mark off (the kind is the plot's own then); one that finds the kind it would set leaves the strip as it is" \
  [lmap g [list [pcall {wviewer::axis_apply [dict replace [S traces [list [T a]]] {*}$mk] 1 ac}] \
                [pcall {wviewer::axis_apply [dict replace [S traces [list [T a]] logx 1] {*}$mk] 1 ac}]] { list [wviewer::dget $g logx -] [wviewer::dget $g xkindby -] }] \
  {{1 -} {1 user}}
check "UN4 ...a strip that TAKES the kind of a trace that lands on it (a move, a paste) loses the mark too: Log X ticked and unticked again on an empty strip leaves it one nobody set, with the mark; the kind it takes is the trace's" \
  [list [lmap g [list [lindex [pcall {wviewer::move_trace_in_graphs [list $bode [dict replace [S] {*}$mk]] 0 1 1 [wviewer::land_born 2 [dict replace [S] {*}$mk]]}] 1] \
                      [lindex [pcall {wviewer::paste_traces_in_graphs [list $bode [dict replace [S] {*}$mk]] [list [list [T p]]] {1} {{{}}} {{logx 1 yunit dB}}}] 1]] { list [wviewer::dget $g logx -] [wviewer::dget $g xkindby -] }]] \
  {{{1 -} {1 -}}}
check "UN4 ...the other door where a user sets the kind, Linear/Log of the axis menu (axis_scale_graphs, given the analysis in view): Log chosen for X of a transient strip marks it; Log chosen back for X of an AC strip that was made linear takes the mark off; Log chosen for Y does not mark (the mark is about X)" \
  [list [lmap g [pcall {wviewer::axis_scale_graphs [dict create sharedx 0 graphs [list [S traces [list [T a]]]]] 0 x 1 tran}] { list [wviewer::dget $g logx -] [wviewer::dget $g xkindby -] }] \
        [lmap g [pcall {wviewer::axis_scale_graphs [dict create sharedx 0 graphs [list [dict replace [S traces [list [T a]]] {*}$mk]]] 0 x 1 ac}] { list [wviewer::dget $g logx -] [wviewer::dget $g xkindby -] }] \
        [lmap g [pcall {wviewer::axis_scale_graphs [dict create sharedx 0 graphs [list [S traces [list [T a]]]]] 0 y 1 tran}] { list [wviewer::dget $g logy -] [wviewer::dget $g xkindby -] }]] \
  {{{1 user}} {{1 -}} {{1 -}}}

# ============================================================================
# PS: a paste lands a trace too (the reader's L1)
# ============================================================================
# a key of a dict, or the text itself when it is none (an ERR: of pcall)
proc dgk {d k} { if {[catch {dict get $d $k} r]} { return $d } ; return $r }
set kd {{logx 1 yunit dB}}
proc ps {D {kinds {}}} { kv [lindex [pcall {wviewer::paste_traces_in_graphs [list $::bode $D] [list [list [T p]]] {1} {{{}}} $kinds}] 1] }
check "PS1 a trace copied from a Bode strip (Log X, dB) and pasted onto an empty strip nobody set anything on: the strip takes Log X and the unit, its windows are fitted; onto a strip with Log Y ticked: the ticks stay and it reads in dB; onto an emptied strip that still holds deg and Log X: it reads in dB" \
  [list [ps $added $kd] [ps [S logy 1 x1 0 x2 9] $kd] [ps [S logx 1 yunit deg] $kd]] \
  {{1 0 {} {} {} {} dB} {0 1 {} {} {} {} dB} {1 0 {} {} {} {} dB}}
check "PS2 ...without the kinds (a line of a session log written before): as before, the strip keeps its linear X and gets no unit, and a stale unit stays; a strip that holds a trace keeps its kind and its windows with the kinds too" \
  [list [ps $added] [ps [S logx 1 yunit deg]] [ps [S traces [list [T k]] x1 0 x2 9 y1 0 y2 9] $kd]] \
  {{0 0 {} {} {} {} -} {1 0 {} {} {} {} deg} {0 0 0 9 0 9 -}}
check "PS3 what a copy keeps of the strips its traces come from (strip_kind, clip_kinds): one kind per strip, in the order of the groups; a copy made before this issue has none" \
  [list [pcall {wviewer::strip_kind $bode}] \
        [pcall {wviewer::clip_kinds [list [dict create gi 2 tr [T a] kind {logx 1 yunit dB}] [dict create gi 0 tr [T b] kind {logx 0 yunit {}}] [dict create gi 2 tr [T c] kind {logx 1 yunit dB}]]}] \
        [pcall {wviewer::clip_kinds [list [dict create gi 0 tr [T a]]]}]] \
  {{logx 1 yunit dB} {{logx 1 yunit dB} {logx 0 yunit {}}} {{}}}
check "LT1 layout_emptied (every tab of a loaded state goes through it): the empty strip of a layout loses its unit, the strip with traces keeps it, the other keys of the layout stay" \
  [list [yu [dgk [pcall {wviewer::layout_emptied [dict create sharedx 1 graphs [list $phase [S logx 1 yunit deg]]]}] graphs]] \
        [dgk [pcall {wviewer::layout_emptied [dict create sharedx 1 graphs {}]}] sharedx] [pcall {wviewer::layout_emptied notadict}]] \
  {{deg -} 1 notadict}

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

  # --------------------------------------------------------------------------
  # TD: a trace dragged onto an empty strip
  # --------------------------------------------------------------------------
  set r0 [one3 1]
  setk 0 yunit dB
  wviewer::clear_history $tok
  set P0 [seen]
  set r1 [minvoke $::vtop.wvmenubar.graph {Add Graph}]
  set P1 [seen]
  set ::a_log {}
  set dr [drag 0 1 1]
  set P2 [seen]
  check "TD1 the card: a Bode strip (Log X, dB, three traces, the powers 0 to 6), Graph > Add Graph (an empty linear strip nobody touches), the second trace DRAGGED into it: the strip is logarithmic on the powers 0 to 6 like the strip the trace left and reads in dB (before: a linear strip on 1 to 1e6 beside the logarithmic one, no unit); the line written carries the word kind2" \
    [list $r0 $r1 $dr [trs] [logs] [same_wins [xs] {{0 6} {0 6}}] [units] [slines]] \
    [list 1 ok {1 0} {{a1 b1} a2} {{1 0} {1 0}} 1 {dB dB} [list [list wviewer::move_trace 0 1 1 $tok kind2]]]
  set wu [walk keyu]
  set wU [walk keyU]
  check "TD2 ...u pressed until nothing changes walks the hand list back (the drag, Graph > Add Graph): two presses, after the first the Bode strip with its three traces over the empty linear strip, after the second the Bode strip alone; U until nothing changes: two presses, ending on the picture after the drag (the taken kind comes back)" \
    [list [llength $wu] [expr {[lindex $wu 0] eq $P1}] [expr {[lindex $wu 1] eq $P0}] [llength $wU] [expr {[lindex $wU 0] eq $P1}] [expr {[lindex $wU 1] eq $P2}]] {2 1 1 2 1 1}

  one3 1
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  axes 1 {logy 1}
  set dr [drag 0 1 1]
  check "TD3 a strip you set keeps its own: Graph > Add Graph, Log Y ticked for it in Graph > Axes..., the trace dragged into it: the strip stays linear in X and logarithmic in Y" \
    [list $dr [trs] [logs]] {{1 0} {{a1 b1} a2} {{1 0} {0 1}}}

  one3 1
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  set ::a_log {}
  set r [pcall {wviewer::move_trace 0 1 1 $tok}]
  update ; ctx
  check "TD4 the command WITHOUT the word, read from a file (this suite; a session log written before): the move runs the older way, the empty strip keeps its linear X, and the line written carries no word" \
    [list $r [trs] [logs] [slines]] [list 0 {{a1 b1} a2} {{1 0} {0 0}} [list [list wviewer::move_trace 0 1 1 $tok]]]
  # the same command TYPED BY HAND: the name of the file being read is cleared
  # for the call and put back (row SP9 of test_wave_split_keeps_axis_kind_1942)
  one3 1
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  set ::a_log {}
  set me1945 [info script]
  info script {}
  set r [pcall {wviewer::move_trace 0 1 1 $tok}]
  info script $me1945
  update ; ctx
  check "TD4 ...typed by hand (no file is being read) the command does what the drag does: the strip is logarithmic, and the line carries the word" \
    [list $r [logs] [slines]] [list 0 {{1 0} {1 0}} [list [list wviewer::move_trace 0 1 1 $tok kind2]]]
  set ::a_said {}
  set g0 [lay]
  set r [pcall {wviewer::move_trace 0 0 1 $tok linear}]
  check "TD5 another last word is refused with a sentence that names the word, and nothing is changed" \
    [list $r [expr {[lay] eq $g0}] [lindex $::a_said end]] \
    [list {} 1 "wviewer: wviewer::move_trace: 'linear' is not a word of this command; write kind2 there for an empty strip that takes the axis kind of the strip the trace comes from, or leave the word out. Nothing was changed."]

  # --------------------------------------------------------------------------
  # TD: an emptied strip drops its Y unit
  # --------------------------------------------------------------------------
  one3 1
  setk 0 yunit dB
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  wviewer::set_target_strip 1 $tok
  wviewer::plot_signals $tok {a1 a2}
  update ; ctx
  # what an AC plot of two phase traces leaves on the strip
  setk 1 logx 1 yunit deg x1 {} x2 {} y1 {} y2 {}
  wviewer::set_target_strip 0 $tok
  wviewer::clear_history $tok
  set Q0 [list [seen] [units]]
  set r [pcall {wviewer::delete_items {} {{1 0} {1 1}} {} $tok}]
  update ; ctx
  set Q1 [list [seen] [units]]
  check "TD6 the card: two phase traces on an added strip (it reads in deg) are deleted: the emptied strip shows no unit (before: deg)" \
    [list [lindex $Q0 1] $r [trs] [units]] {{dB deg} 2 {{a1 a2 b1} {}} {dB {}}}
  set r [minvoke $::vtop.wvmenubar.graph {Split Strip}]
  set Q2 [list [seen] [units]]
  check "TD7 ...the user's next action, Graph > Split Strip of the Bode strip, which uses that strip: every strip reads in dB (before: the trace on the used strip read in deg)" \
    [list $r [trs] [units] [logs]] {ok {a1 a2 b1} {dB dB dB} {{1 0} {1 0} {1 0}}}
  set wu [walk2 keyu]
  set wU [walk2 keyU]
  check "TD8 ...u until nothing changes: two presses (the split, the delete), and after the second the two phase traces are back on their strip, which reads in deg again; U until nothing changes: two presses, the emptied strip without a unit and then the three strips in dB" \
    [list [llength $wu] [expr {[lindex $wu 0] eq $Q1}] [expr {[lindex $wu 1] eq $Q0}] [llength $wU] [expr {[lindex $wU 0] eq $Q1}] [expr {[lindex $wU 1] eq $Q2}]] {2 1 1 2 1 1}
  keyu
  keyu
  set u0 [lindex [units] 1]
  drag 1 0 0
  set dr [drag 1 0 0]
  set r [list [trs] [lindex [units] 1]]
  keyu
  check "TD9 the same by a move (back on the two phase traces with u, u): both dragged to the strip above, one after the other: the strip they leave empty shows no unit (before: deg); u: the last one is back on it and it reads in deg again" \
    [list $u0 $dr $r [trs] [lindex [units] 1]] {deg {1 4} {{{a1 a2 b1 a1 a2} {}} {}} {{a1 a2 b1 a1} a2} deg}

  # a state SAVED BEFORE THIS ISSUE that holds the emptied strip with its unit:
  # the view of the two strips, the phase strip's traces taken out of the
  # saved text as that tree left them (traces gone, the unit kept)
  one3 1
  setk 0 yunit dB
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  setk 1 logx 1 yunit deg
  set vd [pcall {wviewer::snapshot $tok {}}]
  set vg [dict get $vd graphs]
  set held [wviewer::dget [lindex $vg 1] yunit {}]
  if {$held eq {}} { set vg [lreplace $vg 1 1 [dict replace [lindex $vg 1] yunit deg]] }
  dict set vd graphs $vg
  one3 0
  set r [pcall {wviewer::restore $tok $vd $::arawf dc}]
  update ; ctx
  set u1 [units]
  set t1 [trs]
  wviewer::set_target_strip 0 $tok
  set r2 [minvoke $::vtop.wvmenubar.graph {Split Strip}]
  check "TD10 a state that holds an EMPTY strip with the unit deg (saved before this issue) is loaded: the strip shows no unit (before: deg), and Graph > Split Strip of the Bode strip then gives three strips in dB" \
    [list $r [wviewer::dget [lindex [dict get $vd graphs] 1] yunit {}] $t1 $u1 $r2 [units]] {1 deg {{a1 a2 b1} {}} {dB {}} ok {dB dB dB}}

  # --------------------------------------------------------------------------
  # TU: after `u` an automatic strip is automatic
  # --------------------------------------------------------------------------
  proc after_u {what script} {
    one3 0
    set W0 [wins]
    uplevel 1 $script
    update ; ctx
    set k [keyu]
    set W1 [wins]
    set st [stored]
    set r [newrun 5.0]
    return [list $k [same_wins $W1 $W0] $st $r [same_wins [xs] {{0 5}}]]
  }
  check "TU0 control: an automatic strip of three traces on a sweep of 1 to 1e6, then a new run on a sweep of 0 to 5: the strip is fitted to 0 to 5" \
    [list [one3 0] [same_wins [xs] {{1 1e6}}] [stored] [newrun 5.0] [same_wins [xs] {{0 5}}]] {1 1 {{a a a a}} 1 1}
  check "TU1 the card: Split Strip, u (the picture of the strip before), then the user's next action, a new run on a sweep of 0 to 5: the strip is fitted to 0 to 5 (before: it stayed on 1 to 1e6, because u left it storing the window it showed)" \
    [after_u split { wviewer::split_strip 0 $tok kind2 }] {ok 1 {{a a a a}} 1 1}
  check "TU2 ...the same after u of a delete of a trace" \
    [after_u delete { wviewer::delete_items {} {{0 1}} {} $tok }] {ok 1 {{a a a a}} 1 1}
  check "TU3 ...and after u of Move to Separate Strip (the menu's command)" \
    [after_u separate { wviewer::move_trace_to_new_strip 0 1 $tok kind2 }] {ok 1 {{a a a a}} 1 1}
  one3 0
  set Wz [b3box 0]
  set dz [depth]
  wviewer::split_strip 0 $tok kind2
  update ; ctx
  set k [keyu]
  set Wu [wins]
  set su [stored]
  keyU
  set nU [nstrips]
  check "TU4 a window the user zoomed with a box comes back with u as it was (the step holds it beside the strip, which stays automatic), and U gives the three strips again" \
    [list [expr {![same_wins $Wz {{1 1e6 1 13}}]}] $k [same_wins $Wu $Wz] $su $nU] {1 ok 1 {{a a a a}} 3}

  # --------------------------------------------------------------------------
  # TR: the step of a run's own plot that put the same traces back
  # --------------------------------------------------------------------------
  # the traces of the strip marked as ASE-L's, on its own strip: what a run's
  # plot leaves; `lg` the Log X the plot's axis rule gave the strip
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
  one3 0
  runplot {a1 a2} 0
  wviewer::clear_history $tok
  set n [pcall {wviewer::owned_clear $tok}]
  set d1 [depth]
  runplot {a1 a2} 1
  set B1 [seen]
  set d2 [depth]
  set k [keyu]
  check "TR1 the card: a strip the run before plotted linear, a run whose plot takes its traces out (wviewer::owned_clear, one step) and puts THE SAME traces back with Log X: u does not untick Log X of the Bode plot (before: the first u turned it linear); the step is one step as it was, and the picture after the press is the one before it" \
    [list $n $d1 $d2 $k [logs] [expr {[seen] eq $B1}] [depth]] {2 {1 0} {1 0} ok {{1 0}} 1 {0 1}}
  axes 0 {logx 0}
  set d3 [depth]
  set k [keyu]
  set l1 [logs]
  keyu
  check "TR2 ...an axis the USER sets after that is a step of its own: Log X unticked in Graph > Axes..., u gives Log X back, and a second u finds nothing to undo" \
    [list $d3 $k $l1 [logs] [depth]] {{1 0} ok {{1 0}} {{1 0}} {0 1}}
  runplot {a1 a2} 0
  wviewer::clear_history $tok
  pcall {wviewer::owned_clear $tok}
  runplot {b1} 0
  set d4 [depth]
  keyu
  check "TR3 a run that plots OTHER traces: the step stands, and u brings the replaced traces back (issue 1765)" \
    [list $d4 [trs] [depth]] {{1 0} {{a1 a2}} {0 1}}

  runplot {a1 a2} 1
  wviewer::clear_history $tok
  pcall {wviewer::owned_clear $tok}
  runplot {a1 a2} 1
  set B4 [seen]
  set d5 [depth]
  keyu
  check "TR4 a run that plots the same traces on the SAME axis kind: one step as it always was, u takes it and the picture stays" \
    [list $d5 [expr {[seen] eq $B4}] [depth]] {{1 0} 1 {0 1}}

  # ---- the repair pass after the second reader -------------------------------
  # trace `ni` of strip 0 selected, as a click on it leaves it on the rect
  proc pick {ni} {
    ctx
    pcall {wviewer::with_edit $::tok [list xschem setprop -fast rect 2 0 hilight_wave $ni]}
  }
  # M1 on the fixture, whose data is a DC sweep (the plot's own kind is LINEAR
  # there): Log X TICKED by the user, a run whose plot unticks it again, u, u,
  # U, U. (The Bode plot with Log X unticked is rows TA2, through real runs.)
  one3 0
  runplot {a1 a2} 0
  wviewer::clear_history $tok
  axes 0 {logx 1}
  set m0 [list [logs] [wviewer::dget [lindex [lay] 0] xkindby -]]
  pcall {wviewer::owned_clear $tok}
  runplot {a1 a2} 0
  set m1 [list [logs] [depth]]
  set w {}
  foreach k {keyu keyu keyU keyU} { $k ; lappend w [lindex [logs] 0 0] }
  check "TR5 a linear plot, Log X TICKED by the user in Graph > Axes... (the strip carries the user's mark: the kind is not the plot's own), then a run whose plot puts the same traces back linear: the first u gives the user's Log X back, the second the linear axis (the step of the tick), U Log X, U linear again (the first pass of this issue showed nothing at all four presses)" \
    [list $m0 $m1 $w [depth]] {{{{1 0}} user} {{{0 0}} {2 0}} {1 0 1 0} {2 0}}

  # S1 (the third pass): Log X ticked and UNTICKED again before the run
  one3 0
  runplot {a1 a2} 0
  wviewer::clear_history $tok
  axes 0 {logx 1}
  axes 0 {logx 0}
  set s0 [list [logs] [wviewer::dget [lindex [lay] 0] xkindby -]]
  pcall {wviewer::owned_clear $tok}
  runplot {a1 a2} 1
  set k [keyu]
  check "TR6 a linear plot, Log X ticked and unticked again in Graph > Axes... (the kind is the plot's own again: no mark), then a run whose plot puts the same traces back with Log X: u leaves Log X (the second pass kept the mark, and u turned the plot linear)" \
    [list $s0 $k [logs]] {{{{0 0}} -} ok {{1 0}}}
  # S2 (the third pass): the step holds more than the kind
  one3 0
  runplot {a1 a2} 0
  wviewer::clear_history $tok
  axes 0 {y1 0.5 y2 1.5}
  pcall {wviewer::owned_clear $tok}
  runplot {a1 a2} 1
  set X0 [xs]
  set k [keyu]
  check "TR7 a linear plot with a Y RANGE TYPED in Graph > Axes..., then a run whose plot puts the same traces back with Log X and without the range: u gives the typed Y range back and leaves Log X and the X window on screen (before this pass u turned the plot linear)" \
    [list $k [logs] [lrange [lindex [model] 0] 2 3] [same_wins [xs] $X0]] {ok {{1 0}} {0.5 1.5} 1}
  set k [keyU]
  check "TR7 ...U gives back what u took: the plot without the typed range, Log X" \
    [list $k [logs] [lrange [lindex [stored] 0] 2 3] [same_wins [xs] $X0]] {ok {{1 0}} {a a} 1}
  one3 0
  runplot {a1 a2} 0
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
  pcall {wviewer::owned_clear $tok}
  runplot {a1 a2} 1
  set X0 [xs]
  set k [keyu]
  check "TR8 a linear plot, Graph > Add Graph, the empty strip moved to the first place (a move writes the windows on screen into the strips) and Delete Empty Strips: the strip stores the windows it shows; then a run whose plot puts the same traces back with Log X: u leaves Log X and the X window on screen (before this pass the new curves stood on the old linear window)" \
    [list $rd $st0 $k [logs] [same_wins [xs] $X0] [lrange [lindex [stored] 0] 0 1]] {1 {{F F F F}} ok {{1 0}} 1 {a a}}

  # T1 (the fourth pass): the step of a run brings back OTHER traces. The
  # fixture's data is a DC sweep (the plot's own kind is linear), so these are
  # the card's two sequences the other way round; rows TA7 and TA8 run them on
  # a real transient and a real AC result.
  one3 0
  runplot {a1 a2} 1
  wviewer::clear_history $tok
  pcall {wviewer::owned_clear $tok}
  runplot {a1} 0
  set X0 [xs]
  set k [keyu]
  set t1 [list $k [trs] [logs] [same_wins [xs] $X0]]
  keyU
  check "TR9 a logarithmic plot of two traces, then a run that plots ONE of them, linear (an output unticked for the plot): u brings the two traces back on the linear X the data in view is plotted on, on the window the screen showed (before this pass: on Log X, the other analysis' axis); U gives the one trace back, linear" \
    [list $t1 [trs] [logs]] {{ok {{a1 a2}} {{0 0}} 1} a1 {{0 0}}}
  one3 0
  runplot {a1 a2} 1
  wviewer::clear_history $tok
  pcall {wviewer::split_strip 0 $tok kind2}
  update ; ctx
  set sp0 [list [trs] [logs]]
  pcall {wviewer::owned_clear $tok}
  runplot {a1 a2} 0
  set X0 [lindex [xs] 0]
  set k [keyu]
  check "TR10 a logarithmic plot, Split Strip, then a run that puts both traces back on one linear strip: u brings the split back, both strips on the linear X of the data in view and on the window the screen showed (before this pass: both on Log X)" \
    [list $sp0 $k [trs] [logs] [same_wins [xs] [list $X0 $X0]]] {{{a1 a2} {{1 0} {1 0}}} ok {a1 a2} {{0 0} {0 0}} 1}

  # M2: a state with TWO TABS saved before this issue, an emptied strip with
  # the unit deg in each
  one3 1
  setk 0 yunit dB
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  set vd [pcall {wviewer::snapshot $tok {}}]
  set vg [dict get $vd graphs]
  set vg [lreplace $vg 1 1 [dict replace [lindex $vg 1] logx 1 yunit deg]]
  dict set vd graphs $vg
  set vlay [dict create sharedx 0 graphs $vg]
  dict set vd tabs [list [dict create name One layout $vlay mode single target 0] [dict create name Two layout $vlay mode single target 0]]
  dict set vd activetab 0
  one3 0
  set r [pcall {wviewer::restore $tok $vd $::arawf dc}]
  update ; ctx
  set ua [units]
  set ntab [llength [pcall {wviewer::tab_records $tok}]]
  set rs [pcall {wviewer::select_tab [wviewer::dget [lindex [wviewer::tab_records $tok] 1] id 2] $tok}]
  update ; ctx
  set ub [units]
  # the next action there: a trace of the dB strip copied and pasted; the
  # paste takes the emptied strip
  pick 1
  set nc [pcall {wviewer::copy_traces $tok}]
  wviewer::set_target_strip 1 $tok
  set ::a_log {}
  set np [pcall {wviewer::paste_traces $tok}]
  update ; ctx
  set pline [lindex $::a_log end]
  check "TD11 a state with two tabs saved before this issue, an emptied strip holding deg in each, is loaded: the strip shows no unit in the tab shown and in the other tab (the first pass cleaned neither); a trace of the dB strip copied and pasted there lands on that strip and reads in dB (it read in deg)" \
    [list $r $ntab $ua $ub $nc $np [trs] [units]] {1 2 {dB {}} {dB {}} 1 1 {{a1 a2 b1} a2} {dB dB}}
  check "TD12 ...the line the paste wrote carries the kind of the strip the trace was copied from and the word kind2, as a drag's line carries the word" \
    [list [lindex $pline 0] [lrange $pline 5 6]] {wviewer::paste_payload {{{logx 1 yunit dB}} kind2}}

  # L1: a paste onto a strip Graph > Add Graph put there, u and U
  pcall {wviewer::close_tab [wviewer::dget [lindex [wviewer::tab_records $tok] 1] id 2] $tok}
  one3 1
  setk 0 yunit dB
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  wviewer::clear_history $tok
  set L0 [list [seen] [units]]
  pick 2
  set nc [pcall {wviewer::copy_traces $tok}]
  wviewer::set_target_strip 1 $tok
  wviewer::clear_history $tok
  set np [pcall {wviewer::paste_traces $tok}]
  update ; ctx
  set L1 [list [seen] [units]]
  set d1 [depth]
  set k [keyu]
  set Lu [list [seen] [units]]
  keyU
  check "TD13 a trace of the Bode strip (Log X, dB) copied and pasted onto a strip Graph > Add Graph put there (made the current strip): the strip is logarithmic and reads in dB (the first pass: linear, no unit); one step: u gives the empty linear strip back, U the pasted trace on its logarithmic strip" \
    [list $nc $np [lindex $L1 0 0] [lindex $L1 0 1] [lindex $L1 1] $d1 $k [expr {$Lu eq $L0}] [expr {[list [seen] [units]] eq $L1}]] \
    {1 1 {{a1 a2 b1} b1} {{1 0} {1 0}} {dB dB} {1 0} ok 1 1}
  # the line of a paste as a session log written BEFORE holds it: no kinds, no word
  one3 1
  setk 0 yunit dB
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  set r [pcall {wviewer::paste_payload [list [list [dict create expr b1 name b1 vec b1 color 6]]] {1} {{{}}} $tok}]
  update ; ctx
  set ::a_said {}
  set g0 [lay]
  set r2 [pcall {wviewer::paste_payload [list [list [dict create expr b1 name b1 vec b1 color 6]]] {1} {{{}}} $tok {{logx 1 yunit dB}} linear}]
  check "TD14 the line of a paste WITHOUT the kinds and the word (a session log written before): the strip keeps its linear X and gets no unit, as it did; another last word is refused with the sentence and nothing is changed" \
    [list $r [logs] [units] $r2 [expr {[lay] eq $g0}] [string match {*'linear' is not a word of this command*Nothing was changed.} [lindex $::a_said end]]] \
    {1 {{1 0} {0 0}} {dB {}} 0 1 1}

  check "AZ1 no error was left for Tk's background handler while the viewer was driven" $::a_bg {}
  interp bgerror {} $a_oldbg
  trace remove execution wviewer::log_action enter a_logspy
  trace remove execution wviewer::echo enter a_sayspy
  pcall {wviewer::close $tok}
  update

  # --------------------------------------------------------------------------
  # TA: the same through REAL RUNS of ASE-L (the second reader, L4): a
  # transient, then an AC analysis of tb_ft_test_2 on the registry ngspice,
  # the way tests/headless/test_wave_ac_axes.tcl runs that bench. Last in the
  # suite: it loads another schematic and other library definitions.
  # --------------------------------------------------------------------------
  set NG /home/analog/dev/ngspice/build-ver_51/src/ngspice
  if {![file executable $NG]} {
    puts "skip: TA1 to TA8 -- the registry ngspice is not at $NG (the rows run transient and AC analyses of tb_ft_test_2 through ASE-L)"
  } else {
    proc ::ase::echo {msg args} { return }
    source [file join $repo tools migrate op_measures_bench.tcl]
    opm::setup $repo $NG
    set staterel sky130A/xschem_libs/sky130_tests_ase/tb_ft_test_2/ngspice_state1/tb_ft_test_2.state
    set sch [opm::schematic $repo $staterel]
    xschem load $sch
    set key [ase::session_key {*}[ase::design_of_path [file normalize $sch]]]
    catch {ase::session_close $key}
    ase::session_open $key [file join $repo $staterel]
    set st [ase::session_state $key]
    file mkdir [file join $scratch bench]
    dict set st rundir [file join $scratch bench]
    dict set st outputs {
      {name ivg expr i(l1:n1) save 1 plot 1}
      {name ivd expr i(c1:n2) save 1 plot 1}
    }
    ase::session_update $key $st
    # only the analysis `type` enabled
    proc only {key type} {
      set st [ase::session_state $key]
      set an {}
      foreach a [ase::state_get $st analyses] {
        dict set a enabled [expr {[dict get $a type] eq $type ? 1 : 0}]
        lappend an $a
      }
      dict set st analyses $an
      ase::session_update $key $st
    }
    # Netlist and Run, the run waited for, then the plot of `type` waited for
    # with a bound (the viewer shows a strip with a trace of that analysis)
    proc arun {key type} {
      ase::ui::do_run $key
      set rc [ase::wait [ase::session_getattr $key run_id]]
      for {set i 0} {$i < 400} {incr i} {
        update
        if {[wviewer::window_for $key] ne {} && [ase::plot_sim_type [ase::session_state $key]] eq $type
            && [llength [dict get [wviewer::layout_for $key] graphs]]
            && [llength [wviewer::dget [lindex [dict get [wviewer::layout_for $key] graphs] 0] traces {}]]} { break }
        after 25
      }
      for {set i 0} {$i < 8} {incr i} { update ; after 25 }
      return $rc
    }
    only $key tran
    set top [ase::ui::open $key sky130_tests_ase tb_ft_test_2 ngspice_state1]
    update
    set rc1 [arun $key tran]
    set ::tok $key
    set tok $key
    set ::vtop [wviewer::window_for $key]
    set ::vdrw $::vtop.drw
    ctx
    set a1 [list $rc1 [logs]]
    only $key ac
    set rc2 [arun $key ac]
    ctx
    set a2 [list $rc2 [logs] [depth]]
    set k [keyu]
    check "TA1 a real transient run of tb_ft_test_2 plotted by ASE-L (a linear strip), then a real AC run that plots the same outputs (Log X, one step): the first u leaves the Bode plot logarithmic (before this issue it turned linear)" \
      [list $a1 $a2 $k [logs] [depth]] {{0 {{0 0}}} {0 {{1 0}} {1 0}} ok {{1 0}} {0 1}}
    axes 0 {logx 0}
    set b0 [logs]
    set rc3 [arun $key ac]
    ctx
    set b1 [logs]
    set w {}
    foreach kk {keyu keyu} { $kk ; lappend w [lindex [logs] 0 0] }
    check "TA2 ...Log X unticked by the user in Graph > Axes..., a second real AC run (its plot ticks Log X again): the first u gives the user's linear axis back, the second Log X" \
      [list $b0 $rc3 $b1 $w] {{{0 0}} 0 {{1 0}} {0 1}}
    # S1 through real runs, both orders (the third pass)
    axes 0 {logx 0}
    axes 0 {logx 1}
    set c0 [list [logs] [wviewer::dget [lindex [lay] 0] xkindby -]]
    only $key tran
    set rc4 [arun $key tran]
    ctx
    set c1 [logs]
    set k [keyu]
    check "TA3 the Bode plot, Log X unticked and ticked back (the kind is the plot's own: no mark), a real transient run: u leaves the transient linear (the second pass gave a logarithmic time axis)" \
      [list $c0 $rc4 $c1 $k [logs]] {{{{1 0}} -} 0 {{0 0}} ok {{0 0}}}
    axes 0 {logx 1}
    axes 0 {logx 0}
    set c0 [list [logs] [wviewer::dget [lindex [lay] 0] xkindby -]]
    only $key ac
    set rc5 [arun $key ac]
    ctx
    set k [keyu]
    check "TA4 the transient plot, Log X ticked and unticked again, a real AC run: u leaves the Bode plot logarithmic (the second pass turned it linear)" \
      [list $c0 $rc5 $k [logs]] {{{{0 0}} -} 0 ok {{1 0}}}
    # S2 through real runs
    only $key tran
    set rc6 [arun $key tran]
    ctx
    axes 0 {y1 0.5 y2 1.5}
    only $key ac
    set rc7 [arun $key ac]
    ctx
    set X0 [xs]
    set k [keyu]
    check "TA5 the transient plot with a Y range typed in Graph > Axes..., a real AC run (it drops the range): u gives the typed Y range back and leaves the Bode plot logarithmic on the window it showed (before this pass: a linear Bode plot)" \
      [list $rc6 $rc7 $k [logs] [lrange [lindex [model] 0] 2 3] [same_wins [xs] $X0]] {0 0 ok {{1 0}} {0.5 1.5} 1}
    only $key tran
    set rc8 [arun $key tran]
    ctx
    minvoke $::vtop.wvmenubar.graph {Add Graph}
    pcall {wviewer::delete_empty_strips $key}
    update ; ctx
    only $key ac
    set rc9 [arun $key ac]
    ctx
    set X0 [xs]
    set k [keyu]
    check "TA6 the transient plot, Graph > Add Graph, Delete Empty Strips, a real AC run: u leaves the Bode plot logarithmic on the window it showed (before this pass: the AC curves on the transient's linear window)" \
      [list $rc8 $rc9 $k [logs] [same_wins [xs] $X0]] {0 0 ok {{1 0}} 1}
    # T1 through real runs (the fourth pass): the card's two sequences
    # the plot flag of the output `name` set to `v`
    proc plotflag {key name v} {
      set st [ase::session_state $key]
      set o {}
      foreach r [ase::state_get $st outputs] { if {[dict get $r name] eq $name} { dict set r plot $v } ; lappend o $r }
      dict set st outputs $o
      ase::session_update $key $st
    }
    only $key tran
    set rc10 [arun $key tran]
    ctx
    set q0 [list [llength [lindex [trs] 0]] [logs]]
    plotflag $key ivd 0
    only $key ac
    set rc11 [arun $key ac]
    ctx
    set q1 [list [llength [lindex [trs] 0]] [logs]]
    set X0 [xs]
    set k [keyu]
    check "TA7 (a) a transient plot of two outputs, one unticked for the plot, the first real AC run (one trace, Log X): u brings the two traces back on Log X and on the window the Bode plot showed (before this pass: on a linear X, the card's picture)" \
      [list $rc10 $rc11 $q0 $q1 $k [llength [lindex [trs] 0]] [logs] [same_wins [xs] $X0]] {0 0 {2 {{0 0}}} {1 {{1 0}}} ok 2 {{1 0}} 1}
    plotflag $key ivd 1
    only $key tran
    set rc12 [arun $key tran]
    ctx
    pcall {wviewer::split_strip 0 $key kind2}
    update ; ctx
    set q0 [list [lmap t [trs] { llength $t }] [logs]]
    only $key ac
    set rc13 [arun $key ac]
    ctx
    set X0 [lindex [xs] 0]
    set k [keyu]
    check "TA8 (b) a transient plot, Split Strip, the first real AC run: u brings the split back with each trace on Log X and on the window the Bode plot showed (before this pass: on the transient's linear window over the AC data)" \
      [list $rc12 $rc13 $q0 $k [lmap t [trs] { llength $t }] [logs] [same_wins [lrange [xs] 0 1] [list $X0 $X0]]] {0 0 {{1 1} {{0 0} {0 0}}} ok {1 1} {{1 0} {1 0}} 1}
    pcall {wviewer::close $key}
    catch {ase::session_close $key}
    update
  }
} else {
  puts "skip: TD* TU* TR* TA* AZ1 -- no display: the rows drive the real viewer, its menus, a drag and the keys u and U (run_suites.sh test_wave_empty_strip_and_undo_1945 without --nogui)"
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
