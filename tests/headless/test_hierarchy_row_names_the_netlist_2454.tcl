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
proc fixture {fmt} {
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
  if {[catch {
    set ::traversal(def) [netlist_text_attr]
    for {set i 0} {[xschem getprop instance $i name] ne $n} {incr i} {}
    set sch [rel_sym_path [xschem get_sch_from_sym $i]]
    set h [traversal_holds [lindex [xschem instance_definitions $::traversal(def)] $i] $i $n hrlib/$s.sym $sch [xschem get current_name]]
  } e]} { return "ERR $e" }
  return [lindex $h 4][lindex $h 5]
}
# what a row says: {source  the rest: which text is said not to be used}
proc says {fmt n s l} {
  set a $::ATTR($fmt) ; set unused {}
  if {[regexp { \((\S+) of (\S+) not used: (.*)\)$} $l all at who why]} {
    set l [string range $l 0 end-[string length $all]]
    set unused [expr {$at eq $a && $who eq $n ? {unused} : "ANOTHER: $at of $who"}]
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
    {4 the text of another instance of the same schematic name} [list x2 tf "schematic=own $p1" x1 tf schematic=own]] {
    bench $insts ; xschem load $L/tb.sch ; xschem reload_symbols ; net spice
    set b [lindex [held spice x1] 0]
    set port {} ; regexp -line "^\\.subckt $b (\\S+)" $NET -> port
    xschem load $L/tb.sch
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
set note { (spice_sym_def of x1 not used: x1 has no schematic attribute)}
open_ [list x1 tf $t1 x2 tf {}]
check {HR2454-W1 the words of the row, and no words in the row of the same block without a text} [list [read_ x1 tf] [read_ x2 tf]] [list hrlib/tf.sch$note hrlib/tf.sch]
set tip [bind [row x1 tf Entry] <Enter>]
check {HR2454-W2 the tip says that the text is not in the netlist, what is, and the cure; the other row has none} \
  [list [string match {*The text in spice_sym_def of x1 is NOT in the netlist: x1 has no schematic attribute.*The netlist holds: hrlib/tf.sch*give x1 a schematic attribute with a name that no other block has*stands in the .subckt line of the text*type it here*press Upd.*} $tip] [bind [row x2 tf Entry] <Enter>]] {1 {}}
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
}
xschem set_modify 0
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" } \
else { puts "RESULT: $fail FAILED of [expr {$fail + $npass}]" }
exit [expr {$fail != 0}]
