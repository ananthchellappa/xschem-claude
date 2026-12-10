# Issue 2151: THE SHEET'S SYMBOLS ARE READ AGAIN BEFORE A NETLIST STARTS, those whose file is
# another one than the one the sheet read.
#
# A symbol saved from another tab, another xschem or an editor reached the netlist of a sheet
# that places it in two steps: the block's definition came from the saved file at once, the
# instance line still from the copy of the symbol the sheet held, and only the netlist after
# that was right. A netlist of one level never took the saved symbol, and with the undo kept
# in memory no netlist did. Now the doors of a netlist read such a symbol again first
# (netlist_reread_changed_symbols(), src/save.c), into the place it has in the sheet's list:
# the drivers write one definition for a cell name, from the first symbol of the list that
# has the name, so the list's order is part of the netlist (rows T, S2). A sheet placed as
# a symbol takes its pin order from the cell's `.sym` as the list holds it, so such sheets
# are read again after the other symbols (rows Y). One state reads nothing (rows K).
#
# The rows read what a designer reads: the netlist's file. The symbol is "saved elsewhere" by
# writing its file (another program) and, with a display, from a second tab of this xschem.
# Scratch cells only; nothing of the tree is saved. Registered in hcases (no display) AND
# dcases (display). Run:
#   tests/headless/run_suites.sh [--nogui] test_netlist_reads_changed_symbols_2151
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
set tmp  [test_scratch nlreread2151]
set have_x [expr {[llength [info commands winfo]] && [info exists ::env(DISPLAY)] && $::env(DISPLAY) ne {}}]

proc v_slurp {p} { set f [open $p r] ; fconfigure $f -translation binary ; set d [read $f] ; close $f ; return $d }
proc v_path {cell view ext} { global tmp ; return [file join $tmp lib t $cell $view $cell.$ext] }
proc v_put {cell view ext body} {
    set f [v_path $cell $view $ext]
    file mkdir [file dirname $f]
    set fp [open $f w] ; puts $fp $body ; close $fp
    return $f
}
## one netlist of the sheet in the window; answers its text (args: flags of `xschem netlist`)
set nl_n 0
proc v_nl {{type spice} args} {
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
    return [v_slurp $f]
}
## the line of instance `inst` in a netlist (its first word), or {}
proc v_line {nl inst} {
    foreach l [split $nl \n] {
        if {[string equal -nocase [lindex [split [string trim $l]] 0] $inst]} { return [string trim $l] }
    }
    return {}
}
## how many lines open a definition of `blk`
proc v_defs {nl blk} { return [regexp -all -nocase -line "^\\s*(\\.subckt|subckt)\\s+$blk\\M" $nl] }
proc v_canvas {} {
    set w .drw
    catch { set c [xschem get current_win_path] ; if {$c ne {}} { set w $c } }
    return $w
}
## the names of the symbols the sheet holds, in the order of its list
proc v_syms {} {
    set r {}
    foreach {i n} [join [pcall xschem symbols]] { lappend r $n }
    return $r
}

set fp [open [file join $tmp library.defs] w]
puts $fp "DEFINE t [file join $tmp lib t]"
puts $fp "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $tmp library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
catch {library_registry_reload}

set HDR "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {%s}\nV {}\nS {}\nE {}"
set BOX "L 4 -30 -20 30 -20 {}\nL 4 -30 20 30 20 {}\nL 4 -30 -20 -30 20 {}\nL 4 30 -20 30 20 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}\nT {@symname} -25 -10 0 0 0.2 0.2 {}\nT {@name} -25 -35 0 0 0.2 0.2 {}"
set BODY "C {devices/iopin} -200 0 0 0 {name=p1 lab=A}\nC {devices/iopin} -200 40 0 0 {name=p2 lab=B}\nC {devices/res} 0 0 0 0 {name=R1 value=1k m=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=A}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=B}"
## the attributes of a block's symbol with this format (as it stands in the .sym file)
proc v_k {fmt} { return "type=subcircuit\nformat=\"$fmt\"\nspectre_format=\"$fmt\"\ntemplate=\"name=x1 m=1\"\n" }
## the symbol's file is written: this is the save from ELSEWHERE (another program)
proc v_sym {cell fmt} {
    global HDR BOX
    return [v_put $cell symbol sym "[format $HDR [v_k $fmt]]\n$BOX"]
}
proc v_block {cell fmt} {
    global HDR BODY
    v_sym $cell $fmt
    v_put $cell schematic sch "[format $HDR {}]\n$BODY"
}
## a top sheet: a source, one block, a load
proc v_top {name blk {more {}}} {
    global HDR
    set b "[format $HDR {}]\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=A}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\nC {devices/res} 600 0 0 0 {name=R2 value=1k m=1}\nC {devices/lab_pin} 600 -30 0 0 {name=l5 lab=B}\nC {devices/lab_pin} 600 30 0 0 {name=l6 lab=0}"
    append b "\nC {t/$blk} 300 200 0 0 {name=x1 m=1}\nC {devices/lab_pin} 260 200 0 0 {name=la1 lab=A}\nC {devices/lab_pin} 340 200 0 0 {name=lb1 lab=B}$more"
    return [v_put $name schematic sch $b]
}
set PLAIN {@name @pinlist @symname}

# ---------------------------------------------------------------------------
# A: the card's steps. A block whose symbol has a stray brace in its format; the symbol's
# file is corrected and saved elsewhere; the FIRST netlist after it
# ---------------------------------------------------------------------------
v_block blk_close {tcleval(@name @pinlist @symname m=@m\})}
set s_close [v_top top_close blk_close]
pcall xschem load $s_close
set nl0 [v_nl spice]
check "V2151-A0 held: the symbol's format has a stray brace: the netlist holds no definition of the block and says so in a comment" \
    [list [v_defs $nl0 blk_close] [regexp -all {NOT IN THIS NETLIST} $nl0]] {0 1}
v_sym blk_close $PLAIN
set nl1 [v_nl spice]
check "V2151-A1 the symbol is corrected and saved elsewhere: the FIRST netlist after it has the definition and the instance line of the saved symbol" \
    [list [v_defs $nl1 blk_close] [regexp -line {^\.subckt blk_close A B\s*$} $nl1] [v_line $nl1 x1]] {1 1 {x1 A B blk_close}}
set nl2 [v_nl spice]
check "V2151-A2 the netlist after that one is the same file, line for line" [expr {$nl2 eq $nl1}] 1

# ---------------------------------------------------------------------------
# B: a netlist of one level (the command and the key), and the flags of ASE-L's two calls
# ---------------------------------------------------------------------------
v_block blk_b $PLAIN
set s_b [v_top top_b blk_b]
pcall xschem load $s_b
set nl [v_nl spice -nohier]
set l0 [v_line $nl x1]
v_sym blk_b "$PLAIN w=3"
set nl [v_nl spice -nohier]
check "V2151-B1 a netlist of one level (`xschem netlist -nohier`): the first one after the save elsewhere has the instance line of the saved symbol" \
    [list $l0 [v_line $nl x1]] {{x1 A B blk_b} {x1 A B blk_b w=3}}
v_sym blk_b "$PLAIN w=44"
set ::netlist_dir [file join $tmp nl]
pcall xschem set netlist_type spice
pcall xschem set netlist_name keyN.spice
pcall xschem callback [v_canvas] 2 0 0 78 0 0 0
catch {update idletasks}
set f [file join $tmp nl keyN.spice]
check "V2151-B2 the key of a netlist of this level (Shift-N): the same at the first press after a save elsewhere" \
    [expr {[file exists $f] ? [v_line [v_slurp $f] x1] : {NO NETLIST}}] {x1 A B blk_b w=44}
pcall xschem set netlist_name {}
set got {}
foreach {flags w} {{-noalert} 5 {-noalert -internal} 66} {
    v_sym blk_b "$PLAIN w=$w"
    lappend got [v_line [v_nl spice {*}$flags] x1]
}
check "V2151-B3 with the flags of ASE-L's two calls of the netlist (`-noalert`; `-noalert -internal`): the first netlist after each save elsewhere" \
    $got {{x1 A B blk_b w=5} {x1 A B blk_b w=66}}

# ---------------------------------------------------------------------------
# C: Spectre; D: the undo kept in memory (its pop gives the sheet's copies back, not the files)
# ---------------------------------------------------------------------------
v_block blk_c $PLAIN
set s_c [v_top top_c blk_c]
pcall xschem load $s_c
set nl [v_nl spectre]
set had [regexp {w=3} [v_line $nl x1]]
v_sym blk_c "$PLAIN w=3"
set nl1 [v_nl spectre]
set nl2 [v_nl spectre]
check "V2151-C1 Spectre: the first netlist after the save elsewhere has the saved symbol's instance line, and the one after it is the same file" \
    [list $had [regexp {w=3} [v_line $nl1 x1]] [expr {$nl1 eq $nl2}]] {0 1 1}

v_block blk_d $PLAIN
set s_d [v_top top_d blk_d]
pcall xschem load $s_d
pcall xschem undo_type memory
set nl [v_nl spice]
v_sym blk_d "$PLAIN w=4"
set nl1 [v_nl spice]
set nl2 [v_nl spice]
check "V2151-D1 with the undo kept in memory: the first netlist after the save elsewhere has the saved symbol's instance line, and the one after it is the same file" \
    [list [v_line $nl x1] [v_line $nl1 x1] [expr {$nl1 eq $nl2}]] {{x1 A B blk_d} {x1 A B blk_d w=4} 1}
## an edit of the sheet (its undo step holds the copies of before), the save elsewhere, a
## netlist, then `u`: the step's copies come back, and are seen as older than the file again
pcall xschem setprop instance R2 value 2k
v_sym blk_d "$PLAIN w=41"
set nl1 [v_nl spice]
pcall xschem undo
set nl2 [v_nl spice]
check "V2151-D2 with the undo kept in memory, after `u` over a netlist that read the saved symbol: the edit is taken back and the next netlist still has the saved symbol's line" \
    [list [v_line $nl1 x1] [regexp {2k} [v_line $nl1 R2]] [pcall xschem getprop instance R2 value] [v_line $nl2 x1]] \
    {{x1 A B blk_d w=41} 1 1k {x1 A B blk_d w=41}}
pcall xschem set_modify 0
pcall xschem undo_type disk

# ---------------------------------------------------------------------------
# E: what the read must leave alone: an unsaved edit of the sheet, the selection, the view,
# the undo list, the sheet's file
# ---------------------------------------------------------------------------
v_block blk_e $PLAIN
set s_e [v_top top_e blk_e]
pcall xschem load $s_e
proc v_idx {nm} { return [pcall xschem instance_number $nm] }
proc v_state {} {
    return [list [pcall xschem get modified] [lsort [pcall xschem selected_set]] \
        [pcall xschem get zoom] [pcall xschem get xorigin] [pcall xschem get yorigin] \
        [pcall xschem getprop instance R2 value] [llength [v_syms]]]
}
pcall xschem setprop instance R2 value 2k
pcall xschem unselect_all
pcall xschem select instance x1
pcall xschem select instance R2
set st0 [v_state]
set disk0 [v_slurp $s_e]
## the files beside the sheet (an autosave file of the edit among them), each with its size
proc v_beside {f} {
    set r {}
    foreach g [lsort [glob -nocomplain -directory [file dirname $f] *]] { lappend r [list [file tail $g] [file size $g]] }
    return $r
}
set beside0 [v_beside $s_e]
v_sym blk_e "$PLAIN w=5"
set nl [v_nl spice]
check "V2151-E0 a sheet with an unsaved edit and two things selected: the first netlist after the save elsewhere has the saved symbol's line and the edited value" \
    [list [v_line $nl x1] [regexp {2k} [v_line $nl R2]]] {{x1 A B blk_e w=5} 1}
check "V2151-E1 held: after it the sheet is still marked changed, the same two things are selected, the view is the same, the edit is on the sheet, the sheet's file is as it was and so are the files beside it" \
    [list [expr {[v_state] eq $st0}] [lindex $st0 0] [lindex $st0 1] [expr {[v_slurp $s_e] eq $disk0}] [expr {[v_beside $s_e] eq $beside0}]] {1 1 {R2 x1} 1 1}
pcall xschem undo
check "V2151-E2 held: `u` after it takes back the edit made before the netlist: the netlist made no step of its own" \
    [pcall xschem getprop instance R2 value] 1k
pcall xschem redo
pcall xschem unselect_all
pcall xschem set_modify 0

# a symbol whose file is gone meanwhile: the netlist says what it said, nothing ends
v_block blk_g $PLAIN
set s_g [v_top top_g blk_g]
pcall xschem load $s_g
set nl [v_nl spice -nohier]
file delete [v_path blk_g symbol sym]
set nl1 [v_nl spice -nohier]
check "V2151-E3 held: a symbol whose file is gone meanwhile: a netlist of one level is written and has the line of the copy the sheet holds" \
    [list [v_line $nl x1] [v_line $nl1 x1]] {{x1 A B blk_g} {x1 A B blk_g}}

# a symbol whose file is NOT there when the sheet is read, and is saved elsewhere afterwards
v_put blk_n schematic sch "[format $HDR {}]\n$BODY"
set s_n [v_top top_n blk_n]
file delete [v_path blk_n symbol sym]
pcall xschem load $s_n
set nl [v_nl spice]
v_sym blk_n $PLAIN
set nl1 [v_nl spice]
set nl2 [v_nl spice]
check "V2151-M1 a block whose symbol's file is not there when the sheet is read: no line and no definition; the file is saved elsewhere, and the first netlist after it has both, the next is the same file" \
    [list [v_line $nl x1] [v_defs $nl blk_n] [v_line $nl1 x1] [v_defs $nl1 blk_n] [expr {$nl1 eq $nl2}]] {{} 0 {x1 A B blk_n} 1 1}

# `keep_symbols` set: the drivers keep the copies, and so does the door
v_block blk_k $PLAIN
set s_k [v_top top_k blk_k]
pcall xschem load $s_k
set nl [v_nl spice -nohier]
set ::keep_symbols 1
v_sym blk_k "$PLAIN w=7"
set nl1 [v_nl spice -nohier]
set ::keep_symbols 0
set nl2 [v_nl spice -nohier]
check "V2151-E4 with `keep_symbols` set the copy is kept (as before); the first netlist with it off has the saved symbol's line" \
    [list [v_line $nl1 x1] [v_line $nl2 x1]] {{x1 A B blk_k} {x1 A B blk_k w=7}}

# an embedded symbol is the sheet's own: a file of that name is not read over it
set EMB "\[\n[format $HDR [v_k "$PLAIN emb=1"]]\n$BOX\n\]"
v_block blk_m "$PLAIN file=1"
set s_m [v_put top_m schematic sch "[format $HDR {}]\nC {devices/vsource} 0 0 0 0 {name=V1 value=1}\nC {devices/lab_pin} 0 -30 0 0 {name=l1 lab=A}\nC {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}\nC {t/blk_m} 300 200 0 0 {name=x1 m=1 embed=true}\n$EMB\nC {devices/lab_pin} 260 200 0 0 {name=la1 lab=A}\nC {devices/lab_pin} 340 200 0 0 {name=lb1 lab=B}"]
pcall xschem load $s_m
set nl [v_nl spice -nohier]
v_sym blk_m "$PLAIN file=22"
set nl1 [v_nl spice -nohier]
check "V2151-E5 held: an embedded symbol: the netlist's line is that of the sheet's own copy before and after a file of its name is saved elsewhere" \
    [list [v_line $nl x1] [v_line $nl1 x1]] {{x1 A B blk_m emb=1} {x1 A B blk_m emb=1}}

# ---------------------------------------------------------------------------
# L: one level down; P: the saved symbol has one more pin; H: a move under way at the door
# ---------------------------------------------------------------------------
v_block inner_l $PLAIN
v_sym outer_l $PLAIN
v_put outer_l schematic sch "[format $HDR {}]\nC {devices/iopin} -200 0 0 0 {name=p1 lab=A}\nC {devices/iopin} -200 40 0 0 {name=p2 lab=B}\nC {t/inner_l} 0 0 0 0 {name=x2 m=1}\nC {devices/lab_pin} -40 0 0 0 {name=l1 lab=A}\nC {devices/lab_pin} 40 0 0 0 {name=l2 lab=B}"
set s_l [v_top top_l outer_l]
pcall xschem load $s_l
pcall xschem unselect_all
pcall xschem select instance x1
pcall xschem descend
catch {update idletasks}
set lev [pcall xschem get currsch]
set nl [v_nl spice]
v_sym inner_l "$PLAIN w=12"
set nl1 [v_nl spice]
check "V2151-L1 one level down, in the block's sheet: a symbol that sheet places is saved elsewhere, and the first netlist asked there has its line" \
    [list $lev [v_line $nl x2] [v_line $nl1 x2]] {1 {x2 A B inner_l} {x2 A B inner_l w=12}}
pcall xschem go_back
catch {update idletasks}
check "V2151-L2 held: the way back up after it: the bench is shown again, with its devices" \
    [list [pcall xschem get currsch] [file tail [pcall xschem get schname]] [expr {[v_idx x1] >= 0}] [pcall xschem get modified]] {0 top_l.sch 1 0}

v_block blk_p $PLAIN
set s_p [v_top top_p blk_p]
pcall xschem load $s_p
set nl [v_nl spice]
v_put blk_p symbol sym "[format $HDR [v_k $PLAIN]]\n$BOX\nB 5 -2.5 17.5 2.5 22.5 {name=C dir=inout}"
set nl1 [v_nl spice]
check "V2151-P1 the symbol saved elsewhere has a third pin: the first netlist after it has three nets on the instance line, as many as the definition has pins" \
    [list [llength [v_line $nl x1]] [regexp -line {^\.subckt blk_p A B C\s*$} $nl1] [llength [v_line $nl1 x1]]] {4 1 5}

## Verilog (the undo on disk): its driver drops the copies and reads the files before the
## sheet's lines, so the first netlist had the saved symbol's pins before this issue too
v_block blk_v $PLAIN
set s_v [v_top top_v blk_v]
pcall xschem load $s_v
set nl [v_nl verilog]
v_put blk_v symbol sym "[format $HDR [v_k $PLAIN]]\n$BOX\nB 5 -2.5 17.5 2.5 22.5 {name=C dir=inout}"
set nl1 [v_nl verilog]
set nl2 [v_nl verilog]
check "V2151-V1 held: Verilog: the symbol saved elsewhere has a third pin: the first netlist after it names the pin on the instance, and the next is the same file" \
    [list [regexp {\.C\M} $nl] [regexp {\.C\M} $nl1] [expr {$nl1 eq $nl2}]] {0 1 1}

v_block blk_h $PLAIN
set s_h [v_top top_h blk_h]
pcall xschem load $s_h
set nl [v_nl spice]
set c0 [pcall xschem instance_coord x1]
pcall xschem unselect_all
pcall xschem select instance x1
## the key `m` with the pointer on the block, then the pointer moved: a move under way
proc v_scr {x y} {
    set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
    return [list [expr {int(round(($x + $xo) / $zm))}] [expr {int(round(($y + $yo) / $zm))}]]
}
lassign [v_scr 300 200] sx sy
pcall xschem callback [v_canvas] 6 $sx $sy 0 0 0 0
pcall xschem callback [v_canvas] 2 $sx $sy 109 0 0 0
lassign [v_scr 360 260] sx sy
pcall xschem callback [v_canvas] 6 $sx $sy 0 0 0 0
catch {update idletasks}
set was [expr {([pcall xschem get ui_state] & 32) != 0}]
v_sym blk_h "$PLAIN w=14"
set nl1 [v_nl spice]
check "V2151-H1 a move under way when the netlist is asked, after a save elsewhere: the move is given up as before, the block is where it was, and the netlist has the saved symbol's line" \
    [list $was [expr {([pcall xschem get ui_state] & 32) != 0}] [expr {[pcall xschem instance_coord x1] eq $c0}] [v_line $nl1 x1]] \
    {1 0 1 {x1 A B blk_h w=14}}
pcall xschem unselect_all
pcall xschem set_modify 0
## a wire being drawn (the key `w`, the pointer moved): it holds no object of the sheet, and
## the door leaves it under way, as before
pcall xschem load $s_h
lassign [v_scr 700 300] sx sy
pcall xschem callback [v_canvas] 6 $sx $sy 0 0 0 0
pcall xschem callback [v_canvas] 2 $sx $sy 119 0 0 0
lassign [v_scr 760 300] sx sy
pcall xschem callback [v_canvas] 6 $sx $sy 0 0 0 0
catch {update idletasks}
set was [expr {([pcall xschem get ui_state] & 1) != 0}]
set w0 [pcall xschem get wires]
v_sym blk_h "$PLAIN w=15"
set nl1 [v_nl spice]
check "V2151-H2 a wire being drawn when the netlist is asked, after a save elsewhere: the wire is still being drawn, no wire is put on the sheet, and the netlist has the saved symbol's line" \
    [list $was [expr {([pcall xschem get ui_state] & 1) != 0}] [expr {[pcall xschem get wires] eq $w0}] [v_line $nl1 x1]] \
    {1 1 1 {x1 A B blk_h w=15}}
pcall xschem callback [v_canvas] 2 $sx $sy 65307 0 0 0
catch {update idletasks}
pcall xschem unselect_all
pcall xschem set_modify 0

# ---------------------------------------------------------------------------
# K: THE ONE STATE IN WHICH NOTHING IS READ AGAIN. A symbol the netlister made for a
# `schematic` attribute, left in the sheet's list by a netlist under `keep_symbols`, is a
# changed copy of its base. To renew it the whole list would have to be dropped, and that
# loses a symbol the sheet holds EMBEDDED (row K2 measured it: a file of its name took its
# place, in the netlist and in what the sheet would save). So while such a copy is held and
# its base was saved elsewhere, the door reads nothing, says one sentence, and the netlist is
# what it was before this issue: the sheet's lines as it read them at the first whole
# netlist (which drops the copy), the saved symbol at the second.
# ---------------------------------------------------------------------------
## the sentence, by the undo's kind (netlist_reread_kept_say()); %s is the file that was saved
set SAY_HEAD {Symbol %s was saved elsewhere and is NOT read again for this netlist: a copy of a symbol made for a schematic= attribute is still held from a netlist that kept its symbols}
set SAY_DISK "$SAY_HEAD. A whole netlist drops that copy, but that netlist itself can mix the sheet's lines with the saved definitions: make the whole netlist a second time and use the second."
set SAY_MEM "$SAY_HEAD, and with the undo buffer in memory it stays until the sheet is read again (File > Reload)."
proc v_said {fmt file} { return [expr {[info exists ::netlist_reread_said] && $::netlist_reread_said eq [format $fmt $file]}] }
v_block blk_kv $PLAIN
v_put blk_kv2 schematic sch "[format $HDR {}]\n[string map {1k 2k} $BODY]"
set s_kv [v_top top_kv blk_kv "\nC {t/blk_kv} 300 400 0 0 {name=x2 m=1 schematic=t/blk_kv2}\nC {devices/lab_pin} 260 400 0 0 {name=la2 lab=A}\nC {devices/lab_pin} 340 400 0 0 {name=lb2 lab=B}"]
pcall xschem load $s_kv
set ::keep_symbols 1
set nl [v_nl spice]
set ::keep_symbols 0
## (that symbol is in the sheet's list now: `xschem symbols derived_symbols` names it)
set made [regexp {blk_kv2} [pcall xschem symbols derived_symbols]]
v_sym blk_kv "$PLAIN w=16"
catch {unset ::netlist_reread_said}
set nl1 [v_nl spice]
set said1 [v_said $SAY_DISK t/blk_kv]
catch {unset ::netlist_reread_said}
set nl2 [v_nl spice]
set nl3 [v_nl spice]
check "V2151-K1 after a netlist under `keep_symbols` that made a symbol for a `schematic` attribute, with it off and the block's symbol saved elsewhere: the first netlist has both instance lines as the sheet read them and says in one sentence why and what takes the saved symbol; the netlist after it has the saved symbol's line on both instances and both definitions, says nothing, and the next is the same file" \
    [list $made [v_line $nl1 x1] [v_line $nl1 x2] $said1 [v_line $nl2 x1] [v_line $nl2 x2] [v_defs $nl2 blk_kv] [v_defs $nl2 blk_kv2] [info exists ::netlist_reread_said] [expr {$nl2 eq $nl3}]] \
    {1 {x1 A B blk_kv} {x2 A B blk_kv2} 1 {x1 A B blk_kv w=16} {x2 A B blk_kv2 w=16} 1 1 0 1}

## the same state on a sheet that also places an EMBEDDED symbol (a file of its name is there
## too, with another format), and with a symbol placed after the made one, so that it stands
## behind it in the list. What must hold: the embedded symbol's line, the list's names, and
## the embedded definition in what the sheet would save.
v_block blk_e $PLAIN
v_put blk_e2 schematic sch "[format $HDR {}]\n[string map {1k 2k} $BODY]"
v_block blk_late $PLAIN
v_block blk_m3 "$PLAIN file=1"
set EMB3 "\[\n[format $HDR [v_k "$PLAIN emb=1"]]\n$BOX\n\]"
set s_e [v_top top_e blk_e "\nC {t/blk_e} 300 400 0 0 {name=x2 m=1 schematic=t/blk_e2}\nC {devices/lab_pin} 260 400 0 0 {name=la2 lab=A}\nC {devices/lab_pin} 340 400 0 0 {name=lb2 lab=B}\nC {t/blk_m3} 300 600 0 0 {name=x3 m=1 embed=true}\n$EMB3\nC {devices/lab_pin} 260 600 0 0 {name=la3 lab=A}\nC {devices/lab_pin} 340 600 0 0 {name=lb3 lab=B}"]
pcall xschem load $s_e
set ::keep_symbols 1
set nl [v_nl spice]
set ::keep_symbols 0
pcall xschem instance t/blk_late 600 400 0 0 {name=x4 m=1}
set y0 [pcall xschem symbols derived_symbols]
set behind [expr {[regexp {blk_e2} $y0] && [string first blk_late $y0] > [string first blk_e2 $y0]}]
v_sym blk_e "$PLAIN w=31"
catch {unset ::netlist_reread_said}
set nl1 [v_nl spice -nohier]
set said1 [info exists ::netlist_reread_said]
set y1 [pcall xschem symbols derived_symbols]
set f_e [file join $tmp saved_e.sch]
pcall xschem saveas $f_e schematic
set txt [v_slurp $f_e]
set nl2 [v_nl spice]
set nl3 [v_nl spice]
check "V2151-K2 the same state on a sheet that also places an embedded symbol, with a later-placed symbol behind the made one: a netlist of one level says the sentence and has the block's line and the embedded symbol's line as the sheet holds them; the list's names are the same; the sheet saved to a scratch file still has its own embedded definition; the second whole netlist after it has the saved symbol and the embedded symbol's own line" \
    [list $behind $said1 [v_line $nl1 x1] [v_line $nl1 x3] [expr {$y1 eq $y0}] [expr {[regexp -all {emb=1} $txt] > 0}] [regexp -all {file=1} $txt] [v_line $nl3 x1] [v_line $nl3 x2] [v_line $nl3 x3]] \
    {1 1 {x1 A B blk_e} {x3 A B blk_m3 emb=1} 1 1 0 {x1 A B blk_e w=31} {x2 A B blk_e2 w=31} {x3 A B blk_m3 emb=1}}
pcall xschem set_modify 0

# ---------------------------------------------------------------------------
# S: only a symbol whose file is another one is read again
# ---------------------------------------------------------------------------
v_block blk_s $PLAIN
## (a device placed after the block: the block's symbol is not the last of the sheet's list)
set s_s [v_top top_s blk_s "\nC {devices/capa} 900 0 0 0 {name=C9 value=1p m=1}\nC {devices/lab_pin} 900 -30 0 0 {name=l7 lab=B}\nC {devices/lab_pin} 900 30 0 0 {name=l8 lab=0}"]
pcall xschem load $s_s
set y0 [v_syms]
set nl [v_nl spice -nohier]
set y1 [v_syms]
check "V2151-S1 held: no file is another one: a netlist of one level leaves the sheet's list of symbols as it was" \
    [list [expr {$y1 eq $y0}] [expr {[lsearch -exact $y0 t/blk_s] >= 0}] [expr {[lindex $y0 end] ne {t/blk_s}}]] {1 1 1}
v_sym blk_s "$PLAIN w=8"
set nl [v_nl spice -nohier]
set y2 [v_syms]
## (this row once pinned "it is the last of the list now". That order took a block's
## definition out of a netlist where a cell is placed under two symbols, rows T below: the
## symbol is read into the place it had, and the list's names in order are the same list)
check "V2151-S2 one symbol saved elsewhere: it is read again into the place it had: the names of the sheet's list, in order, are the same list as before, and the netlist has the saved symbol's line" \
    [list [expr {$y2 eq $y0}] [expr {[lsearch -exact $y2 t/blk_s] == [lsearch -exact $y0 t/blk_s]}] [v_line $nl x1]] {1 1 {x1 A B blk_s w=8}}
## the same size and another time: the format's length is kept, the file's time is moved on
set f [v_sym blk_s "$PLAIN w=9"]
file mtime $f [expr {[file mtime $f] + 7}]
set nl [v_nl spice -nohier]
check "V2151-S3 a save elsewhere that keeps the file's size (a later time alone) is seen too" [v_line $nl x1] {x1 A B blk_s w=9}

# ---------------------------------------------------------------------------
# J (the join of the round's netlist items; the second reader's note on this issue): WHAT THE
# READ LEANS ON. A symbol is read again at the list's END and then put where the old one
# stood: load_sym_def() must go on appending ONE record there, and remove_symbol() on the
# LAST entry must go on moving nothing (reread_symbol_in_place(), src/save.c, checks the
# first and counts on the second). Both stand; the rows fence them.
# J1: load_sym_def() through the one command that calls it for a file (`xschem
# load_symbol`): a symbol's file, and a sheet placed as a symbol that places symbols the
# list does not hold. J2: the FIRST and the LAST symbol of the list saved elsewhere at
# once (the last one is read again right behind itself), a third between them not.
# ---------------------------------------------------------------------------
set y0 [v_syms]
v_sym blk_j1 $PLAIN
set r1 [pcall xschem load_symbol [v_path blk_j1 symbol sym]]
set y1 [v_syms]
set r2 [pcall xschem load_symbol [v_path blk_s schematic sch]]
set y2 [v_syms]
check "V2151-J1 held: `xschem load_symbol` of a symbol's file, then of a sheet placed as a symbol (it places symbols of its own): each time the sheet's list is ONE longer, the names it had are the same in the same places and the new one is last" \
    [list $r1 [expr {[llength $y1] - [llength $y0]}] [expr {[lrange $y1 0 end-1] eq $y0}] [string match *blk_j1* [lindex $y1 end]] \
          $r2 [expr {[llength $y2] - [llength $y1]}] [expr {[lrange $y2 0 end-1] eq $y1}] [string match *blk_s.sch [lindex $y2 end]]] \
    {1 1 1 1 1 1 1 1}
foreach c {ja jb jc} { v_block blk_$c $PLAIN }
set b [format $HDR {}] ; set x 0
foreach c {ja jb jc} {
    append b "\nC {t/blk_$c} $x 200 0 0 {name=x$c m=1}\nC {devices/lab_pin} [expr {$x - 40}] 200 0 0 {name=la$c lab=A}\nC {devices/lab_pin} [expr {$x + 40}] 200 0 0 {name=lb$c lab=B}"
    incr x 300
}
pcall xschem load [v_put top_j schematic sch $b]
set y0 [v_syms]
set nl [v_nl spice -nohier]
set held [list [v_line $nl xja] [v_line $nl xjb] [v_line $nl xjc]]
v_sym blk_ja "$PLAIN w=1"
v_sym blk_jc "$PLAIN w=3"
set nl [v_nl spice -nohier]
set y1 [v_syms]
set nl2 [v_nl spice -nohier]
check "V2151-J2 the first and the last symbol of the sheet's list saved elsewhere at once: both are read again into their places (the list's names, in order, are the same list, the first still first and the last still last), the netlist has both saved lines and the line between them as it was, and the netlist after it is the same file" \
    [list [lindex $y0 0] [lindex $y0 end] $held [expr {$y1 eq $y0}] [v_line $nl xja] [v_line $nl xjb] [v_line $nl xjc] [expr {$nl2 eq $nl}]] \
    [list t/blk_ja t/blk_jc {{xja A B blk_ja} {xjb A B blk_jb} {xjc A B blk_jc}} 1 {xja A B blk_ja w=1} {xjb A B blk_jb} {xjc A B blk_jc w=3} 1]
## J3: the road where this issue meets issue 2149 (the last token before tcleval's closing
## parenthesis), for a block: its symbol is saved elsewhere with a format that closes right
## after @symname. The line is the saved format's (this issue) with the name on it (2149)
v_block blk_j3 $PLAIN
pcall xschem load [v_top top_j3 blk_j3]
set nl [v_nl spice]
set held [v_line $nl x1]
v_sym blk_j3 {tcleval(@name @pinlist w=1 @symname)}
set nl1 [v_nl spice]
set nl2 [v_nl spice]
set sp [v_nl spectre]
check "V2151-J3 a block whose symbol is saved elsewhere with the format tcleval(@name @pinlist w=1 @symname), which closes right after its last token: the FIRST whole netlist has the saved format's instance line with the block's name on it and one definition of the block, the next is the same file, and the Spectre netlist has the same line and one definition" \
    [list $held [v_line $nl1 x1] [v_defs $nl1 blk_j3] [expr {$nl2 eq $nl1}] [v_line $sp x1] [v_defs $sp blk_j3]] \
    [list {x1 A B blk_j3} {x1 A B w=1 blk_j3} 1 1 {x1 A B w=1 blk_j3} 1]
## J4: where this issue meets the standing check of the limits that a netlist makes (issue
## 1788; its lines are grouped since issue 2153, drc_check_as(), src/editprop.c): the
## checker a symbol names in drc= is asked from the copy the sheet holds, so after a save
## elsewhere it is the saved symbol's at the FIRST netlist
proc ::v_j4_drc {inst} { return "$inst (blk): w=0 is below what the device allows" }
v_block blk_j4 $PLAIN
pcall xschem load [v_top top_j4 blk_j4]
set nl [v_nl spice]
set d0 {} ; catch {set d0 $::devlim::netlist_drc}
v_put blk_j4 symbol sym "[format $HDR "[v_k $PLAIN]drc=\"v_j4_drc @name\"\n"]\n$BOX"
set nl [v_nl spice]
set d1 {} ; catch {set d1 $::devlim::netlist_drc}
check "V2151-J4 a block whose symbol is saved elsewhere with a drc= checker it did not have: the netlist before the save collects no finding, the FIRST netlist after it collects the checker's finding for the instance, with the sheet's cell in front" \
    [list $d0 $d1] [list {} [list {top_j4: x1 (blk): w=0 is below what the device allows}]]
rename ::v_j4_drc {}

# ---------------------------------------------------------------------------
# T: THE PLACE IN THE LIST IS KEPT. The drivers write one definition for a cell name, from
# the first symbol of the sheet's list that has the name, and none when that one is a
# primitive of the format. A symbol read again at the list's END took a block's definition
# out of the netlist where a cell is placed under two symbols.
# ---------------------------------------------------------------------------
## the tree's own example (scratch copies of the three files; the rest is read where it is):
## `cmos_inv` placed once as its sheet and twice as its symbol, which is a Verilog primitive.
## The block's sheet is saved elsewhere: the same bytes, a later time. Undo kept in memory.
set lcc [file join $tmp lcc]
file mkdir $lcc
foreach f {LCC_instances.sch cmos_inv.sch cmos_inv.sym} { file copy -force [file join $repo xschem_library examples $f] $lcc }
set pl0 $::pathlist
set ::pathlist [list $lcc [file join $repo xschem_library devices] [file join $repo xschem_library examples]]
set r {}
foreach fmt {verilog spice} {
    pcall xschem load [file join $lcc LCC_instances.sch]
    pcall xschem undo_type memory
    set n0 [v_nl $fmt -noalert]
    set y0 [v_syms]
    set f [file join $lcc cmos_inv.sch]
    file mtime $f [expr {[file mtime $f] + 3}]
    set n1 [v_nl $fmt -noalert]
    set n2 [v_nl $fmt -noalert]
    lappend r [list [regexp -all -nocase -line {^(module|\.subckt) cmos_inv\M} $n0] [regexp -all -nocase -line {^(module|\.subckt) cmos_inv\M} $n1] \
        [expr {$n1 eq $n0}] [expr {$n2 eq $n0}] [expr {[v_syms] eq $y0}]]
}
pcall xschem undo_type disk
check "V2151-T1 the example LCC_instances (a cell placed as its sheet and as its symbol), undo kept in memory, Verilog and SPICE: after the block's sheet is saved elsewhere the first netlist and the next are the netlist of before the save, byte for byte, with the block's definition, and the sheet's list is the same list" \
    $r {{1 1 1 1 1} {1 1 1 1 1}}

## a cell placed as its sheet and as a symbol that is a primitive of SPICE (bare names, a
## folder on the search path). Undo on disk: after the save elsewhere a netlist of ONE level
## (it reads the sheet again and writes no definition), then a whole netlist that keeps the
## symbols (`-keep_symbols`: the annotation's own netlist, the cellview and reroute calls)
set flat [file join $tmp flat]
file mkdir $flat
proc v_flat {name body} { global flat ; set fp [open [file join $flat $name] w] ; puts $fp $body ; close $fp ; return [file join $flat $name] }
set ::pathlist [list $flat]
v_flat blk_t.sym "[format $HDR "type=subcircuit\nformat=\"@name @pinlist PRIMLINE\"\ntemplate=\"name=x1\"\nspice_primitive=true\n"]\n$BOX"
set f_t [v_flat blk_t.sch "[format $HDR "type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"\n"]\n$BODY"]
set s_t [v_flat top_t.sch "[format $HDR {}]\nC {blk_t.sch} 300 200 0 0 {name=x1}\nC {blk_t.sym} 300 400 0 0 {name=x2}\nC {devices/lab_pin} 260 200 0 0 {name=la lab=NA}\nC {devices/lab_pin} 340 200 0 0 {name=lb lab=NB}\nC {devices/lab_pin} 260 400 0 0 {name=la2 lab=NA}\nC {devices/lab_pin} 340 400 0 0 {name=lb2 lab=NB}"]
pcall xschem load $s_t
set k0 [v_nl spice -keep_symbols]
pcall xschem load $s_t
file mtime $f_t [expr {[file mtime $f_t] + 3}]
set o1 [v_nl spice -nohier]
set k1 [v_nl spice -keep_symbols]
check "V2151-T2 a cell placed as its sheet and as a symbol that is a SPICE primitive, undo on disk: after the sheet is saved elsewhere, a netlist of one level and then a whole netlist with `-keep_symbols` has the block's definition and is the file of before the save" \
    [list [v_defs $k0 blk_t] [v_line $k0 x2] [v_defs $k1 blk_t] [expr {$k1 eq $k0}]] {1 {x2 NA NB PRIMLINE} 1 1}
pcall xschem load $s_t
pcall xschem undo_type memory
set n0 [v_nl spice]
file mtime $f_t [expr {[file mtime $f_t] + 3}]
set n1 [v_nl spice]
set n2 [v_nl spice]
pcall xschem undo_type disk
check "V2151-T3 the same cell with the undo kept in memory: the first netlist after the sheet is saved elsewhere, and the next, have the block's definition and are the file of before the save" \
    [list [v_defs $n0 blk_t] [v_defs $n1 blk_t] [expr {$n1 eq $n0}] [expr {$n2 eq $n0}]] {1 1 1 1}

# ---------------------------------------------------------------------------
# Y: A SHEET PLACED AS A SYMBOL TAKES ITS PIN ORDER FROM THE CELL'S `.sym`, and
# load_sym_def() asks the sheet's LIST for it (align_sch_pins_with_sym(), get_sym_type()).
# So the sheets placed as symbols are read again AFTER the other symbols, and all of them
# whenever a symbol was read again or a sheet's own file is another one. A cell placed as
# its sheet (x1) AND as its symbol (x2); the `.sym` is saved elsewhere with its pins in the
# other order. Every netlist is compared, whole, with the one a FRESH read of the saved files
# gives (the sheet loaded anew): the first netlist after the save and the second, a whole
# netlist and a netlist of one level, the undo on disk and in memory.
# ---------------------------------------------------------------------------
set PA "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}"
set PB "B 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
set BOXBA [string map [list "$PA\n$PB" "$PB\n$PA"] $BOX]
set KY "type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"\n"
proc v_y_fix {order} {
    global HDR BOX BODY KY
    v_flat blk_y.sym "[format $HDR $KY]\n$BOX"
    v_flat blk_y.sch "[format $HDR $KY]\n$BODY"
    set a "C {blk_y.sch} 300 200 0 0 {name=x1}"
    set b "C {blk_y.sym} 300 400 0 0 {name=x2}"
    set t "[format $HDR {}]\n[expr {$order eq {schfirst} ? "$a\n$b" : "$b\n$a"}]"
    append t "\nC {devices/lab_pin} 100 200 0 0 {name=la lab=NA}\nC {devices/lab_pin} 100 240 0 0 {name=lb lab=NB}\nC {devices/lab_pin} 260 400 0 0 {name=la2 lab=NA}\nC {devices/lab_pin} 340 400 0 0 {name=lb2 lab=NB}"
    return [v_flat top_y.sch $t]
}
foreach {row saved order what} {
    Y1 both    schfirst {the sheet and the symbol both saved, the sheet placed BEFORE the symbol}
    Y2 both    symfirst {the sheet and the symbol both saved, the sheet placed AFTER the symbol}
    Y3 symonly schfirst {only the symbol saved, the sheet placed BEFORE the symbol}
    Y4 symonly symfirst {only the symbol saved, the sheet placed AFTER the symbol}
} {
    set r {} ; set ol {}
    foreach ut {disk memory} {
        foreach a {{} -nohier} {
            set s_y [v_y_fix $order]
            pcall xschem load $s_y
            pcall xschem undo_type $ut
            set n0 [v_nl spice {*}$a]
            v_flat blk_y.sym "[format $HDR $KY]\n$BOXBA"
            if {$saved eq {both}} { set f [file join $flat blk_y.sch] ; file mtime $f [expr {[file mtime $f] + 3}] }
            set n1 [v_nl spice {*}$a]
            set n2 [v_nl spice {*}$a]
            ## the oracle: the saved files read afresh
            pcall xschem load $s_y
            pcall xschem undo_type $ut
            set nf [v_nl spice {*}$a]
            lappend r "[expr {$n1 eq $nf}][expr {$n2 eq $nf}]"
            lappend ol [list [v_line $n0 x1] [v_line $nf x1] [v_line $nf x2]]
        }
    }
    pcall xschem undo_type disk
    check "V2151-$row a cell placed as its sheet and as its symbol, the symbol saved elsewhere with its pins in the other order, $what: the first netlist and the second are the netlist a fresh read gives (undo on disk: whole, one level; undo in memory: whole, one level), and that one has both lines in the new order" \
        [list [expr {$BOXBA ne $BOX}] $r [lsort -unique $ol]] {1 {11 11 11 11} {{{x1 NA NB blk_y} {x1 NB NA blk_y} {x2 NB NA blk_y}}}}
}
# ---------------------------------------------------------------------------
# Z: THE ONE STATE ON EVERY ROAD. The copy the netlister made for a `schematic` attribute is
# held after a netlist that kept its symbols. While it is held and a symbol was saved
# elsewhere nothing is read, and one sentence says why and what to do. What to do is one
# thing with the undo on disk (a whole netlist drops the copy, and that netlist itself has
# the sheet's lines against the saved definitions: the SECOND whole netlist is the right
# one) and another with the undo in memory (the copy comes back from the undo at every
# netlist WITH its mark, mem_serialize_slot() and mem_restore_slot(): every netlist is the
# old one, whole, until the sheet is read again). The sentence names a file that WAS saved.
# ---------------------------------------------------------------------------
set BOX3 "$BOX\nB 5 -2.5 17.5 2.5 22.5 {name=C dir=inout}"
set KQ "type=subcircuit\nformat=\"@name @pinlist @symname Q=%s\"\ntemplate=\"name=x1\"\n"
## the bench: a block placed plain (x1), `base` placed with a `schematic` attribute (x2),
## another block (xq); then the state: a netlist that kept its symbols, the undo on disk
proc v_z_state {base} {
    global HDR BOX BODY KY KQ
    v_flat blk_s.sym "[format $HDR $KY]\n$BOX"
    v_flat blk_s.sch "[format $HDR $KY]\n$BODY"
    v_flat blk_s2.sch "[format $HDR $KY]\n[string map {1k 2k} $BODY]"
    v_flat blk_q.sym "[format $HDR [format $KQ 1]]\n$BOX"
    v_flat blk_q.sch "[format $HDR $KY]\n$BODY"
    set t "[format $HDR {}]\nC {blk_s.sym} 300 200 0 0 {name=x1}\nC {$base} 300 400 0 0 {name=x2 schematic=blk_s2.sch}\nC {blk_q.sym} 300 600 0 0 {name=xq}"
    foreach {x y n} {260 200 NA 340 200 NB 260 400 NA 340 400 NB 100 400 NA 100 440 NB 260 600 NA 340 600 NB} {
        append t "\nC {devices/lab_pin} $x $y 0 0 {name=l${x}_$y lab=$n}"
    }
    set s [v_flat top_s.sch $t]
    pcall xschem load $s
    pcall xschem undo_type disk
    set ::keep_symbols 1
    v_nl spice
    set ::keep_symbols 0
    set ::z_made [regexp {blk_s2} [pcall xschem symbols derived_symbols]]
    return $s
}
## the first line that opens a definition of `blk`
proc v_sub {nl blk} {
    foreach l [split $nl \n] { if {[regexp -nocase "^\\s*\\.subckt\\s+$blk\\M" $l]} { return [string trim $l] } }
    return {}
}
## the four lines that say whether a netlist is whole: both instances, both definitions
proc v_z4 {nl} { return [list [v_line $nl x1] [v_line $nl x2] [v_sub $nl blk_s] [v_sub $nl blk_s2]] }
set Z_OLD {{x1 NA NB blk_s} {x2 NA NB blk_s2} {.subckt blk_s A B} {.subckt blk_s2 A B}}
set Z_MIX {{x1 NA NB blk_s} {x2 NA NB blk_s2} {.subckt blk_s B A} {.subckt blk_s2 B A}}
set Z_NEW {{x1 NB NA blk_s} {x2 NB NA blk_s2} {.subckt blk_s B A} {.subckt blk_s2 B A}}
foreach {row box what} [list Z1 $BOXBA {with its pins in the other order} Z3 $BOX3 {with a third pin}] {
    set s_z [v_z_state blk_s.sym]
    pcall xschem undo_type memory
    v_flat blk_s.sym "[format $HDR $KY]\n$box"
    set r {} ; set sd {} ; set zl {}
    foreach k {1 2 3} {
        catch {unset ::netlist_reread_said}
        lappend zl [v_nl spice]
        lappend r [v_z4 [lindex $zl end]]
        append sd [v_said $SAY_MEM blk_s.sym]
    }
    check "V2151-$row the one state, then the undo taken to memory, then the block's symbol saved elsewhere $what: three whole netlists in a row are the old one, each with both instance lines and both definitions as the sheet read them, the same file, and each says the sentence of the undo in memory" \
        [list $::z_made [lsort -unique $r] $sd [expr {[lindex $zl 1] eq [lindex $zl 0]}] [expr {[lindex $zl 2] eq [lindex $zl 0]}]] [list 1 [list $Z_OLD] 111 1 1]
    if {$row eq {Z1}} {
        pcall xschem reload
        catch {unset ::netlist_reread_said}
        set nr1 [v_nl spice]
        set nr2 [v_nl spice]
        set saidr [info exists ::netlist_reread_said]
        pcall xschem load $s_z
        pcall xschem undo_type memory
        set nf [v_nl spice]
        check "V2151-Z2 the cure the sentence of the undo in memory names: after the sheet is read again (`xschem reload`) the netlist has both lines and both definitions in the saved order, is the one a fresh read gives, the next is the same file, and nothing is said" \
            [list [v_z4 $nr1] [expr {$nr1 eq $nf}] [expr {$nr2 eq $nr1}] $saidr] [list $Z_NEW 1 1 0]
    }
    pcall xschem undo_type disk
}
## the undo's own copies of the list with a made copy held: an edit, `u` and a redo between
## the netlists (each is a push or a pop of the whole list)
set s_z [v_z_state blk_s.sym]
pcall xschem undo_type memory
v_flat blk_s.sym "[format $HDR $KY]\n$BOXBA"
set u1 [v_nl spice]
pcall xschem setprop instance xq foo 1
set u2 [v_nl spice]
pcall xschem undo
set foo3 [pcall xschem getprop instance xq foo]
pcall xschem redo
set foo4 [pcall xschem getprop instance xq foo]
set u3 [v_nl spice]
pcall xschem undo
set u4 [v_nl spice]
check "V2151-Z7 the same road with an edit, `u`, a redo and `u` again between the netlists: the made copy keeps its mark through the undo's copies of the list (it is listed among the made symbols and not among the others), the edit is taken back and given again, and every netlist has both lines and both definitions as the sheet read them" \
    [list $::z_made [lsort -unique [list [v_z4 $u1] [v_z4 $u2] [v_z4 $u3] [v_z4 $u4]]] $foo3 $foo4 [regexp {blk_s2} [pcall xschem symbols derived_symbols]] [regexp {blk_s2} [pcall xschem symbols]]] [list 1 [list $Z_OLD] {} 1 1 0]
pcall xschem set_modify 0
pcall xschem undo_type disk
set s_z [v_z_state blk_s.sym]
v_flat blk_s.sym "[format $HDR $KY]\n$BOXBA"
catch {unset ::netlist_reread_said}
set z1 [v_nl spice]
set sd1 [v_said $SAY_DISK blk_s.sym]
catch {unset ::netlist_reread_said}
set z2 [v_nl spice]
set sd2 [info exists ::netlist_reread_said]
pcall xschem load $s_z
set zf [v_nl spice]
check "V2151-Z4 the one state with the undo on disk, the block's symbol saved elsewhere with its pins in the other order: the first whole netlist is the one of before this issue (the sheet's lines in the old order against the saved definitions) and says the sentence of the undo on disk; the cure it names holds: the second whole netlist is the one a fresh read gives and says nothing" \
    [list $::z_made [v_z4 $z1] $sd1 [v_z4 $z2] $sd2 [expr {$z2 eq $zf}]] [list 1 $Z_MIX 1 $Z_NEW 0 1]
set s_z [v_z_state blk_s.sch]
v_flat blk_q.sym "[format $HDR [format $KQ 2]]\n$BOX"
catch {unset ::netlist_reread_said}
set z1 [v_nl spice -nohier]
set sd1 [v_said $SAY_DISK blk_q.sym]
set z2 [v_nl spice]
catch {unset ::netlist_reread_said}
set z3 [v_nl spice]
check "V2151-Z5 the one state where the made copy's base is a sheet placed as a symbol that was NOT saved, and another symbol was: the sentence names the file that was saved; the netlist of one level has that symbol's old line; after a whole netlist the next has its saved line and says nothing" \
    [list $::z_made $sd1 [v_line $z1 xq] [v_line $z3 xq] [info exists ::netlist_reread_said]] {1 1 {xq NA NB blk_q Q=1} {xq NA NB blk_q Q=2} 0}
pcall xschem set_modify 0
## the tree's own example on scratch copies: the two pin lines of `cmos_inv.sym` change places
set ::pathlist [list $lcc [file join $repo xschem_library devices] [file join $repo xschem_library examples]]
set PZ "B 5 37.5 -2.5 42.5 2.5 {name=Z dir=out }\n"
set PI "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=in  goto=0 propag=0}\n"
set r {} ; set ol {}
foreach ut {disk memory} {
    foreach saved {both symonly} {
        foreach f {cmos_inv.sch cmos_inv.sym} { file copy -force [file join $repo xschem_library examples $f] $lcc }
        pcall xschem load [file join $lcc LCC_instances.sch]
        pcall xschem undo_type $ut
        set n0 [v_nl spice -noalert]
        set f [file join $lcc cmos_inv.sym]
        set t [v_slurp $f]
        lappend ol [expr {[string first "$PZ$PI" $t] >= 0}]
        set fp [open $f w] ; fconfigure $fp -translation binary ; puts -nonewline $fp [string map [list "$PZ$PI" "$PI$PZ"] $t] ; close $fp
        if {$saved eq {both}} { set f [file join $lcc cmos_inv.sch] ; file mtime $f [expr {[file mtime $f] + 3}] }
        set n1 [v_nl spice -noalert]
        set n2 [v_nl spice -noalert]
        pcall xschem load [file join $lcc LCC_instances.sch]
        pcall xschem undo_type $ut
        set nf [v_nl spice -noalert]
        lappend r "[expr {$n1 eq $nf}][expr {$n2 eq $nf}]"
        lappend ol [regexp -all -nocase -line {^\.subckt cmos_inv A Z\M} $nf]
    }
}
pcall xschem undo_type disk
check "V2151-Y5 the example LCC_instances on scratch copies, the two pin lines of `cmos_inv.sym` changed places (the sheet saved too; the symbol alone; undo on disk and in memory): the first netlist and the second are the netlist a fresh read gives, with the definition in the new order" \
    [list $r [lsort -unique $ol]] {{11 11 11 11} 1}
set ::pathlist $pl0

# ---------------------------------------------------------------------------
# U: a symbol file that is there and CANNOT BE READ keeps the copy the sheet holds, as a
# file that is gone does (row E3): nothing is dropped before the new one is in hand
# ---------------------------------------------------------------------------
v_block blk_u $PLAIN
set s_u [v_top top_u blk_u]
pcall xschem load $s_u
set nl [v_nl spice -nohier]
set f [v_sym blk_u "$PLAIN w=21"]
file attributes $f -permissions 0000
if {[file readable $f]} {
    file attributes $f -permissions 0644
    puts "skip: V2151-U1 a symbol file that cannot be read (this user reads a file of mode 000: no such file can be made here)"
} else {
    ## a whole netlist: the copy's line at the first (the driver's own read, after the
    ## sheet's lines, then finds no symbol, as before this issue)
    set nlw [v_nl spice]
    file attributes $f -permissions 0644
    set nl3 [v_nl spice]
    ## netlists of one level: the copy stays, netlist after netlist, until the file can be read
    set f [v_sym blk_u "$PLAIN w=22"]
    file attributes $f -permissions 0000
    set nl1 [v_nl spice -nohier]
    set nl2 [v_nl spice -nohier]
    file attributes $f -permissions 0644
    set nl4 [v_nl spice -nohier]
    check "V2151-U1 a symbol saved elsewhere whose file cannot be read (no permission): the first whole netlist has the line of the copy the sheet holds; once it can be read the first netlist has the saved line and the definition; netlists of one level keep the copy's line, one after the other, and take the saved symbol at the first netlist after it can be read" \
        [list [v_line $nlw x1] [v_line $nl3 x1] [v_defs $nl3 blk_u] [v_line $nl1 x1] [v_line $nl2 x1] [v_line $nl4 x1]] \
        {{x1 A B blk_u} {x1 A B blk_u w=21} 1 {x1 A B blk_u w=21} {x1 A B blk_u w=21} {x1 A B blk_u w=22}}
}
v_block blk_w $PLAIN
set s_w [v_top top_w blk_w]
pcall xschem load $s_w
set nl [v_nl spice -nohier]
set f [v_path blk_w symbol sym]
file delete $f
file mkdir $f
set nl1 [v_nl spice -nohier]
set nl2 [v_nl spice -nohier]
set nlw [v_nl spice]
file delete -force $f
check "V2151-U2 a symbol whose file is a folder now: netlists of one level keep the line of the copy the sheet holds, one after the other, and a whole netlist has it at the first" \
    [list [v_line $nl x1] [v_line $nl1 x1] [v_line $nl2 x1] [v_line $nlw x1]] {{x1 A B blk_w} {x1 A B blk_w} {x1 A B blk_w} {x1 A B blk_w}}

# ---------------------------------------------------------------------------
# W: VHDL and tEDAx: the first netlist after a save elsewhere is the one a fresh read of the
# symbols gives
# ---------------------------------------------------------------------------
foreach {row fmt word} {W1 vhdl VHDL W2 tedax tEDAx} {
    v_block blk_$fmt $PLAIN
    set s [v_top top_$fmt blk_$fmt]
    pcall xschem load $s
    set n0 [v_nl $fmt]
    v_put blk_$fmt symbol sym "[format $HDR [v_k $PLAIN]]\n$BOX\nB 5 -2.5 17.5 2.5 22.5 {name=C dir=inout}"
    set n1 [v_nl $fmt]
    pcall xschem reload_symbols
    set nf [v_nl $fmt]
    check "V2151-$row $word: the symbol saved elsewhere has a third pin: the first netlist after it is another file than before, and is the file a fresh read of the symbols gives" \
        [list [expr {[string length $n0] > 40 && ![string match {NO NETLIST*} $n0]}] [expr {$n1 ne $n0}] [expr {$n1 eq $nf}]] {1 1 1}
}

# ---------------------------------------------------------------------------
# F: saved from another tab of this xschem; an edit of the symbol that is NOT saved there
# ---------------------------------------------------------------------------
if {$have_x} {
    v_block blk_f $PLAIN
    set s_f [v_top top_f blk_f]
    pcall xschem load $s_f
    set nl [v_nl spice]
    pcall xschem new_schematic create {} [v_path blk_f symbol sym] ; update
    set w1 [pcall xschem get current_win_path]
    pcall xschem set schsymbolprop [v_k "$PLAIN tab=1"]
    pcall xschem set_modify 1
    set saved [pcall xschem save] ; update
    pcall xschem new_schematic switch .drw ; update
    set nl1 [v_nl spice]
    check "V2151-F1 the symbol is changed and saved in another tab of this xschem: the first netlist of the sheet's tab has its line and its definition" \
        [list [expr {$w1 ne {.drw}}] [regexp {tab=1} [v_slurp [v_path blk_f symbol sym]]] [v_line $nl x1] [v_line $nl1 x1] [v_defs $nl1 blk_f]] \
        {1 1 {x1 A B blk_f} {x1 A B blk_f tab=1} 1}
    pcall xschem new_schematic switch $w1 ; update
    set k2 [v_k "$PLAIN tab=2"]
    pcall xschem set schsymbolprop $k2
    pcall xschem set_modify 1
    pcall xschem new_schematic switch .drw ; update
    set nl2 [v_nl spice]
    pcall xschem new_schematic switch $w1 ; update
    check "V2151-F2 held: an edit of the symbol that is NOT saved in the other tab: the netlist takes the file, and the other tab keeps its edit and its mark" \
        [list [v_line $nl2 x1] [expr {[pcall xschem get schsymbolprop] eq $k2}] [pcall xschem get modified]] {{x1 A B blk_f tab=1} 1 1}
    pcall xschem set_modify 0
    pcall xschem new_schematic destroy $w1 {} ; update
    pcall xschem new_schematic switch .drw ; update
} else {
    puts "skip: V2151-F1 V2151-F2 the symbol saved, and edited without a save, in another tab of this xschem (no display on this arm: no second tab)"
}

# ---------------------------------------------------------------------------
# Z6: where the sentence goes when the Command window was opened and then closed (its corner
# withdraws it): into its pane, where it is when the window is opened again, AND to stderr
# ---------------------------------------------------------------------------
if {$have_x} {
    set ::pathlist [list $flat]
    set s_z [v_z_state blk_s.sym]
    v_flat blk_s.sym "[format $HDR $KY]\n$BOXBA"
    pcall ciw_create ; update
    catch {wm withdraw .ciw} ; update
    ## (with a session log the pane holds the session's earlier lines too: count what this netlist adds)
    set pane0 [expr {[winfo exists .ciw.l.t] ? [regexp -all {is NOT read again for this netlist} [.ciw.l.t get 1.0 end]] : 0}]
    set ::v_err {}
    rename puts v_puts0
    proc puts {args} { if {[lindex $args 0] eq {stderr}} { lappend ::v_err [lindex $args end] } ; return [uplevel 1 [linsert $args 0 v_puts0]] }
    catch {unset ::netlist_reread_said}
    set z1 [v_nl spice -nohier]
    rename puts {} ; rename v_puts0 puts
    set inpane [expr {[winfo exists .ciw.l.t] ? [regexp -all {is NOT read again for this netlist} [.ciw.l.t get 1.0 end]] - $pane0 : -1}]
    check "V2151-Z6 the one state with the Command window opened and then closed: the sentence is in the window's pane, once, and on stderr, once" \
        [list $::z_made [winfo exists .ciw.l.t] [winfo viewable .ciw.l.t] $inpane [llength [lsearch -all -exact $::v_err [format $SAY_DISK blk_s.sym]]]] {1 1 0 1 1}
    pcall xschem set_modify 0
    set ::pathlist $pl0
} else {
    puts "skip: V2151-Z6 the sentence with the Command window opened and then closed (no display on this arm: no Command window)"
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
