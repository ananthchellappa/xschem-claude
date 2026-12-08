# Issue 2012: A DEVICE'S NETLIST LINE THAT COMES OUT AS `?` IS SAID, AS THE STRAY BRACE IS.
#
# A netlist line that is worked out by Tcl (a `format` that starts with `tcleval(`) and whose
# script fails for another reason than a stray brace (a command that is not there, a variable
# that is not set) was written as a line that reads `?`, and nothing was said anywhere. For a
# DEVICE that is a run without the device. Now, for a device (a symbol with pins that is no
# block of netlist commands or options), a comment stands before the `?` with Tcl's own words,
# ONE sentence is said for the netlist (issue 1989's, with a count for several), and the
# netlist's file says it at every door that asks it. A line that is no device's (the corner's
# .lib line of a session that has not read the PDK's settings) is written as before, unsaid.
#
# The rows read what a designer reads after the netlist: the netlist's file, the status line,
# the Command window's text (display arm), and without a display the same sentence in
# ::netlist_unworked(msg), with ::netlist_unworked(count) the number said this session.
# Scratch sheets only; nothing of the tree is saved. Registered in hcases (no display) AND
# dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_netlist_device_line_said_2012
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
set tmp  [test_scratch nldevice2012]
set have_x [expr {[llength [info commands winfo]] && [info exists ::env(DISPLAY)] && $::env(DISPLAY) ne {}}]

proc nd_slurp {p} { set f [open $p r] ; fconfigure $f -encoding iso8859-1 ; set d [read $f] ; close $f ; return $d }
proc nd_var {name} { if {[info exists ::$name]} { return [set ::$name] } ; return 0 }
proc nd_n {} { return [nd_var netlist_unworked(count)] }   ;# netlist sentences of the session
proc nd_msg {} { if {[info exists ::netlist_unworked(msg)]} { return $::netlist_unworked(msg) } ; return {} }
## what the netlist's FILE says it lacks, in the words of `form`, or {} (also on a build that
## has no such reader)
proc nd_fwhy {nlfile {form long}} {
    if {[llength [info commands netlist_unworked_file_why]]} { return [netlist_unworked_file_why $nlfile $form] }
    return {}
}
proc nd_sheet {name lines {lib t}} {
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
proc nd_netlist {{type spice} args} {
    global tmp nl_n
    set ::netlist_dir [file join $tmp nl]
    file mkdir $::netlist_dir
    set name nl[incr nl_n].$type
    pcall xschem set netlist_type $type
    pcall xschem set netlist_name $name
    pcall xschem netlist {*}$args
    update idletasks
    set f [file join $::netlist_dir $name]
    set ::nd_file $f
    if {![file exists $f]} { return "NO NETLIST $name" }
    return [nd_slurp $f]
}
set nl_n 0
## the comment that names the instance, whole (a long one is continued on lines that start
## `*+`); nd_after: the first line after it and its continuations
proc nd_comment {nl inst {after 0}} {
    set ls [split $nl \n]
    for {set i 0} {$i < [llength $ls]} {incr i} {
        set l [lindex $ls $i]
        if {[string first " $inst on " $l] < 0 || [string first {NOT IN THIS NETLIST} $l] < 0} continue
        while {[string range [lindex $ls [expr {$i + 1}]] 0 1] eq {*+}} { incr i ; append l [string range [lindex $ls $i] 2 end] }
        if {$after} { return [lindex $ls [expr {$i + 1}]] }
        return $l
    }
    return {}
}
proc nd_marks {nl} { return [regexp -all {NOT IN THIS NETLIST} $nl] }
proc nd_qlines {nl} { set n 0 ; foreach l [split $nl \n] { if {[string trim $l] eq {?}} { incr n } } ; return $n }
## how many lines of the Command window are this sentence, and whether in the error colour
proc nd_ciw {sentence} {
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
puts $fp "DEFINE sky130_fd_pr [file join $repo sky130A xschem_libs sky130_fd_pr]"
puts $fp "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $tmp library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}"
## a device of the suite's own (two pins) whose line is worked out in every format that evaluates one
file mkdir [file join $tmp lib fmtdev symbol]
set fp [open [file join $tmp lib fmtdev symbol fmtdev.sym] w]
puts $fp "$HEAD\nK {type=resistor\nformat=\"tcleval(@name @pinlist \[expr 2 * @val \])\"\nspectre_format=\"tcleval(@name ( @pinlist ) resistor r=\[expr 2 * @val \])\"\nverilog_format=\"tcleval(assign #\[expr 2 * @val \] @@p = @@m ;)\"\nvhdl_format=\"tcleval(@@p <= @@m after \[expr 2 * @val \] ns;)\"\ntemplate=\"name=F1 val=3\"}\nV {}\nS {}\nE {}\nL 4 0 -30 0 30 {}\nB 5 -2.5 -32.5 2.5 -27.5 {name=p dir=inout}\nB 5 -2.5 27.5 2.5 32.5 {name=m dir=inout}"
close $fp
## a device whose line reads two attributes: a brace opened in one and closed in the other
## pairs for Tcl, the script then fails, and a value with a stray brace is the cause (issue
## 1989's case of a line that comes out as ?)
file mkdir [file join $tmp lib rbdev symbol]
set fp [open [file join $tmp lib rbdev symbol rbdev.sym] w]
puts $fp "$HEAD\nK {type=resistor\nformat=\"tcleval(@name @pinlist \[expr 2 * @val \] @extra )\"\nvhdl_format=\"tcleval(@@p <= @@m after \[expr 2 * @val \] ns; -- @extra )\"\ntemplate=\"name=F1 val=3 extra=x\"}\nV {}\nS {}\nE {}\nL 4 0 -30 0 30 {}\nB 5 -2.5 -32.5 2.5 -27.5 {name=p dir=inout}\nB 5 -2.5 27.5 2.5 32.5 {name=m dir=inout}"
close $fp
## a block of netlist commands, as the corner of the sky130 benches is: its line reads a
## variable; and a thing with no pins of another type, whose line fails the same way
file mkdir [file join $tmp lib cmd symbol] [file join $tmp lib nopin symbol]
set fp [open [file join $tmp lib cmd symbol cmd.sym] w]
puts $fp "$HEAD\nK {type=netlist_commands\ntemplate=\"name=CORNER only_toplevel=false corner=tt\"\nformat=\"tcleval(.lib \$::ND_MODELS/x.lib @corner )\"}\nV {}\nS {}\nE {}\nL 4 0 0 20 0 {}"
close $fp
set fp [open [file join $tmp lib nopin symbol nopin.sym] w]
puts $fp "$HEAD\nK {type=title_note\ntemplate=\"name=N1\"\nformat=\"tcleval(* note \$::ND_MODELS )\"}\nV {}\nS {}\nE {}\nL 4 0 0 20 0 {}"
close $fp
## a block that holds a device whose line fails, and its symbol
file mkdir [file join $tmp lib blk symbol] [file join $tmp lib blk schematic]
set fp [open [file join $tmp lib blk symbol blk.sym] w]
puts $fp "$HEAD\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -20 -10 20 -10 {}"
close $fp
set fp [open [file join $tmp lib blk schematic blk.sch] w]
puts $fp "$HEAD\nK {}\nV {}\nS {}\nE {}"
puts $fp "C {t/fmtdev} 0 0 0 0 {name=FK1 val=\[nd_no_such_command\]}"
puts $fp "C {t/fmtdev} 300 0 0 0 {name=FK2 val=4}"
close $fp
set RES "C {sky130_fd_pr/res_high_po_0p35} %d 0 0 0 {name=%s\nL=0.35\nmodel=res_high_po_0p35\nspiceprefix=X\nmult=1 ns=%s}"

set BAD "\[nd_no_such_command\]"
set s_right [nd_sheet right.sch [list "C {t/fmtdev} 0 0 0 0 {name=F1 val=3}" "C {t/fmtdev} 300 0 0 0 {name=F2 val=4}"]]
set s_other [nd_sheet other.sch [list "C {t/fmtdev} 0 0 0 0 {name=F1 val=$BAD}" "C {t/fmtdev} 300 0 0 0 {name=F2 val=4}"]]
set s_var   [nd_sheet var.sch   [list "C {t/fmtdev} 0 0 0 0 {name=F3 val=\$::ND_UNSET}" "C {t/fmtdev} 300 0 0 0 {name=F2 val=4}"]]
set s_cmd   [nd_sheet cmd.sch   [list "C {t/cmd} 0 0 0 0 {name=CORNER only_toplevel=false corner=tt}" "C {t/nopin} 200 0 0 0 {name=N1}" "C {t/fmtdev} 300 0 0 0 {name=F2 val=4}"]]
set s_mix   [nd_sheet mix.sch   [list "C {t/fmtdev} 0 0 0 0 {name=FA val=$BAD}" "C {t/fmtdev} 300 0 0 0 {name=FB val=\$::ND_UNSET}" [format $RES 600 RC1 "3\\\}"] "C {t/fmtdev} 900 0 0 0 {name=F2 val=4}"]]
set s_five  [nd_sheet five.sch  [list "C {t/fmtdev} 0 0 0 0 {name=G1 val=$BAD}" "C {t/fmtdev} 300 0 0 0 {name=G2 val=$BAD}" "C {t/fmtdev} 600 0 0 0 {name=G3 val=$BAD}" "C {t/fmtdev} 900 0 0 0 {name=G4 val=$BAD}" "C {t/fmtdev} 1200 0 0 0 {name=G5 val=$BAD}"]]
set s_rb    [nd_sheet rb.sch    [list "C {t/rbdev} 0 0 0 0 {name=F1 val=\\\{3 extra=x\\\}}" "C {t/fmtdev} 300 0 0 0 {name=F2 val=4}"]]
set s_top   [nd_sheet top.sch   [list "C {t/blk} 0 0 0 0 {name=x1}" "C {t/fmtdev} 300 0 0 0 {name=FT2 val=4}"]]
unset -nocomplain ::ND_UNSET ::ND_MODELS

if {$have_x && ![winfo exists .ciw.l.t]} { catch {ciw_create} }
set STEPS {a read-only sheet needs Edit > Make Editable first and File > Save after}
proc nd_say {what inst cell err} {
    return "The netlist $what lacks $inst on $cell: its netlist line cannot be worked out. Tcl says: $err. Correct what the line reads: an attribute of $inst (select it on $cell and press q; $::STEPS), the format of its symbol, or a variable the format names that is not set (the PDK's settings), then netlist again. A comment in the netlist marks the place; the simulator does not get the device."
}
set ERR_CMD {invalid command name "nd_no_such_command"}
set ERR_VAR {cannot read "::ND_UNSET": no such variable}
set BRIEF1 {The netlist lacks F1: its line cannot be worked out (see the Command window)}

# ---------------------------------------------------------------------------
# ND1 (held): a sheet that is right has no such comment and says nothing, in every format
# ---------------------------------------------------------------------------
pcall xschem load $s_right
set got {}
foreach type {spice spectre verilog vhdl tedax} {
    set n0 [nd_n]
    set nl [nd_netlist $type]
    lappend got [list $type [nd_marks $nl] [nd_qlines $nl] [expr {[nd_n] - $n0}]]
}
check "ND1 held: a sheet whose devices' lines work out: no such comment, no line that reads ?, no sentence, in five formats" \
    $got {{spice 0 0 0} {spectre 0 0 0} {verilog 0 0 0} {vhdl 0 0 0} {tedax 0 0 0}}

# ---------------------------------------------------------------------------
# ND2: a device whose line's script fails (a command that is not there): the comment with
# Tcl's words, then the `?` that was written before; ONE sentence; the short form on the
# status line; the Command window holds the sentence once, in its error colour
# ---------------------------------------------------------------------------
pcall xschem load $s_other
pcall xschem statusmsg { }
set n0 [nd_n]
set nl [nd_netlist]
set f_other $::nd_file
check "ND2a the netlist of a device whose line's script fails: a comment names the instance, its sheet and Tcl's words, the line after it is the ? that was written before, the other device's line is there, and the comment holds no brace and no quote" \
    [list [nd_comment $nl F1] [nd_comment $nl F1 1] [nd_marks $nl] [regexp -all -line {^F2 .* 8$} $nl] [regexp {[{}']} [nd_comment $nl F1]]] \
    [list "* NOT IN THIS NETLIST: F1 on other.sch. Its line cannot be worked out: Tcl says $ERR_CMD" ? 1 1 0]
check "ND2b at that netlist ONE sentence is said: it names the sheet, the device, Tcl's words and the cures; the status line holds its short form" \
    [list [expr {[nd_n] - $n0}] [nd_msg] [pcall xschem get statusmsg] [pcall xschem get statusmsg_hold]] \
    [list 1 [nd_say {of other.sch} F1 other.sch $ERR_CMD] $BRIEF1 1]
if {$have_x} {
    check "ND2c the Command window holds that sentence once, in its error colour" \
        [nd_ciw [nd_say {of other.sch} F1 other.sch $ERR_CMD]] {1 1}
} else {
    puts "skip: ND2c the Command window holds the sentence once, in its error colour (no display on this arm)"
}

# ---------------------------------------------------------------------------
# ND3: the netlist's FILE says it (what every door of ASE-L asks), in each form; then the cure
# the sentence names is followed (the attribute made right; netlist again): the device's line
# is back, nothing is said, the file says nothing
# ---------------------------------------------------------------------------
set forms {}
foreach form {long brief campaign results export} { lappend forms [nd_fwhy $f_other $form] }
check "ND3a the netlist's file says what it lacks, in the five forms the doors use (the whole sentence with the file's name, the status line's, the Campaign form's note, the Campaign Results line, the export's last line); the three one-line forms say where the whole reason is and advise no save for a cause that is not in the sheet" \
    $forms [list \
      [nd_say [file tail $f_other] F1 other.sch $ERR_CMD] \
      $BRIEF1 \
      "campaign: the netlist lacks F1 on other.sch (its line cannot be worked out: the Command window and the netlist's comment say why), and every point runs without it. Correct what its line reads (save the sheet if you change it): Run Campaign writes the netlist anew" \
      "The netlist lacks F1 on other.sch (its line cannot be worked out: the Command window and the netlist's comment say why): these points ran without it." \
      "the netlist lacks F1 on other.sch (its line cannot be worked out: the Command window and the netlist's comment say why): the exported circuit is without it. Correct what its line reads (save the sheet if you change it) and export again."]
pcall xschem setprop instance F1 val 3
set n0 [nd_n]
set nl [nd_netlist]
check "ND3b the cure followed (the attribute made right), netlist again: the device's line is in the netlist, no comment, no ?, nothing said, and the file says nothing" \
    [list [regexp -all -line {^F1 .* 6$} $nl] [nd_marks $nl] [nd_qlines $nl] [expr {[nd_n] - $n0}] [nd_fwhy $::nd_file]] {1 0 0 0 {}}
pcall xschem load $s_other   ;# (nothing of the sheet is saved: the file is as it was)

## the other cure: a variable the line reads that is not set
pcall xschem load $s_var
set n0 [nd_n]
set nl [nd_netlist]
set a [list [nd_comment $nl F3] [expr {[nd_n] - $n0}] [nd_msg]]
set ::ND_UNSET 5
set n0 [nd_n]
set nl [nd_netlist]
set b [list [regexp -all -line {^F3 .* 10$} $nl] [nd_marks $nl] [nd_qlines $nl] [expr {[nd_n] - $n0}]]
unset -nocomplain ::ND_UNSET
check "ND3c a device whose line reads a variable that is not set: the comment and ONE sentence with Tcl's words; with the variable set (the other cure) the next netlist holds the line and says nothing" \
    [list $a $b] [list [list "* NOT IN THIS NETLIST: F3 on var.sch. Its line cannot be worked out: Tcl says $ERR_VAR" 1 [nd_say {of var.sch} F3 var.sch $ERR_VAR]] {1 0 0 0}]

# ---------------------------------------------------------------------------
# ND4 (held): a line that is NO DEVICE's and fails the same way (a block of netlist commands
# that reads a variable that is not set, as the corner of the sky130 benches does in a session
# that has not read the PDK's settings; a thing with no pins) is written as ?, as before:
# no comment, no sentence, and its file says nothing
# ---------------------------------------------------------------------------
pcall xschem load $s_cmd
set n0 [nd_n]
set nl [nd_netlist]
check "ND4 held as it was: the line of a block of netlist commands and of a thing with no pins that fail the same way are written as ?, with no comment and no sentence; the netlist's file says nothing" \
    [list [nd_qlines $nl] [nd_marks $nl] [expr {[nd_n] - $n0}] [nd_fwhy $::nd_file]] {2 0 0 {}}

# ---------------------------------------------------------------------------
# ND5: several devices: ONE sentence with the count; a device with a stray brace among them
# is counted with them and shown with its value
# ---------------------------------------------------------------------------
pcall xschem load $s_mix
set n0 [nd_n]
set nl [nd_netlist]
check "ND5a two devices whose script fails and one with a stray brace on one sheet: a comment for each, and ONE sentence with the count that shows Tcl's words or the value for each" \
    [list [nd_marks $nl] [expr {[nd_n] - $n0}] [nd_msg] [pcall xschem get statusmsg]] \
    [list 3 1 "The netlist of mix.sch lacks 3 devices: FA on mix.sch (Tcl: $ERR_CMD), FB on mix.sch (Tcl: $ERR_VAR), RC1 on mix.sch (ns=3\}). The netlist line of each cannot be worked out: Tcl's words, or the value with a stray \{ or \}, are shown. Correct what each line reads (select the device and press q; $STEPS; or set the variable its symbol's format names), then netlist again. A comment in the netlist marks each place (search it for NOT IN THIS NETLIST); the simulator does not get these devices." \
      {The netlist lacks 3 devices: the line of each cannot be worked out (see the Command window)}]
pcall xschem load $s_five
set n0 [nd_n]
set nl [nd_netlist]
check "ND5b five such devices: five comments, ONE sentence: the count, the first three and `and 2 others`" \
    [list [nd_marks $nl] [expr {[nd_n] - $n0}] [string range [nd_msg] 0 [expr {[string first {. The netlist line} [nd_msg]] - 1}]]] \
    [list 5 1 "The netlist of five.sch lacks 5 devices: G1 on five.sch (Tcl: $ERR_CMD), G2 on five.sch (Tcl: $ERR_CMD), G3 on five.sch (Tcl: $ERR_CMD) and 2 others"]

# ---------------------------------------------------------------------------
# ND6: a device inside a block the netlist walks through is named with the block's sheet;
# ND7: a tool's own netlist (netlist -keep_symbols) holds the comment and says nothing
# ---------------------------------------------------------------------------
pcall xschem load $s_top
set n0 [nd_n]
set nl [nd_netlist]
check "ND6 a netlist that walks into a block with such a device: the comment is in the block's part, and ONE sentence names the top's sheet and the device with the block's sheet" \
    [list [nd_comment $nl FK1] [expr {[nd_n] - $n0}] [nd_msg]] \
    [list "* NOT IN THIS NETLIST: FK1 on blk.sch. Its line cannot be worked out: Tcl says $ERR_CMD" 1 [nd_say {of top.sch} FK1 blk.sch $ERR_CMD]]
set n0 [nd_n]
set nl [nd_netlist spice -keep_symbols]
check "ND7 a tool's own netlist of the same sheet (netlist -keep_symbols): the comment is in its file and no sentence is said" \
    [list [nd_marks $nl] [expr {[nd_n] - $n0}]] {1 0}

# ---------------------------------------------------------------------------
# ND8: the other formats. Spectre and Verilog hold the comment in their own comment form;
# VHDL joins a primitive's lines into one, so the ? goes first there and still reaches the
# compiler; tEDAx works nothing out. Each netlist that lacks the device says one sentence
# ---------------------------------------------------------------------------
pcall xschem load $s_other
set got {}
foreach {type lead} {spectre // verilog //} {
    set n0 [nd_n]
    set nl [nd_netlist $type]
    lappend got [list $type [expr {[nd_comment $nl F1] eq "$lead NOT IN THIS NETLIST: F1 on other.sch. Its line cannot be worked out: Tcl says $ERR_CMD"}] [expr {[nd_n] - $n0}]]
}
set n0 [nd_n]
set nl [nd_netlist vhdl]
set vl {}
foreach l [split $nl \n] { if {[string first {NOT IN THIS NETLIST} $l] >= 0} { set vl [string trim $l] } }
lappend got [list vhdl [expr {$vl eq "-- NOT IN THIS NETLIST: F1 on other.sch. Its line cannot be worked out: Tcl says $ERR_CMD ?"}] [expr {[nd_n] - $n0}]]
set n0 [nd_n]
set nl [nd_netlist tedax]
lappend got [list tedax [nd_marks $nl] [expr {[nd_n] - $n0}]]
check "ND8 the Spectre and Verilog netlists hold the comment in their own comment form; in VHDL, which joins a primitive's lines into one, the line is the comment and the ? ends it (the form the brace case has there); tEDAx has no comment; one sentence per netlist that lacks the device" \
    $got {{spectre 1 1} {verilog 1 1} {vhdl 1 1} {tedax 0 0}}

# ---------------------------------------------------------------------------
# ND8b (held from issue 1989): the VHDL text of a line that comes out as ? with a stray brace
# as its cause is what it was before this issue, byte for byte: the comment first, the ? in
# it; the SPICE netlist of the same sheet holds the comment and then the ?
# ---------------------------------------------------------------------------
pcall xschem load $s_rb
set nl [nd_netlist vhdl]
set vl {}
foreach l [split $nl \n] { if {[string first {NOT IN THIS NETLIST} $l] >= 0} { set vl $l } }
set nl [nd_netlist spice]
check "ND8b held: a device whose line comes out as ? because of a stray brace (a brace opened in one attribute, closed in another): its VHDL line is, byte for byte, the comment with the ? at its end, as before this issue; the SPICE netlist holds the comment, then the ?" \
    [list $vl [nd_comment $nl F1] [nd_comment $nl F1 1]] \
    [list "-- NOT IN THIS NETLIST: F1 on rb.sch. Its line cannot be worked out: the value of val, (opening brace)3, has a brace without its partner ? " \
          "* NOT IN THIS NETLIST: F1 on rb.sch. Its line cannot be worked out: the value of val, (opening brace)3, has a brace without its partner" ?]

# ---------------------------------------------------------------------------
# ND9 (held): a netlist written before this change reads as it did: the comment of a stray
# brace gives issue 1989's sentence, word for word; a comment of a user's own that holds
# the words `Tcl says` after the marker is no device
# ---------------------------------------------------------------------------
set old [file join $tmp old.spice]
set fp [open $old w]
puts $fp "** sch_path: x\n* NOT IN THIS NETLIST: RS1 on close.sch. Its line cannot be worked out: the value of ns, 3(closing brace), has a brace without its\n*+ partner\nR1 a b 1k\n* my note: NOT IN THIS NETLIST: Tcl says nothing here\n.end"
close $fp
check "ND9 held: a netlist written before this change (the comment of a stray brace) says what it said, and a user's own comment with the words in it is no device" \
    [list [nd_fwhy $old] [nd_fwhy $old brief]] \
    [list "The netlist old.spice lacks RS1 on close.sch: its netlist line cannot be worked out. The value of ns, 3\}, has a brace without its partner: look for a stray \{ or \} there (select RS1 on close.sch and press q; $STEPS), then netlist again. A comment in the netlist marks the place; the simulator does not get the device." \
      "The netlist lacks RS1: stray \{ or \} in ns (see the Command window)"]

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
