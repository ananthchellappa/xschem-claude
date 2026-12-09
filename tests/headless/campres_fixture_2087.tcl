# campres_fixture_2087.tcl -- the bench and the helpers shared by the suites of issues 2087
# to 2090 (test_ase_campres_above_form_after_point_2087.tcl,
# test_ase_campres_other_window_after_campaign_2088.tcl,
# test_ase_recreate_names_the_bench_2089.tcl, test_ase_way_home_words_come_down_2090.tcl).
# Sourced after scratch.tcl and way_down_fixture_1956.tcl, with a display. Not a suite of
# its own.
#
# In the scratch folder: the library mlib with the cell bench (V1, RD, x1 of mblk) and the
# block mblk (R1); a stand-in simulator `benchcr` that notes every deck and holds a point
# of a campaign while the file ::HOLDF is there; an ASE-L session on mlib/bench with a
# campaign of two points and the run directory <scratch>/mrun.

proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# poll with a bound: 1 as soon as the script answers true
proc t_until {script {ms 8000}} {
    set end [expr {[clock milliseconds] + $ms}]
    while {[clock milliseconds] < $end} {
        update
        if {![catch {uplevel #0 $script} v] && $v} { return 1 }
        after 50
    }
    return 0
}
# a widget's text as the user sees it: the text when the widget is mapped, inside its own
# window and inside the screen; a word that says what is wrong otherwise
proc seen {w} {
    update idletasks
    if {![winfo exists $w] || ![winfo ismapped $w]} { return NOT-SHOWN }
    set top [winfo toplevel $w]
    set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
    if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { return OUT-OF-ITS-WINDOW }
    if {[winfo rooty $w] < 0 || [winfo rooty $w] + [winfo height $w] > [winfo screenheight $w]} { return OFF-SCREEN }
    if {[winfo rootx $w] < 0 || [winfo rootx $w] + [winfo width $w] > [winfo screenwidth $w]} { return OFF-SCREEN }
    return [$w cget -text]
}
proc shown {w} { return [expr {[seen $w] ni {NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] }
# the windows that lie over the widget `w` now: those above its window in the stacking
# order whose rectangle meets the widget's; {} when nothing covers it
proc rect {w} { list [winfo rootx $w] [winfo rooty $w] [expr {[winfo rootx $w] + [winfo width $w]}] [expr {[winfo rooty $w] + [winfo height $w]}] }
proc hits {a b} { lassign $a a0 a1 a2 a3 ; lassign $b b0 b1 b2 b3 ; expr {$a0 < $b2 && $b0 < $a2 && $a1 < $b3 && $b1 < $a3} }
proc under {w} {
    update idletasks
    set st [wm stackorder .]
    set i [lsearch -exact $st [winfo toplevel $w]]
    if {$i < 0} { return NOT-STACKED }
    set o {}
    foreach t [lrange $st [expr {$i + 1}] end] { if {[hits [rect $w] [rect $t]]} { lappend o $t } }
    return $o
}
# window `a` above window `b` in the stacking order now (1), under it or not stacked (0)
proc above {a b} { return [expr {![catch {wm stackorder $a isabove $b} up] && $up}] }
# the window manager that is live, by the root window's own word; {} when none
proc cr_wm {} {
    set r {}
    catch {set r [exec sh -c {xprop -root _NET_SUPPORTING_WM_CHECK 2>/dev/null | head -1}]}
    if {![regexp {window id # (0x[0-9a-f]+)} $r -> id]} { return {} }
    set n $id
    catch {
        set t [exec sh -c "xprop -id $id _NET_WM_NAME 2>/dev/null | head -1"]
        if {[regexp {= "(.*)"} $t -> nm]} { set n $nm }
    }
    return $n
}
# the table as its file on disk says it, read here and not by the product: the rows of
# index.tsv without its `#` lines and its header, each a list of its cells
proc cr_disk_rows {rundir} {
    set f [file join $rundir campaign index.tsv]
    if {![file exists $f]} { return NOFILE }
    set o {}
    foreach l [split [string trimright [rbin $f] \n] \n] {
        if {[string index $l 0] eq {#}} { continue }
        lappend o [split $l \t]
    }
    return [lrange $o 1 end]
}
# the rows a Campaign Results window shows, each a list of its cells
proc cr_shown_rows {top} {
    set o {}
    foreach i [$top.campres.tv children {}] { lappend o [$top.campres.tv item $i -values] }
    return $o
}
# an ASE-L session on mlib/bench under the state `state`, its window open: the key
proc cr_session {state rundir} {
    library_new_view mlib bench $state $state
    set k [ase::session_key mlib bench $state]
    ase::session_open $k [file normalize [xschem cellview_path mlib/bench $state]]
    set st [ase::session_state $k]
    dict set st rundir $rundir
    dict set st analyses {{type op enabled 1}}
    dict set st sweep {enabled 1 axes {{kind var name myres values {1k 2k}}}}
    dict set st sim_entry {name benchcr}
    ase::session_update $k $st
    ase::open_state mlib bench $state
    update
    return $k
}
# the table a campaign leaves, by the product's own row builder and writer
proc cr_leaves_index {key} {
    set sim [ase::ui::camp_sim $key]
    set state [ase::campaign_ticked [ase::session_state $key]]
    set rows {}
    for {set i 0} {$i < [ase::campaign_count $state]} {incr i} {
        lappend rows [ase::campaign_index_row $sim $state $i 0]
    }
    ase::campaign_index_write $sim $state $rows
}
# the bench, the simulator and the first session (::gkey, its window ::gtop), the bench
# shown in the schematic window with one unsaved edit (RD deleted)
proc cr_setup {} {
    uplevel #0 {
        fresh ; set ::descend_readonly 1
        set mlib [file join $scratch mlib]
        file mkdir [file join $mlib bench schematic] [file join $mlib mblk schematic] [file join $mlib mblk symbol]
        wfile [file join $mlib bench schematic bench.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 350 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 350 30 0 0 {name=l10 lab=0}
C {mlib/mblk} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
        file copy -force [file join $scratch blk.sch] [file join $mlib mblk schematic mblk.sch]
        file copy -force [file join $scratch blk.sym] [file join $mlib mblk symbol mblk.sym]
        set ::TALLYF [file join $scratch simtally] ; set ::HOLDF [file join $scratch simhold]
        set RAWF [file join $scratch stub.raw]
        wfile $RAWF "Title: stand-in\nDate: Sat Sep 13 00:00:00  2026\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nValues:\n 0\t1.000000e+00"
        file mkdir [file join $scratch simbin]
        set SIMB [file join $scratch simbin benchsim]
        wfile $SIMB [string map [list @RAW@ $RAWF @TALLY@ $::TALLYF @HOLDF@ $::HOLDF] {#!/bin/sh
deck=
for a in "$@"; do
  if [ -f "$a" ]; then deck="$a"; fi
done
[ -z "$deck" ] && exit 0
echo "$deck" >> @TALLY@
out=`grep -E '^[ 	]*write[ 	]' "$deck" | head -1 | sed -e 's/^[ 	]*write[ 	][ 	]*//' -e 's/[ 	]*$//'`
case "$deck" in *shard-*)
  n=0
  while [ -f @HOLDF@ ] && [ $n -lt 600 ]; do sleep 0.1; n=`expr $n + 1`; done ;;
esac
if [ -n "$out" ]; then cat @RAW@ > "$out"; fi
exit 0}]
        file attributes $SIMB -permissions 0755
        catch {ase::sim_register benchcr $SIMB}
        set ::RUNDIR [file join $scratch mrun]
        set ::gkey [cr_session ngspice_state1 $::RUNDIR]
        set ::gtop [ase::ui::window_for $::gkey]
        ase::ui::design_window $::gkey
        update
        set ::MBF [file join $mlib bench schematic bench~.sch]
        xschem set readonly 0
        del RD
        set ::descend_readonly 1
        set ::t_bg {}
        proc ::bgerror {msg} { lappend ::t_bg $msg }
        set ::HOMEWORDS "File > Save first (autosave file not writable): the schematic window is left on 'bench.sch', not back in 'x1'."
        set ::SCREEN "[winfo screenwidth .]x[winfo screenheight .]"
        set ::cr_mode product ; set ::REASON "ase: point shard-0001 of the campaign did not start: its folder cannot be written"
        # raise: the re-run raises before its simulator starts; product: the product's own
        rename ::ase::campaign_rerun ::ase::campaign_rerun_cr
        proc ::ase::campaign_rerun {sim state nl idx args} {
            if {$::cr_mode eq {raise}} { error $::REASON }
            return [::ase::campaign_rerun_cr $sim $state $nl $idx {*}$args]
        }
        # the first row is the one that is run again, whatever is selected
        rename ::ase::ui::campres_selected ::ase::ui::campres_selected_cr
        proc ::ase::ui::campres_selected {key} { return 0 }
    }
}
# Campaign Results of the session `key` open over a table of two points that ran
proc cr_results {key} {
    cr_leaves_index $key
    catch {ase::ui::campaign_results $key}
    set top [ase::ui::window_for $key]
    t_until [list winfo ismapped $top.campres] 8000
    update
}
# the Campaign form of the first session open, and its Campaign Results placed over the
# form's Stop button: a press then brings the form above Campaign Results
proc cr_form_under_results {} {
    ase::ui::campaign_dialog $::gkey
    t_until [list winfo ismapped $::gtop.camp] 8000 ; update
    wm geometry $::gtop.camp +0+0 ; update
    t_until {expr {[winfo rooty $::gtop.camp.btns2.stop] > 0}} 3000
    set sx [winfo rootx $::gtop.camp.btns2.stop] ; set sy [winfo rooty $::gtop.camp.btns2.stop]
    wm geometry $::gtop.campres +[expr {max(0, $sx - 40)}]+[expr {max(0, $sy - [winfo height $::gtop.campres] + 60)}]
    t_until [list ase::ui::camp_stop_under $::gkey $::gtop.campres] 5000 ; update
    return [ase::ui::camp_stop_under $::gkey $::gtop.campres]
}
# the road of issues 1957 and 1983: into the block, the bench's autosave file read-only
# (ro 1) or not; 1 when the window is in the block
proc cr_road {ro} {
    catch {file attributes $::MBF -permissions 0644}
    if {[xschem get currsch] == 0} { set r [down x1] } else { set r 1 }
    if {$ro} { file attributes $::MBF -permissions 0444 }
    catch {ase::ui::set_status $::gkey idle}
    set ::ase::left_above_note {}
    return $r
}
# while the stand-in simulator holds a point of the campaign, `script` is run once and its
# answer kept in ::simsaw; the point is then let go. The record is made when the script
# starts (::simbusy), so a later round of the poll cannot run it a second time.
proc cr_when_sim {script} {
    set ::simsaw {} ; set ::simbusy 0 ; set ::sim0 [clock milliseconds]
    proc ::cr_sim_poll {} [string map [list @S@ $script] {
        if {$::simbusy} { return }
        if {[file exists $::TALLYF] && [string match *shard-* [rbin $::TALLYF]]} {
            set ::simbusy 1
            update
            if {[catch {apply {{} {@S@}}} v]} { set v "RAISED:$v" }
            set ::simsaw $v ; catch {file delete $::HOLDF}
            return
        }
        if {[clock milliseconds] - $::sim0 < 60000} { after 30 ::cr_sim_poll } else { catch {file delete $::HOLDF} }
    }]
    after 30 ::cr_sim_poll
}
# everything of the fixture put away: the stand-ins, the windows, the bench's edit
proc cr_teardown {} {
    catch {file delete $::HOLDF}
    catch {rename ::ase::ui::campres_selected {} ; rename ::ase::ui::campres_selected_cr ::ase::ui::campres_selected}
    catch {rename ::ase::campaign_rerun {} ; rename ::ase::campaign_rerun_cr ::ase::campaign_rerun}
    catch {ase::campaign_nostart_reset $::gkey}
    catch {ase::ui::camp_cancel $::gkey}
    catch {destroy $::gtop.camp}
    catch {destroy $::gtop.campres}
    catch {file attributes $::RUNDIR -permissions 0755}
    xschem set_modify 0 ; xschem go_back 0
    catch {file attributes $::MBF -permissions 0644}
    xschem set_modify 0
    catch {file delete -force $::MBF}
    catch {ase::ui::set_status $::gkey idle}
}
