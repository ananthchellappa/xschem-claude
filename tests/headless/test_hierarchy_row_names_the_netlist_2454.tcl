# issue 2454: the row of a block in the Hierarchy window (`traversal`) names what the NETLIST
# holds for it, and says when a definition written as text on the instance is not used.
#
# The rows are compared with a netlist that is made: each case is a sheet; it is netlisted, the
# block that the instance's own line calls is looked up in the file, and what that block was
# written from is read there (each text carries a mark of its own, each schematic its path).
# The row of the instance must name the same source.
#   HR2454-<format>-*  the cases, in every format the program netlists in
#   HR2454-D*  a block one level down
#   HR2454-C*  `xschem instance_definitions`: it answers and leaves the sheet as it was
#   HR2454-W*  the window (display arm): the words, the tip and its cure followed, Sch, Upd
#   HR2454-V*  the Cellview window (display arm): the same comparison
#   HR2454-A*  ASE-L's name of a block's terminal current: the port of the block in the netlist
# With no display the row's words are asked of the proc that makes them (traversal_holds).
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_hierarchy_row_names_the_netlist_2454
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}
set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}
set gui [expr {[info exists ::has_x] && $::has_x}]
# (the netlister asks in a box where a text has no block of the call's name)
set ::boxes {}
if {[info procs alert_] ne {}} { rename alert_ hr_alert }
proc alert_ {args} { lappend ::boxes [lindex $args 0] ; return 1 }
if {$gui} {
  rename tk_messageBox hr_box
  proc tk_messageBox {args} { lappend ::boxes [dict get $args -message] ; return ok }
}
set D [test_scratch hrow2454]
set L $D/hrlib ; file mkdir $L
set XSCHEM_LIBRARY_PATH $XSCHEM_LIBRARY_PATH:$D
proc put {f t} { set h [open $f w] ; puts -nonewline $h $t ; close $h }
proc get {f} { if {[catch {open $f} h]} { return {} } ; set t [read $h] ; close $h ; return $t }
set H "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
array set ATTR {spice spice_sym_def spectre spectre_sym_def verilog verilog_sym_def vhdl vhdl_sym_def tedax {}}
# a definition written as text, with the mark `who`; `name` its block's name
proc text_of {fmt who {name @symname}} {
  switch -- $fmt {
    spice   { return ".subckt $name a\nRMARK_$who a 0 1k\n.ends" }
    spectre { return "subckt $name ( a )\nRMARK_$who ( a 0 ) resistor r=1k\nends" }
    verilog { return "module $name ( inout wire a );\nwire MARK_$who ;\nendmodule" }
    vhdl    { return "entity $name is\nend $name ;\narchitecture arch_$name of $name is\nsignal MARK_$who : integer ;\nbegin\nend arch_$name ;" }
  }
}
proc q {t} { return "\"[string map {\\ \\\\ \" \\\"} $t]\"" }
proc sym_file {name {extra {}} {type subcircuit}} {
  put $::L/$name.sym "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=$type\nformat=\"@name @pinlist @symname\"\nspectre_format=\"@name ( @pinlist ) @symname\"\ntedax_format=\"footprint @name @footprint\"\ntemplate=\"name=x1\"\n$extra}\nV {}\nS {}\nF {}\nE {}\nL 4 0 0 40 0 {}\nB 5 -2.5 -2.5 2.5 2.5 {name=a dir=inout}\n"
}
proc sch_file {name} { put $::L/$name.sch "${::H}C {devices/iopin.sym} 0 0 0 0 {name=p1 lab=a}\n" }
foreach s {tf alt ts tz to other} { sch_file $s }
sym_file tf
sym_file to "schematic=hrlib/other.sch\n"
sym_file tz "default_schematic=ignore\n"
# (two cells of one name in two libraries, a block that is placed on a lower sheet only, and blocks
# that the netlist of a format leaves out)
file mkdir $L/d2
sch_file d2/own ; sch_file d2/ts ; sym_file d2/ts ; sch_file foo ; sym_file foo ; sch_file ig ; sch_file pr
proc fixture {fmt} {
  sym_file ig "${fmt}_ignore=true\n" ; sym_file pr "${fmt}_primitive=true\n"
  set x {}
  foreach f {spice spectre verilog vhdl} { append x "$::ATTR($f)=[q [text_of $f sym_ts]]\n" }
  sym_file ts $x
}
# the bench: {instance symbol attributes} ...
proc bench {insts {f tb}} {
  set t $::H ; set y 0
  foreach {n s a} $insts {
    append t "C {hrlib/$s.sym} 300 $y 0 0 {name=$n $a}\nC {devices/lab_pin.sym} 300 $y 0 0 {name=l$n lab=n$n}\n" ; incr y 100
  }
  put $::L/$f.sch $t
}
# the netlist of the sheet in the window, its text
proc net {fmt} {
  set ::netlist_dir $::D ; xschem set netlist_type $fmt
  file delete $::D/hr.net ; xschem set netlist_name hr.net
  xschem netlist -noalert
  set ::NET [get $::D/hr.net]
  return $::NET
}
# WHAT THE NETLIST HOLDS for instance `n`: {called-block source}; source is `sheet <file>`,
# `instance <n>` or `symbol <s>`, `empty`, or `none` where no block of that name is there
proc held {fmt n} {
  set net $::NET
  set b {}
  switch -- $fmt {
    spice   { regexp -line "^$n \\S+ (\\S+)" $net -> b }
    spectre { regexp -line "^$n \\(\[^)]*\\) (\\S+)" $net -> b }
    verilog { regexp -line "^(\\S+)\\s*\n?$n \\(" $net -> b }
    vhdl    { regexp -line "^$n : (\\S+)" $net -> b }
  }
  if {$b eq {}} { return [list {} {no call}] }
  # the block's lines, from its header to its end, with the path that stands before the header
  lassign [dict get {spice {.subckt .ends} spectre {subckt ends} verilog {module endmodule} vhdl {entity {end arch_}}} $fmt] head end
  # (a text of Verilog or VHDL is written as it stands: its `@symname` is not worked out)
  foreach name [list $b @symname] {
  set body {} ; set path {} ; set in 0 ; set before {}
  foreach l [split $net \n] {
    if {!$in && [lindex [split $l { (}] 0] eq $head && [lindex [split $l { (}] 1] eq $name} { set in 1 ; set path $before }
    if {$in} { append body $l\n ; if {[string first $end $l] == 0} break }
    if {[regexp {sch_path: (\S+)} $l -> p]} { set before $p } elseif {[string trim $l] ne {}} { set before {} }
  }
  if {$body ne {}} break
  }
  if {$body eq {}} { return [list $b none] }
  if {[regexp {MARK_inst_(\w+)} $body -> w]} { return [list $b "instance $w"] }
  if {[regexp {MARK_sym_(\w+)} $body -> w]} { return [list $b "symbol $w"] }
  if {$path ne {}} { return [list $b "sheet [file tail $path]"] }
  return [list $b unknown]
}
# the row of instance `n` of symbol `s`, as the window writes it
proc walk {w} { set r $w ; foreach k [winfo children $w] { set r [concat $r [walk $k]] } ; return $r }
proc row {n s what} {
  foreach f [walk .trav] {
    if {[winfo class $f] ne {Frame}} continue
    set l {} ; set hit {}
    foreach k [lsort [winfo children $f]] {
      switch -- [winfo class $k] {
        Label { lappend l [string trim [$k cget -text] { *}] }
        Entry { if {$what eq {Entry}} { set hit $k } }
        Button { if {[$k cget -text] eq $what} { set hit $k } }
      }
    }
    if {$l eq [list $n hrlib/$s.sym] && $hit ne {}} { return $hit }
  }
  return {}
}
proc line {n s} {
  if {$::gui} {
    catch {destroy .trav} ; traversal
    set e [row $n $s Entry]
    return [expr {$e eq {} ? {no row} : [$e get]}]
  }
  return [asked $n $s]
}
# the row's words without a walk: of the sheet as it stands in the window
proc asked {n s} { if {[catch {asked_ $n $s} e]} { return "ERR $e" } ; return $e }
proc asked_ {n s} {
    set ::traversal(def) [netlist_text_attr]
    for {set i 0} {[xschem getprop instance $i name] ne $n} {incr i} {}
    set sch [rel_sym_path [xschem get_sch_from_sym $i]]
    set h [traversal_holds [lindex [xschem instance_definitions $::traversal(def)] $i] $i $n hrlib/$s.sym $sch [xschem get current_name]]
    return [lindex $h 4][lindex $h 5]
}
# what a row says: {source  the rest: which text is said not to be used}
proc says {fmt n s l} {
  set a $::ATTR($fmt) ; set unused {}
  if {[regexp { \(text on (\S+) not used: (.*)\)$} $l all who why]} {
    set l [string range $l 0 end-[string length $all]]
    set unused [expr {$who eq $n ? {unused} : "ANOTHER: $who"}]
  }
  if {[regexp {^(?:\S+ )?defined in (instance|symbol) (\S+)(?: of (\S+))?$} $l -> k at of]} {
    if {$at ne $a} { return [list "$k text of the attribute $at" $unused] }
    if {$of eq {}} { set of [expr {$k eq {symbol} ? $s : $n}] }
    return [list "$k [file rootname [file tail $of]]" $unused]
  }
  return [list "sheet [file tail $l]" $unused]
}

# ---- the cases: name, instances, what the netlist is known to hold (so that a case that stops being
# the case it is meant to be is seen), is the instance's text left unused
foreach fmt {spice spectre verilog vhdl} {
  fixture $fmt
  set a $ATTR($fmt)
  set own [expr {$fmt in {verilog vhdl} ? {own} : {@symname}}]
  set t1 "$a=[q [text_of $fmt inst_x1 $own]]" ; set t2 "$a=[q [text_of $fmt inst_x2 $own]]"
  foreach {c words insts n s want} [list \
    1  {no text: the schematic} [list x1 tf {}] x1 tf {{sheet tf.sch} {}} \
    2  {a text on the symbol} [list x1 ts {}] x1 ts {{symbol ts} {}} \
    3  {a text on the instance, no schematic attribute: the schematic is netlisted and the row says so} [list x1 tf $t1] x1 tf {{sheet tf.sch} unused} \
    4  {a text on the instance and a schematic attribute with a name of its own} [list x1 tf "schematic=own $t1"] x1 tf {{instance x1} {}} \
    5  {the same, and a file of that name is there} [list x1 tf "schematic=hrlib/alt.sch [string map {own alt} $t1]"] x1 tf {{instance x1} {}} \
    6  {a text on both, no schematic attribute} [list x1 ts $t1] x1 ts {{symbol ts} unused} \
    7  {a text on both and a schematic attribute} [list x1 ts "schematic=own $t1"] x1 ts {{instance x1} {}} \
    8  {a text on the symbol, a schematic attribute on the instance} [list x1 ts schematic=own] x1 ts {{symbol ts} {}} \
    9  {(the call names no block at all: a fault of its own) a text on the instance, an empty schematic attribute} [list x1 tf "schematic=\"\" $t1"] x1 tf {{no call} unused} \
    10 {a text on the instance, and its schematic attribute names the block's own schematic} [list x1 tf "schematic=hrlib/tf.sch $t1"] x1 tf {{sheet tf.sch} unused} \
    11 {two instances with one schematic name, each with a text: the first one's is written} [list x1 tf "schematic=own $t1" x2 tf "schematic=own $t2"] x2 tf {{instance x1} unused} \
    12 {the same, the second has no text} [list x1 tf "schematic=own $t1" x2 tf schematic=own] x2 tf {{instance x1} {}} \
    13 {the same, only the second has a text} [list x1 tf schematic=hrlib/alt.sch x2 tf "schematic=hrlib/alt.sch $t2"] x2 tf {{sheet alt.sch} unused} \
    14 {the schematic attribute names a block that is placed too and has a text on its symbol} [list x1 tf "schematic=hrlib/ts.sch $t1" x2 ts {}] x1 tf {{symbol ts} unused} \
    15 {a symbol that names another schematic, a text on the instance alone} [list x1 to $t1] x1 to {{sheet other.sch} unused} \
    16 {a symbol whose block is left out but for an instance with a schematic of its own: two of one name} [list x1 tz "schematic=own $t1" x2 tz "schematic=own $t2"] x2 tz {{instance x1} unused} \
    17 {a text that is empty once worked out} [list x1 tf "schematic=hrlib/alt.sch $a=\"tcleval()\""] x1 tf {{sheet alt.sch} {}} \
    18 {the name of the block itself, without its library: one block of a cell name is written} [list x1 tf "schematic=tf $a=[q [text_of $fmt inst_x1 tf]]"] x1 tf {{sheet tf.sch} unused} \
    19 {the same with the file's ending} [list x1 tf "schematic=tf.sch $a=[q [text_of $fmt inst_x1 tf]]"] x1 tf {{sheet tf.sch} unused} \
    20 {the cell name of a block that is placed too and has a text on its symbol} [list x1 tf "schematic=ts $a=[q [text_of $fmt inst_x1 ts]]" x2 ts {}] x1 tf {{symbol ts} unused} \
    21 {two names with one cell name, each with a text: the first one's is written} [list x1 tf "schematic=own $t1" x2 tf "schematic=hrlib/own $t2"] x2 tf {{instance x1} unused} \
    22 {the same, the second names a file that is there and has no text} [list x1 tf "schematic=own $t1" x2 tf schematic=hrlib/d2/own.sch] x2 tf {{instance x1} {}} \
    23 {two cells of one name in two libraries, the first with a text on its symbol} [list x1 ts {} x2 d2/ts {}] x2 d2/ts {{symbol ts} {}} \
    28 {a symbol whose block is left out, and a schematic attribute that names a block placed too} [list x1 tz "schematic=hrlib/ts.sch $t1" x2 ts {}] x1 tz {{symbol ts} unused} \
    33 {a schematic name with no file that two instances of different symbols have, the second with a text: the sheet of the first one's symbol} [list x1 foo schematic=own x2 tf "schematic=own $t2"] x2 tf {{sheet foo.sch} unused} \
    34 {a text that is empty once worked out, and one on the symbol} [list x1 ts "schematic=own $a=\"tcleval()\""] x1 ts {{symbol ts} {}} \
  ] {
    bench $insts ; xschem load $L/tb.sch ; xschem reload_symbols
    net $fmt ; set h [held $fmt $n]
    xschem load $L/tb.sch ; xschem set netlist_type $fmt
    set l [line $n $s]
    if {$c == 9 && [lindex $h 1] in {{no call} none}} { set h {{} {sheet tf.sch}} ; lset want 0 {sheet tf.sch} }
    puts "      ($fmt $c: netlist {$h} row {$l})"
    check "HR2454-$fmt-$c $words: the row names what the netlist holds" [says $fmt $n $s $l] [list [lindex $h 1] [lindex $want 1]]
    check "HR2454-$fmt-$c-n (what the netlist holds)" [lindex $h 1] [lindex $want 0]
  }
}

# ---- the symbols of lower sheets, left in memory by a walk that went down before, change no answer
bench {x5 foo {}} ch ; sym_file ch
put $D/ext.inc ".subckt pr a\n.ends\n"
proc walked {n} { # goes down into `n` and back, as the walk of the window does
  set k $::keep_symbols ; set ::keep_symbols 1
  xschem descend -inst $n ; set l [xschem get currsch] ; xschem go_back
  set ::keep_symbols $k
  return $l
}
foreach fmt {spice spectre verilog vhdl} {
  fixture $fmt ; set a $ATTR($fmt)
  set t1 "$a=[q [text_of $fmt inst_x1 [expr {$fmt in {verilog vhdl} ? {foo} : {@symname}}]]]"
  bench [list x1 tf "schematic=hrlib/foo $t1" x2 ch {}]
  xschem load $L/tb.sch ; xschem reload_symbols ; net $fmt ; set h [lindex [held $fmt x1] 1]
  xschem load $L/tb.sch ; xschem reload_symbols ; xschem set netlist_type $fmt
  set l1 [line x1 tf] ; set down [walked x2] ; set l2 [line x1 tf]
  set left [expr {[lsearch -glob [join [xschem symbols]] *foo.sym] >= 0}]
  check "HR2454-$fmt-24 a name that a block on a sheet below has too: the row is right, and right again after a walk down there" \
    [list $h [says $fmt x1 tf $l1] [says $fmt x1 tf $l2] $down $left] {{instance x1} {{instance x1} {}} {{instance x1} {}} 1 1}
  # a netlist that is told to keep the symbols has them all in its table: there the name IS taken
  set keep_symbols 1 ; net $fmt ; set h [lindex [held $fmt x1] 1]
  set l [line x1 tf] ; set keep_symbols 0
  check "HR2454-$fmt-25 the same with keep_symbols set: what the netlist made then holds" [says $fmt x1 tf $l] [list $h [expr {$h eq {instance x1} ? {} : {unused}}]]
  puts "      ($fmt 25: netlist {$h})"
  # a symbol placed once and deleted since is still in memory
  bench [list x1 tf "schematic=hrlib/foo $t1" x2 foo {}]
  xschem load $L/tb.sch ; xschem reload_symbols ; xschem set netlist_type $fmt
  xschem unselect_all ; xschem select instance x2 ; xschem delete ; xschem set_modify 0
  set l [asked x1 tf] ; net $fmt ; set h [lindex [held $fmt x1] 1]
  check "HR2454-$fmt-29 a name that a block had which was deleted from the sheet: the row names what the netlist of the sheet now holds" [list $h [says $fmt x1 tf $l]] {{instance x1} {{instance x1} {}}}
  # no block at all
  foreach {k s words more} [list 26 ig {a symbol the netlist leaves out, a text on the instance} $t1 27 pr {a primitive, a text on the instance} $t1 \
      30 pr {a primitive, a text that includes a file} "$a=\".include $D/ext.inc\"" 31 ig {a symbol the netlist leaves out, no text} {} \
      32 tz {a symbol with default_schematic=ignore, a text and no schematic attribute} $t1] {
    bench [list x1 $s $more] ; xschem load $L/tb.sch ; xschem reload_symbols ; net $fmt ; set h [lindex [held $fmt x1] 1]
    xschem load $L/tb.sch ; xschem set netlist_type $fmt ; set l [line x1 $s]
    check "HR2454-$fmt-$k $words: the netlist holds no block, and the row says that" \
      [list [expr {$h in {none {no call}}}] $l] [list 1 "hrlib/$s.sch (no block in the netlist)"]
  }
}

# a library that the netlist leaves out by its name
fixture spice
bench [list x1 tf "schematic=own spice_sym_def=[q [text_of spice inst_x1]]"] ; xschem load $L/tb.sch ; xschem reload_symbols
set keep_ $xschem_libs ; set xschem_libs {/hrlib/tf /own} ; net spice ; set h [lindex [held spice x1] 1]
set l [asked x1 tf] ; set xschem_libs $keep_
check {HR2454-L1 a library named in xschem_libs: no block, and the row says that} [list $h [string match {*(no block in the netlist)} $l]] {none 1}

# ---- a text in the attribute of another format is in no netlist of this one
foreach fmt {spice spectre verilog vhdl} {
  set x {} ; set y {}
  foreach f {spice spectre verilog vhdl} {
    if {$f eq $fmt} continue
    append x "$ATTR($f)=[q [text_of $f sym_tx]]\n" ; append y "$ATTR($f)=[q [text_of $f inst_x1]]\n"
  }
  sym_file tx $x ; sch_file tx
  bench [list x1 tx "schematic=hrlib/alt.sch $y" x2 tx {}] ; xschem load $L/tb.sch ; xschem reload_symbols
  net $fmt ; set h [list [lindex [held $fmt x1] 1] [lindex [held $fmt x2] 1]]
  xschem load $L/tb.sch ; xschem set netlist_type $fmt
  set l [list [line x1 tx] [line x2 tx]]
  puts "      ($fmt other formats' texts: netlist {$h} row {$l})"
  check "HR2454-$fmt-18 texts for the other formats only, on the symbol and on the instance: the rows name the schematics the netlist holds" \
    [list [lindex [says $fmt x1 tx [lindex $l 0]] 0] [lindex [says $fmt x2 tx [lindex $l 1]] 0] $h] [list {*}$h {{sheet alt.sch} {sheet tx.sch}}]
}
fixture spice
set a spice_sym_def
set t1 "$a=[q [text_of spice inst_x1]]" ; set t2 "$a=[q [text_of spice inst_x2]]"
# tEDAx has no such attribute
bench [list x1 ts $t1] ; xschem load $L/tb.sch ; xschem reload_symbols ; xschem set netlist_type tedax
check {HR2454-tedax-1 a tEDAx window: the row names the schematic, and no text} [line x1 ts] hrlib/ts.sch
# a text that includes a file
put $D/inc.cir [text_of spice inst_x1 tf]
foreach {k attrs want} {1 {} {0 {{sheet tf.sch} unused}} 2 schematic=own {1 {{instance x1} {}}}} {
  bench [list x1 tf "$attrs $a=\".include $D/inc.cir\""] ; xschem load $L/tb.sch ; xschem reload_symbols
  net spice ; set n [regexp -all {inc\.cir} $NET]
  check "HR2454-I$k a text on the instance that includes a file[expr {$k == 1 ? {, no schematic attribute} : { and a schematic attribute}}]: named where the netlist holds the line, and only there" \
    [list $n [says spice x1 tf [line x1 tf]]] $want
}

# ---- D: one level down
sym_file tw ; bench [list x1 tf $t1 x2 tf "schematic=own $t2" x3 tf {}] tw
bench [list x9 tw {}]
xschem load $L/tb.sch ; xschem reload_symbols ; net spice
set h {} ; foreach n {x1 x2 x3} { lappend h [lindex [held spice $n] 1] }
xschem load $L/tb.sch
if {!$gui} { xschem descend -inst x9 }
set l {} ; foreach n {x1 x2 x3} { lappend l [lindex [says spice $n tf [line $n tf]] 0] }
check {HR2454-D1 the blocks of a sheet one level down: the rows name what the netlist holds} [list $l $h] [list $h {{sheet tf.sch} {instance x2} {sheet tf.sch}}]

# ---- C: the command
bench [list x1 tf $t1 x2 tf "schematic=own $t2"] ; xschem load $L/tb.sch ; xschem reload_symbols ; xschem set netlist_type spice
proc state {} { return [list [xschem get modified] [xschem get instances] [xschem symbols] [xschem get schname] [xschem get currsch]] }
set s0 [state] ; set r [catch {xschem instance_definitions spice_sym_def} e]
check {HR2454-C1 `xschem instance_definitions`: one element for each instance, and the sheet and its symbols are as they were} \
  [list $r [lindex $e 0] [lindex $e 2] [llength $e] [expr {[state] eq $s0}]] {0 {sheet hrlib/tf.sym none {}} {instance 2 {} {}} 4 1}
check {HR2454-C2 (with no attribute named it says so)} [catch {xschem instance_definitions} e] 1
xschem netlist -keep_symbols -noalert
check {HR2454-C3 the same answer behind a netlist that keeps its symbols, as the Cellview window makes one} \
  [list [catch {xschem instance_definitions spice_sym_def} e] [lindex $e 0] [lindex $e 2]] {0 {sheet hrlib/tf.sym none {}} {instance 2 {} {}}}

# ---- A: the name of a block's terminal current in ASE-L: `x1:<port>`, a port of the block in the netlist
if {[info procs ::ase::ui::sod_term_name] eq {}} {
  puts "skip: HR2454-A -- the ASE-L window's code is not loaded here"
} else {
  set p1 "$a=\".subckt @symname zz\nRMARK_inst_x1 zz 0 1k\n.ends\""
  foreach {k insts} [list \
    {1 a text on the instance that is not in the netlist} [list x1 tf $p1] \
    {2 the same text in the netlist} [list x1 tf "schematic=own $p1"] \
    {3 a text on both, the symbol's in the netlist} [list x1 ts $p1] \
    {4 the text of another instance of the same schematic name} [list x2 tf "schematic=own $p1" x1 tf schematic=own] \
    {5 a name that a block on a sheet below has too, asked after a walk down there} [list x1 tf "schematic=hrlib/foo $p1" x2 ch {}] \
    {6 the text of a block with the same cell name} [list x2 tf "schematic=own $p1" x1 tf schematic=hrlib/d2/own.sch]] {
    bench $insts ; xschem load $L/tb.sch ; xschem reload_symbols ; net spice
    set b [lindex [held spice x1] 0]
    set port {} ; regexp -line "^\\.subckt $b (\\S+)" $NET -> port
    xschem load $L/tb.sch
    if {[string index $k 0] eq {5}} { walked x2 }
    for {set i 0} {[xschem getprop instance $i name] ne {x1}} {incr i} {}
    if {[catch {dict get [ase::ui::sod_term_name k $i 0] tokens} got]} { set got "ERR $got" }
    check "HR2454-A[lindex $k 0] the current into a block's pin is named by the port the netlist's block has: [lrange $k 1 end]" \
      [list $got] [list x1:$port]
  }
}
if {!$gui} {
  puts "skip: HR2454-W, HR2454-V -- the two windows need a display (the display arm runs them)"
} else {

# ---- W: the window
proc by_hand {s} { lappend ::boxes [list open [lindex [uplevel 1 [list subst $s]] end]] }
proc editdata {data title {wrap none} {ro 1} {reads {}}} { lappend ::boxes [list $title $data $reads] ; return $data }
proc open_ {insts} {
  catch {destroy .trav} ; catch {destroy .cv} ; xschem set_modify 0
  bench $insts ; xschem load $::L/tb.sch ; xschem reload_symbols ; xschem set netlist_type spice
  set ::boxes {} ; traversal
}
proc press {n s b} { set ::boxes {} ; set rc [catch {uplevel #0 [list [row $n $s $b] invoke]} e] ; update ; return [list [expr {$rc ? "RAISED $e" : {}}] $::boxes] }
proc type {n s t} { set e [row $n $s Entry] ; $e delete 0 end ; $e insert 0 $t }
proc read_ {n s} { return [[row $n $s Entry] get] }
set note { (text on x1 not used: no schematic attribute)}
open_ [list x1 tf $t1 x2 tf {}]
check {HR2454-W1 the words of the row, and no words in the row of the same block without a text} [list [read_ x1 tf] [read_ x2 tf]] [list hrlib/tf.sch$note hrlib/tf.sch]
set tip [bind [row x1 tf Entry] <Enter>]
check {HR2454-W2 the tip says that the text is not in the netlist, what is, and the cure; the other row has none} \
  [list [string match {*The text in spice_sym_def of x1 is NOT in the netlist: x1 has no schematic attribute.*The netlist holds: hrlib/tf.sch*give x1 a schematic attribute with a name that no other block has,*not the one of the cell tf either*and the same name in the .subckt line of the text*type it here*press Upd.*} $tip] [bind [row x2 tf Entry] <Enter>]] {1 {}}
check {HR2454-W3 Sch opens the schematic the row names, without the words behind it} [press x1 tf Sch] {{} {{open hrlib/tf.sch}}}
set was [get $L/tb.sch]
check {HR2454-W4 Upd with nothing typed changes nothing and the row stays} [list [press x1 tf Upd] [expr {[get $L/tb.sch] eq $was}] [read_ x1 tf]] [list {{} {}} 1 hrlib/tf.sch$note]
foreach {k typed} [list 5 own.sch 6 own.sch$note] {
  open_ [list x1 tf $t1 x2 tf {}]
  type x1 tf $typed ; set r [press x1 tf Upd]
  set l [read_ x1 tf] ; net spice
  check "HR2454-W$k the cure of the tip followed ([expr {$k == 5 ? {the line typed anew} : {only the name before the words changed}}]): the attribute is written, the netlist holds the text and the row says so" \
    [list $r [regexp -all -inline {schematic=[^\s\}]+} [get $L/tb.sch]] $l [lindex [held spice x1] 1]] {{{} {}} schematic=own.sch {own defined in instance spice_sym_def} {instance x1}}
}
open_ [list x1 tf $t1 x2 tf {}]
type x1 tf own.sch$note ; type x2 tf hrlib/alt.sch ; press x2 tf Upd
check {HR2454-W7 a name typed in front of the words and not applied is there after Upd of another row} [list [read_ x1 tf] [read_ x2 tf]] {own.sch hrlib/alt.sch}
open_ [list x1 tf "schematic=own $t1" x2 tf "schematic=own $t2"]
set r [press x2 tf Sch]
check {HR2454-W8 two instances of one schematic name: Sch of the second shows the text the netlist holds, the first one's, and says where that one is edited} \
  [list [lindex $r 1 0 0] [string match *MARK_inst_x1* [lindex $r 1 0 1]] [string match {*select the instance x1 and press q*change spice_sym_def there*} [lindex $r 1 0 2]]] {{Instance spice_sym_def attribute: x1} 1 1}
open_ [list x1 ts $t1]
check {HR2454-W9 a text on both: the row says both things, its Sch shows the symbol's and the tip sends to the property form} \
  [list [read_ x1 ts] [string match *MARK_sym_ts* [lindex [press x1 ts Sch] 1 0 1]] [string match {*select x1*on the sheet tb.sch, then q (Properties > Edit).*} [bind [row x1 ts Entry] <Enter>]]] \
  [list "ts defined in symbol spice_sym_def$note" 1 1]
# (the words of the row never reach the file, however the line was edited)
foreach {k words typed want row} [list \
  10 {a letter typed behind the words} hrlib/tf.sch${note}z {} hrlib/tf.sch$note \
  11 {a blank typed behind the words} "hrlib/tf.sch$note " {} hrlib/tf.sch$note \
  12 {a name typed, the last bracket of the words erased} own.sch[string range $note 0 end-1] schematic=own.sch {own defined in instance spice_sym_def} \
  13 {a name typed and a blank behind it} "own.sch $note" schematic=own.sch {own defined in instance spice_sym_def} \
  14 {a name typed, and one behind the words too} "own.sch$note alt" schematic=own.sch {own defined in instance spice_sym_def}] {
  open_ [list x1 tf $t1 x2 tf {}]
  type x1 tf $typed ; set r [press x1 tf Upd]
  check "HR2454-W$k $words, then Upd" [list $r [regexp -all -inline {schematic=(?:"[^"]*"|[^\s\}]+)} [get $L/tb.sch]] [read_ x1 tf]] [list {{} {}} $want $row]
}
foreach {k words typed} [list \
  15 {the front of the words erased} "own.schot used: no schematic attribute)" \
  16 {the opening bracket erased} "own.sch text on x1 not used: no schematic attribute)" \
  17 {the middle and the last bracket erased} "own.sch attribute"] {
  open_ [list x1 tf $t1 x2 tf {}] ; set was [get $L/tb.sch]
  type x1 tf $typed ; set r [press x1 tf Upd]
  check "HR2454-W$k $words: Upd changes nothing, says so in one line and leaves the line as typed" \
    [list [lindex $r 0] [llength [lindex $r 1]] [string match [expr {$k == 17 ? {NOT changed: the name in the line of x1 has a blank in it*} : {NOT changed: the line of x1 *write the name alone*}}] [lindex $r 1 0]] [string first \n [lindex $r 1 0]] [expr {[get $L/tb.sch] eq $was}] [read_ x1 tf]] [list {} 1 1 -1 1 $typed]
}
open_ [list {x[3:0]} tf $t1]
wm geometry .trav 1366x700 ; update
set e {} ; foreach w [walk .trav] { if {[winfo class $w] eq {Entry}} { set e $w } }
check {HR2454-W18 a bus of blocks in a window as wide as a small screen: the words are seen to their end} [list [string match {hrlib/tf.sch (text on x\[3:0\] not used: *} [$e get]] [$e xview]] {1 {0.0 1.0}}
# (a name on two sheets: what an earlier walk left in memory does not count)
bench [list x5 tf "schematic=hrlib/foo $a=[q [text_of spice inst_x5]]"] cb ; sym_file cb
foreach {k words insts} {19 {the sheet that places it comes first} {x1 ch {} x2 cb {}} 20 {the sheet with the text comes first} {x1 cb {} x2 ch {}}} {
  open_ $insts ; set l1 [read_ x5 tf] ; net spice ; set h [held spice x5]
  open_ $insts ; destroy .trav ; traversal ; set l2 [read_ x5 tf]
  puts "      (W$k: netlist {$h} row {$l1})"
  check "HR2454-W$k one name on two sheets, $words: the row is right on the first opening and on the second" [list [lindex [says spice x5 tf $l1] 0] $l2] [list [lindex $h 1] $l1]
}
# (the netlister takes level after level, the walk goes down one branch to its end)
bench {x7 ch {}} aa ; sym_file aa
foreach {k words insts} {25 {the branch with the deeper one first} {x1 aa {} x2 cb {}} 26 {the other way round} {x1 cb {} x2 aa {}}} {
  open_ $insts ; set l1 [read_ x5 tf] ; net spice ; set h [held spice x5]
  check "HR2454-W$k a name in a text on one sheet, and the same name placed a level DEEPER, $words" [list [lindex $h 1] [says spice x5 tf $l1]] {{instance x5} {{instance x5} {}}}
}
# the same one level further down: a cell placed on two sheets, the deeper one walked first
bench {x8 cb {}} bb ; sym_file bb
open_ {x1 aa {} x2 ch {} x3 bb {}} ; set l1 [read_ x5 tf] ; net spice ; set h [held spice x5]
check {HR2454-W27 a cell placed at two levels, both walked before: the higher one counts} [list [lindex $h 1] [says spice x5 tf $l1]] {{sheet foo.sch} {{sheet foo.sch} unused}}
open_ [list x1 tf $t1 x2 tf {}] ; set was [get $L/tb.sch]
type x1 tf {my amp.sch} ; set r [press x1 tf Upd]
check {HR2454-W28 a name with a blank and no file: Upd changes nothing and names the blank} \
  [list [lindex $r 0] [string match {NOT changed: the name in the line of x1 has a blank in it*} [lindex $r 1 0]] [string first {piece of the words} [lindex $r 1 0]] [expr {[get $L/tb.sch] eq $was}] [read_ x1 tf]] {{} 1 -1 1 {my amp.sch}}
# the tip of a name that is taken, and its cure followed
open_ [list x1 tf "schematic=tf $a=[q [text_of spice inst_x1 tf]]"]
check {HR2454-W21 the name of the cell itself in the attribute: the row and its tip say so} \
  [list [read_ x1 tf] [string match {*its schematic attribute names the block of hrlib/tf.sym.*not the one of the cell tf either*} [bind [row x1 tf Entry] <Enter>]]] {{hrlib/tf.sch (text on x1 not used: same name as hrlib/tf.sym)} 1}
open_ [list x1 ig $t1 x2 tz $t1]
set r {} ; foreach n {x1 x2} s {ig tz} { lappend r [bind [row $n $s Entry] <Enter>] }
check {HR2454-W22 the tips of two blocks that the netlist holds not at all: why, and for the second the cure} \
  [list [string match {*holds no block of x1*ig.sym is left out*spice_ignore*} [lindex $r 0]] [string match {*holds no block of x2*tz.sym says default_schematic=ignore*with a schematic attribute*} [lindex $r 1]]] {1 1}
set r [press x1 ig Sch] ; set was [get $L/tb.sch] ; type x1 ig "hrlib/ig.sch (no block in the netlist)z" ; press x1 ig Upd
check {HR2454-W23 and Sch opens the schematic, Upd writes none of the words} [list $r [expr {[get $L/tb.sch] eq $was}]] {{{} {{open hrlib/ig.sch}}} 1}
open_ [list x1 tf "schematic=tf $a=[q [text_of spice inst_x1 tf]]"] ; set was [get $L/tb.sch]
type x1 tf "[read_ x1 tf]z" ; press x1 tf Upd
check {HR2454-W24 a row that names another file than the attribute does, a letter typed behind its words: Upd writes nothing} [expr {[get $L/tb.sch] eq $was}] 1
destroy .trav

# ---- V: the Cellview window reads the symbols of a netlist
proc cvline {sym} {
  foreach r $::cellview_rows { if {[lindex $r 1] eq $sym} { return [[lindex $r 0] get] } }
  return {no row}
}
foreach {k fmt words insts sym} [list \
  1 spice   {a text on the symbol} {x1 ts {}} hrlib/ts.sym \
  2 spice   {a text on the instance and a schematic attribute} [list x1 tf "schematic=own $t1"] own.sym \
  3 spice   {a text on the symbol, a schematic attribute on the instance} {x1 ts schematic=own} own.sym \
  4 spice   {a text on the instance alone} [list x1 tf $t1] hrlib/tf.sym \
  5 spectre {a SPICE text in a Spectre window} {x1 tz2 {}} hrlib/tz2.sym \
  6 spectre {a Spectre text in a Spectre window} {x1 ts {}} hrlib/ts.sym] {
  sym_file tz2 "$a=[q [text_of spice sym_tz2]]\n" ; sch_file tz2 ; fixture $fmt
  bench $insts ; xschem load $L/tb.sch ; xschem reload_symbols ; net $fmt ; set h [lindex [held $fmt x1] 1]
  xschem load $L/tb.sch ; xschem set netlist_type $fmt
  set ::netlist_dir $D ; cellview derived_symbols
  check "HR2454-V$k the Cellview window, $words: the row names what the netlist holds" \
    [lindex [says $fmt x1 [lindex $insts 1] [cvline $sym]] 0] $h
  if {$k == 3} {
    set ::boxes {} ; cellview_edit_item own.sym [lindex [lsearch -inline -exact -index 1 $::cellview_rows own.sym] 0]
    check {HR2454-V3b its Sch opens that text for editing, as the symbol's own row does} [lrange [lindex $::boxes 0] 0 0] {{Symbol spice_sym_def attribute: hrlib/ts.sym}}
    check {HR2454-V3c (not for reading only)} [lindex $::boxes 0 2] {}
  }
  if {$k == 1} {
    xschem set netlist_type tedax ; set ::boxes {} ; cellview_edit_item $sym [lindex $::cellview_rows 0 0]
    check {HR2454-V1b another netlist format chosen while the window stands: Sch shows the text its row names} [lindex $::boxes 0 0] {Symbol spice_sym_def attribute: hrlib/ts.sym}
    set netlist_type tedax ; xschem set netlist_type tedax ; cellview_update derived_symbols
    check {HR2454-V1c Update makes the row of the format in use} [cvline $sym] hrlib/ts.sch
  }
  destroy .cv
}
# (one block of a cell name is written: the rows of the others name that one)
sym_file own ; sch_file own
foreach {k words insts sym want sch} [list \
  7 {the block's own name in the schematic attribute, and a text} [list x1 tf "schematic=tf $a=[q [text_of spice inst_x1 tf]]"] tf.sym hrlib/tf.sch {open hrlib/tf.sch} \
  8 {two names with one cell name, each with a text} [list x1 tf "schematic=own $t1" x2 tf "schematic=hrlib/d2/own $t2"] hrlib/d2/own.sym {defined in instance spice_sym_def of own.sym} {Symbol spice_sym_def attribute: own.sym} \
  9 {a name with the cell name of a block that is placed too} [list x1 tf "schematic=ts $a=[q [text_of spice inst_x1 ts]]" x2 ts {}] ts.sym {defined in symbol spice_sym_def of hrlib/ts.sym} {Symbol spice_sym_def attribute: hrlib/ts.sym}] {
  bench $insts ; xschem load $L/tb.sch ; xschem reload_symbols ; xschem set netlist_type spice ; set ::netlist_dir $D
  cellview derived_symbols
  set l [cvline $sym] ; set ::boxes {}
  if {$l ne {no row}} { cellview_edit_item $sym [lindex [lsearch -inline -exact -index 1 $::cellview_rows $sym] 0] }
  set b [lindex $::boxes 0] ; if {[lindex $b 0] ne {open}} { set b [lindex $b 0] }
  check "HR2454-V$k the Cellview window, $words: the row and its Sch show the block that is written" [list $l $b] [list $want $sch]
  destroy .cv
}
}
xschem set_modify 0
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" } \
else { puts "RESULT: $fail FAILED of [expr {$fail + $npass}]" }
exit [expr {$fail != 0}]
