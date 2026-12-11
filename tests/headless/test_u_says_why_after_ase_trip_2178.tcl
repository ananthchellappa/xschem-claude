# test_u_says_why_after_ase_trip_2178.tcl -- issue 2178: `u` says one sentence when the undo list
# could not be kept across ASE-L's trip to the design and back, and when a thing in hand was
# given up by the trip (doc/claude/issues/2178-*.md; the card
# `u-says-nothing-when-the-undo-list-could-not-be-kept-across-ase-ls-trip`).
#
# The user's steps: inside a block, an edit; a copy on the pointer (Ctrl-c, Ctrl-v); ASE-L's
# Results > `Highlight Non-Converged Nodes` takes the window to the design and back; the copy
# is gone; `u`: nothing changes and nothing was said. Now the trip notes why at its end
# (undo_trip_back(), src/save.c) and `u` says it (undo_park_say()), as issue 2048's `u` after
# a way up: the short form in the status line, the whole sentence in the Command window.
# Nothing is said during the trip.
#
#   H*  something in hand when the trip starts: with a step on the list, and with none
#   S*  the sheet did not come back as it was left
#   K*  the undo switched meanwhile: to the other kind; off (nothing while it is off)
#   N*  not said: the list was kept; no step and nothing in hand; the bench with no trip; the
#       undo off before the trip; a trip that ended above; after an edit of one's own; `U`
#   T*  a SECOND trip before the `u` (from inside a block every press of Netlist, Run or
#       Recreate is a trip): the note is carried, for each of the three causes; nothing is said
#       during the second trip; not carried over an edit of one's own, nor back after the
#       designer left the sheet; eight trips with an edit before each stay quiet
#   W*  the netlister's names in the wires (issue 2118's comparison leaves the `lab` attribute
#       of every wire out): a wire in the block, File > Save, a netlist of the design, `u`
#       takes the wire back and says nothing, three times over; an unsaved wire after a
#       netlist; a wire with another attribute too; after `u` and `U` the same netlist;
#       controls: a wire's place, a wire's other attribute, a device's text differ: the list
#       is given up and the sentence is said; only the `lab` of a wire differs: kept
#   P*  (a display) every short form fits the status line at the editor's own window width
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R12-G-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name u_says_why_after_ase_trip_2178
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

set HEAD {Undo: nothing to take back after ASE-L went up and back: }
set WHY(sheet) {this sheet may not be as it was left.}
set WHY(hand)  {a thing in hand was given up.}
set WHY(kind)  {the undo was switched meanwhile.}
proc brief {k} { return "$::HEAD$::WHY($k)" }
# the whole sentence, as the Command window gets it (a display only: without one nothing is told)
proc whole {cell k} {
    return "Undo: nothing to take back on $cell after ASE-L took this window up to the design and back: $::WHY($k) Edits made from now on can be undone."
}
# the Command window, by a stand-in that answers nothing (and ends with return)
rename ciw_echo ciw_echo_2178
proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
set ::said {}
proc told {cell k} { llength [lsearch -all -exact $::said [whole $cell $k]] }
set TOLD [expr {$GUI ? 1 : 0}]
set ::BRIEFS [dict create]

proc kind {k} { xschem undo_type memory ; xschem undo_type $k ; set ::undo_type $k }
proc other {k} { expr {$k eq {disk} ? {memory} : {disk}} }
proc into {} { set ::descend_readonly 0 ; down x1 }
# the way down with a HIGHLIGHT standing on the bench (group W). While something is highlighted
# in the window every way down names the nets of the sheet it enters (descend_schematic(),
# src/actions.c), and so does every way home of a trip: the netlister's name is then in the
# window's wires. In a session of ASE-L a highlight stands after its entries; without this
# line the wires of this fixture come home as the file holds them and the rows of the
# designer's flow pass on any code.
proc intoh {} { xschem hilight_netname IN ; set ::hl [xschem get hilight_nets] ; into }
proc trip {{script {list ok}}} { catch {ase::with_design_current $::TB $script} e ; return $e }
proc home {} {
    set g 0
    while {[xschem get currsch] > 0 && [incr g] < 9} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
}
# what is in hand: a move, a copy, a paste, a symbol, a text or a pin being placed
proc inhand {} { expr {([xschem get ui_state] & (32|64|256|1024|8192|16384)) != 0} }
proc stands {} { list [at] [xschem get instances] [xschem get wires] }
# `u` (or `U`) by its key with a mark in the status line first: what the line reads after it
# ("-" when the key said nothing there)
proc says {{k u}} {
    xschem statusmsg {MARK}
    set ::said {}
    if {$k eq {u}} { ukey } else { Ukey }
    set t [xschem get statusmsg]
    if {$t eq {MARK}} { return - }
    return $t
}
# 1 when a line is none of this issue's and none of issue 2048's
proc quiet {t} { expr {![string match {Undo: nothing to take back*} $t]} }
# the block's file, and a block whose resistor is not yet wired to its pin A (group W: the
# designer's wire 100 -100 100 -30 connects them, and the netlist shows it)
set BLK [file join $scratch blk.sch]
set BLK0 [rbin $BLK]
set BLKW [string map [list "N 100 -100 100 -30 {}\n" {}] $BLK0]
proc wbin {p body} { set f [open $p w] ; fconfigure $f -translation binary ; puts -nonewline $f $body ; close $f }
# the bench's netlist, written on the bench (the work of a trip): its text
proc nl {} {
    xschem set netlist_type spice
    xschem netlist
    set p [file join $::netlist_dir tb.spice]
    if {![file exists $p]} { return {} }
    return [rbin $p]
}
# the line of the block's resistor in a netlist (inside `.subckt blk`)
proc r1line {t} {
    set o {} ; set in 0
    foreach l [split $t \n] {
        if {[string match -nocase {.subckt blk *} $l]} { set in 1 } \
        elseif {[string match -nocase {.ends*} $l]} { set in 0 } \
        elseif {$in && [string match {R1 *} $l]} { set o [string trim $l] }
    }
    return $o
}
# the work of a trip that changes the block's file on disk while the window is above
proc refile {script} { set t [rbin $::BLK] ; eval $script ; wbin $::BLK $t ; return ok }

foreach K {disk memory} {
    group H-$K {
        # a step on the list AND a copy on the pointer
        start ; kind $K ; into
        xschem wire 300 300 400 300
        clickat 100 0 ; key 99 4 ; key 118 4 ; hover 140 60
        set hand [inhand]
        xschem statusmsg {MARK} ; set ::said {}
        set r [trip]
        set during [list [xschem get statusmsg] [lsearch -all -glob $::said {Undo: nothing to take back*}]]
        set after [list [inhand] [stands]]
        set t [says]
        if {[string match "$::HEAD*" $t]} { dict set ::BRIEFS hand $t }
        check "G2178-H1-$K a wire, then a copy on the pointer (Ctrl-c, Ctrl-v), ASE-L's trip: the copy is given up and the wire stays, as before; `u` changes nothing and now SAYS why in the status line" \
            [list $hand $r $after $t [stands]] [list 1 ok {0 {{1 blk.sch} 3 3}} [brief hand] {{1 blk.sch} 3 3}]
        check "G2178-H1b-$K ...and nothing of it was said during the trip: the status line and the Command window are as the trip found them" \
            $during {MARK {}}
        check "G2178-H2-$K ...the Command window gets the whole sentence with the sheet's name, once (a display)" \
            [told blk.sch hand] $TOLD
        check "G2178-H3-$K ...`u` again says it again (it is still true); `U` says nothing of it" \
            [list [says] [quiet [says U]]] [list [brief hand] 1]
        xschem wire 300 500 400 500
        check "G2178-H4-$K ...after an edit of one's own `u` takes it back and says nothing of it, and `u` at the end of that list says nothing of it either" \
            [list [quiet [says]] [xschem get wires] [quiet [says]] [xschem get wires]] {1 3 1 3}
        home
        # no step on the list, a symbol being placed
        start ; kind $K ; into
        xschem place_symbol colib/blk.sym ; hover 620 -280
        set hand [inhand]
        set r [trip]
        set after [list [inhand] [stands]]
        check "G2178-H5-$K no edit in the block, a symbol being placed, the trip: the symbol is given up; `u` says so" \
            [list $hand $r $after [says] [told blk.sch hand]] [list 1 ok {0 {{1 blk.sch} 3 2}} [brief hand] $TOLD]
        home
    }
    group S-$K {
        start ; kind $K ; into
        xschem wire 300 300 400 300 ; xschem set_modify 0
        trip
        set t [says]
        if {[string match "$::HEAD*" $t]} { dict set ::BRIEFS sheet $t }
        check "G2178-S1-$K the unsaved mark taken off by a script before the trip: the block comes back as its file holds it (no wire), the list is given up, and `u` says that the sheet may not be as it was left" \
            [list [stands] $t [told blk.sch sheet] [stands]] [list {{1 blk.sch} 3 2} [brief sheet] $TOLD {{1 blk.sch} 3 2}]
        home
    }
    group K-$K {
        start ; kind $K ; into
        xschem wire 300 300 400 300
        trip [list xschem undo_type [other $K]]
        set ::undo_type [other $K]
        set t [says]
        if {[string match "$::HEAD*" $t]} { dict set ::BRIEFS kind $t }
        check "G2178-K1-$K the undo switched to the other kind during the trip: the wire stays, `u` takes nothing back and says so" \
            [list [stands] $t [told blk.sch kind]] [list {{1 blk.sch} 3 3} [brief kind] $TOLD]
        home
        kind $K
        start ; kind $K ; into
        xschem wire 300 300 400 300
        trip {xschem set no_undo 1}
        set off [says]
        xschem set no_undo 0
        check "G2178-K2-$K the undo switched off during the trip: `u` says nothing of it while it is off, and says why once it is on again" \
            [list [quiet $off] [says]] [list 1 [brief kind]]
        home
    }
    group N-$K {
        start ; kind $K ; into
        xschem wire 300 300 400 300
        trip
        set t1 [says] ; set w1 [xschem get wires]
        check "G2178-N1-$K the list was kept (a wire, the trip): `u` takes the wire back and says nothing of it; `u` at the list's end says nothing of it" \
            [list [quiet $t1] $w1 [quiet [says]]] {1 2 1}
        home
        start ; kind $K ; into
        trip
        check "G2178-N2-$K no step and nothing in hand at the trip: `u` says nothing of it" [quiet [says]] 1
        home
        start ; kind $K
        xschem wire 2000 2000 2100 2000
        trip
        check "G2178-N3-$K the window on the bench itself (no trip is made): `u` takes the wire back and says nothing of it" \
            [list [quiet [says]] [xschem get wires]] {1 3}
        home
        start ; kind $K ; into
        xschem wire 300 300 400 300 ; xschem set no_undo 1
        trip
        xschem set no_undo 0
        check "G2178-N4-$K the undo off BEFORE the trip, on again after it: nothing was kept, and `u` says nothing of it (it was not switched during the trip)" [quiet [says]] 1
        home
        # a trip that ended above: the block's file is away when the trip comes home
        start ; kind $K ; into
        xschem place_symbol colib/blk.sym ; hover 620 -280
        set blk [file join $scratch blk.sch]
        set r [trip [list file rename -force $blk $blk.away]]
        file rename -force $blk.away $blk
        check "G2178-N5-$K a thing in hand, and the trip ends on the bench (the block's file was away): on the bench `u` says nothing of this issue" \
            [list [string match {*could not put you back*} $r] [at] [quiet [says]]] {1 {0 tb.sch} 1}
        home
    }
    group T-$K {
        # each of the three causes: the trip that gives the list up, then a SECOND trip before any
        # `u`, and two more after the first `u`
        foreach {c stage} {
            hand  {xschem wire 300 300 400 300 ; clickat 100 0 ; key 99 4 ; key 118 4 ; hover 140 60 ; trip}
            sheet {xschem wire 300 300 400 300 ; xschem set_modify 0 ; trip}
            kind  {xschem wire 300 300 400 300 ; trip [list xschem undo_type [other $K]] ; set ::undo_type [other $K]}
        } {
            start ; kind $K ; into
            eval $stage
            xschem statusmsg {MARK} ; set ::said {}
            set r [trip]
            set during [list [xschem get statusmsg] [lsearch -all -glob $::said {Undo: nothing to take back*}]]
            set t [says]
            set n [told blk.sch $c]
            trip ; trip
            check "G2178-T-$c-$K the list given up by a trip ($c), then a SECOND trip before any `u`: nothing is said during it, and `u` still says why, in the status line and (a display) once in the Command window; after two trips more `u` says it again" \
                [list $r $during $t $n [says]] [list ok {MARK {}} [brief $c] $TOLD [brief $c]]
            home
            kind $K
        }
        start ; kind $K ; into
        set q 0
        for {set i 1} {$i <= 8} {incr i} {
            xschem wire [expr {300 + 10*$i}] 500 [expr {305 + 10*$i}] 500
            set w0 [xschem get wires]
            trip
            if {[quiet [says]] && [xschem get wires] == $w0 - 1} { incr q }
            Ukey
        }
        check "G2178-T-quiet-$K eight trips in a row, an edit before each and `u` after each: every `u` takes its edit back and says nothing of it" $q 8
        home
        start ; kind $K ; into
        xschem wire 300 300 400 300 ; clickat 100 0 ; key 99 4 ; key 118 4 ; hover 140 60 ; trip
        xschem wire 300 500 400 500
        trip
        check "G2178-T-own-$K the note waits, then an edit of one's own and a second trip: that list is kept, `u` takes the edit back and says nothing of it, and `u` at the end of that list says nothing of it either" \
            [list [quiet [says]] [xschem get wires] [quiet [says]] [xschem get wires]] {1 3 1 3}
        home
        start ; kind $K ; into
        xschem wire 300 300 400 300 ; xschem set_modify 0 ; trip
        clickat 100 0 ; key 99 4 ; key 118 4 ; hover 140 60
        trip
        check "G2178-T-newer-$K the note of one cause waits (the sheet), the second trip gives up a thing in hand: `u` says the newer cause" [says] [brief hand]
        home
        start ; kind $K ; into
        xschem wire 300 300 400 300
        trip {xschem set no_undo 1}
        trip
        set off [says]
        xschem set no_undo 0
        check "G2178-T-off-$K the undo switched off during the first trip, a second trip while it is off: `u` says nothing of it while it is off, and says why once it is on again" \
            [list [quiet $off] [says]] [list 1 [brief kind]]
        home
        start ; kind $K ; into
        xschem wire 300 300 400 300 ; clickat 100 0 ; key 99 4 ; key 118 4 ; hover 140 60 ; trip
        xschem set_modify 0 ; xschem go_back 0 ; into
        trip
        check "G2178-T-left-$K the note waits, the designer goes up and comes down again (that load takes the note off, as before), then a trip: `u` says nothing of it" [quiet [says]] 1
        home
    }
    group W-$K {
        # for the length of this group the block's resistor is not wired to its pin A
        wbin $BLK $BLKW
        # the designer's ordinary flow: a wire, File > Save, a netlist of the design, `u`
        start ; kind $K ; intoh
        set o {}
        foreach w {{100 -100 100 -30} {100 -100 60 -100} {300 300 400 300}} {
            xschem wire {*}$w
            xschem save
            set w0 [xschem get wires]
            set n [trip nl]
            set t [says]
            lappend o "[expr {[xschem get wires] - $w0}]:[quiet $t]:[r1line $n]"
            Ukey
        }
        check "G2178-W1-$K a wire in the block, File > Save, a netlist of the design (the trip's work), `u`: the wire is taken back and nothing is said, three times over (a wire that joins the resistor to pin A, one that lengthens that net, one that hangs free); the netlist had the resistor on A" \
            [list $::hl {*}$o] {1 {-1:1:R1 A B 1k} {-1:1:R1 A B 1k} {-1:1:R1 A B 1k}}
        home ; wbin $BLK $BLKW
        # after a netlist of the session: a wire NOT saved (the trip of `Highlight Non-Converged
        # Nodes` from an edited block), and a wire that has another attribute too
        start ; kind $K ; intoh
        trip nl
        xschem wire 100 -100 100 -30
        set w0 [xschem get wires]
        trip
        set a "[quiet [says]]:[expr {[xschem get wires] - $w0}]"
        Ukey
        xschem wire 300 300 400 300 -1 {bus=true}
        xschem save
        set w0 [xschem get wires]
        trip nl
        set b "[quiet [says]]:[expr {[xschem get wires] - $w0}]"
        check "G2178-W2-$K after a netlist of the session, a wire drawn and not saved, a trip that writes no netlist: `u` takes it back and says nothing; a saved wire that has another attribute too (`bus=true`), a netlist: the same" \
            [list $a $b] {1:-1 1:-1}
        home ; wbin $BLK $BLKW
        # `u`, then `U`: the sheet netlists as before the `u` (and between them it does not)
        start ; kind $K ; intoh
        xschem wire 100 -100 100 -30 ; xschem save
        set n1 [trip nl]
        ukey ; xschem save
        set nu [trip nl]
        Ukey ; xschem save
        set n2 [trip nl]
        check "G2178-W3-$K a wire, File > Save, a netlist; `u` (saved, a netlist: the resistor is off A); `U` (saved, a netlist): the netlist is the one before the `u`, byte for byte" \
            [list [r1line $n1] [expr {[r1line $nu] ne [r1line $n1] && [r1line $nu] ne {}}] [expr {$n2 eq $n1}] [expr {[string length $n1] > 50}]] {{R1 A B 1k} 1 1 1}
        home ; wbin $BLK $BLKW
        # controls: the block's file is changed on disk while the window is above
        set o {}
        foreach {c script} {
            lab   {regsub {N 100 -100 100 -30 \{[^\}]*\}} $t {N 100 -100 100 -30 {lab=OTHER}} t}
            order {regexp {N 100 -100 100 -30 \{[^\}]*\}\n} $t rec ; set t [string map [list $rec {}] $t] ; regsub {N } $t "${rec}N " t}
            place {regsub {N 100 -100 100 -30 \{[^\}]*\}} $t {N 100 -100 100 -40 {}} t}
            attr  {regsub {N 100 -100 100 -30 \{[^\}]*\}} $t {N 100 -100 100 -30 {bus=true}} t}
            text  {regsub {name=R1 value=1k} $t {name=R1 value=2k} t}
        } {
            start ; kind $K ; into
            xschem wire 100 -100 100 -30 ; xschem save
            set w0 [xschem get wires]
            set r [trip [list refile $script]]
            set t [says]
            lappend o "$c:$r:[expr {[xschem get wires] - $w0}]:[expr {[quiet $t] ? {quiet} : $t eq [brief sheet] ? {sheet} : $t}]"
            home ; wbin $BLK $BLKW
        }
        check "G2178-W4-$K controls, the block's file changed while the window is above: ONLY the `lab` attribute of the wire differs, or only the ORDER of the wires in the file: the list is kept (`u` takes the wire back, nothing said); the wire's place differs, the wire has another attribute, a device's text differs: the list is given up and `u` says that the sheet may not be as it was left" \
            $o {lab:ok:-1:quiet order:ok:-1:quiet place:ok:0:sheet attr:ok:0:sheet text:ok:0:sheet}
        wbin $BLK $BLK0
    }
}
kind disk

group P {
    if {!$::GUI || ![winfo exists .statusbar.1]} {
        puts "skip: G2178-P1 the short forms against the status line in pixels (no window on this arm)"
    } else {
        set over {}
        wm geometry . [winfo reqwidth .]x[winfo height .]
        update
        set w .statusbar.1
        set room [winfo width $w]
        set f [$w cget -font]
        dict for {label text} $::BRIEFS {
            set px [font measure $f $text]
            puts "note: P '$label': [string length $text] characters, $px of $room pixels at a window [winfo width .] wide: $text"
            if {$text eq {-} || $px > $room} { lappend over "$label: $px > $room" }
        }
        check "G2178-P1 every short form fits the status line at the editor's own window width (the ones that do not)" $over {}
        check "G2178-P1n ...and the suite met all three" [lsort [dict keys $::BRIEFS]] {hand kind sheet}
    }
}

wbin $BLK $BLK0
finish
