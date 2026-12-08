# test_notice_in_log_and_status_field_1970.tcl -- issue 1970: a notice that
# stands over the ASE-L status bar is said in the Simulation Log too, and a
# sentence a door of the schematic window said in the Command window alone is
# said in that window's own status line too (doc/claude/issues/1970-*.md).
#
#   F  Tools > OP Analyzer (key 7) with no transistor selected, and on a device
#      that is no transistor: the whole sentence in the Command window, once,
#      and a short form in the status line of the schematic window
#      (xschem::field_say, opaw::say), held by the editor's own rule.
#   L  the session window: a Run with a notice over the status bar says it in
#      the Simulation Log window: as the log's first lines, which stay (also
#      through a File > Save during the run), and again at the log's end once
#      the run is over; a log window closed and opened again shows it; never
#      in a file (ase::ui::log_notice, ase::ui::log_notice_again).
#
# WHICH ROWS CARRY THE REPAIR: the receipt R7-N-fix.md says how each was seen red.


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
set scratch [test_scratch notice_in_log_and_status_field_1970]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# =============================================================================
# THE FIXTURE, in the scratch folder
#   tb    V1, RD, x1 (blk)
#   blk   R1, R3 (the device the user deletes in the block)
#   oth   a sheet no design uses
# =============================================================================
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
proc fx_sym {file} {
    set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
    append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
    append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
    append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
    append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
    wfile [file join $::scratch $file] $t
}
fx_sym blk.sym
wfile [file join $scratch blk.sch] "$head
N 100 -100 100 -30 {}
N 100 30 100 100 {}
N 300 100 300 130 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}
C {devices/lab_pin} 300 100 0 0 {name=l3 lab=A}
C {devices/lab_pin} 300 190 0 0 {name=l4 lab=B}"
wfile [file join $scratch oth.sch] "$head
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}"
wfile [file join $scratch tb.sch] "$head
N 0 -100 0 -30 {}
N 0 30 0 100 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 350 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 350 30 0 0 {name=l10 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE mlib [file join $scratch mlib]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set BLK [file join $scratch blk.sch]
set OTH [file join $scratch oth.sch]
set SYM [file join $scratch blk.sym]
set TOP0 [rbin $TOP]
set BLK0 [rbin $BLK]
set OTH0 [rbin $OTH]
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set RUN [file join $scratch run]
file mkdir $RUN
set NL [file join $RUN tb.spice]
set ::descend_readonly 1   ;# browse mode, as src/cadence_style_rc sets it
set STATE [dict create design [dict create lib colib cell tb view schematic] \
               rundir $RUN simulator ngspice save_op_params 0]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] [xschem get readonly] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc down {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; xschem descend ; xschem unselect_all ; return [at] }
proc baks {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~*]] }
proc baksig {} {
    set t {}
    foreach f [baks] { set p [file join $::scratch $f] ; lappend t [list $f [file size $p] [exec stat -c %y $p]] }
    return $t
}
proc fresh {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    file delete -force $::NL
    wbin $::TOP $::TOP0 ; wbin $::BLK $::BLK0 ; wbin $::OTH $::OTH0
    set ::autosave_backup 1
    xschem set readonly 0
    xschem load $::TOP
    xschem set netlist_type spice
    xschem unselect_all
    return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# THE USER'S STEPS: into the block, Edit > Make Editable, Delete of R3
proc edit_block {} { down x1 ; xschem set readonly 0 ; del R3 }
# the door of every netlist of ASE-L, on both arms (as the suite of issue 1937 asks it)
if {!$GUI && [llength [info procs ::ase::netlist_in_place]]} {
    rename ::ase::netlist_in_place ::ase::netlist_in_place_1970
    proc ::ase::netlist_in_place {state cell} {
        set had [info exists ::has_x] ; set v {}
        if {$had} { set v $::has_x ; unset ::has_x }
        set rc [catch {::ase::netlist_in_place_1970 $state $cell} r o]
        if {$had} { set ::has_x $v }
        return -options $o $r
    }
}
proc door {} {
    set fake 0 ; set stub 0
    if {![info exists ::has_x]} { set ::has_x 1 ; set fake 1 }
    if {$fake && [llength [info commands ::winfo]] == 0} { proc ::winfo {args} { return 0 } ; set stub 1 }
    set rc [catch {ase::netlist $::STATE} r]
    if {$stub} { rename ::winfo {} }
    if {$fake} { unset -nocomplain ::has_x }
    return [list $rc $r]
}
# the netlist the door wrote: {written; RD at its top; R3 inside the block's subcircuit}
proc nl {} {
    if {![file exists $::NL]} { return {0 - -} }
    set t [rfile $::NL]
    set i [string first "\n.subckt blk" [string tolower $t]]
    set top $t ; set sub {}
    if {$i >= 0} { set top [string range $t 0 $i] ; set sub [string range $t $i end] }
    return [list 1 [regexp -line -nocase {^RD } $top] [regexp -line -nocase {^R3 } $sub]]
}
# WHAT THE COMMAND WINDOW WAS TOLD: every line given to it, on both arms
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_1970 }
# ⚠ IT ANSWERS NOTHING, AS THE PRODUCT'S OWN PROC DOES. The engine mirrors every logged
# action into the Command window through this proc (log_action_echo, util.c) and leaves
# the answer of that call as the answer of the command being logged. A stand-in that
# ended in its `catch` answered `0`, so with the action log on (the regression's display
# lane; `run_suites.sh` passes --nolog) `xschem save` answered `0` and the menu's pick
# echoed that as its output: row V8 was red there and green alone.
proc ::ciw_echo {line {tag {}}} {
    lappend ::said $line
    if {[llength [info commands ::ciw_echo_1970]]} { catch {::ciw_echo_1970 $line $tag} }
    return
}
proc said {pat} { set n 0 ; foreach m $::said { if {[string match $pat $m]} { incr n } } ; return $n }
proc saidline {pat} { foreach m $::said { if {[string match $pat $m]} { return $m } } ; return {} }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
set ::NOTED {}
proc note_once {s} { if {$s ne {} && [lsearch -exact $::NOTED $s] < 0} { lappend ::NOTED $s ; puts "note: the sentence as the product says it: $s" } }
proc in {s what} { expr {[string first $what $s] >= 0} }
# the door of the OP Analyzer as a hand opens it: the entry of the Tools menu, or key 7 on
# the sheet (the keyboard is given to the sheet first); with no display, the proc both call
proc door7 {how} {
    if {!$::GUI} { return [opaw::key] }
    if {$how eq {menu}} {
        set mb [xschem get top_path].menubar
        foreach mm [winfo children $mb] {
            if {[winfo class $mm] ne {Menu}} { continue }
            set n [$mm index end] ; if {$n eq {none}} { continue }
            for {set i 0} {$i <= $n} {incr i} {
                if {[$mm type $i] eq {command} && [$mm entrycget $i -label] eq {OP Analyzer}} { $mm invoke $i ; update ; return {} }
            }
        }
        error "no entry `OP Analyzer` in the menu bar"
    }
    set d [xschem get top_path].drw
    # key 7 is a key of the Cadence profile: with the profile not loaded (this session), its
    # own binding line is read out of src/cadence_style_rc and given to the sheet as written
    if {[bind $d <Key-7>] eq {}} {
        foreach l [split [rfile [file join $::repo src cadence_style_rc]] "\n"] {
            if {[string match {bind .drw <Key-7> *} $l]} { uplevel #0 $l ; break }
        }
    }
    if {[bind $d <Key-7>] eq {}} { error "the Cadence profile binds no key 7" }
    raise [winfo toplevel $d] ; focus -force $d ; update
    for {set i 0} {$i < 50 && [focus] ne $d} {incr i} { after 20 ; update }
    if {[focus] ne $d} { error "the sheet does not hold the keyboard" }
    event generate $d <KeyPress> -keysym 7 ; update
    event generate $d <KeyRelease> -keysym 7 ; update
    return {}
}
proc sline {} {
    set t {}
    catch {set t [[xschem get top_path].statusbar.1 cget -text]}
    return $t
}
set SHORT {Select one transistor, then press 7 (OP Analyzer)}
# =============================================================================
# F  the schematic window's status line
# =============================================================================
group F {
    fresh
    xschem unselect_all
    catch {xschem statusmsg { }}
    set h0 [xschem get statusmsg_hold]
    set ::said {}
    # THE DOOR ITSELF: Tools > `OP Analyzer`, the menu's entry (with no display there is no
    # menu: the proc the entry and key 7 call)
    set rc [catch {door7 menu} r]
    set whole [saidline {OP Analyzer: select one transistor*}]
    note_once $whole
    check "F1 TOOLS > OP ANALYZER (the menu's entry) WITH NO TRANSISTOR SELECTED: the Command window is told the whole sentence, once, and no other sentence of the OP Analyzer (with the action log on the engine's own mirror of the logged entry is told too, and is not counted); the status line of the schematic window is given a line and holds it against the next readout (held before; {raised, answer}; lines of the OP Analyzer told; of them the sentence; held after)" \
        [list $h0 [list $rc $r] [said {OP Analyzer: *}] [said {OP Analyzer: select one transistor on the schematic first, then press 7 (or Tools > OP Analyzer).}] [xschem get statusmsg_hold]] \
        {0 {0 {}} 1 1 1}
    if {!$GUI} {
        puts "skip: F2 F3 the words in the status line (the status line is a widget: no display on this arm)"
    } else {
        update
        set w [xschem get top_path].statusbar.1
        set got [sline]
        note_once "status line: $got"
        set fits [expr {[font measure [$w cget -font] $got] <= [winfo width $w]}]
        puts "note: the status line has [winfo width $w] px on a screen of [winfo screenwidth .]x[winfo screenheight .]; the short form needs [font measure [$w cget -font] $got] px; the Command window in view: [xschem::notify_ciw_visible]"
        xschem redraw ; update
        set after [list [sline] [said {OP Analyzer: *}]]
        check "F2 THE WORDS IN THE STATUS LINE: the short form, the way out first, whole inside the label; a redraw says nothing again and leaves it (the line; fits the label; after a redraw: {the line; lines told})" \
            [list $got $fits $after] [list $SHORT 1 [list $SHORT 1]]
        # the editor's own rule takes it down: what the editor says next stands in its place
        xschem statusmsg {the next line of the editor} ; update
        check "F3 WHAT THE EDITOR SAYS NEXT STANDS IN ITS PLACE (the line; held)" [list [sline] [xschem get statusmsg_hold]] {{the next line of the editor} 0}
    }
    # a device that is no transistor: the reason, with what happened first
    xschem unselect_all ; xschem select instance [idx RD]
    catch {xschem statusmsg { }}
    set ::said {}
    set rc [catch {door7 key} r]                  ;# key 7, pressed on the sheet
    set whole [saidline {OP Analyzer: *}]
    note_once $whole
    set st {}
    if {$GUI} { update ; set st [sline] ; note_once "status line: $st" }
    xschem unselect_all
    check "F4 KEY 7 PRESSED ON THE SHEET WITH A RESISTOR SELECTED: the Command window is told why, once; the status line is given a line that says first that the OP Analyzer did not open ({raised, answer}; lines of the OP Analyzer told (with the action log on the engine's own mirror of a logged step is told too, and is not counted); names RD; held; the status line starts with `OP Analyzer did not open: ` and goes on with the Command window's reason: on the display arm)" \
        [list [list $rc $r] [said {OP Analyzer: *}] [in $whole {RD}] [xschem get statusmsg_hold] \
              [expr {!$GUI || ($whole ne {} && $st eq "OP Analyzer did not open: [string range $whole 13 end]")}]] \
        {{0 {}} 1 1 1 1}
    catch {xschem statusmsg { }}
    # THE OTHER DOORS OF THE SCHEMATIC WINDOW (the reader's table). These three rows call the
    # proc the key or the entry calls (rdw::key, alt2_toggle_view, make_symbol_dialog): the
    # key itself is not pressed here.
    xschem unselect_all ; xschem select instance [idx RD] ; xschem select instance [idx V1]
    set ::said {}
    set rc [catch {rdw::key annotation} r]
    set st1 {} ; if {$GUI} { update ; set st1 [sline] }
    set r5 [list $rc [said {Results window: more than one object is selected*}] [xschem get statusmsg_hold] \
                [expr {!$GUI || $st1 eq {Select exactly one device, or nothing, then press the key again (Results window)}}]]
    xschem unselect_all
    catch {xschem statusmsg { }}
    set ::said {}
    set rc [catch {alt2_toggle_view} r]
    set st2 {} ; if {$GUI} { update ; set st2 [sline] }
    set r6 [list $rc [said {no symbol view for tb}] [xschem get statusmsg_hold] \
                [expr {!$GUI || $st2 eq {Make a symbol view first: there is none for tb (toggle view)}}]]
    catch {xschem statusmsg { }}
    set ::said {}
    set rc [catch {make_symbol_dialog {}} r]
    set st3 {} ; if {$GUI} { update ; set st3 [sline] }
    set r7 [list $rc [said {Save the schematic to a real file before making a symbol.}] [xschem get statusmsg_hold] \
                [expr {!$GUI || $st3 eq {File > Save as first, then make the symbol (this sheet has no file yet)}}]]
    catch {xschem statusmsg { }}
    # THE CLOSING PASS (the reader's P4): the Results window's pick mode. Its status line is
    # narrower (411 px in the user's window, as the reader measured it); the short form
    # must be whole in that, and goes when the pick mode ends.
    if {!$GUI} {
        puts "skip: F6 the pick mode of the Results window (it needs a display)"
    } else {
        xschem unselect_all
        catch {xschem statusmsg { }}
        set ::said {}
        set rc [catch {rdw::key annotation} r]
        update
        set pk [sline]
        set w [xschem get top_path].statusbar.1
        set px [font measure [$w cget -font] $pk]
        set running 0 ; catch {set running [rdw::pick_running]}
        catch {rdw::pick_end} ; update
        check "F6 A RESULTS WINDOW KEY WITH NOTHING SELECTED (the pick mode), THEN ITS END: the Command window is told the old sentence once; the status line says the way on first, in words that are whole in 411 px; when the pick mode ends the line is taken down ({raised}; the sentence in the Command window; the pick mode runs; the status line; it needs no more than 411 px; after the end: the status line reads it; held)" \
            [list $rc [said {Results window: click a device to show its operating-point columns; ESC ends. Clicking does not change the selection.}] $running $pk [expr {$px <= 411}] \
                  [expr {[sline] eq $pk}] [xschem get statusmsg_hold]] \
            [list 0 1 1 {Click a device; ESC ends (Results window)} 1 0 0]
        catch {destroy .rdw} ; update
    }
    check "F5 A RESULTS WINDOW KEY WITH TWO OBJECTS SELECTED, THE TOGGLE OF THE VIEW ON A CELL WITH NO SYMBOL VIEW, MAKE SYMBOL ON A SHEET WITH NO FILE (the procs of the three doors): each tells the Command window its sentence once and gives the schematic window's status line a short form, the way out first, held (per door: {raised}; the sentence in the Command window; held; the words of the status line: on the display arm)" \
        [list $r5 $r6 $r7] {{0 1 1 1} {0 1 1 1} {0 1 1 1}}
}
proc t_until {script {ms 20000}} {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < $ms} {
        if {![catch {uplevel #0 $script} r] && $r} { return 1 }
        after 20 ; catch {update}
    }
    return 0
}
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
proc logt {} { set t {} ; catch {set t [$::gtop.logwin.t get 1.0 {end - 1 chars}]} ; return $t }
proc count {s what} { set n 0 ; set i 0 ; while {[set i [string first $what $s $i]] >= 0} { incr n ; incr i } ; return $n }
if {!$GUI} {
    puts "skip: L1 L2 L3 L4 L5 the Simulation Log window (no display on this arm)"
} else {
    group L {
        fresh
        set mlib [file join $scratch mlib]
        file mkdir [file join $mlib bench schematic] [file join $mlib mblk schematic] [file join $mlib mblk symbol]
        wfile [file join $mlib bench schematic bench.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 250 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 250 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 250 30 0 0 {name=l10 lab=0}
C {mlib/mblk} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
        set MB [file join $mlib bench schematic bench.sch]
        set MBLK [file join $mlib mblk schematic mblk.sch]
        set MSYM [file join $mlib mblk symbol mblk.sym]
        file copy -force $BLK $MBLK
        file copy -force $SYM $MSYM
        # (the sheets are made 1000 s old BEFORE anything opens them, so that a netlist
        # the suite makes older is still newer than every sheet nobody saved since; a
        # file's time is never set after it is open: File > Save would ask about it)
        foreach f [list $MB $MBLK $MSYM] { file mtime $f [expr {[clock seconds] - 1000}] }
        library_new_view mlib bench ngspice_state1 ngspice_state1
        set gkey [ase::session_key mlib bench ngspice_state1]
        ase::session_open $gkey [file normalize [xschem cellview_path mlib/bench ngspice_state1]]
        set st [ase::session_state $gkey]
        dict set st rundir [file join $scratch mrun]
        dict set st analyses {{type op enabled 1}}
        dict set st save_op_params 0
        ase::session_update $gkey $st
        ase::open_state mlib bench ngspice_state1
        update
        set gtop [ase::ui::window_for $gkey]
        ase::ui::design_window $gkey
        update
        file mkdir [file join $scratch mrun]
        set MNL [file join $scratch mrun bench.spice]
        set nrc [catch {ase::netlist [ase::session_state $gkey]} nr]
        if {$nrc || ![file exists $MNL]} { error "the bench's netlist was not written: $nr" }
        # THE SIMULATOR IS NOT STARTED (as in the suite of issue 1950): the step after the
        # door's own checks answers a run id; with REALRUN it starts a child process through
        # the product's own `execute`, which lives until the suite lets it go, and whose end
        # the product itself handles (ase::ui::run_finished).
        set ::REALRUN 0
        set ::GO [file join $scratch go.flag]
        file delete -force $::GO
        rename ::ase::run_deck ::ase::run_deck_orig
        proc ::ase::run_deck {state nl {cb {}} args} {
            set ::RAN $nl
            if {!$::REALRUN} { return 0 }
            set ::execute(callback) $cb
            return [execute 0 sh -c "echo simulator line one; while \[ ! -e '$::GO' \]; do sleep 0.1; done; echo simulator line last"]
        }
        proc run_over {} { catch {ase::ui::drop_trace $::gkey} ; ase::session_setattr $::gkey run_id {} }
        proc run_ends {} {
            wfile $::GO go
            set e [t_until {expr {[$::gtop.status.stat cget -text] ne {Status: Running}}} 30000]
            update
            file delete -force $::GO
            return $e
        }
        set m $gtop.mb.sim
        set HEAD {--- ASE-L about this run (not simulator output; not in the log file) ---}
        catch {set HEAD [ase::ui::lbl_log_notice]}
        set LOGF {}
        catch {set LOGF [[ase::backend_hook ngspice log_file] [ase::session_state $gkey]]}
        # control: a run with no notice over the bar
        set ::RAN {} ; set ::said {} ; set ::REALRUN 1
        catch {$m invoke [$m index Run]} ; update
        set ::REALRUN 0
        t_until {expr {[string first {simulator line one} [logt]] >= 0}} 20000
        set ended [run_ends]
        set t0 [logt]
        check "L1 CONTROL, A RUN WITH NO NOTICE OVER THE STATUS BAR: the Simulation Log holds the simulator's lines and nothing of ASE-L's (ended within the bound; no line over the bar; the simulator's first line; its last; the head line; tagged ranges)" \
            [list $ended [seen $gtop.why] [in $t0 {simulator line one}] [in $t0 {simulator line last}] [count $t0 $HEAD] [llength [$gtop.logwin.t tag ranges asenote]]] \
            {1 NOT-SHOWN 1 1 0 0}
        run_over
        # A NOTICE AT THE RUN: Edit > Make Editable, Delete on V1 on the bench, not saved, Run
        xschem set readonly 0
        del V1
        set ::RAN {} ; set ::said {} ; set ::REALRUN 1
        catch {$m invoke [$m index Run]} ; update
        set ::REALRUN 0
        set line [seen $gtop.why]
        note_once $line
        t_until {expr {[string first {simulator line one} [logt]] >= 0}} 20000
        set t1 [logt]
        set during [list [$gtop.status.stat cget -text] [expr {$line ni {{} NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] [count $t1 $HEAD] [count $t1 $line] \
                        [expr {[string first $HEAD $t1] >= 0 && [string first $HEAD $t1] < [string first {simulator line one} $t1]}]]
        set ended [run_ends]
        set t2 [logt]
        set tail [string trimright $t2]
        set wrap {}
        catch {set wrap [$gtop.logwin.t tag cget asenote -wrap]}
        set infile 0
        if {$LOGF ne {} && [file exists $LOGF]} { set infile [count [rfile $LOGF] $HEAD] }
        check "L2 A RUN WITH A NOTICE OVER THE STATUS BAR (the bench edited since its netlist): while the run goes on the Simulation Log starts with the notice under a line that says whose words they are, before the simulator's first line; once the run is over those first lines are still there and the notice is said again as the END of the log, whole, wrapped at the window's width; nothing of it is in a log file (while running: {the status; a line over the bar; the head line; the sentence; before the simulator's first line}; ended within the bound; after: the head line, times; the sentence, times; the log still starts with the head line; the log ends with the sentence; the last head line is after the simulator's last line; the tag wraps by words; in the log file; background errors)" \
            [list $during $ended [count $t2 $HEAD] [count $t2 $line] [string first $HEAD $t2] [expr {$line ne {} && [string range $tail end-[expr {[string length $line] - 1}] end] eq $line}] \
                  [expr {[string first {simulator line last} $t2] >= 0 && [string first {simulator line last} $t2] < [string last $HEAD $t2]}] $wrap $infile [llength $::BG]] \
            [list {{Status: Running} 1 1 1 1} 1 2 2 0 1 1 word 0 0]
        run_over
        # THE READER'S M1: FILE > SAVE WHILE THE RUN GOES ON. The bench is still edited and not
        # saved: Run, then File > Save during the run, then the run's own end.
        set ::RAN {} ; set ::said {} ; set ::REALRUN 1
        catch {$m invoke [$m index Run]} ; update
        set ::REALRUN 0
        set lineM [seen $gtop.why]
        t_until {expr {[string first {simulator line one} [logt]] >= 0}} 20000
        xschem save ; update
        set mid [list [seen $gtop.why] [count [logt] $HEAD]]
        # (the simulator's log file, which the stand-in does not write: for row L4)
        if {$LOGF ne {}} { wfile $LOGF "simulator line one\nsimulator line last" }
        set ended [run_ends]
        set tM [logt]
        set tailM [string trimright $tM]
        check "L5 FILE > SAVE ON THE BENCH WHILE THE RUN GOES ON: the line over the bar goes at the save, and the Simulation Log KEEPS what the run was started with: its first lines stay, and the run's end says the same notice at the END of the log (the notice the run started with was up; after the save: {the line over the bar; the head line in the log}; ended within the bound; after the run: the line over the bar; the head line, times; the log starts with it; the log ends with the sentence the run was started with; the netlist that ran holds V1; background errors)" \
            [list [expr {$lineM ni {{} NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] $mid $ended [seen $gtop.why] [count $tM $HEAD] [string first $HEAD $tM] \
                  [expr {$lineM ne {} && [string range $tailM end-[expr {[string length $lineM] - 1}] end] eq $lineM}] [regexp -line -nocase {^V1 } [rfile $MNL]] [llength $::BG]] \
            [list 1 {NOT-SHOWN 1} 1 NOT-SHOWN 2 0 1 1 0]
        run_over
        # THE READER'S L2: THE LOG WINDOW CLOSED AND OPENED AGAIN (Simulation > Log), after the
        # run and during the next one
        destroy $gtop.logwin ; update
        catch {$m invoke [$m index Log]} ; update
        set tA [logt]
        set ::RAN {} ; set ::said {} ; set ::REALRUN 1
        catch {$m invoke [$m index Run]} ; update
        set ::REALRUN 0
        set lineR [seen $gtop.why]
        note_once $lineR
        t_until {expr {[string first {simulator line one} [logt]] >= 0}} 20000
        destroy $gtop.logwin ; update
        catch {$m invoke [$m index Log]} ; update
        set tB [logt]
        set ended [run_ends]
        check "L4 THE LOG WINDOW CLOSED AND OPENED AGAIN WITH SIMULATION > LOG: after the run it is filled from the log file and shows the run's notice again, first and last; during the next run (which says that the netlist is older than the saved bench) it is filled from the run so far and starts with that run's notice (after the run: the head line, times; the log starts with it; ends with the sentence; the simulator's lines from the file; during the next run: a line over the bar; the head line, times; the log starts with it; holds that run's sentence; ended within the bound; background errors)" \
            [list [count $tA $HEAD] [string first $HEAD $tA] [expr {$lineM ne {} && [string range [string trimright $tA] end-[expr {[string length $lineM] - 1}] end] eq $lineM}] [in $tA {simulator line last}] \
                  [expr {$lineR ni {{} NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] [count $tB $HEAD] [string first $HEAD $tB] [expr {$lineR ne {} && [in $tB $lineR]}] $ended [llength $::BG]] \
            [list 2 0 1 1 1 1 0 1 1 0]
        run_over
        # the cause ended (File > Save on the bench, the netlist written anew), then a Run with nothing to say: the next
        # run's log starts empty and holds no notice
        xschem save ; update
        catch {ase::netlist [ase::session_state $gkey]} ; update   ;# and the netlist written anew
        set ::RAN {} ; set ::said {} ; set ::REALRUN 1
        catch {$m invoke [$m index Run]} ; update
        set ::REALRUN 0
        t_until {expr {[string first {simulator line one} [logt]] >= 0}} 20000
        set ended [run_ends]
        set t3 [logt]
        check "L3 THE NEXT RUN, WITH NOTHING OVER THE BAR: its log holds no notice (ended within the bound; the line over the bar; the head line; tagged ranges)" \
            [list $ended [seen $gtop.why] [count $t3 $HEAD] [llength [$gtop.logwin.t tag ranges asenote]]] {1 NOT-SHOWN 0 0}
        run_over
        rename ::ase::run_deck {}
        rename ::ase::run_deck_orig ::ase::run_deck
        xschem set_modify 0
        catch {ase::ui::set_status $gkey idle}
    }
}

fresh

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
