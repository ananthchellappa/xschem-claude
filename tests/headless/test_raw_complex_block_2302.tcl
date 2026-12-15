# A raw file's data block is stored by one of two rules: one column a variable
# for a real plot, four columns a variable (magnitude, phase, real, imaginary)
# for a complex one. The table is sized where the header's count is read; the
# block is stored where `Binary:` or `Values:` is read. A header that says
# complex only AFTER its count, or a later dataset that says complex over the
# table of the first one, had a table sized by the real rule and a block stored
# by the complex one: the store left the table and the read buffer (issue 2302).
#
#   CB  the data block (read_raw_data_block() of save.c): such a block refuses
#       the read, as any malformed block does; a first dataset is not loaded, a
#       later one is dropped and the datasets before it are kept.
#   EX  edges of the variable index bound (read_dataset() of save.c) that no
#       other suite stands on: index -1, the bound of a plot read as `ac` at a
#       count where it is not zero, an index refused on the pass that takes
#       noise totals.
#
# Every leg runs the binary as a SUBPROCESS: without the guard several of them
# crash, and a crash in this file's own interpreter would print nothing. The
# valgrind leg is the memory witness; it runs only where valgrind is installed
# (a `note:` says so otherwise).

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}

if {[catch {

set tmp  [test_scratch rawcplx2302]
set xbin [info nameofexecutable]
set have_vg [expr {[auto_execok valgrind] ne ""}]
if {!$have_vg} { puts "note: valgrind is not installed here; the memory leg was not run" }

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

# one plot's header: its lines in the order given, the variable records ({index
# name} pairs; none writes no `Variables:` section), then the line that opens
# the block
proc plot_hdr {plot lines recs {block Binary:}} {
    set h "Title: t\nDate: x\nPlotname: $plot\n"
    foreach l $lines { append h "$l\n" }
    if {[llength $recs]} {
        append h "Variables:\n"
        foreach r $recs { append h "\t[lindex $r 0]\t[lindex $r 1]\tvoltage\n" }
    }
    append h "$block\n"
    return $h
}
# a file: {text count} pairs, each text followed by that many binary doubles
proc mkfile {path parts} {
    set fd [open $path wb]
    foreach {text count} $parts {
        puts -nonewline $fd $text
        for {set k 0} {$k < $count} {incr k} { puts -nonewline $fd [binary format d 0.5] }
    }
    close $fd
}
# the first n records of a plot: its sweep variable, then v(n1), v(n2), ...
proc recs {sweep n} {
    set l [list [list 0 $sweep]]
    for {set k 1} {$k < $n} {incr k} { lappend l [list $k v(n$k)] }
    return $l
}

set TR {Transient Analysis}
# complex said where a simulator says it, before the count: three variables
mkfile $tmp/cb_ok.raw [list [plot_hdr {AC Analysis} \
    {{Flags: complex} {No. Variables: 3} {No. Points: 1}} [recs frequency 3]] 6]
# complex said AFTER the count: the table was sized for 6, 5 and 8 real columns
mkfile $tmp/cb_after6.raw [list [plot_hdr $TR \
    {{No. Variables: 6} {Flags: complex} {No. Points: 1}} [recs time 1]] 12]
mkfile $tmp/cb_after5.raw [list [plot_hdr $TR \
    {{No. Variables: 5} {Flags: complex} {No. Points: 1}} [recs time 1]] 10]
mkfile $tmp/cb_ascii5.raw [list "[plot_hdr $TR \
    {{No. Variables: 5} {Flags: complex} {No. Points: 1}} [recs time 1] Values:] 0\t0.5,0.5\n\n" 0]
mkfile $tmp/cb_mult4.raw [list [plot_hdr $TR \
    {{No. Variables: 8} {Flags: complex} {No. Points: 1}} [recs time 2]] 16]
# a real first dataset of six variables, then a second one that says complex
# after its count, and one that says complex and carries no count at all
set ds1 [plot_hdr $TR {{Flags: real} {No. Variables: 6} {No. Points: 1}} [recs time 6]]
mkfile $tmp/cb_ds2.raw [list $ds1 6 [plot_hdr $TR \
    {{No. Variables: 6} {Flags: complex} {No. Points: 1}} [recs time 6]] 12]
mkfile $tmp/cb_ds2_nocount.raw [list $ds1 6 [plot_hdr $TR \
    {{Flags: complex} {No. Points: 1}} {}] 12]

# band EX
mkfile $tmp/ex_neg1.raw [list [plot_hdr {AC Analysis} \
    {{Flags: complex} {No. Variables: 2} {No. Points: 1}} {{0 frequency} {-1 v(bad)}}] 4]
mkfile $tmp/ex_q2.raw [list [plot_hdr ac \
    {{Flags: real} {No. Variables: 8} {No. Points: 1}} [recs frequency 2]] 8]
mkfile $tmp/ex_q3.raw [list [plot_hdr ac \
    {{Flags: real} {No. Variables: 8} {No. Points: 1}} [recs frequency 3]] 8]
mkfile $tmp/ex_tot_ok.raw [list [plot_hdr {Integrated Noise} \
    {{Flags: real} {No. Variables: 2} {No. Points: 1}} {{0 onoise_total} {1 inoise_total}}] 2]
mkfile $tmp/ex_tot_bad.raw [list [plot_hdr {Integrated Noise} \
    {{Flags: real} {No. Variables: 2} {No. Points: 1}} {{0 onoise_total} {5 inoise_total}}] 2]

# one read in a child of its own: the answer of raw_read, what is loaded after
# it, the names the table holds (newlines turned to commas), its datasets
set rd_tpl {
set rc [catch {xschem raw_read @F@ @T@} r]
puts "RD_RES=$rc/$r"
puts "RD_LOADED=[xschem raw loaded]"
if {[catch {xschem raw list} l]} { set l <none> }
puts "RD_LIST=[string map [list \n ,] $l]"
if {[catch {xschem raw datasets} d]} { set d <none> }
puts "RD_DATASETS=$d"
exit 0
}
proc rd_read {tag type} {
    global tmp rd_tpl
    spit $tmp/$tag.tcl [string map [list @F@ [list $tmp/$tag.raw] @T@ $type] $rd_tpl]
    set rc [run_x $tmp/$tag.tcl $tmp/$tag.log]
    return [list $rc [marker $tmp/$tag.log RD_RES] [marker $tmp/$tag.log RD_LIST]]
}
# a refused read: the child lived, raw_read answered 0, nothing is loaded, and
# the reader's own line (a regular expression) says why
proc rd_refused {name tag type why} {
    global tmp
    set got [rd_read $tag $type]
    check $name [list [lindex $got 0] [lindex $got 1] [marker $tmp/$tag.log RD_LOADED] \
        [regexp -line $why [slurp $tmp/$tag.log]]] {0 0/0 -1 1}
    if {[lindex $got 0] != 0} { tail_log $tmp/$tag.log 12 }
}
# a later dataset dropped: the child lived, raw_read answered 1, the table holds
# the first dataset alone, and the reader said why it dropped the block
proc rd_kept_first {name tag} {
    global tmp
    set got [rd_read $tag tran]
    check $name [list [lindex $got 0] [lindex $got 1] [lindex $got 2] \
        [marker $tmp/$tag.log RD_DATASETS] \
        [regexp -line {complex data block over a table of 6 columns} [slurp $tmp/$tag.log]]] \
        {0 0/1 time,v(n1),v(n2),v(n3),v(n4),v(n5) 1 1}
    if {[lindex $got 0] != 0} { tail_log $tmp/$tag.log 12 }
}

# ===========================================================================
# CB -- the data block
# ===========================================================================
check "CB1 control: complex said before the count, three variables: four columns a variable load" \
    [rd_read cb_ok ac] [list 0 0/1 [join {frequency ph(frequency) re(frequency) im(frequency)
        v(n1) ph(n1) re(n1) im(n1) v(n2) ph(n2) re(n2) im(n2)} ,]]
rd_refused "CB2 complex said after a count of 6 refuses the file" cb_after6 tran \
    {complex data block over a table of 6 columns}
rd_refused "CB3 complex said after a count of 5 refuses the file" cb_after5 tran \
    {complex data block over a table of 5 columns}
rd_refused "CB4 the same with an ascii block refuses the file" cb_ascii5 tran \
    {complex data block over a table of 5 columns}
rd_kept_first "CB5 a second dataset that says complex after its count is dropped, the first is kept" \
    cb_ds2
rd_kept_first "CB6 a second dataset that says complex with no count is dropped, the first is kept" \
    cb_ds2_nocount
check "CB7 control: complex said after a count that is a multiple of four is not refused here" \
    [lrange [rd_read cb_mult4 tran] 0 1] {0 0/1}

# ===========================================================================
# EX -- edges of the variable index bound
# ===========================================================================
rd_refused "EX1 a record of index -1 refuses the file" ex_neg1 ac {variable index -1 out of range}
check "EX2 a plot named ac, real, eight variables: the record of index 1 is taken" \
    [rd_read ex_q2 ac] [list 0 0/1 [join {frequency ph(frequency) re(frequency) im(frequency)
        v(n1) ph(n1) re(n1) im(n1)} ,]]
rd_refused "EX3 the same plot with a record of index 2 refuses the file" ex_q3 ac \
    {variable index 2 out of range}
check "EX4 control: noise totals asked as op load both names" \
    [rd_read ex_tot_ok op] {0 0/1 onoise_total,inoise_total}
rd_refused "EX5 a total whose record lies past the count refuses the file" ex_tot_bad op \
    {variable index 5 out of range}

# VG: every file above in ONE child under valgrind; VG_DONE proves the child
# got through all of them
if {$have_vg} {
    set s {}
    foreach {tag type} {cb_ok ac cb_after6 tran cb_after5 tran cb_ascii5 tran cb_mult4 tran
                        cb_ds2 tran cb_ds2_nocount tran ex_neg1 ac ex_q2 ac ex_q3 ac
                        ex_tot_ok op ex_tot_bad op} {
        append s "catch {xschem raw_read [list $tmp/$tag.raw] $type}\ncatch {xschem raw_clear}\n"
    }
    append s "puts VG_DONE=1\nexit 0\n"
    spit $tmp/vg.tcl $s
    set rc [run_x $tmp/vg.tcl $tmp/vg.log 1]
    check "VG valgrind reports no memory error over every file of this suite (child rc=$rc)" \
        [list $rc [marker $tmp/vg.log VG_DONE]] {0 1}
    if {$rc != 0} { tail_log $tmp/vg.log 30 }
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
