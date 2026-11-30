## test_opa_engine.tcl -- the OP Analyzer without its window: number formats, the
## device's netlist line, the fixture deck, the wheel steps, the resident ngspice
## (src/opserver.tcl) and the engine on it (src/opa.tcl).
## Spec: doc/claude/specs/op_analyzer.md.
##
##   tests/headless/run_suites.sh --nogui test_opa_engine
##
## The rows from V on need a real ngspice, `stdbuf` and `mkfifo`; the rows from E on
## also need the sky130 models of this tree. The VP and SD rows need an ngspice
## with the pipe server (ver_54 of the fork): the one on the PATH, one registered
## for ASE-L in the real home, or the one OPA_TEST_NGSPICE names. Where one is
## missing each of those rows prints a `skip:` line that names it.
##
##   OPA_TEST_NGSPICE=<path>    an ngspice with the pipe server, for VP and SD
##   OPA_TEST_TRANSPORT=fifo    keep every analyzer on the fifo way, also on an
##                              ngspice that has the pipe server

set fail 0; set npass 0; set ran {}
proc check {name got exp} {
  global fail npass ran
  lappend ran [lindex $name 0]
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc near {name got exp {rel 1e-6}} {
  global fail npass ran
  lappend ran [lindex $name 0]
  if {[string is double -strict $got] && [string is double -strict $exp]
      && abs($got - $exp) <= $rel * (abs($exp) + abs($got)) + 1e-30} {
    puts "ok:   $name"; incr npass
  } else { puts "FAIL: $name -> {$got} (exp about {$exp}) : FAIL"; incr fail }
}
proc skip {name why} { puts "skip: $name -- $why" }
## A band names its rows once, for its skip lines; this row holds the list equal to
## the rows the band really ran.
proc band_rows {tag from rows} {
  check "$tag the rows this band skips by name are the rows it runs" [lrange $::ran $from end] $rows
}

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch opa_engine]
if {[info commands ::opa::new] eq {}} {
  source [file join $repo src opserver.tcl]
  source [file join $repo src opa.tcl]
}

## ------------------------------------------------------------------ numbers
check {N1 a current keeps three figures and a suffix} \
  [list [opa::eng 3.86e-5] [opa::eng 2.96e-4] [opa::eng 9.8e-6] [opa::eng 1.234e9] [opa::eng 0]] \
  {38.6u 296u 9.80u 1.23G 0}
check {N2 a value that rounds up to a thousand moves to the next suffix} [opa::eng 999.6e-6] 1.00m
check {N3 a voltage is a plain number with three figures} \
  [list [opa::plain 0.85] [opa::plain 1.8] [opa::plain 0.7703644] [opa::plain 0.00512]] \
  {0.850 1.80 0.770 0.00512}
check {N4 a voltage too small to read plainly takes a suffix} [opa::plain 1.2e-7] 120n
check {N5 not a number formats as nothing} [list [opa::eng abc] [opa::plain {}] [opa::eng Inf]] {{} {} {}}
check {N6 typed values: plain, exponent, suffix, meg} \
  [list [opa::parse 0.85] [opa::parse 8.5e-1] [opa::parse 850m] [opa::parse { 2u }] [opa::parse 1meg] [opa::parse 3k]] \
  {0.85 0.85 0.85 2e-6 1000000.0 3000.0}
check {N7 a bare capital M is refused with the cure} \
  [list [catch {opa::parse 3M} e] $e] \
  {1 {'3M': write meg for a million or m for a thousandth}}
check {N8 text that is no number is refused} \
  [list [catch {opa::parse abc} e] $e [catch {opa::parse {}} e] $e] \
  {1 {'abc' is not a number} 1 {nothing was typed}}

## ------------------------------------------------- the device's netlist line
set FMT "@spiceprefix@name @pinlist sky130_fd_pr__@model L=@L W=@W\n+ nf=@nf ad=@ad as=@as pd=@pd ps=@ps\n+ nrd=@nrd nrs=@nrs sa=@sa sb=@sb sd=@sd \n+ mult=@mult m=@mult"
set PROPS [dict create \
  ad {"expr('int((@nf + 1)/2) * @W / @nf * 0.29')"} as {"expr('int((@nf + 2)/2) * @W / @nf * 0.29')"} \
  pd {"expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"} ps {"expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"} \
  nrd {"expr('0.29 / @W ')"} nrs {"expr('0.29 / @W ')"} sa 0 sb 0 sd 0]
set T [opa::tokenize_format $FMT]
check {F1 the head words and the key=value items of the format} \
  [list [dict get $T head] [llength [dict get $T kv]] [lindex [dict get $T kv] 0] [lindex [dict get $T kv] end]] \
  {{@spiceprefix@name @pinlist sky130_fd_pr__@model} 14 {L @L} {m @mult}}
check {F2 a quoted value with blanks stays one item} \
  [dict get [opa::tokenize_format "@name @pinlist m L=@L W='@W * @nf ' nf=@nf"] kv] \
  {{L @L} {W {'@W * @nf '}} {nf @nf}}
proc tv {geom} {
  set out {}
  foreach {k kind v} [opa::token_values [dict create kv [dict get $::T kv] props $::PROPS] $geom] { lappend out $k=$v }
  return $out
}
## W=3 with two fingers: the drain is shared, so ad is one finger's and as is two.
check {F3 the symbol's formulas for W=3 nf=2} [tv {W 3 L 0.15 nf 2 mult 1}] \
  {L=0.15 W=3 nf=2 ad=0.435 as=0.87 pd=3.58 ps=7.16 nrd=0.0966666666667 nrs=0.0966666666667 sa=0 sb=0 sd=0 mult=1 m=1}
check {F4 the same for one finger} [lrange [tv {W 1 L 0.15 nf 1 mult 3}] 3 6] {ad=0.29 as=0.29 pd=2.58 ps=2.58}
check {F5 a quoted SPICE expression is worked out} \
  [opa::eval_raw {'@W * @nf '} {} {W 2 nf 3}] {num 6}
check {F6 a value that is not a number comes back as its text, the properties it names filled in} \
  [list [opa::eval_raw {@wvar} {wvar Wn} {}] [opa::eval_raw {@sa} {sa 0.5u} {}] [opa::eval_raw {@nosuch} {} {}]] \
  {{lit Wn} {lit 0.5u} {lit @nosuch}}
unset -nocomplain ::f7hit
set r [list [opa::eval_raw {[set ::f7hit 1]} {} {}] [opa::eval_raw {'1 + [set ::f7hit 1]'} {} {}] \
            [opa::eval_raw {'$::fail + 1'} {} {}] [opa::eval_raw {@p} {p {[set ::f7hit 1]}} {}]]
check {F7 text that would run a command or read a variable is never evaluated} \
  [list [info exists ::f7hit] [lmap x $r {lindex $x 0}]] {0 {lit lit lit lit}}
check {F8 whole numbers divide as the netlister divides them} \
  [list [opa::eval_raw {'int(@nf)/2'} {} {nf 3}] [opa::eval_raw {'1/2 + 1/4'} {} {}] [opa::eval_raw {'round(@W)/2'} {} {W 2.6}]] \
  {{num 1.5} {num 0.75} {num 1.5}}

## ---------------------------------------------- a context written by hand
## A model library with two corners that reads only what the MOS models of this
## suite's benches need, so that no row reads the whole sky130 library: the rows that
## start from a schematic name this file as the bench's models too.
set C [file join $repo sky130A models libs.tech combined]
set tiny [file join $scratch nfet_two_corners.lib.spice]
set f [open $tiny w]
foreach sec {tt ss} {
  puts $f ".lib $sec"
  foreach p {MC_MM_SWITCH=0 MC_PR_SWITCH=0 corner_factor=1 process_mc_factor=1 mismatch_factor=1} { puts $f ".param $p" }
  foreach inc [list continuous/parameters_fet_$sec.spice continuous/parameters_res_nom.spice \
                   continuous/parameters_cap_nom.spice continuous/models_global.spice \
                   continuous/models_fet/sky130_fd_pr__nfet_01v8.spice \
                   continuous/models_fet/sky130_fd_pr__pfet_01v8.spice \
                   continuous/models_fet/sky130_fd_pr__nfet_01v8_lvt.spice \
                   continuous/models_fet/sky130_fd_pr__pfet_01v8_lvt.spice corners/$sec.spice] {
    puts $f ".include [file join $C $inc]"
  }
  puts $f ".endl"
}
close $f
proc ctx_nfet {dir {over {}}} {
  global T PROPS repo tiny
  set c [dict create inst M1 cell sky130_fd_pr/nfet_01v8 type nmos sgn 1 \
    model sky130_fd_pr__nfet_01v8 devpath m.xm1.msky130_fd_pr__nfet_01v8 \
    knobs {{W len 1} {L len 0.15} {nf count 1} {mult count 1}} \
    kv [dict get $T kv] props $PROPS \
    head [list ".lib $tiny tt"] \
    pre {} temp 27 exe ngspice args {} dir $dir corner tt \
    bias {vgs 0.9 vds 0.9 vbs 0} sim {} simnote {no simulation} \
    limits {W {0.42 1010 nf} L {0.15 20.2 {}}} grid 0.005 imax_per_w 2e-3 \
    toplist {id gm gds vgs vth vds vdss}]
  return [dict merge $c $over]
}
set id [opa::new [ctx_nfet [file join $scratch nosrv]]]
set deck [opa::deck [opa::ctx $id] [opa::inputs $id]]
check {D1 every value of the device line is a deck parameter} \
  [list [regexp {\.param p_l=0\.15\n} $deck] [regexp {\.param p_ad=0\.29\n} $deck] \
        [regexp {XM1 d g 0 b sky130_fd_pr__nfet_01v8 L=\{p_l\} W=\{p_w\} nf=\{p_nf\} ad=\{p_ad\}} $deck]] {1 1 1}
check {D2 the sources and the temperature card are in the deck} \
  [list [regexp {\nVREF dref 0 0\n} $deck] [regexp {\nBID 0 d I = } $deck] [regexp {\nBG g gy V = } $deck] \
        [regexp {\n\.temp 27\n\.end\n$} $deck]] {1 1 1 1}

set lid [opa::new [ctx_nfet [file join $scratch nosrv3] [list props [dict merge $PROPS {sa 0.5u sb {[x]} sd @gone}]]]]
set ldeck [opa::deck [opa::ctx $lid] [opa::inputs $lid]]
check {D3 a value that is not a number is written as one plain word, or left out} \
  [list [regexp { sa=0\.5u } $ldeck] [regexp { sb=} $ldeck] [regexp { sd=} $ldeck] [regexp {p_sa} $ldeck]] {1 0 0 0}
dict set ::opa::A($lid,ctx) literal {sb 1.5u}
check {D4 what the netlister wrote for such a value wins} \
  [regexp { sb=1\.5u } [opa::deck [opa::ctx $lid] [opa::inputs $lid]]] 1
opa::destroy $lid

## ------------------------------------------------------------- wheel steps
## No ngspice here: the state is `new`, so a change is stored and nothing is solved.
proc inp {id n} { return [dict get [opa::inputs $id] $n] }
opa::step $id L 1 normal
check {S1 a normal notch on L=0.15 is 5 %, rounded to the 5 nm grid} [inp $id L] 0.16
opa::step $id L 1 fast
check {S2 a fast notch doubles it} [inp $id L] 0.32
opa::step $id L -1 fine
check {S3 a fine notch is one grid step} [inp $id L] 0.315
opa::set_input $id L 2
opa::step $id L 1 normal
check {S4 a normal notch on L=2 is 5 %} [inp $id L] 2.1
set note [opa::set_input $id L 0.01]
check {S5 L stops at the smallest the device allows, and says so} \
  [list [inp $id L] $note] {0.15 {L stops at 0.150: the smallest this device allows}}
opa::set_input $id W 1
opa::step $id nf 1 normal
opa::step $id nf 1 normal
check {S6 nf steps by one, and W grows to keep each finger legal} [list [inp $id nf] [inp $id W]] {3 1.26}
opa::step $id nf 1 fast
check {S7 a fast notch doubles nf} [inp $id nf] 6
opa::step $id nf -5 normal
opa::step $id nf -5 normal
check {S8 nf does not go below one} [inp $id nf] 1
opa::step $id vgs 1 normal; opa::step $id vgs 1 fast; opa::step $id vgs -1 fine
check {S9 a voltage moves 10 mV, 100 mV, 1 mV} [inp $id vgs] 1.009
opa::step $id temp 1 normal; opa::step $id temp 1 fast; opa::step $id temp -1 fine
check {S10 the temperature moves 5, 25 and 1 degrees} [inp $id temp] 56
check {S13 what is given and what is found} \
  [list [opa::is_given $id vgs] [opa::is_given $id id] [opa::is_given $id vds] [opa::is_given $id W]] {1 0 1 1}
check {S13b a found quantity cannot be set} \
  [list [catch {opa::set_input $id id 1e-5} e] $e] {1 {id is found by the tool right now; it cannot be set}}
opa::set_drive $id i
opa::set_input $id W 1
set note [opa::set_input $id id 1]
check {S11 a current far above what the width can carry is cut, and says so} \
  [list [inp $id id] $note] {0.002 {ID stops at 2.00m: more than a device of this width can carry}}
opa::set_input $id id 1e-5
opa::step $id id 1 normal; opa::step $id id 1 fast; opa::step $id id 1 fine
near {S12 a current moves 5 %, times two, 1 %} [inp $id id] [expr {1e-5 * 1.05 * 2 * 1.01}]
opa::set_diode $id 1
check {S14 with the current given and the gate tied to drain} \
  [list [opa::is_given $id vgs] [opa::is_given $id id] [opa::is_given $id vds]] {0 1 0}

## A size that is off the grid, as a schematic can have it, stays as it is until
## the user changes that size.
set oid [opa::new [ctx_nfet [file join $scratch nosrv4] {knobs {{W len 3.333} {L len 0.1525} {nf count 1} {mult count 1}}}]]
opa::set_input $oid vgs 0.7; opa::set_input $oid temp 50; opa::step $oid vds 1 normal
check {S15 a change of the bias or the temperature leaves the sizes exactly as they are} \
  [list [inp $oid W] [inp $oid L]] {3.333 0.1525}
opa::step $oid L 1 fine
check {S15b the size the user changes is the one that lands on the grid} [list [inp $oid W] [inp $oid L]] {3.333 0.16}
opa::destroy $oid
set oid [opa::new [ctx_nfet [file join $scratch nosrv5] {limits {W {0.42 {} nf} L {{} 20.2 {}}}}]]
check {S16 a limit with one end open stops only at the other end} \
  [list [opa::set_input $oid W 5000] [inp $oid W] [opa::set_input $oid L 0.01] [inp $oid L] \
        [opa::set_input $oid W 0.1] [inp $oid W]] \
  {{} 5000 {} 0.01 {W stops at 0.420: the smallest this device allows} 0.42}
opa::destroy $oid

## --------------------------------------------------------- request texts
set ::opa::A($id,params) {id gm}
opa::set_drive $id v; opa::set_diode $id 0
opa::set_input $id vgs 0.8; opa::set_input $id vds 0.9; opa::set_input $id vbs 0; opa::set_input $id temp 27
opa::set_input $id L 0.15; opa::set_input $id W 1
set ::opa::A($id,sent) [dict create]
foreach {k kind v} [opa::token_values [opa::ctx $id] {W 1 L 0.15 nf 1 mult 1}] { dict set ::opa::A($id,sent) $k $v }
set ::opa::A($id,senttemp) 27
lassign [opa::request_text $id [opa::inputs $id]] text sent st changed
check {R1 a bias change sends the sources, op and one print, and no reset} \
  [list $changed [regexp {reset} $text] [lrange [split $text \n] 0 6]] \
  {0 0 {{alter vref = 0.9} {alter gdrv gain = 1e6} {alter vai = 0} {alter vgs = 0.8} {alter eg gain = 0} {alter vas = 0} {alter vbs = 0}}}
check {R2 the request ends by dropping old results, op, and the print of the device and the three nodes} \
  [lrange [split $text \n] end-2 end] \
  {{destroy all} op {print @m.xm1.msky130_fd_pr__nfet_01v8[id] @m.xm1.msky130_fd_pr__nfet_01v8[gm] v(g) v(d) v(b)}}
set in [opa::inputs $id]; dict set in L 0.2; dict set in temp 85
lassign [opa::request_text $id $in] text sent st changed
check {R3 a size change is alterparam and reset, and the temperature follows the reset} \
  [list $changed [lrange [split $text \n] 0 1] [regexp {\nset temp = 85\ndestroy all\nop\n} $text]] \
  {1 {{alterparam p_l = 0.2} reset} 1}
set in [opa::inputs $id]; dict set in drive i; dict set in id 2e-5
lassign [opa::request_text $id $in] text
check {R4 a given current lets the drain go and turns the gate servo on} \
  [lrange [split $text \n] 0 5] \
  {{alter vref = 0.9} {alter gdrv gain = 0} {alter vai = 2e-5} {alter vgs = 0.8} {alter eg gain = 0} {alter vas = 1e6}}
dict set in diode 1
lassign [opa::request_text $id $in] text
check {R5 gate tied to drain with a given current} \
  [lrange [split $text \n] 0 5] \
  {{alter vref = 0} {alter gdrv gain = 0} {alter vai = 2e-5} {alter vgs = 0} {alter eg gain = 1} {alter vas = 0}}
set ::opa::A($id,pre_solve) {{shell sleep 1}}
check {R7 commands a suite puts in front of a solve come first} \
  [lindex [split [lindex [opa::request_text $id [opa::inputs $id]] 0] \n] 0] {shell sleep 1}
set ::opa::A($id,pre_solve) {}
set pid [opa::new [ctx_nfet [file join $scratch nosrv2] {type pmos sgn -1}]]
set ::opa::A($pid,params) {id}
foreach {k kind v} [opa::token_values [opa::ctx $pid] {W 1 L 0.15 nf 1 mult 1}] { dict set ::opa::A($pid,sent) $k $v }
set ::opa::A($pid,senttemp) 27
lassign [opa::request_text $pid [opa::inputs $pid]] text
check {R6 a PMOS is driven with the signs turned} \
  [list [lindex [split $text \n] 0] [lindex [split $text \n] 3]] {{alter vref = -0.9} {alter vgs = -0.9}}
opa::destroy $pid

## ------------------------------------------------------------- the rows
set ::opa::A($id,params) {}
unset -nocomplain ::opa::A($id,top)
check {W0 before the device has said which values it has, the rows are the list as brought and are not kept} \
  [list [lmap r [lrange [opa::rows $id] 0 6] {lindex $r 0}] [info exists ::opa::A($id,top)] [opa::row_move $id gm -1]] \
  {{id gm gds vgs vth vds vdss} 0 0}
set ::opa::A($id,params) {id gm gds vth vdsat vgs vds cgg}
check {W1 the top rows are the list the context brought; a name of another PDK finds its own} \
  [lmap r [lrange [opa::rows $id] 0 7] {lindex $r 0}] {id gm gds vgs vth vds vdsat vgst}
check {W2 the computed rows and the rest follow, each once} \
  [lmap r [lrange [opa::rows $id] 7 end] {join $r :}] {vgst:calc vdsm:calc gm_id:calc gm_gds:calc id_w:calc ft:calc cgg:rest}
check {W3 Up moves a top row and stops at the first place} \
  [list [opa::row_move $id gm -1] [opa::row_move $id gm -1] [lindex [opa::rows $id] 0 0]] {1 0 gm}
check {W4 Add brings a computed row up; Delete sends it back} \
  [list [opa::row_add $id gm_id] [lindex [opa::rows $id] 7] [opa::row_add $id gm_id] \
        [opa::row_delete $id gm_id] [opa::row_delete $id gm_id] [lindex [opa::rows $id] 7]] \
  {1 {gm_id top} 0 1 0 {vgst calc}}
set ::opa::A($id,out) [dict create id 38.6e-6 vth 0.7703644 gm_gds 30.2]
set ::opa::A($id,ref) [dict create id 46.1e-6 vth 0.7703644 gm_gds 22.9]
check {W5 the cells: now, ref and the change in percent} \
  [list [opa::cell $id id now] [opa::cell $id id ref] [opa::cell $id id change] \
        [opa::cell $id vth now] [opa::cell $id vth change] [opa::cell $id gm_gds change] [opa::cell $id gm now]] \
  {38.6u 46.1u -16% 0.770 {} +32% {}}
check {W6 the labels of the computed rows} \
  [list [opa::label vgst] [opa::label gm_id] [opa::label ft] [opa::label gds]] {vgs-vth gm/id fT gds}
opa::destroy $id

## ---------------------------------------------------- the search along a knob
## opa::seek_next knows nothing of ngspice. These rows hand it a row of the
## operating point as a formula of the knob and walk the search to its end:
## {how knob-value trials info}; `again` when the search asked for a value it had
## been given already, `endless` when it did not end.
proc walk {spec f {pts {}}} {
  for {set n 0} {$n <= 250} {incr n} {
    set v [opa::seek_next $spec $pts]
    if {[lindex $v 0] ne {try}} { return [list [lindex $v 2] [lindex $v 1] $n [lindex $v 3]] }
    set x [lindex $v 1]
    foreach p $pts { if {[lindex $p 0] == $x} { return [list again $x $n] } }
    lappend pts [list $x {*}[apply $f $x]]
  }
  return [list endless {} $n]
}
## Is the knob value a walk ended on within `tol` of `x`? No when it named none.
proc kat {r x tol} {
  set v [lindex $r 1]
  return [expr {[string is double -strict $v] && abs($v - $x) <= $tol}]
}
## A knob as the engine describes it: a size on the 5 nm grid, a count, a current,
## a voltage.
proc kspec {kind lo hi x0 target {tol {}}} {
  if {$tol eq {}} { set tol [expr {1e-4 * abs($target)}] }
  set s [dict create kind $kind lo $lo hi $hi x0 $x0 target $target tol $tol]
  switch -- $kind {
    len   { set s [dict merge $s {log 1 res 0.005 e 1e-9}] }
    count { set s [dict merge $s {log 1 res 1 e 1e-9}] }
    cur   { set s [dict merge $s {log 1 res 0 e 1e-6}] }
    volt  { set s [dict merge $s {log 0 res 0 e 1e-6}] }
  }
  return [opa::seek_spec $s]
}
set vd {x {lappend ::kxs $x; expr {0.2 / sqrt($x)}}}
set ::kxs {}
set r [walk [kspec len 0.42 1010 2 0.15] $vd]
check {K1 a size as the knob: the search starts where the knob stands, steps 5 % first, and ends on the grid in a few trials} \
  [list [lindex $r 0] [lindex $r 1] [expr {[lindex $r 2] <= 8}] [lrange $::kxs 0 1]] {grid 1.78 1 {2 2.1}}
check {K1b ... at the grid value that comes nearest to the target} \
  [lmap x {1.775 1.785} {expr {abs([apply $vd $x] - 0.15) > abs([apply $vd 1.78] - 0.15)}}] {1 1}
## The largest ratio (difference, for a voltage) between neighbours among the knob
## values a walk tried.
proc kgap {xs ratio} {
  set g 0
  set xs [lsort -real $xs]
  for {set i 1} {$i < [llength $xs]} {incr i} {
    set a [lindex $xs [expr {$i - 1}]]
    set b [lindex $xs $i]
    set d [expr {$ratio ? $b / $a : $b - $a}]
    if {$d > $g} { set g $d }
  }
  return $g
}
set ::kxs {}
set r [walk [kspec len 0.42 1010 1 3.3e-2] {x {lappend ::kxs $x; expr {1e-4 * $x}}}]
check {K2 a target hundreds of times away is reached, in steps of a factor of four and no more} \
  [list [lindex $r 0] [lindex $r 1] [expr {[lindex $r 2] <= 10}] [expr {[kgap $::kxs 1] <= 4.01}] [expr {[kgap $::kxs 1] > 3.5}]] \
  {met 330 1 1 1}
set ::kxs {}
set r [walk [kspec volt 0 1.8 0.1 5.0] {x {lappend ::kxs $x; expr {$x * 1.0}}}]
check {K2b a voltage walks in steps of 0.3 V and no more, to the end of its range} \
  [list [lrange $r 0 1] [expr {[kgap $::kxs 0] <= 0.3001}] [expr {[kgap $::kxs 0] > 0.25}]] {{near 1.8} 1 1}
## The widest range a device here has is walked in the same steps, and its far
## end is within the trials a search has: a 20 V device, and a start without an
## operating point on a 16 V one.
set ::kxs {}
set r1 [walk [kspec volt 0 20 0.1 19.99] {x {lappend ::kxs $x; expr {$x * 1.0}}}]
set r2 [walk [kspec volt 0 16 0.1 12.0] {x {expr {$x < 8 ? {} : $x * 1.0}}}]
check {K2c the far end of a 20 V range, and the valid half of a 16 V range from a start without an operating point, are within a search's trials, in steps of 0.3 V} \
  [list [lindex $r1 0] [kat $r1 19.99 2e-3] [expr {[lindex $r1 2] <= $::opa::seek_max}] [expr {[kgap $::kxs 0] <= 0.3001}] \
        [lindex $r2 0] [kat $r2 12.0 2e-3] [expr {[lindex $r2 2] <= $::opa::seek_max}]] {met 1 1 1 met 1 1}
set r [walk [kspec len 0.42 1010 2 0.001] $vd]
check {K3 a target out of reach: the knob goes to its limit, and both sides were looked at} \
  [list [lindex $r 0] [lindex $r 1] [dict get [lindex $r 3] from] [dict get [lindex $r 3] to]] {near 1010 0.42 1010}
set r [walk [kspec len 0.42 1010 2 0.5] {x {expr {0.7}}}]
check {K4 a row that holds one value over the whole range of the knob is said to be flat} \
  [list [lindex $r 0] [dict get [lindex $r 3] from] [dict get [lindex $r 3] to]] {flat 0.42 1010}
set r [walk [kspec volt 0 1.8 0.5 0.5] {x {expr {$x < 1.0 ? 0.2 : 0.9}}}]
check {K4b a row that stands still near the knob and jumps further on is not called flat: the jump is found} \
  [list [lindex $r 0] [kat $r 1.0 1e-5]] {grid 1}
set hill {x {expr {1 - ($x - 1.0) ** 2}}}
set r1 [walk [kspec volt 0 1.8 0.3 0.8] $hill]
set r2 [walk [kspec volt 0 1.8 1.4 0.8] $hill]
check {K5 a row that meets the target twice: the search stays with the solution nearest to where the knob stands} \
  [list [lindex $r1 0] [kat $r1 0.552786 1e-4] [lindex $r2 0] [kat $r2 1.447214 1e-4]] \
  {met 1 met 1}
set r [walk [kspec volt 0 1.8 0.3 1.5] $hill]
check {K5b a target above the highest the row gets: not met, and the nearest point is on the hill} \
  [list [lindex $r 0] [kat $r 1.0 0.2]] {near 1}
## What is known may hold the target between two pairs of neighbours, and a
## point that meets it: the next step is about whichever lies nearest to the knob.
set sp [kspec volt 0 1.8 1.0 0 1e-9]
set t1 [opa::seek_next $sp {{0.4 -1} {0.5 1} {0.7 1} {1.0 1} {1.3 1} {1.4 1} {1.5 -1}}]
set t2 [opa::seek_next $sp {{0.5 0} {0.7 1} {1.0 1} {1.3 1} {1.4 1} {1.5 -1}}]
set t3 [opa::seek_next $sp {{0.9 0} {1.0 1} {1.3 1} {1.4 1} {1.5 -1}}]
set t4 [opa::seek_next $sp {{0.4 -1} {0.5 1} {1.4 1} {1.5 -1}}]
set t5 [opa::seek_next $sp {{0.8 0} {1.0 1} {1.1 0}}]
check {K5c of two pairs with the target between them the nearer is closed in on; a point that meets the target ends the search only when no pair is nearer, and of two such points the nearer is taken; the knob's own place is tried first} \
  [list [lindex $t1 0] [expr {[lindex $t1 1] > 1.4 && [lindex $t1 1] < 1.5}] \
        [lindex $t2 0] [expr {[lindex $t2 1] > 1.4 && [lindex $t2 1] < 1.5}] [lrange $t3 0 2] $t4 [lrange $t5 0 2]] \
  {try 1 try 1 {done 0.9 met} {try 1.0} {done 1.1 met}}
## The knob was moved by hand, far from the points an earlier search left: the
## stretch between is walked from the knob's side before anything is concluded,
## so the solution next to the knob is the one found. (A row with a hill at 1.5.)
set peak {x {expr {1 - ($x - 1.5) ** 2}}}
set known {}
foreach x {0.3 0.5 0.7 0.9 1.8} { lappend known [list $x [apply $peak $x]] }
set r [walk [kspec volt 0 1.8 1.8 0.95] $peak $known]
set far [opa::seek_next [kspec volt 0 1.8 1.8 [apply $peak 0.5]] $known]
check {K5d a stretch between the knob and what an earlier search left is walked from the knob's side: the solution next to the knob is found, and a point that meets the target beyond the stretch does not end the search} \
  [list [lindex $r 0] [kat $r 1.723607 2e-4] [expr {[lindex $r 2] <= 12}] $far] {met 1 1 {try 1.5}}
## A hill narrower than a step, next to the row's nearest point: the row is
## looked at more closely there, and the solution on the knob's side is found.
## Where the hill stays below the target, the nearest point is on its top.
set spike {x {expr {1 - 4 * ($x - 1.7) ** 2}}}
set r1 [walk [kspec volt 0 1.8 1.8 0.98] $spike]
set r2 [walk [kspec volt 0 1.8 1.8 1.2] $spike]
check {K5e a hill narrower than a step next to the row's nearest point is found: the solution on the knob's side; a target above the hill ends on its top} \
  [list [lindex $r1 0] [kat $r1 1.770711 2e-4] [lindex $r2 0] [kat $r2 1.7 0.04]] {met 1 near 1}
set r [walk [kspec len 0.42 1010 2 0.02] {x {expr {$x > 7.3 ? {} : 0.2 / sqrt($x)}}}]
check {K6 sizes without an operating point bound the search: where the row comes nearest there, it ends at the last size that has one} \
  [list [lindex $r 0] [lindex $r 1] [dict get [lindex $r 3] hw] [dict get [lindex $r 3] lw] [expr {[lindex $r 2] <= 40}]] {near 7.3 7.305 {} 1}
set ::kbad 0
set r [walk [kspec len 0.42 1010 2 0.02] {x {if {$x > 7.3} { incr ::kbad; return {{} hard} }; expr {0.2 / sqrt($x)}}}]
check {K6b a point marked as one not to come near again is tried once, and the search ends short of it} \
  [list [lindex $r 0] $::kbad [expr {[lindex $r 1] <= 7.3}] [expr {[dict get [lindex $r 3] hw] > 7.3}]] {near 1 1 1}
set ::kbad 0
set r [walk [kspec len 0.42 1010 2 0.02] {x {if {$x > 50} { incr ::kbad; return {} }; expr {0.2 * sqrt($x)}}}]
check {K6e ... and the same on the upper side} \
  [list [lindex $r 0] [lindex $r 1] $::kbad [expr {[dict get [lindex $r 3] hw] > 50}] [dict get [lindex $r 3] lw]] {near 0.42 1 1 {}}
## A knob without a grid comes within a thousandth of its range of such a point
## and no nearer: the trials are counted.
set r [walk [kspec volt 0 1.8 0.5 5.0] {x {expr {$x > 1.2345 ? {} : $x * 1.0}}}]
check {K6d a voltage closes in on a point without an operating point to a thousandth of its range, in few trials} \
  [list [lindex $r 0] [expr {[string is double -strict [lindex $r 1]] && 1.2345 - [lindex $r 1] >= 0 && 1.2345 - [lindex $r 1] <= 2e-3}] \
        [expr {[lindex $r 2] <= 22}]] {near 1 1}
## On the side where the row moves away from the target, a size without an
## operating point ends the walk and is not closed in on: the answer is not there.
set ::kbad 0
set r [walk [kspec len 0.42 1010 100 16.5] {x {if {$x < 6} { incr ::kbad; return {} }; expr {15.8 * (1 - exp(-$x / 200.0))}}}]
check {K6c a size without an operating point on the side that cannot hold the answer is met once and left alone} \
  [list [lindex $r 0] [lindex $r 1] $::kbad [expr {[dict get [lindex $r 3] lw] < 6}] [dict get [lindex $r 3] hw]] {near 1010 1 1 {}}
set r [walk [kspec len 0.42 1010 0.5 0.1] {x {expr {$x < 3 ? {} : 0.2 / sqrt($x)}}}]
check {K7 a search that starts where there is no operating point walks to where there is one, and meets the target} \
  [lrange $r 0 1] {met 4}
set ::kxs {}
set r [walk [kspec len 0.42 1010 2 0.1] {x {lappend ::kxs $x; return {}}}]
check {K8 no operating point anywhere: said, after both ends of the range were tried, in steps of a factor of two} \
  [list [lindex $r 0] [lindex $r 1] [dict get [lindex $r 3] from] [dict get [lindex $r 3] to] [expr {[lindex $r 2] <= 20}] \
        [expr {[kgap $::kxs 1] <= 2.01}] [expr {[kgap $::kxs 1] > 1.9}]] {none {} 0.42 1010 1 1 1}
set ::kbad 0
set r [walk [kspec len 0.42 1010 2 0.1] {x {if {$x > 2} { incr ::kbad; return {{} hard} }; return {}}}]
check {K8b with no operating point so far, a side that ends in a point not to come near again is left alone} \
  [list [lindex $r 0] $::kbad] {none 1}
set sq {x {expr {$x > 0.5 ? 1e-3 * ($x - 0.5) ** 2 : 1e-9 * exp(($x - 0.5) / 0.03)}}}
set r [walk [kspec volt 0 1.8 0.9 2e-4] $sq]
check {K9 a voltage as the knob meets the target within the tolerance} \
  [list [lindex $r 0] [expr {[string is double -strict [lindex $r 1]] && abs([apply $sq [lindex $r 1]] - 2e-4) <= 2e-8}] \
        [expr {[lindex $r 2] <= 10}]] {met 1 1}
set r [walk [kspec volt 0 1.8 0.9 0 2e-5] {x {expr {$x - 0.4321}}}]
check {K9b a target of zero is met as well} [list [lindex $r 0] [kat $r 0.4321 2e-5]] {met 1}
set r [walk [kspec cur 1e-12 2e-3 2e-5 1e-3] {x {expr {sqrt(2 * 5e-3 * $x)}}}]
check {K10 a current as the knob} [list [lindex $r 0] [kat $r 1e-4 1e-7]] {met 1}
set r1 [walk [kspec count 1 1000 1 3.3e-4] {x {expr {1e-5 * $x}}}]
set r2 [walk [kspec count 1 4 1 3.3e-4] {x {expr {1e-5 * $x}}}]
set r3 [walk [kspec count 3 3 3 3.3e-4] {x {expr {1e-5 * $x}}}]
check {K11 a count as the knob: a whole number; its limit; a range of one value} \
  [list [lrange $r1 0 1] [lrange $r2 0 1] [lrange $r3 0 2]] {{met 33} {near 4} {near 3 1}}
set r [walk [kspec len 0.42 1010 3.333 0.2] {x {expr {0.2 / sqrt($x / 3.333)}}}]
check {K12 a knob that stands off the grid and meets the target stays where it is} [lrange $r 0 2] {met 3.333 1}
set r [walk [kspec volt 0 1.8 0.2 0.999] {x {expr {tanh(50 * ($x - 1.3))}}}]
check {K13 a row that bends sharply still ends} \
  [list [expr {[lindex $r 0] in {met grid}}] [expr {[lindex $r 2] <= 40}]] {1 1}
## A row that jumps past the target, as at the edge of a model bin: a line through
## two points lands a hundredth from one end every time, so the search has to see
## that such a trial did not help and take the middle. Within a search's sixty
## trials, whichever side of the jump is the far one, and on a grid as well.
set r1 [walk [kspec volt 0 1.8 0.5 0 2e-5] {x {expr {$x < 1.0 ? -1 : 100}}}]
set r2 [walk [kspec volt 0 1.8 1.5 0 2e-5] {x {expr {$x < 1.0 ? -100 : 1}}}]
set r3 [walk [kspec len 0.42 1010 2 0.5] {x {expr {$x < 333.333 ? 0.2 : 70.0}}}]
check {K13b a row that jumps past the target is closed in on to the knob's last digit, within the trials a search has} \
  [list [lindex $r1 0] [kat $r1 1.0 1e-5] [expr {[lindex $r1 2] <= 60}] \
        [lindex $r2 0] [kat $r2 1.0 1e-5] [expr {[lindex $r2 2] <= 60}] \
        [lrange $r3 0 1] [expr {[lindex $r3 2] <= 60}]] {grid 1 1 grid 1 1 {grid 333.33} 1}
set r [walk [kspec volt 0 1.8 0.9 -0.2 2e-5] {x {expr {$x - 1.3}}}]
check {K14 a target below zero} [list [lindex $r 0] [kat $r 1.1 2e-5]] {met 1}
## A knob that stands outside its range (a size the schematic has below the
## device's smallest): met there, it stays; else every other trial is inside.
set ::kout {}
set f {x {lappend ::kout $x; expr {0.2 / sqrt($x)}}}
set r1 [walk [kspec len 0.42 1010 0.3 [expr {0.2 / sqrt(0.3)}]] $f]
set ::kout {}
set r2 [walk [kspec len 0.42 1010 0.3 0.15] $f]
set k2 $::kout
set r3 [walk [kspec len 0.42 1010 0.3 0.33] $f]
check {K15 a knob that stands outside its range stays when the target is met there; a search from there goes inside the range; a target that is met only between there and the range ends at the range's end, as not met} \
  [list [lrange $r1 0 2] [lrange $r2 0 1] [lindex $k2 0] \
        [lsort -unique [lmap x [lrange $k2 1 end] {expr {$x >= 0.42 && $x <= 1010}}]] [lrange $r3 0 1]] \
  {{met 0.3 1} {grid 1.78} 0.3 1 {near 0.42}}
## ... also when it stands many steps outside: the stretch between it and the
## range, in which nothing can be tried, does not hold back a value that meets
## the target.
set r4 [walk [kspec len 0.42 1010 0.09 [expr {0.2 / sqrt(16)}]] $f]
set r5 [walk [kspec len 0.42 1010 0.05 [expr {0.2 / sqrt(400)}]] $f]
check {K15b a knob that stands many steps outside its range: a value inside the range that meets the target is found as met} \
  [list [lrange $r4 0 1] [expr {[lindex $r4 2] <= 10}] [lrange $r5 0 1] [expr {[lindex $r5 2] <= 12}]] {{met 16} 1 {met 400} 1}

## ------------------------------------ design mode without ngspice
## The analyzer is `new`: what is asked for is stored and nothing is solved.
set kid [opa::new [ctx_nfet [file join $scratch nosrv_dz]]]
proc kdz {k} { return [dict get [opa::design $::kid] $k] }
opa::design_on $kid vth W 0.15
opa::step_target $kid 1 normal; set a [kdz value]
opa::step_target $kid 1 fast; set b [kdz value]
opa::step_target $kid -1 fine
check {KT1 a notch on a target that is a voltage: 10 mV, with Shift 100 mV, with Ctrl 1 mV} [list $a $b [kdz value]] {0.16 0.26 0.259}
opa::design_on $kid gm W 1e-3
opa::step_target $kid 1 normal; set a [kdz value]
opa::step_target $kid 1 fast; set b [kdz value]
opa::step_target $kid 1 fine
check {KT2 a notch on any other target: 5 %, times two, 1 %} \
  [list [expr {abs($a - 1.05e-3) < 1e-12}] [expr {abs($b - 2.1e-3) < 1e-12}] [expr {abs([kdz value] - 2.121e-3) < 1e-12}]] {1 1 1}
opa::design_on $kid gm W 0
check {KT3 a target of zero that is no voltage has no step to take, and says so} \
  [list [catch {opa::step_target $kid 1 normal} e] $e [kdz value]] {1 {a target of 0 has no step to take: type a value} 0}
check {KT4 the texts of a target: four figures, no zeros at the end of a fraction} \
  [list [opa::target_text volt 0.15] [opa::target_text volt 0.1262198] [opa::target_text other 1.049e-4] \
        [opa::target_text other 15.0008] [opa::target_text other 4.765e-3] [opa::target_text volt 6e-8] [opa::target_text other abc]] \
  {0.15 0.1262 104.9u 15 4.765m 60n {}}
check {KT5 the knob's range: a count keeps the size it divides legal; with the current given the width starts on the grid where the current can be carried} \
  [list [opa::knob_range $kid nf [dict merge [opa::inputs $kid] {W 1}]] \
        [opa::knob_range $kid W [dict merge [opa::inputs $kid] {drive i id 1.2345e-3}]] \
        [opa::knob_range $kid W [dict merge [opa::inputs $kid] {drive i id 1.5e-3}]] \
        [opa::knob_range $kid mult [dict merge [opa::inputs $kid] {drive i id 1.5e-2 W 1}]] \
        [opa::knob_range $kid L [dict merge [opa::inputs $kid] {drive i id 1.5e-3}]] \
        [opa::knob_range $kid W [dict merge [opa::inputs $kid] {drive v id 1.5e-3}]]] \
  {{1 2} {0.62 1010} {0.75 1010} {8 1000} {0.15 20.2} {0.42 1010}}
## A voltage's range comes from the context when it names one, else from the
## opening bias; it does not follow the knob.
set r0 [opa::knob_range $kid vgs [dict merge [opa::inputs $kid] {vgs 1.7}]]
dict set ::opa::A($kid,ctx) vmax {vgs 3.3 vds 5}
set r1 [list [opa::knob_range $kid vgs [opa::inputs $kid]] [opa::knob_range $kid vds [opa::inputs $kid]]]
dict unset ::opa::A($kid,ctx) vmax
dict set ::opa::A($kid,ctx) limits {}
set r2 [list [opa::knob_range $kid W [dict merge [opa::inputs $kid] {W 50}]] [opa::knob_range $kid W [dict merge [opa::inputs $kid] {W 0.5}]]]
check {KT6 a voltage's range is the context's, else twice the opening bias and 1.8 V at least; an open size end is a thousand times the opening size; neither follows the knob} \
  [list $r0 $r1 $r2] {{0 1.8} {{0 3.3} {0 5}} {{0.005 1000} {0.005 1000}}}
## More points than a search can use: the nearest stay, and so does every point
## the search is not to come near again.
opa::design_on $kid vth W 0.5
set pts {{900 {} hard}}
for {set i 0} {$i < 60} {incr i} { lappend pts [list [expr {1 + $i * 0.5}] 0.4] }
set ::opa::A($kid,memo) [dict create sig [opa::_seek_sig $kid [opa::inputs $kid]] pts $pts]
opa::_seek_begin $kid
set kept [dict get $::opa::A($kid,memo) pts]
check {KT7 of more points than a search can use the nearest stay, with every point not to come near again} \
  [list [llength $kept] [lsearch -exact $kept {900 {} hard}] [lindex [lsort -real [lmap q [lrange $kept 1 end] {lindex $q 0}]] end]] {25 0 12.5}
## A start at zero on a knob that is searched by its logarithm (a current that
## stands at zero) is moved to the low end of the range.
set ::opa::A($kid,in) [dict merge [opa::inputs $kid] {drive i id 0}]
opa::design_on $kid gm id 1e-4
check {KT8 a current that stands at zero starts its search at the low end of its range} \
  [list [dict get [opa::_seek_spec $kid [opa::inputs $kid]] x0] [catch {opa::seek_next [opa::_seek_spec $kid [opa::inputs $kid]] {}} v] [lindex $v 0]] \
  {1e-12 0 try}
## A voltage or a current that the user has put beyond the range takes the range
## with it; a size does not.
set ::opa::A($kid,in) [dict merge [opa::inputs $kid] {drive v vgs 2.5 W 0.3}]
dict set ::opa::A($kid,ctx) limits {W {0.42 1010 nf} L {0.15 20.2 {}}}
opa::design_on $kid vth vgs 0.5
set sv [opa::_seek_spec $kid [opa::inputs $kid]]
opa::design_on $kid vth W 0.5
set sw [opa::_seek_spec $kid [opa::inputs $kid]]
check {KT10 a voltage put beyond its range by hand takes the range with it, a size below the device's smallest does not} \
  [list [dict get $sv lo] [dict get $sv hi] [dict get $sv x0] [dict get $sw lo] [dict get $sw hi] [dict get $sw x0]] {0 2.5 2.5 0.42 1010 0.3}
## A row that holds nothing where the device has an operating point is not
## called a missing operating point.
opa::design_on $kid vth W 0.5
set ::opa::A($kid,memo) [dict create sig x pts {{1 {} novalue} {2 {} novalue}}]
set m1 [opa::_seek_msg $kid [opa::design $kid] {} none {from 1 to 2 lw {} hw {}} 2 5]
set ::opa::A($kid,memo) [dict create sig x pts {{1 {}} {2 {}}}]
set m2 [opa::_seek_msg $kid [opa::design $kid] {} none {from 1 to 2 lw {} hw {}} 2 5]
check {KT9 a row without a value where the device has an operating point is said to have no value} \
  [list $m1 $m2] {{vth has no value at any W the search tried  (2 solves, 5 ms)} {no operating point with W between 1 and 2  (2 solves, 5 ms)}}
opa::destroy $kid

## --------------------------------------------------- the resident ngspice
set exe {}
catch {
  set s [ase::sim_status ngspice]
  if {[dict get $s ok]} { set exe [dict get $s exe] }
}
if {$exe eq {}} { set exe [lindex [auto_execok ngspice] 0] }
set have_srv [expr {$exe ne {} && [auto_execok stdbuf] ne {} && [auto_execok mkfifo] ne {}}]
set lib [file join $repo sky130A models libs.tech combined sky130.lib.spice]
set have_models [expr {$have_srv && [file exists $lib]
                       && [file exists [file join $C continuous models_fet sky130_fd_pr__nfet_01v8.spice]]}]

## An ngspice that has the pipe server, for the rows about it: the one named in
## OPA_TEST_NGSPICE, the one the rows above run, or one registered in the real
## home. OPA_TEST_TRANSPORT=fifo keeps every analyzer of this run on the fifo way.
set pexe {}
set pcand {}
if {[info exists ::env(OPA_TEST_NGSPICE)]} { lappend pcand $::env(OPA_TEST_NGSPICE) }
if {$exe ne {}} { lappend pcand [lindex [auto_execok $exe] 0] }
catch {
  set f [open [file join [test_real_home] .xschem ase_simulators] r]
  set t [read $f]
  close $f
  foreach ln [split $t \n] {
    if {[regexp {^\s*ase::sim_reg[i]ster\s+(\S+)\s+(\S+)} $ln -> nm path]
        && [string match *ngspice* [file tail $path]]} { lappend pcand $path }
  }
}
foreach c $pcand {
  if {$c eq {} || ![file executable $c] || [auto_execok sh] eq {}} { continue }
  if {[dict get [opserver::caps $c $scratch] server_version] ne {}} { set pexe $c; break }
}
set no_pexe "needs an ngspice with a pipe server (ver_54 of the fork): none on the PATH, in OPA_TEST_NGSPICE or registered in [file join [test_real_home] .xschem ase_simulators]"
if {[info exists ::env(OPA_TEST_TRANSPORT)]} { set ::opserver::transport $::env(OPA_TEST_TRANSPORT) }

proc child_of {guard} {
  set kid {}
  catch {
    set f [open /proc/$guard/task/$guard/children r]
    set kid [lindex [read $f] 0]
    close $f
  }
  return $kid
}
## Gone, or finished and only waiting to be collected by its parent.
proc gone {pid} {
  for {set i 0} {$i < 60} {incr i} {
    if {$pid eq {} || ![file exists /proc/$pid]} { return 1 }
    set st {}
    catch { set f [open /proc/$pid/stat r]; set st [read $f]; close $f }
    if {[regexp {\) Z } $st]} { return 1 }
    after 100
  }
  return 0
}
proc pause {ms} { set ::pz 0; after $ms {set ::pz 1}; vwait ::pz }

## The rows of one server, in the way `tr` (fifo or pipe); their names start with P.
proc server_rows {P exe tr} {
  global scratch repo
  set h [opserver::start -exe $exe -dir [file join $scratch srv_$tr] -transport $tr]
  set r [opserver::call $h "echo hello" 30000]
  check "${P}1 a request is answered up to its marker" \
    [list [dict get $r ok] [lindex [split [string trim [dict get $r reply]] \n] end] [dict get $r why] [opserver::transport $h]] \
    [list 1 hello {} $tr]
  set ::got {}
  foreach v {1 2 3} {
    opserver::request $h "echo n$v" -command [list apply {{v a} { lappend ::got "$v:[string trim [dict get $a reply]]" }} $v]
  }
  opserver::call $h "echo last"
  check "${P}2 queued requests are answered in order, each with its own text" $::got {1:n1 2:n2 3:n3}
  check "${P}3 print answers are read into a dict" \
    [opserver::parse_print "@m.x1.m1\[gm\] = 2.5e-04\nv(g) = 9.000000e-01\nnoise here\nx = notanumber\nnote = \{abc\nq = \"1\n"] \
    {gm 2.5e-04 v(g) 9.000000e-01}
  ## The pipe server says how many commands of a request failed; the fifo way cannot.
  set r0 [opserver::call $h "echo fine"]
  set r1 [opserver::call $h "alter vnothere = 1\necho after"]
  check "${P}8 the answer says how many commands failed, where the server counts them" \
    [list [dict get $r0 errors] [dict get $r1 errors] [string trim [dict get $r1 reply]] \
          [regexp {vnothere|no circuit} [dict get $r1 stderr]]] \
    [expr {$tr eq {pipe} ? {0 1 after 1} : {{} {} after 1}}]
  set guard $::opserver::S($h,pid)
  pause 200
  set kid [child_of $guard]
  set r [opserver::call $h "shell sleep 5" 400]
  check "${P}4 a request past its deadline fails with the reason and takes the server down" \
    [list [dict get $r ok] [dict get $r why] [opserver::alive $h]] {0 {no answer within 400 ms} 0}
  set r [opserver::call $h "echo again"]
  check "${P}5 a request to a server that is down fails at once with the same reason" \
    [list [dict get $r ok] [dict get $r why]] {0 {no answer within 400 ms}}
  opserver::stop $h
  check "${P}6 no process is left behind" [list [gone $guard] [gone $kid] [expr {$kid ne {}}]] {1 1 1}

  ## The owner goes away without stopping its server: ngspice has to end and the
  ## scratch folder has to go with it.
  set odir [file join $scratch orphan_$tr]
  set f [open [file join $scratch owner_$tr.tcl] w]
  puts $f "source [list [file join $repo src opserver.tcl]]"
  puts $f {lassign $argv d exe tr; file mkdir $d; close [open [file join $d .opa-scratch] w]}
  puts $f {set h [opserver::start -exe $exe -dir $d -transport $tr]}
  puts $f {set r [opserver::call $h "echo up" 30000]}
  puts $f {after 300; set kid {}; catch {set f [open /proc/$::opserver::S($h,pid)/task/$::opserver::S($h,pid)/children r]; set kid [lindex [read $f] 0]; close $f}}
  puts $f {puts "$::opserver::S($h,pid) $kid [dict get $r ok]"; exit 0}
  close $f
  if {[auto_execok tclsh] eq {}} {
    skip ${P}7 "needs tclsh on the PATH"
    lappend ::ran ${P}7
  } else {
    set res {}
    catch {set res [exec tclsh [file join $scratch owner_$tr.tcl] $odir $exe $tr]}
    lassign $res oguard okid ook
    set dirgone 0
    for {set i 0} {$i < 80 && !$dirgone} {incr i} { if {[file exists $odir]} { after 100 } else { set dirgone 1 } }
    check "${P}7 when the owner is gone ngspice ends and the scratch folder is removed" \
      [list $ook [expr {$okid ne {}}] [gone $okid] [gone $oguard] $dirgone] {1 1 1 1 1}

    ## The same with an owner that has ended and that nobody collects: its pid
    ## still answers a signal for as long as its parent sleeps.
    set zdir [file join $scratch zombie_$tr]
    set zout [file join $scratch zombie_$tr.out]
    file delete -force $zout
    ## `exec sleep`: a shell that waited for its sleep would collect the owner too.
    exec sh -c {"$@" > "$0" 2>&1 & exec sleep 9} $zout tclsh [file join $scratch owner_$tr.tcl] $zdir $exe $tr &
    set res {}
    for {set i 0} {$i < 80 && [llength $res] < 3} {incr i} {
      after 100
      catch { set f [open $zout r]; set res [read $f]; close $f }
    }
    lassign $res zguard zkid zok
    set zgone 0
    for {set i 0} {$i < 60 && !$zgone} {incr i} { if {[file exists $zdir]} { after 100 } else { set zgone 1 } }
    ## The owner is the parent of the guard.
    set zowner {}
    foreach p [glob -nocomplain -directory /proc -tails {[0-9]*}] {
      set st {}
      catch { set f [open /proc/$p/stat r]; set st [read $f]; close $f }
      if {[regexp {\((tclsh[^)]*)\) Z } $st]} { lappend zowner $p }
    }
    check "${P}7b an owner that ended and was not collected by its parent counts as gone" \
      [list $zok [expr {$zkid ne {}}] $zgone [expr {$zgone ? [gone $zkid] : 0}] [expr {[llength $zowner] >= 1}]] {1 1 1 1 1}
  }

  ## An ngspice that is killed: the next request is answered with a reason, the
  ## call comes back, and the guard does not wait around for an owner that lives.
  set h [opserver::start -exe $exe -dir [file join $scratch srv2_$tr] -transport $tr]
  opserver::call $h "echo up" 30000
  set guard $::opserver::S($h,pid)
  pause 200
  set kid [child_of $guard]
  catch {exec kill -9 $kid}
  ## Wait until it has ended, without serving an event: the server has not heard
  ## of it when the request is made.
  set kg [gone $kid]
  set t0 [clock milliseconds]
  set r [opserver::call $h "echo x" 4000]
  set gg [gone $guard]
  set ms [expr {[clock milliseconds] - $t0}]
  check "${P}9 a request to an ngspice that was killed comes back with the reason, and the guard ends soon" \
    [list [expr {$kid ne {}}] $kg [dict get $r ok] [expr {[dict get $r why] ne {}}] [opserver::alive $h] $gg [expr {$ms < 3500}]] \
    {1 1 0 1 0 1 1}
  opserver::stop $h

  ## What ngspice said before it ended goes to the first request somebody waits
  ## for, not to one in front of it that nobody listens to.
  set h [opserver::start -exe $exe -dir [file join $scratch srv3_$tr] -transport $tr]
  opserver::call $h "echo up" 30000
  set ::r10 {}
  opserver::request $h "alter vnothere = 1\nquit" -timeout 5000
  opserver::request $h "echo never" -timeout 5000 -command [list apply {{a} { set ::r10 $a }}]
  for {set i 0} {$i < 80 && $::r10 eq {}} {incr i} { pause 100 }
  check "${P}10 what ngspice said before it ended reaches the first request that has a listener" \
    [list [expr {$::r10 ne {}}] [expr {$::r10 ne {} && ![dict get $::r10 ok]}] \
          [expr {$::r10 ne {} && [regexp {vnothere|no circuit} [dict get $::r10 stderr]]}]] {1 1 1}
  opserver::stop $h
}

## Run the guard's text on a command under `sh -x`, end the guard with TERM after
## `ms`, and return {how often its command was signalled once the guard waited for
## it, how often of those with -9, is the command gone, is the guard gone}.
proc guard_run {tag cmd ms} {
  global scratch
  set d [file join $scratch guard_$tag]
  file mkdir $d
  set tr [file join $scratch guard_$tag.trace]
  set g [exec sh -x -c $::opserver::guard opserver-guard [pid] $d {*}$cmd < /dev/null > /dev/null 2> $tr &]
  pause $ms
  catch {exec kill $g}
  set gg [gone $g]
  set f [open $tr r]; set t [read $f]; close $f
  if {![regexp -line {^\+ child=([0-9]+)$} $t -> kid]} { return [list no-child-line $t] }
  set i [string first "\n+ wait $kid" $t]
  set after [string range $t [expr {$i < 0 ? 0 : $i}] end]
  return [list [regexp -all -line "^\\+ kill (-9 )?${kid}( |\$)" $after] [regexp -all -line "^\\+ kill -9 ${kid}\$" $t] [gone $kid] $gg]
}
set g_from [llength $ran]
if {[auto_execok sh] eq {} || ![file isdirectory /proc/[pid]]} {
  foreach r {GS0 GS1 GS2 GS3} { skip $r "needs sh and /proc" }
} else {
  ## A command that has ended by itself: the guard waits a moment for an owner
  ## that lives, and a stop in that time signals nobody.
  check {GS1 a stop after the command has ended by itself signals nothing} [guard_run ended {true} 400] {0 0 1 1}
  ## A command that ends on TERM has been collected when the second signal is due.
  check {GS2 a command that ends on the first signal gets no second one} [guard_run obeys {sleep 30} 400] {1 0 1 1}
  ## One that does not is still the guard's own child, and is ended.
  check {GS3 a command that ignores the first signal is ended with the second} \
    [guard_run deaf [list sh -c {trap "" TERM; while :; do sleep 1; done}] 400] {2 1 1 1}
  band_rows GS0 $g_from {GS1 GS2 GS3}
}

set v_from [llength $ran]
if {!$have_srv} {
  foreach r {V0 V1 V2 V3 V8 V4 V5 V6 V7 V7b V9 V10} { skip $r "needs ngspice, stdbuf and mkfifo" }
} else {
  server_rows V $exe fifo
  band_rows V0 $v_from {V1 V2 V3 V8 V4 V5 V6 V7 V7b V9 V10}
}
set vp_from [llength $ran]
if {$pexe eq {}} {
  foreach r {VP0 VP1 VP2 VP3 VP8 VP4 VP5 VP6 VP7 VP7b VP9 VP10} { skip $r $no_pexe }
} else {
  server_rows VP $pexe pipe
  band_rows VP0 $vp_from {VP1 VP2 VP3 VP8 VP4 VP5 VP6 VP7 VP7b VP9 VP10}
}

## ------------------------------------------------------- the engine, live
proc out {id k} {
  set o [opa::outputs $id]
  if {[dict exists $o $k]} { return [dict get $o $k] }
  return nan
}
proc relerr {a b} {
  ## A value that is no number (no operating point) is as far off as can be.
  if {[catch {expr {abs($a - $b) / (abs($b) + 1e-30)}} r]} { return 1 }
  return $r
}
## Run one deck in a fresh ngspice and read what it prints.
proc fresh {tag deck} {
  global scratch exe
  set dir [file join $scratch cold_$tag]; file mkdir $dir
  set f [open [file join $dir cold.spice] w]; puts -nonewline $f $deck; close $f
  set old [pwd]; cd $dir
  catch {exec timeout 150 $exe -b cold.spice < /dev/null 2>@1} log
  cd $old
  return [opserver::parse_print $log]
}
## A fresh ngspice on the fixture at these inputs: the answer the resident one must give.
proc cold {id in tag} {
  set ctx [opa::ctx $id]
  dict set ctx temp [dict get $in temp]
  set saved $::opa::A($id,sent); set st $::opa::A($id,senttemp)
  set ::opa::A($id,sent) [dict create]
  foreach {k kind v} [opa::token_values $ctx [opa::_geom $ctx $in]] { dict set ::opa::A($id,sent) $k $v }
  set ::opa::A($id,senttemp) [dict get $in temp]
  set text [lindex [opa::request_text $id $in] 0]
  set ::opa::A($id,sent) $saved; set ::opa::A($id,senttemp) $st
  return [fresh $tag [string map [list "\n.end\n" "\n.control\n$text\n.endc\n.end\n"] [opa::deck $ctx $in]]]
}
## Make the next solve last a second, so that it is still under way afterwards.
proc slow_next {id} { set ::opa::A($id,pre_solve) {{shell sleep 1}} }
proc slow_off {id} { set ::opa::A($id,pre_solve) {} }
proc servers_up {} {
  set n 0
  foreach k [array names ::opserver::S *,state] { if {$::opserver::S($k) eq {up}} { incr n } }
  return $n
}

set E_ROWS {P1 P2 E1 E2 T3 T3b E4 E5 E6 E7 E8 E9 G1 G1b G2 G3 G3b E15 G4 G5 G6 G7 E10 E11 G9 E12 E12a E12b E13 E13b E13c E13d G8 G8b G10 E14}
set e_from [llength $ran]
if {!$have_models} {
  foreach r [linsert $E_ROWS 0 E0] { skip $r "needs ngspice, stdbuf, mkfifo and the sky130 models" }
} else {
  ## A PMOS: the window's VSG and VSD are positive. The answer to compare with is a
  ## fresh ngspice on a deck written here, with the source at 1.8 V as in a circuit.
  set pctx [ctx_nfet [file join $scratch peng] [list exe $exe type pmos sgn -1 \
              cell sky130_fd_pr/pfet_01v8 model sky130_fd_pr__pfet_01v8 \
              devpath m.xm1.msky130_fd_pr__pfet_01v8 bias {vgs 0.85 vds 0.9 vbs 0}]]
  set pid [opa::new $pctx]
  opa::connect $pid
  set st [opa::wait $pid]
  set PX "XM1 d g s s sky130_fd_pr__pfet_01v8 L=0.15 W=1 nf=1 ad=0.29 as=0.29 pd=2.58 ps=2.58 nrd=0.29 nrs=0.29 sa=0 sb=0 sd=0 mult=1 m=1"
  set PD m.xm1.msky130_fd_pr__pfet_01v8
  set pc [fresh pmos "* a pfet with its source at the supply\n.lib $tiny tt\n$PX\nVS s 0 1.8\nVG g 0 0.95\nVD d 0 0.9\n.temp 27\n.control\nop\nprint @${PD}\[id\] @${PD}\[gm\] @${PD}\[vth\]\n.endc\n.end\n"]
  set worst 1
  if {$st eq {ready} && [dict exists $pc id]} {
    set worst 0
    foreach k {id gm vth} { set e [relerr [out $pid $k] [dict get $pc $k]]; if {$e > $worst} { set worst $e } }
  }
  check {P1 a PMOS at VSG 0.85 and VSD 0.9 equals a fresh run with the source at 1.8 V} \
    [list $st [expr {$worst < 1e-5}] [expr {[dict exists $pc id] && [dict get $pc id] > 1e-7}]] {ready 1 1}
  set i0 [out $pid id]
  opa::set_drive $pid i; opa::wait $pid
  opa::set_input $pid id [expr {2 * $i0}]; opa::wait $pid
  check {P2 a PMOS with twice the current given finds a larger VSG and carries it} \
    [list [expr {[inp $pid vgs] > 0.85}] [expr {[relerr [out $pid id] [expr {2 * $i0}]] < 1e-4}]] {1 1}
  opa::destroy $pid

  set id [opa::new [ctx_nfet [file join $scratch eng] [list exe $exe]]]
  set ::said {}
  opa::listen $id [list apply {{id what} { if {$what eq {status}} { lappend ::said [opa::status $id] } }}]
  opa::connect $id
  check {E1 the window's ngspice loads the models and solves the first point} \
    [list [opa::wait $id] [expr {[llength $::opa::A($id,params)] > 20}] [expr {[out $id id] > 1e-6}]] {ready 1 1}
  check {E2 with no simulation to compare with, the status says so} [opa::match $id] {no simulation}
  set tt [out $id id]

  ## size and temperature changed in the running ngspice, against a fresh one
  opa::set_input $id L 0.2; opa::set_input $id W 2; opa::set_input $id nf 2; opa::set_input $id temp 85
  opa::wait $id
  set c [cold $id [opa::inputs $id] sized]
  set worst 0
  foreach k {id gm gds vth vdsat cgg} {
    if {![dict exists $c $k]} { set worst 1; continue }
    set e [relerr [out $id $k] [dict get $c $k]]
    if {$e > $worst} { set worst $e }
  }
  check {T3 a size and temperature change in the running ngspice equals a fresh run} [expr {$worst < 1e-5}] 1
  set at27 [cold $id [dict merge [opa::inputs $id] {temp 27}] t27]
  check {T3b the fresh run at 27 degrees differs, so the row above measures the temperature} \
    [expr {[relerr [dict get $at27 id] [dict get $c id]] > 1e-3}] 1

  ## current given: the same point, then a new one
  set vg [inp $id vgs]; set i0 [out $id id]
  opa::set_drive $id i; opa::wait $id
  check {E4 giving the current that was found is solved, and leaves the gate voltage where it was} \
    [list [inp $id drive] [expr {[relerr [out $id id] $i0] < 1e-4}] [expr {[relerr [inp $id vgs] $vg] < 1e-5}] \
          [regexp {^solved in} [opa::status $id]]] {i 1 1 1}
  opa::set_input $id id [expr {$i0 * 2}]; opa::wait $id
  check {E5 twice the current needs more gate voltage and is carried} \
    [list [expr {[inp $id vgs] > $vg}] [expr {[relerr [out $id id] [expr {2 * $i0}]] < 1e-4}]] {1 1}
  ## gate tied to drain: against a fresh ngspice on a deck that ties them with a wire
  opa::set_diode $id 1; opa::wait $id
  set xl "XM1 d d 0 0 sky130_fd_pr__nfet_01v8"
  foreach {k kind v} [opa::token_values [opa::ctx $id] [opa::_geom [opa::ctx $id] [opa::inputs $id]]] { append xl " $k=$v" }
  set dc [fresh diode "* gate and drain on one node\n.lib $tiny tt\n$xl\nI1 0 d [expr {$i0 * 2}]\n.temp 85\n.control\nop\nprint v(d)\n.endc\n.end\n"]
  check {E6 gate tied to drain with a given current equals a fresh run of a wired diode} \
    [list [dict exists $dc v(d)] [expr {[dict exists $dc v(d)] && [relerr [inp $id vgs] [dict get $dc v(d)]] < 1e-5}] \
          [expr {[relerr [inp $id vds] [inp $id vgs]] < 1e-9}]] {1 1 1}
  opa::set_diode $id 0; opa::wait $id
  opa::set_input $id vds 0.9; opa::wait $id

  ## a current the device cannot carry
  set srv $::opa::A($id,srv)
  opa::set_input $id W 0.42; opa::set_input $id nf 1; opa::set_input $id vds 0.05
  opa::set_input $id id 8e-4; opa::wait $id
  check {E7 a current the device cannot carry is said, with no values shown} \
    [list [opa::state $id] [dict size [opa::outputs $id]] [opa::status $id]] \
    {ready 0 {the device cannot carry 800uA at this bias}}
  opa::set_input $id id 1e-6; opa::wait $id
  check {E8 the next possible current is solved by the same ngspice} \
    [list [expr {$::opa::A($id,srv) eq $srv}] [expr {[relerr [out $id id] 1e-6] < 1e-3}]] {1 1}

  ## a burst of wheel notches
  opa::set_drive $id v; opa::wait $id
  opa::set_input $id vds 0.9; opa::wait $id
  set v0 [inp $id vgs]
  set n0 $::opserver::S($::opa::A($id,srv),n)
  for {set i 0} {$i < 40} {incr i} { opa::step $id vgs 1 fine }
  opa::wait $id
  set used [expr {$::opserver::S($::opa::A($id,srv),n) - $n0}]
  check {E9 forty notches in a burst are solved in fewer than forty requests, at the last value} \
    [list [expr {$used < 40}] [format %.3f [expr {[inp $id vgs] - $v0}]]] {1 0.040}

  ## ---- things done while a solve is still under way
  opa::reset $id; opa::wait $id
  slow_next $id
  opa::set_input $id vgs 0.8
  slow_off $id
  opa::set_corner $id ss
  set st [opa::wait $id]
  check {G1 a corner chosen during a solve: one ngspice, the new corner, and the input the user set} \
    [list $st [servers_up] [dict get [opa::ctx $id] corner] [inp $id vgs] [expr {[out $id id] > 0}]] {ready 1 ss 0.8 1}
  opa::reset $id
  check {G1b Reset goes back to the opening corner as well, and takes the reference there} \
    [list [opa::wait $id] [dict get [opa::ctx $id] corner] [inp $id vgs] \
          [expr {[relerr [dict get [opa::reference $id] id] $tt] < 1e-6}]] {ready tt 0.9 1}
  slow_next $id
  opa::set_input $id vgs 0.7
  slow_off $id
  opa::reset $id
  check {G2 Reset during a solve: the opening inputs are back and the reference is the opening point's} \
    [list [opa::wait $id] [inp $id vgs] [expr {[relerr [dict get [opa::reference $id] id] $tt] < 1e-6}] \
          [expr {[relerr [out $id id] $tt] < 1e-6}]] {ready 0.9 1 1}

  ## an input changed, and the selection switched, while the models still load
  set initf [file join $scratch bench.spiceinit]
  set f [open $initf w]; puts $f "set opa_init_seen = 42"; close $f
  set id2 [opa::new [ctx_nfet [file join $scratch eng2] [list exe $exe initfile $initf]]]
  opa::connect $id2
  opa::set_input $id2 vgs 0.7
  opa::set_drive $id2 i
  set st [opa::wait $id2]
  check {G3 a change made while the models load: the reference is still the opening point} \
    [list $st [expr {[relerr [dict get [opa::reference $id2] id] $tt] < 1e-6}] \
          [dict get $::opa::A($id2,in0) vgs] [expr {[out $id2 id] < 0.5 * $tt}]] {ready 1 0.9 1}
  check {G3b the switch to a given current waited, and took the current of the changed point} \
    [list [inp $id2 drive] [expr {[relerr [inp $id2 id] [out $id2 id]] < 1e-4}] [expr {[relerr [inp $id2 vgs] 0.7] < 1e-5}]] {i 1 1}
  set r [opserver::call $::opa::A($id2,srv) "echo seen=\$opa_init_seen"]
  check {E15 the start-up file of the bench's run directory was read by the window's ngspice} \
    [regexp {seen=42} [dict get $r reply]] 1

  opa::set_drive $id2 v; opa::wait $id2
  slow_next $id2
  opa::set_input $id2 vgs 0.8
  slow_off $id2
  opa::set_drive $id2 i
  opa::wait $id2
  check {G4 a switch to a given current during a solve takes the current of the point being solved} \
    [list [inp $id2 drive] [expr {[relerr [inp $id2 vgs] 0.8] < 1e-5}] [expr {[relerr [inp $id2 id] [out $id2 id]] < 1e-4}]] {i 1 1}
  opa::set_drive $id2 v; opa::wait $id2
  set srv2 $::opa::A($id2,srv)
  set g2 $::opserver::S($srv2,pid)
  set up [servers_up]
  set seq0 $::opserver::seq
  slow_next $id2
  opa::set_input $id2 vgs 0.75
  opa::destroy $id2
  pause 400
  check {G5 closing during a solve ends that ngspice, starts no other and leaves nothing of it behind} \
    [list [opa::exists $id2] [expr {[servers_up] - $up}] [gone $g2] [expr {$::opserver::seq - $seq0}] \
          [llength [array names ::opserver::S $srv2,*]]] {0 -1 1 0 0}

  slow_next $id
  opa::set_input $id vgs 0.75
  slow_off $id
  set w3 [list [opa::wait $id 100] [opa::wait $id 100] [opa::wait $id 100]]
  check {G6 a wait with a time limit comes back at the limit, every time, and the solve still ends} \
    [list $w3 [opa::wait $id]] {{timeout timeout timeout} ready}
  opa::set_input $id L 0.3; opa::wait $id
  set n0 $::opserver::S($::opa::A($id,srv),n)
  opa::set_input $id L 0.01; opa::wait $id
  check {G7 the sentence of a size that was stopped at its limit is still there after the solve it caused} \
    [list [inp $id L] [opa::status $id] [expr {$::opserver::S($::opa::A($id,srv),n) > $n0}]] \
    {0.15 {L stops at 0.150: the smallest this device allows} 1}

  ## a size the models have no device for
  opa::set_input $id L 0.2; opa::wait $id
  set g $::opserver::S($::opa::A($id,srv),pid)
  dict set ::opa::A($id,ctx) limits [dict create]
  set ::said {}
  opa::set_input $id L 500; set st [opa::wait $id]
  check {E10 a size outside every model bin is put back and the size before it is solved again} \
    [list $st [inp $id L] [expr {[out $id id] > 0}] [regexp {the models have no device for L = 500} [join $::said |]]] \
    {ready 0.2 1 1}
  ## An ngspice whose reset is safe still has its circuit and goes on; any other
  ## has lost it and is replaced.
  if {[dict get [opserver::capabilities $::opa::A($id,srv)] safereset_version] ne {}} {
    check {E11 an ngspice that kept its circuit is the one that goes on answering} \
      [list [file exists /proc/$g] [expr {$::opserver::S($::opa::A($id,srv),pid) == $g}] \
            [regexp {loading again} [join $::said |]]] {1 1 0}
  } else {
    check {E11 the ngspice that lost its circuit is gone, and the models were loaded again} \
      [list [gone $g] [regexp {loading again} [join $::said |]]] {1 1}
  }
  dict set ::opa::A($id,ctx) limits {L {0.15 500 {}}}
  set ::said {}
  opa::set_input $id L 600; set st [opa::wait $id]
  check {G9 a size stopped at its limit and then put back: the stop sentence does not stay} \
    [list $st [inp $id L] [regexp {^L stops} [opa::status $id]] [regexp {the models have no device for L = 500} [join $::said |]]] \
    {ready 0.2 0 1}

  ## a point that takes too long: ngspice is started again on the inputs before it
  set g $::opserver::S($::opa::A($id,srv),pid)
  set v0 [inp $id vgs]
  set ::opa::A($id,pre_solve) {{shell sleep 2}}
  set ::opa::A($id,solve_timeout) 300
  set ::said {}
  opa::set_input $id vgs 0.7
  slow_off $id
  set ::opa::A($id,solve_timeout) 5000
  set st [opa::wait $id]
  check {E12 a solve that is not answered in time starts a new ngspice on the inputs before it} \
    [list $st [inp $id vgs] [gone $g] [regexp {that point could not be solved \(no answer within 300 ms\)} [join $::said |]] \
          [expr {[out $id id] > 0}]] [list ready $v0 1 1 1]
  ## and when that has been tried three times in a row, it stops trying
  set ::opa::A($id,reloads) 3
  set ::opa::A($id,pre_solve) {{shell sleep 2}}
  set ::opa::A($id,solve_timeout) 300
  opa::set_input $id vgs 0.7
  opa::set_drive $id i
  set held [llength $::opa::A($id,deferred)]
  set st [opa::wait $id]
  slow_off $id
  set ::opa::A($id,solve_timeout) 5000
  check {E12a after three tries in a row the window says ngspice stopped answering, and what waited is dropped} \
    [list $st [regexp {^ngspice stopped answering} [opa::status $id]] $held [llength $::opa::A($id,deferred)]] {failed 1 1 0}
  opa::reset $id
  check {E12b Reset starts it again at the opening point} \
    [list [opa::wait $id] [inp $id L] [inp $id temp] [inp $id vgs] [expr {[relerr [out $id id] $tt] < 1e-6}]] {ready 0.15 27 0.9 1}
  check {E13 the model library offers its corners} [opa::corners $id] {tt ss}
  opa::set_corner $id ss
  check {E13b the slow corner is loaded, carries less current, and the reference stays} \
    [list [opa::wait $id] [expr {[out $id id] < $tt}] [expr {[relerr [dict get [opa::reference $id] id] $tt] < 1e-6}] \
          [regexp {^solved in} [opa::status $id]]] {ready 1 1 1}
  check {E13c a corner no library has is refused} \
    [list [catch {opa::set_corner $id nosuch} e] $e] {1 {none of the model libraries has a corner named nosuch}}
  set ssid [out $id id]
  set sc [cold $id [opa::inputs $id] ss]
  check {E13d the slow corner's current equals a fresh run in that corner} \
    [expr {[dict exists $sc id] && [relerr $ssid [dict get $sc id]] < 1e-5}] 1
  ## a corner chosen before the reference exists
  set id3 [opa::new [ctx_nfet [file join $scratch eng3] [list exe $exe]]]
  opa::connect $id3
  opa::set_corner $id3 ss
  set st [opa::wait $id3]
  check {G8 a corner chosen while the models load waits: the reference is the opening corner's} \
    [list $st [dict get [opa::ctx $id3] corner] $::opa::A($id3,corner0) \
          [expr {[relerr [dict get [opa::reference $id3] id] $tt] < 1e-6}] [expr {[relerr [out $id3 id] $ssid] < 1e-6}]] \
    {ready ss tt 1 1}
  opa::set_corner $id3 tt
  check {G8b back at the opening corner the status states the comparison again} \
    [list [opa::wait $id3] [regexp {^no simulation } [opa::status $id3]]] {ready 1}
  ## a listener that closes the analyzer from inside an answer
  set up [servers_up]
  opa::listen $id3 [list apply {{id what} { if {$what eq {outputs}} { opa::destroy $id } }}]
  opa::set_input $id3 vgs 0.6
  pause 600
  check {G10 an analyzer closed by a listener in the middle of an answer is gone, with its ngspice} \
    [list [opa::exists $id3] [expr {[servers_up] - $up}] [catch {opa::destroy $id3}]] {0 -1 0}

  set g $::opserver::S($::opa::A($id,srv),pid)
  pause 200
  set kid [child_of $g]
  set dir [dict get [opa::ctx $id] dir]
  opa::destroy $id
  check {E14 closing the analyzer leaves no process and no scratch folder} \
    [list [gone $g] [gone $kid] [file exists $dir] [opa::exists $id]] {1 1 0 0}
  band_rows E0 $e_from $E_ROWS
}

## ------------------------------------------------- design mode, live
## A target and a knob on the real device: the engine finds the knob by a search
## in which every trial is one solve (opa::seek_next has its own rows above).
## The band runs on the ngspice of the rows above (rows DZ) and, when that one
## has no safe reset, once more on one that has (rows DP): a size the models
## have no device for takes two different ways through the search.
proc dz {id k} { return [dict get [opa::design $id] $k] }
proc reqs {id} { return $::opserver::S($::opa::A($id,srv),n) }
proc found {id} { return [expr {[dz $id how] in {met grid}}] }
set DZ_NUMS {1 2 3 3b 3c 4 4b 4c 4d 5 6 7 8 8b 9 9b 9c 10 10b 10c 11 11b 11c 11d 12 13 14 15 16 17 17b 18 18a 18b 18c 18d 18e 19 19b}
proc design_rows {P E} {
  global scratch exe ran DZ_NUMS
  set keep_exe $exe
  set exe $E
  set from [llength $ran]
  set id [opa::new [ctx_nfet [file join $scratch dzeng_$P] [list exe $exe]]]
  set ::said {}
  opa::listen $id [list apply {{id what} { if {$what eq {status}} { lappend ::said [opa::status $id] } }}]
  opa::connect $id
  opa::wait $id
  set i0 [out $id id]
  opa::design_on $id id W
  set st [opa::wait $id]
  check "${P}1 design mode switched on starts at the value the row holds: the knob stays and the target is met" \
    [list $st [dz $id on] [dz $id how] [inp $id W] [expr {[relerr [dz $id value] $i0] < 1e-9}]] {ready 1 met 1 1}
  check "${P}2 the knob is a found quantity: it cannot be set" \
    [list [opa::is_given $id W] [catch {opa::set_input $id W 2} e] $e] \
    {0 1 {W is found by the tool right now; it cannot be set}}

  ## a target: the width that carries 100 uA
  set n0 [reqs $id]
  opa::set_target $id 1e-4; opa::wait $id
  set first_cost [expr {[reqs $id] - $n0}]
  set w [inp $id W]
  set here [out $id id]
  check "${P}3 a target current is met by the width: on the grid, within a grid step of the target, and shown as the search saw it" \
    [list [found $id] [expr {abs($w / 0.005 - round($w / 0.005)) < 1e-6}] [expr {[relerr $here 1e-4] < 5e-3}] \
          [expr {[relerr $here [dz $id reached]] < 1e-9}] [regexp {^W = [0-9.]+ gives id [0-9.]+u} [opa::status $id]]] {1 1 1 1 1}
  set dn [cold $id [dict merge [opa::inputs $id] [list W [expr {$w - 0.005}]]] dzdn]
  set up [cold $id [dict merge [opa::inputs $id] [list W [expr {$w + 0.005}]]] dzup]
  check "${P}3b the grid values on either side of the width found are further from the target" \
    [list [expr {[dict exists $dn id] && abs([dict get $dn id] - 1e-4) > abs($here - 1e-4)}] \
          [expr {[dict exists $up id] && abs([dict get $up id] - 1e-4) > abs($here - 1e-4)}]] {1 1}
  set c [cold $id [opa::inputs $id] dzat]
  set worst 0
  foreach k {id gm gds vth} {
    if {![dict exists $c $k]} { set worst 1; continue }
    set e [relerr [out $id $k] [dict get $c $k]]
    if {$e > $worst} { set worst $e }
  }
  check "${P}3c what is shown after the search equals a fresh run at the width found" [expr {$worst < 1e-5}] 1

  set n0 [reqs $id]
  opa::step_target $id 1 normal; opa::wait $id
  set cost [expr {[reqs $id] - $n0}]
  check "${P}4 a notch on the target is 5 %, and the knob is found again in fewer solves than the first time" \
    [list [expr {[relerr [dz $id value] 1.05e-4] < 1e-9}] [found $id] [expr {[relerr [out $id id] 1.05e-4] < 5e-3}] \
          [expr {$cost < $first_cost}]] {1 1 1 1}
  ## The points of a search serve the next one while only the target's value
  ## changes: back at a target that was met before, nothing is tried again.
  set n0 [reqs $id]
  opa::set_target $id 1e-4; opa::wait $id
  check "${P}4b a target that was met before costs no trial: one solve, of the point itself" \
    [list [expr {[reqs $id] - $n0}] [dz $id trials] [inp $id W] [expr {[relerr [out $id id] $here] < 1e-9}]] [list 1 0 $w 1]
  ## A current that asks for more width than the knob's lowest value: the knob's
  ## range starts at the width the current needs.
  check "${P}4c with the current given the width's range starts where the current can be carried" \
    [list [opa::knob_range $id W [dict merge [opa::inputs $id] {drive i id 1.5e-3}]] \
          [opa::knob_range $id mult [dict merge [opa::inputs $id] {drive i id 1.5e-2 W 1}]] \
          [opa::knob_range $id L [dict merge [opa::inputs $id] {drive i id 1.5e-3}]] \
          [opa::knob_range $id W [dict merge [opa::inputs $id] {drive v id 1.5e-3}]]] \
    {{0.75 1010} {8 1000} {0.15 20.2} {0.42 1010}}

  ## the trials of a search are not shown: one new set of values per search
  set ::dzev {}
  opa::listen $id [list apply {{id what} { lappend ::dzev $what }}]
  opa::set_target $id 3e-4; opa::wait $id
  check "${P}4d the values of the trials are not shown: a search brings one new set of values" \
    [list [found $id] [expr {[dz $id trials] > 1}] [llength [lsearch -all -exact $::dzev outputs]]] {1 1 1}
  set ::opa::A($id,listeners) [lrange $::opa::A($id,listeners) 0 0]
  opa::set_target $id 1e-4; opa::wait $id

  ## the current given: the width for a target vdsat
  opa::set_drive $id i; opa::wait $id
  opa::design_on $id vdsat W 0.15; opa::wait $id
  check "${P}5 with the current given, a target vdsat is met by the width, and the current is carried" \
    [list [found $id] [expr {abs([out $id vdsat] - 0.15) < 1e-3}] [expr {[relerr [out $id id] [inp $id id]] < 1e-4}]] {1 1 1}
  opa::set_target $id 0.02; opa::wait $id
  check "${P}6 a target out of reach: the knob goes as far as it can, and the status says how near that comes" \
    [list [dz $id how] [inp $id W] [expr {[relerr [out $id vdsat] [dz $id reached]] < 1e-6}] \
          [regexp {^vdsat = 0\.02 is not reached with W between 0\.42 and 1010: the nearest is 0\.0[0-9]+, at W = 1010  \([0-9]+ solves?, [0-9]+ ms\)$} [opa::status $id]]] \
    {near 1010 1 1}
  opa::set_target $id 0.15; opa::wait $id
  set w1 [inp $id W]
  opa::set_input $id L 0.3; opa::wait $id
  check "${P}7 a change of another input finds the knob again: the target still holds" \
    [list [found $id] [expr {[inp $id W] != $w1}] [expr {abs([out $id vdsat] - 0.15) < 1e-3}] [inp $id L]] {1 1 1 0.3}

  ## things done while a search is under way
  slow_next $id
  opa::set_target $id 0.2
  slow_off $id
  opa::set_target $id 0.12
  opa::set_target $id 0.18
  set st [opa::wait $id]
  check "${P}8 targets set while a search is under way: the last one is the one that is met" \
    [list $st [dz $id value] [found $id] [expr {abs([out $id vdsat] - 0.18) < 1e-3}]] {ready 0.18 1 1}

  ## a target named without a value during a search waits for the search, and
  ## takes the value its row holds then
  slow_next $id
  opa::set_target $id 0.16
  slow_off $id
  opa::design_on $id gm W
  set pend [opa::design_pending $id]
  set st [opa::wait $id]
  check "${P}8b a target named without a value during a search waits for it to end, and starts at the value its row holds then" \
    [list $st $pend [opa::design_pending $id] [dz $id target] [dz $id how] [expr {[relerr [dz $id value] [out $id gm]] < 1e-9}] \
          [expr {abs([out $id vdsat] - 0.16) < 1e-3}]] {ready {gm W} {} gm met 1 1}
  opa::design_on $id vdsat W 0.18; opa::wait $id
  set w1 [inp $id W]
  set v1 [out $id vdsat]
  slow_next $id
  opa::set_target $id 0.25
  slow_off $id
  opa::set_input $id vds 0.6
  opa::design_off $id
  set st [opa::wait $id]
  set c [cold $id [opa::inputs $id] dzoff]
  check "${P}9 an input changed and design mode switched off during a search: the knob is the user's again where it stood, and what is shown is the point the inputs name" \
    [list $st [dz $id on] [opa::is_given $id W] [inp $id W] [inp $id vds] [expr {[out $id vdsat] != $v1}] \
          [expr {[dict exists $c vdsat] && [relerr [out $id vdsat] [dict get $c vdsat]] < 1e-5}]] [list ready 0 1 $w1 0.6 1 1]
  opa::design_on $id vdsat W; opa::wait $id
  set s1 [opa::status $id]
  opa::design_off $id
  check "${P}9b with nothing under way, switching off takes the search's sentence off the status line" \
    [list [regexp {^W = [0-9.]+ gives vdsat } $s1] [regexp {^(solved in|no simulation)} [opa::status $id]] [inp $id W]] [list 1 1 $w1]
  ## switched on and off again while a solve is under way
  slow_next $id
  opa::set_input $id vds 0.85
  slow_off $id
  opa::design_on $id vdsat W
  set pend [opa::design_pending $id]
  opa::design_off $id
  set st [opa::wait $id]
  check "${P}9c switched on and off again during a solve: design mode stays off" \
    [list $st $pend [opa::design_pending $id] [dz $id on] [opa::is_given $id W] [inp $id W]] [list ready {vdsat W} {} 0 1 $w1]
  opa::set_input $id vds 0.9; opa::wait $id

  ## the bias as the knob
  opa::set_input $id L 0.15; opa::wait $id
  opa::design_on $id gm_id id 15; opa::wait $id
  check "${P}10 the current as the knob: gm/id is met, and the choice between VGS and ID is refused while one of them is the knob" \
    [list [dz $id how] [expr {[relerr [out $id gm_id] 15] < 2e-4}] [catch {opa::set_drive $id v} e] $e [inp $id drive]] \
    {met 1 1 {ID is the knob of the Design row: choose another knob there first} i}
  opa::design_on $id gm_id vds; opa::wait $id
  check "${P}10b gate tied to drain is refused while VDS is the knob" \
    [list [dz $id knob] [catch {opa::set_diode $id 1} e] $e [inp $id diode]] \
    {vds 1 {VDS is the knob of the Design row: choose another knob there first} 0}
  check "${P}10c an input that is found, or one that is no knob at all, is refused as the knob" \
    [list [catch {opa::design_on $id gm vgs 1e-4} e] $e [catch {opa::design_on $id gm temp 1e-4} e] $e [dz $id knob]] \
    {1 {VGS cannot be the knob while ID is the one that is given} 1 {opa: temp cannot be a knob} vds}
  opa::design_off $id
  opa::set_drive $id v; opa::wait $id
  opa::design_on $id ft vgs 2e10; opa::wait $id
  check "${P}11 the gate voltage as the knob: fT is met" \
    [list [dz $id how] [expr {[relerr [out $id ft] 2e10] < 2e-4}] [opa::is_given $id vgs]] {met 1 0}
  ## a row that holds one value whatever the knob does
  opa::design_on $id leff vgs [expr {2 * [out $id leff]}]; set st [opa::wait $id]
  check "${P}11b a row that does not depend on the knob is said to be flat, after the whole range was looked at" \
    [list $st [dz $id how] [regexp {^leff does not change with VGS here \(VGS between 0 and 1\.8\): choose another knob or another target$} [opa::status $id]]] \
    {ready flat 1}
  ## a voltage knob's range stays where it is when a search ends at its end
  set r0 [opa::knob_range $id vgs [opa::inputs $id]]
  opa::design_on $id id vgs 1.0; opa::wait $id
  opa::step_target $id 1 fast; opa::wait $id
  check "${P}11c a target out of a voltage's reach leaves the knob at the end of its range, and the range where it was" \
    [list [dz $id how] [inp $id vgs] $r0 [opa::knob_range $id vgs [opa::inputs $id]]] {near 1.8 {0 1.8} {0 1.8}}
  ## the trials a search may make
  set keep_max $::opa::seek_max
  set ::opa::seek_max 2
  opa::design_on $id gm vgs 1e-6; set st [opa::wait $id]
  set ::opa::seek_max $keep_max
  check "${P}11d a search that runs out of trials ends on the nearest point it has, and says so" \
    [list $st [dz $id how] [dz $id trials] [expr {[relerr [out $id gm] [dz $id reached]] < 1e-6}] \
          [regexp {^the search for gm = 1u stopped after 2 solves: the nearest is [0-9.]+[a-zA-Z]?, at VGS = [0-9.]+$} [opa::status $id]]] \
    {ready budget 2 1 1}
  opa::design_off $id
  opa::set_input $id vgs 0.75; opa::wait $id
  opa::design_on $id id mult 1e-3; opa::wait $id
  set m [inp $id mult]
  set i1 [expr {[out $id id] / $m}]
  check "${P}12 a count as the knob lands on the whole number that comes nearest" \
    [list [found $id] [expr {$m == int($m) && $m > 1}] \
          [expr {abs($m * $i1 - 1e-3) <= abs(($m - 1) * $i1 - 1e-3) && abs($m * $i1 - 1e-3) <= abs(($m + 1) * $i1 - 1e-3)}]] {1 1 1}
  opa::reset $id; set st [opa::wait $id]
  check "${P}13 Reset to sim switches design mode off and goes back to the opening inputs" \
    [list $st [dz $id on] [inp $id W] [inp $id mult] [inp $id vgs] [opa::is_given $id mult]] {ready 0 1 1 0.9 1}

  ## another corner
  opa::design_on $id id W 1e-4; opa::wait $id
  set wtt [inp $id W]
  opa::set_corner $id ss; set st [opa::wait $id]
  check "${P}14 in another corner the knob is found again: the slow corner needs more width for the same current" \
    [list $st [found $id] [expr {[inp $id W] > $wtt}] [expr {[relerr [out $id id] 1e-4] < 5e-3}]] {ready 1 1 1}
  opa::set_corner $id tt; opa::wait $id

  ## sizes the models have no device for
  dict set ::opa::A($id,ctx) limits {W {0.42 1010 nf} L {0.15 500 {}}}
  set ::said {}
  opa::design_on $id id L 1e-9; set st [opa::wait $id]
  set loads [llength [lsearch -all -regexp $::said {a size the search tried: loading again}]]
  ## An ngspice whose reset is safe keeps its circuit, and the search closes in on
  ## the last size the models have. Any other is loaded again, once, and the
  ## search then stays away from that size.
  if {[dict get [opserver::capabilities $::opa::A($id,srv)] safereset_version] ne {}} {
    check "${P}15 a search that runs into sizes the models have no device for ends at the last size they have, and says so" \
      [list $st [dz $id how] [expr {[inp $id L] >= 20 && [inp $id L] < 500}] [expr {[out $id id] > 0}] $loads \
            [regexp {\(the models have no device at L = [0-9.]+\)} [opa::status $id]]] {ready near 1 1 0 1}
  } else {
    check "${P}15 a search that runs into a size the models have no device for costs one load, ends at a size they have, and says so" \
      [list $st [dz $id how] [expr {[inp $id L] > 1 && [inp $id L] < 500}] [expr {[out $id id] > 0}] $loads \
            [regexp {\(the models have no device at L = [0-9.]+\)} [opa::status $id]]] {ready near 1 1 1 1}
  }
  opa::design_off $id
  opa::set_input $id L 0.2; opa::wait $id
  opa::design_on $id id W 1e-4; opa::wait $id
  set ::said {}
  opa::set_input $id L 450; set st [opa::wait $id]
  check "${P}16 the user's own size that the models have no device for is put back as ever, and the knob is found for the inputs then in force" \
    [list $st [inp $id L] [found $id] [expr {[relerr [out $id id] 1e-4] < 5e-3}] \
          [regexp {the models have no device for L = 450} [join $::said |]]] {ready 0.2 1 1 1}

  ## a trial that is not answered in time
  set w0 [inp $id W]
  set ::opa::A($id,pre_solve) {{shell sleep 2}}
  set ::opa::A($id,solve_timeout) 300
  opa::set_target $id 2e-4
  slow_off $id
  set ::opa::A($id,solve_timeout) 5000
  set st [opa::wait $id]
  check "${P}17 a trial that is not answered in time stops the search: ngspice is started again, the knob stays, the Design row says why" \
    [list $st [dz $id on] [dz $id how] [inp $id W] [expr {[out $id id] > 0}] \
          [regexp {^the search stopped: ngspice did not answer with W at [0-9.]+$} [dz $id msg]] \
          [regexp {^the search stopped: ngspice did not answer} [opa::status $id]]] [list ready 1 stopped $w0 1 1 1]
  ## ... and when it was the trial at the user's own change, that change is put
  ## back and the knob is found for the inputs then in force
  set ::opa::A($id,pre_solve) {{shell sleep 2}}
  set ::opa::A($id,solve_timeout) 300
  set ::said {}
  opa::set_input $id vds 0.8
  slow_off $id
  set ::opa::A($id,solve_timeout) 5000
  set st [opa::wait $id]
  check "${P}17b the user's own change that is not answered in time is put back, and the knob is found from there" \
    [list $st [inp $id vds] [found $id] [expr {[relerr [out $id id] 2e-4] < 5e-3}] \
          [regexp {that point could not be solved} [join $::said |]]] {ready 0.9 1 1 1}

  ## a start without an operating point
  dict set ::opa::A($id,ctx) limits {W {0.42 1010 nf} L {0.15 20.2 {}}}
  opa::design_off $id
  opa::set_drive $id i; opa::wait $id
  opa::set_input $id W 0.42; opa::set_input $id id 8e-4; opa::wait $id
  check "${P}18 a row without a value cannot give the target its start: the value has to be typed" \
    [list [dict size [opa::outputs $id]] [catch {opa::design_on $id vdsat W} e] $e [dz $id on]] \
    {0 1 {vdsat has no value right now: type the value you want as the target} 0}
  opa::design_on $id vdsat L 0.15; set st [opa::wait $id]
  check "${P}18a no operating point wherever the knob stands: said, with the range that was tried" \
    [list $st [dz $id how] [dict size [opa::outputs $id]] [inp $id L] \
          [regexp {^the device cannot carry 800uA at this bias; no operating point with L between 0\.15 and 20\.2  \([0-9]+ solves, [0-9]+ ms\)$} [opa::status $id]]] \
    {ready none 0 0.2 1}
  opa::design_on $id vdsat W 0.15; set st [opa::wait $id]
  check "${P}18b a search that starts where the device has no operating point walks to a width that has one, and meets the target" \
    [list $st [found $id] [expr {abs([out $id vdsat] - 0.15) < 1e-3}] [expr {[inp $id W] > 0.42}] \
          [expr {[relerr [out $id id] 8e-4] < 1e-4}]] {ready 1 1 1 1}

  ## a current that stands at zero as the knob
  opa::design_off $id
  opa::set_drive $id v; opa::wait $id
  opa::set_input $id vds 0; opa::wait $id
  opa::set_drive $id i; opa::wait $id
  set i0 [inp $id id]
  opa::design_on $id gm id 1e-4; set st [opa::wait $id]
  check "${P}18c a current that stands at zero can be the knob: the search runs and ends" \
    [list [expr {$i0 == 0}] $st [expr {[dz $id how] in {met grid near none flat}}] [regexp {error of its own} [opa::status $id]]] {1 ready 1 0}
  opa::design_off $id
  opa::set_drive $id v; opa::wait $id
  opa::set_input $id vds 0.9; opa::set_input $id W 1; opa::wait $id

  ## a trial that is not answered while the user names another knob
  opa::design_on $id id W 1e-4; opa::wait $id
  set ::opa::A($id,pre_solve) {{shell sleep 2}}
  set ::opa::A($id,solve_timeout) 300
  set ::dzmsgs {}
  opa::listen $id [list apply {{id what} { if {$what eq {design} && [dict get [opa::design $id] msg] ne {}} { lappend ::dzmsgs [dict get [opa::design $id] msg] } }}]
  opa::set_target $id 3e-4
  slow_off $id
  set ::opa::A($id,solve_timeout) 5000
  opa::design_on $id id L 3e-4
  set st [opa::wait $id]
  set ::opa::A($id,listeners) [lrange $::opa::A($id,listeners) 0 0]
  set ::dzmsgs [lsearch -all -inline -regexp $::dzmsgs {^the search stopped}]
  check "${P}18d a trial not answered while another knob was named: the sentence names the knob the trial moved, and the knob named since is found" \
    [list $st [dz $id knob] [dz $id how] [inp $id L]] {ready L near 0.15}
  check "${P}18e ... the Design row said so in between, with the knob the trial moved" \
    [list [llength [lsearch -all -regexp $::dzmsgs {^the search stopped: ngspice did not answer with W at [0-9.]+$}]] \
          [llength [lsearch -all -regexp $::dzmsgs {with L at}]]] {1 0}

  ## an analyzer that fails drops its search
  set ::opa::A($id,reloads) 3
  set ::opa::A($id,pre_solve) {{shell sleep 2}}
  set ::opa::A($id,solve_timeout) 300
  opa::set_target $id 0.2
  set st [opa::wait $id]
  slow_off $id
  set ::opa::A($id,solve_timeout) 5000
  check "${P}19 an analyzer that gives up drops the search with it" \
    [list $st [dz $id how] $::opa::A($id,seek) $::opa::A($id,stale)] {failed stopped {} 0}
  ## ... and one that gives up with no search under way takes back what the
  ## Design row said about the point it no longer shows
  opa::reset $id; opa::wait $id
  opa::design_on $id id W; opa::wait $id
  set h0 [dz $id how]
  opa::_fail $id {a failure made by this suite}
  check "${P}19b an analyzer that gives up with no search under way: the Design row no longer says met" \
    [list $h0 [dz $id on] [dz $id how] [dz $id reached] [opa::state $id]] {met 1 stopped {} failed}
  opa::destroy $id
  set exe $keep_exe
  set rows {}
  foreach n $DZ_NUMS { lappend rows $P$n }
  band_rows ${P}0 $from $rows
}
if {!$have_models} {
  foreach n [linsert $DZ_NUMS 0 0] { skip DZ$n "needs ngspice, stdbuf, mkfifo and the sky130 models" }
} else {
  design_rows DZ $exe
}
set dp_why {}
if {!$have_models} {
  set dp_why "needs ngspice, stdbuf, mkfifo and the sky130 models"
} elseif {$pexe eq {} || $::opserver::transport eq {fifo}} {
  set dp_why "needs the pipe way: $no_pexe"
} elseif {[dict get [opserver::caps $pexe $scratch] safereset_version] eq {}} {
  set dp_why "needs an ngspice whose reset is safe: $pexe has none"
} elseif {[dict get [opserver::caps [lindex [auto_execok $exe] 0] $scratch] safereset_version] ne {}} {
  set dp_why "the rows DZ ran on an ngspice whose reset is safe already"
}
if {$dp_why ne {}} {
  foreach n [linsert $DZ_NUMS 0 0] { skip DP$n $dp_why }
} else {
  design_rows DP $pexe
}

## ------------------------------------- the deck ngspice saves of a fixture
## Rows about an ngspice with the pipe server, `savedeck` and `loaddeck`. They run
## on `pexe` whatever the rows above ran on.
proc saved_files {cache} {
  return [list [llength [glob -nocomplain -directory $cache f*.spice]] [llength [glob -nocomplain -directory $cache f*.deck]]]
}
## The largest relative difference between an analyzer's values and a fresh run.
proc worst_of {id c keys} {
  set w 0
  foreach k $keys {
    if {![dict exists $c $k]} { return 1 }
    set e [relerr [out $id $k] [dict get $c $k]]
    if {$e > $w} { set w $e }
  }
  return $w
}
set SD_ROWS {SD1 SD2 SD3 SD6 SD6b SD8 SD5 SD5b SD10 SD10b SD4 SD11 SD12 SD7 SD7b SD7c SD9}
set sd_from [llength $ran]
set have_saved [expr {$have_models && $pexe ne {} && $::opserver::transport ne {fifo}}]
if {$have_saved} {
  set have_saved [expr {[dict get [opserver::caps $pexe $scratch] savedeck_version] ne {}
                        && [dict get [opserver::caps $pexe $scratch] safereset_version] ne {}}]
}
if {$have_saved && ![opa::_cache_path_ok [file join $scratch saved_decks]]} {
  set have_saved 0
  set no_pexe "a scratch folder ngspice can be told the name of; this one is [file join $scratch saved_decks]"
}
if {!$have_saved} {
  foreach r [linsert $SD_ROWS 0 SD0] { skip $r "needs the sky130 models and the pipe way: $no_pexe" }
} else {
  set keep_exe $exe
  set exe $pexe
  set cache [file join $scratch saved_decks]
  set KEYS {id gm gds vth}
  ## Every request of these rows is written down, to see what was asked of ngspice.
  set ::asked {}
  rename ::opserver::request ::opserver::request_as_is
  set ::asked_with {}
  proc ::opserver::request {h cmds args} {
    lappend ::asked $cmds
    lappend ::asked_with "$cmds | $args"
    return [::opserver::request_as_is $h $cmds {*}$args]
  }
  proc asked {pattern} {
    set n 0
    foreach c $::asked { foreach line [split $c \n] { if {[regexp $pattern $line]} { incr n } } }
    return $n
  }

  set id [opa::new [ctx_nfet [file join $scratch sd1] [list exe $pexe cache $cache]]]
  opa::connect $id
  set st [opa::wait $id]
  set i1 [out $id id]
  check {SD1 the first analyzer reads the models from their files, has ngspice save the deck, and sends its sizes} \
    [list $st [opa::loaded_from $id] [opserver::transport $::opa::A($id,srv)] [saved_files $cache] \
          [asked {^source \S+/f[0-9a-f]+\.spice$}] [asked {^savedeck }] [asked {^loaddeck }] \
          [expr {[asked {^alterparam p_}] >= 4}] [asked {^reset$}] \
          [llength [lsearch -all -regexp $::asked_with {^savedeck \S+ \| .*-timeout 180000}]]] \
    {ready file pipe {1 1} 1 1 0 1 1 1}
  opa::destroy $id
  set deckfile [lindex [glob -nocomplain -directory $cache f*.deck] 0]
  set spicefile [file rootname $deckfile].spice
  file mtime $deckfile 1000000
  set ::asked {}

  set id [opa::new [ctx_nfet [file join $scratch sd2] [list exe $pexe cache $cache inst M7 \
                      knobs {{W len 2} {L len 0.5} {nf count 1} {mult count 1}}]]]
  opa::connect $id
  set st [opa::wait $id]
  check {SD2 a device of the same kind and another size takes the saved deck and is solved at its own size} \
    [list $st [opa::loaded_from $id] [saved_files $cache] \
          [expr {[worst_of $id [cold $id [opa::inputs $id] sd2] $KEYS] < 1e-6}] [expr {[relerr [out $id id] $i1] > 0.01}] \
          [asked {^loaddeck \S+/f[0-9a-f]+\.deck$}] [asked {^source }] [asked {^savedeck }] \
          [expr {[file mtime $deckfile] > 1000000}]] \
    {ready saved {1 1} 1 1 1 0 0 1}
  opa::set_input $id L 1.0
  set st [opa::wait $id]
  check {SD3 a size change on the loaded deck reaches another model bin and equals a fresh run} \
    [list $st [expr {[worst_of $id [cold $id [opa::inputs $id] sd3] $KEYS] < 1e-6}]] {ready 1}

  ## A size the models have no device for: this ngspice keeps its circuit.
  set g $::opserver::S($::opa::A($id,srv),pid)
  dict set ::opa::A($id,ctx) limits [dict create]
  opa::set_input $id L 500
  set st [opa::wait $id]
  check {SD6 a size outside every model bin is put back, and the same ngspice goes on} \
    [list $st [expr {[inp $id L] == 1.0}] [opa::status $id] [expr {$::opserver::S($::opa::A($id,srv),pid) == $g}] \
          [expr {[worst_of $id [cold $id [opa::inputs $id] sd6] $KEYS] < 1e-6}]] \
    {ready 1 {the models have no device for L = 500: put back} 1 1}
  opa::set_input $id W 3
  set st [opa::wait $id]
  check {SD6b the size change after a refused one is solved at the sizes on screen} \
    [list $st [expr {[inp $id W] == 3 && [inp $id L] == 1.0}] \
          [expr {[worst_of $id [cold $id [opa::inputs $id] sd6b] $KEYS] < 1e-6}]] {ready 1 1}

  ## A command of the request that fails: the values would be those of another point.
  set ::opa::A($id,pre_solve) {{alter vnothere = 1}}
  opa::set_input $id vgs 0.8
  set st [opa::wait $id]
  set bad [list $st [regexp {^no operating point} [opa::status $id]] [dict size [opa::outputs $id]]]
  set ::opa::A($id,pre_solve) {}
  set ::asked {}
  opa::set_input $id vgs 0.85
  set st [opa::wait $id]
  check {SD8 a request with a command that failed shows no values, and the next one sends every size again and is solved} \
    [list $bad $st [expr {[asked {^alterparam p_}] >= 4}] [asked {^reset$}] \
          [expr {[worst_of $id [cold $id [opa::inputs $id] sd8] $KEYS] < 1e-6}]] {{ready 1 0} ready 1 1 1}

  ## Another corner is another fixture, with a saved deck of its own.
  opa::set_corner $id ss
  set st [opa::wait $id]
  set from_ss [opa::loaded_from $id]
  set w_ss [worst_of $id [cold $id [opa::inputs $id] sd5] $KEYS]
  opa::set_corner $id tt
  set st2 [opa::wait $id]
  check {SD5 another corner is read from its files and saved beside the first, which is taken again on the way back} \
    [list $st $from_ss [expr {$w_ss < 1e-6}] $st2 [opa::loaded_from $id] [saved_files $cache]] {ready file 1 ready saved {2 2}}
  opa::set_corner $id ss
  set st [opa::wait $id]
  check {SD5b the second visit of a corner takes its saved deck} \
    [list $st [opa::loaded_from $id] [expr {[worst_of $id [cold $id [opa::inputs $id] sd5b] $KEYS] < 1e-6}]] {ready saved 1}

  ## What decides which models are read decides which saved deck is taken. Each of
  ## these is the fixture of the analyzer with one thing changed; a size is not one.
  set base_ctx $::opa::A($id,ctx)
  set base_text [opa::deck $base_ctx [opa::inputs $id]]
  set names [list [opa::_saved_base $id $base_text]]
  set variants [list \
    [list head [concat [dict get $base_ctx head] [list ".param p_w=1"]]] \
    [list head [concat [dict get $base_ctx head] [list ".param p_w=2"]]] \
    [list temp 85] \
    [list pre [list "set xyz = 1"]] \
    [list args -D]]
  foreach v $variants {
    set c [dict merge $base_ctx $v]
    set ::opa::A($id,ctx) $c
    lappend names [opa::_saved_base $id [opa::deck $c [opa::inputs $id]]]
  }
  set ::opa::A($id,ctx) $base_ctx
  set f [open [file join [dict get $base_ctx dir] .spiceinit] w]; puts $f "set xyz = 2"; close $f
  lappend names [opa::_saved_base $id $base_text]
  file delete [file join [dict get $base_ctx dir] .spiceinit]
  set other_size [opa::inputs $id]
  dict set other_size W 7
  check {SD10 a design variable, its value, the run's temperature, a pre-command, the arguments and the start-up file each have a saved deck of their own; a size has not} \
    [list [llength [lsort -unique $names]] \
          [expr {[opa::_saved_base $id [opa::deck $base_ctx $other_size]] eq [lindex $names 0]}]] {7 1}
  opa::destroy $id

  ## The same with ngspice: a design variable that the device line reads, at two
  ## values. The second analyzer must not be given the deck of the first.
  set vprops [dict merge $PROPS {mult p_user}]
  set vres {}
  foreach pv {1 4} {
    set id [opa::new [ctx_nfet [file join $scratch sd10_$pv] [list exe $pexe cache $cache props $vprops \
                        knobs {{W len 1} {L len 0.15} {nf count 1}} head [list ".lib $tiny tt" ".param p_user=$pv"]]]]
    opa::connect $id
    lappend vres [opa::wait $id] [opa::loaded_from $id] [out $id id]
    opa::destroy $id
  }
  lassign $vres st1 from1 id1 st4 from4 id4
  check {SD10b a design variable whose name starts like a size: its two values are two fixtures, and the current follows it} \
    [list $st1 $from1 $st4 $from4 [expr {[string is double -strict $id1] && [string is double -strict $id4] && $id4 > 3.5 * $id1 && $id4 < 4.5 * $id1}]] \
    {ready file ready file 1}

  ## A saved deck that ngspice does not take: here one that names another build.
  ## The fixture beside it is written anew with the load.
  set f [open $deckfile r]; set whole [read $f]; close $f
  regsub -line {^\*@ build .*$} $whole {*@ build of-another-day} other
  set f [open $deckfile w]; puts -nonewline $f $other; close $f
  file mtime $spicefile 1000000
  set nfiles [saved_files $cache]
  set ::asked {}
  set id [opa::new [ctx_nfet [file join $scratch sd4] [list exe $pexe cache $cache]]]
  opa::connect $id
  set st [opa::wait $id]
  set f [open $deckfile r]; set now [read $f]; close $f
  check {SD4 a saved deck that ngspice refuses is read from its files again and saved again} \
    [list [expr {$other ne $whole}] $st [opa::loaded_from $id] [expr {[relerr [out $id id] $i1] < 1e-9}] \
          [regexp {of-another-day} $now] [expr {[saved_files $cache] eq $nfiles}] \
          [asked {^loaddeck }] [asked {^source }] [asked {^savedeck }] [expr {[file mtime $spicefile] > 1000000}]] \
    {1 ready file 1 0 1 1 1 1 1}
  opa::destroy $id

  ## An analyzer that opens on a size the models refuse leaves its fixture behind.
  ## The next one of that kind must not trip over it, and gets its deck saved.
  set n0 [saved_files $cache]
  set id [opa::new [ctx_nfet [file join $scratch sd11a] [list exe $pexe cache $cache temp 40 limits {} \
                      knobs {{W len 1} {L len 500} {nf count 1} {mult count 1}}]]]
  opa::connect $id
  set sta [opa::wait $id]
  set n1 [saved_files $cache]
  opa::destroy $id
  set id [opa::new [ctx_nfet [file join $scratch sd11b] [list exe $pexe cache $cache temp 40]]]
  opa::connect $id
  set stb [opa::wait $id]
  check {SD11 a fixture left behind by an analyzer that failed on its size does not stop the next one} \
    [list $sta [expr {[lindex $n1 0] - [lindex $n0 0]}] [expr {[lindex $n1 1] - [lindex $n0 1]}] \
          $stb [opa::loaded_from $id] [expr {[worst_of $id [cold $id [opa::inputs $id] sd11] $KEYS] < 1e-6}] \
          [expr {[lindex [saved_files $cache] 1] - [lindex $n0 1]}]] {failed 1 0 ready file 1 1}
  opa::destroy $id

  ## A bench's include with a control section in which a command fails: the
  ## server counts it in the answer of the load, and it says nothing about the
  ## circuit. The analyzer is loaded once more as an ngspice without saved decks
  ## is, and works.
  set inc [file join $scratch ctl.inc]
  set f [open $inc w]; puts $f "* an include with commands\n.control\nalter vnothere = 1\n.endc"; close $f
  set n0 [saved_files $cache]
  set ::asked {}
  set id [opa::new [ctx_nfet [file join $scratch sd12] [list exe $pexe cache $cache head [list ".lib $tiny tt" ".include $inc"]]]]
  opa::connect $id
  set st [opa::wait $id]
  check {SD12 a command that fails in a control section of an included file does not fail the load} \
    [list $st [opa::loaded_from $id] [expr {[relerr [out $id id] $i1] < 1e-9}] [asked {^source fixture\.spice$}] \
          [asked {^savedeck }] [expr {[lindex [saved_files $cache] 1] - [lindex $n0 1]}]] {ready file 1 1 0 0}
  opa::destroy $id

  ## A folder ngspice could not be told the name of: no saved deck, and it works.
  set blank [file join $scratch "saved decks"]
  set id [opa::new [ctx_nfet [file join $scratch sd7] [list exe $pexe cache $blank]]]
  opa::connect $id
  set st [opa::wait $id]
  check {SD7 a folder with a blank in its name keeps no saved deck} \
    [list $st [opa::loaded_from $id] [file exists $blank] [expr {[relerr [out $id id] $i1] < 1e-9}]] {ready file 0 1}
  opa::destroy $id
  ## Nor does one with a character that ngspice's command language has a use for.
  set res {}
  foreach odd [list "c;d" "c\$d" "c'd" "c,d" "c>d" "c&d" "c d" "c\\d" "c`d"] {
    lappend res [opa::_cache_path_ok [file join $scratch $odd]]
  }
  lappend res [expr {![opa::_cache_path_ok [file join $scratch plain_Name-1.x+y]]}]
  set id [opa::new [ctx_nfet [file join $scratch sd7b] [list exe $pexe cache [file join $scratch {c;d}]]]]
  opa::connect $id
  set st [opa::wait $id]
  check {SD7b a folder whose name ngspice would not read as one word keeps no saved deck, and the analyzer works} \
    [list [lsort -unique $res] $st [opa::loaded_from $id] [expr {[relerr [out $id id] $i1] < 1e-9}]] {0 ready file 1}
  opa::destroy $id
  ## An @, as the home folder of a domain account has, is a plain character.
  set at [file join $scratch saved@decks]
  set res {}
  foreach round {1 2} {
    set id [opa::new [ctx_nfet [file join $scratch sd7c$round] [list exe $pexe cache $at]]]
    opa::connect $id
    lappend res [opa::wait $id] [opa::loaded_from $id] [expr {[relerr [out $id id] $i1] < 1e-9}]
    opa::destroy $id
  }
  check {SD7c a folder with an @ in its name keeps saved decks} [list $res [saved_files $at]] {{ready file 1 ready saved 1} {1 1}}

  ## The folder keeps the newest fixtures only.
  set pr [file join $scratch prune]; file mkdir $pr
  foreach {n t} {a 100 b 400 c 200 d 300 e 500} {
    close [open [file join $pr f$n.spice] w]; file mtime [file join $pr f$n.spice] $t
    if {$n ne {d}} { close [open [file join $pr f$n.deck] w]; file mtime [file join $pr f$n.deck] $t }
  }
  file mtime [file join $pr fa.deck] 600
  ## What a writer that was stopped half way left behind: two old ones, two of now.
  foreach {n t} {fq.deck.tmp11 100 fq.spice.22 100 fr.deck.tmp33 now fr.spice.44 now} {
    close [open [file join $pr $n] w]
    if {$t ne {now}} { file mtime [file join $pr $n] $t }
  }
  opa::_saved_prune $pr 4
  check {SD9 the oldest fixtures go with their decks, a deck that was loaded lately counts as new, and old leftovers of a writer go} \
    [lsort [glob -nocomplain -tails -directory $pr *]] \
    {fa.deck fa.spice fb.deck fb.spice fe.deck fe.spice fr.deck.tmp33 fr.spice.44}
  rename ::opserver::request {}
  rename ::opserver::request_as_is ::opserver::request
  set exe $keep_exe
  band_rows SD0 $sd_from $SD_ROWS
}

## -------------------------------------------- from the schematic (in xschem)
set X_ROWS {X1 X2 X3 X3b X4 X4b X6 X5 X7 X8 X8b X9}
set x_from [llength $ran]
## The decks ngspice saves of the fixtures stay in this suite's own folder.
set ::opa::cache_root [file join $scratch saved_decks_x]
if {[info commands ::xschem] eq {}} {
  foreach r [linsert $X_ROWS 0 X0] { skip $r "needs xschem" }
} elseif {!$have_models} {
  foreach r [linsert $X_ROWS 0 X0] { skip $r "needs ngspice, stdbuf, mkfifo and the sky130 models" }
} else {
  set _ws [file join $repo sky130A]
  set XSCHEM_LIBRARY_DEFS [file join $_ws xschem_libs library.defs]
  set library_registry_defs_only 1
  set XSCHEM_LIBRARY_PATH {}
  set library_default_layout nested
  set ::SKYWATER_MODELS [file join $_ws models libs.tech combined]
  set ::ASE_DEFAULT_MODELS [list [list file $tiny section tt]]
  set ::env(PDK) sky130A
  catch {::op_param_lists::set_pdk sky130A}
  catch {source [file join $_ws sky130_procs.tcl]}
  set ::netlist_dir $scratch
  ## Simulate the loaded bench for real: its netlist, the models, the six values
  ## of the named devices saved, one operating point. `extra` goes in front of `op`.
  proc simulate {cell devs params extra} {
    global scratch exe
    set nl [file join $scratch $cell.spice]
    set txt {}
    catch { set f [open $nl r]; set txt [read $f]; close $f }
    regsub -all {(?n)^\s*\.end\s*$} $txt {} txt
    set saves {}
    foreach d $devs { foreach p {id gm gds vgs vth vds} { lappend saves ".save @$d\[$p\]" } }
    set raw [file join $scratch $cell.raw]
    file delete -force $raw
    set f [open [file join $scratch ${cell}_bench.spice] w]
    puts -nonewline $f "$txt\n.lib $::tiny tt\n$params\n.temp 27\n.save all\n[join $saves \n]\n.control\n$extra\nop\nwrite $raw\n.endc\n.end\n"
    close $f
    set old [pwd]; cd $scratch
    catch {exec timeout 150 $exe -b ${cell}_bench.spice < /dev/null 2>@1}
    cd $old
    return $raw
  }

  xschem load [file join $_ws xschem_libs sky130_tests_ase tb_ft_test schematic tb_ft_test.sch]
  check {X1 something that is not a transistor is refused in plain words} \
    [list [catch {opa::context_from_instance Idref} e] [regexp {^Idref is not a MOS transistor} $e]] {1 1}
  set rc [catch {opa::context_from_instance M_DUT} ctx]
  check {X2 a three-terminal sky130 MOS is read from the schematic} \
    [list $rc [dict get $ctx type] [dict get $ctx model] [dict get $ctx nodes] [dict get $ctx devpath] \
          [lmap k [dict get $ctx knobs] {join $k =}] [dict get $ctx limits]] \
    [list 0 nmos sky130_fd_pr__nfet_01v8_lvt {d g 0 b} m.xm1.msky130_fd_pr__nfet_01v8_lvt \
          {W=len=10 L=len=0.15 nf=count=1 mult=count=1} {W {0.42 1010 nf} L {0.15 20.2 {}}}]
  check {X3 with no results loaded the window starts at a named bias and says so} \
    [list [dict get $ctx bias] [regexp {^no operating point is loaded for M_DUT} [dict get $ctx simnote]]] \
    {{vgs 0.9 vds 0.9 vbs 0} 1}
  set keep_root $::opa::cache_root
  set c1 [dict get $ctx cache]
  set ::opa::cache_root none
  set c2 [dict get [opa::context_from_instance M_DUT] cache]
  set ::opa::cache_root {}
  set c3 [dict get [opa::context_from_instance M_DUT] cache]
  set ::opa::cache_root $keep_root
  check {X3b the saved decks go to the folder that is named, to none when told so, and else to the user's xschem folder} \
    [list [expr {$c1 eq $keep_root}] $c2 [expr {$c3 eq [file join $::USER_CONF_DIR opa_cache]}]] {1 {} 1}

  ## The bench simulated for real, then the analyzer on its two transistors.
  catch {xschem netlist}
  set devs {}
  foreach i {M_DUT M_BIAS} { lappend devs [string trimleft [op_annot::devpath $i] @] }
  catch {xschem raw read [simulate tb_ft_test $devs {} {}] op}
  set rc [catch {opa::context_from_instance M_DUT} ctx]
  set vg [opa::raw_value v(net3)]; set vdr [opa::raw_value v(net1)]
  check {X4 the bias of the device is the difference of its node voltages in the results} \
    [list $rc [expr {$vg ne {} && $vdr ne {} && $vg > 0.3}] \
          [expr {!$rc && $vg ne {} && [relerr [dict get $ctx bias vgs] $vg] < 1e-8}] \
          [expr {!$rc && $vdr ne {} && [relerr [dict get $ctx bias vds] $vdr] < 1e-8}]] {0 1 1 1}
  set id {}
  if {!$rc} { set id [opa::new $ctx]; opa::connect $id; opa::wait $id }
  set worst 1
  if {$id ne {} && [dict size [dict get $ctx sim]] == 6} {
    set worst 0
    foreach k {id gm gds vth vgs vds} { set e [relerr [out $id $k] [dict get $ctx sim $k]]; if {$e > $worst} { set worst $e } }
  }
  check {X4b on the simulated bench the first solve gives the six values the simulation saved, and says so} \
    [list [expr {$worst < 1e-5}] [expr {$id ne {} ? [regexp {^matches the simulation \(within [-0-9.e+]+ %\)$} [opa::match $id]] : 0}]] {1 1}
  if {$id ne {}} { opa::destroy $id }

  ## The netlist values this code works out for other sizes, against xschem's own.
  set rc [catch {opa::context_from_instance M_DUT} ctx]
  set same {}
  foreach {wv nfv} {3 2 7 5 0.84 2} {
    ## W first to a width every finger count here allows: the property form's
    ## limits would move a W that is too narrow for the fingers of the step before.
    xschem setprop instance M_DUT W 50 -fast
    xschem setprop instance M_DUT nf $nfv -fast
    xschem setprop instance M_DUT W $wv -fast
    if {[xschem getprop instance M_DUT W] != $wv || [xschem getprop instance M_DUT nf] != $nfv} { lappend same moved; continue }
    set worst 0
    foreach {k kind v} [opa::token_values $ctx [dict create W $wv L 0.15 nf $nfv mult 1]] {
      if {$k ni {ad as pd ps nrd nrs}} { continue }
      set x [xschem translate M_DUT @$k]
      if {![string is double -strict $x] || abs($x - $v) > 1e-9 * (abs($x) + 1e-30)} { set worst 1 }
    }
    lappend same $worst
  }
  xschem setprop instance M_DUT W 10 -fast
  xschem setprop instance M_DUT nf 1 -fast
  check {X6 the drain and source areas and perimeters for three sizes equal the netlister's} $same {0 0 0}
  set rc [catch {opa::context_from_instance M_BIAS} ctx]
  check {X5 a transistor whose gate and drain share a net opens tied, with its current given} \
    [list $rc [expr {$rc ? {} : [dict get $ctx diode]}] [expr {$rc ? {} : [dict get $ctx drive]}]] {0 1 i}
  xschem setprop instance M_DUT W Wfoo -fast
  check {X7 a size that leads to no number is refused, with the name it stopped at} \
    [list [catch {opa::context_from_instance M_DUT} e] [regexp {^M_DUT has W=Wfoo, and that does not lead to a number} $e]] {1 1}
  xschem setprop instance M_DUT W 10 -fast

  ## A device one level down, in a cell that takes its sizes as parameters: a ring
  ## of inverters, each a PMOS and an NMOS with four terminals on the cell's ports.
  xschem load [file join $_ws xschem_libs sky130_tests_ase test_inv schematic test_inv.sch]
  xschem setprop instance x4 W_N 1 -fast
  xschem setprop instance x4 W_P 2 -fast
  catch {xschem netlist}
  xschem unselect_all
  xschem select instance x4
  catch {xschem descend}
  set lvl [xschem get currsch]
  set devs {}
  foreach i {M1 M2} { lappend devs [string trimleft [op_annot::devpath $i] @] }
  catch {xschem go_back}
  catch {xschem raw read [simulate test_inv $devs {.param VCC=1.8 WN=1 WP=2} {alter vvcc dc = 1.8}] op}
  set vin [opa::raw_value {v(z[0])}]; set vcc [opa::raw_value v(vcc)]; set vdp [opa::raw_value v(x4.dp)]
  xschem unselect_all
  xschem select instance x4
  catch {xschem descend}
  set rcn [catch {opa::context_from_instance M1} nctx]
  set rcp [catch {opa::context_from_instance M2} pctx]
  check {X8 one level down: sizes from the cell's parameters, bias from the nets its ports are on and from a net inside the cell} \
    [list $lvl $rcn $rcp [expr {$rcn ? {} : [lmap k [dict get $nctx knobs] {join $k =}]}] \
          [expr {$rcp ? {} : [lmap k [dict get $pctx knobs] {join $k =}]}] \
          [expr {$vin ne {} && $vcc ne {} && $vin > 0.3 && $vin < 1.5}] \
          [expr {!$rcn && $vin ne {} && [relerr [dict get $nctx bias vgs] $vin] < 1e-8}] \
          [expr {!$rcp && $vin ne {} && $vcc ne {} && [relerr [dict get $pctx bias vgs] [expr {$vcc - $vin}]] < 1e-8}] \
          [expr {!$rcp && $vdp ne {} && $vcc ne {} && [relerr [dict get $pctx bias vds] [expr {$vcc - $vdp}]] < 1e-8}] \
          [expr {$rcp ? {} : [lsearch -glob [dict get $pctx notes] {*not in the results*}]}]] \
    [list 1 0 0 {W=len=1 L=len=0.15 nf=count=1 mult=count=1} {W=len=2 L=len=0.15 nf=count=1 mult=count=1} 1 1 1 1 -1]
  check {X8b the notes say where each size came from} \
    [expr {$rcp ? {} : [lindex [dict get $pctx notes] 0]}] \
    {W is written as 'W_P' on the schematic; the window starts from its value 2}
  set id {}
  if {!$rcp} { set id [opa::new $pctx]; opa::connect $id; opa::wait $id }
  set worst 1
  if {$id ne {} && [dict size [dict get $pctx sim]] == 6} {
    set worst 0
    foreach k {id gm gds vth vgs vds} { set e [relerr [out $id $k] [dict get $pctx sim $k]]; if {$e > $worst} { set worst $e } }
  }
  check {X9 the PMOS one level down: the first solve gives the six values the simulation saved} \
    [list [expr {$worst < 1e-5}] [expr {$id ne {} ? [regexp {^matches the simulation} [opa::match $id]] : 0}]] {1 1}
  if {$id ne {}} { opa::destroy $id }
  catch {xschem go_back}
  band_rows X0 $x_from $X_ROWS
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"; exit 0
} else { puts "RESULT: $fail FAILED ($npass passed)"; exit 1 }
