# test_text_placed_alone_2006.tcl -- issue 2006: `t` drops the selection when it starts, so
# the text is placed alone (doc/claude/issues/2006-*.md; the card
# `text-put-down-with-devices-selected-moves-them-too`).
#
# The user's steps: devices selected, `t`, a text typed, the text put down: the selected
# devices had moved with it. A symbol, a pin, a label, a graph and an image drop the
# selection when they start; the `t` key, the context menu's `Insert text` and a screen
# grab carried it along. Now the three drop it too (the `t` arm of handle_key_press() and
# the Insert text pick of context_menu_action(), src/callback.c; grabscreen(), src/draw.c).
#
#   T*  the `t` key with devices selected: what is in hand, the text put down, `u`, `U`,
#       Escape; with a wire and a label selected too; with nothing selected
#   C*  the context menu's `Insert text`: the same
#   E*  `t` while a move is under way (a device picked up with `m`): the move is given up
#       first; with `Cancel`, with the text given up, with the text put down
#   F*  the same at the context menu's `Insert text`
#   D*  `t` during a drag with the button held
#   V*  Tools > `Insert text` (the `place_text` verb): it dropped the selection before; held
#   G*  a screen grab with devices selected (display only)
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R9-G-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name text_placed_alone_2006
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# the text dialog is answered by a stand-in: a text typed, OK
rename enter_text enter_text_2006
set ::TXT HANDTEXT   ;# what the stand-in types; empty is `Cancel`
proc enter_text {args} { set ::tctx::retval $::TXT ; set ::props {} ; return }
proc tkey {} { key 116 }
# the context menu is answered by a stand-in: the entry `Insert text` picked
rename context_menu context_menu_2006
proc context_menu {args} { return 6 }
proc ctx_text {x y} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 0
    xschem callback .drw 4 $sx $sy 0 3 0 0
    xschem callback .drw 5 $sx $sy 0 3 0 1024
    update idletasks
}
proc pick2 {} { xschem unselect_all ; xschem select instance [idx R1] ; xschem select instance [idx RD] }

foreach {g door how} {T {the `t` key} {tkey} C {the context menu's `Insert text`} {ctx_text 380 60}} {
    group $g {
        start
        pick2
        set r1 [where R1] ; set rd [where RD]
        {*}$how ; hover 380 60
        check "${g}0 R1 and RD selected, $door, a text typed: the text is in hand, ALONE" \
            [list [xschem get texts] [bit 1024] [xschem get lastsel] [lsearch -all -inline -regexp [selnames] {^R}]] {1 1 1 {}}
        hover 780 560 ; clickat 780 560
        check "${g}1 the text put down far away: R1 and RD stand where they stood" \
            [list [where R1] [where RD] [xschem get texts] [xschem get modified]] [list $r1 $rd 1 1]
        esc ; ukey
        check "${g}2 ONE `u` takes the text away; the devices have not moved" \
            [list [xschem get texts] [where R1] [where RD] [xschem get instances]] [list 0 $r1 $rd 12]
        ukey
        check "${g}3 a second `u` changes nothing" [list [xschem get texts] [where R1] [where RD]] [list 0 $r1 $rd]
        Ukey
        check "${g}4 `U` puts the text back, and only the text" [list [xschem get texts] [where R1] [where RD]] [list 1 $r1 $rd]
        start
        pick2
        {*}$how ; hover 380 60
        esc
        check "${g}5 the text given up with Escape: no text, the 12 devices where they were, nothing selected" \
            [list [xschem get texts] [xschem get instances] [where R1] [where RD] [xschem get lastsel] [xschem get modified]] \
            [list 0 12 $r1 $rd 0 0]
        ukey
        check "${g}6 `u` then changes nothing" [seen] {12 3 0 0}
        start
        xschem select instance [idx V1] ; xschem select wire 0 ; xschem select instance [idx l3]
        set v1 [where V1] ; set w0 [xschem wire_coord 0] ; set l3 [where l3]
        {*}$how ; hover 380 60
        hover 780 560 ; clickat 780 560
        check "${g}7 a device, a wire and a label selected before: none of them moved with the text" \
            [list [where V1] [xschem wire_coord 0] [where l3] [xschem get texts]] [list $v1 $w0 $l3 1]
        start
        {*}$how ; hover 380 60 ; hover 780 560 ; clickat 780 560
        check "${g}8 nothing selected before: the text is put down as before" [seen] {12 3 1 1}
    }
}

# A MOVE OR A DRAG UNDER WAY when the text starts: it is given up by its own give-up before the
# selection is dropped (placed_alone(), src/callback.c). The unselect alone left the half-made
# move on the sheet: the device where the pointer was, its rubber wires, the `*`.
foreach {g door how} {E {the `t` key} {tkey} F {the context menu's `Insert text`} {ctx_text 420 80}} {
    group $g {
        start
        set rd [where RD]
        clickat 350 0 ; key 109 ; hover 420 80
        check "${g}0 RD picked up with `m` and carried away: a move is under way" [bit 32] 1
        set ::TXT {} ; {*}$how ; set ::TXT HANDTEXT
        check "${g}1 $door in mid-move, `Cancel` in the text dialog: the move is given up: RD where it stood, 3 wires, a clean title, no autosave file" \
            [list [where RD] [xschem get wires] [xschem get modified] [beside] [bit 32] [xschem get texts]] [list $rd 3 0 {} 0 0]
        hover 500 150
        check "${g}2 ...the pointer moved on carries nothing, and `u` then changes nothing" \
            [list [where RD] [ukey ; seen] [where RD]] [list $rd {12 3 0 0} $rd]
        start
        clickat 350 0 ; key 109 ; hover 420 80
        {*}$how ; hover 380 60 ; esc
        check "${g}3 $door in mid-move, a text typed, Escape: RD where it stood, no text, a clean title, no autosave file" \
            [list [where RD] [seen] [beside]] [list $rd {12 3 0 0} {}]
        ukey
        check "${g}4 `u` then brings no text and no move" [list [seen] [where RD]] [list {12 3 0 0} $rd]
        start
        clickat 350 0 ; key 109 ; hover 420 80
        {*}$how ; hover 780 560 ; clickat 780 560
        check "${g}5 $door in mid-move, a text typed and put down: RD where it stood, 3 wires, the text on the sheet" \
            [list [where RD] [xschem get wires] [xschem get texts] [xschem get modified]] [list $rd 3 1 1]
        esc ; ukey
        check "${g}6 ONE `u` takes the text away; the next changes nothing" \
            [list [xschem get texts] [ukey ; where RD] [xschem get wires]] [list 0 $rd 3]
    }
}
group D {
    start
    set rd [where RD]
    press 350 0
    lassign [scr 420 80] sx sy ; set ::LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 256
    check "D0 RD dragged with the button held: a move is under way" [bit 32] 1
    set ::TXT {} ; tkey ; set ::TXT HANDTEXT
    check "D1 `t` and `Cancel` in mid-drag: the drag is given up: RD where it stood, 3 wires, a clean title, no autosave file" \
        [list [where RD] [xschem get wires] [xschem get modified] [beside] [bit 32]] [list $rd 3 0 {} 0]
    lassign [scr 480 120] sx sy ; xschem callback .drw 6 $sx $sy 0 0 0 256
    release 480 120
    check "D2 the pointer moving on and the button let go move nothing" \
        [list [where RD] [xschem get wires] [xschem get modified] [beside]] [list $rd 3 0 {}]
}

group V {
    start
    pick2
    set r1 [where R1] ; set rd [where RD]
    xschem place_text ; hover 380 60
    check "V0 Tools > Insert text with R1 and RD selected: the text is in hand, alone (as before)" \
        [list [xschem get texts] [bit 1024] [xschem get lastsel]] {1 1 1}
    hover 780 560 ; clickat 780 560
    check "V1 put down: R1 and RD stand where they stood" [list [where R1] [where RD]] [list $r1 $rd]
}

if {$GUI} {
    group G {
        start
        pick2
        set r1 [where R1] ; set rd [where RD]
        set n0 [llength [xschem objects]]
        # the grab reads the REAL pointer (XQueryPointer): it is warped between the events
        xschem grabscreen
        event generate .drw <Motion> -warp 1 -x 200 -y 200 ; update ; after 150 ; update
        xschem callback .drw 4 200 200 0 1 0 0 ; update
        event generate .drw <Motion> -warp 1 -x 320 -y 290 ; update ; after 150 ; update
        xschem callback .drw 6 320 290 0 0 0 256 ; update
        xschem callback .drw 5 320 290 0 1 0 256 ; update
        hover 380 60
        check "G0 R1 and RD selected, a screen grab taken: the picture is in hand, ALONE" \
            [list [expr {[llength [xschem objects]] - $n0}] [bit 16384] [xschem get lastsel]] {1 1 1}
        hover 780 560 ; clickat 780 560
        check "G1 the picture put down far away: R1 and RD stand where they stood" \
            [list [where R1] [where RD] [xschem get modified]] [list $r1 $rd 1]
        esc ; ukey
        check "G2 ONE `u` takes the picture away; the devices have not moved" \
            [list [expr {[llength [xschem objects]] - $n0}] [where R1] [where RD]] [list 0 $r1 $rd]
    }
} else {
    puts "skip: G -- a screen grab needs a display and a pointer"
}

rename enter_text {} ; rename enter_text_2006 enter_text
rename context_menu {} ; rename context_menu_2006 context_menu
finish
