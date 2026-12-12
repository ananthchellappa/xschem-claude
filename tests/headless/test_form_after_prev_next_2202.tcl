# test_form_after_prev_next_2202.tcl -- issue 2202 (doc/claude/issues/2202-*.md):
#
#   AFTER Prev, Next AND A CHANGE OF THE MASTER IN THE FORM, EDIT PROPERTIES READS ITS
#   SMALLEST SIZE AGAIN AND KEEPS ITS FOOT WHERE IT WAS. A device with more fixed rows
#   (Library, Cell and View where the first had the one Symbol row) makes the form taller;
#   it grew downwards, into the band the placing rule keeps free for a task bar, and its
#   smallest size stayed the first device's. Now (slickprop::fit_again) the smallest size is
#   read again, and a form whose foot would then stand in that band moves up by what it
#   gained.
#
#   THE ROOM IS THE PRODUCT'S ONE PROC `screen_room`, AND THIS SUITE ANSWERS FOR IT (as the
#   suites of issues 1955 and 2155 do): a room of 1366x768, whatever this display is.
#
#   N*  both arms: without a form the two procs answer nothing and ask no window
#   P*  (a display) Prev and Next, the master changed in the form, a form opened high, a
#       form dragged to its smallest, a form half past the right edge, a form put past the
#       room's foot or above its top by hand, a correction's line right after Next (its own
#       rule holds)
#
# NO ROW MAKES A NETLIST AND NO ROW SAVES A SHEET. Seen red on the code before the change:
# doc/claude/left_1915_batch/receipts/R12-T-fix.md.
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
proc pcall {args} { if {[catch {uplevel #0 $args} r]} { return "raised: $r" } ; return $r }

set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
# (the main window's size is this suite's own: the launch context hands the last one on)
if {$GUI} { catch {wm geometry . 900x560+20+20} ; update }
set scratch [test_scratch form_prev_next_2202]
set repo [file normalize [file join [file dirname [info script]] .. ..]]

# THE FIXTURE: a library of its own. `plain` is a cell of it (the form shows Library, Cell
# and View for it: three rows); `loose` is the same symbol named by its file (the form
# shows the one Symbol row). One bench with one device of each, and a second of `loose`.
set fp [open [file join $scratch library.defs] w]
puts $fp "DEFINE alib [file join $scratch alib]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
file mkdir [file join $scratch alib bench schematic] [file join $scratch alib plain symbol] [file join $scratch files]
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=X1 a=1 b=2\"\n}\nV {}\nS {}\nE {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}"
foreach f [list [file join $scratch alib plain symbol plain.sym] [file join $scratch files loose.sym]] {
    set fp [open $f w] ; puts $fp $SYM ; close $fp
}
set LOOSE [file join $scratch files loose.sym]
set bench [file join $scratch alib bench schematic bench.sch]
set fp [open $bench w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
puts $fp "C {$LOOSE} 0 0 0 0 {name=XS a=1 b=2}"
puts $fp "C {alib/plain} 300 0 0 0 {name=XL a=1 b=2}"
puts $fp "C {$LOOSE} 600 0 0 0 {name=XT a=1 b=2}"
close $fp
pcall xschem load $bench

group N {
    set a [pcall slickprop::fit_height]
    set b [pcall slickprop::fit_again {}]
    set c [pcall slickprop::fit_again 300]
    check "T2202-N1 with no form up the form's height answers nothing, and the look after Prev and Next does nothing and raises nothing, with a height and without one" \
        [list $a $b $c] [list {} {} {}]
}

if {$GUI} {
    proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks; update } }
    proc close_form {} { catch {while {[winfo exists .dialog]} { catch {slickprop::cancel}; catch {destroy .dialog}; update }} }
    proc form_on {args} { close_form ; xschem unselect_all ; foreach i $args { xschem select instance $i } ; xschem edit_prop ; settle ; return [winfo exists .dialog] }
    proc f_wait {cond {bound_ms 3000}} {
        set t0 [clock milliseconds]
        while {[clock milliseconds] - $t0 < $bound_ms} { settle 2 ; if {[uplevel #0 [list expr $cond]]} { return 1 } ; after 40 }
        return 0
    }
    proc f_stable {{w .dialog} {bound_ms 4000}} {
        set t0 [clock milliseconds] ; set last {} ; set since $t0
        while {[clock milliseconds] - $t0 < $bound_ms} {
            settle 2
            if {![winfo exists $w]} { return 0 }
            set g [wm geometry $w]
            if {$g ne $last} { set last $g ; set since [clock milliseconds] }
            if {[clock milliseconds] - $since >= 300} { return 1 }
            after 40
        }
        return 0
    }
    ## the rule that places a form looks at it again while its size changes, for a time from
    ## its first appearance (place_inside_screen_ms): the rows wait that time out, so that
    ## what they read is this issue's rule alone
    proc f_old {} { f_stable ; after [expr {[place_inside_screen_ms] + 200}] ; settle ; f_stable }
    proc shown {} { return [lindex [.dialog.hdr cget -text] 0] }
    proc idof {name} {
        set n [xschem get instances]
        for {set i 0} {$i < $n} {incr i} { if {[xschem getprop instance $i name] eq $name} { return [xschem instance_id $i] } }
        return -1
    }
    ## Prev or Next, as the buttons do it, until the form shows <nm>
    proc show {nm} {
        for {set k 0} {$k < 6 && [shown] ne $nm} {incr k} {
            set i [lsearch -exact $::slickprop::nav(ids) [idof $nm]]
            if {$i > $::slickprop::nav(pos)} { .dialog.fnav.next invoke } else { .dialog.fnav.prev invoke }
            settle
        }
        f_stable
        return [shown]
    }
    proc pointer_at {px py} {
        event generate . <Motion> -warp 1 -x [expr {$px - [winfo rootx .]}] -y [expr {$py - [winfo rooty .]}]
        f_wait "abs(\[winfo pointerx .\] - $px) <= 2 && abs(\[winfo pointery .\] - $py) <= 2" 3000
        return [winfo pointerxy .]
    }
    ## the form's place: {x y}, and its frame's foot (what is drawn round it counted)
    proc at {} { regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry .dialog] -> gx gy ; return [list $gx $gy] }
    proc foot {} { return [expr {[lindex [at] 1] + [winfo height .dialog] + [lindex [screen_frame_drawn .dialog] 1]}] }
    proc minh {} { return [lindex [wm minsize .dialog] 1] }
    proc whole {b} {
        if {![winfo exists $b] || ![winfo viewable $b]} { return 0 }
        set x [winfo rootx $b] ; set y [winfo rooty $b] ; set tx [winfo rootx .dialog] ; set ty [winfo rooty .dialog]
        expr {[winfo width $b] >= [winfo reqwidth $b] && [winfo height $b] >= [winfo reqheight $b]
              && $x >= $tx && $y >= $ty && $x + [winfo width $b] <= $tx + [winfo width .dialog]
              && $y + [winfo height $b] <= $ty + [winfo height .dialog]}
    }
    proc in_room {w} {
        lassign $::f_room x0 y0 x1 y1
        set x [winfo rootx $w] ; set y [winfo rooty $w]
        expr {$x >= $x0 && $y >= $y0 && $x + [winfo width $w] <= $x1 && $y + [winfo height $w] <= $y1}
    }
    proc btn5 {} {
        set r {}
        foreach b {.dialog.fb.ok .dialog.fb.apply .dialog.fb.cancel .dialog.fnav.prev .dialog.fnav.next} { lappend r [expr {[whole $b] && [in_room $b]}] }
        return $r
    }
    set ::f_room {0 0 1366 768}
    if {[llength [info commands ::screen_room]]} { rename ::screen_room ::s2202_real_screen_room }
    proc ::screen_room {win} { return $::f_room }
    set BAND [expr {768 - [screen_usual taskbar]}]

    group P {
        ## the pointer low in the room: the rule that places a form puts it with its foot clear
        ## of the band, and the three rows more then take the foot into it
        unset -nocomplain ::slickprop_geometry
        pointer_at 300 650
        set up [form_on XS XL] ; f_old
        show XS ; f_old
        set h0 [winfo height .dialog] ; set p0 [at] ; set f0 [foot] ; set m0 [minh] ; set w0 [winfo width .dialog]
        set on [show XL]
        set h1 [winfo height .dialog] ; set gain [expr {$h1 - $h0}]
        check "T2202-P1 the form opened low on a device with the one Symbol row, then Prev or Next onto a device with Library, Cell and View: the form is taller by the rows gained, its FOOT is where it was (clear of the band kept for a task bar), it has moved up by exactly what it gained, its place along x is as it was, the five buttons are whole and in the room, and its smallest height is larger by what it gained" \
            [list $up $on [expr {$gain > 20}] [expr {$f0 <= $BAND}] [expr {[foot] - $f0}] [expr {[lindex $p0 1] - [lindex [at] 1] - $gain}] \
                  [expr {[lindex [at] 0] - [lindex $p0 0]}] [btn5] [expr {[minh] - $m0 - $gain}]] \
            [list 1 XL 1 1 0 0 0 {1 1 1 1 1} 0]
        set p1 [at]
        show XS
        set a [list [expr {[winfo height .dialog] - $h0}] [expr {[lindex [at] 1] - [lindex $p1 1]}] [expr {[minh] - $m0}]]
        show XL
        set b [list [expr {[winfo height .dialog] - $h1}] [expr {[lindex [at] 1] - [lindex $p1 1]}] [expr {[foot] <= $BAND}] [btn5]]
        close_form
        check "T2202-P2 back onto the first device: the form gives the height back, its upper edge where it now is, and its smallest height is the first one again; onto the taller device once more: it grows downwards, which now ends clear of the band, and does not move again" \
            [list $a $b] [list {0 0 0} [list 0 0 1 {1 1 1 1 1}]]

        ## the master changed in the form: the Symbol field given a cell of a library
        unset -nocomplain ::slickprop_geometry
        pointer_at 300 650
        form_on XT ; f_old
        set h0 [winfo height .dialog] ; set p0 [at] ; set f0 [foot] ; set m0 [minh]
        .dialog.f1.e2 delete 0 end ; .dialog.f1.e2 insert 0 alib/plain
        slickprop::on_identity_changed
        settle ; f_stable
        set gain [expr {[winfo height .dialog] - $h0}]
        set a [list [expr {$gain > 20}] [expr {[foot] - $f0}] [expr {[lindex $p0 1] - [lindex [at] 1] - $gain}] [btn5] [expr {[minh] - $m0 - $gain}] [winfo ismapped .dialog.flcv]]
        close_form
        check "T2202-P3 the master changed in the form (the Symbol field given a cell of a library, whose form has the three rows): the same: taller by the rows, the foot where it was, the buttons whole and in the room, the smallest height read again" \
            $a [list 1 0 0 {1 1 1 1 1} 0 1]

        ## opened high: it grows downwards as ever; the smallest size is read all the same
        unset -nocomplain ::slickprop_geometry
        pointer_at 300 120
        form_on XS XL ; f_old
        show XS ; f_old
        set h0 [winfo height .dialog] ; set p0 [at] ; set m0 [minh]
        show XL
        set gain [expr {[winfo height .dialog] - $h0}]
        set a [list [expr {$gain > 20}] [expr {[at] eq $p0}]]
        set b [expr {[minh] - $m0 - $gain}]
        check "T2202-P4 a form opened high in the room: after Prev or Next onto the taller device it has grown DOWNWARDS, its corner where it was, as before" $a {1 1}
        check "T2202-P5 and its smallest height is larger by the rows gained there too" $b 0

        ## dragged to its smallest on the first device, then onto the taller one
        show XS ; f_stable
        wm geometry .dialog [winfo width .dialog]x[minh] ; settle ; f_stable
        set hs [winfo height .dialog] ; set fa0 [winfo height .dialog.fa.c]
        show XL
        set a [list [expr {$hs == $m0}] [expr {[winfo height .dialog] == [minh]}] [expr {[winfo height .dialog] - $hs - $gain}] [expr {[winfo height .dialog.fa.c] - $fa0}] [btn5]]
        close_form
        check "T2202-P6 the form dragged to its smallest height on the first device, then Prev or Next onto the taller one: it grows to the new smallest height at that press, its field area keeps the room it had, the five buttons whole" \
            $a [list 1 1 0 0 {1 1 1 1 1}]

        ## half past the room's right edge by the user's hand, low
        unset -nocomplain ::slickprop_geometry
        pointer_at 300 650
        form_on XS XL ; f_old
        show XS ; f_old
        wm geometry .dialog +1100+[lindex [at] 1] ; settle ; f_old
        set p0 [at] ; set f0 [foot] ; set w0 [winfo width .dialog]
        show XL
        set a [list [lindex $p0 0] [lindex [at] 0] [expr {[foot] - $f0}]]
        close_form
        check "T2202-P7 a form the user put half past the room's right edge: after Prev or Next onto the taller device its left edge is still where the user put it, and its foot is where it was" \
            $a [list 1100 1100 0]

        ## a place the user chose past an edge is the user's: the foot past the room's foot
        ## stays there and the form is not made smaller; a top above the room's top is not moved
        unset -nocomplain ::slickprop_geometry
        pointer_at 300 300
        form_on XS XL ; f_old
        show XS ; f_old
        set hx [winfo height .dialog]
        wm geometry .dialog +[lindex [at] 0]+[expr {768 + 60 - $hx - [lindex [screen_frame_drawn .dialog] 1]}] ; settle ; f_old
        set f0 [foot] ; set h0 [winfo height .dialog]
        show XL
        set a [list [expr {$f0 - 768}] [expr {[foot] - $f0}] [expr {[winfo height .dialog] - $h0 > 20}]]
        show XS ; f_stable
        set ::f_room {0 100 1366 500}
        wm geometry .dialog +[lindex [at] 0]+80 ; settle ; f_old
        set p0 [at] ; set h0 [winfo height .dialog]
        show XL
        set b [list [expr {[at] eq $p0}] [expr {[winfo height .dialog] - $h0 > 20}]]
        set ::f_room {0 0 1366 768}
        close_form
        check "T2202-P9 a form the user put with its foot 60 pixels past the room's foot: after Prev or Next onto the taller device its foot is where the user put it and the form has its rows (it is not made smaller)" \
            $a {60 0 1}
        check "T2202-P10 a form whose top the user put above the room's top, its foot in the band: after Prev or Next it is where it was and has its rows, as before" \
            $b {1 1}

        ## a press on another device on the sheet (card T-3, built at the repair pass): the
        ## form goes over to it, and the same rule holds as at Prev and Next
        unset -nocomplain ::slickprop_geometry
        pointer_at 300 650
        form_on XS ; f_old
        set h0 [winfo height .dialog] ; set p0 [at] ; set f0 [foot] ; set m0 [minh]
        xschem unselect_all ; xschem select instance XL ; xschem get lastsel
        catch {slickprop::on_selection_changed} ; settle ; f_stable
        set gain [expr {[winfo height .dialog] - $h0}]
        set a [list [shown] [expr {$gain > 20}] [expr {$f0 <= $BAND}] [expr {[foot] - $f0}] [expr {[lindex $p0 1] - [lindex [at] 1] - $gain}] \
                    [expr {[lindex [at] 0] - [lindex $p0 0]}] [btn5] [expr {[minh] - $m0 - $gain}]]
        close_form
        check "T2202-P11 the form opened low on the device with the one Symbol row, then a press on the device with Library, Cell and View: the form goes over to it, taller by the rows gained, its foot where it was, moved up by exactly what it gained, its place along x as it was, the five buttons whole and in the room, the smallest height read again" \
            $a [list XL 1 1 0 0 0 {1 1 1 1 1} 0]

        ## a correction's line right after Next has its own rule: down, the corner where it is
        unset -nocomplain ::slickprop_geometry
        pointer_at 300 200
        form_on XS XL ; f_old
        show XS ; show XL
        set p0 [at] ; set h0 [winfo height .dialog]
        slickprop::limits_line {a set to 1 on XL: a=0 must be a whole number >= 1} {a 1}
        settle ; f_stable
        set a [list [expr {[at] eq $p0}] [expr {[winfo height .dialog] > $h0}]]
        slickprop::limits_line {}
        settle ; f_stable
        lappend a [expr {[winfo height .dialog] == $h0}] [expr {[at] eq $p0}]
        close_form
        check "T2202-P8 the line of a corrected value put up right after Next keeps its own rule: the form grows downwards by the line, its corner where it is, and gives the height back when the line goes" \
            $a {1 1 1 1}
    }
    close_form
    xschem unselect_all
} else {
    puts "skip: T2202-P1 T2202-P2 T2202-P3 T2202-P4 T2202-P5 T2202-P6 T2202-P7 T2202-P8 T2202-P9 T2202-P10 T2202-P11 the property form needs a display"
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
