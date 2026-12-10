# Issue 2149: THE LAST TOKEN OF A FORMAT WRAPPED AS tcleval(...) IS PARTED FROM THE WRAPPER'S
# CLOSING PARENTHESIS WHERE THE LINE IS WRITTEN.
#
# The element printers replace a format's tokens first, wrapper included, and hand the line to
# Tcl afterwards. A token ended at a blank, so in `tcleval(@name @pinlist @value)` the last
# token was read as `@value)`: no such attribute, nothing written, nothing said. A source of
# the designer's own came out `V1 A 0` (the simulator runs it as 0 V and ends well); a block
# whose format closes right after `@symname` came out without its name. The printers now part
# a plain last token from the wrapper's parenthesis (format_part_wrapper(), src/token.c), and
# the line is the one the same format gives with a blank before the parenthesis.
#
# The rows read the netlist's file. Scratch symbols and sheets only; nothing of the tree is
# saved. Registered in hcases (no display) AND dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_netlist_last_token_wrapper_2149
source [file join [file dirname [info script]] scratch.tcl]

set no_recent_files 1
set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {args} { if {[catch {uplevel 1 $args} r]} { return "ERR:$r" } ; return $r }
proc ::bgerror {msg} { puts "BGERROR: $msg"; incr ::fail }

if {[catch {

set tmp  [test_scratch lasttok2149]
set sdir [file join $tmp syms]
file mkdir $sdir
## the scratch symbols' folder goes first on the search list (the devices are on it already)
set ::pathlist [linsert $::pathlist 0 $sdir]

proc lt_slurp {p} { set f [open $p r] ; fconfigure $f -encoding iso8859-1 ; set d [read $f] ; close $f ; return $d }
proc lt_put {f body} { set fp [open $f w] ; puts $fp $body ; close $fp ; return $f }
set HDR "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {%s}\nV {}\nS {}\nE {}"
set BODY "L 4 0 -30 0 30 {}\nB 5 -2.5 -32.5 2.5 -27.5 {name=p dir=inout}\nB 5 -2.5 27.5 2.5 32.5 {name=m dir=inout}"
## a two-pin symbol; `attrs` is a list of attribute name and text, the text as it stands in the
## symbol's file between the double quotes
proc lt_sym {name type attrs templ} {
    global sdir HDR BODY
    set k "type=$type\n"
    foreach {a v} $attrs { append k "$a=\"$v\"\n" }
    append k "template=\"$templ\"\n"
    lt_put [file join $sdir $name.sym] "[format $HDR $k]\n$BODY"
}
## a sheet of two-pin devices, each between the nets A (pin p) and 0 (pin m);
## `insts` is a list of symbol and instance attributes
proc lt_sheet {name insts} {
    global tmp HDR
    set t [format $HDR {}] ; set x 0 ; set n 0
    foreach {sym at} $insts {
        append t "\nC {$sym} $x 0 0 0 {$at}"
        append t "\nC {lab_pin.sym} $x -30 0 0 {name=la[incr n] lab=A}"
        append t "\nC {lab_pin.sym} $x 30 0 0 {name=lb$n lab=0}"
        incr x 200
    }
    return [lt_put [file join $tmp $name.sch] $t]
}
## one netlist of the sheet in the window; answers its text (args: flags of `xschem netlist`)
set nl_n 0
proc lt_netlist {{type spice} args} {
    global tmp nl_n
    set ::netlist_dir [file join $tmp nl]
    file mkdir $::netlist_dir
    set name nl[incr nl_n].$type
    pcall xschem set netlist_type $type
    pcall xschem set netlist_name $name
    pcall xschem netlist {*}$args
    update idletasks
    set f [file join $::netlist_dir $name]
    if {![file exists $f]} { return "NO NETLIST $name" }
    return [lt_slurp $f]
}
## the sentences of the session so far: the netlist's own (::netlist_unworked(count)) and the
## ones about a text that cannot be worked out (::text_unworked(count))
proc lt_said {} {
    set n 0
    foreach v {netlist_unworked(count) text_unworked(count)} { if {[info exists ::$v]} { incr n [set ::$v] } }
    return $n
}
## the netlist's line (or lines) that start with `word`, each trimmed and with every run of
## blanks made one
proc lt_line {nl word} {
    set o {}
    foreach l [split $nl \n] {
        if {[string first $word [string trimleft $l]] == 0} { lappend o [regsub -all {\s+} [string trim $l] { }] }
    }
    return [join $o { | }]
}

# ---------------------------------------------------------------------------
# the symbols: sources of the designer's own that differ in `format` only
# ---------------------------------------------------------------------------
foreach {name fmt} [list \
    lt_plain  {@name @pinlist @value} \
    lt_close  {tcleval(@name @pinlist @value)} \
    lt_blank  {tcleval(@name @pinlist @value )} \
    lt_after  {tcleval(@name @pinlist @value) } \
    lt_nl     "tcleval(@name @pinlist @value)\n" \
    lt_two    "tcleval(@name @pinlist\n+ @value)" \
    lt_pct    {tcleval(@name @pinlist %value)} \
    lt_pin    {tcleval(@name @@p @@m)} \
    lt_plist  {tcleval(@name @value @pinlist)} \
    lt_num    {tcleval(@name @value @#0 @#1)} \
    lt_dbl    {tcleval(@name @pinlist @value))} \
    lt_par    {tcleval(@name @pinlist @par(x))} \
    lt_esc    {tcleval(@name @pinlist @value\\\\)} \
    lt_cmd    {tcleval(@name @pinlist [string trim (@value) ()] )} \
    lt_semi   {tcleval(@name @pinlist @value;)} \
    lt_now    {@name @pinlist (@value)} \
    lt_pno    {tcleval(@name @pinlist %nosuch)} \
    lt_no     {tcleval(@name @pinlist @nosuch)} \
    lt_mid    {tcleval(@name @pinlist @value) m=1} \
    lt_nest   {tcleval(@name @pinlist [expr (@value)])} \
] {
    lt_sym $name voltage_source [list format $fmt] {name=V1 value=1}
}
lt_sym lt_iclose current_source [list format {tcleval(@name @pinlist @value)}] {name=I1 value=1m}
lt_sym lt_sclose voltage_source [list format {@name @pinlist @value} spectre_format {tcleval(@name ( @pinlist ) vsource dc=@value)}] {name=V1 value=1}
lt_sym lt_sblank voltage_source [list format {@name @pinlist @value} spectre_format {tcleval(@name ( @pinlist ) vsource dc=@value )}] {name=V1 value=1}
lt_sym lt_pclose delay [list verilog_format {tcleval(assign #@delay @@p = @@m)} vhdl_format {tcleval(@@p <= transport @@m after 1 ns * @delay)}] {name=V1 delay=1}
lt_sym lt_pblank delay [list verilog_format {tcleval(assign #@delay @@p = @@m )} vhdl_format {tcleval(@@p <= transport @@m after 1 ns * @delay )}] {name=V1 delay=1}

# ---------------------------------------------------------------------------
# LT1: the card's first case: a source of the designer's own, value=1, whose format closes
# right after @value. LT2: nothing changes with a blank before the parenthesis or without
# the wrapper. LT3: nothing is said, and no comment stands in the file.
# ---------------------------------------------------------------------------
pcall xschem load [lt_sheet a [list \
    lt_close.sym {name=V1 value=1} lt_blank.sym {name=V2 value=1} lt_plain.sym {name=V3 value=1} \
    lt_after.sym {name=V4 value=1} lt_nl.sym {name=V5 value=1} lt_two.sym {name=V6 value=1} \
    lt_pct.sym {name=V7 value=1} lt_pin.sym {name=V8 value=1} lt_plist.sym {name=V9 value=1} \
    lt_num.sym {name=V10 value=1} lt_close.sym {name=V11 value="sin(0 1 1k)"} \
    lt_blank.sym {name=V12 value="sin(0 1 1k)"} lt_iclose.sym {name=I1 value=1m}]]
set said0 [lt_said]
set nl [lt_netlist]
check "LT1 a source of the designer's own (value=1) whose format is tcleval(@name @pinlist @value): its SPICE line holds the value" \
    [lt_line $nl {V1 }] {V1 A 0 1}
check "LT2 the same source with a blank before the closing parenthesis, and without the wrapper: the lines they gave before" \
    [list [lt_line $nl {V2 }] [lt_line $nl {V3 }]] [list {V2 A 0 1} {V3 A 0 1}]
check "LT3 nothing is said at that netlist: no sentence of the netlist or of a text, and the file holds no comment of a line that could not be worked out" \
    [list [expr {[lt_said] - $said0}] [regexp -all {NOT IN THIS NETLIST} $nl]] [list 0 0]

# ---------------------------------------------------------------------------
# LT4: blanks or a newline after the parenthesis, a format on two lines. LT5: the last token is
# a pin, the pin list, a pin by number, or written with %. LT6: a value with parentheses of
# its own. LT7: a current source.
# ---------------------------------------------------------------------------
check "LT4 a blank or a newline after the closing parenthesis, and a format on two lines: the value is on the line" \
    [list [lt_line $nl {V4 }] [lt_line $nl {V5 }] [lt_line $nl {V6 }]] [list {V4 A 0 1} {V5 A 0 1} {V6 A 0 1}]
check "LT5 the last token is a pin (@@m), the pin list, a pin by number (@#1), or written %value: each is on the line" \
    [list [lt_line $nl {V7 }] [lt_line $nl {V8 }] [lt_line $nl {V9 }] [lt_line $nl {V10 }]] \
    [list {V7 A 0 1} {V8 A 0} {V9 1 A 0} {V10 1 A 0}]
check "LT6 a value that holds parentheses of its own (sin(0 1 1k)) is written whole, as with the blank before the wrapper's parenthesis" \
    [list [lt_line $nl {V11 }] [lt_line $nl {V12 }]] [list {V11 A 0 sin(0 1 1k)} {V12 A 0 sin(0 1 1k)}]
check "LT7 a current source of the designer's own (value=1m) with the same format: its line holds the value" \
    [lt_line $nl {I1 }] {I1 A 0 1m}

# ---------------------------------------------------------------------------
# LT8: the card's second case: a block whose format closes right after @symname
# ---------------------------------------------------------------------------
lt_sym ltblk subcircuit [list format {tcleval(@name @pinlist @symname)}] {name=x1}
lt_put [file join $sdir ltblk.sch] "[format $HDR {}]\nC {iopin.sym} -200 0 0 0 {name=p1 lab=p}\nC {iopin.sym} -200 40 0 0 {name=p2 lab=m}\nC {res.sym} 0 0 0 0 {name=R1 value=1k m=1}\nC {lab_pin.sym} 0 -30 0 0 {name=l1 lab=p}\nC {lab_pin.sym} 0 30 0 0 {name=l2 lab=m}"
pcall xschem load [lt_sheet b [list ltblk.sym {name=x1} lt_plain.sym {name=V1 value=1}]]
set nl [lt_netlist]
check "LT8 a block whose format is tcleval(@name @pinlist @symname): the instance line ends with the block's name, and the block's definition is in the netlist" \
    [list [lt_line $nl {x1 }] [regexp -all -line {^\.subckt ltblk\s} $nl]] [list {x1 A 0 ltblk} 1]

# ---------------------------------------------------------------------------
# LT9: a generator symbol (a name with a parenthesis: issue 1604) whose symbol's format closes
# right after @symname: the name is worked out and on the line
# ---------------------------------------------------------------------------
set fp [open [file join $sdir ltgen.tcl] w]
puts $fp "#!/bin/sh\n# the next line restarts using tclsh \\\nexec tclsh \"\$0\" \"\$@\"\nputs \"v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=resistor\nformat=\\\"tcleval(@name @pinlist @symname)\\\"\ntemplate=\\\"name=R1 lab=x\\\"}\nV {}\nS {}\nE {}\nL 4 0 -30 0 30 {}\nB 5 -2.5 -32.5 2.5 -27.5 {name=p dir=inout}\nB 5 -2.5 27.5 2.5 32.5 {name=m dir=inout}\""
close $fp
catch {file attributes [file join $sdir ltgen.tcl] -permissions 0755}
pcall xschem load [lt_sheet c [list "ltgen.tcl(@lab\\\\)" {name=R1 lab=VDD} "ltgen.tcl(VSS)" {name=R2 lab=x}]]
set nl [lt_netlist]
check "LT9 a generator symbol (ltgen.tcl(@lab\\) with lab=VDD, and one with a typed argument) whose symbol's format closes right after @symname: the line ends with the generator's name worked out" \
    [list [lt_line $nl {R1 }] [lt_line $nl {R2 }]] [list {R1 A 0 ltgen_tcl_VDD} {R2 A 0 ltgen_tcl_VSS}]

# ---------------------------------------------------------------------------
# LT10: the shapes this cure leaves alone are read as before (the issue's Limits): a second
# parenthesis, a name that holds a parenthesis, an escaped parenthesis, a token before `)`
# inside a Tcl command, a `;` before the parenthesis, a parenthesis without the wrapper, a
# token that names nothing, a text after the parenthesis, a nested parenthesis
# ---------------------------------------------------------------------------
pcall xschem load [lt_sheet d [list \
    lt_dbl.sym {name=V1 value=1} lt_par.sym {name=V2 value=1 par(x)=7} lt_esc.sym {name=V3 value=1} \
    lt_cmd.sym {name=V4 value=1} lt_semi.sym {name=V5 value=1} lt_now.sym {name=V6 value=1} \
    lt_pno.sym {name=V7 value=1} lt_no.sym {name=V8 value=1} lt_mid.sym {name=V9 value=1} \
    lt_nest.sym {name=V10 value=1}]]
set nl [lt_netlist]
check "LT10 read as before: @value)) and @par(x)) give no value; an escaped parenthesis gives the value; (@value) inside a Tcl command and without the wrapper gives none; `;` before the parenthesis stays on the line; %nosuch) gives its own name and @nosuch) nothing; a text after the parenthesis leaves the value out; \[expr (@value)\]) is not worked out and is said in the file" \
    [list [lt_line $nl {V1 }] [lt_line $nl {V2 }] [lt_line $nl {V3 }] [lt_line $nl {V4 }] [lt_line $nl {V5 }] \
          [lt_line $nl {V6 }] [lt_line $nl {V7 }] [lt_line $nl {V8 }] [lt_line $nl {V9 }] [lt_line $nl {V10 }] \
          [regexp -all -line {^\* NOT IN THIS NETLIST: V10 } $nl]] \
    [list {V1 A 0} {V2 A 0} {V3 A 0 1} {V4 A 0} {V5 A 0 1;} {V6 A 0 (} {V7 A 0 nosuch} {V8 A 0} {V9 A 0} {} 1]

# ---------------------------------------------------------------------------
# LT11: Spectre. LT12: a primitive's Verilog format. LT13: a primitive's VHDL format.
# ---------------------------------------------------------------------------
pcall xschem load [lt_sheet e [list lt_sclose.sym {name=V1 value=1} lt_sblank.sym {name=V2 value=1}]]
set nl [lt_netlist spectre]
check "LT11 Spectre: a spectre_format that closes right after dc=@value gives the line the same format gives with a blank before the parenthesis" \
    [list [lt_line $nl {V1 }] [lt_line $nl {V2 }]] [list {V1 ( A 0 ) vsource dc=1} {V2 ( A 0 ) vsource dc=1}]
pcall xschem load [lt_sheet f [list lt_pclose.sym {name=V1 delay=3} lt_pblank.sym {name=V2 delay=5}]]
set nl [lt_netlist verilog]
check "LT12 Verilog: a primitive whose verilog_format closes right after a pin (@@m): the pin's net is on the line, as with the blank" \
    [lt_line $nl {assign }] {assign #3 A = 0 | assign #5 A = 0}
set nl [lt_netlist vhdl]
check "LT13 VHDL: a primitive whose vhdl_format closes right after @delay: the value is on the line, as with the blank" \
    [lt_line $nl {A <= }] {A <= transport 0 after 1 ns * 3 | A <= transport 0 after 1 ns * 5}

# ---------------------------------------------------------------------------
# LT14 to LT16: two shapes where a parted line would be worse than the cut one; the device's
# line stays in the netlist and the device after it keeps a line of its own. A value that
# ends in a backslash is parted by a blank, as the designer's own blank does (LT14 SPICE,
# LT15 Spectre); `@spiceprefix` as the last token is not parted (LT16).
# ---------------------------------------------------------------------------
lt_sym lt_spfx voltage_source [list format {tcleval(@name @pinlist @value @spiceprefix)}] {name=V1 value=1}
lt_sym lt_one  voltage_source [list format {tcleval(@name @pinlist @v)}] {name=V1 value=1 v=9}
pcall xschem load [lt_sheet g [list \
    lt_close.sym {name=V1 value="1\\\\"} lt_plain.sym {name=V2 value=2} \
    lt_blank.sym {name=V3 value="1\\\\"} lt_plain.sym {name=V4 value=4} \
    lt_spfx.sym {name=V5 value=1 spiceprefix=X} lt_plain.sym {name=V6 value=6}]]
set said0 [lt_said]
set nl [lt_netlist]
check "LT14 a value that ends in a backslash at the last place: the device's line is in the netlist as the blank form writes it, the device after it has a line of its own, and nothing is said" \
    [list [lt_line $nl {V1 }] [lt_line $nl {V2 }] [lt_line $nl {V3 }] [lt_line $nl {V4 }] [expr {[lt_said] - $said0}]] \
    [list {V1 A 0 1} {V2 A 0 2} {V3 A 0 1} {V4 A 0 4} 0]
check "LT16 @spiceprefix as the last token is not parted: the device's line is the one it was, and the device after it has a line of its own" \
    [list [lt_line $nl {V5 }] [lt_line $nl {V6 }]] [list {V5 A 0 1} {V6 A 0 6}]
pcall xschem load [lt_sheet h [list lt_sclose.sym {name=V1 value="1\\\\"} lt_sblank.sym {name=V2 value="1\\\\"} lt_sblank.sym {name=V3 value=3}]]
set nl [lt_netlist spectre]
check "LT15 Spectre, a value that ends in a backslash at the last place: the line the blank form writes, and the device after it has a line of its own" \
    [list [lt_line $nl {V1 }] [lt_line $nl {V2 }] [lt_line $nl {V3 }]] \
    [list {V1 ( A 0 ) vsource dc=1} {V2 ( A 0 ) vsource dc=1} {V3 ( A 0 ) vsource dc=3}]

# ---------------------------------------------------------------------------
# LT17: the last value is handed to Tcl like every other place of a tcleval( format: a
# bracket in it that Tcl cannot work out takes the device out of the netlist, and the file
# says so, as with the blank form. LT18: the format typed on the INSTANCE is parted too.
# LT19: a name of one letter.
# ---------------------------------------------------------------------------
pcall xschem load [lt_sheet i [list \
    lt_close.sym {name=V1 value="v[1]"} lt_plain.sym {name=V2 value=2} lt_blank.sym {name=V3 value="v[1]"} \
    lt_plain.sym {name=V4 value=1 format="tcleval(@name @pinlist @value)"} lt_one.sym {name=V5 value=1 v=9}]]
set nl [lt_netlist]
check "LT17 a last value with a bracket that Tcl cannot work out (v\[1\]): the device is not in the netlist and the file says so, as with the blank before the parenthesis; the device after it has a line of its own" \
    [list [lt_line $nl {V1 }] [regexp -all -line {^\* NOT IN THIS NETLIST: V1 } $nl] [lt_line $nl {V2 }] \
          [lt_line $nl {V3 }] [regexp -all -line {^\* NOT IN THIS NETLIST: V3 } $nl]] \
    [list {} 1 {V2 A 0 2} {} 1]
check "LT18 the card's format typed on the INSTANCE of a plain source: the value is on the line" \
    [lt_line $nl {V4 }] {V4 A 0 1}
check "LT19 a last token whose name is one letter (@v): its value is on the line" \
    [lt_line $nl {V5 }] {V5 A 0 9}

# ---------------------------------------------------------------------------
# JN: THE JOIN WITH ISSUE 2151 (a symbol saved elsewhere is read again before the netlist).
# A symbol whose format is plain when the sheet is read, and is then saved from elsewhere
# (its file is written: another program) with a format that closes right after its last
# token. The FIRST netlist after it reads the symbol again (netlist_reread_changed_symbols(),
# src/save.c) and the line is this issue's: the last token's value is on it. Taken from the
# instance (V1) and, where the instance has none, from the template of the symbol that was
# read again (V2): format_part_wrapper() looks both up. The rows fence what stands: they
# were seen red with the read switched off (keep_symbols), and with the parting taken out
# for one build (doc/claude/left_1915_batch/receipts/R11-JOIN-JN.md).
# JN1 SPICE, JN2 Spectre, JN3 a primitive's VHDL and Verilog formats, JN4 a netlist of one
# level and the template's value ending in a backslash.
# ---------------------------------------------------------------------------
proc jn_syms {} { set r {} ; foreach {i n} [join [pcall xschem symbols]] { lappend r $n } ; return $r }
## the save from elsewhere: the file is written, and its time is another one whatever the clock's grain
proc jn_save {name type attrs templ} {
    global sdir jn_t
    lt_sym $name $type $attrs $templ
    set f [file join $sdir $name.sym]
    if {![info exists jn_t($name)]} { set jn_t($name) [file mtime $f] }
    file mtime $f [incr jn_t($name) 3]
}
lt_sym jn_src  voltage_source [list format {@name @pinlist @value} spectre_format {@name ( @pinlist ) vsource dc=@value}] {name=V1 value=1}
lt_sym jn_dly  delay [list verilog_format {assign #@delay @@p = @@m} vhdl_format {@@p <= transport @@m after 1 ns * @delay}] {name=D1 delay=1}
lt_sym jn_late voltage_source [list format {@name @pinlist @value}] {name=V9 value=9}
pcall xschem load [lt_sheet jn [list jn_src.sym {name=V1 value=3} jn_dly.sym {name=D1 delay=4} jn_src.sym {name=V2} jn_late.sym {name=V9}]]
set nl [lt_netlist]
set y0 [jn_syms]
set held [list [lt_line $nl {V1 }] [lt_line $nl {V2 }] [lt_line $nl {V9 }]]
jn_save jn_src voltage_source [list format {tcleval(@name @pinlist dc=@value)} spectre_format {tcleval(@name ( @pinlist ) vsource dc=@value)}] {name=V1 value=7}
set nl [lt_netlist]
check "JN1 a source whose symbol is saved elsewhere with the format tcleval(@name @pinlist dc=@value) while the sheet is open: the FIRST netlist has the saved format's line with the value on it, from the instance and from the saved symbol's template; the device after it and the sheet's list of symbols are as they were" \
    [list $held [lt_line $nl {V1 }] [lt_line $nl {V2 }] [lt_line $nl {V9 }] [expr {[jn_syms] eq $y0}]] \
    [list {{V1 A 0 3} {V2 A 0 1} {V9 A 0 9}} {V1 A 0 dc=3} {V2 A 0 dc=7} {V9 A 0 9} 1]
jn_save jn_src voltage_source [list format {tcleval(@name @pinlist dc=@value)} spectre_format {tcleval(@name ( @pinlist ) vsource ac=@value)}] {name=V1 value=8}
set nl [lt_netlist spectre]
check "JN2 Spectre: the symbol saved elsewhere with a spectre_format that closes right after ac=@value: the first netlist has that line with the value on it" \
    [list [lt_line $nl {V1 }] [lt_line $nl {V2 }]] [list {V1 ( A 0 ) vsource ac=3} {V2 ( A 0 ) vsource ac=8}]
jn_save jn_dly delay [list verilog_format {tcleval(assign #@delay @@p = @@m)} vhdl_format {tcleval(@@p <= transport @@m after 2 ns * @delay)}] {name=D1 delay=1}
set nl [lt_netlist vhdl]
set a [lt_line $nl {A <= }]
jn_save jn_dly delay [list verilog_format {tcleval(assign #2 @@p = @@m + @delay)} vhdl_format {tcleval(@@p <= transport @@m after 2 ns * @delay)}] {name=D1 delay=1}
set nl [lt_netlist verilog]
check "JN3 a primitive saved elsewhere with a vhdl_format, then a verilog_format, that closes right after @delay: the first VHDL netlist and the first Verilog netlist have the saved line with the value on it" \
    [list $a [lt_line $nl {assign }]] [list {A <= transport 0 after 2 ns * 4} {assign #2 A = 0 + 4}]
## the template's value ends in a backslash (as LT14 has it on the instance): parted by a blank.
## The line alone cannot tell that value from a plain 1, so the row also reads the value the
## sheet's copy of the symbol holds after the netlist: it is the saved one, backslash and all
jn_save jn_src voltage_source [list format {tcleval(@name @pinlist @value)}] {name=V1 value=1\\\\\\\\}
set nl [lt_netlist spice -nohier]
check "JN4 a netlist of one level after the symbol is saved elsewhere with tcleval(@name @pinlist @value) and a template value that ends in a backslash: the sheet's copy holds that value, both devices' lines are in the netlist as the blank form writes them, and the device after them has a line of its own" \
    [list [pcall xschem get_tok [pcall xschem getprop symbol jn_src.sym template] value] \
          [lt_line $nl {V1 }] [lt_line $nl {V2 }] [lt_line $nl {V9 }] [expr {[jn_syms] eq $y0}]] \
    [list "1\\" {V1 A 0 3} {V2 A 0 1} {V9 A 0 9} 1]

} err]} {
    puts "FATAL: $err\n$::errorInfo"
    incr fail
}
if {$fail} {
    puts "RESULT: $fail FAILED, $npass passed"
} else {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
}
flush stdout
exit [expr {$fail ? 1 : 0}]
