# test_discard_removes_autosave_1980.tcl -- issue 1980: edits thrown away by an answer are
# not offered back (doc/claude/issues/1980-*.md).
#
# The user's steps: an edit on the bench (its autosave file `<cell>~.sch` is written), File >
# Open, `No` at `save file?`, another sheet. The edits were dropped and the autosave file
# stayed beside the bench; the next File > Open of the bench then asked `Recover unsaved
# changes?` about the edits the user had just thrown away. File > Reload answered `Yes` left
# the same file. The file now goes at once at those discards, and at their siblings: the
# toolbar's Reload, the reload key, and `No` at `save file?` of a load over the window
# (Toggle view at the top level).
#
#   D*  File > Open over an edited sheet (needs a display: the door asks nothing without one)
#   A*  Toggle view at the top level, `No` at `save file?` (needs a display)
#   R*  File > Reload, the toolbar's Reload, the reload key, a script's `xschem reload`
#   G*  what must NOT go: after Cancel, after a cancelled file dialog, a file another tab
#       relies on, a file this window did not write, with no answer given
#   L*  (pass 2) the load that follows the answer gave no sheet: the file stays
#   X*  (pass 2) another session, a real second xschem, replaced the file: it stays;
#       (pass 3) at File > Clear Schematic and at the OK of a close too (X2, X3); L7 a file
#       of 0 bytes is no sheet; L8 a note does not outlive its load
#   J*  where this issue meets issue 1974: the note of what this window wrote holds on every
#       road the autosave file is written by (J5); a Yes whose save did not happen is no `No` (J4)
#
# Rows read what a user has after the answer and after the NEXT action: the sheet (is the
# device on it), the modified mark, and the FILES beside the cell from disk.
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R8-A-fix.md.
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
set scratch [test_scratch discard_1980]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# THE FIXTURE, in the scratch folder: tb (V1, R1, x1 of blk), blk (R1), other (R7).
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch blk.sym] $t
set BLKTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $scratch blk.sch] $BLKTEXT
wfile [file join $scratch other.sch] "$head
C {devices/res} 100 0 0 0 {name=R7 value=7k}"
set TBTEXT "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 -30 0 0 {name=l3 lab=IN}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=la1 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=lb1 lab=0}"
wfile [file join $scratch tb.sch] $TBTEXT
# what an earlier session left unsaved: the bench without V1
regsub {\nC \{devices/vsource\}[^\n]*} $TBTEXT {} EARLIER

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 0
set TB    [file join $scratch tb.sch]
set TBB   [file join $scratch tb~.sch]
set BLK   [file join $scratch blk.sch]
set BLKB  [file join $scratch blk~.sch]
set OTHER [file join $scratch other.sch]
set ::FILE0 [rbin $TB]
set ::BLK0 [rbin $BLK]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc baks {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~*]] }
proc bakhas {nm} { if {![file exists $::TBB]} { return nofile } ; return [regexp "name=$nm\\M" [rbin $::TBB]] }
proc one_window {} {
    foreach w [xschem windows] {
        set p [lindex $w 0]
        if {$p eq {.drw}} continue
        catch {xschem new_schematic switch $p {} 0}
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $p {} 0}
    }
    catch {xschem new_schematic switch .drw {} 0}
}
proc fresh {{sheet {}}} {
    one_window
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    xschem clear force
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    catch {file attributes $::TB -permissions 0644}   ;# row L2 takes the read permission away
    wbin $::TB $::FILE0
    wbin $::BLK $::BLK0
    # the cells' files are older than anything this run writes beside them, as saved cells are
    file mtime $::TB [expr {[clock seconds] - 100}]
    file mtime $::BLK [expr {[clock seconds] - 100}]
    set ::autosave_backup 1
    set ::descend_readonly 0
    if {$sheet eq {}} { set sheet $::TB }
    xschem load $sheet
    xschem unselect_all
    return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc down {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem descend ; xschem unselect_all ; return [at] }
# what the user has: the sheet, the device, the mark, the autosave files on disk
proc state {nm} { list [at] has=[has $nm] mod=[xschem get modified] files=[baks] }

# THE STAND-INS FOR THE BOXES. `save file?` (ask_save: yes, no, {} for Cancel), the reload's
# `Are you sure you want to reload?` (alert_: 1 Yes, 0 No), the file dialog (the name picked,
# {} for a cancelled dialog) and tk_messageBox (the offer `Recover unsaved changes?`, the
# reload key's question): each notes that it was asked.
set ::ASKS {} ; set ::SAVE {} ; set ::RELOAD 0 ; set ::PICK {} ; set ::BOXES {} ; set ::ANSWER cancel
foreach p {ask_save alert_ load_file_dialog tk_messageBox} {
    if {[llength [info commands ::$p]]} { rename ::$p ::d1980_real_$p }
}
proc ask_save {args} { lappend ::ASKS save ; return $::SAVE }
proc alert_ {args} { lappend ::ASKS [lindex $args 0] ; return $::RELOAD }
proc load_file_dialog {args} { lappend ::ASKS dialog ; return $::PICK }
proc tk_messageBox {args} {
    set m {} ; catch { set m [dict get $args -message] }
    lappend ::BOXES $m
    return $::ANSWER
}
proc reset {} { set ::ASKS {} ; set ::BOXES {} }
# File > Open as the menu's entry runs it
proc file_open {save pick} {
    reset ; set ::SAVE $save ; set ::PICK $pick
    set m [xschem get top_path].menubar.file
    catch {$m invoke [$m index Open]} r
    return $::ASKS
}

# ---------------------------------------------------------------------------
# D -- File > Open over an edited sheet
# ---------------------------------------------------------------------------
if {$GUI} {
group D {
    fresh
    del R1
    check "D0 an edit on the bench writes its autosave file (the rows below stand on it)" \
        [state R1] [list {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set asked [file_open no $OTHER]
    check "D1 File > Open, No at `save file?`, another sheet: the question and the dialog came, the other\
           sheet is in the window, and the autosave file of the edits thrown away is GONE from the disk" \
        [list $asked [at] mod=[xschem get modified] files=[baks]] \
        [list {save dialog} {0 other.sch} mod=0 files=]
    set ::ANSWER cancel
    set asked [file_open no $TB]
    check "D2 THE NEXT ACTION, File > Open of the bench: the bench as saved, nothing asked (no `save file?`\
           on a sheet with no edit, no `Recover unsaved changes?` about edits already thrown away)" \
        [list $asked boxes=[llength $::BOXES] {*}[state R1]] \
        [list dialog boxes=0 {0 tb.sch} has=1 mod=0 files=]

    fresh ; del R1
    set asked [file_open no {}]
    check "D3 No at `save file?`, then the file dialog CANCELLED: the sheet and its edit are still in the\
           window, and so is their autosave file" \
        [list $asked {*}[state R1]] [list {save dialog} {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set asked [file_open {} $OTHER]
    check "D4 Cancel at `save file?`: no dialog, nothing changed, the file stays" \
        [list $asked {*}[state R1]] [list save {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set asked [file_open yes $OTHER]
    check "D5 Yes at `save file?`: the bench is saved without R1, the other sheet comes, no autosave file" \
        [list $asked [at] files=[baks] saved-has-R1=[regexp {name=R1\M} [rbin $TB]]] \
        [list {save dialog} {0 other.sch} files= saved-has-R1=0]
}
} else {
    puts "skip: D0-D5 File > Open asks and loads only with a display (ask_new_file() returns at once without one)"
}

# ---------------------------------------------------------------------------
# A -- Toggle view at the top level: the in-place load's `save file?`
# ---------------------------------------------------------------------------
if {$GUI} {
group A {
    fresh $BLK
    del R1
    check "A0 an edit on the block opened at the top level writes its autosave file" \
        [state R1] [list {0 blk.sch} has=0 mod=1 files=blk~.sch]
    reset ; set ::SAVE no
    catch {alt2_toggle_view}
    check "A1 Toggle view at the top level, No at `save file?`: the symbol is in the window and the\
           autosave file of the edits thrown away is gone" \
        [list $::ASKS [at] files=[baks]] [list save {0 blk.sym} files=]
    reset ; set ::ANSWER cancel
    catch {alt2_toggle_view}
    check "A2 THE NEXT ACTION, Toggle view back: the block as saved, nothing asked" \
        [list $::ASKS boxes=[llength $::BOXES] {*}[state R1]] [list {} boxes=0 {0 blk.sch} has=1 mod=0 files=]
    fresh $BLK ; del R1
    reset ; set ::SAVE {}
    catch {alt2_toggle_view}
    check "A3 Cancel at `save file?`: the block and its edit stay, the file stays" \
        [list $::ASKS {*}[state R1]] [list save {0 blk.sch} has=0 mod=1 files=blk~.sch]
}
} else {
    puts "skip: A0-A3 a load over the window asks `save file?` only with a display"
}

# ---------------------------------------------------------------------------
# R -- the reloads
# ---------------------------------------------------------------------------
group R {
    fresh ; del R1
    check "R0 an edit on the bench writes its autosave file" [state R1] [list {0 tb.sch} has=0 mod=1 files=tb~.sch]
    reset ; set ::RELOAD 0
    action_reload
    check "R1 File > Reload answered No: nothing changed, the file stays" \
        [list [llength $::ASKS] {*}[state R1]] [list 1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    reset ; set ::RELOAD 1
    action_reload
    check "R2 File > Reload answered Yes: the bench as saved, and the autosave file of the edits thrown away\
           is gone from the disk" \
        [list [llength $::ASKS] {*}[state R1]] [list 1 {0 tb.sch} has=1 mod=0 files=]
    if {$GUI} {
        reset ; set ::ANSWER cancel
        set asked [file_open no $TB]
        check "R3 THE NEXT ACTION, File > Open of the bench: nothing offered" \
            [list $asked boxes=[llength $::BOXES] {*}[state R1]] [list dialog boxes=0 {0 tb.sch} has=1 mod=0 files=]
    } else {
        puts "skip: R3 File > Open after the reload needs a display"
    }

    fresh ; del R1
    reset
    xschem reload
    check "R4 a script's `xschem reload` gives no answer: the sheet is as saved and the autosave file is\
           left where it was (nothing is removed without the user's answer)" \
        [list [llength $::ASKS] [at] has=[has R1] files=[baks]] [list 0 {0 tb.sch} has=1 files=tb~.sch]

    if {$GUI && [winfo exists .toolbar.bFileReload]} {
        fresh ; del R1
        reset ; set ::RELOAD 1
        .toolbar.bFileReload invoke
        check "R5 the toolbar's Reload answered Yes: as File > Reload" \
            [list [llength $::ASKS] {*}[state R1]] [list 1 {0 tb.sch} has=1 mod=0 files=]
    } else {
        puts "skip: R5 the toolbar's Reload button is not on this arm"
    }
    if {$GUI} {
        fresh ; del R1
        reset ; set ::ANSWER ok
        # the reload key of the stock keys: Alt-s
        xschem callback .drw 2 400 300 115 0 0 8
        check "R6 the reload key answered OK: the bench as saved, the file gone" \
            [list boxes=[llength $::BOXES] {*}[state R1]] [list boxes=1 {0 tb.sch} has=1 mod=0 files=]
        fresh ; del R1
        reset ; set ::ANSWER cancel
        xschem callback .drw 2 400 300 115 0 0 8
        check "R7 the reload key answered Cancel: nothing changed" \
            [list boxes=[llength $::BOXES] {*}[state R1]] [list boxes=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    } else {
        puts "skip: R6-R7 the reload key asks through a box, with a display"
    }

    # one level down: the reload is of the block on screen; the bench above keeps its file
    fresh ; del V1
    down x1
    del R1
    check "R8.a the bench edited, the block edited one level down: two autosave files" \
        [list [at] files=[baks]] [list {1 blk.sch} "files=blk~.sch tb~.sch"]
    reset ; set ::RELOAD 1
    action_reload
    check "R8.b File > Reload inside the block answered Yes: the block as saved and its file gone; the\
           file of the bench above is left" \
        [list [state R1]] [list [list {1 blk.sch} has=1 mod=0 files=tb~.sch]]
    xschem go_back 0
    check "R8.c THE NEXT ACTION, the way up: the bench with its edit and its mark" \
        [state V1] [list {0 tb.sch} has=0 mod=1 files=tb~.sch]
}

# ---------------------------------------------------------------------------
# G -- what must not go
# ---------------------------------------------------------------------------
group G {
    # a file this window did not write: an earlier session's, beside a sheet edited with the
    # autosave off (the edit writes no file)
    fresh
    set ::autosave_backup 0
    wbin $TBB $EARLIER
    file mtime $TBB [expr {[clock seconds] - 50}]
    del R1
    set before [rbin $TBB]
    reset ; set ::RELOAD 1
    action_reload
    check "G1 File > Reload answered Yes beside an autosave file this window did not write (an earlier\
           session's): the file is left, byte for byte" \
        [list [at] has=[has R1] files=[baks] same=[expr {[file exists $TBB] && [rbin $TBB] eq $before}]] \
        [list {0 tb.sch} has=1 files=tb~.sch same=1]
    set ::autosave_backup 1

    if {$GUI} {
        # another tab went down from the bench with unsaved edits of its own. Since issue 2040
        # that tab keeps its bench (the file holds the second tab's sheet by then, and that tab
        # does not rely on it): the file goes with the sheet that was thrown away, and the
        # first tab's way up shows its own bench
        fresh ; del V1
        down x1
        xschem new_schematic create {} $TB 0
        del R1
        set mine [xschem get current_win_path]
        set asked [file_open no $OTHER]
        set g2 [list $asked [at] files=[baks]]
        xschem new_schematic switch .drw
        set counted [xschem get hierarchy_modified]
        xschem go_back 1
        check "G2 a second tab on the bench, edited, File > Open answered No there, while the first tab went\
               down from the bench with its own unsaved edits: the autosave file, which held the second tab's\
               sheet, goes with it; the first tab still counts its bench, and its way up shows it (V1 gone, R1 there)" \
            [list $g2 $counted [at] has=[has V1] has=[has R1] [xschem get modified]] \
            [list [list {save dialog} {0 other.sch} files=] 1 {0 tb.sch} has=0 has=1 1]
        xschem set_modify 0
        one_window

        # (pass 2) two tabs on the bench, both edited: one file, written by each in turn. What
        # the file is, is noted for every tab of this session that names it, so the tab that
        # did NOT write it last still knows it as this session's.
        fresh ; del V1
        set ::ANSWER ok                      ;# `Already open`: OK opens the second tab all the same
        xschem new_schematic create {} $TB 0
        set second [xschem get current_win_path]
        del R1
        reset ; set ::RELOAD 1
        action_reload
        set after_second [list second-tab=[expr {$second ne {.drw}}] files=[baks] [at] has-R1=[has R1]]
        xschem new_schematic switch .drw
        reset ; set ::RELOAD 1
        action_reload
        check "G3 two tabs on the bench, both edited, the second wrote the file last. The second's Reload Yes\
               leaves the file for the first; then the first's Reload Yes removes it (a guard: the file a\
               tab of this session wrote last is this session's, not something else's)" \
            [list $after_second files=[baks] [at] has-V1=[has V1]] \
            [list {second-tab=1 files=tb~.sch {0 tb.sch} has-R1=1} files= {0 tb.sch} has-V1=1]
        one_window
    } else {
        puts "skip: G2 G3 a second tab needs a display"
    }
}

# ---------------------------------------------------------------------------
# L -- (pass 2) THE LOAD THAT FOLLOWS THE ANSWER MUST HAVE GIVEN A SHEET. The rule of the issue:
# the file goes only when the user answered that the edits may go, the load that follows
# succeeded, and the file is still the one this window wrote. A reload of a sheet whose own
# file is gone or cannot be read gave an empty window: the autosave file is then the only
# copy of the sheet, and it stays. A name that cannot be opened at File > Open: the same.
# Since issue 1995 such a reload and such an open are REFUSED and the sheet stays in the window
# with its edits (tests/headless/test_unreadable_file_is_not_loaded_1995.tcl); the rows here
# go on reading the autosave file, which stays as before.
# ---------------------------------------------------------------------------
group L {
    fresh ; del R1
    file delete -force $TB
    reset ; set ::RELOAD 1
    action_reload
    check "L1 File > Reload answered Yes, the bench's own file GONE from the disk: the reload gives no sheet,\
           and the autosave file, the only copy of the sheet left, stays with the sheet in it" \
        [list files=[baks] file-has-V1=[bakhas V1] file-has-R1=[bakhas R1]] [list files=tb~.sch file-has-V1=1 file-has-R1=0]
    fresh ; del R1
    file attributes $TB -permissions 0000
    if {[file readable $TB]} {
        puts "skip: L2 the bench's file made unreadable (this user reads it all the same)"
    } else {
        reset ; set ::RELOAD 1
        action_reload
        check "L2 File > Reload answered Yes, the bench's own file cannot be READ: the autosave file stays" \
            [list files=[baks] file-has-V1=[bakhas V1] file-has-R1=[bakhas R1]] [list files=tb~.sch file-has-V1=1 file-has-R1=0]
    }
    file attributes $TB -permissions 0644
    # (pass 3) a file that opens and is no sheet: 0 bytes, what a save that failed on a full
    # disk leaves. The reload reads it, the window is empty: not a load that succeeded.
    fresh ; del R1
    set fd [open $TB w] ; close $fd
    reset ; set ::RELOAD 1
    action_reload
    check "L7 File > Reload answered Yes, the bench's own file on the disk with 0 bytes: the reload is refused\
           (issue 1995: the window was emptied), the sheet and its edit stay, and so does the autosave file" \
        [list has-V1=[has V1] has-R1=[has R1] mod=[xschem get modified] files=[baks] file-has-V1=[bakhas V1] file-has-R1=[bakhas R1]] \
        [list has-V1=1 has-R1=0 mod=1 files=tb~.sch file-has-V1=1 file-has-R1=0]
    if {$GUI} {
        # (pass 3) a note cannot outlive the load it was made for: a lone note (a typed command,
        # a script that stops between its two calls), then a load that asks nothing
        # Since issue 1994 File > Open inside a block asks about the edited bench above, so the
        # load that asks nothing is made here with the mark taken off the edited sheet by hand:
        # the file beside the bench is still the one this window wrote, and nothing is asked.
        fresh ; del R1
        xschem backup discard_note
        xschem set_modify 0
        set before [baks]
        set asked [file_open no $OTHER]
        check "L8 a lone `xschem backup discard_note` on the edited bench, then File > Open of another sheet with\
               no question put (the sheet reads unedited): no answer was given, the bench's file stays" \
            [list before=$before $asked [at] files=[baks]] [list before=tb~.sch dialog {0 other.sch} files=tb~.sch]
        fresh ; del R1
        file delete -force $TB
        reset ; set ::ANSWER ok
        xschem callback .drw 2 400 300 115 0 0 8
        check "L3 the reload key answered OK, the bench's file gone: the autosave file stays" \
            [list boxes=[llength $::BOXES] files=[baks] file-has-R1=[bakhas R1]] [list boxes=1 files=tb~.sch file-has-R1=0]
        fresh ; del R1
        file_open no [file join $scratch nosuch_1980.sch]
        check "L4 File > Open, No at `save file?`, then a name that cannot be opened (refused since issue 1995,\
               the bench and its edit stay in the window): the bench's autosave file stays, with the edit in it" \
            [list files=[baks] file-has-R1=[bakhas R1]] [list files=tb~.sch file-has-R1=0]
        set ::ANSWER cancel
        file_open no $TB
        check "L5 THE NEXT ACTION, File > Open of the bench answered No at `save file?` (the edits are still in\
               the window since issue 1995, so the question comes): the bench as saved, the edits the answer\
               dropped are not offered and their file is gone" \
            [list $::ASKS boxes=[llength $::BOXES] [at] has-R1=[has R1] files=[baks]] \
            [list {save dialog} boxes=0 {0 tb.sch} has-R1=1 files=]
        # kept as built (the reader's F8): an earlier session's edits TAKEN at the offer are this
        # window's from then on, and a reload answered Yes removes their file
        fresh $OTHER
        wbin $TBB $EARLIER
        file mtime $TBB [expr {[clock seconds] - 50}]
        set ::ANSWER yes
        file_open no $TB
        set took [list boxes=[llength $::BOXES] has-V1=[has V1] mod=[xschem get modified]]
        reset ; set ::RELOAD 1
        action_reload
        check "L6 an earlier session's edits taken with Yes at the offer, then File > Reload answered Yes: the\
               bench as saved, the file gone (kept as built)" \
            [list $took [at] has-V1=[has V1] files=[baks]] [list {boxes=1 has-V1=0 mod=1} {0 tb.sch} has-V1=1 files=]
    } else {
        puts "skip: L3-L6 L8 the reload key's box, File > Open and the offer need a display"
    }
}

# ---------------------------------------------------------------------------
# X -- (pass 2) THE FILE MUST STILL BE THE ONE THIS WINDOW WROTE. Another session (a real second
# xschem, still running) makes its first edit on the same bench: the file beside the bench is
# then that session's. This window's discard leaves it.
# ---------------------------------------------------------------------------
# a REAL second xschem on the same bench: it loads the sheet, deletes one device (its first edit
# writes the autosave file over this session's), says so in a flag file and stays alive.
# Returns its process number; stop_other ends it (it ends by itself after a minute).
proc other_session {inst} {
    set child [file join $::scratch child_1980.tcl]
    set flag  [file join $::scratch child_1980.flag]
    file delete -force $flag
    wfile $child "set ::autosave_backup 1
set no_recent_files 1
set ::XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir {$::netlist_dir}
xschem load {$::TB}
xschem unselect_all
xschem select instance $inst
xschem delete
set f \[open {$flag} w\] ; puts \$f \[xschem get modified\] ; close \$f
after 60000 {exit 0}
vwait ::forever_1980"
    set pid [exec [info nameofexecutable] --nogui -q --nolog --script $child >& [file join $::scratch child_1980.out] < /dev/null &]
    for {set i 0} {$i < 600 && ![file exists $flag]} {incr i} { after 100 }
    after 200
    return $pid
}
proc stop_other {pid} {
    catch {exec kill $pid}
    file delete -force [file join $::scratch child_1980.flag] [file join $::scratch child_1980.tcl] [file join $::scratch child_1980.out]
}
proc theirs_kept {theirs} { return [expr {$theirs ne {} && [file exists $::TBB] && [rbin $::TBB] eq $theirs}] }
group X {
    fresh ; del R1
    set pid [other_session V1]
    check "X0 another session (a second xschem, still running) made its first edit on the bench: the file\
           beside the bench holds THAT session's sheet now (V1 gone, R1 there)" \
        [list file-has-V1=[bakhas V1] file-has-R1=[bakhas R1]] [list file-has-V1=0 file-has-R1=1]
    set theirs {} ; catch {set theirs [rbin $TBB]}
    reset ; set ::RELOAD 1
    action_reload
    check "X1 File > Reload answered Yes in this window: its own edits go; the file with the OTHER session's\
           edits stays, byte for byte" \
        [list [at] has-R1=[has R1] mod=[xschem get modified] same=[theirs_kept $theirs]] \
        [list {0 tb.sch} has-R1=1 mod=0 same=1]
    stop_other $pid

    # (pass 3) the two older doors that removed by the path alone: File > Clear Schematic
    # (drop_owned_backup()) and the OK of a close's question (ask_drop_unsaved(), the level on
    # screen). The other session's file stays there too.
    fresh ; del R1
    set pid [other_session V1]
    set theirs {} ; catch {set theirs [rbin $TBB]}
    reset ; set ::SAVE no ; set ::ANSWER ok
    catch {xschem clear schematic}
    check "X3 File > Clear Schematic on the edited bench (No at `save file?`) after the other session replaced\
           the file: the sheet is cleared, the other session's file stays, byte for byte" \
        [list [expr {[file tail [xschem get schname]] ne {tb.sch}}] files=[baks] same=[theirs_kept $theirs]] \
        [list 1 files=tb~.sch same=1]
    stop_other $pid
    if {$GUI} {
        fresh $OTHER
        set ::ANSWER ok
        xschem new_schematic create {} $TB 0
        set t2 [xschem get current_win_path]
        del R1
        set pid [other_session V1]
        set theirs {} ; catch {set theirs [rbin $TBB]}
        reset ; set ::ANSWER ok
        catch {xschem new_schematic destroy $t2 {}}
        check "X2 a second tab on the bench, edited; the other session replaced the file; the tab is closed with\
               OK at `UNSAVED data: want to exit?`: the tab is gone, the other session's file stays, byte for byte" \
            [list second-tab=[expr {$t2 ne {.drw}}] asked=[string match {*UNSAVED data: want to exit?} [lindex $::BOXES end]] \
                  windows=[llength [xschem windows]] files=[baks] same=[theirs_kept $theirs]] \
            [list second-tab=1 asked=1 windows=1 files=tb~.sch same=1]
        stop_other $pid
        one_window
    } else {
        puts "skip: X2 a second tab and its close need a display"
    }
}

# ---------------------------------------------------------------------------
# J -- WHERE THIS ISSUE MEETS ISSUE 1974 (the autosave file and the save are written beside the
# cell and put in place; a Yes whose save did not happen stops the door)
# ---------------------------------------------------------------------------
group J {
    # THE NOTE OF WHAT THIS WINDOW WROTE IS OF THE FILE AS IT STANDS AFTER THE WRITE, on each
    # road write_backup() (src/save.c) has: a new file put in place (every write after the
    # first), a write in place (a folder that takes no new file), the bytes put into a file
    # that was there and was not this window's
    fresh ; del R1 ; del V1
    reset ; set ::RELOAD 1
    action_reload
    check "J5a two edits (the second write puts a new file in the first one's place), File > Reload answered\
           Yes: the autosave file is gone" [state R1] [list {0 tb.sch} has=1 mod=0 files=]

    fresh ; del R1
    file attributes $scratch -permissions 0555
    del V1
    file attributes $scratch -permissions 0755
    set held [list file-has-V1=[bakhas V1] parts=[llength [glob -nocomplain -directory $scratch .*.part]]]
    reset ; set ::RELOAD 1
    action_reload
    check "J5b the second edit made while the folder takes no new file (the autosave file is written in\
           place): the file holds that edit, and File > Reload answered Yes removes it" \
        [list $held {*}[state R1]] [list {file-has-V1=0 parts=0} {0 tb.sch} has=1 mod=0 files=]

    fresh
    wbin $TBB $EARLIER
    del R1
    set held [list file-has-V1=[bakhas V1] file-has-R1=[bakhas R1]]
    reset ; set ::RELOAD 1
    action_reload
    check "J5c a file an earlier session left beside the bench, then this window's first edit (its sheet goes\
           INTO that file): the file holds this window's sheet, and File > Reload answered Yes removes it" \
        [list $held {*}[state R1]] [list {file-has-V1=1 file-has-R1=0} {0 tb.sch} has=1 mod=0 files=]

    if {$GUI} {
        # Yes AT `save file?` WHOSE SAVE DID NOT HAPPEN IS NOT A No: the bench emptied, File >
        # Open, Yes, then No at `Save an empty sheet?` (asked of a hand, in a session a person
        # drives: the suites are started with --pipe, where it is not asked)
        fresh
        xschem select_all ; xschem delete ; xschem unselect_all
        set had [baks]
        set hadp [info exists ::cli_opt_pipe] ; if {$hadp} { set p0 $::cli_opt_pipe }
        set ::cli_opt_pipe 0
        set m [typed_mark_on]
        set ::ANSWER no
        set asked [file_open yes $OTHER]
        typed_mark_off $m
        if {$hadp} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
        check "J4 the bench emptied, File > Open, Yes at `save file?`, then No at `Save an empty sheet?`: the door\
               stops (no file dialog; the bench is in the window still, empty, with its mark), the saved file\
               is as it was, and the autosave file is still there: nobody said that the edits may go" \
            [list $had $asked boxes=[llength $::BOXES] \
                  empty-asked=[string match {*EMPTY*Write the empty sheet over the file?} [lindex $::BOXES 0]] \
                  [at] n=[xschem get instances] mod=[xschem get modified] files=[baks] saved=[expr {[rbin $TB] eq $::FILE0}]] \
            [list tb~.sch save boxes=1 empty-asked=1 {0 tb.sch} n=0 mod=1 files=tb~.sch saved=1]
        xschem undo
        check "J4.2 THE NEXT ACTION, u: the devices are back in that window, under its name" \
            [list [at] has-V1=[has V1] has-R1=[has R1]] [list {0 tb.sch} has-V1=1 has-R1=1]
        set ::ANSWER cancel
    } else {
        puts "skip: J4 J4.2 File > Open and `Save an empty sheet?` need a display"
    }
}

# put the boxes back and leave nothing behind
foreach p {ask_save alert_ load_file_dialog tk_messageBox} {
    rename ::$p {}
    if {[llength [info commands ::d1980_real_$p]]} { rename ::d1980_real_$p ::$p }
}
fresh
xschem set_modify 0
xschem clear force
foreach f [glob -nocomplain -directory $scratch *~*] { file delete -force $f }

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
