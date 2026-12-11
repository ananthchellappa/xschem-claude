# Issue 2176: A BLOCK PLACED ONLY AS ITS SHEET TAKES ITS PIN ORDER FROM THE CELL'S SYMBOL AS IT
# IS SAVED NOW, AT THE FIRST NETLIST.
#
# A sheet placed as a symbol (`C {blk.sch}`) takes the ORDER of its pins from the cell's
# `blk.sym`. That file is no symbol of the bench, so issue 2151's read of the bench's changed
# symbols did not see a save of it: with the undo on disk the first whole netlist had the
# instance line in the old order against the definition in the new one (two nets crossed,
# nothing said), a netlist of one level kept the old line, and with the undo in memory every
# netlist stayed the old one. The far sibling: a symbol FILE whose pins are placed pin symbols
# kept its old pins when a placed symbol's TYPE was saved elsewhere as another one.
# Now load_sym_def() notes with every copy the other files it was made from (get_sym_type(),
# src/save.c), and netlist_reread_changed_symbols() reads the copies that hang on other symbols
# again when one of those files is another one.
#
# The rows read the netlist's file, and compare it, whole, with the netlist a FRESH read of
# the saved files gives (the bench loaded anew). "Saved elsewhere" is a write of the file by
# another program. Scratch cells only; nothing of the tree is saved.
# Registered in hcases (no display) AND dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_netlist_sheet_takes_cell_symbol_2176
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
set tmp  [test_scratch sheetsym2176]

proc f_slurp {p} { set f [open $p r] ; fconfigure $f -translation binary ; set d [read $f] ; close $f ; return $d }
## one netlist of the sheet in the window; answers its text (args: flags of `xschem netlist`)
set nl_n 0
proc f_nl {{type spice} args} {
    global tmp nl_n
    set ::netlist_dir [file join $tmp nl]
    file mkdir $::netlist_dir
    set name nl[incr nl_n].$type
    pcall xschem set netlist_type $type
    pcall xschem set netlist_name $name
    pcall xschem netlist {*}$args
    catch {update idletasks}
    set f [file join $::netlist_dir $name]
    if {![file exists $f]} { return "NO NETLIST $name" }
    set t [f_slurp $f]
    file delete -force $f
    return $t
}
## the line of instance `inst` in a netlist (its first word), or {}
proc f_line {nl inst} {
    foreach l [split $nl \n] {
        if {[string equal -nocase [lindex [split [string trim $l]] 0] $inst]} { return [string trim $l] }
    }
    return {}
}
## the line that opens the definition of `blk` in a SPICE netlist, or {}
proc f_def {nl blk} {
    foreach l [split $nl \n] {
        if {[regexp -nocase "^\\.subckt\\s+$blk\\M" [string trim $l]]} { return [string trim $l] }
    }
    return {}
}

set fp [open [file join $tmp library.defs] w]
puts $fp "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $tmp library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
catch {library_registry_reload}
## bare names (`blk.sch`, `blk.sym`) are found in one folder on the search path
set flat [file join $tmp flat]
file mkdir $flat
set ::pathlist [list $flat]
proc f_put {name body} { global flat ; set fp [open [file join $flat $name] w] ; puts $fp $body ; close $fp ; return [file join $flat $name] }

set HDR "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {%s}\nV {}\nS {}\nE {}"
set PA "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}"
set PB "B 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
set LINES "L 4 -30 -20 30 -20 {}\nL 4 -30 20 30 20 {}\nL 4 -30 -20 -30 20 {}\nL 4 30 -20 30 20 {}"
set TXT "T {@symname} -25 -10 0 0 0.2 0.2 {}\nT {@name} -25 -35 0 0 0.2 0.2 {}"
set BOX_AB "$LINES\n$PA\n$PB\n$TXT"
set BOX_BA "$LINES\n$PB\n$PA\n$TXT"
set KY "type=subcircuit\nformat=\"@name @pinlist @symname\"\nspectre_format=\"@name ( @pinlist ) @symname\"\ntemplate=\"name=x1\"\n"
## the sheet of a block: two pins (A above B), a resistor between them
set BODY "C {devices/iopin} -200 0 0 0 {name=p1 lab=A}\nC {devices/iopin} -200 40 0 0 {name=p2 lab=B}\nC {devices/res} 0 0 0 0 {name=R1 value=1k m=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=A}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=B}"
## the cell's symbol is written: this is the save from ELSEWHERE (another program)
proc f_sym {cell box} { global HDR KY ; return [f_put $cell.sym "[format $HDR $KY]\n$box"] }
## a cell with its sheet and its symbol, and a bench that places the cell ONLY as its sheet
proc f_bench {cell {more {}}} {
    global HDR KY BODY BOX_AB
    f_sym $cell $BOX_AB
    f_put $cell.sch "[format $HDR $KY]\n$BODY"
    set t "[format $HDR {}]\nC {$cell.sch} 300 200 0 0 {name=x1}"
    append t "\nC {devices/lab_pin} 100 200 0 0 {name=la lab=NA}\nC {devices/lab_pin} 100 240 0 0 {name=lb lab=NB}"
    append t "\nC {devices/res} 600 0 0 0 {name=R2 value=1k m=1}\nC {devices/lab_pin} 600 -30 0 0 {name=l5 lab=NA}\nC {devices/lab_pin} 600 30 0 0 {name=l6 lab=NB}$more"
    return [f_put top_$cell.sch $t]
}
## four roads: the undo on disk and in memory, a whole netlist and a netlist of one level.
## `before` is run before the bench is read, `change` is the save elsewhere, `oracle` before the
## fresh read. Answers {r lines}: r = for each road "<first eq fresh><second eq fresh>", lines =
## the distinct {x1's line before, x1's line fresh, the definition's line fresh (whole only)}.
proc f_roads {cell before change {oracle {}} {type spice}} {
    set r {} ; set ol {}
    foreach ut {disk memory} {
        foreach a {{} -nohier} {
            set s [f_bench $cell]
            uplevel #0 $before
            pcall xschem load $s
            pcall xschem undo_type $ut
            set n0 [f_nl $type {*}$a]
            uplevel #0 $change
            set n1 [f_nl $type {*}$a]
            set n2 [f_nl $type {*}$a]
            uplevel #0 $oracle
            pcall xschem load $s
            pcall xschem undo_type $ut
            set nf [f_nl $type {*}$a]
            lappend r "[expr {$n1 eq $nf}][expr {$n2 eq $nf}]"
            lappend ol [list [f_line $n0 x1] [f_line $nf x1] [f_def $nf $cell]]
        }
    }
    pcall xschem undo_type disk
    return [list $r [lsort -unique $ol]]
}

# ---------------------------------------------------------------------------
# A: the card's steps. The cell placed only as its sheet; its symbol saved elsewhere with its
# pins in the other order.
# ---------------------------------------------------------------------------
set s_a [f_bench blk_a]
pcall xschem load $s_a
set nl0 [f_nl spice]
f_sym blk_a $BOX_BA
set nl1 [f_nl spice]
set nl2 [f_nl spice]
check "F2176-A1 a cell placed only as its sheet, its symbol saved elsewhere with the pins in the other order: the FIRST whole netlist has the instance line and the definition in one order, the saved one" \
    [list [f_line $nl0 x1] [f_def $nl0 blk_a] [f_line $nl1 x1] [f_def $nl1 blk_a]] {{x1 NA NB blk_a} {.subckt blk_a A B} {x1 NB NA blk_a} {.subckt blk_a B A}}
check "F2176-A2 the netlist after that one is the same file, byte for byte" [expr {$nl2 eq $nl1}] 1
check "F2176-A3 the same on four roads (undo on disk: whole, one level; undo in memory: whole, one level): the first netlist after the save and the second are the netlist a fresh read of the saved files gives" \
    [f_roads blk_a3 {} {f_sym blk_a3 $BOX_BA}] {{11 11 11 11} {{{x1 NA NB blk_a3} {x1 NB NA blk_a3} {.subckt blk_a3 B A}} {{x1 NA NB blk_a3} {x1 NB NA blk_a3} {}}}}

# ---------------------------------------------------------------------------
# N: the cell's symbol is not there when the bench is read, and is saved elsewhere afterwards;
# G: it is there, and is gone afterwards; S: it is saved again with the same content
# ---------------------------------------------------------------------------
check "F2176-N1 the cell has no symbol when the bench is read (the sheet's own order: A B), and one is saved elsewhere afterwards with B before A: on the four roads the first netlist and the second are the fresh read's" \
    [f_roads blk_n {file delete [file join $flat blk_n.sym]} {f_sym blk_n $BOX_BA}] {{11 11 11 11} {{{x1 NA NB blk_n} {x1 NB NA blk_n} {.subckt blk_n B A}} {{x1 NA NB blk_n} {x1 NB NA blk_n} {}}}}
check "F2176-G1 the cell's symbol (B before A) is gone afterwards: on the four roads the first netlist and the second are the fresh read's, in the sheet's own order" \
    [f_roads blk_g {f_sym blk_g $BOX_BA} {file delete [file join $flat blk_g.sym]}] {{11 11 11 11} {{{x1 NB NA blk_g} {x1 NA NB blk_g} {.subckt blk_g A B}} {{x1 NB NA blk_g} {x1 NA NB blk_g} {}}}}
check "F2176-S1 held: the cell's symbol is saved again with the same content: on the four roads every netlist is the one it was" \
    [f_roads blk_s {} {f_sym blk_s $BOX_AB}] {{11 11 11 11} {{{x1 NA NB blk_s} {x1 NA NB blk_s} {.subckt blk_s A B}} {{x1 NA NB blk_s} {x1 NA NB blk_s} {}}}}

# ---------------------------------------------------------------------------
# U: the saved symbol is there and CANNOT BE READ: the sheet is read again and takes its own
# order, as a fresh read does; when the file can be read again the next netlist takes it
# ---------------------------------------------------------------------------
set f_u [file join $flat blk_u.sym]
set s_u [f_bench blk_u]
f_sym blk_u $BOX_BA
pcall xschem load $s_u
set nl0 [f_nl spice]
file attributes $f_u -permissions 0000
if {[file readable $f_u]} {
    puts "skip: F2176-U1 U2 a symbol file that cannot be read (this user reads a file with no permission: run as root)"
    file attributes $f_u -permissions 0644
} else {
    set nl1 [f_nl spice]
    set nl2 [f_nl spice]
    pcall xschem load $s_u
    set nlf [f_nl spice]
    check "F2176-U1 the cell's symbol (B before A) cannot be read any more: the first netlist and the second are the netlist a fresh read gives while it cannot be read, in the sheet's own order" \
        [list [f_line $nl0 x1] [expr {$nl1 eq $nlf}] [expr {$nl2 eq $nlf}] [f_line $nlf x1] [f_def $nlf blk_u]] {{x1 NB NA blk_u} 1 1 {x1 NA NB blk_u} {.subckt blk_u A B}}
    file attributes $f_u -permissions 0644
    set nl3 [f_nl spice]
    check "F2176-U2 the file can be read again: the next netlist has the symbol's order in the line and in the definition" \
        [list [f_line $nl3 x1] [f_def $nl3 blk_u]] {{x1 NB NA blk_u} {.subckt blk_u B A}}
}

# ---------------------------------------------------------------------------
# W: the other formats, each against a fresh read (undo on disk, undo in memory; whole)
# ---------------------------------------------------------------------------
foreach {row type} {W1 spectre W2 verilog W3 vhdl W4 tedax} {
    set r {}
    foreach ut {disk memory} {
        set s [f_bench blk_w]
        pcall xschem load $s
        pcall xschem undo_type $ut
        set n0 [f_nl $type]
        f_sym blk_w $BOX_BA
        set n1 [f_nl $type]
        set n2 [f_nl $type]
        pcall xschem load $s
        pcall xschem undo_type $ut
        set nf [f_nl $type]
        lappend r "[expr {[string length $nf] > 0 && ![string match {NO NETLIST*} $nf]}][expr {$n1 eq $nf}][expr {$n2 eq $nf}]"
    }
    pcall xschem undo_type disk
    check "F2176-$row $type: a netlist is written, and the first one after the save elsewhere and the second are the netlist a fresh read gives (undo on disk, undo in memory)" $r {111 111}
}

# ---------------------------------------------------------------------------
# E: what the read must leave alone: an unsaved edit of the bench, the selection, the view,
# the undo list, the bench's file
# ---------------------------------------------------------------------------
set s_e [f_bench blk_e]
pcall xschem load $s_e
proc f_state {} {
    return [list [pcall xschem get modified] [lsort [pcall xschem selected_set]] \
        [pcall xschem get zoom] [pcall xschem get xorigin] [pcall xschem get yorigin] \
        [pcall xschem getprop instance R2 value]]
}
proc f_beside {f} {
    set r {}
    foreach g [lsort [glob -nocomplain -directory [file dirname $f] *]] { lappend r [list [file tail $g] [file size $g]] }
    return $r
}
set nl0 [f_nl spice]
pcall xschem setprop instance R2 value 2k
pcall xschem unselect_all
pcall xschem select instance x1
pcall xschem select instance R2
set st0 [f_state]
set disk0 [f_slurp $s_e]
f_sym blk_e $BOX_BA
set beside0 [f_beside $s_e]
set nl1 [f_nl spice]
check "F2176-E1 a bench with an unsaved edit and two things selected: the first netlist after the save elsewhere has the saved order in the line and the definition, and the edited value" \
    [list [f_line $nl1 x1] [f_def $nl1 blk_e] [regexp {2k} [f_line $nl1 R2]]] {{x1 NB NA blk_e} {.subckt blk_e B A} 1}
check "F2176-E2 held: after it the bench is still marked changed, the same two things are selected, the view is the same, the edit is on the sheet, the bench's file is as it was and so are the files beside it" \
    [list [expr {[f_state] eq $st0}] [lindex $st0 0] [lindex $st0 1] [expr {[f_slurp $s_e] eq $disk0}] [expr {[f_beside $s_e] eq $beside0}]] {1 1 {R2 x1} 1 1}
pcall xschem undo
check "F2176-E3 held: `u` after it takes back the edit made before the netlist (the read made no step of its own), and the next netlist still has the saved order" \
    [list [pcall xschem getprop instance R2 value] [f_line [f_nl spice] x1]] {1k {x1 NB NA blk_e}}
pcall xschem redo
pcall xschem unselect_all
pcall xschem set_modify 0

## the undo in memory gives back the copies of an earlier step, with their notes: after `u`
## the next netlist still takes the saved symbol
set s_m [f_bench blk_m]
pcall xschem load $s_m
pcall xschem undo_type memory
set nl0 [f_nl spice]
pcall xschem setprop instance R2 value 3k
f_sym blk_m $BOX_BA
set nl1 [f_nl spice]
pcall xschem undo
set nl2 [f_nl spice]
check "F2176-E4 undo in memory: an edit, the save elsewhere, a netlist, then `u`: the netlist before `u` and the one after it both have the saved order, and `u` took back the edit" \
    [list [f_line $nl1 x1] [regexp {3k} [f_line $nl1 R2]] [f_line $nl2 x1] [f_def $nl2 blk_m] [regexp {1k} [f_line $nl2 R2]]] {{x1 NB NA blk_m} 1 {x1 NB NA blk_m} {.subckt blk_m B A} 1}
pcall xschem set_modify 0
pcall xschem undo_type disk

# ---------------------------------------------------------------------------
# K: `keep_symbols` set: nothing is read again, as the drivers keep the copies too
# ---------------------------------------------------------------------------
set s_k [f_bench blk_k]
pcall xschem load $s_k
set nl0 [f_nl spice -nohier]
set ::keep_symbols 1
f_sym blk_k $BOX_BA
set nl1 [f_nl spice -nohier]
set ::keep_symbols 0
set nl2 [f_nl spice -nohier]
check "F2176-K1 with `keep_symbols` set the sheet's copy is kept (as before); the first netlist with it off has the saved order" \
    [list [f_line $nl1 x1] [f_line $nl2 x1]] {{x1 NA NB blk_k} {x1 NB NA blk_k}}

# ---------------------------------------------------------------------------
# Z: THE ONE STATE OF ISSUE 2151 (a copy the netlister made for a `schematic` attribute is
# held from a netlist that kept its symbols): nothing is read again there, as built, and the
# built sentence names the file that was saved, here the cell's symbol
# ---------------------------------------------------------------------------
set SAY_HEAD {Symbol %s was saved elsewhere and is NOT read again for this netlist: a copy of a symbol made for a schematic= attribute is still held from a netlist that kept its symbols}
set SAY_DISK "$SAY_HEAD. A whole netlist drops that copy, but that netlist itself can mix the sheet's lines with the saved definitions: make the whole netlist a second time and use the second."
f_put blk_z2.sch "[format $HDR $KY]\n[string map {1k 2k} $BODY]"
set s_z [f_bench blk_z "\nC {blk_z.sch} 300 400 0 0 {name=x2 schematic=blk_z2.sch}\nC {devices/lab_pin} 100 400 0 0 {name=la2 lab=NA}\nC {devices/lab_pin} 100 440 0 0 {name=lb2 lab=NB}"]
pcall xschem load $s_z
set ::keep_symbols 1
set nl0 [f_nl spice]
set ::keep_symbols 0
set made [regexp {blk_z2} [pcall xschem symbols derived_symbols]]
f_sym blk_z $BOX_BA
catch {unset ::netlist_reread_said}
set nl1 [f_nl spice -nohier]
set said1 [expr {[info exists ::netlist_reread_said] && $::netlist_reread_said eq [format $SAY_DISK blk_z.sym]}]
catch {unset ::netlist_reread_said}
set nl2 [f_nl spice]
catch {unset ::netlist_reread_said}
set nl3 [f_nl spice]
set said3 [info exists ::netlist_reread_said]
pcall xschem load $s_z
set nlf [f_nl spice]
check "F2176-Z1 a made copy is held and the cell's symbol was saved elsewhere: a netlist of one level reads nothing (the line as the sheet read it) and says the built sentence with the symbol's file; after a whole netlist dropped the copy, the next whole netlist is the fresh read's and nothing is said" \
    [list $made [f_line $nl1 x1] $said1 [expr {$nl3 eq $nlf}] $said3 [f_line $nlf x1] [f_def $nlf blk_z]] {1 {x1 NA NB blk_z} 1 1 0 {x1 NB NA blk_z} {.subckt blk_z B A}}

## the one state with the cell's symbol REMOVED (Z2) and made unreadable (Z3): the sentence says
## that of the file, not that it was saved (rulings12_F1 R4)
set SAY_GONE {Symbol %s is gone or cannot be read, and the sheet placed with it is NOT read again for this netlist: a copy of a symbol made for a schematic= attribute is still held from a netlist that kept its symbols. A whole netlist drops that copy, but that netlist itself can mix the lines of before with the definitions as they are read now: make the whole netlist a second time and use the second.}
foreach {row cell how what} {
    Z2 blk_zg gone   {is removed}
    Z3 blk_zu unread {cannot be read any more}
} {
    f_put ${cell}2.sch "[format $HDR $KY]\n[string map {1k 2k} $BODY]"
    set s_zz [f_bench $cell "\nC {$cell.sch} 300 400 0 0 {name=x2 schematic=${cell}2.sch}\nC {devices/lab_pin} 100 400 0 0 {name=la2 lab=NA}\nC {devices/lab_pin} 100 440 0 0 {name=lb2 lab=NB}"]
    set f_zz [file join $flat $cell.sym]
    pcall xschem load $s_zz
    set ::keep_symbols 1
    set nl0 [f_nl spice]
    set ::keep_symbols 0
    set made [regexp "${cell}2" [pcall xschem symbols derived_symbols]]
    if {$how eq "gone"} { file delete -force $f_zz } else { file attributes $f_zz -permissions 0000 }
    if {$how eq "unread" && [file readable $f_zz]} {
        puts "skip: F2176-$row the one state with a symbol file that cannot be read (this user reads a file with no permission: run as root)"
        file attributes $f_zz -permissions 0644
        continue
    }
    catch {unset ::netlist_reread_said}
    set nl1 [f_nl spice -nohier]
    set said [expr {[info exists ::netlist_reread_said] ? $::netlist_reread_said : "NOT SAID"}]
    if {$how eq "unread"} { file attributes $f_zz -permissions 0644 }
    check "F2176-$row a made copy is held and the cell's symbol $what: a netlist of one level reads nothing (the line as the sheet read it) and the sentence says of the symbol's file that it is gone or cannot be read, not that it was saved" \
        [list $made [f_line $nl1 x1] $said] [list 1 "x1 NA NB $cell" [format $SAY_GONE $cell.sym]]
}
catch {unset ::netlist_reread_said}

# ---------------------------------------------------------------------------
# V: a symbol of the same name is put EARLIER on the search path after the bench was read
# (rulings12_F1 R3): the libraries are asked again for a noted name, so the sheet takes it
# ---------------------------------------------------------------------------
set early [file join $tmp early]
file mkdir $early
set ::pathlist [list $early $flat]
check "F2176-V1 a symbol of the cell's name (B before A) is put EARLIER on the search path after the bench was read: on the four roads the first netlist and the second are the netlist a fresh read gives, in that symbol's order" \
    [f_roads blk_v {file delete -force [file join $early blk_v.sym]} {file copy -force [f_put blk_v_src.sym "[format $HDR $KY]\n$BOX_BA"] [file join $early blk_v.sym]}] \
    {{11 11 11 11} {{{x1 NA NB blk_v} {x1 NB NA blk_v} {.subckt blk_v B A}} {{x1 NA NB blk_v} {x1 NB NA blk_v} {}}}}
file delete -force [file join $early blk_v.sym]
set ::pathlist [list $flat]

# ---------------------------------------------------------------------------
# X: saved by a SECOND xschem process (`xschem saveas` of the symbol with its pins in the other
# order), which stands under its own time limit
# ---------------------------------------------------------------------------
if {[auto_execok timeout] eq {}} {
    puts "skip: F2176-X1 the symbol saved by a second xschem process (no `timeout` program on this machine: the second process is never started without a limit)"
} else {
    set s_x [f_bench blk_x]
    set f_x [file join $flat blk_x.sym]
    set f_xsrc [f_put blk_x_src.sym "[format $HDR $KY]\n$BOX_BA"]
    pcall xschem load $s_x
    set nl0 [f_nl spice]
    set scr [file join $tmp save2.tcl]
    set fp [open $scr w]
    puts $fp "set no_recent_files 1\nxschem load [list $f_xsrc]\nxschem saveas [list $f_x] symbol\nputs SAVED2\nflush stdout\nexit 0"
    close $fp
    set rc2 [catch {exec timeout 60 [file normalize [info nameofexecutable]] --nogui --pipe -q --nolog --script $scr 2>@1} out2]
    set t_x [f_slurp $f_x]
    set saved2 [list [regexp {SAVED2} $out2] [expr {[string first {name=B } $t_x] >= 0 && [string first {name=B } $t_x] < [string first {name=A } $t_x]}]]
    set nl1 [f_nl spice]
    set nl2 [f_nl spice]
    pcall xschem load $s_x
    set nlf [f_nl spice]
    check "F2176-X1 the cell's symbol saved by a SECOND xschem process (`xschem saveas`, within its own time limit): the first whole netlist of this one has the instance line and the definition in the saved order, the second is the same file, and both are the fresh read's" \
        [list $saved2 [f_line $nl0 x1] [f_line $nl1 x1] [f_def $nl1 blk_x] [expr {$nl2 eq $nl1}] [expr {$nl1 eq $nlf}]] \
        {{1 1} {x1 NA NB blk_x} {x1 NB NA blk_x} {.subckt blk_x B A} 1 1}
}

# ---------------------------------------------------------------------------
# C: the far sibling. A symbol FILE whose pins are placed pin symbols (`pp.sym`, type iopin);
# `pp.sym` is saved elsewhere as a label. The bench places `pp.sym` too (C1), or not (C2).
# ---------------------------------------------------------------------------
set PP_PIN "[format $HDR "type=iopin\nformat=\"*.iopin @lab\"\ntemplate=\"name=p1 lab=xxx\"\n"]\nL 4 -10 0 0 0 {}\nB 5 -2.5 -2.5 2.5 2.5 {name=p dir=inout}"
set PP_LAB "[format $HDR "type=label\nformat=\"*.alias @lab\"\ntemplate=\"name=p1 lab=xxx\"\n"]\nL 4 -10 0 0 0 {}\nB 5 -2.5 -2.5 2.5 2.5 {name=p dir=inout}"
foreach {row onbench what} {
    C1 1 {the bench places the pin symbol too}
    C2 0 {the bench does not place the pin symbol}
} {
    set r {} ; set ol {}
    foreach ut {disk memory} {
        foreach a {{} -nohier} {
            f_put pp.sym $PP_PIN
            f_put box_c.sym "[format $HDR $KY]\n$LINES\nC {pp.sym} -40 0 0 0 {name=p1 lab=A}\nC {pp.sym} 40 0 0 0 {name=p2 lab=B}"
            f_put box_c.sch "[format $HDR $KY]\n$BODY"
            set t "[format $HDR {}]\nC {box_c.sym} 300 200 0 0 {name=x1}\nC {devices/lab_pin} 260 200 0 0 {name=la lab=NA}\nC {devices/lab_pin} 340 200 0 0 {name=lb lab=NB}"
            if {$onbench} { append t "\nC {pp.sym} 100 600 0 0 {name=p9 lab=TOPP}" }
            set s [f_put top_c.sch $t]
            pcall xschem load $s
            pcall xschem undo_type $ut
            set n0 [f_nl spice {*}$a]
            f_put pp.sym $PP_LAB
            set n1 [f_nl spice {*}$a]
            set n2 [f_nl spice {*}$a]
            pcall xschem load $s
            pcall xschem undo_type $ut
            set nf [f_nl spice {*}$a]
            lappend r "[expr {$n1 eq $nf}][expr {$n2 eq $nf}]"
            lappend ol [list [f_line $n0 x1] [f_line $nf x1]]
        }
    }
    pcall xschem undo_type disk
    check "F2176-$row a symbol file whose two pins are placed pin symbols, the pin symbol saved elsewhere as a label, $what: on the four roads the first netlist and the second are the fresh read's (the block has no pins any more)" \
        [list $r [lsort -unique $ol]] {{11 11 11 11} {{{x1 NA NB box_c} {x1 box_c}}}}
}

# ---------------------------------------------------------------------------
# L: one level down. A block of the bench places the cell only as its sheet; down in the
# block's sheet the netlist of that level takes the saved order at once
# ---------------------------------------------------------------------------
f_sym blk_l $BOX_AB
f_put blk_l.sch "[format $HDR $KY]\n$BODY"
f_put mid_l.sym "[format $HDR $KY]\n$BOX_AB"
f_put mid_l.sch "[format $HDR $KY]\nC {devices/iopin} -200 0 0 0 {name=p1 lab=A}\nC {devices/iopin} -200 40 0 0 {name=p2 lab=B}\nC {blk_l.sch} 300 200 0 0 {name=x5}\nC {devices/lab_pin} 100 200 0 0 {name=la lab=A}\nC {devices/lab_pin} 100 240 0 0 {name=lb lab=B}"
set s_l [f_put top_l.sch "[format $HDR {}]\nC {mid_l.sym} 300 200 0 0 {name=x1}\nC {devices/lab_pin} 260 200 0 0 {name=la lab=NA}\nC {devices/lab_pin} 340 200 0 0 {name=lb lab=NB}"]
pcall xschem load $s_l
pcall xschem unselect_all
pcall xschem select instance x1
pcall xschem descend
set down [file tail [pcall xschem get schname]]
set nl0 [f_nl spice -nohier]
f_sym blk_l $BOX_BA
set nl1 [f_nl spice -nohier]
pcall xschem go_back
set nl2 [f_nl spice]
check "F2176-L1 one level down in a block's sheet that places the cell only as its sheet: the netlist of that level has the saved order at once; back at the top the whole netlist has it in the line and in the definition" \
    [list $down [f_line $nl0 x5] [f_line $nl1 x5] [f_line $nl2 x5] [f_def $nl2 blk_l]] {mid_l.sch {x5 A B blk_l} {x5 B A blk_l} {x5 B A blk_l} {.subckt blk_l B A}}
pcall xschem set_modify 0

# ---------------------------------------------------------------------------
# T: saved from another tab of this xschem: the cell's symbol is opened in a second tab, the
# names of its two pins change places there, and it is saved there; an edit of the symbol
# that is NOT saved there
# ---------------------------------------------------------------------------
set have_x [expr {[llength [info commands winfo]] && [info exists ::env(DISPLAY)] && $::env(DISPLAY) ne {}}]
if {$have_x} {
    set s_t [f_bench blk_t]
    pcall xschem load $s_t
    set nl0 [f_nl spice]
    pcall xschem new_schematic create {} [file join $flat blk_t.sym] ; update
    set w1 [pcall xschem get current_win_path]
    pcall xschem setprop rect 5 0 name B
    pcall xschem setprop rect 5 1 name A
    set saved [pcall xschem save] ; update
    pcall xschem new_schematic switch .drw ; update
    set nl1 [f_nl spice]
    set nl2 [f_nl spice]
    check "F2176-T1 the two pins of the cell's symbol change names in another tab of this xschem and the symbol is saved there: the first netlist of the bench's tab has the saved order in the line and in the definition, and the second is the same file" \
        [list [expr {$w1 ne {.drw}}] [f_line $nl0 x1] [f_line $nl1 x1] [f_def $nl1 blk_t] [expr {$nl2 eq $nl1}]] \
        {1 {x1 NA NB blk_t} {x1 NB NA blk_t} {.subckt blk_t B A} 1}
    pcall xschem new_schematic switch $w1 ; update
    pcall xschem setprop rect 5 0 name A
    pcall xschem setprop rect 5 1 name B
    pcall xschem set_modify 1
    pcall xschem new_schematic switch .drw ; update
    set nl3 [f_nl spice]
    pcall xschem new_schematic switch $w1 ; update
    check "F2176-T2 held: an edit of the symbol that is NOT saved in the other tab: the netlist takes the file, and the other tab keeps its edit and its mark" \
        [list [f_line $nl3 x1] [pcall xschem getprop rect 5 0 name] [pcall xschem get modified]] {{x1 NB NA blk_t} A 1}
    pcall xschem set_modify 0
    pcall xschem new_schematic destroy $w1 {} ; update
    pcall xschem new_schematic switch .drw ; update
} else {
    puts "skip: F2176-T1 T2 the symbol saved, and edited without a save, in another tab of this xschem (no display on this arm: no second tab)"
}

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
