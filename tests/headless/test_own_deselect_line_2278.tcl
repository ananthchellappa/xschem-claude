# test_own_deselect_line_2278.tcl -- issue 2278: the line of a deselect that xschem made for
# another command is kept in the session log's file and not shown in the Command window
# (doc/claude/issues/2278-*.md; the user's answer on the question issue 1620 left open).
#
# `xschem unselect_all` writes its line whenever it lets something go, whoever called it: the
# way down, the Descend form, Check and Save, a pin's type cycled with nothing selected. Each
# of those lines showed in the Command window, between the lines of what the user did. Now
# xschem's own callers give the command the word `own`, and their line goes to the file alone
# (without the word); every call without the word is shown as before: typed, bound to a key
# or a menu entry, given by `source`, and also called from a proc of the user's own (whether
# a call comes from inside a proc is not asked: that hid a key bound through a proc).
# The file's bytes are the same either way.
#
#   T*  every arm: the callers in the tree, by name (each gives the word `own`, or is the one
#       menu entry whose command is a script at the top level)
#   D*  every arm: the Descend form's `OK` in a busy window goes nowhere, lets nothing go
#       and writes no line
#   M*  the rule itself: with the word and without it, the file and the Command window; the
#       user's own forms (a proc, a key or a menu entry bound to one, `after`, `apply`,
#       `namespace eval`, a sourced file) are shown
#   C*  callers driven through their own procs: the file's lines, and what is shown (nine of
#       the fifteen; the two new-tab doors' file lines are rows of
#       test_new_tab_door_writes_its_line_2171, two more are under T3, two of ASE-L's Find
#       are named by T1 alone)
#   R*  a log that holds such a line, given again in a fresh xschem, ends as the session; a
#       way down of the Descend form that is REFUSED (unsaved edits with the autosave off; the
#       new-tab door with the block's schematic away, idle and in a busy window): the replay
#       ends with the selection the session has; the same for the door beside it,
#       `open_sub_schematic` refused
#
# Rows M, C and R read the session log and the Command window: they run with --logdir
# (run_suites.sh --logdir, and the display lane of the full regression). Seen red on the code
# before the cure: doc/claude/left_1915_batch/receipts/R14-B-fix.md.

set PL_SUITE [file normalize [info script]]
source [file join [file dirname [info script]] press_lines_2249.tcl]
source [file join [file dirname [info script]] scratch.tcl]
set suite_name own_deselect_line_2278
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}
set ::autosave_backup 0
set BLKSCH [file join $scratch blk.sch]

# what the Command window is told: every line handed to ciw_echo is noted and handed on
set ::shown {}
if {[info procs ciw_echo] ne {}} {
    rename ciw_echo ciw_echo_2278
    proc ciw_echo {line {tag {}}} { lappend ::shown $line ; catch {ciw_echo_2278 $line $tag} ; return }
}
proc shown_count {line} { llength [lsearch -all -exact $::shown $line] }
# with R1 selected: carry a script out at the top level; answer {the lines the file gained,
# how often `xschem unselect_all` was shown, what is selected after}
proc door {script {line {xschem unselect_all}}} {
    xschem unselect_all ; xschem select instance [pl_idx R1] ; update idletasks
    xschem log_action {# end of the steps}
    set n0 [logsize] ; set ::shown {}
    set rc [catch {uplevel #0 $script} err]
    update idletasks
    set sel [pl_sel]
    xschem log_action {# end of the steps}
    list [loggained $n0] [shown_count $line] $sel $rc
}

# the names of the devices selected, of a state; how many lines of a list match a pattern
proc seldevs_2278 {st} { set o {} ; foreach x [dict get $st sel] { if {[lindex $x 0] eq {inst}} { lappend o [lindex $x 1] } } ; lsort $o }
proc lines_2278 {lines pat} { set n 0 ; foreach l $lines { if {[string match $pat $l]} { incr n } } ; return $n }
# the Descend form's door to a new tab or window with the block's schematic file away (the way
# down is sure to be refused), in an idle or a busy window; ::nw_res: {raised, the answer, how
# many windows and tabs were added}
proc nw_refused_2278 {dest busy} {
    set f $::BLKSCH
    set n0 [llength [xschem windows]]
    file rename -force $f $f.away
    set m {} ; if {$busy} { set m [xschem wait_mark] }
    set rc [catch {hi_descend_newwin x1 [list schematic schematic $f] $dest 1 edit} res]
    if {$busy} { catch {xschem wait_unmark $m} }
    file rename -force $f.away $f
    update idletasks
    set ::nw_res [list $rc $res [expr {[llength [xschem windows]] - $n0}]]
}

# a script carried out with the block's schematic file away (its way down is sure to be refused)
proc away_2278 {script} {
    set f $::BLKSCH
    file rename -force $f $f.away
    set rc [catch {uplevel #0 $script} res]
    file rename -force $f.away $f
    update idletasks
    set ::away_res [list $rc [string range $res 0 60]]
}

# ── every arm: the callers ───────────────────────────────────────────────────────────
group T {
    set procs {
        traversal_body descend_hierarchy reroute_net open_sub_schematic hi_descend_current
        hi_descend_newwin addpin::cycle_type chksave::show slickprop::restore_selection
        op_annot::_descend_to op_annot::save_cards ase::hier_redescend ase::ui::var_find_walk
        ase::ui::var_find_goto wviewer::hier_stay
    }
    # the helpers the Cadence key set sources from utils/ and the two helper files of the
    # process kits: shipped with xschem, so their deselect is one xschem made too
    set helpers {
        select_same_cell cadence::descend_instnames find_helper::apply_selection aphl::try_apply
        toggle_pins_netlabels sky130_sch_expand sg13g2_sch_expand
    }
    # one proc calls the command both ways: where its press only lets the selection go the
    # line is the user's own (shown), where it takes what is under the pointer it is xschem's
    set both {addpin::cycle_type}
    set calls 0 ; set missing {}
    foreach p $procs {
        if {[info procs ::$p] eq {}} { catch {auto_load ::$p} }
        # the proc's body without its comment lines (a comment may name the command)
        set body {} ; catch { foreach l [split [info body ::$p] \n] { if {![regexp {^\s*#} $l]} { append body $l \n } } }
        set with [regexp -all {xschem unselect_all own(\s|\}|$)} $body]
        set without [regexp -all {xschem unselect_all(?! own)} $body]
        set want [expr {[lsearch -exact $both $p] >= 0 ? 1 : 0}]
        if {[info procs ::$p] eq {} || $with < 1 || $without != $want} { lappend missing $p } else { incr calls }
    }
    check "B2278-T1 the callers of `xschem unselect_all` in `src/`, by name: each is a proc whose body calls the command WITH THE WORD `own` (so its line is one xschem made for another command: the file alone) and never without it; ONE of them, `addpin::cycle_type`, also calls it once without the word, where its press only lets the selection go (the user's own press: shown); fifteen procs, none missing" \
        [list $calls $missing] {15 {}}
    # every Tcl file the tree ships and sources: src/, utils/ and the helper files of the kits
    set files {}
    foreach f [lsort [glob -directory [file join $repo src] *.tcl]] { if {[file tail $f] ne {startup_quiz_bank.tcl}} { lappend files $f } }
    foreach f [lsort [glob -nocomplain -directory [file join $repo utils] *.tcl]] { lappend files $f }
    foreach f {sky130A/sky130_procs.tcl ihp-sg13g2/sg13g2_procs.tcl} { if {[file exists [file join $repo $f]]} { lappend files [file join $repo $f] } }
    set others {} ; set stray {} ; set plain {} ; set worded {}
    foreach f $files {
        set fd [open $f] ; set txt [read $fd] ; close $fd
        set cur {}
        foreach l [split $txt \n] {
            if {[regexp {^\s*proc\s+(\S+)} $l -> nm]} { set cur [string trimleft $nm :] }
            if {[regexp {^\s*#} $l]} continue
            if {![regexp {(^|[\s\{;\[])xschem unselect_all(\s|$|\})} $l]} continue
            set known [expr {[lsearch -exact $procs $cur] >= 0 || [lsearch -exact $helpers $cur] >= 0}]
            set word [regexp {xschem unselect_all( \S+)? own} $l]
            if {!$known} { lappend others "[file tail $f]:$cur" ; if {$word} { lappend stray "[file tail $f]:$cur" } }
            if {$word} { if {[lsearch -exact $worded $cur] < 0} { lappend worded $cur } } else { lappend plain $cur }
        }
    }
    check "B2278-T2 a call of the command anywhere else in the Tcl the tree ships and sources (`src/`, `utils/`, the helper files of the two process kits): one, the command of the menu entry Highlight > `Compare schematics` (a script at the top level inside build_widgets: shown as before, the issue's Limits); a new caller that is no known proc shows here" \
        $others {xschem.tcl:build_widgets}
    check "B2278-T2b the word `own` is given by the fifteen procs and the seven helpers alone: no other line of those files calls the command with it" $stray {}
    set lack {} ; foreach h $helpers { if {[lsearch -exact $worded $h] < 0 || [lsearch -exact $plain $h] >= 0} { lappend lack $h } }
    check "B2278-T2c THE HELPERS OUTSIDE `src/` (the Cadence key set's `select_same_cell`, `cadence::descend_instnames`, `find_helper::apply_selection`, `aphl::try_apply`, `toggle_pins_netlabels`, and the kits' `sky130_sch_expand`, `sg13g2_sch_expand`): each calls the command with the word and never without it; the calls without the word in all those files are two, the menu entry's and the one of `addpin::cycle_type`" \
        [list $lack [lsort $plain]] {{} {addpin::cycle_type build_widgets}}
}

group T3 {
    set got {}
    foreach p {op_annot::save_cards ase::hier_redescend} {
        lappend got [regexp {log_action -suppress push.*xschem unselect_all} [info body ::$p]]
    }
    check "B2278-T3 two of the fifteen call the command inside a scope that keeps every line out of the log (`xschem log_action -suppress push` stands before the call in the proc's own body): `op_annot::save_cards` and `ase::hier_redescend` write no line at all, before this issue and after it" $got {1 1}
}

# ── every arm: the Descend form's OK in a busy window ────────────────────────────────
group D {
    begin $PL_USER
    xschem unselect_all ; xschem select instance [pl_idx R1] ; xschem select instance [pl_idx x1]
    set before [pl_sel]
    set n0 [logsize]
    set mark [xschem wait_mark]
    set r1 [hi_descend_current x1 [list schematic schematic $BLKSCH] 1 edit]
    set mid [pl_sel]
    set r2 [hi_descend_current x1 [list schematic schematic $BLKSCH] 1 edit]
    xschem wait_unmark $mark
    set after [pl_sel]
    set gained [expr {$n0 < 0 ? {} : [loggained $n0]}]
    check "B2278-D1 THE DESCEND FORM'S `OK` IN A BUSY WINDOW (another command waits there), PRESSED TWICE with R1 and x1 selected: the way down is not entered (0, still on the bench), R1 and x1 stay selected at each press, and the log holds no `xschem unselect_all`" \
        [list [list $r1 $r2] [at] $before $mid $after [lsearch -exact $gained {xschem unselect_all}]] \
        [list {0 0} {0 tb.sch} {{inst R1} {inst x1}} {{inst R1} {inst x1}} {{inst R1} {inst x1}} -1]
    begin $PL_USER
    xschem unselect_all ; xschem select instance [pl_idx R1] ; xschem select instance [pl_idx x1]
    set r [hi_descend_current x1 [list schematic schematic $BLKSCH] 1 edit]
    check "B2278-D2 a control: in a window that is not busy the same `OK` goes down into x1 (the selection was let go for it, as before)" \
        [list $r [at]] {1 {1 blk.sch}}
    fresh
}

if {[logfile] eq {} || !$GUI} {
    puts "skip: B2278-M B2278-C B2278-R rows -- they read the session log and the Command window: they run with --logdir and on the display lane of the full regression"
} else {
    group M {
        begin $PL_USER
        proc own_2278 {args} { xschem unselect_all {*}$args }
        set a [door {xschem unselect_all}]
        set b [door {own_2278}]
        set c [door {xschem unselect_all own}]
        check "B2278-M1 R1 selected, `xschem unselect_all` given at the top level: the file gains the line and the Command window shows it (as before). The same command called from inside a proc of the user's own: the same line, and SHOWN, as before the issue. With the word `own`, which xschem's own callers give: the file gains the SAME line, without the word, and the Command window is not told; R1 is let go all three times" \
            [list $a $b $c] {{{{xschem unselect_all}} 1 {} 0} {{{xschem unselect_all}} 1 {} 0} {{{xschem unselect_all}} 0 {} 0}}
        set a [door {xschem unselect_all 0} {xschem unselect_all 0}]
        set b [door {own_2278 0} {xschem unselect_all 0}]
        set c [door {xschem unselect_all 0 own} {xschem unselect_all 0}]
        set d [door {xschem unselect_all own 0} {xschem unselect_all 0}]
        xschem redraw
        check "B2278-M2 the same with the command's argument (`xschem unselect_all 0`): the file's line carries it every time; shown at the top level and from a proc of the user's; with the word `own` behind the argument or in front of it the file's line is the same (`xschem unselect_all 0`) and it is not shown" \
            [list $a $b $c $d] {{{{xschem unselect_all 0}} 1 {} 0} {{{xschem unselect_all 0}} 1 {} 0} {{{xschem unselect_all 0}} 0 {} 0} {{{xschem unselect_all 0}} 0 {} 0}}
        xschem unselect_all
        xschem log_action {# end of the steps} ; set n0 [logsize] ; set ::shown {}
        uplevel #0 {xschem unselect_all} ; own_2278 ; xschem unselect_all own
        xschem log_action {# end of the steps}
        check "B2278-M3 a control: with nothing selected the command writes no line and shows none, from the top level, from a proc and with the word `own`" \
            [list [loggained $n0] [shown_count {xschem unselect_all}]] {{} 0}
        # THE USER'S OWN FORMS: each is shown, as before the issue
        proc own_2278b {} { own_2278 }
        namespace eval ns2278 { proc desel {} { xschem unselect_all } }
        set forms [list \
            {a proc that calls a proc}        {own_2278b} \
            {a proc of a namespace}           {ns2278::desel} \
            {namespace eval}                  {namespace eval :: {xschem unselect_all}} \
            {apply}                           {apply {{} {xschem unselect_all}}} \
            {after, a proc}                   {after 0 own_2278 ; update} \
            {a file that defines a proc and calls it, given by source} \
                {set sf [file join $::scratch src_2278.tcl] ; set fd [open $sf w] ; puts $fd "proc sf_2278 {} { xschem unselect_all }\nsf_2278" ; close $fd ; source $sf ; file delete $sf} \
            {a key bound to a proc}           {bind .drw <Key-F9> {own_2278} ; focus -force .drw ; update ; event generate .drw <Key-F9> ; update ; bind .drw <Key-F9> {}} \
            {a menu entry that calls a proc}  {menu .m2278 -tearoff 0 ; .m2278 add command -label x -command own_2278 ; .m2278 invoke 0 ; destroy .m2278} \
            {by_hand, a proc}                 {by_hand own_2278}]
        set got {} ; set want {}
        foreach {what script} $forms { lappend got [list $what [door $script]] ; lappend want [list $what {{{xschem unselect_all}} 1 {} 0}] }
        check "B2278-M7 THE USER'S OWN FORMS, each with R1 selected: a proc that calls a proc, a proc of a namespace, `namespace eval`, `apply`, an `after` script that calls a proc, a sourced file that defines a proc and calls it, a KEY bound to a proc, a MENU entry that calls a proc, `by_hand` with a proc: every one writes the file's line and is SHOWN once in the Command window, as on the code before the issue (the first build wrote them to the file alone)" \
            $got $want
        xschem unselect_all ; xschem select instance [pl_idx R1]
        xschem log_action {# end of the steps} ; set n0 [logsize] ; set ::shown {}
        after 0 {xschem unselect_all} ; update
        xschem log_action {# end of the steps}
        check "B2278-M4 the command run by the event loop as a script of its own (a key or a menu entry bound to it): the file's line, and shown as before" \
            [list [loggained $n0] [shown_count {xschem unselect_all}] [pl_sel]] {{{xschem unselect_all}} 1 {}}
        if {[winfo exists .ciw.c.e]} {
            xschem unselect_all ; xschem select instance [pl_idx R1]
            xschem log_action {# end of the steps} ; set n0 [logsize] ; set ::shown {}
            .ciw.c.e delete 1.0 end ; .ciw.c.e insert 1.0 {xschem unselect_all}
            ciw_exec ; update idletasks
            xschem log_action {# end of the steps}
            check "B2278-M5 the command typed in the Command window: one line in the file, and the pane shows the typed line once, as typed (`> xschem unselect_all`), and no second line for it (as before)" \
                [list [loggained $n0] [shown_count {> xschem unselect_all}] [shown_count {xschem unselect_all}] [pl_sel]] {{{xschem unselect_all}} 1 0 {}}
        } else {
            puts "skip: B2278-M5 -- no Command window here"
        }
        # Tools > `Execute TCL command`: the line put into its text, then its button's own command
        xschem unselect_all ; xschem select instance [pl_idx R1]
        xschem log_action {# end of the steps} ; set n0 [logsize] ; set ::shown {}
        if {[catch {tclcmd} r] || ![winfo exists .tclcmd.t.t]} {
            puts "skip: B2278-M6 -- the window of Tools > `Execute TCL command` did not come up here"
        } else {
            .tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 {xschem unselect_all}
            set rc [catch {tclcmd_ok_button} r]
            catch {destroy .tclcmd} ; update idletasks
            xschem log_action {# end of the steps}
            check "B2278-M6 the command given in Tools > `Execute TCL command` (the user's own typed command): one line in the file, shown in the Command window once, as before; R1 is let go" \
                [list $rc [loggained $n0] [shown_count {xschem unselect_all}] [pl_sel]] {0 {{xschem unselect_all}} 1 {}}
        }
    }

    group C {
        begin $PL_USER
        set a [door {descend_hierarchy x1.R1}]
        set where [at]
        while {[xschem get currsch] > 0} { xschem set_modify 0 ; xschem go_back 0 }
        check "B2278-C1 descend_hierarchy (the way to a path): R1 selected on the bench, `descend_hierarchy x1.R1`: the file gains `xschem unselect_all` first, the Command window does not show it, and the walk goes down into x1" \
            [list [lindex $a 0 0] [lindex $a 1] $where] {{xschem unselect_all} 0 {1 blk.sch}}
        begin $PL_USER
        set a [door {chksave::show [dict create inst [list V1]]}]
        check "B2278-C2 Check and Save's `show` (select what a finding points at): R1 selected, shown V1: the file gains `xschem unselect_all` and behind it the line that selects V1 by its number (issue 2311), the Command window does not show the deselect, V1 is selected" \
            [list [lindex $a 0] [lindex $a 1] [lindex $a 2]] [list [list {xschem unselect_all} "xschem select instance [pl_idx V1]"] 0 {{inst V1}}]
        begin $PL_USER
        pl_hover 270 80
        set a [door {addpin::cycle_type}]
        check "B2278-C3 a pin's type cycled with no pin selected and the pointer on the EMPTY sheet (addpin::cycle_type): letting R1 go is the press's only effect, the user's own press: the file gains `xschem unselect_all` and the Command window SHOWS it once, as before this issue" \
            [list [lindex $a 0] [lindex $a 1] [lindex $a 2]] {{{xschem unselect_all}} 1 {}}
        begin $PL_USER
        set a [door {pl_hover 275 70 4 ; lassign [pl_scr 275 70] sx sy ; xschem callback .drw 4 $sx $sy 0 2 0 4 ; xschem callback .drw 5 $sx $sy 0 2 0 [expr {4 | 512}] ; update idletasks}]
        check "B2278-C3b THE PRESS ITSELF: R1 selected, Ctrl + middle button over nothing: R1 is let go, the file gains `xschem unselect_all` alone, and the Command window shows it once" \
            [list [lindex $a 0] [lindex $a 1] [lindex $a 2]] {{{xschem unselect_all}} 1 {}}
        begin $PL_USER
        set a [door {pl_hover 0 0 4 ; lassign [pl_scr 0 0] sx sy ; xschem callback .drw 4 $sx $sy 0 2 0 4 ; xschem callback .drw 5 $sx $sy 0 2 0 [expr {4 | 512}] ; update idletasks}]
        check "B2278-C3c a control, the same press over V1 (the press takes what is under the pointer): the file gains `xschem unselect_all` and the click's own line, the Command window does not show the first (it is one xschem made for the press) and shows the click's line, V1 is selected" \
            [list [lindex $a 0 0] [string match {xschem select_at *} [lindex $a 0 1]] [lindex $a 1] [llength [lsearch -all -glob $::shown {xschem select_at *}]] [lindex $a 2]] {{xschem unselect_all} 1 0 1 {{inst V1}}}
        begin $PL_USER
        xschem instance ipin.sym 280 150 0 0 {name=p9 lab=P9}
        set a [door {pl_hover 270 150 4 ; lassign [pl_scr 270 150] sx sy ; xschem callback .drw 4 $sx $sy 0 2 0 4 ; xschem callback .drw 5 $sx $sy 0 2 0 [expr {4 | 512}] ; update idletasks}]
        set cell {} ; catch { set cell [file tail [xschem getprop instance p9 cell::name]] }
        if {$cell eq {} || $cell eq {ipin.sym}} { puts "FAIL-why: B2278-C3d cell {$cell} lines {[lindex $a 0]} sel {[lindex $a 2]} at the pointer {[xschem object_at 270 150]}" }
        check "B2278-C3d where the press does cycle a pin's type (R1 selected, the pointer on an input pin placed for the row): the pin is taken and its type cycled, the file gains `xschem unselect_all` first, and the Command window does not show it: nothing changed there" \
            [list [lindex $a 0 0] [lindex $a 1] [expr {$cell ne {} && $cell ne {ipin.sym}}] [lsearch -exact [lindex $a 2] {inst R1}]] {{xschem unselect_all} 0 1 -1}
        fresh
        begin $PL_USER
        set a [door "xschem select instance \[pl_idx x1\] ; hi_descend_current x1 \[list schematic schematic {$BLKSCH}\] 1 edit"]
        set where [at]
        check "B2278-C4 the Descend form's `OK` (hi_descend_current) with R1 and x1 selected: the file gains `xschem unselect_all` and the way down's own line, the Command window does not show the first, and the way down is made" \
            [list [lindex $a 0 0] [string match {xschem descend*} [lindex $a 0 end]] [lindex $a 1] $where] {{xschem unselect_all} 1 0 {1 blk.sch}}
        fresh
        # five more callers, each through its own proc: the file's lines are what they were,
        # and the Command window is not told
        begin $PL_USER
        set a [door {traversal 0 0}]
        catch {destroy .trav} ; update
        set where [at]
        check "B2278-C6 the hierarchy walk's window (traversal, which runs traversal_body): R1 selected: the file's first line is `xschem unselect_all`, the Command window does not show it, R1 is let go and the window is back on the bench" \
            [list [lindex $a 0 0] [lindex $a 1] [lsearch -exact [lindex $a 2] {inst R1}] $where] {{xschem unselect_all} 0 -1 {0 tb.sch}}
        begin $PL_USER
        down x1
        set a [door {reroute_net no_such_net_2278 nn}]
        set where [at]
        while {[xschem get currsch] > 0} { xschem set_modify 0 ; xschem go_back 0 }
        check "B2278-C7 reroute_net one level down, asked for a net that is on no sheet (R1 of the block selected): MEASURED, its walk goes up to the bench first (the file gains `xschem go_back`), which lets the selection go, so the proc's own `xschem unselect_all` meets nothing selected and writes nothing; none is shown (the same from the bench with a name that has a path: the walk's `xschem descend -inst x1` and `xschem go_back`, no other line)" \
            [list [lindex $a 0] [lindex $a 1] [lindex $a 2] $where] {{{xschem go_back}} 0 {} {0 tb.sch}}
        begin $PL_USER
        xschem unselect_all ; xschem select instance [pl_idx V1]
        set v1id [slickprop::selected_inst_ids]
        set a [door [list slickprop::restore_selection $v1id]]
        check "B2278-C8 the property form puts a selection back (slickprop::restore_selection, R1 selected, V1 to be put back): the file gains `xschem unselect_all` and `xschem select instance V1`, the Command window does not show the first, and V1 is selected" \
            [list [lindex $a 0] [lindex $a 1] [lindex $a 2]] {{{xschem unselect_all} {xschem select instance V1}} 0 {{inst V1}}}
        begin $PL_USER
        set a [door "op_annot::_descend_to \[pl_idx x1\] 1 {}"]
        set where [at]
        while {[xschem get currsch] > 0} { xschem set_modify 0 ; xschem go_back 0 }
        check "B2278-C9 the operating-point walk's way down (op_annot::_descend_to, R1 selected): the file's first line is `xschem unselect_all`, the Command window does not show it, and the walk is one level down in x1" \
            [list [lindex $a 0 0] [lindex $a 1] $where] {{xschem unselect_all} 0 {1 blk.sch}}
        begin $PL_USER
        set a [door "wviewer::hier_stay x1 \[list \[list \[pl_idx x1\] x1\]\]"]
        check "B2278-C10 the waveform viewer's walk ending on a device (wviewer::hier_stay, R1 selected, x1 to be taken): the file gains `xschem unselect_all`, the Command window does not show it, and x1 alone is selected" \
            [list [lindex $a 0 0] [lindex $a 1] [lindex $a 2]] {{xschem unselect_all} 0 {{inst x1}}}
        fresh
        begin $PL_USER
        set m {}
        foreach w {.menubar.hilight .menubar.hilight.menu} { if {[winfo exists $w]} { set m $w } }
        set idx -1
        if {$m ne {}} { catch {set idx [$m index {Compare schematics}]} }
        if {$idx < 0} {
            puts "skip: B2278-C5 -- the menu entry Highlight > `Compare schematics` was not found here"
        } else {
            set was $::compare_sch
            set a [door [list $m invoke $idx]]
            set ::compare_sch $was ; xschem redraw
            # The entry is a ticked one of the window's menu bar: since issue 2327 the pick's
            # wrapper also writes what the tick holds after the pick (`set ::compare_sch <value>`).
            # The deselect's line is written by the command itself, during the pick, so it comes
            # first; the setting's line is read and written once the pick has ended.
            check "B2278-C5 the menu entry Highlight > `Compare schematics` (its command is a script at the top level): R1 is let go, the file gains `xschem unselect_all` and the Command window shows it, as before (the issue's Limits); behind it the file gains the line of the entry's tick with the value a pick gives it, the other one than before (issue 2327), and no third line" \
                [list [lindex $a 0] [lindex $a 1] [lindex $a 2]] [list [list {xschem unselect_all} [list set ::compare_sch [expr {$was ? 0 : 1}]]] 1 {}]
        }
    }

    group R {
        set r [session $PL_USER "pl_click 200 0 ; xschem select instance \[pl_idx x1\] ; hi_descend_current x1 \[list schematic schematic {$BLKSCH}\] 1 edit ; xschem zoom_full" \
                   [list {pl_click 100 0 ; pl_hover 180 0 ; pl_key 65535}]]
        lassign [parts $r] lines sess further
        check "B2278-R1 R1 clicked, x1 taken beside it, the Descend form's `OK`: the log holds `xschem unselect_all` before the way down's line; given again in this xschem and in a fresh one the replay ends one level down as the session, and a click on the block's R1 and the Delete key delete it in both" \
            [list [same $r] [expr {[lsearch -exact $lines {xschem unselect_all}] >= 0}] [pl_names $sess] [pl_names [lindex $further 0]]] \
            {1 1 {R1 p1 p2} {p1 p2}}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        # A WAY DOWN OF THE DESCEND FORM THAT IS REFUSED
        set DEL {pl_hover 275 70 ; pl_key 65535}
        set r [session $PL_USER "pl_click 200 0 ; pl_click 500 0 1 ; xschem set_modify 1 ; set ::r2_res \[hi_descend_current x1 \[list schematic schematic {$BLKSCH}\] 1 edit\] ; set ::r2_at \[at\]" [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2278-R2 R1 and x1 clicked, the sheet with unsaved edits and the autosave off, the Descend form's `OK` (current window): the way down is refused (0, still on the bench) and the block alone is selected after it, as before; the log now says so (`xschem unselect_all`, `xschem select instance {x1}` behind the form's own `xschem unselect_all`), so the replays end with x1 selected as the session (they ended with nothing selected), and the Delete key deletes x1 in both" \
            [list $::r2_res $::r2_at [same $r] [seldevs_2278 $sess] [lrange $lines end-1 end] [expr {[lsearch [pl_names [lindex $further 0]] x1] < 0}] [expr {[lsearch [pl_names [lindex $further 0]] R1] >= 0}]] \
            {0 {0 tb.sch} 1 x1 {{xschem unselect_all} {xschem select instance {x1}}} 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_click 200 0 ; pl_click 500 0 1 ; nw_refused_2278 tab 0} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2278-R3 the NEW TAB door of the Descend form with the block's schematic file away (the way down is sure to be refused), R1 and x1 selected, the window idle: no tab stays, the block alone is selected after the refusal (as before), and the log says so behind the door's `# declined:` line; the replays end with x1 selected as the session, and the Delete key deletes x1 in both" \
            [list $::nw_res [same $r] [seldevs_2278 $sess] [lrange $lines end-1 end] [expr {[lsearch [pl_names [lindex $further 0]] x1] < 0}]] \
            {{0 0 0} 1 x1 {{xschem unselect_all} {xschem select instance {x1}}} 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set got {}
        foreach dest {tab window} {
            set r [session $PL_USER "pl_click 200 0 ; pl_click 500 0 1 ; nw_refused_2278 $dest 1"]
            lassign [parts $r] lines sess
            lappend got [list $dest $::nw_res [same $r] [seldevs_2278 $sess] [lines_2278 $lines {xschem unselect_all}] [lines_2278 $lines {# declined*}]]
            if {![same $r]} { puts "FAIL-why: $dest: [why $r]" }
        }
        check "B2278-R4 the same door (new tab, new window) in a BUSY window (another command waits there): the busy sentence is the whole answer; no tab or window is made, R1 and x1 stay selected, the log gains no `xschem unselect_all` and no `# declined:` line, and the replays end as the session" \
            $got {{tab {0 0 0} 1 {R1 x1} 0 0} {window {0 0 0} 1 {R1 x1} 0 0}}

        # THE DOOR BESIDE THE DESCEND FORM: `open_sub_schematic` (Open in new tab / window)
        set r [session $PL_USER {pl_click 500 0 ; away_2278 {open_sub_schematic}} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2278-R5 `open_sub_schematic` (Open in new tab / window) with the block's schematic file away, x1 clicked: the door is refused, x1 is selected after it (as before), and the log says so behind the door's `# declined:` line (`xschem unselect_all`, `xschem select instance {x1}`); the replays end with x1 selected as the session (they ended with nothing selected), and the Delete key deletes x1 in both" \
            [list [same $r] [seldevs_2278 $sess] [lines_2278 $lines {# declined: open_sub_schematic*}] [lrange $lines end-1 end] [expr {[lsearch [pl_names [lindex $further 0]] x1] < 0}]] \
            {1 x1 1 {{xschem unselect_all} {xschem select instance {x1}}} 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $PL_USER {pl_click 200 0 ; pl_click 500 0 1 ; away_2278 {open_sub_schematic}} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2278-R6 the same door with R1 and x1 selected (R1 first): the door is refused for R1, R1 alone is selected after it (as before), and the log's last two lines say so; the replays end with R1 selected as the session, and the Delete key deletes R1 in both and x1 in neither" \
            [list [same $r] [seldevs_2278 $sess] [lrange $lines end-1 end] [expr {[lsearch [pl_names [lindex $further 0]] R1] < 0}] [expr {[lsearch [pl_names [lindex $further 0]] x1] >= 0}]] \
            {1 R1 {{xschem unselect_all} {xschem select instance {R1}}} 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
    }

    # THE HELPERS OUTSIDE `src/`: the files the Cadence key set sources from utils/. Last in
    # the suite: sourcing them is the user's start, and no row after this one is touched by it
    group U {
        set uerr {}
        foreach f {lib_mgr_helpers cadence_nav apply_hilight select_same_cell toggle_pins_netlabels find_helper} {
            if {[catch {uplevel #0 [list source [file join $repo utils $f.tcl]]} e]} { lappend uerr $f }
        }
        begin $PL_USER
        set a [door {select_same_cell}]
        set n0 [logsize] ; xschem log_action -selection ; set pair [llength [loggained $n0]]
        check "B2278-U1 `select_same_cell` (Ctrl-Alt-h of the Cadence key set, utils/select_same_cell.tcl) with R1 selected: every device of R1's cell on the sheet is selected, the file gains `xschem unselect_all` and the Command window does not show it. Behind it the file holds one `xschem select instance <n>` for each device the key took (issue 2311; before it the proc's own selects had no line), and the Command window shows none of them. MEASURED beside it: the pair that says what is selected after a refusal (`xschem log_action -selection`) writes nothing where more than one device is selected" \
            [list $uerr [lindex $a 0 0] [lsort -unique [lrange [lindex $a 0] 1 end]] [lindex $a 1] [llength [lsearch -all -glob $::shown {xschem select instance*}]] [expr {[llength [lindex $a 2]] > 1}] [expr {[lsearch -exact [lindex $a 2] {inst R1}] >= 0}] $pair] \
            [list {} {xschem unselect_all} [lsort [list "xschem select instance [pl_idx R1]" "xschem select instance [pl_idx RD]"]] 0 0 1 1 0]
        begin $PL_USER
        set a [door {cadence::descend_instnames {x1}}]
        set where [at]
        while {[xschem get currsch] > 0} { xschem set_modify 0 ; xschem go_back 0 }
        check "B2278-U2 `cadence::descend_instnames` (Alt-X and Ctrl-Alt-D of the Cadence key set, utils/cadence_nav.tcl) with R1 selected, down to x1: the file gains `xschem unselect_all` and the way down's line, the Command window does not show the first and shows the second, as its twin `descend_hierarchy` does" \
            [list [lindex $a 0 0] [string match {xschem descend*} [lindex $a 0 end]] [lindex $a 1] [llength [lsearch -all -glob $::shown {xschem descend*}]] $where] {{xschem unselect_all} 1 0 1 {1 blk.sch}}
        begin $PL_USER
        set a [door {set ::find_helper::count 0 ; set ::find_helper::add 0 ; set ::find_helper::sub 0 ; find_helper::apply_selection [list [pl_idx V1]]}]
        check "B2278-U3 the Find form's selection (find_helper::apply_selection, utils/find_helper.tcl) with R1 selected, V1 found: the file gains `xschem unselect_all` and behind it the line that selects V1 (issue 2311), the Command window shows neither, and V1 alone is selected" \
            [list [lindex $a 0] [lindex $a 1] [llength [lsearch -all -glob $::shown {xschem select instance*}]] [lindex $a 2]] \
            [list [list {xschem unselect_all} "xschem select instance [pl_idx V1]"] 0 0 {{inst V1}}]
        fresh
    }
}

uplevel #0 $PL_USER
finish
