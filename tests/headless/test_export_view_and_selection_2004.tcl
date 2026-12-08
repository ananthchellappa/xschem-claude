# test_export_view_and_selection_2004.tcl -- issue 2004 (doc/claude/issues/2004-*.md):
#
#   File > Image export > `SVG Export`, `PNG Export` and `PDF/PS Export` WRITE THE VIEW AND
#   LEAVE THE SELECTION ALONE. With something selected (a click, or the property form's `OK`,
#   which leaves the edited device selected) the three entries wrote the selection's area in
#   place of the view and unselected it: the picture held the edited device alone. The cut-out
#   has entries of its own beside `EPS Selection Export`: `SVG Selection Export`, `PNG
#   Selection Export`, `PDF Selection Export`, which refuse when nothing is selected. The typed
#   words `xschem print svg|png|pdf` keep their rule, for scripts.
#
#   V*  the three entries: what the file holds with a device selected against what it holds
#       with nothing selected, and what is selected afterwards
#   T*  the typed words, as before
#   S*  the three Selection entries: the cut-out, the refusal and its sentence
#   M*  the menu itself (a display)
#   H*  something in hand (a move begun, a device carried, a paste): a Selection entry, the EPS
#       one too, says no and leaves the thing in hand, the selection and the sheet as they are
#   X*  nothing written, nothing unselected: the chooser cancelled, a folder that is not there
#   O*  after an export that could not open its file the next one asks again, and it is said
#
# Rows read the files on disk (the picture's size, its texts) and the selection after the
# export. Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R9-M-fix.md.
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

set no_recent_files 1
set scratch [test_scratch export_2004]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

# THE FIXTURE: three devices apart and two notes; nothing of it is ever saved by a row.
set f [open [file join $scratch fx.sch] w]
puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}
T {first note} -300 -200 0 0 0.4 0.4 {}
T {second note} 300 200 0 0 0.4 0.4 {}
C {devices/res.sym} -200 0 0 0 {name=R1 value=1k}
C {devices/res.sym} 0 0 0 0 {name=R2 value=2k}
C {devices/res.sym} 200 0 0 0 {name=R3 value=3k}
N -200 -30 0 -30 {lab=A}
N 0 30 200 30 {lab=B}"
close $f
xschem load [file join $scratch fx.sch]

# what a written picture holds
proc svginfo {p} {
    if {![file exists $p]} { return none }
    set fd [open $p r]; set t [read $fd]; close $fd
    set w ?; set h ?
    regexp {<svg[^>]*width="([0-9.]+)"[^>]*height="([0-9.]+)"} $t -> w h
    return "${w}x$h, [regexp -all {<text} $t] texts"
}
proc pnginfo {p} {
    if {![file exists $p]} { return none }
    set fd [open $p rb]; set t [read $fd 32]; close $fd
    if {[binary scan [string range $t 16 23] II w h] != 2} { return unreadable }
    return "${w}x$h"
}
proc psinfo {p} {
    if {![file exists $p]} { return none }
    return "[file size $p] bytes"
}
# what the entry `label` of File > Image export runs: read from the menu where there is one,
# else from the table the menu and the Command palette are built from
proc entry_cmd {label} {
    if {$::GUI && [winfo exists .menubar.file.im_exp]} {
        if {[catch {.menubar.file.im_exp index $label} i] || $i eq {none}} { return {} }
        set c [.menubar.file.im_exp entrycget $i -command]
    } else {
        set c {}
        foreach row $::action_table {
            if {[dict get $row menu] eq {file.im_exp} && [dict get $row label] eq $label} {
                set c [dict get $row command]
            }
        }
    }
    # a pick that is logged is wrapped; the words it runs are inside
    if {![catch {llength $c} n] && $n == 2 && [lindex $c 0] eq {menu_action_logged}} { set c [lindex $c 1] }
    return [string trim $c]
}
# press the entry, the file dialog answered with `file`
proc press {label file} {
    set c [entry_cmd $label]
    if {$c eq {}} { return "no entry '$label'" }
    file delete -force $file
    if {[catch {uplevel #0 [concat $c [list $file]]} e]} { return "raised: $e" }
    return ok
}
# select as a click does: the device, and the count of selected things refreshed
proc pick {name} { xschem unselect_all; xschem select instance $name; return [xschem get lastsel] }

# ---- V: the three entries write the view, whatever is selected ----------------------------
group V {
    set s [file join $scratch]
    # SVG Export
    xschem unselect_all
    check "V1 SVG Export with nothing selected writes a picture" [press {SVG Export} $s/v0.svg] ok
    set view [svginfo $s/v0.svg]
    check "V1b that picture holds the notes and the devices' texts (more than one device's)" \
        [expr {[regexp {, ([0-9]+) texts} $view -> n] && $n >= 9}] 1
    check "V2 a device selected (as a click leaves it, or the property form's OK)" [pick R2] 1
    check "V2b SVG Export then" [press {SVG Export} $s/v1.svg] ok
    check "V2c writes the picture it writes with nothing selected: the same size, every text" \
        [svginfo $s/v1.svg] $view
    check "V2d and the device is still selected" [xschem selected_set] {{R2}}
    check "V2e a second press writes the same picture again" \
        [list [press {SVG Export} $s/v2.svg] [svginfo $s/v2.svg] [xschem selected_set]] [list ok $view {{R2}}]
    # PDF/PS Export (a PostScript file: no converter between the editor and the file)
    xschem unselect_all
    check "V3 PDF/PS Export with nothing selected" [press {PDF/PS Export} $s/v0.ps] ok
    set pview [psinfo $s/v0.ps]
    check "V3b a device selected, PDF/PS Export: the file it writes with nothing selected" \
        [list [pick R2] [press {PDF/PS Export} $s/v1.ps] [psinfo $s/v1.ps]] [list 1 ok $pview]
    check "V3c and the device is still selected" [xschem selected_set] {{R2}}
    # PNG Export (a picture of the window: only with a display)
    if {$::GUI} {
        xschem unselect_all
        check "V4 PNG Export with nothing selected" [press {PNG Export} $s/v0.png] ok
        set gview [pnginfo $s/v0.png]
        check "V4b that picture has the window's size" [regexp {^[0-9]+x[0-9]+$} $gview] 1
        check "V4c a device selected, PNG Export: the same size" \
            [list [pick R2] [press {PNG Export} $s/v1.png] [pnginfo $s/v1.png]] [list 1 ok $gview]
        check "V4d and the device is still selected" [xschem selected_set] {{R2}}
    } else {
        puts "skip: V4-V4d a PNG picture is drawn through the display"
    }
    # several things selected ride along
    xschem unselect_all; xschem select instance R1; xschem select instance R3
    check "V6 two devices selected, SVG Export: the same picture, both still selected" \
        [list [xschem get lastsel] [press {SVG Export} $s/v3.svg] [svginfo $s/v3.svg] [lsort [xschem selected_set]]] \
        [list 2 ok $view {R1 R3}]
    xschem unselect_all
    check "V5 no export marked the sheet edited" [xschem get modified] 0
}

# ---- T: the typed words keep their rule (scripts lean on it) ------------------------------
group T {
    set s [file join $scratch]
    set view [svginfo $s/v0.svg]
    xschem unselect_all
    file delete -force $s/t0.svg
    xschem print svg $s/t0.svg
    check "T1 typed `xschem print svg <file>` with nothing selected: the view" [svginfo $s/t0.svg] $view
    pick R2
    file delete -force $s/t1.svg
    xschem print svg $s/t1.svg
    set cut [svginfo $s/t1.svg]
    check "T2 typed with a device selected: the selection's area, a smaller picture with fewer texts" \
        [expr {$cut ne $view && [regexp {^([0-9.]+)x([0-9.]+), ([0-9]+) texts$} $cut -> w h n]
               && [regexp {^([0-9.]+)x([0-9.]+), ([0-9]+) texts$} $view -> vw vh vn]
               && $w < $vw && $h < $vh && $n < $vn && $n > 0}] 1
    check "T2b and it unselects, as it did" [xschem selected_set] {}
    pick R2
    file delete -force $s/t2.svg
    xschem print svg_view $s/t2.svg
    check "T3 the typed word for the view: `xschem print svg_view <file>`, selection kept" \
        [list [svginfo $s/t2.svg] [xschem selected_set]] [list $view {{R2}}]
    xschem unselect_all
}

# ---- S: the Selection entries ---------------------------------------------------------------
group S {
    set s [file join $scratch]
    set view [svginfo $s/v0.svg]
    set cut [svginfo $s/t1.svg]
    check "S1 SVG Selection Export runs" [entry_cmd {SVG Selection Export}] {export_selection svg}
    pick R2
    check "S2 a device selected, SVG Selection Export: the cut-out the typed word gives" \
        [list [press {SVG Selection Export} $s/s1.svg] [svginfo $s/s1.svg]] [list ok $cut]
    pick R2
    check "S3 PDF Selection Export: a smaller file than the view's" \
        [list [press {PDF Selection Export} $s/s1.ps] \
              [expr {[file exists $s/s1.ps] && [file size $s/s1.ps] < [file size $s/v0.ps]}]] {ok 1}
    if {$::GUI} {
        pick R2
        check "S4 PNG Selection Export: a smaller picture than the view's" \
            [list [press {PNG Selection Export} $s/s1.png] \
                  [expr {[regexp {^([0-9]+)x([0-9]+)$} [pnginfo $s/s1.png] -> w h]
                         && [regexp {^([0-9]+)x([0-9]+)$} [pnginfo $s/v0.png] -> vw vh] && $w < $vw && $h < $vh}]] {ok 1}
    } else {
        puts "skip: S4 a PNG picture is drawn through the display"
    }
    # nothing selected: refused, nothing written
    xschem unselect_all
    set ::seen {}
    if {$::GUI} {
        # the box comes up and waits: read what it says, where it is, and press its OK
        proc box_poll {n} {
            if {[winfo exists .alert.b1] && [winfo ismapped .alert]} {
                set ::seen [string trim [.alert.l1 cget -text]]
                set ::boxin [expr {[winfo rootx .alert] >= 0 && [winfo rooty .alert] >= 0
                    && [winfo rootx .alert] + [winfo width .alert] <= [winfo screenwidth .]
                    && [winfo rooty .alert.b1] + [winfo height .alert.b1] <= [winfo screenheight .]}]
                .alert.b1 invoke
            } elseif {$n > 0} {
                after 100 [list box_poll [expr {$n - 1}]]
            }
        }
        foreach {fmt label viewlabel} {svg {SVG Selection Export} {SVG Export}
                                       png {PNG Selection Export} {PNG Export}
                                       pdf {PDF Selection Export} {PDF/PS Export}} {
            set ::seen {} ; set ::boxin {}
            after 100 {box_poll 100}
            set r [press $label $s/no.$fmt]
            check "S5.$fmt nothing selected, $label: a box says why and names both ways on" \
                [list $r $::seen] [list ok "[string toupper $fmt] Selection Export works only on a selection.\
Select what to export first, or use $viewlabel for the whole view."]
            check "S5b.$fmt the box and its OK are on the screen" $::boxin 1
            check "S5c.$fmt nothing was written, and the box is gone" \
                [list [file exists $s/no.$fmt] [winfo exists .alert]] {0 0}
        }
    } else {
        check "S5 nothing selected, the three Selection entries: refused, nothing written (no display: the sentence goes to the terminal)" \
            [list [export_selection svg $s/no.svg] [export_selection png $s/no.png] [export_selection pdf $s/no.ps] \
                  [file exists $s/no.svg] [file exists $s/no.png] [file exists $s/no.ps]] {0 0 0 0 0 0}
        puts "skip: S5.* S5b.* S5c.* the box needs a display"
    }
    check "S6 a word that is no format is refused by name" \
        [list [catch {export_selection gif} e] $e] {1 {export_selection: svg, png, pdf or eps, not 'gif'}}
}

# what the Command window is told (the status line gets a shorter sentence)
set ::told {}
if {[llength [info commands ::ciw_echo]]} {
    rename ::ciw_echo ::e2004_real_echo
    proc ::ciw_echo {line {tag {}}} { lappend ::told $line; return }
}
proc wires {} {
    set o {}
    for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [xschem wire_coord $i] }
    return [lsort $o]
}
# the sheet as a designer reads it: the devices, every wire, the mark of an unsaved edit
proc sheet {} { return [list [xschem get instances] [wires] [xschem get modified]] }

# press an entry that needs a selection: with none it would put up its box and wait for a hand
proc hpress {label file} {
    if {[xschem get lastsel] == 0} { return {nothing is selected any more} }
    return [press $label $file]
}

# ---- H: something in hand -------------------------------------------------------------------
if {$GUI} {
    group H {
        set s [file join $scratch]
        xschem unselect_all
        set s0 [sheet]
        check "H0 the sheet: three devices, two wires, not marked edited" \
            [list [lindex $s0 0] [llength [lindex $s0 1]] [lindex $s0 2]] {3 2 0}
        foreach {tag label} {svg {SVG Selection Export} eps {EPS Selection Export}} {
            # a move begun with the key m, the device not carried yet
            pick R2
            xschem callback .drw 2 400 300 109 0 0 0
            update
            check "H1.$tag m pressed on the selected device: a move is in hand" \
                [expr {([xschem get ui_state] & 32) != 0}] 1
            set ::told {}
            set r [hpress $label $s/h1.$tag]
            check "H1b.$tag $label with the move begun: nothing written, the move still in hand, the device still selected, the sheet as it was" \
                [list $r [file exists $s/h1.$tag] [expr {([xschem get ui_state] & 32) != 0}] [xschem selected_set] [sheet]] \
                [list ok 0 1 {{R2}} $s0]
            check "H1c.$tag and the Command window is told the way out" \
                [lindex $::told end] "$label: something is in hand (a move, a copy, a paste, a placement or a\
wire begun). Put it down or press Escape first, then export again; nothing was written and nothing was changed (export)"
            # the device carried by the pointer
            xschem callback .drw 6 520 380 0 0 0 0
            update
            set r [hpress $label $s/h2.$tag]
            check "H2.$tag the device carried by the pointer, $label: nothing written, still in hand, still selected" \
                [list $r [file exists $s/h2.$tag] [expr {([xschem get ui_state] & 32) != 0}] [xschem selected_set]] \
                [list ok 0 1 {{R2}}]
            xschem callback .drw 2 520 380 65307 0 0 0
            update
            check "H2b.$tag Escape: every device and wire where it was, the sheet not marked edited" [sheet] $s0
            xschem undo
            update
            check "H2c.$tag one undo finds nothing to take back" [sheet] $s0
            xschem unselect_all
            # a paste in hand
            pick R2
            xschem callback .drw 2 400 300 99 0 0 4
            update
            xschem callback .drw 2 400 300 118 0 0 4
            update
            xschem callback .drw 6 520 380 0 0 0 0
            update
            set ui [xschem get ui_state]
            check "H3.$tag Ctrl+C, Ctrl+V: a paste is in hand" [expr {($ui & (32|64|256|8192)) != 0}] 1
            set r [hpress $label $s/h3.$tag]
            check "H3b.$tag $label with the paste in hand: nothing written, the paste still in hand" \
                [list $r [file exists $s/h3.$tag] [expr {[xschem get ui_state] == $ui}]] {ok 0 1}
            xschem callback .drw 2 520 380 65307 0 0 0
            update
            check "H3c.$tag Escape: the pasted device is not on the sheet, nothing marked edited" [sheet] $s0
            xschem undo
            update
            check "H3d.$tag one undo finds nothing to take back" [sheet] $s0
            xschem unselect_all
        }
        # the view's entry with a move in hand: the view, and the move stays in hand
        pick R2
        xschem callback .drw 2 400 300 109 0 0 0
        update
        check "H4 SVG Export with a move in hand: the view is written, the move stays in hand" \
            [list [press {SVG Export} $s/h4.svg] [file exists $s/h4.svg] [expr {([xschem get ui_state] & 32) != 0}] [xschem selected_set]] \
            [list ok 1 1 {{R2}}]
        xschem callback .drw 2 400 300 65307 0 0 0
        update
        xschem unselect_all
        check "H4b and the sheet is as it was" [sheet] $s0
    }
} else {
    puts "skip: H0-H4b a move and a paste are taken in hand through the drawing window"
}

# ---- X: nothing written, nothing unselected -------------------------------------------------
group X {
    set s [file join $scratch]
    set nodir [file join $s no_such_folder]
    foreach {tag label ext} {svg {SVG Selection Export} svg eps {EPS Selection Export} eps} {
        pick R2
        set ::told {}
        set r [hpress $label $nodir/x.$ext]
        check "X1.$tag $label into a folder that is not there: nothing written, the device still selected" \
            [list $r [file exists $nodir] [xschem selected_set]] [list ok 0 {{R2}}]
        if {[llength [info commands ::e2004_real_echo]]} {
            check "X1b.$tag and it is said, with the way on" [lindex $::told end] \
                "Nothing was written: the folder $nodir is not there. Export again and choose another folder (export)"
        } else {
            puts "skip: X1b.$tag there is no Command window to tell"
        }
        xschem unselect_all
    }
    # a file that is there and can be written, in a folder that cannot: it is written, as it
    # was; a new name in that folder is not, and it is said
    set ro [file join $s read_only_folder]
    file mkdir $ro
    set fd [open $ro/old.svg w]; puts -nonewline $fd {old}; close $fd
    file attributes $ro -permissions 0555
    # the entry's own words with the name, and nothing removed first (the folder cannot be written)
    proc xrun {label file} { return [catch {uplevel #0 [concat [entry_cmd $label] [list $file]]}] }
    pick R2
    set r [catch {xrun {SVG Selection Export} $ro/old.svg} e]
    set big [expr {[file size $ro/old.svg] > 100}]
    set sel [xschem selected_set]
    pick R2
    set r2 [catch {xrun {SVG Selection Export} $ro/new.svg} e]
    set new [file exists $ro/new.svg]
    set sel2 [xschem selected_set]
    xschem unselect_all
    file attributes $ro -permissions 0755
    check "X3 SVG Selection Export onto a file that can be written, in a folder that cannot: the cut-out is written" \
        [list $r $big $sel] {0 1 {}}
    check "X3b a new name in that folder: nothing written, the device still selected" \
        [list $r2 $new $sel2] {0 0 {{R2}}}
    if {$::GUI} {
        # the chooser, answered as a designer's Cancel
        rename ::save_file_dialog ::e2004_real_chooser
        proc ::save_file_dialog {args} { incr ::asked; return {} }
        foreach {tag label} {svg {SVG Selection Export} png {PNG Selection Export} pdf {PDF Selection Export} eps {EPS Selection Export}} {
            pick R2
            set ::asked 0
            set c [entry_cmd $label]
            set r [expr {[xschem get lastsel] == 0 ? {nothing selected} : [catch {uplevel #0 $c} e]}]
            check "X2.$tag $label, Cancel in the file chooser: asked once, the device still selected" \
                [list $r $::asked [xschem selected_set]] [list 0 1 {{R2}}]
            xschem unselect_all
        }
        rename ::save_file_dialog {}
        rename ::e2004_real_chooser ::save_file_dialog
    } else {
        puts "skip: X2.* the file chooser needs a display"
    }
}

# ---- O: after a failed open the destination is forgotten ------------------------------------
group O {
    set s [file join $scratch]
    set nodir [file join $s no_such_folder]
    xschem unselect_all
    set ::told {}
    set g0 $::draw_grid
    catch {xschem print svg_view $nodir/a.svg}
    if {[llength [info commands ::e2004_real_echo]]} {
        check "O1 SVG Export into a folder that is not there: nothing written, and it is said" \
            [list [file exists $nodir] [lindex $::told end]] \
            [list 0 "Nothing was written: the folder $nodir is not there. Export again and choose another folder (export)"]
    } else {
        check "O1 SVG Export into a folder that is not there: nothing written" [file exists $nodir] 0
    }
    check "O1b the grid is as it was" $::draw_grid $g0
    # the next press, with no name given: it must not go to the first name again
    set here [pwd]
    cd $s
    file delete -force $s/plot.svg $s/second.svg $s/third.png
    set ::asked 0
    if {$::GUI} {
        rename ::save_file_dialog ::e2004_real_chooser
        proc ::save_file_dialog {msg ext args} {
            incr ::asked
            return [file join $::scratch [expr {[string match *png* $ext] ? {third.png} : {second.svg}}]]
        }
    }
    catch {xschem print svg_view}
    if {$::GUI} {
        check "O2 the next SVG Export asks for a file again and writes it" \
            [list $::asked [file exists $s/second.svg]] {1 1}
        set ::asked 0
        catch {xschem print svg_view $nodir/b.svg}
        catch {xschem print png_view}
        check "O3 a PNG Export pressed after a failed SVG Export asks for its own file and writes it" \
            [list $::asked [file exists $s/third.png]] {1 1}
        rename ::save_file_dialog {}
        rename ::e2004_real_chooser ::save_file_dialog
    } else {
        check "O2 the next export with no name writes the engine's own plot file, not the first name again" \
            [file exists $s/plot.svg] 1
        puts "skip: O3 a PNG picture is drawn through the display"
    }
    cd $here
}
if {[llength [info commands ::e2004_real_echo]]} { rename ::ciw_echo {}; rename ::e2004_real_echo ::ciw_echo }

# ---- M: the menu ----------------------------------------------------------------------------
if {$GUI} {
    group M {
        set m .menubar.file.im_exp
        set labels {}
        for {set i 0} {$i <= [$m index end]} {incr i} {
            if {[$m type $i] eq {separator}} { lappend labels - } else { lappend labels [$m entrycget $i -label] }
        }
        check "M1 File > Image export: the four Selection entries together, then the view's" $labels \
            [list {EPS Selection Export} {SVG Selection Export} {PNG Selection Export} {PDF Selection Export} - \
             {PDF/PS Export} {PDF/PS Export Full} {Hierarchical PDF/PS Export} {PNG Export} {SVG Export}]
        check "M2 the keys beside the view's entries are the print keys, as before" \
            [list [$m entrycget {PDF/PS Export} -accelerator] [$m entrycget {PNG Export} -accelerator] \
                  [$m entrycget {SVG Export} -accelerator]] {* Ctrl+* Alt+*}
    }
} else {
    puts "skip: M1 M2 the menu exists only with a display"
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
