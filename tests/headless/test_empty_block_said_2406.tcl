# issue 2406: a subcircuit symbol with nothing behind it is said (block_schematic_missing(),
# netlist_empty_block_say() and erc_empty_blocks() in src/spice_netlist.c; the five block writers
# call the second right before they load the block's schematic; `xschem check_schematic`
# calls the third).
#
# A symbol of type subcircuit whose schematic is not there was written as its header and
# its end with nothing between them, in all five formats, and nothing was said.
#   E2406-W*  the line: ONE for a symbol, whatever the number of its placements; it names
#             the symbol, the file looked for and what a designer can do, in each format
#   E2406-K*  the netlists are byte for byte what the code before wrote, and the netlister
#             answers what it answered
#   E2406-H*  a symbol met only below the sheet, through a cell used twice: one line
#   E2406-C*  Check and Save: a warning row with the same line; its click selects every
#             placement of that symbol and no other
#   E2406-N*  nothing is said where nothing is lacking: a cell that has a schematic, a
#             symbol whose block is left out on purpose (the cure the line names)
#   E2406-V*  a cell whose only other view is Verilog-A: said where that view is not used
#             (the four other formats, a netlist for LVS), not in a SPICE netlist
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_empty_block_said_2406
#
# The golden netlists were written by the code before this issue: E2406_GOLD_OUT=<folder>
# makes this suite write the netlists and the answers of the build under test there and
# compare nothing.
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}

set fail 0 ; set npass 0 ; set nskip 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}
# a call of a proc that the code before does not have answers {ERR <message>}
proc safe {args} { if {[catch {uplevel 1 $args} r]} { return [list ERR $r] } ; return $r }
proc put {f text} { file mkdir [file dirname $f] ; set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { if {[catch {set fd [open $f] ; set t [read $fd] ; close $fd}]} { return {} } ; return $t }
proc tree_of {dir} {
  set r {}
  foreach f [glob -nocomplain -directory $dir *] {
    if {[file isdirectory $f]} { set r [concat $r [tree_of $f]] } else { lappend r $f }
  }
  return [lsort $r]
}

set D [test_scratch emptyblock2406]
set F [file normalize [file join [file dirname [info script]] fixtures empty_block]]
set V [file normalize [file join [file dirname [info script]] fixtures veriloga_view]]
set GOLD [file join $F gold]
set gold_out {}
if {[info exists ::env(E2406_GOLD_OUT)] && $::env(E2406_GOLD_OUT) ne {}} { set gold_out $::env(E2406_GOLD_OUT) }
set tree_before [concat [tree_of $F] [tree_of $V]]

file mkdir $D/var   ;# a folder of the search path is one that is there when the path is set
set XSCHEM_LIBRARY_PATH $XSCHEM_LIBRARY_PATH:$F:$D/var
set XSCHEM_LIBRARY_DEFS $V/library.defs
# no compiler is started by this suite: where a SPICE netlist takes a cell's Verilog-A view
# (issue 2405) the view is refused for a compiler that is not there, which is all row V3 needs
set ::veriloga_compiler no_such_compiler_2406

set FMTS {spice spectre verilog vhdl tedax}
array set BLOCK {spice subcircuit spectre subckt verilog module vhdl entity tedax block}
array set ATTR {spice spice_primitive=true spectre spectre_primitive=true verilog verilog_primitive=true
                vhdl vhdl_primitive=true tedax default_schematic=ignore}
array set DEF {spice spice_sym_def spectre spectre_sym_def verilog verilog_sym_def vhdl vhdl_sym_def tedax {}}
# the line, as the netlister of format $fmt says it
proc sentence {sym file fmt {view {}} {lvs 0}} {
  global BLOCK ATTR DEF
  set s "Warning: Symbol $sym: its schematic is not there ($file)"
  if {$view ne {}} {
    if {$fmt eq {spice}} { append s " and a netlist for LVS does not use the cell's Verilog-A view ($view)" } \
    else { append s " and only a SPICE netlist uses the cell's Verilog-A view ($view)" }
  }
  append s ": the netlist holds its $BLOCK($fmt) with nothing inside. Draw the schematic of the cell, or"
  if {$fmt eq {spice} && $view eq {} && !$lvs} { append s " give the cell a Verilog-A view, or" }
  if {$DEF($fmt) ne {}} { append s " write the $BLOCK($fmt) into $DEF($fmt) on the symbol, or" }
  append s " set $ATTR($fmt) on the symbol if the cell is described in a file that the netlist includes (no $BLOCK($fmt) is written then[expr {$DEF($fmt) eq {} ? {, in any format} : {}}])."
  return $s
}

# the netlist of a sheet: {text answer messages}; text with the tree's and the suite's own
# folders written as <F>, <V> and <D>, so that two copies of the tree write the same bytes
proc plain {t} { return [string map [list $::F <F> $::V <V> $::D <D>] $t] }
proc netlist_of {sch type {args {}}} {
  global D
  set dir $D/net
  set name [file rootname [file tail $sch]]_$type.net
  file mkdir $dir
  if {[catch {xschem load $sch} e]} { return [list {} "LOAD: $e" {}] }
  set ::netlist_dir $dir
  xschem set netlist_type $type
  xschem set netlist_name $name
  catch {file delete $dir/$name}
  set msg [safe xschem netlist -noalert -messages {*}$args]
  xschem set netlist_name $name   ;# (a netlist takes the name off again)
  set ans [safe xschem netlist -noalert {*}$args]
  set t [get $dir/$name]
  return [list $t $ans $msg]
}
# the lines about a symbol with nothing behind it: of a text, and of Check and Save's own ask
proc said {text {sym *}} { return [lsearch -all -inline -glob [split $text \n] "Warning: Symbol $sym: its schematic is not there*"] }
proc checked {sch type {sym *}} {
  xschem load $sch
  xschem set netlist_type $type
  return [said [xschem check_schematic] $sym]
}

set TB $F/tb_nobody.sch
set NOSCH $F/nobody.sch

# ================================================================================ the golden files
set nets {} ; set answers {}
foreach f $FMTS {
  set r [netlist_of $TB $f]
  dict set nets $f $r
  lappend answers [lindex $r 1]
}
set router [netlist_of $F/tb_outer.sch spice]
xschem set netlist_type spice
if {$gold_out ne {}} {
  foreach f $FMTS { put $gold_out/tb_nobody_$f.net [plain [lindex [dict get $nets $f] 0]] }
  put $gold_out/tb_outer_spice.net [plain [lindex $router 0]]
  put $gold_out/answers.txt "$answers\n"
  puts "E2406: the golden files of this build are in $gold_out"
  exit 0
}

# ================================================================================ W: the line
check {E2406-W1 a SPICE netlist: ONE line for the symbol that is placed twice; it names the symbol, the file looked for and four things to do} \
  [said [lindex [dict get $nets spice] 2]] \
  [list "Warning: Symbol nobody.sym: its schematic is not there ($NOSCH): the netlist holds its subcircuit with nothing inside. Draw the schematic of the cell, or give the cell a Verilog-A view, or write the subcircuit into spice_sym_def on the symbol, or set spice_primitive=true on the symbol if the cell is described in a file that the netlist includes (no subcircuit is written then)."]
check {E2406-W8 a tEDAx netlist: the attribute it names takes the block out of every format, and the line says so; no attribute of a definition is offered, there is none} \
  [said [lindex [dict get $nets tedax] 2]] \
  [list "Warning: Symbol nobody.sym: its schematic is not there ($NOSCH): the netlist holds its block with nothing inside. Draw the schematic of the cell, or set default_schematic=ignore on the symbol if the cell is described in a file that the netlist includes (no block is written then, in any format)."]
set k 1
foreach f {spectre verilog vhdl tedax} {
  check "E2406-W[incr k] a $f netlist: one line, with that format's word for the block and its own attribute" \
    [said [lindex [dict get $nets $f] 2]] [list [sentence nobody.sym $NOSCH $f]]
}
xschem load $TB
xschem set netlist_type spice
xschem netlist -noalert
check {E2406-W6 the line is in the text of the ERC window after a netlist asked with -noalert} \
  [said [xschem get infowindow_text]] [list [sentence nobody.sym $NOSCH spice]]
set ::lvs_netlist 1
set r [netlist_of $TB spice]
set ::lvs_netlist 0
check {E2406-W7 a netlist for LVS: the line does not offer a Verilog-A view, which such a netlist does not use} \
  [said [lindex $r 2]] [list [sentence nobody.sym $NOSCH spice {} 1]]
set ::flat_netlist 1
set r [netlist_of $TB spice]
set ::flat_netlist 0
check {E2406-W9 a flat netlist: the line does not offer a Verilog-A view, which a flat netlist refuses for a cell that netlists from one} \
  [said [lindex $r 2]] [list [sentence nobody.sym $NOSCH spice {} 1]]

# ================================================================================ K: what does not move
set k 0
foreach f $FMTS {
  set t [plain [lindex [dict get $nets $f] 0]]
  check "E2406-K[incr k] the $f netlist is byte for byte what the code before wrote ([string length $t] bytes)" \
    [expr {$t ne {} && $t eq [get $GOLD/tb_nobody_$f.net]}] 1
}
check {E2406-K6 the netlister answers what the code before answered, in the five formats} \
  $answers [string trim [get $GOLD/answers.txt]]
check {E2406-K7 the empty block is still in the SPICE netlist: its .subckt line, then .ends} \
  [regexp {\n\.subckt nobody a b *\n\.ends\n} [lindex [dict get $nets spice] 0]] 1

# ================================================================================ H: below the sheet
check {E2406-H1 the symbol is met only one level down, through a cell used twice: ONE line} \
  [said [lindex $router 2]] [list [sentence nobody.sym $NOSCH spice]]
check {E2406-H2 and that netlist is byte for byte what the code before wrote} \
  [expr {[plain [lindex $router 0]] eq [get $GOLD/tb_outer_spice.net]}] 1
check {E2406-H3 a netlist of one level writes no block: nothing is said} \
  [said [lindex [netlist_of $TB spice -nohier] 2]] {}
check {E2406-H4 Check and Save sees the sheet it is on: nothing at the bench, the line on the cell that holds the symbol} \
  [list [checked $F/tb_outer.sch spice] [checked $F/outer.sch spice]] [list {} [list [sentence nobody.sym $NOSCH spice]]]

# ================================================================================ C: Check and Save
set same {}
foreach f $FMTS { lappend same [expr {[checked $TB $f] eq [list [sentence nobody.sym $NOSCH $f]]}] }
check {E2406-C1 `xschem check_schematic` says the netlister's own line, in each of the five formats} $same {1 1 1 1 1}
xschem load $TB
xschem set netlist_type spice
xschem unselect_all
set rows {}
set mine {}
foreach d [safe chksave::run] {
  if {[catch {dict get $d text} t] || ![string match {Symbol nobody.sym: its schematic is not there*} $t]} continue
  lappend rows [list [dict get $d sev] [expr {"Warning: $t" eq [sentence nobody.sym $NOSCH spice]}] \
                  [expr {[dict exists $d sym] ? [dict get $d sym] : {-}}] [dict exists $d inst] \
                  [lmap i [chksave::numbers $d] {xschem getprop instance $i name}]]
  set mine $d
}
check {E2406-C2 Check and Save shows ONE warning row with the line; it stands for the two placements of that symbol, and reads no name out of the sentence} \
  $rows {{warning 1 nobody.sym 0 {x1 x2}}}
if {$mine ne {}} { catch {chksave::show $mine} }
check {E2406-C3 a click on the row selects the two placements of the symbol and not the cell beside them} \
  [lsort [list {*}[xschem selected_set]]] {x1 x2}
xschem unselect_all

# ================================================================================ N: nothing lacking
set none {}
foreach f $FMTS {
  lappend none [llength [said [lindex [dict get $nets $f] 2] filled.sym]] [llength [checked $TB $f filled.sym]]
}
check {E2406-N1 a cell that has a schematic is not named, by the netlister or by Check and Save, in any format} \
  $none {0 0 0 0 0 0 0 0 0 0}
# the cure the line names, followed: a copy of the symbol with the attribute, a bench of it
proc variant {name attrs} {
  global D F
  put $D/var/$name.sym [string map [list "template=\"name=x1\"\n" "template=\"name=x1\"\n$attrs\n"] [get $F/nobody.sym]]
  put $D/var/tb_$name.sch [string map [list nobody.sym $name.sym filled.sym $name.sym] [get $F/tb_nobody.sch]]
  return $D/var/tb_$name.sch
}
set tb [variant described "spice_primitive=true\nspectre_primitive=true\nverilog_primitive=true\nvhdl_primitive=true"]
set got {}
foreach f {spice spectre verilog vhdl} {
  set r [netlist_of $tb $f]
  lappend got [llength [said [lindex $r 2]]] [llength [checked $tb $f]] \
    [regexp -nocase {(subckt|module|entity) +described\M} [lindex $r 0]]
}
check {E2406-N2 the cure followed (<format>_primitive=true on the symbol): no line from the netlister or from Check and Save, and no block in the netlist} \
  $got {0 0 0 0 0 0 0 0 0 0 0 0}
set tb [variant unused "default_schematic=ignore"]
set got {}
foreach f $FMTS {
  set r [netlist_of $tb $f]
  lappend got [llength [said [lindex $r 2]]] [llength [checked $tb $f]]
}
check {E2406-N3 default_schematic=ignore on the symbol: no block is written in any format, and nothing is said} \
  $got {0 0 0 0 0 0 0 0 0 0}
set tb [variant written "spice_sym_def=\".subckt written a b\nR1 a b 1k\n.ends\""]
set r [netlist_of $tb spice]
check {E2406-N4 a symbol that carries its own definition (spice_sym_def): the definition is in the netlist and nothing is said} \
  [list [llength [said [lindex $r 2]]] [llength [checked $tb spice]] [regexp {\nR1 a b 1k\n} [lindex $r 0]]] {0 0 1}

# two symbols of ONE cell name (two folders): one block in the netlist, one line, one row
put $D/var/one/twin.sym [get $F/nobody.sym]
put $D/var/two/twin.sym [get $F/nobody.sym]
set t [get $F/tb_nobody.sch]
set t [string map [list "C {nobody.sym} 200 -100" "C {one/twin.sym} 200 -100" "C {nobody.sym} 200 0" "C {two/twin.sym} 200 0"] $t]
put $D/var/tb_twin.sch $t
set got {}
foreach f $FMTS {
  set r [netlist_of $D/var/tb_twin.sch $f]
  lappend got [llength [said [lindex $r 2]]] [llength [checked $D/var/tb_twin.sch $f]]
}
check {E2406-N5 two symbols of one cell name on a sheet: the netlister writes one block and says one line, and Check and Save says one, in each format} \
  $got {1 1 1 1 1 1 1 1 1 1}
# a symbol made by a generator has no schematic file and lacks nothing
set gen [file normalize [file join [file dirname [info script]] .. .. xschem_library generators test_symbolgen.sch]]
set got {}
foreach f {spice spectre} {
  set r [netlist_of $gen $f]
  lappend got [llength [said [lindex $r 2]]] [llength [checked $gen $f]]
}
check {E2406-N6 the tree's sheet of generated symbols: no line from the netlister or from Check and Save (a generated symbol has no schematic to lack)} \
  [list [file isfile $gen] $got] {1 {0 0 0 0}}

# ================================================================================ V: a Verilog-A view
set VTB $V/vlib/tb_vamp/schematic/tb_vamp.sch
set VSYM vlib/vamp.sym
set VSCH $V/vlib/vamp/symbol/vamp.sch
set VVA $V/vlib/vamp/veriloga/vamp.va
set got {} ; set want {}
foreach f {spectre verilog vhdl tedax} {
  lappend got [said [lindex [netlist_of $VTB $f] 2]]
  lappend want [list [sentence $VSYM $VSCH $f $VVA]]
}
check {E2406-V1 a cell with a Verilog-A view and no schematic, in the four formats that do not use the view: one line that says so and names the view} \
  $got $want
set ::lvs_netlist 1
set r [netlist_of $VTB spice]
set ::lvs_netlist 0
check {E2406-V2 the same cell in a SPICE netlist for LVS: one line that says such a netlist does not use the view} \
  [said [lindex $r 2]] [list [sentence $VSYM $VSCH spice $VVA]]
set r [netlist_of $VTB spice]
check {E2406-V3 the same cell in a SPICE netlist: the view is its body (issue 2405), or is refused in a line of its own: this line is not said} \
  [list [llength [said [lindex $r 2]]] [llength [lsearch -all -glob [split [lindex $r 2] \n] "Error: Symbol $VSYM: cell 'vamp' has no schematic and a Verilog-A view*"]]] {0 1}
check {E2406-V4 Check and Save on that bench: nothing for a SPICE netlist, the line for a Verilog netlist} \
  [list [checked $VTB spice] [checked $VTB verilog]] [list {} [list [sentence $VSYM $VSCH verilog $VVA]]]
xschem set netlist_type spice

check {E2406-G1 the fixture folders of the tree hold what they held} \
  [expr {[concat [tree_of $F] [tree_of $V]] eq $tree_before}] 1

set floor 34
if {$npass + $fail < $floor} {
  puts "FAIL: E2406-FLOOR ran [expr {$npass + $fail}] checks, below the floor of $floor : FAIL"
  incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks, $nskip skipped)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
