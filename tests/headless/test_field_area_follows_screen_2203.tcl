# test_field_area_follows_screen_2203.tcl -- issue 2203 (doc/claude/issues/2203-*.md):
#
#   THE FIELD AREA OF EDIT PROPERTIES FOLLOWS THE SCREEN'S HEIGHT, AND A QUESTION BOX HAS A
#   SMALLEST SIZE. The field area was given what its fields ask for, up to a fixed cap; on a
#   screen 600 pixels high the form of a symbol with 30 attributes was taller than the
#   screen and its buttons, at its foot, were below it. Now the area takes what the room
#   leaves beside the rest of the form (slickprop::fields_room), and the fields beyond it
#   scroll. The box of `alert_` (a question with Yes and No, a word with OK) could be
#   dragged so short that its buttons were cut: it now stops at the size it asks for.
#
#   THE ROOM IS THE PRODUCT'S ONE PROC `screen_room`, AND THIS SUITE ANSWERS FOR IT (as the
#   suites of issues 1955 and 2155 do): rooms of 1024x600, 1366x768 and 1920x1080.
#
#   N*  both arms: without a display nothing is asked of a window
#   S*  (a display) the form of a symbol with 30 attributes in the three rooms; Prev and
#       Next in the small room; a small form; a room that holds almost nothing
#   A*  (a display) the question box, the word with OK, and `save file?` (as it was)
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
if {$GUI} { catch {wm geometry . 900x400+20+20} ; update }
set scratch [test_scratch field_area_2203]
set repo [file normalize [file join [file dirname [info script]] .. ..]]

# THE FIXTURE: a library of its own. `many` is a cell with 30 attributes (the form shows
# Library, Cell and View for it); `loose` is the same symbol named by its file (the one
# Symbol row); `few` a cell with two attributes.
set fp [open [file join $scratch library.defs] w]
puts $fp "DEFINE alib [file join $scratch alib]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
file mkdir [file join $scratch alib bench schematic] [file join $scratch alib many symbol] [file join $scratch alib few symbol] [file join $scratch files]
set T {name=X1} ; for {set i 1} {$i <= 30} {incr i} { append T " a$i=$i" }
proc symtext {templ} {
    return "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"$templ\"\n}\nV {}\nS {}\nE {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}"
}
set LOOSE [file join $scratch files loose.sym]
foreach {f t} [list [file join $scratch alib many symbol many.sym] $T $LOOSE $T [file join $scratch alib few symbol few.sym] {name=X1 a=1 b=2}] {
    set fp [open $f w] ; puts $fp [symtext $t] ; close $fp
}
set bench [file join $scratch alib bench schematic bench.sch]
set fp [open $bench w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
puts $fp "C {alib/many} 0 0 0 0 {[string map {name=X1 name=XM} $T]}"
puts $fp "C {$LOOSE} 300 0 0 0 {[string map {name=X1 name=XS} $T]}"
puts $fp "C {alib/few} 600 0 0 0 {name=XF a=1 b=2}"
close $fp
pcall xschem load $bench

# the cap of the field area: the product's one proc
set CAP [pcall slickprop::fields_cap]
group N {
    set a [pcall slickprop::fields_room 9999]
    set b [pcall slickprop::fields_room 120]
    set c [pcall alert_ {A question of the suite.} {} 1 1]
    if {$GUI} { catch {destroy .alert} ; update }
    check "T2203-N1 with no form up the field area's height is what is asked, up to the cap (slickprop::fields_cap), and nothing is raised; a question asked with no display answers at once" \
        [list [string is integer -strict $CAP] $a $b [string match raised:* $c]] [list 1 $CAP 120 0]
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
    proc f_old {} { f_stable ; after [expr {[place_inside_screen_ms] + 200}] ; settle ; f_stable }
    proc shown {} { return [lindex [.dialog.hdr cget -text] 0] }
    proc ent {tok} { return $::slickprop::cur(entry,$tok) }
    proc idof {name} {
        set n [xschem get instances]
        for {set i 0} {$i < $n} {incr i} { if {[xschem getprop instance $i name] eq $name} { return [xschem instance_id $i] } }
        return -1
    }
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
    proc at {} { regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry .dialog] -> gx gy ; return [list $gx $gy] }
    ## the frame's foot (what is drawn round the form counted) against the room's
    proc foot_in {} { return [expr {[lindex [at] 1] + [winfo height .dialog] + [lindex [screen_frame_drawn .dialog] 1] <= [lindex $::f_room 3]}] }
    proc whole {b {top .dialog}} {
        if {![winfo exists $b] || ![winfo viewable $b]} { return 0 }
        set x [winfo rootx $b] ; set y [winfo rooty $b] ; set tx [winfo rootx $top] ; set ty [winfo rooty $top]
        expr {[winfo width $b] >= [winfo reqwidth $b] && [winfo height $b] >= [winfo reqheight $b]
              && $x >= $tx && $y >= $ty && $x + [winfo width $b] <= $tx + [winfo width $top]
              && $y + [winfo height $b] <= $ty + [winfo height $top]}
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
    ## the last field, once the field area is scrolled to its end: 1 when it is in view
    proc last_field {} {
        .dialog.fa.c yview moveto 1.0 ; settle
        set e [ent a30] ; set c .dialog.fa.c
        expr {[winfo viewable $e] && [winfo rooty $e] >= [winfo rooty $c] && [winfo rooty $e] + [winfo height $e] <= [winfo rooty $c] + [winfo height $c]}
    }
    set ::f_room {0 0 1366 768}
    if {[llength [info commands ::screen_room]]} { rename ::screen_room ::s2203_real_screen_room }
    proc ::screen_room {win} { return $::f_room }
    if {![string is integer -strict $CAP]} { set CAP [winfo screenheight .] }   ;# (no such proc: no row passes on it)

    group S {
        set got {}
        foreach py {100 300 560} {
            set ::f_room {0 0 1024 600}
            unset -nocomplain ::slickprop_geometry
            pointer_at 300 $py
            set up [form_on XM] ; f_old
            lappend got [list $up [foot_in] [btn5] [expr {[winfo height .dialog.fa.c] < $CAP}] [expr {[winfo height .dialog.fa.c] >= [slickprop::min_fields]}] [last_field]]
            close_form
        }
        check "T2203-S1 a room of 1024x600, Edit Properties of a symbol with 30 attributes, the pointer high, in the middle and low: each time the form's foot is in the room, the five buttons are whole and in the room, the field area is lower than its cap and holds at least its two rows, and the last field comes into view when the area is scrolled to its end" \
            $got [lrepeat 3 {1 1 {1 1 1 1 1} 1 1 1}]

        set got {}
        foreach room {{0 0 1366 768} {0 0 1920 1080}} {
            set ::f_room $room
            unset -nocomplain ::slickprop_geometry
            pointer_at 300 100
            form_on XM ; f_old
            ## where the frame reads as nothing (no window manager) the placing rule keeps
            ## a title bar free above the form and counts a border: there the area may be
            ## under the cap only if the form with those two fills the room to the pixel
            set a [winfo height .dialog.fa.c]
            lassign [pcall screen_frame .dialog] fw fh top bottom
            if {$top > 0 && $a < $CAP &&
                [winfo height .dialog] + $top + $fh == [lindex $room 3] - [lindex $room 1]} { set a fills }
            if {$a == $CAP} { set a cap }
            lappend got [list $a [btn5]]
            close_form
        }
        set exp768 [expr {[lindex $got 0 0] eq {fills} ? {fills} : {cap}}]
        check "T2203-S2 rooms of 1366x768 and 1920x1080: the form of the same symbol is as it was, its field area at the cap and its five buttons whole and in the room (with no frame read, at 768: at the cap, or the form with the kept title bar fills the room to the pixel)" \
            $got [list [list $exp768 {1 1 1 1 1}] [list cap {1 1 1 1 1}]]

        ## the small room again: opened on the device with the one Symbol row, the form fills
        ## the room; the device with three rows more has nowhere to grow
        set ::f_room {0 0 1024 600}
        unset -nocomplain ::slickprop_geometry
        pointer_at 300 100
        form_on XS XM ; f_old
        show XS ; f_old
        set a [list [foot_in] [btn5]]
        set fa0 [winfo height .dialog.fa.c]
        show XM
        lappend a [foot_in] [btn5] [expr {[winfo height .dialog.fa.c] < $fa0}] [last_field]
        close_form
        check "T2203-S3 the room of 1024x600, the form opened on a device whose form fills the room, then Prev or Next onto one with three rows more: the form is still in the room with its five buttons whole, the rows are taken from the field area, and the last field still comes into view" \
            $a [list 1 {1 1 1 1 1} 1 {1 1 1 1 1} 1 1]

        unset -nocomplain ::slickprop_geometry
        pointer_at 300 100
        form_on XF ; f_old
        set a [list [expr {[winfo height .dialog.fa.c] == [winfo reqheight .dialog.fa.c.inner]}] [btn5]]
        close_form
        ## a room that holds almost nothing: the two rows are kept, nothing is raised
        set ::f_room {0 0 1024 240}
        unset -nocomplain ::slickprop_geometry
        set up [form_on XM] ; f_old
        lappend a $up [winfo height .dialog.fa.c]
        close_form
        set ::f_room {0 0 1366 768}
        check "T2203-S4 a form of two attributes in the small room has all its fields in view, as before; in a room too low for any form the field area keeps its two rows and the form still comes up" \
            $a [list 1 {1 1 1 1 1} 1 [slickprop::min_fields]]
    }

    group A {
        proc short {top btns} {
            settle ; f_stable $top
            set w0 [winfo width $top] ; set h0 [winfo height $top]
            wm geometry $top ${w0}x40 ; settle ; f_stable $top
            set r [list [expr {[winfo height $top] == $h0}]]
            foreach b $btns { lappend r [whole $b $top] }
            return $r
        }
        pointer_at 300 200
        catch {destroy .alert}
        alert_ {A question of the suite: nothing is reloaded.} {} 1 1
        set a [short .alert {.alert.b1 .alert.b2}]
        catch {destroy .alert} ; settle
        alert_ {A word of the suite.} {} 1 0
        set b [short .alert {.alert.b1}]
        catch {destroy .alert} ; settle
        check "T2203-A1 a question (Yes, No) and a word (OK) dragged to 40 pixels high: each box stops at the height it asks for and its buttons are whole" \
            [list $a $b] [list {1 1 1} {1 1}]

        set ::s2203_save {}
        after 600 {
            catch {
                set w0 [winfo width .dialog]
                wm geometry .dialog ${w0}x40 ; update ; after 300 ; update
                set ::s2203_save [list [expr {[winfo height .dialog] >= 110}] [whole .dialog.f1.b1] [whole .dialog.f1.b3]]
            }
            catch {.dialog.f1.b3 invoke}
        }
        set ans [pcall ask_save {save file?} 1]
        check "T2203-A2 `save file?` dragged the same way is as it was: it stops at its smallest size with Yes and No whole" \
            [list $::s2203_save $ans] [list {1 1 1} no]
    }
    close_form
    xschem unselect_all
} else {
    puts "skip: T2203-S1 T2203-S2 T2203-S3 T2203-S4 T2203-A1 T2203-A2 the forms need a display"
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
