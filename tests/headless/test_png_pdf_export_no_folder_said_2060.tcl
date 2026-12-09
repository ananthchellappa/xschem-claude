# test_png_pdf_export_no_folder_said_2060.tcl -- issue 2060 (doc/claude/issues/2060-*.md):
#
#   `PNG Export` AND `PDF/PS Export` INTO A FOLDER THAT IS NOT THERE SAY SO. File > Image
#   export > `PNG Export` or `PDF/PS Export` with a name in a folder that is not there, or
#   that cannot be written, wrote nothing and said nothing. They now look at the folder before
#   they write, as the Selection entries do, and say the two sentences of the Selection
#   entries and of `SVG Export`: one in the Command window, a short one on the status line
#   (the standard error where there is no display). The print keys and `Hierarchical PDF/PS
#   Export` go through the same look. An export that can be written is written as before.
#
#   D*  PDF/PS Export: a folder that is not there, a folder that cannot be written, and the
#       way on the sentence names
#   G*  PNG Export (a display): the same
#   K*  the print keys and the hierarchy's export (a display)
#   F*  a name that is a folder
#   T*  what works, as before: the typed words into a folder that is there
#
# Rows read the files on disk, what the Command window and the status line were given, and
# the sheet's selection after the export. Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R10-M-fix.md.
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
set scratch [test_scratch export_2060]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set HAVE_PDF [expr {[auto_execok [lindex $::to_pdf 0]] ne {}}]
set ROOT [expr {![catch {exec id -u} uid] && $uid == 0}]

# THE FIXTURE: three devices apart; nothing of it is ever saved by a row.
set f [open [file join $scratch fx.sch] w]
puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}
C {devices/res.sym} -200 0 0 0 {name=R1 value=1k}
C {devices/res.sym} 0 0 0 0 {name=R2 value=2k}
C {devices/res.sym} 200 0 0 0 {name=R3 value=3k}
N -200 -30 0 -30 {lab=A}"
close $f
xschem load [file join $scratch fx.sch]

# what the Command window, the status line and the standard error are given
set ::told {} ; set ::errs {}
rename ::ciw_echo ::e2060_real_echo
proc ::ciw_echo {line {tag {}}} { lappend ::told [list $tag $line] ; catch {::e2060_real_echo $line $tag} ; return }
rename ::puts ::e2060_real_puts
proc ::puts {args} {
    if {[llength $args] == 2 && [lindex $args 0] eq {stderr}} { lappend ::errs [lindex $args 1] ; return }
    uplevel 1 [linsert $args 0 ::e2060_real_puts]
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
    if {![catch {llength $c} n] && $n == 2 && [lindex $c 0] eq {menu_action_logged}} { set c [lindex $c 1] }
    return [string trim $c]
}
# press the entry, the file dialog answered with `file`: {outcome told status errs}
proc press {label file} {
    set c [entry_cmd $label]
    if {$c eq {}} { return "no entry '$label'" }
    set ::told {} ; set ::errs {}
    catch {xschem statusmsg -hold {}}
    set r ok
    if {[catch {uplevel #0 [concat $c [list $file]]} e]} { set r "raised: $e" }
    return [list $r $::told [xschem get statusmsg] $::errs]
}
proc say {dir} { return "Nothing was written: the folder $dir is not there. Export again and choose another folder (export)" }
proc say_ro {file dir} { return "Nothing was written: $file cannot be written in $dir. Export again and choose another folder (export)" }
set SHORT "Nothing was written: the folder is not there (export)"
set SHORT_RO "Nothing was written: the file cannot be written there (export)"
# the standard error holds the sentence where there is no display, and nothing with one
proc errs_want {s} { return [expr {$::GUI ? {} : [list $s]}] }
proc pick {name} { xschem unselect_all; xschem select instance $name; return [xschem get lastsel] }
proc pnginfo {p} {
    if {![file exists $p]} { return none }
    set fd [open $p rb]; set t [read $fd 32]; close $fd
    if {[binary scan [string range $t 16 23] II w h] != 2} { return unreadable }
    return [expr {$w > 0 && $h > 0 ? {a picture} : {empty}}]
}
proc written {p} { return [expr {[file exists $p] && [file size $p] > 100}] }
set nodir [file join $scratch no_such_folder]
set ro [file join $scratch read_only_folder]
file mkdir $ro
set fd [open $ro/old.ps w]; puts -nonewline $fd {old}; close $fd
set fd [open $ro/old.png w]; puts -nonewline $fd {old}; close $fd

# ---- D: PDF/PS Export -----------------------------------------------------------------------
group D {
    pick R2
    set g0 $::draw_grid ; set m0 [xschem get modified]
    foreach {tag name} {pdf x.pdf ps x.ps} {
        set r [press {PDF/PS Export} $nodir/$name]
        check "D1.$tag PDF/PS Export of $name into a folder that is not there: nothing written, no folder made, and it is said once in the Command window's error colour, with the way on, and on the status line" \
            [list [lindex $r 0] [file exists $nodir] [lindex $r 1] [lindex $r 2] [lindex $r 3]] \
            [list ok 0 [list [list error [say $nodir]]] $SHORT [errs_want [say $nodir]]]
    }
    check "D1b the device selected before is still selected, the grid and the sheet's modified mark are as they were" \
        [list [xschem selected_set] $::draw_grid [xschem get modified]] [list {{R2}} $g0 $m0]
    # the way on: export again, another folder
    set r [press {PDF/PS Export} $scratch/again.ps]
    check "D2 the way on the sentence names, followed: the same entry with a folder that is there writes the file and says nothing" \
        [list [lindex $r 0] [written $scratch/again.ps] [lindex $r 1] [lindex $r 3]] {ok 1 {} {}}
    if {$HAVE_PDF} {
        set r [press {PDF/PS Export} $scratch/again.pdf]
        check "D2b and a PDF" [list [lindex $r 0] [written $scratch/again.pdf] [lindex $r 1]] {ok 1 {}}
    } else {
        puts "skip: D2b the PostScript to PDF converter is not on this machine"
    }
    if {$ROOT} {
        puts "skip: D3 D3b the administrator can write in any folder"
    } else {
        file attributes $ro -permissions 0555
        set r [press {PDF/PS Export} $ro/new.ps]
        set r2 [press {PDF/PS Export} $ro/old.ps]
        set old [file size $ro/old.ps]
        file attributes $ro -permissions 0755
        check "D3 a new name in a folder that cannot be written: nothing written, and it is said" \
            [list [lindex $r 0] [file exists $ro/new.ps] [lindex $r 1] [lindex $r 2]] \
            [list ok 0 [list [list error [say_ro new.ps $ro]]] $SHORT_RO]
        check "D3b a file that is there, in that folder (the file is put in place by a rename, which the folder refuses): the old file is as it was, and it is said" \
            [list [lindex $r2 0] $old [lindex $r2 1]] [list ok 3 [list [list error [say_ro old.ps $ro]]]]
        # a file that cannot be written, in a folder that can: the rename puts the new file in
        # its place, as it always did
        set fd [open $scratch/locked.ps w]; puts -nonewline $fd {old}; close $fd
        file attributes $scratch/locked.ps -permissions 0444
        set r [press {PDF/PS Export} $scratch/locked.ps]
        check "D4 a file that is there and cannot be written, in a folder that can: the export takes its place, as before, and nothing is said" \
            [list [lindex $r 0] [written $scratch/locked.ps] [lindex $r 1]] {ok 1 {}}
    }
    xschem unselect_all
}

# ---- G: PNG Export --------------------------------------------------------------------------
if {$GUI} {
    group G {
        pick R2
        set g0 $::draw_grid
        set r [press {PNG Export} $nodir/x.png]
        check "G1 PNG Export into a folder that is not there: nothing written, no folder made, and it is said once, with the way on, and on the status line" \
            [list [lindex $r 0] [file exists $nodir] [lindex $r 1] [lindex $r 2]] \
            [list ok 0 [list [list error [say $nodir]]] $SHORT]
        check "G1b the device selected before is still selected and the grid is as it was" \
            [list [xschem selected_set] $::draw_grid] [list {{R2}} $g0]
        set r [press {PNG Export} $scratch/again.png]
        check "G2 the way on, followed: the same entry with a folder that is there writes the picture and says nothing" \
            [list [lindex $r 0] [pnginfo $scratch/again.png] [lindex $r 1]] {ok {a picture} {}}
        if {$ROOT} {
            puts "skip: G3 G3b the administrator can write in any folder"
        } else {
            file attributes $ro -permissions 0555
            set r [press {PNG Export} $ro/new.png]
            set r2 [press {PNG Export} $ro/old.png]
            file attributes $ro -permissions 0755
            check "G3 a new name in a folder that cannot be written: nothing written, and it is said" \
                [list [lindex $r 0] [file exists $ro/new.png] [lindex $r 1] [lindex $r 2]] \
                [list ok 0 [list [list error [say_ro new.png $ro]]] $SHORT_RO]
            check "G3b a file that is there and can be written, in that folder: the picture is written over it, as before" \
                [list [lindex $r2 0] [pnginfo $ro/old.png] [lindex $r2 1]] {ok {a picture} {}}
            set fd [open $scratch/locked.png w]; puts -nonewline $fd {old}; close $fd
            file attributes $scratch/locked.png -permissions 0444
            set r [press {PNG Export} $scratch/locked.png]
            file attributes $scratch/locked.png -permissions 0644
            check "G4 a picture file that is there and cannot be written: it is as it was, and it is said" \
                [list [lindex $r 0] [file size $scratch/locked.png] [lindex $r 1] [lindex $r 2]] \
                [list ok 3 [list [list error [say_ro locked.png $scratch]]] $SHORT_RO]
        }
        xschem unselect_all
    }
    # ---- K: the print keys, the next press, the hierarchy -----------------------------------
    group K {
        rename ::save_file_dialog ::e2060_real_chooser
        proc ::save_file_dialog {args} { incr ::asked ; return $::answer }
        foreach {tag state name} {star 0 k.pdf ctrl-star 4 k.png} {
            set ::asked 0 ; set ::answer $nodir/$name ; set ::told {}
            xschem callback .drw 2 100 100 42 0 0 $state
            update
            check "K1.$tag the print key, the file dialog answered with a name in a folder that is not there: asked once, said once, nothing written" \
                [list $::asked $::told [file exists $nodir]] [list 1 [list [list error [say $nodir]]] 0]
            set ::asked 0 ; set ::answer $scratch/$name ; set ::told {}
            xschem callback .drw 2 100 100 42 0 0 $state
            update
            check "K2.$tag the next press of the key asks for a file again, and writes it" \
                [list $::asked $::told [expr {$name eq {k.pdf} && !$HAVE_PDF ? 1 : [file exists $scratch/$name]}]] {1 {} 1}
        }
        set ::asked 0 ; set ::told {}
        catch {xschem hier_psprint $nodir/h.pdf}
        check "K3 Hierarchical PDF/PS Export into a folder that is not there: said once, nothing written" \
            [list $::told [file exists $nodir]] [list [list [list error [say $nodir]]] 0]
        rename ::save_file_dialog {}
        rename ::e2060_real_chooser ::save_file_dialog
    }
} else {
    puts "skip: G1-G3b K1-K3 a PNG picture is drawn through the display, and the keys and the file dialog need one"
}

# ---- F: a name that is a folder -------------------------------------------------------------
group F {
    proc listing {d} { return [lsort [glob -nocomplain -tails -directory $d *]] }
    set kinds {pdf {PDF/PS Export} ps {PDF/PS Export}}
    if {$GUI} { lappend kinds png {PNG Export} } else { puts "skip: F1.png a PNG picture is drawn through the display" }
    foreach {e label} $kinds {
        set d $scratch/isfolder.$e
        file mkdir $d
        set l0 [listing $scratch]
        set r [press $label $d]
        check "F1.$e $label onto a name that is a folder: nothing is written in the folder or beside it, and it is said once, with the way on" \
            [list [lindex $r 0] [listing $d] [expr {[listing $scratch] eq $l0}] [lindex $r 1] [lindex $r 2]] \
            [list ok {} 1 [list [list error [say_ro isfolder.$e $scratch]]] $SHORT_RO]
    }
}

# ---- L: the session log (run with --logdir) -------------------------------------------------
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
if {$GUI && $LOG ne {} && [file exists $LOG]} {
    group L {
        proc logsize {} { return [file size $::LOG] }
        proc logsince {n} { set fd [open $::LOG r] ; seek $fd $n ; set t [split [string trimright [read $fd]] \n] ; close $fd ; return $t }
        rename ::save_file_dialog ::e2060_real_chooser2
        proc ::save_file_dialog {args} { return $::answer }
        # the entry as the menu runs it, its logging wrapper included
        set m .menubar.file.im_exp ; set i [$m index {PNG Export}]
        set ::answer $nodir/l.png ; set n0 [logsize]
        catch {$m invoke $i} ; update
        check "L1 a PNG Export that wrote nothing is in the session log as one comment that names the file, not as the pick's own words" \
            [logsince $n0] [list "# nothing was written: export to $nodir/l.png"]
        set ::answer $scratch/l.png ; set n0 [logsize]
        catch {$m invoke $i} ; update
        check "L2 a PNG Export that wrote its picture is in the log as the pick's own words, as before" \
            [list [logsince $n0] [pnginfo $scratch/l.png]] [list [list {xschem print png_view}] {a picture}]
        rename ::save_file_dialog {}
        rename ::e2060_real_chooser2 ::save_file_dialog
    }
} else {
    puts "skip: L1 L2 the session log is read with a display and --logdir"
}

# ---- T: what works, as before ---------------------------------------------------------------
group T {
    xschem unselect_all
    set ::told {} ; set ::errs {}
    catch {xschem print ps $scratch/t.ps}
    check "T1 the typed `xschem print ps` into a folder that is there writes the file and says nothing" \
        [list [written $scratch/t.ps] $::told $::errs] {1 {} {}}
    set ::told {} ; set ::errs {}
    catch {xschem print pdf $nodir/t.pdf}
    check "T2 the typed `xschem print pdf` into a folder that is not there: nothing written, and it is said too" \
        [list [file exists $nodir] $::told $::errs] [list 0 [list [list error [say $nodir]]] [errs_want [say $nodir]]]
    if {$GUI} {
        set ::told {}
        catch {xschem print png $scratch/t.png}
        check "T3 the typed `xschem print png` into a folder that is there writes the picture and says nothing" \
            [list [pnginfo $scratch/t.png] $::told] {{a picture} {}}
    } else {
        puts "skip: T3 a PNG picture is drawn through the display"
    }
    check "T4 the look itself (export_refused): a folder that is there answers 0, one that is not there 1, for a picture and for a PostScript file" \
        [list [export_refused $scratch/new.png] [export_refused $nodir/new.png] [export_refused $scratch/new.ps 1] \
              [export_refused $nodir/new.ps 1]] {0 1 0 1}
}

rename ::puts {} ; rename ::e2060_real_puts ::puts
rename ::ciw_echo {} ; rename ::e2060_real_echo ::ciw_echo
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
