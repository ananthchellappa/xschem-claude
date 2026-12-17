# test_same_cell_key_selects_2311.tcl -- issue 2311 (doc/claude/issues/2311-*.md): the key
# Ctrl-Alt-h of the Cadence key set (`select_same_cell`, utils/select_same_cell.tcl) selects
# every device of the same cell, and the session log now says which.
#
# The helper wrote its deselect into the log and none of its selects, so the log given again
# ended with nothing selected where the session had every device of the cell, and the next
# key acted on them in the session alone. It writes one `xschem select instance <n>` for each
# device it takes now, into the log's file alone.
#
#   N2311-K*  every arm: what the key selects (the session's own end, as before)
#   N2311-L*  the lines and the log given again, in this xschem on the bench as saved and in
#             a FRESH xschem (another process), with one key further on in both (the Delete
#             key, `u`, the redo): a resistor clicked, the source clicked, a label selected;
#             what the Command window is shown
#   N2311-N*  what writes no line: nothing selected and no Library Manager; devices of
#             several cells selected (the key selects nothing then)
#
# The key itself is not pressed: its binding runs the proc `select_same_cell`, and the rows
# call that proc. Rows L and N read the session log: they run with --logdir (run_suites.sh
# --logdir, and the display lane of the full regression). Seen red on the helper before the
# cure: doc/claude/left_1915_batch/receipts/R15-N-fix.md.

set PL_SUITE [file normalize [info script]]
source [file join [file dirname [info script]] press_lines_2249.tcl]
source [file join [file dirname [info script]] scratch.tcl]
set suite_name same_cell_key_selects_2311
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# The window's own size, before the first sheet: the clicks below are worked out from the zoom
# that zoom_full gives, and a test home that other suites used hands on the last window's size.
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}
set ::autosave_backup 0

# the helpers the Cadence key set sources from utils/, as src/cadence_style_rc does; the
# helper of the key as it was before the cure, for a run that shows the rows red (the receipt)
set uerr {}
foreach f {lib_mgr_helpers cadence_nav select_same_cell find_helper} {
    set p [file join $repo utils $f.tcl]
    if {$f eq {select_same_cell} && [info exists ::env(S2311_HELPER)] && [file exists $::env(S2311_HELPER)]} {
        set p $::env(S2311_HELPER)
        puts "note: S2311_HELPER is set: the helper of the key under test is $p, NOT the tree's utils/select_same_cell.tcl"
    }
    if {[catch {uplevel #0 [list source $p]} e]} { lappend uerr $f }
}

# the names of the devices selected, of a state
proc seldevs {st} { set o {} ; foreach s [dict get $st sel] { if {[lindex $s 0] eq {inst}} { lappend o [lindex $s 1] } } ; lsort $o }
proc gone {st nm} { expr {[lsearch [pl_names $st] $nm] < 0} }
proc lines_of {lines pat} { set n 0 ; foreach l $lines { if {[string match $pat $l]} { incr n } } ; return $n }
# does a device stand at this place, in a state; the bench's file written as given
proc stands {st x y} { foreach d [dict get $st devs] { if {[lrange [lindex $d 1] 0 1] eq [list $x $y]} { return 1 } } ; return 0 }
proc bench_put {text} { set f [open $::TB w] ; fconfigure $f -translation binary ; puts -nonewline $f $text ; close $f ; set ::TB0 [rbin $::TB] }
# the lines that take single devices, as the helper writes them for these names
proc sel_lines {names} { set o {} ; foreach nm $names { lappend o "xschem select instance [pl_idx $nm]" } ; lsort $o }
set DEL {pl_hover 275 70 ; pl_key 65535}
set LABS {l1 l10 l2 l3 l4 l9 la1 lb1}                 ;# the bench's net labels, one cell

# what the Command window is told: every line handed to ciw_echo is noted and handed on
set ::shown {} ; set ::shown_steps {}
if {[info procs ciw_echo] ne {}} {
    rename ciw_echo ciw_echo_2311
    proc ciw_echo {line {tag {}}} { lappend ::shown $line ; catch {ciw_echo_2311 $line $tag} ; return }
}
proc told {steps} { set ::shown {} ; uplevel #0 $steps ; update idletasks ; set ::shown_steps $::shown }
proc shown_of {pat} { set n 0 ; foreach l $::shown_steps { if {[string match $pat $l]} { incr n } } ; return $n }

# ── every arm: what the key selects ─────────────────────────────────────────────────────
group K {
    begin $PL_USER
    xschem unselect_all ; xschem select instance [pl_idx R1]
    set rc [catch {select_same_cell} err]
    set a [seldevs [pl_state]]
    xschem unselect_all ; xschem select instance [pl_idx V1]
    catch {select_same_cell}
    set b [seldevs [pl_state]]
    xschem unselect_all ; xschem select instance [pl_idx l1]
    catch {select_same_cell}
    set c [seldevs [pl_state]]
    check "N2311-K1 the helpers of the key load, and the proc of Ctrl-Alt-h selects every device of the selected one's cell and nothing else: with R1 selected the two resistors R1 and RD, with V1 selected V1 alone, with the label l1 selected the bench's eight labels" \
        [list $uerr $rc $a $b $c] [list {} 0 {R1 RD} V1 $LABS]
    xschem unselect_all
}

if {[logfile] eq {}} {
    puts "skip: N2311-L N2311-N N2311-F N2311-R N2311-V rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    group L {
        set r [session $PL_USER {pl_click 200 0 ; told {select_same_cell}} [list $DEL {pl_key 117} {pl_key 85 1}]]
        lassign [parts $r] lines sess further
        check "N2311-L1 R1 clicked, then the proc of Ctrl-Alt-h, then the Delete key, `u` and the redo: the session ends the key with R1 and RD selected; behind the click's line the file holds `xschem unselect_all` and one `xschem select instance <n>` for each of the two, and no other line; the Command window is shown neither the deselect nor the two selects, and is told `selected 2 instance(s) of ...` once; the log given again in this xschem and in a fresh one ends as the session, the Delete key takes R1 and RD in both and leaves V1, `u` brings both back, the redo takes them again" \
            [list [same $r] [seldevs $sess] [lindex $lines 1] [lsort [lrange $lines 2 end]] [llength $lines] \
                  [shown_of {xschem unselect_all*}] [shown_of {xschem select instance*}] [shown_of {selected 2 instance(s) of *}] \
                  [expr {[gone [lindex $further 0] R1] && [gone [lindex $further 0] RD] && ![gone [lindex $further 0] V1]}] \
                  [expr {![gone [lindex $further 1] R1] && ![gone [lindex $further 1] RD]}] \
                  [expr {[gone [lindex $further 2] R1] && [gone [lindex $further 2] RD]}]] \
            [list 1 {R1 RD} {xschem unselect_all} [sel_lines {R1 RD}] 4 0 0 1 1 1 1]
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_click 0 0 ; told {select_same_cell}} [list $DEL]]
        lassign [parts $r] lines sess further
        check "N2311-L2 V1 clicked, then the proc of Ctrl-Alt-h (one device of that cell on the sheet): the session ends with V1 selected; the file holds `xschem unselect_all` and the one line that takes V1 by its number; the replays end with V1 selected and the Delete key takes V1 in the session and in both replays" \
            [list [same $r] [seldevs $sess] [lrange $lines 1 end] [gone [lindex $further 0] V1]] \
            [list 1 V1 [concat {{xschem unselect_all}} [sel_lines V1]] 1]
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {xschem select instance [pl_idx l1] ; told {select_same_cell}} [list $DEL]]
        lassign [parts $r] lines sess further
        set left {} ; foreach nm $LABS { if {![gone [lindex $further 0] $nm]} { lappend left $nm } }
        check "N2311-L3 the label l1 selected (by a script: that select has no line), then the proc of Ctrl-Alt-h: the eight labels of the bench are selected; the file holds `xschem unselect_all` and eight `xschem select instance <n>`, one for each label; the Command window is shown none of the nine and is told the count once; the replays end with the eight selected and the Delete key takes all eight in the session and in both replays" \
            [list [same $r] [seldevs $sess] [lindex $lines 0] [lsort [lrange $lines 1 end]] [shown_of {xschem select instance*}] [shown_of {selected 8 instance(s) of *}] $left] \
            [list 1 $LABS {xschem unselect_all} [sel_lines $LABS] 0 1 {}]
        if {![same $r]} { puts "FAIL-why: [why $r]" }
    }

    group N {
        set r [session $PL_USER {told {catch {select_same_cell}}} [list $DEL]]
        lassign [parts $r] lines sess further
        check "N2311-N1 nothing selected and no Library Manager open: the proc of Ctrl-Alt-h selects nothing, says why in the Command window and writes no line; the replays end with nothing selected" \
            [list [same $r] [dict get $sess sel] $lines [shown_of {*Library Manager is not open*}]] {1 {} {} 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_drag -60 -130 260 130 ; told {catch {select_same_cell}}} [list $DEL]]
        lassign [parts $r] lines sess further
        check "N2311-N2 a rectangle dragged round V1's and R1's columns (devices of several cells selected), then the proc of Ctrl-Alt-h: the key takes nothing and lets nothing go, says in the Command window what it needs, and writes no line of its own (the rectangle's line alone); the replays end with the same six devices selected and the Delete key takes V1 and R1 and leaves RD in the session and in both replays" \
            [list [same $r] [seldevs $sess] [llength $lines] [lines_of $lines {xschem unselect_all*}] [lines_of $lines {xschem select instance*}] \
                  [shown_of {select one instance, *}] \
                  [expr {[gone [lindex $further 0] R1] && [gone [lindex $further 0] V1] && ![gone [lindex $further 0] RD]}]] \
            {1 {R1 V1 l1 l2 l3 l4} 1 0 0 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
    }

    # THE OTHER DOORS that select device by device behind a deselect or beside the selection:
    # the Find form in its three modes, the report of Check and Save, ASE-L's Find of a variable
    # (each session goes on with the Delete key, `u` and the redo; `same` compares the sheet
    # and the selection after each of them in the session, in this xschem's replay and in a
    # fresh xschem's)
    group F {
        set find0 {set ::find_helper::count 0 ; set ::find_helper::add 0 ; set ::find_helper::sub 0}
        set r [session $PL_USER "pl_click 200 0 ; $find0 ; told {find_helper::apply_selection \[list \[pl_idx V1\] \[pl_idx RD\]\]}" [list $DEL {pl_key 117} {pl_key 85 1}]]
        lassign [parts $r] lines sess further
        check "N2311-F1 THE FIND FORM, its selection in place of what was selected (find_helper::apply_selection): R1 clicked, then V1 and RD found: the session ends with V1 and RD selected; behind the click's line the file holds `xschem unselect_all` and one `xschem select instance <n>` for each of the two; the Command window is shown none of the three; the log given again in this xschem and in a fresh one ends as the session, the Delete key takes V1 and RD in all and leaves R1, `u` brings them back" \
            [list [same $r] [seldevs $sess] [lindex $lines end-2] [lsort [lrange $lines end-1 end]] [shown_of {xschem select instance*}] [shown_of {xschem unselect_all*}] \
                  [expr {[gone [lindex $further 0] V1] && [gone [lindex $further 0] RD] && ![gone [lindex $further 0] R1]}] \
                  [expr {![gone [lindex $further 1] V1] && ![gone [lindex $further 1] RD]}]] \
            [list 1 {RD V1} {xschem unselect_all} [sel_lines {V1 RD}] 0 0 1 1]
        if {![same $r]} { puts "FAIL-why: [string range [why $r] 0 900]" }

        set r [session $PL_USER "pl_click 200 0 ; $find0 ; set ::find_helper::add 1 ; told {find_helper::apply_selection \[list \[pl_idx V1\]\]} ; set ::find_helper::add 0" [list $DEL {pl_key 117} {pl_key 85 1}]]
        set ::find_helper::add 0
        lassign [parts $r] lines sess further
        check "N2311-F2 THE FIND FORM, ADDED to the selection: R1 clicked, then V1 found with `add`: the session ends with R1 and V1 selected; behind the click's line the file holds `xschem select instance <n>` for V1 and no deselect; the log given again ends as the session in both, and the Delete key takes R1 and V1 and leaves RD in all" \
            [list [same $r] [seldevs $sess] [lrange $lines 1 end] [shown_of {xschem select instance*}] \
                  [expr {[gone [lindex $further 0] V1] && [gone [lindex $further 0] R1] && ![gone [lindex $further 0] RD]}]] \
            [list 1 {R1 V1} [sel_lines V1] 0 1]
        if {![same $r]} { puts "FAIL-why: [string range [why $r] 0 900]" }

        set r [session $PL_USER "pl_drag -60 -130 260 130 ; $find0 ; set ::find_helper::sub 1 ; told {find_helper::apply_selection \[list \[pl_idx V1\]\]} ; set ::find_helper::sub 0" [list $DEL {pl_key 117} {pl_key 85 1}]]
        set ::find_helper::sub 0
        lassign [parts $r] lines sess further
        check "N2311-F3 THE FIND FORM, TAKEN OFF the selection: a rectangle round V1's and R1's columns, then V1 found with `remove`: the session ends without V1; behind the rectangle's line the file holds `xschem select instance <n> clear` for V1; the log given again ends as the session in both, and the Delete key LEAVES V1 on the sheet in all (it takes R1), `u` gives R1 back" \
            [list [same $r] [seldevs $sess] [lrange $lines 1 end] [shown_of {xschem select instance*}] \
                  [expr {![gone [lindex $further 0] V1] && [gone [lindex $further 0] R1]}] [expr {![gone [lindex $further 1] R1]}]] \
            [list 1 {R1 l1 l2 l3 l4} [list "xschem select instance [pl_idx V1] clear"] 0 1 1]
        if {![same $r]} { puts "FAIL-why: [string range [why $r] 0 900]" }
    }

    group R {
        set r [session $PL_USER {pl_click 200 0 ; told {chksave::show [dict create inst [list [pl_idx V1] [pl_idx RD]]]}} [list $DEL {pl_key 117} {pl_key 85 1}]]
        lassign [parts $r] lines sess further
        set r2 [session $PL_USER {pl_click 0 0 ; told {chksave::show [dict create sym devices/res.sym]}} [list $DEL {pl_key 117} {pl_key 85 1}]]
        set l2 [dict get $r2 lines] ; set s2 [dict get $r2 sess] ; set f2 [dict get $r2 more]
        check "N2311-R1 THE REPORT OF CHECK AND SAVE, `select what a finding points at` (chksave::show): R1 clicked, then a finding that names V1 and RD by their numbers: the session ends with V1 and RD selected; behind the click's line the file holds `xschem unselect_all` and one `xschem select instance <n>` for each; the Command window is shown none of them; the log given again ends as the session in both, the Delete key takes V1 and RD in all, `u` brings them back. A finding that names a symbol (devices/res), V1 clicked before: R1 and RD end selected, the file names each by its number, and the log given again ends as the session with the Delete key after it" \
            [list [same $r] [seldevs $sess] [lindex $lines end-2] [lsort [lrange $lines end-1 end]] [shown_of {xschem select instance*}] \
                  [expr {[gone [lindex $further 0] V1] && [gone [lindex $further 0] RD] && ![gone [lindex $further 0] R1]}] \
                  [expr {![gone [lindex $further 1] V1] && ![gone [lindex $further 1] RD]}] \
                  [same $r2] [seldevs $s2] [lindex $l2 end-2] [lsort [lrange $l2 end-1 end]] \
                  [expr {[gone [lindex $f2 0] R1] && [gone [lindex $f2 0] RD] && ![gone [lindex $f2 0] V1]}]] \
            [list 1 {RD V1} {xschem unselect_all} [sel_lines {V1 RD}] 0 1 1 \
                  1 {R1 RD} {xschem unselect_all} [sel_lines {R1 RD}] 1]
        if {![same $r]} { puts "FAIL-why: [string range [why $r] 0 900]" }
        if {![same $r2]} { puts "FAIL-why: [string range [why $r2] 0 900]" }

        # TWO DEVICES OF ONE NAME, on a sheet with a text that floats on a device: RD becomes a
        # second R1, and a text shows V1's value. Which of the two a NAME finds there depends on
        # whether the sheet was drawn since its last edit, so a line that names the device by
        # its name can select the other one when it is given again. The report selects, and
        # writes, by number: every device the finding is about.
        set two [sel_lines {R1 RD}]
        set plain $::TB0
        set t $plain ; regsub {name=RD value=9k} $t {name=R1 value=9k} t ; append t "T {@value} 150 60 0 0 0.3 0.3 {name=V1}\n"
        bench_put $t
        set r [session $PL_USER {pl_click 0 0 ; update ; xschem redraw ; update ; told {chksave::show [lindex [chksave::name_findings] 0]}} [list $DEL {pl_key 117} {pl_key 85 1}]]
        lassign [parts $r] lines sess further
        check "N2311-R2 A NAME THAT TWO DEVICES CARRY: on a sheet with two resistors named R1 (at 200,0 and at 350,0) and a text that floats on V1, V1 clicked, the sheet drawn, then the report's finding `Instance name R1 is used 2 times` shown: BOTH resistors end selected; behind the click's line the file holds `xschem unselect_all` and `xschem select instance <n>` for each of the two, by number; the Command window is shown none of them; the log given again in this xschem and in a FRESH xschem without a display ends as the session, the Delete key takes both resistors in all three (no device is left at 200,0 or at 350,0), `u` brings both back and the redo takes them again" \
            [list [same $r] [seldevs $sess] [lindex $lines end-2] [lsort [lrange $lines end-1 end]] [shown_of {xschem select instance*}] \
                  [stands [lindex $further 0] 200 0] [stands [lindex $further 0] 350 0] [stands [lindex $further 1] 200 0] [stands [lindex $further 1] 350 0] \
                  [stands [lindex $further 2] 200 0] [stands [lindex $further 2] 350 0]] \
            [list 1 {R1 R1} {xschem unselect_all} $two 0 0 0 1 1 0 0]
        if {![same $r]} { puts "FAIL-why: [string range [why $r] 0 900]" }
        set r [session $PL_USER {pl_click 0 0 ; update ; xschem redraw ; update ; told {chksave::show [dict create sev warning text t sym devices/res.sym]}} [list $DEL {pl_key 117} {pl_key 85 1}]]
        lassign [parts $r] lines sess further
        check "N2311-R3 THE SAME SHEET, A FINDING THAT NAMES A SYMBOL (devices/res): V1 clicked, the sheet drawn, the finding shown: both resistors end selected; the file holds `xschem unselect_all` and the two `xschem select instance <n>`, by number; the log given again in this xschem and in a FRESH xschem without a display ends as the session, the Delete key takes both resistors in all three, `u` brings both back and the redo takes them again" \
            [list [same $r] [seldevs $sess] [lindex $lines end-2] [lsort [lrange $lines end-1 end]] \
                  [stands [lindex $further 0] 200 0] [stands [lindex $further 0] 350 0] [stands [lindex $further 1] 200 0] [stands [lindex $further 1] 350 0] \
                  [stands [lindex $further 2] 200 0] [stands [lindex $further 2] 350 0]] \
            [list 1 {R1 R1} {xschem unselect_all} $two 0 0 1 1 0 0]
        if {![same $r]} { puts "FAIL-why: [string range [why $r] 0 900]" }
        bench_put $plain
    }

    group V {
        set ::vf {}
        set r [session $PL_USER {pl_click 200 0 ; told {set ::vf [ase::ui::var_find_goto [dict create path {} inst V1 file [file normalize [xschem get schname]]]]}} [list $DEL {pl_key 117} {pl_key 85 1}]]
        lassign [parts $r] lines sess further
        puts "note: ase::ui::var_find_goto answered {$::vf}; the lines: {$lines}"
        check "N2311-V1 ASE-L's `Find` of a variable, going to a use (ase::ui::var_find_goto): R1 clicked, then the use on V1 of this sheet: the proc answers ok and V1 alone is selected; behind the click's line the file holds `xschem unselect_all` and `xschem select instance <n>` for V1; the Command window is shown neither; the log given again ends as the session in both, and the Delete key takes V1 in all" \
            [list [lindex $::vf 0] [same $r] [seldevs $sess] [lrange $lines 1 end] [shown_of {xschem select instance*}] [gone [lindex $further 0] V1]] \
            [list ok 1 V1 [concat {{xschem unselect_all}} [sel_lines V1]] 0 1]
        if {![same $r]} { puts "FAIL-why: [string range [why $r] 0 900]" }
    }
}

uplevel #0 $PL_USER
finish
