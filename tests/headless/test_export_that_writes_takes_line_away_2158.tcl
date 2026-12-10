# test_export_that_writes_takes_line_away_2158.tcl -- issue 2158 (doc/claude/issues/2158-*.md):
#
#   AN EXPORT THAT WRITES ITS FILE TAKES THE LINE `Nothing was written` AWAY. After a refused
#   export the status line holds `Nothing was written: the folder is not there (export)`. The
#   same entry again with a good name wrote the file, and the status line went on saying that
#   nothing was written until the pointer moved into the sheet. An export that writes now
#   takes the line down when it is an export's own line that stands in this tab's record
#   (export_wrote, src/action_registry.tcl); a sentence of another door stays.
#
#   C*  each kind of export after a refused one
#   D*  what stays: another door's sentence; a refused export again
#   W*  two tabs: each tab's record (with a display)
#
# Rows read the status line's record (`xschem get statusmsg`) and, with a display, the label
# itself. Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R11-Y-fix.md.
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
set scratch [test_scratch export_line_2158]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set HAVE_PDF [expr {[auto_execok [lindex $::to_pdf 0]] ne {}}]

set fx [file join $scratch fx.sch]
set f [open $fx w]
puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}
C {devices/res.sym} -200 0 0 0 {name=R1 value=1k}
C {devices/res.sym} 0 0 0 0 {name=R2 value=2k}"
close $f
xschem load $fx

rename ::puts ::e2158_real_puts
proc ::puts {args} {
    if {[llength $args] == 2 && [lindex $args 0] eq {stderr}} { return }
    uplevel 1 [linsert $args 0 ::e2158_real_puts]
}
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
# press the entry, the file dialog answered with `file`; the pointer is not moved
proc press {label file} {
    set c [entry_cmd $label]
    if {$c eq {}} { return "no entry '$label'" }
    if {[catch {uplevel #0 [concat $c [list $file]]} e]} { return "raised: $e" }
    return ok
}
# what the status line says: its record, and with a display the label of the window
proc line {} {
    set rec [string trim [xschem get statusmsg]]
    if {!$::GUI} { return $rec }
    set lab [string trim [[xschem get top_path].statusbar.1 cget -text]]
    return [expr {$lab eq $rec ? $rec : "record <$rec> label <$lab>"}]
}
proc written {p} { return [expr {[file exists $p] && [file size $p] > 100}] }
set SHORT "Nothing was written: the folder is not there (export)"
set nodir [file join $scratch no_such_folder]
set kinds [list ps {PDF/PS Export}]
if {$GUI} { lappend kinds png {PNG Export} svg {SVG Export} } else { puts "skip: C1.png C1.svg C2 a picture is drawn through the display" }

# ---- C: an export that writes, right after one that was refused ------------------------------
group C {
    foreach {e label} $kinds {
        catch {xschem statusmsg { }}
        set r0 [press $label [file join $nodir x.$e]]
        set l0 [line]
        set r1 [press $label [file join $scratch c1.$e]]
        check "C1.$e `$label` into a folder that is not there says so on the status line; the same entry again with a good name, the pointer not moved: the file is written and the line is gone" \
            [list $r0 $l0 $r1 [written [file join $scratch c1.$e]] [line]] [list ok $SHORT ok 1 {}]
    }
    if {$GUI} {
        catch {xschem statusmsg { }}
        press {PNG Export} [file join $nodir x.png]
        set l0 [line]
        set r1 [press {PDF/PS Export} [file join $scratch c2.ps]]
        check "C2 the refused export a picture, the one that writes a PostScript file: the line is an export's own and goes" \
            [list $l0 $r1 [line]] [list $SHORT ok {}]
    }
    if {$HAVE_PDF} {
        catch {xschem statusmsg { }}
        press {PDF/PS Export} [file join $nodir x.pdf]
        set l0 [line]
        set r1 [press {PDF/PS Export} [file join $scratch c3.pdf]]
        check "C3 a PDF that is written takes it away too" [list $l0 $r1 [written [file join $scratch c3.pdf]] [line]] [list $SHORT ok 1 {}]
    } else {
        puts "skip: C3 the PostScript to PDF converter is not on this machine"
    }
    catch {xschem statusmsg { }}
    press {PDF/PS Export} [file join $nodir x.ps]
    set l0 [line]
    set a [list [catch {xschem print ps [file join $scratch c4.ps]} e] $e]
    check "C4 the typed `xschem print ps` that writes takes it away, and answers as before" [list $l0 $a [line]] [list $SHORT {0 {}} {}]
}

# ---- D: what stays ---------------------------------------------------------------------------
group D {
    catch {xschem statusmsg -hold {Toggle Case: read-only}}
    set r [press {PDF/PS Export} [file join $scratch d1.ps]]
    check "D1 a sentence of another door stands on the status line: an export that writes leaves it" \
        [list $r [written [file join $scratch d1.ps]] [line]] {ok 1 {Toggle Case: read-only}}
    catch {xschem statusmsg -hold {Nothing was written: the netlist folder is not there (netlist)}}
    set r [press {PDF/PS Export} [file join $scratch d2.ps]]
    check "D2 so does a line that begins the same and is not an export's" \
        [list $r [line]] {ok {Nothing was written: the netlist folder is not there (netlist)}}
    catch {xschem statusmsg { }}
    press {PDF/PS Export} [file join $nodir x.ps]
    set r [press {PDF/PS Export} [file join $nodir y.ps]]
    check "D3 a refused export after a refused one: the line stands" [list $r [line]] [list ok $SHORT]
    press {PDF/PS Export} [file join $scratch d3.ps]
    set r [press {PDF/PS Export} [file join $nodir z.ps]]
    check "D4 and a refused export after one that wrote says it again" [list $r [line]] [list ok $SHORT]
    catch {xschem statusmsg { }}
    set r [press {PDF/PS Export} [file join $scratch d5.ps]]
    check "D5 an export that writes with nothing on the status line leaves it empty" [list $r [line]] {ok {}}
    if {[file exists /dev/full]} {
        catch {xschem statusmsg { }}
        press {PDF/PS Export} [file join $nodir x.ps]
        set l0 [line]
        set a [list [catch {xschem print svg /dev/full} e] $e]
        set l1 [line]
        set b [list [catch {xschem print svg [file join $scratch d6.svg]} e] $e]
        check "D6 an SVG export onto a device that is full (`/dev/full`) wrote nothing: the line stands; the same word with a good name writes its file and takes the line away" \
            [list $l0 $a $l1 $b [written [file join $scratch d6.svg]] [line]] [list $SHORT {0 {}} $SHORT {0 {}} 1 {}]
    } else {
        puts "skip: D6 this machine has no /dev/full"
    }
}

# ---- W: two tabs ------------------------------------------------------------------------------
if {$GUI && $::tabbed_interface} {
    group W {
        catch {xschem statusmsg { }}
        set w0 [xschem get current_win_path]
        press {PDF/PS Export} [file join $nodir w.ps]
        set l0 [line]
        file copy -force $fx [file join $scratch fx2.sch]
        xschem new_schematic create {} [file join $scratch fx2.sch]
        update
        set w1 [xschem get current_win_path]
        set r [press {PDF/PS Export} [file join $scratch w1.ps]]
        set l1 [line]
        xschem new_schematic switch $w0
        update
        set l2 [line]
        set r2 [press {PDF/PS Export} [file join $scratch w2.ps]]
        check "W1 the line stands in the tab where the export was refused; an export that writes in another tab leaves that tab's line empty and the first tab's line as it was; one that writes in the first tab takes it away" \
            [list [expr {$w0 ne $w1}] $l0 $r $l1 $l2 $r2 [line]] [list 1 $SHORT ok {} $SHORT ok {}]
        catch {xschem new_schematic destroy $w1 {}}
        update
    }
} else {
    puts "skip: W1 tabs exist only with a display"
}

rename ::puts {} ; rename ::e2158_real_puts ::puts
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
