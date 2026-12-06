# issue 1927 -- the Waveform Viewer's dialog Graph > Axes...: a number with an
# engineering suffix, and OK as an undo step of its own.
#
#   tests/headless/run_suites.sh [--nogui] test_wave_axes_dialog_1927
#
# Two answers of the user of 2026-12-06:
#
#   "The dialog takes engineering suffixes: 50u, 1m, 2.5n, 1k, 1meg are read as
#    the forms of ASE-L read them, in the dialog and in the scripted range."
#   "OK is an undo step of its own, and leaves what was not typed alone: one u
#    takes back what the dialog changed and nothing else; an axis whose fields
#    you did not touch keeps its window."
#
#   AN  the reader (wviewer::num_read): ASE-L's own, ase::si_parse, with the
#       simulator's suffix table. AN4 feeds one list of spellings to both
#       readers; AN5 names where the two differ.
#   AJ  what a change of a strip's axes comes to (wviewer::axes_judge), and an
#       end given alone (wviewer::axes_one_end).
#   AD  the command wviewer::axes_apply with its callees replaced by
#       recorders: one undo point, what the rebuild is handed, the line.
#   AX  the real viewer's dialog, driven: the fields filled, the OK button
#       invoked, `u` and `U` sent as keys to the plot.
#
# The close pass (2026-12-06, after the second reader) added: AJ6 and AX28 (a
# suffix on a logarithmic axis is refused: its ends are powers of ten), AJ7,
# AJ8, AX25 to AX27 (the dialog's fields read what the strip shows, and an
# axis counts as changed by its fields), AD8 and AX29 (Shared X: the strips
# that follow the first keep their Y), AD9 (a step with no word of the model
# changed; the same command given twice), and a leg of AX16 (the line about a
# capital M at wviewer::apply_range).
#
# AN, AJ and AD rows run on both arms; AX rows need a display.
#
# NO ROW WAITS: every "next run" is a result file written again and given a
# time of its own, and a key is sent only after Tk says the plot holds the
# keyboard (key_focus).
set ::autosave_backup 0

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
set scratch [test_scratch wvaxes1927]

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

# ============================================================================
# AN* -- both arms: the reader
# ============================================================================
set sufs [pcall {wviewer::num_suffixes}]
check_true "AN0 the table the viewer reads with is the one the forms of ASE-L read with: the simulator's own (its si_suffixes hook), and it is not empty" \
  [expr {$sufs ne {} && $sufs eq [pcall {ase::stat_suffixes}] && $sufs eq [pcall {[ase::backend_hook [ase::default_simulator] si_suffixes]}]}]
proc rd {v} { pcall {wviewer::num_read $v $::sufs} }
proc rdall {vs} { lmap v $vs { rd $v } }
check "AN1 the five spellings of the user's answer, 50u 1m 2.5n 1k 1meg: each is taken, and the number a door stores is the scientific spelling of what was typed (the factor folded into the exponent as text)" \
  [rdall {50u 1m 2.5n 1k 1meg}] {{ok 50e-6} {ok 1e-3} {ok 2.5e-9} {ok 1e3} {ok 1e6}}
check "AN1 ...and a plain number is what issue 1922 left it: taken as typed, a whole number with zeros in front as the decimal number it says" \
  [rdall {0 0.25 -3 1e-6 5. .5 +2.5 010 08 1E5}] {{ok 0} {ok 0.25} {ok -3} {ok 1e-6} {ok 5.} {ok .5} {ok +2.5} {ok 10} {ok 8} {ok 1E5}}
check "AN2 every suffix of the table in either case (f p n u m k meg g t, and a and mil), a suffix after an exponent, a sign, a fraction with no whole part" \
  [rdall {1f 1p 1n 1u 1m 1k 1meg 1g 1t 1a 1F 1P 1N 1U 1K 1MEG 1G 1T 1e3k 1e-6u -2.5m +3k .5u 12.5meg}] \
  {{ok 1e-15} {ok 1e-12} {ok 1e-9} {ok 1e-6} {ok 1e-3} {ok 1e3} {ok 1e6} {ok 1e9} {ok 1e12} {ok 1e-18} {ok 1e-15} {ok 1e-12} {ok 1e-9} {ok 1e-6} {ok 1e3} {ok 1e6} {ok 1e9} {ok 1e12} {ok 1e6} {ok 1e-12} {ok -2.5e-3} {ok +3e3} {ok .5e-6} {ok 12.5e6}}
check "AN2 ...m against meg: 1m is a thousandth, 1meg 1Meg 1MEG 1mEG a million (the longest suffix first); a capital M alone at the end is MILLI, as the simulator reads it, and the reader marks it" \
  [rdall {1m 1meg 1Meg 1MEG 1mEG 1M 2.5M}] {{ok 1e-3} {ok 1e6} {ok 1e6} {ok 1e6} {ok 1e6} {warn 1e-3 caseM} {warn 2.5e-3 caseM}}
check "AN2 ...letters after a suffix are a unit and count for nothing (50us 1ms 10mV 5kHz); a unit with no suffix before it is not taken (2V 1s 3Hz), nor a suffix with no number (u, meg), nor a letter that is no suffix (1x 1q)" \
  [rdall {50us 1ms 10mV 5kHz 2V 1s 3Hz u meg 1x 1q}] {{ok 50e-6} {ok 1e-3} {ok 10e-3} {ok 5e3} bad bad bad bad bad bad bad}
check "AN2 ...mil, the one factor that is no power of ten, is spelled from the reader's value" \
  [list [rd 1mil] [pcall {expr {abs([lindex [rd 2mil] 1] - 50.8e-6) < 1e-18}}]] {{ok 2.54e-05} 1}
check "AN3 the refusal of issue 1922 is not weakened: a blank, inf and nan in any case, a value that overflows with or without a suffix (1e400, 1e308k, 1e400u), hex, binary and octal spellings with or without a suffix, half an exponent, two numbers, two signs, a comma" \
  [rdall {{} inf -inf Infinity nan NaN infu 1e400 -1e400 1e308k 1e400u 0x10 0x10u 0b1 0o7 1e 1eu {1 2} --1 1,5u 1.u}] \
  [lrepeat 21 bad]
check "AN3 ...and no blank is taken inside or around a value, with or without a suffix (the dialog trims the ends of its fields itself; the reader of the forms would take 50 u)" \
  [rdall {{ 1} {1 } { 50u} {50u } {50 u} "50\tu"}] [lrepeat 6 bad]
check "AN3 ...a whole part with zeros in front is the decimal number it says with a suffix too (010u is ten micro, 08u eight)" \
  [rdall {010u 08u 007k}] {{ok 10e-6} {ok 8e-6} {ok 7e3}}
check "AN3 ...with no table (ASE-L answers none) only a plain number reads, never a guessed suffix" \
  [list [pcall {wviewer::num_read 50u {}}] [pcall {wviewer::num_read 50u}] [pcall {wviewer::num_read 0.5 {}}] [pcall {wviewer::num_read inf {}}]] \
  {bad bad {ok 0.5} bad}
check "AN3 ...teeth: the product the reader of the forms computes for 50u is not the number 50e-6 to the last bit, which is why the viewer stores the folded text" \
  [list [lindex [pcall {ase::si_parse 50u $sufs}] 1] [pcall {expr {[lindex [ase::si_parse 50u $sufs] 1] == 50e-6}}] [pcall {expr {abs([lindex [ase::si_parse 50u $sufs] 1] - 50e-6) < 1e-18}}]] \
  {4.9999999999999996e-5 0 1}

# ONE LIST OF SPELLINGS TO BOTH READERS. For every spelling: the viewer takes
# it exactly when the forms' reader takes it, and as the same number (to
# twelve figures: the forms' reader multiplies, the viewer folds the exponent).
set both {50u 1m 2.5n 1k 1meg 1MEG 1Meg 1mEG 1M 50us 1ms 10mV 5kHz 2V 1s 3Hz u meg 1x 1q
          1f 1p 1n 1g 1t 1a 1mil 2.5mil 0u -0u 1e-6 1e-6u 1e3k .5u +3k -2.5m 150u 100e-6u 12.5meg 0.0001k
          0 1 -3 0.25 1E5 inf nan infu 0x10 0x10u 0b1 1e 1eu --1 1,5u 1.u 1uu 1T 1K 1U}
set diff {}
foreach v $both {
  set a [rd $v]
  set b [pcall {ase::si_parse $v $sufs}]
  set ta [expr {[lindex $a 0] in {ok warn}}]
  set tb [expr {[lindex $b 0] in {ok warn} && [llength $b] >= 2}]
  if {$ta != $tb} { lappend diff "$v: viewer {$a} forms {$b}" ; continue }
  if {!$ta} { continue }
  if {[lindex $a 0] ne [lindex $b 0]} { lappend diff "$v: viewer {$a} forms {$b}" ; continue }
  set x [lindex $a 1] ; set y [lindex $b 1]
  if {[catch {expr {abs($x - $y) > 1e-12 * abs($y)}} off] || $off} { lappend diff "$v: viewer $x forms $y" }
}
check "AN4 one list of spellings to both readers, wviewer::num_read and ase::si_parse with the same table: each is taken by both or refused by both, a capital M is marked by both, and the two numbers agree to twelve figures" \
  $diff {}
check_true "AN4 ...teeth: the list holds spellings both take and spellings both refuse" \
  [expr {[llength [lmap v $both { if {[lindex [rd $v] 0] ne {bad}} { continue } ; set v }]] > 10
         && [llength [lmap v $both { if {[lindex [rd $v] 0] eq {bad}} { continue } ; set v }]] > 30}]
# where the viewer is the stricter of the two, by name: the forms' reader takes
# each of these (or throws), the viewer refuses it or reads it as decimal
set strict {}
foreach {v want} {{50 u} bad { 50u} bad 1e400 bad 1e308k bad 1e400u bad} {
  set b [pcall {ase::si_parse $v $sufs}]
  lappend strict [list [rd $v] [expr {[lindex $b 0] eq {ok}}]]
}
check "AN5 the differences, each named: a blank inside or around the value and a value that is not finite are taken by the forms' reader and refused by the viewer" \
  $strict [lrepeat 5 {bad 1}]
check "AN5 ...and a whole part with zeros in front is decimal to the viewer (010u: ten micro) where the forms' reader converts it as Tcl does (eight micro, and 08u is an error there)" \
  [list [rd 010u] [lindex [pcall {ase::si_parse 010u $sufs}] 1] [rd 08u] [string match ERR:* [pcall {ase::si_parse 08u $sufs}]]] \
  {{ok 10e-6} 8e-6 {ok 8e-6} 1}
check "AN5 ...and a plain number that ends in its point (5.) is taken by the viewer as issue 1922 left it; the forms' reader refuses it" \
  [list [rd 5.] [lindex [pcall {ase::si_parse 5. $sufs}] 0]] {{ok 5.} bad}

# the sentence names the suffix form, and still begins as the rows of issue
# 1922 quote it
check_true "AN6 what to type in the place of a refused value names the plain number and the suffix form" \
  [string match {type a plain decimal number such as 0.25, -3 or 1e-6, or one with an engineering suffix such as 50u, 2.5n or 1meg} [pcall {wviewer::num_cure}]]

# the typed zoom's windows
check "AN7 the windows of a typed zoom, read with the table: a suffix is taken; with no table (a line of the log holds plain numbers) it is refused as before; two ends that are one number however spelled are a window of no width" \
  [list [pcall {wviewer::zoom_wins_ok {0 {x1 50u x2 150u}} 2 $sufs}] \
        [pcall {wviewer::zoom_wins_ok {0 {x1 50u x2 150u}} 2}] \
        [string match {strip 0: x1 and x2 are the same number (50e-6), a window of no width*} [pcall {wviewer::zoom_wins_why {0 {x1 50u x2 50e-6}} 2 $sufs}]] \
        [string match {strip 0: x2 '2V' is not a finite number; type a plain decimal number such as*engineering suffix*} [pcall {wviewer::zoom_wins_why {0 {x1 1 x2 2V}} 2 $sufs}]] \
        [pcall {wviewer::zoom_wins_ok {0 {x1 0 x2 1e400u}} 2 $sufs}] [pcall {wviewer::zoom_wins_ok {0 {x1 {50 u} x2 1}} 2 $sufs}]] \
  {1 0 1 1 0 0}
check "AN7 ...and they are handed on as plain numbers, the smaller end first (150u and 50u: 50e-6 and 150e-6; 010 and 1k: 10 and 1e3)" \
  [pcall {wviewer::zoom_wins_order {0 {x1 150u x2 50u y1 010 y2 1k}} $sufs}] {0 {x1 50e-6 x2 150e-6 y1 10 y2 1e3}}
check "AN7 ...a value the reader took is one wviewer::finite_num takes, so the line a zoom writes is read again by the command that reads it with no table at all" \
  [lmap v {50u 1m 2.5n 1k 1meg 1M 50us 1mil .5u +3k 010u 0u} { pcall {wviewer::finite_num [lindex [rd $v] 1]} }] [lrepeat 12 1]

# ============================================================================
# AJ* -- both arms: what a change of a strip's axes comes to
# ============================================================================
set Gauto {traces {} logx 0 logy 0 x1 {} x2 {} y1 {} y2 {}}
set Gfix  {traces {} logx 0 logy 0 x1 0.2 x2 0.5 y1 {} y2 {}}
proc jd {G asked} { pcall {wviewer::axes_judge $G $asked $::sufs} }
check "AJ1 axes_judge: only what says something else than the model holds is a change. A Y range for an automatic strip; a suffix stored as its number; the number the model holds, however spelled, is no change; nothing asked is no change" \
  [list [jd $Gauto {y1 27.2 y2 27.8}] [jd $Gauto {x1 50u x2 150u}] [jd $Gfix {x1 200m x2 5e-1}] [jd $Gfix {x1 0.20}] [jd $Gfix {}] [jd $Gauto {x1 {} logx 0}]] \
  {{ok {y1 27.2 y2 27.8}} {ok {x1 50e-6 x2 150e-6}} {ok {}} {ok {}} {ok {}} {ok {}}}
check "AJ1 ...an end emptied is a change to an automatic end; a Log tick is a change of its own" \
  [list [jd $Gfix {x1 {}}] [jd $Gfix {logy 1}] [jd $Gfix {logx true x2 {}}]] {{ok {x1 {}}} {ok {logy 1}} {ok {logx 1 x2 {}}}}
check "AJ2 ...the two ends of an axis are judged as the axis will stand, an end not asked for being the model's: equal ends and ends too far apart are refused, ends the larger first are put in order" \
  [list [jd $Gfix {x1 500m}] [jd $Gfix {x1 0.9}] [jd $Gauto {x1 -1e308 x2 1e308}] [jd $Gauto {y1 2 y2 1}] [jd $Gfix {x1 0.5 x2 0.2}]] \
  {{bad same x1 500e-3 x2 0.5} {ok {x1 0.5 x2 0.9}} {bad far x1 -1e308 x2 1e308} {ok {y1 1 y2 2}} {ok {}}}
check "AJ2 ...ONLY an axis an end of which changes is judged: a strip whose model holds two equal X limits takes a change of Y (issue 1922, kept)" \
  [jd {x1 0.5 x2 0.5 y1 {} y2 {}} {y1 1 y2 2}] {ok {y1 1 y2 2}}
check "AJ3 ...refused, with the key and the value as typed: a value that is no finite number (2V, inf, 1e400, a blank inside), a Log tick that is no boolean, a word that is no setting of an axis" \
  [list [jd $Gfix {x2 2V}] [jd $Gfix {y1 inf}] [jd $Gfix {y1 1 y2 1e400}] [jd $Gfix {x1 {50 u}}] [jd $Gfix {logx maybe}] [jd $Gfix {color 4}]] \
  {{bad num x2 2V} {bad num y1 inf} {bad num y2 1e400} {bad num x1 {50 u}} {bad flag logx maybe} {bad key color 4}}
check "AJ3 ...the text of a number is kept as it was read: 50e-6 is stored as 50e-6, not as the number Tcl prints for it" \
  [jd {x1 {} x2 1} {x1 50u}] {ok {x1 50e-6}}
check "AJ4 end_same: two blanks, one number in two spellings; not a blank and a number, not two numbers that differ" \
  [lmap {a b} {{} {} 0.5 5e-1 010 10 {} 0 1 2 50e-6 5e-5} { pcall {wviewer::end_same $a $b} }] {1 1 1 0 0 1}

check "AJ6 axes_judge on an axis that is logarithmic, or becomes so in the same change: a value with a suffix is refused (the ends count powers of ten), a plain number is taken; on the linear axis beside it and after the tick is taken off a suffix is taken" \
  [list [jd {x1 {} x2 {} y1 {} y2 {} logx 1 logy 0} {x1 1k x2 1meg}] [jd {x1 {} x2 {} logx 1} {x1 3 x2 6}] \
        [jd $Gauto {logy 1 y1 1 y2 2k}] [jd {x1 {} x2 {} y1 {} y2 {} logx 1 logy 0} {y1 1m y2 2m}] \
        [jd {x1 {} x2 {} logx 1} {logx 0 x1 1k x2 1meg}]] \
  {{bad logsuf x1 1k} {ok {x1 3 x2 6}} {bad logsuf y2 2k} {ok {y1 1e-3 y2 2e-3}} {ok {logx 0 x1 1e3 x2 1e6}}}
check "AJ6 ...and the typed command says it in one sentence with the example" \
  [pcall {wviewer::axes_why {bad logsuf x1 1k}}] \
  {x1 '1k' carries a suffix, and that axis is logarithmic: its ends are powers of ten; give the power as a plain number (3 for 1k, 6 for 1meg)}
check "AJ7 field_same: a field still says what the dialog put in it when the text is the same or the number is (a suffix included); a blank against a number, another number, and text that is no number are a change" \
  [lmap {f w} {{} {} 0.5 0.5 500m 0.5 5e-1 0.5 0.45729429 0.45729429 {} 0.5 0.5 {} 0.6 0.5 2V 2 abc abc} { pcall {wviewer::field_same $f $w $::sufs} }] \
  {1 1 1 1 1 0 0 0 0 1}

# what the dialog's fields read: the model, or the screen where the engine
# zoomed over it
proc srec {x1 x2 y1 y2} {
  dict create cur [list x1 $x1 x2 $x2 y1 $y1 y2 $y2 ypos1 0 ypos2 2 dataset -1] \
              left {x1 0 x2 1 y1 1 y2 2 ypos1 0 ypos2 2} x {{} {} 0} y {{} {} 0} tr {}
}
proc sh {G rec} { pcall {wviewer::axes_shown $G $rec} }
check "AJ8 axes_shown: an automatic strip nobody zoomed reads four blanks; inside a box that moved X alone, the X the strip shows and a blank Y; a box on both axes, both" \
  [list [sh $Gauto [srec 0 1 1 2]] [sh $Gauto [srec 0.3 0.6 1 2]] [sh $Gauto [srec 0.3 0.6 1.2 1.6]]] \
  {{x1 {} x2 {} y1 {} y2 {}} {x1 0.3 x2 0.6 y1 {} y2 {}} {x1 0.3 x2 0.6 y1 1.2 y2 1.6}}
check "AJ8 ...a strip with a stored range: the stored text where the strip shows it (250e-3 stays 250e-3), THE SCREEN where a zoom lies over it; with no record of the view, the model" \
  [list [sh {x1 250e-3 x2 750e-3 y1 {} y2 {}} [dict replace [srec 250e-3 750e-3 1 2] left {x1 250e-3 x2 750e-3 y1 1 y2 2}]] \
        [sh {x1 0 x2 1.0 y1 0.1 y2 2.6} [dict replace [srec 0.25 0.457 0.72 1.47] left {x1 0 x2 1.0 y1 0.1 y2 2.6}]] \
        [sh {x1 0 x2 1.0 y1 0.1 y2 2.6} {}]] \
  {{x1 250e-3 x2 750e-3 y1 {} y2 {}} {x1 0.25 x2 0.457 y1 0.72 y2 1.47} {x1 0 x2 1.0 y1 0.1 y2 2.6}}
check "AJ8 ...an end emptied beside an end the model holds, the axis fitted and not zoomed: the model's words, a blank and the number" \
  [sh {x1 {} x2 0.8 y1 {} y2 {}} [srec 0 1 1 2]] {x1 {} x2 0.8 y1 {} y2 {}}

# an end given alone: the other end keeps what the strip shows
proc vrec {x1 x2 y1 y2 {lx1 0} {lx2 1} {ly1 1} {ly2 2}} {
  dict create cur [list x1 $x1 x2 $x2 y1 $y1 y2 $y2 ypos1 0 ypos2 2 dataset -1] \
              left [list x1 $lx1 x2 $lx2 y1 $ly1 y2 $ly2 ypos1 0 ypos2 2] \
              x {{} {} 0} y {{} {} 0} tr {}
}
set vbox [list [vrec 0.3 0.6 1 2] [vrec 0.3 0.6 1.2 1.6]]
proc oe {keep G ch} { pcall {wviewer::axes_one_end $keep $::vbox 1 $G $ch} }
check "AJ5 axes_one_end: X min given alone for a strip that shows 0.3 to 0.6 (the other end automatic): the rebuild is handed the given end and the end the strip shows, with what the axis was last fitted to, so the strip is not put back to the whole sweep" \
  [oe {{} {}} {x1 0.4 x2 {} y1 {} y2 {}} {x1 0.4}] \
  [list {} [list x1 0.4 x2 0.6 left [dict get [lindex $vbox 1] left]]]
check "AJ5 ...X max alone the same; left to the fit as before: an end EMPTIED beside an end the model holds, a given end beyond the end shown (the window would stand reversed), both ends given, both blank, and an end given together with a change of that axis's Log tick (the end shown is in the other unit)" \
  [list [lindex [oe {{} {}} {x1 {} x2 0.5 y1 {} y2 {}} {x2 0.5}] 1] \
        [oe {{} {}} {x1 {} x2 0.5 y1 {} y2 {}} {x1 {}}] \
        [oe {{} {}} {x1 0.7 x2 {} y1 {} y2 {}} {x1 0.7}] \
        [oe {{} {}} {x1 0.4 x2 0.5 y1 {} y2 {}} {x1 0.4}] \
        [oe {{} {}} {x1 {} x2 {} y1 {} y2 {}} {y1 {}}] \
        [oe {{} {}} {x1 0.4 x2 {} y1 {} y2 {} logx 1} {x1 0.4 logx 1}]] \
  [list [list x1 0.3 x2 0.5 left [dict get [lindex $vbox 1] left]] {{} {}} {{} {}} {{} {}} {{} {}} {{} {}}]

# ============================================================================
# AD* -- both arms: wviewer::axes_apply, callees replaced by recorders
# ============================================================================
set ad_stubbed {capture_live_view_state view_take state_snapshot log_action echo set_graphs regenerate}
foreach p $ad_stubbed { rename wviewer::$p wviewer::__ad_$p }
set ::ad_said {}
set ::ad_log {}
set ::ad_wrote {}
set ::ad_keep NONE
set ::ad_folds 0
proc wviewer::echo {msg {tag {}}} { lappend ::ad_said $msg; return 1 }
proc wviewer::log_action {line} { lappend ::ad_log $line; return 1 }
proc wviewer::capture_live_view_state {token} { incr ::ad_folds; return 1 }
proc wviewer::view_take {token} { return $::ad_view }
proc wviewer::state_snapshot {token} { return [list SNAP [dict get $::wviewer::layouts $token graphs]] }
proc wviewer::set_graphs {token gs} {
  lappend ::ad_wrote $gs
  dict set ::wviewer::layouts $token [dict create sharedx $::ad_sharedx graphs $gs]
  return 1
}
proc wviewer::regenerate {token {keep {}}} { set ::ad_keep $keep; return 1 }
set Z __ad1927
dict set ::wviewer::windows $Z [dict create top .none win_path .none.drw]
set ::ad_sharedx 0
proc ad_stage {gs view} {
  dict set ::wviewer::layouts $::Z [dict create sharedx $::ad_sharedx graphs $gs]
  set ::ad_view $view
  set ::wviewer::undo_hist($::Z) {P0}
  set ::wviewer::redo_hist($::Z) {R0}
  set ::ad_said {} ; set ::ad_log {} ; set ::ad_wrote {} ; set ::ad_keep NONE ; set ::ad_folds 0
}
proc ad_depth {} { wviewer::history_depth $::Z }
set tr1 {{expr a1 name {} vec a1 color 4}}
set tr2 {{expr a2 name {} vec a2 color 5}}
set G1 [dict create traces $tr1 logx 0 logy 0 x1 {} x2 {} y1 {} y2 {}]
set G2 [dict create traces $tr2 logx 0 logy 0 x1 {} x2 {} y1 {} y2 {}]
proc vr {G x1 x2 y1 y2} {
  dict create cur [list x1 $x1 x2 $x2 y1 $y1 y2 $y2 ypos1 0 ypos2 2 dataset -1] \
              left {x1 0 x2 1 y1 1 y2 2 ypos1 0 ypos2 2} \
              x [list [dict get $G x1] [dict get $G x2] 0] y [list [dict get $G y1] [dict get $G y2] 0] tr [dict get $G traces]
}
# both strips inside a box zoom the engine made (X 0.3 to 0.6 on both, Y of strip 1)
set vb2 [list [vr $G1 0.3 0.6 1 2] [vr $G2 0.3 0.6 1.2 1.6]]
ad_stage [list $G1 $G2] $vb2
set r [pcall {wviewer::axes_apply $Z 0 {y1 1.2 y2 1.8}}]
check "AD1 axes_apply with a Y range for strip 0 of a viewer inside a box zoom: it answers 1 and takes ONE undo point, which drops what waited to be redone" \
  [list $r [ad_depth]] {1 {2 0}}
check "AD1 ...the point holds the model as it was (no range in it) and beside it the windows the engine alone knew before the change, so u shows the box again" \
  [pcall {lindex $::wviewer::undo_hist($Z) end}] \
  [list SNAP [list $G1 $G2] [pcall {wviewer::step_view $vb2}]]
check "AD1 ...the model takes the two Y ends of that strip and nothing else" \
  [list [llength $::ad_wrote] [lindex $::ad_wrote end]] [list 1 [list [dict replace $G1 y1 1.2 y2 1.8] $G2]]
check "AD1 ...THE X OF THAT STRIP IS HANDED TO THE REBUILD AS THE STRIP SHOWS IT (the box, with what it was last fitted to, so it still counts as a zoom), its Y is left to the model, and the other strip keeps both axes as shown" \
  [list [pcall {dict remove [lindex $::ad_keep 0] dataset}] [pcall {dict remove [lindex $::ad_keep 1] dataset}]] \
  [list [list x1 0.3 x2 0.6 left [dict get [lindex $vb2 0] left]] \
        [list x1 0.3 x2 0.6 y1 1.2 y2 1.6 ypos1 0 ypos2 2 left [dict get [lindex $vb2 1] left]]]
check "AD1 ...one line, the command itself with the change as it was stored; nothing is said; the strips were folded once before the write" \
  [list $::ad_log $::ad_said $::ad_folds] [list [list [list wviewer::axes_apply $Z 0 {y1 1.2 y2 1.8}]] {} 1]

ad_stage [list [dict replace $G1 y1 1.2 y2 1.8] $G2] $vb2
set r [pcall {wviewer::axes_apply $Z 0 {y1 1.20 y2 18e-1 logx 0}}]
check "AD2 axes_apply with what the strip's model holds already (in another spelling): 0, NO point, what waited to be redone still waits, nothing written, no rebuild, no line, nothing said" \
  [list $r [ad_depth] $::ad_wrote $::ad_keep $::ad_log $::ad_said $::ad_folds] {0 {1 1} {} NONE {} {} 0}

ad_stage [list $G1 $G2] $vb2
set got {}
foreach {tag tok gi asked pat} {
  unit    Z 0 {x1 0 x2 2V}       {wviewer::axes_apply: x2 '2V' is not a finite number; type a plain decimal number such as*engineering suffix such as 50u, 2.5n or 1meg (or {} for an automatic end). Nothing was changed.}
  inf     Z 0 {y1 0 y2 inf}      {wviewer::axes_apply: y2 'inf' is not a finite number; *Nothing was changed.}
  over    Z 0 {y1 0 y2 1e400u}   {wviewer::axes_apply: y2 '1e400u' is not a finite number; *Nothing was changed.}
  same    Z 0 {x1 500m x2 0.5}   {wviewer::axes_apply: x1 and x2 are the same number (500e-3), a window of no width; give two ends that differ*Nothing was changed.}
  far     Z 0 {x1 -1e308 x2 1e308} {wviewer::axes_apply: x1 '-1e308' and x2 '1e308' are further apart than a number can hold; give two ends closer together. Nothing was changed.}
  flag    Z 0 {logy perhaps}     {wviewer::axes_apply: logy 'perhaps' is neither 0 nor 1; *Nothing was changed.}
  key     Z 0 {colour 4}         {wviewer::axes_apply: 'colour' is not a setting of an axis; *Nothing was changed.}
  strip   Z 2 {y1 0 y2 1}        {wviewer::axes_apply: strip '2' is not in this viewer (it has 2 strips, counted from 0); name a strip that is on screen. Nothing was changed.}
  strip-x Z 0x1 {y1 0 y2 1}      {wviewer::axes_apply: strip '0x1' is not in this viewer*Nothing was changed.}
  window  N 0 {y1 0 y2 1}        {wviewer::axes_apply: no waveform viewer window is open for '__nobody'*Nothing was changed.}
} {
  set ::ad_said {}
  set t_ [expr {$tok eq {Z} ? $Z : {__nobody}}]
  set r [pcall {wviewer::axes_apply $t_ $gi $asked}]
  lappend got $tag [list $r [llength $::ad_said] [string match $pat [lindex $::ad_said 0]]]
}
check "AD3 axes_apply refuses, answers 0 and says in one sentence what is wrong and what to type: a unit with no suffix, inf, a value that overflows with a suffix, two equal ends, two ends too far apart, a Log tick that is no boolean, a word that is no setting, a strip the viewer does not have (also in a hex spelling), a window that is not open" \
  $got {unit {0 1 1} inf {0 1 1} over {0 1 1} same {0 1 1} far {0 1 1} flag {0 1 1} key {0 1 1} strip {0 1 1} strip-x {0 1 1} window {0 1 1}}
check "AD3 ...and after all of them NOTHING was written, no point was taken, what waited to be redone still waits, no rebuild, no line" \
  [list [ad_depth] $::ad_wrote $::ad_keep $::ad_log $::ad_folds] {{1 1} {} NONE {} 0}

# X alone: Y is carried as the strip shows it and the model's Y is not written
set vfit [list [vr $G1 0 1 1 2] [vr $G2 0 1 1 2]]
ad_stage [list $G1 $G2] $vfit
set r [pcall {wviewer::axes_apply $Z 0 {x1 250m x2 750m}}]
check "AD4 axes_apply with an X range typed with suffixes (250m, 750m) for a strip nobody zoomed: the model holds the numbers as 250e-3 and 750e-3, its Y stays automatic, and the line holds the same numbers" \
  [list $r [lindex $::ad_wrote end 0] $::ad_log] \
  [list 1 [dict replace $G1 x1 250e-3 x2 750e-3] [list [list wviewer::axes_apply $Z 0 {x1 250e-3 x2 750e-3}]]]
check "AD4 ...the rebuild is handed the Y that strip SHOWS (1 to 2), so an automatic Y is not fitted again over the new X window, and the X the model now holds; the strip beside it is rebuilt as it always was" \
  [list [pcall {dict remove [lindex $::ad_keep 0] dataset left}] [pcall {dict remove [lindex $::ad_keep 1] dataset}]] \
  [list {y1 1 y2 2 ypos1 0 ypos2 2 x1 250e-3 x2 750e-3} {}]
set line [lindex $::ad_log 0]
ad_stage [list $G1 $G2] $vfit
check "AD4 ...the line it wrote, given again from the same start, makes the same change (the session's log is replayed with it)" \
  [list [pcall $line] [lindex $::ad_wrote end 0] [ad_depth]] \
  [list 1 [dict replace $G1 x1 250e-3 x2 750e-3] {2 0}]

# a capital M: taken as the forms take it (milli), and said
ad_stage [list $G1 $G2] $vfit
set r [pcall {wviewer::axes_apply $Z 1 {y1 1M y2 2}}]
check "AD5 axes_apply with 1M: taken as a thousandth, as the forms of ASE-L and the simulator read it, and ONE line says so and names 1meg for a million" \
  [list $r [pcall {dict get [lindex $::ad_wrote end 1] y1}] [llength $::ad_said] \
        [string match {wviewer: '1M' was read as 1e-3: a capital M is milli, as the simulator reads it. Type 1meg for a million.} [lindex $::ad_said 0]]] \
  {1 1e-3 1 1}

# an end given alone inside the box
ad_stage [list $G1 $G2] $vb2
set r [pcall {wviewer::axes_apply $Z 1 {x1 0.4}}]
check "AD6 axes_apply with X min alone for a strip inside a box zoom (it shows 0.3 to 0.6): the model takes that end and its other end stays automatic; the rebuild is handed X as 0.4 to 0.6 (the end nobody typed as the strip shows it) and the Y the strip shows" \
  [list $r [lindex $::ad_wrote end 1] [pcall {dict remove [lindex $::ad_keep 1] dataset left}]] \
  [list 1 [dict replace $G2 x1 0.4] {y1 1.2 y2 1.6 ypos1 0 ypos2 2 x1 0.4 x2 0.6}]

# Shared X on: an X typed for the first strip is the subwindow's
set ::ad_sharedx 1
ad_stage [list $G1 $G2] $vb2
set r [pcall {wviewer::axes_apply $Z 0 {x1 0.1 x2 0.9}}]
check "AD7 with Shared X on, an X range for the first strip: the other strip of the subwindow is handed the same X (0.1 to 0.9), so the strips stay lined up" \
  [list $r [pcall {dict get [lindex $::ad_keep 0] x1}] [pcall {dict get [lindex $::ad_keep 0] x2}] [pcall {dict get [lindex $::ad_keep 1] x1}] [pcall {dict get [lindex $::ad_keep 1] x2}]] \
  {1 0.1 0.9 0.1 0.9}
set ::ad_sharedx 0
ad_stage [list $G1 $G2] $vb2
set r [pcall {wviewer::axes_apply $Z 0 {x1 0.1 x2 0.9}}]
check "AD7 ...with Shared X off the range is that strip's alone, as it always was: the other strip keeps the box" \
  [list $r [pcall {dict get [lindex $::ad_keep 1] x1}] [pcall {dict get [lindex $::ad_keep 1] x2}]] {1 0.3 0.6}

# Shared X on, nobody zoomed: the strip that follows keeps its Y as shown
set ::ad_sharedx 1
ad_stage [list $G1 $G2] $vfit
set r [pcall {wviewer::axes_apply $Z 0 {x1 0.1 x2 0.9}}]
check "AD8 with Shared X on and no zoom, an X range for the first strip: the strip that FOLLOWS is handed the Y it shows (1 to 2) beside the new X, as the first strip is, so its automatic Y is not fitted again where the first strip's is not" \
  [list $r [pcall {dict remove [lindex $::ad_keep 0] dataset left}] [pcall {dict remove [lindex $::ad_keep 1] dataset left}]] \
  {1 {y1 1 y2 2 ypos1 0 ypos2 2 x1 0.1 x2 0.9} {y1 1 y2 2 ypos1 0 ypos2 2 x1 0.1 x2 0.9}}
set ::ad_sharedx 0

# both ends of a zoomed axis given, the model saying the same already: the
# strip goes from the zoom to what the model says
ad_stage [list $G1 $G2] $vb2
set r [pcall {wviewer::axes_apply $Z 0 {x1 {} x2 {}}}]
check "AD9 axes_apply with both X ends automatic for an automatic strip inside a box: the model has nothing to change, and it is a step all the same: one point, no write to the model, the rebuild is handed no X for that strip (so X is fitted) and the Y it shows, the box for the strip beside it, and the line names the axis" \
  [list $r [ad_depth] $::ad_wrote [pcall {dict remove [lindex $::ad_keep 0] dataset left}] [pcall {dict get [lindex $::ad_keep 1] x1}] $::ad_log] \
  [list 1 {2 0} {} {y1 1 y2 2 ypos1 0 ypos2 2} 0.3 [list [list wviewer::axes_apply $Z 0 {x1 {} x2 {}}]]]
ad_stage [list [dict replace $G1 x1 0.4] $G2] $vb2
set r [pcall {wviewer::axes_apply $Z 0 {x1 0.4}}]
check "AD9 ...one end given that the model holds already (the command given a second time): 0, no point, nothing written, no rebuild, no line" \
  [list $r [ad_depth] $::ad_wrote $::ad_keep $::ad_log $::ad_folds] {0 {1 1} {} NONE {} 0}

foreach p $ad_stubbed {
  rename wviewer::$p {}
  rename wviewer::__ad_$p wviewer::$p
}
set ::wviewer::windows [dict remove $::wviewer::windows $Z]
set ::wviewer::layouts [dict remove $::wviewer::layouts $Z]
unset -nocomplain ::wviewer::undo_hist($Z) ::wviewer::redo_hist($Z)

# ============================================================================
# AX* -- the real viewer's dialog (display arm)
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
  # the focus and wait until Tk says it has it (the gate of
  # test_wave_fit_zoom_undo_1922)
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
  proc model {} {
    lmap G [lay] { lmap k {x1 x2 y1 y2} { wviewer::dget $G $k {} } }
  }
  proc logs {} { lmap G [lay] { list [wviewer::dget $G logx 0] [wviewer::dget $G logy 0] } }
  proc depth {} { wviewer::history_depth $::tok }
  proc stage {{auto 1}} {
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
  proc wheel {mods dir px py} {
    set st [dict get {plain 0 shift 1 ctrl 4 cs 5} $mods]
    ev <Motion> -x $px -y $py
    ev [expr {$dir eq {up} ? {<ButtonPress-4>} : {<ButtonPress-5>}}] -x $px -y $py -state $st
    update
  }
  # a right-button box in strip gi, from a quarter in to `dx` right and `dy` up
  proc b3box {gi {dx 200} {dy 80}} {
    lassign [inpix $gi] px py
    ev <Motion> -x $px -y $py -state 0
    ev <ButtonPress-3> -x $px -y $py -state 0
    ev <B3-Motion> -x [expr {$px + $dx / 3}] -y [expr {$py - $dy / 3}] -state 1024
    ev <B3-Motion> -x [expr {$px + $dx}] -y [expr {$py - $dy}] -state 1024
    ev <ButtonRelease-3> -x [expr {$px + $dx}] -y [expr {$py - $dy}] -state 1024
    ctx
    return [wins]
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
  # Graph > Axes... opened on strip gi (the menu's own command), `fields`
  # typed into it (`{field text ...}`; logx / logy set the tick), and OK
  # pressed (`how` ok), Return pressed in the first field (return), Cancel
  # pressed (cancel), the window closed by its close button (close), or the
  # dialog left open (open). Answers the dialog's path.
  proc axes {gi fields {how ok}} {
    set aw [pcall {wviewer::axes_dialog $::tok}]
    update
    if {![winfo exists $aw]} { return "NO DIALOG: $aw" }
    if {$gi != 0} {
      $aw.graph set $gi
      event generate $aw.graph <<ComboboxSelected>>
      update
    }
    set ::ax_loaded [lmap en {x1 x2 y1 y2} { $aw.$en get }]
    axes_type $aw $fields
    axes_end $aw $how
    return $aw
  }
  proc axes_type {aw fields} {
    foreach {en v} $fields {
      if {$en in {logx logy}} {
        set ::wviewer::axl($::tok,[string index $en 3]) $v
      } else {
        $aw.$en delete 0 end
        $aw.$en insert 0 $v
      }
    }
    update
  }
  proc axes_end {aw how} {
    switch -exact -- $how {
      ok     { $aw.btns.proceed invoke }
      return {
        # the key goes to the window that holds the keyboard: wait for the field
        for {set i 0} {$i < 200} {incr i} {
          catch {focus -force $aw.x1}
          update
          if {[focus -displayof $aw] eq "$aw.x1"} { break }
          after 50
        }
        event generate $aw.x1 <Return>
      }
      cancel { $aw.btns.cancel invoke }
      close  { destroy $aw }
      open   { }
    }
    update
    ctx
  }
  proc axes_msg {aw} {
    if {![winfo exists $aw]} { return {THE DIALOG CLOSED} }
    return [$aw.err cget -text]
  }

  set ::a_bg {}
  set a_oldbg [interp bgerror {}]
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
  check "AV0 the viewer of the session opens and its canvas is mapped" \
    [list $opened [viewer_ready $::vtop]] {1 1}
  ctx

  set ::arawf [file join $scratch run a1927run.raw]
  file mkdir [file dirname $::arawf]
  set ::arun 0
  # one run: a dc sweep 0..top in 11 points, every signal gain * (sweep + 1)
  proc wrrun {top {gain 1.0}} {
    incr ::arun
    set n 11
    set b "Title: a1927 run $::arun\nDate: Sun Dec  6 12:00:00 2026\nPlotname: DC transfer characteristic\nFlags: real\n"
    append b "No. Variables: 4\nNo. Points: $n\nVariables:\n\t0\tv-sweep\tvoltage\n\t1\ta1\tvoltage\n\t2\ta2\tvoltage\n\t3\tb1\tvoltage\nValues:\n"
    for {set i 0} {$i < $n} {incr i} {
      set x [expr {$i * $top / ($n - 1.0)}]
      set v [expr {$gain * ($x + 1.0)}]
      append b "$i\t$x\n\t$v\n\t$v\n\t$v\n\n"
    }
    set f [open $::arawf w]; puts -nonewline $f $b; close $f
    file mtime $::arawf [expr {1700000000 + 100 * $::arun}]
  }
  proc realrun {top {gain 1.0}} {
    wrrun $top $gain
    set r [pcall {wviewer::attach_raw $::tok $::arawf dc}]
    update
    ctx
    return $r
  }
  proc fitwin {top gain} { list 0 $top $gain [expr {$gain * ($top + 1.0)}] }
  proc allfit {top gain} { lrepeat [nstrips] [fitwin $top $gain] }
  proc allauto {} { lrepeat [nstrips] {{} {} {} {}} }
  # two strips a1 and a2 on run (1, 1), both automatic, no history
  proc fresh {} {
    set r [realrun 1.0 1.0]
    wviewer::set_graphs $::tok {}
    wviewer::regenerate $::tok
    wviewer::set_plot_mode single $::tok
    wviewer::plot_signals $::tok {a1}
    wviewer::add_graph $::tok
    wviewer::set_target_strip 1 $::tok
    wviewer::plot_signals $::tok {a2}
    update
    stage 1
    wviewer::clear_history $::tok
    set ::a_log {}
    set ::a_said {}
    return $r
  }
  set ::a_log {}
  proc a_logspy {cmd args} { lappend ::a_log [lindex $cmd 1] }
  trace add execution wviewer::log_action enter a_logspy
  set ::a_said {}
  proc a_sayspy {cmd args} { lappend ::a_said [lindex $cmd 1] }
  trace add execution wviewer::echo enter a_sayspy
  # the lines of the steps of this suite
  proc zlines {} {
    lmap l $::a_log { expr {[lindex $l 0] in {wviewer::zoom_to wviewer::axes_apply wviewer::fit wviewer::undo wviewer::redo wviewer::zoom_step} ? $l : [continue]} }
  }
  proc xof {w gi} { lrange [lindex $w $gi] 0 1 }
  proc yof {w gi} { lrange [lindex $w $gi] 2 3 }

  set r0 [fresh]
  check "AV1 fixture: two strips on a result file a run wrote (sweep 0 to 1, signals 1 to 2), both automatic and both showing the whole wave" \
    [list $r0 [nstrips] [model] [same_wins [wins] [allfit 1.0 1.0]]] [list 1 2 [allauto] 1]

  # ==========================================================================
  # the card: a box zoom, then a Y range typed for one strip, OK
  # ==========================================================================
  fresh
  set B [b3box 1]
  set d0 [depth]
  check_true "AX0 fixture: a right-button box in strip 1 moved the X of both strips and the Y of strip 1, and is one undo step" \
    [expr {![same_wins [list [xof $B 0]] [list {0 1.0}]] && [same_wins [list [xof $B 0]] [list [xof $B 1]]]
           && ![same_wins [list [yof $B 1]] [list {1.0 2.0}]] && $d0 eq {1 0}}]
  set ::a_log {}
  set aw [axes 0 {y1 1.2 y2 1.6}]
  set C [wins]
  check "AX1 Graph > Axes... on strip 0 inside the box (the X fields read the X the strip SHOWS, the Y fields are blank: Y is automatic and nobody zoomed it), Y min 1.2 and Y max 1.6 typed, OK: the dialog closes, strip 0 shows Y 1.2 to 1.6, and the model holds that Y range and nothing else" \
    [list $::ax_loaded [winfo exists $aw] [same_wins [list [yof $C 0]] [list {1.2 1.6}]] [model]] \
    [list [list {*}[xof $B 0] {} {}] 0 1 {{{} {} 1.2 1.6} {{} {} {} {}}}]
  check "AX1 ...THE X OF THAT STRIP IS STILL THE BOX: it shows the X window the strip beside it shows, so the strips stay lined up, and the other strip is as the box left it" \
    [list [same_wins [list [xof $C 0]] [list [xof $B 0]]] [same_wins [list [lindex $C 1]] [list [lindex $B 1]]]] {1 1}
  check "AX1 ...OK IS ONE UNDO STEP OF ITS OWN (the depth went from 1 to 2) and one line of the log, the command that makes the same change" \
    [list [depth] [zlines]] [list {2 0} [list [list wviewer::axes_apply $tok 0 {y1 1.2 y2 1.6}]]]
  set k [keyu]
  check "AX2 one u over the plot: it takes back WHAT THE DIALOG CHANGED AND NOTHING ELSE. Every strip shows what it showed before OK (the box zoom is still there), the model holds no range, and one step waits to be redone" \
    [list $k [same_wins [wins] $B] [model] [depth]] [list ok 1 [allauto] {1 1}]
  set k [keyu]
  check "AX2 ...the NEXT u takes back the box zoom: the whole wave on both strips" \
    [list $k [same_wins [wins] [allfit 1.0 1.0]] [model] [depth]] [list ok 1 [allauto] {0 2}]
  set k [keyu]
  check "AX2 ...and a third u has nothing to take back: the view stays" \
    [list $k [same_wins [wins] [allfit 1.0 1.0]] [depth]] {ok 1 {0 2}}
  set k1 [keyU]
  set w1 [wins]
  set k2 [keyU]
  check "AX3 U gives the box again, and the next U the dialog's change: every strip shows what it showed after OK, and the model holds the Y range of strip 0 again" \
    [list $k1 [same_wins $w1 $B] $k2 [same_wins [wins] $C] [model] [depth]] \
    [list ok 1 ok 1 {{{} {} 1.2 1.6} {{} {} {} {}}} {2 0}]
  keyu
  set r [realrun 1.0 2.0]
  check "AX4 after u the Y of strip 0 is automatic again: the next run, signals twice as high (2 to 4), is fitted on it by itself (the range 1.2 to 1.6 left behind would show an empty strip)" \
    [list $r [lindex [model] 0] [expr {[lindex [wins] 0 2] >= 2.0 && [lindex [wins] 0 3] <= 4.0}]] [list 1 {{} {} {} {}} 1]

  # ==========================================================================
  # what is no step: OK with nothing changed, Cancel, the close button
  # ==========================================================================
  fresh
  set B [b3box 1]
  set d0 [depth]
  set ::a_log {}
  set aw [axes 0 {}]
  check "AX5 Graph > Axes... on a strip inside a box zoom, OK with nothing typed: the dialog closes, NO step, no line, and every strip shows what it showed (the strip the dialog named keeps the box)" \
    [list [winfo exists $aw] [depth] [zlines] [same_wins [wins] $B] [model]] [list 0 $d0 {} 1 [allauto]]
  set aw [axes 0 {x1 0.2 x2 0.8 y1 1.1 y2 1.9 logy 1} cancel]
  check "AX6 the same dialog with four fields typed and Log Y ticked, Cancel: the dialog closes, no step, no line, nothing moved, the model as it was" \
    [list [winfo exists $aw] [depth] [zlines] [same_wins [wins] $B] [model] [logs]] [list 0 $d0 {} 1 [allauto] {{0 0} {0 0}}]
  set aw [axes 0 {x1 0.2 x2 0.8 y1 1.1 y2 1.9 logy 1} close]
  check "AX6 ...and closed by the window's close button: the same" \
    [list [winfo exists $aw] [depth] [zlines] [same_wins [wins] $B] [model] [logs]] [list 0 $d0 {} 1 [allauto] {{0 0} {0 0}}]
  set aw [axes 0 {} open]
  check "AX6 ...the dialog opened after that shows the strip as it was: the X of the box, a blank Y, and no tick" \
    [list $::ax_loaded [pcall {set ::wviewer::axl($tok,x)}] [pcall {set ::wviewer::axl($tok,y)}]] [list [list {*}[xof $B 0] {} {}] 0 0]
  axes_end $aw cancel

  # ==========================================================================
  # a number with an engineering suffix
  # ==========================================================================
  fresh
  set aw [axes 0 {x1 0.25 x2 0.75}]
  check "AX7p an X range in plain numbers (0.25, 0.75) for strip 0, whose Y is automatic: the Y of that strip, whose fields were not touched, KEEPS ITS WINDOW (1 to 2; a fit over the new X window would be narrower) and stays automatic in the model" \
    [list [same_wins [list [xof [wins] 0]] [list {0.25 0.75}]] [same_wins [list [yof [wins] 0]] [list {1.0 2.0}]] [lindex [model] 0]] {1 1 {0.25 0.75 {} {}}}
  fresh
  set aw [axes 0 {x1 250m x2 750m}]
  set C [wins]
  check "AX7 X min 250m and X max 750m typed for strip 0, OK: taken. Strip 0 shows X 0.25 to 0.75, the model holds the numbers as 250e-3 and 750e-3, one step, and the line holds the numbers" \
    [list [winfo exists $aw] [same_wins [list [xof $C 0]] [list {0.25 0.75}]] [model] [depth] [zlines]] \
    [list 0 1 {{250e-3 750e-3 {} {}} {{} {} {} {}}} {1 0} [list [list wviewer::axes_apply $tok 0 {x1 250e-3 x2 750e-3}]]]
  check "AX7 ...the Y of that strip, whose fields were not touched, KEEPS ITS WINDOW (1 to 2, not a fit over the new X window) and stays automatic; the strip beside it keeps the whole sweep (an X range is the strip's alone, as it always was)" \
    [list [same_wins [list [yof $C 0]] [list {1.0 2.0}]] [same_wins [list [lindex $C 1]] [list [fitwin 1.0 1.0]]]] {1 1}
  set aw [axes 0 {} open]
  check "AX7 ...the dialog opened again shows the numbers as they are stored: 250e-3 and 750e-3, Y blank" \
    $::ax_loaded {250e-3 750e-3 {} {}}
  axes_end $aw cancel
  set r [realrun 1.0 2.0]
  check_true "AX7 ...the next run, signals twice as high (2 to 4): X stays as typed, and the automatic Y of that strip is fitted to the new wave (it lies inside 2 to 4, not at 1 to 2)" \
    [expr {$r == 1 && [same_wins [list [xof [wins] 0]] [list {0.25 0.75}]] && [lindex [wins] 0 2] >= 2.0 && [lindex [wins] 0 3] <= 4.0}]
  set k [keyu]
  check "AX7 ...u: the X range is gone and the strip is automatic again" \
    [list $k [model] [same_wins [list [xof [wins] 0]] [list {0 1.0}]]] [list ok [allauto] 1]

  # Return in a field is OK
  fresh
  set aw [axes 1 {y1 1100m y2 1.9} return]
  check "AX8 the same door by Return in a field, on strip 1, with one end typed with a suffix (1100m): taken, one step" \
    [list [winfo exists $aw] [same_wins [list [yof [wins] 1]] [list {1.1 1.9}]] [lindex [model] 1] [depth]] \
    [list 0 1 {{} {} 1100e-3 1.9} {1 0}]

  # what is refused: the dialog stays up and says which field and what to type
  fresh
  set w0 [wins]
  set got {}
  foreach {tag field val lbl} {
    unit     x2 2V      {X max}
    bare     y1 u       {Y min}
    inf      x2 inf     {X max}
    overflow y1 1e400   {Y min}
    over-suf y2 1e400u  {Y max}
    nan      y2 NaN     {Y max}
    hex      x1 0x10    {X min}
    inside   x1 {5 m}   {X min}
    letter   x2 1x      {X max}
  } {
    set ::a_log {}
    set aw [axes 0 [list x1 0 x2 1 y1 1 y2 2 $field $val]]
    lappend got $tag [list [winfo exists $aw] [depth] [zlines] [model] [same_wins [wins] $w0] \
      [string match "$lbl: '$val' is not a finite number. Type a plain decimal number such as 0.25, -3 or 1e-6, or one with an engineering suffix such as 50u, 2.5n or 1meg, or leave the field blank for an automatic axis." [axes_msg $aw]]]
    pcall {wviewer::axes_cancel $tok}
    update
  }
  set none [list 1 {0 0} {} [allauto] 1 1]
  check "AX9 a field that holds a unit with no suffix (2V), a suffix with no number, inf, a value that overflows with and without a suffix, NaN, a hex spelling, a blank inside the value or a letter that is no suffix, OK: each time the dialog STAYS UP, nothing is written, no step, no line, and the sentence names the field, quotes what was typed and names both the plain number and the suffix form" \
    $got [list unit $none bare $none inf $none overflow $none over-suf $none nan $none hex $none inside $none letter $none]
  set aw [axes 0 {x1 500m x2 0.5}]
  check "AX9 ...two limits that are one number in two spellings (500m and 0.5): the dialog stays up and says so; nothing is written" \
    [list [winfo exists $aw] [axes_msg $aw] [model] [depth]] \
    [list 1 {X min and X max are the same number (500e-3), a window of no width. Give two limits that differ, or leave both fields blank for an automatic axis.} [allauto] {0 0}]
  axes_type $aw {x1 750m x2 250m}
  axes_end $aw ok
  check "AX9 ...corrected in the dialog that stayed up to 750m and 250m, the larger first: put in order and taken" \
    [list [winfo exists $aw] [lindex [model] 0] [same_wins [list [xof [wins] 0]] [list {0.25 0.75}]]] [list 0 {250e-3 750e-3 {} {}} 1]

  # a capital M
  fresh
  set aw [axes 0 {y1 1M y2 2}]
  check "AX10 Y min 1M: taken as the forms of ASE-L take it, a thousandth, and one line says so and names 1meg for a million" \
    [list [winfo exists $aw] [lindex [model] 0] [llength $::a_said] [string match {*'1M' was read as 1e-3: a capital M is milli*Type 1meg for a million.} [lindex $::a_said 0]]] \
    [list 0 {{} {} 1e-3 2} 1 1]

  # ==========================================================================
  # one end typed alone; a field emptied
  # ==========================================================================
  fresh
  set B [b3box 1]
  lassign [xof $B 1] bx1 bx2
  set mid [format %.4f [expr {$bx1 + 0.25 * ($bx2 - $bx1)}]]
  set aw [axes 1 [list x1 $mid]]
  set C [wins]
  check "AX11 inside a box zoom the dialog reads the box on both axes of strip 1; X min alone typed there (a value inside the box): the strip shows X from that value to the end it showed, not the whole sweep; its Y is as the box left it; the model holds what the two X fields say" \
    [list $::ax_loaded [winfo exists $aw] [same_wins [list [xof $C 1]] [list [list $mid $bx2]]] [same_wins [list [yof $C 1]] [list [yof $B 1]]] [lindex [model] 1] [depth]] \
    [list [lindex $B 1] 0 1 1 [list $mid $bx2 {} {}] {2 0}]
  set k [keyu]
  check "AX11 ...u: the box state again, and no range in the model" [list $k [same_wins [wins] $B] [model]] [list ok 1 [allauto]]
  set k [keyU]
  set r [realrun 1.0 2.0]
  check "AX11 ...U gives it again, and the next run (the same sweep, signals twice as high) is shown in the same X window" \
    [list $k $r [same_wins [list [xof [wins] 1]] [list [list $mid $bx2]]] [lindex [model] 1]] [list ok 1 1 [list $mid $bx2 {} {}]]
  # an automatic axis nobody zoomed: its fields are blank, and an end typed
  # alone keeps the other end as the strip shows it (wviewer::axes_one_end)
  fresh
  set aw [axes 0 {x1 0.3}]
  check "AX11b on a strip nobody zoomed (four blank fields) X min 0.3 typed alone: the strip shows X from 0.3 to the end it showed (1), its Y as it was; the model holds that one end and the other stays automatic; one step" \
    [list $::ax_loaded [same_wins [list [lindex [wins] 0]] [list {0.3 1.0 1.0 2.0}]] [lindex [model] 0] [depth]] \
    [list {{} {} {} {}} 1 {0.3 {} {} {}} {1 0}]
  set aw [axes 0 {} open]
  check "AX11b ...opened again the dialog reads what the strip shows, 0.3 and 1; OK with nothing changed is no step" \
    [list [same_wins [list [lrange $::ax_loaded 0 1]] [list {0.3 1.0}]] [lrange $::ax_loaded 2 3] [axes_end $aw ok] [depth]] \
    [list 1 {{} {}} 1 {1 0}]
  set k [keyu]
  check "AX11b ...u: the whole wave, automatic" [list $k [same_wins [wins] [allfit 1.0 1.0]] [model]] [list ok 1 [allauto]]

  fresh
  axes 0 {x1 0.2 x2 0.8}
  set aw [axes 0 {x1 {}}]
  check "AX12 a strip with an X range of 0.2 to 0.8; the dialog shows it; X min EMPTIED, OK: that end is automatic, as before (the model holds a blank and 0.8, and the strip is fitted: the whole sweep), and it is one step" \
    [list $::ax_loaded [lindex [model] 0] [same_wins [list [xof [wins] 0]] [list {0 1.0}]] [depth]] \
    [list {0.2 0.8 {} {}} {{} 0.8 {} {}} 1 {2 0}]
  set k [keyu]
  check "AX12 ...u: the range 0.2 to 0.8 again" [list $k [lindex [model] 0] [same_wins [list [xof [wins] 0]] [list {0.2 0.8}]]] [list ok {0.2 0.8 {} {}} 1]

  # ==========================================================================
  # the dialog is not modal: a zoom made while it is up
  # ==========================================================================
  fresh
  set aw [axes 0 {} open]
  lassign [inpix 1] px py
  wheel cs up $px $py
  set W [wins]
  set mW [model]
  set dW [depth]
  axes_type $aw {y1 1.2 y2 1.6}
  axes_end $aw ok
  check_true "AX13 fixture: with the dialog up (its X fields blank), a Ctrl+Shift wheel step zoomed the X of both strips, which the viewer wrote into the model" \
    [expr {[lindex $mW 0 0] ne {} && ![same_wins [list [xof $W 0]] [list {0 1.0}]]}]
  check "AX13 ...then a Y range typed in that dialog and OK: the X fields nobody typed in say nothing. Strip 0 keeps the X of the wheel step on screen and in the model, takes the Y range, and the strip beside it is untouched; one step more" \
    [list [same_wins [list [xof [wins] 0]] [list [xof $W 0]]] [lrange [lindex [model] 0] 0 1] [lrange [lindex [model] 0] 2 3] \
          [same_wins [list [lindex [wins] 1]] [list [lindex $W 1]]] [lindex [model] 1] [depth]] \
    [list 1 [lrange [lindex $mW 0] 0 1] {1.2 1.6} 1 [lindex $mW 1] [list [expr {[lindex $dW 0] + 1}] 0]]
  set k [keyu]
  check "AX13 ...u takes back the Y range alone: the view and the model of the wheel step" \
    [list $k [same_wins [wins] $W] [model]] [list ok 1 $mW]

  # ==========================================================================
  # a Log tick alone; a strip whose range the model holds (a saved state)
  # ==========================================================================
  fresh
  set B [b3box 1]
  set aw [axes 0 {logy 1}]
  check "AX14 inside a box zoom, Log Y ticked for strip 0 and nothing typed, OK: the tick is in the model, the strip keeps the X of the box, one step" \
    [list [winfo exists $aw] [logs] [same_wins [list [xof [wins] 0]] [list [xof $B 0]]] [model] [depth]] \
    [list 0 {{0 1} {0 0}} 1 [allauto] {2 0}]
  set aw [axes 0 {} open]
  set tick [pcall {set ::wviewer::axl($tok,y)}]
  axes_end $aw ok
  check "AX14 ...the dialog opened on that log axis shows the tick, and OK with nothing changed is no step" \
    [list $tick [winfo exists $aw] [depth] [logs]] [list 1 0 {2 0} {{0 1} {0 0}}]
  set k [keyu]
  check "AX14 ...u: the tick is gone and every strip shows the box state" [list $k [logs] [same_wins [wins] $B]] [list ok {{0 0} {0 0}} 1]

  fresh
  stage 0
  wviewer::clear_history $tok
  set m0 [model]
  set B [b3box 1]
  set aw [axes 0 {y2 3}]
  check "AX15 two strips whose ranges the model holds (as a saved state gives them: X 0 to 1, Y 0.1 to 2.6), a box zoom, then Y max 3 typed for strip 0: the dialog showed the X of the box and the stored Y; the strip keeps the X of the box on screen and its stored X in the model, and takes the new Y max" \
    [list $::ax_loaded [same_wins [list [xof [wins] 0]] [list [xof $B 0]]] [lindex [model] 0] [same_wins [list [yof [wins] 0]] [list {0.1 3}]] [depth]] \
    [list [list {*}[xof $B 0] 0.1 2.6] 1 {0 1.0 0.1 3} 1 {2 0}]
  set k [keyu]
  check "AX15 ...u: the box state and the stored ranges; u again: the stored windows" \
    [list $k [same_wins [wins] $B] [model] [keyu] [same_wins [wins] [lrepeat 2 {0 1.0 0.1 2.6}]] [model]] [list ok 1 $m0 ok 1 $m0]

  # ==========================================================================
  # the dialog reads what the strip shows (the close pass, the reader's E8)
  # ==========================================================================
  # a strip whose range the model holds, zoomed by a box: the model says
  # X 0 to 1 and Y 0.1 to 2.6, the strip shows the box
  fresh
  stage 0
  wviewer::clear_history $tok
  set m0 [model]
  set B [b3box 1]
  set d0 [depth]
  set ::a_log {}
  set aw [axes 1 {}]
  check "AX25 (E8) a strip with a stored range inside a box: the dialog reads the box on both axes, not the stored numbers; OK with nothing typed is no step and moves nothing" \
    [list [same_wins [list $::ax_loaded] [list [lindex $B 1]]] [winfo exists $aw] [depth] [zlines] [same_wins [wins] $B] [model]] \
    [list 1 0 $d0 {} 1 $m0]
  set y2 [lindex $B 1 3]
  set aw [axes 1 [list y2 [format %.10f $y2]]]
  check "AX25 (E8b) ...Y max retyped as the dialog reads it, in another spelling: no step, nothing moved" \
    [list [winfo exists $aw] [depth] [zlines] [same_wins [wins] $B] [model]] [list 0 $d0 {} 1 $m0]
  lassign [xof $B 1] bx1 bx2
  set mid [format %.4f [expr {$bx1 + 0.25 * ($bx2 - $bx1)}]]
  set aw [axes 1 [list x1 $mid]]
  check "AX25 (E8c) ...X min alone typed there: the strip shows X from that value to THE END IT SHOWED (the other end does not jump to the stored 1.0), its Y is as the box left it, the model holds what the two X fields say, one step" \
    [list [winfo exists $aw] [same_wins [list [xof [wins] 1]] [list [list $mid $bx2]]] [same_wins [list [yof [wins] 1]] [list [yof $B 1]]] \
          [lrange [lindex [model] 1] 0 1] [lrange [lindex [model] 1] 2 3] [same_wins [list [lindex [wins] 0]] [list [lindex $B 0]]] [depth]] \
    [list 0 1 1 [list $mid $bx2] {0.1 2.6} 1 [list [expr {[lindex $d0 0] + 1}] 0]]
  set k [keyu]
  check "AX25 ...u: exactly the windows before, the box over the stored range, and the stored range in the model; U: the change again" \
    [list $k [same_wins [wins] $B] [model] [keyU] [same_wins [list [xof [wins] 1]] [list [list $mid $bx2]]]] [list ok 1 $m0 ok 1]
  keyu
  # the stored numbers typed over the box: the strip goes to them
  set aw [axes 1 {x1 0 x2 1}]
  check "AX26 the same strip inside the box, the stored X limits (0 and 1) typed into the fields that read the box: the strip shows 0 to 1 (before the close pass OK did nothing here), the model is as it was, one step; u: the box again" \
    [list [winfo exists $aw] [same_wins [list [xof [wins] 1]] [list {0 1.0}]] [same_wins [list [yof [wins] 1]] [list [yof $B 1]]] [model] \
          [depth] [keyu] [same_wins [wins] $B]] \
    [list 0 1 1 $m0 [list [expr {[lindex $d0 0] + 1}] 0] ok 1]
  # an automatic strip inside a box: both X fields emptied make X automatic
  fresh
  set B [b3box 1]
  set ::a_log {}
  set aw [axes 0 {x1 {} x2 {}}]
  check "AX27 an automatic strip inside a box (the X fields read the box): both X fields emptied, OK: X of that strip is automatic again and shows the whole sweep, its Y as it was, the strip beside it keeps the box; one step, and the line names the axis" \
    [list [winfo exists $aw] [same_wins [list [lindex [wins] 0]] [list {0 1.0 1.0 2.0}]] [same_wins [list [lindex [wins] 1]] [list [lindex $B 1]]] [model] [depth] [zlines]] \
    [list 0 1 1 [allauto] {2 0} [list [list wviewer::axes_apply $tok 0 {x1 {} x2 {}}]]]
  set k [keyu]
  check "AX27 ...u: the box on both strips again" [list $k [same_wins [wins] $B] [depth]] {ok 1 {1 1}}

  # ==========================================================================
  # ONE field emptied where the dialog reads two numbers (the third pass, S1)
  # ==========================================================================
  # `kind` sets the strips up, strip `gi`'s field `en` is emptied. Answers what
  # a designer sees: after OK, after u, after U, and the dialog opened again
  proc emptied {kind gi en} {
    fresh
    switch -exact -- $kind {
      auto  { }
      state { stage 0 ; wviewer::clear_history $::tok }
      wheel { lassign [inpix 1] px py ; wheel cs up $px $py }
      alone { axes $gi {x1 0.3} }
    }
    if {$kind ne {alone}} { b3box 1 }
    set B [wins] ; set mB [model] ; set dB [depth]
    set other [expr {$en eq {x1} ? {x2} : {x1}}]
    set aw [axes $gi [list $en {}]]
    set had [lrange $::ax_loaded 0 1]
    set keepv [lindex $had [expr {$en eq {x1} ? 1 : 0}]]
    set C [wins] ; set mC [model]
    set o {}
    # after OK: the dialog is gone, that strip's X is the whole sweep, its Y
    # and the strip beside it are as they were, one step
    lappend o [winfo exists $aw] [same_wins [list [xof $C $gi]] [list {0 1.0}]] \
      [same_wins [list [yof $C $gi]] [list [yof $B $gi]]] \
      [same_wins [list [lindex $C [expr {1 - $gi}]]] [list [lindex $B [expr {1 - $gi}]]]] \
      [expr {[lindex [depth] 0] - [lindex $dB 0]}]
    # the model: the emptied end automatic, the other end what its field said
    set mx [lrange [lindex $mC $gi] 0 1]
    lappend o [expr {[lindex $mx [expr {$en eq {x1} ? 0 : 1}]] eq {}}] \
      [pcall {wviewer::end_same [lindex $mx [expr {$en eq {x1} ? 1 : 0}]] $keepv}]
    # the dialog opened again: a blank for the emptied end, the other end's number
    set aw [axes $gi {} open]
    set re [lrange $::ax_loaded 0 1]
    axes_end $aw cancel
    lappend o [expr {[lindex $re [expr {$en eq {x1} ? 0 : 1}]] eq {}}] \
      [pcall {wviewer::end_same [lindex $re [expr {$en eq {x1} ? 1 : 0}]] $keepv}]
    # u: exactly what was there, screen and model; U: the change again
    lappend o [keyu] [same_wins [wins] $B] [expr {[model] eq $mB}] [keyU] [same_wins [wins] $C] [expr {[model] eq $mC}]
    return $o
  }
  set all {0 1 1 1 1 1 1 1 1 ok 1 1 ok 1 1}
  check "AX30 an automatic strip inside a box (its X fields read the box), X min EMPTIED, OK: that end is automatic and the strip MOVES (the axis is fitted: the whole sweep; before this pass it stayed where it was), its Y and the strip beside it as they were, one step; the model holds a blank and what the other field said; the dialog opened again reads a blank and that number; u puts back the box and the model, U gives the change again" \
    [emptied auto 0 x1] $all
  check "AX30 ...the same with X max emptied" [emptied auto 0 x2] $all
  check "AX31 a strip whose range the model holds (as a saved state gives it) inside a box, X min emptied: the same" \
    [emptied state 1 x1] $all
  check "AX32 a strip whose X a wheel step wrote into the model, with a box over it, X max emptied: the same" \
    [emptied wheel 0 x2] $all
  check "AX33 no box: X min 0.3 typed alone (the strip shows 0.3 to 1 and the dialog reads both), then X min emptied again: the whole sweep is back, one step, u returns to 0.3 to 1 and U to the whole sweep" \
    [emptied alone 0 x1] $all

  # ==========================================================================
  # a logarithmic axis counts powers of ten: a suffix is refused there
  # ==========================================================================
  fresh
  axes 0 {logy 1}
  set w0 [wins]
  set m0 [model]
  set d0 [depth]
  set ::a_log {}
  set got {}
  foreach {tag fields} {both {y1 1k y2 1meg} one {y2 1k} milli {y1 100m y2 0.3}} {
    set aw [axes 0 $fields]
    lappend got $tag [list [winfo exists $aw] [depth] [zlines] [model] [same_wins [wins] $w0] \
      [string match {Y m??: '*' carries a suffix, and this axis is logarithmic: its limits are powers of ten. Type the power as a plain number (3 for 1k, 6 for 1meg), or leave the field blank for an automatic axis.} [axes_msg $aw]]]
    pcall {wviewer::axes_cancel $tok}
    update
  }
  set none [list 1 $d0 {} $m0 1 1]
  check "AX28 a strip with Log Y ticked (its Y fields count powers of ten): 1k and 1meg, 1k alone, 100m typed there, OK: each time the dialog STAYS UP, nothing is written, no step, and the sentence says the limits of a logarithmic axis are powers of ten and gives the example" \
    $got [list both $none one $none milli $none]
  set aw [axes 0 {y1 0 y2 0.5}]
  check "AX28 ...plain numbers there are read as before: 0 and 0.5 are taken as powers of ten, one step" \
    [list [winfo exists $aw] [lindex [model] 0] [same_wins [list [yof [wins] 0]] [list {0 0.5}]] [depth]] \
    [list 0 {{} {} 0 0.5} 1 [list [expr {[lindex $d0 0] + 1}] 0]]
  set ::a_said {}
  set w1 [wins] ; set m1 [model] ; set d1 [depth]
  set got {}
  foreach cmd {
    {wviewer::apply_range $tok 0 {} {} 1k 1meg}
    {wviewer::zoom_to $tok {0 {y1 1k y2 1meg}}}
    {wviewer::axes_apply $tok 0 {y1 1k}}
  } { lappend got [pcall $cmd] }
  check "AX28 ...the typed doors refuse a suffix on that axis too (wviewer::apply_range, wviewer::zoom_to, wviewer::axes_apply): 0 each, nothing written, no step, and ONE sentence in the three of them (wviewer::log_why), each door's name and the strip in front" \
    [list $got $::a_said [same_wins [wins] $w1] [model] [depth]] \
    [list {0 0 0} [list \
      "wviewer::apply_range: y1 '1k' carries a suffix, and that axis is logarithmic: its ends are powers of ten; give the power as a plain number (3 for 1k, 6 for 1meg). Nothing was changed." \
      "wviewer::zoom_to: strip 0: y1 '1k' carries a suffix, and that axis is logarithmic: its ends are powers of ten; give the power as a plain number (3 for 1k, 6 for 1meg). Nothing was changed." \
      "wviewer::axes_apply: y1 '1k' carries a suffix, and that axis is logarithmic: its ends are powers of ten; give the power as a plain number (3 for 1k, 6 for 1meg). Nothing was changed."] 1 $m1 $d1]
  set aw [axes 0 {x1 250m x2 750m}]
  check "AX28 ...the X axis of that strip is linear: a suffix is taken there as on any linear axis" \
    [list [winfo exists $aw] [lrange [lindex [model] 0] 0 1]] {0 {250e-3 750e-3}}
  fresh
  set aw [axes 0 {logy 1 y1 1k y2 1meg}]
  check "AX28 ...Log Y ticked and a suffix typed in the same dialog: refused as on an axis that is logarithmic already, and the tick is not written" \
    [list [winfo exists $aw] [logs] [model] [depth] [string match {Y min: '1k' carries a suffix, and this axis is logarithmic*} [axes_msg $aw]]] \
    [list 1 {{0 0} {0 0}} [allauto] {0 0} 1]
  pcall {wviewer::axes_cancel $tok}
  update

  # ==========================================================================
  # OK among the other steps: a wheel step after it, Fit after it, two OKs
  # ==========================================================================
  fresh
  axes 0 {x1 0.2 x2 0.8}
  set C [wins]
  set mC [model]
  lassign [inpix 1] px py
  wheel cs up $px $py
  set k [keyu]
  check "AX22 an X range typed for strip 0, then a Ctrl+Shift wheel step (the X of both strips), then u: the wheel step alone is taken back. Strip 0 shows the typed range again and holds it, the strip beside it the whole sweep" \
    [list $k [same_wins [wins] $C] [model] [depth]] [list ok 1 $mC {1 1}]
  set k [keyu]
  check "AX22 ...u again: the typed range is gone and both strips are automatic and whole" \
    [list $k [same_wins [wins] [allfit 1.0 1.0]] [model] [depth]] [list ok 1 [allauto] {0 2}]

  fresh
  set B [b3box 1]
  axes 0 {y1 1.2 y2 1.6}
  set C [wins]
  set mC [model]
  pcall {wviewer::fit $tok}
  update
  ctx
  check "AX23 a box, a Y range typed for strip 0, then View > Fit: the whole wave and no range in the model (Fit replaces a range, as it did)" \
    [list [same_wins [wins] [allfit 1.0 1.0]] [model] [depth]] [list 1 [allauto] {3 0}]
  set k1 [keyu] ; set w1 [wins] ; set m1 [model]
  set k2 [keyu] ; set w2 [wins] ; set m2 [model]
  set k3 [keyu]
  check "AX23 ...three u walk back one step at a time: the view after OK (the Y range and the box), the box alone, the whole wave" \
    [list $k1 [same_wins $w1 $C] $m1 $k2 [same_wins $w2 $B] $m2 $k3 [same_wins [wins] [allfit 1.0 1.0]] [depth]] \
    [list ok 1 $mC ok 1 [allauto] ok 1 {0 3}]

  fresh
  axes 0 {y1 1.2 y2 1.6}
  set C1 [wins]
  axes 0 {x1 0.2 x2 0.8}
  check "AX24 two OKs on one strip, a Y range and then an X range: the second leaves the Y range of the first as it is (the dialog showed it, and its fields were not touched), and each is a step" \
    [list $::ax_loaded [lindex [model] 0] [same_wins [list [lindex [wins] 0]] [list {0.2 0.8 1.2 1.6}]] [depth]] \
    [list {{} {} 1.2 1.6} {0.2 0.8 1.2 1.6} 1 {2 0}]
  set k [keyu]
  check "AX24 ...u takes back the X range alone" [list $k [same_wins [wins] $C1] [lindex [model] 0]] [list ok 1 {{} {} 1.2 1.6}]

  # ==========================================================================
  # Shared X Axis on: an X range typed for the first strip is the subwindow's
  # ==========================================================================
  fresh
  set ::wviewer::sharedx($tok) 1
  pcall {wviewer::sharedx_toggle $tok}
  update
  set B [b3box 1]
  set aw [axes 0 {x1 0.1 x2 0.9}]
  set C [wins]
  check "AX21 with Shared X Axis on and both strips inside a box zoom, an X range (0.1 to 0.9) typed for the first strip: BOTH strips show it, as they always did under Shared X" \
    [list [winfo exists $aw] [same_wins [list [xof $C 0]] [list {0.1 0.9}]] [same_wins [list [xof $C 1]] [list {0.1 0.9}]] [lindex [model] 0]] \
    [list 0 1 1 {0.1 0.9 {} {}}]
  set k [keyu]
  check "AX21 ...u: both strips show the box again" [list $k [same_wins [wins] $B] [lindex [model] 0]] [list ok 1 {{} {} {} {}}]
  lassign [xof $B 0] bx1 bx2
  set mid [format %.4f [expr {$bx1 + 0.25 * ($bx2 - $bx1)}]]
  set aw [axes 0 [list x1 $mid]]
  check "AX21 ...X min alone typed for the first strip (a value inside the box): both strips show X from that value to the end they showed, lined up" \
    [list [same_wins [list [xof [wins] 0]] [list [list $mid $bx2]]] [same_wins [list [xof [wins] 1]] [list [list $mid $bx2]]] [lindex [model] 0]] \
    [list 1 1 [list $mid $bx2 {} {}]]
  set k [keyu]
  check "AX21 ...u: both strips show the box again" [list $k [same_wins [wins] $B]] {ok 1}
  set ::wviewer::sharedx($tok) 0
  pcall {wviewer::sharedx_toggle $tok}
  update
  # the strips that follow the first keep their automatic Y as shown, like it
  fresh
  set ::wviewer::sharedx($tok) 1
  pcall {wviewer::sharedx_toggle $tok}
  update
  set aw [axes 0 {x1 0.25 x2 0.75}]
  check "AX29 with Shared X Axis on and nobody zoomed, an X range typed for the first strip: both strips show it, and BOTH keep the Y they showed (1 to 2): the strip that follows is not fitted again over the new X where the first is not" \
    [list [same_wins [wins] [lrepeat 2 {0.25 0.75 1.0 2.0}]] [model] [depth]] [list 1 {{0.25 0.75 {} {}} {{} {} {} {}}} {1 0}]
  set r [realrun 1.0 2.0]
  check_true "AX29 ...the next run, signals twice as high: both strips keep the X and have their automatic Y fitted to the new wave" \
    [expr {$r == 1 && [same_wins [list [xof [wins] 0] [xof [wins] 1]] [lrepeat 2 {0.25 0.75}]]
           && [lindex [wins] 0 2] >= 2.0 && [lindex [wins] 1 2] >= 2.0 && [lindex [wins] 0 3] <= 4.0 && [lindex [wins] 1 3] <= 4.0}]
  set ::wviewer::sharedx($tok) 0
  pcall {wviewer::sharedx_toggle $tok}
  update

  # ==========================================================================
  # the scripted doors
  # ==========================================================================
  fresh
  set r [pcall {wviewer::apply_range $tok 0 250m 750m {} {}}]
  update
  check "AX16 wviewer::apply_range typed with suffixes (250m 750m): taken, strip 0 shows X 0.25 to 0.75 and the model holds 250e-3 and 750e-3" \
    [list $r [same_wins [list [xof [wins] 0]] [list {0.25 0.75}]] [lrange [lindex [model] 0] 0 1]] {1 1 {250e-3 750e-3}}
  set ::a_said {}
  set r [pcall {wviewer::apply_range $tok 0 {} {} 1M 2}]
  update
  check "AX16 wviewer::apply_range with 1M: taken as a thousandth, and one line says so and names 1meg" \
    [list $r [lrange [lindex [model] 0] 2 3] [llength $::a_said] [string match {*'1M' was read as 1e-3: a capital M is milli*Type 1meg for a million.} [lindex $::a_said 0]]] \
    {1 {1e-3 2} 1 1}
  set ::a_log {}
  set d0 [depth]
  set r [pcall {wviewer::zoom_to $tok {1 {x1 100m x2 900m}}}]
  update
  set zl [zlines]
  check "AX16 wviewer::zoom_to typed with suffixes ({1 {x1 100m x2 900m}}): taken, strip 1 shows X 0.1 to 0.9, one step, and the line it writes holds numbers the command reads again with no table" \
    [list $r [same_wins [list [xof [wins] 1]] [list {0.1 0.9}]] [expr {[lindex [depth] 0] - [lindex $d0 0]}] [llength $zl] \
          [pcall {wviewer::zoom_wins_ok [lindex $zl 0 2] 2}]] {1 1 1 1 1}
  set w1 [wins]
  pcall {wviewer::undo $tok}
  update
  set r [pcall {{*}[lindex $zl 0]}]
  update
  check "AX16 ...u, and the line given again: the same windows" [list $r [same_wins [wins] $w1]] {1 1}
  set ::a_said {}
  set w1 [wins]
  set m1 [model]
  set d1 [depth]
  set got {}
  foreach cmd {
    {wviewer::apply_range $tok 0 inf 1 {} {}}
    {wviewer::apply_range $tok 0 0 1e400u {} {}}
    {wviewer::apply_range $tok 0 0 2V {} {}}
    {wviewer::zoom_to $tok {0 {x1 0 x2 1e400}}}
    {wviewer::zoom_to $tok {0 {x1 0 x2 2V}}}
    {wviewer::zoom_to $tok {0 {x1 { 250m} x2 750m}}}
    {wviewer::axes_apply $tok 0 {x1 0 x2 inf}}
    {wviewer::axes_apply $tok 0 {x1 0 x2 2V}}
  } { lappend got [pcall $cmd] }
  check "AX17 the refusal at the viewer's typed doors is as it was: inf, a value that overflows with a suffix, a unit with no suffix and a blank in a value are refused by wviewer::apply_range, wviewer::zoom_to and wviewer::axes_apply, each with one sentence, nothing written, no step" \
    [list $got [llength $::a_said] [same_wins [wins] $w1] [model] [depth]] [list {0 0 0 0 0 0 0 0} 8 1 $m1 $d1]

  # ==========================================================================
  # the lines of a session, run again
  # ==========================================================================
  fresh
  set B [b3box 1]
  axes 0 {y1 1.2 y2 1.6}
  axes 1 {x1 250m x2 750m logy 1}
  keyu
  set S [list [wins] [model] [logs] [depth]]
  set lines [zlines]
  fresh
  foreach l $lines { pcall $l ; update }
  ctx
  check "AX18 a session (a box, Axes OK with a Y range on strip 0, Axes OK with an X range and Log Y on strip 1, u): its lines are one per step, and run again from the same start they end on the same windows, the same model and the same undo depth" \
    [list [lmap l $lines { lindex $l 0 }] [same_wins [wins] [lindex $S 0]] [model] [logs] [depth]] \
    [list {wviewer::zoom_to wviewer::axes_apply wviewer::axes_apply wviewer::undo} 1 [lindex $S 1] [lindex $S 2] [lindex $S 3]]

  # ==========================================================================
  # a tab that is not on screen; two viewer windows
  # ==========================================================================
  fresh
  set tab1 [pcall {wviewer::tab_id $tok}]
  set B [b3box 1]
  axes 0 {y1 1.2 y2 1.6}
  set C [wins]
  set mC [model]
  set dC [depth]
  set tab2 [pcall {wviewer::new_tab $tok}]
  update
  set aw [axes 0 {} open]
  pcall {wviewer::select_tab $tab1 $tok}
  update
  ctx
  check "AX19 a second tab made and left again while Graph > Axes... is open there: the dialog is closed with the tab, and the first tab comes back as it was left: the Y range typed for strip 0, the X of the box on both strips" \
    [list [winfo exists $aw] [same_wins [wins] $C] [model]] [list 0 1 $mC]
  set k [keyu]
  check_true "AX19 ...u there takes back a step of the window and leaves no range the dialog did not type: strip 0 of this tab still shows the X of the box" \
    [expr {$k eq {ok} && [same_wins [list [xof [wins] 0]] [list [xof $B 0]]]}]

  # a second viewer window: the dialog and its step are the window's own
  fresh
  set B [b3box 1]
  set st2 [ase::state_load $statefile]
  dict set st2 rundir [file join $scratch run2]
  set sstate2 [file join $scratch session2.state]
  ase::state_save $sstate2 $st2
  set tok2 [ase::session_key sky130_tests test_nfet_final a1927_second]
  ase::session_open $tok2 $sstate2
  set opened2 [pcall {wviewer::open $tok2}]
  set vtop2 [wviewer::window_for $tok2]
  set ok2 [viewer_ready $vtop2]
  pcall {wviewer::attach_raw $tok2 $::arawf dc}
  pcall {wviewer::set_plot_mode single $tok2}
  pcall {wviewer::plot_signals $tok2 {b1}}
  update
  pcall {wviewer::clear_history $tok2}
  proc wins2 {} {
    catch {xschem new_schematic switch $::vtop2.drw}
    set row {}
    foreach t {x1 x2 y1 y2} { lappend row [xschem getprop rect 2 0 $t] }
    return $row
  }
  set w2 [wins2]
  set m2 [dict get [wviewer::layout_for $tok2] graphs]
  ctx
  set aw [axes 0 {y1 1.2 y2 1.6}]
  set C [wins]
  check "AX20 with a second viewer window open, Axes OK in the first: the first takes the range and one step; the second window's strip, model and undo depth are untouched" \
    [list [list $opened2 $ok2] [same_wins [list [yof $C 0]] [list {1.2 1.6}]] [depth] \
          [same_wins [list [wins2]] [list $w2]] [expr {[dict get [wviewer::layout_for $tok2] graphs] eq $m2}] [wviewer::history_depth $tok2]] \
    [list {1 1} 1 {2 0} 1 1 {0 0}]
  set aw2 [pcall {wviewer::axes_dialog $tok2}]
  update
  $aw2.x1 insert 0 100m ; $aw2.x2 insert 0 900m
  $aw2.btns.proceed invoke
  update
  ctx
  check "AX20 ...and Axes OK in the second window (100m to 900m): its own strip and its own step; the first window is as it was" \
    [list [winfo exists $aw2] [same_wins [list [lrange [wins2] 0 1]] [list {0.1 0.9}]] [wviewer::history_depth $tok2] [ctx] [same_wins [wins] $C] [depth]] \
    [list 0 1 {1 0} 1 1 {2 0}]
  pcall {wviewer::close $tok2}
  update
  ctx

  trace remove execution wviewer::log_action enter a_logspy
  trace remove execution wviewer::echo enter a_sayspy
  check "AZ1 no error was left for Tk's background handler while the dialog was driven" $::a_bg {}
  interp bgerror {} $a_oldbg
  pcall {wviewer::close $tok}
  update
} else {
  puts "skip: AV* AX* AZ1 -- no display: the rows drive the real viewer's Axes dialog (run_suites.sh test_wave_axes_dialog_1927 without --nogui)"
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
