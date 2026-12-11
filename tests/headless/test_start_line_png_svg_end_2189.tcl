# test_start_line_png_svg_end_2189.tcl -- issue 2189 (doc/claude/issues/2189-*.md):
#
#   THE START LINE'S `--png --plotfile` AND `--svg --plotfile` WITH A WINDOW WRITE THEIR FILE
#   AND END. `xschem -q --png --plotfile <file> <sheet>` (and `--svg`) waited for the drawing
#   to come into view, which it already was: no file was written and xschem never ended (a
#   makefile stood there). The wait is now made only while the drawing is not yet in view.
#
#   W*  with a window: the file is written and it is the sheet (the devices' names are in the
#       SVG; the picture is byte for byte the session's own export on that start); with `-q`
#       xschem ends, without it the window stays
#   N*  without a display: `--svg` writes the SHEET too (it wrote the background alone, for
#       every sheet, and ended with 0); `--png` cannot
#
# Each row starts a second xschem as a start line does and reads its exit status from the
# process (`timed out`: it did not end within the row's 20 s, and `timeout -k 5` ended it).
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-M-fix.md.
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

set scratch [test_scratch start_png_svg_2189]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set fx [file join $scratch fx.sch]
set f [open $fx w]
puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}
C {devices/res.sym} -200 0 0 0 {name=R1 value=1k}
C {devices/res.sym} 0 0 0 0 {name=R2 value=2k}"
close $f
set cwd [file join $scratch cwd] ; file mkdir $cwd

# a second xschem, started in a folder of its own. form `mk`: as a makefile starts it (the
# input from nowhere, both outputs into files, no --pipe); `pipe`: with --pipe, which stands
# for a start on a terminal (the outputs are kept). Answers the exit status; `timed out`: not
# ended within `lim` seconds (the bound ends it, with a KILL five seconds later if it must)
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
    return $rc
}
# what the file is: `png with a drawing`, `svg with R1 R2` (the names of the sheet's two
# devices, read in the file: a picture of the background alone has none), or what else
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
# 1 when the two files are there and hold the same bytes
proc same {p q} {
    if {![file exists $p] || ![file exists $q]} { return {a file is missing} }
    set fd [open $p rb] ; set a [read $fd] ; close $fd
    set fd [open $q rb] ; set b [read $fd] ; close $fd
    return [expr {$a eq $b ? {same bytes} : "other bytes ([string length $a], [string length $b])"}]
}
set Q {-q --norecent --nolog}

if {$GUI} {
    group W {
        set p [file join $scratch a.png]
        set rc [startline mk 20 {*}$Q --png --plotfile $p $fx]
        check "W1 `-q --png --plotfile <file> <sheet>` with a window, started as a makefile starts it: xschem ends with 0 and the picture is written" \
            [list $rc [what $p]] {0 {png with a drawing}}
        set p [file join $scratch a.svg]
        set rc [startline mk 20 {*}$Q --svg --plotfile $p $fx]
        check "W2 `-q --svg --plotfile <file> <sheet>` the same: ends with 0, and the SVG file holds the sheet (its devices' names)" \
            [list $rc [what $p]] {0 {svg with R1 R2}}
        # the same start asks the session's own export next (`xschem print`, by --command):
        # the start line's file is that export, byte for byte
        set p [file join $scratch b.png] ; set p2 [file join $scratch b.svg]
        set q [file join $scratch b2.png] ; set q2 [file join $scratch b2.svg]
        set rc [startline pipe 20 {*}$Q --png --plotfile $p --command "update; xschem print png {$q}" $fx]
        set rc2 [startline pipe 20 {*}$Q --svg --plotfile $p2 --command "update; xschem print svg {$q2}" $fx]
        check "W3 both with the outputs kept (a start on a terminal): end with 0, files written, and each is byte for byte the export the session itself makes on that start" \
            [list $rc [what $p] [same $p $q] $rc2 [what $p2] [same $p2 $q2]] {0 {png with a drawing} {same bytes} 0 {svg with R1 R2} {same bytes}}
        # without -q the window stays: the start line's own --command ends it with a code of
        # its own a moment later, which only a session that went on past the print can do
        set p [file join $scratch c.png] ; set p2 [file join $scratch c.svg]
        set rc [startline mk 20 --norecent --nolog --png --plotfile $p $fx --command {after 1500 {exit 7}}]
        set rc2 [startline mk 20 --norecent --nolog --svg --plotfile $p2 $fx --command {after 1500 {exit 7}}]
        check "W4 without `-q` the file is written and the window stays (the session goes on: it is ended by the start line's own `--command`, with that command's code)" \
            [list $rc [what $p] $rc2 [what $p2]] {7 {png with a drawing} 7 {svg with R1 R2}}
        set p [file join $scratch d.pdf]
        set rc [startline mk 20 {*}$Q --pdf --plotfile $p $fx]
        check "W5 `-q --pdf --plotfile` with a window ends and writes its file, as before" \
            [list $rc [file exists $p]] {0 1}
    }
} else {
    puts "skip: W1 to W5 the start line's print with a window needs a display"
}

group N {
    set p [file join $scratch n.svg]
    set rc [startline pipe 20 --nogui {*}$Q --svg --plotfile $p $fx]
    check "N1 `--nogui -q --svg --plotfile` ends with 0 and the SVG file holds the SHEET (it held the background rectangle alone, the same bytes for every sheet)" \
        [list $rc [what $p]] {0 {svg with R1 R2}}
    set fd [open [file join $scratch sl.err] r] ; set e [read $fd] ; close $fd   ;# read by N2
    set px [file join $scratch nx.svg]
    set rcx [startline mk 20 -x {*}$Q --svg --plotfile $px $fx]
    check "N1x the same start with `-x` in place of `--nogui`, as a makefile starts it: the sheet, and the same bytes as with `--nogui`" \
        [list $rcx [what $px] [same $p $px]] {0 {svg with R1 R2} {same bytes}}
    check "N2 without a display the start line waits for no drawing: the line `evaluation of script: tkwait visibility .drw failed` that every such print left on the standard error is gone" \
        [regexp -all -inline {evaluation of script: [^\n]* failed} $e] {}
    set p [file join $scratch n.png]
    set rc [startline pipe 20 --nogui {*}$Q --png --plotfile $p $fx]
    set fd [open [file join $scratch sl.err] r] ; set e [read $fd] ; close $fd
    check "N3 `--nogui -q --png --plotfile`: no picture without a display, and the line that says so, as before (its exit code is issue 2190's)" \
        [list [what $p] [regexp -all {can not do a png export if no X11 present} $e]] {{no file} 1}
}
check "Z1 the starts left nothing in the folder they ran in" [lsort [glob -nocomplain -tails -directory $cwd * .?*]] {..}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
