# test_ase_number_reader_decimal_1931.tcl -- issue 1931: ASE-L's reader of a
# number with a suffix takes the digits as decimal, and a number that is not
# finite is refused.
#
# The user's ruling of 2026-12-06 (the card "A number typed with a leading
# zero in an ASE-L form: 08u raises an error, 010u is read as 8u"): "The
# reader takes the digits as decimal. 08u is 8u, 010u is 10u, and a number
# that is not finite is refused with a sentence. One reader serves every
# ASE-L form, so the forms' tests run with it."
#
#   NR  the reader itself, ase::si_parse: zeros in front of the whole part,
#       spellings of other bases, values that are not finite, and the second
#       reader's whole list of spellings with the answer each had before this
#       issue wherever the issue does not change it.
#   NG  the forms' gate, ase::analysis_emit_check, on the Tran form's stop
#       time: no error out of it, a value that is not finite and a blank
#       inside a number refused in the form's own sentence (row W1 of
#       test_ase_form_buttons_in_view_1925 holds the form's width with it).
#   NS  what the deck carries and what the simulator reads: the card as
#       ASE-L writes it for `010u`, run on the simulator on PATH, and the last
#       time point read back. `skip:` when no ngspice is on PATH.
#   NF  the family: the readers of ASE-L that handed typed text to Tcl's own
#       number reader (ase::stimuli_num, ase::format_value,
#       ase::effective_same, the temperature field's check).
#   NV  the Waveform Viewer's reader beside it: one list to both, and the
#       differences that remain, each named.
#
# Runs on both arms: nothing here needs a display. NO ROW WAITS.
set ::autosave_backup 0
set fail 0
set npass 0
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
set scratch [test_scratch asenum1931]

if {[catch {

set sim  [pcall {ase::default_simulator}]
set sufs [pcall {ase::stat_suffixes}]
check_true "NR0 the reader reads with the suffix table of the simulator (its si_suffixes hook), and the table is not empty" \
  [expr {$sufs ne {} && ![string match ERR:* $sufs]}]

# the answer of the reader for `v`: `{ok <value>}` and so on, or `ERR:...`
proc rp {v} { pcall {ase::si_parse $v $::sufs} }
# 1 when the reader takes `v` as the number `want` (to twelve figures)
proc reads {v want} {
  set r [rp $v]
  if {[lindex $r 0] ni {ok warn} || [llength $r] < 2} { return "$v: $r" }
  set x [lindex $r 1]
  if {$want == 0} { return [expr {$x == 0 ? 1 : "$v: $x"}] }
  if {[catch {expr {abs($x - $want) <= 1e-12 * abs($want)}} same] || !$same} { return "$v: $x" }
  return 1
}

# ============================================================================
# NR* -- the reader
# ============================================================================
set got {}
foreach {v want} {
  08 8 010 10 09 9 007 7 00 0 000 0 -010 -10 +08 8
  08u 8e-6 010u 10e-6 09.5u 9.5e-6 -007.50u -7.5e-6 +08m 8e-3 0009k 9e3 0800m 0.8 01.5n 1.5e-9
  0.08 0.08 0.08u 0.08e-6 0e0 0 08e1 80 010e-1 1 1e08 1e8 1e010 1e10 1e-08u 1e-14
} { lappend got [reads $v $want] }
check "NR1 the digits are decimal whatever zeros lead them: 08 is 8, 010 is 10, 08u is 8 micro, 010u is 10 micro, -007.50u, 0009k, 08e1, 0.08, 00, 0e0 and the rest: each is taken, and as the decimal number it says" \
  $got [lrepeat [llength $got] 1]
check "NR1 ...no spelling with zeros in front raises an error out of the reader (08u did: Tcl took 08 for an octal number that is none)" \
  [lmap v {08 08u 09 09.5u 0009k +08m 0800m 08e1} { string match ERR:* [rp $v] }] {0 0 0 0 0 0 0 0}
check "NR2 a spelling of another base is no number to the reader, as before: 0x10, 0X1F, 0o17, 0b11, 0x10u, 0d10" \
  [lmap v {0x10 0X1F 0o17 0b11 0x10u 0d10} { lindex [rp $v] 0 }] {bad bad bad bad bad bad}
check "NR3 a value that is not finite is refused as that: 1e400 with either sign, 1e400u, and 1e308k (finite digits, a product that is not); the reader answered infinity for each before" \
  [lmap v {1e400 -1e400 +1e400 1e400u 1e308k} { rp $v }] [lrepeat 5 {bad notfinite}]
check "NR3 ...inf, nan and their signed forms are no number, as before; a value too small to hold is zero, as before" \
  [list [lmap v {inf -inf +inf nan -nan NaN Infinity} { rp $v }] [rp 1e-400]] [list [lrepeat 7 {bad notanumber}] {ok 0.0}]

# the second reader's whole list (verify_V.md, first look, section C), with
# the answer each spelling had BEFORE this issue. The seven it changes carry
# the new answer and are marked; nothing else may move.
set before {
  50u {ok 5e-5} 50U {ok 5e-5} 1m {ok 0.001} 1M {warn 0.001 caseM} 1meg {ok 1000000.0} 1MEG {ok 1000000.0} 1Meg {ok 1000000.0}
  2.5n {ok 2.5e-9} 1k {ok 1000.0} 1K {ok 1000.0} 3f {ok 3e-15} 4p {ok 4e-12} 5g {ok 5000000000.0} 6t {ok 6000000000000.0}
  7mil {ok 0.0001778} 1e-6 {ok 1e-6} 1e-6u {ok 1e-12} .5u {ok 5e-7} 5.u {bad unknownsuffix} -3m {ok -0.003} +3m {ok 0.003}
  50us {ok 5e-5} 10mV {ok 0.01} 2V {bad unknownsuffix} 1s {bad unknownsuffix} 1ms {ok 0.001} u {bad notanumber}
  {1 u} {ok 1e-6} 1,5m {bad unknownsuffix} 1_000 {bad unknownsuffix} 0x10 {bad unknownsuffix}
  inf {bad notanumber} nan {bad notanumber} NaN {bad notanumber} -inf {bad notanumber} {} {bad empty} { } {bad empty}
  1e-400 {ok 0.0} 1d3 {bad unknownsuffix} 1E3 {ok 1000.0} 1a {ok 1e-18} 1x {bad unknownsuffix} 0u {ok 0.0} -0 {ok -0.0}
  1e5meg {ok 100000000000.0} 1.5e3k {ok 1500000.0} 09.5u {ok 9.5e-6} 0.08u {ok 8e-8} 00 {ok 0.0} 1e08 {ok 100000000.0}
  1e010 {ok 10000000000.0} 1e-08u {ok 1e-14} 1mm {ok 0.001} 1mu {ok 0.001} {50u } {ok 5e-5} { 50u} {ok 5e-5}
  1e {bad unknownsuffix} 1e+ {bad unknownsuffix} 1.2.3 {bad unknownsuffix} --1 {bad notanumber} 1u2 {ok 1e-6} 5. {bad unknownsuffix}
}
set changed {
  010 {ok 10.0} 08 {ok 8.0} 08u {ok 8e-6} 010u {ok 1e-5} 1e400 {bad notfinite} 1e400u {bad notfinite} 1e308k {bad notfinite}
}
set moved {}
foreach {v want} $before {
  set r [rp $v]
  if {[lindex $r 0] ne [lindex $want 0]} { lappend moved "$v: $r" ; continue }
  if {[lindex $want 0] eq {bad}} { if {$r ne $want} { lappend moved "$v: $r" } ; continue }
  if {[lindex $r 2] ne [lindex $want 2]} { lappend moved "$v: $r" ; continue }
  set x [lindex $r 1] ; set y [lindex $want 1]
  if {$y == 0} { if {$x != 0} { lappend moved "$v: $r" } ; continue }
  if {abs($x - $y) > 1e-12 * abs($y)} { lappend moved "$v: $r" }
}
check "NR4 nothing else about what the reader takes changed: the second reader's whole list of spellings, less the seven of this issue, answers what it answered before (suffixes, a capital M marked, a unit after a suffix, a blank, what is refused and as what)" \
  $moved {}
set got {}
foreach {v want} $changed {
  set r [rp $v]
  if {[lindex $want 0] eq {bad}} { lappend got [expr {$r eq $want ? 1 : "$v: $r"}] } else { lappend got [reads $v [lindex $want 1]] }
}
check "NR4 ...and the seven of that list this issue changes: 010 is 10, 08 is 8, 08u is 8 micro, 010u is 10 micro, 1e400, 1e400u and 1e308k are refused as not finite" \
  $got {1 1 1 1 1 1 1}
check "NR5 ase::si_decimal takes the zeros off the whole part of a plain decimal number and leaves every other text as it is" \
  [lmap v {08 010 -007.50 +010 00 0 0.08 00.5 0e0 08e1 .5 0x10 08u abc {}} { pcall {ase::si_decimal $v} }] \
  {8 10 -7.50 +10 0 0 0.08 0.5 0e0 8e1 .5 0x10 08u abc {}}

# ============================================================================
# NG* -- the forms' gate on the Tran form's stop time
# ============================================================================
proc gate {stop} { pcall {ase::analysis_emit_check $::sim [dict create type tran enabled 1 stop $stop step 1u]} }
check "NG1 the Tran form's gate with a stop time written with zeros in front (08u, 09u, 010u, 0200u): no offence and no error out of it (08u raised a Tcl error out of OK, with the form left up and no sentence in it)" \
  [lmap v {08u 09u 010u 0200u 200u} { gate $v }] {{} {} {} {} {}}
check "NG2 ...a stop time that is not finite is refused in the form's own sentence, the one it has for any text that is no number, with the field named (1e400 passed the gate before and reached the deck)" \
  [list [gate 1e400] [gate 1e308k]] \
  [list {{fill stop {cannot read '1e400' as a number for 'Stop time (s)'}}} \
        {{fill stop {cannot read '1e308k' as a number for 'Stop time (s)'}}}]
check "NG2 ...inf, a spelling of another base and a unit with no suffix are refused in the sentence the form always had" \
  [list [gate inf] [gate 0x10] [gate 2V]] \
  [list {{fill stop {cannot read 'inf' as a number for 'Stop time (s)'}}} {{fill stop {cannot read '0x10' as a number for 'Stop time (s)'}}} \
        {{fill stop {cannot read '2V' as a number for 'Stop time (s)'}}}]
check "NG3 ...a blank inside the number (50 u) is refused there too: the reader takes it as 50 micro, the deck would carry two words, and the simulator stops on them (measured: the one spelling in which the two differed)" \
  [gate {50 u}] {{fill stop {cannot read '50 u' as a number for 'Stop time (s)'}}}

# ============================================================================
# NS* -- the deck's text and what the simulator runs
# ============================================================================
set cards [pcall {ase::analysis_cards $sim [dict create type tran enabled 1 stop 010u step 10n]}]
set tran {}
foreach c $cards { if {[regexp -nocase {^\s*\.?tran\s} [lindex $c 1]]} { set tran [string trim [lindex $c 1]] } }
check "NS1 the card ASE-L writes for a stop time typed 010u carries the text as typed, and ASE-L's own reading of that text is ten micro" \
  [list $tran [reads 010u 10e-6]] {{tran 10n 010u} 1}
set ng [auto_execok ngspice]
set to [auto_execok timeout]
if {$ng eq {} || $to eq {}} {
  puts "skip: NS2 -- no ngspice (or no timeout) on PATH: what the simulator runs for `tran 10n 010u` is not read back"
} else {
  set got {}
  foreach stop {010u 08u} {
    set deck [file join $scratch "t_$stop.cir"]
    set f [open $deck w]
    puts $f "* issue 1931: the stop time as the deck carries it\nv1 a 0 dc 1\nr1 a b 1k\nc1 b 0 1n\n.[lindex [split $tran] 0] 10n $stop\n.control\nrun\nlet last = time\[length(time)-1\]\nset numdgt=12\nprint last\n.endc\n.end"
    close $f
    set o {}
    catch {exec {*}$to 120 {*}$ng -b $deck 2>@1} o
    set last {}
    regexp {last = (\S+)} $o -> last
    if {[string is double -strict $last]} { lappend got [format %.6g $last] } else { lappend got "NO LAST TIME: [string range $o end-200 end]" }
  }
  check "NS2 ...and the simulator on PATH, given that card, runs to the same stop time: 010u ends at 1e-05 and 08u at 8e-06 (before, ASE-L read 010u as eight micro while the run went to ten)" \
    $got {1e-05 8e-06}
}

# ============================================================================
# NF* -- the family
# ============================================================================
proc near {x y} { expr {[string is double -strict $x] && abs($x - $y) <= 1e-12 * abs($y) ? 1 : $x} }
check "NF1 ase::stimuli_num (the fields of the noise sources) with the simulator's table: 08 and 010 are 8 and 10, 08u and 010u their micro; 0x10, 1e400 and inf are no number" \
  [list [near [pcall {ase::stimuli_num $sim 08}] 8] [near [pcall {ase::stimuli_num $sim 010}] 10] [near [pcall {ase::stimuli_num $sim 08u}] 8e-6] \
        [near [pcall {ase::stimuli_num $sim 010u}] 10e-6] [pcall {ase::stimuli_num $sim 0x10}] [pcall {ase::stimuli_num $sim 1e400}] [pcall {ase::stimuli_num $sim inf}]] \
  {1 1 1 1 {} {} {}}
check "NF1 ...and for a simulator that declares no table, where a plain number alone reads: 08 is 8 (it was no number), 010 is 10 (it was 8), and 0x10, 1e400 and inf are no number (they were 16 and infinity)" \
  [lmap v {08 010 1e3 0x10 1e400 inf 08u} { pcall {ase::stimuli_num __no_such_simulator_1931 $v} }] {8.0 10.0 1000.0 {} {} {} {}}
set ::ase_eng_notation 1
check "NF2 ase::format_value, what ASE-L shows for a value with engineering notation on: 010 is shown as 10 and 08 as 8 (it showed 8 for 010, the octal reading, beside a deck that says ten)" \
  [lmap v {010 08 0010 -010 1000 0.010} { pcall {ase::format_value $v} }] {10 8 10 -10 1k 10m}
check "NF3 ase::effective_same, a value as typed against the one the simulator reports: 010 is the same as 10 and 08 as 8, and 010 is not 8" \
  [lmap {a b} {010 10 08 8 010 8 7 7.000000 GEAR gear} { pcall {ase::effective_same $a $b} }] {1 1 0 1 1}
check "NF4 ase::si_plain_ok, the check of a field that holds one plain number (the temperature): 08 and 010 are numbers; 0x10, inf, 1e400, a suffix and a blank are not (Tcl's own test said no to 08 and yes to 0x10, inf and 1e400)" \
  [lmap v {27 08 010 -040 27.5 1e2 0x10 inf nan 1e400 2k {} { 27}} { pcall {ase::si_plain_ok $v} }] {1 1 1 1 1 1 0 0 0 0 0 0 0}

# the temperature: the check of the deck's renderer, and the toolbar's field
set render [pcall {ase::backend_hook $sim render_deck}]
set nl "* issue 1931\nr1 a 0 1k\n.GLOBAL GND\n.end\n"
proc deck_temp {T} {
  set st [ase::state_default]
  dict set st design {lib aselib cell num1931 view schematic}
  dict set st rundir $::scratch
  dict set st analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 0}}
  dict set st temperature $T
  if {[catch {$::render $st $::nl} d]} { return "ERR:$d" }
  set o {}
  foreach l [split $d \n] { if {[regexp {^\.temp } $l]} { lappend o $l } }
  return $o
}
check "NF5 the deck's own check of the temperature: 27, 08 and 010 go into the deck as typed (the simulator reads 8 and 10 there; Tcl's own test refused 08 with 'temperature must be numeric'), and 0x10, inf and 1e400 are refused in that sentence (it let them into the deck)" \
  [list [deck_temp 27] [deck_temp 08] [deck_temp 010] \
        [lmap v {0x10 inf 1e400} { string match {ERR:ase: temperature must be numeric*} [deck_temp $v] }]] \
  {{{.temp 27}} {{.temp 08}} {{.temp 010}} {1 1 1}}
check_true "NF5 ...and the toolbar's temperature field asks the same check before it stores what was typed (read in its proc; the field was driven by hand for the receipt)" \
  [expr {[string first {ase::si_plain_ok $v} [pcall {info body ase::ui::temp_commit}]] >= 0}]

# ============================================================================
# NV* -- the Waveform Viewer's reader beside the forms' reader
# ============================================================================
set both {010 010u 08 08u 09.5u 0.08u 00 007 -010 0009k 1e400 -1e400 1e400u 1e308k inf nan 0x10 0b11 50u 1M 1meg 2V}
set diff {}
foreach v $both {
  set a [pcall {wviewer::num_read $v $sufs}]
  set b [rp $v]
  set ta [expr {[lindex $a 0] in {ok warn}}]
  set tb [expr {[lindex $b 0] in {ok warn} && [llength $b] >= 2}]
  if {$ta != $tb} { lappend diff "$v: viewer {$a} forms {$b}" ; continue }
  if {!$ta} { continue }
  set x [lindex $a 1] ; set y [lindex $b 1]
  if {$y == 0} { if {$x != 0} { lappend diff "$v: viewer $x forms $y" } ; continue }
  if {[catch {expr {abs($x - $y) > 1e-12 * abs($y)}} off] || $off} { lappend diff "$v: viewer $x forms $y" }
}
check "NV1 one list to both readers, the viewer's (wviewer::num_read) and the forms' (ase::si_parse): zeros in front, values that are not finite and other bases are read alike by the two now: taken by both as the same number, or refused by both" \
  $diff {}
check "NV2 the differences that remain, each named: a blank inside or around the value is taken by the forms' reader and refused by the viewer (the forms' gate refuses a blank inside: NG3); a plain number that ends in its point (5.) is taken by the viewer (issue 1922) and refused by the forms' reader" \
  [list [lmap v {{50 u} { 50u} {50u }} { list [lindex [pcall {wviewer::num_read $v $sufs}] 0] [lindex [rp $v] 0] }] \
        [list [pcall {wviewer::num_read 5. $sufs}] [lindex [rp 5.] 0]]] \
  {{{bad ok} {bad ok} {bad ok}} {{ok 5.} bad}}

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
