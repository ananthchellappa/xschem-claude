# test_doors_count_places_first_2000.tcl -- issue 2000: with every place for a window or
# a tab taken, the other doors into a new one count the places first and say the sentence
# before anything is asked, written or unselected (doc/claude/issues/2000-*.md).
#
#   F  the full house, filled for real with the editor's own command:
#        F1 the typed `xschem new_schematic create` (the command of the ` + ` and of Ctrl-t)
#        F2 the typed `xschem schematic_in_new_window force`
#        F3 File > `Open selected schematic in new window` on a selected block
#        F4 the same door with nothing selected
#        F5 the typed `xschem symbol_in_new_window`
#        F6 the ` + ` of the tab row, pressed (a display)
#        F7 the tab menu's `Open` of the other view (a display)
#        F8 the Descend form's own door says its own sentence, once (issue 1988), no other
#   H  the full house, and what needs no place: a tab that already shows the sheet asked
#      for (H1 to H3: the way to that tab; since issue 2075 with no box), a selection the
#      typed command opens nothing for (H4 to H6: answered as before, nothing said), and
#      the reopen flags of File > Open's command (H7: the tab in front is not made read-only)
#   G  one place free: the same doors open, and say nothing
#
# WHICH ROWS CARRY THE REPAIR: the receipt R9-T-fix.md says how each was seen red.

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
    flush stdout
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

set ::autosave_backup 1
set ::litter0 [file exists [file join [test_startup_dir] untitled~.sch]]
set no_recent_files 1 ; set ::update_recent_files 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch doors_count_places_first_2000]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { file mkdir [file dirname $p] ; set f [open $p w]; puts $f $body; close $f }

# THE FIXTURE, in the scratch folder: tb (V1, RD, the block x1), blk (symbol and schematic),
# oth (a sheet no design uses: the last tab of the full house shows it)
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set symtext "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append symtext "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append symtext "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append symtext "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append symtext "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch blk.sym] $symtext
wfile [file join $scratch blk.sch] "$head
N 100 -100 100 -30 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $scratch oth.sch] "$head
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}"
wfile [file join $scratch tb.sch] "$head
N 0 -100 0 -30 {lab=IN}
N 0 30 0 100 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set OTH [file join $scratch oth.sch]
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir

proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
# the autosave files beside the cells, each with its size and the time it was written
proc baks {} {
    set t {}
    foreach f [lsort [glob -nocomplain -directory $::scratch -tails *~*]] {
        set p [file join $::scratch $f]
        lappend t [list $f [file size $p] [exec stat -c %y $p]]
    }
    return $t
}
# WHAT THE COMMAND WINDOW WAS TOLD: every line given to it, on both arms
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_2000 }
proc ::ciw_echo {line {tag {}}} {
    lappend ::said $line
    if {[llength [info commands ::ciw_echo_2000]]} { catch {::ciw_echo_2000 $line $tag} }
    return
}
proc said {pat} { set n 0 ; foreach m $::said { if {[string match $pat $m]} { incr n } } ; return $n }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
# EVERY BOX THAT ASKS is counted and answered so that the door goes on (`ok`: open it beside)
set ::asked {}
set ::aoq_answer ok   ;# what `Already open` is answered: ok (open it beside), cancel (go to the one that shows it)
if {$GUI} { proc ::tk_messageBox {args} { lappend ::asked $args ; return ok } }
if {[llength [info commands ::already_open_question]]} {
    rename ::already_open_question ::already_open_question_2000
    proc ::already_open_question {args} { lappend ::asked $args ; return $::aoq_answer }
}
proc sline {} {
    set t {}
    if {$::GUI} { catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
proc cur {} { xschem get current_win_path }
proc quiet {} { catch {xschem statusmsg { }} ; set ::said {} ; set ::asked {} }
# the same, with the count of the refusal told so far kept in ::said1
proc quiet2 {} { set ::said1 [said $::S_CIW] ; quiet }
# what a place shows: its sheet, how many devices, its level, its mark of an edit
proc tabinfo {w} {
    set c [cur]
    xschem new_schematic switch $w ; if {$::GUI} { update }
    set r [list [file tail [xschem get schname]] [xschem get instances] [xschem get currsch] [xschem get modified]]
    xschem new_schematic switch $c ; if {$::GUI} { update }
    return $r
}
# the state a refusal must leave: the window in front, its level, its sheet, the mark of
# the edit, what is selected, the number of places, the autosave files (bytes and time)
proc state {} {
    list [cur] [xschem get currsch] [file tail [xschem get schname]] [xschem get modified] \
         [xschem get lastsel] [xschem selected_set] [xschem get ntabs] [baks]
}

set S_CIW {New window or tab: could not open one, every place is taken (close a window or tab first)}
set S_LINE {Close a window or tab: no new one could be opened}
set S_OPEN {Open in new window: could not open a new window or tab}

group F {
    xschem load $::TOP
    xschem unselect_all
    set w0 [cur]
    set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
    if {$GUI} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
    # the house is filled by the editor's own command until it takes no more
    set made {}
    for {set i 0} {$i < 60} {incr i} {
        set b [xschem get ntabs]
        catch {xschem new_schematic create {} {}} ; if {$GUI} { update }
        if {[xschem get ntabs] == $b} break
        lappend made [xschem get last_created_window]
    }
    set full [xschem get ntabs]
    puts "note: the house: [llength $made] more places made beside the first, then the editor took no more"
    check "F0 THE COUNT THE DOORS ASK IS THE EDITOR'S: hi_descend_house_full says 1 exactly when the editor takes no more" \
        [list [expr {[llength $made] >= 2}] [hi_descend_house_full]] {1 1}
    # the last place shows another sheet, with an edit that is not saved
    set last [lindex $made end]
    xschem new_schematic switch $last ; if {$GUI} { update }
    xschem load $::OTH
    xschem select instance [idx R3] ; xschem delete ; xschem unselect_all
    # the first place: the bench, with an edit that is not saved (its autosave file is on disk)
    xschem new_schematic switch $w0 ; if {$GUI} { update }
    xschem select instance [idx RD] ; xschem delete ; xschem unselect_all
    catch {xschem backup write}
    set last0 [tabinfo $last]
    puts "note: the autosave files beside the cells before the doors are pressed: [baks]"

    # F1 the typed command of the ` + ` and of Ctrl-t
    quiet ; set s0 [state]
    set rc [catch {xschem new_schematic create} r]
    if {$GUI} { update }
    check "F1 `xschem new_schematic create` IN THE FULL HOUSE SAYS THE SENTENCE (the Command window once; the status line's short form; no box; everything as it was: window, level, sheet, edit, selection, places, autosave files; the last place not taken over)" \
        [list $rc [said $S_CIW] [expr {[sline] eq $S_LINE}] [llength $::asked] [expr {[state] eq $s0}] [expr {[tabinfo $last] eq $last0}]] \
        {0 1 1 0 1 1}

    # F2 the typed way into a new window on the sheet in front
    quiet ; set s0 [state]
    set rc [catch {xschem schematic_in_new_window force} r]
    if {$GUI} { update }
    check "F2 `xschem schematic_in_new_window force` IN THE FULL HOUSE ANSWERS 0 AND SAYS THE SENTENCE ({raised, answer}; the Command window once; the short form; no box; everything as it was)" \
        [list [list $rc $r] [said $S_CIW] [expr {[sline] eq $S_LINE}] [llength $::asked] [expr {[state] eq $s0}] [expr {[tabinfo $last] eq $last0}]] \
        {{0 0} 1 1 0 1 1}

    # F3 File > `Open selected schematic in new window`, the block selected, by a hand
    xschem select instance [idx x1]
    quiet ; set s0 [state]
    set rc [catch {by_hand {open_sub_schematic}} r]
    if {$GUI} { update }
    check "F3 `Open selected schematic in new window` ON A SELECTED BLOCK IN THE FULL HOUSE: refused with its sentence BEFORE anything ({raised, answer}; its sentence once, the editor's own none; the line; no box; the window, level, sheet, edit, the block STILL SELECTED, the places and the autosave file's bytes and time as they were; the last place not taken over)" \
        [list [list $rc $r] [list [said $S_OPEN] [said $S_CIW]] [expr {[sline] eq $S_OPEN}] [llength $::asked] \
              [expr {[state] eq $s0}] [lindex $s0 4] [expr {[tabinfo $last] eq $last0}]] \
        {{0 0} {1 0} 1 0 1 1 1}

    # F4 the same door with nothing selected (the sheet itself beside itself)
    xschem unselect_all
    quiet ; set s0 [state]
    set rc [catch {by_hand {open_sub_schematic}} r]
    if {$GUI} { update }
    check "F4 THE SAME DOOR WITH NOTHING SELECTED IN THE FULL HOUSE: its sentence, and `Already open` is NOT asked first ({raised, answer}; its sentence once; the line; boxes; everything as it was, the autosave file's bytes and time too)" \
        [list [list $rc $r] [said $S_OPEN] [expr {[sline] eq $S_OPEN}] [llength $::asked] [expr {[state] eq $s0}] [expr {[tabinfo $last] eq $last0}]] \
        {{0 0} 1 1 0 1 1}

    # F5 the typed way to the symbol of the sheet in front
    quiet ; set s0 [state]
    set rc [catch {xschem symbol_in_new_window} r]
    if {$GUI} { update }
    check "F5 `xschem symbol_in_new_window` IN THE FULL HOUSE ANSWERS 3 (refused and said) ({raised, answer}; the Command window once; no box; everything as it was)" \
        [list [list $rc $r] [said $S_CIW] [llength $::asked] [expr {[state] eq $s0}]] \
        {{0 3} 1 0 1}

    if {!$GUI} {
        puts "skip: F6 F7 the ` + ` of the tab row and the tab menu (they are widgets: no display on this arm)"
    } else {
        # F6 the ` + ` pressed
        quiet ; set s0 [state]
        .tabs.add invoke ; update
        check "F6 THE ` + ` OF THE TAB ROW PRESSED IN THE FULL HOUSE SAYS THE SENTENCE (the Command window once; the status line reads the short form; no box; everything as it was)" \
            [list [said $S_CIW] [sline] [llength $::asked] [expr {[state] eq $s0}]] \
            [list 1 $S_LINE 0 1]
        # F7 the tab menu's `Open` of the other view of the bench
        quiet ; set s0 [state] ; set nt0 [xschem get netlist_type]
        set rc [catch {tab_ctx_cmd .tabs.x0 [list open [file join $scratch tb.sym] schematic]} r]
        update
        check "F7 THE TAB MENU'S `Open` OF THE OTHER VIEW IN THE FULL HOUSE SAYS THE SENTENCE AND LEAVES THE TAB ITS KIND (raised; the Command window once; the short form; the netlist kind of the tab as it was; everything as it was)" \
            [list $rc [said $S_CIW] [expr {[sline] eq $S_LINE}] [expr {[xschem get netlist_type] eq $nt0}] [expr {[state] eq $s0}]] \
            {0 1 1 1 1}
        catch {xschem set netlist_type $nt0}
    }

    # F8 the Descend form's door keeps its own sentence, once (issue 1988)
    xschem select instance [idx x1]
    quiet ; set s0 [state]
    set rc [catch {hi_descend inst=x1 target=new_tab} r]
    if {$GUI} { update }
    check "F8 THE DESCEND FORM'S DOOR SAYS ITS OWN SENTENCE ONCE AND THE EDITOR'S NONE ({raised, answer}; its own; the editor's; everything as it was)" \
        [list [list $rc $r] [said {hi_descend: could not open a new window/tab}] [said $S_CIW] [expr {[state] eq $s0}]] \
        {{0 0} 1 0 1}
    xschem unselect_all

    # H  the full house, and what needs no place: a tab that already shows the sheet asked
    #    for (the door goes there, as before), a selection the command opens nothing for
    set ta [lindex $made 1] ; set tb [lindex $made 2]
    xschem new_schematic switch $ta ; if {$GUI} { update }
    xschem load [file join $scratch blk.sym]
    xschem new_schematic switch $tb ; if {$GUI} { update }
    xschem load [file join $scratch blk.sch]
    xschem unselect_all
    xschem new_schematic switch $w0 ; if {$GUI} { update }
    set asks 0   ;# issue 2075: in a full house `Already open` is not asked (its OK could only be refused): the door goes to the tab
    # H1 the typed command for a sheet the last tab shows
    quiet ; set ::aoq_answer cancel
    set rc [catch {xschem new_schematic create {} $::OTH} r] ; if {$GUI} { update }
    check "H1 `xschem new_schematic create {} <sheet>` IN THE FULL HOUSE, THE SHEET SHOWN BY ANOTHER TAB: THE WAY TO THAT TAB, AND NO BOX (issue 2075) (raised; asked; in front now: the tab that shows it; the refusal told; places as they were)" \
        [list $rc [llength $::asked] [expr {[cur] eq $last}] [said $S_CIW] [expr {[xschem get ntabs] == $full}]] \
        [list 0 $asks 1 0 1]
    # H2 the symbol of the sheet in front, shown by another tab
    xschem new_schematic switch $tb ; if {$GUI} { update }
    xschem unselect_all
    quiet ; set ::aoq_answer cancel
    set rc [catch {xschem symbol_in_new_window} r] ; if {$GUI} { update }
    check "H2 `xschem symbol_in_new_window`, NOTHING SELECTED, THE SYMBOL SHOWN BY ANOTHER TAB: THE WAY TO THAT TAB, AND NO BOX ({raised, answer 1}; asked; in front now: the symbol's tab; the refusal told)" \
        [list [list $rc $r] [llength $::asked] [expr {[cur] eq $ta}] [said $S_CIW]] \
        [list {0 1} $asks 1 0]
    # H3 Alt+E's door pressed in the symbol's tab: it asks for the symbol's schematic, which another tab shows
    xschem new_schematic switch $ta ; if {$GUI} { update }
    xschem unselect_all
    quiet ; set ::aoq_answer cancel
    set rc [catch {by_hand {open_sub_schematic}} r] ; if {$GUI} { update }
    check "H3 `Open selected schematic in new window` PRESSED IN A SYMBOL'S TAB, ITS SCHEMATIC SHOWN BY ANOTHER TAB: THE WAY TO THAT TAB, AND NO BOX ({raised, answer 1}; asked; in front now: the schematic's tab; either refusal told)" \
        [list [list $rc $r] [llength $::asked] [expr {[cur] eq $tb}] [expr {[said $S_OPEN] + [said $S_CIW]}]] \
        [list {0 1} $asks 1 0]
    set ::aoq_answer ok
    # H4 to H6 the typed way with a selection it opens nothing for: answered as before, nothing said
    xschem new_schematic switch $w0 ; if {$GUI} { update }
    xschem unselect_all ; xschem select instance [idx V1]
    quiet ; set s0 [state]
    set rc [catch {xschem schematic_in_new_window} r] ; if {$GUI} { update }
    check "H4 `xschem schematic_in_new_window` WITH A DEVICE THAT IS NO BLOCK SELECTED, IN THE FULL HOUSE: ANSWERS 0 AND SAYS NOTHING, AS BEFORE ({raised, answer}; the refusal told; no box; everything as it was)" \
        [list [list $rc $r] [said $S_CIW] [llength $::asked] [expr {[state] eq $s0}]] {{0 0} 0 0 1}
    xschem select instance [idx x1]
    quiet ; set s0 [state]
    set rc [catch {xschem schematic_in_new_window} r] ; if {$GUI} { update }
    check "H5 THE SAME WITH TWO DEVICES SELECTED: ANSWERS 0 AND SAYS NOTHING, AS BEFORE ({raised, answer}; the refusal told; devices selected; everything as it was)" \
        [list [list $rc $r] [said $S_CIW] [lindex $s0 4] [expr {[state] eq $s0}]] {{0 0} 0 2 1}
    xschem unselect_all ; xschem select instance [idx x1]
    quiet ; set s0 [state]
    set rc [catch {xschem schematic_in_new_window} r] ; if {$GUI} { update }
    check "H6 THE SAME, NOT FORCED, WITH THE BLOCK SELECTED AND ITS SCHEMATIC SHOWN BY A TAB: ANSWERS 1 AND SAYS NOTHING, AS BEFORE ({raised, answer}; the refusal told; everything as it was)" \
        [list [list $rc $r] [said $S_CIW] [expr {[state] eq $s0}]] {{0 1} 0 1}
    xschem unselect_all
    # H7 the reopen flag of File > Open's command: refused, and the tab in front is not made read-only
    wfile [file join $scratch third.sch] "$head\nC {devices/res} 100 0 0 0 {name=R7 value=1k}"
    foreach p {get_lastclosed get_lastopened} {
        if {[llength [info commands ::$p]]} { rename ::$p ::${p}_2000 }
        proc ::$p {} { return [file join $::scratch third.sch] }
    }
    quiet ; set s0 [state] ; set ro0 [xschem get readonly]
    set rc [catch {xschem load_new_window -lastclosed} r] ; if {$GUI} { update }
    set ro1 [xschem get readonly]
    quiet2
    set rc2 [catch {xschem load_new_window -lastopened} r2] ; if {$GUI} { update }
    check "H7 `xschem load_new_window -lastclosed` AND `-lastopened` IN THE FULL HOUSE: THE SENTENCE, AND THE EDITED TAB IN FRONT IS NOT MADE READ-ONLY (raised; the Command window once each; read-only before, after the first, after the second; everything as it was)" \
        [list [list $rc $rc2] [list $::said1 [said $S_CIW]] [list $ro0 $ro1 [xschem get readonly]] [expr {[state] eq $s0}]] \
        {{0 0} {1 1} {0 0 0} 1}
    catch {xschem set readonly 0}
    # H8 the same flags on the command the keys and the File menu's entries run with the setting
    # `open_in_new_window` off (the default): a load that is routed to a new tab
    if {$GUI} {
        set S_RO {Opened Read-Only*}
        quiet ; set s0 [state] ; set ro0 [xschem get readonly]
        set rc [catch {xschem load -gui -lastclosed -readonly} r] ; update
        set ro1 [xschem get readonly] ; set told1 [said $S_RO]
        quiet2
        set rc2 [catch {xschem load -gui -lastopened} r2] ; update
        check "H8 `xschem load -gui -lastclosed -readonly` (File > Open last closed) AND `xschem load -gui -lastopened` (Ctrl-Shift-O) IN THE FULL HOUSE: THE SENTENCE, AND THE EDITED TAB IN FRONT IS NOT MADE READ-ONLY NOR ANNOUNCED AS OPENED READ-ONLY (raised; the Command window once each; read-only before, after the first, after the second; `Opened Read-Only` told; everything as it was)" \
            [list [list $rc $rc2] [list $::said1 [said $S_CIW]] [list $ro0 $ro1 [xschem get readonly]] [list $told1 [said $S_RO]] [expr {[state] eq $s0}]] \
            {{0 0} {1 1} {0 0 0} {0 0} 1}
        catch {xschem set readonly 0}
    } else {
        puts "skip: H8 a load is routed to a new tab only with a display"
    }
    foreach p {get_lastclosed get_lastopened} {
        rename ::$p {}
        if {[llength [info commands ::${p}_2000]]} { rename ::${p}_2000 ::$p }
    }

    # G  one place free: the doors open, and say nothing
    set victim [lindex $made 0]
    xschem new_schematic switch $victim ; if {$GUI} { update }
    catch {xschem set_modify 0}
    catch {xschem new_schematic destroy $victim {}} ; if {$GUI} { update }
    xschem new_schematic switch $w0 ; if {$GUI} { update }
    set free [xschem get ntabs]
    quiet
    set rc [catch {xschem new_schematic create {} {}} r] ; if {$GUI} { update }
    set nw [cur]
    check "G1 WITH ONE PLACE FREE `xschem new_schematic create` OPENS IT AND SAYS NOTHING (raised; refusals told; one place more; another window in front)" \
        [list $rc [expr {[said $S_CIW] + [said $S_OPEN]}] [expr {[xschem get ntabs] == $free + 1}] [expr {$nw ne $w0}]] \
        {0 0 1 1}
    catch {xschem set_modify 0}
    catch {xschem new_schematic destroy $nw {}} ; if {$GUI} { update }
    xschem new_schematic switch $w0 ; if {$GUI} { update }

    xschem select instance [idx x1]
    quiet
    set rc [catch {open_sub_schematic} r] ; if {$GUI} { update }
    set nw [cur]
    check "G2 WITH ONE PLACE FREE `Open selected schematic in new window` OPENS THE BLOCK ({raised, answer}; refusals told; one place more; a new place, one level down, on the block's sheet)" \
        [list [list $rc $r] [expr {[said $S_CIW] + [said $S_OPEN]}] [expr {[xschem get ntabs] == $free + 1}] \
              [list [expr {$nw ne $w0}] [xschem get currsch] [file tail [xschem get schname]]]] \
        {{0 1} 0 1 {1 1 blk.sch}}
    if {$nw ne $w0} {
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $nw {}} ; if {$GUI} { update }
    }
    xschem new_schematic switch $w0 ; if {$GUI} { update }
    xschem unselect_all

    quiet
    set rc [catch {xschem schematic_in_new_window force} r] ; if {$GUI} { update }
    set nw [cur]
    check "G3 WITH ONE PLACE FREE `xschem schematic_in_new_window force` ANSWERS 1 AND OPENS ({raised, answer}; refusals told; one place more)" \
        [list [list $rc $r] [said $S_CIW] [expr {[xschem get ntabs] == $free + 1}]] \
        {{0 1} 0 1}

    # every place made here is closed again; the edits of the fixture are given up
    foreach p [concat [list [cur]] [lreverse $made]] {
        if {$p eq $w0} continue
        if {[catch {xschem new_schematic switch $p}] || [cur] ne $p} continue
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $p {}} ; if {$GUI} { update }
    }
    catch {xschem new_schematic switch $w0} ; if {$GUI} { update }
    xschem set_modify 0
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    if {$GUI} { set ::tabbed_interface $tabs0 ; catch {setup_tabbed_interface} ; update }
    if {$GUI} { check "F9 NOTHING RAISED IN THE BACKGROUND" $::BG {} }
}

xschem set_modify 0
check "Z1 THIS SUITE LEAVES NO AUTOSAVE FILE OF AN UNTITLED SHEET IN ITS STARTUP FOLDER (one that stood there before is not its own)" \
    [expr {$::litter0 || ![file exists [file join [test_startup_dir] untitled~.sch]]}] 1
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: $fail FAILED ($npass ok)" }
puts "RESULT: [expr {$fail == 0 ? {ALL PASS} : "$fail FAIL"}]"
exit [expr {$fail != 0}]
