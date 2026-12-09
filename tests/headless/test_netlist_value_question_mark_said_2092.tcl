# Issue 2092: A DEVICE WRITTEN WITH `?` FOR AN ATTRIBUTE WHOSE SCRIPT FAILED IS SAID.
#
# A device whose netlist line is not worked out by a script, and one of whose attributes is
# (value="tcleval(...)"): when that script fails the device IS in the netlist, with `?` where
# the attribute's value should be (`V1 net1 net2 ?`), and nothing was said anywhere. Now, for
# a DEVICE (a symbol with pins that is no block of netlist commands or options, as issue 2012
# has it), a comment stands before the device's line with Tcl's own words, the device joins
# the netlist's ONE sentence (issue 1989's road; once with a count for several), and the
# netlist's file says it at every door that asks it. The device's line is written as before.
# SPICE and Spectre; Verilog, VHDL and tEDAx are as they were.
#
# The rows read what a designer reads after the netlist: the netlist's file, the status line,
# the Command window's text (display arm), and without a display the same sentence in
# ::netlist_unworked(msg), with ::netlist_unworked(count) the number said this session.
# Scratch sheets only; nothing of the tree is saved. Registered in hcases (no display) AND
# dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_netlist_value_question_mark_said_2092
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

set here [file dirname [file normalize [info script]]]
set repo [file dirname [file dirname $here]]
set tmp  [test_scratch nlvalue2092]
set have_x [expr {[llength [info commands winfo]] && [info exists ::env(DISPLAY)] && $::env(DISPLAY) ne {}}]

proc nv_slurp {p} { set f [open $p r] ; fconfigure $f -encoding iso8859-1 ; set d [read $f] ; close $f ; return $d }
proc nv_var {name} { if {[info exists ::$name]} { return [set ::$name] } ; return 0 }
proc nv_n {} { return [nv_var netlist_unworked(count)] }   ;# netlist sentences of the session
proc nv_msg {} { if {[info exists ::netlist_unworked(msg)]} { return $::netlist_unworked(msg) } ; return {} }
proc nv_fwhy {nlfile {form long}} {
    if {[llength [info commands netlist_unworked_file_why]]} { return [netlist_unworked_file_why $nlfile $form] }
    return {}
}
proc nv_sheet {name lines {lib t}} {
    global tmp
    set f [file join $tmp lib $lib schematic $name]
    file mkdir [file dirname $f]
    set fp [open $f w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    foreach l $lines { puts $fp $l }
    close $fp
    return $f
}
## one netlist of the sheet in the window; answers its text (extra: flags of `xschem netlist`)
proc nv_netlist {{type spice} args} {
    global tmp nl_n
    set ::netlist_dir [file join $tmp nl]
    file mkdir $::netlist_dir
    set name nl[incr nl_n].$type
    pcall xschem set netlist_type $type
    pcall xschem set netlist_name $name
    pcall xschem netlist {*}$args
    update idletasks
    set f [file join $::netlist_dir $name]
    set ::nv_file $f
    if {![file exists $f]} { return "NO NETLIST $name" }
    return [nv_slurp $f]
}
set nl_n 0
## the comment about an attribute of `inst`, whole (a long one is continued on lines that
## start `*+`); after 1: the first line after it and its continuations
proc nv_comment {nl inst {after 0}} {
    set ls [split $nl \n]
    for {set i 0} {$i < [llength $ls]} {incr i} {
        set l [lindex $ls $i]
        if {[string first " of $inst on " $l] < 0 || [string first {NOT IN THIS NETLIST} $l] < 0} continue
        while {[string range [lindex $ls [expr {$i + 1}]] 0 1] eq {*+}} { incr i ; append l [string range [lindex $ls $i] 2 end] }
        if {$after} { return [string trim [lindex $ls [expr {$i + 1}]]] }
        return $l
    }
    return {}
}
proc nv_marks {nl} { return [regexp -all {NOT IN THIS NETLIST} $nl] }
## the lines of the netlist that start with this device's name, trimmed
proc nv_lines {nl inst} {
    set o {}
    foreach l [split $nl \n] { if {[regexp "^$inst\\M" $l]} { lappend o [string trim $l] } }
    return $o
}
proc nv_ciw {sentence} {
    if {![llength [info commands winfo]] || ![winfo exists .ciw.l.t]} { return - }
    set n 0 ; set red 0 ; set i 0
    foreach l [split [.ciw.l.t get 1.0 end] \n] {
        incr i
        if {$l ne $sentence} continue
        incr n
        if {[lsearch -exact [.ciw.l.t tag names $i.0] error] >= 0} { incr red }
    }
    return [list $n $red]
}

set fp [open [file join $tmp library.defs] w]
puts $fp "DEFINE t [file join $tmp lib]"
puts $fp "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $tmp library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}"
set PINS "V {}\nS {}\nE {}\nL 4 0 -30 0 30 {}\nB 5 -2.5 -32.5 2.5 -27.5 {name=p dir=inout}\nB 5 -2.5 27.5 2.5 32.5 {name=m dir=inout}"
proc nv_sym {cell k tail} {
    global tmp HEAD
    file mkdir [file join $tmp lib $cell symbol]
    set fp [open [file join $tmp lib $cell symbol $cell.sym] w]
    puts $fp "$HEAD\nK {$k}\n$tail"
    close $fp
}
## a device whose line is NOT a script: the attribute `value` is put into it as it works out
nv_sym vdev "type=vsource\nformat=\"@name @pinlist @value\"\nspectre_format=\"@name ( @pinlist ) vsource dc=@value\"\nverilog_format=\"assign #@value @@p = @@m ;\"\nvhdl_format=\"@@p <= @@m after @value ns;\"\ntemplate=\"name=V1 value=1\"" $PINS
## a device whose line reads the same attribute twice, and one that reads two attributes
nv_sym twice "type=vsource\nformat=\"@name @pinlist @value ac @value\"\ntemplate=\"name=V1 value=1\"" $PINS
nv_sym wl "type=resistor\nformat=\"@name @pinlist w=@w l=@l\"\ntemplate=\"name=R1 w=1 l=2\"" $PINS
## a device whose LINE is a script (issue 2012's kind)
nv_sym fmtdev "type=resistor\nformat=\"tcleval(@name @pinlist \[expr 2 * @val \])\"\ntemplate=\"name=F1 val=3\"" $PINS
## a block of netlist commands and a thing with no pins, each with an attribute that is a script
nv_sym cmd "type=netlist_commands\ntemplate=\"name=C1 only_toplevel=false value=x\"\nformat=\"@value\"" "V {}\nS {}\nE {}\nL 4 0 0 20 0 {}"
nv_sym nopin "type=title_note\ntemplate=\"name=N1 value=x\"\nformat=\"* note @value\"" "V {}\nS {}\nE {}\nL 4 0 0 20 0 {}"
## a block that holds such a device, and its symbol
file mkdir [file join $tmp lib blk symbol] [file join $tmp lib blk schematic]
set fp [open [file join $tmp lib blk symbol blk.sym] w]
puts $fp "$HEAD\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -20 -10 20 -10 {}"
close $fp
set BADV {value="tcleval([nv_no_such_command])"}
set fp [open [file join $tmp lib blk schematic blk.sch] w]
puts $fp "$HEAD\nK {}\nV {}\nS {}\nE {}"
puts $fp "C {t/vdev} 0 0 0 0 {name=VK1 $BADV}"
puts $fp "C {t/vdev} 300 0 0 0 {name=VK2 value=4}"
close $fp

set s_right [nv_sheet right.sch [list "C {t/vdev} 0 0 0 0 {name=V1 value=\"tcleval(\[expr 2 * 3\])\"}" "C {t/vdev} 300 0 0 0 {name=V2 value=4}"]]
set s_bad   [nv_sheet bad.sch   [list "C {t/vdev} 0 0 0 0 {name=V1 $BADV}" "C {t/vdev} 300 0 0 0 {name=V2 value=4}"]]
set s_var   [nv_sheet var.sch   [list "C {t/vdev} 0 0 0 0 {name=V3 value=\"tcleval(\$::NV_UNSET)\"}" "C {t/vdev} 300 0 0 0 {name=V2 value=4}"]]
set s_five  [nv_sheet five.sch  [list "C {t/vdev} 0 0 0 0 {name=G1 $BADV}" "C {t/vdev} 300 0 0 0 {name=G2 $BADV}" "C {t/vdev} 600 0 0 0 {name=G3 $BADV}" "C {t/vdev} 900 0 0 0 {name=G4 $BADV}" "C {t/vdev} 1200 0 0 0 {name=G5 $BADV}"]]
set s_mix   [nv_sheet mix.sch   [list "C {t/fmtdev} 0 0 0 0 {name=FA val=\[nv_no_such_command\]}" "C {t/vdev} 300 0 0 0 {name=VB $BADV}" "C {t/wl} 600 0 0 0 {name=RC w=\"tcleval(\$::NV_UNSET)\" l=\"tcleval(\[nv_no_such_command\])\"}"]]
set s_cmd   [nv_sheet cmd.sch   [list "C {t/cmd} 0 0 0 0 {name=C1 only_toplevel=false $BADV}" "C {t/nopin} 200 0 0 0 {name=N1 $BADV}" "C {t/vdev} 300 0 0 0 {name=V2 value=4}"]]
set s_twice [nv_sheet twice.sch [list "C {t/twice} 0 0 0 0 {name=V1 $BADV}" "C {t/vdev} 300 0 0 0 {name=V2 value=4}"]]
set s_lit   [nv_sheet lit.sch   [list "C {t/vdev} 0 0 0 0 {name=V1 value=?}" "C {t/vdev} 300 0 0 0 {name=V2 value=4}"]]
set s_top   [nv_sheet top.sch   [list "C {t/blk} 0 0 0 0 {name=x1}" "C {t/vdev} 300 0 0 0 {name=VT2 value=4}"]]
unset -nocomplain ::NV_UNSET

if {$have_x && ![winfo exists .ciw.l.t]} { catch {ciw_create} }
set STEPS {a read-only sheet needs Edit > Make Editable first and File > Save after}
proc nv_cmt {lead attr inst cell err} {
    return "$lead NOT IN THIS NETLIST: the attribute $attr of $inst on $cell. A question mark is written for it because its script failed: Tcl says $err"
}
proc nv_say {what attr inst cell err} {
    return "The netlist $what lacks the attribute $attr of $inst on $cell: it cannot be worked out (its script failed) and ? is written in its place. Tcl says: $err. Correct the attribute (select $inst on $cell and press q; $::STEPS) or set the variable its script names, then netlist again. A comment in the netlist marks the place; the simulator gets the device with ? for that attribute."
}
set ERR_CMD {invalid command name "nv_no_such_command"}
set ERR_VAR {cannot read "::NV_UNSET": no such variable}
set BRIEF1 {The netlist lacks attribute value of V1: its script failed (see the Command window)}

# ---------------------------------------------------------------------------
# NV1 (held): attributes whose script works: the value in the line, no comment, no sentence
# ---------------------------------------------------------------------------
pcall xschem load $s_right
set got {}
foreach type {spice spectre verilog vhdl tedax} {
    set n0 [nv_n]
    set nl [nv_netlist $type]
    lappend got [list $type [nv_marks $nl] [regexp -all {\?} $nl] [expr {[nv_n] - $n0}]]
}
set nl [nv_netlist]
check "NV1 held: a sheet whose attributes' scripts work: no such comment, no ? and no sentence in five formats, and the SPICE line holds the value worked out" \
    [list $got [regexp -all -line {^V1 \S+ \S+ 6\s*$} $nl]] {{{spice 0 0 0} {spectre 0 0 0} {verilog 0 0 0} {vhdl 0 0 0} {tedax 0 0 0}} 1}

# ---------------------------------------------------------------------------
# NV2: an attribute whose script fails (a command that is not there): the comment with Tcl's
# words, then the device's line with the ? as before; ONE sentence; the short form on the
# status line; the Command window holds the sentence once, in its error colour
# ---------------------------------------------------------------------------
pcall xschem load $s_bad
pcall xschem statusmsg { }
set n0 [nv_n]
set nl [nv_netlist]
set f_bad $::nv_file
check "NV2a the netlist of a device with an attribute whose script fails: a comment names the attribute, the instance, its sheet and Tcl's words; the line after it is the device's, with ? for the value, as it was written before; the other device's line is there; the comment holds no brace and no quote" \
    [list [nv_comment $nl V1] [regexp {^V1 \S+ \S+ \?$} [nv_comment $nl V1 1]] [nv_marks $nl] [regexp -all -line {^V2 \S+ \S+ 4\s*$} $nl] [regexp {[{}']} [nv_comment $nl V1]]] \
    [list [nv_cmt * value V1 bad.sch $ERR_CMD] 1 1 1 0]
check "NV2b at that netlist ONE sentence is said: it names the sheet, the device, the attribute, Tcl's words and the cures; the status line holds its short form" \
    [list [expr {[nv_n] - $n0}] [nv_msg] [pcall xschem get statusmsg] [pcall xschem get statusmsg_hold]] \
    [list 1 [nv_say {of bad.sch} value V1 bad.sch $ERR_CMD] $BRIEF1 1]
if {$have_x} {
    check "NV2c the Command window holds that sentence once, in its error colour" \
        [nv_ciw [nv_say {of bad.sch} value V1 bad.sch $ERR_CMD]] {1 1}
} else {
    puts "skip: NV2c the Command window holds the sentence once, in its error colour (no display on this arm)"
}

# ---------------------------------------------------------------------------
# NV3: the netlist's FILE says it (what every door of ASE-L asks), in each form; then the cure
# the sentence names is followed (the attribute made right; netlist again): the value is in
# the line, nothing is said, the file says nothing, the short form is off the status line
# ---------------------------------------------------------------------------
set forms {}
foreach form {long brief campaign results export} { lappend forms [nv_fwhy $f_bad $form] }
check "NV3a the netlist's file says it in the five forms the doors use (the whole sentence with the file's name, the status line's, the Campaign form's note, the Campaign Results line, the export's last line)" \
    $forms [list \
      [nv_say [file tail $f_bad] value V1 bad.sch $ERR_CMD] \
      $BRIEF1 \
      "campaign: the netlist lacks the attribute value of V1 on bad.sch (its script failed: ? is written), and every point is run with it as it is (the Command window and the netlist's comments say why). Correct that (save what you change): Run Campaign writes the netlist anew" \
      "The netlist lacks the attribute value of V1 on bad.sch (its script failed: ? is written): these points were run with it as it is." \
      "the netlist lacks the attribute value of V1 on bad.sch (its script failed: ? is written): the exported circuit is as that netlist (the Command window and the netlist's comments say why). Correct that (save what you change) and export again."]
set before [pcall xschem get statusmsg]
pcall xschem setprop instance V1 value 3
set n0 [nv_n]
set nl [nv_netlist]
check "NV3b the cure followed (the attribute made right), netlist again: the value is in the device's line, no comment, no ?, nothing said, the file says nothing, and the short form is off the status line" \
    [list $before [regexp -all -line {^V1 \S+ \S+ 3\s*$} $nl] [nv_marks $nl] [regexp -all {\?} $nl] [expr {[nv_n] - $n0}] [nv_fwhy $::nv_file] [string trim [pcall xschem get statusmsg]]] \
    [list $BRIEF1 1 0 0 0 {} {}]
pcall xschem load $s_bad   ;# (nothing of the sheet is saved: the file is as it was)

## the other cure: a variable the script reads that is not set
pcall xschem load $s_var
set n0 [nv_n]
set nl [nv_netlist]
set a [list [nv_comment $nl V3] [expr {[nv_n] - $n0}] [nv_msg]]
set ::NV_UNSET 5
set n0 [nv_n]
set nl [nv_netlist]
set b [list [regexp -all -line {^V3 \S+ \S+ 5\s*$} $nl] [nv_marks $nl] [expr {[nv_n] - $n0}]]
unset -nocomplain ::NV_UNSET
check "NV3c an attribute that reads a variable that is not set: the comment and ONE sentence with Tcl's words; with the variable set (the other cure) the next netlist holds the value and says nothing" \
    [list $a $b] [list [list [nv_cmt * value V3 var.sch $ERR_VAR] 1 [nv_say {of var.sch} value V3 var.sch $ERR_VAR]] {1 0 0}]

# ---------------------------------------------------------------------------
# NV4 (held): what is NO device (a block of netlist commands, a thing with no pins) with such
# an attribute is written with ? as before: no comment, no sentence; and a value that is
# typed as ? is no failed script
# ---------------------------------------------------------------------------
pcall xschem load $s_cmd
set n0 [nv_n]
set nl [nv_netlist]
set a [list [regexp -all -line {^\?\s*$} $nl] [regexp -all -line {^\* note \?\s*$} $nl] [nv_marks $nl] [expr {[nv_n] - $n0}] [nv_fwhy $::nv_file]]
pcall xschem load $s_lit
set n0 [nv_n]
set nl [nv_netlist]
set b [list [regexp -all -line {^V1 \S+ \S+ \?\s*$} $nl] [nv_marks $nl] [expr {[nv_n] - $n0}]]
check "NV4 held as it was: a block of netlist commands and a thing with no pins whose attribute's script fails are written with ? and nothing is said; a device whose value is typed as ? is written so and nothing is said" \
    [list $a $b] {{1 1 0 0 {}} {1 0 0}}

# ---------------------------------------------------------------------------
# NV5: several: ONE sentence with the count, the first three shown and `and 2 others`; an
# attribute the line reads twice is one; a device whose LINE fails (issue 2012) and devices
# whose attributes fail on one sheet: ONE sentence, the missing device's words first
# ---------------------------------------------------------------------------
pcall xschem load $s_five
set n0 [nv_n]
set nl [nv_netlist]
check "NV5a five devices with such an attribute: five comments, five lines with ?, and ONE sentence: the count, the first three with Tcl's words and `and 2 others`; the status line's short form has the count" \
    [list [nv_marks $nl] [regexp -all -line {^G\d \S+ \S+ \?\s*$} $nl] [expr {[nv_n] - $n0}] [string range [nv_msg] 0 [expr {[string first {. Each cannot} [nv_msg]] - 1}]] [pcall xschem get statusmsg]] \
    [list 5 5 1 "The netlist of five.sch lacks 5 attributes of devices: value of G1 on five.sch (Tcl: $ERR_CMD), value of G2 on five.sch (Tcl: $ERR_CMD), value of G3 on five.sch (Tcl: $ERR_CMD) and 2 others" \
          {The netlist lacks 5 attributes: their scripts failed (see the Command window)}]
pcall xschem load $s_twice
set n0 [nv_n]
set nl [nv_netlist]
set q {} ; foreach l [split $nl \n] { if {[string first ? $l] >= 0 && [string index $l 0] ne {*}} { lappend q [string trim $l] } }
check "NV5b an attribute the device's line reads twice: the netlist holds the ? twice, as before, and ONE sentence names the attribute once" \
    [list $q [expr {[nv_n] - $n0}] [nv_msg]] \
    [list {{V1 net1 net2 ?} {ac ?}} 1 [nv_say {of twice.sch} value V1 twice.sch $ERR_CMD]]
pcall xschem load $s_mix
set n0 [nv_n]
set nl [nv_netlist]
set m [nv_msg]
set also { Also: the netlist lacks 3 attributes of devices (their scripts failed: ? is written for each); a comment in the netlist marks each.}
check "NV5c a device whose line's script fails, a device with one such attribute and a device with two on one sheet: four comments, ONE sentence: the missing device's words in full, then the three attributes in a few words with the count; the status line names the missing device; the file's Results and Campaign forms say the same, a full stop before Also" \
    [list [nv_marks $nl] [expr {[nv_n] - $n0}] [string match {The netlist of mix.sch lacks FA on mix.sch: its netlist line cannot be worked out. *} $m] \
          [string range $m end-[expr {[string length $also] - 1}] end] \
          [pcall xschem get statusmsg] [nv_fwhy $::nv_file results] [nv_fwhy $::nv_file campaign]] \
    [list 4 1 1 $also {The netlist lacks FA: its line cannot be worked out (see the Command window)} \
          "The netlist lacks FA on mix.sch (its line cannot be worked out: the Command window and the netlist's comment say why): these points ran without it. Also: the netlist lacks 3 attributes of devices (their scripts failed: ? is written for each)." \
          "campaign: the netlist lacks FA on mix.sch (its line cannot be worked out: the Command window and the netlist's comment say why), and every point runs without it. Correct what its line reads (save the sheet if you change it): Run Campaign writes the netlist anew. Also: the netlist lacks 3 attributes of devices (their scripts failed: ? is written for each)."]

# ---------------------------------------------------------------------------
# NV6: a device inside a block the netlist walks through is named with the block's sheet;
# NV7: a tool's own netlist (netlist -keep_symbols) holds the comment and says nothing
# ---------------------------------------------------------------------------
pcall xschem load $s_top
set n0 [nv_n]
set nl [nv_netlist]
check "NV6 a netlist that walks into a block with such a device: the comment is in the block's part, and ONE sentence names the top's sheet and the device with the block's sheet" \
    [list [nv_comment $nl VK1] [expr {[nv_n] - $n0}] [nv_msg]] \
    [list [nv_cmt * value VK1 blk.sch $ERR_CMD] 1 [nv_say {of top.sch} value VK1 blk.sch $ERR_CMD]]
set n0 [nv_n]
set nl [nv_netlist spice -keep_symbols]
check "NV7 a tool's own netlist of the same sheet (netlist -keep_symbols): the comment is in its file and no sentence is said" \
    [list [nv_marks $nl] [expr {[nv_n] - $n0}]] {1 0}

# ---------------------------------------------------------------------------
# NV8: the other formats. Spectre holds the comment in its own comment form before the
# device's line and says one sentence; Verilog, VHDL and tEDAx are as they were: no comment,
# no sentence
# ---------------------------------------------------------------------------
pcall xschem load $s_bad
set got {}
set n0 [nv_n]
set nl [nv_netlist spectre]
lappend got [list spectre [nv_comment $nl V1] [regexp {^V1 .*dc=\?$} [nv_comment $nl V1 1]] [expr {[nv_n] - $n0}]]
foreach type {verilog vhdl tedax} {
    set n0 [nv_n]
    set nl [nv_netlist $type]
    lappend got [list $type [nv_marks $nl] [expr {[nv_n] - $n0}]]
    set q {} ; foreach l [split $nl \n] { if {[string first ? $l] >= 0} { lappend q [string trim $l] } }
    puts "note: NV8 the $type netlist's lines that hold ?: {[join $q { | }]}"
}
check "NV8 the Spectre netlist holds the comment in its own comment form before the device's line and says one sentence; the Verilog, VHDL and tEDAx netlists have no comment and say nothing, as before" \
    $got [list [list spectre [nv_cmt // value V1 bad.sch $ERR_CMD] 1 1] {verilog 0 0} {vhdl 0 0} {tedax 0 0}]

# ---------------------------------------------------------------------------
# NV9 (held): a netlist written before this change reads as it did (issue 2012's comment),
# and a user's own comment with the new words in it is no device
# ---------------------------------------------------------------------------
set old [file join $tmp old.spice]
set fp [open $old w]
puts $fp "** sch_path: x\n* NOT IN THIS NETLIST: F1 on other.sch. Its line cannot be worked out: Tcl says invalid command name \"x\"\n?\nR1 a b 1k\n* my note: NOT IN THIS NETLIST: the attribute value of V9 on x.sch. A question mark is written for it because its script failed: Tcl says so\n.end"
close $fp
check "NV9 held: a netlist written before this change (issue 2012's comment) says what it said, and a user's own comment with the words in it is no device" \
    [nv_fwhy $old brief] {The netlist lacks F1: its line cannot be worked out (see the Command window)}

# ---------------------------------------------------------------------------
# NV10 (display): the short forms with a device name of twelve letters are in view whole in
# the status line of a window as wide as the one that opens at 1366x768 (1110 pixels)
# ---------------------------------------------------------------------------
if {$have_x && [winfo exists .statusbar.1]} {
    set g0 [wm geometry .]
    wm geometry . 1110x713 ; update
    for {set i 0} {$i < 40 && [winfo width .] != 1110} {incr i} { after 50 ; update }
    set lw [winfo width .statusbar.1]
    foreach o {-bd -padx -highlightthickness} { catch { set lw [expr {$lw - 2 * [.statusbar.1 cget $o]}] } }
    set got {}
    foreach devs [list [list {abcdefghijkl x.sch value {} {some words} value}] [list {abcdefghijkl x.sch value {} {some words} value} {v2 x.sch value {} {some words} value}]] {
        set t [netlist_unworked_words_for {} $devs brief]
        set tw [font measure [.statusbar.1 cget -font] $t]
        puts "note: NV10 window [winfo width .] px wide, the label has $lw px for text, the short form needs $tw px: $t"
        lappend got [list [expr {$tw <= $lw}] [string match {The netlist lacks *(see the Command window)} $t]]
    }
    check "NV10 the status line's short form for an attribute of a device with a name of twelve letters, and the one with a count, are in view whole in a window 1110 pixels wide; each starts as issue 2011's rule needs and ends with the pointer to the Command window" \
        [list [winfo width .] $got] {1110 {{1 1} {1 1}}}
    wm geometry . $g0 ; update
} else {
    puts "skip: NV10 the short form measured against the status line's label (no display on this arm)"
}

# ---------------------------------------------------------------------------
# NV11: the kind of the last note does not stay behind: after a netlist with an attribute's
# note, a caller that fills the device, the sheet and Tcl's words and asks for the comment
# gets the device's form (issue 2012's), not the attribute's
# ---------------------------------------------------------------------------
pcall xschem load $s_bad
set nl [nv_netlist]
set k1 [expr {[info exists ::netlist_unworked(kind)] ? $::netlist_unworked(kind) : {-}}]
array set ::netlist_unworked {inst Rz cell z.sch attr {} value {} err {some words}}
set c1 [pcall netlist_unworked_comment]
set ::netlist_unworked(kind) value
catch {netlist_unworked_begin}
set k2 [expr {[info exists ::netlist_unworked(kind)] ? $::netlist_unworked(kind) : {-}}]
check "NV11 after a netlist with an attribute's note the kind of that note is not left behind: the comment asked for a device is the device's form; and the netlist's begin clears a kind that a caller left set" \
    [list $k1 $c1 $k2] [list {} {NOT IN THIS NETLIST: Rz on z.sch. Its line cannot be worked out: Tcl says some words} {}]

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
