## test_opa_mismatch_sigma_2282.tcl -- the OP Analyzer's row sigma(dVGS): the
## mismatch of two transistors of one size, from the model's mismatch terms
## (issue 2282; doc/claude/specs/op_analyzer.md, section 3.8).
##
##   tests/headless/run_suites.sh [--nogui|--logdir] test_opa_mismatch_sigma_2282
##
## Band M reads models as text and needs nothing; rows R (the floor under the
## figure, the gate tied to the drain) and K (the knob W*L) work on currents
## and inputs written by hand. Band S needs a real ngspice,
## `stdbuf`, `mkfifo` and the sky130 models of this tree, and runs once per
## simulator it finds: the one ASE-L would run, the stock one in /usr/bin when
## that is another program, and the one OPA_TEST_NGSPICE names. Band W needs a
## display. Where one of those is missing each row prints a `skip:` line that
## names it. Rows Q2315 are issue 2315's (where the operating point's tall tip
## goes when the screen has no room beside the window, and the tip after a
## right-click menu): on the rule alone, and in the window with the display's
## real pointer.

set fail 0; set npass 0; set ran {}
proc check {name got exp} {
  global fail npass ran
  lappend ran [lindex $name 0]
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc skip {name why} { puts "skip: $name -- $why" }
proc relerr {a b} {
  if {![string is double -strict $a] || ![string is double -strict $b] || $b == 0} { return 1e9 }
  return [expr {abs($a - $b) / abs($b)}]
}

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch opa_mismatch_2282]
if {[info commands ::opa::new] eq {}} {
  source [file join $repo src opserver.tcl]
  source [file join $repo src opa.tcl]
}
## A solve may take seconds on a machine that is busy with other work (see
## test_opa_engine.tcl).
set ::opa::solve_timeout_ms 60000
## The saved decks of the fixtures stay in this suite's own folder.
set ::opa::cache_root [file join $scratch saved_decks]

## ------------------------------------------------------------ the fixtures
set C [file join $repo sky130A models libs.tech combined]
set NFET [file join $C continuous models_fet sky130_fd_pr__nfet_01v8.spice]
set PFET [file join $C continuous models_fet sky130_fd_pr__pfet_01v8.spice]
## A model library that reads only what the two MOS models of this suite need.
## `tt_mm` is the corner in which the PDK itself switches its mismatch terms on.
proc write_lib {path nfet} {
  global C PFET
  set f [open $path w]
  foreach {sec par mm} {tt tt 0 ss ss 0 tt_mm tt 1} {
    puts $f ".lib $sec"
    foreach p [list MC_MM_SWITCH=$mm MC_PR_SWITCH=0 corner_factor=1 process_mc_factor=1 mismatch_factor=1] { puts $f ".param $p" }
    foreach inc [list continuous/parameters_fet_$par.spice continuous/parameters_res_nom.spice \
                     continuous/parameters_cap_nom.spice continuous/models_global.spice] {
      puts $f ".include [file join $C $inc]"
    }
    puts $f ".include $nfet"
    puts $f ".include $PFET"
    puts $f ".include [file join $C corners $par.spice]"
    puts $f ".endl"
  }
  close $f
}
set tiny [file join $scratch two_fets.lib.spice]
set have_text [expr {[file exists $NFET] && [file exists $PFET]}]
if {$have_text} { write_lib $tiny $NFET }
## Two threads for every ngspice of this suite: the machine is shared.
set initfile [file join $scratch spiceinit]
set f [open $initfile w]; puts $f "set num_threads=2"; close $f

set FMT "@spiceprefix@name @pinlist sky130_fd_pr__@model L=@L W=@W\n+ nf=@nf ad=@ad as=@as pd=@pd ps=@ps\n+ nrd=@nrd nrs=@nrs sa=@sa sb=@sb sd=@sd \n+ mult=@mult m=@mult"
set PROPS [dict create \
  ad {"expr('int((@nf + 1)/2) * @W / @nf * 0.29')"} as {"expr('int((@nf + 2)/2) * @W / @nf * 0.29')"} \
  pd {"expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"} ps {"expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"} \
  nrd {"expr('0.29 / @W ')"} nrs {"expr('0.29 / @W ')"} sa 0 sb 0 sd 0]
set T [opa::tokenize_format $FMT]
proc ctx_fet {type dir W L {over {}}} {
  global T PROPS tiny initfile
  set n [expr {$type eq {nmos} ? {nfet_01v8} : {pfet_01v8}}]
  set vg [expr {$type eq {nmos} ? 0.4 : 0.8}]
  set c [dict create inst M1 cell sky130_fd_pr/$n type $type sgn [expr {$type eq {nmos} ? 1 : -1}] \
    model sky130_fd_pr__$n devpath m.xm1.msky130_fd_pr__$n \
    knobs [list [list W len $W] [list L len $L] {nf count 1} {mult count 1}] \
    kv [dict get $T kv] props $PROPS head [list ".lib $tiny tt"] \
    pre {} temp 27 exe ngspice args {} dir $dir corner tt initfile $initfile \
    bias [list vgs $vg vds 0.9 vbs 0] sim {} simnote {no simulation} \
    limits {W {0.42 1010 nf} L {0.15 20.2 {}}} grid 0.005 imax_per_w 2e-3 \
    toplist {id gm gds vgs vth vds vdss}]
  return [dict merge $c $over]
}
proc out {id name} {
  set o [opa::outputs $id]
  return [expr {[dict exists $o $name] ? [dict get $o $name] : {}}]
}
## What the PDK's own text gives for the standard deviation of the threshold
## shift of ONE device, times the root of two: the coefficient of
## models_global.spice over the root of the area, and for the nfet the three
## size factors its sub-circuit multiplies the shift by. The row equals it
## where a threshold shift moves the gate voltage one for one: a long and wide
## device at a low current.
proc hand {type W L} {
  if {$type eq {nmos}} {
    return [expr {sqrt(2) * 3.356e-3 / sqrt($L * $W) * (0.008*8/$L + 0.992) * (0.035*7/$W + 0.965) * (0.001*56/($W*$L) + 0.999)}]
  }
  return [expr {sqrt(2) * 5.856e-3 / sqrt($L * $W)}]
}

## ------------------------------------------------- M: the row and the model text
set id [opa::new [ctx_fet nmos [file join $scratch nosrv] 1 0.15]]
set ::opa::A($id,params) {id gm gds vth vdsat vgs vds cgg}
check {M1 the row of the matched pair is the first of the computed rows, straight after the summary rows at the top} \
  [list [lmap r [lrange [opa::rows $id] 6 8] {join $r :}] [opa::label dvgs_sigma] [opa::output_kind dvgs_sigma]] \
  {{vdsat:top dvgs_sigma:calc vgst:calc} sigma(dVGS) other}
set ::opa::A($id,state) ready
set ::opa::A($id,out) [dict create id 38.6e-6 dvgs_sigma 6.714e-3]
check {M2 a figure is written in millivolts as the window writes a small quantity, and the words stand beside it} \
  [list [opa::cell $id dvgs_sigma now] [opa::row_note $id dvgs_sigma] [opa::row_note $id id] [lindex [opa::mm_note $id] 1]] \
  {6.71m {2 FETs eq size} {} {}}
set ::opa::A($id,out) [dict create id 38.6e-6]
dict set ::opa::A($id,mm) short "no mismatch model"
dict set ::opa::A($id,mm) why "the model x applies no mismatch term: there is no figure to give"
check {M3 a row without a figure gives no number and says why in words} \
  [list [opa::cell $id dvgs_sigma now] [opa::row_note $id dvgs_sigma] [lindex [opa::mm_note $id] 1]] \
  {{} {no mismatch model} {the model x applies no mismatch term: there is no figure to give}}
## the arithmetic of the figure, on currents written by hand: the gate a
## millivolt up and down moves the current by 1 %, so gm is 1e-5; a tenth of a
## standard deviation of the one draw moves it by 0.2 % each way, which is
## 0.2 mV of gate voltage, 2 mV for the whole deviation, times the root of two
## (issue 2282, the gate tied to the drain: the answer ends with the two twins
## whose drain is a step up and down, here 0.5 % of the current each way)
set DR1 "i(vd5) = 1.005e-06\ni(vd6) = 9.95e-07\n"
dict set ::opa::A($id,mm) plan [dict create n 1]
set ans [dict create ok 1 errors 0 stderr {} why {} reply "i(vd1) = 1.01e-06\ni(vd2) = 9.9e-07\ni(vd3) = 1.002e-06\ni(vd4) = 9.98e-07\n$DR1"]
set ans_one $ans
set r [opa::_mm_figure $id {} $ans]
check {M4 the figure is the gate voltage each draw is worth at the same current, root-sum-squared, times the root of two for the pair} \
  [list [dict exists $r value] [expr {[dict exists $r value] && [relerr [dict get $r value] [expr {sqrt(2) * 2e-3}]] < 1e-9}]] {1 1}
dict set ::opa::A($id,mm) plan [dict create n 2]
set ans [dict create ok 1 errors 0 stderr {} why {} reply "i(vd1) = 1.01e-06\ni(vd2) = 9.9e-07\ni(vd3) = 1.003e-06\ni(vd4) = 9.97e-07\ni(vd5) = 9.96e-07\ni(vd6) = 1.004e-06\ni(vd7) = 1.005e-06\ni(vd8) = 9.95e-07\n"]
set r [opa::_mm_figure $id {} $ans]
check {M4b two draws add as squares: 3 mV and 4 mV are 5 mV, times the root of two} \
  [expr {[dict exists $r value] && [relerr [dict get $r value] [expr {sqrt(2) * 5e-3}]] < 1e-9}] 1
set ans [dict create ok 1 errors 0 stderr {} why {} reply "i(vd1) = 1e-06\ni(vd2) = 1e-06\ni(vd3) = 1.002e-06\ni(vd4) = 9.98e-07\n$DR1"]
set r [opa::_mm_figure $id {} $ans]
dict set ::opa::A($id,mm) plan [dict create n 1]
set r [opa::_mm_figure $id {} $ans]
set ans0 [dict create ok 1 errors 0 stderr {} why {} reply "i(vd1) = 1.01e-06\ni(vd2) = 9.9e-07\ni(vd3) = 1e-06\ni(vd4) = 1e-06\n$DR1"]
set r0 [opa::_mm_figure $id {} $ans0]
check {M4c a gate that moves no current, and draws that move nothing, give words and no number} \
  [list [dict exists $r value] [dict get $r short] [dict exists $r0 value] [dict get $r0 short]] \
  {0 {not worked out} 0 {no mismatch here}}
## No figure where the gate does not move the current. The currents are the
## ones the twins of the tree's nfet 1/0.15 answered on the user's ngspice
## build: at VDS = 0 (every one of them rounding noise, 1e-32 A and less), and
## at VGS = 0, VDS = 0.9 V (93 fA of channel current under 0.9 pA of leak: the
## gate's two millivolts still move the current by 4.9 fA, and the figure is
## the one a Monte Carlo run supports).
dict set ::opa::A($id,mm) plan [dict create n 1]
set ansz [dict create ok 1 errors 0 stderr {} why {} reply "i(vd1) = -4.42561178664e-33\ni(vd2) = -1.55770568401e-33\ni(vd3) = -1.13823663299e-32\ni(vd4) = 2.236211882475e-32\ni(vd5) = -2.27e-07\ni(vd6) = 2.27e-07\n"]
set rz [opa::_mm_figure $id {} $ansz]
set answ [dict create ok 1 errors 0 stderr {} why {} reply "i(vd1) = -9.96928234409e-13\ni(vd2) = -9.92074478123e-13\ni(vd3) = -9.89627650660e-13\ni(vd4) = -9.99576289795e-13\ni(vd5) = -9.9e-13\ni(vd6) = -9.9e-13\n"]
set rw [opa::_mm_figure $id {} $answ]
check {R1a the drain at 0 V: the twins' currents are the simulator's rounding noise, and the row gives the words of a gate that does not move the drain current, no number} \
  [list [dict exists $rz value] [expr {[dict exists $rz short] ? [dict get $rz short] : {}}] \
        [expr {[dict exists $rz why] && [string match {*the gate does not move the drain current there} [dict get $rz why]]}]] \
  {0 {not worked out} 1}
check {R1b the floor is a change of a twin's current of 1 fA for the gate's step: 4.9 fA at VGS = 0 still gives its figure (28.99 mV), and the same currents a tenth as large give words} \
  [list $::opa::mm_floor [dict exists $rw value] [expr {[dict exists $rw value] && [relerr [dict get $rw value] 28.987e-3] < 2e-3}] \
        [dict exists [opa::_mm_figure $id {} [dict create ok 1 errors 0 stderr {} why {} reply "i(vd1) = -9.96928234409e-14\ni(vd2) = -9.92074478123e-14\ni(vd3) = -9.89627650660e-14\ni(vd4) = -9.99576289795e-14\ni(vd5) = -9.9e-14\ni(vd6) = -9.9e-14\n"]] value]] \
  {1e-15 1 1 0}
## A wide device: the rounding of a twin's current grows with the width (on a
## device of 1000 um in all the change of 4.3 fA below was rounding, and gave
## 2.83 mV where the figure is 0.53 mV), and so does the floor: the same part
## of the most current the width carries.
set anb [dict create ok 1 errors 0 stderr {} why {} reply "i(vd1) = -1.0033e-11\ni(vd2) = -1.0028693e-11\ni(vd3) = -1.0031e-11\ni(vd4) = -1.00301e-11\ni(vd5) = -1.003e-11\ni(vd6) = -1.003e-11\n"]
set wide [dict merge [opa::inputs $id] {W 100 mult 10}]
check {R1c the floor grows with the device's width: a change of 4.3 fA for the gate's step gives a figure on the device of 1 um and words on one of 1000 um in all, where it is of the size of the rounding} \
  [list [expr {[opa::total_width $id $wide] == 1000}] [dict exists [opa::_mm_figure $id [opa::inputs $id] $anb] value] \
        [dict exists [opa::_mm_figure $id $wide $anb] value] \
        [expr {[dict exists [opa::_mm_figure $id $wide $anb] short] ? [dict get [opa::_mm_figure $id $wide $anb] short] : {}}]] \
  {1 1 0 {not worked out}}
## The gate tied to the drain: the row is for two diode-connected transistors.
## In the currents of row M4 the gate's step moves the current by 1 % each way
## and the drain's by 0.5 %: a draw's current is taken up by both, so the
## figure is two thirds of the one with the drains held.
set rt [opa::_mm_figure $id {diode 1} $ans_one]
set ru [opa::_mm_figure $id {diode 0} $ans_one]
check {R2a with the gate tied to the drain each draw's current is divided by the transconductance and the drain conductance together (two thirds of row M4's figure here); without the tie the figure is row M4's} \
  [list [expr {[dict exists $rt value] && [relerr [dict get $rt value] [expr {sqrt(2) * 2e-3 * 2.0 / 3.0}]] < 1e-9}] \
        [expr {[dict exists $ru value] && [relerr [dict get $ru value] [expr {sqrt(2) * 2e-3}]] < 1e-9}]] {1 1}
## the knob W*L: the width and the length together
check {K1 the knobs: the sizes and counts, then W*L (the area at the W/L kept), then the one of VGS and ID that is given, and VDS} \
  [list [opa::design_knobs $id] [opa::input_label $id W*L] [opa::design_knob $id]] {{W L nf mult W*L vgs vds} W*L {}}
set ::opa::A($id,state) failed
set ::opa::A($id,out) [dict create id 38.6e-6 dvgs_sigma 6.714e-3]
opa::design_on $id dvgs_sigma W*L 3e-3
check {K2 with W*L chosen the knob is W and the length follows it: neither is the user's to set; at the width it was chosen at the length is the one it had, elsewhere the same W/L on the size grid} \
  [list [dict get [opa::design $id] knob] [opa::design_knob $id] [opa::is_given $id W] [opa::is_given $id L] [opa::is_given $id nf] \
        [opa::_tied $id 1] [opa::_tied $id 2] [opa::_tied $id 1.03] [list [catch {opa::set_input $id L 0.5} e] $e]] \
  {W W*L 0 0 1 0.15 0.3 0.155 {1 {L is found by the tool right now; it cannot be set}}}
check {K3 the width stays where the length that follows it is inside the length's limits (0.15 to 20.2 at W/L 1/0.15)} \
  [opa::knob_range $id W [opa::inputs $id]] {1 134.665}
opa::design_on $id dvgs_sigma W 3e-3
set k4 [list [opa::design_knob $id] [opa::is_given $id L] [opa::_tied $id 2] [opa::knob_range $id W [opa::inputs $id]]]
opa::design_on $id dvgs_sigma W*L 3e-3
opa::design_off $id
check {K4 with the knob W alone, and with design mode off, the length is the user's again and the width has its own limits} \
  [list $k4 [opa::design_knob $id] [opa::is_given $id L] [opa::_tied $id 2]] {{W 1 {} {0.42 1010}} W 1 {}}
opa::destroy $id

if {!$have_text} {
  foreach r {M5 M5b M6 M7 M8 M9 M10 M11 M12 M13 M14 M15} { skip $r "needs the sky130 models of this tree ($NFET)" }
} else {
  set c [ctx_fet nmos [file join $scratch nosrv2] 1 0.15]
  set plan [opa::mm_scan $c]
  set txt [expr {[dict exists $plan text] ? [dict get $plan text] : {}}]
  set live {}
  foreach line [split $txt \n] { if {![regexp {^\s*\*} $line]} { lappend live $line } }
  set live [join $live \n]
  check {M5 the tree's nfet: one random draw in its sub-circuit, found through the library's own include lines} \
    [list [dict get $plan n] [expr {[dict exists $plan name] ? [dict get $plan name] : {}}] [dict exists $plan why]] \
    {1 opamm_sky130_fd_pr__nfet_01v8 0}
  check {M5b the copy has that draw as a parameter that is 0 unless a twin sets it, no draw left, the PDK's switch taken as on, and another name} \
    [list [regexp -nocase {agauss} $live] [regexp -nocase {mc_mm_switch} $live] [regexp -line {^\.param opamm_1=0$} $live] \
          [regexp {\*1\*\(\(0\)\+\(1\.0\)/\(1\)\*opamm_1\)/sqrt\(l\*w\*mult\)} $live] \
          [regexp -line -nocase {^\.subckt\s+opamm_sky130_fd_pr__nfet_01v8\s} $live] [regexp -line {^\.ends$} $live]] \
    {0 0 1 1 1 1}
  set dk [opa::mm_deck $c {W 1 L 0.15 nf 1 mult 1} $plan]
  ## (issue 2282, the gate tied to the drain: two more twins, the last ones,
  ## with the drain a step up and down; the count of twins was four)
  check {M6 the twins: two with the gate a step up and down, two with the draw a tenth of a deviation up and down, two with the drain a step up and down, every drain on a source that reads its current} \
    [list [expr {[regexp -all -line {^XM[0-9]+ d[0-9]+ (gp|gn|gx) 0 b opamm_sky130_fd_pr__nfet_01v8 } $dk] - 2}] \
          [regexp -line {^XM5 d5 gx 0 b \S+ .* m=\{p_m\}$} $dk] [regexp -line {^XM6 d6 gx 0 b \S+ .* m=\{p_m\}$} $dk] \
          [regexp -line {^VD5 d5 dref 0?\.001$|^VD5 d5 dref 1e-0?3$} $dk] [regexp -line {^VD6 d6 dref -0?\.001$|^VD6 d6 dref -1e-0?3$} $dk] \
          [regexp -line {^XM[56] .*opamm_1=} $dk] \
          [regexp -line {^XM1 d1 gp 0 b \S+ .* m=\{p_m\}$} $dk] [regexp -line {^XM2 d2 gn 0 b \S+ .* m=\{p_m\}$} $dk] \
          [regexp -line {^XM3 d3 gx 0 b \S+ .* opamm_1=0\.1$} $dk] [regexp -line {^XM4 d4 gx 0 b \S+ .* opamm_1=-0\.1$} $dk] \
          [regexp -all -line {^VD[0-9]+ d[0-9]+ dref 0$} $dk] [regexp -line {^VGP gp gx 0?\.001$|^VGP gp gx 1e-0?3$} $dk] \
          [regexp -line "^\\.lib [string map {. \\.} $tiny] tt\$" $dk]] \
    {4 1 1 1 1 0 1 1 1 1 4 1 1}
  ## models written for these rows: the tree's nfet with its draw taken out,
  ## written another way, twice, and inside a sub-circuit it calls
  proc model_with {name edit} {
    global NFET scratch
    set f [open $NFET r]; set t [read $f]; close $f
    set t [{*}$edit $t]
    set p [file join $scratch $name.spice]
    set f [open $p w]; puts -nonewline $f $t; close $f
    return $p
  }
  proc scan_of {file} {
    global scratch
    set lib [file join $scratch [file rootname [file tail $file]].lib.spice]
    write_lib $lib $file
    set c [ctx_fet nmos [file join $scratch nosrv3] 1 0.15 [list head [list ".lib $lib tt"]]]
    set p [opa::mm_scan $c]
    return [list [dict get $p n] [expr {[dict exists $p short] ? [dict get $p short] : {}}] \
                 [expr {[dict exists $p why] ? [dict get $p why] : {}}] $lib]
  }
  set DRAW {AGAUSS(0,1.0,1)}
  set f_none [model_with nfet_nodraw [list string map [list "*mismatch_factor*MC_MM_SWITCH*$DRAW/sqrt(l*w*mult)" "*0"]]]
  check {M7 a model whose sub-circuit makes no draw: no figure, and the words say that the model has no mismatch} \
    [lrange [scan_of $f_none] 0 2] \
    {0 {no mismatch model} {the model sky130_fd_pr__nfet_01v8 applies no mismatch term: there is no figure to give}}
  set f_other [model_with nfet_gauss [list string map [list $DRAW {GAUSS(0,0.1,1)}]]]
  set f_deep [model_with nfet_deep [list string map [list $DRAW {AGAUSS(0,(1.0),1)}]]]
  check {M8 a draw written with another function, or in a form that is not three plain values, is not stepped: words, no figure} \
    [list [lrange [scan_of $f_other] 0 1] [regexp {with gauss\(\) in a form the OP Analyzer does not step} [lindex [scan_of $f_other] 2]] \
          [lrange [scan_of $f_deep] 0 1]] \
    {{0 {mismatch model not read}} 1 {0 {mismatch model not read}}}
  set f_two [model_with nfet_two [list string map [list "$DRAW/sqrt(l*w*mult)" "($DRAW+0.5*$DRAW)/sqrt(l*w*mult)"]]]
  set lib2 [lindex [scan_of $f_two] 3]
  set p2 [opa::mm_scan [ctx_fet nmos [file join $scratch nosrv3] 1 0.15 [list head [list ".lib $lib2 tt"]]]]
  check {M9 two draws are two parameters, each its own} \
    [list [dict get $p2 n] [regexp -line {^\.param opamm_1=0 opamm_2=0$} [dict get $p2 text]] \
          [regexp {opamm_1\)\+0\.5\*\(\(0\)\+\(1\.0\)/\(1\)\*opamm_2\)\)/sqrt} [dict get $p2 text]]] {2 1 1}
  set f_nest [model_with nfet_nest [list apply {{t} {
    regsub -line {^(Msky130_fd_pr__nfet_01v8 )} $t "Xinner d g s b some_other_subckt\n\\1" t
    return $t
  }}]]
  check {M10 a model that calls another sub-circuit, and a model the libraries do not hold, are not read: words, no figure} \
    [list [lrange [scan_of $f_nest] 0 1] \
          [lrange [dict values [opa::mm_scan [ctx_fet nmos [file join $scratch nosrv3] 1 0.15 {model no_such_model}]]] 0 1]] \
    {{0 {mismatch model not read}} {0 {mismatch model not read}}}
  ## model text that gave untrue words: a comment that names a draw function,
  ## and a draw written on the .subckt line itself
  set f_cmt [model_with nfet_comment [list apply {{t} {
    regsub -line {^(.*AGAUSS\(0,1\.0,1\).*)$} $t {\1 $ was GAUSS(0,0.1,1) once, and agauss(0,2,1)} t
    return $t
  }}]]
  set s_cmt [scan_of $f_cmt]
  set p_cmt [opa::mm_scan [ctx_fet nmos [file join $scratch nosrv3] 1 0.15 [list head [list ".lib [lindex $s_cmt 3] tt"]]]]
  check {M11 a draw function named in a comment at the end of a line (after `$`) is no draw: the model's one plain draw is found and stepped, as without the comment} \
    [list [lrange $s_cmt 0 1] [expr {[dict exists $p_cmt text] && [regexp {\$ was GAUSS\(0,0\.1,1\) once} [dict get $p_cmt text]]}]] \
    {{1 {}} 1}
  set f_head [model_with nfet_onhead [list apply {{t} {
    regsub -line -nocase {^(\.subckt\s+sky130_fd_pr__nfet_01v8\M.*)$} $t {\1 mmx=agauss(0,1,1)} t
    return $t
  }}]]
  set s_head [scan_of $f_head]
  check {M12 a draw written on the .subckt line itself is not stepped, and the words say so: `mismatch model not read`, never `no mismatch model`} \
    [list [lrange $s_head 0 1] [regexp {writes a random term on its \.subckt line} [lindex $s_head 2]]] \
    {{0 {mismatch model not read}} 1}
  ## a binned model: every size bin's .model card makes its own draws (the
  ## open PDK's binned sky130 library is written so); here seven bins of two
  set f_bin [file join $scratch nfet_binned.spice]
  set f [open $f_bin w]
  puts $f ".subckt sky130_fd_pr__nfet_01v8 d g s b w=1 l=1 mult=1"
  puts $f "Msky130_fd_pr__nfet_01v8 d g s b nbin l=l w=w"
  for {set b 0} {$b < 7} {incr b} {
    puts $f ".model nbin.$b nmos level=54 lmin=[expr {$b + 1}]e-6 lmax=[expr {$b + 2}]e-6"
    puts $f "+ vth0 = {0.5 + 0.01*agauss(0,1.0,1)/sqrt(l*w*mult)} u0 = {0.03*(1 + 0.01*agauss(0,1.0,1))}"
  }
  puts $f ".ends"
  close $f
  set s_bin [scan_of $f_bin]
  check {M13 a binned model, whose draws are written once per size bin: no figure, and the sentence says in plain words that a binned library gets none and why} \
    [list [lrange $s_bin 0 1] [lindex $s_bin 2]] \
    {{0 {mismatch model not read}} {the model sky130_fd_pr__nfet_01v8 is binned: it writes its random draws once for each of its 7 size bins (14 draws in all, where the OP Analyzer steps 12 at most), and which bin a device uses is not followed: no figure with a binned library}}
  ## `//` begins a comment as `;` and `$` do: a draw function named behind it
  ## is no draw (with gauss( there the row had words, with agauss( there a
  ## second pair of twins)
  proc slashes_model {name words} {
    return [model_with $name [list apply {{words t} {
      regsub -line {^(\+ swx_nrds = .*)$} $t "\\1 // $words" t
      return $t
    }} $words]]
  }
  set s_sl1 [scan_of [slashes_model nfet_slashes_gauss {was gauss(0,0.1,1) once}]]
  set s_sl2 [scan_of [slashes_model nfet_slashes_agauss {was agauss(0,2,1) once}]]
  set c_sl2 [ctx_fet nmos [file join $scratch nosrv3] 1 0.15 [list head [list ".lib [lindex $s_sl2 3] tt"]]]
  set p_sl2 [opa::mm_scan $c_sl2]
  set dk_sl2 [expr {[dict exists $p_sl2 text] ? [opa::mm_deck $c_sl2 {W 1 L 0.15 nf 1 mult 1} $p_sl2] : {}}]
  check {M14 a draw function named behind `//` is no draw, as behind `$` and `;`: with gauss( there, and with agauss( there, the model's one plain draw is found and stepped by one pair of twins, and the comment stays in the copy} \
    [list [lrange $s_sl1 0 1] [lrange $s_sl2 0 1] \
          [expr {[dict exists $p_sl2 text] && [regexp {// was agauss\(0,2,1\) once} [dict get $p_sl2 text]]}] \
          [regexp -all -line {^XM[0-9]+ .*opamm_[0-9]+=} $dk_sl2]] \
    {{1 {}} {1 {}} 1 2}
  ## more draws than are stepped, written in .param lines of a model that has
  ## several .model cards (the tree's nfet has): that is no binned library, and
  ## the sentence does not call it one
  set f_many [model_with nfet_thirteen [list apply {{t} {
    set add {}
    for {set k 0} {$k < 12} {incr k} { append add "\n+ swq$k = \{0*agauss(0,1.0,1)\}" }
    regsub -line {^(\+ swx_nrds = .*)$} $t "\\1$add" t
    return $t
  }}]]
  set fh [open $f_many r]; set t_many [read $fh]; close $fh
  set s_many [scan_of $f_many]
  check {M15 more draws than the analyzer steps, written in .param lines of a model with several .model cards: the plain sentence with their count, never the one about a binned library} \
    [list [expr {[regexp -all -line -nocase {^\s*\.model\M} $t_many] > 1}] [lrange $s_many 0 1] [lindex $s_many 2]] \
    {1 {0 {mismatch model not read}} {the model sky130_fd_pr__nfet_01v8 makes 13 random draws, more than the OP Analyzer steps (12): no figure}}
}

## -------------------------------------------------- S: on a real simulator
set exes {}
catch {
  set s [ase::sim_status ngspice]
  if {[dict get $s ok]} { lappend exes [file normalize [lindex [auto_execok [dict get $s exe]] 0]] }
}
if {![llength $exes] && [auto_execok ngspice] ne {}} { lappend exes [file normalize [lindex [auto_execok ngspice] 0]] }
## (the file a path leads to, through its links: the same program is run once)
proc real_file {p} {
  for {set i 0} {$i < 20 && ![catch {file readlink $p} t]} {incr i} { set p [file join [file dirname $p] $t] }
  return [file normalize $p]
}
foreach cand [list /usr/bin/ngspice [expr {[info exists ::env(OPA_TEST_NGSPICE)] ? $::env(OPA_TEST_NGSPICE) : {}}]] {
  if {$cand eq {} || ![file executable $cand]} { continue }
  set same 0
  foreach e $exes { if {[real_file $e] eq [real_file $cand]} { set same 1 } }
  if {!$same} { lappend exes [file normalize $cand] }
}
set S_ROWS {S1 S2 S3 S4 S5 S6 S7 S8 S9 S10 S11 S12 S13 S14 S15 S16 S17 S18}
set have_srv [expr {[auto_execok stdbuf] ne {} && [auto_execok mkfifo] ne {} && $have_text}]
if {!$have_srv || ![llength $exes]} {
  foreach r $S_ROWS { skip $r "needs ngspice, stdbuf, mkfifo and the sky130 models of this tree" }
} else {
  if {[llength $exes] < 2} { skip S1.2 "a second simulator: only [lindex $exes 0] is here (the stock /usr/bin/ngspice is the same program or is missing)" }
  set n 0
  foreach exe $exes {
    incr n
    set P "S%s.$n ([file tail [file dirname [file dirname $exe]]]/[file tail $exe])"
    set over [list exe $exe]
    ## a long and wide device at a low current: the row is the PDK's own
    ## coefficient over the root of the area
    set id [opa::new [ctx_fet nmos [file join $scratch s${n}a] 20 2 $over]]
    opa::connect $id
    set st [opa::wait $id]
    set s1 [out $id dvgs_sigma]
    set both [list $::opa::A($id,srv) [dict get $::opa::A($id,mm) srv]]
    set up [lmap h $both {opserver::alive $h}]
    check "[format $P 1] nfet W=20 L=2 at VGS 0.4 (weak inversion): the row is within 1 % of the value worked out by hand from the PDK's coefficient, and the words stand beside it" \
      [list $st [expr {[relerr $s1 [hand nmos 20 2]] < 0.01}] [opa::row_note $id dvgs_sigma] [regexp {^[0-9.]+u$} [opa::cell $id dvgs_sigma now]]] \
      {ready 1 {2 FETs eq size} 1}
    ## it follows the solve: four times the width is about half the figure, the
    ## reference keeps the opening one, and the change says so
    set others0 [list [out $id id] [out $id gm]]
    opa::set_input $id W 80
    opa::wait $id
    set s2 [out $id dvgs_sigma]
    check "[format $P 2] it moves with the solve: at four times the width it is half (within 3 %), ref keeps the opening figure and change says by how much it fell" \
      [list [expr {[relerr $s2 [expr {$s1 / 2}]] < 0.03}] [expr {[relerr $s2 [hand nmos 80 2]] < 0.01}] \
            [opa::cell $id dvgs_sigma ref] [opa::cell $id dvgs_sigma change]] \
      [list 1 1 [opa::eng $s1] [format %+.0f [expr {([hand nmos 80 2] - [hand nmos 20 2]) / [hand nmos 20 2] * 100}]]%]
    ## the target, by the width
    opa::design_on $id dvgs_sigma W 0.5e-3
    set st [opa::wait $id]
    set d [opa::design $id]
    check "[format $P 3] as the target of design mode: the width is found that gives 0.5 mV (within 1 %), and the Design row's sentence names the row" \
      [list $st [expr {[dict get $d how] in {met grid}}] [expr {[relerr [out $id dvgs_sigma] 0.5e-3] < 0.01}] \
            [expr {[relerr [dict get [opa::inputs $id] W] [expr {20 * pow($s1 / 0.5e-3, 2)}]] < 0.05}] \
            [regexp {^W = [0-9.]+ gives sigma\(dVGS\) } [dict get $d msg]]] {ready 1 1 1 1}
    opa::set_target $id 1e-5
    set st [opa::wait $id]
    set d [opa::design $id]
    check "[format $P 4] a target no width inside the device's limits gives: the knob goes as far as it can and one sentence says so" \
      [list $st [dict get $d how] [dict get [opa::inputs $id] W] \
            [regexp {^sigma\(dVGS\) = 10u is not reached with W between 0\.42 and 1010: the nearest is [0-9.]+u, at W = 1010 } [dict get $d msg]]] \
      {ready near 1010 1}
    opa::design_off $id
    opa::destroy $id
    check "[format $P 8] closing the analyzer ends both ngspice: the device's own and the second one" \
      [list $up [lmap h $both {opserver::alive $h}]] {{1 1} {0 0}}
    ## the pfet, and the same figure in the corner where the PDK itself switches
    ## its mismatch terms on
    set id [opa::new [ctx_fet pmos [file join $scratch s${n}b] 20 2 $over]]
    opa::connect $id
    set st [opa::wait $id]
    set sp [out $id dvgs_sigma]
    opa::set_corner $id tt_mm
    set st2 [opa::wait $id]
    check "[format $P 5] pfet W=20 L=2 at VSG 0.8: within 2 % of the value worked out by hand; in the corner tt_mm, where the PDK draws its mismatch, the row is the same figure" \
      [list $st [expr {[relerr $sp [hand pmos 20 2]] < 0.02}] $st2 [expr {[relerr [out $id dvgs_sigma] $sp] < 1e-6}]] {ready 1 ready 1}
    opa::destroy $id
    ## a model without a mismatch term: words, no number, and the rest as ever
    set libn [lindex [scan_of $f_none] 3]
    set id [opa::new [ctx_fet nmos [file join $scratch s${n}c] 20 2 [list exe $exe head [list ".lib $libn tt"]]]]
    opa::connect $id
    set st [opa::wait $id]
    check "[format $P 6] a model without a mismatch term: the row has no number and says `no mismatch model`, the other rows have their values, and no second ngspice was started" \
      [list $st [out $id dvgs_sigma] [opa::cell $id dvgs_sigma now] [opa::row_note $id dvgs_sigma] \
            [expr {[out $id id] > 0 && [out $id gm] > 0}] [dict get $::opa::A($id,mm) srv] \
            [list [catch {opa::design_on $id dvgs_sigma W} e] $e]] \
      {ready {} {} {no mismatch model} 1 {} {1 {sigma(dVGS) has no value right now: type the value you want as the target}}}
    opa::destroy $id
    ## the device's own solve is what it was: the same values with the second
    ## ngspice switched off, and the row then says so
    set id [opa::new [ctx_fet nmos [file join $scratch s${n}d] 1 0.15 $over]]
    opa::connect $id
    opa::wait $id
    set with [list [out $id id] [out $id gm] [out $id gds] [out $id vth]]
    set mmsrv [dict get $::opa::A($id,mm) srv]
    ## the second ngspice ends under the analyzer (it is told to quit): the row
    ## says so and the rest is solved as ever
    catch {opserver::call $mmsrv quit 20000}
    opa::set_input $id vgs 0.9
    set st [opa::wait $id]
    check "[format $P 7] the second ngspice gone: the analyzer is ready, its rows have values, the row has none and says `not worked out` with the reason" \
      [list $st [expr {[out $id id] > 0}] [out $id dvgs_sigma] [opa::row_note $id dvgs_sigma] \
            [regexp {^the second ngspice, for the mismatch row, did not answer} [lindex [opa::mm_note $id] 1]]] \
      {ready 1 {} {not worked out} 1}
    opa::destroy $id
    set ::opa::mm_on 0
    set id [opa::new [ctx_fet nmos [file join $scratch s${n}e] 1 0.15 $over]]
    opa::connect $id
    set st [opa::wait $id]
    set without [list [out $id id] [out $id gm] [out $id gds] [out $id vth]]
    check "[format $P 9] the device's own values are the same with the row switched off (opa::mm_on 0), and the row then says so" \
      [list $st [expr {$with eq $without}] [out $id dvgs_sigma] [opa::row_note $id dvgs_sigma]] {ready 1 {} {switched off}}
    set ::opa::mm_on 1
    opa::destroy $id
    ## a small device in strong inversion is NOT the hand value: the model moves
    ## the gate by more than the threshold shift there (the Monte Carlo runs of
    ## the receipt agree with the row, not with the hand value)
    set id [opa::new [ctx_fet nmos [file join $scratch s${n}f] 1 0.15 [list exe $exe bias {vgs 1.2 vds 0.9 vbs 0}]]]
    opa::connect $id
    set st [opa::wait $id]
    set r [expr {[out $id dvgs_sigma] ne {} ? [out $id dvgs_sigma] / [hand nmos 1 0.15] : 0}]
    check "[format $P 10] nfet W=1 L=0.15 at VGS 1.2 (strong inversion): the row is 4 to 8 % above the threshold term alone, because the model moves more than the threshold there" \
      [list $st [expr {$r > 1.04 && $r < 1.08}]] {ready 1}
    opa::destroy $id
    ## the knob W*L: the area at the W/L kept
    set id [opa::new [ctx_fet nmos [file join $scratch s${n}g] 20 2 $over]]
    opa::connect $id
    opa::wait $id
    set s0 [out $id dvgs_sigma]
    set i0 [out $id gm_id]
    opa::design_on $id dvgs_sigma W*L 0.5e-3
    set st [opa::wait $id]
    set d [opa::design $id]
    set Wf [dict get [opa::inputs $id] W]
    set Lf [dict get [opa::inputs $id] L]
    check "[format $P 11] the target with the knob W*L: 0.5 mV is met (within 1 %) by a width and a length that grew together, W/L still 10 (within 1 %), the area what the root-of-area rule asks (within 5 %), gm/id where it was (within 3 %), and the sentence names both sizes" \
      [list $st [expr {[dict get $d how] in {met grid}}] [expr {[relerr [out $id dvgs_sigma] 0.5e-3] < 0.01}] \
            [expr {[relerr [expr {$Wf / $Lf}] 10] < 0.01}] [expr {[relerr [expr {$Wf * $Lf}] [expr {40 * pow($s0 / 0.5e-3, 2)}]] < 0.05}] \
            [expr {[relerr [out $id gm_id] $i0] < 0.03}] \
            [regexp {^W = [0-9.]+ gives sigma\(dVGS\) .*; L = [0-9.]+ \(W/L kept\)$} [dict get $d msg]] [opa::is_given $id L]] \
      {ready 1 1 1 1 1 1 0}
    opa::set_target $id 1e-5
    set st [opa::wait $id]
    set d [opa::design $id]
    check "[format $P 12] a target no area inside the limits gives: the width ends where the length is at its largest, and one sentence says so with both sizes" \
      [list $st [dict get $d how] [dict get [opa::inputs $id] W] [dict get [opa::inputs $id] L] \
            [regexp {^sigma\(dVGS\) = 10u is not reached with W between 1\.5 and 202: the nearest is [0-9.]+u, at W = 202 .*; L = 20\.2 \(W/L kept\)$} [dict get $d msg]]] \
      {ready near 202 20.2 1}
    opa::design_off $id
    opa::set_input $id L 2
    set st [opa::wait $id]
    check "[format $P 13] design mode off: both sizes stay where they were found and are the user's again" \
      [list $st [dict get [opa::inputs $id] W] [dict get [opa::inputs $id] L] [opa::is_given $id L] [expr {[out $id dvgs_sigma] > 0}]] \
      {ready 202 2 1 1}
    opa::destroy $id
    ## the two commands take the row like any other; the knob W*L is the Design
    ## row's, and a command that names it is refused in one sentence
    set c [ctx_fet nmos [file join $scratch s${n}h] 20 2 $over]
    set a1 [list [catch {opa::cmd_run analyze $c [opa::cmd_words {output=sigma(dVGS) quiet=1}]} r1] \
                 [expr {[catch {dict get $r1 outputs dvgs_sigma} v1] ? $r1 : [expr {[relerr $v1 $s1] < 1e-3}]}]]
    set a2 [list [catch {opa::cmd_run design $c [opa::cmd_words {measure=sigma(dVGS) target=0.5m knob=W quiet=1}]} r2] \
                 [expr {[catch {dict get $r2 status} v2] ? $r2 : [regexp {^W = [0-9.]+ gives sigma\(dVGS\) } $v2]}]]
    set a3 [list [catch {opa::cmd_run design $c [opa::cmd_words {measure=sigma(dVGS) target=0.5m knob=W*L quiet=1}]} r3] $r3]
    catch {opa::cmd_forget}
    check "[format $P 14] the commands: op_analyze gives the row (the figure of S1), op_design finds the width for it, and W*L named as a command's knob is refused in one sentence" \
      [list $a1 $a2 $a3] \
      [list {0 1} {0 1} {1 {W*L cannot be the knob: the knob is a size (W, L, nf, mult), vgs or id, or vds}}]
    ## no figure where the gate does not move the current: the drain at 0 V.
    ## A microvolt and a millivolt of drain voltage, and VGS = 0 (93 fA), keep
    ## their figures.
    set id [opa::new [ctx_fet nmos [file join $scratch s${n}i] 1 0.15 $over]]
    opa::connect $id
    opa::wait $id
    opa::set_input $id vgs 0.9
    opa::wait $id
    set f09 [out $id dvgs_sigma]
    set got {}
    foreach {k v} {vds 0 vds 1e-6 vds 1e-3 vds 0.9 vgs 0} {
      opa::set_input $id $k $v
      lappend got [opa::wait $id] [out $id dvgs_sigma]
      if {$k eq {vds} && $v == 0} {
        set z [list [opa::cell $id dvgs_sigma now] [opa::row_note $id dvgs_sigma] [lindex [opa::mm_note $id] 1] \
                     [expr {[out $id id] ne {} && abs([out $id id]) < 1e-15}]]
      }
    }
    lassign $got st0 s0 st1 s1u st2 s1m st3 s09 st4 sv0
    check "[format $P 15] the drain at 0 V (no current, no transconductance): the row has no number and says `not worked out`, the gate does not move the drain current there; at VDS 1 uV and 1 mV, and at VGS 0, it has its figure again (within 2 % of the one at 0.9 V)" \
      [list $z [list $st0 $st1 $st2 $st3 $st4] \
            [expr {$s1u ne {} && [relerr $s1u $f09] < 0.02}] [expr {$s1m ne {} && [relerr $s1m $f09] < 0.02}] \
            [expr {$s09 ne {} && [relerr $s09 $f09] < 1e-6}] [expr {$sv0 ne {} && [relerr $sv0 $f09] < 0.02}]] \
      [list [list {} {not worked out} {the mismatch of a pair could not be worked out at this point: the gate does not move the drain current there} 1] \
            {ready ready ready ready ready} 1 1 1 1]
    ## the gate tied to the drain: two diode-connected transistors. The figure
    ## it is held against is a Monte Carlo run of 2000 such devices of the PDK's
    ## own model (each with its gate on its drain and the current forced): 27.193
    ## mV, known to 0.430 mV. With the drains held the row is 29.362 mV there.
    opa::set_input $id vgs 0.9
    opa::wait $id
    set held [out $id dvgs_sigma]
    opa::set_diode $id 1
    set st [opa::wait $id]
    set tied [out $id dvgs_sigma]
    set gg [list [out $id gm] [out $id gds]]
    opa::set_diode $id 0
    opa::set_input $id vds 0.9
    opa::wait $id
    set again [out $id dvgs_sigma]
    check "[format $P 16] nfet 1/0.15 at VGS = VDS = 0.9 V with the gate tied to the drain: the row is the figure of two diode-connected transistors, within 3 % of their Monte Carlo figure (27.193 mV) and the drains-held figure times gm/(gm+gds) within 0.5 %; without the tie it is what it was (29.362 mV within 0.2 %), before and after" \
      [list $st [expr {$tied ne {} && [relerr $tied 27.193e-3] < 0.03}] \
            [expr {$tied ne {} && [relerr $tied [expr {$held * [lindex $gg 0] / ([lindex $gg 0] + [lindex $gg 1])}]] < 0.005}] \
            [expr {[relerr $held 29.362e-3] < 0.002}] [expr {[relerr $again $held] < 1e-6}]] \
      {ready 1 1 1 1}
    opa::destroy $id
    ## a second simulator that does not answer: a stand-in that sleeps when it
    ## is started for the twins (in the folder `mm`) and is the real one
    ## otherwise. A solve's wait for the twins' load has its own bound, counted
    ## from the solve's own answer; this row sets it to two seconds and gives
    ## the analyzer a minute to be ready, where the load itself may take three.
    set standin [file join $scratch standin$n.sh]
    set f [open $standin w]
    puts $f "#!/bin/sh\ncase \"\$PWD\" in */mm) exec sleep 300 ;; esac\nexec $exe \"\$@\""
    close $f
    file attributes $standin -permissions 0755
    set was $::opa::mm_load_ms
    set ::opa::mm_load_ms 2000
    set id [opa::new [ctx_fet nmos [file join $scratch s${n}j] 1 0.15 [list exe $standin]]]
    opa::connect $id
    set st [opa::wait $id 60000]
    set r17 [list $st [expr {[out $id id] ne {} && [out $id id] > 0}] [out $id dvgs_sigma] [opa::row_note $id dvgs_sigma] \
                  [lindex [opa::mm_note $id] 1]]
    opa::set_input $id W 2
    lappend r17 [opa::wait $id 60000] [expr {[out $id id] ne {} && [out $id id] > 0}]
    set ::opa::mm_load_ms $was
    opa::destroy $id
    check "[format $P 17] a second simulator that does not answer: a solve waits for the twins' load no longer than its own bound (15 s as shipped, 2 s here); then the analyzer is ready, its rows have values, the row says `not worked out` and the tip why, ending with what starts the second ngspice once more (another corner, or the OP Analyzer opened again); a change of a size is solved as ever; no timer of the wait is left" \
      [list $was $r17 [lsearch -all -inline -glob [lmap t [after info] {lindex [after info $t] 0}] *_mm_late*]] \
      [list 15000 [list ready 1 {} {not worked out} {the second ngspice had not loaded the models for the mismatch row 2000 ms after the device's own had answered: given up. Choosing another corner, or opening the OP Analyzer again, starts the second ngspice once more} ready 1] {}]
    ## closed while a solve waits for the twins (the same stand-in, the wait set
    ## to a minute so that its timer is still there at the close): the timer
    ## goes with the analyzer, and both simulators end
    proc late_timers {} { return [lsearch -all -inline -glob [lmap t [after info] {lindex [after info $t] 0}] *_mm_late*] }
    set ::opa::mm_load_ms 60000
    set id [opa::new [ctx_fet nmos [file join $scratch s${n}k] 1 0.15 [list exe $standin]]]
    opa::connect $id
    set t0 [clock milliseconds]
    while {![llength [late_timers]] && [clock milliseconds] - $t0 < 60000} { update; after 20 }
    set armed [llength [late_timers]]
    set both [list $::opa::A($id,srv) [dict get $::opa::A($id,mm) srv]]
    opa::destroy $id
    set ::opa::mm_load_ms $was
    set t0 [clock milliseconds]
    while {1 in [lmap h $both {opserver::alive $h}] && [clock milliseconds] - $t0 < 20000} { update; after 50 }
    check "[format $P 18] closed while a solve waits for the twins' load: the wait's timer was there, it goes with the analyzer, and both simulators end" \
      [list $armed [late_timers] [lmap h $both {opserver::alive $h}]] {1 {} {0 0}}
  }
}

## ------------------------------ Q2315: where a tall tip goes (the rule, pure)
## Issue 2315. A tip taller than the room under its control goes beside the
## window; a screen 1366 wide has that room only with the window at an edge.
## With room on neither side the tip goes above its control where the screen
## has room there, and under it, as it always went, where it has not. The
## control stands at (x, y) and is 400 x 300; the tip is 422 x 144; the window
## is 940 wide.
if {[info commands ::opaw::tip_place] eq {}} {
  foreach r {Q2315-1 Q2315-2 Q2315-3 Q2315-4 Q2315-5 Q2315-10 Q2315-11 Q2315-12} { skip $r "the OP Analyzer's window code is not loaded here" }
} else {
  check {Q2315-1 a screen 1366 wide, the window in the middle: neither side has room, and the tip goes above its control, 3 pixels over its top, at its left edge} \
    [opaw::tip_place 700 300 400 300 422 144 1366 768 82 213 940] {700 153 above}
  check {Q2315-2 the same with the control too near the screen's top (146 pixels where the tip needs 147): the tip goes under the control, where it always went; with exactly 147 it goes above} \
    [list [opaw::tip_place 700 146 400 300 422 144 1366 768 82 213 940] [opaw::tip_place 700 147 400 300 422 144 1366 768 82 213 940]] \
    {{700 449 below} {700 0 above}}
  check {Q2315-3 a side with room still comes first: right of the window on a screen 1920 wide, left of it where only the left has room} \
    [list [opaw::tip_place 700 300 400 300 422 144 1920 1080 82 213 940] [opaw::tip_place 900 300 400 300 422 144 1366 768 82 426 940]] \
    {{1156 300 right} {1 300 left}}
  check {Q2315-4 above its control the tip keeps inside the screen: one that would run off the right edge is moved left} \
    [opaw::tip_place 1000 300 300 300 422 144 1366 768 82 300 1000] {944 153 above}
  check {Q2315-5 a tip that fits in the room under its control goes under it on that screen too, and a call with no room named places as it always did} \
    [list [opaw::tip_place 700 300 400 300 422 59 1366 768 82 213 940] [opaw::tip_place 700 300 400 300 422 144 1366 768]] \
    {{700 603 below} {700 603 below}}
  ## A tip that fits neither beside the window nor above its control nor under
  ## it is moved onto the screen. The sizes are the window's own on a screen
  ## of 768 lines: the table 527 x 357 at 394,59 of a window 940 x 561, and
  ## the tip of a mismatch corner, 422 x 212 (issue 2316's sentence is its
  ## last paragraph); with the font button pressed once and twice the window,
  ## the table and the tip are larger. `place` answers the rule's words for a
  ## call the code does not take, so that such a row is red and the next runs.
  proc place {args} { if {[catch {opaw::tip_place {*}$args} r]} { return "error: [lindex [split $r \n] 0]" }; return $r }
  check {Q2315-10 the table 141 lines under the top of a 768-line screen, room on neither side: the tip of a mismatch corner fits neither above (it needs 215 lines) nor under the table, and is moved up until it is whole on the screen (over the table's last line); with the table 215 lines down it goes above, with 137 under} \
    [list [place 608 200 527 357 422 212 1366 768 60 213 940] [place 608 215 527 357 422 212 1366 768 60 213 940] \
          [place 608 196 527 357 422 212 1366 768 60 213 940]] \
    {{608 556 low} {608 0 above} {608 556 below}}
  check {Q2315-11 moved onto the screen the tip stays off the row the pointer is on: with the pointer on the table's last row it goes to the screen's top instead (over the table's first lines); a tip taller than half the screen, which lies over that row either way, goes sideways off the pointer, right of it or else left of it} \
    [list [place 608 200 527 357 422 212 1366 768 60 213 940 648 300 20] [place 608 200 527 357 422 212 1366 768 60 213 940 648 537 20] \
          [place 608 100 527 600 422 400 1366 768 60 213 940 700 380 20] [place 608 100 527 600 422 400 1366 768 60 213 940 1000 380 20]] \
    {{608 556 low} {608 0 high} {716 0 high} {562 0 high}}
  ## every place of the window's top on a 768-line screen, at the left edge,
  ## in the middle and at the right edge, at the three fonts, on screens 1366
  ## and 1024 wide: first with no pointer named, then with the pointer on
  ## every row of the table in turn
  set off 0; set offp 0; set over 0; set moved 0
  foreach {ww wh ox oy w h tw th rh} {940 561 394 59 527 357 422 212 20  1019 609 407 63 593 391 472 236 22  1108 633 423 65 666 408 520 248 24} {
    foreach {sw sh} {1366 768 1024 768} {
      foreach cx [list 1 [expr {($sw - $ww) / 2}] [expr {$sw - $ww - 1}]] {
        for {set cy 20} {$cy <= $sh - $wh - 1} {incr cy} {
          set x [expr {$cx + $ox}]
          set y [expr {$cy + $oy}]
          lassign [place $x $y $w $h $tw $th $sw $sh 60 $cx $ww] tx ty side
          if {![string is integer -strict $ty] || $tx < 0 || $ty < 0 || $tx + $tw > $sw || $ty + $th > $sh} { incr off }
          for {set ky [expr {$y + $rh}]} {$ky + $rh <= $y + $h} {incr ky $rh} {
            lassign [place $x $y $w $h $tw $th $sw $sh 60 $cx $ww [expr {$x + 40}] $ky $rh] tx ty side
            if {![string is integer -strict $ty] || $tx < 0 || $ty < 0 || $tx + $tw > $sw || $ty + $th > $sh} { incr offp; continue }
            if {$tx < $x + $w && $x < $tx + $tw && $ty < $ky + $rh && $ky < $ty + $th} { incr over }
            if {$side in {low high}} { incr moved }
          }
        }
      }
    }
  }
  check {Q2315-12 at every place of the window's top on a 768-line screen, at the three fonts, the tip of a mismatch corner is whole on the screen: with no pointer named, and with the pointer on every row of the table in turn, where it also never lies over that row (some of those places are ones where the tip had to be moved onto the screen)} \
    [list $off $offp $over [expr {$moved > 0}]] {0 0 0 1}
}

## ----------------------------------------------------- W: the window's row
set W_ROWS {W1 W2 W3 W4 W9 W10 W11 W7 W8 W5 W6 Q2315-6 Q2315-7 Q2315-8 Q2315-9 Q2315-13 Q2315-14 Q2315-15}
if {[catch {winfo exists .}] || [info commands ::opaw::key] eq {}} {
  foreach r $W_ROWS { skip $r "needs a display (the window's row): run on the display arm" }
} elseif {!$have_srv || ![llength $exes]} {
  foreach r $W_ROWS { skip $r "needs ngspice, stdbuf, mkfifo and the sky130 models of this tree" }
} else {
  set ::netlist_dir $scratch
  source [file join $repo sky130A cadence_style_rc]
  update
  ## the bench's models: a library that reads only what its nfet_01v8_lvt needs
  set tinyw [file join $scratch nfet_lvt.lib.spice]
  set f [open $tinyw w]
  foreach sec {tt ss} {
    puts $f ".lib $sec"
    foreach p {MC_MM_SWITCH=0 MC_PR_SWITCH=0 corner_factor=1 process_mc_factor=1 mismatch_factor=1} { puts $f ".param $p" }
    foreach inc [list continuous/parameters_fet_$sec.spice continuous/parameters_res_nom.spice continuous/parameters_cap_nom.spice \
                      continuous/models_global.spice continuous/models_fet/sky130_fd_pr__nfet_01v8_lvt.spice corners/$sec.spice] {
      puts $f ".include [file join $C $inc]"
    }
    puts $f ".endl"
  }
  close $f
  set ::ASE_DEFAULT_MODELS [list [list file $tinyw section tt]]
  ## (nothing of the bench is edited or saved)
  set ab $::autosave_backup
  set ::autosave_backup 0
  ## The window's size is taken before the first sheet, so that no row depends
  ## on what a suite before this one left (TEST_LESSONS.md, section 5).
  wm geometry . {}
  xschem load [file join $repo sky130A xschem_libs sky130_tests_ase tb_ft_test schematic tb_ft_test.sch]
  update
  proc settle {} { update; set r [opa::wait [opaw::id]]; update; return $r }
  xschem select instance M_DUT
  set id [opaw::key]
  set st [settle]
  set tv $::opaw::W(.opa,tv)
  set kids [$tv children {}]
  set at [lsearch -exact $kids headcalc]
  check {W1 in the window the row stands first under the heading of the computed rows, named sigma(dVGS)} \
    [list $st [lrange $kids $at [expr {$at + 2}]] [$tv item dvgs_sigma -text]] \
    {ready {headcalc dvgs_sigma vgst} sigma(dVGS)}
  set vals [$tv item dvgs_sigma -values]
  set others {}
  foreach k $kids { if {$k ne {dvgs_sigma} && [lindex [$tv item $k -values] 3] ne {}} { lappend others $k } }
  check {W2 its figure is in millivolts, the same in ref at the start, and to the right of the figures stand the words `2 FETs eq size`; no other row has words there} \
    [list [regexp {^[0-9.]+m$} [lindex $vals 0]] [expr {[lindex $vals 0] eq [lindex $vals 1]}] [lindex $vals 3] $others] \
    {1 1 {2 FETs eq size} {}}
  ## the words are whole: the column is as wide as they are in the table's font
  update
  check {W3 the column of the words is wide enough for them, and the table shows it inside the window} \
    [list [expr {[$tv column note -width] >= [font measure OpaMono {2 FETs eq size}]}] \
          [expr {[winfo width $tv] >= 130 + 3 * 78 + [$tv column note -width] - 2}]] {1 1}
  check {W4 the tip of the operating point says what the row is} \
    [regexp {sigma\(dVGS\): the standard deviation of the difference of the gate voltages of two transistors of this size} [opaw::tip_text $tv]] 1
  ## The tip grew with those sentences and lay over the Design row, where the
  ## answer of `Set sigma(dVGS) as target` is read with the pointer still on the
  ## table (found when the look card was typed). A tip taller than the room
  ## before the Design row's first control goes beside the window.
  ## The tip's box as opaw::tip_show placed it. No event is served while the tip
  ## is up: a tip that comes up under the real pointer makes the control there
  ## lose the pointer, and that control's own tip binding takes the tip down
  ## (the pointer of this display is wherever a suite before left it).
  proc tipbox {tv} {
    ## (a tip already on its way for the table is taken back first: the pointer
    ## of this display may rest on the table, and opaw::tip_show called by hand
    ## forgets a timer that is still to come, which would show a tip later)
    opaw::tip_off $tv
    opaw::tip_show $tv
    update idletasks
    set t $::opaw::tip_win
    if {![winfo exists $t]} { return none }
    scan [wm geometry $t] {%dx%d+%d+%d} gw gh gx gy
    set r [list $gx $gy [expr {$gx + [winfo reqwidth $t.l] + 2}] [expr {$gy + [winfo reqheight $t.l] + 2}]]
    opaw::tip_off $tv
    update idletasks
    return $r
  }
  proc meets {a b} {
    lassign $a ax0 ay0 ax1 ay1
    lassign $b bx0 by0 bx1 by1
    return [expr {$ax0 < $bx1 && $bx0 < $ax1 && $ay0 < $by1 && $by0 < $ay1}]
  }
  proc rootbox {wd} { return [list [winfo rootx $wd] [winfo rooty $wd] [expr {[winfo rootx $wd] + [winfo width $wd]}] [expr {[winfo rooty $wd] + [winfo height $wd]}]] }
  wm geometry .opa +200+60
  update
  set dzb [rootbox .opa.dz]
  set wb [rootbox .opa]
  set tb [tipbox $tv]
  check {W9 the tip of the operating point lies over no part of the Design row and over no part of the window: it stands beside the window, level with the table's top} \
    [list [meets $tb $dzb] [meets $tb $wb] [expr {[lindex $tb 1] == [winfo rooty $tv]}]] {0 0 1}
  ## the control: with nothing named under the table the same tip goes under the
  ## table, as every tip does, and lies over the Design row (the fault)
  set under $::opaw::W(tipunder,$tv)
  unset ::opaw::W(tipunder,$tv)
  set tb0 [tipbox $tv]
  opaw::tip_under $tv $under
  check {W10 its control: with nothing named under the table the tip goes under the table and lies over the Design row} \
    [list [meets $tb0 $dzb] [expr {[lindex $tb0 1] > [winfo rooty $tv] + [winfo height $tv]}]] {1 1}
  check {W11 where a tip goes: one that fits in the room under its control goes under it as before; a taller one right of the window, else left of it, else where it always went; the old form of the call is unchanged} \
    [list [opaw::tip_place 100 100 400 300 422 59 1366 768 82 90 560] \
          [opaw::tip_place 100 100 400 300 422 144 1366 768 82 90 560] \
          [opaw::tip_place 700 100 400 300 422 144 1366 768 82 600 560] \
          [opaw::tip_place 100 100 400 300 422 144 1000 768 82 90 560] \
          [opaw::tip_place 100 700 400 30 422 144 1366 768 10 90 560] \
          [opaw::tip_place 100 100 400 300 422 144 1366 768]] \
    {{100 403 below} {653 100 right} {175 100 left} {100 403 below} {653 624 right} {100 403 below}}
  ## the tick `gate tied to drain`: the row is then for two diode-connected
  ## transistors and the tip says which of the two it is. The bench's device
  ## (nfet_01v8_lvt 10/0.15) at VGS = VDS = 0.9 V; the figure it is held
  ## against is a Monte Carlo run of 2000 such devices (5.426 mV, known to
  ## 0.086 mV); with the drains held the row is 5.958 mV there.
  opa::set_input $id vgs 0.9
  opa::set_input $id vds 0.9
  settle
  set held [out $id dvgs_sigma]
  set tip0 [opaw::tip_text $tv]
  set ::opaw::W(.opa,diode) 1
  opaw::do .opa diode
  set st [settle]
  set tied [out $id dvgs_sigma]
  set tip1 [opaw::tip_text $tv]
  set shown [opa::parse [lindex [$tv item dvgs_sigma -values] 0]]
  set ::opaw::W(.opa,diode) 0
  opaw::do .opa diode
  settle
  opa::set_input $id vds 0.9
  settle
  check {W7 the tick `gate tied to drain` in the window: the row shows the figure of two diode-connected transistors (within 3 % of their Monte Carlo figure, 5.426 mV, and below the figure with the drains held, 5.958 mV within 0.5 %), the tip says which of the two the row is, and unticked the figure is the one it was} \
    [list $st [expr {$tied ne {} && [relerr $tied 5.4256e-3] < 0.03}] [expr {[relerr $held 5.9578e-3] < 0.005}] \
          [expr {$tied ne {} && [relerr $shown $tied] < 0.005}] \
          [regexp {Both drains are held at this drain voltage; with `gate tied to drain` ticked it is for two diode-connected transistors} $tip0] \
          [regexp {Gate tied to drain: it is for two diode-connected transistors, each with its own gate on its own drain} $tip1] \
          [expr {[relerr [out $id dvgs_sigma] $held] < 1e-6}]] \
    {ready 1 1 1 1 1 1}
  ## the window dragged narrow: the column of the words gives way first, the
  ## names of the rows keep the width they had without that column
  ## (the window manager sizes the window in its own time: each size is waited
  ## for, with a bound that says what it saw when it gave up)
  proc sized {w wd} {
    set t0 [clock milliseconds]
    while {[winfo width $w] != $wd} {
      if {[clock milliseconds] - $t0 > 20000} { puts "note: W8 gave up waiting for $w to be $wd wide: it is [winfo width $w]"; break }
      update; after 20
    }
    update
  }
  set full [$tv column note -width]
  set gw [winfo width .opa]
  set gh [winfo height .opa]
  wm geometry .opa [expr {$gw - 100}]x$gh
  sized .opa [expr {$gw - 100}]
  set mid [list [expr {[$tv column #0 -width] >= 130}] [expr {[$tv column note -width] > 0 && [$tv column note -width] < $full}]]
  wm geometry .opa 700x420
  sized .opa 700
  set narrow [list [$tv column note -width] [expr {[$tv column #0 -width] > 40}] \
                   [expr {abs([$tv column #0 -width] - ([winfo width $tv] - 3 * 78)) <= 6}] \
                   [lmap c {now ref change} {$tv column $c -width}]]
  wm geometry .opa {}
  sized .opa $gw
  check {W8 the window dragged narrow: 100 pixels narrower the names keep their width and the column of the words has given part of its own; at 700x420 that column is gone, the three columns of figures are whole and the names have all the rest (51 pixels, as before the column was there, not 20); at its own size again the words are whole} \
    [list $mid $narrow [expr {[$tv column note -width] == $full}] [expr {[$tv column #0 -width] >= 130}]] \
    [list {1 1} {0 1 1 {78 78 78}} 1 1]
  ## the row as the target, from its right-click menu, with the knob W
  set ::opaw::W(.opa,dz_knob) W
  [opaw::row_menu_make .opa dvgs_sigma] invoke 0
  set st [settle]
  set before [lindex [$tv item dvgs_sigma -values] 0]
  set e $::opaw::W(.opa,entry,@target)
  set v0 [opa::parse [$e get]]
  opa::set_target $id [expr {$v0 / 2.0}]
  set st2 [settle]
  set d [opa::design $id]
  check {W5 right-click > Set as target: the Design row names sigma(dVGS) with its figure; half the figure is met by about four times the width, and the row shows it as the target} \
    [list $st [.opa.dz.target get] [dict get $d target] $st2 [expr {[dict get $d how] in {met grid}}] \
          [expr {[relerr [dict get [opa::inputs $id] W] 40] < 0.08}] [$tv item dvgs_sigma -tags] \
          [expr {[relerr [opa::parse [lindex [$tv item dvgs_sigma -values] 0]] [expr {$v0 / 2.0}]] < 0.02}]] \
    {ready sigma(dVGS) dvgs_sigma ready 1 1 target 1}
  ## the knob W*L, from the Design row's list
  set lab [.opa.dz.knob cget -values]
  opaw::use_as_knob .opa W*L
  set st [settle]
  set Le $::opaw::W(.opa,entry,L)
  set w1 [dict get [opa::inputs $id] W]
  set l1 [dict get [opa::inputs $id] L]
  opa::set_target $id [expr {$v0 / 4.0}]
  set st2 [settle]
  set w2 [dict get [opa::inputs $id] W]
  set l2 [dict get [opa::inputs $id] L]
  check {W6 the knob list offers W*L after the sizes; chosen, the Design row names it, the field of L is a found one whose tip says that it follows W, and half the figure again is met by about twice the width AND about twice the length (within 15 %: the model's own size factors)} \
    [list [lrange $lab 0 4] $st [.opa.dz.knob get] [$Le cget -state] [regexp {^L follows W: the knob of the Design row is W\*L} [opaw::tip_text $Le]] \
          $st2 [expr {[relerr [expr {$w2 / $w1}] 2] < 0.15}] [expr {[relerr [expr {$l2 / $l1}] 2] < 0.15}] \
          [expr {[relerr [opa::parse [lindex [$tv item dvgs_sigma -values] 0]] [expr {$v0 / 4.0}]] < 0.03}] [$Le get]] \
    [list {W L nf mult W*L} ready W*L readonly 1 ready 1 1 1 [opaw::field_text len $l2]]
  ## ---- issue 2315: the tall tip where the screen has room on neither side of
  ## the window, and the tip after a right-click menu (design mode off first).
  set ::opaw::W(.opa,dzon) 0
  opaw::do .opa design
  settle
  ## A window with room on neither side on this screen: as wide as that takes,
  ## in the middle, its table far enough under the screen's top for the tip.
  set t0box [tipbox $tv]
  set tw [expr {[lindex $t0box 2] - [lindex $t0box 0]}]
  set th [expr {[lindex $t0box 3] - [lindex $t0box 1]}]
  set sw [winfo screenwidth .]
  set gw [winfo width .opa]
  set gh [winfo height .opa]
  set ww [expr {max($gw, $sw - 2 * ($tw + 3) + 40)}]
  set wx [expr {($sw - $ww) / 2}]
  wm geometry .opa ${ww}x$gh+$wx+[expr {$th + 20}]
  sized .opa $ww
  ## (the window manager moves the window in its own time)
  set t0 [clock milliseconds]
  while {[winfo rooty $tv] < $th + 3 || abs([winfo rootx .opa] - $wx) > 40} {
    if {[clock milliseconds] - $t0 > 20000} { puts "note: Q2315-6 gave up waiting for the window's place: it is at [winfo rootx .opa],[winfo rooty .opa]"; break }
    update; after 20
  }
  update
  set bx [winfo rootx .opa]
  set bw [winfo width .opa]
  set tb [tipbox $tv]
  check {Q2315-6 in a window with room for the tip on neither side (both said first) and room above the table, the tip of the operating point lies over no part of the Design row and no part of the table: it stands above the table, 3 pixels over its top, inside the screen} \
    [list [expr {$bx + $bw + 3 + $tw > $sw}] [expr {$bx - 3 - $tw < 0}] [meets $tb [rootbox .opa.dz]] [meets $tb [rootbox $tv]] \
          [expr {[lindex $tb 3] == [winfo rooty $tv] - 3}] [expr {[lindex $tb 1] >= 0}]] {1 1 0 0 1 1}
  ## The tip after a right-click menu, with the real pointer of this display.
  ## A binding of these rows on the table counts the <Enter> events the table
  ## gets, so that what follows the menu's closing is read after that event
  ## has come.
  proc until {script ms} {
    set t0 [clock milliseconds]
    while {![uplevel #0 $script]} { if {[clock milliseconds] - $t0 > $ms} { return 0 }; update; after 20 }
    return 1
  }
  proc stay {ms} { set t0 [clock milliseconds]; while {[clock milliseconds] - $t0 < $ms} { update; after 20 }; update }
  lassign [winfo pointerxy .] p0x p0y
  set was_delay $::opaw::tip_delay
  set ::opaw::tip_delay 100
  set ::q_enter 0
  bind $tv <Enter> {+incr ::q_enter}
  raise .opa
  update
  $tv see id
  update
  lassign [$tv bbox id] rx ry rw rh
  set px [expr {$rx + 40}]
  set py [expr {$ry + $rh / 2}]
  set pX [expr {[winfo rootx $tv] + $px}]
  set pY [expr {[winfo rooty $tv] + $py}]
  ## (off the table first, so that the pointer's coming is an arrival)
  event generate .opa.body.pic <Motion> -warp 1 -x 20 -y 20
  stay 200
  event generate $tv <Motion> -warp 1 -x $px -y $py
  set came [until {expr {[opaw::tip_now] eq $::tv}} 10000]
  set under [expr {[winfo containing {*}[winfo pointerxy .]] eq $tv}]
  ## the right-click: its press takes the tip down, then the menu comes up at
  ## the pointer; it is closed with the pointer still on it, by the command
  ## that Escape and a click on an entry both close a menu with (a generated
  ## key would go to whichever window has the keyboard)
  opaw::tip_off $tv
  opaw::row_menu .opa $px $py $pX $pY
  set up [until {expr {[winfo exists .opa.popup] && [winfo ismapped .opa.popup]}} 5000]
  stay 300
  set e2 $::q_enter
  if {$up} { tk::MenuUnpost .opa.popup }
  set back [until {expr {$::q_enter > $::e2}} 10000]
  update
  set armed [info exists ::opaw::W(tipafter,$tv)]
  stay 700
  set tip1 [opaw::tip_now]
  ## the pointer leaves the table and comes back: the tip is there again
  event generate .opa.body.pic <Motion> -warp 1 -x 20 -y 20
  stay 200
  event generate $tv <Motion> -warp 1 -x $px -y $py
  set again [until {expr {[opaw::tip_now] eq $::tv}} 10000]
  check {Q2315-7 the pointer comes to the table (it is on it) and its tip shows; a right-click menu comes up at the pointer and is closed with the pointer on it: the table gets its <Enter>, no tip is armed by it and none shows; when the pointer has left the table and come back the tip shows again} \
    [list $under $came $up $back $armed $tip1 $again] {1 1 1 1 0 {} 1}
  ## the same with the pointer moved off the menu, onto the table beside it,
  ## before the menu is closed
  opaw::tip_off $tv
  opaw::row_menu .opa $px $py $pX $pY
  set up [until {expr {[winfo exists .opa.popup] && [winfo ismapped .opa.popup]}} 5000]
  event generate $tv <Motion> -warp 1 -x [expr {$px - 30}] -y [expr {$py - 8}]
  stay 300
  set e2 $::q_enter
  if {$up} { tk::MenuUnpost .opa.popup }
  set back [until {expr {$::q_enter > $::e2}} 10000]
  update
  set armed [info exists ::opaw::W(tipafter,$tv)]
  stay 700
  check {Q2315-8 the menu closed while the pointer rests on the table beside it: the table gets its <Enter>, no tip is armed by it and none shows} \
    [list $up $back $armed [opaw::tip_now]] {1 1 0 {}}
  ## a menu closed with the pointer on no control of the window (left of the
  ## window, which stands in the middle of the screen) brings the table no
  ## <Enter>: the pointer's next coming to the table, later, is an arrival
  opaw::tip_off $tv
  opaw::row_menu .opa $px $py $pX $pY
  set up [until {expr {[winfo exists .opa.popup] && [winfo ismapped .opa.popup]}} 5000]
  event generate .opa <Motion> -warp 1 -x -60 -y 100
  stay 300
  set out [expr {[winfo containing {*}[winfo pointerxy .]] ni [list $tv .opa.popup]}]
  set e2 $::q_enter
  if {$up} { tk::MenuUnpost .opa.popup }
  ## (longer than the window waits for the <Enter> of a menu's going)
  set wait 900
  if {[info exists ::opaw::tip_menu_wait]} { set wait [expr {$::opaw::tip_menu_wait + 400}] }
  stay $wait
  set none [expr {$::q_enter == $::e2}]
  event generate $tv <Motion> -warp 1 -x $px -y $py
  set came [until {expr {[opaw::tip_now] eq $::tv}} 10000]
  check {Q2315-9 the menu closed with the pointer left of the window, on no control of it: the table gets no <Enter> from that; the pointer's coming to the table later shows its tip} \
    [list $up $out $none $came] {1 1 1 1}
  ## the same with the pointer back on the table at once: the menu's going
  ## brought the table no <Enter>, so this one is the pointer's own
  opaw::tip_off $tv
  opaw::row_menu .opa $px $py $pX $pY
  set up [until {expr {[winfo exists .opa.popup] && [winfo ismapped .opa.popup]}} 5000]
  event generate .opa <Motion> -warp 1 -x -60 -y 100
  stay 300
  if {$up} { tk::MenuUnpost .opa.popup }
  update
  event generate $tv <Motion> -warp 1 -x $px -y $py
  set came [until {expr {[opaw::tip_now] eq $::tv}} 3000]
  check {Q2315-13 the menu closed with the pointer left of the window and the pointer back on the table at once: its tip shows (the menu brought that arrival no more than a later one)} \
    [list $up $came] {1 1}
  ## the list of a box opened and closed with the pointer resting on the box:
  ## no right-click menu of the window was up, and the box's own tip comes
  ## back as it always did
  set ::q_box {}
  foreach b [list $::opaw::W(.opa,corner) .opa.dz.knob .opa.dz.target] {
    if {[winfo exists $b] && [winfo class $b] eq {TCombobox} && [$b instate !disabled] && [opaw::has_tip $b]} { set ::q_box $b; break }
  }
  if {$::q_box eq {}} {
    skip Q2315-14 "no box of the window with a list and a tip is enabled here"
  } else {
    opaw::tip_off $tv
    set ::q_benter 0
    bind $::q_box <Enter> {+incr ::q_benter}
    event generate $::q_box <Motion> -warp 1 -x 12 -y 8
    set first [until {expr {[opaw::tip_now] eq $::q_box}} 5000]
    ttk::combobox::Post $::q_box
    stay 300
    set posted [winfo ismapped [ttk::combobox::PopdownWindow $::q_box]]
    set e3 $::q_benter
    ttk::combobox::Unpost $::q_box
    set back [until {expr {$::q_benter > $::e3}} 5000]
    set again [until {expr {[opaw::tip_now] eq $::q_box}} 3000]
    check {Q2315-14 the pointer rests on a box of the window and its tip shows; the box's list is opened and closed again: the box gets an <Enter>, and its tip comes back} \
      [list $first $posted $back $again] {1 1 1 1}
    opaw::tip_off $::q_box
  }
  ## what the rule is told of the pointer: where it is, and the row it is on
  event generate $tv <Motion> -warp 1 -x $px -y $py
  stay 200
  rename ::opaw::tip_place ::opaw::q_tip_place
  proc ::opaw::tip_place {args} { set ::q_placed $args; return [::opaw::q_tip_place {*}$args] }
  set ::q_placed {}
  tipbox $tv
  rename ::opaw::tip_place {}
  rename ::opaw::q_tip_place ::opaw::tip_place
  lassign [$tv bbox id] rx ry rw rh
  check {Q2315-15 with the pointer on the row id of the table, the rule that places the table's tip is told the pointer's place and that row's top and height on the screen} \
    [list [lrange $::q_placed 11 end] [winfo containing {*}[winfo pointerxy .]]] \
    [list [list [lindex [winfo pointerxy .] 0] [expr {[winfo rooty $tv] + $ry}] $rh] $tv]
  set ::opaw::tip_delay $was_delay
  opaw::tip_off $tv
  event generate . <Motion> -warp 1 -x [expr {$p0x - [winfo rootx .]}] -y [expr {$p0y - [winfo rooty .]}]
  update
  opaw::close
  set ::autosave_backup $ab
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"; exit 0
} else { puts "RESULT: $fail FAILED ($npass passed)"; exit 1 }
