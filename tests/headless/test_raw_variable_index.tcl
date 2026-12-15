# A raw file's variable records carry an index, and the readers store each
# record at that index in arrays they size from the file's own header. A record
# whose index lies outside those arrays must refuse the file, never be stored.
#
#   RX  save.c read_dataset(), the reader the program itself uses (xschem
#       raw_read, the graphs, the waveform viewer). A negative index, or one not
#       below the header's variable count, wrote a heap pointer (my_strcat) and
#       a byte (dims0) outside names[] and dims0[], at an offset the file chose.
#       A complex (AC) table stores four columns per variable of the file, and a
#       plot read as "ac" whose header is not that of an AC analysis (a plot
#       whose whole name is `ac`) had a table sized for one column per variable
#       and was written with four.
#   RV  rawtovcd.c. Its record index was bounded upstream (e29af39c6, the fix
#       for upstream's advisory PT-2026-146927; rows UR of
#       test_upstream_memsafety_port). What was left: the value loops read one
#       value past the end of every row (the loop condition read before it
#       tested), a negative header count sized an array as huge (a NULL then
#       written through by fread) or made the skip over a plot seek BACKWARDS
#       for ever, and a refused record left a NULL name printed into the VCD.
#
# Every leg runs the binary as a SUBPROCESS: before the fix several of them
# crash, and a crash in this file's own interpreter would print nothing.
# The valgrind legs are the memory witnesses; they run only where valgrind is
# installed (a `note:` says so otherwise -- never a self-skip banner, which
# full_audit.sh would score as the whole suite skipping).

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}

if {[catch {

set tmp  [test_scratch rawvaridx]
set xbin [info nameofexecutable]
set vtcv [file join [file dirname $xbin] rawtovcd]
set have_vg [expr {[auto_execok valgrind] ne ""}]
if {!$have_vg} { puts "note: valgrind is not installed here; the memory legs were not run" }

# run a shell command line, output to $logf, answer its exit code (-1 on harness error)
proc run_sh {cmdline logf} {
    if {[catch {exec sh -c "$cmdline >$logf 2>&1 ; echo RC=\$?"} out]} { return -1 }
    foreach l [split $out \n] { if {[string match RC=* $l]} { return [string range $l 3 end] } }
    return -1
}
proc tail_log {f n} {
    if {[catch {exec tail -$n $f} t]} return
    foreach l [split $t \n] { puts "  | $l" }
}
proc slurp {f} { set fd [open $f r]; set d [read $fd]; close $fd; return $d }
proc spit {f d} { set fd [open $f w]; puts -nonewline $fd $d; close $fd }
# xschem child, never on any display
proc run_x {script logf {vg 0}} {
    global xbin
    set pre [expr {$vg ? "valgrind -q --error-exitcode=42 " : ""}]
    return [run_sh "env -u DISPLAY timeout 300 $pre$xbin --nogui --pipe -q --norecent\
                    --script $script" $logf]
}
proc marker {log key} {
    if {[regexp -line "^${key}=(.*)\$" [slurp $log] -> v]} { return $v }
    return <absent>
}
# a raw file of one point: header, the variable records as given ({index name}
# pairs), then the binary block the header's counts ask for
proc mkraw {path plot flags nvars recs {npoints 1}} {
    set h "Title: t\nDate: x\nPlotname: $plot\nFlags: $flags\n"
    append h "No. Variables: $nvars\nNo. Points: $npoints\nVariables:\n"
    foreach r $recs { append h "\t[lindex $r 0]\t[lindex $r 1]\tvoltage\n" }
    append h "Binary:\n"
    set n 0
    if {$nvars > 0 && $npoints > 0} {
        set n [expr {$nvars * $npoints * ($flags eq "complex" ? 2 : 1)}]
    }
    set fd [open $path wb]
    puts -nonewline $fd $h
    for {set k 0} {$k < $n} {incr k} { puts -nonewline $fd [binary format d 0.5] }
    close $fd
}

# ===========================================================================
# RX -- save.c read_dataset()
# ===========================================================================
mkraw $tmp/tran_ok.raw   {Transient Analysis} real    2 {{0 time} {1 v(x)}}
mkraw $tmp/tran_neg.raw  {Transient Analysis} real    2 {{0 time} {-3 v(bad)}}
mkraw $tmp/tran_edge.raw {Transient Analysis} real    2 {{0 time} {2 v(bad)}}
mkraw $tmp/tran_far.raw  {Transient Analysis} real    2 {{0 time} {4000000 v(bad)}}
mkraw $tmp/ac_ok.raw     {AC Analysis}        complex 2 {{0 frequency} {1 v(x)}}
mkraw $tmp/ac_edge.raw   {AC Analysis}        complex 2 {{0 frequency} {2 v(bad)}}
mkraw $tmp/ac_named.raw  ac                   real    2 {{0 frequency} {1 v(x)}}

# one read in a child of its own: the answer of raw_read, what is loaded after
# it, and the names the table holds (newlines turned to commas)
set rx_tpl {
set rc [catch {xschem raw_read @F@ @T@} r]
puts "RX_RES=$rc/$r"
puts "RX_LOADED=[xschem raw loaded]"
if {[catch {xschem raw list} l]} { set l <none> }
puts "RX_LIST=[string map [list \n ,] $l]"
exit 0
}
proc rx_read {tag type} {
    global tmp rx_tpl
    spit $tmp/$tag.tcl [string map [list @F@ [list $tmp/$tag.raw] @T@ $type] $rx_tpl]
    set rc [run_x $tmp/$tag.tcl $tmp/$tag.log]
    return [list $rc [marker $tmp/$tag.log RX_RES] [marker $tmp/$tag.log RX_LIST]]
}
# a refused read: the child lived, raw_read answered 0, nothing is loaded, and
# the reader said which index it refused
proc rx_refused {name tag type idx} {
    global tmp
    set got [rx_read $tag $type]
    lappend got [marker $tmp/$tag.log RX_LOADED] \
        [regexp -line "variable index $idx out of range" [slurp $tmp/$tag.log]]
    check $name [list [lindex $got 0] [lindex $got 1] [lindex $got 3] [lindex $got 4]] {0 0/0 -1 1}
    if {[lindex $got 0] != 0} { tail_log $tmp/$tag.log 12 }
}

check "RX1 control: a transient file whose last record is the last variable loads both names" \
    [rx_read tran_ok tran] {0 0/1 time,v(x)}
rx_refused "RX2 a record of index -3 refuses the file" tran_neg tran -3
rx_refused "RX3 a record one past the last variable refuses the file" tran_edge tran 2
rx_refused "RX4 a record far past the last variable refuses the file" tran_far tran 4000000
check "RX5 control: an AC file loads four columns per variable" [rx_read ac_ok ac] \
    {0 0/1 frequency,ph(frequency),re(frequency),im(frequency),v(x),ph(x),re(x),im(x)}
rx_refused "RX6 an AC record one past the last variable refuses the file" ac_edge ac 2
rx_refused "RX7 a plot named ac with no AC header, read as ac, refuses the file" ac_named ac 0

# RX8: every file above in ONE child under valgrind; RX_DONE proves the child
# got through all of them
if {$have_vg} {
    set s {}
    foreach {tag type} {tran_ok tran tran_neg tran tran_edge tran tran_far tran
                        ac_ok ac ac_edge ac ac_named ac} {
        append s "catch {xschem raw_read [list $tmp/$tag.raw] $type}\n"
    }
    append s "puts RX_DONE=1\nexit 0\n"
    spit $tmp/rx_vg.tcl $s
    set rc [run_x $tmp/rx_vg.tcl $tmp/rx_vg.log 1]
    check "RX8 valgrind reports no memory error over every file of band RX (child rc=$rc)" \
        [list $rc [marker $tmp/rx_vg.log RX_DONE]] {0 1}
    if {$rc != 0} { tail_log $tmp/rx_vg.log 30 }
}

# ===========================================================================
# RV -- rawtovcd.c
# ===========================================================================
mkraw $tmp/v_ok.raw   {Transient Analysis} real 2 {{0 time} {1 v(x)}}
mkraw $tmp/v_drop.raw {Transient Analysis} real 3 {{0 time} {9 v(bad)} {2 v(y)}}
mkraw $tmp/v_negv.raw {Transient Analysis} real -1 {{0 time}}
# a plot rawtovcd skips (not transient), of one variable and a negative point
# count, before the transient plot it would convert. The step over the skipped
# block is variables * points * sizeof(double) bytes; the name is padded so that
# step lands BACK on the plot's own `No. Variables:` line, which the unfixed
# program then read again for ever
set negp_tail {}
foreach pad {0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15} {
    foreach np {1 2 3 4 5 6 7 8 9 10 11 12 13 14 15} {
        set t "No. Variables: 1\nNo. Points: -$np\nVariables:\n"
        append t "\t0\tf[string repeat x $pad]\tfrequency\nBinary:\n"
        if {$negp_tail eq {} && [string length $t] == 8 * $np} { set negp_tail $t; set negp_np $np }
    }
}
check "RV4a fixture: a padding makes the step back land on the No. Variables line" \
    [expr {$negp_tail ne {}}] 1
set fd [open $tmp/v_negp.raw wb]
puts -nonewline $fd "Title: t\nDate: x\nPlotname: AC Analysis\nFlags: complex\n$negp_tail"
close $fd
set fd [open $tmp/v_ok.raw rb]; set okd [read $fd]; close $fd
set fd [open $tmp/v_negp.raw ab]; puts -nonewline $fd $okd; close $fd

if {![file executable $vtcv]} {
    check "RV0 the in-tree rawtovcd is built" [file executable $vtcv] 1
} else {
    set rc [run_sh "timeout 60 $vtcv $tmp/v_ok.raw" $tmp/v_ok.log]
    set out [slurp $tmp/v_ok.log]
    check "RV1 control: a two-variable transient file converts (rc, var line, first value)" \
        [list $rc [regexp -line {^\$var real 1 1 v\(x\) \$end$} $out] \
             [regexp -line {^r0\.5 1$} $out]] {0 1 1}
    set rc [run_sh "timeout 60 $vtcv $tmp/v_drop.raw" $tmp/v_drop.log]
    set out [slurp $tmp/v_drop.log]
    check "RV2 a refused record leaves its variable out of the VCD, not a null name" \
        [list $rc [regexp {\(null\)} $out] [regexp -line {^\$var real 1 2 v\(y\) \$end$} $out] \
             [regexp {bad variable record} $out]] {0 0 1 1}
    set rc [run_sh "timeout 60 $vtcv $tmp/v_negv.raw" $tmp/v_negv.log]
    check "RV3 a negative variable count is refused with a message, the program not killed" \
        [list $rc [regexp {bad header, No\. Variables: -1} [slurp $tmp/v_negv.log]]] {1 1}
    if {$rc != 1} { tail_log $tmp/v_negv.log 8 }
    # the unfixed loop prints to stderr on every pass: head ends it (SIGPIPE)
    # and bounds the log; EXIT= is the program's own exit code
    run_sh "( timeout 20 $vtcv $tmp/v_negp.raw 2>&1; echo EXIT=\$? ) | head -c 65536" $tmp/v_negp.log
    set rc [marker $tmp/v_negp.log EXIT]
    check "RV4 a negative point count in a skipped plot is refused, where the step back over it read the same header for ever" \
        [list $rc [regexp "bad header, No\\. Variables: 1, No\\. Points: -$negp_np" \
                       [slurp $tmp/v_negp.log]]] {1 1}
    if {$rc != 1} { tail_log $tmp/v_negp.log 8 }
    if {$have_vg} {
        foreach {row tag} {RV5 v_ok RV6 v_drop RV7 v_negv} {
            set rc [run_sh "timeout 120 valgrind -q --error-exitcode=42 $vtcv $tmp/$tag.raw" \
                        $tmp/$tag.vg.log]
            check "$row valgrind reports no memory error in rawtovcd on $tag.raw" \
                [expr {$rc == 42 || $rc > 128 ? "error rc=$rc" : "clean"}] clean
            if {$rc == 42 || $rc > 128} { tail_log $tmp/$tag.vg.log 20 }
        }
    }
}

} bigerr]} { puts "UNEXPECTED ERROR: $bigerr"; puts $::errorInfo; incr fail }

# banner_complete (tests/banner_rule.tcl) needs `OVERALL: ok`; RESULT: last, once.
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
