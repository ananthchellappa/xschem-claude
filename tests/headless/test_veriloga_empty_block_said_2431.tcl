# issue 2431: a cell with a Verilog-A view and no schematic is not written with nothing inside
# without a word. The netlister takes the view for a block that a placement of that symbol
# netlists from (issue 2405); a netlist holds one subcircuit of a name, so another placement
# can call a block that was written empty: the netlister answered 0 and said nothing.
#   VE2431-A*  two libraries with a cell of one name
#   VE2431-B*  one symbol under two names (lib/cell and a relative path): one symbol, its device
#   VE2431-C*  the only placement names the cell's own schematic, which is not there
#   VE2431-D*  the facts without an advice, where following one would not do
#   VE2431-S*  the same lines from Check and Save (`xschem check_schematic`)
#   VE2431-Q*  a netlist that is right, or whose empty block nothing calls, gains no line
# The compiler is a stand-in that copies its input: no row simulates.
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_veriloga_empty_block_said_2431
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}
proc ve_put {f text} { file mkdir [file dirname $f] ; set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc ve_get {f} { if {[catch {set fd [open $f] ; set t [read $fd] ; close $fd}]} { return {} } ; return $t }

set D [test_scratch vasaid2431]
set VA [ve_get [file join [file dirname [info script]] fixtures veriloga_view vlib vamp veriloga vamp.va]]
ve_put $D/bin/cc "#!/bin/sh\ncp \"\$1\" \"\$3\"\n"
file attributes $D/bin/cc -permissions 0755
set ::veriloga_compiler $D/bin/cc
set H "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nK {type=subcircuit\nformat=\"@name @pinlist @symname gain=@gain offset=@offset\"\ntemplate=\"name=x1 gain=2 offset=0\"\n}\nB 5 -82.5 -2.5 -77.5 2.5 {name=in dir=in}\nB 5 -82.5 17.5 -77.5 22.5 {name=out dir=out}\n"
set PINS "C {devices/ipin.sym} -300 0 0 0 {name=p1 lab=in}\nC {devices/opin.sym} -300 40 0 0 {name=p2 lab=out}\n"
set BODY "${H}${PINS}C {devices/res.sym} 200 0 0 0 {name=R1 value=1k}\nC {devices/lab_pin.sym} 200 -30 0 0 {name=l1 lab=in}\nC {devices/lab_pin.sym} 200 30 0 0 {name=l2 lab=out}\n"
# la, lb: vamp with a view and no schematic. lc: vamp with a schematic. lb also: vother (the
# same view under another name). la also: body (a schematic), wrap (its sheet places lb/vamp)
ve_put $D/library.defs "DEFINE la la\nDEFINE lb lb\nDEFINE lc lc\n"
foreach l {la lb lc} { ve_put $D/$l/vamp/symbol/vamp.sym $SYM }
foreach l {la lb} { ve_put $D/$l/vamp/veriloga/vamp.va $VA }
ve_put $D/lc/vamp/schematic/vamp.sch $BODY
ve_put $D/lb/vother/symbol/vother.sym $SYM
ve_put $D/lb/vother/veriloga/vother.va [string map {vamp vother} $VA]
ve_put $D/la/body/schematic/body.sch $BODY
ve_put $D/la/wrap/symbol/wrap.sym $SYM
ve_put $D/la/wrap/schematic/wrap.sch "${H}${PINS}C {lb/vamp.sym} 0 0 0 0 {name=x1}\nC {devices/lab_pin.sym} -80 0 0 0 {name=l1 lab=in}\nC {devices/lab_pin.sym} -80 20 0 0 {name=l2 lab=out}\n"
set XSCHEM_LIBRARY_DEFS $D/library.defs
set XSCHEM_LIBRARY_PATH $XSCHEM_LIBRARY_PATH

# a bench: placements {symbol attributes ...}, each with its output on o<k>, in driven
proc ve_bench {args} {
  set t "$::H" ; set k 0
  append t "C {devices/vsource.sym} -400 0 0 0 {name=V1 value=1}\nC {devices/gnd.sym} -400 30 0 0 {name=l8 lab=0}\nC {devices/lab_pin.sym} -400 -30 0 0 {name=l9 lab=in}\n"
  foreach {sym attr} $args {
    set y [expr {200 * $k}] ; incr k
    append t "C {$sym} 0 $y 0 0 {name=x$k $attr}\nC {devices/lab_pin.sym} -80 $y 0 0 {name=la$k lab=in}\nC {devices/lab_pin.sym} -80 [expr {$y + 20}] 0 0 {name=lb$k lab=o$k}\n"
  }
  ve_put $::D/s/t.sch $t
  xschem load $::D/s/t.sch
}
proc ve_block {t cell} {
  if {![regexp "\\n\\.subckt $cell \[^\\n\]*?\\n(.*?)\\.ends" $t -> b]} { return {no subcircuit} }
  if {[regexp "(^|\\n)N1 in out ${cell}_va" $b]} { return device }
  return [expr {[string trim $b] eq {} ? {EMPTY} : {body}}]
}
proc ve_lines {t} { return [lsearch -all -inline -glob [split $t \n] {Warning: Symbol *nothing inside*}] }
# {answer, the block of the cell, the lines}
proc ve_net {{cell vamp}} {
  set ::netlist_dir $::D/net ; file mkdir $::D/net ; file delete $::D/net/t.net
  xschem set netlist_type spice ; xschem set netlist_name t.net
  catch {xschem netlist -noalert} a
  return [list $a [ve_block [ve_get $::D/net/t.net] $cell] [ve_lines [xschem get infowindow_text]]]
}
proc ve_checked {} { xschem set netlist_type spice ; return [ve_lines [xschem check_schematic]] }
# the facts: the symbol whose block is empty, and the placement that calls it
proc ve_fact {sym who {sheet t.sch}} { return "Warning: Symbol $sym: its subcircuit 'vamp' has nothing inside, and $who on the sheet $sheet calls it." }
proc ve_two {sym who {sheet t.sch}} { return "[ve_fact $sym $who $sheet] A netlist holds one subcircuit of a name: rename one of the two cells." }
proc ve_gone {sym who} { return "[ve_fact $sym $who] That schematic is not there." }
proc ve_miss {sym sch} { return "[ve_gone $sym "x1 of $sym with schematic=$sch"] Take the schematic attribute off x1 (the cell's Verilog-A view is netlisted then), or draw the schematic." }

# ---- A
set own schematic=la/body.sch
ve_bench la/vamp.sym $own lb/vamp.sym {}
check {VE2431-A1 la/vamp placed with a schematic of its own, lb/vamp placed plainly: the netlist is what it was and ONE line names both and what to do} \
  [ve_net] [list 0 EMPTY [list [ve_two la/vamp.sym {x2 of lb/vamp.sym}]]]
check {VE2431-S1 Check and Save says the same line} [ve_checked] [list [ve_two la/vamp.sym {x2 of lb/vamp.sym}]]
ve_bench la/vamp.sym $own la/wrap.sym {}
check {VE2431-A2 lb/vamp placed a level down: the line names that sheet} [ve_net] [list 0 EMPTY [list [ve_two la/vamp.sym {x1 of lb/vamp.sym} wrap.sch]]]
ve_bench la/vamp.sym $own lc/vamp.sym {}
check {VE2431-A3 the second cell has a real schematic: its body is not in the netlist either, and the line says so} \
  [list [ve_net] [ve_checked]] [list [list 0 EMPTY [list [ve_two la/vamp.sym {x2 of lc/vamp.sym}]]] [list [ve_two la/vamp.sym {x2 of lc/vamp.sym}]]]
ve_bench la/vamp.sym $own lb/vamp.sym {} lb/vamp.sym {} lc/vamp.sym {}
check {VE2431-A4 three placements call the empty block: one line} [llength [lindex [ve_net] 2]] 1
ve_bench la/vamp.sym $own lb/vother.sym {}
check {VE2431-A5 the cure followed, one of the two renamed: its device is in the netlist, no line} [list [ve_net vother] [ve_checked]] {{0 device {}} {}}

ve_bench la/vamp.sym schematic=lc/vamp.sch
set l [list [ve_fact la/vamp.sym {x1 of la/vamp.sym with schematic=lc/vamp.sch}]]
check {VE2431-A6 the only placement names the schematic of a cell of the same name in another library: the line, with no advice (a new name alone would not do)} \
  [list [ve_net] [ve_checked]] [list [list 0 EMPTY $l] $l]
ve_bench la/vamp.sym $own lb/vother.sym schematic=la/wrap.sch
check {VE2431-A7 the block that calls it is itself called by a `schematic` attribute: the line} [ve_net] [list 0 EMPTY [list [ve_two la/vamp.sym {x1 of lb/vamp.sym} wrap.sch]]]

# ---- D: no advice where following it is not enough
proc ve_said {want} { return [list [list 0 EMPTY [list $want]] [list $want]] }
ve_bench la/vamp.sym {schematic=vamp spice_sym_def=".subckt vamp in out gain=1 offset=0
R1 in out 1k
.ends"}
check {VE2431-D1 the placement brings its own subcircuit text under the cell's own name: the facts only (it said to draw the schematic)} \
  [list [ve_net] [ve_checked]] [ve_said [ve_fact la/vamp.sym {x1 of la/vamp.sym with schematic=vamp}]]
ve_bench la/vamp.sym $own lb/vamp.sym schematic=lb/vamp.sch
check {VE2431-D2 the OTHER cell's placement names a schematic that is not there: the facts only (taking the attribute off leaves the block empty)} \
  [list [ve_net] [ve_checked]] [ve_said [ve_gone la/vamp.sym {x2 of lb/vamp.sym with schematic=lb/vamp.sch}]]
ve_bench la/vamp.sym schematic=la/vamp.sch lb/vamp.sym {}
check {VE2431-D3 a missing schematic on the first cell and a plain placement of the second: the facts only (the attribute taken off, the second cell would get the first one's view)} \
  [list [ve_net] [ve_checked]] [ve_said [ve_fact la/vamp.sym {x2 of lb/vamp.sym}]]
ve_bench la/vamp.sym $own lb/vamp.sym {} lc/vamp.sym {}
check {VE2431-D4 two other cells of the name: the facts only (one new name leaves two)} \
  [list [ve_net] [ve_checked]] [ve_said [ve_fact la/vamp.sym {x2 of lb/vamp.sym}]]
file mkdir $D/ld/vamp/symbol
if {![catch {file link -symbolic $D/ld/vamp/symbol/vamp.sym $D/la/vamp/symbol/vamp.sym}]} {
  ve_put $D/library.defs "DEFINE la la\nDEFINE lb lb\nDEFINE lc lc\nDEFINE ld ld\n"
  ve_bench la/vamp.sym $own ld/vamp.sym {}
  check {VE2431-D5 one symbol, the second name through a symbolic link: the facts only (there is one cell to rename)} \
    [list [ve_net] [ve_checked]] [ve_said [ve_fact la/vamp.sym {x2 of ld/vamp.sym}]]
} else { puts "skip: VE2431-D5 -- no symbolic link can be made here" }
set flat_netlist 1
ve_bench la/vamp.sym schematic=la/vamp.sch
set r [lindex [ve_net] 2]
ve_bench la/vamp.sym $own lb/vamp.sym {}
set r2 [lindex [ve_net] 2]
set flat_netlist 0
check {VE2431-D6 a flat netlist takes no Verilog-A view: the facts only} [list $r $r2] \
  [list [list [ve_gone la/vamp.sym {x1 of la/vamp.sym with schematic=la/vamp.sch}]] [list [ve_fact la/vamp.sym {x2 of lb/vamp.sym}]]]

# ---- B (a relative name is looked up from the working folder)
set rel ../la/vamp/symbol/vamp.sym
set pwd0 [pwd] ; cd $D/s
ve_bench $rel {}
check {VE2431-B1 a symbol placed by a relative path, alone: the device, no line} [list [ve_net] [ve_checked]] {{0 device {}} {}}
set r {}
foreach {a b} [list la/vamp.sym $rel $rel la/vamp.sym la/vamp $rel la/vamp.sym ./../la/vamp/symbol/vamp.sym la/vamp.sym $D/la/vamp/symbol/vamp.sym] {
  ve_bench $a $own $b {}
  lappend r [ve_net] [ve_checked]
}
check {VE2431-B2 one symbol under two names, the first placement with a schematic of its own: they are one symbol, the device is in the netlist, no line} \
  [lsort -unique $r] {{} {0 device {}}}
ve_bench la/vamp.sym $own ../lb/vamp/symbol/vamp.sym {}
check {VE2431-B3 the OTHER library's cell by a relative path: it is not taken for this one, the line} \
  [list [ve_net] [ve_checked]] [list [list 0 EMPTY [list [ve_two la/vamp.sym {x2 of ../lb/vamp/symbol/vamp.sym}]]] [list [ve_two la/vamp.sym {x2 of ../lb/vamp/symbol/vamp.sym}]]]
cd $pwd0

# ---- C
set n 0
foreach sch {la/vamp.sch la/vamp} {
  ve_bench la/vamp.sym schematic=$sch
  check "VE2431-C[incr n] schematic=$sch on the only placement, a schematic that is not there: the line, also from Check and Save" \
    [list [ve_net] [ve_checked]] [list [list 0 EMPTY [list [ve_miss la/vamp.sym $sch]]] [list [ve_miss la/vamp.sym $sch]]]
}
ve_bench la/vamp.sym {}
check {VE2431-C3 the cure followed, the attribute taken off: the device, no line} [list [ve_net] [ve_checked]] {{0 device {}} {}}
ve_put $D/la/vamp/schematic/vamp.sch $BODY
ve_bench la/vamp.sym {}
set r [list [ve_net] [ve_checked]]
file delete $D/la/vamp/schematic/vamp.sch
check {VE2431-C4 the other cure, the schematic drawn: its body, no line} $r {{0 body {}} {}}

# ---- Q
ve_bench la/vamp.sym $own
check {VE2431-Q1 the only placement has a schematic of its own: nothing calls the empty block, no line} [list [ve_net] [ve_checked]] {{0 EMPTY {}} {}}
ve_bench la/vamp.sym $own la/vamp.sym {}
check {VE2431-Q2 a second placement of the same symbol takes the view} [list [ve_net] [ve_checked]] {{0 device {}} {}}
ve_bench lb/vamp.sym {} la/vamp.sym $own
check {VE2431-Q3 the plain placement comes first: the netlist is right, no line} [list [ve_net] [ve_checked]] {{0 device {}} {}}
ve_bench la/vamp.sym $own lb/vamp.sym spice_ignore=true
check {VE2431-Q4 the other placement is switched off: no line} [list [lindex [ve_net] 2] [ve_checked]] {{} {}}
ve_bench la/vamp.sym $own la/wrap.sym spice_ignore=true
check {VE2431-Q6 the block that calls it is switched off (its text is written, nothing uses it): no line} [list [lindex [ve_net] 2] [ve_checked]] {{} {}}
ve_bench la/vamp.sym $own lb/vamp.sym {}
ve_net
ve_bench la/vamp.sym {}
check {VE2431-Q5 nothing is remembered from one netlist to the next} [ve_net] {0 device {}}

if {$fail == 0} { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" } \
else { puts "RESULT: $fail FAILED of [expr {$fail + $npass}]" }
exit [expr {$fail != 0}]
