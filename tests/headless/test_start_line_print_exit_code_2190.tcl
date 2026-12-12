# test_start_line_print_exit_code_2190.tcl -- issue 2190 (doc/claude/issues/2190-*.md):
#
#   A PRINT OF THE START LINE THAT WROTE NOTHING ENDS WITH 1, AND ITS SENTENCE GOES WHERE THE
#   STANDARD ERROR GOES. `xschem -q --pdf --plotfile <a folder that is not there>/a.pdf <sheet>`
#   in a makefile (both outputs sent to files) gave no line on either stream and exit 0, with
#   a window and with `--nogui`: a makefile could not learn that no file was written.
#
#   E*  with `--nogui`: the code and the sentence, for each print and each cause
#   K*  the codes that stay: a file that was written 0, a print with no sheet 1, a netlist
#       with an error 10
#   G*  with a window
#   X*  a start line that asks a print and names a sheet that is not there: one line, no box,
#       no file, 1; a start line that asks no print is as it was (its box, its code)
#   L*  a netlist run by `--command` or `--script` after the print does not take the print's
#       1 away; a later command that fails gives its own code
#   S*  the session after the print, and a print typed in a session: as before
#
# Each row starts a second xschem as a start line does and reads its exit status from the
# process (`timed out`: not ended within the row's 20 s; `timeout -k 5` ended it). Seen red on
# the code before the cure: doc/claude/left_1915_batch/receipts/R12-M-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
# the tree's own generator of sheets (row X5)
set GEN [file normalize [file join [file dirname [info script]] .. .. xschem_library generators schematicgen.tcl]]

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

set scratch [test_scratch start_exit_2190]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set ROOT [expr {![catch {exec id -u} uid] && $uid == 0}]
set fx [file join $scratch fx.sch]
set f [open $fx w]
puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}
C {devices/res.sym} -200 0 0 0 {name=R1 value=1k}
C {devices/res.sym} 0 0 0 0 {name=R2 value=2k}"
close $f
# a sheet whose netlist has an error: two devices on the same place
set fe [file join $scratch fe.sch]
set f [open $fe w]
puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}
C {devices/res.sym} 0 0 0 0 {name=R1 value=1k}
C {devices/res.sym} 0 0 0 0 {name=R2 value=2k}"
close $f
set cwd [file join $scratch cwd] ; file mkdir $cwd
set okd [file join $scratch ok] ; file mkdir $okd
set nodir [file join $scratch nowhere]
set rod [file join $scratch ro] ; file mkdir $rod
file attributes $rod -permissions 0555

# a second xschem, started in a folder of its own. form `mk`: as a makefile starts it (the
# input from nowhere, both outputs into files, no --pipe); `pipe`: with --pipe, which stands
# for a start on a terminal (the outputs are kept). {exit status, the lines of its standard
# error that are a print's sentence}; `timed out`: not ended within `lim` seconds
proc startline {form lim args} {
    set out [file join $::scratch sl.out] ; set err [file join $::scratch sl.err]
    if {$form eq {pipe}} { set args [linsert $args 0 --pipe] }
    set rc 0
    if {[catch {exec sh -c {cd "$1" && shift && exec "$@"} sh $::cwd timeout -k 5 $lim [info nameofexecutable] \
                    {*}$args < /dev/null > $out 2> $err} e opts]} {
        set ec [dict get $opts -errorcode]
        set rc [expr {[lindex $ec 0] eq {CHILDSTATUS} ? [lindex $ec 2] : "raised: $e"}]
    }
    if {$rc in {124 137}} { set rc {timed out} }
    set said {}
    set fd [open $err r]
    foreach l [split [read $fd] \n] {
        if {[regexp {^can not open file: } $l]} {
            # the SVG writer's own older line: put first, whichever of the two the C library
            # let through first (a standard error sent to a file is buffered)
            set said [linsert $said 0 $l]
        } elseif {[regexp {^Nothing was written|^Nothing was done|can not do a png export|can't do a print|^LATER} $l]} {
            lappend said $l
        } elseif {$form eq {mk} && [string trim $l] ne {} && ![info exists other]} {
            # a makefile's log holds the print's lines alone: any other line is named (the first)
            set other "OTHER: [string range $l 0 90]"
        }
    }
    if {[info exists other]} { lappend said $other }
    close $fd
    set fd [open $out r] ; set o [read $fd] ; close $fd
    if {[regexp {Nothing was written} $o]} { lappend said "ON THE STANDARD OUTPUT" }
    return [list $rc $said]
}
proc say {dir} { return "Nothing was written: the folder $dir is not there. Export again and choose another folder (export)" }
proc say_ro {name dir} { return "Nothing was written: $name cannot be written in $dir. Export again and choose another folder (export)" }
# the SVG writer's own older line, said before the sentence (svg_draw(), svgdraw.c)
proc cno {file} { return "can not open file: $file" }
# those of `names` that a PostScript file holds as a text of its own (`(name)` on a line)
proc ps_names {p names} {
    if {![file exists $p]} { return {no file} }
    set fd [open $p r] ; set d [split [read $fd] \n] ; close $fd
    set r {}
    foreach n $names { if {[lsearch -exact $d "($n)"] >= 0} { lappend r $n } }
    return $r
}
proc say_full {name} { return "Nothing was written: the write into $name did not end well. Check that the folder is there, that it can be written and that the device has room, then export again (export)" }
proc say_sheet {file} { return "Nothing was written: the sheet $file is not there or cannot be read. Check its name and the folder xschem is started in (export)" }
set FULL [expr {[file exists /dev/full] && [file type /dev/full] eq {characterSpecial} && [file writable /dev/full]}]
set NOPNG "xschem: can not do a png export if no X11 present / Xserver running (check if DISPLAY set)."
set NOSHEET "xschem: can't do a print without a filename"
set Q {-q --norecent --nolog}

# ---- E: with --nogui ---------------------------------------------------------------------------
group E {
    set r [startline mk 20 --nogui {*}$Q --pdf --plotfile [file join $nodir a.pdf] $fx]
    check "E1 `--nogui -q --pdf --plotfile <a folder that is not there>/a.pdf <sheet>` as a makefile starts it: exit 1, and the sentence is in the file the standard error was sent to, once" \
        [list $r [file exists $nodir]] [list [list 1 [list [say $nodir]]] 0]
    set r [startline pipe 20 --nogui {*}$Q --pdf --plotfile [file join $nodir a.pdf] $fx]
    check "E2 the same with the outputs kept (a start on a terminal): exit 1, the sentence once" \
        $r [list 1 [list [say $nodir]]]
    set r [startline mk 20 --nogui {*}$Q --svg --plotfile [file join $nodir a.svg] $fx]
    check "E3 `--svg` into a folder that is not there: exit 1, the same sentence, once, after the SVG writer's own older line" \
        $r [list 1 [list [cno [file join $nodir a.svg]] [say $nodir]]]
    set r [startline mk 20 --nogui {*}$Q --png --plotfile [file join $okd a.png] $fx]
    check "E4 `--png` without a display writes no picture: exit 1, and the line that says so" \
        [list $r [file exists [file join $okd a.png]]] [list [list 1 [list $NOPNG]] 0]
    if {!$ROOT} {
        set r [startline mk 20 --nogui {*}$Q --pdf --plotfile [file join $rod a.pdf] $fx]
        set r2 [startline mk 20 --nogui {*}$Q --svg --plotfile [file join $rod a.svg] $fx]
        check "E5 a file that cannot be written (a folder without the right to write): exit 1 and the sentence, for `--pdf` and for `--svg`" \
            [list $r $r2] [list [list 1 [list [say_ro a.pdf $rod]]] [list 1 [list [cno [file join $rod a.svg]] [say_ro a.svg $rod]]]]
    } else {
        puts "skip: E5 a folder without the right to write stops nobody who runs as root"
    }
    if {$FULL} {
        set r [startline mk 20 --nogui {*}$Q --svg --plotfile /dev/full $fx]
        check "E6 `--svg` onto a device with no room left (/dev/full), where no writer says a word: exit 1, and one line of the start line that names the file" \
            [list $r [file type /dev/full]] [list [list 1 [list [say_full /dev/full]]] characterSpecial]
    } else {
        puts "skip: E6 this machine has no /dev/full to write on"
    }
}

# ---- K: the codes that stay --------------------------------------------------------------------
group K {
    set r {}
    foreach {opt name} {--pdf k.pdf --pdf k.ps --svg k.svg} {
        set p [file join $okd $name]
        lappend r [startline mk 20 --nogui {*}$Q $opt --plotfile $p $fx] [expr {[file exists $p] && [file size $p] > 100}]
    }
    check "K1 a print that wrote its file ends with 0 and leaves the file its standard error was sent to empty (PDF, PostScript, SVG)" \
        $r {{0 {}} 1 {0 {}} 1 {0 {}} 1}
    set r [startline pipe 20 --nogui {*}$Q --pdf --plotfile [file join $okd none.pdf]]
    set r2 [startline mk 20 --nogui {*}$Q --pdf --plotfile [file join $okd none.pdf]]
    check "K2 a print with no sheet named ends with 1 as before; its line reaches a makefile's standard error too" \
        [list $r $r2] [list [list 1 [list $NOSHEET]] [list 1 [list $NOSHEET]]]
    set nl [file join $scratch nl] ; file mkdir $nl
    set r [startline mk 20 --nogui {*}$Q -n -o $nl $fe]
    set r2 [startline mk 20 --nogui {*}$Q -n -o $nl --pdf --plotfile [file join $okd e.pdf] $fe]
    set r3 [startline mk 20 --nogui {*}$Q -n -o $nl --pdf --plotfile [file join $nodir e.pdf] $fe]
    check "K3 a netlist with an error ends with 10 as before: alone, with a print that wrote its file, and with a print that wrote nothing (the sentence is said)" \
        [list $r $r2 [file exists [file join $okd e.pdf]] $r3] [list {10 {}} {10 {}} 1 [list 10 [list [say $nodir]]]]
    set r [startline mk 20 --nogui {*}$Q -n -o $nl --pdf --plotfile [file join $nodir f.pdf] $fx]
    check "K4 a netlist without an error and a print that wrote nothing: 1" $r [list 1 [list [say $nodir]]]
}

# ---- G: with a window --------------------------------------------------------------------------
if {$GUI} {
    group G {
        set r {}
        foreach {opt name} {--pdf g.pdf --svg g.svg} {
            lappend r [startline mk 20 {*}$Q $opt --plotfile [file join $nodir $name] $fx]
        }
        check "G1 with a window, as a makefile starts it, into a folder that is not there: exit 1 and the sentence once, for `--pdf` and `--svg`" \
            $r [list [list 1 [list [say $nodir]]] [list 1 [list [cno [file join $nodir g.svg]] [say $nodir]]]]
        set r [startline mk 20 {*}$Q --png --plotfile [file join $nodir g.png] $fx]
        check "G1p the same for `--png`: exit 1 and the sentence once" $r [list 1 [list [say $nodir]]]
        set r {}
        foreach {opt name} {--pdf h.pdf --svg h.svg} {
            set p [file join $okd $name]
            lappend r [startline mk 20 {*}$Q $opt --plotfile $p $fx] [expr {[file exists $p] && [file size $p] > 100}]
        }
        check "G2 with a window, a print that wrote its file ends with 0 and leaves the makefile's log empty (`--pdf`, `--svg`)" \
            $r {{0 {}} 1 {0 {}} 1}
        set p [file join $okd h.png]
        set r [startline mk 20 {*}$Q --png --plotfile $p $fx]
        check "G2p the same for `--png`: 0, the picture written, the makefile's log empty" \
            [list $r [expr {[file exists $p] && [file size $p] > 100}]] {{0 {}} 1}
        if {!$ROOT} {
            set old [file join $scratch old.png]
            set f [open $old w] ; puts $f old ; close $f
            file attributes $old -permissions 0444
            set r [startline mk 20 {*}$Q --png --plotfile $old $fx]
            check "G3 `--png` onto a file that cannot be written: exit 1 and the sentence; the file is as it was" \
                [list $r [file size $old]] [list [list 1 [list [say_ro old.png $scratch]]] 4]
        } else {
            puts "skip: G3 a file without the right to write stops nobody who runs as root"
        }
        if {$FULL} {
            set r [startline mk 20 {*}$Q --png --plotfile /dev/full $fx]
            check "G4 with a window, `--png` onto a device with no room left: exit 1 and the start line's one line" \
                [list $r [file type /dev/full]] [list [list 1 [list [say_full /dev/full]]] characterSpecial]
        } else {
            puts "skip: G4 this machine has no /dev/full to write on"
        }
    }
} else {
    puts "skip: G1 G2 G3 G4 the start line's print with a window needs a display"
}

# ---- X: a sheet that is not there --------------------------------------------------------------
set nosheet [file join $scratch not_there.sch]
group X {
    set r {} ; set files {}
    foreach {opt name} {--pdf x.pdf --svg x.svg --png x.png} {
        lappend r [startline mk 20 --nogui {*}$Q $opt --plotfile [file join $okd $name] $nosheet]
        lappend files [file exists [file join $okd $name]]
    }
    check "X1 `--nogui -q --pdf|--svg|--png --plotfile <file> <a sheet that is not there>` as a makefile starts it: exit 1, one line that names the sheet and what to check, and no file (it printed an empty sheet and ended with 0)" \
        [list $r $files] [list [list [list 1 [list [say_sheet $nosheet]]] [list 1 [list [say_sheet $nosheet]]] [list 1 [list [say_sheet $nosheet]]]] {0 0 0}]
    set r [startline mk 20 --nogui {*}$Q --pdf --plotfile [file join $okd xr.pdf] not_there.sch]
    check "X1b a name given without a folder is said with the folder the start is in" \
        [list $r [file exists [file join $okd xr.pdf]]] [list [list 1 [list [say_sheet [file join $cwd not_there.sch]]]] 0]
    if {!$ROOT} {
        set dark [file join $scratch dark.sch]
        file copy -force $fx $dark ; file attributes $dark -permissions 0000
        set r [startline mk 20 --nogui {*}$Q --pdf --plotfile [file join $okd xd.pdf] $dark]
        check "X1c a sheet that is there and cannot be read counts as not there: the same line, 1, no file" \
            [list $r [file exists [file join $okd xd.pdf]]] [list [list 1 [list [say_sheet $dark]]] 0]
        catch {file attributes $dark -permissions 0644}
    } else {
        puts "skip: X1c a sheet without the right to read stops nobody who runs as root"
    }
    if {$GUI} {
        set r {} ; set files {}
        foreach {opt name} {--png xw.png --pdf xw.pdf} {
            lappend r [startline mk 20 {*}$Q $opt --plotfile [file join $okd $name] $nosheet]
            lappend files [file exists [file join $okd $name]]
        }
        check "X2 the same with a window (`--png`, `--pdf`): no box to stand at, exit 1 within the row's bound, the line once, no file" \
            [list $r $files] [list [list [list 1 [list [say_sheet $nosheet]]] [list 1 [list [say_sheet $nosheet]]]] {0 0}]
        # a start line that asks NO print and has neither -q nor -n: the box `Unable to open
        # file` comes as before. The start's own --tcl looks for the box and ends the start
        # with a code of its own. (With -q this row stood at the box too, until issue 2238:
        # such a start says its one line and ends with 1; its rows are in
        # test_start_line_three_things_2238.tcl)
        set note [file join $scratch box.txt] ; file delete -force $note
        set look [string map [list @NOTE@ $note] {proc t2190_look {n} {
            if {[llength [info commands winfo]] && [winfo exists .alert]} {
                set f [open {@NOTE@} w] ; puts $f box ; close $f ; exit 5
            }
            if {$n > 150} { exit 6 }
            after 100 [list t2190_look [incr n]]
        } ; after 100 {t2190_look 0}}]
        set r [startline mk 20 --norecent --nolog --tcl $look $nosheet]
        check "X3 a start line with a window, without `-q` and `-n`, that asks NO print and names a sheet that is not there stands at its box, as before (the start's own `--tcl` sees the box and ends it with 5)" \
            [list [lindex $r 0] [file exists $note]] {5 1}
    } else {
        puts "skip: X2 X3 a sheet that is not there with a window needs a display"
    }
    # sheets that ARE there, by names the load takes: they print as before the round
    if {[file exists $GEN]} {
        set p [file join $okd gen.ps]
        set r [startline mk 20 --nogui {*}$Q --pdf --plotfile $p "${GEN}(inv)"]
        check "X5 a sheet a generator makes (`schematicgen.tcl(inv)`) prints as before the round: exit 0, nothing said, and the file holds the sheet (its two transistors' names)" \
            [list $r [ps_names $p {m1 m2}]] {{0 {}} {m1 m2}}
    } else {
        puts "skip: X5 X7 the tree's generator xschem_library/generators/schematicgen.tcl is not there"
    }
    set p [file join $okd blank.ps] ; set p2 [file join $okd tab.ps]
    set r [startline mk 20 --nogui {*}$Q --pdf --plotfile $p "$fx "]
    set r2 [startline mk 20 --nogui {*}$Q --pdf --plotfile $p2 "$fx\t"]
    check "X6 a sheet's name with a blank or a tab after it (the load trims it) prints as before the round: exit 0, nothing said, the sheet" \
        [list $r [ps_names $p {R1 R2}] $r2 [ps_names $p2 {R1 R2}]] {{0 {}} {R1 R2} {0 {}} {R1 R2}}
    if {$GUI} {
        set p [file join $okd genw.ps] ; set p2 [file join $okd blankw.ps]
        set r {skipped} ; set n {m1 m2}
        if {[file exists $GEN]} {
            set r [startline mk 20 {*}$Q --pdf --plotfile $p "${GEN}(inv)"] ; set n [ps_names $p {m1 m2}]
        }
        set r2 [startline mk 20 {*}$Q --pdf --plotfile $p2 "$fx "]
        check "X7 the same two with a window (`--pdf`): exit 0, nothing said, the sheet" \
            [list $r $n $r2 [ps_names $p2 {R1 R2}]] [list [expr {[file exists $GEN] ? {0 {}} : {skipped}}] {m1 m2} {0 {}} {R1 R2}]
    } else {
        puts "skip: X7 a sheet the load takes, printed with a window, needs a display"
    }
    set r [startline mk 20 --nogui {*}$Q $nosheet]
    check "X4 `--nogui -q <a sheet that is not there>` with NO print, as a makefile starts it: one line of its own and 1 (issue 2238; before: exit 0 and nothing in the log), and nothing of a print is said" \
        [list [lindex $r 0] [llength [lindex $r 1]] [string match {Nothing was done: the sheet *} [lindex [lindex $r 1] 0]]] {1 1 1}
}

# ---- L: a netlist after the print ---------------------------------------------------------------
group L {
    set nl2 [file join $scratch nl2] ; file mkdir $nl2
    set sc [file join $scratch later.tcl]
    set f [open $sc w] ; puts $f {xschem netlist} ; close $f
    set r [startline mk 20 --nogui {*}$Q --pdf --plotfile [file join $nodir l.pdf] -o $nl2 --command {xschem netlist} $fx]
    set r2 [startline mk 20 --nogui {*}$Q --pdf --plotfile [file join $nodir l.pdf] -o $nl2 --script $sc $fx]
    check "L1 a print that wrote nothing, then a good netlist by `--command` or by `--script`: the print's 1 is kept (the netlist set the code to 0)" \
        [list $r $r2 [file exists [file join $nl2 fx.spice]]] [list [list 1 [list [say $nodir]]] [list 1 [list [say $nodir]]] 1]
    set p [file join $okd l.pdf]
    set r [startline mk 20 --nogui {*}$Q --pdf --plotfile $p -o $nl2 --command {xschem netlist} $fx]
    check "L2 a print that wrote its file, then a good netlist: 0, nothing said" \
        [list $r [file exists $p]] {{0 {}} 1}
    set r [startline mk 20 --nogui {*}$Q --pdf --plotfile [file join $nodir l.pdf] -o $nl2 --command {xschem netlist} $fe]
    check "L3 a print that wrote nothing, then a netlist with an error: the later command's own code, 10" \
        $r [list 10 [list [say $nodir]]]
}

# ---- S: the session after the print, and a print typed in a session ---------------------------
group S {
    if {$GUI} {
        # without -q the window stays: the start line's own --command says a line on the
        # standard error and ends the session a moment later with a code of its own
        set r [startline mk 20 --norecent --nolog --pdf --plotfile [file join $nodir s.pdf] $fx \
                   --command {puts stderr LATER ; after 1000 {exit 7}}]
        check "S1 without `-q`, as a makefile starts it: the sentence is said once, the session goes on and ends with the code its own `--command` gives; what the session says after the print goes where it went before (nowhere)" \
            $r [list 7 [list [say $nodir]]]
    } else {
        puts "skip: S1 a session that stays after the print needs a display"
    }
    xschem load $fx
    set a1 [list [catch {xschem print ps [file join $nodir t.ps]} e] $e]
    set a2 [list [catch {xschem print ps [file join $okd t.ps]} e] $e]
    check "S2 a print typed in a session answers as before, empty, when nothing was written and when the file was; and it leaves no mark of the start line behind" \
        [list $a1 $a2 [file exists [file join $okd t.ps]] [info exists ::export_start_line]] {{0 {}} {0 {}} 1 0}
}
catch {file attributes $rod -permissions 0755}
check "Z1 the starts left nothing in the folder they ran in" [lsort [glob -nocomplain -tails -directory $cwd * .?*]] {..}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
