# test_count_ceiling_2153.tcl -- issue 2153 (doc/claude/issues/2153-*.md):
#
#   A COUNT THE NETLIST WRITES OUT HAS A CEILING. A sky130 resistor's `ns` is netlisted as
#   that many devices in a chain. The limits kept it a whole number of at least 1 and
#   nothing bounded it from above: `ns 1e30` was taken, and the next netlist did not end.
#   The limits table now states a ceiling for it, and the resistors' own rule (the one in
#   force with no workarea) states the same number. A count above it is corrected on every
#   road that corrects a count below the minimum, with one sentence that names both ends.
#
#   T*  the ceiling is stated once in the table and once in the resistors' own rule: the same
#   A*  the typed `xschem setprop instance <name> ns <value>`
#   B*  the whole-string form (`allprops`), the road of the property form's OK
#   C*  a count above the ceiling that came with the file: not touched, and named
#   H*  what the form's hover line says a count may be
#   N*  the neighbours, as before: a count rule without a ceiling, an attribute with no
#       rule, a finger count
#   F*  the property form itself (a display)
#   D*  what a load, a reload, a way down and a second tab SAY of counts above the ceiling
#       in a file, and how many lines: one, three, four and 300 devices (no flood: from the
#       fourth device on that breaks the same rule, one closing line with a count)
#
# NO ROW MAKES A NETLIST: a sheet with such a count is never netlisted here. The rules are
# loaded by sourcing the library's own files. Rows read the attribute after the command,
# the answer, the sentence, and what `u` takes back. Groups A to C run twice: under the
# resistors' own rule, and under the workarea's limits table.
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R11-W-fix.md.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}
proc pcall {args} { if {[catch {uplevel #0 $args} r]} { return "raised: $r" } ; return $r }

set no_recent_files 1
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set scratch [test_scratch count_ceiling_2153]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
set LIB [file join $repo sky130A xschem_libs sky130_fd_pr]

# THE FIXTURE: a library of its own with one bench: two sky130 resistors, a third whose
# count came with the file above the ceiling, and a plain resistor. Nothing of it is ever
# saved by a row, and the bench is never netlisted.
set fp [open [file join $scratch library.defs] w]
puts $fp "DEFINE alib [file join $scratch alib]"
puts $fp "DEFINE sky130_fd_pr $LIB"
puts $fp "DEFINE devices [file join $repo xschem_library devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set RES "C {sky130_fd_pr/res_high_po_0p35} %d 0 0 0 {name=%s\nL=1\nmodel=res_high_po_0p35\nspiceprefix=X\nmult=1 ns=%s}"
file mkdir [file join $scratch alib bench schematic]
set bench [file join $scratch alib bench schematic bench.sch]
set fp [open $bench w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n[format $RES 0 RS1 2]\n[format $RES 300 RD2 2]\n[format $RES 900 RF5 5000]\nC {devices/res.sym} 600 0 0 0 {name=R9 value=1k}"
close $fp
# sheets with N resistors whose count is above the ceiling in the file, a block that holds
# four of them and a top sheet that holds the block (rows D). Never netlisted, never saved.
set HDR "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
set RESXY "C {sky130_fd_pr/res_high_po_0p35} %d %d 0 0 {name=%s\nL=1\nmodel=res_high_po_0p35\nspiceprefix=X\nmult=1 ns=%s}"
proc mk {cell n val} {
    set d [file join $::scratch alib $cell schematic] ; file mkdir $d
    set f [file join $d $cell.sch] ; set fp [open $f w] ; puts $fp $::HDR
    for {set i 0} {$i < $n} {incr i} { puts $fp [format $::RESXY [expr {($i%30)*150}] [expr {($i/30)*200}] RA$i $val] }
    close $fp
    return $f
}
set f1 [mk b1 1 5000] ; set f3 [mk b3 3 5000] ; set f4 [mk b4 4 5000] ; set f300 [mk b300 300 5000]
mk blk 4 5000
file mkdir [file join $scratch alib blk symbol]
set fp [open [file join $scratch alib blk symbol blk.sym] w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nB 5 -10 -10 10 10 {}"
close $fp
file mkdir [file join $scratch alib top schematic]
set ftop [file join $scratch alib top schematic top.sch]
set fp [open $ftop w]
puts $fp "$HDR\nC {alib/blk} 0 0 0 0 {name=x1}\n[format $RESXY 300 0 RT1 2]"
close $fp
set have_res [file exists [file join $LIB res_high_po_0p35 symbol res_high_po_0p35.sym]]

# what the Command window is told (a display) and what the rule says
set ::told {}
if {[llength [info commands ::ciw_echo]]} {
    rename ::ciw_echo ::s2153_real_echo
    proc ::ciw_echo {line {tag {}}} { lappend ::told [list $tag $line] ; catch {::s2153_real_echo $line $tag} ; return }
}
proc ns {inst} { return [pcall xschem getprop instance $inst ns] }
# a typed command: {raised-or-not answer}
proc typed {args} { set rc [catch {uplevel #0 $args} r] ; return [list $rc $r] }
# what a command that did its work answers: the instance's name; with the session log on
# (--logdir) it answers nothing (older: issue 2062, Limits)
set LOGON 0 ; catch {set LOGON [expr {[xschem get actionlog_filename] ne {}}]}
proc done {name} { return [list 0 [expr {$::LOGON ? {} : $name}]] }
# the rule's sentence for a count: both ends named, in one form of words
proc S {inst val set} { return "$inst (res_high_po_0p35): ns=$val must be a whole number from 1 to 1000; ns set to $set" }
# the whole-string form with <tok> set to <val>
proc allprops {inst tok val} {
    set p [xschem getprop instance $inst]
    return [typed xschem setprop instance $inst allprops [xschem subst_tok $p $tok $val]]
}
proc nsrule {cell model} {
    set d [devlim::spec $cell $model]
    if {![llength $d]} { return {} }
    foreach r [dict get $d rules] { if {[lindex $r 0] eq {ns}} { return $r } }
    return {}
}

if {!$have_res} {
    puts "skip: T1-F3 the sky130 resistor symbols are not in this tree"
} else {
pcall xschem load $bench

# ---- T: the ceiling, stated twice, is one number ---------------------------------------------
group T {
    uplevel #0 [list source [file join $LIB sky130_res.tcl]]
    set fd [open [file join $LIB sky130_geometry_limits.txt] r] ; set txt [read $fd] ; close $fd
    set tab {}
    regexp -line {^res_\*\s+ns\s+count\s+1\s+([0-9]+)\s} $txt -> tab
    set fd [open [file join $LIB README.md] r] ; set readme [read $fd] ; close $fd
    set doc {}
    regexp {`ns` is kept a whole number from 1 to ([0-9]+):} $readme -> doc
    check "T1 the limits table states a ceiling for the resistors' count, the resistors' own rule and the library's README state the same number, and it is the 1000 the user chose" \
        [list $tab [lindex [nsrule res_high_po_0p35 res_high_po_0p35] 2] $doc] {1000 1000 1000}
}

foreach phase {own table} {
    if {$phase eq {table}} { uplevel #0 [list source [file join $LIB sky130_limits.tcl]] }
    set P [expr {$phase eq {own} ? {own rule} : {table}}]
    pcall xschem load $bench

    # ---- A: the typed command ----------------------------------------------------------------
    group A-$phase {
        check "A0/$P the rule in force for the resistor is a count from 1 to the ceiling ([expr {$phase eq {own} ? {the resistors' own rule, no workarea} : {the workarea's limits table}}])" \
            [list [nsrule res_high_po_0p35 res_high_po_0p35] [expr {[llength [info commands ::sky130_limits::spec]] > 0}]] \
            [list {ns 1 1000 {} count} [expr {$phase eq {table}}]]
        set ::devlim::last {}
        set r [typed xschem setprop instance RD2 ns 1001]
        check "A1/$P typed `xschem setprop instance RD2 ns 1001`: corrected to the ceiling, with one sentence that names both ends, and the instance's name as the answer" \
            [list $r [ns RD2] $::devlim::last] [list [done RD2] 1000 [list [S RD2 1001 1000]]]
        pcall xschem setprop instance RD2 ns 2
        set ::devlim::last {}
        set r [typed xschem setprop instance RD2 ns 1e30]
        check "A2/$P the card's value, `ns 1e30`: the attribute reads 1000, not a number of 31 digits" \
            [list $r [ns RD2] $::devlim::last] [list [done RD2] 1000 [list [S RD2 1e30 1000]]]
        pcall xschem setprop instance RD2 ns 2
        set ::devlim::last {}
        set r [typed xschem setprop instance RD2 ns 9999999999999999999999]
        check "A3/$P a count written out in 22 digits: 1000" \
            [list $r [ns RD2] $::devlim::last] [list [done RD2] 1000 [list [S RD2 9999999999999999999999 1000]]]
        set ::devlim::last {}
        set r [typed xschem setprop instance RD2 ns 999]
        set r2 [typed xschem setprop instance RD2 ns 1000]
        check "A4/$P 999 and the ceiling itself are taken as typed, and nothing is said" \
            [list $r $r2 [ns RD2] $::devlim::last] [list [done RD2] [done RD2] 1000 {}]
        pcall xschem setprop instance RD2 ns 4
        pcall xschem setprop instance RD2 ns 5000
        set a [ns RD2]
        pcall xschem undo
        check "A5/$P the correction is in the edit's own undo step: after `ns 4` and `ns 5000` (stored as 1000) one `u` gives 4 back" \
            [list $a [ns RD2]] {1000 4}
        set ::devlim::last {}
        set r [typed xschem setprop instance RD2 ns 0]
        check "A6/$P below the minimum the sentence is the same sentence: both ends named, `ns set to 1`" \
            [list $r [ns RD2] $::devlim::last] [list [done RD2] 1 [list [S RD2 0 1]]]
        set ::devlim::last {}
        set r [typed xschem setprop instance RD2 ns 2.5]
        check "A7/$P a number that is not whole: rounded, the same form of words" \
            [list $r [ns RD2] $::devlim::last] [list [done RD2] 3 [list [S RD2 2.5 3]]]
        set m0 [pcall xschem get modified]
        set r [typed xschem setprop instance RD2 ns abc]
        set r2 [typed xschem setprop instance RD2 ns 1e400]
        check "A8/$P what is no number is still not taken by the typed command (issue 2062), and its sentence names both ends too; a number too large to hold is no number" \
            [list $r $r2 [ns RD2] [expr {[pcall xschem get modified] eq $m0}]] \
            [list [list 1 "xschem setprop: the value was not taken. RD2 (res_high_po_0p35): ns=abc must be a whole number from 1 to 1000. ns is still 3 and nothing was changed"] \
                  [list 1 "xschem setprop: the value was not taken. RD2 (res_high_po_0p35): ns=1e400 must be a whole number from 1 to 1000. ns is still 3 and nothing was changed"] 3 1]
        set r [typed xschem setprop -fast instance RD2 ns 7000]
        set a [ns RD2]
        set r2 [typed xschem setprop -fastundo instance RD2 ns 8000]
        check "A9/$P the -fast and -fastundo forms correct the same way (neither raises)" [list [lindex $r 0] $a [lindex $r2 0] [ns RD2]] {0 1000 0 1000}
    }

    # ---- B: the whole-string form (the road of the property form's OK) --------------------------
    group B-$phase {
        pcall xschem setprop instance RD2 ns 7
        set ::devlim::last {}
        set r [allprops RD2 ns 5000]
        set a [ns RD2]
        pcall xschem undo
        check "B1/$P `xschem setprop instance RD2 allprops {... ns=5000}`: corrected to the ceiling with the sentence, the instance's name as the answer, and one `u` gives the count before back" \
            [list $r $a $::devlim::last [ns RD2]] [list [done RD2] 1000 [list [S RD2 5000 1000]] 7]
        set ::devlim::last {}
        set r [allprops RD2 ns 1e30]
        check "B2/$P the card's value on this road: 1000" [list $r [ns RD2] $::devlim::last] [list [done RD2] 1000 [list [S RD2 1e30 1000]]]
        pcall xschem setprop instance RD2 ns 7
        set ::devlim::last {}
        set r [allprops RD2 ns abc]
        check "B3/$P what is no number is put back to what the attribute held, as before, and the sentence names both ends" \
            [list $r [ns RD2] $::devlim::last] [list [done RD2] 7 [list [S RD2 abc 7]]]
    }

    # ---- C: a count above the ceiling that came with the file ---------------------------------
    group C-$phase {
        set ::devlim::last {}
        set a [ns RF5]
        set r [typed xschem setprop instance RF5 L 2]
        check "C1/$P a count above the ceiling that came with the file is as the file has it after the load, and an edit of another attribute leaves it and says nothing" \
            [list $a $r [ns RF5] [pcall xschem getprop instance RF5 L] $::devlim::last] [list 5000 [done RF5] 5000 2 {}]
        check "C2/$P the standing check (on load, after an edit, at a netlist) names it, with both ends" \
            [devlim::violations RF5 res_high_po_0p35 res_high_po_0p35 [xschem getprop instance RF5]] \
            [list {RF5 (res_high_po_0p35): ns=5000 must be a whole number from 1 to 1000}]
        if {$phase eq {table}} {
            # the symbols' own drc= line, as the sky130 workarea runs it when the sheet is loaded
            check "C2b/$P the resistor symbols' drc= check (`sky130_drc`) answers that line for the instance as the file has it" \
                [string trim [sky130_drc RF5 sky130_fd_pr/res_high_po_0p35.sym res_high_po_0p35 L 1 ns 5000]] \
                {RF5 (res_high_po_0p35): ns=5000 must be a whole number from 1 to 1000}
        }
        set ::devlim::last {}
        set r [allprops RF5 ns abc]
        set a [list $r [ns RF5] $::devlim::last]
        pcall xschem undo
        check "C3/$P what is no number given over that count (the whole-string form) puts the ceiling there, not the count the file had; `u` gives the file's count back" \
            [list $a [ns RF5]] [list [list [done RF5] 1000 [list [S RF5 abc 1000]]] 5000]
        set r [typed xschem setprop instance RF5 ns 6000]
        check "C4/$P a typed edit of that count itself is held to the ceiling" [list $r [ns RF5]] [list [done RF5] 1000]
    }
}

# ---- H: what the form's hover line says a count may be ----------------------------------------
group H {
    check "H1 the hover line of a count with a ceiling names both ends; a count without one, and a finger count, read as before" \
        [list [devlim::rule_text {ns 1 1000 {} count} {}] [devlim::rule_text {ns 1 {} {} count} {}] [devlim::rule_text {nf 1 {} {} whole} {}]] \
        [list {a whole number from 1 to 1000} {a whole number, 1 or more} {a whole number, 1 or more}]
}

# ---- N: the neighbours, as before ---------------------------------------------------------------
group N {
    # a count rule that states no ceiling (another library's): the sentence and the value as before
    proc ::s2153_noceil {cell model} {
        if {$cell ne {s2153cell}} { return {} }
        return [dict create unit {} rules [list [list seg 1 {} {} count]]]
    }
    devlim::register ::s2153_noceil
    lassign [devlim::corrections X1 s2153cell s2153m {seg=2} {seg=0} {seg=0}] out fixes
    lassign [devlim::corrections X1 s2153cell s2153m {seg=2} {seg=5000} {seg=5000}] out2 fixes2
    check "N1 a count rule that states no ceiling keeps its sentence (`>= 1`) and takes 5000 as typed" \
        [list $out [lindex $fixes 0 2] $out2 $fixes2] [list {seg=1} {X1 (s2153m): seg=0 must be a whole number >= 1; seg set to 1} {seg=5000} {}]
    check "N1b and the standing check there says `>= 1`" \
        [devlim::violations X1 s2153cell s2153m {seg=0}] [list {X1 (s2153m): seg=0 must be a whole number >= 1}]
    set ::devlim::providers [lsearch -all -inline -not -exact $::devlim::providers ::s2153_noceil]
    set ::devlim::last {}
    set r [typed xschem setprop instance RD2 mult 5000]
    set r2 [typed xschem setprop instance R9 value 5000]
    check "N2 an attribute the limits do not name (the multiplier the simulator reads) and a device with no rule take 5000 as typed, and nothing is said" \
        [list $r [pcall xschem getprop instance RD2 mult] $r2 [pcall xschem getprop instance R9 value] $::devlim::last] \
        [list [done RD2] 5000 [done R9] 5000 {}]
    set nf {}
    foreach r [dict get [devlim::spec nfet_01v8 nfet_01v8] rules] { if {[lindex $r 0] eq {nf}} { set nf $r } }
    check "N3 a MOSFET's finger count, which the simulator reads, has no ceiling in the table" $nf {nf 1 {} {} whole}
}

# ---- F: the property form -------------------------------------------------------------------------
if {$GUI} {
    proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks; update } }
    proc close_form {} { catch {while {[winfo exists .dialog]} { catch {slickprop::cancel}; catch {destroy .dialog}; update }} }
    proc form_on {inst} {
        close_form
        xschem unselect_all
        xschem select instance $inst
        xschem edit_prop
        settle
        return [winfo exists .dialog]
    }
    proc ent {tok} { return $::slickprop::cur(entry,$tok) }
    proc lab {tok} { regsub {\.e([0-9]+)$} [ent $tok] {.l\1} w ; return $w }
    proc type_into {tok v} {
        set e [ent $tok]
        focus -force $e ; settle
        $e delete 0 end ; $e insert 0 $v
        event generate $e <KeyRelease> -keysym 0
        settle
    }
    # leave <tok>'s field as Tab does (the `all` binding for Tab runs exactly this)
    proc tab_out {tok} { tk::TabToWindow [tk_focusNext [ent $tok]] ; settle }
    proc warnings {} { set n {} ; foreach t $::told { if {[string match {warning: *} [lindex $t 1]]} { lappend n [lindex $t 1] } } ; return $n }
    group F {
        pcall xschem setprop instance RD2 ns 2
        set up [form_on RD2]
        set tip [expr {$up && [winfo exists [lab ns]] ? [bind [lab ns] <Enter>] : {}}]
        check "F1 key q on the resistor: the hover line of the ns row says what the count may be, with both ends, in the row's own tip and in its `Allowed:` line" \
            [list $up [string match {*Number of series segments (a whole number from 1 to 1000)*Allowed: a whole number from 1 to 1000*} $tip]] {1 1}
        set ::told {}
        type_into ns 5000
        tab_out ns
        check "F2 in the form, 5000 typed into ns and the field left: the field shows 1000, with one warning in the Command window" \
            [list [[ent ns] get] [warnings]] [list 1000 [list "warning: [S RD2 5000 1000]"]]
        set ::told {}
        type_into ns 1e30
        .dialog.fb.ok invoke
        settle
        check "F3 1e30 typed and OK pressed with the keyboard still in the field: the attribute reads 1000, one warning" \
            [list [ns RD2] [warnings]] [list 1000 [list "warning: [S RD2 1e30 1000]"]]
        close_form
    }
} else {
    puts "skip: F1 F2 F3 the property form is a Tk dialog: the display arm runs them"
}

# ---- D: what a load says of counts above the ceiling in a file, and how many lines ---------------
# The standing check's lines while <script> runs: with a display what the Command window is
# told (each `warning: ` taken off); without one the list the check prints on stderr from.
proc checked {args} {
    set ::told {} ; set ::devlim::drc_lines {}
    catch {uplevel #0 $args}
    if {!$::GUI} { return $::devlim::drc_lines }
    update
    set l {}
    foreach t $::told { if {[string match {warning: *} [lindex $t 1]]} { lappend l [string range [lindex $t 1] 9 end] } }
    return $l
}
proc lines5 {n} { set o {} ; for {set i 0} {$i < $n} {incr i} { lappend o "RA$i (res_high_po_0p35): ns=5000 must be a whole number from 1 to 1000" } ; return $o }
proc more5 {n names} { return "and $n more [expr {$n == 1 ? {device} : {devices}}] the same way (ns must be a whole number from 1 to 1000): $names" }
group D {
    catch {close_form}
    pcall xschem set_modify 0
    check "D1 a load of a sheet with ONE count above the ceiling: its one line" [checked xschem load $f1] [lines5 1]
    check "D2 three such devices: a line each, and no closing line" [checked xschem load $f3] [lines5 3]
    check "D3 four: three lines, and one closing line that counts the fourth and names it" \
        [checked xschem load $f4] [concat [lines5 3] [list [more5 1 RA3]]]
    set want [concat [lines5 3] [list [more5 297 {RA3, RA4, RA5, ...}]]]
    check "D4 300: four lines, not 300: three devices, and one closing line with the count of the rest and the first three of their names" \
        [checked xschem load $f300] $want
    check "D5 a reload of that sheet says the same four lines, and the sheet is not marked unsaved" \
        [list [checked xschem reload] [pcall xschem get modified]] [list $want 0]
    set a [checked xschem load $ftop]
    pcall xschem unselect_all ; pcall xschem select instance x1
    set b [checked xschem descend]
    set lvl [pcall xschem get currsch]
    pcall xschem go_back
    check "D6 a top sheet says nothing of the counts inside its block; the way down into the block (four such devices) says three lines and the closing line" \
        [list $a $lvl $b] [list {} 1 [concat [lines5 3] [list [more5 1 RA3]]]]
    if {$GUI} {
        set w1 [xschem get current_win_path]
        set l [checked xschem new_schematic create {} $f300]
        set w2 [xschem get current_win_path]
        catch {xschem new_schematic switch $w1} ; update
        catch {xschem new_schematic destroy $w2 {}} ; update
        check "D7 a second tab opened on the sheet with 300: the same four lines" [list [expr {$w2 ne $w1}] $l] [list 1 $want]
    } else {
        puts "skip: D7 a second tab needs a display"
    }
    set in [list {c: R1 (m): ns=0 must be X} {c: R2 (m2): ns=7000 must be X} {c: M1 (n): W=1 is not one of A} \
                 {c: R3 (m): ns=0 must be X} {c: R4 (m): ns=0 must be X} {c: R5 (m): ns=9 must be X} {something else} \
                 {c: M2 (n): W=2 is not one of A}]
    check "D8 the rule of the closing line (`devlim::drc_group`): devices are counted by the attribute and the rule's words, whatever their model and value; another rule's devices, and a line of another shape, keep their lines; the cell named in front at a netlist stays in front" \
        [devlim::drc_group $in] \
        [list {c: R1 (m): ns=0 must be X} {c: R2 (m2): ns=7000 must be X} {c: M1 (n): W=1 is not one of A} {c: R3 (m): ns=0 must be X} \
              {something else} {c: M2 (n): W=2 is not one of A} {c: and 2 more devices the same way (ns must be X): R4, R5}]
    rename ::devlim::drc_group ::devlim::drc_group_2153
    set l [checked xschem load $f4]
    rename ::devlim::drc_group_2153 ::devlim::drc_group
    check "D9 the way back: with `devlim::drc_group` renamed away every device has its line again (four for four)" $l [lines5 4]
}
}

if {[llength [info commands ::s2153_real_echo]]} { rename ::ciw_echo {} ; rename ::s2153_real_echo ::ciw_echo }
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
