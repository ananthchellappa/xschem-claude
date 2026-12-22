# tests/headless/test_wave_log_strip_own_x_2073.tcl -- issue 2073: a
# logarithmic strip that a plot makes for a result that is not the data in
# view takes the range of its own result's X.
#
# The user's card (`second-results-file-read-beside-the-one-in-view-moves-the-
# x-window-of-every-automatic-strip`, answered `own`): "A logarithmic strip
# that a plot makes takes the range of its own result's X. The strip then
# stores a window and no longer follows at the next load."
#
# Issue    doc/claude/issues/2073-*.md
# Code     src/wave_viewer.tcl wviewer::add_trace, wviewer::made_strip_own_x,
#          wviewer::db_xrange
#
# Bands
#   S2073-1  both arms: the X range of a loaded database, read by its number;
#            the database that was current stays current
#   S2073-2  both arms: which strip takes the range: a logarithmic strip with
#            no window stored and no kind of the user's
#   S2073-3  display: the card's door: a noise file of 1 kHz to 100 kHz read
#            beside a transient, its vector plotted by name on a new strip
#   S2073-4  display: the strip no longer follows: Ctrl-R leaves its window
#   S2073-5  display: an AC result read beside a transient: the same
#   S2073-6  display: a linear strip made for a second file is as before
#   S2073-7  display: a noise result that IS the data in view stores nothing
#   S2073-8  display: a strip whose Log X the user set stores nothing
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_log_strip_own_x_2073
#   tests/headless/run_suites.sh test_wave_log_strip_own_x_2073
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {args} {
    if {[catch {uplevel 1 $args} r]} { return "ERR:[string map [list \{ ( \} )] $r]" }
    return $r
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

set no_recent_files 1
set scratch [test_scratch wave_log_strip_own_x_2073]
set GUI [expr {[info commands toplevel] ne {} && [info commands winfo] ne {}}]
set ::lx_bg {}
proc bgerror {msg} { lappend ::lx_bg $msg }

## a transient of two nets, 0 to `tend`
proc lx_tran {path tend {names {v(a) v(b)}}} {
    set f [open $path w]
    fconfigure $f -translation binary
    set np 41
    lassign $names n1 n2
    puts -nonewline $f "Title: lx fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\t$n1\tvoltage\n\t2\t$n2\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set t [expr {$tend * $i / ($np - 1.0)}]
        set a [expr {1.0 * $i / ($np - 1.0)}]
        puts -nonewline $f [binary format q3 [list $t $a [expr {1.0 - $a}]]]
    }
    close $f
}
## a noise result as the simulator writes it: two spectral density curves
## versus frequency, 10^d1 Hz to 10^d2 Hz
proc lx_noise {path d1 d2} {
    set f [open $path w]
    fconfigure $f -translation binary
    set np 21
    puts -nonewline $f "Title: lx fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Noise Spectral Density Curves\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\tgrid=3\n\t1\tonoise_spectrum\tvoltage-density\n\t2\tinoise_spectrum\tvoltage-density\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, $d1 + ($d2 - $d1) * $i / ($np - 1.0))}]
        set m [expr {1e-6 / (1.0 + $i)}]
        puts -nonewline $f [binary format q3 [list $fr $m [expr {2 * $m}]]]
    }
    close $f
}
## an AC result of one net `v(c)`, 1 Hz to 1 MHz
proc lx_ac {path} {
    set f [open $path w]
    fconfigure $f -translation binary
    set np 21
    puts -nonewline $f "Title: lx fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: AC Analysis\nFlags: complex\nNo. Variables: 2\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tv(c)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        puts -nonewline $f [binary format q4 [list $fr 0.0 [expr {1.0 / (1.0 + $i)}] 0.0]]
    }
    close $f
}
## the number `xschem raw info` gives the loaded database of analysis `type`
proc lx_idx {type} {
    foreach d [dict get [wviewer::rawinfo_parse [xschem raw info]] dbs] {
        if {[dict get $d type] eq $type} { return [dict get $d idx] }
    }
    return -1
}
proc lx_fmt {r} { return [lmap v $r {format %.4g $v}] }

# ----------------------------------------------------------------------------
# S2073-1, S2073-2: both arms, over the engine
# ----------------------------------------------------------------------------
group S2073-1 {
    set tf [file join $scratch r1_tran.raw]
    set nf [file join $scratch r1_noise.raw]
    lx_tran $tf 10e-9
    lx_noise $nf 3 5
    catch {xschem raw clear}
    set r1 [pcall xschem raw read $tf tran]
    set r2 [pcall xschem raw read $nf noise]
    pcall xschem raw switch [lx_idx tran]
    set a [lx_fmt [pcall wviewer::db_xrange [lx_idx noise]]]
    set cur1 [pcall xschem raw sim_type]
    set b [lx_fmt [pcall wviewer::db_xrange [lx_idx tran]]]
    check "S2073-1 the X range of a loaded database that is not the current one, by its number: the smallest value above 0 and the largest of its first vector (the noise file: 1 kHz to 100 kHz); of the current one too (the transient: its first step to its end)" \
        [list $r1 $r2 $a $b] {1 1 {1000 1e+05} {2.5e-10 1e-08}}
    check "S2073-1 ...and the database that was current is current again after the question" \
        [list $cur1 [pcall xschem raw sim_type]] {tran tran}
    check "S2073-1 a number that names no loaded database, and no number: no range" \
        [list [pcall wviewer::db_xrange 17] [pcall wviewer::db_xrange {}] [pcall wviewer::db_xrange x] [pcall xschem raw sim_type]] {{} {} {} tran}
}
group S2073-2 {
    ## (the two databases of S2073-1 are still loaded, the transient current)
    set ni [lx_idx noise]
    set G {traces {{expr onoise_spectrum}} logx 1 x1 {} x2 {}}
    set g1 [pcall wviewer::made_strip_own_x $G [dict create idx $ni]]
    check "S2073-2 a logarithmic strip with no window stored takes the range of the database its first trace is drawn from, in powers of ten: 3 .. 5 for 1 kHz to 100 kHz" \
        [list [lx_fmt [list [wviewer::dget $g1 x1 ?] [wviewer::dget $g1 x2 ?]]] [wviewer::dget $g1 logx ?]] {{3 5} 1}
    set lin {traces {{expr v(a)}} logx 0 x1 {} x2 {}}
    set typed {traces {{expr onoise_spectrum}} logx 1 x1 2 x2 4}
    set mine {traces {{expr onoise_spectrum}} logx 1 x1 {} x2 {} xkindby user}
    check "S2073-2 every other strip is handed back as it is: a linear strip, a strip that already stores a window, a strip whose Log X the user set, and a logarithmic strip of a database that cannot be reached" \
        [list [expr {[pcall wviewer::made_strip_own_x $lin [dict create idx $ni]] eq $lin}] \
              [expr {[pcall wviewer::made_strip_own_x $typed [dict create idx $ni]] eq $typed}] \
              [expr {[pcall wviewer::made_strip_own_x $mine [dict create idx $ni]] eq $mine}] \
              [expr {[pcall wviewer::made_strip_own_x $G [dict create idx 17]] eq $G}]] {1 1 1 1}
    catch {xschem raw clear}
}

# ----------------------------------------------------------------------------
# S2073-3 to S2073-8: the real viewer
# ----------------------------------------------------------------------------
proc lx_session {sub cell} {
    set d [file join $::scratch $sub]
    file delete -force $d
    file mkdir $d
    set ::lx_raw [file join $d ${cell}_ase.raw]
    set sf [file join $d s.state]
    set f [open $sf w]
    puts $f "version 1"
    puts $f "simulator ngspice"
    puts $f "design {lib lx cell $cell view schematic}"
    puts $f "rundir [list $d]"
    puts $f "temperature 27"
    puts $f "analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}"
    puts $f "outputs {}"
    close $f
    set key lx/$cell/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sf
    return $key
}
proc lx_ready {key} {
    set top [wviewer::window_for $key]
    for {set i 0} {$i < 300} {incr i} {
        update
        if {$top ne {} && [winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
        after 20
    }
    return 0
}
proc lx_drw {key} { return [wviewer::window_for $key].drw }
proc lx_gs {key} {
    if {[catch {dict get [wviewer::layout_for $key] graphs} gs]} { return {} }
    return $gs
}
## each strip: its traces, its logarithmic X, the X window drawn on it, the X
## window its model stores ({} {} is automatic)
proc lx_strips {key} {
    set o {}
    set i -1
    update
    xschem new_schematic switch [lx_drw $key]
    foreach G [lx_gs $key] {
        incr i
        set st [list [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}]]
        if {[string is double -strict [lindex $st 0]]} { set st [lx_fmt $st] }
        lappend o [list [lmap t [wviewer::dget $G traces {}] {wviewer::dget $t expr ?}] \
                        [expr {[string is true -strict [wviewer::dget $G logx 0]] ? 1 : 0}] \
                        [list [format %.4g [xschem getprop rect 2 $i x1]] [format %.4g [xschem getprop rect 2 $i x2]]] $st]
    }
    return $o
}
proc lx_key {key seq} {
    set drw [lx_drw $key]
    catch {raise [winfo toplevel $drw]}
    focus -force $drw
    for {set i 0} {$i < 100 && [focus] ne $drw} {incr i} { update ; after 10 }
    set had [expr {[test_keyboard_where $drw] eq $drw}]
    event generate $drw $seq
    update
    return $had
}
proc lx_axis {key gi label} {
    set m [pcall wviewer::axis_menu_build $key $gi x]
    set n [$m index end]
    for {set i 0} {$i <= $n} {incr i} {
        if {[$m type $i] in {separator tearoff}} { continue }
        if {[$m entrycget $i -label] eq $label} { $m invoke $i ; update ; return 1 }
    }
    return 0
}
proc lx_done {key} {
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    update
}

if {$GUI} {
    group S2073-3 {
        ## (the session's folder is made by lx_session: the files go in after it)
        set key [lx_session s3 tblx]
        lx_tran $::lx_raw 10e-9
        set nf [file join [file dirname $::lx_raw] beside_noise.raw]
        lx_noise $nf 3 5
        pcall wviewer::open $key
        lx_ready $key
        pcall wviewer::attach_raw $key $::lx_raw tran
        pcall wviewer::add_trace $key 0 v(a)
        pcall xschem new_schematic switch [lx_drw $key]
        set rr [pcall xschem raw read $nf noise]
        pcall xschem raw switch [lx_idx tran]
        pcall wviewer::add_graph $key
        set r [pcall wviewer::add_trace $key 1 onoise_spectrum]
        set s [lx_strips $key]
        check "S2073-3 a noise file of 1 kHz to 100 kHz read beside the transient in view, its vector plotted by name on a new strip: that strip is logarithmic and SHOWS ITS OWN SWEEP, 3 .. 5 in powers of ten, and stores that window (it showed the range of both files, -9.602 .. 5: the spectrum in the last two of fourteen decades)" \
            [list $rr $r [pcall xschem raw sim_type] [lindex $s 1]] {1 {} tran {onoise_spectrum 1 {3 5} {3 5}}}
        check "S2073-3 ...the transient's strip beside it is automatic as before and reads the range of both files (the older rule, not changed)" \
            [lindex $s 0] {v(a) 0 {0 1e+05} {{} {}}}
        # S2073-4
        set had [lx_key $key <Control-Key-r>]
        set s [lx_strips $key]
        check "S2073-4 Ctrl-R in the viewer: the strip keeps the window it stores, 3 .. 5 (it no longer follows a load, as a typed range does not)" \
            [list $had [lindex $s 1]] {1 {onoise_spectrum 1 {3 5} {3 5}}}
        check "S2073-3 no background error" $::lx_bg {}
        lx_done $key
    }
    group S2073-5 {
        set key [lx_session s5 tblx]
        lx_tran $::lx_raw 10e-9
        set af [file join [file dirname $::lx_raw] beside_ac.raw]
        lx_ac $af
        pcall wviewer::open $key
        lx_ready $key
        pcall wviewer::attach_raw $key $::lx_raw tran
        pcall wviewer::add_trace $key 0 v(a)
        pcall xschem new_schematic switch [lx_drw $key]
        set rr [pcall xschem raw read $af ac]
        pcall xschem raw switch [lx_idx tran]
        pcall wviewer::add_graph $key
        set r [pcall wviewer::add_trace $key 1 v(c)]
        check "S2073-5 an AC result read beside the transient in view, its net plotted by name on a new strip: the same rule: logarithmic, its own sweep 1 Hz to 1 MHz, stored" \
            [list $rr $r [lindex [lx_strips $key] 1]] {1 {} {v(c) 1 {0 6} {0 6}}}
        check "S2073-5 no background error" $::lx_bg {}
        lx_done $key
    }
    group S2073-6 {
        set key [lx_session s6 tblx]
        lx_ac $::lx_raw
        set tf [file join [file dirname $::lx_raw] beside_tran.raw]
        lx_tran $tf 10e-9 {v(p) v(q)}
        pcall wviewer::open $key
        lx_ready $key
        pcall wviewer::attach_raw $key $::lx_raw ac
        pcall wviewer::add_trace $key 0 v(c)
        pcall xschem new_schematic switch [lx_drw $key]
        set rr [pcall xschem raw read $tf tran]
        pcall xschem raw switch [lx_idx ac]
        pcall wviewer::add_graph $key
        set r [pcall wviewer::add_trace $key 1 v(p)]
        set s1 [lindex [lx_strips $key] 1]
        check "S2073-6 a transient read beside an AC result in view, its net plotted on a new strip: that strip is LINEAR and stores no window, as before (the card names the logarithmic strip; the automatic strips keep the older rule)" \
            [list $rr $r [lrange $s1 0 1] [lindex $s1 3]] {1 {} {v(p) 0} {{} {}}}
        lx_done $key
    }
    group S2073-7 {
        set key [lx_session s7 tblx]
        lx_noise $::lx_raw 3 5
        pcall wviewer::open $key
        lx_ready $key
        pcall wviewer::attach_raw $key $::lx_raw noise
        set r [pcall wviewer::add_trace $key 0 onoise_spectrum]
        check "S2073-7 a noise result that IS the data in view: its strip is logarithmic on the sweep and stores NO window, as before (it follows the next load)" \
            [list $r [lindex [lx_strips $key] 0]] {{} {onoise_spectrum 1 {3 5} {{} {}}}}
        lx_done $key
    }
    group S2073-8 {
        set key [lx_session s8 tblx]
        lx_tran $::lx_raw 10e-9
        set nf [file join [file dirname $::lx_raw] beside_noise.raw]
        lx_noise $nf 3 5
        pcall wviewer::open $key
        lx_ready $key
        pcall wviewer::attach_raw $key $::lx_raw tran
        pcall wviewer::add_trace $key 0 v(a)
        pcall xschem new_schematic switch [lx_drw $key]
        pcall xschem raw read $nf noise
        pcall xschem raw switch [lx_idx tran]
        pcall wviewer::add_graph $key
        set a [lx_axis $key 1 {Log X}]
        set by [wviewer::dget [lindex [lx_gs $key] 1] xkindby -]
        set r [pcall wviewer::add_trace $key 1 onoise_spectrum]
        set s1 [lindex [lx_strips $key] 1]
        check "S2073-8 an empty strip whose Log X the USER chose from its axis menu, then the noise vector plotted on it: the strip stores no window (its kind is the user's, not the plot's)" \
            [list $a $by $r [lrange $s1 0 1] [lindex $s1 3] [wviewer::dget [lindex [lx_gs $key] 1] xkindby -]] {1 user {} {onoise_spectrum 1} {{} {}} user}
        lx_done $key
    }
} else {
    puts "skip: S2073-3 to S2073-8 need a display (the real viewer: the X window drawn on a strip, a real Ctrl-R, the axis menu)"
}

catch {test_scratch_drop $scratch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
