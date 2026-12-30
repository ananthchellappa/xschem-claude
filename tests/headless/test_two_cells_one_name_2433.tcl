# issue 2433: two libraries hold a cell of ONE name and a design uses both. A netlist holds one
# subcircuit of a name, so both placements ran on the first one's schematic and nothing was said.
# One Warning line for a name says which placement calls a block that is not its own and where
# the two come from. The netlist is what it was.
#   TC2433-A*  two cells of one name: the line, the netlist, the cure it names
#   TC2433-P*  the second one comes in through a `schematic` attribute
#   TC2433-F*  the same in the other four formats
#   TC2433-N*  the first cell of the name writes no subcircuit at all
#   TC2433-V*  cells with Verilog-A views, and the line of issue 2431 (not said twice)
#   TC2433-S*  Check and Save (`xschem check_schematic`)
#   TC2433-Q*  what gains no line
# No row simulates; the Verilog-A compiler is a stand-in that copies its input.
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_two_cells_one_name_2433
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}
proc tc_put {f text} { file mkdir [file dirname $f] ; set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc tc_get {f} { if {[catch {set fd [open $f] ; set t [read $fd] ; close $fd}]} { return {} } ; return $t }

set here [file normalize [file dirname [info script]]]
set D [test_scratch onename2433]
set H "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
# a symbol: extra attributes, its pins in the order given
proc tc_sym {{attr {}} {pins {in out}} {templ {name=x1 gain=2}}} {
  set t "v {xschem version=3.4.8RC file_version=1.3}\nK {type=subcircuit\nformat=\"@name @pinlist @symname gain=@gain\"\ntemplate=\"$templ\"\n$attr}\n"
  foreach p $pins { append t [dict get {in "B 5 -82.5 -2.5 -77.5 2.5 {name=in dir=in}\n" out "B 5 -82.5 17.5 -77.5 22.5 {name=out dir=out}\n"} $p] }
  return $t
}
# a schematic: one resistor of its own value, so that a row reads whose body is in the netlist
proc tc_sch {value {more {}}} {
  return "$::H[set ::PINS]C {devices/res.sym} 200 0 0 0 {name=R1 value=$value}\nC {devices/lab_pin.sym} 200 -30 0 0 {name=l1 lab=in}\nC {devices/lab_pin.sym} 200 30 0 0 {name=l2 lab=out}\n$more"
}
set PINS "C {devices/ipin.sym} -300 0 0 0 {name=p1 lab=in}\nC {devices/opin.sym} -300 40 0 0 {name=p2 lab=out}\n"
proc tc_cell {lib cell value args} {
  tc_put $::D/$lib/$cell/symbol/$cell.sym [tc_sym {*}$args]
  if {$value ne {}} { tc_put $::D/$lib/$cell/schematic/$cell.sch [tc_sch $value] }
}
set defs {}
foreach l {la lb lc ld le} { append defs "DEFINE $l $l\n" }
tc_put $D/library.defs $defs
tc_cell la amp 1k ; tc_cell lb amp 2k ; tc_cell lc amp 3k
tc_cell lb amp2 2k                           ;# lb/amp under a name of its own
tc_cell la other 7k ; tc_cell lb other2 8k   ;# placements with a `schematic` attribute
proc tc_wrap {lib cell child {attr {}}} {    ;# a block whose sheet places `child`
  tc_put $::D/$lib/$cell/symbol/$cell.sym [tc_sym]
  tc_put $::D/$lib/$cell/schematic/$cell.sch "$::H[set ::PINS]C {$child} 0 0 0 0 {name=x7 $attr}\nC {devices/lab_pin.sym} -80 0 0 0 {name=l1 lab=in}\nC {devices/lab_pin.sym} -80 20 0 0 {name=l2 lab=out}\n"
}
tc_wrap la wrap lb/amp.sym
tc_cell la prim {} "spice_primitive=true\n" ; tc_cell lb prim 5k ; tc_cell lc prim {} "default_schematic=ignore\n"
tc_cell ld amp 1k                            ;# a copy of la/amp, letter for letter
tc_cell la para 4k {} {in out} {name=x1 gain=2} ; tc_cell lb para 4k {} {in out} {name=x1 gain=5}
tc_cell la turn 6k {} {in out} ; tc_cell lb turn 6k {} {out in}
set XSCHEM_LIBRARY_DEFS $D/library.defs
set XSCHEM_LIBRARY_PATH $XSCHEM_LIBRARY_PATH

# a bench: placements {symbol attributes ...}, x1 x2 ..
proc tc_bench {args} {
  set t [expr {[info exists ::OLDHEAD] ? $::OLDHEAD : $::H}] ; set k 0
  append t "C {devices/ipin.sym} -400 -30 0 0 {name=p9 lab=in}\n"
  foreach {sym attr} $args {
    set y [expr {200 * $k}] ; incr k
    append t "C {$sym} 0 $y 0 0 {name=x$k $attr}\nC {devices/lab_pin.sym} -80 $y 0 0 {name=la$k lab=in}\nC {devices/lab_pin.sym} -80 [expr {$y + 20}] 0 0 {name=lb$k lab=o$k}\n"
  }
  tc_put $::D/s/t.sch $t
  xschem load $::D/s/t.sch
}
proc tc_lines {t} { return [lsearch -all -inline -glob [split $t \n] {*A netlist holds one*of a name*}] }
# {answer, the resistor values of the blocks `cell` in the netlist, the lines}
proc tc_net {{cell amp} {fmt spice}} {
  set ::netlist_dir $::D/net ; file mkdir $::D/net ; file delete $::D/net/t.net
  xschem set netlist_type $fmt ; xschem set netlist_name t.net
  catch {xschem netlist -noalert} a
  set ::NET [tc_get $::D/net/t.net] ; set v {}
  foreach {-> b} [regexp -all -inline "\\n\\.subckt $cell \[^\\n\]*\\n(.*?)\\.ends" $::NET] {
    lappend v [expr {[regexp {R1 in out (\S+)} $b -> r] ? $r : [regexp {N1 in out} $b] ? {device} : {empty}}]
  }
  return [list $a $v [tc_lines [xschem get infowindow_text]]]
}
proc tc_checked {{fmt spice}} { xschem set netlist_type $fmt ; return [tc_lines [xschem check_schematic]] }
proc tc_file {lib cell {view schematic}} { return $::D/$lib/$cell/$view/$cell.[dict get {schematic sch symbol sym veriloga va} $view] }
proc tc_say {sym who sheet cell w p {end {rename one of the two cells.}} {block subcircuit}} {
  return "Warning: Symbol $sym: $who on the sheet $sheet calls the $block '$cell', and the one in the netlist is not its own: it comes from $w, not from $p. A netlist holds one $block of a name: $end"
}

# ---- A
set say12 [tc_say lb/amp.sym x2 t.sch amp [tc_file la amp] [tc_file lb amp]]
tc_bench la/amp.sym {} lb/amp.sym {}
check {TC2433-A1 la/amp and lb/amp: the netlist is what it was, one block with the first one's body, answer 0, and ONE line names both files} \
  [tc_net] [list 0 1k [list $say12]]
check {TC2433-A2 both placements call that block} [regexp -all -line {^x[12] in o[12] amp } $NET] 2
check {TC2433-S1 Check and Save says the same line} [tc_checked] [list $say12]
check {TC2433-S2 a row of Check and Save, a warning that selects the placements of the cell that is not in the netlist} \
  [lmap d [chksave::erc_findings $say12] {list [dict get $d sev] [dict get $d sym] [dict exists $d inst]}] {{warning lb/amp.sym 0}}
tc_bench lb/amp.sym {} la/amp.sym {}
check {TC2433-A3 the other order: the other body, the line the other way round} [tc_net] \
  [list 0 2k [list [tc_say la/amp.sym x2 t.sch amp [tc_file lb amp] [tc_file la amp]]]]
tc_bench la/amp.sym {} la/wrap.sym {}
check {TC2433-A4 lb/amp a level down: the line names that sheet (Check and Save looks at one sheet)} [list [tc_net] [tc_checked]] \
  [list [list 0 1k [list [tc_say lb/amp.sym x7 wrap.sch amp [tc_file la amp] [tc_file lb amp]]]] {}]
tc_bench la/amp.sym {} lb/amp.sym {} lb/amp.sym {} la/amp.sym {} la/wrap.sym {}
check {TC2433-A5 many placements: one line for the name} [tc_net] [list 0 1k [list $say12]]
tc_bench la/amp.sym {} lb/amp.sym {} lc/amp.sym {}
set l [list [tc_say lb/amp.sym x2 t.sch amp [tc_file la amp] [tc_file lb amp] {give each of them a name of its own.}]]
check {TC2433-A6 three libraries: one line, and each needs a name of its own} [list [tc_net] [tc_checked]] [list [list 0 1k $l] $l]
tc_bench la/amp.sym {} lb/amp.sym {} la/turn.sym {} lb/turn.sym {}
check {TC2433-A7 two names: two lines} [llength [lindex [tc_net] 2]] 2
tc_bench la/amp.sym {} lb/amp2.sym {}
check {TC2433-A8 the cure followed: both bodies, no line} [list [tc_net] [lindex [tc_net amp2] 1] [tc_checked]] {{0 1k {}} 2k {}}
tc_bench la/para.sym {} lb/para.sym {}
check {TC2433-A9 one schematic in two copies, but the symbols' parameters differ: the block's line has the first ones} \
  [tc_net para] [list 0 4k [list [tc_say lb/para.sym x2 t.sch para [tc_file la para] [tc_file lb para]]]]
tc_bench la/turn.sym {} lb/turn.sym {}
set l [list "Warning: Symbol lb/turn.sym: x2 on the sheet t.sch calls the subcircuit 'turn', and the one in the netlist has the pins of another symbol: those of [tc_file la turn symbol], not those of [tc_file lb turn symbol]. A netlist holds one subcircuit of a name: rename one of the two cells."]
check {TC2433-A10 one schematic in two copies, the pins in another order: the line says so} [list [tc_net turn] [tc_checked]] [list [list 0 6k $l] $l]
check {TC2433-A11 (the fixture of A10: x2 gives its nodes the other way round)} [regexp -line {^x2 o2 in turn } $NET] 1
foreach OLDHEAD [list "v {xschem version=2.9.7 file_version=1.0}\nG {}\nV {}\nS {}\nE {}\n" "G {}\nV {}\nS {}\nE {}\n"] {
  tc_bench la/amp {} lb/amp {}
  lappend old [llength [lindex [tc_net] 2]] [llength [lindex [tc_net] 2]]
  tc_bench la/amp {} la/amp.sym {}
  lappend old [llength [lindex [tc_net] 2]]
}
unset OLDHEAD
check {TC2433-A12 a sheet of an old version, whose names change during the netlist: the line at the first netlist and the second, none for one cell} $old {1 1 0 1 1 0}

# ---- P
tc_bench la/amp.sym {} la/other.sym schematic=lb/amp.sch
set l [list [tc_say la/other.sym {x2 (schematic=lb/amp.sch)} t.sch amp [tc_file la amp] [tc_file lb amp] {rename one of the two schematics.}]]
check {TC2433-P1 a placement takes the schematic of a cell whose name is in the netlist already: the line} [list [tc_net] [tc_checked]] [list [list 0 1k $l] $l]
tc_bench la/other.sym schematic=la/amp.sch lb/amp.sym {}
set l [list [tc_say la/other.sym {x1 (schematic=la/amp.sch)} t.sch amp [tc_file lb amp] [tc_file la amp] {rename one of the two schematics.}]]
check {TC2433-P2 the plain placement's block is the one written: the line is the other's} [list [tc_net] [tc_checked]] [list [list 0 2k $l] $l]
tc_bench la/amp.sym {} la/other.sym schematic=lb/amp2.sch
check {TC2433-P3 the cure followed} [list [tc_net] [lindex [tc_net amp2] 1] [tc_checked]] {{0 1k {}} 2k {}}
tc_bench la/amp.sym schematic=amp_b lb/amp.sym schematic=amp_b
set l [list [tc_say lb/amp.sym {x2 (schematic=amp_b)} t.sch amp_b [tc_file la amp] [tc_file lb amp] {give x2 another name in its schematic attribute.}]]
check {TC2433-P4 one name given to two cells with no file of that name: both get the first one's schematic, and the line} [list [tc_net amp_b] [tc_checked]] [list [list 0 1k $l] $l]
tc_bench la/amp.sym schematic=amp_b lb/amp.sym schematic=amp_c
check {TC2433-P5 the cure followed} [list [tc_net amp_b] [lindex [tc_net amp_c] 1] [tc_checked]] {{0 1k {}} 2k {}}

# ---- F
foreach {fmt block} {spectre subckt verilog module vhdl entity tedax block} {
  tc_bench la/amp.sym {} lb/amp.sym {} lc/amp.sym {}
  set l [list [tc_say lb/amp.sym x2 t.sch amp [tc_file la amp] [tc_file lb amp] {give each of them a name of its own.} $block]]
  set r [tc_net amp $fmt]
  check "TC2433-F-$fmt the line in a $fmt netlist, and from Check and Save" [list [lindex $r 0] [lindex $r 2] [tc_checked $fmt]] [list 0 $l $l]
  check "TC2433-F-$fmt-2 (the netlist holds the first one's sheet and not the second's)" \
    [list [expr {$fmt eq {tedax} ? [regexp -all { 1k} $NET] : [regexp "sch_path: [tc_file la amp]" $NET]}] [regexp "[tc_file lb amp]| 2k" $NET]] [list [expr {$fmt eq {tedax} ? 3 : 1}] 0]
  tc_bench la/amp.sym {} lb/amp2.sym {} ld/amp.sym {}
  check "TC2433-F-$fmt-3 names of their own, and a copy: no line" [list [lindex [tc_net amp $fmt] 2] [tc_checked $fmt]] {{} {}}
}

# ---- N
tc_bench la/prim.sym {} lb/prim.sym {}
set l [list "Warning: Symbol lb/prim.sym: x2 on the sheet t.sch calls the subcircuit 'prim', and the netlist holds none: la/prim.sym, the first cell of that name, writes none, and the one from [tc_file lb prim] is left out. A netlist holds one subcircuit of a name: rename one of the two cells."]
check {TC2433-N1 the first cell of the name is described elsewhere (spice_primitive=true), so the second one's subcircuit is in no file: the line} \
  [list [tc_net prim] [tc_checked]] [list [list 0 {} $l] $l]
tc_bench lb/prim.sym {} la/prim.sym {} lc/prim.sym {}
check {TC2433-N2 the second one writes no subcircuit of its own (spice_primitive, default_schematic=ignore): no line} [list [tc_net prim] [tc_checked]] {{0 5k {}} {}}
tc_bench lc/prim.sym {} lb/prim.sym {}
check {TC2433-N3 default_schematic=ignore first: the second one's subcircuit is written, no line} [list [tc_net prim] [tc_checked]] {{0 5k {}} {}}

# ---- V
set VA [tc_get [file join $here fixtures veriloga_view vlib vamp veriloga vamp.va]]
tc_put $D/bin/cc "#!/bin/sh\ncp \"\$1\" \"\$3\"\n"
file attributes $D/bin/cc -permissions 0755
set ::veriloga_compiler $D/bin/cc
set VT {name=x1 gain=2 offset=0}
foreach {l more} [list la {} lb "// lb\n"] {
  tc_cell $l vamp {} {} {in out} $VT
  tc_put $D/$l/vamp/veriloga/vamp.va $VA$more
}
tc_bench la/vamp.sym {} lb/vamp.sym {}
set l [list [tc_say lb/vamp.sym x2 t.sch vamp [tc_file la vamp veriloga] [tc_file lb vamp veriloga]]]
check {TC2433-V1 two cells with a Verilog-A view: the line names the views} [list [tc_net vamp] [tc_checked]] [list [list 0 device $l] $l]
tc_put $D/lb/vamp/veriloga/vamp.va $VA
tc_bench la/vamp.sym {} lb/vamp.sym {}
check {TC2433-V2 the same view in two copies: no line} [list [tc_net vamp] [tc_checked]] {{0 device {}} {}}
tc_bench la/vamp.sym schematic=la/other.sch lb/vamp.sym {}
check {TC2433-V3 the block that is written empty beside its view has the line of issue 2431, and one line only} \
  [list [llength [lindex [tc_net vamp] 2]] [string match {*its subcircuit 'vamp' has nothing inside, and x2 of lb/vamp.sym*} [lindex [tc_net vamp] 2 0]] [llength [tc_checked]]] {1 1 1}
tc_put $D/lb/vamp/schematic/vamp.sch [tc_sch 9k]
tc_put $D/lb/vamp/veriloga/vamp.va "$VA// lb\n"
tc_bench lb/vamp.sym {} lb/vamp.sym {}
check {TC2433-V4 a schematic view and a Verilog-A view of ONE cell: no line} [list [tc_net vamp] [tc_checked]] {{0 9k {}} {}}
tc_bench la/vamp.sym {} lb/vamp.sym {}
check {TC2433-V5 a view against a schematic: the line} [tc_net vamp] [list 0 device [list [tc_say lb/vamp.sym x2 t.sch vamp [tc_file la vamp veriloga] [tc_file lb vamp]]]]

# ---- Q (a relative name is looked up from the working folder)
proc tc_quiet {name args} { tc_bench {*}$args ; check $name [list [lrange [tc_net] 1 2] [tc_checked]] {{1k {}} {}} }
set pwd0 [pwd] ; cd $D/s
foreach n [list la/amp ../la/amp/symbol/amp.sym ./../la/amp/symbol/amp.sym $D/la/amp/symbol/amp.sym] {
  tc_quiet "TC2433-Q1 one cell under two names (la/amp.sym and [string map [list $D <abs>] $n])" la/amp.sym {} $n {}
}
tc_bench la/amp.sym {} ../lb/amp/symbol/amp.sym {}
check {TC2433-Q2 (the OTHER cell by a relative path has the line)} [llength [lindex [tc_net] 2]] 1
cd $pwd0
tc_quiet {TC2433-Q3 a copy whose schematic, pins and parameters are the same: the netlist is right} la/amp.sym {} ld/amp.sym {}
# a copy as a designer makes one: its own title, notes, test commands, a spare device switched off, in another order
set mine "C {devices/title.sym} 0 500 0 0 {name=l5 author=\"another\"}\nT {a note\nof two lines} 0 0 0 0 0.4 0.4 {}\nL 4 0 0 10 10 {}\nC {devices/code_shown.sym} 0 300 0 0 {name=TEST only_toplevel=true value=\".tran 1n 1u\"}\nC {devices/res.sym} 500 0 0 0 {name=R7 value=9k spice_ignore=true}\n"
tc_cell le amp 1k
tc_put $D/le/amp/schematic/amp.sch [string map [list "G {}\n" "G {}\n$mine"] [tc_sch 1k]]
tc_quiet {TC2433-Q15 a copy that differs only in what the block does not hold (title, notes, a test bench's commands for the top sheet, a device that is switched off): the netlist is right} la/amp.sym {} le/amp.sym {}
tc_put $D/le/amp/schematic/amp.sch [tc_sch 1k "C {devices/res.sym} 500 0 0 0 {name=R7 value=9k}\n"]
tc_bench la/amp.sym {} le/amp.sym {}
check {TC2433-Q16 (one more device in the copy: the line)} [list [llength [lindex [tc_net] 2]] [llength [tc_checked]]] {1 1}
file mkdir $D/lf
if {![catch {file link -symbolic $D/lf/amp $D/la/amp}]} {
  tc_put $D/library.defs "${defs}DEFINE lf lf\n"
  tc_quiet {TC2433-Q4 one cell, the second name through a symbolic link} la/amp.sym {} lf/amp.sym {}
} else { puts "skip: TC2433-Q4 -- no symbolic link can be made here" }
tc_quiet {TC2433-Q5 the schematic itself placed as a symbol} la/amp.sym {} la/amp.sch {}
tc_quiet {TC2433-Q6 the second placement is switched off} la/amp.sym {} lb/amp.sym spice_ignore=true
tc_quiet {TC2433-Q7 the block that calls it is switched off} la/amp.sym {} la/wrap.sym spice_ignore=true
tc_quiet {TC2433-Q8 the second placement has a schematic of another name} la/amp.sym {} lb/amp.sym schematic=lb/other2.sch
tc_quiet {TC2433-Q9 the second placement has a subcircuit text of another name} la/amp.sym {} lb/amp.sym "schematic=amp_text spice_sym_def=\".subckt amp_text in out gain=1
R1 in out 2k
.ends\""
tc_quiet {TC2433-Q10 a schematic attribute that names the cell's own schematic} la/amp.sym {} la/amp.sym schematic=la/amp.sch
tc_quiet {TC2433-Q11 a placement of another cell takes that schematic too, from the same file} la/amp.sym {} la/other.sym schematic=la/amp.sch
tc_quiet {TC2433-Q12 one name on two placements of one cell} la/amp.sym {} la/amp.sym schematic=amp_b la/amp.sym {schematic=amp_b gain=3}
# generators: the arguments are in the block's name
foreach {l v} {la 1k lb 2k} { tc_put $D/$l/gen.tcl "#!/bin/sh\ncat <<'EOF'\n[tc_sch $v]EOF\n" ; file attributes $D/$l/gen.tcl -permissions 0755 }
set g [list "schematic=$D/la/gen.tcl(1)" "schematic=$D/lb/gen.tcl(1)" "schematic=$D/la/gen.tcl(2)"]
tc_bench la/amp.sym [lindex $g 0] la/other.sym [lindex $g 0] lb/amp.sym [lindex $g 2]
check {TC2433-Q17 one generator behind two cells, and another argument of it: no line} [list [lindex [tc_net] 2] [regexp -all { 1k} $NET] [tc_checked]] {{} 3 {}}
tc_bench la/amp.sym [lindex $g 0] lb/amp.sym [lindex $g 1]
check {TC2433-Q18 (two generators of one name in two places: the line)} [list [llength [lindex [tc_net] 2]] [regexp -all { 1k} $NET] [regexp -all { 2k} $NET] [llength [tc_checked]]] {1 2 0 1}
tc_bench la/amp.sym {} lb/amp.sym {}
xschem set netlist_type spice ; xschem set netlist_name t.net
catch {xschem netlist -nohier -noalert}
check {TC2433-Q13 a netlist of one level holds no subcircuit: no line} [tc_lines [xschem get infowindow_text]] {}
tc_net
tc_quiet {TC2433-Q14 nothing is remembered from one netlist to the next} la/amp.sym {} lb/amp2.sym {}
tc_bench la/amp.sym {} la/other.sym schematic=lb/amp.sch
set n0 [xschem get symbols] ; set m0 [xschem get modified] ; tc_checked
check {TC2433-S3 Check and Save leaves the sheet's symbols and its unsaved mark as they were} [list [xschem get symbols] [xschem get modified]] [list $n0 $m0]

if {$fail == 0} { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" } \
else { puts "RESULT: $fail FAILED of [expr {$fail + $npass}]" }
exit [expr {$fail != 0}]
