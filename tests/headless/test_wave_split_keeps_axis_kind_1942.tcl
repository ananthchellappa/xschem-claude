# issue 1942 -- the Waveform Viewer: a strip split from another takes its axis
# kind, and a field of Graph > Axes... holds eight figures.
#
#   tests/headless/run_suites.sh [--nogui] test_wave_split_keeps_axis_kind_1942
#
# Two answers of the user of the late evening of 2026-12-06 (cards
# `mixed-subwindow-box` and `log-field-sixteen-figures`, issue 1930 Open 10
# and Open 1):
#
#   "Split Strip gives the new strip the axis kind of the strip it was split
#    from. A strip split from a Bode plot is logarithmic too, so a subwindow
#    of both kinds no longer comes about by itself; one made on purpose (Log X
#    ticked for one strip) still behaves as described."
#   "Eight figures in the field. A field you did not touch is still handed on
#    as the stored number, because it is judged against the text the dialog
#    put there when it opened; a figure you type is taken as typed."
#
#   FG  both arms: the text of a field (wviewer::num_figs, wviewer::field_num,
#       wviewer::axes_shown) and the stored numbers behind it
#       (wviewer::axes_raw).
#   SP  both arms: a trace moved to a strip the command made for it and to
#       an empty strip that existed (wviewer::move_trace_in_graphs), a split
#       (wviewer::split_graph_in_graphs) on the model: Log X, the X window
#       and the unit of the Y axis; the mark of the rule (wviewer::born_rule).
#   RP  display: a session log WRITTEN BY THE TREE BEFORE THIS ISSUE (the
#       files of wave_split_1942/, see "the second pass" below) given again
#       with the proc Tools > Replay action log... calls, and one written now.
#   SD  display: the real viewer: Split Strip by the command, by Graph > Split
#       Strip, by the strip's own menu, after a state was loaded, inside a box
#       zoom; Move to Separate Strip and a move onto an empty strip; `u` and
#       `U` as keys until nothing changes; a subwindow of two kinds made on
#       purpose.
#   FD  display: the real dialog inside a zoom: what its fields read, OK with
#       nothing typed, an end typed alone, a figure typed, the Log tick moved
#       in the same OK; on a logarithmic and on a linear strip.
#
# THE SECOND PASS (after the second reader, 2026-12-07):
#   * the rule is for a strip the command MAKES (Split Strip, Move to Separate
#     Strip). An empty strip that existed keeps its own ticks, as it always
#     did (rows SP2, SP3, SP6, SP7, SD9);
#   * those two commands take a last word, the mark of the rule: the menus
#     give it and the line written then carries it; a command WITHOUT it that
#     is read from a file runs as before the issue, so a session log of any
#     age is given again to the picture it was written on (RP). THIS SUITE IS
#     A FILE: its calls of the two commands say the word, as the menus do,
#     wherever a row is about the rule;
#   * two ends of an axis that eight figures cannot tell apart read in as
#     many figures as it takes (FG8, FG9, FD11), and a linear field keeps the
#     notation of the stored number (FG7, FD7).
# THE THIRD PASS (after the reader's second look, 2026-12-07):
#   * an empty strip the command USES instead of making one, and of which
#     nobody has set an axis (a strip Graph > Add Graph put there), takes the
#     kind as a strip the command makes does; one on which something is set
#     keeps exactly that (SP6, SP10, SD14 to SD16). A plain move of a trace
#     onto an existing empty strip is as before the issue (SP2, SD9);
#   * the word for that is `kind2`. `kind` is what the second pass's code
#     wrote for one evening (made strips only), and a line that holds it is
#     given again as it ran then (RP4, wave_split_1942/pass2_split.session,
#     written by that code);
#   * the word may stand in the place of a token that is left out (SD4e);
#     the sentence of equal ends quotes what the field shows (FD11, FD12); a
#     rounding that carries gives a normal number (FG10).
#
# wave_split_1942/before_split.session and before_separate.session are the
# lines a session wrote on the Tcl of the commit before this issue (its
# src/wave_viewer.tcl is the Before tree's byte for byte), and the two
# .seen files are what that session's strips showed at its end: traces, Log
# X and the four texts of each rect.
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
set scratch [test_scratch wvsplit1942]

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

# this file's plain numbers are values (wviewer::log_plain_powers: a plain
# number a FILE gives for a logarithmic axis is otherwise the power of ten)
wviewer::log_plain_powers 0

# the count of figures a text holds: the digits of its mantissa, the zeros in
# front of the first figure left out
proc figs {t} {
  regsub {[eE].*$} $t {} m
  regsub -all {[^0-9]} $m {} m
  regsub {^0+} $m {} m
  return [string length $m]
}

# ============================================================================
# FG: the text of a field
# ============================================================================
check "FG1 num_figs: a number rounded to eight figures in the viewer's spelling, no zeros at the end that say nothing: 2692.554483791785 is 2.6925545e3, 31.54170023589326 is 31.5417, a number that needs fewer keeps them (1000 is 1e3, 0 is 0)" \
  [lmap v {2692.554483791785 31.54170023589326 0.26018047491422835 1000 0 -1234567.891 5e-7 1.5000000123 999.99999999 0.001234567891} { pcall {wviewer::num_figs $v} }] \
  {2.6925545e3 31.5417 0.26018047 1e3 0 -1.2345679e6 5e-7 1.5 1e3 0.0012345679}
check "FG2 field_num: a number that fits in eight figures is handed back AS IT IS STORED, not spelled again (50e-6, 1e3, +3e3, 007); a blank, the marked form of a power and text that is no number too" \
  [lmap v {50e-6 1e3 0.24981418 +3e3 007 {} 10^1000 abc 12345678 -0.5} { pcall {wviewer::field_num $v} }] \
  {50e-6 1e3 0.24981418 +3e3 007 {} 10^1000 abc 12345678 -0.5}
check "FG2 ...a number that takes more is shown in eight: what a wheel step stored on a linear axis (0.26018047491422835), the value of a zoomed end of a logarithmic one (2.692554483791785e3), a negative one" \
  [lmap v {0.26018047491422835 2.692554483791785e3 -1.26574891030201 123456789 4.188986938667815} { pcall {wviewer::field_num $v} }] \
  {0.26018047 2.6925545e3 -1.2657489 1.2345679e8 4.1889869}
# a sweep: numbers of seventeen figures over twenty-five decades. The riding
# count says every one of them was shortened (the row is about that path).
set fg_n 0 ; set fg_short 0 ; set fg_long {} ; set fg_off {}
for {set i 1} {$i <= 200} {incr i} {
  set v [expr {($i * 0.7310585786300049 + 1e-3) * pow(10.0, ($i % 25) - 12) * ($i % 3 ? 1 : -1)}]
  set t [pcall {wviewer::field_num $v}]
  incr fg_n
  if {$t ne $v} { incr fg_short }
  if {[figs $t] > 8} { lappend fg_long $t }
  if {![string is double -strict $t] || abs($t - $v) > 5.0000001e-8 * abs($v)} { lappend fg_off [list $v $t] }
}
check "FG3 two hundred numbers of seventeen figures over twenty-five decades, of either sign: every one is shown shortened, none in more than eight figures, each within half a unit of its eighth figure" \
  [list $fg_n $fg_short $fg_long $fg_off] {200 200 {} {}}
proc srec {x1 x2 y1 y2} {
  dict create cur [list x1 $x1 x2 $x2 y1 $y1 y2 $y2 ypos1 0 ypos2 2 dataset -1] \
              left {x1 0 x2 1 y1 1 y2 2 ypos1 0 ypos2 2} x {{} {} 0} y {{} {} 0} tr {}
}
proc sh {G rec} { pcall {wviewer::axes_shown $G $rec} }
set Gwheel {x1 0.26018047491422835 x2 0.42616456291422833 y1 50e-6 y2 {} logx 0 logy 0}
check "FG4 axes_shown: inside a zoom on a strip with Log X the fields read the VALUES of the two ends in at most eight figures (the powers 2 and 4.5: 100 and 3.1622777e4, not 3.16227766016838e4); a stored power on Log Y too (0.5: 3.1622777); a power ten to which is no number stays in the marked form" \
  [list [sh {x1 {} x2 {} y1 {} y2 {} logx 1 logy 0} [srec 2 4.5 1 2]] \
        [sh {x1 1000 x2 {} y1 0 y2 0.5 logx 1 logy 1} {}]] \
  {{x1 100 x2 3.1622777e4 y1 {} y2 {}} {x1 10^1000 x2 {} y1 1 y2 3.1622777}}
check "FG5 axes_shown on a LINEAR strip whose model holds the long numbers a wheel step works out: eight figures too, and a stored number that fits beside them as stored (50e-6); a strip the engine zoomed reads the rect's own short text unchanged" \
  [list [sh $Gwheel {}] [sh {x1 {} x2 {} y1 {} y2 {} logx 0 logy 0} [srec 0.24981418 0.45729429 1 2]]] \
  {{x1 0.26018047 x2 0.42616456 y1 50e-6 y2 {}} {x1 0.24981418 x2 0.45729429 y1 {} y2 {}}}
check "FG7 a LINEAR field keeps the notation of the stored number (what the field showed before it was shortened): a number stored written out reads written out in eight figures (81030.80261026177 is 81030.803, not 8.1030803e4), one stored with an exponent keeps that exponent; a number that fits is as stored" \
  [lmap v {81030.80261026177 656966.8 500000.123456 -1234567.891 123456789012.5 0.000012345678912 2.6018047491422835e-05 1e+06 50e-6} { pcall {wviewer::field_num $v 8 1} }] \
  {81030.803 656966.8 500000.12 -1234567.9 123456790000 0.000012345679 2.6018047e-05 1e+06 50e-6}
check "FG7 ...axes_shown on a linear strip that stores such numbers: written out; the logarithmic fields keep the viewer's spelling (a value above a thousand as mantissa and exponent)" \
  [list [sh {x1 81030.80261026177 x2 656966.8 y1 {} y2 {} logx 0 logy 0} {}] [sh {x1 {} x2 {} y1 {} y2 {} logx 1 logy 0} [srec [expr {log10(81030.80261026177)}] [expr {log10(656966.8)}] 1 2]]] \
  {{x1 81030.803 x2 656966.8 y1 {} y2 {}} {x1 8.1030803e4 x2 6.569668e5 y1 {} y2 {}}}
check "FG10 a rounding that carries across a power of ten gives a normal number: on a linear axis 9.99999999999e5 reads 1e6 (not 10e5), 999999.999999 reads 1000000, 0.0999999999999 reads 0.1, 9.99999999999e-05 reads 1e-4, 99.9999999999e3 reads 1e5; a mantissa that does not carry keeps its exponent (123.4567891234e3); on a logarithmic axis 999999.99999 reads 1e6 and 9.9999999999 reads 10" \
  [list [lmap v {9.99999999999e5 999999.999999 0.0999999999999 9.99999999999e-05 99.9999999999e3 123.4567891234e3 -9.99999999999e5} { pcall {wviewer::field_num $v 8 1} }] \
        [lmap v {999999.99999 9.9999999999} { pcall {wviewer::field_num $v 8 0} }]] \
  {{1e6 1000000 0.1 1e-4 1e5 123.45679e3 -1e6} {1e6 10}}
# TWO ENDS THAT EIGHT FIGURES CANNOT TELL APART (the second reader's M2: inside
# a deep wheel zoom both fields read the same number)
check "FG8 field_pair on a linear axis: two ends that agree in eight figures read in nine, in nine: ten, in twelve: thirteen (as many as it takes for the two texts to differ); two ends eight figures tell apart read in eight; the same number twice, a blank and a text that is no number as field_num gives them" \
  [lmap {a b} {1.23456781 1.23456784  2.345678912 2.345678914  0.5249814184940527 0.5249814184942875  0.26018047491422835 0.42616456291422833  0.5 0.50000000004  0.1 0.1  {} 5} { pcall {wviewer::field_pair $a $b 1} }] \
  {{1.23456781 1.23456784} {2.345678912 2.345678914} {0.5249814184941 0.5249814184943} {0.26018047 0.42616456} {0.5 0.50000000004} {0.1 0.1} {{} 5}}
check "FG8 ...axes_shown hands both axes through it: X and Y of a linear strip whose ends agree in twelve and in eight figures" \
  [sh {x1 0.5249814184940527 x2 0.5249814184942875 y1 1.25072821 y2 1.25072824 logx 0 logy 0} {}] \
  {x1 0.5249814184941 x2 0.5249814184943 y1 1.25072821 y2 1.25072824}
# on a logarithmic axis the stored ends are powers and the fields values: the
# powers of pairs of values that agree in eight, nine and twelve figures. What
# is asked of the two texts is stated here with format, not read back from
# the product: they differ, each is its value to half a unit of its last
# figure, and they hold the fewest figures (eight or more) at which the two
# values round apart.
proc lgpair {v1 v2 ax} {
  set p1 [expr {log10($v1)}] ; set p2 [expr {log10($v2)}]
  set G [dict create x1 {} x2 {} y1 {} y2 {} logx 0 logy 0]
  if {$ax eq {x}} { set G [dict replace $G x1 $p1 x2 $p2 logx 1] } else { set G [dict replace $G y1 $p1 y2 $p2 logy 1] }
  set o [pcall {wviewer::axes_shown $G {}}]
  if {[catch {set ta [dict get $o ${ax}1] ; set tb [dict get $o ${ax}2]}]} { return $o }
  set need 8
  for {set n 8} {$n <= 17} {incr n} { set need $n ; if {[format %.[expr {$n - 1}]e $v1] ne [format %.[expr {$n - 1}]e $v2]} { break } }
  set nf [expr {max([figs $ta], [figs $tb])}]
  set near [expr {abs($ta - pow(10.0, $p1)) <= 0.5000001 * pow(10.0, 1 - $need) * abs($ta) && abs($tb - pow(10.0, $p2)) <= 0.5000001 * pow(10.0, 1 - $need) * abs($tb)}]
  return [list [expr {$ta != $tb}] $near [expr {$nf == $need}] $need]
}
check "FG9 the same on a LOGARITHMIC axis, X and Y: the values of two stored powers that agree in eight, nine and twelve figures read apart, in nine, ten and thirteen figures, each its value to the last figure shown; two that eight figures tell apart read in eight" \
  [list [lgpair 1234.56781 1234.56784 x] [lgpair 2345.678912 2345.678914 x] [lgpair 5249.814184940527 5249.814184942875 x] [lgpair 31.54170023589326 554.3265754766566 x] \
        [lgpair 1234.56781 1234.56784 y] [lgpair 5249.814184940527 5249.814184942875 y]] \
  {{1 1 1 9} {1 1 1 10} {1 1 1 13} {1 1 1 8} {1 1 1 9} {1 1 1 13}}
check "FG6 axes_raw still answers the STORED numbers behind those fields to the last figure (what wviewer::axes_ok hands on for a field nobody typed in): the long linear numbers, and the powers of the logarithmic strip" \
  [list [pcall {wviewer::axes_raw $Gwheel {}}] [pcall {wviewer::axes_raw {x1 {} x2 {} y1 {} y2 {} logx 1 logy 0} [srec 2 4.5 1 2]}]] \
  {{x1 0.26018047491422835 x2 0.42616456291422833 y1 50e-6 y2 {}} {x1 2 x2 4.5 y1 {} y2 {}}}

# ============================================================================
# SP: a trace moved to an empty strip, and a split, on the model
# ============================================================================
proc T {nm} { dict create expr $nm name $nm vec $nm color 4 }
proc S {args} { dict merge {traces {} logx 0 logy 0 x1 {} x2 {} y1 {} y2 {}} $args }
proc kv {g} { lmap k {logx logy x1 x2 y1 y2} { wviewer::dget $g $k - } }
proc kvs {gs} { if {[string match ERR:* $gs]} { return $gs } ; lmap g $gs { kv $g } }
proc names {gs} { lmap g $gs { lmap t [wviewer::dget $g traces {}] { dict get $t expr } } }
set sp_src [S traces [list [T a] [T b] [T c]] logx 1 logy 1 x1 3 x2 6 y1 -1 y2 5]
set sp_dst [S x1 0 x2 9 y1 0 y2 9]
check "SP1 a trace moved to a strip the command MADE for it (born: Split Strip, Move to Separate Strip): the strip takes Log X of the strip the trace left and with it that strip's X window (the powers 3 to 6); its Y is fitted; Log Y is not taken; the strip it left keeps everything" \
  [kvs [pcall {wviewer::move_trace_in_graphs [list $sp_src $sp_dst] 0 1 1 1}]] {{1 1 3 6 -1 5} {1 0 3 6 {} {}}}
check "SP2 an empty strip that EXISTED keeps its own ticks, as before this issue: a linear one under a trace of a logarithmic strip stays linear, and one with Log X ticked under a trace of a linear strip stays logarithmic; of another X scale than the source, it is fitted in X" \
  [list [kvs [pcall {wviewer::move_trace_in_graphs [list $sp_src $sp_dst] 0 1 1}]] \
        [kvs [pcall {wviewer::move_trace_in_graphs [list [S traces [list [T a] [T b]] x1 2 x2 3 y1 -1 y2 5] [S logx 1 x1 0 x2 9]] 0 1 1}]]] \
  {{{1 1 3 6 -1 5} {0 0 {} {} {} {}}} {{0 0 2 3 -1 5} {1 0 {} {} {} {}}}}
check "SP3 an empty strip of ANOTHER subwindow keeps its own kind too and is fitted in X, as before (another subwindow is another axis)" \
  [kv [lindex [pcall {wviewer::move_trace_in_graphs [list [dict replace $sp_src sw 1] [dict replace $sp_dst sw 2]] 0 1 1}] 1]] {0 0 {} {} {} {}}
check "SP4 a strip that already HOLDS a trace keeps its own kind and its windows when another lands on it, whatever the command says: a subwindow of two kinds made on purpose stays one" \
  [kvs [pcall {wviewer::move_trace_in_graphs [list $sp_src [S traces [list [T k]] x1 0 x2 9 y1 0 y2 9]] 0 1 1 1}]] {{1 1 3 6 -1 5} {0 0 0 9 0 9}}
set sp3 [pcall {wviewer::split_graph_in_graphs [list $sp_src] 0 -1 0 1}]
check "SP5 split_graph_in_graphs with the rule (its last argument 1) on a strip with Log X and three traces: three strips, one trace each, EVERY ONE with Log X on the source's window" \
  [list [names $sp3] [kvs $sp3]] {{a b c} {{1 1 3 6 -1 5} {1 0 3 6 {} {}} {1 0 3 6 {} {}}}}
check "SP5 ...without it (what a line of an older log asks for): the strips it makes are linear and fitted, as before this issue" \
  [kvs [pcall {wviewer::split_graph_in_graphs [list $sp_src] 0}]] {{1 1 3 6 -1 5} {0 0 {} {} {} {}} {0 0 {} {} {} {}}}
set sp4 [pcall {wviewer::split_graph_in_graphs [list $sp_src $sp_dst] 0 -1 0 2}]
check "SP6 ...with an EMPTY strip below it of which NOBODY HAS SET AN AXIS (Log X and Log Y off, no unit: what Graph > Add Graph makes), which the split uses for the first trace it moves: under the rule of the menus (2) that strip takes the kind and the window like the strip the split makes beside it: three logarithmic strips" \
  [list [names $sp4] [kvs $sp4]] {{a b c} {{1 1 3 6 -1 5} {1 0 3 6 {} {}} {1 0 3 6 {} {}}}}
check "SP6 ...under the rule as a line of the second pass means it (1, the word kind) the used strip keeps its linear X and only the strip the split makes is logarithmic" \
  [kvs [pcall {wviewer::split_graph_in_graphs [list $sp_src $sp_dst] 0 -1 0 1}]] {{1 1 3 6 -1 5} {0 0 {} {} {} {}} {1 0 3 6 {} {}}}
check "SP7 an empty strip on which SOMETHING IS SET keeps exactly that when a split uses it, under the rule of the menus: Log X ticked on it under a linear strip that is split; Log Y ticked on it, and a Y unit on it, under a logarithmic one (it stays linear in X)" \
  [list [kvs [pcall {wviewer::split_graph_in_graphs [list [S traces [list [T a] [T b]] x1 2 x2 3] [S logx 1]] 0 -1 0 2}]] \
        [kvs [pcall {wviewer::split_graph_in_graphs [list [S traces [list [T a] [T b]] logx 1 x1 3 x2 6] [S logy 1]] 0 -1 0 2}]] \
        [kvs [pcall {wviewer::split_graph_in_graphs [list [S traces [list [T a] [T b]] logx 1 x1 3 x2 6] [S yunit deg]] 0 -1 0 2}]]] \
  {{{0 0 2 3 {} {}} {1 0 {} {} {} {}}} {{1 0 3 6 {} {}} {0 1 {} {} {} {}}} {{1 0 3 6 {} {}} {0 0 {} {} {} {}}}}
check "SP10 strip_untouched: an empty strip with the ticks a new strip is made with and no unit is one nobody has set an axis of, whatever window the last fit left on it; a tick, a unit or a trace makes it one somebody set" \
  [lmap g [list [S] [S x1 0 x2 9 y1 0 y2 9] [S logx 1] [S logy 1] [S yunit dB] [S traces [list [T a]]] notadict] { pcall {wviewer::strip_untouched $g} }] \
  {1 1 0 0 0 0 0}
proc yu {gs} { if {[string match ERR:* $gs]} { return $gs } ; lmap g $gs { wviewer::dget $g yunit - } }
check "SP8 the unit the Y axis reads in goes with the kind: a strip in dB split with the rule: every strip it makes reads in dB (before, they had no unit); an empty strip that existed keeps what it had" \
  [list [yu [pcall {wviewer::split_graph_in_graphs [list [dict replace $sp_src yunit dB]] 0 -1 0 1}]] \
        [yu [pcall {wviewer::move_trace_in_graphs [list $sp_src [dict replace $sp_dst yunit dB]] 0 1 1}]]] \
  {{dB dB dB} {- dB}}
# the mark: this suite is a file, so the command without the word is one read
# from a file; the name of the file being read is cleared for the leg "typed
# by hand" and put back
set me1942 [info script]
set in_file [pcall {wviewer::born_rule {}}]
info script {}
set by_hand [pcall {wviewer::born_rule {}}]
info script $me1942
check "SP9 born_rule, the last word of wviewer::split_strip and wviewer::move_trace_to_new_strip: kind2 is the rule of the menus (2), kind the rule as the second pass wrote it (1); no word is the rule of the menus when the command is typed by hand and NONE when it is read from a file (a log or a script written before this issue); any other word is no mark; the word in the place of a token that is left out is moved to its own" \
  [list [pcall {wviewer::born_rule kind2}] [pcall {wviewer::born_rule kind}] $by_hand $in_file [pcall {wviewer::born_rule linear}] \
        [pcall {wviewer::born_args kind2 {}}] [pcall {wviewer::born_args tok kind2}] [pcall {wviewer::born_args tok {}}]] \
  {2 1 2 0 {} {{} kind2} {tok kind2} {tok {}}}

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

  set ::arawf [file join $scratch run s1942run.raw]
  file mkdir [file dirname $::arawf]
  set ::arun 0
  # one run: a sweep of 1 to 1e6, two points a decade, signals 1 to 13
  proc wrrun {} {
    incr ::arun
    set n 13
    set b "Title: s1942 run $::arun\nDate: Sun Dec  6 12:00:00 2026\nPlotname: DC transfer characteristic\nFlags: real\n"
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
  set L3 {{1 0} {1 0} {1 0}}
  set X3 {{0 6} {0 6} {0 6}}

  # --------------------------------------------------------------------------
  # SD: Split Strip
  # --------------------------------------------------------------------------
  set r0 [one3 1]
  set S0 [seen]
  check "SD1 fixture: one strip with three traces and Log X on a sweep of 1 to 1e6: it shows the powers 0 to 6" \
    [list $r0 [trs] [logs] [same_wins [xs] {{0 6}}] [depth]] {1 {{a1 a2 b1}} {{1 0}} 1 {0 0}}
  set n [pcall {wviewer::split_strip 0 $tok kind2}]
  update ; ctx
  set S1 [seen]
  check "SD2 ...the line it wrote carries the word" [slines] [list [list wviewer::split_strip 0 $tok kind2]]
  check "SD2 the card: the command wviewer::split_strip with the word kind2 (what the menus give) on it: three strips of one trace each, EVERY ONE logarithmic in X and on the same window (the powers 0 to 6 on each rect; before, the two new strips were linear on 1 to 1e6); one step" \
    [list $n [trs] [logs] [same_wins [xs] $X3] [depth]] [list 2 {a1 a2 b1} $L3 1 {1 0}]
  set wu [walk keyu]
  set wU [walk keyU]
  check "SD3 ...u pressed until nothing changes: ONE press, and the strip before is back exactly (its traces, Log X, the four texts of its rect); U until nothing changes: ONE press, the three logarithmic strips again" \
    [list [llength $wu] [expr {[lindex $wu 0] eq $S0}] [llength $wU] [expr {[lindex $wU 0] eq $S1}] [depth]] {1 1 1 1 {1 0}}

  one3 1
  set S0 [seen]
  set r [minvoke $::vtop.wvmenubar.graph {Split Strip}]
  check "SD4 Graph > Split Strip (the menu entry invoked): the same three logarithmic strips, one step, and the line written carries the word kind2; u: the picture of the strip before (its traces, Log X, the four texts of its rect)" \
    [list $r [trs] [logs] [same_wins [xs] $X3] [depth] [slines] [keyu] [expr {[seen] eq $S0}]] [list ok {a1 a2 b1} $L3 1 {1 0} [list [list wviewer::split_strip 0 $tok kind2]] ok 1]

  # the command WITHOUT the word. This suite is a file, so here it is a command
  # read from a file: what a log or a script written before this issue holds
  one3 1
  set n [pcall {wviewer::split_strip 0 $tok}]
  update ; ctx
  set said $::a_said
  check "SD4b wviewer::split_strip WITHOUT the word, read from a file (this suite): the strips it makes are linear on 1 to 1e6, as before this issue; the line written has no word either, so given again it does the same; and ONE line says so, naming the file and the word to write" \
    [list $n [logs] [same_wins [xs] {{0 6} {1 1e6} {1 1e6}}] [slines] [llength $said] \
          [string match "wviewer: [file tail [info script]]: wviewer::split_strip there is given without the word kind2, as a session log or a script written before this version gives it, so the strip it made from strip 0 (Log X) has a linear X, as it had then. Write kind2 as the last word of the command for a strip of the same axis kind: that is what the menus do, and the same command typed by hand." [lindex $said 0]]] \
    [list 2 {{1 0} {0 0} {0 0}} 1 [list [list wviewer::split_strip 0 $tok]] 1 1]
  one3 1
  set n2 [pcall {wviewer::split_strip 0 $tok}]
  update ; ctx
  check "SD4b ...the line is said once for a file: the same command again says nothing" [list $n2 $::a_said] {2 {}}
  # typed by hand: the name of the file being read is cleared for this leg
  one3 1
  set me1942 [info script]
  info script {}
  set n [pcall {wviewer::split_strip 0 $tok}]
  info script $me1942
  update ; ctx
  check "SD4c the same command without the word TYPED BY HAND (no file is being read): as the menu does, three logarithmic strips, and the line written carries the word" \
    [list $n [logs] [same_wins [xs] $X3] [slines]] [list 2 $L3 1 [list [list wviewer::split_strip 0 $tok kind2]]]
  set r [pcall {wviewer::split_strip 0 $tok linear}]
  check "SD4d a last word that is not the mark is refused in one sentence, and nothing changes" \
    [list $r [lindex $::a_said end] [logs]] \
    [list {} "wviewer: wviewer::split_strip: 'linear' is not a word of this command; write kind2 there for a new strip with the axis kind of the strip it comes from, or leave the word out. Nothing was changed." $L3]

  one3 1
  set m [pcall {wviewer::strip_menu_build $tok 0}]
  set r [minvoke $m {Split Strip}]
  check "SD5 the strip's own menu (right click on its empty space), entry Split Strip: the same" \
    [list $r [trs] [logs] [same_wins [xs] $X3] [depth]] [list ok {a1 a2 b1} $L3 1 {1 0}]
  catch {destroy $m}

  # a state saved with the logarithmic strip, loaded, and split again
  one3 1
  set vd [pcall {wviewer::snapshot $tok {}}]
  one3 0
  set r [pcall {wviewer::restore $tok $vd $::arawf dc}]
  update ; ctx
  set before [list [trs] [logs]]
  set n [pcall {wviewer::split_strip 0 $tok kind2}]
  update ; ctx
  check "SD6 a state saved with that strip and loaded again (one logarithmic strip of three traces), then split: three logarithmic strips on the powers 0 to 6" \
    [list $r $before $n [trs] [logs] [same_wins [xs] $X3]] [list 1 {{{a1 a2 b1}} {{1 0}}} 2 {a1 a2 b1} $L3 1]

  # inside a box zoom
  one3 1
  set B [b3box 0]
  set bx [lindex [xs $B] 0]
  set n [pcall {wviewer::split_strip 0 $tok kind2}]
  update ; ctx
  check "SD7 the strip inside a right-button box (its rect holds two powers between 0 and 6), split: every new strip shows THAT window, text for text, and is logarithmic; u: the one strip inside its box again" \
    [list [expr {![same_wins [list $bx] {{0 6}}]}] $n [logs] [xs] [keyu] [trs] [logs] [expr {[wins] eq $B}]] \
    [list 1 2 $L3 [list $bx $bx $bx] ok {{a1 a2 b1}} {{1 0}} 1]

  one3 1
  set n [pcall {wviewer::split_strip 0 kind2}]
  update ; ctx
  check "SD4e the word in the place of a token that is left out (wviewer::split_strip 0 kind2, what the one line's cure gives on a line of a script that names no viewer): the split is made in the viewer, with the rule: three logarithmic strips" \
    [list $n [logs] [same_wins [xs] $X3]] [list 2 $L3 1]

  set S4 [seen]
  set got {}
  foreach w {kind3 Kind2} {
    set ::a_said {}
    set r [pcall {wviewer::split_strip 0 $w}]
    lappend got [list $r [lindex $::a_said end] [expr {[seen] eq $S4}]]
  }
  check "SD4f a word in the token's place that is neither the token of an open viewer nor a word the command knows (kind3, Kind2): refused in one sentence that says so and names the words the command takes; nothing changes" \
    $got [lmap w {kind3 Kind2} { list {} "wviewer: wviewer::split_strip: '$w' is neither the token of an open waveform viewer nor a word of this command; the words it takes are kind2 and kind (write kind2 for a new strip with the axis kind of the strip it comes from), or leave the word out. Nothing was changed." 1 }]

  # AN EMPTY STRIP NOBODY TOUCHED, IN REACH OF THE SPLIT (the reader's second
  # look, S1): Graph > Add Graph on the Bode plot, then Graph > Split Strip
  one3 1
  set r1 [minvoke $::vtop.wvmenubar.graph {Add Graph}]
  wviewer::set_target_strip 0 $tok
  set before [list [trs] [logs]]
  set ::a_log {}
  set r2 [minvoke $::vtop.wvmenubar.graph {Split Strip}]
  set A [seen]
  check "SD14 the Bode strip, Graph > Add Graph (an empty linear strip nobody touches), Graph > Split Strip: the split USES that strip for the second trace, and it is logarithmic on the powers 0 to 6 like the strip made for the third (the second pass left it linear on 1 to 1e6); the line carries the word kind2" \
    [list $r1 $r2 $before [trs] [logs] [same_wins [xs] $X3] [slines]] \
    [list ok ok {{{a1 a2 b1} {}} {{1 0} {0 0}}} {a1 a2 b1} $L3 1 [list [list wviewer::split_strip 0 $tok kind2]]]
  set B [b3box 0]
  set bx [lindex [xs $B] 0]
  check "SD14 ...a right-button box in strip 0 then: every strip shows that window, text for text, and every strip is logarithmic, so the two numbers are the same two frequencies on each (the second pass: the used strip showed the two powers as values, 3 Hz to 6 Hz under 1 kHz to 2 MHz); u: the three strips as before the box" \
    [list [expr {![same_wins [list $bx] {{0 6}}]}] [xs] [logs] [keyu] [expr {[seen] eq $A}]] [list 1 [list $bx $bx $bx] $L3 ok 1]
  one3 1
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  wviewer::set_target_strip 0 $tok
  set m [pcall {wviewer::trace_menu_build $tok 0 1}]
  set r [minvoke $m {Move to Separate Strip}]
  catch {destroy $m}
  set A [seen]
  set B [b3box 0]
  set bx [lindex [xs $B] 0]
  check "SD15 the same for Move to Separate Strip (the entry of the trace's menu) with the Add Graph strip in reach: the strip it uses is logarithmic on the source's window, and a box in strip 0 then shows on both, text for text" \
    [list $r [lindex $A 0] [lindex $A 1] [same_wins [xs [lindex $A 2]] {{0 6} {0 6}}] [expr {![same_wins [list $bx] {{0 6}}]}] [xs]] \
    [list ok {{a1 b1} a2} {{1 0} {1 0}} 1 1 [list $bx $bx]]
  # a used strip on which the user SET something keeps exactly that
  one3 1
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  set e [expr {[nstrips] - 1}]
  axes $e {logy 1}
  wviewer::set_target_strip 0 $tok
  set r [minvoke $::vtop.wvmenubar.graph {Split Strip}]
  set g1 [list [logs] [xs]]
  one3 0
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  set e [expr {[nstrips] - 1}]
  axes $e {logx 1}
  wviewer::set_target_strip 0 $tok
  minvoke $::vtop.wvmenubar.graph {Split Strip}
  check "SD16 an Add Graph strip on which the user ticked Log Y in Graph > Axes..., then the split of the Bode strip: the strip it uses keeps what was set, Log Y and its linear X, fitted (1 to 1e6); the strip the split makes is logarithmic. And Log X ticked on the Add Graph strip under a LINEAR strip that is split: the tick stays" \
    [list $r [lindex $g1 0] [same_wins [lindex $g1 1] {{0 6} {1 1e6} {0 6}}] [logs] [same_wins [xs] {{1 1e6} {0 6} {1 1e6}}]] \
    [list ok {{1 0} {0 1} {1 0}} 1 {{0 0} {1 0} {0 0}} 1]

  # the sibling: one trace taken out to a strip of its own
  one3 1
  set m [pcall {wviewer::trace_menu_build $tok 0 1}]
  set mcmd [mcommand $m {Move to Separate Strip}]
  catch {destroy $m}
  set r [pcall {wviewer::move_trace_to_new_strip 0 1 $tok kind2}]
  update ; ctx
  check "SD8 Move to Separate Strip for one trace of the logarithmic strip (the command as the trace's menu gives it, with the word kind2): the strip it makes is logarithmic on the same window (before: linear), and the line written carries the word" \
    [list $mcmd $r [trs] [logs] [same_wins [xs] {{0 6} {0 6}}] [slines]] \
    [list [list wviewer::move_trace_to_new_strip 0 1 $tok kind2] 1 {{a1 b1} a2} {{1 0} {1 0}} 1 [list [list wviewer::move_trace_to_new_strip 0 1 $tok kind2]]]
  # AN EMPTY STRIP THAT EXISTED KEEPS ITS OWN TICKS (the second pass: the first
  # cut gave it the kind of the strip the trace left, and an empty strip the
  # user had ticked Log X for turned linear)
  one3 1
  wviewer::add_graph $tok
  update ; ctx
  set e [expr {[nstrips] - 1}]
  set le [lindex [logs] $e]
  set r [pcall {wviewer::move_trace 0 1 $e $tok}]
  update ; ctx
  check "SD9 a strip added with Graph > Add Graph is linear while it is empty; a trace of the logarithmic strip moved onto it (the drop of a drag): the strip keeps its linear X and is fitted, 1 to 1e6, as before this issue" \
    [list $le [trs] [logs] [same_wins [xs] {{0 6} {1 1e6}}]] {{0 0} {{a1 b1} a2} {{1 0} {0 0}} 1}
  one3 0
  wviewer::add_graph $tok
  update ; ctx
  set e [expr {[nstrips] - 1}]
  axes $e {logx 1}
  set le [lindex [logs] $e]
  set r [pcall {wviewer::move_trace 0 1 $e $tok}]
  update ; ctx
  check "SD9 ...an empty strip the user ticked Log X for in Graph > Axes..., and a trace of a LINEAR strip moved onto it: the tick stays (the strip is logarithmic, the powers 0 to 6), the strip the trace left stays linear" \
    [list $le [trs] [logs] [same_wins [xs] {{1 1e6} {0 6}}]] {{1 0} {{a1 b1} a2} {{0 0} {1 0}} 1}

  # the unit of the Y axis
  one3 1
  set gs [lay]
  lset gs 0 [dict replace [lindex $gs 0] yunit dB]
  wviewer::set_graphs $tok $gs
  wviewer::regenerate $tok
  update ; ctx
  wviewer::clear_history $tok
  set y0 [xschem getprop rect 2 0 yunit]
  pcall {wviewer::split_strip 0 $tok kind2}
  update ; ctx
  check "SD13 a strip whose Y reads in dB (a Bode plot of dB traces), split: the rect of every strip carries that unit (before, the new strips had none)" \
    [list $y0 [lmap i {0 1 2} { pcall {xschem getprop rect 2 $i yunit} }] [logs]] [list dB {dB dB dB} $L3]

  # a linear strip stays linear
  one3 0
  set n [pcall {wviewer::split_strip 0 $tok kind2}]
  update ; ctx
  check "SD10 a LINEAR strip split: three linear strips on 1 to 1e6, as before" \
    [list $n [logs] [same_wins [xs] {{1 1e6} {1 1e6} {1 1e6}}]] {2 {{0 0} {0 0} {0 0}} 1}

  # a subwindow of two kinds made on purpose behaves as issue 1930 describes
  one3 1
  pcall {wviewer::split_strip 0 $tok kind2}
  update ; ctx
  axes 1 {logx 0}
  shx 1
  wviewer::clear_history $tok
  set M0 [seen]
  check "SD11 a subwindow of two kinds made ON PURPOSE: after the split, Log X unticked for the middle strip in Graph > Axes... (Shared X off), then Shared X on: that strip is linear on 1 to 1e6 between two logarithmic ones on the powers 0 to 6" \
    [list [logs] [same_wins [xs] {{0 6} {1 1e6} {0 6}}]] {{{1 0} {0 0} {1 0}} 1}
  set aw [axes 1 {x1 1k x2 1meg}]
  set M1 [seen]
  check "SD12 ...X min 1k and X max 1meg typed in the dialog of the LINEAR strip: every strip shows 1 kHz to 1 MHz in its own unit (the powers 3 to 6 on the logarithmic ones, 1e3 to 1e6 on the linear one), one step, and the dialog of each reads 1e3 and 1e6 (issue 1930, rows MX5)" \
    [list [winfo exists $aw] [logs] [same_wins [xs] {{3 6} {1e3 1e6} {3 6}}] [depth] [lrange [axread 0] 0 1] [lrange [axread 1] 0 1]] \
    [list 0 {{1 0} {0 0} {1 0}} 1 {1 0} {1e3 1e6} {1e3 1e6}]
  set wu [walk keyu]
  set wU [walk keyU]
  check "SD12 ...u until nothing changes: one press, the three strips as before OK; U: one press, 1 kHz to 1 MHz on each again" \
    [list [llength $wu] [expr {[lindex $wu 0] eq $M0}] [llength $wU] [expr {[lindex $wU 0] eq $M1}]] {1 1 1 1}

  # --------------------------------------------------------------------------
  # FD: the fields of Graph > Axes... inside a zoom
  # --------------------------------------------------------------------------
  one3 1
  set B [b3box 0]
  set dB [depth]
  set p1 [lindex $B 0 0]
  set p2 [lindex $B 0 1]
  set texts {}
  for {set i 0} {$i < 10} {incr i} { axes 0 {} ; lappend texts $::ax_loaded }
  set f0 [lindex $texts 0]
  set fx1 [lindex $f0 0]
  set fx2 [lindex $f0 1]
  check "FD1 the card: inside a box zoom on a strip with Log X, Graph > Axes... reads X min and X max as the VALUES of the two ends in AT MOST EIGHT FIGURES (before: up to seventeen), each within half a unit of its eighth figure of ten to the power the rect holds, where that value written out takes more than eight" \
    [list [expr {[figs $fx1] <= 8 && [figs $fx2] <= 8}] \
          [expr {abs($fx1 - pow(10.0, $p1)) <= 5.0000001e-8 * $fx1 && abs($fx2 - pow(10.0, $p2)) <= 5.0000001e-8 * $fx2}] \
          [expr {[figs [pcall {wviewer::log_val $p1}]] > 8 || [figs [pcall {wviewer::log_val $p2}]] > 8}]] \
    {1 1 1}
  check "FD2 ...the dialog opened and OK pressed TEN times with nothing typed: the rects read the same text to the last figure, no step, and the fields read the same four texts every time" \
    [list [expr {[wins] eq $B}] [depth] [llength [lsort -unique $texts]]] [list 1 $dB 1]
  set aw [axes 0 {x2 100k}]
  set S [wins]
  check "FD3 ...X max 100k typed alone there: X max is the power 5, and X MIN IS THE TEXT THE RECT HELD, on the rect and in the model (the field was not touched, so the stored number went on, not the eight figures it showed); one step; the dialog opened again reads the same X min text and 1e5" \
    [list [winfo exists $aw] [lindex $S 0 0] [expr {[lindex $S 0 1] == 5}] [lindex [model] 0 0] [depth] [lrange [axread 0] 0 1]] \
    [list 0 $p1 1 $p1 [list [expr {[lindex $dB 0] + 1}] 0] [list $fx1 1e5]]
  set k1 [keyu]
  set wu [wins]
  set k2 [keyU]
  check "FD3 ...u: the box again, text for text; U: the typed end again" \
    [list $k1 [expr {$wu eq $B}] $k2 [expr {[wins] eq $S}]] {ok 1 ok 1}
  keyu
  set d1 [depth]
  set aw [axes 0 [list x1 $fx1 x2 $fx2]]
  check "FD4 the text a field shows typed over it again (the same eight figures in X min and in X max): that is no word about the end: nothing moves, no step" \
    [list [winfo exists $aw] [expr {[wins] eq $B}] [expr {[depth] eq $d1}]] {0 1 1}
  # a figure typed: one more figure put behind the mantissa the field shows
  regsub {(e|$)} $fx1 {1\1} typed
  set aw [axes 0 [list x1 $typed]]
  check "FD5 A FIGURE YOU TYPE IS TAKEN AS TYPED: one more figure typed behind what X min shows ($fx1 made $typed): X min is the power of exactly that number and no longer the text the rect held; X max, not touched, is still its text; one step" \
    [list [winfo exists $aw] [same_wins [list [list [lindex [wins] 0 0]]] [list [list [expr {log10($typed)}]]]] \
          [expr {[lindex [wins] 0 0] ne $p1}] [lindex [wins] 0 1] [expr {[lindex [depth] 0] == [lindex $d1 0] + 1}]] \
    [list 0 1 1 $p2 1]

  # the two fields saying the same number
  one3 1
  set B [b3box 0]
  set dB [depth]
  set fx1 [lindex [axread 0] 0]
  set aw [axes 0 [list x2 $fx1]]
  set msg [expr {[winfo exists $aw] ? [$aw.err cget -text] : {THE DIALOG CLOSED}}]
  check "FD10 inside a box, X max typed as the very text X min shows: the two fields read the same number, so the OK is refused and the dialog stays up with the sentence, the number in it as the fields show it; nothing moved, no step (read as typed, the eight figures made a window too narrow to show anything)" \
    [list $msg [expr {[wins] eq $B}] [expr {[depth] eq $dB}]] \
    [list "X min and X max are the same number ($fx1), a window of no width. Give two limits that differ, or leave both fields blank for an automatic axis." 1 1]
  pcall {wviewer::axes_cancel $tok}
  update

  # both ends typed, the same number of more than eight figures
  one3 0
  set W0 [wins]
  set aw [axes 0 {x1 0.1234567890123 x2 0.1234567890123}]
  set msg [expr {[winfo exists $aw] ? [$aw.err cget -text] : {THE DIALOG CLOSED}}]
  check "FD13 X min and X max both TYPED as the same number of thirteen figures: refused, and the sentence quotes the number as it was typed (not eight figures of it); nothing moved" \
    [list $msg [expr {[wins] eq $W0}]] \
    [list "X min and X max are the same number (0.1234567890123), a window of no width. Give two limits that differ, or leave both fields blank for an automatic axis." 1]
  pcall {wviewer::axes_cancel $tok}
  update

  # the Log tick moved in the same OK: the end nobody typed goes on as the
  # value with all its figures
  one3 1
  set B [b3box 0]
  set p1 [lindex $B 0 0]
  set aw [axes 0 {logx 0 x2 100k}]
  set v1 [lindex [model] 0 0]
  check "FD6 inside that box, Log X unticked and X max 100k typed in ONE OK: the strip is linear from ten to the power X min held, WITH ALL ITS FIGURES (not the eight the field showed), to 1e5" \
    [list [winfo exists $aw] [lindex [logs] 0] [expr {abs($v1 - pow(10.0, $p1)) <= 1e-13 * $v1}] [expr {[figs $v1] > 8}] [lindex [model] 0 1]] \
    {0 {0 0} 1 1 100e3}

  # a LINEAR strip whose ends a wheel step worked out
  one3 0
  cwheel 0
  set W [wins]
  set mW [model]
  set dW [depth]
  set texts {}
  for {set i 0} {$i < 10} {incr i} { axes 0 {} ; lappend texts $::ax_loaded }
  set f0 [lindex $texts 0]
  check "FD7 the sibling on a LINEAR strip: after one step of the wheel with Control the strip stores ends of more than eight figures; Graph > Axes... reads each of the four in at most eight (before: all of them), each within half a unit of its eighth figure" \
    [list [expr {[figs [lindex $mW 0 0]] > 8 && [figs [lindex $mW 0 1]] > 8}] \
          [lmap t $f0 { expr {[figs $t] <= 8} }] \
          [lmap t $f0 v [lindex $mW 0] { expr {abs($t - $v) <= 5.0000001e-8 * abs($v)} }]] \
    {1 {1 1 1 1} {1 1 1 1}}
  check "FD7 ...in the notation of the stored number: X of this strip is stored written out (tens of thousands, no exponent) and reads written out, not as mantissa and exponent" \
    [list [regexp {[eE]} [lindex $mW 0 0]] [lmap t $f0 v [lindex $mW 0] { expr {[regexp {[eE]} $t] == [regexp {[eE]} $v]} }] [expr {[lindex $mW 0 0] > 1000}]] \
    {0 {1 1 1 1} 1}
  check "FD8 ...OK pressed ten times with nothing typed: rects and model the same text to the last figure, no step" \
    [list [expr {[wins] eq $W}] [expr {[model] eq $mW}] [depth] [llength [lsort -unique $texts]]] [list 1 1 $dW 1]
  set aw [axes 0 {x2 900k}]
  check "FD9 ...X max 900k typed alone: X MIN IS STILL THE STORED NUMBER to the last figure on the rect and in the model (not the eight figures its field showed), X max is 900e3; one step; u: the strip as the wheel left it, text for text" \
    [list [winfo exists $aw] [lindex [wins] 0 0] [lindex [model] 0 0] [lindex [model] 0 1] [expr {[lindex [depth] 0] == [lindex $dW 0] + 1}] [keyu] [expr {[wins] eq $W}]] \
    [list 0 [lindex $mW 0 0] [lindex $mW 0 0] 900e3 1 ok 1]

  # --------------------------------------------------------------------------
  # FD11, FD12: a window narrower than eight figures (the second reader's M2)
  # --------------------------------------------------------------------------
  foreach {tag lg what} {FD11 0 {a LINEAR strip} FD12 1 {a strip with Log X}} {
    one3 $lg
    set deep 0
    for {set i 0} {$i < 200} {incr i} {
      cwheel 0
      lassign [lindex [model] 0] a b
      if {$a ne {} && $b ne {} && abs($b - $a) < 2e-10 * abs($a)} { set deep 1 ; break }
    }
    set W [wins] ; set mW [model] ; set dW [depth]
    lassign [lindex $mW 0] a b c d
    if {$lg} { set va [expr {pow(10.0, $a)}] ; set vb [expr {pow(10.0, $b)}] } else { set va $a ; set vb $b }
    set texts {}
    for {set i 0} {$i < 5} {incr i} { axes 0 {} ; lappend texts $::ax_loaded }
    set f [lindex $texts 0]
    check "$tag $what zoomed with Control and the wheel until its X window is narrower than eight figures of its ends (the two ends written in eight figures are the same text): Graph > Axes... still reads X min and X max APART, each its end to the last figure shown, and in more than eight figures; Y, zoomed with it, apart too" \
      [list $deep [expr {[format %.7e $va] eq [format %.7e $vb]}] [expr {[lindex $f 0] != [lindex $f 1]}] \
            [expr {abs([lindex $f 0] - $va) <= 0.5000001 * pow(10.0, 1 - max([figs [lindex $f 0]], [figs [lindex $f 1]])) * abs($va) && abs([lindex $f 1] - $vb) <= 0.5000001 * pow(10.0, 1 - max([figs [lindex $f 0]], [figs [lindex $f 1]])) * abs($vb)}] \
            [expr {[figs [lindex $f 0]] > 8 || [figs [lindex $f 1]] > 8}] [expr {$c == $d || [lindex $f 2] != [lindex $f 3]}]] \
      {1 1 1 1 1 1}
    check "$tag ...OK pressed five times with nothing typed: rects and model the same text to the last figure, no step, the same four texts every time" \
      [list [expr {[wins] eq $W}] [expr {[model] eq $mW}] [depth] [llength [lsort -unique $texts]]] [list 1 1 $dW 1]
    set aw [axes 0 [list x2 [lindex $f 0]]]
    set msg [expr {[winfo exists $aw] ? [$aw.err cget -text] : {THE DIALOG CLOSED}}]
    check "$tag ...X max typed as the text X min shows there: refused, and the sentence quotes THAT text, with all the figures the field holds (not eight); nothing moved" \
      [list $msg [expr {[wins] eq $W}] [expr {[depth] eq $dW}]] \
      [list "X min and X max are the same number ([lindex $f 0]), a window of no width. Give two limits that differ, or leave both fields blank for an automatic axis." 1 1]
    pcall {wviewer::axes_cancel $tok}
    update
  }

  # --------------------------------------------------------------------------
  # RP: a session log given again
  # --------------------------------------------------------------------------
  set fx [file join $here wave_split_1942]
  proc rdfile {f} { set fd [open $f] ; set t [string trim [read $fd]] ; close $fd ; return $t }
  # what the strips show, in the form the .seen files hold: for each strip its
  # traces, Log X and the four texts of its rect
  proc seen3 {} {
    ctx
    set o {} ; set i 0
    foreach G [lay] {
      lappend o [list [lmap t [wviewer::dget $G traces {}] {dict get $t expr}] [wviewer::dget $G logx 0] [lmap t {x1 x2 y1 y2} {xschem getprop rect 2 $i $t}]]
      incr i
    }
    return $o
  }
  # the same strips, the same traces and Log X, the same windows (as numbers)
  proc same_seen {a b} {
    if {[llength $a] != [llength $b] || ![llength $a]} { return 0 }
    foreach ea $a eb $b {
      if {[lindex $ea 0] ne [lindex $eb 0] || [lindex $ea 1] ne [lindex $eb 1]} { return 0 }
      if {![same_wins [list [lindex $ea 2]] [list [lindex $eb 2]]]} { return 0 }
    }
    return 1
  }
  foreach {tag name cmd made} {RP1 before_split wviewer::split_strip {the two strips the split made} RP2 before_separate wviewer::move_trace_to_new_strip {the strip the command made}} {
    one3 1
    set start [seen3]
    set rc [pcall {replay_action_log [file join $fx $name.session]}]
    update ; ctx
    set want [rdfile [file join $fx $name.seen]]
    check "$tag a session log WRITTEN BEFORE THIS ISSUE (wave_split_1942/$name.session: $cmd without a word on a strip with Log X, then an X range typed for the new strip, in linear numbers), given again with the proc Tools > Replay action log... calls: the strips show what that session showed at its end (wave_split_1942/$name.seen): $made LINEAR, the one the range was typed for on that range" \
      [list [expr {![string match ERR:* $rc]}] [same_seen [seen3] $want] [lmap e [seen3] { lindex $e 1 }] [lmap e $want { lindex $e 1 }] [expr {![same_seen $start $want]}]] \
      [list 1 1 [lmap e $want { lindex $e 1 }] [lmap e $want { lindex $e 1 }] 1]
    check "$tag ...and one line says that the file's command made a linear strip from a logarithmic one, and which word asks for the other" \
      [list [llength $::a_said] [string match "wviewer: $name.session: $cmd there is given without the word kind2, as a session log or a script written before this version gives it, so the strip it made from strip 0 (Log X) has a linear X, as it had then. Write kind2 as the last word of the command for a strip of the same axis kind: that is what the menus do, and the same command typed by hand." [lindex $::a_said 0]]] \
      {1 1}
  }
  # a session the SECOND PASS's code wrote (pass2_split: Graph > Add Graph,
  # Split Strip with the word kind, X 1k to 100k typed for the Add Graph
  # strip the split used, linear on that code)
  one3 1
  set rc [pcall {replay_action_log [file join $fx pass2_split.session]}]
  update ; ctx
  set want [rdfile [file join $fx pass2_split.seen]]
  check "RP4 a session log written by the SECOND PASS's code (wave_split_1942/pass2_split.session: its split line holds the word kind), given again: the strips show what that session showed at its end (pass2_split.seen): the Add Graph strip the split used LINEAR on 1 kHz to 100 kHz, the strip the split made logarithmic; nothing is said" \
    [list [expr {![string match ERR:* $rc]}] [same_seen [seen3] $want] [lmap e [seen3] { lindex $e 1 }] $::a_said] [list 1 1 {1 0 1} {}]
  # a session of today: Graph > Add Graph, Split Strip from the strip's own
  # menu, then Graph > Axes... X 1k to 100k on the strip the split used; its
  # lines, given again
  one3 1
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  wviewer::set_target_strip 0 $tok
  set ::a_log {}
  set m [pcall {wviewer::strip_menu_build $tok 0}]
  set r [minvoke $m {Split Strip}]
  catch {destroy $m}
  axes 1 {x1 1k x2 100k}
  set P [seen3]
  set lines [slines]
  set af [file join $scratch after1942.session]
  set fd [open $af w] ; foreach l $lines { puts $fd $l } ; close $fd
  one3 1
  minvoke $::vtop.wvmenubar.graph {Add Graph}
  wviewer::set_target_strip 0 $tok
  set ::a_said {}
  set rc [pcall {replay_action_log $af}]
  update ; ctx
  check "RP3 a session of TODAY (an Add Graph strip in reach, Split Strip from the strip's menu, X 1k to 100k typed for the strip the split used): its lines carry the word kind2 and the powers of the logarithmic strip in the marked form, and given again (with Graph > Add Graph done first, as in the session) they end on the picture the session ended on: three logarithmic strips, the second on the powers 3 to 5; nothing is said" \
    [list $r $lines [expr {![string match ERR:* $rc]}] [same_seen [seen3] $P] [lmap e $P { lindex $e 1 }] [same_wins [list [lrange [lindex [lindex $P 1] 2] 0 1]] {{3 5}}] $::a_said] \
    [list ok [list [list wviewer::split_strip 0 $tok kind2] [list wviewer::axes_apply $tok 1 {x1 10^3 x2 10^5}]] 1 1 {1 1 1} 1 {}]

  check "AZ1 no error was left for Tk's background handler while the viewer was driven" $::a_bg {}
  interp bgerror {} $a_oldbg
  trace remove execution wviewer::log_action enter a_logspy
  trace remove execution wviewer::echo enter a_sayspy
  pcall {wviewer::close $tok}
  update
} else {
  puts "skip: SD* FD* RP* AZ1 -- no display: the rows drive the real viewer, its menus and its Axes dialog (run_suites.sh test_wave_split_keeps_axis_kind_1942 without --nogui)"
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
