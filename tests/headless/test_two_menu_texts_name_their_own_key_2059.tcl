# test_two_menu_texts_name_their_own_key_2059.tcl -- issue 2059 (doc/claude/issues/2059-*.md):
#
#   TWO MENU TEXTS NAMED A KEY THAT DOES ANOTHER JOB. Options > `Enable orthogonal wiring`
#   showed `Shift-L`, and Shift+L inserts a line; Tools > `Insert polygon` showed `P`, the key
#   of Symbol > `Place symbol pin`, and its own key is Shift+P. The first now shows no key
#   (no key of the table as it ships toggles the setting), the second shows `Shift+P`. No key
#   is changed and no entry runs anything else: only the two texts.
#
#   A*  the action table (both arms): the key table as it ships, the Command palette's text
#   M*  the menus with no settings at all (a display): the two texts, their neighbours, what
#       the keys do, what the entries run, and how the two entries follow a key that is moved
#   U*  the menus in the user's form (src/cadence_style_rc, read as the start reads it)
#
# Rows read the text beside a menu entry and what the engine does when given the key.
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R10-M-fix.md.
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

set no_recent_files 1
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
# a named sheet in the suite's own folder: the rows press keys that begin a shape, and nothing
# of this suite may land beside an untitled sheet in the folder xschem was started in
set scratch [test_scratch menutexts_2059]
set f [open [file join $scratch fx.sch] w]
puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}
C {devices/res.sym} 0 0 0 0 {name=R1 value=1k}"
close $f
xschem load [file join $scratch fx.sch]
# the table as this session started with it: every row is put back at the end
set table0 [xschem bindings dump]
proc table_back {} {
    foreach r [xschem bindings dump] { lassign $r dev code mods ctx ; xschem unbind $dev $code $mods $ctx }
    foreach r $::table0 {
        lassign $r dev code mods ctx id idle
        if {$idle eq {idle}} { xschem bind $dev $code $mods $ctx $id idle } else { xschem bind $dev $code $mods $ctx $id }
    }
}
# the action a key of the drawing area has in the table: its code and modifiers
proc action_of_key {code mods} {
    foreach r [xschem bindings dump] {
        lassign $r dev c m ctx id
        if {$dev eq {key} && $c == $code && $m eq $mods && $ctx eq {canvas}} { return $id }
    }
    return {}
}
proc keys_of_action {id} {
    set out {}
    foreach r [xschem bindings dump] { if {[lindex $r 4] eq $id} { lappend out [lrange $r 0 3] } }
    return $out
}

# ---- A: the table (both arms) -----------------------------------------------------------------
group A {
    check "A1 the key table as it ships: Shift+P is the polygon's, p the symbol pin's, Shift+L the line's" \
        [list [action_of_key 80 0] [action_of_key 112 0] [action_of_key 76 0]] \
        {tools.insert_polygon sym.place_symbol_pin tools.insert_line}
    check "A2 no key of the table toggles orthogonal wiring (so its entry has no key to show)" \
        [keys_of_action edit.toggle_orthogonal_wiring] {}
    set pal {}
    foreach row $::action_table {
        if {[dict get $row id] in {tools.insert_polygon tools.insert_line sym.place_symbol_pin}} {
            lappend pal [dict get $row id] [dict get $row accel]
        }
    }
    check "A3 the Command palette's key texts for the three jobs are the table's (as before)" \
        [lsort -stride 2 $pal] {sym.place_symbol_pin P tools.insert_line Shift+L tools.insert_polygon Shift+P}
}

# ---- M: the menus with no settings ------------------------------------------------------------
if {$GUI} {
    proc mwalk {m path outvar} {
        upvar 1 $outvar out
        if {![winfo exists $m] || [winfo class $m] ne {Menu}} return
        set last [$m index end]
        if {$last eq {none} || $last eq {}} return
        for {set i 0} {$i <= $last} {incr i} {
            set t [$m type $i]
            if {$t eq {cascade}} { mwalk [$m entrycget $i -menu] "$path > [$m entrycget $i -label]" out ; continue }
            if {$t ni {command checkbutton radiobutton}} continue
            dict set out "$path > [$m entrycget $i -label]" [$m entrycget $i -accelerator]
        }
    }
    proc shown {} {
        set out {}
        foreach w [winfo children .menubar] {
            if {[winfo class $w] eq {Menu}} { mwalk $w [string map {.menubar. {}} $w] out }
        }
        return $out
    }
    proc four {} {
        set s [shown]
        return [list [dict get $s {option > Enable orthogonal wiring}] [dict get $s {tools > Insert polygon}] \
                     [dict get $s {tools > Insert line}] [dict get $s {sym > Place symbol pin}]]
    }
    # every entry that shows the key `text`
    proc showing {text} {
        set out {}
        dict for {e k} [shown] { if {$k eq $text} { lappend out $e } }
        return [lsort $out]
    }
    proc idle_done {} {
        set n 0
        while {[info exists ::menukeys::pending] && $n < 200} { update ; after 10 ; incr n }
        update
        return [expr {![info exists ::menukeys::pending]}]
    }
    proc in_hand {} { return [expr {[xschem get ui_state] & (4|2048|16384)}] }
    proc key {code state} { xschem callback .drw 2 100 100 $code 0 0 $state ; update ; set r [in_hand] ; xschem callback .drw 2 100 100 65307 0 0 0 ; update ; return $r }
    group M {
        update
        pcall menukeys::follow_all
        set was [shown]
        check "M1 no settings at all: Enable orthogonal wiring shows no key, Insert polygon shows Shift+P; Insert line and Place symbol pin show what they showed" \
            [four] {{} Shift+P Shift+L P}
        check "M1b each of the three keys is shown by one entry of the menus, the entry whose job it does" \
            [list [showing Shift+P] [showing Shift+L] [showing Shift-L] [showing P]] \
            [list {{tools > Insert polygon}} {{tools > Insert line}} {} {{sym > Place symbol pin}}]
        check "M2 what the two entries run is as it was: the polygon's command, the setting's variable" \
            [list [menukeys::plain [.menubar.tools entrycget {Insert polygon} -command]] \
                  [.menubar.option entrycget {Enable orthogonal wiring} -variable] \
                  [.menubar.option type {Enable orthogonal wiring}]] {{xschem polygon} orthogonal_wiring checkbutton}
        set o0 $::orthogonal_wiring
        set m0 [xschem get modified]
        set kp [key 80 1] ; set m1 [xschem get modified]
        set kl [key 76 1] ; set m2 [xschem get modified]
        check "M3 the keys do what they did: Shift+P begins a polygon, Shift+L begins a line and leaves the wiring setting as it is; Escape drops each" \
            [list $kp $kl [expr {$::orthogonal_wiring == $o0}] [in_hand]] {2048 4 1 0}
        # older, not this issue's: what the sheet's modified mark is after a shape begun by its
        # key and dropped with Escape (the sheet of this suite is a named one in its own folder)
        puts "note: modified mark at the start $m0, after Shift+P and Escape $m1, after Shift+L and Escape $m2"
        # the two entries follow a key that is moved, as every entry does
        xschem unbind key 76 0 canvas
        xschem bind key 65480 0 canvas tools.insert_line
        check "M4 Shift+L moved to F11: Insert line shows F11, and Enable orthogonal wiring still shows no key" \
            [list [idle_done] [four]] {1 {{} Shift+P F11 P}}
        table_back ; idle_done
        xschem unbind key 80 0 canvas
        check "M5 Shift+P taken away: Insert polygon shows none, Place symbol pin keeps P" [list [idle_done] [four]] {1 {{} {} Shift+L P}}
        xschem bind key 65478 0 canvas tools.insert_polygon
        check "M5b the polygon put on F9: Insert polygon shows F9" [list [idle_done] [four]] {1 {{} F9 Shift+L P}}
        table_back ; idle_done
        xschem bind key 65478 0 canvas tools.insert_polygon
        check "M5c a second key for the polygon, Shift+P kept: the entry keeps Shift+P" [list [idle_done] [four]] {1 {{} Shift+P Shift+L P}}
        table_back ; idle_done
        xschem bind key 112 0 canvas view.snap_half
        check "M5d p given another action: Insert polygon keeps Shift+P, Place symbol pin shows none" \
            [list [idle_done] [four]] {1 {{} Shift+P Shift+L {}}}
        table_back
        set diff {}
        set done [idle_done]
        dict for {e k} [shown] { if {![dict exists $was $e] || [dict get $was $e] ne $k} { lappend diff $e [dict get $was $e] $k } }
        check "M6 the table put back as it shipped: every entry shows what it showed at the start" [list $done $diff] {1 {}}
    }
    # ---- U: the user's form: last group of the suite, the form's keys stay bound ------------
    group U {
        set rc [file join $::XSCHEM_SHAREDIR cadence_style_rc]
        uplevel #0 [list source $rc]
        catch {menukeys::follow_all}
        idle_done
        check "U1 the user's form (src/cadence_style_rc, read as the start reads it): the same four texts" \
            [four] {{} Shift+P Shift+L P}
        check "U1b and in it too each of the three keys is shown by the one entry whose job it does" \
            [list [showing Shift+P] [showing Shift+L] [showing Shift-L] [showing P]] \
            [list {{tools > Insert polygon}} {{tools > Insert line}} {} {{sym > Place symbol pin}}]
        check "U2 the form leaves the three keys where the table ships them" \
            [list [action_of_key 80 0] [action_of_key 112 0] [action_of_key 76 0] \
                  [bind .drw <Key-P>] [bind .drw <Key-p>] [bind .drw <Key-L>]] \
            {tools.insert_polygon sym.place_symbol_pin tools.insert_line {} {} {}}
    }
} else {
    puts "skip: M1-M6 U1-U2 the menus exist only with a display"
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
