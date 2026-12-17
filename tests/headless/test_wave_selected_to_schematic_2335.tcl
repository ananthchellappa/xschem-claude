# tests/headless/test_wave_selected_to_schematic_2335.tcl -- issue 2335: the
# waveforms selected in a strip of the Waveforms window are taken to the
# schematic by Shift-E (and by View > `Descend to here` and `Show in Schematic`
# on a waveform's right-click menu): the session's design window opened if
# needed, walked to the waveforms' level, their nets highlighted, a current's
# device selected, the window brought to the front.
#
# The design is tests/headless/fixtures/wvsel2335 (top, a block X1 named in
# capitals and a block x3 named in lower case, a block X2 inside each; in the
# block a net in capitals, a net the netlister names, a bus, two nets that
# differ only in case), read-only as ASE-L opens it. The results file is
# written here by hand with the names a simulator gives those nets.
#
# The keys and the clicks of the rows are events SENT to the widget
# (`event generate`), through its own bindings; band X2335-X presses the key
# of the X server itself (real_keys.py).
#
# Bands:
#   X2335-P  what a waveform names; the sentences' names clipped (pure; both arms)
#   X2335-N  the sheet's own spelling of a net; a device of the sheet (the fixture; both arms)
#   X2335-M  the key as the menus, the guide and the key file write it (both arms)
#   X2335-K  Shift-E after a click: the design opened, descended, the net highlighted
#   X2335-S  a highlight by name plots nothing (the waveforms counted around it)
#   X2335-C  the names: capitals, a netlister's net, a bit of a bus, a pin, the top level
#   X2335-U  the key typed with the keyboard left in the schematic window and the pointer in the plot
#   X2335-V  several waveforms of one level; what was highlighted before stays
#   X2335-D  a device's current: its sheet, the device selected; a device's value: its level
#   X2335-R  each refusal: its sentence, and the level did not move
#   X2335-E  the right-click entry and the View entry; the plain key e; a press with nothing selected
#   X2335-B  a bare name, one signal in an expression, a source's current, a block in lower case
#   X2335-W  what a refused press leaves: the tab shown, the window in front, the keyboard, the view
#   X2335-A  the level already shown, named in another case, with an unsaved edit
#   X2335-F  every sentence fits the status line and is shown at once over the plot
#   X2335-T  the key file's lines move the key over the strips and in the Signal Browser's tree
#   X2335-G  while the viewer cannot be read nothing is taken
#   X2335-O  a waveform of another results file
#   X2335-X  the key of the X server itself (real_keys.py)
#   X2335-L  the session log: one line for what was done, which given again does it; none for a refusal (--logdir only)
#
#   tests/headless/run_suites.sh --nogui test_wave_selected_to_schematic_2335
#   tests/headless/run_suites.sh test_wave_selected_to_schematic_2335
#   tests/headless/run_suites.sh --logdir test_wave_selected_to_schematic_2335

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_selected_to_schematic_2335]
source [file join [file dirname [info script]] wave_xy_lib.tcl]

set repo [file normalize [file join [file dirname [info script]] .. ..]]
set x_fix [file join $repo tests headless fixtures wvsel2335]
set ::autosave_backup 0
proc x_slurp {f} { set fd [open $f r] ; set t [read $fd] ; close $fd ; return $t }

## the names of the results file; the first of them one strip each, in this order
set ::x_names {v(x1.x2.net5) v(x1.vb_n) v(x1.net1) v(x1.d[3]) v(vin) v(x1.nosuch)
               v(x1.sig) v(x9.foo) i(x1.x2.r1.p) @r.x1.r1[i] v(x1.a) v(x2.net5)
               i(v1) v(x3.vb_n) i(x1.nodev) i(x1.xr5:r1) v(x1.xr5.x0.t1) v(x1.xr5.t2)}
proc x_raw {path {names {}}} {
    if {![llength $names]} { set names $::x_names }
    set np 41
    set f [open $path w]
    fconfigure $f -translation binary
    set h "Title: wsel fixture\nDate: Mon Dec  7 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: [expr {[llength $names] + 1}]\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n"
    set k 0
    foreach n $names {
        incr k
        append h "\t$k\t$n\t[expr {[string match v(* $n] ? {voltage} : {current}}]\n"
    }
    append h "Binary:\n"
    puts -nonewline $f $h
    for {set i 0} {$i < $np} {incr i} {
        set row [list [expr {10e-9 * $i / ($np - 1.0)}]]
        set k 0
        foreach n $names { incr k ; lappend row [expr {$k * 0.1 * $i / ($np - 1.0)}] }
        puts -nonewline $f [binary format q[llength $row] $row]
    }
    close $f
}
## the library of the fixture, known by name; a session on cell `cell` of
## library `lib` in the folder `sub` of the scratch folder
proc x_libs {} {
    set defs [file join $::scratch library.defs]
    set f [open $defs w] ; puts $f "DEFINE wvsel2335 $::x_fix" ; close $f
    set ::XSCHEM_LIBRARY_DEFS $defs
    set ::library_registry_defs_only 1
    uplevel #0 [list set XSCHEM_LIBRARY_PATH "$::x_fix:[file join $::repo xschem_library]"]
}
proc x_session {sub lib cell} {
    set d [ms_session_dir $sub]
    file mkdir $d
    set st [dict merge [ase::state_default] \
              [dict create design [dict create lib $lib cell $cell view schematic] rundir $d]]
    ase::state_save [file join $d s.state] $st
    set key [ase::session_key $lib $cell schematic]
    catch {ase::session_close $key}
    ase::session_open $key [file join $d s.state]
    set ::x_rawf($key) [file join $d ${cell}_ase.raw]
    x_raw $::x_rawf($key)
    return $key
}
x_libs
## what the fixture's files are, to see that no row writes one
proc x_files {} {
    return [lmap f [lsort [glob -directory $::x_fix *]] {list [file tail $f] [file size $f] [file mtime $f]}]
}
set ::x_files0 [x_files]

# ---------------------------------------------------------------- X2335-P ---
group X2335-P {
    ## the names a results file holds: the sweep, voltages, currents, and a
    ## vector held under a bare word
    set held {time v(vin) v(x1.vb_n) v(x1.x2.net5) v(en_n) i(v1) i(v2) aux}
    proc x_tr {ex {name {}} args} { return [dict create expr $ex name $name vec $ex color 4 {*}$args] }
    foreach {vec want} {
        v(x1.x2.net5)    {net x1.x2 net5 v(x1.x2.net5)}
        v(vin)           {net {} vin v(vin)}
        {v(x1.d[3])}     {net x1 {d[3]} {v(x1.d[3])}}
        V(X1.VB_N)       {net X1 VB_N V(X1.VB_N)}
        i(v1)            {current {} v1 i(v1)}
        i(x1.x2.r1.p)    {current x1.x2.r1 p i(x1.x2.r1.p)}
        {@r.x1.r1[i]}    {level x1 {r1[i]} {@r.x1.r1[i]}}
    } {
        check "X2335-P the waveform '$vec' names $want" [pcall wviewer::wave_sch_target [x_tr $vec] $held] $want
    }
    foreach {what tr want} {
        {a bare top-level name is the net the file holds as v(<name>)}
            {expr vin name {} vec vin}                {net {} vin vin}
        {a bare name in capitals is that net too (the file compares names without regard to capitals)}
            {expr VIN name {} vec VIN}                {net {} VIN VIN}
        {a bare hierarchical name}
            {expr x1.vb_n name {} vec x1.vb_n}        {net x1 vb_n x1.vb_n}
        {the net is the EXPRESSION's, whatever name the waveform is shown under}
            {expr EN_N name ENN vec EN_N}             {net {} EN_N ENN}
        {the sweep is no net}
            {expr time name {} vec time}              {err nonet time}
        {a bare word the file holds as a vector of its own is no net}
            {expr aux name {} vec aux}                {err nonet aux}
        {a bare word the file does not hold as a voltage is no net}
            {expr nowhere name {} vec nowhere}        {err nonet nowhere}
        {one net times a number is that net's waveform}
            {expr {v(x1.vb_n) 2 *} name {} vec expr1} {net x1 vb_n expr1}
        {one net in dB is that net's waveform}
            {expr {v(x1.vb_n) db20()} name {} vec expr2} {net x1 vb_n expr2}
        {one net named twice in an expression is one signal}
            {expr {v(x1.vb_n) x1.vb_n +} name {} vec expr3} {net x1 vb_n expr3}
        {one current with its sign turned is that device's}
            {expr {i(v2) -1 *} name Icc vec expr4}    {current {} v2 Icc}
        {two signals are several}
            {expr {v(a) v(b) -} name a-b vec expr5}   {err several a-b}
        {a net and the sweep are several}
            {expr {v(vin) time *} name {} vec expr6}  {err several expr6}
        {a phase is not a net's own waveform, and is not called several signals}
            {expr ph(x1.vb_n) name {} vec ph(x1.vb_n)} {err notone ph(x1.vb_n)}
        {numbers alone name nothing}
            {expr {1 2 +} name {} vec expr7}          {err nonet expr7}
        {a result of the Calculator, drawn over an X of its own}
            {expr calc_y name {} vec calc_y sweep calc_x} {err computed calc_y}
        {a signal of a digital results file keeps every scope of its name (a scope named m is a level there)}
            {expr m.sub.sig name {} vec m.sub.sig rawfile /x/y.vcd sim_type vcd} {net m.sub sig m.sub.sig}
    } {
        check "X2335-P $what: $want" [pcall wviewer::wave_sch_target [dict merge {color 4} $tr] $held] $want
    }
    ## a terminal's current as a simulator writes it for a device that is a
    ## subcircuit: the device, a colon, the terminal
    foreach {vec want} {
        i(x1.xq1:b)     {current x1 xq1 i(x1.xq1:b)}
        i(x1.xq1:c)     {current x1 xq1 i(x1.xq1:c)}
        i(x1.x1.xm3:s)  {current x1.x1 xm3 i(x1.x1.xm3:s)}
        i(x1.x1.xm4:d)  {current x1.x1 xm4 i(x1.x1.xm4:d)}
        i(x1.xr5:r1)    {current x1 xr5 i(x1.xr5:r1)}
    } {
        check "X2335-P A TERMINAL'S CURRENT WRITTEN device:terminal is its device's: '$vec' names $want" \
            [pcall wviewer::wave_sch_target [x_tr $vec] [concat $held [list $vec]]] $want
    }
    check "X2335-P the Command window's sentence is the status line's with the words that line leaves out behind it: several signals, several levels, no net and no device, not a net's or a device's own waveform" \
        [lmap k {several levels nonet notone} {string cat [pcall wviewer::wave_sch_msg $k w] [pcall wviewer::wave_sch_more $k w]}] \
        [list {select a net's waveform: 'w' has several signals in its expression} \
              {select waveforms of one level: these are of several levels of the hierarchy} \
              {select a net's waveform: 'w' is no net and no device of the design} \
              {select a net's waveform: 'w' is not one: it is not a net's or a device's own waveform}]
    check "X2335-P in a file that tells capitals apart a bare name in another case is not that net" \
        [pcall wviewer::wave_sch_target [x_tr VIN] $held 0] {err nonet VIN}
    check "X2335-P with no names of the file known a bare word is no net (nothing is guessed)" \
        [pcall wviewer::wave_sch_target [x_tr vin]] {err nonet vin}
    set long Xtop.Xmid.NET_OUTPUT_STAGE_N12
    set c [pcall wviewer::wave_sch_clip $long]
    check "X2335-P a long name is clipped in the middle for the status line (its two ends stay, a mark between); a short one is whole" \
        [list [expr {[string length $c] == [pcall wviewer::wave_sch_clip_len]}] \
              [string equal [string range $c 0 2] [string range $long 0 2]] \
              [string equal [string range $c end-2 end] [string range $long end-2 end]] \
              [regexp \u2026 $c] [pcall wviewer::wave_sch_clip VB_N]] {1 1 1 1 VB_N}
    check "X2335-P a name of twelve characters is whole, one of thirteen is clipped, and the words for the top level stay whole" \
        [list [pcall wviewer::wave_sch_clip abcdefghijkl] [pcall wviewer::wave_sch_clip abcdefghijklm] \
              [pcall wviewer::wave_sch_clip [pcall wviewer::wave_sch_at {}]]] \
        [list abcdefghijkl "abcdef\u2026ijklm" {the top level}]
    check "X2335-P every kind of sentence the command lists has its words (none answers with its kind's name)" \
        [lmap k [pcall wviewer::wave_sch_kinds] {expr {[pcall wviewer::wave_sch_msg $k a b c] eq $k ? $k : [continue]}}] {}
    check "X2335-P the right-click entry takes what the key takes on a waveform that is one of the selected and with none selected, not on another waveform, not while the viewer cannot be read" \
        [list [pcall wviewer::trace_sch_is_key {{1 0} {2 0}} 1 0] [pcall wviewer::trace_sch_is_key {} 1 0] \
              [pcall wviewer::trace_sch_is_key {{2 0}} 1 0] [pcall wviewer::trace_sch_is_key busy 1 0]] {1 1 0 0}
}

# ------------------------------------------------------ the viewer's rows ---
## the width of the Waveforms window's status line as the user's geometry file
## makes that window on a laptop screen, in pixels
set ::x_status_width 683
## the size the Cadence key file gives the window's font, so that the line is
## measured as the user's start draws it
if {[regexp -line {^set ::ase_font_size (\d+)$} [x_slurp [file join $repo src cadence_style_rc]] -> n]} {
    set ::ase_font_size $n
}
set ::x_ciw {}
catch {trace add execution ::ciw_echo enter {apply {{cmd op} {lappend ::x_ciw [lindex $cmd 1]}}}}
proc x_told {pat} { return [llength [lsearch -all -glob $::x_ciw $pat]] }
## the design window current (read back); its level; whether a net is highlighted there
proc x_design {} {
    for {set i 0} {$i < 60} {incr i} {
        catch {xschem new_schematic switch $::x_dwin}
        if {[pcall xschem get current_win_path] eq $::x_dwin} { return 1 }
        update ; after 20
    }
    return 0
}
proc x_level {} { x_design ; return [x_sim] }
proc x_lit {args} { x_design ; return [lmap t $args {pcall xschem netname_hilighted $t}] }
## the design window put at `path`, nothing highlighted, nothing selected
proc x_put {path} {
    x_design
    pcall wviewer::hier_walk $path
    catch {xschem unhilight_all}
    catch {xschem unselect_all}
    return [x_sim]
}
## the view of the window that is current
proc x_view {} {
    return [list [format %.5g [pcall xschem get xorigin]] [format %.5g [pcall xschem get yorigin]] \
                 [format %.5g [pcall xschem get zoom]]]
}
## how many waveforms each strip of the viewer holds
proc x_count {key} { return [lmap G [ms_gs $key] {llength [wviewer::dget $G traces {}]}] }
## a pixel on the curve of the first waveform of strip gi ({}: none found)
proc x_curve {key gi} {
    set drw [ms_drw $key]
    ms_ctx $key
    lassign [lindex [wviewer::strip_bands_px $drw] $gi] bx1 by1 bx2 by2
    foreach fx {0.50 0.40 0.60 0.30 0.70} {
        set x [expr {int($bx1 + $fx * ($bx2 - $bx1))}]
        for {set y [expr {int($by1) + 1}]} {$y < int($by2)} {incr y} {
            if {[wviewer::trace_at $drw $gi $x $y] == 0} { return [list $x $y] }
        }
    }
    return {}
}
## a click of the left button sent to the plot, on the first waveform of strip gi (st: the modifiers held)
proc x_click {key gi {st 0}} {
    set xy [x_curve $key $gi]
    if {![llength $xy]} { return NOCURVE }
    lassign $xy x y
    ms_ev $key <Motion> -x $x -y $y -state $st
    ms_ev $key <ButtonPress-1> -x $x -y $y -state $st
    ms_ev $key <ButtonRelease-1> -x $x -y $y -state [expr {$st | 256}]
    ms_ctx $key
    return [pcall wviewer::selection_pairs [ms_drw $key]]
}
## the waveforms selected as a click leaves them: the first waveform of each strip of `gis`
proc x_select {key gis} {
    set n [llength [ms_gs $key]]
    for {set gi 0} {$gi < $n} {incr gi} {
        pcall wviewer::with_edit $key [list xschem setprop -fast rect 2 $gi sel_waves {}]
        pcall wviewer::with_edit $key [list xschem setprop -fast rect 2 $gi hilight_wave \
                                         [expr {[lsearch -exact $gis $gi] >= 0 ? 0 : -1}]]
    }
    update
    ms_ctx $key
    return [pcall wviewer::selection_pairs [ms_drw $key]]
}
## a key's press and release sent to the plot: the keyboard there first, the pointer over strip 0
proc x_key {key ks st} {
    lassign [ms_inpix $key 0] px py
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ctx $key
    set ::x_ciw {}
    ms_ev $key <KeyPress> -keysym $ks -state $st -x $px -y $py
    ms_ev $key <KeyRelease> -keysym $ks -state $st -x $px -y $py
    for {set i 0} {$i < 5} {incr i} { update ; after 20 }
    return ok
}
proc x_shiftE {key} { return [x_key $key E 1] }
## the sentence on the viewer's status line, the pointer where the key left it
## (over the plot); the whole text of the line
proc x_word {key} { return [ms_word $key] }
proc x_line {key} { set t {} ; catch {set t [[wviewer::window_for $key].wvstatus.l cget -text]} ; return $t }
## the viewer of session `key` with one strip per name of `names`, as wide as
## the user's geometry file makes it
proc x_viewer {key names} {
    pcall wviewer::open $key
    ms_ready $key
    catch {wm geometry [wviewer::window_for $key] ${::x_status_width}x1000+0+0}
    update
    pcall wviewer::attach_raw $key $::x_rawf($key) tran
    set gi 0
    set bad {}
    foreach n $names {
        if {$gi > 0} { pcall wviewer::add_graph $key }
        set e [pcall wviewer::add_trace $key $gi $n]
        if {$e ne {}} { lappend bad "$n: $e" }
        incr gi
    }
    update
    pcall wviewer::clear_history $key
    return $bad
}
## one more strip with the expression `ex`; its number ({}: not added, with why)
proc x_strip {key ex args} {
    pcall wviewer::add_graph $key
    set gi [expr {[llength [ms_gs $key]] - 1}]
    set e [pcall wviewer::add_trace $key $gi $ex {*}$args]
    update
    if {$e ne {}} { return [list {} $e] }
    return $gi
}

## a toplevel is on the screen (asked until it is, with a bound)
proc x_mapped {w} {
    for {set i 0} {$i < 100} {incr i} {
        update
        if {[winfo ismapped $w]} { return 1 }
        after 20
    }
    return 0
}
proc x_select_now {key} { ms_ctx $key ; return [pcall wviewer::selection_pairs [ms_drw $key]] }
## the window in front, the widget with the keyboard, the tab the main window shows
proc x_screen {} {
    update
    return [list [pcall xschem get drw_front_win] [lindex [wm stackorder .] end] [focus]]
}
## the Waveforms window of `key` in front with the keyboard in its plot, as a
## click on it leaves it
proc x_front {key} {
    set top [wviewer::window_for $key]
    for {set i 0} {$i < 100} {incr i} {
        catch {raise_activate_toplevel $top}
        update
        if {[lindex [wm stackorder .] end] eq $top} { break }
        after 20
    }
    ms_focus $key
    ms_ctx $key
    return [expr {[lindex [wm stackorder .] end] eq $top}]
}

proc x_sim {} { set p ? ; catch {set p [xschem get sim_sch_path]} ; return $p }
## where the keyboard is once it has come to the design window `top` (asked with a bound)
proc x_kb {top} {
    set f {}
    for {set i 0} {$i < 100} {incr i} {
        update
        set f [focus -displayof .]
        if {$f ne {} && [winfo toplevel $f] eq $top} { break }
        after 20
    }
    return $f
}

# ---------------------------------------------------------------- X2335-Q ---
## the first press of this start: no band above has walked the hierarchy, the
## design is in no window, and the waveform's level is the one the design opens at
if {$GUI} {
group X2335-Q {
    pcall xschem clear force
    set ::x_main [pcall xschem get current_win_path]
    set ::x_dwin $::x_main
    set k0 [x_session s0 wvsel2335 wsel_mid]
    x_raw $::x_rawf($k0) {v(vb_n) v(x2.net5)}
    set bad [x_viewer $k0 {v(vb_n) v(x2.net5)}]
    set sel [x_click $k0 0]
    set r [x_shiftE $k0]
    foreach e [pcall xschem windows] {
        if {[string match *wsel_mid.sch [lindex $e 4]]} { set ::x_dwin [lindex $e 0] }
    }
    check "X2335-Q THE FIRST PRESS OF A START, on a waveform of the level shown (v(vb_n), a net of the design's top sheet): it is taken; the design is opened at its top level with VB_N highlighted" \
        [list $bad $sel $r [x_word $k0] [x_design] [file tail [pcall xschem get schname 0]] [x_level] [x_lit VB_N]] \
        [list {} {{0 0}} ok {Schematic: net VB_N highlighted at the top level} 1 wsel_mid.sch {} 1]
    x_front $k0
    set r [x_shiftE $k0]
    check "X2335-Q ...and a second press on it is taken too" \
        [list $r [x_word $k0] [x_level] [x_lit VB_N]] \
        [list ok {Schematic: net VB_N highlighted at the top level} {} 1]
    ms_done $k0
    catch {ase::session_close $k0}
    x_design
    pcall xschem clear force
}
}

# ---------------------------------------------------------------- X2335-N ---
group X2335-N {
    set l [pcall xschem load -readonly [file join $::x_fix wsel_top.sch]]
    check "X2335-N (the fixture) the design loads and block X1 can be entered" \
        [list [file tail $l] [pcall wviewer::hier_walk x1] [x_sim]] {wsel_top.sch {ok X1} X1.}
    foreach {leaf want} {
        vb_n   {ok VB_N}
        VB_N   {ok VB_N}
        net1   {ok #net1}
        {d[3]} {ok {D[3]}}
        {d[0]} {ok {D[0]}}
        {d[4]} none
        a      {ok A}
        Sig    {ok Sig}
        SIG    {ok SIG}
        sig    {many {Sig SIG}}
        nosuch none
    } {
        check "X2335-N in block X1 the sheet's spelling of the net '$leaf' is: $want" \
            [pcall wviewer::wave_sch_net $leaf] $want
    }
    check "X2335-N (why the sheet's spelling is looked for) the highlight by name takes only that spelling: vb_n, net1 and d\[3\] light nothing; VB_N, #net1 and D\[3\] do" \
        [lmap n {vb_n net1 {d[3]} VB_N #net1 {D[3]}} {pcall xschem hilight_netname $n}] {0 0 0 1 1 1}
    check "X2335-N ...and a bit highlighted by its name is that bit alone: D\[3\] is, D\[0\] is not" \
        [list [pcall xschem netname_hilighted {D[3]}] [pcall xschem netname_hilighted {D[0]}]] {1 0}
    catch {xschem unhilight_all}
    check "X2335-N in block X1 the device a current names is found by its name in the file's case, and one the sheet does not hold is not" \
        [list [lindex [pcall wviewer::wave_sch_device r1] 0] [lindex [pcall wviewer::wave_sch_device r1] 2] \
              [pcall wviewer::wave_sch_device nodev]] {ok R1 none}
    check "X2335-N in block X1 the device of a terminal's current (the name it netlists as, in the file's case) is found" \
        [lrange [pcall wviewer::wave_sch_device xr5] 0 0] ok
    check "X2335-N THE LEVEL SHOWN, NAMED IN ANOTHER CASE, IS THE LEVEL SHOWN: from X1 the walk to 'x1' touches nothing and answers with the sheet's spelling" \
        [list [pcall wviewer::hier_walk x1] [x_sim]] {{ok already X1} X1.}
    pcall wviewer::hier_walk {}
    check "X2335-N (the fixture) the block named in lower case is entered by its own name, and the block in capitals by a name in lower case" \
        [list [pcall wviewer::hier_walk x3] [pcall wviewer::hier_walk x1.x2]] {{ok x3} {ok X1.X2}}
    pcall wviewer::hier_walk {}
    check "X2335-N at the top level 'vin' is the sheet's Vin, and the source of a current is the device V1" \
        [list [x_sim] [pcall wviewer::wave_sch_net vin] [lindex [pcall wviewer::wave_sch_device v1] 2]] {{} {ok Vin} V1}
    check "X2335-N a level is named in a sentence: the top level by those words" \
        [list [pcall wviewer::wave_sch_at {}] [pcall wviewer::wave_sch_at X1.X2]] {{the top level} X1.X2}
}

# ---------------------------------------------------------------- X2335-M ---
group X2335-M {
    set wsrc [x_slurp [file join $repo src wave_viewer.tcl]]
    set rc [x_slurp [file join $repo src cadence_style_rc]]
    set guide [x_slurp [file join $repo doc waveform_viewer_guide.html]]
    check "X2335-M the View menu writes the key of Descend to here as Shift+E, its command is the strips' own, and no entry of the file writes a bare E as a key" \
        [list [regexp -all -line {^\s*\$mb\.view add command -label \{Descend to here\} -accelerator Shift\+E \\\n\s*-command \[list wviewer::strips_to_schematic \$token\]$} $wsrc] \
              [regexp -all -line {\-accelerator E(\s|$)} $wsrc]] {1 0}
    check "X2335-M the waveform's right-click menu has the entry with the key, and once more without it (for a waveform that is not one of the selected)" \
        [list [regexp -all -line {^\s*\$m add command -label \{Show in Schematic\} -accelerator Shift\+E \\$} $wsrc] \
              [regexp -all -line {^\s*\$m add command -label \{Show in Schematic\} \\$} $wsrc]] {1 1}
    check "X2335-M the guide writes the key with its Shift in its three places, and never as the lone letter" \
        [list [regexp -all {<kbd>Shift</kbd>\+<kbd>E</kbd>} $guide] [regexp -all {[^+]<kbd>E</kbd>} $guide] \
              [regexp -all {data-menu="Descend to here" data-accel="Shift\+E"} $guide]] {3 0 1}
    check "X2335-M the Cadence key file lists Shift-E inside the waveform viewer with the lines that move it, for the strips and for the Signal Browser's tree side by side, and says that both pairs are needed" \
        [list [regexp -all -line {^# Shift-E INSIDE the waveform viewer : } $rc] \
              [regexp -all -line {^# bind WaveViewer <Key-E> \{break\}$} $rc] \
              [regexp -all -line {^# bind WaveViewer <Key-[A-Z]> \{wviewer::browser_descend_at %W; break\}$} $rc] \
              [regexp -all -line {^# bind WaveBrowserTree <Key-E> \{break\}$} $rc] \
              [regexp -all -line {^# bind WaveBrowserTree <Key-[A-Z]> \{wviewer::browser_descend_at %W; break\}$} $rc] \
              [regexp -all {to move it, give both pairs of\n# lines\.} $rc]] {1 1 1 1 1 1}
    check "X2335-M the plain key e is listed there as before: Delete Empty Strips, and nothing else" \
        [list [regexp -all -line {^# `e` INSIDE the waveform viewer : Delete Empty Strips} $rc] \
              [regexp -all -line {^# bind WaveViewer <Key-y> \{wviewer::delete_empty_strips_at %W; break\}$} $rc]] {1 1}
    check "X2335-M the tag the key file binds for the tree is the one the viewer puts on the tree" \
        [pcall wviewer::browser_tree_tag] WaveBrowserTree
}

if {!$GUI} {
    puts "skip: X2335-Q, X2335-K, X2335-S, X2335-C, X2335-U, X2335-V, X2335-D, X2335-R, X2335-E, X2335-B, X2335-W, X2335-A, X2335-F, X2335-T, X2335-G, X2335-O and X2335-X need a display (the viewer, a click, the key)"
    ms_end
}

group X2335-K {
    ## a fresh start: the design is in no window (the rows above left it in the
    ## main window, so it is taken out again: a new empty sheet there)
    pcall xschem clear force
    set ::x_main [pcall xschem get current_win_path]
    set ::x_dwin $::x_main
    set key [x_session s1 wvsel2335 wsel_top]
    set ::x_key $key
    check "X2335-K (the fixture) the session's design resolves, and no window holds it" \
        [list [file tail [pcall ase::ui::design_path $key]] \
              [llength [lsearch -all -glob [pcall xschem windows] *wsel_top.sch*]]] {wsel_top.sch 0}
    set bad [x_viewer $key [lrange $::x_names 0 10]]
    pcall wviewer::add_graph $key
    set e [pcall wviewer::add_trace $key 11 {v(x1.vb_n) v(x1.net1) +}]
    if {$e ne {}} { lappend bad $e }
    ## further strips, each known by what it holds
    foreach {tag ex} {bare vin scaled {v(x1.vb_n) 2 *} source i(v1) nodev i(x1.nodev) lower v(x3.vb_n) sweep time
                      term i(x1.xr5:r1) inner v(x1.xr5.x0.t1) inner2 v(x1.xr5.t2)} {
        set ::x_gi($tag) [x_strip $key $ex]
        if {[llength $::x_gi($tag)] != 1} { lappend bad "$ex: $::x_gi($tag)" }
    }
    update
    check "X2335-K (the fixture) the viewer holds one waveform a strip: a strip for each of the first names, one for an expression of two of them, and the further ones" \
        [list $bad [lsort -unique [x_count $key]] [expr {[llength [x_count $key]] == 12 + [array size ::x_gi]}]] [list {} 1 1]
    pcall wviewer::clear_history $key
    set ::x_n0 [x_count $key]
    set sel [x_click $key 0]
    check "X2335-K a click sent to the plot on the waveform of v(x1.x2.net5) selects it" $sel {{0 0}}
    set hist0 [pcall wviewer::history_depth $key]
    set r [x_shiftE $key]
    ## the window that holds the design now (the one this start had, empty until the key)
    set ::x_dtop ?
    foreach e [pcall xschem windows] {
        if {[string match *wsel_top.sch [lindex $e 4]] || [lsearch -glob [lindex $e 6] *wsel_top.sch] >= 0} {
            set ::x_dwin [lindex $e 0]
            set ::x_dtop [expr {[lindex $e 1] eq {} ? {.} : [lindex $e 1]}]
        }
    }
    check "X2335-K Shift-E over the strips (its press and release sent to the plot): the session's design window, which was not open, holds the design; it stands two levels down in X1.X2; the net net5 is highlighted there" \
        [list $r [x_design] [file tail [pcall xschem get schname 0]] [x_level] [x_lit net5]] \
        {ok 1 wsel_top.sch X1.X2. 1}
    ## the level reached has the mode of any descend (the `descend_readonly`
    ## setting, off in this start); the level the door opened is read below
    check "X2335-K ...the level reached has the mode a descend gives it, and no wire of it is selected (a highlight, not a selection)" \
        [list [x_design] [expr {[pcall xschem get readonly] == [string is true -strict [pcall set ::descend_readonly]]}] \
              [llength [pcall xschem selected_set]]] {1 1 0}
    check "X2335-K ...one sentence says so: whole in the Command window, and at once on the status line of the Waveforms window (the pointer still over the plot)" \
        [list [x_told {wviewer: Show in Schematic: net net5 highlighted at X1.X2}] [x_word $key]] \
        {1 {Schematic: net net5 highlighted at X1.X2}}
    check "X2335-K ...the design window is the window in front and on the screen" \
        [list [x_mapped $::x_dtop] [expr {[lindex [wm stackorder .] end] eq $::x_dtop}]] {1 1}
    check "X2335-K ...and the keyboard is on that window's sheet, not on its frame: the next key is the schematic's" \
        [x_kb $::x_dtop] [expr {$::x_dtop eq {.} ? {.drw} : "$::x_dtop.drw"}]
    check "X2335-K ...the waveform is still selected, and the viewer took no undo step for it" \
        [list [x_select_now $key] [expr {[pcall wviewer::history_depth $key] eq $hist0}]] {{{0 0}} 1}
    ## back at the level the door opened: the mode ASE-L opens a design in
    check "X2335-K ...and the design itself was opened read-only, as ASE-L opens a design: its top level, walked back to, says so" \
        [list [x_put {}] [pcall xschem get readonly]] {{} 1}
}

group X2335-S {
    set key $::x_key
    check "X2335-S a highlight made by name by this command plots nothing: every strip holds the waveforms it held before the key" \
        [x_count $key] $::x_n0
    x_put x1
    set n1 [x_count $key]
    x_design
    set h [pcall xschem hilight_netname VB_N]
    for {set i 0} {$i < 10} {incr i} { update ; after 20 }
    check "X2335-S ...and the engine's highlight by name itself, made on the design's sheet with the viewer open, adds no waveform and no strip" \
        [list $h [x_count $key]] [list 1 $n1]
}

group X2335-C {
    set key $::x_key
    foreach {gi name level tok} {
        1 v(x1.vb_n)   X1. VB_N
        2 v(x1.net1)   X1. #net1
        3 {v(x1.d[3])} X1. {D[3]}
        10 v(x1.a)     X1. A
        4 v(vin)       {}  Vin
    } {
        x_put x1.x2
        set sel [x_select $key $gi]
        set r [x_shiftE $key]
        check "X2335-C Shift-E with the waveform $name selected, the sheet two levels down: the sheet goes to '$level' and its net is highlighted in the sheet's spelling $tok" \
            [list $sel $r [x_level] [x_lit $tok] [x_told "wviewer: Show in Schematic: net [string map {[ {\[} ] {\]}} $tok] highlighted at *"]] \
            [list [list [list $gi 0]] ok $level 1 1]
    }
    x_put {}
    x_select $key 4
    x_shiftE $key
    check "X2335-C a net of the top level with the sheet at the top level already: nothing is walked, the net is highlighted, the sentence names the top level" \
        [list [x_level] [x_lit Vin] [x_word $key]] \
        {{} 1 {Schematic: net Vin highlighted at the top level}}
}

## THE USER'S ROAD: the keyboard left in the schematic window, the pointer in
## the plot of the viewer (the viewer's context current). Answers where the
## keyboard is, whether the viewer's context is current, whether the pointer
## is over the viewer's canvas.
proc x_pump {n} { for {set i 0} {$i < $n} {incr i} { update ; after 15 } }
proc x_door {key} {
    set drw [ms_drw $key]
    set top [winfo toplevel $drw]
    lassign [ms_inpix $key 0] px py
    ## the schematic window's canvas: with tabs every tab is drawn in the one canvas
    set cv [expr {[winfo exists $::x_dwin] ? $::x_dwin : "[string trimright $::x_dtop .].drw"}]
    x_design
    raise $::x_dtop ; update
    event generate $cv <Motion> -warp 1 -x 60 -y 60 ; x_pump 6
    raise $top ; update
    event generate $drw <Motion> -warp 1 -x $px -y $py ; x_pump 6
    for {set i 0} {$i < 100} {incr i} {
        focus -force $cv ; update
        if {[focus -displayof $cv] eq $cv} { break }
        after 50
    }
    catch {xschem new_schematic switch $drw}
    x_pump 2
    set ::x_dcv $cv
    return [list [expr {[focus -displayof $cv] eq $cv}] [expr {[xschem get current_win_path] eq $drw}] \
                 [expr {[winfo containing {*}[winfo pointerxy .]] eq $drw}]]
}
group X2335-U {
    set key $::x_key
    x_put x1.x2
    set sel [x_select $key 1]
    set door [x_door $key]
    set ::x_ciw {}
    event generate $::x_dcv <KeyPress> -keysym E -state 1 -x 40 -y 40 -when now
    event generate $::x_dcv <KeyRelease> -keysym E -state 1 -x 40 -y 40 -when now
    x_pump 8
    check "X2335-U THE USER'S ROAD (the keyboard left in the schematic window, the pointer in the viewer's plot, the waveform v(x1.vb_n) selected): Shift-E takes the waveform to the schematic, the sheet goes from X1.X2 to X1 and VB_N is highlighted" \
        [list $sel $door [x_level] [x_lit VB_N] [x_told {wviewer: Show in Schematic: net VB_N highlighted at X1}]] \
        [list {{1 0}} {1 1 1} X1. 1 1]
}

group X2335-V {
    set key $::x_key
    x_put {}
    x_design
    pcall wviewer::hier_walk x1
    set before [pcall xschem hilight_netname Sig]
    x_select $key {}
    set a [x_click $key 1]
    set b [x_click $key 2 4]
    check "X2335-V a click on the waveform of v(x1.vb_n) and a Ctrl+click on the one of v(x1.net1) select both" \
        [list $a $b] {{{1 0}} {{1 0} {2 0}}}
    set r [x_shiftE $key]
    check "X2335-V Shift-E with two waveforms of one level selected: both nets are highlighted there, and the net that was highlighted before still is; the Command window names the nets" \
        [list $before $r [x_level] [x_lit VB_N #net1 Sig] [x_word $key] \
              [x_told {wviewer: Show in Schematic: 2 nets highlighted at X1 (VB_N, #net1)}]] \
        {1 ok X1. {1 1 1} {Schematic: 2 nets highlighted at X1} 1}
    x_put x1
    set sel [x_select $key {0 1}]
    set r [x_shiftE $key]
    check "X2335-V waveforms of two levels (v(x1.x2.net5) and v(x1.vb_n)): one sentence, nothing highlighted, the sheet stays at X1" \
        [list $sel $r [x_level] [x_lit VB_N] [x_word $key] \
              [x_told {wviewer: Show in Schematic: select waveforms of one level: these are of several levels of the hierarchy}]] \
        {{{0 0} {1 0}} ok X1. 0 {Schematic: select waveforms of one level: these are of several} 1}
}

group X2335-D {
    set key $::x_key
    x_put {}
    x_select $key 8
    set r [x_shiftE $key]
    x_design
    check "X2335-D the waveform of a device's current, i(x1.x2.r1.p): the sheet goes to the device's sheet X1.X2 and the device R1 is selected there, as from a row of the Signal Browser" \
        [list $r [x_sim] [lindex [pcall xschem selected_set] 0] [x_word $key]] \
        {ok X1.X2. R1 {Schematic: device R1 selected at X1.X2}}
    x_put x1.x2
    set sel [x_select $key $::x_gi(term)]
    set r [x_shiftE $key]
    x_design
    check "X2335-D A TERMINAL'S CURRENT WRITTEN device:terminal, i(x1.xr5:r1): the sheet goes to the device's level X1 and the device that netlists as xr5 is selected there" \
        [list [llength $sel] $r [x_sim] [lindex [pcall xschem selected_set] 0] [x_word $key] \
              [x_told {wviewer: Show in Schematic: device XR5 selected at X1}]] \
        {1 ok X1. XR5 {Schematic: device XR5 selected at X1} 1}
    x_put x1.x2
    set sel [x_select $key $::x_gi(inner)]
    set r [x_shiftE $key]
    x_design
    check "X2335-D A NODE INSIDE A DEVICE, v(x1.xr5.x0.t1): the device is what has a place on a sheet; the sheet goes to its level X1, the device is selected, and the sentence says the node is inside it" \
        [list [llength $sel] $r [x_sim] [lindex [pcall xschem selected_set] 0] [x_word $key] \
              [x_told {wviewer: Show in Schematic: in device XR5, selected at X1: 't1' is a node inside that device}] \
              [expr {[lindex [wm stackorder .] end] eq $::x_dtop}]] \
        {1 ok X1. XR5 {Schematic: in device XR5, selected at X1} 1 1}
    x_put x1.x2
    set sel [x_select $key $::x_gi(inner2)]
    set r [x_shiftE $key]
    x_design
    check "X2335-D A NODE INSIDE A DEVICE, ONE LEVEL IN, v(x1.xr5.t2): the same answer when the net's own level is the device" \
        [list [llength $sel] $r [x_sim] [lindex [pcall xschem selected_set] 0] [x_word $key] \
              [x_told {wviewer: Show in Schematic: in device XR5, selected at X1: 't2' is a node inside that device}]] \
        {1 ok X1. XR5 {Schematic: in device XR5, selected at X1} 1}
    x_put {}
    x_select $key 9
    set r [x_shiftE $key]
    check "X2335-D the waveform of a device's value, @r.x1.r1\[i\]: the sheet goes to its level X1, and the sentence says no net is highlighted for it" \
        [list $r [x_level] [x_word $key]] \
        [list ok X1. "Schematic: at X1: '@r.x1.r1\[i\]' is no net's voltage"]
}

group X2335-R {
    set key $::x_key
    foreach {gi what word tail} {
        11 {an expression of several signals}
           {select a net's waveform: 'expr1' has several} { signals in its expression}
        5  {a net the sheet does not hold at that level}
           {no net 'nosuch' on the sheet at X1} {; the sheet stays at X1.X2}
        6  {a net the sheet holds twice, in two cases}
           {rename a net: two 'sig' at X1} { (Sig, SIG): they differ only in capitals, none highlighted; the sheet stays at X1.X2}
        7  {a level the design does not have}
           {select a waveform of this design: no 'x9'} {: no instance 'x9'; the sheet stays at X1.X2}
    } {
        x_put x1.x2
        set sel [x_select $key $gi]
        set r [x_shiftE $key]
        check "X2335-R refused, $what: one sentence, short on the status line with the cure first and whole in the Command window; the sheet still two levels down, nothing highlighted on it or on X1's sheet" \
            [list $sel $r [x_word $key] [x_told "wviewer: Show in Schematic: $word$tail"] [x_level] \
                  [pcall xschem list_hilights] [pcall xschem netname_hilighted -path .X1. VB_N]] \
            [list [list [list $gi 0]] ok "Schematic: $word" 1 X1.X2. {} 0]
    }
    x_put x1.x2
    set sel [x_select $key $::x_gi(sweep)]
    set r [x_shiftE $key]
    check "X2335-R refused, the sweep drawn as a waveform: it is no net; the sheet does not move" \
        [list $r [x_word $key] [x_level]] {ok {Schematic: select a net's waveform: 'time' is no net} X1.X2.}
    ## a Waveforms window whose session has no design that can be found
    set k2 [x_session s2 nolib2335 nocell]
    set bad [x_viewer $k2 {v(vin)}]
    x_put x1
    set w0 [llength [pcall xschem windows]]
    set sel [x_select $k2 0]
    set r [x_shiftE $k2]
    check "X2335-R refused, a Waveforms window with no design window to go to: one sentence, no window opened, the design window of the other session stays at X1" \
        [list $bad $sel $r [x_word $k2] [llength [pcall xschem windows]] [x_level]] \
        [list {} {{0 0}} ok {Schematic: this window has no design window to go to} $w0 X1.]
    ms_done $k2
    ## a session on the block, its design window opened on the bench above it
    set k3 [x_session s3 wvsel2335 wsel_mid]
    set bad [x_viewer $k3 {v(x2.net5)}]
    x_put x1
    set sel [x_select $k3 0]
    set r [x_shiftE $k3]
    check "X2335-R refused, a design window opened on an ancestor of the session's design: one sentence for the waveform; the sheet stays at X1" \
        [list $bad $sel $r [x_word $k3] [x_level] [pcall xschem list_hilights]] \
        [list {} {{0 0}} ok {Schematic: open the design at its own top: an ancestor is open} X1. {}]
    ms_done $k3
}

group X2335-E {
    set key $::x_key
    ## the entry of the right-click menu: the waveform under the pointer when it
    ## is not one of the selected, all the selected when it is. Answers the key
    ## written beside the entry and what the entry answered.
    proc x_entry {key gi ti} {
        set m [pcall wviewer::trace_menu_build $key $gi $ti]
        set at -1
        catch {
            for {set i 0} {$i <= [$m index end]} {incr i} {
                if {[$m type $i] eq {command} && [$m entrycget $i -label] eq {Show in Schematic}} { set at $i }
            }
        }
        if {$at < 0} { return NOENTRY }
        set acc [$m entrycget $at -accelerator]
        set ::x_ciw {}
        set r [pcall $m invoke $at]
        catch {wviewer::trace_menu_unpost $key}
        update
        return [list $acc $r]
    }
    ## View > `Descend to here`, picked: what its command answered
    proc x_view_entry {key} {
        set mb [wviewer::window_for $key].wvmenubar.view
        set at -1
        catch {
            for {set i 0} {$i <= [$mb index end]} {incr i} {
                if {[$mb type $i] eq {command} && [$mb entrycget $i -label] eq {Descend to here}} { set at $i }
            }
        }
        if {$at < 0} { return NOENTRY }
        set ::x_ciw {}
        set r [pcall $mb invoke $at]
        update
        return [list [$mb entrycget $at -accelerator] $r]
    }
    x_put {}
    x_select $key 2
    set r [x_entry $key 1 0]
    check "X2335-E Show in Schematic on the right-click menu of a waveform that is not the selected one takes that waveform alone and writes no key beside it: v(x1.vb_n) is highlighted, the selected v(x1.net1) is not" \
        [list $r [x_level] [x_lit VB_N #net1]] {{{} 1} X1. {1 0}}
    x_put {}
    x_select $key {1 2}
    set r [x_entry $key 1 0]
    check "X2335-E ...on a waveform that is one of the selected it takes all of them, as the key does, and writes the key" \
        [list $r [x_level] [x_lit VB_N #net1]] {{Shift+E 1} X1. {1 1}}
    x_put {}
    x_select $key {}
    set r [x_entry $key 1 0]
    check "X2335-E ...and with no waveform selected it takes the waveform under the pointer and writes the key" \
        [list $r [x_level] [x_lit VB_N]] {{Shift+E 1} X1. 1}
    ## the plain key e gets nothing new
    x_put x1.x2
    x_select $key 1
    set strips0 [x_count $key]
    set r [x_key $key e 0]
    check "X2335-E the plain key e with a waveform selected takes nothing to the schematic: the sheet stays two levels down, nothing is highlighted, no strip is gone (none is empty)" \
        [list $r [x_level] [pcall xschem list_hilights] [x_count $key] [x_told {wviewer: Show in Schematic:*}]] \
        [list ok X1.X2. {} $strips0 0]
    ## nothing selected and no row of the Signal Browser: one sentence
    x_put x1.x2
    x_select $key {}
    pcall wviewer::status_note $key {}
    set r [x_shiftE $key]
    check "X2335-E Shift-E over the strips with no waveform selected and no row of the Signal Browser (it is closed): one sentence says what to select, nothing moves" \
        [list $r [x_level] [x_word $key]] {ok X1.X2. {Schematic: select a waveform or a row of the Signal Browser}}
    pcall wviewer::status_note $key {}
    set r [x_view_entry $key]
    check "X2335-E ...and View > Descend to here, which writes the same key, says the same there" \
        [list $r [x_level] [x_word $key]] {{Shift+E 0} X1.X2. {Schematic: select a waveform or a row of the Signal Browser}}
    x_put x1.x2
    x_select $key 1
    set r [x_view_entry $key]
    check "X2335-E View > Descend to here with a waveform selected does what the key does over the strips: the waveform is taken (X1, VB_N highlighted)" \
        [list $r [x_level] [x_lit VB_N]] {{Shift+E 1} X1. 1}
    pcall wviewer::browser_toggle 1 $key
    update
    set tv [wviewer::window_for $key].wvbrowser.pw.tvf.tv
    set ::x_tv $tv
    set row {}
    catch {
        foreach r $::wviewer::browserrows($key) {
            if {[wviewer::dget $r id {}] eq {g:x1}} { set row g:x1 }
        }
    }
    catch {$tv selection set [list $row]}
    update
    x_put {}
    x_select $key {}
    set r [x_shiftE $key]
    check "X2335-E with no waveform selected and a row of the Signal Browser selected (the block x1) the key over the strips descends to that row, as before: the sheet goes to X1, nothing is highlighted" \
        [list $row $r [x_level] [pcall xschem list_hilights]] {g:x1 ok X1. {}}
    x_put {}
    set r [x_view_entry $key]
    check "X2335-E ...and so does View > Descend to here" [list $r [x_level]] {{Shift+E 1} X1.}
    x_put {}
    x_select $key 0
    set r [x_shiftE $key]
    check "X2335-E ...with a waveform selected as well, the key over the strips takes the waveform (X1.X2, net5 highlighted), not the Signal Browser's row" \
        [list $r [x_level] [x_lit net5]] {ok X1.X2. 1}
}

# ---------------------------------------------------------------- X2335-B ---
group X2335-B {
    set key $::x_key
    x_put x1.x2
    set sel [x_select $key $::x_gi(bare)]
    set r [x_shiftE $key]
    check "X2335-B A WAVEFORM NAMED BY A BARE NET NAME (vin, as an output of ASE-L writes it) is that net's: the sheet goes up to the top level and Vin is highlighted" \
        [list [llength $sel] $r [x_level] [x_lit Vin] [x_word $key]] \
        {1 ok {} 1 {Schematic: net Vin highlighted at the top level}}
    x_put {}
    set sel [x_select $key $::x_gi(scaled)]
    set r [x_shiftE $key]
    check "X2335-B AN EXPRESSION OF ONE NET (v(x1.vb_n) 2 *) is that net's waveform: the sheet goes to X1 and VB_N is highlighted" \
        [list [llength $sel] $r [x_level] [x_lit VB_N] [x_word $key]] \
        {1 ok X1. 1 {Schematic: net VB_N highlighted at X1}}
    x_put x1.x2
    set sel [x_select $key $::x_gi(source)]
    set r [x_shiftE $key]
    x_design
    check "X2335-B A SOURCE'S CURRENT (i(v1)): its level is shown, the top one, and the source V1 is selected there" \
        [list [llength $sel] $r [x_sim] [lindex [pcall xschem selected_set] 0] [x_word $key]] \
        {1 ok {} V1 {Schematic: device V1 selected at the top level}}
    x_put x1.x2
    set sel [x_select $key [list 4 $::x_gi(source)]]
    set r [x_shiftE $key]
    x_design
    check "X2335-B a net and a source's current of one level, selected together (v(vin) and i(v1)): the net is highlighted and the source selected, and the Command window says both" \
        [list [llength $sel] $r [x_sim] [x_lit Vin] [lindex [pcall xschem selected_set] 0] \
              [x_told {wviewer: Show in Schematic: net Vin highlighted at the top level; selected V1}]] \
        {2 ok {} 1 V1 1}
    x_put x1.x2
    x_design
    pcall xschem origin 37 21 0.4
    set v0 [x_view]
    set sel [x_select $key $::x_gi(nodev)]
    set r [x_shiftE $key]
    x_design
    check "X2335-B a current whose device the sheet of its level does not hold is refused: one sentence, the sheet back two levels down with its view, nothing selected" \
        [list [llength $sel] $r [x_sim] [expr {[x_view] eq $v0}] [pcall xschem selected_set] [x_word $key] \
              [x_told {wviewer: Show in Schematic: no device 'nodev' at X1; the sheet stays at X1.X2}]] \
        {1 ok X1.X2. 1 {} {Schematic: no device 'nodev' at X1} 1}
    x_put x1.x2
    set sel [x_select $key $::x_gi(lower)]
    set r [x_shiftE $key]
    check "X2335-B a net of the block named in lower case (v(x3.vb_n)): the sheet goes from X1.X2 to x3 and VB_N is highlighted there" \
        [list [llength $sel] $r [x_level] [x_lit VB_N] [x_word $key]] \
        {1 ok x3. 1 {Schematic: net VB_N highlighted at x3}}
}

# ---------------------------------------------------------------- X2335-W ---
group X2335-W {
    set key $::x_key
    ## the design two levels down in its tab; the main window shows its other tab
    x_put x1.x2
    x_design
    pcall xschem origin 37 21 0.4
    set v0 [x_view]
    catch {xschem new_schematic switch $::x_main}
    update
    x_select $key 5
    x_front $key
    set s0 [x_screen]
    set r [x_shiftE $key]
    set s1 [x_screen]
    check "X2335-W A REFUSED PRESS LEAVES THE SCREEN AS IT WAS (a net the sheet does not hold, the design in a tab that is not shown): the tab that was shown is shown, the Waveforms window is in front, the keyboard is in its plot" \
        [list $r $s0 $s1 [x_word $key]] \
        [list ok [list $::x_main [wviewer::window_for $key] [ms_drw $key]] [list $::x_main [wviewer::window_for $key] [ms_drw $key]] \
              {Schematic: no net 'nosuch' on the sheet at X1}]
    check "X2335-W ...the walk went away and came back: the sheet is two levels down again with the view it had" \
        [list [x_level] [expr {[x_view] eq $v0}]] {X1.X2. 1}
    ## the design window minimized
    x_put x1.x2
    wm iconify $::x_dtop
    for {set i 0} {$i < 100 && [wm state $::x_dtop] ne {iconic}} {incr i} { update ; after 20 }
    if {[wm state $::x_dtop] ne {iconic}} {
        puts "skip: X2335-W (a minimized design window) -- this display minimizes nothing (no window manager)"
    } else {
        x_select $key 5
        x_front $key
        set r [x_shiftE $key]
        ## read once the event loop has run for a second: a check the door's
        ## raise leaves behind comes a moment after the press
        set t0 [clock milliseconds]
        while {[clock milliseconds] - $t0 < 1000} { update ; after 25 }
        check "X2335-W a design window that was minimized STAYS minimized after a refused press, a second later too: it is not on the screen, the Waveforms window is in front with the keyboard" \
            [list $r [wm state $::x_dtop] [winfo ismapped $::x_dtop] [lindex [wm stackorder .] end] [focus] [x_word $key]] \
            [list ok iconic 0 [wviewer::window_for $key] [ms_drw $key] {Schematic: no net 'nosuch' on the sheet at X1}]
    }
    wm deiconify $::x_dtop
    x_mapped $::x_dtop
    ## a design the press itself opens (the block's own sheet, in a new tab), then refused
    x_put {}
    set k5 [x_session s5 wvsel2335 wsel_mid]
    set bad [x_viewer $k5 {v(vin)}]
    x_design
    update
    x_select $k5 0
    x_front $k5
    set w0 [llength [pcall xschem windows]]
    set s0 [x_screen]
    set r [x_shiftE $k5]
    set s1 [x_screen]
    check "X2335-W a design the press opened in a new tab and was then refused on (its sheet holds no such net): the tab stays open, out of view; the tab that was shown is shown, the Waveforms window in front with the keyboard" \
        [list $bad $r [expr {[llength [pcall xschem windows]] - $w0}] [expr {$s1 eq $s0}] [lindex $s0 0] [x_word $k5]] \
        [list {} ok 1 1 $::x_dwin {Schematic: no net 'vin' on the sheet at the top level}]
    ms_done $k5
}

# ---------------------------------------------------------------- X2335-A ---
group X2335-A {
    set key $::x_key
    ## the editor's question about unsaved edits, answered by a stand-in that
    ## notes it ({}: Cancel)
    set ::x_asked {}
    set ::x_answer {}
    rename ::ask_save ::x_ask_save_real
    proc ::ask_save {args} { lappend ::x_asked [string map [list \n { }] [lindex $args 0]] ; return $::x_answer }
    x_put x1
    x_design
    pcall xschem wire 0 600 100 600
    pcall xschem unselect_all
    pcall xschem select instance R1
    pcall xschem origin 37 21 0.4
    set st0 [list [pcall xschem get wires] [pcall xschem get modified] [x_view] [lindex [pcall xschem selected_set] 0]]
    x_select $key 1
    set r [x_shiftE $key]
    x_design
    set st1 [list [pcall xschem get wires] [pcall xschem get modified] [x_view] [lindex [pcall xschem selected_set] 0]]
    check "X2335-A ON THE NET'S OWN SHEET WITH AN UNSAVED EDIT, the block named X1 and the results file writing x1: nothing is asked; the wires, the mark of the edit, the view and the selection are as they were; the net is highlighted" \
        [list $r $::x_asked [lindex $st0 1] [lindex $st0 3] [expr {$st1 eq $st0}] [x_sim] [x_lit VB_N] [x_word $key]] \
        {ok {} 1 R1 1 X1. 1 {Schematic: net VB_N highlighted at X1}}
    ## a level that is really left keeps the editor's question; Cancel keeps the edit
    set ::x_asked {}
    x_select $key 4
    set r [x_shiftE $key]
    x_design
    check "X2335-A a level that is really left keeps the editor's question: Cancel, and one sentence names the cure; the sheet and its edit stay" \
        [list $r [llength $::x_asked] [x_sim] [pcall xschem get modified] [x_word $key]] \
        {ok 1 X1. 1 {Schematic: save or drop the sheet's edits first}}
    ## the edit is dropped by the editor's own answer, nothing is written
    set ::x_answer no
    x_put {}
    rename ::ask_save {}
    rename ::x_ask_save_real ::ask_save
    check "X2335-A (the fixture) the edit was dropped at the editor's question and no file of the fixture was written" \
        [list [x_sim] [pcall xschem get modified] [expr {[x_files] eq $::x_files0}]] {{} 0 1}
}

# ---------------------------------------------------------------- X2335-F ---
group X2335-F {
    set key $::x_key
    set w [wviewer::window_for $key].wvstatus.l
    set f [$w cget -font]
    set pad [expr {[winfo reqwidth $w] - [font measure $f [$w cget -text]]}]
    set long Xtop.Xmid.NET_OUTPUT_STAGE_N12
    set wide {}
    set kinds [pcall wviewer::wave_sch_kinds]
    ## the list is the command's own: it holds the kinds the rows above read
    set known [lmap k {net nets device level several missing nodevice edits busy either} {expr {[lsearch -exact $kinds $k] >= 0}}]
    foreach k $kinds {
        set n [pcall wviewer::wave_sch_clip $long]
        set a [expr {$k in {nets manydev} ? 12 : $n}]
        set line [wviewer::status_noted [wviewer::status_text single {} {}] "Schematic: [pcall wviewer::wave_sch_msg $k $a $n $n]"]
        set px [expr {[font measure $f $line] + $pad}]
        if {$px > $::x_status_width} { lappend wide [list $k $px] }
    }
    check "X2335-F EVERY SENTENCE OF THE COMMAND FITS THE STATUS LINE of a Waveforms window as wide as the user's, in the window's own font at the key file's size, each built with a long name clipped (the kinds that do not, with the pixels they need)" \
        [list [lsort -unique $known] [expr {[string length $long] == 30}] [expr {[font actual $f -size] == $::ase_font_size}] $wide] {1 1 1 {}}
    ## a refusal with the pointer over the plot: shown at once, the read-out behind it
    x_put x1
    x_select $key {0 1}
    pcall wviewer::status_note $key {}
    set t0 [clock milliseconds]
    set r [x_shiftE $key]
    set line [x_line $key]
    set dt [expr {[clock milliseconds] - $t0}]
    check "X2335-F A REFUSAL IS ON THE STATUS LINE AT ONCE WITH THE POINTER OVER THE PLOT: the sentence whole, before the pointer's read-out, where the two do not fit the line together" \
        [list $r [expr {[string first {Schematic: select waveforms of one level: these are of several} $line] > 0}] \
              [regexp {x: \S+\s+y: \S+$} $line] [pcall wviewer::status_fits $w $line] [expr {$dt < 500}]] {ok 1 1 0 1}
    ## the sentence of Keep Selected Only takes the same road
    x_select $key {}
    pcall wviewer::status_note $key {}
    lassign [ms_inpix $key 0] px py
    ms_focus $key
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ctx $key
    set held [pcall wviewer::status_hold_ms]
    pcall wviewer::keep_selected_strips $key
    ms_ev $key <Motion> -x [expr {$px + 1}] -y $py -state 0
    set line [x_line $key]
    check "X2335-F the sentence of Keep Selected Only, said by the same road, holds the line (six seconds, in milliseconds) while the pointer moves over the plot" \
        [list $held [expr {[string first [wviewer::keep_note_none] $line] > 0}]] {6000 1}
    pcall wviewer::status_note $key {}
}

# ---------------------------------------------------------------- X2335-T ---
## a key's press and release sent to the Signal Browser's tree, the keyboard
## there first (answered: was it there)
proc x_treekey {ks st} {
    set tv $::x_tv
    for {set i 0} {$i < 100} {incr i} {
        catch {focus -force $tv} ; update
        if {[focus -displayof $tv] eq $tv} { break }
        after 20
    }
    set had [expr {[focus -displayof $tv] eq $tv}]
    set ::x_ciw {}
    event generate $tv <KeyPress> -keysym $ks -state $st
    event generate $tv <KeyRelease> -keysym $ks -state $st
    x_pump 6
    return $had
}
group X2335-T {
    set key $::x_key
    check "X2335-T the Signal Browser's tree carries the key's tag first, and the tag's Shift-E is the descend" \
        [list [lindex [bindtags $::x_tv] 0] [string match {*wviewer::browser_descend_at*break*} [bind WaveBrowserTree <Key-E>]] \
              [bind $::x_tv <Key-E>]] {WaveBrowserTree 1 {}}
    catch {$::x_tv selection set [list g:x1]}
    x_put {}
    x_select $key {}
    set k [x_treekey E 1]
    check "X2335-T Shift-E typed in the tree descends to the row selected there, as before" [list $k [x_level]] {1 X1.}
    check "X2335-T ...and the keyboard is on the design window's sheet after it, not on its frame" \
        [x_kb $::x_dtop] [expr {$::x_dtop eq {.} ? {.drw} : "$::x_dtop.drw"}]
    ## the lines of the key file's block, given as the block writes them
    set rc [x_slurp [file join $repo src cadence_style_rc]]
    set lines [regexp -all -inline -line {^# (bind Wave(?:Viewer|BrowserTree) <Key-[EG]> \{[^\n]*\})$} $rc]
    set given 0
    foreach {- l} $lines { if {![catch {uplevel #0 $l}]} { incr given } }
    x_put x1.x2
    x_select $key 1
    set r1 [x_shiftE $key]
    set l1 [x_level]
    set r2 [x_key $key G 1]
    check "X2335-T WITH THE KEY FILE'S FOUR LINES GIVEN, over the strips Shift-E does nothing and Shift-G takes the selected waveform to the schematic" \
        [list $given $r1 $l1 $r2 [x_level] [x_lit VB_N]] {4 ok X1.X2. ok X1. 1}
    x_put {}
    x_select $key {}
    set k1 [x_treekey E 1]
    set l1 [x_level]
    set k2 [x_treekey G 1]
    check "X2335-T ...and in the Signal Browser's tree Shift-E does nothing and Shift-G descends to the row" \
        [list $k1 $l1 $k2 [x_level]] {1 {} 1 X1.}
    ## the keys as shipped again
    foreach tag {WaveViewer WaveBrowserTree} { bind $tag <Key-G> {} ; bind $tag <Key-E> {} }
    set ::wviewer::tagbinds 0
    pcall wviewer::install_default_binds
    check "X2335-T (the fixture) the shipped keys are back" \
        [list [string match {*browser_descend_at*} [bind WaveViewer <Key-E>]] [string match {*browser_descend_at*} [bind WaveBrowserTree <Key-E>]] \
              [bind WaveViewer <Key-G>] [bind WaveBrowserTree <Key-G>]] {1 1 {} {}}
}

# ---------------------------------------------------------------- X2335-G ---
group X2335-G {
    set key $::x_key
    ## the viewer cannot be read: the read of the selection answers so
    rename ::wviewer::wave_sch_selected ::wviewer::x_sel_real
    proc ::wviewer::wave_sch_selected {token} { return busy }
    catch {$::x_tv selection set [list g:x1]}
    x_put {}
    x_select $key 1
    set r [x_shiftE $key]
    set told [x_told {wviewer: Show in Schematic: try again when the other command has ended: the viewer cannot be read while another command is under way, nothing shown}]
    set desc [x_told {signal browser: descended*}]
    set lvl [x_level]
    set wrd [x_word $key]
    ## the right-click entry in the same state (the state itself is the stand-in
    ## above: the entry's command is called as the menu calls it)
    pcall wviewer::status_note $key {}
    set ::x_ciw {}
    set e [pcall wviewer::trace_to_schematic $key 1 0]
    set e2 [list $e [x_level] [x_word $key] \
              [x_told {wviewer: Show in Schematic: try again when the other command has ended: the viewer cannot be read while another command is under way, nothing shown}] \
              [pcall wviewer::trace_sch_is_key busy 1 0]]
    rename ::wviewer::wave_sch_selected {}
    rename ::wviewer::x_sel_real ::wviewer::wave_sch_selected
    check "X2335-G ...and the entry of the right-click menu, in that state, takes nothing either: the same sentence, the sheet stays, and the key is not written beside it" \
        $e2 {0 {} {Schematic: try again when the other command has ended} 1 0}
    check "X2335-G WHILE THE VIEWER CANNOT BE READ Shift-E over the strips takes nothing, not the Signal Browser's row either: one sentence says to try again, the sheet stays at the top level" \
        [list $r $lvl $wrd $desc $told] \
        {ok {} {Schematic: try again when the other command has ended} 0 1}
    ## a fault of the program on the way: the proc that reads a net off the
    ## sheet is a stand-in that throws, after the walk has gone one level up
    rename ::wviewer::wave_sch_net ::wviewer::x_net_real
    proc ::wviewer::wave_sch_net {leaf} { error {a fault made for this row} }
    x_put x1.x2
    x_select $key 1
    set r [x_shiftE $key]
    rename ::wviewer::wave_sch_net {}
    rename ::wviewer::x_net_real ::wviewer::wave_sch_net
    check "X2335-G A FAULT OF THE PROGRAM ON THE WAY is not said as a thing to try again: the sentence says that the program met a fault and that nothing moved, the fault's own words are in the Command window, and the sheet is two levels down as it was" \
        [list $r [x_word $key] [x_told {wviewer: Show in Schematic: the program met a fault: nothing moved: a fault made for this row}] [x_level]] \
        {ok {Schematic: the program met a fault: nothing moved} 1 X1.X2.}
}

# ---------------------------------------------------------------- X2335-O ---
group X2335-O {
    set key $::x_key
    ## a second results file: a net the session's file holds too, and one the sheet does not hold
    set f2 [file join [file dirname $::x_rawf($key)] other_ase.raw]
    x_raw $f2 {v(x1.vb_n) v(x1.elsewhere)}
    ms_ctx $key
    set rd [pcall xschem raw read $f2 tran]
    set idx {}
    set own {}
    foreach db [pcall wviewer::signal_list_all $key] {
        if {[wviewer::dget $db path {}] eq $f2} { set idx [wviewer::dget $db idx {}] } else { set own [wviewer::dget $db idx {}] }
    }
    ms_ctx $key
    catch {xschem raw switch $own}
    set g1 [x_strip $key v(x1.vb_n) {} {} $idx]
    set g2 [x_strip $key v(x1.elsewhere)]
    set tr1 [lindex [wviewer::dget [lindex [ms_gs $key] $g1] traces {}] 0]
    check "X2335-O (the fixture) a second results file is read beside the session's own, and two waveforms are drawn from it" \
        [list $rd [expr {$idx ne {} && $own ne {}}] [llength $g1] [llength $g2] [file tail [wviewer::dget $tr1 rawfile {}]]] \
        {1 1 1 1 other_ase.raw}
    x_put x1.x2
    x_select $key $g1
    set r [x_shiftE $key]
    check "X2335-O A WAVEFORM OF ANOTHER RESULTS FILE is taken in the session's design: the sheet goes to X1, VB_N is highlighted; the Command window names the file, the status line has no room for it" \
        [list $r [x_level] [x_lit VB_N] [x_word $key] \
              [x_told {wviewer: Show in Schematic: net VB_N highlighted at X1 (from other_ase.raw)}]] \
        {ok X1. 1 {Schematic: net VB_N highlighted at X1} 1}
    x_put x1.x2
    x_select $key $g2
    set r [x_shiftE $key]
    check "X2335-O ...and one whose net the sheet does not hold is refused: one sentence, the sheet stays two levels down" \
        [list $r [x_level] [pcall xschem list_hilights] [x_word $key]] \
        {ok X1.X2. {} {Schematic: no net 'elsewhere' on the sheet at X1}}
}

# ---------------------------------------------------------------- X2335-X ---
## the X server's own key (real_keys.py, XTEST): it goes where a hand's key goes
set ::x_rk [file join [file dirname [info script]] real_keys.py]
set ::x_real [expr {![catch {exec python3 $::x_rk $::env(DISPLAY) probe} x_rkp] && [string match {real_keys: ok*} $x_rkp]}]
set ::x_wm 0
catch {
    set id [exec sh -c {xprop -root _NET_SUPPORTING_WM_CHECK 2>/dev/null | sed 's/.*# //'}]
    if {[regexp {^0x[0-9a-f]+$} $id]} { set ::x_wm 1 }
}
if {!$::x_real} {
    puts "skip: X2335-X needs real keys (python3, the XTEST extension, an Xvfb of this machine): $x_rkp"
} elseif {!$::x_wm} {
    puts "skip: X2335-X -- no window manager on this display (AUDIT_WM=none): where a real key lands is the window manager's"
} else {
    ## the title of the window the window manager says is the active one
    proc x_active {} {
        if {[catch {exec xprop -root _NET_ACTIVE_WINDOW} a] || ![regexp {(0x[0-9a-f]+)} $a -> id]} { return ? }
        if {[catch {exec xprop -id $id WM_NAME} t] || ![regexp {= "(.*)"} $t -> nm]} { return ?$id }
        return $nm
    }
    group X2335-X {
        set key $::x_key
        x_put x1.x2
        x_select $key {}
        ## the waveform selected by a click sent to the plot; the keyboard where
        ## that click leaves it, the pointer over the plot; then the real key
        set sel [x_click $key 1]
        set drw [ms_drw $key]
        set vt [wviewer::window_for $key]
        lassign [ms_inpix $key 0] px py
        catch {raise $vt}
        event generate $drw <Motion> -warp 1 -x $px -y $py
        x_pump 8
        ## the keyboard in the plot: Tk says so and the window manager says the
        ## Waveforms window is the active one (asked with a bound)
        set kb 0
        for {set i 0} {$i < 120} {incr i} {
            catch {focus -force $drw} ; update
            if {[focus -displayof .] eq $drw && [x_active] eq [wm title $vt]} { set kb 1 ; break }
            after 50
        }
        ms_ctx $key
        set ::x_ciw {}
        catch {exec python3 $::x_rk $::env(DISPLAY) key Shift_L+e}
        for {set i 0} {$i < 200 && ![x_told {wviewer: Show in Schematic:*}]} {incr i} { update ; after 25 }
        x_pump 6
        check "X2335-X THE REAL KEY (the X server's own Shift and e, the keyboard in the plot, the pointer over it, the waveform v(x1.vb_n) selected): the sheet goes from X1.X2 to X1, VB_N is highlighted, the design window is in front" \
            [list $sel $kb [x_told {wviewer: Show in Schematic: net VB_N highlighted at X1}] [x_level] [x_lit VB_N] \
                  [expr {[lindex [wm stackorder .] end] eq $::x_dtop}]] \
            {{{1 0}} 1 1 X1. 1 1}
        ## the next key of a hand, with no click between: the schematic's own
        ## way up (Ctrl-e), the X server's key again
        set kbd [x_kb $::x_dtop]
        catch {exec python3 $::x_rk $::env(DISPLAY) key Control_L+e}
        for {set i 0} {$i < 120 && [x_sim] ne {}} {incr i} { update ; after 25 }
        check "X2335-X THE NEXT REAL KEY, WITH NO CLICK, IS THE SCHEMATIC'S: the keyboard is on the sheet, and the X server's own Ctrl and e take the sheet one level up, to the top" \
            [list $kbd [x_level]] [list [expr {$::x_dtop eq {.} ? {.drw} : "$::x_dtop.drw"}] {}]
    }
}
check "X2335-E no error was raised in the background by any row" $::ms_bg {}

# ---------------------------------------------------------------- X2335-L ---
## the lines of the session log from byte `from` on that are no comment; its remarks
proc x_logged {from {what lines}} {
    set f [open $::x_logf r]
    seek $f $from
    set t [read $f]
    close $f
    if {$what eq {remarks}} {
        return [lmap l [split $t "\n"] {expr {[string match {#!*} $l] ? $l : [continue]}}]
    }
    return [lmap l [split $t "\n"] {expr {$l eq {} || [string index $l 0] eq {#} ? [continue] : $l}}]
}
set ::x_logf [pcall xschem get actionlog_filename]
if {$::x_logf eq {} || ![file exists $::x_logf]} {
    puts "skip: X2335-L needs the session log (--logdir)"
} else {
    group X2335-L {
        set key $::x_key
        x_put x1.x2
        x_select $key 1
        ms_focus $key
        set at [file size $::x_logf]
        x_shiftE $key
        set lines [x_logged $at]
        check "X2335-L (the session log) A PRESS THAT TOOK A WAVEFORM TO THE SCHEMATIC WRITES ONE LINE, a command that names the level and the net (no place of a waveform), and no line of the walk it made (two levels down to one)" \
            $lines [list [list wviewer::signals_to_schematic $key x1 vb_n {} {}]]
        ## the line given again where the Waveforms window is the current one,
        ## with ANOTHER waveform selected there: the line reads no waveform
        x_put {}
        x_select $key 0
        ms_ctx $key
        set cur [expr {[pcall xschem get current_win_path] eq [ms_drw $key]}]
        set e [catch {uplevel #0 [lindex $lines 0]} rr]
        check "X2335-L ...THE LINE GIVEN AGAIN with the Waveforms window current, another waveform selected there and the sheet at the top level, shows what the press showed: the sheet at X1, VB_N highlighted" \
            [list $cur $e $rr [x_level] [x_lit VB_N]] {1 0 1 X1. 1}
        ## a device's current and a net of the top sheet: their lines
        x_put x1.x2
        x_select $key $::x_gi(term)
        set at [file size $::x_logf]
        x_shiftE $key
        set l2 [x_logged $at]
        x_put x1.x2
        x_select $key 4
        set at [file size $::x_logf]
        x_shiftE $key
        set l3 [x_logged $at]
        check "X2335-L ...a device's current writes the level and the device, a net of the top sheet the top level and the net" \
            [list $l2 $l3] [list [list [list wviewer::signals_to_schematic $key x1 {} xr5 {}]] \
                                 [list [list wviewer::signals_to_schematic $key {} vin {} {}]]]
        x_put x1.x2
        x_select $key {}
        set e2 [catch {uplevel #0 [lindex $l2 0]} r2]
        x_design
        set got2 [list [x_sim] [lindex [pcall xschem selected_set] 0]]
        x_put x1.x2
        set e3 [catch {uplevel #0 [lindex $l3 0]} r3]
        check "X2335-L ...and each given again with no waveform selected shows the same: the device XR5 selected at X1; the net Vin highlighted at the top level" \
            [list $e2 $r2 $got2 $e3 $r3 [x_level] [x_lit Vin]] {0 1 {X1. XR5} 0 1 {} 1}
        ## a line whose sixth word is no list (a log edited by hand) is carried out all the same
        x_put x1.x2
        set e5 [catch {uplevel #0 [list wviewer::signals_to_schematic $key {} vin {} {} "a \{b"]} r5]
        check "X2335-L ...and a line whose sixth word is no list shows the same and is no error: the replay goes on" \
            [list $e5 $r5 [x_level] [x_lit Vin]] {0 1 {} 1}
        ## a line for a session that is not there is refused with one sentence
        set ::x_ciw {}
        set e4 [catch {uplevel #0 [list wviewer::signals_to_schematic nolib2335/gone/schematic x1 vb_n {} {}]} r4]
        check "X2335-L ...a line whose session is not there is refused with one sentence and no error: the replay goes on" \
            [list $e4 $r4 [x_told {wviewer: Show in Schematic: this window has no design window to go to*}]] {0 0 1}
        x_put x1.x2
        x_select $key 5
        set at [file size $::x_logf]
        x_shiftE $key
        check "X2335-L a press that was refused after its walk (a net the sheet does not hold) writes no line, of the command or of the walk there and back; its sentence is a remark" \
            [list [x_word $key] [x_logged $at] [llength [x_logged $at remarks]]] \
            [list {Schematic: no net 'nosuch' on the sheet at X1} {} 1]
        ## the Signal Browser's row
        catch {$::x_tv selection set [list g:x1]}
        x_put {}
        x_select $key {}
        set at [file size $::x_logf]
        x_treekey E 1
        set lines [x_logged $at]
        check "X2335-L THE SIGNAL BROWSER'S ROW, descended to by Shift-E in the tree, writes one line too: the way to the row's path" \
            [list [x_level] $lines] [list X1. [list [list wviewer::browser_descend_path $key x1]]]
        x_put {}
        ms_ctx $key
        set e [catch {uplevel #0 [lindex $lines 0]} rr]
        check "X2335-L ...and that line given again with the Waveforms window current descends to the row's level" \
            [list $e $rr [x_level]] {0 1 X1.}
    }
}
ms_done $::x_key
ms_end
