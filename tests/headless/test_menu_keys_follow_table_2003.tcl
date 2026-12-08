# test_menu_keys_follow_table_2003.tcl -- issue 2003 (doc/claude/issues/2003-*.md):
#
#   A MENU ENTRY SHOWS THE KEY THE ENGINE'S KEY TABLE HAS FOR ITS JOB. Issue 1981 made the
#   menus follow a key that a form gives a new job with a binding on the drawing window. A key
#   moved in the engine's own table (`xschem bind key ...`, a keybindings.csv of the user) was
#   not followed: in the user's form Options > `Draw grid`, `Half Snap Threshold`, `Double
#   Snap Threshold` and Edit > `Toggle Case` showed no key although the form has one for each
#   (Ctrl+G, Alt+Down, Alt+Up, Ctrl+5). No key is changed: only what the menus show.
#
#   C*  how a row of the table is read as a key the menus can spell
#   P*  the rule, entry by entry, on tables written here
#   L*  the engine's own table: as it ships, and after a key is moved in it
#   M*  the menus (a display): the stock form unchanged; the four entries; a key moved away,
#       taken away, given back; what the key then does
#
# Rows read the text beside a menu entry and what the engine does when given the key.
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R9-M-fix.md.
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
# the table as this session started with it: every row is put back at the end
set table0 [xschem bindings dump]
proc table_back {} {
    foreach r [xschem bindings dump] { lassign $r dev code mods ctx ; xschem unbind $dev $code $mods $ctx }
    foreach r $::table0 {
        lassign $r dev code mods ctx id idle
        if {$idle eq {idle}} { xschem bind $dev $code $mods $ctx $id idle } else { xschem bind $dev $code $mods $ctx $id }
    }
}

# ---- C: a row of the table as a key ---------------------------------------------------------
group C {
    check "C1 a code and its modifiers are read as a key: Ctrl+G, Alt+Up, Ctrl+5, Ctrl+Shift+R, F12" \
        [list [pcall menukeys::text [pcall menukeys::of_code 103 ctrl]] \
              [pcall menukeys::text [pcall menukeys::of_code 65362 alt]] \
              [pcall menukeys::text [pcall menukeys::of_code 53 ctrl]] \
              [pcall menukeys::text [pcall menukeys::of_code 82 ctrl]] \
              [pcall menukeys::text [pcall menukeys::of_code 65481 0]]] {Ctrl+G Alt+Up Ctrl+5 Ctrl+Shift+R F12}
    check "C2 the key is the one the menu's own text names (Alt-F and Alt+F, Shift-R)" \
        [list [expr {[pcall menukeys::of_code 102 alt] eq [menukeys::parse Alt-F]}] \
              [expr {[pcall menukeys::of_code 102 alt] eq [menukeys::parse Alt+F]}] \
              [expr {[pcall menukeys::of_code 82 0] eq [menukeys::parse Shift-R]}]] {1 1 1}
    check "C3 a key the menus cannot spell (a keypad key, a code that is no key) is no key" \
        [list [pcall menukeys::of_code 65451 ctrl] [pcall menukeys::of_code up 0] [pcall menukeys::of_code 37 0]] {{} {} {}}
    check "C5 a row that cannot fire is not spelled: a lowercase letter's code with shift (the engine is given the capital's code)" \
        [list [pcall menukeys::of_code 107 alt+shift] [pcall menukeys::of_code 103 shift] \
              [pcall menukeys::of_code 75 alt] [pcall menukeys::of_code 71 0]] {{} {} {Alt K} {{} G}}
    check "C4 only the keys of the drawing area are read, the first row of a key wins" \
        [pcall menukeys::table {{key 102 0 canvas view.zoom_full} {key 102 0 graph graph.forward} \
                                 {wheel up 0 canvas view.zoom_in} {key 102 0 canvas other.thing} \
                                 {key 65451 ctrl canvas edit.text_grow} {key 53 ctrl canvas edit.toggle_case idle}}] \
        {{{} f} view.zoom_full {Control 5} edit.toggle_case}
}

# ---- P: the rule ------------------------------------------------------------------------------
group P {
    set stock [dict create {{} f} view.zoom_full {Alt f} edit.flip {{} p} sym.pin {{} P} tools.polygon]
    proc E {now {taken {}}} { return [dict create stock $::P_stock now $now taken $taken] }
    set ::P_stock $stock
    # nothing moved
    check "P1 nothing moved in the table: an entry shows what it showed, with or without a key" \
        [list [pcall menukeys::for_entry F {xschem zoom_full} {} [E $stock] {}] \
              [pcall menukeys::for_entry {} toggle_case {} [E $stock] edit.toggle_case] \
              [pcall menukeys::for_entry {Ctrl+Butt.1} whatever {} [E $stock] {}]] {F {} Ctrl+Butt.1}
    # an entry with no key whose job the form put on a key
    set now $stock ; dict set now {Control 5} edit.toggle_case
    check "P2 an entry that shows no key, its job put on a key in the table: it shows that key" \
        [pcall menukeys::for_entry {} toggle_case {} [E $now] edit.toggle_case] Ctrl+5
    check "P2b an entry that shows no key and whose job the menus do not know stays as it was" \
        [pcall menukeys::for_entry {} something_else {} [E $now] {}] {}
    set st2 $stock ; dict set st2 {Control 5} edit.toggle_case ; set ::P_stock $st2
    check "P2c a key the table ships with is not put beside an entry that shipped with none" \
        [pcall menukeys::for_entry {} toggle_case {} [E $st2] edit.toggle_case] {}
    set ::P_stock $stock
    # the shown key given another action
    set now $stock ; dict set now {{} f} view.snap_half
    check "P3 the shown key was given another action and the entry's job has no other key: none" \
        [pcall menukeys::for_entry F {xschem zoom_full} {} [E $now] {}] {}
    dict set now {{} F12} view.zoom_full
    check "P3b ... and the form put the entry's job on another key: that key" \
        [pcall menukeys::for_entry F {xschem zoom_full} {} [E $now] {}] F12
    # the shown key taken away
    set now [dict remove $stock {{} f}]
    check "P4 the shown key was taken away (xschem unbind): none" \
        [pcall menukeys::for_entry F {xschem zoom_full} {} [E $now] {}] {}
    # a job with two keys
    set now $stock ; dict set now {Alt Up} view.snap_double ; dict set now {Control d} view.snap_double
    check "P5 a job with two keys in the table: the first of them, in the table's order" \
        [pcall menukeys::for_entry {} dbl {} [E $now] view.snap_double] Alt+Up
    check "P5b a key that a binding of the drawing window keeps from the engine is passed over" \
        [pcall menukeys::for_entry {} dbl {} [E $now [dict create {Alt Up} 1]] view.snap_double] Ctrl+D
    check "P5c an entry whose key still does its job keeps it, whatever second key the job got" \
        [pcall menukeys::for_entry Alt+F {xschem flip} {} [E [dict merge $stock [dict create {{} F11} edit.flip]]] {}] Alt+F
    # the shown key now does the entry's job by another name
    set now $stock ; dict set now {{} f} view.fit
    check "P6 the shown key was given the action that is the entry's job: kept" \
        [pcall menukeys::for_entry F {xschem zoom_full} {} [E $now] view.fit] F
    # a text that misnames the key of the job (the table has Shift+P for the polygon, the menu shows P)
    set now $stock ; dict set now {Control 5} edit.toggle_case
    check "P7 an entry whose text names another job's key follows its own job's keys: unmoved, kept" \
        [pcall menukeys::for_entry P {xschem polygon} {} [E $now] tools.polygon] P
    set now $stock ; dict set now {{} p} view.snap_half
    check "P7c ... and when the key its text names is given another action, it shows its job's key" \
        [pcall menukeys::for_entry P {xschem polygon} {} [E $now] tools.polygon] Shift+P
    set now [dict remove $stock {{} P}] ; dict set now {{} F9} tools.polygon
    check "P7b ... and moved with its job" \
        [pcall menukeys::for_entry P {xschem polygon} {} [E $now] tools.polygon] F9
    # the action table names many menu entries by an id of their own, which the engine's table
    # does not hold: the entry's action is then the one its shown key has
    set now [dict remove $stock {Alt f}] ; dict set now {Super f} edit.flip
    check "P11 an entry whose job the table holds no key for, its key taken away: the key its action has now" \
        [pcall menukeys::for_entry Alt+F {xschem flip} {} [E $now] edit.flip_selected_objects] Super+F
    check "P11b the same with the key taken on the drawing window by a form" \
        [pcall menukeys::for_entry Alt+F {xschem flip} [dict create {Alt f} form::thing] [E $now [dict create {Alt f} 1]] edit.flip_selected_objects] Super+F
    # two entries show the same key and the menus know that it is the job of one of them (Tools >
    # Insert line and Options > Enable orthogonal wiring both show Shift+L): the other entry is
    # left as it was built, whatever becomes of the key
    set st3 $stock ; dict set st3 {{} L} tools.line ; set ::P_stock $st3
    set now [dict remove $st3 {{} L}] ; dict set now {{} F11} tools.line
    set e3 [E $now] ; dict set e3 owned [dict create {{} L} 1]
    check "P12 the key moved: the entry whose job it is shows the new key, the other entry keeps its text" \
        [list [pcall menukeys::for_entry Shift+L {xschem line} {} $e3 tools.line] \
              [pcall menukeys::for_entry Shift-L {some other thing} {} $e3 {}]] {F11 Shift-L}
    check "P12b the same with the key taken on the drawing window by a form: the other entry shows none, as issue 1981 has it" \
        [pcall menukeys::for_entry Shift-L {some other thing} [dict create {{} L} form::x] \
             [dict merge $e3 [dict create taken [dict create {{} L} 1]]] {}] {}
    check "P12c with no entry known to own the key the entry follows the key's action, as before" \
        [pcall menukeys::for_entry Shift-L {some other thing} {} [E $now] {}] F11
    # ... but an entry whose job the menus know follows its job, whoever owns the key its text
    # names (Tools > Insert polygon shows P, the key of Symbol > Place symbol pin; its own is Shift+P)
    set ::P_stock $stock
    set now [dict remove $stock {{} P}] ; dict set now {{} F9} tools.polygon
    set e4 [E $now] ; dict set e4 owned [dict create {{} p} 1]
    check "P13 an entry whose job is known follows its job's key, though another entry owns the key its text names" \
        [list [pcall menukeys::for_entry P {xschem polygon} {} $e4 tools.polygon] \
              [pcall menukeys::for_entry P {xschem polygon} {} [dict merge $e4 [dict create now [dict remove $stock {{} P}]]] tools.polygon]] {F9 {}}
    # a key held by a binding of every form
    check "P8 a shown key that a binding of the drawing window holds in every form is not the table's" \
        [pcall menukeys::for_entry F {xschem zoom_full} {} [E [dict remove $stock {{} f}] [dict create {{} f} 1]] {}] F
    # with the keys of a form on the drawing window (issue 1981) the table is asked last
    set now $stock ; dict set now {{} F12} view.zoom_full
    check "P9 a key the form took on the drawing window: the table's key for the entry's job, else none" \
        [list [pcall menukeys::for_entry F {xschem zoom_full} [dict create {{} f} form::top] [E $now [dict create {{} f} 1]] {}] \
              [pcall menukeys::for_entry F {xschem zoom_full} [dict create {{} f} form::top] [E $stock [dict create {{} f} 1]] {}]] {F12 {}}
    check "P10 with no table given the rule is issue 1981's" \
        [list [pcall menukeys::for_entry Alt+E open_sub_schematic [dict create {Alt e} form::top]] \
              [pcall menukeys::for_entry Alt+E open_sub_schematic {}]] {{} Alt+E}
}

# ---- L: the engine's own table ----------------------------------------------------------------
group L {
    check "L1 the table as it ships is noted at the start (nothing of a user's is read here)" \
        [list [info exists ::menukeys::stock_table] [expr {[pcall set ::menukeys::stock_table] eq $::table0}]] {1 1}
    set e0 [pcall menukeys::engine .drw]
    check "L2 with nothing moved the table read now is the table as it ships" \
        [expr {[catch {dict get $e0 now} n] == 0 && $n eq [dict get $e0 stock] && [dict size $n] > 10}] 1
    xschem bind key 103 ctrl canvas view.toggle_draw_grid
    set e1 [pcall menukeys::engine .drw]
    check "L3 `xschem bind key 103 ctrl canvas view.toggle_draw_grid`: Ctrl+G is the grid's now, not as shipped" \
        [list [catch {dict get $e1 now {Control g}} a] $a [catch {dict exists $e1 stock {Control g}} b] $b] \
        {0 view.toggle_draw_grid 0 0}
    # the jobs the menus are told by hand name actions the engine knows
    set bad {}
    foreach {c id} [array get ::menukeys::job] {
        if {[catch {xschem bind key 65300 super canvas $id}]} { lappend bad $id }
        catch {xschem unbind key 65300 super canvas}
    }
    check "L4 every job named in menukeys::job is an action of the engine (and there are some)" \
        [list $bad [expr {[array size ::menukeys::job] > 0}]] {{} 1}
    table_back
    check "L5 the table is as it was" [expr {[lsort [xschem bindings dump]] eq [lsort $::table0]}] 1
}

# ---- M: the menus -----------------------------------------------------------------------------
if {$GUI} {
    # every entry of the menu bar with the key it shows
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
    # the entries that show another key than in `was`: {entry was now ...}
    proc changed {was} {
        set d {}
        dict for {e k} [shown] { if {![dict exists $was $e] || [dict get $was $e] ne $k} { lappend d $e [expr {[dict exists $was $e] ? [dict get $was $e] : {(new)}}] $k } }
        return $d
    }
    # let the idle moment after a bind come (bounded)
    proc idle_done {} {
        set n 0
        while {[info exists ::menukeys::pending] && $n < 200} { update ; after 10 ; incr n }
        update
        return [expr {![info exists ::menukeys::pending]}]
    }
    group M {
        update
        set was [shown]
        check "M0 the menu bar is there, with its entries" [expr {[dict size $was] > 100}] 1
        pcall menukeys::follow_all
        check "M1 the stock form: the walk changes no entry" [changed $was] {}
        check "M1b the four entries show no key in the stock form" \
            [list [dict get $was {option > Draw grid}] [dict get $was {option > Half Snap Threshold}] \
                  [dict get $was {option > Double Snap Threshold}] [dict get $was {edit > Toggle Case}]] {{} {} {} {}}
        # the keys the user's form moves in the table, as its lines move them
        xschem bind key 53 ctrl canvas edit.toggle_case
        xschem bind key 103 ctrl canvas view.toggle_draw_grid
        xschem bind key 65362 alt canvas view.snap_double
        xschem bind key 65364 alt canvas view.snap_half
        xschem bind key 43 ctrl canvas edit.text_grow
        xschem bind key 65451 ctrl canvas edit.text_grow
        check "M2 after the binds the menus follow by themselves, at the next idle moment" [idle_done] 1
        check "M2b the four entries show the keys the table has for them, and no other entry changed" \
            [changed $was] [list {edit > Toggle Case} {} Ctrl+5 {option > Draw grid} {} Ctrl+G \
                                 {option > Half Snap Threshold} {} Alt+Down {option > Double Snap Threshold} {} Alt+Up]
        # what the key does: the engine given the key the entry shows
        set g0 $::draw_grid
        xschem callback .drw 2 100 100 103 0 0 4
        update
        check "M3 Ctrl+G given to the engine flips what Options > Draw grid flips" [expr {$::draw_grid != $g0}] 1
        xschem callback .drw 2 100 100 103 0 0 4
        update
        set s0 $::cadsnap
        xschem callback .drw 2 100 100 65362 0 0 8
        update
        set s1 $::cadsnap
        xschem callback .drw 2 100 100 65364 0 0 8
        update
        check "M3b Alt+Up doubles the snap and Alt+Down halves it, as the two entries say" \
            [list [expr {$s1 == 2 * $s0}] [expr {$::cadsnap == $s0}]] {1 1}
        # a key taken away again
        xschem unbind key 103 ctrl canvas
        check "M4 the key taken away (xschem unbind): Options > Draw grid shows none again" \
            [list [idle_done] [dict get [shown] {option > Draw grid}]] {1 {}}
        # an entry of the stock form whose key is in the table: moved, then given another action
        check "M5 View > Zoom Full shows F, the table's key for it" \
            [list [dict get $was {view > Zoom Full}] [pcall dict get [pcall menukeys::engine .drw] stock {{} f}]] {F view.zoom_full}
        xschem bind key 65481 0 canvas view.zoom_full
        check "M5b its job put on F12 as well: the entry keeps F, which still does it" \
            [list [idle_done] [dict get [shown] {view > Zoom Full}]] {1 F}
        xschem bind key 102 0 canvas view.snap_half
        check "M5c F given another action in the table: the entry shows F12" \
            [list [idle_done] [dict get [shown] {view > Zoom Full}]] {1 F12}
        xschem unbind key 65481 0 canvas
        check "M5d and F12 taken away too: the entry shows no key" \
            [list [idle_done] [dict get [shown] {view > Zoom Full}]] {1 {}}
        # an entry of the stock form whose job has two keys in the table (Alt-R and Super-R), and
        # whose row in the action table has an id of its own: the form's own example lines
        set RL {edit > Rotate in place selected objects}
        xschem unbind key 114 alt canvas
        check "M8 Alt-R taken away: Rotate in place shows the other key the table has for it" \
            [list [dict get $was $RL] [idle_done] [dict get [shown] $RL]] {Alt-R 1 Super+R}
        xschem unbind key 114 super canvas
        check "M8b Super-R taken away too: none" [list [idle_done] [dict get [shown] $RL]] {1 {}}
        xschem bind key 82 ctrl canvas edit.rotate_in_place
        check "M8c the job put on Ctrl+Shift+R: the entry shows it" \
            [list [idle_done] [dict get [shown] $RL]] {1 Ctrl+Shift+R}
        table_back
        idle_done
        # Options > Enable orthogonal wiring shows Shift-L, the key of Tools > Insert line
        xschem unbind key 76 0 canvas
        xschem bind key 65480 0 canvas tools.insert_line
        check "M9 Shift+L moved to F11: Insert line shows F11, Enable orthogonal wiring keeps the text it was built with" \
            [list [idle_done] [dict get [shown] {tools > Insert line}] [dict get [shown] {option > Enable orthogonal wiring}]] \
            [list 1 F11 [dict get $was {option > Enable orthogonal wiring}]]
        table_back
        idle_done
        # Tools > Insert polygon shows P; its key in the table is Shift+P, and p is Place symbol pin's
        xschem unbind key 80 0 canvas
        check "M10 Shift+P taken away: Insert polygon shows none, Place symbol pin keeps P" \
            [list [idle_done] [dict get [shown] {tools > Insert polygon}] [dict get [shown] {sym > Place symbol pin}]] {1 {} P}
        xschem bind key 65478 0 canvas tools.insert_polygon
        check "M10b its job put on F9: Insert polygon shows F9" \
            [list [idle_done] [dict get [shown] {tools > Insert polygon}]] {1 F9}
        table_back
        check "M6 the table put back as it shipped: every entry shows what it showed at the start" \
            [list [idle_done] [changed $was]] {1 {}}
        # a text another hand puts beside an entry is the entry's own (a guard of the walk's memory)
        .menubar.view entryconfigure {Zoom Full} -accelerator {my own}
        pcall menukeys::follow_all
        check "M7 a text another hand put beside an entry is left alone by the walk" \
            [dict get [shown] {view > Zoom Full}] {my own}
        .menubar.view entryconfigure {Zoom Full} -accelerator [dict get $was {view > Zoom Full}]
        pcall menukeys::follow_all
        check "M7b and so is the entry's first text when that hand puts it back" [changed $was] {}
    }
} else {
    puts "skip: M0-M7b the menus exist only with a display"
}

table_back
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
