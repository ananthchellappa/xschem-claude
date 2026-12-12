# test_start_line_three_things_2238.tcl -- issue 2238 (doc/claude/issues/2238-*.md):
#
#   THREE THINGS OF THE START LINE, AS A MAKEFILE STARTS IT.
#   (1) `--png` or `--svg` with a window and NO `--plotfile` never ended and wrote nothing:
#       it writes `plot.png` / `plot.svg` in the folder xschem was started in, and with `-q`
#       it ends.
#   (2) A start line with `-n`, or with `-q` and nothing that runs after the load, that asks
#       no print and names a sheet that is not there stood at the box `Unable to open file`
#       (with a window) or ended with no word (without a display: 0 with `-q`, 1 with `-n`):
#       one line where the standard error goes, 1, no box.
#   (3) Without a display `--svg` left the sheet's graphs out and said nothing: one sentence
#       with their count, where the standard error goes; the file is written and the code is 0.
#
#   P*  (1), with a window
#   S*  (2), without a display and with a window; what stays (a script or a command after the
#       load, a start with neither `-q` nor `-n`, sheets that are there)
#   C*  a start whose standard input, output or error is CLOSED (`<&-`, `>&-`, `2>&-`): the
#       netlist's bytes, the lines, the print with a display, the session log, `--pipe`
#   G*  (3): the five library sheets the limit was measured on, a sheet without a graph, one
#       graph, no `--plotfile`, a write that fails, a start with a window
#
# Each row starts a second xschem as a start line does, in a folder of the suite's own, and
# reads its exit status from the process (`timed out`: not ended within the row's bound;
# `timeout -k 5` ended it). Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R12-XA-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set EX [file normalize [file join [file dirname [info script]] .. .. xschem_library examples]]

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

set scratch [test_scratch start_line_2238]
# S2238_GROUPS=<letters>: run only those groups (a hand's knob for a run against the code
# before, where group P waits at its bound six times); the groups left out are named
set ONLY [expr {[info exists ::env(S2238_GROUPS)] ? [split $::env(S2238_GROUPS) {}] : {P S C G}}]
foreach g {P S C G} { if {$g ni $ONLY} { puts "skip: group $g left out by S2238_GROUPS" } }
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set ROOT [expr {![catch {exec id -u} uid] && $uid == 0}]
set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set GRAPH {B 2 %d -400 %d -100 {flags=graph y1=0 y2=2 ypos1=0 ypos2=2 divy=5 subdivy=1 unity=1 x1=0 x2=1e-06 divx=5 subdivx=1 node="" color="" dataset=-1 unitx=1 logx=0 logy=0}}
proc spit {p t} { set f [open $p w] ; puts $f $t ; close $f ; return $p }
# two devices, no graph
set fx [spit [file join $scratch fx.sch] "$HEAD
C {devices/res.sym} -200 0 0 0 {name=R1 value=1k}
C {devices/res.sym} 0 0 0 0 {name=R2 value=2k}"]
# the same with one graph, and with two
set fg1 [spit [file join $scratch fg1.sch] "$HEAD
[format $GRAPH 100 500]
C {devices/res.sym} -200 0 0 0 {name=R1 value=1k}
C {devices/res.sym} 0 0 0 0 {name=R2 value=2k}"]
set fg2 [spit [file join $scratch fg2.sch] "$HEAD
[format $GRAPH 100 500]
[format $GRAPH 600 1000]
C {devices/res.sym} -200 0 0 0 {name=R1 value=1k}
C {devices/res.sym} 0 0 0 0 {name=R2 value=2k}"]
set nosheet [file join $scratch not_there.sch]
set cwd [file join $scratch cwd] ; file mkdir $cwd
set okd [file join $scratch ok] ; file mkdir $okd
set nodir [file join $scratch nowhere]
set rod [file join $scratch ro] ; file mkdir $rod
file attributes $rod -permissions 0555

# a second xschem, started in the folder `dir`. form `mk`: as a makefile starts it (the input
# from nowhere, both outputs into files, no --pipe); `pipe`: with --pipe, which stands for a
# start on a terminal (the outputs are kept). {exit status, the lines of its standard error
# that are the start line's own}; `timed out`: not ended within `lim` seconds. With `mk` a
# makefile's log holds those lines alone: any other line is named (the first)
proc startline_in {dir form lim args} {
    set out [file join $::scratch sl.out] ; set err [file join $::scratch sl.err]
    if {$form eq {pipe}} { set args [linsert $args 0 --pipe] }
    set rc 0
    if {[catch {exec sh -c {cd "$1" && shift && exec "$@"} sh $dir timeout -k 5 $lim [info nameofexecutable] \
                    {*}$args < /dev/null > $out 2> $err} e opts]} {
        set ec [dict get $opts -errorcode]
        set rc [expr {[lindex $ec 0] eq {CHILDSTATUS} ? [lindex $ec 2] : "raised: $e"}]
    }
    if {$rc in {124 137}} { set rc {timed out} }
    return [list $rc [sl_said $form $out $err]]
}
# the start line's own lines in the two files a start's outputs went to
proc sl_said {form out err} {
    set said {}
    set fd [open $err r]
    foreach l [split [read $fd] \n] {
        if {[regexp {^Nothing was |^No netlist was written|was written without the sheet's } $l]} {
            lappend said $l
        } elseif {$form eq {mk} && [string trim $l] ne {} && ![info exists other]} {
            set other "OTHER: [string range $l 0 90]"
        }
    }
    if {[info exists other]} { lappend said $other }
    close $fd
    set fd [open $out r] ; set o [read $fd] ; close $fd
    if {[regexp {Nothing was |No netlist was written|was written without the sheet's } $o]} { lappend said "ON THE STANDARD OUTPUT" }
    return $said
}
proc startline {form lim args} { return [startline_in $::cwd $form $lim {*}$args] }
# as `startline_in <dir> mk`, with the streams named in `closed` (in, out, err) CLOSED, as a
# recipe's `<&-`, `>&-`, `2>&-` close them, in place of sent to nowhere or into a file. The
# close is made by the `sh` that BECOMES the program, after `timeout`: a tool between a
# redirection that closes a stream and the program may hand the stream on as /dev/null (see
# doc/claude/TEST_LESSONS.md), and the rows would then close nothing. Row C0 proves the
# helper on every run. A start that was ended by a signal (an abort) answers `ended by
# <signal>` for its status
proc closed_start {dir closed lim prog args} {
    set out [file join $::scratch slc.out] ; set err [file join $::scratch slc.err]
    close [open $out w] ; close [open $err w]
    set redir [expr {{in} in $closed ? {<&-} : {</dev/null}}]
    append redir [expr {{out} in $closed ? { >&-} : { >"$O"}}]
    append redir [expr {{err} in $closed ? { 2>&-} : { 2>"$E"}}]
    set rc 0
    if {[catch {exec sh -c {cd "$1" && O="$2" E="$3" && export O E && shift 3 && exec "$@"} sh $dir $out $err \
                    timeout -k 5 $lim sh -c "exec \"\$@\" $redir" sh $prog {*}$args < /dev/null 2> [file join $::scratch slc.sh]} e opts]} {
        set ec [dict get $opts -errorcode]
        switch -- [lindex $ec 0] {
            CHILDSTATUS { set rc [lindex $ec 2] }
            CHILDKILLED { set rc "ended by [lindex $ec 2]" }
            default { set rc "raised: [string range $e 0 60]" }
        }
    }
    if {$rc in {124 137}} { set rc {timed out} }
    if {$rc == 134} { set rc {ended by SIGABRT} }
    return [list $rc [sl_said mk $out $err]]
}
proc startline_closed {dir closed lim args} { return [closed_start $dir $closed $lim [info nameofexecutable] {*}$args] }
# what a file holds, trimmed
proc slurp {p} { set fd [open $p r] ; set d [read $fd] ; close $fd ; return [string trim $d] }
# the lines of the session logs in a folder that are a start line's own words (said for the
# standard error) and not a command or a comment; and whether a log there holds `probe`
proc log_strangers {dir} {
    set n 0
    foreach f [glob -nocomplain -directory $dir *] {
        foreach l [split [slurp $f] \n] {
            if {[regexp {^Nothing was |^No netlist was written|was written without the sheet's |^xschem: can not } $l]} { incr n }
        }
    }
    return $n
}
proc log_holds {dir probe} {
    foreach f [glob -nocomplain -directory $dir *] { if {[lsearch -exact [split [slurp $f] \n] $probe] >= 0} { return 1 } }
    return 0
}
# the one file a netlist folder holds: {its size in bytes, its first line}
proc netlist_of {dir} {
    set l [glob -nocomplain -directory $dir *]
    if {[llength $l] != 1} { return "[llength $l] files" }
    set fd [open [lindex $l 0] rb] ; set d [read $fd] ; close $fd
    return [list [string length $d] [lindex [split $d \n] 0]]
}
# what a file holds: a PNG picture with a drawing, an SVG and the names of the sheet's two
# devices in it, or what else
proc what {p} {
    if {![file exists $p]} { return {no file} }
    set fd [open $p rb] ; set d [read $fd] ; close $fd
    if {[string range $d 0 7] eq "\x89PNG\r\n\x1a\n"} {
        binary scan [string range $d 16 23] II w h
        return [expr {$w > 100 && $h > 100 && [string length $d] > 3000 ? {png with a drawing} : "png ${w}x${h} [string length $d] bytes"}]
    }
    if {[string match {*<svg*</svg>*} $d]} {
        set names {}
        foreach n {R1 R2} { if {[regexp ">$n<" $d]} { lappend names $n } }
        return [expr {[llength $names] ? "svg with $names" : "svg without a device's name ([string length $d] bytes)"}]
    }
    return "[string length $d] bytes"
}
# how many `<image` elements an SVG file holds (a graph is one; so is a picture of the sheet)
proc images {p} {
    if {![file exists $p]} { return {no file} }
    set fd [open $p r] ; set d [read $fd] ; close $fd
    return [regexp -all {<image } $d]
}
# how many graphs a sheet's file holds
proc graphs_of {p} {
    set fd [open $p r] ; set d [read $fd] ; close $fd
    return [regexp -all -line {^B 2 .*flags=graph} $d]
}
proc say_sheet {file} { return "Nothing was done: the sheet $file is not there or cannot be read. Check its name and the folder xschem is started in (start line)" }
proc say_net {file} { return "No netlist was written: the sheet $file is not there or cannot be read. Check its name and the folder xschem is started in (start line)" }
proc say_graphs {file n} {
    return "$file was written without the sheet's $n graph[expr {$n == 1 ? {} : {s}}]: a graph is drawn only where there is a display. Print it again from a start with a display (no --nogui, no -x) to have [expr {$n == 1 ? {it} : {them}}] in the picture (export)"
}
set Q {-q --norecent --nolog}
# a look the start's own --tcl makes for a box or a dialog: it ends the start with 5 when a
# toplevel whose title or path matches is up (and leaves a note), with 6 when none came
proc look_for {pattern note} {
    return [string map [list @NOTE@ $note @PAT@ $pattern] {proc t2238_look {n} {
        if {[llength [info commands winfo]]} {
            foreach w [concat [winfo children .] .alert] {
                if {![winfo exists $w] || [winfo toplevel $w] ne $w} { continue }
                if {[string match {@PAT@} $w] || [string match {@PAT@} [wm title $w]]} {
                    set f [open {@NOTE@} w] ; puts $f "[wm title $w]" ; close $f ; exit 5
                }
            }
        }
        if {$n > 100} { exit 6 }
        after 100 [list t2238_look [incr n]]
    } ; after 100 {t2238_look 0}}]
}

# ---- P: (1) --png and --svg with a window and no --plotfile -------------------------------------
if {$GUI && {P} in $ONLY} {
    group P {
        set d1 [file join $scratch p1] ; file mkdir $d1
        set r [startline_in $d1 mk 25 {*}$Q --png $fx]
        check "P1 `-q --png <sheet>` with a window and no `--plotfile`, as a makefile starts it: xschem ends with 0, `plot.png` is in the folder it was started in and holds a drawing, and the makefile's log is empty" \
            [list $r [what [file join $d1 plot.png]] [lsort [glob -nocomplain -tails -directory $d1 *]]] [list {0 {}} {png with a drawing} plot.png]
        set d2 [file join $scratch p2] ; file mkdir $d2
        set r [startline_in $d2 mk 25 {*}$Q --svg $fx]
        check "P2 `-q --svg <sheet>` the same: ends with 0, `plot.svg` in the start folder holds the sheet (its devices' names), nothing else is written there" \
            [list $r [what [file join $d2 plot.svg]] [lsort [glob -nocomplain -tails -directory $d2 *]]] [list {0 {}} {svg with R1 R2} plot.svg]
        # the session's own export on that start, by --command: the start line's file is that
        # export, byte for byte
        set d3 [file join $scratch p3] ; file mkdir $d3
        set q [file join $scratch p3_session.svg]
        set r [startline_in $d3 pipe 25 {*}$Q --svg --command "update; xschem print svg {$q}" $fx]
        set same {a file is missing}
        if {[file exists $q] && [file exists [file join $d3 plot.svg]]} {
            set fd [open $q rb] ; set a [read $fd] ; close $fd
            set fd [open [file join $d3 plot.svg] rb] ; set b [read $fd] ; close $fd
            set same [expr {$a eq $b ? {same bytes} : {other bytes}}]
        }
        check "P3 with the outputs kept (a start on a terminal): `plot.svg` is byte for byte the export the session itself makes on that start" \
            [list $r $same] [list {0 {}} {same bytes}]
        # without -q the window stays: the start's own --command ends it a moment later with
        # a code of its own, which only a session that went on past the print can do
        set d4 [file join $scratch p4] ; file mkdir $d4
        set r [startline_in $d4 mk 25 --norecent --nolog --png $fx --command {after 1500 {exit 7}}]
        check "P4 without `-q` the file is written and the window stays (the session is ended by the start line's own `--command`, with that command's code)" \
            [list $r [what [file join $d4 plot.png]]] [list {7 {}} {png with a drawing}]
        if {!$ROOT} {
            set r [startline_in $rod mk 25 {*}$Q --png $fx]
            set r2 [startline_in $rod mk 25 {*}$Q --svg $fx]
            # (one line each: the SVG writer's own older line `can not open file` is not said
            # beside the sentence on this road)
            check "P5 started in a folder that cannot be written: exit 1 and ONE line, the sentence of a print that wrote nothing, which names `plot.png` / `plot.svg` and the folder" \
                [list $r $r2 [glob -nocomplain -directory $rod *]] \
                [list [list 1 [list "Nothing was written: plot.png cannot be written in $rod. Export again and choose another folder (export)"]] \
                      [list 1 [list "Nothing was written: plot.svg cannot be written in $rod. Export again and choose another folder (export)"]] {}]
        } else {
            puts "skip: P5 a folder without the right to write stops nobody who runs as root"
        }
        # a plot.png that is already in the start folder is written over, as the print
        # without a display writes over its plot.svg (the second half of the row, a pin)
        set d8 [file join $scratch p8] ; file mkdir $d8
        spit [file join $d8 plot.png] {a file of the row's own}
        spit [file join $d8 plot.svg] {a file of the row's own}
        set r [startline_in $d8 mk 25 {*}$Q --png $fx]
        set w1 [what [file join $d8 plot.png]]
        set r2 [startline_in $d8 mk 25 --nogui {*}$Q --svg $fx]
        check "P8 a `plot.png` that is already in the start folder is written over (exit 0, the picture); so is a `plot.svg` by the print without a display, as before" \
            [list $r $w1 $r2 [what [file join $d8 plot.svg]]] [list {0 {}} {png with a drawing} {0 {}} {svg with R1 R2}]
        # Controls. On the code before, P3, P4, P5 and P8 are red for P1's reason alone (the
        # start never ends there), so what each names beyond "the start ends" was not seen by
        # itself. Each control is the same start WITH `--plotfile`, where the start ended
        # before too: it shows that what the row names is what a named file already did (the
        # controls are green on the code before; the new road gives `plot.*` the same)
        set d3c [file join $scratch p3c] ; file mkdir $d3c
        set q [file join $scratch p3c_session.svg] ; set pc [file join $okd p3c.svg]
        set r [startline_in $d3c pipe 25 {*}$Q --svg --plotfile $pc --command "update; xschem print svg {$q}" $fx]
        set same {a file is missing}
        if {[file exists $q] && [file exists $pc]} {
            set fd [open $q rb] ; set a [read $fd] ; close $fd
            set fd [open $pc rb] ; set b [read $fd] ; close $fd
            set same [expr {$a eq $b ? {same bytes} : {other bytes}}]
        }
        set pc4 [file join $okd p4c.png]
        set r4 [startline_in $d3c mk 25 --norecent --nolog --png --plotfile $pc4 $fx --command {after 1500 {exit 7}}]
        check "P3c P4c controls of P3 and P4 with `--plotfile`: the named SVG is byte for byte the session's own export; without `-q` the named picture is written and the window stays (the start's `--command` ends it with its code)" \
            [list $r $same $r4 [what $pc4]] [list {0 {}} {same bytes} {7 {}} {png with a drawing}]
        set pc8 [file join $okd p8c.png] ; set pc8s [file join $okd p8c.svg]
        spit $pc8 {a file of the row's own} ; spit $pc8s {a file of the row's own}
        set r [startline_in $d3c mk 25 {*}$Q --png --plotfile $pc8 $fx]
        set r2 [startline_in $d3c mk 25 {*}$Q --svg --plotfile $pc8s $fx]
        check "P8c a control of P8 with `--plotfile`: a named file that is already there is written over, the picture and the SVG (exit 0, nothing said)" \
            [list $r [what $pc8] $r2 [what $pc8s]] [list {0 {}} {png with a drawing} {0 {}} {svg with R1 R2}]
        if {!$ROOT} {
            set r [startline_in $d3c mk 25 {*}$Q --png --plotfile [file join $rod named.png] $fx]
            set r2 [startline_in $d3c mk 25 {*}$Q --svg --plotfile [file join $rod named.svg] $fx]
            check "P5c a control of P5 with `--plotfile` into the folder that cannot be written: exit 1 and the same sentence with the name given (the SVG writer's older line stands beside it there, as issue 2190's rows pin)" \
                [list $r [lindex $r2 0] [lsearch -inline -glob [lindex $r2 1] {Nothing was written:*}] [glob -nocomplain -directory $rod *]] \
                [list [list 1 [list "Nothing was written: named.png cannot be written in $rod. Export again and choose another folder (export)"]] \
                      1 "Nothing was written: named.svg cannot be written in $rod. Export again and choose another folder (export)" {}]
        } else {
            puts "skip: P5c a folder without the right to write stops nobody who runs as root"
        }
        set d6 [file join $scratch p6] ; file mkdir $d6
        set r [startline_in $d6 mk 25 {*}$Q --png --plotfile [file join $okd named.png] $fx]
        check "P6 a pin: with `--plotfile` the name given is written and no `plot.png` comes into the start folder" \
            [list $r [what [file join $okd named.png]] [glob -nocomplain -directory $d6 *]] [list {0 {}} {png with a drawing} {}]
        # --pdf with a window and no --plotfile asks for a name in a dialog, as before
        set d7 [file join $scratch p7] ; file mkdir $d7
        set note [file join $scratch p7.txt] ; file delete $note
        set r [startline_in $d7 mk 25 {*}$Q --pdf --tcl [look_for {Select destination file} $note] $fx]
        check "P7 a pin: `--pdf` with a window and no `--plotfile` still asks for a name in the dialog `Select destination file` (the start's own `--tcl` sees it and ends the start with 5), and writes nothing by itself" \
            [list [lindex $r 0] [file exists $note] [glob -nocomplain -directory $d7 *]] {5 1 {}}
    }
} elseif {{P} in $ONLY} {
    puts "skip: P1 P2 P3 P3c P4 P4c P5 P5c P6 P7 P8 P8c a print with a window needs a display"
}

# ---- S: (2) -q or -n, no print, a sheet that is not there -----------------------------------------
if {{S} in $ONLY} { group S {
    set r [startline mk 20 --nogui {*}$Q $nosheet]
    check "S1 `--nogui -q <a sheet that is not there>` with no print, as a makefile starts it: exit 1, and one line in the file the standard error was sent to names the sheet with its whole path and what to check" \
        $r [list 1 [list [say_sheet $nosheet]]]
    set nd [file join $scratch net1] ; file mkdir $nd
    set r [startline mk 20 --nogui {*}$Q -n -o $nd $nosheet]
    check "S2 `--nogui -q -n -o <folder> <a sheet that is not there>`: exit 1, the line says that no netlist was written, and the folder holds none" \
        [list $r [glob -nocomplain -directory $nd *]] [list [list 1 [list [say_net $nosheet]]] {}]
    set r [startline pipe 20 --nogui {*}$Q $nosheet]
    check "S3 the first with the outputs kept (a start on a terminal): exit 1, the line once" \
        $r [list 1 [list [say_sheet $nosheet]]]
    set r [startline mk 20 --nogui --norecent --nolog -n -o $nd $nosheet]
    check "S4 `-n` without `-q`: the start ended with 1 before too; it says the line now" \
        [list $r [glob -nocomplain -directory $nd *]] [list [list 1 [list [say_net $nosheet]]] {}]
    if {!$ROOT} {
        set unread [spit [file join $scratch unread.sch] "$HEAD\nC {devices/res.sym} 0 0 0 0 {name=R1 value=1k}"]
        file attributes $unread -permissions 0000
        set r [startline mk 20 --nogui {*}$Q $unread]
        check "S5 a sheet that is there and cannot be read: the same line, 1" $r [list 1 [list [say_sheet $unread]]]
        file attributes $unread -permissions 0644
    } else {
        puts "skip: S5 a file without the right to read stops nobody who runs as root"
    }
    # what stays
    set nd2 [file join $scratch net2] ; file mkdir $nd2
    set r [startline mk 20 --nogui {*}$Q $fx]
    set r2 [startline mk 30 --nogui {*}$Q -n -o $nd2 $fx]
    check "S6 a pin: a sheet that IS there: `-q` ends with 0 and `-q -n` with 0 and its netlist, and the makefile's log is empty both times" \
        [list $r $r2 [lsort [glob -nocomplain -tails -directory $nd2 *]]] [list {0 {}} {0 {}} fx.spice]
    # sheets that ARE there, by names the load takes (a sheet a generator makes, a name with
    # a blank after it): netlisted as before, nothing said
    set GEN [file normalize [file join [file dirname [info script]] .. .. xschem_library generators schematicgen.tcl]]
    set nd3 [file join $scratch net3] ; file mkdir $nd3
    set nd4 [file join $scratch net4] ; file mkdir $nd4
    set r [startline mk 30 --nogui {*}$Q -n -o $nd3 "${GEN}(inv)"]
    set r2 [startline mk 30 --nogui {*}$Q -n -o $nd4 "$fx "]
    check "S6b a pin: `-q -n` on a sheet a generator makes (`schematicgen.tcl(inv)`) and on a name with a blank after it: each ends with 0 and writes its netlist, and nothing is said" \
        [list [file exists $GEN] $r [llength [glob -nocomplain -directory $nd3 *]] $r2 [lsort [glob -nocomplain -tails -directory $nd4 *]]] [list 1 {0 {}} 1 {0 {}} fx.spice]
    set r [startline mk 20 --nogui {*}$Q $nosheet --command "exit \[expr {\[xschem get schname\] eq {$nosheet} ? 7 : 8}\]"]
    set scr [spit [file join $scratch s7.tcl] "exit \[expr {\[xschem get schname\] eq {$nosheet} ? 9 : 8}\]"]
    set r2 [startline mk 20 --nogui {*}$Q $nosheet --script $scr]
    check "S7 a pin: a start line whose `--command` or `--script` runs after the load is as it was: the command and the script run on the empty sheet of that name (each ends the start with its own code), and no line is said" \
        [list $r $r2] [list {7 {}} {9 {}}]
    # where the standard error went is kept for such a start line (for the one line above):
    # a program the start leaves running must not hold a makefile's log open after xschem
    # has ended. The start's own --tcl leaves `sleep 25` behind; the makefile's pipe is
    # closed long before that (the bound is 15 s; a pipe held open would take the 25).
    # What S12 and S12b can see: a program left by `--tcl`, without a display, the outputs
    # into `2>&1 | cat`. Neither sees a start on a display, a program the print itself
    # starts, or a closed stream (group C). S12 is a pin of this issue's own close-on-exec
    # (green on the code before, which kept nothing for `-q`); S12b is red there
    set t0 [clock milliseconds]
    set rc [catch {exec sh -c {cd "$1" && shift && "$@" 2>&1 < /dev/null | cat} sh $cwd timeout -k 5 60 [info nameofexecutable] \
                --nogui {*}$Q --tcl {exec sleep 25 &} $fx} piped]
    set took [expr {[clock milliseconds] - $t0}]
    check "S12 a start line with `-q` whose `--tcl` leaves a program running, its outputs into a pipe (`2>&1 | cat`): the pipe is closed when xschem ends, not when that program does" \
        [list $rc [string trim $piped] [expr {$took < 15000 ? {closed with xschem} : "held open $took ms"}]] {0 {} {closed with xschem}}
    # the same for a start line with a print, which kept the standard error since issue 2190
    # (there the pipe was held until the program ended)
    set p12 [file join $okd s12.ps] ; file delete $p12
    set t0 [clock milliseconds]
    set rc [catch {exec sh -c {cd "$1" && shift && "$@" 2>&1 < /dev/null | cat} sh $cwd timeout -k 5 60 [info nameofexecutable] \
                --nogui {*}$Q --tcl {exec sleep 25 &} --pdf --plotfile $p12 $fx} piped]
    set took [expr {[clock milliseconds] - $t0}]
    check "S12b the same start with a print (`--pdf --plotfile <file>`): the file is written and the pipe is closed when xschem ends" \
        [list $rc [string trim $piped] [file exists $p12] [expr {$took < 15000 ? {closed with xschem} : "held open $took ms"}]] {0 {} 1 {closed with xschem}}
    if {$GUI} {
        set note [file join $scratch s8.txt] ; file delete $note
        set r [startline mk 25 {*}$Q --tcl [look_for .alert $note] $nosheet]
        check "S8 with a window, `-q <a sheet that is not there>`: no box `Unable to open file` to stand at (the start's own `--tcl` looks for it), exit 1, the line once" \
            [list $r [file exists $note]] [list [list 1 [list [say_sheet $nosheet]]] 0]
        file delete $note
        set r [startline mk 25 --norecent --nolog -n -o $nd --tcl [look_for .alert $note] $nosheet]
        check "S9 with a window, `-n` without `-q`: no box, exit 1, the line that no netlist was written" \
            [list $r [file exists $note] [glob -nocomplain -directory $nd *]] [list [list 1 [list [say_net $nosheet]]] 0 {}]
        file delete $note
        set r [startline mk 25 --norecent --nolog --tcl [look_for .alert $note] $nosheet]
        check "S10 a pin: a start line with a window and neither `-q` nor `-n` stands at its box `Unable to open file`, as before (the start's own `--tcl` sees the box and ends it with 5)" \
            [list $r [file exists $note]] [list {5 {}} 1]
        file delete $note
        set r [startline mk 25 {*}$Q --tcl [look_for .alert $note] $nosheet --command {after 3000 {exit 7}}]
        check "S11 a pin: with a window, `-q` and a `--command` after the load: the box comes as before (the look ends the start with 5)" \
            [list $r [file exists $note]] [list {5 {}} 1]
    } else {
        puts "skip: S8 S9 S10 S11 a start line with a window needs a display"
    }
} }

# ---- C: a start whose standard input, output or error is CLOSED --------------------------------
# main() keeps where the standard error went (for the print since issue 2190, for -q and -n
# since this issue). Kept with a plain dup() it took the number of a closed standard input or
# output, and the later close of it closed xschem's own descriptor 0 or 1: the next file
# xschem opened took that number, a netlist came out EMPTY with exit 0, and with a display
# the start aborted. Every netlist row reads the file's BYTES against the run with all three
# streams open: a row that reads the exit code alone is green over an empty netlist
if {{C} in $ONLY} { group C {
    set arms [expr {$GUI ? {nodisplay --nogui display {}} : {nodisplay --nogui}}]
    # the helper itself: a stand-in started as xschem is (the same `timeout`, the same close)
    # says which of its descriptors 0, 1, 2 it finds closed
    set standin [spit [file join $scratch fdlook.sh] "#!/bin/sh\ns=\nfor fd in 0 1 2; do if \[ -e /proc/\$\$/fd/\$fd \]; then s=\"\$s open\"; else s=\"\$s closed\"; fi; done\necho \$s > \"\$1\""]
    file attributes $standin -permissions 0755
    set got {} ; set exp {}
    foreach {how want} {{} {open open open} in {closed open open} out {open closed open} err {open open closed} {in out} {closed closed open} {in out err} {closed closed closed}} {
        set note [file join $scratch c0.txt] ; close [open $note w]
        closed_start $cwd $how 20 $standin $note
        lappend got [list $how [slurp $note]]
        lappend exp [list $how $want]
    }
    check "C0 the helper closes what it names: a stand-in started as these rows start xschem finds its standard input, output and error closed exactly where the row says so (a machine whose tools hand /dev/null on in place of a closed stream is red here, not green in the rows below)" \
        $got $exp
    foreach {fmt tag} {-s spice -t tedax} {
        foreach {arm flag} $arms {
            set ref [file join $scratch c_${tag}_${arm}_0] ; file mkdir $ref
            set r0 [startline_closed $cwd {} 30 {*}$flag -n $fmt {*}$Q -o $ref $fx]
            set want [netlist_of $ref]
            set got {} ; set exp {} ; set i 0
            foreach how {in out {in out} err} {
                set d [file join $scratch c_${tag}_${arm}_[incr i]] ; file mkdir $d
                set r [startline_closed $cwd $how 30 {*}$flag -n $fmt {*}$Q -o $d $fx]
                lappend got [list $how [lindex $r 0] [netlist_of $d]]
                lappend exp [list $how 0 $want]
            }
            check "C1.$tag.$arm `-n $fmt -q -o <folder> <sheet>` [expr {$arm eq {display} ? {with a display} : {without a display}}], with the standard input closed (`<&-`), the output closed (`>&-`), both, and the error closed (`2>&-`): each ends with 0 and its netlist has the size and the first line of the run with all three open (which is not empty)" \
                [list $r0 [expr {[string is integer -strict [lindex $want 0]] && [lindex $want 0] > 50}] $got] [list {0 {}} 1 $exp]
        }
    }
    foreach {arm flag} $arms {
        set got {} ; set exp {}
        foreach how {in out {in out}} {
            lappend got [list $how [startline_closed $cwd $how 25 {*}$flag {*}$Q $nosheet]]
            lappend exp [list $how [list 1 [list [say_sheet $nosheet]]]]
        }
        set nd5 [file join $scratch c_net_$arm] ; file mkdir $nd5
        lappend got [list n.in [startline_closed $cwd in 25 {*}$flag {*}$Q -n -o $nd5 $nosheet]]
        lappend exp [list n.in [list 1 [list [say_net $nosheet]]]]
        check "C2.$arm `-q <a sheet that is not there>` [expr {$arm eq {display} ? {with a display} : {without a display}}], with the standard input closed, the output closed, both (and `-q -n` with the input closed): exit 1 AND the one line arrives where the standard error went" \
            $got $exp
    }
    set got {} ; set exp {}
    foreach how {in out} {
        set p [file join $okd c3_[lindex $how 0].svg] ; file delete $p
        lappend got [list $how [startline_closed $cwd $how 30 --nogui {*}$Q --svg --plotfile $p $fg1] [what $p]]
        lappend exp [list $how [list 0 [list [say_graphs $p 1]]] {svg with R1 R2}]
    }
    check "C3 `--nogui -q --svg --plotfile <file> <a sheet with one graph>` with the standard input closed, and with the output closed: the file is written, exit 0, and the sentence of the graph arrives where the standard error went" \
        $got $exp
    # the standard error itself closed: nothing is kept, nothing is said, and nothing breaks
    set nd6 [file join $scratch c_net_err] ; file mkdir $nd6
    set p [file join $okd c4.svg] ; file delete $p
    set r1 [startline_closed $cwd err 25 --nogui {*}$Q $fx]
    set r2 [startline_closed $cwd err 25 --nogui {*}$Q $nosheet]
    set r3 [startline_closed $cwd err 25 --nogui {*}$Q -n -o $nd6 $nosheet]
    set r4 [startline_closed $cwd err 30 --nogui {*}$Q --svg --plotfile $p $fg1]
    set r5 [startline_closed $cwd err 30 --nogui {*}$Q --svg --plotfile [file join $nodir a.svg] $fg1]
    check "C4 with the standard error closed (`2>&-`) no start breaks and each ends with the code it has with it open: `-q <sheet>` 0, `-q <a sheet that is not there>` 1, `-q -n` of it 1, `--svg --plotfile` 0 and its file, a print that cannot write 1" \
        [list $r1 $r2 $r3 $r4 [what $p] $r5] [list {0 {}} {1 {}} {1 {}} {0 {}} {svg with R1 R2} {1 {}}]
    if {$GUI} {
        set got {} ; set exp {}
        foreach how {in out {in out} err} {
            lappend got [list $how [startline_closed $cwd $how 25 {*}$Q $fx]]
            lappend exp [list $how {0 {}}]
        }
        check "C5 with a display, `-q <sheet>` with the standard input closed, the output closed, both, and the error closed: each ends with 0 (no abort) and says nothing" \
            $got $exp
        set got {} ; set exp {}
        foreach {how kind want} {in svg {svg with R1 R2} out svg {svg with R1 R2} {in out} svg {svg with R1 R2} in png {png with a drawing} out png {png with a drawing} err svg {svg with R1 R2}} {
            set p [file join $okd c6_[join $how _].$kind] ; file delete $p
            lappend got [list $how $kind [startline_closed $cwd $how 30 {*}$Q --$kind --plotfile $p $fx] [what $p]]
            lappend exp [list $how $kind {0 {}} $want]
        }
        check "C6 with a display, a start line's PRINT (`-q --svg --plotfile <file>`, `--png`) with the standard input closed, the output closed, the error closed: the file is written and the start ends with 0, not by an abort (issue 2190 kept the descriptor for the print: the code before this issue wrote the file and then aborted)" \
            $got $exp
    } else {
        puts "skip: C1.spice.display C1.tedax.display C2.display C5 C6 a start with a display needs one"
    }
    # the session log (issue 2190's mechanism and an older one). The log is the first file
    # xschem opens: on a start with a standard stream closed it took that stream's number.
    # With the error closed the kept copy was then a copy of the LOG, and the start line's
    # line was written into the log as a command; with any of the three closed, main()'s own
    # handling of the streams took the number away and the log lost every line after its
    # header. main() now opens /dev/null on each of 0, 1, 2 that is closed, before any file
    set QL {-q --norecent}
    set got {} ; set exp {}
    foreach {arm flag} $arms {
        set l [file join $scratch c7_miss_$arm] ; file mkdir $l
        lappend got [list miss $arm [lindex [startline_closed $cwd err 25 {*}$flag --logdir $l {*}$QL $nosheet] 0] [log_strangers $l]]
        lappend exp [list miss $arm 1 0]
    }
    set l [file join $scratch c7_svg] ; file mkdir $l ; set p [file join $okd c7.svg] ; file delete $p
    lappend got [list svg [lindex [startline_closed $cwd err 30 --nogui --logdir $l {*}$QL --svg --plotfile $p $fg1] 0] [what $p] [log_strangers $l]]
    lappend exp [list svg 0 {svg with R1 R2} 0]
    set l [file join $scratch c7_png] ; file mkdir $l
    lappend got [list png [lindex [startline_closed $cwd err 30 --nogui --logdir $l {*}$QL --png --plotfile [file join $okd c7.png] $fx] 0] [log_strangers $l]]
    lappend exp [list png 1 0]
    check "C7 the standard error closed alone and the session log on (`--logdir`): `-q <a sheet that is not there>`, `--svg --plotfile` on a sheet with a graph, `--png` without a display: each ends with its code and the session log holds NO line that is a start line's own words (a log given again would run it as a command)" \
        $got $exp
    set got {} ; set exp {}
    foreach {arm flag} $arms {
        foreach how {{} in out err {in out err}} {
            set l [file join $scratch c8_${arm}_[join $how _]x] ; file mkdir $l
            set r [startline_closed $cwd $how 25 {*}$flag --logdir $l {*}$QL --command {xschem log_action {# s2238-probe-line}} $fx]
            lappend got [list $arm $how [lindex $r 0] [log_holds $l {# s2238-probe-line}]]
            lappend exp [list $arm $how 0 1]
        }
    }
    check "C8 a start off a terminal with the standard input closed, the output closed, the error closed, all three: the session log keeps its lines after the header (a comment the start's own `--command` logs is in it), as with all three open" \
        $got $exp
    # --pipe (a start that takes its commands from the standard input) with the input
    # closed: as it was before main() opened /dev/null there
    set so [file join $scratch slc.out] ; set se [file join $scratch slc.err]
    set r1 [lindex [startline_closed $cwd in 20 --nogui --pipe {*}$Q $fx] 0]
    set s1 [sl_said pipe $so $se]
    set r2 [lindex [startline_closed $cwd in 6 --nogui --pipe --norecent --nolog --command {puts s2238-pipe-line ; flush stdout} $fx] 0]
    set o2 [slurp $so]
    set r3 [lindex [startline_closed $cwd in 20 --nogui --pipe {*}$Q $nosheet] 0]
    set s3 [sl_said pipe $so $se]
    check "C9 a pin: `--pipe` with the standard input closed is as it was: with `-q` it ends with 0; without `-q` the `--command` runs (its line is on the standard output) and the start stands waiting for commands (the row's bound of 6 s ends it); `-q <a sheet that is not there>` 1 and the line" \
        [list $r1 $s1 $r2 $o2 $r3 $s3] [list 0 {} {timed out} s2238-pipe-line 1 [list [say_sheet $nosheet]]]
} }

# ---- G: (3) --svg without a display and the sheet's graphs ----------------------------------------
if {{G} in $ONLY} { group G {
    set got {} ; set exp {} ; set total 0
    foreach {name left} {0_examples_top 2 mos_power_ampli 3 cmos_example 7 poweramp 4 LCC_instances 3} {
        set sheet [file join $EX $name.sch]
        set p [file join $okd $name.svg] ; file delete $p
        set r [startline mk 60 --nogui {*}$Q --svg --plotfile $p $sheet]
        set n [graphs_of $sheet]
        incr total $n
        lappend got [list $name [lindex $r 0] [lindex $r 1] [file exists $p] $n]
        lappend exp [list $name 0 [list [say_graphs $p $left]] 1 $left]
    }
    check "G1 `--nogui -q --svg --plotfile <file> <sheet>` on the five library sheets the limit was measured on ($total graphs in all): each ends with 0, writes its file, and says one sentence with the count of the sheet's graphs that are not in it" \
        [list [expr {$total > 0}] $got] [list 1 $exp]
    if {$GUI} {
        set got {} ; set exp {}
        foreach {name win nogui} {0_examples_top 3 1 mos_power_ampli 5 2 cmos_example 9 2 poweramp 6 2 LCC_instances 3 0} {
            set sheet [file join $EX $name.sch]
            set p [file join $okd $name.svg]
            set pw [file join $okd ${name}_window.svg] ; file delete $pw
            set r [startline mk 60 {*}$Q --svg --plotfile $pw $sheet]
            lappend got [list $name $r [images $pw] [images $p] [expr {[images $pw] - [images $p]}]]
            lappend exp [list $name {0 {}} $win $nogui [graphs_of $sheet]]
        }
        check "G2 the count is the one of the files: the SVG a start with a window writes holds that many `<image>` more than the file written without a display, and the start with a window says nothing" \
            $got $exp
    } else {
        puts "skip: G2 the SVG of a start with a window needs a display"
    }
    set p [file join $okd nograph.svg]
    set r [startline mk 30 --nogui {*}$Q --svg --plotfile $p $fx]
    check "G3 a sheet without a graph: the file holds the sheet, exit 0, and the makefile's log is empty as before" \
        [list $r [what $p]] [list {0 {}} {svg with R1 R2}]
    set p [file join $okd one.svg]
    set r [startline mk 30 --nogui {*}$Q --svg --plotfile $p $fg1]
    check "G4 a sheet with ONE graph: the sentence in the singular, the devices in the file, exit 0" \
        [list $r [what $p]] [list [list 0 [list [say_graphs $p 1]]] {svg with R1 R2}]
    set d5 [file join $scratch g5] ; file mkdir $d5
    set r [startline_in $d5 mk 30 --nogui {*}$Q --svg $fg2]
    check "G5 no `--plotfile`: `plot.svg` is written in the start folder, as before, and the sentence names it" \
        [list $r [what [file join $d5 plot.svg]]] [list [list 0 [list [say_graphs plot.svg 2]]] {svg with R1 R2}]
    set r [startline mk 30 --nogui {*}$Q --svg --plotfile [file join $nodir a.svg] $fg2]
    check "G6 a write that fails (a folder that is not there): exit 1 and the sentence of a print that wrote nothing alone; nothing is said of graphs in a file that is not there" \
        [list [lindex $r 0] [lsearch -all -inline -glob [lindex $r 1] {*without the sheet's*}] [llength [lsearch -all -glob [lindex $r 1] {Nothing was written:*}]]] {1 {} 1}
    set p [file join $okd two_pipe.svg]
    set r [startline pipe 30 --nogui {*}$Q --svg --plotfile $p $fg2]
    check "G7 with the outputs kept (a start on a terminal): the sentence once, on the standard error" \
        $r [list 0 [list [say_graphs $p 2]]]
} }

file attributes $rod -permissions 0755
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
