# press_lines_2249.tcl -- shared by the suites of issues 2249 and 2250
# (test_ctrl_press_line_2249.tcl, test_click_line_pick_distance_2250.tcl). Not a suite of its own.
# Sourced FIRST by each of them, before scratch.tcl, with PL_SUITE set to the suite's own file
# (the script the fresh xschem is started with): it holds
#   - what a designer sees of a sheet, by each object's own identity (pl_state), read the same
#     way in the session and in the fresh xschem;
#   - the keys and the presses with a modifier held (pl_key, pl_press, pl_drag, pl_click);
#   - THE FRESH XSCHEM: started by pl_fresh with the suite's own file as its script and the
#     variables T2249_* in its environment, it loads the bench as saved, takes the settings and
#     the view it is told, is given the log's lines by the door's own runner
#     (replay_action_log_run, the proc of Tools > `Replay action log...`), prints where that
#     ended, carries out the steps "one key further on" and prints where each of them ended.

proc pl_idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc pl_devs {} {
    set o {}
    for {set i 0} {$i < [xschem get instances]} {incr i} {
        lappend o [list [xschem getprop instance $i name] [lrange [xschem instance_coord $i] 2 5]]
    }
    lsort $o
}
proc pl_wires {} {
    set w {}
    for {set i 0} {$i < [xschem get wires]} {incr i} { lappend w [lrange [xschem wire_coord $i] 0 3] }
    lsort $w
}
# the WHOLE selection: a device by its name, a wire by where it lies, the rest by kind and number
proc pl_sel {} {
    set o {}
    foreach r [xschem selection] {
        lassign $r t n c
        switch -- $t {
            wire     { lappend o [list wire [lrange [xschem wire_coord $n] 0 3]] }
            instance { lappend o [list inst [xschem getprop instance $n name]] }
            pin      { lappend o [list pin [xschem getprop instance $n name] $c] }
            default  { lappend o [list $t $n $c] }
        }
    }
    lsort $o
}
# the nets that are highlighted
proc pl_hil {} { set h {} ; catch {set h [lsort [xschem list_hilights]]} ; return $h }
proc pl_state {} { list devs [pl_devs] wires [pl_wires] sel [pl_sel] hil [pl_hil] }
# the names of the devices of a state, and where one of them stands
proc pl_names {st} { set o {} ; foreach d [dict get $st devs] { lappend o [lindex $d 0] } ; return $o }
proc pl_place {st nm} { lrange [lindex [lsearch -inline -index 0 [dict get $st devs] $nm] 1] 0 1 }
proc pl_scr {x y} {
    set xo [xschem get xorigin]; set yo [xschem get yorigin]; set zm [xschem get zoom]
    list [expr {int(round(($x+$xo)/$zm))}] [expr {int(round(($y+$yo)/$zm))}]
}
set PL_LAST {400 300}
# a key, with the pointer where it was last (a key with no pointer place reads the screen's corner)
proc pl_key {k {st 0}} { lassign $::PL_LAST mx my ; xschem callback .drw 2 $mx $my $k 0 0 $st ; update idletasks }
proc pl_hover {x y {st 0}} { lassign [pl_scr $x $y] sx sy ; set ::PL_LAST [list $sx $sy] ; xschem callback .drw 6 $sx $sy 0 0 0 $st }
# a click at a place of the sheet with a modifier held (0 none, 1 Shift, 4 Ctrl)
proc pl_click {x y {st 0}} {
    lassign [pl_scr $x $y] sx sy ; set ::PL_LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 $st ; xschem callback .drw 4 $sx $sy 0 1 0 $st
    xschem callback .drw 5 $sx $sy 0 1 0 [expr {$st | 256}] ; update idletasks
}
# a drag from one place of the sheet to another with a modifier held
proc pl_drag {x y x2 y2 {st 0}} {
    pl_hover $x $y $st ; lassign [pl_scr $x $y] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 $st
    for {set i 1} {$i <= 6} {incr i} {
        lassign [pl_scr [expr {$x + ($x2 - $x) * $i / 6.0}] [expr {$y + ($y2 - $y) * $i / 6.0}]] px py
        set ::PL_LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 [expr {$st | 256}]
    }
    xschem callback .drw 5 $px $py 0 1 0 [expr {$st | 256}] ; update idletasks
}
# the settings of the user's form that the gestures read (src/cadence_style_rc), as a script the
# session and the fresh xschem both carry out
set PL_USER {foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants intuitive_interface persistent_command} { set ::$v 1 } ; set ::enable_stretch 0 ; set ::infix_interface 0}
# the other profile: the stock keys and the stock mouse
set PL_STOCK {foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires fluid_enforce_invariants intuitive_interface persistent_command} { set ::$v 0 } ; xschem set intuitive_interface 0 ; set ::enable_stretch 0 ; set ::infix_interface 0}

# ── the fresh xschem ────────────────────────────────────────────────────────────────────
if {[info exists ::env(T2249_CHILD)]} {
    set ::autosave_backup 0
    set ::XSCHEM_LIBRARY_DEFS $::env(T2249_DEFS)
    set ::library_registry_defs_only 1
    set ::XSCHEM_LIBRARY_PATH {}
    set ::no_recent_files 1
    xschem load $::env(T2249_BENCH)
    xschem zoom_full
    if {[catch {uplevel #0 $::env(T2249_PRE)} err]} { puts "CHILD pre RAISED $err" }
    puts "CHILD view [format %.6g [xschem get zoom]]"
    set ok [replay_action_log_run $::env(T2249_CHILD)]
    update idletasks
    puts "CHILD replay $ok"
    puts "CHILD end [pl_state]"
    set i 0
    foreach step $::env(T2249_POST) {
        if {[catch {uplevel #0 $step} err]} { puts "CHILD step $i RAISED $err" }
        update idletasks
        puts "CHILD step $i [pl_state]"
        incr i
    }
    flush stdout
    xschem set_modify 0
    exit 0
}

# The log's lines given to a FRESH xschem (another process, no display, its own view of the bench
# as saved). pre: a script carried out after the load and before the lines (settings, a zoom);
# post: a list of scripts carried out after them, one state printed after each.
# Returns {started-and-ended replay-clean end-state {state after each step} view}.
proc pl_fresh {lines pre post} {
    set d [file join $::scratch fresh_[incr ::pl_fresh_n]]
    file mkdir $d
    set lf [file join $d lines.log]
    set f [open $lf w] ; puts $f [join $lines \n] ; close $f
    set ::env(T2249_CHILD) $lf ; set ::env(T2249_BENCH) $::TB ; set ::env(T2249_DEFS) $::XSCHEM_LIBRARY_DEFS
    set ::env(T2249_PRE) $pre ; set ::env(T2249_POST) $post
    set rc [catch {exec timeout 150 [info nameofexecutable] --nogui --pipe -q --nolog \
                       --script $::PL_SUITE > [file join $d out.txt] 2>@1} err]
    foreach v {T2249_CHILD T2249_BENCH T2249_DEFS T2249_PRE T2249_POST} { unset ::env($v) }
    set out {} ; catch { set fd [open [file join $d out.txt]] ; set out [read $fd] ; close $fd }
    set clean -1 ; set end {} ; set steps {} ; set view {}
    foreach l [split $out \n] {
        if {[regexp {^CHILD replay (\d+)$} $l -> clean]} continue
        if {[regexp {^CHILD view (.*)$} $l -> view]} continue
        if {[regexp {^CHILD end (.*)$} $l -> end]} continue
        if {[regexp {^CHILD step \d+ RAISED} $l]} { lappend steps $l ; continue }
        if {[regexp {^CHILD step \d+ (.*)$} $l -> s]} { lappend steps $s }
    }
    foreach f [glob -nocomplain -directory $d *] { catch {file delete $f} }
    catch {file delete $d}
    list [expr {!$rc}] $clean $end $steps $view
}
set pl_fresh_n 0

# ── the session and its lines given again (the suites source the fixtures after this file) ──
proc logfile {} { xschem get actionlog_filename }
proc logsize {} { set f [logfile] ; expr {$f ne {} && [file exists $f] ? [file size $f] : -1} }
# the lines the log gained, without the `#=` reports that timers write and the mark of the end
proc loggained {n} {
    set fd [open [logfile]] ; seek $fd $n ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split $t \n] {
        if {[string trim $l] ne {} && ![string match {#=*} $l] && $l ne {# end of the steps}} { lappend o $l }
    }
    return $o
}
# the bench as saved, the settings (a script), the view of the whole sheet
proc begin {settings} { fresh ; set ::autosave_backup 0 ; uplevel #0 $settings ; xschem zoom_full ; update idletasks }
# The session: the settings, the steps; then the lines the log gained are given again
#   - in this xschem, on the bench as saved (replay_action_log, the proc the door runs);
#   - in a fresh xschem (pl_fresh), where the steps `further` are carried out after them.
#     `views` is a list of scripts, one fresh xschem for each, carried out there after the
#     settings and before the lines (a zoom); the default is one fresh xschem at its own view.
# The same `further` steps are carried out in the session after its end was read.
# Returns a dict: lines sess (the session's end) more (its states after each further step)
# inproc (this xschem's replay end) raised (it raised) child (the list pl_fresh returns, for
# the first view) children (the same for every view).
proc session {settings steps {further {}} {views {{}}}} {
    begin $settings
    xschem log_action {# end of the steps}   ;# a click held from before these steps is not one of their lines
    set n0 [logsize]
    uplevel #0 $steps
    update idletasks
    set sess [pl_state]
    xschem log_action {# end of the steps}   ;# the last click's line waits for the next line
    set lines [loggained $n0]
    set fs {}
    foreach st $further { uplevel #0 $st ; update idletasks ; lappend fs [pl_state] }
    catch {xschem abort_operation} ; esc ; esc
    set lf [file join $::scratch replay_2249.log]
    set f [open $lf w] ; puts $f [join $lines \n] ; close $f
    begin $settings
    set rc [catch {replay_action_log $lf} err]
    update idletasks
    set here [pl_state]
    catch {xschem abort_operation} ; esc ; esc
    file delete $lf
    set frs {}
    foreach v $views { lappend frs [pl_fresh $lines "$settings ; $v" $further] }
    dict create lines $lines sess $sess more $fs inproc $here raised $rc child [lindex $frs 0] children $frs
}
# The two halves of `session` by themselves, in this xschem (no fresh one): `rec` carries the
# steps out at a view (a script: a zoom) and answers {the lines the log gained, the end, the
# zoom}; `rep` gives lines again on the bench as saved, at a view, and answers {raised, the end}.
proc rec {settings view steps} {
    begin $settings ; uplevel #0 $view ; update idletasks
    xschem log_action {# end of the steps}
    set n0 [logsize]
    uplevel #0 $steps ; update idletasks
    set s [pl_state]
    xschem log_action {# end of the steps}
    set lines [loggained $n0]
    catch {xschem abort_operation} ; esc ; esc
    list $lines $s [format %.5g [xschem get zoom]]
}
proc rep {settings view lines} {
    set lf [file join $::scratch rep_2249.log]
    set f [open $lf w] ; puts $f [join $lines \n] ; close $f
    begin $settings ; uplevel #0 $view ; update idletasks
    set rc [catch {replay_action_log $lf} err]
    update idletasks
    set s [pl_state]
    catch {xschem abort_operation} ; esc ; esc
    file delete $lf
    list $rc $s
}
# a drag through several places of the sheet (a rectangle dragged out and back), a modifier held
proc pl_drag_via {pts {st 0}} {
    lassign [lindex $pts 0] x y
    pl_hover $x $y $st ; lassign [pl_scr $x $y] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 $st
    set px $sx ; set py $sy
    foreach p [lrange $pts 1 end] {
        lassign $p x2 y2
        for {set i 1} {$i <= 4} {incr i} {
            lassign [pl_scr [expr {$x + ($x2 - $x) * $i / 4.0}] [expr {$y + ($y2 - $y) * $i / 4.0}]] px py
            set ::PL_LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 [expr {$st | 256}]
        }
        set x $x2 ; set y $y2
    }
    xschem callback .drw 5 $px $py 0 1 0 [expr {$st | 256}] ; update idletasks
}
# a click's line without the pick distance it ends with (issue 2250), for a row that reads the rest
# 1 when a line ends with `-pick <d>`, <d> a number above 0 (a token that is no number is no distance).
# Where a crosshair stood for the pointer and a wire answered from one snap step only, the word of
# the wire's distance follows it (issue 2385): `-pick <d> -wire <d>`, read and taken off with it.
proc pickword {l} {
    expr {[regexp { -pick (\S+)( -wire (\S+))?$} $l -> d w wd] && [string is double -strict $d] && $d > 0
          && ($w eq {} || ([string is double -strict $wd] && $wd > 0))}
}
proc nopick {lines} { set o {} ; foreach l $lines { if {[pickword $l]} { regsub { -pick \S+( -wire \S+)?$} $l {} l } ; lappend o $l } ; return $o }
# 1 when every `xschem select_at` line of a list ends with `-pick <d>`
proc allpick {lines} { foreach l $lines { if {[string match {xschem select_at *} $l] && ![pickword $l]} { return 0 } } ; return 1 }
# the parts a row reads: the lines, the session's end, its states after each further step
proc parts {r} { list [dict get $r lines] [dict get $r sess] [dict get $r more] }
# 1 when the replay in this xschem and the one in the fresh xschem both ended where the session
# ended, and every further step ended in the fresh xschem where it ended in the session
proc same {r} {
    set sess [dict get $r sess]
    if {[dict get $r raised] || $sess ne [dict get $r inproc]} { return 0 }
    foreach c [dict get $r children] {
        lassign $c ran clean end steps
        if {!$ran || $clean != 1 || $sess ne $end || [dict get $r more] ne $steps} { return 0 }
    }
    return 1
}
proc why {r} {
    set sess [dict get $r sess]
    set o "lines {[dict get $r lines]}"
    foreach {k v} $sess {k2 v2} [dict get $r inproc] { if {$v ne $v2} { append o " ; $k: session {$v} replay here {$v2}" } }
    if {[dict get $r raised]} { append o " ; the replay here raised" }
    set i 0
    foreach c [dict get $r children] {
        lassign $c ran clean end steps view
        foreach {k v} $sess {k3 v3} $end { if {$v ne $v3} { append o " ; fresh xschem $i (zoom $view) $k: session {$v} there {$v3}" } }
        if {[dict get $r more] ne $steps} { append o " ; fresh xschem $i (zoom $view) further: session {[dict get $r more]} there {$steps}" }
        if {!$ran || $clean != 1} { append o " ; fresh xschem $i: ran $ran, replay clean $clean" }
        incr i
    }
    return $o
}
proc selof {st} { dict get $st sel }
