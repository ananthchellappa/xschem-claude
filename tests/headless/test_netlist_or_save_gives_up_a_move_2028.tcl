# test_netlist_or_save_gives_up_a_move_2028.tcl -- issue 2028: a netlist or a save that is
# asked for while a move or a copy is under way gives it up first, as Escape, `u` and `U` do
# (doc/claude/issues/2028-*.md; the card
# `netlist-or-save-in-the-middle-of-a-move-writes-the-half-made-move`, option `give-up`).
#
# The user's steps: a device clicked, `m`, the pointer moved, then Netlist (the button, `n`,
# Shift-N, ASE-L's Netlist and Run: all `xschem netlist`) or Ctrl-s. The move ended without
# being put down or given up: the device stayed beside its place with its wires stretched,
# the netlist was of that sheet, and Ctrl-s wrote it into the cell's file.
# Now door_gives_up_in_hand() (src/callback.c) gives the move or the copy up first, the way
# Escape does (abort_operation()), and door_gave_up_say() says so in one sentence; the saves
# a person asks for go through save_schematic_asked() (src/actions.c).
#
#   N*  the netlist's doors (`xschem netlist`, the key `n`, Shift-N) with a move under way
#       (pointer moved, and not moved) and a copy under way; with both undo kinds and with
#       fluid editing on and off; on a sheet with an unsaved edit and on a clean one: the
#       sheet, the netlist file byte for byte, what is selected, the user's next move of the
#       pointer, `u` and `U` to their ends, the title and the autosave file, the sentence
#   S*  the save's doors (Ctrl-s, `xschem save`, File > Save's `save_door`, `xschem saveas`,
#       and the save that Make symbol makes first: `xschem make_symbol`, the key `a`)
#       the same way: the saved file byte for byte against the one of the sheet as drawn
#   H*  a symbol, a text and a paste in hand at a save are given up first (issue 0358)
#   K*  what is kept as it was: a wire being drawn at a netlist and at a save; a save on a
#       clean sheet writes nothing and the move goes on; the autosave write with a copy in
#       hand; a netlist and a save with nothing under way say nothing; `xschem save fast`
#   E*  other things selected ride along; escape_deselects on
#   C*  Check and Save gives up what is under way before its checks: the findings are of the
#       sheet that is saved
#   P*  a paste given up at a save (after a copy, after a cut, a block merged from a file): the
#       sentence says the file is saved without it and that a paste or a merge places it
#       again, and it does
#   L*  the hierarchy list and the hierarchy print in mid-move, mid-copy and with a symbol, a
#       text, a paste after a copy or a paste after a cut in hand: given up before the walk
#       reads the sheet back; a paste's sentence says how to place it again
#   U*  the way up with Yes: a symbol or a paste in hand in the block is not saved with it
#   W*  ASE-L's trip to the bench, asked for one level down with a move under way there; and
#       asked with the selection already parked (the move cannot be given up): refused
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R10-A-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name netlist_or_save_gives_up_a_move_2028
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

# the settings of the user's form that these gestures read (src/cadence_style_rc)
proc user_settings {} {
    foreach v {cadence_compat orthogonal_wiring autotrim_wires
               fluid_enforce_invariants autosave_backup intuitive_interface} { set ::$v 1 }
    set ::enable_stretch 0
    set ::escape_deselects 0
}
set UNDO disk
set FLUID 1
proc start {} {
    fresh ; user_settings ; set ::fluid_editing $::FLUID
    catch {xschem undo_type $::UNDO} ; xschem zoom_full ; update idletasks
    set ::CIW {}
    # the status line of the case before is taken down (a held line stands until a click)
    xschem statusmsg {idle}
}
proc scr {x y} {
    set xo [xschem get xorigin]; set yo [xschem get yorigin]; set zm [xschem get zoom]
    list [expr {int(round(($x+$xo)/$zm))}] [expr {int(round(($y+$yo)/$zm))}]
}
set LAST {400 300}
proc key {k {st 0}} { lassign $::LAST mx my ; xschem callback .drw 2 $mx $my $k 0 0 $st ; update idletasks }
proc press {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0 }
proc release {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; update idletasks }
# the pointer moved with no button held: what a move by `m` or a copy by `c` follows
proc hover {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 0 }
proc clickat {x y} { press $x $y ; release $x $y }
proc ukey {} { key 117 }
proc Ukey {} { key 85 1 }
proc esc {} { key 65307 }
# the wires of the sheet, sorted; a wire of length zero shows as x,y,x,y
proc wl {} {
    set o {} ; set n [xschem get wires]
    for {set i 0} {$i < $n} {incr i} { lappend o [join [xschem wire_coord $i] ,] }
    return [lsort $o]
}
# the WHOLE selection (`xschem objects -selected`): a device by its name, anything else by its
# kind and name, so that a label or a wire that stays selected is read too
proc selnames {} {
    set o {}
    foreach e [xschem objects -selected] {
        set t [dict get $e type] ; set n [dict get $e name]
        lappend o [expr {$t eq {instance} ? $n : "$t:$n"}]
    }
    return [lsort $o]
}
proc at_of {nm} { if {[catch {xschem instance_coord $nm} c]} { return GONE } ; return [lrange $c 2 3] }
# the sheet as a designer sees it: devices, every wire, where R1 is, the texts
proc sheet {} { list [xschem get instances] [wl] [at_of R1] [xschem get texts] }
proc edit {} { xschem wire 2000 2000 2100 2000 }
proc titled {} { list [xschem get modified] [file exists $::TBB] }
proc bak {} { if {[file exists $::TBB]} { return [rbin $::TBB] } ; return nofile }
# what the Command window was told (the stand-in ends with `return`), and the status line
if {[llength [info procs ciw_echo]]} { rename ciw_echo ciw_echo_2028 }
proc ciw_echo {line {tag {}}} { lappend ::CIW $line ; return }
set CIW {}
proc told {} { set n 0 ; foreach l $::CIW { if {[string match {*given up*} $l]} { incr n } } ; return $n }
proc line {} { xschem get statusmsg }
set NL [file join $::netlist_dir tb.spice]
set MRG [file join $::scratch mrg_2028.sch]
proc nlbytes {} { if {[file exists $::NL]} { return [rbin $::NL] } ; return nofile }
# a netlist's first line of text names the file's time on some formats: none here (SPICE)
proc under_way {} { expr {([xschem get ui_state] & (32 | 64)) != 0} }

# the gestures: R1 (a wire on its upper pin, a label on its lower) clicked, then...
proc g_move {} { clickat 200 0 ; key 109 ; hover 240 30 }
proc g_still {} { clickat 200 0 ; key 109 }
# ...moved until its upper pin lies on the lower pin of V1: in mid-move the two nets are one
proc g_short {} { clickat 200 0 ; key 109 ; hover 0 60 }
proc g_copy {} { clickat 200 0 ; key 99 ; hover 240 30 }
# the doors
proc d_cmd {} { xschem netlist -erc }
proc d_n {} { key 110 }
proc d_N {} { key 78 1 }
proc d_ctrls {} { key 115 4 }
proc d_save {} { xschem save }
proc d_door {} { save_door }
proc d_saveas {} { xschem saveas $::TB schematic }
# Make symbol saves the sheet first: the command, and the key `a` (its question answered OK)
proc d_mksym {} { xschem make_symbol ; file delete -force [file join $::scratch tb.sym] }
proc d_a {} { key 97 ; file delete -force [file join $::scratch tb.sym] }
if {[llength [info commands tk_messageBox]]} { rename tk_messageBox tk_messageBox_2028 }
proc tk_messageBox {args} { return ok }
# the saved bench back as the fixture wrote it (a save of this suite wrote it)
proc tb_back {} { set f [open $::TB w] ; fconfigure $f -translation binary ; puts -nonewline $f $::TB0 ; close $f }

set SENT(move,netlist) {Move given up, as Escape does: the netlist is made from the sheet as drawn}
set SENT(copy,netlist) {Copy given up, as Escape does: the netlist is made from the sheet as drawn}
set SENT(move,save) {Move given up, as Escape does: the file is saved from the sheet as drawn}
set SENT(copy,save) {Copy given up, as Escape does: the file is saved from the sheet as drawn}
set SENT(placement,save) {Placement given up, as Escape does: the file is saved from the sheet as drawn}
set SENT(paste,save) {Paste given up, as Escape does: the file is saved without it; paste or merge it again to place it}

# ONE case of the netlist's doors: an own edit (or none), the netlist of the sheet as drawn
# taken, the gesture, the door; then everything a designer can read.
proc netlist_case {tag gesture door edited} {
    start
    if {$edited} { edit }
    set wires [xschem get wires]
    # the netlist of the sheet as drawn, by the same door, with nothing in hand
    file delete -force $::NL
    xschem unselect_all
    $door
    set nl0 [nlbytes]
    if {$edited} { xschem backup write }
    set s0 [sheet] ; set t0 [titled] ; set b0 [bak]
    file delete -force $::NL
    set ::CIW {}
    $gesture
    set was [under_way]
    $door
    set what [expr {$gesture eq {g_copy} ? {copy} : {move}}]
    check "$tag.0 the $what was under way when the door was pressed, and a netlist of the sheet as drawn was taken" \
        [list $was [expr {$nl0 ne {nofile}}]] {1 1}
    check "$tag.1 the sheet is as drawn: devices, every wire, R1 in its place" [sheet] $s0
    check "$tag.2 the netlist is byte for byte the one of the sheet as drawn" [expr {[nlbytes] eq $nl0}] 1
    check "$tag.3 R1 is still selected, alone" [selnames] R1
    hover 300 90
    check "$tag.4 the pointer moved next: nothing follows it" [list [sheet] [under_way]] [list $s0 0]
    check "$tag.5 the title and the autosave file are as before the $what" [list [titled] [expr {[bak] eq $b0}]] [list $t0 1]
    check "$tag.6 the status line says it" [line] $::SENT($what,netlist)
    check "$tag.7 the Command window was told once" [told] 1
    # the undo list against a hand list: the own edit is the only step
    ukey
    check "$tag.8 `u`: the own edit is taken back, nothing else (or nothing, with no edit)" \
        [list [xschem get wires] [at_of R1]] [list [expr {$wires - $edited}] {200 0}]
    ukey
    check "$tag.9 a second `u` changes nothing" [list [xschem get wires] [at_of R1]] [list [expr {$wires - $edited}] {200 0}]
    Ukey
    check "$tag.10 `U`: the own edit is made again" [list [xschem get wires] [at_of R1]] [list $wires {200 0}]
    Ukey
    check "$tag.11 a second `U` changes nothing: the sheet is the one drawn" [sheet] $s0
}

# ONE case of the save's doors, on a sheet with an unsaved edit: the file of the sheet as
# drawn is taken first (a save with nothing in hand), then the same edit, the gesture, the door.
proc save_case {tag gesture door what} {
    # (a netlist first, both times: it writes the nets' names on the wires, and a move or a
    # copy that starts does the same)
    start
    edit
    xschem netlist -erc
    xschem save
    set f0 [rbin $::TB]
    tb_back
    start
    edit
    xschem netlist -erc
    xschem backup write
    set s0 [sheet]
    set ::CIW {}
    $gesture
    set was [expr {[xschem get ui_state] & ~8}]
    $door
    check "$tag.0 the $what was in hand when the door was pressed" [expr {$was != 0}] 1
    check "$tag.1 the sheet is as drawn: devices, every wire, R1 in its place" [sheet] $s0
    check "$tag.2 the saved file is byte for byte the one of the sheet as drawn" [expr {[rbin $::TB] eq $f0}] 1
    check "$tag.3 the title is clean and the autosave file is gone, as after every save" [titled] {0 0}
    hover 300 90
    check "$tag.4 the pointer moved next: nothing follows it" [list [sheet] [expr {[xschem get ui_state] & ~8}]] [list $s0 0]
    check "$tag.5 the status line says it" [line] $::SENT($what,save)
    check "$tag.6 the Command window was told once" [told] 1
    ukey
    check "$tag.7 `u`: the own edit is taken back, nothing else" [list [xschem get instances] [xschem get wires] [at_of R1]] {12 3 {200 0}}
    ukey
    check "$tag.8 a second `u` changes nothing" [list [xschem get instances] [xschem get wires] [at_of R1]] {12 3 {200 0}}
    Ukey
    check "$tag.9 `U`: the own edit is made again" [list [xschem get instances] [xschem get wires] [at_of R1]] {12 4 {200 0}}
    Ukey
    check "$tag.10 a second `U` changes nothing" [sheet] $s0
    xschem set_modify 0
    tb_back
}

group N {
    foreach u {disk memory} {
        foreach fl {1 0} {
            set ::UNDO $u ; set ::FLUID $fl
            set c "N-$u-fl$fl"
            foreach {g gn} {g_move move g_short short g_still still g_copy copy} {
                foreach {d dn} {d_cmd cmd d_n n d_N N} {
                    # the whole table with the disk undo and fluid editing on (the user's
                    # form); elsewhere the command, which every other road ends in
                    if {($u ne {disk} || !$fl) && $d ne {d_cmd}} continue
                    netlist_case "$c-$gn-$dn-edited" $g $d 1
                }
            }
            netlist_case "$c-move-cmd-clean" g_move d_cmd 0
            netlist_case "$c-copy-cmd-clean" g_copy d_cmd 0
        }
    }
    set ::UNDO disk ; set ::FLUID 1
}

group S {
    foreach u {disk memory} {
        foreach fl {1 0} {
            set ::UNDO $u ; set ::FLUID $fl
            set c "S-$u-fl$fl"
            foreach {g gn what} {g_move move move g_still still move g_copy copy copy} {
                foreach {d dn} {d_ctrls ctrl-s d_save cmd d_door save_door d_saveas saveas d_mksym make_symbol d_a key-a} {
                    if {($u ne {disk} || !$fl) && $d ne {d_ctrls}} continue
                    save_case "$c-$gn-$dn" $g $d $what
                }
            }
        }
    }
    set ::UNDO disk ; set ::FLUID 1
}

# a symbol, a text and a paste in hand at a save (issue 0358: they were saved put down)
rename enter_text enter_text_2028
proc enter_text {args} { set ::tctx::retval HANDTEXT ; set ::props {} ; return }
proc g_symbol {} { xschem place_symbol devices/res.sym ; hover 700 200 }
proc g_text {} { key 116 ; hover 700 200 }
proc g_paste {} { clickat 350 0 ; key 99 4 ; key 118 4 ; hover 380 60 }
group H {
    save_case H-symbol-ctrl-s g_symbol d_ctrls placement
    save_case H-symbol-cmd g_symbol d_save placement
    save_case H-text-ctrl-s g_text d_ctrls placement
    save_case H-paste-ctrl-s g_paste d_ctrls paste
    save_case H-paste-cmd g_paste d_save paste
}
rename enter_text {}
rename enter_text_2028 enter_text

group K {
    # a wire being drawn: left as it was at a netlist and at a save (nothing of it is on the sheet)
    start ; edit
    xschem netlist -erc ; set nl0 [nlbytes] ; set s0 [sheet]
    hover 600 300 ; key 119 ; hover 700 300
    set ::CIW {}
    d_cmd
    check "K1 a wire being drawn, then a netlist: the wire still follows the pointer" [expr {([xschem get ui_state] & 1) != 0}] 1
    check "K2 ...the netlist is the one of the sheet as drawn, and nothing is said of a give-up" \
        [list [expr {[nlbytes] eq $nl0}] [told] [string match {*given up*} [line]]] {1 0 0}
    esc ; esc
    check "K3 Escape: nothing of the wire is left" [sheet] $s0
    # a clean sheet: Ctrl-s writes nothing, and the move goes on
    start
    set s0 [sheet]
    g_move
    set ::CIW {}
    d_ctrls
    check "K4 a clean sheet, a move under way, Ctrl-s: nothing is written and the move goes on" \
        [list [expr {[rbin $::TB] eq $::TB0}] [under_way] [told]] {1 1 0}
    esc
    check "K5 Escape then gives the move up: the sheet as drawn, a clean title, no autosave file" \
        [list [sheet] [titled]] [list $s0 {0 0}]
    # the autosave write with a copy in hand leaves it out and leaves it in hand (issue 2005)
    start ; edit
    g_paste
    set n [xschem get instances]
    xschem backup write
    check "K6 the autosave write with a paste in hand: the paste stays in hand, and is not in the file" \
        [list [xschem get instances] [expr {([xschem get ui_state] & 256) != 0}] [infile {name=RD}]] [list $n 1 1]
    esc
    # nothing under way: nothing is said
    start ; edit
    clickat 200 0
    set ::CIW {}
    d_cmd
    check "K7 a netlist with nothing under way says nothing of a give-up and keeps the selection" \
        [list [told] [string match {*given up*} [line]] [selnames]] {0 0 R1}
    d_ctrls
    check "K8 a save with nothing under way says nothing of a give-up" [list [told] [string match {*given up*} [line]]] {0 0}
    tb_back
    # `xschem save fast` (the program's own save of a sheet it loaded) is not such a door
    start ; edit
    g_move
    set ::CIW {}
    xschem save fast
    check "K9 `xschem save fast` with a move under way says nothing of a give-up" [told] 0
    esc
    xschem set_modify 0
    tb_back
    # a save that does not happen: the move is given up, and the sentence claims no file
    if {!$::GUI} {
        start ; edit
        set s0 [sheet]
        file attributes $::TB -permissions 0444
        g_move
        set ::CIW {}
        catch {xschem save} ans
        file attributes $::TB -permissions 0644
        check "K10 a file that cannot be written, a move, `xschem save`: answered 0, the file as it was, the `*` kept" \
            [list $ans [expr {[rbin $::TB] eq $::TB0}] [xschem get modified]] {0 1 1}
        check "K11 ...the move is given up, the sheet is as drawn, R1 still selected" [list [sheet] [under_way] [selnames]] [list $s0 0 R1]
        check "K12 ...and the sentence says no more than that" [list [line] [told]] {{Move given up, as Escape does} 1}
        xschem set_modify 0
    } else {
        puts "skip: K10-K12 -- a save that fails puts up a box on a display; read without one"
    }
}

group E {
    # other things selected ride along: three devices and a wire selected, the move, the netlist
    start ; edit
    xschem netlist -erc ; set nl0 [nlbytes]
    xschem select instance [idx V1] ; xschem select instance [idx RD] ; xschem select instance [idx R1]
    xschem select wire 0
    set sel0 [selnames] ; set s0 [sheet]
    key 109 ; hover 240 30
    d_cmd
    check "E1 four things selected and moved, then a netlist: the sheet is as drawn" [sheet] $s0
    check "E2 ...the netlist is the one of the sheet as drawn" [expr {[nlbytes] eq $nl0}] 1
    check "E3 ...and the four are still selected" [selnames] $sel0
    # escape_deselects on: the give-up still keeps what was selected
    start ; edit
    set ::escape_deselects 1
    g_move
    d_cmd
    check "E4 escape_deselects on, a move, a netlist: R1 is still selected" [selnames] R1
    start ; edit
    set ::escape_deselects 1
    g_copy
    d_cmd
    check "E5 escape_deselects on, a copy, a netlist: R1 is still selected" [selnames] R1
    set ::escape_deselects 0
}

# File > Check and Save: the give-up comes before the checks, so the findings and the
# status line are of the sheet that is saved (they were of the half-made move)
group C {
    start ; edit ; xschem netlist -erc
    check_and_save ; set l0 [line] ; set f0 [rbin $::TB] ; tb_back
    catch {destroy .chksave}
    start ; edit ; xschem netlist -erc
    g_short ; set ::CIW {}
    set r [check_and_save]
    catch {destroy .chksave}
    check "C1 a move that lays R1's pin on V1's, Check and Save: no finding, and the status line as with nothing under way" \
        [list [llength $r] [line] [expr {[line] eq $l0}]] {0 {Check and Save: 0 errors, 0 warnings, saved} 1}
    check "C2 ...the saved file is byte for byte the one of the sheet as drawn, R1 is in its place, no move is under way" \
        [list [expr {[rbin $::TB] eq $f0}] [at_of R1] [under_way]] {1 {200 0} 0}
    check "C3 ...and the Command window has the sentence, once" \
        [lsearch -all -inline -glob $::CIW {*given up*}] [list $::SENT(move,save)]
    xschem set_modify 0 ; tb_back
    start ; edit ; xschem netlist -erc
    g_paste ; set ::CIW {}
    set r [check_and_save]
    catch {destroy .chksave}
    check "C4 a paste in hand, Check and Save: the file is the one of the sheet as drawn, 12 devices, the paste's sentence once" \
        [list [expr {[rbin $::TB] eq $f0}] [xschem get instances] [lsearch -all -inline -glob $::CIW {*given up*}]] \
        [list 1 12 [list $::SENT(paste,save)]]
    xschem set_modify 0 ; tb_back
    # a sheet with no unsaved edit: the move is given up (the checks read the sheet), nothing
    # is written, and the sentence does not say that a file is saved
    start
    set t0 [file mtime $::TB]
    g_short ; set ::CIW {}
    set r [check_and_save]
    catch {destroy .chksave}
    check "C5 no unsaved edit, a move that shorts two pins, Check and Save: no finding, R1 in its place, the file not written" \
        [list [llength $r] [at_of R1] [under_way] [expr {[rbin $::TB] eq $::TB0}] [expr {[file mtime $::TB] == $t0}] [xschem get modified]] {0 {200 0} 0 1 1 0}
    check "C6 ...and the sentence says what was given up and that the checks read the sheet as drawn, once" \
        [lsearch -all -inline -glob $::CIW {*given up*}] [list {Move given up, as Escape does: the checks read the sheet as drawn}]
    start
    g_paste ; set ::CIW {}
    check_and_save
    catch {destroy .chksave}
    check "C7 the same with a paste in hand: nothing written, 12 devices, and no word of a file" \
        [list [expr {[rbin $::TB] eq $::TB0}] [xschem get instances] [lsearch -all -inline -glob $::CIW {*given up*}]] \
        [list 1 12 [list {Paste given up, as Escape does: the checks read the sheet as drawn}]]
    xschem set_modify 0
}

# a paste given up at a save: the title is clean afterwards and the block is in no file, so
# the sentence says so and how to place it again; after a copy, after a cut, and for a block
# merged from a file
group P {
    foreach {tag k inhand infile} {copy 99 13 1 cut 120 12 0} {
        start ; edit
        clickat 350 0 ; key $k 4 ; key 118 4 ; hover 380 60
        set ::CIW {}
        d_ctrls
        check "P-$tag.1 RD clicked, a $tag, Ctrl-v, the pointer moved, Ctrl-s: the sentence, once" \
            [list [line] [told]] [list $::SENT(paste,save) 1]
        check "P-$tag.2 ...a clean title, nothing in hand, and the lines of RD in the saved file" \
            [list [xschem get modified] [expr {[xschem get ui_state] & ~8}] [regexp -all -line {name=RD } [rbin $::TB]]] [list 0 0 $infile]
        hover 420 100 ; key 118 4 ; hover 440 120
        check "P-$tag.3 a paste again, as the sentence says: the block is on the pointer again" \
            [list [xschem get instances] [expr {([xschem get ui_state] & 256) != 0}]] [list $inhand 1]
        clickat 440 120
        check "P-$tag.4 ...and a click puts it down: it is on the sheet, and the title has its `*`" \
            [list [xschem get instances] [has RD] [expr {([xschem get ui_state] & 256) != 0}] [xschem get modified]] [list $inhand 1 0 1]
        xschem set_modify 0 ; tb_back
    }
    # a block merged from a file (File > Merge): a paste does not bring it back, a merge does
    wfile $::MRG "$::head\nC {devices/res} 0 0 0 0 {name=RM value=5k}"
    start ; edit
    xschem merge $::MRG ; hover 700 200
    set was [list [xschem get instances] [expr {([xschem get ui_state] & 256) != 0}]]
    set ::CIW {}
    d_ctrls
    check "P-merge.1 a block merged from a file in hand (13 devices), Ctrl-s: the sentence, once" \
        [list $was [line] [told]] [list {13 1} $::SENT(paste,save) 1]
    check "P-merge.2 ...a clean title, 12 devices, and no line of the merged block in the saved file" \
        [list [xschem get modified] [xschem get instances] [regexp -all -line {name=RM } [rbin $::TB]]] {0 12 0}
    xschem merge $::MRG ; hover 720 220 ; clickat 720 220
    check "P-merge.3 a merge again, as the sentence says, and a click: the block is on the sheet" \
        [list [xschem get instances] [has RM] [expr {([xschem get ui_state] & 256) != 0}]] {13 1 0}
    xschem set_modify 0 ; tb_back
    file delete -force $::MRG
}

# the hierarchy list and the hierarchy print read the sheet back as the netlist does: a move
# in mid-air became a finished edit, a symbol in hand an instance of the sheet
rename enter_text enter_text_2028L
proc enter_text {args} { set ::tctx::retval HANDTEXT ; set ::props {} ; return }
group L {
    set ps [file join $::scratch hp_2028.ps]
    foreach {door cmd tail} [list \
            list  {xschem list_hierarchy} {the hierarchy list is made from the sheet as drawn} \
            print [list xschem hier_psprint $ps] {the hierarchy print is made from the sheet as drawn}] {
        foreach {g what sel} {g_move Move R1 g_copy Copy R1 g_symbol Placement {}} {
            start ; edit ; set s0 [sheet]
            $g
            set was [expr {([xschem get ui_state] & ~8) != 0}]
            set ::CIW {}
            set rc [catch $cmd ans]
            check "L-$door-$what.1 in hand, then the hierarchy $door: it answers, and the sheet is as drawn" \
                [list $was $rc [sheet]] [list 1 0 $s0]
            check "L-$door-$what.2 the sentence, once" [list [line] [told]] [list "$what given up, as Escape does: $tail" 1]
            check "L-$door-$what.3 what was selected before the gesture is selected" [selnames] $sel
            hover 300 90
            check "L-$door-$what.4 the pointer moved next: nothing follows it" [sheet] $s0
            ukey
            check "L-$door-$what.5 `u`: the own edit is taken back, nothing else" [list [xschem get instances] [xschem get wires] [at_of R1]] {12 3 {200 0}}
            ukey
            check "L-$door-$what.6 a second `u` changes nothing" [list [xschem get instances] [xschem get wires] [at_of R1]] {12 3 {200 0}}
            file delete -force $ps
            xschem set_modify 0
        }
        # a text, a paste after a copy and a paste after a cut in hand. For a paste the
        # sentence says that the list (the print) is made without it and how to place it
        # again; the cut block is the block x1, so the list has one sheet less
        set made [expr {$door eq {list} ? {the hierarchy list is made} : {the hierarchy print is made}}]
        foreach {g what dev lines again} {text Placement 12 2 12 copy Paste 12 2 13 cut Paste 11 1 12} {
            start ; edit
            switch $g {
                text { g_text }
                copy { g_paste }
                cut  { clickat 500 0 ; key 120 4 ; key 118 4 ; hover 520 60 }
            }
            set was [expr {([xschem get ui_state] & ~8) != 0}]
            set ::CIW {}
            set rc [catch $cmd ans]
            set n [expr {$door eq {list} ? [llength [split [string trim $ans] \n]] : [file exists $ps]}]
            check "L-$door-$g.1 a $g in hand, then the hierarchy $door: it answers; devices, texts and the edit on the sheet; nothing in hand" \
                [list $was $rc [xschem get instances] [xschem get texts] [xschem get wires] [expr {[xschem get ui_state] & ~8}]] [list 1 0 $dev 0 4 0]
            check "L-$door-$g.2 the sheets the list names (the print: its file is there)" $n [expr {$door eq {list} ? $lines : 1}]
            check "L-$door-$g.3 the sentence, once" [list [line] [told]] \
                [list [expr {$what eq {Paste} ? "Paste given up, as Escape does: $made without it; paste or merge it again to place it" : "Placement given up, as Escape does: $tail"}] 1]
            if {$what eq {Paste}} {
                hover 560 100 ; key 118 4 ; hover 580 120 ; clickat 580 120
                check "L-$door-$g.4 a paste again, as the sentence says, and a click: the block is on the sheet" \
                    [list [xschem get instances] [expr {$g eq {cut} ? [has x1] : [has RD]}] [expr {([xschem get ui_state] & 256) != 0}]] [list $again 1 0]
            }
            file delete -force $ps
            xschem set_modify 0
        }
    }
}

rename enter_text {}
rename enter_text_2028L enter_text

# the way up with Yes at its question (`Save changes to this cell before returning to the
# upper level?`): a symbol or a paste still in hand in the block is given up before that save
set BLK [file join $::scratch blk.sch]
set BLK0 [rbin $BLK]
proc resn {f} { regexp -all -line {^C \{devices/res(\.sym)?\}} [rbin $f] }
rename ask_save ask_save_2028
proc ask_save {args} { incr ::ASKED ; return yes }
group U {
    foreach {g what} {g_symbol placement g_paste_blk paste} {
        start
        set ::ASKED 0
        down x1
        xschem wire 2000 2000 2100 2000
        if {$g eq {g_symbol}} { g_symbol } else { clickat 100 0 ; key 99 4 ; key 118 4 ; hover 160 60 }
        set was [list [xschem get instances] [expr {([xschem get ui_state] & ~8) != 0}]]
        set ::CIW {}
        xschem go_back 1
        check "U-$what.0 in the block, an edit, a $what in hand (4 devices), the way up, Yes: asked once, and up" \
            [list $was $::ASKED [at]] {{4 1} 1 {0 tb.sch}}
        check "U-$what.1 the block's file holds its one resistor and the edit: the $what was not saved" \
            [list [resn $::BLK] [regexp -all -line {^N } [rbin $::BLK]]] {1 3}
        check "U-$what.2 the sentence, once" [list [line] [told]] [list $::SENT($what,save) 1]
        set f [open $::BLK w] ; fconfigure $f -translation binary ; puts -nonewline $f $::BLK0 ; close $f
        xschem set_modify 0
    }
}
rename ask_save {}
rename ask_save_2028 ask_save

# ASE-L's trip to the bench and back (ase::with_design_current), asked for from one level down
# with a move under way there: the move is given up before the trip leaves the sheet. LAST: on
# the code before the cure the trip left the move's bit up over the bench and could end in a
# crash (signal 11), which ends the suite.
group W {
    start
    xschem netlist -erc ; set nl0 [nlbytes]
    down x1
    xschem wire 2000 2000 2100 2000
    set w0 [wl]
    clickat 100 0 ; key 109 ; hover 140 30
    check "W0 one level down in the block, an edit, R1 clicked, `m`, the pointer moved: the move is under way" \
        [list [at] [under_way] [expr {[wl] ne $w0}]] {{1 blk.sch} 1 1}
    set ::CIW {}
    set ::W_IN {}
    set rc [catch {ase::with_design_current $::TB {
        set ::W_IN [list [at] [under_way]] ; xschem netlist -erc }} e]
    check "W1 ASE-L's trip to the bench and its netlist ran: at the bench no move was under way" \
        [list $rc $::W_IN] {0 {{0 tb.sch} 0}}
    check "W2 the bench's netlist is byte for byte the one of the sheet as drawn" [expr {[nlbytes] eq $nl0}] 1
    check "W3 back in the block: its sheet is as before the move, the edit is there, R1 is selected" \
        [list [at] [expr {[wl] eq $w0}] [at_of R1] [selnames]] {{1 blk.sch} 1 {100 0} R1}
    check "W4 the Command window was told once, and no move is under way" [list [told] [under_way]] {1 0}
    hover 180 60
    check "W5 the pointer moved next: nothing follows it" [list [expr {[wl] eq $w0}] [at_of R1]] {1 {100 0}}
    xschem unselect_all
    xschem set_modify 0 ; xschem go_back 0 ; xschem set_modify 0
    # the selection parked BEFORE the trip is asked (Find's hold): the move's bit stands with
    # nothing selected and cannot be given up. The trip is refused, and nothing is touched
    start
    down x1
    set w0 [wl]
    clickat 100 0 ; key 109 ; hover 140 30
    set wm [wl]
    set h [ase::ui::var_find_hold]
    set ::CIW {} ; set ::W_IN2 0
    set rc [catch {ase::with_design_current $::TB {set ::W_IN2 1}} e]
    check "W6 the selection parked, then the trip: refused with the engine's own sentence, and the trip's script did not run" \
        [list $rc $e $::W_IN2] \
        {1 {ase: a placement, a move or a drawing is under way in this window; end it or press Esc, then ask again} 0}
    check "W7 nothing was touched: still in the block, its sheet as the move had it, the move's bit up, nothing said" \
        [list [at] [expr {[wl] eq $wm}] [under_way] [told]] {{1 blk.sch} 1 1 0}
    ase::ui::var_find_release $h
    check "W8 the hold released: the selection is back and the move is under way as before" [list [selnames] [under_way]] {R1 1}
    esc
    check "W9 Escape then gives the move up: the block's sheet as before the move" [list [expr {[wl] eq $w0}] [under_way]] {1 0}
    xschem unselect_all
    xschem set_modify 0 ; xschem go_back 0 ; xschem set_modify 0
}

rename ciw_echo {}
if {[llength [info procs ciw_echo_2028]]} { rename ciw_echo_2028 ciw_echo }
rename tk_messageBox {}
if {[llength [info commands tk_messageBox_2028]]} { rename tk_messageBox_2028 tk_messageBox }

finish
