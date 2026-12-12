# tests/headless/test_wave_pan_line_axes_form_2207.tcl -- issue 2207: four
# small things of the Waveform Viewer's Graph > `Axes...` form, its drags and
# its pans.
#
# The user's cards
# (`four-older-small-things-of-the-viewers-axes-form-and-its-drags`, answered
# `build`; `a-shift-wheel-notch-and-an-arrow-key-write-no-line-in-the-session-log`,
# answered `build`):
#   one    Graph > `Axes...` has a smallest size: dragged shorter it cut OK
#          and Cancel
#   two    a middle-button drag UNDER the X axis of a logarithmic strip of a
#          transient (a sweep that starts at zero) no longer empties the strip
#   three  `Axes...` left up while its strip is deleted: OK moves the form to
#          a strip there is and says `that strip was deleted: pick another in
#          Graph:`; nothing is written
#   four   a pan writes its line in the session log, whatever the gesture (a
#          Shift-wheel notch, the keys Left and Right, the plain wheel, the
#          keys Up and Down, the middle button in a plot, over the Y numbers
#          and under the X axis), and takes no step of the undo, as before
#
# Issue    doc/claude/issues/2207-*.md
# Code     src/wave_viewer.tcl wviewer::pan_x, wviewer::wheel,
#          wviewer::btn2_filter, wviewer::pan_note, wviewer::zoom_to,
#          wviewer::axes_dialog, wviewer::axes_minsize, wviewer::axes_ok,
#          wviewer::axes_moved, wviewer::axes_load, wviewer::axes_gone_text;
#          src/callback.c waves_callback()
# Fixture  tests/headless/wave_xy_lib.tcl (its header)
#
# Bands (both arms)
#   V2207-A  the sentence of thing three; wviewer::zoom_to with a third word
#            that is neither `zoom` nor `pan`
# Bands (display arm only)
#   V2207-1  thing one: the form made 60 pixels shorter keeps its height and
#            its buttons; with a sentence of several lines up at that size the
#            buttons are still inside it
#   V2207-2  thing two: the drag under the Log X strip from the full view and
#            from a box; every strip on one real span of the run
#   V2207-3  thing three: the strip deleted under the form, OK; the cure
#            followed (another strip picked, a range typed, OK)
#   V2207-U  a pan is no step of the undo, by any of the gestures
#   V2207-7  thing two on a graph embedded in a SHEET (the engine's drag is
#            shared by the Waveforms window and by graphs drawn on a sheet)
#   V2207-8  the same drag over a sweep with NO value above zero comes back
#            and leaves the window as it was, in the viewer and on a sheet.
#            Before, the program never came back from the first motion, so
#            each state runs in a CHILD xschem started under `timeout`: a hang
#            is a named red of its row and never a stall of this suite. The
#            control: a sweep above zero lands where the pointer's share of
#            the strip's width puts it
#   V2207-9  `Axes...` up, a strip ABOVE its strip deleted, OK: nothing is
#            written, the form says its sentence; the cure followed
# Band (display arm with the session log on: --logdir)
#   V2207-4  thing four: ONE live line per pan, by each gesture; a middle
#            press let go where it was writes none
#   V2207-5  a session of zooms and pans given again on a viewer built the
#            same way ends on the session's windows, X and Y, strip for strip,
#            and on its count of undo steps; the same lines without the pans'
#            do not (the control)
#   V2207-6  the same with Graph > `Shared X Axis` on
#
# The clock of a zoom burst is this suite's own (wviewer::zoom_clock): no row
# waits for the real one.
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_pan_line_axes_form_2207
#   tests/headless/run_suites.sh test_wave_pan_line_axes_form_2207
#   tests/headless/run_suites.sh --logdir test_wave_pan_line_axes_form_2207

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_pan_line_axes_form_2207]
source [file join [file dirname [info script]] wave_xy_lib.tcl]
set ::autosave_backup 0
set ::v_self [file normalize [info script]]

## the X and the Y window of strip gi as its rect holds them (powers of ten
## on a logarithmic axis)
proc v_raw {key gi} {
    if {[catch {
        xschem new_schematic switch [ms_drw $key]
        set r [list [xschem getprop rect 2 $gi x1] [xschem getprop rect 2 $gi x2] \
                    [xschem getprop rect 2 $gi y1] [xschem getprop rect 2 $gi y2]]
    } e]} { return ERR:$e }
    return $r
}
proc v_raws {key} { set o {} ; set i -1 ; foreach lg [ms_logs $key] { incr i ; lappend o [v_raw $key $i] } ; return $o }
## 1 when two windows read the same numbers: each end within a
## hundred-thousandth of its size (a rect keeps eight figures of an end)
proc v_same {a b} {
    if {[llength $a] != [llength $b] || ![llength $a]} { return 0 }
    foreach x $a y $b {
        if {![string is double -strict $x] || ![string is double -strict $y]} { return 0 }
        if {abs($x - $y) > 1e-5 * (abs($x) + abs($y)) && abs($x - $y) > 1e-30} { return 0 }
    }
    return 1
}
proc v_sames {as bs} {
    if {[llength $as] != [llength $bs]} { return SIZE }
    return [lmap a $as b $bs {v_same $a $b}]
}
## the X span of every strip as VALUES
proc v_spans {key} {
    set o {} ; set i -1
    foreach lg [ms_logs $key] {
        incr i
        set w [lrange [v_raw $key $i] 0 1]
        set s {}
        foreach v $w {
            if {![string is double -strict $v]} { set s NOT-A-NUMBER ; break }
            lappend s [expr {$lg ? pow(10.0, $v) : double($v)}]
        }
        lappend o $s
    }
    return $o
}
## a pixel inside the plot box of strip gi
proc v_pt {key gi {fx 0.4} {fy 0.5}} {
    set b {}
    for {set i 0} {$i < 200} {incr i} {
        set b [ms_box $key $gi]
        if {[llength $b] == 4} { break }
        update ; after 20
    }
    if {[llength $b] != 4} { return {} }
    lassign $b x1 y1 x2 y2
    return [list [expr {$x1 + int(($x2 - $x1) * $fx)}] [expr {$y1 + int(($y2 - $y1) * $fy)}]]
}
## a right-button box in strip gi from the share fa to fb of its width
proc v_box {key gi fa fb} {
    lassign [v_pt $key $gi $fa 0.75] pa ya
    lassign [v_pt $key $gi $fb 0.4] pb yb
    if {$pa eq {} || $pb eq {}} { return NOBOX }
    ms_ev $key <Motion> -x $pa -y $ya -state 0
    ms_ev $key <ButtonPress-3> -x $pa -y $ya -state 0
    ms_ev $key <B3-Motion> -x [expr {($pa + $pb) / 2}] -y [expr {($ya + $yb) / 2}] -state 1024
    ms_ev $key <B3-Motion> -x $pb -y $yb -state 1024
    ms_ev $key <ButtonRelease-3> -x $pb -y $yb -state 1024
    ms_ctx $key
    return ok
}
set ::v_clock 1000000
catch {rename wviewer::zoom_clock wviewer::__v_zoom_clock}
proc wviewer::zoom_clock {} { return $::v_clock }
## `n` wheel notches with the pointer in strip gi: btn 4 is up, 5 down; state
## 0 plain, 1 Shift, 4 Ctrl, 5 Ctrl-Shift
proc v_wheel {key gi btn state {n 1} {gap 10000}} {
    lassign [v_pt $key $gi] px py
    if {$px eq {}} { return NOBOX }
    ms_ev $key <Motion> -x $px -y $py -state 0
    for {set i 0} {$i < $n} {incr i} {
        incr ::v_clock $gap
        ms_ev $key <ButtonPress-$btn> -x $px -y $py -state $state
        ms_ev $key <ButtonRelease-$btn> -x $px -y $py -state $state
    }
    ms_ctx $key
    return ok
}
## a key with the pointer in strip gi, the keyboard on the plot first
proc v_key {key gi sym {state 0}} {
    lassign [v_pt $key $gi] px py
    if {$px eq {}} { return NOBOX }
    if {![ms_focus $key]} { return NOFOCUS }
    incr ::v_clock 10000
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <KeyPress-$sym> -x $px -y $py -state $state
    ms_ev $key <KeyRelease-$sym> -x $px -y $py -state $state
    ms_ctx $key
    return ok
}
## a middle-button drag in strip gi, `dx` pixels along, begun at 40% of its
## plot box's width and `dy` pixels under the box's lower edge (below zero:
## inside the plot, the pan; above: under the X axis, the engine's positioning)
proc v_mmb {key gi dx dy} {
    set b {}
    for {set i 0} {$i < 200} {incr i} {
        set b [ms_box $key $gi]
        if {[llength $b] == 4} { break }
        update ; after 20
    }
    if {[llength $b] != 4} { return NOBOX }
    lassign $b x1 y1 x2 y2
    set px [expr {$x1 + int(($x2 - $x1) * 0.4)}]
    set py [expr {$y2 + $dy}]
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
    ms_ev $key <B2-Motion> -x [expr {$px + $dx / 2}] -y $py -state 512
    ms_ev $key <B2-Motion> -x [expr {$px + $dx}] -y $py -state 512
    ms_ev $key <ButtonRelease-2> -x [expr {$px + $dx}] -y $py -state 512
    ms_ctx $key
    return ok
}
## a middle-button drag over the Y numbers of strip gi (left of its plot
## box), `dy` pixels down: the engine's pan of that strip's Y
proc v_mmb_y {key gi dy} {
    set b {}
    for {set i 0} {$i < 200} {incr i} {
        set b [ms_box $key $gi]
        if {[llength $b] == 4} { break }
        update ; after 20
    }
    if {[llength $b] != 4} { return NOBOX }
    lassign $b x1 y1 x2 y2
    set px [expr {$x1 - 18}]
    set py [expr {($y1 + $y2) / 2}]
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
    ms_ev $key <B2-Motion> -x $px -y [expr {$py + $dy / 2}] -state 512
    ms_ev $key <B2-Motion> -x $px -y [expr {$py + $dy}] -state 512
    ms_ev $key <ButtonRelease-2> -x $px -y [expr {$py + $dy}] -state 512
    ms_ctx $key
    return ok
}
## what the Command window is told while `script` runs
proc v_said {script} {
    set ::v_lines {}
    rename ::wviewer::echo ::wviewer::echo_v2207
    proc ::wviewer::echo {args} { lappend ::v_lines [lindex $args 0] ; return }
    catch {uplevel 1 $script}
    rename ::wviewer::echo {}
    rename ::wviewer::echo_v2207 ::wviewer::echo
    return $::v_lines
}
## the untitled sheet in memory emptied, and not left modified
proc v_wipe {} {
    catch {xschem select_all}
    catch {xschem delete}
    catch {xschem unselect_all}
    catch {xschem set_modify 0}
}
## the count of steps `u` can take back
proc v_depth {key} { set n -1 ; catch {set n [llength $::wviewer::undo_hist($key)]} ; return $n }
## three strips of a transient of 10 ns, the third on Log X; `box` 1: a
## right-button box on the first strip (every strip on one span above zero)
proc v_three {sub {box 1} {shared 0}} {
    set key [ms_three $sub]
    if {$shared} { ms_shared $key 1 }
    if {$box} { v_box $key 0 0.3 0.6 }
    pcall wviewer::clear_history $key
    return $key
}

## a transient result file whose time column is `times`
proc v_rawfile {path times} {
    set np [llength $times]
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: v2207 fixture\nDate: Mon Dec  7 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    set i 0
    foreach t $times {
        set a [expr {$np > 1 ? $i / ($np - 1.0) : 0.5}]
        puts -nonewline $f [binary format q3 [list $t $a [expr {1.0 - $a}]]]
        incr i
    }
    close $f
}
proc v_lin {a b n} { set o {} ; for {set i 0} {$i < $n} {incr i} { lappend o [expr {$a + ($b - $a) * $i / ($n - 1.0)}] } ; return $o }
## two strips over a result whose sweep is `times`, the second on Log X
proc v_two {sub times} {
    set key [ms_session $sub tbms]
    v_rawfile $::ms_raw $times
    pcall wviewer::open $key
    ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw tran
    pcall wviewer::add_trace $key 0 v(a)
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key 1 v(b)
    update
    ms_axis $key 1 {Log X}
    update
    return $key
}
## 1 when every end of the windows `ws` is a finite number
proc v_finite {ws} {
    foreach w $ws { foreach v $w {
        if {![string is double -strict $v] || $v != $v || abs($v) > 1e300} { return 0 }
    } }
    return 1
}
## THE CHILD of band V2207-8 (this file started again with V2207_CHILD set):
## one state, event by event, a line printed after each; it ends by itself
## when the program comes back, and at its start's `timeout` when it does not
if {[info exists ::env(V2207_CHILD)]} {
    proc v_say {t} { puts "V2207-CHILD $t" ; flush stdout }
    if {!$GUI} { v_say NOGUI ; exit 0 }
    switch -- $::env(V2207_CHILD) {
        viewer {
            set key [v_two cv [v_lin -5e-9 0 21]]
            set w0 [v_raws $key]
            lassign [ms_box $key 1] x1 y1 x2 y2
            set px [expr {$x1 + int(($x2 - $x1) * 0.4)}] ; set py [expr {$y2 + 8}]
            ms_ev $key <Motion> -x $px -y $py -state 0
            ms_ev $key <ButtonPress-2> -x $px -y $py -state 0
            v_say pressed
            ms_ev $key <B2-Motion> -x [expr {$px + 15}] -y $py -state 512
            v_say "motion-1 [v_finite [v_raws $key]]"
            ms_ev $key <B2-Motion> -x [expr {$px + 30}] -y $py -state 512
            ms_ev $key <ButtonRelease-2> -x [expr {$px + 30}] -y $py -state 512
            update
            v_say "released finite=[v_finite [v_raws $key]] same=[expr {[v_raws $key] eq $w0}] bg=[llength $::ms_bg]"
            ms_done $key
        }
        sheet {
            catch {xschem new_schematic switch .drw}
            v_wipe
            xschem set rectcolor 2
            xschem rect 0 0 800 400 -1 {flags=graph logx=1 x1=-9 x2=-8 y1=0 y2=1} 0
            catch {xschem raw clear}
            xschem raw new v2207_nonpos.raw tran time -5e-9 0 2.5e-10
            xschem raw add v_a {time 1e8 *}
            xschem setprop rect 2 0 node v_a
            xschem unselect_all
            catch {wm deiconify .} ; catch {raise .}
            for {set i 0} {$i < 100} {incr i} { catch {update} ; if {[winfo exists .drw] && [winfo ismapped .drw]} { break } ; after 20 }
            catch {xschem zoom_full} ; catch {update}
            set z [xschem get zoom] ; set xo [xschem get xorigin] ; set yo [xschem get yorigin]
            set px [expr {int((800 * 0.4 + $xo) / $z)}] ; set py [expr {int((400 * 0.5 + $yo) / $z)}]
            set yb $py ; while {$yb < $py + 2000 && [xschem get graph_plotbox_at 0 $px $yb]} { incr yb } ; set yu [expr {$yb + 6}]
            set w0 [list [xschem getprop rect 2 0 x1] [xschem getprop rect 2 0 x2]]
            xschem callback .drw 6 $px $yu 0 0 0 0
            xschem callback .drw 4 $px $yu 0 2 0 0
            v_say "pressed inplot=[xschem get graph_plotbox_at 0 $px $py]"
            xschem callback .drw 6 [expr {$px + 30}] $yu 0 0 0 512
            v_say motion-1
            xschem callback .drw 5 [expr {$px + 30}] $yu 0 2 0 512
            update
            set w1 [list [xschem getprop rect 2 0 x1] [xschem getprop rect 2 0 x2]]
            v_say "released finite=[v_finite [list $w1]] same=[expr {$w1 eq $w0}] bg=[llength $::ms_bg]"
            catch {xschem raw clear}
            v_wipe
        }
        default { v_say "no such case" }
    }
    catch {test_scratch_drop $scratch}
    exit 0
}
## one state of band V2207-8 in a child xschem under `timeout`: what its last
## line said, or the named red of a child that never came back
proc v_child {case {secs 40}} {
    set rc [catch {exec /usr/bin/env DISPLAY=[winfo screen .] V2207_CHILD=$case timeout $secs \
                     [info nameofexecutable] --pipe -q --nolog --script $::v_self 2>@1} out opts]
    set last {}
    foreach l [split $out \n] { if {[string match {V2207-CHILD *} $l]} { set last [string range $l 12 end] } }
    if {$rc && [lindex [dict get $opts -errorcode] 2] == 124} {
        return "NEVER CAME BACK: the child was ended by its timeout of $secs s; its last line: '$last'"
    }
    return $last
}

# ------------------------------------------------------------ both arms
group V2207-A {
    check "V2207-A1 the sentence of a form whose strip was deleted is the card's, and names the cure" \
        [pcall wviewer::axes_gone_text] {that strip was deleted: pick another in Graph:}
    set said [v_said { set r [pcall wviewer::zoom_to no/such/viewer {0 {x1 0 x2 1}} sideways] }]
    check "V2207-A2 `wviewer::zoom_to` with a third word that is neither `zoom` nor `pan` answers 0 and says ONE sentence that names both words; nothing is tried" \
        [list $r [llength $said] [string match {*neither zoom nor pan*Nothing was changed.*} [lindex $said 0]]] {0 1 1}
    set said [v_said { set r [pcall wviewer::zoom_to no/such/viewer {0 {x1 0 x2 1}} pan] }]
    check "V2207-A3 the word `pan` is taken: for a viewer that is not open the command answers 0 with the sentence of a zoom's line (`no waveform viewer window is open`)" \
        [list $r [llength $said] [string match {*no waveform viewer window is open*} [lindex $said 0]]] {0 1 1}
}

if {$GUI} {
    # ---------------------------------------------------------- thing one
    group V2207-1 {
        set key [v_three v1 0]
        set aw [pcall wviewer::axes_dialog $key]
        for {set i 0} {$i < 200} {incr i} { update ; if {[winfo exists $aw] && [winfo ismapped $aw]} { break } ; after 20 }
        update idletasks ; update
        set h0 [winfo height $aw]
        set w0 [winfo width $aw]
        set min [wm minsize $aw]
        check "V2207-1 fixture: Graph > `Axes...` is up, with OK and Cancel inside it" \
            [list [winfo ismapped $aw] [expr {[winfo rooty $aw.btns] + [winfo height $aw.btns] <= [winfo rooty $aw] + $h0}]] {1 1}
        check "V2207-1 THE FORM HAS A SMALLEST SIZE: the size it asked for when it came up (before: 1 by 1, any size)" \
            [list [expr {[lindex $min 0] >= [winfo reqwidth $aw] - 1 && [lindex $min 0] > 100}] [expr {[lindex $min 1] >= [winfo reqheight $aw] - 1 && [lindex $min 1] > 100}]] {1 1}
        ## the card's measure: the form made 60 pixels shorter
        wm geometry $aw ${w0}x[expr {$h0 - 60}]
        for {set i 0} {$i < 50} {incr i} { update ; after 20 }
        set h1 [winfo height $aw]
        check "V2207-1 MADE 60 PIXELS SHORTER the form keeps its height, and OK and Cancel end inside it (before: the buttons ended 54 pixels under the form's lower edge)" \
            [list [expr {$h1 >= $h0 - 1}] [expr {[winfo rooty $aw.btns] + [winfo height $aw.btns] <= [winfo rooty $aw] + $h1}]] {1 1}
        ## a sentence of several lines at a size the form HOLDS: its row gives way, not the buttons
        wm geometry $aw ${w0}x$h0
        update
        $aw.x1 delete 0 end ; $aw.x1 insert 0 abc
        $aw.btns.proceed invoke
        for {set i 0} {$i < 50} {incr i} { update ; after 20 }
        set t [$aw.err cget -text]
        check "V2207-1 A REFUSAL OF SEVERAL LINES in a form held at its smallest size: the sentence is up, and OK and Cancel still end inside the form" \
            [list [string match {X min: 'abc' is not a finite number*} $t] [expr {[winfo reqheight $aw] > $h0}] \
                  [expr {[winfo rooty $aw.btns] + [winfo height $aw.btns] <= [winfo rooty $aw] + [winfo height $aw]}] \
                  [expr {[winfo height $aw.err] >= [font metrics AseLabelFont -linespace] - 1}]] {1 1 1 1}
        pcall wviewer::axes_cancel $key
        ## A FORM SIZED BY HAND (the rule of issue 1925: the height is the
        ## larger of what the user set and what the form asks for), with the
        ## stock fonts and with a larger one: the refusal's lines asked
        ## against the lines in view, and the height after the sentence went
        ## the larger font is the BASE font's (what a settings file sets): the
        ## form's own fonts are made again from it when the form is made, so it
        ## is set before; each row reads the font the sentence's label carries
        set saved [font configure TkDefaultFont]
        set stock [list [font actual TkDefaultFont -family] [font actual TkDefaultFont -size]]
        foreach {fnm fam fsz} {{the stock fonts} {} {} {a larger font (DejaVu Sans 12)} {DejaVu Sans} 12} {
            if {$fam ne {}} { font configure TkDefaultFont -family $fam -size $fsz ; catch {font configure AseBodyFont -family $fam -size $fsz} }
            pcall wviewer::strip_worked $key 2
            set aw [pcall wviewer::axes_dialog $key]
            for {set i 0} {$i < 200} {incr i} { update ; if {[winfo exists $aw] && [winfo ismapped $aw]} { break } ; after 20 }
            update idletasks ; update
            set uw [expr {[winfo width $aw] + 40}] ; set uh [expr {[winfo height $aw] + 6}]
            wm geometry $aw ${uw}x$uh
            for {set i 0} {$i < 50} {incr i} { update ; after 20 }
            set held [winfo height $aw]
            $aw.x1 delete 0 end ; $aw.x1 insert 0 abc
            $aw.btns.proceed invoke
            for {set i 0} {$i < 50} {incr i} { update ; after 20 }
            set ef [$aw.err cget -font]
            set carried [list [font actual $ef -family] [font actual $ef -size]]
            set ls [font metrics $ef -linespace]
            set asked [expr {int(round([winfo reqheight $aw.err] / double($ls)))}]
            set vis [expr {min([winfo height $aw.err], [winfo rooty $aw] + [winfo height $aw] - [winfo rooty $aw.err])}]
            set shown [expr {min($asked, int(($vis + 1) / $ls))}]
            set bend [expr {[winfo rooty $aw.btns] + [winfo height $aw.btns]}]
            check "V2207-1 A FORM SIZED BY HAND, $fnm: a refusal of several lines is IN VIEW WHOLE (lines asked against lines shown; before this pass: one line of them), the form grew for it, and OK and Cancel end inside the form and on the screen" \
                [list $carried [expr {$held == $uh}] [expr {$asked >= 3}] [list asked $asked shown $shown] [expr {[winfo height $aw] > $uh}] \
                      [expr {$bend <= [winfo rooty $aw] + [winfo height $aw] && $bend <= [winfo screenheight $aw]}]] \
                [list [expr {$fam ne {} ? [list $fam $fsz] : $stock}] 1 1 [list asked $asked shown $asked] 1 1]
            ## THE FORM CLOSED BY ITS CORNER (it has no script for it: the
            ## window is destroyed and wviewer::axes_cancel does not run): the
            ## height noted for this form is not left for the next one
            set left1 [info exists ::wviewer::axl($key,left)]
            set proto [wm protocol $aw WM_DELETE_WINDOW]
            destroy $aw
            update
            set aw [pcall wviewer::axes_dialog $key]
            for {set i 0} {$i < 200} {incr i} { update ; if {[winfo exists $aw] && [winfo ismapped $aw]} { break } ; after 20 }
            check "V2207-1 THE FORM CLOSED BY ITS CORNER, $fnm: the height noted for a form that grew is dropped where the next form is made (it was left there, and a new form of that very height took it for the user's)" \
                [list $proto $left1 [info exists ::wviewer::axl($key,left)]] {{} 1 0}
            pcall wviewer::axes_cancel $key
            ## the sentence that goes: the form's strip deleted, OK (the
            ## sentence of thing three), another strip picked (it comes down)
            set aw [pcall wviewer::axes_dialog $key]
            for {set i 0} {$i < 200} {incr i} { update ; if {[winfo exists $aw] && [winfo ismapped $aw]} { break } ; after 20 }
            update idletasks ; update
            wm geometry $aw ${uw}x$uh
            for {set i 0} {$i < 50} {incr i} { update ; after 20 }
            pcall wviewer::delete_items {2} {} {} $key
            update
            $aw.btns.proceed invoke
            for {set i 0} {$i < 50} {incr i} { update ; after 20 }
            set t [$aw.err cget -text]
            set hs [winfo height $aw]
            set fits [expr {[winfo height $aw.err] >= [winfo reqheight $aw.err] - 1}]
            $aw.graph set 0
            event generate $aw.graph <<ComboboxSelected>>
            for {set i 0} {$i < 50} {incr i} { update ; after 20 }
            check "V2207-1 A FORM SIZED BY HAND, $fnm: with the sentence of a deleted strip up the form is no shorter than the user made it and the sentence is whole; WHEN THE SENTENCE GOES (a strip picked) the form is back at the height the user set" \
                [list $t [expr {$hs >= $uh}] $fits [$aw.err cget -text] [expr {[winfo height $aw] == $uh}]] \
                [list {that strip was deleted: pick another in Graph:} 1 1 {} 1]
            pcall wviewer::axes_cancel $key
            pcall wviewer::add_graph $key
            pcall wviewer::add_trace $key 2 v(b)
            update
        }
        font configure TkDefaultFont {*}$saved
        catch {font configure AseBodyFont -family [lindex $stock 0] -size [lindex $stock 1]}
        ms_done $key
        check "V2207-1 no error in the background" $::ms_bg {}
    }
    # ---------------------------------------------------------- thing two
    group V2207-2 {
        foreach {nm box} {{the full view} 0 {a box} 1} {
            set key [v_three v2$box 0]
            if {$box} { v_box $key 2 0.35 0.7 }
            pcall wviewer::clear_history $key
            set r0 [lindex [v_raw $key 2] 0]
            set b [v_mmb $key 2 60 8]
            set lg [lrange [v_raw $key 2] 0 1]
            set sp [v_spans $key]
            set real {}
            foreach w $sp { lappend real [expr {[llength $w] == 2 && [lindex $w 0] > 1e-11 && [lindex $w 1] < 1e-7 && [lindex $w 1] - [lindex $w 0] > 1e-11}] }
            check "V2207-2 A MIDDLE-BUTTON DRAG UNDER THE X AXIS OF THE LOG X STRIP of a transient that starts at time zero, from $nm: the strip moved and shows powers of ten of the run (above -11; before: about -23, an empty strip), and every strip is on one real span inside the run" \
                [list $b [expr {[lindex $lg 0] != $r0}] [expr {[lindex $lg 0] > -11 && [lindex $lg 1] < -7}] $real [v_sames $sp [lrepeat 3 [lindex $sp 2]]]] {ok 1 1 {1 1 1} {1 1 1}}
            ms_done $key
        }
        check "V2207-2 no error in the background" $::ms_bg {}
    }
    # ---------------------------------------------------------- thing three
    group V2207-3 {
        set key [v_three v3 0]
        pcall wviewer::strip_worked $key 2
        set aw [pcall wviewer::axes_dialog $key]
        update
        set on [$aw.graph get]
        pcall wviewer::delete_items {2} {} {} $key
        update
        set d0 [v_depth $key]
        set st0 [lmap i {0 1} {ms_stored $key $i}]
        set raws0 [v_raws $key]
        $aw.x1 delete 0 end ; $aw.x1 insert 0 1n
        $aw.x2 delete 0 end ; $aw.x2 insert 0 2n
        $aw.btns.proceed invoke
        update
        set up [winfo exists $aw]
        set t [expr {$up ? [$aw.err cget -text] : {FORM GONE}}]
        set box [expr {$up ? [$aw.graph get] : {}}]
        set vals [expr {$up ? [$aw.graph cget -values] : {}}]
        check "V2207-3 fixture: the form opened on the third strip, and that strip was deleted under it" [list $on [llength [ms_gs $key]]] {2 2}
        check "V2207-3 OK FOR A STRIP THAT WAS DELETED: the form stays up, says `that strip was deleted: pick another in Graph:` (before: `no such graph '2'`), its box names a strip there is and lists the two that are left" \
            [list $up $t [expr {$box in {0 1}}] $vals] {1 {that strip was deleted: pick another in Graph:} 1 {0 1}}
        check "V2207-3 NOTHING IS WRITTEN: no strip's stored X, no window on screen and no step of the undo changed, and the fields no longer hold what was typed for the strip that is gone" \
            [list [lmap i {0 1} {ms_stored $key $i}] [v_sames [v_raws $key] $raws0] [v_depth $key] [expr {$up ? [list [$aw.x1 get] [$aw.x2 get]] : {}}]] \
            [list $st0 {1 1} $d0 [list [lindex [wviewer::axes_shown [lindex [ms_gs $key] $box] [lindex [wviewer::view_take $key] $box]] 1] [lindex [wviewer::axes_shown [lindex [ms_gs $key] $box] [lindex [wviewer::view_take $key] $box]] 3]]]
        ## the cure, followed: another strip picked in Graph:, a range typed, OK
        $aw.graph set 0
        event generate $aw.graph <<ComboboxSelected>>
        update
        set t2 [$aw.err cget -text]
        $aw.x1 delete 0 end ; $aw.x1 insert 0 1n
        $aw.x2 delete 0 end ; $aw.x2 insert 0 2n
        $aw.btns.proceed invoke
        update
        check "V2207-3 THE CURE FOLLOWED: a strip picked in `Graph:` takes the sentence down; a range typed and OK closes the form and that strip, and no other, stores the range" \
            [list $t2 [winfo exists $aw] [ms_stored $key 0] [ms_stored $key 1]] [list {} 0 {1e-9 2e-9} [lindex $st0 1]]
        ms_done $key
        check "V2207-3 no error in the background" $::ms_bg {}
    }
    # ------------------------------- a strip ABOVE the form's strip deleted
    group V2207-9 {
        set key [v_three v9 0]
        pcall wviewer::strip_worked $key 1
        set aw [pcall wviewer::axes_dialog $key]
        update
        set on [$aw.graph get]
        pcall wviewer::delete_items {0} {} {} $key
        update
        set d0 [v_depth $key]
        set st0 [lmap i {0 1} {ms_stored $key $i}]
        set raws0 [v_raws $key]
        $aw.x1 delete 0 end ; $aw.x1 insert 0 1n
        $aw.x2 delete 0 end ; $aw.x2 insert 0 2n
        $aw.btns.proceed invoke
        update
        set up [winfo exists $aw]
        check "V2207-9 fixture: the form opened on the second strip of three, and the strip ABOVE it was deleted: two strips are left and the form's number still names one" \
            [list $on [llength [ms_gs $key]] [ms_trs $key]] {1 2 {v(b) v(b)}}
        check "V2207-9 OK AFTER A STRIP ABOVE THE FORM'S STRIP WAS DELETED: NOTHING IS WRITTEN into any strip (before: the typed range went into the strip that took the number, with no word), no step of the undo, the form stays up and says `the strips changed: pick the strip again in Graph:`, its box lists the two strips left" \
            [list [lmap i {0 1} {ms_stored $key $i}] [v_sames [v_raws $key] $raws0] [v_depth $key] $up \
                  [expr {$up ? [$aw.err cget -text] : {FORM GONE}}] [expr {$up ? [$aw.graph cget -values] : {}}]] \
            [list $st0 {1 1} $d0 1 {the strips changed: pick the strip again in Graph:} {0 1}]
        if {$up} {
            $aw.graph set 0
            event generate $aw.graph <<ComboboxSelected>>
            update
            set t2 [$aw.err cget -text]
            $aw.x1 delete 0 end ; $aw.x1 insert 0 1n
            $aw.x2 delete 0 end ; $aw.x2 insert 0 2n
            $aw.btns.proceed invoke
            update
            check "V2207-9 THE CURE FOLLOWED: a strip picked in `Graph:` takes the sentence down; a range typed and OK closes the form and that strip, and no other, stores the range" \
                [list $t2 [winfo exists $aw] [ms_stored $key 0] [ms_stored $key 1]] [list {} 0 {1e-9 2e-9} [lindex $st0 1]]
        }
        catch {pcall wviewer::axes_cancel $key}
        ms_done $key
        ## A STRIP DRAGGED TO ANOTHER PLACE while the form is up (what the
        ## release of a strip's drag calls: wviewer::move_strip): the count of
        ## strips is the same, the form's number names another strip
        set key [v_three v9m 0]
        pcall wviewer::strip_worked $key 0
        set aw [pcall wviewer::axes_dialog $key]
        update
        set on [$aw.graph get]
        set mv [pcall wviewer::move_strip 0 1 $key]
        update
        set d0 [v_depth $key]
        set st0 [lmap i {0 1 2} {ms_stored $key $i}]
        $aw.x1 delete 0 end ; $aw.x1 insert 0 1n
        $aw.x2 delete 0 end ; $aw.x2 insert 0 2n
        $aw.btns.proceed invoke
        update
        set up [winfo exists $aw]
        check "V2207-9 fixture: the form opened on the first strip of three (v(a)), and that strip was dragged to the second place: three strips still, the form's number now names the strip of v(b)" \
            [list $on $mv [ms_trs $key]] {0 1 {v(b) v(a) v(b)}}
        check "V2207-9 OK AFTER THE FORM'S STRIP WAS DRAGGED TO ANOTHER PLACE: NOTHING IS WRITTEN into any strip (before: the typed range went into the strip that took the number, with no word), no step of the undo, the form stays up and says `the strips changed: pick the strip again in Graph:`" \
            [list [lmap i {0 1 2} {ms_stored $key $i}] [v_depth $key] $up [expr {$up ? [$aw.err cget -text] : {FORM GONE}}]] \
            [list $st0 $d0 1 {the strips changed: pick the strip again in Graph:}]
        catch {pcall wviewer::axes_cancel $key}
        ## the control: with nothing moved an OK still writes
        pcall wviewer::strip_worked $key 1
        set aw [pcall wviewer::axes_dialog $key]
        update
        set on [$aw.graph get]
        set st1 [lmap i {0 1 2} {ms_stored $key $i}]
        $aw.x1 delete 0 end ; $aw.x1 insert 0 1n
        $aw.x2 delete 0 end ; $aw.x2 insert 0 2n
        $aw.btns.proceed invoke
        update
        check "V2207-9 the control: WITH NOTHING MOVED an OK still writes: the form closes and its strip, and no other, stores the range" \
            [list $on [winfo exists $aw] [lmap i {0 1 2} {ms_stored $key $i}]] [list 1 0 [lreplace $st1 1 1 {1e-9 2e-9}]]
        catch {pcall wviewer::axes_cancel $key}
        ms_done $key
        check "V2207-9 no error in the background" $::ms_bg {}
    }
    # ---------------------------------------------------------- a pan is no step
    group V2207-U {
        set key [v_three vu]
        v_wheel $key 0 4 4
        set d0 [v_depth $key]
        set o {}
        foreach {nm script} {
            shift-wheel {v_wheel $key 1 4 1}
            key-Left    {v_key $key 2 Left}
            plain-wheel {v_wheel $key 0 4 0}
            key-Up      {v_key $key 1 Up}
            mmb-plot    {v_mmb $key 0 60 -40}
            mmb-axis    {v_mmb $key 0 60 8}
            mmb-y       {v_mmb_y $key 1 30}
        } {
            set w0 [v_raws $key]
            set r [eval $script]
            lappend o [list $nm $r [expr {[v_raws $key] ne $w0}] [v_depth $key]]
        }
        check "V2207-U A PAN IS NO STEP OF THE UNDO, as before: after a Ctrl-wheel notch (one step) each pan moves a window and the count of steps stays" \
            $o [lmap nm {shift-wheel key-Left plain-wheel key-Up mmb-plot mmb-axis mmb-y} {list $nm ok 1 $d0}]
        ms_done $key
        check "V2207-U no error in the background" $::ms_bg {}
    }
    # ------------------------------------------- thing two on a graph of a SHEET
    ## the engine's drag is shared by the Waveforms window and by graphs drawn
    ## on a sheet: two graphs on the untitled sheet in memory (autosave off,
    ## wiped at the end), a result made in memory that starts at time zero
    group V2207-7 {
        catch {xschem new_schematic switch .drw}
        v_wipe
        xschem set rectcolor 2
        xschem rect 0 0 800 400 -1 {flags=graph logx=1 x1=-9 x2=-8} 0
        xschem rect 0 1000 800 1400 -1 {flags=graph x1=1e-9 x2=1e-8} 0
        catch {xschem raw clear}
        xschem raw new v2207.raw tran time 0 1e-8 1e-9
        xschem raw add v_a {time 1e8 *}
        xschem setprop rect 2 0 node v_a
        xschem setprop rect 2 1 node v_a
        xschem unselect_all
        catch {wm deiconify .} ; catch {raise .}
        for {set i 0} {$i < 100} {incr i} { catch {update} ; if {[winfo exists .drw] && [winfo ismapped .drw]} { break } ; after 20 }
        catch {xschem zoom_full} ; catch {update}
        ## a pixel inside the first graph's plot box, asked of the engine, and
        ## the first pixels under that box (the X axis numbers)
        set z [xschem get zoom] ; set xo [xschem get xorigin] ; set yo [xschem get yorigin]
        set pix {}
        foreach fy {0.5 0.4 0.6} { foreach fx {0.4 0.5 0.6} {
            set px [expr {int((800 * $fx + $xo) / $z)}] ; set py [expr {int((400 * $fy + $yo) / $z)}]
            if {$pix eq {} && [xschem get graph_plotbox_at 0 $px $py]} { set pix [list $px $py] }
        } }
        check "V2207-7 fixture (a SHEET, not the Waveforms window): two graphs embedded in a sheet in memory over a result that starts at time zero, the first on a logarithmic X at 1 ns .. 10 ns, the second linear on the same span; a pixel inside the first one's plot" \
            [list [llength $pix] [list [xschem getprop rect 2 0 x1] [xschem getprop rect 2 0 x2]]] {2 {-9 -8}}
        if {[llength $pix] == 2} {
            lassign $pix px py
            set yb $py
            while {$yb < $py + 2000 && [xschem get graph_plotbox_at 0 $px $yb]} { incr yb }
            set yu [expr {$yb + 6}]
            xschem callback .drw 6 $px $yu 0 0 0 0
            xschem callback .drw 4 $px $yu 0 2 0 0
            xschem callback .drw 6 [expr {$px + 30}] $yu 0 0 0 512
            xschem callback .drw 6 [expr {$px + 60}] $yu 0 0 0 512
            xschem callback .drw 5 [expr {$px + 60}] $yu 0 2 0 512
            update
            set lg [list [xschem getprop rect 2 0 x1] [xschem getprop rect 2 0 x2]]
            set ln [list [xschem getprop rect 2 1 x1] [xschem getprop rect 2 1 x2]]
            check "V2207-7 ON A SHEET, a middle-button drag under the X axis of the LOGARITHMIC graph: its window moved and shows powers of ten of the run (above -11; before: about -21), and the linear graph that shares its X shows the same real span" \
                [list [expr {$lg ne {-9 -8}}] [expr {[lindex $lg 0] > -11 && [lindex $lg 1] < -7}] \
                      [v_same [list [expr {pow(10.0, [lindex $lg 0])}] [expr {pow(10.0, [lindex $lg 1])}]] $ln]] {1 1 1}
        }
        catch {xschem raw clear}
        v_wipe
        check "V2207-7 no error in the background" $::ms_bg {}
    }
    # ------------------- the drag over a sweep with no value above zero
    group V2207-8 {
        check "V2207-8 IN THE VIEWER, a middle-button drag under the X axis of a Log X strip whose sweep has NO value above zero (-5n to 0) COMES BACK: every window a finite number and as it was, no error (before: the program never came back from the first motion)" \
            [v_child viewer] {released finite=1 same=1 bg=0}
        check "V2207-8 ON A SHEET, the same drag under a logarithmic graph over such a sweep COMES BACK, the graph's window a finite number and as it was (before: the program never came back)" \
            [v_child sheet] {released finite=1 same=1 bg=0}
        ## the control: a sweep above zero (1 ns to 10 ns) lands where the
        ## pointer's share of the strip's width puts the window's middle
        set key [v_two v8 [v_lin 1e-9 1e-8 19]]
        pcall wviewer::clear_history $key
        set w0 [lrange [v_raw $key 1] 0 1]
        lassign [ms_box $key 1] bx1 by1 bx2 by2
        set b [v_mmb $key 1 60 8]
        set w1 [lrange [v_raw $key 1] 0 1]
        set f [expr {($bx1 + int(($bx2 - $bx1) * 0.4) + 60 - $bx1) / double($bx2 - $bx1)}]
        set mid [expr {([lindex $w1 0] + [lindex $w1 1]) / 2.0}]
        check "V2207-8 the control: over a sweep ABOVE zero (1 ns to 10 ns) the same drag still lands where it landed: the strip keeps its width of one decade and its middle is at the pointer's share of the run's decade" \
            [list $b $w0 [v_same [list [expr {[lindex $w1 1] - [lindex $w1 0]}]] {1.0}] [expr {abs($mid - (-9.0 + $f)) < 0.02}]] {ok {-9 -8} 1 1}
        ms_done $key
        check "V2207-8 no error in the background" $::ms_bg {}
    }
    set logf [pcall xschem get actionlog_filename]
    if {$logf eq {} || [string match ERR:* $logf]} {
        puts "skip: V2207-4, V2207-5 and V2207-6 rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        proc v_logsize {} { return [file size $::logf] }
        ## the live lines the log gained (the `#` lines are reports and comments, some by a timer)
        proc v_loggained {n} {
            set fd [open $::logf r] ; seek $fd $n ; set t [read $fd] ; close $fd
            set o {}
            foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend o $l } }
            return $o
        }
        proc v_replay {lines} {
            set lf [file join $::scratch replay_2207.log]
            set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            set r [pcall replay_action_log $lf]
            update
            file delete -force $lf
            return $r
        }
        # ------------------------------------------------------ thing four
        group V2207-4 {
            set key [v_three v4]
            set o {}
            foreach {nm script} {
                shift-wheel {v_wheel $key 1 4 1}
                key-Left    {v_key $key 2 Left}
                key-Right   {v_key $key 0 Right}
                plain-wheel {v_wheel $key 0 4 0}
                key-Up      {v_key $key 1 Up}
                key-Down    {v_key $key 2 Down}
                mmb-plot    {v_mmb $key 0 60 -40}
                mmb-plot-log {v_mmb $key 2 -45 -40}
                mmb-axis    {v_mmb $key 0 60 8}
                mmb-y       {v_mmb_y $key 1 30}
                mmb-click   {v_mmb $key 0 0 -40}
            } {
                set n0 [v_logsize]
                set r [eval $script] ; update
                set g [lsearch -all -inline -glob [v_loggained $n0] {wviewer::*}]
                lappend o [list $nm $r [llength $g] [lindex $g 0 0] [lindex $g 0 end]]
            }
            check "V2207-4 (the session log on) EACH PAN WRITES ONE LIVE LINE (before: none): a Shift-wheel notch and the keys Left and Right `wviewer::pan_x`, the plain wheel and the keys Up and Down `wviewer::apply_range ... pan`, the middle button in a plot, under the X axis and over the Y numbers `wviewer::zoom_to ... pan`; a middle press let go where it was writes none" \
                $o {{shift-wheel ok 1 wviewer::pan_x 1} {key-Left ok 1 wviewer::pan_x 2} {key-Right ok 1 wviewer::pan_x 0} {plain-wheel ok 1 wviewer::apply_range pan} {key-Up ok 1 wviewer::apply_range pan} {key-Down ok 1 wviewer::apply_range pan} {mmb-plot ok 1 wviewer::zoom_to pan} {mmb-plot-log ok 1 wviewer::zoom_to pan} {mmb-axis ok 1 wviewer::zoom_to pan} {mmb-y ok 1 wviewer::zoom_to pan} {mmb-click ok 0 {} {}}}
            ms_done $key
            check "V2207-4 no error in the background" $::ms_bg {}
        }
        # ------------------------------------------------------ the log given again
        foreach {band shared} {V2207-5 0 V2207-6 1} {
            group $band {
                set key [v_three vr$shared 1 $shared]
                set n0 [v_logsize]
                set rs {}
                foreach script {
                    {v_wheel $key 2 4 4}
                    {v_wheel $key 0 4 4 3 10}
                    {v_wheel $key 0 5 5}
                    {v_wheel $key 1 4 1 3}
                    {v_key $key 2 Left}
                    {v_key $key 0 Z 1}
                    {v_mmb $key 0 60 -40}
                    {v_wheel $key 0 4 0 2}
                    {v_key $key 1 Up}
                    {v_mmb $key 2 -45 -40}
                    {v_key $key 0 Right}
                    {v_mmb $key 0 40 8}
                    {v_mmb_y $key 1 30}
                    {v_wheel $key 1 5 1}
                    {ms_keyu $key}
                    {v_key $key 2 Left}
                } { lappend rs [eval $script] }
                update
                set sess [v_raws $key]
                set dsess [v_depth $key]
                set lines [lsearch -all -inline -glob [v_loggained $n0] {wviewer::*}]
                ms_done $key
                set pans [lsearch -all -inline -regexp $lines {^wviewer::(pan_x |apply_range .* pan$|zoom_to .* pan$)}]
                ## given again on a viewer built the same way
                set key [v_three vr$shared 1 $shared]
                set start [v_raws $key]
                set r [v_replay $lines]
                ms_ctx $key
                set got [list [string match ERR:* $r] [v_sames [v_raws $key] $sess] [expr {[v_depth $key] == $dsess}]]
                ms_done $key
                ## the control: the same lines without the pans'
                set nopan {}
                foreach l $lines { if {$l ni $pans} { lappend nopan $l } }
                set key [v_three vr$shared 1 $shared]
                v_replay $nopan
                ms_ctx $key
                set ctl [v_sames [v_raws $key] $sess]
                ms_done $key
                check "$band fixture (Shared X [expr {$shared ? {on} : {off}}]): the session's gestures all took, it moved every strip off its start, and its log holds one line for each notch, key and drag of its pans (fourteen) among the zooms' lines" \
                    [list [lsort -unique $rs] [v_sames $start $sess] [llength $pans] [expr {[llength $lines] > [llength $pans]}]] {ok {0 0 0} 14 1}
                check "$band (the session log on, Shared X [expr {$shared ? {on} : {off}}]) A SESSION OF ZOOMS AND PANS GIVEN AGAIN (Tools > `Replay action log...`) on a viewer built the same way ENDS ON THE SESSION'S WINDOWS, X and Y, strip for strip, and on its count of undo steps (before: the pans were not in the log)" \
                    $got {0 {1 1 1} 1}
                check "$band the control: the same lines WITHOUT the pans' lines end on other windows on every strip" $ctl {0 0 0}
                check "$band no error in the background" $::ms_bg {}
            }
        }
    }
    rename wviewer::zoom_clock {}
    if {[info commands wviewer::__v_zoom_clock] ne {}} { rename wviewer::__v_zoom_clock wviewer::zoom_clock }
} else {
    puts "skip: V2207-1 to V2207-9 and V2207-U need a display (the Waveforms window, its Axes form, its wheel, keys and middle button)"
}

check "V2207-E no error in the background" $::ms_bg {}
ms_end
