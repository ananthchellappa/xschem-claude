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
# ISSUE 1930 (the fourth round, the user's answers of the afternoon of
# 2026-12-06) changed two rules these rows stated and added rows of its own:
#   LG  both arms: a logarithmic axis takes and shows the VALUES (the stored
#       number stays the power of ten): wviewer::log_pow, log_val, log_read,
#       the marked form `10^<power>` of the log's lines, what axes_judge makes
#       of a Log tick that changes, and (with the recorders) Shared X.
#   LX  display: the dialog and the typed doors on a logarithmic axis.
#   SX  display: Shared X Axis on, X typed for a strip that is not the first.
# Brought along: AJ6 and AX28 (they stated "a suffix is refused on a
# logarithmic axis, its ends are powers of ten"; AX28's place is taken by
# LX1 to LX11), the third leg of AJ1 (an end the change does not name goes
# into the new unit with a Log tick) and the model leg of AX29 (under Shared
# X the range is written into every strip of the subwindow).
#
# ISSUE 1942 (the fifth round, the user's answer of the late evening of
# 2026-12-06: "Eight figures in the field") changed what two rows stated,
# brought along: LG3 (inside a zoom a field of a logarithmic axis read the
# value with all its figures) and the tolerance of LX4. Its own rows are in
# test_wave_split_keeps_axis_kind_1942.
#
# AN, AJ, AD and LG rows run on both arms; AX, LX and SX rows need a display.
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

# THIS FILE'S PLAIN NUMBERS ARE VALUES. A plain number given for a logarithmic
# axis by a command that is read from a file is a POWER OF TEN (the close pass
# of issue 1930: a session log or a script of any age replays as it was
# written), and this suite is a file. Its rows state what a user gets who TYPES
# the command, so it says so once, as any file may. The rows about the other
# meaning (LG2, LX13, LX16) set the switch back, source a file of their own,
# or clear the name of the file being read.
wviewer::log_plain_powers 0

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
          0 1 -3 0.25 1E5 inf nan infu 0x10 0x10u 0b1 1e 1eu --1 1,5u 1.u 1uu 1T 1K 1U
          010 010u 08 08u 09.5u 0.08u 00 -010 1e400 1e308k 1e400u}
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
# where the two still differ, by name (issue 1931 made the forms' reader read
# zeros in front as decimal and refuse a value that is not finite, as the
# viewer did; those spellings are in the list of AN4 now)
set strict {}
foreach v {{50 u} { 50u} {50u }} {
  set b [pcall {ase::si_parse $v $sufs}]
  lappend strict [list [rd $v] [expr {[lindex $b 0] eq {ok}}]]
}
check "AN5 the differences that remain, each named: a blank inside or around the value is taken by the forms' reader and refused by the viewer" \
  $strict [lrepeat 3 {bad 1}]
check "AN5 ...a whole part with zeros in front is decimal to both since issue 1931 (010u: ten micro, 08u: eight micro; the forms' reader made the first eight and raised an error on the second), and a value that is not finite is refused by both" \
  [list [rd 010u] [expr {abs([lindex [pcall {ase::si_parse 010u $sufs}] 1] - 10e-6) < 1e-17}] [rd 08u] [pcall {ase::si_parse 08u $sufs}] \
        [rd 1e400] [pcall {ase::si_parse 1e400 $sufs}]] \
  {{ok 10e-6} 1 {ok 8e-6} {ok 8e-6} bad {bad notfinite}}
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
check "AJ1 ...an end emptied is a change to an automatic end; a Log tick is a change of its own, and with it the end the change does not name goes into the unit of the new scale (issue 1930: the stored 0.2 becomes its power of ten)" \
  [list [jd $Gfix {x1 {}}] [jd $Gfix {logy 1}] [jd $Gfix {logx true x2 {}}]] [list {ok {x1 {}}} {ok {logy 1}} [list ok [list logx 1 x2 {} x1 [expr {log10(0.2)}]]]]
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

check "AJ6 axes_judge on an axis that is logarithmic, or becomes so in the same change (issue 1930): an end is the VALUE and what is stored is its power of ten: 1k and 1meg are 3 and 6, a plain 3 is 3 and not 1k, 1 is the power 0; a suffix on the linear axis beside it is the number; with the tick taken off in the same change the ends are plain values" \
  [list [jd {x1 {} x2 {} y1 {} y2 {} logx 1 logy 0} {x1 1k x2 1meg}] [jd {x1 {} x2 {} logx 1} {x1 3 x2 6}] \
        [jd $Gauto {logy 1 y1 1 y2 2k}] [jd {x1 {} x2 {} y1 {} y2 {} logx 1 logy 0} {y1 1m y2 2m}] \
        [jd {x1 {} x2 {} logx 1} {logx 0 x1 1k x2 1meg}]] \
  [list {ok {x1 3 x2 6}} [list ok [list x1 [expr {log10(3)}] x2 [expr {log10(6)}]]] [list ok [list logy 1 y1 0 y2 [expr {log10(2e3)}]]] {ok {y1 1e-3 y2 2e-3}} {ok {logx 0 x1 1e3 x2 1e6}}]
check "AJ6 ...a zero end there is refused, and the typed command says why and what to give in one sentence" \
  [list [jd {x1 {} x2 {} logx 1} {x1 0 x2 1k}] [pcall {wviewer::axes_why {bad logneg x1 0}}]] \
  [list {bad logneg x1 0} {x1 '0' cannot be an end of a logarithmic axis, which has no zero and no negative values; give a value above zero such as 1, 1k or 1meg}]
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

# ============================================================================
# LG* -- both arms: a logarithmic axis takes and shows the values (issue 1930)
# ============================================================================
check "LG1 log_pow: the stored number of a value on a logarithmic axis is its power of ten, a whole power written as one; zero, a negative number and text that is no plain number have none" \
  [lmap v {1 10 1e3 1000 1e6 2e3 0.5 1e-6 0 -1 1k inf {}} { pcall {wviewer::log_pow $v} }] \
  [list 0 1 3 3 6 [expr {log10(2e3)}] [expr {log10(0.5)}] -6 {} {} {} {} {}]
check "LG1 ...log_val: what a door shows for a stored power is the shortest number that reads back as that power to the last bit: 3 is 1e3, 6 is 1e6, 0 is 1, the power of 2k is 2e3, of 20 is 20, of a half 0.5; a power the engine zoomed to reads with all the figures that takes and reads back as itself; a power ten to which is no number has none" \
  [list [lmap p [list 3 6 0 [expr {log10(2e3)}] [expr {log10(20)}] [expr {log10(0.5)}] -6 05] { pcall {wviewer::log_val $p} }] \
        [lmap p {3.2516129 0.74869929 2.20106 -3.7 5.999999999 1.4988851} { expr {[pcall {wviewer::log_pow [wviewer::log_val $p]}] == $p} }] \
        [lmap p {400 -400 abc {}} { pcall {wviewer::log_val $p} }]] \
  {{1e3 1e6 1 2e3 20 0.5 1e-6 1e5} {1 1 1 1 1 1} {{} {} {} {}}}
proc lr {v} { pcall {wviewer::log_read $v $::sufs} }
check "LG2 log_read: an end typed for a logarithmic axis is the value: 1k is the power 3, 1meg 6, a plain 3 is 3 and not 1k, 1 the power 0; the marked form 10^<power> is the stored number itself; a capital M is marked as on a linear axis" \
  [lmap v {1k 1meg 3 1 10^3 10^3.2516129 10^-2 1M} { lr $v }] \
  [list {ok 3} {ok 6} [list ok [expr {log10(3)}]] {ok 0} {ok 3} {ok 3.2516129} {ok -2} {warn -3 caseM}]
check "LG2 ...zero and a negative number are refused as such (a logarithmic axis has neither), text that is no finite number as that" \
  [lmap v {0 0.0 -5 -1k 0u inf nan 1e400 2V {} 10^ 10^x 10^1k} { lr $v }] \
  {{bad logneg} {bad logneg} {bad logneg} {bad logneg} {bad logneg} {bad num} {bad num} {bad num} {bad num} {bad num} {bad num} {bad num} {bad num}}
check "LG2 ...a line of a log written before issue 1930 holds the power as a plain number: after wviewer::log_plain_powers 1 a plain number is the power again (the marked form and a suffix as ever), and 0 puts the rule back" \
  [list [pcall {wviewer::log_plain_powers 1}] [lr 3] [lr -1] [lr 0] [lr 1k] [lr 10^2] [pcall {wviewer::log_plain_powers 0}] [lr 3]] \
  [list 1 {ok 3} {ok -1} {ok 0} {ok 3} {ok 2} 0 [list ok [expr {log10(3)}]]]
# what a plain number means where nothing was said: in a file the power, by
# hand the value (the name of the file being read is cleared for that leg and
# put back)
set me1927 [info script]
unset -nocomplain ::wviewer::logplainf($me1927)
set in_file [list [pcall {wviewer::log_plain_powers}] [lr 3] [lr -1] [lr 1k] [lr 10^3]]
info script {}
set by_hand [list [pcall {wviewer::log_plain_powers}] [lr 3] [lr -1] [lr 1k] [lr 10^3]]
info script $me1927
wviewer::log_plain_powers 0
check "LG2 ...with nothing said, a plain number for a logarithmic axis is the POWER in a command read from a file (3 is 1 kHz, -1 is taken: a session log or a script written before issue 1930 means that) and the VALUE in one typed by hand (3 is 3 Hz, -1 is refused); 1k and 10^3 are the power 3 in both" \
  [list $in_file $by_hand [pcall {wviewer::log_plain_powers}]] \
  [list {1 {ok 3} {ok -1} {ok 3} {ok 3}} [list 0 [list ok [expr {log10(3)}]] {bad logneg} {ok 3} {ok 3}] 0]
set Glx {x1 3 x2 6 y1 {} y2 {} logx 1 logy 0}
check "LG3 axes_shown on a strip with Log X: the fields read the VALUES (a stored 3 to 6 reads 1e3 and 1e6) and the linear Y beside it as stored; inside a zoom the values of what the strip shows, in at most eight figures (issue 1942; before, all the figures it takes to read back as the same end: 3.16227766016838e4); a stored power ten to which is no number reads in the marked form; wviewer::axes_raw answers the stored numbers" \
  [list [sh $Glx [dict replace [srec 3 6 1 2] left {x1 3 x2 6 y1 1 y2 2}]] \
        [sh {x1 {} x2 {} y1 {} y2 {} logx 1 logy 0} [srec 2 4.5 1 2]] \
        [sh {x1 1000 x2 {} y1 0 y2 0.5 logx 1 logy 1} {}] \
        [pcall {wviewer::axes_raw $Glx {}}]] \
  {{x1 1e3 x2 1e6 y1 {} y2 {}} {x1 100 x2 3.1622777e4 y1 {} y2 {}} {x1 10^1000 x2 {} y1 1 y2 3.1622777} {x1 3 x2 6 y1 {} y2 {}}}
check "LG4 axes_judge on a logarithmic axis: a zero or a negative end is refused as such, with the key and the text as typed; an end that is the stored number already is no change, given as the value or in the marked form; equal ends are said as values; ends the larger first are put in order" \
  [list [jd $Glx {x1 0}] [jd $Glx {x2 -3}] [jd $Glx {x1 1k x2 1meg}] [jd $Glx {x1 10^3 x2 1e6}] [jd $Glx {x1 1meg}] [jd $Glx {x1 2meg}]] \
  [list {bad logneg x1 0} {bad logneg x2 -3} {ok {}} {ok {}} {bad same x1 1e6 x2 1e6} [list ok [list x1 6 x2 [expr {log10(2e6)}]]]]
check "LG4 ...a Log tick that changes takes the ends the change does not name into the new unit: a stored 10 to 500e3 becomes the powers 1 and log10(500e3) under Log X, the powers 3 and 6 become 1e3 and 1e6 with the tick off, a stored 0 has no place on a logarithmic axis and becomes automatic; an end named with the tick is a value in the unit AFTER it (the reader's note T2: Log X ticked and X min emptied; zero with the tick taken off is a limit)" \
  [list [jd {x1 10 x2 500e3 logx 0} {logx 1}] [jd $Glx {logx 0}] [jd {x1 0 x2 500e3 logx 0} {logx 1}] \
        [jd {x1 100 x2 500e3 logx 0} {x1 {} x2 500e3 logx 1}] [jd {x1 {} x2 {} logx 0} {logx 1 x1 1k x2 1meg}] [jd $Glx {logx 0 x1 0 x2 1k}]] \
  [list [list ok [list logx 1 x1 1 x2 [expr {log10(500e3)}]]] {ok {logx 0 x1 1e3 x2 1e6}} [list ok [list logx 1 x1 {} x2 [expr {log10(500e3)}]]] \
        [list ok [list x1 {} x2 [expr {log10(500e3)}] logx 1]] {ok {logx 1 x1 3 x2 6}} {ok {logx 0 x1 0 x2 1e3}}]
set zgs [list $Glx {x1 {} x2 {} y1 {} y2 {} logx 0 logy 1}]
check "LG5 the windows of a typed zoom (zoom_wins_log): the ends of a logarithmic axis are read as values and replaced by their powers, a linear axis is left as typed; a zero end is refused in one sentence that names the strip; what is not well formed is handed on as it came; two ends that are one value are said as that value" \
  [list [pcall {wviewer::zoom_wins_log {0 {x1 1k x2 1meg y1 2 y2 3} 1 {x1 5k x2 50k y1 1 y2 100}} $zgs $::sufs}] \
        [pcall {wviewer::zoom_wins_log {0 {x1 0 x2 1k}} $zgs $::sufs}] \
        [pcall {wviewer::zoom_wins_log {0 {x1 abc x2 1k} 7 {x1 1 x2 2} junk} $zgs $::sufs}] \
        [pcall {wviewer::zoom_wins_log {0 {x1 1k x2 1e3}} $zgs $::sufs}]] \
  [list {ok {0 {x1 3 x2 6 y1 2 y2 3} 1 {x1 5k x2 50k y1 0 y2 2}}} \
        {bad {strip 0: x1 '0' cannot be an end of a logarithmic axis, which has no zero and no negative values; give a value above zero such as 1, 1k or 1meg}} \
        {ok {0 {x1 abc x2 1k} 7 {x1 1 x2 2} junk}} \
        {bad {strip 0: x1 and x2 are the same number (1e3), a window of no width; give two ends that differ}}]
set zw {0 {x1 3.25 x2 4.5 y1 1 y2 2} 1 {x1 0.1 x2 0.2 y1 0 y2 1}}
check "LG5 ...the line of a zoom names an end of a logarithmic axis in the marked form (zoom_wins_mark), which reads back as the same windows; with Shared X on a window named for one strip is given to the strips of its subwindow the command does not name an X for (zoom_wins_shared; strip 0 of this pair is logarithmic and strip 1 linear, so the window 0.1 to 0.3 named for strip 1 is the powers -1 and log10(0.3) on strip 0: issue 1930, after landing), with it off to none" \
  [list [pcall {wviewer::zoom_wins_mark $zw $zgs}] \
        [pcall {wviewer::zoom_wins_log [wviewer::zoom_wins_mark $zw $zgs] $zgs $::sufs}] \
        [pcall {wviewer::zoom_wins_shared {1 {x1 0.1 x2 0.3}} $zgs 1}] [pcall {wviewer::zoom_wins_shared {1 {x1 0.1 x2 0.3} 0 {y1 1 y2 2}} $zgs 1}] \
        [pcall {wviewer::zoom_wins_shared {1 {x1 0.1 x2 0.3} 0 {x1 0.5 x2 0.6}} $zgs 1}] [pcall {wviewer::zoom_wins_shared {1 {x1 0.1 x2 0.3}} $zgs 0}]] \
  [list {0 {x1 10^3.25 x2 10^4.5 y1 1 y2 2} 1 {x1 0.1 x2 0.2 y1 10^0 y2 10^1}} [list ok $zw] \
        [list 0 [list x1 -1 x2 [expr {log10(0.3)}]] 1 {x1 0.1 x2 0.3}] [list 0 [list y1 1 y2 2 x1 -1 x2 [expr {log10(0.3)}]] 1 {x1 0.1 x2 0.3}] \
        {0 {x1 0.5 x2 0.6} 1 {x1 0.1 x2 0.3}} {1 {x1 0.1 x2 0.3}}]

# ============================================================================
# MX* -- a subwindow with a logarithmic and a linear X, Shared X on (issue 1930,
# after landing: Graph > Split Strip on an AC plot makes one)
# ============================================================================
check "MX1 x_unit: a stored end of one strip as a strip of the other X scale stores the same place: the value 1e3 is the power 3 on a logarithmic strip, the power 3 is 1e3 on a linear one; the same scale and a blank are handed back; zero and less have no place on a logarithmic strip; a power ten to which is no number has none on a linear one" \
  [lmap {v f t} {1e3 0 1  3 1 0  3 1 1  0.5 0 0  0 0 1  -2 0 1  {} 0 1  400 1 0} { pcall {wviewer::x_unit $v $f $t} }] \
  {3 1e3 3 0.5 {} {} {} {}}
check "MX1 ...shared_graphs: under Shared X a strip whose X scale is not the first strip's takes the first strip's WINDOW in its own unit (3 to 6 on the logarithmic first strip is 1e3 to 1e6 on the linear strip below it; a strip of the first's scale takes its numbers); a linear first strip that starts at zero gives a logarithmic strip an automatic start; with Shared X off every strip keeps its own" \
  [list [lmap G [pcall {wviewer::shared_graphs [dict create sharedx 1 graphs [list {x1 3 x2 6 logx 1} {x1 7 x2 8 logx 0} {x1 {} x2 {} logx 1}]]}] { list [dict get $G x1] [dict get $G x2] }] \
        [lmap G [pcall {wviewer::shared_graphs [dict create sharedx 1 graphs [list {x1 0 x2 1e6 logx 0} {x1 7 x2 8 logx 1}]]}] { list [dict get $G x1] [dict get $G x2] }] \
        [lmap G [pcall {wviewer::shared_graphs [dict create sharedx 0 graphs [list {x1 3 x2 6 logx 1} {x1 7 x2 8 logx 0}]]}] { list [dict get $G x1] [dict get $G x2] }]] \
  {{{3 6} {1e3 1e6} {3 6}} {{0 1e6} {{} 6}} {{3 6} {7 8}}}
check "MX2 axes_judge for a LINEAR strip that shares its X with a logarithmic one (strip 0): a zero or a negative end is refused whole, naming that strip, and the typed command says so in one sentence; values above zero are taken; with no such strip the zero is a limit as on any linear axis; a Log X tick in the same change makes every strip logarithmic and the zero is refused as on a logarithmic axis" \
  [list [pcall {wviewer::axes_judge {x1 {} x2 {} logx 0} {x1 0 x2 1k} $::sufs {0}}] [pcall {wviewer::axes_judge {x1 {} x2 {} logx 0} {x1 -5} $::sufs {0}}] \
        [pcall {wviewer::axes_judge {x1 {} x2 {} logx 0} {x1 1k x2 1meg} $::sufs {0}}] [pcall {wviewer::axes_judge {x1 {} x2 {} logx 0} {x1 0 x2 1k} $::sufs {}}] \
        [pcall {wviewer::axes_judge {x1 {} x2 {} logx 0} {logx 1 x1 0 x2 1k} $::sufs {0}}] \
        [pcall {wviewer::axes_why {bad logother x1 0 0}}]] \
  [list {bad logother x1 0 0} {bad logother x1 -5 0} {ok {x1 1e3 x2 1e6}} {ok {x1 0 x2 1e3}} {bad logneg x1 0} \
        {x1 '0' cannot be an end of strip 0, which shares this X and is logarithmic: a logarithmic axis has no zero and no negative values; give a value above zero such as 1, 1k or 1meg}]
check "MX3 sharedx_keep, Shared X turned on (and what u and U hand the strips): a linear strip below a logarithmic first strip that shows the powers 2 to 5 takes that WINDOW, 100 to 1e5, not the numbers; a strip of the first strip's scale takes the numbers" \
  [pcall {wviewer::sharedx_keep [list {logx 1 x1 {} x2 {}} {logx 0 x1 {} x2 {}} {logx 1 x1 {} x2 {}}] [list {x1 2 x2 5} {x1 1 x2 9} {x1 0 x2 1}] 0 1}] \
  {{x1 2 x2 5} {x1 100 x2 1e5} {x1 2 x2 5}}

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
check "AD1 ...the model takes the two Y ends of that strip, the mark that they were typed (issue 1971, wviewer::ytyped_mark), and nothing else" \
  [list [llength $::ad_wrote] [lindex $::ad_wrote end]] [list 1 [list [dict replace $G1 y1 1.2 y2 1.8 ytyped {1.2 1.8}] $G2]]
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

# issue 1930: Shared X on, an X typed for a strip that is NOT the first
set ::ad_sharedx 1
ad_stage [list $G1 $G2] $vfit
set r [pcall {wviewer::axes_apply $Z 1 {x1 0.1 x2 0.9}}]
check "LG6 with Shared X on, an X range for the strip that is NOT the first of its subwindow: ONE point; the range is written into BOTH strips (the subwindow shows it, and each strip still does once Shared X is switched off); both are handed the new X beside the Y they show; the line names the strip the command named" \
  [list $r [ad_depth] [lindex $::ad_wrote end] [pcall {dict remove [lindex $::ad_keep 0] dataset left}] [pcall {dict remove [lindex $::ad_keep 1] dataset left}] $::ad_log] \
  [list 1 {2 0} [list [dict replace $G1 x1 0.1 x2 0.9] [dict replace $G2 x1 0.1 x2 0.9]] {y1 1 y2 2 ypos1 0 ypos2 2 x1 0.1 x2 0.9} {y1 1 y2 2 ypos1 0 ypos2 2 x1 0.1 x2 0.9} [list [list wviewer::axes_apply $Z 1 {x1 0.1 x2 0.9}]]]
ad_stage [list [dict replace $G1 x1 0.2 x2 0.6] [dict replace $G2 x1 0.7 x2 0.8]] $vfit
set r [pcall {wviewer::axes_apply $Z 1 {y1 1.2 y2 1.8}}]
check "LG6 ...a Y range for that strip is the strip's alone: the other strip is not written, and the X the strip stores for itself is left as it is" \
  [list $r [lindex $::ad_wrote end]] [list 1 [list [dict replace $G1 x1 0.2 x2 0.6] [dict replace $G2 x1 0.7 x2 0.8 y1 1.2 y2 1.8 ytyped {1.2 1.8}]]]
ad_stage [list [dict replace $G1 x1 0.2 x2 0.6] [dict replace $G2 x1 0.7 x2 0.8]] $vfit
set r [pcall {wviewer::axes_apply $Z 1 {x1 0.2 x2 0.6}}]
check "LG6 ...the X the subwindow shows already (its first strip's 0.2 to 0.6), given for that strip: no change, 0, no point, nothing written" \
  [list $r [ad_depth] $::ad_wrote $::ad_log] {0 {1 1} {} {}}
ad_stage [list $G1 $G2] $vfit
set r [pcall {wviewer::axes_apply $Z 1 {logx 1 x1 1k x2 100k}}]
# (issue 1945: a strip whose Log X the user sets carries the mark `xkindby
# user`, wviewer::xkind_user)
check "LG6 ...the Log X tick given with it goes to every strip of the subwindow with the X, as Linear/Log of the axis menu does" \
  [list $r [lindex $::ad_wrote end]] [list 1 [list [dict replace $G1 logx 1 x1 3 x2 5 xkindby user] [dict replace $G2 logx 1 x1 3 x2 5 xkindby user]]]
set ::ad_sharedx 0
ad_stage [list $G1 $G2] $vfit
set r [pcall {wviewer::axes_apply $Z 1 {x1 0.1 x2 0.9}}]
check "LG6 ...with Shared X off the same command writes that strip alone, as it always did" \
  [list $r [lindex $::ad_wrote end]] [list 1 [list $G1 [dict replace $G2 x1 0.1 x2 0.9]]]
# a strip with Log X: what is stored, and the line
ad_stage [list [dict replace $G1 logx 1] $G2] $vfit
set r [pcall {wviewer::axes_apply $Z 0 {x1 1k x2 1meg}}]
check "LG7 axes_apply on a strip with Log X, X 1k to 1meg: the model takes the powers 3 and 6, and the line names them in the marked form, which given again is no change" \
  [list $r [lindex $::ad_wrote end 0] $::ad_log [pcall {wviewer::axes_judge [lindex $::ad_wrote end 0] {x1 10^3 x2 10^6} $::sufs}]] \
  [list 1 [dict replace $G1 logx 1 x1 3 x2 6] [list [list wviewer::axes_apply $Z 0 {x1 10^3 x2 10^6}]] {ok {}}]
ad_stage [list [dict replace $G1 logx 1] $G2] $vfit
set r [pcall {wviewer::axes_apply $Z 0 {x1 0 x2 1k}}]
check "LG7 ...a zero end there: 0, nothing written, no point, and one sentence that says why and what to give" \
  [list $r [ad_depth] $::ad_wrote $::ad_said] \
  [list 0 {1 1} {} [list "wviewer::axes_apply: x1 '0' cannot be an end of a logarithmic axis, which has no zero and no negative values; give a value above zero such as 1, 1k or 1meg. Nothing was changed."]]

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
    if {[$aw.graph get] ne $gi} {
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
  # issue 1930, part A: a logarithmic axis takes and shows the values
  # ==========================================================================
  # one run with a sweep of 1 to 1e6, two points a decade, signals 1 to 13
  proc freshlog {} {
    incr ::arun
    set n 13
    set b "Title: a1927 run $::arun\nDate: Sun Dec  6 12:00:00 2026\nPlotname: DC transfer characteristic\nFlags: real\n"
    append b "No. Variables: 4\nNo. Points: $n\nVariables:\n\t0\tv-sweep\tvoltage\n\t1\ta1\tvoltage\n\t2\ta2\tvoltage\n\t3\tb1\tvoltage\nValues:\n"
    for {set i 0} {$i < $n} {incr i} {
      set x [expr {pow(10.0, $i * 0.5)}]
      set v [expr {$i + 1.0}]
      append b "$i\t$x\n\t$v\n\t$v\n\t$v\n\n"
    }
    set f [open $::arawf w]; puts -nonewline $f $b; close $f
    file mtime $::arawf [expr {1700000000 + 100 * $::arun}]
    set r [pcall {wviewer::attach_raw $::tok $::arawf dc}]
    update
    ctx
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
  # the same two strips with Log X ticked on both through the dialog, no history
  proc freshlogx {} {
    set r [freshlog]
    axes 0 {logx 1}
    axes 1 {logx 1}
    wviewer::clear_history $::tok
    set ::a_log {}
    set ::a_said {}
    return $r
  }
  proc axread {gi} {
    axes $gi {} open
    set f $::ax_loaded
    pcall {wviewer::axes_cancel $::tok}
    update
    ctx
    return $f
  }
  proc xw {} { list [xof [wins] 0] [xof [wins] 1] }
  set L3 [expr {log10(3)}]
  set r0 [freshlogx]
  set w0 [wins]
  set d0 [depth]
  check "LX0 fixture: two strips with Log X on a sweep of 1 to 1e6: each shows the powers 0 to 6 and is automatic" \
    [list $r0 [same_wins [xw] {{0 6} {0 6}}] [model] [logs] $d0] [list 1 1 [allauto] {{1 0} {1 0}} {0 0}]
  set aw [axes 0 {x1 1k x2 1meg}]
  check "LX1 the card: Graph > Axes... on a strip with Log X, X min 1k and X max 1meg, OK: the dialog closes, the strip shows 1 kHz to 1 MHz (the powers 3 to 6 on its rect), the other strip is not moved, the model holds the powers, ONE step" \
    [list [winfo exists $aw] [same_wins [xw] {{3 6} {0 6}}] [model] [depth]] [list 0 1 {{3 6 {} {}} {{} {} {} {}}} {1 0}]
  check "LX1 ...the dialog opened again reads the values, 1e3 and 1e6, not the powers 3 and 6" [axread 0] {1e3 1e6 {} {}}
  set k1 [keyu]
  set wu [wins]
  set mu [model]
  set k2 [keyU]
  check "LX1 ...u: the strip shows the whole sweep again and is automatic; U: 1 kHz to 1 MHz again" \
    [list $k1 [same_wins $wu $w0] $mu $k2 [same_wins [xw] {{3 6} {0 6}}] [lindex [model] 0]] [list ok 1 [allauto] ok 1 {3 6 {} {}}]
  set aw [axes 0 {x1 3 x2 300}]
  check "LX2 a plain 3 typed there means 3 Hz, not 1 kHz: X min 3 and X max 300 put the strip on the powers log10(3) to log10(300), and the dialog opened again reads 3 and 300" \
    [list [winfo exists $aw] [same_wins [list [xof [wins] 0]] [list [list $L3 [expr {log10(300)}]]]] [axread 0]] [list 0 1 {3 300 {} {}}]
  set w1 [wins] ; set m1 [model] ; set d1 [depth] ; set ::a_log {}
  set got {}
  foreach {tag fields} {zero {x1 0} neg {x2 -5} both {x1 -1 x2 0} zerosuf {x1 0u}} {
    set aw [axes 0 $fields]
    lappend got $tag [list [winfo exists $aw] [depth] [zlines] [model] [expr {[wins] eq $w1}] \
      [string match {X m??: '*' cannot be a limit of a logarithmic axis, which has no zero and no negative values. Type a value above zero such as 1, 1k or 1meg, or leave the field blank for an automatic axis.} [axes_msg $aw]]]
    pcall {wviewer::axes_cancel $tok}
    update
  }
  set none [list 1 $d1 {} $m1 1 1]
  check "LX3 zero and negative limits there (0, -5, -1 with 0, 0u), OK: each time the dialog STAYS UP, nothing is written, no step, no line, and the sentence says why (a logarithmic axis has no zero and no negative values) and what to type" \
    $got [list zero $none neg $none both $none zerosuf $none]
  set aw [axes 0 {x1 0}]
  set msg0 [axes_msg $aw]
  pcall {wviewer::axes_cancel $tok}
  update
  set aw [axes 0 {x2 inf}]
  check "LX3 ...the sentence whole, as the dialog prints it; a limit that is not finite is refused there with the sentence of any axis; the sentence about powers of ten of issue 1927 is gone" \
    [list $msg0 [string match {X max: 'inf' is not a finite number. *} [axes_msg $aw]] [winfo exists $aw] [expr {[wins] eq $w1}]] \
    [list {X min: '0' cannot be a limit of a logarithmic axis, which has no zero and no negative values. Type a value above zero such as 1, 1k or 1meg, or leave the field blank for an automatic axis.} 1 1 1]
  pcall {wviewer::axes_cancel $tok}
  update

  # inside a zoom: an end nobody typed is not moved by the conversion
  freshlogx
  b3box 0
  set B [wins]
  set dB [depth]
  set texts {}
  for {set i 0} {$i < 10} {incr i} { axes 0 {} ; lappend texts $::ax_loaded }
  set f0 [lindex $texts 0]
  check "LX4 inside a box zoom on a strip with Log X, the dialog opened and OK pressed TEN times with nothing typed: the rects read the same text to the last figure, no step, and the fields read the same four texts every time: X as the VALUES of the two ends on screen (ten to the power the rect holds, to the eight figures a field holds since issue 1942; before, to twelve and more), not the powers" \
    [list [expr {[wins] eq $B}] [depth] [llength [lsort -unique $texts]] \
          [expr {abs([lindex $f0 0] - pow(10.0, [lindex $B 0 0])) <= 5.0000001e-8 * [lindex $f0 0] && abs([lindex $f0 1] - pow(10.0, [lindex $B 0 1])) <= 5.0000001e-8 * [lindex $f0 1]}] \
          [expr {[lindex $f0 0] ne [lindex $B 0 0]}]] \
    [list 1 $dB 1 1 1]
  set aw [axes 0 {x2 100k}]
  check "LX5 ...X max 100k typed alone there: X max is the power 5 and X MIN IS THE TEXT THE RECT HELD (not moved by the conversion there and back), one step; the dialog opened again reads the same X min text and 1e5" \
    [list [winfo exists $aw] [lindex [wins] 0 0] [expr {[lindex [wins] 0 1] == 5}] [lindex [model] 0 0] [depth] [lrange [axread 0] 0 1]] \
    [list 0 [lindex $B 0 0] 1 [lindex $B 0 0] [list [expr {[lindex $dB 0] + 1}] 0] [list [lindex $f0 0] 1e5]]
  set S [wins] ; set mS [model] ; set dS [depth]
  for {set i 0} {$i < 10} {incr i} { axes 0 {} }
  check "LX5 ...ten more rounds of open and OK on that stored range: rects, model and depth as they were, to the last figure" \
    [list [expr {[wins] eq $S}] [expr {[model] eq $mS}] [depth]] [list 1 1 $dS]
  set k1 [keyu]
  set wu [wins]
  set k2 [keyU]
  check "LX5 ...u: the box again on every strip, text for text; U: the typed end again" \
    [list $k1 [expr {$wu eq $B}] $k2 [expr {[wins] eq $S}]] {ok 1 ok 1}

  # AN END WHOSE VALUE DOES NOT READ BACK AS ITSELF. Ten to a power and the
  # logarithm of that are not inverse to the last bit for every number: for
  # the power 0.16695416 no decimal text of the value gives that power again
  # (the nearest is 0.16695415999999996). The field of such an end is handed
  # on as the stored number, so it does not move.
  freshlogx
  set p0 0.16695416
  pcall {wviewer::zoom_to $tok [list 0 [list x1 10^$p0 x2 10^5]]}
  set Z [wins]
  set fz [axread 0]
  set dZ [depth]
  for {set i 0} {$i < 10} {incr i} { axes 0 {} }
  set aw [axes 0 {x2 1meg}]
  check "LX5b a strip zoomed to an X min whose value does not read back as the same power (the power 0.16695416: the text its field shows gives another one), ten rounds of open and OK and then X max 1meg typed alone: X MIN IS STILL THAT TEXT on the rect and in the model, to the last figure" \
    [list [lindex $Z 0 0] [expr {[pcall {wviewer::log_pow [lindex $fz 0]}] == $p0}] [lindex [wins] 0 0] [lindex [model] 0 0] [expr {[lindex [wins] 0 1] == 6}] [depth]] \
    [list $p0 0 $p0 $p0 1 [list [expr {[lindex $dZ 0] + 1}] 0]]

  # the tick and the limits in one OK; the tick alone
  freshlog
  set aw [axes 0 {logx 1 x1 1k x2 1meg}]
  check "LX6 Log X ticked and X 1k to 1meg typed in the SAME OK on a linear strip: the limits have the unit of the axis AFTER that OK, values on the logarithmic axis: the strip shows the powers 3 to 6, one step" \
    [list [winfo exists $aw] [lindex [logs] 0] [lindex [model] 0] [same_wins [list [xof [wins] 0]] {{3 6}}] [depth]] [list 0 {1 0} {3 6 {} {}} 1 {1 0}]
  set aw [axes 0 {logx 0 x1 10 x2 500k}]
  check "LX6 ...Log X unticked and X 10 to 500k typed in the same OK: values on the linear axis" \
    [list [lindex [logs] 0] [lindex [model] 0] [same_wins [list [xof [wins] 0]] {{10 500000}}]] [list {0 0} {10 500e3 {} {}} 1]
  set aw [axes 0 {logx 1}]
  set P5 [expr {log10(500e3)}]
  check "LX7 Log X ticked ALONE over that stored range (10 to 500e3, the fields not touched): the strip keeps its window in the new unit: the model holds the powers 1 and log10(500e3), and the dialog opened again reads 10 and 5e5 (before issue 1930 the numbers stayed and were read as powers)" \
    [list [lindex [logs] 0] [lindex [model] 0] [same_wins [list [xof [wins] 0]] [list [list 1 $P5]]] [axread 0]] \
    [list {1 0} [list 1 $P5 {} {}] 1 {10 5e5 {} {}}]
  set aw [axes 0 {logx 0}]
  check "LX7 ...unticked alone again: the stored range is 10 to 5e5 again, the same window on the linear axis" \
    [list [lindex [logs] 0] [lindex [model] 0] [same_wins [list [xof [wins] 0]] {{10 500000}}]] [list {0 0} {10 5e5 {} {}} 1]
  set aw [axes 0 {logx 1 x1 {}}]
  check "LX8 (the second reader's note T2) Log X ticked and X min emptied in one OK over a stored 10 to 5e5: the end that stays is stored in the unit of the logarithmic axis, its power, not left as the linear number" \
    [list [lindex [logs] 0] [lindex [model] 0]] [list {1 0} [list {} $P5 {} {}]]

  # Log Y only
  freshlog
  axes 0 {logy 1}
  set aw [axes 0 {y1 2 y2 10 x1 2k x2 500k}]
  check "LX9 a strip with Log Y only: Y min 2 and Y max 10 are values (stored as the powers log10(2) and 1), X min 2k and X max 500k on its linear X the numbers; the dialog opened again reads 2 and 10 beside 2e3 and 500e3" \
    [list [winfo exists $aw] [lindex [model] 0] [same_wins [list [lindex [wins] 0]] [list [list 2000 500000 [expr {log10(2)}] 1]]] [axread 0]] \
    [list 0 [list 2e3 500e3 [expr {log10(2)}] 1] 1 {2e3 500e3 2 10}]
  set w1 [wins] ; set d1 [depth]
  set aw [axes 0 {y1 0}]
  check "LX9 ...Y min 0 there is refused with the sentence, the dialog stays up and nothing moves; 1m is taken (the power -3)" \
    [list [winfo exists $aw] [axes_msg $aw] [expr {[wins] eq $w1}] [depth]] \
    [list 1 {Y min: '0' cannot be a limit of a logarithmic axis, which has no zero and no negative values. Type a value above zero such as 1, 1k or 1meg, or leave the field blank for an automatic axis.} 1 $d1]
  pcall {wviewer::axes_cancel $tok}
  update
  set aw [axes 0 {y1 1m}]
  check "LX9 ...Y min 1m" [list [winfo exists $aw] [lrange [lindex [model] 0] 2 3]] {0 {-3 1}}

  # the typed doors
  freshlogx
  set r1 [pcall {wviewer::axes_apply $tok 0 {x1 1k x2 1meg}}]
  set wA [xof [wins] 0]
  set r2 [pcall {wviewer::apply_range $tok 0 2k 200k {} {}}]
  set wB [xof [wins] 0]
  set r3 [pcall {wviewer::zoom_to $tok {0 {x1 5k x2 50k}}}]
  set wC [xof [wins] 0]
  check "LX10 the typed doors take values on a logarithmic axis too: wviewer::axes_apply {x1 1k x2 1meg} (the powers 3 to 6, a step), wviewer::apply_range 2k 200k (no step, as ever), wviewer::zoom_to {0 {x1 5k x2 50k}} (a step)" \
    [list $r1 $r2 $r3 [same_wins [list $wA $wB $wC] [list {3 6} [list [expr {log10(2e3)}] [expr {log10(200e3)}]] [list [expr {log10(5e3)}] [expr {log10(50e3)}]]]] [depth]] \
    {1 1 1 1 {2 0}}
  check "LX10 ...the lines they write name the ends in the marked form 10^<power>, the stored numbers themselves" \
    [zlines] [list [list wviewer::axes_apply $tok 0 {x1 10^3 x2 10^6}] \
                   [list wviewer::zoom_to $tok [list 0 [list x1 10^[expr {log10(5e3)}] x2 10^[expr {log10(50e3)}]]]]]
  set w1 [wins] ; set m1 [model] ; set d1 [depth] ; set ::a_said {}
  set got {}
  foreach cmd {
    {wviewer::apply_range $tok 0 0 1k {} {}}
    {wviewer::zoom_to $tok {0 {x1 -1 x2 1k}}}
    {wviewer::axes_apply $tok 0 {x1 0}}
  } { lappend got [pcall $cmd] }
  check "LX11 ...a zero or a negative end is refused at each of the three: 0, nothing written, no step, and ONE sentence in the three of them (wviewer::log_why), each door's name in front" \
    [list $got $::a_said [expr {[wins] eq $w1}] [model] [depth]] \
    [list {0 0 0} [list \
      "wviewer::apply_range: x1 '0' cannot be an end of a logarithmic axis, which has no zero and no negative values; give a value above zero such as 1, 1k or 1meg (or {} to leave that end as it is). Nothing was changed." \
      "wviewer::zoom_to: strip 0: x1 '-1' cannot be an end of a logarithmic axis, which has no zero and no negative values; give a value above zero such as 1, 1k or 1meg. Nothing was changed." \
      "wviewer::axes_apply: x1 '0' cannot be an end of a logarithmic axis, which has no zero and no negative values; give a value above zero such as 1, 1k or 1meg. Nothing was changed."] 1 $m1 $d1]

  # the session's log: lines written now, and a line written before
  freshlogx
  b3box 0
  axes 0 {x1 2k x2 200k}
  axes 1 {x2 50k}
  pcall {wviewer::zoom_to $tok {0 {x1 5k x2 50k}}}
  set L [zlines] ; set W1 [wins] ; set M1 [model] ; set D1 [depth]
  set marked 1
  foreach l $L {
    set ends [expr {[lindex $l 0] eq {wviewer::zoom_to} ? [concat {*}[dict values [lindex $l 2]]] : [lindex $l 3]}]
    foreach {k v} $ends { if {$k in {x1 x2} && $v ne {} && ![string match {10^*} $v]} { set marked 0 } }
  }
  freshlogx
  foreach l $L { pcall $l ; update ; ctx }
  check "LX12 the lines a session wrote on logarithmic axes (a box, an OK with both ends, an OK with one end, a typed zoom), given again in a fresh viewer: the same rect texts, the same model, the same undo depth; every X end in those lines is in the marked form" \
    [list [llength $L] $marked [expr {[wins] eq $W1}] [expr {[model] eq $M1}] [depth]] [list 4 1 1 1 $D1]
  freshlogx
  set old [list [list wviewer::axes_apply $tok 0 {x1 3 x2 6}] [list wviewer::zoom_to $tok {0 {x1 3.5 x2 4.5}}]]
  pcall {wviewer::log_plain_powers 1}
  set got {}
  foreach l $old { lappend got [pcall $l] ; update ; ctx ; lappend got [same_wins [list [xof [wins] 0]] [list [lindex {{3 6} {3.5 4.5}} [expr {[llength $got] / 2}]]]] }
  # the dialog is not a line of a log: its fields are values with the switch on
  set aw [axes 0 {x1 3 x2 300}]
  set wdlg [xof [wins] 0]
  pcall {wviewer::log_plain_powers 0}
  check "LX13 two lines as a log written BEFORE issue 1930 holds them for a logarithmic axis (plain powers), given after wviewer::log_plain_powers 1: the windows the viewer before it gave them, the powers 3 to 6 and then 3.5 to 4.5" \
    $got {1 1 1 1}
  check "LX13 ...the dialog's fields are values while that switch is on (3 and 300 typed: 3 Hz to 300 Hz): it is for the lines of a log, not for what a user types into the dialog" \
    [same_wins [list $wdlg] [list [list $L3 [expr {log10(300)}]]]] 1
  freshlogx
  set got {}
  foreach l $old w [list [list $L3 [expr {log10(6)}]] [list [expr {log10(3.5)}] [expr {log10(4.5)}]]] { lappend got [pcall $l] ; update ; ctx ; lappend got [same_wins [list [xof [wins] 0]] [list $w]] }
  check "LX13 ...the same words typed today are values, as the ruling says: 3 Hz to 6 Hz, then 3.5 Hz to 4.5 Hz" $got {1 1 1 1}

  # ---- a session log, or a script, given again from its file ----------------
  # the lines of a session as the viewer BEFORE issue 1930 wrote them for a
  # logarithmic axis (plain powers), in a file with the header of a session
  # log; the lines of this suite between them note the windows
  proc w16 {} { lappend ::W16 [wins] [model] [logs] }
  set oldlog [file join $scratch old_session.log]
  set f [open $oldlog w]
  puts $f "# xschem action log\n# launch: xschem\n# cwd: $scratch"
  foreach l [list \
    [list wviewer::axes_apply $tok 0 {logx 1}] \
    [list wviewer::axes_apply $tok 0 {x1 2 x2 5}] \
    [list wviewer::zoom_to $tok {0 {x1 2.7494426 x2 3.3718829}}] \
    [list wviewer::undo $tok] \
    [list wviewer::axes_apply $tok 0 {x1 -1 x2 3}] \
    [list wviewer::axes_apply $tok 1 {y1 0 y2 1 logy 1}]] { puts $f $l ; puts $f "update ; w16" }
  close $f
  freshlog
  set ::W16 {}
  set ::a_said {}
  set src1 [catch {uplevel #0 [list source $oldlog]}]
  set said1 [lsearch -all -inline $::a_said {*is read as the power of ten*}]
  set X16 {} ; set Y16 {}
  foreach {w m l} $::W16 { lappend X16 [xof $w 0] ; lappend Y16 [yof $w 1] }
  check "LX16 a session log written BEFORE issue 1930 (Log X ticked, X 2 to 5, a box, u, X -1 to 3, Log Y with Y 0 to 1 on the other strip: plain powers, as that viewer wrote them), given again from its file with nothing typed first: every step ends on the windows it ended on then, the rect holding the very numbers of the line: 100 Hz to 100 kHz is 2 to 5, a power of zero or less is taken, the other strip becomes logarithmic in Y" \
    [list $src1 [lrange $X16 1 4] [lindex $Y16 5] [lindex $::W16 end] [lindex $::W16 end-1 0 0] [lindex $::W16 end-1 0 1] [depth]] \
    [list 0 {{2 5} {2.7494426 3.3718829} {2 5} {-1 3}} {0 1} {{1 0} {0 1}} -1 3 {4 0}]
  check "LX16 ...ONE line says, once for that file, that its plain numbers are read as powers, with the file's name and the two spellings that mean one thing everywhere" \
    [list [llength $said1] [string match "wviewer: old_session.log: '2' given there for an end of a logarithmic axis is read as the power of ten (100), *10^2 for the power, a value with a suffix (1k)*wviewer::log_plain_powers 0 first." [lindex $said1 0]]] {1 1}
  freshlog
  set ::a_said {}
  pcall {uplevel #0 [list source $oldlog]}
  check "LX16 ...given a second time: the same windows, and the line is not said again" \
    [list [same_wins [list [xof [wins] 0]] {{-1 3}}] [llength [lsearch -all $::a_said {*is read as the power of ten*}]]] {1 0}
  # the same words typed by hand (no file is being read) are values
  freshlogx
  set me [info script]
  info script {}
  set rh [pcall {wviewer::axes_apply $tok 0 {x1 2 x2 5}}]
  info script $me
  check "LX16 ...the line of that log typed by hand (wviewer::axes_apply ... {x1 2 x2 5} with no file being read): 2 Hz to 5 Hz, the values, as the ruling says" \
    [list $rh [same_wins [list [xof [wins] 0]] [list [list [expr {log10(2)}] [expr {log10(5)}]]]]] {1 1}
  # A FILE THAT SITS IN THE EVENT LOOP WHILE THE USER TYPES (the third pass).
  # The file below is read with `source` and, before it ends, lets the event
  # loop run (as a script that waits for a run or a window does). Meanwhile a
  # line goes through the Command window's own door, ciw_exec: it is typed by
  # hand, a value. The same line called by the file itself is a power.
  proc ciw_type {line} {
    .ciw.c.e delete 1.0 end
    .ciw.c.e insert 1.0 $line
    ciw_exec
    update
    ctx
  }
  if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update ; ctx }
  set have_ciw [expr {[winfo exists .ciw.c.e] && [llength [info commands ciw_exec]]}]
  if {!$have_ciw} {
    puts "skip: LX17 -- no Command window in this session: its door (ciw_exec) cannot be driven"
  } else {
    set line16 [list wviewer::axes_apply $tok 0 {x1 3 x2 6}]
    set waitf [file join $scratch waits.tcl]
    set f [open $waitf w]
    puts $f "set ::T17 {}"
    puts $f "after 1 {set ::go17 1} ; vwait ::go17"
    puts $f "ciw_type {$line16}"
    puts $f "lappend ::T17 typed \[xof \[wins\] 0\] \[info exists ::typed_by_hand_in\]"
    puts $f "wviewer::axes_apply $tok 0 {x1 {} x2 {}} ; update ; ctx"
    puts $f "$line16 ; update ; ctx"
    puts $f "lappend ::T17 direct \[xof \[wins\] 0\]"
    puts $f "ciw_type {error {a typed line that fails}}"
    puts $f "lappend ::T17 aftererror \[info exists ::typed_by_hand_in\] \[typed_by_hand\]"
    close $f
    freshlogx
    set src3 [catch {uplevel #0 [list source $waitf]} e3]
    set t17 $::T17
    check "LX17 a file being read that has let the event loop run (it waited), and meanwhile the line wviewer::axes_apply ... {x1 3 x2 6} typed in the Command window (through ciw_exec): it is typed by hand, 3 Hz to 6 Hz, and the mark is gone when the line is done; the same line called by that file itself is the power, 1 kHz to 1 MHz; a typed line that fails leaves no mark behind" \
      [list $src3 [same_wins [list [lindex $t17 1]] [list [list $L3 [expr {log10(6)}]]]] [lindex $t17 2] [lindex $t17 4] [lrange $t17 5 7]] \
      [list 0 1 0 {3 6} {aftererror 0 0}]
    # a `source` typed in the Command window is a file while it is read
    set innerf [file join $scratch typed_source.tcl]
    set f [open $innerf w]
    puts $f "$line16 ; update"
    close $f
    freshlogx
    set me [info script]
    info script {}
    ciw_type [list source $innerf]
    set w_in [xof [wins] 0]
    ciw_type [list wviewer::axes_apply $tok 0 {x1 30 x2 60}]
    set w_after [xof [wins] 0]
    info script $me
    check "LX17 ...a source typed in the Command window: inside that file the plain 3 and 6 are powers (it is a file being read), and the next line typed there is values again (30 Hz to 60 Hz)" \
      [list $w_in [same_wins [list $w_after] [list [list [expr {log10(30)}] [expr {log10(60)}]]]]] {{3 6} 1}
  }
  # a file that says its plain numbers are values; a file with the marked form
  set vfile [file join $scratch values.tcl]
  set f [open $vfile w]
  puts $f "wviewer::log_plain_powers 0\n[list wviewer::axes_apply $tok 0 {x1 2 x2 5}]"
  close $f
  freshlogx
  set ::a_said {}
  pcall {uplevel #0 [list source $vfile]}
  check "LX16 ...a file that says wviewer::log_plain_powers 0 first: its plain 2 and 5 are values, and nothing is said" \
    [list [same_wins [list [xof [wins] 0]] [list [list [expr {log10(2)}] [expr {log10(5)}]]]] [llength [lsearch -all $::a_said {*power of ten*}]]] {1 0}
  # a log the viewer writes NOW, given again from its file
  freshlogx
  b3box 0
  axes 0 {x1 2k x2 200k}
  axes 1 {x2 50k}
  pcall {wviewer::zoom_to $tok {0 {x1 5k x2 50k}}}
  set L [zlines] ; set W1 [wins] ; set M1 [model] ; set D1 [depth]
  set newlog [file join $scratch new_session.log]
  set f [open $newlog w]
  puts $f "# xschem action log\n# launch: xschem\n# cwd: $scratch"
  foreach l $L { puts $f $l ; puts $f update }
  close $f
  freshlogx
  set ::a_said {}
  set src2 [pcall {uplevel #0 [list source $newlog]}]
  check "LX16 ...a session log written by the viewer NOW (a box, two OKs, a typed zoom on logarithmic axes: every end in the marked form), given again from its file: the same rect texts, model and depth, and nothing is said" \
    [list $src2 [llength $L] [expr {[wins] eq $W1}] [expr {[model] eq $M1}] [depth] [llength [lsearch -all $::a_said {*power of ten*}]]] [list {} 4 1 1 $D1 0]

  # a saved state holds the range of a logarithmic axis as before
  freshlogx
  set gs [lay]
  lset gs 0 [dict replace [lindex $gs 0] x1 2 x2 5]
  wviewer::set_graphs $tok $gs
  wviewer::regenerate $tok
  update
  ctx
  set vd [pcall {wviewer::snapshot $tok {}}]
  freshlog
  set r [pcall {wviewer::restore $tok $vd $::arawf dc}]
  update
  ctx
  check "LX14 a saved state holds the range of a logarithmic axis as before, as powers (2 to 5; nothing in a state file changed): restored, the strip is logarithmic on the powers 2 to 5 (100 to 1e5), and the dialog reads 100 and 1e5" \
    [list $r [lmap k {x1 x2 logx} { wviewer::dget [lindex [wviewer::dget $vd graphs {}] 0] $k {} }] [lindex [logs] 0] [same_wins [list [xof [wins] 0]] {{2 5}}] [lrange [axread 0] 0 1]] \
    [list 1 {2 5 1} {1 0} 1 {100 1e5}]

  # the engine's own gestures on a logarithmic axis
  freshlogx
  set w0 [wins]
  b3box 0
  set B [wins]
  set k1 [keyu]
  set wu [wins]
  set k2 [keyU]
  check "LX15 a box zoom on strips with Log X is the engine's, as before: one step, one line (the powers, in the marked form); u shows the whole sweep, U the box" \
    [list [depth] [llength [zlines]] [string match {wviewer::zoom_to * {0 {x1 10^* x2 10^* y1 * y2 *} 1 {x1 10^* x2 10^*}}} [lindex [zlines] 0]] $k1 [same_wins $wu $w0] $k2 [same_wins [wins] $B]] \
    {{1 0} 3 1 ok 1 ok 1}

  # ==========================================================================
  # issue 1930, part B: Shared X Axis on, X typed for any strip
  # ==========================================================================
  proc shx {v} {
    set ::wviewer::sharedx($::tok) $v
    pcall {wviewer::sharedx_toggle $::tok}
    update
    ctx
  }
  proc freshx {} {
    set r [fresh]
    shx 1
    wviewer::clear_history $::tok
    set ::a_log {}
    return $r
  }
  freshx
  set w0 [wins]
  set aw [axes 1 {x1 0.2 x2 0.4}]
  check "SX1 the card: Shared X Axis on, X 0.2 to 0.4 typed in the dialog of the strip that is NOT the first, OK: BOTH strips show 0.2 to 0.4 and keep the Y they showed, the range is in the model of both, ONE step" \
    [list [winfo exists $aw] [same_wins [wins] [lrepeat 2 {0.2 0.4 1.0 2.0}]] [model] [depth]] [list 0 1 {{0.2 0.4 {} {}} {0.2 0.4 {} {}}} {1 0}]
  check "SX1 ...the dialog opened on either strip reads that window" [list [axread 1] [axread 0]] {{0.2 0.4 {} {}} {0.2 0.4 {} {}}}
  set A [wins]
  set k1 [keyu]
  set wu [wins]
  set mu [model]
  set k2 [keyU]
  check "SX1 ...u: every strip as before OK and automatic again (the step shows); U: both on 0.2 to 0.4 again" \
    [list $k1 [same_wins $wu $w0] $mu $k2 [same_wins [wins] $A] [model] [depth]] [list ok 1 [allauto] ok 1 {{0.2 0.4 {} {}} {0.2 0.4 {} {}}} {1 0}]
  shx 0
  check "SX2 ...Shared X Axis switched off after it: each strip still shows the window it just showed, 0.2 to 0.4 (before issue 1930 the strip the range was typed for came up on it alone and the first on the whole sweep)" \
    [list [same_wins [xw] {{0.2 0.4} {0.2 0.4}}] [depth]] {1 {1 0}}
  freshx
  set aw [axes 1 {x1 0.3}]
  set wa [xw]
  check "SX3 X min 0.3 typed alone for that strip: both strips show 0.3 to the end they showed, one step; u: both as before" \
    [list [same_wins $wa {{0.3 1} {0.3 1}}] [depth] [keyu] [same_wins [wins] $w0]] {1 {1 0} ok 1}
  freshx
  axes 0 {x1 0.2 x2 0.6}
  wviewer::clear_history $tok
  set S [wins]
  set f1 [axread 1]
  set aw [axes 1 {}]
  check "SX4 after X 0.2 to 0.6 was given to the first strip, the dialog of the other reads it (what the strip shows), and OK with nothing typed there moves nothing and is no step" \
    [list $f1 [same_wins [wins] $S] [depth]] {{0.2 0.6 {} {}} 1 {0 0}}
  set aw [axes 1 {x1 {}}]
  set wa [xw]
  set ma [model]
  set da [depth]
  check "SX5 ...X min emptied there: that end is automatic for the subwindow: both strips show the whole sweep, the model of both holds a blank and 0.6, one step; u: both on 0.2 to 0.6 again" \
    [list [same_wins $wa {{0 1} {0 1}}] $ma $da [keyu] [same_wins [wins] $S]] [list 1 {{{} 0.6 {} {}} {{} 0.6 {} {}}} {1 0} ok 1]
  set aw [axes 1 {x1 0.3 x2 0.5 y1 1.3 y2 1.5}]
  set wa [wins]
  set ma [model]
  set da [depth]
  check "SX6 X 0.3 to 0.5 and Y 1.3 to 1.5 typed for that strip in ONE OK: the X is the subwindow's (both strips), the Y that strip's alone; one step; u: all as before" \
    [list [same_wins $wa {{0.3 0.5 1.0 2.0} {0.3 0.5 1.3 1.5}}] $ma $da [keyu] [same_wins [wins] $S]] [list 1 {{0.3 0.5 {} {}} {0.3 0.5 1.3 1.5}} {1 0} ok 1]
  freshx
  b3box 0
  set B [wins]
  lassign [xof $B 0] bx1 bx2
  set aw [axes 1 {x2 0.9}]
  set wa [xw]
  set da [depth]
  check "SX7 inside a box zoom, X max 0.9 typed alone for the strip that is not the first: both strips show the box's start to 0.9, one step; u: the box on both" \
    [list [same_wins $wa [lrepeat 2 [list $bx1 0.9]]] $da [keyu] [same_wins [wins] $B]] {1 {2 0} ok 1}
  set aw [axes 1 {x1 {} x2 {}}]
  set wa [xw]
  set da [depth]
  check "SX7 ...both X fields of that strip emptied inside the box: the subwindow's X is automatic again: both strips show the whole sweep, one step; u: the box on both" \
    [list [same_wins $wa {{0 1} {0 1}}] $da [keyu] [same_wins [wins] $B]] {1 {2 0} ok 1}
  freshx
  set r1 [pcall {wviewer::axes_apply $tok 1 {x1 0.2 x2 0.4}}]
  set wA [xw]
  set r2 [pcall {wviewer::apply_range $tok 1 0.5 0.7 {} {}}]
  set wB [xw]
  set r3 [pcall {wviewer::zoom_to $tok {1 {x1 0.1 x2 0.3}}}]
  set wC [xw]
  check "SX8 the typed doors naming the strip that is not the first, Shared X on: wviewer::axes_apply, wviewer::apply_range and wviewer::zoom_to each move BOTH strips; the first and the third are a step each (the second takes none, as ever), and the zoom's line names both strips" \
    [list $r1 $r2 $r3 [same_wins [concat $wA $wB $wC] {{0.2 0.4} {0.2 0.4} {0.5 0.7} {0.5 0.7} {0.1 0.3} {0.1 0.3}}] [depth] [zlines]] \
    [list 1 1 1 1 {2 0} [list [list wviewer::axes_apply $tok 1 {x1 0.2 x2 0.4}] [list wviewer::zoom_to $tok {0 {x1 0.1 x2 0.3} 1 {x1 0.1 x2 0.3}}]]]
  freshx
  axes 0 {x1 0.2 x2 0.6}
  b3box 0
  set B [wins]
  set r4 [pcall {wviewer::apply_range $tok 1 0.2 0.6 {} {}}]
  check "SX8 ...the stored range given over a box zoom through wviewer::apply_range for the strip that is not the first: BOTH strips leave the box for it (the other strip is not left on the box)" \
    [list [expr {![same_wins [list [xof $B 0]] {{0.2 0.6}}]}] $r4 [same_wins [xw] {{0.2 0.6} {0.2 0.6}}]] {1 1 1}
  # strips that stored different X windows before Shared X was switched on
  fresh
  shx 0
  axes 0 {x1 0.1 x2 0.5}
  axes 1 {x1 0.4 x2 0.9}
  shx 1
  wviewer::clear_history $tok
  set S [wins]
  set f1 [axread 1]
  set aw [axes 1 {x1 0.4 x2 0.9}]
  set wa [xw]
  set da [depth]
  set k1 [keyu]
  set wu [wins]
  set r5 [pcall {wviewer::axes_apply $tok 1 {x1 0.4 x2 0.9}}]
  check "SX12 two strips that stored 0.1 to 0.5 and 0.4 to 0.9, then Shared X switched on (both show the first strip's window, as before): the dialog of the second reads what it SHOWS, 0.1 and 0.5, not the range it stores for itself; 0.4 and 0.9 typed there (the numbers it stores) are a change of the shared X: both strips go to 0.4 to 0.9, one step; u: both on 0.1 to 0.5 again; the typed command for that strip does the same" \
    [list [same_wins [list [xof $S 0] [xof $S 1]] {{0.1 0.5} {0.1 0.5}}] [lrange $f1 0 1] [same_wins $wa {{0.4 0.9} {0.4 0.9}}] $da $k1 [same_wins $wu $S] \
          $r5 [same_wins [xw] {{0.4 0.9} {0.4 0.9}}]] \
    {1 {0.1 0.5} 1 {1 0} ok 1 1 1}
  # the same two strips again: stored 0.1 to 0.5 and 0.4 to 0.9, Shared X on
  proc diffx {} {
    fresh
    shx 0
    axes 0 {x1 0.1 x2 0.5}
    axes 1 {x1 0.4 x2 0.9}
    shx 1
    wviewer::clear_history $::tok
  }
  diffx
  set aw [axes 1 {x1 0.2}]
  set wa [xw]
  diffx
  set r6 [pcall {wviewer::apply_range $tok 1 0.7 {} {} {}}]
  set wb [xw]
  check "SX13 ...on such strips an end given alone for the second strip is an end of the SHARED window (0.1 to 0.5): X min 0.2 in its dialog gives 0.2 to 0.5 on both, and wviewer::apply_range with 0.7 alone gives 0.5 to 0.7 on both (put in order against the end the subwindow holds), not a window made with the end that strip stores for itself" \
    [list [same_wins $wa {{0.2 0.5} {0.2 0.5}}] $r6 [same_wins $wb {{0.5 0.7} {0.5 0.7}}]] {1 1 1}
  diffx
  set r7 [pcall {wviewer::apply_range $tok 1 0.3 {} {} {}}]
  check "SX13 ...wviewer::apply_range with 0.3 alone for the second strip: 0.3 to the end the subwindow holds (0.5) on both" \
    [list $r7 [same_wins [xw] {{0.3 0.5} {0.3 0.5}}]] {1 1}
  # the first strip automatic, the second with a range of its own, Shared X on
  fresh
  shx 0
  axes 1 {x1 0.4 x2 0.9}
  shx 1
  wviewer::clear_history $tok
  set wsh [xw]
  set f1 [lrange [axread 1] 0 1]
  set aw [axes 1 {x1 0.3}]
  check "SX14 the first strip automatic and the second storing 0.4 to 0.9, Shared X on: both show the whole sweep, and the dialog of the second reads two blanks (the automatic axis it shows), not the range it stores for itself; X min 0.3 typed alone there: both strips on 0.3 to the end they showed" \
    [list [same_wins $wsh {{0 1} {0 1}}] $f1 [same_wins [xw] {{0.3 1} {0.3 1}}] [depth]] {1 {{} {}} 1 {1 0}}
  diffx
  set rr [realrun 1.0 2.0]
  check "SX13 ...and after the next run both strips show 0.1 to 0.5 and the dialog of the second strip reads that, the window it shows" \
    [list $rr [same_wins [xw] {{0.1 0.5} {0.1 0.5}}] [lrange [axread 1] 0 1]] {1 1 {0.1 0.5}}
  shx 0
  # Log X and Shared X together
  freshlogx
  shx 1
  wviewer::clear_history $tok
  set aw [axes 1 {x1 1k x2 100k}]
  check "SX9 Log X on both strips and Shared X on: X 1k to 100k typed for the strip that is not the first: both show the powers 3 to 5, one step, and the dialog of the first reads 1e3 and 1e5" \
    [list [winfo exists $aw] [same_wins [xw] {{3 5} {3 5}}] [depth] [lrange [axread 0] 0 1]] {0 1 {1 0} {1e3 1e5}}
  freshlog
  shx 1
  wviewer::clear_history $tok
  set aw [axes 1 {logx 1 x1 1k x2 100k}]
  set la [logs]
  set wa [xw]
  set da [depth]
  check "SX10 Shared X on, linear strips: Log X ticked in the dialog of the second strip with X 1k to 100k: the scale goes with the X to every strip of the subwindow (as Linear/Log of the axis menu does): both logarithmic on the powers 3 to 5, one step; u: both linear on the whole sweep" \
    [list $la [same_wins $wa {{3 5} {3 5}}] $da [keyu] [logs] [same_wins [xw] {{1 1e6} {1 1e6}}]] [list {{1 0} {1 0}} 1 {1 0} ok {{0 0} {0 0}} 1]
  # two subwindows: the X of one is not the X of the other
  freshx
  pcall {wviewer::new_subwin $tok}
  pcall {wviewer::plot_signals $tok {b1}}
  update
  ctx
  wviewer::clear_history $tok
  set n3 [nstrips]
  set runs [pcall {wviewer::sw_runs [lay]}]
  set aw [axes 1 {x1 0.2 x2 0.4}]
  set wa [lmap r [wins] { lrange $r 0 1 }]
  set aw [axes 2 {x1 0.5 x2 0.7}]
  set wb [lmap r [wins] { lrange $r 0 1 }]
  check "SX11 two subwindows (two strips and one), Shared X on: X typed for the second strip of the first subwindow moves the two strips of that subwindow and not the strip of the other; X typed for the strip of the other subwindow moves that strip alone" \
    [list $n3 $runs [same_wins $wa {{0.2 0.4} {0.2 0.4} {0 1}}] [same_wins $wb {{0.2 0.4} {0.2 0.4} {0.5 0.7}}] [depth]] {3 {{0 1} {2 2}} 1 1 {2 0}}
  shx 0

  # ---- a logarithmic and a linear X in one subwindow, Shared X on -----------
  # (issue 1930, after landing: on an AC plot Graph > Split Strip gives the new
  # strip a linear X. An X typed for either strip is the window of both, each
  # storing it in its own unit.)
  proc mixedx {} {
    freshlog
    shx 0
    axes 0 {logx 1}
    shx 1
    wviewer::clear_history $::tok
    set ::a_log {}
    set ::a_said {}
  }
  set MXA {{3 6} {1e3 1e6}}
  set MXM {{3 6 {} {}} {1e3 1e6 {} {}}}
  mixedx
  set w0 [wins] ; set m0 [model]
  check "MX4 fixture: strip 0 with Log X (the powers 0 to 6), strip 1 linear (1 to 1e6), Shared X on, both automatic" \
    [list [logs] [same_wins [xw] {{0 6} {1 1e6}}] $m0] [list {{1 0} {0 0}} 1 [allauto]]
  set aw [axes 1 {x1 1k x2 1meg}]
  set A [wins]
  check "MX5 the card: X min 1k, X max 1meg typed in the dialog of the LINEAR strip: both strips show 1 kHz to 1 MHz, the logarithmic strip storing the powers 3 and 6 and the linear one 1e3 and 1e6 (handed the linear numbers, the logarithmic strip went blank); ONE step; the dialog of either strip reads 1e3 and 1e6" \
    [list [winfo exists $aw] [same_wins [xw] $MXA] [model] [depth] [lrange [axread 0] 0 1] [lrange [axread 1] 0 1]] \
    [list 0 1 $MXM {1 0} {1e3 1e6} {1e3 1e6}]
  set k1 [keyu]
  set wu [wins] ; set mu [model]
  set k2 [keyU]
  check "MX5 ...u: BOTH strips as before OK (what they show and what they store); U: both on 1 kHz to 1 MHz again, each in its own unit" \
    [list $k1 [same_wins $wu $w0] $mu $k2 [same_wins [xw] $MXA] [model] [depth]] [list ok 1 $m0 ok 1 $MXM {1 0}]
  mixedx
  set aw [axes 0 {x1 1k x2 1meg}]
  set wa [xw] ; set ma [model]
  check "MX6 the same typed in the dialog of the LOGARITHMIC strip: the same two windows and stored ranges; u: both as before" \
    [list [same_wins $wa $MXA] $ma [depth] [keyu] [same_wins [wins] $w0] [model]] [list 1 $MXM {1 0} ok 1 $m0]
  mixedx
  set aw [axes 1 {x1 0 x2 1k}]
  set msgz [axes_msg $aw]
  set upz [winfo exists $aw]
  pcall {wviewer::axes_cancel $tok}
  update
  set ::a_said {}
  set rz [list [pcall {wviewer::axes_apply $tok 1 {x1 0 x2 1k}}] [pcall {wviewer::apply_range $tok 1 0 1k {} {}}]]
  check "MX7 X min 0 typed for the linear strip: zero has no place on the logarithmic strip that shares the X, so the OK is refused whole: the dialog stays up with a sentence that names that strip, nothing moved on either strip, no step, no line; the two typed commands answer 0 with one sentence each" \
    [list $upz $msgz [expr {[wins] eq $w0}] [model] [depth] [zlines] $rz [llength $::a_said] \
          [string match "wviewer::axes_apply: x1 '0' cannot be an end of strip 0, which shares this X and is logarithmic: *Nothing was changed." [lindex $::a_said 0]]] \
    [list 1 {X min: '0' cannot be a limit of strip 0, which shares this X (Shared X Axis is on) and is logarithmic: such an axis has no zero and no negative values. Type a value above zero such as 1, 1k or 1meg, or leave the field blank for an automatic axis.} 1 $m0 {0 0} {} {0 0} 2 1]
  mixedx
  set aw [axes 1 {x1 2k}]
  set wa [xw] ; set da [depth]
  check "MX8 one end typed alone for the linear strip (X min 2k): both strips start at 2 kHz and keep the end they showed (the power log10(2e3) to 6, and 2e3 to 1e6); one step; u: both as before" \
    [list [same_wins $wa [list [list [expr {log10(2e3)}] 6] {2e3 1e6}]] $da [keyu] [same_wins [wins] $w0] [model]] [list 1 {1 0} ok 1 $m0]
  mixedx
  axes 1 {x1 1k x2 1meg}
  set S [wins] ; set mS [model]
  set aw [axes 0 {x1 {}}]
  set wa [xw] ; set ma [model] ; set da [depth]
  check "MX9 after that range, X min emptied in the dialog of the logarithmic strip: the start is automatic for the subwindow: both strips show their whole sweep, each keeps the other end in its own unit (6, and 1e6); one step; u: both on 1 kHz to 1 MHz again" \
    [list [same_wins $wa {{0 6} {1 1e6}}] $ma $da [keyu] [same_wins [wins] $S] [model]] [list 1 {{{} 6 {} {}} {{} 1e6 {} {}}} {2 0} ok 1 $mS]
  mixedx
  set r1 [pcall {wviewer::axes_apply $tok 1 {x1 10k x2 100k}}]
  set wA [xw]
  set r2 [pcall {wviewer::apply_range $tok 1 5k 50k {} {}}]
  set wB [xw]
  set r3 [pcall {wviewer::zoom_to $tok {1 {x1 2k x2 20k}}}]
  set wC [xw]
  check "MX10 the typed commands naming the linear strip: wviewer::axes_apply 10k to 100k, wviewer::apply_range 5k to 50k, wviewer::zoom_to 2k to 20k: each time the logarithmic strip shows the same window as powers" \
    [list $r1 $r2 $r3 [same_wins $wA {{4 5} {1e4 1e5}}] [same_wins $wB [list [list [expr {log10(5e3)}] [expr {log10(5e4)}]] {5e3 5e4}]] \
          [same_wins $wC [list [list [expr {log10(2e3)}] [expr {log10(2e4)}]] {2e3 2e4}]]] {1 1 1 1 1 1}
  # Shared X switched on while the logarithmic first strip is inside a box
  freshlog
  shx 0
  axes 0 {logx 1}
  pcall {wviewer::zoom_to $tok {0 {x1 100 x2 10k}}}
  shx 1
  ## (item V of the tenth round, issue 2082: the row said the linear strip
  ## below "takes that window, 100 to 1e4". The first strip's Log X is one the
  ## USER set (the dialog's tick over a result that is not an AC result), and
  ## the user's answer of 2026-12-08 hands such a strip's window to no strip
  ## whose kind nobody set. THE UNIT RULE OF THE ROW IS KEPT, the other way
  ## round: a first strip whose kind nobody set hands its window on, as powers
  ## to a logarithmic strip below it, not as its numbers.)
  check "MX11 Shared X switched on while the logarithmic first strip, whose Log X the user set, shows 100 Hz to 10 kHz (a zoom, the powers 2 to 4): the linear strip below, whose kind nobody set, is NOT handed that window and shows its whole sweep (issue 2082; before: it took the window, 100 to 1e4)" \
    [same_wins [xw] {{2 4} {1 1e6}}] 1
  shx 0
  freshlog
  shx 0
  axes 1 {logx 1}
  pcall {wviewer::zoom_to $tok {0 {x1 100 x2 10k}}}
  shx 1
  check "MX11 ...the unit rule holds as before where the FIRST strip's kind is nobody's: the linear first strip shows 100 Hz to 10 kHz (a zoom), Shared X switched on: the logarithmic strip below takes that window as the powers 2 to 4, not the values as powers" \
    [same_wins [xw] {{100 1e4} {2 4}}] 1
  shx 0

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
  check "AX29 with Shared X Axis on and nobody zoomed, an X range typed for the first strip: both strips show it, and BOTH keep the Y they showed (1 to 2): the strip that follows is not fitted again over the new X where the first is not (issue 1930: the range is written into every strip of the subwindow)" \
    [list [same_wins [wins] [lrepeat 2 {0.25 0.75 1.0 2.0}]] [model] [depth]] [list 1 {{0.25 0.75 {} {}} {0.25 0.75 {} {}}} {1 0}]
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
  puts "skip: AV* AX* AZ1 LX* SX* -- no display: the rows drive the real viewer's Axes dialog (run_suites.sh test_wave_axes_dialog_1927 without --nogui)"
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
