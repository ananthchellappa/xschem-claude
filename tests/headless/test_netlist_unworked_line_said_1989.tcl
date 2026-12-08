# Issue 1989: A DEVICE WHOSE NETLIST LINE CANNOT BE WORKED OUT IS SAID IN THE NETLIST AND AT IT.
#
# The netlist line of a sky130 resistor is worked out by Tcl from its attributes, as its texts
# are. A value with a brace that has no partner (ns=3} in the sheet's file, or set by a script)
# stopped that: the resistor had no line in the netlist, or a line `?`, and nothing was said.
# Now a comment stands where the line should be (it names the instance, the attribute and the
# value) and ONE sentence is said for the netlist, with a count when several devices are
# missing: in the Command window, on the terminal, on the status line (short), and over the
# ASE-L status bar when ASE-L asked for the netlist. A netlist that is right is as it was.
#
# Second pass (the reader's findings): THE NETLIST FILE IS ASKED. Nothing is kept in one
# xschem's memory: the comment travels with the file, and every door that uses a netlist
# reads it back (NU14 a new xschem, NU15 and NU16 another netlist of the sheet between, NU17
# the session window whose file it is and no other). The comment's writer and reader share
# one marker (NU12); the comment holds no brace and no quote, so the line breaker leaves the
# rest of the netlist as it is in the right one (NU13); a campaign and the export say it
# where the user looks (NU18).
#
# The rows read what a designer reads after the netlist: the netlist's file, the Command
# window's text (display arm), the status line, the line over the ASE-L status bar (display
# arm), and without a display the same sentence in ::netlist_unworked(msg), with
# ::netlist_unworked(count) the number said this session. Scratch sheets only; nothing of the
# tree is saved. Registered in hcases (no display) AND dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_netlist_unworked_line_said_1989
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
set tmp  [test_scratch nlunworked1989]
set have_x [expr {[llength [info commands winfo]] && [info exists ::env(DISPLAY)] && $::env(DISPLAY) ne {}}]

proc nu_slurp {p} { set f [open $p r] ; fconfigure $f -encoding iso8859-1 ; set d [read $f] ; close $f ; return $d }
proc nu_var {name} { if {[info exists ::$name]} { return [set ::$name] } ; return 0 }
proc nu_n {} { return [nu_var netlist_unworked(count)] }   ;# netlist sentences of the session
proc nu_t {} { return [nu_var text_unworked(count)] }      ;# the drawn texts' sentences (issue 1972)
proc nu_msg {} { if {[info exists ::netlist_unworked(msg)]} { return $::netlist_unworked(msg) } ; return {} }
## THE NETLIST FILE IS ASKED (pass 2): the sentence the file gives, or {}. The first cut kept a
## record per sheet in the memory of one xschem (netlist_unworked_why): asked there instead
proc nu_fwhy {nlfile {sheet {}}} {
    if {[llength [info commands netlist_unworked_file_why]]} { return [netlist_unworked_file_why $nlfile] }
    if {[llength [info commands netlist_unworked_why]]} { return [netlist_unworked_why $sheet] }
    return {}
}
## the long sentence, as the product says it; `what` is `of <sheet>` at the netlist and the
## netlist file's name where a file is asked
proc nu_say {what inst cell attr value} {
    return "The netlist $what lacks $inst on $cell: its netlist line cannot be worked out. The value of $attr, $value, has a brace without its partner: look for a stray \{ or \} there (select $inst on $cell and press q; a read-only sheet needs Edit > Make Editable first and File > Save after), then netlist again. A comment in the netlist marks the place; the simulator does not get the device."
}
## the sheet is drawn: an export works out every text with or without a display
proc nu_paint {} {
    global tmp have_x
    set svg [file join $tmp p.svg]
    catch {file delete $svg}
    pcall xschem unselect_all
    pcall xschem zoom_full
    pcall xschem print svg $svg
    if {$have_x} { pcall xschem redraw }
    update idletasks
}
proc nu_sheet {name lines {lib t}} {
    global tmp
    set f [file join $tmp lib $lib schematic $name]
    file mkdir [file dirname $f]
    set fp [open $f w]
    puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
    foreach l $lines { puts $fp $l }
    close $fp
    return $f
}
## one netlist of the sheet in the window; answers its text
proc nu_netlist {{type spice}} {
    global tmp nl_n
    set ::netlist_dir [file join $tmp nl]
    file mkdir $::netlist_dir
    set name nl[incr nl_n].$type
    pcall xschem set netlist_type $type
    pcall xschem set netlist_name $name
    pcall xschem netlist
    update idletasks
    set f [file join $::netlist_dir $name]
    set ::nu_file $f
    if {![file exists $f]} { return "NO NETLIST $name" }
    return [nu_slurp $f]
}
set nl_n 0
## how many lines of the netlist name the instance; how many of them are the comment
proc nu_lines {nl inst} {
    set n 0 ; set c 0
    foreach l [split $nl \n] {
        if {[string first $inst $l] < 0} continue
        incr n
        if {[string first {NOT IN THIS NETLIST} $l] >= 0} { incr c }
    }
    return [list $n $c]
}
## the comment that names the instance, whole: a long one is continued by the netlist's line
## breaker on lines that start `*+`. nu_after: the first line after it and its continuations
proc nu_comment {nl inst {after 0}} {
    set ls [split $nl \n]
    for {set i 0} {$i < [llength $ls]} {incr i} {
        set l [lindex $ls $i]
        if {[string first $inst $l] < 0 || [string first {NOT IN THIS NETLIST} $l] < 0} continue
        while {[string range [lindex $ls [expr {$i + 1}]] 0 1] eq {*+}} { incr i ; append l [string range [lindex $ls $i] 2 end] }
        if {$after} { return [lindex $ls [expr {$i + 1}]] }
        return $l
    }
    return {}
}
## how many lines of the Command window are this sentence (display arm)
proc nu_ciw {sentence} {
    if {![llength [info commands winfo]] || ![winfo exists .ciw.l.t]} { return - }
    set n 0
    foreach l [split [.ciw.l.t get 1.0 end] \n] { if {$l eq $sentence} { incr n } }
    return $n
}

## the libraries: the scratch sheets' own, the tree's sky130 primitives and devices
set fp [open [file join $tmp library.defs] w]
puts $fp "DEFINE t [file join $tmp lib]"
puts $fp "DEFINE sky130_fd_pr [file join $repo sky130A xschem_libs sky130_fd_pr]"
puts $fp "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $tmp library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set RES "C {sky130_fd_pr/res_high_po_0p35} %d 0 0 0 {name=%s\nL=0.35\nmodel=res_high_po_0p35\nspiceprefix=X\nmult=1 ns=%s}"
set CLOSE "3\\\}"
set OPEN "2*\\\{N"
set MID "a\\\}\\\{b"
## a device of the suite's own whose line is worked out in every format that evaluates one
file mkdir [file join $tmp lib fmtdev symbol]
set fp [open [file join $tmp lib fmtdev symbol fmtdev.sym] w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=resistor\nformat=\"tcleval(@name @pinlist \[expr 2 * @val \])\"\nspectre_format=\"tcleval(@name ( @pinlist ) resistor r=\[expr 2 * @val \])\"\nverilog_format=\"tcleval(assign #\[expr 2 * @val \] @@p = @@m ;)\"\nvhdl_format=\"tcleval(@@p <= @@m after \[expr 2 * @val \] ns;)\"\ntemplate=\"name=F1 val=3\"}\nV {}\nS {}\nE {}\nL 4 0 -30 0 30 {}\nB 5 -2.5 -32.5 2.5 -27.5 {name=p dir=inout}\nB 5 -2.5 27.5 2.5 32.5 {name=m dir=inout}"
close $fp
## a block that holds a resistor with the stray brace, and its symbol
file mkdir [file join $tmp lib blk symbol] [file join $tmp lib blk schematic]
set fp [open [file join $tmp lib blk symbol blk.sym] w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -20 -10 20 -10 {}"
close $fp
set fp [open [file join $tmp lib blk schematic blk.sch] w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
puts $fp [format $RES 0 RK1 $CLOSE]
puts $fp [format $RES 300 RK2 2]
close $fp

set s_right [nu_sheet right.sch [list [format $RES 0 RD1 3] [format $RES 300 RD2 2]]]
set s_close [nu_sheet close.sch [list [format $RES 0 RS1 $CLOSE] [format $RES 300 RD2 2]]]
set s_mid   [nu_sheet mid.sch   [list [format $RES 0 RM1 $MID] [format $RES 300 RD2 2]]]
set s_two   [nu_sheet two.sch   [list [format $RES 0 RA1 $CLOSE] [format $RES 300 RB1 $OPEN] [format $RES 600 RD2 2]]]
set s_five  [nu_sheet five.sch  [list [format $RES 0 RF1 $CLOSE] [format $RES 300 RF2 $CLOSE] [format $RES 600 RF3 $CLOSE] \
                                      [format $RES 900 RF4 $CLOSE] [format $RES 1200 RF5 $CLOSE]]]
set s_top   [nu_sheet top.sch   [list "C {t/blk} 0 0 0 0 {name=x1}" [format $RES 300 RT2 2]]]
set s_fmt   [nu_sheet fmt.sch   [list "C {t/fmtdev} 0 0 0 0 {name=F1 val=$CLOSE}" "C {t/fmtdev} 300 0 0 0 {name=F2 val=4}"]]
set s_fmtok [nu_sheet fmtok.sch [list "C {t/fmtdev} 0 0 0 0 {name=F1 val=3}" "C {t/fmtdev} 300 0 0 0 {name=F2 val=4}"]]
## a block of netlist commands whose line fails for another reason than a brace (issue 2012: a
## DEVICE's line that fails so is said now, test_netlist_device_line_said_2012; a line that is
## no device's is held as it was, row NU9)
file mkdir [file join $tmp lib cmdblk symbol]
set fp [open [file join $tmp lib cmdblk symbol cmdblk.sym] w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=netlist_commands\ntemplate=\"name=C1 only_toplevel=false\"\nformat=\"tcleval(.lib \[nu_no_such_command\] tt )\"}\nV {}\nS {}\nE {}\nL 4 0 0 20 0 {}"
close $fp
set s_other [nu_sheet other.sch [list "C {t/cmdblk} 0 0 0 0 {name=C1 only_toplevel=false}" "C {t/fmtdev} 300 0 0 0 {name=F2 val=4}"]]

if {$have_x && ![winfo exists .ciw.l.t]} { catch {ciw_create} }
set SAY_CLOSE [nu_say {of close.sch} RS1 close.sch ns "3\}"]
set BRIEF_CLOSE "The netlist lacks RS1: stray \{ or \} in ns (see the Command window)"
set COMMENT_CLOSE "* NOT IN THIS NETLIST: RS1 on close.sch. Its line cannot be worked out: the value of ns, 3(closing brace), has a brace without its partner"

# ---------------------------------------------------------------------------
# NU1: a sheet that is right: its netlist holds the resistor's lines and no comment of this
# kind, and nothing is said
# ---------------------------------------------------------------------------
pcall xschem load $s_right
nu_paint
set n0 [nu_n]
set nl [nu_netlist]
check "NU1 a resistor with ns=3: its three lines are in the netlist, no comment of this kind, no sentence, nothing kept for the sheet" \
    [list [nu_lines $nl RD1] [expr {[nu_n] - $n0}] [nu_fwhy $::nu_file $s_right]] {{3 0} 0 {}}

# ---------------------------------------------------------------------------
# NU2: ns of 3 and a closing brace (a brace without its partner, in the sheet's file): a comment where the line
# should be, and ONE sentence at the netlist. The sheet was drawn first: its own sentence
# (issue 1972) came then, and does not come again at the netlist
# ---------------------------------------------------------------------------
pcall xschem load $s_close
nu_paint
set n0 [nu_n] ; set t0 [nu_t]
set nl [nu_netlist]
check "NU2a the netlist of a resistor with ns=3\}: ONE line names it, the comment, which names the instance, the attribute and the value; the other resistor's two lines are there" \
    [list [nu_lines $nl RS1] [nu_comment $nl RS1] [nu_lines $nl RD2]] [list {1 1} $COMMENT_CLOSE {2 0}]
check "NU2b at that netlist ONE sentence is said: it names the sheet, the instance, the attribute, the value and the cure; the status line holds its short form; the sentence about the text that is not drawn (said when the sheet was drawn) does not come again" \
    [list [expr {[nu_n] - $n0}] [nu_msg] [pcall xschem get statusmsg] [expr {[nu_t] - $t0}]] [list 1 $SAY_CLOSE $BRIEF_CLOSE 0]
if {$have_x} {
    set at {}
    catch {set at [.ciw.l.t search -exact -- $SAY_CLOSE 1.0]}
    check "NU2c with a display the Command window holds that sentence, once, in its error colour" \
        [list [nu_ciw $SAY_CLOSE] [expr {$at ne {} && [lsearch -exact [.ciw.l.t tag names $at] error] >= 0}]] {1 1}
} else {
    puts "skip: NU2c the Command window holds the sentence once (no display on this arm)"
}
set f_close $::nu_file
set kept [nu_fwhy $f_close $s_close]
# ---------------------------------------------------------------------------
# NU3: the cure the sentence names is followed (the value made whole), then netlist again:
# the resistor's lines are back, nothing is said, and what was kept for the sheet is gone
# ---------------------------------------------------------------------------
pcall xschem setprop instance RS1 ns 3
set n0 [nu_n]
set nl [nu_netlist]
check "NU3 the netlist's file says what it lacks; after ns is made 3 (the cure the sentence names) the next netlist holds the resistor's three lines, no comment, says nothing, and its file says nothing" \
    [list [expr {$kept ne {}}] [nu_lines $nl RS1] [expr {[nu_n] - $n0}] [nu_fwhy $::nu_file $s_close]] {1 {3 0} 0 {}}
pcall xschem undo

# ---------------------------------------------------------------------------
# NU4: ns with a closing brace before an opening one (as many, but out of order): the line came out as `?`. The
# comment stands before it; the `?` is as it was
# ---------------------------------------------------------------------------
pcall xschem load $s_mid
nu_paint
set n0 [nu_n]
set nl [nu_netlist]
check "NU4 ns=a\}\{b: the comment names the instance, ns and the value, the line after it is the ? that was written before, and one sentence is said" \
    [list [nu_lines $nl RM1] [expr {[string first "the value of ns, a(closing brace)(opening brace)b," [nu_comment $nl RM1]] >= 0}] [nu_comment $nl RM1 1] [expr {[nu_n] - $n0}]] \
    {{1 1} 1 ? 1}

# ---------------------------------------------------------------------------
# NU5: several devices of one netlist: ONE sentence, with the count and each device's value
# ---------------------------------------------------------------------------
pcall xschem load $s_two
nu_paint
set n0 [nu_n]
set nl [nu_netlist]
check "NU5 two such resistors on one sheet: a comment for each, and ONE sentence with the count that names both with their values" \
    [list [nu_lines $nl RA1] [nu_lines $nl RB1] [expr {[nu_n] - $n0}] \
          [string range [nu_msg] 0 [expr {[string first {. The netlist line} [nu_msg]] - 1}]]] \
    [list {1 1} {1 1} 1 "The netlist of two.sch lacks 2 devices: RA1 on two.sch (ns=3\}), RB1 on two.sch (ns=2*\{N)"]
pcall xschem load $s_five
nu_paint
set n0 [nu_n]
set nl [nu_netlist]
check "NU6 five such resistors: five comments, ONE sentence: the count, the first three and `and 2 others`" \
    [list [regexp -all {NOT IN THIS NETLIST} $nl] [expr {[nu_n] - $n0}] \
          [string range [nu_msg] 0 [expr {[string first {. The netlist line} [nu_msg]] - 1}]]] \
    [list 5 1 "The netlist of five.sch lacks 5 devices: RF1 on five.sch (ns=3\}), RF2 on five.sch (ns=3\}), RF3 on five.sch (ns=3\}) and 2 others"]

# ---------------------------------------------------------------------------
# NU7: the resistor is in a block the netlist walks through. ONE sentence for the press: the
# netlist's, which names the block's sheet; the sentence about the text that is not drawn
# does not come at that press, and not at the way down either: one cause, one sentence (the
# netlist's entered the device and its value in issue 1972's record)
# ---------------------------------------------------------------------------
pcall xschem load $s_top
nu_paint
set n0 [nu_n] ; set t0 [nu_t]
set nl [nu_netlist]
set n1 [nu_n] ; set t1 [nu_t]
set said [nu_msg]
pcall xschem unselect_all
pcall xschem select instance x1
pcall xschem descend
nu_paint
set t2 [nu_t] ; set n2 [nu_n]
pcall xschem go_back
nu_paint
check "NU7 a netlist that walks into a block with such a resistor: the comment is in the block's part, ONE sentence (the netlist's) names the top's sheet and the resistor on the block's sheet, and the sentence about the text is not said at that press; the way down into the block and the way back say nothing more about that value" \
    [list [nu_lines $nl RK1] [expr {$n1 - $n0}] [expr {$t1 - $t0}] \
          [string range $said 0 [expr {[string first {: its netlist line} $said] - 1}]] [expr {$t2 - $t1}] [expr {$n2 - $n1}] [expr {[nu_t] - $t2}]] \
    [list {1 1} 1 0 "The netlist of top.sch lacks RK1 on blk.sch" 0 0 0]

# ---------------------------------------------------------------------------
# NU7b: a netlist a tool writes for itself (`netlist -keep_symbols`, as the OP save cards'
# scratch netlist right after ASE-L's own): its file holds the comment, nothing is said, and
# what is kept for the sheet is left alone
# ---------------------------------------------------------------------------
pcall xschem load $s_close
set nl [nu_netlist]
set n0 [nu_n]
set f_user $::nu_file
set kept0 [nu_fwhy $f_user $s_close]
set ::netlist_dir [file join $tmp nl]
pcall xschem set netlist_name tool.spice
pcall xschem netlist -keep_symbols -noalert
update idletasks
set tool [nu_slurp [file join $tmp nl tool.spice]]
check "NU7b a tool's own netlist of the same sheet (netlist -keep_symbols): the comment is in its file, no sentence is said a second time, and the user's netlist file says what it said" \
    [list [nu_lines $tool RS1] [expr {[nu_n] - $n0}] [expr {[nu_fwhy $f_user $s_close] eq $kept0 && $kept0 ne {}}]] {{1 1} 0 1}

# ---------------------------------------------------------------------------
# NU8: every netlist format that works a line out and has comments says it in its own comment
# form; tEDAx works nothing out; a sheet that is right has no such comment in any format
# ---------------------------------------------------------------------------
set got {}
pcall xschem load $s_fmt
foreach {type lead} {spice * spectre // verilog // vhdl --} {
    set n0 [nu_n]
    set nl [nu_netlist $type]
    set c [nu_comment $nl F1]
    lappend got [list $type [expr {[string first "$lead NOT IN THIS NETLIST: F1 on fmt.sch. Its line cannot be worked out: the value of val, 3(closing brace)," $c] == 0}] [expr {[nu_n] - $n0}]]
}
check "NU8a a device of the suite's own with a stray brace in val: the spice, spectre, Verilog and VHDL netlists each hold the comment in their own comment form, and each netlist says one sentence" \
    $got {{spice 1 1} {spectre 1 1} {verilog 1 1} {vhdl 1 1}}
set got {}
pcall xschem load $s_fmtok
foreach type {spice spectre verilog vhdl tedax} {
    set n0 [nu_n]
    set nl [nu_netlist $type]
    lappend got [list $type [regexp -all {NOT IN THIS NETLIST} $nl] [expr {[nu_n] - $n0}]]
}
check "NU8b the same device with val=3: no such comment and no sentence in any format" \
    $got {{spice 0 0} {spectre 0 0} {verilog 0 0} {vhdl 0 0} {tedax 0 0}}

# ---------------------------------------------------------------------------
# NU9 (held, not new): a line that is no device's (a block of netlist commands) and fails for
# ANOTHER reason (a command that is not there) is written as `?`, as before, with no comment
# and no sentence. A device's line that fails so is issue 2012's.
# ---------------------------------------------------------------------------
pcall xschem load $s_other
set n0 [nu_n]
set nl [nu_netlist]
check "NU9 held as it was: the line of a block of netlist commands whose script fails for another reason than a stray brace is written as ?, with no comment of this kind and no sentence" \
    [list [expr {[lsearch -exact [split $nl \n] ?] >= 0}] [regexp -all {NOT IN THIS NETLIST} $nl] [expr {[nu_n] - $n0}]] {1 0 0}

# ---------------------------------------------------------------------------
# NU10: the answer is the FILE's: a sheet's netlist file says what it lacks whatever was
# netlisted since, and the file of a sheet that is right says nothing
# ---------------------------------------------------------------------------
pcall xschem load $s_close
set nl [nu_netlist] ; set fc $::nu_file
set a [expr {[nu_fwhy $fc $s_close] ne {}}]
pcall xschem load $s_right
set nl [nu_netlist]
check "NU10 the netlist file of the sheet with the stray brace says it lacks the resistor, also after the netlist of another sheet that is right; that sheet's file says nothing" \
    [list $a [expr {[nu_fwhy $fc $s_close] ne {}}] [nu_fwhy $::nu_file $s_right]] {1 1 {}}

# ---------------------------------------------------------------------------
# NU12 (pass 2): ONE definition of the marker, shared by the comment's writer and its reader:
# with another marker the comment carries that one and the reader still finds the device
# ---------------------------------------------------------------------------
pcall xschem load $s_close
set have [llength [info commands netlist_unworked_marker]]
set mark0 [expr {$have ? [netlist_unworked_marker] : {no proc netlist_unworked_marker}}]
if {$have} { rename netlist_unworked_marker nu_marker_kept }
proc netlist_unworked_marker {} { return {LACKS A DEVICE HERE} }
set nl [nu_netlist]
set got [list [regexp -all {LACKS A DEVICE HERE} $nl] [regexp -all {NOT IN THIS NETLIST} $nl] [expr {[nu_fwhy $::nu_file $s_close] ne {}}]]
rename netlist_unworked_marker {}
if {$have} { rename nu_marker_kept netlist_unworked_marker }
set nl [nu_netlist]
check "NU12 the marker has one definition (the proc netlist_unworked_marker): with another one in its place the comment carries that one and not the old words, and the file's reader still finds the device; put back, the comment reads as before" \
    [list $mark0 $got [regexp -all {NOT IN THIS NETLIST} $nl]] {{NOT IN THIS NETLIST} {1 0 1} 1}

# ---------------------------------------------------------------------------
# NU13 (pass 2): the comment holds no brace and no quote, so the line breaker's switch is left
# as it was found: the netlist with the comment differs from the right one in the device's
# lines ALONE (a long line with a quoted expression follows the resistor)
# ---------------------------------------------------------------------------
set LONGV "'1k[string repeat { + 1} 80]'"
set s_long [nu_sheet long.sch [list [format $RES 0 RS1 $CLOSE] \
    "C {devices/res} 600 0 0 0 {name=R9 value=\"$LONGV\" m=1}" [format $RES 300 RD2 2] \
    "C {devices/res} 900 0 0 0 {name=R8 value=\"$LONGV\" m=1}"]]
pcall xschem load $s_long
set bad [nu_netlist]
pcall xschem setprop instance RS1 ns 3
set good [nu_netlist]
pcall xschem undo
proc nu_others {nl} {
    set o {} ; set skip 0
    foreach l [split $nl \n] {
        ## the device's own lines: the comment with its continuation lines, and the lines that name it
        if {[string first {NOT IN THIS NETLIST} $l] >= 0} { set skip 1 ; continue }
        if {$skip && [string match {\*+*} $l]} { continue }
        set skip 0
        if {[string first RS1 $l] >= 0} { continue }
        lappend o $l
    }
    return $o
}
set cm {}
set take 0
foreach l [split $bad \n] {
    if {[string first {NOT IN THIS NETLIST} $l] >= 0} { set take 1 ; append cm $l ; continue }
    if {$take && [string match {\*+*} $l]} { append cm $l ; continue }
    set take 0
}
check "NU13 the comment holds no brace and no quote, and the netlist with it differs from the netlist of the same sheet made right in the resistor's own lines alone (two long lines with a quoted expression follow it)" \
    [list [expr {$cm ne {}}] [regexp -all {[{}']} $cm] [expr {[nu_others $bad] eq [nu_others $good]}] [expr {[llength [nu_others $good]] > 6}]] {1 0 1 1}

# ---------------------------------------------------------------------------
# NU14 (pass 2): A NEW XSCHEM has the netlist's file and nothing in memory: the file is asked,
# and it gives the whole sentence, with the file's name
# ---------------------------------------------------------------------------
pcall xschem load $s_close
set nl [nu_netlist] ; set fc $::nu_file
foreach v {netlist_unworked_last netlist_unworked netlist_unworked_seen} { catch {array unset ::$v} ; catch {unset ::$v} }
check "NU14 with nothing left in this xschem's memory (what a new xschem has) the netlist's file still says what it lacks, in the whole sentence, which names the file" \
    [nu_fwhy $fc $s_close] [nu_say [file tail $fc] RS1 close.sch ns "3\}"]

# ---------------------------------------------------------------------------
# NU15 (pass 2): ANOTHER NETLIST OF THE SAME SHEET into another file and another form (tEDAx:
# the resistor has no line there, so no comment) does not end what the first file says
# ---------------------------------------------------------------------------
pcall xschem load $s_close
set nl [nu_netlist] ; set fc $::nu_file
set nl2 [nu_netlist tedax]
pcall xschem set netlist_type spice
check "NU15 after another netlist of the same sheet into another file in a form with no comment, the first netlist's file still says it lacks the resistor, and the other file says nothing" \
    [list [regexp -all {NOT IN THIS NETLIST} $nl2] [expr {[nu_fwhy $fc $s_close] ne {}}] [nu_fwhy $::nu_file $s_close]] {0 1 {}}

# ---------------------------------------------------------------------------
# NU19 (pass 3): THE MARKER COUNTS ONLY IN A COMMENT OF THE NETLISTER'S OWN SHAPE (the whole
# line, as netlist_unworked_note() writes it). A user's own comment with the words, a title
# line with them, and the netlister's very words after a device on its line make no netlist
# lack a device; the real comment does
# ---------------------------------------------------------------------------
proc nu_put {name text} {
    global tmp
    set f [file join $tmp nl $name]
    set fp [open $f w] ; puts -nonewline $fp $text ; close $fp
    return $f
}
pcall xschem load $s_right
set nlr [nu_netlist]
set f1 [nu_put user.spice "* the load is NOT IN THIS NETLIST: it comes with the bench\n$nlr"]
set f2 [nu_put title.spice ".title what is NOT IN THIS NETLIST: the load\n$nlr"]
set f3 [nu_put value.spice "R77 a b 1k \$ NOT IN THIS NETLIST: R77 on x.sch. Its line cannot be worked out: a brace in it has no partner\n$nlr"]
pcall xschem load $s_close
set nlc [nu_netlist]
check "NU19 a right netlist with a user's own comment that holds the words, with a title line that holds them, and with the netlister's words after a device on its line lacks nothing; the netlist with the netlister's own comment lacks its resistor" \
    [list [nu_fwhy $f1] [nu_fwhy $f2] [nu_fwhy $f3] [expr {[nu_fwhy $::nu_file $s_close] eq [nu_say [file tail $::nu_file] RS1 close.sch ns "3\}"]}]] {{} {} {} 1}

# ---------------------------------------------------------------------------
# NU20 (pass 3): the doors ask at every change of a status, so a file is READ once per state
# of the file (its name, time and size): asked again with none of them moved it is not read
# again; when its time moves it is
# ---------------------------------------------------------------------------
set f5 [nu_put memo.spice $nlc]
set a1 [expr {[nu_fwhy $f5] ne {}}]
set t5 [file mtime $f5]
## the same size and the same time, other bytes: the comment's marker made unreadable
set fp [open $f5 w] ; puts -nonewline $fp [string map {{NOT IN THIS NETLIST} {not in this netlist}} $nlc] ; close $fp
file mtime $f5 $t5
set a2 [expr {[nu_fwhy $f5] ne {}}]
file mtime $f5 [expr {$t5 + 7}]
check "NU20 a netlist file is read once per state of the file: asked again with its time and size as they were the answer is the one remembered; with its time moved the file is read again" \
    [list $a1 [expr {[file size $f5] == [string length $nlc]}] $a2 [nu_fwhy $f5]] {1 1 1 {}}

# ---------------------------------------------------------------------------
# NU11 (display): ASE-L asked for the netlist. The sentence stands over the session window's
# status bar as a notice (the status word is the run's, no error), through a run that starts
# and ends, wrapped inside the window; the next netlist that holds every device takes it down
# ---------------------------------------------------------------------------
proc nu_seen {w} {
    update idletasks
    if {![winfo exists $w] || ![winfo ismapped $w]} { return NOT-SHOWN }
    set top [winfo toplevel $w]
    set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
    if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { return OUT-OF-ITS-WINDOW }
    if {[winfo rooty $w] < 0 || [winfo rooty $w] + [winfo height $w] > [winfo screenheight $w]} { return OFF-SCREEN }
    if {[winfo rootx $w] < 0 || [winfo rootx $w] + [winfo width $w] > [winfo screenwidth $w]} { return OFF-SCREEN }
    if {[winfo reqwidth $w] > [winfo width $top]} { return NOT-WRAPPED }
    return [$w cget -text]
}
if {!$have_x || ![llength [info commands ase::ui::do_netlist_recreate]]} {
    puts "skip: NU11 the sentence stands over the ASE-L status bar (it needs the session window: no display on this arm)"
} else {
    set f [nu_sheet bench.sch [list [format $RES 0 RS1 $CLOSE] [format $RES 300 RD2 2]] bench]
    ## a library of its own for the bench: <tmp>/alib/bench/schematic/bench.sch
    set alib [file join $tmp alib]
    file mkdir [file join $alib bench schematic]
    file rename -force $f [file join $alib bench schematic bench.sch]
    set fp [open [file join $tmp library.defs] a] ; puts $fp "DEFINE alib $alib" ; close $fp
    catch {library_registry_reload}
    set ::XSCHEM_LIBRARY_DEFS [file join $tmp library.defs]
    set bench [file join $alib bench schematic bench.sch]
    pcall xschem load $bench
    ## at the netlist the Command window names the sheet; over the status bar the netlist's FILE is asked
    set want_ciw [nu_say {of bench.sch} RS1 bench.sch ns "3\}"]
    set want [nu_say bench.spice RS1 bench.sch ns "3\}"]
    library_new_view alib bench ngspice_state1 ngspice_state1
    set gkey [ase::session_key alib bench ngspice_state1]
    ase::session_open $gkey [file normalize [xschem cellview_path alib/bench ngspice_state1]]
    set st [ase::session_state $gkey]
    dict set st rundir [file join $tmp arun]
    dict set st analyses {{type op enabled 1}}
    ase::session_update $gkey $st
    ase::open_state alib bench ngspice_state1
    update
    set gtop [ase::ui::window_for $gkey]
    ase::ui::design_window $gkey
    update
    set n0 [nu_n] ; set t0 [nu_t]
    set nl [ase::ui::do_netlist_recreate $gkey]
    update
    set once [list [expr {[nu_n] - $n0}] [expr {[nu_t] - $t0}] [nu_ciw $want_ciw]]
    set a [nu_seen $gtop.why]
    set sa [$gtop.status.stat cget -text]
    ase::ui::set_status $gkey running ; update ; set b [nu_seen $gtop.why]
    ase::ui::set_status $gkey ok ; update ; set c [nu_seen $gtop.why]
    ase::ui::set_status $gkey idle ; update
    ## NU22 (pass 3): CAMPAIGN RESULTS READS WHAT THE USER READS. A campaign of two points on the
    ## disk (its index and its deck, which holds the comment as the netlist does): the line
    ## above the table ends with the sentence, wrapped inside the window
    set cdir [file join $tmp arun campaign]
    file mkdir $cdir
    file copy -force [file join $tmp arun bench.spice] [file join $cdir deck.spice]
    set fp [open [file join $cdir index.tsv] w]
    puts $fp "# ASE-L campaign index -- one row per point, run or not\n# a '-' in exit or raw means that point produced nothing\nshard\ttemp\texit\traw\nshard-0001\t27\t0\tshard-0001/bench_ase.raw\nshard-0002\t60\t0\tshard-0002/bench_ase.raw"
    close $fp
    proc nu_resline {} {
        global gtop gkey
        catch {destroy $gtop.campres}
        catch {ase::ui::campaign_results $gkey}
        update
        if {![winfo exists $gtop.campres.run]} { return NO-RESULTS-LINE }
        set w $gtop.campres.run
        set fits [expr {[winfo reqwidth $w] <= [winfo width [winfo toplevel $w]] && [winfo rootx $w] >= 0 &&
                        [winfo rootx $w] + [winfo width $w] <= [winfo screenwidth $w]}]
        return [list [$w cget -text] $fits]
    }
    set RESWORDS "The netlist lacks RS1 on bench.sch (a brace without its partner in ns): these points ran without it."
    set r1 [nu_resline]
    ## NU17 (pass 2): TWO MORE SESSION WINDOWS ON THE BENCH. One on the same run directory, opened
    ## now: its netlist file lacks the resistor and it says so at its opening. One with a run
    ## directory of its own and no netlist: no such notice, also beside a red status
    proc nu_session {name rundir} {
        library_new_view alib bench $name $name
        set k [ase::session_key alib bench $name]
        ase::session_open $k [file normalize [xschem cellview_path alib/bench $name]]
        set st [ase::session_state $k]
        dict set st rundir $rundir
        dict set st analyses {{type op enabled 1}}
        ase::session_update $k $st
        ase::open_state alib bench $name
        update
        return $k
    }
    set k2 [nu_session ngspice_state2 [file join $tmp arun]]
    set open2 [nu_seen [ase::ui::window_for $k2].why]
    set k3 [nu_session ngspice_state3 [file join $tmp arun3]]
    set top3 [ase::ui::window_for $k3]
    set open3 [nu_seen $top3.why]
    ase::ui::set_status $k3 fail ; update ; set fail3 [nu_seen $top3.why]
    ase::ui::set_status $k3 idle ; update
    check "NU17 a second session window on the same run directory says the sentence at its opening; a third with a run directory of its own and no netlist shows no such line, also with its status red" \
        [list [expr {$open2 eq $want ? 1 : $open2}] $open3 $fail3] {1 NOT-SHOWN NOT-SHOWN}
    ## NU16 (pass 2): `Run` OF A NETLIST WRITTEN EARLIER. What a run does to the status asks the
    ## session's netlist FILE: (1) with nothing left in this xschem's memory (a new xschem);
    ## (2) after another netlist of the same sheet into another file. And `Run` says the
    ## sentence in the Command window (ase::ui::do_run_existing asks the same file)
    foreach v {netlist_unworked_last netlist_unworked_seen} { catch {array unset ::$v} }
    ase::ui::set_status $gkey running ; update ; set w1 [nu_seen $gtop.why]
    ase::ui::set_status $gkey idle ; update
    set lw {}
    catch {set lw [ase::ui::netlist_lacks_why $gkey]}
    set ::netlist_dir [file join $tmp other] ; file mkdir $::netlist_dir
    pcall xschem set netlist_type tedax
    pcall xschem set netlist_name other.tdx
    pcall xschem netlist
    pcall xschem set netlist_type spice
    pcall xschem set netlist_name {}
    update idletasks
    ase::ui::set_status $gkey running ; update ; set w2 [nu_seen $gtop.why]
    ase::ui::set_status $gkey idle ; update
    check "NU16 a run of the netlist written earlier (the status goes to running): the sentence stands over the status bar with nothing left in memory, and after another netlist of the same sheet into another file; the Run door asks the same file for its line in the Command window" \
        [list [expr {$w1 eq $want ? 1 : $w1}] [expr {$lw eq $want}] [expr {[string first netlist_lacks_why [info body ase::ui::do_run_existing]] >= 0}] [expr {$w2 eq $want ? 1 : $w2}]] {1 1 1 1}
    ## NU18 (pass 2): A CAMPAIGN AND Export for Optimizer SAY IT WHERE THE USER LOOKS: the Campaign
    ## form's note holds a campaign: line; the words of the Campaign Results line and of the
    ## export's last line (read in their own windows by NU22 and NU21, pass 3)
    catch {ase::ui::camp_cancel $gkey}
    catch {ase::ui::campaign_dialog $gkey}
    update
    set note {}
    catch {set note [$gtop.camp.note cget -text]}
    set cl [lsearch -inline -glob [split $note \n] {campaign: the netlist lacks RS1 on bench.sch*}]
    set nf [file join $tmp arun bench.spice]
    set r {} ; set e {}
    catch {set r [netlist_unworked_file_why $nf results]}
    catch {set e [netlist_unworked_file_why $nf export]}
    set campok [list [expr {$cl ne {}}] [string match {*lacks RS1 on bench.sch*without it*} $r] [string match {*lacks RS1 on bench.sch*without it*} $e]]
    ## NU21 (pass 3): Export for Optimizer ASKS THE DECK IT EXPORTED. (1) The sheet made right in
    ## memory while the session's netlist file still lacks the resistor: the exported deck
    ## holds every device and the export's last line says nothing of a missing one
    rename ::ase::echo ::ase::echo_nu
    proc ::ase::echo {msg args} { lappend ::nu_said $msg ; catch {::ase::echo_nu $msg {*}$args} }
    catch {rename ::tk_chooseDirectory ::tk_chooseDirectory_nu}
    proc ::tk_chooseDirectory {args} { return $::nu_expdir }
    proc nu_export {dir} {
        global gkey tmp
        set ::nu_expdir [file join $tmp $dir] ; file delete -force $::nu_expdir ; file mkdir $::nu_expdir
        set ::nu_said {}
        catch {ase::ui::optexport $gkey}
        update
        set marks 0
        foreach f [glob -nocomplain -directory $::nu_expdir *] {
            if {[file isfile $f] && [file size $f] < 2000000 && [string first {NOT IN THIS NETLIST} [nu_slurp $f]] >= 0} { incr marks }
        }
        return [list [expr {[llength [lsearch -all -glob $::nu_said {ase: exported for optimizer to *}]]}] $marks [lindex $::nu_said end]]
    }
    xschem setprop instance RS1 ns 3
    set x1 [nu_export exp1]
    xschem undo
    ## the cure, then Netlist > Recreate again
    xschem setprop instance RS1 ns 3
    set nl2 [ase::ui::do_netlist_recreate $gkey]
    update
    set d [nu_seen $gtop.why]
    set note2 {}
    catch {set note2 [$gtop.camp.note cget -text]}
    catch {ase::ui::camp_cancel $gkey}
    check "NU18 with the Campaign form open its note holds a line that names the resistor and the cure; the words of the Campaign Results line and of the export's last line come from the same reader (NU22 and NU21 read them in their windows); after the cure and the next Recreate the form's line is gone" \
        [list $campok [lsearch -glob [split $note2 \n] {campaign: the netlist lacks*}]] {{1 1 1} -1}
    xschem undo
    ## NU22, second half: the session's netlist was written since and is right; the line follows
    ## the campaign's OWN deck (the points ran without the resistor); with a deck that holds
    ## every device the words are gone
    set r2 [nu_resline]
    file copy -force [file join $tmp arun bench.spice] [file join $cdir deck.spice]
    set r3 [nu_resline]
    catch {destroy $gtop.campres}
    check "NU22 Campaign Results of a campaign whose deck lacks the resistor: the line above the table ends with the sentence, wrapped inside the window; it still does after the session's netlist was written anew and right; with a deck that holds every device the words are gone" \
        [list [string match "The run written *: 2 of 2 points ran, 0 failed. $RESWORDS" [lindex $r1 0]] [lindex $r1 1] \
              [string match "*$RESWORDS" [lindex $r2 0]] [string match {The run written *: 2 of 2 points ran, 0 failed.} [lindex $r3 0]]] {1 1 1 1}
    ## NU21 (2): the reverse. The session's netlist file is right (the Recreate above); the sheet
    ## holds the stray brace again: the exported deck lacks the resistor, and the LAST line of
    ## the export says so
    set x2 [nu_export exp2]
    rename ::ase::echo {} ; rename ::ase::echo_nu ::ase::echo
    rename ::tk_chooseDirectory {} ; catch {rename ::tk_chooseDirectory_nu ::tk_chooseDirectory}
    check "NU21 Export for Optimizer asks the deck it exported: with the sheet right and the session's netlist file still lacking the resistor the export is made, its deck holds no such comment and its last line is not about a missing device; with the session's file right and the sheet holding the stray brace the deck holds the comment and the LAST line is the sentence" \
        [list [lrange $x1 0 1] [string match {*the netlist lacks*} [lindex $x1 2]] [lrange $x2 0 1] [lindex $x2 2]] \
        [list {1 0} 0 {1 1} "ase: Export for Optimizer: the netlist lacks RS1 on bench.sch (a brace without its partner in ns): the exported circuit is without it. Correct the value, save the sheet and export again."]
    check "NU11 ASE-L's Netlist > Recreate of a bench with such a resistor: the netlist is written, ONE sentence is said for the press (one netlist sentence, none about the text, once in the Command window), the status word is no error, the sentence stands over the status bar (wrapped, inside the window), through a run that starts and one that ends; after the cure and the next Recreate it is down" \
        [list [expr {$nl ne {} && [file exists $nl]}] $once $sa [expr {$a eq $want ? 1 : $a}] [expr {$b eq $a}] [expr {$c eq $a}] [expr {$nl2 ne {}}] $d] \
        {1 {1 0 1} {Status: Ready} 1 1 1 1 NOT-SHOWN}
}

} err]} { puts "FATAL: $err\n$::errorInfo" ; incr fail }

if {$fail} { puts "RESULT: $fail FAILED, $npass passed" } \
else { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" }
exit [expr {$fail ? 1 : 0}]
