# test_walks_stay_on_the_sheet_2039.tcl -- issue 2039: three walks that a hand starts ask for
# the fallback: they stay on the sheet and say the sentence where a block's schematic is not
# there, cannot be read or is not a schematic (doc/claude/issues/2039-*.md; the card
# `walks-that-go-down-without-the-fallback-land-on-an-empty-sheet-for-a-text-too`).
#
# The three walks went down by the typed `xschem descend`: a row of the wave browser
# (wviewer::hier_walk), the walk of ASE-L's find of a variable (ase::ui::var_find_walk) and
# the search through the hierarchy (descend_hierarchy, under select_inst and probe_net).
# Into a text they left the window one level down on an empty sheet; into a missing file
# they went one level down, failed to load and (where the walk had a way back) came back
# with `could not load`.
#
#   W*  the wave browser's walk
#   V*  the walk of ASE-L's find of a variable (a vector instance on the way)
#   S*  the search through the hierarchy
#   A*  a block whose `schematic` attribute names a missing file: a walk is refused and asks
#       nothing, where the key asks whether to open the cell's own schematic
#   B*  the bench after a refused walk: its level, devices, wires, `*`, autosave file, undo
#   R*  reroute_inst and reroute_net, callers of the search: after a refused walk the first
#       ends at the top and the second places nothing; what is found is as before
#   F*  one press of ASE-L's Find over several uses under a block that refuses: one refusal,
#       one entry with the count of the uses passed over
#   L*  the session log (rows that need `run_suites.sh --logdir`): the selection a refused
#       walk leaves is a line of the log, so a replay ends as the session did
#   K*  kept: the typed command with no fallback, and the walks into a block that has its sheet
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R10-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name walks_stay_on_the_sheet_2039
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

foreach c {txtblk nosch} { file copy -force [file join $scratch blk.sym] [file join $scratch $c.sym] }
set TXT [file join $scratch txtblk.sch]
wfile $TXT "notes of a designer\nnothing here is a schematic"
set NOSCH [file join $scratch nosch.sch]
# a block that holds a text block one level down
file copy -force [file join $scratch blk.sym] [file join $scratch mid.sym]
wfile [file join $scratch mid.sch] "$head
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {colib/txtblk.sym} 400 0 0 0 {name=xt}"

rename ciw_echo ciw_echo_2039
proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }
set ::boxes 0 ; set ::asks 0
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2039
        proc $b {args} { incr ::boxes ; return ok }
    }
}
rename ask_save ask_save_2039
proc ask_save {args} { incr ::asks ; return no }

# the bench with the blocks of this suite, and one unsaved wire
proc bench {} {
    fresh
    file delete -force $::NOSCH
    xschem instance colib/txtblk.sym 700 0 0 0 {name=xt}
    xschem instance colib/nosch.sym 900 0 0 0 {name=xn}
    xschem instance colib/mid.sym 1100 0 0 0 {name=xm}
    xschem instance colib/txtblk.sym 1300 0 0 0 {name=xv[1:0]}
    xschem instance colib/blk.sym 1500 0 0 0 {name=xg[1:0]}
    xschem wire 2000 2000 2100 2000
    xschem unselect_all
    set ::said {} ; set ::boxes 0 ; set ::asks 0
}
proc stands {} {
    list [at] [xschem get instances] [xschem get wires] [xschem get modified] \
        [expr {[file exists $::TBB] ? [rbin $::TBB] : {nofile}}] [beside]
}
proc quiet {} { set ::said {} ; set ::boxes 0 ; set ::asks 0 }
proc top {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
}
set BRIEFT "Not going down: name a schematic in 'schematic' on 'xt' (q). txtblk.sch is there and is not a schematic."
set BRIEFN "Not going down: save a new sheet as nosch.sch, or set 'schematic' on 'xn' (q). That file is not there."
set SENTT {^Descend: not going down\. The file of the schematic of block 'xt' \(txtblk\.sym\) is there and is not a schematic}
set SENTN {^Descend: not going down\. The schematic of block 'xn' \(nosch\.sym\) is not there}
set ANY {^Descend: not going down}
set BRIEF9 "Not going down: correct or clear 'schematic' on 'x9' (q). It names gone.sch, which is not there."
proc hl {} { set h ? ; catch {set h [xschem get hilight_nets]} ; return $h }
set WALKS [expr {[info commands ::wviewer::hier_walk] ne {}}]
set FIND [expr {[info commands ::ase::ui::var_find_walk] ne {}}]

group W {
    if {!$WALKS} { error "wviewer::hier_walk is not loaded" }
    # the last segment is the text block (the browser's own call: a rollback, a leaf)
    bench ; set before [stands]
    set r [wviewer::hier_walk xt 1 1]
    check "W1 the wave browser's walk into a block whose schematic is a text: refused, the window stays on the sheet with all it held" \
        [list [lindex $r 0] [lindex $r 1] [at] [xschem get descend_error] [expr {[stands] eq $before}]] \
        [list err "descend refused at 'xt'" {0 tb.sch} not-a-schematic 1]
    check "W1b the status line has the refusal's short form; no box came" [list [xschem get statusmsg] $::boxes $::asks] [list $BRIEFT 0 0]
    if {$GUI} {
        check "W1c the Command window has the refusal's sentence, once" [list [said $SENTT] [said $ANY]] {1 1}
    } else { puts "skip: W1c W2c W3b need a display (the Command window)" }
    # a block whose schematic is not there
    bench ; set before [stands]
    set r [wviewer::hier_walk xn 1 1]
    check "W2 the walk into a block whose schematic is not there: refused before anything is opened, the window as it was" \
        [list [lindex $r 0] [at] [xschem get descend_error] [xschem get statusmsg] [expr {[stands] eq $before}]] \
        [list err {0 tb.sch} schematic-file-missing $BRIEFN 1]
    if {$GUI} { check "W2c the Command window has that refusal's sentence, once" [list [said $SENTN] [said $ANY]] {1 1} }
    # a walk of several segments ends at the first refusal: one sentence, not one per block
    bench
    set r [wviewer::hier_walk xt.xa.xb.R1 1 1]
    check "W3 a walk of four segments whose first is the text block: it ends there, on the sheet it started from" \
        [list [lindex $r 0] [lindex $r 1] [at]] [list err "descend refused at 'xt'" {0 tb.sch}]
    if {$GUI} { check "W3b one sentence for the walk" [said $ANY] 1 }
    # the text block one level down: the walk comes back to where it started
    bench
    set r [wviewer::hier_walk xm.xt 1 1]
    check "W4 the text block one level down: refused there, and the walk is back on the sheet it started from" \
        [list [lindex $r 0] [lindex $r 1] [lindex $r 2] [at]] [list err "descend refused at 'xt'" {} {0 tb.sch}]
    # from inside a block: the walk goes up, is refused at the top, and comes back down
    bench ; xschem unselect_all ; xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
    set r [wviewer::hier_walk xt 1 1]
    check "W5 started inside a block: after the refusal the window is back in that block" \
        [list [lindex $r 0] [lindex $r 2] [at]] [list err x1 {1 blk.sch}]
    top
}

group V {
    if {!$FIND} {
        puts "skip: V1 V2 V3 the walk of ASE-L's find of a variable is not loaded on this arm"
    } else {
        bench ; set before [stands]
        set r [ase::ui::var_find_walk [list {xv[1:0]}]]
        check "V1 the find's walk through a vector instance whose schematic is a text: refused, the window stays on the sheet with all it held" \
            [list [lindex $r 0] [lindex $r 1] [at] [xschem get descend_error] [expr {[stands] eq $before}]] \
            [list err "the sheet under the vector instance 'xv\[1:0\]' was not opened" {0 tb.sch} not-a-schematic 1]
        check "V1b the status line has the refusal's short form" \
            [string match {Not going down: name a schematic in 'schematic' on 'xv\[1:0\]' (q). txtblk.sch is there and is not a schematic.} [xschem get statusmsg]] 1
        bench
        set r [ase::ui::var_find_walk [list xt]]
        check "V2 the find's walk into a plain text block: refused, on the sheet" \
            [list [lindex $r 0] [at] [xschem get statusmsg]] [list err {0 tb.sch} $BRIEFT]
        bench
        set r [ase::ui::var_find_walk [list {xg[1:0]}]]
        check "V3 the find's walk through a vector instance that has its sheet goes down, as before" \
            [list [lindex $r 0] [at]] {ok {1 blk.sch}}
        top
    }
}

group S {
    # the walk itself
    bench ; set before [stands]
    set r [descend_hierarchy xt.R1]
    check "S1 the search's walk into a block whose schematic is a text: refused, the window stays on the sheet, and the walk answers no name" \
        [list $r [at] [xschem get descend_error] [expr {[stands] eq $before}]] [list {} {0 tb.sch} not-a-schematic 1]
    check "S1b the status line has the refusal's short form; no box came" [list [xschem get statusmsg] $::boxes $::asks] [list $BRIEFT 0 0]
    if {$GUI} {
        check "S1c the Command window has the refusal's sentence, once" [list [said $SENTT] [said $ANY]] {1 1}
    } else { puts "skip: S1c S3b need a display (the Command window)" }
    # the bench holds a device of the name that was asked for inside the block: it is not taken for it
    bench
    set r [select_inst xt.R1]
    check "S2 select_inst of a device inside the text block: nothing found, and the bench's own device of that name is not selected" \
        [list $r [at] [lsearch -exact [xschem selected_set] R1] [xschem get statusmsg]] [list {} {0 tb.sch} -1 $BRIEFT]
    bench
    set r [select_inst xn.R1]
    check "S2b the same for a block whose schematic is not there" \
        [list $r [at] [lsearch -exact [xschem selected_set] R1] [xschem get descend_error] [xschem get statusmsg]] \
        [list {} {0 tb.sch} -1 schematic-file-missing $BRIEFN]
    # a longer path: the walk ends at the first refusal
    bench
    set r [descend_hierarchy xt.x1.R1]
    check "S3 a path of three whose first is the text block: the walk ends there and does not go on searching" \
        [list $r [at]] [list {} {0 tb.sch}]
    if {$GUI} { check "S3b one sentence for the walk" [said $ANY] 1 }
    # one level down
    bench
    set r [descend_hierarchy xm.xt.R1]
    check "S4 the text block one level down: the walk stays on the sheet that holds it" \
        [list $r [at] [xschem get descend_error]] [list {} {1 mid.sch} not-a-schematic]
    top
    bench
    set r [probe_net xt.A]
    check "S5 probe_net of a net inside the text block: nothing found, the window on the bench" [list $r [at]] [list {} {0 tb.sch}]
    check "S6 the window draws again after a refused search" [xschem get no_draw] 0
    # started inside a block: the search goes to the top first, as it always did
    bench ; xschem unselect_all ; xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
    set r [select_inst xt.R1]
    check "S7 a search started inside a block whose walk is refused on the bench ends on the bench, as before" \
        [list $r [at]] [list {} {0 tb.sch}]
    top
}

group R {
    # reroute_inst after a walk that was refused one level down
    bench ; quiet
    set r [reroute_inst xm.xt.R1 name P NEW]
    check "R1 reroute_inst into a block that refuses, one level down: it answers 0 and ends at the top, as its other failures do" \
        [list $r [at] [xschem get no_draw]] {0 {0 tb.sch} 0}
    # reroute_net: the net asked for is inside the text block, and the bench has a net of that name
    bench ; quiet
    set i0 [xschem get instances] ; set n0 [xschem get wires]
    set rc [catch {reroute_net xt.IN NEWNET} e]
    set got [list $rc [expr {[xschem get instances] - $i0}] [xschem selected_set] [hl] [at] [xschem get statusmsg]]
    xschem set no_undo 0
    xschem undo ; set n1 [xschem get wires] ; set i1 [xschem get instances]
    xschem redo ; set n2 [xschem get wires]
    check "R2 reroute_net of a net inside a block that refuses, the bench holding a net of that name: nothing is placed, selected or highlighted on the bench, and the refusal's sentence stands" \
        $got [list 0 0 {} 0 {0 tb.sch} $BRIEFT]
    check "R2b ...and the undo list has no step for it: u takes back the wire drawn before the call, U draws it again" \
        [list [expr {$n1 - $n0}] [expr {$i1 - $i0}] [expr {$n2 - $n0}]] {-1 0 0}
    # the same one level down: the walk goes into a block and is refused there
    bench ; quiet
    set i0 [xschem get instances] ; set n0 [xschem get wires]
    set rc [catch {reroute_net xm.xt.IN NEWNET} e]
    set got [list $rc [expr {[xschem get instances] - $i0}] [xschem selected_set] [hl] [at] [xschem get wires]]
    check "R2c reroute_net of a net inside a block that refuses one level down: the window is back at the top, nothing is placed, selected or highlighted" \
        $got [list 0 0 {} 0 {0 tb.sch} $n0]
    # a net that is on no sheet at all, asked on the bench
    bench ; quiet
    set i0 [xschem get instances] ; set n0 [xschem get wires]
    set rc [catch {reroute_net NOSUCHNET NEWNET} e]
    set got [list $rc [expr {[xschem get instances] - $i0}] [xschem selected_set] [at]]
    xschem undo ; set n1 [xschem get wires]
    check "R2d reroute_net of a net that is not on the sheet in view: nothing is placed, and no step is left in the undo list" \
        [list $got [expr {$n1 - $n0}]] [list [list 0 0 {} {0 tb.sch}] -1]
    # a hand's edit, then a script switches undo off and calls reroute_net for a net that is
    # not found: the edit stays, and the undo list is the one the hand left
    proc walk4 {i0} { set o {} ; foreach v {undo undo redo redo} { catch {xschem $v} ; lappend o [expr {[xschem get instances] - $i0}] } ; return $o }
    foreach {tag call} {R5 {reroute_net NOSUCHNET NEWNET} R5b {reroute_net xt.IN NEWNET}} {
        bench ; quiet
        xschem select instance [idx RD] ; xschem delete ; xschem unselect_all
        set i0 [xschem get instances]
        xschem set no_undo 1
        set rc [catch $call e]
        set i1 [expr {[xschem get instances] - $i0}]
        xschem set no_undo 0
        check "$tag a device deleted by hand, undo switched off by a script, then `$call` (nothing found): the device stays deleted and nothing is placed; u brings the device back, U deletes it again, as the hand's list says" \
            [list $rc $i1 [has RD] [walk4 $i0]] {0 0 0 {1 1 1 0}}
    }
    # the same with undo on: no step is left for the call, and none of the hand's is taken
    bench ; quiet
    xschem select instance [idx RD] ; xschem delete ; xschem unselect_all
    set i0 [xschem get instances]
    set rc [catch {reroute_net NOSUCHNET NEWNET} e]
    check "R6 the same with undo on: the device stays deleted, and the first u brings it back" \
        [list $rc [expr {[xschem get instances] - $i0}] [has RD] [walk4 $i0]] {0 0 0 {1 1 1 0}}
    # a net that is found, after a hand's edit: the labels are one step, as before
    bench ; quiet
    xschem select instance [idx RD] ; xschem delete ; xschem unselect_all
    set i0 [xschem get instances]
    set rc [catch {reroute_net IN NEWNET} e]
    set placed [expr {[xschem get instances] - $i0}]
    check "R7 a net that is found, after a hand's edit: its labels are placed, the first u takes the labels back, the second brings the deleted device back, and U walks the same way forward, as before" \
        [list $rc $placed [walk4 $i0]] {0 3 {0 1 0 3}}
    # what is found is as before
    bench ; quiet
    set i0 [xschem get instances]
    set rc [catch {reroute_net IN NEWNET} e]
    set placed [expr {[xschem get instances] - $i0}]
    set h1 [hl]
    xschem undo ; set back [expr {[xschem get instances] - $i0}]
    check "R3 reroute_net of a net of the sheet in view: its labels are placed and the net highlighted, and one u takes the labels back, as before" \
        [list $rc $placed $h1 $back] {0 4 1 0}
    bench ; quiet
    set i0 [xschem get instances]
    set r [reroute_inst RD name P NEWNET]
    check "R4 reroute_inst of a device of the sheet in view places its one label, as before" \
        [list $r [expr {[xschem get instances] - $i0}] [at]] {1 1 {0 tb.sch}}
    xschem unhilight
}

group F {
    if {!$FIND} {
        puts "skip: F1 F1b F2 F3 the proc behind ASE-L's Find is not loaded on this arm"
    } else {
        # five uses under the text block and one on the bench, as Find lists them
        set uses {}
        foreach d {R1 R2 R3 R4 R5} { lappend uses [dict create path {xt} inst $d file [file normalize $TXT]] }
        lappend uses [dict create path {} inst RD file [file normalize $::TB]]
        bench ; quiet
        lassign [ase::ui::var_find_try $uses 0] fi fres passed
        check "F1 one press of Find, five uses under a block that refuses and one on the bench: the bench's use is found, and ONE entry is passed over that names the four other uses under the block" \
            [list $fi [lindex [xschem selected_set] 0] [llength $passed] [regexp {4 more uses under xt} [lindex $passed 0 1]] [at]] \
            {5 RD 1 1 {0 tb.sch}}
        if {$GUI} {
            check "F1b the refusal's sentence is said once at that press" [said $ANY] 1
        } else { puts "skip: F1b F2b need a display (the Command window)" }
        bench ; quiet
        lassign [ase::ui::var_find_try [lrange $uses 0 4] 0] fi fres passed
        check "F2 all five uses under the block: none is found, one entry with the count, the window on the bench" \
            [list $fi [llength $passed] [regexp {4 more uses under xt} [lindex $passed 0 1]] [at]] {-1 1 1 {0 tb.sch}}
        if {$GUI} { check "F2b ...and the refusal's sentence once" [said $ANY] 1 }
        # one level down: two uses under the block that refuses, one beside it
        set uses2 [list [dict create path {xm xt} inst R1 file [file normalize $TXT]] \
                        [dict create path {xm xt} inst R2 file [file normalize $TXT]] \
                        [dict create path {xm} inst R1 file [file normalize [file join $scratch mid.sch]]]]
        bench ; quiet
        lassign [ase::ui::var_find_try $uses2 0] fi fres passed
        check "F3 one level down, two uses under the block that refuses and one beside it: the one beside it is found, one entry is passed over with its count" \
            [list $fi [at] [llength $passed] [regexp {1 more use under xm\.xt} [lindex $passed 0 1]]] {2 {1 mid.sch} 1 1}
        top
    }
}

group L {
    set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
    if {$LOG eq {} || ![file exists $LOG]} {
        puts "skip: L1 L1b L2 L3 need the action log (tests/headless/run_suites.sh --logdir)"
    } else {
        proc logsince {from} { set fd [open $::LOG r] ; seek $fd $from ; set b [read $fd] ; close $fd ; return $b }
        # the lines of a session replayed on the bench made anew; what the replay ends with
        proc replayed {lines} {
            set f [file join $::scratch replay_2039.log]
            wfile $f $lines
            bench
            set rc [catch {replay_action_log $f} e]
            file delete -force $f
            return [list $rc [at] [has xt] [has {xv[1:0]}] [xschem get instances]]
        }
        # the wave browser's walk, refused; then the command of the Delete key
        bench ; set nb [xschem get instances] ; set from [file size $LOG]
        wviewer::hier_walk xt 1 1
        xschem delete
        set session [list 0 [at] [has xt] [has {xv[1:0]}] [xschem get instances]]
        set lines [logsince $from]
        check "L1 the wave browser's walk refused, then Delete: the block is deleted in the session, and a replay of the session's log ends the same" \
            [list $session [replayed $lines]] \
            [list [list 0 {0 tb.sch} 0 1 [expr {$nb - 1}]] [list 0 {0 tb.sch} 0 1 [expr {$nb - 1}]]]
        check "L1b the log holds the selection the walk left as a line of its own, and no line of a way down" \
            [list [regexp -all -line {^xschem select instance \{?xt\}?$} $lines] [regexp -all {xschem descend} $lines]] {1 0}
        # the search
        bench ; set from [file size $LOG]
        select_inst xt.R1
        xschem delete
        set session [list 0 [at] [has xt] [has {xv[1:0]}] [xschem get instances]]
        check "L2 the search refused, then Delete: the replay ends as the session did" \
            [list $session [replayed [logsince $from]]] \
            [list [list 0 {0 tb.sch} 0 1 [expr {$nb - 1}]] [list 0 {0 tb.sch} 0 1 [expr {$nb - 1}]]]
        # a name with brackets
        if {$FIND} {
            bench ; set from [file size $LOG]
            ase::ui::var_find_walk [list {xv[1:0]}]
            xschem delete
            set session [list 0 [at] [has xt] [has {xv[1:0]}] [xschem get instances]]
            check "L3 the find's walk through a vector instance refused, then Delete: the replay ends as the session did" \
                [list $session [replayed [logsince $from]]] \
                [list [list 0 {0 tb.sch} 1 0 [expr {$nb - 1}]] [list 0 {0 tb.sch} 1 0 [expr {$nb - 1}]]]
        }
    }
}

group A {
    # the cell's own schematic is there; the attribute names a file that is not
    bench
    xschem instance colib/blk.sym 1700 0 0 0 {name=x9 schematic=colib/gone.sch}
    xschem unselect_all ; quiet ; set before [stands]
    set r [wviewer::hier_walk x9 1 1]
    check "A1 the wave browser's walk into a block whose schematic attribute names a missing file: refused, nothing is asked, the window stays with all it held" \
        [list [lindex $r 0] [lindex $r 1] [at] [xschem get descend_error] $::asks $::boxes [expr {[stands] eq $before}]] \
        [list err "descend refused at 'x9'" {0 tb.sch} view-missing 0 0 1]
    check "A1b the status line names the attribute and the ways out" [xschem get statusmsg] $BRIEF9
    quiet
    set r [select_inst x9.R1]
    check "A2 the search into that block: refused, nothing asked, nothing found, the bench's own device of that name not selected" \
        [list $r [at] [xschem get descend_error] $::asks [lsearch -exact [xschem selected_set] R1] [xschem get statusmsg]] \
        [list {} {0 tb.sch} view-missing 0 -1 $BRIEF9]
    # the way down of a hand into that block is as it was
    quiet ; xschem unselect_all ; xschem select instance [idx x9]
    set r [xschem descend -fallback]
    if {$GUI} {
        check "A3 the way down of a hand into that block still asks its question (answered No here)" \
            [list $r $::asks [xschem get descend_error]] {0 1 view-missing}
    } else {
        check "A3 without a display the way down of a hand still takes the cell's own schematic, as before" \
            [list $r [at]] {1 {1 blk.sch}}
        top
    }
}

group B {
    # undo after a refused walk: the refusal is no step
    bench ; set n0 [xschem get wires]
    wviewer::hier_walk xt 1 1
    descend_hierarchy xt.R1
    xschem unselect_all
    xschem undo ; set n1 [xschem get wires] ; xschem redo ; set n2 [xschem get wires]
    check "B1 the refused walks are no step of the undo list: u takes back the wire drawn before them, U draws it again" \
        [list [expr {$n1 - $n0}] [expr {$n2 - $n0}]] {-1 0}
}

group K {
    # the typed command with no fallback is as it was
    bench ; xschem unselect_all ; xschem select instance [idx xt]
    set r [xschem descend]
    check "K1 the typed command with no fallback into the text block is as it was: one level down on an empty sheet" \
        [list $r [at] [xschem get instances]] {1 {1 txtblk.sch} 0}
    top
    # the walks into a block that has its sheet
    bench
    set r [wviewer::hier_walk x1 1 1]
    check "K2 the wave browser's walk into a block that has its sheet goes down, as before" [list [lindex $r 0] [at]] {ok {1 blk.sch}}
    set r [wviewer::hier_walk {} 1 1]
    check "K2b ...and back to the top" [list [lindex $r 0] [at]] {ok {0 tb.sch}}
    bench
    set r [select_inst x1.R1]
    check "K3 select_inst of a device inside a block that has its sheet: found and selected there, as before" \
        [list $r [at] [lindex [xschem selected_set] 0]] {R1 {1 blk.sch} R1}
    top
    bench
    set r [wviewer::hier_walk R1 1 1]
    check "K4 a last segment that is a device: the walk stays on its sheet with the device selected, as before" \
        [list [lindex $r 0] [at] [lindex [xschem selected_set] 0]] {device {0 tb.sch} R1}
    bench
    quiet
    set r [select_inst nosuch.R1]
    check "K5 a first name that is on no sheet: nothing found, the bench's own device of the last name is not selected, the window on the bench" \
        [list $r [at] [lsearch -exact [xschem selected_set] R1]] [list {} {0 tb.sch} -1]
    check "K5b ...and the status line says that the name is on no instance of the sheet" \
        [xschem get statusmsg] "Search: no instance 'nosuch' on tb.sch; the walk ends here and nothing was selected."
    if {$GUI} { check "K5c ...the Command window too, once" [said {^Search: no instance 'nosuch' on tb\.sch}] 1 }
}

rename ciw_echo {}
rename ciw_echo_2039 ciw_echo
rename ask_save {}
rename ask_save_2039 ask_save
foreach b {alert_ tk_messageBox} {
    if {[info commands ${b}_2039] ne {}} { rename $b {} ; rename ${b}_2039 $b }
}
xschem set_modify 0
file delete -force $TXT [file join $scratch mid.sch]
foreach c {txtblk nosch mid} { file delete -force [file join $scratch $c.sym] }
finish
