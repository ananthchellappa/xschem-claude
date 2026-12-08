# test_op_values_marked_after_edit_1962.tcl -- issue 1962: the OP values of the run before
# an edit stay on the sheet and are marked (doc/claude/issues/1962-*.md).
#
# What the user saw: after Netlist and Run with `Operating Point info` ticked, one device
# deleted and not saved: the sheet went on showing the currents of the run that still had
# the device, and nothing said which run they were from. Now one line at the top left of
# the sheet says `Values of the run before an edit. Netlist and Run draws the new ones.`
#
# What each band holds (the ruling of the second pass: the line says that THE SHEET IN THIS
# WINDOW IS NOT THE SHEET OF THE NETLIST THE DRAWN VALUES COME FROM):
#   M   FIRST, before any netlist of this session: values loaded by hand. The mark comes
#       with an edit (a delete, a move alone), goes with an undo back to the sheet as it
#       was, comes back with the redo, stays over a save, and goes when values are loaded
#       again by hand; the values stay on the sheet all along.
#   E   the netlist is the reference, not the run's end: an edit made while the simulation
#       runs stays marked when the run's values are drawn; a run started from the edited
#       sheet takes the line away only when its values are drawn.
#   X   new results with no new netlist keep the reference: an edit and then `Run`, and an
#       edit during a campaign: the line stands; Netlist and Run takes it away.
#   L   no line where no edit stands: the sheet loaded again from the disk with the same
#       results drawn again; an undo past the sheet of the values and a redo back to it.
#   T   trips: a way down and up alone never marks, on a bench with unsaved edits made
#       before the run either; an edit in a block below marks the block and the bench.
#   N   a tab opened beside a marked bench shows the line, in the block and on the bench.
#   W   a second tab on a bench that was edited AND SAVED after its values: marked there too.
#   R   results: the same results published again, and older ones, do not take the mark
#       away; an undo past the sheet of the values and a new edit stay marked.
#   O   another design opened in the window is not marked by the one before.
#   S   the switch: no values, no line.
#   A   Tools > `OP Analyzer` says so where it names the run.
#   V   the SVG print and the PDF print carry the line when the screen does, and not otherwise.
#   G   gestures given up (display arm; keys in the window that holds the keyboard): a paste
#       (Ctrl-c, Ctrl-v, Escape), a wire, a move and a copy begun and given up leave no line.
#   P   the window (display arm): BY PIXELS, for each rule above: the red letters in the top
#       left strip of the PNG print of the window's picture are there or are not.
#
# The rows read `mark`: {the line is on the sheet; the value of the fixture's run is drawn
# under V1}. The value is looked for in an SVG print of the sheet; the line through `xschem
# get op_values_old`, the question the drawer asks, and in band V in the prints themselves.
# Without a window nothing redraws: `mark` is also the redraw's question, asked where a
# redraw would have asked it. Bands G and P read pixels.
#
# WHICH ROWS CARRY THE CHANGE. Red on the code before the issue (run there; the receipt has
# the list). What the first cut of the issue got wrong, in the second reader's measurements
# (the undo position was its rule): an edit during the run (E1, P4), a sheet loaded again and
# an undo past and back (L1, L2, P5, P6), a tab on a saved bench (W1, P8), a paste given up
# (G1), the prints (V1 V2), OP Analyzer (A1). What the second pass got wrong (the reader's C1):
# X1, X2, P9, red on it (the receipt says how that was seen). Green before and after: M0, T1,
# T2, P0.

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

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch op_values_marked_after_edit_1962]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
proc fx_sym {file} {
    set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
    append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
    append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
    append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
    append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
    wfile [file join $::scratch $file] $t
}
file mkdir [file join $scratch lib2]
fx_sym blk.sym
fx_sym lib2/sub.sym
wfile [file join $scratch lib2 sub.sch] "$head
C {devices/iopin} -100 0 0 0 {name=p1 lab=A}
C {devices/iopin} -100 40 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=4k}
C {devices/lab_pin} 100 -30 0 0 {name=l1 lab=A}
C {devices/lab_pin} 100 30 0 0 {name=l2 lab=B}"
wfile [file join $scratch blk.sch] "$head
N 100 -100 100 -30 {}
N 100 30 100 100 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}
C {devices/lab_pin} 300 130 0 0 {name=l3 lab=A}
C {devices/lab_pin} 300 190 0 0 {name=l4 lab=B}
C {colib2/sub.sym} 600 100 0 0 {name=xs}
C {devices/lab_pin} 560 100 0 0 {name=l0 lab=A}
C {devices/lab_pin} 640 100 2 0 {name=l1 lab=B}"
set tb_text "$head
N 0 -100 0 -30 {}
N 0 30 0 100 {}
N 200 -100 200 -30 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/lab_pin} 200 -100 0 0 {name=l3 lab=IN}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
wfile [file join $scratch tb.sch] $tb_text
wfile [file join $scratch other.sch] $tb_text
wfile [file join $scratch tb2.sch] $tb_text

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE colib2 [file join $scratch lib2]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
# the user's own descend opens the block as the settings say; this suite edits a block
set ::descend_readonly 0

# the run's result: an operating point with a branch current through V1
set RAW [file join $scratch op.raw]
wfile $RAW "Title: fixture
Date: today
Plotname: Operating Point
Flags: real
No. Variables: 2
No. Points: 1
Variables:
\t0\tv(in)\tvoltage
\t1\ti(v1)\tcurrent
Values:
 0\t1.000000000000000e+00
\t-1.500000000000000e-03
"
proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
# the switch as the editor holds it and as the menus show it (the Tcl variable)
proc sw {} { list [xschem get annot_show] $::annot_show }
# WHAT THE SHEET DRAWS: the fixture's run gives V1 a branch current of -1.5 mA; the sheet is
# printed to SVG as it would be drawn and the value is looked for under the source. 1 = drawn.
proc drawn {} {
    set svg [file join $::scratch seen.svg]
    file delete -force $svg
    if {[catch {xschem print svg $svg}] || ![file exists $svg]} { return ? }
    set t [rbin $svg]
    file delete -force $svg
    return [regexp -- {>-1\.5m</text>} $t]
}
# the switch, the tick's variable, and whether the value is drawn
proc see {} { list [xschem get annot_show] $::annot_show [drawn] }
proc bak {name} { return [file join $::scratch [file rootname $name]~.sch] }
proc bakbytes {name} { set b [bak $name]; if {![file exists $b]} { return nofile }; return [rbin $b] }
# every autosave file of the suite off the disk, the top sheet afresh, the switch off
proc open_top {{file {}}} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back }
    xschem set_modify 0
    foreach b [glob -nocomplain -directory $::scratch *~.sch] { file delete -force $b }
    foreach b [glob -nocomplain -directory [file join $::scratch lib2] *~.sch] { file delete -force $b }
    xschem load [expr {$file eq {} ? $::TOP : $file}]
    xschem set netlist_type spice
    catch {xschem annotate_op $::RAW 0}
    xschem set annot_show 0
    xschem unselect_all
    return [at]
}
# the user's unsaved edit: one device deleted (the title gets its mark, the autosave file is written)
proc edit {inst} {
    xschem unselect_all
    xschem select instance [idx $inst]
    xschem delete
    xschem unselect_all
}
# the user's trip: Ctrl-x into a block, Ctrl-e back
proc trip {inst} {
    xschem unselect_all
    xschem select instance [idx $inst]
    xschem descend
    set down [at]
    xschem unselect_all
    xschem go_back
    return $down
}


set SENT {Values of the run before an edit. Netlist and Run draws the new ones.}
# {the line is on the sheet (what the drawer asks); the run's value is in the SVG print}
proc mark {} {
    set svg [file join $::scratch seen.svg]
    file delete -force $svg
    if {[catch {xschem print svg $svg}] || ![file exists $svg]} { return ? }
    set t [rbin $svg]
    file delete -force $svg
    # a build that does not know the word draws no line
    if {[catch {xschem get op_values_old} m]} { set m 0 }
    return [list $m [regexp -- {>-1\.5m</text>} $t]]
}
# a new run: a results file newer than every one before it, and its values drawn
set ::RUNT [expr {[clock seconds] + 1000}]
proc run_again {} {
    file mtime $::RAW [incr ::RUNT 10]
    xschem annotate_op $::RAW 0
    xschem set annot_show 1
}
# Netlist and Run: a netlist of the sheet as it is, then its results
proc netrun {} { catch {xschem netlist -noalert} ; run_again }
# the bench afresh with the values of a run of its own netlist
proc fresh {} { open_top ; netrun }
# the bench afresh with values LOADED BY HAND: no netlist. Band M runs first, before any
# netlist of this session, and holds what that case does.
proc fresh0 {} { open_top ; run_again }
proc down {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; xschem descend ; xschem unselect_all ; return [at] }


proc redo_fixture {} { wfile $::TOP $::tb_text }

group M {
    fresh0
    check "M0 values loaded by hand (nothing netlisted in this session yet), nothing edited: no line, the value is drawn" [mark] {0 1}
    edit R1
    check "M1 one device deleted, not saved: the line is on the sheet and the value of the run before stays" [mark] {1 1}
    xschem undo
    set a [mark]
    xschem redo
    check "M2 undo back to the sheet as it was: the line goes; redo: it is back" [list $a [mark]] {{0 1} {1 1}}
    fresh0
    xschem unselect_all ; xschem select instance [idx R1]
    set rc [catch {xschem move_objects 40 0} r]
    xschem unselect_all
    check "M3 a move alone is an edit: the line is on the sheet" [list $rc [mark]] {0 {1 1}}
    fresh0
    edit R1
    xschem save
    set a [list [xschem get modified] [mark]]
    redo_fixture
    check "M4 a save does not take the line away (the netlist is still the old one)" $a {0 {1 1}}
    fresh0
    edit R1
    set a [mark]
    run_again
    check "M5 with nothing ever netlisted, values loaded again by hand take the line away (the sheet as it is then is the reference)" [list $a [mark]] {{1 1} {0 1}}
}

group E {
    fresh
    set rc [catch {xschem netlist -noalert} r]
    set a [mark]
    edit R1
    set b [mark]
    run_again
    check "E1 a netlist, then an edit while the simulation runs, then the run's values: the line came with the edit and STAYS when the values are drawn" \
        [list $rc $a $b [mark]] {0 {0 1} {1 1} {1 1}}
    fresh
    edit R1
    set a [mark]
    catch {xschem netlist -noalert}
    set b [mark]
    run_again
    check "E2 an edit, then a netlist of the edited sheet: the line stays while the old values are on the sheet, and goes when the run's values are drawn" \
        [list $a $b [mark]] {{1 1} {1 1} {0 1}}
}

# NEW RESULTS WITH NO NEW NETLIST keep the reference of the last netlist (the second reader's
# C1): Simulation > `Run` runs the deck that is there; a campaign takes one netlist and draws a
# result per point.
group X {
    fresh
    edit R1
    set a [mark]
    run_again
    set b [mark]
    xschem undo
    check "X1 an edit, then `Run` (new results of the deck that is there, no netlist): the line STANDS; the undo back to the netlist's sheet takes it away" \
        [list $a $b [mark]] {{1 1} {1 1} {0 1}}
    fresh
    run_again
    set a [mark]
    edit R1
    set b [mark]
    run_again
    set c [mark]
    run_again
    set d [mark]
    netrun
    check "X2 a campaign: the next point with nothing edited: no line; an edit during it: the line, which stands at the next point and the one after; then Netlist and Run: gone" \
        [list $a $b $c $d [mark]] {{0 1} {1 1} {1 1} {1 1} {0 1}}
}

group L {
    fresh
    edit R1
    set a [mark]
    xschem set_modify 0
    xschem load $TOP
    xschem annotate_op $RAW 0
    xschem set annot_show 1
    check "L1 the edit dropped, the sheet loaded again from the disk, the same results drawn again: no line" [list $a [mark]] {{1 1} {0 1}}
    open_top
    edit R1
    netrun
    set a [mark]
    xschem undo
    set b [mark]
    xschem redo
    check "L2 the values drawn on the edited sheet; an undo past it: the line; a redo back to it: no line" [list $a $b [mark]] {{0 1} {1 1} {0 1}}
}

group T {
    fresh
    set d [trip x1]
    check "T1 a way down and up alone, nothing edited: no line" [list $d [at] [mark]] {{1 blk.sch} {0 tb.sch} {0 1}}
    open_top
    edit R1
    netrun
    set d [trip x1]
    check "T2 the bench edited BEFORE the values (not saved), then a way down and up: no line, and the edit is still on the sheet" \
        [list $d [at] [xschem get modified] [idx R1] [mark]] {{1 blk.sch} {0 tb.sch} 1 -1 {0 1}}
    fresh
    set blk_bytes [rbin [file join $scratch blk.sch]]
    down x1
    set z [lindex [mark] 0]
    edit R3
    set a [lindex [mark] 0]
    xschem save
    set b [lindex [mark] 0]
    xschem go_back
    set got [list $z $a $b [at] [lindex [mark] 0]]
    set f [open [file join $scratch blk.sch] w] ; fconfigure $f -translation binary ; puts -nonewline $f $blk_bytes ; close $f
    check "T3 in the block below: no line; an edit there: the line, which stays over the block's save and is on the bench after the way up" \
        $got {0 1 1 {0 tb.sch} 1}
}

group N {
    fresh
    edit R1
    set m0 [lindex [mark] 0]
    xschem unselect_all ; xschem select instance [idx x1]
    set rc [catch {open_sub_schematic} r]
    set a [list [at] [lindex [mark] 0]]
    catch {xschem go_back}
    catch {xschem zoom_full}   ;# the new tab's view of the bench was never set without a window
    set b [list [at] [lindex [mark] 0]]
    set p [xschem get current_win_path]
    catch {xschem set_modify 0} ; catch {xschem new_schematic destroy $p {} 0} ; catch {xschem new_schematic switch .drw {} 0}
    check "N1 the block opened beside the marked bench (`open_sub_schematic`): the new tab shows the line in the block and on its way up to the bench; the first tab keeps its own" \
        [list $rc $m0 $a $b [llength [xschem windows]] [at] [lindex [mark] 0]] {0 1 {{1 blk.sch} 1} {{0 tb.sch} 1} 1 {0 tb.sch} 1}
}

group W {
    fresh
    edit R1
    set a [mark]
    xschem save
    xschem unselect_all
    set rc [catch {xschem schematic_in_new_window force} r]
    set p [xschem get current_win_path]
    catch {xschem annotate_op $RAW 0}
    xschem set annot_show 1
    catch {xschem zoom_full}
    set b [list [expr {$p ne {.drw}}] [at] [xschem get modified] [idx R1] [lindex [mark] 0]]
    catch {xschem new_schematic destroy $p {} 0} ; catch {xschem new_schematic switch .drw {} 0}
    xschem set_modify 0
    redo_fixture
    check "W1 the bench edited and SAVED after its values, then a second tab on it with the same results drawn: that tab shows the line too (a save does not make the values new)" \
        [list $a $rc $b] {{1 1} 0 {1 {0 tb.sch} 0 -1 1}}
}

group R {
    fresh
    edit R1
    xschem annotate_op $RAW 0
    set a [mark]
    catch {xschem update_op}
    check "R1 the same results drawn again do not take the line away" [list $a [mark]] {{1 1} {1 1}}
    file mtime $RAW [expr {$::RUNT - 5}]
    xschem annotate_op $RAW 0
    check "R2 older results do not take the line away" [mark] {1 1}
    open_top
    edit R1
    netrun
    xschem undo
    set a [mark]
    xschem unselect_all ; xschem select instance [idx l3] ; xschem delete ; xschem unselect_all
    check "R3 an undo past the sheet of the values, then another edit: the line stays" [list $a [mark]] {{1 1} {1 1}}
}

group O {
    fresh
    edit R1
    set a [lindex [mark] 0]
    xschem set_modify 0
    xschem load [file join $scratch other.sch]
    catch {xschem annotate_op $RAW 0}
    xschem set annot_show 1
    check "O1 another design opened in the window is not marked by the edit of the one before" [list $a [file tail [xschem get schname]] [lindex [mark] 0]] {1 other.sch 0}
}

group S {
    fresh
    edit R1
    xschem set annot_show 0
    set a [mark]
    xschem set annot_show 1
    check "S1 the switch off: no values and no line; on again: both" [list $a [mark]] {{0 0} {1 1}}
}

# OP Analyzer names the run it reads (opa::run_state); opened on a marked sheet it says so there.
# The ASE-L session it asks is stood in for (there is none in this fixture), and put back.
group A {
    if {[llength [info commands ::opa::run_state]] == 0} { catch {auto_load ::opa::run_state} }
    if {[llength [info commands ::opa::run_state]] == 0} { puts "skip: A1 OP Analyzer's line (opa::run_state is not loaded in this session)" ; return }
    set had {}
    foreach pr {::ase::session_for_current ::ase::session_state ::ase::runstate_read} {
        if {[llength [info commands $pr]]} { rename $pr ${pr}_was_1962 ; lappend had $pr }
    }
    proc ::ase::session_for_current {} { return {s1 lib cell tb} }
    proc ::ase::session_state {id} { return {} }
    proc ::ase::runstate_read {live} { return {corner tt} }
    fresh
    set a [dict get [opa::run_state] source]
    edit R1
    set m [lindex [mark] 0]
    set b [dict get [opa::run_state] source]
    xschem undo
    set c [dict get [opa::run_state] source]
    foreach pr {::ase::session_for_current ::ase::session_state ::ase::runstate_read} { rename $pr {} }
    foreach pr $had { rename ${pr}_was_1962 $pr }
    check "A1 OP Analyzer, where it names the run: plain on an unmarked sheet, `values of the run before an edit` on a marked one, plain again after the undo" \
        [list $a $m $b $c] [list {the last run of tb} 1 {the last run of tb: values of the run before an edit} {the last run of tb}]
}

# the prints: 1 when the sentence is in the print
proc in_svg {} {
    set f [file join $::scratch seen.svg] ; file delete -force $f
    if {[catch {xschem print svg $f}] || ![file exists $f]} { return ? }
    set t [rbin $f] ; file delete -force $f
    return [expr {[string first {Values of the run before an edit} $t] >= 0}]
}
proc in_pdf {} {
    set f [file join $::scratch seen.ps] ; file delete -force $f
    if {[catch {xschem print ps $f}] || ![file exists $f]} { return ? }
    set t [rbin $f] ; file delete -force $f
    return [expr {[string first {Values of the run before an edit} $t] >= 0}]
}
group V {
    fresh
    set a [list [in_svg] [in_pdf]]
    edit R1
    set b [list [in_svg] [in_pdf]]
    # where it is on the page: the text's place in each print, in the page's own units
    set f [file join $scratch seen.svg] ; file delete -force $f ; catch {xschem print svg $f}
    set sx ? ; set sy ? ; catch { regexp {translate\(([0-9.]+), ([0-9.]+)\)" >Values of the run before an edit} [rbin $f] -> sx sy } ; file delete -force $f
    set f [file join $scratch seen.ps] ; file delete -force $f ; catch {xschem print ps $f}
    set px ? ; set py ? ; set pgy ?
    catch { set ps [rbin $f] ; regexp {NP ([0-9.]+) ([0-9.]+) MT \(Values of the run before an edit} $ps -> px py ; regexp {/PageSize \[([0-9.]+) ([0-9.]+)\]} $ps -> pgx pgy }
    file delete -force $f
    xschem undo
    check "V1 the SVG print and the PostScript print (the PDF's source) carry the line when the screen does: not before the edit, with it after, not after the undo" \
        [list $a $b [list [in_svg] [in_pdf]]] {{0 0} {1 1} {0 0}}
    puts "note: V2 the line's place: SVG at $sx,$sy ; PostScript at $px,$py of a page $pgy high (its y runs up)"
    check "V2 the line is at the page's top left in both prints (within 40 units of the corner; the PostScript page's y runs up from its foot)" \
        [list [expr {[string is double -strict $sx] && $sx < 40 && $sy < 40}] [expr {[string is double -strict $px] && [string is double -strict $pgy] && $px < 40 && ($pgy - $py) < 40 && $py < $pgy}]] {1 1}
}

# BY PIXELS: the red letters in the top left strip of the window's picture
proc redpx {} {
    update
    set png [file join $::scratch seen.png]
    file delete -force $png
    xschem print png $png
    set im [image create photo -file $png]
    set n 0 ; set w [expr {min(700, [image width $im])}]
    for {set y 0} {$y < 40} {incr y} { for {set x 0} {$x < $w} {incr x} {
        lassign [$im get $x $y] r g b
        if {$r > 120 && $g < 70 && $b < 40} { incr n }
    } }
    image delete $im ; file delete -force $png
    return $n
}
proc there {n} { return [expr {$n > 200 ? {line} : ($n == 0 ? {none} : "some:$n")}] }
proc holdkb {} { raise . ; update ; focus -force .drw ; update ; return [expr {[focus] eq {.drw}}] }
proc keys {args} { foreach k $args { event generate .drw $k ; update } }
proc pointer {x y} { event generate .drw <Motion> -warp 1 -x $x -y $y ; update }

group G {
    if {!$GUI} { puts "skip: G1 G2 gestures given up (no display on this arm)" ; return }
    fresh ; xschem zoom_full ; update
    if {![holdkb]} { puts "skip: G1 G2 gestures given up (the schematic window could not take the keyboard)" ; return }
    set n0 [xschem get instances] ; set w0 [xschem get wires]
    xschem unselect_all ; xschem select instance [idx R1] ; pointer 300 300
    keys <Control-KeyPress-c> <Control-KeyPress-v> ; pointer 340 320 ; keys <KeyPress-Escape>
    xschem unselect_all ; update
    check "G1 Ctrl-c, Ctrl-v, Escape (a paste given up): the sheet holds what it held and there is no line (the question; the pixels)" \
        [list [expr {[xschem get instances] == $n0}] [lindex [mark] 0] [there [redpx]]] {1 0 none}
    pointer 300 300 ; keys <KeyPress-w> ; pointer 360 300 ; keys <KeyPress-Escape>
    set a [list [expr {[xschem get wires] == $w0}] [lindex [mark] 0] [there [redpx]]]
    xschem unselect_all ; xschem select instance [idx R1] ; pointer 300 300
    keys <KeyPress-m> ; pointer 360 340 ; keys <KeyPress-Escape>
    xschem unselect_all ; update
    set b [list [lindex [mark] 0] [there [redpx]]]
    xschem select instance [idx R1] ; pointer 300 300
    keys <KeyPress-c> ; pointer 360 340 ; keys <KeyPress-Escape>
    xschem unselect_all ; update
    check "G2 a wire, a move and a copy begun and given up with Escape: no line after each" \
        [list $a $b [list [expr {[xschem get instances] == $n0}] [lindex [mark] 0] [there [redpx]]]] {{1 0 none} {0 none} {1 0 none}}
}

group P {
    if {!$GUI} { puts "skip: P0 to P9 the line by its pixels (no display on this arm)" ; return }
    fresh ; xschem zoom_full ; update
    check "P0 the values on the sheet, nothing edited: no red letters in the top left strip" [there [redpx]] none
    edit R1 ; update
    check "P1 after the edit: the line's letters are there" [there [redpx]] line
    xschem undo ; update
    check "P2 after the undo: none" [there [redpx]] none
    xschem redo ; update
    netrun ; update
    check "P3 after the next Netlist and Run: none" [there [redpx]] none
    fresh ; xschem zoom_full ; update
    catch {xschem netlist -noalert} ; update
    edit R1 ; update
    run_again ; update
    check "P4 a netlist, an edit while the simulation runs, the run's values drawn: the letters are there" [there [redpx]] line
    fresh ; xschem zoom_full ; edit R1 ; update
    set b [there [redpx]]
    xschem set_modify 0 ; xschem load $TOP ; xschem annotate_op $RAW 0 ; xschem set annot_show 1 ; xschem zoom_full ; update
    check "P5 the edit dropped, the sheet loaded again from the disk with the same results drawn again: the letters were there, and are gone" \
        [list $b [there [redpx]]] {line none}
    open_top ; xschem zoom_full ; edit R1 ; netrun ; update
    xschem undo ; update
    set a [there [redpx]]
    xschem redo ; update
    check "P6 an undo past the sheet of the values: there; a redo back to it: none" [list $a [there [redpx]]] {line none}
    fresh ; xschem zoom_full ; edit R1 ; update
    run_again ; update
    set a [there [redpx]]
    netrun ; update
    check "P9 an edit, then new results with no new netlist (`Run`): the letters are there; after Netlist and Run: none" [list $a [there [redpx]]] {line none}
    fresh ; xschem zoom_full ; update
    set blk_bytes [rbin [file join $scratch blk.sch]]
    down x1 ; xschem zoom_full ; update
    set a [there [redpx]]
    edit R3 ; update
    set b [there [redpx]]
    xschem save ; xschem go_back ; xschem zoom_full ; update
    set got [list $a $b [there [redpx]]]
    set f [open [file join $scratch blk.sch] w] ; fconfigure $f -translation binary ; puts -nonewline $f $blk_bytes ; close $f
    check "P7 in the block below: none; an edit there: there; on the bench after the way up: there" $got {none line line}
    fresh ; xschem zoom_full ; edit R1 ; update
    xschem save ; xschem unselect_all
    catch {xschem schematic_in_new_window force}
    set p [xschem get current_win_path]
    catch {xschem annotate_op $RAW 0} ; xschem set annot_show 1 ; xschem zoom_full ; update
    set got [list [expr {$p ne {.drw}}] [there [redpx]]]
    catch {xschem new_schematic destroy $p {} 0} ; catch {xschem new_schematic switch .drw {} 0}
    xschem set_modify 0
    redo_fixture
    check "P8 the bench edited and saved, a second tab on it with the same results: the letters are there in that tab" $got {1 line}
}

open_top
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
