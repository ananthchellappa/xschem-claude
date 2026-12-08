# test_full_tab_row_can_be_reached_2001.tcl -- issue 2001: every tab of a full row can be
# reached in a window 1300 px wide (doc/claude/issues/2001-*.md). With all twenty places
# for a tab taken the row showed the first thirteen; the other seven and the ` + ` were
# beyond the window's right edge. A display-only suite: the row of tabs is a row of widgets.
#
#   T1  three tabs: the row looks as it did (every name whole)
#   T2  twenty tabs, the window 1300 px wide: every tab and the ` + ` lie inside the window,
#       and the cut names still read differently (a name is cut in the middle)
#   T3  the last tab and the ` + ` are what a click at their middle lands on, and a click
#       generated on the last tab brings it forward
#   T4  a cut name keeps the `*` of an unsaved edit at its end; the whole name is the title
#   T5  the window made 800 px wide: still every tab inside; made 1900 px wide: wider again
#   T6  tabs closed until five stay: every name whole again
#   T7  the keys' road along the row (next_tab) still visits every tab once
#   S   a family of names that begin alike, symbols and schematics, twenty tabs at 1307 px:
#       no two read alike, a symbol keeps `.sym`, a cut name ends with the letters before
#       the extension, `.sch` is left out of every tab of the row, the `*` after the mark
#   G   the fit is made again only when something it depends on has changed. set_tab_names
#       comes at every forced refresh of the title (every window or tab switch): in a full
#       row a second one with nothing changed makes no fit (a count of tabs_fit_short) and
#       leaves every tab's text; a `*` coming and going, a tab renamed by Save as, a tab
#       closed, a tab made, the window narrower and wider, the tabs' font changed: each
#       makes the fit again
#
# WHICH ROWS CARRY THE REPAIR: the receipt R9-T-fix.md says how each was seen red.

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
    flush stdout
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
if {!$GUI} {
    puts "skip: T1 to T7 the row of tabs (a row of widgets: no display on this arm)"
    puts "OVERALL: ok (0 checks)"
    puts "RESULT: ALL PASS"
    exit 0
}

## the autosave is off: nothing is written beside a sheet, and nothing into the startup folder
set ::autosave_backup 0
set ::litter0 [file exists [file join [test_startup_dir] untitled~.sch]]
set no_recent_files 1 ; set ::update_recent_files 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch full_tab_row_can_be_reached_2001]
proc wfile {p body} { file mkdir [file dirname $p] ; set f [open $p w]; puts $f $body; close $f }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set symtext "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append symtext "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append symtext "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\n"
append symtext "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
## twenty sheets with names of the length a bench has
for {set i 0} {$i < 20} {incr i} {
    set SH($i) [file join $scratch [format tb_amplifier_%02d.sch $i]]
    wfile $SH($i) "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
}
set ::BG {}
proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" }
proc ::tk_messageBox {args} { return ok }
proc ::ask_save {args} { return no }
proc cur {} { xschem get current_win_path }
# the window made w pixels wide, and waited for (a bounded poll, no fixed wait)
proc wide {w} {
    wm geometry . ${w}x700+0+0
    for {set i 0} {$i < 200} {incr i} {
        update
        if {[winfo width .] == $w && [winfo width .tabs] == $w} { update idletasks ; update ; return 1 }
        after 20
    }
    puts "note: the window did not come to $w px: it is [winfo width .] px, the row [winfo width .tabs] px"
    return 0
}
# the tabs of the row, left to right, and the ` + `
proc row {} { set r {} ; foreach b [pack slaves .tabs] { lappend r $b } ; return $r }
# how many widgets of the row cannot be reached: not on screen at all (the packer takes a
# widget off when no room is left for it), ending beyond the row's right edge, or cut
# (narrower than the widget asks to be)
proc beyond {} {
    update idletasks ; update
    set n 0 ; set edge [winfo width .tabs]
    foreach b [row] {
        if {![winfo ismapped $b] || [winfo x $b] + [winfo width $b] > $edge || [winfo width $b] < [winfo reqwidth $b]} { incr n }
    }
    return $n
}
# what a click at the middle of a widget lands on
proc under {b} {
    winfo containing [expr {[winfo rootx $b] + [winfo width $b] / 2}] [expr {[winfo rooty $b] + [winfo height $b] / 2}]
}
# a tab clicked as a hand does it: the pointer onto its middle, the button pressed and let go
proc tabclick {b} {
    raise . ; update
    set x [expr {[winfo width $b] / 2}] ; set y [expr {[winfo height $b] / 2}]
    set X [expr {[winfo rootx $b] + $x}] ; set Y [expr {[winfo rooty $b] + $y}]
    event generate $b <Enter> ; update
    event generate $b <Motion> -x $x -y $y -rootx $X -rooty $Y ; update
    event generate $b <ButtonPress-1> -x $x -y $y -rootx $X -rooty $Y ; update
    event generate $b <ButtonRelease-1> -x $x -y $y -rootx $X -rooty $Y ; update
}
proc whole {} {
    set n 0
    foreach b [row] {
        if {![string match .tabs.x* $b]} continue
        set w [lindex [$b cget -command] 3]
        set c [cur] ; xschem new_schematic switch $w ; update
        set nm [file tail [xschem get schname]][expr {[xschem get modified] ? {*} : {}}]
        xschem new_schematic switch $c ; update
        if {[$b cget -text] eq $nm} { incr n }
    }
    return $n
}

group T {
    set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
    set ::tabbed_interface 1 ; setup_tabbed_interface ; update
    xschem set_modify 0
    xschem load $SH(0)
    set w0 [cur]
    set ok1300 [wide 1300]
    puts "note: the screen is [winfo screenwidth .]x[winfo screenheight .]; the window manager: [expr {[catch {exec sh -c {command -v openbox}}] ? {none found} : {openbox}}] (AUDIT_WM=[expr {[info exists ::env(AUDIT_WM)] ? $::env(AUDIT_WM) : {unset}}])"
    # T1 three tabs
    for {set i 1} {$i < 3} {incr i} { xschem new_schematic create {} $SH($i) ; update }
    check "T1 THREE TABS IN A WINDOW 1300 PX WIDE LOOK AS THEY DID (the window came to its width; tabs; names shown whole; widgets beyond the edge)" \
        [list $ok1300 [expr {[llength [row]] - 1}] [whole] [beyond]] {1 3 3 0}
    set w3 [winfo width .tabs.x1]

    # T2 twenty tabs
    for {set i 3} {$i < 20} {incr i} { xschem new_schematic create {} $SH($i) ; update }
    set ntab [expr {[llength [row]] - 1}]
    set widths {} ; foreach b [row] { lappend widths [winfo width $b] }
    puts "note: twenty tabs at 1300 px: the row's widgets are [lsort -unique -integer $widths] px wide (a tab of three was $w3 px); the last tab reads `[[lindex [row] end-1] cget -text]`"
    check "T2 TWENTY TABS IN A WINDOW 1300 PX WIDE: EVERY TAB AND THE ` + ` LIE INSIDE THE WINDOW (tabs; the ` + ` is the last of the row; widgets that cannot be reached; the house is full)" \
        [list $ntab [lindex [row] end] [beyond] [hi_descend_house_full]] {20 .tabs.add 0 1}
    set names {} ; foreach b [lrange [row] 0 end-1] { lappend names [$b cget -text] }
    check "T2b THE TWENTY CUT NAMES STILL READ DIFFERENTLY: the sheets differ at the end of their names, and a cut name keeps its end (different names among the twenty; the first tab's; the last tab's)" \
        [list [llength [lsort -unique $names]] [string match tb*00 [lindex $names 0]] [string match tb*19 [lindex $names end]]] {20 1 1}

    # T3 a click reaches the last tab and the ` + `
    set lastb [lindex [row] end-1]
    raise . ; update
    set u1 [under $lastb] ; set u2 [under .tabs.add]
    xschem new_schematic switch $w0 ; update
    tabclick $lastb
    check "T3 THE LAST TAB AND THE ` + ` ARE WHAT A CLICK AT THEIR MIDDLE LANDS ON, AND A CLICK ON THE LAST TAB BRINGS ITS SHEET FORWARD (under the last tab's middle: itself; under the ` + `: itself; the sheet in front after the click)" \
        [list [expr {$u1 eq $lastb}] [expr {$u2 eq {.tabs.add}}] [file tail [xschem get schname]]] \
        [list 1 1 [file tail $SH(19)]]

    # T4 the `*` of an unsaved edit stays at the end of a cut name
    xschem select instance 0 ; xschem delete ; xschem unselect_all ; update
    set t [$lastb cget -text]
    check "T4 A CUT NAME KEEPS THE `*` OF AN UNSAVED EDIT AT ITS END AND STARTS AS THE SHEET'S NAME DOES (the name is cut; ends with `*`; starts with the sheet's first letters; the window's title holds the whole name; still nothing beyond the edge)" \
        [list [expr {$t ne "[file tail $SH(19)]*"}] [string match {*\*} $t] [string match tb* $t] \
              [string match "*[file tail $SH(19)]*" [wm title .]] [beyond]] {1 1 1 1 0}
    xschem undo ; xschem set_modify 0 ; update

    # T5 the window dragged narrower, then wider
    set ok800 [wide 800]
    set b800 [beyond] ; set t800 [$lastb cget -text]
    set ok1900 [wide 1900]
    set b1900 [beyond] ; set t1900 [$lastb cget -text]
    puts "note: the last tab reads `$t800` at 800 px and `$t1900` at 1900 px (the screen is [winfo screenwidth .] px wide)"
    check "T5 THE WINDOW MADE 800 PX WIDE: STILL EVERY TAB AND THE ` + ` INSIDE; MADE WIDER AGAIN THE NAMES GROW AGAIN (came to 800; beyond the edge; beyond the edge at the larger width; the name at the larger width is longer)" \
        [list $ok800 $b800 $b1900 [expr {[string length $t1900] > [string length $t800]}]] {1 0 0 1}
    wide 1300

    # T7 the keys' road along the row
    xschem new_schematic switch $w0 ; update
    set seen {}
    for {set i 0} {$i < 20} {incr i} { next_tab ; update ; lappend seen [cur] }
    check "T7 next_tab STILL VISITS EVERY TAB ONCE AND COMES BACK (different tabs visited in twenty steps; back on the first)" \
        [list [llength [lsort -unique $seen]] [expr {[cur] eq $w0}]] {20 1}

    # T6 tabs closed until five stay
    foreach b [lrange [row] 5 end-1] {
        set w [lindex [$b cget -command] 3]
        xschem new_schematic switch $w ; update
        xschem set_modify 0
        xschem new_schematic destroy $w {} ; update
    }
    xschem new_schematic switch $w0 ; update
    check "T6 TABS CLOSED UNTIL FIVE STAY: EVERY NAME IS WHOLE AGAIN (tabs; names shown whole; beyond the edge)" \
        [list [expr {[llength [row]] - 1}] [whole] [beyond]] {5 5 0}
    foreach b [lrange [row] 1 end-1] {
        set w [lindex [$b cget -command] 3]
        xschem new_schematic switch $w ; update
        xschem set_modify 0
        xschem new_schematic destroy $w {} ; update
    }
    xschem new_schematic switch $w0 ; update
    xschem set_modify 0

    # S  a family of names that begin alike, symbols and schematics, in a full row at the
    #    width the user's window is saved with
    set ok1307 [wide 1307]
    set fam {amp_core.sym amp_bias.sym amp_startup.sym amp_output.sym amp_core.sch amp_bias.sch
             amp_startup.sch amp_output.sch bandgap.sym bandgap_opamp.sym bandgap.sch
             bandgap_opamp.sch a1.sch b2.sch tb_amplifier_01.sch tb_amplifier_02.sch
             tb_amplifier_03.sch tb_amplifier_04.sch tb_amplifier_05.sch}
    foreach n $fam {
        set p [file join $scratch $n]
        if {![file exists $p]} { wfile $p [expr {[string match *.sym $n] ? $symtext : "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"}] }
        xschem new_schematic create {} $p ; update
    }
    # the name a tab reads, by the sheet it shows
    proc reads {} {
        set r {}
        foreach b [lrange [row] 0 end-1] {
            set w [lindex [$b cget -command] 3]
            set c [cur] ; xschem new_schematic switch $w ; update
            dict set r [file tail [xschem get schname]] [$b cget -text]
            xschem new_schematic switch $c ; update
        }
        return $r
    }
    set R [reads]
    puts "note: the family at [winfo width .] px, twenty tabs, as the row reads: [dict values $R]"
    set nsym 0 ; set symmark 0 ; set nsch 0 ; set schext 0
    dict for {n t} $R {
        if {[string match *.sym $n]} { incr nsym ; if {[string match *.sym $t]} { incr symmark } }
        if {[string match *.sch $n]} { incr nsch ; if {[string match *.sch $t]} { incr schext } }
    }
    check "S1 A FAMILY OF SYMBOLS AND SCHEMATICS IN A FULL ROW AT 1307 PX: EVERY TAB INSIDE THE WINDOW AND NO TWO READ ALIKE (the window came to its width; tabs; widgets that cannot be reached; different names among the twenty)" \
        [list $ok1307 [dict size $R] [beyond] [llength [lsort -unique [dict values $R]]]] {1 20 0 20}
    check "S2 EVERY SYMBOL'S TAB KEEPS THE MARK THAT IT IS A SYMBOL, AND A CUT NAME ENDS WITH THE LETTERS BEFORE THE EXTENSION (symbols; of them ending in `.sym`; `amp_core.sym` reads its own end; `amp_bias.sym` its own; `bandgap_opamp.sym` its own)" \
        [list $nsym $symmark [string match a*re.sym [dict get $R amp_core.sym]] [string match a*as.sym [dict get $R amp_bias.sym]] [string match b*mp.sym [dict get $R bandgap_opamp.sym]]] \
        {6 6 1 1 1}
    check "S3 `.sch` IS LEFT OUT OF EVERY TAB OF A CUT ROW OR OF NONE (schematics; of them reading `.sch`: none, a short name like `a1.sch` included: it reads)" \
        [list $nsch $schext [dict get $R a1.sch]] {14 0 a1}
    # an unsaved edit in a symbol's tab: the `*` after the mark
    set bsym {} ; foreach b [lrange [row] 0 end-1] { if {[string match *.sym [$b cget -text]] && $bsym eq {}} { set bsym $b } }
    set starred {}
    if {$bsym ne {}} {
        xschem new_schematic switch [lindex [$bsym cget -command] 3] ; update
        xschem set_modify 1 ; update
        set starred [$bsym cget -text]
    }
    check "S4 AN UNSAVED EDIT IN A SYMBOL'S TAB: THE `*` STANDS AFTER THE MARK (the tab ends with `.sym*`; still none that cannot be reached)" \
        [list [string match {*.sym\*} $starred] [beyond]] {1 0}
    xschem set_modify 0 ; update

    # G  the fit is made again only when something it depends on has changed
    set ::fits 0
    proc ::fit_count {args} { incr ::fits }
    trace add execution tabs_fit_short enter ::fit_count
    proc texts {} { set r {} ; foreach b [lrange [row] 0 end-1] { lappend r [$b cget -text] } ; return $r }
    proc front {} { regsub {\.drw$} [cur] {} p ; return .tabs[expr {$p eq {} ? {.x0} : $p}] }
    set_tab_names ; update
    set t0 [texts] ; set fb [front]
    set crowded [expr {[$fb cget -text] ne [file tail [xschem get schname]]}]
    set ::fits 0
    set_tab_names ; update
    set n1 $::fits ; set t1 [texts]
    xschem set_modify -1 ; update
    set n2 $::fits ; set t2 [texts]
    check "G1 A FULL ROW, NOTHING CHANGED: set_tab_names AGAIN, AND THE FORCED REFRESH OF A TAB SWITCH, MAKE NO FIT AND LEAVE EVERY TAB'S TEXT (the tab in front reads a cut name; cuts tried at the second set_tab_names; the texts as they were; cuts tried at the forced refresh; the texts as they were; none that cannot be reached)" \
        [list $crowded $n1 [expr {$t1 eq $t0}] $n2 [expr {$t2 eq $t0}] [beyond]] {1 0 1 0 1 0}
    # the `*` of an unsaved edit comes, stands at a refresh, and goes
    set ::fits 0
    xschem set_modify 1 ; update
    set n3 $::fits ; set s3 [$fb cget -text]
    set ::fits 0
    xschem set_modify -1 ; update
    set n3b $::fits ; set s3b [$fb cget -text]
    set ::fits 0
    xschem set_modify 0 ; update
    set n4 $::fits
    check "G2 THE `*` IS PART OF THE NAME: IT COMES WITH A FIT, STANDS AT A REFRESH WITH NONE, AND GOES WITH A FIT (a fit when it comes; the tab ends with `*`; cuts tried at the refresh; the tab as it was; a fit when it goes; the texts of before the edit; none that cannot be reached)" \
        [list [expr {$n3 > 0}] [string match {*\*} $s3] $n3b [expr {$s3b eq $s3}] [expr {$n4 > 0}] [expr {[texts] eq $t0}] [beyond]] {1 1 0 1 1 1 0}
    # a tab renamed by Save as
    set lb [lindex [row] end-1]
    xschem new_schematic switch [lindex [$lb cget -command] 3] ; update
    set told [$lb cget -text]
    set ::fits 0
    xschem saveas [file join $scratch renamed_sheet_05.sch] schematic ; update
    set n5 $::fits ; set tnew [$lb cget -text]
    check "G3 A TAB RENAMED BY SAVE AS IS FITTED AGAIN UNDER ITS NEW NAME (a fit; the tab reads another text; it starts as the new name does; none that cannot be reached)" \
        [list [expr {$n5 > 0}] [expr {$tnew ne $told}] [string match re* $tnew] [beyond]] {1 1 1 0}
    # a tab closed, a tab made
    set ::fits 0
    xschem set_modify 0
    xschem new_schematic destroy [lindex [$lb cget -command] 3] {} ; update
    set n6 $::fits ; set r6 [expr {[llength [row]] - 1}] ; set b6 [beyond]
    set ::fits 0
    xschem new_schematic create {} $SH(7) ; update
    set n7 $::fits
    check "G4 A TAB CLOSED AND A TAB MADE ARE EACH A FIT (a fit at the close; tabs; none that cannot be reached; a fit at the new tab; tabs; none that cannot be reached)" \
        [list [expr {$n6 > 0}] $r6 $b6 [expr {$n7 > 0}] [expr {[llength [row]] - 1}] [beyond]] {1 19 0 1 20 0}
    # the window narrower and wider again
    set_tab_names ; update
    set t6 [texts]
    set ::fits 0 ; set okn [wide 1000] ; set n8 $::fits ; set b8 [beyond] ; set t8 [texts]
    set ::fits 0 ; set okw [wide 1307] ; set n9 $::fits
    check "G5 THE WINDOW MADE NARROWER AND WIDER AGAIN IS A FIT EACH TIME (came to 1000; a fit; none that cannot be reached; the texts are shorter ones; came to 1307; a fit; none that cannot be reached; the texts of before)" \
        [list $okn [expr {$n8 > 0}] $b8 [expr {$t8 ne $t6}] $okw [expr {$n9 > 0}] [beyond] [expr {[texts] eq $t6}]] {1 1 0 1 1 1 0 1}
    # the tabs' font made larger and put back (the tree has no setting for it; a script can)
    set fnt [[front] cget -font]
    if {$fnt in [font names]} {
        set sz [font configure $fnt -size]
        set ::fits 0
        font configure $fnt -size [expr {$sz < 0 ? $sz - 3 : $sz + 3}] ; update
        set_tab_names ; update
        set n10 $::fits ; set b10 [beyond]
        set ::fits 0
        font configure $fnt -size $sz ; update
        set_tab_names ; update
        set n11 $::fits
        check "G6 THE TABS' FONT MADE LARGER AND PUT BACK IS A FIT EACH TIME, UNDER THE SAME FONT NAME (a fit; none that cannot be reached; a fit; none that cannot be reached; the texts of before)" \
            [list [expr {$n10 > 0}] $b10 [expr {$n11 > 0}] [beyond] [expr {[texts] eq $t6}]] {1 0 1 0 1}
    } else {
        puts "note: G6 not run: the tabs' font `$fnt` is no named font"
    }
    trace remove execution tabs_fit_short enter ::fit_count
    foreach b [lrange [row] 1 end-1] {
        set w [lindex [$b cget -command] 3]
        xschem new_schematic switch $w ; update
        xschem set_modify 0
        xschem new_schematic destroy $w {} ; update
    }
    xschem new_schematic switch $w0 ; update
    xschem set_modify 0
    set ::tabbed_interface $tabs0 ; catch {setup_tabbed_interface} ; update
    check "T9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
}
xschem set_modify 0
check "Z1 THIS SUITE LEAVES NO AUTOSAVE FILE OF AN UNTITLED SHEET IN ITS STARTUP FOLDER (one that stood there before is not its own)" \
    [expr {$::litter0 || ![file exists [file join [test_startup_dir] untitled~.sch]]}] 1
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: $fail FAILED ($npass ok)" }
puts "RESULT: [expr {$fail == 0 ? {ALL PASS} : "$fail FAIL"}]"
exit [expr {$fail != 0}]
